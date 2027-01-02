; 화면, 손으로 쓴 부분 - 프레임의 끝

frame_end:
        jsr pick_layout
        jsr hud_row
        jsr spr_build
        lda #19                 ; 스프라이트 표의 주소. 미리 써 두면 VDC가 다음 귀선의 시작에 가져간다
        sta z:vdc_sel           ; (귀선 인터럽트에서 쓰면 그다음 귀선에야 가져가서 한 프레임 늦다)
        st0 #19
        st1 #0
        lda sat_hi
        sta a:VDC_HI
        lda #1
        sta z:req
        rts
; 화면 배치를 고른다. 게임 화면이면 하트 표시판이나 남은 수의 그림이 줄 1-3에 있다
pick_layout:
        ldx #1
        lda $3C5E               ; 줄 1, 칸 0: 남은 수의 깃발
        cmp #$10
        bne @set
        lda $397E               ; 줄 1, 칸 9: 표시판의 테두리는 앞쪽 타일
        and #$10
        bne @set
        clx
@set:   cpx layout
        beq @end
        stx layout
        txa
        bne @end
        stz z:ki                ; 글자 화면으로 돌아왔다: hud_row가 덮어쓴 줄 3의 여덟 칸을 RAM의 사본에서 되살린다
        lda #<$3C5C
        sta z:kp
        lda #>$3C5C
        sta z:kp+1
@old:   jsr vcell
        clc
        lda z:kp
        adc #$20
        sta z:kp
        bcc :+
        inc z:kp+1
:       inc z:ki
        lda z:ki
        cmp #8
        bne @old
@end:   rts
; 게임 화면에서는 줄 0이 보이지 않는다. 차례인 플레이어의 이름표와 점수(여덟 칸)를 줄 3의 왼쪽에 옮겨 그린다
hud_row:
        lda layout
        beq @end
        ldy #<$3C5F             ; 줄 0, 칸 0의 비디오 RAM: 1P
        lda #>$3C5F
        ldx cur_player
        beq :+
        ldy #<$3EDF             ; 칸 20: 2P
        lda #>$3EDF
:       sty z:kp
        sta z:kp+1
        stz z:ki
@l:     clc
        lda #3 * 32
        adc z:ki
        sta z:kt
        stz z:kt+1
        lda z:kp+1              ; 색 RAM
        and #$FB
        sta z:kc+1
        lda z:kp
        sta z:kc
        lda (kc)
        tax
        asl a
        asl a
        asl a
        asl a
        sta z:kq
        lda (kp)
        tay
        stz z:kc
        txa                     ; 비트 5-7(타일 비트 8과 뒤집기) = 조합 표의 쪽
        lsr a
        lsr a
        lsr a
        lsr a
        lsr a
        ora #$40
        sta z:kc+1
        lda (kc),y
        tax
        lda z:kc+1
        ora #$08
        sta z:kc+1
        lda (kc),y
        ora z:kq
        jsr bat_put
        clc
        lda z:kp
        adc #$20
        sta z:kp
        bcc :+
        inc z:kp+1
:       inc z:ki
        lda z:ki
        cmp #8
        bne @l
@end:   rts
