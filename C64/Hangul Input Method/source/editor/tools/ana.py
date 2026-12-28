import re,sys,collections
def load(fn):
    t=open('/tmp/gal/package/dist/%s.bdf'%fn).read(); G={}
    for m in re.finditer(r'ENCODING (\d+)\n.*?DWIDTH (\d+).*?BBX (-?\d+) (-?\d+) (-?\d+) (-?\d+)\nBITMAP\n(.*?)ENDCHAR',t,re.S):
        e=int(m[1]); 
        if not(32<=e<127 or 0xac00<=e<0xd7a4 or 0x3131<=e<=0x3163): continue
        w,h,x,y=map(int,m.group(3,4,5,6)); px=set()
        for r,l in enumerate(m[7].split()):
            v=int(l,16);n=len(l)*4
            for i in range(w):
                if v>>(n-1-i)&1: px.add((x+i,y+h-1-r))
        G[e]=(int(m[2]),frozenset(px))
    return G
if __name__=='__main__':
  for fn in sys.argv[1:]:
    G=load(fn); H={e:G[e][1] for e in range(0xac00,0xd7a4)}
    allp=set().union(*H.values()); print(fn,'adv',collections.Counter(G[e][0] for e in H),'x',min(p[0] for p in allp),max(p[0] for p in allp),'y',min(p[1] for p in allp),max(p[1] for p in allp), 'ascii adv',collections.Counter(G[e][0] for e in range(33,127)))
    syl={(i//588,i//28%21,i%28):H[0xac00+i] for i in range(11172)}
    def AND(l): 
        l=list(l); r=set(l[0])
        for x in l[1:]: r&=x
        return frozenset(r)
    cho={(c,v,k):AND(syl[c,v,t] for t in (range(1,28) if k else [0])) if k else None for c in range(19) for v in range(21) for k in(0,1)}
    # jung without final: common over all initials; with final: common over initials and finals
    J0={v:AND(syl[c,v,0] for c in range(19)) for v in range(21)}
    J1={v:AND(syl[c,v,t] for c in range(19) for t in range(1,28)) for v in range(21)}
    JT={(v,t):AND(syl[c,v,t] for c in range(19)) for v in range(21) for t in range(1,28)}
    C0={(c,v):syl[c,v,0]-J0[v] for c in range(19) for v in range(21)}
    C1={(c,v):AND(syl[c,v,t] for t in range(1,28))-J1[v] for c in range(19) for v in range(21)}
    T_={(v,t):JT[v,t]-J1[v] for v,t in JT}
    ex=bad=0
    for (c,v,t),g in syl.items():
        r=J0[v]|C0[c,v] if t==0 else J1[v]|C1[c,v]|T_[v,t]
        ex+=r==g
    print(' exact',ex,'of 11172; distinct cho0',len(set(C0.values())),'cho1',len(set(C1.values())),'jong',len(set(T_.values())))
