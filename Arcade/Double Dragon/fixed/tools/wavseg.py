# loudness (dB of full scale, mean removed) per 40 ms of two recordings, relative to given start seconds. usage: wavseg.py A.wav startA B.wav startB from to
import sys,wave,numpy as np
def ld(p):
    w=wave.open(p); d=np.frombuffer(w.readframes(w.getnframes()),'<i2').reshape(-1,w.getnchannels()).mean(1); return d,w.getframerate()
a,sa,b,sb=sys.argv[1],float(sys.argv[2]),sys.argv[3],float(sys.argv[4]); f,t=float(sys.argv[5]),float(sys.argv[6]); A,ra=ld(a);B,rb=ld(b); s=f
def db(d,r,x): v=d[int(x*r):int((x+.04)*r)]; return 20*np.log10(max(np.std(v) if len(v) else 0,1)/32768)
while s<t: print(f'{s:5.2f}  {db(A,ra,sa+s):6.1f} {db(B,rb,sb+s):6.1f}'); s+=.04
