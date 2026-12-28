; ==========================================================================
; 스테이지 클리어 연출
; ==========================================================================
; 스테이지 클리어는 두 가지다.
; RivetClear: 리벳 8개를 다 없앤 경우. 콩이 거꾸로 떨어지고 음악이 나온다.
; CheckGoal : 나머지 스테이지에서 폴린의 층에 도착한 경우. 하트가 깨지고 콩이 폴린을 데리고 올라간다.
; 둘 다 AddBonus 로 이어져 남은 보너스를 더하고 다음 스테이지로 간다.

; ----------------------------------------------------------------------
; 리벳 스테이지 클리어: 콩이 가슴을 치다가 거꾸로 떨어지고, 하트가 나온다.
; ----------------------------------------------------------------------
RivetClear:
	lda	MarioY                  ; 마리오 현재 Y (화면 줄, 그림 위쪽)
	sta	DrawRow
	lda	MarioW                  ; 마리오 그림 너비(3 또는 4)
	sta	SprW
	lda	MarioH                  ; 마리오 그림 높이(16 또는 20)
	sta	SprH
	lda	MarioX                  ; 마리오 현재 X
	sta	DrawCol
	lda	MarioImg                ; 지금 화면에 그려진 마리오 그림 주소
	sta	PtrA
	lda	MarioImg+1
	sta	PtrA+1
	jsr	DrawSprite              ; XOR 로 그린다(이미 있으면 지워진다)
	lda	#$00
	sta	FbIdx                   ; 처리 중인 불덩이 번호
; 남아 있는 불덩이를 하나씩 지운다
ClearFbLoop:
	ldx	FbIdx
	lda	FbY,x                   ; 불덩이 Y
	sta	DrawRow
	lda	FbX,x                   ; 불덩이 X, $FF = 빈 자리
	sta	DrawCol
	cmp	#$FF
	beq	ClearFbNext
	lda	#$10
	sta	SprH                    ; 높이 16줄
	lda	#$03
	sta	SprW
	lda	FbBlue,x                ; 지금 파란색으로 그려져 있으면 1
	tay
	lda	FbShift,x               ; 불덩이 위상
	cmp	#$FF
	beq	ClearFbNext
; 불덩이의 그림 주소를 다시 계산해 지운다
ClearFbErase:
	tax
	lda	Ofs48Lo,x               ; 위상별 그림 오프셋
	clc
	adc	FbSprLo,y
	sta	PtrA
	lda	FbSprHi,y
	sta	PtrA+1
	ldy	FbIdx
	lda	FbDir,y                 ; 0 왼쪽, 1 오른쪽
	adc	PtrA+1
	clc
	adc	FbDir,y
	clc
	adc	Ofs48Hi,x               ; 오프셋 상위 바이트
	sta	PtrA+1
	jsr	DrawSprite              ; XOR 로 그린다(이미 있으면 지워진다)
; 다음 불덩이
ClearFbNext:
	inc	FbIdx
	lda	FbIdx
	cmp	#$05
	bne	ClearFbLoop
; 가슴 치기 동작이 끝날 때까지 돌린다
ClearBeatEnd:
	lda	KongAnim                ; 콩 동작 단계, 0 = 쉬는 중
	beq	ClearPopups
	jsr	KongBeat                ; 가슴 치기 한 단계
	jmp	ClearBeatEnd

; 점수 표시가 사라질 때까지 기다린 뒤 가운데 층들을 지우고, 바닥 위에 무너진 철골 4겹을 그린다
ClearPopups:
	jsr	UpdatePopups            ; 점수 표시
	lda	PopupTimer              ; 점수 표시 남은 시간
	bne	ClearPopups
	lda	PopupTimer+1
	bne	ClearPopups
	lda	#$35
	sta	DrawRow
	lda	#$AC
	sta	DrawRow2
	jsr	BlankRows               ; 줄 지우기
	lda	#$A8
	jsr	CopyFloor               ; 바닥 무늬 복사
	lda	#$A3
	jsr	CopyFloor               ; 바닥 무늬 복사
	lda	#$9E
	jsr	CopyFloor               ; 바닥 무늬 복사
	lda	#$99
	jsr	CopyFloor               ; 바닥 무늬 복사
	jsr	DelayLongest            ; 긴 대기
	lda	#$00
	sta	KongAnim                ; 콩 동작 끝
	sta	TileColor
; 콩이 가슴을 치는 동안 돈다. TileColor 를 횟수로 쓴다
ClearBeatLoop:
	jsr	KongBeat                ; 가슴 치기 한 단계
	jsr	DelayShort              ; 짧은 대기
	lda	KongAnim
	bne	ClearBeatLoop
	inc	TileColor
	lda	TileColor
.if VERSION = 0
	cmp	#$08                    ; 가슴 치기 8주기
.else
	cmp	#$06			; 가슴 치기 8주기 -> 6주기
.endif
	bne	ClearBeatLoop
	jsr	DelayLongest            ; 긴 대기
	jsr	DelayLongest            ; 긴 대기
	jsr	DelayLongest            ; 긴 대기
	jsr	SetKongFront            ; 정면 콩 그림
	lda	#$06
	sta	SprW                    ; 너비 6바이트
	jsr	ClearBox                ; 네모 영역 지우기
	lda	#$1A
	sta	TileColor
	sta	DrawRow
	ldx	Stage                   ; 스테이지 종류: 0 통, 1 리벳, 2 엘리베이터, 3 컨베이어
	lda	KongStartX,x            ; 콩 시작 열(스테이지별)
	sta	DrawCol
	lda	#$05
	sta	SprW                    ; 너비 5바이트
	lda	#$20
	sta	SprH                    ; 높이 32줄
	lda	#<Ovl_KongBack          ; 그림: 뒷모습 콩(리벳 스테이지는 거꾸로 떨어지는 콩)
	sta	PtrA
	lda	#>Ovl_KongBack
	sta	PtrA+1
	jsr	DrawSprite              ; XOR 로 그린다(이미 있으면 지워진다)
; 떨어지기 전 짧은 대기
KongFallStart:
	jsr	DelayShort              ; 짧은 대기
; 뒤집힌 콩이 한 줄씩 떨어진다. TileColor 를 줄 번호로 쓴다. 줄 번호를 그대로 음높이로 쓴다
KongFallLoop:
	lda	TileColor
	sta	DrawRow
	clc
.if VERSION = 0
	adc	#$01
	sta	DrawRow2
.else
	jsr	PatKongFall		; 한 번에 여러 줄씩 떨어뜨린다
	nop
.endif
	lda	#$20
	sta	SprH                    ; 높이 32줄
	lda	#<Ovl_KongBack          ; 떨어지는 콩
	sta	PtrOld
	lda	#>Ovl_KongBack
	sta	PtrOld+1
; 한 줄: 옛 줄과 새 줄의 화면 주소
KongFallRow:
	ldy	DrawRow
	lda	HiresLo,y               ; 이 줄의 화면 주소
	clc
	adc	DrawCol
	sta	PtrA
	lda	HiresHi,y
	sta	PtrA+1
	ldy	DrawRow2
	lda	HiresLo,y               ; 이 줄의 화면 주소
	clc
	adc	DrawCol
	sta	PtrB
	lda	HiresHi,y
	sta	PtrB+1
	ldy	#$00
	ldx	#$00
; 한 바이트: 옛 자리를 지우고 한 줄 아래에 그린다
KongFallByte:
	lda	(PtrOld,x)
	eor	(PtrA),y
	ora	#$80
	sta	(PtrA),y
	lda	(PtrOld,x)
	eor	(PtrB),y                ; 화면과 XOR
	sta	(PtrB),y
	inc	PtrOld
	bne	KongFallNext
	inc	PtrOld+1
; 다음 바이트, 다음 줄
KongFallNext:
	iny
	cpy	#$05
	bne	KongFallByte
	inc	DrawRow
	inc	DrawRow2
	dec	SprH
	bne	KongFallRow
	jsr	DelayShort              ; 짧은 대기
.if VERSION = 0
	inc	TileColor
	lda	TileColor
	sta	SndPitch
	lda	#$06
.else
	nop				; 줄 증가는 PatKongFall 이 한다
	nop
	lda	TileColor
	sta	SndPitch
	lda	#$01
.endif
	sta	SndDur                  ; 길이
	jsr	PlayTone                ; 한 음 내기
	lda	TileColor
	cmp	#$79                    ; 바닥에 닿았나
	bne	KongFallLoop
	lda	#$96
	sta	SndDur                  ; 길이
	lda	#$FF
	sta	SndPitch                ; 음높이
	jsr	PlayTone                ; 착지 소리
	lda	#$06
	sta	LoopCnt
; 떨어진 뒤 잠시 쉰다
ClearWait:
	jsr	DelayLongest            ; 긴 대기
	dec	LoopCnt
	bne	ClearWait
	lda	#$00
	sta	DrawRow
	lda	#$35
	sta	DrawRow2
	jsr	BlankRows               ; 꼭대기 층을 지운다
	lda	#$AD
	sta	DrawRow
	lda	#$35
	sta	DrawRow2
	ldx	#$05
; 바닥 무늬를 줄 $35 에 복사해 폴린과 마리오가 설 자리를 만든다
ClearGirders:
	ldy	DrawRow
	lda	HiresLo,y               ; 이 줄의 화면 주소
	clc
	adc	#$08
	sta	PtrA
	lda	HiresHi,y
	sta	PtrA+1
	ldy	DrawRow2
	lda	HiresLo,y               ; 이 줄의 화면 주소
	clc
	adc	#$08
	sta	PtrB
	lda	HiresHi,y
	sta	PtrB+1
	ldy	#$00
; 24바이트 한 줄을 복사한다
ClearGirderCopy:
	lda	(PtrA),y
	sta	(PtrB),y
	iny
	cpy	#$18
	bne	ClearGirderCopy
	inc	DrawRow
	inc	DrawRow2
	dex
	bne	ClearGirders
	lda	#$0F
	sta	SprH                    ; 높이 15줄
	lda	#$0E
	sta	DrawCol                 ; 열 14
	lda	#$02
	sta	SprW                    ; 너비 2바이트
	lda	#$26
	sta	DrawRow                 ; 줄 38
	lda	#<Spr_Pauline           ; 그림: 폴린 2장
	sta	PtrA
	lda	#>Spr_Pauline
	sta	PtrA+1
	jsr	DrawSprite              ; XOR 로 그린다(이미 있으면 지워진다)
	lda	#$25
	sta	DrawRow                 ; 줄 37
	lda	#$16
	sta	DrawCol                 ; 열 22
	lda	#$03
	sta	SprW                    ; 너비 3바이트
	lda	#$10
	sta	SprH                    ; 높이 16줄
	lda	#<Spr_StandL            ; 그림: 마리오 왼쪽 서기
	sta	PtrA
	lda	#>Spr_StandL
	sta	PtrA+1
	jsr	DrawSprite              ; XOR 로 그린다(이미 있으면 지워진다)
	lda	#$16
	sta	DrawRow                 ; 줄 22
	lda	#$04
	sta	SprW                    ; 너비 4바이트
	lda	#$11
	sta	DrawCol                 ; 열 17
	lda	#$10
	sta	SprH                    ; 높이 16줄
	lda	#<Spr_Heart             ; 그림: 하트
	sta	PtrA
	lda	#>Spr_Heart
	sta	PtrA+1
	jsr	DrawSprite              ; XOR 로 그린다(이미 있으면 지워진다)
; 순서와 레벨을 올린다
NextLevel:
	ldx	CurPlayer               ; 현재 플레이어 0/1
	inc	StageSeq,x              ; 다음 스테이지 순서
	inc	Level,x                 ; 다음 레벨
	lda	LevelShown,x            ; 화면에 쓰는 레벨 - 1
	cmp	#$63
	bcs	NextLevelMusic
	inc	LevelShown,x
; HOW HIGH 화면의 콩을 1마리부터 다시 쌓는다
NextLevelMusic:
	lda	#$00
	sta	HowHighNo,x             ; 이번 레벨에서 몇 번째 스테이지인지
	lda	WalkSndTick+2
	cmp	#>SPKR                  ; 소리가 꺼져 있으면 음악을 건너뛴다
	bne	ClearMusicDone
	lda	#$00
	sta	LoopCnt
; 한 음과 짧은 쉼표를 번갈아 낸다
ClearMusicLoop:
	ldx	LoopCnt
.if VERSION = 0
	lda	ClearPitch,x            ; 리벳 스테이지 클리어 음악
	sta	SndPitch
	lda	ClearDur,x              ; 클리어 음악의 길이
	sta	SndDur
.else
	lda	PatClearPitch,x
	sta	SndPitch
	lda	PatClearDur,x
	sta	SndDur
.endif
	jsr	PlayTone                ; 한 음 내기
	lda	#$01
	sta	SndPitch                ; 쉼표
	lda	#$08
	sta	SndDur                  ; 길이
	jsr	PlayTone                ; 한 음 내기
	inc	LoopCnt
	lda	LoopCnt
.if VERSION = 0
	cmp	#$15
.else
	cmp	#$19			; 25음
.endif
	bne	ClearMusicLoop
; 음악이 끝난 뒤 잠시 쉰다
ClearMusicDone:
	jsr	DelayLongest            ; 긴 대기
	jsr	DelayLongest            ; 긴 대기

; ----------------------------------------------------------------------
; 남은 보너스를 점수에 더하고 다음 스테이지로
; ----------------------------------------------------------------------
AddBonus:
	jsr	DelayLongest            ; 긴 대기
	jsr	DelayLongest            ; 긴 대기
	lda	CurPlayer               ; 현재 플레이어 0/1
	asl	a
	asl	a
	asl	a                       ; 플레이어 번호 x 8 = 점수 배열 위치
	tax
	lda	BonusHi                 ; 보너스 1000 자리
	clc
	adc	Score+3,x               ; 점수 배열
	sta	Score+3,x               ; 점수 1000 자리
	lda	BonusLo                 ; 보너스 100 자리
	clc
	adc	Score+2,x
	sta	Score+2,x               ; 점수 100 자리
	jsr	FixScoreCarry           ; 점수 자리올림
	jsr	DelayLongest            ; 긴 대기
	jsr	DelayLongest            ; 긴 대기
	ldx	CurPlayer
	lda	Level,x                 ; 현재 플레이어의 레벨
	cmp	#$06                    ; 레벨은 5 에서 멈춘다
	bcc	CapStageSeq
	lda	#$05
	sta	Level,x
; 스테이지 순서표의 끝을 넘었나
CapStageSeq:
	ldx	CurPlayer
	lda	StageSeq,x              ; StageOrder 표의 위치
	cmp	#$14
	bcc	GoStartStage
	lda	#$0E                    ; 마지막 6개 스테이지를 되풀이한다
	sta	StageSeq,x
; 다음 스테이지 시작
GoStartStage:
	jmp	StartStage              ; 스테이지 시작으로

; ----------------------------------------------------------------------
; DrawRow 부터 DrawRow2 직전까지 열 9~30을 지운다
; ----------------------------------------------------------------------
BlankRows:
	ldy	DrawRow
	lda	HiresLo,y               ; 이 줄의 화면 주소
	clc
	adc	#$09
	sta	PtrA
	lda	HiresHi,y
	sta	PtrA+1
	ldy	#$00
; 22바이트를 0 으로
BlankRowsByte:
	lda	#$00
	sta	(PtrA),y
	iny
	cpy	#$16
	bne	BlankRowsByte
	inc	DrawRow
	lda	DrawRow
	cmp	DrawRow2
	bne	BlankRows
	rts

; ----------------------------------------------------------------------
; 줄 $AD 부터 5줄(바닥)을 줄 A 로 복사한다
; ----------------------------------------------------------------------
CopyFloor:
	sta	DrawRow2
	lda	#$AD
	sta	DrawRow
	lda	#$05
	sta	SprH                    ; 높이 5줄
; 5줄을 복사한다
CopyFloorRow:
	ldy	DrawRow
	lda	HiresLo,y               ; 이 줄의 화면 주소
	clc
	adc	#$0A
	sta	PtrA
	lda	HiresHi,y
	sta	PtrA+1
	ldy	DrawRow2
	lda	HiresLo,y               ; 이 줄의 화면 주소
	clc
	adc	#$0A
	sta	PtrB
	lda	HiresHi,y
	sta	PtrB+1
	ldy	#$00
; 20바이트 한 줄을 복사한다
CopyFloorByte:
	lda	(PtrA),y
	sta	(PtrB),y
	iny
	cpy	#$14
	bne	CopyFloorByte
	inc	DrawRow
	inc	DrawRow2
	dec	SprH
	bne	CopyFloorRow
	rts

; ----------------------------------------------------------------------
; 짧은 지연(256 x 10)
; ----------------------------------------------------------------------
DelayShort:
	ldx	#$00
	ldy	#$0A
; 안쪽 256회
DelayShortLp:
	inx
	bne	DelayShortLp
	dey
	bne	DelayShortLp
	rts

; ----------------------------------------------------------------------
; 지연(256 x 110)
; ----------------------------------------------------------------------
DelayLong:
	ldx	#$00
	ldy	#$6E
; 안쪽 256회
DelayLongLp:
	inx
	bne	DelayLongLp
	dey
	bne	DelayLongLp
	rts

; ----------------------------------------------------------------------
; 지연(256 x 70)
; ----------------------------------------------------------------------
DelayMid:
	ldx	#$00
	ldy	#$46
; 안쪽 256회
DelayMidLp:
	inx
	bne	DelayMidLp
	dey
	bne	DelayMidLp
	rts

; ----------------------------------------------------------------------
; 폴린이 있는 층에 도착했는지 확인(리벳 스테이지 제외). 도착하면 돌아오지 않고 다음 스테이지로 간다(스택에 복귀 주소 2바이트가 남지만 실행에는 지장이 없다)
; ----------------------------------------------------------------------
CheckGoal:
	ldx	Stage                   ; 스테이지 종류: 0 통, 1 리벳, 2 엘리베이터, 3 컨베이어
	cpx	#$01
	bne	CheckGoalY
CheckGoalRts:
	rts

; 목표 줄에 닿았으면 클리어. 마리오를 서 있는 그림으로 바꾼다
CheckGoalY:
	lda	MarioY                  ; 마리오 현재 Y (화면 줄, 그림 위쪽)
	cmp	GoalY,x                 ; 폴린이 있는 층의 MarioY
	bne	CheckGoalRts
	lda	MarioY
	sta	DrawRow
	lda	MarioX                  ; 마리오 현재 X
	sta	DrawCol
	lda	#$03
	sta	SprW                    ; 너비 3바이트
	lda	#$10
	sta	SprH                    ; 높이 16줄
	lda	MarioImg                ; 지금 화면에 그려진 마리오 그림 주소
	sta	PtrA
	lda	MarioImg+1
	sta	PtrA+1
	jsr	DrawSprite              ; XOR 로 그린다(이미 있으면 지워진다)
	lda	#$03
	sta	SprW
	lda	#$10
	sta	SprH                    ; 높이 16줄
	lda	MarioY
	sta	DrawRow
	ldx	MarioShift              ; 마리오 그림의 픽셀 위상 0~6 (한 단계 = 2픽셀)
	lda	Stage
	beq	GoalStandRight          ; 통 스테이지면
	lda	#<Spr_StandL            ; 그림: 마리오 왼쪽 서기
	clc
	adc	Ofs48Lo,x               ; 위상별 그림 오프셋
	sta	PtrA
	lda	#>Spr_StandL
	adc	Ofs48Hi,x               ; 오프셋 상위 바이트
	sta	PtrA+1
	jmp	GoalHeart

; 통 스테이지에서는 오른쪽을 보고 선다
GoalStandRight:
	lda	#<Spr_StandR            ; 그림: 마리오 오른쪽 서기
	clc
	adc	Ofs48Lo,x               ; 위상별 그림 오프셋
	sta	PtrA
	lda	#>Spr_StandR
	adc	Ofs48Hi,x               ; 오프셋 상위 바이트
	sta	PtrA+1
; 폴린 옆에 하트를 그린다
GoalHeart:
	jsr	DrawSprite              ; XOR 로 그린다(이미 있으면 지워진다)
	ldx	Stage
	lda	HeartY,x                ; 하트의 줄, $FF = 이 스테이지에는 없음
	sta	DrawRow
	lda	HeartX,x                ; 하트의 열
	sta	DrawCol
	lda	#$10
	sta	SprH                    ; 높이 16줄
	lda	#$04
	sta	SprW                    ; 너비 4바이트
	lda	#<Spr_Heart             ; 그림: 하트
	sta	PtrA
	lda	#>Spr_Heart
	sta	PtrA+1
	jsr	DrawSprite              ; XOR 로 그린다(이미 있으면 지워진다)
	jsr	DelayLongest            ; 긴 대기
	jsr	DelayLongest            ; 긴 대기
	lda	#$20
	sta	SprH                    ; 높이 32줄
	lda	KongX                   ; 콩 X
	sta	DrawCol
	lda	KongY                   ; 콩 Y
	sta	DrawRow
	lda	#$06
	sta	SprW                    ; 너비 6바이트
	lda	Stage
	cmp	#$03                    ; 컨베이어 스테이지인가
	bne	GoalEraseKong
	ldx	KongShift               ; 콩 그림 위상
	lda	Ofs192Lo,x              ; 위상별 그림 오프셋
	clc
	adc	#<Spr_KongFront         ; 그림: 정면 콩
	sta	PtrA
	lda	Ofs192Hi,x              ; 오프셋 상위 바이트
	adc	#>Spr_KongFront
	sta	PtrA+1
	jsr	DrawSprite              ; XOR 로 그린다(이미 있으면 지워진다)
	jmp	KongClimbInit

; 콩을 지운다
GoalEraseKong:
	jsr	ClearBox                ; 네모 영역 지우기
; 사다리를 타는 뒷모습 콩을 그린다
KongClimbInit:
	ldx	Stage                   ; 스테이지 종류: 0 통, 1 리벳, 2 엘리베이터, 3 컨베이어
	lda	KongClimbY,x            ; 콩이 사다리를 타기 시작하는 줄
	sta	DrawRow
	sta	TileColor
	lda	KongClimbX,x            ; 콩이 타는 사다리의 열
	sta	DrawCol
	sta	KongX                   ; 콩 X
	lda	#$00
	sta	KongShift
	sta	Temp56
	lda	#$05
	sta	SprW                    ; 너비 5바이트
	lda	#$20
	sta	SprH                    ; 높이 32줄
	lda	#<Ovl_KongBack          ; 그림: 뒷모습 콩(리벳 스테이지는 거꾸로 떨어지는 콩)
	sta	PtrA
	lda	#>Ovl_KongBack
	sta	PtrA+1
	jsr	DrawSprite              ; XOR 로 그린다(이미 있으면 지워진다)

; ----------------------------------------------------------------------
; 콩이 사다리를 타고 화면 위로 올라간다. TileColor = 콩의 줄, Temp56 = 화면 위로 잘려 나간 줄 수
; ----------------------------------------------------------------------
KongClimbLoop:
	lda	TileColor
	sta	DrawRow
	beq	KongClimbSet
	sec
	sbc	#$01
; 화면에 남은 줄 수와 그림의 시작 위치를 정한다
KongClimbSet:
	sta	DrawRow2
	lda	#$20
	sec
	sbc	Temp56
	sta	SprH
	lda	KongShift               ; 콩 그림 위상
	lsr	a
	lsr	a
	tax
	lda	KongClimbOfs,x          ; 뒷모습 콩 그림 2장의 오프셋
	clc
	adc	#<Ovl_KongBack          ; 그림: 뒷모습 콩(리벳 스테이지는 거꾸로 떨어지는 콩)
	sta	PtrOld
	lda	#>Ovl_KongBack
	adc	#$00
	sta	PtrOld+1
	ldx	Temp56
	cpx	#$00
	beq	KongClimbPose
	dex
	lda	PtrOld
	clc
	adc	Times5,x                ; (n) x 5, 올라가는 콩의 가려진 줄 수 -> 바이트 오프셋
	sta	PtrOld
	bcc	KongClimbPose
	inc	PtrOld+1
; 4번마다 뒷모습 그림 2장을 번갈아 쓴다
KongClimbPose:
	inc	KongShift
	lda	KongShift
	cmp	#$08
	bne	KongClimbNew
	lda	#$00
	sta	KongShift
; 새 그림의 시작 주소
KongClimbNew:
	lda	KongShift
	lsr	a
	lsr	a
	tax
	lda	KongClimbOfs,x
	clc
	adc	#<Ovl_KongBack          ; 그림: 뒷모습 콩(리벳 스테이지는 거꾸로 떨어지는 콩)
	sta	PtrNew
	lda	#>Ovl_KongBack
	adc	#$00
	sta	PtrNew+1
	ldx	Temp56
	lda	PtrNew
	clc
	adc	Times5,x
	sta	PtrNew
	bcc	KongClimbRow
	inc	PtrNew+1
; 한 줄: 옛 줄과 한 줄 위의 화면 주소
KongClimbRow:
	ldy	DrawRow
	lda	HiresLo,y               ; 이 줄의 화면 주소
	clc
	adc	KongX                   ; 콩 X
	sta	PtrA
	lda	HiresHi,y
	sta	PtrA+1
	ldy	DrawRow2
	lda	HiresLo,y               ; 이 줄의 화면 주소
	clc
	adc	KongX
	sta	PtrB
	lda	HiresHi,y
	sta	PtrB+1
	ldy	#$00
	ldx	#$00
; 한 바이트: 옛 그림을 지우고 새 그림을 그린다
KongClimbByte:
	lda	(PtrOld,x)
	eor	(PtrA),y
	ora	#$80
	sta	(PtrA),y
	lda	(PtrNew,x)
	eor	(PtrB),y                ; 화면과 XOR
	ora	#$80
	sta	(PtrB),y
	inc	PtrOld
	bne	KongClimbInc
	inc	PtrOld+1
; 새 그림 주소의 상위 바이트 올림
KongClimbInc:
	inc	PtrNew
	bne	KongClimbNext
	inc	PtrNew+1
; 다음 바이트, 다음 줄
KongClimbNext:
	iny
	cpy	#$05
	bne	KongClimbByte
	inc	DrawRow
	inc	DrawRow2
	dec	SprH
	bne	KongClimbRow
	lda	Temp56
	beq	KongClimbStep
	lda	KongX                   ; 콩 X
	sta	DrawCol
	ldy	DrawRow
	jsr	SetRowPtr               ; PtrB = 화면 주소
; 화면 위로 잘린 만큼 맨 아래 남은 줄을 지운다
KongClimbLast:
	ldy	#$00
	ldx	#$00
; 5바이트 지우기
KongClimbLastLp:
	lda	(PtrOld,x)
	eor	(PtrB),y                ; 화면과 XOR
	ora	#$80
	sta	(PtrB),y
	inc	PtrOld
	bne	KongClimbLastNx
	inc	PtrOld+1
; 다음 바이트
KongClimbLastNx:
	iny
	cpy	#$05
	bne	KongClimbLastLp
; 꼭대기에 닿은 뒤부터는 한 줄씩 잘려 나간다
KongClimbStep:
	jsr	DelayMid                ; 대기
	lda	TileColor
	bne	KongClimbUp
	inc	Temp56
	lda	Temp56
	cmp	#$01
	beq	HeartBreak
	cmp	#$20
	beq	GoalDone
	jmp	KongClimbLoop

; 한 줄 위로
KongClimbUp:
	dec	TileColor
	jmp	KongClimbLoop

; 콩이 완전히 사라졌다. 다음 스테이지로
GoalDone:
	ldx	CurPlayer               ; 현재 플레이어 0/1
	inc	StageSeq,x              ; StageOrder 표의 위치
	inc	HowHighNo,x             ; HOW HIGH 화면의 콩 수 + 1
	jmp	AddBonus

; ----------------------------------------------------------------------
; 콩이 한 줄 사라진 순간 폴린을 지우고 하트를 깨진 하트로 바꾼다
; ----------------------------------------------------------------------
HeartBreak:
	ldx	Stage                   ; 스테이지 종류: 0 통, 1 리벳, 2 엘리베이터, 3 컨베이어
	lda	HeartY,x                ; 하트의 줄, $FF = 이 스테이지에는 없음
	sta	DrawRow
	lda	HeartX,x                ; 하트의 열
	sta	DrawCol
	lda	#$10
	sta	SprH                    ; 높이 16줄
	lda	#$04
	sta	SprW                    ; 너비 4바이트
	lda	#<Spr_Heart             ; 그림: 하트
	sta	PtrA
	lda	#>Spr_HeartBroken
	sta	PtrA+1
	jsr	DrawSprite              ; XOR 로 그린다(이미 있으면 지워진다)
	ldx	Stage
	lda	HeartY,x
	sta	DrawRow
	lda	HeartX,x
	sta	DrawCol
	lda	#$10
	sta	SprH                    ; 높이 16줄
	lda	#$04
	sta	SprW                    ; 너비 4바이트
	lda	#<Spr_HeartBroken       ; 그림: 깨진 하트
	sta	PtrA
	lda	#>Spr_HeartBroken
	sta	PtrA+1
	jsr	DrawSprite              ; XOR 로 그린다(이미 있으면 지워진다)
	jsr	DrawPauline             ; 폴린 그리기
	jsr	HeartSounds             ; 하트가 깨지는 소리
	jmp	KongClimbLoop

; ----------------------------------------------------------------------
; 긴 지연(약 0.2초). 안쪽 256회 x 160
; ----------------------------------------------------------------------
DelayLongest:
	ldy	#$A0
	ldx	#$00
; 안쪽 256회
DelayLongestLp:
	inx
	bne	DelayLongestLp
	dey
	bne	DelayLongestLp
	rts

; ----------------------------------------------------------------------
; ESC 일시정지. 오래 두면 화면을 반전시켜 번인을 막는다
; ----------------------------------------------------------------------
PauseGame:
	bit	KBDSTRB                 ; 키 입력 지움
	lda	#$00
	sta	LoopCnt
	sta	TmpBA
; 키를 기다린다
PauseLoop:
	lda	KBD                     ; 키보드 읽기
	bmi	PauseEnd
	jsr	DelayShort              ; 짧은 대기
	inc	LoopCnt
	bne	PauseLoop
	lda	TmpBA
	eor	#$01                    ; 약 256번 지연마다 화면 반전
	sta	TmpBA
	jsr	InvertScreen            ; 화면 반전
	jmp	PauseLoop

; 화면이 반전된 상태면 되돌린다
PauseEnd:
	bit	KBDSTRB                 ; 키 입력 지움
	lda	TmpBA
	beq	PauseRts
	jsr	InvertScreen            ; 화면 반전
PauseRts:
	rts

; ----------------------------------------------------------------------
; 화면 전체를 반전시킨다
; ----------------------------------------------------------------------
InvertScreen:
	ldy	#$00
	sty	PtrA
	lda	#>HIRES1
	sta	PtrA+1
	sta	SprH
; $2000-$3FFF 전체의 비트를 뒤집는다
InvertLoop:
	lda	(PtrA),y
	eor	#$FF
	sta	(PtrA),y
	iny
	bne	InvertLoop
	inc	PtrA+1
	dec	SprH
	bne	InvertLoop
	rts
