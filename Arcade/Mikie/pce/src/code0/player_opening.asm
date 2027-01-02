; CODE0: 아케이드 코드 6CD8 - 6D0B 를 옮긴 것(원본: src/main/player_opening.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- read_player_input: 현재 플레이어의 조작 값을 pad에 넣는다. 데모에서는 녹화된 입력을 쓴다
read_player_input:
        ; 6CD8 TST <game_active ; 크레딧을 넣은 게임인가?
        ldx a:game_active
        ; 6CDA BEQ read_demo_pad ; 아니면 데모 입력
        beq read_demo_pad
        ; 6CDC LDA <pad ; 눌린 순간을 알아내려고 직전 값을 남긴다
        lda a:pad
        ; 6CDE STA <pad_old
        sta a:pad_old
        ; 6CE0 LDA IO_DSW3 ; DSW3 비트 1 = 조작 장치가 1조인지 2조인지
        lda a:io_dsw3
        ; 6CE3 ANDA #$02
        and #$02
        ; 6CE5 BEQ read_own_pad ; 0이면 플레이어마다 자기 조작 장치
        beq read_own_pad
        ; 6CE7 TST <cocktail_mode ; 테이블형이면
        ldx a:cocktail_mode
        ; 6CE9 BEQ read_pad_p1 ; 1P 쪽 하나만 읽는다
        beq read_pad_p1
read_own_pad:
        ; 6CEB TST <cur_player ; 2P 차례인가?
        ldx a:cur_player
        ; 6CED BNE read_pad_p2
        bne read_pad_p2
read_pad_p1:
        ; 6CEF LDA <in_p1 ; 1P 조작 장치
        lda a:in_p1
        ; 6CF1 STA <pad
        sta a:pad
        ; 6CF3 RTS
        rts
read_pad_p2:
        ; 6CF4 LDA <in_p2 ; 2P 조작 장치
        lda a:in_p2
        ; 6CF6 STA <pad
        sta a:pad
        ; 6CF8 RTS
        rts
read_demo_pad:
        ; 6CF9 LDA <pad ; 데모도 직전 값을 남긴다
        lda a:pad
        ; 6CFB STA <pad_old
        sta a:pad_old
        ; 6CFD LDU <demo_ptr ; 데모 데이터는 (입력, 프레임 수) 쌍의 열
        ldx a:demo_ptr+1
        stx z:rU
        ldx a:demo_ptr
        stx z:rU+1
        ; 6CFF DEC <demo_timer ; 지금 입력을 유지할 시간이 남았으면
        dec a:demo_timer
        ; 6D01 BNE read_pad_done ; 그대로 둔다
        bne read_pad_done
        ; 6D03 LDD ,U++ ; 다음 쌍을 읽는다
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L113_
        inc z:rU+1
L113_:
        inc z:rU
        bne L114_
        inc z:rU+1
L114_:
        ; 6D05 STA <pad ; 새 입력
        sta a:pad
        ; 6D07 STB <demo_timer ; 유지할 프레임 수
        ldx z:rB
        stx a:demo_timer
        ; 6D09 STU <demo_ptr ; 다음에 읽을 위치
        ldx z:rU
        stx a:demo_ptr+1
        ldx z:rU+1
        stx a:demo_ptr
read_pad_done:
        ; 6D0B RTS
        rts
