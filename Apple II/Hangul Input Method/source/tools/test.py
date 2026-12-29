"""Automatic test: composes random syllables with both keyboards and checks every backspace.
usage: A2ROMS=<rom folder> python3 test.py 0|1 SEED LINES UNDO_RUNS      0 = //e, 1 = Enhanced //e; needs Pillow"""
import sys,random,os

from hangul_keys import *
from a2 import *
CHO='ㄱㅁㅂㅅㅌㅍㅎㅈㄴㄷㄹㅇㅊㅋㄲㅆㄸㅃㅉ';JUNG='ㅏㅐㅣㅓㅔㅑㅕㅒㅖㅗㅛㅜㅠㅡㅘㅙㅚㅟㅝㅞㅢ';JONG='ㄱㅁㅂㅅㅌㅍㅎㅈㄴㄷㄹㅇㅊㅋㄲㅆㄳㄵㄶㄺㄻㄼㄽㄾㄿㅀㅄ'
UC='ㄱㄲㄴㄷㄸㄹㅁㅂㅃㅅㅆㅇㅈㅉㅊㅋㅌㅍㅎ';UV='ㅏㅐㅑㅒㅓㅔㅕㅖㅗㅘㅙㅚㅛㅜㅝㅞㅟㅠㅡㅢㅣ';UT='ㄱㄲㄳㄴㄵㄶㄷㄹㄺㄻㄼㄽㄾㄿㅀㅁㅂㅄㅅㅆㅇㅈㅊㅋㅌㅍㅎ'
def syl(f,ch):
    i=ord(ch)-0xac00;c,v,t=i//588,i//28%21,i%28
    v=JUNG.index(UV[v]);c=CHO.index(UC[c]);t=JONG.index(UT[t-1]) if t else -1
    ty=0 if v<9 else 1 if v<14 else 2
    if t>=0:ty+=3
    ad=[0x4b4+ty*532+c*28,0x1c+(588 if t>=0 else 0)+v*28]+([0x112c+t*28] if t>=0 else [])
    r=[0]*14
    for a in ad:
        for y in range(14):r[y]|=(f[a+y*2]&127)|(f[a+y*2+1]&127)<<7
    return r            # bit0 = leftmost
enh,seed,NC,NU=map(int,sys.argv[1:5]);R=random.Random(seed)
S=os.path.join(HERE,'..','')
a=A2(S+'../releases/MR128_HANGUL_V1.10.dsk',enh);a.run(6e7)
from dos import files
F={0:files(open(S+'../releases/MR128_HANGUL_V1.10.dsk','rb').read())['HAN.FONT2'][1][4:],1:open(S+'GALMURI.FONT.bin','rb').read()}
KS=[ch for x in range(0xb0,0xc9) for y in range(0xa1,0xff) for ch in [bytes([x,y]).decode('euc-kr')]]
def hgr():return bytes(a.M[0x2000:0x4000])+bytes(a.X[0x2000:0x4000])
G=8000
def fresh(t):
    a.type('\x18',G);a.type('\x0c'+t,G);a.run(8e5)
def sync(): # cursor phase: compare with the cursor cell masked: wait until cursor off
    for i in range(60):
        if not a.X[CS]:return
        a.run(20000)
CS=[int(l[5:9],16) for l in open(S+'HANGUL.lst') if ' C_STAT HEX' in l][0]
STV=[int(l[5:9],16) for l in open(S+'HANGUL.lst') if ' STV = ' in l][0]
def screen():
    sync();return hgr()
bad=n=0
# 1. every KS syllable is composed and drawn right with both keyboards
for rep in range(NC):
    odd=R.randrange(2);s=[R.choice(KS) if rep%2 else chr(0xac00+R.randrange(11172)) for _ in range(43)]
    for code,f in(('\x0b',k390),('\x17',k2)):
        g=R.randrange(2);t=''.join(s);fresh('\x02'*g+'.'*odd+code+f(t)+' ')
        sync();n+=1;assert len(f(t))<238
        for i,ch in enumerate(s):
            p=i*2+odd;p+=(p>=79 and odd)
            c=a.cell(p//80,p%80,2);w=(0,)+tuple(syl(F[g],ch))+(0,)
            if c!=w:bad+=1;print('compose',repr(code),ch,i)
print('compose tests',n,'bad',bad)
# 2. any typing with backspaces / right arrows leaves the screen of the net text
al='rkskdlfgqwertyuiopQWERTOPasdfghjklzxcvbnm;/\'890126ABCDFGXVZS! .'
for rep in range(NU):
    ks='';buf=[];redo=[]
    L=R.choice([12,40,130,230]) if rep%3==0 else R.choice([8,20,60])
    while len(buf)<L:
        r=R.random()
        if r<.09 and buf:
            for _ in range(min(len(buf),R.choice([1,1,2,5,40]))):ks+=R.choice('\x08\x7f');redo.append(buf.pop())
        elif r<.18 and redo:ks+='\x15';buf.append(redo.pop())
        elif r<.26:c=R.choice('\x0b\x17\x01\x02\x09\x0f\x0e\x16\x0b\x17');ks+=c;buf.append(c);redo=[]
        else:c=R.choice(al);ks+=c;buf.append(c);redo=[]
    fresh(ks);s1=screen();b1=bytes(a.M[0x200:0x201+len(buf)]);x=a.X[LOGN] if 0 else 0
    fresh(''.join(buf));s2=screen();b2=bytes(a.M[0x200:0x201+len(buf)])
    if s1!=s2 or b1!=b2:bad+=1;dd=[(i%0x2000) for i in range(0x4000) if s1[i]!=s2[i]];print([(hex(i),s1[i],s2[i]) for i in range(0x4000) if s1[i]!=s2[i]][:20],[a.X[STV+k] for k in range(12)]);print('at',sorted({(((o>>7&7)|((o&127)//40)<<3)//2,((o&127)%40)*2) for o in dd}));print('undo differs',rep,len(buf),s1==s2,b1==b2,repr(ks[-60:]))
print('all',n+NU,'bad',bad)
