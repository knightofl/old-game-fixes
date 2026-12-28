; ==========================================================================
; 메인 루프, 입력, 마리오 이동과 착지 판정
; ==========================================================================
; 게임의 중심이다. MainLoop 한 바퀴가 1프레임이다.
;
; 1. 적과 장치를 움직인다(스테이지에 따라 부르는 루틴이 다르다).
; 2. 키 명령, 점수, 보너스, 충돌을 처리한다.
; 3. 점프 중이면 DoJump, 아니면 입력을 읽어 걷기, 사다리, 서기 중 하나로 간다.
; 4. DrawMario 가 옛 그림을 지우고 새 그림을 그린다.
; 5. 발밑 화면을 읽어 바닥, 경사, 낙하를 판정한다. 별도의 지형 지도는 없고
;    화면에 그려진 바닥의 색을 직접 읽는다.
;
; 좌표: X 는 바이트 열(0~39)과 위상(0~6)으로 나뉜다. 위상 1 = 2픽셀이고,
; 위상 7단계가 14픽셀, 즉 2바이트다. 색이 어긋나지 않도록 2픽셀씩만 움직인다.
; 그림은 위상마다 미리 옮겨 그려 둔 7장을 골라 쓴다.

; ----------------------------------------------------------------------
; 게임 메인 루프. 한 바퀴가 1프레임이며 속도 고정 장치는 없다.
; 적 이동 -> 충돌 판정 -> 입력 -> 마리오 이동 -> 그리기 -> 지연 순서로 돈다.
; ----------------------------------------------------------------------
MainLoop:
	lda	Stage                   ; 스테이지 종류: 0 통, 1 리벳, 2 엘리베이터, 3 컨베이어
	cmp	#$02                    ; 엘리베이터 스테이지
	bne	MainBarrels
	jsr	UpdateLifts             ; 엘리베이터
; 통 스테이지면 통을 움직인다
MainBarrels:
	lda	Stage
	bne	MainTick                ; 통 스테이지
	jsr	UpdateBarrels           ; 통
; 프레임 카운터 증가, FrameParity 를 0/1 로 뒤집는다
MainTick:
	inc	FrameCnt                ; 프레임 카운터(난수에도 섞는다)
	bne	MainParity
	inc	FrameHi                 ; FrameCnt 가 넘칠 때마다 증가
; 0, 1 을 번갈아 만들어 느린 적을 2프레임에 한 번만 움직이는 데 쓴다
MainParity:
	inc	FrameParity             ; 0/1 반복
	lda	FrameParity
	cmp	#$02
	bne	MainFireballs
	lda	#$00
	sta	FrameParity
; 스테이지 1, 2 에서만 불덩이를 움직인다
MainFireballs:
	lda	Stage
	beq	MainFires               ; 스테이지 0, 3 에는 불덩이가 없다
	cmp	#$03                    ; 컨베이어 스테이지인가
	beq	MainFires
	jsr	UpdateFireballs         ; 불덩이
; 스테이지 0, 3 에서 2프레임에 한 번 불을 움직인다
MainFires:
	lda	Stage
	cmp	#$01                    ; 리벳 스테이지인가
	beq	MainSprings
	cmp	#$02                    ; 엘리베이터 스테이지인가
	beq	MainSprings
	lda	FrameParity
	bne	MainSprings
	jsr	UpdateFires             ; 불
; 스테이지 2 에서만 스프링을 움직인다
MainSprings:
	lda	Stage
	cmp	#$02                    ; 스프링은 스테이지 2 에만
	bne	MainPies
	jsr	UpdateSprings           ; 스프링
; 컨베이어 스테이지: 3프레임마다 파이와 콩을 움직인다
MainPies:
	inc	PieTick                 ; 3프레임 주기
	lda	PieTick
	cmp	#$03
	bcc	MainWildBarrel
	lda	#$00
	sta	PieTick
	lda	Stage
	cmp	#$03                    ; 컨베이어 스테이지인가
	bne	MainWildBarrel
	jsr	UpdatePies              ; 파이
	jsr	KongWalk                ; 콩 걷기
	lda	FrameParity
	bne	MainWildBarrel
	jsr	UpdateMoveLadders       ; 움직이는 사다리
; 통 스테이지에서 2프레임에 한 번 특수 통을 움직인다
MainWildBarrel:
	lda	FrameParity
	bne	MainBelt
	lda	Stage
	bne	MainBelt                ; 통 스테이지가 아니면
	jsr	UpdateWildBarrel        ; 특수 통
; 컨베이어 벨트 위에 서 있으면 3프레임마다 마리오를 벨트 방향으로 민다
MainBelt:
	lda	Stage
	cmp	#$03                    ; 컨베이어 스테이지인가
	bne	MainAnim                ; 3프레임에 한 번
	lda	PieTick
	bne	MainAnim
	lda	LadderIdx               ; 타고 있는 사다리 번호, $FF = 없음
	cmp	#$FF
	bne	MainAnim
	lda	Jumping                 ; 점프 중이면 1
	bne	MainAnim                ; 점프 중에는 밀리지 않는다
	lda	MarioY                  ; 마리오 현재 Y (화면 줄, 그림 위쪽)
	cmp	#$9A
	bcs	MainAnim
	cmp	#$5A
	bcc	MainBeltPush
	cmp	#$78
	bcc	MainAnim
; 벨트 위라면 이쪽으로. 마리오를 민 뒤 바로 그리기로 간다
MainBeltPush:
	jmp	BeltPushMario

; 난수 하위 3비트가 7이면 기름통 불, 6이면 폴린을 움직인다
MainAnim:
	lda	RndSeed                 ; 난수 씨앗(더하기만 하는 간단한 난수)
	clc                         ; 난수에 프레임 번호와 생성 타이머를 섞는다
	adc	FrameCnt                ; 프레임 카운터(난수에도 섞는다)
	clc
	adc	SpawnTimer              ; 통, 불덩이, 스프링 생성 간격
	sta	RndSeed                 ; 난수 갱신
	and	#$07
	cmp	#$07
	bne	MainPauline
	ldx	Stage                   ; 스테이지 종류: 0 통, 1 리벳, 2 엘리베이터, 3 컨베이어
	lda	OilFireX,x              ; 기름통 불 위치, $FF = 없음
	cmp	#$FF
	beq	MainKongBeat
	jsr	AnimOilFire             ; 기름통 불
	jmp	MainKongBeat

; 난수가 6 이면 폴린 그림을 바꾼다
MainPauline:
	cmp	#$06
	bne	MainKongBeat
	jsr	AnimPauline             ; 폴린
; 스테이지 1, 2 에서는 콩이 가끔 가슴을 친다
MainKongBeat:
	lda	Stage
	beq	MainKeys                ; 통 스테이지면
	cmp	#$03                    ; 컨베이어 스테이지인가
	beq	MainKeys
	jsr	KongBeatMaybe           ; 콩 가슴 치기
; 키 명령을 처리하고 걷는 소리 카운터를 돌린다
MainKeys:
	jsr	HandleKeys              ; 키 명령
	inc	WalkSndTimer            ; 4프레임에 한 번 걷는 소리
	lda	WalkSndTimer
.if VERSION = 0
	cmp	#$04                    ; 걷는 소리 주기(4프레임)
.else
	cmp	#$01			; 걷는 소리를 매 프레임 이어 가도록 주기를 1로
.endif
	bcc	MainCollide
	lda	#$00
	sta	WalkSndTimer
; 점프 쿨다운 감소, 점수/충돌/보너스 처리
MainCollide:
	lda	JumpCooldown            ; 착지 직후 다시 점프하지 못하는 시간
	beq	MainChecks
	dec	JumpCooldown
; 점수, 팝업, 보너스, 충돌을 차례로 확인한다
MainChecks:
	jsr	CheckJumpOver           ; 뛰어넘기 점수
	jsr	UpdatePopups            ; 점수 표시
	jsr	BonusTick               ; 보너스 시간
	jsr	CheckCollisions         ; 충돌 판정(죽으면 돌아오지 않는다)
	lda	Jumping                 ; 점프 중이면 입력을 받지 않는다
	beq	HammerTick
	jmp	DoJump

; 망치를 휘두르는 카운터. 10프레임 x 35회가 지나면 망치가 사라진다
HammerTick:
	lda	HasHammer               ; 망치를 들었으면 1. 불덩이 루틴도 그림 색 선택에 쓴다
	beq	ReadInput
	inc	HammerSwing             ; 망치 휘두르기 0~9
	lda	HammerSwing
	cmp	#$0A
	bne	ReadInput
	lda	#$00
	sta	HammerSwing
	inc	HammerTimer             ; 망치를 쓴 시간 0~$23, 다 차면 망치가 사라진다
	lda	HammerTimer
	cmp	#$23
	bne	ReadInput
	jmp	DropHammer

; ----------------------------------------------------------------------
; 입력 읽기. 결과는 PaddleX/PaddleY 에 0~127 로 들어간다(키보드 모드도 같은 값으로 흉내낸다).
; ----------------------------------------------------------------------
ReadInput:
	lda	KeyboardMode            ; 키보드 모드?
	beq	ReadPaddles
	ldx	KeyDirX                 ; 키보드 가로: 0 중립, 1 왼쪽, 2 오른쪽
	lda	KeyPaddle,x             ; 키보드 방향 -> 조이스틱 값(중립, 왼쪽/위, 오른쪽/아래)
	sta	PaddleX                 ; 조이스틱 가로 값(>= $6E 왼쪽, < $50 오른쪽)
	ldx	KeyDirY                 ; 키보드 세로: 0 중립, 1 위, 2 아래
	lda	KeyPaddle,x
	sta	PaddleY                 ; 조이스틱 세로 값(>= $6E 위, < $50 아래)
	lda	Stage                   ; 스테이지 종류: 0 통, 1 리벳, 2 엘리베이터, 3 컨베이어
	cmp	#$02                    ; 엘리베이터 스테이지인가
	beq	ReadInputDone
	lda	#$24                    ; 모니터 WAIT($24) - 키보드 모드의 속도 맞추기
	jsr	WAIT                    ; 모니터 지연 루틴
; 키보드 모드 값이 준비되었다
ReadInputDone:
	jmp	Dispatch

; 조이스틱 두 축을 127번 샘플링해 동시에 잰다
ReadPaddles:
	ldx	#$00
	stx	PaddleY
	stx	PaddleX
	ldx	#$7F
	lda	PTRIG                   ; 타이머 시작
; 두 축을 한 번에 1씩 센다. PADDL 의 비트 7이 1인 동안만 더해진다
ReadPaddleLoop:
	lda	PADDL0
	and	#$80
	asl	a
	rol	a
	adc	PaddleX                 ; 아직 방전 중이면 +1
	sta	PaddleX
	lda	PADDL1
	and	#$80
	asl	a
	rol	a
	adc	PaddleY
	sta	PaddleY
	clc
	adc	RndSeed                 ; 난수 씨앗(더하기만 하는 간단한 난수)
	sta	RndSeed                 ; 난수 갱신
	dex
	bne	ReadPaddleLoop
	lda	#$7F
	sec
	sbc	PaddleX                 ; 값을 뒤집는다(127 - 값)
	sta	PaddleX
	lda	#$7F
	sec
	sbc	PaddleY
	sta	PaddleY
	clc
	adc	RndSeed                 ; 흔들리는 조이스틱 값도 난수에 섞는다
	sta	RndSeed                 ; 난수 갱신
; 입력에 따라 분기. PaddleX >= $6E 왼쪽, < $50 오른쪽, PaddleY >= $6E 위, < $50 아래
Dispatch:
	lda	LadderIdx               ; 타고 있는 사다리 번호, $FF = 없음
	cmp	#$FF                    ; 사다리에 타지 않았으면
	bne	DispatchVert
	ldy	PaddleX
	cpy	#$6E
	bcs	GoLeft
	cpy	#$50
	bcc	GoRight
	lda	HasHammer               ; 망치를 들었으면 1. 불덩이 루틴도 그림 색 선택에 쓴다
	bne	Idle
; 위아래 입력 확인
DispatchVert:
	lda	PaddleY
	cmp	#$6E
	bcs	GoUp
	cmp	#$50
	bcc	GoDown
; 방향 입력이 없을 때 점프 버튼만 확인한다
CheckJumpBtn:
	lda	KeyboardMode
	beq	CheckJoyBtn
	lda	KeyJump                 ; 스페이스를 눌렀으면 1
	beq	Idle
	lda	#$00
	sta	KeyJump                 ; 점프 키 처리함
	jmp	TryJumpInPlace

; 조이스틱 버튼 0
CheckJoyBtn:
	lda	PB0
	bpl	Idle
; 사다리에 있지 않고 쿨다운이 끝났으면 제자리에서 점프한다
TryJumpInPlace:
	lda	LadderIdx               ; 타고 있는 사다리 번호, $FF = 없음
	cmp	#$FF
	bne	Idle
	lda	JumpCooldown            ; 착지 직후 다시 점프하지 못하는 시간
	bne	Idle
	lda	#$01
	sta	Jumping                 ; 점프 시작
	sta	JumpInPlace             ; 제자리 점프면 1 (가로 이동 없음)
	jmp	DoJump

; 입력이 없으면 서 있는 그림으로
Idle:
	lda	HasHammer               ; 망치를 들었으면 1. 불덩이 루틴도 그림 색 선택에 쓴다
	bne	IdleHammer
	lda	MarioFacing             ; 방향: 0 왼쪽, 1 오른쪽
	bne	IdleRight
	jmp	StandLeft

; 오른쪽을 보고 서기
IdleRight:
	jmp	StandRight

; 망치를 든 채 서기
IdleHammer:
	lda	MarioFacing
	bne	IdleHammerRight
	jmp	HammerStandLeft

; 망치를 들고 오른쪽을 보고 서기
IdleHammerRight:
	jmp	HammerStandRight

; 사다리 위에서 왼쪽을 누르면 사다리를 벗어날 수 있는지 확인한다
GoLeft:
	lda	LadderIdx
	cmp	#$FF
	beq	GoLeftFree
	jmp	ClimbSide

; 망치가 있으면 망치 걷기로
GoLeftFree:
	lda	HasHammer
	beq	GoLeftWalk
	jmp	HammerWalkLeft

; 보통 걷기
GoLeftWalk:
	jmp	WalkLeft

; 사다리 위에서 오른쪽을 누른 경우
GoRight:
	lda	LadderIdx
	cmp	#$FF
	beq	GoRightFree
	jmp	ClimbSide

; 망치가 있으면 망치 걷기로
GoRightFree:
	lda	HasHammer
	beq	GoRightWalk
	jmp	HammerWalkRight

; 보통 걷기
GoRightWalk:
	jmp	WalkRight

; 이미 사다리에 있으면 그대로 오른다
GoUp:
	lda	LadderIdx
	cmp	#$FF
	beq	GoUpSearch
	jmp	ClimbUp

; LadderDir = 1 로 사다리를 찾는다
GoUpSearch:
	lda	#$01
	jmp	GoLadderSearch

; 이미 사다리에 있으면 그대로 내려간다
GoDown:
	lda	LadderIdx
	cmp	#$FF
	beq	GoDownSearch
	jmp	ClimbDown

; LadderDir = 0 으로 사다리를 찾는다
GoDownSearch:
	lda	#$00
; 입력 방향을 저장하고 근처 사다리를 찾는다
GoLadderSearch:
	sta	LadderDir               ; 사다리 입력 방향: 1 위, 0 아래
	jmp	FindLadder

; ----------------------------------------------------------------------
; 왼쪽으로 걷기(또는 왼쪽 점프 시작)
; ----------------------------------------------------------------------
WalkLeft:
	lda	#$00
	sta	MarioFacing             ; 왼쪽을 본다
	lda	KeyboardMode            ; 0 조이스틱, 1 키보드
	beq	WalkLeftJoyBtn
	lda	KeyJump                 ; 스페이스를 눌렀으면 1
	beq	WalkLeftSound
	lda	#$00
	sta	KeyJump                 ; 점프 키 처리함
	jmp	JumpLeftStart

; 조이스틱 버튼을 눌렀나
WalkLeftJoyBtn:
	lda	PB0
	bpl	WalkLeftSound
; 착지 직후가 아니면 점프 시작
JumpLeftStart:
	lda	JumpCooldown            ; 착지 직후 5프레임은 점프 금지
	bne	WalkLeftSound
	lda	#$01
	sta	Jumping                 ; 점프 시작
	jmp	DoJump

; 4프레임에 한 번 걷는 소리를 낸다
WalkLeftSound:
	lda	WalkSndTimer            ; 4프레임에 한 번 걷는 소리
	bne	WalkLeftStep
	jsr	WalkSound               ; 걷는 소리
; 한 걸음 = 2픽셀. MarioShift(0~6)가 한 바퀴 돌 때 바이트 열이 2칸 움직인다(7픽셀 x 2 = 14픽셀)
WalkLeftStep:
	lda	MarioX                  ; 마리오 현재 X
	sta	MarioNewX               ; 마리오 새 X (바이트 열 0~39)
	lda	MarioY                  ; 마리오 현재 Y (화면 줄, 그림 위쪽)
	sta	MarioNewY               ; 마리오 새 Y
	lda	MarioShift              ; 마리오 그림의 픽셀 위상 0~6 (한 단계 = 2픽셀)
	cmp	#$04                    ; 다음 걸음이 바이트 경계를 넘는가
	beq	WalkLeftByte
	cmp	#$00
	bne	WalkLeftPix
	lda	MarioNewX
	bne	WalkLeftWrap
	jmp	StandLeftImg            ; 화면 왼쪽 끝에서 멈춘다

; 위상 0 에서 왼쪽으로 가면 6 이 되고 한 바이트 왼쪽으로
WalkLeftWrap:
	lda	#$07
	sta	MarioShift
; 바이트 경계를 넘었으므로 열을 1 줄인다
WalkLeftByte:
	dec	MarioNewX
; 위상을 1 줄인다(2픽셀 왼쪽)
WalkLeftPix:
	dec	MarioShift
; 위상에 맞는 왼쪽 걷기 그림
SetWalkLeftImg:
	ldx	MarioShift
	lda	#<Spr_WalkL             ; 그림: 마리오 왼쪽 걷기(위상 7장)
	clc
	adc	Ofs48Lo,x               ; 위상별 그림 오프셋
	sta	MarioNewImg             ; 새 그림 주소
	sta	NextImgLo               ; 다음 프레임에서 지울 때 쓸 사본
	lda	#>Spr_WalkL
; 입력: A = 그림 주소 상위 바이트(캐리 포함 덧셈), X = MarioShift. 3바이트 x 16줄 그림으로 설정
SetImg16:
	adc	Ofs48Hi,x               ; 오프셋 상위 바이트
	sta	MarioNewImg+1
	sta	NextImgHi               ; NextImgLo 의 상위 바이트
	lda	#$10
	sta	SprH                    ; 높이 16줄
	lda	#$03
	sta	MarioW                  ; 마리오 그림 너비(3 또는 4)
	jmp	DrawMario               ; 마리오를 그리러 간다

; ----------------------------------------------------------------------
; 오른쪽으로 걷기(또는 오른쪽 점프 시작)
; ----------------------------------------------------------------------
WalkRight:
	lda	#$01
	sta	MarioFacing             ; 오른쪽을 본다
	lda	KeyboardMode            ; 0 조이스틱, 1 키보드
	beq	WalkRightJoyBtn
	lda	KeyJump                 ; 스페이스를 눌렀으면 1
	beq	WalkRightSound
	lda	#$00
	sta	KeyJump                 ; 점프 키 처리함
	jmp	JumpRightStart

; 조이스틱 버튼을 눌렀나
WalkRightJoyBtn:
	lda	PB0
	bpl	WalkRightSound
; 착지 직후가 아니면 점프 시작
JumpRightStart:
	lda	JumpCooldown            ; 착지 직후 다시 점프하지 못하는 시간
	bne	WalkRightSound
	lda	#$01
	sta	Jumping                 ; 점프 시작
	jmp	DoJump

; 4프레임에 한 번 걷는 소리를 낸다
WalkRightSound:
	lda	WalkSndTimer            ; 4프레임에 한 번 걷는 소리
	bne	WalkRightStep
	jsr	WalkSound               ; 걷는 소리
; 새 위치를 현재 위치에서 시작한다
WalkRightStep:
	lda	MarioX                  ; 마리오 현재 X
	sta	MarioNewX               ; 마리오 새 X (바이트 열 0~39)
	lda	MarioY                  ; 마리오 현재 Y (화면 줄, 그림 위쪽)
	sta	MarioNewY               ; 마리오 새 Y
	lda	MarioShift              ; 마리오 그림의 픽셀 위상 0~6 (한 단계 = 2픽셀)
	cmp	#$03                    ; 다음 걸음이 바이트 경계를 넘는가
	beq	WalkRightByte
	cmp	#$06
	bne	WalkRightPix
	lda	MarioNewX
	cmp	#$25                    ; 화면 오른쪽 끝에서 멈춘다
	bcc	WalkRightWrap
	jmp	StandRightImg

; 위상 6 에서 오른쪽으로 가면 0 이 되고 한 바이트 오른쪽으로
WalkRightWrap:
	lda	#$FF
	sta	MarioShift
; 바이트 경계를 넘었으므로 열을 1 늘린다
WalkRightByte:
	inc	MarioNewX
; 위상을 1 늘린다(2픽셀 오른쪽)
WalkRightPix:
	inc	MarioShift
; 위상에 맞는 오른쪽 걷기 그림
SetWalkRightImg:
	ldx	MarioShift
	lda	#<Spr_WalkR             ; 그림: 마리오 오른쪽 걷기
	clc
	adc	Ofs48Lo,x               ; 위상별 그림 오프셋
	sta	MarioNewImg             ; 새 그림 주소
	sta	NextImgLo               ; 다음 프레임에서 지울 때 쓸 사본
	lda	#>Spr_WalkR
	jmp	SetImg16

; 걷지 않아도 같은 시간을 쓴다
StandLeft:
	lda	WalkSndTimer
	bne	StandLeftImg
	jsr	WalkSilence             ; 소리 없이 같은 시간만큼 쉰다
; 위치는 그대로. 사다리 위라면 사다리 그림으로
StandLeftImg:
	lda	MarioX
	sta	MarioNewX
	lda	MarioY
	sta	MarioNewY
	lda	LadderIdx               ; 타고 있는 사다리 번호, $FF = 없음
	cmp	#$FF
	bne	ClimbPickImg
	ldx	MarioShift
	lda	#<Spr_StandL            ; 그림: 마리오 왼쪽 서기
	clc
	adc	Ofs48Lo,x               ; 위상별 그림 오프셋
	sta	MarioNewImg             ; 새 그림 주소
	sta	NextImgLo               ; 다음 프레임에서 지울 때 쓸 사본
	lda	#>Spr_StandL
	jmp	SetImg16

; 걷지 않아도 같은 시간을 쓴다
StandRight:
	lda	WalkSndTimer
	bne	StandRightImg
	jsr	WalkSilence             ; 소리 없이 같은 시간만큼 쉰다
; 위치는 그대로. 사다리 위라면 사다리 그림으로
StandRightImg:
	lda	MarioX
	sta	MarioNewX
	lda	MarioY
	sta	MarioNewY
	lda	LadderIdx
	cmp	#$FF
	bne	ClimbPickImg
	ldx	MarioShift              ; 마리오 그림의 픽셀 위상 0~6 (한 단계 = 2픽셀)
	lda	#<Spr_StandR            ; 그림: 마리오 오른쪽 서기
	clc
	adc	Ofs48Lo,x               ; 위상별 그림 오프셋
	sta	MarioNewImg             ; 새 그림 주소
	sta	NextImgLo               ; 다음 프레임에서 지울 때 쓸 사본
	lda	#>Spr_StandR
	jmp	SetImg16

; 사다리 위 그림 고르기
ClimbDraw:
	lda	MarioX                  ; 마리오 현재 X
	sta	MarioNewX               ; 마리오 새 X (바이트 열 0~39)
	lda	WalkSndTimer            ; 4프레임에 한 번 걷는 소리
	bne	ClimbPickImg
	jsr	WalkSound               ; 걷는 소리
; ClimbAnim 이 3 이상이면 그림 A
ClimbPickImg:
	lda	ClimbAnim               ; 사다리 그림 전환 카운터
	cmp	#$03
	bcc	ClimbImgB
	ldx	MarioShift
	lda	#<Spr_ClimbA            ; 그림: 사다리 오르기 A
	clc
	adc	Ofs48Lo,x               ; 위상별 그림 오프셋
	sta	MarioNewImg             ; 새 그림 주소
	sta	NextImgLo               ; 다음 프레임에서 지울 때 쓸 사본
	lda	#>Spr_ClimbA
	jmp	SetImg16

; 3 미만이면 그림 B(팔다리가 반대)
ClimbImgB:
	ldx	MarioShift
	lda	#<Spr_ClimbB            ; 그림: 사다리 오르기 B
	clc
	adc	Ofs48Lo,x               ; 위상별 그림 오프셋
	sta	MarioNewImg             ; 새 그림 주소
	sta	NextImgLo               ; 다음 프레임에서 지울 때 쓸 사본
	lda	#>Spr_ClimbB
	jmp	SetImg16

; ----------------------------------------------------------------------
; 마리오 다시 그리기. 옛 그림을 XOR 로 지우면서 새 그림을 XOR 로 그린다(한 줄씩 번갈아 처리해 깜박임을 줄인다).
; ----------------------------------------------------------------------
DrawMario:
	ldx	#$00
	lda	MarioY                  ; 마리오 현재 Y (화면 줄, 그림 위쪽)
	sta	DrawRow
	lda	MarioNewY               ; 마리오 새 Y
	sta	DrawRow2
	lda	SprH
	sta	MarioH                  ; 마리오 그림 높이(16 또는 20)
; 한 줄: 옛 그림과 새 그림의 화면 주소를 따로 구한다
DrawMarioRow:
	ldy	DrawRow
	lda	HiresLo,y               ; 이 줄의 화면 주소
	clc
	adc	MarioX                  ; 마리오 현재 X
	sta	PtrB
	lda	HiresHi,y
	sta	PtrB+1
	lda	MarioW                  ; 마리오 그림 너비(3 또는 4)
	sta	ColCnt
	ldy	DrawRow2
	lda	HiresLo,y               ; 이 줄의 화면 주소
	clc
	adc	MarioNewX               ; 마리오 새 X (바이트 열 0~39)
	sta	PtrA
	lda	HiresHi,y
	sta	PtrA+1
	ldy	#$00
; 한 바이트: 옛 그림을 지우고 바로 새 그림을 그린다
DrawMarioByte:
	lda	(MarioImg,x)            ; 옛 그림을 XOR 로 지움
	eor	(PtrB),y                ; 화면과 XOR
	sta	(PtrB),y
	lda	(MarioNewImg,x)         ; 새 그림을 XOR 로 그림
	eor	(PtrA),y
	sta	(PtrA),y
	inc	MarioImg
	bne	DrawMarioInc
	inc	MarioImg+1
; 새 그림 주소의 상위 바이트 올림
DrawMarioInc:
	inc	MarioNewImg
	bne	DrawMarioNext
	inc	MarioNewImg+1
; 다음 바이트, 다음 줄. 다 그리면 새 상태를 현재 상태로 확정한다
DrawMarioNext:
	iny
	dec	ColCnt
	bne	DrawMarioByte
	inc	DrawRow
	inc	DrawRow2
	dec	SprH
	bne	DrawMarioRow
	lda	MarioNewY
	sta	MarioY
	lda	NextImgLo               ; 이번 프레임이 끝난 뒤 MarioImg 가 될 주소(하위)
	sta	MarioImg
	lda	NextImgHi               ; NextImgLo 의 상위 바이트
	sta	MarioImg+1
	lda	MarioNewX
	sta	MarioX
	lda	Jumping                 ; 점프 중이면 1
	bne	FrameDelay
	lda	#$FF
	sta	RivetRow                ; 리벳 층 아님
	jsr	CheckGoal               ; 목표 층 도착 확인
	jsr	FindRivetRow            ; 리벳 층 확인
	lda	RivetsGone              ; 없앤 리벳 수
	cmp	#$08                    ; 리벳 8개를 모두 없앴다
	bne	CheckItemsNow
	jmp	RivetClear

; 아이템에 닿았는지 확인한다
CheckItemsNow:
	jsr	CheckItems              ; 아이템 줍기

; ----------------------------------------------------------------------
; 적의 수에 따라 지연 시간을 바꿔 전체 속도를 비슷하게 맞춘다(모니터 WAIT 루틴 사용)
; ----------------------------------------------------------------------
FrameDelay:
	lda	MarioMoved              ; 이번 프레임에 이미 위치를 고쳤으면 1 (지연 생략)
	bne	GroundCheck
	lda	Stage                   ; 스테이지 종류: 0 통, 1 리벳, 2 엘리베이터, 3 컨베이어
	bne	FrameDelayOther         ; 통 스테이지가 아니면
	ldx	BarrelCount             ; 화면에 있는 통 수
	lda	BarrelDelay,x           ; 통 수별 지연
	jmp	FrameDelayGo

; 통 스테이지가 아닌 경우
FrameDelayOther:
	cmp	#$03
	beq	FrameDelayPie
	cmp	#$02
	beq	FrameDelaySpring
	ldx	FbCount                 ; 불덩이 수
	lda	FbDelay,x               ; 불덩이 수별 지연
	sta	SprW
	lda	Ovl_KongBeat            ; 디스크에서 막 읽은 직후에만 $80. 첫 프레임에 0 으로 바꾼다
	beq	FrameDelayFb
	lda	#$00
	sta	Ovl_KongBeat
	lda	SprW
	cmp	#$11
	bcc	GroundCheck
; 첫 프레임만 지연을 $10 줄인다
FrameDelayFirst:
	sec
	sbc	#$10
	sta	SprW
; 불덩이 수로 정한 지연
FrameDelayFb:
	lda	SprW
	jmp	FrameDelayGo

; 스프링 수로 정한 지연
FrameDelaySpring:
	ldx	SpringCount             ; 화면에 있는 스프링 수
	lda	SpringDelay,x           ; 스프링 수별 지연
	jmp	FrameDelayGo

; 컨베이어 스테이지는 항상 $28
FrameDelayPie:
	lda	#$28
; 지연 실행
FrameDelayGo:
	cmp	#$01                    ; 1 이면 지연 없음
	beq	GroundCheck
	jsr	WAIT                    ; 모니터 지연 루틴

; ----------------------------------------------------------------------
; 발밑 판정. 계단 오르기(4줄), 경사 오르기(1줄), 낙하(1줄)를 차례로 확인한다
; ----------------------------------------------------------------------
GroundCheck:
	lda	#$00
	sta	MarioMoved              ; 이번 프레임에 이미 위치를 고쳤으면 1 (지연 생략)
	lda	LadderIdx               ; 타고 있는 사다리 번호, $FF = 없음
	cmp	#$FF
	bne	GroundDone
	ldx	MarioW                  ; 마리오 그림 너비(3 또는 4)
	lda	FootOffset,x            ; 그림 너비(3/4)별 발 맨 아랫줄의 바이트 오프셋
	sta	Temp59
	lda	Jumping                 ; 점프 중이면 1
	bne	JumpLandCheck
	jsr	CheckStep               ; 4줄 높은 발판이 있는가
	lda	ContactFlag             ; 바닥 판정 결과
	beq	GroundSlope
	lda	MarioNewY               ; 마리오 새 Y
	sec
	sbc	#$04
	sta	MarioNewY
	inc	MarioMoved
	jmp	RedrawMoved

; 발이 바닥에 겹쳤으면 1줄 올라간다(오르막)
GroundSlope:
	jsr	CheckFeetInside         ; 발이 바닥에 겹쳤는가
	lda	ContactFlag
	beq	GroundFall
	dec	MarioNewY
	inc	MarioMoved              ; 이미 움직였으니 지연을 생략한다
; 위치만 바뀐 경우 같은 그림으로 다시 그린다
RedrawMoved:
	lda	NextImgLo               ; 이번 프레임이 끝난 뒤 MarioImg 가 될 주소(하위)
	sta	MarioImg                ; 지금 화면에 그려진 마리오 그림 주소
	sta	MarioNewImg             ; 새 그림 주소
	lda	NextImgHi               ; NextImgLo 의 상위 바이트
	sta	MarioImg+1
	sta	MarioNewImg+1
	lda	MarioH                  ; 마리오 그림 높이(16 또는 20)
	sta	SprH
	jmp	DrawMario               ; 마리오를 그리러 간다

; 발밑이 비었으면 1줄 내려간다(내리막, 낙하)
GroundFall:
	jsr	CheckNoFloor            ; 발밑이 비었는가
	lda	ContactFlag
	beq	GroundDone
	inc	MarioNewY
	inc	FallCount               ; 연속으로 떨어진 줄 수
	jmp	RedrawMoved

; FallCount 가 3 이상이면 추락사
GroundDone:
	jsr	CheckRivets             ; 리벳 처리
	lda	FallCount
	cmp	#$03                    ; 3줄 이상 떨어지면 죽는다
	bcc	GroundOk
	jmp	MarioDies               ; 죽음 처리로

; 바닥에 서 있으므로 낙하 수를 지우고 다음 프레임으로
GroundOk:
	lda	#$00
	sta	FallCount               ; 낙하 수 초기화
	jmp	MainLoop                ; 다음 프레임으로

; 점프 중 착지 판정
JumpLandCheck:
	jsr	CheckFeetInside         ; 발이 바닥에 겹쳤는가
	lda	ContactFlag
	beq	JumpLandExact
	lda	JumpFrame               ; 점프 프레임 번호 0~26
	cmp	#$04
	bcc	JumpLandExact
	lda	#$00
	sta	JumpFrame               ; 점프 프레임 초기화
	sta	Jumping                 ; 점프 끝
	sta	JumpInPlace             ; 제자리 점프면 1 (가로 이동 없음)
	sta	KeyDirX                 ; 키보드 가로: 0 중립, 1 왼쪽, 2 오른쪽
	dec	MarioNewY
	inc	MarioMoved
	lda	#$05
	sta	JumpCooldown            ; 5프레임 동안 점프 금지
	jmp	RedrawMoved

; 발 바로 아래가 정확히 바닥이면 착지
JumpLandExact:
	jsr	CheckFeetExact          ; 발 바로 아래가 바닥인가
	lda	ContactFlag
	beq	JumpStillAir
	lda	#$00
	sta	JumpFrame               ; 점프 프레임 초기화
	sta	Jumping                 ; 점프 끝
	sta	JumpInPlace
	sta	KeyDirX
	inc	MarioMoved              ; 이번 프레임에 이미 위치를 고쳤으면 1 (지연 생략)
	lda	#$05
	sta	JumpCooldown            ; 5프레임 동안 점프 금지
	jmp	RedrawMoved

; 아직 공중이다. 망치와 리벳만 확인하고 다음 프레임으로
JumpStillAir:
	jsr	CheckHammerPickup       ; 망치 줍기
	jsr	CheckRivets             ; 리벳 처리
	jmp	MainLoop                ; 다음 프레임으로

; ----------------------------------------------------------------------
; 발밑에 바닥이 없으면 ContactFlag = 1. 추락 중(FallCount >= 3)에는 바닥 색으로 판정한다
; ----------------------------------------------------------------------
CheckNoFloor:
	ldx	#$00
	stx	ContactFlag             ; 바닥 판정 결과
	lda	FallCount               ; 연속으로 떨어진 줄 수
	cmp	#$03
	bcs	CheckNoFloorColor
	lda	MarioY                  ; 마리오 현재 Y (화면 줄, 그림 위쪽)
	clc
	adc	MarioH                  ; 마리오 그림 높이(16 또는 20)
	tay
	lda	MarioX                  ; 마리오 현재 X
	sta	DrawCol
	inc	DrawCol
	jsr	SetRowPtr               ; PtrB = 화면 주소
	lda	(PtrB),y
	and	#$6F
	bne	CheckNoFloorRts
	inc	ContactFlag
	lda	HasHammer               ; 망치를 들었으면 1. 불덩이 루틴도 그림 색 선택에 쓴다
	bne	CheckNoFloorWide
CheckNoFloorRts:
	rts

; 망치를 든 그림은 넓으므로 한 열 옆도 확인한다
CheckNoFloorWide:
	lda	MarioY
	clc
	adc	MarioH
	tay
	lda	MarioX
	sta	DrawCol
	inc	DrawCol
	inc	DrawCol
	jsr	SetRowPtr               ; PtrB = 화면 주소
	lda	(PtrB),y
	and	#$6F
	bne	CheckNoFloorClr
	rts

; 한쪽이라도 바닥이면 떨어지지 않는다
CheckNoFloorClr:
	lda	#$00
	sta	ContactFlag             ; 결과 초기화
	rts

; 추락 중: 화면 바이트가 바닥 색과 다르면 계속 떨어진다
CheckNoFloorColor:
	jsr	GetFloorPixel           ; TileColor = 이 자리의 바닥 색
	lda	MarioY
	clc
	adc	MarioH
	tay
	lda	MarioX
	sta	DrawCol
	inc	DrawCol
	jsr	SetRowPtr               ; PtrB = 화면 주소
	lda	(PtrB),y
	and	#$7F                    ; 색 비트(비트 7)는 빼고 비교한다
	cmp	TileColor
	beq	CheckNoFloorRts2
	inc	ContactFlag
	lda	HasHammer
	bne	CheckNoFloorWide2
CheckNoFloorRts2:
	rts

; 망치를 든 경우 한 열 옆도 바닥 색과 비교한다
CheckNoFloorWide2:
	lda	MarioY
	clc
	adc	MarioH
	tay
	lda	MarioX
	sta	DrawCol
	inc	DrawCol
	inc	DrawCol
	jsr	SetRowPtr               ; PtrB = 화면 주소
	lda	(PtrB),y
	and	#$7F                    ; 색 비트(비트 7)는 빼고 비교한다
	cmp	TileColor
	beq	CheckNoFloorClr2
	rts

; 바닥을 찾았다
CheckNoFloorClr2:
	lda	#$00
	sta	ContactFlag             ; 결과 초기화
	rts

; ----------------------------------------------------------------------
; 발 바로 아래 한 줄이 바닥 색과 정확히 같으면 ContactFlag = 1 (점프 4프레임째부터)
; ----------------------------------------------------------------------
CheckFeetExact:
	ldx	#$00
	stx	ContactFlag             ; 바닥 판정 결과
	lda	JumpFrame               ; 점프 프레임 번호 0~26
	cmp	#$04
	bcc	CheckFeetExactRts
	lda	MarioY                  ; 마리오 현재 Y (화면 줄, 그림 위쪽)
	clc
	adc	MarioH                  ; 마리오 그림 높이(16 또는 20)
	tay
	lda	MarioX                  ; 마리오 현재 X
	sta	DrawCol
	inc	DrawCol
	jsr	GetFloorPixel           ; TileColor = 이 자리의 바닥 색
	jsr	SetRowPtr               ; PtrB = 화면 주소
	lda	(PtrB),y
	and	#$7F                    ; 색 비트(비트 7)는 빼고 비교한다
	cmp	TileColor
	bne	CheckFeetExactRts
	inc	ContactFlag
CheckFeetExactRts:
	rts

; ----------------------------------------------------------------------
; 발 맨 아랫줄이 바닥에 겹쳤으면 ContactFlag = 1. 마리오 그림을 XOR 로 빼고 배경만 비교한다
; ----------------------------------------------------------------------
CheckFeetInside:
	ldx	#$00
	stx	ContactFlag             ; 바닥 판정 결과
	jsr	GetFloorPixel           ; TileColor = 이 자리의 바닥 색
	lda	MarioY                  ; 마리오 현재 Y (화면 줄, 그림 위쪽)
	clc
	adc	MarioH                  ; 마리오 그림 높이(16 또는 20)
	tay
	dey
	lda	MarioImg                ; 지금 화면에 그려진 마리오 그림 주소
	sta	PtrA
	lda	MarioImg+1
	sta	PtrA+1
	lda	PtrA
	clc
	adc	Temp59
	sta	PtrA
	bcc	CheckFeetInsideCmp
	inc	PtrA+1
; XOR 로 마리오를 뺀 배경이 바닥 색과 같은가
CheckFeetInsideCmp:
	lda	MarioX                  ; 마리오 현재 X
	sta	DrawCol
	inc	DrawCol
	jsr	SetRowPtr               ; PtrB = 화면 주소
	ldx	#$00
	lda	(PtrA,x)
	eor	(PtrB),y                ; 화면과 XOR
	and	#$7F                    ; 색 비트(비트 7)는 빼고 비교한다
	cmp	TileColor
	bne	CheckFeetInsideRts
	inc	ContactFlag
CheckFeetInsideRts:
	rts

; ----------------------------------------------------------------------
; TileColor = 이 스테이지 바닥의 화면 바이트(열의 홀짝에 따라 다름)
; ----------------------------------------------------------------------
GetFloorPixel:
	lda	Stage                   ; 스테이지 종류: 0 통, 1 리벳, 2 엘리베이터, 3 컨베이어
	asl	a
	sta	SprW
	lda	MarioX                  ; 마리오 현재 X
	and	#$01                    ; 스테이지 x 2 + 열의 홀짝
	clc
	adc	SprW
	tax
	lda	FloorPixel,x            ; 바닥 화면 바이트: 스테이지 x 2 + 열의 홀짝
	sta	TileColor
	rts

; ----------------------------------------------------------------------
; 발 끝에서 4줄 위에 바닥이 있으면 ContactFlag = 1 (한 칸 높은 발판으로 올라서기)
; ----------------------------------------------------------------------
CheckStep:
	lda	#$00
	sta	ContactFlag             ; 결과 초기화
	lda	HasHammer               ; 망치를 들었으면 1. 불덩이 루틴도 그림 색 선택에 쓴다
	bne	CheckStepHammer
	jsr	GetFloorPixel           ; TileColor = 이 자리의 바닥 색
	lda	MarioY                  ; 마리오 현재 Y (화면 줄, 그림 위쪽)
	clc
	adc	#$0C
	tay
	lda	MarioImg                ; 지금 화면에 그려진 마리오 그림 주소
	sta	PtrA
	lda	MarioImg+1
	sta	PtrA+1
	lda	PtrA
	clc
	adc	#$25
	sta	PtrA
	bcc	CheckStepCmp
	inc	PtrA+1
; 마리오를 뺀 배경이 바닥 색과 같은가
CheckStepCmp:
	lda	MarioX                  ; 마리오 현재 X
	sta	DrawCol
	inc	DrawCol
	jsr	SetRowPtr               ; PtrB = 화면 주소
	ldx	#$00
	lda	(PtrA,x)
	eor	(PtrB),y                ; 화면과 XOR
	and	#$7F                    ; 색 비트(비트 7)는 빼고 비교한다
	cmp	TileColor
	bne	CheckStepRts
	inc	ContactFlag
CheckStepRts:
	rts

; 망치 그림은 20줄 x 4바이트라 위치 계산이 다르다
CheckStepHammer:
	jsr	GetFloorPixel           ; TileColor = 이 자리의 바닥 색
	lda	MarioY
	clc
	adc	#$10
	tay
	lda	MarioImg
	sta	PtrA
	lda	MarioImg+1
	sta	PtrA+1
	lda	PtrA
	clc
	adc	#$41
	sta	PtrA
	bcc	CheckStepHammerCmp
	inc	PtrA+1
; 마리오를 뺀 배경이 바닥 색과 같은가
CheckStepHammerCmp:
	lda	MarioX
	sta	DrawCol
	inc	DrawCol
	jsr	SetRowPtr               ; PtrB = 화면 주소
	ldx	#$00
	lda	(PtrA,x)
	eor	(PtrB),y                ; 화면과 XOR
	and	#$7F                    ; 색 비트(비트 7)는 빼고 비교한다
	cmp	TileColor
	bne	CheckStepHammerRts
	inc	ContactFlag
CheckStepHammerRts:
	rts

; ----------------------------------------------------------------------
; 점프 중 망치에 닿았는지 확인하고, 닿았으면 망치를 지우고 마리오를 망치 그림으로 바꾼다
; ----------------------------------------------------------------------
CheckHammerPickup:
	ldx	Stage                   ; 스테이지 종류: 0 통, 1 리벳, 2 엘리베이터, 3 컨베이어
	lda	Hammer1X,x              ; $FF = 이 스테이지에는 망치가 없음
	cmp	MarioX                  ; 망치 1의 열과 같은가
	beq	CheckHammer1
; 망치 1 이 아니면 망치 2 를 확인한다
CheckHammer2Jmp:
	jmp	CheckHammer2

; 줄 범위가 맞고 아직 남아 있으면 집는다
CheckHammer1:
	lda	MarioY                  ; 마리오 현재 Y (화면 줄, 그림 위쪽)
	cmp	Hammer1Y,x              ; 망치 1의 줄 범위 시작(스테이지별)
	bcc	CheckHammer2Jmp
	cmp	Hammer1YEnd,x           ; 망치 1 줄 범위 끝
	bcs	CheckHammer2Jmp
	lda	Hammer1Used,x           ; 이미 가져갔나
	bne	CheckHammer2Jmp
	inc	Hammer1Used,x
	lda	#$01
	sta	HasHammer               ; 망치를 들었다
	lda	Hammer1X,x
	sta	DrawCol
	inc	DrawCol
	lda	Hammer1Y,x
	clc
	adc	#$0F
	sta	DrawRow
; 망치 그림을 지우고, 보통 마리오를 지우고, 망치 마리오를 그린다
TakeHammer:
	lda	#<Spr_Hammer            ; 그림: 망치
	sta	PtrA
	lda	#>Spr_Hammer
	sta	PtrA+1
	lda	#$01
	sta	SprW                    ; 너비 1바이트
	lda	#$08
	sta	SprH                    ; 높이 8줄
	jsr	DrawSprite              ; XOR 로 그린다(이미 있으면 지워진다)
	lda	MarioImg                ; 지금 화면에 그려진 마리오 그림 주소
	sta	PtrA
	lda	MarioImg+1
	sta	PtrA+1
	lda	#$10
	sta	SprH                    ; 높이 16줄
	lda	#$03
	sta	SprW                    ; 너비 3바이트
	lda	MarioY
	sta	DrawRow
	lda	MarioX
	sta	DrawCol
	jsr	DrawSprite              ; XOR 로 그린다(이미 있으면 지워진다)
	lda	#$14
	sta	SprH                    ; 높이 20줄
	sta	MarioH                  ; 마리오 그림 높이(16 또는 20)
	lda	#$04
	sta	SprW
	sta	MarioW                  ; 마리오 그림 너비(3 또는 4)
	lda	MarioY
	sec
	sbc	#$04                    ; 망치 그림은 4줄 더 높다
	sta	MarioY
	sta	DrawRow
	lda	MarioX
	sta	DrawCol
	lda	#$00
	sta	HammerSwing             ; 망치 휘두르기 0~9
	ldx	MarioShift              ; 마리오 그림의 픽셀 위상 0~6 (한 단계 = 2픽셀)
	lda	MarioFacing             ; 방향: 0 왼쪽, 1 오른쪽
	bne	TakeHammerRight
	lda	#<Spr_HamUpL            ; 그림: 망치를 든 마리오(왼쪽)
	clc
	adc	Ofs80Lo,x               ; 위상별 그림 오프셋
	sta	PtrA
	sta	MarioImg
	lda	#>Spr_HamUpL
	adc	Ofs80Hi,x               ; 오프셋 상위 바이트
	sta	PtrA+1
	sta	MarioImg+1
	jsr	DrawSprite              ; XOR 로 그린다(이미 있으면 지워진다)
	rts

; 오른쪽을 보고 있을 때
TakeHammerRight:
	lda	#<Spr_HamUpR            ; 그림: 망치를 든 마리오(오른쪽)
	clc
	adc	Ofs80Lo,x               ; 위상별 그림 오프셋
	sta	PtrA
	sta	MarioImg                ; 지금 화면에 그려진 마리오 그림 주소
	lda	#>Spr_HamUpR
	adc	Ofs80Hi,x               ; 오프셋 상위 바이트
	sta	PtrA+1
	sta	MarioImg+1
	jsr	DrawSprite              ; XOR 로 그린다(이미 있으면 지워진다)
	rts

; 망치 2 의 열과 같은가
CheckHammer2:
	ldx	Stage                   ; 스테이지 종류: 0 통, 1 리벳, 2 엘리베이터, 3 컨베이어
	lda	Hammer2X,x              ; 망치 2 의 열
	cmp	MarioX                  ; 마리오 현재 X
	beq	CheckHammer2Y
CheckHammer2Rts:
	rts

; 줄 범위가 맞고 아직 남아 있으면 집는다
CheckHammer2Y:
	lda	MarioY                  ; 마리오 현재 Y (화면 줄, 그림 위쪽)
	cmp	Hammer2Y,x              ; 망치 2 줄 범위 시작
	bcc	CheckHammer2Rts
	cmp	Hammer2YEnd,x           ; 망치 2 줄 범위 끝
	bcs	CheckHammer2Rts
	lda	Hammer2Used,x           ; 망치 2 를 이미 가져갔으면 0 이 아님
	bne	CheckHammer2Rts
	inc	Hammer2Used,x
	lda	#$01
	sta	HasHammer               ; 망치를 들었다
	lda	Hammer2X,x
	sta	DrawCol
	inc	DrawCol
	lda	Hammer2Y,x
	clc
	adc	#$0F
	sta	DrawRow
	jmp	TakeHammer

; 망치 시간이 끝나 보통 마리오로 되돌린다
DropHammer:
	lda	MarioImg
	sta	PtrA
	lda	MarioImg+1
	sta	PtrA+1
	lda	#$04
	sta	SprW                    ; 너비 4바이트
	lda	#$14
	sta	SprH                    ; 높이 20줄
	lda	MarioX
	sta	DrawCol
	lda	MarioY
	sta	DrawRow
	jsr	DrawSprite              ; XOR 로 그린다(이미 있으면 지워진다)
	lda	#$03
	sta	SprW
	lda	#$10
	sta	SprH                    ; 높이 16줄
	lda	MarioX
	sta	DrawCol
	lda	MarioY
	clc
	adc	#$04
	sta	MarioY
	sta	DrawRow
	lda	#$00
	sta	HasHammer               ; 망치 없음
	sta	HammerSwing             ; 망치 휘두르기 0~9
	sta	HammerTimer             ; 망치를 쓴 시간 0~$23, 다 차면 망치가 사라진다
	lda	MarioFacing             ; 방향: 0 왼쪽, 1 오른쪽
	bne	DropHammerRight
	ldx	MarioShift              ; 마리오 그림의 픽셀 위상 0~6 (한 단계 = 2픽셀)
	lda	#<Spr_WalkL             ; 그림: 마리오 왼쪽 걷기(위상 7장)
	clc
	adc	Ofs48Lo,x               ; 위상별 그림 오프셋
	sta	PtrA
	sta	MarioImg                ; 지금 화면에 그려진 마리오 그림 주소
	lda	#>Spr_WalkL
	adc	Ofs48Hi,x               ; 오프셋 상위 바이트
	sta	PtrA+1
	sta	MarioImg+1
	jsr	DrawSprite              ; XOR 로 그린다(이미 있으면 지워진다)
	jmp	MainLoop                ; 다음 프레임으로

; 오른쪽을 보고 있을 때
DropHammerRight:
	ldx	MarioShift              ; 마리오 그림의 픽셀 위상 0~6 (한 단계 = 2픽셀)
	lda	#<Spr_WalkR             ; 그림: 마리오 오른쪽 걷기
	clc
	adc	Ofs48Lo,x               ; 위상별 그림 오프셋
	sta	PtrA
	sta	MarioImg
	lda	#>Spr_WalkR
	adc	Ofs48Hi,x               ; 오프셋 상위 바이트
	sta	PtrA+1
	sta	MarioImg+1
	jsr	DrawSprite              ; XOR 로 그린다(이미 있으면 지워진다)
	jmp	MainLoop                ; 다음 프레임으로

; ----------------------------------------------------------------------
; 사다리 오르기. 3, 6, 9번은 스테이지 0의 부러진 사다리라 꼭대기에서 막힌다
; ----------------------------------------------------------------------
ClimbUp:
	ldx	LadderIdx               ; 타고 있는 사다리 번호, $FF = 없음
	lda	LadderTopY,x            ; 사다리 위 끝에 섰을 때의 MarioY. 스테이지마다 16칸, $FF = 없음
	cmp	MarioY                  ; 마리오 현재 Y (화면 줄, 그림 위쪽)
	bne	ClimbUpMove
	cpx	#$03                    ; 부러진 사다리의 꼭대기
	beq	ClimbBlocked
	cpx	#$06
	beq	ClimbBlocked
	cpx	#$09
	beq	ClimbBlocked
	lda	#$FF
	sta	LadderIdx               ; 사다리에서 벗어남
	jmp	MainLoop                ; 다음 프레임으로

; 더 오를 수 없으므로 제자리에 머문다
ClimbBlocked:
	jmp	ClimbIdleDelay

; $30, $31번(컨베이어의 움직이는 사다리)은 사다리가 올라와 있을 때만 끝까지 오를 수 있다
ClimbUpMove:
	lda	MarioY
	sta	MarioNewY               ; 마리오 새 Y
	lda	LadderIdx
	cmp	#$30                    ; 움직이는 사다리($30, $31)인가
	bcc	ClimbUpDec
	cmp	#$32
	bcs	ClimbUpDec
	lda	MoveLadderY             ; 움직이는 사다리의 줄
	cmp	#$44                    ; 사다리가 충분히 올라와 있어야 한다
	bcc	ClimbUpDec
	lda	MarioY
	cmp	#$3F
	bcc	ClimbUpDec
	cmp	MoveLadderY
	beq	ClimbUpDone
	bcc	ClimbUpDone
; 한 줄 위로
ClimbUpDec:
	dec	MarioNewY
; 사다리 그림 갱신으로
ClimbUpDone:
	jmp	ClimbAnimTick

; ----------------------------------------------------------------------
; 사다리 내려가기. 아래 끝에 닿으면 사다리에서 벗어난다
; ----------------------------------------------------------------------
ClimbDown:
	ldx	LadderIdx               ; 타고 있는 사다리 번호, $FF = 없음
	lda	LadderBotY,x            ; 사다리 아래 끝에 섰을 때의 MarioY
	cmp	MarioY                  ; 마리오 현재 Y (화면 줄, 그림 위쪽)
	bne	ClimbDownMove
	lda	#$FF
	sta	LadderIdx               ; 사다리에서 벗어남
	jmp	MainLoop                ; 다음 프레임으로

; 한 줄 아래로
ClimbDownMove:
	lda	MarioY
	sta	MarioNewY               ; 마리오 새 Y
	inc	MarioNewY
; ClimbAnim 을 0~6 으로 돌린다
ClimbAnimTick:
	lda	ClimbAnim               ; 사다리 그림 전환 카운터
	cmp	#$06
	bcc	ClimbAnimInc
	lda	#$FF
	sta	ClimbAnim
; 다음 그림 단계
ClimbAnimInc:
	inc	ClimbAnim
	jmp	ClimbDraw

; ----------------------------------------------------------------------
; 사다리에서 좌우 입력. 양 끝에 있을 때만 사다리를 벗어난다
; ----------------------------------------------------------------------
ClimbSide:
	ldx	LadderIdx               ; 타고 있는 사다리 번호, $FF = 없음
	lda	LadderTopY,x            ; 사다리 위 끝에 섰을 때의 MarioY. 스테이지마다 16칸, $FF = 없음
	cmp	MarioY                  ; 마리오 현재 Y (화면 줄, 그림 위쪽)
	beq	ClimbSideTop
	lda	LadderBotY,x            ; 사다리 아래 끝에 섰을 때의 MarioY
	cmp	MarioY
	beq	ClimbSideOff
	jmp	ClimbIdleDelay

; 꼭대기에 있어도 부러진 사다리면 벗어날 수 없다
ClimbSideTop:
	cpx	#$03
	beq	ClimbIdleDelay
	cpx	#$06
	beq	ClimbIdleDelay
	cpx	#$09
	beq	ClimbIdleDelay
; 사다리에서 벗어난다
ClimbSideOff:
	lda	#$FF
	sta	LadderIdx               ; 사다리에서 벗어남
; 사다리에서 멈춰 있을 때도 같은 속도가 되도록 지연한다
ClimbIdleDelay:
	lda	Stage                   ; 스테이지 종류: 0 통, 1 리벳, 2 엘리베이터, 3 컨베이어
	bne	ClimbDelayOther         ; 통 스테이지가 아니면
	ldx	BarrelCount             ; 화면에 있는 통 수
	lda	BarrelDelay,x           ; 통 수별 지연
	jmp	ClimbDelayGo

; 통 스테이지가 아닌 경우
ClimbDelayOther:
	cmp	#$03
	beq	ClimbDelayPie
	cmp	#$02
	beq	ClimbDelaySpring
	ldx	FbCount                 ; 불덩이 수
	lda	FbDelay,x               ; 불덩이 수별 지연
	sta	SprW
	lda	Ovl_KongBeat
	beq	ClimbDelayFb
	lda	#$00
	sta	Ovl_KongBeat
	lda	SprW
	cmp	#$11
	bcc	ClimbDelaySnd
; 첫 프레임만 지연을 줄인다
ClimbDelayFirst:
	sec
	sbc	#$10
	sta	SprW
; 불덩이 수로 정한 지연
ClimbDelayFb:
	lda	SprW
	jmp	ClimbDelayGo

; 스프링 수로 정한 지연
ClimbDelaySpring:
	ldx	SpringCount             ; 화면에 있는 스프링 수
	lda	SpringDelay,x           ; 스프링 수별 지연
	jmp	ClimbDelayGo

; 컨베이어 스테이지는 항상 $28
ClimbDelayPie:
	lda	#$28
; 지연 실행
ClimbDelayGo:
	cmp	#$01
	beq	ClimbDelaySnd
	jsr	WAIT                    ; 모니터 지연 루틴
; 걷는 소리 자리도 같은 시간만큼 쉰다
ClimbDelaySnd:
	lda	WalkSndTimer            ; 4프레임에 한 번 걷는 소리
	bne	ClimbDelayDone
	jsr	WalkSilence             ; 소리 없이 같은 시간만큼 쉰다
; 그림을 바꾸지 않고 다음 프레임으로
ClimbDelayDone:
	jmp	MainLoop                ; 다음 프레임으로

; ----------------------------------------------------------------------
; 마리오와 같은 열에 있고 위(또는 아래) 끝이 +-1줄 안에 있는 사다리를 찾는다. LadderDir: 1 위로, 0 아래로
; ----------------------------------------------------------------------
FindLadder:
	ldx	Stage                   ; 스테이지 종류: 0 통, 1 리벳, 2 엘리베이터, 3 컨베이어
	lda	LadderBase,x            ; 이 스테이지 사다리 표의 시작
	tay
	ldx	#$00
; 열이 같은 사다리를 찾는다
FindLadderLoop:
	lda	LadderX,y               ; 사다리의 MarioX
	cmp	MarioX                  ; 마리오 현재 X
	beq	FindLadderHit
; 다음 사다리. 16개를 다 봤으면 실패
FindLadderNext:
	inx
	iny
	cpx	#$10
	bne	FindLadderLoop
; 사다리가 없으면 점프 버튼 확인으로
FindLadderNone:
	jmp	CheckJumpBtn

; 열이 같다. 위 끝, 아래 끝과 현재 줄을 비교한다
FindLadderHit:
	lda	LadderTopY,y            ; 사다리 위 끝에 섰을 때의 MarioY. 스테이지마다 16칸, $FF = 없음
	sta	SprW
	sec
	sbc	#$01
	sta	TileColor
	clc
	adc	#$02
	sta	Temp56
	lda	MarioY                  ; 마리오 현재 Y (화면 줄, 그림 위쪽)
	cmp	SprW
	beq	FindLadderTop
	cmp	TileColor
	beq	FindLadderTop
	cmp	Temp56
	beq	FindLadderTop
	lda	LadderBotY,y            ; 사다리 아래 끝에 섰을 때의 MarioY
	sta	SprW
	sec
	sbc	#$01
	sta	TileColor
	clc
	adc	#$02
	sta	Temp56
	lda	MarioY
	cmp	SprW
	beq	FindLadderBottom
	cmp	TileColor
	beq	FindLadderBottom
	cmp	Temp56
	beq	FindLadderBottom
	jmp	FindLadderNext

; 아래 끝에 있다. 위로 누른 경우에만 탄다
FindLadderBottom:
	lda	LadderDir               ; 사다리 입력 방향: 1 위, 0 아래
	beq	FindLadderNone
	sty	LadderIdx               ; 타고 있는 사다리 번호, $FF = 없음
	jmp	ClimbUp

; 위 끝에 있다. 아래로 누른 경우에만 탄다
FindLadderTop:
	lda	LadderDir
	bne	FindLadderNone
	sty	LadderIdx
	jmp	ClimbDown

; ----------------------------------------------------------------------
; 망치를 들고 왼쪽으로 걷기
; ----------------------------------------------------------------------
HammerWalkLeft:
	lda	#$00
	sta	MarioFacing             ; 왼쪽을 본다
	lda	WalkSndTimer            ; 4프레임에 한 번 걷는 소리
	bne	HammerLeftStep
	jsr	WalkSound               ; 걷는 소리
; 망치를 든 상태의 한 걸음(왼쪽)
HammerLeftStep:
	lda	MarioX                  ; 마리오 현재 X
	sta	MarioNewX               ; 마리오 새 X (바이트 열 0~39)
	lda	MarioY                  ; 마리오 현재 Y (화면 줄, 그림 위쪽)
	sta	MarioNewY               ; 마리오 새 Y
	lda	MarioShift              ; 마리오 그림의 픽셀 위상 0~6 (한 단계 = 2픽셀)
	cmp	#$04                    ; 다음 걸음이 바이트 경계를 넘는가
	beq	HammerLeftByte
	cmp	#$00
	bne	HammerLeftPix
	lda	MarioNewX
	bne	HammerLeftWrap
	jmp	HammerStandLeftImg

; 위상을 6 으로 되돌린다
HammerLeftWrap:
	lda	#$07
	sta	MarioShift
; 한 바이트 왼쪽
HammerLeftByte:
	dec	MarioNewX
; 2픽셀 왼쪽
HammerLeftPix:
	dec	MarioShift
; HammerSwing < 5 면 망치를 든 그림, 아니면 내려친 그림. 남은 시간이 적으면($19 이상) 망치 색이 바뀐다
SetHammerLeftImg:
	ldx	MarioShift
	lda	HammerSwing             ; 망치 휘두르기 0~9
	cmp	#$05
	bcs	SetHammerLeftDown
	lda	#<Spr_HamUpL            ; 그림: 망치를 든 마리오(왼쪽)
	clc
	adc	Ofs80Lo,x               ; 위상별 그림 오프셋
	sta	MarioNewImg             ; 새 그림 주소
	sta	NextImgLo               ; 다음 프레임에서 지울 때 쓸 사본
	lda	#>Spr_HamUpL
; 4바이트 x 20줄 그림으로 설정(SetImg16 의 망치 버전)
SetImg20:
	adc	Ofs80Hi,x               ; 오프셋 상위 바이트
	sta	MarioNewImg+1
	sta	NextImgHi               ; NextImgLo 의 상위 바이트
	lda	#$14
	sta	SprH                    ; 높이 20줄
	lda	#$04
	sta	MarioW                  ; 마리오 그림 너비(3 또는 4)
	jmp	DrawMario               ; 마리오를 그리러 간다

; 내려친 그림(왼쪽)
SetHammerLeftDown:
	lda	HammerTimer             ; 망치를 쓴 시간 0~$23, 다 차면 망치가 사라진다
	cmp	#$19
	bcs	SetHammerLeftDown2
	lda	#<Spr_HamDnL            ; 그림: 망치를 내려친 마리오(왼쪽)
	clc
	adc	Ofs80Lo,x               ; 위상별 그림 오프셋
	sta	MarioNewImg             ; 새 그림 주소
	sta	NextImgLo               ; 다음 프레임에서 지울 때 쓸 사본
	lda	#>Spr_HamDnL
	jmp	SetImg20

; 내려친 그림(왼쪽), 시간이 얼마 안 남음
SetHammerLeftDown2:
	lda	#<Spr_HamDnL2           ; 그림: 망치 왼쪽, 시간이 얼마 안 남았을 때의 색
	clc
	adc	Ofs80Lo,x               ; 위상별 그림 오프셋
	sta	MarioNewImg             ; 새 그림 주소
	sta	NextImgLo               ; 다음 프레임에서 지울 때 쓸 사본
	lda	#>Spr_HamDnL2
	jmp	SetImg20

; ----------------------------------------------------------------------
; 망치를 들고 오른쪽으로 걷기
; ----------------------------------------------------------------------
HammerWalkRight:
	lda	#$01
	sta	MarioFacing             ; 오른쪽을 본다
	lda	WalkSndTimer            ; 4프레임에 한 번 걷는 소리
	bne	HammerRightStep
	jsr	WalkSound               ; 걷는 소리
; 망치를 든 상태의 한 걸음(오른쪽)
HammerRightStep:
	lda	MarioX                  ; 마리오 현재 X
	sta	MarioNewX               ; 마리오 새 X (바이트 열 0~39)
	lda	MarioY                  ; 마리오 현재 Y (화면 줄, 그림 위쪽)
	sta	MarioNewY               ; 마리오 새 Y
	lda	MarioShift              ; 마리오 그림의 픽셀 위상 0~6 (한 단계 = 2픽셀)
	cmp	#$03                    ; 다음 걸음이 바이트 경계를 넘는가
	beq	HammerRightByte
	cmp	#$06
	bne	HammerRightPix
	lda	MarioNewX
	cmp	#$23
	bcc	HammerRightWrap
	jmp	HammerStandRightImg

; 위상을 0 으로 되돌린다
HammerRightWrap:
	lda	#$FF
	sta	MarioShift
; 한 바이트 오른쪽
HammerRightByte:
	inc	MarioNewX
; 2픽셀 오른쪽
HammerRightPix:
	inc	MarioShift
; 망치를 든 그림(오른쪽)
SetHammerRightImg:
	ldx	MarioShift
	lda	HammerSwing             ; 망치 휘두르기 0~9
	cmp	#$05
	bcs	SetHammerRightDown
	lda	#<Spr_HamUpR            ; 그림: 망치를 든 마리오(오른쪽)
	clc
	adc	Ofs80Lo,x               ; 위상별 그림 오프셋
	sta	MarioNewImg             ; 새 그림 주소
	sta	NextImgLo               ; 다음 프레임에서 지울 때 쓸 사본
	lda	#>Spr_HamUpR
	jmp	SetImg20

; 내려친 그림(오른쪽)
SetHammerRightDown:
	lda	HammerTimer             ; 망치를 쓴 시간 0~$23, 다 차면 망치가 사라진다
	cmp	#$19
	bcs	SetHammerRightDown2
	lda	#<Spr_HamDnR            ; 그림: 망치를 내려친 마리오(오른쪽)
	clc
	adc	Ofs80Lo,x               ; 위상별 그림 오프셋
	sta	MarioNewImg             ; 새 그림 주소
	sta	NextImgLo               ; 다음 프레임에서 지울 때 쓸 사본
	lda	#>Spr_HamDnR
	jmp	SetImg20

; 내려친 그림(오른쪽), 시간이 얼마 안 남음
SetHammerRightDown2:
	lda	#<Spr_HamDnR2           ; 그림: 망치 오른쪽, 시간이 얼마 안 남았을 때의 색
	clc
	adc	Ofs80Lo,x               ; 위상별 그림 오프셋
	sta	MarioNewImg             ; 새 그림 주소
	sta	NextImgLo               ; 다음 프레임에서 지울 때 쓸 사본
	lda	#>Spr_HamDnR2
	jmp	SetImg20

; 망치를 들고 왼쪽을 보고 서 있기
HammerStandLeft:
	lda	WalkSndTimer
	bne	HammerStandLeftImg
	jsr	WalkSilence             ; 소리 없이 같은 시간만큼 쉰다
; 위치는 그대로, 망치만 휘두른다
HammerStandLeftImg:
	lda	MarioX
	sta	MarioNewX
	lda	MarioY
	sta	MarioNewY
	ldx	MarioShift
	lda	HammerSwing
	cmp	#$05
	bcs	HammerStandLeftDn
	lda	#<Spr_HamUpL            ; 그림: 망치를 든 마리오(왼쪽)
	clc
	adc	Ofs80Lo,x               ; 위상별 그림 오프셋
	sta	MarioNewImg             ; 새 그림 주소
	sta	NextImgLo               ; 다음 프레임에서 지울 때 쓸 사본
	lda	#>Spr_HamUpL
	jmp	SetImg20

; 내려친 그림으로
HammerStandLeftDn:
	jmp	SetHammerLeftDown

; 내려친 그림으로
HammerStandRightDn:
	jmp	SetHammerRightDown

; 망치를 들고 오른쪽을 보고 서 있기
HammerStandRight:
	lda	WalkSndTimer
	bne	HammerStandRightImg
	jsr	WalkSilence             ; 소리 없이 같은 시간만큼 쉰다
; 위치는 그대로, 망치만 휘두른다
HammerStandRightImg:
	lda	MarioX                  ; 마리오 현재 X
	sta	MarioNewX               ; 마리오 새 X (바이트 열 0~39)
	lda	MarioY                  ; 마리오 현재 Y (화면 줄, 그림 위쪽)
	sta	MarioNewY               ; 마리오 새 Y
	ldx	MarioShift              ; 마리오 그림의 픽셀 위상 0~6 (한 단계 = 2픽셀)
	lda	HammerSwing             ; 망치 휘두르기 0~9
	cmp	#$05
	bcs	HammerStandRightDn
	lda	#<Spr_HamUpR            ; 그림: 망치를 든 마리오(오른쪽)
	clc
	adc	Ofs80Lo,x               ; 위상별 그림 오프셋
	sta	MarioNewImg             ; 새 그림 주소
	sta	NextImgLo               ; 다음 프레임에서 지울 때 쓸 사본
	lda	#>Spr_HamUpR
	jmp	SetImg20

; ----------------------------------------------------------------------
; 점프 1프레임 처리. JumpFrame(0~26)으로 JumpStepsH, JumpRowsV 표를 읽어 움직인다.
; 0~10프레임은 상승, 11~26프레임은 하강이다. 평지에서는 21프레임째에 착지한다.
; ----------------------------------------------------------------------
DoJump:
	ldx	JumpFrame               ; 점프 프레임 번호 0~26
	lda	JumpStepsH,x            ; 이번 프레임의 가로 스텝 수
	sta	SprW
	lda	MarioX                  ; 마리오 현재 X
	sta	MarioNewX               ; 마리오 새 X (바이트 열 0~39)
	lda	MarioY                  ; 마리오 현재 Y (화면 줄, 그림 위쪽)
	sta	MarioNewY               ; 마리오 새 Y
	lda	MarioImg                ; 지금 화면에 그려진 마리오 그림 주소
	sta	MarioNewImg             ; 새 그림 주소
	lda	MarioImg+1
	sta	MarioNewImg+1
	lda	MarioFacing             ; 방향: 0 왼쪽, 1 오른쪽
	bne	DoJumpRight
	jsr	SetJumpLeftImg
	lda	JumpInPlace             ; 제자리 점프면 가로 이동 없음
	beq	JumpLeftLoop
	jmp	JumpVertical

; 오른쪽 점프
DoJumpRight:
	jsr	SetJumpRightImg
	lda	JumpInPlace
	beq	JumpRightLoop
	jmp	JumpVertical

; SprW 에 담긴 스텝 수만큼 왼쪽으로
JumpLeftLoop:
	lda	SprW
	beq	JumpVertical
	jsr	JumpStepLeft            ; 왼쪽 1스텝
	dec	SprW
	jmp	JumpLeftLoop

; SprW 에 담긴 스텝 수만큼 오른쪽으로
JumpRightLoop:
	lda	SprW
	beq	JumpVertical
	jsr	JumpStepRight           ; 오른쪽 1스텝
	dec	SprW
	jmp	JumpRightLoop

; 세로 이동
JumpVertical:
	ldx	JumpFrame
	lda	JumpRowsV,x             ; 이번 프레임의 세로 줄 수
	sta	SprW
	cpx	#$0B                    ; 11프레임째부터 하강
	bcs	JumpFallLoop
; 올라간다
JumpRiseLoop:
	lda	SprW
	beq	JumpDrawSize
	dec	MarioNewY
	dec	SprW
	jmp	JumpRiseLoop

; 내려간다
JumpFallLoop:
	lda	SprW
	beq	JumpDrawSize
	inc	MarioNewY
	dec	SprW
	jmp	JumpFallLoop

; 그림 크기를 정한다(망치를 들었으면 4 x 20)
JumpDrawSize:
	lda	#$10
	sta	SprH                    ; 높이 16줄
	lda	#$03
	sta	MarioW                  ; 마리오 그림 너비(3 또는 4)
	lda	HasHammer               ; 망치를 들었으면 1. 불덩이 루틴도 그림 색 선택에 쓴다
	beq	JumpNextFrame
	inc	MarioW
	lda	#$14
	sta	SprH                    ; 높이 20줄
; 27프레임이 다 지나면 점프 상태를 끝내고 FallCount = 3 으로 만든다(어디에도 착지하지 못하면 추락사)
JumpNextFrame:
	inc	JumpFrame
	lda	JumpFrame
	cmp	#$1B                    ; 27프레임이 끝났나
	bne	JumpSound
	lda	#$00
	sta	JumpFrame               ; 점프 프레임 초기화
	sta	Jumping                 ; 점프 끝
	sta	JumpInPlace
	sta	KeyDirX                 ; 키보드 가로: 0 중립, 1 왼쪽, 2 오른쪽
	lda	#$03
	sta	FallCount               ; 3 이면 다음 바닥 검사에서 추락사로 처리된다
	sta	JumpCooldown            ; 착지 직후 다시 점프하지 못하는 시간
	jmp	DrawMario               ; 마리오를 그리러 간다

; 점프 소리. 프레임마다 음높이가 다르다
JumpSound:
	ldx	JumpFrame
.if VERSION = 0
	lda	JumpPitch,x             ; JumpFrame 26 은 표를 1바이트 넘어 HiresLo 의 첫 값(0)을 읽는다
	sta	SndPitch
	lda	#$03
	sta	SndDur                  ; 길이
	jsr	PlayTone                ; 한 음 내기
.else
	lda	PatJumpPitch,x		; NES 풍 점프 소리
	sta	SndPitch
	jsr	PatJumpTone
	nop
	nop
	nop
	nop
.endif
	ldx	#$00
	ldy	#$03
; 짧은 대기
JumpSoundWait:
	inx
	bne	JumpSoundWait
	dey
	bne	JumpSoundWait
	jmp	DrawMario               ; 마리오를 그리러 간다

; ----------------------------------------------------------------------
; 점프 중 왼쪽으로 1스텝. 왼쪽 끝이면 방향을 뒤집는다(벽에 튕김)
; ----------------------------------------------------------------------
JumpStepLeft:
	lda	MarioShift              ; 마리오 그림의 픽셀 위상 0~6 (한 단계 = 2픽셀)
	cmp	#$04                    ; 다음 걸음이 바이트 경계를 넘는가
	beq	JumpLeftByte
	cmp	#$00
	bne	JumpLeftPix
	lda	MarioNewX               ; 마리오 새 X (바이트 열 0~39)
	bne	JumpLeftWrap
	inc	MarioFacing             ; 왼쪽 끝 -> 오른쪽으로 튕김
	rts

; 위상을 6 으로 되돌린다
JumpLeftWrap:
	lda	#$07
	sta	MarioShift
; 한 바이트 왼쪽
JumpLeftByte:
	dec	MarioNewX
; 2픽셀 왼쪽
JumpLeftPix:
	dec	MarioShift

; ----------------------------------------------------------------------
; 위상에 맞는 왼쪽 점프 그림
; ----------------------------------------------------------------------
SetJumpLeftImg:
	ldx	MarioShift              ; 마리오 그림의 픽셀 위상 0~6 (한 단계 = 2픽셀)
	lda	HasHammer               ; 망치를 들었으면 1. 불덩이 루틴도 그림 색 선택에 쓴다
	bne	SetJumpLeftHammer
	lda	#<Spr_JumpL             ; 그림: 마리오 왼쪽 점프
	clc
	adc	Ofs48Lo,x               ; 위상별 그림 오프셋
	sta	MarioNewImg             ; 새 그림 주소
	sta	NextImgLo               ; 다음 프레임에서 지울 때 쓸 사본
	lda	#>Spr_JumpL
; 상위 바이트 계산(오른쪽 점프와 함께 쓴다)
SetJumpImgHi:
	adc	Ofs48Hi,x               ; 오프셋 상위 바이트
; 새 그림 주소로 저장
SetJumpImgSave:
	sta	MarioNewImg+1
	sta	NextImgHi               ; NextImgLo 의 상위 바이트
	rts

; 망치를 든 채 점프
SetJumpLeftHammer:
	lda	#<Spr_HamUpL            ; 그림: 망치를 든 마리오(왼쪽)
	clc
	adc	Ofs80Lo,x               ; 위상별 그림 오프셋
	sta	MarioNewImg             ; 새 그림 주소
	sta	NextImgLo               ; 다음 프레임에서 지울 때 쓸 사본
	lda	#>Spr_HamUpL
	adc	Ofs80Hi,x               ; 오프셋 상위 바이트
	jmp	SetJumpImgSave

; ----------------------------------------------------------------------
; 점프 중 오른쪽으로 1스텝. 열 $24 이상이면 방향을 뒤집는다(벽에 튕김)
; ----------------------------------------------------------------------
JumpStepRight:
	lda	MarioShift              ; 마리오 그림의 픽셀 위상 0~6 (한 단계 = 2픽셀)
	cmp	#$03                    ; 다음 걸음이 바이트 경계를 넘는가
	beq	JumpRightByte
	cmp	#$06
	bne	JumpRightPix
	lda	MarioNewX               ; 마리오 새 X (바이트 열 0~39)
	cmp	#$24                    ; 오른쪽 끝 열
	bcc	JumpRightWrap
	dec	MarioFacing             ; 오른쪽 끝 -> 왼쪽으로 튕김
	rts

; 위상을 0 으로 되돌린다
JumpRightWrap:
	lda	#$FF
	sta	MarioShift
; 한 바이트 오른쪽
JumpRightByte:
	inc	MarioNewX
; 2픽셀 오른쪽
JumpRightPix:
	inc	MarioShift

; ----------------------------------------------------------------------
; 위상에 맞는 오른쪽 점프 그림
; ----------------------------------------------------------------------
SetJumpRightImg:
	ldx	MarioShift              ; 마리오 그림의 픽셀 위상 0~6 (한 단계 = 2픽셀)
	lda	HasHammer               ; 망치를 들었으면 1. 불덩이 루틴도 그림 색 선택에 쓴다
	bne	SetJumpRightHammer
	lda	#<Spr_JumpR             ; 그림: 마리오 오른쪽 점프
	clc
	adc	Ofs48Lo,x               ; 위상별 그림 오프셋
	sta	MarioNewImg             ; 새 그림 주소
	sta	NextImgLo               ; 다음 프레임에서 지울 때 쓸 사본
	lda	#>Spr_JumpR
	jmp	SetJumpImgHi

; 망치를 든 채 점프
SetJumpRightHammer:
	lda	#<Spr_HamUpR            ; 그림: 망치를 든 마리오(오른쪽)
	clc
	adc	Ofs80Lo,x               ; 위상별 그림 오프셋
	sta	MarioNewImg             ; 새 그림 주소
	sta	NextImgLo               ; 다음 프레임에서 지울 때 쓸 사본
	lda	#>Spr_HamUpR
	adc	Ofs80Hi,x               ; 오프셋 상위 바이트
	jmp	SetJumpImgSave

; ----------------------------------------------------------------------
; 아무 데서도 부르지 않는 코드. 키를 하나 기다린다(개발용으로 보임).
; ----------------------------------------------------------------------
WaitKeyUnused:
	bit	KBDSTRB                 ; 키 입력 지움
; 키가 눌릴 때까지 돈다
WaitKeyLoop:
	lda	KBD                     ; 키보드 읽기
	bmi	WaitKeyGot
	jmp	WaitKeyLoop

; 키 입력을 지운다
WaitKeyGot:
	bit	KBDSTRB                 ; 키 입력 지움
	rts
