#!/usr/bin/env python3
# 아케이드 그림 롬과 팔레트를 PC엔진 형식으로 바꾼다. build/ 에 .bin 을 만든다
import sys,os,pickle,numpy as np
R=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ORG=os.environ['EA_ROM']+'/'
rd=lambda *n:b''.join(open(ORG+x,'rb').read() for x in n)
gfx=np.frombuffer(rd('ba3__05.2764.ic4','ba3__06.2764.ic5','ba3__07.2764.ic9','ba3__08.2764.ic10'),np.uint8)
main=rd('ba3__01.2764.ic1','ba3__02.2764.ic2','ba3__03-1.2764.ic3','ba3__04-1.2764.ic6')
def chars(base):   # 256글자 x 8x8, 3비트
    r=gfx[base:base+0x1800]
    p=[np.unpackbits(r[k*0x800:(k+1)*0x800]).reshape(256,8,8) for k in range(3)]
    return (p[0]+p[1]*2+p[2]*4)[:,:,::-1].astype(np.uint8)
def tile(t):       # 8x8 -> 32바이트
    b=[np.packbits((t>>k)&1,axis=1)[:,0] for k in range(4)]
    o=bytearray()
    for y in range(8): o+=bytes([b[0][y],b[1][y]])
    for y in range(8): o+=bytes([b[2][y],b[3][y]])
    return bytes(o)
def spr(t):        # 16x16 -> 128바이트
    o=bytearray()
    for k in range(4):
        b=np.packbits((t>>k)&1,axis=1)
        for y in range(16): o+=bytes([b[y][1],b[y][0]])
    return bytes(o)
def pal(src):      # 128바이트 -> PC엔진 색 64개(GGGRRRBBB)
    o=[]
    for i in range(64):
        a=src[2*i];b=src[2*i+1]; n=lambda v,k:((~v)>>k)&1
        r=n(b,6)+n(b,7)*2+n(a,0)*4; g=n(b,3)+n(b,4)*2+n(b,5)*4; bl=n(b,0)+n(b,1)*2+n(b,2)*4
        o.append(g<<6|r<<3|bl)
    return o
def out(n,b): open(R+'/build/'+n,'wb').write(bytes(b)); return len(b)
C0=chars(0x0000); C1=chars(0x1800); T0=chars(0x3000)
def sprites(c): return [np.block([[c[4*i],c[4*i+1]],[c[4*i+2],c[4*i+3]]]) for i in range(64)]
out('tiles_game.bin',b''.join(tile(t) for t in C0))
out('tiles_title.bin',b''.join(tile(t) for t in T0))
S=b''.join(spr(t) for t in sprites(C0)+sprites(C1)); out('sprites.bin',S)
# 매연 글꼴: 글자 E0h~ECh 를 색 2 하나짜리로 바꾼다
sm=np.unpackbits(np.frombuffer(main[0x7f83:0x7f83+104],np.uint8)).reshape(13,8,8)[:,:,::-1]*2
out('tiles_smoke.bin',b''.join(tile(t) for t in sm))
# 보너스 큰 글자와 매연: 글자 C6h~FBh 의 위아래 짝 27개를 스프라이트 반쪽(8x16, 색 3비트)으로. 짝마다 48바이트
cb=C0.copy(); cb[0xe0:0xed]=sm
out('bonus.bin',b''.join(np.packbits((np.vstack([cb[t],cb[t+1]])>>k)&1,axis=1).tobytes() for t in range(0xc6,0xfc,2) for k in range(3)))
out('map.bin',gfx[0x5f80:0x7a80].tobytes())
# 팔레트 다섯 벌(게임 넷, 제목 하나)을 색 64개씩
P=[pal(main[0x77e3+128*k:]) for k in range(4)]
P.append(pal(main[0x79e3:]))   # 제목용
out('pal.bin',b''.join(bytes([c&255,c>>8]) for p in P for c in p))
# --- 두 층을 겹친 타일 ---
# 엘리베이터 한 대를 위에서 아래로 읽을 때 이웃하는 짝: 통로(줄 있음/없음), 천장판, 안, 바닥판, 빈 통로
REAL={(0x3f,0x3f),(0x37,0x37),(0x37,0x3f),(0x3f,0x37),(0x3f,0x3e),(0x37,0x3d),(0x3f,0x3d),(0x3f,0x3c),(0x3e,0x3b),(0x3d,0x3b),(0x3c,0x3b),(0x3b,0x3b),
      (0x3b,0x3a),(0x3b,0xfc),(0x3b,0x38),(0x3a,0x3f),(0xfc,0x3f),(0xfc,0x37),(0x38,0x3f)}
REAL|={(t,0) for p in REAL for t in p}|{(0,t) for p in REAL for t in p}
def comp(C,trip,cls2,evenonly):
    # trip: (건물 타일 종류, 위 타일, 아래 타일, 어긋남) 모음 / cls2: 겹쳐야 하는 건물 타일들(첫째는 0 = 빈 타일)
    trip=set(trip)|{(0,x,0,0) for _,a,b,_ in trip for x in(a,b) if x}   # 어긋남이 0 이면 위 타일만 본다
    ids=sorted({t for _,a,b,_ in trip for t in(a,b)}-{0}); idn={0:0}; idn.update({t:k+1 for k,t in enumerate(ids)})
    assert len(ids)<64
    pairs=sorted({(a,b) for _,a,b,_ in trip}); pn={p:k for k,p in enumerate(pairs)}; print('이웃 짝',len(pairs),'타일',len(ids))
    pats={}; order=[]
    def add(t):
        k=t.tobytes()
        if k not in pats: pats[k]=len(order); order.append(t)
        return pats[k]
    ncls=len(cls2); NP=4 if evenonly else 8; tab=np.zeros((ncls,NP,128),np.uint16)
    want=set(trip)
    for ci,t2 in enumerate(cls2):
        for ph in range(8):
            if evenonly and ph&1: continue
            if evenonly: pi=ph>>1        # 게임에서는 어긋남이 늘 짝수라 넷만 담는다
            else: pi=ph
            for (a,b),k in pn.items():
                if a==0 and b==0: continue
                if evenonly is None and (0,a,b,ph) not in want: continue
                if ci>=3 and (a,b) not in REAL: continue   # 드문 건물 타일에는 실제로 이웃하는 짝만
                A=C[a].copy();B=C[b]; v=np.vstack([A,B])[ph:ph+8]; v=np.where(v>0,v+8,0); u=C[t2]; m=np.where(u>0,u,v)
                tab[ci,pi,k]=add(m.astype(np.uint8))+0x200
    c2=np.zeros(256,np.uint8)
    for t in range(256):
        c2[t]= cls2.index(t)+1 if t in cls2 else (0 if (C[t]!=0).any() else 1)
    i3=np.zeros(256,np.uint8)
    for t,k in idn.items(): i3[t]=k
    for t in range(256):
        if t not in idn and (C[t]==0).all(): i3[t]=0
    pt=np.full((64,64),0xff,np.uint8)
    for (a,b),k in pn.items(): pt[idn[a],idn[b]]=k
    print('겹친 타일',len(order)); assert len(order)<=(944 if evenonly else 1000) and len(pairs)<128
    # 뱅크 배치(C000h 에 끼운다): 000 cls2, 100 id3, 200 짝표 줄 주소(아래), 240 (위), 300 표, 그 뒤에 짝표
    # 표는 (종류, 어긋남)마다 낮은 바이트 128, 높은 바이트 128
    ct=bytearray()
    for ci in range(ncls):
        for ph in range(NP):
            w=np.where(tab[ci,ph]==0,0,tab[ci,ph]|0x1000)   # 팔레트 1
            ct+=bytes((w&255).astype(np.uint8))+bytes((w>>8).astype(np.uint8))
    n=len(ids)+1; base=0xc300+len(ct)
    ST=16 if n<=16 else 64; rows=[base+ST*k if k<n else base for k in range(64)]
    bank=c2.tobytes()+i3.tobytes()+bytes(r&255 for r in rows)+bytes(128)[:0]+bytes(r>>8 for r in rows)
    bank+=bytes(0x300-len(bank))+bytes(ct)+pt[:n,:ST].tobytes()
    print('표',len(bank)); assert len(bank)<=8192
    return bytes(bank),b''.join(tile(t) for t in order)
if __name__=='__main__':
    g=pickle.load(open(R+'/tools/pairs_game.pkl','rb')); t=pickle.load(open(R+'/tools/pairs_title.pkl','rb'))
    b,p=comp(C0,g,[0,0x4d,0x4e,0x7e,0x7f,0x9d,0x9f],True); out('ctab_game.bin',b); out('comp_game.bin',p)
    b,q=comp(T0,t,[0],None); out('ctab_title.bin',b); out('comp_title.bin',q)
    open(R+'/gen/gfx.inc','w').write(''.join('COMP%s_B = %d\nCOMP%s_N = %d\n'%(n,len(x)//8192,n,len(x)%8192//32) for n,x in(('G',p),('T',q))))
