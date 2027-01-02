; CODE0: 아케이드 코드 A71C - A979 를 옮긴 것(원본: src/main/teacher.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- update_enemies: 방 번호별 적 처리 루틴으로 간다 ($F0F8 표)
update_enemies:
        ; A71C LDX #obj1_ix ; 첫 번째 적
        ldx #<(obj1_ix)
        stx z:rX
        ldx #>(obj1_ix)
        stx z:rX+1
        ; A71F LDU #room_enemies_tbl
        ldx #<(room_enemies_tbl)
        stx z:rU
        ldx #>(room_enemies_tbl)
        stx z:rU+1
        ; A722 LDA <stage ; 방 번호가 색인
        lda a:stage
        ; A724 LSLA
        asl a
        ; A725 JMP [A,U] ; 방 0은 바로 아래 room0_enemies
        tax
        jmp (T_A725,x)

; ---- room0_enemies: 방 0(교실)의 적 처리
; $2986의 단계에 따라 $F106 표로 다시 갈라진다. 단계 0이 선생님의 보통 행동이다.
room0_enemies:
        ; A727 JSR demo_game_over_blink ; 데모 화면의 깜박이는 글자
        jsr demo_game_over_blink
        ; A72A JSR volley_update ; ? $3104 단계에 따른 별도 사건 처리
        jsr volley_update
        ; A72D LDX #obj1_ix ; 선생님 객체
        ldx #<(obj1_ix)
        stx z:rX
        ldx #>(obj1_ix)
        stx z:rX+1
        ; A730 LDU #room0_enter_tbl ; 방 0의 단계표
        ldx #<(room0_enter_tbl)
        stx z:rU
        ldx #>(room0_enter_tbl)
        stx z:rU+1
        ; A733 LDA <enter_step ; 이 방 적들의 단계
        lda a:enter_step
        ; A735 LSLA  ; 포인터 하나가 2바이트
        asl a
        ; A736 JMP [A,U] ; $F106 표로
        tax
        jmp (T_A736,x)

; ---- teacher_write: teacher_step 0. 칠판 앞을 오가며 글을 쓴다
teacher_write:
        ; A782 BSR teacher_write_move ; 이동과 글쓰기
        jsr far_s_teacher_write_move
        ; A784 JMP anim_step ; 팔 동작 애니메이션
        jmp anim_step

; ---- teacher_approach: teacher_step 1. 앉아 있는 주인공 옆으로 걸어간다
teacher_approach:
        ; A857 LDA <<-3,X ; 원래 방향을 보존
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
        ; A859 PSHS A
        pha
        ; A85B LDD teacher_dest_x ; 주인공 옆자리
        ldx a:teacher_dest_x+1
        stx z:rB
        lda a:teacher_dest_x
        ; A85E STD <chase_x
        sta a:chase_x
        ldx z:rB
        stx a:chase_x+1
        ; A860 JSR aim_target ; 목표의 방향을 구한다
        jsr aim_target
        ; A863 JSR choose_dir ; 막힌 곳을 피해 갈 방향을 고른다
        jsr far_s_choose_dir
        ; A866 PULS A
        pla
        ; A868 JSR move_new_dir ; 방향이 바뀌었으면 돌고 걷는다
        jsr move_new_dir
        ; A86B LDA <<-$0C,X ; 목적지와의 X 차이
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
        ; A86D SUBA teacher_dest_x
        sec
        sbc a:teacher_dest_x
        ; A870 ADDA #$04 ; -4..+4이면 도착
        clc
        adc #$04
        ; A872 CMPA #$08
        cmp #$08
        ; A874 BHI approach_ret ; 아직
        beq L453_
        bcs approach_ret
L453_:
        ; A876 LDA <<-$0A,X ; 목적지와의 Y 차이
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
        ; A878 SUBA teacher_dest_y
        sec
        sbc a:teacher_dest_y
        ; A87B ADDA #$04 ; 이것도 -4..+4
        clc
        adc #$04
        ; A87D CMPA #$08
        cmp #$08
        ; A87F BHI approach_ret
        beq L454_
        bcs approach_ret
L454_:
        ; A881 LDA #$80 ; 128프레임 동안 서 있는다
        lda #$80
        ; A883 STA teacher_timer
        sta a:teacher_timer
        ; A886 LDB #$01 ; 아래쪽(주인공 쪽)을 본다
        ldx #$01
        stx z:rB
        ; A888 STB <<-3,X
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
        ; A88A LDU #anim_teacher ; 선생님 애니메이션 1: 아래로 걷기
        ldx #<(anim_teacher)
        stx z:rU
        ldx #>(anim_teacher)
        stx z:rU+1
        ; A88D JSR anim_set
        jsr anim_set
        ; A890 INC teacher_step ; 다음 단계
        inc a:teacher_step
approach_ret:
        ; A893 RTS
        rts

; ---- teacher_go_back: teacher_step 3. 칠판으로 걸어 돌아간다
teacher_go_back:
        ; A8B8 JSR walk_to_board ; 도착하면 teacher_step이 0이 된다
        jsr walk_to_board
        ; A8BB TST teacher_step
        ldx a:teacher_step
        ; A8BE BNE go_back_ret ; 아직 걷는 중
        bne go_back_ret
        ; A8C0 CLR board_wait ; 다시 글을 쓸 수 있다
        stz a:board_wait
go_back_ret:
        ; A8C3 RTS
        rts

; ---- teacher_return: teacher_mode 2. 칠판으로 돌아가다가 주인공이 일어나면 다시 쫓는다
teacher_return:
        ; A8F5 LDA obj0_flags ; 주인공이 앉아 있는가
        lda a:obj0_flags
        ; A8F8 ANDA #$01
        and #$01
        ; A8FA BNE walk_to_board ; 앉아 있으면 계속 돌아간다
        bne walk_to_board
        ; A8FC LDA <frame_lo ; 64프레임에 한 번만 알아챈다
        lda a:frame_lo
        ; A8FE ANDA #$3F
        and #$3F
        ; A900 BNE walk_to_board
        bne walk_to_board
        ; A902 LDA #$02 ; 곧 방향을 고르게 한다
        lda #$02
        ; A904 STA <<-$0D,X ; 2프레임 뒤 방향을 고른다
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
        ; A906 DEC teacher_mode ; 다시 추적으로
        dec a:teacher_mode
        ; A909 RTS
        rts

; ---- walk_to_board: 칠판 앞(X = $66, Y = $AA)으로 걷고, 도착하면 글쓰기를 다시 시작한다
walk_to_board:
        ; A90A LDD #$66AA ; 칠판 앞자리
        ldx #$AA
        stx z:rB
        lda #$66
        ; A90D STD <chase_x
        sta a:chase_x
        ldx z:rB
        stx a:chase_x+1
        ; A90F LDA <<-3,X ; 원래 방향을 보존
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
        ; A911 PSHS A
        pha
        ; A913 JSR aim_target ; 목표의 방향을 구한다
        jsr aim_target
        ; A916 JSR choose_dir ; 막힌 곳을 피해 갈 방향을 고른다
        jsr far_s_choose_dir
        ; A919 PULS A
        pla
        ; A91B JSR move_new_dir ; 방향을 바꾸고 걷는다
        jsr move_new_dir
        ; A91E LDA <<-$0A,X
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
        ; A920 CMPA #$AA ; 칠판 높이까지 올라왔는가
        cmp #$AA
        ; A922 BCS walk_board_ret ; 아직
        bcs *+5
        jmp walk_board_ret
        ; A924 LDA <<-$0C,X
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
        ; A926 SUBA #$66 ; X는 $66에서 -3..+3
        sec
        sbc #$66
        ; A928 ADDA #$03
        clc
        adc #$03
        ; A92A CMPA #$06
        cmp #$06
        ; A92C BHI walk_board_ret ; 아직
        beq L455_
        bcs walk_board_ret
L455_:
        ; A92E LDD #anim_teacher_write ; 글쓰는 팔 동작
        ldx #<(anim_teacher_write)
        stx z:rB
        lda #>(anim_teacher_write)
        ; A931 STD <<-6,X
        tax
        clc
        lda z:rX
        adc #<(-6)
        sta z:rP
        lda z:rX+1
        adc #>(-6)
        sta z:rP+1
        txa
        sta (rP)
        lda z:rB
        ldy #1
        sta (rP),y
        ; A933 LDA <<-3,X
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
        ; A935 BEQ board_right ; 오른쪽을 보고 있으면 오른쪽부터
        beq board_right
        ; A937 LDA #$02 ; 아니면 왼쪽으로 가는 것으로 시작
        lda #$02
        ; A939 STA <<-3,X ; 방향 2 = 왼쪽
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
        ; A93B LDD #$FFC0 ; 왼쪽으로 4프레임에 1픽셀
        ldx #$C0
        stx z:rB
        lda #$FF
        ; A93E BRA board_restart
        bra board_restart
board_right:
        ; A940 LDD #$0040 ; 오른쪽으로 4프레임에 1픽셀
        ldx #$40
        stx z:rB
        lda #$00
board_restart:
        ; A943 STD <<-2,X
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
        ; A945 CLR teacher_mode ; 칠판 앞 행동으로
        stz a:teacher_mode
        ; A948 CLR teacher_step ; 글쓰기 단계부터
        stz a:teacher_step
walk_board_ret:
        ; A94B RTS
        rts

; ---- set_teacher_speed: 선생님의 속도를 난이도와 상태에 맞춘다
set_teacher_speed:
        ; A94C CLRB  ; 추적 중에는 속도표 0번
        stz z:rB
        ; A94D LDA teacher_mode
        lda a:teacher_mode
        ; A950 CMPA #$01 ; 추적 중인가
        cmp #$01
        ; A952 BEQ teacher_speed_tbl
        beq teacher_speed_tbl
        ; A954 LDB #$01 ; 그 밖에는 속도표 1번
        ldx #$01
        stx z:rB
teacher_speed_tbl:
        ; A956 LDY #level_tbl_room0 ; 방 0의 속도표
        ldx #<(level_tbl_room0)
        stx z:rY
        ldx #>(level_tbl_room0)
        stx z:rY+1

; ---- set_actor_speed: 객체 X의 속도 번호를 난이도별 표에서 골라 적용한다
; Y = 속도표 묶음, B = 묶음 안의 번호. +$27의 아래 5비트가 속도 번호, 위 3비트는 인물 종류다.
set_actor_speed:
        ; A95A JSR level_param ; 현재 난이도에 맞는 속도 번호
        jsr level_param
        ; A95D LDA <$17,X
        ldy #23
        lda (rX),y
        ; A960 ANDA #$E0 ; 인물 종류는 그대로 둔다
        and #$E0
        ; A962 STA <tmp_50
        sta a:tmp_50
        ; A964 ORB <tmp_50 ; 속도 번호를 합친다
        lda z:rB
        ora a:tmp_50
        sta z:rB
        ; A966 STB <$17,X
        lda z:rB
        ldy #23
        sta (rX),y
        ; A969 JMP set_dir_velocity ; 지금 방향의 속도로 바꾼다
        jmp set_dir_velocity

; ---- update_throw: obj1의 물건 던지기 전체 처리 (방 0과 방 4)
update_throw:
        ; A96C BSR throw_check ; 언제 던질지
        jsr throw_check
        ; A96E BSR throw_run ; 던지는 동작
        jsr throw_run
        ; A970 LDX #sub0_ix ; 던진 물건
        ldx #<(sub0_ix)
        stx z:rX
        ldx #>(sub0_ix)
        stx z:rX+1
        ; A973 LDA <<-$10,X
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
        ; A975 LBNE shot_update ; 날아가는 중이면 물건을 움직인다
        bne shot_update
        ; A979 RTS
        rts
