; =============================================================================================
; 보스의 출현 조건과 분기
; game/main.s가 읽는 조각. 줄 끝 주석 = 원본 뱅크:주소, 원본 Z80 명령, 설명. 읽는 법은 README.md.
; =============================================================================================

.segment "ZCODE"

; ---- boss_update   원본 3:ADE5  (원본 파일 6DE5h)
; 보스전의 한 틱 처리: 시작 조건을 검사하고, 진행 중인 보스의 관리 루틴으로 분기한다.
; 호출: 뱅크 0 5C7Bh(평소), 5CC9h(플레이어 사망 중). 보스 본체의 움직임은 객체 A 갱신에서 처리한다.
z_boss_update:
    jsr z_boss_trigger              ; 3:ADE5 call boss_trigger                  보스 구역의 끝에 닿았으면 보스전 시작
    lda g_D400                      ; 3:ADE8 ld a,(g_D400)                      진행 중인 보스 번호 (0 = 없음)
    dec a                           ; 3:ADEB dec a
    bpl r3_ADEC                     ; 3:ADEC ret m                              보스전이 아니면 끝
    rts
r3_ADEC:
    tax                             ; 3:ADED call jump_inline_table             번호 - 1로 분기
    lda t_3_ADED_b,x
    sax
    asl a
    tay
    lda t_3_ADED,y
    sta zFar
    lda t_3_ADED+1,y
    sta zFar+1
    sax
    jmp far_call

; ---- boss_trigger   원본 3:B02D  (원본 파일 702Dh)
; 보스전의 시작 조건을 검사한다. 보스 구역(지역 12h 이상)에서 스크롤 위치가 23h일 때 한 번 시작한다.
; 스테이지 6에서는 마음의 구슬 5개가 모두 있어야 하고, 하나라도 없으면 메시지 28h를 띄운다.
; 출력: g_D400 = 스테이지 번호, g_boss_step = 0. 파괴: AF, BC, DE, HL. 호출: boss_update(매 틱).
z_boss_trigger:
    lda g_D400                      ; 3:B02D ld a,(g_D400)
                                    ; 3:B030 and a
    beq r3_B031                     ; 3:B031 ret nz                             이미 보스전 중
    rts
r3_B031:
    lda g_area                      ; 3:B032 ld a,(g_area)
    sec                             ; 3:B035 sub 012h                           12h(18) 이상이 보스 구역
    sbc #$12
    bcs r3_B037                     ; 3:B037 ret c                              일반 지역이면 끝
    rts
r3_B037:
    ldx #<$0023                     ; 3:B038 ld hl,00023h                       보스가 나오는 스크롤 위치
    stx zL0
    stz zH0
    ldx g_scroll_pos                ; 3:B03B ld bc,(g_scroll_pos)
    stx zC0
    ldx g_scroll_pos+1
    stx zB0
                                    ; 3:B03F and a                              빼기 전에 캐리를 지운다
    sec                             ; 3:B040 sbc hl,bc
    lda zL0
    sbc zC0
    sta zL0
    lda zH0
    sbc zB0
    ora zL0
    beq r3_B042                     ; 3:B042 ret nz                             정확히 그 위치일 때만
    rts
r3_B042:
    lda g_boss_dead                 ; 3:B043 ld a,(g_boss_dead)                 이미 격파했거나 구슬 부족으로 끝났는가
                                    ; 3:B046 and a
    beq r3_B047                     ; 3:B047 ret nz
    rts
r3_B047:
    lda g_stage                     ; 3:B048 ld a,(g_stage)
    cmp #$06                        ; 3:B04B cp 006h                            스테이지 6인가
    bne z_L_B060                    ; 3:B04D jr nz,L_B060                       아니면 A = 스테이지 번호로 바로 시작
    ldx #<g_item_hearts             ; 3:B04F ld hl,g_item_hearts                마음의 구슬 5개의 보유 칸
    stx zL0
    ldx #>g_item_hearts
    stx zH0
    ldx #$05                        ; 3:B052 ld b,005h
    stx zB0
    cla                             ; 3:B054 xor a
z_L_B055:
    cmp (zHL0)                      ; 3:B055 cp (hl)
    beq z_L_B070                    ; 3:B056 jr z,L_B070                        하나라도 0이면 시작하지 않음
    ldx #<$0004                     ; 3:B058 ld de,00004h                       보유 칸 간격 4바이트
    stx zE0
    stz zD0
    clc                             ; 3:B05B add hl,de
    sax
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    sax
    dec zB0                         ; 3:B05C djnz L_B055
    bne z_L_B055
    lda #$06                        ; 3:B05E ld a,006h                          보스 번호 6

; 보스전 시작: 스크롤을 멈추고 보스 번호를 기록한다. 입력: A = 보스 번호(1~6).
z_L_B060:
    ldx #<g_scroll_freeze_req       ; 3:B060 ld hl,g_scroll_freeze_req
    stx zL0
    ldx #>g_scroll_freeze_req
    stx zH0
    sax                             ; 3:B063 set 0,(hl)                         bit0 = 보스전의 스크롤 정지 요청
    lda (zHL0)
    ora #$01
    sta (zHL0)
    sax
    sta zL0                         ; 3:B065 ld l,a                             L = 보스 번호, H = 0
    stz zH0                         ; 3:B066 ld h,000h
    ldx zL0                         ; 3:B068 ld (g_D400),hl                     g_boss_step도 함께 0으로
    stx g_D400
    ldx zH0
    stx g_D400+1
    cla                             ; 3:B06B xor a
    sta g_boss_dead                 ; 3:B06C ld (g_boss_dead),a                 격파 표시 지움
    rts                             ; 3:B06F ret

; 마음의 구슬이 모자랄 때: 메시지를 띄우고, 같은 자리에서 다시 검사하지 않도록 g_boss_dead를 1로 둔다.
z_L_B070:
    lda #$01                        ; 3:B070 ld a,001h
    sta g_boss_dead                 ; 3:B072 ld (g_boss_dead),a                 보스는 없지만 다시 검사하지 않게 한다
    lda #$28                        ; 3:B075 ld a,028h                          메시지 28h: 마음의 구슬 다섯 개가 필요하다
    sta g_message_no                ; 3:B077 ld (g_message_no),a
    lda #$12                        ; 3:B07A ld a,012h                          게임 상태 12h = 메시지 표시
    jmp z_set_state                 ; 3:B07C jp set_state
