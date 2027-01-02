; CODE5: 아케이드 코드 b6:671A - b6:6D23 를 옮긴 것(원본: src/main/boss_jumper.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 상태 0: 보스를 오른쪽 가장자리 밖에 준비하고 걸어 들어오게 한다. 두 변형 모두 쓴다.
boss_setup:
        ; b6:671A LDA <rank ; 나타날 때의 게임 레벨
        lda z:rank
        ; b6:671C STA <$37,X
        ldy #55
        sta (rX),y
        ; b6:671F LDB #$01 ; 상태 1: 사용 중, 아직 보이지 않음
        ldx #$01
        stx z:rB
        ; b6:6721 BSR boss_set_status
        jsr boss_set_status
        ; b6:6723 LDA #$1C ; 내구력 28 + 난이도 스위치에 따라 0, 2, 4 또는 6
        lda #$1C
        ; b6:6725 ADDA <difficulty
        clc
        adc z:difficulty
        ; b6:6727 STA <$2F,X
        ldy #47
        sta (rX),y
        ; b6:672A LDD #$0A15 ; 피격 상자: y - $0A ... + $15
        ldx #$15
        stx z:rB
        lda #$0A
        ; b6:672D STD <$54,X
        ldy #84
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b6:6730 LDD #$1C39 ; x - $1C ... + $39
        ldx #$39
        stx z:rB
        lda #$1C
        ; b6:6733 STD <$56,X
        ldy #86
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b6:6736 LDD #$E870 ; 시작: y = $E8, x = $70 (땅)
        ldx #$70
        stx z:rB
        lda #$E8
        ; b6:6739 STA <<-$0C,X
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
        ; b6:673B STB <<-$0A,X
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; b6:673D STB <<7,X
        lda z:rB
        ldy #7
        sta (rX),y
        ; b6:673F JSR boss_place_parts ; 다른 부분들을 배치
        jsr boss_place_parts
        ; b6:6742 INC <<-$0F,X ; 상태 1
        tax
        clc
        lda z:rX
        adc #<(-15)
        sta z:rP
        lda z:rX+1
        adc #>(-15)
        sta z:rP+1
        txa
        lda (rP)
        inc a
        sta (rP)
        ; b6:6744 CLR <<-$0D,X
        tax
        clc
        lda z:rX
        adc #<(-13)
        sta z:rP
        lda z:rX+1
        adc #>(-13)
        sta z:rP+1
        txa
        cla
        sta (rP)

; 왼쪽으로 걷기 시작한다. 입력: X = 보스.
jumper_walk_start:
        ; b6:6746 LDD #$00C0 ; 왼쪽으로 프레임당 0.75 픽셀
        ldx #$C0
        stx z:rB
        lda #$00
        ; b6:6749 STD <<-2,X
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
        ; b6:674B LDD #$0000 ; x 속도 0
        stz z:rB
        lda #$00
        ; b6:674E STD ,X
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
        ; b6:6750 LDU #boss_anim_walk
        ldx #<(boss_anim_walk)
        stx z:rU
        ldx #>(boss_anim_walk)
        stx z:rU+1
        ; b6:6753 BRA anim4_start
        bra anim4_start

; 네 부분의 상태 바이트에 B를 쓴다.
boss_set_status:
        ; b6:6755 STB <<-$10,X
        tax
        clc
        lda z:rX
        adc #<(-16)
        sta z:rP
        lda z:rX+1
        adc #>(-16)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; b6:6757 STB <<8,X
        lda z:rB
        ldy #8
        sta (rX),y
        ; b6:6759 STB <$20,X
        lda z:rB
        ldy #32
        sta (rX),y
        ; b6:675C STB <$38,X
        lda z:rB
        ldy #56
        sta (rX),y
        ; b6:675F RTS
        rts

; 네 부분짜리 애니메이션을 시작한다. 입력: X = 물체, U = 데이터: 속성, 색, 그다음 5바이트 항목(부분 1-4의 코드, 프레임 수).
; 프레임 수의 비트 7: 마지막 항목. 다음 항목의 포인터가 뒤따른다.
anim4_start:
        ; b6:6760 LEAU <<2,U ; 첫 항목
        inc z:rU
        bne L171_
        inc z:rU+1
L171_:
        inc z:rU
        bne L172_
        inc z:rU+1
L172_:
        ; b6:6762 STU <<-6,X
        tax
        clc
        lda z:rX
        adc #<(-6)
        sta z:rP
        lda z:rX+1
        adc #>(-6)
        sta z:rP+1
        txa
        lda z:rU+1
        sta (rP)
        lda z:rU
        ldy #1
        sta (rP),y
        ; b6:6764 LDD <<-2,U ; 속성과 색
        tax
        clc
        lda z:rU
        adc #<(-2)
        sta z:rP
        lda z:rU+1
        adc #>(-2)
        sta z:rP+1
        txa
        ldy #1
        lda (rP),y
        sta z:rB
        dey
        lda (rP),y
        ; b6:6766 STA <<3,X ; 모든 부분의 속성
        ldy #3
        sta (rX),y
        ; b6:6768 STA <$1B,X
        ldy #27
        sta (rX),y
        ; b6:676B STA <$33,X
        ldy #51
        sta (rX),y
        ; b6:676E STA <$4B,X
        ldy #75
        sta (rX),y
        ; b6:6771 BSR boss_set_color ; 모든 부분의 색(B)
        jsr boss_set_color
        ; b6:6773 LDD ,U++ ; 부분 1과 2의 코드
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L173_
        inc z:rU+1
L173_:
        inc z:rU
        bne L174_
        inc z:rU+1
L174_:
        ; b6:6775 STA <<-8,X
        tax
        clc
        lda z:rX
        adc #<(-8)
        sta z:rP
        lda z:rX+1
        adc #>(-8)
        sta z:rP+1
        txa
        sta (rP)
        ; b6:6777 STB <$10,X
        lda z:rB
        ldy #16
        sta (rX),y
        ; b6:677A LDD ,U++ ; 부분 3과 4의 코드
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L175_
        inc z:rU+1
L175_:
        inc z:rU
        bne L176_
        inc z:rU+1
L176_:
        ; b6:677C STA <$28,X
        ldy #40
        sta (rX),y
        ; b6:677F STB <$40,X
        lda z:rB
        ldy #64
        sta (rX),y
        ; b6:6782 LDB ,U
        lda (rU)
        sta z:rB
        ; b6:6784 ANDB #$7F ; 끝 표시를 뺀 값
        lda z:rB
        and #$7F
        sta z:rB
        ; b6:6786 STB <<-4,X ; 프레임 수
        tax
        clc
        lda z:rX
        adc #<(-4)
        sta z:rP
        lda z:rX+1
        adc #>(-4)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; b6:6788 RTS
        rts

; 네 부분의 색 바이트에 B를 쓴다.
boss_set_color:
        ; b6:6789 STB <<-7,X
        tax
        clc
        lda z:rX
        adc #<(-7)
        sta z:rP
        lda z:rX+1
        adc #>(-7)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; b6:678B STB <$11,X
        lda z:rB
        ldy #17
        sta (rX),y
        ; b6:678E STB <$29,X
        lda z:rB
        ldy #41
        sta (rX),y
        ; b6:6791 STB <$41,X
        lda z:rB
        ldy #65
        sta (rX),y
        ; b6:6794 RTS
        rts

; 네 부분짜리 애니메이션의 다음 프레임. 입력: X = 물체, -6 = 항목, -4 = 남은 프레임.
anim4_update:
        ; b6:6795 DEC <<-4,X
        tax
        clc
        lda z:rX
        adc #<(-4)
        sta z:rP
        lda z:rX+1
        adc #>(-4)
        sta z:rP+1
        txa
        lda (rP)
        dec a
        sta (rP)
        ; b6:6797 BNE b6_loc_67BA ; 이 그림 유지
        beq *+5
        jmp b6_loc_67BA
        ; b6:6799 LDU <<-6,X ; 다음 항목
        tax
        clc
        lda z:rX
        adc #<(-6)
        sta z:rP
        lda z:rX+1
        adc #>(-6)
        sta z:rP+1
        txa
        lda (rP)
        sta z:rU+1
        ldy #1
        lda (rP),y
        sta z:rU
        ; b6:679B LEAU <<5,U
        tay
        clc
        lda z:rU
        adc #5
        sta z:rU
        bcc L177_
        inc z:rU+1
L177_:
        tya
        ; b6:679D LDA <<-1,U ; 이전 항목의 프레임 수, b7 = 마지막
        tax
        clc
        lda z:rU
        adc #<(-1)
        sta z:rP
        lda z:rU+1
        adc #>(-1)
        sta z:rP+1
        txa
        lda (rP)
        ; b6:679F BPL b6_loc_67A3
        bpl b6_loc_67A3
        ; b6:67A1 LDU ,U ; 포인터를 따라간다
        lda (rU)
        sta z:rT
        ldy #1
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
b6_loc_67A3:
        ; b6:67A3 STU <<-6,X
        tax
        clc
        lda z:rX
        adc #<(-6)
        sta z:rP
        lda z:rX+1
        adc #>(-6)
        sta z:rP+1
        txa
        lda z:rU+1
        sta (rP)
        lda z:rU
        ldy #1
        sta (rP),y
        ; b6:67A5 LDD ,U ; 부분 1과 2의 코드
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; b6:67A7 STA <<-8,X
        tax
        clc
        lda z:rX
        adc #<(-8)
        sta z:rP
        lda z:rX+1
        adc #>(-8)
        sta z:rP+1
        txa
        sta (rP)
        ; b6:67A9 STB <$10,X
        lda z:rB
        ldy #16
        sta (rX),y
        ; b6:67AC LDD <<2,U ; 부분 3과 4의 코드
        ldy #3
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; b6:67AE STA <$28,X
        ldy #40
        sta (rX),y
        ; b6:67B1 STB <$40,X
        lda z:rB
        ldy #64
        sta (rX),y
        ; b6:67B4 LDB <<4,U ; 프레임 수
        ldy #4
        lda (rU),y
        sta z:rB
        ; b6:67B6 ANDB #$7F
        lda z:rB
        and #$7F
        sta z:rB
        ; b6:67B8 STB <<-4,X
        tax
        clc
        lda z:rX
        adc #<(-4)
        sta z:rP
        lda z:rX+1
        adc #>(-4)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
b6_loc_67BA:
        ; b6:67BA RTS
        rts

; 한 부분짜리 애니메이션의 항목 하나를 보여 준다. 입력: X = 물체, U = 항목(코드, 프레임 수).
anim1_set:
        ; b6:684E STU <<-6,X
        tax
        clc
        lda z:rX
        adc #<(-6)
        sta z:rP
        lda z:rX+1
        adc #>(-6)
        sta z:rP+1
        txa
        lda z:rU+1
        sta (rP)
        lda z:rU
        ldy #1
        sta (rP),y
        ; b6:6850 LDD ,U
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; b6:6852 STA <<-8,X ; 스프라이트 코드
        tax
        clc
        lda z:rX
        adc #<(-8)
        sta z:rP
        lda z:rX+1
        adc #>(-8)
        sta z:rP+1
        txa
        sta (rP)
        ; b6:6854 ANDB #$7F ; b7 = 마지막 항목
        tax
        lda z:rB
        and #$7F
        sta z:rB
        sax
        ; b6:6856 STB <<-4,X
        tax
        clc
        lda z:rX
        adc #<(-4)
        sta z:rP
        lda z:rX+1
        adc #>(-4)
        sta z:rP+1
        txa
        tax
        lda z:rB
        sta (rP)
        sax
b6_loc_6858:
        ; b6:6858 RTS
        rts

; 한 부분짜리 애니메이션의 다음 프레임. 입력: X = 물체.
anim1_update:
        ; b6:6859 DEC <<-4,X
        tax
        clc
        lda z:rX
        adc #<(-4)
        sta z:rP
        lda z:rX+1
        adc #>(-4)
        sta z:rP+1
        txa
        tax
        lda (rP)
        dec a
        sta (rP)
        sax
        ; b6:685B BNE b6_loc_6858 ; 이 그림 유지
        bne b6_loc_6858
        ; b6:685D LDU <<-6,X
        tax
        clc
        lda z:rX
        adc #<(-6)
        sta z:rP
        lda z:rX+1
        adc #>(-6)
        sta z:rP+1
        txa
        lda (rP)
        sta z:rU+1
        ldy #1
        lda (rP),y
        sta z:rU
        ; b6:685F LEAU <<2,U
        inc z:rU
        bne L178_
        inc z:rU+1
L178_:
        inc z:rU
        bne L179_
        inc z:rU+1
L179_:
        ; b6:6861 LDA <<-1,U ; 이전 항목의 프레임 수, b7 = 마지막
        tax
        clc
        lda z:rU
        adc #<(-1)
        sta z:rP
        lda z:rU+1
        adc #>(-1)
        sta z:rP+1
        txa
        lda (rP)
        ; b6:6863 BPL anim1_set
        bmi *+5
        jmp anim1_set
        ; b6:6865 LDU ,U ; 포인터를 따라간다
        lda (rU)
        sta z:rT
        ldy #1
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
        ; b6:6867 BRA anim1_set
        jmp anim1_set

; 상태 1: 오른쪽 가장자리에서 y = $2E 까지 걸어 들어온 뒤 싸움이 시작된다.
boss_walk_in:
        ; b6:6869 JSR anim4_update
        jsr anim4_update
        ; b6:686C BSR obj_add_speed
        jsr obj_add_speed
        ; b6:686E BSR boss_place_parts ; 다른 부분들, 스크롤
        jsr boss_place_parts
        ; b6:6870 LDA <<2,X ; 부분 1이 오른쪽 가장자리로 들어왔나?
        ldy #2
        lda (rX),y
        ; b6:6872 CMPA #$01
        cmp #$01
        ; b6:6874 BNE b6_loc_6890
        bne b6_loc_6890
        ; b6:6876 LDA <<-$0C,X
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
        ; b6:6878 ADDA #$12
        clc
        adc #$12
        ; b6:687A CMPA #$40 ; y가 아직 $2E 미만
        cmp #$40
        ; b6:687C BCS b6_loc_6890
        bcc b6_loc_6890
        ; b6:687E LDD #$0000 ; 동작 0, 단계 0
        stz z:rB
        lda #$00
        ; b6:6881 STD <<-$0E,X
        tax
        clc
        lda z:rX
        adc #<(-14)
        sta z:rP
        lda z:rX+1
        adc #>(-14)
        sta z:rP+1
        txa
        sta (rP)
        tax
        lda z:rB
        ldy #1
        sta (rP),y
        sax
        ; b6:6883 STA <$4F,X ; 시간 = 0
        ldy #79
        sta (rX),y
        ; b6:6886 LDD #$C040 ; 맞을 수 있음, y = $40 을 중심으로 걸어 다님
        ldx #$40
        stx z:rB
        lda #$C0
        ; b6:6889 STA <<-$10,X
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
        ; b6:688B STB <$4E,X
        lda z:rB
        ldy #78
        sta (rX),y
        ; b6:688E INC <<-$0F,X ; 상태 2
        tax
        clc
        lda z:rX
        adc #<(-15)
        sta z:rP
        lda z:rX+1
        adc #>(-15)
        sta z:rP+1
        txa
        lda (rP)
        inc a
        sta (rP)
b6_loc_6890:
        ; b6:6890 RTS
        rts

; 상태 2: 시간을 세고, 동작을 실행하고, 부분들을 배치한다.
jumper_fight:
        ; b6:6891 LDA <frame_count
        lda a:frame_count
        ; b6:6893 ANDA #$FF ; 256 프레임에 한 번
        and #$FF
        ; b6:6895 BNE b6_loc_689A
        bne b6_loc_689A
        ; b6:6897 INC <$4F,X ; 시간 + 1
        ldy #79
        lda (rX),y
        inc a
        sta (rX),y
b6_loc_689A:
        ; b6:689A LDU #jumper_action_table
        ldx #<(jumper_action_table)
        stx z:rU
        ldx #>(jumper_action_table)
        stx z:rU+1
        ; b6:689D LDA <<-$0E,X ; 동작, -2부터 5까지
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
        ; b6:689F LSLA
        asl a
        ; b6:68A0 JSR [A,U]
        tax
        inx
        inx
        inx
        inx
        jsr JT_b6_68A0

; 보스를 화면과 함께 옮기고 부분 2-4를 부분 1 둘레에 놓는다(오른쪽 그리고/또는 위로 32 픽셀).
boss_place_parts:
        ; b6:68A2 LDA <scroll_dy ; 화면의 y 이동량
        lda z:scroll_dy
        ; b6:68A4 NEGA
        eor #$FF
        inc a
        ; b6:68A5 ADDA <<-$0C,X
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        clc
        adc (rP)
        ; b6:68A7 STA <<-$0C,X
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
        ; b6:68A9 LDA <scroll_dy ; 걸어 다니는 중심점도 옮겨짐
        lda z:scroll_dy
        ; b6:68AB NEGA
        eor #$FF
        inc a
        ; b6:68AC ADDA <$4E,X
        clc
        ldy #78
        adc (rX),y
        ; b6:68AF STA <$4E,X
        ldy #78
        sta (rX),y
        ; b6:68B2 LDB <<-$0C,X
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
        sta z:rB
        ; b6:68B4 STB <$24,X ; 부분 3: 같은 y
        lda z:rB
        ldy #36
        sta (rX),y
        ; b6:68B7 SUBB #$20 ; 부분 2와 4: 오른쪽으로 32 픽셀
        lda z:rB
        sec
        sbc #$20
        sta z:rB
        ; b6:68B9 STB <<$0C,X
        lda z:rB
        ldy #12
        sta (rX),y
        ; b6:68BB STB <$3C,X
        lda z:rB
        ldy #60
        sta (rX),y
        ; b6:68BE LDA <<-$0A,X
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
        ; b6:68C0 STA <<$0E,X ; 부분 2: 같은 x
        ldy #14
        sta (rX),y
        ; b6:68C2 SUBA #$20 ; 부분 3과 4: 32 픽셀 더 높음
        sec
        sbc #$20
        ; b6:68C4 STA <$26,X
        ldy #38
        sta (rX),y
        ; b6:68C7 STA <$3E,X
        ldy #62
        sta (rX),y
        ; b6:68CA RTS
        rts

; 속도를 위치에 더한다. 입력: X = 물체.
obj_add_speed:
        ; b6:68CB LDD <<-$0C,X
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
        ; b6:68CD ADDD <<-2,X ; y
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
        ; b6:68CF STD <<-$0C,X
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
        ; b6:68D1 LDD <<-$0A,X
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
        ; b6:68D3 ADDD ,X ; x
        tax
        clc
        lda z:rB
        ldy #1
        adc (rX),y
        sta z:rB
        txa
        dey
        adc (rX),y
        ; b6:68D5 STD <<-$0A,X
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
        ; b6:68D7 RTS
        rts

; 동작 4와 5: 던지기, 단계별.
jumper_throw:
        ; b6:68E8 LDU #jumper_throw_steps
        ldx #<(jumper_throw_steps)
        stx z:rU
        ldx #>(jumper_throw_steps)
        stx z:rU+1
        ; b6:68EB LDA <<-$0D,X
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
        ; b6:68ED LSLA
        asl a
        ; b6:68EE JMP [A,U]
        tax
        jmp (T_b6_68EE,x)

; 단계 0: 몇 번 던질지.
jumper_throw_begin:
        ; b6:68F6 LDA #$10 ; 16 프레임 쉼
        lda #$10
        ; b6:68F8 STA <<5,X
        ldy #5
        sta (rX),y
        ; b6:68FA LDA #$02 ; 두 번 던짐
        lda #$02
        ; b6:68FC LDB <$2F,X
        tax
        ldy #47
        lda (rX),y
        sta z:rB
        sax
        ; b6:68FF CMPB #$14 ; 남은 내구력이 20 보다 큰가?
        ldx z:rB
        cpx #$14
        ; b6:6901 BHI b6_loc_6905
        beq L180_
        bcs b6_loc_6905
L180_:
        ; b6:6903 LDA #$03 ; 손상되었으면 세 번
        lda #$03
b6_loc_6905:
        ; b6:6905 LDB <<-$0E,X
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
        sta z:rB
        sax
        ; b6:6907 CMPB #$05 ; 동작 5
        ldx z:rB
        cpx #$05
        ; b6:6909 BNE b6_loc_690D
        bne b6_loc_690D
        ; b6:690B LDA #$03 ; 항상 세 번
        lda #$03
b6_loc_690D:
        ; b6:690D STA <<6,X
        ldy #6
        sta (rX),y
        ; b6:690F INC <<-$0D,X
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
        inc a
        sta (rP)
        ; b6:6911 RTS
        rts

; 단계 1: 쉼, 그다음 팔 동작.
jumper_throw_wait:
        ; b6:6912 DEC <<5,X
        ldy #5
        lda (rX),y
        dec a
        sta (rX),y
        ; b6:6914 BNE b6_loc_6922
        bne b6_loc_6922
        ; b6:6916 INC <<-$0D,X ; 단계 2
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
        inc a
        sta (rP)
        ; b6:6918 LDA #$20 ; 공이 손을 떠날 때까지 32 프레임
        lda #$20
        ; b6:691A STA <<5,X
        ldy #5
        sta (rX),y
        ; b6:691C LDU #boss_anim_throw
        ldx #<(boss_anim_throw)
        stx z:rU
        ldx #>(boss_anim_throw)
        stx z:rU+1
        ; b6:691F JSR anim4_start
        jsr anim4_start
b6_loc_6922:
        ; b6:6922 RTS
        rts

; 단계 2: 타이머가 다하면 던진다. 한 번 더 던지거나 걷기로 돌아간다.
jumper_throw_release:
        ; b6:6923 JSR anim4_update
        jsr anim4_update
        ; b6:6926 DEC <<5,X
        ldy #5
        lda (rX),y
        dec a
        sta (rX),y
        ; b6:6928 BNE b6_loc_6922
        bne b6_loc_6922
        ; b6:692A BSR boss_throw ; 새 물체
        jsr boss_throw
        ; b6:692C DEC <<6,X ; 남은 던지기 횟수
        ldy #6
        lda (rX),y
        dec a
        sta (rX),y
        ; b6:692E BNE b6_loc_6936
        bne b6_loc_6936
        ; b6:6930 LDD #$0000 ; 끝: 동작 0, 단계 0
        stz z:rB
        lda #$00
        ; b6:6933 STD <<-$0E,X
        tax
        clc
        lda z:rX
        adc #<(-14)
        sta z:rP
        lda z:rX+1
        adc #>(-14)
        sta z:rP+1
        txa
        sta (rP)
        lda z:rB
        ldy #1
        sta (rP),y
        ; b6:6935 RTS
        rts
b6_loc_6936:
        ; b6:6936 DEC <<-$0D,X ; 단계 1로 돌아감 ...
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
        ; b6:6938 LDA #$01 ; ... 거의 쉬지 않고
        lda #$01
        ; b6:693A STA <<5,X
        ldy #5
        sta (rX),y
        ; b6:693C RTS
        rts

; 보스가 던지는 공을 적탄 목록(X = $1540, 12 개 중 앞 8개)에 만든다. 입력: X = 보스.
; 유형 9 = 원반이 되는 가시 공. 유형 $0A = 동작이 5일 때 셋 중 하나. 출력: C = 1이면 U = 물체, 빈 슬롯이 없으면 C = 0.
boss_throw:
        ; b6:693D LDU #enemy_shots
        ldx #<(enemy_shots)
        stx z:rU
        ldx #>(enemy_shots)
        stx z:rU+1
        ; b6:6940 LDA #$08 ; 슬롯 8개
        lda #$08
b6_loc_6942:
        ; b6:6942 LDB <<-$10,U
        tax
        clc
        lda z:rU
        adc #<(-16)
        sta z:rP
        lda z:rU+1
        adc #>(-16)
        sta z:rP+1
        txa
        tax
        lda (rP)
        sta z:rB
        sax
        ; b6:6944 BNE b6_loc_6985 ; 사용 중
        beq *+5
        jmp b6_loc_6985
        ; b6:6946 LDY #$0900 ; 유형 9, 상태 0
        stz z:rY
        ldx #$09
        stx z:rY+1
        ; b6:694A LDB <<-$0E,X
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
        sta z:rB
        ; b6:694C CMPB #$05 ; 동작 5인가?
        ldx z:rB
        cpx #$05
        ; b6:694E BNE b6_loc_6959
        bne b6_loc_6959
        ; b6:6950 LDA <<6,X
        ldy #6
        lda (rX),y
        ; b6:6952 DECA  ; 던지기 번호, 2-0: 속도를 고름
        dec a
        ; b6:6953 STA <<-$0D,U
        tax
        clc
        lda z:rU
        adc #<(-13)
        sta z:rP
        lda z:rU+1
        adc #>(-13)
        sta z:rP+1
        txa
        sta (rP)
        ; b6:6955 LDY #$0A00 ; 유형 $0A
        stz z:rY
        ldx #$0A
        stx z:rY+1
b6_loc_6959:
        ; b6:6959 STY <<-$0F,U
        tax
        clc
        lda z:rU
        adc #<(-15)
        sta z:rP
        lda z:rU+1
        adc #>(-15)
        sta z:rP+1
        txa
        lda z:rY+1
        sta (rP)
        lda z:rY
        ldy #1
        sta (rP),y
        ; b6:695C LDA <<-$0C,X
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
        ; b6:695E ADDA #$18 ; 손: 왼쪽으로 24 픽셀
        clc
        adc #$18
        ; b6:6960 STA <<-$0C,U
        tax
        clc
        lda z:rU
        adc #<(-12)
        sta z:rP
        lda z:rU+1
        adc #>(-12)
        sta z:rP+1
        txa
        sta (rP)
        ; b6:6962 LDA <<-$0A,X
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
        ; b6:6964 ADDA #$F8 ; 위로 8 픽셀
        clc
        adc #$F8
        ; b6:6966 STA <<-$0A,U
        tax
        clc
        lda z:rU
        adc #<(-10)
        sta z:rP
        lda z:rU+1
        adc #>(-10)
        sta z:rP+1
        txa
        sta (rP)
        ; b6:6968 LDA #$C0 ; 활성, 맞을 수 있음
        lda #$C0
        ; b6:696A STA <<-$10,U
        tax
        clc
        lda z:rU
        adc #<(-16)
        sta z:rP
        lda z:rU+1
        adc #>(-16)
        sta z:rP+1
        txa
        sta (rP)
        ; b6:696C LDD #$4002 ; 속성 $40, 색 2
        ldx #$02
        stx z:rB
        lda #$40
        ; b6:696F STA <<3,U
        ldy #3
        sta (rU),y
        ; b6:6971 STB <<-7,U
        tax
        clc
        lda z:rU
        adc #<(-7)
        sta z:rP
        lda z:rU+1
        adc #>(-7)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; b6:6973 LDA #$04 ; 크기
        lda #$04
        ; b6:6975 STA <<4,U
        ldy #4
        sta (rU),y
        ; b6:6977 PSHS U,X ; anim1_set 은 물체를 X로 받음
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ; b6:6979 TFR U,X
        ldx z:rU
        stx z:rX
        ldx z:rU+1
        stx z:rX+1
        ; b6:697B LDU #disc_anim_down
        ldx #<(disc_anim_down)
        stx z:rU
        ldx #>(disc_anim_down)
        stx z:rU+1
        ; b6:697E JSR anim1_set
        jsr anim1_set
        ; b6:6981 PULS X,U
        plx
        stx z:rX+1
        plx
        stx z:rX
        plx
        stx z:rU+1
        plx
        stx z:rU
        ; b6:6983 COMA  ; C = 1: 만듦
        eor #$FF
        sec
        ; b6:6984 RTS
        rts
b6_loc_6985:
        ; b6:6985 LEAU <$18,U ; 다음 슬롯
        tay
        clc
        lda z:rU
        adc #24
        sta z:rU
        bcc L181_
        inc z:rU+1
L181_:
        tya
        ; b6:6988 DECA
        dec a
        ; b6:6989 BNE b6_loc_6942
        beq *+5
        jmp b6_loc_6942
        ; b6:698B CLRA  ; C = 0: 모두 사용 중. 관찰되지 않음: 늘 빈 슬롯이 있었음
        cla
        clc
        ; b6:698C RTS
        rts

; 동작 0: 왔다 갔다 걷기, 단계별.
jumper_walk:
        ; b6:698D LDU #jumper_walk_steps
        ldx #<(jumper_walk_steps)
        stx z:rU
        ldx #>(jumper_walk_steps)
        stx z:rU+1
        ; b6:6990 LDA <<-$0D,X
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
        ; b6:6992 LSLA
        asl a
        ; b6:6993 JMP [A,U]
        tax
        jmp (T_b6_6993,x)

; 단계 0: 방향과 다음 던지기까지의 시간.
jumper_walk_begin:
        ; b6:6999 INC <<-$0D,X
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
        inc a
        sta (rP)
        ; b6:699B JSR jumper_walk_start ; 왼쪽으로
        jsr jumper_walk_start
        ; b6:699E LDA <<-$0C,X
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
        ; b6:69A0 CMPA #$48 ; 이미 y = $48 보다 왼쪽인가?
        cmp #$48
        ; b6:69A2 BCS b6_loc_69AD
        bcc b6_loc_69AD
        ; b6:69A4 LDD <<-2,X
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
        ; b6:69A6 COMA  ; 그러면 오른쪽으로: 속도의 부호를 바꿈
        eor #$FF
        ; b6:69A7 COMB
        tax
        lda z:rB
        eor #$FF
        sta z:rB
        sax
        ; b6:69A8 ADDD #$0001
        tax
        clc
        lda z:rB
        adc #$01
        sta z:rB
        txa
        adc #$00
        ; b6:69AB STD <<-2,X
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
b6_loc_69AD:
        ; b6:69AD BSR jumper_random_time
        jsr jumper_random_time
        ; b6:69AF LDB <$2F,X ; 남은 내구력
        tax
        ldy #47
        lda (rX),y
        sta z:rB
        sax
        ; b6:69B2 ANDB #$F0
        tax
        lda z:rB
        and #$F0
        sta z:rB
        sax
        ; b6:69B4 BNE b6_loc_69C0 ; 16 이상: 시간 유지
        bne b6_loc_69C0
        ; b6:69B6 LSRA  ; 손상됨: 시간의 절반
        lsr a
        ; b6:69B7 CMPA #$0C
        cmp #$0C
        ; b6:69B9 BHI b6_loc_69C0 ; BUG: 반으로 줄인 시간은 비교만 하고 저장하지 않음. 관찰: 내구력이 10 남아도 쉬는 시간은 58, 68, 92, 122 그대로. 분기는 STA로 가야 함(22 02)
        beq L182_
        bcs b6_loc_69C0
L182_:
        ; b6:69BB LDA #$0C ; 최소 12 프레임
        lda #$0C
        ; b6:69BD STA <$1A,X
        ldy #26
        sta (rX),y
b6_loc_69C0:
        ; b6:69C0 RTS
        rts

; 다음 던지기까지의 무작위 시간. 출력: A = +$1A = 0-127 프레임.
jumper_random_time:
        ; b6:69C1 LDA <$2C,X
        ldy #44
        lda (rX),y
        ; b6:69C4 LSLA  ; r = 3 * r + $5D
        asl a
        ; b6:69C5 ADDA <$2C,X
        clc
        ldy #44
        adc (rX),y
        ; b6:69C8 ADDA #$5D
        clc
        adc #$5D
        ; b6:69CA STA <$2C,X
        ldy #44
        sta (rX),y
        ; b6:69CD LSRA  ; 그 절반
        lsr a
        ; b6:69CE STA <$1A,X
        ldy #26
        sta (rX),y
b6_loc_69D1:
        ; b6:69D1 RTS
        rts

; 단계 1: 걸으며 플레이어와 탄을 피하고, 시간이 다하면 던진다.
jumper_walk_step:
        ; b6:69D2 JSR jumper_pace
        jsr jumper_pace
        ; b6:69D5 LDA <$4F,X
        ldy #79
        lda (rX),y
        ; b6:69D8 CMPA #$09 ; 10 * 256 프레임이 지나면 싸우지 않고 떠남
        cmp #$09
        ; b6:69DA BHI b6_loc_69D1
        beq L183_
        bcs b6_loc_69D1
L183_:
        ; b6:69DC LDA p1_state ; 플레이어가 맞는 중
        lda a:p1_state
        ; b6:69DF ORA p2_state
        ora a:p2_state
        ; b6:69E2 BMI b6_loc_69D1
        bmi b6_loc_69D1
        ; b6:69E4 LDA p1_blink ; 플레이어가 깜박이는 중
        lda a:p1_blink
        ; b6:69E7 ORA p2_blink
        ora a:p2_blink
        ; b6:69EA BNE b6_loc_69D1
        bne b6_loc_69D1
        ; b6:69EC LDA <players_active ; 두 플레이어인가?
        lda a:players_active
        ; b6:69EE CMPA #$03
        cmp #$03
        ; b6:69F0 BEQ b6_loc_6A02
        beq b6_loc_6A02
        ; b6:69F2 LDA p1_weapon ; 더 좋은 무기를 가진 플레이어가 있나? (비트 0은 치지 않음)
        lda a:p1_weapon
        ; b6:69F5 ANDA #$FE
        and #$FE
        ; b6:69F7 STA <tmp54
        sta z:tmp54
        ; b6:69F9 LDA p2_weapon
        lda a:p2_weapon
        ; b6:69FC ANDA #$FE
        and #$FE
        ; b6:69FE ORA <tmp54
        ora z:tmp54
        ; b6:6A00 BEQ b6_loc_6A05 ; 보통 무기뿐
        beq b6_loc_6A05
b6_loc_6A02:
        ; b6:6A02 CLRA  ; 0 = 강한 상대
        cla
        ; b6:6A03 BRA b6_loc_6A0F
        bra b6_loc_6A0F
b6_loc_6A05:
        ; b6:6A05 LDA <$2F,X ; 남은 내구력의 비트 4를 비트 1로 옮긴 것
        ldy #47
        lda (rX),y
        ; b6:6A08 LSRA
        lsr a
        ; b6:6A09 LSRA
        lsr a
        ; b6:6A0A LSRA
        lsr a
        ; b6:6A0B ANDA #$02
        and #$02
        ; b6:6A0D BNE b6_loc_6A17 ; 약한 플레이어이고 내구력이 16-31 남음: 피하지 않음(어려운 설정에서 가능한 32-34 는 피함)
        bne b6_loc_6A17
b6_loc_6A0F:
        ; b6:6A0F PSHS A ; A = jumper_choose_table 의 인덱스
        pha
        ; b6:6A11 BSR jumper_dodge
        jsr jumper_dodge
        ; b6:6A13 PULS A
        pla
        ; b6:6A15 BCS b6_loc_69D1 ; 피함, 동작은 이미 정해짐
        bcs b6_loc_69D1
b6_loc_6A17:
        ; b6:6A17 DEC <$1A,X ; 다음 던지기까지의 프레임
        ldy #26
        tax
        lda (rX),y
        dec a
        sta (rX),y
        sax
        ; b6:6A1A BNE b6_loc_69D1
        bne b6_loc_69D1
        ; b6:6A1C LDU #jumper_choose_table
        ldx #<(jumper_choose_table)
        stx z:rU
        ldx #>(jumper_choose_table)
        stx z:rU+1
        ; b6:6A1F JMP [A,U]
        tax
        jmp (T_b6_6A1F,x)

; 피한다. 출력: 새 동작을 골랐으면 C = 1.
jumper_dodge:
        ; b6:6A25 LDA <frame_count ; 4프레임마다:
        lda a:frame_count
        ; b6:6A27 ANDA #$03
        and #$03
        ; b6:6A29 BNE b6_loc_6A2F
        bne b6_loc_6A2F
        ; b6:6A2B BSR jumper_player_near ; 가까이에 플레이어가 있나?
        jsr jumper_player_near
        ; b6:6A2D BCS b6_loc_6A6A
        bcc *+5
        jmp b6_loc_6A6A
b6_loc_6A2F:
        ; b6:6A2F LDY #p1_shots ; 플레이어 1의 탄 ...
        ldx #<(p1_shots)
        stx z:rY
        ldx #>(p1_shots)
        stx z:rY+1
        ; b6:6A33 LDB #$03 ; ... 앞의 세 슬롯만
        ldx #$03
        stx z:rB
b6_loc_6A35:
        ; b6:6A35 LDA <<-$10,Y ; 탄 없음
        tax
        clc
        lda z:rY
        adc #<(-16)
        sta z:rP
        lda z:rY+1
        adc #>(-16)
        sta z:rP+1
        txa
        lda (rP)
        ; b6:6A37 BEQ b6_loc_6A6B
        bne *+5
        jmp b6_loc_6A6B
        ; b6:6A39 LDA <<-$0C,Y
        tax
        clc
        lda z:rY
        adc #<(-12)
        sta z:rP
        lda z:rY+1
        adc #>(-12)
        sta z:rP+1
        txa
        lda (rP)
        ; b6:6A3B SUBA <<-$0C,X ; y 거리
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        sec
        sbc (rP)
        ; b6:6A3D ADDA #$40
        clc
        adc #$40
        ; b6:6A3F CMPA #$81
        cmp #$81
        ; b6:6A41 BHI b6_loc_6A6B ; 64 픽셀 초과
        beq L184_
        bcs b6_loc_6A6B
L184_:
        ; b6:6A43 LDA <<-$0A,Y
        tax
        clc
        lda z:rY
        adc #<(-10)
        sta z:rP
        lda z:rY+1
        adc #>(-10)
        sta z:rP+1
        txa
        lda (rP)
        ; b6:6A45 SUBA <<-$0A,X ; x 거리
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        sec
        sbc (rP)
        ; b6:6A47 ADDA #$28
        clc
        adc #$28
        ; b6:6A49 CMPA #$51
        cmp #$51
        ; b6:6A4B BHI b6_loc_6A6B ; 40 픽셀 초과
        beq L185_
        bcs b6_loc_6A6B
L185_:
        ; b6:6A4D INC <$1F,X
        ldy #31
        lda (rX),y
        inc a
        sta (rX),y
        ; b6:6A50 LDA <$1F,X ; 4번에 한 번은 점프 대신 던짐
        ldy #31
        lda (rX),y
        ; b6:6A53 ANDA #$03
        and #$03
        ; b6:6A55 BNE b6_loc_6A64
        bne b6_loc_6A64
        ; b6:6A57 TST <$39,X ; 변형
        ldy #57
        lda (rX),y
        ; b6:6A5A BNE b6_loc_6A60
        bne b6_loc_6A60
        ; b6:6A5C LDA #$04 ; 변형 0: 원반
        lda #$04
        ; b6:6A5E BRA b6_loc_6A66
        bra b6_loc_6A66
b6_loc_6A60:
        ; b6:6A60 LDA #$05 ; 변형 2: 한꺼번에 세 개. 관찰되지 않음: 변형 2의 4번째마다의 회피
        lda #$05
        ; b6:6A62 BRA b6_loc_6A66
        bra b6_loc_6A66
b6_loc_6A64:
        ; b6:6A64 LDA #$01 ; 제자리에서 위로 점프
        lda #$01
b6_loc_6A66:
        ; b6:6A66 CLRB  ; 단계 0
        stz z:rB
        ; b6:6A67 STD <<-$0E,X
        tax
        clc
        lda z:rX
        adc #<(-14)
        sta z:rP
        lda z:rX+1
        adc #>(-14)
        sta z:rP+1
        txa
        sta (rP)
        tax
        lda z:rB
        ldy #1
        sta (rP),y
        sax
        ; b6:6A69 COMA  ; C = 1
        eor #$FF
        sec
b6_loc_6A6A:
        ; b6:6A6A RTS
        rts
b6_loc_6A6B:
        ; b6:6A6B LEAY <$18,Y ; 다음 탄
        tay
        clc
        lda z:rY
        adc #24
        sta z:rY
        bcc L186_
        inc z:rY+1
L186_:
        tya
        ; b6:6A6E DECB
        dec z:rB
        ; b6:6A6F BNE b6_loc_6A35
        beq *+5
        jmp b6_loc_6A35
        ; b6:6A71 CLRA
        cla
        clc
        ; b6:6A72 RTS
        rts

; 시간이 다함, 약한 상대: 원반, 변형 2는 가끔 한꺼번에 세 개.
jumper_choose_weak:
        ; b6:6A73 LDA #$04 ; 원반
        lda #$04
        ; b6:6A75 TST <$39,X
        ldy #57
        tax
        lda (rX),y
        sax
        ; b6:6A78 BEQ jumper_set_action
        beq jumper_set_action
        ; b6:6A7A INC <$2B,X
        ldy #43
        tax
        lda (rX),y
        inc a
        sta (rX),y
        sax
        ; b6:6A7D ANDB <$2B,X ; BUG: B를 불러오지 않음: jumper_pace 에서 남은 값(전환점까지의 거리 + 4, 또는 방향을 바꾼 뒤에는 $40 / $C0). 관찰: 8번 던지는 중 공 세 개가 1번과 3번
        tax
        lda z:rB
        ldy #43
        and (rX),y
        sta z:rB
        sax
        ; b6:6A80 BNE jumper_set_action
        bne jumper_set_action
        ; b6:6A82 LDA #$05 ; 한꺼번에 세 개
        lda #$05

; 새 동작. 입력: X = 보스, A = 동작.
jumper_set_action:
        ; b6:6A84 CLRB  ; 단계 0
        stz z:rB
        ; b6:6A85 STD <<-$0E,X
        tax
        clc
        lda z:rX
        adc #<(-14)
        sta z:rP
        lda z:rX+1
        adc #>(-14)
        sta z:rP+1
        txa
        sta (rP)
        tax
        lda z:rB
        ldy #1
        sta (rP),y
        sax
        ; b6:6A87 RTS
        rts

; 시간이 다함, 강한 상대: 플레이어가 가까우면 점프, 아니면 던진다.
jumper_choose_strong:
        ; b6:6A88 BSR jumper_player_near
        jsr jumper_player_near
        ; b6:6A8A BCS b6_loc_6AC9 ; 이미 점프함
        bcc *+5
        jmp b6_loc_6AC9
        ; b6:6A8C TST <$39,X
        ldy #57
        lda (rX),y
        ; b6:6A8F BEQ b6_loc_6A9F
        beq b6_loc_6A9F
        ; b6:6A91 INC <$35,X ; 변형 2: 던진 횟수를 센다
        ldy #53
        lda (rX),y
        inc a
        sta (rX),y
        ; b6:6A94 LDA <$35,X
        ldy #53
        lda (rX),y
        ; b6:6A97 BITA #$03 ; 4번째마다
        bit #$03
        ; b6:6A99 BNE b6_loc_6A9F
        bne b6_loc_6A9F
        ; b6:6A9B LDA #$05 ; 한꺼번에 세 개
        lda #$05
        ; b6:6A9D BRA jumper_set_action
        bra jumper_set_action
b6_loc_6A9F:
        ; b6:6A9F LDA #$04 ; 원반
        lda #$04
        ; b6:6AA1 BRA jumper_set_action
        bra jumper_set_action

; 땅에 있는 플레이어가 72 픽셀 안에 있으면 앞으로 점프한다. 출력: 점프하면 C = 1.
jumper_player_near:
        ; b6:6AA3 LDU #p1_rec ; 플레이어 1
        ldx #<(p1_rec)
        stx z:rU
        ldx #>(p1_rec)
        stx z:rU+1
        ; b6:6AA6 LDB #$02
        ldx #$02
        stx z:rB
b6_loc_6AA8:
        ; b6:6AA8 LDA <<-$10,U ; 없음
        tax
        clc
        lda z:rU
        adc #<(-16)
        sta z:rP
        lda z:rU+1
        adc #>(-16)
        sta z:rP+1
        txa
        lda (rP)
        ; b6:6AAA BEQ b6_loc_6AC2
        beq b6_loc_6AC2
        ; b6:6AAC LDA <<-$0C,U
        tax
        clc
        lda z:rU
        adc #<(-12)
        sta z:rP
        lda z:rU+1
        adc #>(-12)
        sta z:rP+1
        txa
        lda (rP)
        ; b6:6AAE SUBA <<-$0C,X ; y 거리
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        sec
        sbc (rP)
        ; b6:6AB0 ADDA #$48
        clc
        adc #$48
        ; b6:6AB2 CMPA #$91
        cmp #$91
        ; b6:6AB4 BHI b6_loc_6AC2 ; 너무 멀다
        beq L187_
        bcs b6_loc_6AC2
L187_:
        ; b6:6AB6 LDA <<-$0F,U ; 공중의 플레이어는 치지 않음
        tax
        clc
        lda z:rU
        adc #<(-15)
        sta z:rP
        lda z:rU+1
        adc #>(-15)
        sta z:rP+1
        txa
        lda (rP)
        ; b6:6AB8 CMPA #$01
        cmp #$01
        ; b6:6ABA BEQ b6_loc_6AC2
        beq b6_loc_6AC2
        ; b6:6ABC LDA #$03 ; 동작 3: 플레이어를 넘어 왼쪽으로
        lda #$03
        ; b6:6ABE BSR jumper_set_action
        jsr jumper_set_action
        ; b6:6AC0 COMA
        eor #$FF
        sec
        ; b6:6AC1 RTS
        rts
b6_loc_6AC2:
        ; b6:6AC2 LDU #p2_rec ; 플레이어 2
        ldx #<(p2_rec)
        stx z:rU
        ldx #>(p2_rec)
        stx z:rU+1
        ; b6:6AC5 DECB
        dec z:rB
        ; b6:6AC6 BNE b6_loc_6AA8
        bne b6_loc_6AA8
        ; b6:6AC8 CLRA  ; C = 0
        cla
        clc
b6_loc_6AC9:
        ; b6:6AC9 RTS
        rts

; y0 - 22 와 y0 + 22 사이를 걷는다(y0 = +$4E). 시간이 다하면 왼쪽으로 떠난다.
jumper_pace:
        ; b6:6ACA JSR anim4_update
        jsr anim4_update
        ; b6:6ACD LDA <$4F,X
        ldy #79
        lda (rX),y
        ; b6:6AD0 CMPA #$09 ; 10 * 256 프레임이 지남
        cmp #$09
        ; b6:6AD2 BHI b6_loc_6AFA
        beq L188_
        bcc *+5
        jmp b6_loc_6AFA
L188_:
        ; b6:6AD4 JSR obj_add_speed
        jsr obj_add_speed
        ; b6:6AD7 LDB #$16 ; 전환점의 거리
        ldx #$16
        stx z:rB
        ; b6:6AD9 LDA <<-2,X ; 왼쪽으로 걷는 중인가?
        tax
        clc
        lda z:rX
        adc #<(-2)
        sta z:rP
        lda z:rX+1
        adc #>(-2)
        sta z:rP+1
        txa
        lda (rP)
        ; b6:6ADB BPL b6_loc_6AE5
        bpl b6_loc_6AE5
        ; b6:6ADD LDB <<-$0C,X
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
        sta z:rB
        ; b6:6ADF CMPB #$23 ; 오른쪽 가장자리에 너무 가까움: 바로 방향을 바꿈
        ldx z:rB
        cpx #$23
        ; b6:6AE1 BCS b6_loc_6AF0
        bcc b6_loc_6AF0
        ; b6:6AE3 LDB #$EA ; 오른쪽 전환점: -22
        ldx #$EA
        stx z:rB
b6_loc_6AE5:
        ; b6:6AE5 ADDB <$4E,X ; 전환점
        lda z:rB
        clc
        ldy #78
        adc (rX),y
        sta z:rB
        ; b6:6AE8 SUBB <<-$0C,X ; 거기까지의 거리
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        lda z:rB
        sec
        sbc (rP)
        sta z:rB
        ; b6:6AEA ADDB #$04
        lda z:rB
        clc
        adc #$04
        sta z:rB
        ; b6:6AEC CMPB #$09
        ldx z:rB
        cpx #$09
        ; b6:6AEE BHI b6_loc_6AF9 ; 4 픽셀 안이 아님
        beq L189_
        bcs b6_loc_6AF9
L189_:
b6_loc_6AF0:
        ; b6:6AF0 LDD <<-2,X ; 방향을 바꿈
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
        ; b6:6AF2 COMA
        eor #$FF
        ; b6:6AF3 COMB
        tax
        lda z:rB
        eor #$FF
        sta z:rB
        sax
        ; b6:6AF4 ADDD #$0001
        tax
        clc
        lda z:rB
        adc #$01
        sta z:rB
        txa
        adc #$00
        ; b6:6AF7 STD <<-2,X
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
b6_loc_6AF9:
        ; b6:6AF9 RTS
        rts
b6_loc_6AFA:
        ; b6:6AFA LDD #$0120 ; 프레임당 1.125 픽셀로 떠남
        ldx #$20
        stx z:rB
        lda #$01
        ; b6:6AFD STD <<-2,X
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
        ; b6:6AFF JMP obj_add_speed
        jmp obj_add_speed

; 동작 1-3: 점프, 단계별.
jumper_jump:
        ; b6:6B02 LDU #jumper_jump_steps
        ldx #<(jumper_jump_steps)
        stx z:rU
        ldx #>(jumper_jump_steps)
        stx z:rU+1
        ; b6:6B05 LDA <<-$0D,X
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
        ; b6:6B07 LSLA
        asl a
        ; b6:6B08 JMP [A,U]
        tax
        jmp (T_b6_6B08,x)

; 단계 0: 웅크림, 동작별 속도.
jumper_jump_begin:
        ; b6:6B14 LDU #boss_anim_crouch
        ldx #<(boss_anim_crouch)
        stx z:rU
        ldx #>(boss_anim_crouch)
        stx z:rU+1
        ; b6:6B17 JSR anim4_start
        jsr anim4_start
        ; b6:6B1A LDA <<-$0E,X ; 동작 1-3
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
        ; b6:6B1C DECA
        dec a
        ; b6:6B1D LSLA
        asl a
        ; b6:6B1E LSLA
        asl a
        ; b6:6B1F LDU #jumper_jump_speeds
        ldx #<(jumper_jump_speeds)
        stx z:rU
        ldx #>(jumper_jump_speeds)
        stx z:rU+1
        ; b6:6B22 LEAU A,U
        clx
        tay
        bpl L190_
        dex
L190_:
        clc
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
        ; b6:6B24 LDD ,U
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; b6:6B26 STD <<-2,X ; y 속도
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
        ; b6:6B28 LDD <<2,U
        ldy #3
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; b6:6B2A STD ,X ; x 속도
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
        ; b6:6B2C LDA #$06 ; 6프레임 동안 웅크림
        lda #$06
        ; b6:6B2E STA <<5,X
        ldy #5
        sta (rX),y
        ; b6:6B30 INC <<-$0D,X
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
        inc a
        sta (rP)
        ; b6:6B32 RTS
        rts

; 단계 1: 기다렸다가 뛰어오른다.
jumper_jump_takeoff:
        ; b6:6B3F DEC <<5,X
        ldy #5
        lda (rX),y
        dec a
        sta (rX),y
        ; b6:6B41 BNE b6_loc_6B80
        beq *+5
        jmp b6_loc_6B80
        ; b6:6B43 INC <<-$0D,X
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
        inc a
        sta (rP)
        ; b6:6B45 LDU #boss_anim_air
        ldx #<(boss_anim_air)
        stx z:rU
        ldx #>(boss_anim_air)
        stx z:rU+1
        ; b6:6B48 JMP anim4_start
        jmp anim4_start

; 단계 2: 공중. 변형 2는 손상되었으면 가장 높은 곳에서 던진다.
jumper_jump_air:
        ; b6:6B4B LDD ,X
        ldy #1
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b6:6B4D ADDD #$002C ; 중력
        tax
        clc
        lda z:rB
        adc #$2C
        sta z:rB
        txa
        adc #$00
        ; b6:6B50 STD ,X
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
        ; b6:6B52 JSR obj_add_speed
        jsr obj_add_speed
        ; b6:6B55 JSR anim4_update
        jsr anim4_update
        ; b6:6B58 LDA ,X
        lda (rX)
        ; b6:6B5A BMI b6_loc_6B80 ; 아직 올라가는 중
        bmi b6_loc_6B80
        ; b6:6B5C TST <$39,X ; 변형 0은 공중에서 던지지 않음
        ldy #57
        lda (rX),y
        ; b6:6B5F BEQ b6_loc_6B6E
        beq b6_loc_6B6E
        ; b6:6B61 LDA <<-$0E,X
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
        ; b6:6B63 CMPA #$01 ; 제자리에서 위로 점프할 때만
        cmp #$01
        ; b6:6B65 BNE b6_loc_6B6E
        bne b6_loc_6B6E
        ; b6:6B67 LDA <$2F,X ; 남은 내구력
        ldy #47
        lda (rX),y
        ; b6:6B6A ANDA #$F0
        and #$F0
        ; b6:6B6C BEQ jumper_air_throw ; 16 미만
        beq jumper_air_throw
b6_loc_6B6E:
        ; b6:6B6E LDA <<-$0A,X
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
        ; b6:6B70 CMPA #$70 ; 땅은 x = $70
        cmp #$70
        ; b6:6B72 BCS b6_loc_6B80
        bcc b6_loc_6B80

; 착지: 6프레임 동안 웅크림, 단계 + 1.
jumper_land:
        ; b6:6B74 LDU #boss_anim_crouch
        ldx #<(boss_anim_crouch)
        stx z:rU
        ldx #>(boss_anim_crouch)
        stx z:rU+1
        ; b6:6B77 JSR anim4_start
        jsr anim4_start
        ; b6:6B7A LDA #$06 ; 프레임 수
        lda #$06
        ; b6:6B7C STA <<5,X
        ldy #5
        sta (rX),y
        ; b6:6B7E INC <<-$0D,X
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
        inc a
        sta (rP)
b6_loc_6B80:
        ; b6:6B80 RTS
        rts

; 공중에서 더 가까운 플레이어에게 공 하나(유형 $0B)를 던진다.
jumper_air_throw:
        ; b6:6B81 LDU #boss_anim_air_throw
        ldx #<(boss_anim_air_throw)
        stx z:rU
        ldx #>(boss_anim_air_throw)
        stx z:rU+1
        ; b6:6B84 JSR anim4_start
        jsr anim4_start
        ; b6:6B87 LDA #$04 ; 단계 4: 던진 뒤 낙하
        lda #$04
        ; b6:6B89 STA <<-$0D,X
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
        ; b6:6B8B JSR boss_throw ; BUG: C를 검사하지 않음. 빈 슬롯이 없으면 U는 9번째 슬롯($1600)이고 그 유형과 속도가 바뀐다. 강제로 시험: 공이 사라질 뿐 다른 일은 없음. 강제하지 않고는 관찰되지 않음
        jsr boss_throw
        ; b6:6B8E LDD #$0B00 ; 유형 $0B, 상태 0
        stz z:rB
        lda #$0B
        ; b6:6B91 STD <<-$0F,U
        tax
        clc
        lda z:rU
        adc #<(-15)
        sta z:rP
        lda z:rU+1
        adc #>(-15)
        sta z:rP+1
        txa
        sta (rP)
        lda z:rB
        ldy #1
        sta (rP),y
        ; b6:6B93 LDA p1_obj ; 플레이어 1 활성?
        lda a:p1_obj
        ; b6:6B96 CMPA #$C0
        cmp #$C0
        ; b6:6B98 BCS b6_loc_6BBB
        bcc b6_loc_6BBB
        ; b6:6B9A LDA p1_pos_h
        lda a:p1_pos_h
        ; b6:6B9D SUBA <<-$0C,X
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        sec
        sbc (rP)
        ; b6:6B9F BCS b6_loc_6BBB ; 플레이어 1이 보스 뒤에 있음
        bcc b6_loc_6BBB
        ; b6:6BA1 STA <tmp54 ; 플레이어 1의 거리
        sta z:tmp54
        ; b6:6BA3 LDB p2_obj ; 플레이어 2 활성?
        ldx a:p2_obj
        stx z:rB
        ; b6:6BA6 CMPB #$C0
        ldx z:rB
        cpx #$C0
        ; b6:6BA8 BCS b6_loc_6BB5
        bcc b6_loc_6BB5
        ; b6:6BAA LDB p2_pos_h ; 두 플레이어 모두 보스 앞: 가까운 쪽이 표적(위치를 고정해 관찰)
        ldx a:p2_pos_h
        stx z:rB
        ; b6:6BAD SUBB <<-$0C,X
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        lda z:rB
        sec
        sbc (rP)
        sta z:rB
        ; b6:6BAF BCS b6_loc_6BB5 ; 보스 뒤에 있음
        bcc b6_loc_6BB5
        ; b6:6BB1 CMPB <tmp54
        ldx z:rB
        cpx z:tmp54
        ; b6:6BB3 BCS b6_loc_6BC9 ; 플레이어 2가 더 가까움
        bcc b6_loc_6BC9
b6_loc_6BB5:
        ; b6:6BB5 LDY #p1_rec ; 플레이어 1을 조준
        ldx #<(p1_rec)
        stx z:rY
        ldx #>(p1_rec)
        stx z:rY+1
        ; b6:6BB9 BRA b6_loc_6BD5
        bra b6_loc_6BD5
b6_loc_6BBB:
        ; b6:6BBB LDA p2_obj ; 플레이어 2만 가능
        lda a:p2_obj
        ; b6:6BBE CMPA #$C0
        cmp #$C0
        ; b6:6BC0 BCS b6_loc_6BCF
        bcc b6_loc_6BCF
        ; b6:6BC2 LDA p2_pos_h ; 플레이어 1은 보스 뒤이거나 활동하지 않고, 플레이어 2는 앞(위치를 $6B93 에서 설정해 관찰)
        lda a:p2_pos_h
        ; b6:6BC5 SUBA <<-$0C,X
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        sec
        sbc (rP)
        ; b6:6BC7 BCS b6_loc_6BCF ; 역시 보스 뒤에 있음
        bcc b6_loc_6BCF
b6_loc_6BC9:
        ; b6:6BC9 LDY #p2_rec ; 플레이어 2을 조준
        ldx #<(p2_rec)
        stx z:rY
        ldx #>(p2_rec)
        stx z:rY+1
        ; b6:6BCD BRA b6_loc_6BD5
        bra b6_loc_6BD5
b6_loc_6BCF:
        ; b6:6BCF LDD #$B080 ; 아무도 없음: 고정된 점, y = $B0, x = $80
        ldx #$80
        stx z:rB
        lda #$B0
        ; b6:6BD2 STD <<-2,U ; 유형 $0B 의 표적, $B6FD 가 사용
        tax
        clc
        lda z:rU
        adc #<(-2)
        sta z:rP
        lda z:rU+1
        adc #>(-2)
        sta z:rP+1
        txa
        sta (rP)
        lda z:rB
        ldy #1
        sta (rP),y
        ; b6:6BD4 RTS
        rts
b6_loc_6BD5:
        ; b6:6BD5 LDA <<-$0C,Y ; 플레이어의 y
        tax
        clc
        lda z:rY
        adc #<(-12)
        sta z:rP
        lda z:rY+1
        adc #>(-12)
        sta z:rP+1
        txa
        lda (rP)
        ; b6:6BD7 ADDA #$0F
        clc
        adc #$0F
        ; b6:6BD9 STA <<-2,U
        tax
        clc
        lda z:rU
        adc #<(-2)
        sta z:rP
        lda z:rU+1
        adc #>(-2)
        sta z:rP+1
        txa
        sta (rP)
        ; b6:6BDB LDB #$78 ; 표적의 x: 땅 근처
        ldx #$78
        stx z:rB
        ; b6:6BDD LDA <<-$0F,Y ; 플레이어가 공중에 있나?
        tax
        clc
        lda z:rY
        adc #<(-15)
        sta z:rP
        lda z:rY+1
        adc #>(-15)
        sta z:rP+1
        txa
        lda (rP)
        ; b6:6BDF CMPA #$01
        cmp #$01
        ; b6:6BE1 BNE b6_loc_6BEE
        bne b6_loc_6BEE
        ; b6:6BE3 INC <$2A,X ; 이런 던지기를 센다
        ldy #42
        lda (rX),y
        inc a
        sta (rX),y
        ; b6:6BE6 LDA <$2A,X
        ldy #42
        lda (rX),y
        ; b6:6BE9 LSRA
        lsr a
        ; b6:6BEA BEQ b6_loc_6BEE ; 첫 번째는 그래도 땅을 조준
        beq b6_loc_6BEE
        ; b6:6BEC LDB #$60 ; 그 뒤로는 24 픽셀 더 높게
        ldx #$60
        stx z:rB
b6_loc_6BEE:
        ; b6:6BEE STB <<-1,U
        tax
        clc
        lda z:rU
        adc #<(-1)
        sta z:rP
        lda z:rU+1
        adc #>(-1)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; b6:6BF0 RTS
        rts

; 단계 3: 웅크리기 끝, 걷기로 돌아감.
jumper_jump_end:
        ; b6:6BF1 DEC <<5,X
        ldy #5
        lda (rX),y
        dec a
        sta (rX),y
        ; b6:6BF3 BNE b6_loc_6C00
        bne b6_loc_6C00
        ; b6:6BF5 LDD #$0000 ; 동작 0, 단계 0
        stz z:rB
        lda #$00
        ; b6:6BF8 STD <<-$0E,X
        tax
        clc
        lda z:rX
        adc #<(-14)
        sta z:rP
        lda z:rX+1
        adc #>(-14)
        sta z:rP+1
        txa
        sta (rP)
        lda z:rB
        ldy #1
        sta (rP),y
        ; b6:6BFA LDU #boss_anim_walk
        ldx #<(boss_anim_walk)
        stx z:rU
        ldx #>(boss_anim_walk)
        stx z:rU+1
        ; b6:6BFD JSR anim4_start
        jsr anim4_start
b6_loc_6C00:
        ; b6:6C00 RTS
        rts

; 단계 4: 공중에서 던진 뒤 떨어진다.
jumper_jump_fall:
        ; b6:6C01 LDD ,X
        ldy #1
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b6:6C03 ADDD #$002C ; 중력
        tax
        clc
        lda z:rB
        adc #$2C
        sta z:rB
        txa
        adc #$00
        ; b6:6C06 STD ,X
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
        ; b6:6C08 JSR obj_add_speed
        jsr obj_add_speed
        ; b6:6C0B JSR anim4_update
        jsr anim4_update
        ; b6:6C0E LDA ,X ; 아직 올라가는 중
        lda (rX)
        ; b6:6C10 BMI b6_loc_6C00
        bmi b6_loc_6C00
        ; b6:6C12 LDA <<-$0A,X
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
        ; b6:6C14 CMPA #$70 ; 땅은 x = $70
        cmp #$70
        ; b6:6C16 BCS b6_loc_6C00
        bcc b6_loc_6C00
        ; b6:6C18 LDA #$02 ; jumper_land 가 이것을 단계 3으로 만듦
        lda #$02
        ; b6:6C1A STA <<-$0D,X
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
        ; b6:6C1C JMP jumper_land
        jmp jumper_land

; 적탄 목록의 유형 9($A163): 점프형이 던진 원반. 왼쪽 아래로 날다가 땅을 따라가고, 그다음 조금 위로 간다.
; 입력: X = 물체. -$0E = 상태, -3 = 방향(0-15, 0 = 왼쪽, 4 = 아래).
disc_update:
        ; b6:6C1F LDU #disc_state_table
        ldx #<(disc_state_table)
        stx z:rU
        ldx #>(disc_state_table)
        stx z:rU+1
        ; b6:6C22 LDA <<-$0E,X ; 상태 0: 아직 움직이지 않음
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
        ; b6:6C24 BEQ b6_loc_6C2C
        beq b6_loc_6C2C
        ; b6:6C26 JSR obj_add_speed
        jsr obj_add_speed
        ; b6:6C29 LDA <<-$0E,X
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
        ; b6:6C2B LSLA
        asl a
b6_loc_6C2C:
        ; b6:6C2C JSR [A,U] ; 상태 루틴
        tax
        jsr JT_b6_6C2C
        ; b6:6C2E JMP anim1_update ; 그림
        jmp anim1_update

; 상태 0: 방향 2 = 왼쪽 아래.
disc_begin:
        ; b6:6C3B INC <<-$0E,X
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
        ; b6:6C3D LDA #$02
        lda #$02
        ; b6:6C3F STA <<-3,X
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
        ; b6:6C41 JMP obj_speed_dir16
        jmp obj_speed_dir16

; 상태 1: 땅 위 10 픽셀에서 더 완만해진다.
disc_flatter:
        ; b6:6C44 LDA <<-$0A,X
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
        ; b6:6C46 CMPA #$6E ; 높이에 이르렀나?
        cmp #$6E
        ; b6:6C48 BCS disc_fly
        bcc disc_fly
b6_loc_6C4A:
        ; b6:6C4A BSR disc_dir_down ; 한 방향 더 위로
        jsr disc_dir_down
        ; b6:6C4C JSR obj_speed_dir16 ; 새 방향의 속도
        jsr obj_speed_dir16
        ; b6:6C4F INC <<-$0E,X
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

; 상태 4: 화면을 벗어날 때까지 곧장 간다.
disc_fly:
        ; b6:6C51 RTS
        rts

; 상태 2: 땅 근처에서 수평으로 난다.
disc_level:
        ; b6:6C52 LDA <<-$0A,X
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
        ; b6:6C54 CMPA #$76 ; x = $76
        cmp #$76
        ; b6:6C56 BCS disc_fly
        bcc disc_fly
        ; b6:6C58 LDU #disc_anim_level
        ldx #<(disc_anim_level)
        stx z:rU
        ldx #>(disc_anim_level)
        stx z:rU+1
b6_loc_6C5B:
        ; b6:6C5B JSR anim1_set
        jsr anim1_set
        ; b6:6C5E BRA b6_loc_6C4A
        bra b6_loc_6C4A

; 상태 3: 왼쪽 멀리에서 올라간다.
disc_rise:
        ; b6:6C60 LDA <<-$0C,X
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
        ; b6:6C62 CMPA #$C0 ; y = $C0
        cmp #$C0
        ; b6:6C64 BCS disc_fly
        bcc disc_fly
        ; b6:6C66 LDU #disc_anim_up
        ldx #<(disc_anim_up)
        stx z:rU
        ldx #>(disc_anim_up)
        stx z:rU+1
        ; b6:6C69 BRA b6_loc_6C5B
        bra b6_loc_6C5B

; 방향 - 1, 0 다음은 15.
disc_dir_down:
        ; b6:6C6B LDA <<-3,X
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
        ; b6:6C6D DECA
        dec a
        ; b6:6C6E BPL b6_loc_6C72
        bpl b6_loc_6C72
        ; b6:6C70 LDA #$0F
        lda #$0F
b6_loc_6C72:
        ; b6:6C72 STA <<-3,X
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
        ; b6:6C74 RTS
        rts

; 동작 -1, 두 변형 모두: 폭발을 시작한다.
boss_explode_start:
        ; b6:6C75 LDU #boss_anim_explode
        ldx #<(boss_anim_explode)
        stx z:rU
        ldx #>(boss_anim_explode)
        stx z:rU+1
        ; b6:6C78 JSR anim4_start
        jsr anim4_start
        ; b6:6C7B BSR boss_center_part2 ; 효과 없음: jumper_fight 와 dropper_fight 가 동작 바로 뒤에 boss_place_parts 를 호출해 부분 2를 되돌려 놓는다(BUG, 관찰: 가운데에 폭발이 없음)
        jsr boss_center_part2
        ; b6:6C7D LDD #$2000 ; 32 프레임. B = 0
        stz z:rB
        lda #$20
        ; b6:6C80 STA <<5,X
        ldy #5
        sta (rX),y
        ; b6:6C82 STB <$38,X ; 부분 4과 5 끔
        lda z:rB
        ldy #56
        sta (rX),y
        ; b6:6C85 STB <$50,X
        lda z:rB
        ldy #80
        sta (rX),y
        ; b6:6C88 DEC <<-$0E,X ; 동작 -2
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
        dec a
        sta (rP)
        ; b6:6C8A RTS
        rts

; 부분 2를 부분 1에서 오른쪽과 위로 16 픽셀 되는 곳(2 x 2 그림의 가운데)에 놓는다.
boss_center_part2:
        ; b6:6C8B LDA <<-$0C,X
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
        ; b6:6C8D SUBA #$10
        sec
        sbc #$10
        ; b6:6C8F STA <<$0C,X
        ldy #12
        sta (rX),y
        ; b6:6C91 LDB <<-$0A,X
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
        sta z:rB
        ; b6:6C93 SUBB #$10
        lda z:rB
        sec
        sbc #$10
        sta z:rB
        ; b6:6C95 STB <<$0E,X
        lda z:rB
        ldy #14
        sta (rX),y
        ; b6:6C97 RTS
        rts

; 보스의 색: 내구력이 1-5 남으면 팔레트 번호가 매 프레임 바뀐다.
boss_flash:
        ; b6:6CE2 LDA <$2F,X ; 남은 내구력
        ldy #47
        lda (rX),y
        ; b6:6CE5 BEQ b6_loc_6CF2
        beq b6_loc_6CF2
        ; b6:6CE7 CMPA #$05 ; 5 초과: 보통
        cmp #$05
        ; b6:6CE9 BHI b6_loc_6CF2
        beq L193_
        bcs b6_loc_6CF2
L193_:
        ; b6:6CEB LDB <<-7,X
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
        sta z:rB
        ; b6:6CED ADDB #$20 ; 팔레트 두 개 앞으로
        lda z:rB
        clc
        adc #$20
        sta z:rB
        ; b6:6CEF JMP boss_set_color
        jmp boss_set_color
b6_loc_6CF2:
        ; b6:6CF2 LDB <<-7,X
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
        sta z:rB
        ; b6:6CF4 ANDB #$0F ; 팔레트 번호 0
        lda z:rB
        and #$0F
        sta z:rB
        ; b6:6CF6 JMP boss_set_color
        jmp boss_set_color

; 방향별 속도, 프레임당 2.5 픽셀. 보스의 남은 내구력이 16 미만이면 1.5배 빠르다. 입력: X = 물체, -3 = 방향(0-15).
obj_speed_dir16:
        ; b6:6CF9 LDA <<-3,X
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
        ; b6:6CFB ANDA #$0F
        and #$0F
        ; b6:6CFD LDU #speeds_dir16
        ldx #<(speeds_dir16)
        stx z:rU
        ldx #>(speeds_dir16)
        stx z:rU+1
        ; b6:6D00 LSLA  ; 방향당 4바이트
        asl a
        ; b6:6D01 LSLA
        asl a
        ; b6:6D02 LEAU A,U
        clx
        tay
        bpl L194_
        dex
L194_:
        clc
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
        ; b6:6D04 LDD ,U
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; b6:6D06 STD <<-2,X ; y 속도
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
        ; b6:6D08 LDD <<2,U
        ldy #3
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; b6:6D0A STD ,X ; x 속도
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
        ; b6:6D0C LDA boss_hits ; 남은 내구력
        lda a:boss_hits
        ; b6:6D0F CMPA #$0F
        cmp #$0F
        ; b6:6D11 BHI b6_loc_6D23 ; 보통 속도
        beq L195_
        bcc *+5
        jmp b6_loc_6D23
L195_:
        ; b6:6D13 LDD <<-2,X ; y * 1.5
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
        ; b6:6D15 ASRA
        cmp #$80
        ror a
        ; b6:6D16 RORB
        ror z:rB
        ; b6:6D17 ADDD <<-2,X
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
        ; b6:6D19 STD <<-2,X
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
        ; b6:6D1B LDD ,X ; x * 1.5
        ldy #1
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b6:6D1D ASRA
        cmp #$80
        ror a
        ; b6:6D1E RORB
        ror z:rB
        ; b6:6D1F ADDD ,X
        tax
        clc
        lda z:rB
        ldy #1
        adc (rX),y
        sta z:rB
        txa
        dey
        adc (rX),y
        ; b6:6D21 STD ,X
        sta (rX)
        tax
        lda z:rB
        ldy #1
        sta (rX),y
        sax
b6_loc_6D23:
        ; b6:6D23 RTS
        rts
