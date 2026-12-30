import sys
from trace import trace
from z80d import dis
def show(m,size,ent,lo,hi):
    code,own,xr,jpi=trace(m,ent,size)
    pc=lo
    while pc<hi:
        if pc in code:
            i=code[pc]
            a=i.t if i.t is not None else i.ref
            s=i.fmt if a is None else i.fmt.format(('L%04X'%a) if i.t is not None else ('%02x'%a if i.reftype in('i8','io') else '%04x'%a))
            x=xr.get(pc)
            if x: print('L%04X: ;<'%pc+' '.join('%04x%s'%(p,k if k=='c' else '') for p,k in x[:6])+(' +%d'%(len(x)-6) if len(x)>6 else ''))
            print('%04x %s'%(pc,s)); pc+=i.n
        else:
            j=pc
            while j<hi and j not in code and j-pc<16 : j+=1
            x=[('L%04X'%k) for k in range(pc,j) if k in xr]
            b=m[pc:j]; print('%04x db %s |%s| %s'%(pc,b.hex(' '),''.join(chr(c) if 32<=c<127 else '.' for c in b),' '.join(x))); pc=j
if __name__=='__main__':
    m=open(sys.argv[1],'rb').read(); mm=bytearray(65536); mm[:len(m)]=m
    ent=[int(x,16) for x in open(sys.argv[2]).read().split()]
    show(mm,len(m),ent,int(sys.argv[3],16),int(sys.argv[4],16))
