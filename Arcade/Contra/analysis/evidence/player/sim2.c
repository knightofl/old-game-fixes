// exhaustive search of player states over a static type map (type 3 stages, 1 px/frame): can floor_wall / floor_block loop?
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
typedef struct{short p;short v8;signed char vy;unsigned char fl;}S; // v8: height*8 (-512..2047), vy *8, fl: b0-1 state(0,1,3) b2 rising b3 face left b4 lowflag b5 vx valid.. b5-6 vx+1 b7 fallin
int W,N; unsigned char g[64][1024]; 
static int code(int p,int feet){ if(p<0)p=0; int c=p>>3; if(c>=W)c=W-1; return g[(feet&255)>>3][c]; }
#define VN 2560
static unsigned char *seen; static size_t idx(S s){ return ((((size_t)s.p*VN+(s.v8+512))*100+(s.vy+34))*256+s.fl); }
unsigned *par; unsigned char*inp; size_t cur=0; int curi=0; static void path(void);
S *q; size_t qh=0,qt=0,cap=1u<<28; 
static void push(S s){ if(s.p<0||s.p>=W*8||s.v8<-512||s.v8>=2047)return; size_t i=idx(s); if(seen[i>>3]>>(i&7)&1)return; seen[i>>3]|=1<<(i&7); par[qt]=cur;inp[qt]=curi;q[qt++&(cap-1)]=s; if(qt-qh>=cap){puts("queue");exit(1);} }
int hangs=0,seencol[1024];
static void path(void){ static size_t t[100000];int n=0; size_t c=cur; while(n<99999){t[n++]=c; if(c==par[c])break; c=par[c];} printf("  path %d frames; start p=%X v=%X;",n,q[t[n-1]].p,q[t[n-1]].v8>>3); int k=n>75?75:n; for(int i=k-1;i>=0;i--){S s=q[t[i]]; printf(" %d:%X/%X.%d",inp[t[i]],s.p,(s.v8>>3)+32,s.v8&7);} printf(" then %d\n",curi);}

#define MK(st,r,f,l,vx,fi) ((st)|(r)<<2|(f)<<3|(l)<<4|((vx)+1)<<5|(fi)<<7)
static void test(S o,int p,int v8,int vy,int st,int r,int f,int l,int vx,int fi){ // after move
  int op=o.p, ov=o.v8; 
  if(v8<0){ push((S){p,v8,vy,MK(st,r,f,l,vx,fi)}); return; }
  if((v8>>3)>0xE0) return; // dead
  for(int n=0;n<4;n++){ int c=code(p,(v8>>3)+32);
    if(c==3&&!fi){ if(p==op){ hangs++; if(!seencol[p>>3]++){printf("HANG code3 p=%X feet=%X vy=%d st=%d old feet=%X\n",p,(v8>>3)+32,vy,st,(ov>>3)+32);path();} return;} p=op; continue; }
    if(c==7&&!fi){ if(p==op&&(vy>=0||v8==ov)){ if(hangs++<40)printf("HANG code7 p=%X feet=%X vy=%d\n",p,(v8>>3)+32,vy); return;} p=op; if(vy<0)v8=ov&~7; continue; }
    if(c==6)l=1;
    if(c==0||c==3||c==7){ if(c==0)fi=0; if(vy>=0)r=0; if(st!=1){st=1;vx=f?-1:1;vy=0;r=1;} push((S){p,v8,vy,MK(st,r,f,l,vx,fi)}); return; }
    // 1 2 6
    if(st==1){ if(r){ push((S){p,v8,vy,MK(st,r,f,l,vx,fi)}); return; }
      int k=ov>>3; do k++; while(!code(p,k+31)&&k<300); push((S){p,(k)*8,0,MK(c==2?3:0,0,f,l,0,0)}); return; }
    push((S){p,v8,0,MK(c==2?3:0,0,f,l,0,0)}); return; }
}
int main(int c,char**a){ FILE*f=fopen(a[1],"r"); fscanf(f,"%d %d",&W,&N); for(int i=0;i<N;i++)for(int j=0;j<W;j++){int x;fscanf(f,"%d",&x);g[i][j]=x;}
  seen=calloc((size_t)W*8*VN*100*32,1); par=malloc(cap*4); inp=malloc(cap); q=malloc(cap*sizeof(S)); int resp=atoi(a[2]);
  cur=qt; push((S){0x60,0x30*8,0,MK(1,0,0,0,0,1)}); if(resp==2){qt=qh=0;} if(resp)for(int p=0;p<W*8;p++)cur=qt,push((S){p,0x30*8,0,MK(1,0,0,0,0,1)});
  while(qh<qt){ cur=qh; S s=q[qh++]; int st=s.fl&3,r=s.fl>>2&1,fc=s.fl>>3&1,l=s.fl>>4&1,vx=(s.fl>>5&3)-1,fi=s.fl>>7;
    if((s.v8>>3)>0xAF)l=1; else if(code(s.p,(s.v8>>3)+32)!=6)l=0;
    if(st==1){ int vy=s.vy+1; if(vy>=64)vy=s.vy; for(int d=-1;d<=1;d++){ curi=d<0?1:d?2:0; int nx=d?d:vx,nf=d?d<0:fc; test(s,s.p+nx,s.v8+vy,vy,1,r,nf,l,nx,fi);} }
    else for(int d=-1;d<=1;d++){ curi=d<0?1:d?2:0; int nf=d?d<0:fc; test(s,s.p+d,s.v8,0,st,0,nf,l,0,0);
      if(st==0){ curi+=32; test(s,s.p+d,s.v8-32,-32,1,1,nf,l,d,0); curi=40; if(!d&&!l) push((S){s.p,s.v8+128,0,MK(1,1,fc,l,0,0)}); } } }
  printf("%s states %zu hangs %d\n",a[1],qt,hangs); }
