; CODE0: 아케이드 코드 AD25 - ADA1 를 옮긴 것(원본: src/main/enemy_path.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- point_blocked: 점 (A = X, B = Y)가 방의 벽 밖이거나 장애물 안이면 C = 1
; 좌우 벽은 비스듬해서 Y 8픽셀마다 왼쪽 한계를 표($D9FF, 방 6은 $DA16)로 두고 오른쪽은 뒤집어 쓴다.
point_blocked:
        ; AD25 STD <probe_x ; 검사 지점 저장
        sta a:probe_x
        ldx z:rB
        stx a:probe_x+1
        ; AD27 LDA <stage
        lda a:stage
        ; AD29 CMPA #$06 ; 방 6만 위쪽 한계가 다르다
        cmp #$06
        ; AD2B BNE point_wall_top ; 다른 방은 $B0까지
        bne point_wall_top
        ; AD2D CMPB #$90 ; 방 6의 위쪽 벽 Y
        ldx z:rB
        cpx #$90
        ; AD2F BHI point_is_blocked
        beq L491_
        bcs point_is_blocked
L491_:
        ; AD31 BRA point_wall_side
        bra point_wall_side
point_wall_top:
        ; AD33 CMPB #$B0 ; 그 밖의 방의 위쪽 벽 Y
        ldx z:rB
        cpx #$B0
        ; AD35 BHI point_is_blocked
        beq L492_
        bcs point_is_blocked
L492_:
point_wall_side:
        ; AD37 LDA <probe_x
        lda a:probe_x
        ; AD39 BMI point_wall_right ; 화면 오른쪽 절반
        bmi point_wall_right
        ; AD3B BSR wall_table ; 이 높이의 왼쪽 벽 X
        jsr wall_table
        ; AD3D CMPA B,U ; 자기 X가 벽보다 오른쪽인가
        ldy z:rB
        cmp (rU),y
        ; AD3F BHI point_check_zone ; 벽 안쪽이면 장애물 검사로
        beq L493_
        bcs point_check_zone
L493_:
point_is_blocked:
        ; AD41 COMA  ; C = 1: 막힘
        eor #$FF
        sec
        ; AD42 RTS
        rts
point_wall_right:
        ; AD43 BSR wall_table ; 이 높이의 벽 한계
        jsr wall_table
        ; AD45 LDB B,U
        ldy z:rB
        tax
        lda (rU),y
        sta z:rB
        sax
        ; AD47 COMB  ; 왼쪽 한계를 뒤집으면 오른쪽 벽 X
        tax
        lda z:rB
        eor #$FF
        sta z:rB
        sax
        ; AD48 CMPB <probe_x
        ldx z:rB
        cpx a:probe_x
        ; AD4A BCS point_is_blocked ; 벽 바깥
        bcc point_is_blocked
point_check_zone:
        ; AD4C JMP [zone_func] ; 방별 장애물 검사(zone_func_tbl에서 고른 것)
        pha
        lda a:stage
        asl a
        tax
        pla
        jmp (T_AD4C,x)

; ---- wall_table: U = 이 방의 벽 표, B = Y / 8
wall_table:
        ; AD50 PSHS A
        pha
        ; AD52 LDU #left_wall_x ; 보통 방의 왼쪽 벽 X 표
        ldx #<(left_wall_x)
        stx z:rU
        ldx #>(left_wall_x)
        stx z:rU+1
        ; AD55 LDA <stage
        lda a:stage
        ; AD57 CMPA #$06 ; 방 6은 다른 표
        cmp #$06
        ; AD59 BNE wall_table_index
        bne wall_table_index
        ; AD5B LDU #left_wall_x_room6 ; 방 6의 왼쪽 벽 X 표
        ldx #<(left_wall_x_room6)
        stx z:rU
        ldx #>(left_wall_x_room6)
        stx z:rU+1
wall_table_index:
        ; AD5E ANDB #$F8 ; Y 8픽셀 단위
        lda z:rB
        and #$F8
        sta z:rB
        ; AD60 LSRB
        lsr z:rB
        ; AD61 LSRB
        lsr z:rB
        ; AD62 LSRB
        lsr z:rB
        ; AD63 PULS A ; A = 검사할 X
        pla
        ; AD65 RTS
        rts

; ---- zone_check_room0: 방 0의 장애물 검사. Y에 따라 목록의 필요한 줄부터 본다
zone_check_room0:
        ; AD66 LDU #zones_room0 ; 위쪽 줄부터 목록 끝까지
        ldx #<(zones_room0)
        stx z:rU
        ldx #>(zones_room0)
        stx z:rU+1
        ; AD69 LDB <probe_y
        ldx a:probe_y
        stx z:rB
        ; AD6B CMPB #$68 ; Y > $68이면 위쪽 줄부터
        ldx z:rB
        cpx #$68
        ; AD6D BHI point_in_zones
        beq L494_
        bcs point_in_zones
L494_:
        ; AD6F CMPB #$40 ; Y > $40이면 가운데 줄부터
        ldx z:rB
        cpx #$40
        ; AD71 BHI zone_check_room0_mid
        beq L495_
        bcs zone_check_room0_mid
L495_:
        ; AD73 LDU #zones_room0_low ; 나머지는 아래쪽 줄
        ldx #<(zones_room0_low)
        stx z:rU
        ldx #>(zones_room0_low)
        stx z:rU+1
        ; AD76 BRA point_in_zones
        bra point_in_zones
zone_check_room0_mid:
        ; AD78 LDU #zones_room0_mid ; 가운데 줄부터 목록 끝까지
        ldx #<(zones_room0_mid)
        stx z:rU
        ldx #>(zones_room0_mid)
        stx z:rU+1

; ---- point_in_zones: probe_x와 B(Y)가 U부터의 장애물 중 하나 안에 있으면 C = 1
point_in_zones:
        ; AD7B LDA <probe_x
        lda a:probe_x
        ; AD7D CMPA <<2,U ; 왼쪽 변
        ldy #2
        cmp (rU),y
        ; AD7F BCS point_in_zones_next
        bcc point_in_zones_next
        ; AD81 CMPA <<3,U ; 오른쪽 변
        ldy #3
        cmp (rU),y
        ; AD83 BHI point_in_zones_next
        beq L496_
        bcs point_in_zones_next
L496_:
        ; AD85 CMPB ,U ; 위쪽 변
        tax
        lda z:rB
        cmp (rU)
        sax
        ; AD87 BHI point_in_zones_next
        beq L497_
        bcs point_in_zones_next
L497_:
        ; AD89 CMPB <<1,U ; 아래쪽 변
        tax
        lda z:rB
        ldy #1
        cmp (rU),y
        sax
        ; AD8B BCS point_in_zones_next
        bcc point_in_zones_next
        ; AD8D COMA  ; C = 1: 장애물 안
        eor #$FF
        sec
        ; AD8E RTS
        rts
point_in_zones_next:
        ; AD8F LEAU <<4,U ; 다음 장애물, 0이면 끝
        tay
        clc
        lda z:rU
        adc #4
        sta z:rU
        bcc L498_
        inc z:rU+1
L498_:
        tya
        ; AD91 LDA ,U
        lda (rU)
        ; AD93 BNE point_in_zones ; 남은 장애물 계속
        bne point_in_zones
        ; AD95 CLRA  ; C = 0: 비어 있음
        cla
        clc
        ; AD96 RTS
        rts

; ---- zone_check_room1: 방 1은 장애물 검사를 하지 않는다 (앞선 비교에서 C = 0)
zone_check_room1:
        ; AD97 RTS
        rol a
        eor #1
        ror a
        rts

; ---- zone_check_room2: 방 2도 장애물이 없다
zone_check_room2:
        ; AD98 CLRA  ; C = 0
        cla
        clc
        ; AD99 RTS
        rts

; ---- zone_check_room3: 방 3도 검사하지 않는다
zone_check_room3:
        ; AD9A RTS
        rol a
        eor #1
        ror a
        rts

; ---- zone_check_list: 방 4의 검사. zone_ptr 목록 전체를 본다
zone_check_list:
        ; AD9B LDB <probe_y
        ldx a:probe_y
        stx z:rB
        ; AD9D LDU <zone_ptr ; 초기화 때 고른 이 방의 목록
        ldx a:zone_ptr+1
        stx z:rU
        ldx a:zone_ptr
        stx z:rU+1
        ; AD9F BSR point_in_zones
        jsr point_in_zones
        ; ADA1 RTS
        rts
