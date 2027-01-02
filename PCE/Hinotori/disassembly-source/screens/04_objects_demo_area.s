; =============================================================================================
; 객체 B 부품, 데모 재생, 구역 정보와 재시작, 부팅 로고, 객체 갱신
; screens/main.s가 읽는 조각. 줄 끝 주석 = 원본 뱅크:주소, 원본 Z80 명령, 설명. 읽는 법은 README.md.
; =============================================================================================

.segment "SCRCODE"

; ---- fill_zero_stride   원본 1:6150  (원본 파일 2150h)
; 일정한 간격으로 떨어진 바이트 B개를 0으로 지운다. 객체 배열의 첫 바이트(사용 표시)를 지우는 데 쓴다.
; 입력: HL = 시작, DE = 간격, B = 개수. 파괴: A, B, HL, F
; 호출: spawn_state_clear, 뱅크 2 player_init_from_restart_point
z_fill_zero_stride:
    cla                             ; 1:6150 xor a
z_L_6151:
    sta (zHL0)                      ; 1:6151 ld (hl),a                          현재 칸을 비운다
    clc                             ; 1:6152 add hl,de                          다음 칸
    sax
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    sax
    dec zB0                         ; 1:6153 djnz L_6151
    bne z_L_6151
    rts                             ; 1:6155 ret

; z_fill_zero_stride_x = 원본 1:6150 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_fill_zero_stride_x:
    cla                             ; 1:6150 xor a

; z_L_6151_x = 원본 1:6151 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_6151_x:
    sta (zHL1)                      ; 1:6151 ld (hl),a                          현재 칸을 비운다
    clc                             ; 1:6152 add hl,de                          다음 칸
    sax
    lda zL1
    adc zE1
    sta zL1
    lda zH1
    adc zD1
    sta zH1
    sax
    dec zB1                         ; 1:6153 djnz L_6151
    bne z_L_6151_x
    rts                             ; 1:6155 ret

; ---- obj_b_load_part   원본 1:6160  (원본 파일 2160h)
; 객체 B의 첫 그림 조각(파트 0, +20h~+27h)을 원본 기록에서 채운다.
; 파트 8바이트: 종류(bit7 = 그리기 요청), dY, dX, 높이, 폭, 원본 그림 Y, 원본 그림 X, 보조값
; 입력: IX = 객체, DE = 원본 7바이트. 출력: HL = 객체+28h(다음 파트), DE = 원본+8. 파괴: A, BC, F
; 호출: 뱅크 2·3·6의 objB_init_xx. 이어서 obj_b_load_next_part와 obj_b_list_terminate를 쓴다.
z_obj_b_load_part:
    ldx zIX+1                       ; 1:6160 push ix
    phx
    ldx zIX
    phx
    plx                             ; 1:6162 pop hl
    stx zL0
    plx
    stx zH0
    smb5 zL0                        ; 1:6163 set 5,l                            L의 bit5를 켜서 +20h로
    ldx zL0                         ; 1:6165 ex de,hl                           HL = 원본, DE = 파트 0
    ldy zE0
    stx zE0
    sty zL0
    ldx zH0
    ldy zD0
    stx zD0
    sty zH0
    lda (zHL0)                      ; 1:6166 ldi                                +20h 종류(bit7 = 그리기 요청)
    sta (zDE0)
    inc zL0
    bne m1_6166l
    inc zH0
m1_6166l:
    inc zE0
    bne m1_6166e
    inc zD0
m1_6166e:
    ldx zC0
    bne m1_6166c
    dec zB0
m1_6166c:
    dec zC0
    lda (zHL0)                      ; 1:6168 ldi                                +21h 객체 기준 Y 오프셋
    sta (zDE0)
    inc zL0
    bne m1_6168l
    inc zH0
m1_6168l:
    inc zE0
    bne m1_6168e
    inc zD0
m1_6168e:
    ldx zC0
    bne m1_6168c
    dec zB0
m1_6168c:
    dec zC0
    lda (zHL0)                      ; 1:616A ldi                                +22h 객체 기준 X 오프셋
    sta (zDE0)
    inc zL0
    bne m1_616Al
    inc zH0
m1_616Al:
    inc zE0
    bne m1_616Ae
    inc zD0
m1_616Ae:
    ldx zC0
    bne m1_616Ac
    dec zB0
m1_616Ac:
    dec zC0
    lda (zHL0)                      ; 1:616C ldi                                +23h 높이
    sta (zDE0)
    inc zL0
    bne m1_616Cl
    inc zH0
m1_616Cl:
    inc zE0
    bne m1_616Ce
    inc zD0
m1_616Ce:
    ldx zC0
    bne m1_616Cc
    dec zB0
m1_616Cc:
    dec zC0
    lda (zHL0)                      ; 1:616E ldi                                +24h 폭
    sta (zDE0)
    inc zL0
    bne m1_616El
    inc zH0
m1_616El:
    inc zE0
    bne m1_616Ee
    inc zD0
m1_616Ee:
    ldx zC0
    bne m1_616Ec
    dec zB0
m1_616Ec:
    dec zC0
    lda (zHL0)                      ; 1:6170 ldi                                +25h 원본 그림의 Y
    sta (zDE0)
    inc zL0
    bne m1_6170l
    inc zH0
m1_6170l:
    inc zE0
    bne m1_6170e
    inc zD0
m1_6170e:
    ldx zC0
    bne m1_6170c
    dec zB0
m1_6170c:
    dec zC0
    lda (zHL0)                      ; 1:6172 ldi                                +26h 원본 그림의 X
    sta (zDE0)
    inc zL0
    bne m1_6172l
    inc zH0
m1_6172l:
    inc zE0
    bne m1_6172e
    inc zD0
m1_6172e:
    ldx zC0
    bne m1_6172c
    dec zB0
m1_6172c:
    dec zC0
    cla                             ; 1:6174 xor a
    sta (zDE0)                      ; 1:6175 ld (de),a                          +27h 보조값 = 0
    inc zL0                         ; 1:6176 inc hl                             원본도 8바이트로 맞춰 건너뛴다
    bne m1_6176
    inc zH0
m1_6176:
    inc zE0                         ; 1:6177 inc e
    ldx zE0                         ; 1:6178 ex de,hl                           HL = 다음 파트 자리로 되돌려 준다
    stx zL0
    ldx zD0
    stx zH0
    rts                             ; 1:6179 ret

; ---- obj_b_load_next_part   원본 1:61A3  (원본 파일 21A3h)
; 객체 B의 다음 그림 조각 하나를 8바이트 그대로 복사한다.
; 입력: HL = 대상(앞 호출이 돌려준 주소), DE = 원본. 출력: HL, DE 모두 +8. 파괴: BC, F
; 원본 기록이 7바이트인 곳에서는 +7에 바로 뒤 자료의 첫 바이트가 들어간다.
; 호출: 뱅크 2·3·6의 objB_init_xx
z_obj_b_load_next_part:
    ldx zL0                         ; 1:61A3 ex de,hl                           HL = 원본, DE = 파트
    ldy zE0
    stx zE0
    sty zL0
    ldx zH0
    ldy zD0
    stx zD0
    sty zH0
    lda (zHL0)                      ; 1:61A4 ldi                                종류(bit7 = 그리기 요청)
    sta (zDE0)
    inc zL0
    bne m1_61A4l
    inc zH0
m1_61A4l:
    inc zE0
    bne m1_61A4e
    inc zD0
m1_61A4e:
    ldx zC0
    bne m1_61A4c
    dec zB0
m1_61A4c:
    dec zC0
    lda (zHL0)                      ; 1:61A6 ldi                                Y 오프셋
    sta (zDE0)
    inc zL0
    bne m1_61A6l
    inc zH0
m1_61A6l:
    inc zE0
    bne m1_61A6e
    inc zD0
m1_61A6e:
    ldx zC0
    bne m1_61A6c
    dec zB0
m1_61A6c:
    dec zC0
    lda (zHL0)                      ; 1:61A8 ldi                                X 오프셋
    sta (zDE0)
    inc zL0
    bne m1_61A8l
    inc zH0
m1_61A8l:
    inc zE0
    bne m1_61A8e
    inc zD0
m1_61A8e:
    ldx zC0
    bne m1_61A8c
    dec zB0
m1_61A8c:
    dec zC0
    lda (zHL0)                      ; 1:61AA ldi                                높이
    sta (zDE0)
    inc zL0
    bne m1_61AAl
    inc zH0
m1_61AAl:
    inc zE0
    bne m1_61AAe
    inc zD0
m1_61AAe:
    ldx zC0
    bne m1_61AAc
    dec zB0
m1_61AAc:
    dec zC0
    lda (zHL0)                      ; 1:61AC ldi                                폭
    sta (zDE0)
    inc zL0
    bne m1_61ACl
    inc zH0
m1_61ACl:
    inc zE0
    bne m1_61ACe
    inc zD0
m1_61ACe:
    ldx zC0
    bne m1_61ACc
    dec zB0
m1_61ACc:
    dec zC0
    lda (zHL0)                      ; 1:61AE ldi                                원본 그림의 Y
    sta (zDE0)
    inc zL0
    bne m1_61AEl
    inc zH0
m1_61AEl:
    inc zE0
    bne m1_61AEe
    inc zD0
m1_61AEe:
    ldx zC0
    bne m1_61AEc
    dec zB0
m1_61AEc:
    dec zC0
    lda (zHL0)                      ; 1:61B0 ldi                                원본 그림의 X
    sta (zDE0)
    inc zL0
    bne m1_61B0l
    inc zH0
m1_61B0l:
    inc zE0
    bne m1_61B0e
    inc zD0
m1_61B0e:
    ldx zC0
    bne m1_61B0c
    dec zB0
m1_61B0c:
    dec zC0
    lda (zHL0)                      ; 1:61B2 ldi                                보조값(배경 저장 칸 번호로 다시 쓰임)
    sta (zDE0)
    inc zL0
    bne m1_61B2l
    inc zH0
m1_61B2l:
    inc zE0
    bne m1_61B2e
    inc zD0
m1_61B2e:
    ldx zC0
    bne m1_61B2c
    dec zB0
m1_61B2c:
    dec zC0
    ldx zE0                         ; 1:61B4 ex de,hl                           HL = 다음 파트 자리
    stx zL0
    ldx zD0
    stx zH0
    rts                             ; 1:61B5 ret

; ---- objB_flush_pending_parts   원본 1:623C  (원본 파일 223Ch)
; 그리기를 미룬 파트 가운데 화면 안에 다 들어온 것을 그리게 한다.
; 입력: IX = 객체, +46h = 대기 비트(bit7~4 = 파트 0~3)
; 출력: carry = 1이면 이번 틱에 대기 파트가 있었음(부른 쪽은 이때 나머지 처리를 미루기도 한다). 파괴: A, C, F
; 호출: 뱅크 2·3·6의 객체 B 갱신 루틴(objB_upd_xx)
z_objB_flush_pending_parts:
    ldy #$46                        ; 1:623C ld c,(ix+046h)                     +46h = 그리기를 기다리는 파트
    lda (zIX),y
    sta zC0
    lda zC0                         ; 1:623F ld a,c
                                    ; 1:6240 or a
    bne r1_6241                     ; 1:6241 ret z                              없으면 carry = 0으로 끝
    rts
r1_6241:
    tst #$80,zC0                    ; 1:6242 bit 7,c                            파트 0 대기
    beq r1_6244                     ; 1:6244 call nz,objB_part0_flush_if_visible
    jsr z_objB_part0_flush_if_visible
r1_6244:
    tst #$40,zC0                    ; 1:6247 bit 6,c                            파트 1 대기
    beq r1_6249                     ; 1:6249 call nz,objB_part1_flush_if_visible
    jsr z_objB_part1_flush_if_visible
r1_6249:
    tst #$20,zC0                    ; 1:624C bit 5,c                            파트 2 대기
    beq r1_624E                     ; 1:624E call nz,objB_part2_flush_if_visible
    jsr z_objB_part2_flush_if_visible
r1_624E:
    tst #$10,zC0                    ; 1:6251 bit 4,c                            파트 3 대기
    beq r1_6253                     ; 1:6253 call nz,objB_part3_flush_if_visible
    jsr z_objB_part3_flush_if_visible
r1_6253:
                                    ; 1:6256 scf                                carry = 1: 대기 파트가 있었다
    rts                             ; 1:6257 ret

; ---- objB_part0_flush_if_visible   원본 1:6258  (원본 파일 2258h)
; 파트 0이 그릴 수 있는 높이에 있으면 그리기를 요청하고 대기 비트를 지운다.
; 조건: 아래 끝 < D0h, 위 끝이 -20h 이상 C8h 미만(8비트 계산). 아니면 다음 틱에 다시 본다.
; 입력: IX = 객체. 파괴: A, F
z_objB_part0_flush_if_visible:
    ldy #$03                        ; 1:6258 ld a,(ix+003h)                     객체 Y
    lda (zIX),y
    ldy #$21                        ; 1:625B add a,(ix+021h)                    + 파트 dY
    clc
    adc (zIX),y
    ldy #$23                        ; 1:625E add a,(ix+023h)                    + 파트 높이 = 아래 끝
    clc
    adc (zIX),y
    cmp #$D0                        ; 1:6261 cp 0d0h                            아래 끝이 D0h 이상이면
                                    ; 1:6263 ccf                                carry = 1로 바꾸어
    bcc r1_6264                     ; 1:6264 ret c                              아직 그리지 않는다
    rts
r1_6264:
    sec                             ; 1:6265 sub (ix+023h)                      높이를 빼서 위 끝으로
    sbc (zIX),y
    clc                             ; 1:6268 add a,020h                         위로 20h까지 벗어난 위치를 0~1Fh로 옮긴다
    adc #$20
    cmp #$E8                        ; 1:626A cp 0e8h                            위 끝이 C8h~DFh이면
                                    ; 1:626C ccf
    bcc r1_626D                     ; 1:626D ret c                              그리지 않는다
    rts
r1_626D:
    ldy #$20                        ; 1:626E set 7,(ix+020h)                    파트 0에 그리기 요청
    lda (zIX),y
    ora #$80
    sta (zIX),y
    ldy #$46                        ; 1:6272 res 7,(ix+046h)                    대기 비트 해제
    lda (zIX),y
    and #$7F
    sta (zIX),y
    rts                             ; 1:6276 ret

; ---- objB_part1_flush_if_visible   원본 1:6277  (원본 파일 2277h)
; 파트 1(+28h)에 대해 objB_part0_flush_if_visible과 같은 일을 한다. 대기 비트는 bit6이다.
z_objB_part1_flush_if_visible:
    ldy #$03                        ; 1:6277 ld a,(ix+003h)                     객체 Y
    lda (zIX),y
    ldy #$29                        ; 1:627A add a,(ix+029h)                    + 파트 dY
    clc
    adc (zIX),y
    ldy #$2B                        ; 1:627D add a,(ix+02bh)                    + 파트 높이 = 아래 끝
    clc
    adc (zIX),y
    cmp #$D0                        ; 1:6280 cp 0d0h                            아래 끝이 D0h 이상이면
                                    ; 1:6282 ccf
    bcc r1_6283                     ; 1:6283 ret c                              아직 그리지 않는다
    rts
r1_6283:
    sec                             ; 1:6284 sub (ix+02bh)                      높이를 빼서 위 끝으로
    sbc (zIX),y
    clc                             ; 1:6287 add a,020h                         위로 20h까지 벗어난 위치도 허용
    adc #$20
    cmp #$E8                        ; 1:6289 cp 0e8h                            위 끝이 C8h~DFh이면
                                    ; 1:628B ccf
    bcc r1_628C                     ; 1:628C ret c                              그리지 않는다
    rts
r1_628C:
    ldy #$28                        ; 1:628D set 7,(ix+028h)                    파트 1에 그리기 요청
    lda (zIX),y
    ora #$80
    sta (zIX),y
    ldy #$46                        ; 1:6291 res 6,(ix+046h)                    대기 비트 해제
    lda (zIX),y
    and #$BF
    sta (zIX),y
    rts                             ; 1:6295 ret

; ---- objB_part2_flush_if_visible   원본 1:6296  (원본 파일 2296h)
; 파트 2(+30h)에 대해 objB_part0_flush_if_visible과 같은 일을 한다. 대기 비트는 bit5이다.
z_objB_part2_flush_if_visible:
    ldy #$03                        ; 1:6296 ld a,(ix+003h)                     객체 Y
    lda (zIX),y
    ldy #$31                        ; 1:6299 add a,(ix+031h)                    + 파트 dY
    clc
    adc (zIX),y
    ldy #$33                        ; 1:629C add a,(ix+033h)                    + 파트 높이 = 아래 끝
    clc
    adc (zIX),y
    cmp #$D0                        ; 1:629F cp 0d0h                            아래 끝이 D0h 이상이면
                                    ; 1:62A1 ccf
    bcc r1_62A2                     ; 1:62A2 ret c                              아직 그리지 않는다
    rts
r1_62A2:
    sec                             ; 1:62A3 sub (ix+033h)                      높이를 빼서 위 끝으로
    sbc (zIX),y
    clc                             ; 1:62A6 add a,020h                         위로 20h까지 벗어난 위치도 허용
    adc #$20
    cmp #$E8                        ; 1:62A8 cp 0e8h                            위 끝이 C8h~DFh이면
                                    ; 1:62AA ccf
    bcc r1_62AB                     ; 1:62AB ret c                              그리지 않는다
    rts
r1_62AB:
    ldy #$30                        ; 1:62AC set 7,(ix+030h)                    파트 2에 그리기 요청
    lda (zIX),y
    ora #$80
    sta (zIX),y
    ldy #$46                        ; 1:62B0 res 5,(ix+046h)                    대기 비트 해제
    lda (zIX),y
    and #$DF
    sta (zIX),y
    rts                             ; 1:62B4 ret

; ---- objB_part3_flush_if_visible   원본 1:62B5  (원본 파일 22B5h)
; 파트 3(+38h)에 대해 objB_part0_flush_if_visible과 같은 일을 한다. 대기 비트는 bit4이다.
z_objB_part3_flush_if_visible:
    ldy #$03                        ; 1:62B5 ld a,(ix+003h)                     객체 Y
    lda (zIX),y
    ldy #$39                        ; 1:62B8 add a,(ix+039h)                    + 파트 dY
    clc
    adc (zIX),y
    ldy #$3B                        ; 1:62BB add a,(ix+03bh)                    + 파트 높이 = 아래 끝
    clc
    adc (zIX),y
    cmp #$D0                        ; 1:62BE cp 0d0h                            아래 끝이 D0h 이상이면
                                    ; 1:62C0 ccf
    bcc r1_62C1                     ; 1:62C1 ret c                              아직 그리지 않는다
    rts
r1_62C1:
    sec                             ; 1:62C2 sub (ix+03bh)                      높이를 빼서 위 끝으로
    sbc (zIX),y
    clc                             ; 1:62C5 add a,020h                         위로 20h까지 벗어난 위치도 허용
    adc #$20
    cmp #$E8                        ; 1:62C7 cp 0e8h                            위 끝이 C8h~DFh이면
                                    ; 1:62C9 ccf
    bcc r1_62CA                     ; 1:62CA ret c                              그리지 않는다
    rts
r1_62CA:
    ldy #$38                        ; 1:62CB set 7,(ix+038h)                    파트 3에 그리기 요청
    lda (zIX),y
    ora #$80
    sta (zIX),y
    ldy #$46                        ; 1:62CF res 4,(ix+046h)                    대기 비트 해제
    lda (zIX),y
    and #$EF
    sta (zIX),y
    rts                             ; 1:62D3 ret

; ---- demo_start   원본 1:6333  (원본 파일 2333h)
; 다음 데모를 시작한다. 데모 번호에 맞는 지역·위치·무기·아이템을 넣고 지역을 적재한다.
; 호출: 뱅크 0 L_4339(상태 2의 초기화 단계). 파괴: 모든 일반 레지스터
; 시작 기록은 올리기 전 번호로 고르고, 입력 자료와 자막은 올린 뒤의 g_demo_index로 고른다.
; 그래서 처음 재생하는 데모는 시작 기록 0과 입력 자료 1을 쓰고, 셋째는 기록 2와 입력 자료 0을 쓴다.
z_demo_start:
    ldx #<g_flags                   ; 1:6333 ld hl,g_flags
    stx zL0
    ldx #>g_flags
    stx zH0
    lda (zHL0)                      ; 1:6336 set 0,(hl)                         데모 재생 중 표시
    ora #$01
    sta (zHL0)
    cla                             ; 1:6338 xor a
    sta g_demo_caption_flag         ; 1:6339 ld (g_demo_caption_flag),a         자막 대기 표시 해제
    jsr z_init_new_game_vars        ; 1:633C call init_new_game_vars            새 게임 변수 초기화(C155h부터 지움. 데모 번호는 남는다)
    ldx #<g_demo_index              ; 1:633F ld hl,g_demo_index
    stx zL0
    ldx #>g_demo_index
    stx zH0
    lda (zHL0)                      ; 1:6342 ld a,(hl)                          이번 시작 기록 번호(0~2)
    sax                             ; 1:6343 inc (hl)                           다음 번호로
    lda (zHL0)
    inc a
    sta (zHL0)
    sax
    cmp #$02                        ; 1:6344 cp 002h                            이번이 0이나 1이면 올린 번호 그대로
    bcc z_L_634A                    ; 1:6346 jr c,L_634A
    sax                             ; 1:6348 ld (hl),000h                       2 다음은 0으로 돌아간다
    cla
    sta (zHL0)
    sax
z_L_634A:
    sta zB0                         ; 1:634A ld b,a                             기록 하나 = 5바이트
    asl a                           ; 1:634B add a,a
    asl a                           ; 1:634C add a,a                            번호 x 4
    clc                             ; 1:634D add a,b                            번호 x 5
    adc zB0
    ldx #<(d_tbl_demo_start_records) ; 1:634E ld hl,tbl_demo_start_records
    stx zL0
    ldx #>(d_tbl_demo_start_records)
    stx zH0
    jsr z_add_hl_a                  ; 1:6351 call add_hl_a                      HL = 시작 기록
    lda (zHL0)                      ; 1:6354 ld a,(hl)                          +0 지역 번호
    sta g_restart_area              ; 1:6355 ld (g_restart_area),a              재시작 지역과
    sta g_area                      ; 1:6358 ld (g_area),a                      현재 지역에 모두 쓴다
    ldx zH0                         ; 1:635B push hl
    phx
    ldx zL0
    phx
    jsr z_area_info_lookup          ; 1:635C call area_info_lookup              지역의 스테이지·그룹·열을 찾아
    jsr z_area_info_store           ; 1:635F call area_info_store               전역 변수에 저장
    plx                             ; 1:6362 pop hl
    stx zL0
    plx
    stx zH0
    inc zL0                         ; 1:6363 inc hl
    bne m1_6363
    inc zH0
m1_6363:
    lda (zHL0)                      ; 1:6364 ld e,(hl)                          +1 스크롤 위치(1바이트)
    sta zE0
    stz zD0                         ; 1:6365 ld d,000h
    ldx zE0                         ; 1:6367 ld (g_restart_pos),de              재시작 위치로
    stx g_restart_pos
    ldx zD0
    stx g_restart_pos+1
    inc zL0                         ; 1:636B inc hl
    bne m1_636B
    inc zH0
m1_636B:
    lda (zHL0)                      ; 1:636C ld a,(hl)                          +2 무기 번호
    sta g_weapon                    ; 1:636D ld (g_weapon),a
    lda g_demo_index                ; 1:6370 ld a,(g_demo_index)                올린 번호가 0이면 셋째 데모
                                    ; 1:6373 and a
    beq z_L_6382                    ; 1:6374 jr z,L_6382                        셋째는 아이템을 표에서 읽지 않는다
    inc zL0                         ; 1:6376 inc hl
    bne m1_6376
    inc zH0
m1_6376:
    lda (zHL0)                      ; 1:6377 ld a,(hl)                          +3 이동 속도 단계
    sta g_item_speed_lv             ; 1:6378 ld (g_item_speed_lv),a
    inc zL0                         ; 1:637B inc hl
    bne m1_637B
    inc zH0
m1_637B:
    lda (zHL0)                      ; 1:637C ld a,(hl)                          +4 지역 지도 사용 횟수
    sta g_area_map_uses             ; 1:637D ld (g_area_map_uses),a
    bra z_L_638F                    ; 1:6380 jr L_638F

; 셋째 데모: 아이템 보유 칸 전체를 01h로 채운다(효과 아이템, 영목, 구슬을 모두 가진 상태).
z_L_6382:
    ldx #<g_item_speed_lv           ; 1:6382 ld hl,g_item_speed_lv              아이템 01h의 칸부터
    stx zL0
    ldx #>g_item_speed_lv
    stx zH0
    ldx #<g_item_speed_lv_1         ; 1:6385 ld de,g_item_speed_lv_1
    stx zE0
    ldx #>g_item_speed_lv_1
    stx zD0
    lda #$01                        ; 1:6388 ld (hl),001h                       첫 바이트를 01h로
    sta (zHL0)
    ldx #<$009F                     ; 1:638A ld bc,0009fh                       A0h바이트: C850h~C8EFh
    stx zC0
    stz zB0
    jsr n_ldir0                     ; 1:638D ldir                               겹쳐 복사하여 채운다

; 공통 마무리: 사격 능력을 최대로 하고 지역을 적재한 뒤 데모 입력과 난수를 처음 상태로 맞춘다.
z_L_638F:
    jsr z_demo_give_full_shot_power ; 1:638F call demo_give_full_shot_power     자원·사격 단계·자동 연사 설정
    jsr q_play_area_setup           ; 1:6392 call play_area_setup               지도, 타일, 객체, 음악을 준비하고 화면을 켠다
    stz zL0                         ; 1:6395 ld hl,00100h                       C10Dh = 0(입력 기록 번호), C10Eh = 1(남은 틱)
    ldx #>$0100
    stx zH0
    ldx zL0                         ; 1:6398 ld (g_demo_record_no),hl           첫 틱에 바로 기록 1을 읽게 된다
    stx g_demo_record_no
    ldx zH0
    stx g_demo_record_no+1
    cla                             ; 1:639B xor a
    sta g_demo_caption_index        ; 1:639C ld (g_demo_caption_index),a        첫 자막부터
    stz zL0                         ; 1:639F ld hl,00000h                       난수 카운터를 고정해 데모가 매번 같게 진행되도록 한다(추정)
    stz zH0
    ldx zL0                         ; 1:63A2 ld (g_rnd_counter),hl
    stx g_rnd_counter
    ldx zH0
    stx g_rnd_counter+1
    cla                             ; 1:63A5 xor a
    sta g_rnd_value                 ; 1:63A6 ld (g_rnd_value),a                 난수값도 0
    inc a                           ; 1:63A9 inc a
    sta g_play_active               ; 1:63AA ld (g_play_active),a               플레이 중으로 표시
    rts                             ; 1:63AD ret

; ---- demo_give_full_shot_power   원본 1:63BB  (원본 파일 23BBh)
; 데모용으로 자원 40, 사격 단계 3, 자동 연사를 준다.
; 호출: demo_start. shot_power_apply로 이어진다.
; 사격 단계 3은 표의 끝을 넘어 다음 루틴의 첫 2바이트(06h, 00h)를 읽으므로 탄 수 6, 수명값 0이 된다.
z_demo_give_full_shot_power:
    lda #$28                        ; 1:63BB ld a,028h                          구입용 자원 40개
    sta g_powerup_currency          ; 1:63BD ld (g_powerup_currency),a
    lda #$03                        ; 1:63C0 ld a,003h                          사격 단계 3
    sta g_shot_power                ; 1:63C2 ld (g_shot_power),a
    sta g_cheat_autofire            ; 1:63C5 ld (g_cheat_autofire),a            0이 아니면 자동 연사
    jmp z_shot_power_apply          ; 1:63C8 jp shot_power_apply                단계에 맞는 탄 수와 수명을 적용

; ---- demo_play_update   원본 1:63CB  (원본 파일 23CBh)
; 데모 중의 한 틱을 진행한다. 끝내기 전 대기 중이면 화면을 멈춘 채 둔다.
; 호출: 뱅크 0 state02_demo
z_demo_play_update:
    lda g_demo_end_wait             ; 1:63CB ld a,(g_demo_end_wait)             데모 끝 대기 중인가
                                    ; 1:63CE or a
    beq r1_63CF                     ; 1:63CF ret nz                             대기 중이면 게임을 진행하지 않는다
    rts
r1_63CF:
    lda #$7F                        ; 1:63D0 ld a,07fh                          매 틱 피격 허용 횟수를 7Fh로 되돌려
    sta g_player_hp                 ; 1:63D2 ld (g_player_hp),a                 적에 닿아도 죽지 않게 한다
    jsr q_play_update               ; 1:63D5 call play_update                   일반 플레이와 같은 처리
    rts                             ; 1:63D8 ret

; ---- demo_input_step   원본 1:63D9  (원본 파일 23D9h)
; 데모의 입력을 한 틱 만든다. 끝 대기 중이면 대기 카운터를 줄이고 다 되면 데모를 끝낸다.
; 호출: 뱅크 0 main_tick(g_flags bit0 = 1일 때 실제 입력 대신), 뱅크 2의 F4·F5 지도 화면
z_demo_input_step:
    ldx #<g_demo_end_wait           ; 1:63D9 ld hl,g_demo_end_wait              끝내기 전 대기 카운터
    stx zL0
    ldx #>g_demo_end_wait
    stx zH0
    lda (zHL0)                      ; 1:63DC ld a,(hl)
                                    ; 1:63DD or a
    beq z_L_63EB                    ; 1:63DE jr z,L_63EB                        대기 중이 아니면 입력 자료를 읽는다
    lda (zHL0)                      ; 1:63E0 dec (hl)                           대기 카운터 - 1
    dec a
    sta (zHL0)
    beq z_L_6422                    ; 1:63E1 jr z,L_6422                        다 되었으면 데모 종료
    cla                             ; 1:63E3 xor a
    sta g_fkey123_pressed           ; 1:63E4 ld (g_fkey123_pressed),a           대기 중에는 기능 키 입력 없음
    sta g_row7_pressed              ; 1:63E7 ld (g_row7_pressed),a              F4·F5 등의 입력도 없음
    rts                             ; 1:63EA ret
z_L_63EB:
                                    ; 1:63EB ld a,00eh                          데모 입력 자료가 있는 뱅크 14
                                    ; 1:63ED call set_bank_8000                 8000h 창에 매핑
    jsr z_demo_input_read           ; 1:63F0 call demo_input_read               이번 틱의 입력을 만든다
    rts                             ; 1:63F3 jp map_banks_1_2_C10C              6000h·8000h·A000h 창을 원래 뱅크로 되돌린다

; 데모를 끝낸다. 플레이 중 표시와 데모 표시를 지우면 상태 2가 다음 상태로 넘어간다.
z_L_6422:
    cla                             ; 1:6422 xor a
    sta g_play_active               ; 1:6423 ld (g_play_active),a               플레이 끝
    ldx #<g_flags                   ; 1:6426 ld hl,g_flags
    stx zL0
    ldx #>g_flags
    stx zH0
    lda (zHL0)                      ; 1:6429 res 0,(hl)                         데모 표시 해제: 다음 틱부터 실제 입력을 읽음
    and #$FE
    sta (zHL0)
    rts                             ; 1:642B ret

; ---- demo_input_read   원본 1:63F6  (원본 파일 23F6h)
; 데모 입력 자료에서 이번 틱의 입력을 읽는다. 자료는 {입력, 지속 틱} 2바이트 기록의 나열이다.
; 입력 값: 00h~7Fh 방향·버튼, 80h~FDh 기능 키, FEh 자막 표시, FFh 데모 끝
; 기록 번호(C10Dh)는 0에서 시작해 읽기 전에 1을 더하므로 0번 기록은 건너뛴다. 번호는 8비트라 255 다음은 0이다.
; 출력: g_input_pressed/held 또는 기능 키 변수. 파괴: 모든 일반 레지스터. 조건: 8000h 창에 뱅크 14
z_demo_input_read:
    cla                             ; 1:63F6 xor a                              기능 키 입력을 먼저 지운다
    sta g_fkey123_pressed           ; 1:63F7 ld (g_fkey123_pressed),a
    sta g_row7_pressed              ; 1:63FA ld (g_row7_pressed),a              F4·F5 쪽도 지운다
    ldx #<g_countdown               ; 1:63FD ld hl,g_countdown                  현재 기록의 남은 틱(C10Eh)
    stx zL0
    ldx #>g_countdown
    stx zH0
    lda (zHL0)                      ; 1:6400 dec (hl)
    dec a
    sta (zHL0)
    bne z_L_640A                    ; 1:6401 jr nz,L_640A                       남았으면 같은 기록을 계속 쓴다
    ldx zL0                         ; 1:6403 dec hl                             HL = C10Dh, 기록 번호
    bne m1_6403
    dec zH0
m1_6403:
    dec zL0
    lda (zHL0)                      ; 1:6404 inc (hl)                           다음 기록으로
    inc a
    sta (zHL0)
    jsr z_demo_stream_get_record    ; 1:6405 call demo_stream_get_record        E = 입력, D = 지속 틱
    inc zL0                         ; 1:6408 inc hl                             HL = C10Eh, 남은 틱
    bne m1_6408
    inc zH0
m1_6408:
    lda zD0                         ; 1:6409 ld (hl),d                          새 기록의 지속 틱을 넣는다
    sta (zHL0)
z_L_640A:
    ldx zL0                         ; 1:640A dec hl                             HL = C10Dh, 기록 번호
    bne m1_640A
    dec zH0
m1_640A:
    dec zL0
    jsr z_demo_stream_get_record    ; 1:640B call demo_stream_get_record        현재 기록을 읽는다
    lda zE0                         ; 1:640E ld a,e                             입력 바이트
    bit #$80                        ; 1:640F bit 7,a                            bit7 = 0이면 보통 입력
    bne *+5                         ; 1:6411 jp z,input_update_from_a           눌림 상태와 새로 눌림을 갱신하고 끝
    jmp z_input_update_from_a
    cmp #$FE                        ; 1:6414 cp 0feh                            80h~FDh인가
    bcc z_L_6443                    ; 1:6416 jr c,L_6443                        그렇다면 기능 키
    cmp #$FF                        ; 1:6418 cp 0ffh                            FFh인가
    bne z_L_6454                    ; 1:641A jr nz,L_6454                       FEh면 자막 표시
    lda #$0F                        ; 1:641C ld a,00fh                          FFh: 데모 끝. 15번 기다린다
    sta g_demo_end_wait             ; 1:641E ld (g_demo_end_wait),a             대기 카운터 시작
    rts                             ; 1:6421 ret

; demo_input_read에서 이어지는 기능 키 기록 처리. bit4~2 = F3~F1, bit1~0 = F5·F4
; 예: 88h = F2, 81h = F4, 90h = F3, 82h = F5
z_L_6443:
    and #$7F                        ; 1:6443 res 7,a                            기능 키 표시 bit7을 뺀다
    sta zB0                         ; 1:6445 ld b,a
    and #$1C                        ; 1:6446 and 01ch                           bit4~2만 남겨
    lsr a                           ; 1:6448 rrca                               bit2~0으로 내린다
    bcc m1_6448
    ora #$80
m1_6448:
    lsr a                           ; 1:6449 rrca
    bcc m1_6449
    ora #$80
m1_6449:
    sta g_fkey123_pressed           ; 1:644A ld (g_fkey123_pressed),a           새로 눌린 키: bit0 F1, bit1 F2, bit2 F3
    lda zB0                         ; 1:644D ld a,b
    and #$03                        ; 1:644E and 003h                           나머지 두 비트: bit0 F4, bit1 F5
    sta g_row7_pressed              ; 1:6450 ld (g_row7_pressed),a              상태 2가 보고 해당 화면을 연다
    rts                             ; 1:6453 ret

; demo_input_read에서 이어지는 자막 기록(FEh) 처리. 자막을 보여 주고 타일 그림을 다시 올린다.
; 자막 위치 기록은 3바이트: 자막 번호, 화면 X, 화면 Y(뱅크 14, 데모별로 나열)
z_L_6454:
    lda #$2E                        ; 1:6454 ld a,02eh                          자막 표시음
    jsr sound_request               ; 1:6456 call sound_request
    lda g_demo_index                ; 1:6459 ld a,(g_demo_index)
    ldx #<(d_tbl_demo_caption_pos_ptr) ; 1:645C ld de,tbl_demo_caption_pos_ptr     데모별 자막 위치 목록(뱅크 14가 아직 8000h에 있음)
    stx zE0
    ldx #>(d_tbl_demo_caption_pos_ptr)
    stx zD0
    jsr z_read_word_table_de        ; 1:645F call read_word_table_de            DE = 이 데모의 목록
    ldx #<g_demo_caption_index      ; 1:6462 ld hl,g_demo_caption_index         이 데모에서 몇 번째 자막인가
    stx zL0
    ldx #>g_demo_caption_index
    stx zH0
    lda (zHL0)                      ; 1:6465 ld a,(hl)
    sax                             ; 1:6466 inc (hl)                           다음 자막으로
    lda (zHL0)
    inc a
    sta (zHL0)
    sax
    sta zB0                         ; 1:6467 ld b,a
    asl a                           ; 1:6468 add a,a                            번호 x 3
    clc                             ; 1:6469 add a,b
    adc zB0
    jsr z_add_de_a                  ; 1:646A call add_de_a                      DE = 해당 위치 기록
    ldx zE0                         ; 1:646D ex de,hl
    stx zL0
    ldx zD0
    stx zH0
    lda (zHL0)                      ; 1:646E ld a,(hl)                          자막 번호
    inc zL0                         ; 1:646F inc hl
    bne m1_646F
    inc zH0
m1_646F:
    sax                             ; 1:6470 ld d,(hl)                          화면 X
    lda (zHL0)
    sta zD0
    sax
    inc zL0                         ; 1:6471 inc hl
    bne m1_6471
    inc zH0
m1_6471:
    sax                             ; 1:6472 ld e,(hl)                          화면 Y
    lda (zHL0)
    sta zE0
    sax
    jsr z_demo_show_caption         ; 1:6473 call demo_show_caption             자막을 그리고 기다린 뒤 화면을 되돌린다
    rts                             ; 1:6476 jp load_group_tile_sets            저장에 쓴 자리의 타일 그림을 다시 올린다

; ---- demo_stream_get_record   원본 1:6432  (원본 파일 2432h)
; 현재 데모의 입력 자료에서 (HL)번 기록 2바이트를 읽는다.
; 입력: HL = 기록 번호가 든 주소. 출력: E = 입력, D = 지속 틱, HL 유지. 파괴: A, B, F
; 호출: demo_input_read. 조건: 8000h 창에 뱅크 14
z_demo_stream_get_record:
    lda (zHL0)                      ; 1:6432 ld b,(hl)                          B = 기록 번호
    sta zB0
    ldx zH0                         ; 1:6433 push hl
    phx
    ldx zL0
    phx
    lda g_demo_index                ; 1:6434 ld a,(g_demo_index)
; [이식] 위 표를 가리킨다.
;        원본 1:6437~6439: ld de,demo_data_ptrs_bank14
    ldx #<(d_demo_ptrs)             ; 1:6437 ld de,demo_ptrs
    stx zE0
    ldx #>(d_demo_ptrs)
    stx zD0
    jsr z_read_word_table_de        ; 1:643A call read_word_table_de            DE = 이 데모의 입력 자료 주소
    lda zB0                         ; 1:643D ld a,b                             기록 번호를 색인으로
    jsr z_read_word_table_de        ; 1:643E call read_word_table_de            DE = {입력, 지속 틱}
    plx                             ; 1:6441 pop hl
    stx zL0
    plx
    stx zH0
    rts                             ; 1:6442 ret

; ---- demo_show_caption   원본 1:6479  (원본 파일 2479h)
; 데모 자막을 표시한다. 자막 자리 128x64를 VRAM 페이지 1로 옮겨 두고, 표시가 끝나면 되돌린다.
; 입력: A = 자막 번호, D/E = 화면 X/Y. 파괴: 모든 일반 레지스터. 호출: L_6454
; 저장 장소는 페이지 1의 (10h, 00h)이며 타일 그림이 있던 곳이라 부른 쪽이 다시 적재한다.
; [이식] 자막을 그리고 바쁜 대기로 멈추던 것을, 시간을 재며 기다리는 커널 루틴으로 바꿨다.
;        원본 1:6479~649E: ex de,hl / push af / ld a,(g_vscroll_px) / add a,l / ld l,a / ld de,01000h … 모두 22개
z_demo_show_caption:
    ldx zD0                         ; 1:6479 push de
    phx
    ldx zE0
    phx
    ldx #<(d_tbl_demo_caption_ptr)  ; 1:6479 ld hl,tbl_demo_caption_ptr
    stx zL0
    ldx #>(d_tbl_demo_caption_ptr)
    stx zH0
    jsr z_read_word_table_hl        ; 1:6479 call read_word_table_hl
    plx                             ; 1:6479 pop de
    stx zE0
    plx
    stx zD0
    jmp q_demo_caption              ; 1:6479 jp demo_caption

; ---- area_change   원본 1:64CB  (원본 파일 24CBh)
; 예약된 지역 변경을 실행한다. 요청 비트를 지우고 바로 아래 area_enter_after_gate로 이어진다.
; 호출: 뱅크 0 state02_demo와 state05_play(g_restart_flag bit7 = 1일 때), 뱅크 2 L_85CA(스테이지 지도)
z_area_change:
    ldx #<g_restart_flag            ; 1:64CB ld hl,g_restart_flag
    stx zL0
    ldx #>g_restart_flag
    stx zH0
    lda (zHL0)                      ; 1:64CE res 7,(hl)                         지역 변경 요청을 지운다
    and #$7F
    sta (zHL0)

; ---- area_enter_after_gate   원본 1:64D0  (원본 파일 24D0h)
; 재시작 기록의 지역으로 들어간다. 무엇이 바뀌었는지에 따라 다시 적재하는 범위가 다르다.
; 스테이지·그룹이 같으면 지도와 객체만, 그룹만 다르면 음악과 타일까지, 스테이지가 다르면 상태 8부터 다시 시작한다.
; area_change에서만 이어지며 따로 부르는 곳은 없다. 파괴: 모든 일반 레지스터, AF'
    lda g_restart_area              ; 1:64D0 ld a,(g_restart_area)              들어갈 지역
    sta g_area                      ; 1:64D3 ld (g_area),a
    jsr z_area_info_lookup          ; 1:64D6 call area_info_lookup              D = 스테이지, E = 그룹, A = 열
    sta zA2                         ; 1:64D9 ex af,af'                          새 열을 AF'에 보관
    lda g_stage                     ; 1:64DA ld a,(g_stage)
    cmp zD0                         ; 1:64DD cp d                               스테이지가 바뀌는가
    bne z_L_64F4                    ; 1:64DE jr nz,L_64F4                       바뀌면 L_64F4
    lda g_area_group                ; 1:64E0 ld a,(g_area_group)
    cmp zE0                         ; 1:64E3 cp e                               그룹(타일·팔레트)이 바뀌는가
    bne z_L_64ED                    ; 1:64E4 jr nz,L_64ED                       바뀌면 L_64ED
    lda zA2                         ; 1:64E6 ex af,af'
    jsr z_area_info_store           ; 1:64E7 call area_info_store               새 스테이지·그룹·열 저장
    jmp q_area_load_keep_tiles      ; 1:64EA jp area_load_keep_tiles            타일은 그대로 두고 지도와 객체만 적재
z_L_64ED:
    lda zA2                         ; 1:64ED ex af,af'                          같은 스테이지의 다른 그룹: 보스 구역에 들어갈 때
    jsr z_area_info_store           ; 1:64EE call area_info_store
    jmp q_area_load_tiles_and_bgm   ; 1:64F1 jp area_load_tiles_and_bgm         음악을 바꾸고 타일부터 적재

; 다른 스테이지로 갈 때: 난이도에 쓰는 횟수를 올리고 상태 8을 거쳐 스테이지를 다시 시작한다.
z_L_64F4:
    lda zA2                         ; 1:64F4 ex af,af'                          새 열을 되찾는다
    jsr z_area_info_store           ; 1:64F5 call area_info_store
    ldx #<g_stage_change_count      ; 1:64F8 ld hl,g_stage_change_count         스테이지를 옮긴 횟수(rank_update가 랭크에 더함)
    stx zL0
    ldx #>g_stage_change_count
    stx zH0
    lda (zHL0)                      ; 1:64FB ld a,(hl)
    cmp #$0A                        ; 1:64FC cp 00ah                            상한은 10
    bcs z_L_6501                    ; 1:64FE jr nc,L_6501
    lda (zHL0)                      ; 1:6500 inc (hl)                           이미 거친 스테이지로 가도 1 증가
    inc a
    sta (zHL0)
z_L_6501:
    lda #$08                        ; 1:6501 ld a,008h                          상태 8: 잔기 +1 뒤 상태 4로. 상태 4가 1을 빼므로 상쇄됨
    jmp z_set_state                 ; 1:6503 jp set_state

; ---- area_info_store   원본 1:65AE  (원본 파일 25AEh)
; 지역 정보를 전역 변수에 저장한다. area_info_lookup의 출력을 그대로 받는다.
; 입력: A = 열, D = 스테이지, E = 그룹. 파괴: A
; 호출: 뱅크 0 init_restart_point와 restart_area_from_stage_copy, demo_start, area_enter_after_gate 등
z_area_info_store:
    sta g_column                    ; 1:65AE ld (g_column),a                    열(0~2, 보스 구역은 3)
    lda zD0                         ; 1:65B1 ld a,d
    sta g_stage                     ; 1:65B2 ld (g_stage),a                     스테이지(1~6)
    sta g_stage_copy                ; 1:65B5 ld (g_stage_copy),a                화면 표시용 사본
    lda zE0                         ; 1:65B8 ld a,e
    sta g_area_group                ; 1:65B9 ld (g_area_group),a                타일·팔레트·음악을 고르는 그룹
    rts                             ; 1:65BC ret

; ---- area_info_lookup   원본 1:65BD  (원본 파일 25BDh)
; 지역 번호로 스테이지·그룹·열을 찾는다.
; 입력: A = 지역. 출력: D = 스테이지, E = 그룹, A = 열. 파괴: HL, F
z_area_info_lookup:
    ldx #<(d_tbl_area_info)         ; 1:65BD ld de,tbl_area_info
    stx zE0
    ldx #>(d_tbl_area_info)
    stx zD0
    sta zL0                         ; 1:65C0 ld l,a
    asl a                           ; 1:65C1 add a,a                            지역 x 2
    clc                             ; 1:65C2 add a,l                            지역 x 3
    adc zL0
    sta zL0                         ; 1:65C3 ld l,a
    stz zH0                         ; 1:65C4 ld h,000h
    clc                             ; 1:65C6 add hl,de                          HL = 표의 해당 항목
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    lda (zHL0)                      ; 1:65C7 ld d,(hl)                          +0 스테이지
    sta zD0
    inc zL0                         ; 1:65C8 inc hl
    bne m1_65C8
    inc zH0
m1_65C8:
    lda (zHL0)                      ; 1:65C9 ld e,(hl)                          +1 그룹
    sta zE0
    inc zL0                         ; 1:65CA inc hl
    bne m1_65CA
    inc zH0
m1_65CA:
    lda (zHL0)                      ; 1:65CB ld a,(hl)                          +2 열
    rts                             ; 1:65CC ret

; ---- restart_set_stage_start   원본 1:65CD  (원본 파일 25CDh)
; 고른 스테이지의 가운데 열 시작 위치로 가도록 재시작 기록을 만든다.
; 입력: A = 스테이지(1~6). 출력: g_stage, g_column, 재시작 기록. 파괴: A, BC, HL, F
; 호출: 뱅크 2 L_85CA(스테이지 지도에서 이동권 사용). 바로 뒤에 area_change를 부른다.
; 여기서 g_stage를 먼저 바꾸므로 area_change는 같은 스테이지로 보고, 상태 8을 거치지 않는다.
z_restart_set_stage_start:
    sta g_stage                     ; 1:65CD ld (g_stage),a                     새 스테이지
    lda #$01                        ; 1:65D0 ld a,001h                          가운데 열
    sta g_column                    ; 1:65D2 ld (g_column),a
    jsr z_area_from_stage_column    ; 1:65D5 call area_from_stage_column        A = 지역 번호
    sta g_restart_area              ; 1:65D8 ld (g_restart_area),a
    lda #$80                        ; 1:65DB ld a,080h                          X = 80h(화면 가운데)
    sta g_restart_x                 ; 1:65DD ld (g_restart_x),a
    sta g_restart_flag              ; 1:65E0 ld (g_restart_flag),a              같은 값 80h의 bit7이 지역 변경 요청이 된다
    lda #$90                        ; 1:65E3 ld a,090h                          시작 Y = 90h
    sta g_restart_y                 ; 1:65E5 ld (g_restart_y),a
    cla                             ; 1:65E8 xor a                              점프하지 않은 상태
    sta g_restart_height            ; 1:65E9 ld (g_restart_height),a
    ldx #<$001F                     ; 1:65EC ld hl,0001fh                       스테이지 시작 스크롤 위치
    stx zL0
    stz zH0
    ldx zL0                         ; 1:65EF ld (g_restart_pos),hl
    stx g_restart_pos
    ldx zH0
    stx g_restart_pos+1
    rts                             ; 1:65F2 ret

; ---- area_from_stage_column   원본 1:65F3  (원본 파일 25F3h)
; 스테이지와 열로 일반 지역 번호를 구한다: (스테이지 - 1) x 3 + 열
; 입력: g_stage, g_column. 출력: A = 지역(0~17). 파괴: BC, F
; 열이 3이면 0, 4 이상이면 2로 바꿔 계산한다. g_column 자체는 고치지 않는다.
; 호출: column_wrap_check, restart_set_stage_start, 뱅크 0 L_5FEC, 뱅크 2 player_set_restart_column1
z_area_from_stage_column:
    lda g_column                    ; 1:65F3 ld a,(g_column)
    cmp #$03                        ; 1:65F6 cp 003h                            0~2면 그대로
    bcc z_L_65FC                    ; 1:65F8 jr c,L_65FC
    php                             ; 1:65FA ld a,002h                          3 이상의 후보 값 2 (플래그는 유지)
    lda #$02
    plp
z_L_65FC:
    bne z_L_65FF                    ; 1:65FC jr nz,L_65FF                       3이 아니면 이 값을 사용
    cla                             ; 1:65FE xor a                              3은 0으로
z_L_65FF:
    sta zC0                         ; 1:65FF ld c,a                             C = 열
    lda g_stage                     ; 1:6600 ld a,(g_stage)
    dec a                           ; 1:6603 dec a                              스테이지를 0부터 세어
    sta zB0                         ; 1:6604 ld b,a
    asl a                           ; 1:6605 add a,a                            3을 곱한다
    clc                             ; 1:6606 add a,b
    adc zB0
    clc                             ; 1:6607 add a,c                            열을 더한다
    adc zC0
    rts                             ; 1:6608 ret

; ---- play_latch_destroy_freeze_requests   원본 1:6654  (원본 파일 2654h)
; 플레이 틱마다 일괄 파괴와 스크롤 정지 요청을 받아 이번 틱의 상태 변수로 옮긴다.
; 출력: g_screen_clear_now, g_scroll_freeze, g_area_start_timer. 파괴: A, HL, F
; 호출: 뱅크 0 play_update, 뱅크 6 ending_update_objects
z_play_latch_destroy_freeze_requests:
    ldx #<g_area_start_timer        ; 1:6654 ld hl,g_area_start_timer           지역을 시작한 직후의 카운터(적재가 끝나면 2)
    stx zL0
    ldx #>g_area_start_timer
    stx zH0
    lda (zHL0)                      ; 1:6657 ld a,(hl)
                                    ; 1:6658 or a
    beq r1_6659                     ; 1:6659 call nz,area_start_timer_dec       0이 아니면 1 줄인다
    jsr z_area_start_timer_dec
r1_6659:
    cla                             ; 1:665C xor a
    sta g_screen_clear_now          ; 1:665D ld (g_screen_clear_now),a          지난 틱의 일괄 파괴를 끝낸다
    sta g_scroll_freeze             ; 1:6660 ld (g_scroll_freeze),a             지난 틱의 스크롤 정지를 푼다
    jsr z_mass_destroy_latch        ; 1:6663 call mass_destroy_latch            이번 틱에 일괄 파괴 요청이 있는가
    jsr z_scroll_freeze_latch       ; 1:6666 call scroll_freeze_latch           스크롤 정지 요청이 있는가
    rts                             ; 1:6669 ret

; ---- area_start_timer_dec   원본 1:666A  (원본 파일 266Ah)
; g_area_start_timer를 1 줄인다. 0이 아닌 동안 객체 B(얼굴·가면)가 플레이어 가까이에 있으면 없어진다.
; 입력: HL = 타이머 주소, A = 현재 값. 호출: play_latch_destroy_freeze_requests
z_area_start_timer_dec:
                                    ; 1:666A cp 001h                            결과를 쓰는 곳이 없는 비교
    lda (zHL0)                      ; 1:666C dec (hl)
    dec a
    sta (zHL0)
    rts                             ; 1:666D ret

; ---- mass_destroy_latch   원본 1:666E  (원본 파일 266Eh)
; 일괄 파괴 요청이 있으면 이번 한 틱만 유효한 g_screen_clear_now로 옮기고 효과음을 낸다.
; 호출: play_latch_destroy_freeze_requests. 파괴: A, HL, F
z_mass_destroy_latch:
    lda g_mass_destroy_req          ; 1:666E ld a,(g_mass_destroy_req)          아이템 02h 등이 켜는 요청
                                    ; 1:6671 or a
    bne r1_6672                     ; 1:6672 ret z                              요청이 없으면 끝
    rts
r1_6672:
    sta g_screen_clear_now          ; 1:6673 ld (g_screen_clear_now),a          이번 틱의 적 처리에 알린다
    cla                             ; 1:6676 xor a
    sta g_mass_destroy_req          ; 1:6677 ld (g_mass_destroy_req),a          요청은 한 번만 쓴다
    lda #$21                        ; 1:667A ld a,021h                          일괄 파괴 효과음
    jmp sound_request_filtered      ; 1:667C jp sound_request_filtered

; ---- scroll_freeze_latch   원본 1:667F  (원본 파일 267Fh)
; 스크롤 정지 요청이 있으면 이번 틱의 스크롤을 멈춘다. 요청 비트는 건 쪽이 지울 때까지 남는다.
; 호출: play_latch_destroy_freeze_requests. 파괴: A, F
z_scroll_freeze_latch:
    lda g_scroll_freeze_req         ; 1:667F ld a,(g_scroll_freeze_req)         bit0 보스, bit1 창 열림 등
                                    ; 1:6682 or a
    bne r1_6683                     ; 1:6683 ret z                              요청이 없으면 끝
    rts
r1_6683:
    sta g_scroll_freeze             ; 1:6684 ld (g_scroll_freeze),a             스크롤 갱신을 막는다
    cla                             ; 1:6687 xor a
    sta g_scroll_delta              ; 1:6688 ld (g_scroll_delta),a              이번 틱의 스크롤 이동량 = 0
    rts                             ; 1:668B ret

; ---- boot_logo_setup   원본 1:668C  (원본 파일 268Ch)
; 부팅 로고 화면을 준비한다. 로고는 안 보이는 페이지 1에 그려 두고 페이지 0은 흰색으로 채운다.
; 호출: 뱅크 0 L_42B7(상태 0의 첫 단계). 파괴: 모든 일반 레지스터
z_boot_logo_setup:
    jsr q_screen_disable            ; 1:668C call screen_disable                준비하는 동안 화면을 끈다
                                    ; 1:668F call sprites_disable               스프라이트를 끈다
    jsr q_hide_all_sprites          ; 1:6692 call hide_all_sprites
    jsr z_palette_load_default_list ; 1:6695 call palette_load_default_list     기본 팔레트를 넣고
    ldx #<(d_palette_boot_logo)     ; 1:6698 ld hl,palette_boot_logo            로고용 색 0~3, 15를 덮어쓴다
    stx zL0
    ldx #>(d_palette_boot_logo)
    stx zH0
    jsr palette_load_list           ; 1:669B call palette_load_list
    ldx #<$0007                     ; 1:669E ld bc,00007h                       R#7 = 00h: 테두리 색 0
    stx zC0
    stz zB0
    jsr q_WRTVDP                    ; 1:66A1 call WRTVDP
    ldx #$0F                        ; 1:66A4 ld b,00fh                          곧바로 R#7 = 0Fh로 다시 쓴다
    stx zB0
    ldx #$07                        ; 1:66A6 ld c,007h
    stx zC0
    jsr q_WRTVDP                    ; 1:66A8 call WRTVDP                        테두리 색 15(흰색)
    ldx #<$2840                     ; 1:66AB ld hl,02840h                       로고 자리: X = 28h, Y = 40h
    stx zL0
    ldx #>$2840
    stx zH0
    ldx #<$A848                     ; 1:66AE ld bc,0a848h                       폭 A8h, 높이 48h
    stx zC0
    ldx #>$A848
    stx zB0
    lda #$FF                        ; 1:66B1 ld a,0ffh                          색 15 두 픽셀
    ldx #$01                        ; 1:66B3 ld d,001h                          페이지 1의 로고 자리
    stx zD0
    jsr q_vdp_fill_rect             ; 1:66B5 call vdp_fill_rect
    cla                             ; 1:66B8 xor a                              X, Y, 페이지, 폭, 높이를 모두 0으로
    sta zH0                         ; 1:66B9 ld h,a
    sta zL0                         ; 1:66BA ld l,a
    sta zD0                         ; 1:66BB ld d,a
    sta zB0                         ; 1:66BC ld b,a
    sta zC0                         ; 1:66BD ld c,a
    dec a                           ; 1:66BE dec a                              A = FFh: 색 15 두 픽셀
    jsr q_vdp_fill_rect             ; 1:66BF call vdp_fill_rect                 폭·높이 0은 256: 페이지 0 전체
                                    ; 1:66C2 ld a,009h                          로고 글자 모양이 있는 뱅크 9
                                    ; 1:66C4 call set_bank_A000
    jsr q_boot_logo_draw            ; 1:66C7 call boot_logo_draw                페이지 1에 로고를 조립한다
                                    ; 1:66CA ld a,003h                          기본 뱅크 3으로 되돌린다
                                    ; 1:66CC call set_bank_A000
    jsr q_screen_enable             ; 1:66CF call screen_enable                 화면을 켠다
    ldx #<g_boot_logo_timer         ; 1:66D2 ld hl,g_boot_logo_timer
    stx zL0
    ldx #>g_boot_logo_timer
    stx zH0
    lda #$3C                        ; 1:66D5 ld (hl),03ch                       g_boot_logo_timer = 3Ch(다른 곳에서 읽지 않음)
    sta (zHL0)
    inc zL0                         ; 1:66D7 inc hl
    bne m1_66D7
    inc zH0
m1_66D7:
    lda #$31                        ; 1:66D8 ld (hl),031h                       g_boot_logo_rows = 31h: 펼치는 단계 수
    sta (zHL0)
    inc zL0                         ; 1:66DA inc hl
    bne m1_66DA
    inc zH0
m1_66DA:
    cla                             ; 1:66DB ld (hl),000h                       g_boot_logo_done = 0(아직 펼치는 중)
    sta (zHL0)
    rts                             ; 1:66DD ret

; ---- boot_logo_reveal_step   원본 1:66EE  (원본 파일 26EEh)
; 부팅 로고를 위에서부터 한 줄씩 늘려 가며 페이지 0에 보여 준다.
; 출력: 49번째 호출에서 g_boot_logo_done = 1. 파괴: 모든 일반 레지스터
; 호출: 뱅크 0 state00_boot_seq(매 틱). 보이는 높이는 1~48줄이다.
z_boot_logo_reveal_step:
    ldx #<g_boot_logo_timer         ; 1:66EE ld hl,g_boot_logo_timer
    stx zL0
    ldx #>g_boot_logo_timer
    stx zH0
    lda (zHL0)                      ; 1:66F1 dec (hl)                           g_boot_logo_timer를 1 줄인다
    dec a
    sta (zHL0)
                                    ; 1:66F2 ld a,(hl)                          읽은 값은 쓰지 않는다
    inc zL0                         ; 1:66F3 inc hl
    bne m1_66F3
    inc zH0
m1_66F3:
    lda (zHL0)                      ; 1:66F4 dec (hl)                           g_boot_logo_rows: 남은 단계 - 1
    dec a
    sta (zHL0)
    bne z_L_66FD                    ; 1:66F5 jr nz,L_66FD                       남았으면 한 줄 더 보여 준다
    lda #$01                        ; 1:66F7 ld a,001h
    sta g_boot_logo_done            ; 1:66F9 ld (g_boot_logo_done),a            모두 펼쳤음
    rts                             ; 1:66FC ret
z_L_66FD:
    lda #$31                        ; 1:66FD ld a,031h
    sec                             ; 1:66FF sub (hl)                           31h - 남은 단계 = 보여 줄 높이
    sbc (zHL0)
    sta zC0                         ; 1:6700 ld c,a                             C = 높이(1~30h)
    ldx #$A8                        ; 1:6701 ld b,0a8h                          폭 A8h
    stx zB0
    ldx #<$2840                     ; 1:6703 ld hl,02840h                       원본: X = 28h, Y = 40h
    stx zL0
    ldx #>$2840
    stx zH0
    ldx #<$2840                     ; 1:6706 ld de,02840h                       대상도 같은 좌표
    stx zE0
    ldx #>$2840
    stx zD0
    lda #$01                        ; 1:6709 ld a,001h                          페이지 1 → 페이지 0
    jmp q_vdp_copy_rect             ; 1:670B jp vdp_copy_rect                   위에서부터 다시 복사한다

; ---- enemyA_update_slots   원본 1:681C  (원본 파일 281Ch)
; 객체 A 10칸을 차례로 갱신한다. 새로 만들지는 않는다.
; 칸마다: 일괄 파괴 변환 → 타입별 처리 → 가속 → 이동 → 색 → 짝 객체 위치 → 피격 → 화면 밖 해제.
; 파괴: AF, BC, DE, HL, IX. 호출: 6819h에서 이어짐, 뱅크 0 5CC0h(플레이어 사망 중), 뱅크 6 AF83h(엔딩).
; 타입 31h~33h의 처리 루틴은 뱅크 6에 있으므로 엔딩에서는 A000h 창이 뱅크 6이다.
z_enemyA_update_slots:
    ldx #<g_enemyA                  ; 1:681C ld ix,g_enemyA                     객체 A 배열의 첫 칸
    stx zIX
    ldx #>g_enemyA
    stx zIX+1
    ldx #$0A                        ; 1:6820 ld b,00ah                          10칸
    stx zB0
z_L_6822:
    lda (zIX)                       ; 1:6822 ld a,(ix+000h)                     +00h: 객체 타입
                                    ; 1:6825 and a                              0 = 빈 칸이면 건너뜀
    beq z_L_685A                    ; 1:6826 jr z,L_685A
    ldx zB0                         ; 1:6828 push bc                            남은 칸 수 보관
    phx
    ldx zC0
    phx
    lda g_screen_clear_now          ; 1:6829 ld a,(g_screen_clear_now)          이번 틱이 적 일괄 파괴 중인가
                                    ; 1:682C and a
    beq r1_682D                     ; 1:682D call nz,obj_screen_clear_convert   맞으면 흩어지는 객체(3Ah)로 바꿔 본다
    jsr z_obj_screen_clear_convert
r1_682D:
    ldx zIX+1                       ; 1:6830 push ix                            처리 루틴이 IX를 바꿔도 되도록 보관
    phx
    ldx zIX
    phx
    jsr z_enemyA_dispatch           ; 1:6832 call enemyA_dispatch               타입별 갱신 루틴
    plx                             ; 1:6835 pop ix
    stx zIX
    plx
    stx zIX+1
    ldy #$0B                        ; 1:6837 bit 0,(ix+00bh)                    +0Bh bit0: 가속 사용
    lda (zIX),y
    and #$01
    beq r1_683B                     ; 1:683B call nz,obj_apply_accel            속도 += 가속도
    jsr z_obj_apply_accel
r1_683B:
    ldy #$06                        ; 1:683E bit 0,(ix+006h)                    +06h bit0: 속도 사용
    lda (zIX),y
    and #$01
    beq r1_6842                     ; 1:6842 call nz,obj_apply_velocity         좌표 += 속도
    jsr z_obj_apply_velocity
r1_6842:
    jsr z_obj_update_colors         ; 1:6845 call obj_update_colors             점멸 중이면 색을 지우고, 끝나면 되돌린다
    ldy #$68                        ; 1:6848 bit 0,(ix+068h)                    +68h bit0: 바로 앞 칸의 짝 객체를 데리고 다님
    lda (zIX),y
    and #$01
    beq r1_684C                     ; 1:684C call nz,obj_copy_pos_to_prev_slot  내 좌표를 앞 칸에 복사
    jsr z_obj_copy_pos_to_prev_slot
r1_684C:
    ldy #$13                        ; 1:684F ld a,(ix+013h)                     +13h: 충돌 검사가 적어 둔 피격 플래그
    lda (zIX),y
                                    ; 1:6852 and a
    beq r1_6853                     ; 1:6853 call nz,enemyA_on_hit              피해 계산과 격파 처리
    jsr z_enemyA_on_hit
r1_6853:
    jsr z_obj_free_if_offscreen     ; 1:6856 call obj_free_if_offscreen         타입 처리에서 이미 해제된 칸도 이 검사를 거친다
    plx                             ; 1:6859 pop bc
    stx zC0
    plx
    stx zB0
z_L_685A:
    ldx #<$0080                     ; 1:685A ld de,00080h                       칸 간격 80h바이트
    stx zE0
    stz zD0
    clc                             ; 1:685D add ix,de
    lda zIX
    adc zE0
    sta zIX
    lda zIX+1
    adc zD0
    sta zIX+1
    dec zB0                         ; 1:685F djnz L_6822                        다음 칸
    bne z_L_6822
    rts                             ; 1:6861 ret

; ---- obj_copy_pos_to_prev_slot   원본 1:6862  (원본 파일 2862h)
; 객체의 Y와 X 정수부를 바로 앞 칸(IX-80h)의 객체에 복사한다. +68h bit0이 켜진 객체가 매 틱 쓴다.
; 입력: IX. 파괴: A. 쓰는 곳은 IX-7Dh, IX-7Bh = 앞 칸의 +03h, +05h이며 뒤 칸(+83h/+85h)이 아니다.
; 보스는 부속 판정 객체(34h~39h)를 먼저 만들고 본체를 다음에 만들어 이 배치를 이용한다.
; [이식] HuC6280의 (주소),Y에는 음수 거리가 없어 ld (ix-7Dh),a를 그대로 옮길 수 없다. 앞 칸의 주소를 계산해 X와 Y를 복사한다.
;        원본 1:6862~686E: ld a,(ix+003h) / ld (ix-07dh),a / ld a,(ix+005h) / ld (ix-07bh),a / ret
z_obj_copy_pos_to_prev_slot:
    ldx zH0                         ; 1:6862 push hl
    phx
    ldx zL0
    phx
    ldx zD0                         ; 1:6862 push de
    phx
    ldx zE0
    phx
    ldx zIX+1                       ; 1:6862 push ix
    phx
    ldx zIX
    phx
    plx                             ; 1:6862 pop hl
    stx zL0
    plx
    stx zH0
    ldx #<$FF83                     ; 1:6862 ld de,0ff83h
    stx zE0
    ldx #>$FF83
    stx zD0
    clc                             ; 1:6862 add hl,de
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    ldy #$03                        ; 1:6862 ld a,(ix+003h)
    lda (zIX),y
    sta (zHL0)                      ; 1:6862 ld (hl),a
    inc zL0                         ; 1:6862 inc l
    inc zL0                         ; 1:6862 inc l
    ldy #$05                        ; 1:6862 ld a,(ix+005h)
    lda (zIX),y
    sta (zHL0)                      ; 1:6862 ld (hl),a
    plx                             ; 1:6862 pop de
    plx
    plx                             ; 1:6862 pop hl
    plx
    rts                             ; 1:6862 ret

; ---- enemyA_dispatch   원본 1:686F  (원본 파일 286Fh)
; 타입별 갱신 루틴으로 분기한다. 입력: IX. 처리 루틴의 ret은 enemyA_update_slots로 돌아간다.
z_enemyA_dispatch:
    lda (zIX)                       ; 1:686F ld a,(ix+000h)                     +00h: 타입 (1~3Ah)
    dec a                           ; 1:6872 dec a                              표는 타입 1부터 시작한다
    asl a                           ; 1:6873 call jump_inline_table             바로 뒤의 주소표에서 A번째로 점프
    tax
    jmp (t_1_6873,x)

; ---- obj_apply_accel   원본 1:68F7  (원본 파일 28F7h)
; 속도에 가속도를 더한다(16비트, 8.8 고정소수점). 입력: IX. 파괴: DE, HL, F
; 호출: 683Bh(+0Bh bit0이 켜진 객체). 뱅크 3과 뱅크 6의 코드도 직접 부른다.
z_obj_apply_accel:
    ldy #$0C                        ; 1:68F7 ld e,(ix+00ch)                     +0Ch/0Dh: Y 가속도
    lda (zIX),y
    sta zE0
    ldy #$0D                        ; 1:68FA ld d,(ix+00dh)
    lda (zIX),y
    sta zD0
    ldy #$07                        ; 1:68FD ld l,(ix+007h)                     +07h/08h: Y 속도
    lda (zIX),y
    sta zL0
    ldy #$08                        ; 1:6900 ld h,(ix+008h)
    lda (zIX),y
    sta zH0
    clc                             ; 1:6903 add hl,de                          vy += ay (속도에 가속도)
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    ldy #$07                        ; 1:6904 ld (ix+007h),l                     새 Y 속도 저장
    lda zL0
    sta (zIX),y
    ldy #$08                        ; 1:6907 ld (ix+008h),h
    lda zH0
    sta (zIX),y
    ldy #$0E                        ; 1:690A ld e,(ix+00eh)                     +0Eh/0Fh: X 가속도
    lda (zIX),y
    sta zE0
    ldy #$0F                        ; 1:690D ld d,(ix+00fh)
    lda (zIX),y
    sta zD0
    ldy #$09                        ; 1:6910 ld l,(ix+009h)                     +09h/0Ah: X 속도
    lda (zIX),y
    sta zL0
    ldy #$0A                        ; 1:6913 ld h,(ix+00ah)
    lda (zIX),y
    sta zH0
    clc                             ; 1:6916 add hl,de                          vx += ax (속도에 가속도)
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    ldy #$09                        ; 1:6917 ld (ix+009h),l                     새 X 속도 저장
    lda zL0
    sta (zIX),y
    ldy #$0A                        ; 1:691A ld (ix+00ah),h
    lda zH0
    sta (zIX),y
    rts                             ; 1:691D ret

; ---- obj_apply_velocity   원본 1:691E  (원본 파일 291Eh)
; 좌표에 속도를 더한다. Y를 갱신한 뒤 DE = X 속도로 아래 obj_add_de_to_x에 이어진다.
; 입력: IX. 파괴: DE, HL, F
z_obj_apply_velocity:
    ldy #$07                        ; 1:691E ld e,(ix+007h)                     +07h/08h: Y 속도 (8.8)
    lda (zIX),y
    sta zE0
    ldy #$08                        ; 1:6921 ld d,(ix+008h)
    lda (zIX),y
    sta zD0
    ldy #$02                        ; 1:6924 ld l,(ix+002h)                     +02h/03h: Y 좌표 (소수부/정수부)
    lda (zIX),y
    sta zL0
    ldy #$03                        ; 1:6927 ld h,(ix+003h)
    lda (zIX),y
    sta zH0
    clc                             ; 1:692A add hl,de                          Y 좌표 += vy
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    ldy #$02                        ; 1:692B ld (ix+002h),l                     새 Y 좌표 저장
    lda zL0
    sta (zIX),y
    ldy #$03                        ; 1:692E ld (ix+003h),h
    lda zH0
    sta (zIX),y
    ldy #$09                        ; 1:6931 ld e,(ix+009h)                     +09h/0Ah: X 속도
    lda (zIX),y
    sta zE0
    ldy #$0A                        ; 1:6934 ld d,(ix+00ah)                     DE = X 속도
    lda (zIX),y
    sta zD0

; ---- obj_add_de_to_x   원본 1:6937  (원본 파일 2937h)
; X 좌표(+04h/05h, 8.8)에 DE를 더한다. 입력: IX, DE. 파괴: HL, F
; 호출: 위에서 이어짐, 뱅크 3 A251h·A25Eh(고정된 왼쪽 이동량).
    ldy #$04                        ; 1:6937 ld l,(ix+004h)                     +04h: X 소수부
    lda (zIX),y
    sta zL0
    ldy #$05                        ; 1:693A ld h,(ix+005h)                     +05h: X 정수부
    lda (zIX),y
    sta zH0
    clc                             ; 1:693D add hl,de                          X 좌표 += DE
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    ldy #$04                        ; 1:693E ld (ix+004h),l                     새 X 좌표 저장
    lda zL0
    sta (zIX),y
    ldy #$05                        ; 1:6941 ld (ix+005h),h
    lda zH0
    sta (zIX),y
    rts                             ; 1:6944 ret

; ---- enemyA_on_hit   원본 1:6945  (원본 파일 2945h)
; 피격 플래그가 있는 객체 A의 피해를 계산하고, 격파됐으면 점수·아이템·폭발을 처리한다.
; 입력: IX. 격파되지 않았으면 바로 돌아간다. 호출: 6853h, 뱅크 2 9FBDh·9FC9h.
; 아이템 번호는 +15h의 하위 4비트이다. 예외는 타입 01h, 0Eh, 1Ah이다.
z_enemyA_on_hit:
    jsr z_obj_apply_damage          ; 1:6945 call obj_apply_damage              carry = 격파됨
    bcs r1_6948                     ; 1:6948 ret nc                             아직 체력이 남음
    rts
r1_6948:
    lda (zIX)                       ; 1:6949 ld a,(ix+000h)
    cmp #$1B                        ; 1:694C cp 01bh                            타입 1Bh 이상(보스 등)은 여기서 점수를 주지 않는다
    bcs z_L_695E                    ; 1:694E jr nc,L_695E
    asl a                           ; 1:6950 add a,a                            점수표는 워드 단위
    ldx #<(d_tbl_score_by_type)     ; 1:6951 ld hl,tbl_score_by_type
    stx zL0
    ldx #>(d_tbl_score_by_type)
    stx zH0
    jsr z_add_hl_a                  ; 1:6954 call add_hl_a                      HL = 표 + 타입*2
    sax                             ; 1:6957 ld e,(hl)                          DE = 점수 워드
    lda (zHL0)
    sta zE0
    sax
    inc zL0                         ; 1:6958 inc hl
    bne m1_6958
    inc zH0
m1_6958:
    sax                             ; 1:6959 ld d,(hl)
    lda (zHL0)
    sta zD0
    sax
    ldx zE0                         ; 1:695A ex de,hl                           점수를 HL로
    stx zL0
    ldx zD0
    stx zH0
    jsr z_add_score                 ; 1:695B call add_score                     HL만큼 점수를 더한다 (이진값)

; 타입별로 떨어뜨릴 아이템을 정한다. 아이템 번호는 A, 그 전까지는 B에 후보를 둔다.
z_L_695E:
    lda (zIX)                       ; 1:695E ld a,(ix+000h)                     플래그 외에 B도 아래 분기에서 쓴다
    cmp #$01                        ; 1:6961 cp 001h                            타입 01h: 무리를 전멸시키면 아이템 1
    php                             ; 1:6963 ld b,001h                          아이템 1 = 이동 속도
    ldx #$01
    stx zB0
    plp
    beq z_L_697E                    ; 1:6965 jr z,L_697E                        0번 무리 검사로
    cmp #$0E                        ; 1:6967 cp 00eh                            타입 0Eh: 무리를 전멸시키면 아이템 4
    php                             ; 1:6969 ld b,004h                          아이템 4 = 사격 단계
    ldx #$04
    stx zB0
    plp
    beq z_L_697E                    ; 1:696B jr z,L_697E                        타입 01h와 같은 처리
    cmp #$1A                        ; 1:696D cp 01ah                            타입 1Ah: 4마리마다 아이템 1
    bne z_L_698D                    ; 1:696F jr nz,L_698D                       그 밖의 타입은 +15h로 정한다
    ldx #<g_type1a_kill_count       ; 1:6971 ld hl,g_type1a_kill_count          타입 1Ah의 격파 수
    stx zL0
    ldx #>g_type1a_kill_count
    stx zH0
    lda (zHL0)                      ; 1:6974 inc (hl)                           격파 수 증가
    inc a
    sta (zHL0)
    lda (zHL0)                      ; 1:6975 ld a,(hl)
    and #$03                        ; 1:6976 and 003h                           4의 배수가 아니면 아이템 없음
    bne z_obj_turn_into_explosion   ; 1:6978 jr nz,obj_turn_into_explosion
    lda #$01                        ; 1:697A ld a,001h                          아이템 1
    bra z_L_6994                    ; 1:697C jr L_6994                          아이템 생성으로

; 무리(타입 01h, 0Eh) 처리. +15h는 무리 번호(0~3)인데 0번 무리만 센다.
; 자동 출현 코드는 g_group_left의 4칸에 수를 나누어 적지만, 1~3번 칸을 읽는 코드는 찾지 못했다.
; 그래서 전멸 보상은 네 무리에 한 번꼴로만 가능하다. 화면 밖으로 나간 적은 수에서 빠지지 않는다.
z_L_697E:
    ldx #<g_group_left              ; 1:697E ld hl,g_group_left                 0번 무리의 남은 수
    stx zL0
    ldx #>g_group_left
    stx zH0
    ldy #$15                        ; 1:6981 ld a,(ix+015h)                     +15h: 무리 번호
    lda (zIX),y
                                    ; 1:6984 and a                              0번 무리인가
    bne z_obj_turn_into_explosion   ; 1:6985 jr nz,obj_turn_into_explosion      1~3번 무리면 아이템 없이 폭발
    lda (zHL0)                      ; 1:6987 dec (hl)                           남은 수 감소
    dec a
    sta (zHL0)
    bne z_obj_turn_into_explosion   ; 1:6988 jr nz,obj_turn_into_explosion      아직 남은 적이 있으면 폭발만
    lda zB0                         ; 1:698A ld a,b                             전멸: 위에서 정한 아이템 번호
    bra z_L_6994                    ; 1:698B jr L_6994                          아이템 생성으로

; 보통 타입: +15h의 하위 4비트가 아이템 번호이고 0이면 아이템이 없다.
z_L_698D:
    ldy #$15                        ; 1:698D ld a,(ix+015h)                     +15h: 생성할 때 받은 인자
    lda (zIX),y
    and #$0F                        ; 1:6990 and 00fh                           하위 4비트 = 아이템 번호
    beq z_obj_turn_into_explosion   ; 1:6992 jr z,obj_turn_into_explosion       0이면 폭발만
z_L_6994:
    ldy #$05                        ; 1:6994 ld d,(ix+005h)                     아이템을 놓을 X는 D에, Y는 E에
    sax
    lda (zIX),y
    sta zD0
    sax
    ldy #$03                        ; 1:6997 ld e,(ix+003h)
    sax
    lda (zIX),y
    sta zE0
    sax
    jsr z_item_spawn                ; 1:699A call item_spawn                    아이템 A를 그 자리에 만든다(한도에 걸리면 점수 표시). 이어서 폭발로

; ---- obj_turn_into_explosion   원본 1:699D  (원본 파일 299Dh)
; 객체를 폭발(타입 2Ch)로 바꾼다. 스프라이트를 모두 반납한 뒤 2장을 다시 예약하고 아래로 이어진다.
; 입력: IX. 파괴: AF, B, DE, HL. 호출: enemyA_on_hit, objA_upd_3A, 뱅크 3 AF6Eh(타입 1Bh 미만을 모두 폭발).
; 주의: 원래 스프라이트가 1장이던 객체라면 둘째 항목(+26h)은 이번에 배정받은 칸이 아니다.
z_obj_turn_into_explosion:
    jsr z_obj_free                  ; 1:699D call obj_free                      칸을 비우고 스프라이트 항목 반납
    lda #$2C                        ; 1:69A0 ld (ix+000h),02ch                  타입 2Ch = 폭발
    sta (zIX)
    ldy #$01                        ; 1:69A4 ld (ix+001h),000h                  +01h: 단계 0
    cla
    sta (zIX),y
    ldy #$20                        ; 1:69A8 ld (ix+020h),002h                  +20h: 스프라이트 2장
    lda #$02
    sta (zIX),y
    ldy #$25                        ; 1:69AC ld (ix+025h),00ah                  +25h: 첫째 스프라이트의 색
    lda #$0A
    sta (zIX),y
    ldy #$2A                        ; 1:69B0 ld (ix+02ah),04ch                  +2Ah: 둘째 스프라이트의 색 (bit6 = CC, 앞 스프라이트와 색을 섞음)
    lda #$4C
    sta (zIX),y
    ldx zIX+1                       ; 1:69B4 push ix
    phx
    ldx zIX
    phx
    plx                             ; 1:69B6 pop hl
    stx zL0
    plx
    stx zH0
    lda zL0                         ; 1:69B7 ld a,l
    clc                             ; 1:69B8 add a,021h                         +21h: 첫 항목의 속성표 위치
    adc #$21
    sta zL0                         ; 1:69BA ld l,a
    ldx #$02                        ; 1:69BB ld b,002h                          스프라이트 2장
    stx zB0
z_L_69BD:
    lda (zHL0)                      ; 1:69BD ld a,(hl)                          속성표 안의 위치 (g_sprite_attrs_enemyA 기준)
    ldx #<g_sprite_attrs_enemyA     ; 1:69BE ld de,g_sprite_attrs_enemyA        객체 A 몫의 속성 버퍼
    stx zE0
    ldx #>g_sprite_attrs_enemyA
    stx zD0
    clc                             ; 1:69C1 add a,e
    adc zE0
    sta zE0                         ; 1:69C2 ld e,a
    lda #$E1                        ; 1:69C3 ld a,0e1h                          Y = E1h: 사용 중이지만 화면 밖
    sta (zDE0)                      ; 1:69C5 ld (de),a                          방금 반납한 항목을 다시 예약
    lda zL0                         ; 1:69C6 ld a,l
    clc                             ; 1:69C7 add a,005h                         스프라이트 항목 간격 5바이트
    adc #$05
    sta zL0                         ; 1:69C9 ld l,a
    dec zB0                         ; 1:69CA djnz L_69BD                        두 항목 모두 예약할 때까지
    bne z_L_69BD

; ---- objA_init_2C   원본 1:69CC  (원본 파일 29CCh)
; 폭발(타입 2Ch)의 초기화. 모양 47h부터 3틱 간격으로 시작하고 폭발음을 낸다. 화면에는 소용돌이처럼 보인다.
; 입력: IX. 파괴: AF, B. 699Dh에서 이어지거나, 타입 2Ch를 직접 만들 때 초기화 표에서 온다.
    ldy #$06                        ; 1:69CC ld (ix+006h),000h                  +06h: 이동하지 않음
    cla
    sta (zIX),y
    ldy #$10                        ; 1:69D0 ld (ix+010h),047h                  +10h: 첫 모양 47h (bit7 = 0이면 다시 그림)
    lda #$47
    sta (zIX),y
    ldy #$11                        ; 1:69D4 ld (ix+011h),003h                  +11h: 다음 모양까지 3틱
    lda #$03
    sta (zIX),y
    ldy #$74                        ; 1:69D8 ld (ix+074h),003h                  +74h: 판정 없음
    lda #$03
    sta (zIX),y
    ldy #$62                        ; 1:69DC ld a,(ix+062h)                     +62h: 일괄 파괴로 터진 표시
    lda (zIX),y
                                    ; 1:69DF and a                              0이면 보통 격파
    php                             ; 1:69E0 ld b,012h                          보통 폭발음 12h
    ldx #$12
    stx zB0
    plp
    beq z_L_69EA                    ; 1:69E2 jr z,L_69EA
    ldx #$22                        ; 1:69E4 ld b,022h                          일괄 파괴 폭발음 22h
    stx zB0
    cla                             ; 1:69E6 ld (ix+062h),000h                  표시를 지운다
    sta (zIX),y
z_L_69EA:
    lda g_D400                      ; 1:69EA ld a,(g_D400)                      진행 중인 보스 번호
                                    ; 1:69ED and a
    php                             ; 1:69EE ld a,b
    lda zB0
    plp
    bne r1_69EF                     ; 1:69EF call z,sound_request               보스전이 아닐 때만 소리를 낸다
    jsr sound_request
r1_69EF:
    rts                             ; 1:69F2 ret

; ---- obj_apply_damage   원본 1:69F3  (원본 파일 29F3h)
; 피격 플래그를 읽어 지우고 체력에서 피해를 뺀다. 출력: carry = 1이면 격파. 파괴: AF, B
; 피해: bit0 = 1, bit1 = 2, bit3 = 3. bit2(플레이어와 접촉)는 피해가 없다.
; 격파 판정은 남은 체력이 0, -1, -2일 때다. 무기 하나는 플래그 하나만 쓰므로 평소 피해는 3 이하이다.
; 호출: enemyA_on_hit, 뱅크 3 AE2Ch·AE5Ah(보스와 보스 쪽 객체).
z_obj_apply_damage:
    ldy #$13                        ; 1:69F3 ld a,(ix+013h)                     +13h: 피격 플래그
    lda (zIX),y
    sax                             ; 1:69F6 ld (ix+013h),000h                  읽었으니 지운다
    cla
    sta (zIX),y
    sax
    ldy #$12                        ; 1:69FA ld b,(ix+012h)                     +12h: 체력
    sax
    lda (zIX),y
    sta zB0
    sax
    bit #$01                        ; 1:69FD bit 0,a                            bit0: 피해 1
    beq z_L_6A02                    ; 1:69FF jr z,L_6A02
    dec zB0                         ; 1:6A01 dec b
z_L_6A02:
    bit #$02                        ; 1:6A02 bit 1,a                            bit1: 피해 2
    beq z_L_6A08                    ; 1:6A04 jr z,L_6A08
    dec zB0                         ; 1:6A06 dec b                              2 감소
    dec zB0                         ; 1:6A07 dec b
z_L_6A08:
    bit #$08                        ; 1:6A08 bit 3,a                            bit3: 피해 3
    beq z_L_6A0F                    ; 1:6A0A jr z,L_6A0F
    dec zB0                         ; 1:6A0C dec b                              3 감소
    dec zB0                         ; 1:6A0D dec b
    dec zB0                         ; 1:6A0E dec b
z_L_6A0F:
    ldy #$12                        ; 1:6A0F ld (ix+012h),b                     남은 체력 저장
    lda zB0
    sta (zIX),y
    lda zB0                         ; 1:6A12 ld a,b                             A = 남은 체력
    inc a                           ; 1:6A13 inc a                              +2를 해서 -2~0을 0~2로 옮긴다
    inc a                           ; 1:6A14 inc a
    cmp #$03                        ; 1:6A15 cp 003h                            carry = 남은 체력이 -2~0 (격파)
    bcs n1_6A17a                    ; 1:6A17 ret
    sec
    bra n1_6A17b
n1_6A17a: clc
n1_6A17b:
    rts

; ---- obj_free_if_offscreen   원본 1:6A72  (원본 파일 2A72h)
; 화면 밖으로 나간 객체를 해제한다. 조건: Y >= E3h, X >= F8h, X < 07h 가운데 하나.
; 입력: IX. 조건에 맞으면 아래 obj_free로 이어진다.
z_obj_free_if_offscreen:
    ldy #$03                        ; 1:6A72 ld a,(ix+003h)                     +03h: 객체 Y
    lda (zIX),y
    cmp #$E3                        ; 1:6A75 cp 0e3h                            아래쪽 경계
    bcs z_obj_free                  ; 1:6A77 jr nc,obj_free                     아래로 나감 (위로 나가 값이 돌아간 경우 포함)
    ldy #$05                        ; 1:6A79 ld a,(ix+005h)                     +05h: 객체 X
    lda (zIX),y
    cmp #$F8                        ; 1:6A7C cp 0f8h                            오른쪽 경계
    bcs z_obj_free                  ; 1:6A7E jr nc,obj_free                     오른쪽 끝
    cmp #$07                        ; 1:6A80 cp 007h                            왼쪽 경계
    bcc r1_6A82                     ; 1:6A82 ret nc                             7 이상이면 화면 안. 미만이면 해제로 이어짐
    rts
r1_6A82:

; ---- obj_free   원본 1:6A83  (원본 파일 2A83h)
; 객체 A 하나(IX)를 해제한다. HL = IX로 두고 아래로 이어진다. 파괴: AF, B, DE, HL
z_obj_free:
    ldx zIX+1                       ; 1:6A83 push ix
    phx
    ldx zIX
    phx
    plx                             ; 1:6A85 pop hl
    stx zL0
    plx
    stx zH0

; ---- obj_free_hl   원본 1:6A86  (원본 파일 2A86h)
; 객체 A 하나(HL = 칸의 시작)를 비우고 잡고 있던 스프라이트 항목을 모두 반납한다.
; 파괴: AF, B, DE, HL. 직접 호출: 뱅크 3 AF85h(객체 A 전부 해제).
    cla                             ; 1:6A86 ld (hl),000h                       타입 0 = 빈 칸
    sta (zHL0)
    smb5 zL0                        ; 1:6A88 set 5,l                            칸 시작이 00h/80h이므로 L의 bit5를 켜면 +20h(스프라이트 수)
    lda (zHL0)                      ; 1:6A8A ld a,(hl)
                                    ; 1:6A8B and a
    bne r1_6A8C                     ; 1:6A8C ret z                              스프라이트가 없는 타입
    rts
r1_6A8C:
    sta zB0                         ; 1:6A8D ld b,a                             반납할 항목 수
    inc zL0                         ; 1:6A8E inc l                              +21h: 첫 항목의 속성표 위치
z_L_6A8F:
    lda (zHL0)                      ; 1:6A8F ld a,(hl)
    ldx #<g_sprite_attrs_enemyA     ; 1:6A90 ld de,g_sprite_attrs_enemyA        객체 A 몫의 속성 버퍼
    stx zE0
    ldx #>g_sprite_attrs_enemyA
    stx zD0
    clc                             ; 1:6A93 add a,e
    adc zE0
    sta zE0                         ; 1:6A94 ld e,a
    lda #$E0                        ; 1:6A95 ld a,0e0h                          Y = E0h: 비어 있는 항목 표시 (화면 밖)
    sta (zDE0)                      ; 1:6A97 ld (de),a                          스프라이트 항목 반납
    lda zL0                         ; 1:6A98 ld a,l
    clc                             ; 1:6A99 add a,005h                         다음 스프라이트 항목 (5바이트 간격)
    adc #$05
    sta zL0                         ; 1:6A9B ld l,a
    dec zB0                         ; 1:6A9C djnz L_6A8F                        모든 항목을 반납할 때까지
    bne z_L_6A8F
    rts                             ; 1:6A9E ret

; ---- obj_update_colors   원본 1:6A9F  (원본 파일 2A9Fh)
; 점멸 표시에 맞춰 스프라이트 색을 지우거나 타입의 원래 색으로 되돌린다. 입력: IX. 파괴: AF, B, DE, HL
; +14h = 0이면 색을 모두 0으로 써서 숨긴다. +14h가 0이 아니고 첫 색이 0이면 원래 색을 다시 쓴다.
z_obj_update_colors:
    ldy #$14                        ; 1:6A9F ld a,(ix+014h)                     +14h: 0 = 이번 틱에는 숨김
    lda (zIX),y
                                    ; 1:6AA2 and a
    php                             ; 1:6AA3 ld de,tbl_colors_blink             0이 12개인 색 목록
    ldx #<(d_tbl_colors_blink)
    stx zE0
    ldx #>(d_tbl_colors_blink)
    stx zD0
    plp
    bne *+5                         ; 1:6AA6 jp z,obj_write_sprite_colors       숨길 때: 색 0을 쓰고 끝
    jmp z_obj_write_sprite_colors
    ldy #$25                        ; 1:6AA9 ld a,(ix+025h)                     +25h: 첫 스프라이트의 색
    lda (zIX),y
    and #$7F                        ; 1:6AAC and 07fh                           bit7(색표 반영 완료)은 빼고 본다
    beq r1_6AAE                     ; 1:6AAE ret nz                             색이 남아 있으면 그대로
    rts
r1_6AAE:
    ldx #<(d_tbl_obj_a_colors)      ; 1:6AAF ld de,tbl_obj_a_colors             타입별 색 목록 포인터 표
    stx zE0
    ldx #>(d_tbl_obj_a_colors)
    stx zD0
    jmp z_obj_set_colors            ; 1:6AB2 jp obj_set_colors                  타입의 원래 색으로 되돌린다

; ---- obj_screen_clear_convert   원본 1:6AC1  (원본 파일 2AC1h)
; 적 일괄 파괴: 보이는 일반 적을 플레이어 반대쪽으로 흩어지는 객체(타입 3Ah)로 바꾼다.
; 입력: IX. 파괴: AF, B, DE, HL. 호출: 682Dh(g_screen_clear_now가 0이 아닌 틱).
; 보스전 중이거나, 타입 1Bh 이상이거나, 점멸로 숨은 객체는 바꾸지 않는다.
; 스프라이트 수가 0인 타입(08h)이면 아래 루프가 256번 돌게 되지만, 08h를 만드는 코드는 찾지 못했다.
z_obj_screen_clear_convert:
    lda g_D400                      ; 1:6AC1 ld a,(g_D400)                      진행 중인 보스 번호
                                    ; 1:6AC4 and a
    beq r1_6AC5                     ; 1:6AC5 ret nz                             보스전이면 하지 않음
    rts
r1_6AC5:
    lda (zIX)                       ; 1:6AC6 ld a,(ix+000h)
    cmp #$1B                        ; 1:6AC9 cp 01bh                            일반 적은 타입 1Bh 미만
    bcc r1_6ACB                     ; 1:6ACB ret nc                             보스·폭발·점수 표시 등은 제외
    rts
r1_6ACB:
    ldy #$14                        ; 1:6ACC ld a,(ix+014h)                     +14h: 0 = 지금 숨어 있음
    lda (zIX),y
                                    ; 1:6ACF and a
    bne r1_6AD0                     ; 1:6AD0 ret z
    rts
r1_6AD0:
    ldx zIX+1                       ; 1:6AD1 push ix
    phx
    ldx zIX
    phx
    plx                             ; 1:6AD3 pop hl
    stx zL0
    plx
    stx zH0
    lda zL0                         ; 1:6AD4 ld a,l
    clc                             ; 1:6AD5 add a,024h                         +24h: 첫 스프라이트의 패턴 번호
    adc #$24
    sta zL0                         ; 1:6AD7 ld l,a
; [이식] 객체 타입별 패턴 번호 표(원본 CF00h)가 페이지 가운데(B0h)에서 시작하므로 하위 바이트에 B0h를 더한다.
;        원본 1:6AD8~6ADC: ld e,(ix+000h) / ld d,0cfh
    lda (zIX)                       ; 1:6AD8 ld a,(ix+000h)
    clc                             ; 1:6AD8 add a,0b0h
    adc #$B0
    sta zE0                         ; 1:6AD8 ld e,a
    ldx #>g_type_sprite_base        ; 1:6AD8 ld d,hi(0CF00h)
    stx zD0
    lda (zDE0)                      ; 1:6ADD ld a,(de)                          A = 이 타입의 패턴 시작 번호
    ldy #$20                        ; 1:6ADE ld b,(ix+020h)                     +20h: 스프라이트 수
    sax
    lda (zIX),y
    sta zB0
    sax
z_L_6AE1:
    pha                             ; 1:6AE1 push af
    php
    clc                             ; 1:6AE2 add a,(hl)                         상대 번호에 시작 번호를 더해 둔다 (타입이 바뀌므로)
    adc (zHL0)
    sta (zHL0)                      ; 1:6AE3 ld (hl),a
    ply                             ; 1:6AE4 pop af
    pla
    ldx #<$0005                     ; 1:6AE5 ld de,00005h                       다음 스프라이트 항목
    stx zE0
    stz zD0
    clc                             ; 1:6AE8 add hl,de
    sax
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    sax
    dec zB0                         ; 1:6AE9 djnz L_6AE1                        모든 스프라이트를 바꿀 때까지
    bne z_L_6AE1
    lda #$3A                        ; 1:6AEB ld (ix+000h),03ah                  타입 3Ah = 흩어지는 중
    sta (zIX)
    ldy #$06                        ; 1:6AEF ld (ix+006h),001h                  +06h: 속도 사용
    lda #$01
    sta (zIX),y
    ldy #$0B                        ; 1:6AF3 ld (ix+00bh),000h                  +0Bh: 가속 없음
    cla
    sta (zIX),y
    ldy #$11                        ; 1:6AF7 ld (ix+011h),00ah                  +11h: 10틱 뒤 폭발
    lda #$0A
    sta (zIX),y
    lda #$F0                        ; 1:6AFB ld a,0f0h                          속력 F0h (F0h 이상이면 g_rank를 더하지 않는다)
    jsr z_calc_aimed_velocity_with_speed ; 1:6AFD call calc_aimed_velocity_with_speed 플레이어를 향한 속도: DE = X, HL = Y
    jsr z_neg_de                    ; 1:6B00 call neg_de                        X 방향을 뒤집는다
    jsr z_set_vx                    ; 1:6B03 call set_vx                        +09h/0Ah: X 속도 저장
    ldx zL0                         ; 1:6B06 ex de,hl                           DE = Y 속도
    ldy zE0
    stx zE0
    sty zL0
    ldx zH0
    ldy zD0
    stx zD0
    sty zH0
    jsr z_neg_de                    ; 1:6B07 call neg_de                        Y 방향도 뒤집는다
    bra z_set_vy                    ; 1:6B0A jp set_vy                          +07h/08h: Y 속도 저장

; ---- set_vy   원본 1:792A  (원본 파일 392Ah)
; 객체의 Y 속도를 넣는다. 입력: IX = 객체, DE = 속도(8.8, 아래가 양수). 여러 뱅크에서 부른다.
z_set_vy:
    ldy #$07                        ; 1:792A ld (ix+007h),e                     +07h = Y 속도 소수부
    lda zE0
    sta (zIX),y
    ldy #$08                        ; 1:792D ld (ix+008h),d                     +08h = Y 속도 정수부
    lda zD0
    sta (zIX),y
    rts                             ; 1:7930 ret

; ---- enemyA_apply_shapes   원본 1:6B1F  (원본 파일 2B1Fh)
; 객체 A 10칸 가운데 살아 있는 칸마다 sprite_shape_apply를 부른다. 파괴: AF, BC, DE, HL
; 호출: 뱅크 0 5C90h·5CC6h, 뱅크 6 AF86h(엔딩).
z_enemyA_apply_shapes:
    ldx #<g_enemyA                  ; 1:6B1F ld hl,g_enemyA
    stx zL0
    ldx #>g_enemyA
    stx zH0
    ldx #$0A                        ; 1:6B22 ld b,00ah                          객체 A 10칸
    stx zB0
z_L_6B24:
    ldx zB0                         ; 1:6B24 push bc
    phx
    ldx zC0
    phx
    ldx zH0                         ; 1:6B25 push hl
    phx
    ldx zL0
    phx
    lda (zHL0)                      ; 1:6B26 ld a,(hl)                          타입 0 = 빈 칸
                                    ; 1:6B27 and a
    beq r1_6B28                     ; 1:6B28 call nz,sprite_shape_apply         모양이 바뀐 객체의 스프라이트 배치를 채운다
    jsr z_sprite_shape_apply
r1_6B28:
    plx                             ; 1:6B2B pop hl
    stx zL0
    plx
    stx zH0
    plx                             ; 1:6B2C pop bc
    stx zC0
    plx
    stx zB0
    ldx #<$0080                     ; 1:6B2D ld de,00080h                       적 탄도 객체 A도 칸 간격은 80h
    stx zE0
    stz zD0
    clc                             ; 1:6B30 add hl,de
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    dec zB0                         ; 1:6B31 djnz L_6B24                        다음 칸
    bne z_L_6B24
    rts                             ; 1:6B33 ret

; ---- sprite_shape_apply   원본 1:6B34  (원본 파일 2B34h)
; 객체의 모양 번호(+10h)에 맞춰 스프라이트마다 {Y 차이, X 차이, 패턴 번호}를 채운다.
; 입력: HL = 칸의 시작. 파괴: AF, BC, DE, HL과 HL'. 8000h 창은 뱅크 2여야 한다(모양 표가 뱅크 2에 있다).
; +10h의 bit7은 반영 완료 표시라서, 새 모양 번호를 쓰면 bit7이 꺼져 다음에 다시 반영된다.
; 스프라이트 항목 5바이트: +0 속성표 위치, +1 dy, +2 dx, +3 패턴, +4 색. 첫 항목은 객체 +21h.
; 모양 자료의 첫 바이트가 80h~83h면 정해진 배치에 패턴 번호만, 그 밖의 값이면 3바이트씩 직접 적혀 있다.
z_sprite_shape_apply:
    lda zL0                         ; 1:6B34 ld a,l                             +10h = 모양 번호, bit7 = 이미 반영함
    clc                             ; 1:6B35 add a,010h
    adc #$10
    sta zL0                         ; 1:6B37 ld l,a
    lda (zHL0)                      ; 1:6B38 ld a,(hl)
    bit #$80                        ; 1:6B39 bit 7,a
    beq r1_6B3B                     ; 1:6B3B ret nz                             이미 반영했으면 할 일이 없다
    rts
r1_6B3B:
    sax                             ; 1:6B3C set 7,(hl)                         반영 완료 표시
    lda (zHL0)
    ora #$80
    sta (zHL0)
    sax
    ldx #<(d_tbl_sprite_shape_1-2)  ; 1:6B3E ld de,b02_data_9407                뱅크 2의 모양 포인터 표 (모양 번호는 1부터)
    stx zE0
    ldx #>(d_tbl_sprite_shape_1-2)
    stx zD0
    ldx zH0                         ; 1:6B41 push hl
    phx
    ldx zL0
    phx
    jsr z_read_word_table_de        ; 1:6B42 call read_word_table_de            DE = 모양 자료 주소
    plx                             ; 1:6B45 pop hl
    stx zL0
    plx
    stx zH0
    lda zL0                         ; 1:6B46 ld a,l
    clc                             ; 1:6B47 add a,010h                         +20h: 스프라이트 수
    adc #$10
    sta zL0                         ; 1:6B49 ld l,a
    lda (zHL0)                      ; 1:6B4A ld b,(hl)
    sta zB0
    lda zB0                         ; 1:6B4B ld a,b
                                    ; 1:6B4C and a
    bne r1_6B4D                     ; 1:6B4D ret z                              스프라이트가 없으면 끝
    rts
r1_6B4D:
    inc zL0                         ; 1:6B4E inc l                              +22h: 첫 항목의 dy
    inc zL0                         ; 1:6B4F inc l
    lda (zDE0)                      ; 1:6B50 ld a,(de)                          첫 바이트 = 배치 형식
    cmp #$80                        ; 1:6B51 cp 080h                            80h: 16x32 배치
    bne *+5                         ; 1:6B53 jr z,L_6B83
    jmp z_L_6B83
    cmp #$81                        ; 1:6B55 cp 081h                            81h: 16x16 배치
    bne *+5                         ; 1:6B57 jr z,L_6B7D
    jmp z_L_6B7D
    cmp #$82                        ; 1:6B59 cp 082h                            82h: 32x32 배치
    bne *+5                         ; 1:6B5B jr z,L_6B77
    jmp z_L_6B77
    cmp #$83                        ; 1:6B5D cp 083h                            83h: 32x48 배치
    beq z_L_6B71                    ; 1:6B5F jr z,L_6B71
    ldx #$FF                        ; 1:6B61 ld c,0ffh                          ldi가 BC를 줄여도 B가 바뀌지 않게 C를 크게 둔다
    stx zC0
    inc zE0                         ; 1:6B63 inc de                             형식 바이트를 건너뛴다
    bne m1_6B63
    inc zD0
m1_6B63:

; 직접 지정 형식: 스프라이트마다 dy, dx, 패턴 3바이트를 그대로 복사한다.
z_L_6B64:
    ldx zL0                         ; 1:6B64 ex de,hl                           HL = 모양 자료, DE = 객체 항목
    ldy zE0
    stx zE0
    sty zL0
    ldx zH0
    ldy zD0
    stx zD0
    sty zH0
    lda (zHL0)                      ; 1:6B65 ldi                                dy (Y 차이)
    sta (zDE0)
    inc zL0
    bne m1_6B65l
    inc zH0
m1_6B65l:
    inc zE0
    bne m1_6B65e
    inc zD0
m1_6B65e:
    ldx zC0
    bne m1_6B65c
    dec zB0
m1_6B65c:
    dec zC0
    lda (zHL0)                      ; 1:6B67 ldi                                dx (X 차이)
    sta (zDE0)
    inc zL0
    bne m1_6B67l
    inc zH0
m1_6B67l:
    inc zE0
    bne m1_6B67e
    inc zD0
m1_6B67e:
    ldx zC0
    bne m1_6B67c
    dec zB0
m1_6B67c:
    dec zC0
    lda (zHL0)                      ; 1:6B69 ldi                                패턴 번호
    sta (zDE0)
    inc zL0
    bne m1_6B69l
    inc zH0
m1_6B69l:
    inc zE0
    bne m1_6B69e
    inc zD0
m1_6B69e:
    ldx zC0
    bne m1_6B69c
    dec zB0
m1_6B69c:
    dec zC0
    ldx zL0                         ; 1:6B6B ex de,hl
    ldy zE0
    stx zE0
    sty zL0
    ldx zH0
    ldy zD0
    stx zD0
    sty zH0
    inc zL0                         ; 1:6B6C inc l                              색과 다음 항목의 속성표 위치는 건너뛴다
    inc zL0                         ; 1:6B6D inc l
    dec zB0                         ; 1:6B6E djnz L_6B64                        스프라이트 수만큼
    bne z_L_6B64
    rts                             ; 1:6B70 ret

; 정해진 배치의 {dy, dx} 표를 HL'에 고른다.
z_L_6B71:
                                    ; 1:6B71 exx
    ldx #<(d_spr_preset_83_32x48)   ; 1:6B72 ld hl,spr_preset_83_32x48          형식 83h: 12장
    stx zL1
    ldx #>(d_spr_preset_83_32x48)
    stx zH1
    bra z_L_6B87_x                  ; 1:6B75 jr L_6B87                          배치 채우기로
z_L_6B77:
                                    ; 1:6B77 exx
    ldx #<(d_spr_preset_82_32x32)   ; 1:6B78 ld hl,spr_preset_82_32x32          형식 82h: 8장
    stx zL1
    ldx #>(d_spr_preset_82_32x32)
    stx zH1
    bra z_L_6B87_x                  ; 1:6B7B jr L_6B87                          배치 채우기로
z_L_6B7D:
                                    ; 1:6B7D exx
    ldx #<(d_spr_preset_81_16x16)   ; 1:6B7E ld hl,spr_preset_81_16x16          형식 81h: 2장
    stx zL1
    ldx #>(d_spr_preset_81_16x16)
    stx zH1
    bra z_L_6B87_x                  ; 1:6B81 jr L_6B87                          배치 채우기로
z_L_6B83:
                                    ; 1:6B83 exx
    ldx #<(d_spr_preset_80_16x32)   ; 1:6B84 ld hl,spr_preset_80_16x32          형식 80h: 4장
    stx zL1
    ldx #>(d_spr_preset_80_16x32)
    stx zH1

; 배치 표(HL')의 dy, dx와 모양 자료(DE)의 패턴 번호를 합쳐 항목을 채운다. 반복 수는 객체의 +20h이다.
z_L_6B87_x:
                                    ; 1:6B87 exx                                원래 레지스터로 돌아온다
z_L_6B88:
                                    ; 1:6B88 exx
    lda (zHL1)                      ; 1:6B89 ld a,(hl)                          표에서 dy
    inc zL1                         ; 1:6B8A inc hl
    bne m1_6B8A
    inc zH1
m1_6B8A:
                                    ; 1:6B8B exx
    sta (zHL0)                      ; 1:6B8C ld (hl),a                          항목 +1: dy
    inc zL0                         ; 1:6B8D inc l
                                    ; 1:6B8E exx
    lda (zHL1)                      ; 1:6B8F ld a,(hl)                          표에서 dx
    inc zL1                         ; 1:6B90 inc hl
    bne m1_6B90
    inc zH1
m1_6B90:
                                    ; 1:6B91 exx
    sta (zHL0)                      ; 1:6B92 ld (hl),a                          항목 +2: dx
    inc zL0                         ; 1:6B93 inc l
    inc zE0                         ; 1:6B94 inc de                             첫 바이트(형식) 다음부터 패턴 번호
    bne m1_6B94
    inc zD0
m1_6B94:
    lda (zDE0)                      ; 1:6B95 ld a,(de)
    sta (zHL0)                      ; 1:6B96 ld (hl),a                          항목 +3: 패턴 번호
    inc zL0                         ; 1:6B97 inc l                              색과 속성표 위치를 지나 다음 dy로
    inc zL0                         ; 1:6B98 inc l
    inc zL0                         ; 1:6B99 inc l
    dec zB0                         ; 1:6B9A djnz L_6B88                        스프라이트 수만큼
    bne z_L_6B88
    rts                             ; 1:6B9C ret

; ---- enemyA_sprites_to_sat   원본 1:6BDA  (원본 파일 2BDAh)
; 객체 A 10칸을 스프라이트 속성·색 버퍼에 쓴다. 파괴: AF, BC, DE, HL과 HL'
; 호출: 뱅크 0 5C93h·5CCCh, 뱅크 6 AF89h(엔딩).
z_enemyA_sprites_to_sat:
    ldx #<g_enemyA                  ; 1:6BDA ld hl,g_enemyA
    stx zL0
    ldx #>g_enemyA
    stx zH0
    ldx #$0A                        ; 1:6BDD ld b,00ah                          객체 A 10칸
    stx zB0
    ldx #$01                        ; 1:6BDF ld c,001h                          1 = 타입별 패턴 시작 번호를 더함
    stx zC0
z_L_6BE1:
    ldx zB0                         ; 1:6BE1 push bc
    phx
    ldx zC0
    phx
    ldx zH0                         ; 1:6BE2 push hl
    phx
    ldx zL0
    phx
    lda (zHL0)                      ; 1:6BE3 ld a,(hl)                          타입 0 = 빈 칸
                                    ; 1:6BE4 and a
    beq r1_6BE5                     ; 1:6BE5 call nz,obj_sprites_to_sat         C를 그대로 넘긴다
    jsr z_obj_sprites_to_sat
r1_6BE5:
    plx                             ; 1:6BE8 pop hl
    stx zL0
    plx
    stx zH0
    plx                             ; 1:6BE9 pop bc
    stx zC0
    plx
    stx zB0
    ldx #<$0080                     ; 1:6BEA ld de,00080h                       다음 칸
    stx zE0
    stz zD0
    clc                             ; 1:6BED add hl,de
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    dec zB0                         ; 1:6BEE djnz L_6BE1                        다음 칸
    bne z_L_6BE1
    rts                             ; 1:6BF0 ret

; ---- obj_sprites_to_sat   원본 1:6BF1  (원본 파일 2BF1h)
; 객체 하나의 스프라이트를 속성 버퍼(Y, X, 패턴)와 색 버퍼(16줄)에 쓴다.
; 입력: HL = 칸의 시작, C = 0이면 패턴 시작 번호 없음. g_scratch에 패턴 시작 번호를 둔다.
; 색이 0인 스프라이트는 Y = E1h로 숨긴다. 색 버퍼는 색이 바뀌었을 때만(색 바이트의 bit7 = 0) 다시 쓴다.
z_obj_sprites_to_sat:
    lda zC0                         ; 1:6BF1 ld a,c                             항목은 +21h부터 5바이트씩: 속성표 위치, dy, dx, 패턴, 색
                                    ; 1:6BF2 and a
    beq z_L_6BFD                    ; 1:6BF3 jr z,L_6BFD                        적 탄이면 시작 번호 0
    lda (zHL0)                      ; 1:6BF5 ld a,(hl)                          객체 타입
    ldx #<g_type_sprite_base        ; 1:6BF6 ld de,g_type_sprite_base
    stx zE0
    ldx #>g_type_sprite_base
    stx zD0
    jsr z_add_de_a                  ; 1:6BF9 call add_de_a                      타입별 패턴 시작 번호 표의 항목
    lda (zDE0)                      ; 1:6BFC ld a,(de)
z_L_6BFD:
    sta g_scratch                   ; 1:6BFD ld (g_scratch),a                   패턴 시작 번호 보관
    ldx zH0                         ; 1:6C00 push hl
    phx
    ldx zL0
    phx
                                    ; 1:6C01 exx                                HL'에 객체 주소를 둔다
    plx                             ; 1:6C02 pop hl
    stx zL1
    plx
    stx zH1
    inc zL1                         ; 1:6C03 inc l                              +03h: Y 좌표
    inc zL1                         ; 1:6C04 inc l
    inc zL1                         ; 1:6C05 inc l
                                    ; 1:6C06 exx
    smb5 zL0                        ; 1:6C07 set 5,l                            +20h: 스프라이트 수
    lda (zHL0)                      ; 1:6C09 ld b,(hl)
    sta zB0
    lda zB0                         ; 1:6C0A ld a,b
                                    ; 1:6C0B and a
    bne r1_6C0C                     ; 1:6C0C ret z                              그릴 스프라이트가 없음
    rts
r1_6C0C:
    inc zL0                         ; 1:6C0D inc l                              +21h: 첫 항목

; 스프라이트 한 장씩 처리하는 루프. HL = 항목, HL' = 객체의 Y, DE = 속성 버퍼.
z_L_6C0E:
    ldx zB0                         ; 1:6C0E push bc
    phx
    ldx zC0
    phx
    lda (zHL0)                      ; 1:6C0F ld a,(hl)                          속성표 안의 위치 (4의 배수)
    sta zB0                         ; 1:6C10 ld b,a                             색 버퍼 주소 계산용으로 보관
    inc zL0                         ; 1:6C11 inc l
    ldx #<g_sprite_attrs_enemyA     ; 1:6C12 ld de,g_sprite_attrs_enemyA        객체 A와 적 탄 모두 이 주소가 기준
    stx zE0
    ldx #>g_sprite_attrs_enemyA
    stx zD0
    clc                             ; 1:6C15 add a,e                            DE = 속성 버퍼의 항목
    adc zE0
    sta zE0                         ; 1:6C16 ld e,a
                                    ; 1:6C17 ld c,0ffh
                                    ; 1:6C19 exx
    lda (zHL1)                      ; 1:6C1A ld a,(hl)                          객체의 Y
                                    ; 1:6C1B exx
    clc                             ; 1:6C1C add a,(hl)                         dy를 더한다
    adc (zHL0)
    sta (zDE0)                      ; 1:6C1D ld (de),a                          속성 Y
    inc zL0                         ; 1:6C1E inc l
    inc zE0                         ; 1:6C1F inc de
    bne m1_6C1F
    inc zD0
m1_6C1F:
                                    ; 1:6C20 exx
    inc zL1                         ; 1:6C21 inc l                              +05h(X)를 읽고 다시 +03h로
    inc zL1                         ; 1:6C22 inc l
    lda (zHL1)                      ; 1:6C23 ld a,(hl)                          객체의 X
    dec zL1                         ; 1:6C24 dec l
    dec zL1                         ; 1:6C25 dec l
                                    ; 1:6C26 exx
    clc                             ; 1:6C27 add a,(hl)                         dx를 더한다
    adc (zHL0)
    sta (zDE0)                      ; 1:6C28 ld (de),a                          속성 X
    inc zL0                         ; 1:6C29 inc l
    inc zE0                         ; 1:6C2A inc de
    bne m1_6C2A
    inc zD0
m1_6C2A:
    lda g_scratch                   ; 1:6C2B ld a,(g_scratch)                   패턴 시작 번호
    clc                             ; 1:6C2E add a,(hl)                         + 상대 패턴 번호
    adc (zHL0)
    sta (zDE0)                      ; 1:6C2F ld (de),a                          속성 패턴
    inc zL0                         ; 1:6C30 inc l
    inc zE0                         ; 1:6C31 inc de
    bne m1_6C31
    inc zD0
m1_6C31:
    lda (zHL0)                      ; 1:6C32 ld a,(hl)                          색 바이트
                                    ; 1:6C33 and a
    bne z_L_6C3F                    ; 1:6C34 jr nz,L_6C3F                       색이 있으면 보인다
    dec zE0                         ; 1:6C36 dec e                              속성 Y로 되돌아간다
    dec zE0                         ; 1:6C37 dec e
    dec zE0                         ; 1:6C38 dec e
    lda #$E1                        ; 1:6C39 ld a,0e1h                          색 0: 화면 밖 Y로 숨긴다 (E0h는 빈 항목이라 쓰지 않음)
    sta (zDE0)                      ; 1:6C3B ld (de),a                          속성 Y를 덮어쓴다
    inc zE0                         ; 1:6C3C inc e                              포인터를 제자리로
    inc zE0                         ; 1:6C3D inc e
    inc zE0                         ; 1:6C3E inc e

; 색 버퍼 갱신. 가림 처리로 색 버퍼가 바뀐 뒤 2틱 동안은 색을 강제로 다시 쓴다.
z_L_6C3F:
    lda g_sprite_mask_timer         ; 1:6C3F ld a,(g_sprite_mask_timer)         가림 처리 직후인가
                                    ; 1:6C42 and a
    beq z_L_6C47                    ; 1:6C43 jr z,L_6C47
    lda (zHL0)                      ; 1:6C45 res 7,(hl)                         반영 완료 표시를 꺼서 다시 쓰게 한다
    and #$7F
    sta (zHL0)
z_L_6C47:
    lda (zHL0)                      ; 1:6C47 bit 7,(hl)                         bit7 = 색 버퍼에 이미 반영함
    and #$80
    bne z_L_6C5C                    ; 1:6C49 jr nz,L_6C60                       색이 그대로면 색 버퍼는 건드리지 않는다
    ldx zL0                         ; 1:6C4B ex de,hl
    stx zE0
    ldx zH0
    stx zD0
; [이식] 스프라이트의 색: 원본은 16줄에 한 바이트씩, 여기서는 한 장에 한 바이트만 둔다. 적과 적 탄은 10번째 바이트부터다.
;        원본 1:6C4C~6C55: ld hl,07250h / ld a,b / add a,a / ld c,a / ld b,000h / add hl,bc … 모두 7개
    lda zB0                         ; 1:6C4C ld a,b
    lsr a                           ; 1:6C4C rrca
    lsr a                           ; 1:6C4C rrca
    and #$3F                        ; 1:6C4C and 03fh
    clc                             ; 1:6C4C add a,08ah
    adc #$8A
    sta zL0                         ; 1:6C4C ld l,a
    ldx #>g_sprite_attrs            ; 1:6C4C ld h,hi(0E600h)
    stx zH0
    ldx zL0                         ; 1:6C56 ex de,hl                           DE = 색 버퍼, HL = 색 바이트
    ldy zE0
    stx zE0
    sty zL0
    ldx zH0
    ldy zD0
    stx zD0
    sty zH0
    lda (zHL0)                      ; 1:6C57 ld a,(hl)                          bit7이 꺼진 색 값
    sax                             ; 1:6C58 set 7,(hl)                         반영 완료 표시
    lda (zHL0)
    ora #$80
    sta (zHL0)
    sax
; [이식] 위와 같은 까닭으로 16줄을 채우는 반복이 한 번 쓰기가 됐다.
;        원본 1:6C5A~6C5F: ld b,010h / ld (de),a / inc e / djnz L_6C5C
    sta (zDE0)                      ; 1:6C5A ld (de),a
z_L_6C5C:
    plx                             ; 1:6C60 pop bc
    stx zC0
    plx
    stx zB0
    inc zL0                         ; 1:6C61 inc l                              다음 스프라이트 항목
    dec zB0                         ; 1:6C62 djnz L_6C0E                        다음 스프라이트
    beq *+5
    jmp z_L_6C0E
    rts                             ; 1:6C64 ret

; ---- object_a_alloc   원본 1:6D62  (원본 파일 2D62h)
; 인자 0으로 객체 A를 만드는 입구. 입력: C = 타입, E = Y, D = X. 아래로 이어진다.
z_object_a_alloc:
    cla                             ; 1:6D62 xor a
    sta zB0                         ; 1:6D63 ld b,a                             B = 인자 0

; ---- object_a_alloc_with_param   원본 1:6D64  (원본 파일 2D64h)
; 객체 A를 하나 만든다: 빈 칸 찾기 → 스프라이트 항목 확보 → 필드 초기화 → 타입별 초기화.
; 입력: B = 인자(+15h), C = 타입, E = Y, D = X. 출력: g_alloc_ok = 1 성공, 0 실패.
; 파괴: AF, BC, DE, HL, IX(= 새 객체). 뱅크 2, 3, 6의 적·보스 코드가 부른다.
; 임시 변수: g_scratch 타입, E801h 좌표(Y, X), E803h 칸 주소, E805h 인자.
    lda zB0                         ; 1:6D64 ld a,b
    sta g_scratch+5                 ; 1:6D65 ld (0e805h),a                      인자 보관
    cla                             ; 1:6D68 xor a
    sta g_alloc_ok                  ; 1:6D69 ld (g_alloc_ok),a                  우선 실패로 둔다
    lda zC0                         ; 1:6D6C ld a,c
    sta g_scratch                   ; 1:6D6D ld (g_scratch),a                   타입 보관
    ldx zE0                         ; 1:6D70 ld (0e801h),de                     좌표 보관
    stx g_scratch+1
    ldx zD0
    stx g_scratch+1+1
    ldx #<g_enemyA                  ; 1:6D74 ld hl,g_enemyA
    stx zL0
    ldx #>g_enemyA
    stx zH0
    ldx #<$0080                     ; 1:6D77 ld de,00080h
    stx zE0
    stz zD0
    ldx #$0A                        ; 1:6D7A ld b,00ah                          객체 A 10칸
    stx zB0
    cla                             ; 1:6D7C xor a
z_L_6D7D:
    cmp (zHL0)                      ; 1:6D7D cp (hl)                            타입 0 = 빈 칸
    beq z_L_6D84                    ; 1:6D7E jr z,L_6D84
    clc                             ; 1:6D80 add hl,de
    sax
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    sax
    dec zB0                         ; 1:6D81 djnz L_6D7D
    bne z_L_6D7D
    rts                             ; 1:6D83 ret                                빈 칸이 없음 (g_alloc_ok = 0)

; 빈 칸을 찾은 뒤: 타입별 스프라이트 수를 읽고 0장, 1장, 2장 이상으로 나눈다.
z_L_6D84:
    ldx zH0                         ; 1:6D84 push hl
    phx
    ldx zL0
    phx
    plx                             ; 1:6D85 pop ix                             IX = 새 객체
    stx zIX
    plx
    stx zIX+1
    ldx zL0                         ; 1:6D87 ld (0e803h),hl                     칸 주소 보관
    stx g_scratch+3
    ldx zH0
    stx g_scratch+3+1
    lda g_scratch                   ; 1:6D8A ld a,(g_scratch)                   타입
    ldx #<(d_tbl_object_a_sprite_count) ; 1:6D8D ld hl,tbl_object_a_sprite_count
    stx zL0
    ldx #>(d_tbl_object_a_sprite_count)
    stx zH0
    jsr z_add_hl_a                  ; 1:6D90 call add_hl_a                      스프라이트 수 표 + 타입
    lda (zHL0)                      ; 1:6D93 ld a,(hl)                          이 타입의 스프라이트 수
    ldy #$20                        ; 1:6D94 ld (ix+020h),a                     +20h: 스프라이트 수
    sta (zIX),y
    sta zC0                         ; 1:6D97 ld c,a                             C = 앞으로 확보할 수
    ora #$00                        ; 1:6D98 and a
    bne *+5                         ; 1:6D99 jp z,L_6E25                        0장이면 항목을 확보하지 않는다
    jmp z_L_6E25
    dec a                           ; 1:6D9C dec a
    bne *+5                         ; 1:6D9D jr z,L_6E06                        1장이면 아무 빈 항목이나 쓴다
    jmp z_L_6E06

; 2장 이상: 속성표를 두 항목씩 묶어 훑으며 짝으로 확보한다(두 장을 겹쳐 색을 늘리므로 이웃해야 한다).
; E = 확보한 스프라이트 번호, D = 속성표 안의 위치, B = 남은 항목 수, C = 더 필요한 수.
; 버그: 짝의 첫 항목만 비어 있으면 E1h로 예약한 채 다음 짝으로 넘어가, 그 항목은 반납되지 않고 남는다.
    stz zE0                         ; 1:6D9F ld de,00000h
    stz zD0
    ldx #<g_sprite_attrs_enemyA     ; 1:6DA2 ld hl,g_sprite_attrs_enemyA        객체 A 몫의 첫 항목 (10번 스프라이트)
    stx zL0
    ldx #>g_sprite_attrs_enemyA
    stx zH0
    lda g_enemyA_sat_count          ; 1:6DA5 ld a,(g_enemyA_sat_count)          이 지역에서 객체 A가 쓸 항목 수 (모두 짝수)
    sta zB0                         ; 1:6DA8 ld b,a
z_L_6DA9:
    lda (zHL0)                      ; 1:6DA9 ld a,(hl)
    cmp #$E0                        ; 1:6DAA cp 0e0h                            E0h = 빈 항목
    bne z_L_6DDC                    ; 1:6DAC jr nz,L_6DDC                       첫 항목이 사용 중: 다음 짝으로
    lda #$E1                        ; 1:6DAE ld (hl),0e1h                       E1h = 예약됨 (화면 밖)
    sta (zHL0)
    jsr z_obj_set_sprite_sat_slot   ; 1:6DB0 call obj_set_sprite_sat_slot       스프라이트 E의 속성표 위치 = D
    dec zC0                         ; 1:6DB3 dec c                              필요한 수를 모두 확보했나 (홀수일 때 마지막 한 장)
    bne *+5                         ; 1:6DB4 jr z,L_6E25                        끝났으면 초기화로
    jmp z_L_6E25
    inc zC0                         ; 1:6DB6 inc c                              아니면 되돌리고 짝의 둘째 항목을 본다
    ldx zH0                         ; 1:6DB7 push hl                            첫 항목 주소 보관
    phx
    ldx zL0
    phx
    inc zL0                         ; 1:6DB8 inc l
    inc zL0                         ; 1:6DB9 inc l
    inc zL0                         ; 1:6DBA inc l
    inc zL0                         ; 1:6DBB inc l
    lda (zHL0)                      ; 1:6DBC ld a,(hl)
    cmp #$E0                        ; 1:6DBD cp 0e0h                            둘째 항목도 비었나
    php                             ; 1:6DBF pop hl
    ply
    plx
    stx zL0
    plx
    stx zH0
    phy
    plp
    bne z_L_6DDC                    ; 1:6DC0 jr nz,L_6DDC                       사용 중이면 첫 항목은 E1h로 남겨 두고 다음 짝으로
    ldx zB0                         ; 1:6DC2 push bc
    phx
    ldx zC0
    phx
    ldx #$02                        ; 1:6DC3 ld b,002h                          짝의 두 항목
    stx zB0
z_L_6DC5:
    lda #$E1                        ; 1:6DC5 ld (hl),0e1h                       예약 (첫 항목은 다시 씀)
    sta (zHL0)
    jsr z_obj_set_sprite_sat_slot   ; 1:6DC7 call obj_set_sprite_sat_slot       속성표 위치 기록
    inc zE0                         ; 1:6DCA inc e                              다음 스프라이트 번호
    inc zD0                         ; 1:6DCB inc d                              속성표 위치 += 4
    inc zD0                         ; 1:6DCC inc d
    inc zD0                         ; 1:6DCD inc d
    inc zD0                         ; 1:6DCE inc d
    inc zL0                         ; 1:6DCF inc l                              속성표 포인터 += 4
    inc zL0                         ; 1:6DD0 inc l
    inc zL0                         ; 1:6DD1 inc l
    inc zL0                         ; 1:6DD2 inc l
    dec zB0                         ; 1:6DD3 djnz L_6DC5
    bne z_L_6DC5
    plx                             ; 1:6DD5 pop bc
    stx zC0
    plx
    stx zB0
    dec zC0                         ; 1:6DD6 dec c                              두 장 확보
    dec zC0                         ; 1:6DD7 dec c
    bne *+5                         ; 1:6DD8 jr z,L_6E25                        모두 확보했으면 초기화로
    jmp z_L_6E25
    bra z_L_6DE4                    ; 1:6DDA jr L_6DE4                          다음 짝으로 (포인터는 이미 옮겼음)

; 짝 하나를 건너뛴다.
z_L_6DDC:
    lda #$08                        ; 1:6DDC ld a,008h                          두 항목 = 8바이트
    clc                             ; 1:6DDE add a,l
    adc zL0
    sta zL0                         ; 1:6DDF ld l,a
    lda #$08                        ; 1:6DE0 ld a,008h                          속성표 위치도 8 증가
    clc                             ; 1:6DE2 add a,d
    adc zD0
    sta zD0                         ; 1:6DE3 ld d,a
z_L_6DE4:
    dec zB0                         ; 1:6DE4 dec b                              dec와 djnz로 남은 항목 수를 2씩 줄인다
    dec zB0                         ; 1:6DE5 djnz L_6DA9                        남은 짝이 있으면 계속
    bne z_L_6DA9

; 항목이 모자라 실패: 이미 확보한 항목을 반납하고 g_alloc_ok = 0인 채 끝낸다.
    ldy #$20                        ; 1:6DE7 ld a,(ix+020h)
    lda (zIX),y
    sec                             ; 1:6DEA sub c                              확보한 수 = 필요한 수 - 남은 수
    sbc zC0
    bne r1_6DEB                     ; 1:6DEB ret z                              확보한 것이 없으면 그대로 끝
    rts
r1_6DEB:
    sta zB0                         ; 1:6DEC ld b,a
    ldx g_scratch+3                 ; 1:6DED ld de,(0e803h)                     만들던 객체의 칸
    stx zE0
    ldx g_scratch+3+1
    stx zD0
    lda zE0                         ; 1:6DF1 ld a,e
    clc                             ; 1:6DF2 add a,021h                         +21h: 첫 스프라이트의 속성표 위치
    adc #$21
    sta zE0                         ; 1:6DF4 ld e,a
z_L_6DF5:
    ldx #<g_sprite_attrs_enemyA     ; 1:6DF5 ld hl,g_sprite_attrs_enemyA
    stx zL0
    ldx #>g_sprite_attrs_enemyA
    stx zH0
    lda (zDE0)                      ; 1:6DF8 ld a,(de)                          확보했던 속성표 위치
    jsr z_add_hl_a                  ; 1:6DF9 call add_hl_a                      속성 버퍼의 항목 주소
    lda #$E0                        ; 1:6DFC ld (hl),0e0h                       빈 항목으로 되돌린다
    sta (zHL0)
    inc zE0                         ; 1:6DFE inc e                              다음 스프라이트 항목 (5바이트 간격)
    inc zE0                         ; 1:6DFF inc e
    inc zE0                         ; 1:6E00 inc e
    inc zE0                         ; 1:6E01 inc e
    inc zE0                         ; 1:6E02 inc e
    dec zB0                         ; 1:6E03 djnz L_6DF5                        확보한 수만큼 반납
    bne z_L_6DF5
    rts                             ; 1:6E05 ret

; 1장: 비어 있는 항목을 앞에서부터 하나 찾는다.
z_L_6E06:
    stz zE0                         ; 1:6E06 ld de,00000h
    stz zD0
    ldx #<g_sprite_attrs_enemyA     ; 1:6E09 ld hl,g_sprite_attrs_enemyA
    stx zL0
    ldx #>g_sprite_attrs_enemyA
    stx zH0
    lda g_enemyA_sat_count          ; 1:6E0C ld a,(g_enemyA_sat_count)          객체 A가 쓸 항목 수
    sta zB0                         ; 1:6E0F ld b,a
z_L_6E10:
    lda (zHL0)                      ; 1:6E10 ld a,(hl)
    cmp #$E0                        ; 1:6E11 cp 0e0h                            E0h = 빈 항목
    beq z_L_6E20                    ; 1:6E13 jr z,L_6E20
    inc zD0                         ; 1:6E15 inc d                              속성표 위치 += 4
    inc zD0                         ; 1:6E16 inc d
    inc zD0                         ; 1:6E17 inc d
    inc zD0                         ; 1:6E18 inc d
    inc zL0                         ; 1:6E19 inc l                              속성표 포인터 += 4
    inc zL0                         ; 1:6E1A inc l
    inc zL0                         ; 1:6E1B inc l
    inc zL0                         ; 1:6E1C inc l
    dec zB0                         ; 1:6E1D djnz L_6E10                        다음 항목
    bne z_L_6E10
    rts                             ; 1:6E1F ret                                빈 항목이 없음: 실패
z_L_6E20:
    lda #$E1                        ; 1:6E20 ld (hl),0e1h                       예약 (화면 밖)
    sta (zHL0)
    jsr z_obj_set_sprite_sat_slot   ; 1:6E22 call obj_set_sprite_sat_slot       스프라이트 0의 속성표 위치 기록

; 확보 성공: 공통 필드를 채운다. 여기서 정하지 않는 필드에는 앞 객체의 값이 남아 있을 수 있다.
z_L_6E25:
    lda #$01                        ; 1:6E25 ld a,001h
    sta g_alloc_ok                  ; 1:6E27 ld (g_alloc_ok),a                  생성 성공 표시
    ldx g_scratch+3                 ; 1:6E2A ld hl,(0e803h)
    stx zL0
    ldx g_scratch+3+1
    stx zH0
    lda g_scratch                   ; 1:6E2D ld a,(g_scratch)
    sta (zHL0)                      ; 1:6E30 ld (hl),a                          +00h: 타입
    cla                             ; 1:6E31 xor a
    inc zL0                         ; 1:6E32 inc l
    sta (zHL0)                      ; 1:6E33 ld (hl),a                          +01h: 단계 0
    ldx g_scratch+1                 ; 1:6E34 ld de,(0e801h)                     E = Y, D = X (보관해 둔 좌표)
    stx zE0
    ldx g_scratch+1+1
    stx zD0
    inc zL0                         ; 1:6E38 inc l
    sta (zHL0)                      ; 1:6E39 ld (hl),a                          +02h: Y 소수부 0
    inc zL0                         ; 1:6E3A inc l
    sax                             ; 1:6E3B ld (hl),e                          +03h: Y 정수부
    lda zE0
    sta (zHL0)
    sax
    inc zL0                         ; 1:6E3C inc l
    sta (zHL0)                      ; 1:6E3D ld (hl),a                          +04h: X 소수부 0
    inc zL0                         ; 1:6E3E inc l
    sax                             ; 1:6E3F ld (hl),d                          +05h: X 정수부
    lda zD0
    sta (zHL0)
    sax
    inc zL0                         ; 1:6E40 inc l
    sax                             ; 1:6E41 ld (hl),001h                       +06h: 속도 사용
    lda #$01
    sta (zHL0)
    sax
    ldy #$0B                        ; 1:6E43 ld (ix+00bh),a                     +0Bh: 가속 사용 안 함
    sta (zIX),y
    lda g_scratch                   ; 1:6E46 ld a,(g_scratch)
    ldx #<(d_tbl_obj_a_health_base) ; 1:6E49 ld hl,tbl_obj_a_health_base
    stx zL0
    ldx #>(d_tbl_obj_a_health_base)
    stx zH0
    jsr z_add_hl_a                  ; 1:6E4C call add_hl_a                      체력 표 + 타입
    lda (zHL0)                      ; 1:6E4F ld a,(hl)
    ldy #$12                        ; 1:6E50 ld (ix+012h),a                     +12h: 체력
    sta (zIX),y
    ldy #$13                        ; 1:6E53 ld (ix+013h),000h                  +13h: 피격 플래그 없음
    cla
    sta (zIX),y
    ldy #$14                        ; 1:6E57 ld (ix+014h),001h                  +14h: 보임
    lda #$01
    sta (zIX),y
    lda g_scratch+5                 ; 1:6E5B ld a,(0e805h)                      보관해 둔 인자
    ldy #$15                        ; 1:6E5E ld (ix+015h),a                     +15h: 생성 인자 (아이템 번호나 무리 번호)
    sta (zIX),y
    lda g_scratch                   ; 1:6E61 ld a,(g_scratch)
    stz zB0                         ; 1:6E64 ld b,000h                          타입 1Bh 이상은 +16h = 0
    cmp #$1B                        ; 1:6E66 cp 01bh                            표는 타입 1Ah까지만 있다
    bcs z_L_6E71                    ; 1:6E68 jr nc,L_6E71
    ldx #<(d_tbl_obj_a_f16_base)    ; 1:6E6A ld hl,tbl_obj_a_f16_base
    stx zL0
    ldx #>(d_tbl_obj_a_f16_base)
    stx zH0
    jsr z_add_hl_a                  ; 1:6E6D call add_hl_a                      +16h 값의 표 + 타입
    lda (zHL0)                      ; 1:6E70 ld b,(hl)
    sta zB0
z_L_6E71:
    ldy #$16                        ; 1:6E71 ld (ix+016h),b                     +16h: 타입 1Bh 미만에서 읽는 코드를 찾지 못함 (용도 미확인)
    lda zB0
    sta (zIX),y
    ldx #<(d_tbl_obj_a_colors)      ; 1:6E74 ld de,tbl_obj_a_colors
    stx zE0
    ldx #>(d_tbl_obj_a_colors)
    stx zD0
    jsr z_obj_set_colors            ; 1:6E77 call obj_set_colors                타입의 색 목록을 적용
    lda (zIX)                       ; 1:6E7A ld a,(ix+000h)
    dec a                           ; 1:6E7D dec a                              표는 타입 1부터 시작한다
    asl a                           ; 1:6E7E call jump_inline_table             타입별 초기화 루틴으로 (끝나면 생성을 부른 곳으로 돌아감)
    tax
    jmp (t_1_6E7E,x)

; z_object_a_alloc_x = 원본 1:6D62 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_object_a_alloc_x:
    cla                             ; 1:6D62 xor a
    sta zB1                         ; 1:6D63 ld b,a                             B = 인자 0
    lda zB1                         ; 1:6D64 ld a,b
    sta g_scratch+5                 ; 1:6D65 ld (0e805h),a                      인자 보관
    cla                             ; 1:6D68 xor a
    sta g_alloc_ok                  ; 1:6D69 ld (g_alloc_ok),a                  우선 실패로 둔다
    lda zC1                         ; 1:6D6C ld a,c
    sta g_scratch                   ; 1:6D6D ld (g_scratch),a                   타입 보관
    ldx zE1                         ; 1:6D70 ld (0e801h),de                     좌표 보관
    stx g_scratch+1
    ldx zD1
    stx g_scratch+1+1
    ldx #<g_enemyA                  ; 1:6D74 ld hl,g_enemyA
    stx zL1
    ldx #>g_enemyA
    stx zH1
    ldx #<$0080                     ; 1:6D77 ld de,00080h
    stx zE1
    stz zD1
    ldx #$0A                        ; 1:6D7A ld b,00ah                          객체 A 10칸
    stx zB1
    cla                             ; 1:6D7C xor a

; z_L_6D7D_x = 원본 1:6D7D (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_6D7D_x:
    cmp (zHL1)                      ; 1:6D7D cp (hl)                            타입 0 = 빈 칸
    beq z_L_6D84_x                  ; 1:6D7E jr z,L_6D84
    clc                             ; 1:6D80 add hl,de
    sax
    lda zL1
    adc zE1
    sta zL1
    lda zH1
    adc zD1
    sta zH1
    sax
    dec zB1                         ; 1:6D81 djnz L_6D7D
    bne z_L_6D7D_x
    rts                             ; 1:6D83 ret                                빈 칸이 없음 (g_alloc_ok = 0)

; z_L_6D84_x = 원본 1:6D84 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_6D84_x:
    ldx zH1                         ; 1:6D84 push hl
    phx
    ldx zL1
    phx
    plx                             ; 1:6D85 pop ix                             IX = 새 객체
    stx zIX
    plx
    stx zIX+1
    ldx zL1                         ; 1:6D87 ld (0e803h),hl                     칸 주소 보관
    stx g_scratch+3
    ldx zH1
    stx g_scratch+3+1
    lda g_scratch                   ; 1:6D8A ld a,(g_scratch)                   타입
    ldx #<(d_tbl_object_a_sprite_count) ; 1:6D8D ld hl,tbl_object_a_sprite_count
    stx zL1
    ldx #>(d_tbl_object_a_sprite_count)
    stx zH1
    jsr z_add_hl_a_x                ; 1:6D90 call add_hl_a                      스프라이트 수 표 + 타입
    lda (zHL1)                      ; 1:6D93 ld a,(hl)                          이 타입의 스프라이트 수
    ldy #$20                        ; 1:6D94 ld (ix+020h),a                     +20h: 스프라이트 수
    sta (zIX),y
    sta zC1                         ; 1:6D97 ld c,a                             C = 앞으로 확보할 수
    ora #$00                        ; 1:6D98 and a
    bne *+5                         ; 1:6D99 jp z,L_6E25                        0장이면 항목을 확보하지 않는다
    jmp z_L_6E25_x
    dec a                           ; 1:6D9C dec a
    bne *+5                         ; 1:6D9D jr z,L_6E06                        1장이면 아무 빈 항목이나 쓴다
    jmp z_L_6E06_x
    stz zE1                         ; 1:6D9F ld de,00000h
    stz zD1
    ldx #<g_sprite_attrs_enemyA     ; 1:6DA2 ld hl,g_sprite_attrs_enemyA        객체 A 몫의 첫 항목 (10번 스프라이트)
    stx zL1
    ldx #>g_sprite_attrs_enemyA
    stx zH1
    lda g_enemyA_sat_count          ; 1:6DA5 ld a,(g_enemyA_sat_count)          이 지역에서 객체 A가 쓸 항목 수 (모두 짝수)
    sta zB1                         ; 1:6DA8 ld b,a

; z_L_6DA9_x = 원본 1:6DA9 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_6DA9_x:
    lda (zHL1)                      ; 1:6DA9 ld a,(hl)
    cmp #$E0                        ; 1:6DAA cp 0e0h                            E0h = 빈 항목
    bne z_L_6DDC_x                  ; 1:6DAC jr nz,L_6DDC                       첫 항목이 사용 중: 다음 짝으로
    lda #$E1                        ; 1:6DAE ld (hl),0e1h                       E1h = 예약됨 (화면 밖)
    sta (zHL1)
    jsr z_obj_set_sprite_sat_slot_x ; 1:6DB0 call obj_set_sprite_sat_slot       스프라이트 E의 속성표 위치 = D
    dec zC1                         ; 1:6DB3 dec c                              필요한 수를 모두 확보했나 (홀수일 때 마지막 한 장)
    bne *+5                         ; 1:6DB4 jr z,L_6E25                        끝났으면 초기화로
    jmp z_L_6E25_x
    inc zC1                         ; 1:6DB6 inc c                              아니면 되돌리고 짝의 둘째 항목을 본다
    ldx zH1                         ; 1:6DB7 push hl                            첫 항목 주소 보관
    phx
    ldx zL1
    phx
    inc zL1                         ; 1:6DB8 inc l
    inc zL1                         ; 1:6DB9 inc l
    inc zL1                         ; 1:6DBA inc l
    inc zL1                         ; 1:6DBB inc l
    lda (zHL1)                      ; 1:6DBC ld a,(hl)
    cmp #$E0                        ; 1:6DBD cp 0e0h                            둘째 항목도 비었나
    php                             ; 1:6DBF pop hl
    ply
    plx
    stx zL1
    plx
    stx zH1
    phy
    plp
    bne z_L_6DDC_x                  ; 1:6DC0 jr nz,L_6DDC                       사용 중이면 첫 항목은 E1h로 남겨 두고 다음 짝으로
    ldx zB1                         ; 1:6DC2 push bc
    phx
    ldx zC1
    phx
    ldx #$02                        ; 1:6DC3 ld b,002h                          짝의 두 항목
    stx zB1

; z_L_6DC5_x = 원본 1:6DC5 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_6DC5_x:
    lda #$E1                        ; 1:6DC5 ld (hl),0e1h                       예약 (첫 항목은 다시 씀)
    sta (zHL1)
    jsr z_obj_set_sprite_sat_slot_x ; 1:6DC7 call obj_set_sprite_sat_slot       속성표 위치 기록
    inc zE1                         ; 1:6DCA inc e                              다음 스프라이트 번호
    inc zD1                         ; 1:6DCB inc d                              속성표 위치 += 4
    inc zD1                         ; 1:6DCC inc d
    inc zD1                         ; 1:6DCD inc d
    inc zD1                         ; 1:6DCE inc d
    inc zL1                         ; 1:6DCF inc l                              속성표 포인터 += 4
    inc zL1                         ; 1:6DD0 inc l
    inc zL1                         ; 1:6DD1 inc l
    inc zL1                         ; 1:6DD2 inc l
    dec zB1                         ; 1:6DD3 djnz L_6DC5
    bne z_L_6DC5_x
    plx                             ; 1:6DD5 pop bc
    stx zC1
    plx
    stx zB1
    dec zC1                         ; 1:6DD6 dec c                              두 장 확보
    dec zC1                         ; 1:6DD7 dec c
    bne *+5                         ; 1:6DD8 jr z,L_6E25                        모두 확보했으면 초기화로
    jmp z_L_6E25_x
    bra z_L_6DE4_x                  ; 1:6DDA jr L_6DE4                          다음 짝으로 (포인터는 이미 옮겼음)

; z_L_6DDC_x = 원본 1:6DDC (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_6DDC_x:
    lda #$08                        ; 1:6DDC ld a,008h                          두 항목 = 8바이트
    clc                             ; 1:6DDE add a,l
    adc zL1
    sta zL1                         ; 1:6DDF ld l,a
    lda #$08                        ; 1:6DE0 ld a,008h                          속성표 위치도 8 증가
    clc                             ; 1:6DE2 add a,d
    adc zD1
    sta zD1                         ; 1:6DE3 ld d,a

; z_L_6DE4_x = 원본 1:6DE4 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_6DE4_x:
    dec zB1                         ; 1:6DE4 dec b                              dec와 djnz로 남은 항목 수를 2씩 줄인다
    dec zB1                         ; 1:6DE5 djnz L_6DA9                        남은 짝이 있으면 계속
    bne z_L_6DA9_x
    ldy #$20                        ; 1:6DE7 ld a,(ix+020h)
    lda (zIX),y
    sec                             ; 1:6DEA sub c                              확보한 수 = 필요한 수 - 남은 수
    sbc zC1
    bne r1_6DEB_2                   ; 1:6DEB ret z                              확보한 것이 없으면 그대로 끝
    rts
r1_6DEB_2:
    sta zB1                         ; 1:6DEC ld b,a
    ldx g_scratch+3                 ; 1:6DED ld de,(0e803h)                     만들던 객체의 칸
    stx zE1
    ldx g_scratch+3+1
    stx zD1
    lda zE1                         ; 1:6DF1 ld a,e
    clc                             ; 1:6DF2 add a,021h                         +21h: 첫 스프라이트의 속성표 위치
    adc #$21
    sta zE1                         ; 1:6DF4 ld e,a

; z_L_6DF5_x = 원본 1:6DF5 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_6DF5_x:
    ldx #<g_sprite_attrs_enemyA     ; 1:6DF5 ld hl,g_sprite_attrs_enemyA
    stx zL1
    ldx #>g_sprite_attrs_enemyA
    stx zH1
    lda (zDE1)                      ; 1:6DF8 ld a,(de)                          확보했던 속성표 위치
    jsr z_add_hl_a_x                ; 1:6DF9 call add_hl_a                      속성 버퍼의 항목 주소
    lda #$E0                        ; 1:6DFC ld (hl),0e0h                       빈 항목으로 되돌린다
    sta (zHL1)
    inc zE1                         ; 1:6DFE inc e                              다음 스프라이트 항목 (5바이트 간격)
    inc zE1                         ; 1:6DFF inc e
    inc zE1                         ; 1:6E00 inc e
    inc zE1                         ; 1:6E01 inc e
    inc zE1                         ; 1:6E02 inc e
    dec zB1                         ; 1:6E03 djnz L_6DF5                        확보한 수만큼 반납
    bne z_L_6DF5_x
    rts                             ; 1:6E05 ret

; z_L_6E06_x = 원본 1:6E06 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_6E06_x:
    stz zE1                         ; 1:6E06 ld de,00000h
    stz zD1
    ldx #<g_sprite_attrs_enemyA     ; 1:6E09 ld hl,g_sprite_attrs_enemyA
    stx zL1
    ldx #>g_sprite_attrs_enemyA
    stx zH1
    lda g_enemyA_sat_count          ; 1:6E0C ld a,(g_enemyA_sat_count)          객체 A가 쓸 항목 수
    sta zB1                         ; 1:6E0F ld b,a

; z_L_6E10_x = 원본 1:6E10 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_6E10_x:
    lda (zHL1)                      ; 1:6E10 ld a,(hl)
    cmp #$E0                        ; 1:6E11 cp 0e0h                            E0h = 빈 항목
    beq z_L_6E20_x                  ; 1:6E13 jr z,L_6E20
    inc zD1                         ; 1:6E15 inc d                              속성표 위치 += 4
    inc zD1                         ; 1:6E16 inc d
    inc zD1                         ; 1:6E17 inc d
    inc zD1                         ; 1:6E18 inc d
    inc zL1                         ; 1:6E19 inc l                              속성표 포인터 += 4
    inc zL1                         ; 1:6E1A inc l
    inc zL1                         ; 1:6E1B inc l
    inc zL1                         ; 1:6E1C inc l
    dec zB1                         ; 1:6E1D djnz L_6E10                        다음 항목
    bne z_L_6E10_x
    rts                             ; 1:6E1F ret                                빈 항목이 없음: 실패

; z_L_6E20_x = 원본 1:6E20 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_6E20_x:
    lda #$E1                        ; 1:6E20 ld (hl),0e1h                       예약 (화면 밖)
    sta (zHL1)
    jsr z_obj_set_sprite_sat_slot_x ; 1:6E22 call obj_set_sprite_sat_slot       스프라이트 0의 속성표 위치 기록

; z_L_6E25_x = 원본 1:6E25 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_6E25_x:
    lda #$01                        ; 1:6E25 ld a,001h
    sta g_alloc_ok                  ; 1:6E27 ld (g_alloc_ok),a                  생성 성공 표시
    ldx g_scratch+3                 ; 1:6E2A ld hl,(0e803h)
    stx zL1
    ldx g_scratch+3+1
    stx zH1
    lda g_scratch                   ; 1:6E2D ld a,(g_scratch)
    sta (zHL1)                      ; 1:6E30 ld (hl),a                          +00h: 타입
    cla                             ; 1:6E31 xor a
    inc zL1                         ; 1:6E32 inc l
    sta (zHL1)                      ; 1:6E33 ld (hl),a                          +01h: 단계 0
    ldx g_scratch+1                 ; 1:6E34 ld de,(0e801h)                     E = Y, D = X (보관해 둔 좌표)
    stx zE1
    ldx g_scratch+1+1
    stx zD1
    inc zL1                         ; 1:6E38 inc l
    sta (zHL1)                      ; 1:6E39 ld (hl),a                          +02h: Y 소수부 0
    inc zL1                         ; 1:6E3A inc l
    sax                             ; 1:6E3B ld (hl),e                          +03h: Y 정수부
    lda zE1
    sta (zHL1)
    sax
    inc zL1                         ; 1:6E3C inc l
    sta (zHL1)                      ; 1:6E3D ld (hl),a                          +04h: X 소수부 0
    inc zL1                         ; 1:6E3E inc l
    sax                             ; 1:6E3F ld (hl),d                          +05h: X 정수부
    lda zD1
    sta (zHL1)
    sax
    inc zL1                         ; 1:6E40 inc l
    sax                             ; 1:6E41 ld (hl),001h                       +06h: 속도 사용
    lda #$01
    sta (zHL1)
    sax
    ldy #$0B                        ; 1:6E43 ld (ix+00bh),a                     +0Bh: 가속 사용 안 함
    sta (zIX),y
    lda g_scratch                   ; 1:6E46 ld a,(g_scratch)
    ldx #<(d_tbl_obj_a_health_base) ; 1:6E49 ld hl,tbl_obj_a_health_base
    stx zL1
    ldx #>(d_tbl_obj_a_health_base)
    stx zH1
    jsr z_add_hl_a_x                ; 1:6E4C call add_hl_a                      체력 표 + 타입
    lda (zHL1)                      ; 1:6E4F ld a,(hl)
    ldy #$12                        ; 1:6E50 ld (ix+012h),a                     +12h: 체력
    sta (zIX),y
    ldy #$13                        ; 1:6E53 ld (ix+013h),000h                  +13h: 피격 플래그 없음
    cla
    sta (zIX),y
    ldy #$14                        ; 1:6E57 ld (ix+014h),001h                  +14h: 보임
    lda #$01
    sta (zIX),y
    lda g_scratch+5                 ; 1:6E5B ld a,(0e805h)                      보관해 둔 인자
    ldy #$15                        ; 1:6E5E ld (ix+015h),a                     +15h: 생성 인자 (아이템 번호나 무리 번호)
    sta (zIX),y
    lda g_scratch                   ; 1:6E61 ld a,(g_scratch)
    stz zB1                         ; 1:6E64 ld b,000h                          타입 1Bh 이상은 +16h = 0
    cmp #$1B                        ; 1:6E66 cp 01bh                            표는 타입 1Ah까지만 있다
    bcs z_L_6E71_x                  ; 1:6E68 jr nc,L_6E71
    ldx #<(d_tbl_obj_a_f16_base)    ; 1:6E6A ld hl,tbl_obj_a_f16_base
    stx zL1
    ldx #>(d_tbl_obj_a_f16_base)
    stx zH1
    jsr z_add_hl_a_x                ; 1:6E6D call add_hl_a                      +16h 값의 표 + 타입
    lda (zHL1)                      ; 1:6E70 ld b,(hl)
    sta zB1

; z_L_6E71_x = 원본 1:6E71 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_6E71_x:
    ldy #$16                        ; 1:6E71 ld (ix+016h),b                     +16h: 타입 1Bh 미만에서 읽는 코드를 찾지 못함 (용도 미확인)
    lda zB1
    sta (zIX),y
    ldx #<(d_tbl_obj_a_colors)      ; 1:6E74 ld de,tbl_obj_a_colors
    stx zE1
    ldx #>(d_tbl_obj_a_colors)
    stx zD1
    jsr z_obj_set_colors_x          ; 1:6E77 call obj_set_colors                타입의 색 목록을 적용
    lda (zIX)                       ; 1:6E7A ld a,(ix+000h)
    dec a                           ; 1:6E7D dec a                              표는 타입 1부터 시작한다
    asl a                           ; 1:6E7E call jump_inline_table             타입별 초기화 루틴으로 (끝나면 생성을 부른 곳으로 돌아감)
    tax
    jmp (t_1_6E7E_x,x)

; z_obj_set_colors_x = 원본 1:6EF3 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_obj_set_colors_x:
    lda (zIX)                       ; 1:6EF3 ld a,(ix+000h)                     +00h: 타입
    jsr z_read_word_table_de_x      ; 1:6EF6 call read_word_table_de            DE = 표[타입]: 색 목록 주소
    ldy #$20                        ; 1:6EF9 ld b,(ix+020h)                     +20h: 스프라이트 수
    lda (zIX),y
    sta zB1
    lda zB1                         ; 1:6EFC ld a,b
                                    ; 1:6EFD and a
    bne r1_6EFE_2                   ; 1:6EFE ret z                              스프라이트가 없는 타입
    rts
r1_6EFE_2:
    ldx zIX+1                       ; 1:6EFF push ix
    phx
    ldx zIX
    phx
    plx                             ; 1:6F01 pop hl
    stx zL1
    plx
    stx zH1
    lda zL1                         ; 1:6F02 ld a,l
    clc                             ; 1:6F03 add a,025h                         +25h: 첫 스프라이트의 색
    adc #$25
    sta zL1                         ; 1:6F05 ld l,a

; z_L_6F06_x = 원본 1:6F06 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_6F06_x:
    lda (zDE1)                      ; 1:6F06 ld a,(de)
    sta (zHL1)                      ; 1:6F07 ld (hl),a                          bit0~3 = 색, bit6 = CC
    inc zE1                         ; 1:6F08 inc de
    bne m1_6F08_2
    inc zD1
m1_6F08_2:
    lda zL1                         ; 1:6F09 ld a,l
    clc                             ; 1:6F0A add a,005h                         다음 항목의 색 칸
    adc #$05
    sta zL1                         ; 1:6F0C ld l,a
    dec zB1                         ; 1:6F0D djnz L_6F06                        스프라이트 수만큼
    bne z_L_6F06_x
    rts                             ; 1:6F0F ret

; ---- obj_set_sprite_sat_slot   원본 1:6F10  (원본 파일 2F10h)
; 생성 중인 객체(E803h)의 스프라이트 E번 항목에 속성표 위치 D를 적는다. 파괴: AF (HL은 보존)
; 끝의 ret은 아래 6F1Fh에 있고, 그 바이트가 다음 표의 0번 항목을 겸한다.
z_obj_set_sprite_sat_slot:
    ldx zH0                         ; 1:6F10 push hl
    phx
    ldx zL0
    phx
    ldx g_scratch+3                 ; 1:6F11 ld hl,(0e803h)                     생성 중인 객체의 칸
    stx zL0
    ldx g_scratch+3+1
    stx zH0
    lda zE0                         ; 1:6F14 ld a,e
    asl a                           ; 1:6F15 add a,a                            A = E*5 (항목 크기)
    asl a                           ; 1:6F16 add a,a
    clc                             ; 1:6F17 add a,e
    adc zE0
    clc                             ; 1:6F18 add a,021h                         +21h + 5*E: 속성표 위치 칸
    adc #$21
    jsr z_add_hl_a                  ; 1:6F1A call add_hl_a
    lda zD0                         ; 1:6F1D ld (hl),d                          속성표 위치 기록
    sta (zHL0)
    plx                             ; 1:6F1E pop hl
    stx zL0
    plx
    stx zH0

; ---- tbl_object_a_sprite_count   원본 1:6F1F  (원본 파일 2F1Fh)
; 앞 루틴의 ret이자 스프라이트 수 표의 0번 항목. 타입은 1부터이므로 0번은 읽히지 않는다.
    rts                             ; 1:6F1F ret                                스프라이트 수 표의 기준 주소 (+타입)

; z_obj_set_sprite_sat_slot_x = 원본 1:6F10 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_obj_set_sprite_sat_slot_x:
    ldx zH1                         ; 1:6F10 push hl
    phx
    ldx zL1
    phx
    ldx g_scratch+3                 ; 1:6F11 ld hl,(0e803h)                     생성 중인 객체의 칸
    stx zL1
    ldx g_scratch+3+1
    stx zH1
    lda zE1                         ; 1:6F14 ld a,e
    asl a                           ; 1:6F15 add a,a                            A = E*5 (항목 크기)
    asl a                           ; 1:6F16 add a,a
    clc                             ; 1:6F17 add a,e
    adc zE1
    clc                             ; 1:6F18 add a,021h                         +21h + 5*E: 속성표 위치 칸
    adc #$21
    jsr z_add_hl_a_x                ; 1:6F1A call add_hl_a
    lda zD1                         ; 1:6F1D ld (hl),d                          속성표 위치 기록
    sta (zHL1)
    plx                             ; 1:6F1E pop hl
    stx zL1
    plx
    stx zH1
    rts                             ; 1:6F1F ret                                스프라이트 수 표의 기준 주소 (+타입)

; ---- item_spawn   원본 1:73E1  (원본 파일 33E1h)
; 아이템을 내놓는다. 이미 한도만큼 가진 아이템이면 대신 점수 표시(객체 A 타입 2Fh)를 만든다.
; 입력: A = 아이템 번호, D = X, E = Y. IX는 보존한다.
; 호출: enemyA_on_hit(699Ah), 뱅크 2 96EEh와 9951h(객체 B), 뱅크 3 AE9Ch(보스).
z_item_spawn:
    sta zC0                         ; 1:73E1 ld c,a                             C = 아이템 번호
    ldx zD0                         ; 1:73E2 push de
    phx
    ldx zE0
    phx
    ldx zB0                         ; 1:73E3 push bc
    phx
    ldx zC0
    phx
    jsr z_item_check_limit          ; 1:73E4 call item_check_limit              캐리 = 보유 수가 한도보다 적음
    plx                             ; 1:73E7 pop bc
    stx zC0
    plx
    plx                             ; 1:73E8 pop de
    stx zE0
    plx
    stx zD0
    lda zC0                         ; 1:73E9 ld a,c                             A = 아이템 번호 (LD라서 캐리는 유지됨)
    bcc z_spawn_score_popup         ; 1:73EA jr nc,spawn_score_popup            한도에 도달함: 점수 표시로
    ldx zIX+1                       ; 1:73EC push ix
    phx
    ldx zIX
    phx
    jsr z_item_spawn_kind           ; 1:73EE call item_spawn_kind               번호에 맞는 방법으로 생성
    plx                             ; 1:73F1 pop ix
    stx zIX
    plx
    stx zIX+1
    rts                             ; 1:73F3 ret

; ---- spawn_score_popup   원본 1:73F4  (원본 파일 33F4h)
; 점수 표시용 객체 A(타입 2Fh)를 만든다. 입력: D = X, E = Y. IX는 보존한다.
; 호출: 뱅크 2 9701h. item_spawn에서도 온다.
z_spawn_score_popup:
    ldx #$2F                        ; 1:73F4 ld c,02fh                          객체 A 타입 2Fh
    stx zC0
    ldx zIX+1                       ; 1:73F6 push ix
    phx
    ldx zIX
    phx
    jsr z_object_a_alloc            ; 1:73F8 call object_a_alloc                빈 객체 A 칸이 없으면 만들지 않음
    plx                             ; 1:73FB pop ix
    stx zIX
    plx
    stx zIX+1
    rts                             ; 1:73FD ret

; ---- item_spawn_kind   원본 1:73FE  (원본 파일 33FEh)
; 아이템 번호에 따라 객체 A 또는 배경에 그리는 타일 아이템을 만든다.
; 입력: A = 아이템 번호, D = X, E = Y, IX = 내놓는 객체. 깃털(6, 8)은 스프라이트 객체이고 나머지는 타일이다.
z_item_spawn_kind:
    cmp #$06                        ; 1:73FE cp 006h                            6 = 큰 깃털(자원 +10)인지 검사
    bne z_L_7407                    ; 1:7400 jr nz,L_7407
    ldx #$2D                        ; 1:7402 ld c,02dh                          객체 A 타입 2Dh
    stx zC0
    jmp z_object_a_alloc            ; 1:7404 jp object_a_alloc                  큰 깃털 객체 생성
z_L_7407:
    cmp #$08                        ; 1:7407 cp 008h                            8 = 깃털(자원 +1)인지 검사
    php                             ; 1:7409 ld c,02eh                          객체 A 타입 2Eh (LD라서 Z는 유지됨)
    ldx #$2E
    stx zC0
    plp
    bne *+5                         ; 1:740B jp z,object_a_alloc                깃털 객체 생성
    jmp z_object_a_alloc
    ldx zD0                         ; 1:740E push de
    phx
    ldx zE0
    phx
    pha                             ; 1:740F push af                            아이템 번호를 보관
    php
    jsr z_item_spawn_tile_check     ; 1:7410 call item_spawn_tile_check         놓을 자리의 타일을 검사
    php                             ; 1:7413 pop bc                             B = 아이템 번호 (Z는 유지됨)
    ply
    plx
    stx zC0
    plx
    stx zB0
    phy
    plp
    php                             ; 1:7414 pop de
    ply
    plx
    stx zE0
    plx
    stx zD0
    phy
    plp
    bne r1_7415                     ; 1:7415 ret z                              놓을 수 없는 자리면 포기
    rts
r1_7415:
    ldx zB0                         ; 1:7416 push bc
    phx
    ldx zC0
    phx
    ldx zD0                         ; 1:7417 push de
    phx
    ldx zE0
    phx
    jsr z_item_find_free_slot       ; 1:7418 call item_find_free_slot           빈 아이템 칸을 찾음
    php                             ; 1:741B pop de
    ply
    plx
    stx zE0
    plx
    stx zD0
    phy
    plp
    php                             ; 1:741C pop bc
    ply
    plx
    plx
    stx zB0
    phy
    plp
    beq r1_741D                     ; 1:741D ret nz                             빈 칸이 없음 (16개 모두 사용 중)
    rts
r1_741D:
    lda #$01                        ; 1:741E ld (hl),001h                       +0 = 상태 1 (배경 저장 단계)
    sta (zHL0)
    inc zL0                         ; 1:7420 inc l
    lda zB0                         ; 1:7421 ld (hl),b                          +1 = 아이템 번호
    sta (zHL0)
    inc zL0                         ; 1:7422 inc l
    lda g_vscroll_px                ; 1:7423 ld a,(g_vscroll_px)                세로 스크롤 값
    and #$0F                        ; 1:7426 and 00fh                           16픽셀 안에서의 어긋남
    sta zC0                         ; 1:7428 ld c,a
    clc                             ; 1:7429 add a,e                            지도 기준의 Y로 바꿈
    adc zE0
    and #$F8                        ; 1:742A and 0f8h                           8픽셀 타일 경계에 맞춤
    sec                             ; 1:742C sub c                              다시 화면 기준으로 되돌림
    sbc zC0
    sta (zHL0)                      ; 1:742D ld (hl),a                          +2 = Y 좌표
    inc zL0                         ; 1:742E inc l
    lda zD0                         ; 1:742F ld a,d
    and #$F8                        ; 1:7430 and 0f8h                           X도 8픽셀 경계에 맞춤
    sta (zHL0)                      ; 1:7432 ld (hl),a                          +3 = X 좌표
    rts                             ; 1:7433 ret

; ---- item_spawn_tile_check   원본 1:7434  (원본 파일 3434h)
; 아이템(16x16)이 덮을 타일 2x2칸 가운데 타일 0이 있으면 놓지 못하게 한다.
; 입력: IX = 내놓는 객체, D = X, E = Y. 출력: Z = 놓을 수 없음, NZ = 가능. 파괴: A, DE, HL
; IX가 객체 B(D000h~D3FFh)이면 검사하지 않고 허용한다.
z_item_spawn_tile_check:
    ldx zIX+1                       ; 1:7434 push ix                            IX의 상위 바이트를 A로 얻음
    phx
    ldx zIX
    phx
    ply                             ; 1:7436 pop af
    pla
; [이식] 객체 B 배열의 페이지 번호를 새 자리로 바꿨다.
;        원본 1:7437~7438: sub 0d0h
    sec                             ; 1:7437 sub hi(0D000h)
    sbc #>g_enemyB
    cmp #$04                        ; 1:7439 cp 004h                            D0h~D3h인지 검사
    bcs r1_743B                     ; 1:743B ret c                              객체 B가 내놓음: NZ로 복귀하여 허용
    rts
r1_743B:
    jsr z_screen_to_ring_addr       ; 1:743C call screen_to_ring_addr           HL = 그 자리의 배경 타일 (링 버퍼)
    cla                             ; 1:743F xor a
    cmp (zHL0)                      ; 1:7440 cp (hl)                            왼쪽 위 타일이 0인지 검사
    bne r1_7441                     ; 1:7441 ret z                              타일 0이면 거절
    rts
r1_7441:
    inc zL0                         ; 1:7442 inc hl                             오른쪽 위 타일
    bne m1_7442
    inc zH0
m1_7442:
    cmp (zHL0)                      ; 1:7443 cp (hl)
    bne r1_7444                     ; 1:7444 ret z
    rts
r1_7444:
    ldx #<$0020                     ; 1:7445 ld de,00020h                       링 버퍼의 한 행 = 20h
    stx zE0
    stz zD0
    clc                             ; 1:7448 add hl,de                          아래 행의 오른쪽 타일
    sax
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    sax
    rmb2 zH0                        ; 1:7449 res 2,h                            버퍼 끝(E400h)을 넘으면 처음으로 돌림
    cmp (zHL0)                      ; 1:744B cp (hl)                            오른쪽 아래 타일이 0인지 검사
    bne r1_744C                     ; 1:744C ret z
    rts
r1_744C:
    ldx zL0                         ; 1:744D dec hl                             왼쪽 아래 타일
    bne m1_744D
    dec zH0
m1_744D:
    dec zL0
    cmp (zHL0)                      ; 1:744E cp (hl)                            Z이면 거절
    rts                             ; 1:744F ret

; ---- item_find_free_slot   원본 1:749D  (원본 파일 349Dh)
; 아이템 배열(16칸, 칸마다 10h바이트)에서 빈 칸을 찾는다.
; 출력: Z = 찾음(HL = 빈 칸), NZ = 모두 사용 중. 파괴: A, B, DE, HL
z_item_find_free_slot:
    ldx #<g_items                   ; 1:749D ld hl,g_items                      아이템 배열의 시작
    stx zL0
    ldx #>g_items
    stx zH0
    ldx #<$0010                     ; 1:74A0 ld de,00010h                       칸 간격
    stx zE0
    stz zD0
    ldx #$10                        ; 1:74A3 ld b,010h                          칸 수 16
    stx zB0
    cla                             ; 1:74A5 xor a
z_L_74A6:
    cmp (zHL0)                      ; 1:74A6 cp (hl)                            상태 0 = 빈 칸
    bne r1_74A7                     ; 1:74A7 ret z                              Z로 복귀
    rts
r1_74A7:
    php                             ; 1:74A8 add hl,de                          다음 칸
    clc
    sax
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    sax
    plp
    php                             ; 1:74A9 djnz L_74A6
    dec zB0
    beq j1_74A9
    plp
    bra z_L_74A6
j1_74A9:
    plp
    rts                             ; 1:74AB ret

; ---- obj_b_find_free_slot_d300   원본 1:74AC  (원본 파일 34ACh)
; 종류 1~5가 쓰는 객체 B의 6·7번 칸(D300h, D380h)에서 빈 칸을 찾는다.
; 출력은 obj_b_find_free_slot과 같다.
z_obj_b_find_free_slot_d300:
    ldx #<g_enemyB_slot6            ; 1:74AC ld hl,g_enemyB_slot6               6번 칸부터
    stx zL0
    ldx #>g_enemyB_slot6
    stx zH0
    ldx #$02                        ; 1:74AF ld b,002h                          두 칸만 검사
    stx zB0
    bra z_L_74B8                    ; 1:74B1 jr L_74B8                          찾기 루프는 공용
z_L_74B8:
    ldx #<$0080                     ; 1:74B8 ld de,00080h                       칸 간격 80h
    stx zE0
    stz zD0
    cla                             ; 1:74BB xor a
z_L_74BC:
    cmp (zHL0)                      ; 1:74BC cp (hl)                            종류 0 = 빈 칸
    bne r1_74BD                     ; 1:74BD ret z                              Z로 복귀
    rts
r1_74BD:
    php                             ; 1:74BE add hl,de                          다음 칸
    clc
    sax
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    sax
    plp
    php                             ; 1:74BF djnz L_74BC
    dec zB0
    beq j1_74BF
    plp
    bra z_L_74BC
j1_74BF:
    plp
    rts                             ; 1:74C1 ret

; ---- obj_b_find_free_slot   원본 1:74B3  (원본 파일 34B3h)
; 객체 B의 0~5번 칸에서 빈 칸을 찾는다.
; 출력: Z = 찾음(HL = 빈 칸, B = 그 칸을 포함한 남은 칸 수), NZ = 모두 사용 중. 파괴: A, B, DE, HL
z_obj_b_find_free_slot:
    ldx #$06                        ; 1:74B3 ld b,006h                          여섯 칸을 검사
    stx zB0
    ldx #<g_enemyB                  ; 1:74B5 ld hl,g_enemyB                     0번 칸부터
    stx zL0
    ldx #>g_enemyB
    stx zH0
    bra z_L_74B8

; ---- spawn_state_clear   원본 1:74E7  (원본 파일 34E7h)
; 객체 B와 아이템을 모두 비우고 배치 색인과 배경 저장 칸 표시를 지운다. 파괴: A, BC, DE, HL
; 호출: stage_spawn_init, 뱅크 6 B1E7h와 B35Bh(엔딩). 객체는 첫 바이트(종류·상태)만 0으로 한다.
z_spawn_state_clear:
    cla                             ; 1:74E7 xor a
    sta g_spawn_index               ; 1:74E8 ld (g_spawn_index),a               배치 목록의 처음부터
    ldx #<g_enemyB                  ; 1:74EB ld hl,g_enemyB                     객체 B 배열
    stx zL0
    ldx #>g_enemyB
    stx zH0
    ldx #<$0080                     ; 1:74EE ld de,00080h                       칸 간격 80h
    stx zE0
    stz zD0
    ldx #$08                        ; 1:74F1 ld b,008h                          8칸 모두
    stx zB0
    jsr z_fill_zero_stride          ; 1:74F3 call fill_zero_stride              종류를 0으로 = 빈 칸
    ldx #<g_items                   ; 1:74F6 ld hl,g_items                      아이템 배열
    stx zL0
    ldx #>g_items
    stx zH0
    ldx #<$0010                     ; 1:74F9 ld de,00010h                       칸 간격 10h
    stx zE0
    stz zD0
    ldx #$10                        ; 1:74FC ld b,010h                          16칸 모두
    stx zB0
    jsr z_fill_zero_stride          ; 1:74FE call fill_zero_stride              상태를 0으로 = 빈 칸
    ldx #<g_bg_save_slots           ; 1:7501 ld hl,g_bg_save_slots              배경 저장 칸 사용 표시
    stx zL0
    ldx #>g_bg_save_slots
    stx zH0
    ldx #<$0017                     ; 1:7504 ld bc,00017h                       18h바이트 (BC + 1)
    stx zC0
    stz zB0
    jmp z_mem_clear_bc_plus_1       ; 1:7507 jp mem_clear_bc_plus_1             24칸을 모두 반납

; z_spawn_state_clear_x = 원본 1:74E7 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_spawn_state_clear_x:
    cla                             ; 1:74E7 xor a
    sta g_spawn_index               ; 1:74E8 ld (g_spawn_index),a               배치 목록의 처음부터
    ldx #<g_enemyB                  ; 1:74EB ld hl,g_enemyB                     객체 B 배열
    stx zL1
    ldx #>g_enemyB
    stx zH1
    ldx #<$0080                     ; 1:74EE ld de,00080h                       칸 간격 80h
    stx zE1
    stz zD1
    ldx #$08                        ; 1:74F1 ld b,008h                          8칸 모두
    stx zB1
    jsr z_fill_zero_stride_x        ; 1:74F3 call fill_zero_stride              종류를 0으로 = 빈 칸
    ldx #<g_items                   ; 1:74F6 ld hl,g_items                      아이템 배열
    stx zL1
    ldx #>g_items
    stx zH1
    ldx #<$0010                     ; 1:74F9 ld de,00010h                       칸 간격 10h
    stx zE1
    stz zD1
    ldx #$10                        ; 1:74FC ld b,010h                          16칸 모두
    stx zB1
    jsr z_fill_zero_stride_x        ; 1:74FE call fill_zero_stride              상태를 0으로 = 빈 칸
    ldx #<g_bg_save_slots           ; 1:7501 ld hl,g_bg_save_slots              배경 저장 칸 사용 표시
    stx zL1
    ldx #>g_bg_save_slots
    stx zH1
    ldx #<$0017                     ; 1:7504 ld bc,00017h                       18h바이트 (BC + 1)
    stx zC1
    stz zB1
    bra z_mem_clear_bc_plus_1_x     ; 1:7507 jp mem_clear_bc_plus_1             24칸을 모두 반납

; z_mem_clear_bc_plus_1_x = 원본 0:5DE9 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_mem_clear_bc_plus_1_x:
    ldx zL1                         ; 0:5DE9 ld e,l
    stx zE1
    ldx zH1                         ; 0:5DEA ld d,h
    stx zD1
    inc zE1                         ; 0:5DEB inc de                             한 바이트 뒤를 대상으로
    bne m0_5DEB_2
    inc zD1
m0_5DEB_2:
    cla                             ; 0:5DEC ld (hl),000h                       첫 바이트의 0을
    sta (zHL1)
    jsr n_ldir1                     ; 0:5DEE ldir                               뒤로 퍼뜨린다
    rts                             ; 0:5DF0 ret

; ---- enemyB_update_all   원본 1:7537  (원본 파일 3537h)
; 객체 B 8칸을 차례로 갱신한다.
; 호출: 뱅크 0 5C96h(플레이), 5CD5h(플레이어 사망 중), 뱅크 6 AF8Ch(엔딩). 파괴: 모든 주 레지스터
z_enemyB_update_all:
    ldx #<g_enemyB                  ; 1:7537 ld hl,g_enemyB                     0번 칸부터
    stx zL0
    ldx #>g_enemyB
    stx zH0
    ldx #$08                        ; 1:753A ld b,008h                          8칸
    stx zB0
z_L_753C:
    lda (zHL0)                      ; 1:753C ld a,(hl)                          A = 종류
                                    ; 1:753D or a
    beq z_L_7547                    ; 1:753E jr z,L_7547                        빈 칸은 건너뜀
    ldx zB0                         ; 1:7540 push bc
    phx
    ldx zC0
    phx
    ldx zH0                         ; 1:7541 push hl
    phx
    ldx zL0
    phx
    jsr z_enemyB_update             ; 1:7542 call enemyB_update                 HL = 객체, A = 종류, B = 남은 칸 수
    plx                             ; 1:7545 pop hl
    stx zL0
    plx
    stx zH0
    plx                             ; 1:7546 pop bc
    stx zC0
    plx
    stx zB0
z_L_7547:
    ldx #<$0080                     ; 1:7547 ld de,00080h                       다음 칸까지의 간격
    stx zE0
    stz zD0
    clc                             ; 1:754A add hl,de
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    dec zB0                         ; 1:754B djnz L_753C
    bne z_L_753C
    rts                             ; 1:754D ret

; ---- enemyB_update   원본 1:754E  (원본 파일 354Eh)
; 객체 B 하나를 스크롤만큼 내리고 종류별 갱신 루틴으로 점프한다.
; 입력: HL = 객체, A = 종류, B = 남은 칸 수(8~1). Y가 F0h~F3h가 되면 화면 아래로 나간 것으로 보고 없앤다.
; 새 객체의 Y는 F8h(화면 위 바깥)에서 시작하므로 이 범위에 걸리지 않는다.
z_enemyB_update:
    ldx zH0                         ; 1:754E push hl                            IX = 객체
    phx
    ldx zL0
    phx
    plx                             ; 1:754F pop ix
    stx zIX
    plx
    stx zIX+1
    ldy #$40                        ; 1:7551 ld (ix+040h),b                     +40h = 칸마다 다른 번호 8~1 (배경 저장 칸 번호로도 씀)
    sax
    lda zB0
    sta (zIX),y
    sax
    sta zA2                         ; 1:7554 ex af,af'                          종류를 보조 A에 보관
    lda g_scroll_delta              ; 1:7555 ld a,(g_scroll_delta)              이번 틱에 움직인 스크롤 픽셀
    inc zL0                         ; 1:7558 inc l                              HL = 객체 +3 (Y)
    inc zL0                         ; 1:7559 inc l
    inc zL0                         ; 1:755A inc l
    clc                             ; 1:755B add a,(hl)                         Y += 스크롤
    adc (zHL0)
    sta (zHL0)                      ; 1:755C ld (hl),a
    sec                             ; 1:755D sub 0f0h                           화면 아래 경계 F0h 기준
    sbc #$F0
    cmp #$04                        ; 1:755F cp 004h                            F0h~F3h인지 검사
    bcc z_L_75D1                    ; 1:7561 jr c,L_75D1                        화면을 벗어남: 칸을 비움
    ldx zA2                         ; 1:7563 ex af,af'                          종류를 되찾음
    sta zA2
    txa
    dec a                           ; 1:7564 dec a                              표는 종류 1부터 시작
    asl a                           ; 1:7565 call jump_inline_table             바로 뒤의 주소표로 점프 (돌아오지 않음)
    tax
    jmp (t_1_7565,x)

; 화면을 벗어난 경우의 입구. HL이 객체 +3을 가리키므로 처음으로 되돌린다.
z_L_75D1:
    dec zL0                         ; 1:75D1 dec l                              +3에서 객체의 시작으로
    dec zL0                         ; 1:75D2 dec l
    dec zL0                         ; 1:75D3 dec l
    jmp z_L_75D4

; ---- enemyB_draw_all   원본 1:7601  (원본 파일 3601h)
; 객체 B 8칸의 그림 부품 가운데 다시 그릴 것을 그린다.
; 호출: 뱅크 0 5C99h, 5CD8h, 뱅크 6 AF8Fh. 항상 enemyB_update_all 바로 다음이다.
z_enemyB_draw_all:
    ldx #<g_enemyB                  ; 1:7601 ld hl,g_enemyB                     0번 칸부터
    stx zL0
    ldx #>g_enemyB
    stx zH0
    ldx #$08                        ; 1:7604 ld b,008h                          8칸
    stx zB0
z_L_7606:
    lda (zHL0)                      ; 1:7606 ld a,(hl)
                                    ; 1:7607 or a
    beq z_L_7611                    ; 1:7608 jr z,L_7611                        빈 칸은 건너뜀
    ldx zH0                         ; 1:760A push hl
    phx
    ldx zL0
    phx
    ldx zB0                         ; 1:760B push bc
    phx
    ldx zC0
    phx
    jsr z_obj_b_draw_parts          ; 1:760C call obj_b_draw_parts              HL = 객체
    bbs0 zXP,z_i1_760F_x

; z_i1_760F = 원본 1:760F
z_i1_760F:
    plx                             ; 1:760F pop bc
    stx zC0
    plx
    stx zB0
    plx                             ; 1:7610 pop hl
    stx zL0
    plx
    stx zH0
z_L_7611:
    ldx #<$0080                     ; 1:7611 ld de,00080h                       다음 칸까지의 간격
    stx zE0
    stz zD0
    clc                             ; 1:7614 add hl,de
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    dec zB0                         ; 1:7615 djnz L_7606
    bne z_L_7606
    rmb0 zXP                        ; 1:7617 ret
    rts

; z_i1_760F_x = 원본 1:760F (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_i1_760F_x:
    plx                             ; 1:760F pop bc
    stx zC1
    plx
    stx zB1
    plx                             ; 1:7610 pop hl
    stx zL1
    plx
    stx zH1

; z_L_7611_x = 원본 1:7611 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_7611_x:
    ldx #<$0080                     ; 1:7611 ld de,00080h                       다음 칸까지의 간격
    stx zE1
    stz zD1
    clc                             ; 1:7614 add hl,de
    lda zL1
    adc zE1
    sta zL1
    lda zH1
    adc zD1
    sta zH1
    dec zB1                         ; 1:7615 djnz L_7606
    bne z_L_7606_x
    smb0 zXP                        ; 1:7617 ret
    rts

; z_L_7606_x = 원본 1:7606 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_7606_x:
    lda (zHL1)                      ; 1:7606 ld a,(hl)
                                    ; 1:7607 or a
    beq z_L_7611_x                  ; 1:7608 jr z,L_7611                        빈 칸은 건너뜀
    ldx zH1                         ; 1:760A push hl
    phx
    ldx zL1
    phx
    ldx zB1                         ; 1:760B push bc
    phx
    ldx zC1
    phx
    jsr z_obj_b_draw_parts_x        ; 1:760C call obj_b_draw_parts              HL = 객체
    bbs0 zXP,z_i1_760F_x
    bra z_i1_760F

; ---- obj_b_draw_parts   원본 1:7618  (원본 파일 3618h)
; 객체 B 하나의 부품(최대 4개)을 훑어 다시 그리기 표시(bit7)가 있는 것만 그린다. 입력: HL = 객체.
; 부품 8바이트(객체 +20h부터): 종류, dy, dx, 높이, 너비, 원본 Y, 원본 X, 저장 칸 번호.
; 종류 0은 목록의 끝이다. 객체 좌표는 E900h(여기서는 g_password_print_pos와 다른 용도)에 둔다.
z_obj_b_draw_parts:
    ldx zH0                         ; 1:7618 push hl                            IX = 객체 (배경 저장에서 +40h를 읽음)
    phx
    ldx zL0
    phx
    plx                             ; 1:7619 pop ix
    stx zIX
    plx
    stx zIX+1
    inc zL0                         ; 1:761B inc l                              HL = 객체 +3
    inc zL0                         ; 1:761C inc l
    inc zL0                         ; 1:761D inc l
    lda (zHL0)                      ; 1:761E ld e,(hl)                          E = 객체 Y
    sta zE0
    inc zL0                         ; 1:761F inc l                              HL = 객체 +5
    inc zL0                         ; 1:7620 inc l
    lda (zHL0)                      ; 1:7621 ld d,(hl)                          D = 객체 X
    sta zD0
    ldx zE0                         ; 1:7622 ld (g_password_print_pos),de       E900h = 객체 Y, E901h = 객체 X
    stx g_password_print_pos
    ldx zD0
    stx g_password_print_pos+1
    ldx #<$001B                     ; 1:7626 ld de,0001bh                       +5에서 +20h까지의 거리
    stx zE0
    stz zD0
    ldx #$04                        ; 1:7629 ld b,004h                          부품은 최대 4개
    stx zB0

; 부품 하나를 검사한다. 두 번째부터는 DE = 8이다.
z_L_762B:
    clc                             ; 1:762B add hl,de                          HL = 다음 부품
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    lda (zHL0)                      ; 1:762C ld a,(hl)                          부품의 종류
                                    ; 1:762D or a
    bne r1_762E                     ; 1:762E ret z                              0 = 목록 끝
    rmb0 zXP
    rts
r1_762E:
    bpl z_L_7639                    ; 1:762F jp p,L_7639                        bit7 = 0: 이번에는 그리지 않음
    ldx zH0                         ; 1:7632 push hl
    phx
    ldx zL0
    phx
    ldx zB0                         ; 1:7633 push bc
    phx
    ldx zC0
    phx
    jsr z_obj_b_part_draw_dispatch  ; 1:7634 call obj_b_part_draw_dispatch      종류별로 그림
    bbs0 zXP,z_i1_7637_x

; z_i1_7637 = 원본 1:7637
z_i1_7637:
    plx                             ; 1:7637 pop bc                             처리 루틴이 EXX 상태를 바꿔도 스택에서 되찾음
    stx zC0
    plx
    stx zB0
    plx                             ; 1:7638 pop hl
    stx zL0
    plx
    stx zH0
z_L_7639:
    ldx #<$0008                     ; 1:7639 ld de,00008h                       부품 하나의 길이
    stx zE0
    stz zD0
    dec zB0                         ; 1:763C djnz L_762B
    bne z_L_762B
    rmb0 zXP                        ; 1:763E ret
    rts

; z_i1_7637_x = 원본 1:7637 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_i1_7637_x:
    plx                             ; 1:7637 pop bc                             처리 루틴이 EXX 상태를 바꿔도 스택에서 되찾음
    stx zC1
    plx
    stx zB1
    plx                             ; 1:7638 pop hl
    stx zL1
    plx
    stx zH1

; z_L_7639_x = 원본 1:7639 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_7639_x:
    ldx #<$0008                     ; 1:7639 ld de,00008h                       부품 하나의 길이
    stx zE1
    stz zD1
    dec zB1                         ; 1:763C djnz L_762B
    bne z_L_762B_x
    smb0 zXP                        ; 1:763E ret
    rts

; z_L_762B_x = 원본 1:762B (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_762B_x:
    clc                             ; 1:762B add hl,de                          HL = 다음 부품
    lda zL1
    adc zE1
    sta zL1
    lda zH1
    adc zD1
    sta zH1
    lda (zHL1)                      ; 1:762C ld a,(hl)                          부품의 종류
                                    ; 1:762D or a
    bne r1_762E_2                   ; 1:762E ret z                              0 = 목록 끝
    smb0 zXP
    rts
r1_762E_2:
    bpl z_L_7639_x                  ; 1:762F jp p,L_7639                        bit7 = 0: 이번에는 그리지 않음
    ldx zH1                         ; 1:7632 push hl
    phx
    ldx zL1
    phx
    ldx zB1                         ; 1:7633 push bc
    phx
    ldx zC1
    phx
    jsr z_obj_b_part_draw_dispatch_x ; 1:7634 call obj_b_part_draw_dispatch      종류별로 그림
    bbs0 zXP,z_i1_7637_x
    bra z_i1_7637

; z_obj_b_draw_parts_x = 원본 1:7618 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_obj_b_draw_parts_x:
    ldx zH1                         ; 1:7618 push hl                            IX = 객체 (배경 저장에서 +40h를 읽음)
    phx
    ldx zL1
    phx
    plx                             ; 1:7619 pop ix
    stx zIX
    plx
    stx zIX+1
    inc zL1                         ; 1:761B inc l                              HL = 객체 +3
    inc zL1                         ; 1:761C inc l
    inc zL1                         ; 1:761D inc l
    lda (zHL1)                      ; 1:761E ld e,(hl)                          E = 객체 Y
    sta zE1
    inc zL1                         ; 1:761F inc l                              HL = 객체 +5
    inc zL1                         ; 1:7620 inc l
    lda (zHL1)                      ; 1:7621 ld d,(hl)                          D = 객체 X
    sta zD1
    ldx zE1                         ; 1:7622 ld (g_password_print_pos),de       E900h = 객체 Y, E901h = 객체 X
    stx g_password_print_pos
    ldx zD1
    stx g_password_print_pos+1
    ldx #<$001B                     ; 1:7626 ld de,0001bh                       +5에서 +20h까지의 거리
    stx zE1
    stz zD1
    ldx #$04                        ; 1:7629 ld b,004h                          부품은 최대 4개
    stx zB1
    bra z_L_762B_x

; ---- obj_b_part_draw_dispatch   원본 1:763F  (원본 파일 363Fh)
; 부품 종류의 하위 4비트로 그리기 방법을 골라 점프한다. 다시 그리기 표시(bit7)는 여기서 지워진다.
; 입력: A = 부품 종류, HL = 부품. 처리 루틴에는 보조 HL = 부품 +1(dy)로 넘어간다.
z_obj_b_part_draw_dispatch:
    and #$0F                        ; 1:763F and 00fh                           그리기 방법 1~12
    bne r1_7641                     ; 1:7641 ret z                              0이면 그릴 것이 없음
    rmb0 zXP
    rts
r1_7641:
    sta (zHL0)                      ; 1:7642 ld (hl),a                          bit4~7을 지워 저장 (bit7 = 다시 그리기 표시)
    inc zL0                         ; 1:7643 inc hl                             부품 +1 = dy
    bne m1_7643
    inc zH0
m1_7643:
    dec a                           ; 1:7644 dec a                              표는 1부터 시작
                                    ; 1:7645 exx                                부품 주소를 보조 레지스터에 보관
    asl a                           ; 1:7646 call jump_inline_table             바로 뒤의 주소표로 점프 (돌아오지 않음)
    tax
    jmp (t_1_7646_x,x)

; z_obj_b_part_draw_dispatch_x = 원본 1:763F (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_obj_b_part_draw_dispatch_x:
    and #$0F                        ; 1:763F and 00fh                           그리기 방법 1~12
    bne r1_7641_2                   ; 1:7641 ret z                              0이면 그릴 것이 없음
    smb0 zXP
    rts
r1_7641_2:
    sta (zHL1)                      ; 1:7642 ld (hl),a                          bit4~7을 지워 저장 (bit7 = 다시 그리기 표시)
    inc zL1                         ; 1:7643 inc hl                             부품 +1 = dy
    bne m1_7643_2
    inc zH1
m1_7643_2:
    dec a                           ; 1:7644 dec a                              표는 1부터 시작
                                    ; 1:7645 exx                                부품 주소를 보조 레지스터에 보관
    asl a                           ; 1:7646 call jump_inline_table             바로 뒤의 주소표로 점프 (돌아오지 않음)
    tax
    jmp (t_1_7646,x)

; ---- bg_save_vram_pos_from_ix40   원본 1:7707  (원본 파일 3707h)
; 객체 B의 +40h(1~8)를 저장 칸 번호로 삼아 VRAM 위치를 구한다. 호출: obj_b_part_save_bg.
; 출력: L = 칸 번호, D = X, E = Y(페이지 1), Z. 파괴: A, C
z_bg_save_vram_pos_from_ix40:
    ldy #$40                        ; 1:7707 ld a,(ix+040h)                     갱신 때 적은 칸 번호 8~1
    lda (zIX),y
    sta zL0                         ; 1:770A ld l,a                             이 번호를 저장 칸으로 사용

; 칸 번호 n을 위치로 바꾼다. X = (n / 2) x 16, Y = C0h 또는 D0h(n이 홀수). n의 bit7은 계산에서 사라진다.
    lda zL0                         ; 1:770B ld a,l                             L = 칸 번호
    asl a                           ; 1:770C add a,a                            세 번 두 배로: 번호 x 8
    asl a                           ; 1:770D add a,a
    asl a                           ; 1:770E add a,a
    sta zC0                         ; 1:770F ld c,a                             번호 x 8을 보관
    and #$F0                        ; 1:7710 and 0f0h                           짝수 부분 x 8 = (번호 / 2) x 16
    sta zD0                         ; 1:7712 ld d,a                             D = 저장 칸 X
    lda zC0                         ; 1:7713 ld a,c
    and #$08                        ; 1:7714 and 008h                           번호의 bit0
    asl a                           ; 1:7716 add a,a                            홀수 칸이면 16픽셀 아래
    clc                             ; 1:7717 add a,0c0h                         저장 영역의 첫 Y = C0h
    adc #$C0
    sta zE0                         ; 1:7719 ld e,a                             E = 저장 칸 Y
                                    ; 1:771A xor a                              Z = 성공
    rts                             ; 1:771B ret

; z_bg_save_vram_pos_from_ix40_x = 원본 1:7707 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_bg_save_vram_pos_from_ix40_x:
    ldy #$40                        ; 1:7707 ld a,(ix+040h)                     갱신 때 적은 칸 번호 8~1
    lda (zIX),y
    sta zL1                         ; 1:770A ld l,a                             이 번호를 저장 칸으로 사용
    lda zL1                         ; 1:770B ld a,l                             L = 칸 번호
    asl a                           ; 1:770C add a,a                            세 번 두 배로: 번호 x 8
    asl a                           ; 1:770D add a,a
    asl a                           ; 1:770E add a,a
    sta zC1                         ; 1:770F ld c,a                             번호 x 8을 보관
    and #$F0                        ; 1:7710 and 0f0h                           짝수 부분 x 8 = (번호 / 2) x 16
    sta zD1                         ; 1:7712 ld d,a                             D = 저장 칸 X
    lda zC1                         ; 1:7713 ld a,c
    and #$08                        ; 1:7714 and 008h                           번호의 bit0
    asl a                           ; 1:7716 add a,a                            홀수 칸이면 16픽셀 아래
    clc                             ; 1:7717 add a,0c0h                         저장 영역의 첫 Y = C0h
    adc #$C0
    sta zE1                         ; 1:7719 ld e,a                             E = 저장 칸 Y
                                    ; 1:771A xor a                              Z = 성공
    rts                             ; 1:771B ret

; ---- obj_b_part_read_copy_params   원본 1:7739  (원본 파일 3739h)
; 부품의 필드를 VDP 복사에 쓸 값으로 바꾼다.
; 입력: HL = 부품 +1, E900h/E901h = 객체 Y/X. 파괴: A
; 출력: E = VRAM Y(세로 스크롤 포함), D = X, C = 높이, B = 너비, L = 원본 Y, H = 원본 X
z_obj_b_part_read_copy_params:
    lda g_password_print_pos        ; 1:7739 ld a,(g_password_print_pos)        객체 Y
    clc                             ; 1:773C add a,(hl)                         dy를 더함
    adc (zHL0)
    sta zE0                         ; 1:773D ld e,a
    lda g_vscroll_px                ; 1:773E ld a,(g_vscroll_px)                세로 스크롤
    clc                             ; 1:7741 add a,e                            화면 Y를 VRAM Y로 (256에서 돌아감)
    adc zE0
    sta zE0                         ; 1:7742 ld e,a
    inc zL0                         ; 1:7743 inc l                              부품 +2 = dx
    lda g_password_print_pos+1      ; 1:7744 ld a,(0e901h)                      객체 X
    clc                             ; 1:7747 add a,(hl)                         dx를 더함
    adc (zHL0)
    sta zD0                         ; 1:7748 ld d,a                             D = 화면 X
    inc zL0                         ; 1:7749 inc l
    lda (zHL0)                      ; 1:774A ld c,(hl)                          부품 +3 = 높이
    sta zC0
    inc zL0                         ; 1:774B inc l
    lda (zHL0)                      ; 1:774C ld b,(hl)                          부품 +4 = 너비
    sta zB0
    inc zL0                         ; 1:774D inc l
    ldx zD0                         ; 1:774E push de                            화면 위치를 보관
    phx
    ldx zE0
    phx
    lda (zHL0)                      ; 1:774F ld e,(hl)                          부품 +5 = 원본 Y
    sta zE0
    inc zL0                         ; 1:7750 inc l
    lda (zHL0)                      ; 1:7751 ld d,(hl)                          부품 +6 = 원본 X
    sta zD0
    ldx zE0                         ; 1:7752 ex de,hl                           HL = 원본 위치
    stx zL0
    ldx zD0
    stx zH0
    plx                             ; 1:7753 pop de                             DE = 화면 위치
    stx zE0
    plx
    stx zD0
    rts                             ; 1:7754 ret

; z_obj_b_part_read_copy_params_x = 원본 1:7739 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_obj_b_part_read_copy_params_x:
    lda g_password_print_pos        ; 1:7739 ld a,(g_password_print_pos)        객체 Y
    clc                             ; 1:773C add a,(hl)                         dy를 더함
    adc (zHL1)
    sta zE1                         ; 1:773D ld e,a
    lda g_vscroll_px                ; 1:773E ld a,(g_vscroll_px)                세로 스크롤
    clc                             ; 1:7741 add a,e                            화면 Y를 VRAM Y로 (256에서 돌아감)
    adc zE1
    sta zE1                         ; 1:7742 ld e,a
    inc zL1                         ; 1:7743 inc l                              부품 +2 = dx
    lda g_password_print_pos+1      ; 1:7744 ld a,(0e901h)                      객체 X
    clc                             ; 1:7747 add a,(hl)                         dx를 더함
    adc (zHL1)
    sta zD1                         ; 1:7748 ld d,a                             D = 화면 X
    inc zL1                         ; 1:7749 inc l
    lda (zHL1)                      ; 1:774A ld c,(hl)                          부품 +3 = 높이
    sta zC1
    inc zL1                         ; 1:774B inc l
    lda (zHL1)                      ; 1:774C ld b,(hl)                          부품 +4 = 너비
    sta zB1
    inc zL1                         ; 1:774D inc l
    ldx zD1                         ; 1:774E push de                            화면 위치를 보관
    phx
    ldx zE1
    phx
    lda (zHL1)                      ; 1:774F ld e,(hl)                          부품 +5 = 원본 Y
    sta zE1
    inc zL1                         ; 1:7750 inc l
    lda (zHL1)                      ; 1:7751 ld d,(hl)                          부품 +6 = 원본 X
    sta zD1
    ldx zE1                         ; 1:7752 ex de,hl                           HL = 원본 위치
    stx zL1
    ldx zD1
    stx zH1
    plx                             ; 1:7753 pop de                             DE = 화면 위치
    stx zE1
    plx
    stx zD1
    rts                             ; 1:7754 ret

; ---- set_vx   원본 1:7931  (원본 파일 3931h)
; 객체의 X 속도를 넣는다. 입력: IX = 객체, DE = 속도(8.8, 오른쪽이 양수). 여러 뱅크에서 부른다.
z_set_vx:
    ldy #$09                        ; 1:7931 ld (ix+009h),e                     +09h = X 속도 소수부
    lda zE0
    sta (zIX),y
    ldy #$0A                        ; 1:7934 ld (ix+00ah),d                     +0Ah = X 속도 정수부
    lda zD0
    sta (zIX),y
    rts                             ; 1:7937 ret

; ---- calc_aimed_velocity_with_speed   원본 1:7948  (원본 파일 3948h)
; 객체에서 플레이어로 향하는 속도를 구한다.
; 입력: IX = 객체, A = 속력. F0h 미만이면 g_rank를 더하고, F0h 이상이면 그대로 쓴다.
; 출력: HL = Y 속도, DE = X 속도(부호 있는 8.8). 파괴: AF, BC.
; 최종 속도 = 속력 × 사인값(0~FFh) / 32. 각도를 구한 뒤 aim_velocity_from_angle로 이어진다.
z_calc_aimed_velocity_with_speed:
    ldy #$03                        ; 1:7948 ld e,(ix+003h)                     E = 출발점 Y
    sax
    lda (zIX),y
    sta zE0
    sax
    ldy #$05                        ; 1:794B ld d,(ix+005h)                     D = 출발점 X
    sax
    lda (zIX),y
    sta zD0
    sax
    cmp #$F0                        ; 1:794E cp 0f0h                            F0h 이상은 난이도와 무관한 고정 속력
    bcs z_L_7956                    ; 1:7950 jr nc,L_7956                       F0h 이상이면 랭크를 더하지 않음
    ldx #<g_rank                    ; 1:7952 ld hl,g_rank                       난이도 랭크만큼 빨라짐
    stx zL0
    ldx #>g_rank
    stx zH0
    clc                             ; 1:7955 add a,(hl)
    adc (zHL0)
z_L_7956:
    sta g_scratch                   ; 1:7956 ld (g_scratch),a                   g_scratch(E800h) = 속력
    jsr z_calc_aim_angle_to_player  ; 1:7959 call calc_aim_angle_to_player      E801h/E802h = 방향 부호, E808h = 각도

; ---- aim_velocity_from_angle   원본 1:795C  (원본 파일 395Ch)
; 구해 둔 각도와 부호로 속도 두 성분을 만든다. aim_velocity_at_point(7169h)도 부른다.
; 입력: E800h = 속력, E801h = 위쪽이면 1, E802h = 왼쪽이면 1, E808h = 각도(0 수평 ~ 40h 수직).
; 출력: HL = Y 속도, DE = X 속도(8.8).
    lda g_scratch+8                 ; 1:795C ld a,(0e808h)                      각도 θ (01h~3Eh)
    sta zE0                         ; 1:795F ld e,a
    stz zD0                         ; 1:7960 ld d,000h
    lda zE0                         ; 1:7962 ld a,e
    sec                             ; 1:7963 sub 03fh                           A = 3Fh - θ: 코사인용 색인
    sbc #$3F
    eor #$FF                        ; 1:7965 neg                                부호를 바꾸면 3Fh - θ
    inc a
    ldx #<(d_tbl_sine)              ; 1:7967 ld hl,tbl_sine                     4분원 사인 표
    stx zL0
    ldx #>(d_tbl_sine)
    stx zH0
    ldx zH0                         ; 1:796A push hl
    phx
    ldx zL0
    phx
    clc                             ; 1:796B add hl,de
    sax
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    sax
    sax                             ; 1:796C ld c,(hl)                          C = sin θ 값
    lda (zHL0)
    sta zC0
    sax
    plx                             ; 1:796D pop hl
    stx zL0
    plx
    stx zH0
    sta zE0                         ; 1:796E ld e,a
    clc                             ; 1:796F add hl,de                          같은 표를 코사인용 색인으로 읽음
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    lda (zHL0)                      ; 1:7970 ld a,(hl)                          A = sin(3Fh - θ), 곧 cos θ
    sta g_scratch+7                 ; 1:7971 ld (0e807h),a                      코사인값을 E807h에 보관
    ldx zC0                         ; 1:7974 ld e,c                             E = sin θ를 곱할 값으로
    stx zE0
    jsr z_scale_speed_by_sine       ; 1:7975 call scale_speed_by_sine           DE = 속력 × sin θ / 32
    lda g_scratch+1                 ; 1:7978 ld a,(0e801h)                      목표가 위쪽인가
                                    ; 1:797B and a
    beq r1_797C                     ; 1:797C call nz,neg_de                     위쪽이면 Y 속도를 음수로
    jsr z_neg_de
r1_797C:
    ldx zE0                         ; 1:797F ld (0e803h),de                     Y 속도를 E803h에 보관
    stx g_scratch+3
    ldx zD0
    stx g_scratch+3+1
    lda g_scratch+7                 ; 1:7983 ld a,(0e807h)                      E = cos θ를 곱할 값으로
    sta zE0                         ; 1:7986 ld e,a
    jsr z_scale_speed_by_sine       ; 1:7987 call scale_speed_by_sine           DE = 속력 × cos θ / 32
    lda g_scratch+2                 ; 1:798A ld a,(0e802h)                      목표가 왼쪽인가
                                    ; 1:798D and a
    beq r1_798E                     ; 1:798E call nz,neg_de                     왼쪽이면 X 속도를 음수로
    jsr z_neg_de
r1_798E:
    ldx g_scratch+3                 ; 1:7991 ld hl,(0e803h)                     HL = Y 속도, DE = X 속도로 반환
    stx zL0
    ldx g_scratch+3+1
    stx zH0
    rts                             ; 1:7994 ret

; ---- calc_aim_angle_to_player   원본 1:7995  (원본 파일 3995h)
; 점(D = X, E = Y)에서 플레이어로 향하는 각도를 구한다. 목표 좌표를 채우고 calc_aim_angle_to_point로 이어진다.
z_calc_aim_angle_to_player:
    lda g_player_y                  ; 1:7995 ld a,(g_player_y)                  목표 Y(E80Ah) = 플레이어 Y
    sta g_scratch+10                ; 1:7998 ld (0e80ah),a
    lda g_player_x                  ; 1:799B ld a,(g_player_x)                  목표 X(E80Bh) = 플레이어 X
    sta g_scratch+11                ; 1:799E ld (0e80bh),a

; ---- calc_aim_angle_to_point   원본 1:79A1  (원본 파일 39A1h)
; 점(D = X, E = Y)에서 목표(E80Bh = X, E80Ah = Y)로 향하는 각도를 표로 구한다. 파괴: AF, BC, E, HL.
; 출력: E801h = 목표가 위면 1, E802h = 왼쪽이면 1, E808h = 각도(0 수평 ~ 40h 수직).
; E809h(= A) = 전 방향 각도: 0 오른쪽, 40h 아래, 80h 왼쪽, C0h 위. E809h를 읽는 코드는 찾지 못함.
; 거리를 32픽셀 단위 8단계로만 나누므로 각도는 대략값이다.
    ldx #<$3F01                     ; 1:79A1 ld hl,0e801h                       HL = Y 부호 자리
    stx zL0
    ldx #>$3F01
    stx zH0
    cla                             ; 1:79A4 ld (hl),000h                       우선 아래쪽(0)으로 둠
    sta (zHL0)
    lda g_scratch+10                ; 1:79A6 ld a,(0e80ah)                      목표 Y
    sec                             ; 1:79A9 sub e                              dy = 목표 Y - 출발 Y
    sbc zE0
    bcc j1_79AA                     ; 1:79AA jr nc,L_79AF                       carry가 없으면 목표가 아래(또는 같은 높이)
    clc
    bra z_L_79AF
j1_79AA:
    eor #$FF                        ; 1:79AC neg                                음수면 부호를 바꿔 |dy|
    clc
    adc #$01
    sax                             ; 1:79AE inc (hl)                           E801h = 1: 목표가 위
    lda (zHL0)
    inc a
    sta (zHL0)
    sax
    bcs n1_79AEa
    sec
    bra n1_79AEb
n1_79AEa: clc
n1_79AEb:
z_L_79AF:
    inc zL0                         ; 1:79AF inc hl                             HL = X 부호 자리(E802h)
    bne m1_79AF
    inc zH0
m1_79AF:
    sax                             ; 1:79B0 ld (hl),000h                       우선 오른쪽(0)으로 둠
    cla
    sta (zHL0)
    sax
    ror a                           ; 1:79B2 rra                                두 번 오른쪽으로 밀고 38h를 남기면 (|dy| / 32) × 8
    ror a                           ; 1:79B3 rra
    and #$38                        ; 1:79B4 and 038h                           회전으로 섞인 carry도 여기서 버려짐
    sta zE0                         ; 1:79B6 ld e,a                             E = 표의 행 위치
    lda g_scratch+11                ; 1:79B7 ld a,(0e80bh)                      목표 X
    sec                             ; 1:79BA sub d                              dx = 목표 X - 출발 X
    sbc zD0
    bcc j1_79BB                     ; 1:79BB jr nc,L_79C0                       carry가 없으면 목표가 오른쪽(또는 같은 X)
    clc
    bra z_L_79C0
j1_79BB:
    eor #$FF                        ; 1:79BD neg                                음수면 부호를 바꿔 |dx|
    clc
    adc #$01
    sax                             ; 1:79BF inc (hl)                           E802h = 1: 목표가 왼쪽
    lda (zHL0)
    inc a
    sta (zHL0)
    sax
    bcs n1_79BFa
    sec
    bra n1_79BFb
n1_79BFa: clc
n1_79BFb:
z_L_79C0:
    ror a                           ; 1:79C0 rra                                다섯 번 밀어 |dx| / 32
    ror a                           ; 1:79C1 rra
    ror a                           ; 1:79C2 rra
    ror a                           ; 1:79C3 rra
    ror a                           ; 1:79C4 rra
    and #$07                        ; 1:79C5 and 007h                           열 0~7만 남김
    clc                             ; 1:79C7 add a,e                            색인 = 행 × 8 + 열
    adc zE0
    ldx #<(d_tbl_atan)              ; 1:79C8 ld hl,tbl_atan                     8×8 각도 표
    stx zL0
    ldx #>(d_tbl_atan)
    stx zH0
    jsr z_add_hl_a                  ; 1:79CB call add_hl_a
    lda (zHL0)                      ; 1:79CE ld a,(hl)                          A = 1사분면 각도
    sta g_scratch+8                 ; 1:79CF ld (0e808h),a                      속도 계산이 읽는 각도
    sta zC0                         ; 1:79D2 ld c,a                             C에 θ를 보관
    ldx g_scratch+1                 ; 1:79D3 ld hl,(0e801h)                     L = Y 부호, H = X 부호
    stx zL0
    ldx g_scratch+1+1
    stx zH0
    lda zH0                         ; 1:79D6 ld a,h
    stz zB0                         ; 1:79D7 ld b,000h                          기본은 오른쪽: 더할 값 0
                                    ; 1:79D9 and a                              X 부호 검사
    beq z_L_79DE                    ; 1:79DA jr z,L_79DE                        오른쪽이면 그대로
    ldx #$80                        ; 1:79DC ld b,080h                          왼쪽이면 80h(반 바퀴)를 더함
    stx zB0
z_L_79DE:
    cmp zL0                         ; 1:79DE cp l                               두 부호가 같은가
    php                             ; 1:79DF ld a,c                             A = θ (플래그는 유지)
    lda zC0
    plp
    beq z_L_79E4                    ; 1:79E0 jr z,L_79E4                        같으면 +θ
    eor #$FF                        ; 1:79E2 neg                                다르면 -θ
    inc a
z_L_79E4:
    clc                             ; 1:79E4 add a,b                            오른쪽 아래 θ, 왼쪽 위 80h+θ, 오른쪽 위 -θ, 왼쪽 아래 80h-θ
    adc zB0
    sta g_scratch+9                 ; 1:79E5 ld (0e809h),a                      전 방향 각도 (읽는 코드를 찾지 못함)
    rts                             ; 1:79E8 ret

; ---- neg_de   원본 1:79E9  (원본 파일 39E9h)
; DE의 부호를 바꾼다(2의 보수). 파괴: A. 뱅크 3에서도 부른다.
z_neg_de:
    lda zD0                         ; 1:79E9 ld a,d
    eor #$FF                        ; 1:79EA cpl                                비트를 뒤집고
    sta zD0                         ; 1:79EB ld d,a
    lda zE0                         ; 1:79EC ld a,e
    eor #$FF                        ; 1:79ED cpl
    sta zE0                         ; 1:79EE ld e,a
    inc zE0                         ; 1:79EF inc de                             1을 더해 부호 반전
    bne m1_79EF
    inc zD0
m1_79EF:
    rts                             ; 1:79F0 ret

; ---- scale_speed_by_sine   원본 1:79F1  (원본 파일 39F1h)
; 속력에 사인값을 곱해 속도로 바꾼다. DE = (g_scratch × E) >> 5.
; 입력: g_scratch(E800h) = 속력, E = 사인값(0~FFh). 출력: DE = 속도(8.8). 파괴: AF, B, HL.
z_scale_speed_by_sine:
    lda g_scratch                   ; 1:79F1 ld a,(g_scratch)                   H = 속력
    sta zH0                         ; 1:79F4 ld h,a
    jsr z_mul8_h_by_e               ; 1:79F5 call mul8_h_by_e                   HL = 속력 × 사인값
    cla                             ; 1:79F8 xor a                              A = 17번째 이후의 비트를 받을 자리
    asl zL0                         ; 1:79F9 add hl,hl                          A:HL을 세 번 왼쪽으로 밀어 × 8
    rol zH0
    rol a                           ; 1:79FA adc a,a                            넘친 비트를 A에 모음
    asl zL0                         ; 1:79FB add hl,hl
    rol zH0
    rol a                           ; 1:79FC adc a,a
    asl zL0                         ; 1:79FD add hl,hl
    rol zH0
    rol a                           ; 1:79FE adc a,a
    ldx zH0                         ; 1:79FF ld l,h                             하위 바이트를 버려 / 256, 합쳐서 >> 5
    stx zL0
    sta zH0                         ; 1:7A00 ld h,a                             넘친 비트가 속도의 정수부가 됨
    ldx zL0                         ; 1:7A01 ex de,hl                           결과를 DE로
    stx zE0
    ldx zH0
    stx zD0
    rts                             ; 1:7A02 ret

; ---- mul8_h_by_e   원본 1:7A03  (원본 파일 3A03h)
; 8비트 곱셈. HL = H × E. 파괴: B, D(= 0), F.
z_mul8_h_by_e:
    ldx #$08                        ; 1:7A03 ld b,008h                          곱하는 수의 8비트
    stx zB0
    stz zL0                         ; 1:7A05 ld l,000h                          L = 0, D = 0 (DE = 곱해지는 수)
    ldx zL0                         ; 1:7A07 ld d,l
    stx zD0
z_L_7A08:
    asl zL0                         ; 1:7A08 add hl,hl                          결과를 밀면서 H의 최상위 비트를 carry로
    rol zH0
    bcc z_L_7A0C                    ; 1:7A09 jr nc,L_7A0C                       비트가 0이면 더하지 않음
    clc                             ; 1:7A0B add hl,de                          비트가 1이면 E를 더함
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
z_L_7A0C:
    dec zB0                         ; 1:7A0C djnz L_7A08                        8비트 반복
    bne z_L_7A08
    rts                             ; 1:7A0E ret

; ---- enemyA_array_clear   원본 1:7B01  (원본 파일 3B01h)
; 객체 A 배열 10칸(D700h부터 500h바이트)을 0으로 지운다. 뱅크 6의 엔딩에서도 부른다.
z_enemyA_array_clear:
    ldx #<g_enemyA                  ; 1:7B01 ld hl,g_enemyA
    stx zL0
    ldx #>g_enemyA
    stx zH0
    ldx #<$04FF                     ; 1:7B04 ld bc,004ffh                       10칸 × 80h - 1
    stx zC0
    ldx #>$04FF
    stx zB0
    jmp z_mem_clear_bc_plus_1       ; 1:7B07 jp mem_clear_bc_plus_1

; z_enemyA_array_clear_x = 원본 1:7B01 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_enemyA_array_clear_x:
    ldx #<g_enemyA                  ; 1:7B01 ld hl,g_enemyA
    stx zL1
    ldx #>g_enemyA
    stx zH1
    ldx #<$04FF                     ; 1:7B04 ld bc,004ffh                       10칸 × 80h - 1
    stx zC1
    ldx #>$04FF
    stx zB1
    jmp z_mem_clear_bc_plus_1_x     ; 1:7B07 jp mem_clear_bc_plus_1
