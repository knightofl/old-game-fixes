#include "z80.h"
#include "m6805.h"
#include <stdint.h>
u8 mem[65536]; u8 gfx[0x8000]; u8 rom6[2][0x2000]; 
Z80 Z; M68 M; u8 mcurom[2048];
u8 in0=0xff,in1=0xff,in2=0xff,in3=0xef,in4=0x0f,dsw1=0x7f,dsw2=0,dsw3=0xff;
int hasmcu=1, bank=0; u16 gp; u8 ayreg[4][16],aysel[4]; 
u8 mcudata=0xff,hostdata=0xff,readdata=0xff; int zaccept=1,zready=0; u16 maddr=0xffff;
long wdlast=0,wdmax=0; int logon=1; long frames=0; u8 lastsnd; 
uint32_t excnt[65536]; uint32_t mexcnt[2048];
#define HS (1<<22)
uint64_t *ht; long hn;
static void xlog(int t,u16 a,u16 pc){ if(!logon)return; uint64_t k=((uint64_t)(t+1)<<32)|(uint32_t)a<<16|pc; uint32_t h=(uint32_t)(k*0x9E3779B97F4A7C15ull>>42); while(ht[h]&&ht[h]!=k)h=(h+1)&(HS-1); if(!ht[h]){ht[h]=k;hn++;} }
typedef struct{long cyc;u16 pc;u16 a;u8 v;u8 t;} Ev; Ev evs[1<<20]; int nev; int evmask=1; // 1 snd,2 mcu bus wr,4 mcu bus rd,8 z80<->mcu,16 watch
int watchlo=0x10000,watchhi=0;
static void ev(int t,u16 pc,u16 a,u8 v){ if((evmask&t)&&nev<(1<<20)){evs[nev].cyc=Z.cyc;evs[nev].pc=pc;evs[nev].a=a;evs[nev].v=v;evs[nev].t=t;nev++;} }
static u8 prd(u16 a){ // 공통 메모리 읽기
 if(a<0x6000) return mem[a]; if(a<0x8000) return bank?rom6[1][a-0x6000]:mem[a];
 if(a<0x8800) return mem[a];
 if(a<0x9000){ if(!hasmcu) return (a&1)?0xff:0; if(a&1) return 0xfc|(zaccept?0:2)|(zready?0:1); return mcudata; }
 if(a>=0xd400&&a<0xd500){ int r=a&15; if((a&0xc)==4){u8 v=gp<0x8000?gfx[gp]:0; gp++; return v;} 
  switch(r){case 8:return in0;case 9:return in1;case 10:return dsw1;case 11:return in2;case 12:return in3;case 13:return in4;case 15:return aysel[0]==14?dsw2:aysel[0]==15?dsw3:ayreg[0][aysel[0]&15];default:return mem[a];} }
 return mem[a]; }
static void pwr(u16 a,u8 v,u16 pc){
 if(a<0x8000)return; if(a<0x8800){mem[a]=v;return;}
 if(a<0x9000){ if(!hasmcu)return; if(!(a&1)){hostdata=v;zready=1;M.irq=1;ev(8,pc,a,v);} return; }
 if(a>=0xd400&&a<0xd500){ int r=a&15; if(r==14)aysel[0]=v&15; else if(r==15){ayreg[0][aysel[0]]=v;ev(32,pc,aysel[0],v);} return;}
 if(a>=0xd500&&a<0xd600){ int r=a&15; mem[0xd500+r]=v; if(r==9)gp=(gp&0xff00)|v; else if(r==10)gp=(gp&0xff)|v<<8; else if(r==11){lastsnd=v;ev(1,pc,a,v);} else if(r==13){long d=Z.cyc-wdlast;if(d>wdmax)wdmax=d;wdlast=Z.cyc;} else if(r==14)bank=v>>7; return;}
 mem[a]=v; }
static u8 zrd(Z80*z,u16 a){ xlog(0,a,z->ppc); u8 v=prd(a); if(a>=0x8800&&a<0x9000&&hasmcu&&!(a&1)){zaccept=1;ev(8,z->ppc,a,v);} return v; }
static void zwr(Z80*z,u16 a,u8 v){ xlog(1,a,z->ppc); if(a>=watchlo&&a<watchhi)ev(16,z->ppc,a,v); pwr(a,v,z->ppc); }
static u8 zfe(Z80*z,u16 a){ return prd(a); }
static u8 busval(void){u8 v=(M.pa&M.ddra)|~M.ddra; if(!(M.pb&2))v&=hostdata; if(!(M.pb&0x20))v&=readdata; return v;}
static void pbw(u8 d){ u8 diff=M.pb^d; u8 bv=busval(); int inc=0;
 if(diff&d&2){zready=0;M.irq=0;} if(diff&d&4){mcudata=bv;zaccept=0;}
 if(diff&0x10){ if(!(d&0x10)){xlog(3,maddr,M.ppc);if(maddr>=watchlo&&maddr<watchhi)ev(16,M.ppc|0x8000,maddr,bv);ev(2,M.ppc,maddr,bv);pwr(maddr,bv,M.ppc|0x8000);} else if(d&0x20)inc=1; }
 if(diff&0x20){ if(!(d&0x20)){readdata=prd(maddr);xlog(2,maddr,M.ppc);ev(4,M.ppc,maddr,readdata);} else if(d&0x10)inc=1; }
 if(!(d&0x40))maddr=(maddr&0xff00)|bv; else if(inc)maddr=(maddr&0xff00)|((maddr+1)&0xff);
 if(!(d&0x80))maddr=(maddr&0xff)|bv<<8; M.pb=d; }
static int tpres; 
static u8 mrd(M68*c,u16 a){ if(a>=0x80)return c->rom[a&0x7ff]; switch(a){case 0:return (c->pa&c->ddra)|(busval()&~c->ddra);case 1:return (c->pb&c->ddrb)|(~c->ddrb&0xff);case 2:return 0xf0|(zready?1:0)|(zaccept?2:0)|((M.pb&8)?4:0)|8;case 8:case 9:return c->m[a];case 4:case 5:case 6:return 0xff;} return c->m[a]; }
static void mwr(M68*c,u16 a,u8 v){ if(a>=0x80)return; switch(a){case 0:c->pa=v;if(!(c->pb&0x40))maddr=(maddr&0xff00)|busval();return;case 1:pbw(v);return;case 4:c->ddra=v;return;case 5:c->ddrb=v;return;case 6:c->ddrc=v;return;case 9:c->m[9]=v&~8;if(v&8)tpres=0;return;} c->m[a]=v; }
int traceon=0;
void ea_reset(void){ z80_init(); if(!ht)ht=calloc(HS,8); memset(&Z,0,sizeof Z); Z.rd=zrd;Z.wr=zwr;Z.fetch=zfe;Z.sp=0xffff;Z.a=Z.f=0xff; memset(&M.a,0,4); M.rd=mrd;M.wr=mwr;M.sp=0x7f;M.cc=mI|0xe0;M.pa=0xff;M.pb=0xff;M.ddra=0;M.ddrb=0;memcpy(M.rom,mcurom,2048);M.pc=(M.rom[0x7fe]<<8|M.rom[0x7ff])&0x7ff;M.irq=0;M.cyc=0;M.m[8]=0xff;M.m[9]=0x7f; zaccept=1;zready=0;bank=0;aysel[0]=0; frames=0;nev=0;wdlast=0; }
static long mlast; int stopreq; int bp=-1; int pendirq;
static void mrun(long tgt){ if(!hasmcu)return; while(M.cyc<tgt){ if(!(M.cc&mI)){ if(M.irq)mirq(&M,0x7fa); else if((M.m[9]&0x80)&&!(M.m[9]&0x40))mirq(&M,0x7f8); } if(logon)mexcnt[M.pc]++; long c0=M.cyc; m68_step(&M); tpres+=M.cyc-c0; int dv=1<<(M.m[9]&7); while(tpres>=dv){tpres-=dv; if(--M.m[8]==0)M.m[9]|=0x80;} } }
// n 프레임 실행. 한 프레임 = 67584 사이클(4MHz/59.19Hz)
int ea_run(int n){ while(n-->0){ long end=(frames+1)*67584; pendirq=1; while(Z.cyc<end){ if(pendirq&&z80_int(&Z))pendirq=0; if(logon)excnt[Z.pc]++; if(Z.pc==bp)return 1; z80_step(&Z); mrun(Z.cyc*3/16);} frames++; } return 0; }
// 임의 루틴 호출: 끝날 때까지(복귀주소 0xfffe) 실행
int ea_call(u16 pc,int max){ PUSH((&Z),0xfffe); Z.pc=pc; while(max-->0){ if(Z.pc==0xfffe)return 0; if(logon)excnt[Z.pc]++; z80_step(&Z); mrun(Z.cyc*3/16);} return 1; }
int ea_step1(void){ z80_step(&Z); mrun(Z.cyc*3/16); return Z.pc; }

static int infr=0; static long fend;
int ea_until(int pc,long maxfr){ long f0=frames; int first=1; while(frames-f0<maxfr){ if(!infr){fend=(frames+1)*67584;pendirq=1;infr=1;} while(Z.cyc<fend){ if(pendirq&&z80_int(&Z))pendirq=0; if(!first&&Z.pc==pc)return 1; first=0; if(logon)excnt[Z.pc]++; z80_step(&Z); mrun(Z.cyc*3/16);} frames++; infr=0; } return 0; }
