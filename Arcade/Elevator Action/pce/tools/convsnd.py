#!/usr/bin/env python3
# 사운드 CPU 소스에서 명령 처리와 효과음 연주부, 소리 자료를 변환해 gen/snd.s 를 만든다
#   코드는 19번 뱅크(C000h), 자료는 20번 뱅크(A000h). 램 4000h~ 는 2200h~ 로 옮긴다
import conv, re, sys
from conv import *
R=conv.R
items,equs,eqc=parse(SRC+'/elevator_sound.asm')
st=[n for n,i in enumerate(items) if i.addr==0x60a][0]; items=items[st:]
if items[0].labels==[]: pass
for o in load_over(R+'/src/snd_over.txt'):
    k=[n for n,i in enumerate(items) if i.addr is not None and o['lo']<=i.addr<=o['hi']]; a,b=k[0],k[-1]
    labs=items[a].labels; items[b+1].labels=labs+items[b+1].labels; items[a:b+1]=[]
# 멈춤 명령 둘(30h, 90h)의 머리는 원본에서 다음 자료와 겹쳐 있고 주소를 숫자로 적었다. 겹치지 않게 다 적는다
#   (90h 의 음색 변화 주소는 원본에서 8101h 라는 빈 곳을 가리킨다. 여기서는 없음으로 둔다)
for a,l in((0x0d0e,'mus_0D17'),(0x0d14,'mus_0D21')):
    i=[i for i in items if i.addr==a][0]; assert i.op=='db'; i.a1=['<(%s)'%l,'>(%s)'%l,'00h','00h','01h']; i.cmt='음표 주소, 음색 변화 없음, 반복 1'
dstart=[n for n,i in enumerate(items) if i.addr==0xcec][0]; items[dstart].seg='D'
dat={id(i) for i in items[dstart:]}
items=[i for i in items if not(i.kind=='z' and i.op=='nop' and not i.labels and not i.heads)]
lab={l:n for n,i in enumerate(items) for l in i.labels}
def table_dw(l):
    n=lab[l]; r=[]
    while items[n].kind=='d' and items[n].op=='dw':
        r+=items[n].a1; n+=1
        if n<len(items) and items[n].labels: break
    return r
lab,lin=analyze(items,{0x7eb:table_dw('tbl_snd_item'),0xa96:table_dw('tbl_fx')})
seg=lambda i:'SNDD' if id(i) in dat else 'SNDC'
with open(R+'/gen/equ_snd.inc','w',encoding='utf8') as f:
    f.write('; tools/convsnd.py 가 만든다. 사운드 CPU 램 4000h -> 2200h\n')
    for k,v in equs.items():
        n=num(v)
        if n is None: f.write('%-14s = %s\n'%(k,cvt(v))); continue
        if n>=0x4800 or k=='stack_top': continue
        if n>=0x4000: n+=0x2200-0x4000
        f.write('%-14s = $%04X%s\n'%(k,n,'        ; '+eqc[k] if eqc.get(k) else ''))
def fix():
    p=R+'/gen/snd.s'; s=open(p,encoding='utf8').read().split('\n')
    for k,l in enumerate(s):
        if l.startswith('.export'): s[k]=''
        elif 'equ.inc' in l: s[k]='.include "equ_snd.inc"'
        elif 'far.inc' in l: s[k]=''
        elif 'conv.py' in l and k==0: s[k]='; 이 파일은 tools/convsnd.py 가 만든다'
    s+=['.segment "SNDC"','.export snd_setup, snd_main','.include "../src/mixer.s"']
    open(p,'w',encoding='utf8').write('\n'.join(s)+'\n')
long_=set()
for it in range(12):
    conv.BR.clear(); out,err=generate(items,lab,lin,long_,seg)
    if err: print('\n'.join(err))
    emit(out,R+'/gen/snd.s',{}); fix(); e=assemble('snd'); bad=set(); other=[]
    for l in e.split('\n'):
        m=re.match(r'.*snd\.s\((\d+)\): Error: (.*)',l)
        if m and 'ange error' in m[2] and int(m[1]) in conv.BR: bad.add(conv.BR[int(m[1])])
        elif l.strip(): other.append(l)
    if other: print('\n'.join(other[:40])); sys.exit(1)
    if not bad: break
    long_|=bad
conv.dump(out,R+'/build/snd.pkl',equs,eqc)
print('소리 변환: 명령',sum(i.kind=='z' for i in items),'긴 분기',len(long_))
