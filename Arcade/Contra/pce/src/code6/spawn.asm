; CODE6: 아케이드 코드 BA2D - BDA1 를 옮긴 것(원본: src/main/spawn.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 출력: B = 보병 종류, 유형 0 지점은 $21 (3발), 나머지는 $20 (뛰어내림)
spawn_type0_pick:
        ; BA2D LDB #$20
        ldx #$20
        stx z:rB
        ; BA2F LDA <<4,X
        ldy #4
        lda (rX),y
        ; BA31 BNE loc_BA35
        bne loc_BA35
        ; BA33 LDB #$21
        ldx #$21
        stx z:rB
loc_BA35:
        ; BA35 RTS
        rts

; 출력: B = 다음 종류, 0-7 차례로. 종류 5는 핵이 있는 방마다 한 번만(C972 가 플래그를 지움), 그 뒤에는 대신 6
spawn_corridor_pick:
        ; BA64 INC spawn_points ; 카운터는 첫 출현 지점의 바이트 0에 있다
        inc a:spawn_points
        ; BA67 LDB spawn_points
        ldx a:spawn_points
        stx z:rB
        ; BA6A ANDB #$07
        lda z:rB
        and #$07
        sta z:rB
        ; BA6C CMPB #$05 ; 특별한 보병
        ldx z:rB
        cpx #$05
        ; BA6E BNE loc_BA7A
        bne loc_BA7A
        ; BA70 LDA corridor_type5_done ; 이미 내보냈나?
        lda a:corridor_type5_done
        ; BA73 BNE loc_BA79
        bne loc_BA79
        ; BA75 INC corridor_type5_done ; 지금 내보냄
        inc a:corridor_type5_done
        ; BA78 RTS
        rts
loc_BA79:
        ; BA79 INCB  ; 5 대신 6
        inc z:rB
loc_BA7A:
        ; BA7A RTS
        rts

; 출현 지점 X의 다음 간격, 쪽과 랭크별
spawn_h_set_timer:
        ; BB1C LDB <tmp59
        ldx z:tmp59
        stx z:rB
        ; BB1E BNE loc_BB2B ; 오른쪽
        bne loc_BB2B
        ; BB20 LDU #spawn_h_interval_left
        ldx #<(spawn_h_interval_left)
        stx z:rU
        ldx #>(spawn_h_interval_left)
        stx z:rU+1
loc_BB23:
        ; BB23 LDA <rank ; 랭크 / 2
        lda z:rank
        ; BB25 LSRA
        lsr a
        ; BB26 LDA A,U
        tay
        lda (rU),y
        ; BB28 STA <<5,X ; 4 프레임 단위
        ldy #5
        sta (rX),y
        ; BB2A RTS
        rts
loc_BB2B:
        ; BB2B LDU #spawn_h_interval_right
        ldx #<(spawn_h_interval_right)
        stx z:rU
        ldx #>(spawn_h_interval_right)
        stx z:rU+1
        ; BB2E LDB <fight_lock ; 마지막 싸움 동안:
        ldx z:fight_lock
        stx z:rB
        ; BB30 BEQ loc_BB23
        beq loc_BB23
        ; BB32 LDA #$60 ; 일정하게 384 프레임
        lda #$60
        ; BB34 STA <<5,X
        ldy #5
        sta (rX),y
        ; BB36 RTS
        rts

; 출력: B = 종류. 오른쪽과 첫째 변형은 항상 0; 아니면 1, 2, 0, 0 차례로
spawn_h_pick:
        ; BB47 LDA <tmp59
        lda z:tmp59
        ; BB49 BNE loc_BB5B ; 오른쪽
        bne loc_BB5B
        ; BB4B LDA <stage_variant ; 첫째 변형
        lda z:stage_variant
        ; BB4D BEQ loc_BB5B
        beq loc_BB5B
        ; BB4F INC spawn_type_count
        inc a:spawn_type_count
        ; BB52 LDB spawn_type_count
        ldx a:spawn_type_count
        stx z:rB
        ; BB55 ANDB #$03 ; 카운트 0-3
        lda z:rB
        and #$03
        sta z:rB
        ; BB57 CMPB #$03
        ldx z:rB
        cpx #$03
        ; BB59 BNE loc_BB5D ; 3은 0으로 친다
        bne loc_BB5D
loc_BB5B:
        ; BB5B LDB #$00
        stz z:rB
loc_BB5D:
        ; BB5D RTS
        rts

; 출현 지점 X의 다음 간격; 4프레임 단위
spawn_v_set_timer:
        ; BD6D LDB <fight_lock
        ldx z:fight_lock
        stx z:rB
        ; BD6F BNE loc_BD7C ; 마지막 싸움 동안은 다른 간격
        bne loc_BD7C
loc_BD71:
        ; BD71 LDU #spawn_v_intervals
        ldx #<(spawn_v_intervals)
        stx z:rU
        ldx #>(spawn_v_intervals)
        stx z:rU+1
        ; BD74 LDA <rank ; 랭크 / 2
        lda z:rank
        ; BD76 LSRA
        lsr a
        ; BD77 LDA A,U
        tay
        lda (rU),y
        ; BD79 STA <<5,X
        ldy #5
        sta (rX),y
        ; BD7B RTS
        rts
loc_BD7C:
        ; BD7C LDB <<-$0C,X ; 오른쪽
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
        sta z:rB
        ; BD7E BMI loc_BD8B
        bmi loc_BD8B
        ; BD80 LDB p1_shot1_pos_h ; 플레이어 1 첫 탄의 x, b0 을 난수 비트로
        ldx a:p1_shot1_pos_h
        stx z:rB
        ; BD83 LSRB
        lsr z:rB
        ; BD84 BCC loc_BD71
        bcc loc_BD71
        ; BD86 LDA #$10 ; 64프레임
        lda #$10
        ; BD88 STA <<5,X
        ldy #5
        sta (rX),y
        ; BD8A RTS
        rts
loc_BD8B:
        ; BD8B LDB <frame_count ; 오른쪽: 항상 이쪽으로 간다. spawn_point_ready 가 이 비트들이 0인 프레임만 통과시킨다
        ldx a:frame_count
        stx z:rB
        ; BD8D ANDB #$03
        lda z:rB
        and #$03
        sta z:rB
        ; BD8F BNE loc_BD71
        bne loc_BD71
        ; BD91 LDA #$18 ; 96프레임
        lda #$18
        ; BD93 STA <<5,X
        ldy #5
        sta (rX),y
        ; BD95 RTS
        rts

; 쓰이지 않는 결과: B = 플레이어 1의 x. foe_new 가 종류로 받지만 호출한 쪽이 나중에 종류를 지운다
spawn_v_get_x:
        ; BD9E LDB p1_pos_h
        ldx a:p1_pos_h
        stx z:rB
        ; BDA1 RTS
        rts
