; CODE0: 아케이드 코드 9057 - 9143 를 옮긴 것(원본: src/main/stage_intro.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- stage_intro_step: stage_ready가 서기 전의 방 시작 연출 (한 프레임)
; 안내판을 띄우고, 방 0에서는 앉아 있던 주인공을 일으킨다. 앞 방에 던질 물건을 남기고 왔으면 100점씩 20번(2000점)을 더하고, 주인공을 점멸시키다가 조작을 시작하게 한다.
stage_intro_step:
        ; 9057 LDA <intro_panel ; 안내판은 한 번만 그린다
        lda a:intro_panel
        ; 9059 BNE loc_9079
        bne loc_9079
        ; 905B JSR snd_room_ready ; 방 시작 소리 (명령 $2A)
        jsr far_s_snd_room_ready
        ; 905E INC <intro_panel ; 그렸다고 표시
        inc a:intro_panel
        ; 9060 LDU #intro_panel_tiles ; 안내판 그림 (타일, 색)
        ldx #<(intro_panel_tiles)
        stx z:rU
        ldx #>(intro_panel_tiles)
        stx z:rU+1
        ; 9063 LDX #vram_intro_panel ; 안내판 위치
        ldx #<(vram_intro_panel)
        stx z:rX
        ldx #>(vram_intro_panel)
        stx z:rX+1
        ; 9066 LDB #$0A ; 가로 10칸
        ldx #$0A
        stx z:rB
        ; 9068 STB <tmp_50
        ldx z:rB
        stx a:tmp_50
loc_906A:
        ; 906A LDD ,U++ ; 타일과 색 한 쌍
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L318_
        inc z:rU+1
L318_:
        inc z:rU
        bne L319_
        inc z:rU+1
L319_:
        ; 906C STA ,X
        jsr vstA_X0
        ; 906E STB >-$400,X
        ldx #$00
        ldy #$FC
        jsr vstB_X
        ; 9072 LEAX <$20,X ; 오른쪽 칸
        tay
        clc
        lda z:rX
        adc #32
        sta z:rX
        bcc L320_
        inc z:rX+1
L320_:
        tya
        ; 9075 DEC <tmp_50
        dec a:tmp_50
        ; 9077 BNE loc_906A
        bne loc_906A
loc_9079:
        ; 9079 JSR too_many_visits ; 방문 횟수가 많을 때의 추가 처리
        jsr far_s_too_many_visits
        ; 907C LDX #obj0_ix ; 주인공
        ldx #<(obj0_ix)
        stx z:rX
        ldx #>(obj0_ix)
        stx z:rX+1
        ; 907F LDA <stage ; 앉아서 시작하는 것은 방 0뿐
        lda a:stage
        ; 9081 BNE loc_90BF
        beq *+5
        jmp loc_90BF
        ; 9083 LDA <<-8,X ; 주인공 타일
        tax
        clc
        lda z:rX
        adc #<(-8)
        sta z:rP
        lda z:rX+1
        adc #>(-8)
        sta z:rP+1
        txa
        lda (rP)
        ; 9085 CMPA #$5A ; $5A = 앉아 있는 그림
        cmp #$5A
        ; 9087 BNE loc_90BF
        bne loc_90BF
        ; 9089 LDU #anim_player ; 걷기 애니메이션 표
        ldx #<(anim_player)
        stx z:rU
        ldx #>(anim_player)
        stx z:rU+1
        ; 908C LDA rank_row ; 앉아 있은 시간
        lda a:rank_row
        ; 908F CMPA #$20 ; 32프레임 동안 그대로 앉아 있는다
        cmp #$20
        ; 9091 BCS loc_90B6
        bcc loc_90B6
        ; 9093 BHI loc_90AD
        beq L321_
        bcs loc_90AD
L321_:
        ; 9095 INC obj14_on ; 일어나는 순간: 빈 의자 obj14를 보인다
        inc a:obj14_on
        ; 9098 LDA <<2,X ; 충돌 무시를 푼다
        ldy #2
        lda (rX),y
        ; 909A ANDA #$FE
        and #$FE
        ; 909C STA <<2,X
        ldy #2
        sta (rX),y
        ; 909E LDA #$03 ; 3픽셀 위로 올려
        lda #$03
        ; 90A0 ADDA <<-$0A,X
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        clc
        adc (rP)
        ; 90A2 STA <<-$0A,X ; 의자에서 일으킨다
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
        ; 90A4 ADDA #$10 ; 두 번째 스프라이트는 16픽셀 위
        clc
        adc #$10
        ; 90A6 STA <$1E,X
        ldy #30
        sta (rX),y
        ; 90A9 LDB #$03 ; 위를 보는 모습
        ldx #$03
        stx z:rB
        ; 90AB BRA loc_90B3
        bra loc_90B3
loc_90AD:
        ; 90AD CMPA #$34 ; 일어난 뒤 52프레임까지는
        cmp #$34
        ; 90AF BCS loc_90B6 ; 잠깐 서 있는다
        bcc loc_90B6
        ; 90B1 BCC loc_90BF
        bcs loc_90BF
loc_90B3:
        ; 90B3 JSR anim_set ; 선 모습으로 바꾼다
        jsr anim_set
loc_90B6:
        ; 90B6 INC rank_row ; 시간 +1
        inc a:rank_row
        ; 90B9 JSR calc_draw_flip ; 화면 뒤집기 상태
        jsr calc_draw_flip
        ; 90BC JMP build_sprites ; 스프라이트 버퍼를 만들고 끝
        jmp build_sprites
loc_90BF:
        ; 90BF LDA intro_bonus_cnt ; 남긴 물건 보너스 (방을 나갈 때 $C382가 0으로 만든다)
        lda a:intro_bonus_cnt
        ; 90C2 CMPA #$1E ; $1E면 줄 보너스가 없다
        cmp #$1E
        ; 90C4 BEQ loc_90E4
        beq loc_90E4
        ; 90C6 LDA <frame_lo ; 4프레임마다 한 번
        lda a:frame_lo
        ; 90C8 ANDA #$03
        and #$03
        ; 90CA BNE loc_90E4
        bne loc_90E4
        ; 90CC INC intro_bonus_cnt ; 더한 횟수
        inc a:intro_bonus_cnt
        ; 90CF LDA intro_bonus_cnt
        lda a:intro_bonus_cnt
        ; 90D2 CMPA #$14 ; 20번 = 2000점
        cmp #$14
        ; 90D4 BNE loc_90DB
        bne loc_90DB
        ; 90D6 LDA #$1E ; $1E = 끝
        lda #$1E
        ; 90D8 STA intro_bonus_cnt
        sta a:intro_bonus_cnt
loc_90DB:
        ; 90DB LDD #$040B ; 작업 4, 인자 $0B = 100점 더하기
        ldx #$0B
        stx z:rB
        lda #$04
        ; 90DE JSR post_task
        jsr far_s_post_task
        ; 90E1 JSR snd_letter ; 점수 올라가는 소리
        jsr far_s_snd_letter
loc_90E4:
        ; 90E4 LDA heart_goal ; 점멸 시간
        lda a:heart_goal
        ; 90E7 CMPA #$60 ; 96프레임까지 점멸
        cmp #$60
        ; 90E9 BHI loc_90FC
        beq L322_
        bcs loc_90FC
L322_:
        ; 90EB ANDA #$03 ; 4프레임마다 한 번
        and #$03
        ; 90ED CMPA #$03
        cmp #$03
        ; 90EF BNE loc_913A
        beq *+5
        jmp loc_913A
        ; 90F1 LDA <<-7,X ; 색 번호를 바꿔 주인공을 점멸시킨다
        tax
        clc
        lda z:rX
        adc #<(-7)
        sta z:rP
        lda z:rX+1
        adc #>(-7)
        sta z:rP+1
        txa
        lda (rP)
        ; 90F3 EORA #$06
        eor #$06
        ; 90F5 STA <<-7,X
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
        ; 90F7 STA <$21,X ; 두 번째 스프라이트도 같이
        ldy #33
        sta (rX),y
        ; 90FA BRA loc_913A
        jmp loc_913A
loc_90FC:
        ; 90FC INC <stage_ready ; 이제 조작을 시작한다
        inc a:stage_ready
        ; 90FE LDA <<-7,X ; 주인공 색을 원래(0)로
        tax
        clc
        lda z:rX
        adc #<(-7)
        sta z:rP
        lda z:rX+1
        adc #>(-7)
        sta z:rP+1
        txa
        lda (rP)
        ; 9100 ANDA #$F0
        and #$F0
        ; 9102 STA <<-7,X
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
        ; 9104 STA <$21,X ; 두 번째 스프라이트도 같이
        ldy #33
        sta (rX),y
        ; 9107 LDD #$0000 ; 연출에 쓴 카운터들을 비운다
        stz z:rB
        lda #$00
        ; 910A STD rank_row
        sta a:rank_row
        ldx z:rB
        stx a:rank_row+1
        ; 910D STA name_col ; 박치기 뒤에 돌아갈 동작도 0으로
        sta a:name_col
        ; 9110 LDA <intro_panel ; 안내판이 그려져 있나
        lda a:intro_panel
        ; 9112 CMPA #$01
        cmp #$01
        ; 9114 BNE loc_913D
        bne loc_913D
        ; 9116 INC <intro_panel ; 지웠다고 표시
        inc a:intro_panel
        ; 9118 LDU #vram_intro_panel ; 안내판 위치
        ldx #<(vram_intro_panel)
        stx z:rU
        ldx #>(vram_intro_panel)
        stx z:rU+1
        ; 911B LDB #$0A ; 가로 10칸
        ldx #$0A
        stx z:rB
        ; 911D STB <tmp_50
        ldx z:rB
        stx a:tmp_50
        ; 911F LDB #$E0 ; 앞쪽 칸들의 바닥 색
        ldx #$E0
        stx z:rB
loc_9121:
        ; 9121 LDA #$6A ; 빈 바닥 타일
        lda #$6A
        ; 9123 STA ,U
        jsr vstA_U0
        ; 9125 STB >-$400,U ; 바닥 색
        ldx #$00
        ldy #$FC
        jsr vstB_U
        ; 9129 LEAU <$20,U
        tay
        clc
        lda z:rU
        adc #32
        sta z:rU
        bcc L323_
        inc z:rU+1
L323_:
        tya
        ; 912C DEC <tmp_50 ; 다 지웠나
        dec a:tmp_50
        ; 912E BEQ loc_913D
        beq loc_913D
        ; 9130 LDA <tmp_50 ; 절반을 지난 뒤로는
        lda a:tmp_50
        ; 9132 CMPA #$05
        cmp #$05
        ; 9134 BNE loc_9121
        bne loc_9121
        ; 9136 LDB #$60 ; 좌우가 반대인 바닥 색으로
        ldx #$60
        stx z:rB
        ; 9138 BRA loc_9121
        bra loc_9121
loc_913A:
        ; 913A INC heart_goal ; 점멸 시간 +1
        inc a:heart_goal
loc_913D:
        ; 913D JSR demo_game_over_blink ; 데모일 때의 안내 글자
        jsr demo_game_over_blink
        ; 9140 JSR calc_draw_flip ; 화면 뒤집기 상태
        jsr calc_draw_flip
        ; 9143 JMP build_sprites ; 스프라이트 버퍼를 만들고 끝
        jmp build_sprites
