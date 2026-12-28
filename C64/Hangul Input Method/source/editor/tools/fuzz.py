import random,sys,unicodedata
from emu import *
from gen import *
import g9
from g9 import KS
CMB={}
for l in 'ㄱㄱㄲ ㄷㄷㄸ ㅂㅂㅃ ㅅㅅㅆ ㅈㅈㅉ'.split(): CMB[1,l[0],l[1]]=l[2]
for l in 'ㅗㅏㅘ ㅗㅐㅙ ㅗㅣㅚ ㅜㅓㅝ ㅜㅔㅞ ㅜㅣㅟ ㅡㅣㅢ'.split(): CMB[2,l[0],l[1]]=l[2]
for l in 'ㄱㄱㄲ ㄱㅅㄳ ㄴㅈㄵ ㄴㅎㄶ ㄹㄱㄺ ㄹㅁㄻ ㄹㅂㄼ ㄹㅅㄽ ㄹㅌㄾ ㄹㅍㄿ ㄹㅎㅀ ㅂㅅㅄ ㅅㅅㅆ'.split(): CMB[3,l[0],l[1]]=l[2]
C='ㄱㄲㄴㄷㄸㄹㅁㅂㅃㅅㅆㅇㅈㅉㅊㅋㅌㅍㅎ';V='ㅏㅐㅑㅒㅓㅔㅕㅖㅗㅘㅙㅚㅛㅜㅝㅞㅟㅠㅡㅢㅣ';T=' ㄱㄲㄳㄴㄵㄶㄷㄹㄺㄻㄼㄽㄾㄿㅀㅁㅂㅄㅅㅆㅇㅈㅊㅋㅌㅍㅎ'
def uni(c,v,t):
    if c and v: return chr(0xac00+(C.index(c)*21+V.index(v))*28+(T.index(t) if t else 0))
    return c or v or t
class Ref:
    def __init__(s): s.t=[];s.p=0;s.s=None;s.h=[];s.han=True;s.goal=0;s.font=0;s.sticky=False;s.two=False
    def put(s): s.t[s.p-1]=uni(*s.s)
    def new(s,x,op=True): s.t.insert(s.p,uni(*x));s.p+=1;s.s=x if op else None;s.h=[]
    def upd(s,x): s.h.append(s.s);s.s=x;s.put()
    def key(s,us):
        s.sticky=False
        if s.two and s.han and us.isalpha(): return s.key2(us)
        k=key390(us) if s.han and not s.two else us
        if isinstance(k,str): s.s=None;s.t.insert(s.p,k);s.p+=1;return
        n,j=k;c=v=t=None
        if s.s:c,v,t=s.s
        if n==1:
            if c and not v and (1,c,j) in CMB: s.upd((CMB[1,c,j],None,None))
            else: s.new((j,None,None))
        elif n==2:
            if c and not v: s.upd((c,j,None))
            elif v and not t and (2,v,j) in CMB: s.upd((c,CMB[2,v,j],None))
            else: s.new((None,j,None))
        else:
            if c and v and not t: s.upd((c,v,j))
            elif t and (3,t,j) in CMB: s.upd((c,v,CMB[3,t,j]))
            else: s.new((None,None,j),False)
    # dubeolsik reference: s.q is the list of jamo typed for the open syllable, always recomposed from scratch
    def key2(s,us):
        N=dict(zip('qwertyuiopasdfghjklzxcvbnm','ㅂㅈㄷㄱㅅㅛㅕㅑㅐㅔㅁㄴㅇㄹㅎㅗㅓㅏㅣㅋㅌㅊㅍㅠㅜㅡ'));X=dict(zip('QWERTOP','ㅃㅉㄸㄲㅆㅒㅖ'))
        j=X.get(us) or N[us.lower()]
        def comp(q):
            i=0;c=v=t=None
            if q and q[0] in C: c=q[0];i=1
            vs=[x for x in q[i:] if x in V]; ts=q[i+len(vs):]
            if any(x in V for x in ts) or (ts and not(c and vs)): return None
            if len(vs)==2:
                if (2,vs[0],vs[1]) not in CMB: return None
                v=CMB[2,vs[0],vs[1]]
            elif len(vs)==1: v=vs[0]
            elif vs: return None
            if len(ts)==2:
                if ts[0]==ts[1] or (3,ts[0],ts[1]) not in CMB: return None
                t=CMB[3,ts[0],ts[1]]
            elif len(ts)==1: t=ts[0]
            elif ts: return None
            if t and t not in T: return None
            return (c,v,t)
        if s.s is None: s.q=[]
        x=comp(s.q+[j]) if s.q else None
        if x: s.q.append(j);s.h.append(s.s);s.s=x;s.put();return
        if j in V and s.s and s.s[2]:
            m=s.q.pop(); s.s=comp(s.q); s.put(); s.new((m,None,None)); s.q=[m]; return s.key2(us)
        s.q=[j]; s.new(comp([j]))
    def lay(s):
        "rows of (index,col); cursor position"
        rows=[[]];col=0;cur=None
        for i,ch in enumerate(s.t):
            if ch=='\r':
                if i==s.p: cur=(len(rows)-1,col)
                rows[-1].append((i,col));rows.append([]);col=0;continue
            w=2 if ord(ch)>127 else 1
            if col+w>64: rows.append([]);col=0
            if i==s.p: cur=(len(rows)-1,col)
            rows[-1].append((i,col));col+=w
        if s.p==len(s.t): cur=(len(rows)-1,col)
        return rows,cur
    def ends(s,rows,r):
        row=rows[r]
        if r==len(rows)-1: return (row[-1][0]+1 if row else len(s.t)), True
        return row[-1][0], False     # CR, or last char of a wrapped row
    def rowmove(s,d):
        rows,(r,c)=s.lay()
        if not 0<=r+d<len(rows): return
        s.tocol(rows,r+d,s.goal)
    def tocol(s,rows,r,g):
        row=rows[r];p=None;end=0
        for i,c in row:
            if c<=g:p=i
        if r==len(rows)-1:
            if row:
                i,c=row[-1]; e=c+(2 if ord(s.t[i])>127 else 1)
                if s.t[i]!='\r' and e<=g:p=i+1
            else:p=len(s.t)
        s.p=p
    def cmd(s,x):
        if x!='BS': s.s=None
        s.sticky=False
        if x=='L': s.p=max(0,s.p-1)
        elif x=='R': s.p=min(len(s.t),s.p+1)
        elif x in'UD' : s.rowmove(1 if x=='D' else -1);s.sticky=True
        elif x in('PU','PD'):
            for _ in range(18): s.rowmove(1 if x=='PD' else -1)
            s.sticky=True
        elif x=='H': rows,(r,c)=s.lay(); s.p=rows[r][0][0] if rows[r] else s.p
        elif x=='E': rows,(r,c)=s.lay(); s.goal=64; s.tocol(rows,r,64);s.sticky=True
        elif x=='T': s.p=0
        elif x=='B': s.p=len(s.t)
        elif x=='BS':
            if s.s and s.h: s.s=s.h.pop();s.put();s.q=s.q[:-1] if s.two else None
            else:
                s.s=None
                if s.p: s.p-=1;del s.t[s.p]
        elif x=='DF':
            if s.p<len(s.t): del s.t[s.p]
        elif x=='CR': s.t.insert(s.p,'\r');s.p+=1
        elif x=='M': s.han=not s.han
        elif x=='F': s.two=not s.two;s.han=True
    def settle(s):
        s.rows,s.cur=s.lay()
        if not s.sticky: s.goal=s.cur[1]
import ana
B11=ana.load('Galmuri9'); BM=ana.load('GalmuriMono9'); import build as Bd
def glyph(ch,font):
    o=ord(ch)-0xac00
    if 0<=o<11172 and (o//588,o//28%21,o%28) not in KS:
        v=g9.render(Bd.sol,o//588,o//28%21,o%28); return [(x,r) for r in range(9) for x in range(9) if v>>(r*16+15-x)&1]
    return [(x,8-y) for x,y in (B11 if ord(ch)>127 else BM)[ord(ch)][1]]       # straight from the BDF
import functools; glyph=functools.lru_cache(None)(glyph)
CM={'L':('CR',(15,)),'R':('CR',()),'U':('CD',(15,)),'D':('CD',()),'PU':('CD',(15,61)),'PD':('CD',(61,)),'H':('HM',()),'E':('HM',(15,)),'T':('HM',(61,)),'B':('HM',(61,15)),'BS':('DEL',()),'DF':('DEL',(15,)),'CR':('RET',()),'M':('SP',(15,)),'F':('F7',())}
def check(s,r,tag):
    r.settle()
    a,b=s.text(); tx=''.join(r.t)
    en=lambda l:''.join(l).encode('johab')
    assert a==en(r.t[:r.p]) and b==en(r.t[r.p:]),(tag,a.decode('johab','replace')[-20:],''.join(r.t[:r.p])[-20:])
    # find top row
    m=s.m.r; cr=m[L['crow']]; top=r.cur[0]-cr; assert top>=0 and m[L['ccol']]==r.cur[1],(tag,'cursor',cr,m[L['ccol']],r.cur)
    bmp=bytearray(7680)
    for y in range(19):
        if top+y<len(r.rows):
            for i,c in r.rows[top+y]:
                if r.t[i]=='\r': continue
                for gx,gy in glyph(r.t[i],0):
                    X=c*5+gx;Y=y*10+gy; bmp[(Y>>3)*320+(X>>3)*8+(Y&7)]|=0x80>>(X&7)
    if bytes(m[0xe000:0xe000+7680])!=bytes(bmp):
        s.shot('bad.png'); raise AssertionError((tag,'bitmap',[i for i in range(7680) if m[0xe000+i]!=bmp[i]][:5]))
def run(seed,n):
    R=random.Random(seed); two=seed%2==1; s=C64(prg='hanedit2.prg' if two else 'hanedit.prg'); s.idle(); s.press('SP'); r=Ref(); r.two=two
    for step in range(n):
        z=R.random()
        if z<.72: k=R.choice('rkrkskfrqtdjhgkslmRTEQWOP') if r.two and R.random()<.7 else R.choice("abcdefghijklmnopqrstuvwxyz0123456789;'/ -=[]\\,.kfsjfsmfs" + 'QWERTASDFGZXCV!@#'); r.key(k); s.us(k)
        else:
            k=R.choice(['L','R','U','D','U','D','PU','PD','H','E','T','B','BS','BS','BS','DF','CR','CR','CR','M' if R.random()<.5 else 'L','F' if R.random()<.2 else 'R'])
            r.cmd(k); s.press(*CM[k])
        check(s,r,(seed,step,k))
    return len(r.t),len(r.rows)
if __name__=='__main__':
    for sd in range(int(sys.argv[1]),int(sys.argv[2])): print(sd,run(sd,int(sys.argv[3])),flush=True)
