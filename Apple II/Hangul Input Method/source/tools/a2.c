// minimal Apple //e 128K + Disk II (slot 6) for testing.  NMOS or 65C02 core.
#include <stdint.h>
#include <string.h>
#include <stdlib.h>
typedef uint8_t u8;typedef uint16_t u16;
u8 M[65536],X_[65536],ROM[16384],P6[256];   // main, aux
u8 lcM[4096],lcX[4096];                      // LC bank 1 ($Dxxx bank1), bank2 lives in M/X_ at D000
int cmos;
int ramrd,ramwrt,altzp,intcx,slotc3,st80,page2,hires,text,mixed,col80,altch,an3=1,lcbank2=1,lcrd,lcwr=1,lcpre,intc8;
u8 kbd;unsigned long long cyc;long spk;
u8 A,X,Y,S,P;u16 PC;
u8 nib[2][35][6656];int nlen=6656;int htrk,drv,motor,phase,pos,q6,q7;long seeks;u8 wl;int dirty;
long wrongholes;
static u8 GCR[64]={0x96,0x97,0x9a,0x9b,0x9d,0x9e,0x9f,0xa6,0xa7,0xab,0xac,0xad,0xae,0xaf,0xb2,0xb3,0xb4,0xb5,0xb6,0xb7,0xb9,0xba,0xbb,0xbc,0xbd,0xbe,0xbf,0xcb,0xcd,0xce,0xcf,0xd3,0xd6,0xd7,0xd9,0xda,0xdb,0xdc,0xdd,0xde,0xdf,0xe5,0xe6,0xe7,0xe9,0xea,0xeb,0xec,0xed,0xee,0xef,0xf2,0xf3,0xf4,0xf5,0xf6,0xf7,0xf9,0xfa,0xfb,0xfc,0xfd,0xfe,0xff};
static int SK[16]={0,7,14,6,13,5,12,4,11,3,10,2,9,1,8,15};
void insert(u8*d){for(int t=0;t<35;t++){u8*o=nib[0][t];int n=0;
 for(int s=0;s<16;s++){for(int i=0;i<20;i++)o[n++]=0xff-(i&1);
  o[n++]=0xd5;o[n++]=0xaa;o[n++]=0x96;int v[4]={254,t,s,254^t^s};for(int i=0;i<4;i++){o[n++]=v[i]>>1|0xaa;o[n++]=v[i]|0xaa;}
  o[n++]=0xde;o[n++]=0xaa;o[n++]=0xeb;for(int i=0;i<6;i++)o[n++]=0xff;
  o[n++]=0xd5;o[n++]=0xaa;o[n++]=0xad;u8*q=d+(t*16+SK[s])*256;u8 b[343];memset(b,0,343);
  for(int i=0;i<256;i++){b[86+i]=q[i]>>2;int k=i%86,sh=i/86*2;u8 z=(q[i]&1)<<1|(q[i]>>1&1);b[k]|=z<<sh;}
  u8 l=0;for(int i=0;i<342;i++){o[n++]=GCR[l^b[i]];l=b[i];}o[n++]=GCR[l];
  o[n++]=0xde;o[n++]=0xaa;o[n++]=0xeb;}
 while(n<nlen){o[n]=0xff-(n&1);n++;}}}
static void diskio(int r){ // slot 6
 if(r<8){int p=r>>1;if(r&1){int cur=(htrk)&3;int d=(p-cur)&3;if(d==1&&htrk<68){htrk++;seeks++;}else if(d==3&&htrk>0){htrk--;seeks++;}}}
 else if(r==8)motor=0;else if(r==9)motor=1;else if(r==10)drv=0;else if(r==11)drv=1;
 else if(r==12)q6=0;else if(r==13)q6=1;else if(r==14)q7=0;else q7=1;}
static u8 dread(int r){diskio(r);if(r==12&&!q7){if(drv)return 0x7f;pos=(pos+1)%nlen;return nib[0][htrk>>1][pos];}
 if(r==14)return 0;return 0;}
static void lc(int a,int wr){int r=a&15;lcbank2=!(r&8);lcrd=((r&3)==0||(r&3)==3);if(r&1){if(!wr){if(lcpre)lcwr=1;lcpre=1;}else lcpre=0;}else{lcwr=0;lcpre=0;}}
static u8 ioread(u16 a){
 if(a<0xc010)return kbd;
 switch(a){case 0xc010:{u8 k=kbd;kbd&=127;return k;}
 case 0xc011:return lcbank2<<7;case 0xc012:return lcrd<<7;case 0xc013:return ramrd<<7;case 0xc014:return ramwrt<<7;case 0xc015:return intcx<<7;case 0xc016:return altzp<<7;case 0xc017:return slotc3<<7;case 0xc018:return st80<<7;case 0xc019:return (cyc%17030<12480)<<7;case 0xc01a:return text<<7;case 0xc01b:return mixed<<7;case 0xc01c:return page2<<7;case 0xc01d:return hires<<7;case 0xc01e:return altch<<7;case 0xc01f:return col80<<7;}
 if(a==0xc030)spk++;
 if(a>=0xc050&&a<0xc058){int v=a&1;switch(a&6){case 0:text=v;break;case 2:mixed=v;break;case 4:page2=v;break;case 6:hires=v;}}
 if(a==0xc05e)an3=0;if(a==0xc05f)an3=1;
 if(a>=0xc080&&a<0xc090)lc(a,0);
 if(a>=0xc0e0&&a<0xc0f0)return dread(a&15);
 return 0;}
static void iowrite(u16 a,u8 v){
 if(a<0xc010){int b=a&1;switch(a>>1&7){case 0:st80=b;break;case 1:ramrd=b;break;case 2:ramwrt=b;break;case 3:intcx=b;break;case 4:altzp=b;break;case 5:slotc3=b;break;case 6:col80=b;break;case 7:altch=b;}return;}
 if(a<0xc020){kbd&=127;return;}
 if(a>=0xc080&&a<0xc090){lc(a,1);return;}
 if(a>=0xc0e0&&a<0xc0f0){diskio(a&15);return;}
 ioread(a);}
static u8*bank(u16 a,int wr){
 if(a<0x200)return altzp?X_:M;
 if(a>=0xd000)return altzp?X_:M;
 if(st80&&a>=0x400&&a<0x800)return page2?X_:M;
 if(st80&&hires&&a>=0x2000&&a<0x4000)return page2?X_:M;
 return (wr?ramwrt:ramrd)?X_:M;}
u8 rd(u16 a){
 if(a<0xc000)return bank(a,0)[a];
 if(a<0xc100)return ioread(a);
 if(a<0xd000){
  if(a==0xcfff){intc8=0;return ROM[a-0xc000];}
  if(intcx)return ROM[a-0xc000];
  if(a>=0xc300&&a<0xc400&&!slotc3){intc8=1;return ROM[a-0xc000];}
  if(a>=0xc600&&a<0xc700)return P6[a&255];
  if(a>=0xc800&&intc8)return ROM[a-0xc000];
  return 0xa0;}
 if(!lcrd)return ROM[a-0xc000];
 if(a<0xe000&&!lcbank2)return (altzp?lcX:lcM)[a&4095];
 return bank(a,0)[a];}
void wr(u16 a,u8 v){
 if(a<0xc000){if(a>=0x400&&a<0x800&&(a&0x7f)>=0x78&&st80&&page2&&PC<0xc000&&PC>=0x9d00)wrongholes++;bank(a,1)[a]=v;return;}
 if(a<0xc100){iowrite(a,v);return;}
 if(a<0xd000){if(a==0xcfff)intc8=0;return;}
 if(!lcwr)return;
 if(a<0xe000&&!lcbank2)(altzp?lcX:lcM)[a&4095]=v;else bank(a,1)[a]=v;}
#define NZ(v) (P=(P&0x7d)|((v)&0x80)|(((v)&255)?0:2))
static u16 rw(u16 a){return rd(a)|rd(a+1)<<8;}
static u16 rz(u8 a){return rd(a)|rd((u8)(a+1))<<8;}
static void push(u8 v){wr(0x100|S--,v);}static u8 pop(){return rd(0x100|++S);}
static void adc(u8 v){int c=P&1;if(P&8){int l=(A&15)+(v&15)+c;if(l>9)l+=6;int h=(A>>4)+(v>>4)+(l>15);int z=A+v+c;P&=0x3c;if(!(z&255))P|=2;if(h&8)P|=0x80;if(~(A^v)&(A^(h<<4))&0x80)P|=0x40;if(h>9)h+=6;if(h>15)P|=1;A=(h<<4)|(l&15);if(cmos){P&=0x7d;NZ(A);}}
 else{int r=A+v+c;P&=0xbe;if(r>255)P|=1;if(~(A^v)&(A^r)&0x80)P|=0x40;A=r;NZ(A);}}
static void sbc(u8 v){int c=P&1;int r=A-v-!c;if(P&8){int l=(A&15)-(v&15)-!c;int h=(A>>4)-(v>>4);if(l<0){l-=6;h--;}if(h<0)h-=6;P&=0xbe;if(r>=0)P|=1;if((A^v)&(A^r)&0x80)P|=0x40;NZ(r);A=(h<<4)|(l&15);if(cmos)NZ(A);}
 else{P&=0xbe;if(r>=0)P|=1;if((A^v)&(A^r)&0x80)P|=0x40;A=r;NZ(A);}}
static void cmp(u8 r,u8 v){P=(P&~1)|(r>=v);NZ(r-v);}
int bad;
void step(){
 u8 o=rd(PC++);cyc+=2;u16 a=0;int m=-1; // m: 0 imm 1 zp 2 zpx 3 zpy 4 abs 5 absx 6 absy 7 indx 8 indy 9 (zp)
 #define IMM a=PC++
 #define ZP a=rd(PC++);cyc+=1
 #define ZPX a=(u8)(rd(PC++)+X);cyc+=2
 #define ZPY a=(u8)(rd(PC++)+Y);cyc+=2
 #define ABS a=rw(PC);PC+=2;cyc+=2
 #define ABX a=rw(PC)+X;PC+=2;cyc+=2
 #define ABY a=rw(PC)+Y;PC+=2;cyc+=2
 #define INX_ a=rz((u8)(rd(PC++)+X));cyc+=4
 #define INY_ a=rz(rd(PC++))+Y;cyc+=3
 #define IZP a=rz(rd(PC++));cyc+=3
 #define BR(c) {int8_t d=rd(PC++);if(c){PC+=d;cyc++;}break;}
 if((o&3)==1||(cmos&&(o&0x1f)==0x12)){
  switch(o&0x1f){case 1:INX_;break;case 5:ZP;break;case 9:IMM;break;case 13:ABS;break;case 0x11:INY_;break;case 0x15:ZPX;break;case 0x19:ABY;break;case 0x1d:ABX;break;case 0x12:IZP;break;}
  if(o==0x89){if(cmos){P=(P&~2)|((A&rd(a))?0:2);}return;}
  switch(o>>5){case 0:A|=rd(a);NZ(A);break;case 1:A&=rd(a);NZ(A);break;case 2:A^=rd(a);NZ(A);break;case 3:adc(rd(a));break;case 4:wr(a,A);break;case 5:A=rd(a);NZ(A);break;case 6:cmp(A,rd(a));break;case 7:sbc(rd(a));}
  return;}
 switch(o){
 case 0x00:PC++;push(PC>>8);push(PC);push(P|0x30);P|=4;PC=rw(0xfffe);cyc+=5;break;
 case 0x20:{u16 t=rd(PC++);push(PC>>8);push(PC);t|=rd(PC)<<8;PC=t;cyc+=4;break;}
 case 0x40:P=pop();PC=pop();PC|=pop()<<8;cyc+=4;break;
 case 0x60:PC=pop();PC|=pop()<<8;PC++;cyc+=4;break;
 case 0x4c:PC=rw(PC);cyc++;break;case 0x6c:a=rw(PC);PC=cmos?rw(a):(rd(a)|rd((a&0xff00)|((a+1)&255))<<8);cyc+=3;break;
 case 0x08:push(P|0x30);cyc++;break;case 0x28:P=pop();cyc+=2;break;case 0x48:push(A);cyc++;break;case 0x68:A=pop();NZ(A);cyc+=2;break;
 case 0x10:BR(!(P&128))case 0x30:BR(P&128)case 0x50:BR(!(P&64))case 0x70:BR(P&64)case 0x90:BR(!(P&1))case 0xb0:BR(P&1)case 0xd0:BR(!(P&2))case 0xf0:BR(P&2)
 case 0x18:P&=~1;break;case 0x38:P|=1;break;case 0x58:P&=~4;break;case 0x78:P|=4;break;case 0xb8:P&=~64;break;case 0xd8:P&=~8;break;case 0xf8:P|=8;break;
 case 0xaa:X=A;NZ(X);break;case 0x8a:A=X;NZ(A);break;case 0xa8:Y=A;NZ(Y);break;case 0x98:A=Y;NZ(A);break;case 0xba:X=S;NZ(X);break;case 0x9a:S=X;break;
 case 0xe8:X++;NZ(X);break;case 0xc8:Y++;NZ(Y);break;case 0xca:X--;NZ(X);break;case 0x88:Y--;NZ(Y);break;case 0xea:break;
 case 0xa2:X=rd(PC++);NZ(X);break;case 0xa6:ZP;X=rd(a);NZ(X);break;case 0xb6:ZPY;X=rd(a);NZ(X);break;case 0xae:ABS;X=rd(a);NZ(X);break;case 0xbe:ABY;X=rd(a);NZ(X);break;
 case 0xa0:Y=rd(PC++);NZ(Y);break;case 0xa4:ZP;Y=rd(a);NZ(Y);break;case 0xb4:ZPX;Y=rd(a);NZ(Y);break;case 0xac:ABS;Y=rd(a);NZ(Y);break;case 0xbc:ABX;Y=rd(a);NZ(Y);break;
 case 0x86:ZP;wr(a,X);break;case 0x96:ZPY;wr(a,X);break;case 0x8e:ABS;wr(a,X);break;
 case 0x84:ZP;wr(a,Y);break;case 0x94:ZPX;wr(a,Y);break;case 0x8c:ABS;wr(a,Y);break;
 case 0xe0:cmp(X,rd(PC++));break;case 0xe4:ZP;cmp(X,rd(a));break;case 0xec:ABS;cmp(X,rd(a));break;
 case 0xc0:cmp(Y,rd(PC++));break;case 0xc4:ZP;cmp(Y,rd(a));break;case 0xcc:ABS;cmp(Y,rd(a));break;
 case 0x24:ZP;goto bit;case 0x2c:ABS;bit:{u8 v=rd(a);P=(P&0x3d)|(v&0xc0)|((A&v)?0:2);break;}
 #define RMW(OP,z,zx,ab,ax) case z:ZP;goto OP;case zx:ZPX;goto OP;case ab:ABS;goto OP;case ax:ABX;
 case 0x0a:P=(P&~1)|A>>7;A<<=1;NZ(A);break;case 0x4a:P=(P&~1)|(A&1);A>>=1;NZ(A);break;
 case 0x2a:{int c=P&1;P=(P&~1)|A>>7;A=A<<1|c;NZ(A);break;}case 0x6a:{int c=P&1;P=(P&~1)|(A&1);A=A>>1|c<<7;NZ(A);break;}
 RMW(asl,6,0x16,0xe,0x1e)asl:{u8 v=rd(a);P=(P&~1)|v>>7;v<<=1;wr(a,v);NZ(v);cyc+=2;break;}
 RMW(lsr,0x46,0x56,0x4e,0x5e)lsr:{u8 v=rd(a);P=(P&~1)|(v&1);v>>=1;wr(a,v);NZ(v);cyc+=2;break;}
 RMW(rol,0x26,0x36,0x2e,0x3e)rol:{u8 v=rd(a);int c=P&1;P=(P&~1)|v>>7;v=v<<1|c;wr(a,v);NZ(v);cyc+=2;break;}
 RMW(ror,0x66,0x76,0x6e,0x7e)ror:{u8 v=rd(a);int c=P&1;P=(P&~1)|(v&1);v=v>>1|c<<7;wr(a,v);NZ(v);cyc+=2;break;}
 RMW(dec,0xc6,0xd6,0xce,0xde)dec:{u8 v=rd(a)-1;wr(a,v);NZ(v);cyc+=2;break;}
 RMW(inc,0xe6,0xf6,0xee,0xfe)inc:{u8 v=rd(a)+1;wr(a,v);NZ(v);cyc+=2;break;}
 default:
 if(cmos)switch(o){
  case 0x80:BR(1)case 0xda:push(X);cyc++;return;case 0x5a:push(Y);cyc++;return;case 0xfa:X=pop();NZ(X);return;case 0x7a:Y=pop();NZ(Y);return;
  case 0x1a:A++;NZ(A);return;case 0x3a:A--;NZ(A);return;case 0x64:ZP;wr(a,0);return;case 0x74:ZPX;wr(a,0);return;case 0x9c:ABS;wr(a,0);return;case 0x9e:ABX;wr(a,0);return;
  case 0x7c:a=rw(PC)+X;PC=rw(a);return;case 0x34:ZPX;goto b2;case 0x3c:ABX;b2:{u8 v=rd(a);P=(P&0x3d)|(v&0xc0)|((A&v)?0:2);return;}
  case 0x04:ZP;goto tsb;case 0x0c:ABS;tsb:{u8 v=rd(a);P=(P&~2)|((A&v)?0:2);wr(a,v|A);return;}
  case 0x14:ZP;goto trb;case 0x1c:ABS;trb:{u8 v=rd(a);P=(P&~2)|((A&v)?0:2);wr(a,v&~A);return;}
 }
 bad=1;}
}
void reset(int c){cmos=c;S=0xfd;P=0x34;text=1;PC=rw(0xfffc);}
long run(long n,int stopkey){ // stop when the keyboard has been polled idle
 unsigned long long e=cyc+n;while(cyc<e&&!bad)step();return cyc;}
int until(u16 pc,long n){unsigned long long e=cyc+n;while(cyc<e&&!bad){if(PC==pc)return 1;step();}return 0;}
/* type a string at a human pace: next key as soon as the strobe is cleared + gap cycles */
int typekeys(u8*s,int n,long gap){for(int i=0;i<n;i++){unsigned long long e=cyc+20000000;while((kbd&128)&&cyc<e&&!bad)step();if(kbd&128)return i;e=cyc+gap;while(cyc<e&&!bad)step();kbd=s[i]|128;}return n;}
#define G(t,n) t get_##n(){return n;} void set_##n(t v){n=v;}
G(int,PC)G(int,A)G(int,X)G(int,Y)G(int,S)G(int,P)G(int,bad)G(int,page2)G(int,text)G(int,hires)G(int,kbd)G(int,htrk)G(int,ramrd)G(int,col80)G(int,st80)G(int,an3)G(long,seeks)G(long,wrongholes)G(long,cyc)
