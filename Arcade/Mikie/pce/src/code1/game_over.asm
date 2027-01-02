; CODE1: 아케이드 코드 6AA4 - 6C3D 를 옮긴 것(원본: src/main/game_over.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- rank_check: 점수를 순위표와 비교해 들어갈 자리가 있으면 끼워 넣는다
rank_check:
        ; 6AA4 TST <task_busy ; 화면을 다 지울 때까지
        ldx a:task_busy
        ; 6AA6 BNE loc_6B21 ; 아직 지우는 중
        beq *+5
        jmp loc_6B21
        ; 6AA8 LDA #$07 ; 로고용 팔레트
        lda #$07
        ; 6AAA STA IO_PALBANK
        jsr set_palbank
        ; 6AAD LDD #$07A0 ; 이름 입력에서는 읽지 않는 값 (용도 미확인)
        ldx #$A0
        stx z:rB
        lda #$07
        ; 6AB0 STD fall_timer
        sta a:fall_timer
        ldx z:rB
        stx a:fall_timer+1
        ; 6AB3 CLR name_col ; 첫 글자 자리부터
        stz a:name_col
        ; 6AB6 LDA #$08 ; 읽는 곳을 찾지 못함
        lda #$08
        ; 6AB8 STA caught_side
        sta a:caught_side
        ; 6ABB LDA #$05 ; 5 = 1위부터 견준다
        lda #$05
        ; 6ABD STA rank_row
        sta a:rank_row
        ; 6AC0 LDU #rank_score1 ; 1위의 점수
        ldx #<(rank_score1)
        stx z:rU
        ldx #>(rank_score1)
        stx z:rU+1
        ; 6AC3 LDX #score ; 이번 점수
        ldx #<(score)
        stx z:rX
        ldx #>(score)
        stx z:rX+1
loc_6AC6:
        ; 6AC6 LDD ,X ; 상위 4자리 비교
        ldy #1
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; 6AC8 SUBD ,U
        tax
        sec
        lda z:rB
        ldy #1
        sbc (rU),y
        sta z:rB
        txa
        dey
        sbc (rU),y
        tax
        ora z:rB
        sax
        ; 6ACA BCS loc_6AD4 ; 낮으면 다음 순위와
        bcc loc_6AD4
        ; 6ACC BHI loc_6AE3 ; 높으면 여기에 넣는다
        beq L91_
        bcs loc_6AE3
L91_:
        ; 6ACE LDD <<2,X ; 같으면 하위 4자리
        ldy #3
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; 6AD0 SUBD <<2,U
        tax
        sec
        lda z:rB
        ldy #3
        sbc (rU),y
        txa
        dey
        sbc (rU),y
        ; 6AD2 BCC loc_6AE3 ; 같은 점수도 위로 넣는다
        bcs loc_6AE3
loc_6AD4:
        ; 6AD4 LEAU <<9,U ; 다음 순위 (항목은 9바이트)
        tay
        clc
        lda z:rU
        adc #9
        sta z:rU
        bcc L92_
        inc z:rU+1
L92_:
        tya
        ; 6AD6 DEC rank_row ; 순위를 한 칸 내린다
        dec a:rank_row
        ; 6AD9 BNE loc_6AC6 ; 5위까지
        bne loc_6AC6
        ; 6ADB INC <sub_state ; 순위 밖: 5단계(다음 차례)로 건너뛴다
        inc a:sub_state
        ; 6ADD INC <sub_state
        inc a:sub_state
        ; 6ADF INC <sub_state
        inc a:sub_state
        ; 6AE1 BRA loc_6B21
        jmp loc_6B21
loc_6AE3:
        ; 6AE3 LEAU <<-5,U ; 점수에서 5바이트 앞이 항목의 시작
        tay
        sec
        lda z:rU
        sbc #5
        sta z:rU
        bcs L93_
        dec z:rU+1
L93_:
        tya
        ; 6AE5 STU rank_ptr ; 이름 첫 글자의 주소
        ldx z:rU
        stx a:rank_ptr+1
        ldx z:rU+1
        stx a:rank_ptr
        ; 6AE8 CMPU #rank_entry5 ; 5위에 넣으면
        ldx z:rU+1
        cpx #>(rank_entry5)
        bne L94_
        ldx z:rU
        cpx #<(rank_entry5)
L94_:
        ; 6AEC BEQ loc_6AFC ; 밀어 낼 것이 없다
        beq loc_6AFC
        ; 6AEE LDY #rank_entry5 ; 4위 항목의 끝에서 거꾸로
        ldx #<(rank_entry5)
        stx z:rY
        ldx #>(rank_entry5)
        stx z:rY+1
loc_6AF2:
        ; 6AF2 LDA ,-Y ; 한 항목(9바이트)씩 뒤로 민다
        ldx z:rY
        bne L95_
        dec z:rY+1
L95_:
        dec z:rY
        lda (rY)
        ; 6AF4 STA <<9,Y ; 9바이트 뒤로
        ldy #9
        sta (rY),y
        ; 6AF6 CMPY rank_ptr ; 끼워 넣을 자리까지
        ldx z:rY+1
        cpx a:rank_ptr
        bne L96_
        ldx z:rY
        cpx a:rank_ptr+1
L96_:
        ; 6AFA BHI loc_6AF2 ; 아직 밀 것이 남았다
        beq L97_
        bcs loc_6AF2
L97_:
loc_6AFC:
        ; 6AFC LDD #$1111 ; 이름은 "AAA"로 시작 (타일 $11 = 'A')
        ldx #$11
        stx z:rB
        lda #$11
        ; 6AFF STD ,U++
        sta (rU)
        tax
        lda z:rB
        ldy #1
        sta (rU),y
        sax
        inc z:rU
        bne L98_
        inc z:rU+1
L98_:
        inc z:rU
        bne L99_
        inc z:rU+1
L99_:
        ; 6B01 STA ,U+
        sta (rU)
        inc z:rU
        bne L100_
        inc z:rU+1
L100_:
        ; 6B03 CLRA  ; 순위표에는 방 번호가 아니라 마친 바퀴 수를 적는다
        cla
        ; 6B04 LDB <loops_done ; 마친 바퀴 수
        ldx a:loops_done
        stx z:rB
        ; 6B06 STD ,U++ ; 2바이트로 저장
        sta (rU)
        lda z:rB
        ldy #1
        sta (rU),y
        inc z:rU
        bne L101_
        inc z:rU+1
L101_:
        inc z:rU
        bne L102_
        inc z:rU+1
L102_:
        ; 6B08 LDD ,X++ ; 점수 상위
        ldy #1
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        inc z:rX
        bne L103_
        inc z:rX+1
L103_:
        inc z:rX
        bne L104_
        inc z:rX+1
L104_:
        ; 6B0A STD ,U++
        sta (rU)
        lda z:rB
        ldy #1
        sta (rU),y
        inc z:rU
        bne L105_
        inc z:rU+1
L105_:
        inc z:rU
        bne L106_
        inc z:rU+1
L106_:
        ; 6B0C LDD ,X ; 점수 하위
        ldy #1
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; 6B0E STD ,U
        sta (rU)
        lda z:rB
        ldy #1
        sta (rU),y
        ; 6B10 JSR snd_name_entry ; 사운드 $16: 이름 입력 음악
        jsr snd_name_entry
        ; 6B13 INC <sub_state
        inc a:sub_state
        ; 6B15 CLR sec_frames ; 입력 시간을 처음부터
        stz a:sec_frames
        ; 6B18 CLR sec_count
        stz a:sec_count
        ; 6B1B LDD #$0D00 ; 작업 $0D: 순위표 그리기
        stz z:rB
        lda #$0D
        ; 6B1E JMP post_task
        jmp far_s_post_task
loc_6B21:
        ; 6B21 RTS
        rts

; ---- name_entry: 이름 세 글자를 입력받는다. 제한 시간은 34초
; 왼쪽/오른쪽으로 글자를 바꾸고 버튼 1로 정한다. START를 누르면 그만둔다. 글자는 A-Z와 그 뒤 두 기호(타일 $11-$2C).
name_entry:
        ; 6B22 INC sec_frames ; 프레임 계수
        inc a:sec_frames
        ; 6B25 LDA sec_frames ; 이 1초 안에서 지난 프레임
        lda a:sec_frames
        ; 6B28 CMPA #$01 ; 첫 프레임인가
        cmp #$01
        ; 6B2A BNE loc_6B39 ; 첫 프레임이 아니면 그리지 않는다
        bne loc_6B39
        ; 6B2C PSHS B,A ; 아래에서 다시 견줄 A를 지킨다
        ldx z:rB
        phx
        pha
        ; 6B2E JSR place_logo ; 로고 배치
        jsr far_s_place_logo
        ; 6B31 JSR calc_draw_flip ; 화면 방향에 맞춘 뒤집기 값
        jsr far_s_calc_draw_flip
        ; 6B34 JSR build_sprites ; 객체 -> sprite_buf (움직이지 않으므로 매초 한 번만)
        jsr far_s_build_sprites
        ; 6B37 PULS A,B
        pla
        plx
        stx z:rB
loc_6B39:
        ; 6B39 CMPA #$3C ; 60프레임 = 1초
        cmp #$3C
        ; 6B3B BCS loc_6B4F ; 아직 1초가 안 됐다
        bcc loc_6B4F
        ; 6B3D CLR sec_frames ; 다음 1초
        stz a:sec_frames
        ; 6B40 INC sec_count ; 지난 시간
        inc a:sec_count
        ; 6B43 LDA sec_count
        lda a:sec_count
        ; 6B46 CMPA #$22 ; 34초가 지나면 시간 초과
        cmp #$22
        ; 6B48 BCS loc_6B4F ; 아직 시간이 있다
        bcc loc_6B4F
        ; 6B4A LDA #$05 ; 결과를 5초만 보여준다
        lda #$05
        ; 6B4C LBRA name_entry_done
        jmp name_entry_done
loc_6B4F:
        ; 6B4F JSR read_player_input ; 현재 플레이어의 조이스틱
        jsr far_s_read_player_input
        ; 6B52 LDA <in_system_old ; 막 눌린 버튼만
        lda a:in_system_old
        ; 6B54 COMA
        eor #$FF
        ; 6B55 ANDA <in_system
        and a:in_system
        ; 6B57 ANDA #$18 ; START1, START2
        and #$18
        ; 6B59 LBNE name_entry_quit ; 누르면 바로 끝낸다
        beq *+5
        jmp name_entry_quit
        ; 6B5D LDA rank_row ; 1위 = 5
        lda a:rank_row
        ; 6B60 DECA  ; 순위마다 화면에서 2칸 차이
        dec a
        ; 6B61 LSLA
        asl a
        ; 6B62 LDU #vram_rank_name ; 5위의 첫 글자 자리
        ldx #<(vram_rank_name)
        stx z:rU
        ldx #>(vram_rank_name)
        stx z:rU+1
        ; 6B65 LEAU A,U ; 순위에 맞는 줄로
        clx
        tay
        bpl L107_
        dex
L107_:
        clc
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
        ; 6B67 LDA name_col ; 글자 자리마다 $20
        lda a:name_col
        ; 6B6A LDB #$20 ; 글자 하나의 간격
        ldx #$20
        stx z:rB
        ; 6B6C MUL
        jsr mul8
        ; 6B6D LEAU D,U ; U = 고치고 있는 글자의 화면 주소
        tax
        clc
        lda z:rB
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
        ; 6B6F LDA name_tick ; 글자 바꾸기 속도
        lda a:name_tick
        ; 6B72 INC name_tick
        inc a:name_tick
        ; 6B75 ANDA #$0F ; 16프레임에 한 번만 입력을 받는다
        and #$0F
        ; 6B77 CMPA #$0F
        cmp #$0F
        ; 6B79 BNE loc_6BB8 ; 입력을 받을 때가 아니다
        bne loc_6BB8
        ; 6B7B LDA ,U ; 지금 화면의 글자
        lda (rU)
        ; 6B7D LDB <pad ; 조이스틱
        ldx a:pad
        stx z:rB
        ; 6B7F BITB #$02 ; 오른쪽 = 다음 글자
        tax
        lda z:rB
        and #$02
        sax
        ; 6B81 BNE loc_6B89
        bne loc_6B89
        ; 6B83 BITB #$01 ; 왼쪽 = 이전 글자
        tax
        lda z:rB
        and #$01
        sax
        ; 6B85 BNE loc_6B92
        bne loc_6B92
        ; 6B87 BRA loc_6B9B ; 그대로
        bra loc_6B9B
loc_6B89:
        ; 6B89 INCA  ; 다음 글자
        inc a
        ; 6B8A CMPA #$2D ; 마지막 글자를 넘으면
        cmp #$2D
        ; 6B8C BNE loc_6B99
        bne loc_6B99
        ; 6B8E LDA #$11 ; 'A'로
        lda #$11
        ; 6B90 BRA loc_6B99
        bra loc_6B99
loc_6B92:
        ; 6B92 DECA  ; 이전 글자
        dec a
        ; 6B93 CMPA #$10 ; 'A' 앞이면
        cmp #$10
        ; 6B95 BNE loc_6B99
        bne loc_6B99
        ; 6B97 LDA #$2C ; 마지막 기호로 ('.'로 보임)
        lda #$2C
loc_6B99:
        ; 6B99 STA ,U ; 바뀐 글자를 화면에 쓴다
        jsr vstA_U0
loc_6B9B:
        ; 6B9B LDB >-$400,U ; 현재 색
        tax
        clc
        lda z:rU
        adc #<(-1024)
        sta z:rP
        lda z:rU+1
        adc #>(-1024)
        sta z:rP+1
        txa
        lda (rP)
        sta z:rB
        ; 6B9F EORB #$02 ; 색 비트 1을 뒤집어 깜박이게 한다
        lda z:rB
        eor #$02
        sta z:rB
        ; 6BA1 LDA name_col ; 아직 정하지 않은 글자만 함께 깜박인다
        lda a:name_col
        ; 6BA4 CMPA #$01
        cmp #$01
        ; 6BA6 BEQ loc_6BB0 ; 둘째 글자: 두 칸
        beq loc_6BB0
        ; 6BA8 CMPA #$02
        cmp #$02
        ; 6BAA BEQ loc_6BB4 ; 셋째 글자: 한 칸
        beq loc_6BB4
        ; 6BAC STB >-$3C0,U ; 첫 글자일 때는 셋째 칸까지
        ldx #$40
        ldy #$FC
        jsr vstB_U
loc_6BB0:
        ; 6BB0 STB >-$3E0,U ; 다음 칸
        ldx #$20
        ldy #$FC
        jsr vstB_U
loc_6BB4:
        ; 6BB4 STB >-$400,U ; 현재 칸
        ldx #$00
        ldy #$FC
        jsr vstB_U
loc_6BB8:
        ; 6BB8 LDA <pad_old ; 버튼을 막 눌렀는가
        lda a:pad_old
        ; 6BBA COMA
        eor #$FF
        ; 6BBB ANDA <pad
        and a:pad
        ; 6BBD ANDA #$10 ; 버튼 1
        and #$10
        ; 6BBF BEQ loc_6C0A ; 누르지 않았으면 끝
        beq loc_6C0A
        ; 6BC1 LDA >-$260,U ; 13칸 옆의 색(깜박이지 않는 같은 줄의 색)을 가져와
        tax
        clc
        lda z:rU
        adc #<(-608)
        sta z:rP
        lda z:rU+1
        adc #>(-608)
        sta z:rP+1
        txa
        lda (rP)
        ; 6BC5 STA >-$400,U ; 정한 글자의 깜박임을 멈춘다
        ldx #$00
        ldy #$FC
        jsr vstA_U
        ; 6BC9 LDA ,U ; 정한 글자
        lda (rU)
        ; 6BCB LDU rank_ptr ; 순위표 안의 글자 자리
        ldx a:rank_ptr+1
        stx z:rU
        ldx a:rank_ptr
        stx z:rU+1
        ; 6BCE STA ,U ; 순위표에 저장
        sta (rU)
        ; 6BD0 LEAU <<1,U
        inc z:rU
        bne L108_
        inc z:rU+1
L108_:
        ; 6BD2 STU rank_ptr ; 다음에 쓸 자리
        ldx z:rU
        stx a:rank_ptr+1
        ldx z:rU+1
        stx a:rank_ptr
        ; 6BD5 INC name_col ; 다음 글자 자리로
        inc a:name_col
        ; 6BD8 LDA name_col
        lda a:name_col
        ; 6BDB CMPA #$03 ; 세 글자를 다 정했는가
        cmp #$03
        ; 6BDD BNE loc_6C0A ; 아직 남은 글자가 있다
        bne loc_6C0A
        ; 6BDF LDA <two_players ; 2인용이고
        lda a:two_players
        ; 6BE1 BEQ loc_6BEC
        beq loc_6BEC
        ; 6BE3 LDA other_player ; 다른 플레이어가 아직 남아 있으면
        lda a:other_player
        ; 6BE6 BEQ loc_6BEC
        beq loc_6BEC
        ; 6BE8 LDA #$02 ; 결과를 2초만 보여준다
        lda #$02
        ; 6BEA BRA name_entry_done
        bra name_entry_done
loc_6BEC:
        ; 6BEC LDA sec_count ; 걸린 시간이 17초 이상이면
        lda a:sec_count
        ; 6BEF CMPA #$11
        cmp #$11
        ; 6BF1 BCS loc_6BF8
        bcc loc_6BF8
        ; 6BF3 SUBA #$11 ; 17을 뺀다
        sec
        sbc #$11
        ; 6BF5 STA sec_count
        sta a:sec_count
loc_6BF8:
        ; 6BF8 LDA #$11 ; 17 - 남은 값 + 5: 빨리 끝낼수록 길다, 6-22초
        lda #$11
        ; 6BFA SUBA sec_count ; 남은 초로 바꾼다
        sec
        sbc a:sec_count
        ; 6BFD ADDA #$05
        clc
        adc #$05
name_entry_done:
        ; 6BFF STA sec_count ; 결과를 보여줄 시간(초)
        sta a:sec_count
        ; 6C02 CLR sec_frames
        stz a:sec_frames
        ; 6C05 JSR snd_name_done ; 사운드 $25
        jsr snd_name_done
        ; 6C08 INC <sub_state ; 결과 표시로
        inc a:sub_state
loc_6C0A:
        ; 6C0A RTS
        rts
name_entry_quit:
        ; 6C0B INC <sub_state ; 결과 표시를 건너뛴다
        inc a:sub_state
        ; 6C0D INC <sub_state
        inc a:sub_state
        ; 6C0F JMP snd_stop ; 소리 정지
        jmp snd_stop

; ---- name_show_result: 완성된 순위표를 정해진 시간만큼 보여준다. START로 건너뛸 수 있다
name_show_result:
        ; 6C12 JSR read_player_input ; 현재 입력
        jsr far_s_read_player_input
        ; 6C15 LDA <in_system_old ; 막 눌린 버튼
        lda a:in_system_old
        ; 6C17 COMA
        eor #$FF
        ; 6C18 ANDA <in_system
        and a:in_system
        ; 6C1A ANDA #$18 ; START1, START2
        and #$18
        ; 6C1C LBNE loc_6C32 ; 누르면 바로 끝낸다
        bne loc_6C32
        ; 6C20 INC sec_frames ; 프레임 계수
        inc a:sec_frames
        ; 6C23 LDA sec_frames
        lda a:sec_frames
        ; 6C26 CMPA #$3C ; 60프레임 = 1초
        cmp #$3C
        ; 6C28 BCS loc_6C3D ; 아직 1초가 안 됐다
        bcc loc_6C3D
        ; 6C2A CLR sec_frames
        stz a:sec_frames
        ; 6C2D DEC sec_count ; 남은 시간
        dec a:sec_count
        ; 6C30 BNE loc_6C3D ; 아직 보여주는 중
        bne loc_6C3D
loc_6C32:
        ; 6C32 CLR sec_frames ; 계수기 정리
        stz a:sec_frames
        ; 6C35 CLR sec_count
        stz a:sec_count
        ; 6C38 INC <sub_state
        inc a:sub_state
        ; 6C3A JSR snd_stop ; 소리 정지
        jsr snd_stop
loc_6C3D:
        ; 6C3D RTS
        rts
