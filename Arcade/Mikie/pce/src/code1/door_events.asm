; CODE1: 아케이드 코드 A0C7 - A719 를 옮긴 것(원본: src/main/door_events.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- update_doors: 복도(방 1, 3)에서 열린 문마다 뒤에서 무엇이 나오는지 처리한다
; 문은 $3120 + 8 * (문 번호 - 1)의 기록으로 관리한다(+0 번호, +1 열림, +2 열린 시간, +3 그릴 주소). 여기서는 Y = 기록 +1.
; 방 1은 문 4, 7, 9, $0A, $0C, 방 3은 문 $0D, $0F, $11, $12, $14, $15를 본다.
; 문 $0A와 $12 뒤에는 물건이, 나머지 문 뒤에는 5000점짜리 인물 또는 주인공을 때리는 것이 있다.
; 열린 문을 하나 처리하면 그 프레임은 끝나고, 다음 프레임에 목록의 다음 문부터 이어서 본다.
update_doors:
        ; A0C7 INC door_dice ; 매 프레임 0-5를 돈다
        inc a:door_dice
        ; A0CA LDA door_dice ; 여섯 가지 값
        lda a:door_dice
        ; A0CD CMPA #$06 ; 6이 되면
        cmp #$06
        ; A0CF BNE doors_check_stage
        bne doors_check_stage
        ; A0D1 CLR door_dice ; 0으로
        stz a:door_dice
doors_check_stage:
        ; A0D4 LDA <stage ; 복도인지 확인
        lda a:stage
        ; A0D6 CMPA #$01
        cmp #$01
        ; A0D8 BEQ door_next ; 방 1
        beq door_next
        ; A0DA CMPA #$03
        cmp #$03
        ; A0DC BEQ door_next ; 방 3
        beq door_next
        ; A0DE CLR door_left ; 복도가 아니면 순회 상태를 비워 둔다
        stz a:door_left
        ; A0E1 CLR door_list_ptr ; 16비트 포인터를 한 바이트씩 지운다
        stz a:door_list_ptr
        ; A0E4 CLR door_list_ptr_lo
        stz a:door_list_ptr_lo
        ; A0E7 RTS  ; 복도가 아니면 끝
        rts
door_next:
        ; A0E8 LDA door_left ; 순회 중이던 문이 있는가
        lda a:door_left
        ; A0EB BEQ door_restart ; 0이면 목록을 처음부터 다시
        beq door_restart
        ; A0ED LDX door_list_ptr ; 지난번에 멈춘 자리
        ldx a:door_list_ptr+1
        stx z:rX
        ldx a:door_list_ptr
        stx z:rX+1
        ; A0F0 BRA door_take ; 이어서 본다
        bra door_take
door_restart:
        ; A0F2 LDA #$06 ; 방 1은 문 5개 (+1)
        lda #$06
        ; A0F4 STA door_left
        sta a:door_left
        ; A0F7 LDX #hall1_doors ; 방 1의 문 목록
        ldx #<(hall1_doors)
        stx z:rX
        ldx #>(hall1_doors)
        stx z:rX+1
        ; A0FA LDA <stage ; 방 1인지 방 3인지
        lda a:stage
        ; A0FC CMPA #$01
        cmp #$01
        ; A0FE BEQ door_take
        beq door_take
        ; A100 LDX #hall3_doors ; 방 3의 문 목록
        ldx #<(hall3_doors)
        stx z:rX
        ldx #>(hall3_doors)
        stx z:rX+1
        ; A103 LDA #$07 ; 방 3은 문 6개 (+1)
        lda #$07
        ; A105 STA door_left
        sta a:door_left
door_take:
        ; A108 DEC door_left ; 문 하나를 센다
        dec a:door_left
        ; A10B BEQ door_ret ; 이번 순회 끝
        beq door_ret
        ; A10D LDY ,X++ ; 문 기록의 "열림" 바이트를 가리킨다
        lda (rX)
        sta z:rY+1
        ldy #1
        lda (rX),y
        sta z:rY
        inc z:rX
        bne L445_
        inc z:rX+1
L445_:
        inc z:rX
        bne L446_
        inc z:rX+1
L446_:
        ; A110 STX door_list_ptr ; 이어서 볼 자리를 기억
        ldx z:rX
        stx a:door_list_ptr+1
        ldx z:rX+1
        stx a:door_list_ptr
        ; A113 JMP door_dispatch ; 문 번호별 처리로
        bra door_dispatch
door_ret:
        ; A116 RTS
        rts

; ---- door_dispatch: 문 번호(기록 +0)별로 자리와 사건을 정한다
; 문마다 하는 일은 같다. 닫혀 있으면 그 문에서 시작한 사건을 치우고, 열려 있으면 다음 값을 정해 사건으로 간다.
; trap_x/y = 때리는 것에 맞는 범위의 중심, X = 나올 것의 좌표(상위 X, 하위 Y), B = 문 번호.
; 이미 이 문에서 사건이 시작됐으면 같은 사건을 계속하고, 아니면 door_pick_event에서 고른다.
door_dispatch:
        ; A117 LDA <<-1,Y ; 문 번호
        tax
        clc
        lda z:rY
        adc #<(-1)
        sta z:rP
        lda z:rY+1
        adc #>(-1)
        sta z:rP+1
        txa
        lda (rP)
        ; A119 CMPA #$04 ; 문 4
        cmp #$04
        ; A11B BNE door7 ; 문 4가 아니다
        beq *+5
        jmp door7
        ; A11D LDA ,Y ; 열려 있는가
        lda (rY)
        ; A11F BNE door4_open ; 열림
        bne door4_open
        ; A121 LDA obj4_door ; 문 4가 닫혔다. 여기서 인물이 나왔었는가
        lda a:obj4_door
        ; A124 CMPA #$04
        cmp #$04
        ; A126 BEQ door_clear_bonus ; 인물을 치운다
        beq door_clear_bonus
        ; A128 LDA obj5_door ; 여기서 나쁜 사건이 났었는가
        lda a:obj5_door
        ; A12B CMPA #$04
        cmp #$04
        ; A12D BNE door_next ; 아니면 다음 문
        beq *+5
        jmp door_next
door_clear_trap:
        ; A12F LDD #$0000 ; 나쁜 사건을 모두 지운다
        stz z:rB
        lda #$00
        ; A132 STA obj5_on ; 스프라이트 끔
        sta a:obj5_on
        ; A135 STA trap_delay ; 문 $15의 지연 카운터
        sta a:trap_delay
        ; A138 STA obj5_active ; 다음에 새로 시작하게 한다
        sta a:obj5_active
        ; A13B STD obj5_door ; 문 번호와 시도 횟수
        sta a:obj5_door
        ldx z:rB
        stx a:obj5_door+1
        ; A13E STD obj5_out ; 튀어나옴 표시와 시간
        sta a:obj5_out
        ldx z:rB
        stx a:obj5_out+1
        ; A141 STD obj5_shake ; 떨림과 맞힘 표시
        sta a:obj5_shake
        ldx z:rB
        stx a:obj5_shake+1
        ; A144 BRA door_next ; 다음 문으로
        jmp door_next
door_clear_bonus:
        ; A146 CLRA  ; 인물 사건을 모두 지운다
        cla
        ; A147 CLRB
        stz z:rB
        ; A148 STA trap_delay ; 문 $15의 지연 카운터
        sta a:trap_delay
        ; A14B STA obj4_on ; 인물 끔
        sta a:obj4_on
        ; A14E STA obj4_timer ; 시간을 처음으로
        sta a:obj4_timer
        ; A151 STD obj4_door ; 문 번호와 자리 정함 표시
        sta a:obj4_door
        ldx z:rB
        stx a:obj4_door+1
        ; A154 STA obj6_on ; 두 번째 물체도 끔
        sta a:obj6_on
        ; A157 STA obj6_on2 ; 두 번째 물체의 위쪽
        sta a:obj6_on2
        ; A15A STA obj8_on ; ? 복도에서 obj8을 켜는 곳은 이 구획에 없다
        sta a:obj8_on
        ; A15D STA obj8_on2
        sta a:obj8_on2
        ; A160 BRA door_next ; 다음 문으로
        jmp door_next
door4_open:
        ; A162 LDX #$66A4 ; 맞는 범위의 중심: X = $66, Y = $A4
        ldx #$A4
        stx z:rX
        ldx #$66
        stx z:rX+1
        ; A165 STX trap_x ; 때리는 사건에서 쓴다
        ldx z:rX
        stx a:trap_x+1
        ldx z:rX+1
        stx a:trap_x
        ; A168 LDX #$6AA8 ; 나올 자리: X = $6A, Y = $A8 (주소가 아니라 좌표)
        ldx #$A8
        stx z:rX
        ldx #$6A
        stx z:rX+1
        ; A16B LDD #$A404 ; A는 읽는 곳이 없고 B = 문 번호
        ldx #$04
        stx z:rB
        lda #$A4
        ; A16E STA <tmp_50 ; 이 값은 다시 쓰이지 않는다
        sta a:tmp_50
        ; A170 LDA obj4_door ; 이 문의 인물 사건이 진행 중인가
        lda a:obj4_door
        ; A173 CMPA #$04
        cmp #$04
        ; A175 LBEQ door_bonus_event ; 계속한다
        bne *+5
        jmp door_bonus_event
        ; A179 LDA obj5_door ; 이 문의 나쁜 사건이 진행 중인가
        lda a:obj5_door
        ; A17C CMPA #$04
        cmp #$04
        ; A17E LBEQ door_trap_event ; 계속한다
        bne *+5
        jmp door_trap_event
        ; A182 LBRA door_pick_event ; 새로 고른다
        jmp door_pick_event
door7:
        ; A185 CMPA #$07 ; 문 7
        cmp #$07
        ; A187 BNE door9 ; 문 7이 아니다
        bne door9
        ; A189 LDA ,Y
        lda (rY)
        ; A18B BNE door7_open ; 열림
        bne door7_open
        ; A18D LDA obj4_door ; 문 7이 닫혔다
        lda a:obj4_door
        ; A190 CMPA #$07
        cmp #$07
        ; A192 BEQ door_clear_bonus ; 인물을 치운다
        beq door_clear_bonus
        ; A194 LDA obj5_door ; 여기서 나쁜 사건이 났었는가
        lda a:obj5_door
        ; A197 CMPA #$07
        cmp #$07
        ; A199 LBNE door_next ; 다음 문
        beq *+5
        jmp door_next
        ; A19D BRA door_clear_trap ; 나쁜 사건을 치운다
        jmp door_clear_trap
door7_open:
        ; A19F LDX #$665C ; 맞는 범위: X = $66, Y = $5C (주소가 아니라 좌표)
        ldx #$5C
        stx z:rX
        ldx #$66
        stx z:rX+1
        ; A1A2 STX trap_x ; 때리는 사건에서 쓴다
        ldx z:rX
        stx a:trap_x+1
        ldx z:rX+1
        stx a:trap_x
        ; A1A5 LDX #$6B60 ; 나올 자리: X = $6B, Y = $60 (주소가 아니라 좌표)
        ldx #$60
        stx z:rX
        ldx #$6B
        stx z:rX+1
        ; A1A8 LDD #$5C07 ; B = 문 번호 7
        ldx #$07
        stx z:rB
        lda #$5C
        ; A1AB STA <tmp_50
        sta a:tmp_50
        ; A1AD LDA obj4_door
        lda a:obj4_door
        ; A1B0 CMPA #$07
        cmp #$07
        ; A1B2 LBEQ door_bonus_event ; 인물 사건을 계속
        bne *+5
        jmp door_bonus_event
        ; A1B6 LDA obj5_door
        lda a:obj5_door
        ; A1B9 CMPA #$07
        cmp #$07
        ; A1BB LBEQ door_trap_event ; 나쁜 사건을 계속
        bne *+5
        jmp door_trap_event
        ; A1BF LBRA door_pick_event ; 새로 고른다
        jmp door_pick_event
door9:
        ; A1C2 CMPA #$09 ; 문 9
        cmp #$09
        ; A1C4 BNE door10 ; 문 9가 아니다
        bne door10
        ; A1C6 LDA ,Y
        lda (rY)
        ; A1C8 BNE door9_open ; 열림
        bne door9_open
        ; A1CA LDA obj4_door ; 여기서 인물이 나왔었는가
        lda a:obj4_door
        ; A1CD CMPA #$09
        cmp #$09
        ; A1CF LBEQ door_clear_bonus ; 닫혔으니 인물을 치운다
        bne *+5
        jmp door_clear_bonus
        ; A1D3 LDA obj5_door ; 여기서 나쁜 사건이 났었는가
        lda a:obj5_door
        ; A1D6 CMPA #$09
        cmp #$09
        ; A1D8 LBNE door_next ; 다음 문
        beq *+5
        jmp door_next
        ; A1DC LBRA door_clear_trap ; 나쁜 사건을 치운다
        jmp door_clear_trap
door9_open:
        ; A1DF LDX #$D65C ; 맞는 범위: X = $D6, Y = $5C (좌표)
        ldx #$5C
        stx z:rX
        ldx #$D6
        stx z:rX+1
        ; A1E2 STX trap_x ; 때리는 사건에서 쓴다
        ldx z:rX
        stx a:trap_x+1
        ldx z:rX+1
        stx a:trap_x
        ; A1E5 LDX #$DB60 ; 나올 자리: X = $DB, Y = $60 (좌표)
        ldx #$60
        stx z:rX
        ldx #$DB
        stx z:rX+1
        ; A1E8 LDD #$5C09 ; B = 문 번호 9
        ldx #$09
        stx z:rB
        lda #$5C
        ; A1EB STA <tmp_50
        sta a:tmp_50
        ; A1ED LDA obj4_door
        lda a:obj4_door
        ; A1F0 CMPA #$09
        cmp #$09
        ; A1F2 LBEQ door_bonus_event ; 인물 사건을 계속
        bne *+5
        jmp door_bonus_event
        ; A1F6 LDA obj5_door
        lda a:obj5_door
        ; A1F9 CMPA #$09
        cmp #$09
        ; A1FB LBEQ door_trap_event ; 나쁜 사건을 계속
        bne *+5
        jmp door_trap_event
        ; A1FF LBRA door_pick_event ; 새로 고른다
        jmp door_pick_event
door10:
        ; A202 CMPA #$0A ; 문 $0A
        cmp #$0A
        ; A204 BNE door12 ; 문 $0A가 아니다
        bne door12
        ; A206 LDA ,Y
        lda (rY)
        ; A208 BNE door10_open ; 열림
        bne door10_open
        ; A20A LDA obj4_door
        lda a:obj4_door
        ; A20D CMPA #$0A
        cmp #$0A
        ; A20F LBEQ door_clear_bonus ; 닫혔으니 치운다. 이 문에서는 인물이 나오지 않는다
        bne *+5
        jmp door_clear_bonus
        ; A213 LDA obj5_door ; 여기서 물건을 보여주고 있었는가
        lda a:obj5_door
        ; A216 CMPA #$0A
        cmp #$0A
        ; A218 LBNE door_next ; 다음 문
        beq *+5
        jmp door_next
        ; A21C LBRA door_clear_trap ; 보여주던 물건을 치운다
        jmp door_clear_trap
door10_open:
        ; A21F LDX #$2818 ; 물건을 보여줄 자리: X = $28, Y = $18 (RAM 주소가 아니라 좌표)
        ldx #$18
        stx z:rX
        ldx #$28
        stx z:rX+1
        ; A222 LDB #$0A ; 문 번호
        ldx #$0A
        stx z:rB
        ; A224 LBRA door_item_event ; 이 문 뒤에는 항상 물건이 있다
        jmp door_item_event
door12:
        ; A227 CMPA #$0C ; 문 $0C
        cmp #$0C
        ; A229 BNE door13 ; 문 $0C가 아니다
        bne door13
        ; A22B LDA ,Y
        lda (rY)
        ; A22D BNE door12_open ; 열림
        bne door12_open
        ; A22F LDA obj4_door ; 여기서 인물이 나왔었는가
        lda a:obj4_door
        ; A232 CMPA #$0C
        cmp #$0C
        ; A234 LBEQ door_clear_bonus ; 닫혔으니 인물을 치운다
        bne *+5
        jmp door_clear_bonus
        ; A238 LDA obj5_door
        lda a:obj5_door
        ; A23B CMPA #$0C
        cmp #$0C
        ; A23D LBNE door_next ; 다음 문
        beq *+5
        jmp door_next
        ; A241 LBRA door_clear_trap ; 나쁜 사건을 치운다
        jmp door_clear_trap
door12_open:
        ; A244 LDX #$D614 ; 맞는 범위: X = $D6, Y = $14 (좌표)
        ldx #$14
        stx z:rX
        ldx #$D6
        stx z:rX+1
        ; A247 STX trap_x ; 때리는 사건에서 쓴다
        ldx z:rX
        stx a:trap_x+1
        ldx z:rX+1
        stx a:trap_x
        ; A24A LDX #$DB18 ; 나올 자리: X = $DB, Y = $18 (좌표)
        ldx #$18
        stx z:rX
        ldx #$DB
        stx z:rX+1
        ; A24D LDD #$140C ; B = 문 번호 $0C
        ldx #$0C
        stx z:rB
        lda #$14
        ; A250 STA <tmp_50
        sta a:tmp_50
        ; A252 LDA obj4_door
        lda a:obj4_door
        ; A255 CMPA #$0C
        cmp #$0C
        ; A257 LBEQ door_bonus_event ; 인물 사건을 계속
        bne *+5
        jmp door_bonus_event
        ; A25B LDA obj5_door
        lda a:obj5_door
        ; A25E CMPA #$0C
        cmp #$0C
        ; A260 LBEQ door_trap_event ; 나쁜 사건을 계속
        bne *+5
        jmp door_trap_event
        ; A264 LBRA door_pick_event ; 새로 고른다
        jmp door_pick_event
door13:
        ; A267 CMPA #$0D ; 문 $0D
        cmp #$0D
        ; A269 BNE door15 ; 문 $0D가 아니다. 여기부터는 방 3의 문
        bne door15
        ; A26B LDA ,Y
        lda (rY)
        ; A26D BNE door13_open ; 열림
        bne door13_open
        ; A26F LDA obj4_door ; 여기서 인물이 나왔었는가
        lda a:obj4_door
        ; A272 CMPA #$0D
        cmp #$0D
        ; A274 LBEQ door_clear_bonus ; 닫혔으니 인물을 치운다
        bne *+5
        jmp door_clear_bonus
        ; A278 LDA obj5_door
        lda a:obj5_door
        ; A27B CMPA #$0D
        cmp #$0D
        ; A27D LBNE door_next ; 다음 문
        beq *+5
        jmp door_next
        ; A281 LBRA door_clear_trap ; 나쁜 사건을 치운다
        jmp door_clear_trap
door13_open:
        ; A284 LDX #$22A4 ; 맞는 범위: X = $22, Y = $A4
        ldx #$A4
        stx z:rX
        ldx #$22
        stx z:rX+1
        ; A287 STX trap_x ; 때리는 사건에서 쓴다
        ldx z:rX
        stx a:trap_x+1
        ldx z:rX+1
        stx a:trap_x
        ; A28A LDX #$26A8 ; 나올 자리: X = $26, Y = $A8
        ldx #$A8
        stx z:rX
        ldx #$26
        stx z:rX+1
        ; A28D LDD #$A40D ; B = 문 번호 $0D
        ldx #$0D
        stx z:rB
        lda #$A4
        ; A290 STA <tmp_50
        sta a:tmp_50
        ; A292 LDA obj4_door
        lda a:obj4_door
        ; A295 CMPA #$0D
        cmp #$0D
        ; A297 LBEQ door_bonus_event ; 인물 사건을 계속
        bne *+5
        jmp door_bonus_event
        ; A29B LDA obj5_door
        lda a:obj5_door
        ; A29E CMPA #$0D
        cmp #$0D
        ; A2A0 LBEQ door_trap_event ; 나쁜 사건을 계속
        bne *+5
        jmp door_trap_event
        ; A2A4 LBRA door_pick_event ; 새로 고른다
        jmp door_pick_event
door15:
        ; A2A7 CMPA #$0F ; 문 $0F
        cmp #$0F
        ; A2A9 BNE door17 ; 문 $0F가 아니다
        bne door17
        ; A2AB LDA ,Y
        lda (rY)
        ; A2AD BNE door15_open ; 열림
        bne door15_open
        ; A2AF LDA obj4_door ; 여기서 인물이 나왔었는가
        lda a:obj4_door
        ; A2B2 CMPA #$0F
        cmp #$0F
        ; A2B4 LBEQ door_clear_bonus ; 닫혔으니 인물을 치운다
        bne *+5
        jmp door_clear_bonus
        ; A2B8 LDA obj5_door
        lda a:obj5_door
        ; A2BB CMPA #$0F
        cmp #$0F
        ; A2BD LBNE door_next ; 다음 문
        beq *+5
        jmp door_next
        ; A2C1 LBRA door_clear_trap ; 나쁜 사건을 치운다
        jmp door_clear_trap
door15_open:
        ; A2C4 LDX #$92A4 ; 맞는 범위: X = $92, Y = $A4
        ldx #$A4
        stx z:rX
        ldx #$92
        stx z:rX+1
        ; A2C7 STX trap_x ; 때리는 사건에서 쓴다
        ldx z:rX
        stx a:trap_x+1
        ldx z:rX+1
        stx a:trap_x
        ; A2CA LDX #$96A8 ; 나올 자리: X = $96, Y = $A8
        ldx #$A8
        stx z:rX
        ldx #$96
        stx z:rX+1
        ; A2CD LDD #$A40F ; B = 문 번호 $0F
        ldx #$0F
        stx z:rB
        lda #$A4
        ; A2D0 STA <tmp_50
        sta a:tmp_50
        ; A2D2 LDA obj4_door
        lda a:obj4_door
        ; A2D5 CMPA #$0F
        cmp #$0F
        ; A2D7 LBEQ door_bonus_event ; 인물 사건을 계속
        bne *+5
        jmp door_bonus_event
        ; A2DB LDA obj5_door
        lda a:obj5_door
        ; A2DE CMPA #$0F
        cmp #$0F
        ; A2E0 LBEQ door_trap_event ; 나쁜 사건을 계속
        bne *+5
        jmp door_trap_event
        ; A2E4 LBRA door_pick_event ; 새로 고른다
        jmp door_pick_event
door17:
        ; A2E7 CMPA #$11 ; 문 $11
        cmp #$11
        ; A2E9 BNE door18 ; 문 $11이 아니다
        bne door18
        ; A2EB LDA ,Y
        lda (rY)
        ; A2ED BNE door17_open ; 열림
        bne door17_open
        ; A2EF LDA obj4_door ; 여기서 인물이 나왔었는가
        lda a:obj4_door
        ; A2F2 CMPA #$11
        cmp #$11
        ; A2F4 LBEQ door_clear_bonus ; 닫혔으니 인물을 치운다
        bne *+5
        jmp door_clear_bonus
        ; A2F8 LDA obj5_door
        lda a:obj5_door
        ; A2FB CMPA #$11
        cmp #$11
        ; A2FD LBNE door_next ; 다음 문
        beq *+5
        jmp door_next
        ; A301 LBRA door_clear_trap ; 나쁜 사건을 치운다
        jmp door_clear_trap
door17_open:
        ; A304 LDX #$5A5C ; 맞는 범위: X = $5A, Y = $5C
        ldx #$5C
        stx z:rX
        ldx #$5A
        stx z:rX+1
        ; A307 STX trap_x ; 때리는 사건에서 쓴다
        ldx z:rX
        stx a:trap_x+1
        ldx z:rX+1
        stx a:trap_x
        ; A30A LDX #$5F60 ; 나올 자리: X = $5F, Y = $60
        ldx #$60
        stx z:rX
        ldx #$5F
        stx z:rX+1
        ; A30D LDD #$5C11 ; B = 문 번호 $11
        ldx #$11
        stx z:rB
        lda #$5C
        ; A310 STA <tmp_50
        sta a:tmp_50
        ; A312 LDA obj4_door
        lda a:obj4_door
        ; A315 CMPA #$11
        cmp #$11
        ; A317 LBEQ door_bonus_event ; 인물 사건을 계속
        bne *+5
        jmp door_bonus_event
        ; A31B LDA obj5_door
        lda a:obj5_door
        ; A31E CMPA #$11
        cmp #$11
        ; A320 LBEQ door_trap_event ; 나쁜 사건을 계속
        bne *+5
        jmp door_trap_event
        ; A324 LBRA door_pick_event ; 새로 고른다
        jmp door_pick_event
door18:
        ; A327 CMPA #$12 ; 문 $12
        cmp #$12
        ; A329 BNE door20 ; 문 $12가 아니다
        bne door20
        ; A32B LDA ,Y
        lda (rY)
        ; A32D BNE door18_open ; 열림
        bne door18_open
        ; A32F LDA obj4_door
        lda a:obj4_door
        ; A332 CMPA #$12
        cmp #$12
        ; A334 LBEQ door_clear_bonus ; 닫혔으니 치운다. 이 문에서는 인물이 나오지 않는다
        bne *+5
        jmp door_clear_bonus
door18_closed:
        ; A338 LDA obj5_door ; 여기서 물건을 보여주고 있었는가
        lda a:obj5_door
        ; A33B CMPA #$12
        cmp #$12
        ; A33D LBNE door_next ; 다음 문
        beq *+5
        jmp door_next
        ; A341 LBRA door_clear_trap ; 보여주던 물건을 치운다
        jmp door_clear_trap
door18_open:
        ; A344 LDX #$D860 ; 물건을 보여줄 자리: X = $D8, Y = $60 (좌표)
        ldx #$60
        stx z:rX
        ldx #$D8
        stx z:rX+1
        ; A347 LDB #$12
        ldx #$12
        stx z:rB
        ; A349 LBRA door_item_event ; 이 문 뒤에는 항상 물건이 있다
        jmp door_item_event
door20:
        ; A34C CMPA #$14 ; 문 $14
        cmp #$14
        ; A34E BNE door21 ; 문 $14가 아니다
        bne door21
        ; A350 LDA ,Y
        lda (rY)
        ; A352 BNE door20_open ; 열림
        bne door20_open
        ; A354 LDA obj4_door ; 여기서 인물이 나왔었는가
        lda a:obj4_door
        ; A357 CMPA #$14
        cmp #$14
        ; A359 LBEQ door_clear_bonus ; 닫혔으니 인물을 치운다
        bne *+5
        jmp door_clear_bonus
        ; A35D LDA obj5_door
        lda a:obj5_door
        ; A360 CMPA #$14
        cmp #$14
        ; A362 LBNE door_next ; 다음 문
        beq *+5
        jmp door_next
        ; A366 LBRA door_clear_trap ; 나쁜 사건을 치운다
        jmp door_clear_trap
door20_open:
        ; A369 LDX #$5A14 ; 맞는 범위: X = $5A, Y = $14
        ldx #$14
        stx z:rX
        ldx #$5A
        stx z:rX+1
        ; A36C STX trap_x ; 때리는 사건에서 쓴다
        ldx z:rX
        stx a:trap_x+1
        ldx z:rX+1
        stx a:trap_x
        ; A36F LDX #$5F18 ; 나올 자리: X = $5F, Y = $18
        ldx #$18
        stx z:rX
        ldx #$5F
        stx z:rX+1
        ; A372 LDD #$1414 ; B = 문 번호 $14
        ldx #$14
        stx z:rB
        lda #$14
        ; A375 STA <tmp_50
        sta a:tmp_50
        ; A377 LDA obj4_door
        lda a:obj4_door
        ; A37A CMPA #$14
        cmp #$14
        ; A37C BEQ door_bonus_event ; 인물 사건을 계속
        bne *+5
        jmp door_bonus_event
        ; A37E LDA obj5_door
        lda a:obj5_door
        ; A381 CMPA #$14
        cmp #$14
        ; A383 LBEQ door_trap_event ; 나쁜 사건을 계속
        bne *+5
        jmp door_trap_event
        ; A387 BRA door_pick_event ; 새로 고른다
        bra door_pick_event
door21:
        ; A38A CMPA #$15 ; 문 $15
        cmp #$15
        ; A38C BNE loc_A3C7 ; 목록에 없는 번호는 무시
        bne loc_A3C7
        ; A38E LDA ,Y
        lda (rY)
        ; A390 BNE door21_open ; 열림
        bne door21_open
        ; A392 LDA obj4_door ; 여기서 인물이 나왔었는가
        lda a:obj4_door
        ; A395 CMPA #$15
        cmp #$15
        ; A397 LBEQ door_clear_bonus ; 닫혔으니 인물을 치운다
        bne *+5
        jmp door_clear_bonus
        ; A39B LDA obj5_door
        lda a:obj5_door
        ; A39E CMPA #$15
        cmp #$15
        ; A3A0 LBNE door_next ; 다음 문
        beq *+5
        jmp door_next
        ; A3A4 LBRA door_clear_trap ; 나쁜 사건을 치운다
        jmp door_clear_trap
door21_open:
        ; A3A7 LDX #$9414 ; 맞는 범위: X = $94, Y = $14
        ldx #$14
        stx z:rX
        ldx #$94
        stx z:rX+1
        ; A3AA STX trap_x ; 때리는 사건에서 쓴다
        ldx z:rX
        stx a:trap_x+1
        ldx z:rX+1
        stx a:trap_x
        ; A3AD LDX #$9618 ; 나올 자리: X = $96, Y = $18 (주소가 아니라 좌표)
        ldx #$18
        stx z:rX
        ldx #$96
        stx z:rX+1
        ; A3B0 LDD #$1515 ; B = 문 번호 $15
        ldx #$15
        stx z:rB
        lda #$15
        ; A3B3 STA <tmp_50
        sta a:tmp_50
        ; A3B5 LDA obj4_door
        lda a:obj4_door
        ; A3B8 CMPA #$15
        cmp #$15
        ; A3BA BEQ door_bonus_event ; 인물 사건을 계속
        beq door_bonus_event
        ; A3BC LDA obj5_door
        lda a:obj5_door
        ; A3BF CMPA #$15
        cmp #$15
        ; A3C1 LBEQ door_trap_event ; 나쁜 사건을 계속
        bne *+5
        jmp door_trap_event
        ; A3C5 BRA door_pick_event ; 새로 고른다
        bra door_pick_event
loc_A3C7:
        ; A3C7 RTS  ; 목록 밖의 문
        rts

; ---- door_pick_event: 막 열린 문 뒤에 무엇이 있을지 고른다
; 난수 대신 매 프레임 도는 door_dice를 쓴다. 1-4는 나쁜 사건, 5는 5000점 인물.
; 0이면 이번 프레임은 아무 일도 없고, 문이 아직 열려 있으면 다음에 다시 고른다.
door_pick_event:
        ; A3C8 LDA door_dice ; 0-5 중 하나
        lda a:door_dice
        ; A3CB CMPA #$01
        cmp #$01
        ; A3CD LBEQ door_trap_event ; 1: 나쁜 사건
        bne *+5
        jmp door_trap_event
        ; A3D1 CMPA #$02
        cmp #$02
        ; A3D3 LBEQ door_trap_event ; 2: 나쁜 사건
        bne *+5
        jmp door_trap_event
        ; A3D7 CMPA #$03
        cmp #$03
        ; A3D9 LBEQ door_trap_event ; 3: 나쁜 사건
        bne *+5
        jmp door_trap_event
        ; A3DD CMPA #$04
        cmp #$04
        ; A3DF LBEQ door_trap_event ; 4: 나쁜 사건
        bne *+5
        jmp door_trap_event
        ; A3E3 CMPA #$05
        cmp #$05
        ; A3E5 BEQ door_bonus_event ; 5: 인물이 나온다
        beq door_bonus_event
        ; A3E7 CLR door_dice ; 0: 이번에는 고르지 않는다
        stz a:door_dice
        ; A3EA RTS  ; 문이 열려 있으면 다음에 다시 고른다
        rts

; ---- door_bonus_event: 문에서 인물이 나와 5000점을 준다. 복도마다 한 번뿐이다
; X = 나올 좌표, B = 문 번호. 16프레임 뒤 점수를 주고 32프레임이 지나면 사라진다.
door_bonus_event:
        ; A3EB LDA door_bonus_done
        lda a:door_bonus_done
        ; A3EE BNE bonus_step ; 이미 점수를 준 뒤에는 자리를 새로 잡지 않는다
        bne bonus_step
        ; A3F0 LDA obj4_placed
        lda a:obj4_placed
        ; A3F3 BNE bonus_step ; 자리를 이미 정했다
        bne bonus_step
        ; A3F5 STB obj4_door ; 어느 문의 사건인지 기억
        ldx z:rB
        stx a:obj4_door
        ; A3F8 TFR X,D ; A = X좌표, B = Y좌표
        ldx z:rX
        stx z:rB
        lda z:rX+1
        ; A3FA STA obj4_x ; 아래쪽 스프라이트
        sta a:obj4_x
        ; A3FD STA obj4_x2 ; 위쪽 스프라이트도 같은 X
        sta a:obj4_x2
        ; A400 STB obj4_y ; 아래쪽 스프라이트의 높이
        ldx z:rB
        stx a:obj4_y
        ; A403 ADDB #$10 ; 16픽셀 위
        lda z:rB
        clc
        adc #$10
        sta z:rB
        ; A405 STB obj4_y2
        ldx z:rB
        stx a:obj4_y2
        ; A408 LDU #$3B70 ; 아래 타일 $3B, 속성 $70 (주소가 아니라 값)
        ldx #$70
        stx z:rU
        ldx #$3B
        stx z:rU+1
        ; A40B STU obj4_tile ; 타일과 속성을 한꺼번에
        ldx z:rU
        stx a:obj4_tile+1
        ldx z:rU+1
        stx a:obj4_tile
        ; A40E LDU #$3370 ; 위 타일 $33, 속성 $70 (주소가 아니라 값)
        ldx #$70
        stx z:rU
        ldx #$33
        stx z:rU+1
        ; A411 STU obj4_tile2
        ldx z:rU
        stx a:obj4_tile2+1
        ldx z:rU+1
        stx a:obj4_tile2
        ; A414 LDA obj6_on
        lda a:obj6_on
        ; A417 BNE bonus_step ; 두 번째 물체가 남아 있으면 다음 프레임에 다시 정한다
        bne bonus_step
        ; A419 INC obj4_placed ; 자리 정함
        inc a:obj4_placed
bonus_step:
        ; A41C INC obj4_timer ; 나온 뒤의 시간
        inc a:obj4_timer
        ; A41F LDA obj4_timer
        lda a:obj4_timer
        ; A422 CMPA #$20 ; 32프레임까지 보인다
        cmp #$20
        ; A424 BHI bonus_hide ; 끝났다
        beq L447_
        bcc *+5
        jmp bonus_hide
L447_:
        ; A426 LDA door_bonus_done ; 점수를 준 뒤인가
        lda a:door_bonus_done
        ; A429 BNE bonus_ret ; 점수를 이미 주었으면 그대로 서 있는다
        beq *+5
        jmp bonus_ret
        ; A42B LDA #$01 ; 인물을 보이게 한다
        lda #$01
        ; A42D STA obj4_on
        sta a:obj4_on
        ; A430 STA obj4_on2 ; 위쪽 스프라이트도
        sta a:obj4_on2
        ; A433 LDA obj4_timer
        lda a:obj4_timer
        ; A436 CMPA #$10 ; 16프레임째에
        cmp #$10
        ; A438 BNE bonus_ret ; 아직
        beq *+5
        jmp bonus_ret
        ; A43A TFR X,D
        ldx z:rX
        stx z:rB
        lda z:rX+1
        ; A43C ADDD #$0820 ; 두 번째 물체는 8픽셀 오른쪽, 32픽셀 위
        tax
        clc
        lda z:rB
        adc #$20
        sta z:rB
        txa
        adc #$08
        ; A43F STA obj6_x ; 두 번째 물체의 자리
        sta a:obj6_x
        ; A442 STB obj6_y
        ldx z:rB
        stx a:obj6_y
        ; A445 SUBA #$07 ; 점수는 그보다 7픽셀 왼쪽에
        sec
        sbc #$07
        ; A447 STD <tmp_50 ; 점수 좌표를 잠시 보관
        sta a:tmp_50
        ldx z:rB
        stx a:tmp_50+1
        ; A449 LDA obj6_on
        lda a:obj6_on
        ; A44C BNE bonus_ret ; 이미 나와 있다
        bne bonus_ret
        ; A44E LDU <tmp_50 ; 점수를 띄울 좌표
        ldx a:tmp_50+1
        stx z:rU
        ldx a:tmp_50
        stx z:rU+1
        ; A450 LDA #$07 ; 5000점
        lda #$07
        ; A452 JSR award_points ; 점수 스프라이트를 띄우고 점수를 더한다
        jsr award_points
        ; A455 JSR snd_door_bonus ; 효과음 $21
        jsr snd_door_bonus
        ; A458 INC door_bonus_done ; 이 복도에서는 다시 주지 않는다
        inc a:door_bonus_done
        ; A45B LDD #$6F30 ; 두 번째 물체의 타일 $6F, 속성 $30
        ldx #$30
        stx z:rB
        lda #$6F
        ; A45E STA obj6_tile
        sta a:obj6_tile
        ; A461 STB obj6_attr ; 색
        ldx z:rB
        stx a:obj6_attr
        ; A464 LDA #$01
        lda #$01
        ; A466 STA obj6_on ; 두 번째 물체를 켠다
        sta a:obj6_on
        ; A469 LDU #$3D70 ; 인물의 자세를 바꾼다: 아래 타일 $3D (주소가 아니라 값)
        ldx #$70
        stx z:rU
        ldx #$3D
        stx z:rU+1
        ; A46C STU obj4_tile
        ldx z:rU
        stx a:obj4_tile+1
        ldx z:rU+1
        stx a:obj4_tile
        ; A46F LDU #$3570 ; 위 타일 $35 (주소가 아니라 값)
        ldx #$70
        stx z:rU
        ldx #$35
        stx z:rU+1
        ; A472 STU obj4_tile2 ; 위쪽 스프라이트도 바꾼다
        ldx z:rU
        stx a:obj4_tile2+1
        ldx z:rU+1
        stx a:obj4_tile2
        ; A475 BRA bonus_step ; 한 번 더 세고 끝난다
        jmp bonus_step
bonus_hide:
        ; A477 CLRA
        cla
        ; A478 CLRB
        stz z:rB
        ; A479 STA obj6_on ; 두 번째 물체 끔
        sta a:obj6_on
        ; A47C STB obj4_on ; 인물 끔
        ldx z:rB
        stx a:obj4_on
        ; A47F STA obj4_on2
        sta a:obj4_on2
        ; A482 LDA door_bonus_done
        lda a:door_bonus_done
        ; A485 BNE bonus_ret ; 이미 끝난 것으로 되어 있다
        bne bonus_ret
        ; A487 INC door_bonus_done ; 점수를 주지 못했어도 다시 나오지 않는다
        inc a:door_bonus_done
bonus_ret:
        ; A48A RTS
        rts

; ---- door_trap_event: 문 뒤에서 무언가 튀어나와 가까이 있는 주인공을 때린다
; X = 나올 좌표, B = 문 번호, trap_x/y = 맞는 범위. 첫 프레임에 자리를 잡고, 다음 프레임에 튀어나와 $40프레임 동안 떤다.
door_trap_event:
        ; A48B CMPB #$15 ; 문 $15만
        ldx z:rB
        cpx #$15
        ; A48D BNE trap_start
        bne trap_start
        ; A48F INC trap_delay ; 5프레임 늦게 나온다
        inc a:trap_delay
        ; A492 LDA trap_delay
        lda a:trap_delay
        ; A495 CMPA #$05
        cmp #$05
        ; A497 BHI trap_start ; 이제 나온다
        beq L448_
        bcs trap_start
L448_:
        ; A499 RTS  ; 아직 기다린다
        rts
trap_start:
        ; A49A CLR obj4_on ; 인물 객체를 끈다
        stz a:obj4_on
        ; A49D LDA obj5_active
        lda a:obj5_active
        ; A4A0 BNE trap_hit ; 이미 나왔다
        beq *+5
        jmp trap_hit
        ; A4A2 INC trap_side ; 좌우 모습을 정할 횟수
        inc a:trap_side
        ; A4A5 STB obj5_door ; 어느 문의 사건인지 기억
        ldx z:rB
        stx a:obj5_door
        ; A4A8 INC obj5_tries ; 준비 횟수
        inc a:obj5_tries
        ; A4AB LDA obj5_tries
        lda a:obj5_tries
        ; A4AE CMPA #$0B ; ? 11번째 준비에서만 자리 잡기를 건너뛴다. 까닭 미확인
        cmp #$0B
        ; A4B0 BEQ trap_hit
        bne *+5
        jmp trap_hit
        ; A4B2 TFR X,D ; A = X좌표, B = Y좌표
        ldx z:rX
        stx z:rB
        lda z:rX+1
        ; A4B4 ADDA #$FE ; 반대쪽 모습: 2픽셀 왼쪽
        clc
        adc #$FE
        ; A4B6 ADDB #$0B ; 11픽셀 위
        tax
        lda z:rB
        clc
        adc #$0B
        sta z:rB
        sax
        ; A4B8 STA obj5_x
        sta a:obj5_x
        ; A4BB STB obj5_y
        ldx z:rB
        stx a:obj5_y
        ; A4BE LDY #$1C50 ; 첫 회의 타일 $1C, 속성 $50
        ldx #$50
        stx z:rY
        ldx #$1C
        stx z:rY+1
        ; A4C2 LDA <loops_done ; 첫 회인지 확인
        lda a:loops_done
        ; A4C4 BEQ trap_side_pick
        beq trap_side_pick
        ; A4C6 LDY #$EF10 ; 2회째부터는 타일 $EF, 속성 $10 (주소가 아니라 값)
        ldx #$10
        stx z:rY
        ldx #$EF
        stx z:rY+1
trap_side_pick:
        ; A4CA LDB trap_side
        ldx a:trap_side
        stx z:rB
        ; A4CD ANDB #$03 ; 네 번에 한 번만 반대쪽 모습
        lda z:rB
        and #$03
        sta z:rB
        ; A4CF BEQ trap_show
        beq trap_show
        ; A4D1 TFR X,D
        ldx z:rX
        stx z:rB
        lda z:rX+1
        ; A4D3 ADDA #$04 ; 보통 모습: 4픽셀 오른쪽
        clc
        adc #$04
        ; A4D5 ADDB #$0B
        tax
        lda z:rB
        clc
        adc #$0B
        sta z:rB
        sax
        ; A4D7 STA obj5_x
        sta a:obj5_x
        ; A4DA STB obj5_y
        ldx z:rB
        stx a:obj5_y
        ; A4DD LDY #$1C70 ; 같은 타일을 뒤집은 속성 $70
        ldx #$70
        stx z:rY
        ldx #$1C
        stx z:rY+1
        ; A4E1 LDA <loops_done ; 첫 회인지 확인
        lda a:loops_done
        ; A4E3 BEQ trap_show
        beq trap_show
        ; A4E5 LDY #$EF30 ; 2회째부터는 타일 $EF, 속성 $30 (주소가 아니라 값)
        ldx #$30
        stx z:rY
        ldx #$EF
        stx z:rY+1
trap_show:
        ; A4E9 STY obj5_tile
        ldx z:rY
        stx a:obj5_tile+1
        ldx z:rY+1
        stx a:obj5_tile
        ; A4ED LDA obj5_on
        lda a:obj5_on
        ; A4F0 BNE trap_begin ; 이미 보이면 소리를 다시 내지 않는다
        bne trap_begin
        ; A4F2 JSR snd_door_trap ; 튀어나오는 소리 $22
        jsr snd_door_trap
trap_begin:
        ; A4F5 LDA #$01
        lda #$01
        ; A4F7 STA obj5_on ; 보이게 한다
        sta a:obj5_on
        ; A4FA STA obj5_active ; 다음 프레임부터 때리는 단계
        sta a:obj5_active
        ; A4FD RTS  ; 때리는 단계는 다음 프레임부터
        rts
trap_hit:
        ; A4FE LDA obj5_out
        lda a:obj5_out
        ; A501 BNE trap_check ; 이미 뻗은 상태
        bne trap_check
        ; A503 LDA #$01 ; 한 번만 자리를 옮긴다
        lda #$01
        ; A505 STA obj5_out
        sta a:obj5_out
        ; A508 LDA obj5_x ; 현재 X좌표
        lda a:obj5_x
        ; A50B ADDA #$0D ; 반대쪽 모습은 13픽셀 오른쪽으로
        clc
        adc #$0D
        ; A50D LDB trap_side
        ldx a:trap_side
        stx z:rB
        ; A510 ANDB #$03
        tax
        lda z:rB
        and #$03
        sta z:rB
        sax
        ; A512 BEQ trap_reach ; 반대쪽 모습이다
        beq trap_reach
        ; A514 SUBA #$16 ; 보통 모습은 9픽셀 왼쪽으로 (13 - 22)
        sec
        sbc #$16
trap_reach:
        ; A516 STA obj5_x
        sta a:obj5_x
        ; A519 RTS  ; 이번 프레임은 자리만 옮긴다
        rts
trap_check:
        ; A51A LDA obj5_hit
        lda a:obj5_hit
        ; A51D BNE trap_anim ; 이미 맞혔으면 다시 검사하지 않는다
        beq *+5
        jmp trap_anim
        ; A51F LDX #obj0_ix
        ldx #<(obj0_ix)
        stx z:rX
        ldx #>(obj0_ix)
        stx z:rX+1
        ; A522 LDA trap_x ; 맞는 범위의 중심 X
        lda a:trap_x
        ; A525 LDB trap_side
        ldx a:trap_side
        stx z:rB
        ; A528 ANDB #$03 ; 보통 모습이면 그대로
        tax
        lda z:rB
        and #$03
        sta z:rB
        sax
        ; A52A BNE trap_check_x
        bne trap_check_x
        ; A52C ADDA #$0A ; 반대쪽 모습이면 범위도 10픽셀 오른쪽
        clc
        adc #$0A
trap_check_x:
        ; A52E SUBA <<-$0C,X ; 주인공과의 X 차이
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
        ; A530 ADDA #$0D ; 범위의 시작을 0으로
        clc
        adc #$0D
        ; A532 CMPA #$17 ; -13..+10
        cmp #$17
        ; A534 BHI trap_anim ; 빗나감
        beq L449_
        bcs trap_anim
L449_:
        ; A536 LDA trap_y ; 맞는 범위의 중심 Y
        lda a:trap_y
        ; A539 SUBA <<-$0A,X ; 주인공과의 Y 차이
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
        ; A53B ADDA #$0B ; 범위의 시작을 0으로
        clc
        adc #$0B
        ; A53D CMPA #$13 ; -11..+8
        cmp #$13
        ; A53F BHI trap_anim ; 빗나감
        beq L450_
        bcs trap_anim
L450_:
        ; A541 JSR snd_player_down ; 맞는 소리 $13
        jsr snd_player_down
        ; A544 LDU #obj5_on ; 때린 객체를 주인공에게 알린다
        ldx #<(obj5_on)
        stx z:rU
        ldx #>(obj5_on)
        stx z:rU+1
        ; A547 STU obj0_hitter
        ldx z:rU
        stx a:obj0_hitter+1
        ldx z:rU+1
        stx a:obj0_hitter
        ; A54A LDB #$01 ; ? B는 바로 다음에 쓰이지 않는다
        ldx #$01
        stx z:rB
        ; A54C LDA #$06 ; 주인공 동작 6 = 맞음
        lda #$06
        ; A54E STA obj0_state
        sta a:obj0_state
        ; A551 LDA #$01 ; 한 사건에 한 번만 맞힌다
        lda #$01
        ; A553 STA obj5_hit
        sta a:obj5_hit
        ; A556 LDD #$0100 ; ? $31F0 = 1, $31F1 = 0. 맞은 연출의 초기값으로 보인다
        stz z:rB
        lda #$01
        ; A559 STD caught_side ; 두 바이트를 함께 쓴다
        sta a:caught_side
        ldx z:rB
        stx a:caught_side+1
trap_anim:
        ; A55C LDY #$1450 ; 뻗은 모습: 타일 $14, 속성 $50
        ldx #$50
        stx z:rY
        ldx #$14
        stx z:rY+1
        ; A560 LDA <loops_done
        lda a:loops_done
        ; A562 BEQ trap_anim_side
        beq trap_anim_side
        ; A564 LDY #$F510 ; 2회째부터는 타일 $F5, 속성 $10 (주소가 아니라 값)
        ldx #$10
        stx z:rY
        ldx #$F5
        stx z:rY+1
trap_anim_side:
        ; A568 LDB trap_side
        ldx a:trap_side
        stx z:rB
        ; A56B ANDB #$03
        lda z:rB
        and #$03
        sta z:rB
        ; A56D BEQ trap_shake ; 반대쪽 모습이다
        beq trap_shake
        ; A56F LDY #$1470 ; 뒤집은 속성 $70
        ldx #$70
        stx z:rY
        ldx #$14
        stx z:rY+1
        ; A573 LDA <loops_done
        lda a:loops_done
        ; A575 BEQ trap_shake
        beq trap_shake
        ; A577 LDY #$F530 ; 2회째부터는 타일 $F5, 속성 $30 (주소가 아니라 값)
        ldx #$30
        stx z:rY
        ldx #$F5
        stx z:rY+1
trap_shake:
        ; A57B STY obj5_tile ; 타일과 속성을 쓴다
        ldx z:rY
        stx a:obj5_tile+1
        ldx z:rY+1
        stx a:obj5_tile
        ; A57F LDA obj5_time
        lda a:obj5_time
        ; A582 CMPA #$40 ; $40프레임이 지나면 끝
        cmp #$40
        ; A584 BEQ trap_end
        beq trap_end
        ; A586 INC obj5_time ; 뻗은 시간
        inc a:obj5_time
        ; A589 INC obj5_shake ; 떨림 주기 4프레임
        inc a:obj5_shake
        ; A58C LDA obj5_shake
        lda a:obj5_shake
        ; A58F CMPA #$02
        cmp #$02
        ; A591 BEQ trap_left ; 두 번째 프레임에 왼쪽으로
        beq trap_left
        ; A593 CMPA #$04
        cmp #$04
        ; A595 BEQ trap_right ; 네 번째 프레임에 되돌린다
        beq trap_right
        ; A597 RTS  ; 나머지 프레임은 그대로
        rts
trap_left:
        ; A598 DEC obj5_x ; 2픽셀 왼쪽
        dec a:obj5_x
        ; A59B DEC obj5_x
        dec a:obj5_x
        ; A59E RTS
        rts
trap_right:
        ; A59F INC obj5_x ; 2픽셀 오른쪽
        inc a:obj5_x
        ; A5A2 INC obj5_x
        inc a:obj5_x
        ; A5A5 CLR obj5_shake ; 주기를 다시 시작
        stz a:obj5_shake
        ; A5A8 RTS
        rts
trap_end:
        ; A5A9 CLRA
        cla
        ; A5AA CLRB
        stz z:rB
        ; A5AB STA trap_delay ; 문 $15의 지연도 다시
        sta a:trap_delay
        ; A5AE STD obj5_tile ; 타일을 지운다
        sta a:obj5_tile
        ldx z:rB
        stx a:obj5_tile+1
        ; A5B1 STA obj5_active ; 문이 계속 열려 있으면 같은 사건을 다시 시작한다
        sta a:obj5_active
        ; A5B4 STA obj5_on ; 스프라이트 끔
        sta a:obj5_on
        ; A5B7 STA obj5_hit
        sta a:obj5_hit
        ; A5BA STD obj5_out ; 튀어나옴 표시와 시간을 지운다
        sta a:obj5_out
        ldx z:rB
        stx a:obj5_out+1
        ; A5BD STA obj0_state ; 주인공을 보통 동작 0으로 풀어 준다
        sta a:obj0_state
        ; A5C0 STD obj0_hitter ; 때린 객체 기록을 지운다
        sta a:obj0_hitter
        ldx z:rB
        stx a:obj0_hitter+1
        ; A5C3 RTS
        rts

; ---- door_item_event: 문 $0A(방 1)와 $12(방 3) 뒤의 물건을 보여주고 1000점을 준다
; X = 물건 좌표, B = 문 번호. 방마다 한 번뿐이다. 물건은 32프레임 가까이 보인 뒤 사라진다.
door_item_event:
        ; A5C4 LDA <stage
        lda a:stage
        ; A5C6 CMPA #$01
        cmp #$01
        ; A5C8 BEQ item_hall1 ; 방 1
        beq item_hall1
        ; A5CA LDA <door_item_done3 ; 방 3의 물건
        lda a:door_item_done3
        ; A5CC BNE item_ret ; 이미 끝났다
        beq *+5
        jmp item_ret
        ; A5CE BRA item_start ; 아직이면 보여준다
        bra item_start
item_hall1:
        ; A5D0 LDA <door_item_done1 ; 방 1의 물건
        lda a:door_item_done1
        ; A5D2 BNE item_ret ; 이미 끝났다
        beq *+5
        jmp item_ret
item_start:
        ; A5D4 LDA obj5_active
        lda a:obj5_active
        ; A5D7 BNE item_wait ; 이미 보이고 있다
        bne item_wait
        ; A5D9 STB obj5_door ; 어느 문인지 기억
        ldx z:rB
        stx a:obj5_door
        ; A5DC TFR X,D ; A = X좌표, B = Y좌표
        ldx z:rX
        stx z:rB
        lda z:rX+1
        ; A5DE STA obj5_x
        sta a:obj5_x
        ; A5E1 STB obj5_y
        ldx z:rB
        stx a:obj5_y
        ; A5E4 LDY #$4470 ; 첫 회의 타일 $44, 속성 $70
        ldx #$70
        stx z:rY
        ldx #$44
        stx z:rY+1
        ; A5E8 LDA <loops_done ; 첫 회인지 확인
        lda a:loops_done
        ; A5EA BEQ item_show
        beq item_show
        ; A5EC LDY #$4570 ; 2회째부터는 타일 $45
        ldx #$70
        stx z:rY
        ldx #$45
        stx z:rY+1
item_show:
        ; A5F0 STY obj5_tile
        ldx z:rY
        stx a:obj5_tile+1
        ldx z:rY+1
        stx a:obj5_tile
        ; A5F4 LDA door_item_got
        lda a:door_item_got
        ; A5F7 BNE item_on ; 점수는 한 번만
        bne item_on
        ; A5F9 JSR snd_pickup ; 물건을 줍는 소리 $2B
        jsr snd_pickup
        ; A5FC TFR X,D
        ldx z:rX
        stx z:rB
        lda z:rX+1
        ; A5FE ADDB #$10 ; 점수는 16픽셀 위에
        tax
        lda z:rB
        clc
        adc #$10
        sta z:rB
        sax
        ; A600 TFR D,U
        ldx z:rB
        stx z:rU
        sta z:rU+1
        ; A602 LDA #$04 ; 1000점
        lda #$04
        ; A604 JSR award_points ; 점수 스프라이트를 띄우고 점수를 더한다
        jsr award_points
item_on:
        ; A607 LDA #$01
        lda #$01
        ; A609 STA obj5_on ; 보이게 한다
        sta a:obj5_on
        ; A60C STA obj5_active ; 시간을 세기 시작
        sta a:obj5_active
        ; A60F STA door_item_got ; 점수를 주었다
        sta a:door_item_got
        ; A612 RTS
        rts
item_wait:
        ; A613 INC obj5_active ; 보인 시간
        inc a:obj5_active
        ; A616 LDA obj5_active
        lda a:obj5_active
        ; A619 CMPA #$20 ; $20이 될 때까지 보인다
        cmp #$20
        ; A61B BNE item_ret
        bne item_ret
        ; A61D LDA <stage ; 방별로 끝났다고 기록
        lda a:stage
        ; A61F CMPA #$01
        cmp #$01
        ; A621 BNE item_done3
        bne item_done3
        ; A623 STA <door_item_done1 ; 방 1 (A = 1)
        sta a:door_item_done1
        ; A625 BRA item_hide
        bra item_hide
item_done3:
        ; A627 STA <door_item_done3 ; 방 3 (A = 3)
        sta a:door_item_done3
item_hide:
        ; A629 CLR obj5_on ; 물건을 없앤다
        stz a:obj5_on
        ; A62C CLR obj5_active
        stz a:obj5_active
item_ret:
        ; A62F RTS
        rts

; ---- draw_hall_marker: 복도에서 깜박이는 표시 하나를 그린다
; 주인공이 위층에 있는지 아래층에 있는지에 따라 자리가 바뀐다. ? 나갈 문을 알려주는 표시로 보이나 용도 미확인.
draw_hall_marker:
        ; A630 LDA <stage
        lda a:stage
        ; A632 CMPA #$01
        cmp #$01
        ; A634 BEQ marker_hall1 ; 방 1
        beq marker_hall1
        ; A636 CMPA #$03
        cmp #$03
        ; A638 BEQ marker_hall3 ; 방 3
        beq marker_hall3
        ; A63A RTS  ; 다른 방에는 없다
        rts
marker_hall1:
        ; A63B LDA obj0_y
        lda a:obj0_y
        ; A63E CMPA #$90 ; 높이 $90이 경계
        cmp #$90
        ; A640 BCS marker_hall1_low ; 경계보다 아래
        bcc marker_hall1_low
        ; A642 LDY #$DAC8 ; X = $DA, Y = $C8 (주소가 아니라 좌표)
        ldx #$C8
        stx z:rY
        ldx #$DA
        stx z:rY+1
        ; A646 BRA marker_draw
        bra marker_draw
marker_hall1_low:
        ; A648 LDY #$A338 ; X = $A3, Y = $38 (주소가 아니라 좌표)
        ldx #$38
        stx z:rY
        ldx #$A3
        stx z:rY+1
        ; A64C BRA marker_draw
        bra marker_draw
marker_hall3:
        ; A64E LDA obj0_y
        lda a:obj0_y
        ; A651 CMPA #$48 ; 높이 $48이 경계
        cmp #$48
        ; A653 BCS marker_hall3_low
        bcc marker_hall3_low
        ; A655 LDY #$2680 ; X = $26, Y = $80
        ldx #$80
        stx z:rY
        ldx #$26
        stx z:rY+1
        ; A659 BRA marker_draw
        bra marker_draw
marker_hall3_low:
        ; A65B LDY #$CF38 ; X = $CF, Y = $38
        ldx #$38
        stx z:rY
        ldx #$CF
        stx z:rY+1
marker_draw:
        ; A65F LDA #$70 ; 속성 $70과 $78을
        lda #$70
        ; A661 STA <tmp_50 ; 기본 속성
        sta a:tmp_50
        ; A663 LDA <frame_lo ; 8프레임마다 바꿔 깜박인다
        lda a:frame_lo
        ; A665 ANDA #$08
        and #$08
        ; A667 BEQ marker_put
        beq marker_put
        ; A669 LDA #$78
        lda #$78
        ; A66B STA <tmp_50
        sta a:tmp_50
marker_put:
        ; A66D LDU #sub3_on ; 표시용 작은 객체
        ldx #<(sub3_on)
        stx z:rU
        ldx #>(sub3_on)
        stx z:rU+1
        ; A670 TFR Y,D ; A = X좌표, B = Y좌표
        ldx z:rY
        stx z:rB
        lda z:rY+1
        ; A672 STA <<4,U
        ldy #4
        sta (rU),y
        ; A674 STB <<6,U
        lda z:rB
        ldy #6
        sta (rU),y
        ; A676 LDA #$BF ; 표시 타일 $BF
        lda #$BF
        ; A678 STA <<8,U
        ldy #8
        sta (rU),y
        ; A67A LDA <tmp_50 ; 색을 바꾼다
        lda a:tmp_50
        ; A67C STA <<9,U
        ldy #9
        sta (rU),y
        ; A67E LDA #$01
        lda #$01
        ; A680 STA ,U ; 켠다
        sta (rU)
        ; A682 RTS
        rts

; ---- fly_ask_speed: 단계 1. 거리를 구하고 속도 계산 작업을 요청한다
fly_ask_speed:
        ; A6C1 LDU #obj0_on
        ldx #<(obj0_on)
        stx z:rU
        ldx #>(obj0_on)
        stx z:rU+1
        ; A6C4 LDY #volley_src ; 목적지를 객체처럼 본 주소 (+4 = X, +6 = Y)
        ldx #<(volley_src)
        stx z:rY
        ldx #>(volley_src)
        stx z:rY+1
        ; A6C8 JSR aim_setup ; 두 점의 X, Y 거리
        jsr far_s_aim_setup
        ; A6CB LDD #$1000 ; 작업 $10. A는 0이 아니므로 대기 표시로도 쓴다
        stz z:rB
        lda #$10
        ; A6CE STA <task_busy
        sta a:task_busy
        ; A6D0 JSR post_task ; 작업 큐에 넣는다
        jsr far_s_post_task
        ; A6D3 JSR snd_heart_out ; 하트가 날아가는 소리 $1A
        jsr snd_heart_out
        ; A6D6 INC fly_step ; 다음 단계
        inc a:fly_step
        ; A6D9 RTS
        rts

; ---- heart_fly_start: 주운 하트를 화면 위의 글자 칸으로 날려 보낼 준비를 한다
; 요청(heart_fly)이 있으면 fly_step에 따라 세 단계를 거친다. 속도 계산은 작업 $10에 맡긴다.
heart_fly_start:
        ; A683 LDA heart_fly
        lda a:heart_fly
        ; A686 BEQ heart_fly_ret ; 요청 없음
        beq heart_fly_ret
        ; A688 LDX #sub5_ix ; 날아가는 하트 객체
        ldx #<(sub5_ix)
        stx z:rX
        ldx #>(sub5_ix)
        stx z:rX+1
        ; A68B LDU #heart_fly_tbl
        ldx #<(heart_fly_tbl)
        stx z:rU
        ldx #>(heart_fly_tbl)
        stx z:rU+1
        ; A68E LDA fly_step ; 단계 번호로 갈라진다
        lda a:fly_step
        ; A691 LSLA
        asl a
        ; A692 JMP [A,U]
        tax
        jmp (T_A692,x)
heart_fly_ret:
        ; A694 RTS
        rts

; ---- fly_set_target: 단계 0. 하트를 놓고 목적지를 정한다
fly_set_target:
        ; A695 LDA aim_lock
        lda a:aim_lock
        ; A698 BNE heart_fly_ret ; 다른 물체가 속도 계산을 쓰는 중이면 기다린다
        bne heart_fly_ret
        ; A69A INC aim_lock ; 속도 계산 자리를 차지한다
        inc a:aim_lock
        ; A69D LDA letter_x ; 다음 글자 칸의 X좌표. 글자마다 8씩 커진다($8E41)
        lda a:letter_x
        ; A6A0 LDB #$E8 ; 글자 칸의 높이 $E8
        ldx #$E8
        stx z:rB
        ; A6A2 STA fly_target_x
        sta a:fly_target_x
        ; A6A5 STB fly_target_y
        ldx z:rB
        stx a:fly_target_y
        ; A6A8 LDD heart_x ; 하트를 주운 자리에서 출발
        ldx a:heart_x+1
        stx z:rB
        lda a:heart_x
        ; A6AB STA <<-$0C,X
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
        ; A6AD STB <<-$0A,X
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
        ; A6AF LDD #$9F30 ; 하트 타일 $9F, 속성 $30
        ldx #$30
        stx z:rB
        lda #$9F
        ; A6B2 STD <<-8,X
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
        lda z:rB
        ldy #1
        sta (rP),y
        ; A6B4 LDU #obj0_on ; 거리를 잴 때의 출발점은 주인공 자리로 한다
        ldx #<(obj0_on)
        stx z:rU
        ldx #>(obj0_on)
        stx z:rU+1
        ; A6B7 STU volley_src ; 출발 객체로 등록
        ldx z:rU
        stx a:volley_src+1
        ldx z:rU+1
        stx a:volley_src
        ; A6BA STX aim_shot ; 결과를 받을 객체
        ldx z:rX
        stx a:aim_shot+1
        ldx z:rX+1
        stx a:aim_shot
        ; A6BD INC fly_step ; 다음 단계
        inc a:fly_step
        ; A6C0 RTS
        rts

; ---- fly_launch: 단계 2. 계산이 끝나면 하트를 띄운다
fly_launch:
        ; A6DA LDA <task_busy
        lda a:task_busy
        ; A6DC BNE heart_fly_ret ; 계산 작업이 아직 끝나지 않았다
        beq *+5
        jmp heart_fly_ret
        ; A6DE LDA #$01
        lda #$01
        ; A6E0 STA <<-$10,X ; 하트를 보이게 한다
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
        ; A6E2 STA <<8,X ; ? 작은 객체의 +$18 = 1, 용도 미확인
        ldy #8
        sta (rX),y
        ; A6E4 LDD ,X ; Y속도를 4배로
        ldy #1
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; A6E6 LSLB  ; 16비트 왼쪽 두 칸 = 4배
        asl z:rB
        ; A6E7 ROLA
        rol a
        ; A6E8 LSLB
        asl z:rB
        ; A6E9 ROLA
        rol a
        ; A6EA STD ,X
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
        ; A6EC LDD <<-2,X ; X속도도 4배로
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
        ; A6EE LSLB
        asl z:rB
        ; A6EF ROLA
        rol a
        ; A6F0 LSLB
        asl z:rB
        ; A6F1 ROLA
        rol a
        ; A6F2 STD <<-2,X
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
        ; A6F4 CLR aim_lock ; 속도 계산 자리를 내놓는다
        stz a:aim_lock
        ; A6F7 CLR fly_step ; 다음 하트를 위해 단계를 되돌린다
        stz a:fly_step
        ; A6FA CLR heart_fly ; 요청 처리 완료
        stz a:heart_fly
heart_move_ret:
        ; A6FD RTS
        rts

; ---- heart_fly_move: 날아가는 하트를 움직이고, 도착하면 글자 하나를 보여준다
heart_fly_move:
        ; A6FE LDX #sub5_ix
        ldx #<(sub5_ix)
        stx z:rX
        ldx #>(sub5_ix)
        stx z:rX+1
        ; A701 LDA <<-$10,X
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
        ; A703 BEQ heart_move_ret ; 날아가는 하트 없음
        beq heart_move_ret
        ; A705 JSR add_velocity ; 속도만큼 움직인다
        jsr add_velocity
        ; A708 LDA sub5_y
        lda a:sub5_y
        ; A70B CMPA #$E0 ; 글자 줄 가까이($E0) 왔는가
        cmp #$E0
        ; A70D BCS heart_move_ret
        bcc heart_move_ret
        ; A70F CLR <<-$10,X ; 하트를 없앤다
        tax
        clc
        lda z:rX
        adc #<(-16)
        sta z:rP
        lda z:rX+1
        adc #>(-16)
        sta z:rP+1
        txa
        cla
        sta (rP)
        ; A711 CLR fly_step ; 단계를 처음으로
        stz a:fly_step
        ; A714 LDA #$01 ; 글자를 나타내라는 신호
        lda #$01
        ; A716 STA letter_req
        sta a:letter_req
        ; A719 JMP letter_update ; 바로 글자를 하나 표시한다
        jmp letter_update
