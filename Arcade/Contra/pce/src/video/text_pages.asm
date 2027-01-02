; 화면, 손으로 쓴 부분 - 글자 화면

cmd_clear_screen:               ; 명령 0: 두 칩의 화면을 지운다
        io_on
        jsr page_mode
        io_off
        stz clear_busy
        rts
page_mode:
        jsr blank_on
        lda #1
        sta scene_ok
        stz page
        lda #16
        sta pg_up
        stz vmode
        stz sky_rows
        lda sat_old             ; 지난 화면의 스프라이트를 지운다. 게임이 새 목록을 만들 때까지 비어 있다
        beq :+
        stz sat_n
        jsr sat_home
        jsr sat_end
:
        lda #TITLE_PAL
        jsr pal_scene
        jsr bat_clear
        lda #<FONTBANK          ; 로고 등 번호 64-255의 타일: 배경 타일의 자리를 빌린다
        tam #$04
        vreg 0
        st1 #<(FONTX * 16)
        st2 #>(FONTX * 16)
        vreg 2
        tia $5100, VDC_LO, $0F00
        lda #<FONTBANK + 1
        tam #$04
        tia $4000, VDC_LO, $0900
        lda #$10                ; 점수 줄도 빈칸
        ldx #55
:       sta hud_t,x
        dex
        bpl :-
        ldx #13
        lda #1
:       sta hud_new,x
        dex
        bpl :-
        rts
title_draw_tiles:               ; 타이틀의 두 그림
        jsr sc_enter
        jsr blank_on
        stz pg_up               ; 그림은 화면을 꽉 채운다
        lda #TITLE_PAL
        jsr pal_scene
        lda #TITLE_SET
        jsr set_select
        rect 0, 0, 28, 25
        lda #TITLE_SC
        jsr scene_draw
        jmp sc_leave
