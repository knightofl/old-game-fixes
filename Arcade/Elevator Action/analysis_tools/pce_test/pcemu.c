// 시험용 작은 PC엔진: HuC6280 + VDC(줄 단위 그리기) + VCE + 패드. 추적과 측정을 위해 만들었다
#include <stdint.h>
#include <string.h>
#include <stdio.h>
#include <stdlib.h>
typedef uint8_t u8; typedef uint16_t u16; typedef uint32_t u32;
u8 rom[0x100000]; u8 ram[0x2000]; u16 vram[0x8000]; u16 cram[512]; u16 sat[256]; u32 fb[256*263];
u8 mpr[8]; u8 A,X,Y,S,P; u16 PC; long cyc; int hispeed=1;
u16 vr[32]; u8 var_, vstat; u16 rbuf, wlat; int irqmask; int vce_a; u8 pad[2]={0,0}; int padn, padsel, padclr;
int line; int satdma; long frames; int byl; int crashed; 
u8 psg[6][8]; u8 psgsel,psgbal,lfoc,lfof; u8 wave[6][32]; int wpos[6];
long nlog; struct {int f; u8 r,ch,v;} plog[1<<20]; int plogn, plogon;
#define TR 65536
u32 trpc[TR]; int trn; 
uint64_t prof[32*8192]; // rom 바이트별 사이클
int bp_bank=-1,bp_off=-1; long bpcyc;
static inline u32 phys(u16 a){return ((u32)mpr[a>>13]<<13)|(a&0x1fff);}
static void vdcw(int hi,u8 v){ int r=var_&31; 
  if(r==2){ if(!hi){wlat=v;} else { u16 w=wlat|v<<8; if(vr[0]<0x8000)vram[vr[0]]=w; static const int inc[4]={1,32,64,128}; vr[0]+=inc[(vr[5]>>11)&3]; } return; }
  if(hi)vr[r]=(vr[r]&0xff)|v<<8; else vr[r]=(vr[r]&0xff00)|v;
  if(r==8){ byl=vr[8]; if(hi&&plogon&&plogn<(1<<20)){extern int line; plog[plogn].f=frames;plog[plogn].r=200;plog[plogn].ch=line;plog[plogn].v=vr[8];plogn++;} }
  if(r==1&&hi) rbuf=vram[vr[1]&0x7fff];
  if(r==0x13&&hi) satdma=1; }
static u8 rdio(u16 a){ 
  if(a<0x400){ if((a&3)==0){u8 s=vstat; vstat=0; return s;} if((a&3)==2)return rbuf&255; if((a&3)==3){u8 v=rbuf>>8; static const int inc[4]={1,32,64,128}; vr[1]+=inc[(vr[5]>>11)&3]; rbuf=vram[vr[1]&0x7fff]; return v;} return 0; }
  if(a<0x800){ int r=a&7; if(r==4)return cram[vce_a&511]&255; if(r==5){u8 v=cram[vce_a&511]>>8; vce_a++; return v|0xfe;} return 0xff; }
  if(a>=0x1000&&a<0x1400){ if(padclr||padn>1) return 0x30; u8 p=pad[padn]; u8 v=padsel?((p>>4)&15):(p&15); return 0x30|((~v)&15); }
  if(a==0x1402)return irqmask; if(a==0x1403)return 0; return 0xff; }
static void wrio(u16 a,u8 v){ 
  if(a<0x400){ if((a&3)==0)var_=v; else if((a&3)==2)vdcw(0,v); else if((a&3)==3)vdcw(1,v); return; }
  if(a<0x800){ int r=a&7; if(r==2)vce_a=(vce_a&0x100)|v; else if(r==3)vce_a=(vce_a&0xff)|(v&1)<<8; else if(r==4)cram[vce_a&511]=(cram[vce_a&511]&0x100)|v; else if(r==5){cram[vce_a&511]=(cram[vce_a&511]&0xff)|(v&1)<<8; vce_a++;} return; }
  if(a<0xc00){ int r=a&15; if(plogon&&plogn<(1<<20)){plog[plogn].f=frames;plog[plogn].r=r;plog[plogn].ch=psgsel;plog[plogn].v=v;plogn++;} if(r==0)psgsel=v&7; else if(r==1)psgbal=v; else if(psgsel<6){ psg[psgsel][r&7]=v; } return; }
  if(a>=0x1000&&a<0x1400){ int ns=v&1,nc=(v>>1)&1; if(ns&&!padsel&&!nc)padn++; if(nc)padn=0; padsel=ns;padclr=nc; return; }
  if(a==0x1402)irqmask=v; }
static u8 rd(u16 a){ u32 p=phys(a); u8 b=p>>13; if(b<0x80)return rom[p&0xfffff]; if(b>=0xf8&&b<0xfc)return ram[p&0x1fff]; if(b==0xff)return rdio(p&0x1fff); return 0xff; }
int wwatch=-1; int wpc[256],wval[256],wn;
static void wr(u16 a,u8 v){ u32 p=phys(a); u8 b=p>>13; if(b>=0xf8&&b<0xfc){ if((int)(p&0x1fff)==wwatch&&wn<256){wpc[wn]=PC|mpr[PC>>13]<<16;wval[wn++]=v;} ram[p&0x1fff]=v; } else if(b==0xff)wrio(p&0x1fff,v); }
#define ZP(a) (0x2000|((a)&255))
static u16 rz(u8 a){return rd(ZP(a))|rd(ZP(a+1))<<8;}
#define fN 0x80
#define fV 0x40
#define fT 0x20
#define fB 0x10
#define fD 8
#define fI 4
#define fZ 2
#define fC 1
#define NZ(v) (P=(P&~(fN|fZ))|((v)&fN)|((v)?0:fZ))
static void push(u8 v){ram[0x100+S]=v;S--;} static u8 pop(void){S++;return ram[0x100+S];}
static u8 f1(void){return rd(PC++);} static u16 f2(void){u16 v=f1();return v|f1()<<8;}
static void adc(u8 v){ if(P&fD){int c=P&1;int l=(A&15)+(v&15)+c;int h=(A>>4)+(v>>4);if(l>9){l+=6;h++;}if(h>9)h+=6;P=(P&~fC)|(h>15);A=(l&15)|(h<<4);NZ(A);cyc++;}else{int r=A+v+(P&1);P=(P&~(fC|fV))|(r>255)|((~(A^v)&(A^r)&0x80)?fV:0);A=r;NZ(A);} }
static void sbc(u8 v){ if(P&fD){int c=P&1;int l=(A&15)-(v&15)-(1-c);int h=(A>>4)-(v>>4);if(l<0){l+=10;h--;}int br=h<0;if(h<0)h+=10;P=(P&~fC)|(!br);A=(l&15)|(h<<4);NZ(A);cyc++;}else{int r=A-v-(1-(P&1));P=(P&~(fC|fV))|(r>=0)|(((A^v)&(A^r)&0x80)?fV:0);A=r;NZ(A);} }
static void cmp(u8 r,u8 v){int t=r-v;P=(P&~fC)|(t>=0);NZ((u8)t);}
static u8 asl(u8 v){P=(P&~1)|(v>>7);v<<=1;NZ(v);return v;} static u8 lsr(u8 v){P=(P&~1)|(v&1);v>>=1;NZ(v);return v;}
static u8 rol(u8 v){int c=P&1;P=(P&~1)|(v>>7);v=v<<1|c;NZ(v);return v;} static u8 ror(u8 v){int c=P&1;P=(P&~1)|(v&1);v=v>>1|c<<7;NZ(v);return v;}
static void br(int c){int8_t d=f1(); if(c){PC+=d;cyc+=4;}else cyc+=2;}
static void blk(int t){u16 s=f2(),d=f2(),l=f2();int n=l?l:65536;cyc+=17+6*n; int alt=0; for(int i=0;i<n;i++){ switch(t){case 0:wr(d++,rd(s++));break;case 1:wr(d--,rd(s--));break;case 2:wr(d,rd(s++));break;case 3:wr(d+alt,rd(s++));alt^=1;break;case 4:wr(d++,rd(s+alt));alt^=1;break;} } }
static void step(void){
 u32 pp=phys(PC); trpc[trn++&(TR-1)]=(u32)mpr[PC>>13]<<16|PC; long c0=cyc; u8 op=f1(); u16 a; u8 v;
#define aIX (a=rz(f1()+X))
#define aIY (a=rz(f1())+Y)
#define aIZ (a=rz(f1()))
#define aZ (a=ZP(f1()))
#define aZX (a=ZP(f1()+X))
#define aZY (a=ZP(f1()+Y))
#define aA (a=f2())
#define aAX (a=f2()+X)
#define aAY (a=f2()+Y)
#define ALU(b,F) case b+0x01:aIX;v=rd(a);F;cyc+=7;break;case b+0x05:aZ;v=rd(a);F;cyc+=4;break;case b+0x09:v=f1();F;cyc+=2;break;case b+0x0d:aA;v=rd(a);F;cyc+=5;break;case b+0x11:aIY;v=rd(a);F;cyc+=7;break;case b+0x12:aIZ;v=rd(a);F;cyc+=7;break;case b+0x15:aZX;v=rd(a);F;cyc+=4;break;case b+0x19:aAY;v=rd(a);F;cyc+=5;break;case b+0x1d:aAX;v=rd(a);F;cyc+=5;break;
#define RMW(b,F) case b+0x06:aZ;wr(a,F(rd(a)));cyc+=6;break;case b+0x0e:aA;wr(a,F(rd(a)));cyc+=7;break;case b+0x16:aZX;wr(a,F(rd(a)));cyc+=6;break;case b+0x1e:aAX;wr(a,F(rd(a)));cyc+=7;break;
 switch(op){
 ALU(0x00,A|=v;NZ(A)) ALU(0x20,A&=v;NZ(A)) ALU(0x40,A^=v;NZ(A)) ALU(0x60,adc(v)) ALU(0xa0,A=v;NZ(A)) ALU(0xc0,cmp(A,v)) ALU(0xe0,sbc(v))
 RMW(0x00,asl) RMW(0x20,rol) RMW(0x40,lsr) RMW(0x60,ror)
 case 0x0a:A=asl(A);cyc+=2;break;case 0x2a:A=rol(A);cyc+=2;break;case 0x4a:A=lsr(A);cyc+=2;break;case 0x6a:A=ror(A);cyc+=2;break;
 case 0x81:aIX;wr(a,A);cyc+=7;break;case 0x85:aZ;wr(a,A);cyc+=4;break;case 0x8d:aA;wr(a,A);cyc+=5;break;case 0x91:aIY;wr(a,A);cyc+=7;break;case 0x92:aIZ;wr(a,A);cyc+=7;break;case 0x95:aZX;wr(a,A);cyc+=4;break;case 0x99:aAY;wr(a,A);cyc+=5;break;case 0x9d:aAX;wr(a,A);cyc+=5;break;
 case 0x86:aZ;wr(a,X);cyc+=4;break;case 0x8e:aA;wr(a,X);cyc+=5;break;case 0x96:aZY;wr(a,X);cyc+=4;break;
 case 0x84:aZ;wr(a,Y);cyc+=4;break;case 0x8c:aA;wr(a,Y);cyc+=5;break;case 0x94:aZX;wr(a,Y);cyc+=4;break;
 case 0x64:aZ;wr(a,0);cyc+=4;break;case 0x74:aZX;wr(a,0);cyc+=4;break;case 0x9c:aA;wr(a,0);cyc+=5;break;case 0x9e:aAX;wr(a,0);cyc+=5;break;
 case 0xa2:X=f1();NZ(X);cyc+=2;break;case 0xa6:aZ;X=rd(a);NZ(X);cyc+=4;break;case 0xae:aA;X=rd(a);NZ(X);cyc+=5;break;case 0xb6:aZY;X=rd(a);NZ(X);cyc+=4;break;case 0xbe:aAY;X=rd(a);NZ(X);cyc+=5;break;
 case 0xa0:Y=f1();NZ(Y);cyc+=2;break;case 0xa4:aZ;Y=rd(a);NZ(Y);cyc+=4;break;case 0xac:aA;Y=rd(a);NZ(Y);cyc+=5;break;case 0xb4:aZX;Y=rd(a);NZ(Y);cyc+=4;break;case 0xbc:aAX;Y=rd(a);NZ(Y);cyc+=5;break;
 case 0xe0:v=f1();cmp(X,v);cyc+=2;break;case 0xe4:aZ;cmp(X,rd(a));cyc+=4;break;case 0xec:aA;cmp(X,rd(a));cyc+=5;break;case 0xc0:v=f1();cmp(Y,v);cyc+=2;break;case 0xc4:aZ;cmp(Y,rd(a));cyc+=4;break;case 0xcc:aA;cmp(Y,rd(a));cyc+=5;break;
#define INCD(b,d) case b+0x06:aZ;v=rd(a)+d;wr(a,v);NZ(v);cyc+=6;break;case b+0x0e:aA;v=rd(a)+d;wr(a,v);NZ(v);cyc+=7;break;case b+0x16:aZX;v=rd(a)+d;wr(a,v);NZ(v);cyc+=6;break;case b+0x1e:aAX;v=rd(a)+d;wr(a,v);NZ(v);cyc+=7;break;
 INCD(0xc0,-1) INCD(0xe0,1)
 case 0x1a:A++;NZ(A);cyc+=2;break;case 0x3a:A--;NZ(A);cyc+=2;break;case 0xe8:X++;NZ(X);cyc+=2;break;case 0xca:X--;NZ(X);cyc+=2;break;case 0xc8:Y++;NZ(Y);cyc+=2;break;case 0x88:Y--;NZ(Y);cyc+=2;break;
 case 0xaa:X=A;NZ(X);cyc+=2;break;case 0x8a:A=X;NZ(A);cyc+=2;break;case 0xa8:Y=A;NZ(Y);cyc+=2;break;case 0x98:A=Y;NZ(A);cyc+=2;break;case 0xba:X=S;NZ(X);cyc+=2;break;case 0x9a:S=X;cyc+=2;break;
 case 0x22:v=A;A=X;X=v;cyc+=3;break;case 0x42:v=A;A=Y;Y=v;cyc+=3;break;case 0x02:v=X;X=Y;Y=v;cyc+=3;break;case 0x62:A=0;cyc+=2;break;case 0x82:X=0;cyc+=2;break;case 0xc2:Y=0;cyc+=2;break;
 case 0x48:push(A);cyc+=3;break;case 0x68:A=pop();NZ(A);cyc+=4;break;case 0xda:push(X);cyc+=3;break;case 0xfa:X=pop();NZ(X);cyc+=4;break;case 0x5a:push(Y);cyc+=3;break;case 0x7a:Y=pop();NZ(Y);cyc+=4;break;case 0x08:push(P|fB);cyc+=3;break;case 0x28:P=pop()&~fB;cyc+=4;break;
 case 0x18:P&=~1;cyc+=2;break;case 0x38:P|=1;cyc+=2;break;case 0x58:P&=~4;cyc+=2;break;case 0x78:P|=4;cyc+=2;break;case 0xd8:P&=~8;cyc+=2;break;case 0xf8:P|=8;cyc+=2;break;case 0xb8:P&=~fV;cyc+=2;break;
 case 0x90:br(!(P&1));break;case 0xb0:br(P&1);break;case 0xf0:br(P&2);break;case 0xd0:br(!(P&2));break;case 0x30:br(P&0x80);break;case 0x10:br(!(P&0x80));break;case 0x50:br(!(P&fV));break;case 0x70:br(P&fV);break;case 0x80:br(1);break;
 case 0x44:{int8_t d=f1();push((PC-1)>>8);push(PC-1);PC+=d;cyc+=8;break;}
 case 0x20:a=f2();push((PC-1)>>8);push(PC-1);PC=a;cyc+=7;break;case 0x60:a=pop();a|=pop()<<8;PC=a+1;cyc+=7;break;case 0x40:P=pop()&~fB;a=pop();a|=pop()<<8;PC=a;cyc+=7;break;
 case 0x4c:PC=f2();cyc+=4;break;case 0x6c:a=f2();PC=rd(a)|rd(a+1)<<8;cyc+=7;break;case 0x7c:a=f2()+X;PC=rd(a)|rd(a+1)<<8;cyc+=7;break;
 case 0x24:aZ;v=rd(a);P=(P&~(fN|fV|fZ))|(v&0xc0)|((A&v)?0:fZ);cyc+=4;break;case 0x2c:aA;v=rd(a);P=(P&~(fN|fV|fZ))|(v&0xc0)|((A&v)?0:fZ);cyc+=5;break;case 0x34:aZX;v=rd(a);P=(P&~(fN|fV|fZ))|(v&0xc0)|((A&v)?0:fZ);cyc+=4;break;case 0x3c:aAX;v=rd(a);P=(P&~(fN|fV|fZ))|(v&0xc0)|((A&v)?0:fZ);cyc+=5;break;case 0x89:v=f1();P=(P&~(fN|fV|fZ))|(v&0xc0)|((A&v)?0:fZ);cyc+=2;break;
 case 0x83:case 0x93:case 0xa3:case 0xb3:{u8 m=f1();switch(op){case 0x83:aZ;cyc+=7;break;case 0x93:aA;cyc+=8;break;case 0xa3:aZX;cyc+=7;break;default:aAX;cyc+=8;} v=rd(a);P=(P&~(fN|fV|fZ))|(v&0xc0)|((m&v)?0:fZ);break;}
 case 0x04:aZ;v=rd(a);P=(P&~(fN|fV|fZ))|(v&0xc0);v|=A;wr(a,v);if(!v)P|=fZ;cyc+=6;break;case 0x0c:aA;v=rd(a);P=(P&~(fN|fV|fZ))|(v&0xc0);v|=A;wr(a,v);if(!v)P|=fZ;cyc+=7;break;case 0x14:aZ;v=rd(a);P=(P&~(fN|fV|fZ))|(v&0xc0);v&=~A;wr(a,v);if(!v)P|=fZ;cyc+=6;break;case 0x1c:aA;v=rd(a);P=(P&~(fN|fV|fZ))|(v&0xc0);v&=~A;wr(a,v);if(!v)P|=fZ;cyc+=7;break;
 case 0x03:v=f1();var_=v;cyc+=5;break;case 0x13:vdcw(0,f1());cyc+=5;break;case 0x23:vdcw(1,f1());cyc+=5;break;
 case 0x43:{u8 m=f1();for(int i=0;i<8;i++)if(m>>i&1)A=mpr[i];cyc+=4;break;}case 0x53:{u8 m=f1();for(int i=0;i<8;i++)if(m>>i&1)mpr[i]=A;cyc+=5;break;}
 case 0x54:case 0xd4:cyc+=3;break;case 0xea:cyc+=2;break;case 0xf4:cyc+=2;P|=fT;break;
 case 0x73:blk(0);break;case 0xc3:blk(1);break;case 0xd3:blk(2);break;case 0xe3:blk(3);break;case 0xf3:blk(4);break;
 default:
  if((op&0x0f)==7){aZ;v=rd(a);int b=(op>>4)&7;if(op&0x80)v|=1<<b;else v&=~(1<<b);wr(a,v);cyc+=7;break;}
  if((op&0x0f)==15){aZ;v=rd(a);int b=(op>>4)&7;int8_t d=f1();int t=(v>>b)&1;if(!(op&0x80))t=!t;cyc+=6;if(t){PC+=d;cyc+=2;}break;}
  if(!crashed){crashed=0x10000|op;fprintf(stderr,"모르는 명령 %02X @%02X:%04X\n",op,mpr[(PC-1)>>13],PC-1);} cyc+=2;
 }
 if((pp>>13)<32)prof[pp]+=cyc-c0;
}
static void irq(int vec){push(PC>>8);push(PC);push(P&~fB);P=(P|fI)&~(fD|fT);PC=rd(vec)|rd(vec+1)<<8;cyc+=8;}
// 한 줄 그리기
static void draw(int y){ u32*o=fb+256*y; u16 cr=vr[5]; u8 bg[256];memset(bg,0,256); u16 col[256]; for(int x=0;x<256;x++)col[x]=cram[0];
 if(cr&0x80){ static const int W[4]={32,64,128,128}; int w=W[(vr[9]>>4)&3],h=(vr[9]&0x40)?64:32; int sy=byl&(h*8-1); for(int x=0;x<256;x++){int sx=(vr[7]+x)&(w*8-1); u16 b=vram[(sy>>3)*w+(sx>>3)]; int t=(b&0xfff)*16; int r=sy&7,k=7-(sx&7); u16 p0=vram[(t+r)&0x7fff],p1=vram[(t+r+8)&0x7fff]; int c=((p0>>k)&1)|((p0>>(8+k))&1)<<1|((p1>>k)&1)<<2|((p1>>(8+k))&1)<<3; if(c){bg[x]=1;col[x]=cram[(b>>12)*16+c];}} }
 if(cr&0x40){ u8 done[256];memset(done,0,256); int cnt=0; for(int i=0;i<64&&cnt<16;i++){ int syy=sat[i*4]&0x3ff,sxx=sat[i*4+1]&0x3ff,pt=(sat[i*4+2]>>1)&0x3ff,at=sat[i*4+3]; int hh=16<<((at>>12)&3); if(hh==128)hh=64; int ww=(at&0x100)?32:16; int ly=y+64-syy; if(ly<0||ly>=hh)continue; if(at&0x8000)ly=hh-1-ly; for(int cw=0;cw<ww/16&&cnt<16;cw++,cnt++){ int cx=(at&0x800)?(ww/16-1-cw):cw; int pa=pt; if(ww==32)pa=(pa&~1); if(hh==32)pa&=~2; if(hh==64)pa&=~6; pa+=cx+(ly>>4)*2; u16*d=&vram[(pa*64+(ly&15))&0x7fff]; for(int px=0;px<16;px++){int x=sxx-32+cw*16+px; if(x<0||x>255||done[x])continue; int k=(at&0x800)?px:15-px; int c=((d[0]>>k)&1)|((d[16]>>k)&1)<<1|((d[32]>>k)&1)<<2|((d[48]>>k)&1)<<3; if(c){done[x]=1; if((at&0x80)||!bg[x])col[x]=cram[256+(at&15)*16+c];} } } } 
  extern int sprmax; if(cnt>sprmax)sprmax=cnt; }
 for(int x=0;x<256;x++){u16 c=col[x];o[x]=c;} }
int sprmax;
void pce_reset(void){memset(ram,0,sizeof ram);memset(vr,0,sizeof vr);mpr[7]=0;P=fI;S=0xff;PC=rd(0xfffe)|rd(0xffff)<<8;cyc=0;line=0;vstat=0;}
long vb_busy; 
// 줄 단위로 이어 달리기. 멈춤 자리(bp)에 닿으면 1, 고장이면 2
static int inl=0; long lend; static long carry;
static int runline(void){ 
  if(!inl){ lend=cyc+455-carry; inl=1;
   if(line<224){ if(line==0)byl=vr[8]; else byl++; draw(line);} 
   if(line+64==(vr[6]&0x3ff)&&(vr[5]&4))vstat|=4;
   if(line==224){ if(satdma||(vr[15]&0x10)){memcpy(sat,vram+(vr[0x13]&0x7fff),512);satdma=0;} if(vr[5]&8)vstat|=0x20; } }
  static int skip=0;
  while(cyc<lend){ if((vstat&0x24)&&!(P&fI)&&!(irqmask&2))irq(0xfff8); 
    if(bp_off>=0&&(PC&0x1fff)==bp_off&&mpr[PC>>13]==bp_bank&&!skip){bpcyc=cyc;skip=1;return 1;}
    skip=0; step(); if(crashed)return 2; } carry=cyc-lend; inl=0; line++; if(line==263){line=0;frames++;return 3;} return 0; }
int pce_frame(void){ for(;;){int r=runline(); if(r==2)return 2; if(r==3)return 0; } }
int pce_until(int bank,int off,int maxfr){ bp_bank=bank;bp_off=off; int n=0; for(;;){int r=runline(); if(r==1){bp_off=-1;return 1;} if(r==2){bp_off=-1;return 2;} if(r==3&&++n>=maxfr){bp_off=-1;return 0;}} }
// 시험용: P 에 있을 수 없는 플래그(T, D)가 서거나 스택이 lim 아래로 내려가면 멈춘다
int until_badp(long n,int lim){ int depth=0; for(long i=0;i<n;i++){ if(!inl){ if(line==263){line=0;frames++;} lend=cyc+455-carry; inl=1; if(line+64==(vr[6]&0x3ff)&&(vr[5]&4))vstat|=4; if(line==224&&(vr[5]&8))vstat|=0x20; }
  if((vstat&0x24)&&!(P&fI)&&!(irqmask&2))irq(0xfff8); u8 op=rd(PC); step(); if(crashed)return 2; if((P&fT)||((P&fD)&&op==0x28)||S<lim)return 1; if(cyc>=lend){carry=cyc-lend;inl=0;line++;if(line==263){line=0;frames++;}} } return 0; }
