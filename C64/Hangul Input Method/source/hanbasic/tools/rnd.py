from diff import *
import random
def strip(s): return s
def run(seed,n):
    R=random.Random(seed);a=copy.deepcopy(A);b=copy.deepcopy(B);log=[];cur=0
    for i in range(n):
        z=R.random()
        if z<.5: k=bytes([R.choice(b'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789 .,;:"""+-*/=()<>?!#$%&@')])*R.choice([1,1,1,2,3,30 if R.random()<.12 else 1])
        elif z<.9: k=bytes([R.choice([0x11,0x91,0x1d,0x9d,0x9d,0x1d,0x14,0x14,0x14,0x94,0x94,0x94,0x13,0x92,0x91,0x91])])*R.choice([1,1,2,5,12])
        elif z<.93: k=bytes([R.choice([0x05,0x1c,0x9e,0x85,0x8c,0xa0,0xa1,0xc1,0xda,0xff,0x5e,0x5f,0x5b,3,0x0e+0x80])])
        elif z<.96: k=b'\x8d'
        else: k=R.choice([b'\r',b'\x13LIST\r',b'?"X";\r',b'\r\r',b'10 PRINT "HI":REM\r',b'?1,2,3\r'])
        log.append(k)
        if len(sys.argv)>4 and i==int(sys.argv[4]):
            for q,x in enumerate(k):
                a.key(k[q:q+1]);b.key(k[q:q+1]);print(q,k[q:q+1],[int(v<128) for v in a.m.r[0xd9:0xd9+8]],list(b.m.r[L['link']:L['link']+8]));
            print(a.text());print('==');print(b.text());return 'x',i
        for x in k:
            k1=bytes([x]);a.key(k1);b.key(k1)
        # long lines behave differently on purpose
        r=b.m.r;lk=r[L['link']:L['link']+25]
        if any(lk[j] and lk[j+1] for j in range(24)): return 'third row',i
        (sa,ca),(sb,cb)=a.screen(),b.screen();y,x=ca
        if sa[y][x]!=sb[y][x] and sa[y][x]^128==sb[y][x]:sa[y][x]^=128
        qa=(a.m.r[0xd4],a.m.r[0xd8],a.m.r[0xc7]!=0);qb=(b.m.r[0xd4],b.m.r[0xd8],b.m.r[0xc7]!=0)
        la=[int(v<128) for v in a.m.r[0xd9:0xd9+25]];la[0]=0
        if sa!=sb or ca!=cb or qa!=qb or la!=list(lk):
            print('DIFF seed',seed,'step',i,ca,cb,qa,qb,log[-8:]);print(a.text());print('=====');print(b.text())
            print([(yy,xx,sa[yy][xx],sb[yy][xx]) for yy in range(25) for xx in range(40) if sa[yy][xx]!=sb[yy][xx]][:8],list(lk),[int(v<128) for v in a.m.r[0xd9:0xd9+25]]);return 'DIFF',i
    return 'same',n
if __name__=='__main__':
    for sd in range(int(sys.argv[1]),int(sys.argv[2])):
        t=run(sd,int(sys.argv[3]));print(sd,t,flush=True)
        if t[0]=='DIFF':break
