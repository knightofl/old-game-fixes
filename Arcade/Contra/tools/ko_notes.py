#!/usr/bin/env python3
"""노트(analysis/notes)의 영어 주석을 한글로 바꾸는 도구.
사용법: python3 -I tools/ko_notes.py split N      아직 영어인 주석 -> runtime/ko/partNN.tsv (번호, 종류, 원문; 반복되는 형식은 {1} {2} 자리표시)
        python3 -I tools/ko_notes.py check [NN]   runtime/ko/partNN.ko.tsv(번호, 번역)의 누락과 숫자/이름 보존 검사
        python3 -I tools/ko_notes.py apply        검사를 통과한 번역을 노트에 넣는다"""
import collections, glob, json, os, re, sys
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); W = ROOT + "/runtime/ko"
NUM = re.compile(r"\$?\b(?=[0-9A-F]*[0-9])[0-9A-F]+\b|\$[A-F]+\b"); HAN = re.compile("[가-힣]")
def entries():
    for p in sorted(glob.glob(ROOT + "/analysis/notes/*/*.notes")):
        L = open(p, encoding="utf-8").read().split("\n")
        for n, l in enumerate(L):
            if l[:2] not in ("C ", "H ", "R "): continue
            f = l.split(None, 3 if l[0] == "R" else 2); k = 3 if l[0] == "R" else 2
            if len(f) > k: yield p, n, l[0], f[k], l[:len(l) - len(f[k])]
def need(t): return not HAN.search(t) and re.search(r"(?<![\w$])[a-z]{2,}(?![\w(])", re.sub(r"\b[a-z0-9]+(?:_[a-z0-9]+)+\b", "", t))
def templ(t):
    v = []; return NUM.sub(lambda m: (v.append(m[0]), "{%d}" % len(v))[1], t), v
def keep(t):
    """번역에 그대로 남아야 하는 것: 자리표시, 숫자, 밑줄이 든 이름"""
    return collections.Counter(re.findall(r"\{\d+\}", t)) + collections.Counter(re.findall(r"\$[0-9A-F]+\b|\b[A-Za-z0-9]+(?:_[A-Za-z0-9]+)+\b|\b(?=[0-9A-F]*[0-9])[0-9A-F]{2,}\b", re.sub(r"\{\d+\}", "", t)))
def main():
    c = sys.argv[1]
    if c == "split":
        E = [(k, t) for _, _, k, t, _ in entries() if need(t)]; T = collections.defaultdict(set)
        for k, t in E: T[templ(t)[0]].add(t)
        items = []; seen = set()
        for k, t in E:
            u, v = templ(t); s = u if len(T[u]) >= 2 and v else t
            if s not in seen: seen.add(s); items.append((k, s))
        N = int(sys.argv[2]); tot = sum(len(s) + 12 for _, s in items); part = []; size = 0; n = 0; allm = {}
        def flush():
            nonlocal part, size, n
            open(f"{W}/part{n:02d}.tsv", "w").write("".join(f"{i}\t{k}\t{s}\n" for i, k, s in part)); part, size = [], 0; n += 1
        for i, (k, s) in enumerate(items):
            allm[i] = s; part.append((i, k, s)); size += len(s) + 12
            if size > tot / N and n < N - 1: flush()
        flush(); json.dump(allm, open(W + "/all.json", "w")); print(len(items), "texts", tot, "characters", n, "parts")
    elif c == "check":
        bad = 0
        for p in sorted(glob.glob(W + "/part??.tsv")):
            if len(sys.argv) > 2 and p[-6:-4] != sys.argv[2]: continue
            src = dict((l.split("\t")[0], l.rstrip("\n").split("\t")[2]) for l in open(p)); q = p[:-4] + ".ko.tsv"
            ko = dict(l.rstrip("\n").split("\t", 1) for l in open(q) if "\t" in l) if os.path.exists(q) else {}; m = [i for i in src if i not in ko]; e = []
            for i, t in ko.items():
                if i not in src: e.append(f"{i}: 원본에 없는 번호"); continue
                d = keep(src[i]) - keep(t)
                if d: e.append(f"{i}: 빠짐 {' '.join(d)} | {src[i][:90]} | {t[:90]}")
                elif not HAN.search(t) and len(src[i]) > 12: e.append(f"{i}: 한글 없음 | {t[:90]}")
            bad += len(m) + len(e); print(os.path.basename(p), len(src), "번역", len(ko), "빠진 번호", len(m), m[:8], "문제", len(e)); print("\n".join("   " + x for x in e[:25]))
        sys.exit(bool(bad))
    elif c == "apply":
        A = json.load(open(W + "/all.json")); ko = {}
        for q in glob.glob(W + "/part??.ko.tsv"):
            for l in open(q):
                if "\t" in l: i, t = l.rstrip("\n").split("\t", 1); ko[A[i]] = t.strip()
        F = collections.defaultdict(dict); miss = 0
        for p, n, k, t, head in entries():
            if not need(t): continue
            u, v = templ(t)
            if t in ko: r = ko[t]
            elif u in ko: r = re.sub(r"\{(\d+)\}", lambda m: v[int(m[1]) - 1], ko[u])
            else: miss += 1; continue
            F[p][n] = head + r
        for p, d in F.items():
            L = open(p, encoding="utf-8").read().split("\n")
            for n, l in d.items(): L[n] = l
            open(p, "w", encoding="utf-8").write("\n".join(L))
        print("바꾼 줄", sum(map(len, F.values())), "남은 줄", miss)
main()
