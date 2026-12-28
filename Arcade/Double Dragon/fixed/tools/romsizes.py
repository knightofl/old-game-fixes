# sizes that decide the ROM layout: BG slots for an 18 x 16 window, characters really used, sample total
import re,sys,collections
src=open('pce/tools/make_gfx.py').read()
a=src.index('wins = []'); b=src.index('rows = []',a)
pre=src[:a]
exec(compile(pre.replace('os.path.abspath(__file__)','"/Users/knightofl/rea-work/ddragon/pce/tools/make_gfx.py"'),'gfx','exec'))
for WW,HH in ((21,18),(18,16),(17,16),(17,15)):
    wins=[]
    for (c,r) in sorted(scr):
        for x0 in range(c*16,c*16+16):
            for y0 in range(r*16,r*16+16):
                t=set(); void=0
                for y in range(y0,y0+HH):
                    for x in range(x0,x0+WW):
                        v=tile(x,y)
                        if v is None: void+=1
                        else: t.add(v)
                        if (x,y) in extra: t|=extra[x,y]
                if void<=100*WW*HH//378: wins.append(t)
    adj=collections.defaultdict(set)
    for t in wins:
        for q in t: adj[q]|=t
    col={}
    for q in sorted(adj,key=lambda q:(-len(adj[q]),q)):
        used={col[z] for z in adj[q] if z in col}; k=0
        while k in used: k+=1
        col[q]=k
    print('window',WW,'x',HH,'max distinct',max(map(len,wins)),'slots',max(col.values())+1,'words',(max(col.values())+1)*64)
used=set()
import glob
S=8+128+1024+2048+384+2048
for f in glob.glob('runtime/prof/*.vid'):
    d=open(f,'rb').read()
    for o in range(0,len(d)-S+1,S*4):
        fg=d[o+1160:o+3208]; used|={(fg[2*j]&7)<<8|fg[2*j+1] for j in range(1024)}
print('characters seen in logs',len({u&1023 for u in used}))
s=open('regions/sound_8000.bin','rb').read()
print('sample bytes',sum(((s[0x966+3*i+2]>>1)-(s[0x966+3*i+1]>>1))*512 for i in range(27)))
