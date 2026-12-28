import re
from py65.devices.mpu6502 import MPU
from build import K,US,P2U,JC,JV,JT
L={m[1]:int(m[2],16) for m in re.finditer(r'^(\w+)\s*= \$([0-9a-f]+)',open('hanedit.lbl').read(),re.M)}
class Mem:
    def __init__(s,e): s.r=bytearray(65536); s.io=bytearray(4096); s.e=e
    def __len__(s): return 65536
    def __getitem__(s,a):
        if isinstance(a,slice): return s.r[a]
        m=s.r[1]&7
        if a>=0xe000 and m&2: return s.e.rom.get(a,0x60)
        if 0xd000<=a<0xe000 and m!=4:
            if not m&3: return s.r[a]
            if a==0xdc01:
                v=0xff; sel=s.io[0xc00]
                for k in s.e.held:
                    if not sel>>(k>>3)&1: v&=~(1<<(k&7))
                return v
            return s.io[a-0xd000]
        return s.r[a]
    def __setitem__(s,a,v):
        if a==0xdc0d and s.r[1]&3: s.e.mask=v>>7
        if 0xd000<=a<0xe000 and s.r[1]&3: s.io[a-0xd000]=v
        else: s.r[a]=v
class C64:
    def __init__(s,disk=None,drive=True,prg='hanedit.prg'):
        s.mask=1; s.held=set(); s.m=Mem(s); s.disk=disk if disk is not None else {}; s.drive=drive; s.full=False
        s.rom={0xfffe:0x48,0xffff:0xff}
        for i,b in enumerate([0x48,0x8a,0x48,0x98,0x48,0x6c,0x14,0x03]): s.rom[0xff48+i]=b
        p=open(prg,'rb').read(); s.m.r[0x801:0x801+len(p)-2]=p[2:]
        for i in range(L['KSLOAD']+0x600,0xd000): s.m.r[i]=0xa5          # dirty RAM
        s.m.r[1]=0x37; s.m.r[0xba]=8; s.m.io[0xd00]=0xc7
        s.c=MPU(memory=s.m,pc=L['start']); s.c.p|=4
        s.next=17000; s.name=b''; s.lfs=0; s.files={}; s.err=b'73,DOS,00,00\r'; s.inp=s.outp=None
    def ret(s):
        c=s.c; lo=s.m.r[0x100+((c.sp+1)&255)];hi=s.m.r[0x100+((c.sp+2)&255)]; c.sp=(c.sp+2)&255; c.pc=(lo|hi<<8)+1
    def cy(s,v): s.c.p=(s.c.p&~1)|v
    def cmd(s,x):
        x=x.rstrip(b'\r')
        if x[:2]==b'S0': n=s.disk.pop(x[3:],None); s.err=b'01, FILES SCRATCHED,0%d,00\r'%(n is not None)
        elif x[:2]==b'R0':
            a,b=x[3:].split(b'=')
            if a in s.disk: s.err=b'63,FILE EXISTS,00,00\r'
            elif b not in s.disk: s.err=b'62,FILE NOT FOUND,00,00\r'
            else: s.disk[a]=s.disk.pop(b); s.err=b'00, OK,00,00\r'
        else: s.err=b'31,SYNTAX ERROR,00,00\r'
    def kernal(s,a):
        c,r=s.c,s.m.r
        if a==0xffbd: s.name=bytes(r[c.x|c.y<<8:(c.x|c.y<<8)+c.a])
        elif a==0xffba: s.lfs=(c.a,c.x,c.y)
        elif a==0xffc0:
            s.cy(0)
            if s.lfs[0]==15 and s.name: s.cmd(s.name)
            if s.lfs[0]==2:
                n=s.name
                if n.endswith(b',S,W'):
                    n=n[:-4]
                    if n in s.disk: s.err=b'63,FILE EXISTS,00,00\r'
                    else: s.files[2]=[n,bytearray(),'w']; s.err=b'00, OK,00,00\r'
                elif n==b'$':
                    o=bytearray(b'\x01\x04'+b'\x01\x01\0\0\x12"DISK            " H9 2A\0')
                    for f,v in s.disk.items():
                        b=len(v)//254+1;o+=b'\x01\x01'+bytes([b&255,b>>8])+b' '*(4-len(str(b)))+b'"'+f+b'"'+b' '*(17-len(f))+b'SEQ  \0'
                    o+=b'\x01\x01\xbf\x01BLOCKS FREE.   \0\0\0'; s.files[2]=[n,o,'r']; s.err=b'00, OK,00,00\r'
                elif n in s.disk: s.files[2]=[n,bytearray(s.disk[n]),'r']; s.err=b'00, OK,00,00\r'
                else: s.err=b'62,FILE NOT FOUND,00,00\r'
        elif a==0xffc3:
            f=s.files.pop(c.a,None)
            if f and f[2]=='w': s.disk[f[0]]=bytes(f[1])
        elif a==0xffc6:
            if not s.drive: r[0x90]|=0x80; s.cy(1)
            else: s.inp=c.x; s.cy(0)
        elif a==0xffc9: s.outp=c.x; s.buf=b''; s.cy(0)
        elif a==0xffcc:
            if s.outp==15: s.cmd(s.buf)
            s.inp=s.outp=None
        elif a==0xffcf:
            if r[0x90]: c.a=13
            elif s.inp==15:
                c.a=s.err[0]; s.err=s.err[1:]
                if not s.err: r[0x90]|=0x40; s.err=b'00, OK,00,00\r'
            else:
                f=s.files[2][1]; c.a=f.pop(0) if f else 13
                if not f: r[0x90]|=0x40
            s.cy(0)
        elif a==0xffd2:
            if s.outp==15: s.buf+=bytes([c.a])
            elif s.full and len(s.files[2][1])>=s.full: s.err=b'72,DISK FULL,00,00\r'
            else: s.files[2][1].append(c.a)
            s.cy(0)
        s.ret()
    def frame(s,n=1):
        c=s.c
        for _ in range(n):
            while c.processorCycles<s.next:
                if c.pc>=0xff80 and s.m.r[1]&2: s.kernal(c.pc)
                else: c.step()
            if not s.mask: s.next=c.processorCycles+17000; continue
            while c.p&4: 
                if c.pc>=0xff80 and s.m.r[1]&2: s.kernal(c.pc)
                else: c.step()
            s.next=max(s.next+17000,c.processorCycles); c.irq()
    def idle(s):
        "run until waiting for a key with an empty queue"
        for _ in range(4000):
            s.frame()
            t=s.c.sp; ra=s.m.r[0x100+((t+2)&255)]|s.m.r[0x100+((t+3)&255)]<<8
            if s.m.r[L['qh']]==s.m.r[L['qt']] and any(L[n]<=ra<L[n]+6 for n in('getkey','rawkey')): return
        raise Exception('hang pc=%x'%s.c.pc)
    def press(s,k,mods=()):
        if isinstance(k,str): k=K.index(k)
        s.held=set(mods); s.frame(); s.held.add(k); s.frame(2); s.held=set(); s.frame(); s.idle()
    def us(s,ch):        # PC positional key for a US character
        if ch==' ': return s.press('SP')
        for k in K:
            u=P2U.get(k,k)
            if len(u)>1: continue
            if ch==u: return s.press(k)
            if ch==(u.upper() if u.isalpha() else US.get(u)): return s.press(k,(15,))
        raise KeyError(ch)
    def w(s,n): a=L[n]; return s.m.r[a]|s.m.r[a+1]<<8
    def text(s): return bytes(s.m.r[s.w('buf'):s.w('gs')]),bytes(s.m.r[s.w('ge'):s.w('tend')])
    def shot(s,fn,scale=2):
        from PIL import Image
        r=s.m.r; io=s.m.io; pal=[(0,0,0),(255,255,255),(136,57,50),(103,182,189),(139,63,150),(85,160,73),(64,49,141),(191,206,114)]+[(120,120,120)]*6+[(120,105,196)]+[(159,159,159)]
        im=Image.new('RGB',(320,200))
        for y in range(200):
            for x in range(40):
                b=r[0xe000+(y>>3)*320+x*8+(y&7)]; c=r[0xcc00+(y>>3)*40+x]
                for i in range(8): im.putpixel((x*8+i,y),pal[c>>4] if b>>(7-i)&1 else pal[c&15])
        if io[0x15] :
            sx=io[0]+256*io[0x10]-24; sy=io[1]-50; p=0xc000+64*r[0xcff8]
            for y in range(21):
                for x in range(24):
                    if r[p+y*3+x//8]>>(7-x%8)&1 and 0<=sx+x<320 and 0<=sy+y<200: im.putpixel((sx+x,sy+y),pal[2])
        im.resize((320*scale,200*scale),0).save(fn)
if __name__=='__main__':
    s=C64({b'SAMPLE':open('sample.txt','rb').read()}); s.idle(); s.shot('a.png')
    s.press('SP'); 
    for ch in 'jfskgw nfs jxks': pass
    s.idle()
    for ch in 'mfs;gw': s.us(ch)
    s.shot('b.png'); print(s.text())
    s.press('F3'); 
    for c in 'sample': s.press(c)
    s.shot('c0.png')
    s.press('RET'); print(s.m.r[L['msg']]);
    s.press('y'); 
    for c in 'sample': s.press(c)
    s.press('RET'); s.shot('c.png'); s.press('F1'); s.shot('d.png')
    from PIL import Image
    W=Image.new('RGB',(1290,1220))
    for i,n in enumerate('a b c0 c d'.split()): W.paste(Image.open(n+'.png'),(i%2*650,i//2*410))
    W.save('all.png')
