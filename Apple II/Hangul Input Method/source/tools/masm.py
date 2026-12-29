#!/usr/bin/env python3
"""Tiny Merlin-subset assembler: masm.py SRC OUT.bin OUT.lst"""
import re,sys
from py65.devices.mpu6502 import MPU
MO={'implied':'imp','immediate':'imm','zeropage':'zp','zeropagex':'zpx','zeropagey':'zpy','absolute':'abs','absolutex':'abx','absolutey':'aby','indirectx':'inx','indirecty':'iny','indirect':'ind','relative':'rel','accumulator':'acc'}
OP={}
AB={'imp':'imp','acc':'acc','imm':'imm','zpg':'zp','zpx':'zpx','zpy':'zpy','abs':'abs','abx':'abx','aby':'aby','inx':'inx','iny':'iny','ind':'ind','rel':'rel'}
for i,(m,a) in enumerate(MPU.disassemble):
    if m!='???': OP[m,AB[a]]=i
SZ=dict(imp=1,acc=1,imm=2,zp=2,zpx=2,zpy=2,abs=3,abx=3,aby=3,inx=2,iny=2,ind=3,rel=2)
def ev(e,L,pc):
    t=re.findall(r'\$[0-9A-Fa-f]+|\d+|[A-Za-z_][\w]*|[-+*/]',e)
    assert ''.join(t)==e,e
    def v(x):
        if x[0]=='$':return int(x[1:],16)
        if x[0].isdigit():return int(x)
        if x=='*':return pc
        return L[x]
    r=v(t[0]);i=1                      # Merlin: strictly left to right
    while i<len(t):
        b=v(t[i+1]);r={'+':r+b,'-':r-b,'*':r*b,'/':r//b if b else 0}[t[i]];i+=2
    return r
def asm(src):
    lines=[];L={}
    for l in src.replace('\r','\n').split('\n'):
        s=l
        if not l.strip() or l[0] in'*;':lines.append((l,None,None,None));continue
        q=l.find(' ;');s=(l[:q] if q>=0 else l.split(';')[0] if ';' in l else l).rstrip()
        m=re.match(r'(\S*)\s*(\S*)\s*(.*)$',s);lines.append((l,m[1],m[2].upper(),m[3].strip()))
    for ps in range(4):
        pc=0;out=bytearray();lst=[]
        for n,(l,lab,op,arg) in enumerate(lines,1):
            b=b'';p0=pc
            if op is not None:
                if op=='=': L[lab]=ev(arg,L,pc)
                else:
                    if op=='ORG':pc=p0=ev(arg,L,pc)
                    if lab:
                        if ps==0 and lab in L:raise Exception('dup '+lab)
                        L[lab]=pc
                    E=lambda e:(ev(e,L,pc) if ps else (ev(e,L,pc) if all(x in L for x in re.findall(r'(?<![\$\w])[A-Za-z_]\w*',e)) else 0xffff))
                    if op in('ORG','LST',''):pass
                    elif op=='DFB':b=bytes((E(x[1:])>>8 if x[0]=='>' else E(x.lstrip('<')))&255 for x in arg.split(','))
                    elif op=='DA':b=b''.join((E(x)&65535).to_bytes(2,'little') for x in arg.split(','))
                    elif op=='HEX':b=bytes.fromhex(arg)
                    elif op=='DS':b=bytes(E(arg))
                    else:
                        a=arg.upper() if not arg else arg
                        if (op,'rel') in OP:
                            d=E(arg)-pc-2
                            if ps==3:assert -128<=d<128,(l,d)
                            b=bytes([OP[op,'rel'],d&255])
                        elif not arg:b=bytes([OP.get((op,'imp'),OP.get((op,'acc')))])
                        elif arg[0]=='#':
                            x=arg[1:];v=E(x[1:])>>8 if x[0]=='>' else E(x.lstrip('<'));b=bytes([OP[op,'imm'],v&255])
                        else:
                            m=re.match(r'\((.+),X\)$',arg);md=None
                            if m:md='inx'
                            elif (m:=re.match(r'\((.+)\),Y$',arg)):md='iny'
                            elif (m:=re.match(r'\((.+)\)$',arg)):md='ind'
                            if md:x=E(m[1])
                            else:
                                m=re.match(r'(.+?)(,[XY])?$',arg);x=E(m[1]);s={None:'',',X':'x',',Y':'y'}[m[2]]
                                z='zp'+s;md={'':'abs','x':'abx','y':'aby'}[s]
                                if x<256 and (op,z) in OP:md=z
                            b=bytes([OP[op,md]])+(x&65535).to_bytes(2,'little')[:SZ[md]-1]
            out+=b;lst.append((n,p0,b,l));pc+=len(b)
    t=[]
    for n,p,b,l in lst:
        for k in range(0,max(len(b),1),8):
            t.append(('%4d %04X %-26s  %s'%(n,p+k,b[k:k+8].hex(' ').upper(),l if k==0 else '')).rstrip())
    return bytes(out),'\n'.join(t)+'\n',L
if __name__=='__main__':
    b,l,L=asm(open(sys.argv[1],newline='').read());open(sys.argv[2],'wb').write(b);open(sys.argv[3],'w').write(l);print(len(b),'bytes, KERNEL=$%04X'%L['KERNEL'])
