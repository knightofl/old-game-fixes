# 사용법: python3 -I pce/test/cols.py 스테이지 번호 x y w h : 같은 영역의 색 수를 두 화면에서 센다
import sys,glob,zlib,struct
from collections import Counter
exec(open(__import__('os').path.dirname(__import__('os').path.abspath(__file__))+'/../tools/sheet.py').read().split('\nif __name__')[0])
s,i,x0,y0,w,h=map(int,sys.argv[1:]); R=__import__('os').path.dirname(__import__('os').path.abspath(__file__))+'/../../runtime/snap/'
for t,dy in(('a',40),('p',0)):
    _,_,r=load(sorted(glob.glob(f'{R}{t}{s}/*.png'))[i])
    c=Counter(tuple(r[y][3*x:3*x+3]) for y in range(y0+dy,y0+dy+h) for x in range(x0,x0+w)); print(t,' '.join('%d/%d/%d:%d'%(*(round(v*31/255) if t=='a' else round(v*7/255) for v in k),n) for k,n in c.most_common(16)))
