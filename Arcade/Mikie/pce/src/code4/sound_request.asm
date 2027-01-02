; CODE4: 아케이드 코드 BD46 - BD48 를 옮긴 것(원본: src/main/sound_request.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- snd_miss: 소리 $14 = 명령 00, 27. 붙잡힌 뒤 잔기를 잃는 장면($69DD)
snd_miss:
        ; BD46 LDA #$14 ; 명령 00, 27
        lda #$14
        ; BD48 JMP snd_request
        jmp far_s_snd_request
