"""소스 검증: python3 -I verify.py 원본ROM      (sjasmplus와 z80dasm 필요)

1. 16개 뱅크를 어셈블해 원본 ROM과 바이트 단위로 비교하고, 줄 끝에 적힌 주소가 실제 주소와 같은지 본다.
2. 이어진 코드 구간마다 z80dasm이 푼 명령 경계와 비교한다.
3. 뱅크 사이 equ 주소, 분기 대상이 명령의 시작인지, 시작점에서 닿지 않는 코드 구간을 검사한다.
"bad targets"에 남는 FALL 3곳(0:5FFF, 1:7FFD, 2:9FFD)은 뱅크 경계를 넘어 이어지는 코드라 정상이다.
"unreached"는 계산된 주소로만 가는 코드(키워드 처리 등)와 호출자를 찾지 못한 루틴이다.
"""
import collections,json,re,subprocess,sys,tempfile
from pathlib import Path
SRC=Path(__file__).resolve().parent; ROM=Path(sys.argv[1]).read_bytes(); TMP=tempfile.TemporaryDirectory(); OUT=Path(TMP.name)
W=[0x4000]+[0x6000,0x8000,0xA000]*5
allins={}; joined=b''
for n in range(16):
    b=f'bank{n:02d}'
    r=subprocess.run(['sjasmplus','--nologo','--msg=war',f'--raw={OUT}/{b}.bin',f'--lst={OUT}/{b}.lst',f'--sym={OUT}/{b}.sym',b+'.asm'],cwd=SRC/'banks',capture_output=True,text=True)
    if r.returncode or r.stderr.strip(): print(b,'ASM',r.stdout,r.stderr)
    joined+=(OUT/f'{b}.bin').read_bytes()
    src=(SRC/'banks'/f'{b}.asm').read_text().split('\n')
    # listing: lineno addr bytes text
    first={}
    for l in (OUT/f'{b}.lst').read_text(errors='replace').split('\n'):
        m=re.match(r'\s*(\d+)\+?\s+([0-9A-F]{4})((?: [0-9A-F]{2})+)\s',l)
        if m: first.setdefault(int(m[1]),(int(m[2],16),bytes.fromhex(m[3].replace(' ',''))))
    bad=0;ins=[]
    for i,l in enumerate(src,1):
        m=re.search(r';\s*([0-9A-F]{4})(?:\s|$)',l)
        if re.match(r'\s+[a-z]',l) and i in first:
            a,by=first[i]
            if not m or int(m[1],16)!=a: bad+=1; print(b,i,'addr comment',l.strip()[:80],hex(a))
            if not re.match(r'\s+(db|dw|ds|incbin|org)\b',l): ins.append((a,by,l.split(';')[0].strip()))
    allins[n]=ins
    # z80dasm 대조 : 연속 코드 구간마다 원본 ROM을 선형 해독
    rom=ROM[n*0x2000:(n+1)*0x2000]; mism=0
    runs=[]
    for a,by,t in ins:
        if runs and runs[-1][-1][0]+len(runs[-1][-1][1])==a: runs[-1].append((a,by,t))
        else: runs.append([(a,by,t)])
    for run in runs:
        s=run[0][0]; e=run[-1][0]+len(run[-1][1])
        chunk=rom[s-W[n]:e-W[n]] ; 
        p=OUT/'c.bin'; p.write_bytes(chunk)
        d=subprocess.run(['z80dasm','-a','-g',hex(s),str(p)],capture_output=True,text=True).stdout
        ad=[int(m[1],16) for m in re.finditer(r'^\s+\S.*;([0-9a-f]{4})',d,re.M)]
        exp=[a for a,_,_ in run]
        if ad!=exp:
            diff=set(ad)^set(exp); mism+=1; print(b,'z80dasm diff',hex(s),[hex(x) for x in sorted(diff)][:8])
    print(b,'ins',len(ins),'code bytes',sum(len(x[1]) for x in ins),'runs',len(runs),'z80dasm mismatched runs',mism,'addr-bad',bad)
print('ROM identical',joined==ROM,len(joined))
json.dump({n:[(a,by.hex(),t) for a,by,t in v] for n,v in allins.items()},open(OUT/'ins.json','w'))

# ---- 제어 흐름과 뱅크 사이 심볼
S=SRC/'banks'
W=[0x4000]+[0x6000,0x8000,0xA000]*5
syms={};equ={};ins={};dws={}
def num(t):
    return int(t[:-1],16) if re.fullmatch(r'[0-9][0-9A-Fa-f]*h',t) else None
bad=0
for n in range(16):
    s={}
    for m in re.finditer(r'^(\w+): EQU 0x([0-9A-F]+)',open(OUT/f'bank{n:02d}.sym').read(),re.M): s[m[1]]=int(m[2],16)&0xffff
    syms[n]=s
for n in range(16):
    t=(S/f'bank{n:02d}.asm').read_text()
    e={}
    for l in t.split('\n'):
        m=re.match(r'(\w+):\s+equ\s+(\w+)\s*;\s*bank (\d+)',l)
        if m: e[m[1]]=(int(m[3]),num(m[2]))
        m2=re.match(r'(\w+):\s+equ\s+(\w+)',l)
        if m2 and m2[1] not in e: e[m2[1]]=(None,num(m2[2]))
    for k,(b,v) in e.items():
        if b is not None and syms[b].get(k)!=v: print('EQU mismatch',n,k,b,hex(v) if v else v,syms[b].get(k)); bad+=1
    equ[n]=e
I=json.load(open(OUT/'ins.json'))
code={(int(n),a):(by,t) for n,l in I.items() for a,by,t in l}
def res(n,op):
    v=num(op)
    if v is not None: return (n if W[n]<=v<W[n]+0x2000 else (0 if 0x4000<=v<0x6000 else None),v)
    if op in equ[n]:
        b,v=equ[n][op]
        if b is None: return (n if v is not None and W[n]<=v<W[n]+0x2000 else None,v)
        return (b,v)
    if op in syms[n]:
        v=syms[n][op]
        return (n if W[n]<=v<W[n]+0x2000 else None, v)    # BIOS와 RAM은 검사 대상이 아니다
    return None
# dw refs
ref=collections.defaultdict(set)
lst={}
for n in range(16):
    cur=None
    for l in (S/f'bank{n:02d}.asm').read_text().split('\n'):
        m=re.match(r'\s+dw\s+(.*?)\s*(?:;\s*([0-9A-F]{4}).*)?$',l)
        if m:
            for p in m[1].split(','):
                r=res(n,p.strip())
                if r and r[0] is not None: ref[r].add(('dw',n,m[2]))
nxt={}
edges=collections.defaultdict(set); tgtbad=[]; ext=collections.Counter(); ldref=set()
for (n,a),(by,t) in code.items():
    ln=len(by)//2; f=(n,(a+ln)); 
    if n==1 and a+ln>=0x8000: f=(2,a+ln)
    p=t.split(None,1); mn=p[0]; ops=[x.strip() for x in p[1].split(',')] if len(p)>1 else []
    stop=False
    if mn in('jp','jr','call','djnz'):
        tg=ops[-1]
        if tg.startswith('('): stop=True
        else:
            r=res(n,tg)
            if r is None or r[0] is None: ext[(tg)]+=1
            else:
                edges[(n,a)].add(r)
                if r not in code: tgtbad.append((n,hex(a),t,r))
            if mn in('jp','jr') and len(ops)==1: stop=True
            if mn=='call' and tg=='jump_inline_table': stop=True
    elif mn=='ret' and not ops or mn in('reti','retn'): stop=True
    elif mn=='ld' and len(ops)==2 and not ops[1].startswith('('):
        r=res(n,ops[1])
        if r and r[0] is not None and num(ops[1]) is None and r in code: ref[r].add(('ld',n,hex(a)))
    if not stop:
        edges[(n,a)].add(f)
        if f not in code: tgtbad.append((n,hex(a),'FALL '+t,f))
print('bad targets',len(tgtbad)); [print('  ',x) for x in tgtbad]
print('external',ext)
# reach
seen=set(); st=[(0,0x4048),(0,syms[0]['cart_init'])]+[r for r in ref if r in code]
while st:
    x=st.pop()
    if x in seen or x not in code: continue
    seen.add(x); st+=edges[x]
un=sorted(set(code)-seen); runs=[]
for x in un:
    if runs and runs[-1][0]==x[0] and runs[-1][2]==x[1]: runs[-1][2]=x[1]+len(code[x][0])//2
    else: runs.append([x[0],x[1],x[1]+len(code[x][0])//2])
print('unreached runs',len(runs),'bytes',sum(r[2]-r[1] for r in runs)); print([f'{r[0]}:{r[1]:04X}-{r[2]-1:04X}' for r in runs])
print('equ bad',bad,'total equ banked',sum(b is not None for e in equ.values() for b,_ in e.values()))
print('dw->code refs',sum(1 for r in ref if r in code))
