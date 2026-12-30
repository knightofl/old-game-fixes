from ea import EA
from shot import render
from PIL import Image
def coin(e,n=1):
    for _ in range(n):
        e.inp(in2=0xdf); e.run(4); e.inp(in2=0xff); e.run(4)
def start(e): e.inp(in2=0xbf); e.run(6); e.inp(in2=0xff)
if __name__=="__main__":
    e=EA(); e.run(200); coin(e,5); e.run(60); print('credits',e.b(0x80a2),'ac',e.b(0x80ac),'8244-6',e.mem[0x8244:0x8248].tobytes().hex())
    start(e); e.run(100); print('credits',e.b(0x80a2),'ac',e.b(0x80ac),e.mem[0x8244:0x8248].tobytes().hex())
    # 게임 오버까지: 목숨 0 으로 만들고 방치
    t=0
    while e.b(0x80ac)!=3 and t<20000:
        if e.b(0x80ac)==5: e.mem[0x8234]=0
        e.run(10); t+=10
    print('t',t,'ac',e.b(0x80ac),'cr',e.b(0x80a2),e.mem[0x8244:0x8248].tobytes().hex())
    e.run(60); ims=[render(e.mem)]
    e.set('evmask',16); e.set('watchlo',0xc620);e.set('watchhi',0xc640)
    e.inp(in0=0xff&~0x18); start(e); e.run(20); ims.append(render(e.mem)); print('hold',e.mem[0xc62e:0xc634].tobytes().hex(),'ac',e.b(0x80ac),e.mem[0x8244:0x8248].tobytes().hex()); e.run(100); print('hold2',e.mem[0xc62e:0xc634].tobytes().hex(),'ac',e.b(0x80ac))
    e.inp(in0=0xff); e.run(4); ims.append(render(e.mem)); print('rel',e.mem[0xc62e:0xc634].tobytes().hex(),'ac',e.b(0x80ac),e.mem[0x8244:0x8248].tobytes().hex())
    print([(hex(p),hex(a),hex(v)) for c,t,p,a,v in e.events()][:30])
    W=Image.new('RGB',(256*3,224)); [W.paste(x,(256*i,0)) for i,x in enumerate(ims)]; W.save('egg.png')
    
