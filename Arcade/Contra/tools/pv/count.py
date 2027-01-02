import glob,struct,collections,os
C=collections.defaultdict(collections.Counter)
for f in glob.glob('runtime/pv/v_*.trc'):
    d=open(f,'rb').read(); i=0
    while i+10<=len(d):
        b,a,b2,n,fr=struct.unpack_from('>BHBHI',d,i); i+=40+0x5400+3*n; C[a][os.path.basename(f)[2:-4]]+=1
for l in open('tools/pv/list3.txt'): b,a=l.split(); print(b,a,dict(C[int(a,16)]))
