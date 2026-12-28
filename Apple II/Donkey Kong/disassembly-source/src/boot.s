; ==========================================================================
; 부트 섹터, 게임 로더, RWTS (트랙 0)
; ==========================================================================
; 트랙 0. 부트 코드와 섹터 읽기 루틴. DOS 3.3 의 부트/RWTS 를 그대로 가져와
; 두 번째 단계(Loader)만 게임용으로 바꾼 것이다.

.include "symbols.inc"

BufHi    = $27  ; 부트 ROM: 읽어 들일 페이지
Slot16   = $2B  ; 슬롯 번호 x 16
BootSector = $3D
PageCnt  = $FA  ; 읽은 페이지 수
RomPtr   = $3E

; 디스크 컨트롤러와 RWTS 작업 변수
Q6L      = $C08C ; 데이터 읽기(슬롯 x 16 을 X 에 넣고 쓴다)
Q6H      = $C08D ; 데이터 쓰기 래치
Q7L      = $C08E ; 읽기 모드
Q7H      = $C08F ; 쓰기 모드
PHASE    = $C080 ; 헤드 모터 위상 코일
MOTOROFF = $C088
MOTORON  = $C089
DRIVE1   = $C08A
DRIVE2   = $C08B
NibIdx   = $26   ; 버퍼 위치, 임시
SeekDest = $2A   ; 목표 반 트랙
AdrField = $2C   ; 읽은 주소 필드: 체크섬, 섹터, 트랙, 볼륨
DrvFlag  = $35   ; 비트 7 = 드라이브 번호
DctPtr   = $3C   ; 장치 특성 표 주소
FmtVol   = $41
FmtTrk   = $44
FmtSync  = $45
MonTime  = $46   ; 모터가 돈 시간
IobPtr   = $48   ; IOB 주소
CurTrk   = $0478 ; 현재 반 트랙
RetryCnt = $0578
SlotSave = $05F8
SeekCnt  = $04F8
RecalCnt = $06F8

.segment "BOOT0"
.org $0800

; 첫 바이트 = 부트 ROM 이 읽을 섹터 수
	.byte	$01

; ----------------------------------------------------------------------
; 부트 0단계 ($0800). 부트 ROM 의 읽기 루틴을 빌려 트랙 0 섹터 0~9 를 $B600-$BFFF 에 읽고
; Loader 로 점프한다
; ----------------------------------------------------------------------
BootEntry:
	lda	BufHi
	cmp	#$09                   ; 첫 번째 실행인가
	bne	BootNext
	lda	Slot16
	lsr	a
	lsr	a
	lsr	a
	lsr	a
	ora	#$C0
	sta	RomPtr+1
	lda	#$5C                   ; ROM 의 읽기 진입점 $Cn5C
	sta	RomPtr
	clc
	lda	BootPage
	adc	BootCount
	sta	BootPage
BootNext:
	ldx	BootCount
	bmi	BootDone
	lda	BootInterleave,x       ; 이번에 읽을 물리 섹터
	sta	BootSector
	dec	BootCount
	lda	BootPage
	sta	BufHi
	dec	BootPage
	ldx	Slot16
	jmp	(RomPtr)               ; 부트 ROM $Cn5C 로 다음 섹터 읽기

BootDone:
	inc	BootPage
	inc	BootPage
	jsr	SETKBD                 ; 입력 = 키보드
	jsr	SETVID                 ; 출력 = 화면
	jsr	INIT                   ; 텍스트 창 초기화
	ldx	Slot16
	jmp	(BootJmp)              ; $B700 Loader 로

; 논리 섹터 -> 물리 섹터 순서
BootInterleave:
	.byte	$00,$0D,$0B,$09,$07,$05,$03,$01,$0E,$0C,$0A,$08,$06,$04,$02,$0F
	.byte	$48,$20,$64,$A7,$B0,$05,$A9,$00,$A8,$91,$40,$68,$4C,$D2,$A6,$AD
	.byte	$E6,$B5,$D0,$0B,$AD,$E4,$B5,$D0,$03,$CE,$E5,$B5,$CE,$E4,$B5,$CE
	.byte	$E6,$B5,$4C,$7E,$AE,$20,$94,$B1,$4C,$BE,$A6,$20,$A3,$A2,$AD,$EE
	.byte	$B5,$A8,$0A,$AD,$EF,$B5,$AA,$2A,$69,$01,$0A,$85,$42,$98,$E5,$42
	.byte	$8D,$E4,$B5,$8A,$E9,$00,$8D,$E5,$B5,$B0,$D7,$60,$C0,$01,$AD,$E6
	.byte	$B5,$D0,$37,$AD,$F6,$B5,$F0,$32,$AD,$C2,$B5,$F0,$2D,$90,$1D,$A9
	.byte	$AD,$20,$F1,$9D,$69,$80,$08,$20,$C6,$B0,$B0,$26,$28,$90,$05,$20
	.byte	$52,$B1,$70,$05,$20,$73,$B1,$F0,$09,$20,$99,$B1,$20,$FB,$9D,$B8
	.byte	$50,$E4,$20,$F7,$9D,$B0,$08,$20,$99,$B1,$B0,$03,$4C,$96,$AC,$4C
	.byte	$CA,$AC,$4C,$6F,$B3,$A3,$A0,$D2,$CF,$D2,$D2,$C5,$8D,$87,$8D,$00

; JMP (BootJmp): 하위 $00, 상위는 BootPage 값
BootJmp:
	.byte	$00

; 다음에 읽을 페이지
BootPage:
	.byte	$B6

; 남은 섹터 수
BootCount:
	.byte	$09

.segment "BOOT1"
.org $B700

; ----------------------------------------------------------------------
; 부트 1단계. 게임 본체를 읽는다.
; 트랙 $0E 섹터 $0F 부터 거꾸로 152 페이지를 $0800-$9FFF 에 읽는다. 56페이지($0800-$3FFF)를 읽은 순간
; Hi-Res 화면을 켜서 로딩 그림을 보여주고, 다 읽으면 $4000 으로 점프한다.
; ----------------------------------------------------------------------
Loader:
	stx	IOB+1                  ; 부트 슬롯
	stx	IOB+15                 ; 앞에 쓴 슬롯
	lda	#$00
	sta	RESETVEC               ; 리셋하면 $C600 으로(다시 부팅)
	lda	#$C6
	sta	RESETVEC+1
	eor	#$A5
	sta	RESETVEC+2
	nop
	nop
	nop
	bit	TXTSET                 ; 텍스트 화면으로 시작
	lda	#$01
	sta	IOB+12                 ; 명령 1 = 읽기
	sta	IOB+2                  ; 드라이브 1
	sta	IOB                    ; 표 종류 1
	lda	#$00
	sta	IOB+3                  ; 볼륨 0 = 확인하지 않음
	sta	PageCnt
	sta	IOB+8                  ; 버퍼 하위 = 0
	lda	#$0E
	sta	IOB+4                  ; 트랙
	lda	#$0F
	sta	IOB+5                  ; 섹터
	lda	#$08
	sta	IOB+9                  ; 버퍼 상위
LoaderRead:
	lda	#$B7
	ldy	#$E8
	jsr	RwtsEntry              ; 한 섹터 읽기
	inc	IOB+9                  ; 다음 페이지
	dec	IOB+5                  ; 앞 섹터로
	lda	IOB+5
	cmp	#$FF
	bne	LoaderNextTrk
	lda	#$0F
	sta	IOB+5                  ; 섹터
	dec	IOB+4                  ; 섹터 0 다음은 앞 트랙의 15
LoaderNextTrk:
	inc	PageCnt
	lda	PageCnt
	cmp	#$38                   ; $4000 앞까지 56페이지
	bne	LoaderCheckEnd
	bit	TXTCLR                 ; 그래픽 화면
	bit	MIXCLR                 ; 전체 화면
	bit	HIRES                  ; Hi-Res: 로딩 그림이 보인다
	jmp	LoaderRead

LoaderCheckEnd:
	cmp	#$98                   ; 152페이지를 다 읽었나
	bne	LoaderRead
	jmp	$4000                  ; 게임 시작

; ----------------------------------------------------------------------
; 여기부터 $B7B4 까지는 원래 DOS 3.3 에 있던 코드의 나머지. 게임에서는 쓰지 않는다
; ----------------------------------------------------------------------
	.byte	$69,$09,$8D,$F1,$B7,$A9,$0A,$8D,$E1,$B7,$38,$E9,$01,$8D,$FF,$B6
	.byte	$8D,$ED,$B7,$20,$93,$B7,$60,$00,$00,$00,$00,$00,$00
; 연속 페이지 읽기(쓰이지 않음)
OldReadPages:
	lda	$B7E5
	ldy	$B7E4
	jsr	RwtsEntry              ; 한 섹터 읽기
	ldy	IOB+5
	dey
	bpl	OldReadNext
	ldy	#$0F
	nop
	nop
	dec	IOB+4                  ; 섹터 0 다음은 앞 트랙의 15
OldReadNext:
	sty	IOB+5
	dec	IOB+9
	dec	$B7E1
	bne	OldReadPages
	rts

; ----------------------------------------------------------------------
; RWTS 진입점. A/Y = IOB 주소. 인터럽트를 막고 RwtsMain 을 부른다
; ----------------------------------------------------------------------
RwtsEntry:
	php
	sei
	jsr	RwtsMain
	bcs	RwtsError
	plp
	clc
	rts

; 실패: 캐리를 1로 돌려준다
RwtsError:
	plp
	sec
	rts

	.byte	$AD,$BC,$B5,$8D,$F1,$B7,$A9,$00,$8D,$F0,$B7,$AD,$F9,$B5,$49,$FF
	.byte	$8D,$EB,$B7,$60,$A9,$00,$A8,$91,$42,$C8,$D0,$FB,$60,$00,$1B,$00
	.byte	$0A,$1B,$E8,$B7,$00,$B6

; RWTS 매개변수 블록(IOB). +4 트랙, +5 섹터, +8/+9 버퍼 주소, +12 명령(1 = 읽기)
IobTable:
	.byte	$01,$60,$01,$FF,$22,$0E,$FB,$B7,$00,$96,$00,$01,$01,$00,$FE,$60
	.byte	$01
	.byte	$04,$FB,$00,$01,$EF,$D8,$00

; ----------------------------------------------------------------------
; RWTS: 256바이트를 6비트 니블로 바꾼다(쓰기용)
; ----------------------------------------------------------------------
PreNibble:
	ldx	#$00
	ldy	#$02
; 아래 2비트는 NibBuf2 에 모으고 위 6비트는 NibBuf1 에 둔다
PreNibLoop:
	dey
	lda	(RomPtr),y
	lsr	a
	rol	NibBuf2,x
	lsr	a
	rol	NibBuf2,x
	sta	NibBuf1,y
	inx
	cpx	#$56
	bcc	PreNibLoop
	ldx	#$00
	tya
	bne	PreNibLoop
	ldx	#$55
; 남는 비트를 지워 6비트로 만든다
PreNibMask:
	lda	NibBuf2,x
	and	#$3F
	sta	NibBuf2,x
	dex
	bpl	PreNibMask
	rts

; ----------------------------------------------------------------------
; RWTS: 섹터 쓰기
; ----------------------------------------------------------------------
WriteSector:
	sec
	stx	BufHi
	stx	$0678
	lda	Q6H,x
	lda	Q7L,x
	bmi	WrDone
	lda	NibBuf2
	sta	NibIdx
	lda	#$FF
	sta	Q7H,x
	ora	Q6L,x                  ; 니블 내보내기
	pha
	pla
	nop
	ldy	#$04
; 동기 바이트 $FF 5개
WrSyncLoop:
	pha
	pla
	jsr	WrNibble14
	dey
	bne	WrSyncLoop
	lda	#$D5
	jsr	WrNibble
	lda	#$AA
	jsr	WrNibble
	lda	#$AD
	jsr	WrNibble
	tya
	ldy	#$56
	bne	WrBuf2Eor
; 두 번째 버퍼(86바이트)를 거꾸로 쓴다
WrBuf2Loop:
	lda	NibBuf2,y
; 앞 값과 XOR 한 결과를 니블로 바꿔 쓴다
WrBuf2Eor:
	eor	NibBuf1+255,y
	tax
	lda	NibbleTable,x          ; 6비트 -> 니블
	ldx	BufHi
	sta	Q6H,x                  ; 쓸 니블을 래치에
	lda	Q6L,x                  ; 니블 읽기(비트 7이 1이 될 때까지)
	dey
	bne	WrBuf2Loop
	lda	NibIdx
	nop
; 첫 번째 버퍼(256바이트)를 쓴다
WrBuf1Loop:
	eor	NibBuf1,y
	tax
	lda	NibbleTable,x          ; 6비트 -> 니블
	ldx	$0678
	sta	Q6H,x                  ; 쓸 니블을 래치에
	lda	Q6L,x                  ; 니블 읽기(비트 7이 1이 될 때까지)
	lda	NibBuf1,y
	iny
	bne	WrBuf1Loop
	tax
	lda	NibbleTable,x          ; 6비트 -> 니블
	ldx	BufHi
	jsr	WrNibble7
	lda	#$DE
	jsr	WrNibble
	lda	#$AA
	jsr	WrNibble
	lda	#$EB
	jsr	WrNibble
	lda	#$FF
	jsr	WrNibble
	lda	Q7L,x
; 읽기 모드로 되돌린다
WrDone:
	lda	Q6L,x                  ; 니블 읽기(비트 7이 1이 될 때까지)
	rts

; 32사이클 간격을 맞추며 니블 하나를 쓴다
WrNibble:
	clc
; 앞쪽 지연을 조금 줄인 진입점
WrNibble14:
	pha
	pla
; 지연 없이 쓰는 진입점
WrNibble7:
	sta	Q6H,x                  ; 쓸 니블을 래치에
	ora	Q6L,x                  ; 니블 내보내기
	rts

; ----------------------------------------------------------------------
; RWTS: 니블을 256바이트로 되돌린다
; ----------------------------------------------------------------------
PostNibble:
	ldy	#$00
; NibBuf2 를 처음부터 다시 돈다
PostNibOuter:
	ldx	#$56
; 위 6비트와 아래 2비트를 합쳐 한 바이트를 만든다
PostNibLoop:
	dex
	bmi	PostNibOuter
	lda	NibBuf1,y
	lsr	NibBuf2,x
	rol	a
	lsr	NibBuf2,x
	rol	a
	sta	(RomPtr),y
	iny
	cpy	NibIdx
	bne	PostNibLoop
	rts

; ----------------------------------------------------------------------
; RWTS: 데이터 필드 읽기
; ----------------------------------------------------------------------
ReadSector:
	ldy	#$20
; 니블 32개 안에 시작 표시가 없으면 실패
RdDataTry:
	dey
	beq	RdFail
; 시작 표시 D5 를 기다린다
RdDataSync:
	lda	Q6L,x                  ; 니블 읽기(비트 7이 1이 될 때까지)
	bpl	RdDataSync
; D5 인가
RdDataD5:
	eor	#$D5
	bne	RdDataTry
	nop
; 다음은 AA
RdDataAA:
	lda	Q6L,x                  ; 니블 읽기(비트 7이 1이 될 때까지)
	bpl	RdDataAA
	cmp	#$AA
	bne	RdDataD5
	ldy	#$56
; 다음은 AD
RdDataAD:
	lda	Q6L,x                  ; 니블 읽기(비트 7이 1이 될 때까지)
	bpl	RdDataAD
	cmp	#$AD
	bne	RdDataD5
	lda	#$00
; 두 번째 버퍼 86바이트
RdBuf2Next:
	dey
	sty	NibIdx
; 니블 하나를 읽어 6비트로 바꾸고 앞 값과 XOR
RdBuf2Wait:
	ldy	Q6L,x                  ; 니블 읽기
	bpl	RdBuf2Wait
	eor	DenibbleTable-$96,y    ; 니블 -> 6비트, 앞 값과 XOR
	ldy	NibIdx
	sta	NibBuf2,y
	bne	RdBuf2Next
; 첫 번째 버퍼 256바이트
RdBuf1Next:
	sty	NibIdx
; 니블 하나를 읽어 6비트로 바꾸고 앞 값과 XOR
RdBuf1Wait:
	ldy	Q6L,x                  ; 니블 읽기
	bpl	RdBuf1Wait
	eor	DenibbleTable-$96,y    ; 니블 -> 6비트, 앞 값과 XOR
	ldy	NibIdx
	sta	NibBuf1,y
	iny
	bne	RdBuf1Next
; 체크섬이 맞아야 한다
RdChecksum:
	ldy	Q6L,x                  ; 니블 읽기
	bpl	RdChecksum
	cmp	DenibbleTable-$96,y    ; 체크섬 비교
	bne	RdFail
; 끝 표시 DE
RdEpilogDE:
	lda	Q6L,x                  ; 니블 읽기(비트 7이 1이 될 때까지)
	bpl	RdEpilogDE
	cmp	#$DE
	bne	RdFail
	nop
; 끝 표시 AA
RdEpilogAA:
	lda	Q6L,x                  ; 니블 읽기(비트 7이 1이 될 때까지)
	bpl	RdEpilogAA
	cmp	#$AA
	beq	RdOk
; 캐리 1 = 실패
RdFail:
	sec
	rts

; ----------------------------------------------------------------------
; RWTS: 주소 필드 읽기
; ----------------------------------------------------------------------
ReadAddress:
	ldy	#$FC
	sty	NibIdx
; 니블 약 768개 안에 주소 필드가 없으면 실패
RdAdrTry:
	iny
	bne	RdAdrSync
	inc	NibIdx
	beq	RdFail
; 시작 표시를 기다린다
RdAdrSync:
	lda	Q6L,x                  ; 니블 읽기(비트 7이 1이 될 때까지)
	bpl	RdAdrSync
; D5 인가
RdAdrD5:
	cmp	#$D5
	bne	RdAdrTry
	nop
; 다음은 AA
RdAdrAA:
	lda	Q6L,x                  ; 니블 읽기(비트 7이 1이 될 때까지)
	bpl	RdAdrAA
	cmp	#$AA
	bne	RdAdrD5
	ldy	#$03
; 다음은 96
RdAdrMark:
	lda	Q6L,x                  ; 니블 읽기(비트 7이 1이 될 때까지)
	bpl	RdAdrMark
	cmp	#$96
	bne	RdAdrD5
	lda	#$00
; 볼륨, 트랙, 섹터, 체크섬을 차례로 읽는다
RdAdrNext:
	sta	BufHi
; 홀수 비트
RdAdrOdd:
	lda	Q6L,x                  ; 니블 읽기(비트 7이 1이 될 때까지)
	bpl	RdAdrOdd
	rol	a
	sta	NibIdx
; 짝수 비트를 합쳐 한 바이트로
RdAdrEven:
	lda	Q6L,x                  ; 니블 읽기(비트 7이 1이 될 때까지)
	bpl	RdAdrEven
	and	NibIdx
	sta	a:AdrField,y
	eor	BufHi
	dey
	bpl	RdAdrNext
	tay
	bne	RdFail
; 끝 표시 DE
RdAdrEpiDE:
	lda	Q6L,x                  ; 니블 읽기(비트 7이 1이 될 때까지)
	bpl	RdAdrEpiDE
	cmp	#$DE
	bne	RdFail
	nop
; 끝 표시 AA
RdAdrEpiAA:
	lda	Q6L,x                  ; 니블 읽기(비트 7이 1이 될 때까지)
	bpl	RdAdrEpiAA
	cmp	#$AA
	bne	RdFail
; 캐리 0 = 성공
RdOk:
	clc
	rts

; ----------------------------------------------------------------------
; RWTS: 헤드 이동
; ----------------------------------------------------------------------
SeekTrack:
	stx	Slot16
	sta	SeekDest
	cmp	CurTrk
	beq	SeekRts
	lda	#$00
	sta	NibIdx
; 목표 트랙에 닿을 때까지 반 트랙씩
SeekLoop:
	lda	CurTrk
	sta	BufHi
	sec
	sbc	SeekDest
	beq	SeekSettle
	bcs	SeekOut
	eor	#$FF
	inc	CurTrk
	bcc	SeekDelta
; 바깥쪽(트랙 0 쪽)으로
SeekOut:
	adc	#$FE
	dec	CurTrk
; 남은 거리와 지금까지 간 거리 중 작은 쪽으로 속도를 정한다
SeekDelta:
	cmp	NibIdx
	bcc	SeekMax
	lda	NibIdx
; 표의 끝(12)을 넘지 않게 한다
SeekMax:
	cmp	#$0C
	bcs	SeekStep
	tay
; 새 위상을 켜고, 기다리고, 옛 위상을 끈다
SeekStep:
	sec
	jsr	SeekPhaseCur
	lda	PhaseOnTime,y
	jsr	ArmDelay               ; 지연
	lda	BufHi
	clc
	jsr	SeekPhase
	lda	PhaseOffTime,y
	jsr	ArmDelay               ; 지연
	inc	NibIdx
	bne	SeekLoop
; 헤드가 멈출 때까지 기다린다
SeekSettle:
	jsr	ArmDelay               ; 지연
	clc
; 현재 트랙의 위상
SeekPhaseCur:
	lda	CurTrk
; 위상 코일 하나를 켜거나(C=1) 끈다(C=0)
SeekPhase:
	and	#$03
	rol	a
	ora	Slot16
	tax
	lda	PHASE,x
	ldx	Slot16
SeekRts:
	rts

	.byte	$AA,$A0,$A0

; ----------------------------------------------------------------------
; RWTS: 헤드 이동 지연
; ----------------------------------------------------------------------
ArmDelay:
	ldx	#$11
; 약 100마이크로초
ArmDelayIn:
	dex
	bne	ArmDelayIn
	inc	MonTime
	bne	ArmDelayNext
	inc	MonTime+1
; A 번 되풀이한다
ArmDelayNext:
	sec
	sbc	#$01
	bne	ArmDelay
	rts

; 헤드 이동: 위상을 켜 두는 시간
PhaseOnTime:
	.byte	$01,$30,$28,$24,$20,$1E,$1D,$1C,$1C,$1C,$1C,$1C

; 헤드 이동: 위상을 끈 뒤 기다리는 시간
PhaseOffTime:
	.byte	$70,$2C,$26,$22,$1F,$1E,$1D,$1C,$1C,$1C,$1C,$1C

; 쓰기 변환표 6비트 -> 디스크 니블
NibbleTable:
	.byte	$96,$97,$9A,$9B,$9D,$9E,$9F,$A6,$A7,$AB,$AC,$AD,$AE,$AF,$B2,$B3
	.byte	$B4,$B5,$B6,$B7,$B9,$BA,$BB,$BC,$BD,$BE,$BF,$CB,$CD,$CE,$CF,$D3
	.byte	$D6,$D7,$D9,$DA,$DB,$DC,$DD,$DE,$DF,$E5,$E6,$E7,$E9,$EA,$EB,$EC
	.byte	$ED,$EE,$EF,$F2,$F3,$F4,$F5,$F6,$F7,$F9,$FA,$FB,$FC,$FD,$FE,$FF
	.byte	$B3,$B3,$A0,$E0,$B3,$C3,$C5,$B3,$A0,$E0,$B3,$C3,$C5,$B3,$A0,$E0
	.byte	$B3,$B3,$C5,$AA,$A0,$82,$B3,$B3,$C5,$AA,$A0,$82,$C5,$B3,$B3,$AA
	.byte	$88,$82,$C5,$B3,$B3,$AA,$88,$82,$C5,$C4,$B3,$B0,$88

; 읽기 변환표
DenibbleTable:
	.byte	$00,$01,$98,$99,$02,$03,$9C,$04,$05,$06,$A0,$A1,$A2,$A3,$A4,$A5
	.byte	$07,$08,$A8,$A9,$AA,$09,$0A,$0B,$0C,$0D,$B0,$B1,$0E,$0F,$10,$11
	.byte	$12,$13,$B8,$14,$15,$16,$17,$18,$19,$1A,$C0,$C1,$C2,$C3,$C4,$C5
	.byte	$C6,$C7,$C8,$C9,$CA,$1B,$CC,$1C,$1D,$1E,$D0,$D1,$D2,$1F,$D4,$D5
	.byte	$20,$21,$D8,$22,$23,$24,$25,$26,$27,$28,$E0,$E1,$E2,$E3,$E4,$29
	.byte	$2A,$2B,$E8,$2C,$2D,$2E,$2F,$30,$31,$32,$F0,$F1,$33,$34,$35,$36
	.byte	$37,$38,$F8,$39,$3A,$3B,$3C,$3D,$3E,$3F

; 니블 버퍼(디스크에 저장된 값은 의미 없음)
NibBuf1:
	.byte	$01,$0A,$11,$0A,$08,$20,$20,$0E,$18,$06,$02,$31,$02,$09,$08,$27
	.byte	$22,$00,$12,$0A,$0A,$04,$00,$00,$03,$2A,$00,$04,$00,$00,$22,$08
	.byte	$10,$28,$12,$02,$00,$02,$08,$11,$0A,$08,$02,$28,$11,$01,$39,$22
	.byte	$31,$01,$05,$18,$20,$28,$02,$10,$06,$02,$09,$02,$05,$2C,$10,$00
	.byte	$08,$2E,$00,$05,$02,$28,$18,$02,$30,$23,$02,$20,$32,$04,$11,$02
	.byte	$14,$02,$08,$09,$12,$20,$0E,$2F,$23,$30,$2F,$23,$30,$0C,$17,$2A
	.byte	$3F,$27,$23,$30,$37,$23,$30,$12,$1A,$08,$30,$2F,$08,$30,$2F,$27
	.byte	$23,$30,$37,$23,$30,$3A,$22,$34,$3C,$2A,$35,$08,$35,$2F,$2A,$2A
	.byte	$08,$35,$2F,$2A,$25,$08,$35,$2F,$29,$10,$08,$31,$2F,$29,$11,$08
	.byte	$31,$2F,$29,$0F,$08,$31,$2F,$29,$10,$11,$11,$11,$0F,$12,$12,$01
	.byte	$0F,$27,$23,$30,$2F,$23,$30,$1A,$02,$2A,$08,$35,$2F,$2A,$37,$08
	.byte	$35,$2F,$2A,$2A,$08,$35,$2F,$2A,$3A,$08,$35,$2F,$06,$2F,$23,$30
	.byte	$2F,$23,$30,$18,$12,$12,$01,$0F,$27,$23,$30,$37,$23,$30,$1A,$3A
	.byte	$3A,$3A,$02,$2A,$3A,$3A,$12,$1A,$27,$23,$30,$37,$23,$30,$18,$22
	.byte	$29,$3A,$24,$28,$25,$22,$25,$3A,$24,$28,$25,$22,$25,$24,$24,$32
	.byte	$25,$34,$25,$24,$24,$32,$25,$34,$25,$24,$28,$32,$28,$29,$21,$29
NibBuf2:
	.byte	$10,$A1,$45,$28,$21,$82,$80,$38,$62,$19,$0B,$C5,$0B,$24,$21,$9C
	.byte	$88,$00,$48,$28,$2B,$10,$00,$03,$0C,$A9,$01,$10,$01,$00,$88,$22
	.byte	$40,$A0,$48,$09,$01,$08,$21,$44,$29,$22,$08,$A0,$45,$06,$E4,$8A
	.byte	$C4,$06,$16,$60,$80,$A0,$09,$40,$18,$0A,$24,$0A,$16,$B0,$43,$00
	.byte	$20,$BB,$00,$14,$08,$A0,$60,$0A,$C0,$8F,$0A,$83,$CA,$11,$44,$08
	.byte	$51,$0A,$20,$26,$4A,$80

; ----------------------------------------------------------------------
; RWTS: 주소 필드 쓰기(포맷용)
; ----------------------------------------------------------------------
WriteAddress:
	sec
	lda	Q6H,x
	lda	Q7L,x
	bmi	WaDone
	lda	#$FF
	sta	Q7H,x
	cmp	Q6L,x                  ; 니블 내보내기
	pha
	pla
; 동기 바이트 $FF 를 Y 개 쓴다
WaSyncLoop:
	jsr	WaRts
	jsr	WaRts
	sta	Q6H,x                  ; 쓸 니블을 래치에
	cmp	Q6L,x                  ; 니블 내보내기
	nop
	dey
	bne	WaSyncLoop
	lda	#$D5
	jsr	WaNibble
	lda	#$AA
	jsr	WaNibble
	lda	#$96
	jsr	WaNibble
	lda	FmtVol
	jsr	WaByte
	lda	FmtTrk
	jsr	WaByte
	lda	RomPtr+1
	jsr	WaByte
	lda	FmtVol
	eor	FmtTrk
	eor	RomPtr+1
	pha
	lsr	a
	ora	RomPtr
	sta	Q6H,x                  ; 쓸 니블을 래치에
	lda	Q6L,x                  ; 니블 읽기(비트 7이 1이 될 때까지)
	pla
	ora	#$AA
	jsr	WaNibNop
	lda	#$DE
	jsr	WaNibble
	lda	#$AA
	jsr	WaNibble
	lda	#$EB
	jsr	WaNibble
	clc
; 읽기 모드로 되돌린다
WaDone:
	lda	Q7L,x
	lda	Q6L,x                  ; 니블 읽기(비트 7이 1이 될 때까지)
WaRts:
	rts

; 한 바이트를 홀수, 짝수 비트로 나눠 두 니블로 쓴다
WaByte:
	pha
	lsr	a
	ora	RomPtr
	sta	Q6H,x                  ; 쓸 니블을 래치에
	cmp	Q6L,x                  ; 니블 내보내기
	pla
	nop
	nop
	nop
	ora	#$AA
WaNibNop:
	nop
; 간격을 맞추며 니블 하나를 쓴다
WaNibble:
	nop
	pha
	pla
	sta	Q6H,x                  ; 쓸 니블을 래치에
	cmp	Q6L,x                  ; 니블 내보내기
	rts

	.byte	$88,$A5,$E8,$91,$A0,$94,$88,$96,$E8,$91,$A0,$94,$88,$96,$91,$91
	.byte	$C8,$94,$D0,$96,$91,$91,$C8,$94,$D0,$96,$91,$A3,$C8,$A0,$A5,$85
	.byte	$A4

; ----------------------------------------------------------------------
; RWTS 본체
; ----------------------------------------------------------------------
RwtsMain:
	sty	IobPtr
	sta	IobPtr+1
	ldy	#$02
	sty	RecalCnt
	ldy	#$04
	sty	SeekCnt
	ldy	#$01
	lda	(IobPtr),y
	tax
	ldy	#$0F
	cmp	(IobPtr),y
	beq	RmMotorTest
	txa
	pha
	lda	(IobPtr),y
	tax
	pla
	pha
	sta	(IobPtr),y
	lda	Q7L,x
; 앞에 쓰던 슬롯의 모터가 멈출 때까지 기다린다
RmWaitStop:
	ldy	#$08
	lda	Q6L,x                  ; 니블 읽기(비트 7이 1이 될 때까지)
; 읽은 값이 8번 그대로면 멈춘 것
RmWaitCmp:
	cmp	Q6L,x                  ; 니블 내보내기
	bne	RmWaitStop
	dey
	bne	RmWaitCmp
	pla
	tax
; 이 드라이브가 이미 돌고 있는지 본다
RmMotorTest:
	lda	Q7L,x
	lda	Q6L,x                  ; 니블 읽기(비트 7이 1이 될 때까지)
	ldy	#$08
; 읽은 값이 바뀌면 돌고 있는 것
RmMotorLoop:
	lda	Q6L,x                  ; 니블 읽기(비트 7이 1이 될 때까지)
	pha
	pla
	pha
	pla
	stx	SlotSave
	cmp	Q6L,x                  ; 니블 내보내기
	bne	RmMotorOn
	dey
	bne	RmMotorLoop
; 모터를 켜고 IOB 의 주소들을 제로 페이지로 복사한다
RmMotorOn:
	php
	lda	MOTORON,x              ; 모터 켜기
	ldy	#$06
; 버퍼 주소와 장치 표 주소
RmCopyPtr:
	lda	(IobPtr),y
	sta	$0036,y
	iny
	cpy	#$0A
	bne	RmCopyPtr
	ldy	#$03
	lda	(DctPtr),y
	sta	MonTime+1
	ldy	#$02
	lda	(IobPtr),y
	ldy	#$10
	cmp	(IobPtr),y
	beq	RmDrive
	sta	(IobPtr),y
	plp
	ldy	#$00
	php
; 드라이브 번호의 비트 0
RmDrive:
	ror	a
	bcc	RmDrive2
	lda	DRIVE1,x
	bcs	RmDriveSet
; 드라이브 2
RmDrive2:
	lda	DRIVE2,x
; 드라이브가 바뀌었으면 잠시 기다린다
RmDriveSet:
	ror	DrvFlag
	plp
	php
	bne	RmSeek
	ldy	#$07
; 모터 전원이 안정될 때까지
RmDriveWait:
	jsr	ArmDelay               ; 지연
	dey
	bne	RmDriveWait
	ldx	SlotSave
; IOB 의 트랙으로 헤드를 옮긴다
RmSeek:
	ldy	#$04
	lda	(IobPtr),y
	jsr	MySeek                 ; 헤드 이동
	plp
	bne	RmCommand
	ldy	MonTime+1
	bpl	RmCommand
; 모터가 제 속도가 될 때까지
RmSpinWait:
	ldy	#$12
RmSpinIn:
	dey
	bne	RmSpinIn
	inc	MonTime
	bne	RmSpinWait
	inc	MonTime+1
	bne	RmSpinWait
; IOB 명령: 0 이동만, 1 읽기, 2 쓰기, 4 포맷
RmCommand:
	ldy	#$0C
	lda	(IobPtr),y
	beq	RmSeekOnly
	cmp	#$04
	beq	RmFormatJmp
	ror	a
	php
	bcs	RmRetryInit
	jsr	PreNibble              ; 니블로 바꾸기
; 주소 필드를 최대 48번 찾는다
RmRetryInit:
	ldy	#$30
	sty	RetryCnt
; 주소 필드 읽기
RmFindAdr:
	ldx	SlotSave
	jsr	ReadAddress            ; 주소 필드 읽기
	bcc	RmCheckTrk
; 다시 시도
RmRetry:
	dec	RetryCnt
	bpl	RmFindAdr
; 못 찾으면 트랙 0 부터 헤드 위치를 다시 맞춘다
RmRecal:
	lda	CurTrk
	pha
	lda	#$60
	jsr	SetTrack
	dec	RecalCnt
	beq	RmDriveErr
	lda	#$04
	sta	SeekCnt
	lda	#$00
	jsr	MySeek                 ; 헤드 이동
	pla
; 원래 트랙으로 돌아가 다시 시도
RmReseek:
	jsr	MySeek                 ; 헤드 이동
	jmp	RmRetryInit

; 읽은 트랙 번호가 맞는가
RmCheckTrk:
	ldy	AdrField+2
	cpy	CurTrk
	beq	RmCheckVol
	lda	CurTrk
	pha
	tya
	jsr	SetTrack
	pla
	dec	SeekCnt
	bne	RmReseek
	beq	RmRecal
; 오류 $40: 드라이브 오류
RmDriveErr:
	pla
	lda	#$40
RmErrorPlp:
	plp
	jmp	RmExit

; 이동만 하는 명령은 여기서 끝난다
RmSeekOnly:
	beq	RmSuccess
; 포맷으로
RmFormatJmp:
	jmp	Format

; 볼륨 번호 확인(0 이면 무엇이든 허용)
RmCheckVol:
	ldy	#$03
	lda	(IobPtr),y
	pha
	lda	AdrField+3
	ldy	#$0E
	sta	(IobPtr),y
	pla
	beq	RmCheckSec
	cmp	AdrField+3
	beq	RmCheckSec
	lda	#$20
	bne	RmErrorPlp
; 섹터 번호를 변환표로 바꿔 비교하고 읽거나 쓴다
RmCheckSec:
	ldy	#$05
	lda	(IobPtr),y
	tay
	lda	SkewTable,y            ; 논리 섹터 -> 물리 섹터
	cmp	AdrField+1
	bne	RmRetry
	plp
	bcc	RmWrite
	jsr	ReadSector             ; 데이터 필드 읽기
	php
	bcs	RmRetry
	plp
	ldx	#$00
	stx	NibIdx
	jsr	PostNibble             ; 256바이트로 되돌리기
	ldx	SlotSave
; 성공: 캐리 0
RmSuccess:
	clc
	.byte	$24			; BIT $38 로 해석되어 바로 뒤의 SEC 를 건너뛴다
; 결과 코드를 IOB+13 에 넣고 모터를 끈다
RmExit:
	sec
	ldy	#$0D
	sta	(IobPtr),y
	lda	MOTOROFF,x             ; 모터 끄기
	rts

; 쓰기. 쓰기 금지면 오류 $10
RmWrite:
	jsr	WriteSector            ; 데이터 필드 쓰기
	bcc	RmSuccess
	lda	#$10
	bcs	RmExit
; 트랙 번호를 반 트랙 단위로 바꿔 이동한다
MySeek:
	pha
	ldy	#$01
	lda	(DctPtr),y
	ror	a
	pla
	bcc	MySeekGo
	asl	a
	jsr	MySeekGo
	lsr	CurTrk
	rts

; 드라이브별로 기억해 둔 현재 트랙을 꺼낸다
MySeekGo:
	sta	SeekDest
	jsr	SlotToY
	lda	CurTrk,y
	bit	DrvFlag
	bmi	MySeekSet
	lda	SeekCnt,y
MySeekSet:
	sta	CurTrk
	lda	SeekDest
	bit	DrvFlag
	bmi	MySeekDrv
	sta	SeekCnt,y
	bpl	MySeekJmp
MySeekDrv:
	sta	CurTrk,y
MySeekJmp:
	jmp	SeekTrack

; Y = 슬롯 번호
SlotToY:
	txa
	lsr	a
	lsr	a
	lsr	a
	lsr	a
	tay
	rts

; 이 드라이브의 현재 트랙 값을 바꾼다
SetTrack:
	pha
	ldy	#$02
	lda	(IobPtr),y
	ror	a
	ror	DrvFlag
	jsr	SlotToY
	pla
	asl	a
	bit	DrvFlag
	bmi	SetTrack1
	sta	SeekCnt,y
	bpl	SetTrackRts
SetTrack1:
	sta	CurTrk,y
SetTrackRts:
	rts

; 디스크 포맷. 게임에서는 쓰지 않는다
Format:
	ldy	#$03
	lda	(IobPtr),y
	sta	FmtVol
	lda	#$AA
	sta	RomPtr
	ldy	#$56
	lda	#$00
	sta	FmtTrk
; 빈 섹터 데이터 만들기
FmtClr2:
	sta	NibBuf1+255,y
	dey
	bne	FmtClr2
FmtClr1:
	sta	NibBuf1,y
	dey
	bne	FmtClr1
	lda	#$50
	jsr	SetTrack
	lda	#$28
	sta	FmtSync
; 트랙 하나 포맷
FmtTrack:
	lda	FmtTrk
	jsr	MySeek                 ; 헤드 이동
	jsr	FmtWrTrack
	lda	#$08
	bcs	FmtError
	lda	#$30
	sta	RetryCnt
; 섹터 0 을 다시 읽어 확인한다
FmtVerify:
	sec
	dec	RetryCnt
	beq	FmtError
	jsr	ReadAddress            ; 주소 필드 읽기
	bcs	FmtVerify
	lda	AdrField+1
	bne	FmtVerify
	jsr	ReadSector             ; 데이터 필드 읽기
	bcs	FmtVerify
	inc	FmtTrk
	lda	FmtTrk
	cmp	#$23
	bcc	FmtTrack
	clc
	bcc	FmtExit
; 결과 코드 저장
FmtError:
	ldy	#$0D
	sta	(IobPtr),y
	sec
; 모터를 끈다
FmtExit:
	lda	MOTOROFF,x             ; 모터 끄기
	rts

; 섹터 16개를 이어서 쓴다
FmtWrTrack:
	lda	#$00
	sta	RomPtr+1
	ldy	#$80
	bne	FmtWrOne
; 섹터 사이의 동기 바이트 수
FmtWrSec:
	ldy	FmtSync
; 주소 필드와 데이터 필드
FmtWrOne:
	jsr	WriteAddress
	bcs	FmtRts
	jsr	WriteSector            ; 데이터 필드 쓰기
	bcs	FmtRts
	inc	RomPtr+1
	lda	RomPtr+1
	cmp	#$10
	bcc	FmtWrSec
	ldy	#$0F
	sty	RomPtr+1
	lda	#$30
	sta	RetryCnt
; 섹터 확인표를 채운다
FmtMapClr:
	sta	FmtMap,y
	dey
	bpl	FmtMapClr
	ldy	FmtSync
; 첫 섹터가 돌아올 때까지 기다린다
FmtGapWait:
	jsr	FmtRts
	jsr	FmtRts
	jsr	FmtRts
	pha
	pla
	nop
	dey
	bne	FmtGapWait
	jsr	ReadAddress            ; 주소 필드 읽기
	bcs	FmtSync15
	lda	AdrField+1
	beq	FmtRdData
	lda	#$10
	cmp	FmtSync
	lda	FmtSync
	sbc	#$01
	sta	FmtSync
	cmp	#$05
	bcs	FmtSync15
	sec
	rts

; 섹터를 하나씩 다시 읽어 확인
FmtRdAdr:
	jsr	ReadAddress            ; 주소 필드 읽기
	bcs	FmtRdRetry
FmtRdData:
	jsr	ReadSector             ; 데이터 필드 읽기
	bcc	FmtMark
FmtRdRetry:
	dec	RetryCnt
	bne	FmtRdAdr
; 섹터 15 를 찾아 다시 쓰기 시작할 자리를 맞춘다
FmtSync15:
	jsr	ReadAddress            ; 주소 필드 읽기
	bcs	FmtSyncRetry
	lda	AdrField+1
	cmp	#$0F
	bne	FmtSyncRetry
	jsr	ReadSector             ; 데이터 필드 읽기
	bcc	FmtWrTrack
FmtSyncRetry:
	dec	RetryCnt
	bne	FmtSync15
	sec
FmtRts:
	rts

; 확인한 섹터를 표시한다
FmtMark:
	ldy	AdrField+1
	lda	FmtMap,y
	bmi	FmtRdRetry
	lda	#$FF
	sta	FmtMap,y
	dec	RomPtr+1
	bpl	FmtRdAdr
	lda	FmtTrk
	bne	FmtOk
	lda	FmtSync
	cmp	#$10
	bcc	FmtRts
	dec	FmtSync
	dec	FmtSync
FmtOk:
	clc
	rts

; 포맷할 때 쓰는 섹터 확인표
FmtMap:
	.byte	$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF

; 논리 섹터 -> 물리 섹터
SkewTable:
	.byte	$00,$0D,$0B,$09,$07,$05,$03,$01,$0E,$0C,$0A,$08,$06,$04,$02,$0F
	.byte	$20,$93,$FE,$AD,$81,$C0,$AD,$81,$C0,$A9,$00,$8D,$00,$E0,$4C,$44
	.byte	$B7,$00,$00,$00,$8D,$63,$AA,$8D,$70,$AA,$8D,$71,$AA,$60,$20,$5B
	.byte	$A7,$8C,$B7,$AA,$60,$20,$7E,$AE,$AE,$9B,$B3,$9A,$20,$16,$A3,$BA
	.byte	$8E,$9B,$B3,$A9,$09,$4C,$85,$B3
