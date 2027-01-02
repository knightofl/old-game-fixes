; CODE1: 아케이드 코드 C3F2 - CACD 를 옮긴 것(원본: src/main/room_events.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- door_timer_step: 열린 문을 $30프레임 뒤에 저절로 닫는다
; 매 프레임 한 번. 모든 문 칸(door_slots)을 훑는다. 닫히는 문 자리에 주인공이 있으면 door_phase = 4로
; 만들어 그 문을 통과해 나간 것으로 처리한다($C15A 루틴이 4를 보고 방을 바꾼다).
door_timer_step:
        ; C3F2 LDU #door_slots ; 문 칸 표의 처음부터
        ldx #<(door_slots)
        stx z:rU
        ldx #>(door_slots)
        stx z:rU+1
door_timer_loop:
        ; C3F5 LDA <<1,U ; 열린 문인가
        ldy #1
        lda (rU),y
        ; C3F7 BEQ door_timer_next ; 닫혀 있으면 다음 문
        bne *+5
        jmp door_timer_next
        ; C3F9 INC <<2,U ; 열려 있던 시간을 센다
        ldy #2
        lda (rU),y
        inc a
        sta (rU),y
        ; C3FB LDA <<2,U ; 다시 읽어
        ldy #2
        lda (rU),y
        ; C3FD CMPA #$30 ; $30프레임(약 0.8초)이 되면 닫는다
        cmp #$30
        ; C3FF BNE door_timer_next
        beq *+5
        jmp door_timer_next
        ; C401 CLR <<1,U ; 닫힌 상태로 바꾸고 시간도 되돌림
        ldy #1
        cla
        sta (rU),y
        ; C403 CLR <<2,U
        ldy #2
        cla
        sta (rU),y
        ; C405 LDY #door_zones ; 문 영역 표에서 이 문의 항목을 찾는다
        ldx #<(door_zones)
        stx z:rY
        ldx #>(door_zones)
        stx z:rY+1
        ; C409 LDA #$04 ; 영역 항목은 4바이트
        lda #$04
        ; C40B LDB ,U ; 문 번호
        tax
        lda (rU)
        sta z:rB
        sax
        ; C40D CMPB #$0D ; 13번 문부터는 표 중간에
        ldx z:rB
        cpx #$0D
        ; C40F BCS door_timer_zone
        bcc door_timer_zone
        ; C411 ADDB #$02 ; 문 1, 2가 한 번 더 나오므로 두 항목을 건너뜀
        tax
        lda z:rB
        clc
        adc #$02
        sta z:rB
        sax
door_timer_zone:
        ; C413 DECB  ; 문 번호는 1부터
        dec z:rB
        ; C414 MUL
        jsr mul8
        ; C415 LEAY D,Y ; Y = 이 문의 영역 항목
        tax
        clc
        lda z:rB
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        ; C417 LDA obj0_y ; 주인공 Y
        lda a:obj0_y
        ; C41A CMPA <<1,Y ; 주인공이 문턱보다 위쪽(Y가 큼)에 있고
        ldy #1
        cmp (rY),y
        ; C41C BLS door_timer_close ; 문턱 아래면 통과가 아님
        bcc door_timer_close
        beq door_timer_close
        ; C41E LDA obj0_x ; 주인공 X
        lda a:obj0_x
        ; C421 CMPA <<3,Y ; X가 문 폭 안에 들어 있으면
        ldy #3
        cmp (rY),y
        ; C423 BHI door_timer_close ; 오른쪽으로 벗어남
        beq L596_
        bcs door_timer_close
L596_:
        ; C425 CMPA <<2,Y
        ldy #2
        cmp (rY),y
        ; C427 BCS door_timer_close ; 왼쪽으로 벗어남
        bcc door_timer_close
        ; C429 LDA #$04 ; 4 = 문을 통과함
        lda #$04
        ; C42B STA door_phase ; 닫히는 문 안에 있으므로 나간 것으로 친다
        sta a:door_phase
door_timer_close:
        ; C42E LDA ,U ; 문 번호로
        lda (rU)
        ; C430 DECA
        dec a
        ; C431 ADDA #$16 ; 닫힌 문 그림은 $16번부터
        clc
        adc #$16
        ; C433 PSHS U ; U는 다음 문을 찾을 때 필요
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ; C435 JSR draw_door ; 닫힌 문을 그린다
        jsr draw_door
        ; C438 PULS U
        plx
        stx z:rU+1
        plx
        stx z:rU
        ; C43A JSR door_close_sound ; 문 닫는 소리
        jsr door_close_sound
door_timer_next:
        ; C43D LEAU <<8,U ; 다음 문 칸
        tay
        clc
        lda z:rU
        adc #8
        sta z:rU
        bcc L597_
        inc z:rU+1
L597_:
        tya
        ; C43F TST <<-1,U ; 앞 칸의 +7 비트 7이 서 있으면 끝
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
        ; C441 BPL door_timer_loop
        bmi *+5
        jmp door_timer_loop
        ; C443 RTS  ; 모든 문을 처리함
        rts

; ---- draw_door: 문 하나를 화면에 그린다
; A = 그림 번호(0-21 열린 문, 22-43 닫힌 문), U = 문 칸. door_gfx_idx에서 (타일 묶음, 색 묶음) 번호를 얻어
; 비디오 RAM과 색 RAM에 각각 20바이트(가로 4칸 x 세로 5칸)를 복사한다.
draw_door:
        ; C444 LSLA  ; 표 항목은 2바이트
        asl a
        ; C445 LDX <<3,U ; 문 왼쪽 끝의 색 RAM 주소
        tax
        ldy #3
        lda (rU),y
        sta z:rX+1
        iny
        lda (rU),y
        sta z:rX
        sax
        ; C447 STX <tmp_55 ; 색을 칠할 때 다시 쓰려고 보관
        ldx z:rX
        stx a:tmp_55+1
        ldx z:rX+1
        stx a:tmp_55
        ; C449 LDU #door_gfx_idx ; 문 번호별 그림 표
        ldx #<(door_gfx_idx)
        stx z:rU
        ldx #>(door_gfx_idx)
        stx z:rU+1
        ; C44C LDD A,U ; A = 타일 묶음, B = 색 묶음 번호
        tay
        lda (rU),y
        tax
        iny
        lda (rU),y
        sta z:rB
        txa
        ; C44E STD <tmp_53 ; 둘 다 보관
        sta a:tmp_53
        ldx z:rB
        stx a:tmp_53+1
        ; C450 LDY #door_tile_ptr ; 타일 묶음 포인터 표
        ldx #<(door_tile_ptr)
        stx z:rY
        ldx #>(door_tile_ptr)
        stx z:rY+1
        ; C454 LEAX >$400,X ; 색 RAM + $400 = 비디오 RAM
        tay
        clc
        lda z:rX
        adc #<(1024)
        sta z:rX
        lda z:rX+1
        adc #>(1024)
        sta z:rX+1
        tya
        ; C458 LSLA  ; 포인터 표 색인
        asl a
        ; C459 LDU A,Y ; U = 타일 묶음
        tay
        lda (rY),y
        sta z:rU+1
        iny
        lda (rY),y
        sta z:rU
        ; C45B JSR copy_door_block ; 타일을 먼저 그린다
        jsr copy_door_block
        ; C45E LDX <tmp_55 ; 이번에는 색 RAM
        ldx a:tmp_55+1
        stx z:rX
        ldx a:tmp_55
        stx z:rX+1
        ; C460 LDY #door_color_ptr ; 색 묶음 포인터 표
        ldx #<(door_color_ptr)
        stx z:rY
        ldx #>(door_color_ptr)
        stx z:rY+1
        ; C464 LDD <tmp_53 ; 보관한 색 묶음 번호
        ldx a:tmp_53+1
        stx z:rB
        lda a:tmp_53
        ; C466 LSLB
        asl z:rB
        ; C467 LDU B,Y ; U = 색 묶음
        ldy z:rB
        lda (rY),y
        sta z:rU+1
        iny
        lda (rY),y
        sta z:rU
        ; C469 JMP copy_door_block ; 색을 칠하고 돌아감
        bra copy_door_block

; ---- copy_door_block: U의 20바이트를 X에 5바이트씩 4줄로 복사한다
copy_door_block:
        ; C46C LDA #$04 ; 가로 4칸
        lda #$04
        ; C46E STA <tmp_50 ; 줄 수를 센다
        sta a:tmp_50
copy_door_col:
        ; C470 LDA #$05 ; 세로 5칸
        lda #$05
copy_door_cell:
        ; C472 LDB ,U+ ; 묶음에서 한 바이트
        tax
        lda (rU)
        sta z:rB
        sax
        inc z:rU
        bne L598_
        inc z:rU+1
L598_:
        ; C474 STB ,X+
        jsr vstB_X0
        inc z:rX
        bne L599_
        inc z:rX+1
L599_:
        ; C476 DECA
        dec a
        ; C477 BNE copy_door_cell
        bne copy_door_cell
        ; C479 LEAX <$1B,X ; 이미 5칸 갔으므로 $1B를 더해 옆 칸($20)으로
        tay
        clc
        lda z:rX
        adc #27
        sta z:rX
        bcc L600_
        inc z:rX+1
L600_:
        tya
        ; C47C DEC <tmp_50 ; 네 줄을 다 그릴 때까지
        dec a:tmp_50
        ; C47E BNE copy_door_col
        bne copy_door_col
        ; C480 RTS  ; 문 하나를 다 그림
        rts

; ---- find_door: 주인공이 어느 문 앞에 있는지 찾는다
; 돌려주는 값: 캐리 1 = 문 앞, U = 문 영역 항목(door_zones), Y = 행선지 항목(door_dest).
; 문턱에서 2픽셀 이내면 door_phase = 2로 하고 문 높이와 X 범위를 door_y부터 3바이트에 남긴다.
find_door:
        ; C481 LDX #obj0_ix ; X = 주인공
        ldx #<(obj0_ix)
        stx z:rX
        ldx #>(obj0_ix)
        stx z:rX+1
        ; C484 LDU #door_dest ; 문 배치 표
        ldx #<(door_dest)
        stx z:rU
        ldx #>(door_dest)
        stx z:rU+1
        ; C487 LDA <loops_done ; 마친 바퀴 수의 하위 2비트로 문 배치가 바뀐다
        lda a:loops_done
        ; C489 ANDA #$03 ; 배치 번호 0-3
        and #$03
        ; C48B LSLA  ; 배치 네 가지 중 하나
        asl a
        ; C48C LDU A,U
        tay
        lda (rU),y
        sta z:rT
        iny
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
        ; C48E LDA <stage ; 방 번호로
        lda a:stage
        ; C490 LSLA
        asl a
        ; C491 LDY A,U ; Y = 이 방 문들의 행선지 목록
        tay
        tax
        lda (rU),y
        sta z:rY+1
        iny
        lda (rU),y
        sta z:rY
        sax
        ; C494 LDU #door_zone_ptr ; 방별 문 영역 표
        ldx #<(door_zone_ptr)
        stx z:rU
        ldx #>(door_zone_ptr)
        stx z:rU+1
        ; C497 LDU A,U ; U = 이 방 문들의 영역 목록
        tay
        lda (rU),y
        sta z:rT
        iny
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
find_door_loop:
        ; C499 LDA <<-$0A,X ; 주인공 Y가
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
        ; C49B ADDA #$02 ; 문턱보다 2픽셀 아래까지는 문 앞으로 본다
        clc
        adc #$02
        ; C49D CMPA <<1,U
        ldy #1
        cmp (rU),y
        ; C49F BCS find_door_below ; 그보다 아래면 문 높이의 넓은 범위인지 확인
        bcc find_door_below
        ; C4A1 SUBA #$02
        sec
        sbc #$02
        ; C4A3 CMPA <<1,U ; 문턱보다 위에 있으면
        ldy #1
        cmp (rU),y
        ; C4A5 BHI find_door_none ; 문 앞이 아님(목록이 위쪽 문부터라 더 볼 필요 없음)
        beq L601_
        bcc *+5
        jmp find_door_none
L601_:
        ; C4A7 BRA find_door_x
        bra find_door_x
find_door_below:
        ; C4A9 ADDA #$18 ; 문턱에서 $1A픽셀보다 더 아래면
        clc
        adc #$18
        ; C4AB CMPA <<1,U
        ldy #1
        cmp (rU),y
        ; C4AD BCS find_door_next ; 더 낮은 문을 계속 찾음
        bcc find_door_next
        ; C4AF BRA find_door_none ; 층 사이에 있으므로 문 없음
        jmp find_door_none
find_door_x:
        ; C4B1 CLRB
        stz z:rB
        ; C4B2 LDA <<-$0C,X ; 주인공 X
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
        ; C4B4 CMPA <<2,U ; 문의 왼쪽 끝보다 왼쪽
        ldy #2
        cmp (rU),y
        ; C4B6 BCS find_door_next
        bcc find_door_next
        ; C4B8 CMPA <<3,U ; 문의 오른쪽 끝보다 오른쪽
        ldy #3
        cmp (rU),y
        ; C4BA BHI find_door_next
        beq L602_
        bcs find_door_next
L602_:
        ; C4BC INCB  ; 2 = 문 앞에 섬
        inc z:rB
        ; C4BD INCB
        inc z:rB
        ; C4BE STB door_phase
        ldx z:rB
        stx a:door_phase
        ; C4C1 LDD <<2,U ; 문의 X 범위와
        ldy #3
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; C4C3 STD door_xmin
        sta a:door_xmin
        ldx z:rB
        stx a:door_xmin+1
        ; C4C6 LDA <<1,U ; 문턱 높이를 문 통과 이동 루틴이 쓰도록 남김
        ldy #1
        lda (rU),y
        ; C4C8 STA door_y
        sta a:door_y
        ; C4CB COMB  ; CLRB 다음의 COMB는 캐리를 세우기 위한 것
        lda z:rB
        eor #$FF
        sta z:rB
        sec
        ; C4CC RTS
        rts
find_door_next:
        ; C4CD LEAY <<3,Y ; 행선지 항목은 3바이트
        tay
        clc
        lda z:rY
        adc #3
        sta z:rY
        bcc L603_
        inc z:rY+1
L603_:
        tya
        ; C4CF LEAU <<4,U ; 영역 항목은 4바이트
        tay
        clc
        lda z:rU
        adc #4
        sta z:rU
        bcc L604_
        inc z:rU+1
L604_:
        tya
        ; C4D1 TST <<-4,U ; 방금 본 항목의 비트 7이 마지막 표시
        tax
        clc
        lda z:rU
        adc #<(-4)
        sta z:rP
        lda z:rU+1
        adc #>(-4)
        sta z:rP+1
        txa
        lda (rP)
        ; C4D3 BPL find_door_loop ; 마지막 항목까지 본다
        bmi *+5
        jmp find_door_loop
find_door_none:
        ; C4D5 CLRA  ; 캐리 0 = 문 앞이 아님
        cla
        ; C4D6 CLR door_phase ; 문 상태도 지움
        stz a:door_phase
        clc
        ; C4D9 RTS  ; 문을 찾지 못함
        rts

; ---- blink_door: 복도(방 1, 3)에서 열 수 있는 문의 한 줄을 깜박인다
; U = 문 칸. 색 RAM 다섯 칸의 색을 4프레임마다 2번과 0번으로 바꾼다. 다른 방에서는 아무 일도 하지 않는다.
blink_door:
        ; C4DA LDA <stage
        lda a:stage
        ; C4DC CMPA #$01 ; 방 1
        cmp #$01
        ; C4DE BEQ loc_C4E4
        beq loc_C4E4
        ; C4E0 CMPA #$03 ; 방 3
        cmp #$03
        ; C4E2 BNE blink_done ; 복도가 아니면 끝
        bne blink_done
loc_C4E4:
        ; C4E4 LDA <frame_lo ; 4프레임마다 바뀌는 비트
        lda a:frame_lo
        ; C4E6 ANDA #$04
        and #$04
        ; C4E8 BNE unblink_door ; 절반은 원래 색으로
        bne unblink_door
        ; C4EA LDY <<3,U ; 문의 색 RAM 주소
        ldy #3
        lda (rU),y
        sta z:rY+1
        iny
        lda (rU),y
        sta z:rY
        ; C4ED BRA blink_draw ; 절반은 강조색으로
        bra blink_draw

; ---- unblink_door: 깜박이던 문(door_rec_ptr)의 색을 0번으로 되돌린다
unblink_door:
        ; C4EF LDA <stage
        lda a:stage
        ; C4F1 CMPA #$01 ; 방 1
        cmp #$01
        ; C4F3 BEQ unblink_draw
        beq unblink_draw
        ; C4F5 CMPA #$03 ; 방 3
        cmp #$03
        ; C4F7 BNE blink_done
        bne blink_done
unblink_draw:
        ; C4F9 LDU door_rec_ptr ; 마지막으로 다가간 문
        ldx a:door_rec_ptr+1
        stx z:rU
        ldx a:door_rec_ptr
        stx z:rU+1
        ; C4FC LDY <<3,U ; 그 문의 색 RAM 주소
        ldy #3
        lda (rU),y
        sta z:rY+1
        iny
        lda (rU),y
        sta z:rY
        ; C4FF LDB #$05 ; 가로 다섯 칸
        ldx #$05
        stx z:rB
unblink_loop:
        ; C501 LDA ,Y
        lda (rY)
        ; C503 ANDA #$F0 ; 색 번호만 0으로, 나머지 속성은 유지
        and #$F0
        ; C505 STA ,Y ; 색 0
        jsr vstA_Y0
        ; C507 LEAY <$20,Y ; 오른쪽 옆 칸
        tay
        clc
        lda z:rY
        adc #32
        sta z:rY
        bcc L605_
        inc z:rY+1
L605_:
        tya
        ; C50A DECB
        dec z:rB
        ; C50B BNE unblink_loop
        bne unblink_loop
        ; C50D BRA blink_done ; 끝
        bra blink_done
blink_draw:
        ; C50F LDB #$05 ; 가로 다섯 칸
        ldx #$05
        stx z:rB
blink_door_loop:
        ; C511 LDA ,Y
        lda (rY)
        ; C513 ANDA #$F0 ; 속성은 두고
        and #$F0
        ; C515 ORA #$02 ; 색 2번으로 강조
        ora #$02
        ; C517 STA ,Y
        jsr vstA_Y0
        ; C519 LEAY <$20,Y ; 오른쪽 옆 칸
        tay
        clc
        lda z:rY
        adc #32
        sta z:rY
        bcc L606_
        inc z:rY+1
L606_:
        tya
        ; C51C DECB
        dec z:rB
        ; C51D BNE blink_door_loop
        bne blink_door_loop
blink_done:
        ; C51F RTS
        rts

; ---- check_player_hit: 방마다 다른 적/물건과 주인공의 충돌을 검사한다
; 맞으면 player_caught = 1. 이 값은 $9B86 루틴이 보고 game_state 6으로 넘긴다.
check_player_hit:
        ; C520 LDA obj0_state
        lda a:obj0_state
        ; C523 CMPA #$02 ; 주인공 상태 2에서는 검사하지 않음
        cmp #$02
        ; C525 BEQ blink_done ; 상태 2면 아무 검사도 하지 않음
        beq blink_done
        ; C527 LDU #player_hit_tbl
        ldx #<(player_hit_tbl)
        stx z:rU
        ldx #>(player_hit_tbl)
        stx z:rU+1
        ; C52A LDA <stage ; 방 번호로 검사 루틴을 고른다
        lda a:stage
        ; C52C LSLA
        asl a
        ; C52D JMP [A,U] ; 루틴이 check_player_hit을 부른 곳으로 바로 돌아감
        tax
        jmp (T_C52D,x)

; ---- hit_room0: 방 0 - 적 obj1, 물건 sub0, sub1-sub4
hit_room0:
        ; C52F JSR hit_obj1 ; 쫓아오는 적
        jsr hit_obj1
        ; C532 JSR hit_sub0 ; 날아오는 물건 하나
        jsr hit_sub0
        ; C535 JMP hit_subs4 ; 나머지 물건 넷
        jmp hit_subs4

; ---- hit_obj1: obj1에 닿았는지 검사
hit_obj1:
        ; C538 LDU #obj1_ix ; 가장 기본이 되는 적
        ldx #<(obj1_ix)
        stx z:rU
        ldx #>(obj1_ix)
        stx z:rU+1
        ; C53B BSR test_enemy_safe ; 닿았는지 검사
        jsr test_enemy_safe
        ; C53D BCC hit_obj1_done ; 닿지 않음
        bcc hit_obj1_done
        ; C53F JSR snd_enemy_touch ; 잡힌 소리($1C)
        jsr snd_enemy_touch
        ; C542 LDA #$01
        lda #$01
        ; C544 STA <player_caught ; 잡힘
        sta a:player_caught
hit_obj1_done:
        ; C546 RTS
        rts

; ---- test_enemy_safe: 주인공이 동작 중(+$12 비트 0)이면 닿지 않은 것으로 하고, 아니면 test_enemy
test_enemy_safe:
        ; C547 LDA obj0_flags
        lda a:obj0_flags
        ; C54A ANDA #$01 ; 비트 0이 서 있는 동안은 잡히지 않음
        and #$01
        ; C54C BNE test_enemy_no
        beq *+5
        jmp test_enemy_no

; ---- test_enemy: 적 U와 주인공의 거리를 재어 닿았으면 캐리 1
; 기본 범위는 X 7픽셀, Y 5픽셀 이내. 방 1, 3의 obj1만 X 9픽셀이다.
test_enemy:
        ; C54E LDA <<-$10,U ; 사용 중인 적인가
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
        ; C550 BEQ test_enemy_no
        bne *+5
        jmp test_enemy_no
        ; C552 LDA <<-$0F,U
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
        ; C554 CMPA #$0A ; 상태 $0A = 쓰러져 있음, 닿아도 괜찮음
        cmp #$0A
        ; C556 BEQ test_enemy_no ; 쓰러진 적은 지나쳐도 된다
        beq test_enemy_no
        ; C558 LDA obj0_x ; X 거리
        lda a:obj0_x
        ; C55B SUBA <<-$0C,U ; 적의 X
        tax
        clc
        lda z:rU
        adc #<(-12)
        sta z:rP
        lda z:rU+1
        adc #>(-12)
        sta z:rP+1
        txa
        sec
        sbc (rP)
        ; C55D LDB <stage
        ldx a:stage
        stx z:rB
        ; C55F CMPB #$01 ; 방 1
        ldx z:rB
        cpx #$01
        ; C561 BEQ test_enemy_wide
        beq test_enemy_wide
        ; C563 CMPB #$03 ; 방 3
        ldx z:rB
        cpx #$03
        ; C565 BEQ test_enemy_wide
        beq test_enemy_wide
test_enemy_near:
        ; C567 ADDA #$07 ; 좌우 7픽셀 이내
        clc
        adc #$07
        ; C569 CMPA #$0E
        cmp #$0E
        ; C56B BHI test_enemy_no ; 좌우로 떨어져 있음
        beq L607_
        bcs test_enemy_no
L607_:
        ; C56D BRA test_enemy_y
        bra test_enemy_y
test_enemy_wide:
        ; C56F CMPU #obj1_ix ; 복도의 obj1인가
        ldx z:rU+1
        cpx #>(obj1_ix)
        bne L608_
        ldx z:rU
        cpx #<(obj1_ix)
L608_:
        ; C573 BNE test_enemy_near
        bne test_enemy_near
        ; C575 ADDA #$09 ; 복도에서는 좌우 9픽셀 이내
        clc
        adc #$09
        ; C577 CMPA #$12
        cmp #$12
        ; C579 BHI test_enemy_no ; 좌우로 떨어져 있음
        beq L609_
        bcs test_enemy_no
L609_:
test_enemy_y:
        ; C57B LDA obj0_y ; Y 거리
        lda a:obj0_y
        ; C57E SUBA <<-$0A,U
        tax
        clc
        lda z:rU
        adc #<(-10)
        sta z:rP
        lda z:rU+1
        adc #>(-10)
        sta z:rP+1
        txa
        sec
        sbc (rP)
        ; C580 ADDA #$05 ; 위아래 5픽셀 이내
        clc
        adc #$05
        ; C582 CMPA #$0A
        cmp #$0A
        ; C584 BHI test_enemy_no ; 위아래로 떨어져 있음
        beq L610_
        bcs test_enemy_no
L610_:
        ; C586 COMA  ; 캐리 1 = 닿음
        eor #$FF
        sec
        ; C587 RTS
        rts
test_enemy_no:
        ; C588 CLRA  ; 캐리 0 = 닿지 않음
        cla
        clc
        ; C589 RTS
        rts

; ---- hit_sub0: 작은 객체 sub0이 주인공의 두 번째 스프라이트에 맞았는지 검사
hit_sub0:
        ; C58A LDA <player_caught ; 이미 맞았으면 그만
        lda a:player_caught
        ; C58C BNE hit_sub0_done
        bne hit_sub0_done
        ; C58E LDA sub0_on ; sub0이 날고 있는가
        lda a:sub0_on
        ; C591 BEQ hit_sub0_done
        beq hit_sub0_done
        ; C593 LDA obj0_x2 ; 주인공 두 번째 스프라이트와의 X 거리
        lda a:obj0_x2
        ; C596 SUBA sub0_x
        sec
        sbc a:sub0_x
        ; C599 ADDA #$07 ; 좌우 7픽셀 이내
        clc
        adc #$07
        ; C59B CMPA #$0E
        cmp #$0E
        ; C59D BHI hit_sub0_done ; X가 떨어져 있음
        beq L611_
        bcs hit_sub0_done
L611_:
        ; C59F LDA obj0_y2 ; Y 거리
        lda a:obj0_y2
        ; C5A2 SUBA sub0_y
        sec
        sbc a:sub0_y
        ; C5A5 ADDA #$06 ; 위아래 6픽셀 이내
        clc
        adc #$06
        ; C5A7 CMPA #$0C
        cmp #$0C
        ; C5A9 BHI hit_sub0_done ; Y가 떨어져 있음
        beq L612_
        bcs hit_sub0_done
L612_:
        ; C5AB LDA #$01 ; 맞음 (여기서는 소리를 내지 않음)
        lda #$01
        ; C5AD STA <player_caught
        sta a:player_caught
hit_sub0_done:
        ; C5AF RTS
        rts
hit_subs4:
        ; C5B0 TST <player_caught ; 이미 맞았으면 그만
        ldx a:player_caught
        ; C5B2 BNE hit_subs_done
        beq *+5
        jmp hit_subs_done
        ; C5B4 LDX #sub1_ix ; sub1부터
        ldx #<(sub1_ix)
        stx z:rX
        ldx #>(sub1_ix)
        stx z:rX+1
        ; C5B7 LDA #$04 ; 네 개
        lda #$04
        ; C5B9 STA <tmp_50
        sta a:tmp_50
hit_subs_loop:
        ; C5BB TST <<-$10,X ; 사용 중인가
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
        ; C5BD BEQ hit_subs_next
        beq hit_subs_next
        ; C5BF TST <<8,X ; +$18이 0이 아니면 해가 없는 상태로 봄
        ldy #8
        lda (rX),y
        ; C5C1 BNE hit_subs_next
        bne hit_subs_next
        ; C5C3 LDA obj0_x2 ; X 거리
        lda a:obj0_x2
        ; C5C6 SUBA <<-$0C,X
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
        ; C5C8 ADDA #$07 ; 좌우 7픽셀 이내
        clc
        adc #$07
        ; C5CA CMPA #$0E
        cmp #$0E
        ; C5CC BHI hit_subs_next ; X가 떨어져 있음
        beq L613_
        bcs hit_subs_next
L613_:
        ; C5CE LDA obj0_y2 ; Y 거리
        lda a:obj0_y2
        ; C5D1 SUBA <<-$0A,X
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
        ; C5D3 ADDA #$06 ; 위아래 6픽셀 이내
        clc
        adc #$06
        ; C5D5 CMPA #$0C
        cmp #$0C
        ; C5D7 BHI hit_subs_next ; Y가 떨어져 있음
        beq L614_
        bcs hit_subs_next
L614_:
        ; C5D9 LDA #$01 ; 맞음
        lda #$01
        ; C5DB STA <player_caught
        sta a:player_caught
        ; C5DD RTS
        rts
hit_subs_next:
        ; C5DE LEAX <$20,X ; 작은 객체는 $20바이트 간격
        tay
        clc
        lda z:rX
        adc #32
        sta z:rX
        bcc L615_
        inc z:rX+1
L615_:
        tya
        ; C5E1 DEC <tmp_50 ; 다음 물건
        dec a:tmp_50
        ; C5E3 BNE hit_subs_loop
        bne hit_subs_loop
hit_subs_done:
        ; C5E5 RTS
        rts

; ---- hit_room1: 방 1(그리고 2, 3) - 적 obj1, obj13, obj3
; 문에 밀려 벽에 부딪혀 멈춘 적(+$1E = 1)은 닿아도 잡히지 않는다.
hit_room1:
        ; C5E6 LDA obj1_flung ; obj1이 문에 맞아 멈춰 있으면
        lda a:obj1_flung
        ; C5E9 BNE hit_room1_b ; 검사하지 않음
        bne hit_room1_b
        ; C5EB JSR hit_obj1 ; obj1과의 충돌
        jsr hit_obj1
hit_room1_b:
        ; C5EE LDA <player_caught ; 이미 잡혔으면 그만
        lda a:player_caught
        ; C5F0 BNE hit_enemy_done
        bne hit_enemy_done
        ; C5F2 BSR hit_obj13 ; 두 번째 적
        jsr hit_obj13
        ; C5F4 LDA <player_caught ; obj13에게 잡혔으면 그만
        lda a:player_caught
        ; C5F6 BNE hit_enemy_done
        bne hit_enemy_done
        ; C5F8 LDU #obj3_ix ; 세 번째 적 obj3
        ldx #<(obj3_ix)
        stx z:rU
        ldx #>(obj3_ix)
        stx z:rU+1
        ; C5FB LDA <<2,U ; +$12가 0이면 검사하지 않음
        ldy #2
        lda (rU),y
        ; C5FD BEQ hit_enemy_done ; obj3이 아직 나오지 않음
        beq hit_enemy_done
        ; C5FF LDA <<-$0F,U ; 상태 0일 때만 검사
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
        ; C601 BNE hit_enemy_done
        bne hit_enemy_done
        ; C603 BRA hit_enemy_u ; obj13과 같은 처리로
        bra hit_enemy_u

; ---- hit_obj13: obj13에 닿았는지 검사 (문에 맞아 멈춰 있으면 제외)
hit_obj13:
        ; C605 LDU #obj13_ix
        ldx #<(obj13_ix)
        stx z:rU
        ldx #>(obj13_ix)
        stx z:rU+1
        ; C608 LDA <<$0E,U ; 문에 맞아 멈춰 있음
        ldy #14
        lda (rU),y
        ; C60A BNE hit_enemy_done ; 멈춰 있으면 해가 없음
        bne hit_enemy_done
hit_enemy_u:
        ; C60C JSR test_enemy ; 거리 검사
        jsr test_enemy
        ; C60F BCC hit_enemy_done ; 닿지 않음
        bcc hit_enemy_done
        ; C611 JSR snd_enemy_touch ; 잡힌 소리
        jsr snd_enemy_touch
        ; C614 LDA #$01
        lda #$01
        ; C616 STA <player_caught ; 잡힘
        sta a:player_caught
hit_enemy_done:
        ; C618 RTS
        rts

; ---- hit_room4: 방 4 - 방 1의 적들에 obj9와 날아오는 sub0을 더함
hit_room4:
        ; C61D BSR hit_room1 ; obj1, obj13, obj3
        jsr hit_room1
        ; C61F BSR hit_obj9 ; obj9
        jsr hit_obj9
        ; C621 JMP hit_sub0 ; 날아오는 물건
        jmp hit_sub0

; ---- hit_obj9: obj9에 닿았는지 검사
hit_obj9:
        ; C624 LDA <player_caught ; 이미 잡혔으면 그만
        lda a:player_caught
        ; C626 BNE hit_obj9_done
        bne hit_obj9_done
        ; C628 LDU #obj9_ix
        ldx #<(obj9_ix)
        stx z:rU
        ldx #>(obj9_ix)
        stx z:rU+1
        ; C62B JSR test_enemy ; 거리 검사
        jsr test_enemy
        ; C62E BCC hit_obj9_done ; 닿지 않음
        bcc hit_obj9_done
        ; C630 JSR snd_enemy_touch ; 잡힌 소리
        jsr snd_enemy_touch
        ; C633 LDA #$01
        lda #$01
        ; C635 STA <player_caught ; 잡힘
        sta a:player_caught
hit_obj9_done:
        ; C637 RTS
        rts

; ---- hit_room5: 방 5 - 방 4의 검사에 obj10과 작은 객체 sub1, sub2를 더함
hit_room5:
        ; C638 BSR hit_room4 ; 방 4와 같은 적들
        jsr hit_room4
        ; C63A BSR hit_obj10 ; obj10
        jsr hit_obj10
        ; C63C BRA hit_subs2 ; 작은 객체 둘
        bra hit_subs2

; ---- hit_obj10: obj10에 닿았는지 검사
hit_obj10:
        ; C63E LDA <player_caught ; 이미 잡혔으면 그만
        lda a:player_caught
        ; C640 BNE hit_obj10_done
        bne hit_obj10_done
        ; C642 LDU #obj10_ix
        ldx #<(obj10_ix)
        stx z:rU
        ldx #>(obj10_ix)
        stx z:rU+1
        ; C645 JSR test_enemy ; 거리 검사
        jsr test_enemy
        ; C648 BCC hit_obj10_done ; 닿지 않음
        bcc hit_obj10_done
        ; C64A JSR snd_enemy_touch ; 잡힌 소리
        jsr snd_enemy_touch
        ; C64D LDA #$01
        lda #$01
        ; C64F STA <player_caught ; 잡힘
        sta a:player_caught
hit_obj10_done:
        ; C651 RTS
        rts
hit_subs2:
        ; C652 TST <player_caught ; 이미 맞았으면 그만
        ldx a:player_caught
        ; C654 BNE hit_obj10_done
        bne hit_obj10_done
        ; C656 LDX #sub1_ix ; sub1과 sub2
        ldx #<(sub1_ix)
        stx z:rX
        ldx #>(sub1_ix)
        stx z:rX+1
        ; C659 LDA #$02 ; 두 개만 검사
        lda #$02
        ; C65B STA <tmp_50
        sta a:tmp_50
        ; C65D JMP hit_subs_loop ; 나머지는 방 0과 같은 반복문
        jmp hit_subs_loop

; ---- hit_room6: 방 6 - 적 obj1, obj2, obj3
hit_room6:
        ; C660 LDU #obj1_ix
        ldx #<(obj1_ix)
        stx z:rU
        ldx #>(obj1_ix)
        stx z:rU+1
        ; C663 LDA #$03 ; 적 셋
        lda #$03
        ; C665 STA <tmp_50
        sta a:tmp_50
hit_room6_loop:
        ; C667 LDA <player_caught ; 이미 잡혔으면 더 보지 않음
        lda a:player_caught
        ; C669 BNE hit_room6_next
        bne hit_room6_next
        ; C66B JSR test_enemy ; 적 한 명 검사
        jsr test_enemy
        ; C66E BCC hit_room6_next ; 닿지 않음
        bcc hit_room6_next
        ; C670 JSR snd_enemy_touch ; 잡힌 소리
        jsr snd_enemy_touch
        ; C673 LDA #$01
        lda #$01
        ; C675 STA <player_caught ; 잡힘
        sta a:player_caught
        ; C677 RTS
        rts
hit_room6_next:
        ; C678 LEAU <$38,U ; 객체는 $38바이트 간격
        tay
        clc
        lda z:rU
        adc #56
        sta z:rU
        bcc L616_
        inc z:rU+1
L616_:
        tya
        ; C67B DEC <tmp_50 ; 셋을 모두 볼 때까지
        dec a:tmp_50
        ; C67D BNE hit_room6_loop
        bne hit_room6_loop
        ; C67F RTS
        rts

; ---- bump_objects: 방 2에서 주인공이 객체 obj2-obj11에 부딪히면 튕겨 나가는 상태로 만든다
; X 11픽셀, Y 9픽셀 이내면 주인공 상태 6. 어느 쪽에서 부딪혔는지는 caught_side에 남긴다.
bump_objects:
        ; C680 LDX #obj0_ix ; X = 주인공
        ldx #<(obj0_ix)
        stx z:rX
        ldx #>(obj0_ix)
        stx z:rX+1
        ; C683 LDU #obj2_on
        ldx #<(obj2_on)
        stx z:rU
        ldx #>(obj2_on)
        stx z:rU+1
        ; C686 LDB #$0A ; 객체 열 개
        ldx #$0A
        stx z:rB
bump_loop:
        ; C688 LDA ,U ; 쓰고 있는 객체인가
        lda (rU)
        ; C68A BEQ bump_next ; 빈 객체
        beq bump_next
        ; C68C LDA <<-$0C,X ; X 거리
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
        ; C68E SUBA <<4,U
        sec
        ldy #4
        sbc (rU),y
        ; C690 CLR caught_side ; 0 = 주인공이 객체의 오른쪽
        stz a:caught_side
        ; C693 TSTA
        tax
        ; C694 BPL bump_range ; 부호로 좌우를 가림
        bpl bump_range
        ; C696 INC caught_side ; 1 = 주인공이 왼쪽
        inc a:caught_side
bump_range:
        ; C699 ADDA #$0B ; 좌우 11픽셀 이내
        clc
        adc #$0B
        ; C69B CMPA #$16
        cmp #$16
        ; C69D BHI bump_next ; X가 떨어져 있음
        beq L617_
        bcs bump_next
L617_:
        ; C69F LDA <<-$0A,X ; Y 거리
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
        ; C6A1 SUBA <<6,U
        sec
        ldy #6
        sbc (rU),y
        ; C6A3 ADDA #$09 ; 위아래 9픽셀 이내
        clc
        adc #$09
        ; C6A5 CMPA #$12
        cmp #$12
        ; C6A7 BCS bump_found
        bcc bump_found
bump_next:
        ; C6A9 LEAU <$38,U
        tay
        clc
        lda z:rU
        adc #56
        sta z:rU
        bcc L618_
        inc z:rU+1
L618_:
        tya
        ; C6AC DECB
        dec z:rB
        ; C6AD BNE bump_loop ; 열 개를 모두 확인
        bne bump_loop
        ; C6AF BRA bump_done ; 부딪힌 것이 없음
        bra bump_done
bump_found:
        ; C6B1 LDA #$06 ; 상태 6 = 부딪혀 튕김 (state_knocked가 이어서 처리)
        lda #$06
        ; C6B3 STA <<-$0F,X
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
        ; C6B5 CLR fall_timer ; 튕김 처리를 처음부터
        stz a:fall_timer
        ; C6B8 STU <<6,X ; 부딪힌 객체를 기억
        lda z:rU+1
        ldy #6
        sta (rX),y
        lda z:rU
        iny
        sta (rX),y
        ; C6BA LDA <<-$0C,X ; 점수 표시 위치: 주인공의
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
        ; C6BC LDB <<-$0A,X ; 주인공 Y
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
        ; C6BE ADDB #$24 ; $24픽셀 위
        tax
        lda z:rB
        clc
        adc #$24
        sta z:rB
        sax
        ; C6C0 TFR D,U
        ldx z:rB
        stx z:rU
        sta z:rU+1
        ; C6C2 LDA #$0A ; 점수 그림 10번(점수 더하기 작업 인자 11)
        lda #$0A
        ; C6C4 JSR award_points ; 점수 표시와 점수 더하기
        jsr award_points
        ; C6C7 JSR snd_player_down ; 부딪히는 소리($13)
        jsr snd_player_down
bump_done:
        ; C6CA RTS
        rts

; ---- find_student: 객체 X의 바로 아래에 있는 obj2-obj10을 찾는다
; 좌우 19픽셀 이내이고 X가 0-13픽셀 위에 있으면 캐리 1과 함께 U = 그 객체. 없으면 캐리 0.
find_student:
        ; C6D6 LDU #obj2_on
        ldx #<(obj2_on)
        stx z:rU
        ldx #>(obj2_on)
        stx z:rU+1
        ; C6D9 LDB #$09 ; 아홉 명
        ldx #$09
        stx z:rB
find_student_loop:
        ; C6DB LDA ,U ; 쓰고 있는 자리인가
        lda (rU)
        ; C6DD BEQ find_student_next ; 빈자리
        beq find_student_next
        ; C6DF LDA <<-$0C,X ; X 거리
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
        ; C6E1 SUBA <<4,U
        sec
        ldy #4
        sbc (rU),y
        ; C6E3 ADDA #$13 ; 좌우 19픽셀 이내
        clc
        adc #$13
        ; C6E5 CMPA #$26
        cmp #$26
        ; C6E7 BHI find_student_next ; X가 떨어져 있음
        beq L619_
        bcs find_student_next
L619_:
        ; C6E9 LDA <<-$0A,X ; Y 거리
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
        ; C6EB SUBA <<6,U
        sec
        ldy #6
        sbc (rU),y
        ; C6ED CMPA #$0E ; 0-13픽셀 (음수는 큰 수가 되어 걸러짐)
        cmp #$0E
        ; C6EF BCS find_student_yes
        bcc find_student_yes
find_student_next:
        ; C6F1 LEAU <$38,U
        tay
        clc
        lda z:rU
        adc #56
        sta z:rU
        bcc L620_
        inc z:rU+1
L620_:
        tya
        ; C6F4 DECB  ; 다음 자리
        dec z:rB
        ; C6F5 BNE find_student_loop
        bne find_student_loop
        ; C6F7 CLRA  ; 캐리 0 = 없음
        cla
        clc
        ; C6F8 RTS  ; 돌려주는 U는 쓸모없음
        rts
find_student_yes:
        ; C6F9 COMA  ; 캐리 1 = 찾음
        eor #$FF
        sec
        ; C6FA RTS
        rts

; ---- door_hit_obj3: 문에 맞은 obj3을 돌려세운다
; +$19는 $C27A 루틴이 문을 여닫을 때 문 앞의 적에게 1로 세우는 값이다. obj3은 날아가지 않고 방향만 바뀐다.
door_hit_obj3:
        ; C6FB LDX #obj3_ix ; X = 문에 맞을 수 있는 셋째 적
        ldx #<(obj3_ix)
        stx z:rX
        ldx #>(obj3_ix)
        stx z:rX+1
        ; C6FE LDA <<9,X ; 문에 맞았는가
        ldy #9
        lda (rX),y
        ; C700 BEQ door_hit_obj3_end
        beq door_hit_obj3_end
        ; C702 CMPA #$02 ; 이미 처리함
        cmp #$02
        ; C704 BEQ door_hit_obj3_end
        beq door_hit_obj3_end
        ; C706 INC <<9,X ; 1 -> 2로 바꿔 한 번만 처리
        ldy #9
        lda (rX),y
        inc a
        sta (rX),y
        ; C708 LDB #$00 ; 방향 0
        stz z:rB
        ; C70A LDA <$13,X ; 문의 열림 값(+$23)에 따라
        ldy #19
        lda (rX),y
        ; C70D BEQ door_hit_obj3_dir
        beq door_hit_obj3_dir
        ; C70F LDB #$02 ; 방향 2
        ldx #$02
        stx z:rB
door_hit_obj3_dir:
        ; C711 STB <<-3,X ; 새 방향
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
door_hit_obj3_end:
        ; C713 RTS
        rts

; ---- door_hit_obj1: 문에 맞은 obj1을 옆으로 날려 보낸다
door_hit_obj1:
        ; C714 LDX #obj1_ix
        ldx #<(obj1_ix)
        stx z:rX
        ldx #>(obj1_ix)
        stx z:rX+1
        ; C717 CLR <tmp_50 ; obj1의 애니메이션 묶음(+0)
        stz a:tmp_50
        ; C719 BRA door_hit_step
        bra door_hit_step

; ---- door_hit_obj13: 문에 맞은 obj13을 옆으로 날려 보낸다
; +$19 = 1 동안 프레임마다 6픽셀씩 밀려가다가 벽에 닿으면 부딪힌 그림으로 바뀌고(+$19 = 2)
; $30프레임 뒤에 원래 애니메이션으로 돌아온다. 화면 가운데에서 막히면 그대로 쓰러진다.
door_hit_obj13:
        ; C71B LDX #obj13_ix ; 두 번째 적
        ldx #<(obj13_ix)
        stx z:rX
        ldx #>(obj13_ix)
        stx z:rX+1
        ; C71E LDA #$02 ; obj13의 애니메이션 묶음(+2)
        lda #$02
        ; C720 STA <tmp_50 ; 묶음 번호에 2를 더하게 됨
        sta a:tmp_50
door_hit_step:
        ; C722 LDA obj0_state
        lda a:obj0_state
        ; C725 CMPA #$02 ; 주인공 상태 2에서는 멈춤
        cmp #$02
        ; C727 LBEQ door_hit_end
        bne *+5
        jmp door_hit_end
        ; C72B LDA <<9,X ; 문에 맞지 않았음
        ldy #9
        lda (rX),y
        ; C72D LBEQ door_hit_end
        bne *+5
        jmp door_hit_end
        ; C731 CMPA #$02 ; 이미 벽에 부딪힘
        cmp #$02
        ; C733 LBEQ door_hit_wait
        bne *+5
        jmp door_hit_wait
        ; C737 LDU #$18E8 ; 밀려갈 수 있는 X 범위 $18-$E8
        ldx #$E8
        stx z:rU
        ldx #$18
        stx z:rU+1
        ; C73A STU <tmp_51 ; 위 바이트 = 최소, 아래 바이트 = 최대
        ldx z:rU
        stx a:tmp_51+1
        ldx z:rU+1
        stx a:tmp_51
        ; C73C LDA <<-$0E,X ; 적의 상태가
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
        ; C73E CMPA #$05 ; 5이면 범위가 화면 절반으로 줄어든다
        cmp #$05
        ; C740 BNE door_hit_move
        bne door_hit_move
        ; C742 LDU #$78E8 ; $78-$E8 (방 1)
        ldx #$E8
        stx z:rU
        ldx #$78
        stx z:rU+1
        ; C745 STU <tmp_51 ; 새 범위로 바꿈
        ldx z:rU
        stx a:tmp_51+1
        ldx z:rU+1
        stx a:tmp_51
        ; C747 LDA <stage ; 방 1만 다른 한계
        lda a:stage
        ; C749 CMPA #$01 ; 방 1
        cmp #$01
        ; C74B BEQ door_hit_move
        beq door_hit_move
        ; C74D LDU #$1888 ; $18-$88 (다른 방)
        ldx #$88
        stx z:rU
        ldx #$18
        stx z:rU+1
        ; C750 STU <tmp_51 ; 새 범위로 바꿈
        ldx z:rU
        stx a:tmp_51+1
        ldx z:rU+1
        stx a:tmp_51
door_hit_move:
        ; C752 LDA <<-$0C,X ; 왼쪽으로 6픽셀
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
        ; C754 SUBA #$06
        sec
        sbc #$06
        ; C756 LDB <$13,X ; 문의 열림 값에 따라
        tax
        ldy #19
        lda (rX),y
        sta z:rB
        sax
        ; C759 BNE door_hit_left
        bne door_hit_left
        ; C75B ADDA #$0C ; 오른쪽으로 6픽셀
        clc
        adc #$0C
door_hit_left:
        ; C75D LDB #$09 ; 9번 그림 = 왼쪽 벽에 부딪힘
        ldx #$09
        stx z:rB
        ; C75F CMPA <tmp_51 ; 왼쪽 한계
        cmp a:tmp_51
        ; C761 BHI door_hit_right
        beq L621_
        bcs door_hit_right
L621_:
        ; C763 LDA <tmp_51 ; 한계에 맞춰 세움
        lda a:tmp_51
        ; C765 BRA door_hit_wall ; 벽에 닿음
        jmp door_hit_wall
door_hit_right:
        ; C767 LDB #$08 ; 8번 그림 = 오른쪽 벽에 부딪힘
        ldx #$08
        stx z:rB
        ; C769 CMPA <tmp_52 ; 오른쪽 한계
        cmp a:tmp_52
        ; C76B BCS door_hit_fly ; 아직 한계 안쪽
        bcc door_hit_fly
        ; C76D LDA <tmp_52 ; 한계에 맞춰 세움
        lda a:tmp_52
        ; C76F BRA door_hit_wall
        bra door_hit_wall
door_hit_fly:
        ; C771 STA <<-$0C,X ; 아직 날아가는 중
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
        ; C773 STA <$1C,X ; 두 번째 스프라이트도 같은 X
        ldy #28
        sta (rX),y
        ; C776 BRA door_hit_end ; 다음 프레임에 이어서 밀림
        bra door_hit_end
door_hit_wait:
        ; C7BA INC <<$0A,X ; 벽에 붙어 있던 시간
        ldy #10
        lda (rX),y
        inc a
        sta (rX),y
        ; C7BC LDA <<$0A,X
        ldy #10
        lda (rX),y
        ; C7BE CMPA #$30 ; $30프레임 동안
        cmp #$30
        ; C7C0 BHI door_hit_recover ; $30프레임이 지남
        beq L622_
        bcs door_hit_recover
L622_:
        ; C7C2 JSR anim_step ; 부딪힌 그림을 움직임
        jsr far_s_anim_step
        ; C7C5 BRA door_hit_end
        bra door_hit_end
door_hit_recover:
        ; C7C7 LDU <$14,X ; 보관한 애니메이션으로 되돌림
        ldy #20
        lda (rX),y
        sta z:rU+1
        iny
        lda (rX),y
        sta z:rU
        ; C7CA STU <<-6,X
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
        ; C7CC CLR <<9,X ; 문에 맞은 상태를 모두 해제
        ldy #9
        cla
        sta (rX),y
        ; C7CE CLR <<$0A,X
        ldy #10
        cla
        sta (rX),y
        ; C7D0 CLR <<$0E,X
        ldy #14
        cla
        sta (rX),y
        ; C7D2 LDA #$01 ; 이동 시간 1 = 곧 다음 행동을 고름
        lda #$01
        ; C7D4 STA <<-$0D,X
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
door_hit_end:
        ; C7D6 RTS
        rts
door_hit_wall:
        ; C778 STA <<-$0C,X ; 벽 위치에 멈춤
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
        ; C77A STA <$1C,X
        ldy #28
        sta (rX),y
        ; C77D LDA <<-$0E,X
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
        ; C77F CMPA #$05 ; 상태 5가 아니면 벽에 부딪힌 것
        cmp #$05
        ; C781 BNE door_hit_splat
        bne door_hit_splat
        ; C783 LDA <<-$0C,X ; 멈춘 X가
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
        ; C785 CMPA #$28 ; X가 $29-$D7이면 벽이 아니라
        cmp #$28
        ; C787 BLS door_hit_splat
        bcc door_hit_splat
        beq door_hit_splat
        ; C789 CMPA #$D8 ; 화면 가운데에서 막힌 것이므로
        cmp #$D8
        ; C78B BCC door_hit_splat ; 바깥벽에 부딪힌 것으로 처리
        bcs door_hit_splat
        ; C78D TFR X,U ; 쓰러뜨리는 루틴은 U를 적으로 쓴다
        ldx z:rX
        stx z:rU
        ldx z:rX+1
        stx z:rU+1
        ; C78F LDA #$04 ; 쓰러지는 애니메이션 4번으로
        lda #$04
        ; C791 STA <knock_anim
        sta a:knock_anim
        ; C793 LDA <$12,U
        ldy #18
        lda (rU),y
        ; C796 ORA #$02 ; +$22 비트 1을 세우고
        ora #$02
        ; C798 STA <$12,U
        ldy #18
        sta (rU),y
        ; C79B JSR knock_down ; 쓰러뜨린다
        jsr knock_down
        ; C79E CLR <<9,X ; 문에 맞은 상태를 모두 해제
        ldy #9
        cla
        sta (rX),y
        ; C7A0 CLR <<$0A,X
        ldy #10
        cla
        sta (rX),y
        ; C7A2 CLR <<$0E,X ; 다시 잡힐 수 있는 상태로
        ldy #14
        cla
        sta (rX),y
        ; C7A4 RTS
        rts
door_hit_splat:
        ; C7A5 LDU <<-6,X ; 지금 애니메이션을 보관해 두고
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
        ; C7A7 STU <$14,X
        lda z:rU+1
        ldy #20
        sta (rX),y
        lda z:rU
        iny
        sta (rX),y
        ; C7AA LDA #$01 ; 멈춰 있는 동안은 닿아도 잡히지 않음
        lda #$01
        ; C7AC STA <<$0E,X
        ldy #14
        sta (rX),y
        ; C7AE INC <<9,X ; 1 -> 2: 벽에 붙어 있음
        ldy #9
        lda (rX),y
        inc a
        sta (rX),y
        ; C7B0 ADDB <tmp_50 ; 적의 종류에 맞는 묶음
        lda z:rB
        clc
        adc a:tmp_50
        sta z:rB
        ; C7B2 LDU #char_anim_tbl ; 적 애니메이션 표
        ldx #<(char_anim_tbl)
        stx z:rU
        ldx #>(char_anim_tbl)
        stx z:rU+1
        ; C7B5 JSR anim_set ; 부딪힌 그림
        jsr far_s_anim_set
        ; C7B8 BRA door_hit_end ; 이 프레임은 끝
        jmp door_hit_end

; ---- students_step: 방 0에서 앉아 있는 학생과 밀려난 학생(obj2-obj10)을 진행한다
; +$16 = 0이면 밀려나 움직이는 중이다. +$1B가 가리키는 (dx, dy) 목록을 끝(dy = $FF)까지 따라간 뒤
; +$20/+$21에 적힌 자리에 앉는다. 주인공이 그 자리 근처면 빈자리(obj0_20)와 맞바꾼다.
students_step:
        ; C7D7 PSHS X
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ; C7D9 LDX #obj2_ix ; X = obj2 + $10
        ldx #<(obj2_ix)
        stx z:rX
        ldx #>(obj2_ix)
        stx z:rX+1
        ; C7DC LDA #$09 ; 아홉 명
        lda #$09
        ; C7DE STA <tmp_50
        sta a:tmp_50
students_loop:
        ; C7E0 LDA <<6,X ; 앉아 있는가
        ldy #6
        lda (rX),y
        ; C7E2 BEQ student_slide ; 밀려나 움직이는 중
        beq student_slide
        ; C7E4 LDA <$13,X ; ? 밀치기를 쉬는 중인가(+$23)
        ldy #19
        lda (rX),y
        ; C7E7 BEQ students_skip ; 쉬고 있지 않으면 할 일이 없음
        bne *+5
        jmp students_next
        ; C7E9 LDA <frame_lo ; 8프레임마다
        lda a:frame_lo
        ; C7EB ANDA #$07
        and #$07
        ; C7ED CMPA #$07
        cmp #$07
        ; C7EF BNE students_skip
        beq *+5
        jmp students_next
        ; C7F1 INC <<$0E,X ; 시간을 세어
        ldy #14
        lda (rX),y
        inc a
        sta (rX),y
        ; C7F3 LDA <<$0E,X
        ldy #14
        lda (rX),y
        ; C7F5 CMPA <<$0D,X ; 학생별 한도(+$1D)에 이르면
        ldy #13
        cmp (rX),y
        ; C7F7 BCS students_skip
        bcs *+5
        jmp students_next
        ; C7F9 CLR <$13,X ; 다시 주인공을 밀칠 수 있게 됨
        ldy #19
        cla
        sta (rX),y
        ; C7FC CLR <<$0E,X
        ldy #14
        cla
        sta (rX),y
students_skip:
        ; C7FE LBRA students_next
        jmp students_next
student_slide:
        ; C801 LDU <<$0B,X ; 이동 목록에서
        ldy #11
        lda (rX),y
        sta z:rU+1
        iny
        lda (rX),y
        sta z:rU
        ; C803 LDD ,U++ ; A = 가로, B = 세로 이동량
        ldy #1
        ldx z:rU+1
        cpx #$40
        bcc *+10
        lda (rU),y
        sta z:rB
        lda (rU)
        bra *+5
        cla
        stz z:rB
        tax
        clc
        lda z:rU
        adc #2
        sta z:rU
        bcc *+4
        inc z:rU+1
        txa
        ; C805 CMPB #$FF ; $FF면 목록 끝
        ldx z:rB
        cpx #$FF
        ; C807 BEQ student_reseat
        bne *+5
        jmp student_reseat
        ; C809 STU <<$0B,X ; 다음 항목을 가리켜 둠
        tax
        lda z:rU+1
        ldy #11
        sta (rX),y
        lda z:rU
        iny
        sta (rX),y
        txa
        ; C80B TFR D,U ; 이동량을 잠시 보관
        ldx z:rB
        stx z:rU
        sta z:rU+1
        ; C80D LDA <<$0A,X ; 미는 방향이 왼쪽인가
        ldy #10
        lda (rX),y
        ; C80F BEQ student_slide_right ; 0이면 오른쪽으로 밀림
        beq student_slide_right
        ; C811 TFR U,D
        ldx z:rU
        stx z:rB
        lda z:rU+1
        ; C813 NEGA  ; 왼쪽이면 가로 이동을 뒤집는다
        eor #$FF
        inc a
        ; C814 ADDA <<-$0C,X ; 현재 X에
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
        ; C816 STA <<-$0C,X ; 새 X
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
        ; C818 SUBA #$10 ; 두 번째 스프라이트는 16픽셀 왼쪽
        sec
        sbc #$10
        ; C81A STA <$1C,X
        ldy #28
        sta (rX),y
        ; C81D BRA student_slide_y ; 세로로
        bra student_slide_y
student_slide_right:
        ; C81F TFR U,D
        ldx z:rU
        stx z:rB
        lda z:rU+1
        ; C821 ADDA <<-$0C,X ; 오른쪽으로 이동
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
        ; C823 STA <<-$0C,X ; 새 X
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
        ; C825 ADDA #$10 ; 두 번째 스프라이트는 16픽셀 오른쪽
        clc
        adc #$10
        ; C827 STA <$1C,X
        ldy #28
        sta (rX),y
student_slide_y:
        ; C82A NEGB  ; 세로 이동량만큼 아래로
        lda z:rB
        eor #$FF
        inc a
        sta z:rB
        ; C82B ADDB <<-$0A,X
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
        clc
        adc (rP)
        sta z:rB
        ; C82D STB <<-$0A,X ; 새 Y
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
        ; C82F STB <$1E,X ; 두 번째 스프라이트도 같은 높이
        lda z:rB
        ldy #30
        sta (rX),y
        ; C832 BRA students_next ; 다음 학생
        jmp students_next
student_reseat:
        ; C834 LDA <$10,X ; 돌아갈 자리와 주인공의 X 거리
        ldy #16
        lda (rX),y
        ; C837 SUBA obj0_x
        sec
        sbc a:obj0_x
        ; C83A ADDA #$20 ; 32픽셀보다 멀면 그대로 앉음
        clc
        adc #$20
        ; C83C CMPA #$40
        cmp #$40
        ; C83E BHI student_sit ; 멀다
        beq L623_
        bcs student_sit
L623_:
        ; C840 LDA <$11,X ; Y 거리
        ldy #17
        lda (rX),y
        ; C843 SUBA obj0_y
        sec
        sbc a:obj0_y
        ; C846 ADDA #$20 ; 역시 32픽셀
        clc
        adc #$20
        ; C848 CMPA #$40
        cmp #$40
        ; C84A BHI student_sit ; 멀다
        beq L624_
        bcs student_sit
L624_:
        ; C84C LDD <$10,X ; 주인공이 가까이 있으면
        ldy #17
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; C84F LDY end_step ; 비어 있는 자리와 맞바꾸고
        ldx a:end_step+1
        stx z:rY
        ldx a:end_step
        stx z:rY+1
        ; C853 STD end_step ; 원래 자리가 새 빈자리가 됨
        sta a:end_step
        ldx z:rB
        stx a:end_step+1
        ; C856 STY <$10,X ; 이 학생은 빈자리였던 곳에 앉게 됨
        lda z:rY+1
        ldy #16
        sta (rX),y
        lda z:rY
        iny
        sta (rX),y
        ; C85A LDA #$10 ; ? 비트 4를 세우지만 바로 아래에서 1로 덮어쓴다
        lda #$10
        ; C85C ORA <<6,X
        ldy #6
        ora (rX),y
        ; C85E STA <<6,X
        ldy #6
        sta (rX),y
student_sit:
        ; C860 LDD <$10,X ; 자리에 앉힌다
        ldy #17
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; C863 STA <<-$0C,X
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
        ; C865 STA <$1C,X ; 두 번째 스프라이트는 같은 X
        ldy #28
        sta (rX),y
        ; C868 STB <<-$0A,X ; 자리의 Y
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
        ; C86A ADDB #$10 ; 그리고 16픽셀 위
        lda z:rB
        clc
        adc #$10
        sta z:rB
        ; C86C STB <$1E,X
        lda z:rB
        ldy #30
        sta (rX),y
        ; C86F LDA #$01 ; 앉아 있음
        lda #$01
        ; C871 STA <<6,X ; 앉은 상태로
        ldy #6
        sta (rX),y
        ; C873 CLR bonus_obj_on ; 밀치는 그림을 지움
        stz a:bonus_obj_on
        ; C876 CLR sub8_shove
        stz a:sub8_shove
        ; C879 LDA #$00 ; 다음에 밀릴 때의 방향과
        lda #$00
        ; C87B STA <<$0A,X
        ldy #10
        sta (rX),y
        ; C87D LDD #student_slide_path ; 이동 목록을 처음으로 되돌림
        ldx #<(student_slide_path)
        stx z:rB
        lda #>(student_slide_path)
        ; C880 STD <<$0B,X
        ldy #11
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; C882 LDA <<5,X ; 학생 종류(+$15)에 맞는 앉은 모습
        ldy #5
        lda (rX),y
        ; C884 BITA #$01
        bit #$01
        ; C886 BEQ student_tiles0 ; 비트 0이 0이면 짝수 종류
        beq student_tiles0
        ; C888 CMPA #$03 ; 종류 3
        cmp #$03
        ; C88A BEQ student_tiles3
        beq student_tiles3
        ; C88C LDD #$9F83 ; 종류 1: 아래/위 타일
        ldx #$83
        stx z:rB
        lda #$9F
        ; C88F BRA student_set_tiles
        bra student_set_tiles
student_tiles3:
        ; C891 LDD #$C3C4 ; 종류 3의 타일
        ldx #$C4
        stx z:rB
        lda #$C3
        ; C894 BRA student_set_tiles
        bra student_set_tiles
student_tiles0:
        ; C896 LDD #$9780 ; 짝수 종류의 타일
        ldx #$80
        stx z:rB
        lda #$97
student_set_tiles:
        ; C899 STA <<-8,X ; 아래 타일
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
        ; C89B STB <$20,X ; 위 타일
        lda z:rB
        ldy #32
        sta (rX),y
students_next:
        ; C89E LEAX <$38,X ; 다음 학생
        tay
        clc
        lda z:rX
        adc #56
        sta z:rX
        bcc L625_
        inc z:rX+1
L625_:
        tya
        ; C8A1 DEC <tmp_50 ; 아홉 명을 모두 처리
        dec a:tmp_50
        ; C8A3 LBNE students_loop
        beq *+5
        jmp students_loop
        ; C8A7 PULS X
        plx
        stx z:rX+1
        plx
        stx z:rX
        ; C8A9 RTS
        rts

; ---- student_shove: 학생 옆에 오래 붙어 있으면 학생이 주인공을 밀쳐 낸다 (방 0)
; X = 주인공. 학생마다 붙어 있던 시간(+$17)을 세어 한도(+$1F)에 이르면 밀치는 그림으로 바꾸고
; 주인공을 학생에게서 $18픽셀 떨어진 곳으로 옮긴다. 밀친 그림은 16프레임 동안 보인다.
student_shove:
        ; C8CF LDA <<2,X
        ldy #2
        lda (rX),y
        ; C8D1 BITA #$08 ; 비트 3 = 밀쳐진 직후
        bit #$08
        ; C8D3 BEQ shove_scan ; 아니면 학생 검사로
        beq shove_scan
        ; C8D5 INC <<$0C,X ; 밀쳐진 뒤의 시간
        ldy #12
        lda (rX),y
        inc a
        sta (rX),y
        ; C8D7 LDA <<$0C,X
        ldy #12
        lda (rX),y
        ; C8D9 CMPA #$10 ; 16프레임이 지나면
        cmp #$10
        ; C8DB BCS shove_scan
        bcc shove_scan
        ; C8DD CLR <<$0C,X
        ldy #12
        cla
        sta (rX),y
        ; C8DF CLR bonus_obj_on ; 밀치는 그림을 지우고
        stz a:bonus_obj_on
        ; C8E2 CLR sub8_shove ; 밀치는 중 표시도 지움
        stz a:sub8_shove
        ; C8E5 LDA <<2,X
        ldy #2
        lda (rX),y
        ; C8E7 ANDA #$F7 ; 밀쳐진 표시를 푼다
        and #$F7
        ; C8E9 STA <<2,X
        ldy #2
        sta (rX),y
shove_scan:
        ; C8EB LDU #obj2_on ; obj2부터
        ldx #<(obj2_on)
        stx z:rU
        ldx #>(obj2_on)
        stx z:rU+1
        ; C8EE LDB #$09 ; 아홉 명
        ldx #$09
        stx z:rB
shove_loop:
        ; C8F0 LDA ,U
        lda (rU)
        ; C8F2 BEQ shove_next ; 빈자리
        beq shove_next
        ; C8F4 LDA <<-$0C,X ; X 거리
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
        ; C8F6 SUBA <<4,U
        sec
        ldy #4
        sbc (rU),y
        ; C8F8 ADDA #$15 ; 좌우 21픽셀 이내
        clc
        adc #$15
        ; C8FA CMPA #$2A
        cmp #$2A
        ; C8FC BHI shove_next ; X가 떨어져 있음
        beq L628_
        bcs shove_next
L628_:
        ; C8FE LDA <<-$0A,X ; Y 거리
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
        ; C900 SUBA <<6,U
        sec
        ldy #6
        sbc (rU),y
        ; C902 CMPA #$0E ; 주인공이 0-13픽셀 위
        cmp #$0E
        ; C904 BCS shove_contact
        bcc shove_contact
shove_next:
        ; C906 CLR <$17,U ; 떨어지면 붙어 있던 시간을 되돌림
        ldy #23
        cla
        sta (rU),y
        ; C909 LEAU <$38,U
        tay
        clc
        lda z:rU
        adc #56
        sta z:rU
        bcc L629_
        inc z:rU+1
L629_:
        tya
        ; C90C DECB
        dec z:rB
        ; C90D BNE shove_loop ; 아홉 명을 모두 확인
        bne shove_loop
        ; C90F LBRA shove_done ; 아무에게도 붙어 있지 않음
        jmp shove_done
shove_contact:
        ; C912 LDA <$23,U ; 아직 쉬는 중인 학생은 밀치지 않음
        ldy #35
        lda (rU),y
        ; C915 LBNE shove_done
        beq *+5
        jmp shove_done
        ; C919 INC <$17,U ; 붙어 있던 시간
        ldy #23
        lda (rU),y
        inc a
        sta (rU),y
        ; C91C LDA <$17,U
        ldy #23
        lda (rU),y
        ; C91F CMPA <$1F,U ; 학생별 한도
        ldy #31
        cmp (rU),y
        ; C922 BCS shove_done
        bcs *+5
        jmp shove_done
        ; C924 LDA <$15,U ; 학생 종류에 맞는 밀치는 그림
        ldy #21
        lda (rU),y
        ; C927 BITA #$01
        bit #$01
        ; C929 BEQ shove_tiles0 ; 종류의 비트 0이 0
        beq shove_tiles0
        ; C92B CMPA #$03 ; 종류 3
        cmp #$03
        ; C92D BEQ shove_tiles3
        beq shove_tiles3
        ; C92F LDA #$95 ; 종류 1: 뻗은 부분의 타일
        lda #$95
        ; C931 STA bonus_obj_tile
        sta a:bonus_obj_tile
        ; C934 LDD #$8B96 ; 몸 타일 아래/위
        ldx #$96
        stx z:rB
        lda #$8B
        ; C937 BRA shove_draw
        bra shove_draw
shove_tiles3:
        ; C939 LDA #$CC ; 종류 3: 뻗은 부분의 타일
        lda #$CC
        ; C93B STA bonus_obj_tile
        sta a:bonus_obj_tile
        ; C93E LDD #$CFCD ; 몸 타일 아래/위
        ldx #$CD
        stx z:rB
        lda #$CF
        ; C941 BRA shove_draw
        bra shove_draw
shove_tiles0:
        ; C943 LDA #$9D ; 짝수 종류: 뻗은 부분의 타일
        lda #$9D
        ; C945 STA bonus_obj_tile
        sta a:bonus_obj_tile
        ; C948 LDD #$889E ; 몸 타일 아래/위
        ldx #$9E
        stx z:rB
        lda #$88
shove_draw:
        ; C94B STA <<8,U ; 아래 스프라이트의 타일
        ldy #8
        sta (rU),y
        ; C94D STB <$30,U ; 위 스프라이트의 타일
        lda z:rB
        ldy #48
        sta (rU),y
        ; C950 LDA <<4,U ; 주인공이 학생의 왼쪽인가
        ldy #4
        lda (rU),y
        ; C952 CMPA <<-$0C,X
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        cmp (rP)
        ; C954 BHI shove_left
        beq L630_
        bcs shove_left
L630_:
        ; C956 ADDA #$10 ; 뻗은 부분은 오른쪽 16픽셀
        clc
        adc #$10
        ; C958 LDB #$18 ; 주인공은 오른쪽 $18픽셀로
        ldx #$18
        stx z:rB
        ; C95A STB <tmp_50 ; 옮길 거리를 보관
        ldx z:rB
        stx a:tmp_50
        ; C95C LDB #$50 ; 속성의 방향 비트
        ldx #$50
        stx z:rB
        ; C95E BRA shove_place
        bra shove_place
shove_left:
        ; C960 LDB #$E8 ; 주인공은 왼쪽 $18픽셀로
        ldx #$E8
        stx z:rB
        ; C962 STB <tmp_50 ; 옮길 거리(-$18)를 보관
        ldx z:rB
        stx a:tmp_50
        ; C964 LDB #$70 ; 비트 5까지 세운 반대쪽 속성
        ldx #$70
        stx z:rB
        ; C966 SUBA #$10 ; 뻗은 부분은 왼쪽 16픽셀
        sec
        sbc #$10
shove_place:
        ; C968 STA bonus_obj_x
        sta a:bonus_obj_x
        ; C96B LDA <$2E,U ; 학생의 위쪽 스프라이트와 같은 높이
        ldy #46
        lda (rU),y
        ; C96E STA bonus_obj_y ; 뻗은 부분의 Y
        sta a:bonus_obj_y
        ; C971 LDA <<9,U
        ldy #9
        lda (rU),y
        ; C973 ANDA #$0F ; 색만 남기고
        and #$0F
        ; C975 STA <<9,U
        ldy #9
        sta (rU),y
        ; C977 ORB <<9,U ; 방향 비트를 더함
        lda z:rB
        ldy #9
        ora (rU),y
        sta z:rB
        ; C979 STB <<9,U
        lda z:rB
        ldy #9
        sta (rU),y
        ; C97B STB <$31,U ; 위쪽 스프라이트와
        lda z:rB
        ldy #49
        sta (rU),y
        ; C97E STB sub8_attr ; 뻗은 부분도 같은 속성
        ldx z:rB
        stx a:sub8_attr
        ; C981 INC bonus_obj_on ; 뻗은 부분을 켬
        inc a:bonus_obj_on
        ; C984 LDA #$01 ; 밀치는 중
        lda #$01
        ; C986 STA sub8_shove ; 밀치는 그림이 켜져 있다는 표시
        sta a:sub8_shove
        ; C989 LDA <<4,U ; 학생 위치에서
        ldy #4
        lda (rU),y
        ; C98B ADDA <tmp_50 ; 좌우 $18픽셀 떨어진 곳으로 주인공을 옮김
        clc
        adc a:tmp_50
        ; C98D STA <<-$0C,X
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
        ; C98F STA <$1C,X
        ldy #28
        sta (rX),y
        ; C992 LDA <<2,X ; 주인공에게
        ldy #2
        lda (rX),y
        ; C994 ORA #$08 ; 밀쳐진 표시
        ora #$08
        ; C996 STA <<2,X
        ldy #2
        sta (rX),y
        ; C998 LDA #$10 ; 학생의 애니메이션 시간 16
        lda #$10
        ; C99A STA <<$0C,U
        ldy #12
        sta (rU),y
shove_done:
        ; C99C RTS
        rts

; ---- popup_timers: 점수 표시 등 sub6부터 네 칸의 남은 시간을 줄이고 0이 되면 지운다
popup_timers:
        ; C99D LDU #popup_on ; sub6부터
        ldx #<(popup_on)
        stx z:rU
        ldx #>(popup_on)
        stx z:rU+1
        ; C9A0 LDB #$04 ; 네 칸
        ldx #$04
        stx z:rB
popup_loop:
        ; C9A2 LDA <$12,U ; 시간이 정해지지 않은 칸은 건너뜀
        ldy #18
        lda (rU),y
        ; C9A5 BEQ popup_next
        beq popup_next
        ; C9A7 DEC <$12,U ; 남은 시간을 줄여
        ldy #18
        lda (rU),y
        dec a
        sta (rU),y
        ; C9AA BNE popup_next
        bne popup_next
        ; C9AC CLR ,U ; 다 되면 끔
        cla
        sta (rU)
popup_next:
        ; C9AE LEAU <$20,U
        tay
        clc
        lda z:rU
        adc #32
        sta z:rU
        bcc L631_
        inc z:rU+1
L631_:
        tya
        ; C9B1 DECB
        dec z:rB
        ; C9B2 BNE popup_loop
        bne popup_loop
        ; C9B4 RTS
        rts

; ---- open_entry_door: 들어온 문(entry_door_no)을 연 그림으로 바꾼다
open_entry_door:
        ; C9B5 LDA #$01 ; 1 = 열기
        lda #$01
        ; C9B7 STA <want_dir_v
        sta a:want_dir_v
        ; C9B9 BRA entry_door_set
        bra entry_door_set

; ---- check_enemy_hit: 주인공이 던진 물건(obj2-obj4)이 적에게 맞았는지 방별로 검사한다
check_enemy_hit:
        ; C9EC LDU #enemy_hit_tbl ; 방별 루틴 표
        ldx #<(enemy_hit_tbl)
        stx z:rU
        ldx #>(enemy_hit_tbl)
        stx z:rU+1
        ; C9EF LDA <stage ; 방 번호로 고름
        lda a:stage
        ; C9F1 LSLA
        asl a
        ; C9F2 JMP [A,U] ; 고른 루틴이 바로 돌아감
        tax
        jmp (T_C9F2,x)

; ---- enemy_hit_none: 방 0-3에는 던질 물건이 없다
enemy_hit_none:
        ; C9F4 RTS
        rts

; ---- close_entry_door: 들어온 문(entry_door_no)을 닫은 그림으로 바꾼다
close_entry_door:
        ; C9BB CLR <want_dir_v ; 0 = 닫기
        stz a:want_dir_v
entry_door_set:
        ; C9BD LDU #door_slots
        ldx #<(door_slots)
        stx z:rU
        ldx #>(door_slots)
        stx z:rU+1
        ; C9C0 LDA <entry_door_no ; 들어온 문의 번호
        lda a:entry_door_no
        ; C9C2 DECA
        dec a
        ; C9C3 LDB #$08 ; 문 칸은 8바이트
        ldx #$08
        stx z:rB
        ; C9C5 MUL
        jsr mul8
        ; C9C6 LEAU D,U ; U = 들어온 문의 칸
        tax
        clc
        lda z:rB
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
        ; C9C8 LDA <want_dir_v ; 열기인가 닫기인가
        lda a:want_dir_v
        ; C9CA BEQ entry_door_close
        beq entry_door_close
        ; C9CC CLR <<2,U ; 열린 시간을 처음부터
        ldy #2
        cla
        sta (rU),y
        ; C9CE INC <<1,U ; 열림
        ldy #1
        lda (rU),y
        inc a
        sta (rU),y
        ; C9D0 LDA ,U ; 문 번호
        lda (rU)
        ; C9D2 DECA
        dec a
        ; C9D3 PSHS X ; 호출자의 X 보존
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ; C9D5 JSR draw_door ; 열린 문을 그림
        jsr draw_door
        ; C9D8 PULS X
        plx
        stx z:rX+1
        plx
        stx z:rX
        ; C9DA RTS
        rts
entry_door_close:
        ; C9DB CLR <<1,U ; 닫힘
        ldy #1
        cla
        sta (rU),y
        ; C9DD CLR <<2,U ; 시간도 되돌림
        ldy #2
        cla
        sta (rU),y
        ; C9DF LDA ,U ; 문 번호
        lda (rU)
        ; C9E1 DECA
        dec a
        ; C9E2 ADDA #$16 ; 닫힌 문 그림은 $16번부터
        clc
        adc #$16
        ; C9E4 PSHS X
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ; C9E6 JSR draw_door ; 닫힌 문을 그림
        jsr draw_door
        ; C9E9 PULS X
        plx
        stx z:rX+1
        plx
        stx z:rX
entry_door_done:
        ; C9EB RTS
        rts

; ---- enemy_hit_scan: 방 4, 5, 6 - 적 obj1, obj13, obj10, obj9를 차례로 검사
; 방 6에서는 obj2, obj3이 적이지만 +$13(비행 표시)이 0이라 아무 일도 하지 않는다. MAME 실행에서도 방 6에서는 비교까지 간 적이 없다.
enemy_hit_scan:
        ; C9F5 LDU #obj1_ix ; 첫 번째 적
        ldx #<(obj1_ix)
        stx z:rU
        ldx #>(obj1_ix)
        stx z:rU+1
        ; C9F8 BSR enemy_hit_one
        jsr enemy_hit_one
        ; C9FA LDU #obj13_ix ; 두 번째 적
        ldx #<(obj13_ix)
        stx z:rU
        ldx #>(obj13_ix)
        stx z:rU+1
        ; C9FD BSR enemy_hit_one
        jsr enemy_hit_one
        ; C9FF LDU #obj10_ix ; 방에 따라 나오는 적
        ldx #<(obj10_ix)
        stx z:rU
        ldx #>(obj10_ix)
        stx z:rU+1
        ; CA02 BSR enemy_hit_one
        jsr enemy_hit_one
        ; CA04 LDU #obj9_ix ; 마지막은 아래로 이어서 검사
        ldx #<(obj9_ix)
        stx z:rU
        ldx #>(obj9_ix)
        stx z:rU+1

; ---- enemy_hit_one: 적 U를 물건 세 개와 비교한다. 맞으면 점수를 띄우고 적을 쓰러뜨린다
enemy_hit_one:
        ; CA07 LDX #obj2_ix ; 물건은 obj2부터
        ldx #<(obj2_ix)
        stx z:rX
        ldx #>(obj2_ix)
        stx z:rX+1
        ; CA0A LDA #$03 ; 세 개
        lda #$03
        ; CA0C LDB <<-$10,U ; 없는 적이면 끝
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
        ; CA0E BEQ entry_door_done
        beq entry_door_done
        ; CA10 LDB <<-$0F,U
        tax
        clc
        lda z:rU
        adc #<(-15)
        sta z:rP
        lda z:rU+1
        adc #>(-15)
        sta z:rP+1
        txa
        tax
        lda (rP)
        sta z:rB
        sax
        ; CA12 CMPB #$0A ; 이미 쓰러진 적이면 끝
        ldx z:rB
        cpx #$0A
        ; CA14 BEQ entry_door_done ; 쓰러져 있으면 물건이 지나감
        beq entry_door_done
enemy_hit_loop:
        ; CA16 LDB <<-$10,X ; 쓰고 있는 물건인가
        tax
        clc
        lda z:rX
        adc #<(-16)
        sta z:rP
        lda z:rX+1
        adc #>(-16)
        sta z:rP+1
        txa
        tax
        lda (rP)
        sta z:rB
        sax
        ; CA18 LBEQ enemy_hit_next
        bne *+5
        jmp enemy_hit_next
        ; CA1C LDB <<3,X ; +$13이 0이면 날고 있지 않음
        tax
        ldy #3
        lda (rX),y
        sta z:rB
        sax
        ; CA1E LBEQ enemy_hit_next
        bne *+5
        jmp enemy_hit_next
        ; CA22 LDB <$1C,U ; 적의 두 번째 스프라이트와 X 거리
        tax
        ldy #28
        lda (rU),y
        sta z:rB
        sax
        ; CA25 SUBB <<-$0C,X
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
        lda z:rB
        sec
        sbc (rP)
        sta z:rB
        sax
        ; CA27 ADDB #$0B ; 좌우 11픽셀 이내
        tax
        lda z:rB
        clc
        adc #$0B
        sta z:rB
        sax
        ; CA29 CMPB #$16
        ldx z:rB
        cpx #$16
        ; CA2B LBHI enemy_hit_next ; X가 떨어져 있음
        beq L632_
        bcc *+5
        jmp enemy_hit_next
L632_:
        ; CA2F LDB <$1E,U ; Y 거리
        tax
        ldy #30
        lda (rU),y
        sta z:rB
        sax
        ; CA32 SUBB <<-$0A,X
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
        lda z:rB
        sec
        sbc (rP)
        sta z:rB
        sax
        ; CA34 ADDB #$0C ; 위아래 12픽셀 이내
        tax
        lda z:rB
        clc
        adc #$0C
        sta z:rB
        sax
        ; CA36 CMPB #$18
        ldx z:rB
        cpx #$18
        ; CA38 LBHI enemy_hit_next ; Y가 떨어져 있음
        beq L633_
        bcc *+5
        jmp enemy_hit_next
L633_:
        ; CA3C PSHS U
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ; CA3E LDA <<-$0C,U ; 점수 표시 위치: 적의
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
        ; CA40 LDB <<-$0A,U
        tax
        clc
        lda z:rU
        adc #<(-10)
        sta z:rP
        lda z:rU+1
        adc #>(-10)
        sta z:rP+1
        txa
        tax
        lda (rP)
        sta z:rB
        sax
        ; CA42 ADDB #$18 ; $18픽셀 위
        tax
        lda z:rB
        clc
        adc #$18
        sta z:rB
        sax
        ; CA44 TFR D,U
        ldx z:rB
        stx z:rU
        sta z:rU+1
        ; CA46 LDA #$01 ; 점수 그림 1번(점수 더하기 작업 인자 2)
        lda #$01
        ; CA48 JSR award_points ; 점수 표시와 점수 더하기
        jsr award_points
        ; CA4B PULS U
        plx
        stx z:rU+1
        plx
        stx z:rU
        ; CA4D PSHS U
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ; CA4F JSR shot_hit_sound ; 물건 종류에 맞는 명중 소리
        jsr shot_hit_sound
        ; CA52 PULS U
        plx
        stx z:rU+1
        plx
        stx z:rU
        ; CA54 LDA <stage ; 방 4이면
        lda a:stage
        ; CA56 CMPA #$04
        cmp #$04
        ; CA58 BNE enemy_hit_room5
        bne enemy_hit_room5
        ; CA5A LDB #$05 ; 쓰러지는 애니메이션 5번
        ldx #$05
        stx z:rB
        ; CA5C STB <knock_anim
        ldx z:rB
        stx a:knock_anim
enemy_hit_room5:
        ; CA5E CMPA #$05 ; 방 5이면
        cmp #$05
        ; CA60 BNE enemy_hit_clear
        bne enemy_hit_clear
        ; CA62 LDB #$06 ; 쓰러지는 애니메이션 6번 (방 6에서는 앞의 값이 그대로 쓰임)
        ldx #$06
        stx z:rB
        ; CA64 STB <knock_anim
        ldx z:rB
        stx a:knock_anim
enemy_hit_clear:
        ; CA66 CLRB  ; 맞은 물건을 없앤다
        stz z:rB
        ; CA67 STB <<-$10,X ; +0 사용 안 함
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
        ; CA69 STB <<-$0E,X ; 물건의 상태, 비행 표시, 보조 값도 지움
        tax
        clc
        lda z:rX
        adc #<(-14)
        sta z:rP
        lda z:rX+1
        adc #>(-14)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; CA6B STB <<3,X
        lda z:rB
        ldy #3
        sta (rX),y
        ; CA6D STB <<5,X
        lda z:rB
        ldy #5
        sta (rX),y
        ; CA6F LDB <$12,U ; 적의 +$22 비트 1을 내림
        ldy #18
        lda (rU),y
        sta z:rB
        ; CA72 ANDB #$FD
        lda z:rB
        and #$FD
        sta z:rB
        ; CA74 STB <$12,U
        lda z:rB
        ldy #18
        sta (rU),y

; ---- knock_down: 적 U를 상태 $0A(쓰러짐)로 만들고 쓰러져 있을 시간을 정한다
; knock_anim = 애니메이션 번호. 방에 오래 있을수록(room_timer = 프레임마다 +1) 적이 빨리 일어난다.
knock_down:
        ; CA77 LDB <$12,U ; +$22 비트 0을 내림
        ldy #18
        lda (rU),y
        sta z:rB
        ; CA7A ANDB #$FE
        lda z:rB
        and #$FE
        sta z:rB
        ; CA7C STB <$12,U ; 저장
        lda z:rB
        ldy #18
        sta (rU),y
        ; CA7F LDB #$0A ; 상태 $0A = 쓰러짐
        ldx #$0A
        stx z:rB
        ; CA81 STB <<-$0F,U
        tax
        clc
        lda z:rU
        adc #<(-15)
        sta z:rP
        lda z:rU+1
        adc #>(-15)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; CA83 LDB <stage ; 방에 따라
        ldx a:stage
        stx z:rB
        ; CA85 CMPB #$06 ; 방 6은
        ldx z:rB
        cpx #$06
        ; CA87 BNE knock_down_long
        bne knock_down_long
        ; CA89 LDB #$60 ; $60프레임으로 짧음
        ldx #$60
        stx z:rB
        ; CA8B BRA knock_down_time
        bra knock_down_time
knock_down_long:
        ; CA8D LDB #$FF ; 다른 방은 $FF프레임(약 4초)
        ldx #$FF
        stx z:rB
knock_down_time:
        ; CA8F LDY room_timer ; 이 방에서 지난 시간
        ldx a:room_timer+1
        stx z:rY
        ldx a:room_timer
        stx z:rY+1
        ; CA93 CMPY #$2004 ; $2004프레임(약 2분 15초)부터는
        ldx z:rY+1
        cpx #$20
        bne L634_
        ldx z:rY
        cpx #$04
L634_:
        ; CA97 BCS knock_down_set ; 오래되지 않았으면 원래 시간
        bcc knock_down_set
        ; CA99 LDB #$30 ; $30프레임이면 일어남
        ldx #$30
        stx z:rB
        ; CA9B TST <stage ; 방 0에서
        ldx a:stage
        ; CA9D BNE knock_down_set
        bne knock_down_set
        ; CA9F CMPY #$2500 ; $2500프레임을 넘기면
        ldx z:rY+1
        cpx #$25
        bne L635_
        ldx z:rY
        cpx #$00
L635_:
        ; CAA3 BCS knock_down_set
        bcc knock_down_set
        ; CAA5 LDB #$20 ; $20프레임으로 더 짧아짐
        ldx #$20
        stx z:rB
knock_down_set:
        ; CAA7 STB <<-$0D,U ; 쓰러져 있을 시간
        tax
        clc
        lda z:rU
        adc #<(-13)
        sta z:rP
        lda z:rU+1
        adc #>(-13)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; CAA9 LDB <<-$0C,U ; 쓰러진 X를 +$36에 보관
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
        sta z:rB
        ; CAAB STB <$26,U ; +$36
        lda z:rB
        ldy #38
        sta (rU),y
        ; CAAE LDY #char_anim_tbl ; 적 종류별 애니메이션 묶음 표
        ldx #<(char_anim_tbl)
        stx z:rY
        ldx #>(char_anim_tbl)
        stx z:rY+1
        ; CAB2 LDB <$17,U ; +$27의 상위 3비트가 적의 종류
        ldy #23
        lda (rU),y
        sta z:rB
        ; CAB5 LSRB
        lsr z:rB
        ; CAB6 LSRB
        lsr z:rB
        ; CAB7 LSRB
        lsr z:rB
        ; CAB8 LSRB
        lsr z:rB
        ; CAB9 LSRB  ; (다섯 번 밀어 종류를 꺼냄)
        lsr z:rB
        ; CABA LSLB  ; 포인터 색인
        asl z:rB
        ; CABB TFR U,X ; anim_set은 X를 객체로 쓴다
        ldx z:rU
        stx z:rX
        ldx z:rU+1
        stx z:rX+1
        ; CABD LDU B,Y ; U = 이 적의 애니메이션 묶음
        ldy z:rB
        lda (rY),y
        sta z:rU+1
        iny
        lda (rY),y
        sta z:rU
        ; CABF LDB <knock_anim ; 정해 둔 쓰러지는 애니메이션
        ldx a:knock_anim
        stx z:rB
        ; CAC1 JSR anim_set ; 쓰러지는 그림을 시작
        jsr far_s_anim_set
        ; CAC4 RTS
        rts
enemy_hit_next:
        ; CAC5 LEAX <$38,X ; 다음 물건
        tay
        clc
        lda z:rX
        adc #56
        sta z:rX
        bcc L636_
        inc z:rX+1
L636_:
        tya
        ; CAC8 DECA  ; 물건 세 개를 모두 볼 때까지
        dec a
        ; CAC9 LBNE enemy_hit_loop
        beq *+5
        jmp enemy_hit_loop
        ; CACD RTS  ; 맞은 물건 없음
        rts
JT_67D8:
        jmp (T_67D8,x)
