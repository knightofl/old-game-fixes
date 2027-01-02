; CODE0: 아케이드 코드 7C4A - 7D1A 를 옮긴 것(원본: src/main/player_move.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- player_update: 주인공의 버튼 2와 밀기 시작을 판정하고 상태별 루틴으로 보낸다
; 상태(+1): 0 걷기, 1/3 자리, 2 특별 연출, 4 버튼 2 동작, 5 문 드나들기, 6 $8929의 넘어짐(?), 7 잠시 멈춤, 8 밀기.
; 계단 방(1, 3)에서는 상태 대신 구간 번호로 움직이는 루틴($8099, $82EC)으로 간다.
player_update:
        ; 7C4A LDX #obj0_ix
        ldx #<(obj0_ix)
        stx z:rX
        ldx #>(obj0_ix)
        stx z:rX+1
        ; 7C4D LDA <<2,X
        ldy #2
        lda (rX),y
        ; 7C4F BITA #$01 ; 앉아 있는 동안에는
        bit #$01
        ; 7C51 BEQ loc_7C56
        beq loc_7C56
        ; 7C53 JSR anim_step ; 앉은 채로 애니메이션을 진행
        jsr anim_step
loc_7C56:
        ; 7C56 LDA <<-$0F,X ; 현재 상태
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
        ; 7C58 CMPA #$06 ; 상태 6이면 입력을 새로 받지 않는다
        cmp #$06
        ; 7C5A BEQ loc_7CB2
        bne *+5
        jmp loc_7CB2
        ; 7C5C CMPA #$04 ; 버튼 2 동작 중이면
        cmp #$04
        ; 7C5E LBEQ loc_7D14 ; 바로 그 동작을 잇는다
        bne *+5
        jmp loc_7D14
        ; 7C62 CMPA #$01 ; 자리에 있거나
        cmp #$01
        ; 7C64 BEQ loc_7CB2
        bne *+5
        jmp loc_7CB2
        ; 7C66 CMPA #$02 ; 특별 연출 중이면 버튼 2를 무시
        cmp #$02
        ; 7C68 BEQ loc_7CB2
        bne *+5
        jmp loc_7CB2
        ; 7C6A LDA <pad_old ; 이번 프레임에 새로 눌린 것만
        lda a:pad_old
        ; 7C6C COMA
        eor #$FF
        ; 7C6D ANDA <pad ; 직전에는 떼고 있던 비트만 남긴다
        and a:pad
        ; 7C6F ANDA #$20 ; 버튼 2
        and #$20
        ; 7C71 BEQ loc_7C9E
        beq loc_7C9E
        ; 7C73 LDA <stage ; 방 0에서는
        lda a:stage
        ; 7C75 BNE loc_7C81
        bne loc_7C81
        ; 7C77 JSR find_student ; 바로 옆에 학생(의자)이 있으면 C = 1, U = 그 객체
        jsr far_s_find_student
        ; 7C7A BCC loc_7C81
        bcc loc_7C81
        ; 7C7C LDA <$20,U ; ? 그 객체의 +$20이 0이면
        ldy #32
        lda (rU),y
        ; 7C7F BEQ loc_7C9E ; 버튼 2를 무시
        beq loc_7C9E
loc_7C81:
        ; 7C81 LDA <<-3,X ; 방향이 0-3이 아닌 특수 동작 중에는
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
        ; 7C83 CMPA #$04
        cmp #$04
        ; 7C85 BCC loc_7C9E ; 새 동작을 시작하지 않는다
        bcs loc_7C9E
        ; 7C87 LDA <<-$0F,X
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
        ; 7C89 CMPA #$07 ; 멈춤 상태에서도 마찬가지
        cmp #$07
        ; 7C8B BEQ loc_7C9E
        beq loc_7C9E
        ; 7C8D STA name_col ; 끝난 뒤 돌아갈 상태를 기억
        sta a:name_col
        ; 7C90 LDA #$04 ; 상태 4 = 버튼 2 동작
        lda #$04
        ; 7C92 STA <<-$0F,X ; 상태를 바꾼다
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
        ; 7C94 CLR name_tick ; 동작 경과 시간을 처음으로
        stz a:name_tick
        ; 7C97 LDA name_col
        lda a:name_col
        ; 7C9A CMPA #$05 ; 문을 지나던 중이었다면 계단 방 검사를 건너뛴다
        cmp #$05
        ; 7C9C BEQ loc_7CB2
        beq loc_7CB2
loc_7C9E:
        ; 7C9E LDA <<-$0F,X ; 문을 드나드는 중이 아니면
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
        ; 7CA0 CMPA #$05
        cmp #$05
        ; 7CA2 BEQ loc_7CB2
        beq loc_7CB2
        ; 7CA4 LDA <stage ; 계단 방인지 본다
        lda a:stage
        ; 7CA6 CMPA #$01
        cmp #$01
        ; 7CA8 LBEQ player_stairs_room1 ; 방 1은 구간 이동(왼쪽 계단)
        bne *+5
        jmp player_stairs_room1
        ; 7CAC CMPA #$03
        cmp #$03
        ; 7CAE LBEQ player_stairs_room3 ; 방 3은 구간 이동(오른쪽 계단)
        bne *+5
        jmp player_stairs_room3
loc_7CB2:
        ; 7CB2 LDA <<-$0F,X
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
        ; 7CB4 CMPA #$08 ; 이미 미는 중이면
        cmp #$08
        ; 7CB6 BEQ loc_7D14 ; 그대로 계속
        bne *+5
        jmp loc_7D14
        ; 7CB8 LDB <pad ; B = 방향 입력, 상태 루틴에도 이 값을 넘긴다
        ldx a:pad
        stx z:rB
        ; 7CBA ANDB #$0F
        lda z:rB
        and #$0F
        sta z:rB
        ; 7CBC LDA <<2,X
        ldy #2
        lda (rX),y
        ; 7CBE BITA #$01 ; 앉아 있으면
        bit #$01
        ; 7CC0 BNE loc_7D14 ; 밀기를 시작할 수 없다
        beq *+5
        jmp loc_7D14
        ; 7CC2 BITB #$01 ; 왼쪽
        lda z:rB
        and #$01
        ; 7CC4 BNE loc_7CCF ; 왼쪽 처리로
        bne loc_7CCF
        ; 7CC6 BITB #$02 ; 오른쪽
        lda z:rB
        and #$02
        ; 7CC8 BNE loc_7CCC ; 오른쪽 처리로
        bne loc_7CCC
        ; 7CCA BRA loc_7D14 ; 좌우 입력이 없으면 상태 루틴으로
        jmp loc_7D14
loc_7CCC:
        ; 7CCC CLRA  ; 방향 0 = 오른쪽
        cla
        ; 7CCD BRA loc_7CD1
        bra loc_7CD1
loc_7CCF:
        ; 7CCF LDA #$02 ; 방향 2 = 왼쪽
        lda #$02
loc_7CD1:
        ; 7CD1 STA push_dir ; 밀려는 방향
        sta a:push_dir
        ; 7CD4 LDA <stage ; 현재 방
        lda a:stage
        ; 7CD6 BNE loc_7D14 ; 밀기는 방 0에서만
        beq *+5
        jmp loc_7D14
        ; 7CD8 LDA <pad_old ; 방향을 이번 프레임에 새로 눌렀을 때만
        lda a:pad_old
        ; 7CDA COMA
        eor #$FF
        ; 7CDB ANDA <pad ; 새로 눌린 비트
        and a:pad
        ; 7CDD ANDA #$0F
        and #$0F
        ; 7CDF BEQ loc_7D14 ; 누르고만 있으면 밀지 않는다
        bne *+5
        jmp loc_7D14
        ; 7CE1 PSHS X,B ; 이동 입력과 X를 지킨다
        ldx z:rB
        phx
        ; 7CE3 JSR find_student ; 바로 옆에 학생이 있는지
        jsr far_s_find_student
        ; 7CE6 PULS B,X ; 되찾기
        plx
        stx z:rB
        ; 7CE8 BCC loc_7D14 ; 없으면 보통 이동
        bcc loc_7D14
        ; 7CEA LDA <<4,U ; 학생의 x
        ldy #4
        lda (rU),y
        ; 7CEC CMPA <<-$0C,X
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
        ; 7CEE BCS loc_7CF7 ; 학생이 왼쪽에 있으면 loc_7CF7
        bcc loc_7CF7
        ; 7CF0 LDA push_dir ; 학생이 오른쪽에 있을 때
        lda a:push_dir
        ; 7CF3 BEQ loc_7CFE ; 오른쪽을 눌렀으면 민다
        beq loc_7CFE
        ; 7CF5 BRA loc_7D14 ; 반대쪽을 눌렀으면 보통 이동
        bra loc_7D14
loc_7CF7:
        ; 7CF7 LDA push_dir ; 학생이 왼쪽에 있을 때
        lda a:push_dir
        ; 7CFA CMPA #$02 ; 왼쪽을 눌러야 민다
        cmp #$02
        ; 7CFC BNE loc_7D14
        bne loc_7D14
loc_7CFE:
        ; 7CFE LDA #$08 ; 상태 8 = 밀기
        lda #$08
        ; 7D00 CMPA <<-$0F,X ; 이미 미는 중이 아닐 때만 시작
        tax
        clc
        lda z:rX
        adc #<(-15)
        sta z:rP
        lda z:rX+1
        adc #>(-15)
        sta z:rP+1
        txa
        cmp (rP)
        ; 7D02 BEQ loc_7D14
        beq loc_7D14
        ; 7D04 STA <<-$0F,X ; 상태를 바꾼다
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
        ; 7D06 LDA push_dir
        lda a:push_dir
        ; 7D09 STA <<-3,X ; 학생 쪽을 본다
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
        ; 7D0B PSHS B
        ldx z:rB
        phx
        ; 7D0D JSR set_dir_velocity ; 방향에 맞는 속도
        jsr set_dir_velocity
        ; 7D10 PULS B
        plx
        stx z:rB
        ; 7D12 CLR <<9,X ; +$19 = 밀기 경과 시간을 0으로
        ldy #9
        cla
        sta (rX),y
loc_7D14:
        ; 7D14 LDA <<-$0F,X ; X = 주인공+$10, B = 방향 입력으로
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
        ; 7D16 LDU #player_state_tbl ; 상태별 루틴 표
        ldx #<(player_state_tbl)
        stx z:rU
        ldx #>(player_state_tbl)
        stx z:rU+1
        ; 7D19 LSLA  ; 2바이트 포인터 색인
        asl a
        ; 7D1A JMP [A,U] ; 상태 루틴 실행
        tax
        jmp (T_7D1A,x)
