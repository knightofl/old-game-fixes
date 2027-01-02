exec(open('analysis/evidence/player/smap.py').read().split("if __name__")[0])
import sys
for st,g in M.items():
    if st==3: # vertical: v index = down ; world: v = (N-1-p)
        N=len(g); rows=[g[N-1-i] for i in range(N)]; W_=32
    else:
        rows=[[g[p][v] for p in range(len(g))] for v in range(32)]; N=32; W_=len(g)
    open(f'analysis/evidence/player/m{st}.txt','w').write(f'{W_} {N}\n'+'\n'.join(' '.join(map(str,r)) for r in rows)+'\n')
