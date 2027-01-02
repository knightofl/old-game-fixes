#!/usr/bin/env python3
"""Compare the declarations of every function over all pseudocode files of the main CPU (return type and parameter types). Prints functions declared in different ways."""
import glob, os, re
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); D = {}
def norm(p):
    p = re.sub(r"\b(static|extern|inline|_Noreturn|struct|volatile|const)\b", "", re.sub(r"/\*.*?\*/", "", p)).strip()
    arr = "[" in p; p = re.sub(r"\[.*?\]", "", p); m = re.match(r"(\w+)\s*(\**)\s*\w*\s*$", p); return (m[1] + m[2] + ("*" if arr else "")) if m else re.sub(r"\s+", " ", p)
for f in sorted(glob.glob(ROOT + "/analysis/pseudocode/0*.c")) + [ROOT + "/analysis/pseudocode/contra.h"]:
    t = re.sub(r"/\*.*?\*/", "", open(f).read(), flags=re.S); t = re.sub(r"^\s*#.*$", "", t, flags=re.M)
    for m in re.finditer(r"(?:^|(?<=[;}\n]))[ \t]*((?:(?:static|extern|inline|_Noreturn|const|struct) )*)(void|bool|u8|s8|u16|s16|u32|int|obj|[a-z]\w+) ((?:\**\w+\s*\([^(){};]*\)|\**\w+(?:\[[^\]]*\])*)(?:\s*,\s*(?:\**\w+\s*\([^(){};]*\)|\**\w+(?:\[[^\]]*\])*))*)\s*(?=[;{])", t):
        if m[2] in ("return", "else", "case", "goto"): continue
        for d in re.finditer(r"(\**)(\w+)\s*\(([^()]*)\)", m[3]):
            if not re.search(r"\b(void|u8|s8|u16|s16|obj|int|bool|\w+ \*?\w+)\b", d[3]): continue
            ps = [] if d[3].strip() in ("", "void") else [norm(x) for x in re.split(r",(?![^\[]*\])", d[3])]
            if any(re.match(r"\d|.*->", x) for x in ps): continue
            D.setdefault(d[2], {}).setdefault((m[2] + d[1], tuple(ps)), set()).add(os.path.basename(f)[:20])
n = 0
for k, v in sorted(D.items()):
    if len(v) > 1:
        n += 1; print(k, " | ".join(f"{r}({', '.join(p)}) {'/'.join(sorted(s))}" for (r, p), s in v.items()))
print(len(D), "functions,", n, "declared in different ways")
