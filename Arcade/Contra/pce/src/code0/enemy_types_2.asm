; CODE0: 아케이드 코드 E02B - E295 를 옮긴 것(원본: src/main/enemy_types_2.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 유형 27 과 28, 상태 4: 연발 뒤의 그림을 끝까지 돌린다.
burst_after_fire:
        ; E02B JSR enemy_anim_step
        jsr enemy_anim_step
        ; E02E LDA <script_event ; 애니메이션의 이벤트
        lda z:script_event
        ; E030 BEQ loc_E034
        beq loc_E034
        ; E032 INC <<-$0E,X ; 끝에 도달: 한동안 열려 있는다
        tax
        clc
        lda z:rX
        adc #<(-14)
        sta z:rP
        lda z:rX+1
        adc #>(-14)
        sta z:rP+1
        txa
        tax
        lda (rP)
        inc a
        sta (rP)
        sax
loc_E034:
        ; E034 RTS
        rts

; 유형 27 과 28, 상태 5: +$15 프레임 동안 열려 있다가 닫히고 피격 불가가 된다.
burst_close:
        ; E035 LDA <$15,X
        ldy #21
        lda (rX),y
        ; E038 BEQ loc_E040 ; 0 = 열린 시간이 끝났다
        beq loc_E040
        ; E03A DEC <$15,X
        ldy #21
        tax
        lda (rX),y
        dec a
        sta (rX),y
        sax
        ; E03D BEQ loc_E040
        beq loc_E040
        ; E03F RTS
        rts
loc_E040:
        ; E040 JSR enemy_anim_step
        jsr enemy_anim_step
        ; E043 LDA <script_event ; 이 이벤트에서 닫힘
        lda z:script_event
        ; E045 BEQ loc_E066
        beq loc_E066
        ; E047 LDA <$1A,X ; 닫힌 동안 실제 내구력을 보관한다
        ldy #26
        lda (rX),y
        ; E04A STA <$1D,X
        ldy #29
        sta (rX),y
        ; E04D LDA #$FF ; $FF = 파괴할 수 없음
        lda #$FF
        ; E04F STA <$1A,X
        ldy #26
        sta (rX),y

; 다시 열릴 때까지의 지연: burst_delay_table (랭크) + 난수 0-127. 상태 2에서 계속한다.
burst_wait_again:
        ; E052 JSR random
        jsr random
        ; E055 ANDA #$7F ; 난수 0-127 프레임
        and #$7F
        ; E057 LDB diff_level
        ldx a:diff_level
        stx z:rB
        ; E05A LDU #burst_delay_table
        ldx #<(burst_delay_table)
        stx z:rU
        ldx #>(burst_delay_table)
        stx z:rU+1
        ; E05D ADDA B,U ; 난이도 랭크의 값을 더한다
        ldy z:rB
        clc
        adc (rU),y
        ; E05F STA <$15,X
        ldy #21
        sta (rX),y
        ; E062 LDA #$02 ; 상태 2 = 지연 뒤에 연다
        lda #$02
        ; E064 STA <<-$0E,X
        tax
        clc
        lda z:rX
        adc #<(-14)
        sta z:rP
        lda z:rX+1
        adc #>(-14)
        sta z:rP+1
        txa
        sta (rP)
loc_E066:
        ; E066 RTS
        rts

; 유형 25: 스테이지 2와 5의 보스 방에 4개씩. 관찰: 조작대에 박힌 둥근 색 램프. 내구력 6 + 2 * 난이도, 한 발 더 맞혀야 한다(E0F1 의 BCC). 4개를 파괴하면 유형 15 / 2D 가 열린다.
target_25_main:
        ; E0AD LDU #target_25_states
        ldx #<(target_25_states)
        stx z:rU
        ldx #>(target_25_states)
        stx z:rU+1
        ; E0B0 JMP [B,U]
        ldx z:rB
        jmp (T_E0B0,x)

; 종류 25, 상태 0.
target_25_init:
        ; E0B2 LDU #target_25_anims
        ldx #<(target_25_anims)
        stx z:rU
        ldx #>(target_25_anims)
        stx z:rU+1
        ; E0B5 JSR enemy_anim_start
        jsr enemy_anim_start
        ; E0B8 JSR stage5_skip_wait ; 스테이지 인덱스 5: 128 프레임 뒤가 아니라 바로 나타난다
        jsr far_s_stage5_skip_wait
        ; E0BB LDU #target_25_sizes
        ldx #<(target_25_sizes)
        stx z:rU
        ldx #>(target_25_sizes)
        stx z:rU+1

; 입력: U -> 접촉 판정 반폭, 피격 판정 반폭, 내구력. 2 * 난이도를 더한다. 다음 상태로. 출력: U는 3바이트 뒤.
set_sizes_scaled_hp:
        ; E0BE LDD ,U++
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L661_
        inc z:rU+1
L661_:
        inc z:rU
        bne L662_
        inc z:rU+1
L662_:
        ; E0C0 STA <<$0D,X ; 플레이어와의 접촉
        ldy #13
        sta (rX),y
        ; E0C2 STB <<$0F,X ; 플레이어 탄
        lda z:rB
        ldy #15
        sta (rX),y
        ; E0C4 LDA ,U+
        lda (rU)
        inc z:rU
        bne L663_
        inc z:rU+1
L663_:
        ; E0C6 ADDA dip_difficulty_x2 ; $3FC8 = DIP 스위치 난이도 * 2
        clc
        adc a:dip_difficulty_x2
        ; E0C9 STA <$1A,X
        ldy #26
        sta (rX),y
        ; E0CC INC <<-$0E,X
        tax
        clc
        lda z:rX
        adc #<(-14)
        sta z:rP
        lda z:rX+1
        adc #>(-14)
        sta z:rP+1
        txa
        tax
        lda (rP)
        inc a
        sta (rP)
        sax
        ; E0CE RTS
        rts

; 유형 25, 상태 1: 여는 그림을 돌린 뒤 피격 가능해진다.
target_25_appear:
        ; E0CF JSR enemy_anim_step
        jsr enemy_anim_step
        ; E0D2 LDA <script_event
        lda z:script_event
        ; E0D4 BEQ loc_E0DE
        beq loc_E0DE
        ; E0D6 LDA <<-$10,X ; b6 = 맞을 수 있음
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
        ; E0D8 ORA #$40
        ora #$40
        ; E0DA STA <<-$10,X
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
        ; E0DC INC <<-$0E,X
        tax
        clc
        lda z:rX
        adc #<(-14)
        sta z:rP
        lda z:rX+1
        adc #>(-14)
        sta z:rP+1
        txa
        tax
        lda (rP)
        inc a
        sta (rP)
        sax
loc_E0DE:
        ; E0DE RTS
        rts

; 유형 15: 시간에 따라 boss_rate 와 속도를 올리고, x = $50 과 $90 사이를 움직인다.
boss_15_move:
        ; E1D7 LDA player_died ; 이 프레임에 플레이어가 죽었는가?
        lda a:player_died
        ; E1DA BEQ loc_E1E6
        beq loc_E1E6
        ; E1DC LDA #$0C ; ... 그러면 boss_rate 는 최대 12
        lda #$0C
        ; E1DE CMPA boss_rate
        cmp a:boss_rate
        ; E1E1 BCC loc_E1E6
        bcs loc_E1E6
        ; E1E3 STA boss_rate
        sta a:boss_rate
loc_E1E6:
        ; E1E6 LDY boss_rate_timer
        ldx a:boss_rate_timer+1
        stx z:rY
        ldx a:boss_rate_timer
        stx z:rY+1
        ; E1EA LEAY <<-1,Y ; 다음 단계까지 한 프레임 줄인다
        ldx z:rY
        bne L667_
        dec z:rY+1
L667_:
        dec z:rY
        tay
        lda z:rY
        ora z:rY+1
        say
        ; E1EC BNE loc_E211
        beq *+5
        jmp loc_E211
        ; E1EE LDA boss_rate
        lda a:boss_rate
        ; E1F1 CMPA #$0F ; 15 = 최고 비율
        cmp #$0F
        ; E1F3 BCC loc_E1F6
        bcs loc_E1F6
        ; E1F5 INCA
        inc a
loc_E1F6:
        ; E1F6 STA boss_rate
        sta a:boss_rate
        ; E1F9 LDY #$0140 ; $0140 = 다음 단계까지 320 프레임
        ldx #$40
        stx z:rY
        ldx #$01
        stx z:rY+1
        ; E1FD CMPA #$0F ; 최고 비율에서는 속도가 그대로다
        cmp #$0F
        ; E1FF BCC loc_E211
        bcs loc_E211
        ; E201 LDD #$0020 ; 프레임당 $20/256 픽셀 빨라진다
        ldx #$20
        stx z:rB
        lda #$00
        ; E204 TST <<-2,X
        tax
        clc
        lda z:rX
        adc #<(-2)
        sta z:rP
        lda z:rX+1
        adc #>(-2)
        sta z:rP+1
        txa
        tax
        lda (rP)
        sax
        ; E206 BPL loc_E20D ; 움직이는 방향으로
        bpl loc_E20D
        ; E208 COMA  ; 오른쪽으로 이동 중: 증분의 부호를 바꾼다
        eor #$FF
        ; E209 COMB
        tax
        lda z:rB
        eor #$FF
        sta z:rB
        sax
        ; E20A ADDD #$0001
        tax
        clc
        lda z:rB
        adc #$01
        sta z:rB
        txa
        adc #$00
loc_E20D:
        ; E20D ADDD <<-2,X
        tax
        clc
        lda z:rX
        adc #<(-2)
        sta z:rP
        lda z:rX+1
        adc #>(-2)
        sta z:rP+1
        txa
        tax
        clc
        lda z:rB
        ldy #1
        adc (rP),y
        sta z:rB
        txa
        dey
        adc (rP),y
        ; E20F STD <<-2,X
        tax
        clc
        lda z:rX
        adc #<(-2)
        sta z:rP
        lda z:rX+1
        adc #>(-2)
        sta z:rP+1
        txa
        sta (rP)
        tax
        lda z:rB
        ldy #1
        sta (rP),y
        sax
loc_E211:
        ; E211 STY boss_rate_timer
        ldx z:rY
        stx a:boss_rate_timer+1
        ldx z:rY+1
        stx a:boss_rate_timer
        ; E215 JSR enemy_move
        jsr enemy_move
        ; E218 LDA <<-$0C,X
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
        ; E21A CMPA #$50 ; x < $50 에서 돌아서고 ...
        cmp #$50
        ; E21C BCS loc_E222
        bcc loc_E222
        ; E21E CMPA #$90 ; ... x >= $90 에서도
        cmp #$90
        rol a
        eor #1
        ror a
        ; E220 BCS loc_E22B
        bcs loc_E22B
loc_E222:
        ; E222 LDD <<-2,X ; x 속도를 뒤집는다
        tax
        clc
        lda z:rX
        adc #<(-2)
        sta z:rP
        lda z:rX+1
        adc #>(-2)
        sta z:rP+1
        txa
        ldy #1
        lda (rP),y
        sta z:rB
        dey
        lda (rP),y
        ; E224 COMA
        eor #$FF
        ; E225 COMB
        tax
        lda z:rB
        eor #$FF
        sta z:rB
        sax
        ; E226 ADDD #$0001
        tax
        clc
        lda z:rB
        adc #$01
        sta z:rB
        txa
        adc #$00
        ; E229 STD <<-2,X
        php
        tax
        clc
        lda z:rX
        adc #<(-2)
        sta z:rP
        lda z:rX+1
        adc #>(-2)
        sta z:rP+1
        txa
        sta (rP)
        lda z:rB
        ldy #1
        sta (rP),y
        plp
loc_E22B:
        ; E22B RTS
        rts

; 유형 15: 지연이 끝나면 표적 플레이어에게 유형 26 을 던진다.
boss_15_throw:
        ; E22C DEC <$17,X
        ldy #23
        lda (rX),y
        dec a
        sta (rX),y
        ; E22F LDA <$17,X
        ldy #23
        lda (rX),y
        ; E232 CMPA #$08 ; 던지기 8프레임 전:
        cmp #$08
        ; E234 BNE loc_E241
        bne loc_E241
        ; E236 LDY <$1E,X
        ldy #30
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        ; E23A LDA <<-$10,Y ; 표적이 살아 있는가(b6)?
        tax
        clc
        lda z:rY
        adc #<(-16)
        sta z:rP
        lda z:rY+1
        adc #>(-16)
        sta z:rP+1
        txa
        lda (rP)
        ; E23C BITA #$40
        bit #$40
        ; E23E BEQ loc_E26C ; 아니오: 지연을 다시 시작한다
        bne *+5
        jmp loc_E26C
        ; E240 RTS
        rts
loc_E241:
        ; E241 LDA <$17,X
        ldy #23
        lda (rX),y
        ; E244 BEQ loc_E247 ; 지연이 끝나지 않음
        beq loc_E247
        ; E246 RTS
        rts
loc_E247:
        ; E247 LDY <$1E,X
        ldy #30
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        ; E24B LDA <<-$10,Y
        tax
        clc
        lda z:rY
        adc #<(-16)
        sta z:rP
        lda z:rY+1
        adc #>(-16)
        sta z:rP+1
        txa
        lda (rP)
        ; E24D BITA #$40 ; 표적을 다시 검사한다
        bit #$40
        ; E24F BEQ loc_E26C
        beq loc_E26C
        ; E251 CLRA  ; 새 물체는 보스 위치에서 시작한다
        cla
        ; E252 LDB <<-$0C,X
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
        ; E254 STD spawn_x
        sta a:spawn_x
        ldx z:rB
        stx a:spawn_x+1
        ; E257 LDB <<-$0A,X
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
        ; E259 STD spawn_y
        sta a:spawn_y
        ldx z:rB
        stx a:spawn_y+1
        ; E25C LDA #$26 ; 종류 $26, 배치 0
        lda #$26
        ; E25E LDB #$00
        stz z:rB
        ; E260 STD spawn_type
        sta a:spawn_type
        ldx z:rB
        stx a:spawn_type+1
        ; E263 STX <tmpa8
        ldx z:rX
        stx z:tmpa8+1
        ldx z:rX+1
        stx z:tmpa8
        ; E265 JSR enemy_spawn ; 검사 없음: 빈 기록이 없으면 아무것도 던지지 않는다
        jsr far_s_enemy_spawn
        ; E268 LEAY ,X ; 새 물체의 기록, 쓰지 않음
        ldx z:rX
        stx z:rY
        ldx z:rX+1
        stx z:rY+1
        ; E26A LDX <tmpa8 ; 다시 보스로
        ldx z:tmpa8+1
        stx z:rX
        ldx z:tmpa8
        stx z:rX+1
loc_E26C:
        ; E26C LDU #boss_15_throw_times ; 비율에 따른 지연, $C0에서 $0D프레임까지 줄어든다
        ldx #<(boss_15_throw_times)
        stx z:rU
        ldx #>(boss_15_throw_times)
        stx z:rU+1
        ; E26F JSR random
        jsr random
        ; E272 LDB diff_level
        ldx a:diff_level
        stx z:rB
        ; E275 LSRB  ; 난이도 랭크 / 2 + boss_rate ...
        lsr z:rB
        ; E276 ADDB boss_rate
        tax
        lda z:rB
        clc
        adc a:boss_rate
        sta z:rB
        sax
        ; E279 CMPB #$0F ; ... 최대 15 로 제한
        ldx z:rB
        cpx #$0F
        ; E27B BCS loc_E27F
        bcc loc_E27F
        ; E27D LDB #$0F
        ldx #$0F
        stx z:rB
loc_E27F:
        ; E27F ANDA #$0F ; 난수 0-15 를 더한다
        and #$0F
        ; E281 ADDA B,U
        ldy z:rB
        clc
        adc (rU),y
        ; E283 STA <$17,X
        ldy #23
        sta (rX),y
        ; E286 RTS
        rts

; 종류 26, 상태 0.
thrown_26_init:
        ; E28C LDU #thrown_26_anims
        ldx #<(thrown_26_anims)
        stx z:rU
        ldx #>(thrown_26_anims)
        stx z:rU+1
        ; E28F JSR enemy_anim_start
        jsr enemy_anim_start
        ; E292 LDU #thrown_26_sizes ; 크기 $0E, $0C, 내구력 2
        ldx #<(thrown_26_sizes)
        stx z:rU
        ldx #>(thrown_26_sizes)
        stx z:rU+1
        ; E295 JMP set_sizes_scaled_hp
        jmp set_sizes_scaled_hp
