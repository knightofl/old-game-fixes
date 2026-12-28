from real import *
import copy
A=C64(False);B=C64(True)
def cmp(tag,keys,show=False):
    if isinstance(keys,str): keys=keys.replace('\n','\r').encode('latin1')
    a=copy.deepcopy(A);b=copy.deepcopy(B); ra=a.key(keys);rb=b.key(keys)
    (sa,ca),(sb,cb)=a.screen(),b.screen()
    # drop the plain cursor blink
    y,x=ca; 
    if sa[y][x]!=sb[y][x] and sa[y][x]^128==sb[y][x]: sa[y][x]^=128
    ok=sa==sb and ca==cb and ra==rb
    print('ok  ' if ok else 'DIFF',tag,'' if ok else (ca,cb,ra,rb),flush=True)
    if not ok or show: print('--- plain');print(a.text());print('--- hangul');print(b.text())
if __name__=='__main__':
    T={
 'direct':'PRINT 1+2\nPRINT "HELLO"\nPRINT 1/3,2,3,"AB",5\n',
 'errors':'FOO\nGOTO 99\nPRINT 1/0\nPRINT "A"+1\nNEXT\n',
 'tab':'10 PRINT TAB(5)"A"TAB(20)"B"SPC(3)"C"POS(0)\n20 PRINT "ABC",:PRINT "D"\n30 PRINT TAB(45)"X"\nRUN\nLIST\n',
 'loop':'10 FOR I=1 TO 40\n20 PRINT I;SIN(I)\n30 NEXT\nRUN\n',
 'long line':'10 PRINT "'+'ABCDEFGHIJ'*6+'"\nLIST\nRUN\n',
 '80 cols':'10 REM'+'X'*74+'\nLIST\n',
 '81+':'10 REM'+'X'*90+'\nLIST\n',
 'input':'10 INPUT "NAME";N$:INPUT A,B:PRINT N$;A*B\nRUN\nBOB\n3,4\nRUN\nX,Y\n1\n2\nLIST\n',
 'input redo':'10 INPUT A:PRINT A\nRUN\nABC\n12\n',
 'input empty':'10 A$="OLD":INPUT A$:PRINT A$\nRUN\n\n',
 'edit':'10 PRINT "ONE"\n20 PRINT "TWO"\n\x91\x91\x1d\x1d\x1d\x1d\x1d\x1d\x1d\x1d\x1d\x1dSIX\nLIST\n',
 'ins/del':'10 PRINT "ABCDEF"\n\x91'+'\x1d'*12+'\x94\x94\x94XYZ\nLIST\n\x91\x91\x91'+'\x1d'*14+'\x14\x14\nLIST\n',
 'ins wrap':'10 REM'+'A'*33+'\n20 REM\n\x91\x91'+'\x1d'*8+'\x94\x94\x94BBB\nLIST\n',
 'del wrap':'10 REM'+'A'*50+'\n\x91\x91'+'\x1d'*8+'\x14\x14\x14\nLIST\n',
 'del at 0':'ABC\n\x91\x91\x91\x14\x14Z',
 'quote ctl':'10 PRINT "\x93\x11\x1d\x12A\x92\x1c"\nLIST\n',
 'quote ins':'10 PRINT ""\x9d\x94\x94\x94\x11\x11A\nLIST\n',
 'home':'\x13\x11\x11PRINT 5\n',
 'rvs':'\x12ABC\x92DEF\nPRINT CHR$(18)"REV"CHR$(146)"NORM"\n',
 'all chr$':'10 FOR I=32 TO 255:IF I>127 AND I<160 THEN 30\n20 PRINT CHR$(I);\n30 NEXT\nPRINT CHR$(142)\nRUN\n',
 'ctl in quotes':'10 FOR I=1 TO 31:IF I=13 OR I=20 THEN 30\n20 PRINT CHR$(34)CHR$(I);CHR$(34);\n30 NEXT\n40 FOR I=128 TO 159:IF I=141 THEN 60\n50 PRINT CHR$(34)CHR$(I);CHR$(34);\n60 NEXT\nRUN\n',
 'ctl plain':'10 PRINT "A";:FOR I=1 TO 31:IF I=19 THEN 30\n20 PRINT CHR$(I)"B";\n30 NEXT\n40 FOR I=128 TO 159:IF I=147 THEN 60\n50 PRINT CHR$(I)"C";\n60 NEXT\nRUN\n',
 'scroll link':''.join('%d REM %s\n'%(i,'Q'*(i%3*30)) for i in range(10,28))+'LIST\n',
 'type at bottom':'\n'*24+'PRINT "'+'W'*60+'"\n',
 'type 85 bottom':'\n'*24+'REM'+'W'*85+'\n',
 'insert line mid':'AAA\nBBB\nCCC\n\x13'+'REM'+'Z'*45+'\n',
 'poke cursor':'POKE 214,10:POKE 211,5:PRINT "X"\nPOKE 214,10:PRINT:POKE 211,5:PRINT "Y"\nPOKE 214,12:POKE 211,7:SYS 58732:PRINT "Z"\n',
 'get':'10 GET A$:IF A$="" THEN 10\n20 PRINT A$;:IF A$<>"Q" THEN 10\nRUN\nHELLO\x11\x1dQ',
 'string too long':'10 A$="'+'1234567890'*9+'"\n',
 'stop/cont':'10 PRINT "A":STOP:PRINT "B"\nRUN\nCONT\n',
 'colon lines':'PRINT "A":PRINT "B":?"C"\n',
 'abbrev':'10 pO53280,1:?"X"\nLIST\n'.replace('pO','P\xcf'),
 'data':'10 DATA 1,TWO," THREE "\n20 READ A,B$,C$:PRINT A;B$;C$;"!"\nRUN\n',
 'fkeys':'\x85\x86\x87A\n',
 'shift ret':'PRINT 5\x8dPRINT 6\n',
 'csr wrap':'\x9d\x9dA'+'\x1d'*45+'B\x9d\x9d\x9dC\n',
 'plot':'10 POKE 781,8:POKE 782,12:POKE 783,0:SYS 65520:PRINT "P"\nRUN\n',
 'st':'PRINT ST;TI$>"";LEN("AB")\n',
 'screen dev':'10 OPEN 1,3:PRINT#1,"HI":CLOSE 1\nRUN\n',
 'kbd dev':'10 OPEN 1,0:INPUT#1,A$:PRINT:PRINT A$:CLOSE 1\nRUN\nWORD\n',
 'read screen':'10 PRINT CHR$(19)"TEXT":PRINT CHR$(19);:OPEN 1,3:INPUT#1,A$:CLOSE 1:PRINT:PRINT "<"A$">"\nRUN\n',
 'cmd':'10 OPEN 3,3:CMD 3:LIST\nRUN\n',
 'new':'10 X\nNEW\nLIST\n',
 'comma cols':'PRINT 1,2,3,4,5,6\nPRINT "ABCDEFGHIJK","B"\n',
 'crsr at edge':'10 PRINT "'+'A'*28+'"\nRUN\nPRINT "'+'B'*40+'"\nPRINT "'+'B'*80+'"\nPRINT 1\n'}
    w=sys.argv[1:]
    for k,v in T.items():
        if not w or k in w: cmp(k,v)
