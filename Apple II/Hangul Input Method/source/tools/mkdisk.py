#!/usr/bin/env python3
"""Put the assembled program, font, source and BASIC files on a DOS 3.3 disk image.
usage: mkdisk.py BASE.dsk OUT.dsk      BASE = the released disk (or V1.7); run after masm.py"""
import sys,re,os
S=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','')
from hangul_keys import k390,k2
from dos import files,TK
src=open(sys.argv[1],'rb').read();d=bytearray(src)
off=lambda t,s:(t*16+s)*256
def free(t,s,v):
    o=off(17,0)+0x38+t*4+(0 if s>7 else 1);b=1<<(s&7);d[o]=d[o]|b if v else d[o]&~b
def isfree(t,s):return d[off(17,0)+0x38+t*4+(0 if s>7 else 1)]>>(s&7)&1
def delete(n):
    f=files(bytes(d))[n]
    for x in f[2]:free(x[0],x[1],1)
    c=(17,15)
    while c[0]:
        o=off(*c)
        for i in range(o+11,o+256,35):
            if d[i] not in(0,255) and bytes(b&127 for b in d[i+3:i+33]).decode().rstrip()==n:
                d[i+32]=d[i];d[i]=255;return
        c=(d[o+1],d[o+2])
def alloc():
    for t in list(range(18,35))+list(range(16,2,-1)):
        for s in range(15,-1,-1):
            if isfree(t,s):free(t,s,0);return t,s
    raise Exception('disk full')
def save(n,ty,data):
    if n in files(bytes(d)):delete(n)
    secs=[data[i:i+256].ljust(256,b'\0') for i in range(0,len(data),256)]
    ls=[secs[i:i+122] for i in range(0,len(secs),122)];tl=[alloc() for _ in ls]
    for k,g in enumerate(ls):
        o=off(*tl[k]);b=bytearray(256)
        if k+1<len(ls):b[1],b[2]=tl[k+1]
        b[5:7]=(k*122).to_bytes(2,'little')
        for j,x in enumerate(g):
            q=alloc();d[off(*q):off(*q)+256]=x;b[12+j*2],b[13+j*2]=q
        d[o:o+256]=b
    c=(17,15)
    while c[0]:
        o=off(*c)
        for i in range(o+11,o+256-34,35):
            if d[i] in(0,255):
                d[i],d[i+1]=tl[0];d[i+2]=ty;d[i+3:i+33]=bytes(ord(x)|128 for x in n.ljust(30));d[i+33:i+35]=(len(secs)+len(ls)).to_bytes(2,'little');return
        c=(d[o+1],d[o+2])
    raise Exception('catalog full')
def bsave(n,a,b):save(n,4,a.to_bytes(2,'little')+len(b).to_bytes(2,'little')+b)
KW=sorted(range(len(TK)),key=lambda i:-len(TK[i]))
def basic(txt,base=0x801):
    out=b'';a=base
    for l in txt.strip('\n').split('\n'):
        n,b=re.match(r'(\d+) ?(.*)$',l,re.S).groups();o=b'';i=0
        while i<len(b):
            if b[i]=='"':
                j=b.find('"',i+1);j=len(b) if j<0 else j+1;o+=b[i:j].encode('latin1');i=j;continue
            if b[i]==' ':i+=1;continue
            if b[i]=='?':o+=bytes([128+TK.index('PRINT')]);i+=1;continue
            for k in range(len(TK)):
                if b.startswith(TK[k],i):
                    o+=bytes([128+k]);i+=len(TK[k])
                    if TK[k]=='REM':o+=b[i:].encode('latin1');i=len(b)
                    break
            else:o+=b[i].encode();i+=1
        assert len(o)<250;a+=len(o)+5;out+=a.to_bytes(2,'little')+int(n).to_bytes(2,'little')+o+b'\0'
    return out+b'\0\0'
def bas(n,txt):
    x=basic(txt);save(n,2,len(x).to_bytes(2,'little')+x)
A,B,I,K,WW,O,N,V,T='\x01','\x02','\x09','\x0b','\x17','\x0f','\x0e','\x16','\x14'
h=lambda s:K+k390(s)+A
h2=lambda s:WW+k2(s)+A
key=lambda c:O+c+N+' : '
bas('HELLO','''5 IF PEEK(104)<>8 THEN POKE 2048,0:POKE 103,1:POKE 104,8:PRINT CHR$(4)"RUN HELLO"
10 PRINT CHR$(4)"BLOAD GALMURI.FONT,A$6000"
20 PRINT CHR$(4)"BLOAD ENG.FONT.SMALL,A$7800"
25 PRINT CHR$(4)"BLOAD HAN.FONT2,A$8000"
30 PRINT CHR$(4)"BLOAD HANGUL,A$4000"
34 REM 0:CTRL-K=390 128:CTRL-K=2SET
35 POKE 16393,0
38 CALL 16384
40 PRINT CHR$(4)"RUN MANUAL"''')
rows=[(3,'CTRL + K',h('세벌식 390 한글'),'CTRL + W',h2('두벌식 한글')),
(4,'CTRL + A',h('영문'),'CTRL + L',h('화면 지움')),
(5,'CTRL + B',B+h('갈무리 고딕체'),'CTRL + I',I+h('명조체')),
(6,'CTRL + O',O+h('반전')+N,'CTRL + N',h('보통')),
(7,'CTRL + V',V+h('밑줄')+V,'CTRL + T',h('그래픽 문자')),
(8,'<- / DEL',h('낱자 하나 지우기'),'->      ',h('지운 글쇠 되살리기')),
(9,'CTRL + G',h('소리'),'CTRL + J',h('줄 바꿈')),
(10,'CTRL + X',h('입력 취소'),'CTRL + C',h('멈춤'))]
m='5 PRINT CHR$(12);\n10 VTAB 2:POKE 36,22:PRINT "%s  MR - 128  %s  V1.10  %s"\n'%(O,h('한글 사용법'),N)
for r,a,b,c,e in rows:
    m+='%d VTAB %d:PRINT "%s";:POKE 36,40:PRINT "%s"\n'%(r*10,r,key(a)+b,key(c)+e+I)
m+='105 VTAB 11:POKE 36,5:'+'PRINT "\x0fQ\x0e=\x14Q\x14 ,\x0fW\x0e=\x14W\x14 ,\x0fE\x0e=\x14E \x14,\x0fA\x0e=\x14A\x14 ,\x0fS\x0e=\x14S\x14 ,\x0fD\x0e=\x14D\x14 ,\x0fZ\x0e=\x14Z\x14 ,\x0fX\x0e=\x14X\x14 ,\x0f\x0fC\x0e=\x14C\x14 ,\x0fB\x0e=\x14B\x14 ,\x0fR\x0e=\x12\x14R\x14 ,\x0fF\x0e=\x14F\x14 ,\x0f\x0fT\x0e=\x14T\x14 ,\x0f\x0fV\x0e=\x14V\x14 ,\x0fG\x0e=\x14G\x14"'+'\n'
m+='110 NEW'
bas('MANUAL',m)
bas('TEST','10 PRINT CHR$(12);\n20 PRINT "'+K+'mfskgw '+A+'][ e V 1.10"\n30 PRINT :PRINT "MR-128   '+K+'idyrk4jex'+A+'"\n40 NEW')
bsave('HANGUL',0x4000,open(S+'HANGUL.bin','rb').read())
bsave('GALMURI.FONT',0x6000,open(S+'GALMURI.FONT.bin','rb').read())
s=open(S+'HANGUL4.S').read().rstrip('\n').replace('\n','\r')+'\r'
bsave('HANGUL4.S',0x901,bytes(ord(c)|128 for c in s))
lic=open(S+'Galmuri_LICENSE.txt',encoding='utf-8').read().replace('–','-').replace('\n','\r')
lic='GALMURI.FONT is made from Galmuri11.\r'+lic
save('GALMURI.OFL',0,bytes(ord(c)|128 for c in lic))
open(sys.argv[2],'wb').write(d)
v=d[off(17,0):off(18,0)];print('free sectors',sum(bin(b).count('1') for b in v[0x38:0x38+140]))
for n,(t,x,q) in files(bytes(d)).items():print(n,hex(t),len(q))
