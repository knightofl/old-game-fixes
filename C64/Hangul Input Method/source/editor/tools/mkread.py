T={'PRINT':0x99,'INPUT#':0x84,'INPUT':0x85,'REM':0x8f,'CHR$':0xc7,'=':0xb2,'+':0xaa,'IF':0x8b,'THEN':0xa7,'GET':0xa1,'OPEN':0x9f,'CLOSE':0xa0,'GOTO':0x89,'GOSUB':0x8d,'RETURN':0x8e,'PEEK':0xc2,'WAIT':0x92,'AND':0xaf,'OR':0xb0,'>':0xb1,'END':0x80}
src=[(10,'REM 에디터로 쓴 글 읽기'),(20,'PRINT CHR$(147)'),(30,'INPUT "파일 이름";F$'),(40,'OPEN 15,8,15'),(50,'OPEN 2,8,2,F$+",S,R"'),(60,'INPUT#15,E,E$'),(70,'IF E=0 THEN 100'),(80,'PRINT "열 수 없습니다: "E$:GOTO 140'),(100,'PRINT'),(110,'GET#2,A$:S=ST'),(120,'PRINT A$;'),(130,'IF PEEK(214)>21 THEN IF A$=" " OR A$=CHR$(13) THEN GOSUB 200'),(135,'IF S=0 THEN 110'),(140,'CLOSE 2:CLOSE 15:END'),(200,'PRINT:PRINT "-- 아무 키나 누르세요 --";'),(210,'WAIT 198,1:GET K$:PRINT CHR$(147);:RETURN')]
o=bytearray();ad=0x801
for n,l in src:
    b=bytearray();i=0;q=rem=False
    while i<len(l):
        if not q and not rem:
            for k in sorted(T,key=len,reverse=True):
                if l.startswith(k,i):b.append(T[k]);i+=len(k);rem=k=='REM';break
            else:b+=l[i].encode('euc-kr');q=l[i]=='"';i+=1
        else:b+=l[i].encode('euc-kr');q^=l[i]=='"';i+=1
    ad+=len(b)+5;o+=bytes([ad&255,ad>>8,n&255,n>>8])+b+b'\0'
open('read.prg','wb').write(b'\x01\x08'+o+b'\0\0')
L='''안녕하세요!

이 글은 에디터에서 완성형으로 저장한 파일입니다. BASIC의 READ 프로그램으로 읽어서 보여 줍니다.

글을 고치려면 에디터에서 F4로 골라 열고, 다시 F5로 저장하세요.
'''
open('letter.txt','wb').write(L.replace('\n','\r\n').encode('euc-kr'))

GUIDE="""한글 에디터와 한글 베이직 주의점

[시작]
VICE 자판은 Positional로 두세요. Symbolic이면 ㅂ, ㅌ과 기호 자리가 어긋납니다.
디스크에서 읽을 때 느리면 워프를 켜고, 글을 쓸 때는 끄세요.

[저장]
저장한 바로 뒤에 VICE를 강제로 끄지 마세요. 마지막 저장이 디스크 파일에 빠질 수 있습니다. 메뉴로 끝내세요.
BASIC에서 읽을 글은 F6으로 완성형을 고른 다음 저장하세요.
BASIC 프로그램은 다른 프로그램을 불러오기 전에 SAVE하세요. LOAD하면 지워집니다.

[한글 베이직]
한글은 따옴표 안이나 REM 뒤에 쓰세요. DATA에서도 따옴표로 묶으세요.
한글 한 글자는 2바이트입니다. LEN은 두 배로 나오고, LEFT$와 MID$는 짝수로 잘라야 합니다.
상용한글 2350자만 입력됩니다. 그 밖의 글자는 에디터의 조합형 문서에서 쓰세요.
GET으로는 한글을 받을 수 없습니다. INPUT을 쓰세요. 쉼표가 있으면 거기서 끊깁니다.
한 줄은 88바이트까지입니다. 한글만 쓰면 44자입니다.

[함께 쓸 수 없는 것]
스프라이트, POKE 1024로 화면에 글자 찍기, $9800-$CFFF를 쓰는 기계어.
그림 문자를 쓰는 프로그램은 PRINT CHR$(142)로 한글을 끄고 CHR$(14)로 다시 켜세요.

[빠져나왔을 때]
RUN/STOP+RESTORE를 누르면 보통 화면이 됩니다. SYS 49152로 다시 켜세요.
"""
open('guide.txt','wb').write(GUIDE.replace('\n','\r\n').encode('euc-kr'))
