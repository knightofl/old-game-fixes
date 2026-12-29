*==============================================================
* LITTLE STAR (작은별) V1.21 - LS.START.121
*
* 실행 주소 $0880-$13C5.  HELLO 가 BRUN 한다. 편집기가 도는 동안 늘 메모리에 있다.
*
* 들어 있는 것
*   새로 붙인 앞부분($0880)  화일 형식 변환(IMPORT), 자판 고르기(ADAPT0)
*   시작과 초기화, 다른 모듈 읽기, 키 입력과 선입력 버퍼, 명령표와 명령 실행,
*   검색어와 화일명 입력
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
* 메모리 지도
*   $0000-$0008  보조 메모리를 읽는 루틴 (AUXRD)
*   $0200-$027F  입력 버퍼 / 저장할 때의 출력 버퍼     $0280-$02FF  선입력 버퍼
*   $0300-$0330  변수     $0330-  기억한 화일명
*   $0800 검색어  $0840 치환어  $0A00-$0BFF 복구 버퍼
*   $0880-$13C5  LS.START     $13C6-$1FF7  LS.EDIT     $2000-$3FFF  배해상도 화면
*   $4000-$5F66  LS.EDIT1 (메뉴 5 를 쓰는 동안은 LS.PRT.MOD)
*   $5F67-$BDFF  문서          $BE00-$BFFF  DOS 연결부
*   $D000-$FFFF  랭귀지 카드에 DOS     보조 메모리 $0BD0-$BFFF 에 글꼴
*
* 문서의 형식: 모든 글자가 2바이트 칸(셀)
*   한글 = 표준 조합형  1 ccccc jj  jjj ttttt  (없는 자리: 초성 1, 중성 2, 종성 1)
*   영문과 기호 = $FF,코드    줄바꿈 = $FF,$0D    특수, 인쇄 제어 = $FF,$80 이상
*   문서의 끝에는 커서가 설 공백 셀을 하나 둔다
* 화일의 형식 (^O^S 로 고른다. 읽을 때는 가려서 읽는다)
*   일반      V1.1 과 같다. 셀을 그대로 쓰되 한글의 없는 자리는 0 으로 적는다
*   텍스트만  표준 조합형. 한글 2바이트, 영문과 줄바꿈 1바이트, 나머지 코드는 버린다
*==============================================================

*--------------------------------------------------------------
* 변수 (제로 페이지)
*--------------------------------------------------------------
CSWL = $36          ; DOS/모니터의 글자 출력 주소 (하위)
CSWH = $37          ; (상위)
COLN = $52          ; 상태줄의 열 번호 (2바이트)
CLICK = $56         ; 키 소리 ($FF 켬)
UNLEN = $59         ; 블럭 없음 표시 ($FF = 없음)
BLKSIZE = $76       ; 블럭의 길이, 읽은 길이 (2바이트)
WORK1 = $81         ; 잠깐 쓰는 값
GLYPTR = $83        ; 글꼴 주소 (2바이트, 보조 메모리)
SCRPTR = $85        ; 화면 주소 (2바이트)
ROW = $87           ; 화면 줄 (0 상태줄, 1 안내줄, 2-11 본문)
COL = $88           ; 화면 칸 0-78. 한 글자가 2칸
SAVROW = $89        ; 보관한 줄
SAVCOL = $8A        ; 보관한 칸
CMDKEY1 = $8B       ; 명령의 첫 키
CMDKEY2 = $8C       ; 명령의 둘째 키
PTR90 = $90         ; 작업용 셀 포인터 (2바이트)
CUR = $92           ; 커서가 있는 셀의 주소 (2바이트)
DEND = $94          ; 문서 끝 주소, 마지막 셀 다음 (2바이트)
SCRTOP = $96        ; 화면에 보이는 첫 셀 (2바이트)
INPPTR = $9C        ; 검색어 입력 버퍼의 위치 (2바이트)
TMPA4 = $A4         ; 잠깐 보관하는 주소 (2바이트)
ROWN = $A6          ; 상태줄의 행 번호 (2바이트)
CPDST = $C2         ; 복사할 곳 (2바이트)
UNDOEND = $CC       ; 복구 버퍼에 담긴 끝 (2바이트). $0A00 이면 비었음
SAVKB = $DC         ; 보관한 한글/영문 상태
SAVINS = $E2        ; 보관한 삽입 상태
HILITE = $E9        ; 블럭을 반전하여 보일지 ($FF 보임)
NAMELEN = $EC       ; 기억한 화일명의 길이
INPLEN = $ED        ; 입력한 화일명의 길이
PAGELN = $EE        ; 용지의 줄 수
TEXTLN = $EF        ; 한 페이지에 찍을 줄 수
PAPERW = $F0        ; 용지의 폭 (한글 글자 수)
TEXTW = $F1         ; 한 줄에 찍을 글자 수
COPIES = $F3        ; 인쇄 매수
PRNTYPE = $F4       ; 프린터 종류 1-3
CNT = $F6           ; 읽기: 1바이트 문자 수 / 저장: 출력 바이트 수
PTR = $F8           ; 읽기: 쓸 위치, 끝나면 새 문서 끝
DRY = $F9           ; 저장: 음수이면 길이만 센다 (쓰지 않음)
SRC = $FA           ; 원본 위치
DST = $FC           ; 읽기: 옮겨 둔 원본을 읽는 위치
END = $FE           ; 원본 끝 (미포함)

*--------------------------------------------------------------
* 변수와 버퍼
*--------------------------------------------------------------
INBUF = $0200       ; 입력 버퍼. 저장할 때는 출력 버퍼
KEYQ = $0280        ; 선입력 버퍼 128바이트
HANFLG = $0300      ; $FF 한글, 0 영문
CTC = $0303         ; 조합 상태: 0 없음 1 초성 2 초+중 3 +종성 4 겹받침
CURVIS = $0304      ; 커서가 보이는 상태인지
CHO = $0309         ; 조합 중인 초성 번호 ($FF 없음)
JUNG = $030A        ; 조합 중인 중성 번호
JONG = $030B        ; 조합 중인 종성 번호
TYPE = $030D        ; 초성 글꼴의 모양
TYPE2 = $030E       ; 중성 글꼴의 모양 (받침이 있으면 1)
INVERS = $030F      ; $FF 이면 반전하여 찍는다
INSFLG = $0313      ; 0 겹침, $FF 삽입
BLKB = $0315        ; 블럭의 첫 셀 (2바이트)
BLKE = $0317        ; 블럭의 마지막 셀 (2바이트)
FINDLEN = $0319     ; 검색어의 길이 (바이트)
REPLEN = $031A      ; 치환어의 길이 (바이트)
INPMODE = $031E     ; $FF 이면 검색어 입력 중
KBD = $0321         ; 자판: $00 세벌식 390, $80 두벌식
TXTF = $0322        ; 저장: $00 일반(V1.1 형식), $80 텍스트만(표준 조합형)
LIM = $0323         ; IMPORT 결과가 넘으면 안 되는 주소 (2바이트)
TMP8 = $0328
SAVNAME = $0330     ; 기억한 화일명

*--------------------------------------------------------------
* 하드웨어
*--------------------------------------------------------------
KBDATA = $C000      ; 키보드. 비트 7 = 키가 눌렸음
KBDSTRB = $C010     ; 키보드 비우기
SPEAKER = $C030
MAINMEM = $C054     ; 80STORE 상태에서 주 메모리의 화면
AUXMEM = $C055      ; 보조 메모리의 화면
OAPPLE = $C061      ; Open Apple
SAPPLE = $C062      ; Solid Apple
LCROM = $C081       ; ROM 으로 돌아간다
LCRAM = $C083       ; 랭귀지 카드(DOS)를 연다. 두 번 읽으면 쓰기도 된다

*--------------------------------------------------------------
* DOS 와 모니터 (랭귀지 카드의 DOS)
*--------------------------------------------------------------
FMERR = $BFF0       ; DOS 화일 관리자의 결과 코드
DOSCLRN = $E095     ; 화일명 칸을 공백으로 채운다
DOSCMD = $E180      ; DOS 명령을 실행한다 (번호는 $EA5F)
DOSCLOS = $E316     ; 화일을 닫는다
DOSREAD = $E385     ; 연 화일의 내용을 읽는다
DOSERNO = $EA5C     ; DOS 의 오류 번호
DOSCNO = $EA5F      ; 명령 번호: $32 BLOAD, $30 BSAVE
DOSPARM = $EA65     ; 준 매개변수의 표시: 1 = A, 8 = L
DOSL = $EA6C        ; L 값 (2바이트)
DOSA = $EA72        ; A 값 (2바이트)
DOSNAME = $EA75     ; 화일명 30자
SETPWRC = $FB6F     ; 모니터: 리셋 벡터 확인 값
HOME = $FC58        ; 모니터: 화면 지우기

*--------------------------------------------------------------
* 다른 화일에 있는 루틴과 자료
*--------------------------------------------------------------
EDSTART = $13C6     ; LS.EDIT: LS.EDIT 의 시작. LS.EDIT1 을 읽고 메뉴로
M_NAME = $1502      ; LS.EDIT
PUTCH = $1867       ; LS.EDIT: 영문자 A 를 지금 자리에 찍고 칸을 옮긴다
CLRROW = $196E      ; LS.EDIT: 줄 X 를 지운다
SCRADR = $1AC2      ; LS.EDIT: 줄(ROW)과 칸(COL)의 화면 주소를 Y/A 로. 짝수 칸은 보조, 홀수 칸은 주 메모리를 고른다
CLRREST = $1B39     ; LS.EDIT: 줄의 나머지를 지운다
PUTS = $1C23        ; LS.EDIT: 문자열(셀의 나열, $00 으로 끝남)을 찍는다. A/Y = 주소(상위/하위)
STATUS = $1C62      ; LS.EDIT: 상태줄을 고친다. 키가 기다리고 있으면 미룬다
SHOWKB = $1CD8      ; LS.EDIT: 상태줄의 한글/영문(자판) 표시를 고친다
SHOWINS = $1D00     ; LS.EDIT: 상태줄의 삽입/겹침 표시를 고친다
PUTSPC = $1D86      ; LS.EDIT: 빈칸을 X 개 찍는다
PUTENG = $1E4E      ; LS.EDIT: 문자 A 를 찍는다. 칸은 옮기지 않는다. $20 보다 작은 컨트롤 문자는 반전한 글자로
PUTSAT = $1E9F      ; LS.EDIT: 문자열 앞의 두 바이트(줄, 칸)로 자리를 잡고 찍는다
SHOWNM = $1EC0      ; LS.EDIT: 기억한 화일명을 보이고 $0200 으로 옮긴다
ADAPT = $1EDD       ; LS.EDIT
LIT = $1EE3         ; LS.EDIT
ENGLOOP = $4000     ; LS.EDIT1: 영문 상태. 글자는 바로 문서에 쓰고, 컨트롤 키가 오면 돌아간다
QFIND = $4090       ; LS.EDIT1
LDEND = $4096       ; LS.EDIT1
ENC = $40D5         ; LS.EDIT1
HANLOOP = $4129     ; LS.EDIT1: 한글 상태. 자모를 조합하고, 컨트롤 키가 오면 글자를 확정하고 돌아간다
KEYLOOP = $4130     ; LS.EDIT1
FLUSH0 = $416F      ; LS.EDIT1: 조합 중인 글자를 확정하여 문서에 쓰고 다음 칸으로
PUTJAMO = $420A     ; LS.EDIT1: 두벌식 조합기. A = 자모 번호, CTC = 조합 상태
TOGTXT = $4D63      ; LS.EDIT1
TAILBK = $4D7A      ; LS.EDIT1
C_HANENG = $4E9C    ; LS.EDIT1: ^@ (Solid Apple) 한글/영문 전환
C_CR = $4EAA        ; LS.EDIT1: ^M 리턴. 삽입 모드면 밀어 넣고, 겹침 모드면 그 자리에 쓴다
C_UP = $4EEB        ; LS.EDIT1: ^E 한 줄 위로
C_LEFT = $4F3C      ; LS.EDIT1: ^S 한 글자 왼쪽
C_RIGHT = $4F57     ; LS.EDIT1: ^D 한 글자 오른쪽. 문서 끝이면 공백을 덧붙이며 나아간다
C_DOWN = $4F98      ; LS.EDIT1: ^X 한 줄 아래로
C_WORDL = $4FEA     ; LS.EDIT1: ^A 한 단어 왼쪽
C_WORDR = $4FF3     ; LS.EDIT1: ^F 한 단어 오른쪽
C_PGUP = $5004      ; LS.EDIT1: ^R 앞 화면
C_PGDN = $503E      ; LS.EDIT1: ^C 다음 화면
C_LNBEG = $5073     ; LS.EDIT1: ^Q^S 줄의 왼쪽 끝
C_LNEND = $507D     ; LS.EDIT1: ^Q^D 줄의 오른쪽 끝
C_PARBEG = $5087    ; LS.EDIT1: ^Q^J 문단의 처음
C_PAREND = $5093    ; LS.EDIT1: ^Q^K 문단의 끝
C_QE = $50A2        ; LS.EDIT1: ^Q^E
C_QX = $50A5        ; LS.EDIT1: ^Q^X
C_TOP = $50A8       ; LS.EDIT1: ^Q^R 문서의 처음
C_END = $50B6       ; LS.EDIT1: ^Q^C 문서의 끝
C_MENU = $50D6      ; LS.EDIT1: ^K^D 편집을 끝내고 메뉴로. EDLOOP 의 복귀 주소를 버린다
C_INS = $50D9       ; LS.EDIT1: ^V 삽입/겹침 전환
C_NEWLN = $5130     ; LS.EDIT1: ^N 커서 자리에 새 줄을 넣는다
C_PADLN = $514C     ; LS.EDIT1: ^Q^N 줄의 나머지를 공백으로 밀어 넣는다. 많이 넣을 때 빠르다
C_DEL = $517C       ; LS.EDIT1: ^G 커서의 글자를 지운다. 지운 글자는 복구 버퍼로
C_BS = $51A2        ; LS.EDIT1: ^H, DEL 왼쪽 글자를 지운다
C_DELWRD = $51A8    ; LS.EDIT1: ^T 오른쪽 단어를 지운다
C_DELLN = $51E1     ; LS.EDIT1: ^Y 화면의 한 줄을 지운다
C_DELPAR = $521F    ; LS.EDIT1: ^Q^H 문단을 지운다
C_DELEOP = $524A    ; LS.EDIT1: ^Q^Y 커서부터 문단의 끝까지 지운다
C_QG = $53C5        ; LS.EDIT1: ^Q^G 커서 뒤의 공백을 모두 지운다
OLDFIND = $547F     ; LS.EDIT1: V1.1 의 ^Q^F. 지금은 QFIND 가 대신한다
C_REPL = $54F3      ; LS.EDIT1: ^Q^A 바꾸기. 모두 바꿀지, 하나씩 물을지 고른다
C_CTRL = $5572      ; LS.EDIT1: ^P 컨트롤 문자를 문서에 넣는다
C_HILITE = $574D    ; LS.EDIT1: ^K^H 블럭의 반전 표시를 켜고 끈다
C_BLKB = $5756      ; LS.EDIT1: ^K^B 블럭의 시작
C_BLKK = $5791      ; LS.EDIT1: ^K^K 블럭의 끝
HOOK = $58BF        ; LS.EDIT1
C_BLKC = $592D      ; LS.EDIT1: ^K^C 블럭 복사
C_BLKY = $5957      ; LS.EDIT1: ^K^Y 블럭 지움
C_BLKV = $5966      ; LS.EDIT1: ^K^V 블럭 옮김. 먼저 복사하고 원래 블럭을 지운다
C_BLKR = $5AC3      ; LS.EDIT1: ^K^R 화일을 커서 자리에 읽어 넣는다
KRFULL = $5B21      ; LS.EDIT1
C_BLKW = $5BA6      ; LS.EDIT1: ^K^W 블럭을 화일로 쓴다
C_SWAP = $5CA1      ; LS.EDIT1: ^O^W 커서의 글자와 다음 글자를 맞바꾼다
C_CASE = $5CFC      ; LS.EDIT1: ^O^Y 영문 대소문자를 바꾼다
C_CLICK = $5D27     ; LS.EDIT1: ^O^G 키 소리를 켜고 끈다
C_CLRU = $5D2E      ; LS.EDIT1: ^O^C 복구 버퍼를 비운다
C_UNDO = $5D31      ; LS.EDIT1: ^U 복구 버퍼의 내용을 커서 자리에 넣는다
TOOBIG1 = $5E49     ; LS.EDIT1
DOSERRM = $5F32     ; LS.EDIT1: 메뉴 화면에서 DOS 오류를 보인다

 ORG $0880

*--------------------------------------------------------------
* LS.START 앞에 붙인 영역 ($0880-$09FF)
* V1.1 의 LS.START 는 $0C00 부터였다. 새 루틴을 넣을 상주 공간이 필요해 화일을 앞으로
* 늘렸다. BRUN 은 화일의 첫 주소로 뛰므로 맨 앞에서 원래 시작점으로 넘긴다.
*--------------------------------------------------------------
 JMP START
*
* IMPORT : 읽어 들인 화일을 편집용 2바이트 셀로 바꾼다
* 입력  SRC = 자료 시작, END = 자료 끝(미포함), LIM = 넘으면 안 되는 주소
* 출력  C=0  PTR = 새 끝
*       C=1  자리 부족. 자료는 건드리지 않은 상태
* 옛 작은별 화일과 표준 조합형 화일을 따로 묻지 않고 바이트를 보며 가린다.
*   첫 바이트가 $01-$7F : 표준 조합형의 1바이트 문자 -> $FF 를 붙여 2바이트로
*   첫 바이트가 $80-$FF : 한글, 또는 옛 형식의 $FF,xx -> 그대로 2바이트
*   첫 바이트가 $00     : 옛 문서의 빈 셀 -> 공백
* 순서
*   (1) 1바이트 문자를 세어 늘어난 뒤의 길이를 구하고 자리를 확인한다
*   (2) 자료 전체를 늘어날 만큼 위로 옮긴다 (겹치므로 뒤에서부터)
*   (3) 앞에서부터 읽어 제자리에 셀로 쓴다. 쓰는 곳은 읽는 곳을 앞지르지 못한다
IMPORT LDA #$00
 STA CNT            ; 늘어날 바이트 수 = 1바이트 문자의 수
 STA CNT+1
 LDA SRC
 STA PTR
 LDA SRC+1
 STA PTR+1
I1 LDA PTR
 CMP END            ; 끝까지 다 셌나?
 LDA PTR+1
 SBC END+1
 BCS I2
 LDY #$00
 LDA (PTR),Y
 BMI I1P            ; $80 이상: 2바이트짜리
 BEQ I1P            ; $00: 옛 문서의 빈 셀도 2바이트
 INC CNT
 BNE I1S
 INC CNT+1
I1S LDA #$01
 BNE I1A
I1P LDA #$02        ; 2바이트 건너뛴다
I1A CLC
 ADC PTR
 STA PTR
 BCC I1
 INC PTR+1
 BNE I1
I2 CLC
 LDA END
 STA PTR
 ADC CNT            ; 새 끝 = 옛 끝 + 늘어날 수
 STA DST
 LDA END+1
 STA PTR+1
 ADC CNT+1
 STA DST+1
 LDA LIM            ; 한계와 비교
 CMP DST
 LDA LIM+1
 SBC DST+1
 BCS I2OK           ; LIM >= 새 끝 이면 들어간다
 SEC
 RTS
I2OK LDA DST
 STA END
 LDA DST+1
 STA END+1
*
* 뒤에서부터 CNT 만큼 위로 옮긴다
IMV LDA PTR
 CMP SRC            ; 처음까지 다 옮겼나?
 BNE IMV1
 LDA PTR+1
 CMP SRC+1
 BEQ I3
IMV1 LDA PTR
 BNE IMV2
 DEC PTR+1
IMV2 DEC PTR
 LDA DST
 BNE IMV3
 DEC DST+1
IMV3 DEC DST
 LDY #$00
 LDA (PTR),Y        ; 한 바이트를 위로
 STA (DST),Y
 JMP IMV
*
* 앞에서부터 셀로 만들어 쓴다
I3 LDA DST
 CMP END            ; 원본을 다 읽었나?
 LDA DST+1
 SBC END+1
 BCS IDONE
 JSR GETB           ; 첫 바이트. N/Z 로 종류를 가린다
 BMI IPAIR
 BEQ IPAIR
 TAX
 LDA #$FF           ; 1바이트 문자: $FF 를 앞에 붙인다
 BNE ISTO
IPAIR PHA
 JSR GETB
 TAX
 PLA
 BNE ICELL
 LDA #$FF
 LDX #$20           ; 빈 셀은 공백으로
ICELL CMP #$FF
 BEQ ISTO           ; $FF,xx 는 이미 셀 모양
 STA TMP8
 AND #$7C           ; 초성 자리
 BNE IC1
 LDA TMP8
 ORA #$04           ; 초성 없음: 0 -> 표준값 1
 STA TMP8
IC1 TXA
 AND #$1F           ; 종성 자리
 BNE IC2
 INX                ; 종성 없음: 0 -> 표준값 1
IC2 TXA
 AND #$E0           ; 중성의 아래 3비트
 BNE IC3
 LDA TMP8
 AND #$03           ; 중성의 위 2비트
 BNE IC3
 TXA
 ORA #$40           ; 중성 없음: 0 -> 표준값 2
 TAX
IC3 LDA TMP8
ISTO LDY #$00
 STA (PTR),Y        ; 셀의 첫 바이트
 INY
 TXA
 STA (PTR),Y
 CLC
 LDA PTR
 ADC #$02
 STA PTR
 BCC I3
 INC PTR+1
 BNE I3
IDONE CLC
 RTS
*
* GETB : 원본에서 한 바이트를 읽고 포인터를 하나 올린다. N/Z 는 읽은 값에 맞춘다
GETB LDY #$00
 LDA (DST),Y
 INC DST
 BNE GB1
 INC DST+1
GB1 CMP #$00
 RTS

*--------------------------------------------------------------
* 자판 입력
* ADAPT0 : 한글 상태에서 키 하나를 받는 곳 ($414F 에서 온다)
* 입력  A = 문자 코드($20-$7F)
* ^O^K 로 고른 자판에 따라 세벌식 어댑터(ADAPT) 또는 두벌식(DUB)으로 보낸다.
* 두벌식은 V1.1 의 조합기를 그대로 쓰되 한 가지를 고쳤다. 초성 없이 모음만 있는
* 글자 뒤의 자음은 받침이 될 수 없으므로, 모음을 확정하고 새 글자로 시작한다.
*--------------------------------------------------------------
ADAPT0 TAY
 BIT KBD            ; 비트 7 이 서 있으면 두벌식
 BMI DUB
 TYA
 JMP ADAPT
DUB LDA DTBL-32,Y   ; 두벌식 자판표에서 자모 번호
 BPL DUB1
 JMP LIT            ; $80 이상은 그대로 찍을 문자
DUB1 CMP #$20
 BCS DUB2           ; 모음은 바로 조합기로
 LDX CTC            ; 초성 없는 모음 뒤의 자음은 받침이 아니라 새 글자
 CPX #$02           ; 초+중 상태인데
 BNE DUB2
 LDX CHO
 INX                ; 초성이 $FF(없음)이면
 BNE DUB2
 PHA
 JSR FLUSH0         ; 모음을 먼저 확정한다
 PLA
DUB2 JSR PUTJAMO
 JMP KEYLOOP

*--------------------------------------------------------------
* 화일 읽기의 마무리
* KRFIN : ^K^R 블럭 읽기 뒤처리
* 입력  X/Y = 읽은 바이트 수. 자료는 커서 자리에, 뒤쪽 문서는 $C2/$C3 에 밀려 있다
* 출력  $76/$77 = 셀로 바꾼 뒤의 길이
* 표준 조합형은 늘어나므로, 밀어 둔 뒤쪽 문서에 닿으면 되돌리고 "메모리 부족"으로 끝낸다.
*--------------------------------------------------------------
KRFIN LDA CUR
 STA SRC
 LDA CUR+1
 STA SRC+1
 LDA CPDST
 STA LIM            ; 뒤쪽 문서를 침범하지 않게
 LDA CPDST+1
 STA LIM+1
 JSR IMPLEN
 BCS KRBIG
 SEC
 LDA PTR
 SBC CUR            ; 셀로 바꾼 길이
 STA BLKSIZE
 LDA PTR+1
 SBC CUR+1
 STA BLKSIZE+1
 RTS
KRBIG JSR TAILBK    ; 밀어 둔 뒤쪽을 제자리로
 PLA
 PLA
 JMP KRFULL
*
* IMPLEN : 길이(X/Y)로 END 를 계산하고 IMPORT 로 간다
IMPLEN CLC
 TXA
 ADC SRC
 STA END
 TYA
 ADC SRC+1
 STA END+1
 JMP IMPORT
*
* LDFIN : 메뉴 3(가져옴)과 7(합침)의 뒤처리
* 입력  SRC = 자료 시작, X/Y = 읽은 바이트 수
* 너무 크면 부른 곳을 건너뛰어 원본의 "화일이 너무 큼" 안내($5E49)로 간다.
LDFIN LDA #$F8      ; 한계 $BDF8: 끝 셀이 들어갈 자리를 남긴다
 STA LIM
 LDA #$BD
 STA LIM+1
 JSR IMPLEN
 BCS LDBIG
 LDA PTR
 STA DEND           ; 새 문서 끝
 LDA PTR+1
 STA DEND+1
 JMP LDEND
LDBIG PLA
 PLA
 JMP TOOBIG1

*--------------------------------------------------------------
* 시작할 때 한 번만 쓰는 부분
* 복구 버퍼($0A00-)에 두었다. 편집을 시작하면 지워져도 된다.
* 처음부터 두벌식으로 쓰려면 INIT0 첫 줄을 LDA #$80 으로 바꾼다.
* 시작할 때 한 번: 기본 자판
*--------------------------------------------------------------
INIT0 LDA #$00      ; 기본 자판. $80 으로 바꾸면 두벌식으로 시작한다
 STA KBD            ; $00 세벌식 390, $80 두벌식
 LDA #$00
 STA TXTF           ; 일반 저장
 JMP INITALL        ; 원래의 초기화로
 DS $0C00-*         ; 빈자리
*
* START : 프로그램의 시작. 화면을 지우고, 보조 메모리를 읽는 짧은 루틴(AUXRD)을 제로 페이지 $00 으로 옮긴다
START JSR HOME
 LDY #$00
START_1 LDA AUXRD,Y
 BEQ START_2
 HEX 990000         ; STA $0000 (3바이트)
 INY
 BNE START_1

*--------------------------------------------------------------
* LS.START / LS.EDIT 의 작은 수정
* 시작할 때 INIT0 를 거쳐 원래의 초기화로 간다.
*--------------------------------------------------------------
START_2 JSR INIT0
 JSR CLRNAME
*
* RELOAD : 배해상도 화면을 켜고 LS.EDIT 를 읽어 메뉴로 간다. 인쇄가 끝났을 때도 여기로 돌아와 다시 읽는다
RELOAD JSR GRON
 JSR CLS
 JSR LDEDIT
 JMP EDSTART
*
* RUNPRT : 메뉴 5. 인쇄 모듈을 $4000 에 읽어 실행하고, 끝나면 편집기를 다시 읽는다
RUNPRT JSR LDPRT
 JSR ENGLOOP
 JMP RELOAD
*
* AUXRD : 보조 메모리에서 글꼴 한 바이트를 읽는다. $00 에 옮겨 놓고 JSR $0000 으로 부른다.
* (RAMRD 를 켜면 $0200 위가 모두 보조 메모리로 바뀌므로 제로 페이지에 있어야 한다)
AUXRD STA $C003     ; 보조 메모리를 읽는다
 LDA (GLYPTR),Y
 STA $C002          ; 주 메모리를 읽는다
 RTS
 HEX 00             ; 빈자리
*
* LDEDIT1 : LS.EDIT1.121 을 $4000 에 읽는다
LDEDIT1 JSR NMEDIT1
 LDA #$00
 LDY #$40
 JMP BLOAD
*
* LDEDIT : LS.EDIT.121 을 $13C6 에 읽는다
LDEDIT JSR NMEDIT
 LDA #$C6
 LDY #$13
*
* BLOAD : 이름이 준비된 화일을 A(하위)/Y(상위) 주소에 읽는다. $EA5F 는 DOS 명령 번호, $EA65 는 매개변수 표시이다
BLOAD STA DOSA
 STY DOSA+1
BLOAD1 LDA #$32
 STA DOSCNO
 LDA #$01
 STA DOSPARM
 JSR DOSCMD
 JSR DOSREAD
 LDA FMERR
 BEQ BLOAD1_1
 JMP NOMAST
BLOAD1_1 BIT LCROM
 RTS
*
* NOMAST : 화일이 없으면 마스터 디스켓을 넣으라고 안내하고 다시 읽는다
NOMAST LDX #$0B
 JSR CLRROW
 LDA #>M_MASTER
 LDY #<M_MASTER
 JSR PUTSAT
 JSR WAITKEY
 JMP BLOAD1
M_MASTER DFB $0B,$07 ; 줄, 칸
 HEX A060AF60C8E0FF2097A0AF60C555B769 ; "마스터 디스켓을 넣은 후 리턴 키를 누르십시오."
 HEX FF2090FDB765FF20D280FF209FA0C8E5
 HEX FF20C7A09F69FF2092809F60AFB3AFA0
 HEX B5A0FF2E00
*
* LDPRT : LS.PRT.MOD.121 을 $4000 에 읽는다
LDPRT JSR NMPRT
 LDA #$00
 LDY #$40
 JMP BLOAD
*
* NMEDIT1 : 읽을 화일 이름 = LS.EDIT1.121
NMEDIT1 LDA #<N_EDIT1
 LDY #>N_EDIT1
 JMP SETNAME
*
* NMEDIT : 읽을 화일 이름 = LS.EDIT.121
NMEDIT LDA #<N_EDIT
 LDY #>N_EDIT
*
* SETNAME : A/Y 의 문자열을 DOS 의 화일명 칸($EA75)에 옮긴다. 주소는 아래 LDA 의 피연산자에 직접 써 넣는다
SETNAME STA SETNAME_1+1 ; 명령의 피연산자를 고쳐 쓴다
 STY SETNAME_1+2    ; 명령의 피연산자를 고쳐 쓴다
 JSR DOSPREP
 LDY #$00
SETNAME_1 LDA N_EDIT,Y
 BEQ SETNAME_2
 STA DOSNAME,Y
 INY
 BNE SETNAME_1
SETNAME_2 RTS
N_EDIT HEX CCD3AEC5C4C9D4AEB1B2B100 ; "LS.EDIT.121"
N_EDIT1 HEX CCD3AEC5C4C9D4B1AEB1B2B100 ; "LS.EDIT1.121"
*
* NMPRT : 읽을 화일 이름 = LS.PRT.MOD.121
NMPRT LDA #<N_PRT
 LDY #>N_PRT
 JMP SETNAME
N_PRT HEX CCD3AED0D2D4AECDCFC4AEB1B2B100 ; "LS.PRT.MOD.121"
*
* DOSPREP : DOS 를 부를 준비. 랭귀지 카드를 열고 화일명과 매개변수를 비운다
DOSPREP BIT LCRAM
 BIT LCRAM
 JSR DOSCLRN
 LDA #$00
 STA $EA51
 STA $EA52
 STA $EA74
 STA $EA66
 STA DOSL
 STA DOSL+1
 STA $EA63
 STA $EA70
 STA $EA71
 STA $DCD3
 RTS
*
* INITVAR : DOS 의 출력을 편집기 화면으로 돌리고(COUTV), DOS 를 몇 곳 고치고, 편집기의 변수를 초기화한다
INITVAR LDA #$18
 STA CSWH
 LDA #$36
 STA CSWL
 LDA #$A2
 STA $03F2
 LDA #$17
 STA $03F3
 JSR SETPWRC
 JSR $03EA
 BIT LCRAM
 BIT LCRAM
 LDA #$60
 STA $E6D5
 LDA #$09
 STA $EDA4
 LDA #$08
 STA $EE3D
 LDA #$EE
 STA $EE3A
 LDA #$0E
 STA $EE3B
 LDA #$01
 JSR $E25D
 LDA #$4C
 STA $E382
 BIT LCROM
 LDA #$FF
 STA HANFLG
 STA $0310
 STA HILITE
 STA UNLEN
 LDA #$00
 STA TYPE
 STA TYPE2
 STA CTC
 STA INPMODE
 STA $54
 LDA #$20
 STA $0301
 LDA #$FF
 STA CHO
 STA JUNG
 STA JONG
 LDA #$00
 STA INSFLG
 STA $031D
 STA $0314
 STA INVERS
 STA BLKB
 STA BLKB+1
 STA BLKE
 STA BLKE+1
 STA FINDLEN
 STA REPLEN
 LDA #$FF
 STA CLICK
 LDA #$34
 STA PAGELN
 LDA #$32
 STA TEXTLN
 LDA #$3C
 STA PAPERW
 LDA #$3A
 STA TEXTW
 LDA #$02
 STA $F2
 LDA #$01
 STA COPIES
 LDA #$01
 STA PRNTYPE
 RTS
*
* INITALL : 변수, 복구 버퍼, 문서, 키보드 버퍼를 모두 초기화한다
INITALL JSR INITVAR
 JSR CLRUNDO
 JSR NEWDOC
 JSR CLRQ
 RTS
*
* NEWDOC : 문서를 비운다. 문서는 공백 셀 하나로 시작한다
NEWDOC LDA #$67
 STA PTR90
 STA SCRTOP
 STA DEND
 STA CUR
 STA BLKB
 STA BLKE
 LDA #$5F
 STA PTR90+1
 STA SCRTOP+1
 STA DEND+1
 STA CUR+1
 STA BLKB+1
 STA BLKE+1
 LDY #$00
 LDA #$FF
 STA (CUR),Y
 INY
 LDA #$20
 STA (CUR),Y
 CLC
 LDA CUR
 ADC #$02
 STA DEND
 LDA CUR+1
 ADC #$00
 STA DEND+1
 LDX #$01
 STX COLN
 STX ROWN
 DEX
 STX COLN+1
 STX ROWN+1
 SEC
 LDA #$BD
 SBC #$5F
 TAX
 LDA #$00
*
* 문서를 $00 으로 지우는 루프. 첫 셀(공백)은 남긴다. V1.1 은 첫 셀까지 $00 으로 덮었다
 LDY #$02           ; 첫 셀(공백)은 남기고 지운다
 NOP
 NOP
 NOP
 NOP
 NOP
 NOP
 NOP
NEWDOC_1 STA (PTR90),Y
 INY
 BNE NEWDOC_1
 INC PTR90+1
 DEX
 BNE NEWDOC_1
*
* 지우기 루프의 끝 -> CLR2
 JMP CLR2
*
* CLRUNDO : 복구 버퍼를 비운다 (^O^C 도 여기를 쓴다)
CLRUNDO LDA #$00
 STA UNDOEND
 LDA #$0A
 STA UNDOEND+1
 RTS
*
* CLRNAME : 기억한 화일명을 지운다
CLRNAME LDY #$28
CLRNAME_1 LDA #$00
 STA SAVNAME,Y
 DEY
 BNE CLRNAME_1
 LDA #$00
 STA NAMELEN
 RTS
*
* GRON : 배해상도 그래픽 화면을 켠다 (80STORE, HIRES, 80칸, AN3)
GRON STA $C050      ; 그래픽 화면
 STA $C001          ; 80STORE 켬
 STA $C057          ; HIRES
 STA $C052          ; 화면 전체
 STA $C00D          ; 80칸 켬
 STA $C05E          ; 배해상도 켬
 RTS
*
* FILLSCR : 화면 전체(주/보조 메모리의 $2000-$3FFF)를 0 으로 채운다
FILLSCR LDA #$00
 STA SCRPTR
 LDA #$20
 STA SCRPTR+1
 LDY #$00
 TYA
FILLSCR_1 STA MAINMEM
 STA (SCRPTR),Y
 STA AUXMEM
 STA (SCRPTR),Y
 INC SCRPTR
 BNE FILLSCR_1
 INC SCRPTR+1
 LDX SCRPTR+1
 CPX #$40
 BNE FILLSCR_1
 RTS
*
* CLS : 화면을 지우고 줄과 칸을 0 으로 한다
CLS LDA #$00
 JSR FILLSCR
 LDA #$00
 STA COL
 STA ROW
 RTS
*
* EDKEY : 편집 중의 키 입력. 상태줄을 고치고 선입력 버퍼나 키보드에서 한 키를 받는다
EDKEY JSR STATUS
 JSR QGET
 PHA
 BIT CURVIS
 BPL EDKEY_1
 JSR INVCUR
 LDA #$00
 STA CURVIS
EDKEY_1 PLA
 RTS
*
* KEYCLK : 키 하나를 받고, ^O^G 로 켜져 있으면 딸깍 소리를 낸다
* Open Apple 과 함께 친 글자는 비트 7 을 남겨 특수 문자로 만든다
KEYCLK JSR KEYCUR
 PHA
 LDA CLICK
 BEQ KEYCLK_4
 LDX #$80
KEYCLK_1 BIT SPEAKER
 LDA #$04
 SEC
KEYCLK_2 PHA
KEYCLK_3 SBC #$01
 BNE KEYCLK_3
 PLA
 SBC #$01
 BNE KEYCLK_2
 DEX
 BNE KEYCLK_1
KEYCLK_4 PLA
 CMP #$A0
 BCC KEYCLK_5
 BIT OAPPLE
 BMI KEYCLK_6
KEYCLK_5 AND #$7F
KEYCLK_6 RTS
*
* WAITKEY : 커서 없이 키 하나를 기다린다
WAITKEY LDA KBDATA  ; 80STORE 끔
 BPL WAITKEY
 STA KBDSTRB
 AND #$7F
 RTS
*
* KEYCUR : 커서를 보이며 키를 기다린다. Solid Apple 을 눌렀다 떼면 0(^@, 한글/영문)을 돌려준다
KEYCUR BIT CURVIS
 BMI KEYCUR_1
 LDA #$FF
 STA CURVIS
 JSR INVCUR
KEYCUR_1 BIT KBDATA ; 80STORE 끔
 BMI KEYCUR_2
 LDA SOLID0
 STA SOLID0+1       ; 명령의 피연산자를 고쳐 쓴다
 LDA SAPPLE
 STA SOLID0
 BPL KEYCUR_1
 BIT SOLID0+1
 BMI KEYCUR_1
 BPL KEYCUR_3
KEYCUR_2 LDA KBDATA ; 80STORE 끔
 HEX 2C             ; BIT 명령: 다음 명령을 건너뛰게 한다
KEYCUR_3 LDA #$00
 STA KBDSTRB
 PHA
 BIT CURVIS
 BPL KEYCUR_4
 JSR INVCUR
KEYCUR_4 LDA #$00
 STA CURVIS
 PLA
 RTS
*
* SOLID0 : Solid Apple 의 지금 상태와 앞 상태
SOLID0 DFB $00,$00
*
* INVCUR : 커서 자리를 반전한다. 두 번 부르면 원래대로 돌아온다
INVCUR JSR SCRADR
 STY SCRPTR
 STA SCRPTR+1
 PHA
 JSR INVHALF
 PLA
 STA SCRPTR+1
 CLC
 LDA SCRPTR
 ADC #$80
 STA SCRPTR
*
* INVHALF : 커서의 위 절반(8줄)을 반전한다. 주/보조 메모리의 한 바이트씩
INVHALF LDX #$08
 LDY #$00
INVHALF_1 LDA MAINMEM
 LDA (SCRPTR),Y
 EOR #$FF
 STA (SCRPTR),Y
 LDA AUXMEM
 LDA (SCRPTR),Y
 EOR #$FF
 STA (SCRPTR),Y
 CLC
 LDA SCRPTR+1
 ADC #$04
 STA SCRPTR+1
 DEX
 BNE INVHALF_1
 RTS
*
* KEYPEND : 키가 기다리고 있는지 본다. N=1 이면 있음. 레지스터를 지킨다
KEYPEND PHA
 TXA
 PHA
 TYA
 PHA
 LDA QHEAD
 CMP QTAIL
 BNE KEYPEND_1
 LDA #$00
 HEX 2C             ; BIT 명령: 다음 명령을 건너뛰게 한다
KEYPEND_1 LDA #$FF
 STA KEYPFLG
 PLA
 TAY
 PLA
 TAX
 PLA
 BIT KEYPFLG
 RTS
KEYPFLG DFB $00
*
* CLRQ : 선입력 버퍼를 비운다
CLRQ LDA #$00
 STA QTAIL
 STA QHEAD
 RTS
*
* POLLKEY : 키가 눌렸으면 선입력 버퍼에 넣는다. 모든 레지스터를 지킨다.
* 오래 걸리는 루틴들이 틈틈이 불러 키를 놓치지 않게 한다
POLLKEY PHP
 PHA
 TXA
 PHA
 TYA
 PHA
 JSR POLLK
 PLA
 TAY
 PLA
 TAX
 PLA
 PLP
 RTS
*
* POLLK : POLLKEY 의 본체. ESC 는 버퍼를 비운다
POLLK LDX QHEAD
 JSR QNEXT
 CPX QTAIL
 BEQ POLLK_3
 LDA KBDATA         ; 80STORE 끔
 BPL POLLK_3
 STA KBDSTRB
 CMP #$9B           ; ESC
 BEQ CLRQ
 CMP #$A0
 BCC POLLK_1
 BIT OAPPLE
 BMI POLLK_2
POLLK_1 AND #$7F

*--------------------------------------------------------------
* 키보드 선입력 버퍼 옮기기
* V1.1 은 $1006-$1105 의 256바이트를 썼다. $0280 의 128바이트로 옮기고,
* 비운 자리를 자주 부르는 새 루틴의 상주 공간으로 쓴다.
*--------------------------------------------------------------
POLLK_2 STA KEYQ,X
 STX QHEAD
POLLK_3 RTS
*
* QNEXT : 버퍼 위치를 하나 올린다. 끝이면 처음으로
QNEXT INX
 CPX #$80           ; 버퍼 끝에서 처음으로 돌아간다
 BNE POLLK_3
 LDX #$00
 RTS
*
* QGET : 선입력 버퍼에서 한 키를 꺼낸다. 비었으면 KEYCLK 로 기다린다
QGET TXA
 PHA
 TYA
 PHA
 LDX QTAIL
 CPX QHEAD
 BEQ QGET_2
QGET_1 JSR QNEXT
 LDA KEYQ,X
 STA QKEY
 STX QTAIL
 JMP QGET_3
QGET_2 JSR KEYCLK
 STA QKEY
QGET_3 PLA
 TAY
 PLA
 TAX
 LDA QKEY
 RTS
QKEY DFB $00
QHEAD DFB $00
QTAIL DFB $00
*
* 두벌식 자판표 ($20-$7F). 값은 자모 번호, $80 이상이면 그대로 찍을 문자.
* V1.1 은 Shift 와 함께 누른 뜻 없는 키(Shift+ㅁ 등)를 빈칸으로 찍었다.
* Shift 없이 친 것과 같게 채웠다.
DTBL DFB $A0,$A1,$A2,$A3,$A4,$A5,$A6,$A7 ; "!"#$%&'"
 DFB $A8,$A9,$AA,$AB,$AC,$AD,$AE,$AF ; "()*+,-./"
 DFB $B0,$B1,$B2,$B3,$B4,$B5,$B6,$B7 ; "01234567"
 DFB $B8,$B9,$BA,$BB,$BC,$BD,$BE,$BF ; "89:;<=>?"
 DFB $C0,$01,$2C,$0C,$0B,$10,$0A,$06 ; "@ABCDEFG"
 DFB $29,$25,$23,$20,$22,$2D,$2B,$27 ; "HIJKLMNO"
 DFB $28,$11,$0E,$08,$0F,$26,$05,$12 ; "PQRSTUVW"
 DFB $04,$2A,$0D,$DB,$DC,$DD,$DE,$DF ; "XYZ[\]^_"
 DFB $E0,$01,$2C,$0C,$0B,$09,$0A,$06 ; "`abcdefg"
 DFB $29,$25,$23,$20,$22,$2D,$2B,$21 ; "hijklmno"
 DFB $24,$02,$00,$08,$03,$26,$05,$07 ; "pqrstuvw"
 DFB $04,$2A,$0D,$FB,$FC,$FD,$FE,$FF ; "xyz{|}~"
*
* CLR2 : 문서 지움($0DF4)의 마지막. 블럭 표시를 "없음"으로 놓는다
* 끝 = 시작-2 이면 "블럭 없음"이다. V1.1 처럼 끝 = 시작 으로 두면, 한 글자 블럭을
* 잡을 수 있게 고친 CHKBLK 이 문서의 첫 글자를 블럭으로 본다.
CLR2 STA (PTR90),Y
 LDA #$65
 STA BLKE           ; 시작 $5F67, 끝 $5F65
 LDA #$FF
 STA UNLEN
 RTS
*
* STATKB : 상태줄에 "영문" / "세벌" / "두벌"을 표시한다. 문자열은 셀의 나열, $00 으로 끝난다
STATKB LDY #$AB     ; 원래의 "영문" 문자열 $1DAB
 LDA #$1D
 LDX HANFLG         ; 0 이면 영문 상태
 BEQ STGO
 LDA #>S390
 LDY #<S390
 BIT KBD
 BPL STGO
 LDY #<S2BUL
STGO JMP PUTS
S390 HEX AD41A4E900 ; "세벌"
S2BUL HEX 9681A4E900 ; "두벌"
*
* TOGKB : ^O^K 자판 전환. 상태줄을 다시 그린다
TOGKB LDA KBD
 EOR #$80
 STA KBD
 JMP SHOWKB
*
* NOVOW : 저장된 글자를 다시 그릴 때 초성 모양 고르기
* V1.1 은 모음 없는 낱자음을 칠 때는 모양 0, 다시 그릴 때는 모양 2 로 그려서
* 화면이 바뀔 때 낱자음의 모양이 달라졌다. 모음이 없으면 0 을 쓴다.
NOVOW CMP #$FF
 BEQ NV1
 LDA #$02
 STA TYPE
NV1 RTS
*
* LIMN : 화일명 입력을 30자로 제한한다
* V1.1 은 제한이 없어 DOS 의 화일명 칸(30자)을 넘겨 쓸 수 있었다.
LIMN LDY INPLEN
 CPY #$1E
 BCS LIMR
 STA INBUF,Y
 RTS
LIMR PLA
 PLA
 JMP INPNAME_1      ; 그 키를 버리고 다음 키로
*
* BSP : 검색어 입력에서 백스페이스를 누르면 지운 글자를 화면에서도 지운다
BSP DEC COL
 DEC COL
 LDA #$20
 JSR PUTENG
 JMP INPCELL_1
*
* OPEN : 화일을 연다. 결과는 A 와 FMERR (0 = 정상)
* $E180 은 DOS 명령을 실행하고, $EA5C 는 DOS 의 오류 번호이다. 화일 관리자가 정상을
* 돌려줘도(예: 화일 종류가 다름) DOS 오류가 있으면 화일을 닫고 그 번호를 돌려준다.
OPEN LDA #$00
 STA DOSERNO
 STA FMERR
 JSR DOSCMD
 LDA FMERR
 BNE OP1
 LDA DOSERNO
 BEQ OP1
 PHA
 JSR DOSCLOS        ; 열려 있는 화일을 닫는다
 PLA
 STA FMERR
OP1 RTS
*
* LDOPEN : 메뉴 3, 7 의 열기. 오류이면 부른 곳을 건너뛰고 안내만 한다
* V1.1 은 열기 전에 문서부터 지워서, 이름을 잘못 치면 쓰던 문서를 잃었다.
LDOPEN JSR OPEN
 BEQ OP1
 PLA
 PLA
 JMP DOSERRM
*
* EXLEN : 저장 준비
* 입력  SVS = 시작, END = 끝
* BSAVE 는 화일 앞에 길이를 먼저 쓴다. ENC 를 "세기만" 상태로 한 번 돌려 바뀐 뒤의
* 길이를 구해 DOS($EA6C/6D)에 넣고, 본문 쓰기를 STREAM 으로 돌린다.
EXLEN LDA #$80
 STA DRY            ; 세기만 한다
 LDA #$00
 STA CNT
 STA CNT+1
 JSR ENC
 LDA CNT
 STA DOSL           ; BSAVE 의 L 값
 LDA CNT+1
 STA DOSL+1
 JMP HOOK
 HEX 00             ; 빈자리
*
* DOCMD : 명령 실행. A = 컨트롤 키
* 명령표(CMDKEY)에서 키를 찾는다. 두 키짜리 명령이면 안내줄에 첫 키를 보이고
* 둘째 키를 받는다. 찾은 루틴은 주소-1 을 스택에 넣고 RTS 로 부른다
DOCMD STA CMDKEY1
 JSR SAVXY
 LDX #$00
DOCMD_1 TXA
 PHA
 ASL A
 TAX
 LDA CMDKEY,X
 CMP #$FF
 BEQ DOCMD_2
 CMP CMDKEY1
 BEQ DOCMD_4
 PLA
 TAX
 INX
 BNE DOCMD_1
DOCMD_2 PLA
DOCMD_3 JSR CLRCMD
 JMP RSTXY
DOCMD_4 LDA CMDKEY+1,X
 BNE DOCMD_6
DOCMD_5 PLA
 ASL A
 TAX
 LDA CMDADR+1,X
 PHA
 LDA CMDADR,X
 PHA
 JMP DOCMD_3
DOCMD_6 STA WORK1
 LDA #$00
 STA COL
 LDA #$01
 STA ROW
 LDA CMDKEY1
 JSR SHOWCTL
 JSR EDKEY
 AND #$1F
 STA CMDKEY2
 PHA
 JSR SHOWCTL
 PLA
 CMP WORK1
 BEQ DOCMD_10
 JMP DOCMD_8
DOCMD_7 TXA
 PHA
 ASL A
 TAX
 LDA CMDKEY,X
 CMP #$FF
 BEQ DOCMD_2
 CMP CMDKEY1
 BEQ DOCMD_9
DOCMD_8 PLA
 TAX
 INX
 BNE DOCMD_7
 BEQ DOCMD_2
DOCMD_9 LDA CMDKEY+1,X
 BEQ DOCMD_10
 CMP CMDKEY2
 BNE DOCMD_8
 BEQ DOCMD_10
DOCMD_10 JSR CLRCMD
 JMP DOCMD_5
*
* SHOWCTL : 컨트롤 키를 ^X 모양으로 보인다
SHOWCTL PHA
 LDA #$5E
 JSR PUTCH
 PLA
 ORA #$40
 JSR PUTCH
 RTS
*
* CLRCMD : 안내줄의 명령 표시를 지운다
CLRCMD LDA #$00
 STA COL
 LDA #$01
 STA ROW
 LDX #$04
 JMP PUTSPC         ; 빈칸 넷. V1.1 은 PUTCH 를 네 번 불렀다
*
* RSTXY : 보관한 칸과 줄을 되돌린다
RSTXY LDA SAVCOL
 STA COL
 LDA SAVROW
 STA ROW
 RTS
 DS $11AE-*         ; SAVXY 의 주소는 다른 모듈이 쓰므로 그대로 둔다
*
* SAVXY : 화면 칸과 줄을 보관한다
SAVXY LDA COL
 STA SAVCOL
 LDA ROW
 STA SAVROW
 RTS
*
* CMDKEY : 명령표. 키 두 개씩, 둘째가 0 이면 한 키짜리 명령이다. $FF 로 끝난다.
* 실행 주소-1 이 CMDADR 부터 같은 순서로 있다.
* V1.1 에는 빈자리가 없었다. 첫 항목(^@)과 DEL 항목의 처리를 DISP 로 옮긴 두 자리에
* ^O^K 와 ^O^S 를 넣고, CLRCMD 를 줄여 만든 자리에 ^O^H 를 더했다.
CMDKEY DFB $0F,$0B  ; ^O ^K  TOGKB
 DFB $0D,$00        ; ^M  C_CR
 DFB $05,$00        ; ^E  C_UP
 DFB $13,$00        ; ^S  C_LEFT
 DFB $04,$00        ; ^D  C_RIGHT
 DFB $18,$00        ; ^X  C_DOWN
 DFB $01,$00        ; ^A  C_WORDL
 DFB $06,$00        ; ^F  C_WORDR
 DFB $12,$00        ; ^R  C_PGUP
 DFB $03,$00        ; ^C  C_PGDN
 DFB $11,$0A        ; ^Q ^J  C_PARBEG
 DFB $11,$0B        ; ^Q ^K  C_PAREND
 DFB $11,$13        ; ^Q ^S  C_LNBEG
 DFB $11,$04        ; ^Q ^D  C_LNEND
 DFB $11,$05        ; ^Q ^E  C_QE
 DFB $11,$18        ; ^Q ^X  C_QX
 DFB $11,$12        ; ^Q ^R  C_TOP
 DFB $11,$03        ; ^Q ^C  C_END
 DFB $16,$00        ; ^V  C_INS
 DFB $08,$00        ; ^H  C_BS
 DFB $0F,$13        ; ^O ^S  TOGTXT
 DFB $07,$00        ; ^G  C_DEL
 DFB $14,$00        ; ^T  C_DELWRD
 DFB $0E,$00        ; ^N  C_NEWLN
 DFB $11,$08        ; ^Q ^H  C_DELPAR
 DFB $19,$00        ; ^Y  C_DELLN
 DFB $11,$19        ; ^Q ^Y  C_DELEOP
 DFB $11,$0E        ; ^Q ^N  C_PADLN
 DFB $11,$07        ; ^Q ^G  C_QG
 DFB $0B,$04        ; ^K ^D  C_MENU
 DFB $0B,$02        ; ^K ^B  C_BLKB
 DFB $0B,$0B        ; ^K ^K  C_BLKK
 DFB $0B,$03        ; ^K ^C  C_BLKC
 DFB $0B,$16        ; ^K ^V  C_BLKV
 DFB $0B,$19        ; ^K ^Y  C_BLKY
 DFB $0B,$08        ; ^K ^H  C_HILITE
 DFB $0B,$12        ; ^K ^R  C_BLKR
 DFB $0B,$17        ; ^K ^W  C_BLKW
 DFB $11,$06        ; ^Q ^F  QFIND
 DFB $11,$01        ; ^Q ^A  C_REPL
 DFB $0C,$00        ; ^L  5482
 DFB $15,$00        ; ^U  C_UNDO
 DFB $0F,$17        ; ^O ^W  C_SWAP
 DFB $0F,$19        ; ^O ^Y  C_CASE
 DFB $0F,$03        ; ^O ^C  C_CLRU
 DFB $0F,$07        ; ^O ^G  C_CLICK
 DFB $10,$00        ; ^P  C_CTRL
 DFB $0F,$08        ; ^O ^H  C_HANENG
CMDKEND DFB $FF
*
* CMDADR : 명령 루틴의 주소-1. CMDKEY 와 같은 순서
CMDADR DA TOGKB-1
 DA C_CR-1
 DA C_UP-1
 DA C_LEFT-1
 DA C_RIGHT-1
 DA C_DOWN-1
 DA C_WORDL-1
 DA C_WORDR-1
 DA C_PGUP-1
 DA C_PGDN-1
 DA C_PARBEG-1
 DA C_PAREND-1
 DA C_LNBEG-1
 DA C_LNEND-1
 DA C_QE-1
 DA C_QX-1
 DA C_TOP-1
 DA C_END-1
 DA C_INS-1
 DA C_BS-1
 DA TOGTXT-1
 DA C_DEL-1
 DA C_DELWRD-1
 DA C_NEWLN-1
 DA C_DELPAR-1
 DA C_DELLN-1
 DA C_DELEOP-1
 DA C_PADLN-1
 DA C_QG-1
 DA C_MENU-1
 DA C_BLKB-1
 DA C_BLKK-1
 DA C_BLKC-1
 DA C_BLKV-1
 DA C_BLKY-1
 DA C_HILITE-1
 DA C_BLKR-1
 DA C_BLKW-1
 DA QFIND-1
 DA C_REPL-1
 DA OLDFIND+3-1
 DA C_UNDO-1
 DA C_SWAP-1
 DA C_CASE-1
 DA C_CLRU-1
 DA C_CLICK-1
 DA C_CTRL-1
 DA C_HANENG-1
 DS $127D-*         ; INPCELL 의 주소도 그대로 둔다
*
* INPCELL : 검색어/치환어 입력. 조합기를 그대로 쓰되 글자는 $0200 에 셀로 쌓인다
* 출력 A = 길이(바이트). 0 이면 취소
INPCELL LDA #$FF
 STA INPMODE
 LDA INSFLG
 STA SAVINS
 LDA #$00
 STA INSFLG
 LDA HANFLG
 STA SAVKB
 JSR SHOWKB
 JSR SHOWINS
 LDA #$02
 STA INPPTR+1
 LDA #$00
 STA INPPTR
 STA KBDSTRB
INPCELL_1 LDA HANFLG
 BEQ INPCELL_3
 JSR HANLOOP
INPCELL_2 CMP #$08  ; 왼쪽 화살표
 BEQ INPCELL_4
 CMP #$0D           ; 리턴
 BEQ INPCELL_6
 CMP #$7F           ; DEL
 BEQ INPCELL_4
 CMP #$00           ; Solid Apple (한글/영문)
 BEQ INPCELL_7
 BNE INPCELL_1
INPCELL_3 JSR ENGLOOP
 JMP INPCELL_2
INPCELL_4 LDA INPPTR
 CMP #$00
 BNE INPCELL_5
 LDA INPPTR+1
 CMP #$02
 BNE INPCELL_5
 BEQ INPCELL_1
INPCELL_5 SEC
 LDA INPPTR
 SBC #$02
 STA INPPTR
 LDA INPPTR+1
 SBC #$00
 STA INPPTR+1
*
* 검색어 입력의 백스페이스 -> BSP
 JMP BSP
 HEX EA4CA212       ; V1.1 의 남은 코드 조각 (쓰지 않는다)
INPCELL_6 LDA SAVKB
 STA HANFLG
 LDA #$00
 STA INPMODE
 LDA SAVINS
 STA INSFLG
 JSR SHOWKB
 JSR SHOWINS
 LDA INPPTR
 RTS
INPCELL_7 JSR C_HANENG
 JMP INPCELL_1
*
* INPNAME : 화일명 입력. ^C 는 취소, 오른쪽 화살표는 앞 이름의 글자를 가져온다. $ED = 길이+1
INPNAME LDY #$00
 STY INPLEN
 LDA #$00
 STA $0301
INPNAME_1 JSR KEYCLK
 CMP #$7F
 BEQ INPNAME_3
 CMP #$08           ; 왼쪽 화살표
 BEQ INPNAME_3
 CMP #$0D           ; 리턴
 BEQ INPNAME_5
 CMP #$15           ; 오른쪽 화살표
 BEQ INPNAME_4
 CMP #$03           ; ^C
 BEQ INPNAME_6
 CMP #$20           ; 스페이스 / 컨트롤 키인가
 BCC INPNAME_1
*
* 화일명의 글자를 넣는 곳 -> LIMN
INPNAME_2 JSR LIMN
 NOP
 NOP
 INC INPLEN
 JSR PUTCH
 JMP INPNAME_1
INPNAME_3 LDY INPLEN
 BEQ INPNAME_1
 DEC INPLEN
 DEC COL
 DEC COL
 JMP INPNAME_1
INPNAME_4 LDY INPLEN
 LDA INBUF,Y
*
* 같은 처리를 하던 두 번째 길도 위로 모은다
 JMP INPNAME_2
INPNAME_5 LDY INPLEN
 STA INBUF,Y
 INC INPLEN
 JSR CLRREST
 RTS
INPNAME_6 LDY #$01
 STY INPLEN
 LDX #$0B
 JMP CLRROW
*
* ASKNAME : "화일명:" 을 묻는다. 기억한 이름이 있으면 그대로 쓸지 먼저 묻는다
* 이름을 DOS 의 화일명 칸에 넣는다. 취소하면 부른 곳을 건너뛰어 메뉴로 돌아간다
ASKNAME LDA #>M_NAME
 LDY #<M_NAME
 JSR PUTSAT
 LDA COL
 STA TMPA4
 LDY #$00
ASKNAME_1 LDA #$20
 STA INBUF,Y
 INY
 BNE ASKNAME_1
 LDA NAMELEN
 BEQ ASKNAME_2
 JSR SHOWNM
 LDA COL
 PHA
 LDA #$3F
 JSR PUTCH
 PLA
 STA COL
 JSR KEYCLK
 AND #$5F
 PHA
 LDA #$20
 JSR PUTCH
 PLA
 CMP #$59           ; 'Y'
 BEQ ASKNAME_3
ASKNAME_2 LDA TMPA4
 STA COL
 JSR INPNAME
 LDY INPLEN
 CPY #$01
 BNE ASKNAME_3
 LDX #$0B
 JSR CLRROW
 PLA
 PLA
 RTS
ASKNAME_3 JSR DOSPREP
 JSR CLRNAME
 LDY INPLEN
 DEY
 STY NAMELEN
 DEY
ASKNAME_4 LDA INBUF,Y
 STA SAVNAME,Y
 ORA #$80
 STA DOSNAME,Y
 DEY
 BPL ASKNAME_4
 BIT LCROM
 RTS
