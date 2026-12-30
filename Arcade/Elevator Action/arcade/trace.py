import sys
from z80d import dis
def trace(m,entries,size,noret=()):
    code={};own=bytearray(size);xr={};jpi=[];st=list(entries)
    while st:
        pc=st.pop()
        while pc<size and pc not in code:
            i=dis(m,pc)
            code[pc]=i
            for k in range(i.n): 
                if pc+k<size: own[pc+k]=1
            if i.t is not None:
                xr.setdefault(i.t,[]).append((pc,i.kind)); 
                if i.t<size: st.append(i.t)
            if i.kind=='jpi': jpi.append(pc);break
            if i.kind in('ret','j') and not i.cond: break
            if i.kind=='c' and i.t in noret: break
            pc+=i.n
    return code,own,xr,jpi
if __name__=='__main__':
    m=open(sys.argv[1],'rb').read(); size=len(m); mm=bytearray(65536); mm[:size]=m
    ent=[int(x,16) for x in sys.argv[2:]]
    code,own,xr,jpi=trace(mm,ent,size)
    print('code bytes',sum(own),'jpi',[hex(x) for x in jpi])
    i=0
    while i<size:
        if not own[i]:
            j=i
            while j<size and not own[j]: j+=1
            print('gap %04x-%04x %d'%(i,j-1,j-i)); i=j
        else:i+=1
