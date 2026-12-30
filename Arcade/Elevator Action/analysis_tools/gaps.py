import sys
from spec import entries; from trace import trace; from z80d import dis
import lst
m=open('main.bin','rb').read(); mm=bytearray(65536); mm[:len(m)]=m
ent=entries(m,[int(x,16) for x in open('ent.main').read().split()])
code,own,xr,jpi=trace(mm,ent,32768)
print('code',sum(own),[hex(x) for x in jpi])
i=0;G=[]
while i<32768:
    if not own[i]:
        j=i
        while j<32768 and not own[j]: j+=1
        G.append((i,j)); i=j
    else:i+=1
# word refs into each gap from code operands
refs={}
for pc,x in code.items():
    if x.reftype in('imm','mr','mr16','mw') and x.ref is not None: refs.setdefault(x.ref,[]).append(pc)
for a,b in G:
    r=[(k,refs[k]) for k in range(a,b) if k in refs]
    print('GAP %04x-%04x %d refs:'%(a,b-1,b-a),' '.join('%04x<%s'%(k,','.join('%04x'%q for q in v)) for k,v in r))
