// 68705P5 코어 + 내부 타이머(간이)
typedef struct M68{ u8 a,x,sp,cc; u16 pc,ppc; u8 m[2048]; u8 rom[2048]; long cyc; int irq,stop; void*ctx; u8 ddra,ddrb,ddrc,pa,pb; int tprescale; u8 (*rd)(struct M68*,u16); void (*wr)(struct M68*,u16,u8);} M68;
#define mC 1
#define mZ 2
#define mN 4
#define mI 8
#define mH 16
static inline void nz(M68*c,u8 v){c->cc=(c->cc&~(mN|mZ))|(v?0:mZ)|((v&0x80)?mN:0);}
static void mpush(M68*c,u8 v){c->wr(c,c->sp,v);c->sp--;if(c->sp<0x60)c->sp=0x7f;} static u8 mpop(M68*c){c->sp++;if(c->sp>0x7f)c->sp=0x60;return c->rd(c,c->sp);}
static void mirq(M68*c,u16 vec){ mpush(c,c->pc&255);mpush(c,c->pc>>8);mpush(c,c->x);mpush(c,c->a);mpush(c,c->cc|0xe0);c->cc|=mI;c->pc=(c->rom[vec]<<8|c->rom[vec+1])&0x7ff;c->cyc+=11;}
static void m68_step(M68*c){
 c->ppc=c->pc; u8 op=c->rd(c,c->pc++); int hi=op>>4,lo=op&15; 
 #define G c->rd(c,c->pc++)
 if(hi==0){u8 a=G;int8_t r=G;u8 v=c->rd(c,a);int b=(v>>(lo>>1))&1;c->cc=(c->cc&~mC)|b;if(b==!(lo&1))c->pc+=r;c->cyc+=10;c->pc&=0x7ff;return;}
 if(hi==1){u8 a=G;u8 v=c->rd(c,a);if(lo&1)v&=~(1<<(lo>>1));else v|=1<<(lo>>1);c->wr(c,a,v);c->cyc+=7;return;}
 if(hi==2){int8_t r=G;int t=0;switch(lo>>1){case 0:t=1;break;case 1:t=!(c->cc&(mC|mZ));break;case 2:t=!(c->cc&mC);break;case 3:t=!(c->cc&mZ);break;case 4:t=!(c->cc&mH);break;case 5:t=!(c->cc&mN);break;case 6:t=!(c->cc&mI);break;case 7:t=c->irq;/*BIL*/break;} if(lo&1)t=!t; if(t)c->pc+=r;c->cyc+=4;c->pc&=0x7ff;return;}
 if(hi<8){u16 a=0;u8 v;if(hi==3){a=G;v=c->rd(c,a);c->cyc+=6;}else if(hi==4){v=c->a;c->cyc+=4;}else if(hi==5){v=c->x;c->cyc+=4;}else if(hi==6){a=G+c->x;v=c->rd(c,a);c->cyc+=7;}else{a=c->x;v=c->rd(c,a);c->cyc+=6;}
  int cy=c->cc&mC,n=cy;switch(lo){case 0:n=v!=0;v=-v;break;case 3:v=~v;n=1;break;case 4:n=v&1;v>>=1;break;case 6:n=v&1;v=v>>1|cy<<7;break;case 7:n=v&1;v=(v>>1)|(v&0x80);break;case 8:n=v>>7;v<<=1;break;case 9:n=v>>7;v=v<<1|cy;break;case 10:v--;break;case 12:v++;break;case 13:break;case 15:v=0;break;default:fprintf(stderr,"BAD6805 %02x %03x\n",op,c->ppc);exit(3);}
  c->cc=(c->cc&~mC)|n;nz(c,v);if(lo==13)return;if(hi==4)c->a=v;else if(hi==5)c->x=v;else c->wr(c,a,v);return;}
 if(hi==8){ if(op==0x80){c->cc=mpop(c);c->a=mpop(c);c->x=mpop(c);c->pc=mpop(c)<<8;c->pc|=mpop(c);c->pc&=0x7ff;c->cyc+=9;return;} if(op==0x81){c->pc=mpop(c)<<8;c->pc|=mpop(c);c->pc&=0x7ff;c->cyc+=6;return;} fprintf(stderr,"BAD6805 %02x %03x\n",op,c->ppc);exit(3);}
 if(hi==9){c->cyc+=2;switch(op){case 0x97:c->x=c->a;return;case 0x98:c->cc&=~mC;return;case 0x99:c->cc|=mC;return;case 0x9a:c->cc&=~mI;return;case 0x9b:c->cc|=mI;return;case 0x9c:c->sp=0x7f;return;case 0x9d:return;case 0x9f:c->a=c->x;return;}fprintf(stderr,"BAD6805 %02x %03x\n",op,c->ppc);exit(3);}
 u16 a;static const int cy[6]={2,4,5,6,5,4};c->cyc+=cy[hi-10]; 
 if(hi==10){ if(lo==13){int8_t r=G;mpush(c,c->pc&255);mpush(c,c->pc>>8);c->pc=(c->pc+r)&0x7ff;c->cyc+=6;return;} a=c->pc++; }
 else if(hi==11)a=G;else if(hi==12){a=G<<8;a|=G;}else if(hi==13){a=G<<8;a|=G;a+=c->x;}else if(hi==14)a=G+c->x;else a=c->x;
 a&=0x7ff;
 if(lo==12){c->pc=a;return;} if(lo==13){mpush(c,c->pc&255);mpush(c,c->pc>>8);c->pc=a;c->cyc+=3;return;}
 if(lo==7){nz(c,c->a);c->wr(c,a,c->a);return;} if(lo==15){nz(c,c->x);c->wr(c,a,c->x);return;}
 u8 v=c->rd(c,a);int r,C=c->cc&mC;switch(lo){case 0:r=c->a-v;c->cc=(c->cc&~mC)|(r<0);c->a=r;nz(c,c->a);return;case 1:r=c->a-v;c->cc=(c->cc&~mC)|(r<0);nz(c,r);return;case 2:r=c->a-v-C;c->cc=(c->cc&~mC)|(r<0);c->a=r;nz(c,c->a);return;case 3:r=c->x-v;c->cc=(c->cc&~mC)|(r<0);nz(c,r);return;
 case 4:c->a&=v;nz(c,c->a);return;case 5:nz(c,c->a&v);return;case 6:c->a=v;nz(c,v);return;case 8:c->a^=v;nz(c,c->a);return;case 9:case 11:r=c->a+v+(lo==9?C:0);c->cc=(c->cc&~(mC|mH))|(r>255)|(((c->a^v^r)&16)?mH:0);c->a=r;nz(c,c->a);return;case 10:c->a|=v;nz(c,c->a);return;case 14:c->x=v;nz(c,v);return;}
}
