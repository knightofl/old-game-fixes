"""사운드 데이터 구조 해독. parse(m, cmdtab, base, chans, size) -> items {addr:(kind,...)}"""
RL={0:8,1:0xa,2:0x13,3:5,4:7,5:6,6:6,7:5}
REGOFS=[0x1f,0,0x23,0,0x27,0,0x2b,0,0x2f,0x33,0x37,0,0,0,0x3b,0x3f]
class S:
    def __init__(s,m,tab,dig=None): s.m=m; s.it={}; s.tab=tab; s.dig=dig; s.recs=[]; s.err=[]; s.refs={}
    def w(s,a): return s.m[a]|s.m[a+1]<<8
    def put(s,a,n,kind,**k):
        if a in s.it: 
            if s.it[a]['kind']!=kind or s.it[a]['n']!=n: s.err.append((hex(a),kind,n,s.it[a]['kind'],s.it[a]['n']))
            return False
        s.it[a]=dict(n=n,kind=kind,**k); return True
    def run(s,end=None):
        a=s.tab
        # 표 끝: 첫 포인터 표 앞까지
        i=0
        while s.m[a+6*i]!=0xff: 
            r=a+6*i; s.recs.append((s.m[r],s.m[r+1],s.w(r+2),s.w(r+4))); i+=1
        s.put(a+6*i,1,'cmdend')
        for k,(c0,last,pt,ch) in enumerate(s.recs):
            s.put(a+6*k,6,'cmdrec',c0=c0,last=last,pt=pt,ch=ch)
            if pt==0 or c0==0xff: continue
            nxt=s.recs[k+1][0] if k+1<len(s.recs) else 0x100
            for j in range(last+1):
                p=s.w(pt+2*j); s.put(pt+2*j,2,'cmdptr',cmd=c0+j,t=p); s.refs.setdefault(p,[]).append(c0+j)
                if ch<0x100:
                    n=s.m[p]&15; s.put(p,1+n,'seq',cmds=list(s.m[p+1:p+1+n]))
                elif s.dig and ch==s.dig: s.digi(p,c0+j)
                else: s.music(p,c0+j,ch)
        return s
    def digi(s,p,c):
        t=s.m[p]>>5; n=s.m[p+2]; q=s.w(p+3); s.put(p,6,'dighdr',type=t,cmd=c,seg=n)
        for i in range(n or 1): 
            a=q+i*RL[t]; s.put(a,RL[t],'digseg',type=t)
            if t in(0,1): # +10,+11 표본 포인터 → 0x400c 기준 오프셋 4,5
                s.put(s.w(a+4),s.m[a],'wave')
            if t==2:
                s.put(s.w(a+1),s.m[a],'wave')
            if t==7:
                s.put(s.w(a),(s.w(a+2)-s.w(a)),'delta')
    def music(s,p,c,ch):
        n=s.m[p+2]; s.put(p,3,'mushdr',cmd=c,prio=s.m[p]&31,rep=s.m[p+1],seg=n)
        for i in range(n or 1):
            a=p+3+5*i; d=s.w(a); fx=s.w(a+2); s.put(a,5,'musseg',d=d,fx=fx,rep=s.m[a+4])
            s.stream(d)
            if fx>=0x100:
                if fx+4>len(s.m): s.err.append(('fxptr',hex(a),hex(fx)))
                else: s.fx(fx)
    def stream(s,a):
        while True:
            if a>=len(s.m) : s.err.append(('run',hex(a))); return
            if s.m[a]==0x80: s.put(a,1,'mend'); return
            L=s.m[a]&127; b=a+1; ev=[]
            while not s.m[b]&0x80:
                r=s.m[b]&15; t=s.m[b]>>4; n=2
                have=REGOFS[r]!=0
                if t in(1,5,2,6): n=3 if have else 2
                elif t in(3,7): n=3
                elif t==4: n=5 if have else 2
                ev.append((t,r,list(s.m[b+1:b+n])))
                if t==4 and have: s.env(s.m[b+3]|s.m[b+4]<<8)
                b+=n
                if b>=len(s.m): s.err.append(('over',hex(a))); return
            if not s.put(a,b-a,'mrow',len=L,ev=ev): return
            a=b
    def env(s,p):
        # (de)=현재값, 0 끝  
        b=p
        while b<len(s.m) and s.m[b]!=0: b+=1
        s.put(p,b-p+1,'env')
    def fx(s,p):
        for i in range(8):
            a=p+4*i
            if a+4>len(s.m): s.err.append(('fxbad',hex(p))); return
            if s.m[a]&0x70==0: s.put(a,1,'fxend'); return
            t=(s.m[a]>>4)&7; s.put(a,4,'fx',type=t)
            if t==7:
                q=s.w(a+2); s.env(q)
def gaps(it,lo,hi):
    r=[];a=lo
    ov=[]
    for k in sorted(it):
        if k<lo or k>=hi: continue
        if k>a: r.append((a,k))
        if k<a: ov.append((hex(k),it[k]['kind'],hex(a)))
        a=max(a,k+it[k]['n'])
    if a<hi:r.append((a,hi))
    return r,ov
if __name__=='__main__':
  for f,t,d,lo,hi in (('snd.bin',0xcec,0x4000,0xcec,0x2000),('main.bin',0x6bdc,None,0x6bdc,0x70eb)):
    m=open(f,'rb').read()
    s=S(m,t,d).run(); 
    for r in s.recs: print('%02x last %d tab %04x ch %04x'%r)
    print('err',s.err[:20]); g,ov=gaps(s.it,lo,hi); print('gaps',[(hex(a),b-a,m[a:b][:12].hex()) for a,b in g]); print('ov',ov[:20])
