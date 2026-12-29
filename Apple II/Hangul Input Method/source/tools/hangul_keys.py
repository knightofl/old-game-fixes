"""Hangul text -> key strokes of the 390 and the 2-set keyboard (Ctrl codes included)."""
UC='ㄱㄲㄴㄷㄸㄹㅁㅂㅃㅅㅆㅇㅈㅉㅊㅋㅌㅍㅎ';UV='ㅏㅐㅑㅒㅓㅔㅕㅖㅗㅘㅙㅚㅛㅜㅝㅞㅟㅠㅡㅢㅣ';UT=['']+list('ㄱㄲㄳㄴㄵㄶㄷㄹㄺㄻㄼㄽㄾㄿㅀㅁㅂㅄㅅㅆㅇㅈㅊㅋㅌㅍㅎ')
D={'ㄲ':'ㄱㄱ','ㄸ':'ㄷㄷ','ㅃ':'ㅂㅂ','ㅆ':'ㅅㅅ','ㅉ':'ㅈㅈ'}
VV=dict(x.split("=") for x in "ㅘ=ㅗㅏ ㅙ=ㅗㅐ ㅚ=ㅗㅣ ㅝ=ㅜㅓ ㅞ=ㅜㅔ ㅟ=ㅜㅣ ㅢ=ㅡㅣ".split())
TT=dict(x.split("=") for x in "ㄳ=ㄱㅅ ㄵ=ㄴㅈ ㄶ=ㄴㅎ ㄺ=ㄹㄱ ㄻ=ㄹㅁ ㄼ=ㄹㅂ ㄽ=ㄹㅅ ㄾ=ㄹㅌ ㄿ=ㄹㅍ ㅀ=ㄹㅎ ㅄ=ㅂㅅ".split())
C3=dict(zip('ㄱㄴㄷㄹㅁㅂㅅㅇㅈㅊㅋㅌㅍㅎ',"khuyi;njlo0'pm"))
V3=dict(zip('ㅏㅐㅑㅒㅓㅔㅕㅖㅗㅛㅜㅠㅡㅣㅢ','fr6Rtce7v4b5gd8'))
T3=dict(zip('ㄱㄲㄴㄶㄷㄹㄺㄻㅀㅁㅂㅄㅅㅆㅇㅈㅊㅋㅌㅍㅎ','xFsSAwDCVz3Xq2a!ZEWQ1'))
N3={**dict(zip('0123456789','NM<>JKLUIO'))};S3={'/':'G',"'":'H','!':'B',';':'T'}
K2=dict(zip('ㅂㅈㄷㄱㅅㅛㅕㅑㅐㅔㅁㄴㅇㄹㅎㅗㅓㅏㅣㅋㅌㅊㅍㅠㅜㅡ','qwertyuiopasdfghjklzxcvbnm'))
K2.update(zip('ㅃㅉㄸㄲㅆㅒㅖ','QWERTOP'))
def split(ch):
    i=ord(ch)-0xac00;return UC[i//588],UV[i//28%21],UT[i%28]
def k390(s):
    o=''
    for ch in s:
        if '가'<=ch<='힣':
            c,v,t=split(ch);o+=''.join(C3[x] for x in D.get(c,c))
            o+=(('/' if v[0] in'ㅘㅙㅚ' else '9')+V3[VV[v][1]] if v in VV and v!='ㅢ' else V3[v])
            o+=''.join(T3[x] for x in ([t] if t in T3 else TT.get(t,t)))
        elif ch in N3:o+=N3[ch]
        elif ch in S3:o+=S3[ch]
        else:
            assert not ch.isalpha(),ch;o+=ch
    return o
def k2(s):
    o=''
    for ch in s:
        if '가'<=ch<='힣':
            c,v,t=split(ch);o+=K2[c]+''.join(K2[x] for x in VV.get(v,v))+''.join(K2[x] for x in TT.get(t,t))
        else:o+=ch
    return o
