; CODE3: 아케이드 코드 8874 - 8B06 를 옮긴 것(원본: src/main/play_frame.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 배치된 적 목록의 포인터(3320)를 설정하고, 이어서 스테이지의 적 생성기를 준비한다(아래로 이어짐).
stage_enemy_list_init:
        ; 8874 LDU #spawn_list_table
        ldx #<(spawn_list_table)
        stx z:rU
        ldx #>(spawn_list_table)
        stx z:rU+1
        ; 8877 LDA <stage_type ; 스테이지 유형별 표: stage_variant 마다 워드 하나
        lda z:stage_type
        ; 8879 LSLA
        asl a
        ; 887A LDU A,U
        tay
        lda (rU),y
        sta z:rT
        iny
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
        ; 887C LDA <stage_variant ; 이 스테이지의 목록, 적마다 3바이트, $B7AA 에서 읽는다
        lda z:stage_variant
        ; 887E LSLA
        asl a
        ; 887F LDU A,U
        tay
        lda (rU),y
        sta z:rT
        iny
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
        ; 8881 STU spawn_list_ptr
        ldx z:rU
        stx a:spawn_list_ptr+1
        ldx z:rU+1
        stx a:spawn_list_ptr

; 적 생성기 준비: 크기 $18 인 기록이 X = 33A0 및 X = 3430 에 4개씩. -0C x, -0A y, +4 종류, +5 타이머, -3 방향. $B9CB 부터 사용된다.
generators_init:
        ; 8884 LDX #spawn_points
        ldx #<(spawn_points)
        stx z:rX
        ldx #>(spawn_points)
        stx z:rX+1
        ; 8887 LDU #generators_init_table ; 스테이지 유형별
        ldx #<(generators_init_table)
        stx z:rU
        ldx #>(generators_init_table)
        stx z:rU+1
        ; 888A LDA <stage_type
        lda z:stage_type
        ; 888C LSLA
        asl a
        ; 888D JMP [A,U]
        tax
        jmp (T_888D,x)

; 생성기 없음.
generators_init_none:
        ; 889B RTS
        rts

; 스테이지 유형 0: 생성기 4개짜리 목록 둘.
generators_init_type0:
        ; 889C LDU #generators_type0_table
        ldx #<(generators_type0_table)
        stx z:rU
        ldx #>(generators_type0_table)
        stx z:rU+1
        ; 889F LDA <stage_variant
        lda z:stage_variant
        ; 88A1 LSLA
        asl a
        ; 88A2 LDU A,U ; 이 stage_variant 의 목록들
        tay
        lda (rU),y
        sta z:rT
        iny
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
        ; 88A4 PSHS U
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ; 88A6 LDU ,U ; 첫째 목록, 33A0 의 그룹
        lda (rU)
        sta z:rT
        ldy #1
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
        ; 88A8 LDX #spawn_points
        ldx #<(spawn_points)
        stx z:rX
        ldx #>(spawn_points)
        stx z:rX+1
        ; 88AB LDA #$04 ; 생성기 4개
        lda #$04
        ; 88AD JSR generators_load
        jsr generators_load
        ; 88B0 PULS U
        plx
        stx z:rU+1
        plx
        stx z:rU
        ; 88B2 LDU <<2,U ; 둘째 목록, 3430 의 그룹
        ldy #2
        lda (rU),y
        sta z:rT
        iny
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
        ; 88B4 LDX #spawn_points_right
        ldx #<(spawn_points_right)
        stx z:rX
        ldx #>(spawn_points_right)
        stx z:rX+1
        ; 88B7 LDA #$04
        lda #$04
        ; 88B9 BRA generators_load
        jmp generators_load

; 스테이지 유형 5: 생성기 둘, 양쪽에 하나씩. 입력: X = 첫 기록.
generators_init_type5:
        ; 88EF LDD #$A484 ; x = A4, y = 84
        ldx #$84
        stx z:rB
        lda #$A4
        ; 88F2 STA <<-$0C,X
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
        ; 88F4 STB <<-$0A,X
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
        sta (rP)
        sax
        ; 88F6 STA <<5,X ; 첫 적은 A4 카운트 뒤
        ldy #5
        sta (rX),y
        ; 88F8 CLR <<-3,X ; 방향 b7 = 0
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        cla
        sta (rP)
        clc
        ; 88FA LEAX <$18,X
        php
        tay
        clc
        lda z:rX
        adc #24
        sta z:rX
        bcc L277_
        inc z:rX+1
L277_:
        tya
        plp
        ; 88FD LDD #$3C84 ; x = 3C, y = 84
        ldx #$84
        stx z:rB
        lda #$3C
        ; 8900 STA <<-$0C,X
        php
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
        plp
        ; 8902 STB <<-$0A,X
        php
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
        sta (rP)
        sax
        plp
        ; 8904 STA <<5,X
        ldy #5
        sta (rX),y
        ; 8906 LDA #$80 ; 방향 b7 = 1
        lda #$80
        ; 8908 STA <<-3,X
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
        ; 890A RTS
        rts

; 스테이지 유형 3: 생성기 8개; 이 유형의 둘째 스테이지에서는 y 값이 다르다.
generators_init_type3:
        ; 890B BSR generators_type3_default
        jsr generators_type3_default
        ; 890D LDA <stage_variant
        lda z:stage_variant
        ; 890F BEQ loc_8942 ; 첫째 스테이지: 끝
        bne *+5
        jmp loc_8942
        ; 8911 LDX #spawn_points ; 첫째 그룹
        ldx #<(spawn_points)
        stx z:rX
        ldx #>(spawn_points)
        stx z:rX+1
        ; 8914 BSR generators_type3_set_y
        jsr generators_type3_set_y
        ; 8916 LDX #spawn_points_right ; 둘째 그룹(아래로 이어짐)
        ldx #<(spawn_points_right)
        stx z:rX
        ldx #>(spawn_points_right)
        stx z:rX+1

; X부터 생성기 4개에 새 y 값 50, 68, 90, D0 을 준다.
generators_type3_set_y:
        ; 8919 LDD #$5068 ; 생성기 0 및 1
        ldx #$68
        stx z:rB
        lda #$50
        ; 891C STA <<-$0A,X
        php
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
        plp
        ; 891E STB <<$0E,X ; 다음 기록의 -0A
        lda z:rB
        ldy #14
        sta (rX),y
        ; 8920 LDD #$90D0 ; 생성기 2 및 3
        ldx #$D0
        stx z:rB
        lda #$90
        ; 8923 STA <$26,X
        ldy #38
        sta (rX),y
        ; 8926 STB <$3E,X
        lda z:rB
        ldy #62
        sta (rX),y
        ; 8929 RTS
        rts

; 스테이지 유형 3의 두 그룹을 모두 불러온다.
generators_type3_default:
        ; 892A LDU #generators_type3_a
        ldx #<(generators_type3_a)
        stx z:rU
        ldx #>(generators_type3_a)
        stx z:rU+1
        ; 892D BSR generators_load_4
        jsr generators_load_4
        ; 892F LDX #spawn_points_right ; 둘째 그룹
        ldx #<(spawn_points_right)
        stx z:rX
        ldx #>(spawn_points_right)
        stx z:rX+1
        ; 8932 LDU #generators_type3_b
        ldx #<(generators_type3_b)
        stx z:rU
        ldx #>(generators_type3_b)
        stx z:rU+1

; 목록 U에서 X로 생성기 4개를 복사한다.
generators_load_4:
        ; 8935 LDA #$04
        lda #$04

; 목록 U에서 X의 기록들로 생성기 A개를 복사한다.
generators_load:
        ; 8937 STA <tmp54
        sta z:tmp54
loc_8939:
        ; 8939 BSR generator_load_one
        jsr generator_load_one
        ; 893B LEAX <$18,X ; 다음 기록
        php
        tay
        clc
        lda z:rX
        adc #24
        sta z:rX
        bcc L278_
        inc z:rX+1
L278_:
        tya
        plp
        ; 893E DEC <tmp54
        dec z:tmp54
        ; 8940 BNE loc_8939
        bne loc_8939
loc_8942:
        ; 8942 RTS
        rts

; 생성기 하나를 복사한다: x, y, 타이머, 방향, 종류.
generator_load_one:
        ; 8943 LDD ,U++
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L279_
        inc z:rU+1
L279_:
        inc z:rU
        bne L280_
        inc z:rU+1
L280_:
        ; 8945 STA <<-$0C,X ; x, y
        php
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
        plp
        ; 8947 STB <<-$0A,X
        php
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
        plp
        ; 8949 LDD ,U++ ; 타이머, 방향
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L281_
        inc z:rU+1
L281_:
        inc z:rU
        bne L282_
        inc z:rU+1
L282_:
        ; 894B STA <<5,X
        ldy #5
        sta (rX),y
        ; 894D STB <<-3,X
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
        lda z:rB
        sta (rP)
        plp
        ; 894F LDA ,U+ ; 종류: $BA0F 의 재장전 표를 고른다
        lda (rU)
        inc z:rU
        bne L283_
        inc z:rU+1
L283_:
        ; 8951 STA <<4,X
        ldy #4
        sta (rX),y
        ; 8953 RTS
        rts

; 큐의 다음 소리를 사운드 CPU로 보낸다.
sound_send_next:
        ; 89C1 BSR sound_dequeue
        jsr sound_dequeue
        ; 89C3 BCS loc_89CB ; 큐가 비었다
        bcs loc_89CB
        ; 89C5 STB >IO_SOUNDLATCH
        jsr snd_cmdB
        ; 89C8 STA >IO_SOUND_IRQ ; 무엇을 쓰든 사운드 CPU에 인터럽트가 걸린다
loc_89CB:
        ; 89CB RTS
        rts

; 출력: 캐리 0, B = 소리; 캐리 1 = 큐가 비었음.
sound_dequeue:
        ; 89CC LDX <snd_q_read
        ldx a:snd_q_read+1
        stx z:rX
        ldx a:snd_q_read
        stx z:rX+1
        ; 89CE CMPX <snd_q_write ; 읽기 = 쓰기: 비었음
        ldx z:rX+1
        cpx a:snd_q_write
        bne L286_
        ldx z:rX
        cpx a:snd_q_write+1
L286_:
        ; 89D0 BEQ loc_89E0
        beq loc_89E0
        ; 89D2 LDB ,X+
        lda (rX)
        sta z:rB
        inc z:rX
        bne L287_
        inc z:rX+1
L287_:
        ; 89D4 CMPX #$11EF ; 마지막 바이트는 11EF 에 있다
        ldx z:rX+1
        cpx #$11
        bne L288_
        ldx z:rX
        cpx #$EF
L288_:
        ; 89D7 BLS loc_89DC
        bcc loc_89DC
        beq loc_89DC
        ; 89D9 LDX #snd_queue ; 처음으로 돌아감
        ldx #<(snd_queue)
        stx z:rX
        ldx #>(snd_queue)
        stx z:rX+1
loc_89DC:
        ; 89DC STX <snd_q_read
        ldx z:rX
        stx a:snd_q_read+1
        ldx z:rX+1
        stx a:snd_q_read
        ; 89DE CLRA
        cla
        clc
        ; 89DF RTS
        rts
loc_89E0:
        ; 89E0 COMA  ; 캐리 1
        eor #$FF
        sec
        ; 89E1 RTS
        rts

; 스테이지 유형 5. 프로그램 ROM 검사로 시작한다: 워드 b0:6232 (RAM 검사 안)가 0이면 멈춘다. 따라서 전원 투입 검사를 잘라 내고 0으로 채운 복제판은 첫 통로 스테이지에서 멈춘다. 10 개 세트 모두 같은 주소로 이 검사를 한다; gryzor와 gryzor1에서는 그 자리의 루틴이 옮겨져 워드가 다르지만(4FCE) 역시 0이 아니다.
collide_type5:
        ; 8A6E LDD $6232 ; 팔레트 RAM 검사 중간의 두 바이트, 이 ROM에서는 F220
        ldx a:$6232+1
        stx z:rB
        lda a:$6232
        tax
        ora z:rB
        sax
loc_8A71:
        ; 8A71 BEQ loc_8A71 ; 인터럽트 안에서 무한 반복: 워치독을 갱신하는 곳이 없어 약 0.3초 뒤 기계가 리셋된다
        beq loc_8A71
        ; 8A73 JSR collide_shots_type5 ; 탄 대 적
        jsr collide_shots_type5
        ; 8A76 JSR hit_shots_objects ; 탄 대 1600 부터의 기록
        jsr hit_shots_objects
        ; 8A79 JMP hit_bullets_type5 ; 적의 탄 대 플레이어
        jmp hit_bullets_type5

; 스테이지 유형 5: 플레이어 탄 18 개(+5, +6 = 명중점 x, y) 대 1660 의 처음 적 기록 8개.
collide_shots_type5:
        ; 8A94 LDX #p1_shots
        ldx #<(p1_shots)
        stx z:rX
        ldx #>(p1_shots)
        stx z:rX+1
        ; 8A97 LDA #$12 ; 탄 18 개
        lda #$12
        ; 8A99 STA <tmp54
        sta z:tmp54
loc_8A9B:
        ; 8A9B LDA <<-$10,X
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
        ; 8A9D CMPA #$C0 ; b7과 b6: 활성이며 맞힐 수 있음
        cmp #$C0
        ; 8A9F BCS loc_8AFF
        bcs *+5
        jmp loc_8AFF
        ; 8AA1 LDU #soldiers
        ldx #<(soldiers)
        stx z:rU
        ldx #>(soldiers)
        stx z:rU+1
        ; 8AA4 LDA #$08 ; 적 8개
        lda #$08
        ; 8AA6 STA <tmp55
        sta z:tmp55
loc_8AA8:
        ; 8AA8 LDA <<-$10,U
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
        ; 8AAA CMPA #$C0 ; b7과 b6: 활성이며 맞을 수 있음
        cmp #$C0
        ; 8AAC BCS loc_8AF8
        bcs *+5
        jmp loc_8AF8
        ; 8AAE LDA <<-$0C,U ; 몸의 중간: x + 0F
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
        ; 8AB0 ADDA #$0F
        clc
        adc #$0F
        ; 8AB2 LDB <<-$0A,U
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
        ; 8AB4 ADDB #$14 ; y + 14
        tax
        lda z:rB
        clc
        adc #$14
        sta z:rB
        sax
        ; 8AB6 SUBA <<5,X
        sec
        ldy #5
        sbc (rX),y
        ; 8AB8 ADDA #$04 ; dx가 -4 ~ +5이고
        clc
        adc #$04
        ; 8ABA CMPA #$09
        cmp #$09
        ; 8ABC BHI loc_8AF8
        beq L290_
        bcc *+5
        jmp loc_8AF8
L290_:
        ; 8ABE SUBB <<6,X
        lda z:rB
        sec
        ldy #6
        sbc (rX),y
        sta z:rB
        ; 8AC0 ADDB #$08 ; dy가 -8 ~ +9이면 명중
        lda z:rB
        clc
        adc #$08
        sta z:rB
        ; 8AC2 CMPB #$11
        ldx z:rB
        cpx #$11
        ; 8AC4 BHI loc_8AF8
        beq L291_
        bcc *+5
        jmp loc_8AF8
L291_:
        ; 8AC6 CLRB
        stz z:rB
        ; 8AC7 STB <<-$10,X ; 탄이 소모된다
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
        ; 8AC9 LDA #$FF ; -0E = FF: 단계 -1(죽는 중), -0D = 0
        lda #$FF
        ; 8ACB STD <<-$0E,U
        tax
        clc
        lda z:rU
        adc #<(-14)
        sta z:rP
        lda z:rU+1
        adc #>(-14)
        sta z:rP+1
        txa
        sta (rP)
        lda z:rB
        ldy #1
        sta (rP),y
        ; 8ACD LDA <<-$10,U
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
        ; 8ACF ANDA #$BF ; b6 끔: 다시 맞지 않음
        and #$BF
        ; 8AD1 STA <<-$10,U
        tax
        clc
        lda z:rU
        adc #<(-16)
        sta z:rP
        lda z:rU+1
        adc #>(-16)
        sta z:rP+1
        txa
        sta (rP)
        ; 8AD3 PSHS U
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ; 8AD5 LDB <<-$0F,U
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
        sta z:rB
        ; 8AD7 CMPB #$05 ; 적 유형 5는 아이템을 남긴다
        ldx z:rB
        cpx #$05
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; 8AD9 BNE loc_8AE3
        bne loc_8AE3
        ; 8ADB LDA <frame_count ; 프레임 카운트로 정하는 무작위 종류 1-4
        lda a:frame_count
        ; 8ADD ANDA #$03
        and #$03
        ; 8ADF INCA
        inc a
        ; 8AE0 JSR item_drop_24 ; 적이 있던 자리에 아이템
        jsr item_drop_24
loc_8AE3:
        ; 8AE3 LDB #$1E ; 소리 1E = 적 명중
        ldx #$1E
        stx z:rB
        ; 8AE5 JSR sound_request
        jsr far_s_sound_request
        ; 8AE8 PULS U
        plx
        stx z:rU+1
        plx
        stx z:rU
        ; 8AEA LDD #$0482 ; 명령 4(점수), 값 2, b7 = 플레이어 2
        ldx #$82
        stx z:rB
        lda #$04
        ; 8AED TST <<-$0F,X ; 탄의 -0F = 쏜 플레이어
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
        lda (rP)
        sax
        ; 8AEF BNE loc_8AF3
        bne loc_8AF3
        ; 8AF1 LDB #$02
        ldx #$02
        stx z:rB
loc_8AF3:
        ; 8AF3 JSR cmd_add
        jsr cmd_add
        ; 8AF6 BRA loc_8AFF ; 탄 하나는 적 하나만 맞힌다
        bra loc_8AFF
loc_8AF8:
        ; 8AF8 LEAU <$48,U ; 다음 적, 18 크기 부분 3개
        tay
        clc
        lda z:rU
        adc #72
        sta z:rU
        bcc L292_
        inc z:rU+1
L292_:
        tya
        ; 8AFB DEC <tmp55
        dec z:tmp55
        ; 8AFD BNE loc_8AA8
        beq *+5
        jmp loc_8AA8
loc_8AFF:
        ; 8AFF LEAX <$18,X ; 다음 탄
        tay
        clc
        lda z:rX
        adc #24
        sta z:rX
        bcc L293_
        inc z:rX+1
L293_:
        tya
        ; 8B02 DEC <tmp54
        dec z:tmp54
        ; 8B04 BNE loc_8A9B
        beq *+5
        jmp loc_8A9B
        ; 8B06 RTS
        rts
