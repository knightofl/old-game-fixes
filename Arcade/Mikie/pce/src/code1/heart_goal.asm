; CODE1: 아케이드 코드 8CAF - 9056 를 옮긴 것(원본: src/main/heart_goal.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- hearts_update: 하트 획득 처리, 모두 모았는지 검사, 출구 열기
; 매 프레임 $C0D8에서 부른다. 새로 얻은 하트를 화면에서 지우고, 다 모았으면 보너스와 출구 점멸로 넘어간다.
hearts_update:
        ; 8CAF LDA <stage ; 복도인 방 1과 3에는
        lda a:stage
        ; 8CB1 CMPA #$01
        cmp #$01
        ; 8CB3 BEQ loc_8CB9 ; 방 1
        beq loc_8CB9
        ; 8CB5 CMPA #$03 ; 모아야 할 하트가 없다
        cmp #$03
        ; 8CB7 BNE loc_8CC8
        bne loc_8CC8
loc_8CB9:
        ; 8CB9 LDD #$0000 ; 획득 표시 8개를 계속 비워 둔다
        stz z:rB
        lda #$00
        ; 8CBC STD item_taken ; 1-2번째
        sta a:item_taken
        ldx z:rB
        stx a:item_taken+1
        ; 8CBF STD item_taken_2 ; 3-4번째
        sta a:item_taken_2
        ldx z:rB
        stx a:item_taken_2+1
        ; 8CC2 STD item_taken_4 ; 5-6번째
        sta a:item_taken_4
        ldx z:rB
        stx a:item_taken_4+1
        ; 8CC5 STD item_taken_6 ; 7-8번째
        sta a:item_taken_6
        ldx z:rB
        stx a:item_taken_6+1
loc_8CC8:
        ; 8CC8 LDB <visits_room0 ; 방 0의 방문 횟수
        ldx a:visits_room0
        stx z:rB
        ; 8CCA LDA <stage
        lda a:stage
        ; 8CCC BEQ loc_8CE5 ; 방 0이면 이 횟수로 판단
        beq loc_8CE5
        ; 8CCE LDB <visits_stage4 ; 방 4의 방문 횟수
        ldx a:visits_stage4
        stx z:rB
        ; 8CD0 CMPA #$04
        cmp #$04
        ; 8CD2 BEQ loc_8CE5 ; 방 4
        beq loc_8CE5
        ; 8CD4 LDB <visits_room5 ; 방 5의 방문 횟수
        ldx a:visits_room5
        stx z:rB
        ; 8CD6 CMPA #$05
        cmp #$05
        ; 8CD8 BEQ loc_8CE5 ; 방 5
        beq loc_8CE5
        ; 8CDA LDB <visits_stage2 ; 방 2의 방문 횟수
        ldx a:visits_stage2
        stx z:rB
        ; 8CDC CMPA #$02
        cmp #$02
        ; 8CDE BEQ loc_8CE5 ; 방 2
        beq loc_8CE5
        ; 8CE0 CMPA #$06 ; 방 6은 방문 횟수와 상관없이 하트가 있다
        cmp #$06
        ; 8CE2 BEQ loc_8CEB ; 방 6
        beq loc_8CEB
        ; 8CE4 RTS  ; 복도는 여기서 끝
        rts
loc_8CE5:
        ; 8CE5 CMPB #$01 ; 첫 방문인가
        ldx z:rB
        cpx #$01
        ; 8CE7 LBNE loc_8E4D ; 아니면 출구 처리로
        beq *+5
        jmp loc_8E4D
loc_8CEB:
        ; 8CEB LDX #heart_state ; 하트별 상태 배열
        ldx #<(heart_state)
        stx z:rX
        ldx #>(heart_state)
        stx z:rX+1
        ; 8CEE LDA <stage ; 방 5는 하트 수가 다르다
        lda a:stage
        ; 8CF0 CMPA #$05
        cmp #$05
        ; 8CF2 BNE loc_8D02
        bne loc_8D02
        ; 8CF4 LDA #$07 ; 두 번째 바퀴부터: 6개 검사
        lda #$07
        ; 8CF6 STA <tmp_51
        sta a:tmp_51
        ; 8CF8 LDA <loops_done ; 지금까지 지난 라운드 수
        lda a:loops_done
        ; 8CFA BNE loc_8D06 ; 두 번째 바퀴부터
        bne loc_8D06
        ; 8CFC LDA #$08 ; 첫 바퀴: 7개 검사
        lda #$08
        ; 8CFE STA <tmp_51
        sta a:tmp_51
        ; 8D00 BRA loc_8D06
        bra loc_8D06
loc_8D02:
        ; 8D02 LDA #$09 ; 나머지 방: 8칸 검사
        lda #$09
        ; 8D04 STA <tmp_51
        sta a:tmp_51
loc_8D06:
        ; 8D06 DEC <tmp_51 ; 다 보았는데 새로 얻은 것이 없으면
        dec a:tmp_51
        ; 8D08 BEQ loc_8D1F ; 새로 얻은 하트가 없다
        beq loc_8D1F
        ; 8D0A LDA ,X+ ; 이 하트의 상태
        lda (rX)
        inc z:rX
        bne L299_
        inc z:rX+1
L299_:
        ; 8D0C CMPA #$01 ; 방금 얻은 하트를 찾는다
        cmp #$01
        ; 8D0E BNE loc_8D06
        bne loc_8D06
        ; 8D10 INC <<-1,X ; 상태 2 = 처리 끝
        tax
        clc
        lda z:rX
        adc #<(-1)
        sta z:rP
        lda z:rX+1
        adc #>(-1)
        sta z:rP+1
        txa
        lda (rP)
        inc a
        sta (rP)
        ; 8D12 LDA <tmp_51 ; 배열 뒤에서부터 센 번호
        lda a:tmp_51
        ; 8D14 LDY #room0_floor_tiles ; 방 0에서 하트를 지우고 놓을 타일
        ldx #<(room0_floor_tiles)
        stx z:rY
        ldx #>(room0_floor_tiles)
        stx z:rY+1
        ; 8D18 LDB A,Y
        tay
        lda (rY),y
        sta z:rB
        ; 8D1A STB <tmp_50 ; 타일 번호 보관
        ldx z:rB
        stx a:tmp_50
        ; 8D1C LBRA heart_erase ; 하트를 화면에서 지운다
        jmp heart_erase
loc_8D1F:
        ; 8D1F LDU #heart_state ; 모두 모았는지 센다
        ldx #<(heart_state)
        stx z:rU
        ldx #>(heart_state)
        stx z:rU+1
        ; 8D22 CLR <tmp_54 ; 센 개수 (+1부터 시작)
        stz a:tmp_54
        ; 8D24 LDA <loops_done ; 첫 바퀴만 하트 수가 적은 방이 있다
        lda a:loops_done
        ; 8D26 BNE loc_8D3C
        bne loc_8D3C
        ; 8D28 LDA <stage ; 방 0
        lda a:stage
        ; 8D2A BNE loc_8D32
        bne loc_8D32
        ; 8D2C LDA #$06 ; 첫 바퀴의 방 0: 5개 (목표 = 개수 + 1)
        lda #$06
        ; 8D2E STA <want_dir_h ; $2956에 목표값을 둔다
        sta a:want_dir_h
        ; 8D30 BRA loc_8D40
        bra loc_8D40
loc_8D32:
        ; 8D32 CMPA #$04 ; 방 4
        cmp #$04
        ; 8D34 BNE loc_8D3C
        bne loc_8D3C
        ; 8D36 LDA #$07 ; 첫 바퀴의 방 4: 6개
        lda #$07
        ; 8D38 STA <want_dir_h ; $2956에 목표값을 둔다
        sta a:want_dir_h
        ; 8D3A BRA loc_8D40
        bra loc_8D40
loc_8D3C:
        ; 8D3C LDA #$09 ; 그 밖에는 8개
        lda #$09
        ; 8D3E STA <want_dir_h ; $2956에 목표값을 둔다
        sta a:want_dir_h
loc_8D40:
        ; 8D40 STA heart_goal ; 남은 개수 비교($9710)에 쓰는 목표값
        sta a:heart_goal
        ; 8D43 LDA #$09 ; 배열은 8칸
        lda #$09
        ; 8D45 STA <tmp_55 ; 배열을 훑을 남은 칸
        sta a:tmp_55
loc_8D47:
        ; 8D47 INC <tmp_54 ; 얻은 하트 하나를 센다
        inc a:tmp_54
        ; 8D49 LDA <tmp_54
        lda a:tmp_54
        ; 8D4B STA rank_row ; 지금까지 센 값 ($9710이 하나 남았는지 볼 때 쓴다)
        sta a:rank_row
loc_8D4E:
        ; 8D4E LDA <tmp_54 ; 목표에 이르렀나
        lda a:tmp_54
        ; 8D50 CMPA <want_dir_h
        cmp a:want_dir_h
        ; 8D52 LBEQ hearts_complete ; 다 모았다: 완성 연출로
        beq hearts_complete
        ; 8D56 DEC <tmp_55 ; 배열 끝
        dec a:tmp_55
        ; 8D58 BEQ loc_8D60 ; 아직 다 모으지 못했다
        beq loc_8D60
        ; 8D5A LDA ,U+ ; 0이 아니면 얻은 하트
        lda (rU)
        inc z:rU
        bne L300_
        inc z:rU+1
L300_:
        tax
        ; 8D5C BNE loc_8D47
        bne loc_8D47
        ; 8D5E BRA loc_8D4E ; 안 얻은 하트는 세지 않고 다음으로
        bra loc_8D4E
loc_8D60:
        ; 8D60 RTS
        rts
loc_8E4D:
        ; 8E4D LDB <visits_room0 ; 첫 방문이 아닐 때: 다시 방문 횟수를 고른다
        ldx a:visits_room0
        stx z:rB
        ; 8E4F LDA <stage
        lda a:stage
        ; 8E51 CMPA #$00
        cmp #$00
        ; 8E53 BEQ loc_8E68 ; 방 0
        beq loc_8E68
        ; 8E55 LDB <visits_stage4 ; 방 4의 방문 횟수
        ldx a:visits_stage4
        stx z:rB
        ; 8E57 CMPA #$04
        cmp #$04
        ; 8E59 BEQ loc_8E68 ; 방 4
        beq loc_8E68
        ; 8E5B LDB <visits_room5 ; 방 5의 방문 횟수
        ldx a:visits_room5
        stx z:rB
        ; 8E5D CMPA #$05
        cmp #$05
        ; 8E5F BEQ loc_8E68 ; 방 5
        beq loc_8E68
        ; 8E61 LDB <visits_stage2 ; 방 2의 방문 횟수
        ldx a:visits_stage2
        stx z:rB
        ; 8E63 CMPA #$02
        cmp #$02
        ; 8E65 BEQ loc_8E68 ; 방 2
        beq loc_8E68
        ; 8E67 RTS  ; 그 밖의 방은 할 일이 없다
        rts
loc_8E68:
        ; 8E68 CMPB #$00 ; 0번이면 완성 연출 쪽 (보통은 들어올 때 1 이상이 된다)
        ldx z:rB
        cpx #$00
        ; 8E6A BEQ hearts_complete
        beq hearts_complete
        ; 8E6C LDA #$01 ; 두 번째 방문부터는 출구가 처음부터 열려 있다
        lda #$01
        ; 8E6E STA exit_open ; 나갈 수 있음 표시
        sta a:exit_open
        ; 8E71 LBRA exit_sign_blink ; 출구 표지 점멸
        jmp exit_sign_blink

; 하트를 모두 모은 뒤의 연출. 모두 번쩍일 때 얻었으면 200점씩 25번(5000점)을 더한다.
hearts_complete:
        ; 8E74 LDA clear_snd_done ; 0일 때 0을 넣는 의미 없는 코드
        lda a:clear_snd_done
        ; 8E77 BNE loc_8E7C
        bne loc_8E7C
        ; 8E79 CLR clear_snd_done
        stz a:clear_snd_done
loc_8E7C:
        ; 8E7C LDB #$D0 ; 기본 색
        ldx #$D0
        stx z:rB
        ; 8E7E STB <tmp_52
        ldx z:rB
        stx a:tmp_52
        ; 8E80 LDA <frame_lo ; 8프레임마다 번갈아
        lda a:frame_lo
        ; 8E82 ANDA #$08
        and #$08
        ; 8E84 BNE loc_8E8A
        bne loc_8E8A
        ; 8E86 LDB #$DD ; 밝은 색
        ldx #$DD
        stx z:rB
        ; 8E88 STB <tmp_52
        ldx z:rB
        stx a:tmp_52
loc_8E8A:
        ; 8E8A LDA <loops_done ; 이 방의 하트 수를 정한다
        lda a:loops_done
        ; 8E8C BNE loc_8E9E ; 두 번째 바퀴부터는 모두 8개
        bne loc_8E9E
        ; 8E8E LDB #$05 ; 첫 바퀴의 방 0: 5개
        ldx #$05
        stx z:rB
        ; 8E90 STB <tmp_53
        ldx z:rB
        stx a:tmp_53
        ; 8E92 LDA <stage
        lda a:stage
        ; 8E94 BEQ loc_8EA2
        beq loc_8EA2
        ; 8E96 LDB #$06 ; 첫 바퀴의 방 4: 6개
        ldx #$06
        stx z:rB
        ; 8E98 STB <tmp_53
        ldx z:rB
        stx a:tmp_53
        ; 8E9A CMPA #$04
        cmp #$04
        ; 8E9C BEQ loc_8EA2
        beq loc_8EA2
loc_8E9E:
        ; 8E9E LDB #$08 ; 그 밖에는 8개
        ldx #$08
        stx z:rB
        ; 8EA0 STB <tmp_53
        ldx z:rB
        stx a:tmp_53
loc_8EA2:
        ; 8EA2 LDA bonus_hearts ; 번쩍일 때 얻은 하트 수
        lda a:bonus_hearts
        ; 8EA5 CMPA <tmp_53 ; 전부 번쩍일 때 얻었나
        cmp a:tmp_53
        ; 8EA7 BEQ loc_8ED4 ; 보너스를 준다
        beq loc_8ED4
        ; 8EA9 LDA #$01 ; 보너스 없음: 바로 출구를 연다
        lda #$01
        ; 8EAB STA exit_open ; 나갈 수 있음 표시
        sta a:exit_open
        ; 8EAE LDA clear_snd_done ; 완성 소리는 한 번만
        lda a:clear_snd_done
        ; 8EB1 BNE loc_8EB9
        bne loc_8EB9
        ; 8EB3 JSR snd_exit_open ; 완성 소리 (명령 $1B)
        jsr snd_exit_open
        ; 8EB6 INC clear_snd_done ; 소리를 냈다고 표시
        inc a:clear_snd_done
loc_8EB9:
        ; 8EB9 LDU #vram_letters8 ; 표시판의 글자 9칸
        ldx #<(vram_letters8)
        stx z:rU
        ldx #>(vram_letters8)
        stx z:rU+1
        ; 8EBC LDA #$09 ; 9칸
        lda #$09
        ; 8EBE STA <tmp_50
        sta a:tmp_50
loc_8EC0:
        ; 8EC0 LDB <tmp_52 ; 글자 색만 점멸시킨다
        ldx a:tmp_52
        stx z:rB
        ; 8EC2 STB >-$400,U ; 색 RAM
        ldx #$00
        ldy #$FC
        jsr vstB_U
        ; 8EC6 LEAU <$20,U ; 오른쪽 칸
        tay
        clc
        lda z:rU
        adc #32
        sta z:rU
        bcc L304_
        inc z:rU+1
L304_:
        tya
        ; 8EC9 DEC <tmp_50
        dec a:tmp_50
        ; 8ECB BNE loc_8EC0
        bne loc_8EC0
        ; 8ECD LDA #$01 ; 출구 표지 점멸 허용
        lda #$01
        ; 8ECF STA heart_bonus_done
        sta a:heart_bonus_done
        ; 8ED2 BRA loc_8F35
        jmp loc_8F35
loc_8ED4:
        ; 8ED4 LDA clear_bonus_tick ; 보너스를 다 더했나
        lda a:clear_bonus_tick
        ; 8ED7 CMPA #$1E
        cmp #$1E
        ; 8ED9 BEQ loc_8EFC ; 다 더했으면 점멸만
        beq loc_8EFC
        ; 8EDB LDA <frame_lo ; 4프레임마다 한 번
        lda a:frame_lo
        ; 8EDD ANDA #$03
        and #$03
        ; 8EDF BNE loc_8EFC ; 이번 프레임은 쉰다
        bne loc_8EFC
        ; 8EE1 INC clear_bonus_tick ; 더한 횟수
        inc a:clear_bonus_tick
        ; 8EE4 LDA clear_bonus_tick
        lda a:clear_bonus_tick
        ; 8EE7 CMPA #$19 ; 25번 = 5000점
        cmp #$19
        ; 8EE9 BNE loc_8EF3 ; 아직 25번이 안 되었다
        bne loc_8EF3
        ; 8EEB LDA #$1E ; $1E = 끝
        lda #$1E
        ; 8EED STA clear_bonus_tick
        sta a:clear_bonus_tick
        ; 8EF0 STA heart_bonus_done ; 이제 출구 표지를 점멸시킨다
        sta a:heart_bonus_done
loc_8EF3:
        ; 8EF3 LDD #$0401 ; 작업 4, 인자 1 = 200점 더하기
        ldx #$01
        stx z:rB
        lda #$04
        ; 8EF6 JSR post_task ; 점수를 더한다
        jsr far_s_post_task
        ; 8EF9 JSR snd_letter ; 점수 올라가는 소리
        jsr snd_letter
loc_8EFC:
        ; 8EFC LDU #scr_box_bottom ; 표시판 전체
        ldx #<(scr_box_bottom)
        stx z:rU
        ldx #>(scr_box_bottom)
        stx z:rU+1
        ; 8EFF LDA #$0B ; 가로 11칸
        lda #$0B
        ; 8F01 STA <tmp_50
        sta a:tmp_50
loc_8F03:
        ; 8F03 LDA #$03 ; 세로 3칸
        lda #$03
        ; 8F05 STA <tmp_51
        sta a:tmp_51
loc_8F07:
        ; 8F07 LDB <tmp_52 ; 테두리까지 함께 점멸
        ldx a:tmp_52
        stx z:rB
        ; 8F09 STB >-$400,U ; 색 RAM
        ldx #$00
        ldy #$FC
        jsr vstB_U
        ; 8F0D LEAU <<1,U ; 한 칸 위
        inc z:rU
        bne L305_
        inc z:rU+1
L305_:
        ; 8F0F DEC <tmp_51
        dec a:tmp_51
        ; 8F11 BNE loc_8F07
        bne loc_8F07
        ; 8F13 LEAU <$1D,U ; 다음 세로줄
        tay
        clc
        lda z:rU
        adc #29
        sta z:rU
        bcc L306_
        inc z:rU+1
L306_:
        tya
        ; 8F16 DEC <tmp_50
        dec a:tmp_50
        ; 8F18 BNE loc_8F03
        bne loc_8F03
        ; 8F1A LDU #vram_bonus_text ; 표시판 아래의 보너스 글자
        ldx #<(vram_bonus_text)
        stx z:rU
        ldx #>(vram_bonus_text)
        stx z:rU+1
        ; 8F1D LDX #bonus_text_tiles ; 8칸짜리 그림 타일
        ldx #<(bonus_text_tiles)
        stx z:rX
        ldx #>(bonus_text_tiles)
        stx z:rX+1
        ; 8F20 LDA #$08 ; 8칸
        lda #$08
        ; 8F22 STA <tmp_50
        sta a:tmp_50
loc_8F24:
        ; 8F24 LDB ,X+ ; 타일
        lda (rX)
        sta z:rB
        inc z:rX
        bne L307_
        inc z:rX+1
L307_:
        ; 8F26 STB ,U
        jsr vstB_U0
        ; 8F28 LDB <tmp_52 ; 같은 색으로 점멸
        ldx a:tmp_52
        stx z:rB
        ; 8F2A STB >-$400,U
        ldx #$00
        ldy #$FC
        jsr vstB_U
        ; 8F2E LEAU <$20,U ; 오른쪽 칸
        tay
        clc
        lda z:rU
        adc #32
        sta z:rU
        bcc L308_
        inc z:rU+1
L308_:
        tya
        ; 8F31 DEC <tmp_50
        dec a:tmp_50
        ; 8F33 BNE loc_8F24
        bne loc_8F24
loc_8F35:
        ; 8F35 LDA heart_bonus_done ; 연출이 끝나야 출구로
        lda a:heart_bonus_done
        ; 8F38 BNE exit_sign_blink ; 연출이 끝났다
        bne exit_sign_blink
        ; 8F3A RTS
        rts

; ---- exit_sign_blink: 나갈 수 있는 출구 위의 표지를 점멸시킨다
; 방 6에는 없다. 라운드(loops_done 아래 2비트)마다 정해진 한 방만 오른쪽 출구, 나머지는 왼쪽 출구다.
exit_sign_blink:
        ; 8F3B LDA #$01 ; 이제 방에서 나갈 수 있다
        lda #$01
        ; 8F3D STA exit_open
        sta a:exit_open
        ; 8F40 LDA <stage ; 방 6은 출구 표지가 없다
        lda a:stage
        ; 8F42 CMPA #$06
        cmp #$06
        ; 8F44 BEQ loc_8F68
        beq loc_8F68
        ; 8F46 LDB #$05 ; 라운드 0: 방 5가 오른쪽 출구
        ldx #$05
        stx z:rB
        ; 8F48 STB <tmp_50
        ldx z:rB
        stx a:tmp_50
        ; 8F4A LDA <loops_done ; 네 라운드가 한 바퀴
        lda a:loops_done
        ; 8F4C ANDA #$03
        and #$03
        ; 8F4E BEQ loc_8F69 ; 라운드 0
        beq loc_8F69
        ; 8F50 LDB #$05 ; 라운드 1: 방 5
        ldx #$05
        stx z:rB
        ; 8F52 STB <tmp_50
        ldx z:rB
        stx a:tmp_50
        ; 8F54 CMPA #$01 ; 라운드 1
        cmp #$01
        ; 8F56 BEQ loc_8F69
        beq loc_8F69
        ; 8F58 LDB #$04 ; 라운드 2: 방 4
        ldx #$04
        stx z:rB
        ; 8F5A STB <tmp_50
        ldx z:rB
        stx a:tmp_50
        ; 8F5C CMPA #$02 ; 라운드 2
        cmp #$02
        ; 8F5E BEQ loc_8F69
        beq loc_8F69
        ; 8F60 LDB #$00 ; 라운드 3: 방 0
        stz z:rB
        ; 8F62 STB <tmp_50
        ldx z:rB
        stx a:tmp_50
        ; 8F64 CMPA #$03 ; 라운드 3
        cmp #$03
        ; 8F66 BEQ loc_8F69
        beq loc_8F69
loc_8F68:
        ; 8F68 RTS
        rts
loc_8F69:
        ; 8F69 LDU #vram_exit_right ; 오른쪽 출구 위
        ldx #<(vram_exit_right)
        stx z:rU
        ldx #>(vram_exit_right)
        stx z:rU+1
        ; 8F6C LDX #exit_right_tiles ; 오른쪽 출구 표지 타일
        ldx #<(exit_right_tiles)
        stx z:rX
        ldx #>(exit_right_tiles)
        stx z:rX+1
        ; 8F6F LDA <stage ; 이 방이 오른쪽 출구 방인가
        lda a:stage
        ; 8F71 CMPA <tmp_50
        cmp a:tmp_50
        ; 8F73 BEQ loc_8F7B ; 오른쪽 출구를 그대로 쓴다
        beq loc_8F7B
        ; 8F75 LDU #vram_exit_left ; 왼쪽 출구 위
        ldx #<(vram_exit_left)
        stx z:rU
        ldx #>(vram_exit_left)
        stx z:rU+1
        ; 8F78 LDX #exit_left_tiles ; 왼쪽 출구 표지 타일
        ldx #<(exit_left_tiles)
        stx z:rX
        ldx #>(exit_left_tiles)
        stx z:rX+1
loc_8F7B:
        ; 8F7B LDA #$C0 ; 기본 색
        lda #$C0
        ; 8F7D STA <tmp_53
        sta a:tmp_53
        ; 8F7F LDA <frame_lo ; 8프레임마다 번갈아
        lda a:frame_lo
        ; 8F81 ANDA #$08
        and #$08
        ; 8F83 BEQ loc_8F89
        beq loc_8F89
        ; 8F85 LDA #$C4 ; 밝은 색
        lda #$C4
        ; 8F87 STA <tmp_53
        sta a:tmp_53
loc_8F89:
        ; 8F89 LDA #$03 ; 가로 3칸
        lda #$03
        ; 8F8B STA <tmp_50
        sta a:tmp_50
loc_8F8D:
        ; 8F8D LDA #$02 ; 세로 2칸
        lda #$02
        ; 8F8F STA <tmp_52
        sta a:tmp_52
loc_8F91:
        ; 8F91 LDA ,X+ ; 표지 타일
        lda (rX)
        inc z:rX
        bne L309_
        inc z:rX+1
L309_:
        ; 8F93 STA ,U
        jsr vstA_U0
        ; 8F95 LDA <tmp_53 ; 점멸 색
        lda a:tmp_53
        ; 8F97 STA >-$400,U ; 색 RAM
        ldx #$00
        ldy #$FC
        jsr vstA_U
        ; 8F9B LEAU <<1,U ; 한 칸 위
        inc z:rU
        bne L310_
        inc z:rU+1
L310_:
        ; 8F9D DEC <tmp_52
        dec a:tmp_52
        ; 8F9F BNE loc_8F91
        bne loc_8F91
        ; 8FA1 LEAU <$1E,U ; 다음 세로줄
        tay
        clc
        lda z:rU
        adc #30
        sta z:rU
        bcc L311_
        inc z:rU+1
L311_:
        tya
        ; 8FA4 DEC <tmp_50
        dec a:tmp_50
        ; 8FA6 BNE loc_8F8D
        bne loc_8F8D
        ; 8FA8 RTS
        rts

; 방금 얻은 하트를 배경에서 지운다. 방 4는 하트가 배경에 그려져 있지 않아 건너뛴다.
heart_erase:
        ; 8D61 LDA <stage ; 방 4는
        lda a:stage
        ; 8D63 CMPA #$04
        cmp #$04
        ; 8D65 BEQ letter_update ; 지울 배경이 없다
        beq letter_update
        ; 8D67 LDD heart_vram_ofs ; 하트의 화면 위치
        ldx a:heart_vram_ofs+1
        stx z:rB
        lda a:heart_vram_ofs
        ; 8D6A ADDD #$3C00 ; VRAM 시작 주소를 더한다
        tax
        clc
        lda z:rB
        adc #$00
        sta z:rB
        txa
        adc #$3C
        ; 8D6D TFR D,U
        ldx z:rB
        stx z:rU
        sta z:rU+1
        ; 8D6F LDA #$6A ; 기본은 빈 바닥 타일 $6A
        lda #$6A
        ; 8D71 LDB <stage
        ldx a:stage
        stx z:rB
        ; 8D73 BNE loc_8D77 ; 방 0만 자리마다 바닥 무늬가 다르다
        bne loc_8D77
        ; 8D75 LDA <tmp_50 ; 하트 번호에 맞는 타일
        lda a:tmp_50
loc_8D77:
        ; 8D77 STA ,U ; 하트 자리를 바닥으로 바꾼다
        jsr vstA_U0
        ; 8D79 LDA #$E0 ; 바닥 색 속성
        lda #$E0
        ; 8D7B STA >-$400,U ; 색도 함께
        ldx #$00
        ldy #$FC
        jsr vstA_U

; ---- letter_update: 하트가 표시판까지 날아오면 글자를 하나 쓴다
; 글자는 방마다 다르다(방 0 첫 바퀴 "OPEN!"). $A719에서도 뛰어온다.
letter_update:
        ; 8D7F LDA letter_req ; 하트가 표시판에 닿았나
        lda a:letter_req
        ; 8D82 BNE loc_8D85 ; 닿지 않았으면 여기서 끝
        bne loc_8D85
        ; 8D84 RTS
        rts
loc_8D85:
        ; 8D85 LDA letter_started ; 이미 쓰기 시작했으면 이어서 쓴다
        lda a:letter_started
        ; 8D88 LBNE loc_8E0A ; 이미 정해진 위치에 이어서 쓴다
        beq *+5
        jmp loc_8E0A
        ; 8D8C LDU #vram_letters5 ; 글자 5칸짜리의 시작 위치
        ldx #<(vram_letters5)
        stx z:rU
        ldx #>(vram_letters5)
        stx z:rU+1
        ; 8D8F STU letter_vram
        ldx z:rU
        stx a:letter_vram+1
        ldx z:rU+1
        stx a:letter_vram
        ; 8D92 LDA <loops_done ; 두 번째 바퀴부터는 모두 9칸짜리
        lda a:loops_done
        ; 8D94 BNE loc_8DA6
        bne loc_8DA6
        ; 8D96 LDA <stage ; 첫 바퀴의 방 0은 5칸
        lda a:stage
        ; 8D98 BEQ loc_8DAC
        beq loc_8DAC
        ; 8D9A CMPA #$04 ; 첫 바퀴의 방 4는
        cmp #$04
        ; 8D9C BNE loc_8DA6
        bne loc_8DA6
        ; 8D9E LDU #vram_letters6 ; 7칸짜리
        ldx #<(vram_letters6)
        stx z:rU
        ldx #>(vram_letters6)
        stx z:rU+1
        ; 8DA1 STU letter_vram
        ldx z:rU
        stx a:letter_vram+1
        ldx z:rU+1
        stx a:letter_vram
        ; 8DA4 BRA loc_8DAC
        bra loc_8DAC
loc_8DA6:
        ; 8DA6 LDU #vram_letters8 ; 그 밖에는 9칸짜리
        ldx #<(vram_letters8)
        stx z:rU
        ldx #>(vram_letters8)
        stx z:rU+1
        ; 8DA9 STU letter_vram
        ldx z:rU
        stx a:letter_vram+1
        ldx z:rU+1
        stx a:letter_vram
loc_8DAC:
        ; 8DAC INC letter_started ; 시작 위치를 정했다고 표시
        inc a:letter_started
        ; 8DAF LDA #$64 ; 첫 하트가 날아갈 X좌표
        lda #$64
        ; 8DB1 STA letter_x
        sta a:letter_x
        ; 8DB4 LDA <stage ; 방별 글자 데이터 고르기
        lda a:stage
        ; 8DB6 CMPA #$00
        cmp #$00
        ; 8DB8 BNE loc_8DC6
        bne loc_8DC6
        ; 8DBA LDX #letters0_first ; 방 0 첫 바퀴 "OPEN!"
        ldx #<(letters0_first)
        stx z:rX
        ldx #>(letters0_first)
        stx z:rX+1
        ; 8DBD LDB <loops_done
        ldx a:loops_done
        stx z:rB
        ; 8DBF BEQ loc_8DC4 ; 첫 바퀴면 그대로
        bne *+5
        jmp loc_8E07
        ; 8DC1 LDX #letters0_next ; 이후 "DOOR OPEN"
        ldx #<(letters0_next)
        stx z:rX
        ldx #>(letters0_next)
        stx z:rX+1
loc_8DC4:
        ; 8DC4 BRA loc_8E07
        jmp loc_8E07
loc_8DC6:
        ; 8DC6 CMPA #$04 ; 방 4
        cmp #$04
        ; 8DC8 BNE loc_8DD6
        bne loc_8DD6
        ; 8DCA LDX #letters4_first ; 첫 바퀴 "GET ON!"
        ldx #<(letters4_first)
        stx z:rX
        ldx #>(letters4_first)
        stx z:rX+1
        ; 8DCD LDB <loops_done
        ldx a:loops_done
        stx z:rB
        ; 8DCF BEQ loc_8DD4 ; 첫 바퀴면 그대로
        beq loc_8E07
        ; 8DD1 LDX #letters4_next ; 이후 "I DIG YOU"
        ldx #<(letters4_next)
        stx z:rX
        ldx #>(letters4_next)
        stx z:rX+1
loc_8DD4:
        ; 8DD4 BRA loc_8E07
        bra loc_8E07
loc_8DD6:
        ; 8DD6 CMPA #$05 ; 방 5
        cmp #$05
        ; 8DD8 BNE loc_8DE6
        bne loc_8DE6
        ; 8DDA LDX #letters5_first ; 첫 바퀴 "HOLD ON!!"
        ldx #<(letters5_first)
        stx z:rX
        ldx #>(letters5_first)
        stx z:rX+1
        ; 8DDD LDB <loops_done
        ldx a:loops_done
        stx z:rB
        ; 8DDF BEQ loc_8DE4 ; 첫 바퀴면 그대로
        beq loc_8E07
        ; 8DE1 LDX #letters5_next ; 이후 "LOOK OUT!"
        ldx #<(letters5_next)
        stx z:rX
        ldx #>(letters5_next)
        stx z:rX+1
loc_8DE4:
        ; 8DE4 BRA loc_8E07
        bra loc_8E07
loc_8DE6:
        ; 8DE6 CMPA #$02 ; 방 2
        cmp #$02
        ; 8DE8 BNE loc_8DF6
        bne loc_8DF6
        ; 8DEA LDX #letters2_first ; 첫 바퀴 "HURRY UP!"
        ldx #<(letters2_first)
        stx z:rX
        ldx #>(letters2_first)
        stx z:rX+1
        ; 8DED LDB <loops_done
        ldx a:loops_done
        stx z:rB
        ; 8DEF BEQ loc_8DF4 ; 첫 바퀴면 그대로
        beq loc_8E07
        ; 8DF1 LDX #letters2_next ; 이후 "RIGHT ON!"
        ldx #<(letters2_next)
        stx z:rX
        ldx #>(letters2_next)
        stx z:rX+1
loc_8DF4:
        ; 8DF4 BRA loc_8E07
        bra loc_8E07
loc_8DF6:
        ; 8DF6 CMPA #$06 ; 방 6
        cmp #$06
        ; 8DF8 BNE loc_8E06 ; 복도에는 표시판 글자가 없다
        bne loc_8E06
        ; 8DFA LDX #letters6_first ; 첫 바퀴 "LET'S GO!"
        ldx #<(letters6_first)
        stx z:rX
        ldx #>(letters6_first)
        stx z:rX+1
        ; 8DFD LDB <loops_done
        ldx a:loops_done
        stx z:rB
        ; 8DFF BEQ loc_8E04 ; 첫 바퀴면 그대로
        beq loc_8E07
        ; 8E01 LDX #letters6_next ; 이후 "MY DEAR!!"
        ldx #<(letters6_next)
        stx z:rX
        ldx #>(letters6_next)
        stx z:rX+1
loc_8E04:
        ; 8E04 BRA loc_8E07
        bra loc_8E07
loc_8E06:
        ; 8E06 RTS
        rts
loc_8E07:
        ; 8E07 STX letter_ptr ; 다음에 쓸 글자 위치
        ldx z:rX
        stx a:letter_ptr+1
        ldx z:rX+1
        stx a:letter_ptr
loc_8E0A:
        ; 8E0A LDA #$D0 ; 보통 글자 색
        lda #$D0
        ; 8E0C STA <tmp_51
        sta a:tmp_51
        ; 8E0E LDA pickup_match ; 번쩍이는 하트를 얻었나 ($9E54, $9F14)
        lda a:pickup_match
        ; 8E11 BEQ loc_8E17
        beq loc_8E17
        ; 8E13 LDA #$DD ; 그때는 색 $DD로 쓴다
        lda #$DD
        ; 8E15 STA <tmp_51
        sta a:tmp_51
loc_8E17:
        ; 8E17 JSR snd_letter ; 글자 소리 (명령 $1E)
        jsr snd_letter
        ; 8E1A LDA #$02 ; 한 번에 두 칸
        lda #$02
        ; 8E1C STA <tmp_50
        sta a:tmp_50
        ; 8E1E LDU letter_vram ; 쓸 자리
        ldx a:letter_vram+1
        stx z:rU
        ldx a:letter_vram
        stx z:rU+1
        ; 8E21 LDX letter_ptr ; 이번 하트의 글자 두 칸
        ldx a:letter_ptr+1
        stx z:rX
        ldx a:letter_ptr
        stx z:rX+1
loc_8E24:
        ; 8E24 LDA ,X+ ; 글자 타일
        lda (rX)
        inc z:rX
        bne L301_
        inc z:rX+1
L301_:
        ; 8E26 STA ,U ; VRAM에 글자
        jsr vstA_U0
        ; 8E28 LDA <tmp_51 ; 글자 색
        lda a:tmp_51
        ; 8E2A STA >-$400,U ; 색 RAM에 색
        ldx #$00
        ldy #$FC
        jsr vstA_U
        ; 8E2E LEAU <$20,U ; 오른쪽 칸
        tay
        clc
        lda z:rU
        adc #32
        sta z:rU
        bcc L302_
        inc z:rU+1
L302_:
        tya
        ; 8E31 DEC <tmp_50
        dec a:tmp_50
        ; 8E33 BNE loc_8E24
        bne loc_8E24
        ; 8E35 LEAU <-$20,U ; 다음에는 둘째 칸부터 덮어쓴다 (한 하트에 한 칸씩 늘어난다)
        tay
        sec
        lda z:rU
        sbc #32
        sta z:rU
        bcs L303_
        dec z:rU+1
L303_:
        tya
        ; 8E38 STU letter_vram ; 다음 하트의 자리
        ldx z:rU
        stx a:letter_vram+1
        ldx z:rU+1
        stx a:letter_vram
        ; 8E3B STX letter_ptr ; 다음 하트의 글자
        ldx z:rX
        stx a:letter_ptr+1
        ldx z:rX+1
        stx a:letter_ptr
        ; 8E3E LDA letter_x ; 다음 하트의 목표는
        lda a:letter_x
        ; 8E41 ADDA #$08 ; 8픽셀 오른쪽
        clc
        adc #$08
        ; 8E43 STA letter_x
        sta a:letter_x
        ; 8E46 CLR letter_req ; 요청 처리 끝
        stz a:letter_req
        ; 8E49 CLR pickup_match ; 번쩍이는 하트 표시도 지운다
        stz a:pickup_match
        ; 8E4C RTS
        rts

; ---- hall_arrow_blink: 복도(방 1, 3)에서 꺾인 네 칸을 차례로 밝힌다
; 8프레임마다 밝은 칸이 하나씩 옮겨 간다. 갈 방향을 알리는 표시로 보인다. 타일은 두고 색 RAM만 바꾼다.
hall_arrow_blink:
        ; 8FA9 CLR <tmp_53 ; 0 = 방 3의 모양, 1 = 방 1의 모양
        stz a:tmp_53
        ; 8FAB LDA <stage ; 방 3
        lda a:stage
        ; 8FAD CMPA #$03
        cmp #$03
        ; 8FAF BEQ loc_8FBE
        beq loc_8FBE
        ; 8FB1 CMPA #$01 ; 방 1
        cmp #$01
        ; 8FB3 BNE loc_8FC8
        bne loc_8FC8
        ; 8FB5 LDU #vram_arrow1 ; 방 1의 표시 위치
        ldx #<(vram_arrow1)
        stx z:rU
        ldx #>(vram_arrow1)
        stx z:rU+1
        ; 8FB8 LDA #$01 ; 방 1의 모양
        lda #$01
        ; 8FBA STA <tmp_53 ; 방 1의 모양으로 그린다
        sta a:tmp_53
        ; 8FBC BRA loc_8FC1
        bra loc_8FC1
loc_8FBE:
        ; 8FBE LDU #vram_arrow3 ; 방 3의 표시 위치
        ldx #<(vram_arrow3)
        stx z:rU
        ldx #>(vram_arrow3)
        stx z:rU+1
loc_8FC1:
        ; 8FC1 LDA <frame_lo ; 프레임 번호의 아래 3비트가 0일 때만
        lda a:frame_lo
        ; 8FC3 LSLA
        asl a
        ; 8FC4 ANDA #$0E ; 8프레임마다 한 번
        and #$0E
        ; 8FC6 BEQ loc_8FC9 ; 이번 프레임에 칸을 옮긴다
        beq loc_8FC9
loc_8FC8:
        ; 8FC8 RTS
        rts
loc_8FC9:
        ; 8FC9 INC arrow_phase ; 다음 칸으로
        inc a:arrow_phase
        ; 8FCC LDA arrow_phase ; 1-4 가운데 어느 단계인가
        lda a:arrow_phase
        ; 8FCF CMPA #$01 ; 첫째 칸
        cmp #$01
        ; 8FD1 BEQ loc_8FE0
        beq loc_8FE0
        ; 8FD3 CMPA #$02 ; 둘째 칸
        cmp #$02
        ; 8FD5 BEQ loc_8FEC
        beq loc_8FEC
        ; 8FD7 CMPA #$03 ; 셋째 칸
        cmp #$03
        ; 8FD9 BEQ loc_8FF8
        beq loc_8FF8
        ; 8FDB CMPA #$04 ; 넷째 칸
        cmp #$04
        ; 8FDD BEQ loc_9004
        beq loc_9004
        ; 8FDF RTS
        rts
loc_8FE0:
        ; 8FE0 LDX #arrow1_attr1 ; 방 1, 단계 1의 색
        ldx #<(arrow1_attr1)
        stx z:rX
        ldx #>(arrow1_attr1)
        stx z:rX+1
        ; 8FE3 LDA <tmp_53 ; 방 1이면 그대로
        lda a:tmp_53
        ; 8FE5 BNE loc_9014
        bne loc_9014
        ; 8FE7 LDX #arrow3_attr1 ; 방 3, 단계 1의 색
        ldx #<(arrow3_attr1)
        stx z:rX
        ldx #>(arrow3_attr1)
        stx z:rX+1
        ; 8FEA BRA loc_9014
        bra loc_9014
loc_8FEC:
        ; 8FEC LDX #arrow1_attr2 ; 방 1, 단계 2의 색
        ldx #<(arrow1_attr2)
        stx z:rX
        ldx #>(arrow1_attr2)
        stx z:rX+1
        ; 8FEF LDA <tmp_53 ; 방 1이면 그대로
        lda a:tmp_53
        ; 8FF1 BNE loc_9014
        bne loc_9014
        ; 8FF3 LDX #arrow3_attr2 ; 방 3, 단계 2의 색
        ldx #<(arrow3_attr2)
        stx z:rX
        ldx #>(arrow3_attr2)
        stx z:rX+1
        ; 8FF6 BRA loc_9014
        bra loc_9014
loc_8FF8:
        ; 8FF8 LDX #arrow1_attr3 ; 방 1, 단계 3의 색
        ldx #<(arrow1_attr3)
        stx z:rX
        ldx #>(arrow1_attr3)
        stx z:rX+1
        ; 8FFB LDA <tmp_53 ; 방 1이면 그대로
        lda a:tmp_53
        ; 8FFD BNE loc_9014
        bne loc_9014
        ; 8FFF LDX #arrow3_attr3 ; 방 3, 단계 3의 색
        ldx #<(arrow3_attr3)
        stx z:rX
        ldx #>(arrow3_attr3)
        stx z:rX+1
        ; 9002 BRA loc_9014
        bra loc_9014
loc_9004:
        ; 9004 LDX #arrow1_attr4 ; 방 1, 단계 4의 색
        ldx #<(arrow1_attr4)
        stx z:rX
        ldx #>(arrow1_attr4)
        stx z:rX+1
        ; 9007 CLR arrow_phase ; 처음 단계로 되돌린다
        stz a:arrow_phase
        ; 900A LDA <tmp_53 ; 방 1이면 그대로
        lda a:tmp_53
        ; 900C BNE loc_9014
        bne loc_9014
        ; 900E LDX #arrow3_attr4 ; 방 3, 단계 4의 색
        ldx #<(arrow3_attr4)
        stx z:rX
        ldx #>(arrow3_attr4)
        stx z:rX+1
        ; 9011 CLR arrow_phase ; 이미 지웠으므로 불필요한 중복
        stz a:arrow_phase
loc_9014:
        ; 9014 LDA #$02 ; 줄 수
        lda #$02
        ; 9016 STA <tmp_50
        sta a:tmp_50
        ; 9018 LDA #$03 ; 방 3: 첫 줄은 가로 3칸
        lda #$03
        ; 901A STA <tmp_52
        sta a:tmp_52
        ; 901C LDA <tmp_53 ; 방 1은 모양이 다르다
        lda a:tmp_53
        ; 901E BNE loc_9037
        bne loc_9037
loc_9020:
        ; 9020 LDA ,X+ ; 색 속성
        lda (rX)
        inc z:rX
        bne L312_
        inc z:rX+1
L312_:
        ; 9022 STA >-$400,U ; 색 RAM
        ldx #$00
        ldy #$FC
        jsr vstA_U
        ; 9026 LEAU <$20,U ; 오른쪽 칸
        tay
        clc
        lda z:rU
        adc #32
        sta z:rU
        bcc L313_
        inc z:rU+1
L313_:
        tya
        ; 9029 DEC <tmp_52
        dec a:tmp_52
        ; 902B BNE loc_9020
        bne loc_9020
        ; 902D LEAU <-$21,U ; 셋째 칸 바로 아래로
        tay
        sec
        lda z:rU
        sbc #33
        sta z:rU
        bcs L314_
        dec z:rU+1
L314_:
        tya
        ; 9030 INC <tmp_52 ; 둘째 줄은 한 칸
        inc a:tmp_52
        ; 9032 DEC <tmp_50 ; 둘째 줄까지
        dec a:tmp_50
        ; 9034 BNE loc_9020
        bne loc_9020
        ; 9036 RTS
        rts
loc_9037:
        ; 9037 LDA #$02 ; 방 1: 첫 줄은 세로 2칸
        lda #$02
        ; 9039 STA <tmp_52
        sta a:tmp_52
loc_903B:
        ; 903B LDA ,X+ ; 색 속성
        lda (rX)
        inc z:rX
        bne L315_
        inc z:rX+1
L315_:
        ; 903D STA >-$400,U ; 색 RAM
        ldx #$00
        ldy #$FC
        jsr vstA_U
        ; 9041 LEAU <<1,U ; 한 칸 위
        inc z:rU
        bne L316_
        inc z:rU+1
L316_:
        ; 9043 DEC <tmp_52
        dec a:tmp_52
        ; 9045 BNE loc_903B
        bne loc_903B
        ; 9047 LEAU <$1F,U ; 오른쪽 줄로
        tay
        clc
        lda z:rU
        adc #31
        sta z:rU
        bcc L317_
        inc z:rU+1
L317_:
        tya
        ; 904A INC <tmp_52 ; 둘째 줄은 한 칸
        inc a:tmp_52
        ; 904C DEC <tmp_50 ; 둘째 줄까지
        dec a:tmp_50
        ; 904E BNE loc_903B
        bne loc_903B
        ; 9050 LDA ,X ; 마지막 넷째 칸
        lda (rX)
        ; 9052 STA >-$400,U ; 색 RAM
        ldx #$00
        ldy #$FC
        jsr vstA_U
        ; 9056 RTS
        rts
