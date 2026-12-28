from fuzz import *
def msg(s): 
    a=s.m.r[L['msg']]|s.m.r[L['msg']+1]<<8
    return {v:k for k,v in L.items() if k[:2]in('s_','q_')}.get(a) if a>255 else None
def name(s,n):
    for _ in range(16): s.press('DEL')
    for c in n: s.press('-' if c=='-' else c)
    s.press('RET')
sam=open('sample.txt','rb').read()
d={b'SAMPLE':sam}; s=C64(d); s.idle(); s.press('SP')
s.press('F3'); name(s,'nope'); print('missing:',msg(s),s.m.r[L['err']])
s.press('F3'); name(s,'sample'); print('load:',msg(s)); a,b=s.text(); assert (a+b).replace(b'\r',b'\r\n')==sam
s.press('F5'); name(s,'copy'); print('save:',msg(s));print({k:(len(v),v[-9:]) for k,v in d.items()},len(sam)); assert d[b'COPY']==sam and len(d)==2
for c in 'mfs': s.us(c)
s.press('F5'); s.press('RET'); print('ask:',msg(s)); s.press('n'); print(msg(s)); assert d[b'COPY']==sam
s.press('F5'); s.press('RET'); s.press('y'); print('over:',msg(s)); assert d[b'COPY']=='한'.encode('johab')+sam and len(d)==2; print(d[b'COPY'].decode('johab')[:14])
s.us('a'); s.full=20; s.press('F5'); s.press('RET'); s.press('y'); print('full:',msg(s),s.m.r[L['err']],sorted(d)); assert d[b'COPY']=='한'.encode('johab')+sam and s.m.r[L['dirty']]
s.full=False; s.drive=False; s.press('F5'); s.press('RET'); print('nodrive:',msg(s)); s.drive=True
# LF-only, broken pairs, control bytes, oversize
d[b'LF']='가\n나\n'.encode('johab')+b'\x88\x0dx\x00\x7f\ty\x88'
s.press('F3'); s.press('y'); name(s,'lf'); print(msg(s),s.text())
big=('가나다라마바사 abc 0123456789 값없는 문장입니다.\r\n'*900).encode('johab'); d[b'BIG']=big
s.press('F3'); name(s,'big'); a,b=s.text(); print('big:',msg(s),len(big),len(a+b),'name',s.m.r[L['fname']]); (a+b).decode('johab')
s.press('a'); print('type when full:',msg(s))
d[b'MID']=big[:46*400]; s.press('F3'); 
if msg(s)=='q_lose': s.press('y')
name(s,'mid'); print(msg(s))
def t(l,k,m=()):
    s.held=set(m);s.frame();c=s.c.processorCycles; s.held.add(k if isinstance(k,int) else K.index(k)); s.frame();s.held=set(); s.idle(); print(l,'%.2fs'%((s.c.processorCycles-c)/1e6))
t('type at top','k');t('down','CD');t('end of doc','HM',(61,15));t('type at end','k');t('return(scroll)','RET');t('pgup','CD',(61,15));t('font redraw','F7');t('top','HM',(61,))
print('free',L['TXTEND']-L['TEXT'])
