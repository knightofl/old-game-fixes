import sys,re,os
R='/Users/knightofl/rea-work/ddragon'; sys.path.insert(0,R+'/tools')
import gen
P=R+'/analysis/notes/main/fD0.notes'; M='# ---- call stubs (generated from the names of the targets)\n'
s=open(P).read().split(M)[0]; open(P,'w').write(s)
g=gen.Gen('main'); L=g.notes.labels; ins=g.ins
own=set(g.notes.labels)
ks=sorted(k[1] for k in ins if k[0] is None and k[1]>=0xF900)
taken={n.lower() for n in L.values()}
out=[];un=0;tot=0
bankset={0xFA8A,0xFB24,0xFB34,0xFC28,0xFC3A,0xFC82,0xFC8F,0xFDA0,0xFDB2,0xFF24,0xFF34,0xFF4A,0xFF80,0xFF8D,0xFF9C,0xBB40,0xBB4D}
ends=('RTS','JMP','BRA','PULS')
# routine starts: after a terminator or gap
starts=[];prev=None
for a in ks:
    if prev is None or prev[0]!=a or prev[1]: starts.append(a)
    t=ins[None,a][1]; mn=t.split()[0]
    prev=(a+len(ins[None,a][0]), mn in('RTS','JMP','BRA') or (mn=='PULS' and 'PC' in t))
def target(k,depth=0):
    """follow JMP chains"""
    while k in ins and ins[k][1].startswith('JMP 0x') and depth<5:
        v=g.operand(k)[1]
        if v[0]=='num' or not g.has(v): break
        yield v; k=v; depth+=1
def fm(k): return gen.fmt(k)
for i,a in enumerate(starts):
    if a in bankset or (None,a) in own or a==0xFFDD: continue
    e=starts[i+1] if i+1<len(starts) else 0xFFFF
    t=None; jmp=False
    for b in [x for x in ks if a<=x<e]:
        mn,_,op=ins[None,b][1].partition(' ')
        if mn in('JSR','LBSR','JMP'):
            v=g.operand((None,b))[1]
            if v[1] in bankset and v[0] is None: continue
            t=v; jmp=mn=='JMP'; break
    if t is None: print('??',hex(a)); continue
    tot+=1
    if t[0]=='num': out.append(f"H {a:04X} JMP to ${t[1]:04X} of whatever bank is selected; not referenced"); continue
    chain=[t]
    # through other stubs in this range
    if t[0] is None and t[1]>=0xF900:
        for b in [x for x in ks if t[1]<=x<t[1]+12]:
            mn=ins[None,b][1].split()[0]
            if mn in('JSR','LBSR','JMP'):
                v=g.operand((None,b))[1]
                if v[1] in bankset and v[0] is None: continue
                chain=[v]; break
    chain+=list(target(chain[0]))
    names=[L[c] for c in chain if c in L]
    where=' -> '.join(fm(c) for c in chain)
    kind='jump' if jmp else 'call'
    if names:
        n='far_'+names[-1]
        if n.lower() in taken: n+=f"_{a:04x}"
        taken.add(n.lower()); out.append(f"L {a:04X} {n}")
    else: un+=1
    bk=chain[0][0]; loc=f"bank {bk}" if bk is not None else 'fixed ROM'
    out.append(f"H {a:04X} {kind} into {loc}: {where}")
open(P,'a').write(M+"\n".join(out)+"\n"); print(tot,'stubs',un,'unnamed targets')
