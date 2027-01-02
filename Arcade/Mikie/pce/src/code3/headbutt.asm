; CODE3: 아케이드 코드 91BD - 957B 를 옮긴 것(원본: src/main/headbutt.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- headbutt_enemies: 박치기가 쫓아오는 상대에게 맞았는지 검사한다
; X = 주인공(obj0_ix). 주인공 상태 4의 첫 프레임에 한 번 불린다($918B).
; 방에 따라 검사할 상대 수가 다르다: 방 0-3은 2명, 방 4, 5는 4명, 방 6은 3명.
; tmp_50/51 = 점수를 띄울 좌표, tmp_52 = 점수 종류(0 = 맞은 상대 없음), tmp_53 = 맞은 수.
; 한 번에 여러 명을 맞히면 점수가 커진다. 점수는 마지막에 한 번만 띄운다.
headbutt_enemies:
        ; 91BD LDD #$0000 ; 점수 좌표와 맞은 수를 비운다
        stz z:rB
        lda #$00
        ; 91C0 STD <tmp_50 ; 점수 좌표
        sta a:tmp_50
        ldx z:rB
        stx a:tmp_50+1
        ; 91C2 STD <tmp_52 ; 종류와 맞은 수
        sta a:tmp_52
        ldx z:rB
        stx a:tmp_52+1
        ; 91C4 LDA <<-3,X ; 바라보는 방향(0 오른쪽, 1 아래, 2 왼쪽, 3 위)
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        lda (rP)
        ; 91C6 LDU #butt_dir_tbl
        ldx #<(butt_dir_tbl)
        stx z:rU
        ldx #>(butt_dir_tbl)
        stx z:rU+1
        ; 91C9 LSLA  ; 방향별 판정 루틴을 고른다
        asl a
        ; 91CA LDY A,U ; 판정 루틴 주소
        tay
        sty z:rY
        ; 91CD LDB #$04 ; 기본은 상대 4명
        ldx #$04
        stx z:rB
        ; 91CF LDA <stage ; 방 번호를 본다
        lda a:stage
        ; 91D1 CMPA #$06 ; 방 6만 3명
        cmp #$06
        ; 91D3 BNE headbutt_count ; 방 6이 아니면 그대로
        bne headbutt_count
        ; 91D5 DECB
        dec z:rB
headbutt_count:
        ; 91D6 CMPA #$04 ; 방 0-3이면
        cmp #$04
        ; 91D8 BCC headbutt_next ; 방 4 이상은 그대로
        bcs headbutt_next
        ; 91DA LDB #$02 ; 상대는 2명뿐
        ldx #$02
        stx z:rB
headbutt_next:
        ; 91DC LDA <stage ; 목록을 고르기 위해 방 번호를 다시 본다
        lda a:stage
        ; 91DE CMPA #$06 ; 방 6은 상대가 들어 있는 객체가 다르다
        cmp #$06
        ; 91E0 BEQ headbutt_room6
        beq headbutt_room6
        ; 91E2 LDU #butt_targets ; 방 0-5의 상대 목록
        ldx #<(butt_targets)
        stx z:rU
        ldx #>(butt_targets)
        stx z:rU+1
        ; 91E5 BRA headbutt_test
        bra headbutt_test
headbutt_room6:
        ; 91E7 LDU #butt_targets6 ; 방 6의 상대 목록
        ldx #<(butt_targets6)
        stx z:rU
        ldx #>(butt_targets6)
        stx z:rU+1
headbutt_test:
        ; 91EA TFR B,A ; 목록의 뒤에서 앞으로 검사
        lda z:rB
        ; 91EC DECA  ; 번호는 1부터이므로 0부터로 바꾼다
        dec a
        ; 91ED LSLA
        asl a
        ; 91EE LDU A,U ; U = 상대 객체 + $10
        tay
        lda (rU),y
        sta z:rT
        iny
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
        ; 91F0 LDA <<-$0F,U ; 이미 기절한 상대(상태 $0A)는 건너뛴다
        tax
        clc
        lda z:rU
        adc #<(-15)
        sta z:rP
        lda z:rU+1
        adc #>(-15)
        sta z:rP+1
        txa
        lda (rP)
        ; 91F2 CMPA #$0A
        cmp #$0A
        ; 91F4 BEQ headbutt_skip
        beq headbutt_skip
        ; 91F6 PSHS Y,X,B ; 판정 루틴이 레지스터를 바꾸므로 보관
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ldx z:rB
        phx
        ; 91F8 JSR ,Y ; 방향별 판정. 맞으면 상대를 기절시키고 점수 종류를 정한다
        ldx z:rY
        jsr JT_91F8
        ; 91FA PULS B,X,Y
        plx
        stx z:rB
        plx
        stx z:rX+1
        plx
        stx z:rX
        plx
        stx z:rY+1
        plx
        stx z:rY
headbutt_skip:
        ; 91FC DECB  ; 다음 상대
        dec z:rB
        ; 91FD BNE headbutt_next ; 모두 검사할 때까지
        bne headbutt_next
        ; 91FF LDA <tmp_52 ; 한 명이라도 맞았으면
        lda a:tmp_52
        ; 9201 BEQ headbutt_done ; 아무도 맞지 않았다
        beq headbutt_done
        ; 9203 LDU <tmp_50 ; 마지막으로 정해진 좌표에
        ldx a:tmp_50+1
        stx z:rU
        ldx a:tmp_50
        stx z:rU+1
        ; 9205 JSR award_points ; 점수를 띄우고 더한다
        jsr far_s_award_points
headbutt_done:
        ; 9208 RTS
        rts

; ---- butt_right: 오른쪽 박치기 판정 (X = 주인공, U = 상대)
; 상대가 0-$14 픽셀 오른쪽이고, 몸 높이와 머리 높이의 차이가 모두 8픽셀 이내면 맞는다.
; 네 판정 모두 두 번째 스프라이트(+$2E = 머리)의 Y도 비교한다.
butt_right:
        ; 9209 LDA <<-$0C,U ; 상대 X - 주인공 X
        tax
        clc
        lda z:rU
        adc #<(-12)
        sta z:rP
        lda z:rU+1
        adc #>(-12)
        sta z:rP+1
        txa
        lda (rP)
        ; 920B SUBA <<-$0C,X ; 상대와의 가로 거리
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        sec
        sbc (rP)
        ; 920D CMPA #$14 ; 왼쪽에 있으면 음수라 여기서 걸러진다
        cmp #$14
        ; 920F BHI headbutt_done ; 너무 멀거나 반대쪽
        beq L324_
        bcs headbutt_done
L324_:
        ; 9211 LDA <<-$0A,X ; 높이 차이 -8..+8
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
        ; 9213 SUBA <<-$0A,U ; 높이 차이
        tax
        clc
        lda z:rU
        adc #<(-10)
        sta z:rP
        lda z:rU+1
        adc #>(-10)
        sta z:rP+1
        txa
        sec
        sbc (rP)
        ; 9215 ADDA #$08
        clc
        adc #$08
        ; 9217 CMPA #$10 ; 8픽셀을 벗어나면 빗나감
        cmp #$10
        ; 9219 BHI headbutt_done
        beq L325_
        bcs headbutt_done
L325_:
        ; 921B LDA <$1E,X ; 박치기 자세의 머리 높이와 상대 머리 높이도 비교
        ldy #30
        lda (rX),y
        ; 921E SUBA <$1E,U ; 머리 높이 차이
        sec
        ldy #30
        sbc (rU),y
        ; 9221 ADDA #$08
        clc
        adc #$08
        ; 9223 CMPA #$10 ; 역시 8픽셀 이내
        cmp #$10
        ; 9225 BHI headbutt_done
        beq L326_
        bcs headbutt_done
L326_:
        ; 9227 BRA butt_hit ; 맞음
        jmp butt_hit

; ---- butt_down: 아래쪽 박치기 판정
; 상대가 0-$10 픽셀 아래, 좌우 8픽셀 이내면 맞는다.
butt_down:
        ; 9229 LDA <<-$0A,X ; 주인공이 상대보다 얼마나 위에 있는가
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
        ; 922B SUBA <<-$0A,U ; 세로 거리
        tax
        clc
        lda z:rU
        adc #<(-10)
        sta z:rP
        lda z:rU+1
        adc #>(-10)
        sta z:rP+1
        txa
        sec
        sbc (rP)
        ; 922D CMPA #$10 ; $10 픽셀까지
        cmp #$10
        ; 922F BHI headbutt_done
        beq L327_
        bcc *+5
        jmp headbutt_done
L327_:
        ; 9231 LDA <<-$0C,X ; 좌우 차이 -8..+8
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        lda (rP)
        ; 9233 SUBA <<-$0C,U ; 가로 차이
        tax
        clc
        lda z:rU
        adc #<(-12)
        sta z:rP
        lda z:rU+1
        adc #>(-12)
        sta z:rP+1
        txa
        sec
        sbc (rP)
        ; 9235 ADDA #$08
        clc
        adc #$08
        ; 9237 CMPA #$10
        cmp #$10
        ; 9239 BHI headbutt_done
        beq L328_
        bcc *+5
        jmp headbutt_done
L328_:
        ; 923B LDA <$1E,X ; 머리끼리의 차이도 $10 이내
        ldy #30
        lda (rX),y
        ; 923E SUBA <$1E,U ; 머리의 세로 거리
        sec
        ldy #30
        sbc (rU),y
        ; 9241 CMPA #$10
        cmp #$10
        ; 9243 LBHI butt_rts ; 빗나감
        beq L329_
        bcc *+5
        jmp butt_rts
L329_:
        ; 9247 BRA butt_hit ; 맞음
        jmp butt_hit

; ---- butt_left: 왼쪽 박치기 판정 (butt_right의 좌우 반대)
butt_left:
        ; 9249 LDA <<-$0C,X ; 주인공 X - 상대 X
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        lda (rP)
        ; 924B SUBA <<-$0C,U ; 가로 거리
        tax
        clc
        lda z:rU
        adc #<(-12)
        sta z:rP
        lda z:rU+1
        adc #>(-12)
        sta z:rP+1
        txa
        sec
        sbc (rP)
        ; 924D CMPA #$14 ; $14 픽셀까지
        cmp #$14
        ; 924F BHI butt_rts
        beq L330_
        bcc *+5
        jmp butt_rts
L330_:
        ; 9251 LDA <<-$0A,X ; 높이 차이 -8..+8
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
        ; 9253 SUBA <<-$0A,U ; 높이 차이
        tax
        clc
        lda z:rU
        adc #<(-10)
        sta z:rP
        lda z:rU+1
        adc #>(-10)
        sta z:rP+1
        txa
        sec
        sbc (rP)
        ; 9255 ADDA #$08
        clc
        adc #$08
        ; 9257 CMPA #$10
        cmp #$10
        ; 9259 BHI butt_rts
        beq L331_
        bcc *+5
        jmp butt_rts
L331_:
        ; 925B LDA <$1E,X ; 머리 높이 차이 -8..+8
        ldy #30
        lda (rX),y
        ; 925E SUBA <$1E,U ; 머리 높이 차이
        sec
        ldy #30
        sbc (rU),y
        ; 9261 ADDA #$08
        clc
        adc #$08
        ; 9263 CMPA #$10
        cmp #$10
        ; 9265 BHI butt_rts
        beq L332_
        bcc *+5
        jmp butt_rts
L332_:
        ; 9267 BRA butt_hit ; 맞음
        bra butt_hit

; ---- butt_up: 위쪽 박치기 판정 (butt_down의 상하 반대)
butt_up:
        ; 9269 LDA <<-$0A,U ; 상대가 주인공보다 얼마나 위에 있는가
        tax
        clc
        lda z:rU
        adc #<(-10)
        sta z:rP
        lda z:rU+1
        adc #>(-10)
        sta z:rP+1
        txa
        lda (rP)
        ; 926B SUBA <<-$0A,X ; 세로 거리
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        sec
        sbc (rP)
        ; 926D CMPA #$10
        cmp #$10
        ; 926F BHI butt_rts
        beq L333_
        bcc *+5
        jmp butt_rts
L333_:
        ; 9271 LDA <<-$0C,X ; 좌우 차이 -8..+8
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        lda (rP)
        ; 9273 SUBA <<-$0C,U ; 가로 차이
        tax
        clc
        lda z:rU
        adc #<(-12)
        sta z:rP
        lda z:rU+1
        adc #>(-12)
        sta z:rP+1
        txa
        sec
        sbc (rP)
        ; 9275 ADDA #$08
        clc
        adc #$08
        ; 9277 CMPA #$10
        cmp #$10
        ; 9279 BHI butt_rts
        beq L334_
        bcc *+5
        jmp butt_rts
L334_:
        ; 927B LDA <$1E,U ; 머리끼리의 차이도 $10 이내
        ldy #30
        lda (rU),y
        ; 927E SUBA <$1E,X ; 머리의 세로 거리
        sec
        ldy #30
        sbc (rX),y
        ; 9281 CMPA #$10
        cmp #$10
        ; 9283 BHI butt_rts
        beq L335_
        bcc *+5
        jmp butt_rts
L335_:

; ---- butt_hit: 맞은 상대를 처리한다 (U = 상대)
; 점수 종류: 첫 상대는 좌우 1(400점), 상하 3(800점). 두 번째는 8(2000점)/9(3000점), 세 번째부터는 7(5000점).
; 끝에 복제 방지 검사가 있다: ROM의 메시지 "KONAMI" 첫 두 글자가 "KO"가 아니면 obj1을 없애 버린다.
butt_hit:
        ; 9285 LDA <$20,U ; 상대의 머리 타일이 $D7인 캐릭터이고
        ldy #32
        lda (rU),y
        ; 9288 CMPA #$D7
        cmp #$D7
        ; 928A BNE butt_score ; 다른 캐릭터다
        bne butt_score
        ; 928C LDA <secret_flags ; 방 5의 숨은 보너스를 아직 얻지 않았으면
        lda a:secret_flags
        ; 928E BITA #$08
        bit #$08
        ; 9290 BNE butt_score ; 이미 얻었다
        bne butt_score
        ; 9292 INC tile_d7_hits ; 맞힌 횟수를 남긴다 (secret_room5가 본다)
        inc a:tile_d7_hits
butt_score:
        ; 9295 LDA <tmp_53 ; 이번 박치기에서 이미 맞힌 상대가 있으면 더 높은 점수
        lda a:tmp_53
        ; 9297 BNE butt_combo
        beq *+5
        jmp butt_combo
        ; 9299 LDA <<-$0C,U ; 점수를 띄울 자리: 상대의 머리 위치
        tax
        clc
        lda z:rU
        adc #<(-12)
        sta z:rP
        lda z:rU+1
        adc #>(-12)
        sta z:rP+1
        txa
        lda (rP)
        ; 929B LDB <<-$0A,U
        tax
        clc
        lda z:rU
        adc #<(-10)
        sta z:rP
        lda z:rU+1
        adc #>(-10)
        sta z:rP+1
        txa
        tax
        lda (rP)
        sta z:rB
        sax
        ; 929D ADDB #$10 ; 머리 스프라이트는 16픽셀 위
        tax
        lda z:rB
        clc
        adc #$10
        sta z:rB
        sax
        ; 929F STD <tmp_50
        sta a:tmp_50
        ldx z:rB
        stx a:tmp_50+1
        ; 92A1 INC <tmp_53 ; 맞은 수 = 1
        inc a:tmp_53
        ; 92A3 LDA #$01 ; 좌우 방향이면 종류 1 = 400점
        lda #$01
        ; 92A5 LDB <<-3,X ; 방향
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        tax
        lda (rP)
        sta z:rB
        sax
        ; 92A7 BITB #$01 ; 비트 0 = 상하 방향
        tax
        lda z:rB
        and #$01
        sax
        ; 92A9 BEQ butt_stun
        beq butt_stun
        ; 92AB LDA #$03 ; 상하 방향이면 종류 3 = 800점
        lda #$03
butt_stun:
        ; 92AD STA <tmp_52
        sta a:tmp_52
        ; 92AF LDA #$04 ; anim_set에 넘길 기절 동작 번호 4
        lda #$04
        ; 92B1 STA <knock_anim
        sta a:knock_anim
        ; 92B3 LDA <$12,U ; 상대 +$22의 비트 1을 세운다. ? 박치기로 기절했다는 표시
        ldy #18
        lda (rU),y
        ; 92B6 ORA #$02 ; 비트 1을 더한다
        ora #$02
        ; 92B8 STA <$12,U
        ldy #18
        sta (rU),y
        ; 92BB JSR knock_down ; 상대를 기절 상태로 만든다
        jsr far_s_knock_down
        ; 92BE LDD $D301 ; 복제 방지: 메시지 "KONAMI"의 첫 두 글자
        ldx a:$D301+1
        stx z:rB
        lda a:$D301
        ; 92C1 CMPD #$4B4F ; "KO"인가
        cmp #$4B
        bne L336_
        ldx z:rB
        cpx #$4F
L336_:
        ; 92C5 BEQ butt_rts ; 정상이면 그대로
        beq butt_rts
        ; 92C7 CLR obj1_on ; 고쳐졌으면 obj1(쫓아오는 상대)이 사라진다
        stz a:obj1_on
butt_rts:
        ; 92CA RTS
        rts
butt_combo:
        ; 92CB CMPA #$02 ; 이미 두 명을 맞혔으면
        cmp #$02
        ; 92CD BNE butt_second
        bne butt_second
        ; 92CF LDA #$07 ; 종류 7 = 5000점
        lda #$07
        ; 92D1 BRA butt_stun
        bra butt_stun
butt_second:
        ; 92D3 LDA #$08 ; 두 번째 상대, 좌우면 종류 8 = 2000점
        lda #$08
        ; 92D5 LDB <<-3,X ; 방향
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        tax
        lda (rP)
        sta z:rB
        sax
        ; 92D7 BITB #$01
        tax
        lda z:rB
        and #$01
        sax
        ; 92D9 BEQ butt_count
        beq butt_count
        ; 92DB LDA #$09 ; 상하면 종류 9 = 3000점
        lda #$09
butt_count:
        ; 92DD INC <tmp_53 ; 맞은 수 = 2. 세 번째에서는 늘리지 않는다
        inc a:tmp_53
        ; 92DF BRA butt_stun
        bra butt_stun

; ---- headbutt_room4: 방 4에서 물건을 박치기해 하트를 꺼낸다
; 위쪽을 보고 박치기할 때만. 물건은 첫 회 6개, 다음 회부터 8개(room4_items / room4_items2).
; 물건마다 맞은 횟수($2BF0부터 1바이트씩)를 세어 1번 타일 $48, 2번 $4E, 3번이면 $E7로 바꾸고 드러남 표시를 켠다.
headbutt_room4:
        ; 92E1 LDA <<-3,X ; 위를 보고 있을 때만
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        lda (rP)
        ; 92E3 CMPA #$03
        cmp #$03
        ; 92E5 BNE butt_rts
        bne butt_rts
        ; 92E7 LDA <stage ; 방 4가 아니면 끝
        lda a:stage
        ; 92E9 CMPA #$04 ; 방 4인가
        cmp #$04
        ; 92EB BNE room4_rts
        beq *+5
        jmp room4_rts
        ; 92ED LDY #open_timer ; Y = 물건별 맞은 횟수
        ldx #<(open_timer)
        stx z:rY
        ldx #>(open_timer)
        stx z:rY+1
        ; 92F1 LDU #heart_objs_4a ; 첫 회 물건 목록
        ldx #<(heart_objs_4a)
        stx z:rU
        ldx #>(heart_objs_4a)
        stx z:rU+1
        ; 92F4 LDB #$06 ; 6개
        ldx #$06
        stx z:rB
        ; 92F6 LDA <loops_done ; 첫 회인가
        lda a:loops_done
        ; 92F8 BEQ room4_item_loop
        beq room4_item_loop
        ; 92FA LDU #heart_objs_4b ; 두 번째 회부터는
        ldx #<(heart_objs_4b)
        stx z:rU
        ldx #>(heart_objs_4b)
        stx z:rU+1
        ; 92FD LDB #$08 ; 8개
        ldx #$08
        stx z:rB
room4_item_loop:
        ; 92FF PSHS U ; 목록 위치를 보관
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ; 9301 LDU ,U ; U = 물건 객체
        lda (rU)
        sta z:rT
        ldy #1
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
        ; 9303 LDA <<8,U ; 이미 부서진 물건($E7)은 건너뛴다
        ldy #8
        lda (rU),y
        ; 9305 CMPA #$E7
        cmp #$E7
        ; 9307 BEQ room4_item_next
        bne *+5
        jmp room4_item_next
        ; 9309 LDA <<4,U ; 좌우 차이 -4..+4
        ldy #4
        lda (rU),y
        ; 930B SUBA <<-$0C,X
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        sec
        sbc (rP)
        ; 930D ADDA #$04
        clc
        adc #$04
        ; 930F CMPA #$08
        cmp #$08
        ; 9311 BHI room4_item_next ; 옆으로 벗어났다
        beq L337_
        bcc *+5
        jmp room4_item_next
L337_:
        ; 9313 LDA <<6,U ; 머리 높이와 물건 높이의 차이 -$10..+$10
        ldy #6
        lda (rU),y
        ; 9315 SUBA <$1E,X ; 머리 높이
        sec
        ldy #30
        sbc (rX),y
        ; 9318 ADDA #$10
        clc
        adc #$10
        ; 931A CMPA #$20
        cmp #$20
        ; 931C BHI room4_item_next ; 너무 멀다
        beq L338_
        bcc *+5
        jmp room4_item_next
L338_:
        ; 931E INC ,Y ; 맞은 횟수 +1
        lda (rY)
        inc a
        sta (rY)
        ; 9320 LDA ,Y ; 이번이 몇 번째인가
        lda (rY)
        ; 9322 PSHS B,A ; 뒤에서 쓸 남은 개수 B를 지킨다
        ldx z:rB
        phx
        pha
        ; 9324 CMPA #$02 ; 두 번째인가
        cmp #$02
        ; 9326 BEQ room4_second_hit
        beq room4_second_hit
        ; 9328 LDD #$4870 ; 첫 번째(세 번째도 일단) 모양
        ldx #$70
        stx z:rB
        lda #$48
        ; 932B BRA room4_set_tile
        bra room4_set_tile
room4_second_hit:
        ; 932D LDD #$4E70 ; 두 번째 모양
        ldx #$70
        stx z:rB
        lda #$4E
room4_set_tile:
        ; 9330 STD <<8,U ; 타일과 속성을 바꾼다
        ldy #8
        sta (rU),y
        lda z:rB
        iny
        sta (rU),y
        ; 9332 PULS A,B
        pla
        plx
        stx z:rB
        ; 9334 CMPA #$03 ; 세 번 맞아야 부서진다
        cmp #$03
        ; 9336 BCS room4_item_next
        bcc room4_item_next
        ; 9338 CLR ,Y ; 횟수를 비우고
        cla
        sta (rY)
        ; 933A PSHS Y,X ; 효과음 루틴이 레지스터를 바꾼다
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ; 933C PSHS B
        ldx z:rB
        phx
        ; 933E JSR snd_heart_out ; 부서지는 효과음 (사운드 $1A)
        jsr far_s_snd_heart_out
        ; 9341 PULS B
        plx
        stx z:rB
        ; 9343 LDX #heart_state ; 물건별 드러남 표시. heart_pickup 쪽($9EC6)이 이것을 보고 주울 수 있게 한다
        ldx #<(heart_state)
        stx z:rX
        ldx #>(heart_state)
        stx z:rX+1
        ; 9346 LDA <loops_done ; 표시 번호 = 물건 수 - 남은 개수
        lda a:loops_done
        ; 9348 BNE room4_eight
        bne room4_eight
        ; 934A LDA #$06
        lda #$06
        ; 934C BRA room4_open
        bra room4_open
room4_eight:
        ; 934E LDA #$08 ; 두 번째 회부터는 8개 기준
        lda #$08
room4_open:
        ; 9350 STB <tmp_50 ; B는 남은 개수(마지막 물건이면 1)
        ldx z:rB
        stx a:tmp_50
        ; 9352 SUBA <tmp_50
        sec
        sbc a:tmp_50
        ; 9354 INC A,X ; 이 물건의 하트가 드러났다
        tay
        lda (rX),y
        inc a
        sta (rX),y
        ; 9356 PULS X,Y
        plx
        stx z:rX+1
        plx
        stx z:rX
        plx
        stx z:rY+1
        plx
        stx z:rY
        ; 9358 LDA #$E7 ; 부서진 모양
        lda #$E7
        ; 935A STA <<8,U
        ldy #8
        sta (rU),y
        ; 935C LDA #$30 ; 속성(색 0)
        lda #$30
        ; 935E STA <<9,U ; 새 속성을 쓴다
        ldy #9
        sta (rU),y
room4_item_next:
        ; 9360 LEAY <<1,Y ; 다음 물건의 횟수
        inc z:rY
        bne L339_
        inc z:rY+1
L339_:
        ; 9362 PULS U
        plx
        stx z:rU+1
        plx
        stx z:rU
        ; 9364 LEAU <<2,U ; 다음 목록 항목
        inc z:rU
        bne L340_
        inc z:rU+1
L340_:
        inc z:rU
        bne L341_
        inc z:rU+1
L341_:
        ; 9366 DECB  ; 한 개 끝
        dec z:rB
        ; 9367 BNE room4_item_loop
        beq *+5
        jmp room4_item_loop
room4_rts:
        ; 9369 RTS
        rts

; ---- headbutt_room5: 방 5의 물건(최대 2개)을 박치기한다
; 오른쪽을 보면 obj7, 왼쪽을 보면 obj8 자리의 물건. 두 번째 물건은 두 번째 회부터 있다.
; 방 4와 같이 세 번 맞으면 부서지고(타일 $D3) heart_open 표시가 켜진다.
headbutt_room5:
        ; 936A LDA <stage ; 방 5만
        lda a:stage
        ; 936C CMPA #$05 ; 다른 방이면 끝
        cmp #$05
        ; 936E BNE room4_rts
        bne room4_rts
        ; 9370 LDA <<-3,X ; 오른쪽을 보고 있는가
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        lda (rP)
        ; 9372 BNE room5_left ; 왼쪽 검사로
        beq *+5
        jmp room5_left
        ; 9374 LDU #obj7_ix ; 물건 1
        ldx #<(obj7_ix)
        stx z:rU
        ldx #>(obj7_ix)
        stx z:rU+1
        ; 9377 LDA <<-8,U ; 이미 부서졌으면 끝
        tax
        clc
        lda z:rU
        adc #<(-8)
        sta z:rP
        lda z:rU+1
        adc #>(-8)
        sta z:rP+1
        txa
        lda (rP)
        ; 9379 CMPA #$D3
        cmp #$D3
        ; 937B BEQ room5_rts
        bne *+5
        jmp room5_rts
        ; 937D LDA <<-$0C,U ; 물건이 0-$10 픽셀 오른쪽
        tax
        clc
        lda z:rU
        adc #<(-12)
        sta z:rP
        lda z:rU+1
        adc #>(-12)
        sta z:rP+1
        txa
        lda (rP)
        ; 937F SUBA <<-$0C,X ; 가로 거리
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        sec
        sbc (rP)
        ; 9381 CMPA #$10
        cmp #$10
        ; 9383 BHI room5_rts
        beq L342_
        bcc *+5
        jmp room5_rts
L342_:
        ; 9385 LDA <<-$0A,U ; 높이는 0-$18 픽셀 위
        tax
        clc
        lda z:rU
        adc #<(-10)
        sta z:rP
        lda z:rU+1
        adc #>(-10)
        sta z:rP+1
        txa
        lda (rP)
        ; 9387 SUBA <<-$0A,X ; 세로 거리
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        sec
        sbc (rP)
        ; 9389 CMPA #$18
        cmp #$18
        ; 938B BHI room5_rts
        beq L343_
        bcc *+5
        jmp room5_rts
L343_:
        ; 938D INC open_timer ; 맞은 횟수. 방 4의 배열과 같은 자리를 쓴다
        inc a:open_timer
        ; 9390 LDA open_timer ; 몇 번째인가
        lda a:open_timer
        ; 9393 CMPA #$02 ; 첫 번째
        cmp #$02
        ; 9395 BCC room5_item1_second
        bcs room5_item1_second
        ; 9397 LDB #$47 ; 첫 번째 모양 $47
        ldx #$47
        stx z:rB
        ; 9399 STB <<-8,U
        tax
        clc
        lda z:rU
        adc #<(-8)
        sta z:rP
        lda z:rU+1
        adc #>(-8)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; 939B BRA room5_rts
        jmp room5_rts
room5_item1_second:
        ; 939D LDB #$4D ; 두 번째 모양 $4D
        ldx #$4D
        stx z:rB
        ; 939F STB <<-8,U
        tax
        clc
        lda z:rU
        adc #<(-8)
        sta z:rP
        lda z:rU+1
        adc #>(-8)
        sta z:rP+1
        txa
        tax
        lda z:rB
        sta (rP)
        sax
        ; 93A1 CMPA #$03 ; 세 번째면 부서진다
        cmp #$03
        ; 93A3 BNE room5_rts
        beq *+5
        jmp room5_rts
        ; 93A5 LDB #$D3 ; 부서진 모양 $D3
        ldx #$D3
        stx z:rB
        ; 93A7 STB <<-8,U
        tax
        clc
        lda z:rU
        adc #<(-8)
        sta z:rP
        lda z:rU+1
        adc #>(-8)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; 93A9 LDU #heart_open_6 ; 드러남 표시: 두 번째 회부터는 6번 칸
        ldx #<(heart_open_6)
        stx z:rU
        ldx #>(heart_open_6)
        stx z:rU+1
        ; 93AC LDA <loops_done ; 첫 회인가
        lda a:loops_done
        ; 93AE BNE room5_item1_open
        bne room5_item1_open
        ; 93B0 LEAU <<1,U ; 첫 회는 물건이 하나뿐이라 7번 칸을 쓴다
        inc z:rU
        bne L344_
        inc z:rU+1
L344_:
room5_item1_open:
        ; 93B2 INC ,U ; 하트가 드러났다
        lda (rU)
        inc a
        sta (rU)
        ; 93B4 CLR open_timer ; 횟수를 비운다
        stz a:open_timer
        ; 93B7 BRA room5_rts
        jmp room5_rts
room5_left:
        ; 93B9 CMPA #$02 ; 왼쪽을 볼 때
        cmp #$02
        ; 93BB BNE room5_rts ; 상하 방향이면 끝
        beq *+5
        jmp room5_rts
        ; 93BD LDA <loops_done ; 첫 회에는 물건 2가 없다
        lda a:loops_done
        ; 93BF BEQ room5_rts
        bne *+5
        jmp room5_rts
        ; 93C1 LDU #obj8_on ; 물건 2는 obj7의 두 번째 스프라이트($2DB4 X, $2DB6 Y, $2DB8 타일)다
        ldx #<(obj8_on)
        stx z:rU
        ldx #>(obj8_on)
        stx z:rU+1
        ; 93C4 LDA <<-8,U ; 이미 부서졌으면 끝
        tax
        clc
        lda z:rU
        adc #<(-8)
        sta z:rP
        lda z:rU+1
        adc #>(-8)
        sta z:rP+1
        txa
        lda (rP)
        ; 93C6 CMPA #$D3
        cmp #$D3
        ; 93C8 BEQ room5_rts
        bne *+5
        jmp room5_rts
        ; 93CA LDA <<-$0C,X ; 물건이 0-$10 픽셀 왼쪽
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        lda (rP)
        ; 93CC SUBA <<-$0C,U ; 가로 거리
        tax
        clc
        lda z:rU
        adc #<(-12)
        sta z:rP
        lda z:rU+1
        adc #>(-12)
        sta z:rP+1
        txa
        sec
        sbc (rP)
        ; 93CE CMPA #$10
        cmp #$10
        ; 93D0 BHI room5_rts
        beq L345_
        bcc *+5
        jmp room5_rts
L345_:
        ; 93D2 LDA <<-$0A,U ; 높이는 0-$18 픽셀 위
        tax
        clc
        lda z:rU
        adc #<(-10)
        sta z:rP
        lda z:rU+1
        adc #>(-10)
        sta z:rP+1
        txa
        lda (rP)
        ; 93D4 SUBA <<-$0A,X ; 세로 거리
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        sec
        sbc (rP)
        ; 93D6 CMPA #$18
        cmp #$18
        ; 93D8 BHI room5_rts
        beq L346_
        bcs room5_rts
L346_:
        ; 93DA INC open_timer2 ; 물건 2의 맞은 횟수
        inc a:open_timer2
        ; 93DD LDA open_timer2 ; 몇 번째인가
        lda a:open_timer2
        ; 93E0 CMPA #$02
        cmp #$02
        ; 93E2 BCC room5_item2_second
        bcs room5_item2_second
        ; 93E4 LDB #$47 ; 첫 번째 모양
        ldx #$47
        stx z:rB
        ; 93E6 STB <<-8,U
        tax
        clc
        lda z:rU
        adc #<(-8)
        sta z:rP
        lda z:rU+1
        adc #>(-8)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; 93E8 BRA room5_rts
        bra room5_rts
room5_item2_second:
        ; 93EA LDB #$4D ; 두 번째 모양
        ldx #$4D
        stx z:rB
        ; 93EC STB <<-8,U
        tax
        clc
        lda z:rU
        adc #<(-8)
        sta z:rP
        lda z:rU+1
        adc #>(-8)
        sta z:rP+1
        txa
        tax
        lda z:rB
        sta (rP)
        sax
        ; 93EE CMPA #$03 ; 세 번째면
        cmp #$03
        ; 93F0 BNE room5_rts
        bne room5_rts
        ; 93F2 LDB #$D3 ; 부서진 모양으로 바꾸고
        ldx #$D3
        stx z:rB
        ; 93F4 STB <<-8,U
        tax
        clc
        lda z:rU
        adc #<(-8)
        sta z:rP
        lda z:rU+1
        adc #>(-8)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; 93F6 INC heart_open_7 ; 하트가 드러났다
        inc a:heart_open_7
        ; 93F9 CLR open_timer2 ; 횟수를 비운다
        stz a:open_timer2
room5_rts:
        ; 93FC RTS
        rts

; ---- headbutt_secret: 방별 숨은 보너스 검사로 갈라진다 (박치기할 때 한 번)
headbutt_secret:
        ; 9433 LDA <stage ; 방 1, 3에는 없다
        lda a:stage
        ; 9435 CMPA #$01 ; 방 1
        cmp #$01
        ; 9437 BEQ secret_rts
        beq secret_rts
        ; 9439 CMPA #$03 ; 방 3
        cmp #$03
        ; 943B BEQ secret_rts
        beq secret_rts
        ; 943D LDU #secret_tbl ; 방별 처리 표
        ldx #<(secret_tbl)
        stx z:rU
        ldx #>(secret_tbl)
        stx z:rU+1
        ; 9440 LSLA  ; 2바이트 항목
        asl a
        ; 9441 JMP [A,U]
        tax
        jmp (T_9441,x)
secret_rts:
        ; 9443 RTS
        rts

; ---- secret_room0: 방 0의 숨은 보너스. obj16을 위로 세 번 박치기하면 나온다
; 맞은 횟수는 주인공 +$18에 센다(방 2, 4도 같다). obj16 앞이 아니면 대신 앉은 학생에게 맞았는지 본다.
secret_room0:
        ; 9444 LDA <<-3,X ; 위를 보고 있을 때만
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        lda (rP)
        ; 9446 CMPA #$03
        cmp #$03
        ; 9448 BNE secret_rts
        bne secret_rts
        ; 944A LDA <secret_flags ; 이미 얻었으면 학생 검사로
        lda a:secret_flags
        ; 944C BITA #$04
        bit #$04
        ; 944E BNE secret_room0_student
        beq *+5
        jmp secret_room0_student
        ; 9450 LDU #obj16_ix ; obj16 = 교탁
        ldx #<(obj16_ix)
        stx z:rU
        ldx #>(obj16_ix)
        stx z:rU+1
        ; 9453 LDA <<-$0C,U ; 좌우 $10 픽셀 이내
        tax
        clc
        lda z:rU
        adc #<(-12)
        sta z:rP
        lda z:rU+1
        adc #>(-12)
        sta z:rP+1
        txa
        lda (rP)
        ; 9455 SUBA <<-$0C,X
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        sec
        sbc (rP)
        ; 9457 ADDA #$10
        clc
        adc #$10
        ; 9459 CMPA #$20
        cmp #$20
        ; 945B BHI secret_room0_student
        beq L348_
        bcc *+5
        jmp secret_room0_student
L348_:
        ; 945D LDA <<-$0A,U ; 0-$20 픽셀 위
        tax
        clc
        lda z:rU
        adc #<(-10)
        sta z:rP
        lda z:rU+1
        adc #>(-10)
        sta z:rP+1
        txa
        lda (rP)
        ; 945F SUBA <<-$0A,X
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        sec
        sbc (rP)
        ; 9461 CMPA #$20
        cmp #$20
        ; 9463 BHI secret_room0_student ; 멀면 학생 검사로
        beq L349_
        bcc *+5
        jmp secret_room0_student
L349_:
        ; 9465 INC <<8,X ; 맞은 횟수 +1
        ldy #8
        lda (rX),y
        inc a
        sta (rX),y
        ; 9467 LDA <<8,X ; 몇 번째 박치기인가
        ldy #8
        lda (rX),y
        ; 9469 CMPA #$03 ; 세 번째에만 나온다
        cmp #$03
        ; 946B BNE secret_rts
        beq *+5
        jmp secret_rts
        ; 946D CLR <<8,X ; 횟수를 비운다
        ldy #8
        cla
        sta (rX),y
        ; 946F LDA <<-$0C,U ; 보너스 물건은 obj16의 가운데 위
        tax
        clc
        lda z:rU
        adc #<(-12)
        sta z:rP
        lda z:rU+1
        adc #>(-12)
        sta z:rP+1
        txa
        lda (rP)
        ; 9471 ADDA #$08
        clc
        adc #$08
        ; 9473 STA bonus_obj_x ; 보너스 물건의 X
        sta a:bonus_obj_x
        ; 9476 LDB <<-$0A,U ; Y는 $10 위
        tax
        clc
        lda z:rU
        adc #<(-10)
        sta z:rP
        lda z:rU+1
        adc #>(-10)
        sta z:rP+1
        txa
        tax
        lda (rP)
        sta z:rB
        sax
        ; 9478 ADDB #$10
        tax
        lda z:rB
        clc
        adc #$10
        sta z:rB
        sax
        ; 947A STB bonus_obj_y
        ldx z:rB
        stx a:bonus_obj_y
        ; 947D ADDB #$10 ; 점수는 거기서 다시 $10 위
        tax
        lda z:rB
        clc
        adc #$10
        sta z:rB
        sax
        ; 947F TFR D,U ; U = 점수 좌표
        ldx z:rB
        stx z:rU
        sta z:rU+1
        ; 9481 LDD #$4C70 ; 보너스 물건의 타일 $4C
        ldx #$70
        stx z:rB
        lda #$4C
        ; 9484 STD bonus_obj_tile
        sta a:bonus_obj_tile
        ldx z:rB
        stx a:bonus_obj_tile+1
        ; 9487 LDA #$80 ; 128프레임 동안 보인다
        lda #$80
        ; 9489 STA bonus_obj_time
        sta a:bonus_obj_time
        ; 948C INC bonus_obj_on ; 보너스 물건을 켠다
        inc a:bonus_obj_on
        ; 948F LDA #$04 ; 점수 종류 4 = 1000점
        lda #$04
        ; 9491 JSR award_points ; 점수를 띄운다
        jsr far_s_award_points
        ; 9494 LDA <secret_flags ; 다시 나오지 않게 표시
        lda a:secret_flags
        ; 9496 ORA #$04
        ora #$04
        ; 9498 STA <secret_flags
        sta a:secret_flags
        ; 949A BRA secret_room0_rts
        bra secret_room0_rts
secret_room0_student:
        ; 949C JSR find_student_narrow ; 가까운 학생(좌우 8, 위로 $0E 픽셀)을 찾는다
        jsr find_student_narrow
        ; 949F BCC secret_room0_rts ; 없으면 끝
        bcc secret_room0_rts
        ; 94A1 CLR <$23,U ; 아래에서 박치기하면 기다리지 않고 그 학생을 다시 밀 수 있다
        ldy #35
        cla
        sta (rU),y
secret_room0_rts:
        ; 94A4 RTS
        rts

; ---- secret_room1: 방 1에는 숨은 보너스가 없다
secret_room1:
        ; 94A5 RTS
        rts

; ---- secret_room2: 방 2의 숨은 보너스. X $A8 근처 위쪽 벽을 세 번 박치기하면 나온다
secret_room2:
        ; 94A6 LDA <<-3,X ; 위를 보고 있을 때만
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        lda (rP)
        ; 94A8 CMPA #$03
        cmp #$03
        ; 94AA BNE secret_room2_rts
        beq *+5
        jmp secret_room2_rts
        ; 94AC LDA <secret_flags ; 이미 얻었으면 끝
        lda a:secret_flags
        ; 94AE BITA #$10
        bit #$10
        ; 94B0 BNE secret_room2_rts
        beq *+5
        jmp secret_room2_rts
        ; 94B2 LDA #$A8 ; X가 $A0-$B0
        lda #$A8
        ; 94B4 SUBA <<-$0C,X ; 주인공과의 차이
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        sec
        sbc (rP)
        ; 94B6 ADDA #$08
        clc
        adc #$08
        ; 94B8 CMPA #$10
        cmp #$10
        ; 94BA BHI secret_room2_rts
        beq L350_
        bcc *+5
        jmp secret_room2_rts
L350_:
        ; 94BC LDA #$A0 ; Y가 $A0보다 커야 한다(위쪽 벽)
        lda #$A0
        ; 94BE SUBA <<-$0A,X
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        sec
        sbc (rP)
        ; 94C0 BCC secret_room2_rts
        bcc *+5
        jmp secret_room2_rts
        ; 94C2 INC <<8,X ; 세 번째 박치기에서만
        ldy #8
        lda (rX),y
        inc a
        sta (rX),y
        ; 94C4 LDA <<8,X ; 몇 번째 박치기인가
        ldy #8
        lda (rX),y
        ; 94C6 CMPA #$03
        cmp #$03
        ; 94C8 BNE secret_room2_rts
        beq *+5
        jmp secret_room2_rts
        ; 94CA CLR <<8,X ; 횟수를 비운다
        ldy #8
        cla
        sta (rX),y
        ; 94CC LDU #bonus_obj_ix ; 보너스 물건을 쓴다
        ldx #<(bonus_obj_ix)
        stx z:rU
        ldx #>(bonus_obj_ix)
        stx z:rU+1
        ; 94CF LDD #$4470 ; 타일 $44
        ldx #$70
        stx z:rB
        lda #$44
        ; 94D2 STD <<-8,U ; 보너스 물건의 모양
        tax
        clc
        lda z:rU
        adc #<(-8)
        sta z:rP
        lda z:rU+1
        adc #>(-8)
        sta z:rP+1
        txa
        sta (rP)
        lda z:rB
        ldy #1
        sta (rP),y
        ; 94D4 LDA <<-$0C,X ; 주인공 머리 위에 나타난다
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        lda (rP)
        ; 94D6 STA <<-$0C,U
        tax
        clc
        lda z:rU
        adc #<(-12)
        sta z:rP
        lda z:rU+1
        adc #>(-12)
        sta z:rP+1
        txa
        sta (rP)
        ; 94D8 LDB <<-$0A,X ; $14 픽셀 위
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
        ; 94DA ADDB #$14
        tax
        lda z:rB
        clc
        adc #$14
        sta z:rB
        sax
        ; 94DC STB <<-$0A,U
        tax
        clc
        lda z:rU
        adc #<(-10)
        sta z:rP
        lda z:rU+1
        adc #>(-10)
        sta z:rP+1
        txa
        tax
        lda z:rB
        sta (rP)
        sax
        ; 94DE ADDB #$10 ; 점수는 $10 더 위
        tax
        lda z:rB
        clc
        adc #$10
        sta z:rB
        sax
        ; 94E0 TFR D,U ; U = 점수 좌표
        ldx z:rB
        stx z:rU
        sta z:rU+1
        ; 94E2 LDA #$04 ; 점수 종류 4 = 1000점
        lda #$04
        ; 94E4 JSR award_points ; 점수를 띄운다
        jsr far_s_award_points
        ; 94E7 INC bonus_obj_on ; 보너스 물건을 켠다
        inc a:bonus_obj_on
        ; 94EA LDA #$80 ; 128프레임 동안 보인다
        lda #$80
        ; 94EC STA bonus_obj_time
        sta a:bonus_obj_time
        ; 94EF LDA <secret_flags ; 다시 나오지 않게 표시
        lda a:secret_flags
        ; 94F1 ORA #$10
        ora #$10
        ; 94F3 STA <secret_flags
        sta a:secret_flags
secret_room2_rts:
        ; 94F5 RTS
        rts

; ---- secret_room3: 방 3에는 숨은 보너스가 없다
secret_room3:
        ; 94F6 RTS
        rts

; ---- secret_room4: 방 4의 숨은 보너스. secret_room4_x 자리의 위쪽 벽을 세 번 박치기하면 나온다
secret_room4:
        ; 94F7 LDA <secret_flags ; 이미 얻었으면 끝
        lda a:secret_flags
        ; 94F9 BITA #$20
        bit #$20
        ; 94FB BNE secret_room4_rts
        beq *+5
        jmp secret_room4_rts
        ; 94FD LDA <<-3,X ; 위를 보고 있을 때만
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        lda (rP)
        ; 94FF CMPA #$03
        cmp #$03
        ; 9501 BNE secret_room4_rts
        beq *+5
        jmp secret_room4_rts
        ; 9503 LDA <<-$0A,X ; 위쪽 벽 가까이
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
        ; 9505 CMPA #$A5
        cmp #$A5
        ; 9507 BCS secret_room4_rts
        bcs *+5
        jmp secret_room4_rts
        ; 9509 LDA <loops_done ; 회차별 자리의 X
        lda a:loops_done
        ; 950B ANDA #$03 ; 네 가지를 되풀이
        and #$03
        ; 950D LDU #secret_room4_x
        ldx #<(secret_room4_x)
        stx z:rU
        ldx #>(secret_room4_x)
        stx z:rU+1
        ; 9510 LDA A,U
        tay
        lda (rU),y
        ; 9512 TFR A,B ; A에는 자리의 X를 남긴다
        sta z:rB
        ; 9514 SUBB <<-$0C,X ; 주인공과의 차이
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
        lda z:rB
        sec
        sbc (rP)
        sta z:rB
        sax
        ; 9516 ADDB #$05 ; 좌우 5픽셀 이내
        tax
        lda z:rB
        clc
        adc #$05
        sta z:rB
        sax
        ; 9518 CMPB #$0A
        ldx z:rB
        cpx #$0A
        ; 951A BHI secret_room4_rts
        beq L351_
        bcs secret_room4_rts
L351_:
        ; 951C INC <<8,X ; 세 번째 박치기에서만
        ldy #8
        tax
        lda (rX),y
        inc a
        sta (rX),y
        sax
        ; 951E LDB <<8,X ; 몇 번째 박치기인가
        tax
        ldy #8
        lda (rX),y
        sta z:rB
        sax
        ; 9520 CMPB #$03
        ldx z:rB
        cpx #$03
        ; 9522 BNE secret_room4_rts
        bne secret_room4_rts
        ; 9524 CLR <<8,X ; 횟수를 비운다
        ldy #8
        tax
        cla
        sta (rX),y
        sax
        ; 9526 STA bonus_obj_x ; 보너스 물건의 위치
        sta a:bonus_obj_x
        ; 9529 LDB #$C0 ; Y는 $C0 고정
        ldx #$C0
        stx z:rB
        ; 952B STB bonus_obj_y
        ldx z:rB
        stx a:bonus_obj_y
        ; 952E INC bonus_obj_on ; 보너스 물건을 켠다
        inc a:bonus_obj_on
        ; 9531 ADDB #$10 ; 점수는 $10 위
        tax
        lda z:rB
        clc
        adc #$10
        sta z:rB
        sax
        ; 9533 TFR D,U ; U = 점수 좌표
        ldx z:rB
        stx z:rU
        sta z:rU+1
        ; 9535 LDA #$04 ; 점수 종류 4 = 1000점
        lda #$04
        ; 9537 JSR award_points ; 점수를 띄운다
        jsr far_s_award_points
        ; 953A LDD #$4570 ; 타일 $45
        ldx #$70
        stx z:rB
        lda #$45
        ; 953D STD bonus_obj_tile
        sta a:bonus_obj_tile
        ldx z:rB
        stx a:bonus_obj_tile+1
        ; 9540 LDA #$80 ; 128프레임 동안 보인다
        lda #$80
        ; 9542 STA bonus_obj_time
        sta a:bonus_obj_time
        ; 9545 LDA <secret_flags ; 다시 나오지 않게 표시
        lda a:secret_flags
        ; 9547 ORA #$20
        ora #$20
        ; 9549 STA <secret_flags
        sta a:secret_flags
secret_room4_rts:
        ; 954B RTS
        rts

; ---- secret_room5: 방 5의 숨은 보너스. 머리 타일이 $D7인 상대를 박치기하면 나온다
secret_room5:
        ; 954C LDA tile_d7_hits ; 이번 박치기에서 맞혔는가 (butt_hit이 센다)
        lda a:tile_d7_hits
        ; 954F BEQ secret_room5_rts
        beq secret_room5_rts
        ; 9551 CLR tile_d7_hits ; 이번 표시는 다 썼다
        stz a:tile_d7_hits
        ; 9554 LDA <secret_flags ; 다시 나오지 않게 표시
        lda a:secret_flags
        ; 9556 ORA #$08
        ora #$08
        ; 9558 STA <secret_flags
        sta a:secret_flags
        ; 955A LDD #$80C0 ; 위쪽 가운데 고정 위치 X $80, Y $C0
        ldx #$C0
        stx z:rB
        lda #$80
        ; 955D STA bonus_obj_x
        sta a:bonus_obj_x
        ; 9560 STB bonus_obj_y
        ldx z:rB
        stx a:bonus_obj_y
        ; 9563 INC bonus_obj_on ; 보너스 물건을 켠다
        inc a:bonus_obj_on
        ; 9566 ADDB #$10 ; 점수는 $10 위
        tax
        lda z:rB
        clc
        adc #$10
        sta z:rB
        sax
        ; 9568 TFR D,U ; U = 점수 좌표
        ldx z:rB
        stx z:rU
        sta z:rU+1
        ; 956A LDA #$04 ; 점수 종류 4 = 1000점
        lda #$04
        ; 956C JSR award_points ; 점수를 띄운다
        jsr far_s_award_points
        ; 956F LDD #$4A70 ; 타일 $4A
        ldx #$70
        stx z:rB
        lda #$4A
        ; 9572 STD bonus_obj_tile
        sta a:bonus_obj_tile
        ldx z:rB
        stx a:bonus_obj_tile+1
        ; 9575 LDA #$80 ; 128프레임 동안 보인다
        lda #$80
        ; 9577 STA bonus_obj_time
        sta a:bonus_obj_time
secret_room5_rts:
        ; 957A RTS
        rts

; ---- secret_room6: 방 6에는 숨은 보너스가 없다
secret_room6:
        ; 957B RTS
        rts
