#!/usr/bin/env python3
"""Build the V1.21 disk from the source and an original V1.1 disk image.

  python3 tools/build.py LITSTAR_V1.1.dsk OUTPUT.dsk

원본 V1.1 디스크와 소스로 V1.21 디스크를 만든다. 글꼴, DOS, BASIC 프로그램, 예제 문서는 원본에서 가져온다.
"""
import hashlib,sys,os,io,runpy,contextlib,tempfile
here=os.path.dirname(os.path.abspath(__file__))
def asm(*srcs,text=None):
    t=text or '\n'.join(open(os.path.join(here,s),encoding='utf-8').read() for s in srcs)
    f=tempfile.NamedTemporaryFile('w',suffix='.S',delete=False,encoding='utf-8');f.write(t);f.close()
    a=sys.argv;sys.argv=['asm6502.py',f.name,os.devnull]
    try:
        with contextlib.redirect_stdout(io.StringIO()):g=runpy.run_path(os.path.join(here,'asm6502.py'))
    finally:sys.argv=a;os.unlink(f.name)
    return g['LST'],g['sym']
BASE='785772533535e11ea23a8a2d50b246196f4a9b8a1b7da1fbe27788acf6084d08'
class Disk:
    def __init__(s,b):
        s.d=bytearray(b);s.ents={};v=s.sec(17,0);t,c=v[1],v[2]
        while t:
            p=(t*16+c)*256
            for i in range(7):
                q=p+11+35*i;e=s.d[q:q+35]
                if e[0] in(0,255):continue
                s.ents[bytes(x&127 for x in e[3:33]).decode('latin1').rstrip()]=q
            t,c=s.d[p+1],s.d[p+2]
    def sec(s,t,c):o=(t*16+c)*256;return s.d[o:o+256]
    def secs(s,n):
        q=s.ents[n];t,c=s.d[q],s.d[q+1];ts=[(t,c)];r=[];x=s.sec(t,c)
        for j in range(12,256,2):
            if x[j]or x[j+1]:r.append((x[j],x[j+1]))
        return ts[0],r
    def read(s,n):
        b=b''.join(bytes(s.sec(*x)) for x in s.secs(n)[1])
        if s.d[s.ents[n]+2]&127==4:return b[4:4+(b[2]|b[3]<<8)],b[0]|b[1]<<8
        return b[2:2+(b[0]|b[1]<<8)],None
    def bit(s,t,c):return (17*16)*256+0x38+4*t+(0 if c>=8 else 1),1<<(c%8)
    def rename(s,a,b):
        q=s.ents.pop(a);s.d[q+3:q+33]=bytes(ord(x)|128 for x in b.ljust(30));s.ents[b]=q
    def delete(s,n):
        q0=q=s.ents.pop(n);ts=(s.d[q],s.d[q+1]);l=s.sec(*ts)
        for t in [ts]+[(l[j],l[j+1]) for j in range(12,256,2) if l[j] or l[j+1]]:
            o,m=s.bit(*t);s.d[o]|=m
        s.d[q0+32]=s.d[q0];s.d[q0]=0xff
    def write(s,n,body,addr):
        hdr=len(body).to_bytes(2,'little')
        p=(addr.to_bytes(2,'little') if addr is not None else b'')+hdr+body
        (T,S),r=s.secs(n);need=(len(p)+255)//256;tp=(T*16+S)*256
        order=[(t,c) for t in list(range(18,35))+list(range(16,2,-1)) for c in range(15,-1,-1)]
        while len(r)<need:
            x=next(x for x in order if s.d[s.bit(*x)[0]]&s.bit(*x)[1]);o,m=s.bit(*x);s.d[o]&=~m&255
            s.d[tp+12+2*len(r)],s.d[tp+13+2*len(r)]=x;r.append(x)
        while len(r)>need:
            o,m=s.bit(*r.pop());s.d[o]|=m;s.d[tp+12+2*len(r)]=s.d[tp+13+2*len(r)]=0
        p+=bytes(need*256-len(p))
        for i,(t,c) in enumerate(r):s.d[(t*16+c)*256:(t*16+c)*256+256]=p[256*i:256*i+256]
        q=s.ents[n];s.d[q+33]=(need+1)&255;s.d[q+34]=(need+1)>>8
def cells(t):
    """문자열 -> V1.1 형식의 셀. 한글의 빈 초성/종성은 0 으로"""
    o=b''
    for ch in t:
        if ch=='\n':o+=b'\xff\x0d'
        elif ord(ch)<128:o+=bytes([255,ord(ch)])
        else:
            a,b=ch.encode('johab');o+=bytes([a&0x83 if a&0x7c==4 else a,b&0xe0 if b&31==1 else b])
    return o
MANUAL='''

9. V1.21 에서 달라진 점

^O^K : 세벌식 390 과 두벌식 자판을 서로 바꾼다. 지금 자판은 맨 윗줄에 '세벌' 또는 '두벌'로 나타난다.
^O^H : 한글과 영문을 서로 바꾼다. Solid Apple 키와 같다.
^O^S : 저장 방법을 '일반'과 '텍스트만'으로 서로 바꾼다. 일반은 V1.1 과 같은 형식이어서 V1.1 에서도 읽을 수 있다. 텍스트만은 한글, 영문, 숫자, 기호, 줄바꿈만 표준 조합형으로 저장하고 특수 문자와 프린터 제어 문자는 버린다. 이때 메뉴 4 의 화일명 앞에 '텍스트'가 나타난다. 편집 중인 문서는 바뀌지 않는다. 읽을 때는 두 형식을 저절로 구별한다.
'''
def read(n):return open(os.path.join(here,n),encoding='utf-8').read()
def binary(n,want):
    """source/ 의 소스를 어셈블하여 (바이트, 시작 주소)"""
    l,_=asm(os.path.join('..',n+'.S'));b=b''.join(x for _,_,x in l);a=l[0][1]
    if want and a+len(b)>want:sys.exit(f'{n}: ${want:04X} 을 넘었다')
    print(f'  {n:<11} ${a:04X}-${a+len(b)-1:04X}  {len(b)}바이트');return b,a
if __name__=='__main__':
    if len(sys.argv)!=3:sys.exit(__doc__)
    org=open(sys.argv[1],'rb').read()
    if hashlib.sha256(org).hexdigest()!=BASE:sys.exit('원본 V1.1 디스크가 아니다 (SHA-256 이 다름)')
    D=Disk(org)
    # 소스 다섯 개를 어셈블하여 원본의 실행 화일과 바꾼다
    for n,f,lim in(('LS.START','LS.START.1.1',0x13c6),('LS.EDIT','LS.EDIT.1.1',0x2000),('LS.EDIT1','LS.EDIT1.1.1',0x5f67),('LS.PRT.MOD','LS.PRT.MOD.1.1',0),('PRINT','PRINT',0)):
        D.write(f,*binary(n,lim))
    D.delete('PRINT.S')      # 소스는 디스크에 두지 않는다
    # 설명서에 V1.21 의 내용을 더한다
    m,ma=D.read('manual');v=cells('V1.1');assert v in m
    m=m.replace(v,cells('V1.21'),1)
    while m[-2:]==b'\xff ':m=m[:-2]
    D.write('manual',m+cells(MANUAL),ma)
    # 버전 표시: 화일 이름, HELLO, 카탈로그 제목
    for a in('LS.START','LS.EDIT','LS.EDIT1','LS.PRT.MOD'):D.rename(a+'.1.1',a+'.121')
    h,_=D.read('HELLO');assert h.count(b'LS.START.1.1')==1;D.write('HELLO',h.replace(b'LS.START.1.1',b'LS.START.121'),None)
    t=next(n for n in D.ents if 'little star V1.1 ' in n);D.rename(t,t.replace('V1.1 ','V1.21'))
    open(sys.argv[2],'wb').write(D.d);print('완료',sys.argv[2])
