; CODE6: 아케이드 코드 D785 - DF47 를 옮긴 것(원본: src/main/enemy_types_1.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; $3B17 (기지 방이 바뀌는 동안 C219 에서 설정)이 0이 아니면 호출한 쪽의 복귀 주소를 버리고 기록을 해제한다.
room_change_remove:
        ; D785 LDA maze_room_new ; 방 바뀜 플래그
        lda a:maze_room_new
        ; D788 BNE loc_D78B
        bne loc_D78B
        ; D78A RTS
        rts
loc_D78B:
        ; D78B LEAS <<2,S ; 처리기의 나머지를 건너뛴다
        jsr far_s_enemy_free
        jmp leave_handler

; 종류 18, 상태 0.
core18_init:
        ; D951 LDU #core18_sizes
        ldx #<(core18_sizes)
        stx z:rU
        ldx #>(core18_sizes)
        stx z:rU+1
        ; D954 LDD ,U++
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L628_
        inc z:rU+1
L628_:
        inc z:rU
        bne L629_
        inc z:rU+1
L629_:
        ; D956 STA <<$0D,X ; 0: 닿아도 무해
        ldy #13
        sta (rX),y
        ; D958 STB <<$0F,X ; 피격 판정 반폭 $0C
        lda z:rB
        ldy #15
        sta (rX),y
        ; D95A LDA ,U+
        lda (rU)
        inc z:rU
        bne L630_
        inc z:rU+1
L630_:
        ; D95C STA <$1A,X ; $16 = 내구력 22
        ldy #26
        sta (rX),y
        ; D95F LDU #core18_anims ; 정지 그림 하나, 코드 78
        ldx #<(core18_anims)
        stx z:rU
        ldx #>(core18_anims)
        stx z:rU+1
        ; D962 JSR enemy_anim_start
        jsr far_s_enemy_anim_start
        ; D965 INC <<-$0E,X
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
        ; D967 LDU #core_pulse_colors ; 팔레트 스크립트: 색 8이 천천히 맥동한다
        ldx #<(core_pulse_colors)
        stx z:rU
        ldx #>(core_pulse_colors)
        stx z:rU+1
        ; D96A JMP enemy_color_start
        jmp far_s_enemy_color_start

; 유형 C, 상태 0.
core0c_init:
        ; DA51 LDU #core0c_sizes
        ldx #<(core0c_sizes)
        stx z:rU
        ldx #>(core0c_sizes)
        stx z:rU+1
        ; DA54 LDD ,U++
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L631_
        inc z:rU+1
L631_:
        inc z:rU
        bne L632_
        inc z:rU+1
L632_:
        ; DA56 STA <<$0D,X ; 0: 닿아도 무해
        ldy #13
        sta (rX),y
        ; DA58 STB <<$0F,X ; 피격 판정 반폭 $0A
        lda z:rB
        ldy #15
        sta (rX),y
        ; DA5A LDA ,U+
        lda (rU)
        inc z:rU
        bne L633_
        inc z:rU+1
L633_:
        ; DA5C STA <$1A,X ; $14 = 내구력 20
        ldy #26
        sta (rX),y
        ; DA5F LDU #core0c_anims ; 4부분으로 된 문. 스크립트는 폭발로 이어진다
        ldx #<(core0c_anims)
        stx z:rU
        ldx #>(core0c_anims)
        stx z:rU+1
        ; DA62 JSR enemy_anim_start
        jsr far_s_enemy_anim_start
        ; DA65 INC <<-$0E,X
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
        ; DA67 LDU #core_pulse_colors ; 팔레트 스크립트: 색 8이 천천히 맥동한다
        ldx #<(core_pulse_colors)
        stx z:rU
        ldx #>(core_pulse_colors)
        stx z:rU+1
        ; DA6A JMP enemy_color_start
        jmp far_s_enemy_color_start

; 유형 12, 상태 0: 크기와 내구력 0, 그림은 비어 있다.
after_blast_init:
        ; DB63 LDU #after_blast_sizes
        ldx #<(after_blast_sizes)
        stx z:rU
        ldx #>(after_blast_sizes)
        stx z:rU+1
        ; DB66 LDD ,U++
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L635_
        inc z:rU+1
L635_:
        inc z:rU
        bne L636_
        inc z:rU+1
L636_:
        ; DB68 STA <<$0D,X ; 플레이어와 접촉 없음
        ldy #13
        sta (rX),y
        ; DB6A STB <<$0F,X ; 탄과도 접촉 없음
        lda z:rB
        ldy #15
        sta (rX),y
        ; DB6C LDA ,U+
        lda (rU)
        inc z:rU
        bne L637_
        inc z:rU+1
L637_:
        ; DB6E STA <$1A,X
        ldy #26
        sta (rX),y
        ; DB71 INC <<-$0E,X
        php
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
        plp
        ; DB73 LDU #after_blast_12_anims ; 16 프레임 비어 있다가 8프레임짜리 그림 8장, 반복
        ldx #<(after_blast_12_anims)
        stx z:rU
        ldx #>(after_blast_12_anims)
        stx z:rU+1
        ; DB76 JMP enemy_anim_start
        jmp far_s_enemy_anim_start

; 종류 1C, 상태 0.
gun_1c_init:
        ; DC95 LDU #gun_1c_sizes
        ldx #<(gun_1c_sizes)
        stx z:rU
        ldx #>(gun_1c_sizes)
        stx z:rU+1
        ; DC98 JMP loc_DBA4 ; 내구력 9, 탄 종류 0
        jmp far_s_loc_DBA4

; 유형 E, 상태 0. 유형 13 과 14 는 U = 표, A = 방향으로 DCCA 에 들어온다.
gun_e_init:
        ; DCB9 LDU #gun_e_opening_anims ; 그림 7장으로 열린다
        ldx #<(gun_e_opening_anims)
        stx z:rU
        ldx #>(gun_e_opening_anims)
        stx z:rU+1
        ; DCBC JSR enemy_anim_start
        jsr far_s_enemy_anim_start
        ; DCBF LDU #gun_e_color ; 고정 색 하나, 스크립트 없음
        ldx #<(gun_e_color)
        stx z:rU
        ldx #>(gun_e_color)
        stx z:rU+1
        ; DCC2 JSR enemy_color_start
        jsr far_s_enemy_color_start
        ; DCC5 LDU #gun_e_sizes
        ldx #<(gun_e_sizes)
        stx z:rU
        ldx #>(gun_e_sizes)
        stx z:rU+1
        ; DCC8 LDA #$0C ; 왼쪽을 본다
        lda #$0C
loc_DCCA:
        ; DCCA STA <<-3,X
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        sta (rP)
        ; DCCC LDD ,U++
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L643_
        inc z:rU+1
L643_:
        inc z:rU
        bne L644_
        inc z:rU+1
L644_:
        ; DCCE STA <<$0D,X ; 0: 닿아도 무해
        ldy #13
        sta (rX),y
        ; DCD0 STB <<$0F,X ; 피격 판정 반폭
        lda z:rB
        ldy #15
        sta (rX),y
        ; DCD2 LDD ,U++
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L645_
        inc z:rU+1
L645_:
        inc z:rU
        bne L646_
        inc z:rU+1
L646_:
        ; DCD4 ADDA dip_difficulty ; 내구력 + DSW2 의 난이도(0-3)
        clc
        adc a:dip_difficulty
        ; DCD7 STA <$1A,X
        ldy #26
        sta (rX),y
        ; DCDA JSR eshoot_init ; B = 탄 종류: +$16 과 첫 발사 지연
        jsr far_s_eshoot_init
        ; DCDD INC <<-$0E,X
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
        ; DCDF RTS
        rts

; 종류 13, 상태 0.
gun_13_init:
        ; DD75 LDU #gun_13_anims ; 13 프레임 동안 그림 5장, 반동 중에만 진행
        ldx #<(gun_13_anims)
        stx z:rU
        ldx #>(gun_13_anims)
        stx z:rU+1
        ; DD78 JSR enemy_anim_start
        jsr far_s_enemy_anim_start
        ; DD7B LDU #gun_13_sizes
        ldx #<(gun_13_sizes)
        stx z:rU
        ldx #>(gun_13_sizes)
        stx z:rU+1
        ; DD7E CLRA  ; 방향 0
        cla
        ; DD7F JMP loc_DCCA
        jmp loc_DCCA

; 종류 14, 상태 0.
gun_14_init:
        ; DDB8 LDU #gun_14_anims ; 코드 54-64
        ldx #<(gun_14_anims)
        stx z:rU
        ldx #>(gun_14_anims)
        stx z:rU+1
        ; DDBB JSR enemy_anim_start
        jsr far_s_enemy_anim_start
        ; DDBE LDU #gun_14_sizes
        ldx #<(gun_14_sizes)
        stx z:rU
        ldx #>(gun_14_sizes)
        stx z:rU+1
        ; DDC1 CLRA  ; 방향 0
        cla
        ; DDC2 JMP loc_DCCA
        jmp loc_DCCA

; 종류 1E, 상태 0.
target_1e_init:
        ; DDD2 LDU #target_1e_anims ; 코드 14, 18, 1C: 손상 정도마다 한 단계
        ldx #<(target_1e_anims)
        stx z:rU
        ldx #>(target_1e_anims)
        stx z:rU+1
        ; DDD5 JSR enemy_anim_start
        jsr far_s_enemy_anim_start
        ; DDD8 LDU #target_1e_sizes ; 시작할 때는 내구력 $FF
        ldx #<(target_1e_sizes)
        stx z:rU
        ldx #>(target_1e_sizes)
        stx z:rU+1
        ; DDDB JMP loc_DE6E ; 크기, 피격 가능, 다음 상태
        jmp loc_DE6E

; 유형 1E, 상태 1. +$15 필드는 초기화 코드도 enemy_spawn 도 설정하지 않는다. 지워진 RAM에서, 그리고 끝까지 셀 때마다 0이므로 장갑판은 256 프레임 동안 안전하다.
; 방의 핵이 시작 후 256 프레임이 되기 전(최소 236)에 죽을 때만 남은 수가 슬롯에 남아, 다음 방의 장갑판은 그 짧은 시간만 안전하다(관찰: 20 프레임, 강제로 만든 경우).
target_1e_delay:
        ; DDDE DEC <$15,X
        ldy #21
        tax
        lda (rX),y
        dec a
        sta (rX),y
        sax
        ; DDE1 BNE loc_DDEA ; 끝나지 않음
        bne loc_DDEA
        ; DDE3 LDA #$0C ; 실제 내구력: 12
        lda #$0C
        ; DDE5 STA <$1A,X
        ldy #26
        sta (rX),y
        ; DDE8 INC <<-$0E,X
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
loc_DDEA:
        ; DDEA RTS
        rts

; 종류 1D, 상태 0.
gun_1d_init:
        ; DE09 LDU #gun_1d_sizes
        ldx #<(gun_1d_sizes)
        stx z:rU
        ldx #>(gun_1d_sizes)
        stx z:rU+1
        ; DE0C LDD ,U++
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L648_
        inc z:rU+1
L648_:
        inc z:rU
        bne L649_
        inc z:rU+1
L649_:
        ; DE0E STA <<$0D,X ; 0: 닿아도 무해
        ldy #13
        sta (rX),y
        ; DE10 STB <<$0F,X ; 피격 판정 반폭 7
        lda z:rB
        ldy #15
        sta (rX),y
        ; DE12 LDD ,U++
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L650_
        inc z:rU+1
L650_:
        inc z:rU
        bne L651_
        inc z:rU+1
L651_:
        ; DE14 STA <$1A,X ; 내구력 6, 난이도 가산 없음
        ldy #26
        sta (rX),y
        ; DE17 JSR eshoot_init ; B = 탄 종류 4
        jsr far_s_eshoot_init
        ; DE1A CLR <<-3,X ; 방향 0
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
        cla
        sta (rP)
        clc
        sax
        ; DE1C INC <<-$0E,X
        php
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
        plp
        ; DE1E LDU #gun_1d_appear_anims ; 168 프레임 동안 빈 벽, 그다음 8프레임짜리 그림 3장
        ldx #<(gun_1d_appear_anims)
        stx z:rU
        ldx #>(gun_1d_appear_anims)
        stx z:rU+1
        ; DE21 JMP enemy_anim_start
        jmp far_s_enemy_anim_start

; 유형 10, 상태 0. DE6E 는 유형 10 과 1E 의 공통 끝부분.
target_10_init:
        ; DE65 LDU #target_10_appear_anims ; 168 + 24 프레임 뒤에 나타난다
        ldx #<(target_10_appear_anims)
        stx z:rU
        ldx #>(target_10_appear_anims)
        stx z:rU+1
        ; DE68 JSR enemy_anim_start
        jsr far_s_enemy_anim_start
        ; DE6B LDU #target_10_sizes ; 크기 0 / 7, 나타나는 동안 내구력 $FF
        ldx #<(target_10_sizes)
        stx z:rU
        ldx #>(target_10_sizes)
        stx z:rU+1
loc_DE6E:
        ; DE6E JSR target_init_common
        jsr target_init_common
        ; DE71 RTS
        rts

; 유형 10, 상태 2: 첫 명중까지 손상 없음. 입력: A = 내구력.
target_10_level1:
        ; DE81 LDU #target_10_level1_anims ; 다음 단계의 그림
        ldx #<(target_10_level1_anims)
        stx z:rU
        ldx #>(target_10_level1_anims)
        stx z:rU+1
        ; DE84 CMPA #$07 ; 7 이하: 다음 단계
        cmp #$07
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; DE86 BRA loc_DE9A
        jmp far_s_loc_DE9A

; 종류 10, 상태 3.
target_10_level2:
        ; DE88 LDU #target_10_level2_anims ; 마지막 단계의 더 빠른 그림
        ldx #<(target_10_level2_anims)
        stx z:rU
        ldx #>(target_10_level2_anims)
        stx z:rU+1
        ; DE8B CMPA #$03 ; 3 이하: 다음 단계
        cmp #$03
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; DE8D BRA loc_DE9A
        jmp far_s_loc_DE9A

; 종류 11, 상태 0.
target_11_init:
        ; DEBD LDU #target_11_appear_anims ; 그림 9장으로 나타난다, 첫 장은 192 프레임
        ldx #<(target_11_appear_anims)
        stx z:rU
        ldx #>(target_11_appear_anims)
        stx z:rU+1
        ; DEC0 JSR enemy_anim_start
        jsr far_s_enemy_anim_start
        ; DEC3 LDU #target_11_sizes ; 크기 0 / 8, 나타나는 동안 내구력 $FF
        ldx #<(target_11_sizes)
        stx z:rU
        ldx #>(target_11_sizes)
        stx z:rU+1

; 입력: U -> 3바이트: 접촉 판정 반폭, 피격 판정 반폭, 내구력. 물체를 피격 가능하게 하고 다음 상태로.
target_init_common:
        ; DEC6 LDD ,U++
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L653_
        inc z:rU+1
L653_:
        inc z:rU
        bne L654_
        inc z:rU+1
L654_:
        ; DEC8 STA <<$0D,X ; 닿아도 해가 없다
        ldy #13
        sta (rX),y
        ; DECA STB <<$0F,X ; 피격 판정 반폭
        lda z:rB
        ldy #15
        sta (rX),y
        ; DECC LDA ,U+
        lda (rU)
        inc z:rU
        bne L655_
        inc z:rU+1
L655_:
        ; DECE STA <$1A,X
        ldy #26
        sta (rX),y
        ; DED1 LDA <<-$10,X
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
        ; DED3 ORA #$40 ; 맞을 수 있음
        ora #$40
        ; DED5 STA <<-$10,X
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
        ; DED7 INC <<-$0E,X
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
        ; DED9 RTS
        rts

; 종류 11, 상태 1.
target_11_appear:
        ; DEDA JSR enemy_anim_step
        jsr far_s_enemy_anim_step
        ; DEDD LDA <script_event
        lda z:script_event
        ; DEDF BEQ loc_DEE8 ; 아직 나오지 않음
        beq loc_DEE8
        ; DEE1 LDA #$10 ; 실제 내구력: 16
        lda #$10
        ; DEE3 STA <$1A,X
        ldy #26
        sta (rX),y
        ; DEE6 INC <<-$0E,X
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
loc_DEE8:
        ; DEE8 RTS
        rts

; 스테이지 인덱스 5에서만: 애니메이션의 첫 그림이 1프레임만 간다. 유형 27 과 25 가 호출한다(E0B8).
stage5_skip_wait:
        ; DF3C LDA <stage
        lda z:stage
        ; DF3E CMPA #$05
        cmp #$05
        ; DF40 BEQ loc_DF43 ; 스테이지 인덱스 5
        beq loc_DF43
        ; DF42 RTS
        rts
loc_DF43:
        ; DF43 LDA #$01
        lda #$01
        ; DF45 STA <<-4,X ; 부분 1의 애니메이션 타이머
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
        ; DF47 RTS
        rts
