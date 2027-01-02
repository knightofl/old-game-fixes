; CODE3: 아케이드 코드 77A8 - 78FA 를 옮긴 것(원본: src/main/screen_tasks.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- init_room_objects: 방에 들어갈 때 방 번호에 맞는 배치 루틴을 실행한다
; 난이도 단계가 홀수이면 $31E0, $31E2, $31E4, $31E6에 1을 넣는다: 경과 시간의 시작값과 난이도 항목 보정값이 커진다.
init_room_objects:
        ; 77A8 LDX #stage_timer ; 방 경과 시간과 그 뒤의 보정값들
        ldx #<(stage_timer)
        stx z:rX
        ldx #>(stage_timer)
        stx z:rX+1
        ; 77AB LDA <round_level ; 난이도 단계의
        lda a:round_level
        ; 77AD LSRA  ; 비트 0
        lsr a
        ; 77AE BCC room_init_jump ; 짝수이면 0 그대로
        bcc room_init_jump
        ; 77B0 LDD #$0104 ; 1을 네 군데에
        ldx #$04
        stx z:rB
        lda #$01
odd_level_loop:
        ; 77B3 STA ,X++ ; 한 바이트 걸러 쓴다
        sta (rX)
        inc z:rX
        bne L199_
        inc z:rX+1
L199_:
        inc z:rX
        bne L200_
        inc z:rX+1
L200_:
        ; 77B5 DECB
        dec z:rB
        ; 77B6 BNE odd_level_loop ; 네 번
        bne odd_level_loop
room_init_jump:
        ; 77B8 LDX #room_init_tbl ; 방별 배치 루틴 표
        ldx #<(room_init_tbl)
        stx z:rX
        ldx #>(room_init_tbl)
        stx z:rX+1
        ; 77BB LDA <stage ; 방 번호로 고른다
        lda a:stage
        ; 77BD LSLA
        asl a
        ; 77BE JMP [A,X] ; 그 루틴으로
        tax
        jmp (T_77BE,x)

; ---- room0_init: 교실 배치. 선생님으로 보이는 추격자(obj1), 앉은 학생 9명(obj2-obj10), 객체 16을 놓는다
room0_init:
        ; 77C0 LDU #room0_level ; 쉬운 난이도의 시작 단계 표
        ldx #<(room0_level)
        stx z:rU
        ldx #>(room0_level)
        stx z:rU+1
        ; 77C3 LDA IO_DSW2 ; 난이도 스위치를 직접 읽는다
        lda a:io_dsw2
        ; 77C6 COMA  ; ON이 1이 되게 뒤집는다
        eor #$FF
        ; 77C7 ANDA #$40 ; 난이도 스위치의 위쪽 비트
        and #$40
        ; 77C9 BEQ room0_set_level
        beq room0_set_level
        ; 77CB LDU #room0_level_hard ; 켜져 있으면 어려운 표
        ldx #<(room0_level_hard)
        stx z:rU
        ldx #>(room0_level_hard)
        stx z:rU+1
room0_set_level:
        ; 77CE LDA <loops_done ; 바퀴 수가 늘수록 어려워진다
        lda a:loops_done
        ; 77D0 CMPA #$06 ; 표는 6항목이므로
        cmp #$06
        ; 77D2 BCS room0_level_go
        bcc room0_level_go
        ; 77D4 LDA #$05 ; 그 뒤로는 마지막 값을 쓴다
        lda #$05
room0_level_go:
        ; 77D6 LDB A,U ; 이번 방의 시작 난이도
        tay
        lda (rU),y
        sta z:rB
        ; 77D8 STB <chase_level ; 다른 방은 round_level을 그대로 쓴다
        ldx z:rB
        stx a:chase_level
        ; 77DA TST <retry_flag ; 이 방을 다시 시작하는 것인가?
        ldx a:retry_flag
        ; 77DC BNE room0_students ; 그렇다면 추격자는 새로 놓지 않는다
        bne room0_students
        ; 77DE CLR <chase_delay ; ?추격자 관련 시간값을 0으로
        stz a:chase_delay
        ; 77E0 LDX #obj1_on ; 추격자
        ldx #<(obj1_on)
        stx z:rX
        ldx #>(obj1_on)
        stx z:rX+1
        ; 77E3 LDB #$01 ; 항목 1 = 평소 속도
        ldx #$01
        stx z:rB
        ; 77E5 LDY #level_tbl_room0 ; 교실의 난이도별 값 표
        ldx #<(level_tbl_room0)
        stx z:rY
        ldx #>(level_tbl_room0)
        stx z:rY+1
        ; 77E9 JSR level_param ; 난이도에 맞는 속도 번호
        jsr far_s_level_param
        ; 77EC ORB #$20 ; 비트 5-7 = 캐릭터 종류 1
        lda z:rB
        ora #$20
        sta z:rB
        ; 77EE STB <$27,X ; +$27에 종류와 속도를 함께 둔다
        lda z:rB
        ldy #39
        sta (rX),y
        ; 77F1 LDU #room0_chaser1 ; 추격자의 초기값
        ldx #<(room0_chaser1)
        stx z:rU
        ldx #>(room0_chaser1)
        stx z:rU+1
        ; 77F4 BSR load_object ; 두 스프라이트까지 채운다
        jsr load_object
room0_students:
        ; 77F6 BSR load_class_students ; 학생 9명
        jsr load_class_students
        ; 77F8 JSR init_student_params ; 학생이 가진 하트 등을 정한다
        jsr init_student_params
        ; 77FB LDU #room0_prop16 ; 객체 16의 초기값
        ldx #<(room0_prop16)
        stx z:rU
        ldx #>(room0_prop16)
        stx z:rU+1
        ; 77FE LDX #obj16_on ; 앉은 자리 근처의 가구로 보임
        ldx #<(obj16_on)
        stx z:rX
        ldx #>(obj16_on)
        stx z:rX+1
        ; 7801 JSR load_object ; 두 스프라이트까지 채운다
        jsr load_object
        ; 7804 LDD #$441A ; 주인공이 처음 앉는 자리의 좌표 (X $44, Y $1A)
        ldx #$1A
        stx z:rB
        lda #$44
        ; 7807 STD end_step ; 학생의 +$20/+$21과 같은 뜻으로 쓴다
        sta a:end_step
        ldx z:rB
        stx a:end_step+1
        ; 780A LDU #room0_throw_delay ; 쉬운 난이도의 첫 던지기 대기 시간
        ldx #<(room0_throw_delay)
        stx z:rU
        ldx #>(room0_throw_delay)
        stx z:rU+1
        ; 780D LDA IO_DSW2 ; 난이도 스위치
        lda a:io_dsw2
        ; 7810 COMA
        eor #$FF
        ; 7811 ANDA #$40 ; 위쪽 비트
        and #$40
        ; 7813 BEQ room0_throw_time
        beq room0_throw_time
        ; 7815 LDU #room0_throw_delay_hard ; 켜져 있으면 짧은 표
        ldx #<(room0_throw_delay_hard)
        stx z:rU
        ldx #>(room0_throw_delay_hard)
        stx z:rU+1
room0_throw_time:
        ; 7818 LDA <loops_done ; 바퀴 수로 고른다
        lda a:loops_done
        ; 781A CMPA #$03 ; 표는 3항목이므로
        cmp #$03
        ; 781C BCS room0_throw_go
        bcc room0_throw_go
        ; 781E LDA #$02 ; 그 뒤로는 마지막 값
        lda #$02
room0_throw_go:
        ; 7820 LDB A,U ; 16프레임 단위
        tay
        lda (rU),y
        sta z:rB
        ; 7822 STB enemy_throw_timer ; 선생님이 처음 던지기까지의 시간
        ldx z:rB
        stx a:enemy_throw_timer
        ; 7825 RTS
        rts

; ---- load_object: U의 22바이트로 객체 X를 채운다. +0부터 18바이트, 이어서 두 번째 스프라이트의 위치와 타일
load_object:
        ; 7826 LDA #$12 ; 앞의 18바이트는
        lda #$12
load_obj_byte:
        ; 7828 LDB ,U+ ; 그대로 복사
        tax
        lda (rU)
        sta z:rB
        sax
        inc z:rU
        bne L201_
        inc z:rU+1
L201_:
        ; 782A STB ,X+
        tax
        lda z:rB
        sta (rX)
        sax
        inc z:rX
        bne L202_
        inc z:rX+1
L202_:
        ; 782C DECA
        dec a
        ; 782D BNE load_obj_byte
        bne load_obj_byte
        ; 782F LEAX <$16,X ; 두 번째 스프라이트(+$28)로
        tay
        clc
        lda z:rX
        adc #22
        sta z:rX
        bcc L203_
        inc z:rX+1
L203_:
        tya
        ; 7832 INC ,X ; 사용 중으로
        lda (rX)
        inc a
        sta (rX)

; ---- load_sprite: U의 (X, Y, 타일, 속성) 4바이트를 스프라이트 X에 넣는다
load_sprite:
        ; 7834 LDD ,U++ ; 위치
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L204_
        inc z:rU+1
L204_:
        inc z:rU
        bne L205_
        inc z:rU+1
L205_:
        ; 7836 STA <<4,X ; X
        ldy #4
        sta (rX),y
        ; 7838 STB <<6,X ; Y
        lda z:rB
        ldy #6
        sta (rX),y
        ; 783A LDD ,U ; 타일과 속성
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; 783C STD <<8,X
        ldy #8
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; 783E RTS
        rts

; ---- load_class_students: 교실의 학생 9명을 놓는다
load_class_students:
        ; 783F LDY #seat_pos ; 학생 9명의 자리 좌표
        ldx #<(seat_pos)
        stx z:rY
        ldx #>(seat_pos)
        stx z:rY+1
        ; 7843 LDU #room0_seat_objs ; 학생 9명의 초기값, 28바이트씩
        ldx #<(room0_seat_objs)
        stx z:rU
        ldx #>(room0_seat_objs)
        stx z:rU+1
        ; 7846 LDX #obj2_on ; 첫 학생
        ldx #<(obj2_on)
        stx z:rX
        ldx #>(obj2_on)
        stx z:rX+1

; ---- load_nine_objects: X부터 객체 9개를 채운다 (Y = 자리 좌표 표, U = 28바이트 초기값)
load_nine_objects:
        ; 7849 LDA #$09 ; 아홉 명
        lda #$09
        ; 784B STA <tmp_51
        sta a:tmp_51
load_nine_loop:
        ; 784D BSR load_seated_object ; 한 명
        jsr load_seated_object
        ; 784F LEAX <$10,X ; 다음 객체로 (두 번째 스프라이트 +$28에서 $10 뒤)
        tay
        clc
        lda z:rX
        adc #16
        sta z:rX
        bcc L206_
        inc z:rX+1
L206_:
        tya
        ; 7852 DEC <tmp_51
        dec a:tmp_51
        ; 7854 BNE load_nine_loop
        bne load_nine_loop
        ; 7856 RTS
        rts

; ---- load_seated_object: 객체 하나를 초기값 28바이트와 자리 좌표로 채운다. X는 두 번째 스프라이트에서 끝난다
load_seated_object:
        ; 7857 LDD ,Y++ ; 자리 좌표 (X, Y)
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        inc z:rY
        bne L207_
        inc z:rY+1
L207_:
        inc z:rY
        bne L208_
        inc z:rY+1
L208_:
        ; 7859 DECB  ; 저장할 때는 Y를 1 줄인다
        dec z:rB
        ; 785A STD <$20,X ; +$20/+$21에 자리 좌표
        ldy #32
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; 785D LDA #$0C ; 앞의 24바이트
        lda #$0C
        ; 785F STA <tmp_50
        sta a:tmp_50
load_seat_copy:
        ; 7861 LDD ,U++ ; 그대로 복사
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L209_
        inc z:rU+1
L209_:
        inc z:rU
        bne L210_
        inc z:rU+1
L210_:
        ; 7863 STD ,X++
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
        inc z:rX
        bne L211_
        inc z:rX+1
L211_:
        inc z:rX
        bne L212_
        inc z:rX+1
L212_:
        ; 7865 DEC <tmp_50
        dec a:tmp_50
        ; 7867 BNE load_seat_copy
        bne load_seat_copy
        ; 7869 LEAX <$10,X ; 두 번째 스프라이트(+$28)
        tay
        clc
        lda z:rX
        adc #16
        sta z:rX
        bcc L213_
        inc z:rX+1
L213_:
        tya
        ; 786C LDA #$01 ; 사용 중
        lda #$01
        ; 786E STA ,X
        sta (rX)
        ; 7870 LDD ,U++ ; 위치
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L214_
        inc z:rU+1
L214_:
        inc z:rU
        bne L215_
        inc z:rU+1
L215_:
        ; 7872 STA <<4,X ; X
        ldy #4
        sta (rX),y
        ; 7874 STB <<6,X ; Y
        lda z:rB
        ldy #6
        sta (rX),y
        ; 7876 LDD ,U++ ; 타일과 속성
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L216_
        inc z:rU+1
L216_:
        inc z:rU
        bne L217_
        inc z:rU+1
L217_:
        ; 7878 STD <<8,X
        ldy #8
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; 787A RTS
        rts

; ---- room1_init: 복도 1 배치. 객체 16과 추격자 obj13을 놓는다
room1_init:
        ; 787B LDU #room1_prop16 ; 객체 16의 복도 1용 초기값
        ldx #<(room1_prop16)
        stx z:rU
        ldx #>(room1_prop16)
        stx z:rU+1
        ; 787E LDX #obj16_on ; 객체 16
        ldx #<(obj16_on)
        stx z:rX
        ldx #>(obj16_on)
        stx z:rX+1
        ; 7881 JSR load_object
        jsr load_object
        ; 7884 LDX #obj13_ix ; 추격자
        ldx #<(obj13_ix)
        stx z:rX
        ldx #>(obj13_ix)
        stx z:rX+1
        ; 7887 INC <<-$10,X ; 아래쪽 스프라이트 사용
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
        inc a
        sta (rP)
        ; 7889 INC <$18,X ; 위쪽 스프라이트 사용
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; 788C LDA <entry_y ; 주인공이 들어온 높이를 기준으로
        lda a:entry_y
        ; 788E SUBA #$0C ; 12픽셀 아래에 세운다
        sec
        sbc #$0C
        ; 7890 STA <<-$0A,X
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
        ; 7892 ADDA #$10 ; 위쪽 스프라이트는 16픽셀 위
        clc
        adc #$10
        ; 7894 STA <$1E,X
        ldy #30
        sta (rX),y

; ---- hall_chaser_init: 복도 추격자의 속도, 시작 X, 걷는 방향을 정한다 (X = obj13_ix)
hall_chaser_init:
        ; 7897 LDB #$01 ; 항목 1 = 평소 속도
        ldx #$01
        stx z:rB
        ; 7899 LDY #level_tbl_corridor ; 복도의 난이도별 값 표
        ldx #<(level_tbl_corridor)
        stx z:rY
        ldx #>(level_tbl_corridor)
        stx z:rY+1
        ; 789D JSR level_param ; 난이도에 맞는 속도 번호
        jsr far_s_level_param
        ; 78A0 ORB #$60 ; 비트 5-7 = 캐릭터 종류 3
        lda z:rB
        ora #$60
        sta z:rB
        ; 78A2 STB <$17,X ; +$27에 종류와 속도
        lda z:rB
        ldy #23
        sta (rX),y
        ; 78A5 LDU #stairs_chaser_start ; 높이별 (시작 X, 방향) 표
        ldx #<(stairs_chaser_start)
        stx z:rU
        ldx #>(stairs_chaser_start)
        stx z:rU+1
        ; 78A8 CLRA  ; A와 캐리를 비운다
        cla
        clc
        ; 78A9 LDB <entry_y ; 들어온 높이의
        ldx a:entry_y
        stx z:rB
        ; 78AB ROLB  ; 맨 위 두 비트를
        rol z:rB
        ; 78AC ROLA
        rol a
        ; 78AD ROLB  ; A로 옮긴다 (0-3)
        rol z:rB
        ; 78AE ROLA
        rol a
        ; 78AF LSLA  ; 표 항목은 2바이트. entry_y는 최대 $B4($6921, $C3B8)라 값은 0-2뿐이다
        asl a
        ; 78B0 LDD A,U ; 시작 X와 방향
        tay
        lda (rU),y
        tax
        iny
        lda (rU),y
        sta z:rB
        txa
        ; 78B2 STA <<-$0C,X ; 두 스프라이트의 X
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
        ; 78B4 STA <<$0B,X ; ?시작 X를 +$1B에도 남긴다
        ldy #11
        sta (rX),y
        ; 78B6 STA <$1C,X
        ldy #28
        sta (rX),y
        ; 78B9 STB <<7,X ; 방향
        lda z:rB
        ldy #7
        sta (rX),y
        ; 78BB STB <<8,X ; 같은 방향을 한 번 더
        lda z:rB
        ldy #8
        sta (rX),y
        ; 78BD LDU #anim_actor3 ; 이 캐릭터의 걷기 애니메이션 표
        ldx #<(anim_actor3)
        stx z:rU
        ldx #>(anim_actor3)
        stx z:rU+1
        ; 78C0 BITB #$01 ; 비트 0: 왼쪽인가?
        lda z:rB
        and #$01
        ; 78C2 BEQ hall_walk_right
        beq hall_walk_right
        ; 78C4 LDB #$02 ; 왼쪽 걷기는 표의 2번
        ldx #$02
        stx z:rB
        ; 78C6 BRA hall_walk_go ; 바로 시작
        bra hall_walk_go
hall_walk_right:
        ; 78C8 CLRB  ; 오른쪽 걷기는 0번
        stz z:rB
hall_walk_go:
        ; 78C9 JSR anim_set
        jsr far_s_anim_set
        ; 78CC LDA <entry_zone ; 들어온 문이 있는 층의 구간 번호
        lda a:entry_zone
        ; 78CE STA <<-$0E,X ; 추격자도 같은 층에서 시작한다
        tax
        clc
        lda z:rX
        adc #<(-14)
        sta z:rP
        lda z:rX+1
        adc #>(-14)
        sta z:rP+1
        txa
        sta (rP)
        ; 78D0 RTS
        rts

; ---- room2_init: 댄스 교실 배치. 객체 9개(obj3-obj11)와 추격자 obj13을 놓는다
; Y에는 $677C에서 넣은 방 불러오기 단계 표의 주소가 남아 있어, 자리 좌표(+$20, +$21)에 엉뚱한 값이 들어간다(이 방에서 쓰는지는 미확인).
room2_init:
        ; 78D1 LDU #room2_objs ; 댄스 교실의 초기값 28바이트 x 9
        ldx #<(room2_objs)
        stx z:rU
        ldx #>(room2_objs)
        stx z:rU+1
        ; 78D4 LDX #obj3_on ; obj3부터
        ldx #<(obj3_on)
        stx z:rX
        ldx #>(obj3_on)
        stx z:rX+1
        ; 78D7 JSR load_nine_objects ; Y를 정하지 않고 부른다
        jsr load_nine_objects
        ; 78DA LDX #obj13_on ; 추격자
        ldx #<(obj13_on)
        stx z:rX
        ldx #>(obj13_on)
        stx z:rX+1
        ; 78DD LDB #$01 ; 항목 1 = 평소 속도
        ldx #$01
        stx z:rB
        ; 78DF LDY #level_tbl_room2 ; 댄스 교실의 난이도별 값 표
        ldx #<(level_tbl_room2)
        stx z:rY
        ldx #>(level_tbl_room2)
        stx z:rY+1
        ; 78E3 JSR level_param ; 난이도에 맞는 속도 번호
        jsr far_s_level_param
        ; 78E6 ORB #$80 ; 비트 5-7 = 캐릭터 종류 4
        lda z:rB
        ora #$80
        sta z:rB
room2_chaser:
        ; 78E8 STB <$27,X ; +$27에 종류와 속도
        lda z:rB
        ldy #39
        sta (rX),y
        ; 78EB LDU #room2_chaser13 ; 추격자의 초기값
        ldx #<(room2_chaser13)
        stx z:rU
        ldx #>(room2_chaser13)
        stx z:rU+1
        ; 78EE JSR load_object ; 두 스프라이트까지 채운다
        jsr load_object
        ; 78F1 TST <retry_flag ; 이 방을 다시 시작하는 것이 아니면
        ldx a:retry_flag
        ; 78F3 BNE room2_done
        bne room2_done
        ; 78F5 LDA #$03 ; 3 = 위쪽을 보는 방향
        lda #$03
        ; 78F7 STA obj13_dir
        sta a:obj13_dir
room2_done:
        ; 78FA RTS
        rts
