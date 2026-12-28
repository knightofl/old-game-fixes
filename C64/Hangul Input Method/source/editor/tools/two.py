from emu import *
def ty(seq,dels=0):
    s=C64(prg='hanedit2.prg');s.idle();s.press('SP')
    for c in seq: s.us(c)
    for _ in range(dels): s.press('DEL')
    return s,s.text()[0].decode('johab')
for q,d,w in[('dkssudgktpdy',0,'안녕하세요'),('rkqtdjqtdl',0,'값없이'),('ekfrdmf',0,'닭을'),('rkqtl',0,'갑시'),('Rhacll',0,'꼼치ㅣ'),('dhkTek',0,'왔다'),('rkrk',1,'가ㄱ'),('rkqt',1,'갑'),('dkTk',0,'아싸'),('EkEk',0,'따따'),('rhkseks!',0,'관단!'),('rr',0,'ㄱㄱ'),('kr',0,'ㅏㄱ'),('dlTdjdy?',0,'있어요?')]:
    s,t=ty(q,d); print(q,t,'ok' if t==w else 'BAD '+w)
s.shot('a.png'); s.press('F7'); [s.us(c) for c in 'mfskgw']; s.press('F1') if 0 else 0; s.shot('b.png'); s.press('F1'); s.shot('c.png')
from PIL import Image
W=Image.new('RGB',(1300,820))
for i,n in enumerate('abc'): W.paste(Image.open(n+'.png'),(i%2*650,i//2*410))
W.save('all.png')
