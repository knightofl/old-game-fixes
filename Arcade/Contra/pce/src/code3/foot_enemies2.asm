; CODE3: 아케이드 코드 AD8F - AD98 를 옮긴 것(원본: src/main/foot_enemies2.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; U부터 $18 바이트 기록 A개를 비운다(상태 바이트 = 0)
objs_clear:
        ; AD8F CLRB
        stz z:rB
        clc
loc_AD90:
        ; AD90 STB <<-$10,U ; 상태 바이트
        php
        tax
        clc
        lda z:rU
        adc #<(-16)
        sta z:rP
        lda z:rU+1
        adc #>(-16)
        sta z:rP+1
        txa
        tax
        lda z:rB
        sta (rP)
        sax
        plp
        ; AD92 LEAU <$18,U ; 다음 기록
        php
        tay
        clc
        lda z:rU
        adc #24
        sta z:rU
        bcc L363_
        inc z:rU+1
L363_:
        tya
        plp
        ; AD95 DECA
        dec a
        ; AD96 BNE loc_AD90
        bne loc_AD90
        ; AD98 RTS
        rts
