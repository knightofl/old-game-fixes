from labpath import LAB,PCE
# 화면 렌더러 (MAME taitosj_v 규칙 기반, 수평 스크롤/열 스크롤/우선순위)
import numpy as np
from PIL import Image
PROM=open(LAB+'/roms/elevator/eb16.ic22','rb').read()
def pal(mem):
    P=[]
    def w(b0,b1,b2):
        t=1/1000+1/470+1/270; return int(round(255*(b0/1000+b1/470+b2/270)/t))
    for i in range(64):
        a=int(mem[0xd200+2*i]);b=int(mem[0xd201+2*i]); n=lambda v,k:((~v)>>k)&1
        P.append((w(n(b,6),n(b,7),n(a,0)),w(n(b,3),n(b,4),n(b,5)),w(n(b,0),n(b,1),n(b,2))))
    return P
def chars(mem,bank):
    base=0x9000+(0x1800 if bank else 0); r=mem[base:base+0x1800].astype(np.uint8)
    pl=[np.unpackbits(r[k*0x800:(k+1)*0x800]).reshape(256,8,8) for k in range(3)]
    return (pl[0]*1+pl[1]*2+pl[2]*4)[:,:,::-1]
def sprites(mem,bank):
    c=chars(mem,bank); s=np.zeros((64,16,16),np.uint8)
    for i in range(64): s[i,:8,:8]=c[4*i];s[i,:8,8:]=c[4*i+1];s[i,8:,:8]=c[4*i+2];s[i,8:,8:]=c[4*i+3]
    return s
def render(mem):
    P=pal(mem); mode=int(mem[0xd600]); cb0=int(mem[0xd506]);cb1=int(mem[0xd507]); pr=int(mem[0xd300])&0x1f
    img=np.full((256,256),8*(cb1&7),np.uint8)
    order=[];mask=0
    for j in range(4):
        d=PROM[0x10*(pr&15)+mask]&15; d=(d>>2) if pr&16 else d&3; mask|=1<<d; order.insert(0,d)
    f1=(3,1,-1);f2=(8,10,12)
    for w in order:
        if w==0:
            if not mode&0x80: continue
            sp=[sprites(mem,0),sprites(mem,1)]
            for s in range(31,-1,-1):
                k=(s-1)&31
                if 16<=k<=23: continue
                o=0xd100+k*4; sx=(int(mem[o])-1)&255; sy=(240-int(mem[o+1]))&255
                if sy>=240: continue
                fl=int(mem[o+2]);cd=int(mem[o+3]); g=sp[(cd>>6)&1][cd&63]; col=8*(2*((cb1>>4)&3)+((fl>>2)&1))
                if fl&1:g=g[:,::-1]
                if fl&2:g=g[::-1]
                for y in range(16):
                    if sy+y>255: continue
                    for x in range(16):
                        if g[y,x]:
                            for X in (sx+x,sx+x-256):
                                if 3<=X<254: img[sy+y,X]=col+g[y,x]
        else:
            L=w-1
            if not mode&(0x10<<L): continue
            cb=[(cb0>>3)&1,(cb0>>7)&1,(cb1>>3)&1][L]; col=[cb0&7,(cb0>>4)&7,cb1&7][L]
            c=chars(mem,cb); vr=mem[0xc400+0x400*L:0xc800+0x400*L].reshape(32,32); bm=c[vr].transpose(0,2,1,3).reshape(256,256)
            sx=int(mem[0xd500+2*L]); sx=-(sx&0xf8)+((sx+f1[L])&7)+f2[L]; sy0=int(mem[0xd501+2*L])
            out=np.zeros((256,256),np.uint8)
            for i in range(32): out[:,8*i:8*i+8]=np.roll(bm[:,8*i:8*i+8],-(int(mem[0xd000+32*L+i])+sy0),axis=0)
            out=np.roll(out,sx,axis=1)
            m=out!=0; img[m]=col*8+out[m]
    A=np.array(P,np.uint8)[img]; return Image.fromarray(A[16:240])
if __name__=='__main__':
    import sys
    from ea import EA
    e=EA()
    im=[]
    for n in (600,600,300,300): e.run(n); im.append(render(e.mem))
    W=Image.new('RGB',(256*4,224)); [W.paste(x,(256*i,0)) for i,x in enumerate(im)]; W.save('shot.png')
