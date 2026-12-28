from fuzz import *
import random
exec(open('disk.py').read().split("sam=open")[0].split("from fuzz import *")[1])
def nm(s,n): name(s,n)
def txt(s): a,b=s.text(); return a+b
R=random.Random(5)
ks=[bytes([a,b]).decode('euc-kr') for a in range(0xb0,0xc9) for b in range(0xa1,0xff)]
jam=[chr(0x3131+i) for i in range(51)]
sym=[]
for a in list(range(0xa1,0xad))+list(range(0xca,0xfe)):
    if a==0xa4: continue
    for b in range(0xa1,0xff):
        try: c=bytes([a,b]).decode('euc-kr'); c.encode('johab'); sym.append(c)
        except UnicodeError: pass
allh=[chr(c) for c in range(0xac00,0xd7a4)]; rare=[c for c in allh if c not in set(ks)]
def euc(t): return t.replace('\n','\r\n').encode('euc_kr')
def joh(t): return t.encode('johab').replace(b'\n',b'\r\n')
T={'KS':''.join(ks),'JAMO':'시험 '+''.join(jam),'SYM':'기호 '+''.join(sym),'RARE':'드문 글자 '+''.join(R.sample(rare,1200)),'MIX':'안녕하세요, 코모도어 64!\n"값" 뷁 똠방각하 「인용」 漢字 abc\n\n끝'}
T={k:'\n'.join(v[i:i+60] for i in range(0,len(v),60)) if k!='MIX' else v for k,v in T.items()}
d={};s=C64(d);s.idle();s.press('SP')
for k,t in T.items():
    for i in range(0,len(t),5000):
        p=t[i:i+5000];want=p.encode('johab').replace(b'\n',b'\r')
        for f,enc in(('EU',euc),('JO',joh)):
            d[f.encode()]=enc(p); s.press('F3'); 
            if msg(s)=='q_lose': s.press('y')
            nm(s,f.lower()); g=txt(s); assert msg(s)=='s_loaded',msg(s)
            assert g==want,(k,f,[(x,y) for x,y in zip(g.decode('johab','replace'),p.replace('\n','\r')) if x!=y][:5],len(g),len(want))
            assert s.m.r[L['kcode']]==(f=='EU'),(k,f)
            s.press('F5');nm(s,'o1');assert msg(s)=='s_saved' or s.press('y') is None
            assert d[b'O1']==enc(p),(k,f,'save',[(i,x,y,p[i//2-3:i//2+2]) for i,(x,y) in enumerate(zip(d[b'O1'],enc(p))) if x!=y][:6]); del d[b'O1']
            s.press('F6',(15,)) if 0 else s.press('F5',(15,)); s.press('F5');nm(s,'o2'); assert d.pop(b'O2')==(joh if f=='EU' else euc)(p),(k,f,'cross')
    print(k,len(t),'ok',flush=True)
for raw in('안'.encode('euc-kr')+b'\xb0','안\xff'.encode('latin1','ignore')+b'\xb0\xa1\x80A\xb0\xa1',b'\xa4\xd4\xa4',b'abc',b'',b'\xa4\xd4\xa4\xa1\xa4\xbf\xa4\xd4'):
    d[b'Z']=raw;s.press('F3')
    if msg(s)=='q_lose': s.press('y')
    nm(s,'z');print(raw,txt(s),txt(s).decode('johab','replace'))
