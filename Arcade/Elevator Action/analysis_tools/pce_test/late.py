from labpath import LAB,PCE
# 뒤쪽 라운드를 원본과 나란히 돌린다: late.py [빠르게]
#   시작할 때 두 기계의 라운드 번호를 똑같이 고친 뒤 난수 단추로 논다. 램은 틱마다, 화면은 몇 틱에 한 번 점 단위로 견준다
from pix import *
from smart import Smart
import collections
from concurrent.futures import ProcessPoolExecutor
def both(a,b,ad,v): a.mem[ad]=v; b.ram[ad-0x8000+0x1800]=v
def job(j):
    T=time.time(); R0,N,docs,two,alarm,smart=j[:6]; seed=j[6] if len(j)>6 else 100+R0; keep={}; bad=[]; n=[0]; st=dict(ev=[],last=None,done=0,en=collections.Counter(),info={},deaths=0,lv=None,bon=0,fa={},spr=0)
    def hook(a,b,t):
        m=a.b(0x80ac); rd=a.b(0x8237)
        if t in(100,N-2): st['fa'][t]=(C.c_long.in_dll(a.l,'frames').value,b.g('frames'))
        if t-1 in keep:
            r,m0=keep.pop(t-1); f=b.fb[:256*224].reshape(224,256).astype(int); d=(r!=f); d[:,:3]=0; d[:,254:]=0; n[0]+=1
            if d.any(): bad.append((t-1,m0,int(d.sum()),np.nonzero(d.any(1))[0][[0,-1]].tolist(),np.nonzero(d.any(0))[0][[0,-1]].tolist(),r,f))
        if t%7==0: keep[t]=(ref(a.mem),m)
        if (m,rd)!=st['last']: st['ev'].append((t,m,rd)); st['last']=(m,rd)
        if m in(3,8,9): st['done']=0
        if m in(4,7) and rd<R0 and a.b(0x802c)==31:
            both(a,b,0x8237,R0); st['done']=1
        for q in range(0x80fb,0x8123,5):
            if a.b(q)!=255 and [a.b(q+i) for i in range(5)]!=[b.z(q+i) for i in range(5)]: st['spr']+=1
        if m==5:
            if rd not in st['info']: st['info'][rd]=(sum(a.b(k)!=8 for k in range(0x8210,0x822f)),a.b(0x837a-0) if 0 else 0)
            st['en'][(a.b(0x837b),0)]+=1
            l=a.b(0x8234)
            if st['lv'] is not None and l==st['lv']-1: st['deaths']+=1
            st['lv']=l; st['bon']|=a.b(0x8373)
            if alarm and a.b(0x8232)<0x0f: both(a,b,0x8232,0x0f)
            if docs:
                if l<3: both(a,b,0x8234,3); st['lv']=3
                if a.b(0x802c)>5: both(a,b,0x802c,5)
                if a.b(0x8523) in(5,6): both(a,b,0x8521,3)
                for k in range(0x8210,0x822f): both(a,b,k,8)
    R=run(seed,N,two=two,hook=hook,smart=Smart() if smart else None)
    if bad: topng(sorted([x for x in bad if x[2]<50000],key=lambda x:-x[2])[:8] or bad[:4],LAB+'/pce_test/late%d_%d.png'%(R0,docs))
    rs=[]; 
    for t,m,r in st['ev']:
        if m==5 and (not rs or rs[-1]!=r): rs.append(r)
    return '라운드 %s%s%s%s 틱 %d 램 다름 %d 화면 다름 %d/%d(꺼진 화면 %d) %s 보이는 적 다름 %d | 놀이한 라운드 %s 빨간 문 %s 적 최대 %s 죽음 %d 보너스목숨 %d 상태 %s 주사분포 %s 걸린 주사(원본, 피씨) %s 한 줄 최대 %d 빠진 짝 %d 점수 %s %.0f초'%(R0,' 문서도움' if docs else '',' 2인' if two else '',' 경보' if alarm else '',R['ticks'],R['diff'],len(bad),n[0],sum(len(np.unique(x[6][30:180,8:250]))==1 or len(np.unique(x[5][30:180,8:250]))==1 for x in bad),[x[:5] for x in bad if x[2]<50000][:6],st['spr'],rs[:12],{k:v[0] for k,v in st['info'].items()},{k[0]:v for k,v in st['en'].items()},st['deaths'],st['bon'],R['modes'],R['fr'],tuple(st['fa'][N-2][i]-st['fa'][100][i] for i in(0,1)) if N-2 in st['fa'] else None,R['b'].g('sprmax'),int(R['b'].ram[0x50]),R['score'],time.time()-T)+''.join('\n   '+x[:300] for x in R['out'][:3])
if __name__=='__main__':
    J=eval(sys.argv[1])
    with ProcessPoolExecutor(4) as ex:
        for x in ex.map(job,J): print(x,flush=True)
