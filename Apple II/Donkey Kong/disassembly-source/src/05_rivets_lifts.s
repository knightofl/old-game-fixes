; ==========================================================================
; 리벳, 엘리베이터, 공용 스프라이트 그리기
; ==========================================================================
; 리벳 처리, 엘리베이터 이동, 그리고 모든 곳에서 쓰는 DrawSprite 와 SetRowPtr 이 있다.

; ----------------------------------------------------------------------
; 마리오가 리벳이 있는 층에 서 있으면 RivetRow = 층 번호(0~3), 아니면 $FF
; ----------------------------------------------------------------------
FindRivetRow:
	lda	Stage                   ; 스테이지 종류: 0 통, 1 리벳, 2 엘리베이터, 3 컨베이어
	cmp	#$01                    ; 리벳 스테이지인가
	bne	FindRivetRts
	ldx	#$00
	lda	MarioY                  ; 마리오 현재 Y (화면 줄, 그림 위쪽)
	sta	SprW
	lda	HasHammer               ; 망치를 들었으면 1. 불덩이 루틴도 그림 색 선택에 쓴다
	beq	FindRivetLoop
	lda	MarioY
	clc
	adc	#$04                    ; 망치를 들면 그림이 4줄 높다
	sta	SprW
; 리벳 층 4개와 마리오의 줄을 비교한다(1줄 차이까지 허용)
FindRivetLoop:
	lda	RivetFloorY,x           ; 리벳이 있는 층에 섰을 때의 MarioY
	cmp	SprW
	beq	FindRivetHit
	sec
	sbc	#$01
	cmp	SprW
	beq	FindRivetHit
	inx
	cpx	#$04
	bne	FindRivetLoop
	lda	#$FF
	sta	RivetRow                ; 리벳 층 아님
FindRivetRts:
	rts

; 이 층에 서 있다
FindRivetHit:
	stx	RivetRow
	rts

; ----------------------------------------------------------------------
; 리벳 위를 지나가면 표시해 두고, 완전히 벗어난 뒤에 리벳을 없앤다(열 7~8, $1D~$1E)
; ----------------------------------------------------------------------
CheckRivets:
	lda	RivetRow                ; 서 있는 리벳 층 0~3, $FF = 없음
	cmp	#$FF
	beq	CheckRivetsLeave
	lda	MarioX                  ; 마리오 현재 X
	cmp	#$1D
	beq	RivetTouchRight
	cmp	#$07
	beq	RivetTouch
	cmp	#$08
	beq	RivetRts
	cmp	#$1E
	beq	RivetRts
; 리벳 열이 아니다
CheckRivetsLeave:
	jmp	RivetFlush

; 왼쪽 리벳 열에 닿았다
RivetTouch:
	ldx	RivetRow
; 아직 남아 있는 리벳이면 밟았다고 표시한다
RivetMark:
	lda	RivetGone,x             ; $FF = 이미 없앤 리벳
	bne	RivetRts
	lda	RivetTouched,x          ; 밟고 있는 리벳
	bne	RivetRts
	lda	#$01
	sta	RivetTouched,x
RivetRts:
	rts

; 리벳을 지우고 100점을 준다. RivetsGone 이 8이 되면 스테이지 클리어
RemoveRivet:
	lda	RivetY,x                ; 리벳 8개의 줄
	sta	DrawRow
	lda	RivetX,x                ; 왼쪽 리벳 4개, 오른쪽 리벳 4개
	sta	DrawCol
	lda	#$02
	sta	SprW                    ; 너비 2바이트
	lda	#$06
	sta	SprH                    ; 높이 6줄
	lda	#<Spr_Rivet             ; 그림: 리벳
	sta	PtrA
	lda	#>Spr_Rivet
	sta	PtrA+1
	stx	SaveX
	jsr	DrawSprite              ; XOR 로 그린다(이미 있으면 지워진다)
	ldx	SaveX
	lda	RivetY,x
	clc
	adc	#$07
	sta	DrawRow
	lda	RivetX,x
	sta	DrawCol
	lda	#$01
	sta	SprW
	jsr	AddPopup                ; 점수 표시 등록
	lda	CurPlayer               ; 현재 플레이어 0/1
	asl	a
	asl	a
	asl	a                       ; 플레이어 번호 x 8 = 점수 배열 위치
	tax
	inc	Score+2,x               ; 리벳 100점
	jsr	FixScoreCarry           ; 자리올림
	jsr	ShowScore               ; 점수 다시 그리기
	inc	RivetsGone              ; 없앤 리벳 수
	rts

; 오른쪽 리벳은 번호가 4~7 이다
RivetTouchRight:
	lda	RivetRow
	clc
	adc	#$04
	tax
	jmp	RivetMark

; 리벳 자리를 벗어났다. 밟아 둔 리벳을 없앤다
RivetFlush:
	ldx	#$00
	lda	Stage                   ; 스테이지 종류: 0 통, 1 리벳, 2 엘리베이터, 3 컨베이어
	cmp	#$01                    ; 리벳 스테이지인가
	bne	RivetFlushRts
; 밟은 표시가 있는 리벳을 찾는다
RivetFlushLoop:
	lda	RivetTouched,x
	beq	RivetFlushNext
	lda	#$00
	sta	RivetTouched,x
	lda	#$FF
	sta	RivetGone,x
	jmp	RemoveRivet

; 다음 리벳
RivetFlushNext:
	inx
	cpx	#$08
	bne	RivetFlushLoop
RivetFlushRts:
	rts

; ----------------------------------------------------------------------
; 엘리베이터 6개를 2프레임에 1줄씩 이동(0~2 위로, 3~5 아래로)
; ----------------------------------------------------------------------
UpdateLifts:
	inc	LiftTick                ; 엘리베이터 속도 조절
	lda	LiftTick
	cmp	#$02
	beq	LiftMove
	rts

; 새 위치를 계산한다
LiftMove:
	ldx	#$00
	stx	LiftTick
; 올라가는 발판 3개
LiftUpLoop:
	dec	LiftNewY,x              ; 엘리베이터 새 Y
	lda	LiftNewY,x
	cmp	#$37                    ; 화면 위로 나가면 아래에서 다시 나온다
	bne	LiftUpNext
	lda	#$A0
	sta	LiftNewY,x
; 다음 발판
LiftUpNext:
	inx
	cpx	#$03
	bne	LiftUpLoop
; 내려가는 발판 3개
LiftDownLoop:
	inc	LiftNewY,x
	lda	LiftNewY,x
	cmp	#$A0
	bne	LiftDownNext
	lda	#$37
	sta	LiftNewY,x
; 다음 발판
LiftDownNext:
	inx
	cpx	#$06
	bne	LiftDownLoop
	lda	#$00
	sta	SprW
; 발판 6개를 옛 자리에서 지우고 새 자리에 그린다
DrawLiftMove:
	ldx	SprW
	lda	LiftY,x                 ; 엘리베이터 현재 Y
	sta	DrawRow
	lda	LiftNewY,x
	sta	DrawRow2
	lda	#<Spr_Lift              ; 그림: 엘리베이터 발판
	sta	PtrOld
	lda	#>Spr_Lift
	sta	PtrOld+1
	lda	#$05
	sta	SprH                    ; 높이 5줄
; 한 줄: 옛 줄과 새 줄의 화면 주소
DrawLiftRow:
	ldy	DrawRow
	lda	HiresLo,y               ; 이 줄의 화면 주소
	ldx	SprW
	clc
	adc	LiftX,x                 ; 엘리베이터 발판 6개의 열(앞 3개 올라감, 뒤 3개 내려감)
	sta	PtrB
	lda	HiresHi,y
	sta	PtrB+1
	ldy	DrawRow2
	lda	HiresLo,y               ; 이 줄의 화면 주소
	clc
	adc	LiftX,x
	sta	PtrA
	lda	HiresHi,y
	sta	PtrA+1
	ldx	#$00
	ldy	#$00
	lda	#$03
	sta	ColCnt
; 한 바이트: 옛 발판을 지우고 새 발판을 그린다
DrawLiftByte:
	lda	(PtrOld,x)
	eor	(PtrB),y                ; 화면과 XOR
	sta	(PtrB),y
	lda	(PtrOld,x)
	eor	(PtrA),y
	sta	(PtrA),y
	inc	PtrOld
	bne	DrawLiftNext
	inc	PtrOld+1
; 다음 바이트, 다음 줄
DrawLiftNext:
	iny
	dec	ColCnt
	bne	DrawLiftByte
	inc	DrawRow
	inc	DrawRow2
	dec	SprH
	bne	DrawLiftRow
	inc	SprW
	lda	SprW
	cmp	#$06
	bne	DrawLiftMove
	ldx	#$00
; 새 위치를 현재 위치로 확정한다
LiftCommit:
	lda	LiftNewY,x              ; 엘리베이터 새 Y
	sta	LiftY,x                 ; 엘리베이터 현재 Y
	inx
	cpx	#$06
	bne	LiftCommit
	rts

; ----------------------------------------------------------------------
; 공용 스프라이트 XOR 그리기. 두 번 그리면 지워진다.
; 입력: PtrA = 그림, DrawRow = 위쪽 줄, DrawCol = 바이트 열, SprH = 높이, SprW = 너비(바이트)
; 출력: DrawRow 는 아래로 이동, SprH = 0, PtrA 는 그림 끝을 가리킨다
; ----------------------------------------------------------------------
DrawSprite:
	ldx	#$00
; 한 줄 그리기
DrawSpriteRow:
	ldy	DrawRow
	jsr	SetRowPtr               ; PtrB = 화면 주소
; 한 바이트를 화면에 XOR
DrawSpriteByte:
	lda	(PtrA,x)                ; 화면에 XOR
	eor	(PtrB),y                ; 화면과 XOR
	sta	(PtrB),y
	inc	PtrA
	bne	DrawSpriteNext
	inc	PtrA+1
; 다음 바이트, 다음 줄
DrawSpriteNext:
	iny
	dec	ColCnt
	bne	DrawSpriteByte
	inc	DrawRow
	dec	SprH
	bne	DrawSpriteRow
	rts

; ----------------------------------------------------------------------
; PtrB = 화면 주소(줄 Y, 열 DrawCol), ColCnt = SprW, Y = 0
; ----------------------------------------------------------------------
SetRowPtr:
	lda	HiresLo,y               ; 이 줄의 화면 주소
	clc
	adc	DrawCol
	sta	PtrB
	lda	HiresHi,y
	sta	PtrB+1
	lda	SprW
	sta	ColCnt
	ldy	#$00
	rts
