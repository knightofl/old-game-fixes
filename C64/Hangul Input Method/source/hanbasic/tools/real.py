"plain C64 and Hangul BASIC on the genuine ROMs, without video: same keys, compare the text"
import re,sys
from py65.devices.mpu6502 import MPU
R='/home/claude/rom/';BAS=open(R+'basic-901226-01.bin','rb').read();KER=open(R+'kernal-901227-03.bin','rb').read();CG=open(R+'chargen-901225-01.bin','rb').read()
L={m[1]:int(m[2],16) for m in re.finditer(r'^(\w+)\s*= \$([0-9a-f]+)',open('/home/claude/bas/hanbas.lbl').read(),re.M)}
class Mem:
    def __init__(s): s.r=bytearray(65536);s.io=bytearray(4096);s.held=set();s.t=0
    def __len__(s): return 65536
    def __getitem__(s,a):
        if a<0xa000 or 0xc000<=a<0xd000: return s.r[a]
        m=s.r[1]&7
        if a>=0xe000: return KER[a-0xe000] if m&2 else s.r[a]
        if a<0xc000: return BAS[a-0xa000] if m&3==3 else s.r[a]
        if m&3==0: return s.r[a]
        if m<4: return CG[a-0xd000]
        if a==0xd012: s.t+=1;return s.t&255
        if a==0xdc01:
            v=255;sel=s.io[0xc00]
            for k in s.held:
                if not sel>>(k>>3)&1:v&=~(1<<(k&7))
            return v
        if a==0xd021: return s.io[0x21]|0xf0
        if a==0xdd00: return s.io[0xd00]|0xc0
        return s.io[a-0xd000]
    def __setitem__(s,a,v):
        if 0xd000<=a<0xe000 and s.r[1]&3 and s.r[1]&4: s.io[a-0xd000]=v
        else: s.r[a]=v
class C64:
    def __init__(s,han):
        s.han=han;s.m=Mem();s.m.r[0]=0x2f;s.m.r[1]=0x37
        s.c=MPU(memory=s.m,pc=0xfce2);s.next=17000;s.idle()
        if han:
            p=open('/home/claude/bas/hanbas.prg','rb').read();s.m.r[0x801:0x801+len(p)-2]=p[2:]
            s.key(b'SYS%d\r'%L['boot']);
        s.key(b'\x93')
    def step(s):
        c=s.c
        if c.processorCycles>=s.next and not c.p&4:
            s.next=c.processorCycles+17000;c.irq();return
        c.step()
    def waiting(s):
        pc=s.c.pc
        return s.m.r[0xc6]==0 and (0xe5cd<=pc<=0xe5d5 or s.han and L['waitkey']<=pc<L['cursor'])
    def idle(s,lim=30000000):
        n=0;t=s.c.processorCycles
        while True:
            s.step()
            if s.waiting():
                n+=1
                if n>150: return True
            if s.c.processorCycles-t>lim: return False
    def key(s,b,lim=30000000):
        for x in b:
            s.m.r[0x277]=x;s.m.r[0xc6]=1
            if not s.idle(lim): return False
        return True
    def screen(s):
        r=s.m.r;o=[]
        for y in range(25):
            l=[]
            for x in range(40):
                a=r[0x400+y*40+x]
                if s.han:
                    b=r[0xd800+y*40+x];rv=b&1
                    if b>=0xa1: l.append((a,b));continue
                    if a==255:a=0x5e
                    elif a<32 or 128<=a<160: a=(a&31)|(64 if a&128 else 0)
                    else: a=(a&31)|[0,32,0,64,64,96,64,96][a>>5]
                    a|=128 if rv else 0
                l.append(a)
            o.append(l)
        # the plain screen has its cursor drawn
        return o,(r[0xd6],r[0xd3]%40)
    def text(s): 
        return '\n'.join(''.join(chr(c+64) if isinstance(c,int) and c<32 else chr(c) if isinstance(c,int) and c<64 else '#' for c in l).rstrip() for l in s.screen()[0]).rstrip()
