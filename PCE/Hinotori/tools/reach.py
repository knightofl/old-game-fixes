#!/usr/bin/env python3
"""설정의 시작 루틴에서 어떤 루틴에 닿는지, 못 옮기는 명령이 어디 있는지 보인다. 사용법: python3 -I reach.py 설정.py"""
import sys, importlib.util
sys.dont_write_bytecode = True
sp = importlib.util.spec_from_file_location('t', __file__.replace('reach.py', 'z80to6280.py'))
m = importlib.util.module_from_spec(sp); sp.loader.exec_module(m)
cfg = {}; exec(open(sys.argv[1], encoding='utf-8').read(), cfg)
t = m.Translator(cfg)
unknown = set(); old = t.target
def target(n):
    if n not in t.stubs and n not in t.label:
        unknown.add(n); t.stubs.add(n)
    return old(n)
t.target = target; t.explore()
nm = lambda k: next((x for j in range(k, 0, -1) for x in t.items[j].labels if not x.startswith('L_')), '?')
par = {}
for s_ in t.succ:
    i = t.items[s_[0]]
    if i.op in ('call', 'jp', 'jr') and i.a[-1] in t.stubs: print('밖', i.a[-1], '<-', nm(s_[0]), f'{i.bank}:{i.addr:04X}')
for s, sc in t.succ.items():
    for g in list(t.calls.get(s, ())) + sc:
        a, b = nm(s[0]), nm(g[0])
        if a != b: par.setdefault(b, set()).add(a)
for b in sorted(par): print(f'{b:34} <- {", ".join(sorted(par[b]))[:150]}')
for s in t.succ:
    try: t.ops(*s)
    except KeyError: pass
    except m.Err as e: print('불가', nm(s[0]), e)
if len(sys.argv) > 3:   # reach.py 설정 주소(16진) 플래그: 그 자리 뒤에서 플래그를 읽는 곳
    t.liveness(); a = int(sys.argv[2], 16); f = sys.argv[3]
    todo = [(s, None) for s in t.succ if t.items[s[0]].addr == a]; seen = {}
    while todo:
        s, fr = todo.pop(0)
        if s in seen: continue
        seen[s] = fr
        U, D = t.ops(*s); first = fr is None
        if not first and f in U:
            path = [s]
            while seen[path[-1]]: path.append(seen[path[-1]])
            print('->'.join(f'{t.items[x[0]].addr:04X}{"x" if x[1] else ""}' for x in path[::-1])); break
        if not first and f in D: continue
        nx = list(t.succ[s]) if not t.calls.get(s) else list(t.calls[s])
        if s in t.ret_to: nx += [r for r in t.ret_to[s]]
        todo += [(n, s) for n in nx]
