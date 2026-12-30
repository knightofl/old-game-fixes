import sys; from labpath import LAB,PCE
from ea import EA; from shot import render; from egg import coin,start; from tamper3s import sheet
import gen
def text(e,rows=range(32)):
    for r in rows:
        t=''.join(gen.CH.get(int(c),'?') if c else ' ' for c in e.mem[0xc400+32*r:0xc420+32*r]).rstrip()
        if t.strip(): print('  %2d|%s'%(r,t))
ims=[]
e=EA(); e.run(600); e.inp(in3=0xef&~0x20); e.run(40); print('틸트 ac',e.b(0x80ac),'pc %04x'%e.l.ea_step1()); text(e); ims.append(('tilt',render(e.mem)))
e.run(200); print(' 누르고 있는 동안',e.b(0x80ac)); e.inp(in3=0xef); e.run(400); print(' 놓은 뒤 화면상태',e.b(0x80ac)); text(e)
e=EA(); e.inp(dsw1=0x7b); e.run(900); print('무료 플레이, 화면상태',e.b(0x80ac)); text(e); ims.append(('free',render(e.mem)))
e=EA(); e.inp(dsw1=0x7b); e.run(200); coin(e,1);e.run(100); print('무료 2'); text(e); ims.append(('free2',render(e.mem)))
e=EA(); e.mcu[0x5ff]^=1; e.run(300); print('보호칩 롬 한 비트 바꿈'); text(e); ims.append(('badhw',render(e.mem)))
e=EA(); e.mem[0x5000]^=1; e.run(300); print('본체 롬 한 비트 바꿈'); text(e); ims.append(('badrom',render(e.mem)))
sheet(ims,'x/scr.png')
