"""Small two-pass 6502 assembler for Merlin-style source.  python3 asm6502.py SOURCE.S [OUTPUT.bin]"""
import sys,re
src=open(sys.argv[1]).read().split('\n')
OPS={}
# opcode table: mnemonic -> {mode: opcode}
T="""ADC 69 65 75 - 6D 7D 79 61 71 -
AND 29 25 35 - 2D 3D 39 21 31 -
ASL - 06 16 - 0E 1E - - - 0A
BIT - 24 - - 2C - - - - -
CMP C9 C5 D5 - CD DD D9 C1 D1 -
CPX E0 E4 - - EC - - - - -
CPY C0 C4 - - CC - - - - -
DEC - C6 D6 - CE DE - - - -
EOR 49 45 55 - 4D 5D 59 41 51 -
INC - E6 F6 - EE FE - - - -
LDA A9 A5 B5 - AD BD B9 A1 B1 -
LDX A2 A6 - B6 AE - BE - - -
LDY A0 A4 B4 - AC BC - - - -
LSR - 46 56 - 4E 5E - - - 4A
ORA 09 05 15 - 0D 1D 19 01 11 -
ROL - 26 36 - 2E 3E - - - 2A
ROR - 66 76 - 6E 7E - - - 6A
SBC E9 E5 F5 - ED FD F9 E1 F1 -
STA - 85 95 - 8D 9D 99 81 91 -
STX - 86 - 96 8E - - - - -
STY - 84 94 - 8C - - - - -"""
modes=['imm','zp','zpx','zpy','abs','absx','absy','indx','indy','acc']
for l in T.split('\n'):
    t=l.split(); OPS[t[0]]={m:int(v,16) for m,v in zip(modes,t[1:]) if v!='-'}
IMPL=dict(BRK=0,CLC=0x18,CLD=0xD8,CLI=0x58,CLV=0xB8,DEX=0xCA,DEY=0x88,INX=0xE8,INY=0xC8,NOP=0xEA,PHA=0x48,PHP=0x08,PLA=0x68,PLP=0x28,RTI=0x40,RTS=0x60,SEC=0x38,SED=0xF8,SEI=0x78,TAX=0xAA,TAY=0xA8,TSX=0xBA,TXA=0x8A,TXS=0x9A,TYA=0x98)
BR=dict(BPL=0x10,BMI=0x30,BVC=0x50,BVS=0x70,BCC=0x90,BCS=0xB0,BNE=0xD0,BEQ=0xF0)
OPS['JMP']={'abs':0x4C,'ind':0x6C}; OPS['JSR']={'abs':0x20}
sym={}
LST=[]
def ev(e,pc,strict):
    e=e.strip()
    hi=lo=False
    if e[:1]=='<': lo=True; e=e[1:]
    elif e[:1]=='>': hi=True; e=e[1:]
    toks=re.findall(r"\$[0-9A-Fa-f]+|%[01]+|\d+|[A-Za-z_][A-Za-z0-9_.]*|\*|[+\-*/]|'.'|\".\"",e)
    if ''.join(toks)!=e.replace(' ',''): raise ValueError('bad expr '+e)
    val=0; op='+'; undefined=False; prev_val=False
    for t in toks:
        if t in ('+','-','*','/') and prev_val: op=t; prev_val=False; continue
        if t[0]=='$': v=int(t[1:],16)
        elif t[0]=='%': v=int(t[1:],2)
        elif t[0].isdigit(): v=int(t)
        elif t=='*': v=pc
        elif t[0]=="'": v=ord(t[1])
        elif t[0]=='"': v=ord(t[1])|0x80
        else:
            if t in sym: v=sym[t]
            else:
                if strict: raise KeyError(t)
                undefined=True; v=0
        prev_val=True
        val = val+v if op=='+' else val-v if op=='-' else val*v if op=='*' else val//v
    if lo: val&=0xFF
    if hi: val=(val>>8)&0xFF
    return (None if undefined else val&0xFFFF if val>=0 or True else val)
def parse_operand(op,mn):
    """return (mode, expr)"""
    if op is None or op=='': return ('impl',None)
    if op=='A' and 'acc' in OPS.get(mn,{}): return ('acc',None)
    if op.startswith('#'): return ('imm',op[1:])
    m=re.fullmatch(r"\((.*),X\)",op)
    if m: return ('indx',m.group(1))
    m=re.fullmatch(r"\((.*)\),Y",op)
    if m: return ('indy',m.group(1))
    m=re.fullmatch(r"\((.*)\)",op)
    if m: return ('ind',m.group(1))
    m=re.fullmatch(r"(.*),X",op)
    if m: return ('x',m.group(1))
    m=re.fullmatch(r"(.*),Y",op)
    if m: return ('y',m.group(1))
    return ('a',op)
def lines():
    for n,l in enumerate(src,1):
        if not l.strip() or l[0]=='*': continue
        # split comment: ; outside quotes (none seen)
        body=l.split(';')[0] if ';' in l else l
        if not body.strip(): continue
        toks=body.split()
        label=None
        if l[0]!=' ': label=toks[0]; toks=toks[1:]
        mn=toks[0].upper() if toks else None
        op=toks[1] if len(toks)>1 else None
        # '=' form: NAME = expr  (label==NAME, mn '=')
        yield n,label,mn,op,toks
def run(strict,sizes):
    pc=0; out=bytearray(); origin=None
    newsizes={}
    for n,label,mn,op,toks in lines():
        if mn=='=':
            sym[label]=ev(toks[1],pc,False) if not strict else ev(toks[1],pc,True); continue
        if label: sym[label]=pc
        if mn is None or mn in('LST','PAGE'): continue
        if mn=='DS':
            n0=ev(op,pc,strict); out+=bytes(n0); LST.append((n,pc,bytes(n0))) if strict else None; pc+=n0; continue
        if mn=='ORG':
            pc=ev(op,pc,True); 
            if origin is None: origin=pc
            continue
        b=b''
        if mn=='DA':
            for e in op.split(','):
                v=ev(e,pc,strict) or 0; b+=bytes([v&0xFF,(v>>8)&0xFF])
        elif mn=='DFB':
            for e in op.split(','):
                v=ev(e,pc,strict) or 0; b+=bytes([v&0xFF])
        elif mn=='HEX':
            h=op.replace(',',''); b=bytes.fromhex(h)
        elif mn in IMPL: b=bytes([IMPL[mn]])
        elif mn in BR:
            v=ev(op,pc,strict)
            off=((v or pc+2)-(pc+2)); 
            if strict and not -128<=off<=127: raise ValueError(f'branch range line {n}')
            b=bytes([BR[mn],off&0xFF])
        elif mn in OPS:
            mode,e=parse_operand(op,mn)
            if mode=='impl' and 'acc' in OPS[mn]: mode='acc'
            if mode=='acc': b=bytes([OPS[mn]['acc']])
            else:
                v=ev(e,pc,strict) if mode!='impl' else None
                if mode=='imm': b=bytes([OPS[mn]['imm'],(v or 0)&0xFF])
                elif mode in('indx','indy'): b=bytes([OPS[mn][mode],(v or 0)&0xFF])
                elif mode=='ind': b=bytes([OPS[mn]['ind'],(v or 0)&0xFF,((v or 0)>>8)&0xFF])
                else:
                    if mode=='a': zm,am='zp','abs'
                    elif mode=='x': zm,am='zpx','absx'
                    else: zm,am='zpy','absy'
                    if strict: useZ=sizes[n]
                    else:
                        useZ = (v is not None and v<256 and zm in OPS[mn])
                        newsizes[n]=useZ
                    if useZ and zm in OPS[mn]: b=bytes([OPS[mn][zm],v&0xFF])
                    else: b=bytes([OPS[mn][am],(v or 0)&0xFF,((v or 0)>>8)&0xFF])
        else:
            raise ValueError(f'line {n}: unknown mnemonic {mn}')
        if strict and len(b): LST.append((n,pc,b))
        out+=b; pc+=len(b)
    return bytes(out),origin,newsizes
sym.clear()
_,_,sizes=run(False,None)
# second pass to settle forward refs (sizes only from first-pass knowledge)
out,origin,_=run(True,sizes)
open(sys.argv[2],'wb').write(out)
try:
    print("assembled",len(out),"bytes, origin $%04X"%origin)
except Exception: pass
