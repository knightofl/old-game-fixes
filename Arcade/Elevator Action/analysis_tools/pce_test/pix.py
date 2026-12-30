# 화면 점 비교: pix.py 씨앗 틱수 간격 [2인용]
import sys; from labpath import LAB,PCE
from lk2 import *
from shot import render
import time
W=np.zeros(256,int)
t=1/1000+1/470+1/270
for v in range(8): W[int(round(255*((v&1)/1000+(v>>1&1)/470+(v>>2)/270)/t))]=v
def ref(mem):
    x=np.array(render(mem).convert('RGB')); return W[x[...,1]]<<6|W[x[...,0]]<<3|W[x[...,2]]
def pix(seed,N,step,two=False,save=True,smart=None,frm=0):
    keep={}; bad=[]; n=[0]
    def hook(a,b,t):
        if t-1 in keep:
            r,m=keep.pop(t-1); f=b.fb[:256*224].reshape(224,256).astype(int); d=(r!=f); d[:,:3]=0; d[:,254:]=0; n[0]+=1
            if d.any(): bad.append((t-1,m,int(d.sum()),np.nonzero(d.any(1))[0][[0,-1]].tolist(),np.nonzero(d.any(0))[0][[0,-1]].tolist(),r,f))
        if t>=frm and t%step==0: keep[t]=(ref(a.mem),a.b(0x80ac))
    R=run(seed,N,two=two,hook=hook,smart=smart); return R,n[0],bad
def topng(items,out,cols=2):
    from PIL import Image
    c=lambda f:np.dstack([(f>>3&7)*36,(f>>6&7)*36,(f&7)*36]).astype(np.uint8)
    W_=Image.new('RGB',(cols*524,((len(items)+cols-1)//cols)*230))
    for k,x in enumerate(items):
        X=k%cols*524;Y=k//cols*230; W_.paste(Image.fromarray(c(x[5])),(X,Y)); W_.paste(Image.fromarray(c(x[6])),(X+258,Y))
    W_.save(out)
if __name__=='__main__':
    T=time.time(); R,n,bad=pix(int(sys.argv[1]),int(sys.argv[2]),int(sys.argv[3]),len(sys.argv)>4)
    import collections
    print('씨앗',sys.argv[1],'본 화면',n,'다른 화면',len(bad),'램 다름',R['diff'],'상태별',collections.Counter(x[1] for x in bad),'%.0f초'%(time.time()-T))
    for x in bad[:14]: print('  틱',x[0],'모드',x[1],'점',x[2],'줄',x[3],'칸',x[4])
    # 상태마다 가장 많이 다른 것
    s=[]; 
    for m in sorted({x[1] for x in bad}): s+=sorted([x for x in bad if x[1]==m],key=lambda x:-x[2])[:3]
    if s: topng(s[:12],LAB+'/pce_test/pix%s.png'%sys.argv[1])
