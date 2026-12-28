from fuzz import *
exec(open('disk.py').read().split("sam=open")[0].split("from fuzz import *")[1])
d={b'F%02d'%i:('내용 %d'%i).encode('johab')*(i*40+1) for i in range(30)};d[b'LONG NAME HERE 16']=b'x';d.pop(b'LONG NAME HERE 16');d[b'SIXTEEN CHARS OK']=b'end'
s=C64(d);s.idle();s.press('SP')
for c in 'mfsk':s.us(c)
before=s.text()
def dump():
    m=s.m.r;o=[]
    for y in range(19):
        l=''
        for x in range(64):
            a,b=m[0xd600+y*64+x],m[0xdb00+y*64+x]
            l+=chr(a) if 32<=a<127 else bytes([a,b]).decode('johab','replace') if a>127 else ''
        o.append(l.rstrip())
    return o
s.press('F3',(15,));print(msg(s),*dump()[:3],sep='\n');s.press('ST');assert s.text()==before
s.press('F3',(15,))
for i in range(30):s.press('CD')
print(*dump(),sep='\n')
for i in range(20):s.press('CD',(15,))
print(dump()[0],dump()[1]);s.press('RET');print('after',msg(s));s.press('y');print(msg(s),s.text()[1][:20].decode('johab'),bytes(s.m.r[L['fname']:L['fname']+5]))
s.press('F3',(15,))
for i in range(30):s.press('CD')
s.press('RET');print(msg(s),s.text(),bytes(s.m.r[L['fname']:L['fname']+17]))
