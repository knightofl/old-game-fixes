; CODE0: 아케이드 코드 E36C - E3DF 를 옮긴 것(원본: src/main/enemy_types_2.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 유형 22 와 23, 상태 2: y가 -$28 부터 -$20 사이가 될 때까지 올라간다.
lift_rise:
        ; E36C LDA <<3,X ; 비트 8을 포함한 y
        ldy #3
        lda (rX),y
        ; E36E ANDA #$01
        and #$01
        ; E370 LDB <<-$0A,X
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        tax
        lda (rP)
        sta z:rB
        sax
        ; E372 CMPD #$01D8 ; $1D8-$1E0 = 모니터 위쪽 가장자리의 위
        cmp #$01
        bne L672_
        ldx z:rB
        cpx #$D8
L672_:
        ; E376 BCS loc_E388
        bcc enemy_move
        ; E378 CMPD #$01E0
        cmp #$01
        bne L673_
        ldx z:rB
        cpx #$E0
L673_:
        ; E37C BHI loc_E388
        beq L674_
        bcs enemy_move
L674_:
        ; E37E CLR ,X ; 멈춘다
        cla
        sta (rX)
        ; E380 CLR <<1,X
        ldy #1
        cla
        sta (rX),y
        ; E382 INC lifts_done ; 도착한 승강기가 하나 늘었다
        inc a:lifts_done
        ; E385 INC <<-$0E,X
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
        ; E387 RTS
        rts

; 유형 1B, 상태 1: y가 $C8 이하인 동안만 맞을 수 있다.
sway_1b_move:
        ; E3C2 LDA <<-$10,X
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
        ; E3C4 ANDA #$BF ; 맞지 않는다, 다만 ...
        and #$BF
        ; E3C6 STA <<-$10,X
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
        ; E3C8 LDU #sway_1b_window
        ldx #<(sway_1b_window)
        stx z:rU
        ldx #>(sway_1b_window)
        stx z:rU+1
        ; E3CB JSR in_window ; ... 범위 안이면 예외
        jsr in_window
        ; E3CE BCC loc_E3D6
        bcc loc_E3D6
        ; E3D0 LDA <<-$10,X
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
        ; E3D2 ORA #$40
        ora #$40
        ; E3D4 STA <<-$10,X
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
loc_E3D6:
        ; E3D6 JSR enemy_anim_step
        jsr enemy_anim_step
        ; E3D9 JSR motion_script_step ; 경로의 다음 단계
        jsr motion_script_step
        ; E3DC JSR enemy_move
        jsr enemy_move
        ; E3DF JMP enemy_free_if_outside
        jmp enemy_free_if_outside
