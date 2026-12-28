import subprocess
from g7 import S,KS,rows,G,bits
from gen import *
UC='ㄱㄲㄴㄷㄸㄹㅁㅂㅃㅅㅆㅇㅈㅉㅊㅋㅌㅍㅎ';UV='ㅏㅐㅑㅒㅓㅔㅕㅖㅗㅘㅙㅚㅛㅜㅝㅞㅟㅠㅡㅢㅣ';UT='ㄱㄲㄳㄴㄵㄶㄷㄹㄺㄻㄼㄽㄾㄿㅀㅁㅂㅄㅅㅆㅇㅈㅊㅋㅌㅍㅎ'
EXTRA=['뢔','쌰','쎼','쓔','쬬']      # only pass through while typing 뢨 썅 쏀 쓩 쭁
key=lambda ch:((ord(ch)-0xac00)//588,(ord(ch)-0xac00)//28%21,(ord(ch)-0xac00)%28)
order=sorted(KS)+[key(c) for c in EXTRA]; assert len(order)==2355
R=[[(S[k]>>8*i)&255 for i in range(1,8)] for k in order]     # row 7 of the cell stays empty like in the ROM font
TOP=sorted({tuple(r[:3]) for r in R});MID=sorted({r[3] for r in R});BOT=sorted({tuple(r[4:]) for r in R})
assert len(TOP)<=512 and len(MID)<=128 and len(BOT)<=256,(len(TOP),len(MID),len(BOT))
gly=bytearray()
for r in R:
    t=TOP.index(tuple(r[:3]));gly+=bytes([t&255,MID.index(r[3])<<1|t>>8,BOT.index(tuple(r[4:]))])
jam=b''.join(bytes((bits(G[0x3131+i][1])>>8*r)&255 for r in range(1,8)) for i in range(51))
inc=[]
def by(lab,b):
    inc.append(lab);b=list(b)
    for i in range(0,len(b),16):inc.append('        .byte '+','.join('$%02x'%x for x in b[i:i+16]))
def flush(fn):
    global inc; open(fn,'w').write('\n'.join(inc)+'\n');inc=[]
by('GLY',gly);by('JAMOG',jam)
for i in range(3):by('BOT%d'%i,[b[i] for b in BOT])
flush('font_a.inc')
by('TOP0',[t[0] for t in TOP]);by('TOP1',[t[1] for t in TOP]);flush('font_d4.inc')
by('TOP2',[t[2] for t in TOP]);by('MID',MID);flush('font_dc.inc')
# ---- tables below $a000
masks=[];midx=[]
for c in range(19):
    for v in range(21):
        m=sum(1<<t for t in range(28) if (c,v,t) in KS)
        if m not in masks:masks.append(m)
        midx.append(masks.index(m))
by('MIDX',midx)
for i in range(4):by('MSK%d'%i,[m>>8*i&255 for m in masks])
by('MCNT',[bin(m).count('1') for m in masks])
cum=[sum(k[0]<c for k in KS) for c in range(19)];by('CUML',[x&255 for x in cum]);by('CUMH',[x>>8 for x in cum])
by('XC',[key(c)[0] for c in EXTRA]);by('XV',[key(c)[1] for c in EXTRA])
Kx=['DEL RET CR F7 F1 F3 F5 CD','3 w a 4 z s e LS','5 r d 6 c f t x','7 y g 8 b h u v','9 i j 0 m k o n','+ p l - . : @ ,','£ * ; HM RS = ^ /','1 _ CT 2 SP CB q ST']
K=[x for r in Kx for x in r.split()]
SPEC={'DEL':(0x14,0x94),'RET':(13,0x8d),'CR':(0x1d,0x9d),'F7':(0x88,0x8c),'F1':(0x85,0x89),'F3':(0x86,0x8a),'F5':(0x87,0x8b),'CD':(0x11,0x91),'HM':(0x13,0x93),'SP':(32,0xa0),'ST':(3,0x83),'LS':(0,0),'RS':(0,0),'CT':(0,0),'CB':(0,0)}
US=dict(zip("`1234567890-=[]\\;',./","~!@#$%^&*()_+{}|:\"<>?"))
P2U={'+':'-','-':'=','@':'[','*':']',':':';',';':"'",'^':'\\','_':'`','£':'\\','=':'='}
A2P={'^':0x5e,'_':0x5f,'\\':0x5c,'`':0x5f,'|':0xff,'{':0,'}':0,'~':0}
def pet(ch): return ord(ch)-32 if ch.islower() else ord(ch)+128 if ch.isupper() else A2P.get(ch,ord(ch))
SH=dict(zip("1234567890+-.:@,£*;=^/_",[0x21,0x22,0x23,0x24,0x25,0x26,0x27,0x28,0x29,0x30,0xdb,0xdd,0x3e,0x5b,0xba,0x3c,0xa9,0xc0,0x5d,0x3d,0xff,0x3f,0x5f]))
UN={'£':0x5c,'^':0x5e,'_':0x5f}
CB=dict(zip('abcdefghijklmnopqrstuvwxyz',[0xb0,0xbf,0xbc,0xac,0xb1,0xbb,0xa5,0xb4,0xa2,0xb5,0xa1,0xb6,0xa7,0xaa,0xb9,0xaf,0xab,0xb2,0xae,0xa3,0xb8,0xbe,0xb3,0xbd,0xb7,0xad]))
CB.update({'+':0xa6,'-':0xdc,'@':0xa4,'£':0xa8,'*':0xdf,'^':0xde},**dict(zip('12345678',[0x81]+list(range(0x95,0x9c)))))
CT={c:i+1 for i,c in enumerate('abcdefghijklmnopqrstuvwxyz')};CT.update(dict(zip('1234567890',[0x90,5,0x1c,0x9f,0x9c,0x1e,0x1f,0x9e,0x12,0x92])),**{':':0x1b,';':0x1d,'£':0x1c,'=':0x1f,'^':0x1e})
al=lambda k:k.isalpha() and len(k)==1 and k!='£'
JC={c:i+2 for i,c in enumerate(UC)};JV={c:i for i,c in enumerate(UV)};JT={c:i+1 for i,c in enumerate(UT)}   # tags: 80+ci, a0+vi, c0+t
enc=lambda c,x:{1:0x80+UC.find(x),2:0xa0+UV.find(x),3:0xc1+UT.find(x)}[c]
pc,c6,hn=[[],[]],[[],[]],[[],[]]
D2=dict(zip('qwertyuiopasdfghjklzxcvbnm','ㅂㅈㄷㄱㅅㅛㅕㅑㅐㅔㅁㄴㅇㄹㅎㅗㅓㅏㅣㅋㅌㅊㅍㅠㅜㅡ'));D2S=dict(zip('qwertop','ㅃㅉㄸㄲㅆㅒㅖ'));b2=[[],[]]
for k in K:
    for s in(0,1):
        if k in SPEC: pc[s].append(SPEC[k][s]);c6[s].append(SPEC[k][s]);hn[s].append(0);b2[s].append(0);continue
        u=P2U.get(k,k);us=u if not s else u.upper() if u.isalpha() else US[u]
        pc[s].append(pet(us)); c6[s].append((pet(k.upper()) if s else pet(k)) if al(k) else SH[k] if s else UN.get(k,ord(k)))
        r=key390(us);hn[s].append(pet(r) if isinstance(r,str) else enc(*r))
        if al(k):x=D2S.get(k,D2[k]) if s else D2[k];b2[s].append(enc(1 if x in UC else 2,x))
        else:b2[s].append(0)
by('P_PC',pc[0]+pc[1]);by('P_C64',c6[0]+c6[1]);by('P_CBM',[CB.get(k,SPEC[k][1] if k in SPEC else SH.get(k,0)) for k in K]);by('P_CTRL',[CT.get(k,SPEC[k][0] if k in SPEC else 0) for k in K])
by('K_HAN',hn[0]+hn[1]);by('K_2B',b2[0]+b2[1])
flush('tab.inc')
# ---- small tables that live with the code
comb=[]
for c,l in((1,'ㄱㄱㄲ ㄷㄷㄸ ㅂㅂㅃ ㅅㅅㅆ ㅈㅈㅉ'),(2,'ㅗㅏㅘ ㅗㅐㅙ ㅗㅣㅚ ㅜㅓㅝ ㅜㅔㅞ ㅜㅣㅟ ㅡㅣㅢ'),(3,'ㄱㄱㄲ ㄱㅅㄳ ㄴㅈㄵ ㄴㅎㄶ ㄹㄱㄺ ㄹㅁㄻ ㄹㅂㄼ ㄹㅅㄽ ㄹㅌㄾ ㄹㅍㄿ ㄹㅎㅀ ㅂㅅㅄ ㅅㅅㅆ')):
    for t in l.split():comb+=[enc(c,x) for x in t]
by('T_COMB',comb+[0])
assert [ord(x)-0x3131 for x in UC]==[0,1,3,6,7,8,16,17,18,20,21,22,23,24,25,26,27,28,29]
by('T_TJ',[0]+[ord(x)-0x3131 for x in UT])      # stand-alone jamo
by('T_C2J',[UT.find(x)+1 for x in UC])                                                    # initial -> final or 0
HALF=dict(zip('ㄳㄵㄶㄺㄻㄼㄽㄾㄿㅀㅄ','ㄱㅅ ㄴㅈ ㄴㅎ ㄹㄱ ㄹㅁ ㄹㅂ ㄹㅅ ㄹㅌ ㄹㅍ ㄹㅎ ㅂㅅ'.split()))
by('T_REST',[0]+[UT.index(HALF[x][0])+1 if x in HALF else 0 for x in UT])
by('T_MOVE',[0]+[UC.index(HALF[x][1]) if x in HALF else UC.find(x)&255 for x in UT])
flush('small.inc')
by('BANNER',b'\x93\r    '+'한글 베이직 64  시험판 0.3'.encode('euc-kr')+b'\r\r '+'F7 두벌식/세벌식  SHIFT+SPACE 한글/영문'.encode('euc-kr')+b'\r\r'+b' 36863 BASIC BYTES FREE\r\0')
flush('banner.inc')
r=subprocess.run(['64tass','-C','-a','-B','-q','--cbm-prg','-Wall','-l','hanbas.lbl','-L','hanbas.lst','-o','hanbas.prg','hanbas.asm']);r.check_returncode()
print('prg',len(open('hanbas.prg','rb').read()))
