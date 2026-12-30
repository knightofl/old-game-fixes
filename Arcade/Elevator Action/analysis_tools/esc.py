import sys; from labpath import LAB,PCE
import bot,collections
S=collections.defaultdict(collections.Counter); last={}
def hook(e,f):
    if e.b(0x80ac)==5:
        for k in range(5):
            b=0x851a+0x20*k
            if e.b(b+6)==4 and e.b(b+3)==0x38:
                x=e.b(b); p=last.get(k)
                if p and abs(p[0]-x)==2: S[('왼' if x<128 else '오른')+('바깥으로' if (x<p[0])==(x<128) else '안으로')][e.b(b+0xc)]+=1
                last[k]=(x,)
            else: last.pop(k,None)
        if f%600==0: e.mem[0x8521]=[16,17,18,19,20,21][f//600%6]
e=bot.play(int(sys.argv[1]),14000,{'dsw3':0xbf},hook=hook)
print({k:dict(v) for k,v in S.items()},'402E',int(e.ex[0x402e]),'4043',int(e.ex[0x4043]))
