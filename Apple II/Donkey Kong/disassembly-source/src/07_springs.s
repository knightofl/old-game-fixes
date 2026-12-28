; ==========================================================================
; 튀어 다니는 스프링 (스테이지 2)
; ==========================================================================
; 스프링은 27스텝짜리 궤적 표를 되풀이하며 오른쪽으로 튀어 간다.
; 오른쪽 끝을 넘으면 SpringNewX 의 비트 7을 켜고 화면 아래로 떨어진다.

; ----------------------------------------------------------------------
; 스프링 생성과 이동. 움직임은 SpringDX/SpringDY 표 3벌(27스텝)을 따라간다.
; ----------------------------------------------------------------------
UpdateSprings:
	lda	#$00
	sta	SpringIdx               ; 처리 중인 스프링 번호
	sta	BarrelPass              ; 한 프레임 안의 반복 번호
	ldx	CurPlayer               ; 현재 플레이어 0/1
	lda	Level,x                 ; 현재 플레이어의 레벨
	tax
	lda	SpawnTimer              ; 통, 불덩이, 스프링 생성 간격
	cmp	SpringRate,x            ; 레벨별 간격
	bcc	SpringTimer
	lda	SpringCount             ; 화면에 있는 스프링 수
	cmp	#$03                    ; 최대 3개
	beq	SpringTimer
	lda	#$00
	sta	SpawnTimer              ; 생성 타이머 초기화
	ldx	#$00
; 빈 자리 찾기
SpringFindSlot:
	lda	SpringX,x               ; 스프링 X, $FF = 빈 자리
	cmp	#$FF                    ; 빈 자리인가
	beq	SpringSpawn
	inx
	cpx	#$03
	bne	SpringFindSlot
	jmp	SpringTimer

; 난수로 궤적 0~2 를 고른다(3 이 나오면 0)
SpringSpawn:
	lda	FrameCnt                ; 프레임 카운터(난수에도 섞는다)
	clc
	adc	RndSeed                 ; 난수 씨앗(더하기만 하는 간단한 난수)
	clc
	adc	#$17
	sta	RndSeed                 ; 난수 갱신
	and	#$03
	cmp	#$03
	bne	SpringSpawnInit
	lda	#$00
; 새 스프링을 초기화하고 그린다
SpringSpawnInit:
	sta	SpringPath,x            ; 궤적 종류
	tay
	lda	#$00
	sta	SpringShift,x           ; 스프링 위상
	sta	SpringStep,x            ; 궤적 스텝
	lda	SpringStartX,y          ; 스프링 출발 열(궤적 종류별)
	sta	SpringX,x
	sta	DrawCol
	lda	SpringNewPose           ; 0 납작, 1 늘어남
	sta	SpringPose,x            ; 스프링 그림: 0 납작, 1 늘어남
	lda	#$1A                    ; 꼭대기 줄에서 출발
	sta	SpringY,x               ; 스프링 Y
	sta	DrawRow
	lda	#$10
	sta	SprH                    ; 높이 16줄
	lda	#$03
	sta	SprW                    ; 너비 3바이트
	lda	#<Ovl_Spring            ; 그림: 스프링
	sta	PtrA
	lda	SpringNewPose
	asl	a
	clc
	adc	#>Ovl_Spring
	sta	PtrA+1
	jsr	DrawSprite              ; XOR 로 그린다(이미 있으면 지워진다)
	inc	SpringCount
; 생성 타이머를 올리고 이동으로
SpringTimer:
	inc	SpawnTimer
	jmp	SpringLoop

; 이 자리는 그리지 않는다
SpringSkip:
	jmp	NextSpring

; 스프링 이동 그리기: PtrOld = 옛 그림, PtrNew = 새 그림
DrawSpringMove:
	ldx	SpringIdx
	lda	SpringShift,x
	cmp	#$FF
	beq	SpringSkip
	tax
	lda	Ofs48Lo,x               ; 위상별 그림 오프셋
	sta	PtrOld
	ldy	SpringIdx
	lda	SpringPose,y
	asl	a
	clc
	adc	#>Ovl_Spring
	clc
	adc	Ofs48Hi,x               ; 오프셋 상위 바이트
	sta	PtrOld+1
	ldx	SpringNewShift          ; 스프링 새 위상
	lda	Ofs48Lo,x               ; 위상별 그림 오프셋
	sta	PtrNew
	lda	SpringNewPose           ; 0 납작, 1 늘어남
	asl	a
	clc
	adc	#>Ovl_Spring
	clc
	adc	Ofs48Hi,x               ; 오프셋 상위 바이트
	sta	PtrNew+1
	lda	#$10
	sta	SprH                    ; 높이 16줄
	ldx	SpringIdx               ; 처리 중인 스프링 번호
	lda	SpringY,x               ; 스프링 Y
	sta	DrawRow
	lda	SpringNewY              ; 스프링 새 Y
	sta	DrawRow2
; 한 줄: 옛 위치와 새 위치의 화면 주소를 구한다
DrawSpringRow:
	ldy	DrawRow
	ldx	SpringIdx
	lda	SpringX,x               ; 스프링 X, $FF = 빈 자리
	and	#$7F                    ; 색 비트(비트 7)는 빼고 비교한다
	clc
	adc	HiresLo,y
	sta	PtrB
	lda	HiresHi,y
	sta	PtrB+1
	ldy	DrawRow2
	lda	SpringNewX              ; 비트 7 = 떨어지는 중
	and	#$7F                    ; 색 비트(비트 7)는 빼고 비교한다
	clc
	adc	HiresLo,y
	sta	PtrA
	lda	HiresHi,y
	sta	PtrA+1
	ldx	#$00
	ldy	#$00
	lda	#$03
	sta	ColCnt
; 한 바이트: 옛 그림을 지우고 새 그림을 그린다
DrawSpringByte:
	lda	(PtrOld,x)
	eor	(PtrB),y                ; 화면과 XOR
	sta	(PtrB),y
	lda	(PtrNew,x)
	eor	(PtrA),y
	sta	(PtrA),y
	inc	PtrOld
	bne	DrawSpringInc
	inc	PtrOld+1
; 새 그림 주소의 상위 바이트 올림
DrawSpringInc:
	inc	PtrNew
	bne	DrawSpringNext
	inc	PtrNew+1
; 다음 바이트, 다음 줄. 끝나면 새 위치를 현재 위치로 저장한다
DrawSpringNext:
	iny
	dec	ColCnt
	bne	DrawSpringByte
	inc	DrawRow
	inc	DrawRow2
	dec	SprH
	bne	DrawSpringRow
	lda	SpringNewY
	ldx	SpringIdx
	sta	SpringY,x
	lda	SpringNewShift
	sta	SpringShift,x           ; 스프링 위상
	lda	SpringNewX
	sta	SpringX,x
	lda	SpringNewPose
	sta	SpringPose,x            ; 스프링 그림: 0 납작, 1 늘어남
	lda	SpringNewStep           ; 튀는 궤적 표의 위치 0~26
	sta	SpringStep,x            ; 궤적 스텝
; 다음 스프링
NextSpring:
	inc	SpringIdx               ; 처리 중인 스프링 번호
; 스프링 3개를 처리한다
SpringLoop:
	lda	SpringIdx
	cmp	#$03
	beq	SpringPassDone
	tax
	lda	SpringX,x               ; 스프링 X, $FF = 빈 자리
	cmp	#$FF                    ; 빈 자리인가
	beq	NextSpring
	jmp	MoveSpring

; 한 프레임에 두 번 돌린다
SpringPassDone:
	lda	#$00
	sta	SpringIdx
	inc	FrameCnt                ; 프레임 카운터(난수에도 섞는다)
	inc	BarrelPass              ; 한 프레임 안의 반복 번호
	lda	BarrelPass
	cmp	#$02
	beq	UpdateSpringsRts
	ldx	SpringCount             ; 화면에 있는 스프링 수
	lda	SpringDelay,x           ; 스프링 수별 지연
	jsr	WAIT                    ; 모니터 지연 루틴
	jmp	SpringLoop

UpdateSpringsRts:
	rts

; ----------------------------------------------------------------------
; SpringNewX 의 비트 7이 1이면 오른쪽 끝에서 아래로 떨어지는 중이다
; ----------------------------------------------------------------------
MoveSpring:
	ldx	SpringIdx               ; 처리 중인 스프링 번호
	lda	SpringY,x               ; 스프링 Y
	sta	SpringNewY              ; 스프링 새 Y
	lda	SpringX,x               ; 스프링 X, $FF = 빈 자리
	sta	SpringNewX              ; 비트 7 = 떨어지는 중
	lda	SpringShift,x           ; 스프링 위상
	sta	SpringNewShift          ; 스프링 새 위상
	lda	SpringStep,x            ; 궤적 스텝
	sta	SpringNewStep           ; 튀는 궤적 표의 위치 0~26
	lda	SpringPath,x            ; 궤적 종류
	sta	SpringNewPath           ; 궤적 종류 0~2
	lda	SpringNewX
	bmi	SpringFallJmp
	lda	FrameCnt                ; 프레임 카운터(난수에도 섞는다)
	clc
	adc	PieSpawnTimer           ; 파이 생성 간격(스프링 그림 전환에도 사용)
	clc
	adc	RndSeed                 ; 난수 씨앗(더하기만 하는 간단한 난수)
	sta	RndSeed                 ; 난수 갱신
	and	#$01
	clc
	adc	#$1E
	sta	SprW
	lda	SpringNewX
	cmp	SprW                    ; 이 열을 넘으면 떨어지기 시작
	bcc	SpringBounce
	ora	#$80
	sta	SpringNewX
; 떨어지는 처리로
SpringFallJmp:
	jmp	SpringFall

; 튀는 궤적을 한 스텝 진행한다. 27스텝이 한 번 튀는 동작이다
SpringBounce:
	inc	SpringNewStep
	lda	SpringNewStep
	cmp	#$1B
	bne	SpringPathStep
	jsr	SpringSound             ; 바닥에 닿는 순간 소리
	lda	#$00
	sta	SpringNewStep
; 이번 스텝의 가로, 세로 이동량을 읽는다
SpringPathStep:
	ldx	SpringNewPath
	clc                         ; 궤적 종류 x 27 + 스텝
	adc	SpringPathOfs,x         ; 궤적 3벌이 표에서 시작하는 위치
	tax
	lda	SpringDY,x              ; 세로
	sta	SpringDYLeft            ; 이번 스텝에 남은 세로 이동량
	lda	SpringDX,x              ; 튀는 궤적 3벌 x 27스텝, 가로
	sta	SpringDXLeft            ; 이번 스텝에 남은 가로 이동량
; 세로 이동을 1줄씩
SpringStepY:
	lda	SpringDYLeft
	and	#$7F                    ; 색 비트(비트 7)는 빼고 비교한다
	beq	SpringStepX
	jsr	SpringMoveRow           ; 세로 1줄
	jmp	SpringStepY

; 가로 이동을 2픽셀씩
SpringStepX:
	lda	SpringDXLeft
	beq	SpringPoseJmp
	jsr	SpringMovePix           ; 가로 2픽셀
	jmp	SpringStepX

; 그림 고르기로
SpringPoseJmp:
	jmp	SpringPickPose

; ----------------------------------------------------------------------
; 세로 1줄. SpringDYLeft 의 비트 7이 1이면 아래로
; ----------------------------------------------------------------------
SpringMoveRow:
	dec	SpringDYLeft            ; 이번 스텝에 남은 세로 이동량
	lda	SpringDYLeft
	bmi	SpringMoveDown
	dec	SpringNewY              ; 스프링 새 Y
	rts

; 한 줄 아래로
SpringMoveDown:
	inc	SpringNewY
	rts

; ----------------------------------------------------------------------
; 가로 1스텝(2픽셀) 오른쪽
; ----------------------------------------------------------------------
SpringMovePix:
	inc	SpringNewShift          ; 스프링 새 위상
	lda	SpringNewShift
	cmp	#$04                    ; 바이트 경계를 넘었나
	beq	SpringMoveByte
	cmp	#$07
	bne	SpringMovePixDone
	lda	#$00
	sta	SpringNewShift
; 한 바이트 오른쪽
SpringMoveByte:
	inc	SpringNewX              ; 비트 7 = 떨어지는 중
; 남은 가로 이동량을 1 줄인다
SpringMovePixDone:
	dec	SpringDXLeft            ; 이번 스텝에 남은 가로 이동량
	rts

; 오른쪽 끝에서 떨어진다. 화면 밖으로 나가면 지운다
SpringFall:
	lda	SpringNewY              ; 스프링 새 Y
	cmp	#$A7                    ; 화면 아래로 나갔나
	bcc	SpringFallStep
	sta	DrawRow
	lda	SpringNewX
	and	#$7F                    ; 색 비트(비트 7)는 빼고 비교한다
	sta	DrawCol
	lda	#$10
	sta	SprH                    ; 높이 16줄
	lda	#$03
	sta	SprW                    ; 너비 3바이트
	ldx	SpringNewShift
	lda	Ofs48Lo,x               ; 위상별 그림 오프셋
	sta	PtrA
	ldy	SpringIdx               ; 처리 중인 스프링 번호
	lda	SpringPose,y            ; 스프링 그림: 0 납작, 1 늘어남
	asl	a
	clc
	adc	Ofs48Hi,x               ; 오프셋 상위 바이트
	clc
	adc	#>Ovl_Spring
	sta	PtrA+1
	jsr	DrawSprite              ; XOR 로 그린다(이미 있으면 지워진다)
	dec	SpringCount             ; 화면에 있는 스프링 수
	ldx	SpringIdx
	lda	#$FF
	sta	SpringX,x               ; 자리를 비운다
	sta	SpringShift,x           ; 스프링 위상
	jmp	NextSpring

; 두 줄 내려가고, 24번마다 그림을 바꾼다
SpringFallStep:
	inc	SpringNewY              ; 2줄씩 떨어진다
	inc	SpringNewY
	inc	PieSpawnTimer           ; 파이 생성 간격(스프링 그림 전환에도 사용)
	lda	PieSpawnTimer
	cmp	#$18
	bne	SpringFallDraw
	lda	#$00
	sta	PieSpawnTimer           ; 생성 타이머 초기화
	lda	#$01
	eor	SpringNewPose           ; 0 납작, 1 늘어남
	sta	SpringNewPose
; 그리기로
SpringFallDraw:
	jmp	DrawSpringMove

; 튀는 중간 구간에서는 늘어난 그림을 쓴다
SpringPickPose:
	lda	SpringNewStep           ; 튀는 궤적 표의 위치 0~26
	cmp	#$07
	bcc	SpringPoseFlat
	cmp	#$13
	bcs	SpringPoseFlat
	lda	#$01
	sta	SpringNewPose
	jmp	DrawSpringMove

; 나머지 구간은 납작한 그림
SpringPoseFlat:
	lda	#$00
	sta	SpringNewPose
	jmp	DrawSpringMove

