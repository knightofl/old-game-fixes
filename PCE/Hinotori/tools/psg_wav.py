"""shot.lua의 PSGLOG를 두 가지로 합성한다: 가상 AY 레지스터 그대로(MSX)와, 실제로 쓴 PC 엔진 PSG 값.
사용법: python3 -I psg_wav.py 기록.bin 출력앞이름 [첫프레임 끝프레임]   (출력앞이름_msx.wav, _pce.wav와 비교표)
합성 모델은 에뮬레이터 소스(references/pce-port-hardware.md)의 식을 따른 간단한 것이다."""
import array, math, struct, sys, wave
R, FS, OV, NF = 35, 44100, 4, 60
d = open(sys.argv[1], 'rb').read(); fr = [d[i:i + R] for i in range(0, len(d) - R + 1, R)]
if len(sys.argv) > 4: fr = fr[int(sys.argv[3]):int(sys.argv[4])]
SR = FS * OV; N = SR // NF
av = [0] + [10 ** (-(15 - v) * 3 / 20) for v in range(1, 16)]
pv = [0] + [10 ** (-(31 - v) * 1.5 / 20) for v in range(1, 32)]
SAW = [31,31,22,22,16,16,11,11,8,8,6,6,4,4,3,3,2,2,1,1,1,1,1,1] + [0] * 8
def ay():
    ph = [0.0] * 3; np_ = 0.0; lf = 1; e = 0.0; sh = 0
    for r in fr:
        if r[14]: e = 0.0; sh = r[13]
        ei = 1789772 / (16 * max(1, r[11] | r[12] << 8)) / SR
        per = [max(1, r[2 * c] | (r[2 * c + 1] & 15) << 8) for c in range(3)]
        inc = [1789772 / (16 * p) / SR for p in per]; ni = 1789772 / (16 * max(1, r[6] & 31)) / SR
        out = []
        for _ in range(N):
            e += ei; np_ += ni
            while np_ >= 1: np_ -= 1; lf = lf >> 1 | ((lf ^ lf >> 3) & 1) << 16
            k = int(e); lv = 15 - (k & 15) if (k < 16 or sh in (8,)) else 0
            s = 0.0
            for c in range(3):
                v = r[8 + c]; a = av[lv if v & 16 else v & 15]
                if not a: continue
                ph[c] += inc[c]
                t = 1.0 if r[7] >> c & 1 else (0.5 if inc[c] > .4 else float(ph[c] % 1 < .5))
                n = 1 if r[7] >> 3 + c & 1 else lf & 1
                s += a * t * n
            out.append(s)
        yield out
def pce():
    ph = [0.0] * 5; np_ = 0.0; lf = 1
    for r in fr:
        ch = [r[15 + 4 * c:19 + 4 * c] for c in range(5)]
        inc = [3579545 / (32 * ((c[0] | (c[1] & 15) << 8) or 4096)) / SR for c in ch]
        ni = 3579545 / (64 * max(1, 31 - (ch[4][3] & 31))) / SR
        out = []
        for _ in range(N):
            np_ += ni
            while np_ >= 1: np_ -= 1; lf = lf >> 1 | ((lf ^ lf >> 1 ^ lf >> 11 ^ lf >> 12 ^ lf >> 17) & 1) << 17
            s = 0.0
            for c in range(4):
                a = pv[ch[c][2] & 31]
                if a:
                    ph[c] += inc[c]; i = int(ph[c] * 32) & 31
                    s += a * (SAW[i] / 31 if c == 3 else i < 16)
            a = pv[ch[4][2] & 31]
            if a and ch[4][3] & 128: s += a * (lf & 1)
            out.append(s)
        yield out
def run(g, name):
    pcm = array.array('h'); rms = []; lp = 0.0; hp = 0.0
    for o in g:
        q = []
        for i in range(0, N - OV + 1, OV):
            v = sum(o[i:i + OV]) / OV
            hp += (v - hp) * .002; lp += (v - hp - lp) * .8; q.append(lp)
        rms.append(math.sqrt(sum(x * x for x in q) / len(q)))
        pcm.extend(max(-32767, min(32767, int(x * 11000))) for x in q)
    w = wave.open(name, 'wb'); w.setparams((1, 2, FS, 0, 'NONE', '')); w.writeframes(pcm.tobytes()); w.close()
    return rms
a, b = run(ay(), sys.argv[2] + '_msx.wav'), run(pce(), sys.argv[2] + '_pce.wav')
ma, mb = sum(a) / len(a), sum(b) / len(b)
co = sum((x - ma) * (y - mb) for x, y in zip(a, b)) / math.sqrt(sum((x - ma) ** 2 for x in a) * sum((y - mb) ** 2 for y in b) or 1)
db = sorted(20 * math.log10(y / x) for x, y in zip(a, b) if x > .02 and y > .001)
print(f'{sys.argv[2].split("/")[-1]}: 프레임 {len(a)} 평균 크기 MSX {ma:.3f} PCE {mb:.3f} 상관 {co:.3f} 프레임별 차이 dB 중앙 {db[len(db)//2]:+.1f} (10% {db[len(db)//10]:+.1f}, 90% {db[len(db)*9//10]:+.1f})  한쪽만 무음 {sum((x > .02) != (y > .02) for x, y in zip(a, b))}')
