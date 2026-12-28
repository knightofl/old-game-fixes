; ==========================================================================
; 뛰어넘기 점수, 점수 표시, 보너스 시간, 죽음
; ==========================================================================
; 점수 계산과 표시, 보너스 시간, 죽음 처리다.
; 점수는 한 바이트에 한 자리씩 낮은 자리부터 저장한다(Score+0 이 1 자리).

; ----------------------------------------------------------------------
; 점프 정점(11프레임)에서 바로 아래 있는 적의 수를 세어 점수를 준다
; ----------------------------------------------------------------------
CheckJumpOver:
	lda	Jumping                 ; 점프 중이면 1
	beq	CheckJumpOverRts
	lda	JumpFrame               ; 점프 프레임 번호 0~26
	cmp	#$0B                    ; 점프 정점에서만
	beq	JumpOverCount
CheckJumpOverRts:
	rts

; 스테이지별로 확인할 적이 다르다
JumpOverCount:
	lda	#$00
	sta	HitCount                ; 충돌 수 초기화
	lda	Stage                   ; 스테이지 종류: 0 통, 1 리벳, 2 엘리베이터, 3 컨베이어
	bne	JumpOverStage3          ; 통 스테이지가 아니면
	jsr	CountBarrelsUnder
	jmp	JumpOverFires

; 컨베이어: 파이
JumpOverStage3:
	cmp	#$03                    ; 컨베이어 스테이지인가
	bne	JumpOverFb
	jsr	CountPiesUnder
; 스테이지 0, 3: 불도 센다
JumpOverFires:
	jsr	CountFiresUnder
	jmp	JumpOverScore

; 스테이지 1, 2: 불덩이
JumpOverFb:
	jsr	CountFbUnder
; 3개 이상은 3개로 친다
JumpOverScore:
	lda	HitCount
	cmp	#$04
	bcc	JumpOverAdd
	lda	#$03
; 점수를 더하고 마리오 발밑에 점수를 띄운다
JumpOverAdd:
	tax
	lda	JumpScoreTbl,x          ; 한 번에 뛰어넘은 수별 점수: 0, 100, 300, 800
	beq	JumpOverRts
	sta	SprW
	lda	CurPlayer               ; 현재 플레이어 0/1
	asl	a
	asl	a
	asl	a                       ; 플레이어 번호 x 8 = 점수 배열 위치
	tax
	lda	SprW
	clc
	adc	Score+2,x               ; 점수 배열
	sta	Score+2,x               ; 점수 100 자리
	lda	MarioY                  ; 마리오 현재 Y (화면 줄, 그림 위쪽)
	clc
	adc	#$18
	sta	DrawRow
	lda	MarioX                  ; 마리오 현재 X
	sta	DrawCol
	jsr	AddPopup                ; 점수 표시 등록
	jsr	FixScoreCarry           ; 점수 자리올림
	jsr	ShowScore               ; 점수 다시 그리기
JumpOverRts:
	rts

; ----------------------------------------------------------------------
; 마리오 아래에 있는 통의 수를 HitCount 에 센다
; ----------------------------------------------------------------------
CountBarrelsUnder:
	ldx	CurPlayer               ; 현재 플레이어 0/1
	lda	Level,x                 ; 현재 플레이어의 레벨
	tax
	lda	BarrelMax,x             ; 레벨별 최대 통 수
	sta	BarrelIdx               ; 처리 중인 통 번호
	lda	#$00
	sta	Temp56
; 빈 자리가 아닌 통을 하나씩 본다
CntBarrelLoop:
	ldx	Temp56                  ; 확인 중인 번호
	cpx	BarrelIdx
	beq	CntBarrelRts
	lda	BarrelX,x               ; 통 X, $FF = 빈 자리, $FE = 특수 통이 예약한 자리
	cmp	#$FF                    ; 빈 자리인가
	bne	CntBarrelY
; 다음 통
CntBarrelNext:
	inc	Temp56
	jmp	CntBarrelLoop

CntBarrelRts:
	rts

; 마리오보다 조금 아래(약 12~24줄)에 있는가
CntBarrelY:
	lda	MarioY                  ; 마리오 현재 Y (화면 줄, 그림 위쪽)
	clc
	adc	#$0C
	sta	SprW
	lda	BarrelY,x               ; 통 Y
	cmp	SprW                    ; 비교할 줄, 열
	bcc	CntBarrelNext
	lda	SprW
	clc
	adc	#$0C
	cmp	BarrelY,x
	bcc	CntBarrelNext
	lda	MarioX                  ; 마리오 현재 X
	sec
	sbc	#$03                    ; 왼쪽 3열부터 7열 폭 안에 있으면 뛰어넘은 것으로 본다
	sta	SprW
	ldy	#$07                    ; 7열을 차례로 비교한다
; 열이 마리오 근처인가
CntBarrelX:
	lda	BarrelX,x
	cmp	SprW                    ; 비교할 줄, 열
	beq	CntBarrelHit
	inc	SprW                    ; 다음 열
	dey
	bne	CntBarrelX
	jmp	CntBarrelNext

; 뛰어넘은 수에 더한다
CntBarrelHit:
	inc	HitCount                ; 하나 찾았다
	jmp	CntBarrelNext

; ----------------------------------------------------------------------
; 마리오 아래에 있는 불덩이의 수를 HitCount 에 센다
; ----------------------------------------------------------------------
CountFbUnder:
	ldx	Stage                   ; 스테이지 종류: 0 통, 1 리벳, 2 엘리베이터, 3 컨베이어
	lda	FbMax,x                 ; 스테이지별 최대 불덩이 수
	sta	FbIdx                   ; 처리 중인 불덩이 번호
	lda	#$00
	sta	Temp56
; 빈 자리가 아닌 불덩이를 하나씩 본다
CntFbLoop:
	ldx	Temp56                  ; 확인 중인 번호
	cpx	FbIdx
	beq	CntFbRts
	lda	FbX,x                   ; 불덩이 X, $FF = 빈 자리
	cmp	#$FF                    ; 빈 자리인가
	bne	CntFbY
; 다음 불덩이
CntFbNext:
	inc	Temp56
	jmp	CntFbLoop

CntFbRts:
	rts

; 마리오보다 조금 아래(약 12~24줄)에 있는가
CntFbY:
	lda	MarioY                  ; 마리오 현재 Y (화면 줄, 그림 위쪽)
	clc
	adc	#$0C
	sta	SprW
	lda	FbY,x                   ; 불덩이 Y
	cmp	SprW                    ; 비교할 줄, 열
	bcc	CntFbNext
	lda	SprW
	clc
	adc	#$0A
	cmp	FbY,x
	bcc	CntFbNext
	ldy	#$03                    ; 3열을 차례로 비교한다
	lda	MarioX                  ; 마리오 현재 X
	sta	SprW
	dec	SprW
; 열이 마리오 근처인가
CntFbX:
	lda	FbX,x
	cmp	SprW                    ; 비교할 줄, 열
	beq	CntFbHit
	inc	SprW                    ; 다음 열
	dey
	bne	CntFbX
	jmp	CntFbNext

; 뛰어넘은 수에 더한다
CntFbHit:
	inc	HitCount                ; 하나 찾았다
	jmp	CntFbNext

; ----------------------------------------------------------------------
; 마리오 아래에 있는 불을 센다. 스테이지 0 에서는 첫 번째 불만 센다
; ----------------------------------------------------------------------
CountFiresUnder:
	lda	#$01
	sta	FireIdx                 ; 처리 중인 불 번호
	lda	Stage                   ; 스테이지 종류: 0 통, 1 리벳, 2 엘리베이터, 3 컨베이어
	beq	CntFireInit             ; 통 스테이지면
	ldx	CurPlayer               ; 현재 플레이어 0/1
	lda	Level,x                 ; 현재 플레이어의 레벨
	tax
	lda	FireMax,x               ; 레벨별 최대 불 수(스테이지 3)
	sta	FireIdx
; 불의 최대 수를 정한 뒤 센다
CntFireInit:
	lda	#$00
	sta	Temp56
; 빈 자리가 아닌 불을 하나씩 본다
CntFireLoop:
	ldx	Temp56                  ; 확인 중인 번호
	cpx	FireIdx
	beq	CntFireRts
	lda	FireX,x                 ; 불 X, $FF = 빈 자리
	cmp	#$FF                    ; 빈 자리인가
	bne	CntFireY
; 다음 불
CntFireNext:
	inc	Temp56
	jmp	CntFireLoop

CntFireRts:
	rts

; 마리오보다 조금 아래(약 12~24줄)에 있는가
CntFireY:
	lda	MarioY                  ; 마리오 현재 Y (화면 줄, 그림 위쪽)
	clc
	adc	#$0C
	sta	SprW
	lda	FireY,x                 ; 불 Y
	cmp	SprW                    ; 비교할 줄, 열
	bcc	CntFireNext
	lda	SprW
	clc
	adc	#$0A
	cmp	FireY,x
	bcc	CntFireNext
	lda	MarioX                  ; 마리오 현재 X
	sta	SprW
	dec	SprW
	ldy	#$03                    ; 3열을 차례로 비교한다
; 열이 마리오 근처인가
CntFireX:
	lda	FireX,x
	cmp	SprW                    ; 비교할 줄, 열
	beq	CntFireHit
	inc	SprW                    ; 다음 열
	dey
	bne	CntFireX
	jmp	CntFireNext

; 뛰어넘은 수에 더한다
CntFireHit:
	inc	HitCount                ; 하나 찾았다
	jmp	CntFireNext

; ----------------------------------------------------------------------
; 마리오 아래에 있는 파이의 수를 HitCount 에 센다
; ----------------------------------------------------------------------
CountPiesUnder:
	lda	#$00
	sta	Temp56
; 빈 자리가 아닌 파이를 하나씩 본다
CntPieLoop:
	ldx	Temp56                  ; 확인 중인 번호
	cpx	#$05
	beq	CntPieRts
	lda	PieX,x                  ; 파이 X, $FF = 빈 자리
	cmp	#$FF                    ; 빈 자리인가
	bne	CntPieY
; 다음 파이
CntPieNext:
	inc	Temp56
	jmp	CntPieLoop

CntPieRts:
	rts

; 마리오보다 조금 아래(약 12~24줄)에 있는가
CntPieY:
	lda	MarioY                  ; 마리오 현재 Y (화면 줄, 그림 위쪽)
	clc
	adc	#$0C
	sta	SprW
	lda	PieY,x                  ; 파이 Y
	cmp	SprW                    ; 비교할 줄, 열
	bcc	CntPieNext
	lda	SprW
	clc
	adc	#$0C
	cmp	PieY,x
	bcc	CntPieNext
	lda	MarioX                  ; 마리오 현재 X
	sta	SprW
	dec	SprW
	ldy	#$03                    ; 3열을 차례로 비교한다
; 열이 마리오 근처인가
CntPieX:
	lda	PieX,x
	cmp	SprW                    ; 비교할 줄, 열
	beq	CntPieHit
	inc	SprW                    ; 다음 열
	dey
	bne	CntPieX
	jmp	CntPieNext

; 뛰어넘은 수에 더한다
CntPieHit:
	inc	HitCount                ; 하나 찾았다
	jmp	CntPieNext

; ----------------------------------------------------------------------
; 점수 자리올림. 점수는 1바이트에 한 자리씩, 낮은 자리부터 저장된다
; ----------------------------------------------------------------------
FixScoreCarry:
	ldy	#$00
	lda	CurPlayer               ; 현재 플레이어 0/1
	asl	a
	asl	a
	asl	a                       ; 플레이어 번호 x 8 = 점수 배열 위치
	tax
; 한 자리가 10 이상이면 10 을 빼고 윗자리에 1 을 더한다
FixCarryLoop:
	lda	Score,x                 ; 점수 배열
	cmp	#$0A
	bcc	FixCarryNext
	sec
	sbc	#$0A
	sta	Score,x
	cpy	#$05
	beq	FixCarryRts
	inx
	inc	Score,x
	dex
; 다음 자리
FixCarryNext:
	inx
	iny
	cpy	#$06
	bne	FixCarryLoop
FixCarryRts:
	rts

; ----------------------------------------------------------------------
; 7000점을 넘으면 한 번 목숨을 하나 준다. 그다음 최고 점수와 점수를 갱신해 그린다
; ----------------------------------------------------------------------
ShowScore:
	lda	CurPlayer               ; 현재 플레이어 0/1
	asl	a
	asl	a
	asl	a                       ; 플레이어 번호 x 8 = 점수 배열 위치
	tay
	lda	Score+4,y               ; 만 점 이상이면
	bne	ShowScoreBonus
	lda	Score+3,y
	cmp	#$07                    ; 7000점 이상이면
	bcs	ShowScoreBonus
; 아직 7000점이 안 됐다
ShowScoreJmp:
	jmp	ShowScoreHi

; 이 플레이어에게 아직 주지 않았으면 목숨을 준다
ShowScoreBonus:
	ldx	CurPlayer
	lda	ExtraGiven,x            ; 7000점 보너스 목숨을 이미 줬으면 1
	bne	ShowScoreHi
	inc	ExtraGiven,x
	jsr	DrawLives               ; 목숨 아이콘(XOR)
	ldx	CurPlayer
	inc	Lives,x                 ; 목숨 +1
	jsr	DrawLives               ; 목숨 아이콘(XOR)
; 최고 점수를 갱신한다
ShowScoreHi:
	jsr	UpdateHiScore

; ----------------------------------------------------------------------
; 왼쪽 위에 점수 6자리를 높은 자리부터 쓴다
; ----------------------------------------------------------------------
DrawScore:
	lda	CurPlayer               ; 현재 플레이어 0/1
	asl	a
	asl	a
	asl	a                       ; 플레이어 번호 x 8 = 점수 배열 위치
	clc
	adc	#$05
	sta	Temp56
	lda	#$05
	sta	DigitCnt
	lda	#$00
	sta	DrawCol                 ; 열 0
; 한 자리씩
DrawScoreLoop:
	lda	#$00
	sta	DrawRow                 ; 줄 0
	ldx	Temp56
	lda	Score,x                 ; 점수 배열
	jsr	DrawGlyph               ; 글자 하나
	inc	DrawCol
	dec	Temp56
	dec	DigitCnt
	lda	DigitCnt
	cmp	#$FF
	bne	DrawScoreLoop
	rts

; ----------------------------------------------------------------------
; 아래쪽 가운데에 최고 점수를 쓴다
; ----------------------------------------------------------------------
DrawHiScore:
	lda	#$05
	sta	Temp56
	lda	#$12
	sta	DrawCol                 ; 열 18
; 한 자리씩
DrawHiScoreLoop:
	lda	#$B4
	sta	DrawRow                 ; 줄 180
	ldx	Temp56
	lda	HiScore,x               ; 최고 점수, 낮은 자리부터
	jsr	DrawGlyph               ; 글자 하나
	inc	DrawCol
	dec	Temp56
	lda	Temp56
	cmp	#$FF
	bne	DrawHiScoreLoop
	rts

; ----------------------------------------------------------------------
; 2인용이면 상대 점수를 오른쪽 아래에 쓰고, "HIGH:" 를 쓴다
; ----------------------------------------------------------------------
DrawOtherScore:
	lda	TwoPlayers              ; 2인용이면 1
	bne	DrawOther2P
	jmp	DrawHighText

; 상대 플레이어의 점수 6자리
DrawOther2P:
	lda	CurPlayer               ; 현재 플레이어 0/1
	eor	#$01                    ; 0 <-> 1
	asl	a
	asl	a
	asl	a
	clc
	adc	#$05
	sta	Temp56
	lda	#$05
	sta	DigitCnt
	lda	#$22
	sta	DrawCol                 ; 열 34
; 한 자리씩
DrawOtherLoop:
	lda	#$B4
	sta	DrawRow                 ; 줄 180
	ldx	Temp56
	lda	Score,x                 ; 점수 배열
	jsr	DrawGlyph               ; 글자 하나
	inc	DrawCol
	dec	Temp56
	dec	DigitCnt
	lda	DigitCnt
	cmp	#$FF
	bne	DrawOtherLoop
	lda	#$1A
	sta	DrawCol                 ; 열 26
	lda	#$B4
	sta	DrawRow                 ; 줄 180
	lda	#$06
	sta	SprW                    ; 너비 6바이트
	lda	#$07
	sta	SprH                    ; 높이 7줄
	lda	#<Spr_Player            ; 그림: "PLAYER"
	sta	PtrA
	lda	#>Spr_Player
	sta	PtrA+1
	jsr	DrawSprite              ; XOR 로 그린다(이미 있으면 지워진다)
	lda	#$B4
	sta	DrawRow                 ; 줄 180
	lda	#$20
	sta	DrawCol                 ; 열 32
	lda	CurPlayer
	eor	#$01                    ; 0 <-> 1
	clc
	adc	#$01
	jsr	DrawGlyph               ; 글자 하나
	inc	DrawCol
	lda	#$B4
	sta	DrawRow                 ; 줄 180
	lda	#$0F
	jsr	DrawGlyph               ; 글자 하나
; "HIGH:" 를 쓴다
DrawHighText:
	lda	#$0D
	sta	DrawCol                 ; 열 13
	lda	#$B4
	sta	DrawRow                 ; 줄 180
	lda	#$05
	sta	SprW                    ; 너비 5바이트
	lda	#$07
	sta	SprH                    ; 높이 7줄
	lda	#<Spr_High              ; 그림: "HIGH:"
	sta	PtrA
	lda	#>Spr_High
	sta	PtrA+1
	jsr	DrawSprite              ; XOR 로 그린다(이미 있으면 지워진다)
	rts

; ----------------------------------------------------------------------
; DrawGlyph 와 같지만 XOR 로 그린다(다시 그리면 지워진다)
; ----------------------------------------------------------------------
XorGlyph:
	asl	a
	asl	a
	asl	a
	clc
	adc	#<Font                  ; 그림: 글자: 0~9, m, L, =, U, P, 쌍점
	sta	PtrA
	lda	#>Font
	adc	#$00
	sta	PtrA+1
	ldx	#$08
; 한 줄에 1바이트씩 8줄
XorGlyphRow:
	ldy	DrawRow
	lda	HiresLo,y               ; 이 줄의 화면 주소
	clc
	adc	DrawCol
	sta	PtrB
	lda	HiresHi,y
	sta	PtrB+1
	ldy	#$00
	lda	(PtrA),y
	eor	(PtrB),y                ; 화면과 XOR
	sta	(PtrB),y
	inc	PtrA
	bne	XorGlyphNext
	inc	PtrA+1
; 다음 줄
XorGlyphNext:
	inc	DrawRow
	dex
	bne	XorGlyphRow
	rts

; ----------------------------------------------------------------------
; "x00" 점수 표시를 등록한다(동시에 2개까지). 입력: DrawCol, DrawRow, SprW = 백 단위 숫자
; ----------------------------------------------------------------------
AddPopup:
	ldx	#$00
; 빈 자리 찾기
AddPopupLoop:
	lda	PopupX,x                ; 점수 표시 위치
	bne	AddPopupNext
	lda	DrawCol
	cmp	#$FF
	bne	AddPopupClamp
	lda	#$00
	jmp	AddPopupSet

; 화면 오른쪽을 넘지 않도록 열을 $25 로 묶는다
AddPopupClamp:
	cmp	#$26
	bcc	AddPopupSet
	lda	#$25
; 위치와 표시 시간, 숫자를 저장한다
AddPopupSet:
	sta	PopupX,x
	lda	DrawRow
	sta	PopupY,x                ; 점수 표시 줄
	lda	#$14                    ; 표시 시간 20프레임
	sta	PopupTimer,x            ; 점수 표시 남은 시간
	lda	SprW
	sta	PopupValue,x            ; 백 단위 숫자(뒤 2바이트는 쓰지 않음)
	rts

; 다음 자리
AddPopupNext:
	inx
	cpx	#$02
	bne	AddPopupLoop
	rts

; ----------------------------------------------------------------------
; 점수 표시를 20프레임 동안 보여주고 소리를 낸다
; ----------------------------------------------------------------------
UpdatePopups:
	ldx	#$00
; 표시 중인 점수마다 시간을 1 줄인다
PopupLoop:
	lda	PopupTimer,x            ; 점수 표시 남은 시간
	beq	PopupNext
	dec	PopupTimer,x
	lda	PopupTimer,x
	cmp	#$13
	bne	PopupChkEnd
	stx	SaveX
	jsr	DrawPopup               ; 점수 표시 그리기(XOR)
	ldx	SaveX
	jmp	PopupSound

; 시간이 끝났으면 지운다
PopupChkEnd:
	cmp	#$00
	bne	PopupSound
	stx	SaveX
	jsr	DrawPopup               ; 점수 표시 그리기(XOR)
	ldx	SaveX
	lda	#$00
	sta	PopupX,x                ; 점수 표시 위치
; 4프레임마다 음을 바꿔 소리를 낸다
PopupSound:
	lda	PopupTimer,x
	and	#$03
	bne	PopupNext
	stx	SaveX
	lda	PopupTimer,x
	lsr	a
	lsr	a
	tax
	lda	PopupPitch,x            ; 점수 표시 소리
	sta	SndPitch
	lda	#$04
	sta	SndDur                  ; 길이
	jsr	PlayTone                ; 한 음 내기
	ldx	SaveX
; 다음 점수 표시
PopupNext:
	inx
	cpx	#$02
	bne	PopupLoop
	rts

; ----------------------------------------------------------------------
; 숫자 하나와 "00" 을 XOR 로 그린다
; ----------------------------------------------------------------------
DrawPopup:
	lda	PopupY,x                ; 점수 표시 줄
	sta	DrawRow
	lda	PopupX,x                ; 점수 표시 위치
	sta	DrawCol
	lda	PopupValue,x            ; 백 단위 숫자(뒤 2바이트는 쓰지 않음)
	jsr	XorGlyph                ; 글자 하나(XOR)
	ldx	SaveX
	inc	DrawCol
	lda	PopupY,x
	sta	DrawRow
	lda	#$00
	jsr	XorGlyph                ; 글자 하나(XOR)
; 마지막 0
DrawPopup2:
	ldx	SaveX
	inc	DrawCol
	lda	PopupY,x
	sta	DrawRow
	lda	#$00
	jsr	XorGlyph                ; 글자 하나(XOR)
	rts

; ----------------------------------------------------------------------
; 45프레임마다 보너스 100 감소. 0이 되면 마리오가 죽는다
; ----------------------------------------------------------------------
BonusTick:
	inc	BonusTickCnt            ; 보너스 감소까지의 프레임 수
	lda	BonusTickCnt
	cmp	#$2D                    ; 45프레임마다
	beq	BonusDec
	rts

; 100 단위를 1 줄인다
BonusDec:
	lda	#$00
	sta	BonusTickCnt
	lda	BonusLo                 ; 보너스 100 자리
	beq	BonusBorrow
	dec	BonusLo
	jmp	BonusShow

; 100 단위가 0 이면 1000 단위에서 빌린다
BonusBorrow:
	lda	BonusHi                 ; 보너스 1000 자리
	beq	BonusOut
	lda	#$09
	sta	BonusLo
	dec	BonusHi
; 새 값을 그린다
BonusShow:
	jmp	DrawBonus

; 보너스가 다 떨어졌다
BonusOut:
	pla                         ; 부른 쪽(MainLoop)으로 돌아가지 않는다
	pla
	jmp	MarioDies               ; 죽음 처리로

; ----------------------------------------------------------------------
; "nn00" 네 자리를 쓴다. 1000 단위가 0 이면 경고음을 낸다
; ----------------------------------------------------------------------
DrawBonus:
	lda	#$22
	sta	DrawCol                 ; 열 34
	lda	#$0D
	sta	DrawRow                 ; 줄 13
	lda	BonusHi                 ; 보너스 1000 자리
	jsr	DrawGlyph               ; 글자 하나
	inc	DrawCol
	lda	#$0D
	sta	DrawRow                 ; 줄 13
	lda	BonusLo                 ; 보너스 100 자리
	jsr	DrawGlyph               ; 글자 하나
	inc	DrawCol
	lda	#$0D
	sta	DrawRow                 ; 줄 13
	lda	#$00
	jsr	DrawGlyph               ; 글자 하나
	inc	DrawCol
	lda	#$0D
	sta	DrawRow                 ; 줄 13
	lda	#$00
	jsr	DrawGlyph               ; 글자 하나
	lda	BonusHi
	bne	DrawBonusRts
	lda	#$06
	sta	SndDur                  ; 길이
	lda	#$50
	sta	SndPitch                ; 음높이
	jsr	PlayTone                ; 한 음 내기
	inc	UnusedB9
DrawBonusRts:
	rts

; ----------------------------------------------------------------------
; 죽음 연출: 4방향으로 3바퀴 돌고 누운 뒤 목숨을 줄인다. 무적 치트가 켜져 있으면 그냥 돌아간다
; ----------------------------------------------------------------------
MarioDies:
	lda	Invincible              ; 무적이면 죽지 않는다
	beq	DieErase
	jmp	MainLoop                ; 다음 프레임으로

; 지금 그림을 지운다
DieErase:
	lda	MarioH                  ; 마리오 그림 높이(16 또는 20)
	sta	SprH
	lda	MarioW                  ; 마리오 그림 너비(3 또는 4)
	sta	SprW
	lda	MarioX                  ; 마리오 현재 X
	sta	DrawCol
	lda	MarioY                  ; 마리오 현재 Y (화면 줄, 그림 위쪽)
	sta	DrawRow
	lda	MarioImg                ; 지금 화면에 그려진 마리오 그림 주소
	sta	PtrA
	lda	MarioImg+1
	sta	PtrA+1
	jsr	DrawSprite              ; XOR 로 그린다(이미 있으면 지워진다)
	lda	HasHammer               ; 망치를 들었으면 1. 불덩이 루틴도 그림 색 선택에 쓴다
	beq	DieSpinInit
	lda	MarioY
	clc
	adc	#$04
	sta	MarioY
; 회전 횟수를 준비한다
DieSpinInit:
	lda	#$00
	sta	TileColor
	sta	Temp56
	sta	LoopCnt
; 그림을 그리고, 소리를 내고, 지운다
DieSpinLoop:
	jsr	DrawDeathFrame          ; 죽는 그림(XOR)
	ldx	#$00
	ldy	#$0A
; 짧은 대기
DieSpinWait:
	dex
	bne	DieSpinWait
	dey
	bne	DieSpinWait
	ldx	LoopCnt
	lda	DeathPitch,x            ; 죽을 때 도는 소리
	sta	SndPitch
	lda	#$14
	sta	SndDur                  ; 길이
	jsr	PlayTone                ; 한 음 내기
	inc	LoopCnt
	jsr	DrawDeathFrame          ; 죽는 그림(XOR)
	inc	TileColor
	lda	TileColor
	cmp	#$04
	bne	DieSpinLoop
	lda	#$00
	sta	TileColor
	inc	Temp56
	lda	Temp56
	cmp	#$03
	bne	DieSpinLoop
	lda	#$04
	sta	TileColor
	jsr	DrawDeathFrame          ; 죽는 그림(XOR)
	lda	#$00
	sta	LoopCnt
; 누운 그림을 그린 뒤 마지막 소리 4음
DieEndSound:
	ldx	LoopCnt
	lda	DeathEndPitch,x         ; 죽은 뒤 마지막 소리 4음의 음높이
	sta	SndPitch
	lda	DeathEndDur,x           ; 죽은 뒤 마지막 소리 4음의 길이
	sta	SndDur
	jsr	PlayTone                ; 한 음 내기
	inc	LoopCnt
	lda	LoopCnt
	cmp	#$04
	bne	DieEndSound
	jsr	DelayLongest            ; 충돌 뒤 잠시 쉰다
	ldx	CurPlayer               ; 현재 플레이어 0/1
.if INFINITE_LIVES
	nop				; 테스트용: 목숨을 줄이지 않는다
	nop
	nop
.else
	dec	Lives,x                 ; 목숨 -1
.endif
	lda	#$00
	sta	LoopCnt

; ----------------------------------------------------------------------
; 다음 차례 결정. 목숨이 음수가 되면 GAME OVER
; ----------------------------------------------------------------------
NextPlayer:
	ldx	CurPlayer               ; 현재 플레이어 0/1
	lda	Lives,x                 ; 남은 목숨
	cmp	#$FE                    ; 이미 끝난 플레이어
	beq	NextPlayerOut
	inc	ShowPlayer              ; "PLAYER n" 을 보여줘야 하면 0 이 아님
	cmp	#$FF                    ; 목숨이 음수가 되면 GAME OVER
	bne	NextPlayerSwap
	dec	Lives,x
	lda	#$5A
	jsr	ShowGameOver            ; GAME OVER 표시
; 1인용이면 바로 끝난다
NextPlayer1P:
	lda	TwoPlayers              ; 2인용이면 1
	beq	AllOver
; 이미 끝난 플레이어의 수를 센다
NextPlayerOut:
	inc	LoopCnt
; 2인용이면 상대 차례로 바꾼다
NextPlayerSwap:
	lda	LoopCnt
	cmp	#$02
	beq	AllOver
	lda	TwoPlayers
	beq	NextPlayerChk
	lda	CurPlayer
	eor	#$01                    ; 0 <-> 1
	sta	CurPlayer
; 바뀐 플레이어에게 목숨이 남았는지 본다
NextPlayerChk:
	ldx	CurPlayer
	lda	Lives,x
	cmp	#$FE
	bcc	RetryStage
	jmp	NextPlayer

; 모두 끝났다. 타이틀로
AllOver:
	jmp	GoTitle                 ; 타이틀로

; 스테이지를 다시 시작한다
RetryStage:
	jmp	StartStage              ; 스테이지 시작으로

; ----------------------------------------------------------------------
; 죽는 그림 TileColor 번을 그린다. 홀수 열에서는 한 칸 옮겨 색을 맞춘다
; ----------------------------------------------------------------------
DrawDeathFrame:
	ldx	TileColor
	lda	DeathOfs,x              ; 죽는 그림 순서: 앞, 오른쪽, 뒤집힘, 왼쪽, 누움
	clc
	adc	#<Spr_Death             ; 그림: 죽는 마리오: 앞, 뒤집힘, 왼쪽, 오른쪽, 누움
	sta	PtrA
	lda	#$00
	adc	#>Spr_Death
	sta	PtrA+1
	lda	#$10
	sta	SprH                    ; 높이 16줄
	lda	#$03
	sta	SprW                    ; 너비 3바이트
	lda	MarioY                  ; 마리오 현재 Y (화면 줄, 그림 위쪽)
	sta	DrawRow
	lda	MarioX                  ; 마리오 현재 X
	sta	DrawCol
	and	#$01
	beq	DrawDeathGo
	inc	DrawCol
; 그리기
DrawDeathGo:
	jsr	DrawSprite              ; XOR 로 그린다(이미 있으면 지워진다)
	rts
