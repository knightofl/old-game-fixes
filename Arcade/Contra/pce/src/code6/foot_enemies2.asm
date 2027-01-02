; CODE6: 아케이드 코드 AA94 - ACA9 를 옮긴 것(원본: src/main/foot_enemies2.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 상태 0, 종류 $12 도 사용
foeB_start:
        ; AA94 LDA #$28 ; 40 프레임 동안 달린다
        lda #$28
        ; AA96 STA <<5,X
        ldy #5
        sta (rX),y
        ; AA98 JSR foe_start_run
        jsr far_s_foe_start_run
        ; AA9B RTS
        rts
foeC_start:
        ; AC92 LDA #$01 ; 첫 발은 다음 프레임
        lda #$01
        ; AC94 STA <<5,X
        ldy #5
        sta (rX),y
        ; AC96 JSR foe_start_run ; 방향, 상태 바이트, 상태 1. 달리기 스크립트는 아래에서 교체
        jsr far_s_foe_start_run
        ; AC99 LDA <<-$10,X
        tax
        clc
        lda z:rX
        adc #<(-16)
        sta z:rP
        lda z:rX+1
        adc #>(-16)
        sta z:rP+1
        txa
        lda (rP)
        ; AC9B ANDA #$BF ; 보통 명중 검사는 이것을 건너뛰어야 한다
        and #$BF
        ; AC9D STA <<-$10,X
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
        ; AC9F LDD #$0100
        stz z:rB
        lda #$01
        ; ACA2 STA <<$0D,X ; 첫 발 전에는 맞지 않는다
        ldy #13
        sta (rX),y
        ; ACA4 STB <<$0F,X ; 아직 방패 명중 없음
        lda z:rB
        ldy #15
        sta (rX),y
        ; ACA6 LDU #foeC_wait_pic ; 대기 그림
        ldx #<(foeC_wait_pic)
        stx z:rU
        ldx #>(foeC_wait_pic)
        stx z:rU+1
        ; ACA9 JMP script_set
        jmp far_s_script_set
