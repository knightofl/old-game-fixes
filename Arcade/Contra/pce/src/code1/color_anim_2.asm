; CODE1: 아케이드 코드 CA71 - CCA8 를 옮긴 것(원본: src/main/color_anim.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 매 프레임: 스크롤 거리에 따른 팔레트 변경, 스테이지마다 처리기 하나.
color_events:
        ; CA71 LDU #color_event_table
        ldx #<(color_event_table)
        stx z:rU
        ldx #>(color_event_table)
        stx z:rU+1
        ; CA74 LDA <stage
        lda z:stage
        ; CA76 LSLA
        asl a
        ; CA77 JMP [A,U] ; 스테이지 3과 6에만 있다
        tax
        jmp (T_CA77,x)

; 팔레트 이벤트가 없는 스테이지.
color_events_none:
        ; CA79 RTS
        rts

; 스테이지 3: 스크롤 거리 $440 부터 색 세 개가 더 애니메이션된다.
color_events_stage3:
        ; CA7A LDX <scroll_x_dist
        ldx z:scroll_x_dist+1
        stx z:rX
        ldx z:scroll_x_dist
        stx z:rX+1
        ; CA7C LDA stage3_color_done ; 한 번만
        lda a:stage3_color_done
        ; CA7F BNE loc_CA91
        bne loc_CA91
        ; CA81 CMPX #$0440 ; $440픽셀
        ldx z:rX+1
        cpx #$04
        bne L512_
        ldx z:rX
        cpx #$40
L512_:
        ; CA84 BCS loc_CA91
        bcc loc_CA91
        ; CA86 INC stage3_color_done
        inc a:stage3_color_done
        ; CA89 LDU #stage3_late_colors_list
        ldx #<(stage3_late_colors_list)
        stx z:rU
        ldx #>(stage3_late_colors_list)
        stx z:rU+1
        ; CA8C LDB #$03 ; 애니메이션 3개
        ldx #$03
        stx z:rB
        ; CA8E JMP color_anim_start
        jmp far_s_color_anim_start
loc_CA91:
        ; CA91 RTS
        rts

; 스테이지 6: 거리 $7FE, $CFE, $11FE 에서 팔레트 뱅크와 음악을 바꾸고 난이도를 다시 시작한다. $6FE 와 $10FE 에는 표시 두 개.
color_events_stage6:
        ; CA92 LDX <scroll_y_dist
        ldx z:scroll_y_dist+1
        stx z:rX
        ldx z:scroll_y_dist
        stx z:rX+1
        ; CA94 LDA stage6_at_6fe ; 첫째 표시가 아직 남음
        lda a:stage6_at_6fe
        ; CA97 BNE loc_CAA3
        bne loc_CAA3
        ; CA99 CMPX #$06FE ; $6FE픽셀
        ldx z:rX+1
        cpx #$06
        bne L513_
        ldx z:rX
        cpx #$FE
L513_:
        ; CA9C BCS loc_CAB0
        bcc loc_CAB0
        ; CA9E INC stage6_at_6fe ; 쓰기만 함: 프로그램에서 이 표시를 읽는 곳이 없고, 게임 시작 때 $BE5A 가 지운다
        inc a:stage6_at_6fe
        ; CAA1 BRA loc_CAB0
        bra loc_CAB0
loc_CAA3:
        ; CAA3 LDA stage6_at_10fe ; 둘째 표시
        lda a:stage6_at_10fe
        ; CAA6 BNE loc_CAB0
        bne loc_CAB0
        ; CAA8 CMPX #$10FE
        ldx z:rX+1
        cpx #$10
        bne L514_
        ldx z:rX
        cpx #$FE
L514_:
        ; CAAB BCS loc_CAB0
        bcc loc_CAB0
        ; CAAD INC stage6_at_10fe ; 마찬가지로 쓰기만 함
        inc a:stage6_at_10fe
loc_CAB0:
        ; CAB0 LDA stage6_sect1_done ; 첫 구간 변경이 아직 남음
        lda a:stage6_sect1_done
        ; CAB3 BNE loc_CADC
        bne loc_CADC
        ; CAB5 CMPX #$07FE ; $7FE픽셀
        ldx z:rX+1
        cpx #$07
        bne L515_
        ldx z:rX
        cpx #$FE
L515_:
        ; CAB8 BCS loc_CB32
        bcs *+5
        jmp loc_CB32
        ; CABA INC stage6_sect1_done
        inc a:stage6_sect1_done
        ; CABD INC stage6_section ; 구간 번호, $8536 에서 음악을 고르는 데도 쓴다
        inc a:stage6_section
        ; CAC0 CLR <stage_time ; 이 카운터는 256 프레임마다 올라가 게임을 어렵게 한다($8A04). 다시 시작
        stz a:stage_time
        clc
        ; CAC2 LDB #$43 ; 구간의 음악
        ldx #$43
        stx z:rB
        ; CAC4 JSR sound_request
        jsr far_s_sound_request

; 칩 1은 팔레트 뱅크 2, 칩 2는 뱅크 3을 표시한다.
palette_banks_2_3:
        ; CAC7 LDA <shadow_k1_ctrl6
        lda z:shadow_k1_ctrl6
        ; CAC9 ANDA #$CF ; b4-5 = 팔레트 뱅크
        and #$CF
        ; CACB ORA #$20 ; 뱅크 2
        ora #$20
        ; CACD STA <shadow_k1_ctrl6
        sta z:shadow_k1_ctrl6
        ; CACF STA >K1_CTRL6 ; 하드웨어 레지스터, 칩 1
        ; CAD2 LDA <shadow_k2_ctrl6
        lda z:shadow_k2_ctrl6
        ; CAD4 ORA #$30 ; 뱅크 3
        ora #$30
        ; CAD6 STA <shadow_k2_ctrl6
        sta z:shadow_k2_ctrl6
        ; CAD8 STA >K2_CTRL6 ; 칩 2
        ; CADB RTS
        rts
loc_CADC:
        ; CADC LDA stage6_sect2_done ; 둘째 구간 변경이 아직 남음
        lda a:stage6_sect2_done
        ; CADF BNE loc_CB09
        bne loc_CB09
        ; CAE1 CMPX #$0CFE ; $CFE픽셀
        ldx z:rX+1
        cpx #$0C
        bne L516_
        ldx z:rX
        cpx #$FE
L516_:
        ; CAE4 BCS loc_CB32
        bcc loc_CB32
        ; CAE6 INC stage6_sect2_done
        inc a:stage6_sect2_done
        ; CAE9 INC stage6_section
        inc a:stage6_section
        ; CAEC CLR <stage_time ; 난이도 카운터를 다시 시작
        stz a:stage_time
        ; CAEE LDA <stage_palette ; 다음 팔레트 세트
        lda z:stage_palette
        ; CAF0 INCA
        inc a
        ; CAF1 JSR palette_load_nr ; 팔레트 RAM에 올린 뒤 뱅크 0과 1을 쓴다
        jsr far_s_palette_load_nr

; 칩 1은 팔레트 뱅크 0, 칩 2는 뱅크 1을 표시한다(보통 상태).
palette_banks_0_1:
        ; CAF4 LDA <shadow_k1_ctrl6
        lda z:shadow_k1_ctrl6
        ; CAF6 ANDA #$CF ; 뱅크 0
        and #$CF
        ; CAF8 STA <shadow_k1_ctrl6
        sta z:shadow_k1_ctrl6
        ; CAFA STA >K1_CTRL6
        ; CAFD LDA <shadow_k2_ctrl6
        lda z:shadow_k2_ctrl6
        ; CAFF ANDA #$CF
        and #$CF
        ; CB01 ORA #$10 ; 뱅크 1
        ora #$10
        ; CB03 STA <shadow_k2_ctrl6
        sta z:shadow_k2_ctrl6
        ; CB05 STA >K2_CTRL6
        ; CB08 RTS
        rts
loc_CB09:
        ; CB09 LDA stage6_sect3_done ; 셋째 구간 변경이 아직 남음
        lda a:stage6_sect3_done
        ; CB0C BNE loc_CB32
        bne loc_CB32
        ; CB0E CMPX #$11FE ; $11FE픽셀
        ldx z:rX+1
        cpx #$11
        bne L517_
        ldx z:rX
        cpx #$FE
L517_:
        ; CB11 BCS loc_CB32
        bcc loc_CB32
        ; CB13 INC stage6_sect3_done
        inc a:stage6_sect3_done
        ; CB16 INC stage6_section
        inc a:stage6_section
        ; CB19 CLR <stage_time ; 난이도 카운터를 다시 시작
        stz a:stage_time
        clc
        ; CB1B LDB #$48 ; 마지막 구간의 음악
        ldx #$48
        stx z:rB
        ; CB1D JSR sound_request
        jsr far_s_sound_request
        ; CB20 BSR palette_banks_2_3 ; $CAF1 에서 올린 세트의 뱅크 2와 3
        jsr palette_banks_2_3
        ; CB22 LDU #stage6_end_cycle_list
        ldx #<(stage6_end_cycle_list)
        stx z:rU
        ldx #>(stage6_end_cycle_list)
        stx z:rU+1
        ; CB25 LDB #$01 ; 애니메이션 1개
        ldx #$01
        stx z:rB
        ; CB27 JSR color_anim_start
        jsr far_s_color_anim_start
        ; CB2A LDU #stage6_end_fade_in_list
        ldx #<(stage6_end_fade_in_list)
        stx z:rU
        ldx #>(stage6_end_fade_in_list)
        stx z:rU+1
        ; CB2D LDB #$10 ; 애니메이션 16개
        ldx #$10
        stx z:rB
        ; CB2F JSR color_anim_start
        jsr far_s_color_anim_start
loc_CB32:
        ; CB32 RTS
        rts

; 스테이지 시작: 팔레트 애니메이션을 시작한다.
stage_color_anim:
        ; CC78 LDU #stage_color_table
        ldx #<(stage_color_table)
        stx z:rU
        ldx #>(stage_color_table)
        stx z:rU+1
        ; CC7B LDA <stage
        lda z:stage
        ; CC7D LSLA
        asl a
        ; CC7E JMP [A,U] ; 스테이지의 처리기
        tax
        jmp (T_CC7E,x)

; 스테이지 6과 7: 없음.
stage6_color_anim:
        ; CCA8 RTS
        rts
