; CODE4: 아케이드 코드 8108 - 812D 를 옮긴 것(원본: src/main/boot_and_flow.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 명령 큐에서 항목 하나를 꺼내 처리기를 호출한다. A = 명령 * 2(캐리 꺼짐), B = 매개변수.
cmd_run:
        ; 8108 ANDA #$7F
        and #$7F
        ; 810A LDU #$FFFF ; 항목을 빈 것으로 표시(FFFF)
        ldx #$FF
        stx z:rU
        ldx #$FF
        stx z:rU+1
        ; 810D STU ,X++
        tax
        lda z:rU+1
        sta (rX)
        lda z:rU
        ldy #1
        sta (rX),y
        txa
        inc z:rX
        bne L244_
        inc z:rX+1
L244_:
        inc z:rX
        bne L245_
        inc z:rX+1
L245_:
        ; 810F CMPX #$11AF ; 큐의 마지막 워드는 11AE 에 있음
        ldx z:rX+1
        cpx #$11
        bne L246_
        ldx z:rX
        cpx #$AF
L246_:
        ; 8112 BLS loc_8117
        bcc loc_8117
        beq loc_8117
        ; 8114 LDX #cmd_queue ; 처음으로 돌아감
        ldx #<(cmd_queue)
        stx z:rX
        ldx #>(cmd_queue)
        stx z:rX+1
loc_8117:
        ; 8117 STX <cmd_q_read ; 명령이 도는 동안 인터럽트가 큐를 다시 채울 수 있음
        ldx z:rX
        stx a:cmd_q_read+1
        ldx z:rX+1
        stx a:cmd_q_read
        ; 8119 LDX #cmd_table
        ldx #<(cmd_table)
        stx z:rX
        ldx #>(cmd_table)
        stx z:rX+1
        ; 811C STB <cmd_tmp ; 매개변수를 보관
        ldx z:rB
        stx z:cmd_tmp
        ; 811E CLRB
        stz z:rB
        ; 811F STB IO_BANKSWITCH ; 거의 모든 처리기는 뱅크 0에 있음
        jsr setbankB
        ; 8122 LDB <cmd_tmp
        ldx z:cmd_tmp
        stx z:rB
        ; 8124 JSR [A,X] ; 처리기, B = 매개변수
        tax
        jsr JT_8124

; 인터럽트 밖의 대기 루프: 명령의 b7이 꺼진 항목을 기다린다.
cmd_loop:
        ; 8126 LDX <cmd_q_read
        ldx a:cmd_q_read+1
        stx z:rX
        ldx a:cmd_q_read
        stx z:rX+1
        ; 8128 LDD ,X
        ldy #1
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; 812A LSLA  ; b7을 캐리로, 표에 쓸 명령 * 2
        asl a
        ; 812B BCC cmd_run
        bcc cmd_run
        ; 812D BRA cmd_loop ; 비어 있음(FF)
        rts
