; CODE2: 아케이드 코드 BC99 - BD57 를 옮긴 것(원본: src/main/sound_request.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- snd_dispatch: IRQ마다 사운드 CPU에 명령을 최대 한 바이트 보낸다
; 큐에서 $80, 번호를 꺼내면 snd_seq_tbl에서 (snd_cmds 안의 시작 위치, 명령 수)를 찾아 이번 프레임부터 한 바이트씩 보낸다.
; $80이 아닌 값은 명령 바이트로 보고 그대로 보낸다.
snd_dispatch:
        ; BC99 TST <snd_seq_left ; 보내던 명령이 남아 있으면 이어서
        ldx a:snd_seq_left
        ; BC9B BNE snd_send_next
        bne snd_send_next
        ; BC9D BSR snd_get ; 큐에서 한 바이트
        jsr snd_get
        ; BC9F BCS loc_BCC9 ; 비어 있으면 끝
        bcs loc_BCC9
        ; BCA1 CMPB #$80 ; $80 표시인가
        ldx z:rB
        cpx #$80
        ; BCA3 BNE snd_send ; 아니면 그 값을 바로 명령으로
        bne snd_send
        ; BCA5 BSR snd_get ; 다음 바이트 = 소리 번호
        jsr snd_get
        ; BCA7 LSLB  ; 항목은 2바이트
        asl z:rB
        ; BCA8 LDX #snd_seq_tbl ; A = 시작 위치, B = 명령 수
        ldx #<(snd_seq_tbl)
        stx z:rX
        ldx #>(snd_seq_tbl)
        stx z:rX+1
        ; BCAB LDD B,X ; A = 시작 위치, B = 명령 수
        ldy z:rB
        lda (rX),y
        tax
        iny
        lda (rX),y
        sta z:rB
        txa
        ; BCAD STB <snd_seq_left ; 남은 명령 수
        ldx z:rB
        stx a:snd_seq_left
        ; BCAF LDX #snd_cmds ; 명령 바이트 목록
        ldx #<(snd_cmds)
        stx z:rX
        ldx #>(snd_cmds)
        stx z:rX+1
        ; BCB2 LEAX A,X ; 이 소리의 첫 명령
        clx
        tay
        bpl L566_
        dex
L566_:
        clc
        adc z:rX
        sta z:rX
        txa
        adc z:rX+1
        sta z:rX+1
        ; BCB4 STX <snd_seq_ptr ; 보낼 위치
        ldx z:rX
        stx a:snd_seq_ptr+1
        ldx z:rX+1
        stx a:snd_seq_ptr
snd_send_next:
        ; BCB6 LDX <snd_seq_ptr ; 보낼 위치에서
        ldx a:snd_seq_ptr+1
        stx z:rX
        ldx a:snd_seq_ptr
        stx z:rX+1
        ; BCB8 DEC <snd_seq_left ; 남은 수를 줄이고
        dec a:snd_seq_left
        ; BCBA LDB ,X+ ; 한 바이트를 꺼낸다
        lda (rX)
        sta z:rB
        inc z:rX
        bne L567_
        inc z:rX+1
L567_:
        ; BCBC STX <snd_seq_ptr ; 다음 위치
        ldx z:rX
        stx a:snd_seq_ptr+1
        ldx z:rX+1
        stx a:snd_seq_ptr
snd_send:
        ; BCBE STB IO_SOUNDLATCH ; 명령 래치에 쓰고
        jsr snd_cmdB
        ; BCC1 CLR IO_SOUNDON ; SOUNDON을 0에서 1로 바꿔
        ; BCC4 LDB #$01 ; 래치를 1로 되돌린다
        ldx #$01
        stx z:rB
        ; BCC6 STB IO_SOUNDON ; 사운드 CPU에 인터럽트를 건다
loc_BCC9:
        ; BCC9 RTS
        rts

; ---- snd_get: 사운드 큐에서 한 바이트를 B로 꺼낸다. 비어 있으면 C = 1
snd_get:
        ; BCCA LDX <sndq_rd ; 읽기 위치
        ldx a:sndq_rd+1
        stx z:rX
        ldx a:sndq_rd
        stx z:rX+1
        ; BCCC CMPX <sndq_wr ; 쓰기 위치와 같으면 빈 큐
        ldx z:rX+1
        cpx a:sndq_wr
        bne L568_
        ldx z:rX
        cpx a:sndq_wr+1
L568_:
        ; BCCE BEQ loc_BCDF ; 읽을 것이 없다
        beq loc_BCDF
        ; BCD0 LDB ,X+ ; 한 바이트
        lda (rX)
        sta z:rB
        inc z:rX
        bne L569_
        inc z:rX+1
L569_:
        ; BCD2 CMPX #$2ABF ; 끝을 넘으면
        ldx z:rX+1
        cpx #$2A
        bne L570_
        ldx z:rX
        cpx #$BF
L570_:
        ; BCD5 BLS loc_BCDA
        bcc loc_BCDA
        beq loc_BCDA
        ; BCD7 LDX #snd_queue ; 처음으로
        ldx #<(snd_queue)
        stx z:rX
        ldx #>(snd_queue)
        stx z:rX+1
loc_BCDA:
        ; BCDA STX <sndq_rd ; 새 읽기 위치
        ldx z:rX
        stx a:sndq_rd+1
        ldx z:rX+1
        stx a:sndq_rd
        ; BCDC ANDCC #$FE ; C = 0: 꺼냈다
        clc
        ; BCDE RTS
        rts
loc_BCDF:
        ; BCDF ORCC #$01 ; C = 1: 비어 있다
        sec
        ; BCE1 RTS
        rts

; ---- snd_ending_ride: 소리 $15 = 명령 00, 23. 방 7에서 두 사람이 탄 직후($BF29)
snd_ending_ride:
        ; BD4B LDA #$15 ; 명령 00, 23
        lda #$15
        ; BD4D JMP snd_request
        jmp far_s_snd_request

; ---- snd_game_over: 소리 $17 = 명령 00, 2E. 잔기가 0이 되었을 때($6A36)
snd_game_over:
        ; BD55 LDA #$17 ; 명령 00, 2E
        lda #$17
        ; BD57 JMP snd_request
        jmp far_s_snd_request
