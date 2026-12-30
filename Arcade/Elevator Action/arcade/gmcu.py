#!/usr/bin/env python3
"""보호칩(68705P3) 소스 생성. dasm 문법."""
import sys,glob,os
import gen; from d6805 import dis,trace
D=gen.D
m=open(os.environ['EA_BUILD']+'/mcu.bin','rb').read(); ZM=bytearray(65536); ZM[:2048]=m
from z80d import dis as zdis
c=gen.Cfg(); c.vars=[]; c.lab=set(); gen.load_ann(c,[D+'ann/mcu.txt'])
v=[(m[a]<<8|m[a+1])&0x7ff for a in range(0x7f8,0x800,2)]
code,xr=trace(m,v); code={p:r for p,r in code.items() if 0xa2<=p<0x6e4}
xr={t:[(p,k) for p,k in x if p in code] for t,x in xr.items()}
Z={0:('PA','자료 포트. 본체 버스의 주소와 자료, 통신 값이 모두 여기로 오간다'),1:('PB','제어 출력. 0 이면 켜짐: 비트0 INTRQ, 1 LRD, 2 LWR, 3 BUSRQ, 4 쓰기, 5 읽기, 6 LAL, 7 UAL'),2:('PC','상태 입력. 비트0 본체가 보낸 값이 있음, 1 본체가 값을 가져감, 2 BUSAK(0 이면 버스를 얻음), 3 인터럽트를 받아들임'),4:('DDRA','포트 A 방향(FFh 출력, 0 입력)'),5:('DDRB','포트 B 방향'),8:('TDR','타이머 값'),9:('TCR','타이머 설정'),
0x20:('flags','오류 표시. 비트0 박동 기다림, 1 버스 이상, 3 박동 끊김, 5 규약 오류. 시작할 때는 받은 값을 담는다'),0x21:('key','통신 열쇠'),0x22:('first_byte','본체가 처음 보낸 값(읽는 곳 없음)'),0x23:('rnd','난수'),0x24:('tmp_cnt','흩뿌릴 개수'),0x25:('rx','암호를 푼 값'),0x26:('bank','표의 위치'),0x27:('unused27','지우기만 하고 쓰지 않는다'),0x28:('sab_mask','방해가 일어날 확률을 정하는 마스크'),0x29:('tick_left','타이머 128번을 세는 값'),0x2a:('unused2a','30h 를 넣기만 하고 쓰지 않는다'),0x2b:('table_or','표의 값에 섞는 비트. 보통 0'),0x2c:('tmp_data','본체에서 읽어 온 값')}
def h(x,n=2): return '$%0*x'%(n,x)
def zp(a,pc):
    if pc>=0x61c and pc<0x650 and 0x20<=a<=0x38 and a not in(0x20,): return {0x21:'sum_op+1',0x29:'sum_chk+1',0x30:'sum_end+1'}.get(a,h(a))
    return Z[a][0] if a in Z else h(a)
def ltgt(t): return c.name.get(t,'L_%03X'%t)
BIT={1:['INTRQ','LRD','LWR','BUSRQ','쓰기','읽기','LAL','UAL']}
def ins(r):
    md=r.mode; pc=r.pc; cm=''
    if md=='btb':
        t='%s %d,%s,%s'%(r.mn,r.bit,zp(r.ref,pc),ltgt(r.t))
        if r.ref==2: cm=['','본체가 값을 가져갔는가','버스를 얻었는가','인터럽트를 받아들였는가'][r.bit]
    elif md=='bsc':
        t='%s %d,%s'%(r.mn,r.bit,zp(r.ref,pc))
        if r.ref==1: cm=BIT[1][r.bit]+(' 내림' if r.mn=='bclr' else ' 올림')
    elif r.t is not None:
        if r.t==0x20: t='jsr ram_sum'
        else: t='%s %s'%(r.mn,ltgt(r.t))
        if r.kind=='c' and r.t in c.desc: cm=gen.short(c.desc[r.t])
        if r.t==0x20: cm='램에 옮겨 둔 합 계산'
    elif md=='inh': t=r.mn
    elif md=='imm': t='%s #%s'%(r.mn,h(r.ref))
    elif md in('dir',):
        a=r.ref
        if a in Z and not(0x61c<=pc<0x650 and a in(0x21,0x29,0x30)): t='%s %s'%(r.mn,Z[a][0]); cm=gen.short(Z[a][1])
        elif 0x80<=a<0xa2:
            b=max(x for x in c.name if x<=a); t='%s %s'%(r.mn,c.name[b]+('+%d'%(a-b) if a>b else '')); cm=(gen.short(c.desc[b])+' (%s)'%h(m[a])) if a==b else '정답 '+h(m[a])
        else: t='%s %s'%(r.mn,zp(a,pc)); cm=''
        if 0x61c<=pc<0x650 and a in(0x21,0x29,0x30): cm='램 코드의 명령을 고친다'
    elif md in('ix2','ix1'):
        a=r.ref
        nm={0x500:'tab_code',0x602:'ramcode_rom+2',0x84:'c_poke',0x8a:'c_trash',0x9b:'c_unused',0x1f:'ram_sum-1',0x23:'rnd'}.get(a,h(a,4 if md=='ix2' else 2)); t='%s %s,x'%(r.mn,nm)
    elif md=='ix': t='%s ,x'%r.mn
    else: raise SystemExit((hex(pc),md))
    return t,cm
out=[]; W=out.append
def head(pc):
    if pc in c.sec: W('');W(';'+'='*78);W('; '+c.sec[pc]);W(';'+'='*78)
    if pc in c.lab:
        x=xr.get(pc) or []; small=pc in code and x and not any(k=='c' for p,k in x) and not c.hdr[pc]
        W('')
        if not small: W(';'+'-'*78)
        W('; '+c.desc[pc]); [W(';   '+t) for t in c.hdr[pc]]
        if x and not small:
            cs=[]
            for p,k in sorted(x):
                o=max(l for l in c.lab if l<=p); n=c.name[o]
                if n not in cs and o!=pc: cs.append(n)
            if cs: W(';   쓰는 곳: '+', '.join(cs[:6]))
        W(c.name[pc]+':')
    elif pc in xr and pc in code: W('L_%03X:'%pc)
    for b in c.blk.get(pc,[]): W('        ; '+b)
def line(pc,t,cm): W((('        '+t).ljust(43)+' ; %03X  %s'%(pc,cm or '')).rstrip())
dt={lo:(hi,k,n) for lo,hi,k,n in c.data}
RAM=['ram_sum:|sum_op:|add.w $0700,x|주소의 위 바이트를 스스로 고친다','incx','bne sum_chk','inc sum_op+1|다음 256바이트로','sum_chk:|sum_end_x:|cpx #$00|두 번째 부를 때는 E4h 로 고쳐진다','bne ram_sum','ldx.w sum_op+1','sum_end:|cpx #$08|두 번째 부를 때는 6 으로 고쳐진다','beq sum_ret','sum_restart:|ldx.w sum_chk+1','bra ram_sum','sum_ret:|rts']
pc=0x80; und=[]
while pc<0x800:
    head(pc)
    if pc==0x600:
        W('        ; 바로 앞의 JMP 는 램에 옮기지 않는 자리다. 실행되지 않는다(추측: 칩이 폭주했을 때의 대비)')
        line(0x600,'jmp reset',''); W('        rorg $20'); 
        n=0x603
        for l in RAM:
            p=l.split('|')
            while p and p[0].endswith(':'): W(p.pop(0))
            r=dis(m,n); line(n,p[0],p[1] if len(p)>1 else ''); n+=r.n
        assert n==0x61c; W('        rend'); pc=n; continue
    if pc in code and pc not in dt:
        t,cm=ins(code[pc]); line(pc,t,c.inl.get(pc) or cm); pc+=code[pc].n; continue
    if pc==0x7f8:
        for i,n in enumerate(('int_timer','int_main','int_swi','reset')): line(pc+2*i,'.word '+n,('타이머','외부 인터럽트(본체가 값을 보냄)','SWI','전원')[i])
        break
    if pc not in dt: raise SystemExit('자료 %x'%pc)
    hi,k,n=dt[pc]; q=pc
    while q<hi:
        if q!=pc: head(q)
        nx=min([hi]+[x for x in range(q+1,hi) if x in c.lab or x in c.blk])
        if k=='z80':
            i=zdis(ZM,q); a=i.t if i.t is not None else i.ref; f=i.fmt if a is None else i.fmt.format('%+d'%(i.t-q-2) if i.t is not None else gen.hx(a)); line(q,'.byte '+','.join(h(x) for x in m[q:q+i.n]),f.upper()); q+=i.n
        elif k=='z': assert set(m[q:nx])=={0}; line(q,'ds %d,$00'%(nx-q),''); q=nx
        else:
            e=min(q+(n or 8),nx); line(q,'.byte '+','.join(h(x) for x in m[q:e]),c.inl.get(q)); q=e
    pc=hi
pre=open(D+'ann/head_mcu.txt',encoding='utf8').read().rstrip().splitlines()
eq=['','; 포트와 램']+[('%-11s = %s'%(Z[a][0],h(a))).ljust(24)+'; '+Z[a][1] for a in sorted(Z)]
open(sys.argv[1],'w',encoding='utf8').write('\n'.join(pre+eq+['','        org $80']+out)+'\n')
print('줄',len(pre+eq+out),'명령',len(code))
