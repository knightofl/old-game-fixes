; CODE6: 아케이드 코드 9B95 - 9DC7 를 옮긴 것(원본: src/main/player_stage_end.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 스테이지 6: 멈춰 선다.
stage_end_stand:
        ; 9B95 LDU #player_body_stand ; 몸통, 서기
        ldx #<(player_body_stand)
        stx z:rU
        ldx #>(player_body_stand)
        stx z:rU+1
        ; 9B98 JSR script_set_body
        jsr far_s_script_set_body
        ; 9B9B LDU #player_legs_stand ; 다리, 서기
        ldx #<(player_legs_stand)
        stx z:rU
        ldx #>(player_legs_stand)
        stx z:rU+1
        ; 9B9E JMP script_set_upper
        jmp far_s_script_set_upper

; 다음 스테이지를 위해 플레이어의 무기와 배리어 시간(상위 바이트만)을 저장한다. 입력: X. 관찰: $0787 프레임 남은 배리어는 다음 스테이지를 $0700 으로 시작한다.
weapon_save:
        ; 9DB5 LDU #weapon_store
        ldx #<(weapon_store)
        stx z:rU
        ldx #>(weapon_store)
        stx z:rU+1
        ; 9DB8 LDA <<-$0D,X
        tax
        clc
        lda z:rX
        adc #<(-13)
        sta z:rP
        lda z:rX+1
        adc #>(-13)
        sta z:rP+1
        txa
        lda (rP)
        ; 9DBA BEQ loc_9DBE
        beq loc_9DBE
        ; 9DBC LEAU <<2,U
        inc z:rU
        bne L331_
        inc z:rU+1
L331_:
        inc z:rU
        bne L332_
        inc z:rU+1
L332_:
loc_9DBE:
        ; 9DBE LDA <<5,X
        ldy #5
        lda (rX),y
        ; 9DC0 BNE loc_9DC3
        bne loc_9DC3
        ; 9DC2 INCA  ; 없음: 소총
        inc a
loc_9DC3:
        ; 9DC3 LDB <<$0A,X
        tax
        ldy #10
        lda (rX),y
        sta z:rB
        sax
        ; 9DC5 STD ,U
        sta (rU)
        lda z:rB
        ldy #1
        sta (rU),y
        ; 9DC7 RTS
        rts
