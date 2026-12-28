import ana,struct,subprocess,random,sys,numpy as np
G=ana.load('Galmuri7'); H={i:G[0xac00+i][1] for i in range(11172)}
KS=set()
for a in range(0xb0,0xc9):
    for b in range(0xa1,0xff):
        o=ord(bytes([a,b]).decode('euc-kr'))-0xac00; KS.add((o//588,o//28%21,o%28))
key=lambda i:(i//588,i//28%21,i%28)
bits=lambda s: sum(1<<((7-y)*8+7-x) for x,y in s)       # row 0 = top (y=7), 8 rows
S={key(i):bits(H[i]) for i in H}
def fit(K,lo=2):
    im=bytearray();w=[]
    for c in range(19):
        for v in range(21):
            for t in range(28): im+=bytes(S[c,v,t]>>(r*8+7-x)&1 for r in range(8) for x in range(8)); w.append(40 if (c,v,t) in KS else lo)
    open('g7.in','wb').write(im+struct.pack('<%di'%len(w),*w)); subprocess.run(['./g7',str(K),'g7_%d.out'%K])
def num(a): return sum(1<<(r*8+7-x) for r in range(8) for x in range(8) if a[r*8+x])
def AND(l):
    r=-1
    for x in l:r&=x
    return r
def solve(K,tries=200):
    d=open('g7_%d.out'%K,'rb').read(); n=21*8*19*64;m=21*28*64
    C=np.frombuffer(d[:n],'u1').reshape(21,8,19,64);T=np.frombuffer(d[n:n+m],'u1').reshape(21,28,64);cls=np.frombuffer(d[n+m:],'<i4').reshape(21,28)
    med={};need={};ko={(v,t):(1+int(cls[v,t]) if t else 0) for v in range(21) for t in range(28)}
    for v in range(21):
        for k in range(K+1):
            L=[S[c,v,0] if k==0 else num(C[v,k-1,c]) for c in range(19)]; med[v,k]=AND(L)
            for c in range(19): need['c',c,v,k]=(L[c]&~med[v,k],L[c])
        for t in range(1,28): x=num(T[v,t]);o=med[v,ko[v,t]];need['t',t,v,0]=(x&~o,x|o)
    shapes=[];slot={}
    for g in [('c',c) for c in range(19)]+[('t',t) for t in range(1,28)]:
        items=[(k,*n) for k,n in need.items() if k[:2]==g];best=None
        for tr in range(tries):
            it=items[:];random.Random(tr).shuffle(it);bins=[]
            for k,on,may in it:
                for b in bins:
                    if (b[0]|on)&~(b[1]&may)==0:b[0]|=on;b[1]&=may;b[2].append(k);break
                else:bins.append([on,may,[k]])
            if best is None or len(bins)<len(best):best=bins
        for on,may,ks in best:
            shapes.append(on)
            for k in ks:slot[k]=len(shapes)-1
    return med,shapes,slot,ko
def render(sol,c,v,t):
    med,sh,sl,ko=sol;k=ko[v,t]; return med[v,k]|sh[sl['c',c,v,k]]|(sh[sl['t',t,v,0]] if t else 0)
def rows(v):
    r=[(v>>8*i)&255 for i in range(8)];on=[i for i in range(8) if r[i]]
    return (on[0],r[on[0]:on[-1]+1]) if on else (0,[])
if __name__=='__main__':
    a=set().union(*H.values());print('x',min(p[0] for p in a),max(p[0] for p in a),'y',min(p[1] for p in a),max(p[1] for p in a))
    for K in(1,2,3,4):
        fit(K);sol=solve(K,60);bad=[k for k in S if render(sol,*k)!=S[k]];ks=[k for k in bad if k in KS]
        recs={bytes(rows(v)[1])+bytes([rows(v)[0]]) for v in sol[1]}
        nmed=len(set(sol[0].values()))
        print(K,'shapes',len(sol[1]),'uniq',len(recs),'bytes',sum(len(r) for r in recs),'ptr',(399*(K+1)+567)*2,'KSbad',len(ks),'excbytes',sum(len(rows(S[k])[1])+4 for k in ks),'other',len(bad)-len(ks))
