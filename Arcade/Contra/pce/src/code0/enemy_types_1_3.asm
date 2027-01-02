; CODE0: 아케이드 코드 D67A - DE57 를 옮긴 것(원본: src/main/enemy_types_1.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 아이템, 상태 1: 획득 검사, 바닥 검사, 낙하.
item_fall:
        ; D67A STA <saved_a
        sta z:saved_a
        ; D67C LDA #$0B ; 뱅크 B를 직접 선택, 이 호출은 보조 루틴을 거치지 않는다
        lda #$0B
        ; D67E STA IO_BANKSWITCH
        jsr setbank
        ; D681 LDA <saved_a
        lda z:saved_a
        ; D683 JSR item_touch_player ; 플레이어가 아이템을 건드리면 상태 b5를 설정
        jsr item_touch_player
        ; D686 BSR item_taken_check ; 획득됨: 기록을 해제하고도 여기로 복귀한다
        jsr item_taken_check
        ; D688 LDD <<-$0D,X
        tax
        clc
        lda z:rX
        adc #<(-13)
        sta z:rP
        lda z:rX+1
        adc #>(-13)
        sta z:rP+1
        txa
        ldy #1
        lda (rP),y
        sta z:rB
        dey
        lda (rP),y
        ; D68A ADDD #$0010 ; 중심에서 왼쪽으로 16 픽셀인 점
        tax
        clc
        lda z:rB
        adc #$10
        sta z:rB
        txa
        adc #$00
        ; D68D ANDA #$01
        and #$01
        ; D68F STD <tmpa4
        sta z:tmpa4
        ldx z:rB
        stx z:tmpa4+1
        ; D691 TSTA
        tax
        ; D692 BNE loc_D6CE ; x = 255 를 넘음: 전혀 움직이지 않는다
        beq *+5
        jmp enemy_free_if_outside
        ; D694 LDA <<3,X
        ldy #3
        lda (rX),y
        ; D696 LDB <<-$0A,X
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
        ; D698 ADDD #$001C ; 중심에서 아래로 28 픽셀인 점
        tax
        clc
        lda z:rB
        adc #$1C
        sta z:rB
        txa
        adc #$00
        ; D69B ANDA #$01
        and #$01
        ; D69D BNE loc_D6C8 ; 화면 아래: 이동만 한다
        beq *+5
        jmp loc_D6C8
        ; D69F LDA ,X
        lda (rX)
        ; D6A1 BMI loc_D6C8 ; 아직 상승 중: 바닥 검사 안 함
        bpl *+5
        jmp loc_D6C8
        ; D6A3 LDA <tmpa5
        lda z:tmpa5
        ; D6A5 JSR map_type_at ; A = x, B = y의 충돌 종류
        jsr far_s_map_type_at
        ; D6A8 BEQ loc_D6B3
        beq loc_D6B3
        ; D6AA CMPA #$03 ; 종류 0과 3은 단단하지 않다
        cmp #$03
        ; D6AC BEQ loc_D6B3
        beq loc_D6B3
loc_D6AE:
        ; D6AE LDB <$16,X ; 단단한 바닥: 멈춰 선다
        tax
        ldy #22
        lda (rX),y
        sta z:rB
        sax
        ; D6B1 BRA loc_D66E
        jmp loc_D66E
loc_D6B3:
        ; D6B3 LDD <tmpa4
        ldx z:tmpa4+1
        stx z:rB
        lda z:tmpa4
        ; D6B5 JSR platform_find ; 이 점에 발판 물체가 있는가?
        jsr far_s_platform_find
        ; D6B8 BEQ loc_D6C8 ; 없음: 계속 떨어진다
        bne *+5
        jmp loc_D6C8
        ; D6BA LDD <<-$0C,X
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
        ; D6BC ADDD <tmpa6 ; 탑승: 발판의 x 속도를 더한다
        tax
        clc
        lda z:rB
        adc z:tmpa6+1
        sta z:rB
        txa
        adc z:tmpa6
        ; D6BE STD <<-$0C,X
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
        ; D6C0 LDD <<-$0A,X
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
        ; D6C2 ADDD <tmpa4 ; 그리고 y 속도도
        tax
        clc
        lda z:rB
        adc z:tmpa4+1
        sta z:rB
        txa
        adc z:tmpa4
        ; D6C4 STD <<-$0A,X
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
        ; D6C6 BRA loc_D6AE
        jmp loc_D6AE
loc_D6C8:
        ; D6C8 JSR enemy_anim_step ; 낙하 중: 애니메이션을 돌린다
        jsr enemy_anim_step
        ; D6CB JSR enemy_accel_y_move ; 중력을 더하고 이동
        jsr enemy_accel_y_move
loc_D6CE:
        ; D6CE JMP enemy_free_if_outside
        jmp enemy_free_if_outside

; 발판, 상태 1: y가 0-$F8 일 때만 단단하고 움직인다.
platform_move:
        ; D7B1 LDA <<-$10,X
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
        ; D7B3 ANDA #$F7 ; 밖이라고 가정: 아무도 태울 수 없음
        and #$F7
        ; D7B5 STA <<-$10,X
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
        ; D7B7 LDU #platform_window ; 창
        ldx #<(platform_window)
        stx z:rU
        ldx #>(platform_window)
        stx z:rU+1
        ; D7BA JSR in_window
        jsr in_window
        ; D7BD BCC loc_D7CB ; 밖: 단단하지도 움직이지도 않는다
        bcs *+5
        jmp enemy_free_if_outside
        ; D7BF LDA <<-$10,X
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
        ; D7C1 ORA #$08 ; b3 = 플레이어를 태울 수 있음
        ora #$08
        ; D7C3 STA <<-$10,X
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
        ; D7C5 JSR motion_script_step ; 경로 스크립트의 다음 단계
        jsr motion_script_step
        ; D7C8 JSR enemy_move ; 속도를 더한다
        jsr enemy_move
loc_D7CB:
        ; D7CB JMP enemy_free_if_outside ; 화면을 벗어나면 기록을 해제
        jmp enemy_free_if_outside

; 종류 16, 2A, 2B, 상태 1: 물체가 화면 안 $10-$D0 에 들 때까지 기다린다.
loop_wait_window:
        ; D7FE LDU #loop_window
        ldx #<(loop_window)
        stx z:rU
        ldx #>(loop_window)
        stx z:rU+1
        ; D801 JSR in_window
        jsr in_window
        ; D804 BCC loc_D81B ; 아직 아님
        bcs *+5
        jmp enemy_free_if_outside
        ; D806 INC <<-$0E,X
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
        ; D808 LDA #$7F ; 그다음 127프레임 대기
        lda #$7F
        ; D80A STA <$15,X
        ldy #21
        sta (rX),y
        ; D80D BRA loc_D81B
        jmp enemy_free_if_outside

; 상태 2: 지연을 센다.
loop_delay:
        ; D80F DEC <$15,X
        ldy #21
        tax
        lda (rX),y
        dec a
        sta (rX),y
        sax
        ; D812 BNE loc_D81B ; 끝나지 않음
        beq *+5
        jmp enemy_free_if_outside
        ; D814 INC <<-$0E,X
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
        ; D816 BRA loc_D81B
        jmp enemy_free_if_outside

; 종류 17, 상태 1: 화면 안 $10-$D0 에 들 때까지 기다린다.
mover17_wait_window:
        ; D839 LDU #loop_window
        ldx #<(loop_window)
        stx z:rU
        ldx #>(loop_window)
        stx z:rU+1
        ; D83C JSR in_window
        jsr in_window
        ; D83F BCC loc_D86C ; 아직 아님
        bcs *+5
        jmp enemy_free_if_outside
        ; D841 INC <<-$0E,X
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
        ; D843 LDA #$7F ; 그다음 127프레임 대기
        lda #$7F
        ; D845 STA <$15,X
        ldy #21
        sta (rX),y
        ; D848 BRA loc_D86C
        jmp enemy_free_if_outside

; 종류 17, 상태 2: 지연 뒤 경로를 시작한다.
mover17_delay:
        ; D84A DEC <$15,X
        ldy #21
        tax
        lda (rX),y
        dec a
        sta (rX),y
        sax
        ; D84D BNE loc_D86C ; 끝나지 않음
        beq *+5
        jmp enemy_free_if_outside
        ; D84F LDU #mover17_path ; 경로: x로 프레임마다 +-0.5픽셀
        ldx #<(mover17_path)
        stx z:rU
        ldx #>(mover17_path)
        stx z:rU+1
        ; D852 JSR motion_script_start
        jsr far_s_motion_script_start
        ; D855 INC <<-$0E,X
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
        ; D857 BRA loc_D86C
        jmp enemy_free_if_outside

; 상태 2와 6(종류 B: 2): 2프레임 단위로 지연한 뒤 폭발을 시작한다.
blast_delay:
        ; D8B5 JSR enemy_color_step
        jsr enemy_color_step
        ; D8B8 JSR enemy_anim_step
        jsr enemy_anim_step
        ; D8BB LDA <frame_count
        lda a:frame_count
        ; D8BD LSRA  ; 두 프레임에 한 번만 센다
        lsr a
        ; D8BE BCC loc_D8D2
        bcs *+5
        jmp enemy_free_if_outside
        ; D8C0 DEC <$15,X
        ldy #21
        tax
        lda (rX),y
        dec a
        sta (rX),y
        sax
        ; D8C3 BNE loc_D8D2 ; 끝나지 않음
        beq *+5
        jmp enemy_free_if_outside
        ; D8C5 LDU #blast_anims ; 네 부분짜리 폭발, 78 프레임
        ldx #<(blast_anims)
        stx z:rU
        ldx #>(blast_anims)
        stx z:rU+1
        ; D8C8 JSR enemy_anim_start
        jsr enemy_anim_start
        ; D8CB LDB #$2E ; 폭발 소리
        ldx #$2E
        stx z:rB
        ; D8CD JSR sound_request
        jsr far_s_sound_request
        ; D8D0 INC <<-$0E,X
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
loc_D8D2:
        ; D8D2 JMP enemy_free_if_outside
        jmp enemy_free_if_outside

; 상태 3과 7(종류 B: 3): 폭발이 첫 표시에 도달하면 그 아래의 배경을 교체한다.
blast_replace:
        ; D8D5 JSR enemy_anim_step
        jsr enemy_anim_step
        ; D8D8 LDA <script_event
        lda z:script_event
        ; D8DA BEQ loc_D8E4 ; 18 프레임 뒤의 표시
        bne *+5
        jmp enemy_free_if_outside
        ; D8DC JSR map_replace_blocks ; 이 종류에 속하는 블록을 그린다
        jsr far_s_map_replace_blocks
        ; D8DF INC blast_step ; 조각이 하나 더 사라졌다
        inc a:blast_step
        ; D8E2 INC <<-$0E,X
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
loc_D8E4:
        ; D8E4 JMP enemy_free_if_outside
        jmp enemy_free_if_outside

; 종류 8, 상태 4: 폭발이 끝날 때까지 해롭고, 그다음 오른쪽으로 64 픽셀 옮겨 종류 9가 된다.
blast_step_1:
        ; D8E7 LDA <<-$10,X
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
        ; D8E9 ORA #$40 ; 접촉 켜짐
        ora #$40
        ; D8EB STA <<-$10,X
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
        ; D8ED JSR enemy_anim_step
        jsr enemy_anim_step
        ; D8F0 LDA <script_event
        lda z:script_event
        ; D8F2 BPL loc_D902 ; 끝 표시 b7을 기다린다
        bmi *+5
        jmp enemy_free_if_outside
        ; D8F4 LDA <<-$10,X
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
        ; D8F6 ANDA #$BF ; 접촉 꺼짐
        and #$BF
        ; D8F8 STA <<-$10,X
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
        ; D8FA JSR enemy_move ; x - 64
        jsr enemy_move
        ; D8FD INC <<-$0F,X ; 종류 8 -> 9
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
        inc a
        sta (rP)
        ; D8FF JMP loc_D8AB ; 상태 6에 쓸 지연 56 프레임. 다음은 상태 5
        jmp loc_D8AB

; 종류 9, 상태 5: 조각 두 개가 사라질 때까지 기다린다(둘째 것은 종류 B가 없앤다).
blast_wait_other:
        ; D905 LDA blast_step
        lda a:blast_step
        ; D908 CMPA #$02 ; 정확히 2
        cmp #$02
        ; D90A BNE loc_D90E
        beq *+5
        jmp enemy_free_if_outside
        ; D90C INC <<-$0E,X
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
loc_D90E:
        ; D90E JMP enemy_free_if_outside
        jmp enemy_free_if_outside

; 종류 9, 상태 8: 해롭다. 첫 표시에서 종류 A가 되어 같은 자리의 셋째 조각을 교체한다.
blast_step_2:
        ; D911 LDA <<-$10,X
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
        ; D913 ORA #$40 ; 접촉 켜짐
        ora #$40
        ; D915 STA <<-$10,X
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
        ; D917 JSR enemy_anim_step
        jsr enemy_anim_step
        ; D91A LDA <script_event
        lda z:script_event
        ; D91C BEQ loc_D925 ; 아직 표시 없음
        bne *+5
        jmp enemy_free_if_outside
        ; D91E INC <<-$0F,X ; 종류 9 -> A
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
        inc a
        sta (rP)
        ; D920 JSR map_replace_blocks ; 종류 A의 블록
        jsr far_s_map_replace_blocks
        ; D923 INC <<-$0E,X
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
loc_D925:
        ; D925 JMP enemy_free_if_outside
        jmp enemy_free_if_outside

; 종류 A 상태 9, 종류 B 상태 4: 폭발이 끝날 때까지 해롭고, 그다음 기록을 해제한다.
blast_last:
        ; D928 LDA <<-$10,X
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
        ; D92A ORA #$40 ; 접촉 켜짐
        ora #$40
        ; D92C STA <<-$10,X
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
        ; D92E JSR enemy_anim_step
        jsr enemy_anim_step
        ; D931 LDA <script_event
        lda z:script_event
        ; D933 BPL loc_D938 ; 아직 끝 표시가 아님
        bmi *+5
        jmp enemy_free_if_outside
        ; D935 JSR enemy_free ; 기록을 비운다
        jsr enemy_free
loc_D938:
        ; D938 JMP enemy_free_if_outside
        jmp enemy_free_if_outside

; 종류 B, 상태 1: 조각이 정확히 하나 사라질 때까지 기다린다.
blast_b_wait:
        ; D940 LDA blast_step
        lda a:blast_step
        ; D943 DECA
        dec a
        ; D944 BNE loc_D949 ; 1 아님
        beq *+5
        jmp enemy_free_if_outside
        ; D946 JMP loc_D8AB ; 지연 56 프레임, 다음 상태
        jmp loc_D8AB

; 종류 18, 상태 1: 화면 안에 들어오면 맞을 수 있게 되고 자동 스크롤을 시작한다.
core18_wait:
        ; D96D LDU #core18_window
        ldx #<(core18_window)
        stx z:rU
        ldx #>(core18_window)
        stx z:rU+1
        ; D970 JSR in_window
        jsr in_window
        ; D973 BCC loc_D97D ; 아직 아님
        bcc loc_D97D
        ; D975 LDA <<-$10,X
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
        ; D977 ORA #$40 ; 맞을 수 있음
        ora #$40
        ; D979 STA <<-$10,X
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
        ; D97B INC <<-$0E,X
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
loc_D97D:
        ; D97D LDA <auto_scroll ; 자동 스크롤($10E5). 0이 아니면 새 보병도 막는다(AECB)
        lda z:auto_scroll
        ; D97F BNE loc_D985 ; 이미 진행 중
        beq *+5
        jmp enemy_free_if_outside
        ; D981 LDA #$FF
        lda #$FF
        ; D983 STA <auto_scroll
        sta z:auto_scroll
loc_D985:
        ; D985 JMP enemy_free_if_outside
        jmp enemy_free_if_outside

; 종류 18, 상태 2: 자체 명중 처리, 내구력이 8 남을 때까지.
core18_full:
        ; D988 LDA <<-$10,X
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
        ; D98A BITA #$20 ; b5 = 이번 프레임에 탄에 맞음
        bit #$20
        ; D98C BEQ loc_D9AA ; 맞지 않음
        beq loc_D9AA
        ; D98E ANDA #$DF
        and #$DF
        ; D990 ORA #$40 ; 명중 비트를 지운다, 다시 맞을 수 있다
        ora #$40
        ; D992 STA <<-$10,X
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
        ; D994 LDB <$1A,X
        tax
        ldy #26
        lda (rX),y
        sta z:rB
        sax
        ; D997 SUBB #$01 ; 탄마다 내구력 1
        tax
        lda z:rB
        sec
        sbc #$01
        sta z:rB
        sax
        ; D999 STB <$1A,X
        tax
        lda z:rB
        ldy #26
        sta (rX),y
        sax
        ; D99C CMPB #$08 ; 8 이하로 남았는가?
        ldx z:rB
        cpx #$08
        ; D99E BLS loc_D9C7
        bcc loc_D9C7
        beq loc_D9C7
        ; D9A0 LDB #$15 ; 명중 소리
        ldx #$15
        stx z:rB
        ; D9A2 JSR sound_request
        rol a
        eor #1
        ror a
        jsr far_s_sound_request
        ; D9A5 LDA #$01 ; 아래의 섬광을 요청
        lda #$01
        ; D9A7 STA <$16,X
        ldy #22
        sta (rX),y
loc_D9AA:
        ; D9AA JSR enemy_color_step ; 팔레트 스크립트를 진행
        jsr enemy_color_step
        ; D9AD LDA <script_event
        lda z:script_event
        ; D9AF BEQ loc_D9B6 ; 표시 = 가장 밝은 순간
        beq loc_D9B6
        ; D9B1 LDB #$30 ; 맥동 소리
        ldx #$30
        stx z:rB
        ; D9B3 JSR sound_request
        jsr far_s_sound_request
loc_D9B6:
        ; D9B6 LDA <$16,X
        ldy #22
        lda (rX),y
        ; D9B9 BEQ loc_D9C4 ; 이번 프레임에 명중 없음
        bne *+5
        jmp enemy_free_if_outside
        ; D9BB CLR <$16,X
        ldy #22
        tax
        cla
        sta (rX),y
        sax
        ; D9BE LDU #core_hit_colors ; 섬광 스크립트, 그다음 다시 맥동으로
        ldx #<(core_hit_colors)
        stx z:rU
        ldx #>(core_hit_colors)
        stx z:rU+1
        ; D9C1 JSR enemy_color_start
        jsr enemy_color_start
loc_D9C4:
        ; D9C4 JMP enemy_free_if_outside
        jmp enemy_free_if_outside
loc_D9C7:
        ; D9C7 LDU #core_weak_colors ; 약해짐: 다른 색의 더 빠른 스크립트
        ldx #<(core_weak_colors)
        stx z:rU
        ldx #>(core_weak_colors)
        stx z:rU+1
        ; D9CA JSR enemy_color_start
        jsr enemy_color_start
        ; D9CD INC <<-$0E,X ; 상태 3으로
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
        ; D9CF BRA loc_D9C4
        jmp enemy_free_if_outside

; 종류 18, 상태 3: 마지막 내구력 8.
core18_weak:
        ; D9D1 LDA <<-$10,X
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
        ; D9D3 BITA #$20
        bit #$20
        ; D9D5 BEQ loc_DA08 ; 맞지 않음
        bne *+5
        jmp loc_DA08
        ; D9D7 ANDA #$DF
        and #$DF
        ; D9D9 STA <<-$10,X ; b6은 이미 지워져 있다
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
        ; D9DB LDB <$1A,X
        tax
        ldy #26
        lda (rX),y
        sta z:rB
        sax
        ; D9DE SUBB #$01 ; 탄마다 내구력 1
        tax
        lda z:rB
        sec
        sbc #$01
        sta z:rB
        sax
        ; D9E0 STB <$1A,X
        ldy #26
        tax
        lda z:rB
        sta (rX),y
        sax
        ; D9E3 BLS loc_D9F0 ; 파괴됨
        bcc loc_D9F0
        beq loc_D9F0
        ; D9E5 ORA #$40 ; 다시 맞을 수 있음
        ora #$40
        ; D9E7 STA <<-$10,X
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
        ; D9E9 LDB #$15 ; 명중 소리
        ldx #$15
        stx z:rB
        ; D9EB JSR sound_request
        rol a
        eor #1
        ror a
        jsr far_s_sound_request
        ; D9EE BRA loc_DA08
        bra loc_DA08
loc_D9F0:
        ; D9F0 ORA #$04 ; b2 = 죽는 중
        ora #$04
        ; D9F2 STA <<-$10,X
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
        ; D9F4 JSR enemy_score ; 마지막 탄을 쏜 플레이어의 점수
        jsr far_s_enemy_score
        ; D9F7 LDU #core_dead_color ; 색 8은 $001F 로 남는다
        ldx #<(core_dead_color)
        stx z:rU
        ldx #>(core_dead_color)
        stx z:rU+1
        ; D9FA JSR enemy_color_start
        jsr enemy_color_start
        ; D9FD LDU #core18_blast_anims ; 폭발, 90 프레임
        ldx #<(core18_blast_anims)
        stx z:rU
        ldx #>(core18_blast_anims)
        stx z:rU+1
        ; DA00 JSR enemy_anim_start
        jsr enemy_anim_start
        ; DA03 INC <<-$0E,X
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
        ; DA05 JMP enemy_free_if_outside
        jmp enemy_free_if_outside
loc_DA08:
        ; DA08 JSR enemy_color_step ; 팔레트 스크립트를 진행
        jsr enemy_color_step
        ; DA0B LDA <script_event
        lda z:script_event
        ; DA0D BEQ loc_DA14 ; 표시 없음
        bne *+5
        jmp enemy_free_if_outside
        ; DA0F LDB #$31 ; 둘째 맥동 소리
        ldx #$31
        stx z:rB
        ; DA11 JSR sound_request
        jsr far_s_sound_request
loc_DA14:
        ; DA14 JMP enemy_free_if_outside
        jmp enemy_free_if_outside

; 종류 18, 상태 4: 폭발의 첫 표시에서 다른 모든 적이 죽는다.
core18_explode:
        ; DA17 JSR enemy_anim_step
        jsr enemy_anim_step
        ; DA1A LDA <script_event
        lda z:script_event
        ; DA1C BEQ loc_DA36 ; 18 프레임 뒤의 표시
        bne *+5
        jmp enemy_free_if_outside
        ; DA1E LDB #$2E ; 폭발 소리
        ldx #$2E
        stx z:rB
        ; DA20 JSR sound_request
        jsr far_s_sound_request
        ; DA23 LDB #$80 ; 소리 $80, 보스가 죽을 때 항상 요청된다
        ldx #$80
        stx z:rB
        ; DA25 JSR sound_request
        jsr far_s_sound_request
        ; DA28 INC kill_all_enemies ; $3B2C: D08F 루틴을 쓰는 적이 모두 죽는다
        inc a:kill_all_enemies
        ; DA2B INC spawning_off ; $3B62: 보스가 죽었다
        inc a:spawning_off
        ; DA2E JSR foes_kill_all ; 보병을 죽인다
        jsr far_s_foes_kill_all
        ; DA31 JSR shots_clear ; 탄을 모두 없앤다
        jsr shots_clear
        ; DA34 INC <<-$0E,X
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
loc_DA36:
        ; DA36 JMP enemy_free_if_outside
        jmp enemy_free_if_outside

; 유형 18, 상태 5: 폭발이 끝나면 유형 2C 물체를 만들고 사라진다.
core18_end:
        ; DA39 JSR enemy_anim_step
        jsr enemy_anim_step
        ; DA3C LDA <script_event
        lda z:script_event
        ; DA3E BPL loc_DA49 ; 끝 표시 b7을 기다린다
        bmi *+5
        jmp enemy_free_if_outside
        ; DA40 LDU #core18_blast_script ; 항목 하나: 유형 $2C, 위치 x - $10, y + $78
        ldx #<(core18_blast_script)
        stx z:rU
        ldx #>(core18_blast_script)
        stx z:rU+1
        ; DA43 JSR spawn_script_start ; 바로 만든다
        jsr far_s_spawn_script_start
        ; DA46 JMP enemy_free ; 기록을 비운다
        jmp enemy_free

; 유형 C, 상태 1: 화면에 들어오면 자동 스크롤이 시작된다.
core0c_wait:
        ; DA6D LDU #core0c_window
        ldx #<(core0c_window)
        stx z:rU
        ldx #>(core0c_window)
        stx z:rU+1
        ; DA70 JSR in_window
        jsr in_window
        ; DA73 BCC loc_DA7B ; 아직 아님
        bcs *+5
        jmp enemy_free_if_outside
        ; DA75 LDA #$FF
        lda #$FF
        ; DA77 STA <auto_scroll ; 자동 스크롤, 속도 -1 (b0:60F5 에서 읽음). 그동안 새 보병 없음
        sta z:auto_scroll
        ; DA79 INC <<-$0E,X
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
loc_DA7B:
        ; DA7B JMP enemy_free_if_outside
        jmp enemy_free_if_outside

; 유형 C, 상태 2: 스테이지가 끝까지 스크롤되면 전투가 시작된다.
core0c_wait_scroll:
        ; DA7E LDD <scroll_y_dist
        ldx z:scroll_y_dist+1
        stx z:rB
        lda z:scroll_y_dist
        ; DA80 CMPD #$05FE ; $5FE 픽셀 = 스테이지의 끝
        cmp #$05
        bne L634_
        ldx z:rB
        cpx #$FE
L634_:
        ; DA84 BCS loc_DA92
        bcs *+5
        jmp enemy_free_if_outside
        ; DA86 LDA <<-$10,X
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
        ; DA88 ORA #$40 ; 맞을 수 있음
        ora #$40
        ; DA8A STA <<-$10,X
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
        ; DA8C CLR <auto_scroll ; 자동 스크롤을 멈춘다
        stz z:auto_scroll
        ; DA8E INC <fight_lock ; 보스전 플래그
        inc z:fight_lock
        ; DA90 INC <<-$0E,X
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
loc_DA92:
        ; DA92 JMP enemy_free_if_outside
        jmp enemy_free_if_outside

; 유형 C, 상태 3: D988 처럼 자체 명중 처리, 내구력이 8 남을 때까지.
core0c_full:
        ; DA95 LDA <<-$10,X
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
        ; DA97 BITA #$20 ; b5 = 이번 프레임에 탄에 맞음
        bit #$20
        ; DA99 BEQ loc_DAB7 ; 맞지 않음
        beq loc_DAB7
        ; DA9B ANDA #$DF
        and #$DF
        ; DA9D ORA #$40 ; 명중 비트를 지운다, 다시 맞을 수 있다
        ora #$40
        ; DA9F STA <<-$10,X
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
        ; DAA1 LDB <$1A,X
        tax
        ldy #26
        lda (rX),y
        sta z:rB
        sax
        ; DAA4 SUBB #$01 ; 탄마다 내구력 1
        tax
        lda z:rB
        sec
        sbc #$01
        sta z:rB
        sax
        ; DAA6 STB <$1A,X
        tax
        lda z:rB
        ldy #26
        sta (rX),y
        sax
        ; DAA9 CMPB #$08 ; 8 이하로 남았는가?
        ldx z:rB
        cpx #$08
        ; DAAB BLS loc_DAD4
        bcc loc_DAD4
        beq loc_DAD4
        ; DAAD LDB #$15 ; 명중 소리
        ldx #$15
        stx z:rB
        ; DAAF JSR sound_request
        rol a
        eor #1
        ror a
        jsr far_s_sound_request
        ; DAB2 LDA #$01 ; 아래의 섬광을 요청
        lda #$01
        ; DAB4 STA <$16,X
        ldy #22
        sta (rX),y
loc_DAB7:
        ; DAB7 JSR enemy_color_step ; 팔레트 스크립트를 진행
        jsr enemy_color_step
        ; DABA LDA <script_event
        lda z:script_event
        ; DABC BEQ loc_DAC3 ; 표시 = 가장 밝은 순간
        beq loc_DAC3
        ; DABE LDB #$30 ; 맥동 소리
        ldx #$30
        stx z:rB
        ; DAC0 JSR sound_request
        jsr far_s_sound_request
loc_DAC3:
        ; DAC3 LDA <$16,X
        ldy #22
        lda (rX),y
        ; DAC6 BEQ loc_DAD1 ; 이번 프레임에 명중 없음
        bne *+5
        jmp enemy_free_if_outside
        ; DAC8 CLR <$16,X
        ldy #22
        tax
        cla
        sta (rX),y
        sax
        ; DACB LDU #core_hit_colors ; 섬광 스크립트, 그다음 다시 맥동으로
        ldx #<(core_hit_colors)
        stx z:rU
        ldx #>(core_hit_colors)
        stx z:rU+1
        ; DACE JSR enemy_color_start
        jsr enemy_color_start
loc_DAD1:
        ; DAD1 JMP enemy_free_if_outside
        jmp enemy_free_if_outside
loc_DAD4:
        ; DAD4 LDU #core_weak_colors ; 약해짐: 다른 색의 더 빠른 스크립트
        ldx #<(core_weak_colors)
        stx z:rU
        ldx #>(core_weak_colors)
        stx z:rU+1
        ; DAD7 JSR enemy_color_start
        jsr enemy_color_start
        ; DADA INC <<-$0E,X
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
        ; DADC BRA loc_DAD1
        jmp enemy_free_if_outside

; 유형 C, 상태 4: 마지막 내구력 8, D9D1 과 같다.
core0c_weak:
        ; DADE LDA <<-$10,X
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
        ; DAE0 BITA #$20
        bit #$20
        ; DAE2 BEQ loc_DB12 ; 맞지 않음
        bne *+5
        jmp loc_DB12
        ; DAE4 ANDA #$DF
        and #$DF
        ; DAE6 STA <<-$10,X ; b6은 이미 지워져 있다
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
        ; DAE8 LDB <$1A,X
        tax
        ldy #26
        lda (rX),y
        sta z:rB
        sax
        ; DAEB SUBB #$01 ; 탄마다 내구력 1
        tax
        lda z:rB
        sec
        sbc #$01
        sta z:rB
        sax
        ; DAED STB <$1A,X
        ldy #26
        tax
        lda z:rB
        sta (rX),y
        sax
        ; DAF0 BLS loc_DAFD ; 파괴됨
        bcc loc_DAFD
        beq loc_DAFD
        ; DAF2 ORA #$40 ; 다시 맞을 수 있음
        ora #$40
        ; DAF4 STA <<-$10,X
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
        ; DAF6 LDB #$15 ; 명중 소리
        ldx #$15
        stx z:rB
        ; DAF8 JSR sound_request
        rol a
        eor #1
        ror a
        jsr far_s_sound_request
        ; DAFB BRA loc_DB12
        bra loc_DB12
loc_DAFD:
        ; DAFD ORA #$04 ; b2 = 죽는 중
        ora #$04
        ; DAFF STA <<-$10,X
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
        ; DB01 JSR enemy_score ; 마지막 탄을 쏜 플레이어의 점수
        jsr far_s_enemy_score
        ; DB04 JSR enemy_anim_step ; 첫 그림을 벗어난다. 여기부터 스크립트는 폭발이다
        jsr enemy_anim_step
        ; DB07 LDU #core_dead_color ; 색 8은 $001F 로 남는다
        ldx #<(core_dead_color)
        stx z:rU
        ldx #>(core_dead_color)
        stx z:rU+1
        ; DB0A JSR enemy_color_start
        jsr enemy_color_start
        ; DB0D INC <<-$0E,X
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
        ; DB0F JMP enemy_free_if_outside
        jmp enemy_free_if_outside
loc_DB12:
        ; DB12 JSR enemy_color_step ; 팔레트 스크립트를 진행
        jsr enemy_color_step
        ; DB15 LDA <script_event
        lda z:script_event
        ; DB17 BEQ loc_DB1E ; 표시 없음
        bne *+5
        jmp enemy_free_if_outside
        ; DB19 LDB #$31 ; 둘째 맥동 소리
        ldx #$31
        stx z:rB
        ; DB1B JSR sound_request
        jsr far_s_sound_request
loc_DB1E:
        ; DB1E JMP enemy_free_if_outside
        jmp enemy_free_if_outside

; 유형 C, 상태 5: 이벤트 값 2(25 프레임)에서 전투가 끝나고, 값 1(18 프레임 뒤)에서 배경을 바꾼다.
core0c_explode:
        ; DB21 JSR enemy_anim_step
        jsr enemy_anim_step
        ; DB24 LDA <script_event
        lda z:script_event
        ; DB26 BEQ loc_DB4E ; 이벤트 없음
        bne *+5
        jmp enemy_free_if_outside
        ; DB28 DECA  ; 값이 1인가?
        dec a
        ; DB29 BEQ loc_DB49
        beq loc_DB49
        ; DB2B LDB #$2E ; 폭발 소리
        ldx #$2E
        stx z:rB
        ; DB2D JSR sound_request
        jsr far_s_sound_request
        ; DB30 LDB #$80 ; 소리 $80, 보스가 죽을 때 항상 요청된다
        ldx #$80
        stx z:rB
        ; DB32 JSR sound_request
        jsr far_s_sound_request
        ; DB35 CLR <fight_lock ; 전투가 끝났다
        stz z:fight_lock
        ; DB37 LDA #$FF ; 다시 자동 스크롤. 새 보병 없음
        lda #$FF
        ; DB39 STA <auto_scroll
        sta z:auto_scroll
        ; DB3B INC boss_dead ; $3B2D: 스테이지 승리, 플레이어 코드(897C, C20D)가 쓴다
        inc a:boss_dead
        ; DB3E INC kill_all_enemies ; $3B2C: D08F 루틴을 쓰는 적이 모두 죽는다
        inc a:kill_all_enemies
        ; DB41 JSR foes_kill_all ; 보병을 죽인다
        jsr far_s_foes_kill_all
        ; DB44 JSR shots_clear ; 탄을 모두 없앤다
        jsr shots_clear
        ; DB47 BRA loc_DB4E
        jmp enemy_free_if_outside
loc_DB49:
        ; DB49 JSR map_replace_blocks ; 부서진 벽을 그린다
        jsr far_s_map_replace_blocks
        ; DB4C INC <<-$0E,X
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
loc_DB4E:
        ; DB4E JMP enemy_free_if_outside
        jmp enemy_free_if_outside

; 유형 C, 상태 6: 폭발이 끝나면 기록을 비운다.
core0c_end:
        ; DB51 JSR enemy_anim_step
        jsr enemy_anim_step
        ; DB54 LDA <script_event
        lda z:script_event
        ; DB56 BPL loc_DB5B ; 아직 끝 표시가 아님
        bmi *+5
        jmp enemy_free_if_outside
        ; DB58 JMP enemy_free
        jmp enemy_free

; 유형 12, 상태 1: 보스가 끝나기를 기다린다.
after_blast_wait:
        ; DB79 LDA boss_dead ; 0이 아니면 스테이지 승리
        lda a:boss_dead
        ; DB7C BEQ loc_DB96
        bne *+5
        jmp enemy_free_if_outside
        ; DB7E JSR random ; 난수
        jsr random
        ; DB81 ANDA #$3F ; 0-63 프레임. 0은 256 으로 센다
        and #$3F
        ; DB83 STA <$15,X
        ldy #21
        sta (rX),y
        ; DB86 INC <<-$0E,X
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
        ; DB88 BRA loc_DB96
        jmp enemy_free_if_outside

; 유형 12, 상태 2: 지연을 센다.
after_blast_delay:
        ; DB8A DEC <$15,X
        ldy #21
        tax
        lda (rX),y
        dec a
        sta (rX),y
        sax
        ; DB8D BNE loc_DB96 ; 끝나지 않음
        beq *+5
        jmp enemy_free_if_outside
        ; DB8F INC <<-$0E,X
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
        ; DB91 BRA loc_DB96
        jmp enemy_free_if_outside

; 유형 D와 1C, 상태 1: x $10-$D0 을 기다린다(스테이지 유형 0-2 에서는 y 8-$C0). 유형 E는 다른 범위로 DBC4 에 들어온다.
gun_wait_window:
        ; DBC1 LDU #gun_d_window
        ldx #<(gun_d_window)
        stx z:rU
        ldx #>(gun_d_window)
        stx z:rU+1
loc_DBC4:
        ; DBC4 JSR in_window
        jsr in_window
        ; DBC7 BCC loc_DBCB ; 아직 아님
        bcs *+5
        jmp enemy_free_if_outside
        ; DBC9 INC <<-$0E,X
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
loc_DBCB:
        ; DBCB JMP enemy_free_if_outside
        jmp enemy_free_if_outside

; 유형 D와 1C, 상태 2: 열기.
gun_open:
        ; DBCE JSR enemy_anim_step
        jsr enemy_anim_step
        ; DBD1 LDA <script_event
        lda z:script_event
        ; DBD3 BEQ loc_DBE7 ; 이벤트 없음
        bne *+5
        jmp enemy_free_if_outside
        ; DBD5 BPL loc_DBE1 ; 표식, 끝은 아님
        bpl loc_DBE1
        ; DBD7 LDU #gun_d_raise_anims ; 열림: 둘째 부분인 포신이 올라온다
        ldx #<(gun_d_raise_anims)
        stx z:rU
        ldx #>(gun_d_raise_anims)
        stx z:rU+1
        ; DBDA JSR enemy_anim_start
        jsr enemy_anim_start
        ; DBDD INC <<-$0E,X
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
        ; DBDF BRA loc_DBE7
        jmp enemy_free_if_outside
loc_DBE1:
        ; DBE1 LDA <<-$10,X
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
        ; DBE3 ORA #$40 ; 반쯤 열림: 이제부터 맞을 수 있다
        ora #$40
        ; DBE5 STA <<-$10,X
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
loc_DBE7:
        ; DBE7 JMP enemy_free_if_outside
        jmp enemy_free_if_outside

; 유형 D와 1C, 상태 3: 포신이 올라오고 나서 시작 방향을 보인다.
gun_raise:
        ; DBEA JSR enemy_anim_step
        jsr enemy_anim_step
        ; DBED LDA <script_event
        lda z:script_event
        ; DBEF BEQ loc_DBF5 ; 17프레임
        bne *+5
        jmp enemy_free_if_outside
        ; DBF1 INC <<-$0E,X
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
        ; DBF3 BRA loc_DC36
        jmp loc_DC36

; 유형 D, 상태 4: 가장 가까운 플레이어 쪽으로 돌고 방향이 맞으면 쏜다. 범위 밖이면 되돌리고 닫는다.
gun_d_aim:
        ; DBF8 LDU #gun_d_window
        ldx #<(gun_d_window)
        stx z:rU
        ldx #>(gun_d_window)
        stx z:rU+1
        ; DBFB JSR in_window
        jsr in_window
        ; DBFE BCS loc_DC0B ; 아직 범위 안
        bcs loc_DC0B
loc_DC00:
        ; DC00 LDA #$0C ; 범위 밖: 원하는 방향 = 왼쪽
        lda #$0C
        ; DC02 STA <$18,X
        ldy #24
        sta (rX),y
        ; DC05 INC <<-$0E,X ; 두 상태 뒤: 6, 되돌리기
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
        ; DC07 INC <<-$0E,X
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
        ; DC09 BRA loc_DC58
        jmp enemy_free_if_outside
loc_DC0B:
        ; DC0B JSR target_nearest_player ; +$1E = 가장 가까운 활동 중인 플레이어
        jsr target_nearest_player
        ; DC0E JSR aim_at_target ; +$18 = 그 플레이어로 향하는 방향
        jsr aim_at_target
        ; DC11 JSR turn_amount ; A = 필요한 회전, 부호 있음
        jsr turn_amount
        ; DC14 BNE loc_DC21 ; 방향이 맞지 않음
        bne loc_DC21
loc_DC16:
        ; DC16 JSR eshoot_step ; 발사 지연과 발사. 이벤트 1 = 쏘았다
        jsr eshoot_step
        ; DC19 LDA <script_event
        lda z:script_event
        ; DC1B BEQ loc_DC21
        beq loc_DC21
        ; DC1D INC <<-$0E,X ; 반동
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
        ; DC1F BRA loc_DC58
        jmp enemy_free_if_outside
loc_DC21:
        ; DC21 DEC <$15,X ; 다음 단계까지의 프레임
        ldy #21
        tax
        lda (rX),y
        dec a
        sta (rX),y
        sax
        ; DC24 BNE loc_DC58
        beq *+5
        jmp enemy_free_if_outside
        ; DC26 LDB <turn_step ; D39B 에서 온 부호 있는 회전
        ldx z:turn_step
        stx z:rB
        ; DC28 BEQ loc_DC36 ; 방향이 맞음: 다시 그리기만 한다
        beq loc_DC36
        ; DC2A LDA #$01 ; 시계 방향으로 한 단계, 22.5 도
        lda #$01
        ; DC2C TSTB
        ldx z:rB
        ; DC2D BPL loc_DC30
        bpl loc_DC30
        ; DC2F NEGA  ; 또는 반시계 방향
        eor #$FF
        inc a
loc_DC30:
        ; DC30 ADDA <<-3,X
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        clc
        adc (rP)
        ; DC32 ANDA #$0F ; 16 방향
        and #$0F
        ; DC34 STA <<-3,X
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
loc_DC36:
        ; DC36 LDU #gun_d_turn_times ; 회전 단계 사이의 지연, 랭크별
        ldx #<(gun_d_turn_times)
        stx z:rU
        ldx #>(gun_d_turn_times)
        stx z:rU+1
        ; DC39 LDB diff_level
        ldx a:diff_level
        stx z:rB
        ; DC3C LDA B,U
        ldy z:rB
        lda (rU),y
        ; DC3E STA <$15,X
        ldy #21
        sta (rX),y
        ; DC41 LDU #gun_d_aim_anims ; 포신 그림, 방향마다 포인터 하나
        ldx #<(gun_d_aim_anims)
        stx z:rU
        ldx #>(gun_d_aim_anims)
        stx z:rU+1
        ; DC44 LDA <<-3,X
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
        ; DC46 LSLA  ; 포인터당 2바이트
        asl a
        ; DC47 LEAU A,U
        php
        clx
        tay
        bpl L642_
        dex
L642_:
        clc
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
        plp
loc_DC49:
        ; DC49 LDA <<-$10,X ; 공통 끝부분: U = 그림의 포인터, 부분 2만 바꾼다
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
        ; DC4B ANDA #$FD ; 부분 1을 애니메이션 시작에서 뺀다
        and #$FD
        ; DC4D STA <<-$10,X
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
        ; DC4F JSR enemy_anim_start
        jsr enemy_anim_start
        ; DC52 LDA <<-$10,X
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
        ; DC54 ORA #$02 ; 부분 1을 다시 넣는다
        ora #$02
        ; DC56 STA <<-$10,X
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
loc_DC58:
        ; DC58 JMP enemy_free_if_outside
        jmp enemy_free_if_outside

; 유형 D, 1C, E, 상태 5: 5프레임 반동 뒤 다시 조준.
gun_recoil:
        ; DC5B JSR enemy_anim_step
        jsr enemy_anim_step
        ; DC5E LDA <script_event
        lda z:script_event
        ; DC60 BEQ loc_DC64 ; 끝나지 않음
        bne *+5
        jmp enemy_free_if_outside
        ; DC62 DEC <<-$0E,X ; 상태 4 로 복귀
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
        dec a
        sta (rP)
        sax
loc_DC64:
        ; DC64 JMP enemy_free_if_outside
        jmp enemy_free_if_outside

; 유형 D와 1C, 상태 6: 왼쪽으로 돌고 나서 닫는다.
gun_turn_back:
        ; DC67 JSR turn_amount
        jsr turn_amount
        ; DC6A BNE loc_DC21 ; 아직 아님: 다음 단계
        beq *+5
        jmp loc_DC21
        ; DC6C LDU #gun_d_closing_anims ; 닫기, 44프레임
        ldx #<(gun_d_closing_anims)
        stx z:rU
        ldx #>(gun_d_closing_anims)
        stx z:rU+1
        ; DC6F JSR enemy_anim_start
        jsr enemy_anim_start
        ; DC72 INC <<-$0E,X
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
        ; DC74 JMP enemy_free_if_outside
        jmp enemy_free_if_outside

; 유형 D, 1C, E, 상태 7: 닫기.
gun_close:
        ; DC77 JSR enemy_anim_step
        jsr enemy_anim_step
        ; DC7A LDA <script_event
        lda z:script_event
        ; DC7C BEQ gun_rest ; 이벤트 없음
        bne *+5
        jmp enemy_free_if_outside
        ; DC7E BPL loc_DC84 ; 표식, 끝은 아님
        bpl loc_DC84
        ; DC80 INC <<-$0E,X ; 완전히 닫혔다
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
        ; DC82 BRA gun_rest
        jmp enemy_free_if_outside
loc_DC84:
        ; DC84 LDA <<-$10,X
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
        ; DC86 ANDA #$BF ; 더는 맞지 않음
        and #$BF
        ; DC88 STA <<-$10,X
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

; 유형 D, 1C, E, 마지막 상태: 화면을 벗어날 때까지 아무것도 안 한다.
gun_rest:
        ; DC8A JMP enemy_free_if_outside
        jmp enemy_free_if_outside

; 종류 1C, 상태 4.
gun_1c_aim:
        ; DC9B LDU #gun_d_window
        ldx #<(gun_d_window)
        stx z:rU
        ldx #>(gun_d_window)
        stx z:rU+1
        ; DC9E JSR in_window
        jsr in_window
        ; DCA1 LBCC loc_DC00 ; 범위 밖: 되돌리고 닫는다
        bcs *+5
        jmp loc_DC00
        ; DCA5 JSR target_nearest_player ; +$1E = 가장 가까운 활동 중인 플레이어
        jsr target_nearest_player
        ; DCA8 JSR aim_at_target ; +$18 = 그 플레이어로 향하는 방향
        jsr aim_at_target
        ; DCAB JSR turn_amount ; 회전을 $10DA 에 남긴다
        jsr turn_amount
        ; DCAE JMP loc_DC16 ; 먼저 쏘고 그다음에 돈다
        jmp loc_DC16

; 유형 E, 상태 2: 열기.
gun_e_open:
        ; DCE6 JSR enemy_anim_step
        jsr enemy_anim_step
        ; DCE9 LDA <script_event
        lda z:script_event
        ; DCEB BEQ loc_DCF9 ; 이벤트 없음
        bne *+5
        jmp enemy_free_if_outside
        ; DCED BPL loc_DCF3 ; 표식, 끝은 아님
        bpl loc_DCF3
        ; DCEF INC <<-$0E,X ; 열림: 첫 회전 지연과 그림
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
        ; DCF1 BRA loc_DD42
        jmp loc_DD42
loc_DCF3:
        ; DCF3 LDA <<-$10,X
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
        ; DCF5 ORA #$40 ; 반쯤 열림: 이제부터 맞을 수 있다
        ora #$40
        ; DCF7 STA <<-$10,X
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
loc_DCF9:
        ; DCF9 JMP enemy_free_if_outside
        jmp enemy_free_if_outside

; 유형 E, 상태 3: DBF8 과 같고 방향 수가 적다.
gun_e_aim:
        ; DCFC LDU #gun_e_window
        ldx #<(gun_e_window)
        stx z:rU
        ldx #>(gun_e_window)
        stx z:rU+1
        ; DCFF JSR in_window
        jsr in_window
        ; DD02 BCS loc_DD0F ; 아직 범위 안
        bcs loc_DD0F
        ; DD04 LDA #$0C ; 범위 밖: 원하는 방향 = 왼쪽
        lda #$0C
        ; DD06 STA <$18,X
        ldy #24
        sta (rX),y
        ; DD09 INC <<-$0E,X ; 두 상태 뒤: 5, 되돌리기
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
        ; DD0B INC <<-$0E,X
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
        ; DD0D BRA loc_DD5A
        jmp enemy_free_if_outside
loc_DD0F:
        ; DD0F JSR target_nearest_player ; +$1E = 가장 가까운 활동 중인 플레이어
        jsr target_nearest_player
        ; DD12 JSR aim_at_target ; +$18 = 그 플레이어로 향하는 방향
        jsr aim_at_target
        ; DD15 JSR turn_amount
        jsr turn_amount
        ; DD18 BNE loc_DD25 ; 방향이 맞지 않음
        bne loc_DD25
        ; DD1A JSR eshoot_step ; 발사 지연과 발사
        jsr eshoot_step
        ; DD1D LDA <script_event
        lda z:script_event
        ; DD1F BEQ loc_DD25
        beq loc_DD25
        ; DD21 INC <<-$0E,X ; 반동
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
        ; DD23 BRA loc_DD5A
        jmp enemy_free_if_outside
loc_DD25:
        ; DD25 DEC <$15,X ; 다음 단계까지의 프레임
        ldy #21
        tax
        lda (rX),y
        dec a
        sta (rX),y
        sax
        ; DD28 BNE loc_DD5A
        beq *+5
        jmp enemy_free_if_outside
        ; DD2A LDB <turn_step ; D39B 에서 온 부호 있는 회전
        ldx z:turn_step
        stx z:rB
        ; DD2C BEQ loc_DD42
        beq loc_DD42
        ; DD2E LDA #$01 ; 시계 방향으로 한 단계
        lda #$01
        ; DD30 TSTB
        ldx z:rB
        ; DD31 BPL loc_DD34
        bpl loc_DD34
        ; DD33 NEGA  ; 또는 반시계 방향
        eor #$FF
        inc a
loc_DD34:
        ; DD34 ADDA <<-3,X
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        clc
        adc (rP)
        ; DD36 ANDA #$0F
        and #$0F
        ; DD38 CMPA #$0B ; 왼쪽 아래: 불가능
        cmp #$0B
        ; DD3A BEQ loc_DD42
        beq loc_DD42
        ; DD3C CMPA #$0F ; 바로 위는 방향 0, $0F 는 불가능
        cmp #$0F
        ; DD3E BEQ loc_DD42
        beq loc_DD42
        ; DD40 STA <<-3,X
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
loc_DD42:
        ; DD42 LDU #gun_e_turn_times ; 회전 단계 사이의 지연, 랭크별
        ldx #<(gun_e_turn_times)
        stx z:rU
        ldx #>(gun_e_turn_times)
        stx z:rU+1
        ; DD45 LDB diff_level
        ldx a:diff_level
        stx z:rB
        ; DD48 LDA B,U
        ldy z:rB
        lda (rU),y
        ; DD4A STA <$15,X
        ldy #21
        sta (rX),y
        ; DD4D LDU #gun_e_aim_anims ; $0C, $0D, $0E 의 포신 그림
        ldx #<(gun_e_aim_anims)
        stx z:rU
        ldx #>(gun_e_aim_anims)
        stx z:rU+1
        ; DD50 LDA <<-3,X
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
        ; DD52 SUBA #$0C
        sec
        sbc #$0C
        ; DD54 LSLA
        asl a
        ; DD55 LEAU A,U
        php
        clx
        tay
        bpl L647_
        dex
L647_:
        clc
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
        plp
        ; DD57 JMP loc_DC49 ; 공통 끝부분으로 그린다
        jmp loc_DC49

; 유형 E, 상태 5: 왼쪽으로 돌고 나서 닫는다.
gun_e_turn_back:
        ; DD5D JSR turn_amount
        jsr turn_amount
        ; DD60 BNE loc_DD25 ; 아직 아님
        beq *+5
        jmp loc_DD25
        ; DD62 LDU #gun_e_closing_anims ; 닫기, 40프레임
        ldx #<(gun_e_closing_anims)
        stx z:rU
        ldx #>(gun_e_closing_anims)
        stx z:rU+1
        ; DD65 JSR enemy_anim_start
        jsr enemy_anim_start
        ; DD68 INC <<-$0E,X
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
        ; DD6A JMP enemy_free_if_outside
        jmp enemy_free_if_outside

; 유형 13 과 14, 상태 1: x가 9-$D0 이면 피격 가능.
gun_fixed_wait:
        ; DD82 LDU #gun_fixed_window
        ldx #<(gun_fixed_window)
        stx z:rU
        ldx #>(gun_fixed_window)
        stx z:rU+1
        ; DD85 JSR in_window
        jsr in_window
        ; DD88 BCC loc_DD92 ; 아직 아님
        bcs *+5
        jmp enemy_free_if_outside
        ; DD8A LDA <<-$10,X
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
        ; DD8C ORA #$40 ; 맞을 수 있음
        ora #$40
        ; DD8E STA <<-$10,X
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
        ; DD90 INC <<-$0E,X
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
loc_DD92:
        ; DD92 JMP enemy_free_if_outside
        jmp enemy_free_if_outside

; 유형 13 과 14, 상태 2: 발사 지연. 이벤트 1 = 쏘았다.
gun_fixed_shoot:
        ; DD95 JSR target_nearest_player ; 가장 가까운 플레이어가 표적
        jsr target_nearest_player
        ; DD98 JSR eshoot_step ; 지연이 끝나면 쏜다
        jsr eshoot_step
        ; DD9B LDA <script_event
        lda z:script_event
        ; DD9D BEQ loc_DDA1 ; 탄 없음
        bne *+5
        jmp enemy_free_if_outside
        ; DD9F INC <<-$0E,X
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
loc_DDA1:
        ; DDA1 JMP enemy_free_if_outside
        jmp enemy_free_if_outside

; 유형 13 과 14, 상태 3: 그림을 한 번 돌리고 다시 쏜다.
gun_fixed_recoil:
        ; DDA4 JSR enemy_anim_step
        jsr enemy_anim_step
        ; DDA7 LDA <script_event
        lda z:script_event
        ; DDA9 BEQ loc_DDAD ; 끝나지 않음
        bne *+5
        jmp enemy_free_if_outside
        ; DDAB DEC <<-$0E,X ; 상태 2 로 복귀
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
        dec a
        sta (rP)
        sax
loc_DDAD:
        ; DDAD JMP enemy_free_if_outside
        jmp enemy_free_if_outside

; 유형 1D, 상태 1: 밖으로 나오면 피격 가능.
gun_1d_appear:
        ; DE24 JSR enemy_anim_step
        jsr enemy_anim_step
        ; DE27 LDA <script_event
        lda z:script_event
        ; DE29 BEQ loc_DE33 ; 아직 아님
        bne *+5
        jmp enemy_free_if_outside
        ; DE2B LDA <<-$10,X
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
        ; DE2D ORA #$40 ; 맞을 수 있음
        ora #$40
        ; DE2F STA <<-$10,X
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
        ; DE31 INC <<-$0E,X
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
loc_DE33:
        ; DE33 JMP enemy_free_if_outside
        jmp enemy_free_if_outside

; 종류 1D, 상태 2.
gun_1d_shoot:
        ; DE36 JSR enemy_anim_step
        jsr enemy_anim_step
        ; DE39 JSR target_nearest_player ; 가장 가까운 플레이어가 표적
        jsr target_nearest_player
        ; DE3C JSR eshoot_step ; 지연이 끝나면 쏜다
        jsr eshoot_step
        ; DE3F LDA <script_event
        lda z:script_event
        ; DE41 BEQ loc_DE4B ; 탄 없음
        bne *+5
        jmp enemy_free_if_outside
        ; DE43 LDU #gun_1d_recoil_anims ; 반동, 11 프레임, 이어서 대기 반복으로 간다
        ldx #<(gun_1d_recoil_anims)
        stx z:rU
        ldx #>(gun_1d_recoil_anims)
        stx z:rU+1
        ; DE46 JSR enemy_anim_start
        jsr enemy_anim_start
        ; DE49 INC <<-$0E,X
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
loc_DE4B:
        ; DE4B JMP enemy_free_if_outside
        jmp enemy_free_if_outside

; 종류 1D, 상태 3.
gun_1d_recoil:
        ; DE4E JSR enemy_anim_step
        jsr enemy_anim_step
        ; DE51 LDA <script_event
        lda z:script_event
        ; DE53 BEQ loc_DE57 ; 끝나지 않음
        bne *+5
        jmp enemy_free_if_outside
        ; DE55 DEC <<-$0E,X ; 상태 2 로 복귀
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
        dec a
        sta (rP)
        sax
loc_DE57:
        ; DE57 JMP enemy_free_if_outside
        jmp enemy_free_if_outside
