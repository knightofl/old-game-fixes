# whole-stage type maps from the ROM. smap.py [codes] : list of places of each code; cells in tiles
import collections
B={b:open(f'regions/main_bank{b}_6000.bin','rb').read() for b in '15894'}
w=lambda b,a:int.from_bytes(B[b][a-0x6000:a-0x6000+2],'big')
def types(n):
    d,o=(B['8'],n*8) if n<0x400 else (B['9'],(n-0x400)*8)
    return [[d[o+2*r+c//2]>>(4*(1-c%2))&15 for c in range(4)] for r in range(4)]   # [line y][col x]
def strip(s): return [w('1',0x6000+s*16+2*i) for i in range(8)]
M={}
for st,base,n,ty,le in((0,0x6940,80,3,0x654),(3,0x6AE0,40,1,0x4EE),(6,0x6C30,208,3,0x17DE)):
    rows=[] # rows[p] = list over the 32 tiles across, p = 8 pixel steps of progress from map start
    for k in range(le//32+1):
        bl=strip(w('5',base+2*k))
        for n_ in range(4):
            l=3-n_; row=[]
            for b in bl:
                t=types(b)
                row+= t[l] if ty==3 else [t[r][l] for r in range(4)]
            rows.append(row)
    M[st]=rows
for st,base in((2,0x69E0),(5,0x6B30)):
    g=[[0]*32 for _ in range(32)]
    for c in range(8):
        for r in range(8):
            t=types(w('5',base+2*(c*8+r)))
            for y in range(4):
                for x in range(4): g[r*4+y][c*4+x]=t[y][x]
    M[st]=g
if __name__=='__main__':
    for st,g in M.items():
        c=collections.Counter(v for r in g for v in r); print('stage',st,dict(c))
        for code in (2,3,5,6,7):
            pl=[(p,v) for p,r in enumerate(g) for v,x in enumerate(r) if x==code]
            if pl:
                # runs in p per v
                d=collections.defaultdict(list)
                for p,v in pl: d[v].append(p)
                out=[]
                for v in sorted(d):
                    ps=d[v]; s=ps[0]; q=s
                    for p in ps[1:]+[None]:
                        if p!=q+1 if p is not None else True: out.append(f'v{v*8:02X}:{s*8:X}-{q*8+7:X}'); s=p
                        q=p
                print(' code',code,len(out),'runs',' '.join(out[:60]))
    used=set()
