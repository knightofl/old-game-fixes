; CODE1: 아케이드 코드 b0:7023 - b0:7125 를 옮긴 것(원본: src/main/game_steps.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 플레이 단계의 매 프레임: 마지막 플레이어가 마지막 목숨을 잃으면(플래그 $1094) 게임 단계 6, 컨티뉴 화면으로 간다.
game_over_check:
        ; b0:7023 LDB <all_players_out ; 목숨이 남은 사람이 없으면 95C6 에서 설정
        ldx z:all_players_out
        stx z:rB
        ; b0:7025 BEQ b0_loc_7034
        beq b0_loc_7034
        ; b0:7027 LDA #$06 ; 게임 단계 6: 컨티뉴 화면
        lda #$06
        ; b0:7029 STA <game_step
        sta a:game_step
        ; b0:702B CLR <sub_step
        stz a:sub_step
        ; b0:702D CLR <sub_step2
        stz a:sub_step2
        ; b0:702F LDD #$2030 ; 상위 바이트만 쓴다: step_timer = $20 프레임
        ldx #$30
        stx z:rB
        lda #$20
        ; b0:7032 STA <step_timer
        sta a:step_timer
b0_loc_7034:
        ; b0:7034 RTS
        rts

; 게임 중 참가: 시작 버튼 1 또는 2에 크레디트(또는 무료 플레이)가 있으면 그 플레이어가 게임에 들어온다.
; 출력: $1016 (만들 기록)과 $109F (더할 목숨), 각각 b0 플레이어 1, b1 플레이어 2.
join_check:
        ; b0:7035 LDA <game_running
        lda a:game_running
        ; b0:7037 BEQ b0_loc_7034 ; 어트랙트 모드: 여기서는 참가 불가
        beq b0_loc_7034
        ; b0:7039 CLR <join_request ; 아직 만들어야 할 플레이어 없음
        stz a:join_request
        ; b0:703B LDB <credits ; 크레디트 또는 무료 플레이?
        ldx a:credits
        stx z:rB
        ; b0:703D ORB <free_play
        lda z:rB
        ora z:free_play
        sta z:rB
        ; b0:703F LBEQ b0_loc_70C5 ; 둘 다 없음: 할 일 없음
        bne *+5
        jmp b0_loc_70C5
        ; b0:7043 LDA <p1_joined ; 0이 아님: 플레이어 1은 이미 이 게임에 크레디트를 냈다
        lda z:p1_joined
        ; b0:7045 BNE b0_loc_7085
        bne b0_loc_7085
        ; b0:7047 LDA <sys_input
        lda z:sys_input
        ; b0:7049 BITA #$08 ; 시작 1이 지금 눌리고 ...
        bit #$08
        ; b0:704B BEQ b0_loc_7085
        beq b0_loc_7085
        ; b0:704D LDA <sys_input_prev
        lda z:sys_input_prev
        ; b0:704F BITA #$08 ; ... 이전 프레임에는 안 눌림
        bit #$08
        ; b0:7051 BNE b0_loc_7085
        bne b0_loc_7085
        ; b0:7053 TST <free_play ; 무료 플레이: 크레디트를 빼지 않는다
        ldx z:free_play
        ; b0:7055 BNE b0_loc_705F
        bne b0_loc_705F
        ; b0:7057 TST <credits ; 크레디트 하나로 지불
        ldx a:credits
        ; b0:7059 LBEQ b0_loc_70C5
        bne *+5
        jmp b0_loc_70C5

; 플레이어가 아직 활성인지 7067 에서 검사하기 전에 크레디트를 빼고 $109F 를 설정한다. 버그가 아니다: 활성 플레이어는 항상 $109B / $109C 가 설정되어 있고, 이는 컨티뉴 화면에서만 지워지며 거기서는 706B 가 들여보낸다.
        ; b0:705D DEC <credits
        dec a:credits
b0_loc_705F:
        ; b0:705F LDA <continue_request ; 플레이어 1의 새 목숨을 요청
        lda z:continue_request
        ; b0:7061 ORA #$01
        ora #$01
        ; b0:7063 STA <continue_request
        sta z:continue_request
        ; b0:7065 LDA <players_active
        lda a:players_active
        ; b0:7067 BITA #$01 ; 플레이어 1이 아직 게임에 있나?
        bit #$01
        ; b0:7069 BEQ b0_loc_7071
        beq b0_loc_7071
        ; b0:706B LDA <game_step ; 실행된 적 없음: 활성 플레이어는 이미 참가했음, 705D 참고
        lda a:game_step
        ; b0:706D CMPA #$06 ; 컨티뉴 화면에서는 언제나 참가할 수 있다
        cmp #$06
        ; b0:706F BNE b0_loc_7085
        bne b0_loc_7085
b0_loc_7071:
        ; b0:7071 INC <p1_joined ; 플레이어 1을 참가로 표시
        inc z:p1_joined
        ; b0:7073 LDA <join_request
        lda a:join_request
        ; b0:7075 ORA #$01 ; 플레이어 1의 기록을 만든다
        ora #$01
        ; b0:7077 STA <join_request
        sta a:join_request
        ; b0:7079 LDD #$0501 ; 명령 5: 플레이어 1의 점수를 지운다
        ldx #$01
        stx z:rB
        lda #$05
        ; b0:707C JSR cmd_add_b0
        jsr cmd_add_b0
        ; b0:707F LDD #$0601 ; 명령 6: 그린다
        ldx #$01
        stx z:rB
        lda #$06
        ; b0:7082 JSR cmd_add_b0
        jsr cmd_add_b0
b0_loc_7085:
        ; b0:7085 LDA <p2_joined ; 플레이어 2도 같음
        lda z:p2_joined
        ; b0:7087 BNE b0_loc_70C5
        bne b0_loc_70C5
        ; b0:7089 LDA <sys_input
        lda z:sys_input
        ; b0:708B BITA #$10 ; 시작 2이 지금 눌리고 ...
        bit #$10
        ; b0:708D BEQ b0_loc_70C5
        beq b0_loc_70C5
        ; b0:708F LDA <sys_input_prev
        lda z:sys_input_prev
        ; b0:7091 BITA #$10 ; ... 이전 프레임에는 안 눌림
        bit #$10
        ; b0:7093 BNE b0_loc_70C5
        bne b0_loc_70C5
        ; b0:7095 TST <free_play ; 무료 플레이
        ldx z:free_play
        ; b0:7097 BNE b0_loc_709F
        bne b0_loc_709F
        ; b0:7099 TST <credits ; 남은 크레디트 없음
        ldx a:credits
        ; b0:709B BEQ b0_loc_70C5
        beq b0_loc_70C5
        ; b0:709D DEC <credits ; 크레디트 하나로 지불
        dec a:credits
b0_loc_709F:
        ; b0:709F LDA <continue_request
        lda z:continue_request
        ; b0:70A1 ORA #$02 ; 플레이어 2의 새 목숨을 요청
        ora #$02
        ; b0:70A3 STA <continue_request
        sta z:continue_request
        ; b0:70A5 LDA <players_active
        lda a:players_active
        ; b0:70A7 BITA #$02 ; 플레이어 2이 아직 게임에 있나?
        bit #$02
        ; b0:70A9 BEQ b0_loc_70B1
        beq b0_loc_70B1
        ; b0:70AB LDA <game_step
        lda a:game_step
        ; b0:70AD CMPA #$06 ; 컨티뉴 화면
        cmp #$06
        ; b0:70AF BNE b0_loc_70C5
        bne b0_loc_70C5
b0_loc_70B1:
        ; b0:70B1 INC <p2_joined ; 플레이어 2을 참가로 표시
        inc z:p2_joined
        ; b0:70B3 LDA <join_request
        lda a:join_request
        ; b0:70B5 ORA #$02 ; 플레이어 2의 기록을 만든다
        ora #$02
        ; b0:70B7 STA <join_request
        sta a:join_request
        ; b0:70B9 LDD #$0502 ; 플레이어 2의 점수를 지운다
        ldx #$02
        stx z:rB
        lda #$05
        ; b0:70BC JSR cmd_add_b0
        jsr cmd_add_b0
        ; b0:70BF LDD #$0602 ; 그린다
        ldx #$02
        stx z:rB
        lda #$06
        ; b0:70C2 JSR cmd_add_b0
        jsr cmd_add_b0
b0_loc_70C5:
        ; b0:70C5 LDA <credits ; 마지막으로 본 크레디트 수: 타이틀은 차이가 나면 반응한다
        lda a:credits
        ; b0:70C7 STA <credits_shown
        sta a:credits_shown
        ; b0:70C9 RTS
        rts

; 점수가 기준점을 넘으면 추가 목숨을 준다. 출력: tmp54 = 준 목숨 수(0이 아니면 호출한 쪽이 사운드 3을 낸다).
extra_life_check:
        ; b0:70CA LDA <game_running ; 어트랙트 모드에서는 안 함
        lda a:game_running
        ; b0:70CC BEQ b0_loc_7125
        bne *+5
        jmp b0_loc_7125
        ; b0:70CE LDX #p1_score ; 플레이어 1
        ldx #<(p1_score)
        stx z:rX
        ldx #>(p1_score)
        stx z:rX+1
        ; b0:70D1 LDA <players_active
        lda a:players_active
        ; b0:70D3 LSRA  ; b0: 플레이어 1 활성
        lsr a
        ; b0:70D4 BCC b0_loc_70D8
        bcc b0_loc_70D8
        ; b0:70D6 BSR extra_life_player
        jsr extra_life_player
b0_loc_70D8:
        ; b0:70D8 LDA <players_active
        lda a:players_active
        ; b0:70DA BITA #$02 ; 플레이어 2 활성?
        bit #$02
        ; b0:70DC BEQ b0_loc_7125
        bne *+5
        jmp b0_loc_7125
        ; b0:70DE LDX #p2_score ; 플레이어 2용 루틴으로 이어짐
        ldx #<(p2_score)
        stx z:rX
        ldx #>(p2_score)
        stx z:rX+1

; X = 플레이어의 점수: -3 다음 기준점 워드, 0-3 BCD 점수, +4 첫 추가 목숨 지급됨, +5 목숨(BCD).
extra_life_player:
        ; b0:70E1 LDD ,X ; 점수의 상위 두 바이트
        ldy #1
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b0:70E3 CMPD <<-3,X
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        cmp (rP)
        bne L77_
        tax
        lda z:rB
        ldy #1
        cmp (rP),y
        sax
L77_:
        rol a
        eor #1
        ror a
        ; b0:70E6 BCS b0_loc_7125 ; 기준점 미만
        bcc *+5
        jmp b0_loc_7125
        ; b0:70E8 LDA <bonus_repeat ; 0이 아님: 추가 목숨 반복
        lda z:bonus_repeat
        ; b0:70EA BNE b0_loc_70F0
        bne b0_loc_70F0
        ; b0:70EC LDA <<4,X ; 추가 목숨은 하나뿐, 이미 줬나?
        ldy #4
        lda (rX),y
        ; b0:70EE BNE b0_loc_7125
        beq *+5
        jmp b0_loc_7125
b0_loc_70F0:
        ; b0:70F0 LDA #$01 ; 지급했음을 기억
        lda #$01
        ; b0:70F2 STA <<4,X
        ldy #4
        sta (rX),y
        ; b0:70F4 INC <tmp54 ; 호출한 쪽에 소리를 내라고 알린다
        inc z:tmp54
        ; b0:70F6 LDA <<5,X
        ldy #5
        lda (rX),y
        ; b0:70F8 ADDA #$01 ; 목숨 하나 더, BCD
        sed
        clc
        adc #$01
        cld
        ; b0:70FA DAA
        ; b0:70FB STA <<5,X
        ldy #5
        sta (rX),y
        ; b0:70FD TFR A,B
        sta z:rB
        ; b0:70FF PSHS X ; 표시 루틴용으로 B에 목숨
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ; b0:7101 CMPX #$107C ; 플레이어 1 또는 2: 목숨 표시 위치
        ldx z:rX+1
        cpx #>(p1_score)
        bne L78_
        ldx z:rX
        cpx #<(p1_score)
L78_:
        ; b0:7104 BEQ b0_loc_710B
        beq b0_loc_710B
        ; b0:7106 LDX #K1_TILE_B+$A4 ; 플레이어 2: 모니터 오른쪽
        ldx #$A4
        stx z:rX
        ldx #$2C
        stx z:rX+1
        ; b0:7109 BRA b0_loc_710E
        bra b0_loc_710E
b0_loc_710B:
        ; b0:710B LDX #K1_TILE_B+$304 ; 플레이어 1: 왼쪽
        ldx #$04
        stx z:rX
        ldx #$2F
        stx z:rX+1
b0_loc_710E:
        ; b0:710E JSR lives_draw_one ; 남은 목숨 수를 그린다
        jsr far_s_lives_draw_one
        ; b0:7111 PULS X
        plx
        stx z:rX+1
        plx
        stx z:rX
        ; b0:7113 LDA <bonus_repeat ; 반복 없음: 기준점 그대로
        lda z:bonus_repeat
        ; b0:7115 BEQ b0_loc_7125
        beq b0_loc_7125
        ; b0:7117 LDA <<-2,X ; 다음 기준점 = 이전 값 + 반복 간격(BCD)
        tax
        clc
        lda z:rX
        adc #<(-2)
        sta z:rP
        lda z:rX+1
        adc #>(-2)
        sta z:rP+1
        txa
        lda (rP)
        ; b0:7119 ADDA <bonus_interval_mid
        sed
        clc
        adc z:bonus_interval_mid
        cld
        ; b0:711B DAA
        ; b0:711C STA <<-2,X
        php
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
        plp
        ; b0:711E LDA <<-3,X ; 상위 바이트, 캐리 포함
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
        ; b0:7120 ADCA <bonus_interval
        sed
        adc z:bonus_interval
        cld
        ; b0:7122 DAA
        ; b0:7123 STA <<-3,X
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
        sta (rP)
        plp
b0_loc_7125:
        ; b0:7125 RTS
        rts
