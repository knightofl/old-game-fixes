"""tune.sh의 녹음을 견준다: tune.py 초 명령들. 명령을 보낸 때부터 0.05초마다 반음별 세기의 무늬를 구해 상관을 낸다(1 = 같음)"""
import sys,wave,numpy as np
def ld(p,t0,L):
    w=wave.open(p+'.wav'); fs=w.getframerate(); a=int(t0*fs); w.setpos(min(a,w.getnframes())); n=w.getnchannels(); d=np.frombuffer(w.readframes(int(L*fs)),'<i2').reshape(-1,n).mean(1); return fs,d
def feat(fs,d,hop=.05,win=.2):
    N=int(win*fs); H=int(hop*fs); W=np.hanning(N); f=np.fft.rfftfreq(1<<14,1/fs); C=[];R=[]; cents=69+12*np.log2(np.maximum(f,1)/440); ok=(f>55)&(f<4000)
    idx=np.round(cents).astype(int)
    for i in range(0,len(d)-N,H):
        x=d[i:i+N]; x=x-x.mean(); R.append(np.sqrt((x**2).mean())); X=np.abs(np.fft.rfft(x*W,1<<14)); v=np.zeros(120); np.maximum.at(v,np.clip(idx[ok],0,119),X[ok]); C.append(v)
    return np.array(C),np.array(R)
def go(c,L):
    o=[]
    for s in 'ap':
        t=float(open(f'runtime/snd/t{s}{c}.txt').read().split()[1]); o.append(feat(*ld(f'runtime/snd/t{s}{c}',t,L)))
    (A,ra),(B,rb)=o; best=(-1,0)
    lg=lambda V,r: np.log1p(V/ (V.max()*.003+1e-9))
    a=lg(A,ra);b=lg(B,rb); a=a-a.mean(1,keepdims=1); b=b-b.mean(1,keepdims=1)
    for k in range(-8,9):
        x=a[max(0,k):]; y=b[max(0,-k):]; n=min(len(x),len(y)); r=(x[:n]*y[:n]).sum()/np.sqrt((x[:n]**2).sum()*(y[:n]**2).sum()); best=max(best,(r,k))
    db=lambda r:' '.join(f"{20*np.log10(r[i:i+40].mean()+1):.0f}" for i in range(0,len(r)-39,40))
    print(c,f"무늬상관 {best[0]:.2f} 시차 {best[1]*.05:+.2f}s\n   아케이드 dB/2초 {db(ra)}\n   PC엔진  dB/2초 {db(rb)}")
for c in sys.argv[2:]: go(c,float(sys.argv[1]))
