#define _XOPEN_SOURCE 700
#define _DARWIN_C_SOURCE
#include <ucontext.h>
// replays recorded calls through the compiled pseudocode and compares memory and result. usage: pv ROM17A ROM18A TRACE...
#include "be.h"
#include <csetjmp>
#include <dlfcn.h>
#include <execinfo.h>
#include <csignal>
#include <cstdio>
#include <cstdlib>
#include <map>
#include <set>
#include <string>
#include <vector>
#include <sys/time.h>
#include <sys/wait.h>
#include <unistd.h>
#include "pv.h"
using namespace std;
extern "C" { extern int cur_bank; void unsupported(void); }
struct Regs { int A, B, X, Y, U, S, CC; int D() const { return A << 8 | B; } };
struct Sample { int bank, bank2, frame; Regs in, out; const uint8_t *before, *io; vector<pair<int, int>> diff; const char *file; };
static sigjmp_buf jb; static volatile int why; static bool tell; static void where_(void *u) { if (!tell) return; auto *c = (ucontext_t *)u; uint64_t *sp = (uint64_t *)c->uc_mcontext->__ss.__rsp; printf("   from"); int k = 0; for (int i = 0; i < 60 && k < 6; i++) { Dl_info di; if (dladdr((void *)sp[i], &di) && di.dli_sname && strstr(di.dli_fname, "pv")) printf(" %s+%ld", di.dli_sname, (long)(sp[i] - (uint64_t)di.dli_saddr)), k++; } puts(""); }
static void onsig(int s); static void onsig3(int s, siginfo_t *, void *u) { if (s == SIGSEGV || s == SIGBUS) where_(u); onsig(s); }
static void onsig(int s) { why = s; if (tell) { void *b[14]; int n = backtrace(b, 14); char **q = backtrace_symbols(b, n); printf("   sig%d", s); for (int i = 2; i < n && !strstr(q[i], "runone"); i++) { Dl_info di; dladdr(b[i], &di); printf(" < %s+%lx", di.dli_sname ? di.dli_sname : "?", (long)b[i] - (long)di.dli_fbase); } puts(""); } siglongjmp(jb, 1); } extern "C" void unsupported(void) { why = 99; siglongjmp(jb, 1); }
static uint8_t image[0x28000]; static bool ignore_[0x10000];
static vector<uint8_t *> files;
static Regs rr(const uint8_t *p) { return { p[0], p[1], p[2] << 8 | p[3], p[4] << 8 | p[5], p[6] << 8 | p[7], p[8] << 8 | p[9], p[10] }; }
static map<pair<int, int>, vector<Sample>> S;
static void load(const char *fn) { FILE *f = fopen(fn, "rb"); fseek(f, 0, 2); long n = ftell(f); rewind(f); uint8_t *d = (uint8_t *)malloc(n); fread(d, 1, n, f); fclose(f);
  for (long i = 0; i + 40 + 0x5400 <= n;) { uint8_t *p = d + i; Sample s; s.bank = p[0]; int a = p[1] << 8 | p[2]; s.bank2 = p[3]; int k = p[4] << 8 | p[5]; s.frame = p[6] << 24 | p[7] << 16 | p[8] << 8 | p[9]; s.in = rr(p + 10); s.out = rr(p + 21); s.io = p + 32; s.before = p + 40; s.file = fn;
    p += 40 + 0x5400; for (int j = 0; j < k; j++, p += 3) s.diff.push_back({ p[0] << 8 | p[1], p[2] }); i = p - d; bool irq = false; for (auto &x : s.diff) if (x.first == 0x1018 && x.second == (uint8_t)(s.before[0x1018 - 0xc00] + 1)) irq = true; if (irq) continue; /* an interrupt came in between */ S[{ a >= 0x8000 ? -1 : s.bank, a }].push_back(s); } }
// a parameter kind -> candidate sources
static const char *SRC[4] = { "XYUD", "XYUD", "ABuvxwyz", "DXYU" };    // 0 record, 1 other pointer, 2 byte, 3 word
static long value(char c, int kind, const Regs &r) { int v = c == 'X' ? r.X : c == 'Y' ? r.Y : c == 'U' ? r.U : c == 'D' ? r.D() : c == 'A' ? r.A : c == 'B' ? r.B : c == 'u' ? r.U >> 8 : c == 'v' ? r.U & 255 : c == 'x' ? r.X >> 8 : c == 'w' ? r.X & 255 : c == 'y' ? r.Y >> 8 : r.Y & 255;
  if (kind == 0) return (long)(from6809(v) - 16); if (kind == 1) return (long)from6809(v); return v; }
static vector<string> spec; static long special(const string &e, int kind, const Regs &r) { if (e == "?2") return r.Y != 0x3300; if (e == "?1") return r.X == 0x107C ? 0x2F04 : 0x2CA4; if (e[0] == '@' || e[0] == '&') { uint8_t *m = mem + strtol(e.c_str() + 1, 0, 16); return e[0] == '&' ? (long)from6809(m[0] << 8 | m[1]) : kind == 3 ? m[0] << 8 | m[1] : m[0]; } bool ind = e[0] == '*'; const char *q = e.c_str() + ind; long n = q[1] ? atoi(q + 1) : 0;
  int w = *q == 'X' ? r.X : *q == 'Y' ? r.Y : *q == 'U' ? r.U : r.D(); if (ind) return *from6809(w + n); return value(*q, kind, r) + n; }
static int bads[64], nb; static long result;
static int pbank = -1; static int runone(const Test &t, const Sample &s, const char *map_) { memcpy(mem, image, sizeof mem); memcpy(mem + 0xc00, s.before, 0x5400); memcpy(mem + 0x10, s.io, 8); cur_bank = s.bank; mem[0x7000] = 0; long a[6] = {};
  if (pbank >= 0) cur_bank = pbank; for (int i = 0; i < t.n; i++) a[i] = spec.size() ? special(spec[i], t.kind[i], s.in) : value(map_[i], t.kind[i], s.in); cur_bank = s.bank;
  why = 0; nb = 0; itimerval it = { { 0, 0 }, { 0, 200000 } }, off = {}; setitimer(ITIMER_REAL, &it, 0);
  if (sigsetjmp(jb, 1)) { setitimer(ITIMER_REAL, &off, 0); return -why; } result = t.call(a); setitimer(ITIMER_REAL, &off, 0);
  static uint8_t want[0x5400]; memcpy(want, s.before, 0x5400); for (auto &d : s.diff) want[d.first - 0xc00] = d.second;
  int n = 0; for (int i = 0; i < 0x5400; i++) if (want[i] != mem[0xc00 + i] && !ignore_[0xc00 + i]) { if (nb < 64) bads[nb++] = 0xc00 + i; n++; } return n; }
static const char *RET[] = { "C", "!C", "Z", "!Z", "N", "!N", "A", "B", "D", "X", "Y", "U", "A!=0", "B!=0" };
static bool rmatch(int k, long v, int rk, const Regs &o) { int c = o.CC & 1, z = o.CC >> 2 & 1, n = o.CC >> 3 & 1;
  if (rk == 1) { bool b = v; switch (k) { case 0: return b == c; case 1: return b == !c; case 2: return b == z; case 3: return b == !z; case 4: return b == n; case 5: return b == !n; case 12: return b == (o.A != 0); case 13: return b == (o.B != 0); case 6: return b == o.A; case 7: return b == o.B; } return false; }
  if (rk == 2) { if (k == 6) return (uint8_t)v == o.A; if (k == 7) return (uint8_t)v == o.B; return false; }
  int w = k == 8 ? o.D() : k == 9 ? o.X : k == 10 ? o.Y : k == 11 ? o.U : -1; if (w < 0) return false;
  if (rk == 3) return (uint16_t)v == w; if (!v) return !c; long p = (const uint8_t *)v - mem; if (rk == 4) p += 16; return (p >= 0x10000 ? 0x6000 + (p & 0x1fff) : p) == w; }
int main(int c, char **v) { { struct sigaction sa = {}; sa.sa_sigaction = onsig3; sa.sa_flags = SA_SIGINFO | SA_NODEFER; sigaction(SIGSEGV, &sa, 0); sigaction(SIGBUS, &sa, 0); } signal(SIGALRM, onsig); signal(SIGILL, onsig); signal(SIGFPE, onsig); signal(SIGTRAP, onsig);
  FILE *f = fopen(v[1], "rb"); fread(image + 0x10000, 1, 0x10000, f); fclose(f); f = fopen(v[2], "rb"); uint8_t *h = (uint8_t *)malloc(0x10000); fread(h, 1, 0x10000, f); fclose(f); memcpy(image + 0x20000, h, 0x8000); memcpy(image + 0x8000, h + 0x8000, 0x8000);
  for (int i = 0x1f00; i < 0x2000; i++) ignore_[i] = true; if (FILE *g = fopen("../../tools/pv/ignore.txt", "r")) { char b[200]; while (fgets(b, 200, g)) { int x, y; int k = sscanf(b, "%x %x", &x, &y); if (k >= 1) for (int i = x; i <= (k == 2 ? y : x); i++) ignore_[i] = true; } fclose(g); }
  for (int i = 3; i < c; i++) load(v[i]); const char *only = getenv("ONLY"); int verbose = getenv("V") ? atoi(getenv("V")) : 0;
  for (int ti = 0; ti < ntests; ti++) { const Test &t = tests[ti]; if (only && !strstr(only, t.name)) continue; auto it = S.find({ t.bank, t.addr }); if (it == S.end()) { printf("%s|%s|0\n", t.file, t.name); continue; } fflush(stdout); if (pid_t pid = fork()) { int st; waitpid(pid, &st, 0); if (st) { printf("\n%s|%s|%zu|0|0||| CRASH\n", t.file, t.name, it->second.size()); } continue; }
    auto &sv = it->second; int ns = sv.size();
    spec.clear(); if (FILE *g = fopen("../../tools/pv/params.txt", "r")) { char b[300]; while (fgets(b, 300, g)) { vector<string> w; for (char *q = strtok(b, " \n"); q; q = strtok(0, " \n")) w.push_back(q); if (w.size() && w[0] == t.name) spec.assign(w.begin() + 1, w.end()); } fclose(g); }
    if (spec.size() && spec.back() == "A!8") { spec.pop_back(); vector<Sample> k; for (auto &s : sv) if (!(s.in.A & 8)) k.push_back(s); sv = k; ns = k.size(); if (!ns) { printf("%s|%s|0\n", t.file, t.name); fflush(stdout); _exit(0); } }
    string best; int bo = -1; vector<string> maps = { "" }; for (int i = 0; i < t.n; i++) { vector<string> n2; for (auto &m : maps) for (const char *q = SRC[t.kind[i]]; *q; q++) if (m.find(*q) == string::npos) n2.push_back(m + *q); maps = n2; } if (getenv("MAP")) maps = { getenv("MAP") }; if (spec.size()) maps = { "=" };
    // choose the registers: most samples right, then fewest wrong bytes
    bool ptr = false; for (int i = 0; i < t.n; i++) ptr |= t.kind[i] == 1; int bb = -1; double bs = -1; for (int pb : { -1, 10, 11, 5, 9, 7, 1, 6, 0 }) if (pb < 0 || ptr) for (auto &m : maps) { pbank = pb; double sc = 0; int k = 0; for (int i = 0; i < ns; i += max(1, ns / 16)) { int r = runone(t, sv[i], m.c_str()); k++; sc += r == 0 ? 1 : r > 0 ? 0.3 / (1 + r) : 0; } if (sc > bs + 1e-9) bs = sc, best = m, bb = pb; } pbank = bb;
    int full = 0; for (auto &s : sv) full += runone(t, s, best.c_str()) == 0; if (full < ns) { int fb = full; for (int pb : { -1, 10, 11, 5, 9, 7, 1, 6, 8, 0 }) if (pb < 0 || ptr) for (auto &m : maps) { pbank = pb; int f = 0; for (auto &s : sv) f += runone(t, s, m.c_str()) == 0; if (f > fb) fb = f, best = m, bb = pb; } pbank = bb; }
    int ok = 0, hang = 0, chg = 0; map<int, int> ba; int rok[14] = {}, rn = 0; string note; set<long> vals;
    tell = verbose; for (auto &s : sv) { int r = runone(t, s, best.c_str()); if (!s.diff.empty()) chg++; if (r == 0) ok++; else if (r < 0) { hang++; note += " sig" + to_string(-r); } else for (int i = 0; i < nb; i++) ba[bads[i]]++;
      if (r != 0 && verbose) { printf("   bad f%d %s bank %d A%02X B%02X X%04X Y%04X U%04X:", s.frame, s.file, s.bank, s.in.A, s.in.B, s.in.X, s.in.Y, s.in.U); map<int,int> w(s.diff.begin(), s.diff.end()); for (int i = 0; i < nb && i < 12 * verbose; i++) { int a = bads[i]; printf(" %04X:%02X want %02X got %02X", a, s.before[a - 0xc00], w.count(a) ? w[a] : s.before[a - 0xc00], mem[a]); } puts(""); }
      if (r == 0 && t.ret) { rn++; vals.insert(result); for (int k = 0; k < 14; k++) rok[k] += rmatch(k, result, t.ret, s.out); } }
    int rb = 0; for (int k = 1; k < 14; k++) if (rok[k] > rok[rb]) rb = k;
    printf("%s|%s|%d|%d|%d|%s|", t.file, t.name, ns, ok, chg, best.c_str()); if (t.ret) printf("%s %d/%d values %zu", RET[rb], rok[rb], rn, vals.size()); printf("|"); int k = 0; for (auto &b : ba) if (k++ < 10) printf(" %04X*%d", b.first, b.second); printf("%s\n", note.substr(0, 40).c_str()); fflush(stdout); _exit(0); } }
