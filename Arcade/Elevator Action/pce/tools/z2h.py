#!/usr/bin/env python3
# Z80 -> HuC6280 변환기
#   엘리베이터 액션의 한글 주석 Z80 소스를 읽어, 같은 일을 하는 HuC6280(ca65 문법) 소스를 만든다.
#   - Z80 의 A 는 HuC6280 의 A 에 그대로 두고, 나머지 레지스터는 제로 페이지에 둔다.
#   - 플래그와 레지스터가 뒤에서 쓰이는지 전체 흐름을 따라 분석해서, 필요한 것만 지킨다.
#   - 원본 주석은 그대로 옮긴다. 하드웨어를 만지는 곳은 src/overrides.txt 의 손으로 쓴 코드로 바꾼다.
import re,sys,collections
ALL=['a','c_','z_','s_','b','c','d','e','h','l','ix','iy']  # c_ z_ s_ 는 플래그
FL={'c_','z_','s_'}
PAIR={'bc':('b','c'),'de':('d','e'),'hl':('h','l'),'ix':('ix',),'iy':('iy',)}
class Ins:
    __slots__='addr op a1 a2 cmt raw labels heads idx succ use df live kind native text jt seg'.split()
    def __init__(s): s.labels=[];s.heads=[];s.succ=[];s.use=set();s.df=set();s.live=set();s.native=None;s.jt=None;s.a1=s.a2=None;s.kind='z';s.cmt='';s.raw='';s.addr=None;s.text=None
def num(t):
    m=re.fullmatch(r'0*([0-9][0-9a-f]*)h',t)
    if m: return int(m[1],16)
    if re.fullmatch(r'\d+',t): return int(t)
    return None
def cvt(e):   # 식을 ca65 문법으로
    def f(m):
        t=m[0]
        if re.fullmatch(r'[0-9][0-9a-f]*h',t): return '$%X'%int(t[:-1],16)
        return t
    return re.sub(r'[A-Za-z_0-9]+',f,e)
def split(s):
    out=[];d=0;c=''
    for ch in s:
        if ch=='(':d+=1
        if ch==')':d-=1
        if ch==',' and d==0: out.append(c.strip());c=''
        else: c+=ch
    if c.strip(): out.append(c.strip())
    return out
CC={'z','nz','c','nc','p','m','pe','po'}
def parse(path,start=None):
    items=[];labels=[];heads=[]
    equs=collections.OrderedDict(); eqc={}
    for ln in open(path,encoding='utf8').read().split('\n'):
        m=re.match(r'^([A-Za-z_]\w*)\s+equ\s+(\S+)\s*(;.*)?$',ln)
        if m: equs[m[1]]=m[2]; eqc[m[1]]=(m[3] or '').strip('; '); heads=[]; continue
        if re.match(r'^\s+(org|end)\b',ln): heads=[]; continue
        m=re.match(r'^([A-Za-z_]\w*):\s*(;.*)?$',ln)
        if m: labels.append(m[1]); heads.append(('L',m[1])); continue
        if ln.startswith(';'): heads.append(('C',ln)); continue
        if re.match(r'^\s+;',ln): heads.append(('C',ln)); continue
        if not ln.strip(): heads.append(('B','')); continue
        i=Ins(); body,_,cm=ln.partition(';')
        i.raw=body.strip(); m=re.match(r'\s*([0-9A-F]{4})(?:\s+(.*))?$',cm)
        if m: i.addr=int(m[1],16); i.cmt=(m[2] or '').strip()
        else: i.cmt=cm.strip()
        p=i.raw.split(None,1); i.op=p[0]; ar=split(p[1]) if len(p)>1 else []
        if i.op in('db','dw','ds'): i.kind='d'; i.a1=ar
        else: i.a1=ar[0] if ar else None; i.a2=ar[1] if len(ar)>1 else None
        i.labels=labels; i.heads=heads; labels=[];heads=[]; items.append(i)
    return items,equs,eqc
def rsrc(o):  # 피연산자를 읽을 때 쓰는 자원
    if o is None: return set()
    if o in PAIR: return set(PAIR[o])
    if o in('a','b','c','d','e','h','l'): return {o}
    if o=='(hl)': return {'h','l'}
    if o=='(bc)': return {'b','c'}
    if o=='(de)': return {'d','e'}
    if o.startswith('(ix'): return {'ix'}
    if o.startswith('(iy'): return {'iy'}
    return set()
def wdst(o):
    if o in PAIR: return set(PAIR[o]),set()
    if o in('a','b','c','d','e','h','l'): return {o},set()
    return set(),rsrc(o)
Z={'z_','s_'}
def usedef(i):
    op,a,b=i.op,i.a1,i.a2; U=set();D=set()
    if op=='ld': D,U=wdst(a); U=U|rsrc(b)
    elif op in('add','adc','sub','sbc','and','or','xor','cp'):
        if op in('sub','and','or','xor','cp'): src=b if b is not None else a; dst='a'
        else: dst,src=a,b
        U=rsrc(src)|(rsrc(dst))
        if op in('adc','sbc'): U|={'c_'}
        D=({'c_'}|Z) if dst=='a' or op!='add' else {'c_'}
        if op!='cp': D|=set(PAIR.get(dst,(dst,)))
        if op=='xor' and src=='a': U=set()
        if op=='sub' and src=='a': U=set()
    elif op in('inc','dec'):
        if a in PAIR: U=D=set(PAIR[a])
        else:
            U=rsrc(a); D=set(Z)|(wdst(a)[0])
    elif op in('rlca','rrca'): U={'a'};D={'a','c_'}
    elif op in('rla','rra'): U={'a','c_'};D={'a','c_'}
    elif op in('rlc','rrc','sla','sra','srl'): U=rsrc(a);D=wdst(a)[0]|Z|{'c_'}
    elif op in('rl','rr'): U=rsrc(a)|{'c_'};D=wdst(a)[0]|Z|{'c_'}
    elif op=='bit': U=rsrc(b);D=set(Z)
    elif op in('set','res'): U=rsrc(b);D=wdst(b)[0]
    elif op=='push':
        U=set(PAIR[a]) if a!='af' else {'a'}|FL
    elif op=='pop': D=set(PAIR[a]) if a!='af' else {'a'}|FL
    elif op=='ex':
        if a=='de': U=D={'d','e','h','l'}
        else: U=D={'a'}|FL; U=U-FL   # ex af,af': 플래그는 이 게임에서 뒤에 쓰이지 않는다(검사함)
    elif op=='exx': U=D={'b','c','d','e','h','l'}
    elif op in('ldi',): U={'h','l','d','e','b','c'};D={'h','l','d','e','b','c'}
    elif op in('ldir','lddr'): U=D={'h','l','d','e','b','c'}
    elif op=='djnz': U={'b'};D={'b'}
    elif op=='neg': U={'a'};D={'a','c_'}|Z
    elif op=='cpl': U=D={'a'}
    elif op=='scf': D={'c_'}
    elif op=='ccf': U=D={'c_'}
    elif op in('nop','di','ei','im'): pass
    elif op in('jp','jr','call','ret'):
        c=a if (a in CC and (op=='ret' or b is not None)) else None
        if c in('z','nz'): U={'z_'}
        elif c in('c','nc'): U={'c_'}
        elif c in('p','m'): U={'s_'}
        t=b if c else a
        if op=='jp' and t in('(hl)','(ix)','(iy)'): U|=rsrc(t)
    elif op=='native': pass
    else: raise Exception('usedef? '+i.raw)
    i.use,i.df=U,D
def cond(i):
    if i.op=='ret': return i.a1
    if i.op in('jp','jr','call') and i.a2 is not None: return i.a1
    return None
def target(i): return i.a2 if i.a2 is not None else i.a1
