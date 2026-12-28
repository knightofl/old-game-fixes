import re,subprocess,sys
from gen import *
import g9,ana,collections
KN=3; sol=g9.solve(KN); med,SHP,SLOT,KOF=sol; galm=g9
inc=[]
def bytes_(lab,b):
    inc.append(lab)
    b=list(b)
    for i in range(0,len(b),16): inc.append('        .byte '+','.join('$%02x'%x for x in b[i:i+16]))
inv=lambda m: [ {v:k for k,v in m.items()}.get(n) for n in range(32)]
UC='ㄱㄲㄴㄷㄸㄹㅁㅂㅃㅅㅆㅇㅈㅉㅊㅋㅌㅍㅎ';UV='ㅏㅐㅑㅒㅓㅔㅕㅖㅗㅘㅙㅚㅛㅜㅝㅞㅟㅠㅡㅢㅣ';UT='ㄱㄲㄳㄴㄵㄶㄷㄹㄺㄻㄼㄽㄾㄿㅀㅁㅂㅄㅅㅆㅇㅈㅊㅋㅌㅍㅎ'
bytes_('T_CI',[UC.index(x) if x else 255 for x in inv(JC)])
bytes_('T_VI',[UV.index(x) if x else 255 for x in inv(JV)])
bytes_('T_TI',[UT.index(x)+1 if x else 0 for x in inv(JT)])
bytes_('T_CJ',[ord(x)-0x3131 if x else 255 for x in inv(JC)])      # stand-alone jamo glyph
bytes_('T_TJ',[ord(x)-0x3131 if x else 51 for x in inv(JT)])
bytes_('T_CHOOF',[JC.get(x,0) if x else 0 for x in inv(JT)])   # lone final -> same consonant as initial
# --- Galmuri9 layers.  A shape is: first row<<4 | rows, then one row-dictionary index per row.
#     Shapes with a row outside the dictionary: $f0 | rows, first row, then left,right bytes.
F9=ana.load('Galmuri9'); box=sum((0xff80 if r in(0,8) else 0x8080)<<16*r for r in range(9))
jam=[g9.bits(F9[0x3131+i][1]) for i in range(51)]+[box]
exc=[k for k in sorted(g9.S,key=lambda k:(k[1],k)) if k in g9.KS and g9.render(sol,*k)!=g9.S[k]]
base=collections.Counter(r for v in list(SHP)+list(med.values()) for r in g9.rows(v)[1]); assert len(base)<256
more=collections.Counter(r for v in jam+[g9.S[k] for k in exc] for r in g9.rows(v)[1] if r not in base)
DICT=[r for r,_ in base.most_common()]; DICT+=[r for r,_ in more.most_common(256-len(DICT))]
def rec(v):
    f,r=g9.rows(v)
    if all(x in DICT for x in r): return bytes([f<<4|len(r)]+[DICT.index(x) for x in r])
    return bytes([0xf0|len(r),f])+b''.join(x.to_bytes(2,'big') for x in r)
font=bytearray(); seen={}
def addrec(v):
    if v not in seen: seen[v]=len(font); font.extend(rec(v))
    return seen[v]
shp=[addrec(v) for v in SHP]
def words(lab,l): inc.append(lab); [inc.append('        .word '+','.join('HFONT+%d'%x for x in l[i:i+8])) for i in range(0,len(l),8)]
KR=KN+1
words('CHOPTR',[shp[SLOT['c',c,v,k]] for v in range(21) for k in range(KR) for c in range(19)])
words('JONGPTR',[shp[SLOT['t',t,v,0]] for v in range(21) for t in range(1,28)])
words('MEDPTR',[addrec(med[v,k]) for v in range(21) for k in range(KR)])
words('JAMOPTR',[addrec(x) for x in jam])
bytes_('T_CLASS',[v*KR+KOF[v,t] for v in range(21) for t in range(28)])
bytes_('T_ROWL',[x>>8 for x in DICT]);bytes_('T_ROWR',[x&255 for x in DICT])
code=lambda k: 0x8000|JC[UC[k[0]]]<<10|JV[UV[k[1]]]<<5|(JT[UT[k[2]-1]] if k[2] else 1)
bytes_('X_LEAD',[code(k)>>8 for k in exc]);bytes_('X_TRAIL',[code(k)&255 for k in exc])
xp=[addrec(g9.S[k]) for k in exc]
for l,o in(('X_LO','<'),('X_HI','>')): inc.append(l); [inc.append('        .byte %s(HFONT+%d)'%(o,p)) for p in xp]
assert len(exc)<=128
bytes_('X_FIRST',[sum(k[1]<v for k in exc) for v in range(22)])     # exceptions are grouped by medial
open('hfont.bin','wb').write(font); print('font',len(font),'dict',len(DICT),'exceptions',len(exc))
# --- half-width characters: GalmuriMono9, exactly half of a 10 px cell
M9=ana.load('GalmuriMono9'); asc=bytearray()
for c in range(32,127):
    r=[0]*10
    for x,y in M9[c][1]: r[8-y]|=0x80>>x
    asc+=bytes(r)
open('ascii.bin','wb').write(asc)
# dubeolsik: initial -> same final; final typed before a vowel -> what stays / what moves
bytes_('T_C2J',[JT.get(x,0) if x else 0 for x in inv(JC)])
HALF=dict(zip('ㄳㄵㄶㄺㄻㄼㄽㄾㄿㅀㅄ','ㄱㅅ ㄴㅈ ㄴㅎ ㄹㄱ ㄹㅁ ㄹㅂ ㄹㅅ ㄹㅌ ㄹㅍ ㄹㅎ ㅂㅅ'.split()))
bytes_('T_REST',[JT[HALF[x][0]] if x in HALF else 1 for x in inv(JT)])
bytes_('T_MOVE',[JC[HALF[x][1]] if x in HALF else JC.get(x,0) for x in inv(JT)])
comb=[]
enc=lambda c,x:{1:0x80,2:0xa0,3:0xc0}[c]|{1:JC,2:JV,3:JT}[c][x]
for c,l in((1,'ㄱㄱㄲ ㄷㄷㄸ ㅂㅂㅃ ㅅㅅㅆ ㅈㅈㅉ'),(2,'ㅗㅏㅘ ㅗㅐㅙ ㅗㅣㅚ ㅜㅓㅝ ㅜㅔㅞ ㅜㅣㅟ ㅡㅣㅢ'),(3,'ㄱㄱㄲ ㄱㅅㄳ ㄴㅈㄵ ㄴㅎㄶ ㄹㄱㄺ ㄹㅁㄻ ㄹㅂㄼ ㄹㅅㄽ ㄹㅌㄾ ㄹㅍㄿ ㄹㅎㅀ ㅂㅅㅄ ㅅㅅㅆ')):
    for t in l.split(): comb+=[enc(c,x) for x in t]
# cross-check against V10 COMB
cm=tab('COMB'); m={(cm[i],cm[i+1],cm[i+2]):cm[i+3] for i in range(0,len(cm)-1,4)}
assert len(m)==len(comb)//3, (len(m),len(comb)//3)
bytes_('T_COMB',comb+[0])
# matrix
K=['DEL RET CR F7 F1 F3 F5 CD','3 w a 4 z s e LS','5 r d 6 c f t x','7 y g 8 b h u v','9 i j 0 m k o n','+ p l - . : @ ,','£ * ; HM RS = ^ /','1 _ CT 2 SP CB q ST']
K=[x for r in K for x in r.split()]; assert len(K)==64
SPEC={'DEL':(8,9),'RET':(13,13),'CR':(1,2),'F7':(17,18),'F1':(14,20),'F3':(15,25),'F5':(16,23),'CD':(3,4),'HM':(5,6),'SP':(32,19),'LS':(0,0),'RS':(0,0),'CT':(0,0),'CB':(0,0),'ST':(0,0)}
US=dict(zip("`1234567890-=[]\\;',./","~!@#$%^&*()_+{}|:\"<>?"))
P2U={'+':'-','-':'=','@':'[','*':']',':':';',';':"'",'^':'\\','_':'`','£':'\\','=':'='}
C64S=dict(zip("1234567890+-@*:;^_£=,./","!\"#$%&'()0+|{}[]~_|=<>?"))
C64U={'_':'_','£':'\\'}
han=[[],[]];pc=[[],[]];c64=[[],[]]
for k in K:
    if k in SPEC:
        for t in(han,pc,c64): t[0].append(SPEC[k][0]);t[1].append(SPEC[k][1])
        continue
    u=P2U.get(k,k)
    for s in(0,1):
        us=(u if not s else u.upper() if u.isalpha() else US[u])
        pc[s].append(ord(us)); r=key390(us); han[s].append(ord(r) if isinstance(r,str) else enc(*r))
        c64[s].append(ord((k.upper() if s else k) if k.isalpha() and k!='£' else C64S[k] if s else C64U.get(k,k)))
D2=dict(zip('qwertyuiopasdfghjklzxcvbnm','ㅂㅈㄷㄱㅅㅛㅕㅑㅐㅔㅁㄴㅇㄹㅎㅗㅓㅏㅣㅋㅌㅊㅍㅠㅜㅡ'));D2S=dict(zip('qwertop','ㅃㅉㄸㄲㅆㅒㅖ'))
def two(k,s):
    if k in SPEC: return SPEC[k][s]
    if k not in D2: return 0
    x=D2S.get(k,D2[k]) if s else D2[k]; return enc(1 if x in JC else 2,x)
bytes_('K_2B',[two(k,s) for s in(0,1) for k in K])
bytes_('K_HAN',han[0]+han[1]);bytes_('K_PC',pc[0]+pc[1]);bytes_('K_C64',c64[0]+c64[1])
# status strings, 8x8 Galmuri7 (unscaled)
S=dict(m_han='세벌식390',m_han2='두벌식',m_eng='영문 PC',m_eng2='영문 C64',s_help='F1 도움말',s_dir='위/아래 고르기 RETURN 열기 STOP 취소',s_nottx='글 파일이 아닙니다',q_quit='끝내고 한글 베이직으로 갈까요? (Y/N)',s_joh='조합형',s_wan='완성형',s_noname='새 문서',
 q_open='열 파일: ',q_save='저장할 이름: ',q_lose='저장 안 한 내용을 버릴까요? (Y/N)',q_over='이미 있는 파일입니다. 덮어쓸까요? (Y/N)',
 s_read='읽는 중...',s_write='저장하는 중...',s_saved='저장했습니다',s_loaded='열었습니다',s_full='메모리가 가득 찼습니다',
 s_nodev='드라이브가 응답하지 않습니다',s_nofile='파일이 없습니다',s_err='디스크 오류 ',s_cancel='취소했습니다',s_anykey='아무 키나 누르면 편집 화면으로 갑니다')
chars=[chr(c) for c in range(32,127)]
for s in S.values():
    for c in s:
        if c not in chars: chars.append(c)
bdf=open('/tmp/gal/package/dist/Galmuri7.bdf').read()
def g8(c):
    m=re.search(r'ENCODING %d\n.*?DWIDTH (\d+).*?BBX (-?\d+) (-?\d+) (-?\d+) (-?\d+)\nBITMAP\n(.*?)ENDCHAR'%ord(c),bdf,re.S)
    w,h,x,y=map(int,m.group(2,3,4,5)); rows=[0]*8
    if ord(c)<127: x=max(x,(7-w)//2)
    for i,l in enumerate(m[6].split()):
        r=min(8-(y+h),8-h)+i
        if 0<=r<8: rows[r]=(int(l,16)<<(8-len(l)*4 if len(l)<2 else 0)>>x)&255
        elif int(l,16): print('clip',c)
    return rows
f8=[]
for c in chars: f8+=g8(c)
assert len(chars)<=224
open('font8.bin','wb').write(bytes(f8))
for k,s in S.items(): assert len(s)<=40; bytes_(k,[chars.index(c)+32 for c in s]+[0])
def johab(t): return t.encode('johab').replace(b'\n',b'\r')
HELP='''    C64 한글 편집기  시험판 0.7
F7 두벌식/세벌식 390 자판 바꾸기
Shift+Space  한글/영문 바꾸기
F1 도움말      F2 영문 기호 PC/C64
F3 열기        F4 디스크 목록   F5 저장
F6 저장 코드 조합형/완성형(BASIC용)
F8 새 문서 (Shift+F7)
HOME 줄 처음   Shift+HOME 줄 끝
C= HOME 글 처음 (+Shift 글 끝)
C= 위/아래     한 화면씩 이동
DEL 지우기 (조합 중에는 낱자 하나씩)
Shift+DEL 뒤 글자 지우기
C= Q 끝내고 한글 베이직으로
글꼴 갈무리9/7 (quiple, OFL)'''
assert len(HELP.split('\n'))<=16
for l in HELP.split('\n'):
    w=sum(2 if ord(c)>127 else 1 for c in l); assert w<=40,(w,l)
bytes_('s_free',johab(' 블록 남음')+b'\0');bytes_('HELPTX',johab(HELP));inc.append('HELPEND')
inc_main=inc; inc=[]
# KS X 1001 order: which finals exist for each initial+medial
KSs=g9.KS; masks=[];midx=[]
for c in range(19):
    for v in range(21):
        m=sum(1<<t for t in range(28) if (c,v,t) in KSs)
        if m not in masks: masks.append(m)
        midx.append(masks.index(m))
bytes_('MIDX',midx)
for i in range(4): bytes_('MSK%d'%i,[m>>8*i&255 for m in masks])
bytes_('MCNT',[bin(m).count('1') for m in masks])
cum=[sum(k[0]<c for k in KSs) for c in range(19)]
bytes_('CUML',[x&255 for x in cum]); bytes_('CUMH',[x>>8 for x in cum])
CONS=[chr(0x3131+i) for i in range(30)]
bytes_('T_J2C',[UC.find(x)&255 for x in CONS])                      # jamo row -> initial index or ff
bytes_('T_J2T',[UT.find(x)+1 for x in CONS])                         # jamo row -> final index or 0
bytes_('T_IV',[JV[x] for x in UV])                                   # index -> johab code
bytes_('T_IT',[1]+[JT[x] for x in UT])
open('ks.inc','w').write('\n'.join(inc)+'\n'); inc=inc_main
open('gen.inc','w').write('\n'.join(inc)+'\n')
for lay,out in((0,'hanedit.prg'),(128,'hanedit2.prg')): subprocess.run(['64tass','-D','LAYOUT=%d'%lay,'-C','-a','-B','-q','--cbm-prg','-Wall','-l','hanedit.lbl','-L','hanedit.lst','-o',out,'hanedit.asm'],check=True)
SAMPLE='''안녕하세요, 코모도어 64!

애플2 MR-128 한글 입력기의 두벌식과 세벌식 390을 C64로 옮기고 갈무리 글꼴을 붙인 시험판입니다.
이 문서는 표준 조합형(KSSM) 텍스트로 저장되어 있습니다.

값없이 닭을 삶고 넓은 뜰을 밟았다. 뛰어 봬요, 웬 떡 꿰뚫다.
The quick brown fox jumps over the lazy dog. 0123456789
'''
open('sample.txt','wb').write(SAMPLE.encode('johab').replace(b'\n',b'\r\n'))
print("prg",len(open("hanedit.prg","rb").read()))
