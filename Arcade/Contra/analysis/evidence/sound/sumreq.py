import re,glob,collections
sent=disp=0; S=collections.defaultdict(lambda: collections.Counter()); A=collections.Counter(); T={}
fade=[]
for f in sorted(glob.glob('analysis/evidence/sound/req_*.txt')):
    t=open(f).read(); n=f[20:-4]
    if 'total\t80f8' not in t: print('incomplete',n); continue
    for c,mo,stg,k in re.findall(r'SENT (\w\w) mode(\d+) stage(\d+)\tn\t(\d+)',t): sent+=int(k); A[c]+=int(k)
    disp+=int(re.search(r'total\t80f8\t(\d+)',t)[1])
    for site,c,mo,st,stg,k in re.findall(r'REQ\t(\S+?)=(\w\w) mode(\d+) step(\d+) stage(\d+)\tn\t(\d+)',t): S[c,site][f"{'demo' if mo!='2' else 's'+stg}"]+=int(k)
    prev=None
    for l in t.split('\n'):
        m=re.match(r't(\d+) f(\d+) (82fa|8323) A=(\w\w).*602C=(\w{8}) 6036=(\w{4}) 6000=(\w\w) 6003=(\w\w) 6006=(\w\w)',l)
        if m and (m[5][:4]!='0000' or m[6][:2]!='00'): fade.append((n,m[2],m[3],m[4],m[5],m[6]))
print('sent',sent,'dispatched',disp,'lost',sent-disp)
for (c,site),v in sorted(S.items()): print(c,site,dict(v))
print('never sent:',[f'{i:02X}' for i in list(range(0,0x3c))+list(range(0x40,0x4e))+[0x70,0x71,0x80] if A[f'{i:02X}']==0])
for x in fade: print(x)
