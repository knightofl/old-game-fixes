import sys
from tamper2 import *
def sheet(ims,f):
    W=Image.new('RGB',(256*len(ims),236)); D=ImageDraw.Draw(W)
    for i,(n,x) in enumerate(ims): W.paste(x,(256*i,12)); D.text((256*i,0),n)
    W.save(f)
k=sys.argv[1]
if k=='hb':
    e=mk([(0x1274,0),(0x1275,0),(0x1276,0)]); e.set('evmask',2); ims=[]
    for j in range(10):
        e.run(1500); stat('hb%d'%j,e)
        if j in(0,1,3,5,9): ims.append(('hb%d'%j,render(e.mem)))
    sheet(ims,'t_hb.png')
if k=='cr':   # 저작권 글자 하나 바꿈 (TAITO 의 O -> A) 7211..
    for c in (0,1):
        e=mk([(0x7213,0x1c)] if c else []); e.inp(dsw3=0xbf if 0 else 0xff); e.run(200); coin(e,3); start(e); e.run(900)
        # 여러번 죽인다
        for d in range(3):
            t=0
            while e.b(0x80ac)!=6 and t<6000: e.run(10); t+=10
            e.run(400)
            stat('cr%d death%d'%(c,d),e)
