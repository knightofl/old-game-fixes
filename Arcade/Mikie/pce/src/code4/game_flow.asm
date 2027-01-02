; CODE4: 아케이드 코드 6750 - 6A13 를 옮긴 것(원본: src/main/game_flow.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- turn_set_flip: 2P 차례이고 테이블형이면 화면을 뒤집는다
turn_set_flip:
        ; 6750 TST <task_busy ; 화면이 다 지워진 뒤에
        ldx a:task_busy
        ; 6752 BNE loc_6772 ; 아직 지우는 중
        bne loc_6772
        ; 6754 LDA #$01 ; 기본값: 뒤집지 않음
        lda #$01
        ; 6756 LDB <cur_player ; 2P 차례이고
        ldx a:cur_player
        stx z:rB
        ; 6758 ANDB <cocktail_mode ; 변수 cocktail_mode가 1일 때만(= 테이블형, $614E 설명 참고)
        tax
        lda z:rB
        and a:cocktail_mode
        sta z:rB
        sax
        ; 675A BEQ loc_675F ; 1P이거나 업라이트면 그대로
        beq loc_675F
        ; 675C CLRA  ; 뒤집는다
        cla
        ; 675D CLR <wait_timer
        stz a:wait_timer
loc_675F:
        ; 675F LDB IO_DSW3 ; DSW3 비트 0 = 화면 뒤집기
        ldx a:io_dsw3
        stx z:rB
        ; 6762 ANDB #$01
        tax
        lda z:rB
        and #$01
        sta z:rB
        sax
        ; 6764 BNE loc_6768 ; OFF면 그대로
        bne loc_6768
        ; 6766 EORA #$01 ; ON이면 반대로
        eor #$01
loc_6768:
        ; 6768 STA IO_FLIP ; 화면 방향 확정
        ; 676B LDA #$FC ; $2300에 늘 쓰는 값
        lda #$FC
        ; 676D STA IO_2300
        ; 6770 INC <sub_state
        inc a:sub_state
loc_6772:
        ; 6772 RTS
        rts

; ---- caught_anim: 잡힌 동작을 128프레임 보여주고 방 안의 표시를 비운다
caught_anim:
        ; 69A9 LDD #$0004 ; B = 물건 획득 표시 4워드
        ldx #$04
        stx z:rB
        lda #$00
        ; 69AC LDU #$0000
        stz z:rU
        stz z:rU+1
        ; 69AF STU letter_vram ; 글자 쓰기 위치
        ldx z:rU
        stx a:letter_vram+1
        ldx z:rU+1
        stx a:letter_vram
        ; 69B2 STU letter_x
        ldx z:rU
        stx a:letter_x+1
        ldx z:rU+1
        stx a:letter_x
        ; 69B5 STA letter_started ; 글자 쓰기를 처음부터
        sta a:letter_started
        ; 69B8 STU pickup_match ; 물건 계수
        ldx z:rU
        stx a:pickup_match+1
        ldx z:rU+1
        stx a:pickup_match
        ; 69BB STA clear_bonus_tick ; 모으기 보너스 계수
        sta a:clear_bonus_tick
        ; 69BE STU clear_snd_done
        ldx z:rU
        stx a:clear_snd_done+1
        ldx z:rU+1
        stx a:clear_snd_done
        ; 69C1 STA heart_fly
        sta a:heart_fly
        ; 69C4 STA items_placed ; 물건을 다시 놓게 한다
        sta a:items_placed
        ; 69C7 STA hall_items_placed ; 복도 물건도 다시 놓게 한다
        sta a:hall_items_placed
        ; 69CA STA exit_open ; 아직 나갈 수 없다
        sta a:exit_open
        ; 69CD LDX #item_taken
        ldx #<(item_taken)
        stx z:rX
        ldx #>(item_taken)
        stx z:rX+1
loc_69D0:
        ; 69D0 STU ,X++ ; 모은 물건을 모두 잃는다
        lda z:rU+1
        sta (rX)
        lda z:rU
        ldy #1
        sta (rX),y
        inc z:rX
        bne L86_
        inc z:rX+1
L86_:
        inc z:rX
        bne L87_
        inc z:rX+1
L87_:
        ; 69D2 DECB
        dec z:rB
        ; 69D3 BNE loc_69D0
        bne loc_69D0
        ; 69D5 LDB <round_level ; 시간에 따라 오른 난이도를 되돌린다
        ldx a:round_level
        stx z:rB
        ; 69D7 STB <chase_level ; 방에 들어올 때의 값으로
        ldx z:rB
        stx a:chase_level
        ; 69D9 DEC <wait_timer ; 잡힌 지 32프레임째에
        dec a:wait_timer
        ; 69DB BNE loc_69E0
        bne loc_69E0
        ; 69DD JSR snd_miss ; 사운드 $14
        jsr snd_miss
loc_69E0:
        ; 69E0 LDX #obj0_ix ; 주인공
        ldx #<(obj0_ix)
        stx z:rX
        ldx #>(obj0_ix)
        stx z:rX+1
        ; 69E3 LDD #obj0_on ; 상대 객체 포인터를 주인공 자신으로 (잡힘 동작이 이 객체의 X를 기준으로 삼는다)
        ldx #<(obj0_on)
        stx z:rB
        lda #>(obj0_on)
        ; 69E6 STD <<6,X ; 객체 +$16
        ldy #6
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; 69E8 LDA obj1_dir ; 잡은 상대가 보던 방향
        lda a:obj1_dir
        ; 69EB STA caught_side ; 쓰러지는 쪽을 정한다
        sta a:caught_side
        ; 69EE JSR player_caught_anim ; 잡힌 동작 한 프레임
        jsr player_caught_anim
        ; 69F1 LDU #sub0_ix ; 작은 객체 0을
        ldx #<(sub0_ix)
        stx z:rU
        ldx #>(sub0_ix)
        stx z:rU+1
        ; 69F4 LDX #obj1_ix
        ldx #<(obj1_ix)
        stx z:rX
        ldx #>(obj1_ix)
        stx z:rX+1
        ; 69F7 JSR show_teacher_mark ; obj1 머리 위에서 깜박이는 표시로 쓴다
        jsr show_teacher_mark
        ; 69FA LDA fall_timer ; 동작이 진행된 프레임 수
        lda a:fall_timer
        ; 69FD CMPA #$80 ; 128프레임
        cmp #$80
        ; 69FF BNE loc_6A13 ; 아직 동작 중
        bne loc_6A13
        ; 6A01 LDA <stage ; 방 2에서
        lda a:stage
        ; 6A03 CMPA #$02
        cmp #$02
        ; 6A05 BNE loc_6A0F
        bne loc_6A0F
        ; 6A07 LDA <visits_stage2 ; 아직 물건을 모으던 방문이면
        lda a:visits_stage2
        ; 6A09 CMPA #$02
        cmp #$02
        ; 6A0B BCC loc_6A0F ; 두 번째 방문부터는 유지
        bcs loc_6A0F
        ; 6A0D CLR <obj11_joined ; obj11을 함께 배치하지 않는다
        stz a:obj11_joined
loc_6A0F:
        ; 6A0F INC <sub_state
        inc a:sub_state
        ; 6A11 CLR <player_caught ; 잡힘 표시 해제
        stz a:player_caught
loc_6A13:
        ; 6A13 RTS
        rts
