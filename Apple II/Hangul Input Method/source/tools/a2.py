"""Small Apple //e + Disk II emulator for the tests (Linux, gcc)."""
import ctypes,os,subprocess,tempfile
from PIL import Image
HERE=os.path.dirname(os.path.abspath(__file__))
ROMS=os.environ.get('A2ROMS','.')     # folder with Apple2e.rom, Apple2e_Enhanced.rom and DISK2.rom (not included)
def core():
    f=os.path.join(tempfile.gettempdir(),'a2core-%d.so'%os.getpid())
    subprocess.check_call(['gcc','-O2','-shared','-fPIC','-w','-Wl,-Bsymbolic','-o',f,os.path.join(HERE,'a2.c')]);return f
class A2:
    def __init__(s,dsk,enh=False,fill=None):
        f=core();s.l=l=ctypes.CDLL(f);os.unlink(f)
        g=lambda n,k:(ctypes.c_ubyte*k).in_dll(l,n)
        s.M,s.X,s.R,P6=g('M',65536),g('X_',65536),g('ROM',16384),g('P6',256)
        r=open(ROMS+'/'+('Apple2e_Enhanced.rom' if enh else 'Apple2e.rom'),'rb').read();s.R[:]=list(r[-16384:])
        P6[:]=list(open(ROMS+'/DISK2.rom','rb').read())
        if fill is not None:
            for i in range(0,0xc000): s.M[i]=s.X[i]=fill(i)
        s.M[0x3f4]=0
        d=open(dsk,'rb').read() if isinstance(dsk,str) else bytes(dsk);l.insert(d);l.get_cyc.restype=ctypes.c_long
        l.reset(int(enh))
    def run(s,n): s.l.run(ctypes.c_long(int(n)),0); assert not s.l.get_bad(),hex(s.l.get_PC())
    def type(s,t,gap=60000):
        if isinstance(t,str): t=t.replace('\n','\r').encode('latin1')
        k=s.l.typekeys(t,len(t),ctypes.c_long(gap)); s.run(300000); return k
    def shot(s,fn,sc=2):
        im=Image.new('L',(560,192));p=im.load()
        for y in range(192):
            a=0x2000+(y&7)*1024+(y>>3&7)*128+(y>>6)*40
            for x in range(40):
                for k,b in((0,s.X[a+x]),(7,s.M[a+x])):
                    for i in range(7):
                        if b>>i&1:p[x*14+k+i,y]=255
        im=im.resize((560*sc//1,384*sc),0) if sc>1 else im.resize((560,384),0);im.save(fn)
    def cell(s,row,col,w=1):
        o=[]
        for y in range(row*16,row*16+16):
            a=0x2000+(y&7)*1024+(y>>3&7)*128+(y>>6)*40;v=0
            for c in range(col,col+w):v|=((s.X,s.M)[c&1][a+c//2]&127)<<7*(c-col)
            o.append(v)
        return tuple(o)
    def text(s):
        o=[]
        for r in range(24):
            a=0x400+(r&7)*128+(r>>3)*40;l=''
            for x in range(40):
                for m in ([s.X,s.M] if s.l.get_col80() else [s.M]):
                    c=m[a+x]&127;l+=chr(c if c>=32 else c+64)
            o.append(l.rstrip())
        return o
