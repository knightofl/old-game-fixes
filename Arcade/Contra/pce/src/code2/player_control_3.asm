; CODE2: 아케이드 코드 8B81 - 9170 를 옮긴 것(원본: src/main/player_control.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 상태 4: 잠수, 맞지 않으며, $5F 프레임 뒤나 위를 누르면 올라온다.
player_st_under_water:
        ; 8B81 LDA <$1E,X
        ldy #30
        lda (rX),y
        ; 8B84 BEQ loc_8BA8 ; 잠수 애니메이션 끝
        beq loc_8BA8
        ; 8B86 DEC <$1E,X
        ldy #30
        lda (rX),y
        dec a
        sta (rX),y
        ; 8B89 LBNE player_locked ; 아직 잠수하는 중
        beq *+5
        jmp player_locked
        ; 8B8D LDA #$BF ; b6 끔: 맞지 않음. 버그: 옆으로 헤엄치면 곧바로 b6:6414 가 다시 켠다(analysis/bugs/player.md)
        lda #$BF
        ; 8B8F ANDA <<-$10,X
        tax
        clc
        lda z:rX
        adc #<(-16)
        sta z:rP
        lda z:rX+1
        adc #>(-16)
        sta z:rP+1
        txa
        and (rP)
        ; 8B91 STA <<-$10,X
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
        ; 8B93 LDA #$5F
        lda #$5F
        ; 8B95 STA <$2C,X ; 숨 95 프레임
        ldy #44
        sta (rX),y
        ; 8B98 LDA #$02 ; 아래를 본다, 몸이 향한 쪽은 유지
        lda #$02
        ; 8B9A LDB <<-3,X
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
        ; 8B9C BPL loc_8BA0
        bpl loc_8BA0
        ; 8B9E LDA #$82
        lda #$82
loc_8BA0:
        ; 8BA0 STA <<-3,X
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
        ; 8BA2 JSR player_anim_body
        jsr player_anim_body
        ; 8BA5 JMP player_floor_object
        jmp player_floor_object
loc_8BA8:
        ; 8BA8 DEC <$2C,X ; 남은 숨: 95 프레임, 그 뒤 저절로 올라온다
        ldy #44
        lda (rX),y
        dec a
        sta (rX),y
        ; 8BAB BEQ loc_8BC8
        beq loc_8BC8
        ; 8BAD LDA <cur_input
        lda z:cur_input
        ; 8BAF ANDA #$0F
        and #$0F
        ; 8BB1 LBEQ player_floor_object ; 방향 없음: 그대로
        bne *+5
        jmp player_floor_object
        ; 8BB5 LDU #input_dir_table
        ldx #<(input_dir_table)
        stx z:rU
        ldx #>(input_dir_table)
        stx z:rU+1
        ; 8BB8 LDA A,U
        tay
        lda (rU),y
        ; 8BBA CMPA #$FF ; 불가능한 조합, 예: 왼쪽과 오른쪽
        cmp #$FF
        ; 8BBC LBEQ player_floor_object
        bne *+5
        jmp player_floor_object
        ; 8BC0 CMPA #$02 ; 아래: 저장된 방향으로 이동
        cmp #$02
        ; 8BC2 BEQ loc_8BD9
        beq loc_8BD9
        ; 8BC4 CMPA #$06 ; 위: 물 위로 올라온다
        cmp #$06
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; 8BC6 BNE loc_8BD9
        bne loc_8BD9
loc_8BC8:
        ; 8BC8 LDB #$37 ; 소리: 물
        ldx #$37
        stx z:rB
        ; 8BCA JSR sound_request
        jsr sound_request
        ; 8BCD LDA #$03 ; 상태 3 로 복귀
        lda #$03
        ; 8BCF STA <<-$0F,X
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
        ; 8BD1 LDA #$40 ; b6 켬: 다시 맞을 수 있음
        lda #$40
        ; 8BD3 ORA <<-$10,X
        tax
        clc
        lda z:rX
        adc #<(-16)
        sta z:rP
        lda z:rX+1
        adc #>(-16)
        sta z:rP+1
        txa
        ora (rP)
        ; 8BD5 STA <<-$10,X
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
        ; 8BD7 BRA loc_8C29
        jmp loc_8C29
loc_8BD9:
        ; 8BD9 CMPA <<-3,X ; 전과 같은 방향: 헤엄친다; 새 방향이면 돌기만 한다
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
        ; 8BDB LBEQ loc_8BE7
        beq loc_8BE7
        ; 8BDF STA <<-3,X ; 새 방향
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
        ; 8BE1 JSR player_anim_body
        jsr player_anim_body
        ; 8BE4 JMP player_floor_object
        jmp player_floor_object
loc_8BE7:
        ; 8BE7 LDU #run_speed_slow ; 다른 방향으로 스크롤하는 스테이지용 느린 속도
        ldx #<(run_speed_slow)
        stx z:rU
        ldx #>(run_speed_slow)
        stx z:rU+1
        ; 8BEA LDA <stage_type
        lda z:stage_type
        ; 8BEC CMPA #$03 ; 스테이지 유형 3 = 옆으로 스크롤
        cmp #$03
        ; 8BEE BEQ loc_8BF3
        beq loc_8BF3
        ; 8BF0 LDU #run_speed_fast ; 실행되는 일 없음: 물은 유형 3인 스테이지 0에만 있다
        ldx #<(run_speed_fast)
        stx z:rU
        ldx #>(run_speed_fast)
        stx z:rU+1
loc_8BF3:
        ; 8BF3 LDA <<-3,X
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
        ; 8BF5 LSLA  ; 워드 인덱스; b7(향한 쪽)은 밀려 나간다
        asl a
        ; 8BF6 LDD A,U
        tay
        lda (rU),y
        tax
        iny
        lda (rU),y
        sta z:rB
        txa
        ; 8BF8 STD <<-2,X ; 좌우 속도만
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
        ; 8BFA CLR ,X
        cla
        sta (rX)
        ; 8BFC CLR <<1,X
        ldy #1
        cla
        sta (rX),y
        ; 8BFE JMP player_move
        jmp player_move

; 상태 3: 헤엄. 아래를 누르면 잠수(상태 4), 총을 쓸 수 있다.
player_st_water:
        ; 8C01 LDA <$1E,X
        ldy #30
        lda (rX),y
        ; 8C04 BEQ loc_8C3D ; 애니메이션으로 고정되지 않음
        bne *+5
        jmp loc_8C3D
        ; 8C06 DEC <$1E,X
        ldy #30
        lda (rX),y
        dec a
        sta (rX),y
        ; 8C09 LBNE player_locked ; 아직 물에 들어가거나 나오는 중
        beq *+5
        jmp player_locked
        ; 8C0D LDA <cur_input
        lda z:cur_input
        ; 8C0F ANDA #$0F
        and #$0F
        ; 8C11 BNE loc_8C43
        beq *+5
        jmp loc_8C43
loc_8C13:
        ; 8C13 LDA #$04 ; 누른 방향 없음: 총은 정면
        lda #$04
        ; 8C15 LDB <<-3,X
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
        ; 8C17 BPL loc_8C1B ; 방향의 b7이 0 = 오른쪽을 본다
        bpl loc_8C1B
        ; 8C19 LDA #$80
        lda #$80
loc_8C1B:
        ; 8C1B CMPA <<-3,X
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
        ; 8C1D BEQ loc_8C2C ; 이미 그렇다
        beq loc_8C2C
        ; 8C1F STA <<-3,X ; 새 방향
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
        ; 8C21 ANDA #$0F
        and #$0F
        ; 8C23 STA <$15,X ; 원하는 총 방향
        ldy #21
        sta (rX),y
        ; 8C26 JSR player_turn_gun
        jsr player_turn_gun
loc_8C29:
        ; 8C29 JSR player_anim_body ; 새 방향의 몸통 그림
        jsr player_anim_body
loc_8C2C:
        ; 8C2C CLRA  ; 멈춰 선다
        cla
        ; 8C2D CLRB
        stz z:rB
        ; 8C2E STD <<-2,X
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
        tax
        lda z:rB
        ldy #1
        sta (rP),y
        sax
        ; 8C30 STD ,X
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
        ; 8C32 LDA <cur_input
        lda z:cur_input
        ; 8C34 ANDA #$10
        and #$10
        ; 8C36 LBNE player_shoot ; 버튼 1: 쏘기
        beq *+5
        jmp player_shoot
        ; 8C3A JMP player_floor_object
        jmp player_floor_object
loc_8C3D:
        ; 8C3D LDA <cur_input
        lda z:cur_input
        ; 8C3F ANDA #$0F
        and #$0F
        ; 8C41 BEQ loc_8C13
        bne *+5
        jmp loc_8C13
loc_8C43:
        ; 8C43 LDU #input_dir_table
        ldx #<(input_dir_table)
        stx z:rU
        ldx #>(input_dir_table)
        stx z:rU+1
        ; 8C46 LDA A,U
        tay
        lda (rU),y
        ; 8C48 CMPA #$FF
        cmp #$FF
        ; 8C4A LBEQ loc_8CB3 ; 불가능한 조합
        bne *+5
        jmp loc_8CB3
        ; 8C4E CMPA #$06 ; 위
        cmp #$06
        ; 8C50 BEQ loc_8C6F
        beq loc_8C6F
        ; 8C52 LDB <cur_input
        ldx z:cur_input
        stx z:rB
        ; 8C54 ANDB #$08 ; 아래를 누름: 잠수
        tax
        lda z:rB
        and #$08
        sta z:rB
        sax
        ; 8C56 BEQ loc_8C8B
        bne *+5
        jmp loc_8C8B
        ; 8C58 LDB #$37
        ldx #$37
        stx z:rB
        ; 8C5A JSR sound_request
        rol a
        eor #1
        ror a
        jsr sound_request
        ; 8C5D LDA #$04
        lda #$04
        ; 8C5F STA <<-$0F,X ; 상태 4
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
        ; 8C61 LDA #$0C
        lda #$0C
        ; 8C63 STA <$1E,X ; 잠수 애니메이션은 12 프레임
        ldy #30
        sta (rX),y
        ; 8C66 LDU #player_dive ; 잠수 애니메이션
        ldx #<(player_dive)
        stx z:rU
        ldx #>(player_dive)
        stx z:rU+1
        ; 8C69 JSR script_set_body
        jsr script_set_body
        ; 8C6C JMP player_floor_object
        jmp player_floor_object
loc_8C6F:
        ; 8C6F LDB <<-3,X ; 위를 겨눔, 향한 쪽 비트는 유지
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
        ; 8C71 BPL loc_8C75
        bpl loc_8C75
        ; 8C73 LDA #$86 ; 왼쪽을 보면서 위(드묾: 플레이에서 관찰 안 됨)
        lda #$86
loc_8C75:
        ; 8C75 CMPA <<-3,X ; 이미 그렇다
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
        ; 8C77 BEQ loc_8C9C
        beq loc_8C9C
        ; 8C79 STA <<-3,X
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
        ; 8C7B LDA #$06
        lda #$06
        ; 8C7D STA <$15,X ; 위
        ldy #21
        sta (rX),y
        ; 8C80 BRA loc_8C96
        bra loc_8C96
loc_8C8B:
        ; 8C8B CMPA <<-3,X ; 방향 그대로: 이동만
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
        ; 8C8D BEQ loc_8C9C
        beq loc_8C9C
        ; 8C8F STA <<-3,X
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
        ; 8C91 ANDA #$0F
        and #$0F
        ; 8C93 STA <$15,X ; 조준 방향 0-7
        ldy #21
        sta (rX),y
loc_8C96:
        ; 8C96 JSR player_anim_body
        jsr player_anim_body
        ; 8C99 JSR player_turn_gun ; 총을 돌리기 시작
        jsr player_turn_gun
loc_8C9C:
        ; 8C9C LDU #run_speed_slow
        ldx #<(run_speed_slow)
        stx z:rU
        ldx #>(run_speed_slow)
        stx z:rU+1
        ; 8C9F LDA <stage_type
        lda z:stage_type
        ; 8CA1 CMPA #$03 ; 스테이지 유형 3 = 옆으로 스크롤
        cmp #$03
        ; 8CA3 BEQ loc_8CA8
        beq loc_8CA8
        ; 8CA5 LDU #run_speed_fast ; 실행되는 일 없음: 물은 유형 3인 스테이지 0에만 있다
        ldx #<(run_speed_fast)
        stx z:rU
        ldx #>(run_speed_fast)
        stx z:rU+1
loc_8CA8:
        ; 8CA8 LDA <<-3,X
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
        ; 8CAA LSLA  ; 방향 x 2
        asl a
        ; 8CAB LDD A,U
        tay
        lda (rU),y
        tax
        iny
        lda (rU),y
        sta z:rB
        txa
        ; 8CAD STD <<-2,X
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
        ; 8CAF CLR ,X ; 상하 이동 없음
        cla
        sta (rX)
        ; 8CB1 CLR <<1,X
        ldy #1
        cla
        sta (rX),y
loc_8CB3:
        ; 8CB3 LDA <cur_input
        lda z:cur_input
        ; 8CB5 ANDA #$10
        and #$10
        ; 8CB7 LBNE player_shoot ; 버튼 1: 쏘기
        beq *+5
        jmp player_shoot
        ; 8CBB JMP player_move ; 이동한 뒤 바닥 검사
        jmp player_move

; 상태 2: 바닥에 엎드림.
player_st_lying:
        ; 8CBE LDA <$1E,X
        ldy #30
        lda (rX),y
        ; 8CC1 BEQ loc_8D00
        bne *+5
        jmp loc_8D00
        ; 8CC3 DEC <$1E,X
        ldy #30
        lda (rX),y
        dec a
        sta (rX),y
        ; 8CC6 LBNE player_locked ; 자세가 아직 고정됨(방금 쏨)
        beq *+5
        jmp player_locked

; 상태 2로 들어간다: 총은 정면, 엎드린 그림.
player_lie_down:
        ; 8CCA LDA #$02
        lda #$02
        ; 8CCC STA <<-$0F,X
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
        ; 8CCE LDB <stage_type
        ldx z:stage_type
        stx z:rB
        ; 8CD0 BEQ loc_8CE8 ; 보스 방에는 총을 위로 든 전용 그림이 있다
        beq loc_8CE8
loc_8CD2:
        ; 8CD2 STA <$1A,X
        ldy #26
        sta (rX),y
        ; 8CD5 JSR player_anim_body
        jsr player_anim_body
        ; 8CD8 CLRA
        cla
        ; 8CD9 LDB <<-3,X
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
        ; 8CDB BMI loc_8CDF ; 왼쪽을 봄: 각도 0
        bmi loc_8CDF
        ; 8CDD LDA #$10 ; 오른쪽을 봄: 각도 $10
        lda #$10
loc_8CDF:
        ; 8CDF STA <$18,X
        ldy #24
        sta (rX),y
        ; 8CE2 CLR <$17,X ; 진행 중인 총 회전을 멈춘다
        ldy #23
        cla
        sta (rX),y
        ; 8CE5 JMP player_floor_object
        jmp player_floor_object
loc_8CE8:
        ; 8CE8 LDB <$1A,X
        tax
        ldy #26
        lda (rX),y
        sta z:rB
        sax
        ; 8CEB CMPB #$06 ; 위를 겨누고 있었다
        ldx z:rB
        cpx #$06
        ; 8CED BNE loc_8CD2
        bne loc_8CD2
        ; 8CEF LDU #player_lying_back ; 엎드림, 뒤에서 본 모습
        ldx #<(player_lying_back)
        stx z:rU
        ldx #>(player_lying_back)
        stx z:rU+1
        ; 8CF2 JSR script_set_body
        jsr script_set_body
        ; 8CF5 LDA #$18 ; 각도 $18 = 위
        lda #$18
        ; 8CF7 STA <$18,X
        ldy #24
        sta (rX),y
        ; 8CFA CLR <$17,X
        ldy #23
        cla
        sta (rX),y
        ; 8CFD JMP player_floor_object
        jmp player_floor_object
loc_8D00:
        ; 8D00 LDA <cur_input
        lda z:cur_input
        ; 8D02 BITA #$07 ; 왼쪽, 오른쪽 또는 위: 일어선다
        bit #$07
        ; 8D04 BNE loc_8D12
        bne loc_8D12
        ; 8D06 BITA #$08
        bit #$08
        ; 8D08 BEQ player_stop ; 아래를 놓음: 일어선다
        beq player_stop
        ; 8D0A BITA #$20 ; 아래와 점프: 바닥 아래로 내려간다
        bit #$20
        ; 8D0C LBNE player_jump
        beq *+5
        jmp player_jump
        ; 8D10 BRA player_stand_fire
        jmp player_stand_fire
loc_8D12:
        ; 8D12 CLR <<-$0F,X ; 상태 0
        tax
        clc
        lda z:rX
        adc #<(-15)
        sta z:rP
        lda z:rX+1
        adc #>(-15)
        sta z:rP+1
        txa
        tax
        cla
        sta (rP)
        sax
        ; 8D14 CLR <cur_input_prev ; 이전 입력을 잊어 방향이 새것으로 처리되게 한다
        stz z:cur_input_prev
        ; 8D16 JMP loc_8DA6
        jmp loc_8DA6

; 상태 0으로 멈춰 선다: 총은 정면(보스 방, 스테이지 유형 0에서는 위), 몸통과 다리는 선 그림.
player_stop:
        ; 8D19 CLR <<-$0F,X
        tax
        clc
        lda z:rX
        adc #<(-15)
        sta z:rP
        lda z:rX+1
        adc #>(-15)
        sta z:rP+1
        txa
        cla
        sta (rP)
        ; 8D1B LDA <stage_type
        lda z:stage_type
        ; 8D1D BEQ loc_8D3F ; 보스 방: 항상 위를 본다
        beq loc_8D3F
        ; 8D1F LDA #$04
        lda #$04
        ; 8D21 LDB <<-3,X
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
        ; 8D23 BPL loc_8D27
        bpl loc_8D27
        ; 8D25 LDA #$80 ; 왼쪽을 본다
        lda #$80
loc_8D27:
        ; 8D27 STA <<-3,X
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
        ; 8D29 ANDA #$04 ; 0 = 왼쪽, 4 = 오른쪽
        and #$04
        ; 8D2B STA <$15,X
        ldy #21
        sta (rX),y
        ; 8D2E JSR player_set_gun ; 총 각도를 돌리지 않고 바로
        jsr far_s_player_set_gun
        ; 8D31 LDU #player_body_stand ; 몸통, 서기
        ldx #<(player_body_stand)
        stx z:rU
        ldx #>(player_body_stand)
        stx z:rU+1
        ; 8D34 JSR script_set_body
        jsr script_set_body
        ; 8D37 LDU #player_legs_stand ; 다리, 서기
        ldx #<(player_legs_stand)
        stx z:rU
        ldx #>(player_legs_stand)
        stx z:rU+1
        ; 8D3A JSR script_set_upper
        jsr script_set_upper
        ; 8D3D BRA loc_8D4F
        bra loc_8D4F
loc_8D3F:
        ; 8D3F LDA #$06 ; 위를 본다
        lda #$06
        ; 8D41 STA <<-3,X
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
        ; 8D43 STA <$15,X
        ldy #21
        sta (rX),y
        ; 8D46 JSR player_set_gun
        jsr far_s_player_set_gun
        ; 8D49 LDU #player_stand_back ; 뒤에서 본 모습, 몸통과 다리가 한 그림
        ldx #<(player_stand_back)
        stx z:rU
        ldx #>(player_stand_back)
        stx z:rU+1
        ; 8D4C JSR script_set_body
        jsr script_set_body
loc_8D4F:
        ; 8D4F CLRA  ; 속도 없음
        cla
        ; 8D50 CLRB
        stz z:rB
        ; 8D51 STD <<-2,X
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
        tax
        lda z:rB
        ldy #1
        sta (rP),y
        sax
        ; 8D53 STD ,X
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y

; 이동 없음: 버튼 1이 눌렸으면 쏘고, 발밑의 바닥을 찾는다.
player_stand_fire:
        ; 8D55 LDA <cur_input
        lda z:cur_input
        ; 8D57 ANDA #$10
        and #$10
        ; 8D59 LBNE player_shoot
        beq *+5
        jmp player_shoot
        ; 8D5D LDA <$1F,X
        ldy #31
        lda (rX),y
        ; 8D60 LBNE player_follow_scroll ; 발판 물체는 스스로 플레이어를 나른다
        beq *+5
        jmp player_follow_scroll
        ; 8D64 LDA <<-$0C,X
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
        ; 8D66 SUBA <scroll_dy ; 이 프레임의 스크롤 뒤 위치를 본다
        sec
        sbc z:scroll_dy
        ; 8D68 ADDA #$10 ; 몸의 중간
        clc
        adc #$10
        ; 8D6A LDB <<-$0A,X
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
        ; 8D6C SUBB <scroll_dx
        tax
        lda z:rB
        sec
        sbc z:scroll_dx
        sta z:rB
        sax
        ; 8D6E ADDB #$20 ; 발, 32 픽셀 아래
        tax
        lda z:rB
        clc
        adc #$20
        sta z:rB
        sax
        ; 8D70 STD <tmp54
        sta z:tmp54
        ldx z:rB
        stx z:tmp54+1
        ; 8D72 JSR map_type_at ; 발 위치의 맵 코드
        jsr map_type_at
        ; 8D75 LBNE player_follow_scroll
        beq *+5
        jmp player_follow_scroll
        ; 8D79 LDD <tmp54
        ldx z:tmp54+1
        stx z:rB
        lda z:tmp54
        ; 8D7B JSR platform_find ; 바닥 구실을 하는 적 물체
        jsr platform_find
        ; 8D7E LBEQ player_start_fall ; 없음: 떨어진다
        bne *+5
        jmp player_start_fall
        ; 8D82 JMP loc_8ECC
        jmp loc_8ECC

; 상태 0: 서기 또는 달리기.
player_st_stand:
        ; 8D85 LDA <$1E,X
        ldy #30
        lda (rX),y
        ; 8D88 BEQ loc_8D97
        beq loc_8D97
        ; 8D8A DEC <$1E,X
        ldy #30
        lda (rX),y
        dec a
        sta (rX),y
        ; 8D8D LBNE player_locked ; 자세가 아직 고정됨, 예: 방금 착지
        beq *+5
        jmp player_locked
        ; 8D91 LDA <cur_input
        lda z:cur_input
        ; 8D93 CLR <cur_input_prev ; 고정 끝: 누르고 있는 방향을 새것으로 처리
        stz z:cur_input_prev
        ; 8D95 BRA loc_8DA6
        bra loc_8DA6
loc_8D97:
        ; 8D97 LDD <cur_input
        ldx z:cur_input+1
        stx z:rB
        lda z:cur_input
        ; 8D99 BITA #$2F
        bit #$2F
        ; 8D9B BNE loc_8DA6 ; 지금 방향이나 점프 버튼
        bne loc_8DA6
        ; 8D9D ANDB #$2F
        lda z:rB
        and #$2F
        sta z:rB
        ; 8D9F LBEQ player_stand_fire ; 지금도 전에도 없음: 그대로
        bne *+5
        jmp player_stand_fire
        ; 8DA3 JMP player_stop ; 방금 놓음: 선 그림으로 바꾼다
        jmp player_stop
loc_8DA6:
        ; 8DA6 BITA #$20
        bit #$20
        ; 8DA8 LBNE player_jump ; 버튼 2: 점프
        beq *+5
        jmp player_jump
        ; 8DAC ANDA #$0F
        and #$0F
        ; 8DAE LBEQ player_stop
        bne *+5
        jmp player_stop
        ; 8DB2 LDU #input_dir_table ; 조이스틱 비트 -> 방향
        ldx #<(input_dir_table)
        stx z:rU
        ldx #>(input_dir_table)
        stx z:rU+1
        ; 8DB5 LDA A,U
        tay
        lda (rU),y
        ; 8DB7 CMPA #$FF
        cmp #$FF
        ; 8DB9 LBEQ player_stop ; 불가능한 조합: 선다
        bne *+5
        jmp player_stop
        ; 8DBD CMPA #$02
        cmp #$02
        ; 8DBF LBEQ player_lie_down ; 아래: 엎드린다
        bne *+5
        jmp player_lie_down
        ; 8DC3 CMPA #$06 ; 위: 달리기 속도 0, 총만 돈다
        cmp #$06
        ; 8DC5 BNE loc_8DFD
        beq *+5
        jmp loc_8DFD
        ; 8DC7 LDB <stage_type
        ldx z:stage_type
        stx z:rB
        ; 8DC9 BEQ loc_8DF0 ; 보스 방
        beq loc_8DF0
        ; 8DCB LDB <<-3,X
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
        ; 8DCD BPL loc_8DD1
        bpl loc_8DD1
        ; 8DCF LDA #$86 ; 위, 왼쪽을 봄
        lda #$86
loc_8DD1:
        ; 8DD1 LDB <cur_input_prev
        ldx z:cur_input_prev
        stx z:rB
        ; 8DD3 ANDB #$0F
        tax
        lda z:rB
        and #$0F
        sta z:rB
        sax
        ; 8DD5 BEQ loc_8DDB ; 방향을 새로 누름: 다시 그린다
        beq loc_8DDB
        ; 8DD7 CMPA <<-3,X ; 그대로: 이동만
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
        ; 8DD9 BEQ loc_8E19
        bne *+5
        jmp loc_8E19
loc_8DDB:
        ; 8DDB STA <<-3,X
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
        ; 8DDD LDA #$06
        lda #$06
        ; 8DDF STA <$15,X ; 위를 겨눔
        ldy #21
        sta (rX),y
        ; 8DE2 LDU #player_body_up ; 몸통, 총은 위로
        ldx #<(player_body_up)
        stx z:rU
        ldx #>(player_body_up)
        stx z:rU+1
        ; 8DE5 JSR script_set_body
        jsr script_set_body
        ; 8DE8 LDU #player_legs_up ; 다리, 서기
        ldx #<(player_legs_up)
        stx z:rU
        ldx #>(player_legs_up)
        stx z:rU+1
        ; 8DEB JSR script_set_upper
        jsr script_set_upper
        ; 8DEE BRA loc_8E17
        bra loc_8E17
loc_8DF0:
        ; 8DF0 STA <<-3,X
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
        ; 8DF2 STA <$15,X
        ldy #21
        sta (rX),y
        ; 8DF5 LDU #player_stand_back ; 뒤에서 본 모습
        ldx #<(player_stand_back)
        stx z:rU
        ldx #>(player_stand_back)
        stx z:rU+1
        ; 8DF8 JSR script_set_body
        jsr script_set_body
        ; 8DFB BRA loc_8E17
        bra loc_8E17
loc_8DFD:
        ; 8DFD LDB <cur_input_prev
        ldx z:cur_input_prev
        stx z:rB
        ; 8DFF ANDB #$0F
        tax
        lda z:rB
        and #$0F
        sta z:rB
        sax
        ; 8E01 BEQ loc_8E07 ; 새로 누름
        beq loc_8E07
        ; 8E03 CMPA <<-3,X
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
        ; 8E05 BEQ loc_8E19 ; 그대로: 이동만
        beq loc_8E19
loc_8E07:
        ; 8E07 STA <<-3,X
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
        ; 8E09 ANDA #$07
        and #$07
        ; 8E0B STA <$15,X ; 조준 방향
        ldy #21
        sta (rX),y
        ; 8E0E JSR player_anim_body
        jsr player_anim_body
        ; 8E11 LDU #player_legs_run ; 다리, 달리기
        ldx #<(player_legs_run)
        stx z:rU
        ldx #>(player_legs_run)
        stx z:rU+1
        ; 8E14 JSR script_set_upper
        jsr script_set_upper
loc_8E17:
        ; 8E17 BSR player_turn_gun ; 총을 돌린다
        jsr player_turn_gun
loc_8E19:
        ; 8E19 LDU #run_speed_slow
        ldx #<(run_speed_slow)
        stx z:rU
        ldx #>(run_speed_slow)
        stx z:rU+1
        ; 8E1C LDA <stage_type
        lda z:stage_type
        ; 8E1E CMPA #$03
        cmp #$03
        ; 8E20 BEQ loc_8E25 ; 스테이지 유형 3 = 옆으로 스크롤
        beq loc_8E25
        ; 8E22 LDU #run_speed_fast ; 프레임당 1.5 픽셀
        ldx #<(run_speed_fast)
        stx z:rU
        ldx #>(run_speed_fast)
        stx z:rU+1
loc_8E25:
        ; 8E25 LDA <<-3,X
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
        ; 8E27 LSLA  ; 방향 x 2, b7은 밀려 나간다
        asl a
        ; 8E28 LDD A,U
        tay
        lda (rU),y
        tax
        iny
        lda (rU),y
        sta z:rB
        txa
        ; 8E2A STD <<-2,X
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
        ; 8E2C CLR ,X ; 상하 이동 없음
        cla
        sta (rX)
        ; 8E2E CLR <<1,X
        ldy #1
        cla
        sta (rX),y
        ; 8E30 LDA <cur_input ; 버튼 1, 이동 여부와 무관
        lda z:cur_input
        ; 8E32 ANDA #$10
        and #$10
        ; 8E34 LBNE player_shoot ; 버튼 1: 쏘기
        beq *+5
        jmp player_shoot
        ; 8E38 JMP player_move
        jmp player_move

; 버튼 1을 눌렀지만 쏘지 못한 경우의 계속: 상태에 따라 이동을 이어 간다.
player_no_shot:
        ; 8E7B LDA <<-$0F,X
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
        ; 8E7D CMPA #$01
        cmp #$01
        ; 8E7F LBEQ player_move ; 공중: 항상 이동
        bne *+5
        jmp player_move
        ; 8E83 CMPA #$02
        cmp #$02
        ; 8E85 BEQ player_floor_object ; 엎드림: 바닥 검사만
        beq player_floor_object
        ; 8E87 LDA <cur_input
        lda z:cur_input
        ; 8E89 ANDA #$0F
        and #$0F
        ; 8E8B LBNE player_move ; 방향을 누르고 있으면 이동
        beq *+5
        jmp player_move
        ; 8E8F BRA player_floor_object
        bra player_floor_object

; 자세 타이머 +$1E 가 도는 동안: 달리던 플레이어는 계속 달린다; 총을 쓸 수 있다.
player_locked:
        ; 8E91 LDA <<-2,X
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
        ; 8E93 BEQ player_floor_object ; 서 있다
        beq player_floor_object
        ; 8E95 CLR ,X
        cla
        sta (rX)
        ; 8E97 CLR <<1,X
        ldy #1
        cla
        sta (rX),y
        ; 8E99 LDA <cur_input
        lda z:cur_input
        ; 8E9B BITA #$10
        bit #$10
        ; 8E9D LBEQ player_move ; 탄 없음
        bne *+5
        jmp player_move
        ; 8EA1 ANDA #$0F
        and #$0F
        ; 8EA3 LBEQ player_shoot ; 방향 없음: 이전 각도로 쏜다
        bne *+5
        jmp player_shoot
        ; 8EA7 LDU #input_dir_table
        ldx #<(input_dir_table)
        stx z:rU
        ldx #>(input_dir_table)
        stx z:rU+1
        ; 8EAA LDA A,U
        tay
        lda (rU),y
        ; 8EAC CMPA #$FF
        cmp #$FF
        ; 8EAE LBEQ player_shoot ; 불가능한 조합: 이전 각도로 쏜다
        bne *+5
        jmp player_shoot
        ; 8EB2 ANDA #$07
        and #$07
        ; 8EB4 STA <$15,X ; 새 총 방향
        ldy #21
        sta (rX),y
        ; 8EB7 JSR player_turn_gun
        jsr player_turn_gun
        ; 8EBA JMP player_shoot ; 쏘기
        jmp player_shoot

; 스스로는 움직이지 않음: 바닥 구실을 하는 적 물체를 따라간 뒤 스크롤을 따라간다.
player_floor_object:
        ; 8EBD LDA <<-$0C,X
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
        ; 8EBF SUBA <scroll_dy
        sec
        sbc z:scroll_dy
        ; 8EC1 ADDA #$10 ; 스크롤 뒤 몸의 중간
        clc
        adc #$10
        ; 8EC3 LDB <<-$0A,X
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
        ; 8EC5 SUBB <scroll_dx
        tax
        lda z:rB
        sec
        sbc z:scroll_dx
        sta z:rB
        sax
        ; 8EC7 ADDB #$20 ; 발
        tax
        lda z:rB
        clc
        adc #$20
        sta z:rB
        sax
        ; 8EC9 JSR platform_find
        jsr platform_find
loc_8ECC:
        ; 8ECC CMPA #$04
        cmp #$04
        ; 8ECE BNE player_follow_scroll ; 4 = 움직이는 바닥
        bne player_follow_scroll
        ; 8ED0 JSR floor_moving ; 그 속도를 더한다
        jsr floor_moving

; 위치에서 이 프레임의 스크롤을 빼고, 왼쪽 경계 $D8 로 제한하고, 애니메이션을 진행한다.
player_follow_scroll:
        ; 8ED3 LDA <<-$0A,X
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
        ; 8ED5 SUBA <scroll_dx
        sec
        sbc z:scroll_dx
        ; 8ED7 STA <<-$0A,X
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        sta (rP)
        ; 8ED9 LDA <<-$0C,X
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
        ; 8EDB SUBA <scroll_dy
        sec
        sbc z:scroll_dy
        ; 8EDD CMPA #$D8 ; 그림의 왼쪽 경계
        cmp #$D8
        ; 8EDF BLS loc_8EE3
        bcc loc_8EE3
        beq loc_8EE3
        ; 8EE1 LDA #$D8
        lda #$D8
loc_8EE3:
        ; 8EE3 STA <<-$0C,X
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
        ; 8EE5 JMP obj_animate
        jmp obj_animate

; 버튼 2. 아래만 함께 누르면: 바닥 아래로 내려간다. 아니면 점프: 프레임당 위로 4픽셀, 옆으로 1픽셀.
player_jump:
        ; 9089 LDA <cur_input
        lda z:cur_input
        ; 908B BITA #$07 ; 왼쪽, 오른쪽 또는 위를 누름: 보통 점프
        bit #$07
        ; 908D BNE loc_9093
        bne loc_9093
        ; 908F ANDA #$08
        and #$08
        ; 9091 BNE player_drop ; 아래만
        beq *+5
        jmp player_drop
loc_9093:
        ; 9093 LDU #jump_speed_table
        ldx #<(jump_speed_table)
        stx z:rU
        ldx #>(jump_speed_table)
        stx z:rU+1
        ; 9096 LDA <cur_input
        lda z:cur_input
        ; 9098 ANDA #$03 ; 왼쪽 / 오른쪽 비트
        and #$03
        ; 909A LDA A,U
        tay
        lda (rU),y
        ; 909C CLRB
        stz z:rB
        ; 909D STD <<-2,X ; 좌우 속도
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
        ; 909F LDD #$FC00 ; 위로 속도, -4.0
        stz z:rB
        lda #$FC
        ; 90A2 STD ,X
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
        ; 90A4 LDA <<5,X
        ldy #5
        lda (rX),y
        ; 90A6 ANDA #$40 ; 참이 되는 일 없음: 무기 바이트의 b6 = 점프 속도 -5.0, 높이 66 대신 102 픽셀(강제로 켜서 측정함). 설정하는 아이템 없음: $F4E7 의 내용은 20 02 04 0A 14 80
        and #$40
        ; 90A8 BEQ loc_90AC
        beq loc_90AC
        ; 90AA DEC ,X
        lda (rX)
        dec a
        sta (rX)
loc_90AC:
        ; 90AC LDA <cur_input
        lda z:cur_input
        ; 90AE ANDA #$0F
        and #$0F
        ; 90B0 BEQ loc_90C7 ; 방향 없음: 보는 쪽 유지
        beq loc_90C7
        ; 90B2 LDU #input_dir_table
        ldx #<(input_dir_table)
        stx z:rU
        ldx #>(input_dir_table)
        stx z:rU+1
        ; 90B5 LDA A,U
        tay
        lda (rU),y
        ; 90B7 CMPA #$FF
        cmp #$FF
        ; 90B9 BEQ loc_90C7
        beq loc_90C7
        ; 90BB CMPA #$06 ; 위: 향한 쪽 비트를 유지
        cmp #$06
        ; 90BD BNE loc_90C5
        bne loc_90C5
        ; 90BF LDB <<-3,X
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
        ; 90C1 BPL loc_90C5
        bpl loc_90C5
        ; 90C3 LDA #$86
        lda #$86
loc_90C5:
        ; 90C5 STA <<-3,X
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
loc_90C7:
        ; 90C7 CLRA
        cla
        ; 90C8 STA <$1F,X ; 발판에서 벗어남
        ldy #31
        sta (rX),y
        ; 90CB STA <$4E,X ; 발판 포인터를 잊는다
        ldy #78
        sta (rX),y
        ; 90CE STA <$4F,X
        ldy #79
        sta (rX),y
        ; 90D1 LDA #$01
        lda #$01
        ; 90D3 STA <<9,X ; 올라가는 중: 바닥은 무시
        ldy #9
        sta (rX),y
        ; 90D5 STA <<-$0F,X ; 상태 1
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
        ; 90D7 JSR player_anim_body
        jsr player_anim_body
        ; 90DA JMP player_move
        jmp player_move
player_drop:
        ; 90E1 LDA <$21,X
        ldy #33
        lda (rX),y
        ; 90E4 LBNE player_lie_down ; 여기서는 내려갈 수 없음: 엎드린다
        beq *+5
        jmp player_lie_down
        ; 90E8 LDA <$1F,X
        ldy #31
        lda (rX),y
        ; 90EB LBNE player_lie_down ; 발판 물체: 엎드린다
        beq *+5
        jmp player_lie_down
        ; 90EF LDA <<-$0A,X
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
        ; 90F1 ADDA #$10 ; 다시 찾지 않도록 바닥 속으로 옮긴다
        clc
        adc #$10
        ; 90F3 STA <<-$0A,X
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        sta (rP)

; 선 자세에서 곧장 아래로 떨어진다.
player_start_fall:
        ; 90F5 CLRA
        cla
        ; 90F6 CLRB
        stz z:rB
        ; 90F7 STD <<-2,X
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
        tax
        lda z:rB
        ldy #1
        sta (rP),y
        sax
        ; 90F9 STD ,X
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
        ; 90FB JSR player_fall
        jsr player_fall
        ; 90FE JMP player_floor_object
        jmp player_floor_object

; 상태 1: 점프 또는 낙하. 공중에서 방향을 바꿀 수 있다.
player_st_air:
        ; 9101 LDA <cur_input
        lda z:cur_input
        ; 9103 ANDA #$0F
        and #$0F
        ; 9105 BEQ loc_9147 ; 방향 없음: 속도 유지
        bne *+5
        jmp loc_9147
        ; 9107 LDU #input_dir_table
        ldx #<(input_dir_table)
        stx z:rU
        ldx #>(input_dir_table)
        stx z:rU+1
        ; 910A LDA A,U
        tay
        lda (rU),y
        ; 910C CMPA #$FF
        cmp #$FF
        ; 910E BEQ loc_9147
        bne *+5
        jmp loc_9147
        ; 9110 CMPA #$02
        cmp #$02
        ; 9112 BEQ loc_9118 ; 아래
        beq loc_9118
        ; 9114 CMPA #$06
        cmp #$06
        ; 9116 BNE loc_9120 ; 위
        bne loc_9120
loc_9118:
        ; 9118 LDB <<-3,X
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
        ; 911A ANDB #$80 ; 위와 아래는 몸이 향한 쪽을 유지한다
        tax
        lda z:rB
        and #$80
        sta z:rB
        sax
        ; 911C STB <tmp54
        ldx z:rB
        stx z:tmp54
        ; 911E ORA <tmp54
        ora z:tmp54
loc_9120:
        ; 9120 LDB <cur_input_prev
        ldx z:cur_input_prev
        stx z:rB
        ; 9122 ANDB #$0F
        tax
        lda z:rB
        and #$0F
        sta z:rB
        sax
        ; 9124 BEQ loc_912A ; 새로 누름
        beq loc_912A
        ; 9126 CMPA <<-3,X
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
        ; 9128 BEQ loc_9134 ; 그대로
        beq loc_9134
loc_912A:
        ; 912A STA <<-3,X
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
        ; 912C ANDA #$07
        and #$07
        ; 912E STA <$15,X ; 총 방향
        ldy #21
        sta (rX),y
        ; 9131 JSR player_turn_gun
        jsr player_turn_gun
loc_9134:
        ; 9134 LDU #run_speed_slow
        ldx #<(run_speed_slow)
        stx z:rU
        ldx #>(run_speed_slow)
        stx z:rU+1
        ; 9137 LDA <stage_type
        lda z:stage_type
        ; 9139 CMPA #$03 ; 스테이지 유형 3 = 옆으로 스크롤
        cmp #$03
        ; 913B BEQ loc_9140
        beq loc_9140
        ; 913D LDU #run_speed_fast ; 프레임당 1.5 픽셀
        ldx #<(run_speed_fast)
        stx z:rU
        ldx #>(run_speed_fast)
        stx z:rU+1
loc_9140:
        ; 9140 LDA <<-3,X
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
        ; 9142 LSLA
        asl a
        ; 9143 LDD A,U
        tay
        lda (rU),y
        tax
        iny
        lda (rU),y
        sta z:rB
        txa
        ; 9145 STD <<-2,X ; 좌우 속도는 바로 적용, 관성 없음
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
loc_9147:
        ; 9147 LDD #$0020 ; 중력: 프레임당 1/8픽셀
        ldx #$20
        stx z:rB
        lda #$00
        ; 914A ADDD ,X
        tax
        clc
        lda z:rB
        ldy #1
        adc (rX),y
        sta z:rB
        txa
        dey
        adc (rX),y
        ; 914C CMPA #$08 ; 한계는 프레임당 8픽셀
        cmp #$08
        ; 914E BEQ loc_9152
        beq loc_9152
        ; 9150 STD ,X
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
loc_9152:
        ; 9152 LDA <cur_input
        lda z:cur_input
        ; 9154 ANDA #$10
        and #$10
        ; 9156 LBEQ player_move ; 탄 없음
        beq player_move
        ; 915A LDA <$18,X
        ldy #24
        lda (rX),y
        ; 915D CMPA #$11 ; 총이 위를 향하고(각도가 $11 보다 큼) 플레이어가 위 경계에 있음: 쏘지 않음
        cmp #$11
        ; 915F BLS loc_9169
        bcc loc_9169
        beq loc_9169
        ; 9161 LDA <<-$0A,X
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
        ; 9163 CMPA #$15
        cmp #$15
        ; 9165 LBLS player_move ; 위 경계에 너무 가깝다
        bcc player_move
        beq player_move
loc_9169:
        ; 9169 LDA <<3,X
        ldy #3
        lda (rX),y
        ; 916B ASRA
        cmp #$80
        ror a
        ; 916C LBCS player_move ; 몸이 그림 밖: 쏘지 않음
        bcs player_move
        ; 9170 JMP player_shoot
        bra player_shoot
