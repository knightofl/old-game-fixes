#!/usr/bin/env python3
# 사운드 CPU 가 파형을 직접 내보내던 소리(동전, 도주 차, 맞는 소리, 적의 비명)를
# PC엔진의 파형 채널로 옮긴다. 원본의 재생 루프(dig_wave)를 시간까지 그대로 흉내 내서,
# 한 바퀴(표본 N개)를 32칸 파형 한 번으로 바꾸고 화면 주사마다의 음높이와 세기 표로 만든다.
import os,sys,numpy as np
R=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ORG=os.environ['EA_ROM']+'/'
m=open(ORG+'ba3__09.2732.ic70','rb').read()+open(ORG+'ba3__10.2732.ic71','rb').read()
w=lambda a:m[a]|m[a+1]<<8
FPS=59.826; CPU=3e6; PSG=3579545.0
waves=[]; wid={}
def wave(a,n,half=None):
    k=(a,n,half)
    if k not in wid:
        x=np.array(list(m[a:a+n]),float)
        if half is not None: y=x[half*32:half*32+32]
        elif n==24: y=np.array([x[int((i+.5)*24/32)] for i in range(32)])      # 펄스 소리: 한 바퀴의 길이를 지킨다
        elif n==48:   # 표본마다 위아래로 뒤집히는 소리. 뒤집힘(음높이)을 지키고 세기의 물결만 48칸에서 32칸으로 줄인다
            e=np.abs(x-128); y=np.array([128+(1 if i&1 else -1)*e[int((i+.5)*48/32)] for i in range(32)])
        elif n==14: y=np.repeat([x[0::2].mean(),x[1::2].mean()],16)          # 표본마다 뒤집히는 느린 소리: 표본 두 개를 16칸씩으로 늘린다
        else: raise SystemExit('모르는 파형')
        waves.append([int(min(31,v/8)) for v in y]); wid[k]=len(waves)     # 0 은 네모파
    return wid[k]
def gain(v): return 1/(1+.00616*v)            # 세기 값이 클수록 작아진다(소리 회로의 저항 값)
def vol(v): return max(1,min(31,round(31+20*np.log10(gain(v))/1.5)))
def sound(h):
    rep,nseg,tab,gap=m[h+1],m[h+2],w(h+3),m[h+5]; ev=[]; t=0.; first=True
    while True:
        for s in range(nseg):
            a=tab+8*s; n,iv,lp,div=m[a],m[a+1],m[a+2],m[a+3]; wa=w(a+4); v,dv=m[a+6],m[a+7]
            while True:
                per=n*(56+16*((iv or 256)+(gap or 256)))/CPU; ev.append((t,per,wa,n,v)); t+=per
                iv=(iv+div)&255; v=(v+dv)&255; lp=(lp-1)&255
                if lp==0: break
        rep-=1
        if rep==0: break
    # 화면 주사마다의 상태
    o=[]
    for f in range(int(t*FPS)+1):
        tt=(f+.5)/FPS; e=[x for x in ev if x[0]<=tt]
        if not e or tt>t: break
        t0,per,wa,n,v=e[-1]
        k=wave(wa,n,int((tt-t0)/(per/2))&1 if n==64 else None)      # 64칸짜리는 반씩 번갈아 튼다
        # 파형 채널은 F 클럭마다 한 칸 나아간다. 24칸짜리만 한 바퀴의 길이로, 나머지는 표본 간격으로 맞춘다
        F=max(1,min(4095,round(PSG*per/(32 if n==24 else 16*n if n==14 else n)))); o.append((k,vol(v),F))
    r=[]
    for x in o:
        if r and r[-1][1]==x and r[-1][0]<255: r[-1][0]+=1
        else: r.append([1,x])
    if h==w(0x0d41): r=r[:-1] and loopcar(r)
    return r
def loopcar(r):     # 도주 차의 마지막 구간은 255번 되풀이다. 한 토막(23주사쯤)만 남기고 돌린다
    n=0;k=0
    while n<60*4 and k<len(r): n+=r[k][0]; k+=1
    c=0;j=k
    while c<23: c+=r[j][0]; j+=1
    return r[:j]+[[255,(j-k)*4]]
S=[]
tab=0x0d3d
out=['; tools/digsnd.py 가 만든다. 파형 소리: 주사 수, 파형 번호 x 32 + 세기, 음높이(2)']
for i in range(1,5): S.append(sound(w(tab+2*i)))
out.append('dig_hdr_lo: .byte '+','.join('<snd_%02d'%i for i in range(5))); out.append('dig_hdr_hi: .byte '+','.join('>snd_%02d'%i for i in range(5)))
out.append('dig_tab_lo: .byte 0,'+','.join('<dt_%d'%i for i in range(1,5))); out.append('dig_tab_hi: .byte 0,'+','.join('>dt_%d'%i for i in range(1,5)))
for i,r in enumerate(S,1):
    out.append('dt_%d:'%i)
    for d,x in r:
        if isinstance(x,int): out.append('        .byte 255,%d       ; 뒤로 돌아가 되풀이'%x); continue
        k,v,F=x; out.append('        .byte %d,%d,%d,%d'%(d,k<<5|v,F&255,F>>8))
    out.append('        .byte 0')
out.append('dig_waves:')
for x in waves: out.append('        .byte '+','.join(map(str,x)))
assert len(waves)<8
open(R+'/gen/dig.inc','w').write('\n'.join(out)+'\n'); print('파형',len(waves),'칸 수',[len(r) for r in S],'주사',[sum(d for d,_ in r) for r in S])
