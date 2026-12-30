import sys,bot,numpy as np,collections
from bot import play,save
from tamper2 import mk
from shot import render
from tamper3s import sheet
LO=3
import os; MODE=os.environ.get('MODE','')
name=sys.argv[1]; seed=int(sys.argv[2]); docs=sys.argv[3]=='1'; patch=eval(sys.argv[4]) if len(sys.argv)>4 else []
bot.EA=lambda:mk(patch+[(0x7637,LO),(0x763c,LO)])
S=dict(last=0,ims=[],ev=[],cnt=0,rd=0)
def hook(e,f):
    ac=e.b(0x80ac)
    if ac!=S['last']:
        S['ev'].append((f,ac,e.b(0x8237),e.b(0x802c),e.b(0x82f5),e.b(0x82f4))); S['last']=ac
    if ac==8 or ac==9: e.mem[0x802c]=5
    if ac==5:
        if e.b(0x8523)in(5,6): e.mem[0x8521]=LO
        if docs: e.mem[0x8210:0x822f]=8
        # 바닥에 닿으면 왼/오른쪽 끝으로
        S['f']=e.b(0x851a+7)
        if MODE=='miss' and S['f']<=1: e.mem[0x8210+20]=1; e.mem[0x81f1+20]|=2
        if MODE=='trap' and S['f']<=1: e.mem[0x82f5]=0x44
        if e.mem[0x824e]&4 and not S.get('fp'): S['fp']=f; print('FREE PLAY 비트 켜짐 f',f,'85c4',hex(e.b(0x85c4)))
    if e.b(0x8033) or (ac==5 and e.b(0x852c)):
        S['cnt']+=1
        if S['cnt']%14==1 and len(S['ims'])<8: S['ims'].append(('f%d ac6'%f,render(e.mem)))
e=play(seed,int(sys.argv[5]) if len(sys.argv)>5 else 24000,{'dsw3':0xbf},hook=hook)
save(e,name); print(name,S['ev'][:40],'round',e.b(0x8237),'score',e.mem[0x834d:0x8350][::-1].tobytes().hex(),'pc',hex(e.l.ea_step1()))
cnt=sum(1 for a in list(range(0x9a3,0xebe)) if e.ex[a]); print('09a3-0ebe executed',cnt)
if S['ims']: sheet(S['ims'],'t_%s.png'%name)
