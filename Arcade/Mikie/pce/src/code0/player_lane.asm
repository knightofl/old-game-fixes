; CODE0: 아케이드 코드 864A - 8727 를 옮긴 것(원본: src/main/player_lane.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- state_doorway: 주인공 동작 5 = 열린 문 안에서 움직이기
; B = 방향 입력 비트. 방향이 바뀌면 걷기 애니메이션을 바꾸고, 방향별 루틴이 문을 벗어났는지 검사한다.
state_doorway:
        ; 864A BITB #$01 ; 왼쪽
        lda z:rB
        and #$01
        ; 864C BNE loc_8663
        bne loc_8663
        ; 864E BITB #$02 ; 오른쪽
        lda z:rB
        and #$02
        ; 8650 BNE loc_865B
        bne loc_865B
        ; 8652 BITB #$04 ; 위
        lda z:rB
        and #$04
        ; 8654 BNE loc_8667
        bne loc_8667
        ; 8656 BITB #$08 ; 아래
        lda z:rB
        and #$08
        ; 8658 BNE loc_865F
        bne loc_865F
        ; 865A RTS  ; 입력이 없으면 문 안에 서 있는다
        rts
loc_865B:
        ; 865B LDB #$00 ; 방향 0 = 오른쪽
        stz z:rB
        ; 865D BRA loc_8669
        bra loc_8669
loc_865F:
        ; 865F LDB #$01 ; 방향 1 = 아래
        ldx #$01
        stx z:rB
        ; 8661 BRA loc_8669
        bra loc_8669
loc_8663:
        ; 8663 LDB #$02 ; 방향 2 = 왼쪽
        ldx #$02
        stx z:rB
        ; 8665 BRA loc_8669
        bra loc_8669
loc_8667:
        ; 8667 LDB #$03 ; 방향 3 = 위
        ldx #$03
        stx z:rB
loc_8669:
        ; 8669 CMPB <<-3,X ; 방향이 그대로면 애니메이션도 그대로
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        lda z:rB
        cmp (rP)
        ; 866B BEQ loc_8675
        beq loc_8675
        ; 866D STB <<-3,X ; 새 방향 기록
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; 866F LDU #anim_player ; 주인공 걷기 애니메이션 (방향별 4종)
        ldx #<(anim_player)
        stx z:rU
        ldx #>(anim_player)
        stx z:rU+1
        ; 8672 JSR anim_set ; 새 방향의 걷기를 처음부터
        jsr anim_set
loc_8675:
        ; 8675 LDA <<-3,X ; 방향별 처리 루틴을 부른다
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
        ; 8677 LDU #doorway_dir_tbl
        ldx #<(doorway_dir_tbl)
        stx z:rU
        ldx #>(doorway_dir_tbl)
        stx z:rU+1
        ; 867A LSLA
        asl a
        ; 867B JSR [A,U] ; 속도를 정하고 문 경계를 검사
        tax
        jsr JT_867B
        ; 867D LDD <<-$0C,X ; X 이동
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
        ; 867F ADDD <<-2,X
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
        ; 8681 STD <<-$0C,X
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
        tax
        lda z:rB
        ldy #1
        sta (rP),y
        sax
        ; 8683 STD <$1C,X ; 두 번째 스프라이트도 같은 X
        ldy #28
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; 8686 LDD <<-$0A,X ; Y 이동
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
        ; 8688 ADDD ,X
        tax
        clc
        lda z:rB
        ldy #1
        adc (rX),y
        sta z:rB
        txa
        dey
        adc (rX),y
        ; 868A STD <<-$0A,X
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
        tax
        lda z:rB
        ldy #1
        sta (rP),y
        sax
        ; 868C ADDA #$10 ; 두 번째 스프라이트는 16픽셀 위
        clc
        adc #$10
        ; 868E STD <$1E,X
        ldy #30
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; 8691 JSR anim_step ; 걷는 모습 진행
        jsr anim_step
        ; 8694 RTS
        rts

; ---- state_throwing: 주인공 동작 7 = 던지는 자세로 잠깐 멈추기
state_throwing:
        ; 871D DEC throw_pose_timer ; 자세 유지 시간 (처음 $15 = 21프레임)
        dec a:throw_pose_timer
        ; 8720 BNE loc_8727 ; 시간이 남았으면 자세 유지
        bne loc_8727
        ; 8722 LDA rank_ptr ; 끝나면 던지기 전의 동작으로 돌아간다
        lda a:rank_ptr
        ; 8725 STA <<-$0F,X
        tax
        clc
        lda z:rX
        adc #<(-15)
        sta z:rP
        lda z:rX+1
        adc #>(-15)
        sta z:rP+1
        txa
        sta (rP)
loc_8727:
        ; 8727 RTS
        rts
