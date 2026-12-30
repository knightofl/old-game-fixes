from sd import S,RL
import math
NT=['도','도#','레','레#','미','파','파#','솔','솔#','라','라#','시']
CLK=1500000
def note(p):
    if p==0: return '0'
    f=CLK/16/p; n=69+12*math.log2(f/440); k=round(n)
    return '%s%d'%(NT[k%12],k//12-1)
RN=['A음(아래)','A음(위)','B음(아래)','B음(위)','C음(아래)','C음(위)','잡음 높이','믹서','A세기','B세기','C세기','엔벨로프 주기','엔벨로프 주기(위)','엔벨로프 모양','포트A','포트B']
def hx(v,n=2):
    s='%0*xh'%(n,v); return s if s[0].isdigit() else '0'+s
def rowtxt(it):
    r=[]
    for t,rg,p in it['ev']:
        if rg in(0,2,4) and t in(3,7): r.append('%s=%s'%('ABC'[rg//2],note(p[0]|p[1]<<8)))
        else:
            s='%s=%d'%(RN[rg],p[0])
            if t in(1,5) and len(p)>1: s+='↑%d/%d틱'%(p[1]&15,p[1]>>4)
            if t in(2,6) and len(p)>1: s+='↓%d/%d틱'%(p[1]&15,p[1]>>4)
            if t==4 and len(p)>1: s+='(표)'
            r.append(s)
    return '%d틱: '%it['len']+(', '.join(r) if r else '그대로')
FXN={1:'올라가다 내려앉음',2:'내려가다 튀어 오름',3:'오르내림',4:'오르내림',5:'오르내림(원래 값부터)',6:'오르내림(원래 값부터)',7:'표를 따라감'}
def setup(c,s,names,pre=''):
    """라벨 등록. names: 명령번호->설명"""
    def L(a,n,d,h=()):
        if a in c.lab: return
        c.name[a]=n; c.desc[a]=d; c.hdr[a]=list(h); c.lab.add(a)
    m=s.m
    for k,(c0,last,pt,ch) in enumerate(s.recs):
        if pt: L(pt,pre+'tbl_cmd_%02X'%c0,'명령 %02Xh~%02Xh 의 곡 주소'%(c0,c0+last))
    for p,cs in s.refs.items():
        ds=[names.get(x,'') for x in cs if names.get(x)]
        L(p,pre+'snd_%02X'%cs[0],'명령 '+', '.join('%02Xh'%x for x in cs)+(': '+', '.join(dict.fromkeys(ds)) if ds else ''))
    for a,i in sorted(s.it.items()):
        if i['kind']=='musseg':
            if i['d'] in s.it: L(i['d'],pre+'mus_%04X'%i['d'],'음표 자료')
            if i['fx'] in s.it and i['fx']>=0x100: L(i['fx'],pre+'vib_%04X'%i['fx'],'음색 변화 표')
        if i['kind']=='fx' and i['type']==7: L(m[a+2]|m[a+3]<<8,pre+'env_%04X'%(m[a+2]|m[a+3]<<8),'변화량 표')
        if i['kind']=='mrow':
            for t,r,p in i['ev']:
                if t==4 and len(p)==4: L(p[2]|p[3]<<8,pre+'env_%04X'%(p[2]|p[3]<<8),'변화량 표')
        if i['kind']=='dighdr': 
            q=m[a+3]|m[a+4]<<8; L(q,pre+'dig_%04X'%q,'파형 재생 구간')
        if i['kind']=='digseg' and i['type']==0: q=m[a+4]|m[a+5]<<8; L(q,pre+'wave_%04X'%q,'파형 표본')
def emit(g,s,q,hi,W,cmover=None):
    m=s.m; it=s.it.get(q); c=g.c
    def line(t,cm): W((('        '+t).ljust(43)+' ; %04X  %s'%(q,cm or '')).rstrip())
    db=lambda a,b:'db '+','.join(hx(x) for x in m[a:b])
    sy=lambda a:g.c.name.get(a) or hx(a,4)
    w=lambda a:m[a]|m[a+1]<<8
    if it is None:
        e=q+1
        z=q
        while z<hi and m[z]==0 and z not in s.it and z not in c.lab: z+=1
        if z-q>=4: line('ds %d,00h'%(z-q),cmover or '안 쓰이는 자리'); return z
        while e<hi and e not in s.it and e not in c.lab and e not in c.blk and e-q<16: e+=1
        line(db(q,e),cmover or '안 쓰이는 자리'); return e
    k=it['kind']; e=q+it['n']; cm=cmover
    nx=min([x for x in s.it if q<x<e]+[e])
    if nx<e and k!='wave': line(db(q,nx),cm or '다음 자료와 겹쳐 쓰인다'); return nx
    e=nx
    if k=='cmdrec':
        line('db %s,%s'%(hx(it['c0']),hx(it['last'])),'명령 %02Xh 부터 %d개'%(it['c0'],it['last']+1)); W('        dw %s,%s'%(sy(it['pt']),sy(it['ch']) if it['ch'] else '0000h'))
    elif k=='cmdend': line(db(q,e),'명령 표의 끝')
    elif k=='cmdptr': line('dw '+sy(it['t']),'명령 %02Xh'%it['cmd'])
    elif k=='seq': line(db(q,e),'%d개를 한꺼번에: '%m[q]+', '.join('%02Xh'%x for x in it['cmds']))
    elif k=='mushdr': line(db(q,e),'우선순위 %d, 반복 %s, 마디 %d개'%(it['prio'],'끝없이' if it['rep']==255 else it['rep'],it['seg']))
    elif k=='musseg': line('dw %s,%s'%(sy(it['d']),sy(it['fx']) if it['fx']>=0x100 else hx(it['fx'],4)),''); W('        db %-32s ; 음표, 음색 변화, 반복 %d'%(hx(it['rep']),it['rep']))
    elif k=='mrow':
        a=q; first=True; b=m[q:e]
        for i in range(0,len(b),10):
            t='db '+','.join(hx(x) for x in b[i:i+10])
            if first: line(t,rowtxt(it)); first=False
            else: W('        '+t)
    elif k=='mend': line(db(q,e),'마디 끝')
    elif k=='env': 
        b=m[q:e]
        for i in range(0,len(b),12): W(('        db '+','.join(hx(x) for x in b[i:i+12])).ljust(43)+' ; %04X  %s'%(q+i,'80h 가 0. 변화 '+' '.join('%+d'%(x-128) if x else '끝' for x in b[i:i+12])))
    elif k=='fx': 
        r=m[q]&15; line(db(q,e),'%s %s: %d틱마다 %d'%(RN[r],FXN[it['type']],m[q+1]>>4,m[q+1]&15)+(', 표 %s'%sy(w(q+2)) if it['type']==7 else ', 한도 +%d/-%d'%(m[q+2],m[q+3])))
    elif k=='fxend': line(db(q,e),'변화 끝')
    elif k=='dighdr': line(db(q,q+3),'방식 %d, 우선순위 %d, 반복 %d, 구간 %d개'%(it['type'],m[q]&31,m[q+1],m[q+2])); W(('        dw '+sy(w(q+3))).ljust(44)+'; 구간 표'); W(('        db '+hx(m[q+5])).ljust(44)+'; 표본 사이의 기본 간격')
    elif k=='digseg':
        line(db(q,q+4),'표본 %d개, 간격 %d, 되풀이 %d, 간격 변화 %+d'%(m[q],m[q+1],m[q+2],m[q+3]-256*(m[q+3]>127))); W(('        dw '+sy(w(q+4))).ljust(44)+'; 파형'); W(('        db %s,%s'%(hx(m[q+6]),hx(m[q+7]))).ljust(44)+'; 세기 %d, 세기 변화 %+d'%(m[q+6],m[q+7]-256*(m[q+7]>127)))
    elif k=='wave':
        b=m[q:e]
        for i in range(0,len(b),16): W(('        db '+','.join(hx(x) for x in b[i:i+16])).ljust(43)+' ; %04X  파형'%(q+i))
    else: line(db(q,e),k)
    return e
