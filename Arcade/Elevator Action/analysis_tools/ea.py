from labpath import LAB,PCE
import ctypes as C, os
import numpy as np
D=LAB+'/'
class EA:
    n=0
    def __init__(s,set_='',mcu=True):
        import shutil,tempfile
        EA.n+=1; t=tempfile.mktemp(suffix='.so'); shutil.copy(D+'emu/ea.so',t); s.l=C.CDLL(t); os.unlink(t)
        l=s.l
        s.mem=np.ctypeslib.as_array((C.c_uint8*65536).in_dll(l,'mem')); s.gfx=np.ctypeslib.as_array((C.c_uint8*0x8000).in_dll(l,'gfx'))
        s.mcu=np.ctypeslib.as_array((C.c_uint8*2048).in_dll(l,'mcurom'))
        s.ex=np.ctypeslib.as_array((C.c_uint32*65536).in_dll(l,'excnt')); s.mex=np.ctypeslib.as_array((C.c_uint32*2048).in_dll(l,'mexcnt'))
        rd=lambda f:np.frombuffer(open(D+f,'rb').read(),np.uint8)
        s.mem[:0x8000]=rd('main%s.bin'%set_); s.gfx[:]=rd('gfx.bin' if set_!='b' else 'gfxb.bin'); s.mcu[:]=rd('mcu.bin')
        if set_=='b':
            r6=(C.c_uint8*0x4000).in_dll(l,'rom6'); r=np.ctypeslib.as_array(r6); r[0x2000:]=0xff; r[0x3000:]=rd('blx.bin'); mcu=False
        s.set('hasmcu',1 if mcu else 0); l.ea_reset()
    def set(s,n,v,t=C.c_int): t.in_dll(s.l,n).value=v
    def get(s,n,t=C.c_int): return t.in_dll(s.l,n).value
    def inp(s,**k):
        for a,v in k.items(): s.set(a,v,C.c_uint8)
    def run(s,n=1): return s.l.ea_run(n)
    def xr(s):
        p=C.POINTER(C.c_uint64).in_dll(s.l,'ht'); a=np.ctypeslib.as_array(p,(1<<22,)); a=a[a!=0]; return ((a>>np.uint64(32)).astype(int)-1),((a>>np.uint64(16))&np.uint64(0xffff)).astype(int),(a&np.uint64(0xffff)).astype(int)
    class Ev(C.Structure): _fields_=[('cyc',C.c_long),('pc',C.c_uint16),('a',C.c_uint16),('v',C.c_uint8),('t',C.c_uint8)]
    def events(s,clear=True):
        n=s.get('nev'); e=(s.Ev*(1<<20)).in_dll(s.l,'evs'); r=[(e[i].cyc,e[i].t,e[i].pc,e[i].a,e[i].v) for i in range(n)]
        if clear: s.set('nev',0)
        return r
    def b(s,a): return int(s.mem[a])
    def w(s,a): return int(s.mem[a])|int(s.mem[a+1])<<8
