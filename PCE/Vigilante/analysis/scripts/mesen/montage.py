import zlib,struct,glob,re,sys,os
def read(p):
    b=open(p,'rb').read(); i=8; idat=b''
    while i<len(b):
        n=struct.unpack('>I',b[i:i+4])[0]; t=b[i+4:i+8]; d=b[i+8:i+8+n]; i+=12+n
        if t==b'IHDR': w,h,bd,ct=struct.unpack('>IIBB',d[:10])
        if t==b'PLTE': pal=d
        if t==b'IDAT': idat+=d
    ch={2:3,6:4,3:1,0:1}[ct]; raw=zlib.decompress(idat); st=w*ch; prev=bytearray(st); rows=[]; o=0
    for y in range(h):
        f=raw[o]; l=bytearray(raw[o+1:o+1+st]); o+=1+st
        for x in range(st):
            a=l[x-ch] if x>=ch else 0; bb=prev[x]; c=prev[x-ch] if x>=ch else 0
            if f==1: l[x]=(l[x]+a)&255
            elif f==2: l[x]=(l[x]+bb)&255
            elif f==3: l[x]=(l[x]+(a+bb)//2)&255
            elif f==4:
                pa,pb,pc=abs(bb-c),abs(a-c),abs(a+bb-2*c)
                l[x]=(l[x]+(a if pa<=pb and pa<=pc else bb if pb<=pc else c))&255
        prev=l
        rows.append([tuple(l[x*ch:x*ch+3]) if ch>=3 else tuple(pal[l[x]*3:l[x]*3+3]) for x in range(w)])
    return w,h,rows
def write(p,rows):
    h=len(rows); w=len(rows[0])
    raw=b''.join(b'\0'+bytes(v for px in r for v in px) for r in rows)
    ck=lambda t,d: struct.pack('>I',len(d))+t+d+struct.pack('>I',zlib.crc32(t+d))
    open(p,'wb').write(b'\x89PNG\r\n\x1a\n'+ck(b'IHDR',struct.pack('>IIBBBBB',w,h,8,2,0,0,0))+ck(b'IDAT',zlib.compress(raw))+ck(b'IEND',b''))
def montage(files,out,cw=96,ch=128,cols=6,scale=2):
    cells=[]
    for f in files:
        w,h,r=read(f); sx=int(re.search(r'_x(\d+)\.png',f).group(1))
        sx=int(sx*w/256) if w!=256 else sx
        x0=max(0,min(w-cw,sx-cw//2)); y0=max(0,h-ch-24)
        cells.append([row[x0:x0+cw] for row in r[y0:y0+ch]])
    n=len(cells); rows_=(n+cols-1)//cols
    canvas=[[(255,0,255)]*(cols*(cw+4)) for _ in range(rows_*(ch+4))]
    for k,c in enumerate(cells):
        ox=(k%cols)*(cw+4); oy=(k//cols)*(ch+4)
        for y,row in enumerate(c): canvas[oy+y][ox:ox+cw]=row
    big=[[px for px in r for _ in range(scale)] for r in canvas for _ in range(scale)]
    write(out,big)
    for k,f in enumerate(files): print(k//cols,k%cols,os.path.basename(f))
if __name__=='__main__':
    montage(sys.argv[2:],sys.argv[1])
