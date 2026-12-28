#!/usr/bin/env python3
"""IDA DB에서 뽑은 JSON과 디스어셈블 소스를 합쳐 Ghidra로 옮길 모델을 만든다.

사용법: python3 -I make_model.py ida.json disassembly-source/banks 출력.json
이름·주석·함수 범위·명령 위치는 IDA DB가 기준이다. 자료의 구획, 심볼 피연산자(뱅크 간 대상 포함), RAM·BIOS
이름표는 소스에서 읽는다. IDA DB에는 이것들이 표시용 글자로만 들어 있기 때문이다.
"""
import collections
import json
import re
import sys
from pathlib import Path

ida = json.load(open(sys.argv[1], encoding="utf-8"))
SRC = Path(sys.argv[2])
WIN = [0x4000] + [0x6000, 0x8000, 0xA000] * 5
CART = "KK2CART"                       # 다른 슬롯의 동반 카트리지


def space(bank):
    return "" if bank < 4 else f"BANK{bank:02d}"


def g(ea):                             # IDA 주소 -> [Ghidra 공간, CPU 주소]
    bank, cpu = (ea - 0x100000) >> 16, ea & 0xFFFF
    return [space(bank), cpu]


def num(s):
    s = s.strip()
    return int(s[:-1], 16) if s[-1] in "hH" else int(s, 0)


def default(bank, cpu):                # Ghidra가 뱅크를 모르고 정하는 대상
    return [space(bank) if WIN[bank] <= cpu < WIN[bank] + 0x2000 else "", cpu]


ram, ramlist = {}, []
for f in ("msx.inc", "ram.inc"):
    for m in re.finditer(r"(?m)^(\w+):\s+equ\s+(\w+)\s*(?:;\s*(.*))?$", (SRC / f).read_text(encoding="utf-8")):
        ram[m[1]] = ["", num(m[2])]
        ramlist.append(["", num(m[2]), m[1], m[3] or ""])

insn = {ea: size for ea, size, _ in ida["code"]}
refs, data, inline, skipped = [], [], [], []
extra = {}                             # equ로만 있는 이름
for bank in range(16):
    text = (SRC / f"bank{bank:02d}.asm").read_text(encoding="utf-8")
    start = re.search(r"(?m)^\s+org\s", text).end()
    sym, late = dict(ram), {}
    for m in re.finditer(r"(?m)^(\w+):\s+equ\s+(\S+)[ \t]*(?:;[ \t]*(.*))?$", text[:start]):
        note = m[3] or ""
        if e := re.fullmatch(r"([A-Za-z_]\w*)([-+]\d+)", m[2]):      # 다른 라벨에서 계산한 이름
            late[m[1]] = (e[1], int(e[2]))
            continue
        if b := re.match(r"bank (\d+)", note):
            sym[m[1]] = [space(int(b[1])), num(m[2])]
        elif "동반 카트리지" in note:
            sym[m[1]] = [CART, num(m[2])]
            extra[m[1]] = [CART, num(m[2]), m[1], note]
        else:
            try:
                sym[m[1]] = ["", num(m[2])]
            except ValueError:
                skipped.append([bank, "equ", m[0]])
                continue
            extra[m[1]] = ["", num(m[2]), m[1], note]
    lines, pend = [], []
    for l in text[start:].split("\n"):
        if m := re.match(r"(\w+):$", l):
            pend.append(m[1])
            continue
        q = re.match(r'((?:[^";]|"[^"]*")*)(;.*)?$', l)
        a = re.match(r";\s*([0-9A-F]{4})(?:\s|$)", q[2] or "")
        if not q[1].strip() or not a:
            continue
        cpu = int(a[1], 16)
        for p in pend:
            sym[p] = [space(bank), cpu]
        pend = []
        lines.append((cpu, q[1].strip()))
    for name, (base, off) in late.items():
        sym[name] = [sym[base][0], sym[base][1] + off]
        extra[name] = sym[name] + [name, f"{base}{off:+d}"]
    for i, (cpu, code) in enumerate(lines):
        end = lines[i + 1][0] if i + 1 < len(lines) else WIN[bank] + 0x2000
        ea = 0x100000 + bank * 0x10000 + cpu
        op, _, rest = code.partition(" ")
        args = [x.strip() for x in re.findall(r'(?:[^,"]|"[^"]*")+', rest)]
        if ea not in insn:
            if op == "dw":
                assert end - cpu == 2 * len(args), code
                if any(re.match(r"[A-Za-z_]\w*", x) for x in args):
                    for k, x in enumerate(args):
                        m = re.fullmatch(r"([A-Za-z_]\w*)\s*(?:([-+])\s*(\w+))?", x)
                        if m and m[1] in sym:
                            off = (num(m[3]) if m[2] == "+" else -num(m[3])) if m[2] else 0
                            data.append([space(bank), cpu + 2 * k, "ptr", 1])
                            refs.append([space(bank), cpu + 2 * k, 0, "DATA", *sym[m[1]], off, m[1], 0])
                        else:
                            data.append([space(bank), cpu + 2 * k, "word", 1])
                            if not re.fullmatch(r"\d\w*", x):
                                skipped.append([bank, hex(cpu), code])
                else:
                    data.append([space(bank), cpu, "word", len(args)])
            else:
                data.append([space(bank), cpu, "byte", end - cpu])
            continue
        if op == "call" and ea + insn[ea] not in insn and cpu + insn[ea] < WIN[bank] + 0x2000:
            inline.append([space(bank), cpu])
        for k, x in enumerate(args):
            body = x[1:-1] if x.startswith("(") and x.endswith(")") else x
            m = re.fullmatch(r"([A-Za-z_]\w*)\s*(?:([-+])\s*(\w+))?", body)
            if not m or m[1] not in sym:
                if any(w in sym for w in re.findall(r"[A-Za-z_]\w+", body)):
                    skipped.append([bank, hex(cpu), code])
                continue
            off = (num(m[3]) if m[2] == "+" else -num(m[3])) if m[2] else 0
            sp, base = sym[m[1]]
            target = [sp, base + off]
            if op in ("call", "jp", "jr", "djnz"):
                if m[1].startswith("run_") and m[1][4:] in sym:      # RAM으로 복사돼 도는 코드의 원본
                    target = list(sym[m[1][4:]])
                if target != default(bank, target[1]) or m[1].startswith("run_"):
                    refs.append([space(bank), cpu, k, "CALL" if op == "call" else "JUMP", *target, 0, "", len(args) > 1])
                continue
            kind = "DATA"
            if x.startswith("("):
                kind = "WRITE" if k == 0 and op == "ld" else "READ"
            refs.append([space(bank), cpu, k, kind, sp, base, off, m[1], 0])

model = dict(
    names=[g(ea) + [n] for ea, n in ida["names"]],
    comments=[g(ea) + [c] for ea, c in ida["cmts"]],
    plates=[g(ea) + ["\n".join(h)] for ea, h in ida["heads"]] + [g(f[0]) + [f[2]] for f in ida["funcs"] if f[2]],
    code=[g(ea) + [size] for ea, size, _ in ida["code"]],
    functions=[g(f[0]) + [[g(a) + [b - a] for a, b in f[1]]] for f in ida["funcs"]],
    data=data, refs=refs, inline=inline, ram=ramlist + list(extra.values()))
json.dump(model, open(sys.argv[3], "w", encoding="utf-8"), ensure_ascii=False)
print({k: len(v) for k, v in model.items()})
print("참조 종류", collections.Counter((r[3], bool(r[8])) for r in refs))
print("equ 전용 이름", [f"{v[0]}:{v[1]:04X} {v[2]}" for v in extra.values()])
print("옮기지 못한 식", len(skipped), skipped[:20])
