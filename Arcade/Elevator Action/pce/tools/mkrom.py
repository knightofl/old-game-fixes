#!/usr/bin/env python3
# 뱅크 조각을 이어 붙여 .pce 를 만든다(256KB, 머리 없음)
import sys,os
R=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))+'/build/'
rd=lambda n:open(R+n,'rb').read()
B={}
def put(k,d):
    while d: B[k]=d[:8192].ljust(8192,b'\xff'); d=d[8192:]; k+=1
put(0,rd('b0.bin')); put(1,rd('b1.bin')); put(5,rd('b5.bin')); put(6,rd('b6.bin')); put(7,rd('b7.bin'))
put(8,rd('map.bin')+rd('pal.bin')+rd('tiles_smoke.bin'))
put(9,rd('tiles_game.bin')); put(10,rd('tiles_title.bin')); put(21,rd('comp_game.bin')); put(13,rd('comp_title.bin'))
put(15,rd('ctab_game.bin')); put(16,rd('ctab_title.bin')); put(17,rd('sprites.bin'))
if os.path.exists(R+'b19.bin'): put(19,rd('b19.bin'))
if os.path.exists(R+'b20.bin'): put(20,rd('b20.bin'))
rom=b''.join(B.get(k,b'\xff'*8192) for k in range(32)); open(sys.argv[1],'wb').write(rom); print(sys.argv[1],len(rom))
