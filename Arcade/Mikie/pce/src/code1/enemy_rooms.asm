; CODE1: 아케이드 코드 B1F1 - B42A 를 옮긴 것(원본: src/main/enemy_rooms.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- reverse_dir: 방향 A의 반대
reverse_dir:
        ; B1F1 ADDA #$02 ; 두 칸 돌리면 반대
        clc
        adc #$02
        ; B1F3 ANDA #$03
        and #$03
        ; B1F5 RTS
        rts

; ---- shot_launch: 1단계. 계산이 끝나면 소리를 내고 날아간다
shot_launch:
        ; B2A3 LDA <task_busy ; 아직 계산 중
        lda a:task_busy
        ; B2A5 BNE shot_ret ; 다음 프레임에 다시 확인
        bne shot_ret
        ; B2A7 CLR aim_lock ; 계산기를 놓아준다
        stz a:aim_lock
        ; B2AA LDU <<4,X
        ldy #4
        lda (rX),y
        sta z:rU+1
        iny
        lda (rX),y
        sta z:rU
        ; B2AC JSR snd_throw ; 던지는 소리 $06
        jsr snd_throw
        ; B2AF INC <<-$0E,X ; 비행 단계로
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
shot_ret:
        ; B2B1 RTS
        rts

; ---- shot_fly: 2단계. 벽이나 가구에 닿을 때까지 날아간다
shot_fly:
        ; B2B2 JSR add_velocity ; 속도만큼 이동
        jsr add_velocity
        ; B2B5 JSR spin_shot ; 빙글빙글 도는 그림
        jsr spin_shot
        ; B2B8 JSR check_missile ; 부딪혔는가(C = 1)
        jsr check_missile
        ; B2BB BCC shot_ret ; 아직 날아가는 중
        bcc shot_ret

; ---- shot_hit: 부딪힌 물건. $18프레임 남아 있다가 사라지게 하고 소리를 낸다
shot_hit:
        ; B2BD LDA #$18 ; 남아 있는 시간
        lda #$18
        ; B2BF STA <<-$0D,X
        tax
        clc
        lda z:rX
        adc #<(-13)
        sta z:rP
        lda z:rX+1
        adc #>(-13)
        sta z:rP+1
        txa
        sta (rP)
        ; B2C1 INC <<-$0E,X ; 다음 단계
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

; ---- shot_hit_sound: 물건 종류(+$0D의 아래 4비트: 0, 2, 4)에 맞는 소리
shot_hit_sound:
        ; B2C3 LDU #shot_sound_tbl
        ldx #<(shot_sound_tbl)
        stx z:rU
        ldx #>(shot_sound_tbl)
        stx z:rU+1
        ; B2C6 LDA <<-3,X
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        lda (rP)
        ; B2C8 ANDA #$0F ; 종류 번호만
        and #$0F
        ; B2CA JMP [A,U] ; 종류가 곧 표의 바이트 위치
        tax
        jmp (T_B2CA,x)

; ---- shot_linger: 3단계. 부딪힌 자리에 잠시 남는다
shot_linger:
        ; B2CC DEC <<-$0D,X
        tax
        clc
        lda z:rX
        adc #<(-13)
        sta z:rP
        lda z:rX+1
        adc #>(-13)
        sta z:rP+1
        txa
        lda (rP)
        dec a
        sta (rP)
        ; B2CE BNE shot_ret ; 아직 남아 있는다
        bne shot_ret
        ; B2D0 INC <<-$0E,X ; 시간이 다 되면 지우기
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
        ; B2D2 RTS
        rts

; ---- add_velocity: 속도(+$0E, +$10)를 좌표(+4, +6)에 더한다
add_velocity:
        ; B3D7 LDD <<-$0C,X ; X
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        ldy #1
        lda (rP),y
        sta z:rB
        dey
        lda (rP),y
        ; B3D9 ADDD <<-2,X
        tax
        clc
        lda z:rX
        adc #<(-2)
        sta z:rP
        lda z:rX+1
        adc #>(-2)
        sta z:rP+1
        txa
        tax
        clc
        lda z:rB
        ldy #1
        adc (rP),y
        sta z:rB
        txa
        dey
        adc (rP),y
        ; B3DB STD <<-$0C,X
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        sta (rP)
        lda z:rB
        ldy #1
        sta (rP),y
        ; B3DD LDD <<-$0A,X ; Y
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        ldy #1
        lda (rP),y
        sta z:rB
        dey
        lda (rP),y
        ; B3DF ADDD ,X
        tax
        clc
        lda z:rB
        ldy #1
        adc (rX),y
        sta z:rB
        txa
        dey
        adc (rX),y
        ; B3E1 STD <<-$0A,X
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
        lda z:rB
        ldy #1
        sta (rP),y
        ; B3E3 RTS
        rts

; ---- volley_shot_fly: 날아가는 중. shot_fly와 같은 일을 한다
volley_shot_fly:
        ; B403 BSR spin_shot ; 도는 그림
        jsr spin_shot
        ; B405 BSR add_velocity ; 속도만큼 이동
        jsr add_velocity
        ; B407 JSR check_missile ; 부딪혔는가
        jsr check_missile
        ; B40A BCC volley_shot_ret ; 아직 날아가는 중
        bcc volley_shot_ret
        ; B40C JSR shot_hit ; 부딪힌 처리
        jsr shot_hit
volley_shot_ret:
        ; B40F RTS
        rts

; ---- spin_shot: 8프레임마다 좌우와 상하를 함께 뒤집어 도는 것처럼 보이게 한다
spin_shot:
        ; B41E LDA <frame_lo
        lda a:frame_lo
        ; B420 ANDA #$07 ; 8프레임마다
        and #$07
        ; B422 BNE spin_shot_ret ; 이번 프레임은 그대로
        bne spin_shot_ret
        ; B424 LDA <<-7,X
        tax
        clc
        lda z:rX
        adc #<(-7)
        sta z:rP
        lda z:rX+1
        adc #>(-7)
        sta z:rP+1
        txa
        lda (rP)
        ; B426 EORA #$30 ; 속성의 뒤집기 비트 두 개
        eor #$30
        ; B428 STA <<-7,X
        tax
        clc
        lda z:rX
        adc #<(-7)
        sta z:rP
        lda z:rX+1
        adc #>(-7)
        sta z:rP+1
        txa
        sta (rP)
spin_shot_ret:
        ; B42A RTS
        rts
