; ==========================================================================
; 콩, 폴린, 기름통 불, 아이템
; ==========================================================================
; 콩의 걷기, 던지기, 가슴 치기와 폴린, 기름통 불, 아이템, 벨트가 마리오를 미는 처리다.

; ----------------------------------------------------------------------
; 컨베이어 스테이지에서 콩이 열 4~$1E 사이를 걷는다. 왼쪽 끝에 닿으면 위쪽 벨트 방향이 바뀐다
; ----------------------------------------------------------------------
KongWalk:
	lda	KongX                   ; 콩 X
	sta	KongNewX                ; 콩 새 X
	lda	KongShift               ; 콩 그림 위상
	sta	KongNewShift            ; 콩 새 위상
	lda	KongDir                 ; 0 왼쪽, 1 오른쪽
	bne	KongWalkR
	dec	KongNewShift
	lda	KongNewShift
	cmp	#$03                    ; 바이트 경계를 넘었나
	beq	KongWalkLByte
	cmp	#$FF
	bne	KongWalkDrawJmp
	lda	#$06
	sta	KongNewShift
; 한 바이트 왼쪽. 왼쪽 끝이면 돌아서면서 벨트 방향을 뒤집는다
KongWalkLByte:
	dec	KongNewX
	lda	KongNewX
	cmp	#$04                    ; 왼쪽 끝
	bne	DrawKongMove
	lda	#$01
	sta	KongDir
	eor	BeltReverse             ; 벨트 방향 반전
	sta	BeltReverse
	ldx	#$00
; 벨트 위 파이들의 방향도 뒤집는다
KongFlipPies:
	lda	PieY,x                  ; 파이 Y
	cmp	#$80                    ; 아래쪽 벨트의 파이만
	bcc	KongFlipNext
	lda	PieDir,x                ; 파이 방향: 0 왼쪽, 1 오른쪽
	eor	#$01                    ; 0 <-> 1
	sta	PieDir,x
; 다음 파이
KongFlipNext:
	inx
	cpx	#$05
	bne	KongFlipPies
; 그리기로
KongWalkDrawJmp:
	jmp	DrawKongMove

; 오른쪽으로 걷는다
KongWalkR:
	inc	KongNewShift
	lda	KongNewShift
	cmp	#$04                    ; 바이트 경계를 넘었나
	beq	KongWalkRByte
	cmp	#$07
	bne	DrawKongMove
	lda	#$00
	sta	KongNewShift
; 한 바이트 오른쪽. 오른쪽 끝이면 돌아선다
KongWalkRByte:
	inc	KongNewX
	lda	KongNewX
	cmp	#$1E                    ; 오른쪽 끝
	bne	DrawKongMove
	lda	#$00
	sta	KongDir
; 콩 이동 그리기: PtrOld = 옛 그림, PtrNew = 새 그림
DrawKongMove:
	ldx	KongShift
	lda	Ofs192Lo,x              ; 위상별 그림 오프셋
	clc
	adc	#<Spr_KongFront         ; 그림: 정면 콩
	sta	PtrOld
	lda	Ofs192Hi,x              ; 오프셋 상위 바이트
	adc	#>Spr_KongFront
	sta	PtrOld+1
	ldx	KongNewShift
	lda	Ofs192Lo,x              ; 위상별 그림 오프셋
	clc
	adc	#<Spr_KongFront         ; 그림: 정면 콩
	sta	PtrNew
	lda	Ofs192Hi,x              ; 오프셋 상위 바이트
	adc	#>Spr_KongFront
	sta	PtrNew+1
	lda	KongY                   ; 콩 Y
	sta	DrawRow
	lda	#$20
	sta	SprH                    ; 높이 32줄
	ldx	#$00
; 한 줄: 옛 위치와 새 위치의 화면 주소를 구한다
DrawKongRow:
	ldy	DrawRow
	lda	HiresLo,y               ; 이 줄의 화면 주소
	clc
	adc	KongX                   ; 콩 X
	sta	PtrB
	lda	HiresHi,y
	sta	PtrB+1
	sta	PtrA+1
	lda	HiresLo,y               ; 이 줄의 화면 주소
	clc
	adc	KongNewX                ; 콩 새 X
	sta	PtrA
	ldy	#$00
	lda	#$06
	sta	ColCnt
; 한 바이트: 옛 그림을 지우고 새 그림을 그린다
DrawKongByte:
	lda	(PtrOld,x)
	eor	(PtrB),y                ; 화면과 XOR
	sta	(PtrB),y
	lda	(PtrNew,x)
	eor	(PtrA),y
	sta	(PtrA),y
	inc	PtrOld
	bne	DrawKongInc
	inc	PtrOld+1
; 새 그림 주소의 상위 바이트 올림
DrawKongInc:
	inc	PtrNew
	bne	DrawKongNext
	inc	PtrNew+1
; 다음 바이트, 다음 줄. 끝나면 새 위치를 현재 위치로 저장한다
DrawKongNext:
	iny
	dec	ColCnt
	bne	DrawKongByte
	inc	DrawRow
	dec	SprH
	bne	DrawKongRow
	lda	KongNewX
	sta	KongX
	lda	KongNewShift            ; 콩 새 위상
	sta	KongShift               ; 콩 그림 위상
	rts

; ----------------------------------------------------------------------
; 벨트 방향으로 마리오를 1스텝 민다. 위층(Y=$47)은 가운데를 기준으로 방향이 다르다
; ----------------------------------------------------------------------
BeltPushMario:
	lda	MarioX                  ; 마리오 현재 X
	sta	MarioNewX               ; 마리오 새 X (바이트 열 0~39)
	lda	MarioY                  ; 마리오 현재 Y (화면 줄, 그림 위쪽)
	sta	MarioNewY               ; 마리오 새 Y
	lda	BeltReverse             ; 위아래 벨트 방향
	sta	SprW
	lda	MarioY
	cmp	#$47                    ; 가운데 층은 항상 가운데(기름통) 쪽으로
	bne	BeltDir
	lda	#$01
	sta	SprW
	lda	MarioNewX
	cmp	#$12
	bcc	BeltDir
	lda	#$01
	eor	SprW
	sta	SprW
; 0 이면 왼쪽, 아니면 오른쪽으로 민다
BeltDir:
	lda	SprW
	bne	BeltRight
	lda	MarioShift              ; 마리오 그림의 픽셀 위상 0~6 (한 단계 = 2픽셀)
	cmp	#$04                    ; 다음 걸음이 바이트 경계를 넘는가
	beq	BeltLeftEdge
	cmp	#$00
	bne	BeltLeftPix
; 화면 왼쪽 끝이면 밀지 않는다
BeltLeftEdge:
	lda	MarioNewX
	beq	BeltDraw
	lda	MarioShift
	cmp	#$04                    ; 다음 걸음이 바이트 경계를 넘는가
	beq	BeltLeftByte
	lda	#$07
	sta	MarioShift
; 한 바이트 왼쪽
BeltLeftByte:
	dec	MarioNewX
; 2픽셀 왼쪽
BeltLeftPix:
	dec	MarioShift
	jmp	BeltDraw

; 오른쪽으로 민다
BeltRight:
	lda	MarioShift
	cmp	#$03                    ; 다음 걸음이 바이트 경계를 넘는가
	beq	BeltRightEdge
	cmp	#$06
	bne	BeltRightPix
; 화면 오른쪽 끝이면 밀지 않는다
BeltRightEdge:
	lda	MarioNewX
	cmp	#$24
	bcs	BeltDraw
	lda	MarioShift
	cmp	#$03                    ; 다음 걸음이 바이트 경계를 넘는가
	beq	BeltRightByte
	lda	#$FF
	sta	MarioShift
; 한 바이트 오른쪽
BeltRightByte:
	inc	MarioNewX
; 2픽셀 오른쪽
BeltRightPix:
	inc	MarioShift
; 밀린 위치에서 걷는 그림을 그린다
BeltDraw:
	lda	HasHammer               ; 망치를 들었으면 1. 불덩이 루틴도 그림 색 선택에 쓴다
	bne	BeltDrawHammer
	lda	MarioFacing             ; 방향: 0 왼쪽, 1 오른쪽
	bne	BeltDrawRight
	jmp	SetWalkLeftImg

; 오른쪽을 보고 있을 때
BeltDrawRight:
	jmp	SetWalkRightImg

; 망치를 들고 있을 때
BeltDrawHammer:
	lda	MarioFacing
	bne	BeltDrawHammerR
	jmp	SetHammerLeftImg

; 망치를 들고 오른쪽을 보고 있을 때
BeltDrawHammerR:
	jmp	SetHammerRightImg

; ----------------------------------------------------------------------
; 기름통 불 그림 2장을 번갈아 그린다
; ----------------------------------------------------------------------
AnimOilFire:
	ldx	OilFireAnim             ; 기름통 불 그림 번호 0/1
	lda	OilFireOfs,x            ; 기름통 불 그림 2장의 오프셋
	clc
	adc	#<Spr_OilFire           ; 그림: 기름통 불 2장
	sta	PtrA
	lda	#>Spr_OilFire
	adc	#$00
	sta	PtrA+1
	ldx	Stage                   ; 스테이지 종류: 0 통, 1 리벳, 2 엘리베이터, 3 컨베이어
	lda	OilFireX,x              ; 기름통 불 위치, $FF = 없음
	sta	DrawCol
	lda	OilFireY,x              ; 기름통 불의 줄, $FF = 없음
	sta	DrawRow
	lda	#$02
	sta	SprW                    ; 너비 2바이트
	lda	#$0D
	sta	SprH                    ; 높이 13줄
	jsr	DrawSprite              ; XOR 로 그린다(이미 있으면 지워진다)
	lda	#$01
	eor	OilFireAnim             ; 0 <-> 1
	sta	OilFireAnim
	tax
	lda	OilFireOfs,x
	clc
	adc	#<Spr_OilFire           ; 그림: 기름통 불 2장
	sta	PtrA
	lda	#>Spr_OilFire
	adc	#$00
	sta	PtrA+1
	ldx	Stage
	lda	OilFireX,x
	sta	DrawCol
	lda	OilFireY,x
	sta	DrawRow
	lda	#$02
	sta	SprW                    ; 너비 2바이트
	lda	#$0D
	sta	SprH                    ; 높이 13줄
	jsr	DrawSprite              ; XOR 로 그린다(이미 있으면 지워진다)
	rts

; ----------------------------------------------------------------------
; PaulineAnim 에 맞는 그림을 스테이지별 위치에 그린다
; ----------------------------------------------------------------------
DrawPauline:
	ldx	Stage                   ; 스테이지 종류: 0 통, 1 리벳, 2 엘리베이터, 3 컨베이어
	lda	PaulineX,x              ; 폴린의 열(스테이지별)
	sta	DrawCol
	lda	PaulineY,x              ; 폴린의 줄(스테이지별)
	sta	DrawRow
	lda	#$0F
	sta	SprH                    ; 높이 15줄
	lda	#$02
	sta	SprW                    ; 너비 2바이트
	ldx	PaulineAnim             ; 폴린 그림 번호 0/1
	lda	PaulineOfs,x            ; 폴린 그림 2장의 오프셋
	clc
	adc	#<Spr_Pauline           ; 그림: 폴린 2장
	sta	PtrA
	lda	#>Spr_Pauline
	adc	#$00
	sta	PtrA+1
	jsr	DrawSprite              ; XOR 로 그린다(이미 있으면 지워진다)
	rts

; ----------------------------------------------------------------------
; 지금 그림을 지우고 다른 그림을 그린다
; ----------------------------------------------------------------------
AnimPauline:
	jsr	DrawPauline             ; 폴린 그리기
	lda	#$01
	eor	PaulineAnim             ; 폴린 그림 번호 0/1
	sta	PaulineAnim
	jsr	DrawPauline             ; 폴린 그리기
	rts

; ----------------------------------------------------------------------
; 마리오가 아이템(우산, 모자, 가방 등)에 닿았으면 점수를 주고 지운다
; ----------------------------------------------------------------------
CheckItems:
	lda	Stage                   ; 스테이지 종류: 0 통, 1 리벳, 2 엘리베이터, 3 컨베이어
	asl	a
	asl	a                       ; x 4
	tax
	ldy	#$00
	lda	MarioY                  ; 마리오 현재 Y (화면 줄, 그림 위쪽)
	sta	SprW
	lda	HasHammer               ; 망치를 들었으면 1. 불덩이 루틴도 그림 색 선택에 쓴다
	beq	CheckItemLoop
	lda	MarioY
	clc
	adc	#$04
	sta	SprW
; 아이템 4개와 열을 비교한다(1칸 차이까지 허용)
CheckItemLoop:
	lda	ItemX,x                 ; 스테이지 x 4, $FF = 없음
	cmp	MarioX                  ; 마리오 현재 X
	beq	TakeItem
	clc
	adc	#$01
	cmp	MarioX
	beq	TakeItem
; 다음 아이템
CheckItemNext:
	inx
	iny
	cpy	#$04
	bne	CheckItemLoop
	rts

; 줄도 같고 아직 남아 있으면 가져간다
TakeItem:
	lda	ItemY,x                 ; 아이템의 MarioY 기준 줄. $FF = 없음
	cmp	SprW
	bne	CheckItemNext
	lda	ItemTaken,x             ; 스테이지 x 4 + 아이템 번호
	bne	CheckItemNext
	inc	ItemTaken,x
	lda	ItemX,x
	sta	DrawCol
	inc	DrawCol
	lda	ItemY,x
	sta	DrawRow
	lda	#$10
	sta	SprH                    ; 높이 16줄
	lda	#$02
	sta	SprW                    ; 너비 2바이트
	cpy	#$02
	bne	TakeItemErase
	lda	Stage
	cmp	#$02                    ; 엘리베이터 스테이지인가
	bne	TakeItemErase
	ldy	#$04
; 아이템을 지우고 점수를 준다
TakeItemErase:
	lda	ItemSprLo,y
	sta	PtrA
	lda	ItemSprHi,y
	sta	PtrA+1
	stx	SaveX
	jsr	DrawSprite              ; XOR 로 그린다(이미 있으면 지워진다)
	ldx	SaveX
	lda	ItemY,x
	clc
	adc	#$04
	sta	DrawRow
	lda	ItemX,x
	sta	DrawCol
	ldx	CurPlayer               ; 현재 플레이어 0/1
	lda	Level,x                 ; 현재 플레이어의 레벨
	tax
	lda	CurPlayer
	asl	a
	asl	a
	asl	a                       ; 플레이어 번호 x 8 = 점수 배열 위치
	tay
	lda	ItemScoreTbl,x          ; 레벨별 점수
	sta	SprW
	clc
	adc	Score+2,y               ; 점수 배열
	sta	Score+2,y               ; 점수 100 자리
	jsr	AddPopup                ; 점수 표시 등록
	jsr	FixScoreCarry           ; 점수 자리올림
	jsr	ShowScore               ; 점수 다시 그리기
	rts

; ----------------------------------------------------------------------
; 콩이 통을 집어 던지는 동작(1, 5, 9번째에 그림을 바꾸고 9번째에 통을 놓는다)
; ----------------------------------------------------------------------
KongThrowAnim:
	inc	KongAnim                ; 콩 동작 단계, 0 = 쉬는 중
	lda	KongAnim
	cmp	#$01
	bne	KongThrow5
	jsr	DrawKongFront           ; 정면 콩
	lda	#$C0
	sta	PtrA
	jsr	DrawKongThrow           ; 통을 집는 콩
	jmp	BarrelLoop

; 5번째: 그림을 바꾼다
KongThrow5:
	cmp	#$05
	bne	KongThrow9
	lda	#$C0
	sta	PtrA
	jsr	DrawKongThrow           ; 통을 집는 콩
	lda	#$00
	sta	PtrA
	jsr	DrawKongThrow           ; 통을 집는 콩
; 이번에는 그림을 바꾸지 않는다
KongThrowWait:
	jmp	BarrelLoop

; 9번째: 정면으로 돌아오고 통을 놓는다
KongThrow9:
	cmp	#$09
	bne	KongThrowWait
	lda	#$00
	sta	PtrA
	sta	KongAnim                ; 콩 동작 끝
	jsr	DrawKongThrow           ; 통을 집는 콩
	jsr	DrawKongFront           ; 정면 콩
	jmp	ReleaseBarrel

; ----------------------------------------------------------------------
; 정면 콩 그림을 그린다(스테이지 0)
; ----------------------------------------------------------------------
DrawKongFront:
	ldx	#$03
	lda	Ofs192Lo,x              ; 위상별 그림 오프셋
	clc
	adc	#<Spr_KongFront         ; 그림: 정면 콩
	sta	PtrA
	lda	Ofs192Hi,x              ; 오프셋 상위 바이트
	adc	#>Spr_KongFront
	sta	PtrA+1
; 스테이지 0 의 콩 자리(열 $17, 줄 6)에 그린다
DrawKongAt:
	lda	#$06
	sta	SprW                    ; 너비 6바이트
	lda	#$20
	sta	SprH                    ; 높이 32줄
	lda	#$17
	sta	DrawCol                 ; 열 23
	lda	#$06
	sta	DrawRow                 ; 줄 6
	jsr	DrawSprite              ; XOR 로 그린다(이미 있으면 지워진다)
	rts

; ----------------------------------------------------------------------
; 던지는 콩 그림. PtrA 에 그림 오프셋($00 또는 $C0)을 넣고 부른다
; ----------------------------------------------------------------------
DrawKongThrow:
	lda	#<Ovl_KongThrow         ; 그림: 통을 집는 콩
	clc
	adc	PtrA
	sta	PtrA
	lda	#>Ovl_KongThrow
	adc	#$00
	sta	PtrA+1
	jmp	DrawKongAt

; ----------------------------------------------------------------------
; 난수로 가끔 가슴을 치기 시작한다(스테이지 1, 2)
; ----------------------------------------------------------------------
KongBeatMaybe:
	lda	KongAnim                ; 콩 동작 단계, 0 = 쉬는 중
	bne	KongBeat
	lda	FrameCnt                ; 프레임 카운터(난수에도 섞는다)
	clc
	adc	RndSeed                 ; 난수 씨앗(더하기만 하는 간단한 난수)
	sta	RndSeed                 ; 난수 갱신
	and	#$3F
	cmp	#$3F                    ; 1/64 확률
	beq	KongBeat
	rts

; ----------------------------------------------------------------------
; 가슴 치기 동작 1스텝. 1, 12, 23번째에 그림을 바꾼다
; ----------------------------------------------------------------------
KongBeat:
	inc	KongAnim                ; 콩 동작 단계, 0 = 쉬는 중
	lda	KongAnim
	cmp	#$01
	bne	KongBeat12
	jsr	SetKongFront            ; 정면 콩 그림
	lda	PtrA
	sta	PtrOld
	lda	PtrA+1
	sta	PtrOld+1
	lda	#$00
	sta	PtrA
	jsr	SetKongBeat             ; 가슴 치는 콩 그림
	lda	PtrA
	sta	PtrNew
	lda	PtrA+1
	sta	PtrNew+1
	jsr	DrawKongSwap            ; 콩 그림 바꾸기
	inc	UnusedB9
	lda	#$08                    ; "쿵" 소리
	sta	SndDur                  ; 길이
	lda	#$DC
	sta	SndPitch                ; 음높이
	jsr	PlayTone                ; 한 음 내기
	rts

; 12번째: 반대쪽 팔로 가슴을 친다
KongBeat12:
	cmp	#$0C
	bne	KongBeat23
	lda	#$00
	sta	PtrA
	jsr	SetKongBeat             ; 가슴 치는 콩 그림
	lda	PtrA
	sta	PtrOld
	lda	PtrA+1
	sta	PtrOld+1
	lda	#$C0
	sta	PtrA
	jsr	SetKongBeat             ; 가슴 치는 콩 그림
	lda	PtrA
	sta	PtrNew
	lda	PtrA+1
	sta	PtrNew+1
	jsr	DrawKongSwap            ; 콩 그림 바꾸기
	inc	UnusedB9
	lda	#$08
	sta	SndDur                  ; 길이
	lda	#$FA
	sta	SndPitch                ; 음높이
	jsr	PlayTone                ; 한 음 내기
KongBeatRts1:
	rts

; 23번째: 정면 그림으로 돌아가고 동작을 끝낸다
KongBeat23:
	cmp	#$17
	bne	KongBeatRts2
	lda	#$C0
	sta	PtrA
	jsr	SetKongBeat             ; 가슴 치는 콩 그림
	lda	PtrA
	sta	PtrOld
	lda	PtrA+1
	sta	PtrOld+1
	jsr	SetKongFront            ; 정면 콩 그림
	lda	PtrA
	sta	PtrNew
	lda	PtrA+1
	sta	PtrNew+1
	jsr	DrawKongSwap            ; 콩 그림 바꾸기
	lda	#$00
	sta	KongAnim                ; 콩 동작 끝
KongBeatRts2:
	rts

; ----------------------------------------------------------------------
; PtrA = 정면 콩 그림, 위치 = KongStartX/Y
; ----------------------------------------------------------------------
SetKongFront:
	lda	#<Spr_KongFront         ; 그림: 정면 콩
	sta	PtrA
	lda	#>Spr_KongFront
	sta	PtrA+1
; 크기와 위치를 정한다
SetKongPos:
	lda	#$20
	sta	SprH                    ; 높이 32줄
	ldx	Stage                   ; 스테이지 종류: 0 통, 1 리벳, 2 엘리베이터, 3 컨베이어
	lda	KongStartX,x            ; 콩 시작 열(스테이지별)
	sta	DrawCol
	lda	KongStartY,x            ; 콩 시작 줄(스테이지별)
	sta	DrawRow
	rts

; ----------------------------------------------------------------------
; PtrA(0 또는 $C0) -> 가슴 치는 콩 그림 주소
; ----------------------------------------------------------------------
SetKongBeat:
	lda	#<Ovl_KongBeat          ; 그림: 가슴을 치는 콩
	clc
	adc	PtrA
	sta	PtrA
	lda	#>Ovl_KongBeat
	adc	#$00
	sta	PtrA+1
	jmp	SetKongPos

; ----------------------------------------------------------------------
; PtrOld 를 지우고 PtrNew 를 같은 자리에 그린다
; ----------------------------------------------------------------------
DrawKongSwap:
	ldy	DrawRow
	lda	HiresLo,y               ; 이 줄의 화면 주소
	clc
	adc	DrawCol
	sta	PtrA
	lda	HiresHi,y
	sta	PtrA+1
	ldy	#$00
	ldx	#$00
; 한 바이트: 옛 그림을 지우고 새 그림을 그린다
DrawKongSwapByte:
	lda	(PtrOld,x)
	eor	(PtrA),y
	sta	(PtrA),y
	lda	(PtrNew,x)
	eor	(PtrA),y
	sta	(PtrA),y
	inc	PtrOld
	bne	DrawKongSwapInc
	inc	PtrOld+1
; 새 그림 주소의 상위 바이트 올림
DrawKongSwapInc:
	inc	PtrNew
	bne	DrawKongSwapNext
	inc	PtrNew+1
; 다음 바이트, 다음 줄
DrawKongSwapNext:
	iny
	cpy	#$06
	bne	DrawKongSwapByte
	inc	DrawRow
	dec	SprH
	bne	DrawKongSwap
	rts

