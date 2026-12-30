from lock import *
a=EA2(); b=E(); N=int(sys.argv[1]) if len(sys.argv)>1 else 3000
lab=b.lab['irq_tick_done']; bank=1+((lab-0x4000)>>13)
seen={}; 
import time; T=time.time()
for t in range(N):
    ra=a.until(0x123e); rb=b.l.pce_until(bank,(lab)&0x1fff,600)
    if rb!=1 or ra!=1: print('틱',t,'원본',ra,'피씨',rb,b.where()); break
    d=cmpram(a,b); new=[x for x in d if x[0] not in seen]
    for x in new: seen[x[0]]=t
    if new and len(seen)<400: print('틱',t,'모드',a.b(0x80ac),b.z(0x80ac),' '.join('%04X(%s) %02X/%02X'%(x[0],nm(x[0]),x[1],x[2]) for x in new[:14]))
    if len(seen)>int(sys.argv[2] if len(sys.argv)>2 else 60): print('그만'); break
print('틱',t+1,'까지, 다른 자리',len(seen),'시간',round(time.time()-T,1))
