"""Split Galmuri14 syllables into initial/medial/final layers, pixel for pixel, sharing layers wherever that changes nothing."""
from ana import load
G=load('Galmuri14')
def bits(s):   # pixel set -> int, 14x14, x 1..14 y 0..13 (y 13 = top)
    v=0
    for x,y in s: v|=1<<((13-y)*16+(15-x))
    return v
S={(i//588,i//28%21,i%28):bits(G[0xac00+i][1]) for i in range(11172)}
KS=set()
for a in range(0xb0,0xc9):
    for b in range(0xa1,0xff):
        o=ord(bytes([a,b]).decode('euc-kr'))-0xac00; KS.add((o//588,o//28%21,o%28))
def AND(l):
    r=-1
    for x in l:r&=x
    return r
def fit(pairs):
    "layer that fixes most: pairs of (weight, wanted glyph, already covered by the other layers)"
    from collections import Counter
    n=Counter()
    for w,g,o in pairs:
        for m,sg in((g&~o,w),(FULL&~g&~o,-w)):
            while m: l=m&-m; n[l]+=sg; m^=l
    return sum(p for p,x in n.items() if x>0)
FULL=sum(0xffff<<(16*r) for r in range(14))
W=lambda k:50 if k in KS else 1
def solve():
    R=range;T=R(1,28)
    J0=[AND(S[c,v,0] for c in R(19)) for v in R(21)]
    J1=[AND(S[c,v,t] for c in R(19) for t in T) for v in R(21)]
    C1={(c,v):AND(S[c,v,t] for t in T)&~J1[v] for c in R(19) for v in R(21)}
    F={(v,t):AND(S[c,v,t] for c in R(19))&~J1[v] for v in R(21) for t in T}
    for it in R(3):
        for v in R(21):
            for c in R(19): C1[c,v]=fit((W((c,v,t)),S[c,v,t],J1[v]|F[v,t]) for t in T)
            for t in T: F[v,t]=fit((W((c,v,t)),S[c,v,t],J1[v]|C1[c,v]) for c in R(19))
    need={}
    for c in R(19):
        for v in R(21):
            need['c',0,c,v]=(S[c,v,0]&~J0[v],S[c,v,0]); need['c',1,c,v]=(C1[c,v]&~J1[v],C1[c,v]|J1[v])
    for v in R(21):
        for t in T: need['t',0,t,v]=(F[v,t]&~J1[v],F[v,t]|J1[v])
    shapes=[];slot={}
    for grp in [('c',c) for c in R(19)]+[('t',t) for t in R(1,28)]:
        items=[(k,*n) for k,n in need.items() if k[0]==grp[0] and k[2]==grp[1]]
        best=None
        import random
        for tr in R(300):
            rr=random.Random(tr); it=items[:]
            if tr: rr.shuffle(it)
            else: it.sort(key=lambda x:-bin(x[1]).count('1'))
            bins=[]
            for k,on,may in it:
                for b in bins:
                    if (b[0]|on)&~(b[1]&may)==0: b[0]|=on;b[1]&=may;b[2].append(k);break
                else: bins.append([on,may,[k]])
            if best is None or len(bins)<len(best): best=bins
        for on,may,ks in best:
            shapes.append(on)
            for k in ks: slot[k]=len(shapes)-1
    return J0,J1,shapes,slot
def render(sol,c,v,t):
    J0,J1,sh,sl=sol
    return J1[v]|sh[sl['c',1,c,v]]|sh[sl['t',0,t,v]] if t else J0[v]|sh[sl['c',0,c,v]]
if __name__=='__main__':
    sol=solve(); sh=sol[2]
    print('shapes',len(sh),'cho',len({v for k,v in sol[3].items() if k[0]=='c'}),'jong',len({v for k,v in sol[3].items() if k[0]=='t'}))
    bad={k:bin(render(sol,*k)^g).count('1') for k,g in S.items() if render(sol,*k)!=g}
    print('inexact',len(bad),'KS inexact',[(chr(0xac00+k[0]*588+k[1]*28+k[2]),n) for k,n in bad.items() if k in KS][:80],max(bad.values()))
    import collections; print(collections.Counter((k[2] and 'TF'[0], k[1]) for k in bad).most_common(8))
    rows=sum(max(1,(v.bit_length()-1)//16-(((v&-v).bit_length()-1)//16)+1) for v in sh if v); print('row bytes',rows*2, 'full',len(sh)*28)
