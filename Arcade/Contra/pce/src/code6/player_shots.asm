; CODE6: 아케이드 코드 92D2 - 961B 를 옮긴 것(원본: src/main/player_shots.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 출력: 홀수 프레임에 A = $40, 아니면 0(호출한 쪽의 캐리도 b5로 들어온다).
shot_flicker:
        ; 92D2 LDA <frame_count
        lda a:frame_count
        ; 92D4 ANDA #$01
        and #$01
        ; 92D6 RORA
        ror a
        ; 92D7 RORA
        ror a
        ; 92D8 RORA
        ror a
        ; 92D9 RTS
        rts

; 그림 밖으로 떨어짐: 기다린 뒤 단계 3.
dying_wait:
        ; 9614 DEC <$1E,X
        ldy #30
        lda (rX),y
        dec a
        sta (rX),y
        ; 9617 BNE loc_961B
        bne loc_961B
        ; 9619 DEC <<-$0E,X ; 단계 3
        tax
        clc
        lda z:rX
        adc #<(-14)
        sta z:rP
        lda z:rX+1
        adc #>(-14)
        sta z:rP+1
        txa
        lda (rP)
        dec a
        sta (rP)
loc_961B:
        ; 961B RTS
        rts
