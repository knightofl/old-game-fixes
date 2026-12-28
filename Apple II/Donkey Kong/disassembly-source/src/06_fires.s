; ==========================================================================
; 기름통에서 나오는 불 (스테이지 0, 3)
; ==========================================================================
; 기름통에서 나오는 불이다. 04_fireballs.s 와 구조가 거의 같지만
; 경사진 바닥을 따라 오르내리고(FireSlope), 틈과 기름통 앞에서 돌아선다.

; ----------------------------------------------------------------------
; 불 생성과 이동. 스테이지 0은 최대 2개, 스테이지 3은 레벨에 따라 최대 5개
; ----------------------------------------------------------------------
UpdateFires:
	lda	#$00                    ; 여러 개를 차례로 처리한다
	sta	FireIdx                 ; 처리 중인 불 번호
	lda	Stage                   ; 스테이지 종류: 0 통, 1 리벳, 2 엘리베이터, 3 컨베이어
	bne	FireSpawnStage3         ; 통 스테이지가 아니면
	lda	FireCount               ; 불 수
	cmp	#$02
	bcs	FireSpawnSkip
	ldx	CurPlayer               ; 현재 플레이어 0/1
	lda	Level,x                 ; 현재 플레이어의 레벨
	tax
	lda	FireSpawnTimer          ; 불 생성 간격
	cmp	FireRate0,x             ; 레벨별 불 간격(스테이지 0)
	bcc	FireSpawnSkip
; 스테이지 0 에서 만들 조건이 되었다
FireSpawnTry:
	jmp	FireFindSlotInit

; 스테이지 3 은 레벨별 최대 수와 간격을 따른다
FireSpawnStage3:
	ldx	CurPlayer
	lda	Level,x                 ; 현재 플레이어의 레벨
	tax
	lda	FireCount
	cmp	FireMax,x               ; 레벨별 최대 불 수(스테이지 3)
	bcs	FireSpawnSkip
	ldx	CurPlayer
	lda	Level,x                 ; 현재 플레이어의 레벨
	tax
	lda	FireSpawnTimer
	cmp	FireRate3,x             ; 레벨별 불 간격(스테이지 3)
	bcc	FireSpawnSkip
; 타이머를 지우고 빈 자리를 찾는다
FireFindSlotInit:
	lda	#$00
	sta	FireSpawnTimer          ; 생성 타이머 초기화
	ldx	#$00
; 빈 자리 찾기
FireFindSlot:
	lda	FireX,x                 ; 불 X, $FF = 빈 자리
	cmp	#$FF                    ; 빈 자리인가
	beq	FireSpawn
	inx
	cpx	#$05
	bne	FireFindSlot
; 이번에는 만들지 않는다
FireSpawnSkip:
	jmp	FireLoopStart

; 빈 자리를 찾았다. 스테이지별 출발 위치를 정한다
FireSpawn:
	lda	#$10
	sta	SprH                    ; 높이 16줄
	lda	#$03
	sta	SprW
	lda	Stage
	bne	FireSpawnBelt           ; 통 스테이지가 아니면
	lda	#$02
	sta	FireX,x
	sta	DrawCol
	lda	#$01
	jmp	FireSpawnInit

; 컨베이어 스테이지: 마리오가 오른쪽에 있으면 기름통 오른쪽(열 $16)에서 나온다
FireSpawnBelt:
	lda	MarioX                  ; 마리오 현재 X
	cmp	#$13                    ; 가운데 기름통에서 마리오가 있는 쪽으로 나온다
	bcc	FireSpawnLeft
	lda	#$16
	sta	FireX,x
	sta	DrawCol
	lda	#$01
	jmp	FireSpawnInit

; 마리오가 왼쪽에 있으면 기름통 왼쪽(열 $10)에서 나온다
FireSpawnLeft:
	lda	#$10
	sta	FireX,x
	sta	DrawCol
	lda	#$00
; 상태를 초기화한다
FireSpawnInit:
	sta	FireDir,x               ; 불 방향: 0 왼쪽, 1 오른쪽
	lda	#>Ovl_Fire
	sta	PtrA+1
	lda	#<Ovl_Fire              ; 그림: 불(스테이지 1, 2 에서는 불덩이)
	sta	PtrA
	lda	#$00
	sta	FireShift,x             ; 불 위상
	sta	FireBlue,x              ; 불이 파란색으로 그려져 있으면 1
	sta	FireClimb,x             ; 1 위로, 2 아래로
	lda	Stage
	bne	FireSpawnBeltY          ; 통 스테이지가 아니면
	lda	#$8F
	sta	FireY,x                 ; 불 Y
	sta	DrawRow
	jmp	FireSpawnDraw

; 컨베이어 스테이지의 출발 줄
FireSpawnBeltY:
	lda	#$44
	sta	FireY,x
	sta	DrawRow
; 사다리에 타지 않은 상태로 그린다
FireSpawnDraw:
	lda	#$FF
	sta	FireLadder,x            ; 불이 타고 있는 사다리, $FF = 없음
	inc	FireCount               ; 불 수
	jsr	DrawSprite              ; XOR 로 그린다(이미 있으면 지워진다)
; 생성 타이머를 올리고 이동으로
FireLoopStart:
	inc	FireSpawnTimer          ; 불 생성 간격
	jmp	FireLoop

; 이 자리는 그리지 않는다
FireSkip:
	jmp	NextFire

; 불 이동 그리기: PtrOld = 옛 그림, PtrNew = 새 그림
DrawFireMove:
	ldx	FireIdx                 ; 처리 중인 불 번호
	lda	FireBlue,x              ; 불이 파란색으로 그려져 있으면 1
	tay
	lda	FireShift,x             ; 불 위상
	cmp	#$FF
	beq	FireSkip
	tax
	lda	Ofs48Lo,x               ; 위상별 그림 오프셋
	clc
	adc	FireSprLo,y
	sta	PtrOld
	lda	FireSprHi,y
	adc	Ofs48Hi,x               ; 오프셋 상위 바이트
	sta	PtrOld+1
	ldx	FireNewShift            ; 불 새 위상
	ldy	HasHammer               ; 망치를 들었으면 1. 불덩이 루틴도 그림 색 선택에 쓴다
	lda	Ofs48Lo,x               ; 위상별 그림 오프셋
	clc
	adc	FireSprLo,y
	sta	PtrNew
	lda	FireSprHi,y
	adc	Ofs48Hi,x               ; 오프셋 상위 바이트
	sta	PtrNew+1
	lda	#$10
	sta	SprH                    ; 높이 16줄
	ldx	FireIdx
	lda	FireY,x
	sta	DrawRow
	lda	FireNewY                ; 불 새 Y
	sta	DrawRow2
; 한 줄: 옛 위치와 새 위치의 화면 주소를 구한다
DrawFireRow:
	ldy	DrawRow
	lda	HiresLo,y               ; 이 줄의 화면 주소
	clc
	ldx	FireIdx
	adc	FireX,x                 ; 불 X, $FF = 빈 자리
	sta	PtrB
	lda	HiresHi,y
	sta	PtrB+1
	lda	#$03
	sta	ColCnt
	ldy	DrawRow2
	lda	HiresLo,y               ; 이 줄의 화면 주소
	clc
	adc	FireNewX                ; 불 새 X
	sta	PtrA
	lda	HiresHi,y
	sta	PtrA+1
	ldy	#$00
	ldx	#$00
; 한 바이트: 옛 그림을 지우고 새 그림을 그린다
DrawFireByte:
	lda	(PtrOld,x)
	eor	(PtrB),y                ; 화면과 XOR
	sta	(PtrB),y
	lda	(PtrNew,x)
	eor	(PtrA),y
	sta	(PtrA),y
	inc	PtrOld
	bne	DrawFireInc
	inc	PtrOld+1
; 새 그림 주소의 상위 바이트 올림
DrawFireInc:
	inc	PtrNew
	bne	DrawFireNext
	inc	PtrNew+1
; 다음 바이트, 다음 줄. 끝나면 새 위치를 현재 위치로 저장한다
DrawFireNext:
	iny
	dec	ColCnt
	bne	DrawFireByte
	inc	DrawRow
	inc	DrawRow2
	dec	SprH
	bne	DrawFireRow
	lda	FireNewY                ; 불 새 Y
	ldx	FireIdx                 ; 처리 중인 불 번호
	sta	FireY,x                 ; 불 Y
	lda	FireNewShift            ; 불 새 위상
	sta	FireShift,x             ; 불 위상
	lda	FireNewX                ; 불 새 X
	sta	FireX,x                 ; 불 X, $FF = 빈 자리
	lda	FireNewDir              ; 불 새 방향
	sta	FireDir,x               ; 불 방향: 0 왼쪽, 1 오른쪽
	lda	HasHammer               ; 망치를 들었으면 1. 불덩이 루틴도 그림 색 선택에 쓴다
	sta	FireBlue,x              ; 불이 파란색으로 그려져 있으면 1
; 다음 불
NextFire:
	inc	FireIdx
; 최대 수까지 되풀이한다
FireLoop:
	lda	FireIdx
	ldx	Stage                   ; 스테이지 종류: 0 통, 1 리벳, 2 엘리베이터, 3 컨베이어
	cpx	#$00
	beq	FireLoopStage0
	ldx	CurPlayer               ; 현재 플레이어 0/1
	lda	Level,x                 ; 현재 플레이어의 레벨
	tax
	lda	FireIdx
	cmp	FireMax,x               ; 레벨별 최대 불 수(스테이지 3)
	beq	UpdateFiresRts
; 빈 자리는 건너뛴다
FireLoopChk:
	tax
	lda	FireX,x
	cmp	#$FF                    ; 빈 자리인가
	beq	NextFire
	jmp	MoveFire

UpdateFiresRts:
	rts

; 스테이지 0 은 2개까지
FireLoopStage0:
	cmp	#$02
	beq	UpdateFiresRts
	jmp	FireLoopChk

; ----------------------------------------------------------------------
; 불 1개 이동. 사다리에 있으면 오르내리고, 아니면 걷는다
; ----------------------------------------------------------------------
MoveFire:
	ldx	FireIdx                 ; 처리 중인 불 번호
	lda	FireY,x                 ; 불 Y
	sta	FireNewY                ; 불 새 Y
	lda	FireShift,x             ; 불 위상
	sta	FireNewShift            ; 불 새 위상
	lda	FireX,x                 ; 불 X, $FF = 빈 자리
	sta	FireNewX                ; 불 새 X
	lda	FireDir,x               ; 불 방향: 0 왼쪽, 1 오른쪽
	sta	FireNewDir              ; 불 새 방향
	lda	FireLadder,x            ; 불이 타고 있는 사다리, $FF = 없음
	cmp	#$FF
	beq	FireTryLadder
	lda	FireClimb,x             ; 1 위로, 2 아래로
	beq	FireTryLadder
	cmp	#$02
	beq	FireClimbDown
	dec	FireNewY
	lda	FireLadder,x
	ldx	Stage                   ; 스테이지 종류: 0 통, 1 리벳, 2 엘리베이터, 3 컨베이어
	clc
	adc	LadderBase,x            ; 스테이지별 사다리 표의 시작 위치
	tax
	lda	FireNewY
	cmp	LadderTopY,x            ; 사다리 위 끝에 섰을 때의 MarioY. 스테이지마다 16칸, $FF = 없음
	bne	FireDraw
; 사다리 끝에 닿았다
FireClimbEnd:
	ldx	FireIdx
	lda	#$FF
	sta	FireLadder,x
	lda	#$00
	sta	FireClimb,x
; 그리기로
FireDraw:
	jmp	DrawFireMove

; 한 줄 아래로
FireClimbDown:
	inc	FireNewY
	lda	FireLadder,x
	ldx	Stage
	clc
	adc	LadderBase,x
	tax
	lda	FireNewY
	cmp	LadderBotY,x            ; 사다리 아래 끝에 섰을 때의 MarioY
	bne	FireDraw
	jmp	FireClimbEnd

; 3/8 확률로 사다리를 찾아본다
FireTryLadder:
	lda	FrameCnt                ; 프레임 카운터(난수에도 섞는다)
	clc
	adc	RndSeed                 ; 난수 씨앗(더하기만 하는 간단한 난수)
	clc
	adc	#$17
	sta	RndSeed                 ; 난수 갱신
	and	#$07
	cmp	#$03
	bcs	FireNoLadder
	ldx	FireIdx
	lda	FireX,x
	sta	SprW
	ldx	Stage
	lda	LadderBase,x
	tax
	ldy	#$00
; 사다리 12개와 열을 비교한다
FireLadLoop:
	lda	LadderX,x               ; 사다리의 MarioX
	cmp	SprW
	beq	FireLadHit
; 다음 사다리
FireLadNext:
	inx
	iny
	cpy	#$0C
	bne	FireLadLoop
; 사다리를 타지 않는다
FireNoLadder:
	jmp	FireSlope

; 열이 같다. 위 끝인지 아래 끝인지 확인한다
FireLadHit:
	stx	TileColor
	ldx	FireIdx
	lda	FireY,x
	ldx	TileColor
	cmp	LadderTopY,x
	beq	FireLadAtTop
	cmp	LadderBotY,x            ; 사다리 아래 끝에 섰을 때의 MarioY
	beq	FireLadAtBottom
	jmp	FireLadNext

; 위 끝에 있다. 마리오가 아래에 있을 때 더 잘 내려간다
FireLadAtTop:
	lda	FrameCnt                ; 프레임 카운터(난수에도 섞는다)
	clc
	adc	RndSeed                 ; 난수 씨앗(더하기만 하는 간단한 난수)
	clc
	adc	FireSpawnTimer          ; 불 생성 간격
	sta	RndSeed                 ; 난수 갱신
	and	#$1F
	cmp	#$10
	bcs	FireSlope
	cmp	#$0A
	bcs	FireLadGoDown
	lda	FireNewY                ; 불 새 Y
	cmp	MarioY                  ; 마리오 현재 Y (화면 줄, 그림 위쪽)
	bcs	FireNoLadder
; 내려가기 시작
FireLadGoDown:
	ldx	FireIdx                 ; 처리 중인 불 번호
	tya
	sta	FireLadder,x            ; 불이 타고 있는 사다리, $FF = 없음
	lda	#$02
	sta	FireClimb,x             ; 1 위로, 2 아래로
	inc	FireNewY
	jmp	DrawFireMove

; 아래 끝에 있다. 마리오가 위에 있을 때 더 잘 올라간다
FireLadAtBottom:
	lda	FrameCnt
	clc
	adc	RndSeed
	clc
	adc	FireSpawnTimer
	sta	RndSeed                 ; 난수 갱신
	and	#$1F
	cmp	#$10
	bcs	FireSlope
	cmp	#$0A
	bcs	FireLadGoUp
	lda	FireNewY
	cmp	MarioY
	bcc	FireSlope
; 맨 위쪽에서는 더 오르지 않는다
FireLadGoUp:
	lda	FireNewY
	cmp	#$1B
	bcc	FireSlope
	ldx	FireIdx
	tya
	sta	FireLadder,x
	lda	#$01
	sta	FireClimb,x
	dec	FireNewY
	jmp	DrawFireMove

; 발밑 화면을 읽어 경사를 따라 오르내린다(4줄 위, 1줄 위, 1줄 아래)
FireSlope:
	lda	Stage                   ; 스테이지 종류: 0 통, 1 리벳, 2 엘리베이터, 3 컨베이어
	asl	a
	sta	SprW
	lda	FireNewX                ; 불 새 X
	and	#$01
	clc
	adc	SprW
	tax
	lda	FloorPixel,x            ; 바닥 화면 바이트: 스테이지 x 2 + 열의 홀짝
	sta	Temp56
	lda	#$00
	sta	PtrA+1
	ldy	FireIdx
	lda	FireShift,y             ; 불 위상
	tax
	lda	Ofs48Lo,x               ; 위상별 그림 오프셋
	clc
	adc	#$00
	bcc	FireSlopeCmp
	inc	PtrA+1
; 불 그림을 XOR 로 뺀 배경을 바닥 색과 비교한다
FireSlopeCmp:
	clc
	adc	#$25
	sta	PtrA
	lda	#>Ovl_Fire
	adc	Ofs48Hi,x               ; 오프셋 상위 바이트
	clc
	adc	PtrA+1
	sta	PtrA+1
	lda	FireY,y                 ; 불 Y
	clc
	adc	#$0C
	tax
	lda	FireX,y                 ; 불 X, $FF = 빈 자리
	clc
	adc	#$01
	sta	DrawCol
	txa
	tay
	jsr	SetRowPtr               ; PtrB = 화면 주소
	ldx	#$00
	lda	(PtrB),y
	eor	(PtrA,x)
	and	#$7F                    ; 색 비트(비트 7)는 빼고 비교한다
	cmp	Temp56
	bne	FireSlope1
	lda	FireNewY                ; 불 새 Y
	sec
	sbc	#$04
	sta	FireNewY
	jmp	DrawFireMove

; 1줄 위도 확인한다
FireSlope1:
	lda	PtrA
	clc
	adc	#$09
	sta	PtrA
	bcc	FireSlope1Cmp
	inc	PtrA+1
; 1줄 위가 바닥이면 올라간다
FireSlope1Cmp:
	ldx	FireIdx                 ; 처리 중인 불 번호
	lda	FireY,x
	clc
	adc	#$0F
	tay
	lda	FireX,x
	clc
	adc	#$01
	sta	DrawCol
	jsr	SetRowPtr               ; PtrB = 화면 주소
	ldx	#$00
	lda	(PtrB),y
	eor	(PtrA,x)
	and	#$7F                    ; 색 비트(비트 7)는 빼고 비교한다
	cmp	Temp56
	bne	FireSlopeDown
	dec	FireNewY
	jmp	DrawFireMove

; 발밑이 비었으면 1줄 내려간다
FireSlopeDown:
	ldx	FireIdx
	lda	FireY,x
	clc
	adc	#$10
	tay
	lda	FireX,x
	clc
	adc	#$01
	sta	DrawCol
	jsr	SetRowPtr               ; PtrB = 화면 주소
	lda	(PtrB),y
	and	#$7F                    ; 색 비트(비트 7)는 빼고 비교한다
	cmp	Temp56
	beq	FireWalk
	inc	FireNewY
	jmp	DrawFireMove

; 바닥 위에 있다. 가끔 방향을 바꾼다
FireWalk:
	lda	FrameCnt                ; 프레임 카운터(난수에도 섞는다)
	clc
	adc	RndSeed                 ; 난수 씨앗(더하기만 하는 간단한 난수)
	clc
	adc	FireSpawnTimer          ; 불 생성 간격
	sta	RndSeed                 ; 난수 갱신
	lsr	a
	and	#$3F
	bne	FireStep
	lda	FireNewX                ; 불 새 X
	cmp	#$0E
	bcc	FireTurn
	cmp	#$18
	bcc	FireStep
; 방향 뒤집기
FireTurn:
	lda	FireNewDir              ; 불 새 방향
	eor	#$01                    ; 0 <-> 1
	sta	FireNewDir
; 방향대로 2픽셀 움직인다
FireStep:
	lda	FireNewDir
	beq	FireStepL
	lda	FireNewShift            ; 불 새 위상
	cmp	#$03                    ; 다음 걸음이 바이트 경계를 넘는가
	bne	FireStepRChk
; 오른쪽 끝이나 구덩이 앞이면 돌아선다
FireStepREdge:
	lda	FireNewX
	cmp	#$23
	beq	FireTurn
	cmp	#$0E
	bcc	FireStepRPit2
	cmp	#$12
	bcs	FireStepRPit2
	lda	Stage                   ; 스테이지 종류: 0 통, 1 리벳, 2 엘리베이터, 3 컨베이어
	beq	FireStepRByte           ; 통 스테이지면
	lda	FireNewY                ; 불 새 Y
	cmp	#$3F
	bcc	FireStepRPit2
; 가운데 기름통 옆(줄 $3F~$4F)이면 돌아선다
FireStepRPitY:
	cmp	#$50
	bcc	FireTurnJmp
; 다른 틈(열 $08, $1A)도 확인한다
FireStepRPit2:
	lda	FireNewX
	cmp	#$08
	beq	FireStepRPitY2
	cmp	#$1A
	bne	FireStepRByte
; 세 번째 층(줄 $5B~$6A)의 틈 앞이면 돌아선다
FireStepRPitY2:
	lda	FireNewY
	cmp	#$5B
	bcc	FireStepRByte
	cmp	#$6B
	bcs	FireStepRByte
	lda	FireNewShift
	cmp	#$02
	bcc	FireStepRByte
; 돌아선다
FireTurnJmp:
	jmp	FireTurn

; 한 바이트 오른쪽
FireStepRByte:
	inc	FireNewX
	jmp	FireStepRPix

; 바이트 경계인지 확인
FireStepRChk:
	cmp	#$06
	beq	FireStepREdge
; 2픽셀 오른쪽
FireStepRPix:
	inc	FireNewShift
	lda	FireNewShift
	cmp	#$07                    ; 위상 끝(6)을 넘었나
	bne	FireStepRDone
	lda	#$00
	sta	FireNewShift
; 그리기로
FireStepRDone:
	jmp	DrawFireMove

; 왼쪽으로 움직인다
FireStepL:
	lda	FireNewShift
	bne	FireStepLChk
; 왼쪽 끝이나 구덩이 앞이면 돌아선다
FireStepLEdge:
	lda	FireNewX
	cmp	#$01
	beq	FireTurn
	cmp	#$18
	bcs	FireStepLPit2
	cmp	#$13
	bcc	FireStepLPit2
	lda	Stage
	beq	FireStepLByte           ; 통 스테이지면
	lda	FireNewY
	cmp	#$3F
	bcc	FireStepLPit2
; 가운데 기름통 옆이면 돌아선다
FireStepLPitY:
	cmp	#$50
	bcc	FireTurnJmp2
; 다른 틈(열 $0C, $1E)도 확인한다
FireStepLPit2:
	lda	FireNewX                ; 불 새 X
	cmp	#$0C
	beq	FireStepLPitY2
	cmp	#$1E
	bne	FireStepLByte
; 세 번째 층의 틈 앞이면 돌아선다
FireStepLPitY2:
	lda	FireNewY                ; 불 새 Y
	cmp	#$5B
	bcc	FireStepLByte
	cmp	#$6B
	bcs	FireStepLByte
	lda	FireNewShift            ; 불 새 위상
	cmp	#$02
	bcs	FireStepLByte
; 돌아선다
FireTurnJmp2:
	jmp	FireTurn

; 한 바이트 왼쪽
FireStepLByte:
	dec	FireNewX
	jmp	FireStepLPix

; 바이트 경계인지 확인
FireStepLChk:
	cmp	#$04
	beq	FireStepLEdge
; 2픽셀 왼쪽
FireStepLPix:
	dec	FireNewShift
	lda	FireNewShift
	cmp	#$FF                    ; 위상 0 아래로 내려갔나
	bne	FireStepLDone
	lda	#$06
	sta	FireNewShift
; 그리기로
FireStepLDone:
	jmp	DrawFireMove
