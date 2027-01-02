import sys,zlib,struct,collections
import os; T=os.path.dirname(os.path.abspath(__file__))
n=sys.argv[1]; d='/tmp/opencode/win/'+n+'/'
import glob
src=open(T+'/montage.py').read(); src=src[src.index('def rd'):src.index('\ndef ',src.index('def rd')+5) if '\ndef ' in src[src.index('def rd')+5:] else None]
exec(src.split('\nout')[0].split('\nfs')[0])
r=rd(glob.glob(d+'p/f*.png')[0]); w,h,px=r[0],r[1],r[2]
v=open(d+'vram.bin','rb').read(); g=open(d+'regs.bin','rb').read(); pal=open(d+'pal.bin','rb').read()
page=(g[2]>>5)&3; vs=g[23]
def m(x,y): b=v[page*0x8000+((y+vs)&255)*128+x//2]; return b>>4 if x%2==0 else b&15
def p(x,y):
    row=px[y]; return tuple(row[x*3:x*3+3]) if isinstance(row,(bytes,bytearray)) else tuple(row[x])
best=None
for oy in (9,):
    c=collections.defaultdict(collections.Counter)
    for y in range(0,min(212,h-oy),3):
        for x in range(1,256,3): c[m(x,y)][p(x,y+oy)]+=1
    s=sum(k.most_common(1)[0][1] for k in c.values()); 
    if not best or s>best[0]: best=(s,oy)
oy=best[1]; c=collections.defaultdict(collections.Counter)
H=min(212,h-oy)
for y in range(H):
    for x in range(256): c[m(x,y)][p(x,y+oy)]+=1
mp={k:q.most_common(1)[0][0] for k,q in c.items()}
bad=[(x,y) for y in range(H) for x in range(256) if p(x,y+oy)!=mp[m(x,y)]]
bad=[b for b in bad if b[0]]
def rgb(k): return ((pal[2*k]>>4&7),(pal[2*k+1]&7),(pal[2*k]&7))
cols=' '.join(f'{k}:{rgb(k)}>{tuple(round(a*7/255) for a in mp[k])}' for k in sorted(mp) if rgb(k)!=tuple(round(a*7/255) for a in mp[k]))
print(n,'줄 어긋남',oy,'다른 픽셀',len(bad),'/',H*256,'범위',(min(b[0] for b in bad),min(b[1] for b in bad),max(b[0] for b in bad),max(b[1] for b in bad)) if bad else '-','색 차이',cols or '없음')
print('----')
oy=9
def chunk(t,b): return struct.pack('>I',len(b))+t+b+struct.pack('>I',zlib.crc32(t+b))
rows=[]
box=None
A=[[tuple(round(q*255/7) for q in rgb(m(x,y))) for x in range(256)] for y in range(212)]
B=[[p(x,y+oy) for x in range(256)] for y in range(212)]
rows=b''.join(b'\0'+b''.join(bytes(t) for t in A[y]+B[y]) for y in range(212))
open('/tmp/opencode/win/'+n+'.png','wb').write(b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',struct.pack('>IIBBBBB',512,212,8,2,0,0,0))+chunk(b'IDAT',zlib.compress(rows))+chunk(b'IEND',b''))
R={'pause':(56,32,200,96),'buy':0,'items':0,'amap':0,'smap':0,'msg':0,'over':(0,0,256,212)}
R={'pause':(56,32,200,96),'buy':(21,32,231,97),'items':(21,32,231,120),'amap':(56,21,106,122),'smap':(66,33,206,127),'msg':(21,32,231,128)}
if n in R:
    x0,y0,x1,y1=R[n]; c=collections.defaultdict(collections.Counter)
    for y in range(y0,y1):
        for x in range(x0,x1): c[m(x,y)][p(x,y+oy)]+=1
    mp={k:q.most_common(1)[0][0] for k,q in c.items()}
    bad=[(x,y) for y in range(y0,y1) for x in range(x0,x1) if p(x,y+oy)!=mp[m(x,y)]]
    print('창',n,'다른 픽셀',len(bad),'/',(x1-x0)*(y1-y0),(min(b[0] for b in bad),min(b[1] for b in bad),max(b[0] for b in bad),max(b[1] for b in bad)) if bad else '')
    c=collections.Counter(b[0] for b in bad); r=collections.Counter(b[1] for b in bad)
    inn=[b for b in bad if x0+3<b[0]<x1-4 and y0+3<b[1]<y1-4]
    print('안쪽',n,len(inn),inn[:10])
