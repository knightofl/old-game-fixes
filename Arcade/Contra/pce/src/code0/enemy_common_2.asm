; CODE0: 아케이드 코드 D08B - D342 를 옮긴 것(원본: src/main/enemy_common.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 대부분의 적 처리기가 처음 부르는 루틴: 명중을 판정하고 적의 죽음을 진행한다. 입력: X, B(유지).
; 적이 계속 살아 있을 때만 복귀한다. 아니면 소리, 점수, 폭발을 처리한 뒤 자기 복귀 주소를 버리고 처리기를 호출한 쪽으로 복귀한다.
enemy_damage:
        ; D08B LDY #death_normal
        ldx #<(death_normal)
        stx z:rY
        ldx #>(death_normal)
        stx z:rY+1

; 입력: Y = 포인터 6개의 기록: x >= $80 일 때 소리, x < $80 일 때 소리, 점수 표, 폭발 표, 죽음 시작, 죽음 진행.
enemy_damage_y:
        ; D08F LDA <<-$10,X
        php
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
        plp
        ; D091 BITA #$20 ; b5: 맞았거나 죽는 중
        bit #$20
        ; D093 BNE loc_D0B9
        bne loc_D0B9
        ; D095 TST kill_all_enemies ; 모두 죽어야 하는가?
        ldx a:kill_all_enemies
        ; D098 BNE loc_D0A8
        bne loc_D0A8
        ; D09A LDA <<-$0F,X
        tax
        clc
        lda z:rX
        adc #<(-15)
        sta z:rP
        lda z:rX+1
        adc #>(-15)
        sta z:rP+1
        txa
        lda (rP)
        ; D09C CMPA #$35 ; 종류 $35 는 종류 $34 와 함께 죽는다
        cmp #$35
        ; D09E BNE loc_D0A7
        bne loc_D0A7
        ; D0A0 LDA <<-$10,X
        php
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
        plp
        ; D0A2 TST type34_dying
        ldx a:type34_dying
        ; D0A5 BNE loc_D0A8
        bne loc_D0A8
loc_D0A7:
        ; D0A7 RTS  ; 맞지 않음: 처리기를 계속한다
        rol a
        eor #1
        ror a
        rts
loc_D0A8:
        ; D0A8 ORA #$30 ; 탄에 맞음 ..
        ora #$30
        ; D0AA ANDA #$BF ; .. 맞을 수 없음
        and #$BF
        ; D0AC STA <<-$10,X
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
        ; D0AE CLR <$1A,X ; 내구력이 남지 않음
        ldy #26
        cla
        sta (rX),y
        clc
        ; D0B1 LDA <<2,X
        ldy #2
        lda (rX),y
        ; D0B3 ORA #$0C ; b2 점수 없음, b3 소리 없음
        ora #$0C
        ; D0B5 STA <<2,X
        ldy #2
        sta (rX),y
        ; D0B7 LDA <<-$10,X
        php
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
        plp
loc_D0B9:
        ; D0B9 PSHS B
        ldx z:rB
        phx
        ; D0BB BITA #$04 ; b2: 폭발이 이미 진행 중
        bit #$04
        ; D0BD LBNE enemy_die_run
        beq *+5
        jmp enemy_die_run
        ; D0C1 BITA #$10 ; 탄에 맞았는가?
        bit #$10
        ; D0C3 BEQ enemy_die ; 아님, 플레이어가 건드림: 바로 죽는다
        beq enemy_die
        ; D0C5 LDB <$1A,X ; 내구력
        tax
        ldy #26
        lda (rX),y
        sta z:rB
        sax
        ; D0C8 SUBB #$01 ; 탄은 모두 1로 친다
        tax
        lda z:rB
        sec
        sbc #$01
        sta z:rB
        sax
        rol a
        eor #1
        ror a
        ; D0CA BRA loc_D0D1
        bra loc_D0D1
loc_D0D1:
        ; D0D1 STB <$1A,X
        ldy #26
        tax
        lda z:rB
        sta (rX),y
        sax
        ; D0D4 BLS enemy_die ; 남지 않음(0에서 시작해도)
        bcs enemy_die
        beq enemy_die
        ; D0D6 ANDA #$DF ; 살아남음: 명중을 지우고 ..
        and #$DF
        ; D0D8 ORA #$40 ; .. 다시 맞을 수 있다
        ora #$40
        ; D0DA STA <<-$10,X
        php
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
        plp
        ; D0DC LDB <<2,X
        ldy #2
        lda (rX),y
        sta z:rB
        ; D0DE BITB #$10 ; b4: 장갑 있음
        lda z:rB
        and #$10
        ; D0E0 BNE loc_D0E9
        bne loc_D0E9
        ; D0E2 LDB #$15 ; 보통 명중의 소리
        ldx #$15
        stx z:rB
        ; D0E4 JSR sound_request
        jsr far_s_sound_request
        ; D0E7 PULS B,PC ; 처리기로 돌아간다
        plx
        stx z:rB
        rts
loc_D0E9:
        ; D0E9 LDB #$04 ; 장갑에 맞은 소리
        ldx #$04
        stx z:rB
        ; D0EB JSR sound_request
        jsr far_s_sound_request
        ; D0EE PULS B,PC
        plx
        stx z:rB
        rts
enemy_die:
        ; D0F0 LDA <<2,X ; b3: 소리 없이 죽는다
        ldy #2
        lda (rX),y
        ; D0F2 BITA #$08
        bit #$08
        ; D0F4 BNE loc_D107
        bne loc_D107
        ; D0F6 STY <tmpaa ; 보존, 소리 루틴이 Y를 망가뜨린다
        ldx z:rY
        stx z:tmpaa+1
        ldx z:rY+1
        stx z:tmpaa
        ; D0F9 LDA <<-$0C,X ; 모니터의 왼쪽 절반인가 오른쪽 절반인가
        php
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
        jsr merge_carry
        ; D0FB BPL loc_D101
        bpl loc_D101
        ; D0FD JSR [,Y] ; x >= $80 = 왼쪽 절반
        ldy #1
        lda (rY),y
        tax
        jsr JT_D0FD
        ; D0FF BRA loc_D104
        bra loc_D104
loc_D101:
        ; D101 JSR [<2,Y] ; 오른쪽 절반
        ldy #3
        lda (rY),y
        tax
        jsr JT_D101
loc_D104:
        ; D104 LDY <tmpaa
        ldx z:tmpaa+1
        stx z:rY
        ldx z:tmpaa
        stx z:rY+1
loc_D107:
        ; D107 LDA <<2,X
        ldy #2
        lda (rX),y
        ; D109 BITA #$04 ; b2: 점수 없음
        bit #$04
        ; D10B BNE loc_D126
        bne loc_D126
        ; D10D LDU <<4,Y ; 점수 표
        ldy #4
        lda (rY),y
        sta z:rU+1
        iny
        lda (rY),y
        sta z:rU
        ; D10F LDA <<-$0F,X
        tax
        clc
        lda z:rX
        adc #<(-15)
        sta z:rP
        lda z:rX+1
        adc #>(-15)
        sta z:rP+1
        txa
        lda (rP)
        ; D111 LDB A,U ; 종류별 점수 번호
        tay
        lda (rU),y
        sta z:rB
        ; D113 LDA <<2,X
        ldy #2
        lda (rX),y
        ; D115 BITA #$02 ; b1: 플레이어 2가 맞힘
        bit #$02
        ; D117 BEQ loc_D11B
        beq loc_D11B
        ; D119 ORB #$80 ; 인자 b7 = 플레이어 2
        lda z:rB
        ora #$80
        sta z:rB
loc_D11B:
        ; D11B STY <tmpaa
        ldx z:rY
        stx z:tmpaa+1
        ldx z:rY+1
        stx z:tmpaa
        ; D11E LDA #$04 ; 명령 4: 점수를 더한다
        lda #$04
        ; D120 JSR cmd_add
        jsr far_s_cmd_add
        ; D123 LDY <tmpaa
        ldx z:tmpaa+1
        stx z:rY
        ldx z:tmpaa
        stx z:rY+1
loc_D126:
        ; D126 LDA <<-$10,X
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
        ; D128 ORA #$04 ; b2: 이제부터 죽는 중
        ora #$04
        ; D12A STA <<-$10,X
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
        ; D12C LDU <<6,Y ; 종류별 폭발
        ldy #6
        lda (rY),y
        sta z:rU+1
        iny
        lda (rY),y
        sta z:rU
        ; D12E LDA <<-$0F,X
        tax
        clc
        lda z:rX
        adc #<(-15)
        sta z:rP
        lda z:rX+1
        adc #>(-15)
        sta z:rP+1
        txa
        lda (rP)
        ; D130 LDB <<3,X
        tax
        ldy #3
        lda (rX),y
        sta z:rB
        sax
        ; D132 ANDB #$CF ; 뒤집기 없음
        tax
        lda z:rB
        and #$CF
        sta z:rB
        sax
        ; D134 STB <<3,X
        tax
        lda z:rB
        ldy #3
        sta (rX),y
        sax
        ; D136 LDA A,U
        tay
        lda (rU),y
        ; D138 LSLA
        asl a
        ; D139 LDU #explosion_anims
        ldx #<(explosion_anims)
        stx z:rU
        ldx #>(explosion_anims)
        stx z:rU+1
        ; D13C LDU A,U ; U = 폭발의 애니메이션 목록
        tay
        tax
        lda (rU),y
        sta z:rT
        iny
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
        sax
        ; D13E JMP [<8,Y] ; 죽음 시작
        ldy #9
        lda (rY),y
        tax
        jmp (T_D13E,x)
enemy_die_run:
        ; D141 JMP [<$0A,Y] ; 죽음 진행
        ldy #11
        lda (rY),y
        tax
        jmp (T_D141,x)

; 죽음 시작, 종류 0-6: 폭발과 무기 아이템(종류 7).
die_drop_item:
        ; D144 JSR enemy_anim_start ; 적 대신 폭발
        jsr enemy_anim_start
        ; D147 LDU #item_drop_script ; 항목 하나: 같은 자리에 종류 7, 바로
        ldx #<(item_drop_script)
        stx z:rU
        ldx #>(item_drop_script)
        stx z:rU+1
        ; D14A JSR spawn_script_start
        jsr far_s_spawn_script_start
        ; D14D LDA <script_event
        lda z:script_event
        ; D14F BEQ loc_D15B ; 빈 슬롯 없음: 아이템 없음
        beq loc_D17E
        ; D151 LDY spawn_last ; 아이템의 기록
        ldx a:spawn_last+1
        stx z:rY
        ldx a:spawn_last
        stx z:rY+1
        ; D155 LDA <$16,X ; 무기의 종류가 아이템으로 넘어간다
        ldy #22
        lda (rX),y
        ; D158 STA <$16,Y
        ldy #22
        sta (rY),y
loc_D15B:
        ; D15B BRA loc_D17E
        bra loc_D17E

; 죽음 시작, 종류 $34: 폭발과 새 적 둘의 목록.
die_split:
        ; D15D JSR enemy_anim_start
        jsr enemy_anim_start
        ; D160 CLR <fight_lock ; 화면이 다시 스크롤할 수 있고(b6:6331, b6:643E) 보병이 전투 전처럼 나온다(BB2E)
        stz z:fight_lock
        ; D162 LDU #split_script ; 1프레임 뒤 종류 $3B, 다시 4프레임 뒤 종류 $3C
        ldx #<(split_script)
        stx z:rU
        ldx #>(split_script)
        stx z:rU+1
        ; D165 JSR spawn_script_start
        jsr far_s_spawn_script_start
        ; D168 BRA loc_D17E
        bra loc_D17E

; 죽음 시작, 보통: 폭발.
die_start:
        ; D16A JSR enemy_anim_start
        jsr enemy_anim_start
        ; D16D BRA loc_D17E
        bra loc_D17E

; 죽음 진행, 종류 $34: 새 적의 목록을 계속한다.
dying_split:
        ; D16F JSR spawn_script_step
        jsr far_s_spawn_script_step

; 죽음 진행, 보통: 폭발을 돌린다. 양수 플래그는 배경을 바꾸고 b7은 끝낸다.
dying:
        ; D172 JSR enemy_anim_step
        jsr enemy_anim_step
        ; D175 LDA <script_event
        lda z:script_event
        ; D177 BMI loc_D186 ; b7: 폭발이 끝났다
        bmi loc_D186
loc_D179:
        ; D179 BEQ loc_D17E ; 이번 프레임에는 특별한 일 없음
        beq loc_D17E
        ; D17B JSR map_replace_blocks ; 적 아래의 배경을 교체(종류별)
        jsr far_s_map_replace_blocks
loc_D17E:
        ; D17E JSR enemy_free_if_outside
        jsr enemy_free_if_outside
        ; D181 PULS B ; enemy_damage 가 저장한 B
        plx
        stx z:rB
        ; D183 LEAS <<2,S ; 처리기로 가는 복귀 주소를 버린다
        jmp leave_handler
loc_D186:
        ; D186 PULS B
        plx
        stx z:rB
        ; D188 JSR enemy_free ; 적을 제거한다
        jsr enemy_free
        ; D18B LEAS <<2,S
        jmp leave_handler

; 죽음 진행, 종류 $10 과 $11: 폭발이 끝나면 나머지 모두가 죽는다.
dying_boss:
        ; D18E JSR enemy_anim_step
        jsr enemy_anim_step
        ; D191 LDA <script_event
        lda z:script_event
        ; D193 BPL loc_D179 ; 아직 끝나지 않음
        bpl loc_D179
        ; D195 PULS B
        plx
        stx z:rB
        ; D197 LDA <<-$0F,X
        tax
        clc
        lda z:rX
        adc #<(-15)
        sta z:rP
        lda z:rX+1
        adc #>(-15)
        sta z:rP+1
        txa
        lda (rP)
        ; D199 CMPA #$11 ; 종류 $11 만 전투를 끝낸다
        cmp #$11
        ; D19B BNE loc_D1AD
        bne loc_D1AD
        ; D19D INC spawning_off ; 적 종류 $42 ($E8DD) 등을 막는다
        inc a:spawning_off
        ; D1A0 INC boss_dead
        inc a:boss_dead
        ; D1A3 LDB #$24 ; 큰 폭발 소리
        ldx #$24
        stx z:rB
        ; D1A5 JSR sound_request
        rol a
        eor #1
        ror a
        jsr far_s_sound_request
        ; D1A8 LDB #$80 ; 소리 명령 $80
        ldx #$80
        stx z:rB
        ; D1AA JSR sound_request
        jsr far_s_sound_request
loc_D1AD:
        ; D1AD JSR kill_everything ; 다른 모든 적
        jsr far_s_kill_everything
        ; D1B0 INC core_state ; $F2E9 에 있는 기지 진행의 단계
        inc a:core_state
        ; D1B3 JSR enemy_free
        jsr enemy_free
        ; D1B6 LEAS <<2,S ; 처리기로 가는 복귀 주소를 버린다
        jmp leave_handler

; 죽음 기록 $F383 의 마지막 단계(종류 $15 와 $2D: E19F, E1A8, E662, E679): 자체 소리가 없는 보스의 죽음, 스테이지를 끝낸다.
dying_stage_boss:
        ; D1B9 JSR enemy_anim_step
        jsr enemy_anim_step
        ; D1BC LDA <script_event
        lda z:script_event
        ; D1BE BPL loc_D179
        bpl loc_D179
        ; D1C0 PULS B
        plx
        stx z:rB
        ; D1C2 INC boss_dead ; 보스 뒤와 같다
        inc a:boss_dead
        ; D1C5 INC kill_all_enemies ; 모든 적이 죽는다
        inc a:kill_all_enemies
        ; D1C8 JSR enemy_free
        jsr enemy_free
        ; D1CB JSR foes_kill_all
        jsr far_s_foes_kill_all
        ; D1CE JSR shots_clear ; 플레이어의 탄을 제거
        jsr shots_clear
        ; D1D1 LEAS <<2,S
        jmp leave_handler

; 모든 부분의 애니메이션을 진행한다. 출력: script_event = 이번 프레임에 만난 플래그 바이트들. 관례상 b7 = 끝남, 다른 값 = 이벤트.
enemy_anim_step:
        ; D2E8 STA <saved_a
        sta z:saved_a
        ; D2EA LDA #$0B
        lda #$0B
        ; D2EC STA IO_BANKSWITCH
        jsr setbank
        ; D2EF LDA <saved_a
        lda z:saved_a
        ; D2F1 LDB <<5,X
        ldy #5
        lda (rX),y
        sta z:rB
loc_D2F3:
        ; D2F3 CLR <script_event ; 아직 이벤트 없음
        stz z:script_event
        clc
        ; D2F5 STB <tmpa2
        ldx z:rB
        stx z:tmpa2
        ; D2F7 STX <tmpa8
        ldx z:rX
        stx z:tmpa8+1
        ldx z:rX+1
        stx z:tmpa8
loc_D2F9:
        ; D2F9 LDA <<-4,X ; 이 그림의 남은 프레임
        php
        tax
        clc
        lda z:rX
        adc #<(-4)
        sta z:rP
        lda z:rX+1
        adc #>(-4)
        sta z:rP+1
        txa
        lda (rP)
        jsr merge_carry
        ; D2FB BEQ loc_D339 ; 0 = 애니메이션 정지
        bne *+5
        jmp loc_D339
        ; D2FD DEC <<-4,X
        php
        tax
        clc
        lda z:rX
        adc #<(-4)
        sta z:rP
        lda z:rX+1
        adc #>(-4)
        sta z:rP+1
        txa
        tax
        lda (rP)
        dec a
        sta (rP)
        sax
        jsr merge_carry
        ; D2FF BNE loc_D339
        beq *+5
        jmp loc_D339
        ; D301 LDU <<-6,X ; 다음 항목
        php
        tax
        clc
        lda z:rX
        adc #<(-6)
        sta z:rP
        lda z:rX+1
        adc #>(-6)
        sta z:rP+1
        txa
        lda (rP)
        sta z:rU+1
        ldy #1
        lda (rP),y
        sta z:rU
        plp
        ; D303 LDA ,U
        lda (rU)
        ; D305 BNE loc_D32F ; 보통 항목
        bne loc_D32F
        ; D307 LDB <<1,U ; 끝 기록: 플래그
        ldy #1
        lda (rU),y
        sta z:rB
        ; D309 BEQ loc_D329
        beq loc_D329
        ; D30B BITB #$40 ; b6: 새 색 바이트가 뒤따른다
        lda z:rB
        and #$40
        ; D30D BEQ loc_D315
        beq loc_D315
        ; D30F LDA <<2,U ; 스프라이트 바이트 1
        ldy #2
        lda (rU),y
        ; D311 STA <<-7,X
        php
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
        plp
        ; D313 LEAU <<1,U
        inc z:rU
        bne L570_
        inc z:rU+1
L570_:
loc_D315:
        ; D315 BITB #$20 ; b5: 새 속성이 뒤따른다
        lda z:rB
        and #$20
        ; D317 BEQ loc_D323
        beq loc_D323
        ; D319 LDA <<3,X ; y의 비트 8 유지
        ldy #3
        lda (rX),y
        ; D31B ANDA #$01
        and #$01
        ; D31D ORA <<2,U
        ldy #2
        ora (rU),y
        ; D31F STA <<3,X
        ldy #3
        sta (rX),y
        ; D321 LEAU <<1,U
        inc z:rU
        bne L571_
        inc z:rU+1
L571_:
loc_D323:
        ; D323 ANDB #$9F ; 나머지는 호출한 쪽의 것
        lda z:rB
        and #$9F
        sta z:rB
        ; D325 ORB <script_event ; 모든 부분의 플래그를 합친 것
        lda z:rB
        ora z:script_event
        sta z:rB
        ; D327 STB <script_event
        ldx z:rB
        stx z:script_event
loc_D329:
        ; D329 LDU <<2,U ; 애니메이션은 여기서 계속된다
        ldy #2
        lda (rU),y
        sta z:rT
        iny
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
        ; D32B LDA ,U
        lda (rU)
        ; D32D BEQ loc_D335 ; 0 = 멈춘다
        beq loc_D335
loc_D32F:
        ; D32F LDB <<1,U ; 다음 그림의 코드
        tax
        ldy #1
        lda (rU),y
        sta z:rB
        sax
        ; D331 STB <<-8,X
        php
        tax
        clc
        lda z:rX
        adc #<(-8)
        sta z:rP
        lda z:rX+1
        adc #>(-8)
        sta z:rP+1
        txa
        tax
        lda z:rB
        sta (rP)
        sax
        plp
        ; D333 LEAU <<2,U
        inc z:rU
        bne L572_
        inc z:rU+1
L572_:
        inc z:rU
        bne L573_
        inc z:rU+1
L573_:
loc_D335:
        ; D335 STA <<-4,X ; 프레임 수와 위치
        php
        tax
        clc
        lda z:rX
        adc #<(-4)
        sta z:rP
        lda z:rX+1
        adc #>(-4)
        sta z:rP+1
        txa
        sta (rP)
        plp
        ; D337 STU <<-6,X
        php
        tax
        clc
        lda z:rX
        adc #<(-6)
        sta z:rP
        lda z:rX+1
        adc #>(-6)
        sta z:rP+1
        txa
        tax
        lda z:rU+1
        sta (rP)
        lda z:rU
        ldy #1
        sta (rP),y
        txa
        plp
loc_D339:
        ; D339 LEAX <$18,X ; 다음 부분
        php
        tay
        clc
        lda z:rX
        adc #24
        sta z:rX
        bcc L574_
        inc z:rX+1
L574_:
        tya
        plp
        ; D33C DEC <tmpa2
        dec z:tmpa2
        ; D33E BNE loc_D2F9
        beq *+5
        jmp loc_D2F9
        ; D340 LDX <tmpa8
        ldx z:tmpa8+1
        stx z:rX
        ldx z:tmpa8
        stx z:rX+1
        ; D342 RTS
        rts
