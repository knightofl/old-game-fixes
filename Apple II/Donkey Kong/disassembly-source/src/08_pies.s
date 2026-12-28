; ==========================================================================
; 컨베이어 위의 시멘트 통(파이) (스테이지 3)
; ==========================================================================
; 컨베이어 벨트를 타고 움직이는 시멘트 통이다. 벨트 방향이 바뀌면 함께 방향을 바꾸고,
; 화면 끝이나 가운데 기름통에 닿으면 사라진다.

; 만들지 않고 타이머로
PieSpawnSkipJmp:
	jmp	PieTimer

; ----------------------------------------------------------------------
; 파이 생성과 이동. 출발 위치 4곳 중 벨트 방향에 맞는 곳을 난수로 고른다.
; ----------------------------------------------------------------------
UpdatePies:
	lda	#$00
	sta	PieIdx                  ; 처리 중인 파이 번호
	ldx	CurPlayer               ; 현재 플레이어 0/1
	lda	Level,x                 ; 현재 플레이어의 레벨
	tax
	lda	PieSpawnTimer           ; 파이 생성 간격(스프링 그림 전환에도 사용)
	cmp	PieRate,x               ; 레벨별 파이 간격
	bcc	PieSpawnSkipJmp
	lda	PieCount                ; 화면에 있는 파이 수
	cmp	#$05
	beq	PieSpawnSkipJmp
; 빈 자리를 찾는다
PieFindSlotInit:
	lda	#$00
	sta	PieSpawnTimer           ; 생성 타이머 초기화
	ldx	#$00
; 빈 자리 찾기
PieFindSlot:
	lda	PieX,x                  ; 파이 X, $FF = 빈 자리
	cmp	#$FF                    ; 빈 자리인가
	beq	PieSpawn
	inx
	cpx	#$05
	bne	PieFindSlot
	jmp	PieTimer

; 난수로 출발 위치 4곳 중 하나를 고른다
PieSpawn:
	lda	FrameCnt                ; 프레임 카운터(난수에도 섞는다)
	clc
	adc	RndSeed                 ; 난수 씨앗(더하기만 하는 간단한 난수)
	clc
	adc	#$17
	sta	RndSeed                 ; 난수 갱신
	sta	SprW
	and	#$01
	bne	PieSpawnLower
	lda	SprW
	lsr	a
	and	#$01
	tay
	jmp	PieSpawnCheck

; 아래쪽 벨트의 출발 위치(2, 3번)
PieSpawnLower:
	lda	SprW
	lsr	a
	and	#$01
	clc
	adc	#$02
	tay
; 고른 위치가 지금 벨트 방향과 맞는지 확인한다
PieSpawnCheck:
	lda	PieGate,y               ; 벨트 방향과 맞는 출발점만 고르기 위한 값
	cpy	#$02
	bcc	PieSpawnGate
	eor	BeltReverse             ; 위아래 벨트 방향: 0 왼쪽, 1 오른쪽
; 0 이 아니면 만들고, 0 이면 다음 위치를 본다
PieSpawnGate:
	cmp	#$00
	bne	PieSpawnInit
	iny
	cpy	#$04
	bne	PieSpawnCheck
	ldy	#$00
	jmp	PieSpawnCheck

; 새 파이를 초기화한다
PieSpawnInit:
	lda	PieStartY,y             ; 파이 출발 줄
	sta	PieY,x                  ; 파이 Y
	sta	DrawRow
	lda	PieStartX,y             ; 파이 출발 열
	sta	PieX,x
	sta	DrawCol
	lda	#$08
	sta	SprH                    ; 높이 8줄
	lda	#$04
	sta	SprW                    ; 너비 4바이트
	lda	#<Ovl_Pie               ; 그림: 파이
	sta	PtrA
	lda	#>Ovl_Pie
	sta	PtrA+1
	lda	#$00
	sta	PieShift,x              ; 파이 위상
	lda	PieStartDir,y           ; 파이 출발 방향(출발 위치별)
	cpy	#$02
	bcc	PieSpawnDraw
	eor	BeltReverse             ; 위아래 벨트 방향: 0 왼쪽, 1 오른쪽
; 방향을 정하고 그린다
PieSpawnDraw:
	sta	PieDir,x                ; 파이 방향: 0 왼쪽, 1 오른쪽
	jsr	DrawSprite              ; XOR 로 그린다(이미 있으면 지워진다)
	inc	PieCount                ; 화면에 있는 파이 수
; 생성 타이머를 올리고 이동으로
PieTimer:
	inc	PieSpawnTimer           ; 파이 생성 간격(스프링 그림 전환에도 사용)
	jmp	PieLoop

; 이 자리는 그리지 않는다
PieSkip:
	jmp	NextPie

; 파이 이동 그리기: PtrOld = 옛 그림, PtrNew = 새 그림
DrawPieMove:
	ldx	PieIdx                  ; 처리 중인 파이 번호
	lda	PieShift,x              ; 파이 위상
	cmp	#$FF
	beq	PieSkip
	tax
	lda	Ofs32,x                 ; 위상별 그림 오프셋
	sta	PtrOld
	lda	#>Ovl_Pie
	sta	PtrOld+1
	sta	PtrNew+1
	ldx	PieNewShift             ; 파이 새 위상
	lda	Ofs32,x                 ; 위상별 그림 오프셋
	sta	PtrNew
	lda	#$08
	sta	SprH                    ; 높이 8줄
	ldx	PieIdx
	lda	PieY,x                  ; 파이 Y
	sta	DrawRow
; 한 줄: 옛 위치와 새 위치의 화면 주소를 구한다
DrawPieRow:
	ldy	DrawRow
	lda	HiresLo,y               ; 이 줄의 화면 주소
	clc
	ldx	PieIdx
	adc	PieX,x                  ; 파이 X, $FF = 빈 자리
	sta	PtrB
	lda	HiresHi,y
	sta	PtrB+1
	sta	PtrA+1
	lda	HiresLo,y               ; 이 줄의 화면 주소
	clc
	adc	PieNewX                 ; 파이 새 X
	sta	PtrA
	ldx	#$00
	ldy	#$00
	lda	#$04
	sta	ColCnt
; 한 바이트: 옛 그림을 지우고 새 그림을 그린다
DrawPieByte:
	lda	(PtrOld,x)
	eor	(PtrB),y                ; 화면과 XOR
	sta	(PtrB),y
	lda	(PtrNew,x)
	eor	(PtrA),y
	sta	(PtrA),y
	inc	PtrOld
	bne	DrawPieInc
	inc	PtrOld+1
; 새 그림 주소의 상위 바이트 올림
DrawPieInc:
	inc	PtrNew
	bne	DrawPieNext
	inc	PtrNew+1
; 다음 바이트, 다음 줄. 끝나면 새 위치를 현재 위치로 저장한다
DrawPieNext:
	iny
	dec	ColCnt
	bne	DrawPieByte
	inc	DrawRow
	dec	SprH
	bne	DrawPieRow
	ldx	PieIdx
	lda	PieNewX
	sta	PieX,x
	lda	PieNewShift
	sta	PieShift,x
; 다음 파이
NextPie:
	inc	PieIdx
; 파이 5개를 처리한다
PieLoop:
	lda	PieIdx
	cmp	#$05
	beq	UpdatePiesRts
	tax
	lda	PieX,x
	cmp	#$FF                    ; 빈 자리인가
	beq	NextPie
	jmp	MovePie

UpdatePiesRts:
	rts

; ----------------------------------------------------------------------
; 파이 1개를 벨트 방향으로 2픽셀 움직인다
; ----------------------------------------------------------------------
MovePie:
	ldx	PieIdx                  ; 처리 중인 파이 번호
	lda	PieX,x                  ; 파이 X, $FF = 빈 자리
	sta	PieNewX                 ; 파이 새 X
	lda	PieShift,x              ; 파이 위상
	sta	PieNewShift             ; 파이 새 위상
	lda	PieDir,x                ; 파이 방향: 0 왼쪽, 1 오른쪽
	bne	PieStepR
	dec	PieNewShift
	lda	PieNewShift
	cmp	#$03                    ; 바이트 경계를 넘었나
	beq	PieStepLByte
	cmp	#$FF
	bne	PieStepLDone
	lda	#$06
	sta	PieNewShift
; 한 바이트 왼쪽. 화면 끝이면 없앤다
PieStepLByte:
	dec	PieNewX
	lda	PieNewX
	cmp	#$FF
	bne	PieStepLFire
	jmp	RemovePie

; 가운데 층에서는 기름통(열 $12)에 닿으면 없앤다
PieStepLFire:
	lda	PieY,x                  ; 파이 Y
	cmp	#$4F
	bne	PieStepLDone
	lda	PieNewX
	cmp	#$12
	bne	PieStepLDone
	jmp	RemovePie

; 그리기로
PieStepLDone:
	jmp	DrawPieMove

; 오른쪽으로 2픽셀
PieStepR:
	inc	PieNewShift
	lda	PieNewShift
	cmp	#$04                    ; 바이트 경계를 넘었나
	beq	PieStepRByte
	cmp	#$07
	bne	PieStepRDone
	lda	#$00
	sta	PieNewShift
; 한 바이트 오른쪽. 화면 끝이면 없앤다
PieStepRByte:
	inc	PieNewX
	lda	PieNewX
	cmp	#$25
	bne	PieStepRFire
	jmp	RemovePie

; 가운데 층에서는 기름통(열 $12)에 닿으면 없앤다
PieStepRFire:
	lda	PieY,x
	cmp	#$4F
	bne	PieStepRDone
	lda	PieNewX
	cmp	#$12
	bne	PieStepRDone
	jmp	RemovePie

; 그리기로
PieStepRDone:
	jmp	DrawPieMove

; 파이를 지우고 자리를 비운다
RemovePie:
	ldx	PieIdx
	lda	PieShift,x
	tay
	lda	Ofs32,y                 ; 32바이트 그림(파이)의 위상별 오프셋
	sta	PtrA
	lda	#>Ovl_Pie
	sta	PtrA+1
	lda	#$08
	sta	SprH                    ; 높이 8줄
	lda	#$04
	sta	SprW                    ; 너비 4바이트
	lda	PieY,x
	sta	DrawRow
	lda	PieX,x
	sta	DrawCol
	lda	#$FF
	sta	PieX,x                  ; 자리를 비운다
	sta	PieShift,x
	dec	PieCount                ; 화면에 있는 파이 수
	jsr	DrawSprite              ; XOR 로 그린다(이미 있으면 지워진다)
	jmp	NextPie
