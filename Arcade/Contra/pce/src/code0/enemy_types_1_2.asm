; CODE0: 아케이드 코드 DDEB - DF10 를 옮긴 것(원본: src/main/enemy_types_1.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 유형 1E, 상태 2: 내구력이 11 또는 6이 되면 다음 그림.
target_1e_hit:
        ; DDEB LDA <$1D,X
        ldy #29
        lda (rX),y
        ; DDEE BITA #$20 ; 이 프레임에 맞았는가?
        bit #$20
        ; DDF0 BEQ loc_DDFD
        beq loc_DDFD
        ; DDF2 LDB <$1A,X
        tax
        ldy #26
        lda (rX),y
        sta z:rB
        sax
        ; DDF5 CMPB #$0B ; 첫 명중
        ldx z:rB
        cpx #$0B
        ; DDF7 BEQ loc_DDFE
        bne *+5
        jmp enemy_anim_step
        ; DDF9 CMPB #$06 ; 내구력의 절반
        ldx z:rB
        cpx #$06
        ; DDFB BEQ loc_DDFE
        bne *+5
        jmp enemy_anim_step
loc_DDFD:
        ; DDFD RTS
        rts

; 유형 11, 상태 2: 맞을 때마다 명중 그림, 64 프레임마다 소리.
target_11_fight:
        ; DEE9 LDA <$1D,X
        ldy #29
        lda (rX),y
        ; DEEC BITA #$20
        bit #$20
        ; DEEE BEQ loc_DF05 ; 이 프레임에 맞지 않음
        beq loc_DF05
        ; DEF0 LDB <$1A,X
        tax
        ldy #26
        lda (rX),y
        sta z:rB
        sax
        ; DEF3 CMPB #$04 ; 4 미만 남음: 더 바뀌지 않는다
        ldx z:rB
        cpx #$04
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; DEF5 BCS loc_DF05
        bcs loc_DF05
        ; DEF7 BEQ loc_DEFF ; 정확히 4
        beq loc_DEFF
        ; DEF9 LDU #target_11_hit_anims ; 짧은 명중 애니메이션, 그다음 보통 반복
        ldx #<(target_11_hit_anims)
        stx z:rU
        ldx #>(target_11_hit_anims)
        stx z:rU+1
        ; DEFC JMP enemy_anim_start
        jmp enemy_anim_start
loc_DEFF:
        ; DEFF LDU #target_11_weak_anims ; 4 남음: 끝까지 이 반복을 계속한다
        ldx #<(target_11_weak_anims)
        stx z:rU
        ldx #>(target_11_weak_anims)
        stx z:rU+1
        ; DF02 JMP enemy_anim_start
        jmp enemy_anim_start
loc_DF05:
        ; DF05 LDA <frame_count
        lda a:frame_count
        ; DF07 ANDA #$3F ; 아직 아님
        and #$3F
        ; DF09 BNE loc_DF10
        beq *+5
        jmp enemy_anim_step
        ; DF0B LDB #$33 ; 표적의 웅웅거리는 소리
        ldx #$33
        stx z:rB
        ; DF0D JSR sound_request
        jsr far_s_sound_request
loc_DF10:
        ; DF10 JMP enemy_anim_step
        jmp enemy_anim_step
