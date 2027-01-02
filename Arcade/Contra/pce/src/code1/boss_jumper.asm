; CODE1: 아케이드 코드 b6:66C7 - b6:6CA6 를 옮긴 것(원본: src/main/boss_jumper.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; boss_edge_check 를 위해 네 부분의 y를 보관한다.
boss_save_y:
        ; b6:66C7 LDA <<-$0C,X ; 부분 1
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
        ; b6:66C9 STA <<4,X
        ldy #4
        sta (rX),y
        ; b6:66CB LDA <<$0C,X ; 부분 2
        ldy #12
        lda (rX),y
        ; b6:66CD STA <$1C,X
        ldy #28
        sta (rX),y
        ; b6:66D0 LDA <$24,X ; 부분 3
        ldy #36
        lda (rX),y
        ; b6:66D3 STA <$34,X
        ldy #52
        sta (rX),y
        ; b6:66D6 LDA <$3C,X ; 부분 4
        ldy #60
        lda (rX),y
        ; b6:66D9 STA <$4C,X
        ldy #76
        sta (rX),y
        ; b6:66DC RTS
        rts

; 상태별 변형 0과 2.
jumper_update:
        ; b6:670C LDA <<-$0F,X ; 상태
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
        ; b6:670E LSLA
        asl a
        ; b6:670F LDU #jumper_state_table
        ldx #<(jumper_state_table)
        stx z:rU
        ldx #>(jumper_state_table)
        stx z:rU+1
        ; b6:6712 JMP [A,U]
        tax
        jmp (T_b6_6712,x)

; boss_obj (X = $1D50)의 큰 적, $A3B0 이 매 프레임 호출한다. $BC1A 가 스테이지 6의 세 곳에서 만든다.
; 관찰: 변형 1(거리 $1A0, 눈밭) = 화면 위쪽의 둥근 비행 발사대: 양옆 문에서 제트팩을 멘 병사(보병 $16, $17)가 나오고, 바닥에서 빛나는 공을 떨어뜨린다.
; 변형 0(거리 $800)과 2($CA0), 금속 발판 위 = 빨간 헬멧을 쓴 거대한 장갑 병사, 점프하며 가시 달린 강철 공을 던진다. 변형 2는 한꺼번에 세 개를 던지기도 하고 공중에서도 던진다.
; 기록: -$0F 상태(0 준비, 1 걸어 들어옴, 2 싸움), -$0E 동작(동작 표의 인덱스, -1 파괴됨, -2 폭발 중), -$0D 동작의 단계,
; +$1A 다음 던지기까지의 프레임, +$2F 남은 내구력, +$39 변형, +$4E 걸어 다니는 중심 y, +$4F 시간(256 프레임 단위), +$54-+$57 피격 상자
; (b0:7805 가 읽음: y 오프셋, y 크기, x 오프셋, x 크기). 그림은 2 x 2 부분이다: 부분 k는 X+$18*k. 부분의 +4 = 한 프레임 전의 y, +2 = 화면 가장자리를 지난 횟수.
boss_update:
        ; b6:6684 LDX #boss_mid
        ldx #<(boss_mid)
        stx z:rX
        ldx #>(boss_mid)
        stx z:rX+1
        ; b6:6687 LDA <<-$10,X ; 보스 없음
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
        ; b6:6689 BEQ b6_loc_66C0
        bne *+5
        jmp b6_loc_66C0
        ; b6:668B JSR boss_flash ; 색, 거의 파괴되면 번쩍임
        jsr far_s_boss_flash
        ; b6:668E BSR boss_save_y ; 위치를 기억
        jsr boss_save_y
        ; b6:6690 LDA <$39,X ; 변형
        ldy #57
        lda (rX),y
        ; b6:6693 LSLA
        asl a
        ; b6:6694 LDU #boss_variant_table
        ldx #<(boss_variant_table)
        stx z:rU
        ldx #>(boss_variant_table)
        stx z:rU+1
        ; b6:6697 JSR [A,U]
        tax
        jsr JT_b6_6697
        ; b6:6699 BSR boss_edge_check ; 화면 가장자리를 지난 부분들
        jsr far_s_boss_edge_check
        ; b6:669B LDX #boss_mid
        ldx #<(boss_mid)
        stx z:rX
        ldx #>(boss_mid)
        stx z:rX+1
        ; b6:669E LDA <<2,X ; 가장자리를 두 번 지남 = 반대쪽으로 나갔음
        ldy #2
        lda (rX),y
        ; b6:66A0 CMPA #$02
        cmp #$02
        ; b6:66A2 BCS b6_loc_66C0
        bcc b6_loc_66C0
        ; b6:66A4 LDA <<-$0C,X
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
        ; b6:66A6 CMPA #$08 ; 아직 오른쪽 가장자리에 너무 가까움
        cmp #$08
        ; b6:66A8 BCS b6_loc_66C0
        bcc b6_loc_66C0

; 보스를 없앤다.
boss_remove:
        ; b6:66AA CLRB
        stz z:rB
        ; b6:66AB STB <<-$0F,X ; 상태와 동작 0
        tax
        clc
        lda z:rX
        adc #<(-15)
        sta z:rP
        lda z:rX+1
        adc #>(-15)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; b6:66AD STB <<-$0E,X
        tax
        clc
        lda z:rX
        adc #<(-14)
        sta z:rP
        lda z:rX+1
        adc #>(-14)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; b6:66AF STB <<2,X ; 부분들의 가장자리 카운터
        lda z:rB
        ldy #2
        sta (rX),y
        ; b6:66B1 STB <$1A,X
        lda z:rB
        ldy #26
        sta (rX),y
        ; b6:66B4 STB <$32,X
        lda z:rB
        ldy #50
        sta (rX),y
        ; b6:66B7 STB <$4A,X
        lda z:rB
        ldy #74
        sta (rX),y
        ; b6:66BA STB <$62,X
        lda z:rB
        ldy #98
        sta (rX),y
        ; b6:66BD JMP boss_set_status ; 부분들의 상태 = 0 (B)
        jmp far_s_boss_set_status
b6_loc_66C0:
        ; b6:66C0 RTS
        rts

; 동작 -2, 두 변형 모두: 폭발, 그다음 보스를 없앤다.
boss_explode:
        ; b6:6C98 JSR boss_place_parts ; 화면과 함께 움직임
        jsr far_s_boss_place_parts
        ; b6:6C9B BSR boss_center_part2
        jsr far_s_boss_center_part2
        ; b6:6C9D JSR anim4_update ; 그림
        jsr far_s_anim4_update
        ; b6:6CA0 DEC <<5,X
        ldy #5
        lda (rX),y
        dec a
        sta (rX),y
        ; b6:6CA2 LBEQ boss_remove ; 시간이 다 됨
        beq boss_remove
        ; b6:6CA6 RTS
        rts
