from PIL import Image,ImageDraw
def sheet(ims,f):
    W=Image.new('RGB',(256*len(ims),236)); D=ImageDraw.Draw(W)
    for i,(n,x) in enumerate(ims): W.paste(x,(256*i,12)); D.text((256*i,0),n)
    W.save(f)
