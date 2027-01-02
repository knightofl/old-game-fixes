; CODE3: 아케이드 코드 6097 - 61A2 를 옮긴 것(원본: src/main/boot_main.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

c_6097:
        ; 6097 LDD #$0000 ; 아래에서 RAM을 지울 값이기도 하다
        stz z:rB
        lda #$00
        ; 609A STA IO_PALBANK ; 팔레트 뱅크 0
        jsr set_palbank
        ; 609D LDX #dp_vars ; DP 변수부터
        ldx #<(dp_vars)
        stx z:rX
        ldx #>(dp_vars)
        stx z:rX+1
loc_60A0:
        ; 60A0 STD ,X++ ; $2900부터 스택 바로 아래까지 0으로
        sta (rX)
        tax
        lda z:rB
        ldy #1
        sta (rX),y
        sax
        inc z:rX
        bne L1_
        inc z:rX+1
L1_:
        inc z:rX
        bne L2_
        inc z:rX+1
L2_:
        ; 60A2 CMPX #stack_top ; 스택 영역은 남긴다
        ldx z:rX+1
        cpx #>(stack_top)
        bne L3_
        ldx z:rX
        cpx #<(stack_top)
L3_:
        ; 60A5 BCS loc_60A0
        bcc loc_60A0
        ; 60A7 LDX #draw_list ; $2890-$29FF도 지운다 ($2900 이후는 두 번째)
        ldx #<(draw_list)
        stx z:rX
        ldx #>(draw_list)
        stx z:rX+1
loc_60AA:
        ; 60AA STD ,X++
        sta (rX)
        tax
        lda z:rB
        ldy #1
        sta (rX),y
        sax
        inc z:rX
        bne L4_
        inc z:rX+1
L4_:
        inc z:rX
        bne L5_
        inc z:rX+1
L5_:
        ; 60AC CMPX #ranking ; 순위표 앞까지
        ldx z:rX+1
        cpx #>(ranking)
        bne L6_
        ldx z:rX
        cpx #<(ranking)
L6_:
        ; 60AF BCS loc_60AA
        bcc loc_60AA
        ; 60B1 LDA boot_mode ; 리셋 코드가 정해 둔 시작 단계 (0 또는 3 = 테스트 모드)
        lda a:boot_mode
        ; 60B4 STA <main_state ; 첫 IRQ가 이 단계를 실행한다
        sta a:main_state
        ; 60B6 LDX #SPRITERAM ; 스프라이트 RAM도 0으로
        stz z:rX
        ldx #$28
        stx z:rX+1
loc_60B9:
        ; 60B9 STD ,X++
        sta (rX)
        tax
        lda z:rB
        ldy #1
        sta (rX),y
        sax
        inc z:rX
        bne L7_
        inc z:rX+1
L7_:
        inc z:rX
        bne L8_
        inc z:rX+1
L8_:
        ; 60BB CMPX #draw_list ; 스프라이트 RAM의 끝
        ldx z:rX+1
        cpx #>(draw_list)
        bne L9_
        ldx z:rX
        cpx #<(draw_list)
L9_:
        ; 60BE BCS loc_60B9
        bcc loc_60B9
        ; 60C0 LDS #stack_top ; 스택은 $37FE부터 아래로
        ; 60C4 LDX #snd_queue ; 사운드 큐: 읽기와 쓰기 위치가 같으면 빈 것
        ldx #<(snd_queue)
        stx z:rX
        ldx #>(snd_queue)
        stx z:rX+1
        ; 60C7 STX <sndq_rd ; 읽기 위치
        ldx z:rX
        stx a:sndq_rd+1
        ldx z:rX+1
        stx a:sndq_rd
        ; 60C9 STX <sndq_wr ; 쓰기 위치
        ldx z:rX
        stx a:sndq_wr+1
        ldx z:rX+1
        stx a:sndq_wr
        ; 60CB LDX #task_queue ; 작업 큐도 처음 위치에서 시작
        ldx #<(task_queue)
        stx z:rX
        ldx #>(task_queue)
        stx z:rX+1
        ; 60CE STX <task_rd
        ldx z:rX
        stx a:task_rd+1
        ldx z:rX+1
        stx a:task_rd
        ; 60D0 STX <task_wr
        ldx z:rX
        stx a:task_wr+1
        ldx z:rX+1
        stx a:task_wr
        ; 60D2 LDD #$FFFF ; 작업 큐는 $FFFF로 채워 빈 칸을 나타낸다
        ldx #$FF
        stx z:rB
        lda #$FF
loc_60D5:
        ; 60D5 STD ,X++
        sta (rX)
        tax
        lda z:rB
        ldy #1
        sta (rX),y
        sax
        inc z:rX
        bne L10_
        inc z:rX+1
L10_:
        inc z:rX
        bne L11_
        inc z:rX+1
L11_:
        ; 60D7 STD ,X++
        sta (rX)
        tax
        lda z:rB
        ldy #1
        sta (rX),y
        sax
        inc z:rX
        bne L12_
        inc z:rX+1
L12_:
        inc z:rX
        bne L13_
        inc z:rX+1
L13_:
        ; 60D9 CMPX #$2A7F ; 큐의 끝
        ldx z:rX+1
        cpx #$2A
        bne L14_
        ldx z:rX
        cpx #$7F
L14_:
        ; 60DC BLS loc_60D5
        bcc loc_60D5
        beq loc_60D5
        ; 60DE LDU #ranking_default ; 순위표 초기값을 RAM으로 복사
        ldx #<(ranking_default)
        stx z:rU
        ldx #>(ranking_default)
        stx z:rU+1
        ; 60E1 LDX #ranking ; 순위표의 RAM 자리
        ldx #<(ranking)
        stx z:rX
        ldx #>(ranking)
        stx z:rX+1
        ; 60E4 LDB #$05 ; 항목 5개
        ldx #$05
        stx z:rB
        ; 60E6 STB ,-S ; 바깥 반복 횟수는 스택에
        ldx z:rB
        phx
        ; 60E8 LEAY ,U
        ldx z:rU
        stx z:rY
        ldx z:rU+1
        stx z:rY+1
loc_60EA:
        ; 60EA LDB #$09 ; 항목당 9바이트
        ldx #$09
        stx z:rB
loc_60EC:
        ; 60EC LDA ,Y+
        lda (rY)
        inc z:rY
        bne L15_
        inc z:rY+1
L15_:
        ; 60EE STA ,X+
        sta (rX)
        inc z:rX
        bne L16_
        inc z:rX+1
L16_:
        ; 60F0 DECB
        dec z:rB
        ; 60F1 BNE loc_60EC ; 이름, 바퀴 수, 점수 모두 그대로 복사
        bne loc_60EC
        ; 60F3 DEC ,S ; 다음 항목
        tsx
        dec a:$2101+0,x
        ; 60F5 BNE loc_60EA
        bne loc_60EA
        ; 60F7 LEAS <<1,S ; 횟수 버리기
        plx
        ; 60F9 LDX <<5,U ; 1위 항목의 점수(+5)를 최고 점수의 초기값으로
        ldy #5
        lda (rU),y
        sta z:rX+1
        iny
        lda (rU),y
        sta z:rX
        ; 60FB LDD <<7,U ; 점수의 하위 4자리
        ldy #8
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; 60FD STX <hiscore
        ldx z:rX
        stx a:hiscore+1
        ldx z:rX+1
        stx a:hiscore
        ; 60FF STD <hiscore_lo ; 최고 점수 하위
        sta a:hiscore_lo
        ldx z:rB
        stx a:hiscore_lo+1
        ; 6101 STX <score ; 1P 점수 칸에도 같은 값을 넣는다 (첫 대기 화면에 표시됨)
        ldx z:rX
        stx a:score+1
        ldx z:rX+1
        stx a:score
        ; 6103 STD <score_lo ; 1P 점수 하위
        sta a:score_lo
        ldx z:rB
        stx a:score_lo+1
        ; 6105 CLRB  ; 사운드 명령 0 = 정지
        stz z:rB
        ; 6106 STB IO_SOUNDLATCH
        jsr snd_cmdB
        ; 6109 STB IO_SOUNDON ; 신호선도 0으로 두어 첫 요청을 준비
        ; 610C LDA IO_DSW1 ; DSW1 = 코인 설정
        lda a:io_dsw1
        ; 610F COMA  ; 0이 ON이므로 뒤집어 둔다
        eor #$FF
        ; 6110 STA <dsw1 ; 이후 읽을 때는 1 = ON
        sta a:dsw1
        ; 6112 LDA IO_DSW2 ; DSW2 = 잔기, 캐비닛, 보너스, 난이도, 데모 소리
        lda a:io_dsw2
        ; 6115 COMA
        eor #$FF
        ; 6116 STA <dsw2 ; 이후 읽을 때는 1 = ON
        sta a:dsw2
        ; 6118 CLRB
        stz z:rB
        ; 6119 LDA <dsw1 ; 하위 4비트 = 코인 1 요금
        lda a:dsw1
        ; 611B ANDA #$0F
        and #$0F
        ; 611D CMPA #$0F ; 모두 ON이면 무료 플레이
        cmp #$0F
        ; 611F BNE loc_6122 ; 하나라도 OFF면 유료
        bne loc_6122
        ; 6121 INCB
        inc z:rB
loc_6122:
        ; 6122 STB <free_play ; 1 = 무료 플레이
        ldx z:rB
        stx a:free_play
        ; 6124 LSLA  ; 표 한 항목은 2바이트
        asl a
        ; 6125 LDX #coin1_rate_tbl ; 코인 1 요금표
        ldx #<(coin1_rate_tbl)
        stx z:rX
        ldx #>(coin1_rate_tbl)
        stx z:rX+1
        ; 6128 LDD A,X ; 필요 코인 수와 지급 크레딧
        tay
        lda (rX),y
        tax
        iny
        lda (rX),y
        sta z:rB
        txa
        ; 612A STD <coin1_need
        sta a:coin1_need
        ldx z:rB
        stx a:coin1_need+1
        ; 612C LDA <dsw1 ; 상위 4비트 = 코인 2 요금
        lda a:dsw1
        ; 612E ANDA #$F0
        and #$F0
        ; 6130 LSRA  ; 3번만 밀어 번호 x 2로 만든다
        lsr a
        ; 6131 LSRA
        lsr a
        ; 6132 LSRA
        lsr a
        ; 6133 LDX #coin2_rate_tbl ; 코인 2 요금표
        ldx #<(coin2_rate_tbl)
        stx z:rX
        ldx #>(coin2_rate_tbl)
        stx z:rX+1
        ; 6136 LDD A,X
        tay
        lda (rX),y
        tax
        iny
        lda (rX),y
        sta z:rB
        txa
        ; 6138 STD <coin2_need ; 코인 2의 필요 코인 수와 지급 크레딧
        sta a:coin2_need
        ldx z:rB
        stx a:coin2_need+1
        ; 613A LDA <dsw2 ; 비트 0-1 = 잔기
        lda a:dsw2
        ; 613C ANDA #$03
        and #$03
        ; 613E LDX #dsw_lives_tbl ; 잔기 표
        ldx #<(dsw_lives_tbl)
        stx z:rX
        ldx #>(dsw_lives_tbl)
        stx z:rX+1
        ; 6141 LDA A,X ; 3, 4, 5, 7 중 하나
        tay
        lda (rX),y
        ; 6143 STA <lives_setting ; 새 게임을 시작할 때 쓴다
        sta a:lives_setting
        ; 6145 CLRB
        stz z:rB
        ; 6146 LDA <dsw2 ; 비트 2 = 캐비닛
        lda a:dsw2
        ; 6148 BITA #$04
        bit #$04
        ; 614A BNE loc_614E ; 스위치가 ON이면 0
        bne loc_614E
        ; 614C LDB #$01 ; 스위치가 OFF면 1
        ldx #$01
        stx z:rB
loc_614E:
        ; 614E STB <cocktail_mode ; 1이면 2P 차례에 화면을 뒤집고 P2 입력을 쓴다($6756, $6CE7): 테이블형
        ldx z:rB
        stx a:cocktail_mode
        ; 6150 LDB <dsw2 ; 비트 3-4 = 보너스 점수
        ldx a:dsw2
        stx z:rB
        ; 6152 ANDB #$18
        lda z:rB
        and #$18
        sta z:rB
        ; 6154 LSRB  ; 번호 x 7을 만든다: x4 ...
        lsr z:rB
        ; 6155 PSHS B
        ldx z:rB
        phx
        ; 6157 LSRB  ; ... + x2
        lsr z:rB
        ; 6158 PSHS B
        ldx z:rB
        phx
        ; 615A LSRB  ; ... + x1
        lsr z:rB
        ; 615B ADDB ,S+
        plx
        stx z:rT
        lda z:rB
        clc
        adc z:rT
        sta z:rB
        ; 615D ADDB ,S+
        plx
        stx z:rT
        lda z:rB
        clc
        adc z:rT
        sta z:rB
        ; 615F LDX #dsw_extend_tbl ; 한 항목이 7바이트인 표
        ldx #<(dsw_extend_tbl)
        stx z:rX
        ldx #>(dsw_extend_tbl)
        stx z:rX+1
        ; 6162 LEAX B,X ; 이 설정의 항목
        lda z:rB
        clx
        tay
        bpl L17_
        dex
L17_:
        clc
        adc z:rX
        sta z:rX
        txa
        adc z:rX+1
        sta z:rX+1
        ; 6164 LDA ,X+ ; 첫 바이트: 0이 아니면 반복해서 보너스를 준다
        lda (rX)
        inc z:rX
        bne L18_
        inc z:rX+1
L18_:
        ; 6166 STA <bonus_repeat ; 0 = 한 번만
        sta a:bonus_repeat
        ; 6168 LDD ,X++ ; 첫 보너스 점수 3바이트
        ldy #1
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        inc z:rX
        bne L19_
        inc z:rX+1
L19_:
        inc z:rX
        bne L20_
        inc z:rX+1
L20_:
        ; 616A STD <extend_first ; 점수 상위 4자리와 바로 견주는 값
        sta a:extend_first
        ldx z:rB
        stx a:extend_first+1
        ; 616C LDB ,X+
        lda (rX)
        sta z:rB
        inc z:rX
        bne L21_
        inc z:rX+1
L21_:
        ; 616E STB <extend_first_lo
        ldx z:rB
        stx a:extend_first_lo
        ; 6170 LDD ,X++ ; 그 다음 보너스까지의 간격 3바이트
        ldy #1
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        inc z:rX
        bne L22_
        inc z:rX+1
L22_:
        inc z:rX
        bne L23_
        inc z:rX+1
L23_:
        ; 6172 STD <extend_step ; 보너스를 받을 때마다 더할 값
        sta a:extend_step
        ldx z:rB
        stx a:extend_step+1
        ; 6174 LDB ,X+
        lda (rX)
        sta z:rB
        inc z:rX
        bne L24_
        inc z:rX+1
L24_:
        ; 6176 STB <extend_step_lo
        ldx z:rB
        stx a:extend_step_lo
        ; 6178 LDA <dsw2 ; 비트 5-6 = 난이도
        lda a:dsw2
        ; 617A ANDA #$60
        and #$60
        ; 617C LSRA  ; 5비트 밀어 표 번호 0-3으로
        lsr a
        ; 617D LSRA
        lsr a
        ; 617E LSRA
        lsr a
        ; 617F LSRA
        lsr a
        ; 6180 LSRA
        lsr a
        ; 6181 LDX #dsw_difficulty_tbl ; 난이도 표
        ldx #<(dsw_difficulty_tbl)
        stx z:rX
        ldx #>(dsw_difficulty_tbl)
        stx z:rX+1
        ; 6184 LDA A,X ; 시작 난이도 0, 4, 6, 10
        tay
        lda (rX),y
        ; 6186 STA <difficulty ; 새 게임의 round_level이 된다
        sta a:difficulty
        ; 6188 LDB <dsw2 ; 비트 7 = 데모 소리
        ldx a:dsw2
        stx z:rB
        ; 618A ANDB #$80
        lda z:rB
        and #$80
        sta z:rB
        ; 618C SEX  ; 비트 7을 A 전체로 펼친다 (0 또는 $FF)
        cla
        ldx z:rB
        bpl L25_
        lda #$FF
L25_:
        ; 618D STA <demo_sound ; 데모 중 소리를 낼지
        sta a:demo_sound
        ; 618F LDA #$27 ; 숨은 설정: DSW2 반전값이 정확히 $27이고
        lda #$27
        ; 6191 CMPA <dsw2
        cmp a:dsw2
        ; 6193 BNE loc_619D ; 다르면 보통 잔기
        bne loc_619D
        ; 6195 LDA #$FF ; DSW1이 모두 ON(코인 1, 2 모두 $F)이면
        lda #$FF
        ; 6197 CMPA <dsw1
        cmp a:dsw1
        ; 6199 BNE loc_619D ; 다르면 보통 잔기
        bne loc_619D
        ; 619B STA <lives_setting ; 잔기 255
        sta a:lives_setting
loc_619D:
        ; 619D LDA #$FF
        lda #$FF
        ; 619F STA IO_IRQ_ENABLE ; 비트 0 = 1: IRQ 허용
        ; 61A2 ANDCC #$EF ; CPU 쪽 IRQ 마스크 해제
        rts
