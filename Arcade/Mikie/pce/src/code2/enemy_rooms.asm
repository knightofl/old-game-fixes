; CODE2: 아케이드 코드 B25A - B348 를 옮긴 것(원본: src/main/enemy_rooms.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- shot_aim: 0단계. 주인공을 향한 속도 계산을 작업 $10에 맡긴다
shot_aim:
        ; B25A LDU <<4,X ; 던진 쪽
        ldy #4
        lda (rX),y
        sta z:rU+1
        iny
        lda (rX),y
        sta z:rU
        ; B25C LDY #obj0_on2 ; 목표 = 주인공의 두 번째 스프라이트
        ldx #<(obj0_on2)
        stx z:rY
        ldx #>(obj0_on2)
        stx z:rY+1
        ; B260 LDA aim_lock ; 다른 물건이 계산 중이면 기다린다
        lda a:aim_lock
        ; B263 BNE shot_aim_ret ; 차례를 기다린다
        bne shot_aim_ret
        ; B265 BSR aim_setup ; 두 점의 좌표와 거리 준비
        jsr aim_setup
        ; B267 LDD #$1000 ; 작업 $10 = 속도 계산
        stz z:rB
        lda #$10
        ; B26A STA <task_busy ; 끝나면 작업이 0으로 만든다
        sta a:task_busy
        ; B26C STA aim_lock ; 계산기 점유
        sta a:aim_lock
        ; B26F JSR post_task ; 배경 작업으로 계산
        jsr post_task
        ; B272 INC <<-$0E,X ; 계산 결과를 기다리는 단계로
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
        inc a
        sta (rP)
shot_aim_ret:
        ; B274 RTS
        rts

; ---- aim_setup: 던진 쪽 U와 목표 Y의 좌표를 조준 변수에 넣는다
; $310A/B = 출발점, $310C/D = 목표, $310E/F = 가로/세로 거리(어느 쪽이든 $80 이상이면 둘 다 절반), aim_shot = X
aim_setup:
        ; B275 LDA <<4,U ; 출발 X
        ldy #4
        lda (rU),y
        ; B277 STA aim_from_x ; 출발점 X 저장
        sta a:aim_from_x
        ; B27A SUBA <<4,Y ; 가로 거리의 절댓값
        sec
        ldy #4
        sbc (rY),y
        ; B27C BCC aim_setup_y
        bcs aim_setup_y
        ; B27E NEGA
        eor #$FF
        inc a
aim_setup_y:
        ; B27F LDB <<6,U ; 출발 Y
        tax
        ldy #6
        lda (rU),y
        sta z:rB
        sax
        ; B281 STB aim_from_y ; 출발점 Y 저장
        ldx z:rB
        stx a:aim_from_y
        ; B284 SUBB <<6,Y ; 세로 거리의 절댓값
        tax
        lda z:rB
        sec
        ldy #6
        sbc (rY),y
        sta z:rB
        sax
        ; B286 BCC aim_setup_scale_x
        bcs aim_setup_scale_x
        ; B288 NEGB
        tax
        lda z:rB
        eor #$FF
        inc a
        sta z:rB
        sax
aim_setup_scale_x:
        ; B289 CMPA #$80 ; 가로 거리가 너무 크면
        cmp #$80
        ; B28B BCS aim_setup_scale_y ; 세로 거리 검사로
        bcc aim_setup_scale_y
        ; B28D LSRA  ; 비율을 지키며 둘 다 절반
        lsr a
        ; B28E LSRB
        lsr z:rB
aim_setup_scale_y:
        ; B28F CMPB #$80 ; 세로 거리도 같은 처리
        ldx z:rB
        cpx #$80
        ; B291 BCS aim_setup_store
        bcc aim_setup_store
        ; B293 LSRA  ; 둘 다 절반
        lsr a
        ; B294 LSRB
        lsr z:rB
aim_setup_store:
        ; B295 STD aim_dx ; 가로, 세로 거리
        sta a:aim_dx
        ldx z:rB
        stx a:aim_dx+1
        ; B298 LDA <<4,Y ; 목표 좌표
        ldy #4
        lda (rY),y
        ; B29A LDB <<6,Y
        tax
        ldy #6
        lda (rY),y
        sta z:rB
        sax
        ; B29C STD aim_to_x
        sta a:aim_to_x
        ldx z:rB
        stx a:aim_to_x+1
        ; B29F STX aim_shot ; 속도를 받을 객체
        ldx z:rX
        stx a:aim_shot+1
        ldx z:rX+1
        stx a:aim_shot
        ; B2A2 RTS
        rts

; ---- volley_wait: 0단계. 조건이 맞으면 던질 학생을 찾는다
; 첫 바퀴에서는 $2000프레임이 지난 뒤에만, 그 뒤 바퀴에서는 주인공 Y가 $90보다 클 때도 던진다.
volley_wait:
        ; B2E6 LDA aim_lock ; 조준 계산기를 쓰는 중
        lda a:aim_lock
        ; B2E9 BNE volley_ret ; 다음 기회에
        beq *+5
        jmp volley_ret
        ; B2EB LDA <loops_done ; 첫 바퀴인가
        lda a:loops_done
        ; B2ED BEQ volley_first_round ; 첫 바퀴에는 시간 조건만 본다
        bne *+5
        jmp volley_first_round
        ; B2EF LDD room_timer ; 방에 머문 시간
        ldx a:room_timer+1
        stx z:rB
        lda a:room_timer
        ; B2F2 CMPD #$2000
        cmp #$20
        bne L516_
        ldx z:rB
        cpx #$00
L516_:
        ; B2F6 BHI volley_timed ; 오래 있었으면 주기적으로 공격
        beq L517_
        bcs volley_timed
L517_:
        ; B2F8 LDA obj0_y ; 주인공이 방 위쪽에 있는가
        lda a:obj0_y
        ; B2FB CMPA #$90
        cmp #$90
        ; B2FD BHI volley_high ; 거기 있으면 공격
        beq L518_
        bcs volley_high
L518_:
        ; B2FF RTS
        rts
volley_timed:
        ; B300 LDB <frame_lo
        ldx a:frame_lo
        stx z:rB
        ; B302 ANDB #$FF ; 256프레임마다 한 번
        lda z:rB
        and #$FF
        sta z:rB
        ; B304 BNE volley_ret ; 때가 아니다
        bne volley_ret
        ; B306 LDA obj0_y2 ; 목표 = 주인공의 두 번째 스프라이트 Y
        lda a:obj0_y2
        ; B309 BRA volley_target
        bra volley_target
volley_high:
        ; B30B LDA obj0_y
        lda a:obj0_y
        ; B30E ADDA #$30 ; 목표를 주인공보다 $30픽셀 위로 잡는다
        clc
        adc #$30
volley_target:
        ; B310 STA fly_target_y ; 가짜 객체의 Y 자리(volley_src + 6)
        sta a:fly_target_y
        ; B313 LDA obj0_x ; 목표 X = 주인공
        lda a:obj0_x
        ; B316 STA fly_target_x ; 가짜 객체의 X 자리(volley_src + 4)
        sta a:fly_target_x
        ; B319 LDU #obj2_on ; 객체 2-10 = 학생 아홉 명
        ldx #<(obj2_on)
        stx z:rU
        ldx #>(obj2_on)
        stx z:rU+1
        ; B31C LDB #$09
        ldx #$09
        stx z:rB
volley_find:
        ; B31E LDA ,U ; 없는 학생
        lda (rU)
        ; B320 BEQ volley_find_next
        beq volley_find_next
        ; B322 LDA <<3,U ; +3이 0이 아니면 던지지 않는다
        ldy #3
        lda (rU),y
        ; B324 BNE volley_find_next ; 던질 수 없는 학생
        bne volley_find_next
        ; B326 STU volley_src ; 던지는 학생
        ldx z:rU
        stx a:volley_src+1
        ldx z:rU+1
        stx a:volley_src
        ; B329 LDX #sub1_ix ; 첫 물건 칸
        ldx #<(sub1_ix)
        stx z:rX
        ldx #>(sub1_ix)
        stx z:rX+1
        ; B32C LDA #$02
        lda #$02
        ; B32E STA aim_lock ; 조준 계산기 점유
        sta a:aim_lock
        ; B331 STX aim_shot
        ldx z:rX
        stx a:aim_shot+1
        ldx z:rX+1
        stx a:aim_shot
        ; B334 INC volley_step ; 조준 단계로
        inc a:volley_step
volley_ret:
        ; B337 RTS
        rts
volley_find_next:
        ; B338 LEAU <$38,U ; 다음 학생
        tay
        clc
        lda z:rU
        adc #56
        sta z:rU
        bcc L519_
        inc z:rU+1
L519_:
        tya
        ; B33B DECB
        dec z:rB
        ; B33C BNE volley_find ; 아홉 명을 다 본다
        bne volley_find
        ; B33E RTS
        rts
volley_first_round:
        ; B33F LDD room_timer
        ldx a:room_timer+1
        stx z:rB
        lda a:room_timer
        ; B342 CMPD #$2000 ; 첫 바퀴는 $2000프레임이 지나야
        cmp #$20
        bne L520_
        ldx z:rB
        cpx #$00
L520_:
        ; B346 BHI volley_timed ; 주기적으로 공격
        beq L521_
        bcc *+5
        jmp volley_timed
L521_:
        ; B348 RTS
        rts
