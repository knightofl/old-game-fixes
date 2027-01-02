; CODE4: 아케이드 코드 E4E5 - E5D3 를 옮긴 것(원본: src/main/enemy_types_3.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 유형 20, 상태 1: x가 0-$BF이 될 때까지 기다린다.
car_wait:
        ; E4E5 LDU #car_window
        ldx #<(car_window)
        stx z:rU
        ldx #>(car_window)
        stx z:rU+1
        ; E4E8 JSR in_window
        jsr far_s_in_window
        ; E4EB BCC loc_E4FC
        bcs *+5
        jmp car_move
        ; E4ED LDA <<-$10,X ; 맞을 수 있고 해를 준다
        php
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
        plp
        ; E4EF ORA #$40
        ora #$40
        ; E4F1 STA <<-$10,X
        php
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
        plp
        ; E4F3 LDA #$0C ; 포는 왼쪽을 향한다
        lda #$0C
        ; E4F5 STA <<-3,X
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
        ; E4F7 JSR target_nearest_player
        jsr far_s_target_nearest_player
loc_E4FA:
        ; E4FA INC <<-$0E,X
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
        lda (rP)
        inc a
        sta (rP)
        plp
loc_E4FC:
        ; E4FC JMP car_move
        jmp car_move

; 유형 20, 상태 2: x = $10 에 이를 때까지 달리고 한동안 멈춘다.
car_drive:
        ; E4FF LDU #car_window
        ldx #<(car_window)
        stx z:rU
        ldx #>(car_window)
        stx z:rU+1
        ; E502 JSR in_window
        jsr far_s_in_window
        ; E505 BCS loc_E50D
        bcs loc_E50D
        ; E507 LDA <<-$10,X ; 실행되지 않음: 이 상태에서 x는 0-$10, 늘 범위 안이다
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
        ; E509 ANDA #$BF
        and #$BF
        ; E50B STA <<-$10,X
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
loc_E50D:
        ; E50D LDA <<-$0C,X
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
        ; E50F CMPA #$10 ; 오른쪽에서 들어왔다: x가 0 아래에서 커진다
        cmp #$10
        rol a
        eor #1
        ror a
        ; E511 BCS loc_E4FC
        bcc *+5
        jmp car_move
        ; E513 LDA #$60 ; 4 * 96 프레임 멈춤
        lda #$60
        ; E515 STA <$2D,X
        ldy #45
        sta (rX),y
        ; E518 LDA #$40 ; 64 프레임 뒤 첫 발
        lda #$40
        ; E51A STA <$17,X
        ldy #23
        sta (rX),y
        ; E51D BRA loc_E4FA
        bra loc_E4FA

; 유형 20, 상태 3: 포를 가장 가까운 플레이어 쪽으로 돌리고 쏜다. 멈춤이 끝나면 다시 달린다.
car_fight:
        ; E51F LDU #car_window
        ldx #<(car_window)
        stx z:rU
        ldx #>(car_window)
        stx z:rU+1
        ; E522 JSR in_window
        jsr far_s_in_window
        ; E525 BCC loc_E582 ; 범위 밖: 더 쏘지 않는다
        bcs *+5
        jmp loc_E582
        ; E527 DEC <$15,X ; 회전은 16 프레임마다 한 단계만
        ldy #21
        tax
        lda (rX),y
        dec a
        sta (rX),y
        sax
        ; E52A BNE loc_E565
        beq *+5
        jmp loc_E565
        ; E52C JSR target_nearest_player
        jsr far_s_target_nearest_player
        ; E52F JSR aim_at_target ; 플레이어로 향하는 방향, +$18
        jsr far_s_aim_at_target
        ; E532 JSR turn_amount ; 부호 있는 회전을 $10DA 에
        jsr far_s_turn_amount
        ; E535 LDB <turn_step
        ldx z:turn_step
        stx z:rB
        ; E537 BEQ loc_E54D ; 이미 방향이 맞음
        beq loc_E54D
        ; E539 LDA #$01 ; 짧은 쪽으로 한 단계
        lda #$01
        ; E53B TSTB
        ldx z:rB
        ; E53C BPL loc_E53F
        bpl loc_E53F
        ; E53E NEGA
        eor #$FF
        inc a
loc_E53F:
        ; E53F ADDA <<-3,X
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        clc
        adc (rP)
        ; E541 ANDA #$0F
        and #$0F
        ; E543 CMPA #$0C ; 방향은 $0A, $0B, $0C 뿐
        cmp #$0C
        ; E545 BHI loc_E54D
        beq L688_
        bcs loc_E54D
L688_:
        ; E547 CMPA #$0A
        cmp #$0A
        ; E549 BCS loc_E54D
        bcc loc_E54D
        ; E54B STA <<-3,X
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
loc_E54D:
        ; E54D LDA #$10 ; 다음 단계까지 16 프레임
        lda #$10
        ; E54F STA <$15,X
        ldy #21
        sta (rX),y
        ; E552 LDB <<-3,X
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        tax
        lda (rP)
        sta z:rB
        sax
        ; E554 LEAX <$30,X ; 포 부분
        tay
        clc
        lda z:rX
        adc #48
        sta z:rX
        bcc L689_
        inc z:rX+1
L689_:
        tya
        ; E557 LDU #car_gun_anims ; $0A 부터 방향마다 애니메이션 하나
        ldx #<(car_gun_anims)
        stx z:rU
        ldx #>(car_gun_anims)
        stx z:rU+1
        ; E55A SUBB #$0A
        tax
        lda z:rB
        sec
        sbc #$0A
        sta z:rB
        sax
        ; E55C LSLB
        asl z:rB
        ; E55D LDU B,U
        ldy z:rB
        tax
        lda (rU),y
        sta z:rT
        iny
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
        sax
        ; E55F JSR enemy_anim_start_one ; 포의 그림
        jsr enemy_anim_start_one
        ; E562 LEAX <-$30,X
        tay
        sec
        lda z:rX
        sbc #48
        sta z:rX
        bcs L690_
        dec z:rX+1
L690_:
        tya
loc_E565:
        ; E565 JSR eshoot_step ; 발사 지연이 끝나면 쏜다
        jsr far_s_eshoot_step
        ; E568 LDA <script_event
        lda z:script_event
        ; E56A BEQ loc_E57F ; 탄 없음
        bne *+5
        jmp car_move
        ; E56C LDB <<-3,X
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        tax
        lda (rP)
        sta z:rB
        sax
        ; E56E LEAX <$30,X
        tay
        clc
        lda z:rX
        adc #48
        sta z:rX
        bcc L691_
        inc z:rX+1
L691_:
        tya
        ; E571 LDU #car_gun_recoil_anims ; 그 방향의 반동 그림
        ldx #<(car_gun_recoil_anims)
        stx z:rU
        ldx #>(car_gun_recoil_anims)
        stx z:rU+1
        ; E574 SUBB #$0A
        tax
        lda z:rB
        sec
        sbc #$0A
        sta z:rB
        sax
        ; E576 LSLB
        asl z:rB
        ; E577 LDU B,U
        ldy z:rB
        tax
        lda (rU),y
        sta z:rT
        iny
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
        sax
        ; E579 JSR enemy_anim_start_one
        jsr enemy_anim_start_one
        ; E57C LEAX <-$30,X ; 다시 첫 부분으로
        php
        tay
        sec
        lda z:rX
        sbc #48
        sta z:rX
        bcs L692_
        dec z:rX+1
L692_:
        tya
        plp
loc_E57F:
        ; E57F JMP car_move
        bra car_move
loc_E582:
        ; E582 LDA <<-$10,X ; 범위 밖에서는 맞지 않는다
        php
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
        plp
        ; E584 ANDA #$BF
        and #$BF
        ; E586 STA <<-$10,X
        php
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
        plp
        ; E588 BRA loc_E57F
        bra car_move

; 유형 20: 모든 상태의 끝부분. 멈춘 동안에는 포만 애니메이션하고, 아니면 달리며 흔들린다.
car_move:
        ; E58A LDA <$2D,X
        ldy #45
        lda (rX),y
        ; E58D BEQ loc_E5A4 ; 0 = 멈춤 없음
        beq loc_E5A4
        ; E58F LDA <frame_count
        lda a:frame_count
        ; E591 ANDA #$03 ; 멈춤은 4프레임에 한 번 센다
        and #$03
        ; E593 BNE loc_E598
        bne loc_E598
        ; E595 DEC <$2D,X
        ldy #45
        tax
        lda (rX),y
        dec a
        sta (rX),y
        sax
loc_E598:
        ; E598 LEAX <$30,X
        tay
        clc
        lda z:rX
        adc #48
        sta z:rX
        bcc L693_
        inc z:rX+1
L693_:
        tya
        ; E59B JSR enemy_anim_step_one ; 포 애니메이션만 진행한다
        jsr enemy_anim_step_one
        ; E59E LEAX <-$30,X
        tay
        sec
        lda z:rX
        sbc #48
        sta z:rX
        bcs L694_
        dec z:rX+1
L694_:
        tya
        ; E5A1 JMP enemy_free_if_outside
        jmp far_s_enemy_free_if_outside
loc_E5A4:
        ; E5A4 DEC <$1D,X ; 이 흔들림 단계의 프레임
        ldy #29
        lda (rX),y
        dec a
        sta (rX),y
        ; E5A7 BNE loc_E5C2
        bne loc_E5C2
        ; E5A9 LDU <<6,X
        ldy #6
        lda (rX),y
        sta z:rU+1
        iny
        lda (rX),y
        sta z:rU
        ; E5AB LDA ,U ; 0 = 스크립트의 끝
        lda (rU)
        ; E5AD BNE loc_E5B4
        bne loc_E5B4
        ; E5AF LDU #car_bobbing ; 처음부터 다시
        ldx #<(car_bobbing)
        stx z:rU
        ldx #>(car_bobbing)
        stx z:rU+1
        ; E5B2 LDA ,U
        lda (rU)
loc_E5B4:
        ; E5B4 STA <$1D,X
        ldy #29
        sta (rX),y
        ; E5B7 LDA <$35,X
        ldy #53
        lda (rX),y
        ; E5BA ADDA <<1,U ; 기준 y + 오프셋
        clc
        ldy #1
        adc (rU),y
        ; E5BC STA <<-$0A,X
        php
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        sta (rP)
        plp
        ; E5BE LEAU <<2,U
        inc z:rU
        bne L695_
        inc z:rU+1
L695_:
        inc z:rU
        bne L696_
        inc z:rU+1
L696_:
        ; E5C0 STU <<6,X
        lda z:rU+1
        ldy #6
        sta (rX),y
        lda z:rU
        iny
        sta (rX),y
loc_E5C2:
        ; E5C2 LDA <frame_count ; 8프레임마다 엔진 소리
        lda a:frame_count
        ; E5C4 ANDA #$07
        and #$07
        ; E5C6 BNE loc_E5CD
        bne loc_E5CD
        ; E5C8 LDB #$19 ; 소리 번호 $19
        ldx #$19
        stx z:rB
        ; E5CA JSR sound_request
        jsr far_s_sound_request
loc_E5CD:
        ; E5CD JSR enemy_anim_step
        jsr far_s_enemy_anim_step
        ; E5D0 JSR enemy_move
        jsr far_s_enemy_move
        ; E5D3 JMP enemy_free_if_outside
        jmp far_s_enemy_free_if_outside
