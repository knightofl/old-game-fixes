; CODE2: 아케이드 코드 61A6 - 6327 를 옮긴 것(원본: src/main/boot_main.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

task_run:
        ; 61A6 ANDA #$7F ; LSLA로 생긴 번호 x 2에서 비트 7을 지운다
        and #$7F
        ; 61A8 LDU #$FFFF ; 꺼낸 칸은 빈 칸($FFFF)으로 되돌린다
        ldx #$FF
        stx z:rU
        ldx #$FF
        stx z:rU+1
        ; 61AB STU ,X++ ; 읽기 위치를 한 칸 앞으로
        tax
        lda z:rU+1
        sta (rX)
        lda z:rU
        ldy #1
        sta (rX),y
        txa
        inc z:rX
        bne L26_
        inc z:rX+1
L26_:
        inc z:rX
        bne L27_
        inc z:rX+1
L27_:
        ; 61AD CMPX #$2A7F ; 큐 끝을 넘으면
        ldx z:rX+1
        cpx #$2A
        bne L28_
        ldx z:rX
        cpx #$7F
L28_:
        ; 61B0 BLS loc_61B5
        bcc loc_61B5
        beq loc_61B5
        ; 61B2 LDX #task_queue ; 처음으로 돌아간다
        ldx #<(task_queue)
        stx z:rX
        ldx #>(task_queue)
        stx z:rX+1
loc_61B5:
        ; 61B5 STX <task_rd ; 실행하기 전에 읽기 위치부터 갱신
        ldx z:rX
        stx a:task_rd+1
        ldx z:rX+1
        stx a:task_rd
        ; 61B7 LDX #task_table ; 작업 번호별 루틴
        ldx #<(task_table)
        stx z:rX
        ldx #>(task_table)
        stx z:rX+1
        ; 61BA JSR [A,X] ; B = 인자, U = $FFFF 상태로 호출
        tax
        jsr JT_61BA

; ---- task_loop: 메인 루프. 작업 큐에서 하나씩 꺼내 실행한다
; 큐가 비어 있으면(번호의 비트 7 = 1) 그동안 현재 플레이어 표시를 깜박인다.
task_loop:
        ; 61BC LDX <task_rd ; 다음에 읽을 칸
        ldx a:task_rd+1
        stx z:rX
        ldx a:task_rd
        stx z:rX+1
        ; 61BE LDD ,X ; A = 작업 번호, B = 인자
        ldy #1
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; 61C0 LSLA  ; 비트 7이 1이면 빈 칸
        asl a
        ; 61C1 BCC task_run ; 요청이 있으면 실행
        bcc task_run
        ; 61C3 BSR blink_player_label ; 할 일이 없을 때만 깜박임 처리
        jsr blink_player_label
        ; 61C5 BRA task_loop ; 큐를 계속 살핀다
        rts

; ---- blink_player_label: 차례인 플레이어의 "1P"/"2P" 글자를 16프레임마다 켜고 끈다
blink_player_label:
        ; 61C7 TST <game_active ; 데모 중에는 깜박이지 않는다
        ldx a:game_active
        ; 61C9 BEQ loc_61FB
        beq loc_61FB
        ; 61CB LDB <frame_lo ; 프레임 번호로 박자를 맞춘다
        ldx a:frame_lo
        stx z:rB
        ; 61CD BITB #$0F ; 16프레임 경계에서는 쉬어 간다
        lda z:rB
        and #$0F
        ; 61CF BEQ loc_61FB
        beq loc_61FB
        ; 61D1 BITB #$10 ; 비트 4: 끄는 구간과 켜는 구간
        lda z:rB
        and #$10
        ; 61D3 BEQ loc_61E7 ; 짝수 구간에서는 글자를 쓴다
        beq loc_61E7
        ; 61D5 LDX #vram_label_1p ; 1P 자리
        ldx #<(vram_label_1p)
        stx z:rX
        ldx #>(vram_label_1p)
        stx z:rX+1
        ; 61D8 TST <cur_player
        ldx a:cur_player
        ; 61DA BEQ loc_61DF ; 1P 차례
        beq loc_61DF
        ; 61DC LDX #vram_label_2p ; 2P 자리
        ldx #<(vram_label_2p)
        stx z:rX
        ldx #>(vram_label_2p)
        stx z:rX+1
loc_61DF:
        ; 61DF LDA #$10 ; 타일 $10 = 빈칸
        lda #$10
        ; 61E1 STA ,X
        jsr vstA_X0
        ; 61E3 STA <$20,X ; 두 글자 모두 지운다
        ldx #$20
        ldy #$00
        jsr vstA_X
        ; 61E6 RTS
        rts
loc_61E7:
        ; 61E7 LDX #vram_label_1p ; 1P 자리
        ldx #<(vram_label_1p)
        stx z:rX
        ldx #>(vram_label_1p)
        stx z:rX+1
        ; 61EA LDB #$01 ; 숫자 1
        ldx #$01
        stx z:rB
        ; 61EC TST <cur_player
        ldx a:cur_player
        ; 61EE BEQ loc_61F4
        beq loc_61F4
        ; 61F0 LDX #vram_label_2p ; 2P 자리
        ldx #<(vram_label_2p)
        stx z:rX
        ldx #>(vram_label_2p)
        stx z:rX+1
        ; 61F3 INCB  ; 숫자 2
        inc z:rB
loc_61F4:
        ; 61F4 STB ,X
        jsr vstB_X0
        ; 61F6 LDB #$20 ; 타일 $20 = 'P' ($50 - $30)
        ldx #$20
        stx z:rB
        ; 61F8 STB <$20,X ; 숫자 옆에 'P'
        ldx #$20
        ldy #$00
        jsr vstB_X
loc_61FB:
        ; 61FB RTS
        rts

; ---- irq_handler: 매 프레임(약 60 Hz) 게임 전체를 한 단계 진행한다
; 스프라이트 전송 -> 입력 읽기 -> 사운드 한 바이트 전송 -> 코인 -> main_state별 처리 순서.
; 맨 앞에서 추가 ROM 자리 $5FF0-$5FFF가 55 AA로 채워져 있으면 $5000으로 뛴다 (개발/진단용 ROM 연결점으로 추정).
irq_handler:
        ; 620A CLRA
        cla
        ; 620B STA IO_IRQ_ENABLE ; 처리 중에는 IRQ를 끈다
        ; 620E STA IO_WATCHDOG ; 매 프레임 워치독 갱신
        ; 6211 LDX #$5FF0 ; 추가 ROM의 마지막 16바이트
        bra loc_6228
loc_6228:
        ; 6228 LDD #$0001 ; 프레임 번호 증가
        ldx #$01
        stx z:rB
        lda #$00
        ; 622B ADDD <frame_count
        tax
        clc
        lda z:rB
        adc a:frame_count+1
        sta z:rB
        txa
        adc a:frame_count
        ; 622D STD <frame_count ; 데모와 깜박임, 움직임의 박자로 쓰인다
        sta a:frame_count
        ldx z:rB
        stx a:frame_count+1
        ; 622F LDA <main_state ; 테스트 모드(3)는 따로 처리한다
        lda a:main_state
        ; 6231 CMPA #$03
        cmp #$03
        ; 6233 BEQ loc_624E ; 테스트 모드로
        ; 6235 BSR copy_sprites ; 지난 프레임에 만든 스프라이트를 먼저 내보낸다
        jsr copy_sprites
        ; 6237 JSR read_inputs ; 입력 읽기
        jsr read_inputs
        ; 623A JSR snd_dispatch ; 사운드 CPU로 명령 하나 보내기
        jsr snd_dispatch
        ; 623D JSR coin_update ; 코인 처리
        jsr coin_update
        ; 6240 LDA <main_state ; 0 초기화, 1 대기 화면, 2 게임
        lda a:main_state
        ; 6242 LSLA
        asl a
        ; 6243 LDX #main_state_tbl
        ldx #<(main_state_tbl)
        stx z:rX
        ldx #>(main_state_tbl)
        stx z:rX+1
        ; 6246 JSR [A,X] ; 해당 단계 실행
        tax
        jsr JT_6246
loc_6248:
        ; 6248 LDA #$01 ; 다음 IRQ를 허용하고 끝낸다
        lda #$01
        ; 624A STA IO_IRQ_ENABLE
        ; 624D RTI
        rts

; ---- copy_sprites: sprite_buf에서 쓰는 항목만 앞으로 모아 스프라이트 RAM에 복사한다
; 버퍼 38항목($36D0-$3767) 중 Y = $FC인 것은 숨긴 것으로 보고 건너뛴다. 남은 하드웨어 자리는 Y = $FC로 숨긴다.
; 하드웨어 자리는 36개라 38항목이 모두 쓰이면 뒤의 정렬 목록 $2890-$2897까지 쓴다(그 목록은 매번 새로 만든다).
; ? 정리는 34개까지만 하므로, 35-36번째 자리에는 전에 쓴 스프라이트가 남을 수 있다.
copy_sprites:
        ; 6253 LDU #SPRITERAM ; 하드웨어 스프라이트 자리
        stz z:rU
        ldx #$28
        stx z:rU+1
        ; 6256 LDX #sprite_buf ; 프로그램이 만든 스프라이트
        ldx #<(sprite_buf)
        stx z:rX
        ldx #>(sprite_buf)
        stx z:rX+1
        ; 6259 LDA #$26 ; 버퍼 항목 38개
        lda #$26
        ; 625B STA <tmp_50
        sta a:tmp_50
loc_625D:
        ; 625D LDD ,X++ ; A = 속성, B = Y
        ldy #1
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        inc z:rX
        bne L32_
        inc z:rX+1
L32_:
        inc z:rX
        bne L33_
        inc z:rX+1
L33_:
        ; 625F CMPB #$FC ; $FC = 화면 밖(숨김)
        ldx z:rB
        cpx #$FC
        ; 6261 BEQ loc_626B ; 숨긴 항목
        beq loc_626B
        ; 6263 STD ,U++
        sta (rU)
        lda z:rB
        ldy #1
        sta (rU),y
        inc z:rU
        bne L34_
        inc z:rU+1
L34_:
        inc z:rU
        bne L35_
        inc z:rU+1
L35_:
        ; 6265 LDD ,X++ ; 타일과 X
        ldy #1
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        inc z:rX
        bne L36_
        inc z:rX+1
L36_:
        inc z:rX
        bne L37_
        inc z:rX+1
L37_:
        ; 6267 STD ,U++
        sta (rU)
        lda z:rB
        ldy #1
        sta (rU),y
        inc z:rU
        bne L38_
        inc z:rU+1
L38_:
        inc z:rU
        bne L39_
        inc z:rU+1
L39_:
        ; 6269 BRA loc_626D
        bra loc_626D
loc_626B:
        ; 626B LEAX <<2,X ; 숨긴 항목은 나머지 2바이트도 건너뛴다
        inc z:rX
        bne L40_
        inc z:rX+1
L40_:
        inc z:rX
        bne L41_
        inc z:rX+1
L41_:
loc_626D:
        ; 626D DEC <tmp_50
        dec a:tmp_50
        ; 626F BNE loc_625D ; 38항목 모두
        bne loc_625D
        ; 6271 LDA #$FC ; 남은 자리는 화면 밖으로
        lda #$FC
loc_6273:
        ; 6273 CMPU #$2888 ; 34개까지만 정리한다
        ldx z:rU+1
        cpx #$28
        bne L42_
        ldx z:rU
        cpx #$88
L42_:
        ; 6277 BCC loc_627F ; 다 정리했으면 끝
        bcs loc_627F
        ; 6279 STA <<1,U ; Y만 바꾼다
        ldy #1
        sta (rU),y
        ; 627B LEAU <<4,U
        tay
        clc
        lda z:rU
        adc #4
        sta z:rU
        bcc L43_
        inc z:rU+1
L43_:
        tya
        ; 627D BRA loc_6273
        bra loc_6273
loc_627F:
        ; 627F RTS
        rts

; ---- read_inputs: 입력 포트를 읽어 1 = 눌림으로 저장하고, 지난 값을 보관한다
; SYSTEM은 코인 판정을 위해 4프레임분을 보관한다.
read_inputs:
        ; 6280 LDA <in_system_old2 ; 3프레임 전 값
        lda a:in_system_old2
        ; 6282 STA <in_system_old3
        sta a:in_system_old3
        ; 6284 LDA <in_system_old ; 2프레임 전 값
        lda a:in_system_old
        ; 6286 STA <in_system_old2
        sta a:in_system_old2
        ; 6288 LDA <in_system ; 직전 값
        lda a:in_system
        ; 628A STA <in_system_old
        sta a:in_system_old
        ; 628C LDA <in_p1 ; P1, P2는 직전 값만
        lda a:in_p1
        ; 628E STA <in_p1_old
        sta a:in_p1_old
        ; 6290 LDA <in_p2
        lda a:in_p2
        ; 6292 STA <in_p2_old
        sta a:in_p2_old
        ; 6294 LDA IO_SYSTEM ; 코인, 서비스, START
        lda a:io_system
        ; 6297 COMA  ; 0 = 눌림을 뒤집는다
        eor #$FF
        ; 6298 STA <in_system
        sta a:in_system
        ; 629A LDA IO_P1 ; P1 조이스틱과 버튼
        lda a:io_p1
        ; 629D COMA
        eor #$FF
        ; 629E LDB IO_P2 ; P2 조이스틱과 버튼
        ldx a:io_p2
        stx z:rB
        ; 62A1 COMB
        tax
        lda z:rB
        eor #$FF
        sta z:rB
        sax
        ; 62A2 STD <in_p1 ; in_p1과 in_p2를 한 번에 저장
        sta a:in_p1
        ldx z:rB
        stx a:in_p1+1
        ; 62A4 RTS
        rts

; ---- coin_update: 코인 카운터를 움직이고 새로 들어온 코인을 크레딧으로 바꾼다
coin_update:
        ; 62A5 LDX #coin1_rec ; 코인 1 기록
        ldx #<(coin1_rec)
        stx z:rX
        ldx #>(coin1_rec)
        stx z:rX+1
        ; 62A8 LDU #$2000 ; 코인 카운터 1의 래치
        stz z:rU
        ldx #$20
        stx z:rU+1
        ; 62AB BSR coin_counter_step
        jsr coin_counter_step
        ; 62AD LEAX <<5,X ; 코인 2 기록으로 (+5바이트)
        tay
        clc
        lda z:rX
        adc #5
        sta z:rX
        bcc L44_
        inc z:rX+1
L44_:
        tya
        ; 62AF LDU #$2001 ; 코인 카운터 2의 래치
        ldx #$01
        stx z:rU
        ldx #$20
        stx z:rU+1
        ; 62B2 BSR coin_counter_step
        jsr coin_counter_step
        ; 62B4 BSR coin_edge ; 이번 프레임에 확정된 코인 비트
        jsr coin_edge
        ; 62B6 STB <tmp_50 ; 비트 0 코인 1, 1 코인 2, 2 서비스
        ldx z:rB
        stx a:tmp_50
        ; 62B8 BSR coin_credit ; 코인 1, 2, 서비스를 각각 처리
        jsr coin_credit
        ; 62BA RTS
        rts

; ---- coin_counter_step: 기계식 코인 카운터에 펄스를 보낸다
; X = 코인 기록, U = 래치 주소. 한 펄스는 60프레임이며 앞 30프레임만 켠다.
coin_counter_step:
        ; 62BB CLRA
        cla
        ; 62BC LDB <<2,X ; 진행 중인 펄스의 남은 시간
        tax
        ldy #2
        lda (rX),y
        sta z:rB
        sax
        ; 62BE BEQ loc_62CA ; 쉬는 중이면 다음 코인을 본다
        beq loc_62CA
        ; 62C0 DECB
        dec z:rB
        ; 62C1 STB <<2,X ; 1프레임 진행
        tax
        lda z:rB
        ldy #2
        sta (rX),y
        sax
        ; 62C3 CMPB #$1E ; 30프레임이 남으면
        ldx z:rB
        cpx #$1E
        ; 62C5 BNE loc_62D7
        bne loc_62D7
        ; 62C7 STA ,U ; 카운터를 끈다
        sta (rU)
        ; 62C9 RTS
        rts
loc_62CA:
        ; 62CA LDB ,X ; 아직 세지 않은 코인
        tax
        lda (rX)
        sta z:rB
        sax
        ; 62CC BEQ loc_62D7 ; 셀 코인이 없다
        beq loc_62D7
        ; 62CE DEC ,X ; 하나 꺼내어
        tax
        lda (rX)
        dec a
        sta (rX)
        sax
        ; 62D0 INCA
        inc a
        ; 62D1 STA ,U ; 카운터를 켠다
        sta (rU)
        ; 62D3 LDB #$3C ; 60프레임짜리 펄스
        ldx #$3C
        stx z:rB
        ; 62D5 STB <<2,X
        lda z:rB
        ldy #2
        sta (rX),y
loc_62D7:
        ; 62D7 RTS
        rts

; ---- coin_edge: 코인/서비스 스위치 판정. 돌려주는 값 B = 이번에 확정된 비트
; 앞의 두 프레임은 눌림, 최근 두 프레임은 떨어짐이어야 하므로 잡음과 길게 누름을 거른다.
coin_edge:
        ; 62D8 LDB <in_system ; 최근 두 프레임 중 한 번이라도 눌렸으면 제외
        ldx a:in_system
        stx z:rB
        ; 62DA ORB <in_system_old
        lda z:rB
        ora a:in_system_old
        sta z:rB
        ; 62DC COMB
        lda z:rB
        eor #$FF
        sta z:rB
        ; 62DD ANDB <in_system_old2 ; 그 전 두 프레임은 모두 눌려 있어야 한다
        lda z:rB
        and a:in_system_old2
        sta z:rB
        ; 62DF ANDB <in_system_old3 ; 연속 두 프레임 눌림을 확인
        lda z:rB
        and a:in_system_old3
        sta z:rB
        ; 62E1 ANDB #$07 ; 코인 1, 코인 2, 서비스만
        lda z:rB
        and #$07
        sta z:rB
        ; 62E3 BEQ loc_6312 ; 없으면 B = 0으로 끝낸다
        beq loc_6312
        ; 62E5 PSHS B
        ldx z:rB
        phx
        ; 62E7 TST <game_active ; 게임 중에는 코인 소리를 내지 않는다
        ldx a:game_active
        ; 62E9 BNE loc_62EE ; 게임 중이면 소리 생략
        bne loc_62EE
        ; 62EB JSR snd_coin ; 사운드 1 = 코인 소리 (데모 소리 설정과 무관)
        jsr far_s_snd_coin
loc_62EE:
        ; 62EE PULS B,PC ; 확정된 비트를 돌려준다
        plx
        stx z:rB
        rts

; ---- coin_credit: 확정된 코인마다 기록을 갱신한다. 서비스는 바로 1크레딧
coin_credit:
        ; 62F0 LDB <tmp_50
        ldx a:tmp_50
        stx z:rB
        ; 62F2 BITB #$01 ; 코인 1
        lda z:rB
        and #$01
        ; 62F4 BEQ loc_62FB
        beq loc_62FB
        ; 62F6 LDX #coin1_rec
        ldx #<(coin1_rec)
        stx z:rX
        ldx #>(coin1_rec)
        stx z:rX+1
        ; 62F9 BSR coin_accept ; 코인 1 기록에 반영
        jsr coin_accept
loc_62FB:
        ; 62FB LDB <tmp_50
        ldx a:tmp_50
        stx z:rB
        ; 62FD BITB #$02 ; 코인 2
        lda z:rB
        and #$02
        ; 62FF BEQ loc_6306
        beq loc_6306
        ; 6301 LDX #coin2_rec ; 코인 2 기록
        ldx #<(coin2_rec)
        stx z:rX
        ldx #>(coin2_rec)
        stx z:rX+1
        ; 6304 BSR coin_accept ; 코인 2 기록에 반영
        jsr coin_accept
loc_6306:
        ; 6306 LDB <tmp_50
        ldx a:tmp_50
        stx z:rB
        ; 6308 BITB #$04 ; 서비스 스위치
        lda z:rB
        and #$04
        ; 630A BEQ loc_6312
        beq loc_6312
        ; 630C INC <credits ; 1크레딧
        inc a:credits
        ; 630E BNE loc_6312
        bne loc_6312
        ; 6310 DEC <credits ; 255를 넘으면 되돌린다
        dec a:credits
loc_6312:
        ; 6312 RTS
        rts

; ---- coin_accept: 코인 한 개. X = 코인 기록
coin_accept:
        ; 6313 INC ,X ; 코인 카운터가 셀 몫
        lda (rX)
        inc a
        sta (rX)
        ; 6315 INC <<1,X ; 넣은 코인 수
        ldy #1
        lda (rX),y
        inc a
        sta (rX),y
        ; 6317 LDA <<1,X
        ldy #1
        lda (rX),y
        ; 6319 CMPA <<3,X ; 요금만큼 모였는가
        ldy #3
        cmp (rX),y
        ; 631B BNE loc_6312 ; 아직 모자라면 끝
        bne loc_6312
        ; 631D LDA <<4,X ; 지급 크레딧
        ldy #4
        lda (rX),y
        ; 631F ADDA <credits ; 가진 크레딧에 더한다
        clc
        adc a:credits
        ; 6321 BCS loc_6325 ; 255를 넘으면 더하지 않는다
        bcs loc_6325
        ; 6323 STA <credits
        sta a:credits
loc_6325:
        ; 6325 CLR <<1,X ; 다음 요금을 처음부터 센다
        ldy #1
        cla
        sta (rX),y
        ; 6327 RTS
        rts
