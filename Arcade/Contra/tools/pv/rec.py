import struct,sys
def rec(f,adr,fr):
    d=open('runtime/pv/%s.trc'%f,'rb').read(); i=0
    while i+40+0x5400<=len(d):
        b,a,b2,k,fx=struct.unpack('>BHBHI',d[i:i+10]); m=d[i+40:i+40+0x5400]
        if a==adr and fx==fr:
            print('bank',b,'regs',d[i+10:i+21].hex(),'out',d[i+21:i+32].hex(),'io',d[i+32:i+40].hex()); j=i+40+0x5400; print(' '.join('%04X:%02X>%02X'%(d[q]<<8|d[q+1],m[(d[q]<<8|d[q+1])-0xc00],d[q+2]) for q in range(j,j+3*k,3))[:1500])
            for r in sys.argv[4:]: x,n=r.split(':'); x=int(x,16); print(r,m[x-0xc00:x-0xc00+int(n)].hex(' '))
        i+=40+0x5400+3*k
rec(sys.argv[1],int(sys.argv[2],16),int(sys.argv[3]))
