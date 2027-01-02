; CODE1: 아케이드 코드 b6:60E6 - b6:64D8 를 옮긴 것(원본: src/main/input_player.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 두 플레이어 처리 뒤 매 프레임($8B1C 에서): 화면의 자동 이동과 방 전환 타이머.
; $3B42 / $3B44 = 다음 프레임의 둘째 칩 스크롤 x / y(8.8), $10D0 / $10D2 는 첫째 칩의 같은 값.
scroll_auto:
        ; b6:60E6 LDA <stage
        lda z:stage
        ; b6:60E8 CMPA #$03 ; 스테이지 3만: 둘째 칩의 층이 스스로 움직인다
        cmp #$03
        ; b6:60EA BNE b6_loc_60F5
        bne b6_loc_60F5
        ; b6:60EC LDD #$FF00 ; x로 프레임당 -1 픽셀
        stz z:rB
        lda #$FF
        ; b6:60EF ADDD bg_scroll_x_want
        tax
        clc
        lda z:rB
        adc a:bg_scroll_x_want+1
        sta z:rB
        txa
        adc a:bg_scroll_x_want
        ; b6:60F2 STD bg_scroll_x_want
        sta a:bg_scroll_x_want
        ldx z:rB
        stx a:bg_scroll_x_want+1
b6_loc_60F5:
        ; b6:60F5 LDA <auto_scroll ; 프레임당 픽셀 수, 0 = 플레이어가 화면을 움직임
        lda z:auto_scroll
        ; b6:60F7 BEQ room_change_timer
        beq room_change_timer
        ; b6:60F9 LDB <stage_type
        ldx z:stage_type
        stx z:rB
        ; b6:60FB CMPB #$01 ; 스테이지 유형 1은 x로, 나머지는 y로 스크롤
        ldx z:rB
        cpx #$01
        ; b6:60FD BNE b6_loc_6105
        bne b6_loc_6105
        ; b6:60FF ADDA <scroll_x_want ; 첫째 칩만
        clc
        adc z:scroll_x_want
        ; b6:6101 STA <scroll_x_want
        sta z:scroll_x_want
        ; b6:6103 BRA room_change_timer
        bra room_change_timer
b6_loc_6105:
        ; b6:6105 ADDA <scroll_y_want ; y, 첫째 칩
        clc
        adc z:scroll_y_want
        ; b6:6107 STA <scroll_y_want
        sta z:scroll_y_want
        ; b6:6109 LDA <auto_scroll
        lda z:auto_scroll
        ; b6:610B CLRB  ; 둘째 칩은 속도의 절반
        stz z:rB
        ; b6:610C ASRA
        cmp #$80
        ror a
        ; b6:610D RORB
        ror z:rB
        ; b6:610E ADDD bg_scroll_y_want
        tax
        clc
        lda z:rB
        adc a:bg_scroll_y_want+1
        sta z:rB
        txa
        adc a:bg_scroll_y_want
        ; b6:6111 STD bg_scroll_y_want
        sta a:bg_scroll_y_want
        ldx z:rB
        stx a:bg_scroll_y_want+1

; 방 전환: $5B05 = 플레이어가 나간 출구의 방향(0 = 없음), $5B07 = 남은 프레임, $5B08 = 전환 뒤의 맵 방향(0-3).
room_change_timer:
        ; b6:6114 LDA room_move_timer ; 방 전환 진행 중: 줄여 센다
        lda a:room_move_timer
        ; b6:6117 BNE b6_loc_6124
        bne b6_loc_6124
        ; b6:6119 LDA room_exit_dir ; 플레이어가 출구로 들어감: 24 프레임부터 시작
        lda a:room_exit_dir
        ; b6:611C BEQ b6_loc_6123
        beq b6_loc_6123
        ; b6:611E LDA #$18 ; 다음 방이 보일 때까지 24 프레임
        lda #$18
        ; b6:6120 STA room_move_timer
        sta a:room_move_timer
b6_loc_6123:
        ; b6:6123 RTS
        rts
b6_loc_6124:
        ; b6:6124 DEC room_move_timer
        dec a:room_move_timer
        ; b6:6127 BNE b6_loc_6133
        bne b6_loc_6133
        ; b6:6129 INC <maze_walk ; 시간이 다 됨: 스크롤 코드($C262)에 새 방을 요청
        inc z:maze_walk
        ; b6:612B LDA room_exit_heading ; 새 맵 방향
        lda a:room_exit_heading
        ; b6:612E STA <maze_dir
        sta z:maze_dir
        ; b6:6130 CLR room_exit_dir ; 끝
        stz a:room_exit_dir
b6_loc_6133:
        ; b6:6133 RTS
        rts

; 플레이어 주위를 도는 스프라이트 세 개(무기 바이트 +5의 비트 7). 입력: X = 플레이어. 스프라이트는 부분 X+$60, X+$78, X+$90 이다.
; +$0A = 타이머. 상위 바이트 $FF 는 시작 요청이고, 스프라이트는 $2FF 에서 하나, $1FF 에서 하나, $0FF 에서 마지막 하나가 사라진다.
orbit_update:
        ; b6:6220 LDA <<5,X
        ldy #5
        lda (rX),y
        ; b6:6222 ANDA #$80 ; 활성 아님
        and #$80
        ; b6:6224 BNE b6_loc_6227
        bne b6_loc_6227
        ; b6:6226 RTS
        rts
b6_loc_6227:
        ; b6:6227 LEAY <$60,X ; 세 부분 중 첫째
        clc
        lda z:rX
        adc #<(96)
        sta z:rY
        lda z:rX+1
        adc #>(96)
        sta z:rY+1
        ; b6:622A LDA <<$0A,X ; 타이머의 상위 바이트
        ldy #10
        lda (rX),y
        ; b6:622C LBEQ orbit_end ; 0: 시간이 다 됨
        bne *+5
        jmp orbit_end
        ; b6:6230 CMPA #$FF ; $FF: 방금 주움
        cmp #$FF
        ; b6:6232 BEQ b6_loc_6243
        beq b6_loc_6243
        ; b6:6234 CMPA #$02
        cmp #$02
        ; b6:6236 BEQ b6_loc_623E
        beq b6_loc_623E
        ; b6:6238 CMPA #$01 ; 2 초과: 셋 다 남음
        cmp #$01
        ; b6:623A BNE orbit_move_all
        bne orbit_move_all
        ; b6:623C CLR <<8,Y ; $200 미만: 둘째 스프라이트 끔(그 상태 바이트)
        ldy #8
        cla
        sta (rY),y
b6_loc_623E:
        ; b6:623E CLR <$20,Y ; $300 미만: 셋째 스프라이트 끔
        ldy #32
        cla
        sta (rY),y
        ; b6:6241 BRA orbit_move_all
        bra orbit_move_all
b6_loc_6243:
        ; b6:6243 LDD #$07FF ; 2047프레임
        ldx #$FF
        stx z:rB
        lda #$07
        ; b6:6246 STD <<$0A,X
        ldy #10
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y

; 스프라이트 세 개를 만든다. 입력: Y = 첫 부분.
orbit_start:
        ; b6:6248 LDA #$03 ; 스프라이트 세 개
        lda #$03
        ; b6:624A STA <tmp54
        sta z:tmp54
b6_loc_624C:
        ; b6:624C BSR orbit_part_init
        jsr far_s_orbit_part_init
        ; b6:624E LEAY <$18,Y ; 다음 부분
        tay
        clc
        lda z:rY
        adc #24
        sta z:rY
        bcc L155_
        inc z:rY+1
L155_:
        tya
        ; b6:6251 DEC <tmp54
        dec z:tmp54
        ; b6:6253 BNE b6_loc_624C
        bne b6_loc_624C
        ; b6:6255 RTS
        rts
orbit_move_all:
        ; b6:628A LDA #$03 ; 스프라이트 세 개
        lda #$03
        ; b6:628C STA <tmp54
        sta z:tmp54
b6_loc_628E:
        ; b6:628E LDA <<-$10,Y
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
        ; b6:6290 BPL b6_loc_6294 ; 아직 보이는 것만
        bpl b6_loc_6294
        ; b6:6292 BSR orbit_part_move
        jsr far_s_orbit_part_move
b6_loc_6294:
        ; b6:6294 LEAY <$18,Y ; 다음 부분
        tay
        clc
        lda z:rY
        adc #24
        sta z:rY
        bcc L156_
        inc z:rY+1
L156_:
        tya
        ; b6:6297 DEC <tmp54
        dec z:tmp54
        ; b6:6299 BNE b6_loc_628E
        bne b6_loc_628E
        ; b6:629B LDD <<$0A,X
        ldy #11
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b6:629D SUBD #$0001 ; 타이머 - 1
        tax
        sec
        lda z:rB
        sbc #$01
        sta z:rB
        txa
        sbc #$00
        ; b6:62A0 STD <<$0A,X
        ldy #10
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b6:62A2 RTS
        rts
orbit_end:
        ; b6:62F9 CLR <<-$10,Y ; 마지막 스프라이트 끔
        tax
        clc
        lda z:rY
        adc #<(-16)
        sta z:rP
        lda z:rY+1
        adc #>(-16)
        sta z:rP+1
        txa
        cla
        sta (rP)
        ; b6:62FB LDA <<5,X
        ldy #5
        lda (rX),y
        ; b6:62FD ANDA #$7F ; 회전 비트를 뺀 무기
        and #$7F
        ; b6:62FF STA <<5,X
        ldy #5
        sta (rX),y
        ; b6:6301 RTS
        rts

; 새로 나온 플레이어를 깜박인다: 타이머 +$36 이 도는 동안 2프레임마다 색이 바뀌고, 그 뒤에는 맞을 수 있다. 입력: X = 플레이어.
plr_blink:
        ; b6:6486 LDA <$35,X ; 깜박이지 않음
        ldy #53
        lda (rX),y
        ; b6:6489 BEQ b6_loc_64AD
        beq b6_loc_64AD
        ; b6:648B DEC <$36,X
        ldy #54
        lda (rX),y
        dec a
        sta (rX),y
        ; b6:648E BNE b6_loc_64AE ; 아직 진행 중
        bne b6_loc_64AE
        ; b6:6490 LDA <<-$10,X ; 끝남: 이제부터 맞을 수 있음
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
        ; b6:6492 ORA #$40
        ora #$40
        ; b6:6494 STA <<-$10,X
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
        ; b6:6496 LDA <<-7,X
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
        ; b6:6498 ANDA #$0F ; 보통 색(b4-b7의 팔레트 번호 0)
        and #$0F
        ; b6:649A STA <<-7,X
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
        ; b6:649C LDA <$11,X
        ldy #17
        lda (rX),y
        ; b6:649F ANDA #$0F ; 부분 2-4
        and #$0F
        ; b6:64A1 STA <$11,X
        ldy #17
        sta (rX),y
        ; b6:64A4 STA <$29,X
        ldy #41
        sta (rX),y
        ; b6:64A7 STA <$41,X
        ldy #65
        sta (rX),y
        ; b6:64AA CLR <$35,X ; 깜박임 끔
        ldy #53
        cla
        sta (rX),y
        clc
b6_loc_64AD:
        ; b6:64AD RTS
        rts
b6_loc_64AE:
        ; b6:64AE LDA <<-7,X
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
        ; b6:64B0 ANDA #$0F ; 이전 팔레트 번호를 지운다
        and #$0F
        ; b6:64B2 STA <<-7,X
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
        ; b6:64B4 LDA <$11,X
        ldy #17
        lda (rX),y
        ; b6:64B7 ANDA #$0F
        and #$0F
        ; b6:64B9 STA <$11,X
        ldy #17
        sta (rX),y
        ; b6:64BC LDU #plr_blink_colors
        ldx #<(plr_blink_colors)
        stx z:rU
        ldx #>(plr_blink_colors)
        stx z:rU+1
        ; b6:64BF LDA <frame_count ; 2프레임마다 새 색
        lda a:frame_count
        ; b6:64C1 ANDA #$06
        and #$06
        ; b6:64C3 LSRA
        lsr a
        ; b6:64C4 LDA A,U
        tay
        lda (rU),y
        ; b6:64C6 TFR A,B
        sta z:rB
        ; b6:64C8 ORB <<-7,X ; 부분 1
        php
        tax
        clc
        lda z:rX
        adc #<(-7)
        sta z:rP
        lda z:rX+1
        adc #>(-7)
        sta z:rP+1
        txa
        tax
        lda z:rB
        ora (rP)
        sta z:rB
        sax
        plp
        ; b6:64CA STB <<-7,X
        php
        tax
        clc
        lda z:rX
        adc #<(-7)
        sta z:rP
        lda z:rX+1
        adc #>(-7)
        sta z:rP+1
        txa
        tax
        lda z:rB
        sta (rP)
        sax
        plp
        ; b6:64CC ORA <$11,X ; 부분 2-4를 함께
        ldy #17
        ora (rX),y
        ; b6:64CF STA <$11,X
        ldy #17
        sta (rX),y
        ; b6:64D2 STA <$29,X
        ldy #41
        sta (rX),y
        ; b6:64D5 STA <$41,X
        ldy #65
        sta (rX),y
        ; b6:64D8 RTS
        rts
