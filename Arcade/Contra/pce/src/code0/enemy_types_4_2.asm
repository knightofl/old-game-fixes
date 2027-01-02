; CODE0: 아케이드 코드 EA35 - F0C8 를 옮긴 것(원본: src/main/enemy_types_4.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 유형 3A, 상태 1: x가 0-$A0 이 될 때까지 기다린다(스테이지 유형 0-2 에서는 y 0-$B0).
boss_3a_wait:
        ; EA35 JSR boss_3a_pulse
        jsr boss_3a_pulse
        ; EA38 LDU #boss_3a_window ; 창
        ldx #<(boss_3a_window)
        stx z:rU
        ldx #>(boss_3a_window)
        stx z:rU+1
        ; EA3B JSR in_window
        jsr in_window
        ; EA3E BCC loc_EA48
        bcs *+5
        jmp enemy_free_if_outside
        ; EA40 LDA <<-$10,X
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
        ; EA42 ORA #$40 ; 맞을 수 있음
        ora #$40
        ; EA44 STA <<-$10,X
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
        ; EA46 INC <<-$0E,X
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
loc_EA48:
        ; EA48 JMP enemy_free_if_outside
        jmp enemy_free_if_outside

; 유형 3A, 상태 2: 내구력이 8 남을 때까지.
boss_3a_full:
        ; EA4B LDA <fight_lock
        lda z:fight_lock
        ; EA4D BNE loc_EA55
        bne loc_EA55
        ; EA4F LDA <auto_scroll ; 자동 스크롤이 아직 도는가?
        lda z:auto_scroll
        ; EA51 BNE loc_EA55
        bne loc_EA55
        ; EA53 INC <fight_lock ; 스크롤이 끝났다(C102): 보스전이 시작된다
        inc z:fight_lock
loc_EA55:
        ; EA55 JSR boss_3a_pulse
        jsr boss_3a_pulse
        ; EA58 LDA <script_event
        lda z:script_event
        ; EA5A BEQ loc_EA61 ; 0 = 이 프레임에 박동 없음
        beq loc_EA61
        ; EA5C LDB #$1B ; 심장 박동 소리
        ldx #$1B
        stx z:rB
        ; EA5E JSR sound_request
        jsr far_s_sound_request
loc_EA61:
        ; EA61 LDA <<-$10,X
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
        ; EA63 BITA #$20 ; 이 프레임에 맞음
        bit #$20
        ; EA65 BEQ loc_EA83
        beq loc_EA83
        ; EA67 ANDA #$DF ; 다음 명중을 받을 준비
        and #$DF
        ; EA69 ORA #$40
        ora #$40
        ; EA6B STA <<-$10,X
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
        ; EA6D LDB <$1A,X
        tax
        ldy #26
        lda (rX),y
        sta z:rB
        sax
        ; EA70 SUBB #$01 ; 탄마다 내구력 1
        tax
        lda z:rB
        sec
        sbc #$01
        sta z:rB
        sax
        ; EA72 STB <$1A,X
        tax
        lda z:rB
        ldy #26
        sta (rX),y
        sax
        ; EA75 CMPB #$08 ; 8 이하 남음: 다음 상태
        ldx z:rB
        cpx #$08
        ; EA77 BLS loc_EA9B
        bcc loc_EA9B
        beq loc_EA9B
        ; EA79 LDB #$04 ; 장갑에 맞은 소리
        ldx #$04
        stx z:rB
        ; EA7B JSR sound_request
        rol a
        eor #1
        ror a
        jsr far_s_sound_request
        ; EA7E LDA #$01
        lda #$01
        ; EA80 STA <$16,X ; 명중 색을 요청한다
        ldy #22
        sta (rX),y
loc_EA83:
        ; EA83 JSR enemy_color_step ; 공유 색 순환을 진행한다
        jsr enemy_color_step
        ; EA86 LDA <script_event
        lda z:script_event
        ; EA88 BEQ loc_EA8A ; 효과 없음: 분기가 바로 다음 명령으로 간다
        beq loc_EA8A
loc_EA8A:
        ; EA8A LDA <$16,X ; 이 프레임에 맞음
        ldy #22
        lda (rX),y
        ; EA8D BEQ loc_EA98
        bne *+5
        jmp enemy_free_if_outside
        ; EA8F CLR <$16,X
        ldy #22
        tax
        cla
        sta (rX),y
        sax
        ; EA92 LDU #boss_3a_hit_colors ; 명중 색
        ldx #<(boss_3a_hit_colors)
        stx z:rU
        ldx #>(boss_3a_hit_colors)
        stx z:rU+1
        ; EA95 JSR enemy_color_start
        jsr enemy_color_start
loc_EA98:
        ; EA98 JMP enemy_free_if_outside
        jmp enemy_free_if_outside
loc_EA9B:
        ; EA9B LDU #boss_3a_weak_colors ; 마지막 국면의 색
        ldx #<(boss_3a_weak_colors)
        stx z:rU
        ldx #>(boss_3a_weak_colors)
        stx z:rU+1
        ; EA9E JSR enemy_color_start
        jsr enemy_color_start
        ; EAA1 INC <<-$0E,X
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
        ; EAA3 BRA loc_EA98
        jmp enemy_free_if_outside

; 유형 3A, 상태 3: 마지막 내구력 8. 자체 죽음 처리.
boss_3a_weak:
        ; EAA5 JSR boss_3a_pulse
        jsr boss_3a_pulse
        ; EAA8 LDA <script_event
        lda z:script_event
        ; EAAA BEQ loc_EAB1 ; 0 = 이 프레임에 박동 없음
        beq loc_EAB1
        ; EAAC LDB #$1B ; 심장 박동 소리
        ldx #$1B
        stx z:rB
        ; EAAE JSR sound_request
        jsr far_s_sound_request
loc_EAB1:
        ; EAB1 LDA <<-$10,X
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
        ; EAB3 BITA #$20 ; 이 프레임에 맞음
        bit #$20
        ; EAB5 BEQ loc_EAF8
        bne *+5
        jmp loc_EAF8
        ; EAB7 ANDA #$DF
        and #$DF
        ; EAB9 STA <<-$10,X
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
        ; EABB LDB <$1A,X
        tax
        ldy #26
        lda (rX),y
        sta z:rB
        sax
        ; EABE SUBB #$01 ; 탄마다 내구력 1
        tax
        lda z:rB
        sec
        sbc #$01
        sta z:rB
        sax
        ; EAC0 STB <$1A,X
        ldy #26
        tax
        lda z:rB
        sta (rX),y
        sax
        ; EAC3 BLS loc_EAD0 ; 파괴됨
        bcc loc_EAD0
        beq loc_EAD0
        ; EAC5 ORA #$40 ; 다시 맞을 수 있음
        ora #$40
        ; EAC7 STA <<-$10,X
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
        ; EAC9 LDB #$04 ; 장갑에 맞은 소리
        ldx #$04
        stx z:rB
        ; EACB JSR sound_request
        rol a
        eor #1
        ror a
        jsr far_s_sound_request
        ; EACE BRA loc_EAF8
        bra loc_EAF8
loc_EAD0:
        ; EAD0 ORA #$04 ; b2 = 죽는 중
        ora #$04
        ; EAD2 STA <<-$10,X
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
        ; EAD4 JSR enemy_score ; 맞힌 플레이어에게 점수
        jsr far_s_enemy_score
        ; EAD7 LDU #blast_4part_anims ; 폭발
        ldx #<(blast_4part_anims)
        stx z:rU
        ldx #>(blast_4part_anims)
        stx z:rU+1
        ; EADA JSR enemy_anim_start
        jsr enemy_anim_start
        ; EADD LDB #$2E ; 폭발 소리
        ldx #$2E
        stx z:rB
        ; EADF JSR sound_request
        jsr far_s_sound_request
        ; EAE2 LDB #$80 ; 소리 명령 $80: 음악을 페이드아웃한다(사운드 CPU 810B)
        ldx #$80
        stx z:rB
        ; EAE4 JSR sound_request
        jsr far_s_sound_request
        ; EAE7 JSR foes_kill_all ; 보병을 죽인다
        jsr far_s_foes_kill_all
        ; EAEA JSR shots_clear ; 플레이어 탄을 없앤다
        jsr shots_clear
        ; EAED INC kill_all_enemies ; 다른 적을 모두 죽인다
        inc a:kill_all_enemies
        ; EAF0 INC spawning_off ; 새 보병 없음
        inc a:spawning_off
        ; EAF3 INC <<-$0E,X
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
        ; EAF5 JMP enemy_free_if_outside
        jmp enemy_free_if_outside
loc_EAF8:
        ; EAF8 JSR enemy_color_step ; 공유 색 순환을 진행한다
        jsr enemy_color_step
        ; EAFB LDA <script_event
        lda z:script_event
        ; EAFD BEQ loc_EAFF ; 효과 없음: 분기가 바로 다음 명령으로 간다
        bne *+5
        jmp enemy_free_if_outside
loc_EAFF:
        ; EAFF JMP enemy_free_if_outside
        jmp enemy_free_if_outside

; 유형 36 과 37, 상태 1: x가 0-$D8 이 될 때까지 기다린다.
egg_wait:
        ; EBF0 LDU #egg_window
        ldx #<(egg_window)
        stx z:rU
        ldx #>(egg_window)
        stx z:rU+1

; 입력: U = 범위. 그 안이면 맞을 수 있게 되고 다음 상태로. 유형 2F 도 쓴다.
wait_window_then_hittable:
        ; EBF3 JSR in_window
        jsr in_window
        ; EBF6 BCC loc_EC00 ; 범위 밖
        bcs *+5
        jmp enemy_free_if_outside
        ; EBF8 LDA <<-$10,X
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
        ; EBFA ORA #$40 ; 맞을 수 있음
        ora #$40
        ; EBFC STA <<-$10,X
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
        ; EBFE INC <<-$0E,X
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
loc_EC00:
        ; EC00 JMP enemy_free_if_outside
        jmp enemy_free_if_outside

; 유형 36 과 37, 상태 2: 무작위 지연.
egg_delay:
        ; EC03 DEC <$15,X
        ldy #21
        tax
        lda (rX),y
        dec a
        sta (rX),y
        sax
        ; EC06 BNE loc_EC0A ; 지연이 끝나지 않음
        beq *+5
        jmp enemy_free_if_outside
        ; EC08 INC <<-$0E,X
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
loc_EC0A:
        ; EC0A JMP enemy_free_if_outside
        jmp enemy_free_if_outside

; 유형 36, 상태 3: 여는 그림을 한 번 돌린다.
egg_36_open:
        ; EC0D LDU #egg_36_script ; 유형 $38을 만든다
        ldx #<(egg_36_script)
        stx z:rU
        ldx #>(egg_36_script)
        stx z:rU+1

; 입력: U = 생성 스크립트. 유형 36 과 37 의 공통 부분.
egg_open_common:
        ; EC10 STU burst_shot_ptr ; EC58 에서 다시 시작할 때 쓰려고 보관한다
        ldx z:rU
        stx a:burst_shot_ptr+1
        ldx z:rU+1
        stx a:burst_shot_ptr
        ; EC13 JSR enemy_anim_step
        jsr enemy_anim_step
        ; EC16 LDA <script_event
        lda z:script_event
        ; EC18 BEQ loc_EC1E
        bne *+5
        jmp enemy_free_if_outside
        ; EC1A INC <<-$0E,X ; 그림이 끝났다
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
        inc a
        sta (rP)
        ; EC1C BRA egg_restart
        bra egg_restart

; 유형 36, 상태 4: 맥동. 그림이 끝나면 생물을 내보낸다.
egg_36_run:
        ; EC21 LDU #egg_36_script
        ldx #<(egg_36_script)
        stx z:rU
        ldx #>(egg_36_script)
        stx z:rU+1

; 입력: U = 생성 스크립트. 유형 36 과 37 의 공통 부분.
egg_run_common:
        ; EC24 STU burst_shot_ptr
        ldx z:rU
        stx a:burst_shot_ptr+1
        ldx z:rU+1
        stx a:burst_shot_ptr
        ; EC27 LDU #egg_window
        ldx #<(egg_window)
        stx z:rU
        ldx #>(egg_window)
        stx z:rU+1
        ; EC2A JSR in_window
        jsr in_window
        ; EC2D BCC loc_EC6D ; x 0-$D8 밖: 변화 없음
        bcs *+5
        jmp enemy_free_if_outside
        ; EC2F JSR enemy_anim_step
        jsr enemy_anim_step
        ; EC32 LDA <script_event
        lda z:script_event
        ; EC34 BEQ loc_EC6D ; 이벤트 없음
        bne *+5
        jmp enemy_free_if_outside
        ; EC36 BPL loc_EC61 ; 표식: 다음 그림의 속도를 바꾼다
        bpl loc_EC61
        ; EC38 JSR spawn_script_step ; 끝: 생물을 만든다
        jsr far_s_spawn_script_step

; 닫힌 그림의 시간을 고르고 생성 스크립트를 다시 시작한다.
egg_restart:
        ; EC3B LDU #egg_36_closed_times ; 유형 36의 시간
        ldx #<(egg_36_closed_times)
        stx z:rU
        ldx #>(egg_36_closed_times)
        stx z:rU+1
        ; EC3E LDA <<-$0F,X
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
        ; EC40 CMPA #$36
        cmp #$36
        ; EC42 BEQ loc_EC47
        beq loc_EC47
        ; EC44 LDU #egg_37_closed_times ; 유형 37의 시간
        ldx #<(egg_37_closed_times)
        stx z:rU
        ldx #>(egg_37_closed_times)
        stx z:rU+1
loc_EC47:
        ; EC47 LDA <players_active
        lda a:players_active
        ; EC49 ANDA #$03
        and #$03
        ; EC4B BNE loc_EC4F ; 게임 중인 플레이어가 하나라도 있는가?
        bne loc_EC4F
        ; EC4D LEAU <<4,U ; 실행되지 않음: 게임 중인 플레이어가 없을 때만인데, 스테이지 6의 이 부분을 보여 주는 데모가 없다. 표의 뒤쪽 절반, 값은 같다
        tay
        clc
        lda z:rU
        adc #4
        sta z:rU
        bcc L706_
        inc z:rU+1
L706_:
        tya
loc_EC4F:
        ; EC4F JSR random
        jsr random
        ; EC52 ANDA #$03 ; 난수 0-3
        and #$03
        ; EC54 LDB A,U
        tay
        lda (rU),y
        sta z:rB
        ; EC56 STB <<-4,X ; 현재 그림의 프레임
        tax
        clc
        lda z:rX
        adc #<(-4)
        sta z:rP
        lda z:rX+1
        adc #>(-4)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; EC58 LDU burst_shot_ptr
        ldx a:burst_shot_ptr+1
        stx z:rU
        ldx a:burst_shot_ptr
        stx z:rU+1
        ; EC5B JSR spawn_script_start ; 1프레임 지연, 다음 끝 이벤트에서 쓴다
        jsr far_s_spawn_script_start
        ; EC5E JMP enemy_free_if_outside
        jmp enemy_free_if_outside
loc_EC61:
        ; EC61 LDU #egg_pulse_times ; $04, $08, $0A 또는 $02프레임
        ldx #<(egg_pulse_times)
        stx z:rU
        ldx #>(egg_pulse_times)
        stx z:rU+1
        ; EC64 JSR random
        jsr random
        ; EC67 ANDA #$03
        and #$03
        ; EC69 LDB A,U
        tay
        tax
        lda (rU),y
        sta z:rB
        sax
        ; EC6B STB <<-4,X ; 현재 그림의 프레임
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
        lda z:rB
        sta (rP)
        sax
loc_EC6D:
        ; EC6D JMP enemy_free_if_outside
        jmp enemy_free_if_outside

; 유형 34, 상태 1: x가 0-$D8 이면 피격 가능. 전투는 x = $30 에서 시작한다.
boss_34_wait:
        ; EDAD LDU #boss_34_window
        ldx #<(boss_34_window)
        stx z:rU
        ldx #>(boss_34_window)
        stx z:rU+1
        ; EDB0 JSR in_window
        jsr in_window
        ; EDB3 BCC loc_EDCA ; 범위 밖
        bcs *+5
        jmp enemy_free_if_outside
        ; EDB5 LDA <<-$10,X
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
        ; EDB7 ORA #$40 ; 맞을 수 있고 해를 준다
        ora #$40
        ; EDB9 STA <<-$10,X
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
        ; EDBB LDA <<-$0C,X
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
        ; EDBD CMPA #$30 ; 충분히 들어왔는가?
        cmp #$30
        ; EDBF BCS loc_EDCA
        bcs *+5
        jmp enemy_free_if_outside
        ; EDC1 INC <fight_lock ; 보스전이 시작된다
        inc z:fight_lock
        ; EDC3 CLR <auto_scroll ; 자동 스크롤을 멈춘다
        stz z:auto_scroll
        ; EDC5 CLR <$2D,X
        ldy #45
        tax
        cla
        sta (rX),y
        sax
        ; EDC8 INC <<-$0E,X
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
loc_EDCA:
        ; EDCA JMP enemy_free_if_outside
        jmp enemy_free_if_outside

; 유형 34, 상태 2: 멈춤, 그다음 길이가 무작위인 그림 4장.
boss_34_idle:
        ; EDCD LDA <$15,X
        ldy #21
        lda (rX),y
        ; EDD0 BEQ loc_EDD7 ; 0 = 멈춤 없음
        beq loc_EDD7
        ; EDD2 DEC <$15,X
        ldy #21
        tax
        lda (rX),y
        dec a
        sta (rX),y
        sax
        ; EDD5 BNE loc_EE04 ; 쉼이 이어짐
        beq *+5
        jmp enemy_free_if_outside
loc_EDD7:
        ; EDD7 JSR enemy_anim_step
        jsr enemy_anim_step
        ; EDDA LDA <script_event
        lda z:script_event
        ; EDDC BEQ loc_EE04 ; 그림이 끝나지 않음
        bne *+5
        jmp enemy_free_if_outside
        ; EDDE INC <$2D,X
        ldy #45
        lda (rX),y
        inc a
        sta (rX),y
        ; EDE1 LDA <$2D,X
        ldy #45
        lda (rX),y
        ; EDE4 CMPA #$04 ; 넷째 그림: 열림
        cmp #$04
        ; EDE6 BNE loc_EDEA
        bne loc_EDEA
        ; EDE8 INC <<-$0E,X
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
        inc a
        sta (rP)
loc_EDEA:
        ; EDEA LDU #boss_34_picture_times
        ldx #<(boss_34_picture_times)
        stx z:rU
        ldx #>(boss_34_picture_times)
        stx z:rU+1
        ; EDED JSR random
        jsr random
        ; EDF0 ANDA #$03 ; $14, $1E, $10 또는 $24프레임
        and #$03
        ; EDF2 LDB A,U
        tay
        lda (rU),y
        sta z:rB
        ; EDF4 STB <<-4,X ; 4부분 모두 같은 시간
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
        lda z:rB
        sta (rP)
        plp
        ; EDF6 STB <$14,X
        lda z:rB
        ldy #20
        sta (rX),y
        ; EDF9 STB <$2C,X
        lda z:rB
        ldy #44
        sta (rX),y
        ; EDFC STB <$44,X
        lda z:rB
        ldy #68
        sta (rX),y
        ; EDFF LDB #$1A ; 소리 번호 $1A
        ldx #$1A
        stx z:rB
        ; EE01 JSR sound_request
        jsr far_s_sound_request
loc_EE04:
        ; EE04 JMP enemy_free_if_outside
        jmp enemy_free_if_outside

; 유형 34, 상태 3: 다음 이벤트에서 유형 35 무리를 시작한다.
boss_34_open:
        ; EE07 JSR enemy_anim_step
        jsr enemy_anim_step
        ; EE0A LDA <script_event
        lda z:script_event
        ; EE0C BEQ loc_EE21
        bne *+5
        jmp enemy_free_if_outside
        ; EE0E INC <<-$0E,X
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
        inc a
        sta (rP)
        ; EE10 LDU #boss_34_group_easy ; 긴 간격으로 물체 6개
        ldx #<(boss_34_group_easy)
        stx z:rU
        ldx #>(boss_34_group_easy)
        stx z:rU+1
        ; EE13 LDA weapon_bits ; 0이 아니면 번호가 1보다 큰 무기를 가진 플레이어가 있거나 ...
        lda a:weapon_bits
        ; EE16 ORA two_players ; ... 두 플레이어가 게임 중이다
        ora a:two_players
        ; EE19 BEQ loc_EE1E
        beq loc_EE1E
        ; EE1B LDU #boss_34_group_hard ; 짧은 간격으로 물체 8개
        ldx #<(boss_34_group_hard)
        stx z:rU
        ldx #>(boss_34_group_hard)
        stx z:rU+1
loc_EE1E:
        ; EE1E JSR spawn_script_start
        jsr far_s_spawn_script_start
loc_EE21:
        ; EE21 JMP enemy_free_if_outside
        jmp enemy_free_if_outside

; 유형 34, 상태 4: 무리를 내보낸다.
boss_34_release:
        ; EE24 JSR spawn_script_step
        jsr far_s_spawn_script_step
        ; EE27 LDA <script_event
        lda z:script_event
        ; EE29 BPL loc_EE2D ; 양수: 목록이 끝나지 않음
        bmi *+5
        jmp enemy_free_if_outside
        ; EE2B INC <<-$0E,X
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
loc_EE2D:
        ; EE2D JMP enemy_free_if_outside
        jmp enemy_free_if_outside

; 유형 34, 상태 5: 다음 이벤트에서 난이도에 따른 멈춤과 함께 상태 2로 돌아간다.
boss_34_close:
        ; EE30 JSR enemy_anim_step
        jsr enemy_anim_step
        ; EE33 LDA <script_event
        lda z:script_event
        ; EE35 BEQ loc_EE54
        bne *+5
        jmp enemy_free_if_outside
        ; EE37 LDA #$02
        lda #$02
        ; EE39 STA <<-$0E,X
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
        ; EE3B LDU #boss_34_pauses_easy ; $80에서 $10프레임
        ldx #<(boss_34_pauses_easy)
        stx z:rU
        ldx #>(boss_34_pauses_easy)
        stx z:rU+1
        ; EE3E LDA weapon_bits ; EE13 과 같은 검사
        lda a:weapon_bits
        ; EE41 ORA two_players
        ora a:two_players
        ; EE44 BEQ loc_EE49
        beq loc_EE49
        ; EE46 LDU #boss_34_pauses_hard ; $30에서 8프레임
        ldx #<(boss_34_pauses_hard)
        stx z:rU
        ldx #>(boss_34_pauses_hard)
        stx z:rU+1
loc_EE49:
        ; EE49 LDB dip_difficulty ; DIP 스위치의 난이도 0-3
        ldx a:dip_difficulty
        stx z:rB
        ; EE4C LDA B,U
        ldy z:rB
        lda (rU),y
        ; EE4E STA <$15,X
        ldy #21
        sta (rX),y
        ; EE51 CLR <$2D,X ; 아직 보여 준 그림 없음
        ldy #45
        tax
        cla
        sta (rX),y
        sax
loc_EE54:
        ; EE54 JMP enemy_free_if_outside
        jmp enemy_free_if_outside

; 적의 발사, 한 프레임. 입력: X = 적. -3 방향, +$16 탄 종류 * 2, +$17 다음 탄까지의 프레임, +$19 연발의 남은 탄, +$1E 표적. 종류: 0 유형 0D, 1C; 1 유형 0E; 2 유형 13; 3 유형 14; 4 유형 1D; 5 유형 20.
; 출력: $10A1 = 0 탄 없음, 1 한 발, 2 연발의 마지막 탄. 표적이 맞을 수 있는 동안만 지연을 센다.
; 종류별 표, 인덱스는 +$16 (포인터) 또는 +$16/2 (바이트): bB:7D31 기록 값, 7D3D 오프셋, 7D49 거리, 7D4F 속도, 7D5B / 7D67 지연, 7D73 연발, 7D7F.
eshoot_step:
        ; EF36 STA <saved_a
        sta z:saved_a
        ; EF38 LDA #$0B ; 표의 뱅크
        lda #$0B
        ; EF3A STA IO_BANKSWITCH
        jsr setbank
        ; EF3D LDA <saved_a
        lda z:saved_a
        ; EF3F CLR <script_event ; 아직 탄 없음
        stz z:script_event
        clc
        ; EF41 LDY <$1E,X
        ldy #30
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        ; EF45 LDA <<-$10,Y
        php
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
        plp
        ; EF47 BITA #$40 ; b6 = 표적이 살아 있음
        bit #$40
        ; EF49 BEQ loc_EF50
        beq loc_EF50
        ; EF4B DEC <$17,X ; 다음 탄까지의 지연
        ldy #23
        lda (rX),y
        dec a
        sta (rX),y
        ; EF4E BEQ eshoot_try
        beq eshoot_try
loc_EF50:
        ; EF50 RTS
        rts

; 지연이 끝났다: 탄의 자리를 구하고 화면 경계와 거리를 검사한다.
eshoot_try:
        ; EF51 LDU #eshoot_muzzle_by_dir
        ldx #<(eshoot_muzzle_by_dir)
        stx z:rU
        ldx #>(eshoot_muzzle_by_dir)
        stx z:rU+1
        ; EF54 LDA <$16,X
        ldy #22
        lda (rX),y
        ; EF57 LSRA  ; 종류
        lsr a
        ; EF58 LDB A,U
        tay
        lda (rU),y
        sta z:rB
        ; EF5A STB eshoot_by_dir ; 0이 아니면 오프셋이 방향에 따라 달라진다
        ldx z:rB
        stx a:eshoot_by_dir
        ; EF5D LDU #eshoot_muzzle_table
        ldx #<(eshoot_muzzle_table)
        stx z:rU
        ldx #>(eshoot_muzzle_table)
        stx z:rU+1
        ; EF60 LDA <$16,X
        ldy #22
        lda (rX),y
        ; EF63 LDU A,U
        tay
        lda (rU),y
        sta z:rT
        iny
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
        ; EF65 TSTB
        ldx z:rB
        ; EF66 BEQ loc_EF6D ; 모든 방향에 오프셋 하나
        beq loc_EF6D
        ; EF68 LDA <<-3,X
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
        ; EF6A LSLA
        asl a
        ; EF6B LEAU A,U ; 방향당 2바이트
        clx
        tay
        bpl L721_
        dex
L721_:
        clc
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
loc_EF6D:
        ; EF6D LDB ,U ; x 오프셋, 부호 있음
        lda (rU)
        sta z:rB
        ; EF6F SEX
        cla
        ldx z:rB
        bpl L722_
        lda #$FF
L722_:
        ; EF70 ADDD <<-$0D,X
        tax
        clc
        lda z:rX
        adc #<(-13)
        sta z:rP
        lda z:rX+1
        adc #>(-13)
        sta z:rP+1
        txa
        tax
        clc
        lda z:rB
        ldy #1
        adc (rP),y
        txa
        dey
        adc (rP),y
        ; EF72 TSTA
        tax
        ; EF73 BNE eshoot_skip ; 화면 밖: 쏘지 않는다
        bne eshoot_skip
        ; EF75 LDA <<3,X
        ldy #3
        lda (rX),y
        ; EF77 ANDA #$01 ; 비트 8을 포함한 y
        and #$01
        ; EF79 LDB <<-$0A,X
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
        ; EF7B STD <tmpa4
        sta z:tmpa4
        ldx z:rB
        stx z:tmpa4+1
        ; EF7D LDB <<1,U ; y 오프셋, 부호 있음
        ldy #1
        lda (rU),y
        sta z:rB
        ; EF7F SEX
        cla
        ldx z:rB
        bpl L723_
        lda #$FF
L723_:
        ; EF80 ADDD <tmpa4
        tax
        clc
        lda z:rB
        adc z:tmpa4+1
        txa
        adc z:tmpa4
        ; EF82 TSTA
        tax
        ; EF83 BNE eshoot_skip ; 화면 밖: 쏘지 않는다
        bne eshoot_skip
        ; EF85 LDU #eshoot_min_distance
        ldx #<(eshoot_min_distance)
        stx z:rU
        ldx #>(eshoot_min_distance)
        stx z:rU+1
        ; EF88 LDB <$16,X
        ldy #22
        lda (rX),y
        sta z:rB
        ; EF8B LSRB
        lsr z:rB
        ; EF8C LDA <<9,X
        ldy #9
        lda (rX),y
        ; EF8E SUBA <$2A,Y ; 플레이어 중심까지의 x 거리
        sec
        ldy #42
        sbc (rY),y
        ; EF91 BCC loc_EF94
        bcs loc_EF94
        ; EF93 NEGA
        eor #$FF
        inc a
loc_EF94:
        ; EF94 STA <tmpa0
        sta z:tmpa0
        ; EF96 LDA <<$0A,X
        ldy #10
        lda (rX),y
        ; EF98 SUBA <$2B,Y ; y 거리
        sec
        ldy #43
        sbc (rY),y
        ; EF9B BCC loc_EF9E
        bcs loc_EF9E
        ; EF9D NEGA
        eor #$FF
        inc a
loc_EF9E:
        ; EF9E ADDA <tmpa0 ; 버그: 8비트 합이라 256-271 이 0-15 로 넘쳐 가까운 것으로 친다: 쏘지 않고 새로 멈춘다(종류 0, 1. 종류 2-5 는 정확히 256 일 때만). 강제로 만든 경우: 5번 중 5번 거부. 실제 플레이에서는 드물다
        clc
        adc z:tmpa0
        ; EFA0 CMPA B,U ; 이 종류의 최소 거리
        ldy z:rB
        cmp (rU),y
        ; EFA2 BCC eshoot_create
        bcs eshoot_create

; 이번에는 쏘지 않는다: 새 연발 지연을 시작한다.
eshoot_skip:
        ; EFA4 LDA <$16,X
        ldy #22
        lda (rX),y
        ; EFA7 JMP eshoot_new_burst
        jmp eshoot_new_burst

; 탄 기록을 채운다.
eshoot_create:
        ; EFAA JSR eshot_find_free
        jsr far_s_eshot_find_free
        ; EFAD BCS eshoot_skip ; 빈 기록 없음
        bcs eshoot_skip
        ; EFAF STA <saved_a
        sta z:saved_a
        ; EFB1 LDA #$0B
        lda #$0B
        ; EFB3 STA IO_BANKSWITCH
        jsr setbank
        ; EFB6 LDA <saved_a
        lda z:saved_a
        ; EFB8 LDU #eshoot_record_table
        ldx #<(eshoot_record_table)
        stx z:rU
        ldx #>(eshoot_record_table)
        stx z:rU+1
        ; EFBB LDA <$16,X
        ldy #22
        lda (rX),y
        ; EFBE LDU A,U
        tay
        lda (rU),y
        sta z:rT
        iny
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
        ; EFC0 LDA ,U ; 탄 유형
        lda (rU)
        ; EFC2 STA <<-$0F,Y
        tax
        clc
        lda z:rY
        adc #<(-15)
        sta z:rP
        lda z:rY+1
        adc #>(-15)
        sta z:rP+1
        txa
        sta (rP)
        ; EFC4 CLR <<-$0E,Y ; 상태 0
        tax
        clc
        lda z:rY
        adc #<(-14)
        sta z:rP
        lda z:rY+1
        adc #>(-14)
        sta z:rP+1
        txa
        cla
        sta (rP)
        ; EFC6 LDA <<1,U ; 상태 바이트($C1 또는 $81)
        ldy #1
        lda (rU),y
        ; EFC8 STA <<-$10,Y
        tax
        clc
        lda z:rY
        adc #<(-16)
        sta z:rP
        lda z:rY+1
        adc #>(-16)
        sta z:rP+1
        txa
        sta (rP)
        ; EFCA LDA <<2,U ; x 속도의 상위 바이트(-2): 0 또는 1이 탄 유형 5의 경로를 고른다(A32F). 다른 종류는 나중에 속도를 받는다
        ldy #2
        lda (rU),y
        ; EFCC STA <<-2,Y
        tax
        clc
        lda z:rY
        adc #<(-2)
        sta z:rP
        lda z:rY+1
        adc #>(-2)
        sta z:rP+1
        txa
        sta (rP)
        ; EFCE LDA #$0C ; +5 = 12
        lda #$0C
        ; EFD0 STA <<5,Y
        ldy #5
        sta (rY),y
        ; EFD2 STX <tmpa8
        ldx z:rX
        stx z:tmpa8+1
        ldx z:rX+1
        stx z:tmpa8
        ; EFD4 STY <tmpaa
        ldx z:rY
        stx z:tmpaa+1
        ldx z:rY+1
        stx z:tmpaa
        ; EFD7 STU <tmpac
        ldx z:rU
        stx z:tmpac+1
        ldx z:rU+1
        stx z:tmpac
        ; EFD9 LDA <$16,X
        ldy #22
        lda (rX),y
        ; EFDC CMPA #$08 ; 종류 4: 포물선으로 던진다, 속도는 계산한다
        cmp #$08
        ; EFDE BNE loc_EFE3
        bne loc_EFE3
        ; EFE0 JMP eshoot_lob
        jmp far_s_eshoot_lob
loc_EFE3:
        ; EFE3 LEAX ,Y
        ldx z:rY
        stx z:rX
        ldx z:rY+1
        stx z:rX+1
        ; EFE5 LDU #eshot_script ; 보통 탄 그림
        ldx #<(eshot_script)
        stx z:rU
        ldx #>(eshot_script)
        stx z:rU+1
        ; EFE8 LDA <stage
        lda z:stage
        ; EFEA CMPA #$03 ; 스테이지 인덱스 3은 다른 것을 쓴다
        cmp #$03
        ; EFEC BNE loc_EFF1
        bne loc_EFF1
        ; EFEE LDU #eshot_stage3_pic
        ldx #<(eshot_stage3_pic)
        stx z:rU
        ldx #>(eshot_stage3_pic)
        stx z:rU+1
loc_EFF1:
        ; EFF1 JSR script_set
        jsr far_s_script_set

; 탄의 위치와 속도. 입력: EFD2 에서 저장한 포인터 세 개.
eshoot_place:
        ; EFF4 LDX <tmpa8
        ldx z:tmpa8+1
        stx z:rX
        ldx z:tmpa8
        stx z:rX+1
        ; EFF6 LDY <tmpaa
        ldx z:tmpaa+1
        stx z:rY
        ldx z:tmpaa
        stx z:rY+1
        ; EFF9 LDU <tmpac
        ldx z:tmpac+1
        stx z:rU
        ldx z:tmpac
        stx z:rU+1
        ; EFFB STA <saved_a
        sta z:saved_a
        ; EFFD LDA #$0B ; 표의 뱅크, 그사이 다른 뱅크가 선택되었다
        lda #$0B
        ; EFFF STA IO_BANKSWITCH
        jsr setbank
        ; F002 LDA <saved_a
        lda z:saved_a
        ; F004 LDU #eshoot_muzzle_table
        ldx #<(eshoot_muzzle_table)
        stx z:rU
        ldx #>(eshoot_muzzle_table)
        stx z:rU+1
        ; F007 LDA <$16,X
        ldy #22
        lda (rX),y
        ; F00A LDU A,U
        tay
        lda (rU),y
        sta z:rT
        iny
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
        ; F00C LDA eshoot_by_dir ; 방향별 오프셋인가?
        lda a:eshoot_by_dir
        ; F00F BEQ loc_F016
        beq loc_F016
        ; F011 LDA <<-3,X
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
        ; F013 LSLA
        asl a
        ; F014 LEAU A,U
        clx
        tay
        bpl L724_
        dex
L724_:
        clc
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
loc_F016:
        ; F016 LDB ,U ; x 오프셋, 부호 있음
        lda (rU)
        sta z:rB
        ; F018 SEX
        cla
        ldx z:rB
        bpl L725_
        lda #$FF
L725_:
        ; F019 ADDD <<-$0D,X
        tax
        clc
        lda z:rX
        adc #<(-13)
        sta z:rP
        lda z:rX+1
        adc #>(-13)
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
        ; F01B ANDA #$01
        and #$01
        ; F01D STD <<-$0D,Y ; 탄의 x
        tax
        clc
        lda z:rY
        adc #<(-13)
        sta z:rP
        lda z:rY+1
        adc #>(-13)
        sta z:rP+1
        txa
        sta (rP)
        lda z:rB
        ldy #1
        sta (rP),y
        ; F01F CLR <<-$0B,Y ; 소수부 0
        tax
        clc
        lda z:rY
        adc #<(-11)
        sta z:rP
        lda z:rY+1
        adc #>(-11)
        sta z:rP+1
        txa
        cla
        sta (rP)
        ; F021 LDA <<3,X
        ldy #3
        lda (rX),y
        ; F023 ANDA #$01
        and #$01
        ; F025 LDB <<-$0A,X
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
        ; F027 STD <tmpa4 ; 비트 8을 포함한 y
        sta z:tmpa4
        ldx z:rB
        stx z:tmpa4+1
        ; F029 LDB <<1,U ; y 오프셋, 부호 있음
        ldy #1
        lda (rU),y
        sta z:rB
        ; F02B SEX
        cla
        ldx z:rB
        bpl L726_
        lda #$FF
L726_:
        ; F02C ADDD <tmpa4
        tax
        clc
        lda z:rB
        adc z:tmpa4+1
        sta z:rB
        txa
        adc z:tmpa4
        ; F02E ANDA #$01
        and #$01
        ; F030 ORA <<3,Y ; y의 비트 8을 속성에 넣는다
        ldy #3
        ora (rY),y
        ; F032 STA <<3,Y
        ldy #3
        sta (rY),y
        ; F034 STB <<-$0A,Y ; 탄의 y
        tax
        clc
        lda z:rY
        adc #<(-10)
        sta z:rP
        lda z:rY+1
        adc #>(-10)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; F036 CLR <<-9,Y
        tax
        clc
        lda z:rY
        adc #<(-9)
        sta z:rP
        lda z:rY+1
        adc #>(-9)
        sta z:rP+1
        txa
        cla
        sta (rP)
        ; F038 LDA <$16,X
        ldy #22
        lda (rX),y
        ; F03B CMPA #$04 ; 종류 2, 3, 4는 속도를 유지한다
        cmp #$04
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; F03D BEQ loc_F070
        bne *+5
        jmp loc_F070
        ; F03F CMPA #$06
        cmp #$06
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; F041 BEQ loc_F070
        bne *+5
        jmp loc_F070
        ; F043 CMPA #$08
        cmp #$08
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; F045 BEQ loc_F070
        bne *+5
        jmp loc_F070
        ; F047 LDA diff_level ; 난이도 랭크별 속도:
        lda a:diff_level
        ; F04A CMPA #$06
        cmp #$06
        ; F04C BCS loc_F05A
        bcc loc_F05A
        ; F04E LDU #speeds_2_25px ; 랭크 6-11: 2.25픽셀
        ldx #<(speeds_2_25px)
        stx z:rU
        ldx #>(speeds_2_25px)
        stx z:rU+1
        ; F051 CMPA #$0C
        cmp #$0C
        ; F053 BCS loc_F062
        bcc loc_F062
        ; F055 LDU #speeds_2_5px ; 랭크 12-15: 2.5픽셀
        ldx #<(speeds_2_5px)
        stx z:rU
        ldx #>(speeds_2_5px)
        stx z:rU+1
        ; F058 BRA loc_F062
        bra loc_F062
loc_F05A:
        ; F05A LDU #eshoot_slow_speed_table ; 랭크 0-5: 2픽셀
        ldx #<(eshoot_slow_speed_table)
        stx z:rU
        ldx #>(eshoot_slow_speed_table)
        stx z:rU+1
        ; F05D LDA <$16,X
        ldy #22
        lda (rX),y
        ; F060 LDU A,U
        tay
        lda (rU),y
        sta z:rT
        iny
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
loc_F062:
        ; F062 LDB <<-3,X ; 방향당 4바이트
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
        sta z:rB
        ; F064 LSLB
        asl z:rB
        ; F065 LSLB
        asl z:rB
        ; F066 LEAU B,U
        php
        lda z:rB
        clx
        tay
        bpl L727_
        dex
L727_:
        clc
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
        plp
        ; F068 LDD ,U
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; F06A STD <<-2,Y ; x 속도
        php
        tax
        clc
        lda z:rY
        adc #<(-2)
        sta z:rP
        lda z:rY+1
        adc #>(-2)
        sta z:rP+1
        txa
        sta (rP)
        lda z:rB
        ldy #1
        sta (rP),y
        plp
        ; F06C LDD <<2,U
        ldy #3
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; F06E STD ,Y ; y 속도
        sta (rY)
        lda z:rB
        ldy #1
        sta (rY),y
loc_F070:
        ; F070 INC <script_event ; 결과: 한 발
        inc z:script_event
        ; F072 INC eshoot_total ; 쓰기만 하고 읽는 곳 없음
        inc a:eshoot_total
        ; F075 LDU #eshoot_sound_ptrs ; 이 종류의 소리
        ldx #<(eshoot_sound_ptrs)
        stx z:rU
        ldx #>(eshoot_sound_ptrs)
        stx z:rU+1
        ; F078 LDA <$16,X
        ldy #22
        lda (rX),y
        ; F07B JSR [A,U]
        tax
        jsr JT_F07B
        ; F07D STA <saved_a
        sta z:saved_a
        ; F07F LDA #$0B
        lda #$0B
        ; F081 STA IO_BANKSWITCH
        jsr setbank
        ; F084 LDA <saved_a
        lda z:saved_a
        ; F086 LDU #eshoot_delay_table ; 연발 안의 지연
        ldx #<(eshoot_delay_table)
        stx z:rU
        ldx #>(eshoot_delay_table)
        stx z:rU+1
        ; F089 LDA <$16,X
        ldy #22
        lda (rX),y
        ; F08C LDU A,U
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
        ; F08E DEC <$19,X ; 연발의 남은 탄
        ldy #25
        tax
        lda (rX),y
        dec a
        sta (rX),y
        sax
        ; F091 BNE eshoot_set_delay
        bne eshoot_set_delay
        ; F093 INC <script_event ; 결과 2: 연발이 끝났다
        inc z:script_event

; 새 연발을 시작한다. 입력: A = 탄 종류 * 2. 탄 수와 지연은 랭크별.
eshoot_new_burst:
        ; F095 STA <saved_a
        sta z:saved_a
        ; F097 LDA #$0B
        lda #$0B
        ; F099 STA IO_BANKSWITCH
        jsr setbank
        ; F09C LDA <saved_a
        lda z:saved_a
        ; F09E LDU #eshoot_burst_table
        ldx #<(eshoot_burst_table)
        stx z:rU
        ldx #>(eshoot_burst_table)
        stx z:rU+1
        ; F0A1 LDA <$16,X
        ldy #22
        lda (rX),y
        ; F0A4 LDU A,U
        tay
        lda (rU),y
        sta z:rT
        iny
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
        ; F0A6 LDB diff_level ; 난이도 랭크 0-15
        ldx a:diff_level
        stx z:rB
        ; F0A9 LDA B,U
        ldy z:rB
        lda (rU),y
        ; F0AB STA <$19,X ; 탄 수
        ldy #25
        sta (rX),y
        ; F0AE LDU #eshoot_pause_table ; 두 연발 사이의 멈춤
        ldx #<(eshoot_pause_table)
        stx z:rU
        ldx #>(eshoot_pause_table)
        stx z:rU+1
        ; F0B1 LDA <$16,X
        ldy #22
        lda (rX),y
        ; F0B4 LDU A,U
        tay
        lda (rU),y
        sta z:rT
        iny
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1

; 입력: U = 16 바이트 지연 표. +$17 = 랭크의 항목 + 난수 0-15.
eshoot_set_delay:
        ; F0B6 LDB diff_level
        ldx a:diff_level
        stx z:rB
        ; F0B9 JSR random
        jsr random
        ; F0BC ANDA #$0F ; 난수 0-15
        and #$0F
        ; F0BE ADDA B,U
        ldy z:rB
        clc
        adc (rU),y
        ; F0C0 STA <$17,X ; 다음 탄까지의 프레임
        ldy #23
        sta (rX),y
        ; F0C3 RTS
        rts

; 입력: B = 탄 종류 0-5. 저장하고 첫 연발 지연을 시작한다.
eshoot_init:
        ; F0C4 LSLB
        asl z:rB
        ; F0C5 STB <$16,X ; 종류 * 2
        tax
        lda z:rB
        ldy #22
        sta (rX),y
        sax
        ; F0C8 BRA eshoot_new_burst
        bra eshoot_new_burst
