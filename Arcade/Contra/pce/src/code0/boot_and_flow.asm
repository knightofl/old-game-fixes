; CODE0: 아케이드 코드 85F0 - 85F8 를 옮긴 것(원본: src/main/boot_and_flow.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 플레이어 탄의 기록을 비운다.
shots_clear:
        ; 85F0 LDU #p1_shots
        ldx #<(p1_shots)
        stx z:rU
        ldx #>(p1_shots)
        stx z:rU+1
        ; 85F3 LDA #$1A ; 크기 $18 인 기록 1A 개. 탄 18 개는 1540 에서 끝나므로 그 뒤 기록 12 개 중 8개도 지워진다
        lda #$1A
        ; 85F5 JSR objs_clear
        jsr far_s_objs_clear
        ; 85F8 RTS
        rts
