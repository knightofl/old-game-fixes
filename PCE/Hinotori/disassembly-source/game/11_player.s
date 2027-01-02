; =============================================================================================
; 플레이어의 한 틱: 상태 분기, 타이머와 사망, 좌표, 점프, 그림
; game/main.s가 읽는 조각. 줄 끝 주석 = 원본 뱅크:주소, 원본 Z80 명령, 설명. 읽는 법은 README.md.
; =============================================================================================

.segment "ZCODE"

; ---- player_state_dispatch   원본 2:8672  (원본 파일 4672h)
; 플레이어 위치의 지형 속성을 읽어 두고 g_player_state에 맞는 처리로 뛴다.
; 점프(1)가 아니면 먼저 점프 높이와 속도를 0으로 한다. 호출: player_update.
z_player_state_dispatch:
    lda g_player_x                  ; 2:8672 ld a,(g_player_x)
    sta zD0                         ; 2:8675 ld d,a                             D = 플레이어 X
    lda g_player_y                  ; 2:8676 ld a,(g_player_y)
    sta zE0                         ; 2:8679 ld e,a                             E = 플레이어 Y
    jsr z_terrain_attr_at           ; 2:867A call terrain_attr_at               A = 지형 속성
    sta g_player_terrain            ; 2:867D ld (g_player_terrain),a            각 상태가 물인지 등을 볼 때 씀
    lda g_player_state              ; 2:8680 ld a,(g_player_state)
    cmp #$01                        ; 2:8683 cp 001h                            1 = 점프
    beq r2_8685                     ; 2:8685 call nz,player_clear_jump_height   점프가 아니면 높이와 점프 속도를 0으로
    jsr z_player_clear_jump_height
r2_8685:
    lda g_player_state              ; 2:8688 ld a,(g_player_state)
    asl a                           ; 2:868B call jump_inline_table             뒤따르는 표로 분기. 처리가 끝나면 player_update로 돌아감
    tax
    jmp (t_2_868B,x)

; ---- player_set_restart_after_death   원본 2:882C  (원본 파일 482Ch)
; 사망 뒤 재시작할 위치를 정한다. 뱅크 6의 암호 만들기에서도 부른다.
; 일반 지역(열 0~2)은 안전 위치 g_safe_*를 화면 Y 50h에 맞춰 쓴다.
; 보스 구역(열 3)은 고정 위치를 쓰고 g_restart_area는 바꾸지 않는다. 출력: g_restart_*. 파괴: A, DE, HL, F
z_player_set_restart_after_death:
    lda g_column                    ; 2:882C ld a,(g_column)
    cmp #$03                        ; 2:882F cp 003h                            3 = 보스 구역
    bcs z_L_8845                    ; 2:8831 jr nc,L_8845                       고정 위치로
    lda g_stage                     ; 2:8833 ld a,(g_stage)
                                    ; 2:8836 cp 005h                            비교 결과를 쓰는 곳이 없음
    bra z_L_8854                    ; 2:8838 jr L_8854

; 고정 위치: 좌표 (80h, 80h), 스크롤 위치 1Fh.
z_L_8845:
    lda #$80                        ; 2:8845 ld a,080h                          화면 가운데
    sta g_restart_x                 ; 2:8847 ld (g_restart_x),a
    sta g_restart_y                 ; 2:884A ld (g_restart_y),a
    ldx #<$001F                     ; 2:884D ld hl,0001fh                       스테이지를 시작할 때와 같은 스크롤 위치
    stx zL0
    stz zH0
    ldx zL0                         ; 2:8850 ld (g_restart_pos),hl
    stx g_restart_pos
    ldx zH0
    stx g_restart_pos+1
    rts                             ; 2:8853 ret

; 안전 위치에서 재시작: 같은 지형 위에 서도록 스크롤 위치를 다시 계산한다.
; 재시작 스크롤 위치 = (안전 위치의 스크롤 위치 + 10 - 안전 Y/8) mod 192. 10은 화면 Y 50h의 타일 행이다.
z_L_8854:
    lda #$50                        ; 2:8854 ld a,050h                          재시작할 때의 화면 Y
    sta g_restart_y                 ; 2:8856 ld (g_restart_y),a
    lda g_safe_x                    ; 2:8859 ld a,(g_safe_x)                    X는 그대로
    sta g_restart_x                 ; 2:885C ld (g_restart_x),a
    lda g_safe_y                    ; 2:885F ld a,(g_safe_y)
    lsr a                           ; 2:8862 rrca                               세 번 돌려
    lsr a                           ; 2:8863 rrca
    lsr a                           ; 2:8864 rrca
    and #$1F                        ; 2:8865 and 01fh                           Y/8 = 화면에서의 타일 행
    sec                             ; 2:8867 sub 00ah                           50h/8 = 10행과의 차이
    sbc #$0A
    eor #$FF                        ; 2:8869 neg                                10 - 행. 위쪽에 있었으면 양수
    inc a
    sta zE0                         ; 2:886B ld e,a                             부호 있는 값을 DE로 넓힘
    asl a                           ; 2:886C rlca                               부호를 carry로
    lda #$00                        ; 2:886D sbc a,a                            0 또는 FFh
    adc #$FF
    eor #$FF
    sta zD0                         ; 2:886E ld d,a
    ldx g_safe_pos                  ; 2:886F ld hl,(g_safe_pos)
    stx zL0
    ldx g_safe_pos+1
    stx zH0
    clc                             ; 2:8872 add hl,de                          그만큼 스크롤 위치를 옮김
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    jsr z_mod_192                   ; 2:8873 call mod_192                       0~191로 맞춤
    ldx zL0                         ; 2:8876 ld (g_restart_pos),hl
    stx g_restart_pos
    ldx zH0
    stx g_restart_pos+1
    cla                             ; 2:8879 xor a
    sta g_restart_height            ; 2:887A ld (g_restart_height),a            땅에 선 채로 시작
    lda g_safe_area                 ; 2:887D ld a,(g_safe_area)
    sta g_restart_area              ; 2:8880 ld (g_restart_area),a
    rts                             ; 2:8883 ret

; ---- mod_192   원본 2:8884  (원본 파일 4884h)
; 스크롤 위치를 0~191로 맞춘다. 지도 한 바퀴 = 48블록 x 4행 = 192행.
; 입력: HL(부호 있음). 출력: HL = 0~191. 파괴: A, DE, F. 뱅크 1에서도 부른다.
z_mod_192:
    lda zH0                         ; 2:8884 ld a,h                             부호 확인
                                    ; 2:8885 or a
    php                             ; 2:8886 ld de,000c0h                       192행
    ldx #<$00C0
    stx zE0
    stz zD0
    plp
    bmi z_L_8896                    ; 2:8889 jp m,L_8896                        음수면 더해 가는 쪽으로

; 0 이상: 192보다 작아질 때까지 뺀다.
z_L_888C:
                                    ; 2:888C or a                               carry를 지우고 빼고 다시 더해 HL < 192인지 본다
    sec                             ; 2:888D sbc hl,de
    sax
    lda zL0
    sbc zE0
    sta zL0
    lda zH0
    sbc zD0
    sta zH0
    sax
    clc                             ; 2:888F add hl,de
    sax
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    sax
    bcc r2_8890                     ; 2:8890 ret c                              HL < 192면 끝
    rts
r2_8890:
                                    ; 2:8891 or a
    sec                             ; 2:8892 sbc hl,de                          192를 뺌
    sax
    lda zL0
    sbc zE0
    sta zL0
    lda zH0
    sbc zD0
    sta zH0
    sax
    bra z_L_888C                    ; 2:8894 jr L_888C

; 음수: 0~191에 들어올 때까지 192를 더한다.
z_L_8896:
                                    ; 2:8896 or a                               위와 같은 방법의 비교
    sec                             ; 2:8897 sbc hl,de
    sax
    lda zL0
    sbc zE0
    sta zL0
    lda zH0
    sbc zD0
    sta zH0
    sax
    clc                             ; 2:8899 add hl,de
    sax
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    sax
    bcc r2_889A                     ; 2:889A ret c                              0~191에 들어옴
    rts
r2_889A:
    clc                             ; 2:889B add hl,de                          192를 더함
    sax
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    sax
    bra z_L_8896                    ; 2:889C jr L_8896

; ---- player_timers_and_death_check   원본 2:8967  (원본 파일 4967h)
; 무적과 몸통 공격 타이머를 줄이고, 둘 다 없을 때 HP가 음수면 사망 상태로 바꾼다.
; 타이머는 32프레임마다 1 줄며 그때마다 소리를 낸다. 남은 값이 1~4면 경고음으로 바뀐다.
; 무적이 켜져 있는 동안에는 몸통 공격 타이머가 줄지 않는다. 호출: player_update.
z_player_timers_and_death_check:
    lda g_boss_dead                 ; 2:8967 ld a,(g_boss_dead)
                                    ; 2:896A or a
    beq r2_896B                     ; 2:896B ret nz                             보스 격파 뒤에는 시간도 사망도 멈춤
    rts
r2_896B:
    lda g_player_state              ; 2:896C ld a,(g_player_state)
    cmp #$02                        ; 2:896F cp 002h                            2 = 사망 중
    bne r2_8971                     ; 2:8971 ret z
    rts
r2_8971:
    ldx #<g_invincible_timer        ; 2:8972 ld hl,g_invincible_timer           무적 타이머
    stx zL0
    ldx #>g_invincible_timer
    stx zH0
    lda (zHL0)                      ; 2:8975 ld a,(hl)
                                    ; 2:8976 or a
    bne z_L_898B                    ; 2:8977 jr nz,L_898B                       무적 중
    ldx #<g_ram_timer               ; 2:8979 ld hl,g_ram_timer                  몸통 공격 타이머
    stx zL0
    ldx #>g_ram_timer
    stx zH0
    lda (zHL0)                      ; 2:897C ld a,(hl)
                                    ; 2:897D or a
    bne z_L_89A4                    ; 2:897E jr nz,L_89A4                       몸통 공격 중
    lda g_player_hp                 ; 2:8980 ld a,(g_player_hp)                 남은 피격 허용 횟수
                                    ; 2:8983 or a
    bmi r2_8984                     ; 2:8984 ret p                              0 이상이면 살아 있음
    rts
r2_8984:
    ldx #<$0002                     ; 2:8985 ld hl,00002h                       상태 2(사망), 단계 0
    stx zL0
    stz zH0
    jmp z_player_set_state          ; 2:8988 jp player_set_state

; 무적 중: 점멸 값을 정하고 32프레임마다 타이머를 줄인다. HL = g_invincible_timer.
z_L_898B:
    lda g_play_frame_counter        ; 2:898B ld a,(g_play_frame_counter)
    and #$02                        ; 2:898E and 002h                           2프레임마다 0과 2가 바뀜
    sta g_player_blink_inv          ; 2:8990 ld (g_player_blink_inv),a          무적 점멸 선택값
    lda g_play_frame_counter        ; 2:8993 ld a,(g_play_frame_counter)
    and #$1F                        ; 2:8996 and 01fh                           32프레임에 한 번
    beq r2_8998                     ; 2:8998 ret nz
    rts
r2_8998:
    lda (zHL0)                      ; 2:8999 dec (hl)                           무적 타이머 -1
    dec a
    sta (zHL0)
    lda (zHL0)                      ; 2:899A ld a,(hl)
    cmp #$05                        ; 2:899B cp 005h                            남은 값이 4 이하
    bcc z_L_89C1                    ; 2:899D jr c,L_89C1                        경고음 쪽으로
    lda #$15                        ; 2:899F ld a,015h                          15h = 무적 중의 소리
    jmp sound_request_filtered      ; 2:89A1 jp sound_request_filtered

; 몸통 공격 중: 무적과 같은 방식이며, 타이머가 줄 때마다 g_player_hp를 0으로 맞춘다.
z_L_89A4:
    lda g_play_frame_counter        ; 2:89A4 ld a,(g_play_frame_counter)
    and #$02                        ; 2:89A7 and 002h                           2프레임마다 0과 2가 바뀜
    sta g_player_blink_ram          ; 2:89A9 ld (g_player_blink_ram),a          몸통 공격 점멸 선택값
    lda g_play_frame_counter        ; 2:89AC ld a,(g_play_frame_counter)
    and #$1F                        ; 2:89AF and 01fh                           32프레임에 한 번
    beq r2_89B1                     ; 2:89B1 ret nz
    rts
r2_89B1:
    lda (zHL0)                      ; 2:89B2 dec (hl)                           몸통 공격 타이머 -1
    dec a
    sta (zHL0)
    cla                             ; 2:89B3 xor a
    sta g_player_hp                 ; 2:89B4 ld (g_player_hp),a                 효과 중 줄어든 HP를 되돌림 (0 = 한 대 더 맞으면 사망)
    lda (zHL0)                      ; 2:89B7 ld a,(hl)
    cmp #$05                        ; 2:89B8 cp 005h                            남은 값이 4 이하
    bcc z_L_89C1                    ; 2:89BA jr c,L_89C1
    lda #$14                        ; 2:89BC ld a,014h                          14h = 몸통 공격 중의 소리
    jmp sound_request_filtered      ; 2:89BE jp sound_request_filtered

; 남은 값이 1~4면 경고음을 내고, 0이면 소리 없이 끝낸다.
z_L_89C1:
    ora #$00                        ; 2:89C1 or a
    bne r2_89C2                     ; 2:89C2 ret z                              방금 효과가 끝남
    rts
r2_89C2:
    lda #$25                        ; 2:89C3 ld a,025h                          25h = 곧 끝난다는 경고음
    jmp sound_request_filtered      ; 2:89C5 jp sound_request_filtered

; ---- player_save_return_record   원본 2:89C8  (원본 파일 49C8h)
; 지형에 끌려간 플레이어가 돌아올 위치(지역, 스크롤 위치, x, y)를 g_return_rec에 적는다.
; 입력: 없음. 파괴: A, F, HL. 호출: player_st3_drawn_in의 마지막 단계.
; 이 기록을 읽는 코드는 뱅크 1 6042h뿐인데, 그 루틴을 호출하는 코드를 찾지 못함.
z_player_save_return_record:
    ldx g_scroll_pos                ; 2:89C8 ld hl,(g_scroll_pos)               스크롤 위치 (타일 행 단위)
    stx zL0
    ldx g_scroll_pos+1
    stx zH0
    ldx zL0                         ; 2:89CB ld (g_return_pos),hl
    stx g_return_pos
    ldx zH0
    stx g_return_pos+1
    lda g_area                      ; 2:89CE ld a,(g_area)                      현재 지역
    sta g_return_area               ; 2:89D1 ld (g_return_area),a
    lda g_player_x                  ; 2:89D4 ld a,(g_player_x)                  플레이어 x
    sta g_return_x                  ; 2:89D7 ld (g_return_x),a
    lda g_player_y                  ; 2:89DA ld a,(g_player_y)                  플레이어 y
    sta g_return_y                  ; 2:89DD ld (g_return_y),a
    cla                             ; 2:89E0 xor a
    sta g_return_height             ; 2:89E1 ld (g_return_height),a             높이 칸은 0으로
    lda #$80                        ; 2:89E4 ld a,080h                          bit7 = 기록이 유효하다는 표시
    sta g_return_rec                ; 2:89E6 ld (g_return_rec),a
    rts                             ; 2:89E9 ret

; ---- player_add_scroll_to_y   원본 2:89EA  (원본 파일 49EAh)
; 이번 틱에 화면이 스크롤했으면 플레이어 y를 1 늘려 지면에 붙어 있게 한다.
; 파괴: A, F. 호출: 점프 상태의 공중, 착지 단계.
z_player_add_scroll_to_y:
    lda g_scroll_delta              ; 2:89EA ld a,(g_scroll_delta)              이번 틱에 움직인 스크롤 픽셀 수
                                    ; 2:89ED or a
    bne r2_89EE                     ; 2:89EE ret z                              스크롤이 없으면 그대로
    rts
r2_89EE:
    lda g_player_y                  ; 2:89EF ld a,(g_player_y)
    inc a                           ; 2:89F2 inc a                              이동량과 관계없이 1픽셀만 내린다
    sta g_player_y                  ; 2:89F3 ld (g_player_y),a
    rts                             ; 2:89F6 ret

; ---- cond_player_drawn_in   원본 2:89F7  (원본 파일 49F7h)
; 플레이어가 지형에 끌려 들어가는 조건인지 검사한다.
; 출력: Z = 조건 성립(E810h가 40h). 파괴: A, F. 호출: 걷기 상태, 점프 상태의 공중 단계.
; 40h를 직접 쓰는 코드를 찾지 못함. E810h에 쓰는 곳은 뱅크 3 A018h(객체 A 주소)뿐이고 하위 바이트는 00h나 80h이다.
; 그래서 이 조건으로 상태 3에 들어가는 일은 없어 보인다(추정).
z_cond_player_drawn_in:
    lda g_scratch+16                ; 2:89F7 ld a,(0e810h)                      임시 영역의 바이트. 40h를 직접 쓰는 코드는 찾지 못함
    cmp #$40                        ; 2:89FA cp 040h                            Z면 호출자가 끌려가는 상태 3을 시작
    rts                             ; 2:89FC ret

; ---- player_jump_cancel_on_attr_bit1   원본 2:89FD  (원본 파일 49FDh)
; 이륙할 때 발밑 지형 속성의 bit1이 켜져 있으면 상태를 0(걷기)으로 되돌려 점프를 막는다.
; 파괴: A, F, HL. 호출: player_jump_st0_takeoff.
; 호출자는 결과를 보지 않으므로 점프 효과음과 속도 설정은 그대로 실행된다.
z_player_jump_cancel_on_attr_bit1:
    lda g_player_terrain            ; 2:89FD ld a,(g_player_terrain)            플레이어 위치의 지형 속성
    and #$02                        ; 2:8A00 and 002h                           bit1 = 점프할 수 없는 자리
    bne r2_8A02                     ; 2:8A02 ret z
    rts
r2_8A02:
    stz zL0                         ; 2:8A03 ld hl,00000h                       상태 0(걷기), 단계 0
    stz zH0
    jmp z_player_set_state          ; 2:8A06 jp player_set_state

; ---- player_save_prev_pos   원본 2:8A10  (원본 파일 4A10h)
; 현재 좌표를 직전 틱 좌표로 저장한다. 벽에 막혔을 때 되돌릴 값이다.
; 파괴: HL. 호출: player_update(매 틱 상태 처리 뒤), 플레이어 초기화 두 곳.
z_player_save_prev_pos:
    ldx g_player_x16                ; 2:8A10 ld hl,(g_player_x16)               x 좌표 (8.8)
    stx zL0
    ldx g_player_x16+1
    stx zH0
    ldx zL0                         ; 2:8A13 ld (g_player_prev_x16),hl
    stx g_player_prev_x16
    ldx zH0
    stx g_player_prev_x16+1
    ldx g_player_y16                ; 2:8A16 ld hl,(g_player_y16)               y 좌표 (8.8)
    stx zL0
    ldx g_player_y16+1
    stx zH0
    ldx zL0                         ; 2:8A19 ld (g_player_prev_y16),hl
    stx g_player_prev_y16
    ldx zH0
    stx g_player_prev_y16+1
    rts                             ; 2:8A1C ret

; ---- player_scroll_adjust_prev_y   원본 2:8A1D  (원본 파일 4A1Dh)
; 화면이 스크롤했으면 저장된 직전 y도 1픽셀 내려 배경과 맞춘다.
; 파괴: A, F, HL. 호출: player_update의 맨 앞.
z_player_scroll_adjust_prev_y:
    lda g_scroll_delta              ; 2:8A1D ld a,(g_scroll_delta)              이번 틱의 스크롤 픽셀 수
                                    ; 2:8A20 or a
    bne r2_8A21                     ; 2:8A21 ret z                              스크롤이 없으면 그대로
    rts
r2_8A21:
    ldx g_player_prev_y16           ; 2:8A22 ld hl,(g_player_prev_y16)
    stx zL0
    ldx g_player_prev_y16+1
    stx zH0
    inc zH0                         ; 2:8A25 inc h                              상위 바이트 = 정수부이므로 1픽셀
    ldx zL0                         ; 2:8A26 ld (g_player_prev_y16),hl
    stx g_player_prev_y16
    ldx zH0
    stx g_player_prev_y16+1
    rts                             ; 2:8A29 ret

; ---- player_terrain_collide   원본 2:8A2A  (원본 파일 4A2Ah)
; 이동한 뒤의 벽 충돌을 처리하고, 발밑 지형 속성을 g_player_terrain에 갱신한다.
; 파괴: AF, DE, HL. 호출: 걷기, 수영, 점프의 각 단계.
; g_player_in_wall이 켜져 있으면(벽 속에서 시작한 경우) 충돌 처리를 쉬고, 벽을 벗어나면 끈다.
z_player_terrain_collide:
    lda g_player_in_wall            ; 2:8A2A ld a,(g_player_in_wall)            벽 속에서 시작했다는 표시
                                    ; 2:8A2D or a
    bne r2_8A2E                     ; 2:8A2E call z,player_resolve_wall_collision 표시가 없을 때만 충돌 처리
    jsr z_player_resolve_wall_collision
r2_8A2E:
    lda g_player_x                  ; 2:8A31 ld a,(g_player_x)
    sta zD0                         ; 2:8A34 ld d,a                             검사할 x
    lda g_player_y                  ; 2:8A35 ld a,(g_player_y)
    sta zE0                         ; 2:8A38 ld e,a                             검사할 y
    jsr z_terrain_attr_at           ; 2:8A39 call terrain_attr_at               A = 발밑 지형 속성
    sta g_player_terrain            ; 2:8A3C ld (g_player_terrain),a
    lsr a                           ; 2:8A3F rrca                               bit0(막힘)을 carry로
    bcc r2_8A40                     ; 2:8A40 ret c                              아직 벽 속이면 표시를 그대로 둔다
    rts
r2_8A40:
    cla                             ; 2:8A41 xor a
    sta g_player_in_wall            ; 2:8A42 ld (g_player_in_wall),a            벽을 벗어났으므로 다음 틱부터 충돌 처리
    rts                             ; 2:8A45 ret

; ---- player_resolve_wall_collision   원본 2:8A46  (원본 파일 4A46h)
; 플레이어의 y를 20h~D0h로 제한하고, 벽에 들어갔으면 직전 좌표로 되돌린다.
; y만, x만, 둘 다의 차례로 되돌려 보므로 벽을 따라 미끄러질 수 있다. 정수부만 되돌린다.
; 직전 좌표도 막혀 있으면 끼인 것이다. 점프 중이면 g_player_stuck을 켜고, 아니면 상태 2(사망)로 간다.
; 파괴: AF, DE, HL. 호출: player_terrain_collide.
z_player_resolve_wall_collision:
    lda g_player_y                  ; 2:8A46 ld a,(g_player_y)
    cmp #$D0                        ; 2:8A49 cp 0d0h                            아래쪽 한계 D0h
    bcc r2_8A4B                     ; 2:8A4B call nc,player_clamp_y_bottom      D0h 이상이면 D0h로. A에는 제한된 직전 y가 남는다
    jsr z_player_clamp_y_bottom
r2_8A4B:
    cmp #$20                        ; 2:8A4E cp 020h                            위쪽 한계 20h
    bcs r2_8A50                     ; 2:8A50 call c,player_clamp_y_top          20h 미만이면 20h로
    jsr z_player_clamp_y_top
r2_8A50:
    lda g_player_x                  ; 2:8A53 ld a,(g_player_x)
    sta zD0                         ; 2:8A56 ld d,a                             D = 새 x
    lda g_player_y                  ; 2:8A57 ld a,(g_player_y)
    sta zE0                         ; 2:8A5A ld e,a                             E = 새 y
    jsr z_terrain_solid_at          ; 2:8A5B call terrain_solid_at              carry = 막힌 지형 (속성 bit0)
    bcs r2_8A5E                     ; 2:8A5E ret nc                             막히지 않았으면 끝
    rts
r2_8A5E:
    lda g_player_x                  ; 2:8A5F ld a,(g_player_x)                  y만 되돌린 자리를 검사
    sta zD0                         ; 2:8A62 ld d,a                             D = 새 x
    lda g_player_prev_y             ; 2:8A63 ld a,(g_player_prev_y)
    sta zE0                         ; 2:8A66 ld e,a                             E = 직전 y
    jsr z_terrain_solid_at          ; 2:8A67 call terrain_solid_at              y만 되돌리면 빠져나오는가
    bcc z_L_8ABB                    ; 2:8A6A jr nc,L_8ABB                       그렇다: 직전 y로
    lda g_player_prev_x             ; 2:8A6C ld a,(g_player_prev_x)             x만 되돌린 자리를 검사
    sta zD0                         ; 2:8A6F ld d,a                             D = 직전 x
    lda g_player_y                  ; 2:8A70 ld a,(g_player_y)
    sta zE0                         ; 2:8A73 ld e,a                             E = 새 y
    jsr z_terrain_solid_at          ; 2:8A74 call terrain_solid_at              x만 되돌리면 빠져나오는가
    bcc z_player_restore_prev_x     ; 2:8A77 jr nc,player_restore_prev_x        그렇다: 직전 x로
    lda g_player_prev_x             ; 2:8A79 ld a,(g_player_prev_x)             둘 다 되돌린 자리를 검사
    sta zD0                         ; 2:8A7C ld d,a                             D = 직전 x
    lda g_player_prev_y             ; 2:8A7D ld a,(g_player_prev_y)
    sta zE0                         ; 2:8A80 ld e,a                             E = 직전 y
    jsr z_player_restore_prev_pos   ; 2:8A81 call player_restore_prev_pos       둘 다 되돌린다 (DE는 그대로)
    jsr z_terrain_solid_at          ; 2:8A84 call terrain_solid_at              직전 자리 자체가 막혔는지 확인
    bcs r2_8A87                     ; 2:8A87 ret nc                             막히지 않았으면 끝
    rts
r2_8A87:
    lda g_player_state              ; 2:8A88 ld a,(g_player_state)
    cmp #$01                        ; 2:8A8B cp 001h                            점프 중인가
    beq z_L_8A96                    ; 2:8A8D jr z,L_8A96                        점프 중이면 사망을 착지 때로 미룬다
    ldx #<$0002                     ; 2:8A8F ld hl,00002h                       상태 2(사망), 단계 0
    stx zL0
    stz zH0
    jmp z_player_set_state          ; 2:8A92 jp player_set_state

; 점프 중에 벽에 끼었을 때. 표시만 남기고 스크롤을 멈춘다. 착지 결과 단계가 표시를 보고 사망시킨다.
z_L_8A96:
    lda #$01                        ; 2:8A96 ld a,001h
    sta g_player_stuck              ; 2:8A98 ld (g_player_stuck),a              착지하면 사망
    ldx #<g_scroll_freeze_req       ; 2:8A9B ld hl,g_scroll_freeze_req
    stx zL0
    ldx #>g_scroll_freeze_req
    stx zH0
    lda (zHL0)                      ; 2:8A9E set 7,(hl)                         bit7 = 끼임에 따른 스크롤 정지 요청
    ora #$80
    sta (zHL0)
    rts                             ; 2:8AA0 ret
z_L_8ABB:
    lda g_player_prev_y             ; 2:8ABB ld a,(g_player_prev_y)             직전 y의 정수부
    sta g_player_y                  ; 2:8ABE ld (g_player_y),a                  x는 그대로 두고 y만
    rts                             ; 2:8AC1 ret

; ---- player_restore_prev_x   원본 2:8AC2  (원본 파일 4AC2h)
; x의 정수부를 직전 값으로 되돌린다. 파괴: A.
z_player_restore_prev_x:
    lda g_player_prev_x             ; 2:8AC2 ld a,(g_player_prev_x)             직전 x의 정수부
    sta g_player_x                  ; 2:8AC5 ld (g_player_x),a
    rts                             ; 2:8AC8 ret

; ---- player_clamp_y_bottom   원본 2:8AA1  (원본 파일 4AA1h)
; y를 아래쪽 한계 D0h로 맞추고, 직전 y도 D0h를 넘지 않게 한다.
; 출력: A = 제한된 직전 y. 파괴: F.
z_player_clamp_y_bottom:
    lda #$D0                        ; 2:8AA1 ld a,0d0h                          아래쪽 한계
    sta g_player_y                  ; 2:8AA3 ld (g_player_y),a
    lda g_player_prev_y             ; 2:8AA6 ld a,(g_player_prev_y)             직전 y의 정수부
    cmp #$D0                        ; 2:8AA9 cp 0d0h                            직전 y도 D0h 이상인가
    bcs r2_8AAB                     ; 2:8AAB ret c                              한계 안이면 그대로
    rts
r2_8AAB:
    lda #$D0                        ; 2:8AAC ld a,0d0h
    sta g_player_prev_y             ; 2:8AAE ld (g_player_prev_y),a
    rts                             ; 2:8AB1 ret

; ---- player_clamp_y_top   원본 2:8AB2  (원본 파일 4AB2h)
; y를 위쪽 한계 20h로 맞춘다. 직전 y는 고치지 않는다. 파괴: A.
z_player_clamp_y_top:
    lda #$20                        ; 2:8AB2 ld a,020h                          위쪽 한계
    sta g_player_y                  ; 2:8AB4 ld (g_player_y),a
    rts                             ; 2:8AB7 ret

; ---- player_restore_prev_pos   원본 2:8AB8  (원본 파일 4AB8h)
; 직전 x와 y의 정수부를 되돌린다. 8ABBh로 들어오면 y만 되돌린다.
; 파괴: A. DE는 보존되어 호출자가 좌표를 다시 쓴다.
z_player_restore_prev_pos:
    jsr z_player_restore_prev_x     ; 2:8AB8 call player_restore_prev_x         x를 먼저 되돌린다
    bra z_L_8ABB

; ---- player_delay_tick   원본 2:8AD3  (원본 파일 4AD3h)
; 플레이어 지연 카운터를 1 줄인다.
; 출력: Z = 다 지났음. 파괴: A, F. 호출: player_st3_drawn_in의 마지막 대기.
z_player_delay_tick:
    lda g_player_delay              ; 2:8AD3 ld a,(g_player_delay)
                                    ; 2:8AD6 or a                               이미 0이면 Z로 복귀
    bne r2_8AD7                     ; 2:8AD7 ret z
    rts
r2_8AD7:
    dec a                           ; 2:8AD8 dec a                              0이 되는 순간에도 Z
    sta g_player_delay              ; 2:8AD9 ld (g_player_delay),a
    rts                             ; 2:8ADC ret

; ---- player_read_direction   원본 2:8ADD  (원본 파일 4ADDh)
; 눌려 있는 방향 입력을 방향 번호 0~8로 바꿔 g_player_dir에 넣는다.
; 파괴: AF, DE, HL. 호출: 걷기, 수영, 점프 이륙.
z_player_read_direction:
    lda g_input_held                ; 2:8ADD ld a,(g_input_held)                눌려 있는 입력
    and #$0F                        ; 2:8AE0 and 00fh                           상하좌우 4비트만
    ldx #<(d_tbl_joy_to_dir)        ; 2:8AE2 ld hl,tbl_joy_to_dir               입력 비트 조합 -> 방향 번호
    stx zL0
    ldx #>(d_tbl_joy_to_dir)
    stx zH0
    sta zE0                         ; 2:8AE5 ld e,a
    stz zD0                         ; 2:8AE6 ld d,000h
    clc                             ; 2:8AE8 add hl,de
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    lda (zHL0)                      ; 2:8AE9 ld a,(hl)                          방향 번호
    sta g_player_dir                ; 2:8AEA ld (g_player_dir),a
    rts                             ; 2:8AED ret

; ---- player_set_velocity_from_dir   원본 2:8AFE  (원본 파일 4AFEh)
; 속도 표에서 현재 방향의 x, y 속도를 꺼내 g_player_vx, g_player_vy에 넣는다.
; 입력: HL = 표(방향마다 4바이트 {vx, vy}, 8.8). 파괴: AF, BC, DE, HL.
; 호출: 걷기, 수영. player_load_jump_velocity에서도 이어진다.
z_player_set_velocity_from_dir:
    lda g_player_dir                ; 2:8AFE ld a,(g_player_dir)                방향 0~8
    asl a                           ; 2:8B01 add a,a                            방향 x 4바이트
    asl a                           ; 2:8B02 add a,a
    sta zE0                         ; 2:8B03 ld e,a
    stz zD0                         ; 2:8B04 ld d,000h
    clc                             ; 2:8B06 add hl,de                          그 방향의 항목
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    lda (zHL0)                      ; 2:8B07 ld e,(hl)                          DE = x 속도
    sta zE0
    inc zL0                         ; 2:8B08 inc hl
    bne m2_8B08
    inc zH0
m2_8B08:
    lda (zHL0)                      ; 2:8B09 ld d,(hl)
    sta zD0
    inc zL0                         ; 2:8B0A inc hl
    bne m2_8B0A
    inc zH0
m2_8B0A:
    lda (zHL0)                      ; 2:8B0B ld c,(hl)                          BC = y 속도
    sta zC0
    inc zL0                         ; 2:8B0C inc hl
    bne m2_8B0C
    inc zH0
m2_8B0C:
    lda (zHL0)                      ; 2:8B0D ld b,(hl)
    sta zB0
    ldx zE0                         ; 2:8B0E ld (g_player_vx),de
    stx g_player_vx
    ldx zD0
    stx g_player_vx+1
    ldx zC0                         ; 2:8B12 ld (g_player_vy),bc
    stx g_player_vy
    ldx zB0
    stx g_player_vy+1
    rts                             ; 2:8B16 ret

; ---- player_load_jump_velocity   원본 2:8B17  (원본 파일 4B17h)
; 점프 속도를 적재한다. 표의 첫 워드는 위로 뜨는 속도, 그 뒤는 방향별 수평 속도이다.
; 입력: HL = tbl_jump_velocity. 파괴: AF, BC, DE, HL. 호출: player_jump_st0_takeoff.
z_player_load_jump_velocity:
    lda (zHL0)                      ; 2:8B17 ld e,(hl)                          DE = 높이 방향의 첫 속도
    sta zE0
    inc zL0                         ; 2:8B18 inc hl
    bne m2_8B18
    inc zH0
m2_8B18:
    lda (zHL0)                      ; 2:8B19 ld d,(hl)
    sta zD0
    inc zL0                         ; 2:8B1A inc hl
    bne m2_8B1A
    inc zH0
m2_8B1A:
    ldx zE0                         ; 2:8B1B ld (g_player_vz),de                높이 속도 (8.8)
    stx g_player_vz
    ldx zD0
    stx g_player_vz+1
    bra z_player_set_velocity_from_dir ; 2:8B1F jp player_set_velocity_from_dir    HL은 바로 뒤의 방향별 표를 가리킨다

; ---- player_apply_jump_gravity   원본 2:8B35  (원본 파일 4B35h)
; 점프 중력을 적용하고 높이를 갱신한 뒤, 이어서 아래 player_integrate_position으로 위치를 옮긴다.
; 파괴: F, DE, HL. 호출: 점프의 공중 단계, 끌려가는 상태의 두 단계.
z_player_apply_jump_gravity:
    ldx #<$FFA0                     ; 2:8B35 ld hl,0ffa0h                       중력: 매 틱 속도에서 0060h(0.375)를 뺀다
    stx zL0
    ldx #>$FFA0
    stx zH0
    ldx g_player_vz                 ; 2:8B38 ld de,(g_player_vz)
    stx zE0
    ldx g_player_vz+1
    stx zD0
    clc                             ; 2:8B3C add hl,de
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    ldx zL0                         ; 2:8B3D ld (g_player_vz),hl                새 높이 속도
    stx g_player_vz
    ldx zH0
    stx g_player_vz+1
    ldx g_player_height16           ; 2:8B40 ld hl,(g_player_height16)          높이 += 속도 (둘 다 8.8 고정소수점)
    stx zL0
    ldx g_player_height16+1
    stx zH0
    ldx g_player_vz                 ; 2:8B43 ld de,(g_player_vz)
    stx zE0
    ldx g_player_vz+1
    stx zD0
    clc                             ; 2:8B47 add hl,de                          새 높이
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    ldx zL0                         ; 2:8B48 ld (g_player_height16),hl          음수가 되면 호출자가 착지로 본다
    stx g_player_height16
    ldx zH0
    stx g_player_height16+1

; ---- player_integrate_position   원본 2:8B4B  (원본 파일 4B4Bh)
; 플레이어 좌표에 자기 속도와 외력을 더하고, 외력은 한 번 쓴 뒤 지운다.
; 파괴: F, DE, HL. 호출: 걷기, 수영, 점프 착지 단계. 위 루틴에서도 이어진다.
z_player_integrate_position:
    ldx g_player_x16                ; 2:8B4B ld hl,(g_player_x16)
    stx zL0
    ldx g_player_x16+1
    stx zH0
    ldx g_player_vx                 ; 2:8B4E ld de,(g_player_vx)                자기 x 속도
    stx zE0
    ldx g_player_vx+1
    stx zD0
    clc                             ; 2:8B52 add hl,de                          자기 속도를 더하고
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    ldx g_player_push_x             ; 2:8B53 ld de,(g_player_push_x)            외부에서 더해 준 x 이동량
    stx zE0
    ldx g_player_push_x+1
    stx zD0
    clc                             ; 2:8B57 add hl,de                          외력도 더한다
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    ldx zL0                         ; 2:8B58 ld (g_player_x16),hl               새 x (8.8)
    stx g_player_x16
    ldx zH0
    stx g_player_x16+1
    ldx g_player_y16                ; 2:8B5B ld hl,(g_player_y16)
    stx zL0
    ldx g_player_y16+1
    stx zH0
    ldx g_player_vy                 ; 2:8B5E ld de,(g_player_vy)                자기 y 속도
    stx zE0
    ldx g_player_vy+1
    stx zD0
    clc                             ; 2:8B62 add hl,de                          자기 속도를 더하고
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    ldx g_player_push_y             ; 2:8B63 ld de,(g_player_push_y)            외부에서 더해 준 y 이동량
    stx zE0
    ldx g_player_push_y+1
    stx zD0
    clc                             ; 2:8B67 add hl,de                          외력도 더한다
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    ldx zL0                         ; 2:8B68 ld (g_player_y16),hl               새 y (8.8)
    stx g_player_y16
    ldx zH0
    stx g_player_y16+1
    stz zL0                         ; 2:8B6B ld hl,00000h                       외력은 한 틱만 유효
    stz zH0
    ldx zL0                         ; 2:8B6E ld (g_player_push_x),hl
    stx g_player_push_x
    ldx zH0
    stx g_player_push_x+1
    ldx zL0                         ; 2:8B71 ld (g_player_push_y),hl
    stx g_player_push_y
    ldx zH0
    stx g_player_push_y+1
    rts                             ; 2:8B74 ret

; ---- player_anim_tick   원본 2:8B75  (원본 파일 4B75h)
; 플레이어 애니메이션 타이머를 줄이고, 다 되면 목록의 다음 프레임으로 넘긴다.
; 입력: HL = 목록 {감기 값 N, 프레임들}, C = 프레임 지속 틱. 색인은 1~N-1을 돈다.
; 출력: Z = 이번에 프레임이 바뀜, NZ = 그대로. 파괴: AF, DE, HL.
; 호출: 걷기, 수영, 아래의 사망, 끌려감, 점프 루틴.
z_player_anim_tick:
    lda g_player_anim_timer         ; 2:8B75 ld a,(g_player_anim_timer)         현재 프레임의 남은 틱
    dec a                           ; 2:8B78 dec a
    sta g_player_anim_timer         ; 2:8B79 ld (g_player_anim_timer),a
    beq r2_8B7C                     ; 2:8B7C ret nz                             아직 남았으면 NZ로 복귀
    rts
r2_8B7C:
    lda zC0                         ; 2:8B7D ld a,c                             다음 프레임의 지속 틱
    sta g_player_anim_timer         ; 2:8B7E ld (g_player_anim_timer),a
    lda g_player_anim_index         ; 2:8B81 ld a,(g_player_anim_index)
    inc a                           ; 2:8B84 inc a                              색인이 감기 값에 닿았는가
    cmp (zHL0)                      ; 2:8B85 cp (hl)
    bcc z_L_8B8A                    ; 2:8B86 jr c,L_8B8A                        아직이면 그대로
    lda #$01                        ; 2:8B88 ld a,001h                          첫 프레임(1)으로 되감는다
z_L_8B8A:
    sta g_player_anim_index         ; 2:8B8A ld (g_player_anim_index),a         새 색인
    sta zE0                         ; 2:8B8D ld e,a
    stz zD0                         ; 2:8B8E ld d,000h
    clc                             ; 2:8B90 add hl,de                          목록의 그 색인. 0번 자리는 감기 값
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    lda (zHL0)                      ; 2:8B91 ld a,(hl)                          새 프레임 값
    sta g_player_anim_frame         ; 2:8B92 ld (g_player_anim_frame),a         bit0이 0이므로 새 패턴을 VRAM에 올리게 된다
    lda #$00                        ; 2:8B95 xor a                              Z = 프레임이 바뀜
    rts                             ; 2:8B96 ret

; ---- player_anim_death   원본 2:8B97  (원본 파일 4B97h)
; 사망 애니메이션. 물(속성 2xh)에서는 anim_death_water, 그 밖에서는 anim_death_ground를 쓴다.
; 파괴: AF, DE, HL. 호출: player_st2_death의 단계 1. 지속 시간은 anim_death_time에서 읽는다.
z_player_anim_death:
    ldx #<(d_anim_death_ground)     ; 2:8B97 ld hl,anim_death_ground            땅에서 죽는 목록
    stx zL0
    ldx #>(d_anim_death_ground)
    stx zH0
    lda g_player_terrain            ; 2:8B9A ld a,(g_player_terrain)            발밑 지형 속성
    eor #$28                        ; 2:8B9D xor 028h                           상위 4비트가 2이면 아래 and 뒤 0
    and #$F0                        ; 2:8B9F and 0f0h
    bne z_L_8BA6                    ; 2:8BA1 jr nz,L_8BA6                       물이 아니면 땅 목록 그대로
    ldx #<(d_anim_death_water)      ; 2:8BA3 ld hl,anim_death_water             물에서 죽는 목록
    stx zL0
    ldx #>(d_anim_death_water)
    stx zH0
z_L_8BA6:
    jsr z_player_anim_tick          ; 2:8BA6 call player_anim_tick              C는 정하지 않지만 아래에서 지속 틱을 덮어쓴다
    beq r2_8BA9                     ; 2:8BA9 ret nz                             프레임이 바뀌지 않았으면 끝
    rts
r2_8BA9:
    ldx #<(d_anim_death_time)       ; 2:8BAA ld hl,anim_death_time              프레임별 지속 틱
    stx zL0
    ldx #>(d_anim_death_time)
    stx zH0
    bra z_L_8BCA                    ; 2:8BAD jp L_8BCA

; 새 프레임의 지속 틱을 시간 목록에서 읽어 타이머에 넣는다. 위 세 루틴의 공통 끝부분.
; 입력: HL = 시간 목록. 색인은 1부터이므로 목록의 0번 바이트는 읽히지 않는다.
z_L_8BCA:
    lda g_player_anim_index         ; 2:8BCA ld a,(g_player_anim_index)         방금 바뀐 프레임 색인
    sta zE0                         ; 2:8BCD ld e,a
    stz zD0                         ; 2:8BCE ld d,000h
    clc                             ; 2:8BD0 add hl,de
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    lda (zHL0)                      ; 2:8BD1 ld a,(hl)                          그 프레임의 지속 틱
    sta g_player_anim_timer         ; 2:8BD2 ld (g_player_anim_timer),a         C로 넣은 값을 덮어쓴다
    rts                             ; 2:8BD5 ret

; ---- player_anim_drawn_in   원본 2:8BB0  (원본 파일 4BB0h)
; 지형에 끌려갈 때의 애니메이션. 파괴: AF, DE, HL. 호출: player_st3_drawn_in의 첫 단계.
z_player_anim_drawn_in:
    ldx #<(d_anim_drawn_in)         ; 2:8BB0 ld hl,anim_drawn_in                점점 작아지는 것으로 보이는 프레임 목록 (추정)
    stx zL0
    ldx #>(d_anim_drawn_in)
    stx zH0
    jsr z_player_anim_tick          ; 2:8BB3 call player_anim_tick
    beq r2_8BB6                     ; 2:8BB6 ret nz                             프레임이 바뀌지 않았으면 끝
    rts
r2_8BB6:
    ldx #<(d_anim_drawn_in_time)    ; 2:8BB7 ld hl,anim_drawn_in_time           프레임별 지속 틱
    stx zL0
    ldx #>(d_anim_drawn_in_time)
    stx zH0
    bra z_L_8BCA                    ; 2:8BBA jp L_8BCA

; ---- player_anim_jump   원본 2:8BBD  (원본 파일 4BBDh)
; 점프 애니메이션. 파괴: AF, DE, HL. 호출: player_jump_st1_airborne.
z_player_anim_jump:
    ldx #<(d_anim_jump)             ; 2:8BBD ld hl,anim_jump
    stx zL0
    ldx #>(d_anim_jump)
    stx zH0
    jsr z_player_anim_tick          ; 2:8BC0 call player_anim_tick
    beq r2_8BC3                     ; 2:8BC3 ret nz                             프레임이 바뀌지 않았으면 끝
    rts
r2_8BC3:
    ldx #<(d_anim_jump_time)        ; 2:8BC4 ld hl,anim_jump_time               프레임별 지속 틱
    stx zL0
    ldx #>(d_anim_jump_time)
    stx zH0
    bra z_L_8BCA                    ; 2:8BC7 jp L_8BCA

; ---- player_clear_jump_height   원본 2:8BD6  (원본 파일 4BD6h)
; 점프 높이와 높이 속도를 0으로 한다. 파괴: HL.
; 호출: player_state_dispatch(점프가 아닐 때마다), 점프의 공중 단계가 끝날 때.
z_player_clear_jump_height:
    stz zL0                         ; 2:8BD6 ld hl,00000h
    stz zH0
    ldx zL0                         ; 2:8BD9 ld (g_player_height16),hl          높이 (8.8)
    stx g_player_height16
    ldx zH0
    stx g_player_height16+1
    ldx zL0                         ; 2:8BDC ld (g_player_vz),hl                높이 속도 (8.8)
    stx g_player_vz
    ldx zH0
    stx g_player_vz+1
    rts                             ; 2:8BDF ret

; ---- player_update_screen_pos   원본 2:8BE0  (원본 파일 4BE0h)
; 화면에 그릴 좌표를 계산하고, 점프 중이면 그림자 좌표도 계산한다.
; 파괴: AF, HL. 호출: player_update(상태 3은 제외), player_st3_drawn_in.
z_player_update_screen_pos:
    jsr z_player_calc_draw_pos      ; 2:8BE0 call player_calc_draw_pos          그릴 x와 y
    lda g_player_state              ; 2:8BE3 ld a,(g_player_state)
    cmp #$01                        ; 2:8BE6 cp 001h                            상태 1 = 점프
    bne r2_8BE8                     ; 2:8BE8 call z,player_calc_shadow_pos      점프일 때만 그림자
    jsr z_player_calc_shadow_pos
r2_8BE8:
    rts                             ; 2:8BEB ret

; ---- player_calc_draw_pos   원본 2:8BEC  (원본 파일 4BECh)
; 그릴 좌표를 구한다: x는 그대로, y는 지면의 y에서 점프 높이를 뺀 값.
; y가 0 아래로 내려가면 F1h로 두어 화면 밖에 숨긴다. 파괴: AF, HL.
z_player_calc_draw_pos:
    ldx #<g_player_x                ; 2:8BEC ld hl,g_player_x
    stx zL0
    ldx #>g_player_x
    stx zH0
    lda (zHL0)                      ; 2:8BEF ld a,(hl)
    sta g_player_draw_x             ; 2:8BF0 ld (g_player_draw_x),a             그릴 x
    inc zL0                         ; 2:8BF3 inc hl
    bne m2_8BF3
    inc zH0
m2_8BF3:
    inc zL0                         ; 2:8BF4 inc hl
    bne m2_8BF4
    inc zH0
m2_8BF4:
    lda (zHL0)                      ; 2:8BF5 ld a,(hl)                          지면의 y
    inc zL0                         ; 2:8BF6 inc hl
    bne m2_8BF6
    inc zH0
m2_8BF6:
    inc zL0                         ; 2:8BF7 inc hl
    bne m2_8BF7
    inc zH0
m2_8BF7:
    sec                             ; 2:8BF8 sub (hl)                           y - 높이 정수부 (HL = g_player_height)
    sbc (zHL0)
    sta g_player_draw_y             ; 2:8BF9 ld (g_player_draw_y),a
    bcs n2_8BFCa                    ; 2:8BFC rra                                뺄셈의 빌림을 bit7로 옮긴다
    sec
    bra n2_8BFCb
n2_8BFCa: clc
n2_8BFCb:
    ror a
    eor (zHL0)                      ; 2:8BFD xor (hl)                           높이가 음수일 때는 빌림의 뜻이 반대
    bmi r2_8BFE                     ; 2:8BFE ret p                              정상 범위면 끝
    rts
r2_8BFE:
    lda #$F1                        ; 2:8BFF ld a,0f1h                          위쪽 밖으로 나감: 화면에 안 보이는 y
    sta g_player_draw_y             ; 2:8C01 ld (g_player_draw_y),a
    rts                             ; 2:8C04 ret

; ---- player_calc_shadow_pos   원본 2:8C05  (원본 파일 4C05h)
; 그림자 좌표에 지면의 x, y를 복사한다(높이는 빼지 않는다). 파괴: A, HL. 점프 중에만 불린다.
z_player_calc_shadow_pos:
    ldx #<g_player_x                ; 2:8C05 ld hl,g_player_x                   그림자는 지면 좌표를 쓴다
    stx zL0
    ldx #>g_player_x
    stx zH0
    lda (zHL0)                      ; 2:8C08 ld a,(hl)
    sta g_player_shadow_x           ; 2:8C09 ld (g_player_shadow_x),a           그림자 x
    inc zL0                         ; 2:8C0C inc hl
    bne m2_8C0C
    inc zH0
m2_8C0C:
    inc zL0                         ; 2:8C0D inc hl
    bne m2_8C0D
    inc zH0
m2_8C0D:
    lda (zHL0)                      ; 2:8C0E ld a,(hl)                          지면의 y
                                    ; 2:8C0F ld hl,g_player_draw_x              이 HL은 쓰이지 않는다
    sta g_player_shadow_y           ; 2:8C12 ld (g_player_shadow_y),a           그림자 y
    rts                             ; 2:8C15 ret

; ---- player_build_sprites   원본 2:8C16  (원본 파일 4C16h)
; 플레이어 몸 스프라이트 4장(6~9번)과 그림자(31번)의 속성과 색을 버퍼에 만든다.
; 색은 보통 프레임 기록에서 읽고, 무적이나 몸통 공격으로 점멸하는 틱에는 단색으로 바꾼다.
; 파괴: AF, BC, DE, HL, 보조 BC와 HL. 호출: player_update.
z_player_build_sprites:
    ldx #<(d_tbl_player_frame_ptr)  ; 2:8C16 ld hl,tbl_player_frame_ptr         프레임별 기록 포인터 표
    stx zL0
    ldx #>(d_tbl_player_frame_ptr)
    stx zH0
    jsr z_player_copy_frame_attr    ; 2:8C19 call player_copy_frame_attr        속성 16바이트 복사. HL = 프레임 기록
    lda g_player_state              ; 2:8C1C ld a,(g_player_state)
    cmp #$02                        ; 2:8C1F cp 002h                            사망 상태인가
    beq z_L_8C2F                    ; 2:8C21 jr z,L_8C2F                        사망 중에는 점멸하지 않는다
    lda g_player_blink_inv          ; 2:8C23 ld a,(g_player_blink_inv)          무적 점멸 (0 또는 2)
                                    ; 2:8C26 or a
    bne z_L_8C34                    ; 2:8C27 jr nz,L_8C34
    lda g_player_blink_ram          ; 2:8C29 ld a,(g_player_blink_ram)          몸통 공격 점멸 (0 또는 2)
                                    ; 2:8C2C or a
    bne z_L_8C39                    ; 2:8C2D jr nz,L_8C39
z_L_8C2F:
    jsr z_player_fill_sprite_colors ; 2:8C2F call player_fill_sprite_colors     프레임 기록의 색 사용
    bra z_L_8C3F                    ; 2:8C32 jr L_8C3F
z_L_8C34:
    ldx #<(d_player_flash_colours_alt) ; 2:8C34 ld hl,player_flash_colours_alt     무적 점멸: 네 장 모두 색 0
    stx zL0
    ldx #>(d_player_flash_colours_alt)
    stx zH0
    bra z_L_8C3C                    ; 2:8C37 jr L_8C3C
z_L_8C39:
    ldx #<(d_player_flash_colours)  ; 2:8C39 ld hl,player_flash_colours         몸통 공격 점멸: 네 장 모두 색 0Ah
    stx zL0
    ldx #>(d_player_flash_colours)
    stx zH0
z_L_8C3C:
    jsr z_player_fill_sprite_colors ; 2:8C3C call player_fill_sprite_colors
z_L_8C3F:
    jsr z_player_fill_shadow_color  ; 2:8C3F call player_fill_shadow_color      그림자 색은 점프와 관계없이 늘 채운다
    jsr z_player_offset_sprites_by_pos ; 2:8C42 call player_offset_sprites_by_pos  상대 좌표에 그릴 좌표를 더한다
    lda g_player_state              ; 2:8C45 ld a,(g_player_state)
    cmp #$01                        ; 2:8C48 cp 001h                            상태 1 = 점프
    beq z_L_8C65                    ; 2:8C4A jp z,L_8C65                        점프 중이면 그림자를 보인다
    bra z_L_8C7B                    ; 2:8C4D jp L_8C7B                          아니면 그림자를 숨긴다

; 점프 그림자를 31번 스프라이트로 놓는다. 파괴: A, F.
z_L_8C65:
    lda g_player_shadow_x           ; 2:8C65 ld a,(g_player_shadow_x)
    clc                             ; 2:8C68 add a,0f8h                         x - 8: 16픽셀 그림의 가운데 맞춤
    adc #$F8
    sta g_sprite_attrs_31_x         ; 2:8C6A ld (g_sprite_attrs_31_x),a
    lda g_player_shadow_y           ; 2:8C6D ld a,(g_player_shadow_y)
    clc                             ; 2:8C70 add a,0f1h                         지면의 y - 0Fh
    adc #$F1
    sta g_sprite_attrs_31           ; 2:8C72 ld (g_sprite_attrs_31),a
    lda #$10                        ; 2:8C75 ld a,010h                          그림자 패턴 번호
    sta g_sprite_attrs_31_pat       ; 2:8C77 ld (g_sprite_attrs_31_pat),a
    rts                             ; 2:8C7A ret

; 점프가 아닐 때 31번 스프라이트를 화면 밖(y = E0h)으로 치운다. 파괴: A.
z_L_8C7B:
    lda #$E0                        ; 2:8C7B ld a,0e0h                          화면 아래쪽 밖
    sta g_sprite_attrs_31_x         ; 2:8C7D ld (g_sprite_attrs_31_x),a
    sta g_sprite_attrs_31           ; 2:8C80 ld (g_sprite_attrs_31),a
    rts                             ; 2:8C83 ret

; ---- player_copy_frame_attr   원본 2:8C50  (원본 파일 4C50h)
; 현재 프레임의 스프라이트 기록 16바이트를 속성 버퍼 E618h(6~9번 스프라이트)로 복사한다.
; 입력: HL = 포인터 표. 출력: HL = 프레임 기록. 파괴: AF, BC, DE.
; g_sprite_attrs_player라는 이름과 달리 이 자리는 플레이어의 몸이다. 플레이어 탄은 E600h~E617h를 쓴다.
z_player_copy_frame_attr:
    lda g_player_anim_frame         ; 2:8C50 ld a,(g_player_anim_frame)         프레임 (4의 배수, bit0 = 전송 표시)
    lsr a                           ; 2:8C53 rrca                               두 번 돌려 4로 나눔 = 프레임 번호
    lsr a                           ; 2:8C54 rrca
    and #$3F                        ; 2:8C55 and 03fh                           회전으로 올라온 하위 비트를 지움
    jsr z_read_word_table_hl        ; 2:8C57 call read_word_table_hl            HL = 프레임 기록
    ldx zH0                         ; 2:8C5A push hl
    phx
    ldx zL0
    phx
    ldx #<$0010                     ; 2:8C5B ld bc,00010h                       4장 x {y, x, 패턴, 색}
    stx zC0
    stz zB0
    ldx #<g_sprite_attrs_player     ; 2:8C5E ld de,g_sprite_attrs_player        6번 스프라이트의 속성 자리
    stx zE0
    ldx #>g_sprite_attrs_player
    stx zD0
    jsr n_ldir0                     ; 2:8C61 ldir                               y와 x는 아직 상대값
    plx                             ; 2:8C63 pop hl                             색을 채울 때 다시 쓴다
    stx zL0
    plx
    stx zH0
    rts                             ; 2:8C64 ret

; ---- player_fill_sprite_colors   원본 2:8C84  (원본 파일 4C84h)
; 스프라이트 4장의 색 줄(각 16바이트)을 E460h부터 채운다. 한 장은 16줄 모두 같은 색이다.
; 입력: HL = 4바이트 간격 기록. +3, +7, +11, +15의 색을 읽는다. 파괴: AF, BC, DE, HL, 보조 B와 HL.
z_player_fill_sprite_colors:
    inc zL0                         ; 2:8C84 inc hl                             기록의 색 바이트(+3)로
    bne m2_8C84
    inc zH0
m2_8C84:
    inc zL0                         ; 2:8C85 inc hl
    bne m2_8C85
    inc zH0
m2_8C85:
    inc zL0                         ; 2:8C86 inc hl
    bne m2_8C86
    inc zH0
m2_8C86:
; [이식] 플레이어 몸 네 장의 색. 줄마다 쓰는 대신 한 장에 한 바이트씩 넣는다.
;        원본 2:8C87~8C9C: ld de,00004h / ld b,004h / exx / ld hl,0e460h / exx / ld a,(hl) … 모두 14개
    ldx #<$0004                     ; 2:8C87 ld de,00004h
    stx zE0
    stz zD0
    ldx #$04                        ; 2:8C87 ld b,004h
    stx zB0
                                    ; 2:8C87 exx
    ldx #<$3E86                     ; 2:8C87 ld hl,0e686h
    stx zL1
    ldx #>$3E86
    stx zH1
                                    ; 2:8C87 exx
z_P_8C91:
    lda (zHL0)                      ; 2:8C87 ld a,(hl)
                                    ; 2:8C87 exx
    sta (zHL1)                      ; 2:8C87 ld (hl),a
    inc zL1                         ; 2:8C87 inc l
                                    ; 2:8C87 exx
    clc                             ; 2:8C87 add hl,de
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    dec zB0                         ; 2:8C87 djnz P_8C91
    bne z_P_8C91
    rts                             ; 2:8C9D ret

; ---- player_fill_shadow_color   원본 2:8C9E  (원본 파일 4C9Eh)
; 31번 스프라이트(그림자)의 색 줄 16바이트를 0Fh로 채운다. 파괴: AF, B, HL.
; [이식] 점프 그림자의 색. 한 바이트만 넣는다.
;        원본 2:8C9E~8CA8: ld hl,0e5f0h / ld a,00fh / ld b,010h / ld (hl),a / inc hl / djnz L_8CA5
z_player_fill_shadow_color:
    lda #$0F                        ; 2:8C9E ld a,00fh
    sta $3E9F                       ; 2:8C9E ld (0e69fh),a
    rts                             ; 2:8CA9 ret

; ---- player_offset_sprites_by_pos   원본 2:8CAA  (원본 파일 4CAAh)
; 속성 버퍼의 플레이어 4장에 그릴 y와 x를 더해 상대 좌표를 화면 좌표로 바꾼다.
; 파괴: AF, B, DE, HL. 호출: player_build_sprites.
z_player_offset_sprites_by_pos:
    ldx #<g_sprite_attrs_player     ; 2:8CAA ld hl,g_sprite_attrs_player
    stx zL0
    ldx #>g_sprite_attrs_player
    stx zH0
    lda g_player_draw_y             ; 2:8CAD ld a,(g_player_draw_y)
    sta zE0                         ; 2:8CB0 ld e,a                             E = 그릴 y
    lda g_player_draw_x             ; 2:8CB1 ld a,(g_player_draw_x)
    sta zD0                         ; 2:8CB4 ld d,a                             D = 그릴 x
    ldx #$04                        ; 2:8CB5 ld b,004h                          4장
    stx zB0
z_L_8CB7:
    lda zE0                         ; 2:8CB7 ld a,e
    clc                             ; 2:8CB8 add a,(hl)                         상대 y + 그릴 y
    adc (zHL0)
    sta (zHL0)                      ; 2:8CB9 ld (hl),a
    inc zL0                         ; 2:8CBA inc l
    lda zD0                         ; 2:8CBB ld a,d                             다음은 x
    clc                             ; 2:8CBC add a,(hl)                         상대 x + 그릴 x
    adc (zHL0)
    sta (zHL0)                      ; 2:8CBD ld (hl),a
    inc zL0                         ; 2:8CBE inc l                              패턴과 색 바이트는 건너뜀
    inc zL0                         ; 2:8CBF inc l
    inc zL0                         ; 2:8CC0 inc l
    dec zB0                         ; 2:8CC1 djnz L_8CB7                        네 장 반복
    bne z_L_8CB7
    rts                             ; 2:8CC3 ret
