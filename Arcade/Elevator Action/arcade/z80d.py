"""Z80 디스어셈블러 (정적 표 방식). dis(mem,pc)->(len, text, flow, refs)
flow: None|('jp',t)|('jr',t)|('call',t)|('ret',)|('jpi',) ; cond bool"""
R=['b','c','d','e','h','l','(hl)','a']; RP=['bc','de','hl','sp']; RP2=['bc','de','hl','af']
CC=['nz','z','nc','c','po','pe','p','m']; ALU=['add a,','adc a,','sub ','sbc a,','and ','xor ','or ','cp ']
ROT=['rlc','rrc','rl','rr','sla','sra','sll','srl']
class I:
    __slots__='pc n fmt kind t cond ref reftype'.split()
def dis(m,pc):
    r=I(); r.pc=pc; r.kind='n'; r.t=None; r.cond=False; r.ref=None; r.reftype=None
    g=lambda i:m[(pc+i)&0xffff]
    w=lambda i:g(i)|g(i+1)<<8
    s8=lambda v:v-256 if v>127 else v
    def fin(n,fmt): r.n=n; r.fmt=fmt; return r
    op=g(0); ix=None; p=0
    if op in(0xdd,0xfd):
        ix='ix' if op==0xdd else 'iy'; p=1; op=g(1)
        if op in(0xdd,0xed,0xfd): return fin(1,'db 0%02xh'%g(0))
    def rr(i,d): # reg name w/ index
        if ix and i==6: return '(%s%+d)'%(ix,s8(g(d))) if True else ''
        return R[i]
    if op==0xcb:
        if ix:
            d=g(2); o=g(3); x,y,z=o>>6,(o>>3)&7,o&7; tgt='(%s%+d)'%(ix,s8(d))
            if z!=6 : return fin(4,'db 0%02xh,0cbh,0%02xh,0%02xh'%(g(0),d,o))
            return fin(4,(ROT[y]+' '+tgt) if x==0 else '%s %d,%s'%(['','bit','res','set'][x],y,tgt))
        o=g(1); x,y,z=o>>6,(o>>3)&7,o&7
        if x==0 and y==6: return fin(2,'db 0cbh,0%02xh'%o)
        return fin(2,(ROT[y]+' '+R[z]) if x==0 else '%s %d,%s'%(['','bit','res','set'][x],y,R[z]))
    if op==0xed:
        o=g(1); x,y,z,q,pp=o>>6,(o>>3)&7,o&7,(o>>3)&1,(o>>4)&3
        if x==1:
            if z==0 and y!=6: return fin(2,'in %s,(c)'%R[y])
            if z==1 and y!=6: return fin(2,'out (c),%s'%R[y])
            if z==2: return fin(2,('adc hl,' if q else 'sbc hl,')+RP[pp])
            if z==3:
                if pp==2: pass
                r.ref=w(2); r.reftype='mr16' if q else 'mw16'
                if pp==2: return fin(4,'db 0edh,0%02xh,0%02xh,0%02xh'%(o,g(2),g(3)))
                return fin(4,('ld %s,({})'%RP[pp]) if q else 'ld ({}),%s'%RP[pp])
            if o==0x44: return fin(2,'neg')
            if o==0x45: r.kind='ret'; return fin(2,'retn')
            if o==0x4d: r.kind='ret'; return fin(2,'reti')
            if z==6 and o in(0x46,0x56,0x5e): return fin(2,'im %d'%{0x46:0,0x56:1,0x5e:2}[o])
            if o in(0x47,0x4f,0x57,0x5f,0x67,0x6f): return fin(2,{0x47:'ld i,a',0x4f:'ld r,a',0x57:'ld a,i',0x5f:'ld a,r',0x67:'rrd',0x6f:'rld'}[o])
        if x==2 and z<4 and y>=4: return fin(2,[['ldi','cpi','ini','outi'],['ldd','cpd','ind','outd'],['ldir','cpir','inir','otir'],['lddr','cpdr','indr','otdr']][y-4][z])
        return fin(2,'db 0edh,0%02xh'%o)
    x,y,z=op>>6,(op>>3)&7,op&7; q,pp=y&1,y>>1; b=p+1
    HL=ix or 'hl'
    rpn=lambda i,T:HL if i==2 else T[i]
    def isbad(i): return ix and i in(4,5)
    def h(*ids):
        # ix 접두사가 의미있는지 / 비공식 레지스터인지
        if not ix: return False
        if 6 in ids: return False
        return True
    bad=lambda n:fin(n,'db '+','.join('0%02xh'%g(i) for i in range(n)))
    if x==0:
        if z==0:
            if ix: return fin(1,'db 0%02xh'%g(0))
            if y==0: return fin(1,'nop')
            if y==1: return fin(1,"ex af,af'")
            t=(pc+2+s8(g(1)))&0xffff; r.t=t; r.kind='j'
            if y==2: r.cond=True; return fin(2,'djnz {}')
            if y==3: return fin(2,'jr {}')
            r.cond=True; return fin(2,'jr %s,{}'%CC[y-4])
        if z==1:
            if ix and not(q or pp==2): return fin(1,'db 0%02xh'%g(0))
            if q: return fin(b,'add %s,%s'%(HL,rpn(pp,RP)))
            r.ref=w(b); r.reftype='imm'; return fin(b+2,'ld %s,{}'%rpn(pp,RP))
        if z==2:
            if ix and y not in(4,5): return fin(1,'db 0%02xh'%g(0))
            if y<4: return fin(1,['ld (bc),a','ld a,(bc)','ld (de),a','ld a,(de)'][y])
            r.ref=w(b); r.reftype=['mw16','mr16','mw','mr'][y-4]
            return fin(b+2,['ld ({}),%s'%HL,'ld %s,({})'%HL,'ld ({}),a','ld a,({})'][y-4])
        if z==3:
            if ix and pp!=2: return fin(1,'db 0%02xh'%g(0))
            return fin(b,('dec ' if q else 'inc ')+rpn(pp,RP))
        if z in(4,5,6):
            if ix and y!=6: return bad(b+(z==6)) if y in(4,5) else fin(1,'db 0%02xh'%g(0))
            n=b+(1 if ix else 0)
            if z==6: r.ref=g(n); r.reftype='i8'; return fin(n+1,'ld %s,{}'%rr(y,b))
            return fin(n,['inc ','dec '][z-4]+rr(y,b))
        if ix: return fin(1,'db 0%02xh'%g(0))
        return fin(1,['rlca','rrca','rla','rra','daa','cpl','scf','ccf'][y])
    if x==1:
        if op==0x76: return fin(1,'halt') if not ix else fin(1,'db 0%02xh'%g(0))
        if ix:
            if 6 not in(y,z): return bad(2) if (y in(4,5) or z in(4,5)) else fin(1,'db 0%02xh'%g(0))
            return fin(3,'ld %s,%s'%(rr(y,2),rr(z,2)))
        return fin(1,'ld %s,%s'%(R[y],R[z]))
    if x==2:
        if ix:
            if z!=6: return bad(2) if z in(4,5) else fin(1,'db 0%02xh'%g(0))
            return fin(3,ALU[y]+rr(6,2))
        return fin(1,ALU[y]+R[z])
    if ix and op not in(0xe1,0xe3,0xe5,0xe9,0xf9): return fin(1,'db 0%02xh'%g(0))
    if z==0: r.kind='ret'; r.cond=True; return fin(1,'ret '+CC[y])
    if z==1:
        if q==0: return fin(b,'pop '+rpn(pp,RP2))
        if pp==0: r.kind='ret'; return fin(1,'ret')
        if pp==1: return fin(1,'exx')
        if pp==2: r.kind='jpi'; return fin(b,'jp (%s)'%HL)
        return fin(b,'ld sp,'+HL)
    if z==2: r.kind='j'; r.cond=True; r.t=w(1); return fin(3,'jp %s,{}'%CC[y])
    if z==3:
        if y==0: r.kind='j'; r.t=w(1); return fin(3,'jp {}')
        if y in(2,3): r.ref=g(1); r.reftype='io'; return fin(2,['out ({}),a','in a,({})'][y-2])
        if y==4: return fin(b,'ex (sp),'+HL)
        return fin(1,{5:'ex de,hl',6:'di',7:'ei'}[y])
    if z==4: r.kind='c'; r.cond=True; r.t=w(1); return fin(3,'call %s,{}'%CC[y])
    if z==5:
        if q==0: return fin(b,'push '+rpn(pp,RP2))
        r.kind='c'; r.t=w(1); return fin(3,'call {}')
    if z==6: r.ref=g(1); r.reftype='i8'; return fin(2,ALU[y]+'{}')
    r.kind='c'; r.t=y*8; return fin(1,'rst 0%02xh'%(y*8))
