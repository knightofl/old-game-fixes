import sys; from labpath import LAB,PCE
from tamper2 import mk
from ea import EA
e=EA(); e.run(700); o=[int(x) for x in e.mem[0x1274:0x1277]]; e.mem[0x1274:0x1277]=0; s={}; e.run(60)
print('멈춘 동안',hex(e.b(0xc790)))
e.mem[0x1274:0x1277]=o
for k in range(300):
    e.run(1); s[hex(e.b(0xc790))]=s.get(hex(e.b(0xc790)),0)+1
print('다시 보낸 뒤',s)
