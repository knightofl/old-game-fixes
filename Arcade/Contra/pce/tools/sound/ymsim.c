/* YM2151의 간단한 모형. driver.c 가 찍은 레지스터 기록(틱 레지스터 값)을 채널 하나만 소리로 만들어 프레임마다 잰다.
 * 사용법: ymsim 기록 채널 프레임수 [raw 파일]  ->  프레임마다: rms 주기(표본) 상관 영점통과수 한 주기의 파형 32점(-99..99)
 * 표본 = 3579545 / 64 Hz, 틱 = 112 표본(2.0025 ms), 프레임 = 59.82 Hz */
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#define FS (3579545.0 / 64)
typedef struct { int dt1, mul, tl, ks, ar, d1, d2, dt2, sl, rr, on, st; double a, ph; } op;    /* a = 감쇠 0-1023, 단위 3/32 dB */
static op o[4]; static int con, fb, kc, kf, pan = 3; static double f1, f2;                     /* 순서: M1 M2 C1 C2 */
static const int semi[16] = { 1, 2, 3, 3, 4, 5, 6, 6, 7, 8, 9, 9, 10, 11, 12, 12 };
static double speed(int R) { return R < 4 ? 0 : 18643.0 * (4 + (R & 3)) / 8 * pow(2, (R >> 2) - 11); }
static double rate(const op *p, int r) { if (!r) return 0; int R = 2 * r + ((kc >> 2) >> (3 - p->ks)); return speed(R > 63 ? 63 : R); }
static void wr(int r, int v, int ch)
{
    if (r == 8) { if ((v & 7) == ch) { static const int bit[4] = { 3, 5, 4, 6 };
        for (int i = 0; i < 4; i++) { int k = v >> bit[i] & 1; if (k && !o[i].on) { o[i].st = 0; o[i].ph = 0; } if (!k && o[i].on) o[i].st = 3; o[i].on = k; } } return; }
    if (r < 0x20 || (r & 7) != ch) return;
    op *p = &o[r >> 3 & 3];
    switch (r >> 5) {
    case 1: if (r < 0x28) { con = v & 7; fb = v >> 3 & 7; pan = v >> 6; } else if (r < 0x30) kc = v & 127; else if (r < 0x38) kf = v >> 2; break;
    case 2: p->dt1 = v >> 4 & 7; p->mul = v & 15; break;
    case 3: p->tl = v & 127; break;
    case 4: p->ks = v >> 6; p->ar = v & 31; break;
    case 5: p->d1 = v & 31; break;
    case 6: p->dt2 = v >> 6; p->d2 = v & 31; break;
    case 7: p->sl = v >> 4; p->rr = v & 15; break; }
}
static double env(op *p)
{
    const double dt = 1 / FS;
    if (p->st == 0) { double s = rate(p, p->ar); if (s >= speed(60)) p->a = 0; else p->a -= (p->a + 1) * s / 16 * dt; if (p->a <= 0.5) { p->a = 0; p->st = 1; } }
    else if (p->st == 1) { p->a += rate(p, p->d1) * dt; if (p->a >= (p->sl == 15 ? 992 : p->sl * 32)) p->st = 2; }
    else if (p->st == 2) p->a += rate(p, p->d2) * dt;
    else p->a += rate(p, 2 * p->rr + 1) * dt;
    if (p->a > 1023) p->a = 1023;
    return p->a >= 1000 ? 0 : pow(10, -(p->a * .09375 + p->tl * .75) / 20);
}
static double run(void)
{
    static const double dt2[4] = { 0, 600, 781, 950 };
    double base = 440 * pow(2, (kc >> 4) - 4 + (semi[kc & 15] - 9 + kf / 64.0) / 12), e[4], s[4];
    for (int i = 0; i < 4; i++) { op *p = &o[i]; e[i] = env(p); double d = (p->dt1 & 3) * .35 * (p->dt1 & 4 ? -1 : 1);
        p->ph += (base * pow(2, dt2[p->dt2] / 1200) + d) * (p->mul ? p->mul : .5) / FS; p->ph -= floor(p->ph); }
#define S(i, m) (e[i] * sin(2 * M_PI * (o[i].ph + (m))))
#define M4 4.0                                          /* 변조 최대 = 8 파이 */
    s[0] = S(0, fb ? (f1 + f2) / 2 * pow(2, fb - 6) : 0); f2 = f1; f1 = s[0];
    double m1 = s[0] * M4;
    switch (con) {
    case 0: s[2] = S(2, m1); s[1] = S(1, s[2] * M4); return S(3, s[1] * M4);
    case 1: s[2] = S(2, 0); s[1] = S(1, m1 + s[2] * M4); return S(3, s[1] * M4);
    case 2: s[2] = S(2, 0); s[1] = S(1, s[2] * M4); return S(3, m1 + s[1] * M4);
    case 3: s[2] = S(2, m1); s[1] = S(1, 0); return S(3, (s[1] + s[2]) * M4);
    case 4: return S(2, m1) + S(3, S(1, 0) * M4);
    case 5: return S(2, m1) + S(1, m1) + S(3, m1);
    case 6: return S(2, m1) + S(1, 0) + S(3, 0);
    default: return s[0] + S(1, 0) + S(2, 0) + S(3, 0); }
}
int main(int c, char **v)
{
    FILE *f = fopen(v[1], "r"); int ch = atoi(v[2]), nf = atoi(v[3]), n = nf * FS / 59.82 + 4000, i = 0, r, x; long t; float *b = calloc(n + 1, 4);
    for (int k = 0; k < 4; k++) o[k].a = 1023, o[k].st = 3, o[k].tl = 127;
    int more = fscanf(f, "%ld %x %x", &t, &r, &x) == 3;
    for (i = 0; i < n; i++) { while (more && t * 112 <= i) { wr(r, x, ch); more = fscanf(f, "%ld %x %x", &t, &r, &x) == 3; } b[i] = run() * (pan ? 1 : 0); }
    if (c > 4) { FILE *g = fopen(v[4], "wb"); for (i = 0; i < n; i++) { short s = b[i] * 7000; fwrite(&s, 2, 1, g); } fclose(g); }
    int m = n / 2; float *d = malloc(m * 4); for (i = 0; i < m; i++) d[i] = (b[2 * i] + b[2 * i + 1]) / 2;     /* 음높이를 찾을 때는 절반의 표본으로 */
    const double fr = FS / 2 / 59.82;
    for (int k = 0; k < nf; k++) {
        int a = k * fr, W = fr, z = 0; double e = 0, mean = 0; for (i = 0; i < W; i++) mean += d[a + i]; mean /= W;
        for (i = 0; i < W; i++) { e += (d[a + i] - mean) * (d[a + i] - mean); z += i && (d[a + i] > mean) != (d[a + i - 1] > mean); }
        double rms = sqrt(e / W), best = 0; int bl = 0; static double cor[800];
        if (rms > 1e-5) { for (int l = 6; l < 700; l++) { double sxy = 0, sx = 0, sy = 0; for (i = 0; i < W && a + i + l < m; i++) { double p = d[a + i] - mean, q = d[a + i + l] - mean; sxy += p * q; sx += p * p; sy += q * q; } cor[l] = sxy / sqrt(sx * sy + 1e-12); }
            int l0 = 7; while (l0 < 690 && cor[l0] > 0) l0++;                     /* 첫 영점 뒤부터 */
            for (int l = l0; l < 699; l++) if (cor[l] > best) best = cor[l];
            for (int l = l0; l < 699; l++) if (cor[l] > best * .93 && cor[l] >= cor[l - 1] && cor[l] >= cor[l + 1]) { bl = l; break; } }
        double per = bl; if (bl) { double y0 = cor[bl - 1], y1 = cor[bl], y2 = cor[bl + 1], q = y0 - 2 * y1 + y2; if (q < 0) per = bl + .5 * (y0 - y2) / q; }
        printf("%.5f %.3f %.3f %d", rms, per * 2, bl ? cor[bl] : 0, z);
        if (bl) { double w[32] = { 0 }, mx = 1e-9; int N = W / per; if (N < 1) N = 1; if (N > 8) N = 8; for (i = 0; i < 32 * N; i++) for (int s = 0; s < 8; s++) { double p = a + per * (i + s / 8.0) / 32; int q = p; double u = p - q; if (q + 1 < m) w[i % 32] += d[q] * (1 - u) + d[q + 1] * u; }
            for (i = 0; i < 32; i++) if (fabs(w[i]) > mx) mx = fabs(w[i]); for (i = 0; i < 32; i++) printf(" %d", (int)lrint(w[i] / mx * 99)); }
        puts(""); }
}
