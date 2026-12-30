#!/usr/bin/env python3
"""주석 DB(ann/) + 롬 -> 한글 주석이 달린 어셈블리 소스."""
import sys,re,glob,os
D=os.path.dirname(os.path.abspath(__file__))+'/'
sys.path.insert(0,D)
from z80d import dis
from trace import trace
import mus,sd
CH={0:' ',0x33:' ',0x32:' ',0x40:' ',0x1a:'P',0x1b:'L',0x1c:'A',0x1d:'Y',0x1e:'E',0x1f:'R',0x20:'M',0x21:'X',0x22:'U',0x23:'V',0x24:'©',0x25:'N',0x26:'W',0x27:'F',0x28:'G',0x29:'B',0x2a:'-',0x2b:'H',0x2c:'I',0x2d:'S',0x2e:'C',0x2f:'O',0x30:'D',0x31:'T',4:'<',5:'>',6:'.',7:'(',8:')'}
for i in range(10): CH[0x10+i]=chr(48+i)
def txt(b): return ''.join(CH.get(c,'?') for c in b)
def hx(v,n=2):
    s='%0*xh'%(n,v); return s if s[0].isdigit() else '0'+s
class Cfg:
    def __init__(s): s.name={};s.desc={};s.hdr={};s.blk={};s.inl={};s.ctx=[];s.data=[];s.num=set();s.expr={};s.arr=[];s.st={};s.fd={};s.sec={}
def load_vars(c,f):
    for l in open(f,encoding='utf8'):
        l=l.rstrip('\n')
        if not l or l[0]=='#': continue
        a,r=l.split(' ',1); n,d=r.split('|',1); a=int(a,16); c.name[a]=n; c.desc[a]=d; c.vars.append(a)
def load_structs(c,f):
    cur=None
    for l in open(f,encoding='utf8'):
        l=l.rstrip('\n')
        if not l: continue
        if '|' not in l: cur,sz=l.split(); c.st[cur]={}; c.fd[cur]={}; c.size[cur]=int(sz,16); continue
        a,r=l.split(' ',1); n,d=r.split('|'); c.st[cur][int(a,16)]='%s_%s'%(cur,n); c.fd[cur][int(a,16)]=d
def load_ann(c,fs):
    last=None
    for f in fs:
        for ln,l in enumerate(open(f,encoding='utf8'),1):
            l=l.rstrip('\n')
            if not l.strip() or l[0]=='#': continue
            try:
                k=l[0]
                if k in(' ','\t'): c.hdr[last].append(l.strip()); continue
                if k=='@':
                    a,r=l[1:].split(' ',1); a=int(a,16); n,_,t=r.partition('|'); assert a not in c.name or a in c.vars,('dup',l)
                    assert n not in c.name.values(),('dupname',n)
                    c.name[a]=n; c.desc[a]=t.strip(); c.hdr[a]=[]; last=a; c.lab.add(a)
                elif k=='-': a,t=l[1:].split(' ',1); c.blk.setdefault(int(a,16),[]).append(t)
                elif k=='=': a,t=l[1:].split(' ',1); c.inl[int(a,16)]=t
                elif k=='+': a,t=l[1:].split(' ',1); c.sec[int(a,16)]=t
                elif k=='!': 
                    p=l[1:].split(); c.ctx.append((int(p[0],16),int(p[1],16),dict(x.split('=') for x in p[2:])))
                elif k=='$':
                    p=l[1:].split(); c.data.append((int(p[0],16),int(p[1],16),p[2],int(p[3]) if len(p)>3 else 0))
                elif k=='~':
                    a,_,r=l[1:].partition(' '); c.expr[int(a,16)]=r
                elif k=='%':
                    for x in l[1:].split(): c.num.add(int(x,16))
                else: raise ValueError('?')
            except Exception as e: raise SystemExit('%s:%d %r %r'%(f,ln,l,e))
ENUM={'ACT_MOTION':{0:'서기',1:'걷기',2:'앉기',3:'뛰기',4:'엎드리기',5:'쓰러짐',6:'깔림',7:'발차기',8:'착지',0xff:'없음'},
'ACT_LOC':{0:'층 바닥',1:'엘리베이터 안',2:'엘리베이터 지붕',3:'통로로 추락',4:'에스컬레이터',5:'문 안'},
'ACT_FACE':{0:'왼쪽',1:'오른쪽'},'ACT_VIS':{0xff:'감춤',2:'보통'},'ACT_GOAL':{3:'엘리베이터',0xb:'에스컬레이터',0xc:'문',0xd:'배회'},'ACT_RELY':{0:'위로',1:'아래로'},'ACT_ACTION':{0:'서기',1:'앉기',2:'엎드리기',3:'걷기',4:'서서 쏘기',5:'앉아 쏘기',6:'엎드려 쏘기',7:'걸으며 쏘기'},'ACT_LEVER':{0:'그대로',1:'위로',2:'아래로'}}
def short(d): 
    d=re.sub(r'\([^()]*(\([^()]*\)[^()]*)*\)','',d); return d.split('. ')[0].strip()
class Gen:
    def __init__(g,c,m,size,entries,regs=None):
        g.c=c; g.m=m; g.size=size; g.regs=regs or []
        g.code,g.own,g.xr,_=trace(m,entries,size); g.inner={}
        g.need=set(t for t in g.xr if t<size)
        for t in list(g.need):
            if t not in g.code and not any(t==a for a in g.c.name): pass
    def lab(g,a):
        if a in g.c.name: return g.c.name[a]
        for base,sz,n,st,nm in g.c.arr:
            if base<=a<base+sz*n:
                i,o=divmod(a-base,sz); b=nm if n==1 else nm+(('+%d*%s_SIZE'%(i,st)) if i else '')
                return b+(('+'+g.c.st[st][o]) if o in g.c.st[st] and o else ('+%d'%o if o else ''))
        return None
    def adesc(g,a):
        if a in g.c.desc: return short(g.c.desc[a])
        for base,sz,n,st,nm in g.c.arr:
            if base<=a<base+sz*n:
                i,o=divmod(a-base,sz); return short(g.c.desc.get(base,nm)).replace(' 구조체','')+' '+short(g.c.fd[st].get(o,'+%d'%o))
        for lo,hi,nm in g.regs:
            if lo<=a<=hi: 
                if nm.startswith('타일맵'): return '%s %d행 %d열'%(nm,(a-lo)//32,(a-lo)%32)
                return '%s +%X'%(nm,a-lo)
        return None
    def sym(g,a,imm=False):
        n=g.lab(a)
        if n: return n
        if a<g.size and a in g.need: return 'L_%04X'%a
        for lo,hi,nm in g.regs:
            if lo<a<=hi and lo in g.c.name: return '%s+%s'%(g.c.name[lo],hx(a-lo,3))
        return None
    def ctx(g,pc,r):
        t=g.defctx.get(r)
        for lo,hi,d in g.c.ctx:
            if lo<=pc<=hi and r in d: t=d[r]
        return t if t!='-' else None
    def ins(g,i,cm=True):
        """명령 텍스트, 자동 주석"""
        s=i.fmt; auto=None; fld=None
        mm=re.search(r'\((ix|iy)([+-]\d+)\)',s)
        if mm:
            t=g.ctx(i.pc,mm[1]); o=int(mm[2])
            if t and o in g.c.st[t]: 
                fld=g.c.st[t][o]; s=s.replace(mm[0],'(%s+%s)'%(mm[1],fld)); auto=short(g.c.fd[t][o]) 
        if i.t is not None:
            a=i.t; n=(g.sym(a) or hx(a,4))
            if i.fmt.startswith('rst'): 
                auto=short(g.c.desc.get(a,'')) or None
            else:
                s=s.format(n)
                if a in g.c.lab and (i.kind=='c' or (i.kind=='j' and g.owner(a)!=g.owner(i.pc))): auto=short(g.c.desc[a]) or None
        elif i.ref is not None:
            v=i.ref
            if i.reftype in('i8','io'):
                s=s.format(hx(v)); 
            else:
                use=True
                if i.reftype=='imm' and (i.pc in g.c.num or (v<0x100) or (v<g.size and v not in g.c.lab and v not in g.need)): use=False
                n=g.sym(v,True) if use else None
                if i.pc in g.c.expr:
                    n=g.c.expr[i.pc]
                    if not n: b=max(x for x in g.c.lab if x<=v); n=g.c.name[b]+('+%d'%(v-b) if v>b else '')
                s=s.format(n or hx(v,4))
                if use: auto=g.adesc(v)
        return s,auto,fld
    def rgb(g,hi,lo):
        # 9비트 색: RRRGGGBBB 가 뒤집혀 들어 있다
        v=(~((hi<<8)|lo))&0x1ff
        return (v>>6)&7,(v>>3)&7,v&7
    def demo(g,b):
        r=[];N={1:'왼',2:'오',4:'아래',8:'위',16:'총',32:'점프'}
        for x in b:
            t='+'.join(N[k] for k in N if not x&k) or '-'
            if r and r[-1][0]==t: r[-1][1]+=1
            else: r.append([t,1])
        return ' '.join(t+('x%d'%n if n>1 else '') for t,n in r)
    def owner(g,a):
        import bisect
        L=g._labs; k=bisect.bisect_right(L,a)-1; return L[k] if k>=0 else None
    def emit(g,out):
        c=g.c; g._labs=sorted(a for a in c.lab if a<g.size); m=g.m
        dt={}
        for lo,hi,k,n in c.data: dt[lo]=(hi,k,n)
        ends=set(dt)
        pc=0; A=None; prevcode=True
        W=lambda s='':out.append(s)
        und=[]; g.recent=[]
        def head(pc):
            nonlocal A
            if pc in c.sec: W();W(';'+'='*78);W('; '+c.sec[pc]);W(';'+'='*78)
            if pc in c.lab:
                A=None; g.recent=[]; x=g.xr.get(pc) or []
                small=pc in g.code and x and not any(k=='c' for p,k in x) and not c.hdr[pc]
                if small: W(); W('; '+c.desc[pc]); W('%s:'%c.name[pc])
                else: W(); W(';'+'-'*78); W('; %s'%(c.desc[pc] or c.name[pc]))
                for h in c.hdr[pc]: W(';   '+h)
                if x and not small: 
                    cs=[]
                    for p,k in sorted(x):
                        o=g.owner(p); nm=c.name.get(o,'%04X'%p)
                        if nm not in cs and o!=pc: cs.append(nm)
                    if cs: W(';   쓰는 곳: '+', '.join(cs[:6])+(' 외 %d곳'%(len(cs)-6) if len(cs)>6 else ''))
                if not small: W('%s:'%c.name[pc])
            elif pc in c.name and pc not in c.vars: W('%s:'%c.name[pc])
            elif pc in g.need: A=None; W('L_%04X:'%pc)
            for b in c.blk.get(pc,[]): W('        ; '+b)
        while pc<g.size:
            head(pc)
            if pc in g.code and not(pc in dt):
                i=g.code[pc]; s,auto,fld=g.ins(i)
                e=None
                mc=re.match(r'cp ([0-9a-f]+)h$',s) or re.match(r'cp ([0-9a-f]+)h',s)
                if fld in ENUM and s.startswith('ld (i'):
                    mv=re.search(r',([0-9a-f]+)h$',s)
                    if mv and int(mv[1],16) in ENUM[fld]: e='%s = %s'%(auto,ENUM[fld][int(mv[1],16)])
                if s.startswith('cp ') and A in ENUM and mc:
                    v=int(mc[1],16); e=(ENUM[A][v]+'인가') if v in ENUM[A] else None
                elif s=='or a' and A in ENUM: e=ENUM[A].get(0) and ENUM[A][0]+'인가'
                elif s.startswith('ld a,('): A=fld or None
                    # 플레이어 필드
                elif not re.match(r'(cp|jr|jp|or a|ret (n?z|n?c))',s): A=None
                if s.startswith('ld a,(') and i.ref is not None:
                    n=g.lab(i.ref) or ''
                    k=n.split('+')[-1]; A=k if k in ENUM else A
                bm=re.match(r'(bit|set|res) (\d),\(i[xy]\+(SND|DIG)_FLAGS',s)
                if bm:
                    bd={'SND':{0:'새 곡',1:'연주 중'},'DIG':{0:'새 소리',1:'재생 중',5:'변화를 인터럽트가 맡음'}}[bm[3]].get(int(bm[2]),'?')
                    e='"%s"'%bd+{'bit':' 인가','set':' 표시','res':' 표시를 지움'}[bm[1]]
                cmt=c.inl.get(pc) or e
                if not cmt and auto and auto not in g.recent: cmt=auto
                g.recent=(g.recent+[auto])[-10:]
                line='        '+s
                if s.startswith('db 0'): cmt=(cmt or '')+' (어셈블러가 못 쓰는 비공식 명령)'
                raw=m[pc:pc+i.n].hex()
                if g.showaddr: line=line.ljust(43)+' ; %04X  %s'%(pc,cmt or '')
                else: line=line.ljust(44)+('; '+cmt if cmt else '')
                W(line.rstrip()); 
                # 명령 안쪽에 라벨이 걸린 경우
                for k in range(1,i.n):
                    if pc+k in g.need or pc+k in c.lab: 
                        out.insert(len(out)-1,'%s equ $+%d'%(g.sym(pc+k),k)); g.inner[pc+k]=1
                pc+=i.n; continue
            # 자료
            if pc in dt: hi,k,n=dt[pc]
            else:
                j=pc+1
                while j<g.size and j not in g.code and j not in dt and j not in c.lab and j not in g.need: j+=1
                hi,k,n=j,'b',8; und.append((pc,j))
            q=pc
            while q<hi:
                if q!=pc: head(q)
                if k=='mus': q=mus.emit(g,g.mus,q,hi,W,c.inl.get(q)); continue
                nx=min([hi]+[x for x in range(q+1,min(q+(n or 8)*2+40,hi)) if x in c.lab or x in g.need or x in c.blk or x in c.inl or x in c.sec])
                cm=c.inl.get(q)
                if k=='b': e=min(q+(n or 8),nx); s='db '+','.join(hx(x) for x in m[q:e]); 
                elif k in('w','wl'):
                    e=min(q+2*(n or 1),nx); s='dw '+','.join((g.sym(m[x]|m[x+1]<<8) if k=='wl' else None) or hx(m[x]|m[x+1]<<8,4) for x in range(q,e,2))
                    if k=='wl' and not cm and (n or 1)==1: cm=g.adesc(m[q]|m[q+1]<<8)
                elif k=='t':
                    e=nx
                    if 0xff in m[q:e]: e=m.index(0xff,q)+1
                    e=min(e,q+16); s='db '+','.join(hx(x) for x in m[q:e]); t=txt(x for x in m[q:e] if x!=0xff); cm=cm or '"%s"'%t
                elif k=='z': e=nx; s='ds %d,%s'%(e-q,hx(m[q])); assert set(m[q:e])=={m[q]}
                elif k=='pal':
                    e=min(q+16,nx); s='db '+','.join(hx(x) for x in m[q:e]); cm='색 '+' '.join('%d%d%d'%g.rgb(m[x],m[x+1]) for x in range(q,e,2))
                elif k=='demo':
                    e=min(q+16,nx)
                    if q in c.lab: e=q+2; cm='난수 씨앗'
                    s='db '+','.join(hx(x) for x in m[q:e]); cm=cm or g.demo(m[q:e])
                elif k=='bin': e=min(q+(n or 8),nx); s='db '+','.join(format(x,'08b')+'b' for x in m[q:e])
                else: raise SystemExit('kind '+k)
                line='        '+s
                W((line.ljust(43)+' ; %04X  %s'%(q,cm or '')).rstrip()); q=e
            pc=hi
        return und
def write_main(path):
    c,g=main_cfg(); out=[]; und=g.emit(out)
    pre=open(D+'ann/head_main.txt',encoding='utf8').read().rstrip().splitlines()
    eq=[]
    lastgrp=None
    def grp(a):
        return ('작업 램 (8000h~87FFh)' if a<0x8800 else '보호칩 창구 (8800h~)' if a<0x9000 else '화면 메모리 (9000h~D3FFh)' if a<0xd400 else '입출력 포트 (D400h~)')
    for a in sorted(c.vars):
        if grp(a)!=lastgrp: lastgrp=grp(a); eq+=['',';'+'-'*78,'; '+lastgrp,';'+'-'*78]
        eq.append(('%-16s equ %s'%(c.name[a],hx(a,4))).ljust(34)+'; '+c.desc[a])
    st=[]
    ST={'ACT':'인물 구조체(주인공 851Ah, 적 네 명 853Ah~). 한 명에 32바이트','ELV':'엘리베이터 구조체(837Dh~, 11대). 한 대에 8바이트','BUL':'총알 구조체(82FDh~, 7발). 하나에 8바이트','DOR':'열린 문 구조체(80ADh, 80B5h). 하나에 8바이트','EDR':'엘리베이터 그리기 상태(83D5h~, 11대). 한 대에 21바이트','SND':'음악 채널 구조체(8700h). 96바이트','SLD':'음악 레지스터의 미끄러짐 상태. 4바이트','SFX':'음색 변화 표의 한 칸(롬). 4바이트','FXS':'음색 변화의 진행 상태. 2바이트'}
    for k in ST:
        st+=['',';'+'-'*78,'; '+ST[k],';'+'-'*78]
        for o in sorted(c.st[k]): st.append(('%-16s equ %s'%(c.st[k][o],hx(o))).ljust(34)+'; '+c.fd[k][o])
        st.append('%-16s equ %s'%(k+'_SIZE',hx(c.size[k])))
    txt='\n'.join(pre+eq+st+['','        org 0']+out+['        end'])+'\n'
    open(path,'w',encoding='utf8').write(txt)
    return c,g,und,txt
NM={0xc0:'모든 소리 멈춤',0xc1:'동전',0xc2:'옥상에 줄이 날아옴',0xc3:'떨어지기 시작할 때의 비명',0xc4:'주인공이 맞거나 바닥에 부딪힘',0xc5:'주인공의 비명',0xc6:'쓰이지 않음(본체가 보내지 않는다)',0xc7:'전등 줄이 끊어짐',0xc8:'도주 차',0xc9:'적의 비명',0xca:'게임 오버',0xcb:'차이거나 전등에 맞은 적',
0x33:'뛰기와 발차기',0x36:'문서를 얻음',0x37:'빨간 문으로 들어감',0x38:'갈고리',0x39:'도착',0x3a:'적이 맞음',0x3d:'보너스',0x3e:'경보음',0x60:'뛰어내림',0x62:'에스컬레이터 올라감',0x63:'에스컬레이터 내려감',0x64:'엘리베이터가 움직임',0x65:'엘리베이터가 멈춤',0x66:'발소리',0x91:'주인공의 총',0x92:'적의 총',0x93:'총알이 벽에 맞음'}
def snd_cfg():
    c=Cfg(); c.vars=[]; c.lab=set(); c.size={}
    load_vars(c,D+'ann/snd_vars.txt'); load_structs(c,D+'ann/structs.txt')
    c.arr=[(0x4020,0x60,1,'SND','ch1'),(0x4080,0x60,1,'SND','ch2'),(0x40e0,0x60,1,'SND','ch3')]
    load_ann(c,sorted(glob.glob(D+'ann/snd_[0-9]*.txt')))
    m=bytearray(65536); r=open(os.environ['EA_BUILD']+'/snd.bin','rb').read(); m[:len(r)]=r
    S=sd.S(r,0xcec,0x4000).run(); nm=dict(NM)
    for p,cs in S.refs.items():
        if S.it[p]['kind']=='seq':
            for x in S.it[p]['cmds']:
                t='%s의 한 부분'%'/'.join('%02Xh'%q for q in S.refs[p]); 
                if x in NM: continue
                nm[x]=(nm[x]+', '+t if x in nm else t)
    for x in(5,6,0x95,0x96,0x69): nm[x]='빈 소리(쓰이지 않음)'
    for x in(0,0x30,0x90): nm[x]='멈춤'
    nm[0x61]=nm.get(0x61,'')
    allc=set(x for cs in S.refs.values() for x in cs)
    for x in allc:
        if x not in nm or not nm[x]: nm[x]='쓰이지 않음(본체가 보내지 않는다)'
    mus.setup(c,S,nm); c.data.append((0xcec,0x18a5,'mus',0))
    g=Gen(c,m,0x2000,[int(x,16) for x in open(D+'ent.snd').read().split()])
    g.defctx={'ix':'SND','iy':'SLD'}; g.showaddr=True; g.mus=S
    return c,g
def write_snd(path):
    c,g=snd_cfg(); out=[]; und=g.emit(out)
    pre=open(D+'ann/head_snd.txt',encoding='utf8').read().rstrip().splitlines()
    eq=[]; lg=None
    def grp(a): return '작업 램 (4000h~43FFh)' if a<0x4800 else '소리 칩과 명령 창구' if a<0xe000 else '개발용 롬 (실제 기판에는 없다)'
    for a in sorted(c.vars):
        if grp(a)!=lg: lg=grp(a); eq+=['',';'+'-'*78,'; '+lg,';'+'-'*78]
        eq.append(('%-16s equ %s'%(c.name[a],hx(a,4))).ljust(34)+'; '+c.desc[a])
    st=[]; ST={'DIG':'디지털 채널 구조체(4000h). 32바이트','SND':'효과음 채널 구조체(4020h, 4080h, 40E0h). 96바이트','SLD':'레지스터의 미끄러짐 상태. 4바이트','SFX':'음색 변화 표의 한 칸(롬). 4바이트','FXS':'음색 변화의 진행 상태. 2바이트'}
    for k in ST:
        st+=['',';'+'-'*78,'; '+ST[k],';'+'-'*78]
        for o in sorted(c.st[k]): st.append(('%-16s equ %s'%(c.st[k][o],hx(o))).ljust(34)+'; '+c.fd[k][o])
    txt='\n'.join(pre+eq+st+['','        org 0']+out+['        end'])+'\n'
    open(path,'w',encoding='utf8').write(txt); return c,g,und,txt
def main_cfg():
    c=Cfg(); c.vars=[]; c.lab=set(); c.size={}
    load_vars(c,D+'ann/vars.txt'); load_structs(c,D+'ann/structs.txt')
    c.arr=[(0x851a,0x20,1,'ACT','player'),(0x853a,0x20,1,'ACT','enemy1'),(0x855a,0x20,1,'ACT','enemy2'),(0x857a,0x20,1,'ACT','enemy3'),(0x859a,0x20,1,'ACT','enemy4'),(0x837d,8,11,'ELV','elev'),(0x82fd,8,7,'BUL','bullets'),(0x8008,32,1,'RAW','maprow_buf'),(0x80ad,8,1,'DOR','opendoor1'),(0x80b5,8,1,'DOR','opendoor2'),(0x83d5,21,11,'EDR','elevdraw')]; c.st['RAW']={};c.fd['RAW']={}
    load_ann(c,sorted(glob.glob(D+'ann/main*.txt')))
    from spec import entries
    m=bytearray(65536); r=open(os.environ['EA_BUILD']+'/main.bin','rb').read(); m[:len(r)]=r
    S=sd.S(r,0x6bdc,None).run(); mus.setup(c,S,{0x80:'음악 멈춤(소리 없음)',0x81:'보통 배경음악',0x82:'경보 음악의 첫머리(경보음 뒤)',0x83:'경보가 울린 뒤의 빠른 배경음악'}); c.data.append((0x6bdc,0x70eb,'mus',0))
    c.name[0x6bdc]='tbl_commands'; c.desc[0x6bdc]='명령 번호로 곡을 찾는 표(첫 번호, 개수 - 1, 곡 주소 표, 채널)'; c.hdr[0x6bdc]=[]; c.lab.add(0x6bdc)
    g=Gen(c,m,0x8000,entries(m,[int(x,16) for x in open(D+'ent.main').read().split()]),[(0xc400,0xc7ff,'타일맵1(글자)'),(0xc800,0xcbff,'타일맵2(건물)'),(0xcc00,0xcfff,'타일맵3(엘리베이터)'),(0xd000,0xd05f,'열 스크롤'),(0xd100,0xd1ff,'스프라이트 램'),(0xd200,0xd27f,'팔레트'),(0x9000,0xbfff,'글자 모양 램')])
    g.defctx={'ix':'ACT','iy':'ELV'}; g.showaddr=True; g.mus=S
    return c,g
if __name__=='__main__':
    if sys.argv[1]=='snd':
        c,g,und,t=write_snd(sys.argv[2]); print('줄',t.count(chr(10)),'정의 안 된 자료',[(hex(a),b-a) for a,b in und],'안쪽 라벨',{hex(k) for k in g.inner}); sys.exit()
    if sys.argv[1]=='main':
        c,g,und,t=write_main(sys.argv[2]); print('줄',t.count(chr(10)),'정의 안 된 자료',[(hex(a),b-a) for a,b in und],'안쪽 라벨',{hex(k) for k in g.inner}); sys.exit()
    c,g=main_cfg()
    if sys.argv[1]=='show':
        # 읽기용 압축 목록
        g._labs=sorted(a for a in c.lab if a<g.size)
        for i in range(2,len(sys.argv),2):
            pc,hi=int(sys.argv[i],16),int(sys.argv[i+1],16)
            while pc<hi:
                if pc in g.need or pc in c.lab:
                    x=g.xr.get(pc,[]); print('%s:<%s'%(g.sym(pc),' '.join('%x%s'%(p,'c' if k=='c' else '') for p,k in x[:5])+('+' if len(x)>5 else '')))
                if pc in g.code:
                    s,a,f=g.ins(g.code[pc]); print('%x %s'%(pc,s)); pc+=g.code[pc].n
                else:
                    j=pc
                    while j<hi and j not in g.code and j-pc<16 and (j==pc or j not in g.need): j+=1
                    print('%x .db %s'%(pc,g.m[pc:j].hex(' '))); pc=j
