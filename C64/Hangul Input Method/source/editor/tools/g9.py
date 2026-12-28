"""Galmuri9 syllables as layers: initial(c,v,class) | medial(v,class) | final(t,v).  Classes from g9.c."""
import ana,galm,numpy as np,random
KS=galm.KS; G=ana.load('Galmuri9')
def bits(s): return sum(1<<((8-y)*16+15-x) for x,y in s)      # 16 bits per row, row 0 on top
S={(i//588,i//28%21,i%28):bits(G[0xac00+i][1]) for i in range(11172)}
def num(a): return sum(1<<(r*16+15-x) for r in range(9) for x in range(9) if a[r*9+x])
def AND(l):
    r=-1
    for x in l: r&=x
    return r
def solve(K,tries=200):
    d=open('g9_%d.out'%K,'rb').read(); n=21*8*19*81; C=np.frombuffer(d[:n],'u1').reshape(21,8,19,81); m=21*28*81
    T=np.frombuffer(d[n:n+m],'u1').reshape(21,28,81); cls=np.frombuffer(d[n+m:],'<i4').reshape(21,28)
    med={};need={};k_of={(v,t):(1+int(cls[v,t]) if t else 0) for v in range(21) for t in range(28)}
    for v in range(21):
        for k in range(K+1):
            L=[S[c,v,0] if k==0 else num(C[v,k-1,c]) for c in range(19)]
            med[v,k]=AND(L)
            for c in range(19): need['c',c,v,k]=(L[c]&~med[v,k],L[c])
        for t in range(1,28):
            x=num(T[v,t]); need['t',t,v,0]=(x&~med[v,k_of[v,t]],x|med[v,k_of[v,t]])
    shapes=[];slot={}
    for g in [('c',c) for c in range(19)]+[('t',t) for t in range(1,28)]:
        items=[(k,*n) for k,n in need.items() if k[:2]==g]; best=None
        for tr in range(tries):
            it=items[:]; random.Random(tr).shuffle(it)
            if tr==0: it.sort(key=lambda x:-bin(x[1]).count('1'))
            bins=[]
            for k,on,may in it:
                for b in bins:
                    if (b[0]|on)&~(b[1]&may)==0: b[0]|=on;b[1]&=may;b[2].append(k);break
                else: bins.append([on,may,[k]])
            if best is None or len(bins)<len(best): best=bins
        for on,may,ks in best:
            shapes.append(on)
            for k in ks: slot[k]=len(shapes)-1
    return med,shapes,slot,k_of
def render(sol,c,v,t):
    med,sh,sl,ko=sol; k=ko[v,t]
    return med[v,k]|sh[sl['c',c,v,k]]|(sh[sl['t',t,v,0]] if t else 0)
def rows(v):
    r=[(v>>16*i)&0xffff for i in range(9)]; on=[i for i in range(9) if r[i]]
    return (on[0],r[on[0]:on[-1]+1]) if on else (0,[])
if __name__=='__main__':
    for K in(2,3,4):
        sol=solve(K,60); sh=sol[1]; rr=[rows(v)[1] for v in sh]
        b2=sum(1+2*len(r) for r in rr); b1=sum(1+(1 if all(x&255==0 for x in r) else 2)*len(r) for r in rr)
        bad=[k for k in S if render(sol,*k)!=S[k]]; ks=[k for k in bad if k in KS]
        px=[bin(render(sol,*k)^S[k]).count('1') for k in bad]
        ex=sum(4+2*len(rows(S[k])[1]) for k in ks)
        print(K,'shapes',len(sh),'bytes',b2,'packed',b1,'medial',21*(K+1)*22,'ptr',(399*(K+1)+567)*2,'KS bad',len(ks),'exc bytes',ex,'other bad',len(bad)-len(ks),'mean/max px',sum(px)/len(px),max(px))
