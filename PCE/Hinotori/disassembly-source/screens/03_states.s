; =============================================================================================
; 게임 상태 기계(부팅, 타이틀, 데모, 시작, 일시정지, 게임 오버)와 글·창 그리기
; screens/main.s가 읽는 조각. 줄 끝 주석 = 원본 뱅크:주소, 원본 Z80 명령, 설명. 읽는 법은 README.md.
; =============================================================================================

.segment "SCRCODE"

; ---- state00_boot_seq   원본 0:427E  (원본 파일 027Eh)
; 상태 0: 부팅 로고. 단계 0 준비 → 1 로고 펼치기 → 2 대기 → 3 어둡게 → 4 타이틀 화면 만들기 → 상태 1.
z_state00_boot_seq:
    dec zB0                         ; 0:427E djnz L_4290                        B-1이 0이 아니면 다음 단계 검사 (통과 = 단계 1)
    bne z_L_4290
                                    ; 0:4280 call sprites_disable               스프라이트를 끈 채로
    jsr z_boot_logo_reveal_step     ; 0:4283 call boot_logo_reveal_step         로고를 한 줄씩 더 펼친다
    lda g_boot_logo_done            ; 0:4286 ld a,(g_boot_logo_done)            다 펼치면 1
                                    ; 0:4289 or a
    bne r0_428A                     ; 0:428A ret z                              아직 펼치는 중
    rts
r0_428A:
    lda #$68                        ; 0:428B ld a,068h                          다음 단계의 대기 시간 104틱
    bra z_set_timer_next_substate   ; 0:428D jp set_timer_next_substate

; 단계 2: 로고를 보여 주며 104틱 기다린다.
z_L_4290:
    dec zB0                         ; 0:4290 djnz L_429D                        통과 = 단계 2
    bne z_L_429D
    ldx #<g_state_timer             ; 0:4292 ld hl,g_state_timer
    stx zL0
    ldx #>g_state_timer
    stx zH0
    lda (zHL0)                      ; 0:4295 dec (hl)                           g_state_timer 감소
    dec a
    sta (zHL0)
    beq r0_4296                     ; 0:4296 ret nz                             아직 대기 중
    rts
r0_4296:
    jsr q_palette_fade_begin        ; 0:4297 call palette_fade_begin            현재 팔레트를 읽고 페이드 카운터를 80h로
    bra z_next_substate             ; 0:429A jp next_substate

; 단계 3: 화면을 어둡게 한다.
z_L_429D:
    dec zB0                         ; 0:429D djnz L_42AC                        통과 = 단계 3
    bne z_L_42AC
    jsr z_palette_fade_out_2_entries ; 0:429F call palette_fade_out_2_entries    한 번에 색 2개, 틱마다 6개를 어둡게
    jsr z_palette_fade_out_2_entries ; 0:42A2 call palette_fade_out_2_entries
    jsr z_palette_fade_out_2_entries ; 0:42A5 call palette_fade_out_2_entries
    beq r0_42A8                     ; 0:42A8 ret nz                             Z = 페이드 카운터가 0 (마지막 호출의 결과)
    rts
r0_42A8:
    bra z_next_substate             ; 0:42A9 jp next_substate

; 단계 4: 타이틀 화면을 만들고 상태 1로 넘어간다.
z_L_42AC:
    dec zB0                         ; 0:42AC djnz L_42B7                        통과 = 단계 4
    bne z_L_42B7
    jsr z_title_screen_blank_setup  ; 0:42AE call title_screen_blank_setup      화면을 비우고 모든 색을 검게
    jsr z_title_screen_build        ; 0:42B1 call title_screen_build            타이틀 그림과 글자, 페이드 목표 팔레트 준비
    bra z_next_state                ; 0:42B4 jp next_state                      상태 1 (타이틀)

; 단계 0: 화면을 지우고 로고를 준비한다.
z_L_42B7:
                                    ; 0:42B7 call vdp_reset_vscroll             R#23(세로 스크롤) = 0
    jsr z_screen_clear_and_enable   ; 0:42BA call screen_clear_and_enable
    jsr z_boot_logo_setup           ; 0:42BD call boot_logo_setup               로고 그림을 페이지 1에 그리고 카운터를 초기화
    bra z_next_substate             ; 0:42C0 jp next_substate

; ---- set_timer_next_substate   원본 0:4345  (원본 파일 0345h)
; g_state_timer = A로 하고 아래 next_substate로 이어진다. 입력: A.
z_set_timer_next_substate:
    sta g_state_timer               ; 0:4345 ld (g_state_timer),a

; ---- next_substate   원본 0:4348  (원본 파일 0348h)
; 현재 상태의 단계를 1 올린다. 파괴: HL, F. 뱅크 2, 6, 9에서도 부른다.
z_next_substate:
    ldx #<g_substate                ; 0:4348 ld hl,g_substate
    stx zL0
    ldx #>g_substate
    stx zH0
    lda (zHL0)                      ; 0:434B inc (hl)
    inc a
    sta (zHL0)
    rmb0 zXP                        ; 0:434C ret
    rts

; ---- next_state   원본 0:4390  (원본 파일 0390h)
; 다음 번호의 상태로 넘어간다. 단계 = 0, 타이머 = 20h. 파괴: A, F, HL.
z_next_state:
    lda #$20                        ; 0:4390 ld a,020h                          기본 타이머 32틱
    sta g_state_timer               ; 0:4392 ld (g_state_timer),a
    ldx #<g_state                   ; 0:4395 ld hl,g_state
    stx zL0
    ldx #>g_state
    stx zH0
    lda (zHL0)                      ; 0:4398 inc (hl)                           상태 번호 + 1
    inc a
    sta (zHL0)
    jmp z_L_4399

; ---- state01_title   원본 0:42C3  (원본 파일 02C3h)
; 상태 1: 타이틀. 단계 0 밝게 → 1 대기 → 2 어둡게 → 상태 2(데모).
; 버튼으로 게임을 시작하는 처리는 이 뒤에 실행되는 state_post에 있다.
z_state01_title:
    dec zB0                         ; 0:42C3 djnz L_42D5                        통과 = 단계 1
    bne z_L_42D5
    lda g_frame_counter             ; 0:42C5 ld a,(g_frame_counter)
    and #$07                        ; 0:42C8 and 007h                           8틱에 한 번만 타이머를 줄인다
    beq r0_42CA                     ; 0:42CA ret nz                             8의 배수 틱이 아니면 쉰다
    rts
r0_42CA:
    ldx #<g_state_timer             ; 0:42CB ld hl,g_state_timer
    stx zL0
    ldx #>g_state_timer
    stx zH0
    lda (zHL0)                      ; 0:42CE dec (hl)                           대기 시간 감소
    dec a
    sta (zHL0)
    beq r0_42CF                     ; 0:42CF ret nz
    rts
r0_42CF:
    jsr q_palette_fade_begin        ; 0:42D0 call palette_fade_begin            시간이 다 되면 어둡게 할 준비
    bra z_next_substate             ; 0:42D3 jr next_substate

; 단계 2: 어둡게 한 뒤 데모로 넘어간다.
z_L_42D5:
    dec zB0                         ; 0:42D5 djnz L_42DE                        통과 = 단계 2
    bne z_L_42DE
    jsr z_palette_fade_out_2_entries ; 0:42D7 call palette_fade_out_2_entries    한 틱에 색 2개씩
    beq r0_42DA                     ; 0:42DA ret nz                             Z = 페이드 끝
    rts
r0_42DA:
    bra z_next_state                ; 0:42DB jp next_state                      상태 2 (데모)

; 단계 0: 타이틀을 밝게 하고 곡을 시작한다.
z_L_42DE:
    jsr z_palette_fade_in_2_entries ; 0:42DE call palette_fade_in_2_entries     목표 팔레트 쪽으로 색 2개씩
    beq r0_42E1                     ; 0:42E1 ret nz                             아직 밝아지는 중
    rts
r0_42E1:
    lda #$61                        ; 0:42E2 ld a,061h                          61h = 타이틀 곡
    jsr sound_request               ; 0:42E4 call sound_request
    lda #$1C                        ; 0:42E7 ld a,01ch                          대기 28회 x 8틱
    bra z_set_timer_next_substate   ; 0:42E9 jr set_timer_next_substate

; ---- state02_demo   원본 0:42EB  (원본 파일 02EBh)
; 상태 2: 데모 재생. 단계 0에서 준비하고 단계 1에서 플레이 갱신을 돌린다.
; 입력은 demo_input_step이 기록에서 넣는다. F1~F5도 기록된 값이며, 실제 입력은 state_post가 따로 본다.
z_state02_demo:
    dec zB0                         ; 0:42EB djnz L_4339                        단계 0은 L_4339
    bne z_L_4339
    jsr z_demo_play_update          ; 0:42ED call demo_play_update              g_player_hp를 7Fh로 채우고 play_update를 부른다
    lda g_play_active               ; 0:42F0 ld a,(g_play_active)               0이면 데모 종료
                                    ; 0:42F3 or a
    beq z_L_4323                    ; 0:42F4 jr z,L_4323                        데모를 끝낸다
    lda g_fkey123_pressed           ; 0:42F6 ld a,(g_fkey123_pressed)           새로 눌린 기능 키: bit0 = F1, bit1 = F2, bit2 = F3
    lsr a                           ; 0:42F9 rra                                F1을 carry로
    ldx #$0A                        ; 0:42FA ld b,00ah                          상태 10: 일시정지
    stx zB0
    bcs z_set_state_from_b          ; 0:42FC jp c,set_state_from_b
    lsr a                           ; 0:42FF rra                                F2를 carry로
    ldx #$0D                        ; 0:4300 ld b,00dh                          F2 → 상태 13: 무기 구입 창
    stx zB0
    bcs z_set_state_from_b          ; 0:4302 jp c,set_state_from_b
    lsr a                           ; 0:4305 rra                                F3을 carry로
    ldx #$11                        ; 0:4306 ld b,011h                          F3 → 상태 17: 아이템 정보 화면
    stx zB0
    bcs z_set_state_from_b          ; 0:4308 jp c,set_state_from_b
    ldx #<g_restart_flag            ; 0:430B ld hl,g_restart_flag               bit7 = 지역 변경 요청
    stx zL0
    ldx #>g_restart_flag
    stx zH0
    lda (zHL0)                      ; 0:430E bit 7,(hl)
    and #$80
    beq r0_4310                     ; 0:4310 call nz,area_change                요청이 있으면 지역을 다시 적재
    jsr z_area_change
r0_4310:
    lda g_row7_pressed              ; 0:4313 ld a,(g_row7_pressed)              새로 눌린 키: bit0 = F4, bit1 = F5
    ldx #$0E                        ; 0:4316 ld b,00eh                          F4 → 상태 14: 지역 지도
    stx zB0
    lsr a                           ; 0:4318 rrca                               F4를 carry로
    bcc m0_4318
    ora #$80
m0_4318:
    bcs z_set_state_from_b          ; 0:4319 jp c,set_state_from_b
    ldx #$0F                        ; 0:431C ld b,00fh                          F5 → 상태 15: 스테이지 지도
    stx zB0
    lsr a                           ; 0:431E rrca                               F5를 carry로
    bcs r0_431F                     ; 0:431F ret nc                             눌린 것이 없으면 계속
    rts
r0_431F:
    bra z_set_state_from_b          ; 0:4320 jp set_state_from_b

; 데모 끝: 소리를 줄이며 끄고 부팅 로고(상태 0)로 돌아간다.
z_L_4323:
    lda #$74                        ; 0:4323 ld a,074h                          74h = 네 채널 모두 바로 끝나는 빈 곡 (소리 정지)
    sta g_snd_fade_next_id          ; 0:4325 ld (g_snd_fade_next_id),a          페이드아웃이 끝나면 74h를 재생
    ldx #<g_flags                   ; 0:4328 ld hl,g_flags
    stx zL0
    ldx #>g_flags
    stx zH0
    lda (zHL0)                      ; 0:432B res 0,(hl)                         데모 표시 해제
    and #$FE
    sta (zHL0)
    jmp z_L_432D

; 상태 2 단계 0: 화면을 지우고 다음 데모를 시작한다. 아래로 이어져 단계 1이 된다.
z_L_4339:
    jsr z_screen_clear_and_enable   ; 0:4339 call screen_clear_and_enable
    cla                             ; 0:433C xor a
    sta g_demo_end_wait             ; 0:433D ld (g_demo_end_wait),a             데모 종료 대기 카운터를 지운다
    jsr z_demo_start                ; 0:4340 call demo_start                    데모 번호에 맞는 지역·무기로 플레이 준비
    lda #$20                        ; 0:4343 ld a,020h                          타이머 32 (이어지는 코드가 저장)
    jmp z_set_timer_next_substate

; ---- set_state_from_b   원본 0:43ED  (원본 파일 03EDh)
; 상태를 B로 바꾼다. 입력: B = 새 상태. 단계와 타이머는 set_state가 정한다. 뱅크 2, 6, 9에서도 부른다.
z_set_state_from_b:
    lda zB0                         ; 0:43ED ld a,b
    jmp z_set_state                 ; 0:43EE jp set_state

; ---- state03_play_start   원본 0:434D  (원본 파일 034Dh)
; 상태 3: 플레이 시작. 단계 0 곡 요청 → 1 "PLAY START" 점멸 → 2 새 게임 변수 초기화 → 상태 4.
z_state03_play_start:
    dec zB0                         ; 0:434D djnz L_4360                        통과 = 단계 1
    bne z_L_4360
    ldx #<g_state_timer             ; 0:434F ld hl,g_state_timer
    stx zL0
    ldx #>g_state_timer
    stx zH0
    lda (zHL0)                      ; 0:4352 dec (hl)                           "PLAY START" 표시 시간
    dec a
    sta (zHL0)
    bne *+5                         ; 0:4353 jr z,next_substate                 20틱이 지나면 단계 2로
    jmp z_next_substate
    lda (zHL0)                      ; 0:4355 bit 1,(hl)                         타이머 bit1로 2틱마다 켜고 끈다 (ld는 플래그를 바꾸지 않음)
    and #$02
    php                             ; 0:4357 ld hl,txt_play_start               "PLAY START" 글자 목록
    ldx #<(d_txt_play_start)
    stx zL0
    ldx #>(d_txt_play_start)
    stx zH0
    plp
    beq z_draw_text_list            ; 0:435A jp z,draw_text_list                bit1 = 0: 글자를 그린다
    bra z_erase_text_list           ; 0:435D jp erase_text_list                 bit1 = 1: 같은 자리를 지운다

; 단계 2: 플레이 화면과 새 게임 변수를 준비한다.
z_L_4360:
    dec zB0                         ; 0:4360 djnz L_4371                        통과 = 단계 2
    bne z_L_4371
    jsr z_play_screen_init          ; 0:4362 call play_screen_init              화면을 지우고 기본 팔레트 적재
                                    ; 0:4365 call vdp_wait_command_end          VDP 명령이 끝날 때까지 대기
    jsr z_init_new_game_vars        ; 0:4368 call init_new_game_vars            잔기·점수·지역 등 초기화
                                    ; 0:436B call apply_companion_menu_choices  동반 메뉴에서 정한 스테이지와 잔기를 덮어쓴다
    jmp z_next_state                ; 0:436E jp next_state                      상태 4

; 단계 0: 이전 곡을 끊고 시작 곡을 요청한다.
z_L_4371:
    lda #$74                        ; 0:4371 ld a,074h                          74h = 빈 곡: 재생 중인 소리를 멈춘다
    jsr sound_request_filtered      ; 0:4373 call sound_request_filtered
                                    ; 0:4376 call vdp_wait_command_end
    lda #$64                        ; 0:4379 ld a,064h                          64h = 플레이 시작 곡
    jsr sound_request               ; 0:437B call sound_request
    lda #$14                        ; 0:437E ld a,014h                          "PLAY START"를 20틱 보여 준다
    jmp z_set_timer_next_substate   ; 0:4380 jp set_timer_next_substate

; ---- draw_text_list   원본 0:4F87  (원본 파일 0F87h)
; 텍스트 목록을 화면(페이지 0)에 그린다. 스크롤은 더하지 않는다.
; 목록 형식: x, y, 문자들. 0 = 빈칸, FEh = 새 x,y가 이어짐, FFh = 끝.
; 입력: HL = 목록. 출력: HL = FFh 다음 주소, DE = 마지막 글자 다음 좌표. 파괴: AF, BC, AF'
; 타이틀·동반 카트리지 메뉴(뱅크 0)와 저장·불러오기 화면(뱅크 9)이 부른다.
z_draw_text_list:
    ldx #$FF                        ; 0:4F87 ld c,0ffh                          문자 마스크 FFh: 문자 코드를 그대로 쓴다
    stx zC0
    bra z_L_4F8D                    ; 0:4F89 jr L_4F8D                          아래 지우기 진입점의 마스크 설정을 건너뜀

; ---- erase_text_list   원본 0:4F8B  (원본 파일 0F8Bh)
; 같은 목록을 읽되 모든 문자를 코드 0(빈칸)으로 그려 글을 지운다.
; 입력: HL = 목록. 나머지는 draw_text_list와 같다.
; 주의: 목록에 FEh가 있으면 draw_text_list로 돌아가 마스크가 FFh가 되므로, 둘째 줄부터는 지우지 않고 그린다.
z_erase_text_list:
    stz zC0                         ; 0:4F8B ld c,000h                          문자 마스크 0: 모든 문자가 빈칸이 됨
z_L_4F8D:
    lda (zHL0)                      ; 0:4F8D ld d,(hl)                          D = 첫 글자의 x
    sta zD0
    inc zL0                         ; 0:4F8E inc hl
    bne m0_4F8E
    inc zH0
m0_4F8E:
    lda (zHL0)                      ; 0:4F8F ld e,(hl)                          E = 첫 글자의 y
    sta zE0
    inc zL0                         ; 0:4F90 inc hl
    bne m0_4F90
    inc zH0
m0_4F90:

; 문자 하나씩 처리하는 반복부. 제어 코드는 B를 1씩 늘려 0이 되는지로 가려낸다.
z_L_4F91:
    lda (zHL0)                      ; 0:4F91 ld a,(hl)                          다음 문자 또는 제어 코드
    inc zL0                         ; 0:4F92 inc hl
    bne m0_4F92
    inc zH0
m0_4F92:
    sta zB0                         ; 0:4F93 ld b,a                             제어 코드 검사용 복사본 (A는 문자로 남김)
    inc zB0                         ; 0:4F94 inc b                              FFh였으면 0이 됨
    bne r0_4F95                     ; 0:4F95 ret z                              FFh = 목록 끝
    rts
r0_4F95:
    inc zB0                         ; 0:4F96 inc b                              FEh였으면 여기서 0
    beq z_draw_text_list            ; 0:4F97 jr z,draw_text_list                FEh = 새 좌표부터 다시 (마스크도 FFh로 되돌아감)
    and zC0                         ; 0:4F99 and c                              마스크 적용: 지우기면 0
    jsr z_draw_char                 ; 0:4F9A call draw_char                     (D,E)에 8x8 한 글자
    lda zD0                         ; 0:4F9D ld a,d
    clc                             ; 0:4F9E add a,008h                         다음 글자 칸 (x += 8)
    adc #$08
    sta zD0                         ; 0:4FA0 ld d,a
    bra z_L_4F91                    ; 0:4FA1 jr L_4F91                          다음 문자로

; ---- state04_stage_setup   원본 0:4383  (원본 파일 0383h)
; 상태 4: 스테이지 준비. 단계 0에서 잔기를 하나 줄이고, 단계 1에서 지역을 적재한 뒤 상태 5로 간다.
z_state04_stage_setup:
    dec zB0                         ; 0:4383 djnz L_439E                        단계 0은 L_439E
    bne z_L_439E
    jsr q_play_area_setup           ; 0:4385 call play_area_setup               타일·지도·플레이어·적 배치를 준비
    ldx #<g_play_active             ; 0:4388 ld hl,g_play_active
    stx zL0
    ldx #>g_play_active
    stx zH0
    lda #$01                        ; 0:438B ld (hl),001h                       플레이 중 표시
    sta (zHL0)
    jmp z_next_state                ; 0:438D call sprites_enable                이어서 next_state로 상태 5

; 상태 4 단계 0: 잔기를 하나 줄이고 화면을 끈다.
z_L_439E:
                                    ; 0:439E call vdp_apply_vscroll             g_vscroll_px를 VDP R#23에 쓴다
    ldx #<g_rest_bcd                ; 0:43A1 ld hl,g_rest_bcd
    stx zL0
    ldx #>g_rest_bcd
    stx zH0
    lda (zHL0)                      ; 0:43A4 ld a,(hl)
                                    ; 0:43A5 or a                               잔기가 0이면 줄이지 않는다
    beq z_L_43AC                    ; 0:43A6 jr z,L_43AC
    sed                             ; 0:43A8 add a,099h                         BCD에서 99h를 더하는 것은 1을 빼는 것과 같다
    clc
    adc #$99
    cld
                                    ; 0:43AA daa
    sta (zHL0)                      ; 0:43AB ld (hl),a
z_L_43AC:
    jsr q_screen_disable            ; 0:43AC call screen_disable                단계 1의 적재가 보이지 않게 화면을 끈다
                                    ; 0:43AF call sprites_disable               스프라이트도 끈다
    jmp z_next_substate             ; 0:43B2 jp next_substate

; ---- state05_play   원본 0:43B5  (원본 파일 03B5h)
; 상태 5: 플레이. 한 틱의 플레이를 갱신하고, 끝났는지와 기능 키를 확인한다.
; 키 우선순위: F1, F2, F3, F4, F5. 사망 연출 중에는 기능 키를 무시한다.
; area_change가 상태를 8로 바꿔도 여기로 돌아와 나머지를 계속 실행한다.
z_state05_play:
    ldx #<g_restart_flag            ; 0:43B5 ld hl,g_restart_flag               bit7 = 지역 변경 요청
    stx zL0
    ldx #>g_restart_flag
    stx zH0
    lda (zHL0)                      ; 0:43B8 bit 7,(hl)
    and #$80
    beq r0_43BA                     ; 0:43BA call nz,area_change                스테이지가 달라지면 안에서 상태 8로 바꾼다
    jsr z_area_change
r0_43BA:
    jsr q_play_update               ; 0:43BD call play_update                   스크롤, 적, 플레이어, 충돌 등 전체 갱신
    lda g_play_active               ; 0:43C0 ld a,(g_play_active)               사망 연출이 끝나면 0이 된다
                                    ; 0:43C3 or a
    bne *+5                         ; 0:43C4 jp z,next_state                    상태 6: 잔기 확인
    jmp z_next_state
    lda g_player_state              ; 0:43C7 ld a,(g_player_state)
    cmp #$02                        ; 0:43CA cp 002h                            2 = 사망 중
    bne r0_43CC                     ; 0:43CC ret z                              사망 중에는 기능 키를 받지 않는다
    rts
r0_43CC:
    lda g_fkey123_pressed           ; 0:43CD ld a,(g_fkey123_pressed)           새로 눌린 기능 키: bit0 = F1, bit1 = F2, bit2 = F3
    bcs n0_43D0a                    ; 0:43D0 rra                                F1을 carry로
    sec
    bra n0_43D0b
n0_43D0a: clc
n0_43D0b:
    ror a
    ldx #$0A                        ; 0:43D1 ld b,00ah                          F1 → 상태 10: 일시정지
    stx zB0
    bcc *+5                         ; 0:43D3 jr c,set_state_from_b
    jmp z_set_state_from_b
    lsr a                           ; 0:43D5 rra                                F2를 carry로
    ldx #$0D                        ; 0:43D6 ld b,00dh                          F2 → 상태 13: 무기 구입 창
    stx zB0
    bcc *+5                         ; 0:43D8 jr c,set_state_from_b
    jmp z_set_state_from_b
    lsr a                           ; 0:43DA rra                                F3을 carry로
    ldx #$11                        ; 0:43DB ld b,011h                          F3 → 상태 17: 아이템 정보 화면
    stx zB0
    bcc *+5                         ; 0:43DD jr c,set_state_from_b
    jmp z_set_state_from_b
    lda g_row7_pressed              ; 0:43DF ld a,(g_row7_pressed)              새로 눌린 키: bit0 = F4, bit1 = F5
    ldx #$0E                        ; 0:43E2 ld b,00eh                          F4 → 상태 14: 지역 지도
    stx zB0
    lsr a                           ; 0:43E4 rrca                               F4를 carry로
    bcc m0_43E4
    ora #$80
m0_43E4:
    bcc *+5                         ; 0:43E5 jr c,set_state_from_b
    jmp z_set_state_from_b
    ldx #$0F                        ; 0:43E7 ld b,00fh                          F5 → 상태 15: 스테이지 지도
    stx zB0
    lsr a                           ; 0:43E9 rrca                               F5를 carry로
    bcc *+5                         ; 0:43EA jr c,set_state_from_b
    jmp z_set_state_from_b
    rts                             ; 0:43EC ret

; ---- state06_rest_check   원본 0:4411  (원본 파일 0411h)
; 상태 6: 사망 뒤 잔기 확인. 잔기가 남았으면 상태 4(재시작), 0이면 게임 오버(상태 7)로 간다.
; 잔기 보전 치트가 켜져 있으면 1을 더해 상태 4의 감소를 상쇄한다.
; 치트 중 잔기가 99이면 더한 값이 00이 되어 저장은 건너뛰지만 게임 오버로 간다.
z_state06_rest_check:
    stz zL0                         ; 0:4411 ld hl,00000h
    stz zH0
    ldx zL0                         ; 0:4414 ld (g_unused_c170),hl              쓰기만 하고 읽는 코드가 없는 워드
    stx g_unused_c170
    ldx zH0
    stx g_unused_c170+1
    ldx #<g_rest_bcd                ; 0:4417 ld hl,g_rest_bcd                   상태 4가 곧 줄일 잔기
    stx zL0
    ldx #>g_rest_bcd
    stx zH0
    lda g_cheat_inf_rest            ; 0:441A ld a,(g_cheat_inf_rest)            키워드 NANDANANDANANDA
                                    ; 0:441D or a
    php                             ; 0:441E ld a,(hl)
    lda (zHL0)
    plp
    beq z_L_4427                    ; 0:441F jr z,L_4427                        치트가 꺼져 있으면 그대로 검사 (ld는 플래그를 바꾸지 않음)
    sed                             ; 0:4421 add a,001h                         BCD로 1을 더한다
    clc
    adc #$01
    cld
                                    ; 0:4423 daa                                십진 보정. Z = 99에서 넘침
    beq z_L_4427                    ; 0:4424 jr z,L_4427                        99 → 00이면 저장하지 않는다
    sta (zHL0)                      ; 0:4426 ld (hl),a
z_L_4427:
    ora #$00                        ; 0:4427 or a                               A = 잔기
    bne z_L_442C                    ; 0:4428 jr nz,L_442C                       남아 있으면 재시작
    bra z_L_4431                    ; 0:442A jr L_4431                          0: 게임 오버
z_L_442C:
    lda #$04                        ; 0:442C ld a,004h                          상태 4: 잔기를 줄이고 재시작. 컨티뉴도 여기로 온다
    jmp z_set_state                 ; 0:442E jp set_state
z_L_4431:
    lda #$6D                        ; 0:4431 ld a,06dh                          6Dh = 게임 오버 곡
    jsr sound_request_filtered      ; 0:4433 call sound_request_filtered
    jmp z_next_state                ; 0:4436 jp next_state                      상태 7

; ---- state07_game_over   원본 0:4439  (원본 파일 0439h)
; 상태 7: 게임 오버. 단계 0 화면 표시 → 1 컨티뉴 선택 대기 → 2 곡이 끝나면 재시작.
; 선택 시간은 타이머가 아니라 게임 오버 곡의 길이다. 단계 0이 넣는 타이머 78h는 읽지 않는다.
z_state07_game_over:
    dec zB0                         ; 0:4439 djnz L_4480                        통과 = 단계 1
    bne z_L_4480
    lda g_row7_pressed              ; 0:443B ld a,(g_row7_pressed)
    and #$02                        ; 0:443E and 002h                           bit1 = F5가 새로 눌림
    bne z_L_4451                    ; 0:4440 jr nz,L_4451                       F5: 컨티뉴
    lda g_snd_ch0_id                ; 0:4442 ld a,(g_snd_ch0_id)                채널 0의 사운드 번호. 곡이 끝나면 0
                                    ; 0:4445 or a
    beq r0_4446                     ; 0:4446 ret nz                             곡이 재생되는 동안 계속 기다린다
    rts
r0_4446:
    jmp z_return_to_boot_seq

; 컨티뉴를 골랐다: 잔기를 3으로 하고 점수를 지운 뒤 復活(부활) 그림을 표시한다.
z_L_4451:
    lda #$03                        ; 0:4451 ld a,003h                          잔기 3 (상태 4가 1을 줄임)
    sta g_rest_bcd                  ; 0:4453 ld (g_rest_bcd),a                  BCD 잔기
    cla                             ; 0:4456 xor a                              A, H, L을 모두 0으로
    sta zH0                         ; 0:4457 ld h,a
    sta zL0                         ; 0:4458 ld l,a
    ldx zL0                         ; 0:4459 ld (g_extend_counter),hl           추가 잔기용 누적 점수도 0
    stx g_extend_counter
    ldx zH0
    stx g_extend_counter+1
    ldx zL0                         ; 0:445C ld (g_score),hl                    점수 24비트를 0으로
    stx g_score
    ldx zH0
    stx g_score+1
    sta g_score_hi                  ; 0:445F ld (g_score_hi),a
    ldx #<$2020                     ; 0:4462 ld hl,02020h                       x=20h, y=20h (주소가 아니라 좌표. 아래 상수도 같음)
    stx zL0
    ldx #>$2020
    stx zH0
    ldx #<$A080                     ; 0:4465 ld bc,0a080h                       폭 A0h, 높이 80h
    stx zC0
    ldx #>$A080
    stx zB0
    stz zD0                         ; 0:4468 ld d,000h                          페이지 0
    lda #$FF                        ; 0:446A ld a,0ffh                          색 15 두 픽셀
    jsr q_vdp_fill_rect             ; 0:446C call vdp_fill_rect                 GAME OVER 글자가 있던 영역을 칠한다
    ldx #<$C0A0                     ; 0:446F ld hl,0c0a0h                       원본 x=C0h, y=A0h (RAM 주소가 아님). 復活(부활) 그림
    stx zL0
    ldx #>$C0A0
    stx zH0
    ldx #<$7060                     ; 0:4472 ld de,07060h                       대상 x=70h, y=60h
    stx zE0
    ldx #>$7060
    stx zD0
    lda #$48                        ; 0:4475 ld a,048h                          원본 페이지 1, 대상 페이지 0, 논리 연산 TIMP(색 0은 투명)
    ldx #<$2010                     ; 0:4477 ld bc,02010h                       폭 20h, 높이 10h
    stx zC0
    ldx #>$2010
    stx zB0
    jsr q_vdp_copy_logical_wrap_dy  ; 0:447A call vdp_copy_logical_wrap_dy
    jmp z_next_substate             ; 0:447D jp next_substate                   단계 2

; 단계 2: 재생 중인 곡이 끝나면 장비를 정리하고 상태 4로 재시작한다.
z_L_4480:
    dec zB0                         ; 0:4480 djnz L_448C                        통과 = 단계 2
    bne z_L_448C
    lda g_snd_ch0_id                ; 0:4482 ld a,(g_snd_ch0_id)                채널 0의 곡이 끝났는가
                                    ; 0:4485 or a
    beq r0_4486                     ; 0:4486 ret nz                             곡이 끝날 때까지 기다린다
    rts
r0_4486:
    jsr z_equip_reset_on_continue   ; 0:4487 call equip_reset_on_continue       장비 보존 아이템이 있으면 하나 쓰고 유지, 없으면 초기화
    jmp z_L_442C                    ; 0:448A jr L_442C                          상태 4

; 단계 0: "GAME OVER"와 "F5 > CONTINUE"를 표시한다.
z_L_448C:
    jsr z_screen_clear_and_enable   ; 0:448C call screen_clear_and_enable
    ldx #<(d_txt_game_over)         ; 0:448F ld hl,txt_game_over                "GAME  OVER" 글자 목록
    stx zL0
    ldx #>(d_txt_game_over)
    stx zH0
    jsr z_draw_text_list_scrolled   ; 0:4492 call draw_text_list_scrolled
    jsr z_draw_continue_prompt      ; 0:4495 call draw_continue_prompt          "F5 > CONTINUE" 안내
                                    ; 0:4498 call nop_game_over_hook            빈 루틴
    lda #$78                        ; 0:449B ld a,078h                          타이머 78h. 이 상태의 다른 단계는 읽지 않는다
    jmp z_set_timer_next_substate   ; 0:449D jp set_timer_next_substate

; ---- state08_rest_inc   원본 0:44A0  (원본 파일 04A0h)
; 상태 8: 스테이지가 바뀔 때 area_change가 고른다. 잔기를 1 늘리고 상태 4로 간다.
; 상태 4가 잔기를 1 줄이므로 결과는 그대로다. 상한 검사가 없어 99이면 00이 된다.
z_state08_rest_inc:
    ldx #<g_rest_bcd                ; 0:44A0 ld hl,g_rest_bcd
    stx zL0
    ldx #>g_rest_bcd
    stx zH0
    lda (zHL0)                      ; 0:44A3 ld a,(hl)
    sed                             ; 0:44A4 add a,001h                         BCD 1 증가
    clc
    adc #$01
    cld
                                    ; 0:44A6 daa                                십진 보정
    sta (zHL0)                      ; 0:44A7 ld (hl),a
    lda #$04                        ; 0:44A8 ld a,004h                          상태 4
    jmp z_set_state                 ; 0:44AA jp set_state

; ---- state10_pause   원본 0:44AD  (원본 파일 04ADh)
; 상태 10: F1 일시정지. 단계 0 창 열기 → 1 키 대기 → 2 닫고 복귀. 1에서 HOME을 누르면 3(암호 화면).
z_state10_pause:
    lda g_play_block_flag           ; 0:44AD ld a,(g_play_block_flag)           0이 아닌 값을 쓰는 ROM 코드는 없음
                                    ; 0:44B0 or a
    php                             ; 0:44B1 ld a,005h                          막혀 있으면 상태 5로 되돌린다
    lda #$05
    plp
    beq *+5                         ; 0:44B3 jp nz,set_state
    jmp z_set_state
    lda zB0                         ; 0:44B6 ld a,b                             B = 단계
    dec a                           ; 0:44B7 dec a
    bne *+5                         ; 0:44B8 jp z,L_4552                        단계 1: 키 대기
    jmp z_L_4552
    dec a                           ; 0:44BB dec a
    bne *+5                         ; 0:44BC jp z,L_4579                        단계 2: 창 닫기
    jmp z_L_4579
    bmi *+5                         ; 0:44BF jp p,L_459F                        부호 없음 = 단계 3 이상: 암호 화면. 단계 0은 음수라 통과
    jmp z_L_459F
                                    ; 0:44C2 call sprites_disable               창 위에 스프라이트가 겹치지 않게 끈다
    ldx #<$3820                     ; 0:44C5 ld hl,03820h                       창의 위치 x=38h, y=20h
    stx zL0
    ldx #>$3820
    stx zH0
    lda #$CC                        ; 0:44C8 ld a,0cch                          색 12 두 픽셀 (테두리가 될 색)
; [이식] 일시정지 창을 아래로 늘려 선택 메뉴 자리를 만들었다.
;        원본 0:44CA~44CC: ld bc,09040h
    ldx #<$9088                     ; 0:44CA ld bc,09088h
    stx zC0
    ldx #>$9088
    stx zB0
    jsr z_popup_window_open         ; 0:44CD call popup_window_open             가려질 배경을 페이지 1에 보관하고 창을 칠한다
    ldx #<$3A22                     ; 0:44D0 ld hl,03a22h                       창 안쪽 x=3Ah, y=22h (테두리 2픽셀)
    stx zL0
    ldx #>$3A22
    stx zH0
    lda g_vscroll_px                ; 0:44D3 ld a,(g_vscroll_px)                세로 스크롤만큼 y를 옮긴다
    clc                             ; 0:44D6 add a,l
    adc zL0
    sta zL0                         ; 0:44D7 ld l,a
    lda #$FF                        ; 0:44D8 ld a,0ffh                          색 15 두 픽셀
    stz zD0                         ; 0:44DA ld d,000h
; [이식] 일시정지 창을 아래로 늘려 선택 메뉴 자리를 만들었다.
;        원본 0:44DC~44DE: ld bc,08c3ch
    ldx #<$8C84                     ; 0:44DC ld bc,08c84h
    stx zC0
    ldx #>$8C84
    stx zB0
    jsr q_vdp_fill_rect_wrap_dy     ; 0:44DF call vdp_fill_rect_wrap_dy         화면 아래쪽에서 끊기면 둘로 나눠 칠한다
    ldx #<(d_txt_pause_screen)      ; 0:44E2 ld hl,txt_pause_screen             PAUSE, STAGE, REST, SCORE 글자
    stx zL0
    ldx #>(d_txt_pause_screen)
    stx zH0
    jsr z_draw_text_list_scrolled   ; 0:44E5 call draw_text_list_scrolled
    ldx g_score                     ; 0:44E8 ld hl,(g_score)                    점수 24비트 이진값 = B:HL
    stx zL0
    ldx g_score+1
    stx zH0
    lda g_score_hi                  ; 0:44EB ld a,(g_score_hi)
    sta zB0                         ; 0:44EE ld b,a
    jsr z_bin24_to_bcd              ; 0:44EF call bin24_to_bcd                  결과 BCD = C:D:E
    ldx #<g_newgame_clear_start     ; 0:44F2 ld hl,g_newgame_clear_start        C155h~C157h를 BCD 임시 자리로 쓴다
    stx zL0
    ldx #>g_newgame_clear_start
    stx zH0
    lda zE0                         ; 0:44F5 ld (hl),e                          최하위 두 자리부터 저장
    sta (zHL0)
    inc zL0                         ; 0:44F6 inc hl
    bne m0_44F6
    inc zH0
m0_44F6:
    lda zD0                         ; 0:44F7 ld (hl),d
    sta (zHL0)
    inc zL0                         ; 0:44F8 inc hl
    bne m0_44F8
    inc zH0
m0_44F8:
    lda zC0                         ; 0:44F9 ld (hl),c
    sta (zHL0)
    ldx #<$8050                     ; 0:44FA ld de,08050h                       점수 위치 x=80h, y=50h
    stx zE0
    ldx #>$8050
    stx zD0
    ldx #$03                        ; 0:44FD ld b,003h                          3바이트 = 6자리. HL은 최상위 바이트
    stx zB0
    jsr z_draw_bcd_digits           ; 0:44FF call draw_bcd_digits               점수 6자리
    ldx #<g_rest_bcd                ; 0:4502 ld hl,g_rest_bcd                   잔기 2자리
    stx zL0
    ldx #>g_rest_bcd
    stx zH0
    ldx #<$9044                     ; 0:4505 ld de,09044h                       잔기 위치 x=90h, y=44h
    stx zE0
    ldx #>$9044
    stx zD0
    ldx #$01                        ; 0:4508 ld b,001h
    stx zB0
    jsr z_draw_bcd_digits           ; 0:450A call draw_bcd_digits
    lda g_stage                     ; 0:450D ld a,(g_stage)
    dec a                           ; 0:4510 dec a                              스테이지 1~6 → 색인 0~5
    ldx #<(d_tbl_pause_icon_by_stage) ; 0:4511 ld hl,tbl_pause_icon_by_stage      스테이지 이름 그림 번호 표
    stx zL0
    ldx #>(d_tbl_pause_icon_by_stage)
    stx zH0
    jsr z_read_word_at_hl_plus_a    ; 0:4514 call read_word_at_hl_plus_a        A = 표의 바이트 (HL에 들어가는 워드는 쓰지 않음)
    ldx #<$9034                     ; 0:4517 ld hl,09034h                       그림 위치 x=90h, y=34h
    stx zL0
    ldx #>$9034
    stx zH0
    jsr z_L_8186                    ; 0:451A call draw_tile16_icon_on_screen    스테이지 이름 한자(16x16)를 그린다
    jsr z_next_substate             ; 0:451D call next_substate                 단계 1: 키 대기
    lda #$70                        ; 0:4520 ld a,070h                          70h = 일시정지 곡. snd_request가 원래 곡의 채널을 보관한다
    jmp sound_request_filtered      ; 0:4522 jp sound_request_filtered

; 상태 10 단계 1: 키를 기다린다. HOME이면 암호 화면, 다른 게임 입력이면 창을 닫는다.
; [이식] 일시정지 중의 입력은 pause_menu가 맡는다. 결과 0 = 계속, 1 = 닫기, 2 = 암호 화면.
;        원본 0:4552~4562: ld a,008h / call SNSMAT / bit 1,a / jr z,L_4563 / ld a,(g_input_pressed) / or a … 모두 8개
z_L_4552:
    jsr q_pause_menu                ; 0:4552 call pause_menu
    ora #$00                        ; 0:4552 or a
    bne r0_4552                     ; 0:4552 ret z
    rts
r0_4552:
    dec a                           ; 0:4552 dec a
    bne *+5                         ; 0:4552 jp z,next_substate
    jmp z_next_substate

; HOME: 일시정지 창을 닫고 단계 3(암호 화면)으로 간다.
    ldx #<$3820                     ; 0:4563 ld hl,03820h                       창을 열 때와 같은 x, y
    stx zL0
    ldx #>$3820
    stx zH0
                                    ; 0:4566 ld bc,09040h                       같은 폭과 높이
    jsr z_popup_window_close        ; 0:4569 call popup_window_close            보관한 배경을 되돌린다
                                    ; 0:456C call reload_area_tile_graphics     배경 보관에 쓴 페이지 1의 타일을 다시 적재
    cla                             ; 0:456F xor a
    sta g_password_step             ; 0:4570 ld (g_password_step),a             암호 화면을 첫 단계부터
    ldx #<g_substate                ; 0:4573 ld hl,g_substate
    stx zL0
    ldx #>g_substate
    stx zH0
    lda #$03                        ; 0:4576 ld (hl),003h                       단계 3
    sta (zHL0)
    rts                             ; 0:4578 ret

; 단계 2: 창을 닫고 상태 5(플레이)로 돌아간다. 곡도 되돌린다.
z_L_4579:
    lda g_snd_save_lock             ; 0:4579 ld a,(g_snd_save_lock)             0이 아니면 시간 정지 곡(4Ch)이 채널을 보관해 둔 상태
                                    ; 0:457C or a
    php                             ; 0:457D ld a,001h                          복원 요청 값 (ld는 플래그를 바꾸지 않음)
    lda #$01
    plp
    beq z_L_4588                    ; 0:457F jp z,L_4588                        보관 잠금이 없으면 A=1: 원래 곡을 되살리게 한다
    lda #$4C                        ; 0:4582 ld a,04ch                          잠금 중이면 4Ch를 다시 시작한다
    jsr sound_request_filtered      ; 0:4584 call sound_request_filtered
    cla                             ; 0:4587 xor a                              이때는 되살리지 않는다
z_L_4588:
    sta g_snd_resume_req            ; 0:4588 ld (g_snd_resume_req),a            1이면 다음 snd_tick이 보관한 채널을 복원
    ldx #<$3820                     ; 0:458B ld hl,03820h
    stx zL0
    ldx #>$3820
    stx zH0
                                    ; 0:458E ld bc,09040h
    jsr z_popup_window_close        ; 0:4591 call popup_window_close            창을 닫고 배경을 되돌린다
                                    ; 0:4594 call sprites_enable                스프라이트를 다시 켠다
                                    ; 0:4597 call reload_area_tile_graphics     창이 덮어쓴 페이지 1의 타일을 다시 적재
    ldx #$05                        ; 0:459A ld b,005h                          상태 5
    stx zB0
    jmp z_set_state_from_b          ; 0:459C jp set_state_from_b

; 단계 3: 암호 화면. 뱅크 6의 password_screen을 끝날 때까지 매 틱 부른다.
; 끝나면 g_next_state로 갈 곳을 정한다. 0 = 상태 5, 그 밖 = 상태와 단계를 워드로 복사한다.
z_L_459F:
    lda #$06                        ; 0:459F ld a,006h                          뱅크 6을 A000h에
    sta g_bank_A000                 ; 0:45A1 ld (g_bank_A000),a
                                    ; 0:45A4 call set_bank_A000
    jsr z_password_screen           ; 0:45A7 call password_screen               뱅크 6 B3A8h
    lda #$03                        ; 0:45AA ld a,003h                          기본 뱅크 3으로 되돌린다
    sta g_bank_A000                 ; 0:45AC ld (g_bank_A000),a
                                    ; 0:45AF call set_bank_A000
    lda g_password_step             ; 0:45B2 ld a,(g_password_step)
    cmp #$05                        ; 0:45B5 cp 005h                            5 = 암호 화면 종료
    beq r0_45B7                     ; 0:45B7 ret nz                             암호 화면이 아직 진행 중
    rts
r0_45B7:
    lda g_next_state                ; 0:45B8 ld a,(g_next_state)                암호나 키워드가 정한 다음 상태
    sta zB0                         ; 0:45BB ld b,a
    cmp #$05                        ; 0:45BC cp 005h                            5 = 상태 암호를 받아들임
    bne r0_45BE                     ; 0:45BE call z,consume_snd_save_lock       보관 잠금을 풀고, 잠겨 있었으면 B=0
    jsr z_consume_snd_save_lock
r0_45BE:
    lda zB0                         ; 0:45C1 ld a,b                             잠금 해제 결과를 반영한 값
                                    ; 0:45C2 or a
    bne z_L_45D3                    ; 0:45C3 jr nz,L_45D3                       0이 아니면 원래 곡을 되살리지 않는다
    lda g_snd_save_lock             ; 0:45C5 ld a,(g_snd_save_lock)             시간 정지 곡이 재생 중이었나
                                    ; 0:45C8 or a
    php                             ; 0:45C9 ld a,001h                          복원 요청 값 (플래그는 그대로)
    lda #$01
    plp
    beq z_L_45D4                    ; 0:45CB jp z,L_45D4                        아니면 A=1: 보관한 곡을 복원
    lda #$4C                        ; 0:45CE ld a,04ch                          4Ch = 시간 정지 곡을 다시 시작
    jsr sound_request_filtered      ; 0:45D0 call sound_request_filtered
z_L_45D3:
    cla                             ; 0:45D3 xor a
z_L_45D4:
    sta g_snd_resume_req            ; 0:45D4 ld (g_snd_resume_req),a            다음 snd_tick이 볼 복원 요청
                                    ; 0:45D7 call sprites_enable                스프라이트를 다시 켠다
    lda g_next_state                ; 0:45DA ld a,(g_next_state)                다음 상태가 정해졌는가
                                    ; 0:45DD or a
    php                             ; 0:45DE ld b,005h                          상태 5 (플레이)
    ldx #$05
    stx zB0
    plp
    bne *+5                         ; 0:45E0 jp z,set_state_from_b              0이면 플레이로 복귀
    jmp z_set_state_from_b
    ldx g_next_state                ; 0:45E3 ld hl,(g_next_state)               L = 상태, H = 단계
    stx zL0
    ldx g_next_state+1
    stx zH0
    ldx zL0                         ; 0:45E6 ld (g_state),hl                    g_state와 g_substate를 함께 쓴다 (타이머는 그대로)
    stx g_state
    ldx zH0
    stx g_state+1
    stz zL0                         ; 0:45E9 ld hl,00000h
    stz zH0
    ldx zL0                         ; 0:45EC ld (g_next_state),hl               요청을 지운다
    stx g_next_state
    ldx zH0
    stx g_next_state+1
    rts                             ; 0:45EF ret

; ---- consume_snd_save_lock   원본 0:45F0  (원본 파일 05F0h)
; 사운드 보관 잠금(g_snd_save_lock)을 푼다. 잠겨 있었으면 B=0, 아니면 B를 그대로 둔다.
; 입력: B. 출력: B. 파괴: A, C, F, HL. 호출: state10_pause(다음 상태가 5일 때).
z_consume_snd_save_lock:
    stz zC0                         ; 0:45F0 ld c,000h
    ldx #<g_snd_save_lock           ; 0:45F2 ld hl,g_snd_save_lock
    stx zL0
    ldx #>g_snd_save_lock
    stx zH0
    lda (zHL0)                      ; 0:45F5 ld a,(hl)
    sax                             ; 0:45F6 ld (hl),c                          잠금 해제
    lda zC0
    sta (zHL0)
    sax
    ora #$00                        ; 0:45F7 or a                               이전 잠금 값을 검사
    bne r0_45F8                     ; 0:45F8 ret z                              원래 풀려 있었으면 B 유지
    rts
r0_45F8:
    stz zB0                         ; 0:45F9 ld b,000h                          잠겨 있었음을 0으로 알린다
    rts                             ; 0:45FB ret

; ---- state12_ending   원본 0:4603  (원본 파일 0603h)
; 상태 12: 엔딩. 단계 0에서 준비하고 단계 1에서 뱅크 6의 ending_update를 매 틱 부른다.
z_state12_ending:
    dec zB0                         ; 0:4603 djnz L_4621                        단계 0은 L_4621
    bne z_L_4621
    ldx #<g_tick_count              ; 0:4605 ld hl,g_tick_count                 main_tick이 0으로 만든 뒤 다시 센 VBlank 수
    stx zL0
    ldx #>g_tick_count
    stx zH0
    lda (zHL0)                      ; 0:4608 ld a,(hl)
    cmp #$01                        ; 0:4609 cp 001h                            정확히 1인지 본다
    bne r0_460B                     ; 0:460B ret z                              그 사이 VBlank가 정확히 한 번 지났으면 이번 틱은 쉰다
    rmb0 zXP
    rts
r0_460B:
    cla                             ; 0:460C ld (hl),000h                       다시 세기 시작
    sta (zHL0)
    lda #$06                        ; 0:460E ld a,006h                          뱅크 6을 A000h에
    sta g_bank_A000                 ; 0:4610 ld (g_bank_A000),a
                                    ; 0:4613 call set_bank_A000
    jsr z_ending_update             ; 0:4616 call ending_update                 뱅크 6 AD00h
    bbs0 zXP,z_i0_4619_x
    lda #$03                        ; 0:4619 ld a,003h                          기본 뱅크 3으로 되돌린다
    sta g_bank_A000                 ; 0:461B ld (g_bank_A000),a
    rmb0 zXP                        ; 0:461E jp set_bank_A000
    rts

; 단계 0: 글꼴과 공용 타일을 올리고 엔딩 변수를 지운다.
z_L_4621:
                                    ; 0:4621 call load_font_tiles               기본 글꼴
                                    ; 0:4624 call load_font_tiles_extra         추가 글꼴 (페이지 1)
                                    ; 0:4627 call load_common_tiles             공용 타일
; [이식] 엔딩 작업 영역이 두 조각으로 나뉘어 있어 따로 지운다.
;        원본 0:462A~4632: ld hl,g_ending_step / ld bc,00200h / call mem_clear_bc_plus_1
    ldx #<g_ending_step             ; 0:462A ld hl,g_ending_step
    stx zL0
    ldx #>g_ending_step
    stx zH0
    ldx #<$008F                     ; 0:462A ld bc,0008fh
    stx zC0
    stz zB0
    jsr z_mem_clear_bc_plus_1       ; 0:462A call mem_clear_bc_plus_1
    ldx #<g_ending_obj0             ; 0:462A ld hl,g_ending_obj0
    stx zL0
    ldx #>g_ending_obj0
    stx zH0
    ldx #<$00FF                     ; 0:462A ld bc,000ffh
    stx zC0
    stz zB0
    jsr z_mem_clear_bc_plus_1       ; 0:462A call mem_clear_bc_plus_1
    lda #$20                        ; 0:4633 ld a,020h                          객체 A가 스프라이트 32개를 모두 쓸 수 있게
    sta g_enemyA_sat_count          ; 0:4635 ld (g_enemyA_sat_count),a
    cla                             ; 0:4638 xor a
    sta g_enemy_shot_sat_count      ; 0:4639 ld (g_enemy_shot_sat_count),a      적 탄에는 배정하지 않는다
    sta g_scroll_delta              ; 0:463C ld (g_scroll_delta),a              스크롤 정지
    lda #$46                        ; 0:463F ld a,046h                          46h = 엔딩 곡 (요청하는 곳은 여기뿐)
    jsr sound_request_filtered      ; 0:4641 call sound_request_filtered
    jmp z_next_substate             ; 0:4644 jp next_substate

; z_i0_4619_x = 원본 0:4619 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_i0_4619_x:
    lda #$03                        ; 0:4619 ld a,003h                          기본 뱅크 3으로 되돌린다
    sta g_bank_A000                 ; 0:461B ld (g_bank_A000),a
    smb0 zXP                        ; 0:461E jp set_bank_A000
    rts

; ---- state13_key_F2   원본 0:4647  (원본 파일 0647h)
; 상태 13: F2 무기 구입 창. 뱅크 9의 powerup_menu_update를 부른다. B = 단계를 그대로 넘긴다.
z_state13_key_F2:
    lda #$09                        ; 0:4647 ld a,009h
    sta g_bank_A000                 ; 0:4649 ld (g_bank_A000),a                 A000h 창에 쓸 뱅크 9
                                    ; 0:464C call map_banks_1_2_C10C            뱅크 1, 2, 9를 매핑 (BC 보존)
    jsr z_powerup_menu_update       ; 0:464F call powerup_menu_update           뱅크 9 BD38h
    lda #$03                        ; 0:4652 ld a,003h                          뱅크 1, 2, 3으로 되돌린다
    sta g_bank_A000                 ; 0:4654 ld (g_bank_A000),a
    rts                             ; 0:4657 jp map_banks_1_2_C10C              뱅크를 되돌리고 복귀

; ---- state17_key_F3   원본 0:465A  (원본 파일 065Ah)
; 상태 17: F3 아이템 정보 화면. 뱅크 6의 item_info_screen_update를 부른다. B = 단계를 그대로 넘긴다.
z_state17_key_F3:
    lda #$06                        ; 0:465A ld a,006h
    sta g_bank_A000                 ; 0:465C ld (g_bank_A000),a                 A000h 창에 쓸 뱅크 6
                                    ; 0:465F call map_banks_1_2_C10C
    jsr z_item_info_screen_update   ; 0:4662 call item_info_screen_update       뱅크 6 BA4Bh
    lda #$03                        ; 0:4665 ld a,003h                          뱅크 1, 2, 3으로 되돌린다
    sta g_bank_A000                 ; 0:4667 ld (g_bank_A000),a
    rts                             ; 0:466A jp map_banks_1_2_C10C              뱅크를 되돌리고 복귀

; ---- state18_message   원본 0:466D  (원본 파일 066Dh)
; 상태 18: 조각상의 메시지 창. 뱅크 6의 message_screen_update를 부른다. B = 단계를 그대로 넘긴다.
z_state18_message:
    lda #$06                        ; 0:466D ld a,006h
    sta g_bank_A000                 ; 0:466F ld (g_bank_A000),a                 A000h 창에 쓸 뱅크 6
                                    ; 0:4672 call map_banks_1_2_C10C
    jsr z_message_screen_update     ; 0:4675 call message_screen_update         뱅크 6 BB69h
    lda #$03                        ; 0:4678 ld a,003h                          뱅크 1, 2, 3으로 되돌린다
    sta g_bank_A000                 ; 0:467A ld (g_bank_A000),a
    rts                             ; 0:467D jp map_banks_1_2_C10C              뱅크를 되돌리고 복귀

; ---- state_post   원본 0:4680  (원본 파일 0680h)
; 상태 0~2이거나 데모 중일 때 상태 처리기 뒤에 이어 실행된다(main_tick이 주소를 스택에 넣어 둠).
; RETURN = 소리 끄기. 타이틀에서 버튼 = 게임 시작. 그 밖의 상태에서 아무 입력 = 타이틀로.
z_state_post:
    lda #$07                        ; 0:4680 ld a,007h                          키보드 행 7
    jsr q_SNSMAT                    ; 0:4682 call SNSMAT
    bit #$80                        ; 0:4685 bit 7,a                            bit7 = RETURN (0 = 눌림)
    bne r0_4687                     ; 0:4687 call z,mute_attract_sound          RETURN을 누르고 있으면 소리를 끈다
    jsr z_mute_attract_sound
r0_4687:
    jsr q_read_joy_and_keys         ; 0:468A call read_joy_and_keys             데모 입력과 별개로 실제 키를 읽는다
    ldx #<g_attract_input_held      ; 0:468D ld hl,g_attract_input_held         전용 눌림 상태 (C150h = 새로 눌림)
    stx zL0
    ldx #>g_attract_input_held
    stx zH0
    jsr z_update_edge_held          ; 0:4690 call update_edge_held              A = 새로 눌린 입력
    ora #$00                        ; 0:4693 or a
    bne r0_4694                     ; 0:4694 ret z                              새 입력이 없으면 끝
    rts
r0_4694:
    ldx #<g_state_timer             ; 0:4695 ld hl,g_state_timer
    stx zL0
    ldx #>g_state_timer
    stx zH0
    sax                             ; 0:4698 ld (hl),00ah                       타이틀 대기 타이머를 다시 10으로
    lda #$0A
    sta (zHL0)
    sax
    ldx #<g_state                   ; 0:469A ld hl,g_state
    stx zL0
    ldx #>g_state
    stx zH0
    sax                             ; 0:469D ld b,(hl)
    lda (zHL0)
    sta zB0
    sax
    dec zB0                         ; 0:469E djnz L_46B9                        통과 = 상태 1(타이틀)
    bne z_L_46B9
    and #$30                        ; 0:46A0 and 030h                           bit4, 5 = 버튼 A, B
    bne r0_46A2                     ; 0:46A2 ret z                              방향키만 눌렀으면 시작하지 않는다
    rts
r0_46A2:
    lda #$40                        ; 0:46A3 ld a,040h                          bit6 = 게임 중, bit0(데모) = 0
    sta g_flags                     ; 0:46A5 ld (g_flags),a                     게임 시작 표시
    ldx zH0                         ; 0:46A8 push hl
    phx
    ldx zL0
    phx
    jsr z_palette_apply_title       ; 0:46A9 call palette_apply_title           페이드 도중이어도 타이틀 팔레트를 바로 적용
    plx                             ; 0:46AC pop hl
    stx zL0
    plx
    stx zH0
    lda #$03                        ; 0:46B3 ld (hl),003h                       상태 3: 플레이 시작
    sta (zHL0)
    inc zL0                         ; 0:46B5 inc hl
    bne m0_46B5
    inc zH0
m0_46B5:
    cla                             ; 0:46B6 ld (hl),000h                       단계 0
    sta (zHL0)
    rts                             ; 0:46B8 ret

; 타이틀이 아닌 상태(부팅 로고, 데모)에서 입력이 있었다: 데모를 끝내고 타이틀을 바로 보여 준다.
z_L_46B9:
    ldx zH0                         ; 0:46B9 push hl
    phx
    ldx zL0
    phx
    ldx #<g_flags                   ; 0:46BA ld hl,g_flags
    stx zL0
    ldx #>g_flags
    stx zH0
    lda (zHL0)                      ; 0:46BD bit 0,(hl)                         데모 중이었나
    and #$01
    beq z_L_46C6                    ; 0:46BF jr z,L_46C6                        데모가 아니면 페이드 없이
    lda #$74                        ; 0:46C1 ld a,074h                          74h = 빈 곡. 데모 곡을 서서히 줄여 끝낸다
    sta g_snd_fade_next_id          ; 0:46C3 ld (g_snd_fade_next_id),a
z_L_46C6:
    lda (zHL0)                      ; 0:46C6 res 0,(hl)                         데모 표시 해제
    and #$FE
    sta (zHL0)
    plx                             ; 0:46C8 pop hl
    stx zL0
    plx
    stx zH0
    lda #$01                        ; 0:46C9 ld (hl),001h                       상태 1
    sta (zHL0)
    inc zL0                         ; 0:46CB inc hl
    bne m0_46CB
    inc zH0
m0_46CB:
    lda #$01                        ; 0:46CC ld (hl),001h                       단계 1: 밝아지는 과정을 건너뛴다
    sta (zHL0)
    ldx #<g_flags                   ; 0:46CE ld hl,g_flags
    stx zL0
    ldx #>g_flags
    stx zH0
    lda (zHL0)                      ; 0:46D1 bit 0,(hl)                         바로 위 46C6h에서 껐으므로 항상 0
    and #$01
    php                             ; 0:46D3 ld a,074h
    lda #$74
    plp
    beq r0_46D5                     ; 0:46D5 call nz,sound_request_filtered     따라서 이 호출은 실행되지 않는다
    jsr sound_request_filtered
r0_46D5:
    bra z_L_5A3B                    ; 0:46D8 jp L_5A3B                          화면을 끄고 타이틀을 다시 그린다

; 타이틀 화면을 페이드 없이 바로 다시 그린다.
; 호출: state_post(시작 화면이나 데모 중 입력이 있을 때).
z_L_5A3B:
    jsr q_screen_disable            ; 0:5A3B call screen_disable                다시 그리는 동안 화면을 끈다
    jsr z_title_screen_blank_setup  ; 0:5A3E call title_screen_blank_setup      화면을 지우고 타이틀을 한 번 그린다
    jsr z_title_screen_build        ; 0:5A41 call title_screen_build            다시 그리고 글자를 얹는다
                                    ; 0:5A44 call vdp_wait_command_end          VDP 명령이 끝나기를 기다린다
    jsr z_palette_apply_title       ; 0:5A47 call palette_apply_title           완성된 팔레트를 바로 적용
    jmp q_screen_enable             ; 0:5A4A jp screen_enable                   다 그린 뒤 화면을 켠다

; ---- mute_attract_sound   원본 0:46DB  (원본 파일 06DBh)
; 타이틀·데모의 소리를 끈다. state_post에서 RETURN이 눌려 있을 때 부른다.
; 이후 sound_request_filtered의 요청도 버려진다. 이 표시를 0으로 되돌리는 코드는 부팅 때의 RAM 지우기뿐이다.
; 타이틀 곡(61h)이 재생 중이면 표시만 켜고 곡은 끊지 않는다.
z_mute_attract_sound:
    lda #$01                        ; 0:46DB ld a,001h
    sta g_snd_filter_flags          ; 0:46DD ld (g_snd_filter_flags),a          bit0 = 1: 걸러지는 요청을 버린다
    lda g_snd_ch0_id                ; 0:46E0 ld a,(g_snd_ch0_id)
    cmp #$61                        ; 0:46E3 cp 061h                            61h = 타이틀 곡
    bne r0_46E5                     ; 0:46E5 ret z                              타이틀 곡은 그대로 둔다
    rts
r0_46E5:
    cla                             ; 0:46E6 xor a
    sta g_snd_ch0_id                ; 0:46E7 ld (g_snd_ch0_id),a                채널 0~2의 사운드 번호를 0으로 = 재생 중지
    sta g_snd_ch1_id                ; 0:46EA ld (g_snd_ch1_id),a
    sta g_snd_ch2_id                ; 0:46ED ld (g_snd_ch2_id),a
    sta g_snd_saved0_id             ; 0:46F0 ld (g_snd_saved0_id),a             보관해 둔 채널의 번호도 0으로
    sta g_snd_saved1_id             ; 0:46F3 ld (g_snd_saved1_id),a
    sta g_snd_saved2_id             ; 0:46F6 ld (g_snd_saved2_id),a
    rts                             ; 0:46F9 ret

; ---- draw_continue_prompt   원본 0:471B  (원본 파일 071Bh)
; 게임 오버 화면에 "F5 > CONTINUE"를 그린다. 호출: state07_game_over.
z_draw_continue_prompt:
    ldx #<(d_txt_continue_prompt)   ; 0:471B ld hl,txt_continue_prompt
    stx zL0
    ldx #>(d_txt_continue_prompt)
    stx zH0
    jmp z_draw_text_list_scrolled   ; 0:471E jp draw_text_list_scrolled

; ---- init_new_game_vars   원본 0:47B6  (원본 파일 07B6h)
; 새 게임의 변수를 초기화한다: C155h~F000h를 지우고 잔기, 무기, 지역의 첫 값을 넣는다.
; 파괴: A, F, BC, DE, HL. 호출: state03_play_start와 뱅크 1 demo_start. 아래 init_restart_point로 이어진다.
; 다른 판본(antxiko/Hinotori-disassembly의 대상 ROM)은 여기서 C0F2h도 지우지만 이 ROM은 지우지 않는다.
; [이식] 새 게임의 RAM 지우기. 배치가 달라 커널 루틴이 대신 지운다.
;        원본 0:47B6~47C2: ld hl,g_newgame_clear_start / ld bc,02eabh / ld d,h / ld e,l / inc e / ld (hl),000h … 모두 7개
z_init_new_game_vars:
    jsr q_ram_clear                 ; 0:47B6 call ram_clear
    ldx #<(d_tbl_new_game_rest)     ; 0:47C3 ld hl,tbl_new_game_rest            잔기 03h, C161h = 00h, C162h = 01h
    stx zL0
    ldx #>(d_tbl_new_game_rest)
    stx zH0
    ldx #<g_rest_bcd                ; 0:47C6 ld de,g_rest_bcd
    stx zE0
    ldx #>g_rest_bcd
    stx zD0
    ldx #<$0003                     ; 0:47C9 ld bc,00003h
    stx zC0
    stz zB0
    jsr n_ldir0                     ; 0:47CC ldir                               3바이트 복사
    cla                             ; 0:47CE xor a
    sta g_weapon                    ; 0:47CF ld (g_weapon),a                    기본 무기
    sta g_powerup_currency          ; 0:47D2 ld (g_powerup_currency),a          구입용 자원 0
    lda #$07                        ; 0:47D5 ld a,007h
    sta g_unused_c843               ; 0:47D7 ld (g_unused_c843),a               쓰기만 하고 읽는 코드가 없음
    lda #$10                        ; 0:47DA ld a,010h                          탄의 수명 16
    sta g_shot_lifetime             ; 0:47DC ld (g_shot_lifetime),a
    ldx #<$FFB4                     ; 0:47DF ld hl,0ffb4h                       두 바이트를 함께 쓴다: 지연 1 = B4h, 지연 2 = FFh
    stx zL0
    ldx #>$FFB4
    stx zH0
    ldx zL0                         ; 0:47E2 ld (g_autospawn_delay),hl
    stx g_autospawn_delay
    ldx zH0
    stx g_autospawn_delay+1
    lda #$01                        ; 0:47E5 ld a,001h                          동시에 쏠 수 있는 탄 1발
    sta g_shot_max                  ; 0:47E7 ld (g_shot_max),a
    sta g_area                      ; 0:47EA ld (g_area),a                      지역 1에서 시작 (스테이지 1)
    sta g_restart_area              ; 0:47ED ld (g_restart_area),a              재시작 지역도 1

; ---- init_restart_point   원본 0:47F0  (원본 파일 07F0h)
; 현재 지역의 스테이지 정보를 저장하고, 재시작 위치와 안전 위치를 지역의 시작점으로 맞춘다.
; 입력: A = 지역 번호. 파괴: A, F, DE, HL. 메뉴에서 스테이지를 고른 경우 5FFAh에서도 부른다.
    jsr z_area_info_lookup          ; 0:47F0 call area_info_lookup              D = 스테이지, E = 그룹, A = 열
    jsr z_area_info_store           ; 0:47F3 call area_info_store               g_stage, g_area_group, g_column에 저장
    lda #$80                        ; 0:47F6 ld a,080h                          X와 Y를 모두 80h로
    sta g_restart_x                 ; 0:47F8 ld (g_restart_x),a
    sta g_restart_y                 ; 0:47FB ld (g_restart_y),a
    sta g_safe_x                    ; 0:47FE ld (g_safe_x),a                    안전 위치도 같은 좌표
    sta g_safe_y                    ; 0:4801 ld (g_safe_y),a
    cla                             ; 0:4804 xor a
    sta g_safe_fine                 ; 0:4805 ld (g_safe_fine),a                 스크롤 미세값 0
    ldx #<$001F                     ; 0:4808 ld hl,0001fh                       시작 스크롤 위치 (타일 행 31)
    stx zL0
    stz zH0
    ldx zL0                         ; 0:480B ld (g_restart_pos),hl
    stx g_restart_pos
    ldx zH0
    stx g_restart_pos+1
    ldx zL0                         ; 0:480E ld (g_safe_pos),hl
    stx g_safe_pos
    ldx zH0
    stx g_safe_pos+1
    rts                             ; 0:4811 ret

; ---- add_score   원본 0:4815  (원본 파일 0815h)
; 점수에 HL을 더한다(이진, 100점 단위). 누적 1000(= 100,000점)마다 잔기를 1 늘린다.
; 입력: HL = 더할 값. 파괴: A, F, DE, HL. 뱅크 1, 2, 3에서 부른다.
; 한 번 부를 때 잔기는 최대 1개 늘고, 남은 누적은 다음 호출로 넘어간다.
z_add_score:
    ldx zH0                         ; 0:4815 push hl                            더할 값은 뒤에서 다시 쓴다
    phx
    ldx zL0
    phx
    ldx g_extend_counter            ; 0:4816 ld de,(g_extend_counter)
    stx zE0
    ldx g_extend_counter+1
    stx zD0
    clc                             ; 0:481A add hl,de
    sax
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    sax
    ldx zL0                         ; 0:481B ld (g_extend_counter),hl           추가 잔기용 누적
    stx g_extend_counter
    ldx zH0
    stx g_extend_counter+1
    ldx #<$03E8                     ; 0:481E ld de,003e8h                       1000 (표시로는 100,000점)
    stx zE0
    ldx #>$03E8
    stx zD0
                                    ; 0:4821 or a
    sec                             ; 0:4822 sbc hl,de                          누적 - 1000
    sax
    lda zL0
    sbc zE0
    sta zL0
    lda zH0
    sbc zD0
    sta zH0
    sax
    bcc z_L_483B                    ; 0:4824 jr c,L_483B                        1000 미만이면 잔기 처리 생략
    ldx zL0                         ; 0:4826 ld (g_extend_counter),hl           1000을 뺀 나머지를 저장
    stx g_extend_counter
    ldx zH0
    stx g_extend_counter+1
    lda g_rest_bcd                  ; 0:4829 ld a,(g_rest_bcd)
    sed                             ; 0:482C add a,001h                         BCD 1 증가
    clc
    adc #$01
    cld
                                    ; 0:482E daa                                십진 보정. Z = 99에서 넘침
    bne z_L_4833                    ; 0:482F jr nz,L_4833
    lda #$99                        ; 0:4831 ld a,099h                          99에서 넘치면 99로 고정
z_L_4833:
    sta g_rest_bcd                  ; 0:4833 ld (g_rest_bcd),a
    lda #$36                        ; 0:4836 ld a,036h                          36h = 잔기 증가 효과음 (99여도 난다)
    jsr sound_request_filtered      ; 0:4838 call sound_request_filtered
z_L_483B:
    plx                             ; 0:483B pop hl                             HL = 더할 값
    stx zL0
    plx
    stx zH0
                                    ; 0:483C or a                               carry를 지운다 (adc를 쓰기 위해)
    ldx g_score                     ; 0:483D ld de,(g_score)
    stx zE0
    ldx g_score+1
    stx zD0
    clc                             ; 0:4841 adc hl,de                          점수 하위 16비트에 더한다
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    ldx zL0                         ; 0:4843 ld (g_score),hl
    stx g_score
    ldx zH0
    stx g_score+1
    bcs r0_4846                     ; 0:4846 ret nc                             넘치지 않으면 끝
    rts
r0_4846:
    lda g_score_hi                  ; 0:4847 ld a,(g_score_hi)
    inc a                           ; 0:484A inc a                              상위 바이트로 자리올림
    sta g_score_hi                  ; 0:484B ld (g_score_hi),a
    rts                             ; 0:484E ret

; ---- draw_bcd_digits   원본 0:4850  (원본 파일 0850h)
; BCD 수를 B바이트(자리 수 = B x 2) 그린다. 앞자리의 0도 그린다.
; 입력: HL = 최상위 바이트(주소를 줄여 가며 읽음), B = 바이트 수, D = x, E = y.
; 출력: D는 다음 글자 위치. 뱅크 1, 6, 9에서도 부른다.
z_draw_bcd_digits:
    lda (zHL0)                      ; 0:4850 ld a,(hl)
    ror a                           ; 0:4851 rra                                상위 4비트를 아래로 내린다
    ror a                           ; 0:4852 rra                                네 번 돌려 상위 4비트를 옮긴다
    ror a                           ; 0:4853 rra
    ror a                           ; 0:4854 rra
    jsr z_draw_digit_advance        ; 0:4855 call draw_digit_advance            앞자리
    lda (zHL0)                      ; 0:4858 ld a,(hl)                          뒷자리 (상위 4비트는 호출한 쪽에서 버림)
    jsr z_draw_digit_advance        ; 0:4859 call draw_digit_advance
    ldx zL0                         ; 0:485C dec hl                             한 단계 낮은 자리의 바이트
    bne m0_485C
    dec zH0
m0_485C:
    dec zL0
    dec zB0                         ; 0:485D djnz draw_bcd_digits               남은 바이트 반복
    bne z_draw_bcd_digits
    rts                             ; 0:485F ret

; ---- draw_digit_advance   원본 0:4860  (원본 파일 0860h)
; 숫자 한 자리를 그리고 x를 8 늘린다. 입력: A의 하위 4비트, D = x, E = y. 출력: D += 8.
z_draw_digit_advance:
    and #$0F                        ; 0:4860 and 00fh                           하위 4비트만 쓴다
    clc                             ; 0:4862 add a,030h                         "0"의 문자 코드 30h
    adc #$30
    jsr z_draw_char_scrolled        ; 0:4864 call draw_char_scrolled            세로 스크롤을 더한 위치에 그린다
    lda zD0                         ; 0:4867 ld a,d
    clc                             ; 0:4868 add a,008h                         글자 폭 8픽셀
    adc #$08
    sta zD0                         ; 0:486A ld d,a
    rts                             ; 0:486B ret

; ---- read_word_table_de   원본 0:486C  (원본 파일 086Ch)
; DE가 가리키는 워드 표에서 A번째 항목을 읽는다.
; 입력: DE = 표, A = 색인(0~255). 출력: DE = 항목. 파괴: HL, F. 뱅크 1, 2, 3, 6에서 부른다.
z_read_word_table_de:
    sta zL0                         ; 0:486C ld l,a
    stz zH0                         ; 0:486D ld h,000h                          HL = 색인
    asl zL0                         ; 0:486F add hl,hl                          16비트로 2배 하므로 색인 80h 이상도 안전
    rol zH0
    clc                             ; 0:4870 add hl,de                          표의 항목 주소
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    lda (zHL0)                      ; 0:4871 ld e,(hl)                          하위 바이트부터 읽는다
    sta zE0
    inc zL0                         ; 0:4872 inc hl
    bne m0_4872
    inc zH0
m0_4872:
    lda (zHL0)                      ; 0:4873 ld d,(hl)
    sta zD0
    rts                             ; 0:4874 ret

; z_read_word_table_de_x = 원본 0:486C (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_read_word_table_de_x:
    sta zL1                         ; 0:486C ld l,a
    stz zH1                         ; 0:486D ld h,000h                          HL = 색인
    asl zL1                         ; 0:486F add hl,hl                          16비트로 2배 하므로 색인 80h 이상도 안전
    rol zH1
    clc                             ; 0:4870 add hl,de                          표의 항목 주소
    lda zL1
    adc zE1
    sta zL1
    lda zH1
    adc zD1
    sta zH1
    lda (zHL1)                      ; 0:4871 ld e,(hl)                          하위 바이트부터 읽는다
    sta zE1
    inc zL1                         ; 0:4872 inc hl
    bne m0_4872_2
    inc zH1
m0_4872_2:
    lda (zHL1)                      ; 0:4873 ld d,(hl)
    sta zD1
    rts                             ; 0:4874 ret

; ---- read_word_table_hl   원본 0:4875  (원본 파일 0875h)
; HL이 가리키는 워드 표에서 A번째 항목을 읽는다. 아래로 이어진다.
; 입력: HL = 표, A = 색인. 출력: HL = 항목. 8비트로 2배 하므로 색인은 7Fh까지만 맞다.
z_read_word_table_hl:
    asl a                           ; 0:4875 add a,a                            항목 하나가 2바이트

; ---- read_word_at_hl_plus_a   원본 0:4876  (원본 파일 0876h)
; HL + A에 있는 워드를 읽는다. 입력: HL, A = 바이트 거리. 출력: HL = 워드, A = 하위 바이트.
z_read_word_at_hl_plus_a:
    jsr z_add_hl_a                  ; 0:4876 call add_hl_a
    lda (zHL0)                      ; 0:4879 ld a,(hl)                          하위 바이트
    inc zL0                         ; 0:487A inc hl
    bne m0_487A
    inc zH0
m0_487A:
    sax                             ; 0:487B ld h,(hl)                          상위 바이트
    lda (zHL0)
    sta zH0
    sax
    sta zL0                         ; 0:487C ld l,a
    rts                             ; 0:487D ret

; z_read_word_table_hl_x = 원본 0:4875 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_read_word_table_hl_x:
    asl a                           ; 0:4875 add a,a                            항목 하나가 2바이트
    jsr z_add_hl_a_x                ; 0:4876 call add_hl_a
    lda (zHL1)                      ; 0:4879 ld a,(hl)                          하위 바이트
    inc zL1                         ; 0:487A inc hl
    bne m0_487A_2
    inc zH1
m0_487A_2:
    sax                             ; 0:487B ld h,(hl)                          상위 바이트
    lda (zHL1)
    sta zH1
    sax
    sta zL1                         ; 0:487C ld l,a
    rts                             ; 0:487D ret

; ---- bin16_to_bcd   원본 0:4893  (원본 파일 0893h)
; 16비트 이진수 HL을 BCD로 바꾼다. B=0으로 하고 아래 24비트 변환으로 이어진다.
; 뱅크 1, 6, 9에서 부른다.
z_bin16_to_bcd:
    stz zB0                         ; 0:4893 ld b,000h                          상위 8비트를 0으로

; ---- bin24_to_bcd   원본 0:4895  (원본 파일 0895h)
; 24비트 이진수 B:HL을 BCD 6자리 C:D:E로 바꾼다. 999,999를 넘는 자리는 버려진다.
; 입력: B:HL. 출력: C:D:E(C가 최상위). 파괴: A, F, B, HL, 보조 레지스터 B'.
; 이진수를 위에서부터 한 비트씩 밀어내며 BCD 쪽을 2배 하고 그 비트를 더한다.
z_bin24_to_bcd:
                                    ; 0:4895 exx                                보조 레지스터로 바꿔 반복 횟수를 둔다
    ldx #$18                        ; 0:4896 ld b,018h                          24비트를 처리 (B' = 반복 횟수)
    stx zB1
                                    ; 0:4898 exx
    stz zE0                         ; 0:4899 ld de,00000h                       결과를 0으로
    stz zD0
    ldx zD0                         ; 0:489C ld c,d
    stx zC0
z_L_489D:
    asl zL0                         ; 0:489D add hl,hl                          이진수를 왼쪽으로 1비트
    rol zH0
    lda zB0                         ; 0:489E ld a,b
    rol a                           ; 0:489F adc a,a                            밀려난 최상위 비트가 carry에 남는다
    sta zB0                         ; 0:48A0 ld b,a
    lda zE0                         ; 0:48A1 ld a,e
    sta zR                          ; 0:48A2 adc a,a                            BCD 값 x 2 + carry
    sed
    adc zR
    cld
                                    ; 0:48A3 daa                                십진 보정. 자리올림은 다음 두 자리로
    sta zE0                         ; 0:48A4 ld e,a
    lda zD0                         ; 0:48A5 ld a,d
    sta zR                          ; 0:48A6 adc a,a                            가운데 두 자리
    sed
    adc zR
    cld
                                    ; 0:48A7 daa
    sta zD0                         ; 0:48A8 ld d,a
    lda zC0                         ; 0:48A9 ld a,c
    sta zR                          ; 0:48AA adc a,a                            최상위 두 자리
    sed
    adc zR
    cld
                                    ; 0:48AB daa
    sta zC0                         ; 0:48AC ld c,a
                                    ; 0:48AD exx
    dec zB1                         ; 0:48AE dec b                              남은 비트 수
                                    ; 0:48AF exx
    bne z_L_489D                    ; 0:48B0 jr nz,L_489D                       exx는 플래그를 바꾸지 않으므로 dec b의 결과
    rts                             ; 0:48B2 ret

; ---- add_tile_offset_from_xy   원본 0:48B3  (원본 파일 08B3h)
; 32칸 폭의 타일 버퍼 HL에 픽셀 좌표의 타일 위치를 더한다: HL += (y/8)*32 + x/8.
; 입력: HL = 버퍼, D = x, E = y. 출력: HL. 파괴: A, F, DE. 호출: copy_tile_rect_to_buffer_ea00.
z_add_tile_offset_from_xy:
    ldx zH0                         ; 0:48B3 push hl
    phx
    ldx zL0
    phx
    lda zE0                         ; 0:48B4 ld a,e                             스크롤을 더하지 않은 y
    jsr z_ring_addr_from_xy         ; 0:48B5 call ring_addr_from_xy             x는 D로 그대로 넘긴다
; [이식] 링 버퍼의 새 자리($3000)에서 기준 주소를 없애는 상수.
;        원본 0:48B8~48BA: ld de,02000h
    ldx #<$D000                     ; 0:48B8 ld de,0d000h
    stx zE0
    ldx #>$D000
    stx zD0
    clc                             ; 0:48BB add hl,de
    sax
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    sax
    plx                             ; 0:48BC pop de                             원래의 버퍼 주소
    stx zE0
    plx
    stx zD0
    clc                             ; 0:48BD add hl,de
    sax
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    sax
    rts                             ; 0:48BE ret

; ---- screen_to_ring_addr   원본 0:48BF  (원본 파일 08BFh)
; 화면 좌표의 타일이 든 지도 링 버퍼 주소를 구한다. 세로 스크롤을 더하고 아래로 이어진다.
; 입력: D = x, E = 화면 y. 출력: HL = 링 주소. 파괴: A, F, DE. 뱅크 1, 2에서도 부른다.
z_screen_to_ring_addr:
    lda g_vscroll_px                ; 0:48BF ld a,(g_vscroll_px)                현재 세로 스크롤
    clc                             ; 0:48C2 add a,e                            화면 y → 스크롤된 그림의 y (256에서 순환)
    adc zE0

; ---- ring_addr_from_xy   원본 0:48C3  (원본 파일 08C3h)
; 픽셀 좌표를 링 버퍼 주소로 바꾼다: HL = g_map_ring + (A/8)*32 + D/8.
; 입력: A = y, D = x. 출력: HL. 파괴: A, F, DE.
z_ring_addr_from_xy:
    lsr a                           ; 0:48C3 rrca                               y / 8 = 타일 행 0~31
    lsr a                           ; 0:48C4 rrca
    lsr a                           ; 0:48C5 rrca
    and #$1F                        ; 0:48C6 and 01fh                           회전으로 들어온 비트를 지운다
    sta zH0                         ; 0:48C8 ld h,a                             H = 행, A = x로 두고 H:A를 3비트 오른쪽으로 민다
    lda zD0                         ; 0:48C9 ld a,d
    lsr zH0                         ; 0:48CA srl h
    ror a                           ; 0:48CC rra                                H에서 나온 비트가 A의 위로 들어간다
    lsr zH0                         ; 0:48CD srl h
    ror a                           ; 0:48CF rra
    lsr zH0                         ; 0:48D0 srl h
    ror a                           ; 0:48D2 rra
    sta zL0                         ; 0:48D3 ld l,a                             L = (행 x 32 + x / 8)의 하위 바이트
    ldx #<g_map_ring                ; 0:48D4 ld de,g_map_ring                   링 버퍼의 시작 E000h
    stx zE0
    ldx #>g_map_ring
    stx zD0
    clc                             ; 0:48D7 add hl,de
    sax
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    sax
    rts                             ; 0:48D8 ret

; z_screen_to_ring_addr_x = 원본 0:48BF (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_screen_to_ring_addr_x:
    lda g_vscroll_px                ; 0:48BF ld a,(g_vscroll_px)                현재 세로 스크롤
    clc                             ; 0:48C2 add a,e                            화면 y → 스크롤된 그림의 y (256에서 순환)
    adc zE1
    lsr a                           ; 0:48C3 rrca                               y / 8 = 타일 행 0~31
    lsr a                           ; 0:48C4 rrca
    lsr a                           ; 0:48C5 rrca
    and #$1F                        ; 0:48C6 and 01fh                           회전으로 들어온 비트를 지운다
    sta zH1                         ; 0:48C8 ld h,a                             H = 행, A = x로 두고 H:A를 3비트 오른쪽으로 민다
    lda zD1                         ; 0:48C9 ld a,d
    lsr zH1                         ; 0:48CA srl h
    ror a                           ; 0:48CC rra                                H에서 나온 비트가 A의 위로 들어간다
    lsr zH1                         ; 0:48CD srl h
    ror a                           ; 0:48CF rra
    lsr zH1                         ; 0:48D0 srl h
    ror a                           ; 0:48D2 rra
    sta zL1                         ; 0:48D3 ld l,a                             L = (행 x 32 + x / 8)의 하위 바이트
    ldx #<g_map_ring                ; 0:48D4 ld de,g_map_ring                   링 버퍼의 시작 E000h
    stx zE1
    ldx #>g_map_ring
    stx zD1
    clc                             ; 0:48D7 add hl,de
    sax
    lda zL1
    adc zE1
    sta zL1
    lda zH1
    adc zD1
    sta zH1
    sax
    rts                             ; 0:48D8 ret

; ---- cp_hl_bc   원본 0:491B  (원본 파일 091Bh)
; HL과 BC를 부호 없는 16비트로 비교한다. 플래그는 cp HL,BC와 같다(carry = HL < BC, zero = 같음).
; 파괴: A. 호출: 뱅크 2 hl_mod_bc
z_cp_hl_bc:
    lda zH0                         ; 0:491B ld a,h
    cmp zB0                         ; 0:491C cp b                               상위 바이트부터 비교
    beq r0_491D                     ; 0:491D ret nz                             상위가 다르면 그 결과로 끝
    bcs n0_491Da
    sec
    bra n0_491Db
n0_491Da: clc
n0_491Db:
    rts
r0_491D:
    lda zL0                         ; 0:491E ld a,l
    cmp zC0                         ; 0:491F cp c                               상위가 같으면 하위 바이트로 결정
    bcs n0_4920a                    ; 0:4920 ret
    sec
    bra n0_4920b
n0_4920a: clc
n0_4920b:
    rts

; ---- draw_tile_transparent_scrolled   원본 0:4937  (원본 파일 0937h)
; 타일 A를 색 0은 투명하게 두고 화면에 겹쳐 그린다(스크롤 반영).
; 입력: A = 타일 번호, D = 화면 X, E = 화면 Y. BC, HL 보존, E는 스크롤을 더한 값이 된다.
; 호출: draw_tile_rect_scrolled
z_draw_tile_transparent_scrolled:
    sta zA2                         ; 0:4937 ex af,af'                          타일 번호를 AF'에 보관
    lda g_vscroll_px                ; 0:4938 ld a,(g_vscroll_px)                화면 Y + 세로 스크롤 = VRAM의 Y (256에서 감김)
    clc                             ; 0:493B add a,e
    adc zE0
    sta zE0                         ; 0:493C ld e,a
    ldx zA2                         ; 0:493D ex af,af'                          A = 타일 번호 복구
    sta zA2
    txa
    bra z_L_5037                    ; 0:493E jp L_5037                          페이지 1 → 0, TIMP 논리 복사(LMMM)

; 타일 하나를 색 0을 투명하게 하여 페이지 1에서 페이지 0으로 복사한다.
; 입력: A = 타일 번호, D = x, E = VRAM y. 보존: BC, DE, HL
; draw_tile_transparent_scrolled가 점프해 온다.
z_L_5037:
    ldx zB0                         ; 0:5037 push bc
    phx
    ldx zC0
    phx
    ldx zH0                         ; 0:5038 push hl
    phx
    ldx zL0
    phx
    ldx zD0                         ; 0:5039 push de
    phx
    ldx zE0
    phx
    jsr z_tile_index_to_sheet_xy    ; 0:503A call tile_index_to_sheet_xy        H = 시트 x, L = 시트 y
    ldx #<$0808                     ; 0:503D ld bc,00808h                       크기 8x8
    stx zC0
    ldx #>$0808
    stx zB0
    lda #$48                        ; 0:5040 ld a,048h                          페이지 1 -> 0, 논리 연산 TIMP (색 0은 투명)
    jsr q_vdp_copy_logical_wrap_dy  ; 0:5042 call vdp_copy_logical_wrap_dy      아래쪽 경계를 넘으면 둘로 나눠 복사
    plx                             ; 0:5045 pop de
    plx
    plx                             ; 0:5046 pop hl
    stx zL0
    plx
    stx zH0
    plx                             ; 0:5047 pop bc
    stx zC0
    plx
    stx zB0
    rts                             ; 0:5048 ret

; ---- popup_window_open   원본 0:4941  (원본 파일 0941h)
; 화면 위에 창을 연다. 창이 덮을 화면을 페이지 1의 (10h,0)에 저장하고 그 자리를 한 색으로 채운다.
; 입력: H = X, L = 화면 Y, B = 폭, C = 높이, A = 색 바이트(두 픽셀). 아래로 이어진다.
; 호출: 일시정지(44CDh), 뱅크 6 암호 화면, 뱅크 9 무기 구입 창. 모두 색 CCh(색 12)로 부른다.
z_popup_window_open:
    stz zE0                         ; 0:4941 ld de,01000h                       저장할 곳: 페이지 1의 X=10h, Y=0

; ---- popup_window_open_at_de   원본 0:4944  (원본 파일 0944h)
; popup_window_open과 같지만 저장할 곳을 호출자가 정한다.
; 입력: DE = 페이지 1의 저장 위치(D = X, E = Y), 나머지는 위와 같다.
; g_scroll_freeze(C204h)의 bit1을 켠다. 닫을 때 지우는 것은 다른 바이트 g_scroll_freeze_req(C581h)의 bit1이다.
; C204h는 플레이가 재개되면 play_update가 매 틱 지우고 C581h에서 다시 받는다.
; 호출: 뱅크 6 item_info_screen_update, message_screen_update (둘 다 DE = 1018h)
z_popup_window_open_at_de:
    pha                             ; 0:4944 push af                            채울 색 보관
    php
    lda g_scroll_freeze             ; 0:4945 ld a,(g_scroll_freeze)
    ora #$02                        ; 0:4948 set 1,a                            bit1 = 창이 열려 스크롤 정지
    sta g_scroll_freeze             ; 0:494A ld (g_scroll_freeze),a
    lda g_vscroll_px                ; 0:494D ld a,(g_vscroll_px)                화면 Y + 세로 스크롤 = VRAM의 Y
    clc                             ; 0:4950 add a,l
    adc zL0
    sta zL0                         ; 0:4951 ld l,a
    ldx zH0                         ; 0:4952 push hl                            창 위치와 크기를 채우기용으로 보관
    phx
    ldx zL0
    phx
    ldx zB0                         ; 0:4953 push bc
    phx
    ldx zC0
    phx
                                    ; 0:4954 ld a,004h                          페이지 인자: 원본 0(화면), 대상 1
; [이식] VRAM의 창 밑을 저장하고 되돌리는 대신, 배경을 비트맵 화면으로 바꾸고 되돌리는 kernel/screen.s의 루틴을 부른다.
;        원본 0:4956~4958: call vdp_copy_rect_wrap_sy
    jsr q_win_save                  ; 0:4956 call win_save
    plx                             ; 0:4959 pop bc                             창 위치와 크기 복구
    stx zC0
    plx
    stx zB0
    plx                             ; 0:495A pop hl
    stx zL0
    plx
    stx zH0
    stz zD0                         ; 0:495B ld d,000h                          채울 페이지 0
    ply                             ; 0:495D pop af                             A = 채울 색
    pla
    jmp q_vdp_fill_rect_wrap_dy     ; 0:495E jp vdp_fill_rect_wrap_dy           창 자리를 그 색으로 채운다

; ---- fill_rect_scrolled   원본 0:4961  (원본 파일 0961h)
; 화면의 사각형을 한 색으로 채운다(스크롤 반영). 저장은 하지 않는다. 창의 안쪽을 칠할 때 쓴다.
; 입력: H = X, L = 화면 Y, B = 폭, C = 높이, A = 색 바이트. 호출: 뱅크 6, 9
z_fill_rect_scrolled:
    pha                             ; 0:4961 push af                            채울 색 보관
    php
    lda g_vscroll_px                ; 0:4962 ld a,(g_vscroll_px)                화면 Y + 세로 스크롤 = VRAM의 Y
    clc                             ; 0:4965 add a,l
    adc zL0
    sta zL0                         ; 0:4966 ld l,a
    stz zD0                         ; 0:4967 ld d,000h                          페이지 0
    ply                             ; 0:4969 pop af                             A = 채울 색
    pla
    jmp q_vdp_fill_rect_wrap_dy     ; 0:496A jp vdp_fill_rect_wrap_dy           Y가 255를 넘으면 두 번에 나누어 채움

; z_fill_rect_scrolled_x = 원본 0:4961 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_fill_rect_scrolled_x:
    pha                             ; 0:4961 push af                            채울 색 보관
    php
    lda g_vscroll_px                ; 0:4962 ld a,(g_vscroll_px)                화면 Y + 세로 스크롤 = VRAM의 Y
    clc                             ; 0:4965 add a,l
    adc zL1
    sta zL1                         ; 0:4966 ld l,a
    stz zD1                         ; 0:4967 ld d,000h                          페이지 0
    ply                             ; 0:4969 pop af                             A = 채울 색
    pla
    jmp q_vdp_fill_rect_wrap_dy_x   ; 0:496A jp vdp_fill_rect_wrap_dy           Y가 255를 넘으면 두 번에 나누어 채움

; ---- popup_window_close   원본 0:496D  (원본 파일 096Dh)
; popup_window_open으로 연 창을 닫고 저장한 화면을 되돌린다.
; 입력: H = X, L = 화면 Y, B = 폭, C = 높이 (열 때와 같은 값).
; 호출: 일시정지 해제(4569h, 4591h), 뱅크 9 무기 구입 창
z_popup_window_close:
    stz zE0                         ; 0:496D ld de,01000h                       저장해 둔 곳: 페이지 1의 X=10h, Y=0
    ldx #>$1000
    stx zD0
    bra z_popup_window_close_from_de ; 0:4970 jr popup_window_close_from_de      저장한 화면을 되돌리는 공통 처리로

; ---- popup_window_close_from_de   원본 0:497B  (원본 파일 097Bh)
; 페이지 1에 저장한 화면을 되돌리고 복사가 끝날 때까지 기다린다.
; 입력: HL = 창의 화면 좌표(H = X, L = Y), DE = 페이지 1의 저장 위치, B = 폭, C = 높이
; 호출: 위의 두 루틴, 뱅크 6 (아이템 정보와 메시지 창)
; C581h의 bit1을 지우지만, ROM에서 이 비트를 켜는 코드는 찾지 못했다(여는 쪽은 C204h에 쓴다).
z_popup_window_close_from_de:
    ldx zL0                         ; 0:497B ex de,hl                           HL = 저장 위치(원본), DE = 화면 좌표(대상)
    stx zE0
    ldx zH0
    stx zD0
    lda g_vscroll_px                ; 0:497C ld a,(g_vscroll_px)                화면 Y + 세로 스크롤 = VRAM의 Y
    clc                             ; 0:497F add a,e
    adc zE0
    sta zE0                         ; 0:4980 ld e,a
    lda #$01                        ; 0:4981 ld a,001h                          페이지 인자: 원본 1, 대상 0
; [이식] VRAM의 창 밑을 저장하고 되돌리는 대신, 배경을 비트맵 화면으로 바꾸고 되돌리는 kernel/screen.s의 루틴을 부른다.
;        원본 0:4983~4985: call vdp_copy_rect_wrap_dy
    jsr q_win_restore               ; 0:4983 call win_restore
    ldx #<g_scroll_freeze_req       ; 0:4986 ld hl,g_scroll_freeze_req
    stx zL0
    ldx #>g_scroll_freeze_req
    stx zH0
    sax                             ; 0:4989 res 1,(hl)                         스크롤 정지 요청의 bit1 해제
    lda (zHL0)
    and #$FD
    sta (zHL0)
    sax
    rts                             ; 0:498B jp vdp_wait_command_end            복사가 끝날 때까지 대기

; ---- popup_window_close_reload_tiles   원본 0:4972  (원본 파일 0972h)
; 창을 닫은 뒤 타일 그림을 모두 다시 올린다.
; 입력은 popup_window_close와 같다. 호출: 뱅크 6 암호 화면을 끝낼 때
z_popup_window_close_reload_tiles:
    stz zE0                         ; 0:4972 ld de,01000h                       저장해 둔 곳: 페이지 1의 X=10h, Y=0
    ldx #>$1000
    stx zD0
    jsr z_popup_window_close_from_de ; 0:4975 call popup_window_close_from_de    창을 닫고 화면 복원
    rts                             ; 0:4978 jp reload_all_tile_graphics        공통 타일, 글꼴, 지역 타일을 다시 올림

; ---- play_screen_init   원본 0:4C78  (원본 파일 0C78h)
; 새 게임의 플레이 화면을 준비한다. 화면을 끄고 지운 뒤 기본 팔레트를 넣고 다시 켠다.
; 호출: state03_play_start
z_play_screen_init:
    jsr q_screen_disable            ; 0:4C78 call screen_disable                지우는 동안 화면을 끔
    jsr q_hide_all_sprites          ; 0:4C7B call hide_all_sprites
    jsr q_clear_page0_color_ff      ; 0:4C7E call clear_page0_color_ff          페이지 0을 색 15로 채우고 스크롤을 0으로
    ldx #<$0F07                     ; 0:4C81 ld bc,00f07h                       R#7 = 0Fh (C = 레지스터 07h, B = 값 0Fh): 바깥 테두리 색 15
    stx zC0
    ldx #>$0F07
    stx zB0
    jsr q_WRTVDP                    ; 0:4C84 call WRTVDP
    jsr z_palette_load_default_list ; 0:4C87 call palette_load_default_list     색 12~15만 넣는다
    jmp q_screen_enable             ; 0:4C8A jp screen_enable

; ---- screen_clear_and_enable   원본 0:4C8D  (원본 파일 0C8Dh)
; 스프라이트를 숨기고 페이지 0을 색 15로 지운 뒤 화면을 켠다. 아래 screen_enable로 이어진다.
; 호출: 뱅크 0 (42BAh, 4339h, 448Ch), 뱅크 6 엔딩 쪽
; [이식] 화면을 지우는 일만 남기고 VRAM 정리는 커널에 맡긴다.
;        원본 0:4C8D~4CA2: call hide_all_sprites / call screen_disable / call clear_page0_color_ff / ld a,(RG1SAV) / or 040h / ld b,a … 모두 9개
z_screen_clear_and_enable:
    jsr q_hide_all_sprites          ; 0:4C8D call hide_all_sprites
    jsr q_screen_disable            ; 0:4C8D call screen_disable
    jsr q_clear_page0_color_ff      ; 0:4C8D call clear_page0_color_ff
    jmp q_screen_enable             ; 0:4C8D jp screen_enable
z_screen_clear_and_enable_x:
    jsr q_hide_all_sprites          ; 0:4C8D call hide_all_sprites
    jsr q_screen_disable            ; 0:4C8D call screen_disable
    jsr q_clear_page0_color_ff      ; 0:4C8D call clear_page0_color_ff
    jmp q_screen_enable             ; 0:4C8D jp screen_enable

; ---- palette_load_default_list   원본 0:4D2D  (원본 파일 0D2Dh)
; 기본 팔레트(색 12~15)를 넣는다. 호출: play_screen_init, 뱅크 1 boot_logo_setup
z_palette_load_default_list:
    ldx #<(d_palette_default_list)  ; 0:4D2D ld hl,palette_default_list
    stx zL0
    ldx #>(d_palette_default_list)
    stx zH0
    jmp palette_load_list           ; 0:4D30 jr palette_load_list               목록을 끝까지 적용

; ---- draw_char   원본 0:4FA3  (원본 파일 0FA3h)
; 글자 하나(8x8)를 페이지 1의 글꼴에서 페이지 0의 (D,E)로 복사한다. HMMM이라 배경까지 덮는다.
; 입력: A = 문자 코드, D = x, E = y. 보존: BC, DE, HL. 파괴: AF, AF'
; 글꼴 위치: 문자 코드 + 10h를 타일 번호로 보고, 시트 y에 60h를 더한 곳. '0'(30h)은 (0,70h)이다.
; 코드 0은 페이지 1의 (0,0)에 있는 빈 글자를 복사한다.
z_draw_char:
    ldx zB0                         ; 0:4FA3 push bc
    phx
    ldx zC0
    phx
    ldx zH0                         ; 0:4FA4 push hl
    phx
    ldx zL0
    phx
    ldx zD0                         ; 0:4FA5 push de
    phx
    ldx zE0
    phx
    ora #$00                        ; 0:4FA6 or a                               코드 0인가
    sta zH0                         ; 0:4FA7 ld h,a                             코드 0이면 원본 x = 0
    beq z_L_4FB1                    ; 0:4FA8 jr z,L_4FB1                        0이면 A도 0이라 원본 y = 0
    clc                             ; 0:4FAA add a,010h                         글꼴은 타일 번호로 10h칸 뒤에 놓여 있음
    adc #$10
    jsr z_tile_index_to_sheet_xy    ; 0:4FAC call tile_index_to_sheet_xy        H = 시트 x, A = 시트 y
    clc                             ; 0:4FAF add a,060h                         글꼴 영역은 y 60h만큼 아래
    adc #$60
z_L_4FB1:
    sta zL0                         ; 0:4FB1 ld l,a                             L = 원본 y
    ldx #<$0808                     ; 0:4FB2 ld bc,00808h                       크기 8x8
    stx zC0
    ldx #>$0808
    stx zB0
    lda #$01                        ; 0:4FB5 ld a,001h                          원본 페이지 1, 대상 페이지 0
    jsr q_vdp_copy_rect             ; 0:4FB7 call vdp_copy_rect                 VDP HMMM 명령 (바이트 단위 고속 복사)
    plx                             ; 0:4FBA pop de
    stx zE0
    plx
    stx zD0
    plx                             ; 0:4FBB pop hl
    stx zL0
    plx
    stx zH0
    plx                             ; 0:4FBC pop bc
    stx zC0
    plx
    rts                             ; 0:4FBD ret

; z_draw_text_list_scrolled_x = 원본 0:4FBE (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_draw_text_list_scrolled_x:
    ldx #$FF                        ; 0:4FBE ld c,0ffh                          문자 마스크 FFh: 그리기
    stx zC1
    bra z_L_4FC4_x                  ; 0:4FC0 jr L_4FC4

; z_L_4FC4_x = 원본 0:4FC4 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_4FC4_x:
    lda (zHL1)                      ; 0:4FC4 ld d,(hl)                          D = 첫 글자의 x
    sta zD1
    inc zL1                         ; 0:4FC5 inc hl
    bne m0_4FC5_2
    inc zH1
m0_4FC5_2:
    lda (zHL1)                      ; 0:4FC6 ld e,(hl)                          E = y (화면 기준)
    sta zE1
    inc zL1                         ; 0:4FC7 inc hl
    bne m0_4FC7_2
    inc zH1
m0_4FC7_2:

; z_draw_text_run_scrolled_x = 원본 0:4FC8 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_draw_text_run_scrolled_x:
    lda (zHL1)                      ; 0:4FC8 ld a,(hl)                          다음 문자 또는 제어 코드
    inc zL1                         ; 0:4FC9 inc hl
    bne m0_4FC9_2
    inc zH1
m0_4FC9_2:
    sta zB1                         ; 0:4FCA ld b,a                             제어 코드 검사용 복사본
    inc zB1                         ; 0:4FCB inc b                              FFh 검사
    bne r0_4FCC_2                   ; 0:4FCC ret z                              FFh = 끝
    rts
r0_4FCC_2:
    inc zB1                         ; 0:4FCD inc b                              FEh 검사
    beq z_draw_text_list_scrolled_x ; 0:4FCE jr z,draw_text_list_scrolled       FEh = 새 좌표부터 다시 (마스크는 FFh가 됨)
    inc zB1                         ; 0:4FD0 inc b                              FDh 검사
    beq z_L_4FDD_x                  ; 0:4FD1 jr z,L_4FDD                        FDh = 상대 이동
    and zC1                         ; 0:4FD3 and c                              마스크 적용: 지우기면 0
    jsr z_draw_char_scrolled_x      ; 0:4FD4 call draw_char_scrolled            스크롤을 더해 한 글자 그리기
    lda zD1                         ; 0:4FD7 ld a,d
    clc                             ; 0:4FD8 add a,008h                         다음 글자 칸 (x += 8)
    adc #$08
    sta zD1                         ; 0:4FDA ld d,a
    bra z_draw_text_run_scrolled_x  ; 0:4FDB jr draw_text_run_scrolled          다음 문자로

; z_L_4FDD_x = 원본 0:4FDD (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_4FDD_x:
    lda (zHL1)                      ; 0:4FDD ld a,(hl)                          가로 이동량 dx
    clc                             ; 0:4FDE add a,d                            x에 dx를 더함
    adc zD1
    sta zD1                         ; 0:4FDF ld d,a
    inc zL1                         ; 0:4FE0 inc hl
    bne m0_4FE0_2
    inc zH1
m0_4FE0_2:
    lda (zHL1)                      ; 0:4FE1 ld a,(hl)                          세로 이동량 dy
    clc                             ; 0:4FE2 add a,e                            y에 dy를 더함
    adc zE1
    sta zE1                         ; 0:4FE3 ld e,a
    inc zL1                         ; 0:4FE4 inc hl
    bne m0_4FE4_2
    inc zH1
m0_4FE4_2:
    bra z_draw_text_run_scrolled_x  ; 0:4FE5 jr draw_text_run_scrolled          옮긴 좌표에서 이어서 처리

; ---- erase_text_list_scrolled   원본 0:4FC2  (원본 파일 0FC2h)
; 스크롤 좌표용 지우기. 문자마다 8x8을 색 15(FFh)로 칠한다.
; 입력: HL = 목록. draw_text_list_scrolled와 형식이 같다.
; 주의: 여기서도 FEh를 만나면 그리기로 바뀐다.
z_erase_text_list_scrolled:
    stz zC0                         ; 0:4FC2 ld c,000h                          문자 마스크 0: 지우기
    jmp z_L_4FC4

; ---- draw_char_scrolled   원본 0:4FE7  (원본 파일 0FE7h)
; 글자 하나를 스크롤된 화면 위치에 그린다. 색 0 픽셀은 건너뛴다(투명 LMMM).
; 입력: A = 문자 코드, D = x, E = 화면 y. 보존: BC, DE, HL. 파괴: AF, AF'
; 코드 0은 글자를 복사하지 않고 8x8을 색 15로 칠한다. y가 256을 넘는 경우는 아래 루틴이 나눠 처리한다.
; draw_text_run_scrolled, draw_digit_advance, 뱅크 6의 메시지 출력이 쓴다.
z_draw_char_scrolled:
    ldx zB0                         ; 0:4FE7 push bc
    phx
    ldx zC0
    phx
    ldx zH0                         ; 0:4FE8 push hl
    phx
    ldx zL0
    phx
    ldx zD0                         ; 0:4FE9 push de
    phx
    ldx zE0
    phx
    ora #$00                        ; 0:4FEA or a                               코드 0(빈칸)인가
    sta zH0                         ; 0:4FEB ld h,a
    beq z_L_5005                    ; 0:4FEC jr z,L_5005                        빈칸은 색칠로 처리
    clc                             ; 0:4FEE add a,010h                         글꼴은 타일 번호로 10h칸 뒤
    adc #$10
    jsr z_tile_index_to_sheet_xy    ; 0:4FF0 call tile_index_to_sheet_xy        H = 시트 x, A = 시트 y
    clc                             ; 0:4FF3 add a,060h                         글꼴 영역은 y 60h만큼 아래
    adc #$60
    sta zL0                         ; 0:4FF5 ld l,a
    ldx #<$0808                     ; 0:4FF6 ld bc,00808h                       크기 8x8
    stx zC0
    ldx #>$0808
    stx zB0
    lda g_vscroll_px                ; 0:4FF9 ld a,(g_vscroll_px)                화면 y를 VRAM y로 바꾸기
    clc                             ; 0:4FFC add a,e
    adc zE0
    sta zE0                         ; 0:4FFD ld e,a                             E = 스크롤을 더한 대상 y
    lda #$48                        ; 0:4FFE ld a,048h                          페이지 1 -> 0, 논리 연산 TIMP (색 0은 투명)
    jsr q_vdp_copy_logical_wrap_dy  ; 0:5000 call vdp_copy_logical_wrap_dy      아래쪽 경계를 넘으면 둘로 나눠 복사
    bra z_L_5015                    ; 0:5003 jr L_5015

; 빈칸: 해당 칸을 색 15로 칠한다.
z_L_5005:
    lda g_vscroll_px                ; 0:5005 ld a,(g_vscroll_px)                화면 y를 VRAM y로 바꾸기
    clc                             ; 0:5008 add a,e
    adc zE0
    sta zE0                         ; 0:5009 ld e,a
    ldx zL0                         ; 0:500A ex de,hl                           H = x, L = y (채우기 루틴의 인자 순서)
    ldy zE0
    stx zE0
    sty zL0
    ldx zD0
    stx zH0
    lda #$FF                        ; 0:500B ld a,0ffh                          두 픽셀 모두 색 15
    stz zD0                         ; 0:500D ld d,000h                          대상 페이지 0
    ldx #<$0808                     ; 0:500F ld bc,00808h                       크기 8x8
    stx zC0
    ldx #>$0808
    stx zB0
    jsr q_vdp_fill_rect_wrap_dy     ; 0:5012 call vdp_fill_rect_wrap_dy         아래쪽 경계를 넘으면 둘로 나눠 채움
z_L_5015:
    plx                             ; 0:5015 pop de
    stx zE0
    plx
    stx zD0
    plx                             ; 0:5016 pop hl
    stx zL0
    plx
    stx zH0
    plx                             ; 0:5017 pop bc
    stx zC0
    plx
    stx zB0
    rts                             ; 0:5018 ret

; z_draw_char_scrolled_x = 원본 0:4FE7 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_draw_char_scrolled_x:
    ldx zB1                         ; 0:4FE7 push bc
    phx
    ldx zC1
    phx
    ldx zH1                         ; 0:4FE8 push hl
    phx
    ldx zL1
    phx
    ldx zD1                         ; 0:4FE9 push de
    phx
    ldx zE1
    phx
    ora #$00                        ; 0:4FEA or a                               코드 0(빈칸)인가
    sta zH1                         ; 0:4FEB ld h,a
    beq z_L_5005_x                  ; 0:4FEC jr z,L_5005                        빈칸은 색칠로 처리
    clc                             ; 0:4FEE add a,010h                         글꼴은 타일 번호로 10h칸 뒤
    adc #$10
    jsr z_tile_index_to_sheet_xy_x  ; 0:4FF0 call tile_index_to_sheet_xy        H = 시트 x, A = 시트 y
    clc                             ; 0:4FF3 add a,060h                         글꼴 영역은 y 60h만큼 아래
    adc #$60
    sta zL1                         ; 0:4FF5 ld l,a
    ldx #<$0808                     ; 0:4FF6 ld bc,00808h                       크기 8x8
    stx zC1
    ldx #>$0808
    stx zB1
    lda g_vscroll_px                ; 0:4FF9 ld a,(g_vscroll_px)                화면 y를 VRAM y로 바꾸기
    clc                             ; 0:4FFC add a,e
    adc zE1
    sta zE1                         ; 0:4FFD ld e,a                             E = 스크롤을 더한 대상 y
    lda #$48                        ; 0:4FFE ld a,048h                          페이지 1 -> 0, 논리 연산 TIMP (색 0은 투명)
    jsr q_vdp_copy_logical_wrap_dy_x ; 0:5000 call vdp_copy_logical_wrap_dy      아래쪽 경계를 넘으면 둘로 나눠 복사
    bra z_L_5015_x                  ; 0:5003 jr L_5015

; z_L_5005_x = 원본 0:5005 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_5005_x:
    lda g_vscroll_px                ; 0:5005 ld a,(g_vscroll_px)                화면 y를 VRAM y로 바꾸기
    clc                             ; 0:5008 add a,e
    adc zE1
    sta zE1                         ; 0:5009 ld e,a
    ldx zL1                         ; 0:500A ex de,hl                           H = x, L = y (채우기 루틴의 인자 순서)
    ldy zE1
    stx zE1
    sty zL1
    ldx zD1
    stx zH1
    lda #$FF                        ; 0:500B ld a,0ffh                          두 픽셀 모두 색 15
    stz zD1                         ; 0:500D ld d,000h                          대상 페이지 0
    ldx #<$0808                     ; 0:500F ld bc,00808h                       크기 8x8
    stx zC1
    ldx #>$0808
    stx zB1
    jsr q_vdp_fill_rect_wrap_dy_x   ; 0:5012 call vdp_fill_rect_wrap_dy         아래쪽 경계를 넘으면 둘로 나눠 채움

; z_L_5015_x = 원본 0:5015 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_5015_x:
    plx                             ; 0:5015 pop de
    stx zE1
    plx
    stx zD1
    plx                             ; 0:5016 pop hl
    stx zL1
    plx
    stx zH1
    plx                             ; 0:5017 pop bc
    stx zC1
    plx
    rts                             ; 0:5018 ret

; ---- tile_index_to_sheet_xy   원본 0:507B  (원본 파일 107Bh)
; 타일 번호를 그림 시트의 픽셀 좌표로 바꾼다. 시트는 한 줄에 8x8 타일 32개다.
; 입력: A = 타일 번호. 출력: H = (A 나머지 32) * 8, L = A = (A / 32) * 8. 파괴: B, F
; g_sheet_y_offset_flag가 0이 아니면 y에서 30h를 뺀다. 이 값은 King Kong 2와 함께 부팅할 때만 1이다.
z_tile_index_to_sheet_xy:
    sta zB0                         ; 0:507B ld b,a                             타일 번호 보관
    and #$1F                        ; 0:507C and 01fh                           줄 안의 칸 번호 0~31
    asl a                           ; 0:507E add a,a                            아래까지 세 번 더해 8을 곱함
    asl a                           ; 0:507F add a,a
    asl a                           ; 0:5080 add a,a
    sta zH0                         ; 0:5081 ld h,a                             H = 시트 x
    lda zB0                         ; 0:5082 ld a,b
    and #$E0                        ; 0:5083 and 0e0h                           줄 번호가 bit5~7에 있음
    lsr a                           ; 0:5085 rrca                               두 번 밀면 (A / 32) * 8
    bcc m0_5085
    ora #$80
m0_5085:
    lsr a                           ; 0:5086 rrca
    bcc m0_5086
    ora #$80
m0_5086:
    sta zL0                         ; 0:5087 ld l,a                             L = 시트 y
; [이식] 동반 카트리지 메뉴에서만 쓰는 시트 위치 보정을 뺐다.
;        원본 0:5088~5092: ld a,(g_sheet_y_offset_flag) / and a / jr z,L_5093 / ld a,l / sub 030h / ld l,a … 모두 7개
                                    ; 0:5088 nop
    lda zL0                         ; 0:5093 ld a,l                             A에도 y를 돌려줌
    rts                             ; 0:5094 ret

; z_tile_index_to_sheet_xy_x = 원본 0:507B (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_tile_index_to_sheet_xy_x:
    sta zB1                         ; 0:507B ld b,a                             타일 번호 보관
    and #$1F                        ; 0:507C and 01fh                           줄 안의 칸 번호 0~31
    asl a                           ; 0:507E add a,a                            아래까지 세 번 더해 8을 곱함
    asl a                           ; 0:507F add a,a
    asl a                           ; 0:5080 add a,a
    sta zH1                         ; 0:5081 ld h,a                             H = 시트 x
    lda zB1                         ; 0:5082 ld a,b
    and #$E0                        ; 0:5083 and 0e0h                           줄 번호가 bit5~7에 있음
    lsr a                           ; 0:5085 rrca                               두 번 밀면 (A / 32) * 8
    bcc m0_5085_2
    ora #$80
m0_5085_2:
    lsr a                           ; 0:5086 rrca
    bcc m0_5086_2
    ora #$80
m0_5086_2:
    sta zL1                         ; 0:5087 ld l,a                             L = 시트 y
; [이식] 동반 카트리지 메뉴에서만 쓰는 시트 위치 보정을 뺐다.
;        원본 0:5088~5092: ld a,(g_sheet_y_offset_flag) / and a / jr z,L_5093 / ld a,l / sub 030h / ld l,a … 모두 7개
                                    ; 0:5088 nop
    lda zL1                         ; 0:5093 ld a,l                             A에도 y를 돌려줌
    rts                             ; 0:5094 ret

; ---- advance_tile_cursor   원본 0:5095  (원본 파일 1095h)
; 타일 좌표를 한 칸 오른쪽으로 옮긴다. x가 256을 넘어 0이 되면 y를 8 늘린다.
; 입출력: D = x, E = y. 파괴: AF
; glyph_run, 지도 그리기 루틴, 뱅크 1 6727h가 쓴다.
z_advance_tile_cursor:
    lda zD0                         ; 0:5095 ld a,d
    clc                             ; 0:5096 add a,008h                         한 칸(8픽셀) 오른쪽으로
    adc #$08
    sta zD0                         ; 0:5098 ld d,a
    beq r0_5099                     ; 0:5099 ret nz                             줄이 남았으면 끝
    rts
r0_5099:
    lda zE0                         ; 0:509A ld a,e
    clc                             ; 0:509B add a,008h                         x가 0으로 돌아왔으면 y += 8
    adc #$08
    sta zE0                         ; 0:509D ld e,a
    rts                             ; 0:509E ret

; z_advance_tile_cursor_x = 원본 0:5095 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_advance_tile_cursor_x:
    lda zD1                         ; 0:5095 ld a,d
    clc                             ; 0:5096 add a,008h                         한 칸(8픽셀) 오른쪽으로
    adc #$08
    sta zD1                         ; 0:5098 ld d,a
    beq r0_5099_2                   ; 0:5099 ret nz                             줄이 남았으면 끝
    rts
r0_5099_2:
    lda zE1                         ; 0:509A ld a,e
    clc                             ; 0:509B add a,008h                         x가 0으로 돌아왔으면 y += 8
    adc #$08
    sta zE1                         ; 0:509D ld e,a
    rts                             ; 0:509E ret

; ---- copy_tile_rect_to_buffer_ea00   원본 0:51C8  (원본 파일 11C8h)
; 타일 번호 사각형을 g_probes(EA00h)부터의 32칸 폭 임시 버퍼에 복사한다. 스크롤은 더하지 않는다.
; 입력: HL = 타일 번호들, B = 가로 칸, C = 세로 칸, D = x, E = y(픽셀). 파괴: AF, BC, DE, HL, AF'
; 스테이지 지도(뱅크 2 83E1h)와 메시지 창(뱅크 6 BBA8h)이 부른다.
z_copy_tile_rect_to_buffer_ea00:
    ldx zH0                         ; 0:51C8 push hl
    phx
    ldx zL0
    phx
    ldx #<g_probes                  ; 0:51C9 ld hl,g_probes                     충돌 상자 영역을 화면 버퍼로 빌려 씀
    stx zL0
    ldx #>g_probes
    stx zH0
    jsr z_add_tile_offset_from_xy   ; 0:51CC call add_tile_offset_from_xy       목적지 칸 주소: (y / 8) * 32 + x / 8을 더함

; 위 두 루틴의 공통 복사부. 한 행을 끝낼 때마다 HL의 bit10을 지워 1KB 안에서 감는다.
; 링 버퍼는 E000h~E3FFh로 감긴다. EA00h 버퍼는 EC00h에 닿으면 EA00h가 아니라 E800h로 간다.
z_L_51CF:
    plx                             ; 0:51CF pop de                             DE = 원본
    stx zE0
    plx
    stx zD0
    sta zA2                         ; 0:51D0 ex af,af'
    lda zB0                         ; 0:51D1 ld a,b
    ldx zA2                         ; 0:51D2 ex af,af'                          A' = 가로 칸 수 (행마다 다시 씀)
    sta zA2
    txa
z_L_51D3:
    ldx zA2                         ; 0:51D3 ex af,af'
    sta zA2
    txa
    sta zB0                         ; 0:51D4 ld b,a                             B = 이번 행의 칸 수
    sta zA2                         ; 0:51D5 ex af,af'
    ldx zH0                         ; 0:51D6 push hl                            행의 시작 주소 보관
    phx
    ldx zL0
    phx
z_L_51D7:
    lda (zDE0)                      ; 0:51D7 ld a,(de)                          타일 번호 하나 복사
    sta (zHL0)                      ; 0:51D8 ld (hl),a
    inc zL0                         ; 0:51D9 inc hl
    bne m0_51D9
    inc zH0
m0_51D9:
    inc zE0                         ; 0:51DA inc de
    bne m0_51DA
    inc zD0
m0_51DA:
    dec zB0                         ; 0:51DB djnz L_51D7                        한 행의 칸 수만큼 반복
    bne z_L_51D7
    plx                             ; 0:51DD pop hl
    stx zL0
    plx
    stx zH0
    ldx zD0                         ; 0:51DE push de
    phx
    ldx zE0
    phx
    ldx #<$0020                     ; 0:51DF ld de,00020h                       버퍼 한 행은 32칸
    stx zE0
    stz zD0
    clc                             ; 0:51E2 add hl,de                          다음 행의 같은 열
    sax
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    sax
    plx                             ; 0:51E3 pop de
    stx zE0
    plx
    stx zD0
    rmb2 zH0                        ; 0:51E4 res 2,h                            1KB 경계를 넘으면 앞으로 되감음
    dec zC0                         ; 0:51E6 dec c                              남은 세로 칸 수
    bne z_L_51D3                    ; 0:51E7 jr nz,L_51D3                       행이 남았으면 다음 행
    rts                             ; 0:51E9 ret

; ---- input_update_from_a   원본 0:533B  (원본 파일 133Bh)
; A의 입력값으로 g_input_held와 g_input_pressed를 갱신한다.
; 입력: A = 입력 비트. 데모 재생(뱅크 1 6411h)은 기록된 입력을 이곳으로 넣는다.
z_input_update_from_a:
    ldx #<g_input_held              ; 0:533B ld hl,g_input_held                 아래 루틴이 앞 바이트 g_input_pressed도 갱신
    stx zL0
    ldx #>g_input_held
    stx zH0

; ---- update_edge_held   원본 0:533E  (원본 파일 133Eh)
; 눌림 상태를 새 값으로 바꾸고, 바로 앞 바이트에 새로 눌린 비트를 쓴다.
; 입력: A = 현재 눌림, HL = held 주소. 출력: A = 새 눌림, HL = pressed 주소. 파괴: C, F
; state_post도 타이틀·데모 중의 입력(g_attract_input_held)에 쓴다.
z_update_edge_held:
    sax                             ; 0:533E ld c,(hl)                          C = 직전 상태
    lda (zHL0)
    sta zC0
    sax
    sta (zHL0)                      ; 0:533F ld (hl),a                          현재 상태 저장
    eor zC0                         ; 0:5340 xor c                              달라진 비트
    and (zHL0)                      ; 0:5341 and (hl)                           그중 지금 눌린 것만 = 새 눌림
    ldx zL0                         ; 0:5342 dec hl                             pressed는 held 바로 앞 바이트
    bne m0_5342
    dec zH0
m0_5342:
    dec zL0
    sta (zHL0)                      ; 0:5343 ld (hl),a
    rts                             ; 0:5344 ret

; ---- load_message_window_tiles   원본 0:558A  (원본 파일 158Ah)
; 메시지 창 타일을 페이지 1의 맨 위에 푼다. 지역 타일을 덮어 쓴다. 뱅크 6 BB71h가 부른다.
z_load_message_window_tiles:
    ldx #<$0003                     ; 0:558A ld hl,tilescript_message_window    뱅크 4의 스크립트
    stx zL0
    ldx #>$0003
    stx zH0
                                    ; 0:558D ld a,004h                          4 = 페이지 1의 맨 위
    jmp q_load_tiles_at_block       ; 0:558F jp load_tiles_at_block

; ---- load_ending_tiles_picture1   원본 0:5592  (원본 파일 1592h)
; 엔딩의 첫 그림 타일을 페이지 1의 맨 위에 푼다. 뱅크 6의 ending_st0_setup_scene1이 부른다.
z_load_ending_tiles_picture1:
                                    ; 0:5592 ld a,004h                          4 = 페이지 1의 맨 위
    ldx #<$0008                     ; 0:5594 ld hl,tilescript_ending_picture1   뱅크 4의 스크립트
    stx zL0
    ldx #>$0008
    stx zH0
    jmp q_load_tiles_at_block       ; 0:5597 jp load_tiles_at_block

; ---- load_ending_tiles_picture2   원본 0:559A  (원본 파일 159Ah)
; 엔딩의 둘째 그림 타일을 페이지 1의 맨 위에 푼다. 뱅크 6의 ending_st4_setup_scene2가 부른다.
z_load_ending_tiles_picture2:
                                    ; 0:559A ld a,004h                          4 = 페이지 1의 맨 위
    ldx #<$0009                     ; 0:559C ld hl,tilescript_ending_picture2   뱅크 4의 스크립트
    stx zL0
    ldx #>$0009
    stx zH0
    jmp q_load_tiles_at_block       ; 0:559F jp load_tiles_at_block

; z_load_ending_tiles_picture2_x = 원본 0:559A (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_load_ending_tiles_picture2_x:
                                    ; 0:559A ld a,004h                          4 = 페이지 1의 맨 위
    ldx #<$0009                     ; 0:559C ld hl,tilescript_ending_picture2   뱅크 4의 스크립트
    stx zL1
    ldx #>$0009
    stx zH1
    jmp q_load_tiles_at_block       ; 0:559F jp load_tiles_at_block

; ---- load_area_palettes   원본 0:55A2  (원본 파일 15A2h)
; 팔레트를 기본, 지역 그룹, 지역 순서로 적용한다. 나중 것이 앞의 색을 덮는다.
; 입력: g_area_group, g_area. 자료는 뱅크 5에 있다. 끝나면 기본 뱅크로 돌아온다.
; 지역 시작과 뱅크 2, 6의 화면 복구에서 부른다.
z_load_area_palettes:
                                    ; 0:55A2 call map_banks_4_5_6               뱅크 5가 8000h 창에 올라옴
    ldx #<(d_palette_base)          ; 0:55A5 ld hl,palette_base                 모든 지역 공통 색
    stx zL0
    ldx #>(d_palette_base)
    stx zH0
    jsr palette_load_list           ; 0:55A8 call palette_load_list             색 번호별로 VDP 팔레트에 씀
    lda g_area_group                ; 0:55AB ld a,(g_area_group)                지역 그룹 0~7
    ldx #<(d_tbl_palette_group_ptr) ; 0:55AE ld hl,tbl_palette_group_ptr        워드 표, 색인 = g_area_group (0부터)
    stx zL0
    ldx #>(d_tbl_palette_group_ptr)
    stx zH0
    jsr z_read_word_table_hl        ; 0:55B1 call read_word_table_hl            HL = 그룹의 팔레트 목록
    jsr palette_load_list           ; 0:55B4 call palette_load_list
    lda g_area                      ; 0:55B7 ld a,(g_area)                      지역 0~23
    ldx #<(d_tbl_palette_area_ptr)  ; 0:55BA ld hl,tbl_palette_area_ptr         워드 표, 색인 = g_area (0부터)
    stx zL0
    ldx #>(d_tbl_palette_area_ptr)
    stx zH0
    jsr z_read_word_table_hl        ; 0:55BD call read_word_table_hl            HL = 지역의 팔레트 목록
    jsr palette_load_list           ; 0:55C0 call palette_load_list
    rts                             ; 0:55C3 jp map_banks_1_2_C10C              기본 뱅크로 되돌리고 복귀

; ---- palette_load_list_banked4   원본 0:55C6  (원본 파일 15C6h)
; 뱅크 4~6에 있는 팔레트 목록 하나를 적용하고 기본 뱅크로 되돌린다.
; 입력: HL = 목록 {색 번호, 빨강·파랑, 초록}, FFh 끝. 스테이지 지도와 메시지 창이 쓴다.
z_palette_load_list_banked4:
    ldx zH0                         ; 0:55C6 push hl
    phx
    ldx zL0
    phx
                                    ; 0:55C7 call map_banks_4_5_6
    plx                             ; 0:55CA pop hl
    stx zL0
    plx
    stx zH0
    jsr palette_load_list           ; 0:55CB call palette_load_list             목록 끝까지 색 설정
    rts                             ; 0:55CE jp map_banks_1_2_C10C

; ---- draw_map_tile   원본 0:5879  (원본 파일 1879h)
; 배경 타일 한 장을 페이지 1의 그림 시트에서 화면으로 복사한다.
; 입력: A = 타일 번호, D = X, E = Y. BC, DE, HL은 보존한다.
; 보통은 L_5024에서 8x8을 복사한다. 원본 X = (번호 & 1Fh) x 8, Y = (번호 >> 5) x 8.
; g_map_wide_tile_flag의 bit0이 1이고 번호가 D0h 이상이면 32x8 조각을 그린다.
; 그 비트를 켜는 코드를 찾지 못해 32x8 경로는 실행되지 않는 것으로 보인다(추정).
z_draw_map_tile:
    ldx zH0                         ; 0:5879 push hl                            시트 원본은 X = (번호 & 1Fh) x 8, Y = (번호 >> 5) x 8, 페이지 1
    phx
    ldx zL0
    phx
    ldx #<g_map_wide_tile_flag      ; 0:587A ld hl,g_map_wide_tile_flag
    stx zL0
    ldx #>g_map_wide_tile_flag
    stx zH0
    sax                             ; 0:587D bit 0,(hl)                         32x8 조각을 쓰는지
    lda (zHL0)
    bit #$01
    sax
    php                             ; 0:587F pop hl
    ply
    plx
    stx zL0
    plx
    stx zH0
    phy
    plp
    beq z_L_5024                    ; 0:5880 jp z,L_5024                        0: 보통 8x8 타일
    cmp #$D0                        ; 0:5883 cp 0d0h                            D0h 이상만 넓은 조각
    bcs z_L_588A                    ; 0:5885 jr nc,L_588A
    bra z_L_5024                    ; 0:5887 jp L_5024                          D0h 미만은 이때도 8x8

; 32x8 조각: X가 32의 배수일 때만 그린다.
; 그리지 않고 돌아갈 때는 ex af,af'를 되돌리지 않아 AF가 바뀐 채로 남는다.
z_L_588A:
    sta zA2                         ; 0:588A ex af,af'                          타일 번호를 AF'에 보관
    lda zD0                         ; 0:588B ld a,d
    and #$1F                        ; 0:588C and 01fh                           X가 32의 배수인지
    beq r0_588E                     ; 0:588E ret nz                             조각의 중간 칸은 그리지 않음
    rts
r0_588E:
    ldx zA2                         ; 0:588F ex af,af'                          타일 번호를 되찾는다
    sta zA2
    txa
    bra z_L_505B                    ; 0:5890 jp L_505B                          32x8 조각 복사

; 타일 하나(8x8)를 시트에서 (D,E)로 복사한다. 페이지는 g_vdp_copy_page가 정한다.
; 입력: A = 타일 번호, D = x, E = y. 보존: BC, DE, HL. 파괴: AF, AF'
; draw_map_tile과 draw_tile_snapped8_scrolled의 끝부분이다.
z_L_5024:
    ldx zB0                         ; 0:5024 push bc
    phx
    ldx zC0
    phx
    ldx zH0                         ; 0:5025 push hl
    phx
    ldx zL0
    phx
    ldx zD0                         ; 0:5026 push de
    phx
    ldx zE0
    phx
    jsr z_tile_index_to_sheet_xy    ; 0:5027 call tile_index_to_sheet_xy        H = 시트 x, L = 시트 y
    ldx #<$0808                     ; 0:502A ld bc,00808h                       크기 8x8
    stx zC0
    ldx #>$0808
    stx zB0
    lda g_vdp_copy_page             ; 0:502D ld a,(g_vdp_copy_page)             보통 1(페이지 1 -> 0), 엔딩에서는 5(페이지 1 -> 1)
    jsr q_vdp_copy_rect             ; 0:5030 call vdp_copy_rect                 VDP HMMM 명령
    plx                             ; 0:5033 pop de
    stx zE0
    plx
    stx zD0
    plx                             ; 0:5034 pop hl
    stx zL0
    plx
    stx zH0
    plx                             ; 0:5035 pop bc
    stx zC0
    plx
    stx zB0
    rts                             ; 0:5036 ret

; 32x8 조각을 페이지 1에서 페이지 0의 (D,E)로 복사한다.
; 입력: A = 타일 번호(D0h 이상일 때만 불림), D = x, E = y. 보존: BC, DE, HL
; n = A - CCh로 두고 원본 x = (n 나머지 8) * 32, y = 30h + (n / 8) * 8.
; L_588A만 점프해 오며, 그 조건인 g_map_wide_tile_flag의 bit0을 켜는 코드를 찾지 못했다.
z_L_505B:
    ldx zB0                         ; 0:505B push bc
    phx
    ldx zC0
    phx
    ldx zH0                         ; 0:505C push hl
    phx
    ldx zL0
    phx
    ldx zD0                         ; 0:505D push de
    phx
    ldx zE0
    phx
    sec                             ; 0:505E sub 0cch                           n = 타일 번호 - CCh
    sbc #$CC
    sta zH0                         ; 0:5060 ld h,a
    and #$F8                        ; 0:5061 and 0f8h                           n / 8 줄, 한 줄이 8픽셀
    clc                             ; 0:5063 add a,030h                         조각 그림은 y = 30h부터
    adc #$30
    sta zL0                         ; 0:5065 ld l,a                             L = 원본 y
    lda zH0                         ; 0:5066 ld a,h                             다시 n
    and #$07                        ; 0:5067 and 007h                           줄 안의 조각 번호 0~7
    asl a                           ; 0:5069 add a,a                            여기부터 다섯 번 더해 32를 곱함 (조각 폭)
    asl a                           ; 0:506A add a,a
    asl a                           ; 0:506B add a,a
    asl a                           ; 0:506C add a,a
    asl a                           ; 0:506D add a,a
    sta zH0                         ; 0:506E ld h,a                             H = 원본 x
    ldx #<$2008                     ; 0:506F ld bc,02008h                       크기 32x8
    stx zC0
    ldx #>$2008
    stx zB0
    lda #$01                        ; 0:5072 ld a,001h                          페이지 1 -> 0
    jsr q_vdp_copy_rect             ; 0:5074 call vdp_copy_rect                 VDP HMMM 명령
    plx                             ; 0:5077 pop de
    stx zE0
    plx
    stx zD0
    plx                             ; 0:5078 pop hl
    stx zL0
    plx
    stx zH0
    plx                             ; 0:5079 pop bc
    stx zC0
    plx
    stx zB0
    rts                             ; 0:507A ret

; z_draw_map_tile_x = 원본 0:5879 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_draw_map_tile_x:
    ldx zH1                         ; 0:5879 push hl                            시트 원본은 X = (번호 & 1Fh) x 8, Y = (번호 >> 5) x 8, 페이지 1
    phx
    ldx zL1
    phx
    ldx #<g_map_wide_tile_flag      ; 0:587A ld hl,g_map_wide_tile_flag
    stx zL1
    ldx #>g_map_wide_tile_flag
    stx zH1
    sax                             ; 0:587D bit 0,(hl)                         32x8 조각을 쓰는지
    lda (zHL1)
    bit #$01
    sax
    php                             ; 0:587F pop hl
    ply
    plx
    stx zL1
    plx
    stx zH1
    phy
    plp
    beq z_L_5024_x                  ; 0:5880 jp z,L_5024                        0: 보통 8x8 타일
    cmp #$D0                        ; 0:5883 cp 0d0h                            D0h 이상만 넓은 조각
    bcs z_L_588A_x                  ; 0:5885 jr nc,L_588A
    bra z_L_5024_x                  ; 0:5887 jp L_5024                          D0h 미만은 이때도 8x8

; z_L_588A_x = 원본 0:588A (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_588A_x:
    sta zA2                         ; 0:588A ex af,af'                          타일 번호를 AF'에 보관
    lda zD1                         ; 0:588B ld a,d
    and #$1F                        ; 0:588C and 01fh                           X가 32의 배수인지
    beq r0_588E_2                   ; 0:588E ret nz                             조각의 중간 칸은 그리지 않음
    rts
r0_588E_2:
    ldx zA2                         ; 0:588F ex af,af'                          타일 번호를 되찾는다
    sta zA2
    txa
    bra z_L_505B_x                  ; 0:5890 jp L_505B                          32x8 조각 복사

; z_L_5024_x = 원본 0:5024 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_5024_x:
    ldx zB1                         ; 0:5024 push bc
    phx
    ldx zC1
    phx
    ldx zH1                         ; 0:5025 push hl
    phx
    ldx zL1
    phx
    ldx zD1                         ; 0:5026 push de
    phx
    ldx zE1
    phx
    jsr z_tile_index_to_sheet_xy_x  ; 0:5027 call tile_index_to_sheet_xy        H = 시트 x, L = 시트 y
    ldx #<$0808                     ; 0:502A ld bc,00808h                       크기 8x8
    stx zC1
    ldx #>$0808
    stx zB1
    lda g_vdp_copy_page             ; 0:502D ld a,(g_vdp_copy_page)             보통 1(페이지 1 -> 0), 엔딩에서는 5(페이지 1 -> 1)
    jsr q_vdp_copy_rect_x           ; 0:5030 call vdp_copy_rect                 VDP HMMM 명령
    plx                             ; 0:5033 pop de
    stx zE1
    plx
    stx zD1
    plx                             ; 0:5034 pop hl
    stx zL1
    plx
    stx zH1
    plx                             ; 0:5035 pop bc
    stx zC1
    plx
    stx zB1
    rts                             ; 0:5036 ret

; z_L_505B_x = 원본 0:505B (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_505B_x:
    ldx zB1                         ; 0:505B push bc
    phx
    ldx zC1
    phx
    ldx zH1                         ; 0:505C push hl
    phx
    ldx zL1
    phx
    ldx zD1                         ; 0:505D push de
    phx
    ldx zE1
    phx
    sec                             ; 0:505E sub 0cch                           n = 타일 번호 - CCh
    sbc #$CC
    sta zH1                         ; 0:5060 ld h,a
    and #$F8                        ; 0:5061 and 0f8h                           n / 8 줄, 한 줄이 8픽셀
    clc                             ; 0:5063 add a,030h                         조각 그림은 y = 30h부터
    adc #$30
    sta zL1                         ; 0:5065 ld l,a                             L = 원본 y
    lda zH1                         ; 0:5066 ld a,h                             다시 n
    and #$07                        ; 0:5067 and 007h                           줄 안의 조각 번호 0~7
    asl a                           ; 0:5069 add a,a                            여기부터 다섯 번 더해 32를 곱함 (조각 폭)
    asl a                           ; 0:506A add a,a
    asl a                           ; 0:506B add a,a
    asl a                           ; 0:506C add a,a
    asl a                           ; 0:506D add a,a
    sta zH1                         ; 0:506E ld h,a                             H = 원본 x
    ldx #<$2008                     ; 0:506F ld bc,02008h                       크기 32x8
    stx zC1
    ldx #>$2008
    stx zB1
    lda #$01                        ; 0:5072 ld a,001h                          페이지 1 -> 0
    jsr q_vdp_copy_rect_x           ; 0:5074 call vdp_copy_rect                 VDP HMMM 명령
    plx                             ; 0:5077 pop de
    stx zE1
    plx
    stx zD1
    plx                             ; 0:5078 pop hl
    stx zL1
    plx
    stx zH1
    plx                             ; 0:5079 pop bc
    stx zC1
    plx
    stx zB1
    rts                             ; 0:507A ret

; ---- blit_ring_to_screen   원본 0:589F  (원본 파일 189Fh)
; 링 버퍼 전체(32x32 타일)를 페이지 0에 그린다. 아래 draw_map_tile_rect로 이어진다.
; 호출: draw_initial_map, 뱅크 6의 엔딩 장면 준비.
z_blit_ring_to_screen:
    lda #$01                        ; 0:589F ld a,001h                          원본 = 페이지 1, 대상 = 페이지 0
    sta g_vdp_copy_page             ; 0:58A1 ld (g_vdp_copy_page),a
    ldx #<g_map_ring                ; 0:58A4 ld hl,g_map_ring                   링 버퍼의 처음부터 (스크롤 0일 때 화면 맨 위)
    stx zL0
    ldx #>g_map_ring
    stx zH0
    ldx #<$2020                     ; 0:58A7 ld bc,02020h                       가로 32칸, 세로 32칸
    stx zC0
    ldx #>$2020
    stx zB0
    stz zE0                         ; 0:58AA ld de,00000h                       화면 (0,0)부터
    stz zD0

; ---- draw_map_tile_rect   원본 0:58AD  (원본 파일 18ADh)
; 타일 번호 배열을 직사각형으로 그린다. 번호 0도 그린다.
; 입력: HL = 번호 배열, B = 가로 칸, C = 세로 칸, D = X, E = Y.
; 출력: HL = 배열 끝. 파괴: AF, BC, DE. 직접 호출: 뱅크 6의 엔딩 첫 장면.
z_draw_map_tile_rect:
    ldx zB0                         ; 0:58AD push bc                            가로 칸 수 보관
    phx
    ldx zC0
    phx
    ldx zD0                         ; 0:58AE push de                            행의 시작 좌표 보관
    phx
    ldx zE0
    phx
z_L_58AF:
    lda (zHL0)                      ; 0:58AF ld a,(hl)                          타일 번호
    inc zL0                         ; 0:58B0 inc hl
    bne m0_58B0
    inc zH0
m0_58B0:
    jsr z_draw_map_tile             ; 0:58B1 call draw_map_tile
    jsr z_advance_tile_cursor       ; 0:58B4 call advance_tile_cursor           X += 8 (한 바퀴 돌면 Y += 8)
    dec zB0                         ; 0:58B7 djnz L_58AF
    bne z_L_58AF
    plx                             ; 0:58B9 pop de                             행의 시작 좌표로
    stx zE0
    plx
    stx zD0
    lda zE0                         ; 0:58BA ld a,e
    clc                             ; 0:58BB add a,008h                         한 타일 아래로
    adc #$08
    sta zE0                         ; 0:58BD ld e,a
    plx                             ; 0:58BE pop bc
    stx zC0
    plx
    stx zB0
    dec zC0                         ; 0:58BF dec c                              남은 행 수
    bne z_draw_map_tile_rect        ; 0:58C0 jr nz,draw_map_tile_rect           다음 행은 HL을 이어서 쓴다
    rts                             ; 0:58C2 ret

; z_blit_ring_to_screen_x = 원본 0:589F (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_blit_ring_to_screen_x:
    lda #$01                        ; 0:589F ld a,001h                          원본 = 페이지 1, 대상 = 페이지 0
    sta g_vdp_copy_page             ; 0:58A1 ld (g_vdp_copy_page),a
    ldx #<g_map_ring                ; 0:58A4 ld hl,g_map_ring                   링 버퍼의 처음부터 (스크롤 0일 때 화면 맨 위)
    stx zL1
    ldx #>g_map_ring
    stx zH1
    ldx #<$2020                     ; 0:58A7 ld bc,02020h                       가로 32칸, 세로 32칸
    stx zC1
    ldx #>$2020
    stx zB1
    stz zE1                         ; 0:58AA ld de,00000h                       화면 (0,0)부터
    stz zD1

; z_draw_map_tile_rect_x = 원본 0:58AD (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_draw_map_tile_rect_x:
    ldx zB1                         ; 0:58AD push bc                            가로 칸 수 보관
    phx
    ldx zC1
    phx
    ldx zD1                         ; 0:58AE push de                            행의 시작 좌표 보관
    phx
    ldx zE1
    phx

; z_L_58AF_x = 원본 0:58AF (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_58AF_x:
    lda (zHL1)                      ; 0:58AF ld a,(hl)                          타일 번호
    inc zL1                         ; 0:58B0 inc hl
    bne m0_58B0_2
    inc zH1
m0_58B0_2:
    jsr z_draw_map_tile_x           ; 0:58B1 call draw_map_tile
    jsr z_advance_tile_cursor_x     ; 0:58B4 call advance_tile_cursor           X += 8 (한 바퀴 돌면 Y += 8)
    dec zB1                         ; 0:58B7 djnz L_58AF
    bne z_L_58AF_x
    plx                             ; 0:58B9 pop de                             행의 시작 좌표로
    stx zE1
    plx
    stx zD1
    lda zE1                         ; 0:58BA ld a,e
    clc                             ; 0:58BB add a,008h                         한 타일 아래로
    adc #$08
    sta zE1                         ; 0:58BD ld e,a
    plx                             ; 0:58BE pop bc
    stx zC1
    plx
    stx zB1
    dec zC1                         ; 0:58BF dec c                              남은 행 수
    bne z_draw_map_tile_rect_x      ; 0:58C0 jr nz,draw_map_tile_rect           다음 행은 HL을 이어서 쓴다
    rts                             ; 0:58C2 ret

; ---- draw_tilemap   원본 0:58C3  (원본 파일 18C3h)
; 타일 번호 배열을 직사각형으로 그리되 번호 0인 칸은 건너뛴다.
; 입력: HL = 번호 배열, B = 가로 칸, C = 세로 칸, D = X, E = Y. 파괴: AF, BC, DE, HL.
; 타일은 불투명하게 복사하며 스크롤값은 더하지 않는다. 호출: draw_title_screen.
z_draw_tilemap:
    ldx zB0                         ; 0:58C3 push bc                            가로 칸 수 보관
    phx
    ldx zC0
    phx
    ldx zD0                         ; 0:58C4 push de                            행의 시작 좌표 보관
    phx
    ldx zE0
    phx
z_L_58C5:
    lda (zHL0)                      ; 0:58C5 ld a,(hl)                          타일 번호
                                    ; 0:58C6 or a                               0 = 빈칸 (플래그는 inc hl 뒤에도 남는다)
    php                             ; 0:58C7 inc hl
    inc zL0
    bne m0_58C7
    inc zH0
m0_58C7:
    plp
    beq z_L_58CD                    ; 0:58C8 jr z,L_58CD                        0이면 그리지 않고 다음 칸
    jsr z_draw_map_tile             ; 0:58CA call draw_map_tile
z_L_58CD:
    jsr z_advance_tile_cursor       ; 0:58CD call advance_tile_cursor           다음 칸 (X에 8을 더함)
    dec zB0                         ; 0:58D0 djnz L_58C5
    bne z_L_58C5
    plx                             ; 0:58D2 pop de                             행의 시작 좌표로
    stx zE0
    plx
    stx zD0
    lda zE0                         ; 0:58D3 ld a,e
    clc                             ; 0:58D4 add a,008h                         한 타일 아래로
    adc #$08
    sta zE0                         ; 0:58D6 ld e,a
    plx                             ; 0:58D7 pop bc
    stx zC0
    plx
    stx zB0
    dec zC0                         ; 0:58D8 dec c                              남은 행 수
    bne z_draw_tilemap              ; 0:58D9 jr nz,draw_tilemap
    rts                             ; 0:58DB ret

; ---- draw_buffer_ea00_screen   원본 0:58DC  (원본 파일 18DCh)
; EA00h 버퍼에 만들어 둔 32x32 타일 화면을 투명 복사로 그린다. 아래로 이어진다.
; 플레이 중 충돌 상자 목록(g_probes)으로 쓰는 주소를 화면 버퍼로 다시 쓴다.
; 호출: 뱅크 2의 F5 스테이지 지도, 뱅크 6의 메시지 화면.
z_draw_buffer_ea00_screen:
    ldx #<g_probes                  ; 0:58DC ld hl,g_probes                     화면 버퍼로 쓰는 EA00h
    stx zL0
    ldx #>g_probes
    stx zH0
    ldx #<$2020                     ; 0:58DF ld bc,02020h                       가로 32칸, 세로 32칸
    stx zC0
    ldx #>$2020
    stx zB0
    stz zE0                         ; 0:58E2 ld de,00000h                       화면 (0,0)부터
    stz zD0

; ---- draw_tile_rect_scrolled   원본 0:58E5  (원본 파일 18E5h)
; 타일 번호 배열을 스크롤에 맞춰 투명 복사로 그린다. 번호 0인 칸은 건너뛴다.
; 입력: HL = 번호 배열, B = 가로 칸, C = 세로 칸, D = X, E = Y(화면 기준).
; 파괴: AF, BC, DE, HL. 색 0인 점은 배경이 비친다. 호출: draw_title_logo, 뱅크 2의 지역 지도.
z_draw_tile_rect_scrolled:
    ldx zB0                         ; 0:58E5 push bc                            가로 칸 수 보관
    phx
    ldx zC0
    phx
    ldx zD0                         ; 0:58E6 push de                            행의 시작 좌표 보관
    phx
    ldx zE0
    phx
z_L_58E7:
    lda (zHL0)                      ; 0:58E7 ld a,(hl)                          타일 번호
    inc zL0                         ; 0:58E8 inc hl
    bne m0_58E8
    inc zH0
m0_58E8:
    ora #$00                        ; 0:58E9 or a
    beq z_L_58F1                    ; 0:58EA jr z,L_58F1                        0 = 빈칸
    ldx zD0                         ; 0:58EC push de                            아래 루틴이 E에 스크롤값을 더하므로 보관
    phx
    ldx zE0
    phx
    jsr z_draw_tile_transparent_scrolled ; 0:58ED call draw_tile_transparent_scrolled g_vscroll_px만큼 내린 자리에 투명 복사
    plx                             ; 0:58F0 pop de
    stx zE0
    plx
    stx zD0
z_L_58F1:
    jsr z_advance_tile_cursor       ; 0:58F1 call advance_tile_cursor           다음 칸 (X에 8을 더함)
    dec zB0                         ; 0:58F4 djnz L_58E7
    bne z_L_58E7
    plx                             ; 0:58F6 pop de                             행의 시작 좌표로
    stx zE0
    plx
    stx zD0
    lda zE0                         ; 0:58F7 ld a,e
    clc                             ; 0:58F8 add a,008h                         한 타일 아래로
    adc #$08
    sta zE0                         ; 0:58FA ld e,a
    plx                             ; 0:58FB pop bc
    stx zC0
    plx
    stx zB0
    dec zC0                         ; 0:58FC dec c                              남은 행 수
    bne z_draw_tile_rect_scrolled   ; 0:58FD jr nz,draw_tile_rect_scrolled
    rts                             ; 0:58FF ret

; ---- palette_apply_title   원본 0:5A4D  (원본 파일 1A4Dh)
; 타이틀 팔레트 16색을 페이드 없이 바로 설정한다. 파괴: AF, BC, DE, HL.
; 호출: L_5A3B, state_post.
z_palette_apply_title:
    ldx #<(d_palette_title_target)  ; 0:5A4D ld hl,palette_title_target         타이틀의 최종 팔레트
    stx zL0
    ldx #>(d_palette_title_target)
    stx zH0
    ldx #$10                        ; 0:5A50 ld b,010h                          16색
    stx zB0
    stz zC0                         ; 0:5A52 ld c,000h                          색 0부터
z_L_5A54:
    lda (zHL0)                      ; 0:5A54 ld d,(hl)                          첫 바이트 0RRR0BBB
    sta zD0
    inc zL0                         ; 0:5A55 inc hl
    bne m0_5A55
    inc zH0
m0_5A55:
    lda (zHL0)                      ; 0:5A56 ld e,(hl)                          둘째 바이트 00000GGG
    sta zE0
    inc zL0                         ; 0:5A57 inc hl
    bne m0_5A57
    inc zH0
m0_5A57:
    lda zC0                         ; 0:5A58 ld a,c                             A = 색 번호
    inc zC0                         ; 0:5A59 inc c
    jsr palette_set                 ; 0:5A5A call palette_set                   VDP와 VRAM 사본에 함께 쓴다
    dec zB0                         ; 0:5A5D djnz L_5A54
    bne z_L_5A54
    rts                             ; 0:5A5F ret

; ---- title_screen_blank_setup   원본 0:5A60  (원본 파일 1A60h)
; 타이틀을 그리기 전에 화면을 비우고 팔레트를 검게 한다.
; 스프라이트를 끄고 페이지 0을 색 0으로 지운 뒤 글꼴을 올린다. 파괴: AF, BC, DE, HL.
; ret이 없어 draw_title_screen과 draw_title_logo까지 이어지고, 화면을 켠 채 돌아온다.
; 호출: 부팅 순서(42AEh), L_5A3B.
z_title_screen_blank_setup:
    cla                             ; 0:5A60 xor a
    sta g_vscroll_px                ; 0:5A61 ld (g_vscroll_px),a                스크롤 0
                                    ; 0:5A64 call sprites_disable               VDP에서 스프라이트를 끈다
    jsr q_hide_all_sprites          ; 0:5A67 call hide_all_sprites              스프라이트를 모두 화면 밖으로
    jsr q_clear_page0_color_00      ; 0:5A6A call clear_page0_color_00          페이지 0 전체를 색 0으로
                                    ; 0:5A6D call load_font_tiles               글꼴을 페이지 1의 그림 시트에 올린다
    cla                             ; 0:5A70 xor a
    sta zD0                         ; 0:5A71 ld d,a                             DE = 0000h = 검정
    sta zE0                         ; 0:5A72 ld e,a
    ldx #$10                        ; 0:5A73 ld b,010h                          16번 반복
    stx zB0
z_L_5A75:
    inc a                           ; 0:5A75 inc a                              색 1부터 16까지. 16은 색 표의 범위를 넘고 색 0은 빠진다
    pha                             ; 0:5A76 push af
    php
    jsr palette_set                 ; 0:5A77 call palette_set
    ply                             ; 0:5A7A pop af
    pla
    dec zB0                         ; 0:5A7B djnz L_5A75
    bne z_L_5A75
    stz zB0                         ; 0:5A7D ld b,000h                          R#7 = 0: 테두리 색 0
    ldx #$07                        ; 0:5A7F ld c,007h
    stx zC0
    jsr q_WRTVDP                    ; 0:5A81 call WRTVDP                        돌아온 뒤 아래 루틴으로 이어진다

; ---- draw_title_screen   원본 0:5A84  (원본 파일 1A84h)
; 타이틀 그림 두 장과 로고를 그린다. 아래 draw_title_logo로 이어진다.
; 그림마다 타일을 페이지 1에 올리고 32x18칸 타일맵을 겹쳐 그린다.
; 같은 타일 영역을 다시 쓰므로 올리기와 그리기를 번갈아 한다. 호출: title_screen_build.
z_draw_title_screen:
    ldx #<$0004                     ; 0:5A84 ld hl,tilescript_title_a           첫 그림의 타일 목록
    stx zL0
    ldx #>$0004
    stx zH0
                                    ; 0:5A87 ld a,004h                          올릴 위치: 4 = 페이지 1의 맨 위 (VRAM 8000h)
    jsr q_load_tiles_at_block       ; 0:5A89 call load_tiles_at_block           타일을 올린다 (뱅크가 바뀐다)
                                    ; 0:5A8C call map_banks_13_14_15            타일 적재가 뱅크를 바꿔 놓으므로 다시 매핑
    ldx #<(d_tilemap_title_a)       ; 0:5A8F ld hl,tilemap_title_a              뱅크 13의 타일맵 (위 호출로 13~15가 매핑됨)
    stx zL0
    ldx #>(d_tilemap_title_a)
    stx zH0
    ldx #<$2012                     ; 0:5A92 ld bc,02012h                       가로 32칸, 세로 18칸
    stx zC0
    ldx #>$2012
    stx zB0
    ldx #<$0028                     ; 0:5A95 ld de,00028h                       그릴 자리: X = 0, Y = 28h
    stx zE0
    stz zD0
    jsr z_draw_tilemap              ; 0:5A98 call draw_tilemap                  불투명 복사
    ldx #<$0005                     ; 0:5A9B ld hl,tilescript_title_b           둘째 그림의 타일로 바꿔 올린다
    stx zL0
    ldx #>$0005
    stx zH0
                                    ; 0:5A9E ld a,004h
    jsr q_load_tiles_at_block       ; 0:5AA0 call load_tiles_at_block
                                    ; 0:5AA3 call map_banks_13_14_15            타일맵을 읽을 뱅크로 다시
    ldx #<(d_tilemap_title_b)       ; 0:5AA6 ld hl,tilemap_title_b              0이 아닌 칸만 첫 그림 위에 얹는다
    stx zL0
    ldx #>(d_tilemap_title_b)
    stx zH0
    ldx #<$2012                     ; 0:5AA9 ld bc,02012h                       가로 32칸, 세로 18칸
    stx zC0
    ldx #>$2012
    stx zB0
    ldx #<$0028                     ; 0:5AAC ld de,00028h                       첫 그림과 같은 자리
    stx zE0
    stz zD0
    jsr z_draw_tilemap              ; 0:5AAF call draw_tilemap                  겹쳐 그리기
    ldx #<$0006                     ; 0:5AB2 ld hl,tilescript_title_logo        로고 타일
    stx zL0
    ldx #>$0006
    stx zH0
                                    ; 0:5AB5 ld a,004h
    jsr q_load_tiles_at_block       ; 0:5AB7 call load_tiles_at_block
    ldx #<$2008                     ; 0:5ABA ld de,02008h                       「火の鳥」 로고 자리: X = 20h, Y = 08h
    stx zE0
    ldx #>$2008
    stx zD0
    ldx #<$8810                     ; 0:5ABD ld hl,08810h                       부제 로고 자리: X = 88h, Y = 10h (주소가 아님, 아래에서 DE로 꺼냄)
    stx zL0
    ldx #>$8810
    stx zH0

; ---- draw_title_logo   원본 0:5AC0  (원본 파일 1AC0h)
; 로고 「火の鳥」와 부제 「鳳凰編」을 그리고 화면을 켠다.
; 입력: DE = 제목 로고의 X·Y, HL = 부제 로고의 X·Y. 파괴: AF, BC, DE, HL.
; 로고 타일(tilescript_title_logo)이 미리 올라가 있어야 한다.
; 호출: draw_title_screen에서 이어짐, 뱅크 6의 엔딩 세 번째 장면.
z_draw_title_logo:
    ldx zH0                         ; 0:5AC0 push hl                            부제 로고의 좌표 보관
    phx
    ldx zL0
    phx
                                    ; 0:5AC1 call map_banks_13_14_15
    ldx #<(d_tilemap_logo_hinotori) ; 0:5AC4 ld hl,tilemap_logo_hinotori        「火の鳥」 타일맵 (뱅크 13)
    stx zL0
    ldx #>(d_tilemap_logo_hinotori)
    stx zH0
    ldx #<$0C04                     ; 0:5AC7 ld bc,00c04h                       가로 12칸, 세로 4칸
    stx zC0
    ldx #>$0C04
    stx zB0
    jsr z_draw_tile_rect_scrolled   ; 0:5ACA call draw_tile_rect_scrolled       색 0을 투명하게 그린다
    ldx #<(d_tilemap_logo_houou_hen) ; 0:5ACD ld hl,tilemap_logo_houou_hen       「鳳凰編」 타일맵
    stx zL0
    ldx #>(d_tilemap_logo_houou_hen)
    stx zH0
    ldx #<$0903                     ; 0:5AD0 ld bc,00903h                       가로 9칸, 세로 3칸
    stx zC0
    ldx #>$0903
    stx zB0
    plx                             ; 0:5AD3 pop de                             부제 로고의 좌표
    stx zE0
    plx
    stx zD0
    jsr z_draw_tile_rect_scrolled   ; 0:5AD4 call draw_tile_rect_scrolled       색 0을 투명하게 그린다
                                    ; 0:5AD7 call map_banks_1_2_C10C            기본 뱅크로 되돌린다
    jmp q_screen_enable             ; 0:5ADA jp screen_enable                   화면을 켜고 끝

; ---- title_screen_build   원본 0:5B07  (원본 파일 1B07h)
; 타이틀 그림과 글자를 그리고 팔레트 페이드를 준비한다. 파괴: AF, BC, DE, HL.
; 호출: 부팅 순서(42B1h), L_5A3B. 둘 다 title_screen_blank_setup 뒤라 같은 그림을 두 번 그린다.
z_title_screen_build:
                                    ; 0:5B07 call map_banks_13_14_15
    jsr z_draw_title_screen         ; 0:5B0A call draw_title_screen             그림과 로고
                                    ; 0:5B0D call map_banks_1_2_C10C
    ldx #<(d_txt_title_credits)     ; 0:5B10 ld hl,txt_title_credits            KADOKAWA SHOTEN과 TEZUKA PRODUCTION 표시
    stx zL0
    ldx #>(d_txt_title_credits)
    stx zH0
    jsr z_draw_text_list            ; 0:5B13 call draw_text_list
    ldx #<(d_txt_title_konami)      ; 0:5B16 ld hl,txt_title_konami             KONAMI 1987과 PUSH SPACE KEY 표시
    stx zL0
    ldx #>(d_txt_title_konami)
    stx zH0
    jsr z_draw_text_list            ; 0:5B19 call draw_text_list
    jsr q_palette_fade_begin        ; 0:5B1C call palette_fade_begin            지금 팔레트를 페이드의 출발점으로
    ldx #<(d_palette_title_target)  ; 0:5B1F ld hl,palette_title_target         페이드 목표 = 타이틀 팔레트
    stx zL0
    ldx #>(d_palette_title_target)
    stx zH0
    bra z_palette_fade_set_target   ; 0:5B22 jp palette_fade_set_target

; ---- palette_fade_set_target   원본 0:5B70  (원본 파일 1B70h)
; 페이드 인의 목표 팔레트를 복사한다. 입력: HL = 32바이트 팔레트. 파괴: BC, DE, HL.
; 호출: title_screen_build, 뱅크 6의 엔딩 전환.
z_palette_fade_set_target:
    ldx #<g_fade_palette_target     ; 0:5B70 ld de,g_fade_palette_target
    stx zE0
    ldx #>g_fade_palette_target
    stx zD0
    ldx #<$0020                     ; 0:5B73 ld bc,00020h                       16색 x 2바이트
    stx zC0
    stz zB0
    jsr n_ldir0                     ; 0:5B76 ldir
    rts                             ; 0:5B78 ret

; ---- palette_fade_in_2_entries   원본 0:5B25  (원본 파일 1B25h)
; 페이드 인을 두 색만큼 진행한다. 출력: Z = 페이드 끝. 파괴: AF, BC, DE, HL과 보조 레지스터.
; 색을 15에서 0까지 차례로 돌며 한 번에 한 단계씩 바꾼다. 128번(색마다 8번)이면 끝난다.
; 호출: state01_title(42DEh), 뱅크 6의 엔딩 전환.
z_palette_fade_in_2_entries:
    jsr z_palette_fade_next_entry   ; 0:5B25 call palette_fade_next_entry       C = 색 번호, HL = 그 색의 현재값
    jsr z_palette_fade_in_entry     ; 0:5B28 call palette_fade_in_entry         목표 쪽으로 한 단계
    jsr z_palette_fade_next_entry   ; 0:5B2B call palette_fade_next_entry       다음 색
    bra z_palette_fade_in_entry     ; 0:5B2E jp palette_fade_in_entry           둘째 색의 Z 플래그가 결과가 된다

; ---- palette_fade_in_entry   원본 0:5BAC  (원본 파일 1BACh)
; 색 하나의 R, B, G를 목표값과 다르면 각각 1씩 늘린다.
; 입력: HL = 현재값 주소, C = 색 번호. 출력: Z = 카운터가 0. 파괴: AF, B, DE, HL, HL'.
; 늘리기만 하므로 현재값이 목표보다 큰 색은 맞춰지지 않는다. 검은 화면에서 시작해야 한다.
z_palette_fade_in_entry:
    lda zC0                         ; 0:5BAC ld a,c                             색 번호
                                    ; 0:5BAD exx                                목표 주소는 HL'에 둔다
    asl a                           ; 0:5BAE add a,a                            색 하나가 2바이트
    ldx #<g_fade_palette_target     ; 0:5BAF ld hl,g_fade_palette_target        목표 팔레트 버퍼
    stx zL1
    ldx #>g_fade_palette_target
    stx zH1
    jsr z_add_hl_a_x                ; 0:5BB2 call add_hl_a                      HL' = 이 색의 목표값
                                    ; 0:5BB5 exx
    lda (zHL0)                      ; 0:5BB6 ld a,(hl)
    and #$F0                        ; 0:5BB7 and 0f0h                           현재 R
    pha                             ; 0:5BB9 push af
    php
                                    ; 0:5BBA exx
    lda (zHL1)                      ; 0:5BBB ld a,(hl)
    and #$F0                        ; 0:5BBC and 0f0h                           목표 R
                                    ; 0:5BBE exx
    sta zB0                         ; 0:5BBF ld b,a                             B = 목표 R
    ply                             ; 0:5BC0 pop af
    pla
    cmp zB0                         ; 0:5BC1 cp b                               현재와 목표 비교
    beq z_L_5BC6                    ; 0:5BC2 jr z,L_5BC6                        같으면 그대로
    clc                             ; 0:5BC4 add a,010h                         R을 1 늘린다
    adc #$10
z_L_5BC6:
    sta zD0                         ; 0:5BC6 ld d,a                             D = 새 R
    lda (zHL0)                      ; 0:5BC7 ld a,(hl)
    and #$0F                        ; 0:5BC8 and 00fh                           현재 B
    pha                             ; 0:5BCA push af
    php
                                    ; 0:5BCB exx
    lda (zHL1)                      ; 0:5BCC ld a,(hl)
    and #$0F                        ; 0:5BCD and 00fh                           목표 B
    inc zL1                         ; 0:5BCF inc hl                             목표의 둘째 바이트로
    bne m0_5BCF
    inc zH1
m0_5BCF:
                                    ; 0:5BD0 exx
    sta zB0                         ; 0:5BD1 ld b,a                             B 레지스터 = 목표 B
    ply                             ; 0:5BD2 pop af
    pla
    cmp zB0                         ; 0:5BD3 cp b
    beq z_L_5BD7                    ; 0:5BD4 jr z,L_5BD7                        같으면 그대로
    inc a                           ; 0:5BD6 inc a                              B를 1 늘린다
z_L_5BD7:
    ora zD0                         ; 0:5BD7 or d                               R과 B를 합친다
    sta (zHL0)                      ; 0:5BD8 ld (hl),a                          RAM의 현재값 갱신
    sta zD0                         ; 0:5BD9 ld d,a                             palette_set에 넘길 첫 바이트
    inc zL0                         ; 0:5BDA inc hl
    bne m0_5BDA
    inc zH0
m0_5BDA:
    lda (zHL0)                      ; 0:5BDB ld a,(hl)                          현재 G
                                    ; 0:5BDC and a
    pha                             ; 0:5BDD push af
    php
                                    ; 0:5BDE exx
    lda (zHL1)                      ; 0:5BDF ld a,(hl)                          목표 G
                                    ; 0:5BE0 exx
    sta zB0                         ; 0:5BE1 ld b,a
    ply                             ; 0:5BE2 pop af
    pla
    cmp zB0                         ; 0:5BE3 cp b                               현재와 목표 비교
    beq z_L_5BE7                    ; 0:5BE4 jr z,L_5BE7                        같으면 그대로
    inc a                           ; 0:5BE6 inc a                              G를 1 늘린다
z_L_5BE7:
    bra z_L_5BA0                    ; 0:5BE7 jr L_5BA0                          저장과 VDP 쓰기는 페이드 아웃과 공유

; 페이드 인과 아웃의 공통 끝: 새 색을 저장하고 VDP에 쓴 뒤 끝났는지 알린다.
z_L_5BA0:
    sta (zHL0)                      ; 0:5BA0 ld (hl),a                          G를 갱신
    inc zL0                         ; 0:5BA1 inc hl
    bne m0_5BA1
    inc zH0
m0_5BA1:
    sta zE0                         ; 0:5BA2 ld e,a                             palette_set에 넘길 둘째 바이트
    lda zC0                         ; 0:5BA3 ld a,c                             색 번호
    jsr palette_set                 ; 0:5BA4 call palette_set                   VDP와 VRAM 사본에 쓴다
    lda g_fade_counter              ; 0:5BA7 ld a,(g_fade_counter)              남은 횟수
                                    ; 0:5BAA and a                              Z = 페이드 끝
    rts                             ; 0:5BAB ret

; z_palette_fade_in_2_entries_x = 원본 0:5B25 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_palette_fade_in_2_entries_x:
    jsr z_palette_fade_next_entry_x ; 0:5B25 call palette_fade_next_entry       C = 색 번호, HL = 그 색의 현재값
    jsr z_palette_fade_in_entry_x   ; 0:5B28 call palette_fade_in_entry         목표 쪽으로 한 단계
    jsr z_palette_fade_next_entry_x ; 0:5B2B call palette_fade_next_entry       다음 색
    bra z_palette_fade_in_entry_x   ; 0:5B2E jp palette_fade_in_entry           둘째 색의 Z 플래그가 결과가 된다

; z_palette_fade_in_entry_x = 원본 0:5BAC (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_palette_fade_in_entry_x:
    lda zC1                         ; 0:5BAC ld a,c                             색 번호
                                    ; 0:5BAD exx                                목표 주소는 HL'에 둔다
    asl a                           ; 0:5BAE add a,a                            색 하나가 2바이트
    ldx #<g_fade_palette_target     ; 0:5BAF ld hl,g_fade_palette_target        목표 팔레트 버퍼
    stx zL0
    ldx #>g_fade_palette_target
    stx zH0
    jsr z_add_hl_a                  ; 0:5BB2 call add_hl_a                      HL' = 이 색의 목표값
                                    ; 0:5BB5 exx
    lda (zHL1)                      ; 0:5BB6 ld a,(hl)
    and #$F0                        ; 0:5BB7 and 0f0h                           현재 R
    pha                             ; 0:5BB9 push af
    php
                                    ; 0:5BBA exx
    lda (zHL0)                      ; 0:5BBB ld a,(hl)
    and #$F0                        ; 0:5BBC and 0f0h                           목표 R
                                    ; 0:5BBE exx
    sta zB1                         ; 0:5BBF ld b,a                             B = 목표 R
    ply                             ; 0:5BC0 pop af
    pla
    cmp zB1                         ; 0:5BC1 cp b                               현재와 목표 비교
    beq z_L_5BC6_x                  ; 0:5BC2 jr z,L_5BC6                        같으면 그대로
    clc                             ; 0:5BC4 add a,010h                         R을 1 늘린다
    adc #$10

; z_L_5BC6_x = 원본 0:5BC6 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_5BC6_x:
    sta zD1                         ; 0:5BC6 ld d,a                             D = 새 R
    lda (zHL1)                      ; 0:5BC7 ld a,(hl)
    and #$0F                        ; 0:5BC8 and 00fh                           현재 B
    pha                             ; 0:5BCA push af
    php
                                    ; 0:5BCB exx
    lda (zHL0)                      ; 0:5BCC ld a,(hl)
    and #$0F                        ; 0:5BCD and 00fh                           목표 B
    inc zL0                         ; 0:5BCF inc hl                             목표의 둘째 바이트로
    bne m0_5BCF_2
    inc zH0
m0_5BCF_2:
                                    ; 0:5BD0 exx
    sta zB1                         ; 0:5BD1 ld b,a                             B 레지스터 = 목표 B
    ply                             ; 0:5BD2 pop af
    pla
    cmp zB1                         ; 0:5BD3 cp b
    beq z_L_5BD7_x                  ; 0:5BD4 jr z,L_5BD7                        같으면 그대로
    inc a                           ; 0:5BD6 inc a                              B를 1 늘린다

; z_L_5BD7_x = 원본 0:5BD7 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_5BD7_x:
    ora zD1                         ; 0:5BD7 or d                               R과 B를 합친다
    sta (zHL1)                      ; 0:5BD8 ld (hl),a                          RAM의 현재값 갱신
    sta zD1                         ; 0:5BD9 ld d,a                             palette_set에 넘길 첫 바이트
    inc zL1                         ; 0:5BDA inc hl
    bne m0_5BDA_2
    inc zH1
m0_5BDA_2:
    lda (zHL1)                      ; 0:5BDB ld a,(hl)                          현재 G
                                    ; 0:5BDC and a
    pha                             ; 0:5BDD push af
    php
                                    ; 0:5BDE exx
    lda (zHL0)                      ; 0:5BDF ld a,(hl)                          목표 G
                                    ; 0:5BE0 exx
    sta zB1                         ; 0:5BE1 ld b,a
    ply                             ; 0:5BE2 pop af
    pla
    cmp zB1                         ; 0:5BE3 cp b                               현재와 목표 비교
    beq z_L_5BE7_x                  ; 0:5BE4 jr z,L_5BE7                        같으면 그대로
    inc a                           ; 0:5BE6 inc a                              G를 1 늘린다

; z_L_5BE7_x = 원본 0:5BE7 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_5BE7_x:
    bra z_L_5BA0_x                  ; 0:5BE7 jr L_5BA0                          저장과 VDP 쓰기는 페이드 아웃과 공유

; z_L_5BA0_x = 원본 0:5BA0 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_5BA0_x:
    sta (zHL1)                      ; 0:5BA0 ld (hl),a                          G를 갱신
    inc zL1                         ; 0:5BA1 inc hl
    bne m0_5BA1_2
    inc zH1
m0_5BA1_2:
    sta zE1                         ; 0:5BA2 ld e,a                             palette_set에 넘길 둘째 바이트
    lda zC1                         ; 0:5BA3 ld a,c                             색 번호
    jsr palette_set                 ; 0:5BA4 call palette_set                   VDP와 VRAM 사본에 쓴다
    lda g_fade_counter              ; 0:5BA7 ld a,(g_fade_counter)              남은 횟수
                                    ; 0:5BAA and a                              Z = 페이드 끝
    rts                             ; 0:5BAB ret

; ---- palette_fade_out_2_entries   원본 0:5B31  (원본 파일 1B31h)
; 페이드 아웃을 두 색만큼 진행한다. 출력: Z = 페이드 끝. 파괴: AF, BC, DE, HL.
; 호출: 부팅 순서(429Fh), state01_title(42D7h), 뱅크 6의 엔딩 전환.
z_palette_fade_out_2_entries:
    jsr z_palette_fade_next_entry   ; 0:5B31 call palette_fade_next_entry       C = 색 번호, HL = 그 색의 현재값
    jsr z_palette_fade_out_entry    ; 0:5B34 call palette_fade_out_entry        검정 쪽으로 한 단계
    jsr z_palette_fade_next_entry   ; 0:5B37 call palette_fade_next_entry       다음 색
    bra z_palette_fade_out_entry    ; 0:5B3A jp palette_fade_out_entry          둘째 색의 Z 플래그가 결과가 된다

; ---- palette_fade_out_entry   원본 0:5B88  (원본 파일 1B88h)
; 색 하나의 R, B, G를 각각 1씩 줄인다. 0이면 그대로 둔다.
; 입력: HL = 현재값 주소, C = 색 번호. 출력: Z = 페이드 카운터가 0. 파괴: AF, DE, HL.
; 색 형식: 첫 바이트 0RRR0BBB, 둘째 바이트 00000GGG.
z_palette_fade_out_entry:
    lda (zHL0)                      ; 0:5B88 ld a,(hl)
    and #$F0                        ; 0:5B89 and 0f0h                           상위 니블 = R
    beq z_L_5B8F                    ; 0:5B8B jr z,L_5B8F                        이미 0
    sec                             ; 0:5B8D sub 010h                           R을 1 줄인다
    sbc #$10
z_L_5B8F:
    sta zD0                         ; 0:5B8F ld d,a                             D = 새 R
    lda (zHL0)                      ; 0:5B90 ld a,(hl)
    and #$0F                        ; 0:5B91 and 00fh                           하위 니블 = B
    beq z_L_5B96                    ; 0:5B93 jr z,L_5B96                        이미 0
    dec a                           ; 0:5B95 dec a                              B를 1 줄인다
z_L_5B96:
    ora zD0                         ; 0:5B96 or d                               R과 B를 합친다
    sta (zHL0)                      ; 0:5B97 ld (hl),a                          RAM의 현재값 갱신
    sta zD0                         ; 0:5B98 ld d,a                             palette_set에 넘길 첫 바이트
    inc zL0                         ; 0:5B99 inc hl
    bne m0_5B99
    inc zH0
m0_5B99:
    lda (zHL0)                      ; 0:5B9A ld a,(hl)
    and #$0F                        ; 0:5B9B and 00fh                           둘째 바이트 = G
    bne *+5                         ; 0:5B9D jr z,L_5BA0                        이미 0
    jmp z_L_5BA0
    dec a                           ; 0:5B9F dec a                              G를 1 줄인다
    jmp z_L_5BA0

; z_palette_fade_out_2_entries_x = 원본 0:5B31 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_palette_fade_out_2_entries_x:
    jsr z_palette_fade_next_entry_x ; 0:5B31 call palette_fade_next_entry       C = 색 번호, HL = 그 색의 현재값
    jsr z_palette_fade_out_entry_x  ; 0:5B34 call palette_fade_out_entry        검정 쪽으로 한 단계
    jsr z_palette_fade_next_entry_x ; 0:5B37 call palette_fade_next_entry       다음 색
    bra z_palette_fade_out_entry_x  ; 0:5B3A jp palette_fade_out_entry          둘째 색의 Z 플래그가 결과가 된다

; z_palette_fade_out_entry_x = 원본 0:5B88 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_palette_fade_out_entry_x:
    lda (zHL1)                      ; 0:5B88 ld a,(hl)
    and #$F0                        ; 0:5B89 and 0f0h                           상위 니블 = R
    beq z_L_5B8F_x                  ; 0:5B8B jr z,L_5B8F                        이미 0
    sec                             ; 0:5B8D sub 010h                           R을 1 줄인다
    sbc #$10

; z_L_5B8F_x = 원본 0:5B8F (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_5B8F_x:
    sta zD1                         ; 0:5B8F ld d,a                             D = 새 R
    lda (zHL1)                      ; 0:5B90 ld a,(hl)
    and #$0F                        ; 0:5B91 and 00fh                           하위 니블 = B
    beq z_L_5B96_x                  ; 0:5B93 jr z,L_5B96                        이미 0
    dec a                           ; 0:5B95 dec a                              B를 1 줄인다

; z_L_5B96_x = 원본 0:5B96 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_5B96_x:
    ora zD1                         ; 0:5B96 or d                               R과 B를 합친다
    sta (zHL1)                      ; 0:5B97 ld (hl),a                          RAM의 현재값 갱신
    sta zD1                         ; 0:5B98 ld d,a                             palette_set에 넘길 첫 바이트
    inc zL1                         ; 0:5B99 inc hl
    bne m0_5B99_2
    inc zH1
m0_5B99_2:
    lda (zHL1)                      ; 0:5B9A ld a,(hl)
    and #$0F                        ; 0:5B9B and 00fh                           둘째 바이트 = G
    beq z_L_5BA0_x                  ; 0:5B9D jr z,L_5BA0                        이미 0
    dec a                           ; 0:5B9F dec a                              G를 1 줄인다
    bra z_L_5BA0_x

; z_palette_fade_set_target_x = 원본 0:5B70 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_palette_fade_set_target_x:
    ldx #<g_fade_palette_target     ; 0:5B70 ld de,g_fade_palette_target
    stx zE1
    ldx #>g_fade_palette_target
    stx zD1
    ldx #<$0020                     ; 0:5B73 ld bc,00020h                       16색 x 2바이트
    stx zC1
    stz zB1
    jsr n_ldir1                     ; 0:5B76 ldir
    rts                             ; 0:5B78 ret

; ---- palette_fade_next_entry   원본 0:5B79  (원본 파일 1B79h)
; 페이드 카운터를 줄이고 이번에 바꿀 색을 고른다.
; 출력: C = 색 번호(카운터 & 0Fh), HL = g_fade_palette_now + 2 x C. 파괴: AF.
z_palette_fade_next_entry:
    ldx #<g_fade_counter            ; 0:5B79 ld hl,g_fade_counter
    stx zL0
    ldx #>g_fade_counter
    stx zH0
    lda (zHL0)                      ; 0:5B7C dec (hl)                           80h에서 0까지 감소
    dec a
    sta (zHL0)
    lda (zHL0)                      ; 0:5B7D ld a,(hl)
    and #$0F                        ; 0:5B7E and 00fh                           색 15, 14, … 0 순으로 돈다
    sta zC0                         ; 0:5B80 ld c,a                             색 번호는 호출자가 쓴다
    asl a                           ; 0:5B81 add a,a                            색 하나가 2바이트
    ldx #<g_fade_palette_now        ; 0:5B82 ld hl,g_fade_palette_now           현재 팔레트 버퍼
    stx zL0
    ldx #>g_fade_palette_now
    stx zH0
    jmp z_add_hl_a                  ; 0:5B85 jp add_hl_a

; z_palette_fade_next_entry_x = 원본 0:5B79 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_palette_fade_next_entry_x:
    ldx #<g_fade_counter            ; 0:5B79 ld hl,g_fade_counter
    stx zL1
    ldx #>g_fade_counter
    stx zH1
    lda (zHL1)                      ; 0:5B7C dec (hl)                           80h에서 0까지 감소
    dec a
    sta (zHL1)
    lda (zHL1)                      ; 0:5B7D ld a,(hl)
    and #$0F                        ; 0:5B7E and 00fh                           색 15, 14, … 0 순으로 돈다
    sta zC1                         ; 0:5B80 ld c,a                             색 번호는 호출자가 쓴다
    asl a                           ; 0:5B81 add a,a                            색 하나가 2바이트
    ldx #<g_fade_palette_now        ; 0:5B82 ld hl,g_fade_palette_now           현재 팔레트 버퍼
    stx zL1
    ldx #>g_fade_palette_now
    stx zH1
    jmp z_add_hl_a_x                ; 0:5B85 jp add_hl_a

; ---- mem_clear_bc_plus_1   원본 0:5DE9  (원본 파일 1DE9h)
; HL부터 BC + 1바이트를 0으로 지운다. 파괴: BC, DE, HL.
; BC가 0이면 ldir이 65536번 돌므로 1 이상이어야 한다. 뱅크 0·1·2·6에서 널리 쓴다.
z_mem_clear_bc_plus_1:
    ldx zL0                         ; 0:5DE9 ld e,l
    stx zE0
    ldx zH0                         ; 0:5DEA ld d,h
    stx zD0
    inc zE0                         ; 0:5DEB inc de                             한 바이트 뒤를 대상으로
    bne m0_5DEB
    inc zD0
m0_5DEB:
    cla                             ; 0:5DEC ld (hl),000h                       첫 바이트의 0을
    sta (zHL0)
    jsr n_ldir0                     ; 0:5DEE ldir                               뒤로 퍼뜨린다
    rts                             ; 0:5DF0 ret
