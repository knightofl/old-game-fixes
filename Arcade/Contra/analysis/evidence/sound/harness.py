# compile the pseudocode with the ROM behind it and compare its YM2151 writes, tick by tick, with a log of the running game (S_YM=1 without filters)
# usage: harness.py LOG "tick:cmd,..."   (commands and ticks are read from the log)
import re,subprocess,sys,collections
R='/Users/knightofl/rea-work/contra/'; W=R+'analysis/evidence/sound/'
src=open(R+'analysis/pseudocode/08_sound.c').read()
src=src.replace('IO_YM_DATA = value;','log_write(reg, value);').replace('extern volatile u8 IO_SOUNDLATCH','extern void log_write(u8, u8); extern volatile u8 IO_SOUNDLATCH')
src=src.replace('for (;;) {                                          /* @805D */','for (;;) { extern void next_tick(void); next_tick();')
src=src.replace('while (!(IO_YM_DATA & 0x02)) ;','').replace('while (IO_YM_DATA & 0x80) ;','')
ev=[(int(a),int(b,16)) for a,b in re.findall(r'^t(\d+) f\d+ COMMAND (\w\w)',open(sys.argv[1]).read(),re.M)]
_txt=open(sys.argv[1]).read(); _w=collections.defaultdict(int)
for _t,_p in re.findall(r'^t(\d+) YM \w\w=\w\w c\d from (\w{4})',_txt,re.M): _w[int(_t),_p]+=1
_ne=[]
for _t,_c in ev:   # delivered between the counter of the log and 8070: already seen in the same tick (a patch load of 4 levels at 84C2)
    e=_w[_t,'84C2']>=4
    _ne.append((_t-1 if e else _t,_c))
ev=[e for e in ev if e[1]!=0x1E or e[0]!=36563]; _ne=[e for e in _ne if not (e[1]==0x1E and e[0]==36563)]   # lost by the driver (805D-8065)
print('commands seen in the tick of their arrival:',sum(x!=y for x,y in zip(ev,_ne)),'of',len(ev)); ev=_ne
last=int(re.findall(r'^t(\d+)',open(sys.argv[1]).read(),re.M)[-1])
inc=R+'analysis/pseudocode'
h=src+r'''
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
static u8 rom[0x8000]; static long tick; static int nc; static struct { long t; int c; } cmds[4000]; static long lastt;
volatile u8 IO_SOUNDLATCH, IO_YM_ADDR, IO_YM_DATA, IO_IRQ_ACK;
struct slot slot[9]; u8 cur_channel, cmd_number, cmd_pending, stereo_mode, fade_active, fade_steps, fade_atten, fade_timer, queued_tune, tune_number, extra_tracks, music_atten, fx_atten, lfo_reset;
struct track trk_ch3[8]; struct fx_vars fx_vars[2][0x3C]; u8 fx02_on, drum10_timer, drum11_timer, drum12_timer, drum13_note, drum13_timer, drum13_steps;
#define A(x) (&rom[(x) - 0x8000])
const u8 *rom_ptr(u16 a) { return A(a); } u16 rom_word(const u8 *p) { return p[0] << 8 | p[1]; }
void irq_mask(bool m) { }
void nothing(struct track *t) { }
static int cp(void) { static int i; return i; }
void log_write(u8 r, u8 val) { if (r != 0x12 && r != 0x14) printf("%ld %02X %02X\n", tick, r, val); }
void next_tick(void) { static int i; tick++; if (tick > lastt) exit(0); if (i < nc && cmds[i].t < tick) { IO_SOUNDLATCH = cmds[i++].c; sound_irq(); } }
const u8 *fx_patch(u8 c) { return A(rom_word(A(0xF2D7 + c * 2)) - 27 - PATCHFIX(c)); }
const u8 *fx_patch2(u8 c) { return c == 6 ? A(0xCD49) : c == 0x11 ? A(0xCB81) : c == 0x39 ? A(0xD4F6) : A(rom_word(A(0xF38B + (c - 0x1C) * 2)) - 27); }
static struct falling_drum fd[8];
#define FALL(n, i, addr) static void ft##n(struct track *t) { falling_drum_tick(t, &falling[i], &fd[i]); } static void fs##n(struct track *t) { falling_drum_start(t, A(addr), &falling[i], &fd[i], ft##n); }
FALL(5, 2, stereo_mode ? 0x8BDD : 0x8BC2) FALL(6, 3, 0x8B62) FALL(9, 4, 0x88F9) FALL(14, 5, stereo_mode ? 0x8A98 : 0x8A7D)
void (*const music_drum_table[15])(struct track *) = { 0, 0, 0, 0, fs5, fs6, 0, 0, fs9, drum10_start, drum11_start, 0, drum13_start, fs14, 0 };
int main(int c, char **v_) {
    FILE *f = fopen(v_[1], "rb"); fread(rom, 1, 0x8000, f); lastt = atol(v_[2]);
    for (int i = 3; i < c; i++) { cmds[nc].t = atol(v_[i]); cmds[nc++].c = strtol(strchr(v_[i], ':') + 1, 0, 16); }
    for (int i = 1; i < 0x3C; i++) { bool reg = false; for (unsigned k = 0; k < sizeof fx_regular / sizeof *fx_regular; k++) reg |= fx_regular[k].centre == i || fx_regular[k].left == i || fx_regular[k].right == i;
        *(handler **)&fx_table[i] = i == 1 ? fx_01_start : reg ? fx_regular_start : fx_irregular_start; }
    for (int i = 0; i < 9; i++) *(handler **)&fx_table_part2[i] = second_start;
    memcpy((void *)fx_mono_map, A(0xF34F), 0x3C); memcpy((void *)semitone_keycodes, A(0x8537), 96); memcpy((void *)alg_carriers, A(0xC720), 16); memcpy((void *)rnd_semitones, A(0xF493), 128);
    for (int i = 0; i < 70; i++) ((const u8 **)music_tune_table)[i] = A(rom_word(A(0x9667 + i * 2))); for (int i = 0; i < 6; i++) ((const u8 **)music_extra_table)[i] = A(rom_word(A(0x96F3 + i * 2)));
    memcpy((void *)release_regs_music, A(0x827E), 21); memcpy((void *)fx_note_steps, A(0xF513), 16);
    sound_reset(); }
'''
# tables: tentative writable definitions instead of const externs
for a,b in [('extern handler *const fx_table[0x3C];','static handler *fx_table[0x3C];'),('extern handler *const fx_table_part2[9];','static handler *fx_table_part2[9];'),('extern const u8 fx_mono_map[0x3C];','static u8 fx_mono_map[0x3C];'),
 ('extern const u8 semitone_keycodes[96];','static u8 semitone_keycodes[96];'),('extern const u8 alg_carriers[8][2];','static u8 alg_carriers[8][2];'),('extern const s8 rnd_semitones[128];','static s8 rnd_semitones[128];'),
 ('extern const u8 *const music_tune_table[14][5];','static const u8 *music_tune_table[14][5];'),('extern const u8 *const music_extra_table[2][3];','static const u8 *music_extra_table[2][3];static u8 release_regs_music[21];static s8 fx_note_steps[16];'),
 ('    extern const u8 release_regs_music[21];',''),('    extern const s8 fx_note_steps[16];',''),
 ('extern patch drum10_params, drum11_params, drum12_params, drum13_params;','static const u8 *rp(u16 a);\n#define drum10_params rom_ptr(0x8959)\n#define drum11_params rom_ptr(0x899B)\n#define drum13_params rom_ptr(0x8A1F)')]:
    assert h.count(a)==1,a; h=h.replace(a,b)
# patch address: label fx_NN_patch*, first of two
import json
g=re.findall(r'^(fx_\w*patch1?)\n\s+FCB.*?; ([0-9A-F]{4})',''.join(open(R+'src/sound/'+f).read() for f in ['fx_01_to_3b_a.asm','fx_01_to_3b_b.asm','fx_triples_center.asm','fx_triples_left.asm','fx_triples_right.asm','fx_07_to_0c.asm']),re.M)
pa={}
for n,a in g:
    if 'second' in n or 'unused' in n: continue
    for c in re.findall(r'_([0-9a-f]{2})(?=_)',n): pa[int(c,16)]=int(a,16)
h=h.replace('A(rom_word(A(0xF2D7 + c * 2)) - 27 - PATCHFIX(c))','A(pat[c])').replace('const u8 *fx_patch(u8 c)','static const u16 pat[0x3C] = {'+','.join('[%d]=0x%X'%x for x in pa.items())+'};\nconst u8 *fx_patch(u8 c)')
h='#include <stdio.h>\n#include <stdlib.h>\n#include <string.h>\n'+h
open(W+'h.c','w').write(h)
r=subprocess.run(['cc','-std=c2x','-O1','-w','-I',inc,'-o',W+'h',W+'h.c'],capture_output=True,text=True); 
if r.returncode: print(r.stderr[:3000]); sys.exit(1)
out=subprocess.run([W+'h',R+'regions/sound_8000.bin',str(last)]+['%d:%02X'%e for e in ev],capture_output=True,text=True).stdout
def tab(rows):
    d=collections.defaultdict(lambda:({},[]))
    for t,r,x in rows:
        if r==8: d[t][1].append(x)
        else: d[t][0][r]=x
    return d
first=ev[0][0]
a=tab((int(t),int(r,16),int(x,16)) for t,r,x in re.findall(r'^t(\d+) YM (\w\w)=(\w\w)',open(sys.argv[1]).read(),re.M))
b=tab((int(l.split()[0]),int(l.split()[1],16),int(l.split()[2],16)) for l in out.split('\n') if l)
bad=0;n=0
for t in range(first+1,last):
    x=a.get(t,({},[]));y=b.get(t,({},[])); n+=len(x[0])+len(x[1])
    if x!=y:
        bad+=1
        if bad<=12:
            c=[e for e in ev if e[0]<t][-1]; print('tick',t,'command %02X +%d'%(c[1],t-c[0]),'game',{hex(k):hex(v) for k,v in x[0].items() if y[0].get(k)!=v},[hex(i) for i in x[1]],'pseudo',{hex(k):hex(v) for k,v in y[0].items() if x[0].get(k)!=v},[hex(i) for i in y[1]])
print('ticks',last-first,'register writes in the game',n,'different ticks',bad)
