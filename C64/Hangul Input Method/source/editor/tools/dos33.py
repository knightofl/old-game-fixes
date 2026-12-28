import sys
def ts(d,t,s): o=(t*16+s)*256; return d[o:o+256]
def files(d):
    v=ts(d,17,0); t,s=v[1],v[2]; out={}
    while t:
        c=ts(d,t,s)
        for i in range(7):
            e=c[11+i*35:11+i*35+35]
            if e[0] in(0,255): continue
            n=bytes(b&127 for b in e[3:33]).decode('latin1').rstrip()
            tt,tss=e[0],e[1]; data=b''
            while tt:
                l=ts(d,tt,tss)
                for k in range(12,256,2):
                    if l[k] or l[k+1]: data+=ts(d,l[k],l[k+1])
                tt,tss=l[1],l[2]
            out[n]=(e[2],data)
        t,s=c[1],c[2]
    return out
if __name__=='__main__':
    for p in sys.argv[1:]:
        print(p)
        for n,(t,x) in files(open(p,'rb').read()).items(): print(hex(t),repr(n),len(x),x[:4].hex(), hex(x[0]|x[1]<<8) if t&4 else '', (x[2]|x[3]<<8) if t&4 else '')
