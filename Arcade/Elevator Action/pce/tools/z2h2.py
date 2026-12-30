#!/usr/bin/env python3
# 변환기 2부: 고쳐 쓰기 적용, 흐름 분석, 코드 만들기
import re,sys,os,json,collections
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from z2h import *

def load_over(path):
    out=[];cur=None
    for ln in open(path,encoding='utf8').read().split('\n'):
        if re.match(r'@(del|sub|z80|native|pre|extra)\b',ln):
            p=ln.split(';')[0].split(); cur=dict(kind=p[0][1:],opts={},text=[]); 
            for x in p[1:]:
                m=re.fullmatch(r'([0-9A-F]{4})-([0-9A-F]{4})',x)
                if m: cur['lo'],cur['hi']=int(m[1],16),int(m[2],16)
                else: k,_,v=x.partition('='); cur['opts'][k]=v
            out.append(cur)
        elif ln.startswith('#') : continue
        elif cur is not None: cur['text'].append(ln)
    return out
def z80text(lines):
    open('/tmp/_z.asm','w',encoding='utf8').write('\n'.join(lines)); it,_,_=parse('/tmp/_z.asm'); return it
def apply_over(items,ov):
    for o in ov:
        if o['kind']=='extra': items+=z80text(o['text']); continue
        if o['kind']=='sub':     # 한 주소의 피연산자 고치기: @sub 006B-006B  새 명령
            pass
        k=[n for n,i in enumerate(items) if i.addr is not None and o['lo']<=i.addr<=o['hi']]
        if not k: raise Exception('고칠 자리가 없음 %04X'%o['lo'])
        a,b=k[0],k[-1]; assert k==list(range(a,b+1)),hex(o['lo'])
        old=items[a:b+1]; labs=[];heads=[]
        for i in old[:1]: labs+=i.labels;heads+=i.heads
        inner=[l for i in old[1:] for l in i.labels]
        if o['kind']=='del': new=[]
        elif o['kind']=='z80': new=z80text(o['text'])
        elif o['kind']=='native':
            n=Ins(); n.op='native'; n.kind='n'; n.text=[t for t in o['text'] if t.strip()]; n.addr=old[0].addr
            n.use={ {'c':'c_','z':'z_','s':'s_'}.get(x[1:],x) if x.startswith('%') else x for x in o['opts'].get('use','').split(',') if x}
            n.df ={ {'c':'c_','z':'z_','s':'s_'}.get(x[1:],x) if x.startswith('%') else x for x in o['opts'].get('def','').split(',') if x}
            n.jt=o['opts'].get('flow','next'); n.raw='%04X~%04X'%(o['lo'],o['hi'])
            new=[n]
        elif o['kind']=='sub': new=z80text(o['text']); new[0].cmt=new[0].cmt or old[0].cmt
        if new:
            new[0].labels=labs+new[0].labels; new[0].heads=heads+new[0].heads
            if new[0].addr is None: new[0].addr=old[0].addr
        else:
            pass   # 지운 코드의 라벨은 버린다
        items[a:b+1]=new
    return items

def analyze(items,jts):
    lab={}
    for n,i in enumerate(items):
        i.idx=n
        for l in i.labels: lab[l]=n
    N=len(items)
    for i in items:
        if i.kind=='d': continue
        if i.op!='native': usedef(i)
    miss=set()
    def T(l):
        if l not in lab:
            if not str(l).startswith("hal_"): miss.add(l)
            return None
        return lab[l]
    callers=collections.defaultdict(list)
    for n,i in enumerate(items):
        i.succ=[]; nx=n+1 if n+1<N and items[n+1].kind!='d' else None
        if i.kind=='d': continue
        if i.op=='native':
            if i.jt=='next': i.succ=[nx]
            elif i.jt.startswith('jmp:'): i.succ=[T(x) for x in i.jt[4:].split('+')]
            i.live=set(); continue
        c=cond(i)
        if i.op in('jp','jr'):
            t=target(i)
            if t in('(hl)','(ix)','(iy)'): i.succ=[T(x) for x in jts[i.addr]]
            else: i.succ=[T(t)]+([nx] if c else [])
        elif i.op=='djnz': i.succ=[T(i.a1),nx]
        elif i.op=='ret': i.succ=[nx] if c else []
        elif i.op=='call': i.succ=[nx]; callers[T(target(i))].append(n)
        else: i.succ=[nx]
        if None in i.succ: i.succ=[x for x in i.succ if x is not None]
    if miss: print('모르는 라벨:',sorted(miss)); 
    # 함수별 ret 모으기
    rets=collections.defaultdict(set)   # ret 명령 -> 부르는 자리들
    entries=[e for e in callers if e is not None]
    body={}
    for e in entries:
        st=[e];seen=set()
        while st:
            x=st.pop()
            if x in seen: continue
            seen.add(x); st+=items[x].succ
        body[e]=seen
        for x in seen:
            if items[x].op=='ret' or (items[x].op=='native' and items[x].jt=='ret'): rets[x]|=set(callers[e])
    # 투과 분석: 함수가 자원을 안 건드리고 지나가는 길이 있는가
    transp={e:set() for e in entries}; transp[None]=set(ALL)-FL
    pred=collections.defaultdict(list)
    for n,i in enumerate(items):
        for s in i.succ: pred[s].append(n)
    ch=True
    tin=[set() for _ in items]
    while ch:
        ch=False
        for n in range(N-1,-1,-1):
            i=items[n]
            if i.kind=='d': continue
            o=set()
            for s in i.succ: o|=tin[s]
            if i.op=='ret' or (i.op=='native' and i.jt=='ret'): o=set(ALL)
            if i.op=='call': 
                e=T(target(i)); o2=o&transp.get(e,set())
                if cond(i): o2|=o
                o=o2
            else: o=o-i.df
            if o-tin[n]: tin[n]|=o; ch=True
        for e in entries:
            if tin[e]-transp[e]: transp[e]|=tin[e]; ch=True
    lin=[set() for _ in items]; lout=[set() for _ in items]
    ch=True
    while ch:
        ch=False
        for n in range(N-1,-1,-1):
            i=items[n]
            if i.kind=='d': continue
            o=set()
            for s in i.succ: o|=lin[s]
            if i.op=='ret' or (i.op=='native' and i.jt=='ret'):
                for c in rets.get(n,()): o|=lout_after(items,c,lin)
            if o-lout[n]: lout[n]|=o; ch=True
            o=lout[n]
            if i.op=='call':
                e=T(target(i)); x=(lin[e] if e is not None else set())|(o&transp.get(e,set()))
                if cond(i): x|=o
                x=x|i.use
            else: x=(o-i.df)|i.use
            if x-lin[n]: lin[n]|=x; ch=True
    for n,i in enumerate(items): i.live=lout[n]
    return lab,lin
def lout_after(items,c,lin):
    o=set()
    for s in items[c].succ: o|=lin[s]
    return o

class Gen:
    def __init__(s,items,lab,lin,long_=set(),far=None):
        s.it=items;s.lab=lab;s.lin=lin;s.out=[];s.long=long_;s.warn=[];s.far=far or {}
        s.pol='+';s.zn=False;s.y=None;s.L=set();s.nb=0;s.err=[]
    def e(s,t): s.cur.append(t)
    def norm(s,want='+'):
        if s.pol!=want:
            s.nb+=1; n='i%d'%s.nb
            s.cur+=['bcc @%s'%n,'clc','bra @%sb'%n,'@%s:'%n,'sec','@%sb:'%n]; s.pol=want
    def ea(s,o):   # 메모리 피연산자
        if o=='(hl)': return '(zL)'
        if o=='(de)': return '(zE)'
        if o=='(bc)': return '(zC)'
        m=re.fullmatch(r'\((i[xy])(.*)\)',o)
        if m:
            z='zIX' if m[1]=='ix' else 'zIY'; d=m[2]
            if d in('','+0'): return '(%s)'%z
            d=d[1:] if d[0]=='+' else d
            if d.startswith('-'): raise Exception('음수 오프셋 '+o)
            d=cvt(d)
            if s.y!=d: s.e('ldy #%s'%d); s.y=d
            return '(%s),y'%z
        m=re.fullmatch(r'\((.*)\)',o)
        return cvt(m[1])
    def ismem(s,o): return o.startswith('(')
    def isabs(s,o): return o.startswith('(') and o not in('(hl)','(de)','(bc)') and not re.match(r'\(i[xy]',o)
    def zr(s,r): return 'z'+r.upper()
    def opnd(s,o):   # ALU 피연산자
        if o in 'bcdehl' and len(o)==1: return s.zr(o)
        if s.ismem(o): return s.ea(o)
        return '#'+(cvt(o))
    def adead(s): return 'a' not in s.L
    def withA(s,f):  # A 를 깨는 조각을 A 를 지키며
        if s.adead(): f(); s.zn=False
        else: s.e('sax'); f(); s.e('sax'); s.zn=False
    def z80(s,i):
        op,a,b=i.op,i.a1,i.a2; L=s.L; e=s.e
        fl=L&FL
        if op=='nop' or op=='im': return
        if op=='di': e('sei'); return
        if op=='ei': e('cli'); return
        if op=='ld':
            if a=='a':
                if b=='a': return
                if num(b)==0: e('cla'); s.zn=False; return
                e('lda '+s.opnd(b)); s.zn=True; return
            if a in PAIR:
                lo,hi=('z'+a.upper(),'z'+a.upper()+'+1') if a in('ix','iy') else ('z'+a[1].upper(),'z'+a[0].upper())
                s.zn=False
                if s.ismem(b): x=cvt(b[1:-1]); e('ldx %s'%x);e('stx %s'%lo);e('ldx %s+1'%x);e('stx %s'%hi); return
                if b in PAIR: raise Exception(i.raw)
                n=num(b); x=cvt(b)
                if n is not None:
                    for v,r in((n&255,lo),(n>>8,hi)):
                        if v==0: e('stz '+r)
                        else: e('ldx #$%02X'%v); e('stx '+r)
                else: e('ldx #<(%s)'%x);e('stx '+lo);e('ldx #>(%s)'%x);e('stx '+hi)
                return
            if s.ismem(a):
                if a=='(SND_CMD)': e('jsr hal_snd_cmd'); s.zn=False; s.y=None; return   # 사운드 CPU 로 보내던 명령(A 는 그대로 남는다)
                if b=='a': e('sta '+s.ea(a)); return
                if b in PAIR:
                    x=cvt(a[1:-1]); lo,hi=('z'+b.upper(),'z'+b.upper()+'+1') if b in('ix','iy') else ('z'+b[1].upper(),'z'+b[0].upper())
                    e('ldx '+lo);e('stx '+x);e('ldx '+hi);e('stx %s+1'%x); s.zn=False; return
                if s.isabs(a) and num(b)==0: e('stz '+s.ea(a)); return
                def f():
                    if num(b)==0: ea=s.ea(a); e('cla'); e('sta '+ea)
                    else: ea=s.ea(a); e('lda '+s.opnd(b)); e('sta '+ea)
                s.withA(f); return
            r=s.zr(a)
            if b=='a': e('sta '+r); return
            if s.ismem(b):
                if s.isabs(b): e('ldx '+s.ea(b)); e('stx '+r); s.zn=False; return
                def f(): e('lda '+s.ea(b)); e('sta '+r)
                s.withA(f); return
            if num(b)==0: e('stz '+r); return
            e('ldx '+s.opnd(b)); e('stx '+r); s.zn=False; return
        if op in('add','adc','sub','sbc','and','or','xor','cp'):
            if op in('sub','and','or','xor','cp') and b is None: src,dst=a,'a'
            else: dst,src=a,b
            if dst=='a':
                zn=L&Z; c='c_' in L
                if op in('and','or','xor'):
                    if src=='a':
                        if op=='xor':
                            if zn: e('lda #0'); s.zn=True
                            else: e('cla'); s.zn=False
                        elif zn and not s.zn: e('ora #0'); s.zn=True
                    else: e({'and':'and ','or':'ora ','xor':'eor '}[op]+s.opnd(src)); s.zn=True
                    if c: e('clc'); s.pol='+'
                    return
                if op=='add':
                    if src=='a': e('asl a')
                    elif num(src)==1 and not c: e('inc a')
                    else: o=s.opnd(src); e('clc'); e('adc '+o)
                    s.pol='+'; s.zn=True; return
                if op=='adc': 
                    s.norm('+')
                    if src=='a': e('rol a')
                    else: e('adc '+s.opnd(src))
                    s.zn=True; return
                if op=='sub':
                    if src=='a': e('lda #0'); s.zn=True; e('sec'); s.pol='-'; return
                    if num(src)==1 and not c: e('dec a'); s.zn=True; return
                    o=s.opnd(src); e('sec'); e('sbc '+o); s.pol='-'; s.zn=True; return
                if op=='sbc':
                    if src=='a': raise Exception('sbc a,a')
                    s.norm('-'); e('sbc '+s.opnd(src)); s.zn=True; return
                if op=='cp':
                    if num(src)==0 and not c:
                        if not s.zn: e('ora #0'); s.zn=True
                        return
                    if src=='a': raise Exception('cp a')
                    e('cmp '+s.opnd(src)); s.pol='-'; s.zn=False; return
            # 16비트
            d=('z'+dst.upper(),'z'+dst.upper()+'+1') if dst in('ix','iy') else ('zL','zH')
            r=('z'+src.upper(),'z'+src.upper()+'+1') if src in('ix','iy') else ('z'+src[1].upper(),'z'+src[0].upper())
            if op=='add':
                if dst==src: e('asl '+d[0]); e('rol '+d[1]); s.pol='+'; s.zn=False; return
                def f(): e('clc');e('lda '+d[0]);e('adc '+r[0]);e('sta '+d[0]);e('lda '+d[1]);e('adc '+r[1]);e('sta '+d[1])
                s.withA(f); s.pol='+'; return
            if op=='sbc':
                s.norm('-')
                def f():
                    e('lda '+d[0]);e('sbc '+r[0]);e('sta '+d[0]);e('lda '+d[1]);e('sbc '+r[1]);e('sta '+d[1])
                    if 'z_' in L:
                        if 's_' in L: s.err.append('%04X sbc hl: Z 와 S 가 모두 필요'%(i.addr or 0))
                        e('ora '+d[0])
                s.withA(f); s.pol='-'; return
            raise Exception(i.raw)
        if op in('inc','dec'):
            if a in PAIR:
                lo,hi=('z'+a.upper(),'z'+a.upper()+'+1') if a in('ix','iy') else ('z'+a[1].upper(),'z'+a[0].upper())
                s.nb+=1; n='@w%d'%s.nb; s.zn=False
                if op=='inc': e('inc '+lo);e('bne '+n);e('inc '+hi);e(n+':')
                else: e('ldx '+lo);e('bne '+n);e('dec '+hi);e(n+':');e('dec '+lo)
                return
            if a=='a': e(op+' a'); s.zn=True; return
            if s.ismem(a):
                if s.isabs(a): e(op+' '+s.ea(a)); s.zn=False; return
                def f(): x=s.ea(a); e('lda '+x); e(op+' a'); e('sta '+x)
                s.withA(f); return
            e(op+' '+s.zr(a)); s.zn=False; return
        if op=='rla': s.norm('+'); e('rol a'); s.zn=True; return
        if op=='rra': s.norm('+'); e('ror a'); s.zn=True; return
        if op=='rlca': e('cmp #$80'); e('rol a'); s.pol='+'; s.zn=True; return
        if op=='rrca':
            s.nb+=1; e('lsr a'); e('bcc @r%d'%s.nb); e('ora #$80'); e('@r%d:'%s.nb); s.pol='+'; s.zn=False; return
        if op in('rl','rr','sla','srl'):
            if op in('rl','rr'): s.norm('+')
            m={'rl':'rol','rr':'ror','sla':'asl','srl':'lsr'}[op]
            if a=='a': e(m+' a'); s.zn=True
            elif s.ismem(a): raise Exception(i.raw)
            else: e(m+' '+s.zr(a)); s.zn=False
            s.pol='+'; return
        if op in('sra','rlc','rrc'):
            def f():
                if a!='a': e('lda '+s.opnd(a))
                if op=='sra': e('cmp #$80'); e('ror a')
                elif op=='rlc': e('cmp #$80'); e('rol a')
                else: s.nb+=1; e('lsr a'); e('bcc @r%d'%s.nb); e('ora #$80'); e('@r%d:'%s.nb)
                if op=='rrc' and L&Z: s.err.append('rrc 플래그')
                if a!='a': e('sta '+s.opnd(a))
            if a=='a': f(); s.zn=(op!='rrc')
            else: s.withA(f)
            s.pol='+'; return
        if op=='bit':
            m='#$%02X'%(1<<int(a))
            if 's_' in L: s.err.append('%04X bit: S 가 필요'%(i.addr or 0))
            if b=='a': e('bit '+m)
            elif s.ismem(b):
                if s.isabs(b): e('tst %s, %s'%(m,s.ea(b)))
                else:
                    def f(): e('lda '+s.ea(b)); e('and '+m)
                    s.withA(f)
            else: e('tst %s, <%s'%(m,s.zr(b)))
            s.zn=False; return
        if op in('set','res'):
            n=int(a); mk='$%02X'%((1<<n) if op=='set' else 255^(1<<n)); o='ora #' if op=='set' else 'and #'
            if b=='a': e(o+mk); s.zn=True; return
            if s.ismem(b):
                def f(): x=s.ea(b); e('lda '+x); e(o+mk); e('sta '+x)
                s.withA(f); return
            e('%s%d %s'%('smb' if op=='set' else 'rmb',n,s.zr(b))); return
        if op=='push':
            s.stk=True
            if a=='af':
                if L&FL and False: pass
                s.norm('+') ; e('php'); e('pha'); return
            lo,hi=('z'+a.upper(),'z'+a.upper()+'+1') if a in('ix','iy') else ('z'+a[1].upper(),'z'+a[0].upper())
            e('ldx '+hi);e('phx');e('ldx '+lo);e('phx'); s.zn=False; return
        if op=='pop':
            s.stk=True
            if a=='af': e('pla'); e('plp'); s.pol='+'; s.zn=False; return
            lo,hi=('z'+a.upper(),'z'+a.upper()+'+1') if a in('ix','iy') else ('z'+a[1].upper(),'z'+a[0].upper())
            e('plx');e('stx '+lo);e('plx');e('stx '+hi); s.zn=False; return
        if op=='ex':
            if a=='de': e('ldx zL');e('ldy zE');e('stx zE');e('sty zL');e('ldx zH');e('ldy zD');e('stx zD');e('sty zH'); s.y=None; s.zn=False; return
            if a=='af':
                if L&FL: s.err.append('%04X ex af 플래그'%i.addr)
                e('ldx zA2');e('sta zA2');e('sxa' if False else 'txa'); s.zn=False; return
            raise Exception(i.raw)
        if op=='exx': e('jsr rt_exx'); s.y=None; s.zn=False; return
        if op in('ldir','lddr'): 
            def f(): e('jsr rt_'+op)
            if s.adead(): f()
            else: e('pha'); f(); e('pla')
            s.y=None; s.zn=False; return
        if op=='neg': e('eor #$FF'); e('clc'); e('adc #1'); s.pol='-'; s.zn=True; return
        if op=='cpl': e('eor #$FF'); s.zn=True; return
        if op=='scf': e('sec'); s.pol='+'; return
        if op=='ccf': s.pol='-' if s.pol=='+' else '+'; return
        raise Exception('gen? '+i.raw)
    def ldis(s,i,k):  # ldi 를 k 개 이어서
        bc='c' in s.L or 'b' in s.L; e=s.e
        a=not s.adead()
        if a: e('pha')
        if k<=3:
            for j in range(k):
                if j==0: e('lda (zL)');e('sta (zE)')
                else: e('ldy #%d'%j);e('lda (zL),y');e('sta (zE),y')
        else:
            s.nb+=1; e('cly');e('@l%d:'%s.nb);e('lda (zL),y');e('sta (zE),y');e('iny');e('cpy #%d'%k);e('bne @l%d'%s.nb)
        for lo,hi in(('zL','zH'),('zE','zD')):
            e('clc');e('lda '+lo);e('adc #%d'%k);e('sta '+lo); s.nb+=1; e('bcc @k%d'%s.nb);e('inc '+hi);e('@k%d:'%s.nb)
        if bc: e('sec');e('lda zC');e('sbc #%d'%k);e('sta zC'); s.nb+=1; e('bcs @k%d'%s.nb);e('dec zB');e('@k%d:'%s.nb)
        if a: e('pla')
        s.y=None;s.zn=False
CLOBZN=re.compile(r'^(lda|ldx|ldy|and|ora|eor|adc|sbc|asl|lsr|rol|ror|inc|dec|inx|iny|dex|dey|cmp|cpx|cpy|bit|tst|pl[axy]|t[axys][axys]|jsr|cly_)\b')
CLOBC=re.compile(r'^(adc|sbc|asl|lsr|rol|ror|cmp|cpx|cpy|clc|sec|jsr)\b')
class Cm(str):      # 주석. 배포용 소스를 만드는 mksrc.py 가 명령의 정보를 꺼내 쓴다
    ins=None; first=False; pol='+'
def fold(out):      # clc 다음의 캐리 뒤집기는 sec 하나면 된다
    r=[]; k=0
    while k<len(out):
        t=[x[1] for x in out[k:k+7]]
        if len(t)==7 and t[0]=='clc' and t[1].startswith('bcc @i') and t[2]=='clc' and t[3].startswith('bra @i') and t[5]=='sec':
            r.append(('I','sec',out[k][2])); k+=7; continue
        r.append(out[k]); k+=1
    return r
def generate(items,lab,lin,long_,seg):
    g=Gen(items,lab,lin,long_); N=len(items); out=[]; targets=set()
    for i in items:
        if i.kind=='z' and i.op in('jp','jr','call','djnz'):
            t=target(i) if i.op!='djnz' else i.a1
            targets.add(t)
    n=0; bid=0
    def put(k,t,c=''): out.append((k,t,c))
    skip=0; prevseg=None
    def dcm(i):
        c=Cm(i.cmt); c.ins=i; c.first=True; return c
    entry_unknown=True
    while n<N:
        i=items[n]
        sg=seg(i)
        if sg!=prevseg: put('S',sg); prevseg=sg
        for k,t in i.heads:
            put(k,t)
        # 라벨에서는 상태를 표준으로
        lb=[l for l in i.labels]
        for l in lb:
            if ('L',l) not in i.heads: put('L',l)
        if lb: g.pol='+'; g.zn=False; g.y=None
        g.L=i.live; g.cur=[]; g.pol0=g.pol
        if i.kind=='d':
            if i.op=='db':
                its=[]
                for x in i.a1: its.append(cvt(x))
                put('I','.byte '+','.join(its),dcm(i))
            elif i.op=='dw': put('I','.word '+','.join(cvt(x) for x in i.a1),dcm(i))
            n+=1; continue
        def flush(cm=None):
            first=True
            def mk(x,f):
                x=Cm(x); x.ins=i; x.first=f; x.pol=g.pol0; return x
            for t in g.cur:
                if t.endswith(':'): put('T',t)
                else: put('I',t,mk((cm if cm is not None else (i.raw+('  '+i.cmt if i.cmt else ''))) if first else '',first)); first=False
            if first: put('N','',mk(cm if cm is not None else (i.raw+('  '+i.cmt if i.cmt else '')),True))
            g.cur=[]
        nextlab=(n+1<N and items[n+1].labels)
        if i.op=='native':
            for k,t in enumerate(i.text):
                c=Cm(''); c.ins=i; c.first=k==0; put('R',t,c)
            g.pol='+';g.zn=False;g.y=None; n+=1; continue
        if i.op in('jp','jr','djnz','call','ret'):
            c=cond(i); t=target(i) if i.op!='djnz' else i.a1; L=i.live
            if i.op=='djnz':
                need=(lin[lab[t]]|L)&FL
                if need&Z: g.err.append('%04X djnz 에서 Z/S 가 필요 %s'%(i.addr or 0,need))
                if 'c_' in lin[lab[t]]: g.norm('+')
                g.e('dec zB'); g.zn=False; g.cur.append(('BR','bne','beq',t))
            elif i.op=='ret':
                if 'c_' in L: g.norm('+')
                if c is None: g.e('rts')
                else:
                    # 조건이 맞으면 돌아간다
                    inv={'z':'bne','nz':'beq','p':'bmi','m':'bpl'}
                    if c in('c','nc'): b=('bcc' if (c=='c')==(g.pol=='+') else 'bcs')
                    else: b=inv[c]
                    g.nb+=1; g.e('%s @n%d'%(b,g.nb)); g.e('rts'); g.e('@n%d:'%g.nb)
            else:
                tl=lab.get(t)
                if i.op=='call':
                    if ('c_' in lin[tl] if tl is not None else False) or ('c_' in L): g.norm('+')
                elif tl is not None and 'c_' in lin[tl]: g.norm('+')
                brs={'z':('beq','bne'),'nz':('bne','beq'),'m':('bmi','bpl'),'p':('bpl','bmi')}
                if c in('c','nc'):
                    x=('bcs','bcc'); 
                    if (c=='c')!=(g.pol=='+'): x=x[::-1]
                elif c: x=brs[c]
                if i.op=='call':
                    if c: g.nb+=1; g.e('%s @n%d'%(x[1],g.nb))
                    g.e('jsr '+t)
                    if c: g.e('@n%d:'%g.nb)
                    g.pol='+';g.zn=False;g.y=None
                else:
                    if t in('(hl)','(ix)','(iy)'): g.e({'(hl)':'jmp ($2000+zL)','(ix)':'jmp ($2000+zIX)','(iy)':'jmp ($2000+zIY)'}[t])
                    elif c: g.cur.append(('BR',x[0],x[1],t))
                    else: g.cur.append(('JMP',t))
            # 분기 확정
            cur=[]
            for q in g.cur:
                if isinstance(q,tuple):
                    if q[0]=='BR':
                        if (i.idx) in long_:
                            g.nb+=1; cur+=['%s @f%d'%(q[2],g.nb),'jmp '+q[3],'@f%d:'%g.nb]
                        else: cur+=['%s %s ;#%d'%(q[1],q[3],i.idx)]
                    else:
                        if i.idx in long_: cur+=['jmp '+q[1]]
                        else: cur+=['bra %s ;#%d'%(q[1],i.idx)]
                else: cur.append(q)
            g.cur=cur; flush(); n+=1; continue
        # ldi 묶음
        if i.op=='ldi':
            k=1
            while n+k<N and items[n+k].op=='ldi' and not items[n+k].labels: k+=1
            g.L=items[n+k-1].live
            if g.L&FL: g.err.append('%04X ldi 플래그'%i.addr)
            g.ldis(i,k); flush('ldi x %d'%k+('  '+i.cmt if i.cmt else '')); n+=k; continue
        pol0=g.pol; keep=(i.live&FL)-i.df
        g.stk=False
        if i.op=='push' and i.a1=='af' : pass
        g.z80(i)
        if keep and g.cur:
            zn=any(CLOBZN.match(t) for t in g.cur); cc=any(CLOBC.match(t) for t in g.cur)
            if (keep&Z and zn) or ('c_' in keep and cc):
                if i.df&FL&i.live: g.err.append('%04X %s: 일부 플래그만 바꿈 live=%s'%(i.addr or 0,i.raw,i.live&FL))
                if g.stk:
                    # 스택을 쓰는 명령: 플래그를 제로 페이지에 맡긴다
                    g.cur=['php','ply','sty zFT']+g.cur+['ldy zFT','phy','plp']; g.y=None
                else: g.cur=['php']+g.cur+['plp']
                g.pol=pol0; g.zn=False
        elif keep: pass
        # 다음 명령이 라벨이면 표준 상태로 맞춘다
        flush()
        n+=1
        if nextlab and 'c_' in lin[n] and g.pol!='+':
            g.cur=[]; g.norm('+'); 
            for t in g.cur: put('T' if t.endswith(':') else 'I',t)
            g.cur=[]
    return fold(out),g.err
