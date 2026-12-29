#!/usr/bin/env python3
"""Galmuri11 -> 14x14 johab font in the HAN.FONT layout (184 glyphs of 28 bytes).
usage: mkfont.py Galmuri11.bdf OUT.bin      needs numpy; Galmuri11.bdf is in the npm package "galmuri" (made with 2.40.3)"""
import sys,numpy as np
import re
def load(path):
    t=open(path).read();G={}
    for m in re.finditer(r'ENCODING (\d+)\n.*?DWIDTH (\d+).*?BBX (-?\d+) (-?\d+) (-?\d+) (-?\d+)\nBITMAP\n(.*?)ENDCHAR',t,re.S):
        e=int(m[1])
        if not(32<=e<127 or 0xac00<=e<0xd7a4 or 0x3131<=e<=0x3163):continue
        w,h,x,y=map(int,m.group(3,4,5,6));px=set()
        for r,l in enumerate(m[7].split()):
            v=int(l,16);n=len(l)*4
            for i in range(w):
                if v>>(n-1-i)&1:px.add((x+i,y+h-1-r))
        G[e]=(int(m[2]),frozenset(px))
    return G

UC='ㄱㄲㄴㄷㄸㄹㅁㅂㅃㅅㅆㅇㅈㅉㅊㅋㅌㅍㅎ';UV='ㅏㅐㅑㅒㅓㅔㅕㅖㅗㅘㅙㅚㅛㅜㅝㅞㅟㅠㅡㅢㅣ'
G=load(sys.argv[1])
idx=np.arange(11172);V=idx//28%21;T=idx%28
Y=np.zeros((11172,121),bool)
for i in idx:
    for x,y in G[0xac00+i][1]: Y[i,(10-y)*11+x]=1
YB=Y.reshape(-1,11,11)
def jung(v,t): return YB[(V==v)&(T==t)].all(0)
def cho(c,v,t):
    s=YB[c*588+v*28+t]; j=jung(v,t)
    if t: j=j|YB[(V==v)&(T==t)].all(0)
    return s&~j
CHO='ㄱㅁㅂㅅㅌㅍㅎㅈㄴㄷㄹㅇㅊㅋㄲㅆㄸㅃㅉ';JUNG='ㅏㅐㅣㅓㅔㅑㅕㅒㅖㅗㅛㅜㅠㅡㅘㅙㅚㅟㅝㅞㅢ';JONG='ㄱㅁㅂㅅㅌㅍㅎㅈㄴㄷㄹㅇㅊㅋㄲㅆㄳㄵㄶㄺㄻㄼㄽㄾㄿㅀㅄ'
UT='ㄱㄲㄳㄴㄵㄶㄷㄹㄺㄻㄼㄽㄾㄿㅀㅁㅂㅄㅅㅆㅇㅈㅊㅋㅌㅍㅎ'
Z=lambda:np.zeros((14,14),bool)
def rowsof(a,xmax):
    a=a.copy();a[:,xmax+1:]=0
    r=[tuple(x) for x in a[:,:11]]
    while r and not any(r[-1]):r.pop()
    return r
def fith(r,H,top=0):
    """stretch by repeating rows that only carry vertical strokes, most central first"""
    r=list(r)
    while len(r)<H:
        n=len(r);best=None
        for i in range(n):
            s=sum(r[i]);run=max((len(k) for k in ''.join('#' if q else '.' for q in r[i]).split('.')),default=0)
            if run>2:continue
            # repeating must keep the strokes joined; prefer rows equal to a neighbour, then the middle
            eq=(i and r[i-1]==r[i]) or (i<n-1 and r[i+1]==r[i])
            reps=sum(r[j]==r[i] for j in range(n))
            sc=(0 if eq else 3)+reps*.5+abs(i-(n-1)/2)*.1
            if best is None or sc<best[0]:best=(sc,i)
        if best is None:break
        r.insert(best[1],r[best[1]])
    return r
def place(r,y0,dx=1):
    g=Z()
    for y,row in enumerate(r):
        for x,b in enumerate(row):
            if b:g[y+y0,x+dx]=1
    return g
def art(s):
    return [tuple(c=='#' for c in l.ljust(11,'.')) for l in s.split()]
OVR={}   # (type,jamo) -> art
_n=lambda w,h:'#.......... '*(h-1)+'#'*w
OVR[0,'ㄴ']=_n(7,11)
OVR[0,'ㄷ']='####### '+_n(7,10)
OVR[0,'ㄸ']='####### '+'#..#... '*9+'#######'
OVR[3,'ㄴ']=_n(7,6)
OVR[3,'ㄷ']='####### '+_n(7,5)
OVR[3,'ㄸ']='####### '+'#..#... '*4+'#######'
OVR[2,'ㄴ']=_n(7,6)
def chog(ty,ch):
    y0=1 if ty==0 else 0
    if (ty,ch) in OVR:return place(art(OVR[ty,ch]),y0)
    c=UC.index(ch);v,t,xm,H={0:('ㅓ',0,6,11),1:('ㅡ',0,9,7),2:('ㅢ',0,6,6),3:('ㅓ',4,6,6),4:('ㅡ',4,9,5),5:('ㅢ',4,6,5)}[ty]
    a=cho(c,UV.index(v),t)
    if ty in(1,2,4,5):                      # cut at the bar of the medial
        s=YB[c*588+UV.index(v)*28+t]
        lim=10 if ty in(1,4) else 7
        bar=[y for y in range(11) if s[y,:lim+1].all() ]
        if not bar: bar=[y for y in range(2,11) if s[y,0:7].all()]
        a=a.copy();a[bar[-1] if bar else 10:]=0
    if ty==3:a=a.copy();a[6:]=0
    return place(fith(rowsof(a,xm),H),y0)
def jungg(n,ch):
    g=Z()
    def V(x,y0,y1):g[y0:y1+1,x+1]=1
    def Hh(y,x0,x1):g[y,x0+1:x1+2]=1
    e=6 if n else 12            # last row of the long stem
    m=3 if n else 6             # branch row
    if ch in 'ㅏㅑㅓㅕㅣ':V(9,0,e)
    if ch in 'ㅐㅒㅔㅖ':V(8,0,e);V(10,0,e)
    B=[m-1,m+1] if n else [4,8]
    if ch=='ㅏ':Hh(m,9,10)
    if ch=='ㅑ':[Hh(y,9,10) for y in B]
    if ch=='ㅓ':Hh(m,7,9)
    if ch=='ㅕ':[Hh(y,7,9) for y in B]
    if ch=='ㅐ':Hh(m,8,10)
    if ch=='ㅒ':[Hh(y,8,10) for y in B]
    if ch=='ㅔ':Hh(m,7,8)
    if ch=='ㅖ':[Hh(y,7,8) for y in B]
    if n:
        if ch in 'ㅗㅛㅜㅠㅡ':Hh(6,0,10)
        for x in {'ㅗ':[5],'ㅛ':[3,7]}.get(ch,[]):V(x,5,6)
        for x in {'ㅜ':[5],'ㅠ':[3,7]}.get(ch,[]):V(x,6,7)
    else:
        if ch in 'ㅗㅛ':Hh(11,0,10);[V(x,8,11) for x in ([5] if ch=='ㅗ' else [3,7])]
        if ch in 'ㅜㅠ':Hh(8,0,10);[V(x,8,12) for x in ([5] if ch=='ㅜ' else [3,7])]
        if ch=='ㅡ':Hh(10,0,10)
    if ch in 'ㅘㅙㅚㅝㅞㅟㅢ':
        two=ch in 'ㅙㅞ'
        for x in ([8,10] if two else [9]):V(x,0,(7 if n and ch in 'ㅝㅞ' else e))
        up=ch in 'ㅘㅙㅚ';r=6 if n else (10 if up or ch=='ㅢ' else 7)
        Hh(r,0,6 if two or (ch in 'ㅚㅘ') else 7)
        if up:V(3,5 if n else 7,r)
        elif ch!='ㅢ':V(3,r,7 if n else 12)
        if ch=='ㅘ':Hh(m if n else 5,9,10)
        if ch=='ㅙ':Hh(m if n else 5,8,10)
        if ch=='ㅝ':Hh(7 if n else 9,6,9)
        if ch=='ㅞ':Hh(7 if n else 9,6,8)
    return g
def jongg(ch):
    if ('t',ch) in OVR:
        r=art(OVR['t',ch]);return place(r,13-len(r))
    t=UT.index(ch)+1;a=YB[UV.index('ㅡ')*28+t].copy();a[:6]=0
    r=rowsof(a,10)[6:]
    while not any(r[0]):r.pop(0)
    return place(r,13-len(r))
def build():
    gs=[Z()]+[jungg(n,j) for n in(0,1) for j in JUNG]+[chog(t,c) for t in range(6) for c in CHO]+[jongg(j) for j in JONG]
    assert len(gs)==184
    b=bytearray()
    for g in gs:
        for y in range(14):
            v=sum(1<<x for x in range(14) if g[y,x]);b+=bytes([v&127,v>>7])
    return bytes(b)
open(sys.argv[2],'wb').write(build())
