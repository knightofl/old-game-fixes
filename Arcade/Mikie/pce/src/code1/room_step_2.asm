; CODE1: 아케이드 코드 C313 - C3F1 를 옮긴 것(원본: src/main/room_step.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- door_close_sound: 문(U)을 닫는 소리
door_close_sound:
        ; C313 LDA #$02 ; 2 = 닫기
        lda #$02
door_sound:
        ; C315 LDB ,U ; 문 번호
        tax
        lda (rU)
        sta z:rB
        sax
        ; C317 CMPB #$0A ; $0A(방 1)와
        ldx z:rB
        cpx #$0A
        ; C319 BEQ loc_C31F
        beq loc_C31F
        ; C31B CMPB #$12 ; $12(방 3)는 넓은 문
        ldx z:rB
        cpx #$12
        ; C31D BNE loc_C329
        bne loc_C329
loc_C31F:
        ; C31F CMPA #$01 ; 여는 중인가
        cmp #$01
        ; C321 BEQ loc_C326
        beq snd_wide_door_open
        ; C323 JMP snd_wide_door_close ; 넓은 문 닫기
        jmp snd_wide_door_close
loc_C329:
        ; C329 CMPA #$01 ; 여는 중인가
        cmp #$01
        ; C32B BEQ loc_C330
        beq snd_door_open
        ; C32D JMP snd_door_close ; 보통 문 닫기
        jmp snd_door_close

; ---- door_control: 문 앞에 선 주인공의 문 열기, 닫기, 나가기를 처리한다
; door_phase: 0 문 밖, 2 문 앞, 4 문을 지나감. 문 열기 버튼은 버튼 1(pad 비트 4)이다.
; 방 1, 3에서는 언제나, 나머지 방에서는 exit_open이 켜진 뒤에만 열 수 있다.
; +$1A(주인공) = 행선지 항목 주소 {새 방에서 추적자가 열고 들어올 문 번호, 방 번호, 입구 번호}. 첫 바이트 0 = 들어갈 수 없는 문.
door_control:
        ; C15A LDX #obj0_ix ; X = 주인공
        ldx #<(obj0_ix)
        stx z:rX
        ldx #>(obj0_ix)
        stx z:rX+1
        ; C15D LDA door_phase ; 문을 지나갔으면
        lda a:door_phase
        ; C160 CMPA #$04
        cmp #$04
        ; C162 LBEQ leave_room ; 다음 방으로
        bne *+5
        jmp leave_room
        ; C166 LDA <<-$0F,X ; 동작 2 중에는 문을 다루지 않는다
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
        ; C168 CMPA #$02
        cmp #$02
        ; C16A BEQ door_not_here ; 문 앞 처리 없이 끝
        beq door_not_here
        ; C16C JSR find_door ; 어느 문 앞에 있는가
        jsr find_door
        ; C16F BCC door_not_here ; 문 앞이 아니다
        bcc door_not_here
        ; C171 STY <<$0A,X ; 행선지 항목 기억
        lda z:rY+1
        ldy #10
        sta (rX),y
        lda z:rY
        iny
        sta (rX),y
        ; C174 STU <$14,X ; 문 영역 항목 기억
        lda z:rU+1
        ldy #20
        sta (rX),y
        lda z:rU
        iny
        sta (rX),y
        ; C177 LDA ,U ; 문 번호 (비트 7은 목록 끝 표시)
        lda (rU)
        ; C179 ANDA #$7F ; 문 번호만 남긴다
        and #$7F
        ; C17B DECA  ; 1부터이므로 하나 뺀다
        dec a
        ; C17C LDB #$08 ; 상태 기록은 문마다 8바이트
        ldx #$08
        stx z:rB
        ; C17E MUL
        jsr mul8
        ; C17F LDU #door_slots ; 문 상태 기록 표
        ldx #<(door_slots)
        stx z:rU
        ldx #>(door_slots)
        stx z:rU+1
        ; C182 LEAU D,U
        tax
        clc
        lda z:rB
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
        ; C184 CLR <<2,U ; 문 앞에 있는 동안은 자동으로 닫히지 않게 시간을 되돌린다
        ldy #2
        cla
        sta (rU),y
        ; C186 LDA door_phase ; find_door가 막 2로 해 두었으므로
        lda a:door_phase
        ; C189 CMPA #$02
        cmp #$02
        ; C18B BCC door_check ; 언제나 여기서 갈라진다
        bcs door_check
        ; C18D CMPA #$01 ; 아래 두 명령은 실행되지 않는 것으로 보인다
        cmp #$01
        ; C18F LBRA door_close_check ; 무조건 닫기 검사로
        jmp door_close_check
door_not_here:
        ; C192 JSR unblink_door ; 깜박이던 문의 색을 되돌린다
        jsr unblink_door
        ; C195 RTS
        rts
door_check:
        ; C196 LDB <<1,U ; 문이 열려 있는가
        ldy #1
        lda (rU),y
        sta z:rB
        ; C198 BNE door_is_open
        bne door_is_open
        ; C19A BRA door_is_closed ; 닫혀 있다
        bra door_is_closed
door_is_open:
        ; C19C LDA <<-$0F,X ; 박치기(동작 4) 중에는 들어가지 않는다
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
        ; C19E CMPA #$04
        cmp #$04
        ; C1A0 BEQ door_try_close
        beq door_try_close
        ; C1A2 LDY <<$0A,X ; 행선지 항목
        ldy #10
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        ; C1A5 LDA ,Y ; 들어갈 수 없는 문이면
        lda (rY)
        ; C1A7 BEQ door_try_close ; 건너뛴다
        beq door_try_close
        ; C1A9 LDA <stage ; 방 1과
        lda a:stage
        ; C1AB CMPA #$01
        cmp #$01
        ; C1AD BEQ door_walk_in ; 방 3은 언제나 드나들 수 있고
        beq door_walk_in
        ; C1AF CMPA #$03
        cmp #$03
        ; C1B1 BEQ door_walk_in
        beq door_walk_in
        ; C1B3 LDA exit_open ; 다른 방은 하트를 다 모아야 한다
        lda a:exit_open
        ; C1B6 BEQ door_try_close ; 출구가 아직 닫혀 있다
        beq door_try_close
door_walk_in:
        ; C1B8 LDA #$05 ; 동작 5 = 열린 문 안에서 걷기
        lda #$05
        ; C1BA STA <<-$0F,X ; 주인공 동작 5로
        tax
        clc
        lda z:rX
        adc #<(-15)
        sta z:rP
        lda z:rX+1
        adc #>(-15)
        sta z:rP+1
        txa
        sta (rP)
door_try_close:
        ; C1BC LDA door_phase ; 문 앞이면
        lda a:door_phase
        ; C1BF CMPA #$02
        cmp #$02
        ; C1C1 LBEQ door_close_check ; 버튼으로 닫을 수 있다
        bne *+5
        jmp door_close_check
        ; C1C5 RTS
        rts
door_is_closed:
        ; C1C6 LDA <stage ; 방 1과
        lda a:stage
        ; C1C8 CMPA #$01
        cmp #$01
        ; C1CA BEQ door_try_open ; 방 3은 바로 열 수 있다
        beq door_try_open
        ; C1CC CMPA #$03
        cmp #$03
        ; C1CE BEQ door_try_open
        beq door_try_open
        ; C1D0 LDA exit_open ; 다른 방은 출구가 열려야 한다
        lda a:exit_open
        ; C1D3 LBEQ loc_C279 ; 열 수 없는 문이면 끝
        bne *+5
        jmp loc_C279
        ; C1D7 LDA <stage ; 방 번호 비교의 결과는
        lda a:stage
        ; C1D9 CMPA #$00
        cmp #$00
        ; C1DB BEQ door_try_open ; 어느 쪽이든 다음 명령으로 가므로
        beq door_try_open
        ; C1DD CMPA #$02
        cmp #$02
        ; C1DF BNE door_try_open ; 쓸모가 없다
        bne door_try_open
door_try_open:
        ; C1E1 LDB <<1,U ; 이미 열렸으면 끝
        ldy #1
        lda (rU),y
        sta z:rB
        ; C1E3 LBNE loc_C279
        beq *+5
        jmp loc_C279
        ; C1E7 STU door_rec_ptr ; 지금 문을 기억
        ldx z:rU
        stx a:door_rec_ptr+1
        ldx z:rU+1
        stx a:door_rec_ptr
        ; C1EA JSR blink_door ; 열 수 있는 문이라고 깜박인다
        jsr blink_door
        ; C1ED LDA <<-$0F,X ; 박치기(동작 4) 중이거나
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
        ; C1EF CMPA #$04
        cmp #$04
        ; C1F1 LBEQ loc_C279
        bne *+5
        jmp loc_C279
        ; C1F5 CMPA #$02 ; 동작 2이면 열지 않는다
        cmp #$02
        ; C1F7 LBEQ loc_C279 ; 동작 2
        bne *+5
        jmp loc_C279
        ; C1FB LDB <pad_old ; 이번 프레임에 새로 눌린
        ldx a:pad_old
        stx z:rB
        ; C1FD COMB  ; 직전에 눌리지 않았고
        lda z:rB
        eor #$FF
        sta z:rB
        ; C1FE ANDB <pad ; 지금 눌린 비트
        lda z:rB
        and a:pad
        sta z:rB
        ; C200 ANDB #$10 ; 버튼 1
        lda z:rB
        and #$10
        sta z:rB
        ; C202 LBEQ loc_C279 ; 누르지 않았다
        bne *+5
        jmp loc_C279
        ; C206 JSR unblink_door ; 깜박임을 끄고
        jsr unblink_door
        ; C209 INC <<1,U ; 열림으로 표시
        ldy #1
        lda (rU),y
        inc a
        sta (rU),y
        ; C20B LDA ,U ; 그림 번호 0-21 = 열린 문
        lda (rU)
        ; C20D DECA
        dec a
        ; C20E PSHS U
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ; C210 JSR draw_door ; 문을 그린다
        jsr draw_door
        ; C213 PULS U
        plx
        stx z:rU+1
        plx
        stx z:rU
        ; C215 JSR door_open_sound ; 여는 소리
        jsr door_open_sound
        ; C218 LDY #obj1_ix ; 문 앞에 있던 적을 친다:
        ldx #<(obj1_ix)
        stx z:rY
        ldx #>(obj1_ix)
        stx z:rY+1
        ; C21C JSR door_hit_enemy ; obj1
        jsr door_hit_enemy
        ; C21F LDY #obj13_ix ; obj13
        ldx #<(obj13_ix)
        stx z:rY
        ldx #>(obj13_ix)
        stx z:rY+1
        ; C223 JSR door_hit_enemy ; (같은 검사)
        jsr door_hit_enemy
        ; C226 LDY #obj3_ix ; obj3
        ldx #<(obj3_ix)
        stx z:rY
        ldx #>(obj3_ix)
        stx z:rY+1
        ; C22A JSR door_hit_enemy ; 던지는 인물의 물건도 문에 튕긴다
        jsr door_hit_enemy
        ; C22D BRA loc_C279
        jmp loc_C279
door_close_check:
        ; C22F LDB <<1,U ; 닫혀 있으면 끝
        ldy #1
        lda (rU),y
        sta z:rB
        ; C231 BEQ loc_C279
        bne *+5
        jmp loc_C279
        ; C233 STU door_rec_ptr ; 지금 문을 기억
        ldx z:rU
        stx a:door_rec_ptr+1
        ldx z:rU+1
        stx a:door_rec_ptr
        ; C236 JSR blink_door ; 깜박인다
        jsr blink_door
        ; C239 LDA <<-$0F,X ; 박치기(동작 4) 중이면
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
        ; C23B CMPA #$04
        cmp #$04
        ; C23D BEQ loc_C279 ; 닫지 않는다
        bne *+5
        jmp loc_C279
        ; C23F LDB <pad_old ; 새로 눌린
        ldx a:pad_old
        stx z:rB
        ; C241 COMB  ; 직전에 눌리지 않았고
        lda z:rB
        eor #$FF
        sta z:rB
        ; C242 ANDB <pad ; 지금 눌린 비트
        lda z:rB
        and a:pad
        sta z:rB
        ; C244 ANDB #$10 ; 버튼 1
        lda z:rB
        and #$10
        sta z:rB
        ; C246 BEQ loc_C279
        beq loc_C279
        ; C248 JSR unblink_door ; 깜박임을 끄고
        jsr unblink_door
        ; C24B LDA <<-$0F,X ; 넘어지는 중(동작 6)이면 닫지 않는다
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
        ; C24D CMPA #$06
        cmp #$06
        ; C24F BEQ loc_C279
        beq loc_C279
        ; C251 CLR <<-$0F,X ; 걷기 상태로
        tax
        clc
        lda z:rX
        adc #<(-15)
        sta z:rP
        lda z:rX+1
        adc #>(-15)
        sta z:rP+1
        txa
        cla
        sta (rP)
        ; C253 CLR <<1,U ; 닫힘으로 표시
        ldy #1
        cla
        sta (rU),y
        ; C255 LDA ,U ; 문 번호
        lda (rU)
        ; C257 DECA
        dec a
        ; C258 ADDA #$16 ; 그림 번호 22-43 = 닫힌 문
        clc
        adc #$16
        ; C25A PSHS U
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ; C25C JSR draw_door ; 문을 그린다
        jsr draw_door
        ; C25F LDY #obj1_ix ; 닫히는 문도 앞에 있던 적을 친다
        ldx #<(obj1_ix)
        stx z:rY
        ldx #>(obj1_ix)
        stx z:rY+1
        ; C263 JSR door_hit_enemy ; obj1
        jsr door_hit_enemy
        ; C266 LDY #obj13_ix ; obj13
        ldx #<(obj13_ix)
        stx z:rY
        ldx #>(obj13_ix)
        stx z:rY+1
        ; C26A JSR door_hit_enemy ; 같은 검사
        jsr door_hit_enemy
        ; C26D LDY #obj3_ix ; obj3
        ldx #<(obj3_ix)
        stx z:rY
        ldx #>(obj3_ix)
        stx z:rY+1
        ; C271 JSR door_hit_enemy
        jsr door_hit_enemy
        ; C274 PULS U
        plx
        stx z:rU+1
        plx
        stx z:rU
        ; C276 JSR door_close_sound ; 닫는 소리
        jsr door_close_sound
loc_C279:
        ; C279 RTS
        rts

; ---- door_hit_enemy: 여닫는 문 앞에 적(Y)이 있으면 문으로 쳐서 600점을 준다
; 문 번호 3 이상이고 $0A, $12가 아닌 문(복도의 보통 문)만 해당한다. +$19 = 1로 하면 door_hit 루틴들이 적을 날려 보낸다.
; 적이 문턱보다 0-$10픽셀 위에 있고 X가 문의 왼쪽 - 8에서 오른쪽 사이면 맞는다.
door_hit_enemy:
        ; C27A LDX #obj0_ix ; X = 주인공
        ldx #<(obj0_ix)
        stx z:rX
        ldx #>(obj0_ix)
        stx z:rX+1
        ; C27D LDA <<-$10,Y ; 적이 없으면 끝
        tax
        clc
        lda z:rY
        adc #<(-16)
        sta z:rP
        lda z:rY+1
        adc #>(-16)
        sta z:rP+1
        txa
        lda (rP)
        ; C27F BEQ loc_C279
        beq loc_C279
        ; C281 LDA <<-$0F,X ; 주인공이 동작 2이면 끝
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
        ; C283 CMPA #$02
        cmp #$02
        ; C285 BEQ loc_C279
        beq loc_C279
        ; C287 LDA <<9,Y ; 이미 맞은 적이면 끝
        ldy #9
        lda (rY),y
        ; C289 BNE loc_C279
        bne loc_C279
        ; C28B LDU <$14,X ; 문 영역 {번호, Y, X 왼쪽, X 오른쪽}
        ldy #20
        lda (rX),y
        sta z:rU+1
        iny
        lda (rX),y
        sta z:rU
        ; C28E LDA ,U ; 문 번호
        lda (rU)
        ; C290 ANDA #$7F
        and #$7F
        ; C292 CMPA #$03 ; 1, 2번은 방의 출구
        cmp #$03
        ; C294 BCS loc_C30E
        bcs *+5
        jmp loc_C30E
        ; C296 CMPA #$0A ; $0A와
        cmp #$0A
        ; C298 BEQ loc_C30E
        bne *+5
        jmp loc_C30E
        ; C29A CMPA #$12 ; $12는 넓은 문
        cmp #$12
        ; C29C BEQ loc_C30E
        bne *+5
        jmp loc_C30E
        ; C29E LDA <<-$0A,Y ; 적이 주인공보다
        tax
        clc
        lda z:rY
        adc #<(-10)
        sta z:rP
        lda z:rY+1
        adc #>(-10)
        sta z:rP+1
        txa
        lda (rP)
        ; C2A0 SUBA <<-$0A,X ; 적과 주인공의 높이 차
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        sec
        sbc (rP)
        ; C2A2 BCS loc_C30E ; 아래에 있거나
        bcs *+5
        jmp loc_C30E
        ; C2A4 CMPA #$10 ; $10픽셀보다 위면 빗나감
        cmp #$10
        ; C2A6 BHI loc_C30E
        beq L591_
        bcc *+5
        jmp loc_C30E
L591_:
        ; C2A8 LDA <<-$0C,Y ; 문의 오른쪽 끝
        tax
        clc
        lda z:rY
        adc #<(-12)
        sta z:rP
        lda z:rY+1
        adc #>(-12)
        sta z:rP+1
        txa
        lda (rP)
        ; C2AA CMPA <<3,U ; 문 오른쪽 끝보다 오른쪽이면 빗나감
        ldy #3
        cmp (rU),y
        ; C2AC BHI loc_C30E
        beq L592_
        bcc *+5
        jmp loc_C30E
L592_:
        ; C2AE ADDA #$08 ; 문의 왼쪽 끝은 8픽셀 여유
        clc
        adc #$08
        ; C2B0 CMPA <<2,U ; 문 왼쪽 끝보다 왼쪽이면 빗나감
        ldy #2
        cmp (rU),y
        ; C2B2 BCS loc_C30E
        bcs *+5
        jmp loc_C30E
        ; C2B4 LDA <<-$0F,Y ; 쓰러져 있던(상태 $0A) 적이면
        tax
        clc
        lda z:rY
        adc #<(-15)
        sta z:rP
        lda z:rY+1
        adc #>(-15)
        sta z:rP+1
        txa
        lda (rP)
        ; C2B6 CMPA #$0A
        cmp #$0A
        ; C2B8 BNE door_hit_mark ; 먼저 일으켜 세운다
        beq *+5
        jmp door_hit_mark
        ; C2BA PSHS U,Y,X
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ; C2BC TFR Y,X ; X = 적
        ldx z:rY
        stx z:rX
        ldx z:rY+1
        stx z:rX+1
        ; C2BE LDU door_rec_ptr ; 문의 상태
        ldx a:door_rec_ptr+1
        stx z:rU
        ldx a:door_rec_ptr
        stx z:rU+1
        ; C2C1 CLRB  ; 열리면 오른쪽(0)
        stz z:rB
        ; C2C2 LDA <<1,U
        ldy #1
        lda (rU),y
        ; C2C4 BNE loc_C2C8
        bne loc_C2C8
        ; C2C6 LDB #$02 ; 닫히면 왼쪽(2)
        ldx #$02
        stx z:rB
loc_C2C8:
        ; C2C8 STB <<-3,X ; 적이 보는 방향
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; C2CA LDA <<-$0C,X ; 두 번째 스프라이트를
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
        ; C2CC STA <$1C,X
        ldy #28
        sta (rX),y
        ; C2CF LDA <<-$0A,X ; 다시 몸 위에 맞춘다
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
        ; C2D1 ADDA #$10
        clc
        adc #$10
        ; C2D3 STA <$1E,X
        ldy #30
        sta (rX),y
        ; C2D6 LDU #anim_teacher ; obj1의 걷기 애니메이션
        ldx #<(anim_teacher)
        stx z:rU
        ldx #>(anim_teacher)
        stx z:rU+1
        ; C2D9 CMPX #obj1_ix ; obj1인가
        ldx z:rX+1
        cpx #>(obj1_ix)
        bne L593_
        ldx z:rX
        cpx #<(obj1_ix)
L593_:
        ; C2DC BEQ door_hit_anim
        beq door_hit_anim
        ; C2DE LDU #anim_actor3 ; obj13과 obj3은 다른 표
        ldx #<(anim_actor3)
        stx z:rU
        ldx #>(anim_actor3)
        stx z:rU+1
door_hit_anim:
        ; C2E1 JSR anim_set ; 방향에 맞는 걷기로
        jsr far_s_anim_set
        ; C2E4 JSR set_dir_velocity ; 방향에 맞는 속도
        jsr far_s_set_dir_velocity
        ; C2E7 PULS X,Y,U
        plx
        stx z:rX+1
        plx
        stx z:rX
        plx
        stx z:rY+1
        plx
        stx z:rY
door_hit_mark:
        ; C2E9 LDA #$01 ; 문에 맞았다는 표시
        lda #$01
        ; C2EB STA <<9,Y
        ldy #9
        sta (rY),y
        ; C2ED LDU door_rec_ptr ; 지금 문
        ldx a:door_rec_ptr+1
        stx z:rU
        ldx a:door_rec_ptr
        stx z:rU+1
        ; C2F0 LDA <<1,U ; 열리는 문이면 오른쪽, 닫히는 문이면 왼쪽으로 날아간다
        ldy #1
        lda (rU),y
        ; C2F2 STA <$13,Y ; 날아갈 방향으로 쓰인다 ($C756)
        ldy #19
        sta (rY),y
        ; C2F5 LDA <<7,Y ; 걷던 가로 방향을 뒤집는다
        ldy #7
        lda (rY),y
        ; C2F7 COMA  ; 1은 2로, 2는 1로
        eor #$FF
        ; C2F8 ANDA #$03
        and #$03
        ; C2FA STA <<7,Y ; 마지막 가로 방향과
        ldy #7
        sta (rY),y
        ; C2FC STA <<8,Y ; 지금 방향
        ldy #8
        sta (rY),y
        ; C2FE LDA <<-$0C,Y ; 점수 글자는
        tax
        clc
        lda z:rY
        adc #<(-12)
        sta z:rP
        lda z:rY+1
        adc #>(-12)
        sta z:rP+1
        txa
        lda (rP)
        ; C300 LDB <<-$0A,Y
        tax
        clc
        lda z:rY
        adc #<(-10)
        sta z:rP
        lda z:rY+1
        adc #>(-10)
        sta z:rP+1
        txa
        tax
        lda (rP)
        sta z:rB
        sax
        ; C302 ADDB #$28 ; 적보다 $28픽셀 위
        tax
        lda z:rB
        clc
        adc #$28
        sta z:rB
        sax
        ; C304 TFR D,U
        ldx z:rB
        stx z:rU
        sta z:rU+1
        ; C306 LDA #$02 ; 점수 종류 2 = 600점
        lda #$02
        ; C308 JSR award_points ; 점수를 더하고 글자를 띄운다
        jsr award_points
        ; C30B JMP snd_door_hit ; 문에 맞는 소리
        jmp snd_door_hit
loc_C30E:
        ; C30E RTS
        rts

; ---- leave_room: 문을 지나갔을 때 다음 방과 추적자의 등장 시각을 정한다
; chase_delay = 추적자와의 거리(가로 + 세로, 최소 $60). 멀리 떼어 놓을수록 다음 방에 늦게 따라온다.
; 거리를 재는 상대는 obj0 + $70 = obj2인데 다음 방에 따라오는 것은 obj1이다. obj1까지의 간격은 $38이므로 원작의 실수일 수 있다(?).
; 이 방의 첫 방문이면 남은 던질 물건 수에 따라 보너스를 준다. 끝나면 game_state = 5(다음 방 준비).
leave_room:
        ; C333 CLR <enter_step ; 추적자 등장 단계를 처음으로
        stz a:enter_step
        ; C335 LDA <$60,X ; obj2가 있는가
        ldy #96
        lda (rX),y
        ; C338 BEQ loc_C354
        beq loc_C354
        ; C33A LDA <<-$0C,X ; 가로 거리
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
        ; C33C SUBA <$64,X ; obj2의 X
        sec
        ldy #100
        sbc (rX),y
        ; C33F BCC loc_C342
        bcs loc_C342
        ; C341 NEGA  ; 절댓값
        eor #$FF
        inc a
loc_C342:
        ; C342 STA <chase_delay ; 가로 거리 보관
        sta a:chase_delay
        ; C344 LDA <<-$0A,X ; 세로 거리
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
        ; C346 SUBA <$66,X ; obj2의 Y
        sec
        ldy #102
        sbc (rX),y
        ; C349 BCC loc_C34C
        bcs loc_C34C
        ; C34B NEGA  ; 절댓값
        eor #$FF
        inc a
loc_C34C:
        ; C34C ADDA <chase_delay ; 두 거리의 합
        clc
        adc a:chase_delay
        ; C34E BCC leave_min_delay
        bcc leave_min_delay
        ; C350 LDA #$FF ; 넘치면 $FF
        lda #$FF
        ; C352 BRA leave_min_delay
        bra leave_min_delay
loc_C354:
        ; C354 LDA #$80 ; 상대가 없으면 $80
        lda #$80
leave_min_delay:
        ; C356 CMPA #$60 ; 최소 $60프레임
        cmp #$60
        ; C358 BHI loc_C35C
        beq L594_
        bcs loc_C35C
L594_:
        ; C35A LDA #$60
        lda #$60
loc_C35C:
        ; C35C STA <chase_delay ; 다음 방에서 추적자가 나올 때까지
        sta a:chase_delay
        ; C35E LDA <stage ; 이 방의 방문 횟수를 찾는다
        lda a:stage
        ; C360 BNE loc_C366
        bne loc_C366
        ; C362 LDA <visits_room0 ; 방 0
        lda a:visits_room0
        ; C364 BRA leave_first_visit
        bra leave_first_visit
loc_C366:
        ; C366 CMPA #$04
        cmp #$04
        ; C368 BNE loc_C36E
        bne loc_C36E
        ; C36A LDA <visits_stage4 ; 방 4
        lda a:visits_stage4
        ; C36C BRA leave_first_visit
        bra leave_first_visit
loc_C36E:
        ; C36E CMPA #$05
        cmp #$05
        ; C370 BNE loc_C376
        bne loc_C376
        ; C372 LDA <visits_room5 ; 방 5
        lda a:visits_room5
        ; C374 BRA leave_first_visit
        bra leave_first_visit
loc_C376:
        ; C376 CMPA #$02
        cmp #$02
        ; C378 BNE leave_next_room
        bne leave_next_room
        ; C37A LDA <visits_stage2 ; 방 2
        lda a:visits_stage2
        ; C37C BRA leave_first_visit
        bra leave_first_visit
leave_first_visit:
        ; C37E CMPA #$01 ; 첫 방문인가
        cmp #$01
        ; C380 BNE leave_next_room
        bne leave_next_room
        ; C382 CLR intro_bonus_cnt ; 다음 방에서 남은 보너스를 세게 한다
        stz a:intro_bonus_cnt
        ; C385 LDA item_stock0 ; 남은 던질 물건 세 자리의 합
        lda a:item_stock0
        ; C388 ADDA item_stock1 ; 두 번째 자리
        clc
        adc a:item_stock1
        ; C38B ADDA item_stock2 ; 세 번째 자리
        clc
        adc a:item_stock2
        ; C38E BEQ leave_next_room ; 하나도 없으면 보너스 없음
        beq leave_next_room
        ; C390 LDU #stock_bonus_tbl ; 남은 수별 점수 표
        ldx #<(stock_bonus_tbl)
        stx z:rU
        ldx #>(stock_bonus_tbl)
        stx z:rU+1
        ; C393 DECA  ; 1개부터 시작
        dec a
        ; C394 LDB A,U
        tay
        lda (rU),y
        sta z:rB
        ; C396 LDA #$04 ; 작업 4 = 점수 더하기
        lda #$04
        ; C398 JSR post_task ; 점수 요청
        jsr far_s_post_task
leave_next_room:
        ; C39B LDU <<$0A,X ; 행선지 항목에서
        ldy #10
        lda (rX),y
        sta z:rU+1
        iny
        lda (rX),y
        sta z:rU
        ; C39D LDD <<1,U ; 다음 방 번호와 입구 번호
        ldy #2
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; C39F STD <stage
        sta a:stage
        ldx z:rB
        stx a:stage+1
        ; C3A1 LDA #$05 ; 다음 방 준비 단계로
        lda #$05
        ; C3A3 STA <game_state
        sta a:game_state
        ; C3A5 PSHS U
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ; C3A7 LDX #obj0_on
        ldx #<(obj0_on)
        stx z:rX
        ldx #>(obj0_on)
        stx z:rX+1
        ; C3AA LDA <entry_pos ; 입구 번호
        lda a:entry_pos
        ; C3AC ANDA #$0F ; 입구 번호 0-15
        and #$0F
        ; C3AE LDU #door_front_pos ; 입구별 좌표 표 (Y, X)
        ldx #<(door_front_pos)
        stx z:rU
        ldx #>(door_front_pos)
        stx z:rU+1
        ; C3B1 LSLA
        asl a
        ; C3B2 LEAU A,U
        clx
        tay
        bpl L595_
        dex
L595_:
        clc
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
        ; C3B4 LDD ,U ; A = Y, B = X
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; C3B6 STB <entry_x ; 추적자가 나타날 X
        ldx z:rB
        stx a:entry_x
        ; C3B8 ADDA #$08 ; 문턱보다 8픽셀 위에서 내려온다
        clc
        adc #$08
        ; C3BA STA <entry_y ; 추적자가 나타날 Y
        sta a:entry_y
        ; C3BC LDY #entry_seg_r1 ; 방 1의 구간 번호 표
        ldx #<(entry_seg_r1)
        stx z:rY
        ldx #>(entry_seg_r1)
        stx z:rY+1
        ; C3C0 LDA <stage ; 다음 방이 방 1인가
        lda a:stage
        ; C3C2 CMPA #$01
        cmp #$01
        ; C3C4 BEQ leave_seg
        beq leave_seg
        ; C3C6 LDY #entry_seg_r3 ; 방 3의 구간 번호 표
        ldx #<(entry_seg_r3)
        stx z:rY
        ldx #>(entry_seg_r3)
        stx z:rY+1
        ; C3CA CMPA #$03 ; 다음 방이 방 3인가
        cmp #$03
        ; C3CC BEQ leave_seg
        beq leave_seg
        ; C3CE CLR <entry_zone ; 다른 방은 구간이 없다
        stz a:entry_zone
        ; C3D0 BRA leave_done
        bra leave_done
leave_seg:
        ; C3D2 LDA ,U ; 입구의 높이로 구간을 정한다
        lda (rU)
        ; C3D4 CMPA #$98 ; Y $98 이상: 위층
        cmp #$98
        ; C3D6 BCS loc_C3DC
        bcc loc_C3DC
        ; C3D8 LDA ,Y ; 위층의 구간
        lda (rY)
        ; C3DA BRA leave_seg_set
        bra leave_seg_set
loc_C3DC:
        ; C3DC CMPA #$50 ; Y $50 이상: 가운데층
        cmp #$50
        ; C3DE BCS loc_C3E4
        bcc loc_C3E4
        ; C3E0 LDA <<1,Y ; 가운데층의 구간
        ldy #1
        lda (rY),y
        ; C3E2 BRA leave_seg_set
        bra leave_seg_set
loc_C3E4:
        ; C3E4 LDA <<2,Y ; 그 아래: 아래층
        ldy #2
        lda (rY),y
leave_seg_set:
        ; C3E6 STA <entry_zone ; 추적자의 시작 구간
        sta a:entry_zone
leave_done:
        ; C3E8 PULS U
        plx
        stx z:rU+1
        plx
        stx z:rU
        ; C3EA LDA ,U ; 추적자가 열고 들어올 문
        lda (rU)
        ; C3EC STA <entry_door_no
        sta a:entry_door_no
        ; C3EE CLR door_phase ; 문 상태를 처음으로
        stz a:door_phase
        ; C3F1 RTS
        rts
