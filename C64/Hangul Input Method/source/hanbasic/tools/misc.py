from fuzz import *
s=C64();m=s.m.r;io=s.m.io
# every syllable against the BDF
for j in range(0,2350,900):
    s.pr('\x93')
    for i in range(j,min(j+900,2350)):
        y,x=divmod(i-j,40); q=bytes([0xb0+i//94,0xa1+i%94]); s.pr(q)
    from build import order
    for i in range(j,min(j+900,2350)):
        y,x=divmod(i-j,40);k=order[i];ch=chr(0xac00+k[0]*588+k[1]*28+k[2])
        assert list(m[0xe000+y*320+x*8:][:8])==glyph(ch,0),ch
s.pr('\x93'+'')
for i in range(51): s.pr(bytes([0xa4,0xa1+i])); y,x=divmod(i,40); assert list(m[0xe000+y*320+x*8:][:8])==glyph(chr(0x3131+i),0)
print('glyphs ok')
s.pr('\x93\x12가\x92나'); assert list(m[0xe000:0xe010])==glyph('가',1)+glyph('나',0); print('reverse ok')
s.pr(b'\x93\x1c\xb0\xa1\x05A'); assert (m[0xd000]>>4,m[0xd001]>>4)==(2,1); io[0x21]=0; t=s.c.processorCycles+40000
s.c.pc=0x0fff;s.c.p&=~4;m[0xfff]=0x4c;m[0x1000]=0xff;m[0x1001]=0x0f
while s.c.processorCycles<t:s.step()
assert (m[0xd000],m[0xd001],m[0xd3e7]&15)==(0x20,0x10,0); print('colours ok')
s.pr(b'\x93\x8e\xb0\xa1\x61'); assert [m[0x400+i] for i in range(3)]==[0xb0,0xa1,0x61] and list(m[0xe010:0xe018])==list(CG[0x41*8:0x41*8+8]);s.pr('\x0e'); print('graphics mode ok')
s.pr(b'\x93\xb0A\xa4 \xc1');s.pr('\r'); assert bytes(m[0x400:0x405])==b'\xb0A\xa4 \xc1'; print('lone graphics ok')
# INPUT: prompt is not part of the answer
s.pr('\x93이름? ');s.begin();s.press('F7');s.ty('ghdrlfehd');s.shot('i.png');s.ty('\n');g=s.line();print('INPUT',g.decode('euc-kr'));assert g.decode('euc-kr')=='홍길동\r'
s.pr('\r');s.begin();s.ty('tkfkd'*23+'\n');g=s.line();print('long',len(g));assert len(g)==90
# GET and POKEd keys
s.pr('\x93');s.c.pc=0xfff;s.held={10};t=s.c.processorCycles+60000
while s.c.processorCycles<t:s.step()
s.held=set();a=s.call(L['getin']);b=s.call(L['getin']);print('GET',a,b);assert (a,b)==(65,0)
m[0x277:0x27b]=b'RUN\r';m[0xc6]=4;s.call(L['basin'],wait=True)
while s.c.pc!=0xfff:s.step()
g=s.line();print('POKE 631',g);assert g==b'RUN\r'
# LIST: the ROM loop at $a6ef-$a71a, REM and quotes
def LIST(line):
    r=s.m.r;r[0x0f]=1;r[0x5f],r[0x60]=0,0x20;r[0x2000:0x2004]=bytes(4);r[0x2004:0x2004+len(line)+1]=line+b'\0';y=3;x=s.out=bytearray()
    a=32;y=4
    def show(a):
        x.append(a)
        if a==34:r[0x0f]^=0xff
    while True:
        a=r[0x2000+y]
        if a==0:return bytes(x)
        c=s.c;c.pc=L['listh'];c.a=a;c.y=y;c.p=(c.p&~0x82)|(a&0x80);c.p&=~4
        while c.pc not in(0xa6f3,0xa71a):s.step()
        assert c.y==y and c.a==a and bool(c.p&0x80)==(a>127)
        if c.pc==0xa6f3 or a<128 or a==255 or r[0x0f]&0x80:show(a)
        else:x.extend({0x8f:b'REM',0x99:b'PRINT',0x83:b'DATA'}.get(a,b'?'))
        y+=1
h='한글'.encode('euc-kr')
for l,w in((b'\x99"'+h+b'"',b'PRINT"'+h+b'"'),(b'\x8f '+h+b' \x99',b'REM '+h+b' \x99'),(b'\x99"\x8f":\x99',b'PRINT"\x8f":PRINT'),(b'\x99A',b'PRINTA')):
    g=LIST(l);assert g==w,(g,w)
print('LIST ok')
s.pr('\x93'+'가나다라\r'*24);s.call(L['bsout'],13);print('scroll cycles',s.cyc);s.call(L['bsout'],0xb0);s.call(L['bsout'],0xa1);print('syllable',s.cyc);s.call(L['bsout'],65);print('letter',s.cyc);s.call(L['bsout'],0x93);print('clr',s.cyc)
s.call(0xc000);print('SYS again ok',s.dump()[1])
