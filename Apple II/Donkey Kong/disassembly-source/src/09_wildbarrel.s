; ==========================================================================
; 콩이 바로 아래로 던지는 통 (스테이지 0)
; ==========================================================================
; 콩이 가끔 똑바로 아래로 던지는 통이다. 미리 만든 경로 표 2벌 가운데 하나를 따라 내려가고,
; 맨 아래에 닿으면 보통 통으로 바뀐다. 통 자리 하나를 $FE 로 미리 예약해 둔다.

; ----------------------------------------------------------------------
; 사선으로 떨어지는 특수 통을 만든다. 동시에 하나만 나온다
; ----------------------------------------------------------------------
SpawnWildBarrel:
	inc	FrameCnt                ; 프레임 카운터(난수에도 섞는다)
	lda	WildCount               ; 특수 통이 있으면 1
	beq	WildFindSlotInit
	rts

; 통 자리 하나를 예약해야 만들 수 있다
WildFindSlotInit:
	ldx	CurPlayer               ; 현재 플레이어 0/1
	lda	Level,x                 ; 현재 플레이어의 레벨
	tax
	lda	BarrelMax,x             ; 레벨별 최대 통 수
	sta	SprW
	inc	SprW
	ldx	#$00
; 빈 통 자리 찾기
WildFindSlot:
	lda	BarrelX,x               ; 통 X, $FF = 빈 자리, $FE = 특수 통이 예약한 자리
	cmp	#$FF                    ; 빈 자리인가
	beq	WildInit
	inx
	cpx	SprW
	bne	WildFindSlot
	rts

; 꼭대기 층(줄 $1F)에서 출발한다
WildInit:
	lda	#$FE                    ; 자리를 예약한다
	sta	BarrelX,x
	inc	WildCount
	lda	#$1F
	sta	WildY                   ; 특수 통 Y
	sta	DrawRow
	lda	#$08
	sta	SprH                    ; 높이 8줄
	lda	#$03
	sta	SprW
	lda	#$00
	sta	WildStep                ; 특수 통 경로 스텝 0~40
	sta	WildShift               ; 특수 통 위상
	lda	#<Ovl_WildBarrel        ; 그림: 특수 통
	sta	PtrA
	lda	#>Ovl_WildBarrel
	sta	PtrA+1
	lda	#$19
	sta	WildX                   ; 특수 통 X
	sta	DrawCol
	lda	BarrelCount             ; 화면에 있는 통 수
	beq	WildDraw
	lda	RndSeed                 ; 난수 씨앗(더하기만 하는 간단한 난수)
	clc
	adc	PaddleY                 ; 조이스틱 세로 값(>= $6E 위, < $50 아래)
	and	#$07
	beq	WildDraw
	inc	WildX                   ; 난수로 출발 열을 1칸 옮긴다
	inc	DrawCol
; 그리고 통 수를 늘린다
WildDraw:
	jsr	DrawSprite              ; XOR 로 그린다(이미 있으면 지워진다)
	inc	BarrelCount
	rts

; ----------------------------------------------------------------------
; WildPathDX/WildPathDY 표를 따라 이동. 끝까지 가면 보통 통으로 바뀐다
; ----------------------------------------------------------------------
UpdateWildBarrel:
	lda	WildCount               ; 특수 통이 있으면 1
	bne	WildMove
	rts

; 현재 위치를 복사하고, 끝 줄을 넘었는지 본다
WildMove:
	lda	WildShift               ; 특수 통 위상
	sta	WildNewShift            ; 특수 통 새 위상
	lda	WildX                   ; 특수 통 X
	sta	WildNewX                ; 특수 통 새 X
	lda	WildY                   ; 특수 통 Y
	sta	WildNewY                ; 특수 통 새 Y
	ldx	WildPath                ; 특수 통 경로 0/1
	cmp	WildEndY,x              ; 특수 통이 보통 통으로 바뀌는 줄(경로별)
	bcc	WildNextStep
	jmp	WildToBarrel

; 41스텝이 다 끝났는지 본다
WildNextStep:
	inc	WildStep                ; 특수 통 경로 스텝 0~40
	lda	WildStep
	cmp	#$29
	bne	WildPathStep
	jmp	WildToBarrel

; 경로 표에서 이번 스텝의 이동량을 읽는다
WildPathStep:
	ldx	WildPath
	lda	WildPathOfs,x           ; 특수 통 경로 2벌이 표에서 시작하는 위치
	clc
	adc	WildStep                ; 경로 x 41 + 스텝
	tax
	lda	WildPathDX,x            ; 특수 통 경로 2벌 x 41스텝, 가로
	sta	SpringDXLeft            ; 이번 스텝에 남은 가로 이동량
	lda	WildPathDY,x            ; 세로(값 x 2줄)
	sta	SpringDYLeft            ; 이번 스텝에 남은 세로 이동량
; 가로 이동을 2픽셀씩
WildStepX:
	lda	SpringDXLeft
	and	#$7F                    ; 색 비트(비트 7)는 빼고 비교한다
	beq	WildStepY
	jsr	WildMoveX               ; 가로 2픽셀
	jmp	WildStepX

; 세로 이동을 2줄씩
WildStepY:
	lda	SpringDYLeft
	beq	DrawWildMove
	jsr	WildMoveY               ; 세로 2줄
	jmp	WildStepY

; 특수 통 이동 그리기: PtrOld = 옛 그림, PtrNew = 새 그림
DrawWildMove:
	ldx	WildShift
	lda	WildOfs24,x             ; 특수 통 그림의 위상별 오프셋
	clc
	adc	#<Ovl_WildBarrel        ; 그림: 특수 통
	sta	PtrOld
	lda	#>Ovl_WildBarrel
	adc	#$00
	sta	PtrOld+1
	ldx	WildNewShift
	lda	WildOfs24,x
	clc
	adc	#<Ovl_WildBarrel        ; 그림: 특수 통
	sta	PtrNew
	lda	#>Ovl_WildBarrel
	adc	#$00
	sta	PtrNew+1
	lda	#$08
	sta	SprH                    ; 높이 8줄
	lda	WildY
	sta	DrawRow
	lda	WildNewY
	sta	DrawRow2
	ldx	#$00
; 한 줄: 옛 위치와 새 위치의 화면 주소를 구한다
DrawWildRow:
	ldy	DrawRow
	lda	HiresLo,y               ; 이 줄의 화면 주소
	clc
	adc	WildX
	sta	PtrB
	lda	HiresHi,y
	sta	PtrB+1
	ldy	DrawRow2
	lda	HiresLo,y               ; 이 줄의 화면 주소
	clc
	adc	WildNewX
	sta	PtrA
	lda	HiresHi,y
	sta	PtrA+1
	ldy	#$00
	lda	#$03
	sta	ColCnt
; 한 바이트: 옛 그림을 지우고 새 그림을 그린다
DrawWildByte:
	lda	(PtrOld,x)
	eor	(PtrB),y                ; 화면과 XOR
	sta	(PtrB),y
	lda	(PtrNew,x)
	eor	(PtrA),y
	sta	(PtrA),y
	inc	PtrOld
	bne	DrawWildInc
	inc	PtrOld+1
; 새 그림 주소의 상위 바이트 올림
DrawWildInc:
	inc	PtrNew
	bne	DrawWildNext
	inc	PtrNew+1
; 다음 바이트, 다음 줄. 끝나면 새 위치를 현재 위치로 저장한다
DrawWildNext:
	iny
	dec	ColCnt
	bne	DrawWildByte
	inc	DrawRow
	inc	DrawRow2
	dec	SprH
	bne	DrawWildRow
	lda	WildNewY                ; 특수 통 새 Y
	sta	WildY                   ; 특수 통 Y
	lda	WildNewX                ; 특수 통 새 X
	sta	WildX                   ; 특수 통 X
	lda	WildNewShift            ; 특수 통 새 위상
	sta	WildShift               ; 특수 통 위상
	rts

; 바닥에 닿으면 같은 자리에서 보통 통으로 바꾼다
WildToBarrel:
	lda	WildY
	sta	DrawRow
	lda	WildX
	sta	DrawCol
	lda	#$08
	sta	SprH                    ; 높이 8줄
	lda	#$03
	sta	SprW                    ; 너비 3바이트
	ldx	WildShift
	lda	WildOfs24,x             ; 특수 통 그림의 위상별 오프셋
	clc
	adc	#<Ovl_WildBarrel        ; 그림: 특수 통
	sta	PtrA
	lda	#>Ovl_WildBarrel
	adc	#$00
	sta	PtrA+1
	jsr	DrawSprite              ; XOR 로 그린다(이미 있으면 지워진다)
; 예약해 둔 통 자리를 찾는다
WildFindOwner:
	dec	WildCount               ; 특수 통이 있으면 1
	ldx	#$00
; $FE 로 표시된 자리 찾기
WildFindOwnerLoop:
	lda	BarrelX,x               ; 통 X, $FF = 빈 자리, $FE = 특수 통이 예약한 자리
	cmp	#$FE                    ; 특수 통이 예약한 자리인가
	beq	WildConvert
	inx
	cpx	#$06
	bne	WildFindOwnerLoop
	rts

; 특수 통의 위치를 그대로 넘겨주고 보통 통 그림으로 그린다
WildConvert:
	lda	WildY
	sta	BarrelY,x               ; 통 Y
	sta	DrawRow
	lda	WildX
	sta	BarrelX,x
	sta	DrawCol
	lda	WildShift
	sta	BarrelShift,x           ; 통 위상 0~6
	tax
	lda	Ofs24,x                 ; 위상별 그림 오프셋
	clc
	adc	#<Ovl_Barrel            ; 그림: 통
	sta	PtrA
	lda	#$00
	adc	#>Ovl_Barrel
	sta	PtrA+1
	lda	#$03
	sta	SprW                    ; 너비 3바이트
	lda	#$08
	sta	SprH                    ; 높이 8줄
	jsr	DrawSprite              ; XOR 로 그린다(이미 있으면 지워진다)
WildConvertRts:
	rts

; ----------------------------------------------------------------------
; 가로 2픽셀. 비트 7이 0 이면 왼쪽
; ----------------------------------------------------------------------
WildMoveX:
	dec	SpringDXLeft            ; 이번 스텝에 남은 가로 이동량
	lda	SpringDXLeft
	bmi	WildMoveXRight
	dec	WildNewShift            ; 특수 통 새 위상
	lda	WildNewShift
	cmp	#$03                    ; 바이트 경계를 넘었나
	beq	WildMoveXByte
	cmp	#$FF
	bne	WildMoveXRts
	lda	#$06
	sta	WildNewShift
; 한 바이트 왼쪽
WildMoveXByte:
	dec	WildNewX                ; 특수 통 새 X
WildMoveXRts:
	rts

; 오른쪽으로 2픽셀
WildMoveXRight:
	inc	WildNewShift
	lda	WildNewShift
	cmp	#$04                    ; 바이트 경계를 넘었나
	beq	WildMoveXRByte
	cmp	#$07
	bne	WildMoveXRRts
	lda	#$00
	sta	WildNewShift
; 한 바이트 오른쪽
WildMoveXRByte:
	inc	WildNewX
WildMoveXRRts:
	rts

; ----------------------------------------------------------------------
; 2줄 아래로
; ----------------------------------------------------------------------
WildMoveY:
	dec	SpringDYLeft            ; 이번 스텝에 남은 세로 이동량
	inc	WildNewY                ; 특수 통 새 Y
	inc	WildNewY
	rts
