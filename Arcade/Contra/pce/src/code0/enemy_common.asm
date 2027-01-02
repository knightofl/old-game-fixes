; CODE0: 아케이드 코드 D067 - D596 를 옮긴 것(원본: src/main/enemy_common.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 종류 0-6용 enemy_damage: 적이 죽은 자리에 무기 아이템이 나온다.
enemy_damage_drop_item:
        ; D067 LDY #death_drop_item
        ldx #<(death_drop_item)
        stx z:rY
        ldx #>(death_drop_item)
        stx z:rY+1
        ; D06B BRA enemy_damage_y
        jmp enemy_damage_y

; 소리 $1F 또는 $29 를 쓰는 enemy_damage.
enemy_damage_snd1f:
        ; D085 LDY #death_snd1f
        ldx #<(death_snd1f)
        stx z:rY
        ldx #>(death_snd1f)
        stx z:rY+1
        ; D089 BRA enemy_damage_y
        jmp enemy_damage_y

; 위와 같음.
snd_die_29:
        ; D1E8 LDB #$29
        ldx #$29
        stx z:rB
        ; D1EA JMP sound_request
        jmp far_s_sound_request

; 위와 같음, 양쪽 절반 모두 같은 소리.
snd_die_2d:
        ; D1ED LDB #$2D
        ldx #$2D
        stx z:rB
        ; D1EF JMP sound_request
        jmp far_s_sound_request

; 모든 적이 공유하는 색 순환을 시작한다. 입력: U = 뱅크 B의 스크립트: 색 번호, 이어서 프레임 + 색 항목들, 그다음 0, 플래그, 포인터.
enemy_color_start:
        ; D20B STA <saved_a
        sta z:saved_a
        ; D20D LDA #$0B
        lda #$0B
        ; D20F STA IO_BANKSWITCH ; 스크립트는 뱅크 B에 있다
        jsr setbank
        ; D212 LDA <saved_a
        lda z:saved_a
        ; D214 LDB ,U ; 색 번호
        lda (rU)
        sta z:rB
        ; D216 LDA <<1,U ; 첫 색의 프레임 수
        ldy #1
        lda (rU),y
        ; D218 STD enemy_color_timer
        sta a:enemy_color_timer
        ldx z:rB
        stx a:enemy_color_timer+1
        ; D21B LDD <<2,U ; 색
        ldy #3
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; D21D STD enemy_color_value
        sta a:enemy_color_value
        ldx z:rB
        stx a:enemy_color_value+1
        ; D220 LEAU <<4,U ; 다음 항목
        tay
        clc
        lda z:rU
        adc #4
        sta z:rU
        bcc L563_
        inc z:rU+1
L563_:
        tya
        ; D222 STU enemy_color_ptr
        ldx z:rU
        stx a:enemy_color_ptr+1
        ldx z:rU+1
        stx a:enemy_color_ptr
        ; D225 INC enemy_color_done ; 이번 프레임에는 다시 하지 않는다
        inc a:enemy_color_done
loc_D228:
        ; D228 LDY #enemy_color_palettes ; 칩 1이 표시하는 팔레트 뱅크에 색을 쓴다
        ldx #<(enemy_color_palettes)
        stx z:rY
        ldx #>(enemy_color_palettes)
        stx z:rY+1
        ; D22C LDB <shadow_k1_ctrl6
        ldx z:shadow_k1_ctrl6
        stx z:rB
        ; D22E ANDB #$30 ; 팔레트 뱅크
        lda z:rB
        and #$30
        sta z:rB
        ; D230 LSRB
        lsr z:rB
        ; D231 LSRB
        lsr z:rB
        ; D232 LSRB
        lsr z:rB
        ; D233 LDY B,Y ; 그 칩의 팔레트 RAM
        ldy z:rB
        lda (rY),y
        sta z:rT
        iny
        lda (rY),y
        sta z:rY
        lda z:rT
        sta z:rY+1
        ; D236 LDB enemy_color_index
        ldx a:enemy_color_index
        stx z:rB
        ; D239 LSLB  ; 색마다 2바이트
        asl z:rB
        ; D23A LEAY B,Y
        php
        lda z:rB
        clx
        tay
        bpl L564_
        dex
L564_:
        clc
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        plp
        ; D23C LDD enemy_color_value
        ldx a:enemy_color_value+1
        stx z:rB
        lda a:enemy_color_value
        ; D23F STB ,Y ; 하위 바이트 먼저
        tax
        lda z:rB
        sta (rY)
        sax
        ; D241 STA <<1,Y
        ldy #1
        sta (rY),y
loc_D243:
        ; D243 RTS
        rts

; 공용 색 순환을 진행한다. 몇 명의 적이 불러도 프레임마다 한 번. 출력: script_event.
enemy_color_step:
        ; D244 STA <saved_a
        sta z:saved_a
        ; D246 LDA #$0B
        lda #$0B
        ; D248 STA IO_BANKSWITCH
        jsr setbank
        ; D24B LDA <saved_a
        lda z:saved_a
        ; D24D CLR <script_event
        stz z:script_event
        clc
        ; D24F LDA enemy_color_done ; 이번 프레임에 이미 했다
        lda a:enemy_color_done
        ; D252 BNE loc_D28A
        beq *+5
        jmp loc_D28A
        ; D254 INC enemy_color_done
        inc a:enemy_color_done
        ; D257 LDA enemy_color_timer ; 0 = 순환 없음
        lda a:enemy_color_timer
        ; D25A BEQ loc_D28A
        beq loc_D28A
        ; D25C DEC enemy_color_timer
        dec a:enemy_color_timer
        ; D25F BNE loc_D28A ; 색 그대로
        bne loc_D28A
        ; D261 LDU enemy_color_ptr
        ldx a:enemy_color_ptr+1
        stx z:rU
        ldx a:enemy_color_ptr
        stx z:rU+1
        ; D264 LDA ,U ; 다음 색의 프레임 수
        lda (rU)
        ; D266 BNE loc_D276
        bne loc_D276
        ; D268 LDB <<1,U ; 끝 기록: 플래그
        ldy #1
        lda (rU),y
        sta z:rB
        ; D26A BEQ loc_D270
        beq loc_D270
        ; D26C ORB <script_event ; 보고한다
        lda z:rB
        ora z:script_event
        sta z:rB
        ; D26E STB <script_event
        ldx z:rB
        stx z:script_event
loc_D270:
        ; D270 LDU <<2,U ; 이 항목에서 계속
        ldy #2
        lda (rU),y
        sta z:rT
        iny
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
        ; D272 LDA ,U
        lda (rU)
        ; D274 BEQ loc_D282 ; 0 = 순환이 멈춘다
        beq loc_D282
loc_D276:
        ; D276 LDB <<1,U ; 새 색
        tax
        ldy #1
        lda (rU),y
        sta z:rB
        sax
        ; D278 STB enemy_color_value
        ldx z:rB
        stx a:enemy_color_value
        ; D27B LDB <<2,U
        tax
        ldy #2
        lda (rU),y
        sta z:rB
        sax
        ; D27D STB K1_SPRITES1+$313
        ldx z:rB
        stx a:enemy_color_value+$01
        ; D280 LEAU <<3,U
        tay
        clc
        lda z:rU
        adc #3
        sta z:rU
        bcc L565_
        inc z:rU+1
L565_:
        tya
loc_D282:
        ; D282 STA enemy_color_timer ; 프레임 수와 위치
        sta a:enemy_color_timer
        ; D285 STU enemy_color_ptr
        ldx z:rU
        stx a:enemy_color_ptr+1
        ldx z:rU+1
        stx a:enemy_color_ptr
        ; D288 BRA loc_D228
        jmp loc_D228
loc_D28A:
        ; D28A RTS
        rts

; 바라보는 방향(-3)에서 원하는 방향(+$18)까지 가장 짧은 회전. 방향 0-15. 출력: B = turn_step = -7 ~ 8.
turn_amount:
        ; D39B STA <saved_a
        sta z:saved_a
        ; D39D LDA #$0B
        lda #$0B
        ; D39F STA IO_BANKSWITCH ; 표는 뱅크 B에 있다
        jsr setbank
        ; D3A2 LDA <saved_a
        lda z:saved_a
        ; D3A4 LDA <<-3,X ; 바라보는 방향: 표의 행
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
        ; D3A6 LDB <$18,X ; 방향: 열
        tax
        ldy #24
        lda (rX),y
        sta z:rB
        sax
        ; D3A9 LDU #turn_table
        ldx #<(turn_table)
        stx z:rU
        ldx #>(turn_table)
        stx z:rU+1
        ; D3AC LSLA  ; 16열
        asl a
        ; D3AD LSLA
        asl a
        ; D3AE LSLA
        asl a
        ; D3AF LSLA
        asl a
        ; D3B0 STA <tmpa0
        sta z:tmpa0
        ; D3B2 ADDB <tmpa0
        lda z:rB
        clc
        adc z:tmpa0
        sta z:rB
        ; D3B4 CLRA
        cla
        clc
        ; D3B5 LDB D,U ; 부호 있는 단계 수
        php
        tax
        clc
        lda z:rB
        adc z:rU
        sta z:rP
        txa
        adc z:rU+1
        sta z:rP+1
        txa
        tax
        lda (rP)
        sta z:rB
        sax
        plp
        ; D3B7 STB <turn_step
        ldx z:rB
        stx z:turn_step
        ; D3B9 RTS
        rts

; 공격할 플레이어를 고른다: 맞을 수 있는 쪽 중 가까운 플레이어. 출력: Y와 워드 +$1E = 플레이어 기록, +2 의 플래그 b1 = 플레이어 2.
target_nearest_player:
        ; D3BA LDA p1_obj
        lda a:p1_obj
        ; D3BD ANDA #$40 ; 플레이어 1: 맞을 수 있는가?
        and #$40
        ; D3BF BEQ loc_D408 ; 아님: 상태와 관계없이 플레이어 2
        bne *+5
        jmp loc_D408
        ; D3C1 LDA p2_obj
        lda a:p2_obj
        ; D3C4 ANDA #$40 ; 플레이어 2: 맞을 수 있는가?
        and #$40
        ; D3C6 BEQ loc_D3F9 ; 아님: 플레이어 1
        bne *+5
        jmp loc_D3F9
        ; D3C8 CLRA
        cla
        ; D3C9 LDB <<-$0C,X
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        tax
        lda (rP)
        sta z:rB
        sax
        ; D3CB SUBB p1_pos_h ; 둘 다: 플레이어 1까지의 x 거리(하위 바이트)
        tax
        lda z:rB
        sec
        sbc a:p1_pos_h
        sta z:rB
        sax
        ; D3CE BCC loc_D3D1
        bcs loc_D3D1
        ; D3D0 NEGB
        tax
        lda z:rB
        eor #$FF
        inc a
        sta z:rB
        sax
loc_D3D1:
        ; D3D1 STD <tmpa2
        sta z:tmpa2
        ldx z:rB
        stx z:tmpa2+1
        ; D3D3 LDB <<-$0A,X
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
        ; D3D5 SUBB p1_pos_v ; y 거리
        tax
        lda z:rB
        sec
        sbc a:p1_pos_v
        sta z:rB
        sax
        ; D3D8 BCC loc_D3DB
        bcs loc_D3DB
        ; D3DA NEGB
        tax
        lda z:rB
        eor #$FF
        inc a
        sta z:rB
        sax
loc_D3DB:
        ; D3DB ADDD <tmpa2 ; 둘의 합
        tax
        clc
        lda z:rB
        adc z:tmpa2+1
        sta z:rB
        txa
        adc z:tmpa2
        ; D3DD STD <tmpa2
        sta z:tmpa2
        ldx z:rB
        stx z:tmpa2+1
        ; D3DF CLRA
        cla
        ; D3E0 LDB <<-$0C,X
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        tax
        lda (rP)
        sta z:rB
        sax
        ; D3E2 SUBB p2_pos_h ; 플레이어 2도 같음
        tax
        lda z:rB
        sec
        sbc a:p2_pos_h
        sta z:rB
        sax
        ; D3E5 BCC loc_D3E8
        bcs loc_D3E8
        ; D3E7 NEGB
        tax
        lda z:rB
        eor #$FF
        inc a
        sta z:rB
        sax
loc_D3E8:
        ; D3E8 STD <tmpa4
        sta z:tmpa4
        ldx z:rB
        stx z:tmpa4+1
        ; D3EA LDB <<-$0A,X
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
        ; D3EC SUBB p2_pos_v ; y 거리
        tax
        lda z:rB
        sec
        sbc a:p2_pos_v
        sta z:rB
        sax
        ; D3EF BCC loc_D3F2
        bcs loc_D3F2
        ; D3F1 NEGB
        tax
        lda z:rB
        eor #$FF
        inc a
        sta z:rB
        sax
loc_D3F2:
        ; D3F2 ADDD <tmpa4 ; 합
        tax
        clc
        lda z:rB
        adc z:tmpa4+1
        sta z:rB
        txa
        adc z:tmpa4
        ; D3F4 CMPD <tmpa2 ; 플레이어 2가 더 가까운가?
        cmp z:tmpa2
        bne L577_
        ldx z:rB
        cpx z:tmpa2+1
L577_:
        rol a
        eor #1
        ror a
        ; D3F7 BCS loc_D408
        bcs loc_D408
loc_D3F9:
        ; D3F9 LDY #p1_rec ; 플레이어 1
        ldx #<(p1_rec)
        stx z:rY
        ldx #>(p1_rec)
        stx z:rY+1
        ; D3FD LDA <<2,X
        ldy #2
        lda (rX),y
        ; D3FF ANDA #$FD ; b1 = 0: 플레이어 1
        and #$FD
        ; D401 STA <<2,X
        ldy #2
        sta (rX),y
        ; D403 STY <$1E,X
        tax
        lda z:rY+1
        ldy #30
        sta (rX),y
        lda z:rY
        iny
        sta (rX),y
        txa
        ; D407 RTS
        rts
loc_D408:
        ; D408 LDY #p2_rec ; 플레이어 2
        ldx #<(p2_rec)
        stx z:rY
        ldx #>(p2_rec)
        stx z:rY+1
        ; D40C LDA <<2,X
        ldy #2
        lda (rX),y
        ; D40E ORA #$02 ; b1 = 1: 플레이어 2
        ora #$02
        ; D410 STA <<2,X
        ldy #2
        sta (rX),y
        ; D412 STY <$1E,X
        tax
        lda z:rY+1
        ldy #30
        sta (rX),y
        lda z:rY
        iny
        sta (rX),y
        txa
        ; D416 RTS
        rts

; 출력: 바이트 +$18 = 적에서 표적(+$1E)으로 향하는 방향 0-15. 표적이 맞을 수 없으면 그대로.
aim_at_target:
        ; D417 STA <saved_a
        sta z:saved_a
        ; D419 LDA #$0B
        lda #$0B
        ; D41B STA IO_BANKSWITCH
        jsr setbank
        ; D41E LDA <saved_a
        lda z:saved_a
        ; D420 JMP en_direction_to_target ; 코드는 뱅크 B에 있다
        jmp en_direction_to_target

; 출력: A = 의사 난수. 스크롤 거리, 두 플레이어의 x, 프레임 카운터, 직전 값으로 만든다.
random:
        ; D423 LDA <scroll_y_dist_lo ; 스크롤 거리의 하위 바이트
        lda z:scroll_y_dist_lo
        ; D425 ADDA <scroll_x_dist_lo
        clc
        adc z:scroll_x_dist_lo
        ; D427 ADDA p1_pos_h ; 플레이어 1의 x
        clc
        adc a:p1_pos_h
        ; D42A ADDA p2_pos_h ; 플레이어 2의 x
        clc
        adc a:p2_pos_h
        ; D42D RORA  ; 비트를 섞는다
        ror a
        ; D42E RORA
        ror a
        ; D42F RORA
        ror a
        ; D430 ADDA random_state ; 직전 값
        clc
        adc a:random_state
        ; D433 ADDA <frame_count
        clc
        adc a:frame_count
        ; D435 LSLA  ; * 4 + 프레임 카운터
        asl a
        ; D436 LSLA
        asl a
        ; D437 ADDA <frame_count
        clc
        adc a:frame_count
        ; D439 RORA
        ror a
        ; D43A RORA
        ror a
        ; D43B RORA
        ror a
        ; D43C STA random_state ; 새 상태
        sta a:random_state
        ; D43F RORA
        ror a
        ; D440 EORA random_state
        eor a:random_state
        ; D443 RTS
        rts

; 단계의 프레임을 줄이고 다음 속도를 읽는다. 출력: script_event. 플래그 b4는 x를, b5는 y를 멈추고 나머지는 호출한 쪽으로 간다. 적을 옮기지는 않는다.
motion_script_step:
        ; D474 STA <saved_a
        sta z:saved_a
        ; D476 LDA #$0B
        lda #$0B
        ; D478 STA IO_BANKSWITCH
        jsr setbank
        ; D47B LDA <saved_a
        lda z:saved_a
        ; D47D JMP en_move_script ; 코드는 뱅크 B에 있다
        jmp en_move_script

; 출력: 표적 +$1E 쪽으로 향하는 가속도 +6(x)과 +$12 (y), 거리별 표에서.
accel_to_target:
        ; D4E6 STA <saved_a
        sta z:saved_a
        ; D4E8 LDA #$0B
        lda #$0B
        ; D4EA STA IO_BANKSWITCH
        jsr setbank
        ; D4ED LDA <saved_a
        lda z:saved_a
        ; D4EF JMP en_speed_to_target ; 코드는 뱅크 B에 있다
        jmp far_s_en_speed_to_target

; 창 x $20-$E0, y $10-$E0 으로 하는 in_window.
in_window_middle:
        ; D58A LDU #middle_window
        ldx #<(middle_window)
        stx z:rU
        ldx #>(middle_window)
        stx z:rU+1

; 입력: U = x 최소, x 최대, y 최소, y 최대(워드). 출력: 캐리 설정 = 안. 스크롤 방향만 검사한다: 스테이지 종류 0-2는 y, 3-5는 x.
; script_event를 0으로 한다.
in_window:
        ; D58D STA <saved_a
        sta z:saved_a
        ; D58F LDA #$0B
        lda #$0B
        ; D591 STA IO_BANKSWITCH
        jsr setbank
        ; D594 LDA <saved_a
        lda z:saved_a
        ; D596 JMP en_in_range ; 코드는 뱅크 B에 있다
        jmp en_in_range
