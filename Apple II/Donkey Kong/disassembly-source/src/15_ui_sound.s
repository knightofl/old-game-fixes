; ==========================================================================
; 레벨 표시, 키 명령, 타이틀 메뉴, 소리
; ==========================================================================
; 화면 글자, 게임 중 키 명령, 타이틀 메뉴, 스피커 소리다.
; 소리는 모두 CPU 가 직접 스피커를 움직여 내므로 소리가 나는 동안 게임이 멈춘다.
; 그래서 소리를 내지 않을 때도 같은 시간을 쉬어 속도를 맞춘다.

; ----------------------------------------------------------------------
; "L=nn" 을 그린다
; ----------------------------------------------------------------------
DrawLevel:
	lda	#$00
	sta	TmpA9
	lda	#$23
	sta	DrawCol                 ; 열 35
; L 과 = 을 쓴다
DrawLevelText:
	ldx	TmpA9
	lda	#$1C
	sta	DrawRow                 ; 줄 28
	lda	TxtLevel,x              ; "L="
	jsr	DrawGlyph               ; 글자 하나
	inc	DrawCol
	inc	TmpA9
	lda	TmpA9
	cmp	#$02
	bne	DrawLevelText
	lda	#$1C
	sta	DrawRow                 ; 줄 28
	lda	#$00
	sta	SprW
	ldx	CurPlayer               ; 현재 플레이어 0/1
	lda	LevelShown,x            ; 화면에 쓰는 레벨 - 1
	clc
	adc	#$01
; 10 을 빼면서 10 자리를 구한다
DrawLevelDiv:
	cmp	#$0A
	bcc	DrawLevelDigits
	sec
	sbc	#$0A
	inc	SprW
	jmp	DrawLevelDiv

; 10 자리와 1 자리를 쓴다
DrawLevelDigits:
	sta	TmpBF
	lda	SprW
	jsr	DrawGlyph               ; 글자 하나
	inc	DrawCol
	lda	#$1C
	sta	DrawRow                 ; 줄 28
	lda	TmpBF
	jsr	DrawGlyph               ; 글자 하나
	rts

; ----------------------------------------------------------------------
; 왼쪽 아래 목숨 아이콘을 XOR 로 그린다(최대 6개). 바꾸기 전후에 한 번씩 불러 갱신한다
; ----------------------------------------------------------------------
DrawLives:
	ldx	CurPlayer               ; 현재 플레이어 0/1
	lda	Lives,x                 ; 남은 목숨
	cmp	#$07
	bcc	DrawLivesInit
	lda	#$06
; 6개까지만 그린다
DrawLivesInit:
	sta	TmpA9
	lda	#$00
	sta	DrawCol                 ; 열 0
; 아이콘 하나씩, 2열 간격
DrawLivesLoop:
	lda	TmpA9
	beq	DrawLivesRts
	dec	TmpA9
	lda	#$B4
	sta	DrawRow                 ; 줄 180
	lda	#$01
	sta	SprW                    ; 너비 1바이트
	lda	#$0B
	sta	SprH                    ; 높이 11줄
	lda	#<Spr_Life              ; 그림: 목숨 아이콘(메뉴 커서로도 사용)
	sta	PtrA
	lda	#>Spr_Life
	sta	PtrA+1
	jsr	DrawSprite              ; XOR 로 그린다(이미 있으면 지워진다)
	inc	DrawCol
	inc	DrawCol
	jmp	DrawLivesLoop

DrawLivesRts:
	rts

; ----------------------------------------------------------------------
; 게임 중 키 명령
; ESC 일시정지, Ctrl-R 타이틀로, Ctrl-S 소리 켜기/끄기, Ctrl-J 조이스틱, Ctrl-K 키보드
; 1 목숨 추가(치트), 2 무적 전환(치트)
; 키보드 모드: 왼쪽/오른쪽 화살표, A 위, Z 아래, 스페이스 점프
; ----------------------------------------------------------------------
HandleKeys:
	lda	KBD                     ; 키보드 읽기
	bpl	KeysDoneJmp
	cmp	#$9B                    ; ESC
	bne	KeyCtrlR
	jsr	PauseGame
; 처리 끝
KeysDoneJmp:
	jmp	KeysDone

; Ctrl-R: 게임을 그만두고 타이틀로
KeyCtrlR:
	cmp	#$92                    ; Ctrl-R
	bne	KeyCheatLife
	pla                         ; 부른 쪽으로 돌아가지 않도록 복귀 주소를 버린다
	pla
	bit	KBDSTRB                 ; 키 입력 지움
	jmp	GoTitle                 ; 타이틀로

; 1: 목숨을 하나 늘리고 아이콘을 다시 그린다
KeyCheatLife:
	cmp	#$B1                    ; 1: 목숨 +1
	bne	KeyCheatInvincible
	jsr	DrawLives               ; 목숨 아이콘(XOR)
	ldx	CurPlayer               ; 현재 플레이어 0/1
	inc	Lives,x                 ; 남은 목숨
	jsr	DrawLives               ; 목숨 아이콘(XOR)
	jmp	KeysDone

; 2: 무적을 켜거나 끈다
KeyCheatInvincible:
	cmp	#$B2                    ; 2: 무적 켜기/끄기
	bne	KeyCtrlS
	lda	Invincible              ; 무적 치트(2 키)
	eor	#$01                    ; 0 <-> 1
	sta	Invincible
	lda	#$00
	sta	FallCount               ; 낙하 수 초기화
	jmp	KeysDone

; 소리 명령의 주소 상위 바이트를 $C0 <-> $20 으로 바꿔 스피커 대신 메모리를 읽게 한다(자기 수정 코드)
KeyCtrlS:
	cmp	#$93                    ; Ctrl-S
	bne	KeyCtrlJ
	lda	WalkSndTick+2
	eor	#(>SPKR ^ >HIRES1)      ; $C0 <-> $20
	sta	WalkSndTick+2
	sta	PlayToneTick+2
	sta	HeartThumpTick+2
	sta	SpringSndTick+2
	sta	HeartThumpTick2+2
	jmp	KeysDone

; Ctrl-J: 조이스틱 모드
KeyCtrlJ:
	cmp	#$8A                    ; Ctrl-J: 조이스틱
	bne	KeyCtrlK
	lda	#$00
	sta	KeyboardMode            ; 조이스틱
	jmp	KeysDone

; Ctrl-K: 키보드 모드
KeyCtrlK:
	cmp	#$8B                    ; Ctrl-K: 키보드
	bne	KeyMoves
	lda	#$01
	sta	KeyboardMode            ; 키보드
	jmp	KeysDone

; 여기서부터는 키보드 모드일 때만
KeyMoves:
	sta	SprW
	lda	KeyboardMode
	beq	KeysDone
	lda	SprW
	cmp	#$88                    ; 왼쪽 화살표
	bne	KeyRight
	lda	#$01
	sta	KeyDirX                 ; 키보드 가로: 0 중립, 1 왼쪽, 2 오른쪽
	jmp	KeysDone

; 오른쪽 화살표
KeyRight:
	cmp	#$95                    ; 오른쪽 화살표
	bne	KeyUpA
	lda	#$02
	sta	KeyDirX
	jmp	KeysDone

; A: 위로. 가로 입력은 지운다
KeyUpA:
	cmp	#$C1                    ; A
	bne	KeyDownZ
	lda	#$01
	sta	KeyDirY                 ; 키보드 세로: 0 중립, 1 위, 2 아래
	lda	#$00
	sta	KeyDirX
	jmp	KeysDone

; Z: 아래로. 가로 입력은 지운다
KeyDownZ:
	cmp	#$DA                    ; Z
	bne	KeyJumpSpace
	lda	#$02
	sta	KeyDirY                 ; 키보드 세로: 0 중립, 1 위, 2 아래
	lda	#$00
	sta	KeyDirX                 ; 키보드 가로: 0 중립, 1 왼쪽, 2 오른쪽
	jmp	KeysDone

; 스페이스: 점프
KeyJumpSpace:
	cmp	#$A0                    ; 스페이스
	bne	KeysDone
	lda	#$01
	sta	KeyJump                 ; 스페이스를 눌렀으면 1
	jmp	KeysDone

; 키 입력을 지우고 돌아간다
KeysDone:
	bit	KBDSTRB                 ; 키 입력 지움
	rts

; 쓰이지 않는 LDA #$50
DeadGameOverRow:
	lda	#$50

; ----------------------------------------------------------------------
; "GAME OVER" 를 줄 A 에 그리고 기다린다
; ----------------------------------------------------------------------
ShowGameOver:
	sta	DrawRow                 ; 줄 80
	sta	TmpA9
	lda	#$06
	sta	SprW                    ; 너비 6바이트
	lda	#$18
	sta	SprH                    ; 높이 24줄
	lda	#$0E
	sta	DrawCol                 ; 열 14
	lda	#<Spr_GameOver1         ; 그림: "GAME"
	sta	PtrA
	lda	#>Spr_GameOver2
	sta	PtrA+1
	jsr	CopySprite              ; 덮어써서 그린다
	lda	TmpA9
	sta	DrawRow
	lda	#$18
	sta	SprH                    ; 높이 24줄
	lda	#$14
	sta	DrawCol                 ; 열 20
	lda	#<Spr_GameOver2         ; 그림: "OVER"
	sta	PtrA
	lda	#>Spr_GameOver2
	sta	PtrA+1
	jsr	CopySprite              ; 덮어써서 그린다
	lda	#$14
	sta	DigitCnt
; 20번 쉰다
GameOverWait:
	jsr	DelayLongest            ; 긴 대기
	dec	DigitCnt
	bne	GameOverWait
	lda	TmpA9
	cmp	#$5A
	beq	GameOverRts
	jmp	GoTitle                 ; 타이틀로

GameOverRts:
	rts

; ----------------------------------------------------------------------
; DrawSprite 와 같지만 덮어쓰기로 그린다(호출 전에 PtrA 지정)
; ----------------------------------------------------------------------
CopySprite:
	ldy	DrawRow
	jsr	SetRowPtr               ; PtrB = 화면 주소
	ldx	#$00
; 한 바이트를 덮어쓴다
CopySpriteByte:
	lda	(PtrA,x)
	sta	(PtrB),y
	inc	PtrA
	bne	CopySpriteNext
	inc	PtrA+1
; 다음 바이트, 다음 줄
CopySpriteNext:
	iny
	dec	ColCnt
	bne	CopySpriteByte
	inc	DrawRow
	dec	SprH
	bne	CopySprite
	rts

; ----------------------------------------------------------------------
; 2인용에서 차례가 바뀌면 "PLAYER n" 을 보여준 뒤 HOW HIGH 화면으로 간다
; ----------------------------------------------------------------------
ShowPlayerNo:
	lda	#$00
	sta	TileColor
	lda	ShowPlayer              ; "PLAYER n" 을 보여줘야 하면 0 이 아님
	beq	PlayerNoDone
	lda	#$00
	sta	ShowPlayer
	ldy	#$00
	sty	PtrA
	lda	#>HIRES1
	sta	PtrA+1
	lda	TwoPlayers              ; 2인용이면 1
	beq	PlayerNoWait
; 화면을 지운다
PlayerNoClear:
	lda	#$00
	sta	(PtrA),y
	iny
	bne	PlayerNoClear
	inc	PtrA+1
	lda	PtrA+1
	cmp	#$40
	bne	PlayerNoClear
	lda	#$10
	sta	DrawCol                 ; 열 16
	lda	#$50
	sta	DrawRow                 ; 줄 80
	lda	#$06
	sta	SprW                    ; 너비 6바이트
	lda	#$07
	sta	SprH                    ; 높이 7줄
	lda	#<Spr_Player            ; 그림: "PLAYER"
	sta	PtrA
	lda	#>Spr_Player
	sta	PtrA+1
	jsr	DrawSprite              ; XOR 로 그린다(이미 있으면 지워진다)
	lda	#$17
	sta	DrawCol                 ; 열 23
	lda	#$50
	sta	DrawRow                 ; 줄 80
	lda	CurPlayer               ; 현재 플레이어 0/1
	clc
	adc	#$01
	jsr	DrawGlyph               ; 글자 하나
; 2인용이면 잠시 보여준다
PlayerNoWait:
	lda	TileColor
	bne	Delay8Rts
	lda	TwoPlayers
	beq	PlayerNoDone
	jsr	Delay8
; HOW HIGH 화면으로
PlayerNoDone:
	jmp	HowHighScreen

; ----------------------------------------------------------------------
; 긴 지연 8번
; ----------------------------------------------------------------------
Delay8:
	lda	#$08
	sta	TmpA9
; 한 번씩 센다
Delay8Loop:
	jsr	DelayLongest            ; 긴 대기
	dec	TmpA9
	bne	Delay8Loop
	rts

Delay8Rts:
	rts

; ----------------------------------------------------------------------
; 상대 점수와 "HIGH:", 그리고 "nUP" 을 쓴다
; ----------------------------------------------------------------------
DrawTopLine:
	jsr	DrawOtherScore

; ----------------------------------------------------------------------
; "nUP" 을 그린다
; ----------------------------------------------------------------------
DrawPlayerUp:
	lda	#$07
	sta	DrawCol                 ; 열 7
	lda	#$00
	sta	DrawRow                 ; 줄 0
	lda	CurPlayer               ; 현재 플레이어 0/1
	clc
	adc	#$01
	jsr	DrawGlyph               ; 글자 하나
	inc	DrawCol
	lda	#$00
	sta	DrawRow                 ; 줄 0
	lda	#$0D
	jsr	DrawGlyph               ; 글자 하나
	lda	#$00
	sta	DrawRow                 ; 줄 0
	inc	DrawCol
	lda	#$0E
	jsr	DrawGlyph               ; 글자 하나
DrawPlayerUpRts:
	rts

; ----------------------------------------------------------------------
; 최고 점수와 높은 자리부터 비교한다
; ----------------------------------------------------------------------
UpdateHiScore:
	lda	CurPlayer               ; 현재 플레이어 0/1
	asl	a
	asl	a
	asl	a                       ; 플레이어 번호 x 8 = 점수 배열 위치
	clc
	adc	#$05
	tax
	ldy	#$05
; 한 자리씩 비교
HiCmpLoop:
	lda	HiScore,y               ; 최고 점수, 낮은 자리부터
	cmp	Score,x                 ; 점수 배열
	beq	HiCmpNext
	bcc	HiCopyLoop
	rts

; 같으면 다음 자리
HiCmpNext:
	dex
	dey
	cpy	#$FF
	bne	HiCmpLoop
	rts

; 더 높으면 남은 자리를 모두 복사한다
HiCopyLoop:
	lda	Score,x
	sta	HiScore,y
	dex
	dey
	cpy	#$FF
	bne	HiCopyLoop
	jsr	DrawHiScore
	rts

; ----------------------------------------------------------------------
; 타이틀 메뉴로. 텍스트 화면으로 가린 채 메뉴 그림을 읽는다
; ----------------------------------------------------------------------
GoTitle:
	bit	TXTSET                  ; 텍스트 화면
; 메뉴 그림 32섹터를 읽을 준비
LoadTitle:
	lda	#$01
	sta	IOB+12
	sta	IOB+2
	sta	IOB
	lda	#$00
	sta	IOB+3
	sta	TileColor
	lda	#$10                    ; 메뉴 그림은 트랙 $10
	sta	IOB+4
	lda	#$0F
	sta	IOB+5
	lda	#$00
	sta	IOB+8
	lda	#>HIRES1
	sta	IOB+9
; 한 섹터씩 읽는다
LoadTitleLoop:
	lda	#>IOB
	ldy	#<IOB
	jsr	RWTS                    ; 한 섹터 읽기
	inc	IOB+9
	dec	IOB+5
	lda	IOB+5
	cmp	#$FF
	bne	LoadTitleNext
	lda	#$0F
	sta	IOB+5
	dec	IOB+4
; 다 읽었으면 그래픽 화면을 켠다
LoadTitleNext:
	inc	TileColor
	lda	TileColor
	cmp	#$20
	bne	LoadTitleLoop
	bit	TXTCLR                  ; 그래픽 화면
	bit	MIXCLR                  ; 전체 화면
	bit	HIRES                   ; Hi-Res 모드
	lda	#$00
	sta	TmpA9
	bit	KBDSTRB                 ; 키 입력 지움
	jsr	DrawMenuCursor          ; 메뉴 커서(XOR)
	lda	#$00
	sta	TmpBA
	sta	KeyboardMode            ; 조이스틱
	lda	PB0                     ; 버튼 0
	bpl	TitleLoop
; 버튼 0, 1이 둘 다 눌린 상태면 조이스틱이 없는 것으로 보고 키보드 모드로 시작한다
TitleBtn1:
	lda	PB1                     ; 버튼 1
	bpl	TitleLoop
	inc	TmpBA
	inc	KeyboardMode

; ----------------------------------------------------------------------
; 1/2 인원, N/H/E 난이도 선택
; ----------------------------------------------------------------------
TitleLoop:
	lda	KBD                     ; 키보드 읽기
	bpl	TitleButtons
	bit	KBDSTRB                 ; 키 입력 지움
	cmp	#$B1                    ; 1
	beq	Start1P
	cmp	#$B2                    ; 2
	beq	Start2P
	cmp	#$CE                    ; N
	beq	MenuNormal
	cmp	#$C8                    ; H
	beq	MenuHarder
	cmp	#$C5                    ; E
	beq	MenuExpert
; 버튼 0 은 1인용, 버튼 1 은 2인용
TitleButtons:
	lda	TmpBA
	bne	TitleLoop
	lda	PB0
	bmi	Start1P
	lda	PB1
	bmi	Start2P
	jmp	TitleLoop

; 난이도 0
MenuNormal:
	jsr	DrawMenuCursor          ; 메뉴 커서(XOR)
	lda	#$00
	jmp	MenuMove

; 난이도 1
MenuHarder:
	jsr	DrawMenuCursor          ; 메뉴 커서(XOR)
	lda	#$01
	jmp	MenuMove

; 난이도 2
MenuExpert:
	jsr	DrawMenuCursor          ; 메뉴 커서(XOR)
	lda	#$02
; 커서를 새 위치에 그린다(앞에서 옛 커서는 지웠다)
MenuMove:
	sta	TmpA9
	jsr	DrawMenuCursor          ; 메뉴 커서(XOR)
	jmp	TitleLoop

; 1인용 시작
Start1P:
	lda	#$00
	sta	TwoPlayers              ; 1인용
	bit	KBDSTRB                 ; 키 입력 지움
	jmp	NewGame

; 2인용 시작
Start2P:
	lda	#$01
	sta	TwoPlayers              ; 2인용
	bit	KBDSTRB                 ; 키 입력 지움
	jmp	NewGame

; ----------------------------------------------------------------------
; 난이도 줄에 커서(마리오 아이콘)를 XOR 로 그린다
; ----------------------------------------------------------------------
DrawMenuCursor:
	lda	#$08
	sta	DrawCol                 ; 열 8
	lda	#$0B
	sta	SprH                    ; 높이 11줄
	lda	#$01
	sta	SprW                    ; 너비 1바이트
	ldx	TmpA9
	lda	MenuCursorY,x           ; 난이도 커서의 줄(Normal, Harder, Expert)
	sta	DrawRow
	lda	#<Spr_Life              ; 그림: 목숨 아이콘(메뉴 커서로도 사용)
	sta	PtrA
	lda	#>Spr_Life
	sta	PtrA+1
	jsr	DrawSprite              ; XOR 로 그린다(이미 있으면 지워진다)
	rts

; ----------------------------------------------------------------------
; 컨베이어 스테이지의 오르내리는 사다리 2개
; ----------------------------------------------------------------------
DrawMoveLadders:
	lda	#$00
	sta	TmpA9
; 사다리 1개
DrawMoveLadLoop:
	ldx	TmpA9
	lda	MoveLadderY             ; 움직이는 사다리의 줄
	sta	DrawRow
	lda	MoveLadderX,x           ; 움직이는 사다리 2개의 열
	sta	DrawCol
	lda	#$03
	sta	SprW                    ; 너비 3바이트
	lda	#<Spr_MoveLadder        ; 그림: 움직이는 사다리 끝
	sta	PtrA
	lda	#>Spr_MoveLadder
	sta	PtrA+1
	lda	#$0B
	sta	SprH                    ; 높이 11줄
	jsr	DrawSprite              ; XOR 로 그린다(이미 있으면 지워진다)
	inc	TmpA9
	lda	TmpA9
	cmp	#$02
	bne	DrawMoveLadLoop
	rts

; ----------------------------------------------------------------------
; 사다리 끝 줄을 $41~$4C 사이에서 왕복시킨다
; ----------------------------------------------------------------------
UpdateMoveLadders:
	jsr	DrawMoveLadders         ; 사다리 2개(XOR)
	lda	MoveLadderDir           ; 움직이는 사다리 방향: 0 아래로, 1 위로
	bne	MoveLadUp
	inc	MoveLadderY             ; 움직이는 사다리의 줄
	lda	MoveLadderY
	cmp	#$4C
	bcc	MoveLadDraw
; 방향 뒤집기
MoveLadFlip:
	lda	MoveLadderDir
	eor	#$01                    ; 0 <-> 1
	sta	MoveLadderDir
	jmp	MoveLadDraw

; 한 줄 위로
MoveLadUp:
	dec	MoveLadderY
	lda	MoveLadderY
	cmp	#$42
	bcc	MoveLadFlip
; 새 위치에 그린다
MoveLadDraw:
	jsr	DrawMoveLadders         ; 사다리 2개(XOR)
	rts

; ----------------------------------------------------------------------
; 걷는 소리. 음높이 5개를 아주 짧게 이어서 낸다
; ----------------------------------------------------------------------
WalkSound:
.if VERSION = 0
	lda	#$00
	sta	SprW
.else
	jmp	PatWalkSound
	.byte	$0E			; 원래 명령의 남은 바이트
.endif
	jmp	WalkSndLoop

; 다음 음
WalkSndNext:
	inc	SprW
; 음 5개를 다 냈으면 끝
WalkSndLoop:
	ldx	SprW
	cpx	#$05
	beq	WalkSndRts
	lda	WalkPitch,x             ; 걷는 소리(앞의 5개 사용)
	sta	SndPitch
	tax
	ldy	#$00
	lda	#$02
	sta	SndDur                  ; 길이
; 스피커를 한 번 움직인다
WalkSndTick:
	lda	SPKR                    ; 자기 수정: Ctrl-S 가 상위 바이트를 바꾼다
; 길이 카운터(Y 256회마다 SndDur 1 감소)
WalkSndWait:
	dey
	bne	WalkSndDex
	dec	SndDur
	beq	WalkSndNext
; 반주기 카운터
WalkSndDex:
	dex
	bne	WalkSndWait
	ldx	SndPitch
	jmp	WalkSndTick

WalkSndRts:
	rts

; ----------------------------------------------------------------------
; 소리 내기. 입력: SndPitch = 반주기(클수록 낮은 음), SndDur = 길이. SndPitch = 1 이면 쉼표
; ----------------------------------------------------------------------
PlayTone:
	ldx	SndPitch
	cpx	#$01
	beq	PlayRest
	ldy	#$00
; 스피커를 한 번 움직인다
PlayToneTick:
	lda	SPKR                    ; 자기 수정: Ctrl-S 가 상위 바이트를 바꾼다
; 길이 카운터(Y 256회마다 SndDur 1 감소)
PlayToneWait:
	dey
	bne	PlayToneDex
	dec	SndDur
	beq	PlayToneRts
; 반주기 카운터
PlayToneDex:
	dex
	bne	PlayToneWait
	ldx	SndPitch
	jmp	PlayToneTick

PlayToneRts:
	rts

; ----------------------------------------------------------------------
; 소리 없이 같은 시간만 보낸다(스피커 대신 $2000 을 읽는다)
; ----------------------------------------------------------------------
PlayRest:
	ldx	#$01
	ldy	#$00
; 소리를 내지 않는다
PlayRestTick:
	lda	HIRES1                  ; 스피커 대신 메모리를 읽어 시간만 맞춘다
; 길이 카운터
PlayRestWait:
	dey
	bne	PlayRestDex
	dec	SndDur
	beq	PlayRestRts
; 반주기 카운터
PlayRestDex:
	dex
	bne	PlayRestWait
	ldx	SndPitch
	jmp	PlayRestTick

PlayRestRts:
	rts

; ----------------------------------------------------------------------
; WalkSound 와 같은 시간을 소리 없이 보낸다(서 있을 때 속도 유지용)
; ----------------------------------------------------------------------
WalkSilence:
.if VERSION = 0
	lda	#$00
	sta	SprW
.else
	jmp	PatWalkSilence
	.byte	$0E			; 원래 명령의 남은 바이트
.endif
	jmp	WalkSilLoop

; 다음 음
WalkSilNext:
	inc	SprW
; 음 5개 분량을 다 보냈으면 끝
WalkSilLoop:
	ldx	SprW
	cpx	#$05
	beq	WalkSilRts
	lda	WalkPitch,x             ; 걷는 소리(앞의 5개 사용)
	sta	SndPitch
	tax
	ldy	#$00
	lda	#$02
	sta	SndDur                  ; 길이
; 소리를 내지 않는다
WalkSilTick:
	lda	HIRES1                  ; 스피커 대신 메모리를 읽어 시간만 맞춘다
; 길이 카운터
WalkSilWait:
	dey
	bne	WalkSilDex
	dec	SndDur
	beq	WalkSilNext
; 반주기 카운터
WalkSilDex:
	dex
	bne	WalkSilWait
	ldx	SndPitch
	jmp	WalkSilTick

WalkSilRts:
	rts

; ----------------------------------------------------------------------
; 하트가 깨질 때: 짧은 멜로디 두 번, 낮은 소리 두 번
; ----------------------------------------------------------------------
HeartSounds:
	jsr	HeartJingle             ; 짧은 멜로디
	jsr	DelayShort              ; 짧은 대기
	jsr	HeartJingle             ; 짧은 멜로디
	jsr	DelayLongest            ; 긴 대기
	jsr	DelayLongest            ; 긴 대기
	jsr	HeartThump              ; 낮은 소리
	jsr	DelayLongest            ; 긴 대기
	jsr	HeartThump              ; 낮은 소리
	rts

; ----------------------------------------------------------------------
; 낮은 소리 22번 진동
; ----------------------------------------------------------------------
HeartThump:
	lda	#$16
	sta	SprW
; 스피커를 한 번 움직인다
HeartThumpTick:
	lda	SPKR                    ; 자기 수정
	ldx	#$70
; 짧은 대기
HeartThumpW1:
	dex
	bne	HeartThumpW1
; 곧바로 한 번 더 움직여 짧은 펄스를 만든다
HeartThumpTick2:
	lda	SPKR                    ; 자기 수정
	ldx	#$00
	ldy	#$12
; 다음 펄스까지 긴 대기
HeartThumpW2:
	dex
	bne	HeartThumpW2
	dey
	bne	HeartThumpW2
	dec	SprW
	bne	HeartThumpTick
	rts

; ----------------------------------------------------------------------
; 멜로디 4음
; ----------------------------------------------------------------------
HeartJingle:
	lda	#$00
	sta	TmpA9
; 한 음씩
HeartJingleLp:
	ldx	TmpA9
	lda	HeartPitch,x            ; 하트가 깨질 때 멜로디의 음높이
	sta	SndPitch
	lda	HeartDur,x              ; 하트가 깨질 때 멜로디의 길이
	sta	SndDur
	jsr	PlayTone                ; 한 음 내기
	inc	TmpA9
	lda	TmpA9
	cmp	#$04
	bne	HeartJingleLp
	rts

; ----------------------------------------------------------------------
; 스프링이 튈 때 나는 소리 4음
; ----------------------------------------------------------------------
SpringSound:
	lda	#$00
	sta	SprW
	jmp	SpringSndLoop

; 다음 음
SpringSndNext:
	inc	SprW
; 4음을 다 냈으면 끝
SpringSndLoop:
	ldx	SprW
	cpx	#$04
	beq	SpringSndRts
	lda	SpringPitch,x           ; 스프링 소리 4음
	sta	SndPitch
	tax
	ldy	#$00
	lda	#$02
	sta	SndDur                  ; 길이
; 스피커를 한 번 움직인다
SpringSndTick:
	lda	SPKR                    ; 자기 수정
; 길이 카운터
SpringSndWait:
	dey
	bne	SpringSndDex
	dec	SndDur
	beq	SpringSndNext
; 반주기 카운터
SpringSndDex:
	dex
	bne	SpringSndWait
	ldx	SndPitch
	jmp	SpringSndTick

SpringSndRts:
	rts

