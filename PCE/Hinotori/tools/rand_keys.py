"""무작위 조작 사용법: python3 -I rand_keys.py [첫 씨앗, 끝] > 파일 (한 줄 = 한 판)"""
import random, sys
a, b = (int(x) for x in (sys.argv[1:] or [0, 12]))
for s in range(a, b):
    random.seed(s); r = []; t = 60
    while t < 14000:
        d = random.choice(['up', 'up,left', 'up,right', 'left', 'right', 'down', 'right', 'left']); n = random.randint(20, 90)
        r.append(f'{t}-{t+n}:{d}')
        if random.random() < .25: r.append(f'{t}-{t+6}:i')
        t += n
    r += [f'{k}-{k+6}:ii' for k in range(60, 14000, 14)]
    print(';'.join(r))
