from emu import *
import build,g9
s=C64(); s.idle(); c=s.c; m=s.m.r; bad=[];cy=0;n=0
def cell(col,row):
    v=0
    for r in range(10):
        for x in range(10):
            X=col*5+x;Y=row*10+r
            if m[0xe000+(Y>>3)*320+(X>>3)*8+(Y&7)]>>(7-(X&7))&1: v|=1<<(r*16+15-x)
    return v
for i,(k,g) in enumerate(g9.S.items()):
    col,row=i*7%63,i%19; code=build.code(k); m[L['ch']]=code>>8; m[L['ch2']]=code&255; m[L['w']]=2; m[L['col']]=col; m[L['row']]=row
    m[0xe000:0xfe00]=bytes([255 if i&1 else 0])*7680
    m[L['cidx']]=0;m[L['cidx']+1]=0xd6;m[1]=0x34; c.y=col
    c.pc=L['pcdraw']; c.sp=0xf0; m[0x1f1]=0xfe;m[0x1f2]=0x0f; c.p|=4; t=c.processorCycles
    while c.pc!=0x0fff: c.step()
    cy+=c.processorCycles-t; v=cell(col,row)
    if i%50==0:                                     # nothing outside the cell may change
        on=sum(bin(b).count('1') for b in m[0xe000:0xfe00]); assert on-bin(v).count('1')==(61440-100 if i&1 else 0)
    if v!=g:
        bad.append(k in g9.KS)
        if bad[-1]: print("KS",chr(0xac00+k[0]*588+k[1]*28+k[2]),hex(code),[i for i,e in enumerate(build.exc) if e==k])
print('avg cycles',cy//11172,'different',len(bad),'in KS X 1001',sum(bad))
