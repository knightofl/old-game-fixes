; CODE2: 아케이드 코드 6C74 - 6FE7 를 옮긴 것(원본: src/main/player_opening.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- clear_player_states: 두 플레이어의 상태 블록을 점수만 남기고 0으로 지운다
; 블록은 $2970(현재)과 $2AC0(다른 쪽)에서 $38바이트이고, 점수는 +$0C의 4바이트다.
clear_player_states:
        ; 6C74 LDA #$06 ; 점수 앞의 6워드($2970-$297B)
        lda #$06
        ; 6C76 LDX #player_state ; 현재 플레이어 블록
        ldx #<(player_state)
        stx z:rX
        ldx #>(player_state)
        stx z:rX+1
        ; 6C79 LDY #other_player ; 다른 플레이어 블록
        ldx #<(other_player)
        stx z:rY
        ldx #>(other_player)
        stx z:rY+1
        ; 6C7D BSR clear_words_xy
        jsr clear_words_xy
        ; 6C7F LDA #$14 ; 점수 뒤의 20워드($2980-$29A7)
        lda #$14
        ; 6C81 LDX #score_end ; 점수 4바이트를 건너뛴 자리
        ldx #<(score_end)
        stx z:rX
        ldx #>(score_end)
        stx z:rX+1
        ; 6C84 LDY #other_rest ; 다른 쪽도 같은 자리
        ldx #<(other_rest)
        stx z:rY
        ldx #>(other_rest)
        stx z:rY+1

; ---- clear_words_xy: X와 Y가 가리키는 두 곳을 A워드씩 0으로 채운다
clear_words_xy:
        ; 6C88 LDU #$0000 ; 채울 값 0
        stz z:rU
        stz z:rU+1
        ; 6C8B STU ,X++ ; 현재 플레이어 쪽
        tax
        lda z:rU+1
        sta (rX)
        lda z:rU
        ldy #1
        sta (rX),y
        txa
        inc z:rX
        bne L109_
        inc z:rX+1
L109_:
        inc z:rX
        bne L110_
        inc z:rX+1
L110_:
        ; 6C8D STU ,Y++ ; 다른 플레이어 쪽
        tax
        lda z:rU+1
        sta (rY)
        lda z:rU
        ldy #1
        sta (rY),y
        txa
        inc z:rY
        bne L111_
        inc z:rY+1
L111_:
        inc z:rY
        bne L112_
        inc z:rY+1
L112_:
        ; 6C8F DECA
        dec a
        ; 6C90 BNE clear_words_xy ; 남은 워드가 있으면 되풀이
        bne clear_words_xy
        ; 6C92 RTS
        rts

; ---- open_clear: 오프닝 장면 0단계. 객체를 없애고 화면 지우기를 요청한다
; 오프닝은 attract_state 2에서 game_state를 색인으로 $D170 표의 11단계를 차례로 실행한다(매 프레임 한 번).
; 내용: 주인공이 걸어와 의자의 학생을 밀어내고 앉았다가, 오른쪽으로 가서 하트로 보이는 것(타일 $9F)을 얻는다.
open_clear:
        ; 6D0C TST <task_busy ; 앞의 화면 지우기가 끝날 때까지 기다린다
        ldx a:task_busy
        ; 6D0E BNE open_clear_done
        bne open_clear_done
        ; 6D10 JSR clear_objects ; 모든 객체를 없앤다
        jsr clear_objects
        ; 6D13 INC <task_busy ; 지우기 작업이 진행 중임을 표시
        inc a:task_busy
        ; 6D15 LDD #$00C0 ; 작업 0: 색 $C0으로 화면 지우기
        ldx #$C0
        stx z:rB
        lda #$00
        ; 6D18 JSR post_task
        jsr post_task
        ; 6D1B INC <game_state ; 다음 단계로
        inc a:game_state
open_clear_done:
        ; 6D1D RTS
        rts

; ---- open_setup: 오프닝 1단계. 글자를 요청하고 등장하는 객체를 늘어놓는다
open_setup:
        ; 6D1E TST <task_busy ; 화면이 다 지워졌나?
        ldx a:task_busy
        ; 6D20 LBNE open_setup_done
        beq *+5
        jmp open_setup_done
        ; 6D24 CLRA
        cla
        ; 6D25 STA IO_PALBANK ; 팔레트 뱅크 0
        jsr set_palbank
        ; 6D28 JSR draw_attract_pics ; 장면에 쓸 배경 그림
        jsr draw_attract_pics
        ; 6D2B LDX #story_tasks ; 색, 메시지 7과 $0A(저작권), 크레딧 표시 작업
        ldx #<(story_tasks)
        stx z:rX
        ldx #>(story_tasks)
        stx z:rX+1
        ; 6D2E JSR post_task_list
        jsr post_task_list
        ; 6D31 LDX #obj0_ix ; 주인공 (X는 객체 시작 + $10)
        ldx #<(obj0_ix)
        stx z:rX
        ldx #>(obj0_ix)
        stx z:rX+1
        ; 6D34 INC <<-$10,X ; 아래쪽 스프라이트 사용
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
        ; 6D36 INC <$18,X ; 위쪽 스프라이트 사용
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; 6D39 LDD #$2048 ; 왼쪽 끝 X = $20, 바닥 Y = $48
        ldx #$48
        stx z:rB
        lda #$20
        ; 6D3C STA <<-$0C,X ; 두 스프라이트의 X는 같다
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
        ; 6D3E STA <$1C,X
        ldy #28
        sta (rX),y
        ; 6D41 STB <<-$0A,X ; 아래쪽 Y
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
        ; 6D43 ADDB #$10 ; 위쪽 스프라이트는 16픽셀 위
        lda z:rB
        clc
        adc #$10
        sta z:rB
        ; 6D45 STB <$1E,X
        lda z:rB
        ldy #30
        sta (rX),y
        ; 6D48 LDU #anim_player ; 주인공 걷기 애니메이션 표
        ldx #<(anim_player)
        stx z:rU
        ldx #>(anim_player)
        stx z:rU+1
        ; 6D4B LDB #$00 ; 0번 = 오른쪽으로 걷기
        stz z:rB
        ; 6D4D STB <<-3,X ; 방향도 오른쪽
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
        ; 6D4F JSR anim_set
        jsr far_s_anim_set
        ; 6D52 LDX #obj2_on ; 객체 2 = 의자에 앉은 학생
        ldx #<(obj2_on)
        stx z:rX
        ldx #>(obj2_on)
        stx z:rX+1
        ; 6D55 LDU #room0_seat_objs ; 교실 학생 표의 첫 항목을 그대로 가져다 쓴다
        ldx #<(room0_seat_objs)
        stx z:rU
        ldx #>(room0_seat_objs)
        stx z:rU+1
        ; 6D58 LDA #$0C ; 12워드 = 객체 앞부분 24바이트
        lda #$0C
        ; 6D5A STA <tmp_50 ; 반복 횟수
        sta a:tmp_50
open_copy_student:
        ; 6D5C LDD ,U++ ; 학생의 상태와 그림을 복사
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L115_
        inc z:rU+1
L115_:
        inc z:rU
        bne L116_
        inc z:rU+1
L116_:
        ; 6D5E STD ,X++
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
        inc z:rX
        bne L117_
        inc z:rX+1
L117_:
        inc z:rX
        bne L118_
        inc z:rX+1
L118_:
        ; 6D60 DEC <tmp_50
        dec a:tmp_50
        ; 6D62 BNE open_copy_student ; 24바이트를 모두 옮길 때까지
        bne open_copy_student
        ; 6D64 LDX #obj2_on ; 다시 학생 객체의 처음
        ldx #<(obj2_on)
        stx z:rX
        ldx #>(obj2_on)
        stx z:rX+1
        ; 6D67 INC ,X ; +0을 하나 올려 0이 아니게 한다
        lda (rX)
        inc a
        sta (rX)
        ; 6D69 LDD #$5843 ; 장면용 위치 (X $58, Y $43)
        ldx #$43
        stx z:rB
        lda #$58
        ; 6D6C STA <<4,X ; 표의 교실 좌표 대신 쓴다
        ldy #4
        sta (rX),y
        ; 6D6E STB <<6,X
        lda z:rB
        ldy #6
        sta (rX),y
        ; 6D70 LDX #obj2_on2 ; 학생의 위쪽 스프라이트
        ldx #<(obj2_on2)
        stx z:rX
        ldx #>(obj2_on2)
        stx z:rX+1
        ; 6D73 LEAU <<2,U ; 표의 교실 좌표 2바이트는 건너뛴다
        inc z:rU
        bne L119_
        inc z:rU+1
L119_:
        inc z:rU
        bne L120_
        inc z:rU+1
L120_:
        ; 6D75 LDD ,U++ ; 타일과 속성만 사용
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L121_
        inc z:rU+1
L121_:
        inc z:rU
        bne L122_
        inc z:rU+1
L122_:
        ; 6D77 STD <<8,X
        ldy #8
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; 6D79 INC ,X ; 위쪽 스프라이트 사용
        lda (rX)
        inc a
        sta (rX)
        ; 6D7B LDD #$5853 ; 아래쪽보다 16픽셀 위
        ldx #$53
        stx z:rB
        lda #$58
        ; 6D7E STA <<4,X
        ldy #4
        sta (rX),y
        ; 6D80 STB <<6,X
        lda z:rB
        ldy #6
        sta (rX),y
        ; 6D82 LDX #obj16_on ; 객체 16 = 하트로 보이는 것
        ldx #<(obj16_on)
        stx z:rX
        ldx #>(obj16_on)
        stx z:rX+1
        ; 6D85 INC ,X
        lda (rX)
        inc a
        sta (rX)
        ; 6D87 LDD #$9F30 ; 타일 $9F, 속성 $30
        ldx #$30
        stx z:rB
        lda #$9F
        ; 6D8A STD <<8,X
        ldy #8
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; 6D8C LDD #$5838 ; 학생 의자 아래쪽 (X $58, Y $38)
        ldx #$38
        stx z:rB
        lda #$58
        ; 6D8F STA <<4,X
        ldy #4
        sta (rX),y
        ; 6D91 STB <<6,X
        lda z:rB
        ldy #6
        sta (rX),y
        ; 6D93 LDX #obj11_on ; 객체 11 = 오른쪽에 놓인 물건 (가로 32픽셀, 용도 미확인)
        ldx #<(obj11_on)
        stx z:rX
        ldx #>(obj11_on)
        stx z:rX+1
        ; 6D96 INC ,X
        lda (rX)
        inc a
        sta (rX)
        ; 6D98 LDD #$F430 ; 타일 $F4, 속성 $30
        ldx #$30
        stx z:rB
        lda #$F4
        ; 6D9B STD <<8,X
        ldy #8
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; 6D9D LDD #$A058 ; 왼쪽 반의 위치 (X $A0, Y $58)
        ldx #$58
        stx z:rB
        lda #$A0
        ; 6DA0 STA <<4,X
        ldy #4
        sta (rX),y
        ; 6DA2 STB <<6,X
        lda z:rB
        ldy #6
        sta (rX),y
        ; 6DA4 LDX #obj11_on2 ; 오른쪽 반
        ldx #<(obj11_on2)
        stx z:rX
        ldx #>(obj11_on2)
        stx z:rX+1
        ; 6DA7 INC ,X
        lda (rX)
        inc a
        sta (rX)
        ; 6DA9 LDD #$F430 ; 같은 타일을 쓰되
        ldx #$30
        stx z:rB
        lda #$F4
        ; 6DAC STD <<8,X
        ldy #8
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; 6DAE LDD #$B058 ; 16픽셀 오른쪽에 놓는다
        ldx #$58
        stx z:rB
        lda #$B0
        ; 6DB1 STA <<4,X
        ldy #4
        sta (rX),y
        ; 6DB3 STB <<6,X
        lda z:rB
        ldy #6
        sta (rX),y
        ; 6DB5 LDX #obj14_on ; 객체 14 = 학생이 비운 의자로 보임. 아직 보이지 않는다
        ldx #<(obj14_on)
        stx z:rX
        ldx #>(obj14_on)
        stx z:rX+1
        ; 6DB8 LDD #$8A70 ; 타일 $8A, 속성 $70
        ldx #$70
        stx z:rB
        lda #$8A
        ; 6DBB STD <<8,X
        ldy #8
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; 6DBD LDD #$5843 ; 학생과 같은 자리
        ldx #$43
        stx z:rB
        lda #$58
        ; 6DC0 STA <<4,X
        ldy #4
        sta (rX),y
        ; 6DC2 STB <<6,X
        lda z:rB
        ldy #6
        sta (rX),y
        ; 6DC4 LDA #$50 ; ?대기 시간을 정하지만 $6FB2에서 다시 정하기 전에는 쓰이지 않는다
        lda #$50
        ; 6DC6 STA <wait_timer
        sta a:wait_timer
        ; 6DC8 INC <game_state ; 다음 단계로
        inc a:game_state
open_setup_done:
        ; 6DCA RTS
        rts

; ---- open_walk_in: 오프닝 2단계. 주인공이 41프레임 동안 오른쪽으로 걸어 들어온다
open_walk_in:
        ; 6DCB LDX #obj0_ix
        ldx #<(obj0_ix)
        stx z:rX
        ldx #>(obj0_ix)
        stx z:rX+1
        ; 6DCE INC <<-$0C,X ; 한 프레임에 1픽셀씩 오른쪽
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
        inc a
        sta (rP)
        ; 6DD0 INC <$1C,X ; 위쪽 스프라이트도 함께
        ldy #28
        lda (rX),y
        inc a
        sta (rX),y
        ; 6DD3 JSR anim_step ; 걷는 그림을 진행
        jsr far_s_anim_step
        ; 6DD6 LDA open_timer ; 지난 프레임 수
        lda a:open_timer
        ; 6DD9 INC open_timer
        inc a:open_timer
        ; 6DDC CMPA #$28 ; 40프레임이 지났나?
        cmp #$28
        ; 6DDE BCS open_walk_done
        bcc open_walk_done
        ; 6DE0 LDD #$0000 ; 장면 카운터를 모두 0으로
        stz z:rB
        lda #$00
        ; 6DE3 STD open_timer
        sta a:open_timer
        ldx z:rB
        stx a:open_timer+1
        ; 6DE6 STD open_repeat
        sta a:open_repeat
        ldx z:rB
        stx a:open_repeat+1
        ; 6DE9 INC <game_state ; 학생 옆에 닿았으니 밀어내기로
        inc a:game_state
open_walk_done:
        ; 6DEB RTS
        rts

; ---- open_walk_to_chair: 오프닝 4단계. 빈 의자를 보이고 주인공이 X = $58까지 걸어간다
open_walk_to_chair:
        ; 6E84 INC obj14_on ; 0이 아니면 보이므로 매 프레임 올려도 된다
        inc a:obj14_on
        ; 6E87 LDX #obj0_ix
        ldx #<(obj0_ix)
        stx z:rX
        ldx #>(obj0_ix)
        stx z:rX+1
        ; 6E8A LDA <<-$0C,X ; 주인공 X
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
        ; 6E8C CMPA #$58 ; 의자 앞에 닿았나?
        cmp #$58
        ; 6E8E BNE open_chair_walk
        bne open_chair_walk
        ; 6E90 CLR obj2_on ; 쓰러진 학생을 없앤다
        stz a:obj2_on
        ; 6E93 CLR sub0_x ; 숨은 입력 횟수를 0으로
        stz a:sub0_x
        ; 6E96 CLR secret_timer ; 숨은 문장 표시 시간도 0으로
        stz a:secret_timer
        ; 6E99 INC <game_state ; 다음 단계로
        inc a:game_state
        ; 6E9B RTS
        rts
open_chair_walk:
        ; 6E9C INC <<-$0C,X ; 오른쪽으로 1픽셀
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
        inc a
        sta (rP)
        ; 6E9E INC <$1C,X ; 위쪽 스프라이트도
        ldy #28
        lda (rX),y
        inc a
        sta (rX),y
        ; 6EA1 JSR anim_step ; 걷는 그림을 진행
        jsr far_s_anim_step
        ; 6EA4 RTS
        rts

; ---- open_sit: 오프닝 6단계. 주인공이 64프레임 앉아 있다가 일어서서 64프레임 머문다
; 이 129프레임 동안 숨은 입력을 센다: 1P 레버를 위로만, 2P 레버를 아래로만 놓고 START1을 누를 때마다 1.
; 정확히 4번이면 $6F1D가 숨은 문장을 띄우게 한다.
open_sit:
        ; 6EA5 LDX #obj0_ix
        ldx #<(obj0_ix)
        stx z:rX
        ldx #>(obj0_ix)
        stx z:rX+1
        ; 6EA8 LDA open_timer ; 이 단계에서 지난 프레임 수
        lda a:open_timer
        ; 6EAB INC open_timer
        inc a:open_timer
        ; 6EAE TSTA
        tax
        ; 6EAF BNE open_stand_up ; 첫 프레임에만 앉는다
        bne open_stand_up
        ; 6EB1 CLR obj14_on ; 의자 그림을 지우고
        stz a:obj14_on
        ; 6EB4 LDA obj14_x ; 주인공을 의자 자리에 놓는다
        lda a:obj14_x
        ; 6EB7 STA <<-$0C,X ; 가로 위치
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
        ; 6EB9 STA <$1C,X
        ldy #28
        sta (rX),y
        ; 6EBC LDA obj14_y ; 의자의 높이
        lda a:obj14_y
        ; 6EBF STA <<-$0A,X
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
        ; 6EC1 ADDA #$10 ; 위쪽 스프라이트는 16픽셀 위
        clc
        adc #$10
        ; 6EC3 STA <$1E,X
        ldy #30
        sta (rX),y
        ; 6EC6 LDD #$5A52 ; 앉은 모습 (타일 $5A/$52)
        ldx #$52
        stx z:rB
        lda #$5A
        ; 6EC9 STA <<-8,X ; 아래쪽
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
        ; 6ECB STB <$20,X ; 위쪽
        lda z:rB
        ldy #32
        sta (rX),y
        ; 6ECE BRA open_secret_input
        jmp open_secret_input
open_stand_up:
        ; 6ED0 CMPA #$40 ; 64프레임째: 일어선다
        cmp #$40
        ; 6ED2 BNE open_leave_chair
        bne open_leave_chair
        ; 6ED4 INC obj14_on ; 의자를 다시 보인다
        inc a:obj14_on
        ; 6ED7 LDD #$5848 ; 의자 앞에 선 위치
        ldx #$48
        stx z:rB
        lda #$58
        ; 6EDA STA <<-$0C,X ; 가로 위치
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
        ; 6EDC STB <<-$0A,X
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
        ; 6EDE ADDB #$10 ; 위쪽 스프라이트
        lda z:rB
        clc
        adc #$10
        sta z:rB
        ; 6EE0 STB <$1E,X
        lda z:rB
        ldy #30
        sta (rX),y
        ; 6EE3 LDD #$3E36 ; 뒤돌아 선 모습 (타일 $3E/$36, 위쪽을 볼 때의 그림)
        ldx #$36
        stx z:rB
        lda #$3E
        ; 6EE6 STA <<-8,X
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
        ; 6EE8 STB <$20,X ; 위쪽 타일
        lda z:rB
        ldy #32
        sta (rX),y
        ; 6EEB BRA open_secret_input
        bra open_secret_input
open_leave_chair:
        ; 6EED CMPA #$80 ; 128프레임째: 다시 걷기 시작
        cmp #$80
        ; 6EEF BCS open_secret_input
        bcc open_secret_input
        ; 6EF1 CLRB  ; 0 = 오른쪽
        stz z:rB
        ; 6EF2 STB <<-3,X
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
        ; 6EF4 LDU #anim_player ; 주인공 애니메이션 표
        ldx #<(anim_player)
        stx z:rU
        ldx #>(anim_player)
        stx z:rU+1
        ; 6EF7 JSR anim_set
        jsr far_s_anim_set
        ; 6EFA CLRA
        cla
        ; 6EFB CLRB
        stz z:rB
        ; 6EFC STD open_timer ; 장면 카운터 초기화
        sta a:open_timer
        ldx z:rB
        stx a:open_timer+1
        ; 6EFF STD open_repeat
        sta a:open_repeat
        ldx z:rB
        stx a:open_repeat+1
        ; 6F02 INC <game_state ; 다음 단계로
        inc a:game_state
open_secret_input:
        ; 6F04 LDA <in_system_old ; 직전 프레임에는 안 눌렸고
        lda a:in_system_old
        ; 6F06 COMA
        eor #$FF
        ; 6F07 ANDA <in_system ; 지금 새로 눌린 시스템 단추
        and a:in_system
        ; 6F09 CMPA #$08 ; START1 하나만
        cmp #$08
        ; 6F0B BNE open_sit_done
        bne open_sit_done
        ; 6F0D LDA <in_p1 ; 1P 조작 장치
        lda a:in_p1
        ; 6F0F CMPA #$04 ; 위쪽만 눌린 상태
        cmp #$04
        ; 6F11 BNE open_sit_done
        bne open_sit_done
        ; 6F13 LDA <in_p2 ; 2P 조작 장치
        lda a:in_p2
        ; 6F15 CMPA #$08 ; 아래쪽만 눌린 상태
        cmp #$08
        ; 6F17 BNE open_sit_done
        bne open_sit_done
        ; 6F19 INC sub0_x ; 조건이 맞으면 횟수를 하나 올린다
        inc a:sub0_x
open_sit_done:
        ; 6F1C RTS
        rts

; ---- open_shout: 오프닝 8단계. 주인공이 소리를 내는 몸짓을 세 번 한다 (숨은 문장도 여기서 표시)
open_shout:
        ; 6F6C JSR secret_copyright ; secret_timer가 있으면 "THIS SOFTWARE IS AN ORIGINAL PRODUCT OF KONAMI"
        jsr secret_copyright
        ; 6F6F LDX #obj0_ix
        ldx #<(obj0_ix)
        stx z:rX
        ldx #>(obj0_ix)
        stx z:rX+1
        ; 6F72 LDA open_timer ; 한 번의 몸짓 안에서 지난 프레임 수
        lda a:open_timer
        ; 6F75 INC open_timer
        inc a:open_timer
        ; 6F78 CMPA #$10 ; 16프레임째
        cmp #$10
        ; 6F7A BNE open_shout_rest
        bne open_shout_rest
        ; 6F7C JSR snd_headbutt ; 사운드 $1D
        jsr far_s_snd_headbutt
        ; 6F7F LDD #$1A12 ; 몸짓 그림 (타일 $1A/$12)
        ldx #$12
        stx z:rB
        lda #$1A
        ; 6F82 STA <<-8,X ; 아래쪽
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
        ; 6F84 STB <$20,X ; 위쪽
        lda z:rB
        ldy #32
        sta (rX),y
        ; 6F87 LDA #$70 ; 속성 $70
        lda #$70
        ; 6F89 STA <<-7,X
        tax
        clc
        lda z:rX
        adc #<(-7)
        sta z:rP
        lda z:rX+1
        adc #>(-7)
        sta z:rP+1
        txa
        sta (rP)
        ; 6F8B STA <$21,X ; 위쪽도 같은 속성
        ldy #33
        sta (rX),y
        ; 6F8E BRA open_shout_done
        bra open_shout_done
open_shout_rest:
        ; 6F90 CMPA #$20 ; 32프레임째부터
        cmp #$20
        ; 6F92 BCS open_shout_done
        bcc open_shout_done
        ; 6F94 LDD #$3E36 ; 다시 뒤돌아 선 모습
        ldx #$36
        stx z:rB
        lda #$3E
        ; 6F97 STA <<-8,X ; 아래쪽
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
        ; 6F99 STB <$20,X
        lda z:rB
        ldy #32
        sta (rX),y
        ; 6F9C LDA #$30 ; 속성 $30
        lda #$30
        ; 6F9E STA <<-7,X
        tax
        clc
        lda z:rX
        adc #<(-7)
        sta z:rP
        lda z:rX+1
        adc #>(-7)
        sta z:rP+1
        txa
        sta (rP)
        ; 6FA0 STA <$21,X ; 위쪽도 같은 속성
        ldy #33
        sta (rX),y
        ; 6FA3 CLR open_timer ; 다음 몸짓을 위해 처음부터 센다
        stz a:open_timer
        ; 6FA6 LDA open_timer2 ; 되풀이한 횟수
        lda a:open_timer2
        ; 6FA9 INC open_timer2
        inc a:open_timer2
        ; 6FAC CMPA #$02 ; 세 번째였나?
        cmp #$02
        ; 6FAE BNE open_shout_done
        bne open_shout_done
        ; 6FB0 LDA #$10 ; 마지막 단계의 대기 시간 16프레임
        lda #$10
        ; 6FB2 STA <wait_timer
        sta a:wait_timer
        ; 6FB4 INC <game_state ; 다음 단계로
        inc a:game_state
        ; 6FB6 CLRA
        cla
        ; 6FB7 CLRB
        stz z:rB
        ; 6FB8 STD open_timer ; 장면 카운터 초기화
        sta a:open_timer
        ldx z:rB
        stx a:open_timer+1
open_shout_done:
        ; 6FBB RTS
        rts

; ---- open_heart_rise: 오프닝 5단계와 9단계. 객체 16이 한 프레임에 3픽셀씩 떠올라 Y = $70에서 그림이 바뀐다
open_heart_rise:
        ; 6FBC LDX #obj16_on ; 하트로 보이는 객체
        ldx #<(obj16_on)
        stx z:rX
        ldx #>(obj16_on)
        stx z:rX+1
        ; 6FBF LDA <<6,X
        ldy #6
        lda (rX),y
        ; 6FC1 ADDA #$03 ; 위로 3픽셀
        clc
        adc #$03
        ; 6FC3 STA <<6,X
        ldy #6
        sta (rX),y
        ; 6FC5 CMPA #$70 ; 충분히 떠올랐나?
        cmp #$70
        ; 6FC7 BCS open_rise_done
        bcc open_rise_done
        ; 6FC9 LDD #$A470 ; 타일 $A4로 바꾼다
        ldx #$70
        stx z:rB
        lda #$A4
        ; 6FCC STD obj16_tile
        sta a:obj16_tile
        ldx z:rB
        stx a:obj16_tile+1
        ; 6FCF INC <game_state ; 다음 단계로
        inc a:game_state
open_rise_done:
        ; 6FD1 RTS
        rts

; ---- open_finish: 오프닝 10단계. 잠시 멈췄다가 다음 대기 화면(데모)으로 넘긴다
open_finish:
        ; 6FD2 DEC <wait_timer ; 16프레임을 기다린다
        dec a:wait_timer
        ; 6FD4 BNE open_finish_done
        bne open_finish_done
        ; 6FD6 JSR clear_objects ; 모든 객체를 없앤다
        jsr clear_objects
        ; 6FD9 CLRA
        cla
        ; 6FDA CLRB
        stz z:rB
        ; 6FDB STD open_timer ; 장면 카운터 정리
        sta a:open_timer
        ldx z:rB
        stx a:open_timer+1
        ; 6FDE STA open_repeat
        sta a:open_repeat
        ; 6FE1 STA <game_state ; 세부 단계도 처음으로
        sta a:game_state
        ; 6FE3 STA <sub_state
        sta a:sub_state
        ; 6FE5 INC <attract_state ; 다음 대기 화면으로
        inc a:attract_state
open_finish_done:
        ; 6FE7 RTS
        rts
