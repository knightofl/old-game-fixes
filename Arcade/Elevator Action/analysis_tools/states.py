from bot import play
from shot import render
from PIL import Image,ImageDraw
seen={}
def hook(e,f):
    if e.b(0x80ac)!=5 or f<1200: return
    for i,b in enumerate((0x851a,0x853a,0x855a)):
        k=('P' if i==0 else 'E',e.b(b+6),e.b(b+9),e.b(b+12))
        if e.b(b+4)==255 or e.b(b+9)==255: continue
        if k not in seen:
            y=240-e.b(b+22); x=e.b(b)
            if not 30<y<200: continue
            im=render(e.mem); y-=16; seen[k]=im.crop((max(0,min(200,x-24)),max(0,min(168,y-34)),max(0,min(200,x-24))+56,max(0,min(168,y-34))+56))
for s,d in ((1,{}),(7,{'dsw3':0xbf}),(5,{'dsw3':0xbf})): play(s,14000,d,hook=hook)
ks=sorted(seen); print(len(ks))
W=14; im=Image.new('RGB',(W*114,((len(ks)+W-1)//W)*126),(255,255,255)); dr=ImageDraw.Draw(im)
for i,k in enumerate(ks): im.paste(seen[k].resize((112,112),0),(i%W*114,i//W*126+12)); dr.text((i%W*114,i//W*126),'%s l%d m%d f%d'%k,fill=(0,0,0))
im.save('states.png'); print(im.size)
