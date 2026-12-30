# 난수 조작으로 원본과 PC엔진판을 나란히 돌린다: lk2.py 씨앗 틱수 [2인용]
from lock import *
import time
def run(seed,N,two=False,stop=40,verb=1,hook=None,smart=None):
    a=EA2(); b=E(); r=random.Random(seed); lab=b.lab['irq_tick_done']; bank=1+((lab-0x4000)>>13); seen={}; left=0; cur=0; out=[]; fr=[0]*12; modes=set(); f0=b.g('frames'); rounds=0
    for t in range(N):
        ra=a.until(0x123e); rb=b.l.pce_until(bank,lab&0x1fff,600)
        if rb!=1 or ra!=1: out.append('틱 %d 멈춤 원본 %d 피씨 %d %s'%(t,ra,rb,b.where())); break
        f=b.g('frames'); fr[min(11,f-f0)]+=1; f0=f
        d=cmpram(a,b); new=[x for x in d if x[0] not in seen]
        for x in new: seen[x[0]]=t
        if new: out.append('틱 %d 모드 %d/%d '%(t,a.b(0x80ac),b.z(0x80ac))+' '.join('%04X(%s) %02X/%02X'%(x[0],nm(x[0]),x[1],x[2]) for x in new[:12]))
        if len(seen)>stop: break
        m=a.b(0x80ac); modes.add(m); rounds=max(rounds,a.b(0x8237))
        if hook: hook(a,b,t)
        in2=0xff; in0=0xff; p=0; p2=0
        if m not in(5,6):
            k=(t//4)%8
            if k<2: in2&=~0x20; p|=4
            if k==6:
                if two: in2&=~0x80; p2|=8
                else: in2&=~0x40; p|=8
        else:
            if smart: cur=smart(a,r)
            else:
                if left<=0:
                    left=r.randint(2,14); cur=0; x=r.random()
                    if x<.36:cur|=1
                    elif x<.72:cur|=2
                    y=r.random()
                    if y<.35:cur|=4
                    elif y<.5:cur|=8
                left-=1; cur&=15
                if r.random()<.25:cur|=0x10
                if r.random()<.06:cur|=0x20
            in0&=~cur
            for bit,pb in((0,7),(1,5),(2,6),(3,4),(4,1),(5,0)):
                if cur>>bit&1: p|=1<<pb; p2|=1<<pb
        # RUN 은 크레딧이 없으면 동전도 넣으므로 원본에도 똑같이 넣는다
        if p&8 and b.z(0x0)is not None and b.ram[b.lab.get('credits',0x3800)&0x1fff]==0 and m in(1,5,9): in2&=~0x20
        # 조작은 틱의 첫머리에 읽히므로 바로 넣는다
        a.inp(in0=in0&0xff,in1=in0&0xff); b.ram[0x10ab]=in0&0xff; b.ram[0x10ac]=in0&0xff
        a.until(0x38)   # 다음 인터럽트 입구에서 바꿔야 두 기계가 같은 때 읽는다
        a.inp(in0=in0&0xff,in1=in0&0xff,in2=in2&0xff,in3=0xef); b.pad[0]=p; b.pad[1]=p2; b.ram[0x4f]|=p2&8   # 2번 RUN 은 두 주사 눌려야 치므로 지난 주사에도 눌린 것으로 둔다
    return dict(seed=seed,ticks=t+1,diff=len(seen),out=out,fr=fr,modes=sorted(modes),rounds=rounds,score=a.mem[0x834d:0x8353].tobytes().hex(),a=a,b=b)
if __name__=='__main__':
    T=time.time(); s=int(sys.argv[1]); R=run(s,int(sys.argv[2]),two=len(sys.argv)>3)
    print('씨앗',s,'틱',R['ticks'],'다름',R['diff'],'주사 수 분포',R['fr'],'상태',R['modes'],'라운드',R['rounds'],'겹침 빠짐',int(R['b'].ram[0x50]),'한 줄 최대',R['b'].g('sprmax'),'%.0f초'%(time.time()-T))
    for x in R['out'][:12]: print('  ',x[:900])
