; ==========================================================================
; 스테이지 읽기, HOW HIGH 화면, 글자 출력
; ==========================================================================
; 스테이지 데이터를 읽고 HOW HIGH 화면을 그린다. DrawGlyph 는 숫자와 글자를 그리는 공용 루틴이다.

; ----------------------------------------------------------------------
; 스테이지 배경 8KB 를 $2000 에, 스프라이트 4KB 를 $A700 에 읽는다. 섹터 번호는 15에서 0으로 내려간다
; ----------------------------------------------------------------------
LoadStage:
	lda	#$01
	sta	IOB+12                  ; IOB 명령: 1 = 읽기
	sta	IOB+2                   ; 드라이브 1
	sta	IOB                     ; IOB 표 종류 1
	lda	#$00
	sta	IOB+3
	sta	TileColor
	ldx	Stage                   ; 스테이지 종류: 0 통, 1 리벳, 2 엘리베이터, 3 컨베이어
	lda	StageBgTrack,x          ; 배경 그림의 트랙
	sta	IOB+4
	lda	#$0F
	sta	IOB+5                   ; 섹터 15 부터 거꾸로
	lda	#$00
	sta	IOB+8                   ; 버퍼 하위
	lda	#>HIRES1
	sta	IOB+9                   ; 버퍼 상위
; 배경 32섹터
LoadBgLoop:
	lda	#>IOB
	ldy	#<IOB
	jsr	RWTS                    ; 한 섹터 읽기
	inc	IOB+9
	dec	IOB+5
	lda	IOB+5
	cmp	#$FF
	bne	LoadBgNext
	lda	#$0F
	sta	IOB+5
	dec	IOB+4
; 다음 섹터. 0 다음은 앞 트랙의 15
LoadBgNext:
	inc	TileColor
	lda	TileColor
	cmp	#$20
	bne	LoadBgLoop
	lda	#$01
	sta	IOB+12
	sta	IOB+2
	sta	IOB
	lda	#$00
	sta	IOB+3
	ldx	Stage
	lda	StageSprTrack,x         ; 스프라이트가 있는 트랙
	sta	IOB+4
	lda	#$0F
	sta	IOB+5
	lda	#$00
	sta	IOB+8
	lda	#>OVERLAY
	sta	IOB+9
; 스프라이트 16섹터(한 트랙)
LoadSprLoop:
	lda	#>IOB
	ldy	#<IOB
	jsr	RWTS                    ; 한 섹터 읽기
	inc	IOB+9
	dec	IOB+5
	lda	IOB+5
	cmp	#$FF
	bne	LoadSprLoop
	rts

; ----------------------------------------------------------------------
; DrawRow/DrawCol 위치에서 SprW x SprH 를 0으로 지운다
; ----------------------------------------------------------------------
ClearBox:
	ldy	DrawRow
	lda	HiresLo,y               ; 이 줄의 화면 주소
	clc
	adc	DrawCol
	sta	PtrA
	lda	HiresHi,y
	sta	PtrA+1
	lda	SprW
	sta	ColCnt
	ldy	#$00
; 한 줄을 0 으로
ClearBoxByte:
	lda	#$00
	sta	(PtrA),y
	iny
	dec	ColCnt
	bne	ClearBoxByte
	inc	DrawRow
	dec	SprH
	bne	ClearBox
	rts

; ----------------------------------------------------------------------
; "HOW HIGH CAN YOU GET?" 화면. 콩을 HowHighNo + 1 마리 쌓고 25m 단위로 높이를 쓴다
; ----------------------------------------------------------------------
HowHighScreen:
	ldx	#>HIRES1
	stx	PtrA+1
	ldy	#$00
	sty	PtrA
; 화면 전체를 지운다
HowHighClear:
	lda	#$00
	sta	(PtrA),y
	iny
	bne	HowHighClear
	inc	PtrA+1
	dex
	bne	HowHighClear
	lda	#$00
	sta	TileColor
; 아래에서부터 콩을 쌓는다
HowHighKong:
	lda	#<Spr_KongFront         ; 그림: 정면 콩
	sta	PtrA
	lda	#>Spr_KongFront
	sta	PtrA+1
	lda	#$06
	sta	SprW                    ; 너비 6바이트
	lda	#$20
	sta	SprH                    ; 높이 32줄
	lda	#$1B
	sta	DrawCol                 ; 열 27
	ldx	TileColor
	lda	HowHighY,x              ; 쌓은 콩의 줄(아래에서부터)
	sta	DrawRow
	jsr	DrawSprite              ; XOR 로 그린다(이미 있으면 지워진다)
	lda	TileColor
	ldx	CurPlayer               ; 현재 플레이어 0/1
	cmp	HowHighNo,x             ; 이번 레벨에서 몇 번째 스테이지인지
	beq	HowHighDigits
; 다음 콩
HowHighKongNext:
	inc	TileColor
	jmp	HowHighKong

; 높이 숫자를 쓴다
HowHighDigits:
	lda	#$00
	sta	TileColor
; 100 자리는 0 이면 쓰지 않는다
HowHighDigitLoop:
	ldx	TileColor
	lda	HowHighY,x
	clc
	adc	#$18
	sta	DrawRow
	sta	Temp56
	lda	#$16
	sta	DrawCol                 ; 열 22
	lda	HowHigh100,x            ; 25, 50, 75, 100, 125, 150 m 의 100 자리
	beq	HowHighTens
	jsr	DrawGlyph               ; 글자 하나
; 10 자리, 1 자리, 그리고 m
HowHighTens:
	inc	DrawCol
	ldx	TileColor
	lda	Temp56
	sta	DrawRow
	lda	HowHigh10,x             ; 높이의 10 자리
	jsr	DrawGlyph               ; 글자 하나
	inc	DrawCol
	ldx	TileColor
	lda	Temp56
	sta	DrawRow
	lda	HowHigh1,x              ; 높이의 1 자리
	jsr	DrawGlyph               ; 글자 하나
	inc	DrawCol
	lda	Temp56
	sta	DrawRow
	lda	#$0A
	jsr	DrawGlyph               ; 글자 하나
	lda	TileColor
	ldx	CurPlayer
	cmp	HowHighNo,x
	beq	HowHighText
	inc	TileColor
	jmp	HowHighDigitLoop

; "HOW HIGH CAN YOU GET?" 을 네 조각으로 그린다
HowHighText:
	lda	#<Spr_HowHigh1          ; 그림: "HOW HI"
	sta	PtrA
	lda	#>Spr_HowHigh2
	sta	PtrA+1
	lda	#$B8
	sta	DrawRow                 ; 줄 184
	lda	#$00
	sta	DrawCol                 ; 열 0
	lda	#$06
	sta	SprW                    ; 너비 6바이트
	lda	#$07
	sta	SprH                    ; 높이 7줄
	jsr	DrawSprite              ; XOR 로 그린다(이미 있으면 지워진다)
	lda	#<Spr_HowHigh2          ; 그림: "GH CAN"
	sta	PtrA
	lda	#>Spr_HowHigh3
	sta	PtrA+1
	lda	#$B8
	sta	DrawRow                 ; 줄 184
	lda	#$06
	sta	DrawCol                 ; 열 6
	lda	#$07
	sta	SprH                    ; 높이 7줄
	jsr	DrawSprite              ; XOR 로 그린다(이미 있으면 지워진다)
	lda	#<Spr_HowHigh3          ; 그림: " YOU G"
	sta	PtrA
	lda	#>Spr_HowHigh4
	sta	PtrA+1
	lda	#$B8
	sta	DrawRow                 ; 줄 184
	lda	#$0C
	sta	DrawCol                 ; 열 12
	lda	#$07
	sta	SprH                    ; 높이 7줄
	jsr	DrawSprite              ; XOR 로 그린다(이미 있으면 지워진다)
	lda	#<Spr_HowHigh4          ; 그림: "ET?"
	sta	PtrA
	lda	#>Spr_HowHigh4
	sta	PtrA+1
	lda	#$B8
	sta	DrawRow                 ; 줄 184
	lda	#$03
	sta	SprW                    ; 너비 3바이트
	lda	#$07
	sta	SprH                    ; 높이 7줄
	lda	#$12
	sta	DrawCol                 ; 열 18
	jsr	DrawSprite              ; XOR 로 그린다(이미 있으면 지워진다)
	jsr	DrawScore
	jsr	DrawPlayerUp
	lda	WalkSndTick+2
	cmp	#>SPKR                  ; 소리가 꺼져 있으면 건너뛴다
	bne	HowHighWait
	lda	#$00
	sta	TmpA9
; 한 음과 짧은 쉼표를 번갈아 낸다
HowHighMusic:
	ldx	TmpA9
	lda	HowHighPitch,x          ; HOW HIGH 화면 음악(1 = 쉼표)
	sta	SndPitch
	lda	HowHighDur,x            ; HOW HIGH 화면 음악의 길이
	sta	SndDur
	jsr	PlayTone                ; 한 음 내기
	lda	#$01
	sta	SndPitch                ; 쉼표
	lda	#$04
	sta	SndDur                  ; 길이
	jsr	PlayRest                ; 한 음만큼 쉰다
	inc	TmpA9
	lda	TmpA9
	cmp	#$0D
	bne	HowHighMusic
; 음악이 끝난 뒤 잠시 쉰다
HowHighWait:
	lda	#$05
	sta	SaveX
; 다섯 번 쉰다
HowHighWaitLp:
	jsr	DelayLongest            ; 긴 대기
	dec	SaveX
	bne	HowHighWaitLp
	rts

; ----------------------------------------------------------------------
; 글자 A(0~15)를 DrawRow/DrawCol 에 덮어쓴다. 0~9 숫자, 10 m, 11 L, 12 =, 13 U, 14 P, 15 :
; ----------------------------------------------------------------------
DrawGlyph:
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
DrawGlyphRow:
	ldy	DrawRow
	lda	HiresLo,y               ; 이 줄의 화면 주소
	clc
	adc	DrawCol
	sta	PtrB
	lda	HiresHi,y
	sta	PtrB+1
	ldy	#$00
	lda	(PtrA),y
	sta	(PtrB),y
	inc	PtrA
	bne	DrawGlyphNext
	inc	PtrA+1
; 다음 줄
DrawGlyphNext:
	inc	DrawRow
	dex
	bne	DrawGlyphRow
	rts
