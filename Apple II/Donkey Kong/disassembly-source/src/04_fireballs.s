; ==========================================================================
; 돌아다니는 불덩이 (스테이지 1, 2)
; ==========================================================================
; 리벳과 엘리베이터 스테이지에서 돌아다니는 불덩이다. 최대 5개(엘리베이터는 2개).
; 층 위를 걷다가 사다리를 만나면 난수와 마리오의 높이로 오르내릴지 정한다.
; 마리오가 망치를 들고 있으면 파란 그림으로 바뀐다.

; ----------------------------------------------------------------------
; 불덩이 생성과 이동. 마리오가 망치를 들면 파란색(먹을 수 있는 상태) 그림으로 바뀐다.
; ----------------------------------------------------------------------
UpdateFireballs:
	lda	#$00
	sta	FbIdx                   ; 처리 중인 불덩이 번호
	ldx	Stage                   ; 스테이지 종류: 0 통, 1 리벳, 2 엘리베이터, 3 컨베이어
	lda	FbCount                 ; 불덩이 수
	cmp	FbMax,x                 ; 스테이지별 최대 불덩이 수
	beq	FbSpawnSkip
	lda	SpawnTimer              ; 통, 불덩이, 스프링 생성 간격
	cmp	FbRate,x                ; 레벨별 불덩이 간격
	bcc	FbSpawnSkip
	lda	#$00
	sta	SpawnTimer              ; 생성 타이머 초기화
	ldx	#$00
; 빈 자리 찾기
FbFindSlot:
	lda	FbX,x                   ; 불덩이 X, $FF = 빈 자리
	cmp	#$FF                    ; 빈 자리인가
	beq	FbSpawn
	inx
	cpx	#$05
	bne	FbFindSlot
; 이번에는 만들지 않는다
FbSpawnSkip:
	jmp	FbLoopStart

; 마리오 위치를 보고 나올 쪽을 정한다
FbSpawn:
	lda	#$10
	sta	SprH                    ; 높이 16줄
	lda	#$03
	sta	SprW
	lda	#$FF
	sta	FbLadder,x              ; 타고 있는 사다리, $FF = 없음
	lda	MarioX                  ; 마리오 현재 X
	cmp	#$13                    ; 마리오가 있는 쪽의 반대편에서 나온다
	bcc	FbSpawnRight
	lda	#$00
	sta	FbShift,x               ; 불덩이 위상
	sta	FbBlue,x                ; 지금 파란색으로 그려져 있으면 1
	sta	FbClimb,x               ; 1 위로, 2 아래로
	lda	#$06
	sta	FbX,x
	sta	DrawCol
	lda	#$01
	jmp	FbSpawnInit

; 오른쪽(열 $20)에서 나온다
FbSpawnRight:
	lda	#$20
	sta	FbX,x
	sta	DrawCol
	lda	#$00
	sta	FbShift,x
	sta	FbBlue,x
	sta	FbClimb,x
; 방향에 맞는 그림과 난수로 고른 층에 놓는다
FbSpawnInit:
	sta	FbDir,x                 ; 방향
	asl	a
	clc
	adc	#>Ovl_Fire
	sta	PtrA+1
	lda	#<Ovl_Fire              ; 그림: 불(스테이지 1, 2 에서는 불덩이)
	sta	PtrA
	lda	FrameCnt                ; 프레임 카운터(난수에도 섞는다)
	clc
	adc	RndSeed                 ; 난수 씨앗(더하기만 하는 간단한 난수)
	sta	RndSeed                 ; 난수 갱신
	and	#$03
	tay
	lda	FbSpawnY,y              ; 불덩이가 나오는 층 4곳의 줄
	sta	FbY,x                   ; 불덩이 Y
	sta	DrawRow
	tya
	sta	FbFloor,x               ; 불덩이가 있는 층
	inc	FbCount
	jsr	DrawSprite              ; XOR 로 그린다(이미 있으면 지워진다)
; 생성 타이머를 올리고 이동으로
FbLoopStart:
	inc	SpawnTimer
	jmp	FbLoop

; 이 자리는 그리지 않는다
FbSkip:
	jmp	NextFb

; 불덩이 이동 그리기: PtrOld = 옛 그림, PtrNew = 새 그림
DrawFbMove:
	ldx	FbIdx
	lda	FbBlue,x
	tay
	lda	FbShift,x
	cmp	#$FF
	beq	FbSkip
	tax
	lda	Ofs48Lo,x               ; 위상별 그림 오프셋
	clc
	adc	FbSprLo,y
	sta	PtrOld
	lda	FbSprHi,y
	sta	PtrOld+1
	ldy	FbIdx                   ; 처리 중인 불덩이 번호
	lda	FbDir,y                 ; 0 왼쪽, 1 오른쪽
	adc	PtrOld+1
	clc
	adc	FbDir,y
	clc
	adc	Ofs48Hi,x               ; 오프셋 상위 바이트
	sta	PtrOld+1
	ldx	FbNewShift              ; 불덩이 새 위상
	ldy	HasHammer               ; 망치를 들었으면 1. 불덩이 루틴도 그림 색 선택에 쓴다
	lda	Ofs48Lo,x               ; 위상별 그림 오프셋
	clc
	adc	FbSprLo,y
	sta	PtrNew
	lda	FbNewDir                ; 방향 x 2 페이지 -> 오른쪽 그림
	adc	FbSprHi,y
	clc
	adc	FbNewDir
	clc
	adc	Ofs48Hi,x               ; 오프셋 상위 바이트
	sta	PtrNew+1
	lda	#$10
	sta	SprH                    ; 높이 16줄
	ldx	FbIdx
	lda	FbY,x                   ; 불덩이 Y
	sta	DrawRow
	lda	FbNewY                  ; 불덩이 새 Y
	sta	DrawRow2
; 한 줄: 옛 위치와 새 위치의 화면 주소를 구한다
DrawFbRow:
	ldy	DrawRow
	lda	HiresLo,y               ; 이 줄의 화면 주소
	clc
	ldx	FbIdx
	adc	FbX,x                   ; 불덩이 X, $FF = 빈 자리
	sta	PtrB
	lda	HiresHi,y
	sta	PtrB+1
	lda	#$03
	sta	ColCnt
	ldx	#$00
	ldy	DrawRow2
	lda	HiresLo,y               ; 이 줄의 화면 주소
	clc
	adc	FbNewX                  ; 불덩이 새 X
	sta	PtrA
	lda	HiresHi,y
	sta	PtrA+1
	ldy	#$00
; 한 바이트: 옛 그림을 지우고 새 그림을 그린다
DrawFbByte:
	lda	(PtrOld,x)
	eor	(PtrB),y                ; 화면과 XOR
	sta	(PtrB),y
	lda	(PtrNew,x)
	eor	(PtrA),y
	sta	(PtrA),y
	inc	PtrOld
	bne	DrawFbInc
	inc	PtrOld+1
; 새 그림 주소의 상위 바이트 올림
DrawFbInc:
	inc	PtrNew
	bne	DrawFbNext
	inc	PtrNew+1
; 다음 바이트, 다음 줄. 끝나면 새 위치를 현재 위치로 저장한다
DrawFbNext:
	iny
	dec	ColCnt
	bne	DrawFbByte
	inc	DrawRow
	inc	DrawRow2
	dec	SprH
	bne	DrawFbRow
	lda	FbNewY                  ; 불덩이 새 Y
	ldx	FbIdx                   ; 처리 중인 불덩이 번호
	sta	FbY,x                   ; 불덩이 Y
	lda	FbNewShift              ; 불덩이 새 위상
	sta	FbShift,x               ; 불덩이 위상
	lda	FbNewX                  ; 불덩이 새 X
	sta	FbX,x                   ; 불덩이 X, $FF = 빈 자리
	lda	FbNewDir                ; 불덩이 새 방향
	sta	FbDir,x                 ; 0 왼쪽, 1 오른쪽
	lda	HasHammer               ; 망치를 들었으면 1. 불덩이 루틴도 그림 색 선택에 쓴다
	sta	FbBlue,x                ; 지금 파란색으로 그려져 있으면 1
; 다음 불덩이
NextFb:
	inc	FbIdx
; 스테이지별 최대 수까지 되풀이한다
FbLoop:
	lda	FbIdx
	ldx	Stage                   ; 스테이지 종류: 0 통, 1 리벳, 2 엘리베이터, 3 컨베이어
	cmp	FbMax,x                 ; 스테이지별 최대 불덩이 수
	beq	UpdateFireballsRts
	tax
	lda	FbX,x
	cmp	#$FF                    ; 빈 자리인가
	beq	NextFb
	jmp	MoveFb

UpdateFireballsRts:
	rts

; ----------------------------------------------------------------------
; 불덩이 1개 이동. 사다리에 있으면 오르내리고, 아니면 걷는다
; ----------------------------------------------------------------------
MoveFb:
	ldx	FbIdx                   ; 처리 중인 불덩이 번호
	lda	FbY,x                   ; 불덩이 Y
	sta	FbNewY                  ; 불덩이 새 Y
	lda	FbShift,x               ; 불덩이 위상
	sta	FbNewShift              ; 불덩이 새 위상
	lda	FbX,x                   ; 불덩이 X, $FF = 빈 자리
	sta	FbNewX                  ; 불덩이 새 X
	lda	FbDir,x                 ; 0 왼쪽, 1 오른쪽
	sta	FbNewDir                ; 불덩이 새 방향
	lda	FbLadder,x              ; 타고 있는 사다리, $FF = 없음
	cmp	#$FF
	beq	FbTryLadder
	lda	FbClimb,x               ; 1 위로, 2 아래로
	beq	FbTryLadder
	cmp	#$02
	beq	FbClimbDown
	dec	FbNewY
	lda	FbLadder,x
	ldx	Stage                   ; 스테이지 종류: 0 통, 1 리벳, 2 엘리베이터, 3 컨베이어
	clc
	adc	LadderBase,x            ; 스테이지별 사다리 표의 시작 위치
	tax
	lda	FbNewY
	cmp	LadderTopY,x            ; 사다리 위 끝에 섰을 때의 MarioY. 스테이지마다 16칸, $FF = 없음
	bne	FbDraw
; 사다리 꼭대기에 닿았다. 층 번호를 고친다
FbClimbUpEnd:
	ldx	FbIdx
	dec	FbFloor,x               ; 불덩이가 있는 층
; 사다리에서 내린다
FbClimbEnd:
	lda	#$FF
	sta	FbLadder,x
	lda	#$00
	sta	FbClimb,x
; 그리기로
FbDraw:
	jmp	DrawFbMove

; 한 줄 아래로. 사다리 끝에 닿았는지 확인한다
FbClimbDown:
	inc	FbNewY
	lda	FbLadder,x
	ldx	Stage
	clc
	adc	LadderBase,x
	tax
	lda	FbNewY
	cmp	LadderBotY,x            ; 사다리 아래 끝에 섰을 때의 MarioY
	bne	FbDraw
	ldx	FbIdx
	inc	FbFloor,x
	jmp	FbClimbEnd

; 사다리를 타지 않는다
FbNoLadder:
	jmp	FbWalk

; 같은 열에 사다리가 있으면 난수와 마리오의 높이를 보고 탈지 정한다
FbTryLadder:
	lda	FrameCnt                ; 프레임 카운터(난수에도 섞는다)
	clc
	adc	RndSeed                 ; 난수 씨앗(더하기만 하는 간단한 난수)
	clc
	adc	SpawnTimer              ; 통, 불덩이, 스프링 생성 간격
	sta	RndSeed                 ; 난수 갱신
	and	#$03
	bne	FbNoLadder
	ldx	FbIdx
	lda	FbX,x
	sta	SprW
	ldx	Stage
	lda	LadderBase,x
	tax
	ldy	#$00
; 사다리 16개와 열을 비교한다
FbLadLoop:
	lda	LadderX,x               ; 사다리의 MarioX
	cmp	SprW
	beq	FbLadHit
; 다음 사다리
FbLadNext:
	inx
	iny
	cpy	#$10
	bne	FbLadLoop
	jmp	FbWalk

; 열이 같다. 위 끝인지 아래 끝인지 확인한다
FbLadHit:
	stx	TileColor
	ldx	FbIdx
	lda	FbY,x
	ldx	TileColor
	cmp	LadderTopY,x            ; 사다리 위 끝에 섰을 때의 MarioY. 스테이지마다 16칸, $FF = 없음
	beq	FbLadAtTop
	cmp	LadderBotY,x            ; 사다리 아래 끝에 섰을 때의 MarioY
	beq	FbLadAtBottom
	jmp	FbLadNext

; 위 끝에 있다. 절반은 그냥 지나가고 일부는 바로 내려간다
FbLadAtTop:
	lda	FrameCnt                ; 프레임 카운터(난수에도 섞는다)
	clc
	adc	RndSeed                 ; 난수 씨앗(더하기만 하는 간단한 난수)
	clc
	adc	SpawnTimer              ; 통, 불덩이, 스프링 생성 간격
	clc
	adc	#$17
	sta	RndSeed                 ; 난수 갱신
	and	#$1F
	cmp	#$10
	bcs	FbWalk
	cmp	#$04
	bcs	FbLadGoDown
; 나머지는 마리오가 더 아래에 있을 때만 내려간다
FbLadTopCmp:
	ldx	FbIdx                   ; 처리 중인 불덩이 번호
	lda	FbY,x                   ; 불덩이 Y
	cmp	MarioY                  ; 마리오 현재 Y (화면 줄, 그림 위쪽)
	bcc	FbLadGoDown
	jmp	FbWalk

; 내려가기 시작
FbLadGoDown:
	ldx	FbIdx
	tya
	sta	FbLadder,x              ; 타고 있는 사다리, $FF = 없음
	lda	#$02
	sta	FbClimb,x               ; 1 위로, 2 아래로
	inc	FbNewY                  ; 불덩이 새 Y
	jmp	DrawFbMove

; 아래 끝에 있다. 절반은 그냥 지나가고 일부는 바로 올라간다
FbLadAtBottom:
	lda	FrameCnt
	clc
	adc	RndSeed
	clc
	adc	SpawnTimer
	clc
	adc	#$17
	sta	RndSeed                 ; 난수 갱신
	and	#$1F
	cmp	#$10
	bcs	FbWalk
	cmp	#$04
	bcs	FbLadGoUp
; 나머지는 마리오가 같은 높이거나 더 위에 있을 때만 올라간다
FbLadBotCmp:
	ldx	FbIdx
	lda	FbY,x
	cmp	MarioY
	bcs	FbLadGoUp
	jmp	FbWalk

; 올라가기 시작
FbLadGoUp:
	ldx	FbIdx
	tya
	sta	FbLadder,x
	lda	#$01
	sta	FbClimb,x
	dec	FbNewY
	jmp	DrawFbMove

; 가끔 마리오 쪽으로 방향을 돌린다
FbWalk:
	lda	FrameCnt
	clc
	adc	RndSeed
	clc
	adc	#$11
	sta	RndSeed                 ; 난수 갱신
	lsr	a
	and	#$1F                    ; 32번에 한 번 정도만 방향을 다시 정한다
	bne	FbStep
	ldx	FbIdx
	lda	FbY,x
	cmp	MarioY
	bne	FbStep
	lda	FbX,x                   ; 불덩이 X, $FF = 빈 자리
	cmp	MarioX                  ; 마리오 현재 X
	bcs	FbFaceLeft
; 오른쪽을 보게 한다
FbFaceRight:
	lda	#$01
	jmp	FbSetDir

; 왼쪽을 보게 한다
FbFaceLeft:
	lda	#$00
; 새 방향 저장
FbSetDir:
	sta	FbNewDir                ; 불덩이 새 방향
; 방향대로 2픽셀 움직인다
FbStep:
	lda	FbNewDir
	beq	FbStepL
	lda	FbNewShift              ; 불덩이 새 위상
	cmp	#$03                    ; 다음 걸음이 바이트 경계를 넘는가
	bne	FbStepRChk
; 바이트 경계에서는 앞쪽에 바닥이 있는지 본다
FbStepREdge:
	jsr	FbFloorRight            ; 오른쪽 앞에 바닥이 있는가
	bcc	FbStepREnd
	jmp	FbFaceLeft

; 화면 오른쪽 끝이면 돌아선다
FbStepREnd:
	lda	FbNewX                  ; 불덩이 새 X
	cmp	#$25
	beq	FbFaceLeft
	jmp	FbStepRPix

; 바이트 경계인지 확인
FbStepRChk:
	cmp	#$06
	beq	FbStepREdge
; 2픽셀 오른쪽
FbStepRPix:
	inc	FbNewShift
	lda	FbNewShift
	cmp	#$04                    ; 바이트 경계를 넘었나
	beq	FbStepRByte
	cmp	#$07
	bne	FbStepRDone
	lda	#$00
	sta	FbNewShift
; 한 바이트 오른쪽
FbStepRByte:
	inc	FbNewX
; 그리기로
FbStepRDone:
	jmp	DrawFbMove

; 왼쪽으로 움직인다
FbStepL:
	lda	FbNewShift
	cmp	#$00                    ; 다음 걸음이 바이트 경계를 넘는가
	bne	FbStepLChk
; 앞쪽에 바닥이 없으면 돌아선다
FbStepLEdge:
	jsr	FbFloorLeft             ; 왼쪽 앞에 바닥이 있는가
	bcc	FbStepLEnd
	jmp	FbFaceRight

; 화면 왼쪽 끝이면 돌아선다
FbStepLEnd:
	lda	FbNewX
	cmp	#$00
	beq	FbFaceRight
	jmp	FbStepLPix

; 바이트 경계인지 확인
FbStepLChk:
	cmp	#$04
	beq	FbStepLEdge
; 2픽셀 왼쪽
FbStepLPix:
	dec	FbNewShift
	lda	FbNewShift
	cmp	#$03                    ; 바이트 경계를 넘었나
	beq	FbStepLByte
	cmp	#$FF
	bne	FbStepLDone
	lda	#$06
	sta	FbNewShift
; 한 바이트 왼쪽
FbStepLByte:
	dec	FbNewX
; 그리기로
FbStepLDone:
	jmp	DrawFbMove

; ----------------------------------------------------------------------
; 왼쪽 발밑에 바닥이 있으면 C=0, 없으면 C=1
; ----------------------------------------------------------------------
FbFloorLeft:
	lda	#$00
	sta	TileColor
; 발밑 화면을 읽어 바닥이 있는지 확인한다
FbFloorTest:
	ldx	FbIdx                   ; 처리 중인 불덩이 번호
	lda	FbY,x                   ; 불덩이 Y
	clc
	adc	#$10
	tay
	lda	FbX,x                   ; 불덩이 X, $FF = 빈 자리
	clc
	adc	TileColor
	sta	DrawCol
	jsr	SetRowPtr               ; PtrB = 화면 주소
	lda	(PtrB),y
	and	#$7F                    ; 색 비트(비트 7)는 빼고 비교한다
	bne	FbFloorYes
	sec
	rts

; 바닥이 있다
FbFloorYes:
	clc
	rts

; ----------------------------------------------------------------------
; 오른쪽 발밑에 바닥이 있으면 C=0, 없으면 C=1
; ----------------------------------------------------------------------
FbFloorRight:
	lda	#$02
	sta	TileColor
	jmp	FbFloorTest
