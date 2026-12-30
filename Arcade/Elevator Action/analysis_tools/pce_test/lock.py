# 아케이드 원본(에뮬레이터)과 PC엔진판을 한 틱씩 나란히 돌려 작업 램을 견준다
import sys,re,os,collections,random; from labpath import LAB,PCE; 
import numpy as np, ctypes as C, tempfile, shutil
import ea
from emu import E
class EA2(ea.EA):
    def __init__(s,**k):
        o=ea.shutil if hasattr(ea,'shutil') else None
        import shutil as sh
        real=sh.copy; sh.copy=lambda a,b: real(a.replace('emu/ea.so','emu/ea_t.so'),b)
        os.chdir(LAB+''); super().__init__(**k); sh.copy=real
    def until(s,pc,n=600): return s.l.ea_until(pc,C.c_long(n))
VARS={}
for ln in open(LAB+'/ref/src/elevator_main.asm',encoding='utf8'):
    m=re.match(r'^(\w+)\s+equ\s+0*(8[0-7][0-9a-f]{2})h\s*;?\s*(.*)',ln)
    if m: VARS[int(m[2],16)]=(m[1],m[3][:40])
K=sorted(VARS)
def nm(a):
    import bisect
    i=bisect.bisect_right(K,a)-1; return '%s+%d'%(VARS[K[i]][0],a-K[i])
SKIP=set(range(0x8700,0x8800))|set(range(0x805b,0x8081))|set(range(0x8642,0x8643))|set(range(0x8647,0x864a))|set(range(0x85c1,0x8607))|set(range(0x82f2,0x82f6))|set(range(0x8244,0x824a))|set(range(0x81c9,0x81ce))|{0x80aa,0x80ab,0x8238}|set(range(0x824b,0x824d))
SKIP|=set(range(0x860b,0x862f))  # 로고 목록(주소가 다르다)
SKIP|={0x823c,0x823d}
def cmpram(a,b):
    A=a.mem[0x8000:0x8700].astype(int); B=b.ram[0x1800:0x1f00].astype(int); d=np.nonzero(A!=B)[0]; r=[]
    for i in d:
        x=0x8000+int(i)
        if x in SKIP: continue
        # 램 주소의 위 바이트(80h~87h -> 38h~3Fh), 화면 주소(C4~D3 -> 24~33)
        if 0x80<=A[i]<0x88 and B[i]==A[i]-0x48: continue
        if 0xc4<=A[i]<0xd4 and B[i]==A[i]-0xa0: continue
        r.append((x,int(A[i]),int(B[i])))
    return r
