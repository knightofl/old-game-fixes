// 간단한 Z80 코어 (공식 명령 + 이 게임에 필요한 것). 플래그 3/5 비트는 무시.
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
typedef uint8_t u8; typedef uint16_t u16;
typedef struct Z80{ u8 a,f,b,c,d,e,h,l,a2,f2,b2,c2,d2,e2,h2,l2,i,r; u16 ix,iy,sp,pc,ppc; u8 iff1,iff2,im,halt,eidelay; long cyc; void*ctx;
 u8(*rd)(struct Z80*,u16); void(*wr)(struct Z80*,u16,u8); u8(*fetch)(struct Z80*,u16); } Z80;
#define SF 0x80
#define ZF 0x40
#define HF 0x10
#define PF 0x04
#define NF 0x02
#define CF 0x01
static u8 par[256]; static int parinit;
static void z80_init(void){ if(!parinit){for(int i=0;i<256;i++){int p=0;for(int j=0;j<8;j++)p^=(i>>j)&1;par[i]=p?0:PF;}parinit=1;} }
#define RD(a) z->rd(z,(u16)(a))
#define WR(a,v) z->wr(z,(u16)(a),(u8)(v))
static inline u8 F1(Z80*z){return z->fetch(z,z->pc++);}
static inline u16 F2(Z80*z){u16 l=F1(z);return l|F1(z)<<8;}
static inline u16 R16(Z80*z,u16 a){return RD(a)|RD(a+1)<<8;}
static inline void W16(Z80*z,u16 a,u16 v){WR(a,v&255);WR(a+1,v>>8);}
static inline void PUSH(Z80*z,u16 v){z->sp-=2;W16(z,z->sp,v);} static inline u16 POP(Z80*z){u16 v=R16(z,z->sp);z->sp+=2;return v;}
#define BC (z->b<<8|z->c)
#define DE (z->d<<8|z->e)
#define HL (z->h<<8|z->l)
#define SBC_(v) (z->b=(v)>>8,z->c=(v)&255)
#define SDE_(v) (z->d=(v)>>8,z->e=(v)&255)
#define SHL_(v) (z->h=(v)>>8,z->l=(v)&255)
static u8 szp(u8 v){return (v&SF)|(v?0:ZF)|par[v];}
static void alu(Z80*z,int op,u8 v){ int a=z->a,r,c=z->f&CF; switch(op){
 case 0:case 1: c=op?c:0; r=a+v+c; z->f=(r&SF)|((r&255)?0:ZF)|((a^v^r)&HF)|(((a^r)&(v^r)&0x80)?PF:0)|(r>255?CF:0); z->a=r; break;
 case 2:case 3:case 7: c=op==3?c:0; r=a-v-c; z->f=(r&SF)|((r&255)?0:ZF)|((a^v^r)&HF)|(((a^v)&(a^r)&0x80)?PF:0)|NF|(r<0?CF:0); if(op!=7)z->a=r; break;
 case 4: z->a&=v; z->f=szp(z->a)|HF; break; case 5: z->a^=v; z->f=szp(z->a); break; case 6: z->a|=v; z->f=szp(z->a); break; } }
static u8 inc8(Z80*z,u8 v){v++; z->f=(z->f&CF)|(v&SF)|(v?0:ZF)|((v&15)?0:HF)|(v==0x80?PF:0);return v;}
static u8 dec8(Z80*z,u8 v){v--; z->f=(z->f&CF)|(v&SF)|(v?0:ZF)|((v&15)==15?HF:0)|(v==0x7f?PF:0)|NF;return v;}
static u16 add16(Z80*z,u16 a,u16 b){unsigned r=a+b; z->f=(z->f&(SF|ZF|PF))|(((a^b^r)>>8)&HF)|(r>0xffff?CF:0);return r;}
static u8 rot(Z80*z,int op,u8 v){int c; switch(op){case 0:c=v>>7;v=v<<1|c;break;case 1:c=v&1;v=v>>1|c<<7;break;case 2:c=v>>7;v=v<<1|(z->f&1);break;case 3:c=v&1;v=v>>1|(z->f&1)<<7;break;
 case 4:c=v>>7;v<<=1;break;case 5:c=v&1;v=(v>>1)|(v&0x80);break;case 6:c=v>>7;v=v<<1|1;break;default:c=v&1;v>>=1;} z->f=szp(v)|c;return v;}
static int cond(Z80*z,int c){static const u8 m[4]={ZF,CF,PF,SF};int t=(z->f&m[c>>1])!=0;return (c&1)?t:!t;}
static u8* reg(Z80*z,int r){switch(r){case 0:return&z->b;case 1:return&z->c;case 2:return&z->d;case 3:return&z->e;case 4:return&z->h;case 5:return&z->l;default:return&z->a;}}
static void z80_bad(Z80*z,const char*s,int op){fprintf(stderr,"BAD %s %02x at %04x\n",s,op,z->ppc);exit(2);}
static int z80_int(Z80*z){ if(!z->iff1||z->eidelay)return 0; if(z->halt){z->halt=0;} z->iff1=z->iff2=0; PUSH(z,z->pc); z->pc=0x38; z->cyc+=13; return 1;}
static void z80_nmi(Z80*z){ if(z->halt)z->halt=0; z->iff1=0; PUSH(z,z->pc); z->pc=0x66; z->cyc+=11;}
static void z80_step(Z80*z){
 z->eidelay=0; z->ppc=z->pc; if(z->halt){z->cyc+=4;return;}
 u8 op=F1(z); z->r++; int xy=0; u16*ixp=0;
 if(op==0xdd||op==0xfd){xy=1;ixp=op==0xdd?&z->ix:&z->iy;op=F1(z);z->cyc+=4;}
 int x=op>>6,y=(op>>3)&7,q=y&1,p=y>>1,zz=op&7; int8_t d=0;
 #define HLP (xy?*ixp:HL)
 #define SETHLP(v) do{u16 _v=(v);if(xy)*ixp=_v;else SHL_(_v);}while(0)
 #define DISP() (d=xy?(int8_t)F1(z):0)
 #define EA (u16)(xy?*ixp+d:HL)
 if(op==0xcb){ if(xy)DISP(); u8 o=F1(z);int X=o>>6,Y=(o>>3)&7,Zz=o&7; int mem=xy||Zz==6; u8 v=mem?RD(EA):*reg(z,Zz); z->cyc+=mem?(X==1?12:15):8; if(xy)z->cyc+=4;
  if(X==0)v=rot(z,Y,v); else if(X==1){z->f=(z->f&CF)|HF|((v>>Y&1)?((Y==7)?SF:0):(ZF|PF));return;} else if(X==2)v&=~(1<<Y); else v|=1<<Y;
  if(mem)WR(EA,v); else *reg(z,Zz)=v; return; }
 if(op==0xed){ u8 o=F1(z); int X=o>>6,Y=(o>>3)&7,Zz=o&7,Q=Y&1,Pp=Y>>1; 
  if(X==1){ 
   if(Zz==2){int a=HL,b=Pp==0?BC:Pp==1?DE:Pp==2?HL:z->sp,c=z->f&1,r; z->cyc+=15; if(Q){r=a+b+c;z->f=((r>>8)&SF)|((r&0xffff)?0:ZF)|(((a^b^r)>>8)&HF)|(((a^r)&(b^r)&0x8000)?PF:0)|(r>0xffff?CF:0);}else{r=a-b-c;z->f=((r>>8)&SF)|((r&0xffff)?0:ZF)|(((a^b^r)>>8)&HF)|(((a^b)&(a^r)&0x8000)?PF:0)|NF|(r<0?CF:0);} SHL_(r&0xffff);return;}
   if(Zz==3){u16 a=F2(z);z->cyc+=20;if(Q){u16 v=R16(z,a);if(Pp==0)SBC_(v);else if(Pp==1)SDE_(v);else if(Pp==2)SHL_(v);else z->sp=v;}else W16(z,a,Pp==0?BC:Pp==1?DE:Pp==2?HL:z->sp);return;}
   if(Zz==4){u8 v=z->a;z->a=0;alu(z,2,v);z->cyc+=8;return;}
   if(Zz==5){z->pc=POP(z);z->iff1=z->iff2;z->cyc+=14;return;}
   if(Zz==6){z->im=Y==2?1:Y==3?2:0;z->cyc+=8;return;}
   z80_bad(z,"ED",o); }
  if(X==2&&Zz<2&&Y>=4){int dir=(Y&1)?-1:1; if(Zz==0){WR(DE,RD(HL));SDE_((u16)(DE+dir));SHL_((u16)(HL+dir));SBC_((u16)(BC-1));z->f=(z->f&(SF|ZF|CF))|(BC?PF:0);z->cyc+=16;if(Y>=6&&BC){z->pc-=2;z->cyc+=5;}return;}}
  z80_bad(z,"ED",o); }
 if(x==0)switch(zz){
  case 0: if(y==0){z->cyc+=4;return;} if(y==1){u8 t=z->a;z->a=z->a2;z->a2=t;t=z->f;z->f=z->f2;z->f2=t;z->cyc+=4;return;}
   {int8_t e=(int8_t)F1(z);int t; if(y==2){t=--z->b!=0;z->cyc+=t?13:8;}else{t=y==3?1:cond(z,y-4);z->cyc+=t?12:7;} if(t)z->pc+=e;return;}
  case 1: if(!q){u16 v=F2(z);z->cyc+=10;if(p==0)SBC_(v);else if(p==1)SDE_(v);else if(p==2)SETHLP(v);else z->sp=v;}else{u16 b=p==0?BC:p==1?DE:p==2?HLP:z->sp;SETHLP(add16(z,HLP,b));z->cyc+=11;}return;
  case 2: switch(y){case 0:WR(BC,z->a);z->cyc+=7;return;case 1:z->a=RD(BC);z->cyc+=7;return;case 2:WR(DE,z->a);z->cyc+=7;return;case 3:z->a=RD(DE);z->cyc+=7;return;
   case 4:{u16 a=F2(z);W16(z,a,HLP);z->cyc+=16;return;}case 5:{u16 a=F2(z);SETHLP(R16(z,a));z->cyc+=16;return;}case 6:{u16 a=F2(z);WR(a,z->a);z->cyc+=13;return;}default:{u16 a=F2(z);z->a=RD(a);z->cyc+=13;return;}}
  case 3: {int dd=q?-1:1;z->cyc+=6;if(p==0)SBC_((u16)(BC+dd));else if(p==1)SDE_((u16)(DE+dd));else if(p==2)SETHLP(HLP+dd);else z->sp+=dd;return;}
  case 4:case 5: if(y==6){DISP();u8 v=RD(EA);v=zz==4?inc8(z,v):dec8(z,v);WR(EA,v);z->cyc+=xy?19:11;}else{u8*r=reg(z,y);*r=zz==4?inc8(z,*r):dec8(z,*r);z->cyc+=4;}return;
  case 6: if(y==6){DISP();u8 v=F1(z);WR(EA,v);z->cyc+=xy?15:10;}else{*reg(z,y)=F1(z);z->cyc+=7;}return;
  case 7: z->cyc+=4;switch(y){case 0:{int c=z->a>>7;z->a=z->a<<1|c;z->f=(z->f&(SF|ZF|PF))|c;return;}case 1:{int c=z->a&1;z->a=z->a>>1|c<<7;z->f=(z->f&(SF|ZF|PF))|c;return;}
   case 2:{int c=z->a>>7;z->a=z->a<<1|(z->f&1);z->f=(z->f&(SF|ZF|PF))|c;return;}case 3:{int c=z->a&1;z->a=z->a>>1|(z->f&1)<<7;z->f=(z->f&(SF|ZF|PF))|c;return;}
   case 4:{int a=z->a,c=z->f&CF,n=z->f&NF,h=z->f&HF,add=0;if(h||(a&15)>9)add|=6;if(c||a>0x99){add|=0x60;c=1;}int nh=n?(h&&(a&15)<6):((a&15)>9);a=n?a-add:a+add;z->a=a;z->f=szp(z->a)|n|(nh?HF:0)|c;return;}
   case 5:z->a=~z->a;z->f|=HF|NF;return;case 6:z->f=(z->f&(SF|ZF|PF))|CF;return;default:z->f=(z->f&(SF|ZF|PF))|((z->f&CF)?HF:CF);return;}
 }
 if(x==1){ if(op==0x76){z->halt=1;z->cyc+=4;return;} if(y==6){DISP();WR(EA,*reg(z,zz));z->cyc+=xy?15:7;}else if(zz==6){DISP();*reg(z,y)=RD(EA);z->cyc+=xy?15:7;}else{*reg(z,y)=*reg(z,zz);z->cyc+=4;}return;}
 if(x==2){ if(zz==6){DISP();alu(z,y,RD(EA));z->cyc+=xy?15:7;}else{alu(z,y,*reg(z,zz));z->cyc+=4;}return;}
 switch(zz){
  case 0:if(cond(z,y)){z->pc=POP(z);z->cyc+=11;}else z->cyc+=5;return;
  case 1:if(!q){u16 v=POP(z);z->cyc+=10;if(p==0)SBC_(v);else if(p==1)SDE_(v);else if(p==2)SETHLP(v);else{z->a=v>>8;z->f=v;}return;}
   if(p==0){z->pc=POP(z);z->cyc+=10;return;}if(p==1){u8 t;
    #define SW(m) t=z->m;z->m=z->m##2;z->m##2=t
    SW(b);SW(c);SW(d);SW(e);SW(h);SW(l);z->cyc+=4;return;}
   if(p==2){z->pc=HLP;z->cyc+=4;return;} z->sp=HLP;z->cyc+=6;return;
  case 2:{u16 a=F2(z);if(cond(z,y))z->pc=a;z->cyc+=10;return;}
  case 3:switch(y){case 0:z->pc=F2(z);z->cyc+=10;return;case 4:{u16 v=R16(z,z->sp);W16(z,z->sp,HLP);SETHLP(v);z->cyc+=19;return;}case 5:{u16 t=DE;SDE_(HL);SHL_(t);z->cyc+=4;return;}case 6:z->iff1=z->iff2=0;z->cyc+=4;return;case 7:z->iff1=z->iff2=1;z->eidelay=1;z->cyc+=4;return;} z80_bad(z,"op",op);
  case 4:{u16 a=F2(z);if(cond(z,y)){PUSH(z,z->pc);z->pc=a;z->cyc+=17;}else z->cyc+=10;return;}
  case 5:if(!q){z->cyc+=11;PUSH(z,p==0?BC:p==1?DE:p==2?HLP:(z->a<<8|z->f));return;} {u16 a=F2(z);PUSH(z,z->pc);z->pc=a;z->cyc+=17;return;}
  case 6:alu(z,y,F1(z));z->cyc+=7;return;
  case 7:PUSH(z,z->pc);z->pc=y*8;z->cyc+=11;return;
 }
}
