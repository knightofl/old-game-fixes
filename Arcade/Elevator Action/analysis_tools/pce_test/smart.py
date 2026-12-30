# 아래로 내려가 지하의 차까지 가는 간단한 조작
class Smart:
    def __init__(s): s.t=0; s.k=0; s.last=None
    def __call__(s,a,r):
        b=a.b; s.t+=1
        x=(b(0x851a)+b(0x851b))//2 ; loc=b(0x8520); fl=b(0x8521); bs=b(0x802d)
        if s.t%160==1 or s.last!=(fl): s.k=r.randint(0,6); s.last=fl
        tgt=bs if fl<=1 else s.k
        c=0; tx=(2+4*tgt)*8+12+(32 if fl<=1 else 0)
        if loc==1:
            cur=round((x-28)/32)-(1 if fl<=1 else 0)
            if fl<=1 and cur!=bs: c=(2 if tx>x else 1)
            elif r.random()<.05: c=r.choice((1,2))
            else: c=4
        elif loc in(0,2):
            if abs(tx-x)>3: c=2 if tx>x else 1
            if r.random()<.04: c|=0x20
        if r.random()<.2: c|=0x10
        return c
