*==============================================================
* LITTLE STAR (작은별) V1.21 - LS.EDIT.121
*
* 실행 주소 $13C6-$1FF7.  LS.START 가 읽는다.
*
* 들어 있는 것
*   주 메뉴, 글꼴과 화면 출력, 화면 말기, 상태줄, 세벌식 390 어댑터
*
* 이 소스에 대하여
*   오리지널 V1.1 (1988, Park.HY) 의 편집기 소스는 남아 있지 않다. 이 파일은 V1.21 실행
*   화일을 역어셈블해서 다시 만든 전체 소스이다. 조립하면 실행 화일과 한 바이트도 다르지
*   않다. 이름과 주석은 원작자의 것이 아니라 V1.21 작업에서 새로 붙인 것이다.
*   주석에 "V1.1 은 ..." 이라고 적힌 곳이 V1.21 에서 고치거나 더한 부분이다.
*   이름을 붙이지 않은 갈림길은 앞 루틴의 이름에 _1, _2 .. 를 붙였다.
*
* 문법: Merlin.  #<이름 = 하위 바이트,  #>이름 = 상위 바이트,  DA = 2바이트 주소
*
* 화면
*   배해상도 560 x 192 점. 80칸 x 12줄로 나누고 한 글자가 2칸(14점) x 16점을 쓴다.
*   짝수 칸은 보조 메모리, 홀수 칸은 주 메모리에 있다.
*   글꼴도 보조 메모리에 있다. 한글은 초성, 중성, 종성 글꼴을 겹쳐 찍는다.
*==============================================================

*--------------------------------------------------------------
* 변수 (제로 페이지)
*--------------------------------------------------------------
CSWL = $36          ; DOS/모니터의 글자 출력 주소 (하위)
CSWH = $37          ; (상위)
COLN = $52          ; 상태줄의 열 번호 (2바이트)
GLYHALF = $5A       ; 글꼴 조각의 위/아래 절반 ($00/$80)
GLYIDX = $5B        ; 글꼴에서 읽을 자리
WORK0 = $80         ; 잠깐 쓰는 값
GLYPTR = $83        ; 글꼴 주소 (2바이트, 보조 메모리)
SCRPTR = $85        ; 화면 주소 (2바이트)
ROW = $87           ; 화면 줄 (0 상태줄, 1 안내줄, 2-11 본문)
COL = $88           ; 화면 칸 0-78. 한 글자가 2칸
STRPTR = $8D        ; 문자열 주소 / 비교용 주소 (2바이트)
CUR = $92           ; 커서가 있는 셀의 주소 (2바이트)
DEND = $94          ; 문서 끝 주소, 마지막 셀 다음 (2바이트)
SCRTOP = $96        ; 화면에 보이는 첫 셀 (2바이트)
TROW2 = $A3
TMPA4 = $A4         ; 잠깐 보관하는 주소 (2바이트)
ROWN = $A6          ; 상태줄의 행 번호 (2바이트)
CPSRC = $C0         ; 복사 원본 (2바이트)
NUMIDX = $E3        ; 10진수 자릿수
NUMREM = $E5        ; 나눗셈의 나머지 (2바이트)
NUMVAL = $E7        ; 10진수로 바꿀 값 (2바이트)
MENUSEL = $EA       ; 고른 메뉴 번호
MENUOLD = $EB       ; 앞에 고른 메뉴 번호
NAMELEN = $EC       ; 기억한 화일명의 길이
INPLEN = $ED        ; 입력한 화일명의 길이

*--------------------------------------------------------------
* 변수와 버퍼
*--------------------------------------------------------------
INBUF = $0200       ; 입력 버퍼. 저장할 때는 출력 버퍼
CTC = $0303         ; 조합 상태: 0 없음 1 초성 2 초+중 3 +종성 4 겹받침
OVERWR = $0307      ; 글꼴을 덮어쓸지($FF) 겹칠지(0)
CHO = $0309         ; 조합 중인 초성 번호 ($FF 없음)
JUNG = $030A        ; 조합 중인 중성 번호
JONG = $030B        ; 조합 중인 종성 번호
TYPE = $030D        ; 초성 글꼴의 모양
TYPE2 = $030E       ; 중성 글꼴의 모양 (받침이 있으면 1)
INVERS = $030F      ; $FF 이면 반전하여 찍는다
TMP = $0310
CELLLO = $0311      ; 셀의 둘째 바이트
CELLHI = $0312      ; 셀의 첫 바이트
INSFLG = $0313      ; 0 겹침, $FF 삽입
SAVNAME = $0330     ; 기억한 화일명
REDRAW = $19D1      ; 조합 중인 글자를 다시 그린다
KTBL32 = $416B      ; LS.EDIT1 의 KTBL - $20. 문자 코드로 바로 찾는다

*--------------------------------------------------------------
* 하드웨어
*--------------------------------------------------------------
KBDATA = $C000      ; 키보드. 비트 7 = 키가 눌렸음
MAINMEM = $C054     ; 80STORE 상태에서 주 메모리의 화면
AUXMEM = $C055      ; 보조 메모리의 화면
LCROM = $C081       ; ROM 으로 돌아간다
LCRAM = $C083       ; 랭귀지 카드(DOS)를 연다. 두 번 읽으면 쓰기도 된다

*--------------------------------------------------------------
* DOS 와 모니터 (랭귀지 카드의 DOS)
*--------------------------------------------------------------
DOSDRV = $EA68      ; 드라이브
SETPWRC = $FB6F     ; 모니터: 리셋 벡터 확인 값
HOME = $FC58        ; 모니터: 화면 지우기

*--------------------------------------------------------------
* 다른 화일에 있는 루틴과 자료
*--------------------------------------------------------------
RUNPRT = $0C22      ; LS.START: 메뉴 5. 인쇄 모듈을 $4000 에 읽어 실행하고, 끝나면 편집기를 다시 읽는다
LDEDIT1 = $0C35     ; LS.START: LS.EDIT1.121 을 $4000 에 읽는다
INITALL = $0DE7     ; LS.START: 변수, 복구 버퍼, 문서, 키보드 버퍼를 모두 초기화한다
GRON = $0E6D        ; LS.START: 배해상도 그래픽 화면을 켠다 (80STORE, HIRES, 80칸, AN3)
CLS = $0EA2         ; LS.START: 화면을 지우고 줄과 칸을 0 으로 한다
KEYCLK = $0EC4      ; LS.START: 키 하나를 받고, ^O^G 로 켜져 있으면 딸깍 소리를 낸다
WAITKEY = $0EEE     ; LS.START: 커서 없이 키 하나를 기다린다
KEYPEND = $0F71     ; LS.START: 키가 기다리고 있는지 본다. N=1 이면 있음. 레지스터를 지킨다
CLRQ = $0F90        ; LS.START: 선입력 버퍼를 비운다
POLLKEY = $0F99     ; LS.START: 키가 눌렸으면 선입력 버퍼에 넣는다. 모든 레지스터를 지킨다.
STATKB = $1072      ; LS.START
NOVOW = $109E       ; LS.START
ENGLOOP = $4000     ; LS.EDIT1: 영문 상태. 글자는 바로 문서에 쓰고, 컨트롤 키가 오면 돌아간다
PUTASC = $4012      ; LS.EDIT1: 문자 A 를 문서에 쓰고 화면에 찍는다. 블럭 안이면 반전
HANLOOP = $4129     ; LS.EDIT1: 한글 상태. 자모를 조합하고, 컨트롤 키가 오면 글자를 확정하고 돌아간다
KEYRST = $412D      ; LS.EDIT1
KEYLOOP = $4130     ; LS.EDIT1
FLUSH0 = $416F      ; LS.EDIT1: 조합 중인 글자를 확정하여 문서에 쓰고 다음 칸으로
ROOM = $41EB        ; LS.EDIT1: 조합할 칸을 마련한다. 겹침 모드라도 줄바꿈 위에서는 밀어 넣는다
PUTJAMO = $420A     ; LS.EDIT1: 두벌식 조합기. A = 자모 번호, CTC = 조합 상태
VOWELIN = $4242     ; LS.EDIT1
VOWELIN_1 = $424D   ; LS.EDIT1
REDRAWA = $47A8     ; LS.EDIT1: 화면 전체를 다시 그린다
DRAWLN = $47EF      ; LS.EDIT1: PTR90 부터 화면 한 줄을 그린다. 블럭 안의 글자는 반전한다. 커서를 만나면 자리를 적어 둔다
ROWPTR = $4A5C      ; LS.EDIT1: PTR90 = 화면 줄 Y 의 첫 셀
TOPDOWN = $4AC2     ; LS.EDIT1: 화면의 첫 셀을 한 줄 아래로
DISP = $4D12        ; LS.EDIT1
CNTROWN = $4DF1     ; LS.EDIT1: 행 번호를 문서의 처음부터 센다. 키가 눌리면 그만둔다
POSOLD = $4E4D      ; LS.EDIT1: 행/열을 센 자리
CNTCOLN = $4E4F     ; LS.EDIT1: 열 번호를 문단의 처음부터 센다. 키가 눌리면 그만둔다
LOOPTOP = $54C8     ; LS.EDIT1
CATALOG = $5DD7     ; LS.EDIT1: DOS 의 목록 루틴($E56E)을 부른다. 글자는 COUTV 로 온다
LOAD = $5E06        ; LS.EDIT1: 문서를 읽는다
MERGE = $5E94       ; LS.EDIT1: 문서 끝에 화일을 이어 읽는다
SAVE = $5EF8        ; LS.EDIT1: 문서를 저장한다

 ORG $13C6
*
* EDSTART : LS.EDIT 의 시작. LS.EDIT1 을 읽고 메뉴로
EDSTART JSR LDEDIT1
*
* MENU : 주 메뉴를 그린다
MENU JSR CLS
 LDA #$00
 STA INVERS
 JSR DRAWBOX
 LDA #$FF
 STA $55
 STA $54
 LDA #>M_TITLE
 LDY #<M_TITLE
 JSR PUTSAT
 LDX #$01
 STX MENUSEL
MENU_1 TXA
 ASL A
 TAX
 LDA MENUSTR+1,X
 LDY MENUSTR,X
 JSR PUTSAT
 LDX MENUSEL
 INX
 STX MENUSEL
 CPX #$0A
 BCC MENU_1
 LDA #>M_DRIVE
 LDY #<M_DRIVE
 JSR PUTSAT
 BIT LCRAM
 LDY DOSDRV
 BIT LCROM
 LDA #$00
 JSR PUTNUM
 LDA #$01
 STA MENUSEL
*
* MENULP : 메뉴에서 키를 받는다. 화살표로 옮기거나 번호로 고른다. $EA = 고른 항목
MENULP JSR HLON
MENUKEY JSR WAITKEY
 LDX MENUSEL
 STX MENUOLD
 CMP #$08           ; 왼쪽 화살표
 BEQ KLEFT
 CMP #$15           ; 오른쪽 화살표
 BEQ KRIGHT
 CMP #$0D           ; 리턴
 BEQ MENUGO
 CMP #$0A           ; 아래쪽 화살표
 BEQ KDOWN
 CMP #$0B           ; 위쪽 화살표
 BEQ KUP
 CMP #$31           ; '1'
 BCC MENUKEY
 CMP #$3A           ; '9' 다음
 BCS MENUKEY
 SEC
 SBC #$30
 STA MENUSEL
 JSR HLOFF
 JSR HLON
*
* MENUGO : 고른 항목의 루틴으로. 주소-1 을 스택에 넣고 RTS
MENUGO LDA MENUSEL
 ASL A
 TAX
 LDA MENUADR+1,X
 PHA
 LDA MENUADR,X
 PHA
 RTS
*
* KUP : 위쪽 화살표
KUP LDX MENUSEL
 CPX #$01
 BEQ KUP_1
 DEX
 HEX 2C             ; BIT 명령: 다음 명령을 건너뛰게 한다
KUP_1 LDX #$09
 STX MENUSEL
 JMP KMOVE
*
* KDOWN : 아래쪽 화살표
KDOWN LDX MENUSEL
 CPX #$09
 BEQ KDOWN_1
 INX
 HEX 2C             ; BIT 명령: 다음 명령을 건너뛰게 한다
KDOWN_1 LDX #$01
 STX MENUSEL
KMOVE JSR HLOFF
 JMP MENULP
*
* KLEFT : 왼쪽 화살표: 왼쪽 단의 항목으로 (MVLEFT 표)
KLEFT LDX MENUSEL
 LDA MVLEFT,X
 STA MENUSEL
 JMP KMOVE
*
* MVLEFT : 왼쪽 화살표를 눌렀을 때 옮겨 갈 항목 (항목 0-9 의 차례)
MVLEFT HEX 05010607080901020304
*
* KRIGHT : 오른쪽 화살표: 오른쪽 단의 항목으로 (MVRIGHT 표)
KRIGHT LDX MENUSEL
 LDA MVRIGHT,X
 STA MENUSEL
 JMP KMOVE
*
* MVRIGHT : 오른쪽 화살표를 눌렀을 때 옮겨 갈 항목
MVRIGHT HEX 01060708090102030405
*
* HLOFF : 앞에 고른 항목을 보통 글씨로 다시 쓴다
HLOFF LDA #$00
 STA INVERS
 LDA MENUOLD
 ASL A
 TAX
 LDA MENUSTR+1,X
 LDY MENUSTR,X
 JMP PUTSAT
*
* HLON : 고른 항목을 반전하여 쓴다
HLON LDA #$FF
 STA INVERS
 LDA MENUSEL
 ASL A
 TAX
 LDA MENUSTR+1,X
 LDY MENUSTR,X
 JSR PUTSAT
 LDA #$00
 STA INVERS
 RTS
*
* M_TITLE : 메뉴의 문자열. 앞의 두 바이트는 줄과 칸, 뒤는 셀의 나열, $00 으로 끝난다
M_TITLE DFB $01,$0E ; 줄, 칸
 HEX D0658B69FF20B6A09760FF20CF609DA0 ; "한글 워드 프로세서 :   "작은 별" V1.21"
 HEX AD40ACE0FF20FF3AFF20FF20FF20FF22
 HEX B862B765FF20A569FF22FF20FF56FF31
 HEX FF2EFF32FF3100
M_DRIVE DFB $04,$49 ; 줄, 칸
 HEX FF3A00         ; ":"
M_NAME DFB $0B,$0C  ; 줄, 칸
 HEX D1C0B7A9A177FF3AFF2000 ; "화일명: "
M_ASKCLR DFB $0B,$0C ; 줄, 칸
 HEX A140A1A09FA09F69FF20BBA0B69393A0 ; "메모리를 지웁니까? (Y/N)  "
 HEX 8C61FF3FFF20FF28FF59FF2FFF4EFF29
 HEX FF20FF2000
M_ASKQIT DFB $0B,$10 ; 줄, 칸
 HEX A860B9609060887393A08C60FF20FF3F ; "빠져나갑니까 ?(Y/N)  "
 HEX FF28FF59FF2FFF4EFF29FF20FF2000
*
* MENUSTR : 메뉴 항목 0-9 의 문자열 주소
MENUSTR DA $0000    ; 메뉴 0 은 나타나지 않는다
 DA M_MENU1
 DA M_MENU2
 DA M_MENU3
 DA M_MENU4
 DA M_MENU5
 DA M_MENU6
 DA M_MENU7
 DA M_MENU8
 DA M_MENU9
*
* MENUADR : 메뉴 항목 0-9 의 루틴 주소-1
MENUADR DA M_MENU9+31-1
 DA M1EDIT-1
 DA M2CAT-1
 DA M3LOAD-1
 DA M4SAVE-1
 DA M5PRINT-1
 DA M6DRIVE-1
 DA M7MERGE-1
 DA M8CLEAR-1
 DA M9QUIT-1

*--------------------------------------------------------------
* 메뉴 제목의 테두리 ($157F-$15DE)
* V1.1 은 가로줄이 77번째 칸을 빠뜨렸고, 세로줄은 글꼴의 높이가 14줄이라 16줄 간격 사이가
* 끊겼다. 가로줄을 먼저 끝까지 긋고 양 끝에 모서리를 덧그린 뒤, 세로줄의 빈 곳을 점으로 잇는다.
* $1E4E = 테두리 글꼴 하나 찍기 ($E1-$E4 모서리, $E5 가로, $E6 세로)
*--------------------------------------------------------------
DRAWBOX LDX #$02    ; 줄 2, 1, 0 차례로
BX1 STX ROW
 CPX #$01
 BEQ BX3            ; 가운데 줄은 가로줄이 없다
 LDA #$01
 STA COL
BX2 LDA #$E5
 JSR PUTENG
 INC COL
 INC COL
 LDA COL
 CMP #$4E
 BCC BX2
BX3 LDX ROW
 LDA #$00
 STA COL
 LDA BXL,X          ; 왼쪽 끝
 JSR PUTENG
 LDX ROW
 LDA #$4E
 STA COL
 LDA BXR,X          ; 오른쪽 끝
 JSR PUTENG
 LDX ROW
 DEX
 BPL BX1
 STA AUXMEM         ; 보조 메모리: 두 세로줄이 모두 짝수 칸에 있다
 LDX #$27           ; 오른쪽(39), 다음에 왼쪽(0)
BX4 LDA #$40
 STA $3880,X        ; 화면의 점 줄 14 (이하 15, 30, 31)
 STA $3C80,X
 STA $3980,X
 STA $3D80,X
 TXA
 BEQ BX5
 LDX #$00
 BEQ BX4
BX5 STA MAINMEM     ; 주 메모리로
 RTS
*
* BXL : 테두리의 왼쪽 글꼴: 위, 가운데, 아래
BXL DFB $E1,$E6,$E2
*
* BXR : 테두리의 오른쪽 글꼴
BXR DFB $E3,$E6,$E4
 HEX 1E4CB615       ; V1.1 의 남은 코드 조각 (쓰지 않는다)
*
* OLDFIX : 저장할 한글 셀(A = 첫 바이트, X = 둘째 바이트)의 채움 코드를 V1.1 의 것으로
* 메모리에서는 표준 조합형(초성 없음 1, 종성 없음 1)을 쓰지만, V1.1 은 모음이 있는 글자에서
* 이 자리를 0 으로 적었다. V1.1 의 검색이 바이트를 그대로 견주므로 똑같이 맞춘다.
* 모음이 없는 낱자음은 V1.1 도 표준과 같은 코드를 쓰므로 그대로 둔다.
* V1.1 의 나타나지 않는 메뉴 문자열 "0. 도움말" 이 있던 자리이다.
OLDFIX TAY
 AND #$03
 BNE OLDF1          ; 중성의 위 비트가 있으면 모음이 있다
 CPX #$60
 BCC OLDF2          ; 중성 번호가 3 보다 작으면 모음이 없다
OLDF1 TXA
 AND #$1F
 CMP #$01
 BNE OLDF2
 DEX                ; 종성 없음 1 -> 0
OLDF2 TYA
 CMP #$84
 BCC OLDF3
 CMP #$88
 BCS OLDF3
 AND #$83           ; 초성 없음 1 -> 0
OLDF3 RTS
 DS $15FE-*         ; 빈자리
M_MENU1 DFB $04,$07 ; 줄, 칸
 HEX FF31FF2EFF20A285ACE0FF20B862ACF7 ; "1. 문서 작성/수정   "
 HEX FF2FAE80B8F7FF20FF20FF2000
M_MENU2 DFB $05,$07 ; 줄, 칸
 HEX FF32FF2EFF2097A0AF60C760FF20A1A2 ; "2. 디스크 목록     "
 HEX 9DA2FF20FF20FF20FF20FF2000
M_MENU3 DFB $06,$07 ; 줄, 칸
 HEX FF33FF2EFF2097A0AF60C760B540ACE0 ; "3. 디스크에서 가져옴  "
 HEX FF208860B960B5B1FF20FF2000
M_MENU4 DFB $07,$07 ; 줄, 칸
 HEX FF34FF2EFF2097A0AF60C760B540FF20 ; "4. 디스크에 저장    "
 HEX B8E0B877FF20FF20FF20FF2000
M_MENU5 DFB $08,$07 ; 줄, 칸
 HEX FF35FF2EFF20B7A5ADE0FF20FF20FF20 ; "5. 인쇄         "
 HEX FF20FF20FF20FF20FF20FF2000
M_MENU6 DFB $04,$2D ; 줄, 칸
 HEX FF36FF2EFF209540B7A0C860FF209760 ; "6. 데이타 드라이브 지정"
 HEX 9C60B7A0A760FF20BBA0B8F700
M_MENU7 DFB $05,$2D ; 줄, 칸
 HEX FF37FF2EFF20A285ACE0FF20D073C3B1 ; "7. 문서 합침      "
 HEX FF20FF20FF20FF20FF20FF2000
M_MENU8 DFB $06,$2D ; 줄, 칸
 HEX FF38FF2EFF20A140A1A09FA09F69FF20 ; "8. 메모리를 지움    "
 HEX BBA0B691FF20FF20FF20FF2000
M_MENU9 DFB $07,$2D ; 줄, 칸
 HEX FF39FF2EFF208F7B9091FF20FF20FF20 ; "9. 끝냄         "
 HEX FF20FF20FF20FF20FF20FF2000
 JMP MENULP
*
* M8CLEAR : 메뉴 8 메모리를 지움. Y 를 눌러야 지운다
M8CLEAR LDA #>M_ASKCLR
 LDY #<M_ASKCLR
 JSR PUTSAT
 JSR KEYCLK
 AND #$5F
 CMP #$59           ; 'Y'
 BNE M8CLEAR_1
 JSR INITALL
M8CLEAR_1 LDX #$0B
 JSR CLRROW
 JMP MENULP
*
* M9QUIT : 메뉴 9 끝냄. 고쳐 둔 DOS 를 원래대로 하고 텍스트 화면과 BASIC 으로 돌아간다
M9QUIT LDA #>M_ASKQIT
 LDY #<M_ASKQIT
 JSR PUTSAT
 JSR KEYCLK
 AND #$5F
 CMP #$59           ; 'Y'
 BEQ M9QUIT_1
 LDX #$0B
 JSR CLRROW
 JMP MENUKEY
M9QUIT_1 LDA #$FD
 STA CSWH
 LDA #$F0
 STA CSWL
 JSR $03EA
 BIT LCRAM
 BIT LCRAM
 LDA #$20
 STA $E6D5
 LDA #$16
 STA $EDA4
 LDA #$15
 STA $EE3D
 LDA #$87
 STA $EE3A
 LDA #$FA
 STA $EE3B
 LDA #$20
 STA $E382
 BIT LCROM
 LDA #$03
 STA $03F2
 LDA #$E0
 STA $03F3
 JSR SETPWRC
 STA $C00C          ; 80칸 끔
 STA KBDATA         ; 80STORE 끔
 STA $C051          ; 텍스트 화면
 STA MAINMEM
 JSR HOME
 LDA LCRAM
 LDA LCRAM
 JMP $E57A
*
* M0HELP : 메뉴 0 "도움말"의 자리. 메뉴에 나타나지 않으며 V1.1 에서도 만들다 만 부분이다
M0HELP LDA #$36
 STA CSWL
 LDA #$18
 STA CSWH
 JSR GRON
 JSR $03EA
 JMP MENU
*
* M1EDIT : 메뉴 1 문서 작성/수정
M1EDIT LDA #$00
 STA $55
 STA $54
 JSR EDIT
 JMP MENU
*
* M2CAT : 메뉴 2 디스크 목록
M2CAT JSR CATALOG
 JMP MENU
*
* M3LOAD : 메뉴 3 디스크에서 가져옴
M3LOAD JSR LOAD
 JMP MENULP
*
* M7MERGE : 메뉴 7 문서 합침
M7MERGE JSR MERGE
 JMP MENULP
*
* M4SAVE : 메뉴 4 디스크에 저장
M4SAVE JSR SAVE
 JMP MENULP
*
* M6DRIVE : 메뉴 6 데이타 드라이브 1/2 바꿈
M6DRIVE BIT LCRAM
 LDA DOSDRV
 CMP #$01
 BEQ M6DRIVE_1
 LDA #$01
 HEX 2C             ; BIT 명령: 다음 명령을 건너뛰게 한다
M6DRIVE_1 LDA #$02
 STA DOSDRV
 TAY
 LDA #$00
 LDX #$4B
 STX COL
 LDX #$04
 STX ROW
 JSR PUTNUM
 BIT LCROM
 JMP MENULP
*
* M5PRINT : 메뉴 5 인쇄
M5PRINT JMP RUNPRT
*
* EDIT : 편집 화면을 준비한다. 문서의 처음에서 시작
EDIT LDA #$67
 STA SCRTOP
 STA CUR
 LDA #$5F
 STA SCRTOP+1
 STA CUR+1
 LDA #$00
 STA POSOLD
 STA POSOLD+1       ; 명령의 피연산자를 고쳐 쓴다
 JSR CLRQ
 JSR CLS
 JSR STATALL
 JSR REDRAWA
*
* 편집 루프의 처음. 메모리 부족 때 돌아올 스택 위치를 기억한다 -> LOOPTOP
EDLOOP JSR LOOPTOP
 BEQ EDLOOP_2
 JSR HANLOOP
EDLOOP_1 PHA
 PLA
*
* 명령 실행 직전 -> DISP
 JSR DISP
 JMP EDLOOP
EDLOOP_2 JSR ENGLOOP
 JMP EDLOOP_1
*
* COUTV : DOS 가 글자를 찍을 때 오는 곳 (CSW 가 가리킨다). 디스크 목록을 편집기의 글꼴로 보인다
COUTV STA $9B
 TXA
 PHA
 TYA
 PHA
 LDA $9B
 AND #$7F
*
* 디스크 목록의 오타: CMP $0D(제로 페이지) -> CMP #$0D(줄바꿈 문자)
* V1.1 에서는 목록에 " 가 나오면 줄바꿈으로 잘못 보았다.
 CMP #$0D
 BNE COUTV_3
COUTV_1 LDA #$00
 STA COL
 INC ROW
 LDA ROW
 CMP #$0C           ; 본문의 맨 아래를 지났나?
 BCC COUTV_2
 JSR SCRLUP
COUTV_2 PLA
 TAY
 PLA
 TAX
 RTS
COUTV_3 TAY
 LDA #$FF
 JSR PUTCELL
 LDA COL
 CMP #$4F           ; 줄 끝인가?
 BCS COUTV_1
 JMP COUTV_2
*
* PUTCH : 영문자 A 를 지금 자리에 찍고 칸을 옮긴다
PUTCH TAY
 LDA #$FF
 JMP PUTCELL
*
* SCRLCHK : 화면 맨 아래를 지났으면 한 줄 말아 올리고 새 줄을 그린다
SCRLCHK LDA ROW
 CMP #$0C           ; 본문의 맨 아래를 지났나?
 BCC SCRLCHK_1
 JSR TOPDOWN
 JSR SCRLUP
 LDY #$0B
 JSR ROWPTR
 LDA COL
 PHA
 JSR DRAWLN
 PLA
 STA COL
SCRLCHK_1 RTS
*
* SCRLUP : 본문(줄 2-11)을 한 줄 위로 옮긴다
SCRLUP DEC ROW
 LDA ROW
 PHA
 LDA #$02
 STA ROW
SCRLUP_1 LDA ROW
 CMP #$0B
 BEQ SCRLUP_2
 JSR ROWADRA
 STY SCRPTR
 STA SCRPTR+1
 INC ROW
 JSR ROWADR
 STY CPSRC
 STA CPSRC+1
 JSR CPYROW
 JMP SCRLUP_1
SCRLUP_2 LDX #$0B
SCRLUP_3 JSR CLRROW
 PLA
 STA ROW
 RTS
*
* SCRLDN : 본문을 한 줄 아래로 옮긴다
SCRLDN LDA ROW
 PHA
 LDA #$0B
 STA ROW
SCRLDN_1 JSR ROWADRA
 STY SCRPTR
 STA SCRPTR+1
 DEC ROW
 JSR ROWADR
 STY CPSRC
 STA CPSRC+1
 JSR CPYROW
 LDA ROW
 CMP #$03
 BCS SCRLDN_1
 LDX #$02
 JMP SCRLUP_3
*
* ROWADR : 지금 줄의 화면 주소를 Y/A 로
ROWADR LDA ROW
*
* ROWADRA : 줄 A 의 화면 주소
ROWADRA ASL A
 TAX
 LDY ROWTBL,X
 LDA ROWTBL+1,X
 RTS
*
* CPYROW : 한 줄(16점)을 $C0 에서 $85 로 복사한다
CPYROW LDA SCRPTR+1
 PHA
 LDA CPSRC+1
 PHA
 JSR CPYHALF
 PLA
 STA CPSRC+1
 PLA
 STA SCRPTR+1
 JSR NXTHALF
*
* CPYHALF : 8점 높이만큼 복사한다. 주/보조 메모리 40바이트씩
CPYHALF LDX #$08
CPYHALF_1 LDY #$27
CPYHALF_2 STA MAINMEM
 LDA (CPSRC),Y
 STA (SCRPTR),Y
 STA AUXMEM
 LDA (CPSRC),Y
 STA (SCRPTR),Y
 DEY
 BPL CPYHALF_2
 CLC
 LDA SCRPTR+1
 ADC #$04
 STA SCRPTR+1
 CLC
 LDA CPSRC+1
 ADC #$04
 STA CPSRC+1
 DEX
 BNE CPYHALF_1
 JMP POLLKEY
*
* NXTHALF : 두 주소를 아래 절반($80 뒤)으로
NXTHALF CLC
 LDA SCRPTR
 ADC #$80
 STA SCRPTR
 CLC
 LDA CPSRC
 ADC #$80
 STA CPSRC
 RTS
*
* CLRTOP : 줄 0, 1 을 지운다. 부르는 곳이 없다
CLRTOP LDX #$00
 JSR CLRROW
 LDX #$01
 JSR CLRROW
 RTS
 HEX A2028687       ; V1.1 의 남은 코드 조각 (쓰지 않는다)
*
* CLRBLW : 지금 줄부터 맨 아래까지 지운다
CLRBLW LDX ROW
 STX TROW2
CLRBLW_1 JSR CLRROW
 JSR POLLKEY
 INC TROW2
 LDX TROW2
 CPX #$0C           ; 본문의 맨 아래를 지났나?
 BCC CLRBLW_1
 RTS
*
* CLREOLN : 지금 칸부터 줄 끝까지 빈칸을 찍는다. 자리는 그대로
CLREOLN LDA COL
 PHA
CLREOLN_1 LDA COL
 CMP #$4F           ; 줄 끝인가?
 BCS CLREOLN_2
 LDA #$20
 JSR PUTENG
 JSR POLLKEY
 INC COL
 INC COL
 JMP CLREOLN_1
CLREOLN_2 PLA
 STA COL
 RTS
*
* CLRROW : 줄 X 를 지운다
CLRROW LDA COL
 PHA
 LDA ROW
 PHA
 STX ROW
 LDY #$00
 STY COL
CLRROW_1 JSR SCRADR
 STY SCRPTR
 STA SCRPTR+1
 PHA
 JSR CLRCOL
 PLA
 STA SCRPTR+1
 CLC
 LDA SCRPTR
 ADC #$80
 STA SCRPTR
 JSR CLRCOL
 INC COL
 LDA COL
 CMP #$50
 BCC CLRROW_1
 PLA
 STA ROW
 PLA
 STA COL
 RTS
*
* CLRCOL : 한 바이트 폭, 8점 높이를 지운다
CLRCOL LDX #$08
CLRCOL_1 LDY #$00
 TYA
 STA (SCRPTR),Y
 INC SCRPTR+1
 INC SCRPTR+1
 INC SCRPTR+1
 INC SCRPTR+1
 DEX
 BNE CLRCOL_1
 RTS
*
* CURNEXT : 자리를 한 글자 오른쪽으로. 줄 끝이면 다음 줄로 가고 필요하면 말아 올린다
CURNEXT INC COL
 INC COL
CURNXT1 LDA COL
 CMP #$4F           ; 줄 끝인가?
 BCC NEWLINE_2
*
* NEWLINE : 다음 줄의 처음으로
NEWLINE LDA COL
 CMP #$4F           ; 줄 끝인가?
 BCS NEWLINE_1
 JSR SHOWCR
NEWLINE_1 LDA #$00
 STA COL
 INC ROW
 JSR SCRLCHK
NEWLINE_2 RTS
*
* DRAWSYL : 조합 중인 글자를 그린다. 초성 모양은 TYPE, 중성 모양은 $030E 에 따른다
* 초성을 먼저 찍고(겹치지 않게 지우며) 중성과 종성을 겹쳐 찍는다
DRAWSYL LDA #$FF
 STA OVERWR
 LDA CHO
 BMI DRAWSYL_1
 LDY #$10
 STY GLYPTR+1
 LDY #$84
 STY GLYPTR
 LDY TYPE
 LDX #$14
 JSR GLYPOFS
 JSR GLYPH
DRAWSYL_1 LDA JUNG
 BMI DRAWSYL_2
 SEC
 SBC #$20
 LDY #$0B
 STY GLYPTR+1
 LDY #$EC
 STY GLYPTR
 LDY TYPE2
 LDX #$4C
 JSR GLYPOFS
 JSR GLYPH
DRAWSYL_2 LDA JONG
 BMI DRAWSYL_3
 LDY #$1C
 STY GLYPTR+1
 LDY #$FC
 STY GLYPTR
 JSR GLYPH
DRAWSYL_3 RTS
*
* GLYPOFS : 글꼴 묶음 Y 번째의 주소를 더한다
GLYPOFS PHA
 CLC
GLYPOFS_1 DEY
 BPL GLYPOFS_2
 PLA
 RTS
GLYPOFS_2 TXA
 ADC GLYPTR
 STA GLYPTR
 LDA GLYPTR+1
 ADC #$02
 STA GLYPTR+1
 JMP GLYPOFS_1
*
* GLYPH : 글꼴 A 를 지금 자리에 찍고, 다음부터는 겹쳐 찍게 한다
GLYPH JSR GLYPH1
 LDA #$00
 STA OVERWR
 RTS
*
* GLYPH1 : 글꼴 주소 = $83/$84 + A x 32. 네 조각(좌상 우상 좌하 우하)으로 찍는다
GLYPH1 LDY #$00
 LDX #$03
 STY WORK0
 ASL A
 ROL WORK0
GLYPH1_1 ASL A
 ROL WORK0
 TAY
 ADC GLYPTR
 STA GLYPTR
 LDA WORK0
 ADC GLYPTR+1
 STA GLYPTR+1
 TYA
 DEX
 BNE GLYPH1_1
 LDY #$00
 STY GLYHALF
 STY GLYIDX
 JSR GLYPQ
 INC COL
 LDY #$01
 STY GLYIDX
 JSR GLYPQ
 DEC COL
 LDA #$80
 STA GLYHALF
 LDY #$10
 STY GLYIDX
 JSR GLYPQ
 INC COL
 LDY #$11
 STY GLYIDX
 JSR GLYPQ
 DEC COL
 RTS
*
* GLYPQ : 글꼴의 한 조각(7점 x 8줄)을 찍는다.
* $0307 음수 = 덮어쓰기, 아니면 겹쳐 찍기. $030F = $FF 이면 반전
GLYPQ JSR SCRADR
 STY SCRPTR
 STA SCRPTR+1
 CLC
 LDA SCRPTR
 ADC GLYHALF
 STA SCRPTR
 LDX #$08
GLYPQ_1 LDY GLYIDX
 CPY #$1C
 BCC GLYPQ_2
 LDA #$00
 BEQ GLYPQ_3
GLYPQ_2 JSR $0000
GLYPQ_3 EOR INVERS
 LDY #$00
 BIT OVERWR
 BMI GLYPQ_5
 BIT INVERS
 BMI GLYPQ_4
 ORA (SCRPTR),Y
 JMP GLYPQ_5
GLYPQ_4 AND (SCRPTR),Y
GLYPQ_5 STA (SCRPTR),Y
 INC GLYIDX
 INC GLYIDX
 CLC
 LDA SCRPTR+1
 ADC #$04
 STA SCRPTR+1
 DEX
 BNE GLYPQ_1
 RTS
*
* SCRADR : 줄(ROW)과 칸(COL)의 화면 주소를 Y/A 로. 짝수 칸은 보조, 홀수 칸은 주 메모리를 고른다
SCRADR LDA ROW
 CMP #$0C           ; 본문의 맨 아래를 지났나?
 BCC SCRADR_1
 LDA #$0B
SCRADR_1 ASL A
 TAX
 LDA ROWTBL+1,X
 PHA
 LDA ROWTBL,X
 PHA
 LDA COL
 AND #$01
 BEQ SCRADR_2
 STA MAINMEM
 BNE SCRADR_3
SCRADR_2 STA AUXMEM
SCRADR_3 LDA COL
 LSR A
 STA WORK0
 PLA
 CLC
 ADC WORK0
 TAY
 PLA
 RTS
*
* ROWTBL : 줄 0-11 의 화면 주소. 한 줄은 16점 높이
ROWTBL DA $2000     ; 줄 0
 DA $2100           ; 줄 1
 DA $2200           ; 줄 2
 DA $2300           ; 줄 3
 DA $2028           ; 줄 4
 DA $2128           ; 줄 5
 DA $2228           ; 줄 6
 DA $2328           ; 줄 7
 DA $2050           ; 줄 8
 DA $2150           ; 줄 9
 DA $2250           ; 줄 10
 DA $2350           ; 줄 11
*
* PUTCELL : 셀 하나(A/Y)를 찍는다. A=$FF 면 영문/특수 문자, 아니면 한글
* 네 글자마다 POLLKEY 로 키보드를 살핀다
PUTCELL PHA
 LDA POLLCNT
 CMP #$04
 BCC PUTCELL_1
 LDA #$00
 STA POLLCNT
 JSR POLLKEY
PUTCELL_1 INC POLLCNT
 PLA
 CMP #$FF
 BNE PUTHAN
 TYA
 CMP #$0D
 BEQ SHOWCR
 JSR PUTENG
 INC COL
 INC COL
 RTS
POLLCNT DFB $00
*
* SHOWCR : 줄바꿈 표시를 찍고 나머지를 지운다
SHOWCR LDA $55
 BMI CLRREST
 LDA #$FF
 JSR PUTENG
SHOWCR_1 INC COL
 INC COL
*
* CLRREST : 줄의 나머지를 지운다
CLRREST LDA COL
 CMP #$4F           ; 줄 끝인가?
 BCS CLRREST_1
 LDA #$20
 JSR PUTENG
 JMP SHOWCR_1
CLRREST_1 RTS
COLNEXT INC COL
 INC COL
 RTS
*
* PUTHAN : 조합형 코드를 자모 번호로 풀어 그린다
PUTHAN STA CELLHI
 STY CELLLO
 LDX #$FF
 STX CHO
 STX JUNG
 STX JONG
 INX
 STX TYPE
 STX TYPE2
 LSR A
 LSR A
 AND #$1F
 TAX
 LDA TBCHO,X
 STA CHO
 LDA CELLLO
 LSR A
 LSR A
 LSR A
 LSR A
 LSR A
 STA WORK0
 LDA CELLHI
 AND #$03
 ASL A
 ASL A
 ASL A
 ORA WORK0
 TAX
 LDA TBJUNG,X
 STA JUNG
 CMP #$29
 BCC PUTHAN_2
 CMP #$2E
 BCS PUTHAN_1
 LDA #$01
 STA TYPE
 BNE PUTHAN_2
*
* 초성 모양 고르기 -> NOVOW
PUTHAN_1 JSR NOVOW
 NOP
 NOP
PUTHAN_2 LDA CELLLO
 AND #$1F
 TAX
 LDA TBJONG,X
 STA JONG
 CMP #$FF
 BEQ PUTHAN_3
 CLC
 LDA TYPE
 ADC #$03
 STA TYPE
 LDA #$01
 STA TYPE2
PUTHAN_3 JSR DRAWSYL
 JMP COLNEXT
*
* TBCHO : 조합형 초성 번호 -> 자모 번호 ($FF 없음). JAMOIDX 는 거꾸로 찾는 데 쓴다
TBCHO HEX FFFF000E0809100A010211030F0B0712
 HEX 0C0D040506FFFFFFFFFFFFFFFFFFFFFF
*
* TBJUNG : 조합형 중성 번호 -> 자모 번호
TBJUNG HEX FFFFFF2021252723FFFF242628292E2F
 HEX FFFF302A2B323331FFFF2C2D3422FFFF
*
* TBJONG : 조합형 종성 번호 -> 자모 번호
TBJONG HEX FFFF000E10081112090A131415161718
 HEX 1901FF021A030F0B070C0D040506FFFF
*
* PUTS : 문자열(셀의 나열, $00 으로 끝남)을 찍는다. A/Y = 주소(상위/하위)
PUTS STA STRPTR+1
 STY STRPTR
PUTS1 LDY #$00
 LDA (STRPTR),Y
 BEQ PUTS1_1
 TAX
 INY
 LDA (STRPTR),Y
 TAY
 TXA
 JSR PUTCELL
 CLC
 LDA STRPTR
 ADC #$02
 STA STRPTR
 LDA STRPTR+1
 ADC #$00
 STA STRPTR+1
 BNE PUTS1
PUTS1_1 RTS
*
* MSGLINE : 안내줄(줄 1)에 문자열을 보인다. 자리는 그대로
MSGLINE STA STRPTR+1
 STY STRPTR
 LDA COL
 PHA
 LDA ROW
 PHA
 LDA #$01
 STA ROW
 LDA #$0A
 STA COL
 JSR PUTS1
 PLA
 STA ROW
 PLA
 STA COL
 RTS
*
* STATUS : 상태줄을 고친다. 키가 기다리고 있으면 미룬다
STATUS JSR POLLKEY
 JSR KEYPEND
 BPL STATUS_1
 RTS
STATUS_1 LDA COL
 STA STATCOL
 LDA ROW
 STA STATCOL+1
 LDA #$00
 STA ROW
 JMP STATNUM
*
* STATCOL : 상태줄을 그리는 동안 보관하는 칸, 줄
STATCOL DFB $00,$00
*
* OLDSTAT : 부르는 곳이 없다
OLDSTAT JSR KEYPEND
 BPL STATALL
 RTS
*
* STATALL : 상태줄 전체를 그린다
STATALL LDA COL
 STA STATCOL
 LDA ROW
 STA STATCOL+1
 LDA #$00
 STA ROW
 LDA #$01
 STA COL
 LDA #>M_ROW
 LDY #<M_ROW
 JSR PUTS
 LDA #$11
 STA COL
 LDA #>M_COL
 LDY #<M_COL
 JSR PUTS
 LDA #$3A
 STA COL
 LDA #>M_FREE
 LDY #<M_FREE
 JSR PUTS
 LDA #$4B
 STA COL
 LDA #>M_CHAR
 LDY #<M_CHAR
 JSR PUTS
 JSR SHOWKB1
 JSR SHOWIN1
*
* STATNUM : 행, 열, 나머지 글자 수를 고친다
STATNUM JSR SHOWPOS
 JSR SHOWFRE
 LDA STATCOL+1
 STA ROW
 LDA STATCOL
 STA COL
 RTS
M_CHAR HEX B86100   ; "자"
*
* SHOWKB : 상태줄의 한글/영문(자판) 표시를 고친다
SHOWKB LDA COL
 PHA
 LDA ROW
 PHA
 LDA #$00
 STA ROW
 JSR SHOWKB1
 PLA
 STA ROW
 PLA
 STA COL
 RTS
SHOWKB1 LDA #$21
 STA COL
*
* 상태줄의 한글/영문 표시 -> STATKB
 JMP STATKB
 HEX A6AE0003D004A91DA0AB4C231C ; V1.1 의 남은 코드 조각 (쓰지 않는다)
*
* SHOWINS : 상태줄의 삽입/겹침 표시를 고친다
SHOWINS LDA COL
 PHA
 LDA ROW
 PHA
 LDA #$00
 STA ROW
 JSR SHOWIN1
 PLA
 STA ROW
 PLA
 STA COL
 RTS
SHOWIN1 LDA #$27
 STA COL
 LDA #>M_INS
 LDY #<M_INS
 LDX INSFLG
 BNE SHOWIN1_1
 LDA #>M_OVR
 LDY #<M_OVR
SHOWIN1_1 JMP PUTS
*
* SHOWPOS : 행과 열을 센다. 앞에 센 자리에서 가까운 쪽으로만 세어 시간을 줄인다
SHOWPOS LDA POSOLD
 ORA POSOLD+1
 BNE SHOWPOS_1
 LDX #$01
 STX ROWN
 STX COLN
 DEX
 STX ROWN+1
 STX COLN+1
 LDA CUR
 STA POSOLD
 LDA CUR+1
 STA POSOLD+1       ; 명령의 피연산자를 고쳐 쓴다
 JSR SHOWROW
 JMP SHOWCOL
SHOWPOS_1 JSR CNTCOLN
 JSR SHOWCOL
 JSR CNTROWN
*
* SHOWROW : 행 번호 ($A6/$A7)
SHOWROW LDA #$05
 STA COL
 LDA ROWN+1
 LDY ROWN
 JMP PUTNUM
*
* SHOWCOL : 열 번호 ($52/$53)
SHOWCOL LDA #$15
 STA COL
 LDA COLN+1
 LDY COLN
 JSR PUTNUM
*
* SHOWFRE : 나머지 글자 수 = ($BDFF - 문서 끝) / 2
SHOWFRE LDA #$41
 STA COL
 SEC
 LDA #$FF
 SBC DEND
 STA NUMVAL
 LDA #$BD
 SBC DEND+1
 STA NUMVAL+1
 JSR DIV2
 LDA NUMVAL+1
 LDY NUMVAL
 JSR PUTNUM
 RTS
*
* PUTSPC : 빈칸을 X 개 찍는다
PUTSPC STX TMPA4
PUTSPC_1 LDA #$20
 JSR PUTCH
 DEC TMPA4
 BNE PUTSPC_1
 RTS
*
* M_ROW : 상태줄의 문자열
M_ROW HEX D097FF3A00 ; "행:"
M_COL HEX B569FF3A00 ; "열:"
M_INS HEX AC73B7B300 ; "삽입"
M_OVR HEX 8973C3B100 ; "겹침"
M_HAN HEX D0658B6900 ; "한글"
M_ENG HEX B577A28500 ; "영문"
M_FREE HEX 9061A0E1BBA1FF3A00 ; "나머지:"
*
* PUTZ : 보통 문자열(ASCII, $00 으로 끝남)을 찍는다. A/Y = 주소. 인쇄 모듈이 쓴다
PUTZ STA STRPTR+1
 STY STRPTR
 LDY #$00
PUTZ_1 LDA (STRPTR),Y
 BEQ PUTZ_2
 STY $9B
 JSR PUTCH
 LDY $9B
 INY
 BNE PUTZ_1
PUTZ_2 RTS
*
* PUTNUM : 16비트 수 A(상위)/Y(하위)를 10진수로 찍는다
PUTNUM STA NUMVAL+1
 STY NUMVAL
 LDA #$00
 STA NUMIDX
PUTNUM_1 LDA #$00
 STA NUMREM
 STA NUMREM+1
 LDX #$10
 CLC
PUTNUM_2 ROL NUMVAL
 ROL NUMVAL+1
 ROL NUMREM
 ROL NUMREM+1
 SEC
 LDA NUMREM
 SBC #$0A
 TAY
 LDA NUMREM+1
 SBC #$00
 BCC PUTNUM_3
 STY NUMREM
 STA NUMREM+1
PUTNUM_3 DEX
 BNE PUTNUM_2
 ROL NUMVAL
 ROL NUMVAL+1
 LDA NUMREM
 CLC
 ADC #$30
 LDY NUMIDX
 STA NUMBUF,Y
 INC NUMIDX
 LDA NUMVAL
 ORA NUMVAL+1
 BNE PUTNUM_1
 LDA COL
 PHA
 LDX #$05
 JSR PUTSPC
 PLA
 STA COL
 DEC NUMIDX
PUTNUM_4 LDY NUMIDX
 LDA NUMBUF,Y
 JSR PUTCH
 DEC NUMIDX
 BPL PUTNUM_4
 RTS
NUMBUF DFB $00,$00,$00,$00,$00,$00
*
* DIV2 : $E7/$E8 을 2 로 나눈다
DIV2 LDA #$00
 STA TMPA4
 LDX #$10
 ROL NUMVAL
 ROL NUMVAL+1
DIV2_1 ROL TMPA4
 LDA TMPA4
 CMP #$02
 BCC DIV2_2
 SBC #$02
 STA TMPA4
DIV2_2 ROL NUMVAL
 ROL NUMVAL+1
 DEX
 BNE DIV2_1
 RTS
*
* PUTENG : 문자 A 를 찍는다. 칸은 옮기지 않는다. $20 보다 작은 컨트롤 문자는 반전한 글자로
PUTENG PHA
 LDA #$FF
 STA OVERWR
PUTENG_1 LDA #$40
 STA GLYPTR+1
 LDA #$00
 STA GLYPTR
 PLA
 CMP #$20
 BCS PUTENG1
 ADC #$40
 TAX
 LDA INVERS
 PHA
 LDA #$FF
 STA INVERS
 TXA
 JSR PUTENG1
 PLA
 STA INVERS
 RTS
PUTENG1 CMP #$80
 BCC PUTENG1_1
 SBC #$20
PUTENG1_1 SEC
 SBC #$20
 JSR GLYPH
 RTS
*
* OLDENG : 부르는 곳이 없다
OLDENG PHA
 JMP PUTENG_1
*
* CLRMSG : 안내줄을 지운다
CLRMSG LDA COL
 PHA
 LDA ROW
 PHA
 LDA #$01
 STA ROW
 LDA #$0A
 STA COL
 JSR CLRREST
 PLA
 STA ROW
 PLA
 STA COL
 RTS
*
* PUTSAT : 문자열 앞의 두 바이트(줄, 칸)로 자리를 잡고 찍는다
PUTSAT STA STRPTR+1
 STY STRPTR
 LDY #$00
 LDA (STRPTR),Y
 STA ROW
 LDY #$01
 LDA (STRPTR),Y
 STA COL
 CLC
 LDA STRPTR
 ADC #$02
 STA STRPTR
 TAY
 LDA STRPTR+1
 ADC #$00
 STA STRPTR+1
 JMP PUTS
*
* SHOWNM : 기억한 화일명을 보이고 $0200 으로 옮긴다
SHOWNM LDY #$00
SHOWNM_1 LDA SAVNAME,Y
 BEQ SHOWNM_2
 STA INBUF,Y
 STY INPLEN
 JSR PUTCH
 LDY INPLEN
 CPY NAMELEN
 PHP
 INY
 PLP
 BCC SHOWNM_1
SHOWNM_2 INC INPLEN
 INC INPLEN
 RTS

*--------------------------------------------------------------
* ADAPT : 세벌식 390 어댑터 ($1EDD-$1FF7)
* V1.1 의 두벌식 조합기를 그대로 쓰면서, 키가 초성/중성/종성 중 무엇인지는 여기서 정한다.
* 규칙
*  1. 종성 키는 앞 글자의 받침이 된다. 붙을 글자가 없으면 낱자음으로 찍고 바로 확정한다.
*  2. 겹받침 전용 키는 초성+중성 뒤에서만 받침이 된다. 아니면 앞 글자만 확정한다.
*  3. 받침 있는 글자 뒤의 모음은 앞 글자를 확정하고 새 글자로 연다.
*     (두벌식 조합기에 그냥 넣으면 받침이 다음 글자의 초성으로 넘어간다)
*  4. 모음만 있는 글자는 조합 상태로 두어 받침이 붙을 수 있게 한다.
*  5. ㄱ 또는 ㅅ 받침에서 같은 키를 한 번 더 치면 ㄲ / ㅆ 받침이 된다.
*  6. 같은 초성을 두 번 치면 쌍자음이 된다.
*--------------------------------------------------------------
ADAPT TAY
 LDA KTBL32,Y
 BPL JAMO
*
* LIT : 그대로 찍을 문자 (공백, 숫자, 기호). 조합 중인 글자를 먼저 확정한다
LIT AND #$7F
 PHA
 JSR FLUSH0
 PLA
 JSR PUTASC
 JMP KEYRST
JAMO CMP #$20
 BCC CONS
 CMP #$40
 BCS FINAL
*
* VOWEL : 중성 키
VOWEL LDX CTC
 CPX #$03
 BCC PUT1           ; 받침이 아직 없으면 그대로 넣는다
 PHA
 JSR FLUSH0
 PLA
PUT1 JSR PUTJAMO
 JMP KEYLOOP
*
* FINAL : 종성 키. $40 을 빼면 종성 번호가 된다
FINAL SEC
 SBC #$40
 CMP #$10
 BCS FCOMP          ; $10 이상은 겹받침 전용 키
 LDX CTC
 CPX #$03
 BNE FSIMP          ; 받침이 아직 없거나 겹받침이면 해당 없음
 CMP JONG
 BNE FSIMP          ; 지금 받침과 다른 키
 CMP #$04
 BCS FSIMP
 TAX
 LDA DBLF,X         ; ㄱ(0) -> ㄲ($0E),  ㅅ(3) -> ㅆ($0F)
 CMP #$FF
 BNE FDBL
 TXA                ; 쌍받침이 없는 자음: 키 인덱스 복원
FSIMP JSR PUTJAMO
 LDA CTC
 CMP #$01
 BNE DONE
 JSR FLUSH0
DONE JMP KEYLOOP
FDBL STA JONG
 JSR REDRAW
 JMP KEYLOOP
*
* FCOMP : 겹받침 전용 키. 두 자음으로 나누어 조합기에 차례로 넣는다
FCOMP LDX CTC
 CPX #$02
 BNE FCOMP3
 SEC
 SBC #$10
 ASL A
 TAX
 LDA PAIRS+1,X
 PHA
 LDA PAIRS,X
 JSR PUTJAMO
 PLA
 JSR PUTJAMO
 JMP KEYLOOP
FCOMP3 JSR FLUSH0
 JMP KEYLOOP
*
* CONS : 초성 키. 바로 앞에 같은 초성만 있으면 쌍자음으로 바꾼다
CONS LDX CTC
 CPX #$01
 BNE CONS2
 CMP CHO
 BNE CONS2
 STA TMP
 TAX
 LDA DBL,X          ; 쌍자음 번호, $FF 이면 없음
 CMP #$FF
 BNE DBLOK
 LDA TMP
 JMP CONS2
DBLOK STA CHO
 JSR REDRAW
 JMP KEYLOOP
CONS2 LDX CTC
 CPX #$02
 BCS CFLUSH
 JMP PUT1
CFLUSH PHA
 JSR FLUSH0
 PLA
 JMP PUT1
*
* LONEV : 초성 없이 모음이 왔을 때 ($4225 에서 온다. A = 중성 번호)
* V1.1 은 모음을 바로 확정했고, 삽입 모드에서는 칸을 벌리지 않아 뒤 글자를 덮어썼다.
* 칸을 벌린 뒤 초성 없는 조합 상태로 시작한다.
LONEV PHA
 LDA #$FF
 STA CHO
 STA JUNG
 STA JONG
 LDA #$00
 STA TYPE
 LDA #$01
 STA CTC
 JSR ROOM           ; 삽입 모드이면 한 칸 벌린다
 PLA
 JSR VOWELIN
 RTS
*
* VTYPE : 중성 번호(A) -> 초성 모양(Y)
* 0 세로 모음(ㅏㅣ..), 1 가로 모음(ㅗㅜㅡ..), 2 겹모음(ㅘㅢ..)
* V1.1 은 ㅢ 를 한 번에 치는 키가 없어서 겹모음을 여기서 다루지 않았다.
VTYPE LDY #$00
 CMP #$29
 BCC VDONE
 INY
 CMP #$2E
 BCC VDONE
 INY
VDONE JMP VOWELIN_1
*
* 겹받침 키가 넣는 두 자음: ㄳ ㄵ ㄶ ㄺ ㄻ ㄼ ㄽ ㄾ ㄿ ㅀ ㅄ
PAIRS HEX 0003080708060A000A010A020A030A04
 DFB $0A,$05,$0A,$06,$02,$03
*
* 쌍받침 표: ㄱ->ㄲ, ㅅ->ㅆ
DBLF DFB $0E,$FF,$FF,$0F
*
* 쌍자음 표: ㄱㄲ ㅂㅃ ㅅㅆ ㅈㅉ ㄷㄸ
DBL HEX 0EFF110FFFFFFF12FF10FFFFFFFFFFFF
 DFB $FF,$FF,$FF
