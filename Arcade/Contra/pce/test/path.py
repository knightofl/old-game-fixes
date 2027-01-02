# 사용법: python3 -I pce/test/path.py 태그 : 이식판의 path_<태그>.txt 를 원본 이름의 차례로
import re,sys
R=__import__('os').path.dirname(__import__('os').path.abspath(__file__))+'/../../'; seg=None; L={}
inseg={}
for l in open(R+'pce/gen/game.inc'):
    m=re.match(r'\s*\.segment "(\w+)"',l)
    if m: seg=m[1]
    m=re.match(r'([A-Za-z_]\w*):',l)
    if m and not re.match(r'L\d+_|T_|JT_',m[1]): inseg[m[1]]=seg
for l in open(R+'pce/build/contra.lbl'):
    _,a,n=l.split(); n=n[1:]
    if n in inseg:
        s=inseg[n]; b=2 if s=='NATIVE' else 4+2*int(s[4:]); L.setdefault((b,int(a,16)),n)
for l in open(R+f'runtime/path_{sys.argv[1]}.txt'):
    p,b=l.split(); n=L.get((int(b,16),int(p,16)))
    if n: print(n)
