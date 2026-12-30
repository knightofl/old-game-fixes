import numpy as np
from PIL import Image,ImageDraw
from ea import EA
from shot import pal
g=np.fromfile('gfx.bin',np.uint8)
def setimg(base,P,bank,pals,spr=False,scale=2):
    r=g[base+(0x1800 if bank else 0):][:0x1800]; pl=[np.unpackbits(r[k*0x800:(k+1)*0x800],bitorder='little').reshape(256,8,8) for k in range(3)]
    c=pl[0]+pl[1]*2+pl[2]*4
    if spr:
        n=64; W=16;H=4; cell=16
        t=[np.block([[c[4*i],c[4*i+1]],[c[4*i+2],c[4*i+3]]]) for i in range(64)]
    else: W=32;H=8;cell=8;t=[c[i] for i in range(256)]
    im=Image.new('RGB',(W*(cell+1)+10,H*(cell+1)),(60,0,60)); A=np.array(P,np.uint8)
    for i,x in enumerate(t): im.paste(Image.fromarray(A[x+8*pals]),(i%W*(cell+1)+10,i//W*(cell+1)))
    return im.resize((im.width*scale,im.height*scale),0)
if __name__=='__main__':
    e=EA(); e.run(1700); P=pal(e.mem); e2=EA(); e2.run(500); P2=pal(e2.mem)
    print('game cb',hex(e.mem[0xd506]),hex(e.mem[0xd507]),'title',hex(e2.mem[0xd506]),hex(e2.mem[0xd507]))
    ims=[setimg(0,P,0,0),setimg(0,P,1,1),setimg(0,P,0,5,True),setimg(0,P,1,6,True),setimg(0x3000,P2,0,0),setimg(0x3000,P2,1,1)]
    H=sum(i.height+6 for i in ims); W=max(i.width for i in ims); o=Image.new('RGB',(W,H),(255,255,255)); y=0
    for i in ims: o.paste(i,(0,y)); y+=i.height+6
    o.save('sheet.png'); print(o.size)
