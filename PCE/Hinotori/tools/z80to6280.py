#!/usr/bin/env python3
"""불새 봉황편의 Z80 소스에서 지정한 루틴과 거기서 닿는 코드만 골라 HuC6280(ca65)으로 옮긴다.

방식
- Z80의 BC DE HL IX와 보조 묶음은 제로 페이지, A는 A. X와 Y는 임시로 쓴다.
- exx는 실행하지 않는다. (명령, 묶음 번호)를 한 상태로 보고 묶음마다 코드를 따로 만든다.
  한 루틴이 두 가지 묶음으로 돌아올 수 있으면 zXP의 bit0으로 알려 주고 호출자가 갈라진다.
- 레지스터와 플래그가 뒤에서 읽히는지(live) 프로그램 전체에서 구해, 필요 없는 계산과 보존을 뺀다.
- 캐리는 방향을 추적한다: N = Z80과 같음, I = 반대(뺄셈 뒤), 0/1 = 값을 앎, ? = 안 쓰임.

사용법: python3 -I z80to6280.py 설정.py 출력.s
"""
import re
import sys
from pathlib import Path

R8 = tuple('bcdehl')
PAIR = {'bc': 'bc', 'de': 'de', 'hl': 'hl'}
FL = {'fz', 'fs', 'fc'}


class Err(Exception):
    pass


def num(s):
    s = s.strip()
    if re.fullmatch(r'[0-9][0-9a-fA-F]*[hH]', s):
        return int(s[:-1], 16)
    if re.fullmatch(r'[0-9]+', s):
        return int(s)
    return None


def split_args(s):
    return [x.strip() for x in s.split(',')] if s else []


class Ins:
    __slots__ = ('op', 'a', 'addr', 'bank', 'labels', 'raw', 'data')

    def __init__(self, op, a, addr, bank, labels, raw):
        self.op, self.a, self.addr, self.bank, self.labels, self.raw = op, a, addr, bank, labels, raw
        self.data = op in ('db', 'dw', 'ds', 'incbin')


class Translator:
    def __init__(self, cfg):
        self.cfg = cfg
        self.items, self.label, self.equ, self.alias = [], {}, {}, {}
        self.nops = set(cfg.get('nops', ()))
        for bank in cfg['banks']:
            self.parse(Path(cfg['src']) / f'bank{bank:02d}.asm', bank)
        for lb, lines in cfg.get('extra', {}).items():      # 새로 넣는 자료
            pend = [lb]
            for ln in lines:
                self.add(ln, 0x10000 + len(self.items), 99, pend)
                pend = []
        self.parse_equ(Path(cfg['src']) / 'ram.inc')
        self.stubs = set(cfg['stubs'])
        self.sn = lambda n: ('' if n in cfg.get('kernel_stubs', cfg['stubs']) else cfg.get('stub_prefix', '')) + n
        self.warn = []
        self.used_ram, self.used_data = set(), []

    # ---------------------------------------------------------------- 읽기
    def parse_equ(self, path):
        for ln in open(path, encoding='utf-8'):
            m = re.match(r'(\w+):\s+equ\s+(\S+)', ln)
            if m:
                self.equ[m[1]] = num(m[2])

    def parse(self, path, bank):
        patches = {a: v for a, v in self.cfg['patches'].items() if v[0] == bank}
        skip_to, pend = None, []
        for ln in open(path, encoding='utf-8'):
            code, _, com = ln.partition(';')
            m = re.match(r'(\w+):\s*(.*)$', code)
            if m and m[2].startswith('equ'):
                v = m[2].split()[1]
                if num(v) is None:
                    self.alias[m[1]] = v
                elif not re.match(r'\s*bank', com.strip()):
                    self.equ[m[1]] = num(v)
                continue
            if m:
                pend.append(m[1])
                code = '        ' + m[2]
            code = code.strip()
            if not code or code.startswith(('org', 'include', 'OUTPUT', 'DEVICE')):
                continue
            ma = re.match(r'\s*([0-9A-F]{4})\b', com)
            addr = int(ma[1], 16) if ma else None
            if skip_to is not None:
                if addr is None or addr < skip_to:
                    continue
                skip_to = None
            if addr in patches:
                _, end, lines = patches[addr]
                for s in lines:
                    if s.endswith(':'):
                        pend.append(s[:-1])
                        continue
                    self.add(s, addr, bank, pend)
                    pend = []
                skip_to = end
                if addr < skip_to:
                    continue
            self.add(code, addr, bank, pend)
            pend = []

    def add(self, code, addr, bank, labels):
        t = code.split(None, 1)
        a = split_args(t[1]) if len(t) > 1 else []
        only = self.cfg.get('data_banks', {}).get(bank)
        if only is not None:
            labels = [lb for lb in labels if lb.startswith(only)]
        for lb in labels:
            self.label[lb] = len(self.items)
        op = t[0].lower()
        if op == 'db' and '"' in code:           # 따옴표 글
            a = [b for x in re.findall(r'"[^"]*"|[^,\s]+', t[1]) for b in ([str(ord(c)) for c in x[1:-1]] if x[0] == '"' else [x])]
        if op == 'call' and a[-1] in self.nops:
            op, a = 'nop', []
        elif op == 'jp' and a[-1] in self.nops:
            op, a = 'ret', []
        self.items.append(Ins(op, a, addr, bank, list(labels), code))

    # ---------------------------------------------------------------- 주소와 식
    def ram(self, a):
        for lo, hi, dst in self.cfg['rammap']:
            if lo <= a <= hi:
                return dst + a - lo
        raise Err(f'RAM 배치에 없는 주소 {a:04X}')

    def expr16(self, s, i, mem=False):
        m = re.fullmatch(r'hi\((\w+)\)', s)
        if m:
            return f'>${self.ram(num(m[1])):04X}'
        n = num(s)
        if n is not None:
            if 0xC000 <= n <= 0xF1FF:
                if mem or i.addr in self.cfg['ram_literals']:
                    return f'${self.ram(n):04X}'
                if i.addr not in self.cfg['constants']:
                    self.warn.append(f'{i.bank}:{i.addr:04X} 주소인지 상수인지 정해야 함: {i.raw}')
            return f'${n:04X}'
        base = re.match(r'\w+', s)[0]
        rest = s[len(base):].replace(' ', '')
        if base in self.cfg.get('values', ()):
            return f"${self.cfg['values'][base]:04X}{rest}"
        if base in self.alias:
            return self.expr16(self.alias[base] + rest, i, mem)
        if base in self.label:
            it = self.items[self.label[base]]
            if base in self.cfg['ret_tables']:
                self.want_data(self.label[base] + 1)
                return f'd_{base}{rest}'
            if it.data:
                self.want_data(self.label[base])
                return f'd_{base}{rest}'
            raise Err(f'코드 주소를 값으로 씀: {i.raw}')
        if base in self.equ:
            v = self.equ[base]
            if v is not None and 0xC000 <= v <= 0xF1FF:
                return f'${self.ram(v):04X}{rest}'
            return f'${v:04X}{rest}'
        raise Err(f'모르는 기호 {s}: {i.raw}')

    def imm8(self, s, i):
        m = re.fullmatch(r'hi\((\w+)\)', s)
        if m:
            return f'#>${self.ram(num(m[1])):04X}'
        n = num(s)
        if n is None:
            raise Err(f'8비트 값 {s}: {i.raw}')
        if n in range(0xC0, 0xF0) and i.op == 'ld' and i.a[0] in ('h', 'd', 'b') and i.addr not in self.cfg['constants']:
            self.warn.append(f'{i.bank}:{i.addr:04X} 페이지 값으로 보임: {i.raw}')
        return f'#${n & 0xFF:02X}'

    # ---------------------------------------------------------------- 자료
    def want_data(self, idx):
        self.data_user = getattr(self, 'data_user', {})
        j = idx
        while j and self.items[j - 1].data and self.items[j - 1].op != 'incbin' and self.items[j - 1].bank == self.items[idx].bank:
            j -= 1
        self.data_user.setdefault(j, set()).add(getattr(self, 'now', None))
        self._want_data(idx)

    def _want_data(self, idx):
        while idx and self.items[idx - 1].data and self.items[idx - 1].op != 'incbin' and self.items[idx - 1].bank == self.items[idx].bank:
            idx -= 1
        if idx not in self.used_data:
            self.used_data.append(idx)

    def emit_data(self):
        out, k = {}, 0
        while k < len(self.used_data):
            idx = self.used_data[k]
            users = self.data_user[idx]
            self.now = next(iter(users)) if len(users) == 1 else None
            res, out = out, []
            bank0 = self.items[idx].bank
            k += 1
            for lb in self.items[idx - 1].labels if idx else []:
                if lb in self.cfg['ret_tables']:
                    out += [f'd_{lb}:', '    .byte $C9   ; 앞 루틴의 ret을 0번 항목으로 겸한다']
            while idx < len(self.items) and self.items[idx].data and self.items[idx].op != 'incbin' and self.items[idx].bank == bank0:
                it = self.items[idx]
                out += [f'd_{lb}:' for lb in it.labels] + [f'm_{it.bank}_{it.addr:04X}:']
                if it.op == 'db':
                    out.append('    .byte ' + ','.join(f'${num(x) & 255:02X}' for x in it.a))
                elif it.op == 'dw':
                    vals = []
                    for x in it.a:
                        b = re.match(r'\w+', x)[0]
                        if b in self.label and not self.items[self.label[b]].data:
                            vals.append('$0000')    # 코드 주소표는 분기 쪽에서 따로 만든다
                        elif num(x) is not None and num(x) < 0xC000:
                            vals.append(f'${num(x):04X}')
                        elif b in self.label or b in self.equ or num(x) is not None:
                            vals.append(self.expr16(x, it, mem=True))
                        else:
                            vals.append('$0000')
                    out.append('    .word ' + ','.join(vals))
                elif it.op == 'ds':
                    out.append(f'    .res {num(it.a[0])}')
                else:
                    raise Err('incbin: ' + it.raw)
                idx += 1
            tail = self.cfg['data_tail'].get(self.items[idx - 1].addr if idx else None)
            for lb, bs in self.cfg['after_label'].items():
                if self.label.get(lb) is not None and self.used_data[k - 1] <= self.label[lb] < idx:
                    tail = bs
            if tail:
                out.append('    .byte ' + ','.join(f'${b:02X}' for b in tail) + '   ; 원본이 표 밖에서 읽는 코드 바이트')
            res.setdefault(self.now, []).extend(out)
            out = res
        return out

    # ---------------------------------------------------------------- 흐름
    def target(self, name):
        if name in self.stubs:
            return ('stub', name)
        if name not in self.label:
            raise Err(f'분기 대상 없음 {name}')
        return self.label[name]

    def is_dispatch(self, i):
        return i.op == 'call' and i.a[-1] == 'jump_inline_table'

    def table(self, k):
        t, j = [], k + 1
        while self.items[j].op == 'dw' and (j == k + 1 or self.items[j].bank == self.items[k].bank):
            for x in self.items[j].a:
                if x in self.cfg.get('force_unmapped', ()):
                    x = self.cfg['unmapped_to']
                if x in self.label and self.items[self.label[x]].data:
                    return t
                if x not in self.label:
                    if x not in self.cfg.get('unmapped', ()):
                        self.warn.append(f'분기표 {self.items[k].addr:04X}가 {x}에서 끝난 것으로 봄')
                        return t
                    x = self.cfg['unmapped_to']
                t.append(x)
            j += 1
        return t

    def cond(self, i):
        c = {'z', 'nz', 'c', 'nc', 'p', 'm'}
        if i.op == 'ret':
            return i.a[0] if i.a else None
        return i.a[0] if i.op in ('jp', 'jr', 'call') and len(i.a) == 2 and i.a[0] in c else None

    def explore(self):
        """(명령, 묶음) 상태 그래프와 루틴별로 돌아올 수 있는 묶음을 구한다."""
        self.rets = {}       # (idx, p) 진입 -> {돌아오는 묶음}
        roots = [(self.label[r], 0) for r in self.cfg['roots']]
        funcs = set(roots)
        while True:
            before = (len(funcs), sum(map(len, self.rets.values())))
            self.succ, self.calls, self.ret_of = {}, {}, {}
            for f in list(funcs):
                self.rets.setdefault(f, set())
                seen, todo = set(), [f]
                while todo:
                    s = todo.pop()
                    if s in seen:
                        continue
                    seen.add(s)
                    k, p = s
                    i = self.items[k]
                    if i.data:
                        raise Err(f'자료로 흘러감 {i.bank}:{i.addr:04X} {i.raw}')
                    nx, sc = (k + 1, p), []
                    if i.op == 'exx':
                        sc = [(k + 1, p ^ 1)]
                    elif i.op == 'ret':
                        self.rets[f].add(p)
                        self.ret_of.setdefault(s, set()).add(f)
                        if self.cond(i):
                            sc = [nx]
                    elif i.op in ('jp', 'jr', 'djnz'):
                        t = self.target(i.a[-1])
                        if isinstance(t, tuple):
                            self.rets[f].add(p)
                            self.ret_of.setdefault(s, set()).add(f)
                            self.calls.setdefault(s, set())
                        else:
                            sc.append((t, p))
                        if self.cond(i) or i.op == 'djnz':
                            sc.append(nx)
                    elif self.is_dispatch(i):
                        sc = [(self.label[x], p) for x in self.table(k)]
                        if not sc:
                            raise Err(f'빈 분기표 {i.addr:04X}')
                    elif i.op == 'call':
                        t = self.target(i.a[-1])
                        if isinstance(t, tuple):
                            sc = [nx]
                        else:
                            g = (t, p)
                            funcs.add(g)
                            self.calls[s] = {g}
                            sc = [(k + 1, q) for q in self.rets.get(g, ())]
                            if self.cond(i) and nx not in sc:
                                sc.append(nx)
                    else:
                        sc = [nx]
                    self.succ[s] = sc
                    todo += sc
            if before == (len(funcs), sum(map(len, self.rets.values()))):
                break
        self.funcs, self.roots = funcs, roots
        self.ambiguous = {f for f, r in self.rets.items() if len(r) > 1}

    # ---------------------------------------------------------------- 쓰임 분석
    def rs(self, names, p):
        return {n + str(p) for n in names}

    def ops(self, k, p):
        """(읽는 것, 쓰는 것). f? = 플래그, a, a2 = A', xh xl = IX."""
        i = self.items[k]
        o, a = i.op, i.a
        U, D = set(), set()

        def rd(x):
            if x == 'a':
                U.add('a')
            elif x in R8:
                U.add(x + str(p))
            elif x in PAIR:
                U.update(self.rs(x, p))
            elif x == '(hl)' or x == '(de)' or x == '(bc)':
                U.update(self.rs(x[1:3], p))
            elif x.startswith('(ix') or x == 'ix':
                U.update(('xh', 'xl'))
            elif x.startswith('(iy') or x == 'iy':
                U.update(('yh', 'yl'))
            elif x == 'af':
                U.update(FL | {'a'})

        def wr(x):
            if x == 'a':
                D.add('a')
            elif x in R8:
                D.add(x + str(p))
            elif x in PAIR:
                D.update(self.rs(x, p))
            elif x == 'ix':
                D.update(('xh', 'xl'))
            elif x == 'iy':
                D.update(('yh', 'yl'))
            elif x == 'af':
                D.update(FL | {'a'})
            elif x.startswith('('):
                rd(x)

        c = self.cond(i)
        if c:
            U.add({'z': 'fz', 'nz': 'fz', 'c': 'fc', 'nc': 'fc', 'p': 'fs', 'm': 'fs'}[c])
        if o == 'ld':
            rd(a[1]); wr(a[0])
        elif o in ('add', 'adc', 'sbc') and a[0] in ('hl', 'ix'):
            rd(a[0]); rd(a[1]); wr(a[0]); D.add('fc')
            if o != 'add':
                U.add('fc'); D.update(FL)
        elif o in ('add', 'adc', 'sbc', 'sub', 'and', 'or', 'xor', 'cp'):
            s = a[-1]
            if not (o in ('xor', 'sub') and s == 'a') and not (o == 'sbc' and s == 'a'):
                U.add('a')
            rd(s)
            if o in ('xor', 'sub', 'sbc') and s == 'a':
                U.discard('a')
            if o in ('adc', 'sbc'):
                U.add('fc')
            D.update(FL)
            if o != 'cp' and not (o in ('and', 'or') and s == 'a'):
                D.add('a')
        elif o in ('inc', 'dec'):
            rd(a[0]); wr(a[0])
            if a[0] not in ('bc', 'de', 'hl', 'ix'):
                D.update(('fz', 'fs'))
        elif o in ('rlca', 'rrca'):
            U.add('a'); D.update(('a', 'fc'))
        elif o in ('rla', 'rra'):
            U.update(('a', 'fc')); D.update(('a', 'fc'))
        elif o in ('rl', 'rr', 'sla', 'sra', 'srl'):
            rd(a[0]); wr(a[0]); D.update(FL)
            if o in ('rl', 'rr'):
                U.add('fc')
        elif o == 'cpl':
            U.add('a'); D.add('a')
        elif o == 'neg':
            U.add('a'); D.update(FL | {'a'})
        elif o == 'daa':
            U.add('a')          # 앞의 add와 묶어 십진 덧셈으로 낸다
        elif o == 'scf':
            D.add('fc')
        elif o == 'ccf':
            U.add('fc'); D.add('fc')
        elif o == 'bit':
            rd(a[1]); D.update(('fz', 'fs'))
        elif o in ('set', 'res'):
            rd(a[1]); wr(a[1])
        elif o == 'push':
            rd(a[0])
            if a[0] == 'af':
                U -= FL        # 되살리는 플래그가 쓰이면 emit에서 알린다
                if i.addr in self.cfg.get('push_carry', ()):
                    U.add('fc')
        elif o == 'pop':
            wr(a[0])
        elif o == 'ex':
            if a[0] == 'de':
                U.update(self.rs('dehl', p)); D.update(self.rs('dehl', p))
            else:
                U.update(('a', 'a2')); D.update(('a', 'a2'))
        elif o == 'ldi':
            U.update(self.rs('bcdehl', p)); D.update(self.rs('bcdehl', p))
        elif o == 'ldir':
            U.update(self.rs('bcdehl', p)); D.update(self.rs('bcdehl', p))
        elif o == 'djnz':
            U.add(f'b{p}'); D.add(f'b{p}')
        elif self.is_dispatch(i):
            U.add('a'); D.update(FL | {'a'} | self.rs('dehl', p))
        elif o in ('exx', 'ret', 'jp', 'jr', 'call', 'di', 'ei', 'nop'):
            if o != 'ret' and a and a[-1] in self.stubs:
                u = self.cfg['stubs'][a[-1]]
                U.update({'a'} & set(u) | self.rs([x for x in u if x != 'a'], p))
        else:
            raise Err(f'지원하지 않는 명령 {i.bank}:{i.addr:04X} {i.raw}')
        return U, D

    def liveness(self):
        """루틴 요약(읽는 것, 그대로 지나가는 것)을 먼저 구하고, 그 요약으로 호출 지점마다 따로 본다."""
        ud = {s: self.ops(*s) for s in self.succ}
        ALL = {'a', 'a2', 'xh', 'xl', 'yh', 'yl'} | FL | self.rs(R8, 0) | self.rs(R8, 1)
        callee, after, cond_call = {}, {}, set()
        for s in self.succ:
            if self.calls.get(s) and not self.is_dispatch(self.items[s[0]]):
                g = next(iter(self.calls[s]))
                callee[s] = g
                after[s] = [(s[0] + 1, q) for q in self.rets[g]]
                if self.cond(self.items[s[0]]):
                    cond_call.add(s)
        pred, callers = {}, {}
        for s, sc in self.succ.items():
            for e in sc:
                pred.setdefault(e, set()).add(s)
            if s in callee:
                callers.setdefault(callee[s], set()).add(s)

        def solve(retlive, use, thru, dead_rule, ret_dep=None):
            inn = {s: set() for s in self.succ}
            out_ = {s: set() for s in self.succ}
            todo = list(self.succ)
            while todo:
                s = todo.pop()
                i = self.items[s[0]]
                out = set()
                if s in callee:
                    for e in after[s]:
                        out |= inn[e]
                else:
                    for e in self.succ[s]:
                        out |= inn[e]
                if s in self.ret_of:
                    out |= retlive(s, inn)
                out_[s] = out
                U, D = ud[s]
                if s in callee:
                    g = callee[s]
                    new = U | use(g, inn) | (out & thru(g, inn))
                    if s in cond_call:
                        new |= inn[(s[0] + 1, s[1])]
                else:
                    new = U | (out - D)
                    if dead_rule and i.op in ('ld', 'inc', 'dec') and D and not (D & out) and not i.a[0].startswith('('):
                        new = set(out)
                if not new <= inn[s]:
                    inn[s] |= new
                    todo += pred.get(s, ())
                    if s in callers:
                        todo += callers[s]
                    if ret_dep:
                        todo += ret_dep.get(s, ())
            return inn, out_

        T, _ = solve(lambda s, n: ALL, lambda g, n: n[g], lambda g, n: n[g], False)
        # T는 "루틴 안에서 읽거나 지나가는 것", N은 "루틴 안에서 읽는 것"
        N, _ = solve(lambda s, n: set(), lambda g, n: n[g], lambda g, n: T[g], False)
        sites, dep = {}, {}
        for s, g in callee.items():
            for q in self.rets[g]:
                sites.setdefault((g, q), set()).add((s[0] + 1, q))
        self.ret_to = {s: {r for f in fs for r in sites.get((f, s[1]), ())} for s, fs in self.ret_of.items()}
        for f, g in self.cfg.get('root_chain', {}).items():     # 커널이 f를 부르고 그 결과로 g를 부른다
            for s, fs in self.ret_of.items():
                if (self.label[f], 0) in fs:
                    self.ret_to[s] = self.ret_to[s] | {(self.label[g], 0)}
        for s, rs in self.ret_to.items():
            for r in rs:
                dep.setdefault(r, set()).add(s)
        self.live_in, self.live_out = solve(lambda s, n: set().union(*[n[r] for r in self.ret_to[s]]),
                                            lambda g, n: N[g], lambda g, n: T[g], True, dep)
        for s, g in callee.items():       # 호출자가 볼 것: 부르는 순간 살아 있어야 하는 것
            self.live_out[s] = self.live_out[s] | N[g]
        self.need_in = N
        # 상태별 앞 상태 수 (라벨 필요 여부)
        self.jumped = set(self.funcs)
        for s, sc in self.succ.items():
            i = self.items[s[0]]
            if i.op in ('jp', 'jr', 'djnz') and sc:
                self.jumped.add(sc[0]) if not isinstance(self.target(i.a[-1]), tuple) else None
            if self.is_dispatch(i):
                self.jumped.update(sc)
            if i.op == 'call' and len({q for q in sc}) > 1:
                self.jumped.update(sc)

    # ---------------------------------------------------------------- 출력
    def lab(self, s):
        k, p = s
        n = self.items[k].labels
        base = n[0] if n else f'i{self.items[k].bank}_{self.items[k].addr:04X}_{k}'
        return f'z_{base}' + ('_x' if p else '')

    def split(self):
        """오버레이: 지정한 시작점에서만 닿는 상태를 따로 모은다. 나머지는 늘 보이는 구역(None)."""
        self.seg = {s: None for s in self.succ}
        ov = self.cfg.get('overlays', {})
        if not ov:
            return
        owner = {}
        for name, (roots, _) in ov.items():
            for r in roots:
                owner[r] = name
        start = {s: owner[self.items[s[0]].labels[0]] for s in self.succ
                 if self.items[s[0]].labels and self.items[s[0]].labels[0] in owner}

        def out(s):
            return list(self.succ[s]) + list(self.calls.get(s, ()))
        # 오버레이 시작점은 먼 분기와 루트로만 들어온다. 다른 구역에서 직접 닿는 시작점은 늘 보이는 쪽으로 옮긴다
        while True:
            reach = {}
            for name in [None] + list(ov):
                todo = [s for s, n in start.items() if n == name] if name else [r for r in self.roots if r not in start]
                seen = set()
                while todo:
                    s = todo.pop()
                    if s in seen or (s in start and start[s] != name):
                        continue
                    seen.add(s)
                    todo += out(s)
                reach[name] = seen
            self.seg = {s: None for s in self.succ}
            for name in ov:
                for s in reach[name]:
                    if all(s not in reach[o] for o in reach if o != name):
                        self.seg[s] = name
            bad = set()
            for s in self.succ:
                d = self.is_dispatch(self.items[s[0]])
                for t in out(s):
                    if self.seg[t] is not None and self.seg[t] != self.seg[s] and not d:
                        bad.add(t)
            if not bad:
                return
            for t in bad:
                if t not in start:
                    raise Err(f'오버레이 {self.lab(t)}로 직접 감')
                self.warn.append(f'오버레이에서 뺌 {self.lab(t)}')
                del start[t]
                self.roots.append(t) if t not in self.roots else None

    def run(self):
        self.explore()
        self.liveness()
        self.split()
        out, done = [], set()
        self.tables = []
        self.far = []
        self.uid = 0
        self.far_targets = {t for s in self.succ if self.is_dispatch(self.items[s[0]]) for t in self.succ[s]}
        self.far_targets |= {t for s in self.succ for t in self.succ[s] if self.seg[t] != self.seg[s]}
        self.body = {}
        groups = [(n, f) for n in [None] + list(self.cfg.get('overlays', {})) for f in sorted(self.funcs)]
        cur_seg = None
        for seg, f in groups:
            if seg != cur_seg:
                self.body[cur_seg], out, cur_seg = out, [], seg
            self.now = seg
            heads = {f} | {s for s in self.far_targets if f == min(self.funcs)}
            todo, cur = {s for s in heads if self.seg[s] == seg}, 0
            while todo:
                # 원본에서 바로 뒤에 있는 조각부터 놓아 짧은 분기가 닿게 한다
                s = min(todo, key=lambda t: (t[0] < cur, t[0], t[1]))
                todo.discard(s)
                if s in done:
                    continue
                fall = None
                while s is not None:
                    if s in done or self.seg[s] != seg:
                        if fall:
                            self.normalize(out, fall[0], 'fc' in self.live_in[s])
                        out.append(f'    jmp {self.lab(s)}')
                        break
                    done.add(s)
                    cur = s[0]
                    todo |= {t for t in self.succ[s] if t not in done and self.seg[t] == seg}
                    s, fall = self.emit_state(s, out, fall)
        self.body[cur_seg] = out
        for s in self.succ:
            assert s in done, s
        # 떨어져 들어간 곳의 라벨 보충
        self.out = out
        return out

    def emit_state(self, s, out, st):
        """한 명령을 낸다. st = (캐리 방향, Y에 든 상수, NZ가 A와 같은가)."""
        k, p = s
        i = self.items[k]
        L = self.live_out[s]
        if i.addr in self.cfg.get('dead_flags', ()):
            L = L - FL
        entry = s in self.jumped or st is None
        if entry:
            if st is not None:
                self.normalize(out, st[0], 'fc' in self.live_in[s])
            st = ['N' if 'fc' in self.live_in[s] else '?', None, False]
        out.append(('label', s))
        com = f'{i.bank}:{i.addr:04X} {i.raw}' if i.addr else i.raw
        out.append(f'; {com}')
        try:
            nxt = self.emit(i, s, p, L, st, out)
            if i.addr in self.cfg.get('dead_flags', ()):
                st[0] = 'D'      # 값이 무엇이든 상관없음
        except Err as e:
            self.errs = getattr(self, 'errs', []) + [f'{i.bank}:{i.addr:04X} {e}']
            nxt, st = (k + 1, p) if (k + 1, p) in self.succ else None, None
        return nxt, st

    def normalize(self, out, pol, live, known=None):
        if not live or pol == 'D':
            return
        if known is not None:
            out.append('    sec' if known else '    clc')
        elif pol == 'I':
            self.uid += 1
            u = self.uid
            out.extend([f'    bcs n{u}a', '    sec', f'    bra n{u}b', f'n{u}a: clc', f'n{u}b:'])
        elif pol == '0':
            out.append('    clc')
        elif pol == '1':
            out.append('    sec')
        elif pol == '?':
            raise Err('캐리 값을 모르는데 쓰임')

    def need_carry(self, out, st, want, keep_a=True):
        """캐리를 want('N' 또는 'I') 방향으로 맞춘다."""
        pol = st[0]
        if pol == want:
            return
        if pol in '01':
            out.append('    sec' if (pol == '1') == (want == 'N') else '    clc')
        elif pol in 'NI':
            self.uid += 1
            u = self.uid
            out.extend([f'    bcs n{u}a', '    sec', f'    bra n{u}b', f'n{u}a: clc', f'n{u}b:'])
        else:
            raise Err('캐리 값을 모르는데 쓰임')
        st[0] = want

    def emit(self, i, s, p, L, st, out):
        k = s[0]
        o, a = i.op, i.a
        z = lambda r: f'z{r.upper()}{p}'
        nx = (k + 1, p)
        E = out.append
        U, D = self.ops(k, p)
        keepNZ = bool(L & {'fz', 'fs'}) and not (D & {'fz', 'fs'})
        keepA = 'a' in L and 'a' not in D

        def ptr(x):
            """(준비, 피연산자). 준비 뒤 Y 상수를 기억한다."""
            if x in ('(hl)', '(de)', '(bc)'):
                return None, f'(z{x[1:3].upper()}{p})'
            m = re.fullmatch(r'\((i[xy])\+(\w+)\)', x)
            if m:
                d = num(m[2])
                b = 'z' + m[1].upper()
                return (d, f'({b}),y') if d else (None, f'({b})')
            m = re.fullmatch(r'\((\w[^)]*)\)', x)
            if not m:
                raise Err(f'피연산자 {x}: {i.bank}:{i.addr:04X} {i.raw}')
            return None, self.expr16(m[1], i, mem=True)

        def setY(d, buf):
            if d is not None and st[1] != d:
                buf.append(f'    ldy #${d:02X}')
                st[1] = d

        def guard(buf, clobNZ=True, stack=False):
            """NZ를 지켜야 하면 감싼다. 캐리는 php/plp로 같이 지켜진다."""
            if keepNZ and clobNZ and buf:
                if stack:
                    out.extend(['    php', '    ply'] + buf + ['    phy', '    plp'])
                    st[1] = None
                else:
                    out.extend(['    php'] + buf + ['    plp'])
            else:
                out.extend(buf)
                if clobNZ and buf:
                    st[2] = False

        def with_a(buf):
            """A를 지켜야 하면 SAX로 감싼다(플래그는 그대로)."""
            return ['    sax'] + buf + ['    sax'] if keepA else buf

        dead = lambda regs: not (set(regs) & L)

        # ---- 흐름
        if o == 'exx':
            return (k + 1, p ^ 1)
        if o in ('di', 'ei', 'nop', 'daa'):
            return nx
        if o == 'ret':
            c = self.cond(i)
            amb = any(f in self.ambiguous for f in self.ret_of[s])
            seq = lambda known=None: self.do_ret(out, st, 'fc' in L_ret, amb, p, known)
            L_ret = set().union(*[self.live_in[r] for r in self.ret_to[s]])
            if not c:
                seq()
                return None
            kind, pol = self.branch(c, st, inverse=True)
            if kind == 'always':      # 조건이 늘 거짓 → 돌아가지 않음
                return nx
            if kind == 'never':
                seq()
                return None
            self.uid += 1
            u = self.uid
            E(f'    {kind} r{u}')
            known = {'c': 1, 'nc': 0}.get(c)
            seq(known)
            E(f'r{u}:')
            if known is not None:
                st[0] = '0' if known else '1'
            return nx
        if o in ('jp', 'jr', 'djnz'):
            t = self.target(a[-1])
            c = self.cond(i)
            if o == 'djnz':
                if L & {'fz', 'fs'}:
                    if 'fc' in L:
                        raise Err('djnz 뒤에 캐리와 Z가 쓰임')
                    self.uid += 1
                    out.extend(['    php', f'    dec {z("b")}', f'    beq j{self.uid}', '    plp', f'    jmp {self.lab((t, p))}', f'j{self.uid}:', '    plp'])
                    return nx
                E(f'    dec {z("b")}')
                st[2] = False
                self.jump(out, 'bne', (t, p), st, None)
                return nx
            if isinstance(t, tuple):
                mark = [f'    {"smb0" if p else "rmb0"} zXP'] if any(f in self.ambiguous for f in self.ret_of[s]) else []
                if c:
                    kind, _ = self.branch(c, st, inverse=True)
                    self.uid += 1
                    E(f'    {kind} r{self.uid}')
                    out.extend(mark)
                    E(f"    jmp {self.sn(t[1])}{'_x' if p and t[1] in self.cfg.get('stub_banked', ()) else ''}")
                    E(f'r{self.uid}:')
                    return nx
                out.extend(mark)
                E(f"    jmp {self.sn(t[1])}{'_x' if p and t[1] in self.cfg.get('stub_banked', ()) else ''}")
                return None
            if not c:
                self.normalize(out, st[0], 'fc' in self.live_in[(t, p)])
                st[0] = 'N' if 'fc' in self.live_in[(t, p)] else '?'
                return self.goto((t, p), out)
            kind, _ = self.branch(c, st)
            if kind == 'never':
                return nx
            if kind == 'always':
                self.normalize(out, st[0], 'fc' in self.live_in[(t, p)])
                E(f'    jmp {self.lab((t, p))}')
                return None
            self.jump(out, kind, (t, p), st, {'c': 1, 'nc': 0}.get(c))
            if c in ('c', 'nc'):
                st[0] = '0' if c == 'c' else '1'
            return nx
        if self.is_dispatch(i):
            name = f't_{i.bank}_{i.addr:04X}' + ('_x' if p else '')
            self.tables.append((name, [self.lab((self.label[x], p)) for x in self.table(k)]))
            for x in self.table(k):
                if self.live_in[(self.label[x], p)] & ({'fz', 'fs', 'a'} | self.rs('dehl', p)):
                    self.warn.append(f'분기표 대상 {x}가 A·플래그·DE·HL을 입력으로 씀: {sorted(self.live_in[(self.label[x], p)])}')
            segs = [self.seg[(self.label[x], p)] for x in self.table(k)]
            if any(x is not None and x != self.seg[s] for x in segs):
                self.far.append((name, segs))
                out.extend(['    tax', f'    lda {name}_b,x', '    sax', '    asl a', '    tay', f'    lda {name},y', '    sta zFar',
                            f'    lda {name}+1,y', '    sta zFar+1', '    sax', '    jmp far_call'])
            else:
                out.extend(['    asl a', '    tax', f'    jmp ({name},x)'])
            return None
        if o == 'call':
            t = self.target(a[-1])
            c = self.cond(i)
            stub = isinstance(t, tuple)
            name = self.sn(t[1]) + ('_x' if p and t[1] in self.cfg.get('stub_banked', ()) else '') if stub else self.lab((t, p))
            u = None
            known = None
            if c:
                kind, _ = self.branch(c, st, inverse=True)
                self.uid += 1
                u = self.uid
                known = {'c': 1, 'nc': 0}.get(c)
                E(f'    {kind} r{u}')
            livein = set() if stub else self.need_in[(t, p)]
            self.normalize(out, st[0], 'fc' in livein, known)
            E(f'    jsr {name}')
            if not stub and (t, p) in self.ambiguous:
                if c:
                    raise Err('조건부 호출의 묶음이 여러 가지')
                E(f'    bbs0 zXP,{self.lab((k + 1, 1))}')
                st[:] = ['N' if 'fc' in L else '?', None, False]
                for q in (0, 1):
                    self.jumped.add((k + 1, q))
                return (k + 1, 0)
            q = p if stub else next(iter(self.rets[(t, p)]), None)
            if q is None:
                return None
            liveC = 'fc' in self.live_in[(k + 1, q)]
            if c:
                if q != p:
                    raise Err('조건부 호출 뒤 묶음이 다름')
                if liveC:
                    # 부르지 않은 길의 캐리도 N으로 맞춘다
                    self.uid += 1
                    E(f'    bra r{self.uid}')
                    E(f'r{u}:')
                    self.normalize(out, st[0], True, None if known is None else 1 - known)
                    E(f'r{self.uid}:')
                else:
                    E(f'r{u}:')
            st[:] = ['N' if liveC else '?', None, False]
            return (k + 1, q)

        # ---- 옮기기
        if o == 'ld':
            d, v = a
            if d == 'a':
                if dead(['a']):
                    return nx
                if v in R8:
                    guard([f'    lda {z(v)}'])
                elif num(v) is not None or v.startswith('hi('):
                    if v != 'a' and num(v) == 0:
                        guard(['    cla'], False)
                        st[2] = False
                        return nx
                    guard([f'    lda {self.imm8(v, i)}'])
                elif v == 'r':
                    guard(['    jsr r_reg'])
                else:
                    y, m = ptr(v)
                    buf = []
                    setY(y, buf)
                    guard(buf + [f'    lda {m}'])
                if not keepNZ:
                    st[2] = True
                return nx
            if d in R8:
                if dead([d + str(p)]):
                    return nx
                if v == 'a':
                    E(f'    sta {z(d)}')
                elif v in R8:
                    guard([f'    ldx {z(v)}', f'    stx {z(d)}'])
                elif num(v) == 0:
                    E(f'    stz {z(d)}')
                elif num(v) is not None or v.startswith('hi('):
                    guard([f'    ldx {self.imm8(v, i)}', f'    stx {z(d)}'])
                else:
                    y, m = ptr(v)
                    buf = []
                    setY(y, buf)
                    guard(buf + with_a([f'    lda {m}', f'    sta {z(d)}']))
                return nx
            if d in PAIR or d in ('ix', 'iy'):
                lo, hi = self.pair(d, p)
                nlo, nhi = self.pairlive(d, p)
                buf = []
                if v.startswith('('):
                    m = self.expr16(v[1:-1], i, mem=True)
                    if nlo in L:
                        buf += [f'    ldx {m}', f'    stx {lo}']
                    if nhi in L:
                        buf += [f'    ldx {m}+1', f'    stx {hi}']
                else:
                    n = num(v)
                    m = self.expr16(v, i)
                    if nlo in L:
                        buf += [f'    stz {lo}'] if n is not None and n & 255 == 0 and n < 0xC000 else [f'    ldx #<({m})', f'    stx {lo}']
                    if nhi in L:
                        buf += [f'    stz {hi}'] if n is not None and n >> 8 == 0 else [f'    ldx #>({m})', f'    stx {hi}']
                guard(buf, any('ldx' in b for b in buf))
                return nx
            # 메모리에 쓰기
            if v in PAIR or v in ('ix', 'iy'):
                m = self.expr16(d[1:-1], i, mem=True)
                lo, hi = self.pair(v, p)
                guard([f'    ldx {lo}', f'    stx {m}', f'    ldx {hi}', f'    stx {m}+1'])
                return nx
            y, m = ptr(d)
            buf = []
            setY(y, buf)
            if v == 'a':
                guard(buf + [f'    sta {m}'], bool(buf))
            elif num(v) == 0:
                guard(buf + with_a(['    cla', f'    sta {m}']), bool(buf))
            else:
                src = z(v) if v in R8 else self.imm8(v, i)
                guard(buf + with_a([f'    lda {src}', f'    sta {m}']))
            return nx
        if o == 'push':
            if a[0] == 'af':
                if i.addr in self.cfg.get('push_carry', ()):
                    self.need_carry(out, st, 'N')
                out.extend(['    pha', '    php'])
            else:
                lo, hi = self.pair(a[0], p)
                guard([f'    ldx {hi}', '    phx', f'    ldx {lo}', '    phx'], True, True)
            return nx
        if o == 'pop':
            if a[0] == 'af':
                if L & FL:
                    if 'fc' in L and i.addr not in self.cfg.get('push_carry', ()):
                        self.warn.append(f'pop af 뒤에 캐리가 쓰임 {i.addr:04X}')
                    if L & {'fz', 'fs'}:
                        self.warn.append(f'pop af 뒤에 Z나 S가 쓰임 {i.addr:04X}')
                    out.extend(['    ply', '    pla', '    phy', '    plp'])
                    st[:] = ['N', None, False]
                else:
                    out.extend(['    ply', '    pla'])
                    st[1:] = [None, True]
                return nx
            lo, hi = self.pair(a[0], p)
            nlo, nhi = self.pairlive(a[0], p)
            guard(['    plx'] + ([f'    stx {lo}'] if nlo in L else []) + ['    plx'] + ([f'    stx {hi}'] if nhi in L else []), True, True)
            return nx
        if o == 'ex':
            if a[0] == 'de':
                buf = []
                for x, y in (('l', 'e'), ('h', 'd')):
                    lx, ly = x + str(p) in L, y + str(p) in L
                    if lx and ly:
                        buf += [f'    ldx {z(x)}', f'    ldy {z(y)}', f'    stx {z(y)}', f'    sty {z(x)}']
                        st[1] = None
                    elif lx:
                        buf += [f'    ldx {z(y)}', f'    stx {z(x)}']
                    elif ly:
                        buf += [f'    ldx {z(x)}', f'    stx {z(y)}']
                guard(buf)
                return nx
            if L & {'fz', 'fs', 'fc'}:
                raise Err(f"ex af,af' 뒤에 플래그가 쓰임 {i.addr:04X}")
            if 'a' in L and 'a2' in L:
                out.extend(['    ldx zA2', '    sta zA2', '    txa'])
            elif 'a2' in L:
                E('    sta zA2')
            elif 'a' in L:
                E('    lda zA2')
            st[0], st[2] = '?', False
            return nx
        if o in ('ldi', 'ldir'):
            lo = lambda r: z(r)
            if o == 'ldir':
                guard(with_a([f'    jsr {self.cfg.get('ldir', 'n_ldir')}{p}']))
                st[1] = None
                return nx
            self.uid += 1
            u = self.uid
            buf = with_a([f'    lda ({"zHL"}{p})', f'    sta ({"zDE"}{p})'])
            for hi, l in (('h', 'l'), ('d', 'e')):
                if l + str(p) in L or hi + str(p) in L:
                    buf.append(f'    inc {z(l)}')
                    if hi + str(p) in L:
                        buf += [f'    bne m{u}{l}', f'    inc {z(hi)}', f'm{u}{l}:']
            if f'b{p}' in L or f'c{p}' in L:
                if f'b{p}' in L:
                    buf += [f'    ldx {z("c")}', f'    bne m{u}c', f'    dec {z("b")}', f'm{u}c:']
                buf.append(f'    dec {z("c")}')
            guard(buf)
            return nx

        # ---- 16비트 계산
        if o in ('inc', 'dec') and (a[0] in PAIR or a[0] == 'ix'):
            lo, hi = self.pair(a[0], p)
            nlo, nhi = self.pairlive(a[0], p)
            if nlo not in L and nhi not in L:
                return nx
            self.uid += 1
            u = self.uid
            if nhi not in L:
                guard([f'    {o} {lo}'])
            elif o == 'inc':
                guard([f'    inc {lo}', f'    bne m{u}', f'    inc {hi}', f'm{u}:'])
            else:
                guard([f'    ldx {lo}', f'    bne m{u}', f'    dec {hi}', f'm{u}:', f'    dec {lo}'])
            return nx
        if o in ('add', 'adc', 'sbc') and a[0] in ('hl', 'ix'):
            lo, hi = self.pair(a[0], p)
            nlo, nhi = self.pairlive(a[0], p)
            slo, shi = self.pair(a[1], p)
            if keepNZ and 'fc' in L:
                raise Err(f'16비트 덧셈에서 Z와 C가 함께 살아 있음 {i.addr:04X}')
            if o == 'add' and dead([nlo, nhi, 'fc']):
                return nx
            if o == 'add' and a[0] == a[1]:
                buf = [f'    asl {lo}']
                if nhi in L or 'fc' in L:
                    buf.append(f'    rol {hi}')
                guard(buf)
                st[0] = 'N' if 'fc' in L else '?'
                return nx
            buf = []
            if o == 'add':
                buf.append('    clc')
            else:
                self.need_carry(buf, st, 'N' if o == 'adc' else 'I')
            m = 'sbc' if o == 'sbc' else 'adc'
            core = [f'    lda {lo}', f'    {m} {slo}'] + ([f'    sta {lo}'] if nlo in L or ('fz' in L and 'fz' in D) else [])
            if nhi in L or L & FL:
                core += [f'    lda {hi}', f'    {m} {shi}'] + ([f'    sta {hi}'] if nhi in L else [])
            if 'fz' in L and 'fz' in D:
                core.append(f'    ora {lo}')
            guard(buf + with_a(core))
            st[0] = ('I' if o == 'sbc' else 'N') if 'fc' in L else '?'
            st[2] = False
            return nx

        # ---- 8비트 계산
        if o in ('add', 'adc', 'sub', 'sbc', 'and', 'or', 'xor', 'cp'):
            v = a[-1]
            res = 'a' in L
            nz = bool(L & {'fz', 'fs'})
            cy = 'fc' in L
            if v == 'a':
                if o in ('and', 'or'):
                    if nz and not st[2]:
                        E('    ora #$00')
                        st[2] = True
                    st[0] = '0'
                    return nx
                if o in ('xor', 'sub'):
                    E('    lda #$00' if nz else '    cla') if res or nz else None
                    st[0], st[2] = '0', nz
                    return nx
                if o in ('add', 'adc'):
                    if o == 'adc':
                        self.need_carry(out, st, 'N')
                    if self.items[k + 1].op == 'daa':        # 두 배를 십진으로
                        if o == 'add':
                            E('    clc')
                        out.extend(['    sta zR', '    sed', '    adc zR', '    cld'])
                        st[0], st[2] = 'N', True
                        return nx
                    E('    asl a' if o == 'add' else '    rol a')
                    st[0], st[2] = 'N', True
                    return nx
                if o == 'sbc':
                    if st[0] == 'N':
                        out.extend(['    lda #$00', '    adc #$FF', '    eor #$FF'])
                    else:
                        self.need_carry(out, st, 'I')
                        out.extend(['    lda #$00', '    sbc #$00'])
                    st[2] = True
                    return nx
                raise Err(i.raw)
            if not (res or nz or cy):
                return nx
            buf = []
            if v in R8:
                m = z(v)
            elif v.startswith('(') and not v.startswith('hi'):
                y, m = ptr(v)
                setY(y, buf)
            else:
                m = self.imm8(v, i)
            if o == 'cp':
                if m == '#$00' and not cy and st[2]:
                    return nx
                out.extend(buf + [f'    cmp {m}'])
                st[0], st[2] = 'I', False
                return nx
            if o in ('and', 'or', 'xor'):
                out.extend(buf + [f'    {dict(xor="eor").get(o, "ora" if o == "or" else o)} {m}'])
                st[0], st[2] = '0', True
                return nx
            if o in ('add', 'sub'):
                imm = num(v)
                if self.items[k + 1].op == 'daa':
                    out.extend(buf + ['    sed', '    clc', f'    adc {m}', '    cld'])
                    st[0], st[2] = 'N', True
                    return nx
                if imm == 1 and not cy:
                    E('    inc a' if o == 'add' else '    dec a')
                    st[0], st[2] = '?', True
                    return nx
                out.extend(buf)
                E('    clc' if o == 'add' else '    sec')
            else:
                out.extend(buf)
                self.need_carry(out, st, 'N' if o == 'adc' else 'I')
            E(f'    {"adc" if o in ("add", "adc") else "sbc"} {m}')
            st[0], st[2] = 'N' if o in ('add', 'adc') else 'I', True
            return nx
        if o in ('inc', 'dec'):
            r = a[0]
            nz = bool(L & {'fz', 'fs'})
            if r == 'a':
                if 'a' in L or nz:
                    E(f'    {o} a')
                    st[2] = True
                return nx
            if r in R8:
                if r + str(p) in L or nz:
                    E(f'    {o} {z(r)}')
                    st[2] = False
                return nx
            y, m = ptr(r)
            buf = []
            setY(y, buf)
            out.extend(buf + with_a([f'    lda {m}', f'    {o} a', f'    sta {m}']))
            st[2] = False
            return nx
        if o in ('rlca', 'rrca', 'rla', 'rra'):
            if dead(['a', 'fc']):
                return nx
            # 회전 n번 + and: 돌아 들어온 비트를 버리면 시프트로 충분하다
            if o in ('rlca', 'rrca'):
                n, j = 1, k + 1
                while self.items[j].op == o and (j, p) not in self.jumped and not self.items[j].labels:
                    n, j = n + 1, j + 1
                e = self.items[j]
                if e.op == 'and' and num(e.a[0]) is not None and not e.labels and (j, p) in self.live_out:
                    mask = num(e.a[0])
                    top = (0xFF << (8 - n)) & 0xFF if o == 'rrca' else (1 << n) - 1
                    if not mask & top and not keepNZ:
                        if n == 1 or not self.items[k - 1].op == o:
                            pass
                        E('    lsr a' if o == 'rrca' else '    asl a')
                        st[0], st[2] = '?', True
                        return nx
            buf = []
            if o == 'rrca':
                self.uid += 1
                buf = ['    lsr a', f'    bcc m{self.uid}', '    ora #$80', f'm{self.uid}:'] if 'a' in L else ['    lsr a']
            elif o == 'rlca':
                buf = ['    cmp #$80', '    rol a'] if 'a' in L else ['    asl a']
            else:
                if st[0] == '0':
                    buf = ['    asl a' if o == 'rla' else '    lsr a']
                else:
                    self.need_carry(out, st, 'N')
                    buf = ['    rol a' if o == 'rla' else '    ror a']
            if keepNZ:
                if 'fc' in L:
                    raise Err(f'회전에서 Z와 C가 함께 살아 있음 {i.addr:04X}')
                guard(buf)
            else:
                out.extend(buf)
                st[2] = o != 'rrca'
            st[0] = 'N' if 'fc' in L else '?'
            return nx
        if o in ('rl', 'rr', 'sla', 'srl', 'sra'):
            r = a[0]
            m = 'a' if r == 'a' else z(r)
            if o == 'sra':
                if r == 'a':
                    out.extend(['    cmp #$80', '    ror a'])
                else:
                    x = [f'    lda {m}', '    asl a']
                    out.extend((['    sax'] + x + ['    sax'] if 'a' in L else x) + [f'    ror {m}'])
            else:
                if o in ('rl', 'rr'):
                    if st[0] == '0':
                        o = {'rl': 'sla', 'rr': 'srl'}[o]
                    else:
                        self.need_carry(out, st, 'N')
                op = dict(rl="rol", rr="ror", sla="asl", srl="lsr")[o]
                if r == '(hl)':             # 간접 주소에는 회전 명령이 없다. A는 X에 비켜 둔다
                    out.extend(['    sax', f'    lda (zHL{p})', f'    {op} a', f'    sta (zHL{p})', '    sax'])
                else:
                    E(f'    {op} {m}')
            st[0], st[2] = 'N', r == 'a'
            return nx
        if o == 'cpl':
            guard(['    eor #$FF'])
            st[2] = not keepNZ
            return nx
        if o == 'neg':
            E('    eor #$FF')
            if 'fc' in L:
                out.extend(['    clc', '    adc #$01'])
                st[0] = 'I'
            else:
                E('    inc a')
                st[0] = '?'
            st[2] = True
            return nx
        if o == 'scf':
            st[0] = '1'
            return nx
        if o == 'ccf':
            st[0] = {'N': 'I', 'I': 'N', '0': '1', '1': '0'}[st[0]]
            return nx
        if o == 'bit':
            if not L & {'fz', 'fs'}:
                return nx
            mask = 1 << num(a[0])
            if a[1] == 'a':
                E(f'    bit #${mask:02X}')
            elif a[1] in R8:
                E(f'    tst #${mask:02X},{z(a[1])}')
            else:
                y, m = ptr(a[1])
                buf = []
                setY(y, buf)
                x = [f'    lda {m}', f'    {"bit" if "a" in L else "and"} #${mask:02X}']
                out.extend(buf + with_a(x))
            st[2] = False
            return nx
        if o in ('set', 'res'):
            b = num(a[0])
            if a[1] in R8:
                if a[1] + str(p) in L:
                    E(f'    {"smb" if o == "set" else "rmb"}{b} {z(a[1])}')
                return nx
            opm = f'    ora #${1 << b:02X}' if o == 'set' else f'    and #${255 ^ (1 << b):02X}'
            if a[1] == 'a':
                guard([opm])
                return nx
            y, m = ptr(a[1])
            buf = []
            setY(y, buf)
            guard(buf + with_a([f'    lda {m}', opm, f'    sta {m}']))
            return nx
        raise Err(f'변환할 수 없음 {i.bank}:{i.addr:04X} {i.raw}')

    def pair(self, x, p):
        if x in ('ix', 'iy'):
            return f'z{x.upper()}', f'z{x.upper()}+1'
        return f'z{x[1].upper()}{p}', f'z{x[0].upper()}{p}'

    def pairlive(self, x, p):
        if x in ('ix', 'iy'):
            return x[1] + 'l', x[1] + 'h'
        return x[1] + str(p), x[0] + str(p)

    def branch(self, c, st, inverse=False):
        if inverse:
            c = {'z': 'nz', 'nz': 'z', 'c': 'nc', 'nc': 'c', 'p': 'm', 'm': 'p'}[c]
        if c in ('c', 'nc'):
            if st[0] in '01':
                return ('always' if (st[0] == '1') == (c == 'c') else 'never'), None
            if st[0] == '?':
                raise Err('캐리 값을 모르는데 분기')
            return ('bcs' if (c == 'c') == (st[0] == 'N') else 'bcc'), None
        return {'z': 'beq', 'nz': 'bne', 'm': 'bmi', 'p': 'bpl'}[c], None

    INV = dict(beq='bne', bne='beq', bcs='bcc', bcc='bcs', bmi='bpl', bpl='bmi')

    def jump(self, out, kind, t, st, known):
        """조건 분기. 도착한 곳에서 캐리가 쓰이면 방향을 맞춘 뒤 간다."""
        live = 'fc' in self.live_in[t]
        if live and (known is not None or st[0] != 'N'):
            self.uid += 1
            out.append(f'    {self.INV[kind]} j{self.uid}')
            u = self.uid
            self.normalize(out, st[0], True, known)
            out.append(f'    jmp {self.lab(t)}')
            out.append(f'j{u}:')
        else:
            out.append(f'    {kind} {self.lab(t)}')

    def goto(self, t, out):
        self.jumped.add(t)
        return t if False else self._goto(t, out)

    def _goto(self, t, out):
        out.append(f'    jmp {self.lab(t)}')
        return None

    def do_ret(self, out, st, live, amb, p, known):
        self.normalize(out, st[0], live, known)
        if amb:
            out.append(f'    {"smb0" if p else "rmb0"} zXP')
        out.append('    rts')


def main():
    cfg = {}
    exec(compile(open(sys.argv[1], encoding='utf-8').read(), sys.argv[1], 'exec'), cfg)
    t = Translator(cfg)
    body = t.run()
    for e in getattr(t, 'errs', []):
        print('오류:', e)
    data = t.emit_data()
    text = '\n'.join(x for b in t.body.values() for x in b if isinstance(x, str))
    used = set(re.findall(r'\bz_\w+', text)) | {n for _, v in t.tables for n in v}
    keep = {t.lab(s) for s in t.funcs}
    lines = ['; tools/z80to6280.py가 만든 파일이므로 직접 고치지 말 것.', '.setcpu "huc6280"', '.include "zregs.inc"']
    segs = cfg.get('segs', {'code': 'ZCODE', 'tab': 'ZTAB', 'data': 'ZDATA'})
    if 'export_prefix' in cfg:
        lines += [f'.export {cfg["export_prefix"]}{r} := {t.lab((t.label[r], 0))}' for r in cfg['roots']] + cfg.get('head', [])
    else:
        lines += [f'.export {t.lab((t.label[r], 0))}' for r in cfg['roots']]
    for seg, body in t.body.items():
        lines.append(f'.segment "{segs["code"] if seg is None else "OV_" + seg}"')
        here = {t.lab(x[1]) for x in body if isinstance(x, tuple)}
        for x in body:
            if not isinstance(x, tuple) and x.startswith('    jmp z_') and x[8:] in here:
                x = '    bra ' + x[8:]        # 닿지 않으면 asm_far.py가 jmp로 되돌린다
            if isinstance(x, tuple):
                n = t.lab(x[1])
                if n in used or n in keep:
                    lines.append(f'{n}:')
            else:
                lines.append(x)
        lines += data.get(seg, []) if seg is not None else []
    lines.append(f'.segment "{segs["tab"]}"')
    for n, v in t.tables:
        lines.append(f'{n}:')
        lines += [f'    .addr {x}' for x in v]
    for n, bk in t.far:
        lines.append(f'{n}_b:')
        lines.append('    .byte ' + ','.join('0' if x is None else str(cfg['overlays'][x][1]) for x in bk))
    lines.append(f'.segment "{segs["data"]}"')
    lines += data.get(None, [])
    Path(sys.argv[2]).write_text('\n'.join(lines) + '\n', encoding='utf-8')
    for w in dict.fromkeys(t.warn):
        print('확인:', w)
    n = len({s[0] for s in t.succ})
    print(f'원본 명령 {n}개, 상태 {len(t.succ)}개, 루틴 {len(t.funcs)}개, '
          f'묶음이 두 가지로 돌아오는 루틴 {[t.lab(f) for f in t.ambiguous]}')


if __name__ == '__main__':
    main()
