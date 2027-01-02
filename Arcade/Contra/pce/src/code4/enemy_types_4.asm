; CODE4: 아케이드 코드 EE5F - F0F5 를 옮긴 것(원본: src/main/enemy_types_4.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 유형 35, 상태 0. 상태 1로 이어진다.
flyer_35_init:
        ; EE5F LDA <<-$10,X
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
        ; EE61 ORA #$40
        ora #$40
        ; EE63 STA <<-$10,X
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
        ; EE65 LDU #flyer_35_sizes ; 크기 $0D, $0C, 내구력 2
        ldx #<(flyer_35_sizes)
        stx z:rU
        ldx #>(flyer_35_sizes)
        stx z:rU+1
        ; EE68 LDD ,U++
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L715_
        inc z:rU+1
L715_:
        inc z:rU
        bne L716_
        inc z:rU+1
L716_:
        ; EE6A STA <<$0D,X
        ldy #13
        sta (rX),y
        ; EE6C STB <<$0F,X
        lda z:rB
        ldy #15
        sta (rX),y
        ; EE6E LDA ,U++ ; U를 다시 쓰지 않으므로 한 단계 더 가도 해가 없다
        lda (rU)
        inc z:rU
        bne L717_
        inc z:rU+1
L717_:
        inc z:rU
        bne L718_
        inc z:rU+1
L718_:
        ; EE70 STA <$1A,X
        ldy #26
        sta (rX),y
        ; EE73 INC <<-$0E,X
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

; 유형 35, 상태 1: 무작위 시작 방향 8, 10, 12 또는 14 (아래에서 왼쪽을 거쳐 왼쪽 위까지).
flyer_35_start:
        ; EE75 JSR flyer_35_set_hittable
        jsr flyer_35_set_hittable
        ; EE78 JSR random
        jsr far_s_random
        ; EE7B ANDA #$06 ; 난수 0, 2, 4 또는 6
        and #$06
        ; EE7D ADDA #$08
        clc
        adc #$08
        ; EE7F STA <<-3,X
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
        ; EE81 INC <<-$0E,X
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
        ; EE83 LDB <<-3,X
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
        ; EE85 BSR flyer_35_set_speed
        jsr flyer_35_set_speed
        ; EE87 JSR random
        jsr far_s_random
        ; EE8A ANDA #$1F ; 첫 회전까지 $20-$3F 프레임
        and #$1F
        ; EE8C ADDA #$20
        clc
        adc #$20
        ; EE8E STA <$15,X
        ldy #21
        sta (rX),y
        ; EE91 RTS
        rts

; 유형 35, 상태 2: 지연이 끝날 때마다 가장 가까운 플레이어 쪽으로 두 단계 돈다.
flyer_35_fly:
        ; EE92 JSR flyer_35_set_hittable
        jsr flyer_35_set_hittable
        ; EE95 DEC <$15,X ; 지연이 끝나지 않음
        ldy #21
        tax
        lda (rX),y
        dec a
        sta (rX),y
        sax
        ; EE98 BNE loc_EF0C
        beq *+5
        jmp loc_EF0C
        ; EE9A JSR target_nearest_player
        jsr far_s_target_nearest_player
        ; EE9D JSR aim_at_target ; 플레이어로 향하는 방향
        jsr far_s_aim_at_target
        ; EEA0 LDA <$18,X
        ldy #24
        lda (rX),y
        ; EEA3 ANDA #$0E ; 짝수 방향만
        and #$0E
        ; EEA5 STA <$18,X
        ldy #24
        sta (rX),y
        ; EEA8 JSR turn_amount ; 부호 있는 회전을 $10DA 에
        jsr far_s_turn_amount
        ; EEAB BEQ flyer_35_new_delay ; 이미 방향이 맞음: 속도를 유지한다
        bne *+5
        jmp flyer_35_new_delay
        ; EEAD LDB #$02
        ldx #$02
        stx z:rB
        ; EEAF TST <turn_step
        ldx z:turn_step
        ; EEB1 BPL loc_EEB4 ; 회전의 부호
        bpl loc_EEB4
        ; EEB3 NEGB
        tax
        lda z:rB
        eor #$FF
        inc a
        sta z:rB
        sax
loc_EEB4:
        ; EEB4 ADDB <<-3,X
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
        lda z:rB
        clc
        adc (rP)
        sta z:rB
        sax
        ; EEB6 ANDB #$0E ; 모듈로 16
        tax
        lda z:rB
        and #$0E
        sta z:rB
        sax
        ; EEB8 STB <<-3,X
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
        lda z:rB
        sta (rP)
        sax

; 입력: B = 방향(-3). 속도와 그림을 설정한다. 플레이어를 향하면 더 빠르다.
flyer_35_set_speed:
        ; EEBA STA <saved_a
        sta z:saved_a
        ; EEBC LDA #$0B ; 속도 표의 뱅크
        lda #$0B
        ; EEBE STA IO_BANKSWITCH
        jsr setbank
        ; EEC1 LDA <saved_a
        lda z:saved_a
        ; EEC3 LDU #speeds_3_5px ; 3.5 픽셀(아래에서 반으로 줄인다)
        ldx #<(speeds_3_5px)
        stx z:rU
        ldx #>(speeds_3_5px)
        stx z:rU+1
        ; EEC6 LDA <<-3,X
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
        ; EEC8 CMPA <$18,X ; 플레이어를 향하는가?
        ldy #24
        cmp (rX),y
        ; EECB BEQ loc_EED8
        beq loc_EED8
        ; EECD LDU #flyer_35_speed_ptrs ; 아니오: 표 포인터 4개 가운데 하나를 무작위로
        ldx #<(flyer_35_speed_ptrs)
        stx z:rU
        ldx #>(flyer_35_speed_ptrs)
        stx z:rU+1
        ; EED0 JSR random ; 난수 0-3
        jsr far_s_random
        ; EED3 ANDA #$03
        and #$03
        ; EED5 LSLA
        asl a
        ; EED6 LDU A,U
        tay
        lda (rU),y
        sta z:rT
        iny
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
loc_EED8:
        ; EED8 LSLB  ; 방향당 4바이트
        asl z:rB
        ; EED9 LSLB
        asl z:rB
        ; EEDA LEAU B,U
        lda z:rB
        clx
        tay
        bpl L719_
        dex
L719_:
        clc
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
        ; EEDC LDD ,U
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; EEDE ASRA  ; x 속도의 절반
        cmp #$80
        ror a
        ; EEDF RORB
        ror z:rB
        ; EEE0 STD <<-2,X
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
        ; EEE2 LDD <<2,U
        ldy #3
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; EEE4 ASRA  ; y 속도의 절반
        cmp #$80
        ror a
        ; EEE5 RORB
        ror z:rB
        ; EEE6 STD ,X
        sta (rX)
        tax
        lda z:rB
        ldy #1
        sta (rX),y
        sax
        ; EEE8 LDU #flyer_35_anims ; 방향별 그림
        ldx #<(flyer_35_anims)
        stx z:rU
        ldx #>(flyer_35_anims)
        stx z:rU+1
        ; EEEB LDB <<-3,X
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
        ; EEED ANDB #$0E
        tax
        lda z:rB
        and #$0E
        sta z:rB
        sax
        ; EEEF LSLB
        asl z:rB
        ; EEF0 LEAU B,U
        php
        sta z:rT
        lda z:rB
        clx
        tay
        bpl L720_
        dex
L720_:
        clc
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
        lda z:rT
        plp
        ; EEF2 JSR enemy_anim_start
        jsr far_s_enemy_anim_start
flyer_35_new_delay:
        ; EEF5 LDU #flyer_35_turns_easy ; 난이도 0과 1에서 $10-$1E 프레임
        ldx #<(flyer_35_turns_easy)
        stx z:rU
        ldx #>(flyer_35_turns_easy)
        stx z:rU+1
        ; EEF8 LDA dip_difficulty
        lda a:dip_difficulty
        ; EEFB CMPA #$01
        cmp #$01
        ; EEFD BLS loc_EF02
        bcc loc_EF02
        beq loc_EF02
        ; EEFF LDU #flyer_35_turns_hard ; 2와 3에서 $0B-$14 프레임
        ldx #<(flyer_35_turns_hard)
        stx z:rU
        ldx #>(flyer_35_turns_hard)
        stx z:rU+1
loc_EF02:
        ; EF02 JSR random
        jsr far_s_random
        ; EF05 ANDA #$03 ; 난수 0-3
        and #$03
        ; EF07 LDB A,U
        tay
        tax
        lda (rU),y
        sta z:rB
        sax
        ; EF09 STB <$15,X ; 다음 회전까지의 프레임
        tax
        lda z:rB
        ldy #21
        sta (rX),y
        sax
loc_EF0C:
        ; EF0C JSR enemy_anim_step
        jsr far_s_enemy_anim_step
        ; EF0F LDA <script_event
        lda z:script_event
        ; EF11 BEQ loc_EF1F ; 이벤트 없음
        beq loc_EF1F
        ; EF13 LDU #flyer_35_picture_times ; $03, $06, $02 또는 $0A프레임
        ldx #<(flyer_35_picture_times)
        stx z:rU
        ldx #>(flyer_35_picture_times)
        stx z:rU+1
        ; EF16 JSR random
        jsr far_s_random
        ; EF19 ANDA #$03
        and #$03
        ; EF1B LDB A,U
        tay
        tax
        lda (rU),y
        sta z:rB
        sax
        ; EF1D STB <<-4,X ; 현재 그림의 길이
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
loc_EF1F:
        ; EF1F JSR enemy_move
        jsr far_s_enemy_move
        ; EF22 JMP enemy_free_if_outside
        jmp far_s_enemy_free_if_outside

; 유형 35: x와 y 모두 비트 8이 0인 동안만 맞을 수 있고 해를 준다.
flyer_35_set_hittable:
        ; EF25 LDA <<-$10,X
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
        ; EF27 ANDA #$BF ; b6 끔
        and #$BF
        ; EF29 LDB <<-$0D,X
        php
        tax
        clc
        lda z:rX
        adc #<(-13)
        sta z:rP
        lda z:rX+1
        adc #>(-13)
        sta z:rP+1
        txa
        tax
        lda (rP)
        sta z:rB
        sax
        plp
        ; EF2B ORB <<3,X
        tax
        lda z:rB
        ldy #3
        ora (rX),y
        sta z:rB
        sax
        ; EF2D ANDB #$01 ; x나 y의 비트 8 = 범위 밖
        tax
        lda z:rB
        and #$01
        sta z:rB
        sax
        ; EF2F BNE loc_EF33
        bne loc_EF33
        ; EF31 ORA #$40 ; b6 켬
        ora #$40
loc_EF33:
        ; EF33 STA <<-$10,X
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
        ; EF35 RTS
        rts

; 적 탄의 빈 기록을 찾는다. 출력: Y = 기록, 캐리 꺼짐. 캐리 켜짐 = 빈 기록 없음.
eshot_find_free:
        ; F0CA LDY #enemy_shots
        ldx #<(enemy_shots)
        stx z:rY
        ldx #>(enemy_shots)
        stx z:rY+1
        ; F0CE LDB #$0C ; 기록 12개
        ldx #$0C
        stx z:rB
        ; F0D0 LDA <stage_type
        lda z:stage_type
        ; F0D2 CMPA #$05 ; 스테이지 유형 5 (기지):
        cmp #$05
        ; F0D4 BNE loc_F0D8
        bne loc_F0D8
        ; F0D6 LDB #$08 ; 처음 8개만
        ldx #$08
        stx z:rB
loc_F0D8:
        ; F0D8 LDA <<-$10,Y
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
        ; F0DA BEQ loc_F0E4 ; 상태 0 = 비어 있음
        beq loc_F0E4
        ; F0DC LEAY <$18,Y
        tay
        clc
        lda z:rY
        adc #24
        sta z:rY
        bcc L728_
        inc z:rY+1
L728_:
        tya
        ; F0DF DECB
        dec z:rB
        ; F0E0 BNE loc_F0D8
        bne loc_F0D8
        ; F0E2 COMA  ; 빈 것 없음
        eor #$FF
        sec
        ; F0E3 RTS
        rts
loc_F0E4:
        ; F0E4 CLRA  ; 찾음
        cla
        clc
        ; F0E5 RTS
        rts

; 탄 종류 4: 표적으로 던지는 속도.
eshoot_lob:
        ; F0E6 LDD <$1E,X
        ldy #31
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; F0E9 STD <<6,Y ; 탄의 표적 기록
        ldy #6
        sta (rY),y
        lda z:rB
        iny
        sta (rY),y
        ; F0EB LDA #$00 ; 변형 0
        lda #$00
        ; F0ED STA <<2,Y
        ldy #2
        sta (rY),y
        ; F0EF JSR cshot_aim ; 거리에 따른 위치와 속도
        jsr cshot_aim
        ; F0F2 JSR eshot_take_aim_speed ; 속도를 기록에 넣는다, 설정 $1090 에 따라 바뀐다
        jsr eshot_take_aim_speed
        ; F0F5 JMP eshoot_place
        jmp far_s_eshoot_place
JT_8124:
        jmp (T_8124,x)
JT_B4F9:
        jmp (T_B4F9,x)
