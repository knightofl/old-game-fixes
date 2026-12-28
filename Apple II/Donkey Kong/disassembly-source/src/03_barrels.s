; ==========================================================================
; 통 (스테이지 0)
; ==========================================================================
; 통은 BarrelX/Y/Shift/Fall 배열로 관리한다. 레벨에 따라 최대 4~6개다.
; 통 하나의 처리 순서: 층 번호로 방향 결정 -> 바로 아래 화면 확인 -> 떨어지기,
; 사다리 타기, 구르기 중 하나 -> 옛 그림 지우고 새 그림 그리기

; ----------------------------------------------------------------------
; 통 처리 전체: 콩이 던지는 때를 정하고, 새 통을 만들고, 모든 통을 한 번씩 굴린다.
; ----------------------------------------------------------------------
UpdateBarrels:
	lda	#$00
	sta	BarrelIdx               ; 처리 중인 통 번호
	sta	BarrelPass              ; 한 프레임 안의 반복 번호
	lda	FrameCnt                ; 프레임 카운터(난수에도 섞는다)
	bne	TrySpawnBarrel
	lda	KongAnim                ; 콩 동작 단계, 0 = 쉬는 중
	bne	GoKongThrow
	lda	FrameHi                 ; FrameCnt 가 넘칠 때마다 증가
	and	#$01
	bne	TrySpawnBarrel
	ldx	CurPlayer               ; 현재 플레이어 0/1
	lda	Level,x                 ; 현재 플레이어의 레벨
	tax
	lda	WildPathTbl,x           ; 레벨별 특수 통 경로
	sta	WildPath                ; 특수 통 경로 0/1
	lda	FrameHi
	beq	TryWildBarrel
	lda	WildPath
	eor	#$01                    ; FrameHi 가 0 이 아니면(시간이 지나면) 경로를 뒤집는다
	sta	WildPath
; 특수 통을 하나 만들 때가 되었다
TryWildBarrel:
	jsr	SpawnWildBarrel
; 통 수가 최대보다 적으면 새 통을 던질지 정한다
TrySpawnBarrel:
	ldx	CurPlayer
	lda	Level,x                 ; 현재 플레이어의 레벨
	tax
	lda	BarrelCount             ; 화면에 있는 통 수
	cmp	BarrelMax,x             ; 레벨별 최대 통 수
	bcs	BarrelLoopStart
	lda	BarrelMax,x
	sta	TileColor
	lda	FrameParity             ; 0/1 반복
	bne	BarrelTimer
	lda	SpawnTimer              ; 통, 불덩이, 스프링 생성 간격
	cmp	BarrelRate,x            ; 레벨별 통 간격
	bcc	SpawnBarrelRandom
	jmp	GoKongThrow

; 1/32 확률로 일찍 던진다
SpawnBarrelRandom:
	lda	FrameCnt
	clc
	adc	RndSeed                 ; 난수 씨앗(더하기만 하는 간단한 난수)
	sta	RndSeed                 ; 난수 갱신
	and	#$1F
	bne	BarrelTimer
; 콩의 던지기 동작을 한 단계 진행한다
GoKongThrow:
	jmp	KongThrowAnim

; 콩의 던지기 동작이 끝나면 빈 자리를 찾아 통을 놓는다
ReleaseBarrel:
	ldx	#$00                    ; 던지기 동작이 끝난 뒤 여기로 온다
; 빈 자리 찾기
ReleaseFindSlot:
	lda	BarrelX,x               ; 통 X, $FF = 빈 자리, $FE = 특수 통이 예약한 자리
	cmp	#$FF                    ; 빈 자리인가
	beq	ReleaseSlotFound
	inx
	cpx	TileColor
	bne	ReleaseFindSlot
	jmp	BarrelTimer             ; 빈 자리가 없다

; 난수로 출발 열을 고른다
ReleaseSlotFound:
	lda	FrameCnt
	eor	PaddleY                 ; 조이스틱 세로 값(>= $6E 위, < $50 아래)
	clc
	adc	RndSeed
	sta	RndSeed                 ; 난수 갱신
	and	#$07
	bne	ReleaseCol14
	lda	#$13                    ; 열 $13 또는 $14 에서 출발
	jmp	ReleaseInit

; 7/8 확률로 열 $14
ReleaseCol14:
	lda	#$14
; 새 통을 초기화하고 그린다
ReleaseInit:
	sta	BarrelX,x
	sta	DrawCol
	lda	#$1F
	sta	BarrelY,x               ; 통 Y
	sta	DrawRow
	lda	#$00
	sta	BarrelShift,x           ; 통 위상 0~6
	sta	BarrelFall,x            ; 0 이 아니면 떨어지는 중
	lda	#$08
	sta	SprH                    ; 높이 8줄
	lda	#$03
	sta	SprW                    ; 너비 3바이트
	lda	#<Ovl_Barrel            ; 그림: 통
	sta	PtrA
	lda	#>Ovl_Barrel
	sta	PtrA+1
	jsr	DrawSprite              ; XOR 로 그린다(이미 있으면 지워진다)
	inc	BarrelCount             ; 화면에 있는 통 수
	lda	#$00
	sta	SpawnTimer              ; 생성 타이머 초기화
; 새 통 없이 이동으로
BarrelLoopStart:
	jmp	BarrelLoop

; 다음 통까지의 시간을 센다
BarrelTimer:
	inc	SpawnTimer
	jmp	BarrelLoop

; ----------------------------------------------------------------------
; 통 1개 이동. BarrelDir: 0 왼쪽, 1 오른쪽(층 높이로 결정)
; ----------------------------------------------------------------------
MoveBarrel:
	ldx	BarrelIdx               ; 처리 중인 통 번호
	lda	BarrelY,x               ; 통 Y
	sta	SprW
	ldx	#$00
; 통의 줄 번호로 몇 층인지 찾는다
BarrelFindFloor:
	lda	SprW
	cmp	FloorLimitY,x           ; 통이 있는 층을 가르는 줄
	bcc	BarrelCheckFloor
	inx
	cpx	#$04
	bne	BarrelFindFloor
; 층에 따라 방향을 정하고, 통 바로 아래 화면을 읽는다
BarrelCheckFloor:
	lda	FloorDir,x              ; 층별 통이 구르는 방향
	sta	BarrelDir               ; 통 방향: 0 왼쪽, 1 오른쪽
	ldx	BarrelIdx
	lda	BarrelY,x
	clc
	adc	#$08
	tay
	lda	BarrelX,x               ; 통 X, $FF = 빈 자리, $FE = 특수 통이 예약한 자리
	clc
	adc	#$01
	sta	DrawCol
	jsr	SetRowPtr               ; PtrB = 화면 주소
	lda	(PtrB),y                ; 통 바로 아래 화면
	and	#$7F                    ; 색 비트(비트 7)는 빼고 비교한다
	bne	BarrelOnFloor
; 공중이다. 1줄 떨어뜨린다
BarrelFallOne:
	ldx	BarrelIdx
	lda	BarrelY,x
	clc
	adc	#$01                    ; 1줄 아래로
	sta	BarrelNewY              ; 통 새 Y
; 떨어지는 동안에는 가로로 움직이지 않는다
BarrelFalling:
	inc	BarrelFall,x            ; 0 이 아니면 떨어지는 중
	lda	BarrelX,x
	sta	BarrelNewX              ; 통 새 X
	lda	BarrelShift,x           ; 통 위상 0~6
	sta	BarrelNewShift          ; 통 새 위상
	jmp	DrawBarrelMove

; 아래에 뭔가 있다. 떨어지던 중이면 진짜 바닥인지 색으로 확인한다
BarrelOnFloor:
	sta	SprW
	ldx	BarrelIdx
	lda	BarrelFall,x
	beq	BarrelTryLadder
	lda	BarrelX,x
	and	#$01
	tax
	lda	FloorPixel,x            ; 바닥 색이 아니면 계속 떨어진다
	cmp	SprW
	bne	BarrelFallOne
	ldx	BarrelIdx
	lda	#$00
	sta	BarrelFall,x
; 구르기로
BarrelRollJmp:
	jmp	BarrelRoll

; 사다리 위라면 난이도별 확률로 사다리를 타고 내려간다. 마리오가 통의 뒤쪽에 있을 때만 내려간다
BarrelTryLadder:
	ldx	BarrelIdx
	lda	BarrelY,x
	sta	SprW
	ldx	#$00
; 사다리 표를 찾기 위해 층 번호를 다시 구한다
BarrelLadFloor:
	lda	SprW
	cmp	FloorLimitY,x
	bcc	BarrelLadPick
	inx
	cpx	#$04
	bne	BarrelLadFloor
; 왼쪽 끝 근처에서는 사다리를 타지 않는다
BarrelLadPick:
	stx	TileColor
	ldx	BarrelIdx
	lda	BarrelX,x
	cmp	#$03
	bcc	BarrelRollJmp
	sta	SprW
	ldx	TileColor
	lda	BarrelLadderOfs,x       ; 층별로 BarrelLadderX 에서 시작하는 위치
	tax
	ldy	#$00
; 이 층의 사다리 3개와 열을 비교한다
BarrelLadLoop:
	lda	BarrelLadderX,x         ; 통이 내려갈 수 있는 사다리, 층마다 3개($F0 = 없음)
	cmp	#$28
	bcs	BarrelLadNext
	cmp	SprW
	beq	BarrelLadRandom
; 다음 사다리
BarrelLadNext:
	inx
	iny
	cpy	#$03
	bne	BarrelLadLoop
	jmp	BarrelRoll

; 사다리 위에 있다. 확률로 내려갈지 정한다
BarrelLadRandom:
	lda	FrameCnt                ; 프레임 카운터(난수에도 섞는다)
	and	#$0F
	clc
	adc	RndSeed                 ; 난수 씨앗(더하기만 하는 간단한 난수)
	clc
	adc	SpawnTimer              ; 통, 불덩이, 스프링 생성 간격
	sta	RndSeed                 ; 난수 갱신
	and	#$1F                    ; 난수 0~31
	sta	TmpA9
	ldx	CurPlayer               ; 현재 플레이어 0/1
	lda	Level,x                 ; 현재 플레이어의 레벨
	tax
	lda	TmpA9
	cmp	BarrelLadProb,x         ; 레벨별 확률
	bcs	BarrelRoll
; 마리오가 통이 구르는 쪽에 있으면 계속 구른다
BarrelLadCmp:
	lda	BarrelDir               ; 통 방향: 0 왼쪽, 1 오른쪽
	beq	BarrelLadCmpR
	lda	MarioX                  ; 마리오 현재 X
	ldx	BarrelIdx               ; 처리 중인 통 번호
	cmp	BarrelX,x               ; 통 X, $FF = 빈 자리, $FE = 특수 통이 예약한 자리
	bcs	BarrelRoll
	jmp	BarrelLadGo

; 왼쪽으로 구르는 통도 같은 방식으로 비교한다
BarrelLadCmpR:
	lda	MarioX
	ldx	BarrelIdx
	cmp	BarrelX,x
	bcc	BarrelRoll
; 사다리를 타기로 했다. 5줄 내려 떨어지는 상태로 만든다
BarrelLadGo:
	ldx	BarrelIdx
	lda	BarrelX,x
	cmp	#$03
	bcc	BarrelRoll
	cmp	#$28
	bcs	BarrelRoll
	lda	BarrelY,x               ; 통 Y
	clc
	adc	#$05
	sta	BarrelNewY              ; 통 새 Y
	jmp	BarrelFalling

; 평평하게 구른다. 먼저 다른 통과 겹치는지 본다
BarrelRoll:
	ldx	BarrelIdx
	lda	BarrelShift,x           ; 통 위상 0~6
	sta	BarrelNewShift          ; 통 새 위상
	lda	BarrelY,x
	sta	BarrelNewY
	lda	BarrelX,x
	sta	BarrelNewX              ; 통 새 X
	ldx	CurPlayer
	lda	Level,x                 ; 현재 플레이어의 레벨
	tax
	lda	BarrelMax,x             ; 레벨별 최대 통 수
	sta	SprW
	ldx	#$00
; 다른 통과 너무 가까우면 바로 위 높이로 맞춰 겹쳐 떨어지지 않게 한다
BarrelOverlap:
	cpx	BarrelIdx
	beq	BarrelOverlapNext
	lda	BarrelX,x
	cmp	#$FE                    ; 특수 통이 예약한 자리인가
	bcs	BarrelOverlapNext
	sta	TileColor
	dec	TileColor
	ldy	#$00
; 열이 3칸 안에서 겹치는가
BarrelOverlapX:
	lda	BarrelNewX
	cmp	TileColor
	beq	BarrelOverlapY
	inc	TileColor
	iny
	cpy	#$03
	bne	BarrelOverlapX
; 다음 통과 비교
BarrelOverlapNext:
	inx
	cpx	SprW
	bne	BarrelOverlap
	jmp	BarrelStep

; 그 통이 4~9줄 아래에 있으면 바로 1줄 위 높이로 맞춘다
BarrelOverlapY:
	lda	BarrelNewY              ; 통 새 Y
	clc
	adc	#$03
	cmp	BarrelY,x               ; 통 Y
	bcs	BarrelOverlapNext
	clc
	adc	#$06
	cmp	BarrelY,x
	bcc	BarrelOverlapNext
	lda	BarrelY,x
	sec
	sbc	#$01                    ; 그 통의 1줄 위
	sta	BarrelNewY
; 방향에 따라 2픽셀 움직인다
BarrelStep:
	lda	BarrelDir               ; 통 방향: 0 왼쪽, 1 오른쪽
	bne	BarrelStepR
	dec	BarrelNewShift          ; 통 새 위상
	lda	BarrelNewShift
	cmp	#$FF                    ; 위상 0 아래로 내려갔나
	bne	BarrelStepLChk
	lda	#$06
	sta	BarrelNewShift
; 한 바이트 왼쪽
BarrelStepLByte:
	dec	BarrelNewX              ; 통 새 X
	lda	BarrelNewX
	cmp	#$D0
	bcc	BarrelStepLDone
	lda	#$00
	sta	BarrelNewX
; 왼쪽 끝을 넘으면 0 에 묶는다
BarrelStepLDone:
	jmp	DrawBarrelMove

; 바이트 경계인지 확인
BarrelStepLChk:
	cmp	#$03
	beq	BarrelStepLByte
	jmp	DrawBarrelMove

; 오른쪽으로 2픽셀
BarrelStepR:
	inc	BarrelNewShift
	lda	BarrelNewShift
	cmp	#$07                    ; 위상 끝(6)을 넘었나
	bne	BarrelStepRChk
	lda	#$00
	sta	BarrelNewShift
; 한 바이트 오른쪽
BarrelStepRByte:
	inc	BarrelNewX
	lda	BarrelNewX
	cmp	#$27
	bcc	BarrelStepRDone
	lda	#$25
	sta	BarrelNewX
; 오른쪽 끝 열에 묶는다
BarrelStepRDone:
	jmp	DrawBarrelMove

; 바이트 경계인지 확인
BarrelStepRChk:
	cmp	#$04
	beq	BarrelStepRByte
	jmp	DrawBarrelMove

; 특수 통이 예약한 자리는 건너뛴다
BarrelSkip:
	jmp	NextBarrel

; 옛 위치와 새 위치를 한꺼번에 XOR
DrawBarrelMove:
	ldx	BarrelIdx               ; 처리 중인 통 번호
	lda	BarrelX,x               ; 통 X, $FF = 빈 자리, $FE = 특수 통이 예약한 자리
	cmp	#$FE                    ; 특수 통이 예약한 자리인가
	beq	BarrelSkip
	lda	BarrelShift,x           ; 통 위상 0~6
	cmp	#$FF
	beq	BarrelSkip
	tax
	lda	Ofs24,x                 ; 위상별 그림 오프셋
	clc
	adc	#<Ovl_Barrel            ; 그림: 통
	sta	PtrOld
	lda	#$00
	adc	#>Ovl_Barrel
	sta	PtrOld+1
	ldx	BarrelNewShift
	lda	Ofs24,x                 ; 위상별 그림 오프셋
	clc
	adc	#<Ovl_Barrel            ; 그림: 통
	sta	PtrNew
	lda	#$00
	adc	#>Ovl_Barrel
	sta	PtrNew+1
	lda	#$08
	sta	SprH                    ; 높이 8줄
	ldx	BarrelIdx               ; 처리 중인 통 번호
	lda	BarrelY,x               ; 통 Y
	sta	DrawRow
	lda	BarrelNewY              ; 통 새 Y
	sta	DrawRow2
	ldx	#$00
; 한 줄: 옛 위치와 새 위치의 화면 주소를 구한다
DrawBarrelRow:
	ldy	DrawRow
	lda	HiresLo,y               ; 이 줄의 화면 주소
	clc
	ldx	BarrelIdx
	adc	BarrelX,x               ; 통 X, $FF = 빈 자리, $FE = 특수 통이 예약한 자리
	sta	PtrB
	lda	HiresHi,y
	sta	PtrB+1
	lda	#$03
	sta	ColCnt
	ldx	#$00
	ldy	DrawRow2
	lda	HiresLo,y               ; 이 줄의 화면 주소
	clc
	adc	BarrelNewX              ; 통 새 X
	sta	PtrA
	lda	HiresHi,y
	sta	PtrA+1
	ldy	#$00
; 한 바이트: 옛 그림을 지우고 새 그림을 그린다
DrawBarrelByte:
	lda	(PtrOld,x)
	eor	(PtrB),y                ; 화면과 XOR
	sta	(PtrB),y
	lda	(PtrNew,x)
	eor	(PtrA),y
	sta	(PtrA),y
	inc	PtrOld
	bne	DrawBarrelInc
	inc	PtrOld+1
; 새 그림 주소의 상위 바이트 올림
DrawBarrelInc:
	inc	PtrNew
	bne	DrawBarrelNext
	inc	PtrNew+1
; 다음 바이트, 다음 줄. 끝나면 새 위치를 현재 위치로 저장한다
DrawBarrelNext:
	iny
	dec	ColCnt
	bne	DrawBarrelByte
	inc	DrawRow
	inc	DrawRow2
	dec	SprH
	bne	DrawBarrelRow
	lda	BarrelNewY
	ldx	BarrelIdx
	sta	BarrelY,x
	lda	BarrelNewShift          ; 통 새 위상
	sta	BarrelShift,x           ; 통 위상 0~6
	lda	BarrelNewX
	sta	BarrelX,x
	lda	BarrelY,x
	cmp	#$96                    ; 맨 아래층
	bcc	NextBarrel
	lda	BarrelNewX
	cmp	#$03                    ; 왼쪽 끝에 닿으면 사라진다
	bcs	NextBarrel
	sta	DrawCol
	ldx	BarrelIdx
	lda	#$FF
	sta	BarrelX,x               ; 자리를 비운다
	sta	BarrelY,x
	sta	BarrelShift,x           ; 통 위상 0~6
	lda	#$08
	sta	SprH                    ; 높이 8줄
	lda	#$03
	sta	SprW                    ; 너비 3바이트
	lda	BarrelNewY              ; 통 새 Y
	sta	DrawRow
	ldx	BarrelNewShift          ; 통 새 위상
	lda	Ofs24,x                 ; 위상별 그림 오프셋
	clc
	adc	#<Ovl_Barrel            ; 그림: 통
	sta	PtrA
	lda	#$00
	adc	#>Ovl_Barrel
	sta	PtrA+1
	jsr	DrawSprite              ; XOR 로 그린다(이미 있으면 지워진다)
; 맨 아래층 왼쪽 끝에서 통을 지운다
BarrelGone:
	dec	BarrelCount             ; 화면에 있는 통 수
; 다음 통으로
NextBarrel:
	inc	BarrelIdx               ; 처리 중인 통 번호
; 최대 통 수만큼 되풀이한다
BarrelLoop:
	ldx	BarrelIdx
	ldy	CurPlayer               ; 현재 플레이어 0/1
	lda	Level,y                 ; 난이도용 레벨(최대 5)
	tay
	lda	BarrelMax,y             ; 레벨별 최대 통 수
	sta	SprW
	inc	SprW
	cpx	SprW
	beq	BarrelPassDone
	lda	BarrelX,x               ; 통 X, $FF = 빈 자리, $FE = 특수 통이 예약한 자리
	cmp	#$FF                    ; $FF 빈 자리
	beq	NextBarrel
; 예약된 자리도 건너뛴다
BarrelLoopChk:
	cmp	#$FE                    ; $FE 특수 통이 예약한 자리
	beq	NextBarrel
	jmp	MoveBarrel

; FrameParity 가 0인 프레임에는 한 번 더 돌린다(2프레임에 3번 이동)
BarrelPassDone:
	lda	#$00
	sta	BarrelIdx
	inc	FrameCnt                ; 프레임 카운터(난수에도 섞는다)
	lda	FrameParity             ; 0/1 반복
	bne	UpdateBarrelsRts
	inc	BarrelPass              ; 한 프레임 안의 반복 번호
	lda	BarrelPass
	cmp	#$02
	beq	UpdateBarrelsRts
	ldx	BarrelCount
	lda	BarrelDelay,x           ; 통 수에 따른 지연
	jsr	WAIT                    ; 모니터 지연 루틴
; 두 번째 이동
BarrelAgain:
	jmp	MoveBarrel

UpdateBarrelsRts:
	rts
