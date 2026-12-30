#!/usr/bin/env python3
# 본체 소스를 변환해 gen/main.s 와 gen/equ.inc 를 만든다. 긴 분기는 조립 오류를 보고 되풀이해 고친다.
import sys,os,re,json,pickle
R=os.path.dirname(os.path.dirname(os.path.abspath(__file__))); sys.path.insert(0,R+'/tools')
import z2h, z2h2
from z2h import *
from z2h2 import *
SRC=os.environ['EA_SRC']
def cvt2(e):
    return re.sub(r'\b([01]{8})b\b',r'%\1',cvt(e))
z2h.cvt=z2h2.cvt=cvt2
_cv=cvt
def main_conv(long_):
    items,equs,eqc=parse(SRC+'/elevator_main.asm')
    ov=load_over(R+'/src/overrides.txt')
    # @del 과 @pre 는 여기서 따로 다룬다
    for o in ov:
        if o['kind'] in('del','pre'):
            k=[n for n,i in enumerate(items) if i.addr is not None and o['lo']<=i.addr<=o['hi']]
            assert k and k==list(range(k[0],k[-1]+1)),hex(o['lo'])
            a,b=k[0],k[-1]
            if o['kind']=='del':
                labs=items[a].labels
                if b+1<len(items): items[b+1].labels=labs+items[b+1].labels
                items[a:b+1]=[]
            else:
                n=Ins(); n.op='native'; n.kind='n'; n.jt='next'; n.addr=items[a].addr; n.text=[t for t in o['text'] if t.strip()]
                n.labels=items[a].labels; n.heads=items[a].heads; items[a].labels=[]; items[a].heads=[]
                items.insert(a,n)
        else: apply_over(items,[o])
    items=[i for i in items if not(i.kind=='z' and i.op=='nop' and not i.labels and not i.heads)]
    J=lambda pre,k,st=3: None
    # 그림표의 빈칸에 숨어 있던 코드는 길이가 달라지므로 표 밖(618A 앞)으로 옮기고 빈칸은 0 으로 채운다
    for lo,hi in((0x6352,0x635b),(0x63d2,0x63db)):
        k=[n for n,i in enumerate(items) if i.addr is not None and lo<=i.addr<=hi]
        mv=items[k[0]:k[-1]+1]; f=Ins(); f.kind='d'; f.op='db'; f.addr=lo; f.a1=['00h']*12; f.raw='db 0'; f.cmt='[달라진 곳] 숨은 코드가 있던 빈칸. 그림 번호가 밀리지 않게 0 으로 채운다'
        items[k[0]:k[-1]+1]=[f]
        t=[n for n,i in enumerate(items) if i.addr==0x618a][0]; items[t:t]=mv
    # 음표 줄 안에 숫자로 적힌 떨림 표의 주소(6F84h)를 이름표로 바꾼다
    a=[n for n,i in enumerate(items) if 'mus_6C10' in i.labels][0]; b=[n for n,i in enumerate(items) if 'env_6F84' in i.labels][0]
    seq=[(i,k) for i in items[a:b] if i.kind=='d' and i.op=='db' for k in range(len(i.a1))]; cnt=0
    for (i,k),(j,l) in zip(seq,seq[1:]):
        if num(i.a1[k])==0x84 and num(j.a1[l])==0x6f: i.a1[k]='<(env_6F84)'; j.a1[l]='>(env_6F84)'; cnt+=1
    print('떨림 표 주소',cnt)
    lab={l:n for n,i in enumerate(items) for l in i.labels}
    def table_jp(l,cnt):
        n=lab[l]; r=[]
        for k in range(cnt):
            nm='T_%s_%d'%(l,k); items[n+k].labels.append(nm) if nm not in items[n+k].labels else None; r.append(nm)
        return r
    def table_dw(l):
        n=lab[l]; r=[]
        while items[n].kind=='d' and items[n].op=='dw':
            r+=items[n].a1; n+=1
            if n<len(items) and items[n].labels: break
        return r
    jts={0x6f:table_jp('ai_act_jump',8),0xbbe:table_jp('ai_jump',6),0x11ce:table_jp('irq_jump',10),0x66dd:table_dw('tbl_snd_item'),0x6986:table_dw('tbl_fx')}
    lab,lin=analyze(items,jts)
    return items,equs,eqc,lab,lin
def reloc(v):
    if 0x8000<=v<0x8800: return v-0x8000+0x3800
    if 0xc000<=v<0xd400: return v-0xc000+0x2000
    return None
def emit(out,path,far):
    f=open(path,'w',encoding='utf8'); ln=[1]
    def w(x): f.write(x); ln[0]+=x.count('\n')
    w('; 이 파일은 tools/conv.py 가 만든다. 직접 고치지 말고 src/overrides.txt 나 변환기를 고칠 것\n.setcpu "huc6280"\n.include "../src/pce.inc"\n.include "equ.inc"\n.include "../src/zp.inc"\n.include "../src/hal.inc"\n.include "far.inc"\n\n')
    for k,t,c in out:
        if k=='S': w('\n.segment "%s"\n'%t)
        elif k=='C': w(t+'\n')
        elif k=='B': w('\n')
        elif k=='L': w((('.export %s\n'%t) if not t.startswith(('L_','T_')) else '')+t+':\n')
        elif k=='T': w(t+'\n')
        elif k=='R': w(t+'\n')
        elif k=='N': 
            if c: w('        %-32s; %s\n'%('',c))
        elif k=='I':
            tag=''
            m=re.match(r'(.*) ;#(\d+)$',t)
            if m: t,tag=m[1],m[2]
            if tag: BR[ln[0]]=int(tag)
            w(('        %-32s'%t+('; '+c if c else '')).rstrip()+'\n')
    f.close()
BR={}
def dump(out,path,equs,eqc):      # 배포용 소스를 만드는 mksrc.py 에 넘길 정보
    r=[]
    for k,t,c in out:
        i=getattr(c,'ins',None)
        r.append((k,t,None if i is None else dict(addr=i.addr,op=i.op,a1=i.a1,a2=i.a2,cmt=i.cmt,raw=i.raw,first=c.first,pol=c.pol,kind=i.kind)))
    pickle.dump(dict(out=r,equs=dict(equs),eqc=dict(eqc)),open(path,'wb'))
def write_equ(equs,eqc):
    with open(R+'/gen/equ.inc','w',encoding='utf8') as f:
        f.write('; tools/conv.py 가 만든다. 원본의 이름표를 PC엔진의 램 자리로 옮긴 것\n;   작업 램 8000h~87FFh -> 3800h, 화면 메모리 C400h~D3FFh -> 2400h\n')
        for k,v in equs.items():
            if k in('ram_smoke_tile','ram_smoke_grow','ram_press_prone','ram_press_crouch','CHRAM','VRAM_BASE'): continue
            n=num(v)
            if n is None: f.write('%-18s = %s\n'%(k,cvt(v))); continue
            r=reloc(n)
            if r is not None: n=r
            elif n>=0xd400 or 0x8800<=n<0x9000: continue   # 하드웨어 자리는 hal 의 램 변수로
            f.write('%-18s = $%04X%s\n'%(k,n,' '*8+'; '+eqc[k] if eqc.get(k) else ''))

import subprocess
# 뱅크 배치. FIX 는 늘 보이고(4000h~BFFFh), 나머지는 C000h 에 바꿔 끼운다
OVL=[(0x64d2,0x70eb,'OVA'),
     (0x260c,0x2a3e,'OVB'),(0x2dee,0x30cf,'OVB'),(0x30cf,0x3127,'OVB'),(0x715f,0x73cf,'OVB'),(0x76c7,0x77e3,'OVB'),(0x7a63,0x7f83,'OVB'),(0x77e3,0x7a63,'OVB'),(0x7430,0x759b,'OVB'),(0x111b,0x1199,'OVB'),
     (0x09a3,0x0b68,'OVC'),(0x0be1,0x0ebf,'OVC'),(0x4d70,0x5054,'OVC'),(0x3e64,0x4251,'OVC'),(0x4ac2,0x4b95,'OVC')]
cur_seg=['FIX']
def SEG(i):
    if i.addr is None: return getattr(SEG,'last','FIX')
    r='FIX'
    for a,b,n in OVL:
        if a<=i.addr<b: r=n
    SEG.last=r; return r
BANK={'OVA':5,'OVB':6,'OVC':7,'OVS':18}
def assemble(name):
    r=subprocess.run(['ca65','-g','-I',R+'/src','-I',R+'/gen','-o',R+'/build/%s.o'%name,R+'/gen/%s.s'%name],capture_output=True,text=True,cwd=R+'/gen')
    return r.stderr
if __name__=='__main__':
    items,equs,eqc,lab,lin=main_conv(set())
    write_equ(equs,eqc)
    segl=[]
    for i in items: segl.append(SEG(i))
    # 덧붙인 코드(주소 없음)는 부르는 쪽에 둔다
    X=[n for n,i in enumerate(items) if i.addr is None and any(l.startswith(('ram_','secret_show')) for l in i.labels)]
    first=min(X)
    def place(n):
        k=n
        while not any(l.startswith(('ram_','secret_show')) for l in items[k].labels): k-=1
        l=[x for x in items[k].labels if x.startswith(('ram_','secret_show'))][0]
        return {'ram_smoke_tile':'OVC','ram_smoke_grow':'OVC','secret_show':'OVB'}.get(l,'FIX')
    for n in range(first,len(items)): segl[n]=place(n)
    seg=lambda i: segl[i.idx]
    far=collections.OrderedDict()
    segof={l:seg(items[n]) for l,n in lab.items()}
    bad=0
    for n,i in enumerate(items):
        nx=items[n+1] if n+1<len(items) else None
        if nx is not None and nx.kind=='d' and i.kind=='d' and seg(nx)!=seg(i) and not nx.labels and nx.addr is not None: print('자료가 뱅크 경계에서 끊김 %04X'%nx.addr); bad=1
        if i.kind!='d' and nx is not None and nx.kind!='d' and seg(nx)!=seg(i):
            fall=(i.op=='native' and i.jt=='next') or (i.op!='native' and not(i.op in('jp','jr','ret') and cond(i) is None))
            if fall: print('뱅크를 넘어 흘러감 %04X %s'%(i.addr or 0,i.raw)); bad=1
        if i.kind=='z' and i.op in('jp','jr','djnz','call'):
            t=target(i) if i.op!='djnz' else i.a1
            if t in segof and segof[t]!='FIX' and segof[t]!=seg(i):
                far[t]=segof[t]
                if i.op=='djnz': i.a1='F_'+t
                elif i.a2 is not None: i.a2='F_'+t
                else: i.a1='F_'+t
        else:
            ops=(i.a1 if i.kind=='d' else [i.a1 or '',i.a2 or ''])
            for o in ops:
                for w in re.findall(r'[A-Za-z_]\w+',o or ''):
                    if w in segof and segof[w]!='FIX' and segof[w]!=seg(i): print('다른 뱅크의 자료 %04X %s (%s)'%(i.addr or 0,i.raw,segof[w])); bad=1
    if bad and '-f' not in sys.argv: sys.exit(1)
    for k in far: segof['F_'+k]='HAL'
    lab2=dict(lab); 
    for k in far: lab2['F_'+k]=lab[k]
    lab=lab2
    with open(R+'/gen/far_tab.inc','w') as f:
        f.write('; tools/conv.py 가 만든다. 다른 뱅크 루틴의 입구\n')
        for n,(k,b) in enumerate(far.items()): f.write('.import %s\n.export F_%s\nF_%s: ldx #%d\n        jmp far_do\n'%(k,k,k,n))
        f.write('far_bank: .byte '+','.join(str(BANK[b]) for b in far.values())+'\n')
        f.write('far_lo: .byte '+','.join('<'+k for k in far)+'\nfar_hi: .byte '+','.join('>'+k for k in far)+'\n')
    with open(R+'/gen/far.inc','w') as f:
        for k in far: f.write('.import F_%s\n'%k)
    print('먼 호출',len(far))
    long_=set()
    for i in items:     # 다른 세그먼트로 가는 분기는 처음부터 길게
        if i.kind=='z' and i.op in('jp','jr','djnz'):
            t=target(i) if i.op!='djnz' else i.a1
            if t in segof and segof[t]!=seg(i): long_.add(i.idx)
            if any(l.startswith('T_') for l in i.labels): long_.add(i.idx)   # 점프 표는 늘 3바이트
    for it in range(12):
        BR.clear()
        out,err=generate(items,lab,lin,long_,seg)
        if err: print('\n'.join(err))
        emit(out,R+'/gen/main.s',{})
        e=assemble('main'); bad=set(); other=[]
        for l in e.split('\n'):
            m=re.match(r'.*main\.s\((\d+)\): Error: (.*)',l)
            if m and 'ange error' in m[2] and int(m[1]) in BR: bad.add(BR[int(m[1])])
            elif l.strip() : other.append(l)
        if other: print('\n'.join(other[:40])); print(len(other)); sys.exit(1)
        print('돌림',it,'긴 분기',len(long_),'+',len(bad))
        if not bad: break
        long_|=bad
    dump(out,R+'/build/main.pkl',equs,eqc)
