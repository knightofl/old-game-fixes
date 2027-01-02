; CODE2: 아케이드 코드 6FE8 - 77A7 를 옮긴 것(원본: src/main/screen_tasks.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- task_clear_screen: 작업 0. 놀이 화면(세로 32칸 x 가로 28칸)을 빈칸으로 채우고 점수 머리글을 다시 쓴다 (B = 색)
; 한 글자 열을 지울 때마다 인터럽트를 기다리므로 28프레임에 걸쳐 왼쪽에서 오른쪽으로 지워진다.
task_clear_screen:
        ; 6FE8 LDX #vram_visible ; 화면 왼쪽 끝 글자 열 ($3C40부터가 보이는 영역)
        ldx #<(vram_visible)
        stx z:rX
        ldx #>(vram_visible)
        stx z:rX+1
        ; 6FEB LDA #$1C ; 가로 28글자
        lda #$1C
        ; 6FED STA <draw_cnt2
        sta a:draw_cnt2
clear_column:
        ; 6FEF LDA #$20 ; 한 열은 세로 32칸
        lda #$20
        ; 6FF1 STA <draw_cnt1
        sta a:draw_cnt1
        ; 6FF3 LDA #$10 ; 빈칸 타일
        lda #$10
clear_cell:
        ; 6FF5 STB >-$400,X ; 색 RAM = VRAM - $400
        ldx #$00
        ldy #$FC
        jsr vstB_X
        ; 6FF9 STA ,X+ ; 빈칸을 쓰고 위 칸으로
        jsr vstA_X0
        inc z:rX
        bne L124_
        inc z:rX+1
L124_:
        ; 6FFB DEC <draw_cnt1
        dec a:draw_cnt1
        ; 6FFD BNE clear_cell ; 32칸 되풀이
        bne clear_cell
        ; 6FFF CWAI #$EF ; 인터럽트를 허용하고 다음 IRQ까지 쉰다
        jsr frame_wait
        ; 7001 DEC <draw_cnt2 ; 다음 글자 열
        dec a:draw_cnt2
        ; 7003 BNE clear_column ; 28열을 다 지울 때까지
        bne clear_column
        ; 7005 LDA <game_active ; 게임 중이면 점수 머리글을 쓴다
        lda a:game_active
        ; 7007 BNE clear_draw_header
        bne clear_draw_header
        ; 7009 LDA <attract_state ; 대기 화면의 종류에 따라
        lda a:attract_state
        ; 700B CMPA #$01 ; 1번(제목 화면)과
        cmp #$01
        ; 700D BEQ clear_done
        bne *+5
        jmp clear_done
        ; 700F CMPA #$04 ; 4번(순위 화면)에는 머리글이 없다
        cmp #$04
        ; 7011 BEQ clear_done
        bne *+5
        jmp clear_done
clear_draw_header:
        ; 7013 LDB #$C0 ; 머리글 색
        ldx #$C0
        stx z:rB
        ; 7015 LDY #score_labels ; "1P", "HI", "2P" 글자가 이어져 있는 데이터
        ldx #<(score_labels)
        stx z:rY
        ldx #>(score_labels)
        stx z:rY+1
        ; 7019 LDX #vram_label_1p ; 맨 윗줄 왼쪽
        ldx #<(vram_label_1p)
        stx z:rX
        ldx #>(vram_label_1p)
        stx z:rX+1
        ; 701C BSR print_y_string ; "1P"
        jsr print_y_string
        ; 701E LDB #$C0
        ldx #$C0
        stx z:rB
        ; 7020 LDU #score ; 1P 차례이면 현재 블록이 1P 점수
        ldx #<(score)
        stx z:rU
        ldx #>(score)
        stx z:rU+1
        ; 7023 TST <cur_player ; 지금 2P 차례이면
        ldx a:cur_player
        ; 7025 BEQ clear_draw_score1
        beq clear_draw_score1
        ; 7027 LDU #other_score ; 1P 점수는 다른 쪽 블록에 있다
        ldx #<(other_score)
        stx z:rU
        ldx #>(other_score)
        stx z:rU+1
clear_draw_score1:
        ; 702A LDX #scr_score1 ; 1P 글자 오른쪽
        ldx #<(scr_score1)
        stx z:rX
        ldx #>(scr_score1)
        stx z:rX+1
        ; 702D JSR print_score6 ; 1P 점수
        jsr print_score6
        ; 7030 LDB #$C0
        ldx #$C0
        stx z:rB
        ; 7032 LDX #scr_hi_label ; 가운데
        ldx #<(scr_hi_label)
        stx z:rX
        ldx #>(scr_hi_label)
        stx z:rX+1
        ; 7035 BSR print_y_string ; "HI"
        jsr print_y_string
        ; 7037 LDB #$C0
        ldx #$C0
        stx z:rB
        ; 7039 LDU #hiscore ; 최고 점수
        ldx #<(hiscore)
        stx z:rU
        ldx #>(hiscore)
        stx z:rU+1
        ; 703C LDX #scr_hiscore
        ldx #<(scr_hiscore)
        stx z:rX
        ldx #>(scr_hiscore)
        stx z:rX+1
        ; 703F JSR print_score6 ; 숫자로 표시
        jsr print_score6
        ; 7042 TST <game_active ; 게임 중이면
        ldx a:game_active
        ; 7044 BEQ clear_check_2p
        beq clear_check_2p
        ; 7046 LDA <two_players ; 1인용/2인용 여부를 기억해 둔다
        lda a:two_players
        ; 7048 STA <show_2p_score ; 게임이 끝난 뒤의 대기 화면에서도 쓴다
        sta a:show_2p_score
clear_check_2p:
        ; 704A TST <show_2p_score ; 2인용이 아니면 2P 점수를 쓰지 않는다
        ldx a:show_2p_score
        ; 704C BEQ clear_done
        beq clear_done
        ; 704E LDB #$C0
        ldx #$C0
        stx z:rB
        ; 7050 LDX #vram_label_2p ; 오른쪽
        ldx #<(vram_label_2p)
        stx z:rX
        ldx #>(vram_label_2p)
        stx z:rX+1
        ; 7053 JSR print_y_string ; "2P"
        jsr print_y_string
        ; 7056 LDB #$C0
        ldx #$C0
        stx z:rB
        ; 7058 LDU #score ; 2P 차례이면 현재 블록이 2P 점수
        ldx #<(score)
        stx z:rU
        ldx #>(score)
        stx z:rU+1
        ; 705B TST <cur_player ; 지금 1P 차례이면
        ldx a:cur_player
        ; 705D BNE clear_draw_score2
        bne clear_draw_score2
        ; 705F LDU #other_score ; 2P 점수는 다른 쪽 블록에 있다
        ldx #<(other_score)
        stx z:rU
        ldx #>(other_score)
        stx z:rU+1
clear_draw_score2:
        ; 7062 LDX #scr_score2 ; 2P 글자 오른쪽
        ldx #<(scr_score2)
        stx z:rX
        ldx #>(scr_score2)
        stx z:rX+1
        ; 7065 JSR print_score6 ; 2P 점수
        jsr print_score6
clear_done:
        ; 7068 CLR <task_busy ; 기다리던 IRQ 쪽에 끝났음을 알린다
        stz a:task_busy
        ; 706A RTS
        rts

; ---- print_y_string: Y의 글자열을 X부터 오른쪽으로 쓴다 (B = 색, $3F에서 끝, Y는 다음 글자열을 가리키게 된다)
print_y_string:
        ; 706B LDA ,Y+ ; 글자 하나
        lda (rY)
        inc z:rY
        bne L125_
        inc z:rY+1
L125_:
        ; 706D CMPA #$3F ; '?' = 끝 표시
        cmp #$3F
        ; 706F BEQ print_y_done
        beq print_y_done
        ; 7071 SUBA #$30 ; 글자 코드 - $30 = 타일 번호
        sec
        sbc #$30
        ; 7073 STA ,X ; 타일
        jsr vstA_X0
        ; 7075 STB >-$400,X ; 색
        ldx #$00
        ldy #$FC
        jsr vstB_X
        ; 7079 LEAX <$20,X ; $20 뒤가 오른쪽 칸
        tay
        clc
        lda z:rX
        adc #32
        sta z:rX
        bcc L126_
        inc z:rX+1
L126_:
        tya
        ; 707C BRA print_y_string
        bra print_y_string
print_y_done:
        ; 707E RTS
        rts

; ---- task_print_msg: 작업 1. 메시지 표($D1FE)의 B번을 text_color 색으로 쓴다
; B의 비트 7이 서 있으면 같은 자리를 빈칸으로 지운다($85 = 5번 지우기, 깜빡임에 사용).
; 비트 6이 서 있으면 위치와 포인터만 저장하고 끝난다(이 기능을 쓰는 곳은 찾지 못함).
; 글자 0은 그 칸을 건드리지 않고 건너뛰고, $2F는 새 화면 위치, $3F는 끝이다.
task_print_msg:
        ; 707F LSLB  ; 번호 x 2, 비트 7은 캐리로
        asl z:rB
        ; 7080 BCS msg_erase ; 비트 7: 지우기
        bcc *+5
        jmp msg_erase
        ; 7082 BMI msg_save_only ; 원래의 비트 6: 저장만
        bpl *+5
        jmp msg_save_only
        ; 7084 ANDB #$7F ; 이미 0이므로 바뀌는 것은 없다
        lda z:rB
        and #$7F
        sta z:rB
        ; 7086 LDX #plain_msg_table ; 메시지 포인터 표
        ldx #<(plain_msg_table)
        stx z:rX
        ldx #>(plain_msg_table)
        stx z:rX+1
        ; 7089 LDU B,X ; 이 메시지의 시작
        ldy z:rB
        lda (rX),y
        sta z:rU+1
        iny
        lda (rX),y
        sta z:rU
        ; 708B LDA <text_color ; 작업 2로 정해 둔 색
        lda a:text_color
msg_new_pos:
        ; 708D LDX ,U++ ; 화면 위치
        tax
        lda (rU)
        sta z:rX+1
        ldy #1
        lda (rU),y
        sta z:rX
        sax
        inc z:rU
        bne L127_
        inc z:rU+1
L127_:
        inc z:rU
        bne L128_
        inc z:rU+1
L128_:
msg_next_char:
        ; 708F LDB ,U+ ; 글자 하나
        tax
        lda (rU)
        sta z:rB
        sax
        inc z:rU
        bne L129_
        inc z:rU+1
L129_:
        ldx z:rB
        ; 7091 BEQ msg_advance ; 0 = 건너뛰기
        beq msg_advance
        ; 7093 CMPB #$3F ; '?' = 끝
        ldx z:rB
        cpx #$3F
        ; 7095 BEQ msg_done
        bne *+5
        jmp msg_done
        ; 7097 CMPB #$2F ; '/' = 새 화면 위치
        ldx z:rB
        cpx #$2F
        ; 7099 BEQ msg_new_pos
        beq msg_new_pos
        ; 709B SUBB #$30 ; 글자 코드 - $30 = 타일 번호
        tax
        lda z:rB
        sec
        sbc #$30
        sta z:rB
        sax
        ; 709D STA >-$400,X ; 색
        ldx #$00
        ldy #$FC
        jsr vstA_X
        ; 70A1 STB ,X ; 타일
        jsr vstB_X0
msg_advance:
        ; 70A3 LEAX <$20,X ; 오른쪽 칸으로
        tay
        clc
        lda z:rX
        adc #32
        sta z:rX
        bcc L130_
        inc z:rX+1
L130_:
        tya
        ; 70A6 BRA msg_next_char
        bra msg_next_char
msg_erase:
        ; 70A8 LDX #plain_msg_table ; 지울 메시지도 같은 표에서 찾는다
        ldx #<(plain_msg_table)
        stx z:rX
        ldx #>(plain_msg_table)
        stx z:rX+1
        ; 70AB LDU B,X
        ldy z:rB
        lda (rX),y
        sta z:rU+1
        iny
        lda (rX),y
        sta z:rU
        ; 70AD LDA <text_color ; 색은 쓸 때와 같게 넣는다
        lda a:text_color
msg_erase_pos:
        ; 70AF LDX ,U++ ; 화면 위치
        tax
        lda (rU)
        sta z:rX+1
        ldy #1
        lda (rU),y
        sta z:rX
        sax
        inc z:rU
        bne L131_
        inc z:rU+1
L131_:
        inc z:rU
        bne L132_
        inc z:rU+1
L132_:
msg_erase_char:
        ; 70B1 LDB ,U+ ; 글자 수를 세기 위해서만 읽는다
        tax
        lda (rU)
        sta z:rB
        sax
        inc z:rU
        bne L133_
        inc z:rU+1
L133_:
        ldx z:rB
        ; 70B3 BEQ msg_erase_adv
        beq msg_erase_adv
        ; 70B5 CMPB #$3F ; '?' = 끝
        ldx z:rB
        cpx #$3F
        ; 70B7 BEQ msg_done
        beq msg_done
        ; 70B9 CMPB #$2F ; '/' = 새 화면 위치
        ldx z:rB
        cpx #$2F
        ; 70BB BEQ msg_erase_pos
        beq msg_erase_pos
        ; 70BD LDB #$10 ; 빈칸 타일
        ldx #$10
        stx z:rB
        ; 70BF STB ,X ; 글자 대신 빈칸
        jsr vstB_X0
        ; 70C1 STA >-$400,X ; 색
        ldx #$00
        ldy #$FC
        jsr vstA_X
msg_erase_adv:
        ; 70C5 LEAX <$20,X ; 오른쪽 칸으로
        tay
        clc
        lda z:rX
        adc #32
        sta z:rX
        bcc L134_
        inc z:rX+1
L134_:
        tya
        ; 70C8 BRA msg_erase_char
        bra msg_erase_char
msg_done:
        ; 70CA RTS
        rts
msg_save_only:
        ; 70CB LDA #$01 ; 저장했다는 표시
        lda #$01
        ; 70CD STA <msg_save_flag
        sta a:msg_save_flag
        ; 70CF LDX #plain_msg_table ; 같은 메시지 표
        ldx #<(plain_msg_table)
        stx z:rX
        ldx #>(plain_msg_table)
        stx z:rX+1
        ; 70D2 ANDB #$7F ; 비트 7을 떼어 색인으로
        lda z:rB
        and #$7F
        sta z:rB
        ; 70D4 LDU B,X ; 메시지의 시작
        ldy z:rB
        lda (rX),y
        sta z:rU+1
        iny
        lda (rX),y
        sta z:rU
        ; 70D6 LDX ,U++ ; 첫 화면 위치
        lda (rU)
        sta z:rX+1
        ldy #1
        lda (rU),y
        sta z:rX
        inc z:rU
        bne L135_
        inc z:rU+1
L135_:
        inc z:rU
        bne L136_
        inc z:rU+1
L136_:
        ; 70D8 STX <msg_save_vram ; 위치를 저장
        ldx z:rX
        stx a:msg_save_vram+1
        ldx z:rX+1
        stx a:msg_save_vram
        ; 70DA STU <msg_save_ptr ; 글자 포인터를 저장
        ldx z:rU
        stx a:msg_save_ptr+1
        ldx z:rU+1
        stx a:msg_save_ptr
        ; 70DC RTS
        rts

; ---- task_set_color: 작업 2. 메시지 색을 정한다 (B = 색 속성)
task_set_color:
        ; 70DD STB <text_color ; 이후의 작업 1이 쓰는 색
        ldx z:rB
        stx a:text_color
        ; 70DF RTS
        rts

; ---- task_set_num_color: 작업 3. 숫자 색을 정한다 (B = 색 속성)
task_set_num_color:
        ; 70E0 STB <num_color ; 이후의 숫자 출력이 쓰는 색
        ldx z:rB
        stx a:num_color
        ; 70E2 RTS
        rts

; ---- task_add_score: 작업 4. 점수표의 B번 값을 현재 플레이어 점수에 더하고 최고 점수를 갱신한다
; 표의 포인터는 4바이트 BCD 값의 끝 바로 뒤를 가리키고, 낮은 자리부터 거꾸로 더한다.
task_add_score:
        ; 70E3 LDA <game_active ; 데모에서는
        lda a:game_active
        ; 70E5 BEQ score_no_add ; 점수를 올리지 않는다
        bne *+5
        jmp score_no_add
        ; 70E7 LSLB  ; 포인터 표 색인
        asl z:rB
        ; 70E8 LDY #score_ptrs ; 점수값 포인터 표
        ldx #<(score_ptrs)
        stx z:rY
        ldx #>(score_ptrs)
        stx z:rY+1
        ; 70EC LDX #score_end ; 점수 끝 바로 뒤에서 시작
        ldx #<(score_end)
        stx z:rX
        ldx #>(score_end)
        stx z:rX+1
        ; 70EF LDY B,Y ; 더할 값의 끝 바로 뒤
        ldy z:rB
        lda (rY),y
        sta z:rT
        iny
        lda (rY),y
        sta z:rY
        lda z:rT
        sta z:rY+1
        ; 70F2 LDA ,-X ; 일과 십의 자리
        ldx z:rX
        bne L137_
        dec z:rX+1
L137_:
        dec z:rX
        lda (rX)
        ; 70F4 ADDA ,-Y ; 캐리 없이 더한다
        ldx z:rY
        bne L138_
        dec z:rY+1
L138_:
        dec z:rY
        sed
        clc
        adc (rY)
        cld
        ; 70F6 DAA  ; 십진 보정
        ; 70F7 STA ,X ; 고친 값을 되쓴다
        sta (rX)
        ; 70F9 LDA ,-X ; 백과 천의 자리
        ldx z:rX
        bne L139_
        dec z:rX+1
L139_:
        dec z:rX
        lda (rX)
        ; 70FB ADCA ,-Y ; 아래 자리에서 올라온 것까지
        ldx z:rY
        bne L140_
        dec z:rY+1
L140_:
        dec z:rY
        sed
        adc (rY)
        cld
        ; 70FD DAA
        ; 70FE STA ,X
        sta (rX)
        ; 7100 LDA ,-X ; 만과 십만의 자리
        ldx z:rX
        bne L141_
        dec z:rX+1
L141_:
        dec z:rX
        lda (rX)
        ; 7102 ADCA ,-Y ; 올림 포함
        ldx z:rY
        bne L142_
        dec z:rY+1
L142_:
        dec z:rY
        sed
        adc (rY)
        cld
        ; 7104 DAA
        ; 7105 STA ,X
        sta (rX)
        ; 7107 LDA ,-X ; 백만과 천만의 자리
        ldx z:rX
        bne L143_
        dec z:rX+1
L143_:
        dec z:rX
        lda (rX)
        ; 7109 ADCA ,-Y ; 올림 포함
        ldx z:rY
        bne L144_
        dec z:rY+1
L144_:
        dec z:rY
        sed
        adc (rY)
        cld
        ; 710B DAA
        ; 710C STA ,X
        sta (rX)
        ; 710E LDD ,X ; 새 점수의 높은 네 자리
        ldy #1
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; 7110 CMPD <hiscore ; 최고 점수의 높은 네 자리와 비교
        cmp a:hiscore
        bne L145_
        ldx z:rB
        cpx a:hiscore+1
L145_:
        ; 7113 BHI score_new_high ; 크면 갱신
        beq L146_
        bcs score_new_high
L146_:
        ; 7115 BCS score_draw_mine ; 작으면 그대로
        bcc score_draw_mine
        ; 7117 LDD <<2,X ; 같으면 낮은 네 자리를
        ldy #3
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; 7119 CMPD <hiscore_lo ; 견준다
        cmp a:hiscore_lo
        bne L147_
        ldx z:rB
        cpx a:hiscore_lo+1
L147_:
        ; 711C BCS score_draw_mine ; 작으면 그대로
        bcc score_draw_mine
score_new_high:
        ; 711E LDU #hiscore ; 최고 점수 자리
        ldx #<(hiscore)
        stx z:rU
        ldx #>(hiscore)
        stx z:rU+1
        ; 7121 LDD ,X ; 네 바이트를 옮긴다
        ldy #1
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; 7123 STD ,U
        sta (rU)
        lda z:rB
        ldy #1
        sta (rU),y
        ; 7125 LDD <<2,X
        ldy #3
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; 7127 STD <<2,U
        ldy #2
        sta (rU),y
        lda z:rB
        iny
        sta (rU),y
        ; 7129 LDB #$C0 ; 표시 색
        ldx #$C0
        stx z:rB
        ; 712B LDU #hiscore
        ldx #<(hiscore)
        stx z:rU
        ldx #>(hiscore)
        stx z:rU+1
        ; 712E LDX #scr_hiscore
        ldx #<(scr_hiscore)
        stx z:rX
        ldx #>(scr_hiscore)
        stx z:rX+1
        ; 7131 BSR print_score6 ; 바뀐 최고 점수를 바로 표시
        jsr print_score6
score_draw_mine:
        ; 7133 LDX #scr_score1 ; 1P 점수 자리
        ldx #<(scr_score1)
        stx z:rX
        ldx #>(scr_score1)
        stx z:rX+1
        ; 7136 LDU #score ; 현재 플레이어 점수
        ldx #<(score)
        stx z:rU
        ldx #>(score)
        stx z:rU+1
        ; 7139 LDB #$C0
        ldx #$C0
        stx z:rB
        ; 713B TST <cur_player ; 2P 차례이면
        ldx a:cur_player
        ; 713D BEQ score_draw_go
        beq print_score6
        ; 713F LDX #scr_score2 ; 2P 점수 자리
        ldx #<(scr_score2)
        stx z:rX
        ldx #>(scr_score2)
        stx z:rX+1
        ; 7142 LDB #$C0
        ldx #$C0
        stx z:rB
score_draw_go:
        ; 7144 JMP print_score6
        bra print_score6
score_no_add:
        ; 7147 RTS
        rts

; ---- print_score6: U의 BCD 4바이트를 X부터 여섯 자리로 쓴다 (B = 색, 앞의 0은 빈칸)
; 100만 이상이면 위 두 자리는 표시하지 않고 아래 여섯 자리를 0까지 모두 쓴다.
print_score6:
        ; 7148 TST ,U ; 백만 자리 이상이 있나?
        lda (rU)
        ; 714A BNE put_d5 ; 있으면 앞의 0을 지우지 않는다
        beq *+5
        jmp put_d5
        ; 714C BRA blank_from_d5 ; 십만 자리부터 0을 빈칸으로
        bra blank_from_d5

; ---- print_score8: U의 BCD 4바이트를 X부터 여덟 자리로 쓴다 (B = 색, 앞의 0은 빈칸, 마지막 자리는 항상 표시)
; 앞쪽 절반은 0을 빈칸으로 바꾸는 길, 뒤쪽 절반(put_d7부터)은 0이 아닌 숫자가 나온 뒤의 길이다.
print_score8:
        ; 714E LDA ,U ; 천만 자리
        lda (rU)
        ; 7150 LSRA  ; 윗자리 네 비트를 꺼낸다
        lsr a
        ; 7151 LSRA
        lsr a
        ; 7152 LSRA
        lsr a
        ; 7153 LSRA
        lsr a
        ; 7154 ANDA #$0F
        and #$0F
        ; 7156 BNE put_d7 ; 0이 아니면 여기서부터 모두 쓴다
        bne put_d7
        ; 7158 LDA #$10 ; 앞의 0은 빈칸
        lda #$10
        ; 715A LBSR put_tile
        jsr put_tile
        ; 715D LDA ,U ; 백만 자리
        lda (rU)
        ; 715F ANDA #$0F
        and #$0F
        ; 7161 BNE put_d6 ; 0이 아니면 나머지를 모두 쓴다
        bne put_d6
        ; 7163 LDA #$10 ; 빈칸
        lda #$10
        ; 7165 BSR put_tile
        jsr put_tile
blank_from_d5:
        ; 7167 LDA <<1,U ; 십만 자리
        ldy #1
        lda (rU),y
        ; 7169 LSRA  ; 윗자리
        lsr a
        ; 716A LSRA
        lsr a
        ; 716B LSRA
        lsr a
        ; 716C LSRA
        lsr a
        ; 716D ANDA #$0F
        and #$0F
        ; 716F BNE put_d5 ; 0이 아니면 나머지를 모두 쓴다
        bne put_d5
        ; 7171 LDA #$10 ; 빈칸
        lda #$10
        ; 7173 BSR put_tile
        jsr put_tile
        ; 7175 LDA <<1,U ; 만 자리
        ldy #1
        lda (rU),y
        ; 7177 ANDA #$0F
        and #$0F
        ; 7179 BNE put_d4 ; 0이 아니면 나머지를 모두 쓴다
        bne put_d4
        ; 717B LDA #$10 ; 빈칸
        lda #$10
        ; 717D BSR put_tile
        jsr put_tile
        ; 717F LDA <<2,U ; 천 자리
        ldy #2
        lda (rU),y
        ; 7181 LSRA  ; 윗자리
        lsr a
        ; 7182 LSRA
        lsr a
        ; 7183 LSRA
        lsr a
        ; 7184 LSRA
        lsr a
        ; 7185 ANDA #$0F
        and #$0F
        ; 7187 BNE put_d3 ; 0이 아니면 나머지를 모두 쓴다
        bne put_d3
        ; 7189 LDA #$10 ; 빈칸
        lda #$10
        ; 718B BSR put_tile
        jsr put_tile
        ; 718D LDA <<2,U ; 백 자리
        ldy #2
        lda (rU),y
        ; 718F ANDA #$0F
        and #$0F
        ; 7191 BNE put_d2 ; 0이 아니면 나머지를 모두 쓴다
        bne put_d2
        ; 7193 LDA #$10 ; 빈칸
        lda #$10
        ; 7195 BSR put_tile
        jsr put_tile
        ; 7197 LDA <<3,U ; 십 자리
        ldy #3
        lda (rU),y
        ; 7199 LSRA  ; 윗자리
        lsr a
        ; 719A LSRA
        lsr a
        ; 719B LSRA
        lsr a
        ; 719C LSRA
        lsr a
        ; 719D ANDA #$0F
        and #$0F
        ; 719F BNE put_d1 ; 0이 아니면 나머지를 모두 쓴다
        bne put_d1
        ; 71A1 LDA #$10 ; 십 자리도 0이면 빈칸을 쓰고 일 자리로
        lda #$10
        ; 71A3 BRA put_d1_d0
        bra put_d1_d0
put_d7:
        ; 71A5 LDA ,U ; 천만 자리
        lda (rU)
        ; 71A7 LSRA  ; 윗자리
        lsr a
        ; 71A8 LSRA
        lsr a
        ; 71A9 LSRA
        lsr a
        ; 71AA LSRA
        lsr a
        ; 71AB ANDA #$0F
        and #$0F
        ; 71AD BSR put_tile ; 0도 숫자로 쓴다
        jsr put_tile
put_d6:
        ; 71AF LDA ,U ; 백만 자리
        lda (rU)
        ; 71B1 ANDA #$0F
        and #$0F
        ; 71B3 BSR put_tile ; 숫자로 쓴다
        jsr put_tile
put_d5:
        ; 71B5 LDA <<1,U ; 십만 자리
        ldy #1
        lda (rU),y
        ; 71B7 LSRA  ; 윗자리
        lsr a
        ; 71B8 LSRA
        lsr a
        ; 71B9 LSRA
        lsr a
        ; 71BA LSRA
        lsr a
        ; 71BB ANDA #$0F
        and #$0F
        ; 71BD BSR put_tile ; 숫자로 쓴다
        jsr put_tile
put_d4:
        ; 71BF LDA <<1,U ; 만 자리
        ldy #1
        lda (rU),y
        ; 71C1 ANDA #$0F
        and #$0F
        ; 71C3 BSR put_tile ; 숫자로 쓴다
        jsr put_tile
put_d3:
        ; 71C5 LDA <<2,U ; 천 자리
        ldy #2
        lda (rU),y
        ; 71C7 LSRA  ; 윗자리
        lsr a
        ; 71C8 LSRA
        lsr a
        ; 71C9 LSRA
        lsr a
        ; 71CA LSRA
        lsr a
        ; 71CB ANDA #$0F
        and #$0F
        ; 71CD BSR put_tile ; 숫자로 쓴다
        jsr put_tile
put_d2:
        ; 71CF LDA <<2,U ; 백 자리
        ldy #2
        lda (rU),y
        ; 71D1 ANDA #$0F
        and #$0F
        ; 71D3 BSR put_tile ; 숫자로 쓴다
        jsr put_tile
put_d1:
        ; 71D5 LDA <<3,U ; 십 자리
        ldy #3
        lda (rU),y
        ; 71D7 LSRA  ; 윗자리
        lsr a
        ; 71D8 LSRA
        lsr a
        ; 71D9 LSRA
        lsr a
        ; 71DA LSRA
        lsr a
        ; 71DB ANDA #$0F
        and #$0F
put_d1_d0:
        ; 71DD BSR put_tile ; 십 자리를 쓰고
        jsr put_tile
        ; 71DF LDA <<3,U ; 일 자리는 0이어도 쓴다
        ldy #3
        lda (rU),y
        ; 71E1 ANDA #$0F ; 이어지는 put_tile이 마지막 자리를 쓴다
        and #$0F

; ---- put_tile: 타일 A와 색 B를 X에 쓰고 오른쪽 칸으로 옮긴다
put_tile:
        ; 71E3 STB >-$400,X ; 색 RAM
        ldx #$00
        ldy #$FC
        jsr vstB_X
        ; 71E7 STA ,X ; 숫자 타일 번호 = 숫자 값
        jsr vstA_X0
        ; 71E9 LEAX <$20,X ; 오른쪽 칸
        tay
        clc
        lda z:rX
        adc #32
        sta z:rX
        bcc L148_
        inc z:rX+1
L148_:
        tya
        ; 71EC RTS
        rts

; ---- task_clear_score: 작업 5. 점수를 0으로 지운다 (B = 0 모두, 1 1P, 2 2P, 3 최고 점수)
task_clear_score:
        ; 71ED LSLB  ; 루틴 표 색인
        asl z:rB
        ; 71EE LDY #clear_score_tbl ; B별 루틴 표
        ldx #<(clear_score_tbl)
        stx z:rY
        ldx #>(clear_score_tbl)
        stx z:rY+1
        ; 71F2 JMP [B,Y] ; 고른 루틴으로
        ldx z:rB
        jmp (T_71F2,x)

; ---- clear_score_1p: 1P 점수를 지운다
clear_score_1p:
        ; 71F4 LDX #score ; 1P 차례이면 현재 블록
        ldx #<(score)
        stx z:rX
        ldx #>(score)
        stx z:rX+1
        ; 71F7 TST <cur_player ; 2P 차례이면
        ldx a:cur_player
        ; 71F9 BEQ clear_1p_go
        beq clear_4_bytes
        ; 71FB LDX #other_score ; 1P 점수는 다른 쪽 블록
        ldx #<(other_score)
        stx z:rX
        ldx #>(other_score)
        stx z:rX+1
clear_1p_go:
        ; 71FE BRA clear_4_bytes
        bra clear_4_bytes

; ---- clear_score_2p: 2P 점수를 지운다
clear_score_2p:
        ; 7200 LDX #other_score ; 1P 차례이면 2P 점수는 다른 쪽 블록
        ldx #<(other_score)
        stx z:rX
        ldx #>(other_score)
        stx z:rX+1
        ; 7203 TST <cur_player ; 2P 차례이면
        ldx a:cur_player
        ; 7205 BEQ clear_2p_go
        beq clear_4_bytes
        ; 7207 LDX #score ; 현재 블록
        ldx #<(score)
        stx z:rX
        ldx #>(score)
        stx z:rX+1
clear_2p_go:
        ; 720A BRA clear_4_bytes
        bra clear_4_bytes
clear_4_bytes:
        ; 7217 CLR ,X+ ; BCD 4바이트를 0으로
        cla
        sta (rX)
        inc z:rX
        bne L149_
        inc z:rX+1
L149_:
        ; 7219 CLR ,X+
        cla
        sta (rX)
        inc z:rX
        bne L150_
        inc z:rX+1
L150_:
        ; 721B CLR ,X+
        cla
        sta (rX)
        inc z:rX
        bne L151_
        inc z:rX+1
L151_:
        ; 721D CLR ,X
        cla
        sta (rX)
        ; 721F RTS
        rts

; ---- clear_hiscore: 최고 점수를 지운다
clear_hiscore:
        ; 720C LDX #hiscore
        ldx #<(hiscore)
        stx z:rX
        ldx #>(hiscore)
        stx z:rX+1
        ; 720F BRA clear_4_bytes
        bra clear_4_bytes

; ---- clear_all_scores: 1P, 2P, 최고 점수를 모두 지운다
clear_all_scores:
        ; 7211 BSR clear_score_1p ; 1P
        jsr clear_score_1p
        ; 7213 BSR clear_score_2p ; 2P
        jsr clear_score_2p
        ; 7215 BRA clear_hiscore ; 최고 점수
        bra clear_hiscore

; ---- task_show_score: 작업 6. 점수를 여덟 자리로 표시한다 (B = 0 모두, 1 1P, 2 2P, 3 이상 최고 점수)
; 색은 작업 3으로 정한 num_color를 쓴다.
task_show_score:
        ; 7220 TSTB
        ldx z:rB
        ; 7221 BEQ show_all_scores ; 0: 1P, 2P, 최고 점수 차례로
        beq show_all_scores
        ; 7223 CMPB #$02
        ldx z:rB
        cpx #$02
        ; 7225 BCS show_score_1p ; 1: 1P만
        bcc show_score_1p
        ; 7227 BEQ show_score_2p ; 2: 2P만
        bne *+5
        jmp show_score_2p
        ; 7229 BRA show_hiscore ; 나머지: 최고 점수만
        bra show_hiscore
show_all_scores:
        ; 722B LDU #score ; 1P 점수가 있는 블록을 고른다
        ldx #<(score)
        stx z:rU
        ldx #>(score)
        stx z:rU+1
        ; 722E TST <cur_player ; 2P 차례이면
        ldx a:cur_player
        ; 7230 BEQ show_all_1p
        beq show_all_1p
        ; 7232 LDU #other_score ; 다른 쪽 블록
        ldx #<(other_score)
        stx z:rU
        ldx #>(other_score)
        stx z:rU+1
show_all_1p:
        ; 7235 LDX #scr_score1 ; 1P 자리
        ldx #<(scr_score1)
        stx z:rX
        ldx #>(scr_score1)
        stx z:rX+1
        ; 7238 LDB <num_color
        ldx a:num_color
        stx z:rB
        ; 723A LBSR print_score8 ; 1P 점수
        jsr print_score8
        ; 723D LDU #score ; 2P 점수가 있는 블록을 고른다
        ldx #<(score)
        stx z:rU
        ldx #>(score)
        stx z:rU+1
        ; 7240 TST <cur_player ; 1P 차례이면
        ldx a:cur_player
        ; 7242 BNE show_all_2p
        bne show_all_2p
        ; 7244 LDU #other_score ; 다른 쪽 블록
        ldx #<(other_score)
        stx z:rU
        ldx #>(other_score)
        stx z:rU+1
show_all_2p:
        ; 7247 LDX #scr_score2 ; 2P 자리
        ldx #<(scr_score2)
        stx z:rX
        ldx #>(scr_score2)
        stx z:rX+1
        ; 724A LBSR print_score8 ; 2P 점수
        jsr print_score8
show_hiscore:
        ; 724D LDU #hiscore ; 최고 점수
        ldx #<(hiscore)
        stx z:rU
        ldx #>(hiscore)
        stx z:rU+1
        ; 7250 LDX #scr_hiscore ; 가운데 자리
        ldx #<(scr_hiscore)
        stx z:rX
        ldx #>(scr_hiscore)
        stx z:rX+1
        ; 7253 LDB <num_color
        ldx a:num_color
        stx z:rB
        ; 7255 JSR print_score8 ; 여덟 자리로
        jsr print_score8
        ; 7258 RTS
        rts
show_score_1p:
        ; 7259 LDU #score ; 1P 점수가 있는 블록
        ldx #<(score)
        stx z:rU
        ldx #>(score)
        stx z:rU+1
        ; 725C TST <cur_player ; 2P 차례이면
        ldx a:cur_player
        ; 725E BEQ show_1p_go
        beq show_1p_go
        ; 7260 LDU #other_score ; 다른 쪽 블록
        ldx #<(other_score)
        stx z:rU
        ldx #>(other_score)
        stx z:rU+1
show_1p_go:
        ; 7263 LDX #scr_score1 ; 1P 자리
        ldx #<(scr_score1)
        stx z:rX
        ldx #>(scr_score1)
        stx z:rX+1
        ; 7266 LDB <num_color
        ldx a:num_color
        stx z:rB
        ; 7268 JSR print_score8 ; 여덟 자리로
        jsr print_score8
        ; 726B RTS
        rts
show_score_2p:
        ; 726C LDU #score ; 2P 점수가 있는 블록
        ldx #<(score)
        stx z:rU
        ldx #>(score)
        stx z:rU+1
        ; 726F TST <cur_player ; 1P 차례이면
        ldx a:cur_player
        ; 7271 BNE show_2p_go
        bne show_2p_go
        ; 7273 LDU #other_score ; 다른 쪽 블록
        ldx #<(other_score)
        stx z:rU
        ldx #>(other_score)
        stx z:rU+1
show_2p_go:
        ; 7276 LDX #scr_score2 ; 2P 자리
        ldx #<(scr_score2)
        stx z:rX
        ldx #>(scr_score2)
        stx z:rX+1
        ; 7279 LDB <num_color
        ldx a:num_color
        stx z:rB
        ; 727B JSR print_score8 ; 여덟 자리로
        jsr print_score8
        ; 727E RTS
        rts

; ---- task_print_color_msg: 색이 든 메시지 표($D3BB)의 B번을 쓴다. 작업 $0A, $0C, $0D, $0F의 루틴들이 부른다
; 화면 위치 뒤에 그 줄의 색이 1바이트 들어 있다. 비트 7이 서 있으면 빈칸으로 지운다.
task_print_color_msg:
        ; 731F LDX #color_msg_table ; 색이 든 메시지 표
        ldx #<(color_msg_table)
        stx z:rX
        ldx #>(color_msg_table)
        stx z:rX+1
        ; 7322 LSLB  ; 번호 x 2, 비트 7은 캐리로
        asl z:rB
        ; 7323 BCS cmsg_erase ; 비트 7: 지우기
        bcs cmsg_erase
        ; 7325 LDU B,X ; 메시지의 시작
        ldy z:rB
        lda (rX),y
        sta z:rU+1
        iny
        lda (rX),y
        sta z:rU
cmsg_new_pos:
        ; 7327 LDX ,U++ ; 화면 위치
        lda (rU)
        sta z:rX+1
        ldy #1
        lda (rU),y
        sta z:rX
        inc z:rU
        bne L152_
        inc z:rU+1
L152_:
        inc z:rU
        bne L153_
        inc z:rU+1
L153_:
        ; 7329 LDB ,U+ ; 이 줄의 색
        lda (rU)
        sta z:rB
        inc z:rU
        bne L154_
        inc z:rU+1
L154_:
cmsg_next_char:
        ; 732B LDA ,U+ ; 글자 하나
        lda (rU)
        inc z:rU
        bne L155_
        inc z:rU+1
L155_:
        tax
        ; 732D BEQ cmsg_advance ; 0 = 건너뛰기
        beq cmsg_advance
        ; 732F CMPA #$3F ; '?' = 끝
        cmp #$3F
        ; 7331 BEQ cmsg_done
        beq cmsg_done
        ; 7333 CMPA #$2F ; '/' = 새 위치와 색
        cmp #$2F
        ; 7335 BEQ cmsg_new_pos
        beq cmsg_new_pos
        ; 7337 SUBA #$30 ; 글자 코드 - $30 = 타일 번호
        sec
        sbc #$30
        ; 7339 STA ,X ; 타일
        jsr vstA_X0
        ; 733B STB >-$400,X ; 색
        ldx #$00
        ldy #$FC
        jsr vstB_X
cmsg_advance:
        ; 733F LEAX <$20,X ; 오른쪽 칸
        tay
        clc
        lda z:rX
        adc #32
        sta z:rX
        bcc L156_
        inc z:rX+1
L156_:
        tya
        ; 7342 BRA cmsg_next_char
        bra cmsg_next_char
cmsg_done:
        ; 7344 RTS
        rts
cmsg_erase:
        ; 7345 LDU B,X ; 지울 메시지
        ldy z:rB
        lda (rX),y
        sta z:rU+1
        iny
        lda (rX),y
        sta z:rU
cmsg_erase_pos:
        ; 7347 LDX ,U++ ; 화면 위치
        lda (rU)
        sta z:rX+1
        ldy #1
        lda (rU),y
        sta z:rX
        inc z:rU
        bne L157_
        inc z:rU+1
L157_:
        inc z:rU
        bne L158_
        inc z:rU+1
L158_:
        ; 7349 LDB ,U+ ; 색
        lda (rU)
        sta z:rB
        inc z:rU
        bne L159_
        inc z:rU+1
L159_:
cmsg_erase_char:
        ; 734B LDA ,U+ ; 글자 수를 세기 위해서만 읽는다
        lda (rU)
        inc z:rU
        bne L160_
        inc z:rU+1
L160_:
        tax
        ; 734D BEQ cmsg_erase_adv
        beq cmsg_erase_adv
        ; 734F CMPA #$3F ; '?' = 끝
        cmp #$3F
        ; 7351 BEQ cmsg_done
        beq cmsg_done
        ; 7353 CMPA #$2F ; '/' = 새 위치와 색
        cmp #$2F
        ; 7355 BEQ cmsg_erase_pos
        beq cmsg_erase_pos
        ; 7357 LDA #$10 ; 빈칸 타일
        lda #$10
        ; 7359 STA ,X
        jsr vstA_X0
        ; 735B STB >-$400,X ; 색
        ldx #$00
        ldy #$FC
        jsr vstB_X
cmsg_erase_adv:
        ; 735F LEAX <$20,X ; 오른쪽 칸
        tay
        clc
        lda z:rX
        adc #32
        sta z:rX
        bcc L161_
        inc z:rX+1
L161_:
        tya
        ; 7362 BRA cmsg_erase_char
        bra cmsg_erase_char

; ---- task_draw_room: 작업 8. 현재 방(stage)의 배경 전체를 VRAM과 색 RAM에 그린다 (B는 쓰지 않음)
; stage: 0 교실, 1 복도 1, 2 댄스 교실, 3 복도 2, 4 사물함실, 5 식당, 6 정원 (이름은 $D3BB 표의 메시지에서 확인).
; 복도(1, 3)는 화면 전체를 그대로, 나머지는 왼쪽 절반만 저장하고 오른쪽은 뒤집어 그린다. 데이터 형식은 room_frame 앞의 설명 참고.
task_draw_room:
        ; 7364 LDA <stage ; 복도인가?
        lda a:stage
        ; 7366 CMPA #$01 ; 복도 1
        cmp #$01
        ; 7368 LBEQ draw_hallway ; 화면 전체를 그리는 길로
        beq draw_hallway
        ; 736C CMPA #$03 ; 복도 2
        cmp #$03
        ; 736E LBEQ draw_hallway
        beq draw_hallway
        ; 7372 BRA draw_mirror_room ; 나머지는 대칭으로 그리는 방
        jmp draw_mirror_room
draw_hallway:
        ; 752E LDA <stage ; 어느 복도인가?
        lda a:stage
        ; 7530 CMPA #$01
        cmp #$01
        ; 7532 BNE hall2_color
        bne hall2_color
        ; 7534 LDA #$E0 ; 복도 1: 색 $E0
        lda #$E0
        ; 7536 BRA hall_draw
        bra hall_draw
hall2_color:
        ; 7538 LDA #$60 ; 복도 2: 색 $60. 비트 7이 달라 타일이 좌우로 뒤집힌다
        lda #$60
hall_draw:
        ; 753A STA <draw_attr_l ; 화면 전체를 한 색으로
        sta a:draw_attr_l
        ; 753C STA <draw_attr_r ; 두 자리가 같으므로 양쪽에 같은 값
        sta a:draw_attr_r
        ; 753E LDU #room_data_ptrs ; 방별 데이터 포인터 표
        ldx #<(room_data_ptrs)
        stx z:rU
        ldx #>(room_data_ptrs)
        stx z:rU+1
        ; 7541 LDA <stage ; 방 번호로
        lda a:stage
        ; 7543 LSLA
        asl a
        ; 7544 LDU A,U ; 28 x 28칸 데이터
        tay
        lda (rU),y
        sta z:rT
        iny
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
        ; 7546 LDY #blk_hallway ; 왼쪽과 오른쪽 시작이 같은 블록 설명
        ldx #<(blk_hallway)
        stx z:rY
        ldx #>(blk_hallway)
        stx z:rY+1
        ; 754A LBSR draw_block_pair ; 화면 전체를 그린다
        jsr draw_block_pair
        ; 754D JSR draw_status_box ; 위쪽 표시 상자
        jsr draw_status_box
        ; 7550 LDA <stage ; 스프라이트가 뒤로 숨을 칸
        lda a:stage
        ; 7552 CMPA #$01 ; 복도마다 자리가 다르다
        cmp #$01
        ; 7554 BNE hall2_front
        bne hall2_front
        ; 7556 LDU #col_hall1_front ; 복도 1에서 앞에 보일 자리
        ldx #<(col_hall1_front)
        stx z:rU
        ldx #>(col_hall1_front)
        stx z:rU+1
hall_front_cells:
        ; 7559 LDA #$04 ; 가로 4칸
        lda #$04
        ; 755B BSR set_front_row
        jsr set_front_row
        ; 755D CLR <task_busy ; 방 그리기 완료
        stz a:task_busy
        ; 755F RTS
        rts
hall2_front:
        ; 7560 LDU #col_hall2_front ; 복도 2
        ldx #<(col_hall2_front)
        stx z:rU
        ldx #>(col_hall2_front)
        stx z:rU+1
        ; 7563 BRA hall_front_cells
        bra hall_front_cells

; ---- draw_status_box: 화면 위쪽 가운데에 가로 11칸 x 세로 3칸의 상자 테두리를 그린다 (타일 $B5, 색 $D0)
; 안쪽 한 줄은 얻은 하트가 편지 글자로 바뀌어 채워지는 칸으로 보인다($8DA6 참고).
draw_status_box:
        ; 7374 LDU #scr_box_top ; 윗줄 왼쪽 끝
        ldx #<(scr_box_top)
        stx z:rU
        ldx #>(scr_box_top)
        stx z:rU+1
        ; 7377 LDD #$B5D0 ; 테두리 타일 $B5, 색 $D0 (스프라이트보다 앞)
        ldx #$D0
        stx z:rB
        lda #$B5
        ; 737A STA <<-1,U ; 왼쪽 옆면 한 칸
        ldx #$FF
        ldy #$FF
        jsr vstA_U
        ; 737C STA scr_box_right ; 오른쪽 옆면 한 칸
        ldx #$BD
        ldy #$3E
        jsr vstA_0
        ; 737F STB col_box_left ; 왼쪽 색
        ldx #$7D
        ldy #$39
        jsr vstB_0
        ; 7382 STB col_box_right ; 오른쪽 색
        ldx #$BD
        ldy #$3A
        jsr vstB_0
        ; 7385 BSR draw_box_row ; 윗줄 11칸
        jsr draw_box_row
        ; 7387 LDU #scr_box_bottom ; 아랫줄. 이어지는 루틴이 그린다
        ldx #<(scr_box_bottom)
        stx z:rU
        ldx #>(scr_box_bottom)
        stx z:rU+1

; ---- draw_box_row: U부터 오른쪽으로 테두리 타일 11칸을 그린다 (B = 색)
draw_box_row:
        ; 738A LDA #$0B ; 가로 11칸
        lda #$0B
        ; 738C STA <draw_cnt1
        sta a:draw_cnt1
        ; 738E LDA #$B5 ; 테두리 타일
        lda #$B5
box_row_cell:
        ; 7390 STA ,U ; 타일
        jsr vstA_U0
        ; 7392 STB >-$400,U ; 색
        ldx #$00
        ldy #$FC
        jsr vstB_U
        ; 7396 LEAU <$20,U ; 오른쪽 칸
        tay
        clc
        lda z:rU
        adc #32
        sta z:rU
        bcc L162_
        inc z:rU+1
L162_:
        tya
        ; 7399 DEC <draw_cnt1
        dec a:draw_cnt1
        ; 739B BNE box_row_cell
        bne box_row_cell
        ; 739D RTS
        rts
draw_mirror_room:
        ; 739E CLR heart_fly ; 방마다 새로 시작하는 게임 상태들을 지운다
        stz a:heart_fly
        ; 73A1 CLR item_taken
        stz a:item_taken
        ; 73A4 CLR heart_state
        stz a:heart_state
        ; 73A7 CLR letter_req
        stz a:letter_req
        ; 73AA LDB #$64 ; 얻은 하트가 날아갈 첫 글자 칸의 X좌표
        ldx #$64
        stx z:rB
        ; 73AC STB letter_x
        ldx z:rB
        stx a:letter_x
        ; 73AF CLR unused_28CE ; 읽는 곳이 없는 변수
        stz a:unused_28CE
        ; 73B2 LDU #garden_frame ; 정원의 바깥 틀 데이터
        ldx #<(garden_frame)
        stx z:rU
        ldx #>(garden_frame)
        stx z:rU+1
        ; 73B5 LDX #$C040 ; 색 $C0(왼쪽)/$40(오른쪽): 타일 0-255
        ldx #$40
        stx z:rX
        ldx #$C0
        stx z:rX+1
        ; 73B8 LDA <stage ; 정원인가?
        lda a:stage
        ; 73BA CMPA #$06
        cmp #$06
        ; 73BC BEQ draw_frame
        beq draw_frame
        ; 73BE LDU #room_frame ; 정원이 아니면 건물 안의 공통 틀
        ldx #<(room_frame)
        stx z:rU
        ldx #>(room_frame)
        stx z:rU+1
        ; 73C1 LDX #$E060 ; 색 $E0/$60: 타일 256-511
        ldx #$60
        stx z:rX
        ldx #$E0
        stx z:rX+1
draw_frame:
        ; 73C4 STX <draw_attr_l ; 왼쪽과 오른쪽의 색
        ldx z:rX
        stx a:draw_attr_l+1
        ldx z:rX+1
        stx a:draw_attr_l
        ; 73C6 LDY #blk_frame_sides ; 바깥 4열씩
        ldx #<(blk_frame_sides)
        stx z:rY
        ldx #>(blk_frame_sides)
        stx z:rY+1
        ; 73CA BSR draw_block_pair
        jsr draw_block_pair
        ; 73CC LDY #blk_frame_top ; 위쪽 벽의 남은 부분
        ldx #<(blk_frame_top)
        stx z:rY
        ldx #>(blk_frame_top)
        stx z:rY+1
        ; 73D0 BSR draw_block_pair ; 데이터 포인터 U는 이어진다
        jsr draw_block_pair
        ; 73D2 BRA draw_room_inside ; 이어서 방 안쪽을 그린다
        jmp draw_room_inside

; ---- draw_block_pair: U의 타일을 두 자리에 동시에 그린다 (Y = 8바이트 블록 설명)
; 설명: 세로 칸 수, 글자 열 수, 왼쪽 증분, 오른쪽 증분, 왼쪽 시작 VRAM, 오른쪽 시작 VRAM.
; 오른쪽 증분이 음수라서 오른쪽 그림은 화면 끝에서 가운데로 가며 그려져 거울상이 된다(색 비트 7로 타일도 뒤집음).
draw_block_pair:
        ; 73D4 LDX #blk_width ; 앞의 4바이트를 작업 변수로
        ldx #<(blk_width)
        stx z:rX
        ldx #>(blk_width)
        stx z:rX+1
        ; 73D7 LDA #$04 ; 크기와 증분
        lda #$04
blk_load:
        ; 73D9 LDB ,Y+ ; 한 바이트씩 옮긴다
        tax
        lda (rY)
        sta z:rB
        sax
        inc z:rY
        bne L163_
        inc z:rY+1
L163_:
        ; 73DB STB ,X+
        tax
        lda z:rB
        sta (rX)
        sax
        inc z:rX
        bne L164_
        inc z:rX+1
L164_:
        ; 73DD DECA
        dec a
        ; 73DE BNE blk_load
        bne blk_load
        ; 73E0 LDX ,Y++ ; 왼쪽 시작 위치
        lda (rY)
        sta z:rX+1
        ldy #1
        lda (rY),y
        sta z:rX
        inc z:rY
        bne L165_
        inc z:rY+1
L165_:
        inc z:rY
        bne L166_
        inc z:rY+1
L166_:
        ; 73E2 LDY ,Y ; 오른쪽 시작 위치
        lda (rY)
        sta z:rT
        ldy #1
        lda (rY),y
        sta z:rY
        lda z:rT
        sta z:rY+1
blk_column:
        ; 73E5 LDA <blk_width ; 이 열의 세로 칸 수
        lda a:blk_width
        ; 73E7 STA <draw_cnt1
        sta a:draw_cnt1
blk_cell:
        ; 73E9 LDA <draw_attr_l ; 왼쪽 색
        lda a:draw_attr_l
        ; 73EB STA >-$400,X ; 왼쪽 칸에
        ldx #$00
        ldy #$FC
        jsr vstA_X
        ; 73EF LDA <draw_attr_r ; 오른쪽 색
        lda a:draw_attr_r
        ; 73F1 STA >-$400,Y ; 오른쪽 칸에
        ldx #$00
        ldy #$FC
        jsr vstA_Y
        ; 73F5 LDB ,U+ ; 타일 하나를
        lda (rU)
        sta z:rB
        inc z:rU
        bne L167_
        inc z:rU+1
L167_:
        ; 73F7 STB ,X+ ; 왼쪽에 쓰고 위 칸으로
        jsr vstB_X0
        inc z:rX
        bne L168_
        inc z:rX+1
L168_:
        ; 73F9 STB ,Y+ ; 오른쪽에도 쓴다
        jsr vstB_Y0
        inc z:rY
        bne L169_
        inc z:rY+1
L169_:
        ; 73FB DEC <draw_cnt1
        dec a:draw_cnt1
        ; 73FD BNE blk_cell ; 한 열이 끝날 때까지
        bne blk_cell
        ; 73FF LDD <blk_skip ; 다음 열로 가는 증분
        ldx a:blk_skip+1
        stx z:rB
        lda a:blk_skip
        ; 7401 LEAX A,X ; 왼쪽은 오른쪽으로 한 열
        clx
        tay
        bpl L170_
        dex
L170_:
        clc
        adc z:rX
        sta z:rX
        txa
        adc z:rX+1
        sta z:rX+1
        ; 7403 LEAY B,Y ; 오른쪽은 왼쪽으로 한 열
        lda z:rB
        clx
        tay
        bpl L171_
        dex
L171_:
        clc
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        ; 7405 DEC <blk_columns
        dec a:blk_columns
        ; 7407 BNE blk_column ; 열 수만큼
        bne blk_column
        ; 7409 RTS
        rts
draw_room_inside:
        ; 740A LDA <stage ; 정원에는 벽이 없다
        lda a:stage
        ; 740C CMPA #$06
        cmp #$06
        ; 740E BEQ room_pick_colors ; 정원이면 건너뛴다
        beq room_pick_colors
        ; 7410 LDD #$3736 ; 위쪽 벽 두 칸을 다른 타일로 바꿔 좌우 대칭을 깬다
        ldx #$36
        stx z:rB
        lda #$37
        ; 7413 STA scr_wall_fix1 ; 오른쪽 벽의 한 칸
        ldx #$D7
        ldy #$3E
        jsr vstA_0
        ; 7416 STB scr_wall_fix2 ; 두 칸 오른쪽
        ldx #$17
        ldy #$3F
        jsr vstB_0
room_pick_colors:
        ; 7419 LDU #room_data_ptrs ; 방별 안쪽 데이터 포인터 표
        ldx #<(room_data_ptrs)
        stx z:rU
        ldx #>(room_data_ptrs)
        stx z:rU+1
        ; 741C LDA <stage ; 교실과
        lda a:stage
        ; 741E BEQ room_high_tiles
        beq room_high_tiles
        ; 7420 CMPA #$02 ; 댄스 교실은 타일 256-511을 쓴다
        cmp #$02
        ; 7422 BEQ room_high_tiles
        beq room_high_tiles
        ; 7424 LDX #$C040 ; 사물함실, 식당, 정원은 타일 0-255
        ldx #$40
        stx z:rX
        ldx #$C0
        stx z:rX+1
        ; 7427 BRA room_draw_blocks
        bra room_draw_blocks
room_high_tiles:
        ; 7429 LDX #$E060 ; 색 $E0/$60: 타일 256-511
        ldx #$60
        stx z:rX
        ldx #$E0
        stx z:rX+1
room_draw_blocks:
        ; 742C STX <draw_attr_l ; 왼쪽과 오른쪽의 색
        ldx z:rX
        stx a:draw_attr_l+1
        ldx z:rX+1
        stx a:draw_attr_l
        ; 742E LDA <stage ; 방 번호로
        lda a:stage
        ; 7430 LSLA
        asl a
        ; 7431 LDU A,U ; 안쪽 데이터를 고른다
        tay
        lda (rU),y
        sta z:rT
        iny
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
        ; 7433 LDY #blk_inside_sides ; 옆쪽 4열씩
        ldx #<(blk_inside_sides)
        stx z:rY
        ldx #>(blk_inside_sides)
        stx z:rY+1
        ; 7437 JSR draw_block_pair
        jsr draw_block_pair
        ; 743A LDY #blk_inside_mid ; 가운데 6열씩
        ldx #<(blk_inside_mid)
        stx z:rY
        ldx #>(blk_inside_mid)
        stx z:rY+1
        ; 743E JSR draw_block_pair ; 두 블록의 데이터는 이어져 있다
        jsr draw_block_pair
        ; 7441 LDA <stage ; 교실인가?
        lda a:stage
        ; 7443 BNE room_check_locker
        bne room_check_locker
        ; 7445 JSR draw_status_box ; 위쪽 표시 상자
        jsr draw_status_box
        ; 7448 LDX #scr_class_board ; 앞쪽 벽 가운데의 판
        ldx #<(scr_class_board)
        stx z:rX
        ldx #>(scr_class_board)
        stx z:rX+1
        ; 744B LDU #class_board_tiles ; 그 위에 놓을 그림
        ldx #<(class_board_tiles)
        stx z:rU
        ldx #>(class_board_tiles)
        stx z:rU+1
        ; 744E LDA #$0C ; 타일 12개
        lda #$0C
        ; 7450 STA <draw_cnt1
        sta a:draw_cnt1
board_column:
        ; 7452 LDA #$02 ; 세로 2칸씩
        lda #$02
        ; 7454 STA <draw_cnt2
        sta a:draw_cnt2
board_cell:
        ; 7456 LDB #$C0 ; 타일 0-255, 좌우를 바로 세우는 색 $C0
        ldx #$C0
        stx z:rB
        ; 7458 STB >-$400,X ; 색
        ldx #$00
        ldy #$FC
        jsr vstB_X
        ; 745C LDA ,U+ ; 타일
        lda (rU)
        inc z:rU
        bne L172_
        inc z:rU+1
L172_:
        ; 745E STA ,X+
        jsr vstA_X0
        inc z:rX
        bne L173_
        inc z:rX+1
L173_:
        ; 7460 DEC <draw_cnt1 ; 12개를 다 썼으면 끝
        dec a:draw_cnt1
        ; 7462 BEQ board_done
        beq board_done
        ; 7464 DEC <draw_cnt2 ; 이 열의 두 번째 칸
        dec a:draw_cnt2
        ; 7466 BNE board_cell
        bne board_cell
        ; 7468 LEAX <$1E,X ; 오른쪽 열로
        tay
        clc
        lda z:rX
        adc #30
        sta z:rX
        bcc L174_
        inc z:rX+1
L174_:
        tya
        ; 746B BRA board_column
        bra board_column
board_done:
        ; 746D CLR <task_busy ; 방 그리기 완료
        stz a:task_busy
        ; 746F RTS
        rts
room_check_locker:
        ; 7470 LDA <stage ; 사물함실인가?
        lda a:stage
        ; 7472 CMPA #$04
        cmp #$04
        ; 7474 LBNE room_check_diner
        bne room_check_diner
        ; 7478 JSR draw_status_box ; 위쪽 표시 상자
        jsr draw_status_box
        ; 747B LDU #vram_item4_0 ; 왼쪽 물건
        ldx #<(vram_item4_0)
        stx z:rU
        ldx #>(vram_item4_0)
        stx z:rU+1
        ; 747E BSR draw_locker_item
        jsr draw_locker_item
        ; 7480 LDU #vram_item4_2 ; 가운데 물건
        ldx #<(vram_item4_2)
        stx z:rU
        ldx #>(vram_item4_2)
        stx z:rU+1
        ; 7483 BSR draw_locker_item
        jsr draw_locker_item
        ; 7485 LDU #vram_item4_1 ; 오른쪽 물건
        ldx #<(vram_item4_1)
        stx z:rU
        ldx #>(vram_item4_1)
        stx z:rU+1
        ; 7488 BSR draw_locker_item
        jsr draw_locker_item
        ; 748A BRA locker_front_cells ; 이어서 앞에 보일 칸을 정한다
        jmp locker_front_cells
room_check_diner:
        ; 74F9 LDA <stage ; 식당인가?
        lda a:stage
        ; 74FB CMPA #$05
        cmp #$05
        ; 74FD BNE room_plain_done
        bne room_plain_done
        ; 74FF JSR draw_status_box ; 위쪽 표시 상자
        jsr draw_status_box
        ; 7502 LDU #vram_item5_0 ; 왼쪽 식탁 위
        ldx #<(vram_item5_0)
        stx z:rU
        ldx #>(vram_item5_0)
        stx z:rU+1
        ; 7505 BSR draw_diner_item
        jsr draw_diner_item
        ; 7507 LDU #vram_item5_2 ; 가운데 식탁 위
        ldx #<(vram_item5_2)
        stx z:rU
        ldx #>(vram_item5_2)
        stx z:rU+1
        ; 750A BSR draw_diner_item
        jsr draw_diner_item
        ; 750C LDU #vram_item5_1 ; 오른쪽 식탁 위
        ldx #<(vram_item5_1)
        stx z:rU
        ldx #>(vram_item5_1)
        stx z:rU+1
        ; 750F BSR draw_diner_item
        jsr draw_diner_item
        ; 7511 CLR <task_busy ; 방 그리기 완료
        stz a:task_busy
        ; 7513 RTS
        rts
room_plain_done:
        ; 7528 JSR draw_status_box ; 댄스 교실과 정원은 표시 상자만 더한다
        jsr draw_status_box
        ; 752B CLR <task_busy ; 방 그리기 완료
        stz a:task_busy
        ; 752D RTS
        rts

; ---- draw_locker_item: 사물함실의 2x2 물건을 U에 그린다. 두 번째 방문부터 좌우 대칭인 그림으로 바뀐다
draw_locker_item:
        ; 748C LDX #locker_item_later ; 두 번째부터 쓰는 타일
        ldx #<(locker_item_later)
        stx z:rX
        ldx #>(locker_item_later)
        stx z:rX+1
        ; 748F LDY #locker_color_later ; 두 번째부터 쓰는 색
        ldx #<(locker_color_later)
        stx z:rY
        ldx #>(locker_color_later)
        stx z:rY+1
        ; 7493 LDA <visits_stage4 ; 사물함실에 들어온 횟수
        lda a:visits_stage4
        ; 7495 CMPA #$01 ; 처음인가?
        cmp #$01
        ; 7497 BHI draw_2x2
        beq L175_
        bcs draw_2x2
L175_:
        ; 7499 LDX #locker_item_first ; 처음에 쓰는 타일
        ldx #<(locker_item_first)
        stx z:rX
        ldx #>(locker_item_first)
        stx z:rX+1
        ; 749C LDY #locker_color_first ; 처음에 쓰는 색
        ldx #<(locker_color_first)
        stx z:rY
        ldx #>(locker_color_first)
        stx z:rY+1

; ---- draw_2x2: 타일(X)과 색(Y)을 2x2칸으로 U에 그린다
draw_2x2:
        ; 74A0 LDA #$02 ; 글자 열 2개
        lda #$02
        ; 74A2 STA <draw_cnt1
        sta a:draw_cnt1
d2x2_column:
        ; 74A4 LDA #$02 ; 한 열은 세로 2칸
        lda #$02
        ; 74A6 STA <draw_cnt2
        sta a:draw_cnt2
d2x2_cell:
        ; 74A8 LDA ,Y+ ; 색
        lda (rY)
        inc z:rY
        bne L176_
        inc z:rY+1
L176_:
        ; 74AA STA >-$400,U
        ldx #$00
        ldy #$FC
        jsr vstA_U
        ; 74AE LDA ,X+ ; 타일
        lda (rX)
        inc z:rX
        bne L177_
        inc z:rX+1
L177_:
        ; 74B0 STA ,U+
        jsr vstA_U0
        inc z:rU
        bne L178_
        inc z:rU+1
L178_:
        ; 74B2 DEC <draw_cnt2
        dec a:draw_cnt2
        ; 74B4 BNE d2x2_cell
        bne d2x2_cell
        ; 74B6 LEAU <$1E,U ; 오른쪽 열의 아래 칸으로
        tay
        clc
        lda z:rU
        adc #30
        sta z:rU
        bcc L179_
        inc z:rU+1
L179_:
        tya
        ; 74B9 DEC <draw_cnt1
        dec a:draw_cnt1
        ; 74BB BNE d2x2_column ; 두 열 모두
        bne d2x2_column
        ; 74BD RTS
        rts
locker_front_cells:
        ; 74BE LDU #col_locker1 ; 스프라이트가 뒤로 숨을 칸들을 정한다
        ldx #<(col_locker1)
        stx z:rU
        ldx #>(col_locker1)
        stx z:rU+1
        ; 74C1 LDA #$06 ; 가로 6칸
        lda #$06
        ; 74C3 BSR set_front_row
        jsr set_front_row
        ; 74C5 LDU #col_locker2 ; 오른쪽의 같은 높이
        ldx #<(col_locker2)
        stx z:rU
        ldx #>(col_locker2)
        stx z:rU+1
        ; 74C8 LDA #$06 ; 가로 6칸
        lda #$06
        ; 74CA BSR set_front_row
        jsr set_front_row
        ; 74CC LDU #col_locker3 ; 가운데 높이의 왼쪽
        ldx #<(col_locker3)
        stx z:rU
        ldx #>(col_locker3)
        stx z:rU+1
        ; 74CF LDA #$04 ; 가로 4칸
        lda #$04
        ; 74D1 BSR set_front_row
        jsr set_front_row
        ; 74D3 LDU #col_locker4 ; 가운데 높이의 오른쪽
        ldx #<(col_locker4)
        stx z:rU
        ldx #>(col_locker4)
        stx z:rU+1
        ; 74D6 LDA #$04 ; 가로 4칸
        lda #$04
        ; 74D8 BSR set_front_row
        jsr set_front_row
        ; 74DA LDA <loops_done ; 첫 회인가?
        lda a:loops_done
        ; 74DC BEQ locker_done ; 첫 회에는 가운데 물건을 남긴다
        beq locker_done
        ; 74DE LDX #scr_locker_mid ; 두 번째 회부터는
        ldx #<(scr_locker_mid)
        stx z:rX
        ldx #>(scr_locker_mid)
        stx z:rX+1
        ; 74E1 LDD #$EAEA ; 바닥 타일 $EA로 덮어 없앤다
        ldx #$EA
        stx z:rB
        lda #$EA
        ; 74E4 STD ,X
        jsr vstD_X0
        ; 74E6 STD <$20,X ; 오른쪽 두 칸도
        ldx #$20
        ldy #$00
        jsr vstD_X
locker_done:
        ; 74E9 CLR <task_busy ; 방 그리기 완료
        stz a:task_busy
        ; 74EB RTS
        rts

; ---- set_front_row: U의 색 칸부터 오른쪽으로 A칸을 스프라이트보다 앞에 보이게 한다
; 첫 칸의 색을 읽어 비트 4를 세운 값을 모든 칸에 쓴다(같은 속성이라고 가정).
set_front_row:
        ; 74EC LDB ,U ; 첫 칸의 색 속성
        tax
        lda (rU)
        sta z:rB
        sax
        ; 74EE ORB #$10 ; 비트 4 = 스프라이트보다 앞
        tax
        lda z:rB
        ora #$10
        sta z:rB
        sax
front_row_cell:
        ; 74F0 STB ,U
        jsr vstB_U0
        ; 74F2 LEAU <$20,U ; 오른쪽 칸
        tay
        clc
        lda z:rU
        adc #32
        sta z:rU
        bcc L180_
        inc z:rU+1
L180_:
        tya
        ; 74F5 DECA
        dec a
        ; 74F6 BNE front_row_cell ; A칸
        bne front_row_cell
        ; 74F8 RTS
        rts

; ---- draw_diner_item: 식당 식탁 위의 2x2 물건을 U에 그린다. 두 번째 방문부터 타일이 바뀐다
draw_diner_item:
        ; 7514 LDX #diner_item_later ; 두 번째부터 쓰는 타일
        ldx #<(diner_item_later)
        stx z:rX
        ldx #>(diner_item_later)
        stx z:rX+1
        ; 7517 LDA <visits_room5 ; 식당에 들어온 횟수
        lda a:visits_room5
        ; 7519 CMPA #$01 ; 처음인가?
        cmp #$01
        ; 751B BHI diner_item_go
        beq L181_
        bcs diner_item_go
L181_:
        ; 751D LDX #diner_item_first ; 처음에 쓰는 타일
        ldx #<(diner_item_first)
        stx z:rX
        ldx #>(diner_item_first)
        stx z:rX+1
diner_item_go:
        ; 7520 LDY #diner_item_colors ; 왼쪽 반과 오른쪽 반을 서로 뒤집는 색
        ldx #<(diner_item_colors)
        stx z:rY
        ldx #>(diner_item_colors)
        stx z:rY+1
        ; 7524 JSR draw_2x2 ; 2x2칸으로 그린다
        jsr draw_2x2
        ; 7527 RTS
        rts

; ---- task_show_lives: 작업 9와 $0B. 남은 마이키 수를 점수 아래에 그린다
; 지금 쓰는 한 명을 뺀 수를 2x2 아이콘으로 네 개까지 그리고, 다섯부터는 아이콘 하나와 숫자로 쓴다.
task_show_lives:
        ; 7565 LDX #scr_lives ; 표시 자리
        ldx #<(scr_lives)
        stx z:rX
        ldx #>(scr_lives)
        stx z:rX+1
        ; 7568 LDB #$08 ; 가로 8칸
        ldx #$08
        stx z:rB
        ; 756A PSHS B ; 횟수를 스택에 둔다
        ldx z:rB
        phx
        ; 756C LDD #$1010 ; 빈칸 두 개
        ldx #$10
        stx z:rB
        lda #$10
lives_clear:
        ; 756F STD ,X ; 세로 두 칸을 비운다
        jsr vstD_X0
        ; 7571 LEAX <$20,X ; 오른쪽 열
        tay
        clc
        lda z:rX
        adc #32
        sta z:rX
        bcc L182_
        inc z:rX+1
L182_:
        tya
        ; 7574 DEC ,S
        tsx
        dec a:$2101+0,x
        ; 7576 BNE lives_clear ; 8열
        bne lives_clear
        ; 7578 LEAS <<1,S ; 스택 정리
        plx
        ; 757A LDB <player_state ; 남은 수 (지금 쓰는 한 명 포함)
        ldx a:player_state
        stx z:rB
        ; 757C CMPB #$01
        ldx z:rB
        cpx #$01
        ; 757E BLS lives_done ; 여분이 없으면 끝
        bcc lives_done
        beq lives_done
        ; 7580 DECB  ; 지금 쓰는 한 명을 뺀다
        dec z:rB
        ; 7581 CMPB #$04 ; 아이콘은 네 개까지
        ldx z:rB
        cpx #$04
        ; 7583 BHI lives_as_number ; 그보다 많으면 숫자로
        beq L183_
        bcs lives_as_number
L183_:
        ; 7585 PSHS B ; 그릴 아이콘 수
        ldx z:rB
        phx
        ; 7587 LDX #scr_lives
        ldx #<(scr_lives)
        stx z:rX
        ldx #>(scr_lives)
        stx z:rX+1
lives_icon_loop:
        ; 758A BSR draw_life_icon ; 아이콘 하나 (X는 오른쪽으로 진행)
        jsr draw_life_icon
        ; 758C DEC ,S
        tsx
        dec a:$2101+0,x
        ; 758E BNE lives_icon_loop ; 남은 수만큼
        bne lives_icon_loop
        ; 7590 PULS B,PC
        plx
        stx z:rB
        rts
lives_as_number:
        ; 7592 LDX #scr_lives ; 아이콘은 하나만
        ldx #<(scr_lives)
        stx z:rX
        ldx #>(scr_lives)
        stx z:rX+1
        ; 7595 BSR draw_life_icon
        jsr draw_life_icon
        ; 7597 LDA <num_color ; 숫자 색을 잠시 바꾼다
        lda a:num_color
        ; 7599 PSHS U,Y,A ; 원래 색과 레지스터 보관
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        pha
        ; 759B LDA #$C0 ; 표시 색 $C0
        lda #$C0
        ; 759D STA <num_color
        sta a:num_color
        ; 759F LDX #scr_lives_num ; 아이콘 오른쪽
        ldx #<(scr_lives_num)
        stx z:rX
        ldx #>(scr_lives_num)
        stx z:rX+1
        ; 75A2 LDB <player_state ; 남은 수에서
        ldx a:player_state
        stx z:rB
        ; 75A4 DECB  ; 지금 쓰는 한 명을 뺀 수
        dec z:rB
        ; 75A5 CLRA
        cla
        ; 75A6 JSR print_number ; 왼쪽 맞춤 숫자
        jsr print_number
        ; 75A9 PULS A,Y,U ; 숫자 색을 되돌린다
        pla
        plx
        stx z:rY+1
        plx
        stx z:rY
        ; 75AB STA <num_color
        sta a:num_color
lives_done:
        ; 75AD RTS
        rts

; ---- draw_life_icon: 2x2 아이콘 하나를 X에 그린다
draw_life_icon:
        ; 75AE LDD #$7464 ; 왼쪽 열 타일
        ldx #$64
        stx z:rB
        lda #$74
        ; 75B1 BSR put_tile_pair
        jsr put_tile_pair
        ; 75B3 LDD #$7565 ; 오른쪽 열 타일. 이어지는 코드가 쓴다
        ldx #$65
        stx z:rB
        lda #$75

; ---- put_tile_pair: 세로로 이웃한 두 칸에 A, B를 쓰고 오른쪽 열로 옮긴다
put_tile_pair:
        ; 75B6 STD ,X ; 아래 칸 A, 위 칸 B
        jsr vstD_X0
        ; 75B8 LEAX <$20,X ; 오른쪽 열
        tay
        clc
        lda z:rX
        adc #32
        sta z:rX
        bcc L184_
        inc z:rX+1
L184_:
        tya
        ; 75BB RTS
        rts

; ---- task_show_credit: 작업 $0A. "CREDIT n" 또는 "FREE PLAY"를 쓴다
task_show_credit:
        ; 75BC LDB #$04 ; 메시지 4 = "FREE PLAY"
        rts                     ; PC 엔진판: 언제나 무료이므로 FREE PLAY를 쓰지 않는다

; ---- task_show_step: 작업 $0C. "STEP n"과 방 이름을 쓴다 (n = loops_done + 1)
task_show_step:
        ; 75D1 LDB #$02 ; 메시지 2 = "STEP"
        ldx #$02
        stx z:rB
        ; 75D3 JSR task_print_color_msg
        jsr task_print_color_msg
        ; 75D6 LDX #scr_step_num ; 글자 오른쪽
        ldx #<(scr_step_num)
        stx z:rX
        ldx #>(scr_step_num)
        stx z:rX+1
        ; 75D9 LDA <num_color ; 숫자 색을 잠시 바꾼다
        lda a:num_color
        ; 75DB STA <draw_cnt1
        sta a:draw_cnt1
        ; 75DD LDA #$C0 ; 표시 색 $C0
        lda #$C0
        ; 75DF STA <num_color
        sta a:num_color
        ; 75E1 CLRA
        cla
        ; 75E2 LDB <loops_done ; 끝낸 회차 수
        ldx a:loops_done
        stx z:rB
        ; 75E4 ADDD #$0001 ; 1부터 세어 보여 준다
        tax
        clc
        lda z:rB
        adc #$01
        sta z:rB
        txa
        adc #$00
        ; 75E7 PSHS U,Y ; 숫자 출력이 레지스터를 바꾸므로 보관
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ; 75E9 JSR print_number ; 왼쪽 맞춤 숫자
        jsr print_number
        ; 75EC PULS Y,U
        plx
        stx z:rY+1
        plx
        stx z:rY
        ; 75EE LDB <stage ; 방 번호
        ldx a:stage
        stx z:rB
        ; 75F0 ADDB #$0A ; 메시지 $0A부터가 방 이름
        lda z:rB
        clc
        adc #$0A
        sta z:rB
        ; 75F2 JSR task_print_color_msg ; 방 이름
        jsr task_print_color_msg
        ; 75F5 LDA <draw_cnt1 ; 숫자 색을 되돌린다
        lda a:draw_cnt1
        ; 75F7 STA <num_color
        sta a:num_color
        ; 75F9 RTS
        rts

; ---- task_show_ranking: 작업 $0D. 순위표 5항목(이름, STEP, 점수)을 모두 쓴다
task_show_ranking:
        ; 75FA LDB #$01 ; 메시지 1 = 등수와 머리글
        ldx #$01
        stx z:rB
        ; 75FC JSR task_print_color_msg
        jsr task_print_color_msg
        ; 75FF LDB #$05 ; 메시지 5 = "SCORE RANKING"
        ldx #$05
        stx z:rB
        ; 7601 JSR task_print_color_msg
        jsr task_print_color_msg
        ; 7604 LDB #$05 ; 다섯 항목
        ldx #$05
        stx z:rB
        ; 7606 STB <draw_cnt1
        ldx z:rB
        stx a:draw_cnt1
        ; 7608 CLR <draw_cnt2 ; 항목 번호 0부터
        stz a:draw_cnt2
rank_loop:
        ; 760A LDA <draw_cnt2 ; 항목 번호 x 5
        lda a:draw_cnt2
        ; 760C LSLA
        asl a
        ; 760D LSLA
        asl a
        ; 760E ADDA <draw_cnt2 ; = 설명 표의 위치
        clc
        adc a:draw_cnt2
        ; 7610 LDY #rank_rows ; 항목별 설명 표
        ldx #<(rank_rows)
        stx z:rY
        ldx #>(rank_rows)
        stx z:rY+1
        ; 7614 LEAY A,Y
        clx
        tay
        bpl L185_
        dex
L185_:
        clc
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        ; 7616 LDU ,Y++ ; 순위 항목의 주소
        lda (rY)
        sta z:rU+1
        ldy #1
        lda (rY),y
        sta z:rU
        inc z:rY
        bne L186_
        inc z:rY+1
L186_:
        inc z:rY
        bne L187_
        inc z:rY+1
L187_:
        ; 7618 LDX ,Y++ ; 이름을 쓸 화면 위치
        lda (rY)
        sta z:rX+1
        ldy #1
        lda (rY),y
        sta z:rX
        inc z:rY
        bne L188_
        inc z:rY+1
L188_:
        inc z:rY
        bne L189_
        inc z:rY+1
L189_:
        ; 761A LDB ,Y ; 이 줄의 색
        lda (rY)
        sta z:rB
        ; 761C STB >-$400,X ; 이름 세 칸을 칠한다
        ldx #$00
        ldy #$FC
        jsr vstB_X
        ; 7620 STB >-$3E0,X
        ldx #$20
        ldy #$FC
        jsr vstB_X
        ; 7624 STB >-$3C0,X
        ldx #$40
        ldy #$FC
        jsr vstB_X
        ; 7628 LDA ,U+ ; 이름 첫 글자
        lda (rU)
        inc z:rU
        bne L190_
        inc z:rU+1
L190_:
        ; 762A STA ,X
        jsr vstA_X0
        ; 762C LDA ,U+ ; 둘째 글자
        lda (rU)
        inc z:rU
        bne L191_
        inc z:rU+1
L191_:
        ; 762E STA <$20,X
        ldx #$20
        ldy #$00
        jsr vstA_X
        ; 7631 LDA ,U+ ; 셋째 글자
        lda (rU)
        inc z:rU
        bne L192_
        inc z:rU+1
L192_:
        ; 7633 STA <$40,X
        ldx #$40
        ldy #$00
        jsr vstA_X
        ; 7636 LEAX >$80,X ; 이름에서 한 칸 띄운다
        tay
        clc
        lda z:rX
        adc #128
        sta z:rX
        bcc L193_
        inc z:rX+1
L193_:
        tya
        ; 763A BSR print_rank_step ; STEP 숫자 네 자리
        jsr print_rank_step
        ; 763C LEAX <$20,X ; 한 칸 띄우고
        tay
        clc
        lda z:rX
        adc #32
        sta z:rX
        bcc L194_
        inc z:rX+1
L194_:
        tya
        ; 763F JSR print_score8 ; 점수 여덟 자리
        jsr print_score8
        ; 7642 INC <draw_cnt2 ; 다음 항목
        inc a:draw_cnt2
        ; 7644 DEC <draw_cnt1
        dec a:draw_cnt1
        ; 7646 BNE rank_loop ; 다섯 번
        beq *+5
        jmp rank_loop
        ; 7648 RTS
        rts

; ---- task_show_bonus: 작업 $0F. 추가 마이키를 주는 점수를 안내한다 (제목 화면)
; dsw2의 보너스 설정에 따라 "1ST BONUS AFTER n PTS"와, 되풀이가 있으면 "AND BONUS EVERY n PTS"를 쓴다.
; 메시지의 글자 0 자리는 건너뛰므로 숫자를 먼저 써도 지워지지 않는다.
task_show_bonus:
        ; 76A7 TST <bonus_repeat ; 보너스가 되풀이되는 설정인가?
        ldx a:bonus_repeat
        ; 76A9 BNE bonus_show_both
        bne bonus_show_both
        ; 76AB LDX cmsg_bonus_first ; 메시지 6의 화면 위치
        ldx a:cmsg_bonus_first+1
        stx z:rX
        ldx a:cmsg_bonus_first
        stx z:rX+1
        ; 76AE LEAX >$1C0,X ; 14칸 오른쪽이 숫자 자리
        tay
        clc
        lda z:rX
        adc #<(448)
        sta z:rX
        lda z:rX+1
        adc #>(448)
        sta z:rX+1
        tya
        ; 76B2 LDU #draw_cnt1 ; 임시 숫자 4바이트
        ldx #<(draw_cnt1)
        stx z:rU
        ldx #>(draw_cnt1)
        stx z:rU+1
        ; 76B5 LDD <extend_first ; 첫 보너스 점수의 높은 네 자리
        ldx a:extend_first+1
        stx z:rB
        lda a:extend_first
        ; 76B7 STD <draw_cnt1
        sta a:draw_cnt1
        ldx z:rB
        stx a:draw_cnt1+1
        ; 76B9 CLR <draw_attr_l ; 낮은 네 자리는 0
        stz a:draw_attr_l
        ; 76BB CLR <draw_attr_r
        stz a:draw_attr_r
        ; 76BD LDB #$C0 ; 숫자 색
        ldx #$C0
        stx z:rB
        ; 76BF JSR print_score8 ; 여덟 자리로
        jsr print_score8
        ; 76C2 LDB #$06 ; 메시지 6 = "1ST BONUS AFTER ... PTS"
        ldx #$06
        stx z:rB
        ; 76C4 JSR task_print_color_msg
        jsr task_print_color_msg
        ; 76C7 RTS
        rts
bonus_show_both:
        ; 76C8 LDX cmsg_bonus_first ; 첫 보너스도 같은 자리에
        ldx a:cmsg_bonus_first+1
        stx z:rX
        ldx a:cmsg_bonus_first
        stx z:rX+1
        ; 76CB LEAX >$1C0,X ; 14칸 오른쪽
        tay
        clc
        lda z:rX
        adc #<(448)
        sta z:rX
        lda z:rX+1
        adc #>(448)
        sta z:rX+1
        tya
        ; 76CF LDU #draw_cnt1 ; 임시 숫자 4바이트
        ldx #<(draw_cnt1)
        stx z:rU
        ldx #>(draw_cnt1)
        stx z:rU+1
        ; 76D2 LDD <extend_first ; 첫 보너스 점수
        ldx a:extend_first+1
        stx z:rB
        lda a:extend_first
        ; 76D4 STD <draw_cnt1
        sta a:draw_cnt1
        ldx z:rB
        stx a:draw_cnt1+1
        ; 76D6 CLR <draw_attr_l ; 낮은 네 자리는 0
        stz a:draw_attr_l
        ; 76D8 CLR <draw_attr_r
        stz a:draw_attr_r
        ; 76DA LDB #$C0 ; 숫자 색
        ldx #$C0
        stx z:rB
        ; 76DC JSR print_score8
        jsr print_score8
        ; 76DF LDX cmsg_bonus_every ; 메시지 7의 화면 위치
        ldx a:cmsg_bonus_every+1
        stx z:rX
        ldx a:cmsg_bonus_every
        stx z:rX+1
        ; 76E2 LEAX >$1C0,X ; 14칸 오른쪽
        tay
        clc
        lda z:rX
        adc #<(448)
        sta z:rX
        lda z:rX+1
        adc #>(448)
        sta z:rX+1
        tya
        ; 76E6 LDU #draw_cnt1 ; 임시 숫자 4바이트
        ldx #<(draw_cnt1)
        stx z:rU
        ldx #>(draw_cnt1)
        stx z:rU+1
        ; 76E9 LDD <extend_step ; 보너스 간격의 높은 네 자리
        ldx a:extend_step+1
        stx z:rB
        lda a:extend_step
        ; 76EB STD <draw_cnt1
        sta a:draw_cnt1
        ldx z:rB
        stx a:draw_cnt1+1
        ; 76ED CLR <draw_attr_l ; 낮은 네 자리는 0
        stz a:draw_attr_l
        ; 76EF CLR <draw_attr_r
        stz a:draw_attr_r
        ; 76F1 LDB #$C0 ; 숫자 색
        ldx #$C0
        stx z:rB
        ; 76F3 JSR print_score8 ; 여덟 자리로
        jsr print_score8
        ; 76F6 LDB #$07 ; 메시지 7은 끝 표시가 없어 메시지 6까지 이어서 쓴다
        ldx #$07
        stx z:rB
        ; 76F8 JSR task_print_color_msg
        jsr task_print_color_msg
        ; 76FB RTS
        rts

; ---- task_calc_aim: 작업 $10. 물건을 목표로 날려 보낼 X, Y 속도를 구한다 (나눗셈이 느려서 IRQ 밖에서 계산)
; 입력: aim_from/aim_to 좌표와 거리, $3101 = 던져지는 객체(+$10). 결과는 객체의 X속도(+$0E)와 Y속도(+$10).
; 직선거리를 ((dx + dy)^2 - dx x dy) / (dx + dy)로 어림하고, 속도 = 거리 x 512 / 직선거리, 곧 한 프레임에 약 2픽셀이다.
task_calc_aim:
        ; 76FC LDX aim_shot ; 속도를 받을 객체
        ldx a:aim_shot+1
        stx z:rX
        ldx a:aim_shot
        stx z:rX+1
        ; 76FF LDD aim_dx ; A = 가로 거리, B = 세로 거리
        ldx a:aim_dx+1
        stx z:rB
        lda a:aim_dx
        ; 7702 ADDA aim_dy ; 두 거리의 합
        clc
        adc a:aim_dy
        ; 7705 STA aim_sum ; 나중에 제수로 쓴다
        sta a:aim_sum
        ; 7708 LDA aim_dx ; 가로 거리 x 세로 거리
        lda a:aim_dx
        ; 770B MUL
        jsr mul8
        ; 770C STD aim_product ; 곱을 보관
        sta a:aim_product
        ldx z:rB
        stx a:aim_product+1
        ; 770F LDA aim_sum ; 합의 제곱
        lda a:aim_sum
        ; 7712 LDB aim_sum
        ldx a:aim_sum
        stx z:rB
        ; 7715 MUL
        jsr mul8
        ; 7716 SUBD aim_product ; 제곱에서 곱을 뺀다
        tax
        sec
        lda z:rB
        sbc a:aim_product+1
        sta z:rB
        txa
        sbc a:aim_product
        ; 7719 TFR D,U ; 피제수
        ldx z:rB
        stx z:rU
        sta z:rU+1
        ; 771B CLRA  ; 제수 = 거리의 합
        cla
        ; 771C LDB aim_sum
        ldx a:aim_sum
        stx z:rB
        ; 771F JSR divide16 ; 직선거리의 근삿값
        jsr divide16
        ; 7722 STD aim_length ; 두 속도 계산에 함께 쓴다
        sta a:aim_length
        ldx z:rB
        stx a:aim_length+1
        ; 7725 CLRB  ; 가로 거리 x 512
        stz z:rB
        ; 7726 LDA aim_dx
        lda a:aim_dx
        ; 7729 LSLA  ; 256배한 값을 다시 2배
        asl a
        ; 772A TFR D,U ; 피제수
        ldx z:rB
        stx z:rU
        sta z:rU+1
        ; 772C LDD aim_length ; 직선거리로 나눈다
        ldx a:aim_length+1
        stx z:rB
        lda a:aim_length
        ; 772F JSR divide16
        jsr divide16
        ; 7732 STD <<-2,X ; X속도(8.8 고정 소수점)의 크기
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
        ; 7734 CLRB  ; 세로 거리 x 512
        stz z:rB
        ; 7735 LDA aim_dy
        lda a:aim_dy
        ; 7738 LSLA  ; 256배한 값을 다시 2배
        asl a
        ; 7739 TFR D,U ; 피제수
        ldx z:rB
        stx z:rU
        sta z:rU+1
        ; 773B LDD aim_length ; 직선거리로 나눈다
        ldx a:aim_length+1
        stx z:rB
        lda a:aim_length
        ; 773E JSR divide16
        jsr divide16
        ; 7741 STD ,X ; Y속도의 크기
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
        ; 7743 LDA aim_to_x ; 목표가 오른쪽에 있으면
        lda a:aim_to_x
        ; 7746 CMPA aim_from_x
        cmp a:aim_from_x
        ; 7749 BHI aim_fix_y ; 양수 그대로
        beq L195_
        bcs aim_fix_y
L195_:
        ; 774B LDD <<-2,X ; 왼쪽이면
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
        ; 774D COMA  ; 부호를 바꾼다
        eor #$FF
        ; 774E COMB
        tax
        lda z:rB
        eor #$FF
        sta z:rB
        sax
        ; 774F ADDD #$0001
        tax
        clc
        lda z:rB
        adc #$01
        sta z:rB
        txa
        adc #$00
        ; 7752 STD <<-2,X ; 왼쪽으로 가는 속도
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
aim_fix_y:
        ; 7754 LDA aim_to_y ; 목표가 위에 있으면
        lda a:aim_to_y
        ; 7757 CMPA aim_from_y
        cmp a:aim_from_y
        ; 775A BHI aim_done ; 양수 그대로
        beq L196_
        bcs aim_done
L196_:
        ; 775C LDD ,X ; 아래이면
        ldy #1
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; 775E COMA  ; 부호를 바꾼다
        eor #$FF
        ; 775F COMB
        tax
        lda z:rB
        eor #$FF
        sta z:rB
        sax
        ; 7760 ADDD #$0001
        tax
        clc
        lda z:rB
        adc #$01
        sta z:rB
        txa
        adc #$00
        ; 7763 STD ,X ; 아래로 가는 속도
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
aim_done:
        ; 7765 CLR <task_busy ; 기다리는 IRQ 쪽에 계산이 끝났음을 알린다
        stz a:task_busy
        ; 7767 RTS
        rts

; ---- divide16: U를 D로 나눈 몫을 D로 돌려준다 (부호 없는 16비트, 제수가 0이면 0)
; 제수를 맨 위 비트까지 밀어 올린 뒤 한 자리씩 내리며 빼는 나눗셈이다.
divide16:
        ; 7768 CMPD #$0000 ; 0으로 나누기는
        cmp #$00
        bne L197_
        ldx z:rB
        cpx #$00
L197_:
        ; 776C BEQ task_nothing ; 0을 돌려주고 끝낸다
        beq task_nothing
        ; 776E CLR div_bits ; 자리 수
        stz a:div_bits
        ; 7771 CLR div_quot ; 몫의 높은 바이트
        stz a:div_quot
div_normalize:
        ; 7774 INC div_bits ; 제수를 밀어 올린 횟수
        inc a:div_bits
        ; 7777 LSLB  ; 16비트 왼쪽 밀기
        asl z:rB
        ; 7778 ROLA
        rol a
        ; 7779 BCC div_normalize ; 맨 위 비트가 넘칠 때까지
        bcc div_normalize
        ; 777B RORA  ; 넘친 비트를 한 칸 되돌린다
        ror a
        ; 777C RORB
        ror z:rB
        ; 777D STD div_den ; 맨 위로 맞춘 제수
        sta a:div_den
        ldx z:rB
        stx a:div_den+1
        ; 7780 TFR U,D ; 피제수
        ldx z:rU
        stx z:rB
        lda z:rU+1
        ; 7782 CLR div_quot_lo ; 몫의 낮은 바이트
        stz a:div_quot_lo
div_step:
        ; 7785 LSL div_quot_lo ; 몫을 한 자리 올린다
        asl a:div_quot_lo
        ; 7788 ROL div_quot ; 높은 바이트까지
        rol a:div_quot
        ; 778B CMPD div_den ; 뺄 수 있나?
        cmp a:div_den
        bne L198_
        ldx z:rB
        cpx a:div_den+1
L198_:
        ; 778F BCS div_next ; 없으면 이 자리는 0
        bcc div_next
        ; 7791 SUBD div_den ; 나머지에서 뺀다
        tax
        sec
        lda z:rB
        sbc a:div_den+1
        sta z:rB
        txa
        sbc a:div_den
        ; 7794 INC div_quot_lo ; 이 자리는 1
        inc a:div_quot_lo
div_next:
        ; 7797 DEC div_bits ; 남은 자리
        dec a:div_bits
        ; 779A BEQ div_result
        beq div_result
        ; 779C LSR div_den ; 제수를 한 자리 내린다
        lsr a:div_den
        ; 779F ROR div_den_lo ; 낮은 바이트까지
        ror a:div_den_lo
        ; 77A2 BRA div_step
        bra div_step
div_result:
        ; 77A4 LDD div_quot ; 몫
        ldx a:div_quot+1
        stx z:rB
        lda a:div_quot

; ---- task_nothing: 작업 $0E. 아무 일도 하지 않는다 (나눗셈의 RTS를 함께 쓴다)
task_nothing:
        ; 77A7 RTS
        rts
