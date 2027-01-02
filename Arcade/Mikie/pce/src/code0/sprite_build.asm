; CODE0: 아케이드 코드 98D8 - 99C6 를 옮긴 것(원본: src/main/sprite_build.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- calc_draw_flip: 이번 프레임의 스프라이트 좌표 방향을 정한다
; 2P 차례이고 $2942가 1이면 뒤집고, DIP 스위치의 화면 뒤집기로 다시 뒤집는다. 결과는 draw_flip.
; $2942는 DIP가 "테이블"일 때 1이 된다(MAME의 DSW2 비트 2 뜻과 $6146-$614E 기준).
calc_draw_flip:
        ; 98D8 LDB <cocktail_mode ; 테이블형이고
        ldx a:cocktail_mode
        stx z:rB
        ; 98DA ANDB <cur_player ; 2P 차례일 때만 1
        lda z:rB
        and a:cur_player
        sta z:rB
        ; 98DC LDA IO_DSW3 ; 화면 뒤집기 스위치 (0 = ON)
        lda a:io_dsw3
        ; 98DF ANDA #$01
        and #$01
        ; 98E1 BNE draw_flip_set ; OFF면 그대로
        bne draw_flip_set
        ; 98E3 EORB #$01 ; ON이면 반대로
        lda z:rB
        eor #$01
        sta z:rB
draw_flip_set:
        ; 98E5 STB <draw_flip
        ldx z:rB
        stx a:draw_flip
        ; 98E7 RTS
        rts

; ---- build_sprites: 객체 전체를 스프라이트 버퍼로 옮긴다. IRQ가 다음 프레임 앞에서 하드웨어로 복사한다
; 앞쪽은 큰 객체 obj0-obj16(위치 순서, 각 2장), $3740부터는 작은 객체 sub0-sub9(순서 고정).
build_sprites:
        ; 98E8 BSR build_sorted ; 큰 객체를 정렬해서 넣는다
        jsr build_sorted
        ; 98EA LDU #small_sprites ; 작은 객체의 자리
        ldx #<(small_sprites)
        stx z:rU
        ldx #>(small_sprites)
        stx z:rU+1
        ; 98ED LDA #$0A ; 10개
        lda #$0A
        ; 98EF LDX #sub0_ix ; sub0부터
        ldx #<(sub0_ix)
        stx z:rX
        ldx #>(sub0_ix)
        stx z:rX+1
        ; 98F2 STA <tmp_50
        sta a:tmp_50
small_loop:
        ; 98F4 JSR put_sprite ; 스프라이트 한 장을 쓴다
        jsr put_sprite
        ; 98F7 LEAX <$20,X ; 다음 작은 객체
        tay
        clc
        lda z:rX
        adc #32
        sta z:rX
        bcc L359_
        inc z:rX+1
L359_:
        tya
        ; 98FA DEC <tmp_50 ; 한 개 끝
        dec a:tmp_50
        ; 98FC BNE small_loop
        bne small_loop
        ; 98FE RTS
        rts

; ---- build_sorted: 켜져 있는 큰 객체를 Y가 큰 순서로 정렬해 sprite_buf에 쓴다
; Y가 큰(화면 위쪽, 먼) 객체가 버퍼 앞에, 가까운 객체가 뒤에 온다. 버퍼에 14개(28장)까지만 들어간다.
; 정렬은 버블 정렬이며 목록은 $2890부터 3바이트씩이다. 17개가 모두 켜지면 $28C0-$28C2의 변수까지 덮는다.
; ? 켜진 객체가 정확히 하나면 반복 횟수가 0 - 1로 넘쳐 목록 밖까지 정렬하게 된다. 원작 버그 후보(실제로 일어나는지는 미확인).
build_sorted:
        ; 98FF LDX #obj0_ix
        ldx #<(obj0_ix)
        stx z:rX
        ldx #>(obj0_ix)
        stx z:rX+1
        ; 9902 LDU #draw_list ; 정렬 목록
        ldx #<(draw_list)
        stx z:rU
        ldx #>(draw_list)
        stx z:rU+1
        ; 9905 LDB #$11 ; 객체 17개
        ldx #$11
        stx z:rB
        ; 9907 CLR <tmp_51 ; 켜진 객체 수
        stz a:tmp_51
collect_loop:
        ; 9909 LDA <<-$10,X ; 켜져 있는가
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
        ; 990B BEQ collect_next
        beq collect_next
        ; 990D INC <tmp_51
        inc a:tmp_51
        ; 990F LDA <<-$0A,X ; 정렬 기준은 Y좌표
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        lda (rP)
        ; 9911 STA ,U+ ; Y와
        sta (rU)
        inc z:rU
        bne L360_
        inc z:rU+1
L360_:
        ; 9913 STX ,U++ ; 객체 포인터를 목록에
        lda z:rX+1
        sta (rU)
        lda z:rX
        ldy #1
        sta (rU),y
        inc z:rU
        bne L361_
        inc z:rU+1
L361_:
        inc z:rU
        bne L362_
        inc z:rU+1
L362_:
collect_next:
        ; 9915 LEAX <$38,X ; 다음 객체
        tay
        clc
        lda z:rX
        adc #56
        sta z:rX
        bcc L363_
        inc z:rX+1
L363_:
        tya
        ; 9918 DECB  ; 17개를 모두 본다
        dec z:rB
        ; 9919 BNE collect_loop
        bne collect_loop
        ; 991B LDA <tmp_51 ; 켜진 객체 수
        lda a:tmp_51
        ; 991D BEQ no_objects ; 하나도 없으면 버퍼만 비운다
        bne *+5
        jmp no_objects
        ; 991F CMPA #$0E ; 14개 이상이면 목록 뒤를 지우지 않는다 (끝 표시는 원래 0인 자리에 기댄다)
        cmp #$0E
        ; 9921 BCC sort_start
        bcs sort_start
        ; 9923 CLRB
        stz z:rB
clear_rest:
        ; 9924 STB ,U+ ; 남은 칸을 0으로. 포인터 0이 목록의 끝이다
        lda z:rB
        sta (rU)
        inc z:rU
        bne L364_
        inc z:rU+1
L364_:
        ; 9926 CMPU #$28BA ; 목록의 14번째 자리 끝까지
        ldx z:rU+1
        cpx #$28
        bne L365_
        ldx z:rU
        cpx #$BA
L365_:
        ; 992A BCS clear_rest
        bcc clear_rest
sort_start:
        ; 992C LDA <tmp_51
        lda a:tmp_51
        ; 992E STA <tmp_52 ; 이번 회에 비교할 개수
        sta a:tmp_52
        ; 9930 DECA  ; 회수 = 개수 - 1
        dec a
        ; 9931 STA <tmp_50
        sta a:tmp_50
sort_pass:
        ; 9933 LDU #draw_list ; 목록 처음부터
        ldx #<(draw_list)
        stx z:rU
        ldx #>(draw_list)
        stx z:rU+1
sort_compare:
        ; 9936 DEC <tmp_51 ; 이번 회가 끝났는가
        dec a:tmp_51
        ; 9938 BEQ sort_pass_end
        bne *+5
        jmp sort_pass_end
        ; 993A LDA ,U ; 앞 항목의 Y
        lda (rU)
        ; 993C LEAU <<3,U
        tay
        clc
        lda z:rU
        adc #3
        sta z:rU
        bcc L366_
        inc z:rU+1
L366_:
        tya
        ; 993E CMPA ,U ; 뒤 항목의 Y와 비교
        cmp (rU)
        ; 9940 BCC sort_compare ; 앞이 크거나 같으면 그대로
        bcs sort_compare
        ; 9942 LDX ,U ; 두 항목(3바이트)을 맞바꾼다
        lda (rU)
        sta z:rX+1
        ldy #1
        lda (rU),y
        sta z:rX
        ; 9944 LDA <<2,U
        ldy #2
        lda (rU),y
        ; 9946 LDY <<-3,U ; 앞 항목
        tax
        clc
        lda z:rU
        adc #<(-3)
        sta z:rP
        lda z:rU+1
        adc #>(-3)
        sta z:rP+1
        txa
        tax
        lda (rP)
        sta z:rY+1
        ldy #1
        lda (rP),y
        sta z:rY
        sax
        ; 9949 LDB <<-1,U
        tax
        clc
        lda z:rU
        adc #<(-1)
        sta z:rP
        lda z:rU+1
        adc #>(-1)
        sta z:rP+1
        txa
        tax
        lda (rP)
        sta z:rB
        sax
        ; 994B STX <<-3,U ; 큰 쪽을 앞으로
        tax
        clc
        lda z:rU
        adc #<(-3)
        sta z:rP
        lda z:rU+1
        adc #>(-3)
        sta z:rP+1
        txa
        tax
        lda z:rX+1
        sta (rP)
        lda z:rX
        ldy #1
        sta (rP),y
        txa
        ; 994D STA <<-1,U ; 옮긴 항목의 Y
        tax
        clc
        lda z:rU
        adc #<(-1)
        sta z:rP
        lda z:rU+1
        adc #>(-1)
        sta z:rP+1
        txa
        sta (rP)
        ; 994F STY ,U ; 작은 쪽을 뒤로
        lda z:rY+1
        sta (rU)
        lda z:rY
        ldy #1
        sta (rU),y
        ; 9952 STB <<2,U ; 옮긴 항목의 Y
        lda z:rB
        ldy #2
        sta (rU),y
        ; 9954 BRA sort_compare
        jmp sort_compare
sort_pass_end:
        ; 9956 DEC <tmp_50 ; 남은 회수
        dec a:tmp_50
        ; 9958 BEQ emit_sorted
        beq emit_sorted
        ; 995A DEC <tmp_52 ; 맨 뒤는 정해졌으므로 하나 줄인다
        dec a:tmp_52
        ; 995C LDA <tmp_52 ; 새 비교 개수
        lda a:tmp_52
        ; 995E STA <tmp_51
        sta a:tmp_51
        ; 9960 BRA sort_pass
        jmp sort_pass
emit_sorted:
        ; 9962 LDY #draw_list_ptr ; 정렬된 객체 포인터
        ldx #<(draw_list_ptr)
        stx z:rY
        ldx #>(draw_list_ptr)
        stx z:rY+1
        ; 9966 LDU #sprite_buf ; 스프라이트 버퍼 처음
        ldx #<(sprite_buf)
        stx z:rU
        ldx #>(sprite_buf)
        stx z:rU+1
emit_loop:
        ; 9969 LDX ,Y ; 다음 객체
        lda (rY)
        sta z:rX+1
        ldy #1
        lda (rY),y
        sta z:rX
        tay
        lda z:rX
        ora z:rX+1
        say
        ; 996B BEQ hide_rest ; 0이면 끝
        beq hide_rest
        ; 996D BSR put_sprite ; 첫 번째 스프라이트
        jsr put_sprite
        ; 996F LEAX <$28,X ; 객체 안의 두 번째 스프라이트(+$28)로
        tay
        clc
        lda z:rX
        adc #40
        sta z:rX
        bcc L367_
        inc z:rX+1
L367_:
        tya
        ; 9972 BSR put_sprite ; 같은 형식이라 같은 루틴으로 쓴다
        jsr put_sprite
        ; 9974 LEAY <<3,Y ; 목록의 다음 항목
        tay
        clc
        lda z:rY
        adc #3
        sta z:rY
        bcc L368_
        inc z:rY+1
L368_:
        tya
        ; 9976 BRA emit_loop
        bra emit_loop
hide_rest:
        ; 9978 LDA #$FC ; Y = $FC는 화면 밖(표시 안 함)
        lda #$FC
hide_loop:
        ; 997A CMPU #small_sprites ; 작은 객체 자리 앞까지
        ldx z:rU+1
        cpx #>(small_sprites)
        bne L369_
        ldx z:rU
        cpx #<(small_sprites)
L369_:
        ; 997E BCC put_sprite_rts
        bcc *+5
        jmp put_sprite_rts
        ; 9980 STA <<1,U ; 남은 칸을 감춘다
        ldy #1
        sta (rU),y
        ; 9982 LEAU <<4,U
        tay
        clc
        lda z:rU
        adc #4
        sta z:rU
        bcc L370_
        inc z:rU+1
L370_:
        tya
        ; 9984 BRA hide_loop
        bra hide_loop
no_objects:
        ; 9986 LDU #sprite_buf ; 버퍼 전체를 감춘다
        ldx #<(sprite_buf)
        stx z:rU
        ldx #>(sprite_buf)
        stx z:rU+1
        ; 9989 BRA hide_rest
        bra hide_rest

; ---- put_sprite: 객체의 스프라이트 한 장을 하드웨어 형식 4바이트로 쓴다
; X = 객체 + $10, U = 버퍼(4 증가). 속성, Y, 타일, X의 순서다.
; 화면이 90도 돌아 있어 게임의 X좌표가 하드웨어 Y로, 게임의 Y좌표가 하드웨어 X로 들어간다.
put_sprite:
        ; 998B LDB <draw_flip ; 좌표 방향
        ldx a:draw_flip
        stx z:rB
        ; 998D BEQ put_sprite_rev ; 뒤집힌 배치
        bne *+5
        jmp put_sprite_rev
        ; 998F LDB <<-$10,X ; 켜져 있는가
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
        sta z:rB
        ; 9991 BEQ put_sprite_off
        bne *+5
        jmp put_sprite_off
        ; 9993 LDD <<-8,X ; A = 타일, B = 속성
        tax
        clc
        lda z:rX
        adc #<(-8)
        sta z:rP
        lda z:rX+1
        adc #>(-8)
        sta z:rP+1
        txa
        ldy #1
        lda (rP),y
        sta z:rB
        dey
        lda (rP),y
        ; 9995 EORB #$10 ; 뒤집기 비트를 반대로
        tax
        lda z:rB
        eor #$10
        sta z:rB
        sax
        ; 9997 STB ,U+ ; 하드웨어 +0
        tax
        lda z:rB
        sta (rU)
        sax
        inc z:rU
        bne L371_
        inc z:rU+1
L371_:
        ; 9999 LDB <<-$0C,X ; 게임 X
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        tax
        lda (rP)
        sta z:rB
        sax
        ; 999B COMB  ; 방향을 뒤집어
        tax
        lda z:rB
        eor #$FF
        sta z:rB
        sax
        ; 999C SUBB #$03 ; 위치 보정
        tax
        lda z:rB
        sec
        sbc #$03
        sta z:rB
        sax
        ; 999E STB ,U+ ; 하드웨어 Y
        tax
        lda z:rB
        sta (rU)
        sax
        inc z:rU
        bne L372_
        inc z:rU+1
L372_:
        ; 99A0 STA ,U+ ; 타일
        sta (rU)
        inc z:rU
        bne L373_
        inc z:rU+1
L373_:
        ; 99A2 LDB <<-$0A,X ; 게임 Y를 그대로 하드웨어 X로
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        tax
        lda (rP)
        sta z:rB
        sax
        ; 99A4 STB ,U+ ; 하드웨어 X
        tax
        lda z:rB
        sta (rU)
        sax
        inc z:rU
        bne L374_
        inc z:rU+1
L374_:
put_sprite_rts:
        ; 99A6 RTS
        rts
put_sprite_rev:
        ; 99A7 LDB <<-$10,X ; 켜져 있는가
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
        sta z:rB
        ; 99A9 BEQ put_sprite_off
        bne *+5
        jmp put_sprite_off
        ; 99AB LDD <<-8,X ; A = 타일, B = 속성
        tax
        clc
        lda z:rX
        adc #<(-8)
        sta z:rP
        lda z:rX+1
        adc #>(-8)
        sta z:rP+1
        txa
        ldy #1
        lda (rP),y
        sta z:rB
        dey
        lda (rP),y
        ; 99AD STB ,U+ ; 속성은 그대로
        tax
        lda z:rB
        sta (rU)
        sax
        inc z:rU
        bne L375_
        inc z:rU+1
L375_:
        ; 99AF LDB <<-$0C,X ; 게임 X
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        tax
        lda (rP)
        sta z:rB
        sax
        ; 99B1 COMB  ; 방향을 뒤집어
        tax
        lda z:rB
        eor #$FF
        sta z:rB
        sax
        ; 99B2 SUBB #$05 ; 위치 보정
        tax
        lda z:rB
        sec
        sbc #$05
        sta z:rB
        sax
        ; 99B4 STB ,U+ ; 하드웨어 Y
        tax
        lda z:rB
        sta (rU)
        sax
        inc z:rU
        bne L376_
        inc z:rU+1
L376_:
        ; 99B6 STA ,U+ ; 타일
        sta (rU)
        inc z:rU
        bne L377_
        inc z:rU+1
L377_:
        ; 99B8 LDB <<-$0A,X ; 게임 Y
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        tax
        lda (rP)
        sta z:rB
        sax
        ; 99BA COMB  ; 이쪽도 뒤집는다
        tax
        lda z:rB
        eor #$FF
        sta z:rB
        sax
        ; 99BB SUBB #$0F ; 위치 보정
        tax
        lda z:rB
        sec
        sbc #$0F
        sta z:rB
        sax
        ; 99BD STB ,U+ ; 하드웨어 X
        tax
        lda z:rB
        sta (rU)
        sax
        inc z:rU
        bne L378_
        inc z:rU+1
L378_:
        ; 99BF RTS
        rts
put_sprite_off:
        ; 99C0 LDA #$FC ; 꺼진 객체는 화면 밖으로
        lda #$FC
        ; 99C2 STA <<1,U ; 하드웨어 Y
        ldy #1
        sta (rU),y
        ; 99C4 LEAU <<4,U ; 자리는 하나 쓴다
        tay
        clc
        lda z:rU
        adc #4
        sta z:rU
        bcc L379_
        inc z:rU+1
L379_:
        tya
        ; 99C6 RTS
        rts
