from labpath import LAB,PCE
import ctypes as C, numpy as np, tempfile, shutil, os, re
class E:
    def __init__(s,rom=PCE+'/build/ea.pce',lbl=PCE+'/build/ea.lbl'):
        t=tempfile.mktemp(suffix='.so'); shutil.copy(LAB+'/pce_test/pcemu.so',t); l=s.l=C.CDLL(t); os.unlink(t)
        A=lambda n,ty,k:np.ctypeslib.as_array((ty*k).in_dll(l,n))
        s.rom=A('rom',C.c_uint8,0x100000); s.ram=A('ram',C.c_uint8,8192); s.vram=A('vram',C.c_uint16,0x8000); s.cram=A('cram',C.c_uint16,512); s.fb=A('fb',C.c_uint32,256*263); s.prof=A('prof',C.c_uint64,32*8192); s.trpc=A('trpc',C.c_uint32,65536); s.pad=A('pad',C.c_uint8,2); s.sat=A('sat',C.c_uint16,256); s.vr=A('vr',C.c_uint16,32)
        d=open(rom,'rb').read(); s.rom[:len(d)]=np.frombuffer(d,np.uint8); s.lab={}
        for x in open(lbl):
            m=re.match(r'al (\w+) \.(\S+)',x)
            if m: s.lab[m[2]]=int(m[1],16)
        l.pce_reset()
    def g(s,n,t=C.c_int): return t.in_dll(s.l,n).value
    def st(s,n,v,t=C.c_int): t.in_dll(s.l,n).value=v
    def frame(s,n=1):
        for _ in range(n):
            r=s.l.pce_frame()
            if r==2: raise Exception('멈춤 '+s.where())
        return r
    def syms(s):
        bank={0x4000:1,0x6000:2,0x8000:3,0xa000:4}
        return s.lab
    def name(s,pc,b=None):
        best=None
        for k,v in s.lab.items():
            if v<=pc and (best is None or v>best[1]) and pc-v<3000 and not k.startswith(('_','L_','T_')): 
                best=(k,v)
        return '%s+%d'%(best[0],pc-best[1]) if best else hex(pc)
    def trace(s,n=40):
        k=s.g('trn'); return [int(s.trpc[(k-n+i)&65535]) for i in range(n)]
    def where(s): return ' '.join('%02X:%04X'%(x>>16,x&65535) for x in s.trace(24))
    def z(s,a): return int(s.ram[a-0x8000+0x1800]) if a>=0x8000 else int(s.ram[a])
    def img(s):
        from PIL import Image
        f=s.fb[:256*224].reshape(224,256); r=(f>>3&7)*255//7;g=(f>>6&7)*255//7;b=(f&7)*255//7
        return Image.fromarray(np.dstack([r,g,b]).astype(np.uint8))
