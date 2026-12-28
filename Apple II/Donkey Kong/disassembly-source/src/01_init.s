; ==========================================================================
; 시작, 변수 초기화, 화면 구성
; ==========================================================================
; 부팅부터 스테이지 시작까지의 준비 코드다.
; 흐름: ColdStart -> Boot(로딩 화면) -> LoadTitle(메뉴, 15_ui_sound.s) -> NewGame -> StartStage -> MainLoop
; StartStage 는 다음 스테이지로 넘어갈 때와 죽은 뒤 다시 시작할 때 모두 불린다.
; 점수, 목숨, 레벨은 플레이어별 배열에 있어 StartStage 가 지우지 않는다.

; 콜드 스타트. 이 자리 바로 뒤에 게임 변수가 들어 있다.
ColdStart:
	jmp	Boot

; 게임 변수 ($4003-$4102). 디스크에는 0 으로 저장되어 있다
SpringX:        .res 3, $00     ; 스프링 X, $FF = 빈 자리
SpringY:        .res 3, $00     ; 스프링 Y
SpringShift:    .res 3, $00     ; 스프링 위상
SpringPose:     .res 3, $00     ; 스프링 그림: 0 납작, 1 늘어남
SpringStep:     .res 3, $00     ; 궤적 스텝
SpringPath:     .res 3, $00     ; 궤적 종류
RivetGone:      .res 8, $00     ; $FF = 이미 없앤 리벳
LiftNewY:       .res 6, $00     ; 엘리베이터 새 Y
LiftY:          .res 6, $00     ; 엘리베이터 현재 Y
Score:          .res 16, $00    ; 점수 배열. 플레이어마다 8바이트(앞 6바이트 사용), 한 바이트에 한 자리, 낮은 자리부터
BarrelShift:    .res 10, $00    ; 통 위상 0~6
BarrelX:        .res 10, $00    ; 통 X, $FF = 빈 자리, $FE = 특수 통이 예약한 자리
BarrelY:        .res 10, $00    ; 통 Y
BarrelFall:     .res 10, $00    ; 0 이 아니면 떨어지는 중
FbFloor:        .res 10, $00    ; 불덩이가 있는 층
Hammer1Used:    .res 5, $00     ; 스테이지별, 0 이 아니면 이미 가져감
Hammer2Used:    .res 5, $00     ; 망치 2 를 이미 가져갔으면 0 이 아님
FbShift:        .res 5, $00     ; 불덩이 위상
FbX:            .res 5, $00     ; 불덩이 X, $FF = 빈 자리
FbY:            .res 5, $00     ; 불덩이 Y
FbLadder:       .res 5, $00     ; 타고 있는 사다리, $FF = 없음
FbDir:          .res 5, $00     ; 0 왼쪽, 1 오른쪽
FbClimb:        .res 5, $00     ; 1 위로, 2 아래로
FbBlue:         .res 5, $00     ; 지금 파란색으로 그려져 있으면 1
FireBlue:       .res 5, $00     ; 불이 파란색으로 그려져 있으면 1
FireY:          .res 5, $00     ; 불 Y
FireX:          .res 5, $00     ; 불 X, $FF = 빈 자리
FireShift:      .res 5, $00     ; 불 위상
FireDir:        .res 5, $00     ; 불 방향: 0 왼쪽, 1 오른쪽
FireLadder:     .res 5, $00     ; 불이 타고 있는 사다리, $FF = 없음
FireClimb:      .res 5, $00     ; 1 위로, 2 아래로
PieY:           .res 5, $00     ; 파이 Y
PieX:           .res 5, $00     ; 파이 X, $FF = 빈 자리
PieShift:       .res 5, $00     ; 파이 위상
PieDir:         .res 5, $00     ; 파이 방향: 0 왼쪽, 1 오른쪽
ItemTaken:      .res 16, $00    ; 스테이지 x 4 + 아이템 번호
RivetTouched:   .res 8, $00     ; 밟고 있는 리벳
PopupX:         .res 2, $00     ; 점수 표시 위치
PopupY:         .res 2, $00     ; 점수 표시 줄
PopupTimer:     .res 2, $00     ; 점수 표시 남은 시간
PopupValue:     .res 4, $00     ; 백 단위 숫자(뒤 2바이트는 쓰지 않음)
Lives:          .res 2, $00     ; 남은 목숨
ExtraGiven:     .res 2, $00     ; 7000점 보너스 목숨을 이미 줬으면 1
StageSeq:       .res 2, $00     ; StageOrder 표의 위치
HowHighNo:      .res 2, $00     ; 이번 레벨에서 몇 번째 스테이지인지
Level:          .res 2, $00     ; 난이도용 레벨(최대 5)
LevelShown:     .res 2, $00     ; 화면에 쓰는 레벨 - 1
HiScore:        .res 4, $00     ; 최고 점수, 낮은 자리부터
		.byte $A2,$00	; 쓰이지 않는 LDX #$00. 실행하면 HiScore 의 윗자리 2개로 쓰인다

; ----------------------------------------------------------------------
; 부팅 직후 한 번만 실행. 로딩 화면($2000)을 잠시 보여준 뒤 타이틀 메뉴로 간다.
; ----------------------------------------------------------------------
Boot:
	ldx	#$00
; 최고 점수 6자리를 0으로
BootClrHi:
	lda	#$00                    ; 최고 점수를 0으로
	sta	HiScore,x               ; 최고 점수, 낮은 자리부터
	inx
	cpx	#$06
	bne	BootClrHi
	lda	#$00
	sta	KeyboardMode            ; 조이스틱
	sta	RESETVEC
	lda	#$C6                    ; 리셋하면 모니터 부트($C600)로 가도록 벡터 설정
	sta	RESETVEC+1
	eor	#$A5                    ; DOS 규칙: 상위 바이트 XOR $A5
	sta	RESETVEC+2
	jsr	HOME
	lda	#$32                    ; 최대 50번 기다린다
	sta	LoopCnt
.if VERSION = 0
	bit	KBDSTRB                 ; 키 입력 지움
.else
	jsr	PatTitleMusic		; 타이틀 음악(키를 누르면 중단)
.endif
; 약 50회 지연. 아무 키나 누르면 즉시 통과
BootWait:
	lda	KBD                     ; 키보드 읽기
	bmi	BootGo
	jsr	DelayLongest            ; 긴 대기
	dec	LoopCnt
	bne	BootWait
; 키 입력을 지우고 타이틀 메뉴로
BootGo:
	bit	KBDSTRB                 ; 키 입력 지움
	jmp	LoadTitle               ; 타이틀로

; ----------------------------------------------------------------------
; 새 게임 시작. TmpA9 = 난이도(0 Normal, 1 Harder, 2 Expert), TwoPlayers = 2인용 여부.
; ----------------------------------------------------------------------
NewGame:
	lda	#$00
	sta	HowHighNo               ; 이번 레벨에서 몇 번째 스테이지인지
	sta	HowHighNo+1
	sta	ExtraGiven              ; 7000점 보너스 목숨을 이미 줬으면 1
	sta	ExtraGiven+1
	sta	CurPlayer               ; 현재 플레이어 0/1
	sta	Invincible              ; 무적 해제
	ldx	TmpA9
	lda	StartLevel,x            ; 난이도 -> 시작 레벨
	sta	Level                   ; 난이도용 레벨(최대 5)
	sta	Level+1
	sta	LevelShown              ; 화면에 쓰는 레벨 - 1
	sta	LevelShown+1
	lda	StartStageSeq,x         ; 난이도 -> 스테이지 순서표의 시작 위치
	sta	StageSeq                ; StageOrder 표의 위치
	sta	StageSeq+1
	lda	TwoPlayers              ; 2인용이면 1
	beq	NewGameScores
	lda	#$01                    ; 2인용이면 "PLAYER 1" 화면부터
	sta	ShowPlayer              ; "PLAYER n" 을 보여줘야 하면 0 이 아님
; 두 플레이어의 점수 16바이트를 지운다
NewGameScores:
	ldx	#$00
; 점수 한 자리씩 0
ClearScoreLoop:
	lda	#$00
	sta	Score,x                 ; 두 사람 점수 모두 0
	inx
	cpx	#$10
	bne	ClearScoreLoop
	lda	#$02                    ; 목숨 2 (지금 쓰는 것 포함 3)
	sta	Lives                   ; 남은 목숨
	sta	Lives+1

; ----------------------------------------------------------------------
; 스테이지 시작(죽은 뒤 재시작 포함). 제로 페이지 상태를 지우고 배경과 스프라이트를 디스크에서 읽는다.
; ----------------------------------------------------------------------
StartStage:
	lda	#$00
	sta	MarioShift              ; 마리오 그림의 픽셀 위상 0~6 (한 단계 = 2픽셀)
	sta	Jumping                 ; 점프 끝
	sta	JumpInPlace             ; 제자리 점프면 1 (가로 이동 없음)
	sta	JumpFrame               ; 점프 프레임 초기화
	sta	ContactFlag             ; 결과 초기화
	sta	ClimbAnim               ; 사다리 그림 전환 카운터
	sta	HasHammer               ; 망치 없음
	sta	HammerSwing             ; 망치 휘두르기 0~9
	sta	HammerTimer             ; 망치를 쓴 시간 0~$23, 다 차면 망치가 사라진다
	sta	LiftTick                ; 엘리베이터 속도 조절
	sta	BarrelPass              ; 한 프레임 안의 반복 번호
	sta	FrameParity             ; 0/1 반복
	sta	FrameCnt                ; 프레임 카운터(난수에도 섞는다)
	sta	BarrelCount             ; 화면에 있는 통 수
	sta	SpawnTimer              ; 생성 타이머 초기화
	sta	FireSpawnTimer          ; 생성 타이머 초기화
	sta	FbCount                 ; 불덩이 수
	sta	FireCount               ; 불 수
	sta	PieSpawnTimer           ; 생성 타이머 초기화
	sta	SpringCount             ; 화면에 있는 스프링 수
	sta	SpringNewPose           ; 0 납작, 1 늘어남
	sta	PieCount                ; 화면에 있는 파이 수
	sta	BeltReverse             ; 위아래 벨트 방향: 0 왼쪽, 1 오른쪽
	sta	PieTick                 ; 3프레임 주기
	sta	WalkSndTimer            ; 4프레임에 한 번 걷는 소리
	sta	FrameHi                 ; FrameCnt 가 넘칠 때마다 증가
	sta	WildCount               ; 특수 통이 있으면 1
	sta	KongDir                 ; 0 왼쪽, 1 오른쪽
	sta	KongShift               ; 콩 그림 위상
	sta	FallCount               ; 낙하 수 초기화
	sta	MarioMoved              ; 이번 프레임에 이미 위치를 고쳤으면 1 (지연 생략)
	sta	OilFireAnim             ; 기름통 불 그림 번호 0/1
	sta	PaulineAnim             ; 폴린 그림 번호 0/1
	sta	KongAnim                ; 콩 동작 끝
	sta	RivetsGone              ; 없앤 리벳 수
	sta	BonusTickCnt            ; 보너스 감소까지의 프레임 수
	sta	BonusLo                 ; 보너스 100 자리
	sta	MoveLadderDir           ; 움직이는 사다리 방향: 0 아래로, 1 위로
	sta	KeyDirX                 ; 키보드 가로: 0 중립, 1 왼쪽, 2 오른쪽
	sta	KeyDirY                 ; 키보드 세로: 0 중립, 1 위, 2 아래
	sta	KeyJump                 ; 점프 키 처리함
	sta	UnusedB9
	sta	JumpCooldown            ; 착지 직후 다시 점프하지 못하는 시간
	ldx	CurPlayer               ; 현재 플레이어 0/1
	lda	StageSeq,x              ; 이 플레이어의 스테이지 순서 번호
	tax
	lda	StageOrder,x            ; -> 스테이지 종류
	sta	Stage                   ; 스테이지 종류: 0 통, 1 리벳, 2 엘리베이터, 3 컨베이어
	lda	#$FF
	sta	RivetRow                ; 리벳 층 아님
	bit	TXTCLR                  ; 그래픽 화면
	bit	MIXCLR                  ; 전체 화면
	bit	HIRES                   ; Hi-Res 모드
	jsr	ShowPlayerNo            ; PLAYER n / HOW HIGH 화면
	bit	TXTSET                  ; 읽는 동안 텍스트 화면으로 가린다
	jsr	LoadStage               ; 배경과 스프라이트 읽기
	bit	TXTCLR                  ; 그래픽 화면
	bit	MIXCLR                  ; 전체 화면
	bit	HIRES                   ; Hi-Res 모드
	lda	#$40                    ; 움직이는 사다리 시작 위치
	sta	MoveLadderY             ; 움직이는 사다리의 줄
; 엘리베이터 6개의 시작 위치를 표에서 복사한다
InitLifts:
	ldx	#$00
; 새 위치와 현재 위치를 같은 값으로 맞춘다
InitLiftLoop:
	lda	#$00
	lda	LiftStartY,x            ; 엘리베이터 발판 6개의 시작 줄
	sta	LiftNewY,x              ; 엘리베이터 새 Y
	sta	LiftY,x                 ; 엘리베이터 현재 Y
	inx
	cpx	#$06
	bne	InitLiftLoop
; 아이템 16개를 모두 "아직 안 가져감"으로
InitItems:
	ldx	#$00
; 한 칸씩 0
InitItemLoop:
	lda	#$00
	sta	ItemTaken,x             ; 스테이지 x 4 + 아이템 번호
	inx
	cpx	#$10
	bne	InitItemLoop
; 통 10자리를 모두 비운다
InitBarrels:
	ldx	#$00
; X 에 $FF 를 넣으면 빈 자리로 취급된다
InitBarrelLoop:
	lda	#$FF
	sta	BarrelX,x               ; 자리를 비운다
	sta	BarrelShift,x           ; 통 위상 0~6
	lda	#$00
	sta	PopupX,x                ; 점수 표시 위치
	inx
	cpx	#$0A
	bne	InitBarrelLoop
; 리벳 8개를 모두 "박혀 있음"으로
InitRivets:
	ldx	#$00
; RivetGone 과 RivetTouched 를 함께 지운다
InitRivetLoop:
	lda	#$00
	sta	RivetGone,x             ; $FF = 이미 없앤 리벳
	sta	RivetTouched,x          ; 밟고 있는 리벳
	inx
	cpx	#$08
	bne	InitRivetLoop
; 불덩이, 불, 파이 5자리씩과 망치 사용 여부를 초기화한다
InitEnemies:
	ldx	#$00
; 빈 자리 표시는 $FF, 나머지 상태는 0
InitEnemyLoop:
	lda	#$FF
	sta	FbShift,x               ; 불덩이 위상
	sta	FbX,x                   ; 자리를 비운다
	sta	FbLadder,x              ; 타고 있는 사다리, $FF = 없음
	sta	FireShift,x             ; 불 위상
	sta	FireX,x                 ; 자리를 비운다
	sta	FireLadder,x            ; 불이 타고 있는 사다리, $FF = 없음
	sta	PieX,x                  ; 자리를 비운다
	sta	PieShift,x              ; 파이 위상
	lda	#$00
	sta	FbBlue,x                ; 지금 파란색으로 그려져 있으면 1
	sta	FireBlue,x              ; 불이 파란색으로 그려져 있으면 1
	sta	FbClimb,x               ; 1 위로, 2 아래로
	sta	FireClimb,x             ; 1 위로, 2 아래로
	sta	Hammer1Used,x           ; 스테이지별, 0 이 아니면 이미 가져감
	sta	Hammer2Used,x           ; 망치 2 를 이미 가져갔으면 0 이 아님
	inx
	cpx	#$05
	bne	InitEnemyLoop
; 스프링 3자리를 비운다
InitSprings:
	ldx	#$00
; X 와 위상에 $FF
InitSpringLoop:
	lda	#$FF
	sta	SpringX,x               ; 자리를 비운다
	sta	SpringShift,x           ; 스프링 위상
	inx
	cpx	#$03
	bne	InitSpringLoop

; ----------------------------------------------------------------------
; 보너스 시간, 목숨, 점수, 마리오, 콩, 아이템 등 고정 물체를 처음 한 번 그린다.
; ----------------------------------------------------------------------
DrawStageObjects:
	lda	#$FF                    ; 사다리에 타지 않은 상태
	sta	LadderIdx               ; 사다리에서 벗어남
	ldx	CurPlayer               ; 현재 플레이어 0/1
	lda	Level,x                 ; 현재 플레이어의 레벨
	tax
	lda	BonusStart,x            ; 레벨별 시작 보너스
	sta	BonusHi                 ; 보너스 1000 자리
	jsr	DrawLevel               ; L=nn
	jsr	DrawLives               ; 목숨
	jsr	ShowScore               ; 점수
	jsr	DrawBonus               ; 보너스
	jsr	DrawTopLine
	jsr	DrawHiScore
	ldx	Stage                   ; 스테이지 종류: 0 통, 1 리벳, 2 엘리베이터, 3 컨베이어
	lda	MarioStartX,x           ; 마리오 시작 열(스테이지별)
	sta	DrawCol
	sta	MarioX                  ; 마리오 현재 X
	lda	#$01
	sta	MarioFacing             ; 오른쪽을 본다
	lda	#$03
	sta	SprW                    ; 너비 3바이트
	ldx	Stage
	lda	MarioStartY,x           ; 마리오 시작 줄(스테이지별)
	sta	MarioY                  ; 마리오 현재 Y (화면 줄, 그림 위쪽)
	sta	DrawRow
	lda	#$10
	sta	SprH                    ; 높이 16줄
	lda	#<Spr_StandR            ; 그림: 마리오 오른쪽 서기
	sta	PtrA
	sta	MarioImg                ; 지금 화면에 그려진 마리오 그림 주소
	lda	#>Spr_StandR
	sta	PtrA+1
	sta	MarioImg+1
	jsr	DrawSprite              ; 마리오
	ldx	Stage
	lda	#$20
	sta	SprH                    ; 높이 32줄
	lda	#<Spr_KongFront         ; 그림: 정면 콩
	sta	PtrA
	lda	#>Spr_KongFront
	sta	PtrA+1
	lda	#$06
	sta	SprW
	lda	KongStartX,x            ; 콩 시작 열(스테이지별)
	sta	DrawCol
	sta	KongX                   ; 콩 X
	lda	KongStartY,x            ; 콩 시작 줄(스테이지별)
	sta	DrawRow
	sta	KongY                   ; 콩 Y
	lda	Stage
	bne	DrawKongInit            ; 스테이지 0: 걷는 콩 그림의 위상 3으로 시작
	ldx	#$03
	stx	KongShift               ; 콩 그림 위상
	lda	Ofs192Lo,x              ; 위상별 그림 오프셋
	clc
	adc	#<Spr_KongFront         ; 그림: 정면 콩
	sta	PtrA
	lda	Ofs192Hi,x              ; 오프셋 상위 바이트
	adc	#>Spr_KongFront
	sta	PtrA+1
; 콩과 폴린을 그리고, 아이템 4개를 그릴 준비를 한다
DrawKongInit:
	jsr	DrawSprite              ; XOR 로 그린다(이미 있으면 지워진다)
	jsr	DrawPauline             ; 폴린 그리기
	lda	Stage
	asl	a
	asl	a                       ; x 4
	tax
	ldy	#$00
	stx	TileColor
	sty	Temp56
; 아이템 번호 X = 스테이지 x 4 + 0~3, 그림 번호 Y = 0~3
DrawItemLoop:
	lda	ItemX,x                 ; 아이템 위치
	cmp	#$FF
	beq	DrawItemNext
	sta	DrawCol
	inc	DrawCol
	lda	ItemY,x                 ; 아이템의 MarioY 기준 줄. $FF = 없음
	sta	DrawRow
	lda	#$10
	sta	SprH                    ; 높이 16줄
	lda	#$02
	sta	SprW                    ; 너비 2바이트
	cpy	#$02
	bne	DrawItemOne
	lda	Stage                   ; 스테이지 종류: 0 통, 1 리벳, 2 엘리베이터, 3 컨베이어
	cmp	#$02                    ; 엘리베이터 스테이지인가
	bne	DrawItemOne
	ldy	#$04
; 고른 그림을 아이템 자리에 그린다
DrawItemOne:
	lda	ItemSprLo,y             ; 아이템 그림
	sta	PtrA
	lda	ItemSprHi,y
	sta	PtrA+1
	jsr	DrawSprite              ; XOR 로 그린다(이미 있으면 지워진다)
; 다음 아이템. 4개가 끝나면 망치 2개를 그린다
DrawItemNext:
	inc	TileColor
	inc	Temp56
	ldx	TileColor
	ldy	Temp56
	cpy	#$04
	bne	DrawItemLoop
	ldx	Stage
	lda	#$01
	sta	SprW                    ; 너비 1바이트
	lda	Hammer1X,x              ; $FF = 이 스테이지에는 망치가 없음
	cmp	#$FF
	beq	DrawOilFireInit
	sta	DrawCol                 ; 망치 1
	inc	DrawCol
	lda	Hammer1Y,x              ; 망치 1의 줄 범위 시작(스테이지별)
	clc
	adc	#$0F
	sta	DrawRow
	lda	#<Spr_Hammer            ; 그림: 망치
	sta	PtrA
	lda	#>Spr_Hammer
	sta	PtrA+1
	lda	#$08
	sta	SprH                    ; 높이 8줄
	jsr	DrawSprite              ; XOR 로 그린다(이미 있으면 지워진다)
	ldx	Stage
	lda	#$01
	sta	SprW                    ; 너비 1바이트
	lda	Hammer2X,x              ; 망치 2 의 열
	cmp	#$FF
	beq	DrawOilFireInit
; 두 번째 망치
DrawHammer2:
	sta	DrawCol                 ; 망치 2
	inc	DrawCol
	lda	Hammer2Y,x              ; 망치 2 줄 범위 시작
	clc
	adc	#$0F
	sta	DrawRow
	lda	#<Spr_Hammer            ; 그림: 망치
	sta	PtrA
	lda	#>Spr_Hammer
	sta	PtrA+1
	lda	#$08
	sta	SprH                    ; 높이 8줄
	jsr	DrawSprite              ; XOR 로 그린다(이미 있으면 지워진다)
	jmp	DrawOilFireInit

; 스테이지 2 가 아니면 리벳 확인으로
SkipToRivets:
	jmp	DrawRivetsInit

; 기름통이 있는 스테이지(0, 3)면 불을 그린다
DrawOilFireInit:
	ldx	Stage
	lda	OilFireX,x              ; 기름통 불 위치, $FF = 없음
	cmp	#$FF
	beq	DrawLiftsInit
	sta	DrawCol
	lda	OilFireY,x              ; 기름통 불의 줄, $FF = 없음
	sta	DrawRow
	lda	#$0D
	sta	SprH                    ; 높이 13줄
	lda	#$02
	sta	SprW                    ; 너비 2바이트
	lda	#<Spr_OilFire           ; 그림: 기름통 불 2장
	sta	PtrA
	lda	#>Spr_OilFire
	sta	PtrA+1
	jsr	DrawSprite              ; XOR 로 그린다(이미 있으면 지워진다)
; 엘리베이터 스테이지면 발판 6개를 그린다
DrawLiftsInit:
	lda	Stage                   ; 스테이지 종류: 0 통, 1 리벳, 2 엘리베이터, 3 컨베이어
	cmp	#$02                    ; 엘리베이터 스테이지인가
	bne	SkipToRivets
	lda	#$00
	sta	Temp56
; 발판 1개: 열은 LiftX, 줄은 LiftY
DrawLiftLoop:
	ldx	Temp56                  ; 엘리베이터 6개
	lda	LiftY,x                 ; 엘리베이터 현재 Y
	sta	DrawRow
	lda	#<Spr_Lift              ; 그림: 엘리베이터 발판
	sta	PtrA
	lda	#>Spr_Lift
	sta	PtrA+1
	lda	LiftX,x                 ; 엘리베이터 발판 6개의 열(앞 3개 올라감, 뒤 3개 내려감)
	sta	DrawCol
	lda	#$03
	sta	SprW                    ; 너비 3바이트
	lda	#$05
	sta	SprH                    ; 높이 5줄
	jsr	DrawSprite              ; XOR 로 그린다(이미 있으면 지워진다)
	inc	Temp56
	lda	Temp56
	cmp	#$06
	bne	DrawLiftLoop
	lda	#$00
	sta	Temp56
; 위아래 기계 4개. 이어서 불덩이 2개를 정해진 자리에 놓는다
DrawLiftMotorLoop:
	ldx	Temp56
	lda	LiftMotorY,x            ; 엘리베이터 기계 4개의 줄
	sta	DrawRow
	lda	LiftMotorLo,x
	sta	PtrA
	lda	LiftMotorHi,x
	sta	PtrA+1
	lda	#$03
	sta	SprW                    ; 너비 3바이트
	lda	LiftMotorX,x            ; 엘리베이터 기계 4개의 열
	sta	DrawCol
	lda	#$0A
	sta	SprH                    ; 높이 10줄
	jsr	DrawSprite              ; XOR 로 그린다(이미 있으면 지워진다)
	inc	Temp56
	lda	Temp56
	cmp	#$04
	bne	DrawLiftMotorLoop
	lda	#$10
	sta	SprH                    ; 높이 16줄
	lda	#$03
	sta	SprW
	lda	#$02
	sta	FbCount                 ; 불덩이 수
	lda	#$3D
	sta	DrawRow                 ; 줄 61
	sta	FbY                     ; 불덩이 Y
	lda	#$0A
	sta	DrawCol                 ; 열 10
	sta	FbX                     ; 불덩이 X, $FF = 빈 자리
	lda	#$00
	sta	FbDir                   ; 0 왼쪽, 1 오른쪽
	sta	FbShift                 ; 불덩이 위상
	sta	FbShift+1
	sta	FbDir+1
	lda	#<Ovl_Fire              ; 그림: 불(스테이지 1, 2 에서는 불덩이)
	sta	PtrA
	lda	#>Ovl_Fire
	sta	PtrA+1
	jsr	DrawSprite              ; XOR 로 그린다(이미 있으면 지워진다)
	lda	#$10
	sta	SprH                    ; 높이 16줄
	lda	#$43
	sta	DrawRow                 ; 줄 67
	sta	FbY+1                   ; 불덩이 Y
	lda	#$22
	sta	DrawCol                 ; 열 34
	sta	FbX+1                   ; 불덩이 X, $FF = 빈 자리
	lda	#<Ovl_Fire              ; 그림: 불(스테이지 1, 2 에서는 불덩이)
	sta	PtrA
	lda	#>Ovl_Fire
	sta	PtrA+1
	jsr	DrawSprite              ; XOR 로 그린다(이미 있으면 지워진다)
	jmp	DrawMoveLadderInit

; 리벳 스테이지면 리벳 8개를 그린다
DrawRivetsInit:
	cmp	#$01
	bne	DrawMoveLadderInit
	lda	#$00
	sta	Temp56
; 리벳 1개
DrawRivetLoop:
	ldx	Temp56
	lda	RivetY,x                ; 리벳 8개의 줄
	sta	DrawRow
	lda	#<Spr_Rivet             ; 그림: 리벳
	sta	PtrA
	lda	#>Spr_Rivet
	sta	PtrA+1
	lda	RivetX,x                ; 리벳 8개의 열(앞 4개 왼쪽, 뒤 4개 오른쪽)
	sta	DrawCol
	lda	#$02
	sta	SprW                    ; 너비 2바이트
	lda	#$06
	sta	SprH                    ; 높이 6줄
	jsr	DrawSprite              ; XOR 로 그린다(이미 있으면 지워진다)
	inc	Temp56
	lda	Temp56
	cmp	#$08
	bne	DrawRivetLoop
; 컨베이어 스테이지면 움직이는 사다리를 그린 뒤 메인 루프로 들어간다
DrawMoveLadderInit:
	lda	Stage                   ; 스테이지 종류: 0 통, 1 리벳, 2 엘리베이터, 3 컨베이어
	cmp	#$03                    ; 컨베이어: 움직이는 사다리
	bne	MainLoop
	jsr	DrawMoveLadders         ; 사다리 2개(XOR)
