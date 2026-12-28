import random
from emu import *
from build import S,KS,G,D2,D2S,UC,UV,UT,EXTRA,pet,key390
C,V,T=UC,UV,' '+UT
CMB={}
for n,l in((1,'ㄱㄱㄲ ㄷㄷㄸ ㅂㅂㅃ ㅅㅅㅆ ㅈㅈㅉ'),(2,'ㅗㅏㅘ ㅗㅐㅙ ㅗㅣㅚ ㅜㅓㅝ ㅜㅔㅞ ㅜㅣㅟ ㅡㅣㅢ'),(3,'ㄱㄱㄲ ㄱㅅㄳ ㄴㅈㄵ ㄴㅎㄶ ㄹㄱㄺ ㄹㅁㄻ ㄹㅂㄼ ㄹㅅㄽ ㄹㅌㄾ ㄹㅍㄿ ㄹㅎㅀ ㅂㅅㅄ ㅅㅅㅆ')):
    for t in l.split():CMB[n,t[0],t[1]]=t[2]
uni=lambda c,v,t:chr(0xac00+C.index(c)*588+V.index(v)*28+(T.index(t) if t else 0)) if c and v else c or v or t
ok=lambda x:len(x)==1 and (x in EXTRA or not 0xac00<=ord(x)<0xd7a4 or ((ord(x)-0xac00)//588,(ord(x)-0xac00)//28%21,(ord(x)-0xac00)%28) in KS)
B=(' ',0)
class Ref:
    "screen model: cell = (bytes,reversed)"
    def __init__(s,s0): 
        r=s0.m.r;s.sc=[[s.rd(r,y,x) for x in range(40)] for y in range(25)];s.x,s.y=r[0xd3],r[0xd6];s.link=[0]*25;s.q=0;s.ins=0;s.rvs=0;s.han=False;s.two=False;s.c=None;s.h=[];s.start=(s.y,0);s.sh=0;s.ed=True
    def rd(s,r,y,x):
        a,b=r[0x400+y*40+x],r[0xd800+y*40+x]
        return (bytes([a|128,b]).decode('euc-kr','replace'),0 if a&128 else 1) if b>=0xa1 else (a if a!=32 else ' ',b)
    def head(s,y):
        while s.link[y]:y-=1
        return y
    def last(s,y):
        while y<24 and s.link[y+1]:y+=1
        return y
    def scroll(s): s.sc=s.sc[1:]+[[B]*40];s.link=[0]+s.link[2:]+[0];s.start=(s.start[0]-1,s.start[1]);s.sh-=1
    def down(s):
        if s.y==24:s.scroll()
        else:s.y+=1
    def nl(s):
        s.x=0;s.q=s.ins=s.rvs=0;s.down()
        while s.link[s.y]:s.down()
    def open(s,y): s.sc=(s.sc[:y]+[[B]*40]+s.sc[y:])[:25];s.link=(s.link[:y]+[0]+s.link[y:])[:25]
    def blank(s,y): return all(c[0]==' ' for c in s.sc[y])
    def put(s,ch,rev=0):
        s.sc[s.y][s.x]=(ch,rev)
        if s.ins:
            s.ins-=1
            if s.ins:s.q=0
        s.x+=1
        if s.x==40:
            s.x=0;n=s.y-s.head(s.y)+1
            if s.y==24: s.scroll();s.link[24]=int(n<3);return
            s.y+=1
            if s.link[s.y] or n>=3:return
            if not s.ed:
                if n==2 and not s.blank(s.y):return
                s.link[s.y]=1
                if s.y<24:s.link[s.y+1]=0
                return
            s.open(s.y);s.link[s.y]=1
    def pet(s,b):
        if b in(13,141):return s.nl()
        if (b&127)<32:
            if s.ins and b!=0x94 or(s.q and b!=0x14): return s.put(b,1)
            if b==0x11:s.down()
            elif b==0x91:s.y=max(0,s.y-1)
            elif b==0x1d:
                s.x+=1
                if s.x==40:s.x=0;s.down()
            elif b==0x9d:
                if s.x:s.x-=1
                elif s.y:s.y-=1;s.x=39
            elif b==0x13:s.x=s.y=0
            elif b==0x93:s.sc=[[B]*40 for _ in range(25)];s.link=[0]*25;s.x=s.y=0
            elif b==0x12:s.rvs=1
            elif b==0x92:s.rvs=0
            elif b==0x14:
                if s.x or s.y:
                    if s.x:s.x-=1
                    else:s.y-=1;s.x=39
                    l=s.last(s.y);f=sum(s.sc[s.y:l+1],[]);del f[s.x];f.append(B)
                    for i in range(l-s.y+1):s.sc[s.y+i]=f[i*40:i*40+40]
            elif b==0x94:
                l=s.last(s.y)
                if s.sc[l][39][0]!=' ' or s.sc[l][39][1] or(s.x==39 and s.y==l):
                    if l-s.head(l)+1>=3:return
                    if l==24:s.scroll();s.y-=1;s.link[24]=1;l=24
                    else:
                        s.open(l+1)
                        l+=1;s.link[l]=1
                f=sum(s.sc[s.y:l+1],[]);f.insert(s.x,B)
                for i in range(l-s.y+1):s.sc[s.y+i]=f[i*40:i*40+40]
                s.ins+=1
            return
        if b==34:s.q^=1
        s.put(' ' if b==32 else b,s.rvs)
    # --- composition
    def commit(s):
        if s.c:
            ch=uni(*s.c)
            if ch in EXTRA: s.put(s.c[0],s.rvs);ch=s.c[1]
            s.c=None;s.put(ch,s.rvs)
    def new(s,x):s.commit();s.c=x;s.h=[]
    def upd(s,x):
        if not ok(uni(*x)):return False
        s.h.append(s.c);s.c=x;return True
    def jam(s,n,j):
        c,v,t=s.c or(None,)*3
        if n==2:
            if s.two and t:
                p=dict(zip('ㄳㄵㄶㄺㄻㄼㄽㄾㄿㅀㅄ','ㄱㅅ ㄴㅈ ㄴㅎ ㄹㄱ ㄹㅁ ㄹㅂ ㄹㅅ ㄹㅌ ㄹㅍ ㄹㅎ ㅂㅅ'.split())).get(t,' '+t)
                s.c=(c,v,p[0].strip() or None);s.commit();s.c=(p[1],None,None);s.h=[];c,v,t=s.c
            if c and not v and s.upd((c,j,None)):return
            if v and not t and (2,v,j) in CMB and s.upd((c,CMB[2,v,j],None)):return
            s.new((None,j,None));return
        if s.two:
            if c and v and not t and j in T and s.upd((c,v,j)):return
            if t and t!=j and (3,t,j) in CMB and s.upd((c,v,CMB[3,t,j])):return
            s.new((j,None,None));return
        if n==1:
            if c and not v and (1,c,j) in CMB and s.upd((CMB[1,c,j],None,None)):return
            s.new((j,None,None));return
        if c and v and not t and s.upd((c,v,j)):return
        if t and (3,t,j) in CMB and s.upd((c,v,CMB[3,t,j])):return
        s.commit();s.put(j,s.rvs)
    def us(s,ch):
        if s.han:
            if s.two and ch.isalpha():j=D2S.get(ch.lower(),D2[ch.lower()]) if ch.isupper() else D2[ch];return s.jam(1 if j in C else 2,j)
            if not s.two:
                r=key390(ch)
                if not isinstance(r,str):return s.jam(*r)
                ch=r
        s.commit();b=pet(ch)
        if s.q and 0xc1<=b<=0xda:b-=0x60
        s.pet(b)
def glyph(ch,rev):
    if isinstance(ch,int) or ch==' ':
        b=32 if ch==' ' else ch
        if b==255:o=0x5e
        elif 0x61<=b<=0x7a:o=0x100+b-0x60
        else:o=(b&31)+[0,32,0,64,64,96,64,96][b>>5]
        g=list(CG[o*8:o*8+8])
    else:
        g=[0]*8
        for x,y in G[ord(ch)][1]:g[6-y]|=0x80>>x
    return [x^255 for x in g] if rev else g
def check(s,r,tag):
    m=s.m.r;assert (m[0xd3],m[0xd6],m[0xd4],m[0xd8],m[0xc7])==(r.x,r.y,r.q,r.ins,r.rvs),(tag,(m[0xd3],m[0xd6],m[0xd4],m[0xd8],m[0xc7]),(r.x,r.y,r.q,r.ins,r.rvs))
    assert list(m[L['link']:L['link']+25])==r.link,(tag,'link',list(m[L['link']:L['link']+25]),r.link)
    if not any(m[L['cphase']:L['cphase']+1]): pass
    for y in range(25):
        for x in range(40):
            a=r.rd(m,y,x);assert a==r.sc[y][x],(tag,'cell',y,x,a,r.sc[y][x])
            e=glyph(*r.sc[y][x])
            if (y,x)==(r.y,r.x):
                if r.c:e=glyph(uni(*r.c),0)
                if m[L['cphase']]&16:
                    p=0xff if not r.han else 0xe7 if r.two else 0xdb
                    e=[v^p if (not r.han or i>5) else v for i,v in enumerate(e)]
            g=list(m[0xe000+y*320+x*8:0xe000+y*320+x*8+8])
            if g!=e:s.shot('bad.png');raise AssertionError((tag,'glyph',y,x,r.sc[y][x],g,e))
MOVE={0x11:('CD',()),0x91:('CD',(15,)),0x1d:('CR',()),0x9d:('CR',(15,)),0x13:('HM',()),0x93:('HM',(15,)),0x14:('DEL',()),0x94:('DEL',(15,)),0x12:(K.index('9'),(58,)),0x92:(K.index('0'),(58,))}
def expect(r):
    h,l=r.head(r.y),r.last(r.y);y,x=r.start if r.sh==h else (h,0)
    o=b'';keep=0;q=0
    for yy in range(y,l+1):
        for xx in range(x if yy==y else 0,40):
            c=r.sc[yy][xx][0]
            if c==34:q^=1
            if isinstance(c,int) and c&0x60==0 and not q:c|=0x40
            o+=(b' ' if c==' ' else bytes([c]) if isinstance(c,int) else c.encode('euc-kr'))
            if c!=' ':keep=len(o)
    return (o[:keep][:89]+b'\r'),l
def run(seed,n):
    R=random.Random(seed);s=C64();r=Ref(s);r.y=s.m.r[0xd6];r.x=s.m.r[0xd3];s.begin();r.start=(r.y,r.x);r.sh=r.head(r.y);check(s,r,'init')
    k=None
    for st in range(n):
        z=R.random();heavy=seed%3
        if z<.68:
            k=R.choice('rkrkskfrqtdjhgkslmRTEQWOP' if r.two and R.random()<.6 else "abcdefghijklmnopqrstuvwxyz0123456789;'/ -=[],.\"kfsjfsmfsQWERTASDFGZXCV!@#\"\"");s.ty(k);r.us(k) if k!=' ' else (r.commit(),r.pet(32))
        elif z<.90:
            k=R.choice([0x14,0x14,0x14,0x94,0x94,0x11,0x91,0x91,0x1d,0x9d,0x9d,0x9d,0x13,0x12,0x92]+([0x93] if R.random()<.05 else []));s.press(*MOVE[k])
            if k==0x14 and r.c:
                if r.h:r.c=r.h.pop()
                else:r.c=None
            else:r.commit();r.pet(k)
        elif z<.93:
            s.press('SP',(15,));r.commit();r.han=not r.han
        elif z<.95: s.press('F7');r.two=not r.two;r.commit();r.han=True
        elif z<.965:
            k=['x'*1]; 
            for _ in range(R.randrange(20,60)):
                c=R.choice('abckm');s.ty(c);r.us(c)
        else:
            r.commit();e,l=expect(r);s.press('RET');g=s.line();assert g==e,((seed,st),'line',g,e)
            r.ed=False;r.y=l;r.x=39;r.q=r.ins=r.rvs=0
            k=0
            if R.random()<.6:                      # program output with syllables
                t=R.choice(['\r','\r안녕하세요 C64\r','한글이 길게 이어지는 출력입니다. '*3+'\r','\r"값" 닭 A\r'])
                s.pr(t);
                for ch in t:
                    if ord(ch)<128:r.pet(ord(ch))
                    else:r.put(ch,r.rvs)
            r.ed=True;s.begin();r.start=(r.y,r.x);r.sh=r.head(r.y)
        check(s,r,(seed,st,k))
if __name__=='__main__':
    for i in range(int(sys.argv[1]),int(sys.argv[2])):run(i,int(sys.argv[3]));print(i,'ok',flush=True)
