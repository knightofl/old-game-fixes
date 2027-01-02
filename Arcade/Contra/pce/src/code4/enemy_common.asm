; CODE4: 아케이드 코드 D2C8 - D45F 를 옮긴 것(원본: src/main/enemy_common.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 슬롯 하나에만 같은 일을 한다. 입력: X = 슬롯, U = 애니메이션 자체.
enemy_anim_start_one:
        ; D2C8 STA <saved_a
        sta z:saved_a
        ; D2CA LDA #$0B
        lda #$0B
        ; D2CC STA IO_BANKSWITCH
        jsr setbank
        ; D2CF LDA <saved_a
        lda z:saved_a
        ; D2D1 LEAY ,U ; 포인터 목록 없음
        ldx z:rU
        stx z:rY
        ldx z:rU+1
        stx z:rY+1
        ; D2D3 LDB #$01 ; 한 부분
        ldx #$01
        stx z:rB
        ; D2D5 STX <tmpa8
        ldx z:rX
        stx z:tmpa8+1
        ldx z:rX+1
        stx z:tmpa8
        ; D2D7 STB <tmpa2
        ldx z:rB
        stx z:tmpa2
        ; D2D9 BRA loc_D2A3
        jmp far_s_loc_D2A3

; 슬롯 X에만 하는 enemy_anim_step.
enemy_anim_step_one:
        ; D2DB STA <saved_a
        sta z:saved_a
        ; D2DD LDA #$0B
        lda #$0B
        ; D2DF STA IO_BANKSWITCH
        jsr setbank
        ; D2E2 LDA <saved_a
        lda z:saved_a
        ; D2E4 LDB #$01
        ldx #$01
        stx z:rB
        ; D2E6 BRA loc_D2F3
        jmp far_s_loc_D2F3

; 보스가 죽음: 모든 적을 죽게 하고 다른 물체를 제거한다.
kill_everything:
        ; D444 INC kill_all_enemies ; enemy_damage_y 참조
        inc a:kill_all_enemies
        ; D447 CLR group1_part0 ; 기록 6개의 상태, X=$1930 ~ $19A8
        stz a:group1_part0
        ; D44A CLR group1_part1
        stz a:group1_part1
        ; D44D CLR group1_part2
        stz a:group1_part2
        ; D450 CLR group2_part0
        stz a:group2_part0
        ; D453 CLR group2_part1
        stz a:group2_part1
        ; D456 CLR group2_part2
        stz a:group2_part2
        ; D459 JSR foes_kill_all ; $1660 의 기록 10 개를 상태 -1로 만든다
        jsr foes_kill_all
        ; D45C JSR cshots_blow_up
        jsr cshots_blow_up
        ; D45F JMP shots_clear ; 플레이어의 탄
        jmp far_s_shots_clear
