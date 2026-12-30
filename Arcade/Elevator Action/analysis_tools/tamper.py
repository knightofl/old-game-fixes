from ea import EA
from shot import render
from bot import play
from PIL import Image
from egg import coin,start
import ctypes as C
def go(name,patch,frames=2600,mcu=None,setup=None):
    e=EA(); 
    for a,v in patch: e.mem[a]=v
    if mcu:
        for a,v in mcu: e.mcu[a]=v
        e.l.ea_reset()
    e.set('evmask',2|4|16); e.set('watchlo',0x8232); e.set('watchhi',0x8233)
    res=[]
    for f in range(0,frames,200): e.run(200)
    ev=e.events()
    print(name,'ac',e.b(0x80ac),'pc','%04x'%e.l.ea_step1(),'8642',hex(e.b(0x8642)),'85c4',hex(e.b(0x85c4)),'82f5',hex(e.b(0x82f5)),'824e',hex(e.b(0x824e)),'8232',e.b(0x8232),'c790',hex(e.b(0xc790)),'mcuram',e.mcu.shape, 'busW',len([x for x in ev if x[1]==2]),[(hex(x[3]),hex(x[4])) for x in ev if x[1]==2][:12])
    return render(e.mem)
if __name__=='__main__':
    ims=[go('normal',[]), go('TAITO->TAIT0',[(0x7215,0x10)] and [(0x720f+4,0x1c),(0x720f+2,0x32)]), go('rom byte',[(0x5000,0x11)]), go('no heartbeat',[(0x1274,0),(0x1275,0),(0x1276,0)])]
    W=Image.new('RGB',(256*len(ims),224)); [W.paste(x,(256*i,0)) for i,x in enumerate(ims)]; W.save('tamper.png')
