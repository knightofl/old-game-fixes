; CODE1: 아케이드 코드 BD23 - BD84 를 옮긴 것(원본: src/main/sound_request.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- snd_door_open: 소리 $0D = 명령 05. 보통 문을 열 때($C330)
snd_door_open:
        ; BD23 LDA #$0D ; 명령 05
        lda #$0D
        ; BD25 JMP snd_request
        jmp snd_request

; ---- snd_wide_door_open: 소리 $20 = 명령 04. 10번, 18번 문을 열 때($C326)
snd_wide_door_open:
        ; BD82 LDA #$20 ; 명령 04
        lda #$20
        ; BD84 JMP snd_request
        jmp snd_request
