import sys,re
sys.path.insert(0,'/home/claude')
from dos33 import files
D=files(open('/mnt/user-data/uploads/90a1fbdd-mr-128.dsk','rb').read())
CHO='ㄱㅁㅂㅅㅌㅍㅎㅈㄴㄷㄹㅇㅊㅋㄲㅆㄸㅃㅉ'           # glyph order in the Apple font
JUNG='ㅏㅐㅣㅓㅔㅑㅕㅒㅖㅗㅛㅜㅠㅡㅘㅙㅚㅟㅝㅞㅢ'
JONG='ㄱㅁㅂㅅㅌㅍㅎㅈㄴㄷㄹㅇㅊㅋㄲㅆㄳㄵㄶㄺㄻㄼㄽㄾㄿㅀㅄ'
JC={c:i+2 for i,c in enumerate('ㄱㄲㄴㄷㄸㄹㅁㅂㅃㅅㅆㅇㅈㅉㅊㅋㅌㅍㅎ')}
JV=dict(zip('ㅏㅐㅑㅒㅓㅔㅕㅖㅗㅘㅙㅚㅛㅜㅝㅞㅟㅠㅡㅢㅣ',[3,4,5,6,7,10,11,12,13,14,15,18,19,20,21,22,23,26,27,28,29]))
JT=dict(zip('ㄱㄲㄳㄴㄵㄶㄷㄹㄺㄻㄼㄽㄾㄿㅀㅁㅂㅄㅅㅆㅇㅈㅊㅋㅌㅍㅎ',[2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,19,20,21,22,23,24,25,26,27,28,29]))
# --- key tables decoded from the user's own V10 source
src=open('/home/claude/v10/HANGUL3_V10.S').read().replace('\r','\n')
def tab(l):
    out=[];on=False
    for x in src.split('\n'):
        if x.startswith(l+' DFB'): on=True
        elif on and not x.startswith(' DFB'): break
        if on: out+=[int(v,16) for v in re.findall(r'\$([0-9A-F]{2})',x)]
    return out
KCLS,KCOD,SH=tab('KCLS'),tab('KCOD'),tab('SHFTBL')
def jam(ch):
    k=ord(ch)-32; c,v=KCLS[k],KCOD[k]
    return None if c==0 else (c,(CHO[v] if c==1 else JUNG[v-0x20] if c==2 else JONG[v]))
def key390(us):              # US-keyboard character -> jamo tuple or literal
    if us=='<':return '2'
    if us=='>':return '3'
    if us.isupper():
        o=chr(SH[ord(us)-65])
        return jam(o) if o.isupper() else o
    return jam(us) or us
if __name__=='__main__':
    for row in ['`1234567890-=','qwertyuiop[]\\',"asdfghjkl;'",'zxcvbnm,./','~!@#$%^&*()_+','QWERTYUIOP{}|','ASDFGHJKL:"','ZXCVBNM<>?']:
        print('  '.join(f"{c}:{(k if isinstance(k:=key390(c),str) else k[1]+'초중종'[k[0]-1])}" for c in row))
