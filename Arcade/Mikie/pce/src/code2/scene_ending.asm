; CODE2: 아케이드 코드 BDC3 - C070 를 옮긴 것(원본: src/main/scene_ending.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- secret_copyright: 데모에서 특정 조작을 네 번 하면 숨은 문구를 잠깐 보여준다
; "THIS SOFTWARE IS / AN ORIGINAL PRODUCT / OF KONAMI". START1을 누르는 순간 1P 위 + 2P 아래만 눌려 있으면 한 번으로 센다($6F04).
; 네 번이면 $2FBB = 8이 되고($6F26), 여기서 매번 줄여 가며 그리다가 0이 되면 지운다.
secret_copyright:
        ; BDC3 LDA secret_timer ; 남은 횟수
        lda a:secret_timer
        ; BDC6 BEQ loc_BE09 ; 요청이 없으면 끝
        bne *+5
        jmp loc_BE09
        ; BDC8 DEC secret_timer ; 하나 줄이고
        dec a:secret_timer
        ; BDCB BEQ secret_erase ; 0이 되었으면 지운다
        beq secret_erase
        ; BDCD LDU #secret_text1 ; 첫째 줄
        ldx #<(secret_text1)
        stx z:rU
        ldx #>(secret_text1)
        stx z:rU+1
        ; BDD0 BSR secret_line
        jsr secret_line
        ; BDD2 LDU #secret_text2 ; 둘째 줄
        ldx #<(secret_text2)
        stx z:rU
        ldx #>(secret_text2)
        stx z:rU+1
        ; BDD5 BSR secret_line
        jsr secret_line
        ; BDD7 LDU #secret_text3 ; 셋째 줄은 아래로 이어서
        ldx #<(secret_text3)
        stx z:rU
        ldx #>(secret_text3)
        stx z:rU+1

; ---- secret_line: 문구 한 줄을 그린다. U = 화면 위치(2바이트), 글자..., $3F
secret_line:
        ; BDDA LDX ,U++ ; 화면 위치
        lda (rU)
        sta z:rX+1
        ldy #1
        lda (rU),y
        sta z:rX
        inc z:rU
        bne L571_
        inc z:rU+1
L571_:
        inc z:rU
        bne L572_
        inc z:rU+1
L572_:
        ; BDDC LDB #$C4 ; 색 속성
        ldx #$C4
        stx z:rB
secret_char:
        ; BDDE LDA ,U+ ; 다음 글자
        lda (rU)
        inc z:rU
        bne L573_
        inc z:rU+1
L573_:
        ; BDE0 CMPA #$3F ; $3F = 끝
        cmp #$3F
        ; BDE2 BEQ loc_BE09
        beq loc_BE09
        ; BDE4 SUBA #$30 ; ASCII에서 $30을 빼면 타일 번호 (@ = 빈칸 $10)
        sec
        sbc #$30
        ; BDE6 STA ,X ; 비디오 RAM에 글자
        jsr vstA_X0
        ; BDE8 STB >-$400,X ; 색 RAM
        ldx #$00
        ldy #$FC
        jsr vstB_X
        ; BDEC LEAX <$20,X ; 다음 글자 자리
        tay
        clc
        lda z:rX
        adc #32
        sta z:rX
        bcc L574_
        inc z:rX+1
L574_:
        tya
        ; BDEF BRA secret_char
        bra secret_char

; ---- secret_erase: 숨은 문구 세 줄을 빈칸으로 덮는다
secret_erase:
        ; BDF1 LDX #vram_secret1 ; 첫째 줄
        ldx #<(vram_secret1)
        stx z:rX
        ldx #>(vram_secret1)
        stx z:rX+1
        ; BDF4 BSR secret_erase_line
        jsr secret_erase_line
        ; BDF6 LDX #vram_secret2 ; 둘째 줄
        ldx #<(vram_secret2)
        stx z:rX
        ldx #>(vram_secret2)
        stx z:rX+1
        ; BDF9 BSR secret_erase_line
        jsr secret_erase_line
        ; BDFB LDX #vram_secret3 ; 셋째 줄은 아래로 이어서
        ldx #<(vram_secret3)
        stx z:rX
        ldx #>(vram_secret3)
        stx z:rX+1

; ---- secret_erase_line: X부터 24글자를 빈칸으로 채운다. 색 RAM은 그대로 둔다
secret_erase_line:
        ; BDFE LDD #$1018 ; A = 빈칸 타일 $10, B = 24글자
        ldx #$18
        stx z:rB
        lda #$10
secret_blank:
        ; BE01 STA ,X ; 빈칸 한 글자
        jsr vstA_X0
        ; BE03 LEAX <$20,X ; 다음 글자 자리
        tay
        clc
        lda z:rX
        adc #32
        sta z:rX
        bcc L575_
        inc z:rX+1
L575_:
        tya
        ; BE06 DECB
        dec z:rB
        ; BE07 BNE secret_blank
        bne secret_blank
loc_BE09:
        ; BE09 RTS
        rts

; ---- garden_scenery: 방 6에서 기다리는 인물과 위쪽을 흐르는 두 물체를 처리한다
; 흐르는 물체(타일 $A8/$A9와 $AA)는 구름이다. 화면 끝에 닿으면 준비 표시를 지워 처음 위치에서 다시 시작한다.
garden_scenery:
        ; BE0A LDA cloud1_ready ; 물체 1이 준비되었는가
        lda a:cloud1_ready
        ; BE0D BNE cloud2_check ; 이미 놓았으면 건너뛴다
        beq *+5
        jmp cloud2_check
        ; BE0F LDX #obj13_ix ; 기다리는 인물
        ldx #<(obj13_ix)
        stx z:rX
        ldx #>(obj13_ix)
        stx z:rX+1
        ; BE12 LDA #$01 ; 두 스프라이트를 켠다
        lda #$01
        ; BE14 STA <<-$10,X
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
        ; BE16 STA <$18,X
        ldy #24
        sta (rX),y
        ; BE19 LDB #$04 ; 제자리 애니메이션 4번
        ldx #$04
        stx z:rB
        ; BE1B LDU #npc_anims ; 기다리는 인물의 애니메이션 표
        ldx #<(npc_anims)
        stx z:rU
        ldx #>(npc_anims)
        stx z:rU+1
        ; BE1E JSR anim_set
        jsr far_s_anim_set
        ; BE21 LDX #obj13_ix ; 자리: X = $90, Y = $A0
        ldx #<(obj13_ix)
        stx z:rX
        ldx #>(obj13_ix)
        stx z:rX+1
        ; BE24 LDD #$A0B0 ; 아래쪽 Y = $A0, 위쪽 Y = $B0
        ldx #$B0
        stx z:rB
        lda #$A0
        ; BE27 STA <<-$0A,X ; 아래쪽 스프라이트
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        sta (rP)
        ; BE29 STB <$1E,X ; 위쪽 스프라이트
        lda z:rB
        ldy #30
        sta (rX),y
        ; BE2C LDA #$90 ; 가로 위치
        lda #$90
        ; BE2E STA <<-$0C,X
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        sta (rP)
        ; BE30 STA <$1C,X
        ldy #28
        sta (rX),y
        ; BE33 LDX #obj12_ix ; 흐르는 물체 1은 옆으로 두 칸
        ldx #<(obj12_ix)
        stx z:rX
        ldx #>(obj12_ix)
        stx z:rX+1
        ; BE36 LDA #$02
        lda #$02
        ; BE38 STA <tmp_50 ; 스프라이트 두 개
        sta a:tmp_50
        ; BE3A LDU #cloud1_sprites ; X, Y, 타일, 속성 목록
        ldx #<(cloud1_sprites)
        stx z:rU
        ldx #>(cloud1_sprites)
        stx z:rU+1
cloud1_setup:
        ; BE3D LDA #$01 ; 두 칸 모두 켠다
        lda #$01
        ; BE3F STA <<-$10,X ; 첫 스프라이트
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
        ; BE41 STA <$18,X
        ldy #24
        sta (rX),y
        ; BE44 STA cloud1_ready ; 준비 완료
        sta a:cloud1_ready
        ; BE47 LDD ,U++ ; X, Y
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L576_
        inc z:rU+1
L576_:
        inc z:rU
        bne L577_
        inc z:rU+1
L577_:
        ; BE49 STA <<-$0C,X
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        sta (rP)
        ; BE4B STB <<-$0A,X
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; BE4D LDD ,U++ ; 타일과 속성
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L578_
        inc z:rU+1
L578_:
        inc z:rU
        bne L579_
        inc z:rU+1
L579_:
        ; BE4F STD <<-8,X
        tax
        clc
        lda z:rX
        adc #<(-8)
        sta z:rP
        lda z:rX+1
        adc #>(-8)
        sta z:rP+1
        txa
        sta (rP)
        lda z:rB
        ldy #1
        sta (rP),y
        ; BE51 LEAX <$28,X ; 두 번째 스프라이트는 +$28
        tay
        clc
        lda z:rX
        adc #40
        sta z:rX
        bcc L580_
        inc z:rX+1
L580_:
        tya
        ; BE54 DEC <tmp_50
        dec a:tmp_50
        ; BE56 BNE cloud1_setup
        beq *+5
        jmp cloud1_setup
cloud2_check:
        ; BE58 LDA cloud2_ready ; 흐르는 물체 2
        lda a:cloud2_ready
        ; BE5B BNE garden_drift ; 준비되었으면 바로 이동으로
        bne garden_drift
        ; BE5D LDX #sub0_ix ; 한 칸짜리(sub0)
        ldx #<(sub0_ix)
        stx z:rX
        ldx #>(sub0_ix)
        stx z:rX+1
        ; BE60 LDA #$01 ; 켜고 준비 표시도 1로
        lda #$01
        ; BE62 STA <<-$10,X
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
        ; BE64 STA cloud2_ready ; 준비 완료
        sta a:cloud2_ready
        ; BE67 LDD #$AA70 ; 타일 $AA, 속성 $70
        ldx #$70
        stx z:rB
        lda #$AA
        ; BE6A STD <<-8,X
        tax
        clc
        lda z:rX
        adc #<(-8)
        sta z:rP
        lda z:rX+1
        adc #>(-8)
        sta z:rP+1
        txa
        sta (rP)
        lda z:rB
        ldy #1
        sta (rP),y
        ; BE6C LDD #$08C8 ; 왼쪽 X = 8, Y = $C8에서 시작
        ldx #$C8
        stx z:rB
        lda #$08
        ; BE6F STA <<-$0C,X
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        sta (rP)
        ; BE71 STB <<-$0A,X
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)

; ---- garden_drift: 기다리는 인물의 애니메이션과 흐르는 물체 이동 (방 6, 7 공용)
; 처음 위치를 넣을 때 X의 하위 바이트는 그대로 두므로, 물체 1은 시작 X = 끝 X($F8)인데도 몇 프레임 뒤 $F9로 넘어가 다시 흐른다.
garden_drift:
        ; BE73 LDA scene_on ; 방 7의 연출 중에는
        lda a:scene_on
        ; BE76 BNE loc_BE7E
        bne loc_BE7E
        ; BE78 LDX #obj13_ix ; 연출 쪽이 인물을 움직인다
        ldx #<(obj13_ix)
        stx z:rX
        ldx #>(obj13_ix)
        stx z:rX+1
        ; BE7B JSR anim_step
        jsr far_s_anim_step
loc_BE7E:
        ; BE7E LDX #obj12_ix ; 흐르는 물체 1
        ldx #<(obj12_ix)
        stx z:rX
        ldx #>(obj12_ix)
        stx z:rX+1
        ; BE81 LDD <<-$0C,X ; 프레임당 3/16픽셀 오른쪽으로
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        ldy #1
        lda (rP),y
        sta z:rB
        dey
        lda (rP),y
        ; BE83 ADDD #$0030
        tax
        clc
        lda z:rB
        adc #$30
        sta z:rB
        txa
        adc #$00
        ; BE86 STD <<-$0C,X
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        sta (rP)
        tax
        lda z:rB
        ldy #1
        sta (rP),y
        sax
        ; BE88 ADDA #$10 ; 오른쪽 절반은 16픽셀 옆
        clc
        adc #$10
        ; BE8A STA <$1C,X
        ldy #28
        sta (rX),y
        ; BE8D LDA <<-$0C,X ; X $F8에 오면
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
        ; BE8F CMPA #$F8 ; 화면 오른쪽 끝
        cmp #$F8
        ; BE91 BNE loc_BE99
        bne loc_BE99
        ; BE93 CLR obj12_on ; 끄고
        stz a:obj12_on
        ; BE96 CLR cloud1_ready ; 다시 준비하게 한다
        stz a:cloud1_ready
loc_BE99:
        ; BE99 LDX #sub0_ix ; 흐르는 물체 2
        ldx #<(sub0_ix)
        stx z:rX
        ldx #>(sub0_ix)
        stx z:rX+1
        ; BE9C LDD <<-$0C,X ; 프레임당 1/4픽셀 오른쪽으로
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        ldy #1
        lda (rP),y
        sta z:rB
        dey
        lda (rP),y
        ; BE9E ADDD #$0040
        tax
        clc
        lda z:rB
        adc #$40
        sta z:rB
        txa
        adc #$00
        ; BEA1 STD <<-$0C,X
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        sta (rP)
        lda z:rB
        ldy #1
        sta (rP),y
        ; BEA3 LDA <<-$0C,X ; X $E8에 오면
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
        ; BEA5 CMPA #$E8 ; 화면 오른쪽 끝
        cmp #$E8
        ; BEA7 BNE ending_ride
        bne ending_ride
        ; BEA9 CLR sub0_on ; 끄고
        stz a:sub0_on
        ; BEAC CLR cloud2_ready ; 다시 준비하게 한다
        stz a:cloud2_ready

; ---- ending_ride: 방 7의 빨간 자동차(obj1)을 처리한다
; 왼쪽에서 들어와 X = $78에 서고, 두 사람이 타면(scene_boarded) $90프레임 떨다가 오른쪽으로 떠난다. 다 떠나면 ending_done을 켠다.
ending_ride:
        ; BEAF LDA car_state ; 0이면 아직 나올 때가 아니다
        lda a:car_state
        ; BEB2 BEQ loc_BEF7 ; 나올 때가 아니면 끝
        bne *+5
        jmp loc_BEF7
        ; BEB4 LDX #obj1_ix
        ldx #<(obj1_ix)
        stx z:rX
        ldx #>(obj1_ix)
        stx z:rX+1
        ; BEB7 LDA car_ready ; 준비되었으면 이동으로
        lda a:car_ready
        ; BEBA BNE ride_move ; 이미 놓았으면 이동
        beq *+5
        jmp ride_move
        ; BEBC LDA #$02 ; 스프라이트 두 개
        lda #$02
        ; BEBE STA <tmp_50
        sta a:tmp_50
        ; BEC0 LDU #ride_sprites_in ; 들어올 때의 그림 (빈 탈것)
        ldx #<(ride_sprites_in)
        stx z:rU
        ldx #>(ride_sprites_in)
        stx z:rU+1
        ; BEC3 LDA scene_boarded ; 두 사람이 탔으면
        lda a:scene_boarded
        ; BEC6 BEQ ride_setup ; 아직 안 탔으면 빈 그림
        beq ride_setup
        ; BEC8 LDU #ride_sprites_out ; 탄 그림을 서 있던 자리에
        ldx #<(ride_sprites_out)
        stx z:rU
        ldx #>(ride_sprites_out)
        stx z:rU+1
ride_setup:
        ; BECB LDA #$01 ; 두 칸 모두 켠다
        lda #$01
        ; BECD STA <<-$10,X ; 첫 스프라이트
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
        ; BECF STA <$18,X
        ldy #24
        sta (rX),y
        ; BED2 STA car_ready ; 준비 완료
        sta a:car_ready
        ; BED5 LDD ,U++ ; X, Y
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L581_
        inc z:rU+1
L581_:
        inc z:rU
        bne L582_
        inc z:rU+1
L582_:
        ; BED7 STA <<-$0C,X
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        sta (rP)
        ; BED9 STB <<-$0A,X
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; BEDB LDD ,U++ ; 타일과 속성
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L583_
        inc z:rU+1
L583_:
        inc z:rU
        bne L584_
        inc z:rU+1
L584_:
        ; BEDD STD <<-8,X
        tax
        clc
        lda z:rX
        adc #<(-8)
        sta z:rP
        lda z:rX+1
        adc #>(-8)
        sta z:rP+1
        txa
        sta (rP)
        lda z:rB
        ldy #1
        sta (rP),y
        ; BEDF LEAX <$28,X ; 두 번째 스프라이트
        tay
        clc
        lda z:rX
        adc #40
        sta z:rX
        bcc L585_
        inc z:rX+1
L585_:
        tya
        ; BEE2 DEC <tmp_50
        dec a:tmp_50
        ; BEE4 BNE ride_setup
        beq *+5
        jmp ride_setup
        ; BEE6 LDD #$D0D0 ; 우선순위 비트를 켠 색 네 칸:
        ldx #$D0
        stx z:rB
        lda #$D0
        ; BEE9 LDU #$5050 ; 이 칸들은 스프라이트보다 앞에 보인다
        ldx #$50
        stx z:rU
        ldx #$50
        stx z:rU+1
        ; BEEC LDX #cram_scene_front1 ; 첫 두 칸의 주소
        ldx #<(cram_scene_front1)
        stx z:rX
        ldx #>(cram_scene_front1)
        stx z:rX+1
        ; BEEF LDY #cram_scene_front2 ; 둘째 두 칸의 주소
        ldx #<(cram_scene_front2)
        stx z:rY
        ldx #>(cram_scene_front2)
        stx z:rY+1
        ; BEF3 STD ,X ; 첫 두 칸
        jsr vstD_X0
        ; BEF5 STU ,Y ; 둘째 두 칸
        jsr vstU_Y0
loc_BEF7:
        ; BEF7 RTS
        rts
ride_move:
        ; BEF8 LDA car_state ; 이미 섰는가
        lda a:car_state
        ; BEFB CMPA #$02 ; 섰으면
        cmp #$02
        ; BEFD BEQ ride_wait
        beq ride_wait
        ; BEFF LDX #obj1_ix ; 들어오는 중
        ldx #<(obj1_ix)
        stx z:rX
        ldx #>(obj1_ix)
        stx z:rX+1
        ; BF02 LDD <<-$0C,X
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        ldy #1
        lda (rP),y
        sta z:rB
        dey
        lda (rP),y
        ; BF04 ADDD #$00FF ; 프레임당 약 1픽셀 오른쪽으로 (X는 $F8에서 0으로 돌아 들어온다)
        tax
        clc
        lda z:rB
        adc #$FF
        sta z:rB
        txa
        adc #$00
        ; BF07 STD <<-$0C,X
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        sta (rP)
        tax
        lda z:rB
        ldy #1
        sta (rP),y
        sax
        ; BF09 ADDA #$10 ; 오른쪽 절반은 16픽셀 옆
        clc
        adc #$10
        ; BF0B STA <$1C,X
        ldy #28
        sta (rX),y
        ; BF0E LDA <<-$0C,X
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
        ; BF10 CMPA #$78 ; 가운데 X $78에 오면
        cmp #$78
        ; BF12 BNE loc_BEF7 ; 아직 가는 중
        bne loc_BEF7
        ; BF14 LDA #$02 ; 선다
        lda #$02
        ; BF16 STA car_state
        sta a:car_state
ride_wait:
        ; BF19 LDA scene_boarded ; 두 사람이 탔는가
        lda a:scene_boarded
        ; BF1C BEQ loc_BEF7 ; 아직이면 기다린다
        beq loc_BEF7
        ; BF1E LDA car_shake_time ; 처음 온 것이면
        lda a:car_shake_time
        ; BF21 BNE ride_shake
        bne ride_shake
        ; BF23 CLR car_ready ; 탄 그림으로 다시 준비
        stz a:car_ready
        ; BF26 JSR ending_ride ; 자기 자신을 불러 스프라이트를 새로 놓는다
        jsr ending_ride
        ; BF29 JSR snd_ending_ride ; 떠나는 음악
        jsr snd_ending_ride
ride_shake:
        ; BF2C LDA car_shake_time ; $90프레임 동안
        lda a:car_shake_time
        ; BF2F CMPA #$90 ; 떠는 시간이 끝났는가
        cmp #$90
        ; BF31 BEQ ride_leave ; 떨고 나면 출발
        beq ride_leave
        ; BF33 INC car_shake_time ; 떤 시간
        inc a:car_shake_time
        ; BF36 INC car_shake_step ; 8프레임 주기
        inc a:car_shake_step
        ; BF39 LDX #obj1_ix
        ldx #<(obj1_ix)
        stx z:rX
        ldx #>(obj1_ix)
        stx z:rX+1
        ; BF3C LDA car_shake_step
        lda a:car_shake_step
        ; BF3F CMPA #$04 ; 4프레임째
        cmp #$04
        ; BF41 BEQ loc_BF48
        beq loc_BF48
        ; BF43 CMPA #$08 ; 8프레임째
        cmp #$08
        ; BF45 BEQ loc_BF4E
        beq loc_BF4E
        ; BF47 RTS
        rts
loc_BF48:
        ; BF48 INC <<-$0C,X ; 1픽셀 오른쪽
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
        inc a
        sta (rP)
        ; BF4A INC <$1C,X ; 두 번째 스프라이트도
        ldy #28
        lda (rX),y
        inc a
        sta (rX),y
        ; BF4D RTS
        rts
loc_BF4E:
        ; BF4E DEC <<-$0C,X ; 1픽셀 왼쪽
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
        dec a
        sta (rP)
        ; BF50 DEC <$1C,X ; 두 번째 스프라이트도
        ldy #28
        lda (rX),y
        dec a
        sta (rX),y
        ; BF53 CLR car_shake_step ; 주기를 처음부터
        stz a:car_shake_step
        ; BF56 RTS
        rts
ride_leave:
        ; BF57 LDX #obj1_ix
        ldx #<(obj1_ix)
        stx z:rX
        ldx #>(obj1_ix)
        stx z:rX+1
        ; BF5A LDD <<-$0C,X
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        ldy #1
        lda (rP),y
        sta z:rB
        dey
        lda (rP),y
        ; BF5C ADDD #$00FF ; 프레임당 약 1픽셀 오른쪽으로
        tax
        clc
        lda z:rB
        adc #$FF
        sta z:rB
        txa
        adc #$00
        ; BF5F STD <<-$0C,X
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        sta (rP)
        tax
        lda z:rB
        ldy #1
        sta (rP),y
        sax
        ; BF61 ADDA #$10 ; 오른쪽 절반
        clc
        adc #$10
        ; BF63 STA <$1C,X
        ldy #28
        sta (rX),y
        ; BF66 LDA <<-$0C,X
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
        ; BF68 CMPA #$F8 ; 화면 끝 X $F8에 닿으면
        cmp #$F8
        ; BF6A BNE loc_BF81
        bne loc_BF81
        ; BF6C LDD #$0000 ; 연출에 쓴 값을 모두 지운다
        stz z:rB
        lda #$00
        ; BF6F STA scene_on ; 연출 중 표시
        sta a:scene_on
        ; BF72 STA obj1_on ; 탈것을 끈다
        sta a:obj1_on
        ; BF75 STA car_state ; 등장 표시
        sta a:car_state
        ; BF78 STA scene_boarded ; 탑승 표시
        sta a:scene_boarded
        ; BF7B STD car_ready ; car_ready와 car_shake_time
        sta a:car_ready
        ldx z:rB
        stx a:car_ready+1
        ; BF7E INC ending_done ; 연출 끝
        inc a:ending_done
loc_BF81:
        ; BF81 RTS
        rts

; ---- ending_scene: 방 7의 엔딩 연출을 한 프레임 진행한다 ($690E에서 부른다)
; 배경을 움직인 뒤 end_step에 따라 여덟 단계를 거친다. 주인공(obj0)이 문 앞에서 기다리는 인물(obj13)에게 다가간다.
ending_scene:
        ; BF82 JSR garden_drift ; 배경과 흐르는 물체
        jsr garden_drift
        ; BF85 LDU #end_step_tbl ; 단계별 처리 표
        ldx #<(end_step_tbl)
        stx z:rU
        ldx #>(end_step_tbl)
        stx z:rU+1
        ; BF88 LDA end_step ; 지금 단계
        lda a:end_step
        ; BF8B LSLA
        asl a
        ; BF8C JMP [A,U]
        tax
        jmp (T_BF8C,x)

; ---- end_step0: 연출 준비. 추적자를 지우고 두 사람을 제자리에 놓는다
end_step0:
        ; BF8E LDD #$0000 ; D = 0, 지우는 데 쓴다
        stz z:rB
        lda #$00
        ; BF91 STA obj1_on ; 추적자들을 없앤다
        sta a:obj1_on
        ; BF94 STA obj2_on
        sta a:obj2_on
        ; BF97 STA obj3_on
        sta a:obj3_on
        ; BF9A STD <items_hall1 ; 복도 물건을 얻은 표시($2993-$299A)를 모두 지운다
        sta a:items_hall1
        ldx z:rB
        stx a:items_hall1+1
        ; BF9C STD <items_hall1_c
        sta a:items_hall1_c
        ldx z:rB
        stx a:items_hall1_c+1
        ; BF9E STD <items_hall3_b
        sta a:items_hall3_b
        ldx z:rB
        stx a:items_hall3_b+1
        ; BFA0 STD <door_item_done3
        sta a:door_item_done3
        ldx z:rB
        stx a:door_item_done3+1
        ; BFA2 LDA #$01 ; 탈것이 들어오기 시작한다
        lda #$01
        ; BFA4 STA car_state ; 1 = 들어오는 중
        sta a:car_state
        ; BFA7 LDX #obj0_ix ; X = 주인공
        ldx #<(obj0_ix)
        stx z:rX
        ldx #>(obj0_ix)
        stx z:rX+1
        ; BFAA LDY #obj13_ix ; Y = 기다리는 인물
        ldx #<(obj13_ix)
        stx z:rY
        ldx #>(obj13_ix)
        stx z:rY+1
        ; BFAE LDD #$DD0B ; 기다리는 인물의 새 애니메이션
        ldx #$0B
        stx z:rB
        lda #$DD
        ; BFB1 STD <<-6,Y ; obj13의 프레임 포인터
        tax
        clc
        lda z:rY
        adc #<(-6)
        sta z:rP
        lda z:rY+1
        adc #>(-6)
        sta z:rP+1
        txa
        sta (rP)
        lda z:rB
        ldy #1
        sta (rP),y
        ; BFB3 LDA #$30 ; 색과 방향
        lda #$30
        ; BFB5 STA <<-7,X ; 두 스프라이트에 같은 속성
        tax
        clc
        lda z:rX
        adc #<(-7)
        sta z:rP
        lda z:rX+1
        adc #>(-7)
        sta z:rP+1
        txa
        sta (rP)
        ; BFB7 STA <$21,X
        ldy #33
        sta (rX),y
        ; BFBA LDD #$8190 ; 주인공 위치: X = $81, Y = $90
        ldx #$90
        stx z:rB
        lda #$81
        ; BFBD STA <<-$0C,X
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        sta (rP)
        ; BFBF STA <$1C,X
        ldy #28
        sta (rX),y
        ; BFC2 STB <<-$0A,X
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; BFC4 ADDB #$10 ; 위쪽 스프라이트
        lda z:rB
        clc
        adc #$10
        sta z:rB
        ; BFC6 STB <$1E,X
        lda z:rB
        ldy #30
        sta (rX),y
        ; BFC9 CLR <<-4,X ; 애니메이션 시간을 0으로
        tax
        clc
        lda z:rX
        adc #<(-4)
        sta z:rP
        lda z:rX+1
        adc #>(-4)
        sta z:rP+1
        txa
        cla
        sta (rP)
        ; BFCB LDD #$DD83 ; 위로 걷는 애니메이션
        ldx #$83
        stx z:rB
        lda #$DD
        ; BFCE STD <<-6,X ; 주인공의 프레임 포인터
        tax
        clc
        lda z:rX
        adc #<(-6)
        sta z:rP
        lda z:rX+1
        adc #>(-6)
        sta z:rP+1
        txa
        sta (rP)
        lda z:rB
        ldy #1
        sta (rP),y
        ; BFD0 JSR anim_step ; 첫 그림을 바로 적용
        jsr far_s_anim_step
        ; BFD3 INC end_step ; 다음 단계
        inc a:end_step
        ; BFD6 INC scene_on ; 연출 중 표시
        inc a:scene_on
        ; BFD9 RTS
        rts

; ---- end_step1: 주인공이 인물이 있는 높이까지 천천히 올라간다
end_step1:
        ; BFDA LDX #obj13_ix ; 기다리는 인물
        ldx #<(obj13_ix)
        stx z:rX
        ldx #>(obj13_ix)
        stx z:rX+1
        ; BFDD JSR anim_step ; 제자리 애니메이션
        jsr far_s_anim_step
        ; BFE0 LDX #obj0_ix ; 주인공
        ldx #<(obj0_ix)
        stx z:rX
        ldx #>(obj0_ix)
        stx z:rX+1
        ; BFE3 JSR anim_step ; 걷는 그림
        jsr far_s_anim_step
        ; BFE6 LDD <<-$0A,X ; 프레임당 21/256픽셀 위로
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        ldy #1
        lda (rP),y
        sta z:rB
        dey
        lda (rP),y
        ; BFE8 ADDD #$0015
        tax
        clc
        lda z:rB
        adc #$15
        sta z:rB
        txa
        adc #$00
        ; BFEB STD <<-$0A,X
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        sta (rP)
        tax
        lda z:rB
        ldy #1
        sta (rP),y
        sax
        ; BFED ADDA #$10 ; 위쪽 스프라이트
        clc
        adc #$10
        ; BFEF STA <$1E,X
        ldy #30
        sta (rX),y
        ; BFF2 CMPA #$B0 ; Y가 $A0에 닿을 때까지
        cmp #$B0
        ; BFF4 BCS loc_BFFE
        bcc loc_BFFE
        ; BFF6 LDA #$20 ; $20프레임 쉬고
        lda #$20
        ; BFF8 STA end_timer
        sta a:end_timer
        ; BFFB INC end_step ; 다음 단계
        inc a:end_step
loc_BFFE:
        ; BFFE RTS
        rts

; ---- end_step2: $20프레임 동안 기다리는 인물만 움직인다
end_step2:
        ; BFFF LDX #obj13_ix ; 기다리는 인물
        ldx #<(obj13_ix)
        stx z:rX
        ldx #>(obj13_ix)
        stx z:rX+1
        ; C002 JSR anim_step ; 제자리 애니메이션
        jsr far_s_anim_step
end_wait:
        ; C005 DEC end_timer ; 시간이 다 되면
        dec a:end_timer
        ; C008 BNE loc_C00D
        bne loc_C00D
        ; C00A INC end_step ; 다음 단계
        inc a:end_step
loc_C00D:
        ; C00D RTS
        rts

; ---- end_step3: 두 사람이 마주 보는 그림으로 바꾼다 (? 자세의 뜻은 타일만으로는 미확인)
end_step3:
        ; C00E LDX #obj0_ix ; 주인공
        ldx #<(obj0_ix)
        stx z:rX
        ldx #>(obj0_ix)
        stx z:rX+1
        ; C011 LDD #$4941 ; 아래 타일 $49, 위 타일 $41
        ldx #$41
        stx z:rB
        lda #$49
        ; C014 STA <<-8,X ; 아래쪽 스프라이트
        tax
        clc
        lda z:rX
        adc #<(-8)
        sta z:rP
        lda z:rX+1
        adc #>(-8)
        sta z:rP+1
        txa
        sta (rP)
        ; C016 STB <$20,X ; 위쪽 스프라이트
        lda z:rB
        ldy #32
        sta (rX),y
        ; C019 LDA #$30 ; 속성 $30
        lda #$30
        ; C01B STA <<-7,X
        tax
        clc
        lda z:rX
        adc #<(-7)
        sta z:rP
        lda z:rX+1
        adc #>(-7)
        sta z:rP+1
        txa
        sta (rP)
        ; C01D STA <$21,X
        ldy #33
        sta (rX),y
        ; C020 LDX #obj13_ix ; 기다리는 인물
        ldx #<(obj13_ix)
        stx z:rX
        ldx #>(obj13_ix)
        stx z:rX+1
        ; C023 LDD #$9C94 ; 아래 타일 $9C, 위 타일 $94
        ldx #$94
        stx z:rB
        lda #$9C
        ; C026 STA <<-8,X ; 아래쪽 스프라이트
        tax
        clc
        lda z:rX
        adc #<(-8)
        sta z:rP
        lda z:rX+1
        adc #>(-8)
        sta z:rP+1
        txa
        sta (rP)
        ; C028 STB <$20,X ; 위쪽 스프라이트
        lda z:rB
        ldy #32
        sta (rX),y
end_next_40:
        ; C02B LDA #$40 ; 이 자세로 $40프레임
        lda #$40
        ; C02D STA end_timer
        sta a:end_timer
        ; C030 INC end_step ; 다음 단계
        inc a:end_step
        ; C033 RTS
        rts

; ---- end_step5: 기다리던 인물이 주인공에게 입을 맞춘다 (MAME 화면으로 확인)
end_step5:
        ; C036 LDX #obj0_ix ; 주인공
        ldx #<(obj0_ix)
        stx z:rX
        ldx #>(obj0_ix)
        stx z:rX+1
        ; C039 LDD #$4A42 ; 타일 $4A/$42
        ldx #$42
        stx z:rB
        lda #$4A
        ; C03C STA <<-8,X
        tax
        clc
        lda z:rX
        adc #<(-8)
        sta z:rP
        lda z:rX+1
        adc #>(-8)
        sta z:rP+1
        txa
        sta (rP)
        ; C03E STB <$20,X
        lda z:rB
        ldy #32
        sta (rX),y
        ; C041 LDX #obj13_ix ; 기다리는 인물
        ldx #<(obj13_ix)
        stx z:rX
        ldx #>(obj13_ix)
        stx z:rX+1
        ; C044 LDD #$8880 ; 타일 $88/$80
        ldx #$80
        stx z:rB
        lda #$88
        ; C047 STA <<-8,X
        tax
        clc
        lda z:rX
        adc #<(-8)
        sta z:rP
        lda z:rX+1
        adc #>(-8)
        sta z:rP+1
        txa
        sta (rP)
        ; C049 STB <$20,X
        lda z:rB
        ldy #32
        sta (rX),y
        ; C04C BRA end_next_40 ; $40프레임 뒤 다음 단계
        bra end_next_40

; ---- end_step6: 기다린 뒤 주인공이 웃는 그림으로 바꾼다
end_step6:
        ; C04E DEC end_timer ; 자세 유지
        dec a:end_timer
        ; C051 BNE loc_C070
        bne loc_C070
        ; C053 LDX #obj0_ix ; 주인공만
        ldx #<(obj0_ix)
        stx z:rX
        ldx #>(obj0_ix)
        stx z:rX+1
        ; C056 LDD #$4C44 ; 타일 $4C/$44
        ldx #$44
        stx z:rB
        lda #$4C
        ; C059 STA <<-8,X
        tax
        clc
        lda z:rX
        adc #<(-8)
        sta z:rP
        lda z:rX+1
        adc #>(-8)
        sta z:rP+1
        txa
        sta (rP)
        ; C05B STB <$20,X
        lda z:rB
        ldy #32
        sta (rX),y
        ; C05E BRA end_next_40 ; $40프레임 뒤 마지막 단계
        jmp end_next_40

; ---- end_step7: 기다린 뒤 두 사람을 지우고 탈것에 탄 것으로 한다
; 단계 번호는 더 늘지 않는다. 256프레임 뒤에 다시 와도 같은 값을 쓸 뿐이다.
end_step7:
        ; C060 DEC end_timer ; 자세 유지
        dec a:end_timer
        ; C063 BNE loc_C070
        bne loc_C070
        ; C065 LDA #$01 ; 탔다는 표시: 탈것이 떠난다
        lda #$01
        ; C067 STA scene_boarded
        sta a:scene_boarded
        ; C06A CLR obj0_on ; 주인공을 지운다
        stz a:obj0_on
        ; C06D CLR obj13_on ; 기다리던 인물도 지운다
        stz a:obj13_on
loc_C070:
        ; C070 RTS
        rts
JT_61BA:
        jmp (T_61BA,x)
JT_6246:
        jmp (T_6246,x)
JT_634C:
        jmp (T_634C,x)
JT_63CC:
        jmp (T_63CC,x)
JT_6548:
        jmp (T_6548,x)
JT_6647:
        jmp (T_6647,x)
