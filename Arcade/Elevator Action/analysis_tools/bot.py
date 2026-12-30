import sys,random,pickle
from ea import EA
import numpy as np
def play(seed,frames,dips={},two=False,hook=None,god=False,smart=True):
    e=EA(); r=random.Random(seed); e.inp(**dips); f=0; cur=0xff; left=0; 
    e.run(200)
    while f<frames:
        ac=e.b(0x80ac)
        if ac!=5 and ac!=6:
            in2=0xff
            if (f//4)%8<2: in2&=~0x20
            if (f//4)%8==4 and r.random()<.3: in2&=~0x10
            if (f//4)%8==6: in2&=~(0x80 if two else 0x40)
            e.inp(in2=in2,in3=0xff if (f//4)%64<2 else 0xef)
        else: e.inp(in2=0xff,in3=0xef)
        if left<=0:
            left=r.randint(2,14); cur=0xff
            x=r.random()
            if x<.36:cur&=~1
            elif x<.72:cur&=~2
            y=r.random()
            if y<.35:cur&=~4
            elif y<.5:cur&=~8
        left-=1; c=cur
        if r.random()<.25:c&=~0x10
        if r.random()<.06:c&=~0x20
        e.inp(in0=c,in1=c)
        if hook: hook(e,f)
        e.run(4); f+=4
    return e
def save(e,name):
    t,a,p=e.xr(); np.savez_compressed('cov/%s.npz'%name,ex=e.ex.copy(),mex=e.mex.copy(),t=t.astype(np.int8),a=a.astype(np.uint16),p=p.astype(np.uint16))
if __name__=='__main__':
    n=sys.argv[1]; 
    if n=='att': e=EA(); e.run(12000)
    elif n[0]=='p':
        s=int(n[1:]); d=[{},{'dsw3':0xbf},{'dsw3':0x7c,'dsw1':0xff},{'dsw1':0x3b,'dsw3':0x90},{'dsw3':0xbc},{'dsw3':0x9f}][s%6]
        e=play(s,20000,d,two=s%3==2)
    save(e,n); print(n,(e.ex>0).sum(),'bld',e.b(0x8237),'score',e.mem[0x834d:0x8353].tobytes().hex())
