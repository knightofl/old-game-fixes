#!/usr/bin/env python3
"""Ghidra 덤프와 주석 파일에서 어셈블리 소스(src/)를 만든다.

usage: python3 -I tools/gen.py [main|sound]        (기본: 둘 다)

입력 (CPU = main 또는 sound)
  analysis/CPU/*.bin              프로그램 이미지
  analysis/CPU/dump/insns.tsv     Ghidra 명령 목록 (무엇이 코드인지는 이 파일이 정한다)
  analysis/CPU/map/*.map          디스패치 테이블(table/ptrs), 직접 페이지(dp)
  analysis/CPU/notes/*.notes      이름, 주석, 데이터 모양

NOTES 형식 (한 줄에 지시 하나, 주소는 16진, 첫 칸 '#'은 설명)
  L addr name              ROM 주소의 라벨
  R addr name [comment]    RAM / IO 주소의 이름
  H addr text              addr 앞에 놓는 머리 주석 (여러 줄 가능)
  C addr text              addr 줄 끝 주석
  D addr len type [n]      데이터 모양: type = fcb | fdb | ptr | str ; n = 한 줄에 놓을 개수
  N addr                   addr 명령의 즉치는 주소가 아니라 숫자
  P addr                   addr 명령의 즉치는 주소
  S addr file              addr부터 새 소스 파일 시작 (.asm 없이)
  M addr count color       메시지 포인터 표: 항목마다 화면 주소, (color=1이면 색 1바이트), 문자열
  G addr color             메시지 하나 (표 없이 직접 참조되는 것)
  A addr count             애니메이션 포인터 표: 프레임 = 타일1, 속성, 타일2, 시간(비트 7이면 다음 프레임 주소가 붙음)
  F addr                   애니메이션 프레임 열 하나 (표 없이 직접 참조되는 것)
"""
import glob
import json
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
NAME_L, NAME_R = r"(?<![A-Za-z0-9_])", r"(?![A-Za-z0-9_])"   # \b 는 한글 조사 앞에서 끊기지 않는다


def ident(name):
    if not re.fullmatch(r"[A-Za-z_][A-Za-z0-9_]*", name):
        raise ValueError("bad identifier " + name)
    return name


class Notes:
    def __init__(self, cpu):
        self.labels, self.ram, self.ramc = {}, {}, {}
        self.header, self.comment, self.data, self.files = {}, {}, {}, {}
        self.numeric, self.pointer = set(), set()
        self.msgs, self.msg1, self.anims, self.anim1 = {}, {}, {}, set()
        self.where, self.problems = {}, []
        for path in sorted(glob.glob(os.path.join(ROOT, f"analysis/{cpu}/notes/*.notes"))):
            for no, line in enumerate(open(path, encoding="utf-8"), 1):
                line = line.rstrip("\n")
                if not line.strip() or line.startswith("#"):
                    continue
                try:
                    self.parse(line, f"{os.path.basename(path)}:{no}")
                except (ValueError, IndexError, KeyError) as exc:
                    self.problems.append(f"{os.path.basename(path)}:{no}: {line!r} ({exc})")

    def put(self, table, kind, a, value, at):
        if a in table and table[a] != value:
            self.problems.append(f"{at}: {kind} {a:04X} already set at {self.where[kind, a]}")
        self.where[kind, a] = at
        table[a] = value

    def parse(self, line, at):
        kind, addr, *rest = line.split(None, 2)
        a = int(addr, 16)
        text = rest[0] if rest else ""
        if kind == "L":
            self.put(self.labels, kind, a, ident(text.split()[0]), at)
        elif kind == "R":
            p = text.split(None, 1)
            self.put(self.ram, kind, a, ident(p[0]), at)
            if len(p) > 1:
                self.ramc[a] = p[1]
        elif kind == "H":
            self.header.setdefault(a, []).append(text)
            self.where[kind, a] = at
        elif kind == "C":
            self.put(self.comment, kind, a, text, at)
        elif kind == "D":
            p = text.split()
            if p[1] not in ("fcb", "fdb", "ptr", "str"):
                raise ValueError("bad type")
            self.put(self.data, kind, a, (int(p[0], 16), p[1], int(p[2]) if len(p) > 2 else 0), at)
        elif kind == "N":
            self.numeric.add(a)
        elif kind == "P":
            self.pointer.add(a)
        elif kind == "M":
            n, color = text.split()[:2]
            self.msgs[a] = (int(n), int(color))
        elif kind == "G":
            self.msg1[a] = int(text.split()[0])
        elif kind == "A":
            self.anims[a] = int(text.split()[0])
        elif kind == "F":
            self.anim1.add(a)
        elif kind == "S":
            self.put(self.files, kind, a, text.split()[0], at)
        else:
            raise ValueError("unknown directive")


class Gen:
    """CPU 공통 부분. 하위 클래스가 명령 해석과 문법을 맡는다."""
    cpu = image = ""
    BASE = END = 0
    big = True
    FCB, FDB = "FCB", "FDB"
    STAR = "*"
    HW = {}

    def __init__(self):
        cfg = os.path.join(ROOT, "analysis", "set.json")        # 다른 세트(hs/)의 제목과 표 위치
        for k, v in (json.load(open(cfg)).get(self.cpu, {}) if os.path.exists(cfg) else {}).items():
            setattr(self, k, v)
        self.rom = open(os.path.join(ROOT, f"analysis/{self.cpu}", self.image), "rb").read()
        assert len(self.rom) == self.END - self.BASE
        self.ins = {}
        for line in open(os.path.join(ROOT, f"analysis/{self.cpu}/dump/insns.tsv")):
            p = line.rstrip("\n").split("\t")
            a = int(p[0], 16)
            self.ins[a] = (bytes.fromhex(p[1]), p[2])
            assert self.ins[a][0] == self.rom[a - self.BASE:a - self.BASE + len(self.ins[a][0])]
        self.notes = Notes(self.cpu)
        self.ptr, self.dps = {}, []
        for path in sorted(glob.glob(os.path.join(ROOT, f"analysis/{self.cpu}/map/*.map"))):
            for line in open(path):
                p = line.split("#")[0].split()
                if p and p[0] in ("table", "ptrs"):
                    for i in range(int(p[2])):
                        self.ptr[int(p[1], 16) + i * int(p[3])] = p[0] == "table"
                elif p and p[0] == "dp":
                    self.dps.append((int(p[1], 16), int(p[2], 16), int(p[3], 16)))
        inside = set()
        for a, (b, _) in self.ins.items():
            inside.update(range(a, a + len(b)))
        for a, (n, t, _) in list(self.notes.data.items()):
            if any(x in inside for x in range(a, a + n)):
                self.notes.problems.append(f"{self.notes.where['D', a]}: D {a:04X} overlaps code (ignored)")
                del self.notes.data[a]
            elif t == "ptr":
                for i in range(n // 2):
                    self.ptr.setdefault(a + 2 * i, False)
        for t in (self.notes.msgs, self.notes.anims):
            for a, n in t.items():
                for i in range(n if isinstance(n, int) else n[0]):
                    self.ptr.setdefault(a + 2 * i, False)
        for a in self.ptr:
            if a in inside or a + 1 in inside:
                sys.exit(f"pointer at {a:04x} overlaps code")
        self.extra = {}      # 자동 해독한 데이터 줄: addr -> (size, body, comment)
        self.refs, self.ramrefs, self.xref = {}, set(), {}
        self.prepare()
        self.collect()
        self.lines = self.layout()
        self.name = self.make_names()

    def prepare(self):
        pass

    def byte(self, a):
        return self.rom[a - self.BASE]

    def word(self, a):
        x, y = self.byte(a), self.byte(a + 1)
        return x << 8 | y if self.big else y << 8 | x

    def inrom(self, v):
        return self.BASE <= v < self.END

    # ---- 1단계: 참조 수집 ----
    def ref(self, target, kind, src):
        if self.inrom(target):
            self.refs.setdefault(target, set()).add(kind)
            self.xref.setdefault(target, []).append(src)

    def collect(self):
        for a in self.ins:
            v = self.operand_value(a)
            if not v:
                continue
            kind, t = v
            if not self.inrom(t):
                self.ramrefs.add(t)
                self.xref.setdefault(t, []).append(a)
            elif kind != "cmp":
                self.ref(t, kind, a)
        for a, is_code in self.ptr.items():
            t = self.word(a)
            self.ref(t, "tcode" if is_code else "tdata", a)
            if not self.inrom(t):
                self.ramrefs.add(t)

    # ---- 2단계: 줄 나누기 ----
    def layout(self):
        nt = self.notes
        forced = set(self.refs) | set(nt.labels) | set(nt.header) | set(nt.files) | set(self.ptr) | set(nt.data)
        forced |= set(self.extra) | {a for a in nt.comment if a not in self.ins}
        out, a = [], self.BASE
        block_end, block_type, per = 0, None, 0
        while a < self.END:
            if a in self.ins:
                n = len(self.ins[a][0])
                out.append((a, n, "code"))
                a += n
                continue
            if a in nt.data:
                n, block_type, per = nt.data[a]
                block_end = a + n
            if a in self.ptr:
                out.append((a, 2, "ptr"))
                a += 2
                continue
            if a in self.extra:
                out.append((a, self.extra[a][0], "extra"))
                a += self.extra[a][0]
                continue
            kind = block_type if a < block_end else None
            limit = block_end if kind else self.END
            stop = a + 1
            while stop < limit and stop not in forced and stop not in self.ins:
                stop += 1
            avail = stop - a
            if kind == "fdb" and avail >= 2:
                n = min(avail // 2, per or 8) * 2
            elif kind == "str":
                n = min(avail, per or avail)
            elif kind == "fcb":
                n = min(avail, per or 16)
            else:
                run = 1
                while run < avail and self.byte(a + run) == self.byte(a):
                    run += 1
                n, kind = (run, "fill") if run >= 64 else (min(avail, 16), "fcb")
            out.append((a, n, kind))
            a += n
        return out

    def make_names(self):
        starts, name = {l[0] for l in self.lines}, {}
        for a in set(self.refs) | set(self.notes.labels):
            if a not in starts:
                continue
            if a in self.notes.labels:
                name[a] = self.notes.labels[a]
            elif a in self.ins:
                k = self.refs.get(a, set())
                name[a] = f"{'sub' if 'call' in k else 'h' if 'tcode' in k else 'loc'}_{a:04X}"
            else:
                name[a] = f"dat_{a:04X}"
        for a, n in self.notes.labels.items():
            if a not in name:
                self.notes.problems.append(f"{self.notes.where['L', a]}: label {n} at {a:04X} is not a line start")
        for table, k in ((self.notes.comment, "C"), (self.notes.header, "H")):
            for a in table:
                if a not in starts:
                    self.notes.problems.append(f"{self.notes.where[k, a]}: {k} {a:04X} is not a line start")
        dup = {}
        for a, n in name.items():
            dup.setdefault(n.lower(), []).append(a)
        ram = {}
        for a in set(self.ramrefs) | set(self.notes.ram):
            for w in (False, True):
                ram.setdefault(self.ram_sym(a, w).lower(), set()).add(a)
        for n, s in ram.items():
            dup.setdefault(n, []).extend(s)
        for n, addrs in dup.items():
            if len(addrs) > 1:
                self.notes.problems.append(f"duplicate name {n}: " + " ".join(f"{a:04x}" for a in sorted(addrs)))
                for a in addrs[1:]:
                    if a in name:
                        name[a] = f"{name[a]}_{a:04X}"
                    else:
                        self.notes.ram[a] = f"{n}_{a:04X}"
        return name

    # ---- 이름 ----
    def rom_sym(self, v):
        return self.name.get(v, f"${v:04X}")

    def ram_sym(self, v, write=False):
        if v in self.notes.ram:
            return self.notes.ram[v]
        if v in self.HW:
            n = self.HW[v]
            return n if isinstance(n, str) else n[write]
        return self.auto_ram(v)

    def sym(self, v, write=False):
        return self.rom_sym(v) if self.inrom(v) else self.ram_sym(v, write)

    def fix_names(self, text):
        """주석 속 자동 이름(sub_7000, dat_E185, dp_B9, ram_2C10)을 현재 이름으로 바꾼다"""
        def one(m):
            a = int(m.group(2), 16)
            if m.group(1) == "dp":
                return self.ram_sym(0x2900 | a)
            return self.name.get(a, m.group(0)) if self.inrom(a) else self.ram_sym(a)
        text = re.sub(NAME_L + r"(sub|h|dat|loc|ram)_([0-9A-F]{4})" + NAME_R, one, text)
        return re.sub(NAME_L + r"(dp)_([0-9A-F]{2})" + NAME_R, one, text)

    # ---- 출력 ----
    def comment_line(self, text):
        return f"{self.STAR} {text}".rstrip()

    def render(self, line):
        a, n, kind = line
        out = [self.comment_line(self.fix_names(h)) for h in self.notes.header.get(a, [])]
        label = self.name.get(a, "")
        if label and len(label) > 7:
            out.append(label + (":" if self.STAR == ";" else ""))
            label = ""
        elif label and self.STAR == ";":
            label += ":"
        auto = ""
        if kind == "code":
            mn, op = self.asm(a)
            body = f"{mn:<6} {op}".rstrip()
        elif kind == "extra":
            _, body, auto = self.extra[a]
            body = re.sub(r'"[^"]*"|@([0-9A-F]{4})', lambda m: self.rom_sym(int(m.group(1), 16)) if m.group(1) else m.group(0), body)
        elif kind == "ptr":
            body = f"{self.FDB:<6} {self.sym(self.word(a))}"
        elif kind == "fdb":
            body = f"{self.FDB:<6} " + ",".join(f"${self.word(a + i):04X}" for i in range(0, n - 1, 2))
        elif kind == "fill":
            body = self.fill(a, n)
        elif kind == "str":
            body = self.string(a, n)
        else:
            body = f"{self.FCB:<6} " + ",".join(f"${self.byte(a + i):02X}" for i in range(n))
        text = f"{label:<8}{body}"
        listing = f"; {a:04X}"
        if kind == "code":
            listing += f" {self.ins[a][0].hex()}"
        com = self.notes.comment.get(a) or auto
        if com:
            listing = f"{listing:<16}{self.fix_names(com)}"
        out.append(f"{text:<39} {listing}")
        return out

    def write(self):
        src = os.path.join(ROOT, "src", self.cpu)
        os.makedirs(src, exist_ok=True)
        for old in glob.glob(os.path.join(src, "*.asm")) + glob.glob(os.path.join(src, "*.inc")):
            os.remove(old)
        files = dict(self.notes.files)
        files.setdefault(self.BASE, "program")
        parts, cur, prev, dp = [], None, None, None
        for line in self.lines:
            a = line[0]
            if a in files:
                cur = (files[a] + ".asm", [self.comment_line(f"{files[a]}.asm - ${a:04X} 부터"), ""])
                parts.append(cur)
                prev = None
            if prev and (self.notes.header.get(a) or line[2] == "code" and a in self.name
                         and self.refs.get(a, set()) & {"call", "tcode"}):
                cur[1].append("")
            if self.dps and self.dp(a) != dp:
                dp = self.dp(a)
                cur[1].append(f"        SETDP  ${dp:02X}")
            cur[1].extend(self.render(line))
            prev = line
        for fname, body in parts:
            open(os.path.join(src, fname), "w", encoding="utf-8").write("\n".join(body) + "\n")
        inc = [self.comment_line("하드웨어 레지스터와 RAM 변수"), ""]
        for a in sorted(set(self.ramrefs) | set(self.notes.ram) | set(self.HW)):
            for s in dict.fromkeys((self.ram_sym(a), self.ram_sym(a, True))):
                if not s.startswith("$"):
                    c = self.notes.ramc.get(a)
                    inc.append(f"{s:<24}EQU    ${a:04X}" + (f"   ; {self.fix_names(c)}" if c else ""))
        open(os.path.join(src, "ram.inc"), "w", encoding="utf-8").write("\n".join(inc) + "\n")
        main = [self.comment_line(t) for t in self.TITLE] + ["", '        INCLUDE "ram.inc"', "",
                f"        ORG    ${self.BASE:04X}", ""]
        main += [f'        INCLUDE "{f}"' for f, _ in parts] + ["", "        END"]
        open(os.path.join(src, "main.asm"), "w", encoding="utf-8").write("\n".join(main) + "\n")
        self.report(len(parts))

    def report(self, files):
        auto = [n for n in self.name.values() if re.fullmatch(r"(sub|h|dat)_[0-9A-F]{4}", n)]
        loc = sum(1 for n in self.name.values() if re.fullmatch(r"loc_[0-9A-F]{4}", n))
        ram = sum(1 for a in self.ramrefs if a not in self.notes.ram and a not in self.HW
                  and not self.ram_sym(a).startswith("$"))
        done = sum(1 for a in self.ins if a in self.notes.comment)
        print(f"{self.cpu}: files={files} instructions={len(self.ins)} labels={len(self.name)} "
              f"auto_named={len(auto)} loc={loc} auto_ram={ram} "
              f"commented={done} ({100 * done // len(self.ins)}%) headers={len(self.notes.header)}")
        for p in self.notes.problems:
            print("PROBLEM", p)


class Main(Gen):
    cpu, image, BASE, END = "main", "maincpu_6000.bin", 0x6000, 0x10000
    TITLE = ["Mikie (Konami GX469, 1984) 메인 CPU 프로그램 - 6809, $6000-$FFFF",
             "빌드: python3 -I tools/build.py   (lwasm 문법, 이름과 주석은 정적 분석에 따른 해석)"]
    HW = {0x2000: "IO_COIN1", 0x2001: "IO_COIN2", 0x2002: "IO_SOUNDON", 0x2003: "IO_END", 0x2006: "IO_FLIP",
          0x2007: "IO_IRQ_ENABLE", 0x2100: "IO_WATCHDOG", 0x2200: "IO_PALBANK", 0x2300: "IO_2300",
          0x2400: ("IO_SYSTEM", "IO_SOUNDLATCH"), 0x2401: "IO_P1", 0x2402: "IO_P2", 0x2403: "IO_DSW3",
          0x2500: "IO_DSW1", 0x2501: "IO_DSW2", 0x2800: "SPRITERAM", 0x3800: "COLORRAM", 0x3C00: "VIDEORAM"}
    BRANCH = re.compile(r"^L?B(RA|SR|CC|CS|EQ|GE|GT|HI|LE|LS|LT|MI|NE|PL|VC|VS|RN|HS|LO)$")
    NOVALUE = {"TFR", "EXG", "PSHS", "PULS", "PSHU", "PULU"}

    OBJ = {0: "on", 2: "state", 4: "x", 6: "y", 8: "tile", 9: "attr", 0x0A: "anim", 0x0C: "animt", 0x0D: "dir",
           0x10: "ix", 0x28: "on2", 0x2C: "x2", 0x2E: "y2", 0x30: "tile2", 0x31: "attr2"}

    def prepare(self):
        """메시지와 애니메이션 데이터를 줄 단위로 나눈다"""
        nt = self.notes
        for a, (n, color) in nt.msgs.items():
            for i in range(n):
                self.message(self.word(a + 2 * i), color)
        for a, color in nt.msg1.items():
            self.message(a, color)
        for a in [self.word(t + 2 * i) for t, n in nt.anims.items() for i in range(n)] + sorted(nt.anim1):
            while a not in self.extra and self.BASE <= a < self.END - 6 and a not in self.ptr:
                b = self.rom[a - self.BASE:a - self.BASE + 4]
                self.extra[a] = (4, "FCB    " + ",".join(f"${c:02X}" for c in b),
                                 f"타일 {b[0]:02X}/{b[2]:02X}, 속성 {b[1]:02X}, {b[3] & 127}프레임")
                if b[3] & 0x80:
                    t = self.word(a + 4)
                    self.ref(t, "tdata", a)
                    self.extra[a + 4] = (2, f"FDB    @{t:04X}", "  다음 프레임")
                    a = t
                else:
                    a += 4

    def message(self, a, color):
        while True:
            if a in self.extra:
                return
            v = self.word(a)
            self.extra[a] = (2, f"FDB    ${v:04X}", "화면 위치")
            a += 2
            if color:
                self.extra[a] = (1, f"FCB    ${self.byte(a):02X}", "색 속성")
                a += 1
            b = a
            while self.byte(b) not in (0x3F, 0x2F):
                b += 1
            end = self.byte(b)
            bs = self.rom[a - self.BASE:b + 1 - self.BASE]
            text = "".join(" " if c in (0, 0x40) else chr(c) if 0x30 <= c < 0x5B else "·" for c in bs[:-1])
            first = True
            for m in re.finditer(rb"[\x21\x23-\x3f\x40-\x5f]+|[^\x21\x23-\x3f\x40-\x5f]+", bs):
                g, at = m.group(), a + m.start()
                printable = 0x21 <= g[0] <= 0x5F and g[0] != 0x22
                step = 24 if printable else 12
                for i in range(0, len(g), step):
                    h = g[i:i + step]
                    body = 'FCC    "' + h.decode() + '"' if printable else "FCB    " + ",".join(f"${c:02X}" for c in h)
                    self.extra[at + i] = (len(h), body, f"글자: {text!r}" if first else "")
                    first = False
            a = b + 1
            if end == 0x3F:
                return

    def dp(self, a):
        return next(v for s, e, v in self.dps if s <= a <= e)

    def auto_ram(self, v):
        if v >> 8 == 0x29:
            return f"dp_{v & 255:02X}"
        if 0x2C00 <= v < 0x2FB8:            # 객체 0-16, $38바이트씩 (두 번째 스프라이트는 +$28)
            n, off = divmod(v - 0x2C00, 0x38)
            return f"obj{n}_{self.OBJ.get(off, f'{off:02X}')}"
        if 0x2FB8 <= v < 0x30D8:            # 작은 객체 0-8, $20바이트씩
            n, off = divmod(v - 0x2FB8, 0x20)
            return f"sub{n}_{self.OBJ.get(off, f'{off:02X}')}"
        if 0x3800 <= v < 0x3C00:
            return f"cram_{v:04X}"
        if 0x3C00 <= v < 0x4000:
            return f"vram_{v:04X}"
        return f"ram_{v:04X}" if 0x2800 <= v < 0x4000 else f"${v:04X}"

    def postbyte(self, a):
        b = self.ins[a][0]
        return b[2] if b[0] in (0x10, 0x11) else b[1]

    def operand_value(self, a):
        b, text = self.ins[a]
        mn, _, op = text.partition(" ")
        op = op.strip()
        if not op or mn in self.NOVALUE:
            return None
        if self.BRANCH.match(mn):
            t = int(op, 16)
            return ("call" if mn.endswith("BSR") else "jump", t) if self.inrom(t) else None
        if op.startswith("#"):
            v = int(op[1:], 16) & 0xFFFF
            if a in self.notes.numeric:
                return None
            if mn in ("LDX", "LDY", "LDU", "LDS") or a in self.notes.pointer:
                return ("imm", v) if 0x2800 <= v < 0x4000 or 0x6000 <= v < 0xFFF0 else None
            if mn in ("CMPX", "CMPY", "CMPU"):
                return ("cmp", v) if 0x6000 <= v < 0xFFF0 or v in self.notes.ram else None
            return None
        if op.startswith("<"):
            return ("dp", self.dp(a) << 8 | int(op[1:], 16))
        m = re.fullmatch(r"\[?(-?0x[0-9a-f]+)\]?", op)
        if m:
            v = int(m.group(1), 16) & 0xFFFF
            kind = {"JSR": "call", "JMP": "jump"}.get(mn, "ext")
            return ("ext" if op.startswith("[") else kind, v)
        m = re.fullmatch(r"\[?(-?0x[0-9a-f]+),(PCR|[XYUS])\]?", op)
        if m:
            v, pb = int(m.group(1), 16), self.postbyte(a)
            if m.group(2) == "PCR":
                return ("pcr", v & 0xFFFF)
            if pb & 0x80 and pb & 0x0F == 0x09 and (v >= 0x2800 or v < -0x1000):
                return ("idx", v & 0xFFFF)
        return None

    def asm(self, a):
        b, text = self.ins[a]
        mn, _, op = text.partition(" ")
        op = op.strip()
        wr = mn.startswith("ST") or mn == "CLR"
        if not op:
            return mn, ""
        if mn in self.NOVALUE:
            return mn, ",".join(re.split(r"[ ,]+", op))
        v = self.operand_value(a)
        if self.BRANCH.match(mn):
            return mn, self.rom_sym(int(op, 16) & 0xFFFF)
        if op.startswith("#"):
            n = int(op[1:], 16)
            if v and (not self.inrom(v[1]) or v[1] in self.name):
                return mn, "#" + self.sym(v[1])
            width = 4 if len(b) - (2 if b[0] in (0x10, 0x11) else 1) == 2 else 2
            return mn, f"#${n & (16 ** width - 1):0{width}X}"
        if op.startswith("<"):
            return mn, "<" + self.ram_sym(v[1], wr)
        if re.fullmatch(r"-?0x[0-9a-f]+", op):
            t = v[1]
            return mn, (">" if t >> 8 in (self.dp(a), 0) else "") + self.sym(t, wr)
        if re.fullmatch(r"\[-?0x[0-9a-f]+\]", op):
            return mn, "[" + self.sym(v[1]) + "]"
        ind = op.startswith("[")
        inner = op[1:-1] if ind else op
        off, reg = inner.split(",", 1)
        pb = self.postbyte(a)
        if re.fullmatch(r"-?0x[0-9a-f]+", off):
            n = int(off, 16)
            if reg == "PCR":
                prefix, disp = "<" if pb & 0x0F == 0x0C else ">", self.rom_sym(n & 0xFFFF)
            else:
                prefix = "<<" if not pb & 0x80 else "<" if pb & 0x0F == 0x08 else ">"
                if v and v[0] == "idx":
                    disp = self.sym(v[1])
                else:
                    disp = ("-" if n < 0 else "") + (f"${abs(n):02X}" if abs(n) > 9 else str(abs(n)))
            inner = f"{prefix}{disp},{reg}"
        return mn, "[" + inner + "]" if ind else inner

    def fill(self, a, n):
        size = "$FFF0-*" if a + n == 0xFFF0 else n      # 빈 공간: 코드가 늘면 줄어든다
        return f"FILL   ${self.byte(a):02X},{size}"

    def string(self, a, n):
        bs = self.rom[a - self.BASE:a - self.BASE + n]
        if all(32 <= c < 127 for c in bs):
            for d in "\"'|~":
                if d not in bs.decode():
                    return "FCC    " + d + bs.decode() + d
        return "FCB    " + ",".join(f"${c:02X}" for c in bs)


class Sound(Gen):
    cpu, image, BASE, END = "sound", "audiocpu_0000.bin", 0, 0x2000
    big, FCB, FDB, STAR = False, "DB", "DW", ";"
    TITLE = ["Mikie (Konami GX469, 1984) 사운드 CPU 프로그램 - Z80, $0000-$1FFF",
             "빌드: python3 -I tools/build.py   (이름과 주석은 정적 분석에 따른 해석)"]
    HW = {0x8000: "SN1_LATCH", 0x8001: "IO_8001", 0x8002: "SN1_WRITE", 0x8003: "SOUND_CMD", 0x8004: "SN2_WRITE",
          0x8005: "SOUND_TIMER", 0x8079: "IO_8079", 0xA003: "IO_A003"}
    # 음악 데이터 명령: 코드 -> (매개변수 바이트 수, 설명)
    SONG_TABLE, SONG_COUNT, SONG_END, KEYS = 0x088C, 116, 0x1C1D, 0x05B7
    OPS = {1: (1, "조(음높이 표)"), 2: (1, "빠르기(한 칸의 틱 수)"), 3: (1, "음색"), 4: (0, "감쇠 없음"),
           5: (0, "감쇠: 한 칸 걸러"), 6: (0, "감쇠: 매 칸"), 7: (0, "주기 -1 켜기"), 8: (0, "주기 -1 끄기"),
           9: (2, "정지 요청이 없으면 이동"), 0x0A: (0, "음량 감쇠 5"), 0x0B: (0, "음량 감쇠 4"),
           0x0C: (0, "음량 감쇠 3"), 0x0D: (0, "음량 감쇠 2"), 0x0E: (0, "음량 감쇠 1"),
           0x0F: (0, "음량 감쇠 0(최대)"), 0x10: (0, "음량 감쇠 15(무음)"), 0x19: (0, "곡 끝")}
    OPS.update({0x11 + i: (2, f"{i + 1}번 되돌아가기") for i in range(8)})

    def auto_ram(self, v):
        return f"ram_{v:04X}" if 0x4000 <= v < 0x4400 else f"${v:04X}"

    def prepare(self):
        """곡 포인터가 가리키는 데이터를 명령 단위로 나눈다"""
        for i in range(self.SONG_COUNT):
            self.ptr.setdefault(self.SONG_TABLE + 2 * i, False)
        todo = [self.word(self.SONG_TABLE + 2 * i) for i in range(self.SONG_COUNT)]
        self.songs, seen = set(todo), set()
        starts = set(todo)
        while todo:
            a = todo.pop()
            while a not in seen and self.SONG_TABLE + 2 * self.SONG_COUNT <= a < self.SONG_END:
                seen.add(a)
                b = self.byte(a)
                if b >= 0x20:
                    a += 1
                    continue
                if b not in self.OPS:
                    self.notes.problems.append(f"bad music byte {b:02X} at {a:04X}")
                    break
                n = self.OPS[b][0]
                if n == 2:
                    t = self.word(a + 1)
                    starts.add(t)
                    todo.append(t)
                    self.ref(t, "tdata", a)
                seen.update(range(a, a + 1 + n))
                a += 1 + n
                if b == 0x19:
                    break
        self.song_bytes = seen
        a = self.SONG_TABLE + 2 * self.SONG_COUNT
        while a < self.SONG_END:
            if a not in seen:
                a += 1
                continue
            b = self.byte(a)
            if b >= 0x20:
                n = 1
                while n < 8 and a + n in seen and a + n not in starts and self.byte(a + n) >= 0x20 \
                        and a + n not in self.notes.header and a + n not in self.notes.labels:
                    n += 1
                bs = [self.byte(a + i) for i in range(n)]
                note = " ".join(("0" if not c & 31 else str(c & 31)) + "/" + str(1 << (c >> 5) - 1) for c in bs)
                self.extra[a] = (n, "DB     " + ",".join(f"${c:02X}" for c in bs), "음/길이: " + note)
                a += n
                continue
            n, text = self.OPS.get(b, (0, "?"))
            if n == 2:
                self.extra[a] = (1, f"DB     ${b:02X}", text)
                self.extra[a + 1] = (2, f"DW     @{self.word(a + 1):04X}", "  이동할 곳")
            elif n == 1:
                self.extra[a] = (2, f"DB     ${b:02X},${self.byte(a + 1):02X}", f"{text}: {self.byte(a + 1)}")
            else:
                self.extra[a] = (1, f"DB     ${b:02X}", text)
            a += 1 + n

    def operand_value(self, a):
        text = self.ins[a][1]
        mn, _, op = text.partition(" ")
        m = re.search(r"0x([0-9a-f]+)", op)
        if not m or a in self.notes.numeric or mn in ("RST", "IM", "BIT", "SET", "RES"):
            return None
        if "IX+" in op or "IY+" in op or "IX-" in op:
            return None
        v = int(m.group(1), 16)
        if mn in ("JP", "JR", "DJNZ"):
            return ("jump", v)
        if mn == "CALL":
            return ("call", v)
        if mn == "LD" and "(0x" in op:
            return ("ext", v)
        if mn == "LD" and re.match(r"(BC|DE|HL|SP|IX|IY),0x", op):
            if a in self.notes.pointer or self.KEYS <= v < 0x2000 or 0x4000 <= v < 0x4400 and not op.startswith("BC"):
                return ("imm", v)
        return None

    def asm(self, a):
        text = self.ins[a][1]
        mn, _, op = text.partition(" ")
        op = op.strip().replace("AF_", "AF'")
        v = self.operand_value(a)
        wide = len(self.ins[a][0]) >= 3 and re.match(r"(BC|DE|HL|SP|IX|IY),", op) or "(0x" in op

        def one(m):
            n = int(m.group(1), 16)
            if v:
                return self.sym(n, op.startswith("("))
            if mn in ("BIT", "SET", "RES") and m.start() == 0:
                return str(n)
            return f"${n:04X}" if wide else f"${n:02X}"
        return mn, re.sub(r"0x([0-9a-f]+)", one, op)

    def fill(self, a, n):
        return f"DS     {'$2000-*' if a + n == 0x2000 else n},${self.byte(a):02X}"

    def string(self, a, n):
        return "DB     " + ",".join(f"${self.byte(a + i):02X}" for i in range(n))


CPUS = {"main": Main, "sound": Sound}
if __name__ == "__main__":
    for c in sys.argv[1:] or CPUS:
        CPUS[c]().write()
