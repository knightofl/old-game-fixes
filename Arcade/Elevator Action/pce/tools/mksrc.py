#!/usr/bin/env python3
# 배포용 소스 만들기: 변환 결과(build/main.pkl, build/snd.pkl)와 손으로 쓴 부분을 읽기 좋은 ca65 소스로 펼친다.
#   - 명령 묶음마다 하는 일을 식으로 풀어 적고, 아케이드 소스의 한글 설명과 아케이드 주소를 함께 적는다.
#   - 주석 속의 Z80 레지스터와 주소는 PC엔진 쪽 이름과 주소로 바꾼다.
import sys,os,re,pickle,collections,shutil
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import z2h
from z2h import num
R=os.path.dirname(os.path.dirname(os.path.abspath(__file__))); SRC=os.environ['EA_SRC']
OUT=sys.argv[1] if len(sys.argv)>1 else R+'/dist'
FILES=[('적의 행동을 조작','game/01_ai_buttons.s'),('세로 스크롤과','game/02_scroll_map.s'),('화면 주사 때 하는','game/03_vblank_copy.s'),('적의 행동 고르기','game/04_ai_choose.s'),('총알의 충돌','game/05_bullet_hit.s'),
('스테이지 끝','game/06_stage_end.s'),('적 네 명','game/07_enemies.s'),('도주 차와','game/08_getaway_car.s'),('엘리베이터 전체','game/09_elevators.s'),('동전과 크레딧','game/10_coin_irq.s'),('문','game/11_doors.s'),('스프라이트','game/12_sprite_sort.s'),
('벽 표','game/13_wall_table.s'),('적 AI: 주인공을','game/14_ai_alert.s'),('난수와','game/15_math.s'),('화면 준비와','game/16_screen_setup.s'),('스테이지 준비','game/17_stage_setup.s'),('동전 넣기','game/18_coin_screen.s'),('스테이지 변수','game/19_stage_vars.s'),
('시작 버튼','game/20_start.s'),('인물 준비','game/21_actor_init.s'),('조작 읽기','game/22_input_demo.s'),('발차기와 전등','game/23_lamps.s'),('리셋 처리','game/24_boot.s'),('게임 한 판','game/25_game_flow.s'),('엘리베이터에 탄','game/26_ride_fall.s'),
('쓰러지는','game/27_dying.s'),('문으로','game/28_door_walk.s'),('에스컬레이터 타기','game/34_escalator_ride.s'),('에스컬레이터','game/29_escalator.s'),('발차기','game/30_kick.s'),('인물의 동작','game/31_actor_motion.s'),('엘리베이터 손잡이','game/32_elev_handle.s'),('복도의 벽','game/33_walls_shafts.s'),
('총알','game/35_bullets.s'),('옥상 침투','game/36_intro_scene.s'),('총구의','game/37_muzzle.s'),('적 AI: 순찰','game/38_ai_patrol.s'),('화면 메모리','game/39_screen_addr.s'),('점수','game/40_score.s'),('적의 수와','game/41_difficulty.s'),('순찰하는','game/42_ai_target.s'),
('엘리베이터의 움직임','game/43_elev_motion.s'),('인물 스프라이트','game/44_actor_sprites.s'),('소리: 본체가','game/45_music.s'),('제목 화면','game/46_title.s'),('한 틱','game/47_tick.s'),('스테이지의 반복','game/48_stage_loop.s'),('안내 글자','game/49_messages.s')]
def fname(t):
    t=t.strip('; ').strip()
    for k,f in FILES:
        if t==k or t.startswith(k+' ') or t.startswith(k+':') or t.startswith(k): 
            if k in('문','스프라이트','총알','점수','벽 표','발차기','에스컬레이터') and t!=k: continue
            return f
    raise Exception('파일 이름 없음: '+t)
# ---- 주석 고치기 ----
# 포팅에서 달라져 그대로 옮기면 틀리는 설명들. None 은 지운다
NOTE='[달라진 곳] '
FIXC=[(a,b) for a,b in [
('행동 번호별 점프 표(JP 명령 8개)','행동 번호별 점프 표(jmp 명령 8개)'),('AI 점프 표(JP 명령 6개)','AI 점프 표(jmp 명령 6개)'),('화면 상태별 점프 표(JP 명령 10개)','화면 상태별 점프 표(jmp 명령 10개)'),
('지도는 그림 롬 5F80h 부터 층마다','지도는 8번 뱅크에(아케이드에서는 그림 롬 안에) 층마다'),
('다섯 바이트가 NOP 로 지워져 있다. 개발 중의 코드를 지운 자리로 보인다(추측)',''),
('NOP 13바이트. 개발 중에 있던 조건 하나를 지운 자리로 보인다(추측)',None),
('숨은 글자로 가는 발판을 램에 만든다',None),
('LD (IX+0Ch),A (77h) 를 LD A,(IX+0Ch) (7Eh) 로 잘못 쓴 한 글자 실수다.','원본에서 저장 명령(77h)을 읽기 명령(7Eh)으로 잘못 쓴 실수다. 아케이드와 똑같이 보이도록 고치지 않았다.'),
('[버그] 적은 뛰지 못하게 하려던 검사가 듣지 않는다. OR A (B7h) 를 XOR A (AFh) 로 잘못 써서','[버그] 적은 뛰지 못하게 하려던 검사가 듣지 않는다. 원본이 인물 번호를 봐야 할 자리에서 A 를 0 으로 만들어서'),
('늘 0 이 되므로 RET NZ 는 절대로 돌아가지 않는다.','검사가 늘 통과한다.'),
('[버그] OR A 여야 한다. 이러면 A 가 늘 0','[버그] 여기서 A 를 그대로 봐야 한다. 이러면 A 가 늘 0'),
('이 RET (C9h) 도 아래 대조표의 첫 글자로 쓰인다',''),
('탄 사람의 명령을 통로별 조종값에 옮긴다. 보호칩의 램 코드도 한 바이트씩 받는다','탄 사람의 명령을 통로별 조종값에 옮긴다'),
('스테이지가 진행되는 동안 보호칩에서 매연 코드 37바이트를 몰래 받아 온다',NOTE+'아케이드는 여기서 보호칩의 매연 코드 37바이트를 받아 왔다. 그 코드는 이제 롬에 있다'),
('매번 하는 일: 동전, 틸트, 워치독, 검사합, 소리, 보호칩','매번 하는 일: 동전, 틸트, 소리'),
('롬 검사합 한 바이트와 소리 칩 출력','배경음악 레지스터를 소리 처리로'),
('심장박동: 정해진 규칙으로 바뀌는 값을 매번 보호칩에 보낸다',NOTE+'아케이드는 여기서 정해진 규칙으로 바뀌는 값을 보호칩에 보냈다. 보호칩이 없으므로 뺐다'),
('저작권 글자가 바뀐 롬이면 스테이지 시간을','='+NOTE+'아케이드는 여기서 저작권 글자를 확인해, 바뀐 롬이면 스테이지 시간을 엉뚱하게 만들었다. 그 검사는 뺐다'),('롬 검사에 걸렸는지 본다','='+NOTE+'아케이드는 여기서 롬 검사 결과를 보았다. 그 검사는 뺐다'),('부터 거꾸로 다섯 글자를 더한다',None),
('발사. [보호 장치 3] 여기서 롬 검사합을 16바이트씩 몰래 계산한다','발사'),
('총알이 한 발 나갈 때마다 16바이트.','='+NOTE+'아케이드는 총알이 한 발 나갈 때마다 롬 검사합을 16바이트씩 몰래 계산했다. 여기서는 뺐다.'),
('롬을 고친 사람은 한참 뒤에야 이상을 알게 된다.',None),
('4603h 에서 뛰어온다. 표의 한가운데라서 디스어셈블러가 자료로 보고 지나치기 쉽다.','아케이드에서는 인물 그림표의 빈칸 속에 숨어 있었다(6352h). 여기서는 표 앞으로 꺼냈다.'),
('[보호 장치 2] 검사합을 한 바이트 더한 다음, 바뀐 소리 칩 레지스터를 내보낸다','바뀐 소리 칩 레지스터를 내보낸다'),
('화면 주사 한 번에 한 바이트씩','='+NOTE+'아케이드는 이때 롬 검사합도 한 바이트씩 더했다. 검사합은 뺐고, 레지스터는 섞기(sound/mixer.s)가 구조체에서 바로 읽는다.'),
('다음 틱까지 기다린다. 기다리는 동안 보호칩의 램 코드를 한 바이트씩 받는다','다음 틱까지 기다린다'),
('제목 화면에서 기다리는 동안 보호칩이 진짜인지 확인한다',NOTE+'제목 화면에서 기다린다. 아케이드는 이때 보호칩이 진짜인지 확인했다'),
('난수로 고른 8개 가운데 하나를 보호칩에 물어 본체의 값과 견준다.',None),('꺼내 뛰어 버리므로 프로그램이 멈춘다.',None),
('죽었을 때. [보호 장치] 저작권 글자를 여기서 확인한다','죽었을 때. '+NOTE+'아케이드는 여기서 제목 화면의 저작권 글자가 바뀌지 않았는지 확인했다. 그 검사는 뺐다'),
('0F94h + 39h',None),
('예외가 하나 있다. 0층 줄의 끝 다섯 바이트(171E~1722)는 저작권 글자 TAITO 의 정답이다.','예외가 하나 있다. 0층 줄의 끝 다섯 바이트는 아케이드가 저작권 글자 TAITO 를 확인할 때 쓰던 정답이다.'),
('저작권 글자의 정답(T A I T O 의 타일 번호 + 53h)을 벽 표의 빈자리에 숨겨 두었다','저작권 글자의 정답(T A I T O 의 타일 번호 + 53h). 여기서는 읽지 않지만 표의 줄 길이를 지키려고 남긴다'),
('NMI 를 다시 허락한다','명령 하나를 마쳤다'),('남은 4바이트. FD 7E 00 C9','='+NOTE+'간격을 맞추는 4바이트. 아케이드의 쓰이지 않는 코드 조각인데, 인물 그림표 넷이 128바이트 간격으로 붙어 있어야 해서 지우지 않았다'),('남은 4바이트. DD 7E 03 D8','='+NOTE+'간격을 맞추는 4바이트(위와 같다)'),('FC, FD = 부딪혀 터지는 중','$FC, $FD = 부딪혀 터지는 중'),
]]
def fixc(t):
    for a,b in FIXC:
        if a in t:
            if b is None: return None
            if b[:1]=='=': return b[1:]     # 줄 전체를 바꾼다
            t=t.replace('[보호 장치] '+a,b).replace(a,b)
    return t
class Conv:
    def __init__(s,main):
        s.main=main; it,equs,eqc=z2h.parse(SRC+('/elevator_main.asm' if main else '/elevator_sound.asm'))
        s.code={}; s.orig={}
        for i in it:
            for l in i.labels:
                s.orig[l]=i.addr
                if i.addr is not None and not re.match(r'L_[0-9A-F]{4}$',l): s.code.setdefault(i.addr,l)
        s.equs=equs; s.hw={}
        for k,v in equs.items():
            n=num(v)
            if n is not None and n>=(0xd400 if main else 0x4800): s.hw.setdefault(n,k)
        s.lab=set(s.orig); s.un=collections.Counter()
    def reloc(s,v):
        if s.main:
            if 0x8000<=v<0x8800: return v-0x8000+0x3800
            if 0xc000<=v<0xd400: return v-0xc000+0x2000
        elif 0x4000<=v<0x4800: return v-0x4000+0x2200
        return None
    def text2(s,t): return re.sub(r'(?<![A-Za-z0-9_$])([0-9A-F]{4})h(?![A-Za-z0-9_])',lambda m:'$'+m[1],t)
    def hexa(s,m):
        t=m[1]; v=int(t,16)
        if len(t.lstrip('0'))<=3 and not (len(t)==4 and t[0]=='0' and v>0x3f and t[1]!='0' ): return '$%0*X'%(2 if v<256 else 3,v)
        r=s.reloc(v)
        if r is not None: return '$%04X'%r
        if v in s.code: return s.code[v]
        if v in s.hw: return s.hw[v]
        s.un[t]+=1; return '아케이드 %04X'%v
    def text(s,t):
        t=fixc(t)
        if t is None: return ''
        t=re.sub(r'(?<![A-Za-z0-9_$])([0-9][0-9A-Fa-f]*)h(?![A-Za-z0-9_])',s.hexa,t)
        t=re.sub(r'(?<![A-Za-z0-9_$])([0-9A-F]{4})h(?![A-Za-z0-9_])',s.hexa,t)
        t=re.sub(r'(?<![A-Za-z0-9_$])([A-F][0-9A-F])h(?![A-Za-z0-9_])',r'$\1',t)
        t=re.sub(r"(?<![A-Za-z0-9_$])(HL|DE|BC|IX|IY)(?![A-Za-z0-9_])",r'z\1',t)
        t=re.sub(r"(?<![A-Za-z0-9_$]레지스터 )(?<![A-Za-z0-9_$])([BCDEH])(?<!필요 없는 E)(?<!번째 글자 E)(?=( (는|은|가|이|를|을|에|의|로|만큼|바이트|= )|층|번|\)|/| 를|\+| x |~|, H))",r'z\1',t)
        t=t.replace('판본 zB','판본 B').replace('NZ','0 이 아닌 상태')
        return t
def sym(o):
    return re.sub(r'(?<![A-Za-z0-9_$])0*([0-9][0-9a-f]*)h',lambda m:('%d'%int(m[1],16) if int(m[1],16)<10 else '$%02X'%int(m[1],16)),o)
def P(r): return 'z'+r.upper()
class Desc:     # 명령 하나를 식으로 풀어 적는다
    def __init__(s,c): s.c=c; s.last=''
    def val(s,o):
        if o in('hl','de','bc','ix','iy','b','c','d','e','h','l'): return P(o)
        if o=='a': return 'A'
        m=re.fullmatch(r'\((hl|de|bc|ix|iy)\)',o)
        if m: return '[%s]'%P(m[1])
        m=re.fullmatch(r'\((i[xy])\+(.*)\)',o)
        if m: return '%s[%s]'%(P(m[1]),sym(m[2]))
        m=re.fullmatch(r'\((.*)\)',o)
        if m: return sym(m[1])
        if re.fullmatch(r'\d+',o): return o
        return sym(o)
    def w(s,o):  # 16비트 값
        if o in z2h.PAIR: return P(o)
        if o.startswith('('): return s.val(o)
        n=num(o)
        if n is not None:
            r=s.c.reloc(n); return '$%04X'%r if r is not None else ('$%04X'%n if n>255 else str(n) if n<10 else '$%02X'%n)
        b=re.match(r'[A-Za-z_]\w*',o)
        if b and (b[0] in s.c.lab or (num(s.c.equs.get(b[0],'x')) or 0)>=0x4000): return '&'+sym(o)
        return sym(o)
    def cc(s,c):
        k=s.last
        T={'c':'캐리가 서면','nc':'캐리가 없으면','z':'0 이면','nz':'0 이 아니면','m':'음수면','p':'음수가 아니면'}
        if k in('cp','sub'): T.update(c='작으면',nc='크거나 같으면')
        if k=='cp': T.update(z='같으면',nz='다르면',m='뺀 값이 음수면',p='뺀 값이 음수가 아니면')
        if k=='bit': T.update(z='꺼져 있으면',nz='켜져 있으면')
        if k in('add','adc','add16'): T.update(c='넘치면',nc='넘치지 않으면')
        if k in('sbc','sbc16'): T.update(c='모자라면',nc='모자라지 않으면')
        if k=='shift': T.update(c='밀려난 비트가 1 이면',nc='밀려난 비트가 0 이면')
        return T.get(c,c)
    def __call__(s,i):
        op,a,b=i['op'],i['a1'],i['a2']; v=s.val; FL={'add','adc','sub','sbc','and','or','xor','cp','inc','dec','bit','neg','rla','rra','rlca','rrca','sla','srl','sra','rl','rr','rlc','rrc','scf','ccf'}
        r=s.do(op,a,b,v)
        if op in FL:
            if op=='add': s.last='add16' if a in z2h.PAIR else 'add'
            elif op=='sbc' and a in z2h.PAIR: s.last='sbc16'
            elif op in('inc','dec') and a in z2h.PAIR: pass
            elif op in('inc','dec'): s.last='inc'
            elif op in('rla','rra','rlca','rrca','sla','srl','sra','rl','rr','rlc','rrc'): s.last='shift'
            else: s.last=op
        elif op in('call','pop','ldir','exx') : s.last=''
        return r
    def do(s,op,a,b,v):
        if op=='ld':
            if a in z2h.PAIR: return '%s = %s'%(P(a),s.w(b))
            if b in z2h.PAIR: return '%s = %s'%(v(a),P(b))
            return '%s = %s'%(v(a),v(b))
        if op in('add','adc','sub','sbc'):
            if b is None: a,b='a',a
            if a==b and op=='add': return '%s x= 2'%(P(a) if a!='a' else 'A')
            if a==b and op=='sub': return 'A = 0'
            x=(s.w(b) if a in z2h.PAIR else v(b)); return '%s %s= %s%s'%(P(a) if a!='a' else 'A','+' if op[0]=='a' else '-',x,{'adc':' + 캐리','sbc':' + 빌림'}.get(op,''))
        if op in('and','or','xor'):
            x=b if b else a
            if x=='a': return 'A = 0' if op=='xor' else 'A 가 0 인가'
            return 'A %s= %s'%({'and':'&','or':'|','xor':'^'}[op],v(x))
        if op=='cp': x=b or a; return 'A 와 %s 견주기'%v(x)
        if op in('inc','dec'): return '%s%s'%(v(a) if a not in z2h.PAIR else P(a),'++' if op=='inc' else '--')
        S={'sla':'%s <<= 1','srl':'%s >>= 1','sra':'%s >>= 1 (부호 지킴)','rl':'%s 왼쪽으로 돌리기(캐리 거쳐)','rr':'%s 오른쪽으로 돌리기(캐리 거쳐)','rlc':'%s 왼쪽으로 돌리기','rrc':'%s 오른쪽으로 돌리기'}
        if op in S: return S[op]%v(a)
        S={'rla':'A 왼쪽으로 돌리기(캐리 거쳐)','rra':'A 오른쪽으로 돌리기(캐리 거쳐)','rlca':'A 왼쪽으로 돌리기','rrca':'A 오른쪽으로 돌리기','neg':'A = -A','cpl':'A = 비트 뒤집은 A','scf':'캐리 = 1','ccf':'캐리 뒤집기','ei':'인터럽트를 받는다','di':'인터럽트를 막는다','exx':'zBC, zDE, zHL 을 뒷면 벌과 맞바꾼다','ldir':'[zHL] 에서 [zDE] 로 zBC 바이트 옮기기','lddr':'[zHL] 에서 [zDE] 로 zBC 바이트, 뒤에서부터 옮기기','ldi':'[zHL] 에서 [zDE] 로 옮기기'}
        if op in S: return S[op]
        if op=='bit': return '%s 의 비트%s 보기'%(v(b),a)
        if op=='set': return '%s 의 비트%s 켜기'%(v(b),a)
        if op=='res': return '%s 의 비트%s 끄기'%(v(b),a)
        n=lambda x:'A 와 플래그' if x=='af' else P(x)
        if op=='push': return n(a)+' 를 스택에 맡긴다'
        if op=='pop': return n(a)+' 를 스택에서 되찾는다'
        if op=='ex': return {'de':'zDE 와 zHL 맞바꾸기','af':'A 를 뒷면의 A 와 맞바꾸기'}[a]
        if op in('jp','jr','call'):
            t=b if b else a; c=a if b else None
            if t in('(hl)','(ix)','(iy)'): return P(t[1:-1])+' 가 가리키는 곳으로'
            t=t[2:] if t.startswith('F_') else t
            return (s.cc(c)+' ' if c else '')+t+(' 부르기' if op=='call' else ' 로')
        if op=='ret': return (s.cc(a)+' ' if a else '')+'돌아간다'
        if op=='djnz': return 'zB-- 하고 0 이 아니면 %s 로'%(a[2:] if a.startswith('F_') else a)
        return ''
# ---- 펼치기 ----
FLIP=re.compile(r'bcc @(i\d+)$')
def asmfix(t):
    t=re.sub(r'\(z([LEC])\)',lambda m:{'L':'(zHL)','E':'(zDE)','C':'(zBC)'}[m[1]],t)
    t=re.sub(r'\(z([LEC])\),y',lambda m:{'L':'(zHL),y','E':'(zDE),y','C':'(zBC),y'}[m[1]],t)
    t=t.replace('$2000+zL','$2000+zHL')
    return re.sub(r'\$([0-9A-F])(?![0-9A-F])',r'$0\1',t)
def render(D,C,far):
    out=D['out']; d=Desc(C); used=collections.Counter()
    for k,t,i in out:
        if k in'IRN':
            for w in re.findall(r'[A-Za-z_]\w*',t): used[w]+=1
    L=[]; add=L.append; n=0; pending=[]
    def cm(i,extra=''):
        if i is None: return ''
        if i['kind']=='d': x=C.text(i['cmt'] or ''); return ('%04X  '%i['addr'] if i['addr'] is not None else '')+x
        if i['op']=='nop': return ''
        q=d(i) if i['kind']=='z' else ''
        x=C.text(i['cmt'] or '')
        if x and i['op'] in('call','jp','jr') and x==q: x=''
        return ('%04X  '%i['addr'] if i['addr'] is not None else '      ')+q+('. '+x if x and q else x)
    nat=None; lastaddr=None
    while n<len(out):
        k,t,i=out[n]
        m=FLIP.match(t) if k=='I' else None
        if m and [x[1] for x in out[n+1:n+6]]==['clc','bra @%sb'%m[1],'@%s:'%m[1],'sec','@%sb:'%m[1]]:
            c=cm(i) if i and i['first'] else ''
            add('        %-32s; %s'%('flipc',c if c else '캐리의 뜻을 아케이드와 맞춘다(빼기 뒤에는 서로 반대다)')); n+=6; continue
        if k=='S': add('\n.segment "%s"'%t)
        elif k=='C':
            if set(t)-set(';-= ') and fixc(t.strip('; ')) is None: n+=1; continue
            add(re.sub(r'^(\s*;)\s?(.*)$',lambda m:m[1]+(' ' if m[2] and m[2][0] not in '=-' else '')+C.text(m[2]),t) if set(t)-set(';-= ') else t)
        elif k=='B': add('')
        elif k=='L':
            # 뒤에 오는 첫 명령의 주소
            ad=C.orig.get(t)
            nx=next((x[2]['addr'] for x in out[n:] if x[2] and x[2]['addr'] is not None),None)
            if ad is not None and nx!=ad and used[t]==0 and t not in KEEP and t not in HOLD: n+=1; continue      # 뺀 코드의 이름표
            if t.startswith('T_') and used[t]==0: n+=1; continue
            d.last=''
            if t in far or t in KEEP: add('.export '+t)
            if t.startswith(('L_','T_')) or ad is None: add(t+':')
            else: add('%-40s; [아케이드 %04X]'%(t+':',ad))
        elif k=='T': add(t)
        elif k=='R':
            if i and i['first']: add('        ; [PC엔진] 아케이드 %s 자리를 새로 썼다'%i['raw'] if i['raw'] else '        ; [PC엔진] 화면이나 소리 처리에 알리려고 끼운 코드')
            add(asmfix(C.text(t) if ';' in t and False else t))
        elif k=='N':
            c=cm(i); 
            if c: add('        %-32s; %s'%('',c+(' (앞의 결과로 이미 안다)' if i and i['op'] in('or','and','cp') else '')))
        elif k=='I':
            t=re.sub(r' ;#\d+$','',t); c=cm(i) if i and i['first'] else ''
            add(('        %-32s'%asmfix(t)+(' ; ' if len(t)>32 and c else '; ' if c else '')+c).rstrip())
        n+=1
    return L
HOLD={'cmd_fetch','snd_channels'}
KEEP={'irq_main','boot','irq_frame'}

BAR=';'+'='*78
def head(title,lines): return [BAR,'; '+title]+['; '+x if x else ';' for x in lines]+[BAR]
def wr(path,L):
    p=OUT+'/'+path; os.makedirs(os.path.dirname(p),exist_ok=True)
    t='\n'.join(L); t=re.sub(r'\n{3,}','\n\n',t).strip('\n')+'\n'; open(p,'w',encoding='utf8').write(t); STAT.append((path,t.count('\n')))
STAT=[]
def split_game(L):
    files=[]; seg='FIX'; k=0; cur=None; pend=[]
    while k<len(L):
        l=L[k]; m=re.match(r'\n?\.segment "(\w+)"',l)
        if m: 
            seg=m[1]
            # 바로 뒤가 새 갈래면 거기에 붙인다
            j=k+1
            while j<len(L) and not L[j].strip(): j+=1
            if j<len(L) and L[j].startswith(';====') : k=j; continue
            cur.append(l); k+=1; continue
        if l.startswith(';====') and k+2<len(L) and L[k+2].startswith(';===='):
            t=L[k+1].strip('; '); f=fname(t); cur=[BAR,'; '+t,BAR,'.segment "%s"'%seg]; files.append((f,t,cur)); k+=3; continue
        if cur is None:
            if l.strip() and not l.startswith('.segment') and not l.startswith('\n.segment'): raise Exception(l)
            k+=1; continue
        cur.append(l); k+=1
    return files
def equs(D,C,seclabel):
    r=[]
    for k,v in D['equs'].items():
        yield k,v,D['eqc'].get(k,'')
def main():
    if os.path.isdir(OUT) and os.path.exists(OUT+'/game.s'): shutil.rmtree(OUT)
    M=pickle.load(open(R+'/build/main.pkl','rb')); C=Conv(True)
    rd=lambda p:open(R+p,encoding='utf8').read()
    hal=rd('/src/hal.s'); ft=rd('/gen/far_tab.inc'); far=[l.split()[1] for l in ft.split('\n') if l.startswith('.import')]
    for x in re.findall(r'\.import (.*)',hal): KEEP.update(y.strip() for y in x.split(','))
    KEEP.update(far)
    L=render(M,C,KEEP); files=split_game(L)
    seen=set()
    for f,t,c in files:
        assert f not in seen,f; seen.add(f); wr(f,c)
    g=head('엘리베이터 액션 PC엔진판: 게임 프로그램',['','아케이드 본체 CPU(Z80)의 프로그램을 한 명령씩 HuC6280 으로 옮긴 것이다. 파일은 아케이드 주소 차례로 묶었다.','  segment FIX = 늘 보이는 1~4번 뱅크, OVA/OVB/OVC = C000h 에 바꿔 끼우는 5/6/7번 뱅크','','읽는 법','  줄 끝의 네 자리 숫자는 아케이드 소스의 주소다. 두 소스를 나란히 놓고 볼 수 있다.','  A 는 CPU 의 A 그대로이고, 나머지 레지스터는 제로 페이지의 zB zC zD zE zH zL, zIX, zIY 다.','  zBC, zDE, zHL 은 두 바이트를 묶은 이름이다. [zHL] 은 zHL 이 가리키는 곳의 값, &이름 은 그 자리의 주소다.','  빼기나 견주기 다음의 캐리는 두 CPU 가 서로 반대다. 그래서 "작으면" 이 bcc 로 되어 있다.'])
    g=[x.replace('C000h','$C000') for x in g]
    g+=['.setcpu "huc6280"','.include "inc/pce.inc"','.include "inc/zp.inc"','.include "inc/ram.inc"','.include "inc/hal.inc"','.include "inc/far.inc"','']+['.include "%s"%s; %s'%(f,' '*(30-len(f)),t) for f,t,_ in files]
    wr('game.s',g)
    # 램
    o=head('램과 상수의 이름',['','왼쪽 = PC엔진의 자리, 설명 앞의 네 자리 = 아케이드의 자리','  아케이드 작업 램 8000h~87FFh 는 $3800 으로, 화면 메모리 C400h~D3FFh 는 $2400 으로 옮겼다'])
    o=[x.replace('8000h~87FFh','$8000~$87FF').replace('C400h~D3FFh','$C400~$D3FF') for x in o]
    for k,v,c in equs(M,C,0):
        if k in('ram_smoke_tile','ram_smoke_grow','ram_press_prone','ram_press_crouch','CHRAM','VRAM_BASE'): continue
        n=num(v)
        if n is None: o.append('%-18s = %-10s; %s'%(k,z2h.cvt(v),C.text(c))); continue
        r=C.reloc(n)
        if r is not None: o.append('%-18s = $%04X     ; %04X  %s'%(k,r,n,C.text(c)))
        elif n>=0xd400 or 0x8800<=n<0x9000: continue
        else: o.append(('%-18s = %-10s; %s'%(k,'$%02X'%n if n<256 else '$%04X'%n,C.text(c))).rstrip('; '))
    wr('inc/ram.inc',o)
    zp=rd('/src/zp.inc').rstrip('\n').split('\n')
    zp=[re.sub(r'Z80 레지스터','아케이드 CPU(Z80)의 레지스터',x) for x in zp]+['; --- 두 바이트를 묶어 부르는 이름 ---','zBC  = zC','zDE  = zE','zHL  = zL']
    wr('inc/zp.inc',zp)
    pc=rd('/src/pce.inc').rstrip('\n').split('\n')+['','; 캐리를 뒤집는다(A 와 다른 플래그는 그대로)','.macro flipc','        .local set, done','        bcc set','        clc','        bra done','set:    sec','done:','.endmacro']
    wr('inc/pce.inc',pc); wr('inc/hal.inc',C.text(rd('/src/hal.inc')).split('\n'))
    wr('inc/far.inc',['; 다른 뱅크의 루틴을 부르는 입구(video/far_tab.inc 에 있다)']+[l for l in rd('/gen/far.inc').split('\n') if l])
    # 화면 쪽
    parts=re.split(r';={78}\n; \[파일\] (\S+)  (.*)\n;={78}\n',hal); intro=parts[0]
    out=[]
    a,b=intro.split('.setcpu "huc6280"',1)
    b=b[b.index('BAT_W'):]
    v=[x for x in a.rstrip('\n').split('\n')]+['.setcpu "huc6280"','.include "inc/pce.inc"','.include "inc/zp.inc"','.include "inc/ram.inc"','.include "inc/hal.inc"','.import irq_main, boot','']+b.rstrip('\n').split('\n')+['']
    names=[]
    for k in range(1,len(parts),3):
        f,t,body=parts[k:k+3]; names.append((f,t))
        body=body.replace('.include "far_tab.inc"','.include "video/far_tab.inc"').replace('.include "gfx.inc"',rd('/gen/gfx.inc').strip()).replace('../build/bonus.bin','data/bonus.bin')
        wr(f,[BAR,'; '+t,BAR]+asmfix2(body).rstrip('\n').split('\n'))
    wr('video.s',v+['.include "%s"%s; %s'%(f,' '*(30-len(f)),t) for f,t in names])
    ftl=['; 다른 뱅크 루틴의 입구. X 에 번호를 넣고 far_do 로 간다']+[l for l in ft.split('\n')[1:]]
    wr('video/far_tab.inc',ftl)
    # 소리
    KEEP.clear(); S=pickle.load(open(R+'/build/snd.pkl','rb')); CS=Conv(False); SL=render(S,CS,set())
    SL=head('소리 명령 처리와 효과음 연주부, 소리 자료',['','아케이드 사운드 CPU 의 프로그램 060A~0B8C 와 자료 0CEC~ 를 옮긴 것이다. 줄 끝의 숫자는 그 CPU 의 주소다.','칩 레지스터에 직접 쓰지 않고, 채널 구조체(ch1~ch3)에 레지스터 값 16개를 만들어 두기만 한다. 소리는 mixer.s 가 낸다.','cmd_fetch 는 명령 하나를 꺼내 실행하고, snd_channels 는 연주를 한 박 진행시킨다. 둘 다 초마다 36.62번 불린다.'])+['']+SL
    wr('sound/player.s',SL)
    wr('sound/mixer.s',asmfix2(CS.text2(rd('/src/mixer.s')).replace('"dig.inc"','"sound/samples.inc"')).split('\n'))
    wr('sound/samples.inc',rd('/gen/dig.inc').replace('tools/digsnd.py 가 만든다. ','').rstrip('\n').split('\n'))
    o=head('소리 쪽 램의 이름',['','설명 앞의 네 자리 = 아케이드 사운드 CPU 의 램 자리. $4000 을 $2200 으로 옮겼다'])
    for k,vv,c in equs(S,CS,0):
        n=num(vv)
        if n is None: o.append('%-14s = %-8s; %s'%(k,z2h.cvt(vv),CS.text(c))); continue
        if n>=0x4800 or k=='stack_top': continue
        if n>=0x4000: o.append('%-14s = $%04X   ; %04X  %s'%(k,n-0x4000+0x2200,n,CS.text(c)))
        else: o.append(('%-14s = %-8s; %s'%(k,'$%02X'%n if n<256 else '$%04X'%n,CS.text(c))).rstrip('; '))
    wr('inc/ram_snd.inc',o)
    wr('sound.s',head('엘리베이터 액션 PC엔진판: 소리',['','아케이드에는 소리만 맡는 CPU(Z80 3MHz)와 소리 칩 AY-3-8910 네 개가 따로 있다.','  sound/player.s   그 CPU 의 프로그램 가운데 명령 처리와 효과음 연주부를 옮긴 것(19번 뱅크 $C000)과 소리 자료(20번 뱅크 $A000)','  sound/mixer.s    칩 네 개의 목소리를 PC엔진의 여섯 채널로 옮기는 새 프로그램','  sound/samples.inc 파형을 직접 내보내던 소리 넷을 파형 채널용 표로 바꾼 것','배경음악은 아케이드처럼 본체 프로그램(game/45_music.s)이 연주하고, 그 레지스터를 mixer.s 가 읽는다.'])+['.setcpu "huc6280"','.include "inc/pce.inc"','.include "inc/zp.inc"','.include "inc/ram_snd.inc"','.include "inc/hal.inc"','','.include "sound/player.s"','.export snd_setup, snd_main','.segment "SNDC"','.include "sound/mixer.s"'])
    # 자료
    B=[]; add=B.append
    B+=head('그림과 지도 자료',['','아케이드의 그림 롬을 tools/gfx.py 로 바꾼 것이다. 뱅크마다 8KB, 쓸 때 $C000 에 끼운다'])
    def bank(n,f,t,parts=1):
        sz=os.path.getsize(R+'/build/'+f)
        k=0
        while k*8192<sz:
            add('.segment "BK%02d"'%(n+k)); add('        .incbin "data/%s", $%04X, $%04X%s'%(f,k*8192,min(8192,sz-k*8192),' ; '+t if k==0 else '')); k+=1
    add('.segment "BK08"'); add('        .incbin "data/map.bin"          ; 건물 지도: 줄마다 32칸'); add('        .incbin "data/pal.bin"          ; 팔레트 다섯 벌, 벌마다 색 64개(9비트)'); add('        .incbin "data/tiles_smoke.bin"  ; 매연 글꼴 13타일')
    bank(9,'tiles_game.bin','게임의 타일 256개'); bank(10,'tiles_title.bin','제목 화면의 타일 256개'); bank(13,'comp_title.bin','제목 화면의 겹친 타일'); bank(15,'ctab_game.bin','게임의 겹친 타일을 찾는 표(video/compose.s)'); bank(16,'ctab_title.bin','제목 화면의 표'); bank(17,'sprites.bin','스프라이트 128개'); bank(21,'comp_game.bin','게임의 겹친 타일')
    wr('data.s',B)
    shutil.copy(R+'/docs/SOURCE_README.md',OUT+'/README.md'); os.makedirs(OUT+'/data',exist_ok=True)
    for f in 'map pal tiles_smoke tiles_game tiles_title comp_title ctab_game ctab_title sprites comp_game bonus'.split(): shutil.copy(R+'/build/%s.bin'%f,OUT+'/data/')
    cf=['# 롬 배치: 256KB, 8KB 뱅크 32개. 파일에 적힌 차례대로 롬에 들어간다','MEMORY {','  ZP:   start=$0000, size=$0100, type=rw, file="";']
    A=[('B00','$E000','$2000'),('B01','$4000','$8000'),('B05','$C000','$2000'),('B06','$C000','$2000'),('B07','$C000','$2000')]+[('B%02d'%n,'$A000' if n==20 else '$C000','$2000') for n in range(8,32)]
    cf+=['  %s:  start=%s, size=%s, fill=yes, fillval=$FF;'%a for a in A]+['}','SEGMENTS {','  ZEROPAGE: load=ZP, type=zp, optional=yes;','  HAL:  load=B00, type=ro;                 # 화면, 인터럽트, 조작','  VECTORS: load=B00, type=ro, start=$FFF6; # 인터럽트 자리','  FIX:  load=B01, type=ro;                 # 늘 보이는 게임 코드(1~4번 뱅크)','  OVA:  load=B05, type=ro;                 # 배경음악','  OVB:  load=B06, type=ro;                 # 화면 준비, 제목, 데모','  OVC:  load=B07, type=ro;                 # 에스컬레이터, 도주 차, 옥상 장면','  SNDC: load=B19, type=ro;                 # 소리 프로그램','  SNDD: load=B20, type=ro;                 # 소리 자료']
    cf+=['  BK%02d: load=B%02d, type=ro, optional=yes;'%(n,n) for n in range(8,32) if n not in(19,20)]+['}']
    open(OUT+'/elevator.cfg','w').write('\n'.join(cf)+'\n')
    open(OUT+'/build.sh','w').write("""#!/bin/sh
# 롬 만들기. cc65 묶음의 ca65 와 ld65 만 있으면 된다(데비안: apt install cc65)
set -e
cd "$(dirname "$0")"
mkdir -p obj
for f in video game sound data; do ca65 -g --bin-include-dir . -I . -o obj/$f.o $f.s; done
ld65 -C elevator.cfg -Ln obj/elevator.lbl -m obj/elevator.map -o "${1:-elevator_pce.pce}" obj/video.o obj/game.o obj/sound.o obj/data.o
ls -l "${1:-elevator_pce.pce}"
"""); os.chmod(OUT+'/build.sh',0o755)
    print('주소를 못 바꾼 곳',dict(C.un),dict(CS.un)); print('파일',len(STAT),'줄',sum(n for _,n in STAT))
def asmfix2(t):
    return '\n'.join(asmfix(l) for l in t.split('\n'))
if __name__=='__main__': main()
