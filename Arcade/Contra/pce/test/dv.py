# 캐시의 셀마다 VRAM과 자료(celldir, cells)를 대조하고 표의 칸을 적는다
R=__import__('os').path.dirname(__import__('os').path.abspath(__file__))+'/../../'; v=open(R+'runtime/vram.bin','rb').read(); r=open(R+'runtime/ram.bin','rb').read(); L={}
for l in open(R+'pce/build/contra.lbl'): _,a,n=l.split(); L[n[1:]]=int(a,16)-0x2000
D=open(R+'pce/gen/celldir.bin','rb').read(); C=open(R+'pce/gen/cells.bin','rb').read()
def cell(c):
    lo,hi,b,h=D[c*4:c*4+4]
    if hi==0: return bytes(128)
    n=(h&15)+1; t=h>>4; a=b*8192+((hi<<8|lo)-0x4000); o=b''
    for p in range(4): o+=bytes(2*t)+C[a:a+2*n]+bytes(2*(16-t-n)); a+=2*n
    return o
tl,th=L['sp_tl'],L['sp_th']; bad=[]
info={}
for y in range(220):
    if r[th+y]==255: continue
    t=r[th+y]; c=(t&31)<<8|r[tl+y]
    w=lambda k:v[(0x4700+k*64)*2:(0x4700+k*64)*2+128]
    if t&0x80: kind='8'; ok=None
    elif t&0xE0==0x20: kind='32'; ok=[w(y+j)==cell(c|k) for j,k in enumerate((2,0,3,1))]
    else: kind='16'; ok=[w(y)==cell(c)]
    info[y]=(kind,hex(t<<8|r[tl+y]))
    if ok and not all(ok): bad.append((y,kind,hex(c),ok))
print('틀린 셀',bad)
tick=r[L['sp_tick']]
for i in range(64):
    s=[v[(0x7E00+i*4+k)*2]|v[(0x7E00+i*4+k)*2+1]<<8 for k in range(4)]
    if s[0] and s[2]>=0x238:
        y=(s[2]-0x238)//2; print(i,'x',s[1]-32,'y',s[0]-64,'셀',y,info.get(y),hex(s[3]),'나이',(tick-r[L['sp_use']+y//4])&255)
