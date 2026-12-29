*==============================================================
* LITTLE STAR (작은별) V1.21 - LS.EDIT1.121
*
* 실행 주소 $4000-$5F66.  LS.EDIT 가 읽는다.
*
* 들어 있는 것
*   글자 입력과 한글 조합, 모든 편집 명령, 찾기와 바꾸기, 블럭, 화일 읽기와 쓰기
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
* 자모 번호
*   초성/종성 00ㄱ 01ㅁ 02ㅂ 03ㅅ 04ㅌ 05ㅍ 06ㅎ 07ㅈ 08ㄴ 09ㄷ 0Aㄹ 0Bㅇ 0Cㅊ 0Dㅋ 0Eㄲ 0Fㅆ
*   초성 전용 10ㄸ 11ㅃ 12ㅉ
*   종성 전용 10ㄳ 11ㄵ 12ㄶ 13ㄺ 14ㄻ 15ㄼ 16ㄽ 17ㄾ 18ㄿ 19ㅀ 1Aㅄ
*   중성      20ㅏ 21ㅐ 22ㅣ 23ㅓ 24ㅔ 25ㅑ 26ㅕ 27ㅒ 28ㅖ 29ㅗ 2Aㅛ 2Bㅜ 2Cㅠ 2Dㅡ
*             2Eㅘ 2Fㅙ 30ㅚ 31ㅟ 32ㅝ 33ㅞ 34ㅢ
*
* 명령 루틴은 C_ 로 시작한다. 어느 키가 어느 루틴인지는 LS.START 의 명령표(CMDKEY)에 있다.
* 대부분의 명령은 SAVCUR 로 지금 커서를 적어 두고, CUR 를 바꾼 다음, SHOWCUR 로 화면을 맞춘다.
*==============================================================

*--------------------------------------------------------------
* 변수 (제로 페이지)
*--------------------------------------------------------------
OLDCUR = $50        ; 명령을 실행하기 전의 커서 (2바이트)
COLN = $52          ; 상태줄의 열 번호 (2바이트)
CLICK = $56         ; 키 소리 ($FF 켬)
ROWCNT2 = $57       ; 단어 지우기 뒤의 줄 수 (2바이트)
UNLEN = $59         ; 블럭 없음 표시 ($FF = 없음)
BLKSIZE = $76       ; 블럭의 길이, 읽은 길이 (2바이트)
LINECOL = $7B       ; 줄 안의 글자 수
LINENUM = $7C       ; 문단의 처음부터 센 화면 줄 번호
WORK0 = $80         ; 잠깐 쓰는 값
WORK1 = $81         ; 잠깐 쓰는 값
WORK2 = $82         ; 잠깐 쓰는 값
ROW = $87           ; 화면 줄 (0 상태줄, 1 안내줄, 2-11 본문)
COL = $88           ; 화면 칸 0-78. 한 글자가 2칸
SAVROW = $89        ; 보관한 줄
SAVCOL = $8A        ; 보관한 칸
STRPTR = $8D        ; 문자열 주소 / 비교용 주소 (2바이트)
PTR90 = $90         ; 작업용 셀 포인터 (2바이트)
CUR = $92           ; 커서가 있는 셀의 주소 (2바이트)
DEND = $94          ; 문서 끝 주소, 마지막 셀 다음 (2바이트)
SCRTOP = $96        ; 화면에 보이는 첫 셀 (2바이트)
SCRBOT = $98        ; 화면에 보이는 마지막 셀 (2바이트)
INPPTR = $9C        ; 검색어 입력 버퍼의 위치 (2바이트)
BLINK = $9F         ; 깜박임 상태
TCOL = $A0          ; 찾아갈 칸
TROW = $A1          ; 찾아갈 줄
TCOL2 = $A2
TROW2 = $A3
TMPA4 = $A4         ; 잠깐 보관하는 주소 (2바이트)
ROWN = $A6          ; 상태줄의 행 번호 (2바이트)
TOTROW = $A8        ; V1.1 이 전체 행 수로 쓰려던 자리 (2바이트)
OLDROWN = $B9       ; (2바이트)
DIST = $BB          ; 화면 줄 수를 셀 때 쓰는 값 (2바이트)
SAVTOPP = $BD       ; 보관한 SCRTOP (2바이트)
CPYCNT = $BF        ; 복사할 때 한 쪽의 바이트 수
CPSRC = $C0         ; 복사 원본 (2바이트)
CPDST = $C2         ; 복사할 곳 (2바이트)
CPLEN = $C4         ; 복사할 길이 (2바이트)
CUTLEN = $C6        ; 지울 길이 (2바이트)
SAVC0 = $C8         ; (2바이트)
SAVC2 = $CA         ; (2바이트)
UNDOEND = $CC       ; 복구 버퍼에 담긴 끝 (2바이트). $0A00 이면 비었음
INSLEN = $CE        ; 넣을 길이 (2바이트)
CUTPTR = $D0        ; 지울 구간의 시작 (2바이트)
NOROOM = $D2        ; 0 이 아니면 다음 글자는 칸을 벌리지 않는다 (^J)
SAVST = $D3         ; 보관한 조합 변수 6바이트 ($D3-$D8)
SAVCD = $D9         ; 보관한 셀 코드 (2바이트)
CLRFLG = $DB        ; 다시 그린 뒤 남는 줄을 지울지
FNDPTR = $DD        ; 찾은 자리 (2바이트). $DE = $FF 이면 못 찾음
REPALL = $DF        ; 0 이 아니면 모두 치환
LASTCMP = $E0       ; 검색에서 견줄 마지막 자리 (2바이트)
HILITE = $E9        ; 블럭을 반전하여 보일지 ($FF 보임)
INPLEN = $ED        ; 입력한 화일명의 길이
CNT = $F6           ; 읽기: 1바이트 문자 수 / 저장: 출력 바이트 수
BUFI = $F8          ; 저장: 출력 버퍼에 모인 바이트 수
PTR = $F8           ; 읽기: 쓸 위치, 끝나면 새 문서 끝
DRY = $F9           ; 저장: 음수이면 길이만 센다 (쓰지 않음)
SRC = $FA           ; 원본 위치
XSV = $FC           ; 저장: X 보관
SERR = $FD          ; 저장: 도중에 난 첫 DOS 오류
END = $FE           ; 원본 끝 (미포함)

*--------------------------------------------------------------
* 변수와 버퍼
*--------------------------------------------------------------
INBUF = $0200       ; 입력 버퍼. 저장할 때는 출력 버퍼
HANFLG = $0300      ; $FF 한글, 0 영문
CURCHR = $0302
CTC = $0303         ; 조합 상태: 0 없음 1 초성 2 초+중 3 +종성 4 겹받침
CURVIS = $0304      ; 커서가 보이는 상태인지
JONG1 = $0308       ; 겹받침의 앞 받침
CHO = $0309         ; 조합 중인 초성 번호 ($FF 없음)
JUNG = $030A        ; 조합 중인 중성 번호
JONG = $030B        ; 조합 중인 종성 번호
JONG2 = $030C       ; 겹받침의 뒤 자음
TYPE = $030D        ; 초성 글꼴의 모양
TYPE2 = $030E       ; 중성 글꼴의 모양 (받침이 있으면 1)
INVERS = $030F      ; $FF 이면 반전하여 찍는다
CELLLO = $0311      ; 셀의 둘째 바이트
CELLHI = $0312      ; 셀의 첫 바이트
INSFLG = $0313      ; 0 겹침, $FF 삽입
BLKB = $0315        ; 블럭의 첫 셀 (2바이트)
BLKE = $0317        ; 블럭의 마지막 셀 (2바이트)
FINDLEN = $0319     ; 검색어의 길이 (바이트)
REPLEN = $031A      ; 치환어의 길이 (바이트)
INPMODE = $031E     ; $FF 이면 검색어 입력 중
CURCOL = $031F      ; 다시 그릴 때 만난 커서의 칸
CURROW = $0320      ; 그 줄
TXTF = $0322        ; 저장: $00 일반(V1.1 형식), $80 텍스트만(표준 조합형)
SVS = $0325         ; 저장할 구간의 시작 주소 (2바이트)
SPS = $0327         ; 편집 루프의 스택 포인터 (메모리 부족 때 되돌아갈 곳)
DLT = $0329         ; 블럭 표시를 옮길 거리 (2바이트)
FINDBUF = $0800     ; 검색어 (셀)
REPLBUF = $0840     ; 치환어 (셀)
TXT = $5F67         ; 문서 시작 주소

*--------------------------------------------------------------
* 하드웨어
*--------------------------------------------------------------
KBDATA = $C000      ; 키보드. 비트 7 = 키가 눌렸음
KBDSTRB = $C010     ; 키보드 비우기
LCROM = $C081       ; ROM 으로 돌아간다
LCRAM = $C083       ; 랭귀지 카드(DOS)를 연다. 두 번 읽으면 쓰기도 된다

*--------------------------------------------------------------
* DOS 와 모니터 (랭귀지 카드의 DOS)
*--------------------------------------------------------------
FMCMD = $BFE6       ; 화일 관리자 명령: 4 = 쓰기
FMTYPE = $BFE7      ; 화일 관리자 종류: 2 = 구간
FMLEN = $BFEC       ; 쓸 길이 (2바이트)
FMBUF = $BFEE       ; 쓸 자료의 주소 (2바이트)
FMERR = $BFF0       ; DOS 화일 관리자의 결과 코드
BSVEND = $DD7E      ; BSAVE 의 마무리: 화일을 닫는다
DOSCMD = $E180      ; DOS 명령을 실행한다 (번호는 $EA5F)
DOSCLOS = $E316     ; 화일을 닫는다
BSVJMP = $E35A      ; BSAVE 의 끝에 있는 JMP $E3FF
DOSREAD = $E385     ; 연 화일의 내용을 읽는다
DOSCAT = $E56E      ; DOS 의 CATALOG 루틴
FMCALL = $E6A8      ; 화일 관리자를 부른다
DOSERR = $E702      ; DOS 의 오류 문장을 찍는다. X = 오류 번호
DOSCNO = $EA5F      ; 명령 번호: $32 BLOAD, $30 BSAVE
DOSLEN = $EA60      ; 읽은 화일의 길이 (2바이트)
DOSPARM = $EA65     ; 준 매개변수의 표시: 1 = A, 8 = L
DOSA = $EA72        ; A 값 (2바이트)
DOSNAME = $EA75     ; 화일명 30자

*--------------------------------------------------------------
* 다른 화일에 있는 루틴과 자료
*--------------------------------------------------------------
ADAPT0 = $0978      ; LS.START
KRFIN = $09A6       ; LS.START
LDFIN = $09E1       ; LS.START
DOSPREP = $0D0C     ; LS.START: DOS 를 부를 준비. 랭귀지 카드를 열고 화일명과 매개변수를 비운다
NEWDOC = $0DF4      ; LS.START: 문서를 비운다. 문서는 공백 셀 하나로 시작한다
CLRUNDO = $0E55     ; LS.START: 복구 버퍼를 비운다 (^O^C 도 여기를 쓴다)
CLS = $0EA2         ; LS.START: 화면을 지우고 줄과 칸을 0 으로 한다
EDKEY = $0EAE       ; LS.START: 편집 중의 키 입력. 상태줄을 고치고 선입력 버퍼나 키보드에서 한 키를 받는다
KEYCLK = $0EC4      ; LS.START: 키 하나를 받고, ^O^G 로 켜져 있으면 딸깍 소리를 낸다
WAITKEY = $0EEE     ; LS.START: 커서 없이 키 하나를 기다린다
KEYCUR = $0EF9      ; LS.START: 커서를 보이며 키를 기다린다. Solid Apple 을 눌렀다 떼면 0(^@, 한글/영문)을 돌려준다
INVCUR = $0F3B      ; LS.START: 커서 자리를 반전한다. 두 번 부르면 원래대로 돌아온다
KEYPEND = $0F71     ; LS.START: 키가 기다리고 있는지 본다. N=1 이면 있음. 레지스터를 지킨다
POLLKEY = $0F99     ; LS.START: 키가 눌렸으면 선입력 버퍼에 넣는다. 모든 레지스터를 지킨다.
OPEN = $10C3        ; LS.START
LDOPEN = $10E1      ; LS.START
EXLEN = $10EB       ; LS.START
DOCMD = $1106       ; LS.START: 명령 실행. A = 컨트롤 키
SAVXY = $11AE       ; LS.START: 화면 칸과 줄을 보관한다
INPCELL = $127D     ; LS.START: 검색어/치환어 입력. 조합기를 그대로 쓰되 글자는 $0200 에 셀로 쌓인다
INPNAME = $1302     ; LS.START: 화일명 입력. ^C 는 취소, 오른쪽 화살표는 앞 이름의 글자를 가져온다. $ED = 길이+1
ASKNAME = $135C     ; LS.START: "화일명:" 을 묻는다. 기억한 이름이 있으면 그대로 쓸지 먼저 묻는다
EDLOOP = $1820      ; LS.EDIT: 편집 루프. 한글 상태면 HANLOOP, 영문이면 ENGLOOP 가 글자를 처리하고
SCRLUP = $1888      ; LS.EDIT: 본문(줄 2-11)을 한 줄 위로 옮긴다
SCRLDN = $18B6      ; LS.EDIT: 본문을 한 줄 아래로 옮긴다
OLDFIX = $15DF      ; LS.EDIT: 한글 셀의 채움 코드를 V1.1 의 것으로
CLRBLW = $193F      ; LS.EDIT: 지금 줄부터 맨 아래까지 지운다
CLREOLN = $1952     ; LS.EDIT: 지금 칸부터 줄 끝까지 빈칸을 찍는다. 자리는 그대로
CLRROW = $196E      ; LS.EDIT: 줄 X 를 지운다
CURNEXT = $19B4     ; LS.EDIT: 자리를 한 글자 오른쪽으로. 줄 끝이면 다음 줄로 가고 필요하면 말아 올린다
CURNXT1 = $19B8     ; LS.EDIT
NEWLINE = $19BE     ; LS.EDIT: 다음 줄의 처음으로
DRAWSYL = $19D1     ; LS.EDIT: 조합 중인 글자를 그린다. 초성 모양은 TYPE, 중성 모양은 $030E 에 따른다
PUTCELL = $1B06     ; LS.EDIT: 셀 하나(A/Y)를 찍는다. A=$FF 면 영문/특수 문자, 아니면 한글
TBCHO = $1BC3       ; LS.EDIT: 조합형 초성 번호 -> 자모 번호 ($FF 없음). JAMOIDX 는 거꾸로 찾는 데 쓴다
TBJUNG = $1BE3      ; LS.EDIT: 조합형 중성 번호 -> 자모 번호
TBJONG = $1C03      ; LS.EDIT: 조합형 종성 번호 -> 자모 번호
PUTS = $1C23        ; LS.EDIT: 문자열(셀의 나열, $00 으로 끝남)을 찍는다. A/Y = 주소(상위/하위)
MSGLINE = $1C46     ; LS.EDIT: 안내줄(줄 1)에 문자열을 보인다. 자리는 그대로
STATCOL = $1C7C     ; LS.EDIT: 상태줄을 그리는 동안 보관하는 칸, 줄
SHOWKB = $1CD8      ; LS.EDIT: 상태줄의 한글/영문(자판) 표시를 고친다
SHOWINS = $1D00     ; LS.EDIT: 상태줄의 삽입/겹침 표시를 고친다
PUTENG = $1E4E      ; LS.EDIT: 문자 A 를 찍는다. 칸은 옮기지 않는다. $20 보다 작은 컨트롤 문자는 반전한 글자로
CLRMSG = $1E87      ; LS.EDIT: 안내줄을 지운다
PUTSAT = $1E9F      ; LS.EDIT: 문자열 앞의 두 바이트(줄, 칸)로 자리를 잡고 찍는다
LONEV = $1F9E       ; LS.EDIT
VTYPE = $1FBC       ; LS.EDIT

 ORG $4000
*
* ENGLOOP : 영문 상태. 글자는 바로 문서에 쓰고, 컨트롤 키가 오면 돌아간다
ENGLOOP JSR EDKEY
 CMP #$7F           ; DEL
 BEQ ENGLOOP_1
 CMP #$20           ; 스페이스 / 컨트롤 키인가
 BCS ENGLOOP_2
ENGLOOP_1 RTS
ENGLOOP_2 JSR PUTASC
 JMP ENGLOOP
*
* PUTASC : 문자 A 를 문서에 쓰고 화면에 찍는다. 블럭 안이면 반전
PUTASC STA CURCHR
 JSR STOASC
 JSR INBLK
 BCC PUTASC_1
 LDA UNLEN
 BNE PUTASC_1
 LDA HILITE
 BEQ PUTASC_1
 LDA #$FF
 STA INVERS
PUTASC_1 LDA CURCHR
 JSR PUTENG
 LDA #$00
 STA INVERS
 JSR CURNEXT
 RTS
STOASC LDX #$FF
 STX CELLHI
 STA CELLLO
 JMP STOCELL
*
* 조합 중인 글자(CHO/JUNG/JONG) -> 표준 조합형 코드
* $40A2 는 자모 번호를 조합형 번호로 바꾼다 (X=0 초성, 1 중성, 2 종성). 0 이면 없음.
* V1.1 은 없는 자리를 0 으로 두었다. 이것이 표준 조합형과 "살짝 다른" 원인이었다.
* 표준값(초성 1, 중성 2, 종성 1)을 넣는다.
* 결과  $0312 = 1 ccccc jj   $0311 = jjj ttttt
COMPOSE LDX #$00
 JSR JAMOIDX
 BNE CM1
 LDA #$01           ; 초성 없음
CM1 ASL A
 ASL A
 ORA #$80           ; 한글 표시 비트
 STA CELLHI
 LDX #$01
 JSR JAMOIDX
 BNE CM2
 LDA #$02           ; 중성 없음
CM2 PHA
 LSR A
 LSR A
 LSR A
 ORA CELLHI         ; 중성의 위 2비트
 STA CELLHI
 PLA
 ASL A
 ASL A
 ASL A
 ASL A
 ASL A
 STA CELLLO
 LDX #$02
 JSR JAMOIDX
 BNE CM3
 LDA #$01           ; 종성 없음
CM3 ORA CELLLO
 STA CELLLO
 JMP STOCELL        ; 문서에 쓴다
*
* ENDCEL : 문서 끝에 공백 셀을 하나 붙인다
* V1.1 은 마지막 글자 뒤가 문서 밖이라, ^Q^C / ^Q^D / ^Q^K 가 마지막 글자 위에서 멈추고
* 그 자리에서 지우기나 ^Y 가 제대로 되지 않았다.
ENDCEL LDY #$00
 LDA #$FF
 STA (DEND),Y
 INY
 LDA #$20
 STA (DEND),Y
 JMP DENDUP
*
* QFIND : ^Q^F 검색어를 묻고 커서 자리부터 찾는다
QFIND JSR ASKFIND
 JMP SFIRST
*
* LDEND : 읽은 문서가 이미 공백으로 끝나면 끝 셀을 또 붙이지 않는다
* (읽고 저장할 때마다 공백이 늘어나는 것을 막는다)
LDEND DEC PTR+1
 LDY #$FF
 LDA (PTR),Y
 CMP #$20           ; 공백?
 BNE ENDCEL
 RTS
 HEX 43             ; V1.1 의 남은 코드 조각 (쓰지 않는다)
*
* JAMOIDX : 자모 번호를 조합형 번호로 바꾼다. X = 0 초성, 1 중성, 2 종성. 없으면 0
* 표를 처음부터 찾아 몇 번째인지를 돌려준다
JAMOIDX TXA
 PHA
 ASL A
 TAX
 LDA JAMOTB,X
 STA WORK0
 LDA JAMOTB+1,X
 STA WORK1
 PLA
 TAX
 LDA JAMONO,X
 STA WORK2
 LDY #$00
JAMOIDX_1 LDA (WORK0),Y
 CMP #$80
 BEQ JAMOIDX_2
 CMP CHO,X
 BEQ JAMOIDX_3
 INY
 BNE JAMOIDX_1
JAMOIDX_2 LDA WORK2
 RTS
JAMOIDX_3 TYA
 RTS

*--------------------------------------------------------------
* 저장: 흘려 쓰기
* $40A2 의 자모 찾기 표는 화면 출력용 표($1BC3, $1BE3, $1C03)와 내용이 같다.
* 표의 주소를 그쪽으로 돌리고, 비게 된 $40D5-$4128 에 ENC 를 넣는다.
*--------------------------------------------------------------
JAMOTB DA TBCHO
 DA TBJUNG
 DA TBJONG
*
* JAMONO : 표에 없을 때의 끝 표시
JAMONO DFB $01,$02,$01
*
* ENC : 문서 구간(SVS-END)을 화일 형식으로 바꾸어 한 바이트씩 PUTB 로 보낸다
* 문서는 읽기만 한다. 그래서 텍스트만 저장해도 편집 중인 문서의 코드는 남는다.
* 두 번 부른다. EXLEN 에서는 길이만 세고, STREAM 에서는 실제로 쓴다.
*   셀                     일반 (V1.1 형식)          텍스트만 (표준 조합형)
*   한글                   2바이트, 옛 채움 코드     2바이트, 표준 채움 코드
*   $FF,$20-$7E  $FF,$0D   $FF 와 함께 2바이트       1바이트
*   $FF,그 밖의 코드       $FF 와 함께 2바이트       버림
*   $00,xx (빈 셀)         공백                      공백
ENC LDA SVS
 STA SRC
 LDA SVS+1
 STA SRC+1
EN1 LDA SRC
 CMP END
 LDA SRC+1
 SBC END+1
 BCS ENR
 LDY #$01
 LDA (SRC),Y
 TAX                ; X = 둘째 바이트
 DEY
 LDA (SRC),Y        ; A = 첫 바이트
 BMI EN2
 LDX #$20           ; $00 으로 시작하는 빈 셀은 공백으로
 LDA #$FF
EN2 BIT TXTF
 BMI ETXT
* 일반: V1.1 이 읽을 수 있는 셀 그대로
 CMP #$FF
 BEQ EPAIR          ; 영문, 특수, 제어 문자
 JSR OLDFIX         ; 한글은 채움 코드를 V1.1 의 것으로
EPAIR JSR PUTB
 TXA
ESGL JSR PUTB
ENX JSR SRC2
 JMP EN1
* 텍스트만: 한글과 $20-$7E, 줄바꿈만
ETXT CMP #$FF
 BNE EPAIR          ; 한글
 TXA
 CMP #$0D
 BEQ ESGL           ; 줄바꿈
 CMP #$20
 BCC ENX            ; 컨트롤 문자는 버린다
 CMP #$7F
 BCC ESGL
 BCS ENX            ; DEL, 특수, 인쇄 제어 문자는 버린다
ENR RTS
 DS $4129-*         ; 빈자리
*
* HANLOOP : 한글 상태. 자모를 조합하고, 컨트롤 키가 오면 글자를 확정하고 돌아간다
HANLOOP LDA #$00
 STA NOROOM
KEYRST JSR CLRCOMP
KEYLOOP JSR EDKEY
 BMI KEYLOOP_4
 AND #$7F
 CMP #$7F           ; DEL
 BEQ KEYLOOP_1
 CMP #$20           ; 스페이스 / 컨트롤 키인가
 BCS KEYLOOP_3
 CMP #$0A           ; 아래쪽 화살표
 BEQ KEYLOOP_2
KEYLOOP_1 PHA
 JSR FLUSH0
 PLA
 RTS
KEYLOOP_2 LDA #$FF
 STA NOROOM
 BNE KEYRST

*--------------------------------------------------------------
* 한글 조합 (LS.EDIT1)
* 자판표를 찾던 곳을 ADAPT0 로 돌린다.
*--------------------------------------------------------------
KEYLOOP_3 JMP ADAPT0
 HEX 411014A220C980D00298AA8A ; V1.1 의 남은 코드 조각 (쓰지 않는다)
KEYLOOP_4 PHA
 JSR FLUSH0
 PLA
 JSR PUTASC
 JMP KEYRST
 HEX 200A424C3041   ; V1.1 의 남은 코드 조각 (쓰지 않는다)
*
* FLUSH0 : 조합 중인 글자를 확정하여 문서에 쓰고 다음 칸으로
FLUSH0 LDA CTC
 BEQ CLRCOMP_1
 JSR COMPOSE
 JSR CURNEXT
*
* CLRCOMP : 조합 상태를 지운다
CLRCOMP LDA #$00
 STA CTC
 LDA #$FF
 STA CHO
 STA JUNG
 STA JONG
CLRCOMP_1 RTS
*
* 세벌식 390 자판표 ($20-$7F). V1.1 의 두벌식 표가 있던 자리다.
*   $00-$1F 초성   $20-$3F 중성   $40+n 종성 n 번   $80 이상 그대로 찍을 문자
* 오른쪽 주석은 키=뜻 이다.
KTBL DFB $A0,$47,$A2,$A3,$A4,$A5,$A6,$04 ; =' ' !=종ㅈ "='"' #='#' $='$' %='%' &='&' '=초ㅌ
 DFB $A8,$A9,$AA,$AB,$AC,$AD,$AE,$29 ; (='(' )=')' *='*' +='+' ,=',' -='-' .='.' /=중ㅗ
 DFB $0D,$46,$4F,$42,$2A,$2C,$25,$28 ; 0=초ㅋ 1=종ㅎ 2=종ㅆ 3=종ㅂ 4=중ㅛ 5=중ㅠ 6=중ㅑ 7=중ㅖ
 DFB $34,$2B,$BA,$02,$B2,$BD,$B3,$BF ; 8=중ㅢ 9=중ㅜ :=':' semi=초ㅂ <='2' =='=' >='3' ?='?'
 DFB $C0,$49,$A1,$54,$53,$4D,$4E,$AF ; @='@' A=종ㄷ B='!' C=종ㄻ D=종ㄺ E=종ㅋ F=종ㄲ G='/'
 DFB $A7,$B8,$B4,$B5,$B6,$B1,$B0,$B9 ; H=''' I='8' J='4' K='5' L='6' M='1' N='0' O='9'
 DFB $BE,$45,$27,$52,$BB,$B7,$59,$44 ; P='>' Q=종ㅍ R=중ㅒ S=종ㄶ T=';' U='7' V=종ㅀ W=종ㅌ
 DFB $5A,$BC,$4C,$DB,$DC,$DD,$DE,$DF ; X=종ㅄ Y='<' Z=종ㅊ [='[' \='\' ]=']' ^='^' _='_'
 DFB $E0,$4B,$2B,$24,$22,$26,$20,$2D ; `='`' a=종ㅇ b=중ㅜ c=중ㅔ d=중ㅣ e=중ㅕ f=중ㅏ g=중ㅡ
 DFB $08,$01,$0B,$00,$07,$06,$03,$0C ; h=초ㄴ i=초ㅁ j=초ㅇ k=초ㄱ l=초ㅈ m=초ㅎ n=초ㅅ o=초ㅊ
 DFB $05,$43,$21,$48,$23,$09,$29,$4A ; p=초ㅍ q=종ㅅ r=중ㅐ s=종ㄴ t=중ㅓ u=초ㄷ v=중ㅗ w=종ㄹ
 DFB $40,$0A,$41,$FB,$FC,$FD,$FE,$FF ; x=종ㄱ y=초ㄹ z=종ㅁ {='{' |='|' }='}' ~='~' =''
*
* ROOM : 조합할 칸을 마련한다. 겹침 모드라도 줄바꿈 위에서는 밀어 넣는다
ROOM LDX NOROOM
 BNE ROOM_2
 LDX INSFLG
 BNE ROOM_1
 JSR ISCR
 BCC ROOM_2
ROOM_1 JSR SAVCOMP
 JSR INSONE
 JSR RSTCOMP
 JSR DRAWSYL
ROOM_2 LDX #$00
 STX NOROOM
 RTS
*
* PUTJAMO : 두벌식 조합기. A = 자모 번호, CTC = 조합 상태
* 상태 0 없음, 1 초성, 2 초+중, 3 받침, 4 겹받침 에 따라 나뉜다
PUTJAMO LDY CTC
 BNE DU1_1
 INC CTC
 CMP #$20
 BCS SETCHO_1
*
* SETCHO : 새 초성으로 글자를 시작한다
SETCHO STA CHO
 LDA #$00
 STA TYPE
 JSR ROOM
 JSR DRAWSYL
 RTS
*
* 초성 없이 모음이 온 길 -> LONEV. 비게 된 뒤쪽에는 DENDUP 을 넣었다
SETCHO_1 JMP LONEV
*
* DENDUP : 문서 끝을 한 셀 늘린다
DENDUP CLC
 LDA DEND
 ADC #$02
 STA DEND
 BCC DU1
 INC DEND+1
DU1 RTS
 HEX EAEAEAEAEAEA   ; 남는 자리 (NOP)
DU1_1 CPY #$01
 BNE SETJUNG_2
 CMP #$20
 BCC SETJUNG_1
*
* 중성 번호로 초성 모양을 고르던 곳 -> VTYPE
VOWELIN JMP VTYPE
 HEX EAEAEAEAEAEAEAEA ; 남는 자리 (NOP)
VOWELIN_1 STY TYPE
SETJUNG STA JUNG
 INC CTC
 LDA #$00
 STA TYPE2
 JSR DRAWSYL
 RTS
SETJUNG_1 PHA

*--------------------------------------------------------------
* 화면 맨 끝 칸에서 글자가 겹쳐 들어가던 버그
* 맨 아랫줄 마지막 칸에서 받침 없는 글자 뒤에 새 초성이 오면(예: 쨰 다음 찌),
* V1.1 은 커서를 먼저 옮겼다. 그때 화면이 말려 올라가며 조합 변수가 바뀌어, 앞 글자가 한 번
* 더 저장되었다. 문서에 쓰기($4044)를 먼저, 커서 옮기기($19B4)를 나중에 한다.
*--------------------------------------------------------------
 JSR COMPOSE
 JSR CURNEXT
 PLA
 JMP SETCHO
SETJUNG_2 CPY #$02
 BEQ SETJUNG_3
 JMP AFTJONG
SETJUNG_3 CMP #$20
 BCS VOWVOW
 CMP #$10
 BCS NEWCHO
 INC CTC
 STA JONG
 LDA TYPE
 CLC
 ADC #$03
 STA TYPE
 LDA #$01
 STA TYPE2
 JSR DRAWSYL
 RTS
*
* NEWCHO : 초+중 뒤에 받침이 될 수 없는 ㄸ, ㅃ, ㅉ 이 왔다. 글자를 확정하고 새로 시작
NEWCHO PHA
 JSR COMPOSE
 JSR CURNEXT
 PLA
 LDY #$FF
 STY JUNG
 LDY #$01
 STY CTC
 JMP SETCHO
*
* VOWVOW : 초+중 뒤의 모음. ㅗ+ㅏ=ㅘ 처럼 겹모음이 되는지 본다
VOWVOW LDY JUNG
 CPY #$29
 BEQ VOWVOW_2
 CPY #$2D
 BEQ VOWVOW_3
 CPY #$2B
 BEQ VOWVOW_4
VOWVOW_1 PHA
 JSR COMPOSE
 JSR CURNEXT
 LDA #$FF
 STA CHO
 PLA
 JMP SETCHO_1
VOWVOW_2 CMP #$23
 BCS VOWVOW_1
 CMP #$20
 BCC VOWVOW_1
 SBC #$1B
 BNE VOWVOW_5
VOWVOW_3 CMP #$22
 BNE VOWVOW_1
 LDA #$07
 BNE VOWVOW_5
VOWVOW_4 CMP #$25
 BCS VOWVOW_1
 CMP #$22
 BCC VOWVOW_1
 SBC #$1C
VOWVOW_5 CLC
 STY WORK0
 ADC WORK0
 LDY #$FF
 STY JONG
 INY
 INY
 STY CTC
 INY
 STY TYPE
 JMP SETJUNG
*
* AFTJONG : 받침이 있는 상태
AFTJONG CPY #$03
 BEQ JONGVOW
 JMP AFTDBL
*
* JONGVOW : 받침 뒤의 모음. 받침을 떼어 다음 글자의 초성으로 넘긴다
JONGVOW CMP #$20
 BCC JONGCON
 PHA
 LDA JONG
 STA JONG1
 LDA #$FF
 STA JONG
 LDA TYPE
 SBC #$03
 STA TYPE
 LDA #$00
 STA TYPE2
 JSR COMPOSE
 JSR DRAWSYL
 JSR CURNEXT
 JSR ROOM
 LDA JONG1
 STA CHO
 LDA #$01
 STA CTC
 PLA
 JMP VOWELIN
*
* JONGCON : 받침 뒤의 자음. 겹받침이 되는지 본다
JONGCON LDY JONG
 BEQ JONGNEW_1
 CPY #$08
 BEQ JONGNEW_2
 CPY #$0A
 BEQ JONGNEW_4
 CPY #$02
 BEQ JONGNEW_5
*
* JONGNEW : 겹받침이 안 되면 글자를 확정하고 새로 시작
JONGNEW PHA
 JSR COMPOSE
 JSR CURNEXT
 LDY #$01
 STY CTC
 DEY
 DEY
 STY JONG
 STY JUNG
 PLA
 JMP SETCHO
JONGNEW_1 CMP #$03
 BNE JONGNEW
 STA JONG2
 LDA #$10
 BNE JONGDBL
JONGNEW_2 CMP #$06
 BNE JONGNEW_3
 STA JONG2
 LDA #$0A
 BNE JONGDBL
JONGNEW_3 CMP #$07
 BNE JONGNEW
 STA JONG2
 LDA #$09
 BNE JONGDBL
JONGNEW_4 CMP #$07
 BCS JONGNEW
 STA JONG2
 ADC #$09
 BNE JONGDBL
JONGNEW_5 CMP #$03
 BNE JONGNEW
 STA JONG2
 LDA #$18
*
* JONGDBL : 겹받침 번호를 만든다
JONGDBL CLC
 STY WORK0
 ADC WORK0
 LDY JONG
 STA JONG
 STY JONG1
 INC CTC
 JSR DRAWSYL
 RTS
*
* AFTDBL : 겹받침이 있는 상태. 모음이 오면 뒤 자음만 떼어 넘긴다
AFTDBL CMP #$20
 PHA
 BCC AFTDBL_1
 LDA JONG1
 STA JONG
 JSR COMPOSE
 JSR DRAWSYL
 JSR CURNEXT
 JSR ROOM
 LDY #$FF
 STY JONG
 INY
 INY
 STY CTC
 LDA JONG2
 STA CHO
 PLA
 JMP VOWELIN
AFTDBL_1 LDY #$01
 STY CTC
 JSR COMPOSE
 LDY #$FF
 STY JUNG
 STY JONG
 JSR CURNEXT
 PLA
 JMP SETCHO
*
* STOCELL : 셀 하나($0312/$0311)를 문서에 쓴다. 검색어 입력 중($031E)이면 $0200 버퍼에 쌓는다/삽입 모드이거나 줄바꿈 위이면 먼저 한 칸을 민다
STOCELL LDA INPMODE
 BEQ STOCELL_2
*
* 검색어/치환어에 글자를 넣는 곳 -> PLIM
 JMP PLIM
 HEX EAEA           ; 빈자리
STOCELL_1 STA (INPPTR),Y
 INY
 LDA CELLLO
 STA (INPPTR),Y
 CLC
 LDA INPPTR
 ADC #$02
 STA INPPTR
 LDA INPPTR+1
 ADC #$00
 STA INPPTR+1
 RTS
STOCELL_2 JSR ISCR
 BCC STOCELL_3
 LDA CELLLO
 CMP #$0D
 BNE STOCELL_4
 LDA CELLHI
 CMP #$FF
 BNE STOCELL_4
STOCELL_3 LDA INSFLG
 BEQ STOCUR
STOCELL_4 LDA HANFLG
 BEQ STOCELL_5
 LDA CTC
 BNE STOCUR
STOCELL_5 JSR SAVCODE
 JSR INSONE
 JSR RSTCODE
*
* STOCUR : 커서 자리에 쓰고 커서를 옮긴다. 문서 끝이면 문서를 늘린다
STOCUR LDY #$00
 LDA CELLHI
 STA (CUR),Y
 INY
 LDA CELLLO
 STA (CUR),Y
 LDA CUR
 CMP DEND
 LDA CUR+1
 SBC DEND+1
 BCC STOCUR_1
 JSR CHKFULL
 CLC
 LDA CUR
 ADC #$02
 STA DEND
 LDA CUR+1
 ADC #$00
 STA DEND+1
 SEC
 LDA DEND
 SBC #$02
 STA SCRBOT
 LDA DEND+1
 SBC #$00
 STA SCRBOT+1
STOCUR_1 JSR CURINC
 RTS
*
* SAVCOMP : 조합 변수를 보관한다
SAVCOMP LDA CTC
 STA SAVST
 LDA CHO
 STA $D4
 LDA JUNG
 STA $D5
 LDA JONG
 STA $D6
 LDA TYPE
 STA $D7
 LDA TYPE2
 STA $D8
 RTS
*
* RSTCOMP : 조합 변수를 되돌린다
RSTCOMP LDA SAVST
 STA CTC
 LDA $D4
 STA CHO
 LDA $D5
 STA JUNG
 LDA $D6
 STA JONG
 LDA $D7
 STA TYPE
 LDA $D8
 STA TYPE2
 RTS
SAVCODE LDA CELLLO
 STA SAVCD
 LDA CELLHI
 STA SAVCD+1
 RTS
RSTCODE LDA SAVCD
 STA CELLLO
 LDA SAVCD+1
 STA CELLHI
RSTCODE_1 RTS
*
* PUTCRC : 커서 자리에 줄바꿈을 쓴다
PUTCRC LDA #$FF
 STA CELLHI
 LDA #$0D
 STA CELLLO
 JMP STOCELL
*
* CHKFULL : 문서를 더 늘릴 수 있는지 본다
CHKFULL LDA DEND
 CMP #$FA
 LDA DEND+1
 SBC #$BD
*
* 문서 끝에 새 글자를 쓸 자리가 없을 때 -> FULLM
* V1.1 은 이 검사가 어긋나 문서 영역을 넘어 DOS($BE00)를 덮어썼다.
 BCC RSTCODE_1
 JMP FULLM
 HEX EB20461C20EE0E20871E686860 ; V1.1 의 남은 코드 조각 (쓰지 않는다)
M_FULL HEX A141A1A19FA18861A681B9A2D07393A1 ; "메모리가부족합니다."
 HEX 9461FF2E00
*
* WORDL : 한 단어 왼쪽의 처음을 찾아 커서를 옮긴다
WORDL JSR CURPTR
WORDL_1 JSR PTRDEC
 BCC WORDL_2
 BCS WORDL_5
WORDL_2 JSR ISSEP
 BCS WORDL_1
WORDL_3 JSR PTRDEC
 BCC WORDL_4
 BCS WORDL_5
WORDL_4 JSR ISSEP
 BCC WORDL_3
 JSR PTRINC
WORDL_5 JMP PTRCUR
*
* WORDR : 한 단어 오른쪽으로 커서를 옮긴다
WORDR JSR CURPTR
WORDR_1 JSR ISSEP
 BCS WORDR_2
 JSR PTRINC
 BCC WORDR_1
 BCS WORDL_5
WORDR_2 JSR PTRINC
 BCS WORDL_5
 JSR ISSEP
 BCS WORDR_2
 BCC WORDL_5
*
* WORDEND : 커서가 있는 단어와 뒤의 공백 끝을 찾는다 (^T)
WORDEND JSR CURPTR
WORDEND_1 JSR ISSPACE
 BCS WORDEND_2
 JSR PTRISCR
 BCS WORDL_5
 JSR PTRINC
 BCC WORDEND_1
 BCS WORDL_5
WORDEND_2 JSR PTRINC
 BCS WORDL_5
 JSR ISSPACE
 BCS WORDEND_2
 BCC WORDL_5
 LDY #$00
 LDA (PTR90),Y
 CMP #$FF           ; 영문/특수 문자의 셀인가?
 BNE WORDEND_4
 INY
 LDA (PTR90),Y
 CMP #$20           ; 공백?
 BEQ WORDEND_3
 CMP #$0D
 BNE WORDEND_4
WORDEND_3 SEC
 RTS
WORDEND_4 CLC
 RTS
*
* ISSEP : 단어를 나누는 문자(공백 , . 줄바꿈)인가. C=1 이면 그렇다
ISSEP LDY #$00
 LDA (PTR90),Y
 CMP #$FF           ; 영문/특수 문자의 셀인가?
 BNE WORDEND_4
 INY
 LDA (PTR90),Y
 CMP #$20           ; 공백?
 BEQ WORDEND_3
 CMP #$2C
 BEQ WORDEND_3
 CMP #$2E
 BEQ WORDEND_3
 CMP #$0D
 BNE WORDEND_4
 SEC
 RTS
*
* ISSPACE : 공백인가. C=1 이면 그렇다
ISSPACE LDY #$00
 LDA (PTR90),Y
 CMP #$FF           ; 영문/특수 문자의 셀인가?
 BNE ISSPACE_1
 INY
 LDA (PTR90),Y
 CMP #$20           ; 공백?
 BNE ISSPACE_1
 SEC
 RTS
ISSPACE_1 CLC
 RTS
*
* ISCR : 커서가 줄바꿈 위인가. C=1 이면 그렇다
ISCR JSR POLLKEY
 LDY #$00
 LDA (CUR),Y
 CMP #$FF           ; 영문/특수 문자의 셀인가?
 BNE ISCR_1
 INY
 LDA (CUR),Y
 CMP #$0D           ; 줄바꿈?
 BNE ISCR_1
 SEC
 RTS
ISCR_1 CLC
 RTS
*
* LINEUP : 커서에서 화면 한 줄 위의 같은 칸을 찾는다. C=1 이면 문서의 처음
LINEUP JSR CURPTR
 LDA COL
 STA LINECOL
LINEUP1 JSR PTRDEC
 BCS LINEUP1_1
 DEC LINECOL
 DEC LINECOL
 LDA LINECOL
 BPL LINEUP1
 JSR PTRISCR
 BCS LINEUP1_2
 JMP GETLN_1
LINEUP1_1 RTS
LINEUP1_2 JSR CURPTR
 JSR PRVPARA
 LDA #$00
 STA LINECOL
 STA LINENUM
 JSR LINETAB
LASTLN DEC LINENUM
 LDA LINENUM
GETLN JMP GETTAB
 HEX 6F468590B97046859160 ; V1.1 의 남은 코드 조각 (쓰지 않는다)
GETLN_1 JSR CURPTR
 JSR PARAST
 LDA #$00
 STA LINECOL
 STA LINENUM

*--------------------------------------------------------------
* 긴 문단에서 멈추던 버그
* 커서를 위로 옮길 때 문단의 줄마다 시작 주소를 표($466F)에 적는다. 표는 54줄분인데
* 검사가 없어, 줄바꿈 없이 약 2,100자가 넘는 문단에서는 바로 뒤의 프로그램을
* 덮어쓰고 멈추었다.
* 필요한 것은 커서 바로 위의 10여 줄뿐이므로 32줄을 돌려 쓰는 표로 바꾸었다.
* $7C = 문단의 처음부터 센 줄 번호
*--------------------------------------------------------------
GETLN_2 JSR PUTTAB
 JMP GETLN_3
 HEX 996F46A591997046E67C ; V1.1 의 남은 코드 조각 (쓰지 않는다)
GETLN_3 LDA PTR90
 CMP CUR
 BNE GETLN_4
 LDA PTR90+1
 CMP CUR+1
 BNE GETLN_4
 DEC LINENUM
 JMP LASTLN
GETLN_4 JSR PTRISCR
 BCS LASTLN
 JSR PTRINC
 BCS LASTLN
 INC LINECOL
 LDX LINECOL
 CPX #$28
 BCC GETLN_3
 LDX #$00
 STX LINECOL
 BEQ GETLN_2
*
* LINETAB : 문단의 처음부터 커서까지, 화면 줄마다 시작 주소를 LINTAB 에 적는다
LINETAB LDA #$00
 STA LINENUM
 STA LINECOL
LINETAB_1 JSR PUTTAB
 JMP LINETAB_2
 HEX 996F46A591997046E67C ; V1.1 의 남은 코드 조각 (쓰지 않는다)
LINETAB_2 JSR PTRISCR
 BCS LINETAB_3
 JSR PTRISCU
 BEQ LINETAB_3
 JSR PTRINC
 BCS LINETAB_3
 INC LINECOL
 LDX LINECOL
 CPX #$28
 BCC LINETAB_2
 LDX #$00
 STX LINECOL
 BEQ LINETAB_1
LINETAB_3 RTS
*
* LINTAB : 화면 줄의 시작 주소 32개를 돌려 쓰는 표
LINTAB HEX 00000000000000000000000000000000
 HEX 00000000000000000000000000000000
 HEX 00000000000000000000000000000000
 HEX 00000000000000000000000000000000
PUTTAB LDA LINENUM
 ASL A
 AND #$3F           ; 32줄 x 2바이트로 돌린다
 TAY
 LDA PTR90
 STA LINTAB,Y
 LDA PTR90+1
 STA LINTAB+1,Y
 INC LINENUM
 BNE PTR1
 LDA #$E0           ; 256줄을 넘으면 224 로. 32 의 배수라 표의 자리는 이어진다
 STA LINENUM
PTR1 RTS
*
* GETTAB : A = 줄 번호 -> PTR90 = 그 줄의 시작 주소
GETTAB ASL A
 AND #$3F
 TAY
 LDA LINTAB,Y
 STA PTR90
 LDA LINTAB+1,Y
 STA PTR90+1
 RTS
 HEX C6A7C6A660     ; V1.1 의 남은 코드 조각 (쓰지 않는다)
*
* PARAST : PTR90 을 문단의 처음으로
PARAST LDA #$00
 HEX 2C             ; BIT 명령: 다음 명령을 건너뛰게 한다
*
* PRVPARA : PTR90 을 앞 문단의 처음으로
PRVPARA LDA #$01
 STA $AA
PRVPARA_1 JSR PTRDEC
 BCS PRVPARA_2
 JSR PTRISCR
 BCC PRVPARA_1
 DEC $AA
 BPL PRVPARA_1
 JSR PTRINC
 CLC
PRVPARA_2 RTS
*
* PTRDEC : PTR90 을 한 셀 앞으로. C=1 이면 문서의 처음
PTRDEC SEC
 LDA #$67
 SBC PTR90
 LDA #$5F
 SBC PTR90+1
 BCC PTRDEC_1
 RTS
PTRDEC_1 SEC
 LDA PTR90
 SBC #$02
 STA PTR90
 LDA PTR90+1
 SBC #$00
 STA PTR90+1
 CLC
 RTS
*
* PTRINC : PTR90 을 한 셀 뒤로. C=1 이면 문서의 끝
PTRINC SEC
 LDA DEND
 SBC #$01
 STA STRPTR
 LDA DEND+1
 SBC #$00
 STA STRPTR+1
 LDA PTR90
 CMP STRPTR
 LDA PTR90+1
 SBC STRPTR+1
 BCC PTRINC_1
 RTS
PTRINC_1 CLC
 LDA PTR90
 ADC #$02
 STA PTR90
 LDA PTR90+1
 ADC #$00
 STA PTR90+1
 CLC
 RTS
*
* PTRINCB : PTR90 을 한 셀 뒤로. C=1 이면 화면의 마지막 셀
PTRINCB LDA PTR90
 CMP SCRBOT
 LDA PTR90+1
 SBC SCRBOT+1
 BCC PTRINC_1
 BEQ PTRINC_1
 RTS
*
* PUTB : 한 바이트를 내보낸다. X 는 지킨다
* CNT 를 올리고, 실제로 쓰는 중이면 $0200 버퍼에 모은다. 126바이트가 차면 쓴다.
PUTB INC CNT
 BNE PB1
 INC CNT+1
PB1 BIT DRY
 BMI PBR
 LDY BUFI
 STA INBUF,Y
 INC BUFI
 CPY #$7D
 BCC PBR
 JMP FLUSHB
PBR RTS
 HEX 60             ; V1.1 의 남은 코드 조각 (쓰지 않는다)
*
* PARAEND : PTR90 을 문단의 끝(줄바꿈 다음)으로
PARAEND LDA #$01
 STA $AA
PARAEND_1 JSR PTRISCR
 BCS PARAEND_3
 JSR PTRINC
 BCC PARAEND_1
PARAEND_2 RTS
PARAEND_3 JSR PTRINC
 BCS PARAEND_2
 DEC $AA
 BNE PARAEND_1
 CLC
 RTS
*
* NXTLINE : PTR90 을 다음 화면 줄의 처음으로
NXTLINE LDA COL
 STA LINECOL
NXTLINE_1 JSR PTRISCR
 BCS NXTLINE_3
 JSR PTRINC
 BCS NXTLINE_2
 INC LINECOL
 INC LINECOL
 LDX LINECOL
 CPX #$4F           ; 줄 끝인가?
 BCC NXTLINE_1
NXTLINE_2 CLC
 RTS
NXTLINE_3 JMP PTRINC
*
* INCTOT : 부르는 곳이 없다
INCTOT LDA ROWN
 CMP TOTROW
 LDA ROWN+1
 SBC TOTROW+1
 BCC INCROWN
 RTS
*
* INCROWN : 행 번호를 하나 올린다
INCROWN INC ROWN
 BNE INCROWN_1
 INC ROWN+1
INCROWN_1 RTS
*
* REDRAWA : 화면 전체를 다시 그린다
REDRAWA JSR SAVXY
 LDX #$02
 STX ROW
 LDA #$FF
 STA CLRFLG
 LDA SCRTOP+1
 LDY SCRTOP
*
* REDRAWP : A/Y 주소의 글부터 지금 줄 아래를 그린다. $DB = $FF 이면 남는 줄을 지운다
REDRAWP STA PTR90+1
 STY PTR90
 LDA SAVCOL
 STA CURCOL
 LDA SAVROW
 STA CURROW
REDRAWP_1 JSR DRAWLN
 BCS REDRAWP_2
 JSR NXTROW
 BCC REDRAWP_1
REDRAWP_2 JSR PTRDEC
 JSR PTRBOT
 INC ROW
 LDX ROW
 CPX #$0C           ; 본문의 맨 아래를 지났나?
 BCS REDRAWP_3
 LDX CLRFLG
 BEQ REDRAWP_3
 JSR CLRBLW
REDRAWP_3 LDA CURCOL
 STA COL
 LDA CURROW
 STA ROW
 RTS
*
* DRAWLN : PTR90 부터 화면 한 줄을 그린다. 블럭 안의 글자는 반전한다. 커서를 만나면 자리를 적어 둔다
* C=1 이면 문서의 끝
DRAWLN LDA #$00
 STA COL
DRAWLN_1 JSR PTRISCU
 BNE DRAWLN_2
 LDA COL
 STA CURCOL
 LDA ROW
 STA CURROW
DRAWLN_2 LDA HILITE
 BEQ DRAWLN_4
 LDA UNLEN
 BNE DRAWLN_4
 LDA PTR90
 CMP BLKB
 LDA PTR90+1
 SBC BLKB+1
 BCS DRAWLN_3
 LDX #$00
 HEX 2C             ; BIT 명령: 다음 명령을 건너뛰게 한다
DRAWLN_3 LDX #$FF
 STX INVERS
 LDA BLKE
 CMP PTR90
 LDA BLKE+1
 SBC PTR90+1
 BCC DRAWLN_4
 LDX INVERS
 CPX #$00
 BEQ DRAWLN_4
 LDX #$FF
 HEX 2C             ; BIT 명령: 다음 명령을 건너뛰게 한다
DRAWLN_4 LDX #$00
 STX INVERS
 LDY #$00
 LDA (PTR90),Y
 TAX
 INY
 LDA (PTR90),Y
 TAY
 TXA
 STA CELLLO
 JSR PTRINC
 BCS DRAWLN_5
 LDA CELLLO
 JSR PUTCELL
 JSR NXTCOLT
 BCC DRAWLN_1
 CLC
DRAWLN_5 PHP
 JSR CLREOLN
 LDA #$00
 STA INVERS
 PLP
 RTS
*
* STREAM : BSAVE 의 본문 쓰기를 대신한다
* DOS 가 화일을 열고 주소와 길이를 쓴 다음, 본문을 쓰러 가는 JMP $E3FF 를
* HOOK 이 이리로 돌려 놓았다.
STREAM JSR UNHOOK
 LDA #$00
 STA DRY
 STA BUFI
 JSR ENC
 JSR FLUSHB
 JMP BSVEND         ; DOS 로 돌아가 파일을 닫는다
 HEX B006204B4C90E71860 ; V1.1 의 남은 코드 조각 (쓰지 않는다)
*
* SHOWCUR : 커서가 화면 안에 보이게 한다. 한 줄 벗어났으면 말고, 멀면 다시 그린다
SHOWCUR JSR CURPTR
 JSR LINEST
 JSR ABVTOP
 BCC SHOWCUR_3
 JSR BLWBOT
 BCS SHOWCUR_1
 JSR PASTEND
 BCC SHOWCUR_2
 LDA SCRBOT
 STA CUR
 LDA SCRBOT+1
 STA CUR+1
SHOWCUR_1 JMP CALCXY
SHOWCUR_2 JMP SHOWDN
SHOWCUR_3 JSR NEWTOP
 JSR ISFAR
 BCC SHOWCUR_4
 JMP REDRAWA
SHOWCUR_4 JSR SCRLDN
 LDA CUR
 PHA
 LDA CUR+1
 PHA
 LDA OLDCUR
 STA CUR
 LDA OLDCUR+1
 STA CUR+1
 JSR CURPTR
 LDA SAVCOL
 STA LINECOL
 JSR LINEUP1
 JSR PTRTOP
 PLA
 STA CUR+1
 PLA
 STA CUR
 JSR SETBOT
 JSR TOPPTR
 LDA #$02
 STA ROW
 JSR DRAWLN
 JMP CALCXY
*
* SHOWDN : 커서가 화면 아래로 벗어났을 때
SHOWDN JSR SAVTOP
 JSR NEWTOP
 JSR ISFAR
 BCC SHOWDN_1
 JMP REDRAWA
SHOWDN_1 JSR RSTTOP
 JSR TOPDOWN
 JSR SCRLUP
 LDY #$0B
 STY ROW
 JSR ROWPTR
 JSR DRAWLN
 JSR PTRDEC
 JSR PTRBOT
 JMP CALCXY
*
* NEWTOP : 커서까지의 거리를 재고, 멀면 화면의 첫 셀을 새로 정한다
NEWTOP JSR LINDIST
 BCS NEWTOP_1
 RTS
NEWTOP_1 JSR SETTOP
 JSR PTRTOP
 SEC
 RTS
*
* LINDIST : 앞 커서($50/$51)와 새 커서 사이의 화면 줄 수를 센다
LINDIST LDX #$00
 STX DIST
 STX DIST+1
 LDA OLDCUR
 CMP CUR
 LDA OLDCUR+1
 SBC CUR+1
 BCC LINDIST_1
 JMP LINDISU
 HEX 1860           ; V1.1 의 남은 코드 조각 (쓰지 않는다)
LINDIST_1 LDA OLDCUR
 STA PTR90
 LDA OLDCUR+1
 STA PTR90+1
 LDA COL
 PHA
 LDA SAVCOL
 STA COL
LINDIST_2 JSR PTRISCU
 BNE LINDIST_4
LINDIST_3 PLA
 STA COL
 JMP ISFAR
LINDIST_4 JSR PTRISCR
 BCC LINDIST_5
 LDX #$50
 STX COL
LINDIST_5 JSR PTRINC
 BCS LINDIST_3
 JSR NXTCOL
 BCC LINDIST_2
 JSR INCDIST
 JSR ISFAR
 BCS LINDIST_3
 LDA #$00
 STA COL
 BEQ LINDIST_2
LINDISU JSR CURPTR
 JSR LINEST
 JSR CURPTR
LINDISU_1 LDA PTR90
 CMP OLDCUR
 BNE LINDISU_3
 LDA PTR90+1
 CMP OLDCUR+1
 BNE LINDISU_3
LINDISU_2 JMP ISFAR
LINDISU_3 JSR PTRISCR
 BCC LINDISU_4
 LDX #$50
 STX COL
LINDISU_4 JSR PTRINC
 BCS LINDISU_2
 JSR NXTCOL
 BCC LINDISU_1
 JSR INCDIST
 JSR ISFAR
 BCS LINDISU_5
 LDA #$00
 STA COL
 BEQ LINDISU_1
LINDISU_5 RTS
*
* LINEST : PTR90 을 커서가 있는 화면 줄의 처음으로
LINEST JSR PARAST
LINEST_1 LDX #$00
 STX COL
LINEST_2 JSR PTRISCU
 BNE LINEST_4
LINEST_3 RTS
LINEST_4 JSR PTRINC
 BCS LINEST_3
 JSR NXTCOL
 BCC LINEST_2
 BCS LINEST_1
*
* SETTOP : 커서가 화면 가운데쯤 오도록 첫 셀을 정한다
SETTOP LDA CUR
 CMP #$67
 BNE SETTOP_1
 LDA CUR+1
 CMP #$5F
 BNE SETTOP_1
 JMP CURPTR
SETTOP_1 JSR CURPTR
 LDA #$05
 STA BACKCNT
*
* BACKLN : PTR90 에서 화면 줄 $4A02 개만큼 거슬러 올라간다
BACKLN JSR PARAST
 LDA PTR90
 PHA
 LDA PTR90+1
 PHA
 JSR LINETAB
 PLA
 STA PTR90+1
 PLA
 STA PTR90
 LDA LINENUM
 CMP BACKCNT
 BCS BACKLN_1
 SEC
 LDA BACKCNT
 SBC LINENUM
 STA BACKCNT
 JSR PTRDEC
 BCC BACKLN
 RTS
BACKLN_1 SEC
 LDA LINENUM
 SBC BACKCNT
 JMP GETLN
BACKCNT DFB $00
*
* ISFAR : 두 줄 이상 떨어졌으면 C=1
ISFAR LDA DIST
 CMP #$02
 LDA DIST+1
 SBC #$00
 RTS
*
* CALCXY : 화면의 첫 셀부터 세어 커서의 줄과 칸을 구한다
CALCXY LDX #$02
 STX ROW
 JSR TOPPTR
CALCXY_1 LDX #$00
 STX COL
CALCXY_2 JSR PTRISCU
 BNE CALCXY_3
 RTS
CALCXY_3 JSR PTRISCR
 BCC CALCXY_4
 LDX #$50
 STX COL
CALCXY_4 JSR PTRINCB
 BCS CALCXY_5
 JSR NXTCOL
 BCC CALCXY_2
 JSR NXTROW
 BCC CALCXY_1
CALCXY_5 RTS
*
* REDRLN : 커서가 있는 줄부터 다시 그린다. 아래는 지우지 않는다
REDRLN LDY ROW
 JSR ROWPTR
 JSR SAVXY
 LDA PTR90+1
 LDY PTR90
 LDX #$00
 STX CLRFLG
 JMP REDRAWP
*
* REDRBLW : 커서가 있는 줄부터 다시 그리고 남는 줄을 지운다
REDRBLW LDY ROW
 JSR ROWPTR
 JSR SAVXY
 LDA PTR90+1
 LDY PTR90
 LDX #$FF
 STX CLRFLG
 JMP REDRAWP
*
* ROWPTR : PTR90 = 화면 줄 Y 의 첫 셀
ROWPTR LDA #$00
XYPTR0 STA TCOL2
 STY TROW2
 LDX #$02
 STX TROW
 JSR TOPPTR
XYPTR0_1 LDX #$00
 STX TCOL
XYPTR0_2 LDA TCOL
 CMP TCOL2
 BNE XYPTR0_3
 LDA TROW
 CMP TROW2
 BNE XYPTR0_3
 CLC
 RTS
XYPTR0_3 JSR PTRISCR
 BCC XYPTR0_4
 LDX #$50
 STX TCOL
XYPTR0_4 JSR PTRINC
 BCS XYPTR0_5
 JSR NXTCOL2
 BCC XYPTR0_2
 JSR NXTROW2
 BCC XYPTR0_1
XYPTR0_5 JSR PTRDEC
 RTS
*
* COLPTR : PTR90 = 그 줄에서 칸 X 의 셀. 줄이 짧으면 마지막 셀
COLPTR STX TCOL2
 LDA #$00
 STA TCOL
COLPTR_1 JSR PTRISCR
 BCS COLPTR_2
 LDX TCOL
 CPX TCOL2
 BNE COLPTR_3
COLPTR_2 LDA TCOL
 RTS
COLPTR_3 JSR PTRINC
 BCS COLPTR_2
 JSR NXTCOL2
 BCC COLPTR_1
 BCS COLPTR_2
*
* XYPTR : PTR90 = 지금 줄의 칸 A 의 셀
XYPTR PHA
 LDY ROW
 JSR ROWPTR
 PLA
 TAX
 JMP COLPTR
*
* TOPDOWN : 화면의 첫 셀을 한 줄 아래로
TOPDOWN LDY #$03
 JSR ROWPTR
 JMP PTRTOP
*
* SETBOT : 화면의 마지막 셀을 다시 구한다
SETBOT LDA #$4F
 LDY #$17
 JSR XYPTR0
 JMP PTRBOT
*
* OLDCMP1 : 부르는 곳이 없다
OLDCMP1 LDA #$5F
 CMP CUR
 LDA #$67
 SBC CUR+1
 RTS
*
* PASTEND : 커서가 문서 끝 밖이면 C=1
PASTEND LDA CUR
 CMP DEND
 LDA CUR+1
 SBC DEND+1
 RTS
*
* ATLAST : 커서가 마지막 셀이거나 그 뒤이면 C=1
ATLAST SEC
 LDA DEND
 SBC #$02
 STA STRPTR
 LDA DEND+1
 SBC #$00
 STA STRPTR+1
 LDA CUR
 CMP STRPTR
 STA TMPA4
 LDA CUR+1
 SBC STRPTR+1
 ORA TMPA4
 RTS
*
* ABVTOP : 커서가 화면보다 위이면 C=0
ABVTOP LDA CUR
 CMP SCRTOP
 LDA CUR+1
 SBC SCRTOP+1
 RTS
*
* OLDCMP2 : 부르는 곳이 없다
OLDCMP2 LDA SCRTOP
 CMP CUR
 LDA SCRTOP+1
 SBC SCRTOP+1
 RTS
*
* BLWBOT : 커서가 화면보다 아래이면 C=0
BLWBOT LDA SCRBOT
 CMP CUR
 LDA SCRBOT+1
 SBC CUR+1
 RTS
*
* OLDCMP3 : 부르는 곳이 없다
OLDCMP3 LDA CUR
 CMP SCRBOT
 LDA CUR+1
 SBC SCRBOT+1
 RTS
*
* TOPPTR : PTR90 = 화면의 첫 셀
TOPPTR LDA SCRTOP
 STA PTR90
 LDA SCRTOP+1
 STA PTR90+1
 RTS
*
* PTRTOP : 화면의 첫 셀 = PTR90
PTRTOP LDA PTR90
 STA SCRTOP
 LDA PTR90+1
 STA SCRTOP+1
 RTS
*
* PTRBOT : 화면의 마지막 셀 = PTR90
PTRBOT LDA PTR90
 STA SCRBOT
 LDA PTR90+1
 STA SCRBOT+1
 RTS
*
* BOTPTR : PTR90 = 화면의 마지막 셀
BOTPTR LDA SCRBOT
 STA PTR90
 LDA SCRBOT+1
 STA PTR90+1
 RTS
*
* CURPTR : PTR90 = 커서
CURPTR LDA CUR
 STA PTR90
 LDA CUR+1
 STA PTR90+1
 JMP POLLKEY
*
* PTRCUR : 커서 = PTR90
PTRCUR LDA PTR90
 STA CUR
 LDA PTR90+1
 STA CUR+1
 RTS
*
* PTRC2 : 복사할 곳 = PTR90
PTRC2 LDA PTR90
 STA CPDST
 LDA PTR90+1
 STA CPDST+1
 RTS
*
* PTRC0 : 복사할 원본 = PTR90
PTRC0 LDA PTR90
 STA CPSRC
 LDA PTR90+1
 STA CPSRC+1
 RTS
SAVTOP LDA SCRTOP
 STA SAVTOPP
 LDA SCRTOP+1
 STA SAVTOPP+1
 RTS
RSTTOP LDA SAVTOPP
 STA SCRTOP
 LDA SAVTOPP+1
 STA SCRTOP+1
 RTS

*--------------------------------------------------------------
* 찾기와 바꾸기
* V1.1 의 검색은 도중에 틀리면 이미 지나온 글자부터 다시 보지 않아 "aaab"에서 "aab"를
* 못 찾았고, 커서 자리의 낱말도 건너뛰었다. 한 칸씩 옮기며 처음부터 견주도록 새로 썼다.
* $0800 = 검색어 셀, $0319 = 검색어 길이(바이트), $E0/$E1 = 견줄 마지막 자리
* 결과: 찾으면 커서를 옮기고 $DD/$DE = 찾은 주소. 못 찾으면 $DE = $FF
* SNEXT : ^L 다음 찾기. 커서 다음 칸부터
*--------------------------------------------------------------
SNEXT JSR SINIT
 JMP SNX
*
* SFIRST : ^Q^F, ^Q^A 의 첫 찾기. 커서 칸부터
SFIRST JSR SINIT
SLOOP LDA LASTCMP
 CMP PTR90
 LDA LASTCMP+1
 SBC PTR90+1
 BCC SNONE          ; 남은 글이 검색어보다 짧다
 LDY #$00
SCMP LDA (PTR90),Y
 CMP FINDBUF,Y
 BNE SNX            ; 다르면 한 칸 뒤에서 처음부터
 INY
 CPY FINDLEN
 BNE SCMP
 LDA PTR90
 STA CUR
 STA FNDPTR
 LDA PTR90+1
 STA CUR+1
 STA FNDPTR+1
 JMP SHOWCUR        ; 찾은 자리가 보이게 화면을 옮긴다
SNX CLC
 LDA PTR90
 ADC #$02
 STA PTR90
 BCC SLOOP
 INC PTR90+1
 JSR POLLKEY        ; 256바이트마다 키보드를 읽어 둔다
 BNE SLOOP
SNONE JMP NOTFND    ; "못 찾았습니다"
*
* SINIT : 찾기 준비. 마지막으로 견줄 자리 = 문서 끝 - 검색어 길이
SINIT JSR SAVCUR
 JSR CURPTR
 LDA #$FF
 STA FNDPTR+1
 SEC
 LDA DEND
 SBC FINDLEN
 STA LASTCMP
 LDA DEND+1
 SBC #$00
 STA LASTCMP+1
 LDA FINDLEN
 BNE SI1
 PLA
 PLA
 JMP SNONE
SI1 RTS
*
* SVPRE : 메뉴 4 저장. 문서 전체를 구간으로 잡고 EXLEN 으로
SVPRE LDA #<TXT
 STA SVS
 LDA #>TXT
 STA SVS+1
 LDA DEND
 STA END
 LDA DEND+1
 STA END+1
 JMP EXLEN
*
* SAVCUR : 명령을 실행하기 전의 커서와 칸을 보관한다. SHOWCUR 가 거리를 잴 때 쓴다
SAVCUR LDA CUR
 STA OLDCUR
 LDA CUR+1
 STA OLDCUR+1
 LDA COL
 STA SAVCOL
 LDA ROWN
 STA OLDROWN
 LDA ROWN+1
 STA OLDROWN+1
 RTS
INCDIST INC DIST
 BNE INCDIST_1
 INC DIST+1
INCDIST_1 RTS
DECDIST LDA DIST
 BNE DECDIST_1
 DEC DIST+1
DECDIST_1 DEC DIST
 RTS
*
* INCTOT1 : 부르는 곳이 없다
INCTOT1 INC TOTROW
 BNE INCTOT1_1
 INC TOTROW+1
INCTOT1_1 RTS
DECTOT LDA TOTROW
 BNE DECTOT_1
 DEC TOTROW+1
DECTOT_1 DEC TOTROW
 RTS
*
* PTRISCR : PTR90 이 줄바꿈 위인가. C=1 이면 그렇다
PTRISCR JSR POLLKEY
 LDY #$00
 LDA (PTR90),Y
 CMP #$FF           ; 영문/특수 문자의 셀인가?
 BNE PTRISCR_1
 INY
 LDA (PTR90),Y
 CMP #$0D           ; 줄바꿈?
 BNE PTRISCR_1
 SEC
 RTS
PTRISCR_1 CLC
 RTS
*
* NXTCOL : 한 글자 폭만큼 오른쪽. C=1 이면 줄이 찼다
NXTCOL INC COL
 INC COL
NXTCOLT LDX COL
 CPX #$4F           ; 줄 끝인가?
 RTS
*
* NXTROW : 한 줄 아래. C=1 이면 화면이 찼다
NXTROW INC ROW
 LDX ROW
 CPX #$0C           ; 본문의 맨 아래를 지났나?
 RTS
*
* PTRISCU : PTR90 이 커서와 같은가 (Z)
PTRISCU LDA PTR90
 CMP CUR
 BNE PTRISCU_1
 LDA PTR90+1
 CMP CUR+1
PTRISCU_1 RTS
NXTCOL2 INC TCOL
 INC TCOL
 LDX TCOL
 CPX #$4F           ; 줄 끝인가?
 RTS
NXTROW2 INC TROW
 LDX TROW
 CPX #$0C           ; 본문의 맨 아래를 지났나?
 RTS
*
* CURINC : 커서를 한 셀 뒤로
CURINC CLC
 LDA CUR
 ADC #$02
 STA CUR
 LDA CUR+1
 ADC #$00
 STA CUR+1
 RTS
*
* CURDEC : 커서를 한 셀 앞으로
CURDEC SEC
 LDA CUR
 SBC #$02
 STA CUR
 LDA CUR+1
 SBC #$00
 STA CUR+1
 RTS
*
* ROWSAFT : 커서 뒤 문단의 끝까지 화면 줄 수를 센다 ($BB/$BC). 넣거나 지운 뒤 몇 줄을 다시 그릴지 정한다
ROWSAFT JSR CNTINIT
 JSR CNTROWS
 LDX COL
 CPX #$4E
 BNE ROWSAFT_2
ROWSAFT_1 LDX #$FF
 STX DIST
 STX DIST+1
ROWSAFT_2 LDA TCOL2
 STA COL
 RTS
CNTROWS JSR PTRISCR
 BCS CNTROWS_1
 JSR PTRINC
 BCS CNTROWS_1
 JSR NXTCOL
 BCC CNTROWS
 LDX #$00
 STX COL
 JSR INCDIST
 JMP CNTROWS
CNTROWS_1 RTS
ROWSDEL JSR CNTINIT
 JSR ISCR
 BCC ROWSDEL_1
 BCS ROWSAFT_1
ROWSDEL_1 JSR CNTROWS
 LDX COL
 CPX #$00
 BNE ROWSAFT_2
 BEQ ROWSAFT_1
ROWSTO JSR CNTINIT
 JSR CNTROWS
 LDA TCOL2
 STA COL
 RTS
ROWSNEW LDA DIST
 PHA
 LDA DIST+1
 PHA
 JSR ROWSTO
 LDA DIST
 STA ROWCNT2
 LDA DIST+1
 STA ROWCNT2+1
 PLA
 STA DIST+1
 PLA
 STA DIST
 RTS
CNTINIT JSR CURPTR
 LDA COL
 STA TCOL2
 LDX #$01
 STX DIST
 DEX
 STX DIST+1
 RTS
*
* PUTBLNK : 커서 자리에 공백 셀을 쓴다
PUTBLNK LDY #$00
 LDA #$FF
 STA (CUR),Y
 INY
 LDA #$20
 STA (CUR),Y
 RTS

*--------------------------------------------------------------
* 명령 실행과 저장 방법
* V1.1 에서 아무도 부르지 않던 루틴의 자리($4D12-$4DA5)를 쓴다.
* DISP : 명령을 실행하기 직전에 거친다 (A = 키)
* 커서가 문서 끝 밖이면 끝 셀을 먼저 만든다. 그 밖에 명령표에서 빼낸 두 키를 처리한다.
* 명령 실행 직전: 커서가 문서 끝 밖이면 끝 셀을 만든다
*--------------------------------------------------------------
DISP PHA
 LDA CUR
 CMP DEND
 LDA CUR+1
 SBC DEND+1
 BCC DISP1
 JSR ENDCEL
 LDA CUR
 STA SCRBOT         ; 화면의 마지막 셀도 맞춘다
 LDA CUR+1
 STA SCRBOT+1
DISP1 PLA
 BNE DISP2
 JMP C_HANENG       ; ^@ (솔리드 애플): 한글/영문
DISP2 CMP #$7F      ; DEL 은
 BNE DISP3
 LDA #$08           ; DEL = ^H
DISP3 JMP DOCMD
*
* BSFIX : 백스페이스. 문서 처음에서는 아무 일도 하지 않는다
* V1.1 은 첫 글자 위에서 누르면 그 글자를 지웠다
BSFIX LDA CUR
 CMP #<TXT
 BNE BSF1
 LDA CUR+1
 CMP #>TXT
 BEQ BSFR
BSF1 JSR C_LEFT
 JMP C_DEL
BSFR RTS
*
* PLIM : 검색어/치환어를 30자($3C 바이트)로 제한한다. V1.1 은 버퍼를 넘어 썼다
PLIM LDA INPPTR
 CMP #$3C
 BCC PLIM1
 JSR CLRCOMP
 LDA #$20
 JSR PUTENG
 PLA
 PLA
 RTS
PLIM1 LDY #$00
 LDA CELLHI
 JMP STOCELL_1
*
* TOGTXT : ^O^S 저장 방법 전환 (일반 / 텍스트만). 안내문을 보이고 키를 기다린다
TOGTXT LDA TXTF     ; ^O ^S
 EOR #$80
 STA TXTF
 BMI TT1
 LDA #>MGEN
 LDY #<MGEN
 BNE TT2
TT1 LDA #>MTXT
 LDY #<MTXT
TT2 JMP MSGKEY
*
* TAILBK : 블럭 읽기에 실패했을 때 밀어 둔 뒤쪽 문서를 커서 자리로 되돌린다
* V1.1 은 옮길 주소를 잘못 넣고 있었다
TAILBK LDX CPDST
 LDY CPDST+1
 STX CPSRC
 STY CPSRC+1
 LDX CUR
 LDY CUR+1
 STX CPDST
 STY CPDST+1
 JMP COPYUP
*
* FLUSHB : 모인 바이트를 DOS 화일 관리자로 쓴다. X 는 지킨다
* 화일 관리자 변수  $BFE6 명령(4 쓰기)  $BFE7 종류(2 구간)
*                   $BFEC/ED 길이       $BFEE/EF 주소($0200)
* 자리가 모자라 FLA, FLB, FLC, FLD 로 나누어 빈틈에 넣었다.
FLUSHB STX XSV
 LDY BUFI
 BEQ FL1
 LDX #$00
 JSR FLA
 JSR FLB
 JSR FLC
 BEQ FL1
 JSR FLD
FL1 LDX XSV
 RTS
*
* CRBETW : 앞에 센 자리와 커서 사이에 줄바꿈이 있는지 본다. C=1 이면 있다
CRBETW LDA POSOLD
 CMP CUR
 LDA POSOLD+1
 SBC CUR+1
 BCC CRBETW_2
 JMP CRBETW_5
CRBETW_1 CLC
 RTS
CRBETW_2 LDA POSOLD
 STA PTR90
 LDA POSOLD+1
 STA PTR90+1
CRBETW_3 JSR PTRISCU
 BEQ CRBETW_1
 JSR PTRISCR
 BCC CRBETW_4
 RTS
CRBETW_4 JSR PTRINC
 BCS CRBETW_1
 BCC CRBETW_3
CRBETW_5 JSR CURPTR
CRBETW_6 LDA PTR90
 CMP POSOLD
 BNE CRBETW_7
 LDA PTR90+1
 CMP POSOLD+1
 BEQ CRBETW_1
CRBETW_7 JSR PTRISCR
 BCC CRBETW_8
 RTS
CRBETW_8 JSR PTRINC
 BCS CRBETW_1
 BCC CRBETW_6
*
* CNTROWN : 행 번호를 문서의 처음부터 센다. 키가 눌리면 그만둔다
CNTROWN JSR CRBETW
 BCC CNTROWN_7
 LDA ROW
 PHA
 LDA STATCOL+1
 STA ROW
 LDA STATCOL
 STA COL
 BIT CURVIS
 BMI CNTROWN_1
 LDA #$FF
 STA CURVIS
 JSR INVCUR
CNTROWN_1 LDX #$01
 STX ROWN
 DEX
 STX ROWN+1
 LDA #$5F
 STA PTR90+1
 LDA #$67
 STA PTR90
CNTROWN_2 JSR PTRISCU
 BNE CNTROWN_5
CNTROWN_3 LDA CUR
 STA POSOLD
 LDA CUR+1
 STA POSOLD+1       ; 명령의 피연산자를 고쳐 쓴다
CNTROWN_4 PLA
 STA ROW
 RTS
CNTROWN_5 JSR PTRISCR
 BCC CNTROWN_6
 JSR INCROWN
CNTROWN_6 JSR PTRINC
 BCS CNTROWN_3
 JSR POLLKEY
 JSR KEYPEND
 BPL CNTROWN_2
 PLA
 STA ROW
CNTROWN_7 PLA
 PLA
 RTS
*
* POSOLD : 행/열을 센 자리
POSOLD DFB $00,$00
*
* CNTCOLN : 열 번호를 문단의 처음부터 센다. 키가 눌리면 그만둔다
CNTCOLN JSR POLLKEY
 JSR KEYPEND
 BMI CNTCOLN_4
 LDA ROW
 PHA
 LDA STATCOL+1
 STA ROW
 LDA STATCOL
 STA COL
 BIT CURVIS
 BMI CNTCOLN_1
 LDA #$FF
 STA CURVIS
 JSR INVCUR
CNTCOLN_1 LDX #$01
 STX COLN
 DEX
 STX COLN+1
 JSR CURPTR
 JSR PARAST
CNTCOLN_2 JSR PTRISCU
 BEQ CNTROWN_4
 JSR PTRINCB
 BCS CNTROWN_4
 INC COLN
 BNE CNTCOLN_3
 INC COLN+1
CNTCOLN_3 JSR POLLKEY
 JSR KEYPEND
 BPL CNTCOLN_2
 PLA
 STA ROW
CNTCOLN_4 PLA
 PLA
 RTS
*
* C_HANENG : ^@ (Solid Apple), ^O^H 한글/영문 전환
C_HANENG LDA HANFLG
 EOR #$FF
 STA HANFLG
 JSR SHOWKB
 JMP POLLKEY
*
* C_CR : ^M 리턴. 삽입 모드면 밀어 넣고, 겹침 모드면 그 자리에 쓴다
C_CR LDA INSFLG
 BEQ C_CR_3
 LDA #$02
 STA INSLEN
 LDA #$00
 STA INSLEN+1
 JSR MKROOM
 LDA #$FF
 STA CELLHI
 LDA #$0D
 STA CELLLO
 JSR STOCUR
C_CR_1 LDA ROW
 CMP #$0B
 BCC C_CR_2
 JSR NEWLINE
 DEC ROW
C_CR_2 JSR REDRLN
 RTS
C_CR_3 LDY #$00
 LDA (CUR),Y
 CMP #$FF           ; 영문/특수 문자의 셀인가?
 BNE C_CR_4
 INY
 LDA (CUR),Y
 CMP #$0D           ; 줄바꿈?
 BNE C_CR_4
C_CR_4 JSR PUTCRC
 JMP C_CR_1
*
* C_UP : ^E 한 줄 위로
C_UP JSR SAVCUR
 LDA ROW
 CMP #$02
 BEQ UPSCRL
 DEC ROW
GOCOL LDA COL
 LDY ROW
 JSR XYPTR
GOPTR JSR PTRCUR
 JMP SHOWCUR
UPSCRL JSR LINEUP
 BCC UPSCRL_1
 RTS
UPSCRL_1 JSR SCRLDN
 JSR LINEUP
 JSR PTRTOP
 JSR SETBOT
 LDA COL
 PHA
 LDA #$02
 STA ROW
 JSR TOPPTR
 JSR DRAWLN
 JSR TOPPTR
 PLA
 TAX
 JSR COLPTR
 STA COL
 JSR PTRCUR
 RTS
*
* C_SCRTOP : ^Q^E 화면의 처음으로
C_SCRTOP JSR SAVCUR
 JSR TOPPTR
GOPTR2 JSR PTRCUR
 JMP SHOWCUR
*
* C_LEFT : ^S 한 글자 왼쪽
C_LEFT LDA CUR
 CMP #$67
 BNE C_LEFT_1
 LDA CUR+1
 CMP #$5F
 BNE C_LEFT_1
 RTS
C_LEFT_1 JSR SAVCUR
 JSR CURDEC
 JSR ISCR
 BCC C_LEFT_2
C_LEFT_2 JMP SHOWCUR
*
* C_RIGHT : ^D 한 글자 오른쪽. 문서 끝이면 공백을 덧붙이며 나아간다
C_RIGHT JSR SAVCUR
 JSR ATLAST
 BCS C_RIGHT_1
 JSR CURPTR
 JSR PTRINC
 JSR PTRCUR
 JMP SHOWCUR
C_RIGHT_1 LDY #$00
 LDA (CUR),Y
 CMP #$00
 BEQ C_RIGHT_3
 STA CELLHI
 INY
 LDA (CUR),Y
 STA CELLLO
C_RIGHT_2 JSR STOCUR
 LDA CELLHI
 LDY CELLLO
 JSR PUTCELL
 JSR CURNXT1
 RTS
C_RIGHT_3 LDA #$FF
 STA CELLHI
 LDA #$20
 STA CELLLO
 BNE C_RIGHT_2
*
* C_DOWN : ^X 한 줄 아래로
C_DOWN JSR SAVCUR
 JSR ATLAST
 BCC C_DOWN_1
 RTS
C_DOWN_1 JSR CURPTR
 LDA COL
 STA TCOL
 PHA
C_DOWN_2 JSR PTRISCR
 BCC C_DOWN_3
 LDA #$80
 STA COL
C_DOWN_3 JSR PTRINC
 BCS C_DOWN_6
 JSR NXTCOL
 BCC C_DOWN_2
 LDA #$00
 STA COL
C_DOWN_4 JSR PTRISCR
 BCS C_DOWN_6
 JSR PTRINC
 BCS C_DOWN_6
 LDA COL
 CMP TCOL
 BEQ C_DOWN_5
 JSR NXTCOL
 BCC C_DOWN_4
C_DOWN_5 JSR PTRDEC
*
* ^X 아래로 -> DNCK
C_DOWN_6 JSR DNCK
 PLA
 STA COL
 JMP SHOWCUR
*
* C_SCRBOT : ^Q^X 화면의 끝으로
C_SCRBOT JSR SAVCUR
 JSR BOTPTR
 JMP GOPTR2
*
* C_WORDL : ^A 한 단어 왼쪽
C_WORDL JSR SAVCUR
 JSR WORDL
 JMP SHOWCUR
*
* C_WORDR : ^F 한 단어 오른쪽
C_WORDR JSR ATLAST
 BEQ C_WORDR_1
 BCC C_WORDR_1
 RTS
C_WORDR_1 JSR SAVCUR
 JSR WORDR
 JMP SHOWCUR
*
* C_PGUP : ^R 앞 화면
C_PGUP JSR SAVCUR
 LDA SCRTOP
 CMP #$67
 BNE C_PGUP_1
 LDA SCRTOP+1
 CMP #$5F
 BNE C_PGUP_1
 JMP GOTOP
C_PGUP_1 JSR TOPPTR
 LDA #$0B
 STA BACKCNT
 JSR BACKLN
PGDRAW JSR PTRTOP
 LDA COL
 PHA
 LDA ROW
 PHA
 JSR REDRAWA
 PLA
 STA ROW
 PLA
 STA COL
 LDY ROW
 JSR XYPTR
 JSR PTRCUR
 JMP SHOWCUR
*
* C_PGDN : ^C 다음 화면
C_PGDN JSR SAVCUR
 CLC
 LDA SCRBOT
 ADC #$02
 STA TMPA4
 LDA SCRBOT+1
 ADC #$00
 STA TMPA4+1
 LDA TMPA4
 CMP DEND
 LDA TMPA4+1
 SBC DEND+1
 BCC C_PGDN_1
 JMP GOEND
C_PGDN_1 JSR BOTPTR
 JSR PTRCUR
 LDA COL
 PHA
 JSR LINEST
 JSR BOTPTR
 JSR NXTLINE
 PLA
 STA COL
 JMP PGDRAW
*
* C_LNBEG : ^Q^S 줄의 왼쪽 끝
C_LNBEG JSR SAVCUR
 LDA #$00
 STA COL
 JMP GOCOL
*
* C_LNEND : ^Q^D 줄의 오른쪽 끝
C_LNEND JSR SAVCUR
 LDA #$4E
 STA COL
 JMP GOCOL
*
* C_PARBEG : ^Q^J 문단의 처음
C_PARBEG JSR SAVCUR
 JSR CURPTR
 JSR PARAST
 JMP GOPTR
*
* C_PAREND : ^Q^K 문단의 끝
C_PAREND JSR SAVCUR
 JSR CURPTR
 JSR PARAEND
 JSR PTRDEC
 JMP GOPTR
*
* C_QE : ^Q^E
C_QE JMP C_SCRTOP
*
* C_QX : ^Q^X
C_QX JMP C_SCRBOT
*
* C_TOP : ^Q^R 문서의 처음
C_TOP JSR SAVCUR
GOTOP LDA #$5F
 LDY #$67
 STA CUR+1
 STY CUR
 JMP SHOWCUR
*
* C_END : ^Q^C 문서의 끝
C_END JSR SAVCUR
 LDA DEND
 CMP #$67
 BNE GOEND
 LDA DEND+1
 CMP #$5F
 BNE GOEND
 RTS
GOEND SEC
 LDA DEND
 SBC #$02
 STA CUR
 LDA DEND+1
 SBC #$00
 STA CUR+1
 JMP SHOWCUR
*
* C_MENU : ^K^D 편집을 끝내고 메뉴로. EDLOOP 의 복귀 주소를 버린다
C_MENU PLA
 PLA
 RTS
*
* C_INS : ^V 삽입/겹침 전환
C_INS LDA INSFLG
 EOR #$FF
 STA INSFLG
 JSR SHOWINS
 RTS
*
* INSONE : 커서 자리에 공백 한 셀을 밀어 넣는다
INSONE JSR ROWSAFT
 LDA #$FF
 CMP DIST
 BNE INSONE_1
 CMP DIST+1
 BNE INSONE_1
INSONE_1 LDA #$02
 STA INSLEN
 LDA #$00
 STA INSLEN+1
 JSR MKROOM
 JSR MRKINS1
 JSR PUTBLNK
REDRDEL LDA #$FF
 CMP DIST
 BNE REDRNRW
 CMP DIST+1
 BNE REDRNRW
 JMP REDRBLW
*
* REDRNRW : $BB/$BC 줄만큼만 다시 그린다
REDRNRW LDA ROW
 STA TROW2
 LDY ROW
 JSR ROWPTR
REDRNRW_1 JSR DRAWLN
 JSR NXTROW
 BCS REDRNRW_2
 JSR DECDIST
 BNE REDRNRW_1
REDRNRW_2 LDA TROW2
 STA ROW
 JSR SETBOT
 JMP CALCXY
*
* C_NEWLN : ^N 커서 자리에 새 줄을 넣는다
C_NEWLN LDA #$02
 STA INSLEN
 LDA #$00
 STA INSLEN+1
 JSR MKROOM
 LDY #$00
 LDA #$FF
 STA (CUR),Y
 INY
 LDA #$0D
 STA (CUR),Y
 JSR MRKINS1
 JMP REDRBLW
*
* C_PADLN : ^Q^N 줄의 나머지를 공백으로 밀어 넣는다. 많이 넣을 때 빠르다
C_PADLN SEC
 LDA #$A0
 SBC COL
 JSR INSBLNK
 JMP REDRLN
*
* INSBLNK : 공백 A 바이트를 밀어 넣는다
INSBLNK STA INSLEN
 LDY #$00
 STY INSLEN+1
 JSR MKROOM
 LDA CUR
 PHA
 LDA CUR+1
 PHA
 LDA INSLEN
 LSR A
 TAX
INSBLNK_1 JSR PUTBLNK
 JSR CURINC
 DEX
 BNE INSBLNK_1
 PLA
 STA CUR+1
 PLA
 STA CUR
 JMP MRKINSN
*
* C_DEL : ^G 커서의 글자를 지운다. 지운 글자는 복구 버퍼로
C_DEL JSR ROWSDEL
*
* ^G 지우기: 끝 셀은 지우지 않는다 ($4AE6 = 커서가 마지막 셀인가)
 JSR ATLAST
 BCC C_DEL_1
 RTS
C_DEL_1 JSR CURINC
 JSR CURC0
 JSR CURDEC
 JSR CURPTR
 JSR PTRISCR
 BCC C_DEL_2
 JSR DECTOT
C_DEL_2 JSR CUTTO
 JSR MRKDEL1
 JMP REDRDEL
*
* ^H 백스페이스 -> BSFIX
C_BS JMP BSFIX
 HEX 4C7C51         ; V1.1 의 남은 코드 조각 (쓰지 않는다)
*
* C_DELWRD : ^T 오른쪽 단어를 지운다
C_DELWRD JSR SAVCUR
 JSR PTRISCR
 BCC OLDDELW_1
 RTS
*
* OLDDELW : 부르는 곳이 없다
OLDDELW JSR WORDR
 JSR CUTEND
 JMP REDRBLW
OLDDELW_1 JSR ROWSTO
 JSR CUTBEG
 JSR ATLAST
 BCC OLDDELW_2
 RTS
OLDDELW_2 JSR WORDEND
 JSR CUTEND
 JSR ROWSNEW
 LDA ROWCNT2
 CMP DIST
 BNE OLDDELW_3
 LDA ROWCNT2+1
 CMP DIST+1
 BNE OLDDELW_3
 JMP REDRNRW
OLDDELW_3 JMP REDRBLW
*
* C_DELLN : ^Y 화면의 한 줄을 지운다
C_DELLN JSR SAVCUR
 JSR PASTEND
 BCS C_DELEOP_1
 JSR CURPTR
 LDA #$00
 STA COL
 LDY ROW
 JSR XYPTR
 JSR PTRCUR
 JSR CUTBEG
 LDA #$4E
 STA COL
 LDY ROW
 JSR XYPTR
 JSR PTRCUR
*
* ^Y 한 줄 지우기에서 커서를 줄 끝으로 옮긴 뒤
 JSR ENDCK
 NOP
 NOP
 JSR ISCR
 BCS C_DELPAR_1
 JSR CURINC
 JSR CUTEND
 LDX ROW
 JSR CLRROW
 JMP REDRBLW
*
* C_DELPAR : ^Q^H 문단을 지운다
C_DELPAR JSR SAVCUR
 JSR PASTEND
 BCS C_DELEOP_1
 JSR CURPTR
 JSR PARAST
 JSR PTRCUR
 JSR TOPARB
 JSR CUTBEG
 JSR TOPARE
 JSR PASTEND
 BCS C_DELEOP_1
C_DELPAR_1 JSR CURINC
DELDRAW JSR CUTEND
 JSR DECTOT
*
* ^Q^H 문단 지우기 뒤 화면 전체를 다시 그린다. V1.1 은 윗줄에 옛 내용이 남았다
 JMP REDRAWA
*
* C_DELEOP : ^Q^Y 커서부터 문단의 끝까지 지운다
C_DELEOP JSR CUTBEG
 JSR TOPARE
 JMP DELDRAW
C_DELEOP_1 RTS
*
* TOPARE : 커서를 문단의 마지막 셀로
TOPARE JSR CURPTR
 JSR PARAEND
 JSR PTRDEC
 JMP PTRCUR
*
* TOPARB : 커서를 문단의 처음으로 옮긴 뒤 화면을 맞춘다
TOPARB JSR CURPTR
 JSR LINEST
 JSR ABVTOP
 BCC TOPARB_3
 JSR BLWBOT
 BCS TOPARB_1
 JSR PASTEND
 BCC TOPARB_2
 LDA SCRBOT
 STA CUR
 LDA SCRBOT+1
 STA CUR+1
TOPARB_1 JMP CALCXY
TOPARB_2 JMP SHOWDN
TOPARB_3 JSR NEWTOP
 BCC TOPARB_4
 JMP CALCXY
TOPARB_4 JSR SETTOP
 JSR PTRTOP
 JMP CALCXY
*
* COPYUP : $C0 에서 $C2 로 $C4/$C5 바이트를 앞에서부터 복사한다.
* 주소를 LDA/STA 의 피연산자에 써 넣어 빠르게 돈다. 256바이트마다 POLLKEY
COPYUP LDA CPSRC
 STA COPYUP_3+1     ; 명령의 피연산자를 고쳐 쓴다
 LDA CPSRC+1
 STA COPYUP_3+2     ; 명령의 피연산자를 고쳐 쓴다
 LDA CPDST
 STA COPYUP_6+1     ; 명령의 피연산자를 고쳐 쓴다
 LDA CPDST+1
 STA COPYUP_6+2     ; 명령의 피연산자를 고쳐 쓴다
 LDX CPLEN+1
 BEQ COPYUP_4
COPYUP_1 LDA #$00
COPYUP_2 STA CPYCNT
 LDY #$00
COPYUP_3 LDA $FFFF,Y
COPYUP_6 STA $FFFF,Y
 INY
 CPY CPYCNT
 BNE COPYUP_3
 INC COPYUP_3+2     ; 명령의 피연산자를 고쳐 쓴다
 INC COPYUP_6+2     ; 명령의 피연산자를 고쳐 쓴다
 CPX #$00
 BEQ COPYUP_5
 JSR POLLKEY
 DEX
 BNE COPYUP_1
COPYUP_4 LDA CPLEN
 BNE COPYUP_2
COPYUP_5 RTS
*
* COPYDN : 위와 같되 뒤에서부터 복사한다. 자료를 뒤로 밀 때 쓴다
COPYDN LDA CPLEN+1
 TAX
 ORA CPLEN
 BNE COPYDN_1
 RTS
COPYDN_1 CLC
 TXA
 ADC CPSRC+1
 STA COPYDN_3+2     ; 명령의 피연산자를 고쳐 쓴다
 LDA CPSRC
 STA COPYDN_3+1     ; 명령의 피연산자를 고쳐 쓴다
 CLC
 TXA
 ADC CPDST+1
 STA COPYDN_5+2     ; 명령의 피연산자를 고쳐 쓴다
 LDA CPDST
 STA COPYDN_5+1     ; 명령의 피연산자를 고쳐 쓴다
 INX
 LDY CPLEN
 BNE COPYDN_3
 BEQ COPYDN_4
COPYDN_2 LDY #$FF
COPYDN_3 LDA $FFFF,Y
COPYDN_5 STA $FFFF,Y
 DEY
 CPY #$FF
 BNE COPYDN_3
COPYDN_4 DEC COPYDN_3+2 ; 명령의 피연산자를 고쳐 쓴다
 DEC COPYDN_5+2     ; 명령의 피연산자를 고쳐 쓴다
 JSR POLLKEY
 DEX
 BNE COPYDN_2
 RTS
*
* CURC0 : 복사 원본 = 커서. 문서의 처음이면 부른 곳을 건너뛴다
CURC0 LDA CUR
 CMP #$67
 BNE CURC0_1
 LDA CUR+1
 CMP #$5F
 BNE CURC0_1
 PLA
 PLA
 RTS
CURC0_1 LDA CUR
 STA CPSRC
 LDA CUR+1
 STA CPSRC+1
 RTS
*
* CUTTO : 커서부터 $C0 까지를 잘라 낸다
CUTTO SEC
 LDA CUR
 STA CPDST
 EOR #$FF
 ADC CPSRC
 STA CUTLEN
 LDA CUR+1
 STA CPDST+1
 EOR #$FF
 ADC CPSRC+1
 STA CUTLEN+1
*
* CUT : 잘라 낸다. $C2/$C3 부터 $C6/$C7 바이트를 복구 버퍼($0A00)에 담고(최대 510바이트)
* 뒤쪽 문서를 당긴다
CUT LDA CPSRC
 STA SAVC0
 LDA CPSRC+1
 STA SAVC0+1
 LDA CPDST
 STA SAVC2
 STA CPSRC
 LDA CPDST+1
 STA SAVC2+1
 STA CPSRC+1
 LDA CUTLEN
 CMP #$FF
 LDA CUTLEN+1
 SBC #$01
 BCC CUT_1
 LDA #$FE
 STA CPLEN
 LDA #$01
 STA CPLEN+1
 JMP CUT_2
CUT_1 LDA CUTLEN
 STA CPLEN
 LDA CUTLEN+1
 STA CPLEN+1
CUT_2 LDA #$00
 STA CPDST
 LDA #$0A
 STA CPDST+1
 CLC
 LDA CPLEN
 ADC #$00
 STA UNDOEND
 LDA CPLEN+1
 ADC #$0A
 STA UNDOEND+1
 JSR COPYUP
 LDA SAVC0
 STA CPSRC
 LDA SAVC0+1
 STA CPSRC+1
 LDA SAVC2
 STA CPDST
 LDA SAVC2+1
 STA CPDST+1
 SEC
 LDA DEND
 SBC CPDST
 STA CPLEN
 LDA DEND+1
 SBC CPDST+1
 STA CPLEN+1
 JSR COPYUP
 SEC
 LDA DEND
 SBC CUTLEN
 STA DEND
 LDA DEND+1
 SBC CUTLEN+1
 STA DEND+1
 RTS
*
* OLDCC : 부르는 곳이 없다
OLDCC SEC
 LDA UNDOEND
 SBC #$02
 STA UNDOEND
 LDA UNDOEND+1
 SBC #$00
 STA UNDOEND+1
 RTS
*
* C_QG : ^Q^G 커서 뒤의 공백을 모두 지운다
C_QG JSR CURPTR
 JSR PTRC2
C_QG_1 LDY #$00
 LDA (PTR90),Y
 CMP #$FF           ; 영문/특수 문자의 셀인가?
 BNE C_QG_2
 INY
 LDA (PTR90),Y
 CMP #$20           ; 공백?
 BNE C_QG_2
 JSR PTRINC
 BCC C_QG_1
C_QG_2 JSR PTRC0
 SEC
 LDA DEND
 SBC CPDST
 STA CPLEN
 LDA DEND+1
 SBC CPDST+1
 STA CPLEN+1
 SEC
 LDA CPSRC
 SBC CPDST
 STA CUTLEN
 LDA CPSRC+1
 SBC CPDST+1
 STA CUTLEN+1
 JSR COPYUP
 JSR MRKDELN
 SEC
 LDA DEND
 SBC CUTLEN
 STA DEND
 LDA DEND+1
 SBC CUTLEN+1
 STA DEND+1
 JMP REDRBLW
*
* MKROOM : 커서 자리에 $CE/$CF 바이트를 벌린다. 자리가 없으면 FULLM
MKROOM CLC
 LDA DEND
 ADC INSLEN
 LDA DEND+1
 ADC INSLEN+1
 CMP #$BD
 BCC MKROOM1
*
* 삽입할 자리가 없을 때 -> FULLM
* V1.1 은 자리를 벌리지 못한 채 그대로 써서 뒤 글자를 덮어썼다.
 JMP FULLM
 HEX EAEA           ; 빈자리
MKROOM1 CLC
 LDA CUR
 STA CPSRC
 ADC INSLEN
 STA CPDST
 LDA CUR+1
 STA CPSRC+1
 ADC INSLEN+1
 STA CPDST+1
 SEC
 LDA DEND
 SBC CPSRC
 STA CPLEN
 LDA DEND+1
 SBC CPSRC+1
 STA CPLEN+1
 JSR COPYDN
 CLC
 LDA DEND
 ADC INSLEN
 STA DEND
 LDA DEND+1
 ADC INSLEN+1
 STA DEND+1
 RTS
*
* CUTBEG : 지울 구간의 시작($D0/$D1) = 커서
CUTBEG LDA CUR
 STA CPDST
 STA CUTPTR
 LDA CUR+1
 STA CPDST+1
 STA CUTPTR+1
 RTS
*
* CUTEND : 구간의 시작부터 커서 앞까지 지우고 커서를 시작으로
CUTEND SEC
 LDA CUR
 STA CPSRC
 SBC CUTPTR
 STA CUTLEN
 LDA CUR+1
 STA CPSRC+1
 SBC CUTPTR+1
 STA CUTLEN+1
 JSR CUT
 LDA CUTPTR
 STA CUR
 LDA CUTPTR+1
 STA CUR+1
 JMP MRKDELN
*
* OLDFIND : V1.1 의 ^Q^F. 지금은 QFIND 가 대신한다
OLDFIND JSR ASKFIND
*
* 아래는 옛 검색을 부르던 곳을 새 루틴으로 잇는다
* ^L
 JMP SNEXT

*--------------------------------------------------------------
* 옛 검색 루틴 자리 ($5485~$54DE)
* REPFIX : 치환 뒤 커서 자리 보정. 다음 찾기는 넣은 낱말의 바로 뒤에서 시작한다
*--------------------------------------------------------------
REPFIX JSR SAVCUR
 JMP SHOWCUR
*
* RCHK : 치환어가 들어갈 자리가 있는지 본다
RCHK LDA REPLEN
 STA INSLEN
 LDA #$00
 STA INSLEN+1
 JSR ROOMCK
 LDA #$FF
 STA FNDPTR+1
 RTS
*
* ROOMCK : $CE/$CF 바이트를 더 넣을 수 있는지 본다. 없으면 돌아오지 않고 FULLM 으로
ROOMCK CLC
 LDA DEND
 ADC INSLEN
 LDA DEND+1
 ADC INSLEN+1
 BCS FULLM
 CMP #$BD           ; 새 끝이 $BD00 을 넘으면 안 된다
 BCS FULLM
 RTS
*
* FULLM : 메모리 부족
* 안내를 보이고 키를 기다린 뒤, 어디서 왔든 스택을 편집 루프로 되돌린다.
* 하던 일을 도중에 버리므로 문서는 바뀌지 않는다.
FULLM LDA #>M_FULL
 LDY #<M_FULL       ; 원래의 메모리 부족 안내문
 JSR MSGLINE
 JSR WAITKEY
 JSR CLRMSG
FULL JSR CLRCOMP
 LDX SPS            ; LOOPTOP 이 기억한 스택
 INX
 INX
 TXS
 JSR REDRAWA
 JMP EDLOOP
*
* LOOPTOP : 편집 루프의 처음에서 스택 위치를 기억한다. LDA $0300 은 원래 명령
LOOPTOP TSX
 STX SPS
 LDA HANFLG
 RTS
*
* LDREAD : 메뉴 3 의 읽기. 화일이 열린 다음에야 문서를 지운다
LDREAD JSR NEWDOC   ; 파일이 열린 뒤에야 기존 문서를 지운다
 LDA #$FF
 STA UNLEN
 JMP DOSREAD
*
* FLD : 저장 도중의 오류를 기억하고, 더 쓰지 않도록 세기 상태로 바꾼다
FLD STA SERR
 DEC DRY            ; 오류가 나면 더 쓰지 않는다
 RTS
*
* NOTFND : "못 찾았읍니다" 를 보이고 키를 기다린다
NOTFND JSR CLRMSG
 LDA #>M_NOTFND
 LDY #<M_NOTFND
 JSR MSGLINE
 STA KBDSTRB
 JSR WAITKEY
 JSR CLRMSG
 RTS
*
* C_REPL : ^Q^A 바꾸기. 모두 바꿀지, 하나씩 물을지 고른다
C_REPL JSR ASKFIND
 LDA FINDLEN
 BEQ REPLEND_1
 JSR ASKREPL
*
* ^Q^A 치환에서 다음 낱말 찾기
C_REPL_1 JSR SFIRST
 LDA ROW
 PHA
 LDA COL
 PHA
 LDY ROW
 JSR ROWPTR
 JSR DRAWLN
 PLA
 STA COL
 PLA
 STA ROW
 LDA FNDPTR+1
 CMP #$FF
 BEQ REPLEND_1
 LDX REPALL
 BNE C_REPL_2
 JSR CLRMSG
 LDA COL
 STA BLKPOS
 LDA ROW
 STA BLKPOS+1       ; 명령의 피연산자를 고쳐 쓴다
 LDA #$57
 LDY #$23
 JSR MSGLINE
 JSR ASKYN
 AND #$5F
 CMP #$40
 BCC REPLEND
 CMP #$59           ; 'Y'
 BEQ C_REPL_2
 CMP #$4E           ; 'N'
 BNE REPLEND
 JSR C_RIGHT
 JMP C_REPL_1
C_REPL_2 JSR DOREPL
 LDY ROW
 JSR ROWPTR
 JSR DRAWLN
 JSR SETBOT
 JSR CALCXY
*
* 치환한 뒤 커서와 화면 맞추기
 JSR REPFIX
 LDA KBDATA         ; 80STORE 끔
 BPL C_REPL_1
 AND #$7F
 STA KBDSTRB
 CMP #$15
 BNE C_REPL_1
REPLEND JSR CLRMSG
REPLEND_1 JMP REDRAWA
*
* C_CTRL : ^P 컨트롤 문자를 문서에 넣는다
C_CTRL JSR KEYCUR
 AND #$7F
 CMP #$20
 BCS C_CTRL_1
 JSR PUTASC
C_CTRL_1 RTS
*
* ASKFIND : 검색어를 묻는다. 비어 있으면 부른 곳을 건너뛴다
ASKFIND JSR CLRMSG
 LDA #>M_FIND
 LDY #<M_FIND
 JSR MSGLINE
 LDA COL
 PHA
 LDA ROW
 PHA
 LDA #$01
 STA ROW
 LDA #$10
 STA COL
 JSR INPCELL
 STA FINDLEN
 PLA
 STA ROW
 PLA
 STA COL
 LDA FINDLEN
 BNE ASKFIND_1
 JSR CLRMSG
 PLA
 PLA
 RTS
ASKFIND_1 LDY #$00
ASKFIND_2 LDA INBUF,Y
 STA FINDBUF,Y
 INY
 CPY FINDLEN
 BNE ASKFIND_2
 JSR CLRMSG
 RTS
*
* ASKREPL : 치환어를 묻고, 모두 바꿀지($DF) 묻는다
ASKREPL JSR CLRMSG
 LDA #>M_REPL
 LDY #<M_REPL
 JSR MSGLINE
 LDA COL
 PHA
 LDA ROW
 PHA
 LDA #$01
 STA ROW
 LDA #$10
 STA COL
 JSR INPCELL
 STA REPLEN
 PLA
 STA ROW
 PLA
 STA COL
 LDA REPLEN
 BNE ASKREPL_1
 JSR CLRMSG
 PLA
 PLA
 RTS
ASKREPL_1 LDY #$00
ASKREPL_2 LDA INBUF,Y
*
* 치환어 버퍼 $0880 -> $0840 (LS.START 가 $0880 부터 올라오므로)
 STA REPLBUF,Y
 INY
 CPY REPLEN
 BNE ASKREPL_2
 JSR CLRMSG
 LDA #>M_REPALL
 LDY #<M_REPALL
 JSR MSGLINE
 JSR ASKALL
 AND #$5F
 CMP #$59           ; 'Y'
 BNE ASKREPL_3
 LDA #$FF
 HEX 2C             ; BIT 명령: 다음 명령을 건너뛰게 한다
ASKREPL_3 LDA #$00
 STA REPALL
 JSR CLRMSG
 RTS
*
* DOREPL : 찾은 낱말을 지우고 치환어를 넣는다
DOREPL SEC
 LDA CUR
 STA CPDST
 SBC FNDPTR
 STA LASTCMP
 LDA CUR+1
 STA CPDST+1
 SBC FNDPTR+1
 ORA LASTCMP
 BNE DOREPL_2
*
* 치환하기 전에 자리 확인. V1.1 은 자리가 없으면 지우기만 하고 넣지 못했다
 JSR RCHK
 NOP
 CLC
 LDA FINDLEN
 ADC CUR
 STA CPSRC
 LDA #$00
 ADC CUR+1
 STA CPSRC+1
 SEC
 LDA DEND
 SBC CPDST
 STA CPLEN
 LDA DEND+1
 SBC CPDST+1
 STA CPLEN+1
 JSR COPYUP
 SEC
 LDA DEND
 SBC FINDLEN
 STA DEND
 LDA DEND+1
 SBC #$00
 STA DEND+1
 LDA REPLEN
 BEQ DOREPL_2
 STA INSLEN
 LDA #$00
 STA INSLEN+1
 JSR MKROOM
 JSR MRKREPL
 LDY #$00
DOREPL_1 LDA REPLBUF,Y
 STA (CUR),Y
 INY
 CPY REPLEN
 BNE DOREPL_1
 CLC
 LDA CUR
 ADC REPLEN
 STA CUR
 LDA CUR+1
 ADC #$00
 STA CUR+1
DOREPL_2 JMP CHKFULL
*
* ASKYN : 찾은 자리와 안내줄에서 커서를 번갈아 깜박이며 Y/N 을 받는다
ASKYN LDA COL
 PHA
 LDA ROW
 PHA
 JSR BLINK2
ASKYN9 TAX
 PLA
 STA ROW
 PLA
 STA COL
 TXA
 RTS
*
* ASKALL : "모두 치환합니까?" 의 답을 받는다
ASKALL LDA COL
 PHA
 LDA ROW
 PHA
 LDA #$01
 STA ROW
 LDA #$29
 STA COL
 JSR KEYCLK
 JMP ASKYN9
BLINK2 BIT KBDSTRB
 LDA #$00
 STA BLINK
BLINK2_1 LDA BLKPOS
 STA COL
 LDA BLKPOS+1
 STA ROW
 JSR BLINK1
 LDA #$01
 STA ROW
 LDA #$23
 STA COL
 JSR BLINK1
 JMP BLINK2_1
BLINK1 LDA #$02
 STA BLKPOS+2
BLINK1_1 JSR INVCUR
 LDA BLINK
 EOR #$FF
 STA BLINK
 LDX #$40
 LDY #$00
BLINK1_2 BIT KBDATA ; 80STORE 끔
 BMI BLKKEY
 DEY
 BNE BLINK1_2
 DEX
 BNE BLINK1_2
 DEC BLKPOS+2
 BNE BLINK1_1
 RTS
BLKPOS DFB $00,$00,$00
BLKKEY LDA KBDATA   ; 80STORE 끔
 STA KBDSTRB
 BIT BLINK
 BEQ BLKKEY_1
 PHA
 JSR INVCUR
 PLA
BLKKEY_1 TAX
 PLA
 PLA
 TXA
 RTS
M_FIND HEX 88F1AC82FF3A00 ; "검색:"
M_REPL HEX C3A1D1C5FF3A00 ; "치환:"
M_REPALL HEX A1A19681FF20C3A1D1C5D07393A18C61 ; "모두 치환합니까? (Y/N)"
 HEX FF3FFF20FF28FF59FF2FFF4EFF2900
M_NOTFND HEX A1B5FF20C078B476B77393A19461FF2E ; "못 찾았읍니다."
 HEX 00
*
* C_HILITE : ^K^H 블럭의 반전 표시를 켜고 끈다
C_HILITE LDA HILITE
 EOR #$FF
 STA HILITE
 JMP REDRAWA
*
* C_BLKB : ^K^B 블럭의 시작
C_BLKB LDA CUR
 STA BLKB
 LDA CUR+1
 STA BLKB+1
C_BLKB_1 LDA UNLEN
 PHA
 JSR CHKBLK
 LDA UNLEN
 BNE C_BLKB_2
 PLA
 JMP BLKSHOW
C_BLKB_2 PLA
 CMP #$00
 BEQ BLKSHOW
 RTS
BLKSHOW LDA #$FF
 STA HILITE
 JMP REDRAWA

*--------------------------------------------------------------
* 블럭 표시
* $0315/16 = 첫 셀, $0317/18 = 마지막 셀, UNLEN = $FF 이면 블럭 없음.
* 시작 <= 끝 이면 유효하다. V1.1 은 시작 < 끝 으로 보아 한 글자짜리 블럭을 잡지 못했다.
*--------------------------------------------------------------
CHKBLK LDA BLKE
 CMP BLKB
 LDA BLKE+1
 SBC BLKB+1
 BCS CHKBLK_1
 LDA #$FF
 HEX 2C             ; BIT 명령: 다음 명령을 건너뛰게 한다
CHKBLK_1 LDA #$00
 STA UNLEN
 RTS
*
* C_BLKK : ^K^K 블럭의 끝
C_BLKK SEC
 LDA CUR
 SBC #$02
 STA BLKE
 LDA CUR+1
 SBC #$00
 STA BLKE+1
 JMP C_BLKB_1
*
* CURBLKB : 커서와 블럭의 시작을 견준다. C=0 이면 커서가 앞
CURBLKB LDA CUR
 CMP BLKB
 LDA CUR+1
 SBC BLKB+1
 RTS
*
* CURBLKE : 커서와 블럭의 끝을 견준다. 부르는 곳이 없다
CURBLKE LDA BLKE
 CMP CUR
 LDA BLKE+1
 SBC CUR+1
 RTS
*
* INBLK : 커서가 블럭 안이면 C=1. 블럭이 없을 때도 C=1 이므로 UNLEN 을 함께 본다. 블럭의 첫 셀 위는 바깥으로 본다
INBLK LDA UNLEN
 BNE INBLK_2
 LDA CUR
 CMP BLKB
 BNE INBLK_1
 LDA CUR+1
 CMP BLKB+1
 BEQ INBLK_3
INBLK_1 LDA CUR
 CMP BLKB
 LDA CUR+1
 SBC BLKB+1
 BCC INBLK_3
 LDA BLKE
 CMP CUR
 LDA BLKE+1
 SBC CUR+1
 BCC INBLK_3
INBLK_2 SEC
 RTS
INBLK_3 CLC
 RTS
*
* 글을 넣거나 지울 때 블럭 표시도 따라 옮긴다.
* V1.1 에는 비슷한 루틴이 여섯 개 있었다. INSA(넣음)와 DELA(지움) 둘로 합치고, 비게 된
* 자리에 다른 루틴을 채웠다. 그래서 이 근처의 순서가 섞여 보인다.
* INSA : A/X = 늘어난 바이트 수
*   커서 < 시작  이면 시작을 옮긴다
*   커서 <= 끝   이면 끝을 옮긴다
* V1.1 은 시작과 끝이 같을 때(블럭 없음)도 끝만 옮겨서, 잡지도 않은 블럭이 생겼다.
MRKINS1 LDA #$02    ; 한 글자 넣음
 LDX #$00
INSA STA DLT
 STX DLT+1
 LDA BLKB
 LDX BLKB+1
 LDY #$00
 CMP CUR            ; 커서 < 시작 이면 옮긴다
 BNE INS1
 CPX CUR+1
 BEQ INS2
INS1 JSR MADD
INS2 LDY #$02
 JSR MADD           ; 커서 <= 끝 이면 옮긴다
 JMP CHKBLK
*
* EXP2 : 저장 도중에 오류가 있었으면 그 번호를 돌려준다
EXP2 LDA SERR       ; 쓰다가 난 오류를 화면에 알린다
 BEQ EXP3
 STA FMERR
EXP3 LDA FMERR
 RTS
*
* DELA : A/X = 줄어든 바이트 수
* V1.1 은 지운 구간에 블럭 표시가 들어 있으면 그대로 빼서 문서 앞쪽 밖을 가리켰다.
* 그런 표시는 커서 자리로 모은다.
MRKDEL1 LDA #$02    ; 한 글자 지움
 LDX #$00
DELA STA DLT
 STX DLT+1
 LDY #$00
 JSR MSUB
 LDY #$02
 JSR MSUB
 JMP CHKBLK
*
* SRC2 : 다음 셀로
SRC2 CLC
 LDA SRC
 ADC #$02
 STA SRC
 BCC SR2
 INC SRC+1
SR2 RTS
FLA STX BUFI
 STX FMLEN+1
 STX FMBUF
 STY FMLEN
 RTS
 HEX 60             ; V1.1 의 남은 코드 조각 (쓰지 않는다)
*
* 여러 글자를 지움 ($C6/$C7 = 길이)
MRKDELN LDA CUTLEN
 LDX CUTLEN+1
 JMP DELA
*
* MSUB : 표시 하나를 옮긴다. Y = 0 시작, 2 끝. 커서보다 앞이면 그대로
MSUB LDA BLKB,Y
 CMP CUR
 LDA BLKB+1,Y
 SBC CUR+1
 BCC MSR
 JMP MSUB2
MSR RTS
*
* UNHOOK : DOS 의 BSAVE 를 원래대로 (JMP $E3FF)
UNHOOK LDA #$FF
 STA BSVJMP+1
 LDA #$E3
 STA BSVJMP+2
 RTS
MGEN HEX B8E1B877FF3AFF20B7A9A46500 ; "저장: 일반"
 HEX 60             ; V1.1 의 남은 코드 조각 (쓰지 않는다)
*
* $CE/$CF 만큼 넣음
MRKINSN LDA INSLEN
 LDX INSLEN+1
 JMP INSA
*
* MSUB2 : 뺀 값이 커서보다 앞이면 지운 구간 안에 있던 것이다 -> MSUB3
MSUB2 LDA BLKB,Y
 SBC DLT
 STA BLKB,Y
 LDA BLKB+1,Y
 SBC DLT+1
 STA BLKB+1,Y
 LDA BLKB,Y
 CMP CUR
 LDA BLKB+1,Y
 SBC CUR+1
 BCS MSR
 JMP MSUB3
FLC JSR FMCALL
 LDA FMERR
 RTS
 HEX 60             ; V1.1 의 남은 코드 조각 (쓰지 않는다)
*
* ^U 복구로 넣음 ($C4/$C5 = 길이)
MRKINSU LDA CPLEN
 LDX CPLEN+1
 JMP INSA
*
* MSUB3 : 시작은 커서로, 끝은 커서-2 로. 둘 다 이렇게 되면 "블럭 없음"이 된다
MSUB3 TYA           ; 0 이면 시작=커서, 2 이면 끝=커서-2
 EOR #$FF
 SEC
 ADC CUR
 STA BLKB,Y
 LDA CUR+1
 SBC #$00
 STA BLKB+1,Y
 RTS
*
* HOOK : BSAVE 끝의 JMP $E3FF 를 JMP STREAM 으로 바꾼다 (주소는 $E35B/$E35C)
HOOK LDA #$00
 STA SERR
 LDA #<STREAM       ; BSAVE 끝의 JMP $E3FF
 STA BSVJMP+1
 LDA #>STREAM
 STA BSVJMP+2
 RTS
*
* EXPOST : 저장이 끝난 뒤. 화일이 열리지 않아 STREAM 을 거치지 않았을 때도 되돌린다
EXPOST JSR UNHOOK
 JMP EXP2
 HEX B0E760         ; V1.1 의 남은 코드 조각 (쓰지 않는다)
*
* 치환: 검색어 길이만큼 지우고 치환어 길이만큼 넣은 것으로 본다
MRKREPL LDA FINDLEN
 LDX #$00
 JSR DELA
 LDA REPLEN
 LDX #$00
 JMP INSA
*
* ENDCK : 커서가 문서 끝 밖이면 마지막 셀로 당긴다
* ^Y 가 줄바꿈 없는 마지막 줄을 지우지 못하던 것을 고친다.
ENDCK JSR PASTEND
 BCC ECR
 LDA DEND
 SBC #$02
 STA CUR
 LDA DEND+1
 SBC #$00
 STA CUR+1
ECR RTS
*
* MADD : 표시 하나를 뒤로 옮긴다. Y = 0 시작, 2 끝
MADD LDA BLKB,Y
 CMP CUR
 LDA BLKB+1,Y
 SBC CUR+1
 BCC MADR
 CLC
 LDA BLKB,Y
 ADC DLT
 STA BLKB,Y
 LDA BLKB+1,Y
 ADC DLT+1
 STA BLKB+1,Y
MADR RTS
*
* DNCK : ^X 아래로. V1.1 은 마지막 줄이 지금 칸보다 짧으면 화면 맨 아랫줄에서 움직이지 않았다
DNCK JSR PTRCUR
 JMP ENDCK
FLB LDA #$02
 STA FMTYPE
 STA FMBUF+1
 ASL A
 STA FMCMD
 RTS
 HEX 60             ; V1.1 의 남은 코드 조각 (쓰지 않는다)
*
* C_BLKC : ^K^C 블럭 복사
C_BLKC JSR SAVCUR
 JSR NEEDBLK
 JSR INBLK
 BCC C_BLKC_1
 RTS
C_BLKC_1 JSR COPYBLK
 CLC
 LDA CUR
 STA BLKB
 ADC BLKSIZE
 STA BLKE
 LDA CUR+1
 STA BLKB+1
 ADC BLKSIZE+1
 STA BLKE+1
 JSR BLKDONE
 JMP SHOWCUR
*
* C_BLKY : ^K^Y 블럭 지움
C_BLKY JSR SAVCUR
 JSR NEEDBLK
 JSR DELBLK
 JSR REDRAWA
 JMP SHOWCUR
*
* C_BLKV : ^K^V 블럭 옮김. 먼저 복사하고 원래 블럭을 지운다
C_BLKV JSR SAVCUR
 JSR NEEDBLK
 JSR INBLK
 BCC C_BLKV_1
 RTS
C_BLKV_1 JSR COPYBLK
 JSR CURBLKB
 PHP
 JSR DELBLK
 CLC
 LDA CUR
 STA BLKB
 ADC BLKSIZE
 STA BLKE
 LDA CUR+1
 STA BLKB+1
 ADC BLKSIZE+1
 STA BLKE+1
 PLP
*
* ^K^V: 블럭 끝 보정을 언제나 한다 (KNONE 쪽 계산이 하나로 정리되었으므로)
 NOP
 NOP
BLKDONE SEC
 LDA BLKE
 SBC #$02
 STA BLKE
 LDA BLKE+1
 SBC #$00
 STA BLKE+1
 LDA #$00
 STA UNLEN
 JSR REDRAWA
 JMP SHOWCUR
*
* COPYBLK : 블럭을 커서 자리에 복사한다
COPYBLK JSR BLKLEN
 CLC
 LDA BLKSIZE
 ADC #$02
 STA BLKSIZE
 STA INSLEN
 LDA BLKSIZE+1
 ADC #$00
 STA BLKSIZE+1
 STA INSLEN+1
*
* ^K^C, ^K^V 의 자리 검사. V1.1 은 길이의 윗바이트를 빼고 계산했다
 JSR ROOMCK
 JMP COPYBLK_1
 HEX 95C9BD900AA95DA0C220A25D686860 ; V1.1 의 남은 코드 조각 (쓰지 않는다)
COPYBLK_1 JSR MKROOM1
 JSR CURBLKB
 BCS COPYBLK_2
 CLC
 LDA BLKB
 ADC BLKSIZE
 STA BLKB
 LDA BLKB+1
 ADC BLKSIZE+1
 STA BLKB+1
 CLC
 LDA BLKE
 ADC BLKSIZE
 STA BLKE
 LDA BLKE+1
 ADC BLKSIZE+1
 STA BLKE+1
COPYBLK_2 LDA CUR
 STA CPDST
 LDA CUR+1
 STA CPDST+1
 LDA BLKB
 STA CPSRC
 LDA BLKB+1
 STA CPSRC+1
 LDA BLKSIZE
 STA CPLEN
 LDA BLKSIZE+1
 STA CPLEN+1
 JMP COPYUP
*
* DELBLK : 블럭을 지우고 커서를 알맞은 자리로
DELBLK LDA CUR
 STA TMPA4
 LDA CUR+1
 STA TMPA4+1
 CLC
 LDA BLKE
 ADC #$02
 STA WORK0
 STA CUR
 LDA BLKE+1
 ADC #$00
 STA CUR+1
 STA WORK1
 JSR CURC0
 LDA BLKB
 STA CUR
 LDA BLKB+1
 STA CUR+1
 JSR CUTTO
*
* ^K^Y, ^K^V 로 블럭을 지운 뒤의 커서 ($A4/$A5 = 원래 커서, $C6/$C7 = 지운 길이)
*   블럭 앞이면 그대로, 블럭 안이면 블럭이 있던 자리, 블럭 뒤이면 지운 만큼 당긴다
* V1.1 은 "안"과 "뒤"를 거꾸로 처리하여, 블럭 안에 있으면 커서가 문서 앞쪽 밖으로
* 나갔다. 그 상태로 글을 치면 프로그램이 깨진다.
 LDA TMPA4
 CMP BLKB
 LDA TMPA4+1
 SBC BLKB+1
 BCC KCUR
 LDA BLKE
 CMP TMPA4
 LDA BLKE+1
 SBC TMPA4+1
 BCS KNONE          ; 블럭 안: 커서는 블럭 시작 (이미 들어 있음)
 SEC
 LDA TMPA4
 SBC CUTLEN
 STA CUR
 LDA TMPA4+1
 SBC CUTLEN+1
 STA CUR+1
 JMP KNONE
KCUR LDA TMPA4
 STA CUR
 LDA TMPA4+1
 STA CUR+1
KNONE SEC
 LDA BLKB
 SBC #$02
 STA BLKE
 LDA BLKB+1
 SBC #$00
 STA BLKE+1
 LDA #$FF
 STA UNLEN
 RTS
*
* SVNAME : 텍스트만 저장할 때는 "화일명:" 앞에 "텍스트"를 보인다
SVNAME BIT TXTF     ; 텍스트만 저장할 때는 화일명 앞에 표시한다
 BPL SVN1           ; 일반 저장
 LDA #>MSAV
 LDY #<MSAV
 JSR PUTSAT
SVN1 JMP ASKNAME
 HEX 859320804C4C755A ; V1.1 의 남은 코드 조각 (쓰지 않는다)
*
* BLKLEN : $76/$77 = 블럭의 끝 - 시작
BLKLEN SEC
 LDA BLKE
 SBC BLKB
 STA BLKSIZE
 LDA BLKE+1
 SBC BLKB+1
 STA BLKSIZE+1
 RTS
*
* NEEDBLK : 블럭이 없으면 부른 명령을 그만둔다
NEEDBLK LDA UNLEN
 CMP #$FF
 BEQ NEEDBLK_1
 RTS
NEEDBLK_1 PLA
 PLA
 RTS
*
* C_BLKR : ^K^R 화일을 커서 자리에 읽어 넣는다
* 뒤쪽 문서를 메모리의 맨 뒤로 밀어 두고, 빈 곳에 읽은 뒤 다시 붙인다
C_BLKR JSR CLRMSG
 LDA #>M_RDFILE
 LDY #<M_RDFILE
 JSR ASKBNM
 BIT LCRAM
 LDA CUR
 STA CPSRC
 STA DOSA
 LDA CUR+1
 STA CPSRC+1
 STA DOSA+1
 SEC
 LDA DEND
 SBC CUR
 STA CPLEN
 LDA DEND+1
 SBC CUR+1
 STA CPLEN+1
 SEC
 LDA #$FF
 SBC CPLEN
 STA CPDST
 LDA #$BD
 SBC CPLEN+1
 STA CPDST+1
 SEC
 LDA CPDST
 SBC CUR
 STA PTR90
 LDA CPDST+1
 SBC CUR+1
 STA PTR90+1
 LDA #$32
 STA DOSCNO
 LDA #$01
 STA DOSPARM

*--------------------------------------------------------------
* 화일 입출력
* ^K^R 블럭 읽기
*--------------------------------------------------------------
 JSR KROPEN
 LDA DOSLEN
 CMP PTR90
 LDA DOSLEN+1
 SBC PTR90+1
 BCC KRFULL_1
 JSR DOSCLOS
KRFULL BIT LCROM
 LDA #>M_BLKBIG
 LDY #<M_BLKBIG
 JMP MSGKEY
KRFULL_1 JSR COPYDN
 JSR DOSREAD
 LDX DOSLEN
 LDY DOSLEN+1
 LDA FMERR
 BEQ KRO1_1
*
* 읽다가 오류가 났을 때 뒤쪽 문서를 되돌리고 안내한다
 JSR TAILBK
 JMP DOSERRE
*
* KROPEN : 여는 도중 오류이면 안내만 하고 문서는 그대로 둔다
KROPEN JSR OPEN
 BEQ KRO1
 PLA
 PLA
 JMP DOSERRE
KRO1 RTS
 HEX 94524CFE5B     ; V1.1 의 남은 코드 조각 (쓰지 않는다)
*
* 읽은 뒤 셀로 바꾼다
KRO1_1 JSR KRFIN
 NOP
 BIT LCROM
 JSR CLRMSG
 LDA CPDST
 STA CPSRC
 LDA CPDST+1
 STA CPSRC+1
 CLC
 LDA CUR
 ADC BLKSIZE
 STA CPDST
 LDA CUR+1
 ADC BLKSIZE+1
 STA CPDST+1
 JSR COPYUP
 CLC
 LDA CUR
 STA BLKB
 ADC BLKSIZE
 STA BLKE
 LDA CUR+1
 STA BLKB+1
 ADC BLKSIZE+1
 STA BLKE+1
 CLC
 LDA DEND
 ADC BLKSIZE
 STA DEND
 LDA DEND+1
 ADC BLKSIZE+1
 STA DEND+1
*
* V1.1 은 여기서 문서 끝을 2 줄여 마지막 글자를 잃었다. 건너뛴다
 JMP KRO1_2
 HEX E9028594A595E9008595 ; V1.1 의 남은 코드 조각 (쓰지 않는다)
KRO1_2 JMP BLKDONE
*
* C_BLKW : ^K^W 블럭을 화일로 쓴다
C_BLKW JSR NEEDBLK
 JSR CLRMSG
 LDA #>M_WRFILE
 LDY #<M_WRFILE
 JSR ASKBNM
 BIT LCRAM
 LDA BLKB
 STA DOSA
 LDA BLKB+1
 STA DOSA+1
*
* ^K^W 블럭 쓰기: 구간 = 블럭 시작부터 끝 셀까지
 LDA BLKB
 STA SVS
 LDA BLKB+1
 STA SVS+1
 CLC
 LDA BLKE
 ADC #$02           ; 끝 표시는 마지막 셀을 가리키므로 +2
 STA END
 LDA BLKE+1
 ADC #$00
 STA END+1
 JSR EXLEN
 JMP KWGO
 HEX 8D6DEA         ; V1.1 의 남은 코드 조각 (쓰지 않는다)
KWGO LDA #$30
 STA DOSCNO
 LDA #$09
 STA DOSPARM
 JSR DOSCMD
 JSR EXPOST
 BNE DOSERRE
 BIT LCROM
 JMP CLRMSG
*
* DOSERRE : 편집 화면에서 DOS 오류를 안내줄에 보인다. $E702 는 DOS 의 오류 문장을 찍는 루틴
DOSERRE LDA ROW
 PHA
 LDA COL
 PHA
 LDX #$01
 STX ROW
 LDX #$0A
 STX COL
 LDX FMERR
 JSR DOSERR
 BIT LCROM
 JSR WAITKEY
 JSR CLRMSG
 PLA
 STA COL
 PLA
 STA ROW
 RTS
*
* ASKBNM : 안내줄에서 화일명을 받는다
ASKBNM JSR MSGLINE
 LDA COL
 PHA
 LDA ROW
 PHA
 LDA #$01
 STA ROW
 LDA #$1A
 STA COL
 JSR INPNAME
 PLA
 STA ROW
 PLA
 STA COL
 LDY INPLEN
 CPY #$01
 BNE ASKBNM_1
 JSR CLRMSG
 PLA
 PLA
 RTS
ASKBNM_1 JSR DOSPREP
 LDY INPLEN
 DEY
 DEY
ASKBNM_2 LDA INBUF,Y
 ORA #$80
 STA DOSNAME,Y
 DEY
 BPL ASKBNM_2
 BIT LCROM
 RTS
M_RDFILE HEX B7AAB769FF20D1C0B7A9FF20FF3A00 ; "읽을 화일 :"
M_WRFILE HEX B0E090FDB769FF20D1C0B7A9FF20FF3A ; "써넣을 화일 :"
 HEX 00
M_BLKBIG HEX A7699DA2B7A0FF20C4E0ACE0FF20B7AA ; "블록이 커서 읽을 수 없읍니다."
 HEX B769FF20AE80FF20B4F4B77393A09460
 HEX FF2E00
*
* C_SWAP : ^O^W 커서의 글자와 다음 글자를 맞바꾼다
C_SWAP SEC
 LDA DEND
 SBC #$02
 STA WORK0
 LDA DEND+1
 SBC #$00
 STA WORK1
 LDA CUR
 CMP WORK0
 LDA CUR+1
 SBC WORK1
 BCC C_SWAP_1
 RTS
C_SWAP_1 JSR ISCR
 BCC C_SWAP_2
 RTS
C_SWAP_2 LDY #$00
 LDA (CUR),Y
 CMP #$FF           ; 영문/특수 문자의 셀인가?
 BNE C_SWAP_3
 INY
 LDA (CUR),Y
 CMP #$0D           ; 줄바꿈?
 BNE C_SWAP_3
 RTS
C_SWAP_3 LDY #$00
 LDA (CUR),Y
 PHA
 INY
 LDA (CUR),Y
 PHA
 INY
 LDA (CUR),Y
 LDY #$00
 STA (CUR),Y
 LDY #$03
 LDA (CUR),Y
 LDY #$01
 STA (CUR),Y
 PLA
 LDY #$03
 STA (CUR),Y
 PLA
 LDY #$02
 STA (CUR),Y
 LDY ROW
 JSR ROWPTR
 JSR DRAWLN
 JMP CALCXY
*
* C_CASE : ^O^Y 영문 대소문자를 바꾼다
C_CASE LDY #$00
 LDA (CUR),Y
 CMP #$FF           ; 영문/특수 문자의 셀인가?
 BEQ C_CASE_2
C_CASE_1 RTS
C_CASE_2 INY
 LDA (CUR),Y
 CMP #$0D           ; 줄바꿈?
 BEQ C_CASE_1
*
* ^O^Y 대소문자 바꿈. 영문자만 바꾼다
* V1.1 은 @ [ _ 같은 기호도 다른 문자로 바꾸었다.
 PHA
 AND #$DF           ; 대문자로 놓고 A-Z 인지 본다
 CMP #$41
 BCC CSNO
 CMP #$5B
 BCS CSNO
 PLA
 EOR #$20
 BNE CSOK
CSNO PLA
 NOP
 NOP
CSOK STA (CUR),Y
 JSR PUTENG
 JMP C_RIGHT
*
* C_CLICK : ^O^G 키 소리를 켜고 끈다
C_CLICK LDA CLICK
 EOR #$FF
 STA CLICK
 RTS
*
* C_CLRU : ^O^C 복구 버퍼를 비운다
C_CLRU JMP CLRUNDO
*
* C_UNDO : ^U 복구 버퍼의 내용을 커서 자리에 넣는다
C_UNDO SEC
 LDA UNDOEND
 SBC #$00
 STA BLKSIZE
 LDA UNDOEND+1
 SBC #$0A
 STA BLKSIZE+1
 ORA BLKSIZE
 BNE C_UNDO_1
 LDA #>M_EMPTY
 LDY #<M_EMPTY
 JMP MSGKEY
C_UNDO_1 CLC
 LDA CUR
 STA CPSRC
 ADC BLKSIZE
 STA CPDST
 LDA CUR+1
 STA CPSRC+1
 ADC BLKSIZE+1
 STA CPDST+1
 SEC
 LDA DEND
 SBC CPSRC
 STA CPLEN
 LDA DEND+1
 SBC CPSRC+1
 STA CPLEN+1
 CLC
 ADC CPDST+1
 CMP #$BD
 BCC C_UNDO_2
 LDA #>M_NOROOM
 LDY #<M_NOROOM
 JMP MSGKEY
C_UNDO_2 JSR COPYDN
 CLC
 LDA BLKSIZE
 STA CPLEN
 ADC DEND
 STA DEND
 LDA BLKSIZE+1
 STA CPLEN+1
 ADC DEND+1
 STA DEND+1
 JSR MRKINSU
 LDA CUR
 STA CPDST
 LDA CUR+1
 STA CPDST+1
 LDA #$00
 STA CPSRC
 LDA #$0A
 STA CPSRC+1
 JSR COPYUP
 JMP REDRLN
*
* MSGKEY : 안내줄에 문자열을 보이고 키를 기다린다
MSGKEY JSR MSGLINE
 JSR WAITKEY
 JMP CLRMSG
M_EMPTY HEX A4E0CCE08861FF20A7A0B4E0B7B6B773 ; "버퍼가 비어있읍니다."
 HEX 93A09460FF2E00
M_NOROOM HEX B8609FA08860FF20A680B9A2D07393A0 ; "자리가 부족합니다."
 HEX 9460FF2E00
*
* CATALOG : DOS 의 목록 루틴($E56E)을 부른다. 글자는 COUTV 로 온다
CATALOG JSR CLS
 BIT LCRAM
 BIT LCRAM
 JSR DOSCAT
 BIT LCROM
 JMP WAITKEY
*
* 안내문 (셀의 나열, $00 으로 끝)
MTXT HEX B8E1B877FF3AFF20C942AF61CB61A065 ; "저장: 텍스트만"
 HEX 00
MSAV DFB $0B,$02    ; 줄, 칸
 HEX C942AF61CB6100 ; "텍스트"
 HEX 81C060         ; V1.1 의 남은 코드 조각 (쓰지 않는다)
*
* LOAD : 문서를 읽는다
LOAD JSR ASKNAME
*
* 메뉴 3 가져옴: 여기서 문서를 지우던 것을 없앴다 (LDREAD 로 옮김)
 NOP
 NOP
 NOP
 NOP
 NOP
 NOP
 NOP
 BIT LCRAM
 BIT LCRAM
 LDA #$67
 STA DOSA
 LDA #$5F
 STA DOSA+1
 LDA #$32
 STA DOSCNO
 LDA #$01
 STA DOSPARM
*
* 열기
 JSR LDOPEN
 SEC
 LDA #$FF
 SBC #$67
 STA PTR90
 LDA #$BD
 SBC #$5F
 STA PTR90+1
 LDA DOSLEN
 CMP PTR90
 LDA DOSLEN+1
 SBC PTR90+1
 BCC TOOBIG1_1
TOOBIG JSR DOSCLOS
TOOBIG1 BIT LCROM
 LDA #>M_TOOBIG
 LDY #<M_TOOBIG
 JMP MSGMENU
*
* 문서를 지우고 읽기
TOOBIG1_1 JSR LDREAD
 LDX DOSLEN
 LDY DOSLEN+1
 LDA FMERR
 BEQ TOOBIG1_2
 JMP DOSERRM
*
* 읽은 자료를 셀로 바꾸고 문서 끝을 정한다
TOOBIG1_2 LDA #<TXT
 STA SRC
 LDA #>TXT
 STA SRC+1
 JSR LDFIN
 JMP LOADOK
 HEX 958595         ; V1.1 의 남은 코드 조각 (쓰지 않는다)
LOADOK BIT LCROM
*
* CLRPRM : 메뉴의 입력 줄을 지우고 돌아간다
CLRPRM LDX #$0B
 JMP CLRROW
M_TOOBIG HEX D1C0B7A9B7A0FF2090E0A280FF20C773 ; "화일이 너무 큽니다."
 HEX 93A09460FF2E00
*
* MERGE : 문서 끝에 화일을 이어 읽는다
MERGE JSR ASKNAME
 BIT LCRAM
 BIT LCRAM
 LDA DEND
 STA DOSA
 LDA DEND+1
 STA DOSA+1
 LDA #$32
 STA DOSCNO
 LDA #$01
 STA DOSPARM
*
* 메뉴 7 합침: 문서 끝에 이어 읽는다
 JSR LDOPEN
 SEC
 LDA #$FF
 SBC DEND
 STA PTR90
 LDA #$BD
 SBC DEND+1
 STA PTR90+1
 LDA DOSLEN
 CMP PTR90
 LDA DOSLEN+1
 SBC PTR90+1
 BCC MERGE_1
 JMP TOOBIG
MERGE_1 JSR DOSREAD
 LDX DOSLEN
 LDY DOSLEN+1
 LDA FMERR
 BEQ MERGE_2
 JMP DOSERRM
*
* 합친 자료를 셀로 바꾼다
MERGE_2 LDA DEND
 STA SRC
 LDA DEND+1
 STA SRC+1
 JSR LDFIN
 JMP MERGEOK
 HEX 818595         ; V1.1 의 남은 코드 조각 (쓰지 않는다)
MERGEOK BIT LCROM
 JMP CLRPRM
*
* 화일명을 묻기 전에 "텍스트" 표시
SAVE JSR SVNAME
 BIT LCRAM
 BIT LCRAM
 LDA #$67
 STA DOSA
 LDA #$5F
 STA DOSA+1
*
* 메뉴 4 저장
 JSR SVPRE
 JMP SAVEGO
 HEX 6CEAA595E95F8D6DEA ; V1.1 의 남은 코드 조각 (쓰지 않는다)
SAVEGO LDA #$30
 STA DOSCNO
 LDA #$09
 STA DOSPARM
 JSR DOSCMD
*
* 저장이 끝난 뒤 오류를 확인한다
 JSR EXPOST
 BNE DOSERRM
 BIT LCROM
 JMP CLRPRM
*
* DOSERRM : 메뉴 화면에서 DOS 오류를 보인다
DOSERRM LDX #$0B
 STX ROW
 LDX #$0C
 STX COL
 LDX FMERR
 JSR DOSERR
 BIT LCROM
 JSR WAITKEY
 JMP CLRPRM
*
* MSGMENU : 메뉴의 입력 줄에 문자열을 보이고 키를 기다린다
MSGMENU LDX #$0B
 STX ROW
 LDX #$0C
 STX COL
 JSR PUTS
 BIT LCROM
 JSR WAITKEY
 JMP CLRPRM
SPARE HEX 00000000000000000000
