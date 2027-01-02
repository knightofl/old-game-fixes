# 사용법: python3 -I pce/test/where.py 세그먼트(0-6, N) 주소.. : 그 주소 앞의 이름
import re,sys
R=__import__('os').path.dirname(__import__('os').path.abspath(__file__))+'/../../pce/'
seg=sys.argv[1]; names={}
cur=None; lab=set()
for l in open(R+'gen/game.inc'):
    m=re.match(r'\s*\.segment "(\w+)"',l)
    if m: cur=m[1]
    m=re.match(r'([A-Za-z_]\w*):',l)
    if m and cur==('CODE'+seg if seg!='N' else 'NATIVE'): lab.add(m[1])
A=[]
for l in open(R+'build/contra.lbl'):
    _,a,n=l.split(); n=n[1:]
    if n in lab: A.append((int(a,16),n))
A.sort()
for x in sys.argv[2:]:
    x=int(x,16); q=[t for t in A if t[0]<=x]; print('%04X'%x,q[-1][1],x-q[-1][0], q[-2][1])
