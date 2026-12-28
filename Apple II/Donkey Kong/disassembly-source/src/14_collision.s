; ==========================================================================
; 충돌 판정
; ==========================================================================
; 충돌 판정은 적의 위치와 마리오의 위치를 비교하는 네모 판정이다.
; 세로 범위는 SprW(위)와 TileColor(아래)에 임시로 담고, 가로는 적이 차지하는 열 가운데
; 하나가 마리오의 열과 같은지 본다. 적의 종류마다 거의 같은 루틴이 하나씩 있다.
; 망치를 들었을 때는 CollideHammer 쪽 루틴을 쓴다.

; ----------------------------------------------------------------------
; 보통 상태의 충돌 판정. 하나라도 닿으면 스택을 정리하고 MarioDies 로 간다
; ----------------------------------------------------------------------
CheckCollisions:
	lda	HasHammer               ; 망치를 들었으면 1. 불덩이 루틴도 그림 색 선택에 쓴다
	beq	CollideNormal
	jmp	CollideHammer

; 무적이면 판정을 건너뛴다
CollideNormal:
	lda	Invincible              ; 무적 치트(2 키)
	beq	CollideInit
	rts

; 스테이지별로 확인할 적이 다르다
CollideInit:
	lda	#$00
	sta	HitCount                ; 충돌 수 초기화
	lda	Stage                   ; 스테이지 종류: 0 통, 1 리벳, 2 엘리베이터, 3 컨베이어
	bne	CollideStage3           ; 통 스테이지가 아니면
	jsr	HitBarrels
	jsr	HitWildBarrel
	jmp	CollideFires

; 컨베이어: 파이
CollideStage3:
	cmp	#$03                    ; 컨베이어 스테이지인가
	bne	CollideStage2
	jsr	HitPies
; 스테이지 0, 3: 불
CollideFires:
	jsr	HitFires
	jmp	CollideCommon

; 엘리베이터: 스프링과 기계
CollideStage2:
	cmp	#$02
	bne	CollideStage1
	jsr	HitSprings
	jsr	HitLiftMotor
; 스테이지 1, 2: 불덩이
CollideStage1:
	jsr	HitFb
; 모든 스테이지: 콩, 기름통 불
CollideCommon:
	jsr	HitKong
	jsr	HitOilFire
	lda	HitCount
	beq	CollideRts
	pla                         ; 부른 쪽으로 돌아가지 않는다
	pla
	jmp	MarioDies               ; 죽음 처리로

CollideRts:
	rts

; ----------------------------------------------------------------------
; 통: 마리오와 부딪혔으면 HitCount 를 올린다
; ----------------------------------------------------------------------
HitBarrels:
	ldx	CurPlayer               ; 현재 플레이어 0/1
	lda	Level,x                 ; 현재 플레이어의 레벨
	tax
	lda	BarrelMax,x             ; 레벨별 최대 통 수
	sta	BarrelIdx               ; 처리 중인 통 번호
	jsr	SetHitBoxA              ; 판정 범위 준비
; 빈 자리가 아닌 것만 하나씩 확인한다
HitBarrelLoop:
	ldx	Temp56                  ; 확인 중인 번호
	cpx	BarrelIdx
	beq	HitBarrelRts
	lda	BarrelX,x               ; 통 X, $FF = 빈 자리, $FE = 특수 통이 예약한 자리
	cmp	#$FF                    ; 빈 자리인가
	bne	HitBarrelY
; 다음 통
HitBarrelNext:
	inc	Temp56
	jmp	HitBarrelLoop

HitBarrelRts:
	rts

; 줄 범위(SprW 이상, TileColor 미만) 안에 있는가
HitBarrelY:
	lda	BarrelY,x               ; 통 Y
	cmp	SprW                    ; 범위 위쪽 끝과 비교
	bcc	HitBarrelNext
	cmp	TileColor               ; 범위 아래쪽 끝과 비교
	bcs	HitBarrelNext
	lda	BarrelX,x
	sta	SaveX
	ldy	#$03                    ; 3열을 차례로 비교한다
; 그림이 차지하는 열 가운데 마리오의 가운데 열과 겹치는 것이 있는가
HitBarrelX:
	lda	SaveX
	cmp	DrawCol                 ; 같은 열인가
	beq	HitBarrelYes
	inc	SaveX                   ; 다음 열
	dey
	bne	HitBarrelX
	jmp	HitBarrelNext

; 부딪혔다
HitBarrelYes:
	inc	HitCount                ; 하나 찾았다
	rts

; ----------------------------------------------------------------------
; 세로 판정 범위를 SprW(위)~TileColor(아래)에 만든다. 점프 중에는 범위가 좁아진다
; ----------------------------------------------------------------------
SetHitBoxA:
	lda	#$00
	sta	Temp56
	lda	MarioX                  ; 마리오 현재 X
	sta	DrawCol
	inc	DrawCol
	ldx	Jumping                 ; 점프 중이면 1
	lda	MarioY                  ; 마리오 현재 Y (화면 줄, 그림 위쪽)
	sec
	sbc	HitTopA,x               ; 충돌 범위 위쪽 여유: 평상시, 점프 중
	bcs	SetHitBoxA2
	lda	#$00
; 위쪽 범위 저장, 아래쪽 범위 = MarioY + 12
SetHitBoxA2:
	sta	SprW
	lda	MarioY
	clc
	adc	#$0C
	sta	TileColor
	rts

; ----------------------------------------------------------------------
; SetHitBoxA 와 같지만 불, 스프링, 불덩이용(위쪽 여유가 다르다)
; ----------------------------------------------------------------------
SetHitBoxB:
	lda	#$00
	sta	Temp56
	lda	MarioX                  ; 마리오 현재 X
	sta	DrawCol
	inc	DrawCol
	ldx	Jumping                 ; 점프 중이면 1
	lda	MarioY                  ; 마리오 현재 Y (화면 줄, 그림 위쪽)
	sec
	sbc	HitTopB,x               ; 앞의 2개만 사용
	bcs	SetHitBoxB2
	lda	#$00
; 위쪽 범위 저장, 아래쪽 범위 = MarioY + 12
SetHitBoxB2:
	sta	SprW
	lda	MarioY
	clc
	adc	#$0C
	sta	TileColor
	rts

; ----------------------------------------------------------------------
; 파이: 마리오와 부딪혔으면 HitCount 를 올린다
; ----------------------------------------------------------------------
HitPies:
	jsr	SetHitBoxA              ; 판정 범위 준비
; 빈 자리가 아닌 것만 하나씩 확인한다
HitPieLoop:
	ldx	Temp56                  ; 확인 중인 번호
	cpx	#$05
	beq	HitPieRts
	lda	PieX,x                  ; 파이 X, $FF = 빈 자리
	cmp	#$FF                    ; 빈 자리인가
	bne	HitPieY
; 다음 파이
HitPieNext:
	inc	Temp56
	jmp	HitPieLoop

HitPieRts:
	rts

; 줄 범위(SprW 이상, TileColor 미만) 안에 있는가
HitPieY:
	lda	PieY,x                  ; 파이 Y
	cmp	SprW                    ; 범위 위쪽 끝과 비교
	bcc	HitPieNext
	cmp	TileColor               ; 범위 아래쪽 끝과 비교
	bcs	HitPieNext
	lda	PieX,x
	sta	SaveX
	ldy	#$04                    ; 4열을 차례로 비교한다
; 그림이 차지하는 열 가운데 마리오의 가운데 열과 겹치는 것이 있는가
HitPieX:
	lda	SaveX
	cmp	DrawCol                 ; 같은 열인가
	beq	HitPieYes
	inc	SaveX                   ; 다음 열
	dey
	bne	HitPieX
	jmp	HitPieNext

; 부딪혔다
HitPieYes:
	inc	HitCount                ; 하나 찾았다
	rts

; ----------------------------------------------------------------------
; 불: 마리오와 부딪혔으면 HitCount 를 올린다
; ----------------------------------------------------------------------
HitFires:
	jsr	SetHitBoxB              ; 판정 범위 준비
	lda	#$02
	sta	FireIdx                 ; 처리 중인 불 번호
	lda	Stage                   ; 스테이지 종류: 0 통, 1 리벳, 2 엘리베이터, 3 컨베이어
	beq	HitFireLoop             ; 통 스테이지면
	ldx	CurPlayer               ; 현재 플레이어 0/1
	lda	Level,x                 ; 현재 플레이어의 레벨
	tax
	lda	FireMax,x               ; 레벨별 최대 불 수(스테이지 3)
	sta	FireIdx
; 빈 자리가 아닌 것만 하나씩 확인한다
HitFireLoop:
	ldx	Temp56                  ; 확인 중인 번호
	cpx	FireIdx
	beq	HitFireRts
	lda	FireX,x                 ; 불 X, $FF = 빈 자리
	cmp	#$FF                    ; 빈 자리인가
	bne	HitFireY
; 다음 불
HitFireNext:
	inc	Temp56
	jmp	HitFireLoop

HitFireRts:
	rts

; 줄 범위(SprW 이상, TileColor 미만) 안에 있는가
HitFireY:
	lda	FireY,x                 ; 불 Y
	cmp	SprW                    ; 범위 위쪽 끝과 비교
	bcc	HitFireNext
	cmp	TileColor               ; 범위 아래쪽 끝과 비교
	bcs	HitFireNext
	lda	FireX,x
	sta	SaveX
	ldy	#$03                    ; 3열을 차례로 비교한다
; 그림이 차지하는 열 가운데 마리오의 가운데 열과 겹치는 것이 있는가
HitFireX:
	lda	SaveX
	cmp	DrawCol                 ; 같은 열인가
	beq	HitFireYes
	inc	SaveX                   ; 다음 열
	dey
	bne	HitFireX
	jmp	HitFireNext

; 부딪혔다
HitFireYes:
	inc	HitCount                ; 하나 찾았다
	rts

; ----------------------------------------------------------------------
; 스프링: 마리오와 부딪혔으면 HitCount 를 올린다
; ----------------------------------------------------------------------
HitSprings:
	jsr	SetHitBoxB              ; 판정 범위 준비
; 빈 자리가 아닌 것만 하나씩 확인한다
HitSpringLoop:
	ldx	Temp56                  ; 확인 중인 번호
	cpx	#$03
	beq	HitSpringRts
	lda	SpringX,x               ; 스프링 X, $FF = 빈 자리
	cmp	#$FF                    ; 빈 자리인가
	bne	HitSpringY
; 다음 스프링
HitSpringNext:
	inc	Temp56
	jmp	HitSpringLoop

HitSpringRts:
	rts

; 줄 범위(SprW 이상, TileColor 미만) 안에 있는가
HitSpringY:
	lda	SpringY,x               ; 스프링 Y
	cmp	SprW                    ; 범위 위쪽 끝과 비교
	bcc	HitSpringNext
	cmp	TileColor               ; 범위 아래쪽 끝과 비교
	bcs	HitSpringNext
	lda	SpringX,x
	sta	SaveX
	ldy	#$03                    ; 3열을 차례로 비교한다
; 그림이 차지하는 열 가운데 마리오의 가운데 열과 겹치는 것이 있는가
HitSpringX:
	lda	SaveX
	cmp	DrawCol                 ; 같은 열인가
	beq	HitSpringYes
	inc	SaveX                   ; 다음 열
	dey
	bne	HitSpringX
	jmp	HitSpringNext

; 부딪혔다
HitSpringYes:
	inc	HitCount                ; 하나 찾았다
	rts

; ----------------------------------------------------------------------
; 불덩이: 마리오와 부딪혔으면 HitCount 를 올린다
; ----------------------------------------------------------------------
HitFb:
	ldx	Stage                   ; 스테이지 종류: 0 통, 1 리벳, 2 엘리베이터, 3 컨베이어
	lda	FbMax,x                 ; 스테이지별 최대 불덩이 수
	sta	FbIdx                   ; 처리 중인 불덩이 번호
	jsr	SetHitBoxB              ; 판정 범위 준비
; 빈 자리가 아닌 것만 하나씩 확인한다
HitFbLoop:
	ldx	Temp56                  ; 확인 중인 번호
	cpx	FbIdx
	beq	HitFbRts
	lda	FbX,x                   ; 불덩이 X, $FF = 빈 자리
	cmp	#$FF                    ; 빈 자리인가
	bne	HitFbY
; 다음 불덩이
HitFbNext:
	inc	Temp56
	jmp	HitFbLoop

HitFbRts:
	rts

; 줄 범위(SprW 이상, TileColor 미만) 안에 있는가
HitFbY:
	lda	FbY,x                   ; 불덩이 Y
	cmp	SprW                    ; 범위 위쪽 끝과 비교
	bcc	HitFbNext
	cmp	TileColor               ; 범위 아래쪽 끝과 비교
	bcs	HitFbNext
	lda	FbX,x
	sta	SaveX
	ldy	#$03                    ; 3열을 차례로 비교한다
; 그림이 차지하는 열 가운데 마리오의 가운데 열과 겹치는 것이 있는가
HitFbX:
	lda	SaveX
	cmp	DrawCol                 ; 같은 열인가
	beq	HitFbYes
	inc	SaveX                   ; 다음 열
	dey
	bne	HitFbX
	jmp	HitFbNext

; 부딪혔다
HitFbYes:
	inc	HitCount                ; 하나 찾았다
	rts

; ----------------------------------------------------------------------
; 특수 통과 부딪혔는지 확인한다
; ----------------------------------------------------------------------
HitWildBarrel:
	jsr	SetHitBoxA              ; 판정 범위 준비
	ldx	Temp56                  ; 확인 중인 번호
	cpx	WildCount               ; 특수 통이 있으면 1
	beq	HitWildRts2
	lda	WildX                   ; 특수 통 X
	cmp	#$FF
	bne	HitWildY
HitWildRts:
	rts

HitWildRts2:
	rts

; 줄 범위(SprW 이상, TileColor 미만) 안에 있는가
HitWildY:
	lda	WildY                   ; 특수 통 Y
	cmp	SprW                    ; 범위 위쪽 끝과 비교
	bcc	HitWildRts
	cmp	TileColor               ; 범위 아래쪽 끝과 비교
	bcs	HitWildRts
	lda	WildX
	sta	SaveX
	ldy	#$03                    ; 3열을 차례로 비교한다
; 그림이 차지하는 열 가운데 마리오의 가운데 열과 겹치는 것이 있는가
HitWildX:
	lda	SaveX
	cmp	DrawCol                 ; 같은 열인가
	beq	HitWildYes
	inc	SaveX                   ; 다음 열
	dey
	bne	HitWildX
	jmp	HitWildRts

; 부딪혔다
HitWildYes:
	inc	HitCount                ; 하나 찾았다
	rts

; ----------------------------------------------------------------------
; 콩은 크므로 위쪽 범위를 27줄로 잡는다
; ----------------------------------------------------------------------
HitKong:
	jsr	SetHitBoxA              ; 판정 범위 준비
	lda	MarioY                  ; 마리오 현재 Y (화면 줄, 그림 위쪽)
	sec
	sbc	#$1B
	bcs	HitKongTop
	lda	#$00
; 위쪽 범위 저장
HitKongTop:
	sta	SprW
	jmp	HitKongY

HitKongRts:
	rts

; 줄 범위(SprW 이상, TileColor 미만) 안에 있는가
HitKongY:
	lda	KongY                   ; 콩 Y
	cmp	SprW                    ; 범위 위쪽 끝과 비교
	bcc	HitKongRts
	cmp	TileColor               ; 범위 아래쪽 끝과 비교
	bcs	HitKongRts
	lda	KongX                   ; 콩 X
	sta	SaveX
	ldy	#$06                    ; 6열을 차례로 비교한다
; 그림이 차지하는 열 가운데 마리오의 가운데 열과 겹치는 것이 있는가
HitKongX:
	lda	SaveX
	cmp	DrawCol                 ; 같은 열인가
	beq	HitKongYes
	inc	SaveX                   ; 다음 열
	dey
	bne	HitKongX
	rts

; 부딪혔다
HitKongYes:
	inc	HitCount                ; 하나 찾았다
	rts

; ----------------------------------------------------------------------
; 엘리베이터 위아래 끝의 기계에 끼면 죽는다
; ----------------------------------------------------------------------
HitLiftMotor:
	jsr	SetHitBoxA              ; 판정 범위 준비
	lda	SprW
	clc
	adc	#$05
	sta	SprW
	lda	TileColor
	clc
	adc	#$03
	sta	TileColor
; 기계 4개를 확인한다
HitMotorLoop:
	ldx	Temp56                  ; 확인 중인 번호
	cpx	#$04
	beq	HitMotorRts
	jmp	HitMotorY

; 다음 기계
HitMotorNext:
	inc	Temp56
	jmp	HitMotorLoop

HitMotorRts:
	rts

; 줄 범위(SprW 이상, TileColor 미만) 안에 있는가
HitMotorY:
	lda	LiftMotorY,x            ; 엘리베이터 기계 4개의 줄
	cmp	SprW                    ; 범위 위쪽 끝과 비교
	bcc	HitMotorNext
	cmp	TileColor               ; 범위 아래쪽 끝과 비교
	bcs	HitMotorNext
	lda	LiftMotorX,x            ; 엘리베이터 기계 4개의 열
	sta	SaveX
	ldy	#$03                    ; 3열을 차례로 비교한다
; 그림이 차지하는 열 가운데 마리오의 가운데 열과 겹치는 것이 있는가
HitMotorX:
	lda	SaveX
	cmp	DrawCol                 ; 같은 열인가
	beq	HitMotorYes
	inc	SaveX                   ; 다음 열
	dey
	bne	HitMotorX
	jmp	HitMotorNext

; 부딪혔다
HitMotorYes:
	inc	HitCount                ; 하나 찾았다
	rts

; ----------------------------------------------------------------------
; 기름통 불과 열이 같은가
; ----------------------------------------------------------------------
HitOilFire:
	ldx	Stage                   ; 스테이지 종류: 0 통, 1 리벳, 2 엘리베이터, 3 컨베이어
	lda	OilFireX,x              ; 기름통 불 위치, $FF = 없음
	cmp	#$FF
	beq	HitOilX2
	cmp	MarioX                  ; 마리오 현재 X
	bne	HitOilX2
; 줄 범위를 확인한다
HitOilY:
	lda	OilFireY,x              ; 기름통 불의 줄, $FF = 없음
	sec
	sbc	#$0F                    ; 불 위로 조금 겹쳐야 닿은 것으로 본다
	cmp	MarioY                  ; 마리오 현재 Y (화면 줄, 그림 위쪽)
	bcs	HitOilRts
	clc
	adc	#$16
	cmp	MarioY
	bcc	HitOilRts
	inc	HitCount                ; 충돌 수, 뛰어넘은 수
	rts

; 한 칸 왼쪽도 확인한다
HitOilX2:
	sec
	sbc	#$01
	cmp	MarioX
	beq	HitOilY
HitOilRts:
	rts

; ----------------------------------------------------------------------
; 망치를 든 상태의 충돌 판정. 망치가 향한 쪽은 적을 부수고 반대쪽은 죽는다
; ----------------------------------------------------------------------
CollideHammer:
	lda	#$00
	sta	HitCount                ; 충돌 수 초기화
	sta	SmashBonus              ; 0 이 아니면 부순 점수를 난수로 정한다
	lda	Stage                   ; 스테이지 종류: 0 통, 1 리벳, 2 엘리베이터, 3 컨베이어
	bne	HammerStage3            ; 통 스테이지가 아니면
	jsr	HammerBarrels
	lda	MarioY                  ; 마리오 현재 Y (화면 줄, 그림 위쪽)
	clc
	adc	#$04
	sta	MarioY
	jsr	HitWildBarrel
	lda	MarioY
	sec
	sbc	#$04
	sta	MarioY
	jmp	HammerFires

; 컨베이어: 파이
HammerStage3:
	cmp	#$03
	bne	HammerFb
	jsr	HammerPies
; 스테이지 0, 3: 불
HammerFires:
	jsr	HammerSmashFires
	jmp	HammerDone

; 스테이지 1, 2: 불덩이
HammerFb:
	jsr	HammerSmashFb
; 등 쪽에서 닿았으면 죽는다
HammerDone:
	lda	HitCount
	beq	HammerRts
	pla                         ; 부른 쪽으로 돌아가지 않도록 복귀 주소를 버린다
	pla
	jmp	MarioDies               ; 죽음 처리로

HammerRts:
	rts

; ----------------------------------------------------------------------
; 망치 판정 범위. 망치를 들었을 때(위)와 내렸을 때(아래)가 다르다
; ----------------------------------------------------------------------
SetHammerBoxA:
	lda	#$00
	sta	Temp59
	lda	MarioX                  ; 마리오 현재 X
	sta	DrawCol
	inc	DrawCol
	ldx	#$00
	lda	HammerSwing             ; 망치 휘두르기 0~9
	cmp	#$05
	bcc	SetHammerBoxA1
	inx
; 망치 자세에 맞는 위쪽 여유
SetHammerBoxA1:
	lda	MarioY                  ; 마리오 현재 Y (화면 줄, 그림 위쪽)
	sec
	sbc	HammerTopA,x            ; 망치 판정 위쪽 여유(든 자세, 내린 자세)
	bcs	SetHammerBoxA2
	lda	#$00
; 위쪽 범위 저장
SetHammerBoxA2:
	sta	SprW
	lda	MarioY
	sta	TileColor
	inc	TileColor
	lda	MarioY
	clc
	adc	#$14
	sta	Temp56
	rts

; ----------------------------------------------------------------------
; 망치 판정 범위(불, 불덩이용)
; ----------------------------------------------------------------------
SetHammerBoxB:
	lda	#$00
	sta	Temp59
	lda	MarioX                  ; 마리오 현재 X
	sta	DrawCol
	inc	DrawCol
	ldx	#$00
	lda	HammerSwing             ; 망치 휘두르기 0~9
	cmp	#$05
	bcc	SetHammerBoxB1
	inx
; 망치 자세에 맞는 위쪽 여유
SetHammerBoxB1:
	lda	MarioY                  ; 마리오 현재 Y (화면 줄, 그림 위쪽)
	sec
	sbc	HammerTopB,x            ; 망치 판정 위쪽 여유(불, 불덩이용)
	bcs	SetHammerBoxB2
	lda	#$00
; 위쪽 범위 저장
SetHammerBoxB2:
	sta	SprW
	lda	MarioY
	sec
	sbc	#$06
	bcs	SetHammerBoxB3
	lda	#$00
; 이 줄보다 위에 있는 적은 등 쪽이어도 부순다
SetHammerBoxB3:
	sta	TileColor
	lda	MarioY
	clc
	adc	#$14
	sta	Temp56
	rts

; ----------------------------------------------------------------------
; 통: 망치로 부수거나 등 쪽에서 당하는지 확인한다
; ----------------------------------------------------------------------
HammerBarrels:
	ldx	CurPlayer               ; 현재 플레이어 0/1
	lda	Level,x                 ; 현재 플레이어의 레벨
	tax
	lda	BarrelMax,x             ; 레벨별 최대 통 수
	sta	BarrelIdx               ; 처리 중인 통 번호
	jsr	SetHammerBoxA           ; 망치 판정 범위 준비
; 빈 자리가 아닌 것만 하나씩 확인한다
HamBarrelLoop:
	ldx	Temp59                  ; 확인 중인 번호
	cpx	BarrelIdx
	beq	HamBarrelRts
	lda	BarrelX,x               ; 통 X, $FF = 빈 자리, $FE = 특수 통이 예약한 자리
	cmp	#$FF                    ; 빈 자리인가
	bne	HamBarrelY
; 다음 통
HamBarrelNext:
	inc	Temp59
	jmp	HamBarrelLoop

HamBarrelRts:
	rts

; 망치 판정 줄 범위 안에 있는가
HamBarrelY:
	lda	BarrelY,x               ; 통 Y
	cmp	SprW                    ; 범위 위쪽 끝과 비교
	bcc	HamBarrelNext
	cmp	Temp56                  ; 범위 아래쪽 끝과 비교
	bcs	HamBarrelNext
	lda	BarrelX,x
	sta	SaveX
	ldy	#$03                    ; 3열을 차례로 비교한다
; 마리오 왼쪽 부분(열 +1)과 겹치는가
HamBarrelXL:
	lda	SaveX
	cmp	DrawCol                 ; 같은 열인가
	beq	HamBarrelLeft
	inc	SaveX                   ; 다음 열
	dey
	bne	HamBarrelXL
	jmp	HamBarrelR

; 왼쪽을 보고 있으면 부순다. 등 쪽이고 높이가 낮으면 마리오가 당한다
HamBarrelLeft:
	lda	MarioFacing             ; 방향: 0 왼쪽, 1 오른쪽
	beq	SmashBarrel
	lda	BarrelY,x
	cmp	TileColor               ; 높은 곳에 있는 적은 등 쪽이어도 부순다
	bcc	SmashBarrel
	inc	HitCount                ; 하나 찾았다
	rts

; 이번에는 오른쪽 부분(열 +2)을 본다
HamBarrelR:
	lda	BarrelX,x
	sta	SaveX
	inc	DrawCol                 ; 한 열 오른쪽
	ldy	#$03                    ; 3열을 차례로 비교한다
; 오른쪽 부분과 겹치는가
HamBarrelXR:
	lda	SaveX
	cmp	DrawCol                 ; 같은 열인가
	beq	HamBarrelRight
	inc	SaveX                   ; 다음 열
	dey
	bne	HamBarrelXR
	jmp	HamBarrelNext

; 오른쪽을 보고 있으면 부순다. 등 쪽이고 높이가 낮으면 마리오가 당한다
HamBarrelRight:
	lda	MarioFacing
	cmp	#$01
	beq	SmashBarrel
	lda	BarrelY,x
	cmp	TileColor               ; 높은 곳에 있는 적은 등 쪽이어도 부순다
	bcc	SmashBarrel
	inc	HitCount                ; 하나 찾았다
	rts

; 통을 부순다. 통의 위상이 어중간하면 난수 점수
SmashBarrel:
	lda	BarrelY,x
	sta	DrawRow
	lda	BarrelX,x
	sta	DrawCol
	and	#$01
	bne	SmashBarrelOdd
	lda	BarrelShift,x           ; 통 위상 0~6
	cmp	#$04
	bcc	SmashBarrelErase
	inc	SmashBonus              ; 0 이 아니면 부순 점수를 난수로 정한다
	jmp	SmashBarrelErase

; 홀수 열에서는 조건이 반대다
SmashBarrelOdd:
	lda	BarrelShift,x
	cmp	#$04
	bcs	SmashBarrelErase
	inc	SmashBonus
; 통을 지운다
SmashBarrelErase:
	lda	#$08
	sta	SprH                    ; 높이 8줄
	lda	#$03
	sta	SprW                    ; 너비 3바이트
	lda	BarrelShift,x           ; 통 위상 0~6
	tax
	lda	Ofs24,x                 ; 위상별 그림 오프셋
	clc
	adc	#<Ovl_Barrel            ; 그림: 통
	sta	PtrA
	lda	#$00
	adc	#>Ovl_Barrel
	sta	PtrA+1
	jsr	DrawSprite              ; XOR 로 그린다(이미 있으면 지워진다)
	ldx	Temp59
	lda	BarrelY,x               ; 통 Y
	sec
	sbc	#$02
	sta	SaveX                   ; 부서지는 그림의 줄
	lda	BarrelX,x               ; 통 X, $FF = 빈 자리, $FE = 특수 통이 예약한 자리
	sta	TmpA9                   ; 부서지는 그림의 열
	lda	#$FF
	sta	BarrelX,x               ; 자리를 비운다
	sta	BarrelShift,x
	dec	BarrelCount             ; 화면에 있는 통 수
	jsr	SmashAnim               ; 부서지는 연출과 점수
	rts

; ----------------------------------------------------------------------
; 파이: 망치로 부수거나 등 쪽에서 당하는지 확인한다
; ----------------------------------------------------------------------
HammerPies:
	jsr	SetHammerBoxA           ; 망치 판정 범위 준비
; 빈 자리가 아닌 것만 하나씩 확인한다
HamPieLoop:
	ldx	Temp59                  ; 확인 중인 번호
	cpx	#$05
	beq	HamPieRts
	lda	PieX,x                  ; 파이 X, $FF = 빈 자리
	cmp	#$FF                    ; 빈 자리인가
	bne	HamPieY
; 다음 파이
HamPieNext:
	inc	Temp59
	jmp	HamPieLoop

HamPieRts:
	rts

; 망치 판정 줄 범위 안에 있는가
HamPieY:
	lda	PieY,x                  ; 파이 Y
	cmp	SprW                    ; 범위 위쪽 끝과 비교
	bcc	HamPieNext
	cmp	Temp56                  ; 범위 아래쪽 끝과 비교
	bcs	HamPieNext
	lda	PieX,x
	sta	SaveX
	ldy	#$04                    ; 4열을 차례로 비교한다
; 마리오 왼쪽 부분(열 +1)과 겹치는가
HamPieXL:
	lda	SaveX
	cmp	DrawCol                 ; 같은 열인가
	beq	HamPieLeft
	inc	SaveX                   ; 다음 열
	dey
	bne	HamPieXL
	jmp	HamPieR

; 왼쪽을 보고 있으면 부순다. 등 쪽이고 높이가 낮으면 마리오가 당한다
HamPieLeft:
	lda	MarioFacing             ; 방향: 0 왼쪽, 1 오른쪽
	beq	SmashPie
	lda	PieY,x
	cmp	TileColor               ; 높은 곳에 있는 적은 등 쪽이어도 부순다
	bcc	SmashPie
	inc	HitCount                ; 하나 찾았다
	rts

; 이번에는 오른쪽 부분(열 +2)을 본다
HamPieR:
	lda	PieX,x
	sta	SaveX
	inc	DrawCol                 ; 한 열 오른쪽
	ldy	#$04                    ; 4열을 차례로 비교한다
; 오른쪽 부분과 겹치는가
HamPieXR:
	lda	SaveX
	cmp	DrawCol                 ; 같은 열인가
	beq	HamPieRight
	inc	SaveX                   ; 다음 열
	dey
	bne	HamPieXR
	jmp	HamPieNext

; 오른쪽을 보고 있으면 부순다. 등 쪽이고 높이가 낮으면 마리오가 당한다
HamPieRight:
	lda	MarioFacing
	cmp	#$01
	beq	SmashPie
	lda	PieY,x
	cmp	TileColor               ; 높은 곳에 있는 적은 등 쪽이어도 부순다
	bcc	SmashPie
	inc	HitCount                ; 하나 찾았다
	rts

; 파이를 부순다. 점수는 항상 난수
SmashPie:
	lda	PieY,x
	sta	DrawRow
	lda	PieX,x
	sta	DrawCol
	lda	#$08
	sta	SprH                    ; 높이 8줄
	lda	#$04
	sta	SprW                    ; 너비 4바이트
	lda	PieShift,x              ; 파이 위상
	tax
	lda	Ofs32,x                 ; 위상별 그림 오프셋
	sta	PtrA
	lda	#>Ovl_Pie
	sta	PtrA+1
	jsr	DrawSprite              ; XOR 로 그린다(이미 있으면 지워진다)
	ldx	Temp59
	lda	PieY,x
	sec
	sbc	#$02
	sta	SaveX                   ; 부서지는 그림의 줄
	lda	PieX,x                  ; 파이 X, $FF = 빈 자리
	sta	TmpA9                   ; 부서지는 그림의 열
	lda	#$FF
	sta	PieX,x                  ; 자리를 비운다
	sta	PieShift,x              ; 파이 위상
	dec	PieCount                ; 화면에 있는 파이 수
	inc	SmashBonus              ; 0 이 아니면 부순 점수를 난수로 정한다
	jsr	SmashAnim               ; 부서지는 연출과 점수
	rts

; ----------------------------------------------------------------------
; 불: 망치로 부수거나 등 쪽에서 당하는지 확인한다
; ----------------------------------------------------------------------
HammerSmashFires:
	jsr	SetHammerBoxB           ; 망치 판정 범위 준비
	lda	#$02
	sta	FireIdx                 ; 처리 중인 불 번호
	lda	Stage                   ; 스테이지 종류: 0 통, 1 리벳, 2 엘리베이터, 3 컨베이어
	beq	HamFireLoop             ; 통 스테이지면
	ldx	CurPlayer               ; 현재 플레이어 0/1
	lda	Level,x                 ; 현재 플레이어의 레벨
	tax
	lda	FireMax,x               ; 레벨별 최대 불 수(스테이지 3)
	sta	FireIdx
; 빈 자리가 아닌 것만 하나씩 확인한다
HamFireLoop:
	ldx	Temp59                  ; 확인 중인 번호
	cpx	FireIdx
	beq	HamFireRts
	lda	FireX,x                 ; 불 X, $FF = 빈 자리
	cmp	#$FF                    ; 빈 자리인가
	bne	HamFireY
; 다음 불
HamFireNext:
	inc	Temp59
	jmp	HamFireLoop

HamFireRts:
	rts

; 망치 판정 줄 범위 안에 있는가
HamFireY:
	lda	FireY,x                 ; 불 Y
	cmp	SprW                    ; 범위 위쪽 끝과 비교
	bcc	HamFireNext
	cmp	Temp56                  ; 범위 아래쪽 끝과 비교
	bcs	HamFireNext
	lda	FireX,x
	sta	SaveX
	ldy	#$03                    ; 3열을 차례로 비교한다
; 마리오 왼쪽 부분(열 +1)과 겹치는가
HamFireXL:
	lda	SaveX
	cmp	DrawCol                 ; 같은 열인가
	beq	HamFireLeft
	inc	SaveX                   ; 다음 열
	dey
	bne	HamFireXL
	jmp	HamFireR

; 왼쪽을 보고 있으면 부순다. 등 쪽이고 높이가 낮으면 마리오가 당한다
HamFireLeft:
	lda	MarioFacing             ; 방향: 0 왼쪽, 1 오른쪽
	beq	SmashFire
	lda	FireY,x
	cmp	TileColor               ; 높은 곳에 있는 적은 등 쪽이어도 부순다
	bcc	SmashFire
	inc	HitCount                ; 하나 찾았다
	rts

; 이번에는 오른쪽 부분(열 +2)을 본다
HamFireR:
	lda	FireX,x
	sta	SaveX
	inc	DrawCol                 ; 한 열 오른쪽
	ldy	#$03                    ; 3열을 차례로 비교한다
; 오른쪽 부분과 겹치는가
HamFireXR:
	lda	SaveX
	cmp	DrawCol                 ; 같은 열인가
	beq	HamFireRight
	inc	SaveX                   ; 다음 열
	dey
	bne	HamFireXR
	jmp	HamFireNext

; 오른쪽을 보고 있으면 부순다. 등 쪽이고 높이가 낮으면 마리오가 당한다
HamFireRight:
	lda	MarioFacing
	cmp	#$01
	beq	SmashFire
	lda	FireY,x
	cmp	TileColor               ; 높은 곳에 있는 적은 등 쪽이어도 부순다
	bcc	SmashFire
	inc	HitCount                ; 하나 찾았다
	rts

; 불을 부순다
SmashFire:
	lda	FireY,x
	sta	DrawRow
	lda	FireX,x
	sta	DrawCol
	lda	#$10
	sta	SprH                    ; 높이 16줄
	lda	#$03
	sta	SprW                    ; 너비 3바이트
	lda	FireBlue,x              ; 불이 파란색으로 그려져 있으면 1
	tay
	lda	FireShift,x             ; 불 위상
	tax
	lda	Ofs48Lo,x               ; 위상별 그림 오프셋
	clc
	adc	FireSprLo,y
	sta	PtrA
	lda	FireSprHi,y
	adc	Ofs48Hi,x               ; 오프셋 상위 바이트
	sta	PtrA+1
	jsr	DrawSprite              ; XOR 로 그린다(이미 있으면 지워진다)
	ldx	Temp59
	lda	FireY,x                 ; 불 Y
	clc
	adc	#$03
	sta	SaveX                   ; 부서지는 그림의 줄
	lda	FireX,x                 ; 불 X, $FF = 빈 자리
	sta	TmpA9                   ; 부서지는 그림의 열
	lda	#$FF
	sta	FireX,x                 ; 자리를 비운다
	sta	FireShift,x             ; 불 위상
	dec	FireCount               ; 불 수
	jsr	SmashAnim               ; 부서지는 연출과 점수
	rts

; ----------------------------------------------------------------------
; 불덩이: 망치로 부수거나 등 쪽에서 당하는지 확인한다
; ----------------------------------------------------------------------
HammerSmashFb:
	jsr	SetHammerBoxB           ; 망치 판정 범위 준비
; 빈 자리가 아닌 것만 하나씩 확인한다
HamFbLoop:
	ldx	Temp59                  ; 확인 중인 번호
	cpx	#$05
	beq	HamFbRts
	lda	FbX,x                   ; 불덩이 X, $FF = 빈 자리
	cmp	#$FF                    ; 빈 자리인가
	bne	HamFbY
; 다음 불덩이
HamFbNext:
	inc	Temp59
	jmp	HamFbLoop

HamFbRts:
	rts

; 망치 판정 줄 범위 안에 있는가
HamFbY:
	lda	FbY,x                   ; 불덩이 Y
	cmp	SprW                    ; 범위 위쪽 끝과 비교
	bcc	HamFbNext
	cmp	Temp56                  ; 범위 아래쪽 끝과 비교
	bcs	HamFbNext
	lda	FbX,x
	sta	SaveX
	ldy	#$03                    ; 3열을 차례로 비교한다
; 마리오 왼쪽 부분(열 +1)과 겹치는가
HamFbXL:
	lda	SaveX
	cmp	DrawCol                 ; 같은 열인가
	beq	HamFbLeft
	inc	SaveX                   ; 다음 열
	dey
	bne	HamFbXL
	jmp	HamFbR

; 왼쪽을 보고 있으면 부순다. 등 쪽이고 높이가 낮으면 마리오가 당한다
HamFbLeft:
	lda	MarioFacing             ; 방향: 0 왼쪽, 1 오른쪽
	beq	SmashFb
	lda	FbY,x
	cmp	TileColor               ; 높은 곳에 있는 적은 등 쪽이어도 부순다
	bcc	SmashFb
	inc	HitCount                ; 하나 찾았다
	rts

; 이번에는 오른쪽 부분(열 +2)을 본다
HamFbR:
	lda	FbX,x
	sta	SaveX
	inc	DrawCol                 ; 한 열 오른쪽
	ldy	#$03                    ; 3열을 차례로 비교한다
; 오른쪽 부분과 겹치는가
HamFbXR:
	lda	SaveX
	cmp	DrawCol                 ; 같은 열인가
	beq	HamFbRight
	inc	SaveX                   ; 다음 열
	dey
	bne	HamFbXR
	jmp	HamFbNext

; 오른쪽을 보고 있으면 부순다. 등 쪽이고 높이가 낮으면 마리오가 당한다
HamFbRight:
	lda	MarioFacing
	cmp	#$01
	beq	SmashFb
	lda	FbY,x
	cmp	TileColor               ; 높은 곳에 있는 적은 등 쪽이어도 부순다
	bcc	SmashFb
	inc	HitCount                ; 하나 찾았다
	rts

; 불덩이를 부순다
SmashFb:
	lda	FbY,x
	sta	DrawRow
	lda	FbX,x
	sta	DrawCol
	lda	#$10
	sta	SprH                    ; 높이 16줄
	lda	#$03
	sta	SprW
	lda	FbShift,x               ; 불덩이 위상
	tax
	lda	Ofs48Lo,x               ; 위상별 그림 오프셋
	clc
	adc	#<Ovl_FireballBlue      ; 그림: 파란 불덩이
	sta	PtrA
	lda	#>Ovl_FireballBlue
	adc	#$00
	sta	PtrA+1
	ldy	Temp59
	lda	FbDir,y                 ; 0 왼쪽, 1 오른쪽
	clc
	adc	PtrA+1
	clc
	adc	FbDir,y                 ; 0 왼쪽, 1 오른쪽
	clc
	adc	Ofs48Hi,x               ; 오프셋 상위 바이트
	sta	PtrA+1
	jsr	DrawSprite              ; XOR 로 그린다(이미 있으면 지워진다)
	ldx	Temp59
	lda	FbY,x                   ; 불덩이 Y
	clc
	adc	#$03
	sta	SaveX                   ; 부서지는 그림의 줄
	lda	FbX,x                   ; 불덩이 X, $FF = 빈 자리
	sta	TmpA9                   ; 부서지는 그림의 열
	lda	#$FF
	sta	FbX,x                   ; 자리를 비운다
	sta	FbShift,x               ; 불덩이 위상
	dec	FbCount                 ; 불덩이 수
	jsr	SmashAnim               ; 부서지는 연출과 점수
	rts

; ----------------------------------------------------------------------
; 부서지는 그림 5장과 소리. 점수는 300, 특수한 경우 난수로 300/500/800
; ----------------------------------------------------------------------
SmashAnim:
	lda	#$00
	sta	TileColor
; 그림을 그리고, 소리를 내고, 지운다
SmashAnimLoop:
	jsr	DrawSmash               ; 부서지는 그림(XOR)
	jsr	DelayLong               ; 대기
	ldx	TileColor
	lda	SmashPitch,x            ; 적을 부술 때 내는 소리 5음
	sta	SndPitch
	lda	#$08
	sta	SndDur                  ; 길이
	jsr	PlayTone                ; 한 음 내기
	jsr	DrawSmash               ; 부서지는 그림(XOR)
	inc	TileColor
	lda	TileColor
	cmp	#$05
	bne	SmashAnimLoop
	lda	SaveX
	sta	DrawRow
	lda	TmpA9
	sta	DrawCol
	lda	MarioFacing             ; 방향: 0 왼쪽, 1 오른쪽
	bne	SmashScoreR
	dec	DrawCol
	jmp	SmashScore

; 오른쪽을 보고 있으면 한 칸 오른쪽에 점수를 띄운다
SmashScoreR:
	inc	DrawCol
; 점수를 정한다
SmashScore:
	lda	#$03
	sta	SprW
	sta	TmpBA
	lda	SmashBonus              ; 0 이 아니면 부순 점수를 난수로 정한다
	beq	SmashPopup
	lda	FrameCnt                ; 프레임 카운터(난수에도 섞는다)
	clc
	adc	RndSeed                 ; 난수 씨앗(더하기만 하는 간단한 난수)
	clc
	adc	SpawnTimer              ; 통, 불덩이, 스프링 생성 간격
	sta	RndSeed                 ; 난수 갱신
	and	#$03
	tax
	lda	SmashScoreTbl,x         ; 부순 점수(백 단위): 300, 300, 500, 800
	sta	SprW
	sta	TmpBA
; 점수를 띄우고 더한다
SmashPopup:
	jsr	AddPopup                ; 점수 표시 등록
	jsr	UpdatePopups            ; 점수 표시
	lda	CurPlayer               ; 현재 플레이어 0/1
	asl	a
	asl	a
	asl	a                       ; 플레이어 번호 x 8 = 점수 배열 위치
	tax
	lda	Score+2,x               ; 점수 배열
	clc
	adc	TmpBA
	sta	Score+2,x               ; 점수 100 자리
	jsr	FixScoreCarry           ; 점수 자리올림
	jsr	ShowScore               ; 점수 다시 그리기
	jsr	DelayLongest            ; 긴 대기
	lda	PopupTimer              ; 점수 표시 남은 시간
	cmp	#$13
	bne	SmashPopup2
	lda	#$01
	sta	PopupTimer
; 두 번째 점수 표시도 곧 끝나게 한다
SmashPopup2:
	lda	PopupTimer+1
	cmp	#$13
	bne	SmashEnd
	lda	#$01
	sta	PopupTimer+1
; 특수 점수 표시를 지운다
SmashEnd:
	lda	#$00
	sta	SmashBonus
	rts

; ----------------------------------------------------------------------
; 부서지는 그림 TileColor 번을 그린다(짝수 열)
; ----------------------------------------------------------------------
DrawSmash:
	lda	TmpA9
	and	#$01
	bne	DrawSmashOdd
	ldx	TileColor
	lda	SmashOfs,x              ; 부서지는 그림 5장(30바이트씩)
	clc
	adc	#<Spr_Smash             ; 그림: 부서지는 그림(짝수 열용)
	sta	PtrA
	lda	#>Spr_Smash
	adc	#$00
	sta	PtrA+1
	jmp	DrawSmashGo

; 홀수 열용 그림
DrawSmashOdd:
	ldx	TileColor
	lda	SmashOfs,x
	clc
	adc	#<Spr_SmashOdd          ; 그림: 부서지는 그림(홀수 열용)
	sta	PtrA
	lda	#>Spr_SmashOdd
	adc	#$00
	sta	PtrA+1
; 그리기
DrawSmashGo:
	lda	#$03
	sta	SprW                    ; 너비 3바이트
	lda	#$0A
	sta	SprH                    ; 높이 10줄
	lda	SaveX
	sta	DrawRow
	lda	TmpA9
	sta	DrawCol
	jsr	DrawSprite              ; XOR 로 그린다(이미 있으면 지워진다)
	rts
