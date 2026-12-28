import re,sys
sys.path.insert(0,'/home/claude/bas')
from py65.devices.mpu6502 import MPU
L={m[1]:int(m[2],16) for m in re.finditer(r'^(\w+)\s*= \$([0-9a-f]+)',open('/home/claude/bas/hanbas.lbl').read(),re.M)}
CG=open('/tmp/open-roms/bin/chargen_openroms.rom','rb').read()
from build import K,US,P2U
class Mem:
    def __init__(s,e): s.r=bytearray(65536);s.io=bytearray(4096);s.e=e
    def __len__(s): return 65536
    def bank(s,a):
        m=s.r[1]&7
        if 0xd000<=a<0xe000: return 'ram' if m in(0,4) else 'io' if m>=4 else 'cg'
        if a>=0xe000: return 'rom' if m&2 else 'ram'
        if 0xa000<=a<0xc000: return 'rom' if m&3==3 else 'ram'
        return 'ram'
    def __getitem__(s,a):
        if isinstance(a,slice): return s.r[a]
        b=s.bank(a)
        if b=='ram': return s.r[a]
        if b=='cg': return CG[a-0xd000]
        if b=='io':
            if a==0xdc01:
                v=255;sel=s.io[0xc00]
                for k in s.e.held:
                    if not sel>>(k>>3)&1: v&=~(1<<(k&7))
                return v
            return s.io[a-0xd000]
        return s.e.rom.get(a,0xEA if a<0xc000 else 0x60)
    def __setitem__(s,a,v):
        if s.bank(a)=='io': s.io[a-0xd000]=v
        else: s.r[a]=v
class C64:
    def __init__(s):
        s.held=set();s.m=Mem(s);r=s.m.r;s.rom={0xfffe:0x48,0xffff:0xff,0xfffa:0x43,0xfffb:0xfe}
        for i,b in enumerate([0x48,0x8a,0x48,0x98,0x48,0x6c,0x14,3]): s.rom[0xff48+i]=b
        for i in range(0x800,0xffff): r[i]=0xa5
        p=open('/home/claude/bas/hanbas.prg','rb').read();r[0x801:0x801+len(p)-2]=p[2:]
        r[1]=0x37;s.m.io[0x21]=6;s.m.io[0xd00]=0xc7;s.m.io[0x11]=0x1b;s.m.io[0x16]=0xc8;r[0x286]=14;r[0x9a]=3;r[0x99]=0
        r[0x306]=0x1a;r[0x307]=0xa7
        s.c=MPU(memory=s.m,pc=L['boot']);s.c.sp=0xf0;s.next=17000;s.out=[]
        s.stop(0xe37b,ptr=0xa002)
    def trap(s):
        c=s.c;r=s.m.r;pc=c.pc
        if s.m.bank(pc)!='rom': return False
        if pc==0xff48 or 0xff48<pc<0xff50: return False
        if pc==0xff8a:
            r[0x314:0x334]=bytes([0x31,0xea,0x66,0xfe,0x47,0xfe,0x4a,0xf3,0x91,0xf2,0x0e,0xf2,0x50,0xf2,0x33,0xf3,0x57,0xf1,0xca,0xf1,0xed,0xf6,0x3e,0xf1,0x2f,0xf3,0x66,0xfe,0xa5,0xf4,0xed,0xf5])
        elif pc==0xffea: r[0xa2]=(r[0xa2]+1)&255
        else: raise Exception('ROM %04x'%pc)
        s.ret();return True
    def ret(s):
        c=s.c;r=s.m.r;lo=r[0x100+((c.sp+1)&255)];hi=r[0x100+((c.sp+2)&255)];c.sp=(c.sp+2)&255;c.pc=((lo|hi<<8)+1)&65535
    def step(s):
        c=s.c
        if c.processorCycles>=s.next and not c.p&4: s.next=c.processorCycles+17000;c.irq();return
        if s.m.bank(c.pc)=='rom' and s.trap(): return
        c.step()
    def stop(s,addr,ptr=None):
        if ptr: s.rom[ptr]=addr&255;s.rom[ptr+1]=addr>>8
        n=0
        while s.c.pc!=addr: 
            s.step();n+=1
            if n>9000000: raise Exception('hang %04x'%s.c.pc)
    def call(s,a,A=0,X=0,Y=0,wait=False):
        c=s.c;r=s.m.r;r[0x100+c.sp]=0x0f;r[0x100+c.sp-1]=0xfe;c.sp-=2;c.pc=a;c.a,c.x,c.y=A,X,Y;c.p&=~4
        if wait: return
        t=c.processorCycles
        while c.pc!=0x0fff: s.step()
        s.cyc=c.processorCycles-t; return c.a
    def pr(s,b):
        if isinstance(b,str): b=b''.join(bytes([ord(c)]) if ord(c)<256 else c.encode('euc-kr') for c in b)
        for x in b: s.call(L['bsout'],x,0x12,0x34); assert (s.c.x,s.c.y,s.c.a)==(0x12,0x34,x)
    # interactive input
    def begin(s): s.call(L['basin'],wait=True); s.idle()
    def idle(s):
        n=0
        while True:
            if s.c.pc==0x0fff: return
            if L['waitkey']+5<=s.c.pc<L['takekey']+0x4000 and s.c.pc<L['cursor'] and not s.m.r[0xc6]:
                n+=1
                if n>60: return
            elif s.m.r[0xc6]: n=0
            s.step()
    def press(s,k,mods=()):
        if isinstance(k,str):k=K.index(k)
        def fr(n):
            t=s.c.processorCycles+17500*n
            while s.c.processorCycles<t and s.c.pc!=0x0fff: s.step()
        s.held=set(mods);fr(1);s.held.add(k);fr(2);s.held=set();fr(1);s.idle()
    def ty(s,t):
        for ch in t:
            if ch=='\n': s.press('RET');continue
            if ch==' ': s.press('SP');continue
            for k in K:
                u=P2U.get(k,k)
                if len(u)>1 or k=='£': continue
                if ch==u: s.press(k);break
                if ch==(u.upper() if u.isalpha() else US.get(u)): s.press(k,(15,));break
            else: raise KeyError(ch)
    def line(s):
        assert s.c.pc==0x0fff,hex(s.c.pc); o=bytearray([s.c.a])
        while o[-1]!=13: o.append(s.call(L['basin']))
        return bytes(o)
    def dump(s):
        r=s.m.r;o=[]
        for y in range(25):
            l=''
            for x in range(40):
                a,b=r[0x400+y*40+x],r[0xd800+y*40+x]
                l+=(bytes([a|128,b]).decode('euc-kr','replace') if b>=0xa1 else chr(a) if 32<=a<128 else '.')
            o.append(l.rstrip())
        return o
    def shot(s,fn):
        from PIL import Image
        pal=[(0,0,0),(255,255,255),(136,57,50),(103,182,189),(139,63,150),(85,160,73),(64,49,141),(191,206,114),(139,84,41),(87,66,0),(184,105,98),(80,80,80),(120,120,120),(148,224,137),(120,105,196),(159,159,159)]
        r=s.m.r;im=Image.new('RGB',(320,200))
        for y in range(200):
            for x in range(40):
                b=r[0xe000+(y>>3)*320+x*8+(y&7)];c=r[0xd000+(y>>3)*40+x]
                for i in range(8): im.putpixel((x*8+i,y),pal[c>>4] if b>>(7-i)&1 else pal[c&15])
        im.resize((960,600),0).save(fn)
