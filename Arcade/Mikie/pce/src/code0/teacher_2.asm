; CODE0: 아케이드 코드 A97A - AAD4 를 옮긴 것(원본: src/main/teacher.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- throw_check: 던질 때가 되었는지 센다
throw_check:
        ; A97A LDX #obj1_ix
        ldx #<(obj1_ix)
        stx z:rX
        ldx #>(obj1_ix)
        stx z:rX+1
        ; A97D LDA <<-$0F,X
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
        ; A97F CMPA #$0A ; 쓰러져 있으면 던지지 않는다
        cmp #$0A
        ; A981 BEQ throw_ret
        beq throw_ret
        ; A983 LDA throwing ; 던지는 중에는 세지 않는다
        lda a:throwing
        ; A986 BNE throw_ret ; 이미 던지는 중
        bne throw_ret
        ; A988 LDA <frame_lo ; 16프레임마다 하나씩 센다
        lda a:frame_lo
        ; A98A ANDA #$0F
        and #$0F
        ; A98C BNE throw_ret
        bne throw_ret
        ; A98E DEC enemy_throw_timer ; 다음 던지기까지
        dec a:enemy_throw_timer
        ; A991 BNE throw_ret
        bne throw_ret
        ; A993 LDB <stage ; 방마다 다른 표
        ldx a:stage
        stx z:rB
        ; A995 LSLB
        asl z:rB
        ; A996 LDY #room_level_tbl
        ldx #<(room_level_tbl)
        stx z:rY
        ldx #>(room_level_tbl)
        stx z:rY+1
        ; A99A LDY B,Y
        ldy z:rB
        lda (rY),y
        sta z:rT
        iny
        lda (rY),y
        sta z:rY
        lda z:rT
        sta z:rY+1
        ; A99D LDB #$03 ; 묶음의 3번 = 던지는 간격
        ldx #$03
        stx z:rB
        ; A99F JSR level_param ; 난이도에 맞는 간격
        jsr level_param
        ; A9A2 LDA <$12,X ; 다른 동작 중(멈칫 등)인가
        ldy #18
        lda (rX),y
        ; A9A5 BEQ throw_begin
        beq throw_begin
        ; A9A7 LDB #$0A ; 그러면 160프레임 뒤에 다시
        ldx #$0A
        stx z:rB
        ; A9A9 BRA throw_set_timer
        bra throw_set_timer
throw_begin:
        ; A9AB INC throwing ; 던지기 시작
        inc a:throwing
throw_set_timer:
        ; A9AE STB enemy_throw_timer ; 다음 간격
        ldx z:rB
        stx a:enemy_throw_timer
throw_ret:
        ; A9B1 RTS
        rts

; ---- throw_run: 던지는 중이면 throw_step에 따라 진행한다
throw_run:
        ; A9B2 LDA throwing ; 던지는 중인가
        lda a:throwing
        ; A9B5 BEQ throw_ret ; 던지는 중이 아니다
        beq throw_ret
        ; A9B7 LDA throw_step ; 단계 번호. 아래의 비교와 다시 읽기는 결과에 영향이 없다
        lda a:throw_step
        ; A9BA BEQ throw_run_go
        beq throw_run_go
        ; A9BC LDA throw_step
        lda a:throw_step
throw_run_go:
        ; A9BF LDY #obj1_throw_tbl ; 던지기 단계표
        ldx #<(obj1_throw_tbl)
        stx z:rY
        ldx #>(obj1_throw_tbl)
        stx z:rY+1
        ; A9C3 LSLA
        asl a
        ; A9C4 JMP [A,Y] ; $F14C 표로
        tax
        jmp (T_A9C4,x)

; ---- throw_release: 던지기 단계 1. 시간이 되면 물건을 손에서 내보낸다
throw_release:
        ; A9DD DEC throw_wait ; 자세를 유지하는 시간
        dec a:throw_wait
        ; A9E0 BNE throw_ret
        bne throw_ret
        ; A9E2 LDU #sub0_ix ; 던진 물건 객체
        ldx #<(sub0_ix)
        stx z:rU
        ldx #>(sub0_ix)
        stx z:rU+1
        ; A9E5 LDA <<-$10,U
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
        ; A9E7 BNE throw_wait_free ; 앞에 던진 것이 아직 날고 있다
        beq *+5
        jmp throw_wait_free
        ; A9E9 CLRA
        cla
        ; A9EA STA throw_step ; 다음에는 자세부터
        sta a:throw_step
        ; A9ED STA throwing ; 던지기 끝, 다시 움직인다
        sta a:throwing
        ; A9F0 INC <<-$10,U ; 물건을 켠다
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
        inc a
        sta (rP)
        sax
        ; A9F2 STA <<-$0E,U ; 처음 단계부터 ($F243 표)
        tax
        clc
        lda z:rU
        adc #<(-14)
        sta z:rP
        lda z:rU+1
        adc #>(-14)
        sta z:rP+1
        txa
        sta (rP)
        ; A9F4 LDY #obj1_on2 ; 던진 사람의 위쪽 스프라이트
        ldx #<(obj1_on2)
        stx z:rY
        ldx #>(obj1_on2)
        stx z:rY+1
        ; A9F8 STY <<4,U ; 출발점으로 기억한다
        lda z:rY+1
        ldy #4
        sta (rU),y
        lda z:rY
        iny
        sta (rU),y
        ; A9FB LDD #$8740 ; 물건 타일 $87, 속성 $40
        ldx #$40
        stx z:rB
        lda #$87
        ; A9FE STD <<-8,U
        tax
        clc
        lda z:rU
        adc #<(-8)
        sta z:rP
        lda z:rU+1
        adc #>(-8)
        sta z:rP+1
        txa
        sta (rP)
        lda z:rB
        ldy #1
        sta (rP),y
        ; AA00 LDA <<4,Y ; 던진 사람의 머리 높이에서 출발
        ldy #4
        lda (rY),y
        ; AA02 STA <<-$0C,U ; 물건의 X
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
        ; AA04 LDA <<6,Y
        ldy #6
        lda (rY),y
        ; AA06 STA <<-$0A,U ; 물건의 Y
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
        ; AA08 RTS
        rts
throw_wait_free:
        ; AA09 LDA #$01 ; 다음 프레임에 다시 확인
        lda #$01
        ; AA0B STA throw_wait
        sta a:throw_wait
        ; AA0E RTS
        rts

; 목표와 X가 같을 때. 좌우 중 하나를 임시로 정한다.
; ? 이때 $2950/$2951(X 범위)은 새로 쓰지 않아 앞서 쓰던 값이 남는다.
aim_x_equal:
        ; AA6A LDA <<-3,X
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
        ; AA6C BITA #$01 ; 위아래로 가는 중인가
        bit #$01
        ; AA6E BEQ aim_x_reverse
        beq aim_x_reverse
        ; AA70 DECA  ; 아래(1)면 오른쪽(0), 위(3)면 왼쪽(2)
        dec a
        ; AA71 BRA aim_x_store
        bra aim_x_store
aim_x_reverse:
        ; AA73 ADDA #$02 ; 좌우로 가던 중이면 반대 방향
        clc
        adc #$02
        ; AA75 ANDA #$03
        and #$03
aim_x_store:
        ; AA77 STA <want_dir_h ; 좌우 방향 후보
        sta a:want_dir_h
        ; AA79 BRA aim_y
        bra aim_y

; 목표와 Y가 같을 때. 위아래 중 하나를 임시로 정한다. Y 범위는 역시 새로 쓰지 않는다.
aim_y_equal:
        ; AA7B LDA <<-3,X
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
        lda (rP)
        plp
        ; AA7D BITA #$01 ; 위아래로 가는 중인가
        bit #$01
        ; AA7F BNE aim_y_reverse
        bne aim_y_reverse
        ; AA81 INCA  ; 오른쪽(0)이면 아래(1), 왼쪽(2)이면 위(3)
        inc a
        ; AA82 BRA aim_y_store
        bra aim_y_store
aim_y_reverse:
        ; AA84 ADDA #$02 ; 위아래로 가던 중이면 반대 방향
        clc
        adc #$02
        ; AA86 ANDA #$03
        and #$03
aim_y_store:
        ; AA88 STA <want_dir_v ; 위아래 방향 후보
        sta a:want_dir_v
        ; AA8A BRA aim_corner
        jmp aim_corner

; ---- aim_target: 객체 X에서 목표(chase_x, chase_y)까지의 방향과 지나갈 범위를 구한다
; 결과: $2956 = 좌우 방향(0 오른쪽, 2 왼쪽), $2957 = 위아래 방향(1 아래, 3 위).
; $2950/$2951 = X 범위의 큰 값/작은 값, $2952/$2953 = Y 범위의 큰 값/작은 값.
; $2954/$2955 = 지금 방향으로 끝까지 간 뒤 꺾을 모서리의 X, Y. 이어지는 $AAD5가 벽 검사에 쓴다.
aim_target:
        ; AA8C LDA <<-$0C,X ; 지금 X좌표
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
        ; AA8E CMPA <chase_x
        cmp a:chase_x
        ; AA90 BHI aim_left ; 목표가 왼쪽
        beq L456_
        bcs aim_left
L456_:
        ; AA92 BEQ aim_x_equal ; X가 같다
        beq aim_x_equal
        ; AA94 STA <tmp_51 ; 작은 X = 지금 자리
        sta a:tmp_51
        ; AA96 LDA <chase_x
        lda a:chase_x
        ; AA98 STA <tmp_50 ; 큰 X = 목표
        sta a:tmp_50
        ; AA9A CLR <want_dir_h ; 오른쪽으로
        stz a:want_dir_h
        ; AA9C BRA aim_y
        bra aim_y
aim_left:
        ; AA9E LDB <chase_x ; A = 지금 X
        ldx a:chase_x
        stx z:rB
        ; AAA0 STD <tmp_50 ; 큰 X = 지금 자리, 작은 X = 목표
        sta a:tmp_50
        ldx z:rB
        stx a:tmp_50+1
        ; AAA2 LDA #$02 ; 왼쪽으로
        lda #$02
        ; AAA4 STA <want_dir_h
        sta a:want_dir_h
aim_y:
        ; AAA6 LDA <<-$0A,X ; 지금 Y좌표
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
        ; AAA8 CMPA <chase_y
        cmp a:chase_y
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; AAAA BHI aim_down ; 목표가 아래쪽
        beq L457_
        bcc aim_down
L457_:
        ; AAAC BEQ aim_y_equal ; Y가 같다
        bne *+5
        jmp aim_y_equal
        ; AAAE STA <tmp_53 ; 작은 Y = 지금 자리
        sta a:tmp_53
        ; AAB0 LDA <chase_y
        lda a:chase_y
        ; AAB2 STA <tmp_52 ; 큰 Y = 목표
        sta a:tmp_52
        ; AAB4 LDA #$03 ; 위로 (Y가 클수록 화면 위쪽)
        lda #$03
        ; AAB6 STA <want_dir_v
        sta a:want_dir_v
        ; AAB8 BRA aim_corner
        bra aim_corner
aim_down:
        ; AABA LDB <chase_y
        ldx a:chase_y
        stx z:rB
        ; AABC STD <tmp_52 ; 큰 Y = 지금 자리, 작은 Y = 목표
        sta a:tmp_52
        ldx z:rB
        stx a:tmp_52+1
        ; AABE LDA #$01 ; 아래로
        lda #$01
        ; AAC0 STA <want_dir_v
        sta a:want_dir_v
aim_corner:
        ; AAC2 LDA <<-3,X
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
        lda (rP)
        plp
        ; AAC4 RORA  ; 비트 0 = 위아래로 가는 중
        ror a
        ; AAC5 BCS aim_corner_vert
        bcs aim_corner_vert
        ; AAC7 LDA <chase_x ; 좌우로 가는 중: 목표 X에서
        lda a:chase_x
        ; AAC9 LDB <<-$0A,X ; 지금 높이에서 꺾는다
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
        ; AACB STD <tmp_54 ; 모서리 좌표
        sta a:tmp_54
        ldx z:rB
        stx a:tmp_54+1
        ; AACD RTS
        rts
aim_corner_vert:
        ; AACE LDA <<-$0C,X ; 위아래로 가는 중: 지금 X에서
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
        ; AAD0 LDB <chase_y ; 목표 높이에서 꺾는다
        ldx a:chase_y
        stx z:rB
        ; AAD2 STD <tmp_54 ; 모서리 좌표
        sta a:tmp_54
        ldx z:rB
        stx a:tmp_54+1
        ; AAD4 RTS
        rts
