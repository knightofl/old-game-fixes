; CODE3: 아케이드 코드 C72D - C9AB 를 옮긴 것(원본: src/main/map_draw.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 적 위치의 맵을 바꾼다(파괴된 포, 열린 벽 ...): 한 층의 타일과 색, 그리고 블록 종류. 입력: X = 적 기록.
; FB36 (적 종류 -$0F 순서): b7 = 칩 2, b0-6 = FC94 의 기록: y 오프셋, x 오프셋, 세로 블록 수, 가로 블록 수, 블록 번호의 포인터
; (뱅크 5 또는 고정 ROM), 열 단위로 저장됨. X는 유지, A, B, Y, U는 변경.
; 실행된 적 없음: 블록 400 이상(목록에 하나도 없음)과 고리 가장자리의 되돌림(그곳에 놓인 교체 그림이 없었음).
map_replace_blocks:
        ; C72D LDU #enemy_replacements
        ldx #<(enemy_replacements)
        stx z:rU
        ldx #>(enemy_replacements)
        stx z:rU+1
        ; C730 LDA <<-$0F,X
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
        ; C732 LDB A,U ; 어느 교체인지
        tay
        lda (rU),y
        sta z:rB
        ; C734 STB repl_index
        ldx z:rB
        stx a:repl_index
        ; C737 ANDB #$7F
        lda z:rB
        and #$7F
        sta z:rB
        ; C739 LDU #map_replacements
        ldx #<(map_replacements)
        stx z:rU
        ldx #>(map_replacements)
        stx z:rU+1
        ; C73C LDA #$06 ; 기록마다 6바이트
        lda #$06
        ; C73E MUL
        jsr mul8
        ; C73F LEAU D,U
        tax
        clc
        lda z:rB
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
        ; C741 LDD <<2,U ; 블록 단위의 높이와 폭
        ldy #3
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; C743 STD <repl_rows
        sta z:repl_rows
        ldx z:rB
        stx z:repl_rows+1
        ; C745 LDD ,U ; 적 중심에서의 오프셋
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; C747 ADDA <<-$0C,X ; y
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        clc
        adc (rP)
        ; C749 ADDB <<-$0A,X ; x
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
        clc
        adc (rP)
        sta z:rB
        sax
        ; C74B LDY <<4,U ; 블록 번호
        tax
        ldy #4
        lda (rU),y
        sta z:rY+1
        iny
        lda (rU),y
        sta z:rY
        sax
        ; C74E STY <tmpaa
        ldx z:rY
        stx z:tmpaa+1
        ldx z:rY+1
        stx z:tmpaa
        ; C751 LDU #K1_TILE_A ; 층
        ldx #<(K1_TILE_A)
        stx z:rU
        ldx #>(K1_TILE_A)
        stx z:rU+1
        ; C754 TST repl_index
        ldx a:repl_index
        ; C757 BPL loc_C75C
        bpl loc_C75C
        ; C759 LDU #K2_TILE_A
        ldx #<(K2_TILE_A)
        stx z:rU
        ldx #>(K2_TILE_A)
        stx z:rU+1
loc_C75C:
        ; C75C LEAU >$0400,U ; 층의 끝
        tay
        clc
        lda z:rU
        adc #<(1024)
        sta z:rU
        lda z:rU+1
        adc #>(1024)
        sta z:rU+1
        tya
        ; C760 STU repl_layer_end
        ldx z:rU
        stx a:repl_layer_end+1
        ldx z:rU+1
        stx a:repl_layer_end
        ; C763 LEAU >-$400,U ; 처음부터 다시
        tay
        clc
        lda z:rU
        adc #<(-1024)
        sta z:rU
        lda z:rU+1
        adc #>(-1024)
        sta z:rU+1
        tya
        ; C767 JSR map_cell_at ; U = 왼쪽 위 모서리의 타일
        jsr far_s_map_cell_at
        ; C76A STX <tmp_ae ; 적 포인터 보존
        ldx z:rX
        stx z:tmp_ae+1
        ldx z:rX+1
        stx z:tmp_ae
        ; C76C LEAX ,U
        ldx z:rU
        stx z:rX
        ldx z:rU+1
        stx z:rX+1
        ; C76E STX <tmpac ; 둘째 단계의 시작 위치
        ldx z:rX
        stx z:tmpac+1
        ldx z:rX+1
        stx z:tmpac
        ; C770 LDY <tmpaa
        jsr bg_replace
        bra cf_C810
cf_C810:
        ; C810 LDY <tmpaa ; 둘째 단계: 종류
        ldx z:tmpaa+1
        stx z:rY
        ldx z:tmpaa
        stx z:rY+1
        ; C813 LDX <tmpac
        ldx z:tmpac+1
        stx z:rX
        ldx z:tmpac
        stx z:rX+1
        ; C815 LEAX >$2400,X ; 타일 RAM + 2400 = 종류 맵
        tax
        clc
        lda z:rX
        adc #<(-7680)
        sta z:rX
        lda z:rX+1
        adc #>(-7680)
        sta z:rX+1
        txa
        ; C819 TST repl_index
        ldx a:repl_index
        ; C81C BPL loc_C822
        bpl loc_C822
        ; C81E LEAX >-$2000,X ; 칩 2: 추가로 - 2000, 두 층이 같은 종류 맵을 바꾼다
        tay
        clc
        lda z:rX
        adc #<(-8192)
        sta z:rX
        lda z:rX+1
        adc #>(-8192)
        sta z:rX+1
        tya
loc_C822:
        ; C822 LDB <repl_cols
        ldx z:repl_cols
        stx z:rB
        ; C824 STB <tmpa5
        ldx z:rB
        stx z:tmpa5
loc_C826:
        ; C826 STX <turn_step
        ldx z:rX
        stx z:turn_step+1
        ldx z:rX+1
        stx z:turn_step
        ; C828 LDB <repl_rows
        ldx z:repl_rows
        stx z:rB
        ; C82A STB <tmpa4
        ldx z:rB
        stx z:tmpa4
loc_C82C:
        ; C82C STA <saved_a
        sta z:saved_a
        ; C82E LDA #$05 ; 블록 목록은 뱅크 5 또는 고정 영역에 있다
        lda #$05
        ; C830 STA IO_BANKSWITCH
        jsr setbank
        ; C833 LDA <saved_a
        lda z:saved_a
        ; C835 LDD ,Y++
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        inc z:rY
        bne L487_
        inc z:rY+1
L487_:
        inc z:rY
        bne L488_
        inc z:rY+1
L488_:
        ; C837 STB <block_no_lo
        ldx z:rB
        stx z:block_no_lo
        ; C839 LDU #block_types_000 ; 블록 000-3FF
        ldx #<(block_types_000)
        stx z:rU
        ldx #>(block_types_000)
        stx z:rU+1
        ; C83C LDB #$08
        ldx #$08
        stx z:rB
        ; C83E BITA #$04
        bit #$04
        ; C840 BEQ loc_C849
        beq loc_C849
        ; C842 LDU #block_types_400 ; 블록 400 이상
        ldx #<(block_types_400)
        stx z:rU
        ldx #>(block_types_400)
        stx z:rU+1
        ; C845 LDB #$09
        ldx #$09
        stx z:rB
        ; C847 ANDA #$03
        and #$03
loc_C849:
        ; C849 STB IO_BANKSWITCH
        jsr setbankB
        ; C84C LDB <block_no_lo
        ldx z:block_no_lo
        stx z:rB
        ; C84E LSLB  ; * 8
        asl z:rB
        ; C84F ROLA
        rol a
        ; C850 LSLB
        asl z:rB
        ; C851 ROLA
        rol a
        ; C852 LSLB
        asl z:rB
        ; C853 ROLA
        rol a
        ; C854 LEAU D,U
        tax
        clc
        lda z:rB
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
        ; C856 LDB #$04 ; 4줄
        ldx #$04
        stx z:rB
        ; C858 STB <tmpa3
        ldx z:rB
        stx z:tmpa3
loc_C85A:
        ; C85A STX <tmpa8
        ldx z:rX
        stx z:tmpa8+1
        ldx z:rX+1
        stx z:tmpa8
        ; C85C LDA ,U ; 상위 니블
        lda (rU)
        ; C85E LSRA
        lsr a
        ; C85F LSRA
        lsr a
        ; C860 LSRA
        lsr a
        ; C861 LSRA
        lsr a
        ; C862 STA ,X+ ; 왼쪽 타일
        sta (rX)
        inc z:rX
        bne L489_
        inc z:rX+1
L489_:
        ; C864 TFR X,D
        ldx z:rX
        stx z:rB
        lda z:rX+1
        ; C866 ANDB #$1F ; 오른쪽 가장자리
        lda z:rB
        and #$1F
        sta z:rB
        ; C868 BNE loc_C86D
        bne loc_C86D
        ; C86A LEAX <-$20,X
        tay
        sec
        lda z:rX
        sbc #32
        sta z:rX
        bcs L490_
        dec z:rX+1
L490_:
        tya
loc_C86D:
        ; C86D LDA ,U+ ; 하위 니블
        lda (rU)
        inc z:rU
        bne L491_
        inc z:rU+1
L491_:
        ; C86F ANDA #$0F
        and #$0F
        ; C871 STA ,X+
        sta (rX)
        inc z:rX
        bne L492_
        inc z:rX+1
L492_:
        ; C873 TFR X,D
        ldx z:rX
        stx z:rB
        lda z:rX+1
        ; C875 ANDB #$1F ; 오른쪽 가장자리
        lda z:rB
        and #$1F
        sta z:rB
        ; C877 BNE loc_C87C
        bne loc_C87C
        ; C879 LEAX <-$20,X
        tay
        sec
        lda z:rX
        sbc #32
        sta z:rX
        bcs L493_
        dec z:rX+1
L493_:
        tya
loc_C87C:
        ; C87C LDA ,U ; 둘째 바이트: 타일 3과 4
        lda (rU)
        ; C87E LSRA
        lsr a
        ; C87F LSRA
        lsr a
        ; C880 LSRA
        lsr a
        ; C881 LSRA
        lsr a
        ; C882 STA ,X+
        sta (rX)
        inc z:rX
        bne L494_
        inc z:rX+1
L494_:
        ; C884 TFR X,D ; 오른쪽 가장자리
        ldx z:rX
        stx z:rB
        lda z:rX+1
        ; C886 ANDB #$1F
        lda z:rB
        and #$1F
        sta z:rB
        ; C888 BNE loc_C88D
        bne loc_C88D
        ; C88A LEAX <-$20,X
        tay
        sec
        lda z:rX
        sbc #32
        sta z:rX
        bcs L495_
        dec z:rX+1
L495_:
        tya
loc_C88D:
        ; C88D LDA ,U+
        lda (rU)
        inc z:rU
        bne L496_
        inc z:rU+1
L496_:
        ; C88F ANDA #$0F ; 넷째 타일, X는 아래에서 다시 읽는다
        and #$0F
        ; C891 STA ,X
        sta (rX)
        ; C893 LDX <tmpa8 ; 다음 줄
        ldx z:tmpa8+1
        stx z:rX
        ldx z:tmpa8
        stx z:rX+1
        ; C895 LEAX <$20,X
        tay
        clc
        lda z:rX
        adc #32
        sta z:rX
        bcc L497_
        inc z:rX+1
L497_:
        tya
        ; C898 CMPX #$4C00 ; 종류 맵의 아래쪽 가장자리
        ldx z:rX+1
        cpx #$0A
        ; C89B BCS loc_C8A1
        bcc loc_C8A1
        ; C89D LEAX >-$400,X
        tay
        clc
        lda z:rX
        adc #<(-1024)
        sta z:rX
        lda z:rX+1
        adc #>(-1024)
        sta z:rX+1
        tya
loc_C8A1:
        ; C8A1 DEC <tmpa3
        dec z:tmpa3
        ; C8A3 BNE loc_C85A
        beq *+5
        jmp loc_C85A
        ; C8A5 DEC <tmpa4
        dec z:tmpa4
        ; C8A7 BNE loc_C82C
        beq *+5
        jmp loc_C82C
        ; C8A9 LDX <turn_step
        ldx z:turn_step+1
        stx z:rX
        ldx z:turn_step
        stx z:rX+1
        ; C8AB LEAX <<4,X ; 다음 블록 열
        tay
        clc
        lda z:rX
        adc #4
        sta z:rX
        bcc L498_
        inc z:rX+1
L498_:
        tya
        ; C8AD TFR X,D
        ldx z:rX
        stx z:rB
        lda z:rX+1
        ; C8AF ANDB #$1F
        tax
        lda z:rB
        and #$1F
        sta z:rB
        sax
        ; C8B1 CMPB #$04
        ldx z:rB
        cpx #$04
        ; C8B3 BCC loc_C8B8
        bcs loc_C8B8
        ; C8B5 LEAX <-$20,X
        tay
        sec
        lda z:rX
        sbc #32
        sta z:rX
        bcs L499_
        dec z:rX+1
L499_:
        tya
loc_C8B8:
        ; C8B8 DEC <tmpa5
        dec z:tmpa5
        ; C8BA LBNE loc_C826
        beq *+5
        jmp loc_C826
        ; C8BE LDX <tmp_ae ; 적 기록
        ldx z:tmp_ae+1
        stx z:rX
        ldx z:tmp_ae
        stx z:rX+1
        ; C8C0 RTS
        rts

; 핵이 있는 방: core_active 가 설정된 동안 전기 울타리를 돌린다. 상태(F2E9): 시작, 진행, 핵 파괴, 끝. 관찰: 양옆 벽의 상자 사이로 바닥을 가로지르는 노란 섬광 두 줄.
core_update:
        ; C8C1 LDA core_active
        lda a:core_active
        ; C8C4 BNE loc_C8C7
        bne loc_C8C7
        ; C8C6 RTS
        rts
loc_C8C7:
        ; C8C7 LDU #core_state_table
        ldx #<(core_state_table)
        stx z:rU
        ldx #>(core_state_table)
        stx z:rU+1
        ; C8CA LDB core_state
        ldx a:core_state
        stx z:rB
        ; C8CD LSLB
        asl z:rB
        ; C8CE JMP [B,U]
        ldx z:rB
        jmp (T_C8CE,x)

; 상태 0: 첫 그림, 팔레트 순환 다섯 개, 3부분짜리 스프라이트 묶음 둘.
core_state_start:
        ; C8D0 LDD #core_wall_pictures ; 블록 5개짜리 그림 7개
        ldx #<(core_wall_pictures)
        stx z:rB
        lda #>(core_wall_pictures)
        ; C8D3 STD core_anim_ptr
        sta a:core_anim_ptr
        ldx z:rB
        stx a:core_anim_ptr+1
        ; C8D6 LDA #$01
        lda #$01
        ; C8D8 STA core_anim_time
        sta a:core_anim_time
        ; C8DB JSR core_anim_step
        jsr core_anim_step
        ; C8DE INC core_state ; 상태 1
        inc a:core_state
        ; C8E1 LDB #$FF ; 읽는 곳을 찾지 못함
        ldx #$FF
        stx z:rB
        ; C8E3 STB core_unused
        ldx z:rB
        stx a:core_unused
        ; C8E6 LDU #core_room_cycles_list ; 팔레트 순환 5개의 목록
        ldx #<(core_room_cycles_list)
        stx z:rU
        ldx #>(core_room_cycles_list)
        stx z:rU+1
        ; C8E9 LDB #$05
        ldx #$05
        stx z:rB
        ; C8EB JSR color_anim_start
        jsr color_anim_start
        ; C8EE LDX #group1_rec ; 첫째 묶음: 기록 1920, 1938, 1950
        ldx #<(group1_rec)
        stx z:rX
        ldx #>(group1_rec)
        stx z:rX+1
        ; C8F1 LDA #$81 ; 사용 중, 적 목록에는 속하지 않음
        lda #$81
        ; C8F3 STA <<-$10,X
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
        ; C8F5 STA <<8,X
        ldy #8
        sta (rX),y
        ; C8F7 STA <$20,X
        ldy #32
        sta (rX),y
        ; C8FA STA <$38,X ; 둘째 묶음: 기록 1968, 1980, 1998
        ldy #56
        sta (rX),y
        ; C8FD STA <$50,X
        ldy #80
        sta (rX),y
        ; C900 STA <$68,X
        ldy #104
        sta (rX),y
        ; C903 LDD #$A884 ; y = $A8, x = $84
        ldx #$84
        stx z:rB
        lda #$A8
        ; C906 STA <<-$0C,X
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
        ; C908 STB <<-$0A,X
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
        ; C90A LDA #$38 ; 둘째 묶음은 y = $38
        lda #$38
        ; C90C STA <$3C,X
        ldy #60
        sta (rX),y
        ; C90F STB <$3E,X
        lda z:rB
        ldy #62
        sta (rX),y
        ; C912 LDU #core_room_sprites_2
        ldx #<(core_room_sprites_2)
        stx z:rU
        ldx #>(core_room_sprites_2)
        stx z:rU+1
        ; C915 JSR script_set
        jsr far_s_script_set
        ; C918 LEAX <$48,X
        tay
        clc
        lda z:rX
        adc #72
        sta z:rX
        bcc L500_
        inc z:rX+1
L500_:
        tya
        ; C91B LDU #core_room_sprites_1
        ldx #<(core_room_sprites_1)
        stx z:rU
        ldx #>(core_room_sprites_1)
        stx z:rU+1
        ; C91E JMP script_set
        jmp far_s_script_set

; 상태 2: 팔레트 순환 다섯 개의 타이머를 지워 멈추고(각 순환의 첫 바이트 = 색 번호, 3B80 에 색마다 3바이트)
; 보통 벽을 다시 그린다.
core_state_stop:
        ; C924 STA <saved_a
        sta z:saved_a
        ; C926 LDA #$0B ; 팔레트 순환은 뱅크 B에 있다
        lda #$0B
        ; C928 STA IO_BANKSWITCH
        jsr setbank
        ; C92B LDA <saved_a
        lda z:saved_a
        ; C92D LDB core_room_cycles_0 ; 순환 1의 색 번호
        ldx a:core_room_cycles_0
        stx z:rB
        ; C930 LDU #color_anim_tab
        ldx #<(color_anim_tab)
        stx z:rU
        ldx #>(color_anim_tab)
        stx z:rU+1
        ; C933 LDA #$03
        lda #$03
        ; C935 MUL
        jsr mul8
        ; C936 CLR D,U ; 타이머 0 = 꺼짐
        tax
        clc
        lda z:rB
        adc z:rU
        sta z:rP
        txa
        adc z:rU+1
        sta z:rP+1
        txa
        cla
        sta (rP)
        ; C938 LDB core_room_cycles_1 ; 순환 2
        ldx a:core_room_cycles_1
        stx z:rB
        ; C93B LDU #color_anim_tab
        ldx #<(color_anim_tab)
        stx z:rU
        ldx #>(color_anim_tab)
        stx z:rU+1
        ; C93E LDA #$03
        lda #$03
        ; C940 MUL
        jsr mul8
        ; C941 CLR D,U
        tax
        clc
        lda z:rB
        adc z:rU
        sta z:rP
        txa
        adc z:rU+1
        sta z:rP+1
        txa
        cla
        sta (rP)
        ; C943 LDB core_room_cycles_2 ; 순환 3
        ldx a:core_room_cycles_2
        stx z:rB
        ; C946 LDU #color_anim_tab
        ldx #<(color_anim_tab)
        stx z:rU
        ldx #>(color_anim_tab)
        stx z:rU+1
        ; C949 LDA #$03
        lda #$03
        ; C94B MUL
        jsr mul8
        ; C94C CLR D,U
        tax
        clc
        lda z:rB
        adc z:rU
        sta z:rP
        txa
        adc z:rU+1
        sta z:rP+1
        txa
        cla
        sta (rP)
        ; C94E LDB core_room_cycles_3 ; 순환 4
        ldx a:core_room_cycles_3
        stx z:rB
        ; C951 LDU #color_anim_tab
        ldx #<(color_anim_tab)
        stx z:rU
        ldx #>(color_anim_tab)
        stx z:rU+1
        ; C954 LDA #$03
        lda #$03
        ; C956 MUL
        jsr mul8
        ; C957 CLR D,U
        tax
        clc
        lda z:rB
        adc z:rU
        sta z:rP
        txa
        adc z:rU+1
        sta z:rP+1
        txa
        cla
        sta (rP)
        ; C959 LDB core_room_cycles_4 ; 순환 5
        ldx a:core_room_cycles_4
        stx z:rB
        ; C95C LDU #color_anim_tab
        ldx #<(color_anim_tab)
        stx z:rU
        ldx #>(color_anim_tab)
        stx z:rU+1
        ; C95F LDA #$03
        lda #$03
        ; C961 MUL
        jsr mul8
        ; C962 CLR D,U
        tax
        clc
        lda z:rB
        adc z:rU
        sta z:rP
        txa
        adc z:rU+1
        sta z:rP+1
        txa
        tax
        cla
        sta (rP)
        clc
        sax
        ; C964 INC core_state ; 상태 3
        inc a:core_state
        ; C967 JMP maze_draw_walls
        jmp maze_draw_walls

; 상태 3: 울타리가 꺼지고 앞길이 다시 열린다.
core_state_end:
        ; C96A CLR core_active
        stz a:core_active
        ; C96D CLR kill_all_enemies
        stz a:kill_all_enemies
        ; C970 CLR <fight_lock
        stz z:fight_lock
        ; C972 CLR corridor_type5_done
        stz a:corridor_type5_done
        ; C975 RTS
        rts

; 섬광 그림 7개(바닥을 가로지르는 블록 5개) 중 다음 것을 칩 1의 줄 6, 열 22 위치에 그린다.
; 버그: C979 의 분기가 거꾸로다. 타이머가 0이 되는 한 프레임(첫 호출뿐)에만 복귀하고 나머지에서는 모두 그린다. 그림마다
; 타이머를 16 으로 맞추므로 그림은 매 프레임 바뀌고(측정함, analysis/bugs/maps.md) 16 프레임 지연은 효과가 없다.
core_anim_step:
        ; C976 DEC core_anim_time
        dec a:core_anim_time
        ; C979 BNE loc_C97C ; 0 아님: 그린다
        bne loc_C97C
        ; C97B RTS
        rts
loc_C97C:
        ; C97C LDA #$09 ; 블록 번호는 뱅크 9에 있다
        lda #$09
        ; C97E STA <map_src_bank
        sta z:map_src_bank
        ; C980 LDY core_anim_ptr
        ldx a:core_anim_ptr+1
        stx z:rY
        ldx a:core_anim_ptr
        stx z:rY+1
        ; C984 LDX #K1_TILE_A+$D6 ; 줄 6, 열 22
        ldx #$D6
        stx z:rX
        ldx #$24
        stx z:rX+1
        ; C987 LDB #$01 ; 블록 5개짜리 한 열
        ldx #$01
        stx z:rB
        ; C989 STB <tmpa4
        ldx z:rB
        stx z:tmpa4
        ; C98B LDB #$05
        ldx #$05
        stx z:rB
        ; C98D STB <tmpa3
        ldx z:rB
        stx z:tmpa3
        ; C98F JSR block_column_draw
        jsr core_draw
        ; C992 LDY core_anim_ptr
        ldx a:core_anim_ptr+1
        stx z:rY
        ldx a:core_anim_ptr
        stx z:rY+1
        ; C996 LEAY <<$0A,Y ; 5워드
        tay
        clc
        lda z:rY
        adc #10
        sta z:rY
        bcc L501_
        inc z:rY+1
L501_:
        tya
        ; C998 CMPY #core_wall_pictures+$46 ; 그림 7개의 끝
        ldx z:rY+1
        cpx #>(core_wall_pictures+$46)
        bne L502_
        ldx z:rY
        cpx #<(core_wall_pictures+$46)
L502_:
        ; C99C BCS loc_C9A2
        bcc loc_C9A2
        ; C99E LDY #core_wall_pictures ; 다시 첫 그림
        ldx #<(core_wall_pictures)
        stx z:rY
        ldx #>(core_wall_pictures)
        stx z:rY+1
loc_C9A2:
        ; C9A2 STY core_anim_ptr
        ldx z:rY
        stx a:core_anim_ptr+1
        ldx z:rY+1
        stx a:core_anim_ptr
        ; C9A6 LDB #$10 ; 16 프레임(위 참조)
        ldx #$10
        stx z:rB
        ; C9A8 STB core_anim_time
        ldx z:rB
        stx a:core_anim_time
        ; C9AB RTS
        rts
