// fit S[c][v][t] ~ C[c][v][k(v,t)] | J[v][k] | T[t][v]  (weighted pixels), k-class of finals learned per vowel
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#define N 81
typedef unsigned char u8;
static u8 S[19][21][28][N]; static int W[19][21][28];
int main(int a,char**b){int K=atoi(b[1]);FILE*f=fopen("g9.in","rb");fread(S,1,sizeof S,f);fread(W,4,19*21*28,f);fclose(f);
 static u8 C[21][8][19][N],J[21][8][N],T[21][28][N];int cls[21][28];
 static u8 bC[21][8][19][N],bT[21][28][N],bJ[21][8][N];int bcl[21][28];long tot=0;int badks=0,bad=0;
 for(int v=0;v<21;v++){long best=1L<<60;
  for(int tr=0;tr<60;tr++){srand(tr*77+v);
   for(int t=1;t<28;t++)cls[v][t]=rand()%K;
   // init T = weighted AND over c
   for(int t=1;t<28;t++)for(int p=0;p<N;p++){int x=1;for(int c=0;c<19;c++)if(W[c][v][t]>1&&!S[c][v][t][p])x=0;T[v][t][p]=x;}
   long last=1L<<60,e;
   for(int it=0;it<14;it++){
    for(int k=0;k<K;k++)for(int c=0;c<19;c++)for(int p=0;p<N;p++){int s=0;for(int t=1;t<28;t++)if(cls[v][t]==k&&!T[v][t][p])s+=S[c][v][t][p]?W[c][v][t]:-W[c][v][t];C[v][k][c][p]=s>0;}
    for(int t=1;t<28;t++)for(int p=0;p<N;p++){int s=0;for(int c=0;c<19;c++)if(!C[v][cls[v][t]][c][p])s+=S[c][v][t][p]?W[c][v][t]:-W[c][v][t];T[v][t][p]=s>0;}
    e=0;
    for(int t=1;t<28;t++){long be=1L<<60;int bk=0;for(int k=0;k<K;k++){long q=0;for(int c=0;c<19;c++){int d=0;for(int p=0;p<N;p++)d+=(C[v][k][c][p]|T[v][t][p])!=S[c][v][t][p];q+=(long)(d+(d>0)*6)*W[c][v][t];}if(q<be){be=q;bk=k;}}cls[v][t]=bk;e+=be;}
    if(e>=last)break;last=e;}
   if(last<best){best=last;memcpy(bC[v],C[v],sizeof C[v]);memcpy(bT[v],T[v],sizeof T[v]);memcpy(bcl[v],cls[v],sizeof cls[v]);}
  }
  tot+=best;for(int c=0;c<19;c++)for(int t=1;t<28;t++){int d=0;for(int p=0;p<N;p++)d+=(bC[v][bcl[v][t]][c][p]|bT[v][t][p])!=S[c][v][t][p];if(d){bad++;if(W[c][v][t]>1)badks++;}}}
 fprintf(stderr,"K=%d cost %ld bad %d KSbad %d\n",K,tot,bad,badks);
 f=fopen(b[2],"wb");fwrite(bC,1,sizeof bC,f);fwrite(bT,1,sizeof bT,f);fwrite(bcl,4,21*28,f);fclose(f);}
