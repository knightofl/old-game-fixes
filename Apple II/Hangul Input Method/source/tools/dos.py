import sys
def files(d):
    ts=lambda t,s:d[(t*16+s)*256:(t*16+s)*256+256]
    v=ts(17,0);t,s=v[1],v[2];o={}
    while t:
        c=ts(t,s)
        for i in range(11,256,35):
            e=c[i:i+35]
            if e[0] in(0,255):continue
            n=bytes(b&127 for b in e[3:33]).decode().rstrip();a,b=e[0],e[1];x=b'';sec=[]
            while a:
                l=ts(a,b);sec.append((a,b,'L'))
                for k in range(12,256,2):
                    if l[k] or l[k+1]:x+=ts(l[k],l[k+1]);sec.append((l[k],l[k+1]))
                a,b=l[1],l[2]
            o[n]=(e[2],x,sec)
        t,s=c[1],c[2]
    return o
TK="END FOR NEXT DATA INPUT DEL DIM READ GR TEXT PR# IN# CALL PLOT HLIN VLIN HGR2 HGR HCOLOR= HPLOT DRAW XDRAW HTAB HOME ROT= SCALE= SHLOAD TRACE NOTRACE NORMAL INVERSE FLASH COLOR= POP VTAB HIMEM: LOMEM: ONERR RESUME RECALL STORE SPEED= LET GOTO RUN IF RESTORE & GOSUB RETURN REM STOP ON WAIT LOAD SAVE DEF POKE PRINT CONT LIST CLEAR GET NEW TAB( TO FN SPC( THEN AT NOT STEP + - * / ^ AND OR > = < SGN INT ABS USR FRE SCRN( PDL POS SQR RND LOG EXP COS SIN TAN ATN PEEK LEN STR$ VAL ASC CHR$ LEFT$ RIGHT$ MID$".split()
def bas(x):
    x=x[2:2+x[0]+256*x[1]];p=0
    while p+4<len(x) and (x[p] or x[p+1]):
        n=x[p+2]+256*x[p+3];p+=4;s=''
        while x[p]:s+=' %s '%TK[x[p]-128] if 128<=x[p]<235 else chr(x[p]) if x[p]>=32 else '<%02x>'%x[p];p+=1
        p+=1;print(n,s)
