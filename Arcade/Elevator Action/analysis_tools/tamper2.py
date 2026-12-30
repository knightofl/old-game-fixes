from ea import EA
from shot import render
from egg import coin,start
from PIL import Image,ImageDraw
def mk(patch,comp=True):
    e=EA(); d=0
    for a,v in patch: d+=int(e.mem[a])-v; e.mem[a]=v
    if comp: e.mem[0x1e90]=(int(e.mem[0x1e90])+d)&255
    return e
def stat(n,e):
    ev=e.events(); w=[x for x in ev if x[1]==2]
    print(n,'ac',e.b(0x80ac),'pc','%04x'%e.l.ea_step1(),*['%04x=%02x'%(a,e.b(a)) for a in (0x8642,0x85c4,0x82f5,0x824e,0x8232,0xc790)],'cr',e.b(0x80a2),'MCUwr',len(w),sorted({(hex(x[3]),hex(x[4])) for x in w})[:14])
if __name__=='__main__':
    ims=[]
    for n,p in (('POST',[(0x5000,0x11)]),):
        e=mk(p,False); e.run(120); ims.append((n,render(e.mem))); stat(n,e)
    e=mk([(0x5000,0x11)]); e.set('evmask',2)
    for k in range(8): e.run(3000); stat('rom %d'%k,e)
    ims.append(('rom',render(e.mem)))
    e=mk([(0x1274,0),(0x1275,0),(0x1276,0)]); e.set('evmask',2)
    for k in range(12):
        e.run(60); stat('nohb %d'%k,e); 
        if k in(1,4,8,11): ims.append(('nohb%d'%k,render(e.mem)))
    W=Image.new('RGB',(256*len(ims),236)); D=ImageDraw.Draw(W)
    for i,(n,x) in enumerate(ims): W.paste(x,(256*i,12)); D.text((256*i,0),n)
    W.save('tamper.png')
