"""줄마다 스프라이트가 몇 칸 넘치는가. 사용법: python3 -I pce/test/spr.py runtime/spr_x.bin ..   칸 = 16점 폭, 한 줄에 16칸이 한계"""
import sys, struct, collections
W = 256 + (0x7E00 - 0x4380)
for fn in sys.argv[1:]:
    d = open(fn, "rb").read(); N = 2 + W * 2; res = collections.Counter(); mx = 0; satmax = 0; fr = 0; wh = collections.Counter()
    for o in range(0, len(d) - N + 1, N):
        fr += 1; w = struct.unpack(f"<{W + 1}H", d[o:o + N])[1:]; sat = [w[i * 4:i * 4 + 4] for i in range(64)]; now = [0] * 240; trim = [0] * 240; emp = {}; dn = dt = need = 0; n_ = 0; ex = 0
        def empty(p):
            if p not in emp: a = 256 + p * 32 - 0x4380; emp[p] = not any(w[a:a + 64]) if a >= 256 else True
            return emp[p]
        for y, x, p, at in sat:
            y = (y & 1023) - 64; x = (x & 1023) - 32; cx = 2 if at & 256 else 1; cy = (1, 2, 4, 4)[at >> 12 & 3]; p = p >> 1 << 1 & 0x7FE if 0 else p & 0x7FE
            if y <= -64 or y >= 240: continue
            n_ += 1; pc = p >> 1; hud = 0x4380 <= pc * 64 < 0x4700
            for r in range(cy):
                rr = cy - 1 - r if at & 0x8000 else r; live = sum(0 if empty((pc + rr * 2 + c) * 2) else 1 for c in range(cx))
                for l in range(max(0, y + r * 16), min(240, y + r * 16 + 16)):
                    need += live; dn_ = max(0, min(live, now[l] + cx - 16)); dn += dn_; now[l] += cx; dt += max(0, min(live, trim[l] + live - 16)); trim[l] += live
                    if dn_: wh["점수 줄" if l < 16 else "그 아래"] += dn_
        res["need"] += need; res["now"] += dn; res["trim"] += dt; res["fn"] += dn > 0; res["ft"] += dt > 0; mx = max(mx, max(now)); satmax = max(satmax, n_)
    print(f"{fn[-12:]}: 그림 {fr} | 지금: 넘친 그림 {res['fn']/fr:.1%}, 빠진 칸줄 {res['now']/max(1,res['need']):.2%} {dict(wh)} | 빈 칸 제거: {res['ft']/fr:.1%}, {res['trim']/max(1,res['need']):.2%} | 한 줄 최대 {mx}칸, 표 최대 {satmax}")
