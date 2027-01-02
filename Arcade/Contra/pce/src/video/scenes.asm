; 화면, 손으로 쓴 부분 - 한 화면짜리 그림

sc_open:tax                     ; 장면 A의 자료 -> kq와 $4000의 창
        lda sc_bk,x
        clc
        adc #<SCENEBANK
        tam #$04
        lda sc_lo,x
        sta z:kq
        lda sc_hi,x
        sta z:kq+1
        rts
pal_scene:                      ; 장면 A = 팔레트 표 256바이트
        jsr sc_open
        cly
:       lda (kq),y
        sta pal_map,y
        iny
        bne :-
        lda #1
        sta map_all
        rts
; 장면 A를 칸 scx, scy에 폭 scw, 높이 sch로 그린다
scene_draw:
        jsr sc_open
@row:   clx
@t:     lda (kq)
        sta z:kt
        ldy #1
        lda (kq),y
        sta z:kt+1
        lda z:kq
        clc
        adc #2
        sta z:kq
        bcc :+
        inc z:kq+1
:       jsr tile_up
        lda z:kt
        sta colbuf,x
        lda z:kt+1
        sta colbuf+1,x
        inx
        inx
        txa
        lsr a
        cmp scw
        bne @t
        lda scy
        ldx scx
        jsr bat_at
        jsr @put
        lda scw                 ; 전체 그림은 숨은 반쪽에도
        cmp #28
        bne @one
        lda scx
        eor #32
        tax
        lda scy
        jsr bat_at
        jsr @put
@one:   inc scy
        dec sch
        jne @row
        rts
@put:   clx
:       lda colbuf,x
        sta a:VDC_LO
        lda colbuf+1,x
        sta a:VDC_HI
        inx
        inx
        txa
        lsr a
        cmp scw
        bne :-
        rts
bat_at: stz z:ku                ; BAT의 칸 X, 줄 A에 쓰기 시작
        lsr a
        ror z:ku
        lsr a
        ror z:ku
        sta z:ku+1
        txa
        ora z:ku
        tax
        vreg 0
        stx a:VDC_LO
        lda z:ku+1
        sta a:VDC_HI
        vreg 2
        rts
.macro  rect x0, y0, w, h
        lda #x0
        sta scx
        lda #y0
        sta scy
        lda #w
        sta scw
        lda #h
        sta sch
.endmacro
sc_enter:                       ; 옮긴 코드에서 불렸을 때: 창을 보존한다
        plx                     ; 복귀 주소
        ply
        tma #$08
        pha
        phy
        phx
        io_on
        rts
sc_leave:                       ; jmp 로 온다
        pla
        tam #$08
        lda #<TABBANK
        tam #$10
        io_off
        rts
still_n:jsr sc_enter
        rect 0, 0, 28, 30
        jsr stage_base          ; 기지는 방까지 그려야 끝
        beq :+
        cmp #2                  ; 첫 보스의 방은 어둠에서 밝아진다: 게임이 색을 어둡게 할 때까지 세 프레임 더
        bne @now
        lda #3
        sta hold_n
        bra :+
@now:   inc scene_ok
:
        ldx R+stage
        lda st_scene,x
        jsr scene_draw
        jmp sc_leave
walls_n:jsr sc_enter            ; 기지의 벽. 방이 이미 있으면 핵의 울타리를 지우는 것: 방을 다시 그린다
        lda room_on
        beq @fr
        dec a
        jsr room_go
        jmp sc_leave
@fr:    rect 0, 0, 28, 30
        ldx R+stage
        lda st_scene,x
        jsr scene_draw
        jmp sc_leave
room_n: jsr sc_enter
        lda R+maze_view
        ldx room_on             ; 방이 바뀌는 동안은 빈 화면: 무늬의 자리를 나눠 쓴다
        beq :+
        pha
        jsr room_blank
        pla
:       jsr room_go
        jmp sc_leave
stage_base:                     ; Z = 기지(스테이지 1, 4)
        lda R+stage
        cmp #1
        beq :+
        cmp #4
:       rts
room_blank:
        ldx #20
        ldy #10
@r:     phx
        tya
        phy
        pha
        lda page
        ora #2
        tax
        pla
        jsr bat_at
        ldx #24
:       st1 #<(FONT0 + $10)
        st2 #>(FONT0 + $10)
        dex
        bne :-
        ply
        iny
        plx
        dex
        bne @r
        rts
room_go:tax
        inc a
        sta room_on
        phx
        lda room_pal,x
        jsr pal_scene
        plx
        phx
        lda room_sc,x
        pha
        rect 2, 10, 24, 20
        lda page                ; 숨은 반쪽에 그리고 끝나면 뒤집는다
        eor #32
        ora scx
        sta scx
        pla
        jsr scene_draw
        lda page
        eor #32
        sta page
        lda #1
        sta scene_ok
        plx
        lda room_core,x         ; 핵이 있는 방: 울타리 그림의 무늬도 올려 둔다
        beq @r
        inc a
        jsr sc_open
        lda (kq)
        sta z:kk
        ldy #1
        lda (kq),y
        sta z:kl
@l:     lda z:kq                ; 다음 번호
        clc
        adc #2
        sta z:kq
        bcc :+
        inc z:kq+1
:       lda (kq)
        sta z:kt
        ldy #1
        lda (kq),y
        sta z:kt+1
        jsr tile_up
        lda z:kk
        bne :+
        dec z:kl
:       dec z:kk
        lda z:kk
        ora z:kl
        bne @l
@r:     rts
core_n: jsr sc_enter            ; 전기 울타리의 그림: core_anim_ptr 이 가리키는 7개는 3개의 되풀이
        ldx room_on
        beq @r
        lda room_core-1,x
        beq @r
        jsr sc_open
        lda R+core_anim_ptr+1
        sec
        sbc #<core_wall_pictures
:       cmp #30
        bcc :+
        sbc #30
        bra :-
:       cmp #10                 ; 그림마다 10바이트 -> 160바이트
        bcc @go
        ldx z:kq
        pha
        txa
        clc
        adc #160
        sta z:kq
        bcc :+
        inc z:kq+1
:       pla
        sec
        sbc #10
        bra :--
@go:    lda #22                 ; 줄 22-25, 열 4-23
@l:     pha
        lda page
        ora #4
        tax
        pla
        pha
        jsr bat_at
        cly
:       lda (kq),y
        sta a:VDC_LO
        iny
        lda (kq),y
        sta a:VDC_HI
        iny
        cpy #40
        bne :-
        tya
        clc
        adc z:kq
        sta z:kq
        bcc :+
        inc z:kq+1
:       pla
        inc a
        cmp #26
        bne @l
@r:     jmp sc_leave

; 블록 교체: 부서진 벽 등. tmpac = 아케이드 타일 주소, repl_index = 기록
repl_n: jsr sc_enter
        lda R+repl_index
        and #$0F
        sta z:kt
        lda R+stage
        asl a
        asl a
        asl a
        asl a
        ora z:kt
        clx
@find:  cmp rep_key,x
        bne :+
        ldy R+tmpac+1
        pha
        tya
        cmp rep_lo,x
        bne @no
        lda R+tmpac
        cmp rep_hi,x
        beq @hit
@no:    pla
:       inx
        cpx #NREP
        bne @find
        inc misc                ; 표에 없는 곳: 그리지 않고 센다
        jmp sc_leave
@hit:   pla
        lda rep_w,x
        sta scw
        lda rep_h,x
        sta sch
        lda rep_sc,x
        jsr sc_open
        lda R+tmpac+1           ; 칩의 열 C, 줄 R
        and #$1F
        sta scy
        lda R+tmpac
        and #3
        sta z:kt
        lda R+tmpac+1
        asl a
        rol z:kt
        asl a
        rol z:kt
        asl a
        rol z:kt
        lda z:kt
        sta scx
@col:   stz z:kj                ; 칩의 열마다 아래로 sch 타일
@t:     lda (kq)
        sta z:kt
        ldy #1
        lda (kq),y
        sta z:kt+1
        lda z:kq
        clc
        adc #2
        sta z:kq
        bcc :+
        inc z:kq+1
:       jsr tile_up
        lda scx                 ; R = 줄
        clc
        adc z:kj
        and #$1F
        ldx vmode
        dex
        beq @hor
        cmp #2                  ; x = 29 - R
        bcc @next
        cmp #30
        bcs @next
        eor #$FF
        clc
        adc #30
        bra @put
@hor:   eor #$FF                ; u = 1 - R (mod 32), 보이는 범위의 것
        clc
        adc #2
        and #$1F
        sta z:ki
        lda bg_u+1              ; 마지막으로 그린 줄
        lsr a
        lda bg_u
        ror a
        lsr a
        lsr a
        dec a
        sec
        sbc z:ki
        and #$20                ; 32 이상 뒤: 오른쪽 절반의 것
        ora z:ki
        ldx scy
        cpx sky_rows
        bcs @put
        sta z:ki                ; 하늘의 줄: 하늘은 앞층보다 (bxr - bxs) / 8 칸 뒤에 있다
        lda bxr
        sec
        sbc bxs
        sta z:kt
        lda bxr+1
        sbc bxs+1
        lsr a
        ror z:kt
        lsr a
        ror z:kt
        lsr a
        ror z:kt
        lda z:ki
        sec
        sbc z:kt
@put:   and #$3F
        tax
        lda scy
        jsr bat_at
        lda z:kt
        sta a:VDC_LO
        lda z:kt+1
        sta a:VDC_HI
@next:  inc z:kj
        lda z:kj
        cmp sch
        jne @t
        lda scy
        inc a
        and #$1F
        sta scy
        dec scw
        jne @col
        jmp sc_leave
