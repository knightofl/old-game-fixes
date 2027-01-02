; CODE4: 아케이드 코드 DF8E - E01E 를 옮긴 것(원본: src/main/enemy_types_1.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 3발 연발의 매개변수를 설정하고 한 프레임을 실행한다(burst_step 으로 이어짐).
burst_3_step:
        ; DF8E LDU #burst_shot_record ; 탄 기록: 유형 0, 상태 바이트 $C1, 플래그 0
        ldx #<(burst_shot_record)
        stx z:rU
        ldx #>(burst_shot_record)
        stx z:rU+1
        ; DF91 STU burst_shot_ptr
        ldx z:rU
        stx a:burst_shot_ptr+1
        ldx z:rU+1
        stx a:burst_shot_ptr
        ; DF94 LDU #burst_27_offsets ; 시작 오프셋
        ldx #<(burst_27_offsets)
        stx z:rU
        ldx #>(burst_27_offsets)
        stx z:rU+1
        ; DF97 STU burst_offset_ptr
        ldx z:rU
        stx a:burst_offset_ptr+1
        ldx z:rU+1
        stx a:burst_offset_ptr
        ; DF9A LDU #burst_27_dirs ; 방향 9, 8, 7: 아래로 퍼지는 부채꼴
        ldx #<(burst_27_dirs)
        stx z:rU
        ldx #>(burst_27_dirs)
        stx z:rU+1
        ; DF9D STU burst_dir_ptr
        ldx z:rU
        stx a:burst_dir_ptr+1
        ldx z:rU+1
        stx a:burst_dir_ptr
        ; DFA0 LDA #$03 ; 탄 3 개
        lda #$03
        ; DFA2 STA burst_count
        sta a:burst_count

; 매개변수 $3B28, $3B53, $3B55, $3B57 로 연발의 한 프레임을 처리. 출력: 마지막 탄이 나갔거나 빈 탄 기록이 없으면 $10A1 = 1.
burst_step:
        ; DFA5 CLR <script_event
        stz z:script_event
        ; DFA7 DEC <$17,X ; 다음 탄까지의 프레임
        ldy #23
        tax
        lda (rX),y
        dec a
        sta (rX),y
        sax
        ; DFAA BEQ loc_DFAD
        beq loc_DFAD
        ; DFAC RTS
        rts
loc_DFAD:
        ; DFAD STA <saved_a
        sta z:saved_a
        ; DFAF LDA #$0B
        lda #$0B
        ; DFB1 STA IO_BANKSWITCH
        jsr setbank
        ; DFB4 LDA <saved_a
        lda z:saved_a
        ; DFB6 JSR eshot_find_free ; Y = $1540 에 있는 적 탄의 빈 기록
        jsr eshot_find_free
        ; DFB9 BCS loc_E01C ; 빈 기록 없음: 연발은 여기서 끝난다
        bcc *+5
        jmp loc_E01C
        ; DFBB LDU burst_shot_ptr
        ldx a:burst_shot_ptr+1
        stx z:rU
        ldx a:burst_shot_ptr
        stx z:rU+1
        ; DFBE LDA ,U
        lda (rU)
        ; DFC0 STA <<-$0F,Y ; 탄 유형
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
        ; DFC2 CLR <<-$0E,Y ; 상태 0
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
        ; DFC4 LDA <<1,U
        ldy #1
        lda (rU),y
        ; DFC6 STA <<-$10,Y ; 상태 바이트 $C1: 활동 중, 맞힐 수 있음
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
        ; DFC8 LDA <<2,U
        ldy #2
        lda (rU),y
        ; DFCA STA <<-2,Y ; 효과 없음, E00B 에서 덮어쓴다: 플래그라면 -2가 아니라 +2여야 한다(어차피 값은 0)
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
        ; DFCC LDA #$01
        lda #$01
        ; DFCE STA <<5,Y ; 한 부분
        ldy #5
        sta (rY),y
        ; DFD0 PSHS Y,X
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ; DFD2 LEAX ,Y
        ldx z:rY
        stx z:rX
        ldx z:rY+1
        stx z:rX+1
        ; DFD4 LDU #eshot5_script ; 탄 그림
        ldx #<(eshot5_script)
        stx z:rU
        ldx #>(eshot5_script)
        stx z:rU+1
        ; DFD7 JSR script_set ; 애니메이션 시작(뱅크 A)
        jsr far_s_script_set
        ; DFDA PULS X,Y
        plx
        stx z:rX+1
        plx
        stx z:rX
        plx
        stx z:rY+1
        plx
        stx z:rY
        ; DFDC LDU burst_offset_ptr ; 이 탄의 시작 오프셋
        ldx a:burst_offset_ptr+1
        stx z:rU
        ldx a:burst_offset_ptr
        stx z:rU+1
        ; DFDF LDB <$19,X ; 탄 번호
        ldy #25
        lda (rX),y
        sta z:rB
        ; DFE2 LSLB
        asl z:rB
        ; DFE3 LEAU B,U
        lda z:rB
        clx
        tay
        bpl L659_
        dex
L659_:
        clc
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
        ; DFE5 LDA <<-$0C,X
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
        ; DFE7 ADDA ,U ; x + 오프셋
        clc
        adc (rU)
        ; DFE9 STA <<-$0C,Y
        tax
        clc
        lda z:rY
        adc #<(-12)
        sta z:rP
        lda z:rY+1
        adc #>(-12)
        sta z:rP+1
        txa
        sta (rP)
        ; DFEB LDA <<-$0A,X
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
        ; DFED ADDA <<1,U ; y + 오프셋
        clc
        ldy #1
        adc (rU),y
        ; DFEF STA <<-$0A,Y
        tax
        clc
        lda z:rY
        adc #<(-10)
        sta z:rP
        lda z:rY+1
        adc #>(-10)
        sta z:rP+1
        txa
        sta (rP)
        ; DFF1 LDU burst_dir_ptr ; 이 탄의 방향
        ldx a:burst_dir_ptr+1
        stx z:rU
        ldx a:burst_dir_ptr
        stx z:rU+1
        ; DFF4 LDB <$19,X
        tax
        ldy #25
        lda (rX),y
        sta z:rB
        sax
        ; DFF7 LDB B,U
        ldy z:rB
        tax
        lda (rU),y
        sta z:rB
        sax
        ; DFF9 STA <saved_a
        sta z:saved_a
        ; DFFB LDA #$0B
        lda #$0B
        ; DFFD STA IO_BANKSWITCH
        jsr setbank
        ; E000 LDA <saved_a ; 다시 뱅크 B (BE31 이 뱅크 A를 골랐다)
        lda z:saved_a
        ; E002 LDU #speeds_2_5px ; 빠른 속도, 방향당 4바이트
        ldx #<(speeds_2_5px)
        stx z:rU
        ldx #>(speeds_2_5px)
        stx z:rU+1
        ; E005 LSLB
        asl z:rB
        ; E006 LSLB
        asl z:rB
        ; E007 LEAU B,U
        lda z:rB
        clx
        tay
        bpl L660_
        dex
L660_:
        clc
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
        ; E009 LDD ,U
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; E00B STD <<-2,Y ; x 속도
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
        ; E00D LDD <<2,U
        ldy #3
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; E00F STD ,Y ; y 속도
        sta (rY)
        lda z:rB
        ldy #1
        sta (rY),y
        ; E011 INC <$19,X ; 다음 탄
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; E014 LDA <$19,X
        ldy #25
        lda (rX),y
        ; E017 CMPA burst_count ; 연발의 탄을 다 쏘았는가?
        cmp a:burst_count
        rol a
        eor #1
        ror a
        ; E01A BCS burst_next_shot ; 아니오: 2프레임 뒤에 다음 탄
        bcs burst_next_shot
loc_E01C:
        ; E01C INC <script_event ; 끝을 알린다
        inc z:script_event
        ; E01E JSR eshoot_sound_0c ; 발사음, 연발마다 한 번. 그다음 E021 이 연발 카운터를 초기화한다
        jsr far_s_eshoot_sound_0c
