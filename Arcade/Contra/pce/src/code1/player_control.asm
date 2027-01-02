; CODE1: 아케이드 코드 8B07 - 9276 를 옮긴 것(원본: src/main/player_control.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 두 플레이어와 모든 플레이어 탄을 한 프레임 진행한다. 게임 단계에서 호출된다.
; 모니터와 칩의 축: 그림이 회전되어 있으므로 기록 워드 -$0C 는 칩 y 위치(클수록 모니터에서 왼쪽)
; 그리고 워드 -$0A 는 칩 x 위치(클수록 모니터에서 아래). 속도 워드 -2는 -$0C 의 것(양수 = 왼쪽), 속도 워드 0은 -$0A 의 것(양수 = 아래).
; 플레이어 기록 필드(X 기준 오프셋):
; -$0F 상태: 0 서기 / 달리기, 1 공중, 2 엎드림, 3 물속(통로: 감전), 4 잠수, $FF 죽는 중; -$0E 죽는 중의 단계; -$0D 플레이어 0/1
; -3 방향: b0-2 = 0 왼쪽, 1 왼쪽 아래, 2 아래, 3 오른쪽 아래, 4 오른쪽, 5 오른쪽 위, 6 위, 7 왼쪽 위; b7 = 몸이 왼쪽을 본다
; +5 무기: b0-4 = 1 소총, 2 레이저, 4 기관총, $0A 스프레드, $14 파이어; b5 빠른 탄, b6 더 높은 점프, b7 배리어; +$0A 배리어 시간
; +6/+7 이전 프레임의 위치 바이트; +9 = 1 점프로 올라가는 중; +$15 총이 향해야 할 방향; +$17 남은 회전 단계; +$18 총 각도 0-$1F
; (0 왼쪽, 8 아래, $10 오른쪽, $18 위); +$19 회전 단계 +1/-1; +$1A 이전 프레임의 방향; +$1D 탄 발사됨; +$1E 자세 / 대기 타이머
; +$1F 발판 물체 위에 서 있음; +$21 아래로 내려갈 수 없는 바닥; +$22 방금 주운 아이템; +$23 = 1 떨어져 들어오는 중, 바닥 무시; +$2A/+$2B 판정 중심
; +$2C 남은 잠수 시간; +$2D 통로 스테이지; +$2F 발밑의 맵 코드; +$35/+$36 무적 플래그 / 타이머; +$37 스테이지 끝 걷기의 단계
players_update:
        ; 8B07 CLR K2_SPRITES1+$309 ; 아직 스크롤을 민 플레이어가 없다
        stz a:room_exit_heading+$01
        clc
        ; 8B0A LDX #p1_rec
        ldx #<(p1_rec)
        stx z:rX
        ldx #>(p1_rec)
        stx z:rX+1
        ; 8B0D BSR player_update
        jsr player_update
        ; 8B0F LDX #p2_rec
        ldx #<(p2_rec)
        stx z:rX
        ldx #>(p2_rec)
        stx z:rX+1
        ; 8B12 BSR player_update
        jsr player_update
        ; 8B14 JSR shots_update ; 탄은 플레이어 다음에 움직여 새 탄도 바로 움직인다
        jsr far_s_shots_update
        ; 8B17 LDA #$06
        lda #$06
        ; 8B19 STA IO_BANKSWITCH
        jsr setbank
        ; 8B1C JMP scroll_auto ; 방 전환 타이머와 스크롤 연동
        jmp scroll_auto

; 플레이어 하나: 상태를 실행한 뒤, 다음 프레임용 위치와 판정 중심을 저장한다. 입력: X = 플레이어 기록.
player_update:
        ; 8B1F LDA <<-$10,X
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
        jsr merge_carry
        ; 8B21 BEQ loc_8B3D ; 쓰지 않는 기록
        bne *+5
        jmp loc_8B3D
        ; 8B23 BSR player_run_state
        jsr player_run_state
        ; 8B25 LDA <<-$0C,X ; 칩 y 바이트(모니터: 좌우)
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
        ; 8B27 LDB <<-$0A,X ; 칩 x 바이트(모니터: 높이)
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
        ; 8B29 STD <<6,X ; 벽으로 들어간 이동을 되돌리려고 보관
        ldy #6
        sta (rX),y
        tax
        lda z:rB
        iny
        sta (rX),y
        sax
        ; 8B2B ADDA #$10 ; 판정 중심은 안쪽으로 16 픽셀, 아래로 8픽셀
        clc
        adc #$10
        ; 8B2D ADDB #$08
        tax
        lda z:rB
        clc
        adc #$08
        sta z:rB
        sax
        ; 8B2F STD <$2A,X
        ldy #42
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; 8B32 LDA <<-$0F,X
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
        ; 8B34 CMPA #$02 ; 상태 2 = 엎드림
        cmp #$02
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; 8B36 BNE loc_8B3D
        bne loc_8B3D
        ; 8B38 ADDB #$10 ; 엎드림: 판정 중심이 16 픽셀 낮다
        lda z:rB
        clc
        adc #$10
        sta z:rB
        ; 8B3A STB <$2B,X
        lda z:rB
        ldy #43
        sta (rX),y
loc_8B3D:
        ; 8B3D RTS
        rts

; 무적, 아이템 줍기, 배리어를 처리한 뒤 $9B54 를 거쳐 상태 처리 루틴으로.
player_run_state:
        ; 8B3E JSR player_blink ; 무적 동안 깜박인다
        jsr player_blink
        ; 8B41 JSR player_items ; 아이템 줍기, 레이저 빔, 배리어
        jsr player_items
        ; 8B44 JMP player_dispatch ; 죽는 중과 스테이지 끝은 거기서 갈라진다
        jmp far_s_player_dispatch

; 주운 아이템(+$22)을 적용하고, 레이저 빔을 이어 가고, 배리어를 진행한다. 값: $20 "R" 빠른 탄(추가), $02 레이저, $04 기관총, $0A 스프레드, $14 파이어(종류를 교체), $80 배리어(추가).
player_items:
        ; 9181 LDA <$22,X
        ldy #34
        lda (rX),y
        ; 9184 LBEQ loc_91BC ; 주운 것 없음
        beq loc_91BC
        ; 9188 LDB #$35 ; 소리: 아이템
        ldx #$35
        stx z:rB
        ; 918A JSR sound_request
        jsr far_s_sound_request
        ; 918D LDA <$22,X
        ldy #34
        lda (rX),y
        ; 9190 BITA #$1F ; b0-4 = 새 무기
        bit #$1F
        ; 9192 BNE loc_91A2
        bne loc_91A2
        ; 9194 BITA #$80 ; b7 = 배리어: 시간 $FF = 시작
        bit #$80
        ; 9196 BEQ loc_919C
        beq loc_919C
        ; 9198 LDB #$FF ; b6:6220 의 시작값
        ldx #$FF
        stx z:rB
        ; 919A STB <<$0A,X
        tax
        lda z:rB
        ldy #10
        sta (rX),y
        sax
loc_919C:
        ; 919C ORA <<5,X ; b5 빠른 탄 / b7 배리어: 무기에 더한다
        ldy #5
        ora (rX),y
        ; 919E STA <<5,X
        ldy #5
        sta (rX),y
        ; 91A0 BRA loc_91B9
        bra loc_91B9
loc_91A2:
        ; 91A2 LDB <<5,X ; 새 무기, 추가 기능 b5-b7은 유지
        tax
        ldy #5
        lda (rX),y
        sta z:rB
        sax
        ; 91A4 ANDB #$E0
        tax
        lda z:rB
        and #$E0
        sta z:rB
        sax
        ; 91A6 STB <<5,X
        tax
        lda z:rB
        ldy #5
        sta (rX),y
        sax
        ; 91A8 ORA <<5,X
        ldy #5
        ora (rX),y
        ; 91AA STA <<5,X
        ldy #5
        sta (rX),y
        ; 91AC LDA boss_dead
        lda a:boss_dead
        ; 91AF BNE loc_91B9 ; 스테이지 끝: 새 그림 없음
        bne loc_91B9
        ; 91B1 LDA <<-$0F,X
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
        ; 91B3 ANDA #$05 ; 상태 0과 2만
        and #$05
        ; 91B5 BNE loc_91B9
        bne loc_91B9
        ; 91B7 BSR player_redraw ; 새 총을 든 그림
        jsr far_s_player_redraw
loc_91B9:
        ; 91B9 CLR <$22,X
        ldy #34
        cla
        sta (rX),y
loc_91BC:
        ; 91BC BSR laser_extend ; 레이저 빔
        jsr laser_extend
        ; 91BE JMP player_barrier
        jmp player_barrier

; 레이저: 첫 탄 기록이 +2에서 빔 길이를 센다; 두 프레임마다 뒤에 마디가 하나씩 붙는다.
laser_extend:
        ; 9213 LDA <<5,X
        ldy #5
        lda (rX),y
        ; 9215 ANDA #$1F
        and #$1F
        ; 9217 CMPA #$02
        cmp #$02
        ; 9219 BEQ loc_9220 ; 레이저
        beq loc_9220
        ; 921B RTS
        rts
loc_9220:
        ; 9220 LDY #laser_shot_ptrs
        ldx #<(laser_shot_ptrs)
        stx z:rY
        ldx #>(laser_shot_ptrs)
        stx z:rY+1
        ; 9224 LDA <<-$0D,X
        tax
        clc
        lda z:rX
        adc #<(-13)
        sta z:rP
        lda z:rX+1
        adc #>(-13)
        sta z:rP+1
        txa
        lda (rP)
        ; 9226 LSLA  ; 플레이어 번호 x 2
        asl a
        ; 9227 LDY A,Y
        tay
        lda (rY),y
        sta z:rT
        iny
        lda (rY),y
        sta z:rY
        lda z:rT
        sta z:rY+1
        ; 922A LDA <<2,Y
        ldy #2
        lda (rY),y
        ; 922C BEQ loc_9247 ; 빔 완성
        beq loc_9247
        ; 922E DEC <<2,Y
        ldy #2
        lda (rY),y
        dec a
        sta (rY),y
        ; 9230 LDA <<2,Y
        ldy #2
        lda (rY),y
        ; 9232 ANDA #$01 ; 두 프레임마다
        and #$01
        ; 9234 BNE loc_9247
        bne loc_9247
        ; 9236 TFR Y,U ; U가 나머지 탄 기록을 훑는다
        ldx z:rY
        stx z:rU
        ldx z:rY+1
        stx z:rU+1
        ; 9238 LDA #$08 ; 나머지 기록 8개
        lda #$08
        ; 923A STA <tmp56
        sta z:tmp56
loc_923C:
        ; 923C LEAU <$18,U
        tay
        clc
        lda z:rU
        adc #24
        sta z:rU
        bcc L294_
        inc z:rU+1
L294_:
        tya
        ; 923F LDA <<-$10,U
        tax
        clc
        lda z:rU
        adc #<(-16)
        sta z:rP
        lda z:rU+1
        adc #>(-16)
        sta z:rP+1
        txa
        lda (rP)
        ; 9241 BPL laser_add_segment ; 빈 기록
        bpl laser_add_segment
        ; 9243 DEC <tmp56
        dec z:tmp56
        ; 9245 BNE loc_923C
        bne loc_923C
loc_9247:
        ; 9247 RTS
        rts
laser_add_segment:
        ; 9248 LDA #$06
        lda #$06
        ; 924A STA IO_BANKSWITCH
        jsr setbank
        ; 924D JSR shot_beam_copy ; 빔 시작점의 위치, 속도, 방향을 복사
        jsr far_s_shot_beam_copy
        ; 9250 PSHS U,Y,X ; 애니메이션 호출에는 X가 탄을 가리켜야 한다
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ; 9252 LDA <$2D,X
        ldy #45
        lda (rX),y
        ; 9255 BNE loc_9265 ; 통로 스테이지
        bne loc_9265
        ; 9257 TFR U,X
        ldx z:rU
        stx z:rX
        ldx z:rU+1
        stx z:rX+1
        ; 9259 LDU #pshot_laser_mid_pics ; 빔 마디, 보통 스테이지
        ldx #<(pshot_laser_mid_pics)
        stx z:rU
        ldx #>(pshot_laser_mid_pics)
        stx z:rU+1
        ; 925C LDA <<2,Y
        ldy #2
        lda (rY),y
        ; 925E BNE loc_9271
        bne loc_9271
        ; 9260 LDU #pshot_laser_end_pics ; 빔의 끝
        ldx #<(pshot_laser_end_pics)
        stx z:rU
        ldx #>(pshot_laser_end_pics)
        stx z:rU+1
        ; 9263 BRA loc_9271
        bra loc_9271
loc_9265:
        ; 9265 TFR U,X
        ldx z:rU
        stx z:rX
        ldx z:rU+1
        stx z:rX+1
        ; 9267 LDU #cpshot_laser_mid_pics ; 빔 마디, 통로
        ldx #<(cpshot_laser_mid_pics)
        stx z:rU
        ldx #>(cpshot_laser_mid_pics)
        stx z:rU+1
        ; 926A LDA <<2,Y
        ldy #2
        lda (rY),y
        ; 926C BNE loc_9271
        bne loc_9271
        ; 926E LDU #cpshot_laser_end_pics ; 빔의 끝
        ldx #<(cpshot_laser_end_pics)
        stx z:rU
        ldx #>(cpshot_laser_end_pics)
        stx z:rU+1
loc_9271:
        ; 9271 JSR script_set_by_dir ; 방향별 그림
        jsr far_s_script_set_by_dir
        ; 9274 PULS X,Y,U
        plx
        stx z:rX+1
        plx
        stx z:rX
        plx
        stx z:rU+1
        plx
        stx z:rU
        ; 9276 RTS
        rts
