"""6805 디스어셈블러"""
BR=['bra','brn','bhi','bls','bcc','bcs','bne','beq','bhcc','bhcs','bpl','bmi','bmc','bms','bil','bih']
RMW={0:'neg',3:'com',4:'lsr',6:'ror',7:'asr',8:'lsl',9:'rol',10:'dec',12:'inc',13:'tst',15:'clr'}
ALU=['sub','cmp','sbc','cpx','and','bit','lda','sta','eor','adc','ora','add','jmp','jsr','ldx','stx']
INH={0x80:'rti',0x81:'rts',0x83:'swi',0x97:'tax',0x98:'clc',0x99:'sec',0x9a:'cli',0x9b:'sei',0x9c:'rsp',0x9d:'nop',0x9f:'txa'}
class I: pass
def dis(m,pc):
    r=I(); r.pc=pc; op=m[pc]; g=lambda i:m[(pc+i)&0x7ff]
    r.t=None; r.cond=False; r.kind='n'; r.ref=None; r.mode=''
    s=lambda v:v-256 if v>127 else v
    hi,lo=op>>4,op&15
    def f(n,mn,mode='',ref=None): r.n=n; r.mn=mn; r.mode=mode; r.ref=ref; return r
    if hi==0:
        f(3,('brset' if not lo&1 else 'brclr'),'btb',g(1)); r.bit=lo>>1; r.t=(pc+3+s(g(2)))&0x7ff; r.cond=True; r.kind='j'; return r
    if hi==1:
        f(2,'bset' if not lo&1 else 'bclr','bsc',g(1)); r.bit=lo>>1; return r
    if hi==2:
        f(2,BR[lo],'rel'); r.t=(pc+2+s(g(1)))&0x7ff; r.kind='j'; r.cond= lo!=0; return r
    if hi in(3,4,5,6,7):
        if lo not in RMW: return f(1,'db')
        mn=RMW[lo]
        if hi==3: return f(2,mn,'dir',g(1))
        if hi==4: return f(1,mn+'a','inh')
        if hi==5: return f(1,mn+'x','inh')
        if hi==6: return f(2,mn,'ix1',g(1))
        return f(1,mn,'ix')
    if hi in(8,9):
        if op in INH:
            f(1,INH[op],'inh')
            if op in(0x80,0x81): r.kind='ret'
            return r
        return f(1,'db')
    mn=ALU[lo]
    if hi==10:
        if lo in(7,12,15): return f(1,'db')
        if lo==13: f(2,'bsr','rel'); r.t=(pc+2+s(g(1)))&0x7ff; r.kind='c'; return r
        return f(2,mn,'imm',g(1))
    if hi==11: f(2,mn,'dir',g(1))
    elif hi==12: f(3,mn,'ext',(g(1)<<8)|g(2))
    elif hi==13: f(3,mn,'ix2',(g(1)<<8)|g(2))
    elif hi==14: f(2,mn,'ix1',g(1))
    else: f(1,mn,'ix')
    if lo==12:
        r.kind='j' if hi in(11,12) else 'jpi'
        if hi in(11,12): r.t=r.ref
    if lo==13:
        r.kind='c'
        if hi in(11,12): r.t=r.ref
        else: r.kind='ci'
    return r
def text(r):
    m=r.mode
    if r.mn=='db': return 'db'
    if m=='btb': return '%s %d,$%02x,L%03X'%(r.mn,r.bit,r.ref,r.t)
    if m=='bsc': return '%s %d,$%02x'%(r.mn,r.bit,r.ref)
    if r.t is not None: return '%s L%03X'%(r.mn,r.t)
    if m=='inh': return r.mn
    if m=='imm': return '%s #$%02x'%(r.mn,r.ref)
    if m=='dir': return '%s $%02x'%(r.mn,r.ref)
    if m=='ext': return '%s $%04x'%(r.mn,r.ref)
    if m=='ix2': return '%s $%04x,x'%(r.mn,r.ref)
    if m=='ix1': return '%s $%02x,x'%(r.mn,r.ref)
    if m=='ix': return '%s ,x'%r.mn
def trace(m,ent):
    code={}; st=list(ent); xr={}
    while st:
        pc=st.pop()
        while pc not in code and pc<0x800:
            r=dis(m,pc); code[pc]=r
            if r.t is not None: st.append(r.t); xr.setdefault(r.t,[]).append((pc,r.kind))
            if r.kind in('ret','jpi') or (r.kind=='j' and not r.cond): break
            pc+=r.n
    return code,xr
if __name__=='__main__':
    import sys
    m=open('mcu.bin','rb').read()
    v=[(m[a]<<8|m[a+1])&0x7ff for a in range(0x7f8,0x800,2)]
    print('vectors timer,int,swi,reset',[hex(x) for x in v])
    ent=[x for x in v if x]+[int(a,16) for a in sys.argv[1:]]
    code,xr=trace(m,ent)
    pc=0x80
    while pc<0x800:
        if pc in code:
            if pc in xr: print('L%03X: ;<'%pc,' '.join('%03x%s'%(a,k if k!='j' else '') for a,k in xr[pc][:10]))
            print('%03x %s'%(pc,text(code[pc]))); pc+=code[pc].n
        else:
            j=pc
            while j<0x800 and j not in code and j-pc<16: j+=1
            b=m[pc:j]
            if any(b): print('%03x db %s'%(pc,b.hex(' ')))
            pc=j
