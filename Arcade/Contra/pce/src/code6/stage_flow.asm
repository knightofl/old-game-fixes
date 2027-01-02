; CODE6: 아케이드 코드 C1F7 - C206 를 옮긴 것(원본: src/main/stage_flow.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 입력: A = 방향 0-3. 출력: 캐리 설정 = 현재 칸에서 그 방향으로 길이 없음(방 번호가 3 미만).
maze_dir_blocked:
        ; C1F7 STA <saved_a
        sta z:saved_a
        ; C1F9 LDA <map_a_bank
        lda z:map_a_bank
        ; C1FB STA IO_BANKSWITCH
        jsr setbank
        ; C1FE LDA <saved_a
        lda z:saved_a
        ; C200 LDU <map_a_ptr ; 현재 칸
        ldx z:map_a_ptr+1
        stx z:rU
        ldx z:map_a_ptr
        stx z:rU+1
        ; C202 LDB A,U
        tay
        tax
        lda (rU),y
        sta z:rB
        sax
        ; C204 CMPB #$03 ; 0 = 방 없음, 1 = 출구가 오른쪽인 모퉁이, 2 = 출구가 왼쪽인 모퉁이
        ldx z:rB
        cpx #$03
        ; C206 RTS
        rol a
        eor #1
        ror a
        rts
