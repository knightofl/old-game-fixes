; CODE0: 아케이드 코드 E89F - EA0E 를 옮긴 것(원본: src/main/enemy_types_3.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 종류 2C, 상태 1.
boss_blast_run:
        ; E89F JSR enemy_anim_step
        jsr enemy_anim_step
        ; E8A2 LDA <script_event
        lda z:script_event
        ; E8A4 BMI loc_E8AE ; b7 = 폭발의 끝
        bmi loc_E8AE
        ; E8A6 BEQ loc_E8AB
        bne *+5
        jmp enemy_free_if_outside
        ; E8A8 JSR map_replace_blocks ; 표식: 그 아래의 배경 타일을 바꾼다
        jsr far_s_map_replace_blocks
loc_E8AB:
        ; E8AB JMP enemy_free_if_outside
        jmp enemy_free_if_outside
loc_E8AE:
        ; E8AE INC boss_dead ; 스테이지 승리
        inc a:boss_dead
        ; E8B1 JMP enemy_free
        jmp enemy_free

; 종류 21, 상태 1.
blast_21_run:
        ; E8B9 JSR enemy_anim_step
        jsr enemy_anim_step
        ; E8BC LDA <script_event
        lda z:script_event
        ; E8BE BMI loc_E8C3 ; b7 = 폭발의 끝
        bpl *+5
        jmp enemy_free
        ; E8C0 JMP enemy_free_if_outside
        jmp enemy_free_if_outside

; 유형 3B 와 3C, 상태 1.
blast_3b_run:
        ; E8CB JSR enemy_anim_step
        jsr enemy_anim_step
        ; E8CE LDA <script_event
        lda z:script_event
        ; E8D0 BMI loc_E8DA ; b7 = 폭발의 끝
        bpl *+5
        jmp enemy_free
        ; E8D2 BEQ loc_E8D7
        bne *+5
        jmp enemy_free_if_outside
        ; E8D4 JSR map_replace_blocks ; 표식: 그 아래의 배경 타일을 바꾼다
        jsr far_s_map_replace_blocks
loc_E8D7:
        ; E8D7 JMP enemy_free_if_outside
        jmp enemy_free_if_outside

; 유형 30-33, 상태 1: 지연이 끝나고 x가 변형의 범위 안이면 쏜다.
emitter_run:
        ; E91B JSR enemy_anim_step
        jsr enemy_anim_step
        ; E91E LDU #emitter_30_window ; 변형 0과 1: x $20-$D8
        ldx #<(emitter_30_window)
        stx z:rU
        ldx #>(emitter_30_window)
        stx z:rU+1
        ; E921 LDA <<-3,X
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
        ; E923 CMPA #$01 ; 변형 0 또는 1인가?
        cmp #$01
        ; E925 BLS loc_E931
        bcc loc_E931
        beq loc_E931
        ; E927 LDU #emitter_32_window ; 변형 2: x $20-$80
        ldx #<(emitter_32_window)
        stx z:rU
        ldx #>(emitter_32_window)
        stx z:rU+1
        ; E92A CMPA #$02
        cmp #$02
        ; E92C BEQ loc_E931
        beq loc_E931
        ; E92E LDU #emitter_33_window ; 변형 3: x $80-$D8
        ldx #<(emitter_33_window)
        stx z:rU
        ldx #>(emitter_33_window)
        stx z:rU+1
loc_E931:
        ; E931 JSR in_window
        jsr in_window
        ; E934 BCC loc_E969 ; 범위 밖: 지연을 세지 않는다
        bcs *+5
        jmp enemy_free_if_outside
        ; E936 DEC <$17,X
        ldy #23
        tax
        lda (rX),y
        dec a
        sta (rX),y
        sax
        ; E939 BNE loc_E969 ; 지연이 끝나지 않음
        beq *+5
        jmp enemy_free_if_outside
        ; E93B CLRA  ; 탄은 발사구에서 시작한다
        cla
        ; E93C LDB <<-$0C,X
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
        ; E93E STD spawn_x
        sta a:spawn_x
        ldx z:rB
        stx a:spawn_x+1
        ; E941 LDB <<-$0A,X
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
        ; E943 STD spawn_y
        sta a:spawn_y
        ldx z:rB
        stx a:spawn_y+1
        ; E946 LDD #$0706 ; 탄 유형 7, 기록 6개
        ldx #$06
        stx z:rB
        lda #$07
        ; E949 STA <saved_a
        sta z:saved_a
        ; E94B LDA #$0B
        lda #$0B
        ; E94D STA IO_BANKSWITCH
        jsr setbank
        ; E950 LDA <saved_a
        lda z:saved_a
        ; E952 JSR shot_group_spawn ; 빈 탄 기록 6개를 한 줄로 채운다
        jsr far_s_shot_group_spawn
        ; E955 BCC loc_E96C ; 빈 기록이 모자란다
        bcc loc_E96C
        ; E957 LDB #$0D ; 발사구의 소리
        ldx #$0D
        stx z:rB
        ; E959 JSR sound_request
        jsr far_s_sound_request
        ; E95C LDU #emitter_delays ; 지연 $80-$F0, 난수
        ldx #<(emitter_delays)
        stx z:rU
        ldx #>(emitter_delays)
        stx z:rU+1
        ; E95F JSR random
        jsr random
        ; E962 ANDA #$07
        and #$07
        ; E964 LDB A,U
        tay
        tax
        lda (rU),y
        sta z:rB
        sax
        ; E966 STB <$17,X
        tax
        lda z:rB
        ldy #23
        sta (rX),y
        sax
loc_E969:
        ; E969 JMP enemy_free_if_outside
        jmp enemy_free_if_outside
loc_E96C:
        ; E96C LDA #$08 ; 8프레임 뒤에 다시 시도한다
        lda #$08
        ; E96E STA <$17,X
        ldy #23
        sta (rX),y
        ; E971 BRA loc_E969
        jmp enemy_free_if_outside

; 유형 3D-3F, 상태 1: x가 0-$E0 인 동안만 움직인다.
press_move:
        ; E9FA LDU #press_window
        ldx #<(press_window)
        stx z:rU
        ldx #>(press_window)
        stx z:rU+1
        ; E9FD JSR in_window
        jsr in_window
        ; EA00 BCC loc_EA0E ; 범위 밖: 멈춰 있는다
        bcs *+5
        jmp enemy_free_if_outside
        ; EA02 LDA <<-$10,X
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
        ; EA04 ORA #$40 ; 이제부터 해를 준다(b6 은 지워지지 않는다)
        ora #$40
        ; EA06 STA <<-$10,X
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
        ; EA08 JSR motion_script_step ; 경로의 다음 단계
        jsr motion_script_step
        ; EA0B JSR enemy_move
        jsr enemy_move
loc_EA0E:
        ; EA0E JMP enemy_free_if_outside
        jmp enemy_free_if_outside
