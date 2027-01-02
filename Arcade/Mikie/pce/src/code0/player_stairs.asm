; CODE0: 아케이드 코드 8099 - 8322 를 옮긴 것(원본: src/main/player_stairs.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- player_stairs_room1: 방 1에서 주인공을 구간별 이동으로 움직인다
;
; 방 1과 3은 층이 셋인 구조다. 객체의 +2(구간 번호)가 지금 있는 층이나 계단을 나타낸다.
; 층마다 좁은 길이 두 줄이라 y는 위쪽 줄과 아래쪽 줄 두 값에 달라붙는다.
; 방 1($DA2D): 0 가운데 층, 1 층과 계단 사이의 세로 길, 2 위쪽 계단, 3 층계참, 4 아래쪽 계단, 5 아래층, 6 위층.
; 방 3($DA3B): 0 위층, 1 층과 계단 사이의 세로 길, 2 위쪽 계단, 3 층계참, 4 아래쪽 계단, 5 가운데 층, 6 아래층.
; 번호가 커질수록 계단을 내려간다. 6번은 계단과 이어지지 않아 문으로만 드나든다.
player_stairs_room1:
        ; 8099 JSR turn_player_on_stairs ; 입력에 맞춰 방향을 바꾼다. C = 1이면 바뀜
        jsr turn_player_on_stairs
        ; 809C BCC loc_80A9 ; 그대로면 애니메이션도 그대로
        bcc loc_80A9
        ; 809E CMPX #$2C10 ; 효과 없는 비교 (지워진 코드의 흔적)
        ldx z:rX+1
        cpx #$2C
        bne L260_
        ldx z:rX
        cpx #$10
L260_:
        ; 80A1 BNE loc_80A3
        bne loc_80A3
loc_80A3:
        ; 80A3 LDU #anim_player ; 주인공의 걷는 모습
        ldx #<(anim_player)
        stx z:rU
        ldx #>(anim_player)
        stx z:rU+1
        ; 80A6 JSR anim_set ; 새 방향의 애니메이션
        jsr anim_set
loc_80A9:
        ; 80A9 LDB <pad ; B = 방향 입력
        ldx a:pad
        stx z:rB
        ; 80AB ANDB #$0F
        lda z:rB
        and #$0F
        sta z:rB

; ---- stairs_room1_move: 방 1의 구간 표로 객체 X를 움직인다 (추격자도 쓴다, B = 방향 입력)
stairs_room1_move:
        ; 80AD LDY #room1_segment_tbl ; 방 1의 구간별 루틴
        ldx #<(room1_segment_tbl)
        stx z:rY
        ldx #>(room1_segment_tbl)
        stx z:rY+1
        ; 80B1 JMP loc_8303
        bra loc_8303

; ---- player_stairs_room3: 방 3에서 주인공을 구간별 이동으로 움직인다. 구간의 뜻은 player_stairs_room1의 설명에 있다.
player_stairs_room3:
        ; 82EC BSR turn_player_on_stairs ; 입력에 맞춰 방향을 바꾼다
        jsr turn_player_on_stairs
        ; 82EE BCC loc_82FB ; 그대로면 애니메이션도 그대로
        bcc loc_82FB
        ; 82F0 CMPX #$2C10 ; 효과 없는 비교
        ldx z:rX+1
        cpx #$2C
        bne L265_
        ldx z:rX
        cpx #$10
L265_:
        ; 82F3 BNE loc_82F5
        bne loc_82F5
loc_82F5:
        ; 82F5 LDU #anim_player ; 주인공의 걷는 모습
        ldx #<(anim_player)
        stx z:rU
        ldx #>(anim_player)
        stx z:rU+1
        ; 82F8 JSR anim_set
        jsr anim_set
loc_82FB:
        ; 82FB LDB <pad ; B = 방향 입력
        ldx a:pad
        stx z:rB
        ; 82FD ANDB #$0F
        lda z:rB
        and #$0F
        sta z:rB

; ---- stairs_room3_move: 방 3의 구간 표로 객체 X를 움직인다 (추격자도 쓴다, B = 방향 입력)
stairs_room3_move:
        ; 82FF LDY #room3_segment_tbl ; 방 3의 구간별 루틴
        ldx #<(room3_segment_tbl)
        stx z:rY
        ldx #>(room3_segment_tbl)
        stx z:rY+1
loc_8303:
        ; 8303 PSHS B ; 입력을 나중에 다시 본다
        ldx z:rB
        phx
        ; 8305 LDA <<-$0E,X ; +2 = 구간 번호
        tax
        clc
        lda z:rX
        adc #<(-14)
        sta z:rP
        lda z:rX+1
        adc #>(-14)
        sta z:rP+1
        txa
        lda (rP)
        ; 8307 LSLA  ; 2바이트 포인터 색인
        asl a
        ; 8308 JSR [A,Y] ; 구간 루틴이 좌표와 구간 번호를 바꾼다
        clc
        adc z:rY
        sec
        sbc #$2D
        tax
        jsr JT_8308
        ; 830A LDA <<-$0C,X ; 둘째 스프라이트를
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
        ; 830C STA <$1C,X ; 같은 x에
        ldy #28
        sta (rX),y
        ; 830F LDA <<-$0A,X ; 첫째 스프라이트의 y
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
        ; 8311 ADDA #$10 ; 16픽셀 위에 맞춘다
        clc
        adc #$10
        ; 8313 STA <$1E,X
        ldy #30
        sta (rX),y
        ; 8316 LDB ,S+ ; 입력이 있었을 때만
        plx
        stx z:rT
        ldy z:rT
        sty z:rB
        ldx z:rB
        ; 8318 BEQ loc_8322
        beq loc_8322
        ; 831A JSR anim_step ; 걷는 그림을 진행
        jsr anim_step
        ; 831D CMPX #$2C10 ; 효과 없는 비교
        ldx z:rX+1
        cpx #$2C
        bne L266_
        ldx z:rX
        cpx #$10
L266_:
        ; 8320 BNE loc_8322
        bne loc_8322
loc_8322:
        ; 8322 RTS
        rts
