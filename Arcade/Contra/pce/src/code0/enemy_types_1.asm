; CODE0: 아케이드 코드 D601 - DF8D 를 옮긴 것(원본: src/main/enemy_types_1.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 비행체, 상태 1: 구불구불 난다. 창 안에 있을 때만 맞을 수 있다.
flyer_fly:
        ; D601 JSR enemy_anim_step
        jsr enemy_anim_step
        ; D604 LDA <<-$10,X
        tax
        clc
        lda z:rX
        adc #<(-16)
        sta z:rP
        lda z:rX+1
        adc #>(-16)
        sta z:rP+1
        txa
        lda (rP)
        ; D606 ANDA #$BF ; 밖이라고 가정: 맞을 수 없음
        and #$BF
        ; D608 STA <<-$10,X
        tax
        clc
        lda z:rX
        adc #<(-16)
        sta z:rP
        lda z:rX+1
        adc #>(-16)
        sta z:rP+1
        txa
        sta (rP)
        ; D60A LDU #flyer_window ; 두 축 모두 창 0-$F0
        ldx #<(flyer_window)
        stx z:rU
        ldx #>(flyer_window)
        stx z:rU+1
        ; D60D JSR in_window
        jsr in_window
        ; D610 BCC loc_D618 ; 캐리 해제 = 밖
        bcc loc_D618
        ; D612 LDA <<-$10,X
        tax
        clc
        lda z:rX
        adc #<(-16)
        sta z:rP
        lda z:rX+1
        adc #>(-16)
        sta z:rP+1
        txa
        lda (rP)
        ; D614 ORA #$40 ; 안: 맞을 수 있음
        ora #$40
        ; D616 STA <<-$10,X
        tax
        clc
        lda z:rX
        adc #<(-16)
        sta z:rP
        lda z:rX+1
        adc #>(-16)
        sta z:rP+1
        txa
        sta (rP)
loc_D618:
        ; D618 LDA <stage_type
        lda z:stage_type
        ; D61A CMPA #$01
        cmp #$01
        ; D61C BEQ loc_D624 ; 스테이지 종류 1은 x 방향으로 흔들린다
        beq loc_D624
        ; D61E JSR enemy_swing_y_move ; y를 가속하고, 한계에서 뒤집고, 이동
        jsr enemy_swing_y_move
        ; D621 JMP enemy_free_if_outside ; 화면을 벗어나면 기록을 해제
        jmp enemy_free_if_outside
loc_D624:
        ; D624 JSR enemy_swing_x_move ; x를 가속하고, 한계에서 뒤집고, 이동
        jsr enemy_swing_x_move
        ; D627 JMP enemy_free_if_outside
        jmp enemy_free_if_outside

; 아이템, 상태 0: item_init_type1 (스테이지 종류 1) 또는 item_init_other 의 속도, 이어서 변형의 획득 코드.
item_init:
        ; D62F LDU #item_init_type1 ; 스테이지 종류 1: x 속도 -0.5
        ldx #<(item_init_type1)
        stx z:rU
        ldx #>(item_init_type1)
        stx z:rU+1
        ; D632 LDA <stage_type
        lda z:stage_type
        ; D634 CMPA #$01
        cmp #$01
        ; D636 BEQ loc_D63B
        beq loc_D63B
        ; D638 LDU #item_init_other ; 다른 스테이지: x 속도 -1
        ldx #<(item_init_other)
        stx z:rU
        ldx #>(item_init_other)
        stx z:rU+1
loc_D63B:
        ; D63B LDD ,U++
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L594_
        inc z:rU+1
L594_:
        inc z:rU
        bne L595_
        inc z:rU+1
L595_:
        ; D63D STA <<$0D,X ; 접촉 판정 반폭 $1A
        ldy #13
        sta (rX),y
        ; D63F STB <<$0F,X ; 0: 탄이 통과한다
        lda z:rB
        ldy #15
        sta (rX),y
        ; D641 LDD ,U++
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L596_
        inc z:rU+1
L596_:
        inc z:rU
        bne L597_
        inc z:rU+1
L597_:
        ; D643 STD <<-2,X ; x 속도
        tax
        clc
        lda z:rX
        adc #<(-2)
        sta z:rP
        lda z:rX+1
        adc #>(-2)
        sta z:rP+1
        txa
        sta (rP)
        lda z:rB
        ldy #1
        sta (rP),y
        ; D645 LDD ,U++
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L598_
        inc z:rU+1
L598_:
        inc z:rU
        bne L599_
        inc z:rU+1
L599_:
        ; D647 STD ,X ; y 속도 -3: 위로 튀어 오른다
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
        ; D649 LDD ,U++
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L600_
        inc z:rU+1
L600_:
        inc z:rU
        bne L601_
        inc z:rU+1
L601_:
        ; D64B STD <$12,X ; 중력: 프레임마다 $0010
        ldy #18
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; D64E LDA <stage_type
        lda z:stage_type
        ; D650 CMPA #$01
        cmp #$01
        ; D652 BNE loc_D661 ; 다른 스테이지 종류는 항상 오른쪽으로 간다
        bne loc_D661
        ; D654 LDA <<-$0C,X
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        lda (rP)
        ; D656 BMI loc_D661 ; 화면 왼쪽 절반: 계속 오른쪽으로
        bmi loc_D661
        ; D658 LDD <<-2,X
        tax
        clc
        lda z:rX
        adc #<(-2)
        sta z:rP
        lda z:rX+1
        adc #>(-2)
        sta z:rP+1
        txa
        ldy #1
        lda (rP),y
        sta z:rB
        dey
        lda (rP),y
        ; D65A COMA  ; 오른쪽 절반: x 속도의 부호를 바꿔 왼쪽으로
        eor #$FF
        ; D65B COMB
        tax
        lda z:rB
        eor #$FF
        sta z:rB
        sax
        ; D65C ADDD #$0001
        tax
        clc
        lda z:rB
        adc #$01
        sta z:rB
        txa
        adc #$00
        ; D65F STD <<-2,X
        tax
        clc
        lda z:rX
        adc #<(-2)
        sta z:rP
        lda z:rX+1
        adc #>(-2)
        sta z:rP+1
        txa
        sta (rP)
        lda z:rB
        ldy #1
        sta (rP),y
loc_D661:
        ; D661 LDU #item_pickup_codes ; 변형별 획득 코드
        ldx #<(item_pickup_codes)
        stx z:rU
        ldx #>(item_pickup_codes)
        stx z:rU+1
        ; D664 LDB <$16,X ; 변형 0-5. 6이나 7을 만드는 곳은 없다(상자 0-5, 보병 1-4, 비행체의 목록 위치 0 1 2 3 5)
        ldy #22
        lda (rX),y
        sta z:rB
        ; D667 LDA B,U
        ldy z:rB
        lda (rU),y
        ; D669 STA <$17,X ; +$17 = 가져간 플레이어의 +$22 에 쓰는 값(bB:6F73)
        ldy #23
        sta (rX),y
        ; D66C INC <<-$0E,X
        tax
        clc
        lda z:rX
        adc #<(-14)
        sta z:rP
        lda z:rX+1
        adc #>(-14)
        sta z:rP+1
        txa
        tax
        lda (rP)
        inc a
        sta (rP)
        sax

; 입력: B = 변형. 아이템 애니메이션을 (다시) 시작한다. 바닥에서는 매 프레임 불리므로 첫 그림이 그대로 멈춰 있다.
loc_D66E:
        ; D66E LDU #item_tumble_anims ; 변형별 구르는 애니메이션
        ldx #<(item_tumble_anims)
        stx z:rU
        ldx #>(item_tumble_anims)
        stx z:rU+1
        ; D671 LSLB
        asl z:rB
        ; D672 LEAU B,U
        php
        sta z:rT
        lda z:rB
        clx
        tay
        bpl L602_
        dex
L602_:
        clc
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
        lda z:rT
        plp
        ; D674 JSR enemy_anim_start
        jsr enemy_anim_start
        ; D677 JMP enemy_free_if_outside
        jmp enemy_free_if_outside

; 플레이어가 아이템을 건드렸으면 난이도 랭크를 1 올리고(최대 $0F) 기록을 해제한다.
item_taken_check:
        ; D6D1 LDA <<-$10,X
        tax
        clc
        lda z:rX
        adc #<(-16)
        sta z:rP
        lda z:rX+1
        adc #>(-16)
        sta z:rP+1
        txa
        lda (rP)
        ; D6D3 ANDA #$20 ; b5 = 건드림
        and #$20
        ; D6D5 BNE loc_D6D8
        bne loc_D6D8
        ; D6D7 RTS
        rts
loc_D6D8:
        ; D6D8 LDA diff_level ; 난이도 랭크, 탄 지연 표의 인덱스
        lda a:diff_level
        ; D6DB ADDA #$01
        clc
        adc #$01
        ; D6DD CMPA #$0F
        cmp #$0F
        ; D6DF BCS loc_D6E3
        bcc loc_D6E3
        ; D6E1 LDA #$0F ; 최고 랭크
        lda #$0F
loc_D6E3:
        ; D6E3 STA diff_level
        sta a:diff_level
        ; D6E6 JMP enemy_free ; 기록을 비운다
        jmp enemy_free

; 아이템 24, 상태 1: y = $D0 까지 떨어진다.
item24_fall:
        ; D757 LDA <<-$0A,X
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        lda (rP)
        ; D759 CMPA #$D0 ; 방의 바닥
        cmp #$D0
        ; D75B BCS loc_D76D
        bcc loc_D76D
        ; D75D LDU #item_tumble_anims ; 바닥에 있음: 구르는 애니메이션, 더는 진행하지 않는다
        ldx #<(item_tumble_anims)
        stx z:rU
        ldx #>(item_tumble_anims)
        stx z:rU+1
        ; D760 LDB <$16,X
        tax
        ldy #22
        lda (rX),y
        sta z:rB
        sax
        ; D763 LSLB
        asl z:rB
        ; D764 LEAU B,U
        php
        sta z:rT
        lda z:rB
        clx
        tay
        bpl L612_
        dex
L612_:
        clc
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
        lda z:rT
        plp
        ; D766 JSR enemy_anim_start
        jsr enemy_anim_start
        ; D769 INC <<-$0E,X
        tax
        clc
        lda z:rX
        adc #<(-14)
        sta z:rP
        lda z:rX+1
        adc #>(-14)
        sta z:rP+1
        txa
        tax
        lda (rP)
        inc a
        sta (rP)
        sax
        ; D76B BRA item24_wait
        bra item24_wait
loc_D76D:
        ; D76D JSR enemy_anim_step ; 아직 낙하 중
        jsr enemy_anim_step
        ; D770 JSR enemy_accel_y_move ; 중력을 더하고 이동
        jsr enemy_accel_y_move

; 아이템 24, 상태 2(그리고 상태 1의 끝): 획득 검사만.
item24_wait:
        ; D773 STA <saved_a
        sta z:saved_a
        ; D775 LDA #$0B
        lda #$0B
        ; D777 STA IO_BANKSWITCH
        jsr setbank
        ; D77A LDA <saved_a
        lda z:saved_a
        ; D77C JSR item_touch_player ; 플레이어가 아이템을 건드리면 상태 b5를 설정
        jsr item_touch_player
        ; D77F JSR item_taken_check ; 획득됨: 랭크 + 1, 기록 해제
        jsr item_taken_check
        ; D782 JMP enemy_free_if_outside
        jmp enemy_free_if_outside

; 종류 19: x 방향으로 오가는 발판. 상태 b3은 밟고 설 수 있다는 표시다(CF90 에서 검사). 관찰: 윗면이 노란 떠 있는 바위, 스테이지 3에 네 개.
platform_main:
        ; D790 LDU #platform_states
        ldx #<(platform_states)
        stx z:rU
        ldx #>(platform_states)
        stx z:rU+1
        ; D793 JMP [B,U] ; 상태 0 초기화, 1 이동
        ldx z:rB
        jmp (T_D793,x)

; 발판, 상태 0.
platform_init:
        ; D795 LDU #platform_sizes
        ldx #<(platform_sizes)
        stx z:rU
        ldx #>(platform_sizes)
        stx z:rU+1
        ; D798 LDD ,U++
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L613_
        inc z:rU+1
L613_:
        inc z:rU
        bne L614_
        inc z:rU+1
L614_:
        ; D79A STA <<$0D,X ; x 길이의 절반 $20
        ldy #13
        sta (rX),y
        ; D79C STB <<$0F,X ; y 높이의 절반 4
        lda z:rB
        ldy #15
        sta (rX),y
        ; D79E LDA ,U+
        lda (rU)
        inc z:rU
        bne L615_
        inc z:rU+1
L615_:
        ; D7A0 STA <$1A,X ; 4: CF90 이 바닥의 종류로 돌려주는 값
        ldy #26
        sta (rX),y
        ; D7A3 INC <<-$0E,X
        php
        tax
        clc
        lda z:rX
        adc #<(-14)
        sta z:rP
        lda z:rX+1
        adc #>(-14)
        sta z:rP+1
        txa
        tax
        lda (rP)
        inc a
        sta (rP)
        sax
        plp
        ; D7A5 LDU #platform_19_anims ; 정지한 부분 둘, 32 픽셀 간격
        ldx #<(platform_19_anims)
        stx z:rU
        ldx #>(platform_19_anims)
        stx z:rU+1
        ; D7A8 JSR enemy_anim_start
        jsr enemy_anim_start
        ; D7AB LDU #platform_path ; 경로: 프레임마다 +-0.5픽셀, 한 구간에 64 프레임, 이후 128 프레임
        ldx #<(platform_path)
        stx z:rU
        ldx #>(platform_path)
        stx z:rU+1
        ; D7AE JMP motion_script_start
        jmp far_s_motion_script_start

; 종류 16, 2A, 2B: 접촉이 전혀 없는 반복 그림. 애니메이션만 서로 다르다(코드 D0.., D4.., D8..). 관찰: 스테이지 3 첫 다리의 낮은 불꽃 줄, 각각 32 픽셀 구간 하나.
loop16_main:
        ; D7CE LDU #loop16_states
        ldx #<(loop16_states)
        stx z:rU
        ldx #>(loop16_states)
        stx z:rU+1
        ; D7D1 JMP [B,U] ; 상태 0 초기화, 1 창을 기다림, 2 지연, 3 실행
        ldx z:rB
        jmp (T_D7D1,x)

; 종류 2A, 종류 16 참조.
loop2a_main:
        ; D7D3 LDU #loop2a_states
        ldx #<(loop2a_states)
        stx z:rU
        ldx #>(loop2a_states)
        stx z:rU+1
        ; D7D6 JMP [B,U] ; 종류 16 과 같은 상태들
        ldx z:rB
        jmp (T_D7D6,x)

; 종류 2B, 종류 16 참조.
loop2b_main:
        ; D7D8 LDU #loop2b_states
        ldx #<(loop2b_states)
        stx z:rU
        ldx #>(loop2b_states)
        stx z:rU+1
        ; D7DB JMP [B,U] ; 종류 16 과 같은 상태들
        ldx z:rB
        jmp (T_D7DB,x)

; 종류 2B, 상태 0.
loop2b_init:
        ; D7DD LDU #loop2b_anims ; 코드 D8, E4, F0, E4
        ldx #<(loop2b_anims)
        stx z:rU
        ldx #>(loop2b_anims)
        stx z:rU+1
        ; D7E0 BRA loc_D7EA
        bra loc_D7EA

; 종류 2A, 상태 0.
loop2a_init:
        ; D7E2 LDU #loop2a_anims ; 코드 D4, E0, EC, E0
        ldx #<(loop2a_anims)
        stx z:rU
        ldx #>(loop2a_anims)
        stx z:rU+1
        ; D7E5 BRA loc_D7EA
        bra loc_D7EA

; 종류 16, 상태 0. 공통 부분은 D7EA 에서 시작한다.
loop16_init:
        ; D7E7 LDU #loop16_anims ; 코드 D0, DC, E8, DC
        ldx #<(loop16_anims)
        stx z:rU
        ldx #>(loop16_anims)
        stx z:rU+1
loc_D7EA:
        ; D7EA JSR enemy_anim_start
        jsr enemy_anim_start
        ; D7ED LDU #loop_sizes ; 크기 0: 접촉이 전혀 없음
        ldx #<(loop_sizes)
        stx z:rU
        ldx #>(loop_sizes)
        stx z:rU+1
        ; D7F0 LDD ,U++
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L616_
        inc z:rU+1
L616_:
        inc z:rU
        bne L617_
        inc z:rU+1
L617_:
        ; D7F2 STA <<$0D,X
        ldy #13
        sta (rX),y
        ; D7F4 STB <<$0F,X
        lda z:rB
        ldy #15
        sta (rX),y
        ; D7F6 LDA ,U+
        lda (rU)
        inc z:rU
        bne L618_
        inc z:rU+1
L618_:
        ; D7F8 STA <$1A,X ; 내구력 $FF, 절대 줄지 않는다
        ldy #26
        sta (rX),y
        ; D7FB INC <<-$0E,X
        tax
        clc
        lda z:rX
        adc #<(-14)
        sta z:rP
        lda z:rX+1
        adc #>(-14)
        sta z:rP+1
        txa
        tax
        lda (rP)
        inc a
        sta (rP)
        sax
        ; D7FD RTS
        rts

; 상태 3: 애니메이션을 끝없이 돌린다.
loop_run:
        ; D818 JSR enemy_anim_step
        jsr enemy_anim_step
loc_D81B:
        ; D81B JMP enemy_free_if_outside ; 화면을 벗어나면 기록을 해제
        jmp enemy_free_if_outside

; 종류 17: x 방향으로 오가며 닿으면 해로운 물체(접촉 판정 반폭 $10), 쏠 수 없다. 관찰: 스테이지 3 시작 부분의 불타는 다리에서 돌아다니는 더 높은 불꽃.
mover17_main:
        ; D81E LDU #mover17_states
        ldx #<(mover17_states)
        stx z:rU
        ldx #>(mover17_states)
        stx z:rU+1
        ; D821 JMP [B,U] ; 상태 0 초기화, 1 창을 기다림, 2 지연, 3 이동
        ldx z:rB
        jmp (T_D821,x)

; 종류 17, 상태 0.
mover17_init:
        ; D823 LDU #mover17_sizes
        ldx #<(mover17_sizes)
        stx z:rU
        ldx #>(mover17_sizes)
        stx z:rU+1
        ; D826 LDD ,U++
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L619_
        inc z:rU+1
L619_:
        inc z:rU
        bne L620_
        inc z:rU+1
L620_:
        ; D828 STA <<$0D,X ; 접촉 판정 반폭 $10
        ldy #13
        sta (rX),y
        ; D82A STB <<$0F,X ; 0: 탄이 통과한다
        lda z:rB
        ldy #15
        sta (rX),y
        ; D82C LDA ,U+
        lda (rU)
        inc z:rU
        bne L621_
        inc z:rU+1
L621_:
        ; D82E STA <$1A,X
        ldy #26
        sta (rX),y
        ; D831 INC <<-$0E,X
        php
        tax
        clc
        lda z:rX
        adc #<(-14)
        sta z:rP
        lda z:rX+1
        adc #>(-14)
        sta z:rP+1
        txa
        tax
        lda (rP)
        inc a
        sta (rP)
        sax
        plp
        ; D833 LDU #mover17_anims ; 그림 3개로 나타난 뒤 F4, F8, FC, F8 을 반복
        ldx #<(mover17_anims)
        stx z:rU
        ldx #>(mover17_anims)
        stx z:rU+1
        ; D836 JMP enemy_anim_start
        jmp enemy_anim_start

; 종류 17, 상태 3: 애니메이션과 이동.
mover17_run:
        ; D859 JSR enemy_anim_step
        jsr enemy_anim_step
        ; D85C LDA <script_event
        lda z:script_event
        ; D85E BEQ loc_D866 ; 아직 표시 없음
        beq loc_D866
        ; D860 LDA <<-$10,X ; 나타나는 그림 뒤의 표시: 접촉을 켠다
        tax
        clc
        lda z:rX
        adc #<(-16)
        sta z:rP
        lda z:rX+1
        adc #>(-16)
        sta z:rP+1
        txa
        lda (rP)
        ; D862 ORA #$40
        ora #$40
        ; D864 STA <<-$10,X
        tax
        clc
        lda z:rX
        adc #<(-16)
        sta z:rP
        lda z:rX+1
        adc #>(-16)
        sta z:rP+1
        txa
        sta (rP)
loc_D866:
        ; D866 JSR motion_script_step ; 경로 스크립트의 다음 단계
        jsr motion_script_step
        ; D869 JSR enemy_move ; 속도를 더한다
        jsr enemy_move
loc_D86C:
        ; D86C JMP enemy_free_if_outside
        jmp enemy_free_if_outside

; 종류 8, 상태 0. 종류 B는 팔레트 스크립트 없이 D87A 로 들어온다.
blast_init:
        ; D874 LDU #blast_colors ; 팔레트 스크립트: 색 8이 빛난다, 3프레임씩 10 단계
        ldx #<(blast_colors)
        stx z:rU
        ldx #>(blast_colors)
        stx z:rU+1
        ; D877 JSR enemy_color_start
        jsr enemy_color_start

; 종류 8과 B의 공통 시작: 크기, 64 픽셀 이동량, 첫 애니메이션.
blast_init_common:
        ; D87A LDU #blast_init_data
        ldx #<(blast_init_data)
        stx z:rU
        ldx #>(blast_init_data)
        stx z:rU+1
        ; D87D LDD ,U++
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L622_
        inc z:rU+1
L622_:
        inc z:rU
        bne L623_
        inc z:rU+1
L623_:
        ; D87F STA <<$0D,X ; 접촉 판정 반폭 $0C
        ldy #13
        sta (rX),y
        ; D881 STB <<$0F,X ; 0: 쏠 수 없음
        lda z:rB
        ldy #15
        sta (rX),y
        ; D883 LDD ,U++
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L624_
        inc z:rU+1
L624_:
        inc z:rU
        bne L625_
        inc z:rU+1
L625_:
        ; D885 STD <<-2,X ; x "속도" -64: 프레임마다가 아니라 폭발마다 한 번 쓴다
        php
        tax
        clc
        lda z:rX
        adc #<(-2)
        sta z:rP
        lda z:rX+1
        adc #>(-2)
        sta z:rP+1
        txa
        sta (rP)
        lda z:rB
        ldy #1
        sta (rP),y
        plp
        ; D887 LDD ,U++
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L626_
        inc z:rU+1
L626_:
        inc z:rU
        bne L627_
        inc z:rU+1
L627_:
        ; D889 STD ,X ; y 이동 없음
        sta (rX)
        tax
        lda z:rB
        ldy #1
        sta (rX),y
        sax
        ; D88B INC <<-$0E,X
        php
        tax
        clc
        lda z:rX
        adc #<(-14)
        sta z:rP
        lda z:rX+1
        adc #>(-14)
        sta z:rP+1
        txa
        tax
        lda (rP)
        inc a
        sta (rP)
        sax
        plp
        ; D88D LDU #blast_wait_anims ; 네 부분, 빈 그림. 부분 2는 4프레임 뒤 코드 3C 를 보인다
        ldx #<(blast_wait_anims)
        stx z:rU
        ldx #>(blast_wait_anims)
        stx z:rU+1
        ; D890 JMP enemy_anim_start
        jmp enemy_anim_start

; 종류 8, 상태 1: x가 $50-$A0 에 들 때까지 기다린다(스테이지 종류 0-2는 y).
blast_wait_window:
        ; D893 LDU #blast_window
        ldx #<(blast_window)
        stx z:rU
        ldx #>(blast_window)
        stx z:rU+1
        ; D896 JSR in_window
        jsr in_window
        ; D899 BCC loc_D8A2 ; 아직 아님
        bcc loc_D8A2
        ; D89B LDA #$01 ; 거의 바로 시작
        lda #$01
        ; D89D STA <$15,X
        ldy #21
        sta (rX),y
        ; D8A0 INC <<-$0E,X
        tax
        clc
        lda z:rX
        adc #<(-14)
        sta z:rP
        lda z:rX+1
        adc #>(-14)
        sta z:rP+1
        txa
        tax
        lda (rP)
        inc a
        sta (rP)
        sax
loc_D8A2:
        ; D8A2 JSR enemy_color_step ; 빛나는 색을 진행한다
        jsr enemy_color_step
        ; D8A5 JSR enemy_anim_step
        jsr enemy_anim_step
        ; D8A8 JMP enemy_free_if_outside
        jmp enemy_free_if_outside

; 다음 폭발 전 지연을 56 프레임으로 설정하고 다음 상태로 간다. 종류 B도 쓴다.
loc_D8AB:
        ; D8AB LDA #$1C ; 다음 폭발까지의 간격: $1C * 2프레임
        lda #$1C
        ; D8AD STA <$15,X
        ldy #21
        sta (rX),y
        ; D8B0 INC <<-$0E,X
        tax
        clc
        lda z:rX
        adc #<(-14)
        sta z:rP
        lda z:rX+1
        adc #>(-14)
        sta z:rP+1
        txa
        tax
        lda (rP)
        inc a
        sta (rP)
        sax
        ; D8B2 JMP enemy_free_if_outside
        jmp enemy_free_if_outside

; 종류 B: 연쇄의 둘째 폭발(스테이지 0의 다리). 첫 조각이 사라지면 시작한다.
blast_b_main:
        ; D93B LDU #blast_b_states
        ldx #<(blast_b_states)
        stx z:rU
        ldx #>(blast_b_states)
        stx z:rU+1
        ; D93E JMP [B,U] ; 상태 0 초기화, 1 대기, 2 지연, 3 교체, 4 끝
        ldx z:rB
        jmp (T_D93E,x)

; 유형 12, 상태 3: 폭발을 되풀이한다.
after_blast_run:
        ; DB93 JSR enemy_anim_step
        jsr enemy_anim_step
loc_DB96:
        ; DB96 JMP enemy_free_if_outside
        jmp enemy_free_if_outside

; 유형 D: 회전포, 화면 안에 들어올 때까지 숨어 있다. 가장 가까운 플레이어 쪽으로 돌고 방향이 맞으면 쏜다. 관찰: 둥근 바위판 뒤의 둥근 포, 스테이지 0과 3.
; 포의 필드: -3 방향 0-15 (모니터에서 0 위, 4 오른쪽, 8 아래, $0C 왼쪽), +$15 다음 회전 단계까지의 프레임, +$16 탄 종류 * 2, +$18 원하는 방향, +$1E 표적 플레이어.
gun_d_main:
        ; DB99 JSR enemy_damage ; 피해와 죽음. 죽는 동안은 여기로 복귀하지 않는다
        jsr enemy_damage
        ; DB9C LDU #gun_d_states
        ldx #<(gun_d_states)
        stx z:rU
        ldx #>(gun_d_states)
        stx z:rU+1
        ; DB9F JMP [B,U] ; 상태 0 초기화, 1 대기, 2 열기, 3 올리기, 4 조준, 5 반동, 6 되돌리기, 7 닫기, 8 휴지
        ldx z:rB
        jmp (T_DB9F,x)

; 유형 D, 상태 0. 유형 1C 는 자기 표를 가지고 DBA4 로 들어온다.
gun_d_init:
        ; DBA1 LDU #gun_d_sizes
        ldx #<(gun_d_sizes)
        stx z:rU
        ldx #>(gun_d_sizes)
        stx z:rU+1
loc_DBA4:
        ; DBA4 LDD ,U++
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L638_
        inc z:rU+1
L638_:
        inc z:rU
        bne L639_
        inc z:rU+1
L639_:
        ; DBA6 STA <<$0D,X ; 0: 닿아도 무해
        ldy #13
        sta (rX),y
        ; DBA8 STB <<$0F,X ; 피격 판정 반폭 $0C
        lda z:rB
        ldy #15
        sta (rX),y
        ; DBAA LDD ,U++
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L640_
        inc z:rU+1
L640_:
        inc z:rU
        bne L641_
        inc z:rU+1
L641_:
        ; DBAC ADDA dip_difficulty ; 내구력 + DSW2 의 난이도(0-3)
        clc
        adc a:dip_difficulty
        ; DBAF STA <$1A,X
        ldy #26
        sta (rX),y
        ; DBB2 JSR eshoot_init ; B = 탄 종류: +$16 과 첫 발사 지연
        jsr eshoot_init
        ; DBB5 LDA #$0C ; 왼쪽을 본다
        lda #$0C
        ; DBB7 STA <<-3,X
        php
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        sta (rP)
        plp
        ; DBB9 INC <<-$0E,X
        php
        tax
        clc
        lda z:rX
        adc #<(-14)
        sta z:rP
        lda z:rX+1
        adc #>(-14)
        sta z:rP+1
        txa
        tax
        lda (rP)
        inc a
        sta (rP)
        sax
        plp
        ; DBBB LDU #gun_d_opening_anims ; 그림 5장으로 열린다
        ldx #<(gun_d_opening_anims)
        stx z:rU
        ldx #>(gun_d_opening_anims)
        stx z:rU+1
        ; DBBE JMP enemy_anim_start
        jmp enemy_anim_start

; 유형 E, 상태 1: x $20-$A0 을 기다린다(스테이지 유형 0-2 에서는 y $40-$C0).
gun_e_wait:
        ; DCE0 LDU #gun_e_window
        ldx #<(gun_e_window)
        stx z:rU
        ldx #>(gun_e_window)
        stx z:rU+1
        ; DCE3 JMP loc_DBC4
        jmp loc_DBC4

; 종류 10, 상태 1.
target_10_appear:
        ; DE72 JSR enemy_anim_step
        jsr enemy_anim_step
        ; DE75 LDA <script_event
        lda z:script_event
        ; DE77 BEQ loc_DE80 ; 아직 나오지 않음
        beq loc_DE80
        ; DE79 LDA #$08 ; 실제 내구력: 8, 그전에 무엇을 맞았든 상관없다
        lda #$08
        ; DE7B STA <$1A,X
        ldy #26
        sta (rX),y
        ; DE7E INC <<-$0E,X
        tax
        clc
        lda z:rX
        adc #<(-14)
        sta z:rP
        lda z:rX+1
        adc #>(-14)
        sta z:rP+1
        txa
        tax
        lda (rP)
        inc a
        sta (rP)
        sax
loc_DE80:
        ; DE80 RTS
        rts

; 유형 10, 상태 4: 64 프레임마다 소리.
target_10_level3:
        ; DE8F JSR enemy_anim_step
        jsr enemy_anim_step
        ; DE92 LDA <frame_count
        lda a:frame_count
        ; DE94 ANDA #$3F
        and #$3F
        ; DE96 BNE loc_DEAF ; 아직 아님
        bne loc_DEAF
        ; DE98 BRA loc_DEAA
        bra loc_DEAA
loc_DE9A:
        ; DE9A BHI loc_DEA1 ; 비교의 플래그: 더 크면 이 단계에 머문다
        beq L652_
        bcc loc_DEA1
L652_:
        ; DE9C INC <<-$0E,X ; 더 작음: 다음 단계, U = 그 애니메이션
        php
        tax
        clc
        lda z:rX
        adc #<(-14)
        sta z:rP
        lda z:rX+1
        adc #>(-14)
        sta z:rP+1
        txa
        tax
        lda (rP)
        inc a
        sta (rP)
        sax
        plp
        ; DE9E JMP enemy_anim_start
        jmp enemy_anim_start
loc_DEA1:
        ; DEA1 JSR enemy_anim_step
        jsr enemy_anim_step
        ; DEA4 LDA <frame_count
        lda a:frame_count
        ; DEA6 ANDA #$7F ; 128 프레임마다 소리
        and #$7F
        ; DEA8 BNE loc_DEAF
        bne loc_DEAF
loc_DEAA:
        ; DEAA LDB #$32 ; 표적의 웅웅거리는 소리
        ldx #$32
        stx z:rB
        ; DEAC JMP sound_request
        jmp far_s_sound_request
loc_DEAF:
        ; DEAF RTS
        rts

; 유형 27: 열리고, 아래로 3발을 연발하고, 닫히는 해치. 내구력 6 + 2 * 난이도, 열린 동안만. 관찰: 덧문 뒤에 둥근 포구 셋이 있는 상자, 스테이지 2에 둘, 스테이지 5에 하나.
; 필드: +$15 지연, +$17 다음 탄까지의 프레임, +$19 연발 안의 탄 번호, +$1A 내구력, +$1D 닫힌 동안의 실제 내구력(+$1A 에는 $FF).
burst_27_main:
        ; DF13 JSR enemy_damage_snd1f ; 피해와 죽음
        jsr enemy_damage_snd1f
        ; DF16 LDU #burst_27_states
        ldx #<(burst_27_states)
        stx z:rU
        ldx #>(burst_27_states)
        stx z:rU+1
        ; DF19 JMP [B,U] ; 상태 0 초기화, 1 등장, 2 열기, 3 연발, 4 멈춤 그림, 5 닫기
        ldx z:rB
        jmp (T_DF19,x)

; 유형 27, 상태 0. 유형 28 은 자기 표를 가지고 DF26 으로 들어온다.
burst_27_init:
        ; DF1B LDU #burst_27_anims ; 모든 상태에 스크립트 하나, 각 부분은 표식으로 끝난다
        ldx #<(burst_27_anims)
        stx z:rU
        ldx #>(burst_27_anims)
        stx z:rU+1
        ; DF1E JSR enemy_anim_start
        jsr enemy_anim_start
        ; DF21 BSR stage5_skip_wait ; 스테이지 인덱스 5에서는 첫 대기가 없다
        jsr far_s_stage5_skip_wait
        ; DF23 LDU #burst_27_sizes
        ldx #<(burst_27_sizes)
        stx z:rU
        ldx #>(burst_27_sizes)
        stx z:rU+1
burst_init_sizes:
        ; DF26 LDD ,U++
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L656_
        inc z:rU+1
L656_:
        inc z:rU
        bne L657_
        inc z:rU+1
L657_:
        ; DF28 STA <<$0D,X ; 0: 닿아도 무해
        ldy #13
        sta (rX),y
        ; DF2A STB <<$0F,X ; 피격 판정 반폭
        lda z:rB
        ldy #15
        sta (rX),y
        ; DF2C LDA ,U+
        lda (rU)
        inc z:rU
        bne L658_
        inc z:rU+1
L658_:
        ; DF2E ADDA dip_difficulty_x2 ; DSW2 의 2 * 난이도
        clc
        adc a:dip_difficulty_x2
        ; DF31 STA <$1D,X ; 실제 내구력
        ldy #29
        sta (rX),y
        ; DF34 LDA #$FF ; 닫힘: 사실상 안전
        lda #$FF
        ; DF36 STA <$1A,X
        ldy #26
        sta (rX),y
        ; DF39 INC <<-$0E,X
        tax
        clc
        lda z:rX
        adc #<(-14)
        sta z:rP
        lda z:rX+1
        adc #>(-14)
        sta z:rP+1
        txa
        tax
        lda (rP)
        inc a
        sta (rP)
        sax
        ; DF3B RTS
        rts

; 종류 27, 상태 1.
burst_27_appear:
        ; DF48 JSR enemy_anim_step
        jsr enemy_anim_step
        ; DF4B LDA <script_event
        lda z:script_event
        ; DF4D BEQ loc_DF5D ; 아직 아님
        beq loc_DF5D
        ; DF4F LDA <<-$10,X
        tax
        clc
        lda z:rX
        adc #<(-16)
        sta z:rP
        lda z:rX+1
        adc #>(-16)
        sta z:rP+1
        txa
        lda (rP)
        ; DF51 ORA #$40 ; 맞을 수 있음
        ora #$40
        ; DF53 STA <<-$10,X
        tax
        clc
        lda z:rX
        adc #<(-16)
        sta z:rP
        lda z:rX+1
        adc #>(-16)
        sta z:rP+1
        txa
        sta (rP)
        ; DF55 JSR burst_restart ; 첫 탄, 2프레임 남음
        jsr far_s_burst_restart
        ; DF58 CLR <$15,X ; 바로 연다
        ldy #21
        tax
        cla
        sta (rX),y
        sax
        ; DF5B INC <<-$0E,X
        tax
        clc
        lda z:rX
        adc #<(-14)
        sta z:rP
        lda z:rX+1
        adc #>(-14)
        sta z:rP+1
        txa
        tax
        lda (rP)
        inc a
        sta (rP)
        sax
loc_DF5D:
        ; DF5D RTS
        rts

; 유형 27 과 28, 상태 2: 지연 뒤에 연다.
burst_open:
        ; DF5E LDA <$15,X
        ldy #21
        lda (rX),y
        ; DF61 BEQ loc_DF69 ; 남은 지연 없음
        beq loc_DF69
        ; DF63 DEC <$15,X
        ldy #21
        tax
        lda (rX),y
        dec a
        sta (rX),y
        sax
        ; DF66 BEQ loc_DF69 ; 지금 0이 된다
        beq loc_DF69
        ; DF68 RTS
        rts
loc_DF69:
        ; DF69 JSR enemy_anim_step
        jsr enemy_anim_step
        ; DF6C LDA <script_event
        lda z:script_event
        ; DF6E BEQ loc_DF78 ; 아직 열리는 중
        beq loc_DF78
        ; DF70 LDA <$1D,X ; 열림: 실제 내구력이 적용된다
        ldy #29
        lda (rX),y
        ; DF73 STA <$1A,X
        ldy #26
        sta (rX),y
        ; DF76 INC <<-$0E,X
        tax
        clc
        lda z:rX
        adc #<(-14)
        sta z:rP
        lda z:rX+1
        adc #>(-14)
        sta z:rP+1
        txa
        tax
        lda (rP)
        inc a
        sta (rP)
        sax
loc_DF78:
        ; DF78 RTS
        rts

; 유형 27, 상태 3: 연발을 쏜다. DF7B 는 유형 28 과 함께 쓴다.
burst_27_fire:
        ; DF79 BSR burst_3_step
        jsr far_s_burst_3_step
burst_end_check:
        ; DF7B LDA <script_event
        lda z:script_event
        ; DF7D BNE loc_DF80 ; 연발이 끝나지 않음
        bne loc_DF80
        ; DF7F RTS
        rts
loc_DF80:
        ; DF80 LDU #burst_open_times ; 열려 있는 시간, 랭크별
        ldx #<(burst_open_times)
        stx z:rU
        ldx #>(burst_open_times)
        stx z:rU+1
        ; DF83 LDB diff_level ; 랭크 0-15
        ldx a:diff_level
        stx z:rB
        ; DF86 LDA B,U
        ldy z:rB
        lda (rU),y
        ; DF88 STA <$15,X ; +$15 = 지연
        ldy #21
        sta (rX),y
        ; DF8B INC <<-$0E,X
        tax
        clc
        lda z:rX
        adc #<(-14)
        sta z:rP
        lda z:rX+1
        adc #>(-14)
        sta z:rP+1
        txa
        tax
        lda (rP)
        inc a
        sta (rP)
        sax
        ; DF8D RTS
        rts
