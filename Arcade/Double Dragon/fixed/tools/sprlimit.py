# Port: dots lost by the limit of 16 sprite cells per line. Frames recorded with tools/mame/introvram.lua (K_AT); usage: python3 -I tools/sprlimit.py FRAME...
import struct,sys
import os; R=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))+'/runtime/'
def comp(w,b,limit):
    out={}
    cnt={}; own={}
    for i in range(64):
        y,x,p,a=w[b+4*i:b+4*i+4]
        if not y: continue
        cw=2 if a&0x100 else 1; H=(16,32,64,64)[a>>12&3]; base=p>>1
        if cw==2: base&=~1
        if H>=32: base&=~2
        for l in range(H):
            Y=y-64+l
            if not 0<=Y<224: continue
            sl=H-1-l if a&0x8000 else l
            for c in range(cw):
                n=cnt.get(Y,0)
                if limit and n>=16: continue
                cnt[Y]=n+1
                sc=(cw-1-c) if a&0x800 else c
                q=(base+sc+2*(sl//16))*64+sl%16
                pl=w[q],w[q+16],w[q+32],w[q+48]
                if not any(pl): continue
                for k in range(16):
                    bit=k if a&0x800 else 15-k; v=sum((pl[j]>>bit&1)<<j for j in range(4)); X=x-32+16*c+k
                    if v and 0<=X<240 and (X,Y) not in own: own[X,Y]=(a&15,v)
    return own,max(cnt.values(),default=0)
if __name__!="__main__": sys.argv=[""]
last=None
for t in sys.argv[1:]:
    d=open(R+f'iv_{t}.bin','rb').read();w=struct.unpack('<32768H',d[:65536]);
    r=[]
    for b in (0x800,0x7f00):
        A,m=comp(w,b,0);B,_=comp(w,b,1);df=[k for k in A if A[k]!=B.get(k)]
        xs=[k[0] for k in df];ys=[k[1] for k in df]; r.append((m,len(df),(min(xs),min(ys),max(xs),max(ys)) if df else ''))
    r=max(r,key=lambda z:z[1])
    if r[1:]!=last: print('frame',t,'cells per line max',r[0],'lost dots',r[1],r[2]); last=r[1:]
