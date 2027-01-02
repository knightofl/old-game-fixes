# 창까지 섞은 무작위 조작
import random,sys
s=int(sys.argv[1]); end=int(sys.argv[2]); random.seed(s); t=620; r=['620-626:run']; t=700
D=['up','up,left','up,right','left','right','down']
while t<end:
    x=random.random()
    if x<.13:
        b=random.choice(['run','iii','iv','v','vi','vi']); r.append(f'{t}-{t+6}:{b}'); t+=random.randint(12,120)
        for _ in range(random.randint(0,6)):
            r.append(f"{t}-{t+6}:{random.choice(['left','right','up','down','ii','select','i','run',b])}"); t+=random.randint(8,60)
    else:
        n=random.randint(10,80); r.append(f'{t}-{t+n}:{random.choice(D)}')
        for k in range(t,t+n,12): r.append(f"{k}-{k+6}:{'i' if random.random()<.15 else 'ii'}")
        t+=n
print(';'.join(r))
