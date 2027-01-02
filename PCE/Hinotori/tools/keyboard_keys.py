# 키워드를 자판으로 넣는 조작: kb.py 시작프레임 글자들 → "KEYS", 끝 프레임
import sys
f=int(sys.argv[1]); c=r=0; o=[]
def p(b,n=5):
    global f
    o.append(f"{f}-{f+n}:{b}"); f+=10
for ch in sys.argv[2]:
    i=int(ch) if ch.isdigit() else ord(ch)-55
    tr,tc=divmod(i,12)
    while r<tr: p('down'); r+=1
    while r>tr: p('up'); r-=1
    d=(tc-c)%12
    while c!=tc:
        if d<=6: p('right'); c=(c+1)%12
        else: p('left'); c=(c-1)%12
    p('ii')
p('run')
print(';'.join(o)); print(f,file=sys.stderr)
