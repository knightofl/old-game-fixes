; =============================================================================================
; 분기표에서 불리는 루틴 3: 객체 B 나머지(가면, 조각상, 기둥 등), 편대 출현, 공용 적
; game/main.s가 읽는 조각. 줄 끝 주석 = 원본 뱅크:주소, 원본 Z80 명령, 설명. 읽는 법은 README.md.
; =============================================================================================

.segment "ZCODE"

; ---- objB_upd_15   원본 2:9577  (원본 파일 5577h)
; 객체 B 종류 15(새 조각상)의 매 틱 처리. 닿으면 메시지를 띄우고, 창이 닫힌 뒤 작은 적을 모두 터뜨린다.
; 입력: IX = 객체 B. 호출: 뱅크 1 enemyB_update의 표. 상태(+01h)에 따라 아래 표로 갈라진다.
z_objB_upd_15:
    jsr z_objB_flush_pending_parts  ; 2:9577 call objB_flush_pending_parts      아직 화면에 그리지 못한 부품을 처리
    bcc r2_957A                     ; 2:957A ret c                              그릴 부품이 있었으면 이번 틱은 끝
    rts
r2_957A:
    ldy #$01                        ; 2:957B ld a,(ix+001h)                     +01h: 상태
    lda (zIX),y
    asl a                           ; 2:957E call jump_inline_table             바로 뒤의 주소표로 분기
    tax
    jmp (t_2_957E,x)

; ---- objB_statue_st0_wait_touch   원본 2:9587  (원본 파일 5587h)
; 조각상 상태 0: 플레이어가 닿을 때까지 기다린다.
; 접촉 비트는 점프 높이가 2 미만이고 무적 타이머가 0일 때만 선다(뱅크 1 7D4Ah).
z_objB_statue_st0_wait_touch:
    ldy #$55                        ; 2:9587 bit 2,(ix+055h)                    +55h: 판정 결과. bit2 = 플레이어 접촉
    lda (zIX),y
    and #$04
    bne r2_958B                     ; 2:958B ret z
    rts
r2_958B:

; 다음 상태로 넘어간다. 상태 1의 끝에서도 이리 온다.
z_L_958C:
    ldy #$01                        ; 2:958C inc (ix+001h)                      상태 + 1
    lda (zIX),y
    inc a
    sta (zIX),y
    rts                             ; 2:958F ret

; ---- objB_statue_st1_show_message   원본 2:9590  (원본 파일 5590h)
; 조각상 상태 1: 메시지 번호를 정하고 게임 상태를 12h(메시지 창)로 바꾼다. 이미 본 메시지면 조각상만 없앤다.
; 번호 = (g_stage-1)*8 + (+41h). 표시 여부 표는 CD00h부터이며 엔딩의 g_ending_step과 같은 주소를 쓴다.
; 파괴: AF, BC, DE, HL
z_objB_statue_st1_show_message:
    lda g_player_state              ; 2:9590 ld a,(g_player_state)              0 걷기, 1 점프, 2 사망
    cmp #$02                        ; 2:9593 cp 002h                            사망 중이면 메시지를 띄우지 않고 기다림
    bne r2_9595                     ; 2:9595 ret z
    rts
r2_9595:
    ldy #$41                        ; 2:9596 ld a,(ix+041h)                     +41h: 배치 인자의 하위 3비트 (0~7)
    lda (zIX),y
    sta zC0                         ; 2:9599 ld c,a
    lda g_stage                     ; 2:959A ld a,(g_stage)                     스테이지 번호 1~6
    dec a                           ; 2:959D dec a
    asl a                           ; 2:959E add a,a                            스테이지마다 8개
    asl a                           ; 2:959F add a,a
    asl a                           ; 2:95A0 add a,a
    clc                             ; 2:95A1 add a,c                            A = 메시지 번호
    adc zC0
    ldx #<g_ending_step             ; 2:95A2 ld hl,g_ending_step                플레이 중에는 메시지 표시 여부 표
    stx zL0
    ldx #>g_ending_step
    stx zH0
    pha                             ; 2:95A5 push af
    php
    jsr z_add_hl_a                  ; 2:95A6 call add_hl_a
    ply                             ; 2:95A9 pop af
    pla
    sax                             ; 2:95AA bit 0,(hl)                         bit0 = 1이면 이미 본 메시지
    lda (zHL0)
    bit #$01
    sax
    beq *+5                         ; 2:95AC jp nz,obj_b_free                   조각상만 제거
    jmp z_obj_b_free
    sax                             ; 2:95AF ld (hl),001h                       보았다고 표시
    lda #$01
    sta (zHL0)
    sax
    sta g_message_no                ; 2:95B1 ld (g_message_no),a                상태 12h가 읽을 메시지 번호
    ldx #$12                        ; 2:95B4 ld b,012h                          게임 상태 12h = 메시지 창
    stx zB0
    jsr z_set_state_from_b          ; 2:95B6 call set_state_from_b
    ldx #<g_ram_timer               ; 2:95B9 ld hl,g_ram_timer                  몸통 공격 타이머
    stx zL0
    ldx #>g_ram_timer
    stx zH0
    lda (zHL0)                      ; 2:95BC ld a,(hl)
                                    ; 2:95BD or a
    bne z_L_95C2                    ; 2:95BE jr nz,L_95C2                       이미 돌고 있으면 그대로 둠
    lda #$01                        ; 2:95C0 ld (hl),001h                       1로 만들어 잠깐 피격 판정을 피하게 함 (의도는 추정)
    sta (zHL0)
z_L_95C2:
    bra z_L_958C                    ; 2:95C2 jr L_958C                          조각상 상태 + 1

; ---- objB_statue_st2_remove_kill_enemies   원본 2:95C4  (원본 파일 55C4h)
; 조각상 상태 2: 메시지가 끝난 뒤 조각상을 해제하고 타입 1Bh 미만의 객체 A를 모두 폭발시킨다.
z_objB_statue_st2_remove_kill_enemies:
    jsr z_obj_b_free                ; 2:95C4 call obj_b_free                    객체 B 해제 (그려진 그림을 되돌리지는 않음)
    jmp z_kill_small_enemies        ; 2:95C7 jp kill_small_enemies              뱅크 3 AF5Ch

; ---- objB_init_15   원본 2:95CA  (원본 파일 55CAh)
; 객체 B 종류 15(새 조각상) 초기화. 호출: 뱅크 1 객체 B 초기화 표.
; 배치 인자: 상위 5비트 = X, 하위 3비트 = 스테이지 안의 메시지 번호. 파괴: AF, BC, DE, HL
z_objB_init_15:
    jsr z_obj_b_init_slot           ; 2:95CA call obj_b_init_slot               칸을 0으로 지우고 종류와 Y = F8h를 씀
    lda g_spawn_param               ; 2:95CD ld a,(g_spawn_param)               배치 목록의 인자
    sta zC0                         ; 2:95D0 ld c,a
    and #$F8                        ; 2:95D1 and 0f8h                           상위 5비트: 8픽셀 단위 X
    ldy #$05                        ; 2:95D3 ld (ix+005h),a                     +05h: 조각상의 X
    sta (zIX),y
    eor zC0                         ; 2:95D6 xor c                              하위 3비트만 남김
    ldy #$41                        ; 2:95D7 ld (ix+041h),a                     +41h: 메시지 번호
    sta (zIX),y
    ldy #$46                        ; 2:95DA ld (ix+046h),080h                  +46h bit7: 부품 0을 그려야 함
    lda #$80
    sta (zIX),y
    ldx #<(d_objB_part_rec_95F0)    ; 2:95DE ld de,objB_part_rec_95F0           조각상 그림 (폭 16, 높이 32)
    stx zE0
    ldx #>(d_objB_part_rec_95F0)
    stx zD0
    jsr z_obj_b_load_part           ; 2:95E1 call obj_b_load_part
    jsr z_obj_b_list_terminate      ; 2:95E4 call obj_b_list_terminate          부품 목록 끝 표시
    ldx #<(d_objB_hitbox_rec_95F7)  ; 2:95E7 ld de,objB_hitbox_rec_95F7         접촉 판정 상자
    stx zE0
    ldx #>(d_objB_hitbox_rec_95F7)
    stx zD0
    jsr z_obj_b_load_hitbox         ; 2:95EA call obj_b_load_hitbox
    jmp z_obj_b_list_terminate      ; 2:95ED jp obj_b_list_terminate            판정 상자 목록 끝 표시

; ---- objB_upd_12   원본 2:95FD  (원본 파일 55FDh)
; 객체 B 종류 12, 13, 14(입 벌린 얼굴, HP 3)의 매 틱 처리. 부수면 아이템을 준다. 세 종류가 함께 쓴다.
; 입력: IX = 객체 B. 호출: 뱅크 1 enemyB_update의 표.
; 지역 시작 때 해제되어도 돌아가지 않고 아래 처리를 한 번 더 거친다.
z_objB_upd_12:
    lda g_area_start_timer          ; 2:95FD ld a,(g_area_start_timer)          지역 시작 직후 2틱 동안 0이 아님
                                    ; 2:9600 or a
    beq r2_9601                     ; 2:9601 call nz,objB_face_despawn_if_near_at_start 시작 위치 가까이에 있으면 제거
    jsr z_objB_face_despawn_if_near_at_start
r2_9601:
    jsr z_objB_flush_pending_parts  ; 2:9604 call objB_flush_pending_parts      아직 그리지 못한 부품 처리
    bcc r2_9607                     ; 2:9607 ret c                              그릴 부품이 있었으면 이번 틱은 끝
    rts
r2_9607:
    ldy #$01                        ; 2:9608 ld a,(ix+001h)                     +01h: 상태
    lda (zIX),y
    asl a                           ; 2:960B call jump_inline_table             바로 뒤의 주소표로 분기
    tax
    jmp (t_2_960B,x)

; ---- objB_face_st0_wait_onscreen   원본 2:9616  (원본 파일 5616h)
; 얼굴 상태 0: Y가 08h~C7h에 들어오면 지형을 타일 0으로 덮고 상태 1로 간다.
z_objB_face_st0_wait_onscreen:
    ldy #$03                        ; 2:9616 ld a,(ix+003h)                     +03h: 화면에서의 Y
    lda (zIX),y
    sec                             ; 2:9619 sub 008h                           Y-8이 C0h 이상이면 아직 화면 가장자리
    sbc #$08
    cmp #$C0                        ; 2:961B cp 0c0h
    bcc r2_961D                     ; 2:961D ret nc
    rts
r2_961D:
    ldy #$38                        ; 2:961E set 7,(ix+038h)                    +38h bit7: 부품 3 처리 요청 (지형 링 버퍼에 타일 0)
    lda (zIX),y
    ora #$80
    sta (zIX),y
    jmp z_L_96A0                    ; 2:9622 jr L_96A0                          상태 + 1

; ---- objB_face_st1_attack_cycle   원본 2:962D  (원본 파일 562Dh)
; 얼굴 상태 1: 피해를 처리하고 대기 → 발사 준비 → 발사를 되풀이한다. +09h = 공격 단계(0~2), +06h = 타이머.
; 플레이어가 80h보다 멀면 새 공격을 시작하지 않는다. 발사하면 IX가 새 객체로 바뀐 채 돌아간다.
z_objB_face_st1_attack_cycle:
    jsr z_obj_b_face_take_damage    ; 2:962D call obj_b_face_take_damage        HP가 음수가 되면 상태가 2로 바뀜
    ldy #$09                        ; 2:9630 ld a,(ix+009h)                     +09h: 공격 단계
    lda (zIX),y
    dec a                           ; 2:9633 dec a
    beq z_L_964E                    ; 2:9634 jr z,L_964E                        단계 1: 대기 중
    bpl z_L_965E                    ; 2:9636 jp p,L_965E                        단계 2: 발사 직전
    jsr z_obj_b_face_player_within_80 ; 2:9639 call obj_b_face_player_within_80   단계 0: 가까이 왔는지 검사
    bcs r2_963C                     ; 2:963C ret nc                             멀면 아무것도 안 함
    rts
r2_963C:
    jsr z_rnd                       ; 2:963D call rnd
    lsr a                           ; 2:9640 rrca                               난수의 다른 비트를 쓰려고 회전
    lsr a                           ; 2:9641 rrca
    lsr a                           ; 2:9642 rrca
    and #$1F                        ; 2:9643 and 01fh
    clc                             ; 2:9645 add a,020h                         대기 시간 20h~3Fh틱
    adc #$20
    ldy #$06                        ; 2:9647 ld (ix+006h),a
    sta (zIX),y
    ldy #$09                        ; 2:964A inc (ix+009h)                      단계 1로
    lda (zIX),y
    inc a
    sta (zIX),y
    rts                             ; 2:964D ret

; 단계 1: 대기가 끝나면 발사 직전의 얼굴 그림으로 바꾼다.
z_L_964E:
    ldy #$06                        ; 2:964E dec (ix+006h)                      대기 시간 감소
    lda (zIX),y
    dec a
    sta (zIX),y
    beq r2_9651                     ; 2:9651 ret nz
    rts
r2_9651:
    lda #$07                        ; 2:9652 ld (ix+006h),007h                  발사까지 7틱
    sta (zIX),y
    ldy #$09                        ; 2:9656 inc (ix+009h)                      단계 2로
    lda (zIX),y
    inc a
    sta (zIX),y
    ldy #$46                        ; 2:9659 set 5,(ix+046h)                    +46h bit5: 부품 2(발사 직전 그림)를 그리게 함
    lda (zIX),y
    ora #$20
    sta (zIX),y
    rts                             ; 2:965D ret

; 단계 2: 7틱 뒤 평소 그림으로 되돌리고 타입 2Bh(흰 점 모양의 탄)를 (X+8, Y-8)에 만든다.
z_L_965E:
    ldy #$06                        ; 2:965E dec (ix+006h)                      발사까지 남은 틱 감소
    lda (zIX),y
    dec a
    sta (zIX),y
    beq r2_9661                     ; 2:9661 ret nz
    rts
r2_9661:
    ldy #$09                        ; 2:9662 ld (ix+009h),000h                  단계 0부터 다시
    cla
    sta (zIX),y
    ldy #$46                        ; 2:9666 set 6,(ix+046h)                    +46h bit6: 부품 1(평소 그림)을 그리게 함
    lda (zIX),y
    ora #$40
    sta (zIX),y
    ldx #$2B                        ; 2:966A ld c,02bh                          객체 A 타입 2Bh
    stx zC0
    jsr z_obj_b_get_pos_de          ; 2:966C call obj_b_get_pos_de
    lda zD0                         ; 2:966F ld a,d
    clc                             ; 2:9670 add a,008h                         X + 8: 얼굴의 가로 가운데
    adc #$08
    sta zD0                         ; 2:9672 ld d,a
    lda zE0                         ; 2:9673 ld a,e
    sec                             ; 2:9674 sub 008h                           Y - 8: 세로 가운데
    sbc #$08
    sta zE0                         ; 2:9676 ld e,a
    jmp z_object_a_alloc            ; 2:9677 jp object_a_alloc                  빈 칸이 없으면 그냥 돌아감

; ---- objB_face_st2_wait_redraw   원본 2:9697  (원본 파일 5697h)
; 얼굴 상태 2: 밀린 부품 처리가 없으면 부품 0을 요청해 저장해 둔 배경을 되돌린다.
z_objB_face_st2_wait_redraw:
    ldy #$46                        ; 2:9697 ld a,(ix+046h)                     +46h: 처리할 부품 비트
    lda (zIX),y
                                    ; 2:969A or a
    beq r2_969B                     ; 2:969B ret nz                             남아 있으면 기다림
    rts
r2_969B:
    ldy #$20                        ; 2:969C set 7,(ix+020h)                    부품 0은 배경을 저장한 뒤 방식 7(배경 복원)로 바뀌어 있다
    lda (zIX),y
    ora #$80
    sta (zIX),y

; 다음 상태로 넘어간다. 상태 0의 끝에서도 이리 온다.
z_L_96A0:
    ldy #$01                        ; 2:96A0 inc (ix+001h)                      상태 + 1
    lda (zIX),y
    inc a
    sta (zIX),y
    rts                             ; 2:96A3 ret

; ---- objB_face_st3_explode_reward   원본 2:96A4  (원본 파일 56A4h)
; 얼굴 상태 3: 폭발(타입 2Ch)을 만들고 보상을 준 뒤 사라진다. +41h = 보상 아이템 번호(0 = 없음).
; 폭발을 만들 빈 칸이 없으면 다음 틱에 다시 시도한다. +0Bh = 재시도 횟수(처음 4), 다 쓰면 폭발 없이 넘어간다.
; 이미 상한까지 가진 아이템이면 아이템 대신 타입 2Fh(점수 표시)를 띄운다. 어느 쪽이든 점수 2를 더한다.
z_objB_face_st3_explode_reward:
    ldx #$2C                        ; 2:96A4 ld c,02ch                          객체 A 타입 2Ch = 폭발
    stx zC0
                                    ; 2:96A6 ld b,000h                          object_a_alloc이 다시 0으로 만들므로 효과 없음
    jsr z_obj_b_get_pos_de          ; 2:96A8 call obj_b_get_pos_de
    lda zD0                         ; 2:96AB ld a,d
    clc                             ; 2:96AC add a,008h                         X + 8: 가로 가운데
    adc #$08
    sta zD0                         ; 2:96AE ld d,a
    ldx zIX+1                       ; 2:96AF push ix                            alloc이 IX를 새 객체로 바꾸므로 보관
    phx
    ldx zIX
    phx
    jsr z_object_a_alloc            ; 2:96B1 call object_a_alloc
    plx                             ; 2:96B4 pop ix
    stx zIX
    plx
    stx zIX+1
    ldy #$0B                        ; 2:96B6 ld a,(ix+00bh)                     +0Bh: 남은 재시도 횟수
    lda (zIX),y
                                    ; 2:96B9 or a
    beq z_L_96C5                    ; 2:96BA jr z,L_96C5                        다 썼으면 폭발 성공 여부를 보지 않음
    dec a                           ; 2:96BC dec a
    sta (zIX),y                     ; 2:96BD ld (ix+00bh),a
    lda g_alloc_ok                  ; 2:96C0 ld a,(g_alloc_ok)                  1 = 폭발 생성 성공
                                    ; 2:96C3 or a
    bne r2_96C4                     ; 2:96C4 ret z                              실패하면 다음 틱에 다시
    rts
r2_96C4:

; 보상을 고른다. DE = 아이템 자리(X, Y-10h).
z_L_96C5:
    ldy #$41                        ; 2:96C5 ld a,(ix+041h)                     +41h: 보상 아이템 번호
    lda (zIX),y
                                    ; 2:96C8 or a
    beq z_L_9706                    ; 2:96C9 jr z,L_9706                        0이면 보상 없음
    sta zA2                         ; 2:96CB ex af,af'                          아이템 번호를 A'에 보관
    ldy #$05                        ; 2:96CC ld a,(ix+005h)
    lda (zIX),y
    clc                             ; 2:96CF add a,000h                         0을 더하므로 효과 없음
    adc #$00
    sta zD0                         ; 2:96D1 ld d,a
    ldy #$03                        ; 2:96D2 ld a,(ix+003h)
    lda (zIX),y
    clc                             ; 2:96D5 add a,0f0h                         얼굴보다 10h 위
    adc #$F0
    sta zE0                         ; 2:96D7 ld e,a
    ldx zA2                         ; 2:96D8 ex af,af'                          A = 아이템 번호
    sta zA2
    txa
    cmp #$0B                        ; 2:96D9 cp 00bh                            0Bh = 스테이지 지도
    beq z_L_970E                    ; 2:96DB jr z,L_970E                        지도는 스테이지별 비트로 따로 검사
    sta zC0                         ; 2:96DD ld c,a
    ldx zD0                         ; 2:96DE push de
    phx
    ldx zE0
    phx
    ldx zB0                         ; 2:96DF push bc
    phx
    ldx zC0
    phx
    ldx zIX+1                       ; 2:96E0 push ix
    phx
    ldx zIX
    phx
    jsr z_item_check_limit          ; 2:96E2 call item_check_limit              carry = 아직 상한 미만
    plx                             ; 2:96E5 pop ix
    stx zIX
    plx
    stx zIX+1
    plx                             ; 2:96E7 pop bc
    stx zC0
    plx
    stx zB0
    plx                             ; 2:96E8 pop de
    stx zE0
    plx
    stx zD0
    lda zC0                         ; 2:96E9 ld a,c                             pop과 ld는 carry를 바꾸지 않음
    bcc z_L_9701                    ; 2:96EA jr nc,L_9701                       상한이면 점수 표시로

; 아이템을 놓고 마무리한다. A = 아이템 번호, DE = 위치.
z_L_96EC:
    ldx zIX+1                       ; 2:96EC push ix
    phx
    ldx zIX
    phx
    jsr z_item_spawn                ; 2:96EE call item_spawn                    아이템 객체 생성
    plx                             ; 2:96F1 pop ix
    stx zIX
    plx
    stx zIX+1
z_L_96F3:
    lda #$17                        ; 2:96F3 ld a,017h                          효과음 17h
    jsr sound_request_filtered      ; 2:96F5 call sound_request_filtered
    jsr z_obj_b_free                ; 2:96F8 call obj_b_free                    얼굴 해제
    ldx #<$0002                     ; 2:96FB ld hl,00002h                       점수 2
    stx zL0
    stz zH0
    jmp z_add_score                 ; 2:96FE jp add_score

; 이미 가진 아이템: 대신 점수 표시 객체를 띄운다.
z_L_9701:
    jsr z_spawn_score_popup         ; 2:9701 call spawn_score_popup             타입 2Fh, 위치 DE
    bra z_L_96F3                    ; 2:9704 jr L_96F3

; 보상 번호 0: 효과음만 내고 사라진다. 점수도 없다.
z_L_9706:
    lda #$12                        ; 2:9706 ld a,012h                          효과음 12h (폭발)
    jsr sound_request_filtered      ; 2:9708 call sound_request_filtered
    jmp z_obj_b_free                ; 2:970B jp obj_b_free

; 스테이지 지도(아이템 0Bh): 이 스테이지의 지도를 이미 얻었는지 비트로 본다.
z_L_970E:
    ldx #<g_stage_map_bits          ; 2:970E ld hl,g_stage_map_bits
    stx zL0
    ldx #>g_stage_map_bits
    stx zH0
    jsr z_test_bit_by_stage_number  ; 2:9711 call test_bit_by_stage_number      carry = 이 스테이지의 지도를 이미 얻음
                                    ; 2:9714 ld a,00bh                          아이템 번호를 되살림. ld는 carry를 바꾸지 않음
    bcs z_L_9701                    ; 2:9716 jr c,L_9701                        이미 있으면 점수 표시
    lda #$0B                        ; 2:9718 ld a,00bh
    bra z_L_96EC                    ; 2:971A jr L_96EC                          없으면 지도를 놓음

; ---- objB_init_12   원본 2:9731  (원본 파일 5731h)
; 객체 B 종류 12, 13, 14(입 벌린 얼굴) 초기화. 호출: 뱅크 1 객체 B 초기화 표(세 종류 공용).
; 배치 인자: 상위 니블 = X, 하위 니블 = 보상 아이템 번호. 종류 13, 14는 원본 그림의 X만 30h 다르다.
; 파괴: AF, BC, DE, HL
z_objB_init_12:
    jsr z_obj_b_init_slot           ; 2:9731 call obj_b_init_slot               칸을 0으로 지우고 종류와 Y = F8h를 씀
    lda g_spawn_param               ; 2:9734 ld a,(g_spawn_param)               배치 목록의 인자
    sta zC0                         ; 2:9737 ld c,a
    and #$F0                        ; 2:9738 and 0f0h
    ldy #$05                        ; 2:973A ld (ix+005h),a                     +05h: X (16픽셀 단위)
    sta (zIX),y
    eor zC0                         ; 2:973D xor c                              하위 니블만 남김
    ldy #$41                        ; 2:973E ld (ix+041h),a                     +41h: 보상 아이템 번호
    sta (zIX),y
    ldy #$43                        ; 2:9741 ld (ix+043h),003h                  +43h: 남은 HP
    lda #$03
    sta (zIX),y
    ldy #$0B                        ; 2:9745 ld (ix+00bh),004h                  +0Bh: 폭발 생성 재시도 횟수
    lda #$04
    sta (zIX),y
    ldy #$46                        ; 2:9749 ld (ix+046h),0c0h                  +46h: 부품 0(배경 저장)과 1(평소 그림)을 요청
    lda #$C0
    sta (zIX),y
    ldx #<(d_objB_part_rec_9788)    ; 2:974D ld de,objB_part_rec_9788           부품 0: 뒤의 배경을 저장
    stx zE0
    ldx #>(d_objB_part_rec_9788)
    stx zD0
    jsr z_obj_b_load_part           ; 2:9750 call obj_b_load_part
    ldx #<(d_objB_part_rec_978F)    ; 2:9753 ld de,objB_part_rec_978F           부품 1: 평소 얼굴
    stx zE0
    ldx #>(d_objB_part_rec_978F)
    stx zD0
    jsr z_obj_b_load_next_part      ; 2:9756 call obj_b_load_next_part
    ldx #<(d_objB_part_rec_9796)    ; 2:9759 ld de,objB_part_rec_9796           부품 2: 발사 직전 얼굴
    stx zE0
    ldx #>(d_objB_part_rec_9796)
    stx zD0
    jsr z_obj_b_load_next_part      ; 2:975C call obj_b_load_next_part
    ldx #<(d_objB_part_rec_979D)    ; 2:975F ld de,objB_part_rec_979D           부품 3: 지형을 타일 0으로 채우기
    stx zE0
    ldx #>(d_objB_part_rec_979D)
    stx zD0
    jsr z_obj_b_load_next_part      ; 2:9762 call obj_b_load_next_part
    jsr z_obj_b_list_terminate      ; 2:9765 call obj_b_list_terminate          부품 목록 끝 표시
    ldx #<(d_objB_hitbox_rec_97A4)  ; 2:9768 ld de,objB_hitbox_rec_97A4         접촉·피격 판정 상자
    stx zE0
    ldx #>(d_objB_hitbox_rec_97A4)
    stx zD0
    jsr z_obj_b_load_hitbox         ; 2:976B call obj_b_load_hitbox
    jsr z_obj_b_list_terminate      ; 2:976E call obj_b_list_terminate          판정 상자 목록 끝 표시
    lda (zIX)                       ; 2:9771 ld a,(ix+000h)                     +00h: 종류
    cmp #$0C                        ; 2:9774 cp 00ch                            종류 12는 기본 그림 그대로
    bne r2_9776                     ; 2:9776 ret z
    rts
r2_9776:
    ldy #$2E                        ; 2:9777 ld a,(ix+02eh)                     +2Eh: 부품 1의 원본 X
    lda (zIX),y
    clc                             ; 2:977A add a,030h                         종류 13, 14는 30h 오른쪽의 그림
    adc #$30
    sta (zIX),y                     ; 2:977C ld (ix+02eh),a
    ldy #$36                        ; 2:977F ld a,(ix+036h)                     +36h: 부품 2의 원본 X
    lda (zIX),y
    clc                             ; 2:9782 add a,030h
    adc #$30
    sta (zIX),y                     ; 2:9784 ld (ix+036h),a
    rts                             ; 2:9787 ret

; ---- objB_upd_08   원본 2:97AA  (원본 파일 57AAh)
; 객체 B 종류 8(뿔 달린 거대한 가면, HP 8)의 매 틱 처리.
; 입력: IX = 객체 B. 호출: 뱅크 1 enemyB_update의 표. 거리 때문에 해제되어도 아래 처리를 한 번 더 거친다.
z_objB_upd_08:
    lda g_area_start_timer          ; 2:97AA ld a,(g_area_start_timer)          지역 시작 직후 2틱 동안 0이 아님
                                    ; 2:97AD or a
    beq r2_97AE                     ; 2:97AE call nz,objB_despawn_if_near_at_start 시작 위치 가까이에 있으면 제거
    jsr z_objB_despawn_if_near_at_start
r2_97AE:
    jsr z_objB_flush_pending_parts  ; 2:97B1 call objB_flush_pending_parts      아직 그리지 못한 부품 처리
    bcc r2_97B4                     ; 2:97B4 ret c                              그릴 부품이 있었으면 이번 틱은 끝
    rts
r2_97B4:
    ldy #$01                        ; 2:97B5 ld a,(ix+001h)                     +01h: 상태
    lda (zIX),y
    asl a                           ; 2:97B8 call jump_inline_table             바로 뒤의 주소표로 분기
    tax
    jmp (t_2_97B8,x)

; ---- objB_mask_st0_track_and_fire   원본 2:97CD  (원본 파일 57CDh)
; 가면 상태 0: 피해와 눈동자를 처리하고 타입 2Ah를 3발씩 쏜다. +09h = 공격 단계(0~3), +17h = 원거리 공격 중.
; 거리 60h 안에서는 한 차례(3발)만 쏘고, 60h 밖으로 나가야 단계가 0으로 돌아간다.
z_objB_mask_st0_track_and_fire:
    jsr z_obj_b_mask_take_damage    ; 2:97CD call obj_b_mask_take_damage        HP가 음수가 되면 상태가 1로 바뀜
    jsr z_objB_mask_eyes_track      ; 2:97D0 call objB_mask_eyes_track          16틱에 한 번 눈동자 갱신
    jsr z_obj_b_mask_player_within_60 ; 2:97D3 call obj_b_mask_player_within_60   carry = 거리 60h 미만
    bcc z_L_97DA                    ; 2:97D6 jr nc,L_97DA
    bra z_L_9836                    ; 2:97D8 jr L_9836                          가까우면 공격 단계를 진행

; 멀리 있을 때: 매 틱 1/32 확률로 공격을 시작한다.
z_L_97DA:
    ldy #$17                        ; 2:97DA ld a,(ix+017h)                     +17h: 0이 아니면 시작한 공격을 계속
    lda (zIX),y
                                    ; 2:97DD and a
    bne z_L_9836                    ; 2:97DE jr nz,L_9836
    ldy #$09                        ; 2:97E0 ld (ix+009h),000h                  공격 단계 초기화
    cla
    sta (zIX),y
    jsr z_rnd                       ; 2:97E4 call rnd
    and #$1F                        ; 2:97E7 and 01fh                           32가지 중 0일 때만 시작
    stz zB0                         ; 2:97E9 ld b,000h
    bne z_L_97EE                    ; 2:97EB jr nz,L_97EE
    inc zB0                         ; 2:97ED inc b                              공격 시작
z_L_97EE:
    ldy #$17                        ; 2:97EE ld (ix+017h),b                     다음 틱부터 거리와 상관없이 진행
    lda zB0
    sta (zIX),y
    rts                             ; 2:97F1 ret

; 공격 단계별 처리. objB_mask_st0_track_and_fire에서 온다. 단계 0: 대기 시간을 정한다.
z_L_9836:
    ldy #$09                        ; 2:9836 ld a,(ix+009h)                     +09h: 공격 단계
    lda (zIX),y
    dec a                           ; 2:9839 dec a
    beq z_L_984C                    ; 2:983A jr z,L_984C                        단계 1: 대기 중
    dec a                           ; 2:983C dec a
    beq z_L_9858                    ; 2:983D jr z,L_9858                        단계 2: 발사 중
    bmi r2_983F                     ; 2:983F ret p                              단계 3: 발사를 끝냄, 아무것도 안 함
    rts
r2_983F:
    jsr z_rnd                       ; 2:9840 call rnd
    and #$1F                        ; 2:9843 and 01fh                           대기 0~1Fh틱 (0이면 256틱이 됨)
    ldy #$06                        ; 2:9845 ld (ix+006h),a                     +06h: 타이머
    sta (zIX),y
    ldy #$09                        ; 2:9848 inc (ix+009h)                      단계 1로
    lda (zIX),y
    inc a
    sta (zIX),y
    rts                             ; 2:984B ret

; 단계 1: 대기가 끝나면 31틱짜리 발사 단계로 간다.
z_L_984C:
    ldy #$06                        ; 2:984C dec (ix+006h)                      대기 시간 감소
    lda (zIX),y
    dec a
    sta (zIX),y
    beq r2_984F                     ; 2:984F ret nz
    rts
r2_984F:
    lda #$1F                        ; 2:9850 ld (ix+006h),01fh                  발사 단계의 길이
    sta (zIX),y
    ldy #$09                        ; 2:9854 inc (ix+009h)                      단계 2로
    lda (zIX),y
    inc a
    sta (zIX),y
    rts                             ; 2:9857 ret

; 단계 2: 타이머가 18h, 10h, 08h일 때 타입 2Ah를 (X+10h, Y-28h)에 하나씩 만든다.
z_L_9858:
    ldy #$06                        ; 2:9858 ld a,(ix+006h)
    lda (zIX),y
    and #$07                        ; 2:985B and 007h                           8의 배수인 틱에만 발사
    bne z_L_9873                    ; 2:985D jr nz,L_9873
    ldx #$2A                        ; 2:985F ld c,02ah                          객체 A 타입 2Ah
    stx zC0
    jsr z_obj_b_get_pos_de          ; 2:9861 call obj_b_get_pos_de
    lda zE0                         ; 2:9864 ld a,e
    sec                             ; 2:9865 sub 028h                           가면보다 28h 위
    sbc #$28
    sta zE0                         ; 2:9867 ld e,a
    lda zD0                         ; 2:9868 ld a,d
    clc                             ; 2:9869 add a,010h                         X + 10h: 가면의 가로 가운데
    adc #$10
    sta zD0                         ; 2:986B ld d,a
    ldx zIX+1                       ; 2:986C push ix                            alloc이 IX를 바꾸므로 보관
    phx
    ldx zIX
    phx
    jsr z_object_a_alloc            ; 2:986E call object_a_alloc
    plx                             ; 2:9871 pop ix
    stx zIX
    plx
    stx zIX+1

; 발사 단계의 타이머를 줄이고, 다 되면 단계 3으로 간다.
z_L_9873:
    ldy #$06                        ; 2:9873 dec (ix+006h)                      0이 되면 발사 끝
    lda (zIX),y
    dec a
    sta (zIX),y
    beq r2_9876                     ; 2:9876 ret nz
    rts
r2_9876:
    ldy #$09                        ; 2:9877 inc (ix+009h)                      단계 3으로
    lda (zIX),y
    inc a
    sta (zIX),y
    ldy #$17                        ; 2:987A ld (ix+017h),000h                  원거리 공격 표시 해제: 60h 밖이면 다시 추첨
    cla
    sta (zIX),y
    rts                             ; 2:987E ret

; ---- objB_mask_st1_break   원본 2:98C2  (원본 파일 58C2h)
; 가면 상태 1: 부서진 그림(부품 2)을 그리게 하고 효과음과 점수를 준다. 다음 틱의 상태 2에서 해제된다.
z_objB_mask_st1_break:
    ldy #$30                        ; 2:98C2 set 7,(ix+030h)                    +30h bit7: 부품 2를 그림
    lda (zIX),y
    ora #$80
    sta (zIX),y
    ldy #$01                        ; 2:98C6 inc (ix+001h)                      상태 2로
    lda (zIX),y
    inc a
    sta (zIX),y
    lda #$1A                        ; 2:98C9 ld a,01ah                          효과음 1Ah
    jsr sound_request_filtered      ; 2:98CB call sound_request_filtered
    ldx #<$0014                     ; 2:98CE ld hl,00014h                       점수 14h(20)
    stx zL0
    stz zH0
    jmp z_add_score                 ; 2:98D1 jp add_score

; ---- objB_init_08   원본 2:98D4  (원본 파일 58D4h)
; 객체 B 종류 8(거대한 가면) 초기화. 호출: 뱅크 1 객체 B 초기화 표.
; 배치 인자: 상위 니블 = X. 하위 니블은 +41h에 넣지만 가면 코드에는 읽는 곳이 없다. 파괴: AF, BC, DE, HL
z_objB_init_08:
    jsr z_obj_b_init_slot           ; 2:98D4 call obj_b_init_slot               칸을 0으로 지우고 종류와 Y = F8h를 씀
    lda g_spawn_param               ; 2:98D7 ld a,(g_spawn_param)               배치 목록의 인자
    sta zC0                         ; 2:98DA ld c,a
    and #$F0                        ; 2:98DB and 0f0h
    ldy #$05                        ; 2:98DD ld (ix+005h),a                     +05h: X (16픽셀 단위)
    sta (zIX),y
    eor zC0                         ; 2:98E0 xor c
    ldy #$41                        ; 2:98E1 ld (ix+041h),a                     +41h: 인자의 하위 니블
    sta (zIX),y
    ldy #$43                        ; 2:98E4 ld (ix+043h),008h                  +43h: 남은 HP
    lda #$08
    sta (zIX),y
    ldy #$46                        ; 2:98E8 ld (ix+046h),080h                  +46h bit7: 부품 0(가면 전체)을 요청
    lda #$80
    sta (zIX),y
    ldx #<(d_objB_part_rec_990A)    ; 2:98EC ld de,objB_part_rec_990A           부품 0: 가면
    stx zE0
    ldx #>(d_objB_part_rec_990A)
    stx zD0
    jsr z_obj_b_load_part           ; 2:98EF call obj_b_load_part
    ldx #<(d_objB_part_rec_9911)    ; 2:98F2 ld de,objB_part_rec_9911           부품 1: 눈동자
    stx zE0
    ldx #>(d_objB_part_rec_9911)
    stx zD0
    jsr z_obj_b_load_next_part      ; 2:98F5 call obj_b_load_next_part
    ldx #<(d_objB_part_rec_9918)    ; 2:98F8 ld de,objB_part_rec_9918           부품 2: 부서진 가면
    stx zE0
    ldx #>(d_objB_part_rec_9918)
    stx zD0
    jsr z_obj_b_load_next_part      ; 2:98FB call obj_b_load_next_part
    jsr z_obj_b_list_terminate      ; 2:98FE call obj_b_list_terminate          부품 목록 끝 표시
    ldx #<(d_objB_hitbox_rec_991F)  ; 2:9901 ld de,objB_hitbox_rec_991F         접촉·피격 판정 상자
    stx zE0
    ldx #>(d_objB_hitbox_rec_991F)
    stx zD0
    jsr z_obj_b_load_hitbox         ; 2:9904 call obj_b_load_hitbox
    jmp z_obj_b_list_terminate      ; 2:9907 jp obj_b_list_terminate            판정 상자 목록 끝 표시

; ---- objB_upd_10   원본 2:9925  (원본 파일 5925h)
; 객체 B 종류 10(숨은 영목 霊木)과 16(마음의 구슬 こころのたま)의 매 틱 처리.
; 같은 아이템을 이미 가졌으면 아무것도 하지 않고, 없으면 아래 objB_upd_11로 이어진다.
; 입력: IX = 객체 B. 호출: 뱅크 1 enemyB_update의 표.
z_objB_upd_10:
    ldy #$41                        ; 2:9925 ld a,(ix+041h)                     +41h: 아이템 번호 (영목 10h~, 구슬 24h~)
    lda (zIX),y
    dec a                           ; 2:9928 dec a                              보유 칸은 아이템 01h부터 시작
    ldx #<g_item_speed_lv           ; 2:9929 ld hl,g_item_speed_lv              아이템 보유 칸의 첫 주소
    stx zL0
    ldx #>g_item_speed_lv
    stx zH0
    asl a                           ; 2:992C add a,a                            칸마다 4바이트
    asl a                           ; 2:992D add a,a
    jsr z_add_hl_a                  ; 2:992E call add_hl_a
    lda (zHL0)                      ; 2:9931 ld a,(hl)                          보유 수
                                    ; 2:9932 or a
    beq r2_9933                     ; 2:9933 ret nz                             이미 가졌으면 나오지 않음
    rts
r2_9933:

; ---- objB_upd_11   원본 2:9934  (원본 파일 5934h)
; 객체 B 종류 11(보유 여부를 보지 않는 숨은 아이템)의 매 틱 처리. 한 틱 기다린 뒤 아이템을 놓고 사라진다.
; 입력: IX = 객체 B. 호출: 뱅크 1 enemyB_update의 표. 종류 10, 16도 위에서 이어져 온다.
z_objB_upd_11:
    jsr z_objB_flush_pending_parts  ; 2:9934 call objB_flush_pending_parts      부품이 화면에 들어올 때까지 처리를 미룸
    bcc r2_9937                     ; 2:9937 ret c                              그릴 부품이 있었으면 이번 틱은 끝
    rts
r2_9937:
    ldy #$01                        ; 2:9938 ld a,(ix+001h)                     +01h: 상태
    lda (zIX),y
    dec a                           ; 2:993B dec a
    beq z_L_9942                    ; 2:993C jr z,L_9942                        상태 1이면 아이템을 놓음
    lda (zIX),y                     ; 2:993E inc (ix+001h)                      상태 0: 한 틱 넘김
    inc a
    sta (zIX),y
    rts                             ; 2:9941 ret

; 아이템을 (X+8, Y-20h)에 놓는다. 이미 상한이면 item_spawn이 대신 점수 표시를 띄운다.
z_L_9942:
    ldy #$05                        ; 2:9942 ld a,(ix+005h)
    lda (zIX),y
    clc                             ; 2:9945 add a,008h                         가로로 8픽셀 오른쪽
    adc #$08
    sta zD0                         ; 2:9947 ld d,a
    ldy #$03                        ; 2:9948 ld a,(ix+003h)
    lda (zIX),y
    clc                             ; 2:994B add a,0e0h                         세로로 20h 위
    adc #$E0
    sta zE0                         ; 2:994D ld e,a
    ldy #$41                        ; 2:994E ld a,(ix+041h)                     +41h: 아이템 번호
    lda (zIX),y
    jsr z_item_spawn                ; 2:9951 call item_spawn
    jmp z_obj_b_free                ; 2:9954 jp obj_b_free                      객체 B 해제

; ---- objB_init_16   원본 2:9957  (원본 파일 5957h)
; 객체 B 종류 16(숨은 마음의 구슬) 초기화. 아이템 번호 = 24h + 인자의 하위 니블. 호출: 뱅크 1 객체 B 초기화 표.
z_objB_init_16:
    jsr z_objB_init_11              ; 2:9957 call objB_init_11                  종류 11과 같은 초기화
    ldy #$41                        ; 2:995A ld a,(ix+041h)
    lda (zIX),y
    clc                             ; 2:995D add a,024h                         마음의 구슬은 아이템 24h~28h
    adc #$24
    sta (zIX),y                     ; 2:995F ld (ix+041h),a
    ldy #$20                        ; 2:9962 ld (ix+020h),004h                  부품 0의 방식을 4(투명 복사)로: 32x32 그림을 함께 그림
    lda #$04
    sta (zIX),y
    rts                             ; 2:9966 ret

; ---- objB_init_10   원본 2:9967  (원본 파일 5967h)
; 객체 B 종류 10(숨은 영목) 초기화. 아이템 번호 = 10h + 인자의 하위 니블. 호출: 뱅크 1 객체 B 초기화 표.
z_objB_init_10:
    jsr z_objB_init_11              ; 2:9967 call objB_init_11                  종류 11과 같은 초기화
    ldy #$41                        ; 2:996A ld a,(ix+041h)
    lda (zIX),y
    clc                             ; 2:996D add a,010h                         영목은 아이템 10h부터
    adc #$10
    sta (zIX),y                     ; 2:996F ld (ix+041h),a
    ldy #$20                        ; 2:9972 ld (ix+020h),004h                  부품 0의 방식을 4(투명 복사)로: 32x32 그림을 함께 그림
    lda #$04
    sta (zIX),y
    rts                             ; 2:9976 ret

; ---- objB_init_11   원본 2:9977  (원본 파일 5977h)
; 객체 B 종류 11(숨은 아이템) 초기화. 호출: 뱅크 1 객체 B 초기화 표, 위의 종류 10과 16.
; 배치 인자: 상위 니블 = X, 하위 니블 = 아이템 번호. 파괴: AF, BC, DE, HL
z_objB_init_11:
    jsr z_obj_b_init_slot           ; 2:9977 call obj_b_init_slot               칸을 0으로 지우고 종류와 Y = F8h를 씀
    lda g_spawn_param               ; 2:997A ld a,(g_spawn_param)               배치 목록의 인자
    sta zC0                         ; 2:997D ld c,a
    and #$F0                        ; 2:997E and 0f0h
    ldy #$05                        ; 2:9980 ld (ix+005h),a                     +05h: X (16픽셀 단위)
    sta (zIX),y
    eor zC0                         ; 2:9983 xor c
    ldy #$41                        ; 2:9984 ld (ix+041h),a                     +41h: 아이템 번호
    sta (zIX),y
    ldy #$46                        ; 2:9987 ld (ix+046h),080h                  +46h bit7: 부품 0이 화면에 들어오기를 기다리게 함
    lda #$80
    sta (zIX),y
    ldx #<(d_objB_part_rec_9994)    ; 2:998B ld de,objB_part_rec_9994
    stx zE0
    ldx #>(d_objB_part_rec_9994)
    stx zD0
    jsr z_obj_b_load_part           ; 2:998E call obj_b_load_part
    jmp z_obj_b_list_terminate      ; 2:9991 jp obj_b_list_terminate            부품 목록 끝 표시

; ---- formation01_init_8_slots   원본 2:9AB7  (원본 파일 5AB7h)
; 편대 종류 1: 편대 슬롯 8개에 타입 02h를 한 마리씩, 표에 정한 자리로 예약한다.
; 입력: IX = 첫 빈 슬롯. 빈 슬롯이 모자라면 거기서 멈춘다. 파괴: AF, BC, DE, HL, IX
; 호출: 뱅크 1 formation_init_table. 인자(+06h)는 첫 슬롯에만 들어가고 나머지에는 예전 값이 남는다.
z_formation01_init_8_slots:
    ldx #$08                        ; 2:9AB7 ld b,008h                          B = 8부터 1까지: 위치 표의 색인
    stx zB0
z_L_9AB9:
    ldx zB0                         ; 2:9AB9 push bc
    phx
    ldx zC0
    phx
    jsr z_formation01_init_slot     ; 2:9ABA call formation01_init_slot         이 슬롯에 템플릿과 좌표를 넣음
    jsr z_formation_find_free_slot  ; 2:9ABD call formation_find_free_slot      HL = 다음 빈 슬롯
    php                             ; 2:9AC0 pop bc
    ply
    plx
    stx zC0
    plx
    stx zB0
    phy
    plp
    beq r2_9AC1                     ; 2:9AC1 ret nz                             빈 슬롯이 없으면 끝. pop은 Z를 바꾸지 않음
    rts
r2_9AC1:
    ldx zH0                         ; 2:9AC2 push hl                            다음 슬롯을 IX로
    phx
    ldx zL0
    phx
    plx                             ; 2:9AC3 pop ix
    stx zIX
    plx
    stx zIX+1
    dec zB0                         ; 2:9AC5 djnz L_9AB9
    bne z_L_9AB9
    rts                             ; 2:9AC7 ret

; ---- formation02_init   원본 2:9B73  (원본 파일 5B73h)
; 편대 종류 2(타입 03h 한 마리) 초기화. X는 배치 인자의 상위 니블에서 온다. 호출: 뱅크 1 formation_init_table.
z_formation02_init:
    ldx #<(d_formation02_template)  ; 2:9B73 ld hl,formation02_template         슬롯 템플릿
    stx zL0
    ldx #>(d_formation02_template)
    stx zH0
    bra z_formation_init_common     ; 2:9B76 jp formation_init_common           인자를 X와 드롭 번호로 나눔

; ---- formation03_init_at_player_x   원본 2:9C20  (원본 파일 5C20h)
; 편대 종류 3(타입 04h 한 마리) 초기화. X를 플레이어의 X로 한다. 입력: IX = 편대 슬롯. 파괴: AF, BC, DE, HL
; 호출: 뱅크 1 formation_init_table, 뱅크 3 AA59h(편대 종류 14).
z_formation03_init_at_player_x:
    ldx #<(d_formation03_template)  ; 2:9C20 ld hl,formation03_template         슬롯 템플릿
    stx zL0
    ldx #>(d_formation03_template)
    stx zH0
    jsr z_copy6_to_ix               ; 2:9C23 call copy6_to_ix
    lda g_player_x                  ; 2:9C26 ld a,(g_player_x)                  플레이어 X 정수부
    ldy #$05                        ; 2:9C29 ld (ix+005h),a                     +05h: 나올 때의 X
    sta (zIX),y
    rts                             ; 2:9C2C ret

; ---- formation04_init   원본 2:9D44  (원본 파일 5D44h)
; 편대 종류 4(타입 06h 두 마리) 초기화. 입력: IX = 편대 슬롯. 파괴: BC, DE, HL
; 배치 인자는 나누지 않고 +06h에 그대로 남는다. X는 objA_init_06이 정한다. 호출: 뱅크 1 formation_init_table.
z_formation04_init:
    ldx #<(d_formation04_template)  ; 2:9D44 ld hl,formation04_template
    stx zL0
    ldx #>(d_formation04_template)
    stx zH0
    jmp z_copy6_to_ix               ; 2:9D47 jp copy6_to_ix                     슬롯에 복사하고 돌아감

; ---- formation05_init   원본 2:9DE9  (원본 파일 5DE9h)
; 편대 종류 5(타입 07h 한 마리) 초기화. 아래 formation_init_common으로 이어진다. 호출: 뱅크 1 formation_init_table.
z_formation05_init:
    ldx #<(d_formation05_template)  ; 2:9DE9 ld hl,formation05_template         슬롯 템플릿
    stx zL0
    ldx #>(d_formation05_template)
    stx zH0

; ---- formation_init_common   원본 2:9DEC  (원본 파일 5DECh)
; 편대 슬롯의 공용 초기화. 템플릿을 복사하고 배치 인자를 X와 드롭 번호로 나눈다.
; 입력: IX = 편대 슬롯, HL = 템플릿, +06h = 배치 인자. 출력: +05h = 상위 니블*16 + 8, +06h = 하위 니블.
; 파괴: AF, BC, DE, HL. 호출: 편대 종류 2, 5, 6과 뱅크 3의 편대 초기화 다섯 곳.
z_formation_init_common:
    jsr z_copy6_to_ix               ; 2:9DEC call copy6_to_ix                   +00h~+05h만 덮으므로 +06h는 남는다
    ldy #$06                        ; 2:9DEF ld a,(ix+006h)                     배치 인자
    lda (zIX),y
    sta zB0                         ; 2:9DF2 ld b,a
    and #$F0                        ; 2:9DF3 and 0f0h                           상위 니블 = 16픽셀 단위 X
    clc                             ; 2:9DF5 add a,008h                         칸의 가운데로
    adc #$08
    ldy #$05                        ; 2:9DF7 ld (ix+005h),a
    sta (zIX),y
    lda zB0                         ; 2:9DFA ld a,b
    and #$0F                        ; 2:9DFB and 00fh                           하위 니블
    ldy #$06                        ; 2:9DFD ld (ix+006h),a                     생성될 객체의 +15h가 됨 (보통 쓰러뜨렸을 때의 아이템 번호)
    sta (zIX),y
    rts                             ; 2:9E00 ret

; ---- formation06_init   원본 2:9FEB  (원본 파일 5FEBh)
; 편대 종류 6(타입 0Ah 뱀 머리 한 마리) 초기화. X는 배치 인자의 상위 니블에서 온다. 호출: 뱅크 1 formation_init_table.
z_formation06_init:
    ldx #<(d_formation06_template)  ; 2:9FEB ld hl,formation06_template         슬롯 템플릿
    stx zL0
    ldx #>(d_formation06_template)
    stx zH0
    bra z_formation_init_common     ; 2:9FEE jp formation_init_common           인자를 X와 드롭 번호로 나눔

; ---- formation07_init_objA0C   원본 3:A10C  (원본 파일 610Ch)
; 편대 종류 7의 초기화: 타입 0Ch 하나를 예약한다. 뱅크 1 formation_init_table에서 온다.
; formation13_init_objA17도 이 루틴을 부른 뒤 타입만 17h로 바꾼다.
; 입력: IX = 편대 슬롯, IX+06h = 배치 자료의 바이트(상위 4비트 X, 하위 4비트 인자).
z_formation07_init_objA0C:
    ldx #<(d_formation_tpl_A112)    ; 3:A10C ld hl,formation_tpl_A112           타입 0Ch 틀
    stx zL0
    ldx #>(d_formation_tpl_A112)
    stx zH0
    bra z_formation_init_common     ; 3:A10F jp formation_init_common           X = 상위 4비트 + 8, 인자 = 하위 4비트

; ---- formation08_init_objA0D   원본 3:A312  (원본 파일 6312h)
; 편대 종류 8의 초기화: 타입 0Dh 하나를 예약한다. 입력: IX = 편대 슬롯. 호출: 뱅크 1 formation_init_table.
z_formation08_init_objA0D:
    ldx #<(d_formation_tpl_A318)    ; 3:A312 ld hl,formation_tpl_A318           타입 0Dh 틀
    stx zL0
    ldx #>(d_formation_tpl_A318)
    stx zH0
    bra z_formation_init_common     ; 3:A315 jp formation_init_common           X와 인자는 배치 자료의 바이트에서 나눔

; ---- formation09_init_objA0F   원본 3:A44B  (원본 파일 644Bh)
; 편대 종류 9의 초기화: 타입 0Fh 하나를 예약한다. 입력: IX = 편대 슬롯. 호출: 뱅크 1 formation_init_table.
z_formation09_init_objA0F:
    ldx #<(d_formation_tpl_A451)    ; 3:A44B ld hl,formation_tpl_A451           타입 0Fh 틀
    stx zL0
    ldx #>(d_formation_tpl_A451)
    stx zH0
    bra z_formation_init_common     ; 3:A44E jp formation_init_common

; ---- formation10_init_objA10_x4   원본 3:A5E1  (원본 파일 65E1h)
; 편대 종류 10의 초기화: 편대 슬롯을 쓰지 않고 타입 10h 네 개를 바로 가로로 늘어놓는다(간격 10h픽셀, Y = 0).
; 입력: IX = 편대 슬롯, IX+06h = 배치 자료의 바이트(여기서는 전체가 첫 X). 호출: 뱅크 1 formation_init_table.
z_formation10_init_objA10_x4:
    ldy #$06                        ; 3:A5E1 ld a,(ix+006h)                     첫 번째의 X
    lda (zIX),y
    sta zD0                         ; 3:A5E4 ld d,a
    stz zE0                         ; 3:A5E5 ld e,000h                          Y = 0 (화면 위 끝)
    ldx #$04                        ; 3:A5E7 ld b,004h                          4개
    stx zB0
z_L_A5E9:
    ldx zB0                         ; 3:A5E9 push bc
    phx
    ldx zC0
    phx
    ldx zD0                         ; 3:A5EA push de
    phx
    ldx zE0
    phx
    ldx #$10                        ; 3:A5EB ld c,010h                          타입 10h
    stx zC0
    jsr z_object_a_alloc            ; 3:A5ED call object_a_alloc                IX가 바뀌지만 이후 쓰지 않음
    plx                             ; 3:A5F0 pop de
    stx zE0
    plx
    stx zD0
    lda zD0                         ; 3:A5F1 ld a,d
    clc                             ; 3:A5F2 add a,010h                         다음은 16픽셀 오른쪽
    adc #$10
    sta zD0                         ; 3:A5F4 ld d,a
    plx                             ; 3:A5F5 pop bc
    stx zC0
    plx
    stx zB0
    dec zB0                         ; 3:A5F6 djnz L_A5E9                        빈 칸이 없어도 네 번 모두 시도
    bne z_L_A5E9
    rts                             ; 3:A5F8 ret

; ---- objA_init_08   원본 3:A5F9  (원본 파일 65F9h)
; 타입 08h의 초기화. 아무것도 하지 않는다. 쓰이지 않는 타입이다(스프라이트 수도 0).
z_objA_init_08:
    rts                             ; 3:A5F9 ret
z_objA_init_08_x:
    rts                             ; 3:A5F9 ret

; ---- objA_upd_08   원본 3:A5FA  (원본 파일 65FAh)
; 타입 08h의 매 틱 갱신. 아무것도 하지 않는다.
z_objA_upd_08:
    rts                             ; 3:A5FA ret

; ---- formation11_init_objA11   원본 3:A6AC  (원본 파일 66ACh)
; 편대 종류 11의 초기화: 타입 11h 하나를 예약한다. 입력: IX = 편대 슬롯. 호출: 뱅크 1 formation_init_table.
z_formation11_init_objA11:
    ldx #<(d_formation_tpl_A6B2)    ; 3:A6AC ld hl,formation_tpl_A6B2           타입 11h 틀
    stx zL0
    ldx #>(d_formation_tpl_A6B2)
    stx zH0
    jmp z_formation_init_common     ; 3:A6AF jp formation_init_common

; ---- formation12_init_objA15   원본 3:A919  (원본 파일 6919h)
; 편대 종류 12의 초기화: 타입 15h 하나를 예약한다. 입력: IX = 편대 슬롯. 호출: 뱅크 1 formation_init_table.
z_formation12_init_objA15:
    ldx #<(d_formation_tpl_A91F)    ; 3:A919 ld hl,formation_tpl_A91F           타입 15h 틀
    stx zL0
    ldx #>(d_formation_tpl_A91F)
    stx zH0
    jmp z_formation_init_common     ; 3:A91C jp formation_init_common

; ---- formation13_init_objA17   원본 3:A9E4  (원본 파일 69E4h)
; 편대 종류 13: 타입 17h 한 마리를 내보내는 편대 슬롯을 만든다.
; 입력: IX = 편대 슬롯(객체가 아님). 뱅크 1 formation_init_table에서 부른다.
z_formation13_init_objA17:
    jsr z_formation07_init_objA0C   ; 3:A9E4 call formation07_init_objA0C       타입 0Ch용 기록 6바이트로 슬롯을 채운다
    ldy #$03                        ; 3:A9E7 ld (ix+003h),017h                  슬롯 +03h: 타입만 17h로 바꾼다
    lda #$17
    sta (zIX),y
    rts                             ; 3:A9EB ret

; ---- formation14_init_objA18   원본 3:AA59  (원본 파일 6A59h)
; 편대 종류 14: 플레이어의 X에서 타입 18h 하나를 내보내는 편대 슬롯을 만든다.
; 입력: IX = 편대 슬롯. 뱅크 1 formation_init_table에서 부른다.
z_formation14_init_objA18:
    jsr z_formation03_init_at_player_x ; 3:AA59 call formation03_init_at_player_x  타입 04h용 기록 + X = 플레이어 X
    ldy #$03                        ; 3:AA5C ld (ix+003h),018h                  슬롯 +03h: 타입을 18h로 바꾼다
    lda #$18
    sta (zIX),y
    rts                             ; 3:AA60 ret

; ---- formation15_init_objA19   원본 3:AA61  (원본 파일 6A61h)
; 편대 종류 15: 플레이어의 반대쪽 절반에서 타입 19h 하나를 내보내는 편대 슬롯을 만든다.
; 입력: IX = 편대 슬롯. 파괴: AF, B, HL 등. 호출: 뱅크 1 formation_init_table, 아래 formation16_init_objA1A.
z_formation15_init_objA19:
    ldx #<(d_formation_tpl_AA76)    ; 3:AA61 ld hl,formation_tpl_AA76           타입 19h의 슬롯 기록
    stx zL0
    ldx #>(d_formation_tpl_AA76)
    stx zH0
    jsr z_copy6_to_ix               ; 3:AA64 call copy6_to_ix
    lda g_player_x                  ; 3:AA67 ld a,(g_player_x)
    cmp #$80                        ; 3:AA6A cp 080h                            플레이어가 화면 오른쪽 절반인가
    ldx #$40                        ; 3:AA6C ld b,040h                          플레이어가 오른쪽이면 왼쪽(40h)에서 출현
    stx zB0
    bcs z_L_AA72                    ; 3:AA6E jr nc,L_AA72
    ldx #$C0                        ; 3:AA70 ld b,0c0h                          플레이어가 왼쪽이면 오른쪽(C0h)에서 출현
    stx zB0
z_L_AA72:
    ldy #$05                        ; 3:AA72 ld (ix+005h),b                     슬롯 +05h: 출현 X
    lda zB0
    sta (zIX),y
    rts                             ; 3:AA75 ret

; ---- formation16_init_objA1A   원본 3:AA7C  (원본 파일 6A7Ch)
; 편대 종류 16: 플레이어의 반대쪽 절반에서 타입 1Ah 하나를 내보내는 편대 슬롯을 만든다.
; 입력: IX = 편대 슬롯. 뱅크 1 formation_init_table에서 부른다.
z_formation16_init_objA1A:
    jsr z_formation15_init_objA19   ; 3:AA7C call formation15_init_objA19       타입 19h와 같은 방법으로 X를 정한다
    ldy #$03                        ; 3:AA7F ld (ix+003h),01ah                  슬롯 +03h: 타입을 1Ah로 바꾼다
    lda #$1A
    sta (zIX),y
    rts                             ; 3:AA83 ret

; ---- objA_init_18   원본 3:AA84  (원본 파일 6A84h)
; 타입 18h의 초기화: 다가오며 타입 30h를 떨어뜨리는 적. 붉은 병사로 보이며 스테이지 5에 나온다.
; 입력: IX = 객체. 투하 간격은 15h - g_rank틱으로, 타입 19h·1Ah의 사격 간격보다 짧다.
z_objA_init_18:
    jsr z_free_if_near_after_column_change ; 3:AA84 call free_if_near_after_column_change 열을 옮긴 직후 플레이어 근처면 해제 (아래는 계속 실행)
    ldy #$1A                        ; 3:AA87 ld (ix+01ah),000h                  +1Ah: 종류 구분 0 = 타입 18h
    cla
    sta (zIX),y
    ldx #<(d_objA18_param)          ; 3:AA8B ld hl,objA18_param
    stx zL0
    ldx #>(d_objA18_param)
    stx zH0
    jsr z_obj_a18_init_common       ; 3:AA8E call obj_a18_init_common           이동값, 상자, 타이머 공통 설정
    lda g_rank                      ; 3:AA91 ld a,(g_rank)
    sta zB0                         ; 3:AA94 ld b,a
    lda #$15                        ; 3:AA95 ld a,015h                          투하 간격 = 21 - 랭크
    sec                             ; 3:AA97 sub b
    sbc zB0
    ldy #$1B                        ; 3:AA98 ld (ix+01bh),a                     +1Bh: 공격 간격 (공통 설정값을 덮어씀)
    sta (zIX),y
    ldy #$19                        ; 3:AA9B ld (ix+019h),a                     +19h: 공격까지 남은 틱
    sta (zIX),y
    rts                             ; 3:AA9E ret

; ---- objA_init_19   원본 3:AAAA  (원본 파일 6AAAh)
; 타입 19h의 초기화: 다가오며 총을 쏘는 적. 무장한 해골로 보이며 스테이지 4, 5에 나온다.
; 입력: IX = 객체. 끝나면 아래 obj_a18_init_common으로 이어진다.
z_objA_init_19:
    ldy #$1A                        ; 3:AAAA ld (ix+01ah),001h                  +1Ah: 종류 구분 1 = 타입 19h
    lda #$01
    sta (zIX),y
    ldx #<(d_objA19_param)          ; 3:AAAE ld hl,objA19_param                 그림만 타입 18h와 다름
    stx zL0
    ldx #>(d_objA19_param)
    stx zH0

; ---- obj_a18_init_common   원본 3:AAB1  (원본 파일 6AB1h)
; 타입 18h, 19h, 1Ah의 공통 초기화. 이동값과 상자를 넣고, 랭크에 따라 공격 간격과 이동 시간을 정한다.
; 입력: IX = 객체, HL = 이동값 11바이트. 파괴: AF, BC, DE, HL, AF'.
z_obj_a18_init_common:
    jsr z_obj_load_motion_template  ; 3:AAB1 call obj_load_motion_template      HL의 11바이트를 +07h~+11h에 복사
    ldx #<(d_objA18_box)            ; 3:AAB4 ld hl,objA18_box
    stx zL0
    ldx #>(d_objA18_box)
    stx zH0
    jsr z_obj_set_hitbox            ; 3:AAB7 call obj_set_hitbox                판정 종류도 0(플레이어와 탄)으로 둔다
    lda g_rank                      ; 3:AABA ld a,(g_rank)
    sta zB0                         ; 3:AABD ld b,a
    lda #$1A                        ; 3:AABE ld a,01ah                          공격 간격 = 26 - 랭크
    sec                             ; 3:AAC0 sub b
    sbc zB0
    ldy #$1B                        ; 3:AAC1 ld (ix+01bh),a                     +1Bh: 공격 간격
    sta (zIX),y
    ldy #$19                        ; 3:AAC4 ld (ix+019h),a                     +19h: 공격까지 남은 틱
    sta (zIX),y
    lda zB0                         ; 3:AAC7 ld a,b
    lsr a                           ; 3:AAC8 srl a                              랭크 / 4
    lsr a                           ; 3:AACA srl a
    sta zB0                         ; 3:AACC ld b,a
    lda #$09                        ; 3:AACD ld a,009h                          가속·감속 시간 = 9 - 랭크/4틱
    sec                             ; 3:AACF sub b
    sbc zB0
    ldy #$18                        ; 3:AAD0 ld (ix+018h),a                     +18h: 가속 시간의 기준값
    sta (zIX),y
    ldy #$17                        ; 3:AAD3 ld (ix+017h),a                     +17h: 현재 상태의 남은 틱
    sta (zIX),y
    rts                             ; 3:AAD6 ret

; ---- objA_upd_18   원본 3:AB03  (원본 파일 6B03h)
; 타입 18h와 19h의 갱신: 벽과 추적을 처리하고 상태별로 분기한다.
; 상태 0에서 가속하며 내려오고, 1에서 감속해 멈추고, 2에서 48틱 서서 공격한 뒤 0으로 돌아간다. 입력: IX = 객체.
z_objA_upd_18:
    jsr z_walker_wall_chase         ; 3:AB03 call walker_wall_chase             벽 반전. 타입 18h는 X 속도도 플레이어 쪽으로 정한다
    jsr z_obj_a_follow_scroll_get_state ; 3:AB06 call obj_a_follow_scroll_get_state 스크롤을 따라가고 A = 상태
    asl a                           ; 3:AB09 call jump_inline_table             상태 0~2: AB12 AB24 AB3B (타입 18h, 19h 공용)
    tax
    jmp (t_3_AB09,x)

; ---- walker_st0_accel_down   원본 3:AB12  (원본 파일 6B12h)
; 상태 0: Y 가속으로 아래쪽 속도를 붙인다. 시간이 되면 가속을 뒤집어 감속 상태로 넘긴다.
; 이름의 sway와 달리 위아래로 흔들리지 않는다. 가속과 감속을 합쳐 한 번 내려오는 동작이다.
z_walker_st0_accel_down:
    jsr z_walker_anim               ; 3:AB12 call walker_anim
    ldy #$17                        ; 3:AB15 dec (ix+017h)                      +17h: 남은 가속 시간
    lda (zIX),y
    dec a
    sta (zIX),y
    beq r3_AB18                     ; 3:AB18 ret nz
    rts
r3_AB18:
    jsr z_neg_ay                    ; 3:AB19 call neg_ay                        이제부터 감속
    ldy #$18                        ; 3:AB1C ld a,(ix+018h)                     감속 시간도 가속 시간과 같음
    lda (zIX),y
    ldy #$17                        ; 3:AB1F ld (ix+017h),a
    sta (zIX),y
    bra z_L_AB81                    ; 3:AB22 jr L_AB81                          상태 1로

; ---- walker_st1_decel_then_stop   원본 3:AB24  (원본 파일 6B24h)
; 상태 1: 감속한다. 시간이 되면 이동과 가속을 멈추고 48틱 동안 서 있는 상태로 넘긴다.
z_walker_st1_decel_then_stop:
    jsr z_walker_anim               ; 3:AB24 call walker_anim
    ldy #$17                        ; 3:AB27 dec (ix+017h)                      남은 감속 시간
    lda (zIX),y
    dec a
    sta (zIX),y
    beq r3_AB2A                     ; 3:AB2A ret nz
    rts
r3_AB2A:
    lda #$30                        ; 3:AB2B ld (ix+017h),030h                  서 있는 시간 48틱
    sta (zIX),y
    cla                             ; 3:AB2F xor a
    ldy #$06                        ; 3:AB30 ld (ix+006h),a                     +06h = 0: 속도를 좌표에 더하지 않음
    sta (zIX),y
    ldy #$0B                        ; 3:AB33 ld (ix+00bh),a                     +0Bh = 0: 가속하지 않음
    sta (zIX),y
    jsr z_neg_ay                    ; 3:AB36 call neg_ay                        다음 전진을 위해 가속을 다시 아래쪽으로
    bra z_L_AB81                    ; 3:AB39 jr L_AB81                          상태 2로

; ---- walker_st2_stand_attack   원본 3:AB3B  (원본 파일 6B3Bh)
; 상태 2: 48틱 서서 공격한다. 끝나면 이동을 다시 켜고 상태 0으로 돌아간다.
z_walker_st2_stand_attack:
    jsr z_walker_attack_timer       ; 3:AB3B call walker_attack_timer           간격마다 투하(18h) 또는 사격(19h)
    ldy #$17                        ; 3:AB3E dec (ix+017h)                      남은 정지 시간
    lda (zIX),y
    dec a
    sta (zIX),y
    beq r3_AB41                     ; 3:AB41 ret nz
    rts
r3_AB41:
    lda #$01                        ; 3:AB42 ld a,001h
    ldy #$06                        ; 3:AB44 ld (ix+006h),a                     속도 사용
    sta (zIX),y
    ldy #$0B                        ; 3:AB47 ld (ix+00bh),a                     가속 사용
    sta (zIX),y
    ldy #$18                        ; 3:AB4A ld a,(ix+018h)
    lda (zIX),y
    ldy #$17                        ; 3:AB4D ld (ix+017h),a                     다시 가속 시간만큼 센다
    sta (zIX),y
    jsr z_obj_a19_rush_toward_player_x ; 3:AB50 call obj_a19_rush_toward_player_x  타입 19h는 X 속도를 플레이어 쪽 4픽셀로
    ldy #$01                        ; 3:AB53 ld (ix+001h),000h                  상태 0으로
    cla
    sta (zIX),y
    rts                             ; 3:AB57 ret
z_L_AB81:
    ldy #$01                        ; 3:AB81 inc (ix+001h)                      다음 상태로 (공용 꼬리)
    lda (zIX),y
    inc a
    sta (zIX),y
    rts                             ; 3:AB84 ret

; ---- objA_init_2F   원본 3:AC4E  (원본 파일 6C4Eh)
; 타입 2Fh의 초기화: 아이템이 이미 한도일 때 아이템 대신 나오는 점수 표시. 숫자 그림으로 보인다.
; 입력: IX = 객체. item_spawn(뱅크 1)이 만든다. 점수는 나오는 순간 더한다.
z_objA_init_2F:
    ldx #<(d_objA2F_box)            ; 3:AC4E ld hl,objA2F_box                   크기 0인 상자
    stx zL0
    ldx #>(d_objA2F_box)
    stx zH0
    jsr z_obj_set_hitbox            ; 3:AC51 call obj_set_hitbox                판정 종류는 0이지만 크기가 없다
    ldx #<(d_objA2F_param)          ; 3:AC54 ld hl,objA2F_param
    stx zL0
    ldx #>(d_objA2F_param)
    stx zH0
    jsr z_obj_load_motion_template  ; 3:AC57 call obj_load_motion_template      위로 1픽셀씩, 8틱
    ldx #<$000A                     ; 3:AC5A ld hl,0000ah                       점수 +10
    stx zL0
    stz zH0
    jmp z_add_score                 ; 3:AC5D jp add_score

; ---- objA_upd_2F   원본 3:AC6F  (원본 파일 6C6Fh)
; 타입 2Fh의 갱신: 8틱 동안 떠오르고(상태 0), 멈춰서 24틱 더 보인 뒤(상태 1) 사라진다. 입력: IX = 객체.
z_objA_upd_2F:
    ldy #$01                        ; 3:AC6F ld a,(ix+001h)                     +01h: 상태
    lda (zIX),y
    dec a                           ; 3:AC72 dec a
    beq z_L_AC85                    ; 3:AC73 jr z,L_AC85                        상태 1이면 정지 표시로
    ldy #$11                        ; 3:AC75 dec (ix+011h)                      +11h: 떠오르는 남은 틱
    lda (zIX),y
    dec a
    sta (zIX),y
    beq r3_AC78                     ; 3:AC78 ret nz
    rts
r3_AC78:
    ldy #$01                        ; 3:AC79 inc (ix+001h)                      상태 1로
    lda (zIX),y
    inc a
    sta (zIX),y
    ldy #$06                        ; 3:AC7C ld (ix+006h),000h                  이동 정지
    cla
    sta (zIX),y
    ldy #$11                        ; 3:AC80 ld (ix+011h),018h                  24틱 더 표시
    lda #$18
    sta (zIX),y
    rts                             ; 3:AC84 ret
z_L_AC85:
    jsr z_scroll_follow_y           ; 3:AC85 call scroll_follow_y               멈춘 뒤에는 배경과 함께 움직임
    ldy #$11                        ; 3:AC88 dec (ix+011h)                      표시 남은 틱
    lda (zIX),y
    dec a
    sta (zIX),y
    beq r3_AC8B                     ; 3:AC8B ret nz
    rts
r3_AC8B:
    jmp z_obj_free                  ; 3:AC8C jp obj_free

; ---- objA_init_2D   원본 3:AC8F  (원본 파일 6C8Fh)
; 타입 2Dh(아이템 06h, 자원 +10)와 2Eh(아이템 08h, 자원 +1)의 공용 초기화. 붉은 깃털로 보인다.
; 입력: IX = 객체. 점수 10점/1점은 주웠을 때가 아니라 나오는 순간 더한다.
z_objA_init_2D:
    lda g_cheat_big_pickups         ; 3:AC8F ld a,(g_cheat_big_pickups)         큰 깃털 치트 (init_2D, init_2E 공용)
                                    ; 3:AC92 or a
    beq z_L_AC99                    ; 3:AC93 jr z,L_AC99
    lda #$2D                        ; 3:AC95 ld (ix+000h),02dh                  치트면 2Eh도 2Dh(+10)로 바꾼다
    sta (zIX)
z_L_AC99:
    ldx #<(d_objA2D_box)            ; 3:AC99 ld hl,objA2D_box
    stx zL0
    ldx #>(d_objA2D_box)
    stx zH0
    jsr z_obj_set_hitbox            ; 3:AC9C call obj_set_hitbox
    ldy #$17                        ; 3:AC9F ld (ix+017h),000h                  +17h: 버튼 누른 횟수 (읽는 코드를 찾지 못함)
    cla
    sta (zIX),y
    ldy #$74                        ; 3:ACA3 ld (ix+074h),001h                  +74h = 1: 탄과만 판정. 줍기는 갱신 루틴이 직접 검사
    lda #$01
    sta (zIX),y
    lda (zIX)                       ; 3:ACA7 ld a,(ix+000h)
    cmp #$2D                        ; 3:ACAA cp 02dh                            큰 깃털인가
    php                             ; 3:ACAC ld hl,0000ah                       큰 깃털은 점수 10 (플래그는 그대로)
    ldx #<$000A
    stx zL0
    stz zH0
    plp
    beq z_L_ACB4                    ; 3:ACAF jr z,L_ACB4
    ldx #<$0001                     ; 3:ACB1 ld hl,00001h                       작은 깃털은 점수 1
    stx zL0
    stz zH0
z_L_ACB4:
    jsr z_add_score                 ; 3:ACB4 call add_score                     줍기 전에 미리 점수를 준다
    ldx #<(d_objA2D_param)          ; 3:ACB7 ld hl,objA2D_param
    stx zL0
    ldx #>(d_objA2D_param)
    stx zH0
    jsr z_obj_load_motion_template  ; 3:ACBA call obj_load_motion_template      좌우로 흔들리며 내려오는 이동값
    ldy #$05                        ; 3:ACBD ld a,(ix+005h)
    lda (zIX),y
    cmp #$80                        ; 3:ACC0 cp 080h                            왼쪽 절반에서 나왔으면 오른쪽으로 출발
    bcs r3_ACC2                     ; 3:ACC2 ret c
    rts
r3_ACC2:
    jmp z_neg_vx                    ; 3:ACC3 jp neg_vx                          오른쪽 절반이면 왼쪽으로 출발

; ---- objA_upd_2D   원본 3:ACD5  (원본 파일 6CD5h)
; 타입 2Dh/2Eh의 갱신: 좌우로 흔들리게 하고, 플레이어와 닿으면 자원을 준다. 입력: IX = 객체.
; 큰 깃털만 색이 깜박인다. 닿았는지는 L_ACFB에서 검사한다.
z_objA_upd_2D:
    lda (zIX)                       ; 3:ACD5 ld a,(ix+000h)                     타입 (upd_2D, upd_2E 공용)
    cmp #$2D                        ; 3:ACD8 cp 02dh
    php                             ; 3:ACDA ld b,004h                          4틱마다 색 교대
    ldx #$04
    stx zB0
    plp
    php                             ; 3:ACDC ld de,objA2D_colour                색 0Ch 한 바이트
    ldx #<(d_objA2D_colour)
    stx zE0
    ldx #>(d_objA2D_colour)
    stx zD0
    plp
    bne r3_ACDF                     ; 3:ACDF call z,anim_colors                 큰 깃털(2Dh)만 깜박임
    jsr z_anim_colors
r3_ACDF:
    jsr z_obj_a2d_count_fire_presses ; 3:ACE2 call obj_a2d_count_fire_presses    버튼 A를 누른 횟수를 센다
    jsr z_obj_a2d_oscillate_x       ; 3:ACE5 call obj_a2d_oscillate_x           X 속도와 위치 조정
    lda g_player_state              ; 3:ACE8 ld a,(g_player_state)
    cmp #$02                        ; 3:ACEB cp 002h                            플레이어 사망 중이면 줍지 못함
    bne r3_ACED                     ; 3:ACED ret z
    rts
r3_ACED:
    bra z_L_ACFB                    ; 3:ACEE jr L_ACFB

; 깃털과 플레이어가 닿았는지 검사하고, 닿았으면 g_powerup_currency에 10 또는 1을 더한다(상한 200).
; 입력: IX = 객체. objA_upd_2D에서 이어진다. 사각형 검사는 부호 없는 비교 한 번으로 양쪽 끝을 본다.
z_L_ACFB:
    lda g_player_draw_x             ; 3:ACFB ld a,(g_player_draw_x)             화면에 그려진 플레이어 X
    ldy #$05                        ; 3:ACFE sub (ix+005h)
    sec
    sbc (zIX),y
    clc                             ; 3:AD01 add a,00ch
    adc #$0C
    cmp #$18                        ; 3:AD03 cp 018h                            X 차이(플레이어 - 깃털)가 -12~+11인가
    bcc r3_AD05                     ; 3:AD05 ret nc
    rts
r3_AD05:
    lda g_player_draw_y             ; 3:AD06 ld a,(g_player_draw_y)             점프 높이를 뺀, 화면에 그려진 Y
    clc                             ; 3:AD09 add a,008h
    adc #$08
    ldy #$03                        ; 3:AD0B sub (ix+003h)
    sec
    sbc (zIX),y
    cmp #$20                        ; 3:AD0E cp 020h                            Y 차이(플레이어 - 깃털)가 -8~+23인가
    bcc r3_AD10                     ; 3:AD10 ret nc
    rts
r3_AD10:
    lda (zIX)                       ; 3:AD11 ld a,(ix+000h)
    cmp #$2D                        ; 3:AD14 cp 02dh                            큰 깃털인가
    php                             ; 3:AD16 ld a,001h                          작은 깃털은 자원 +1
    lda #$01
    plp
    bne z_L_AD1C                    ; 3:AD18 jr nz,L_AD1C
    lda #$0A                        ; 3:AD1A ld a,00ah                          큰 깃털은 자원 +10
z_L_AD1C:
    ldx #<g_powerup_currency        ; 3:AD1C ld hl,g_powerup_currency
    stx zL0
    ldx #>g_powerup_currency
    stx zH0
    clc                             ; 3:AD1F add a,(hl)                         가진 자원에 더한다
    adc (zHL0)
    ldx #$C8                        ; 3:AD20 ld d,0c8h                          상한 C8h = 200
    stx zD0
    cmp zD0                         ; 3:AD22 cp d
    bcc z_L_AD26                    ; 3:AD23 jr c,L_AD26                        상한 미만이면 그대로
    lda zD0                         ; 3:AD25 ld a,d
z_L_AD26:
    sta (zHL0)                      ; 3:AD26 ld (hl),a
    lda (zIX)                       ; 3:AD27 ld a,(ix+000h)
    cmp #$2D                        ; 3:AD2A cp 02dh
    php                             ; 3:AD2C ld a,020h                          큰 깃털 획득음 20h
    lda #$20
    plp
    beq z_L_AD32                    ; 3:AD2E jr z,L_AD32
    lda #$1F                        ; 3:AD30 ld a,01fh                          작은 깃털 획득음 1Fh
z_L_AD32:
    jsr sound_request_filtered      ; 3:AD32 call sound_request_filtered
    jmp z_obj_free                  ; 3:AD35 jp obj_free                        주운 깃털 제거

; ---- objA_init_34   원본 3:AF1D  (원본 파일 6F1Dh)
; 타입 34h의 초기화: 보스 3의 짝 객체(플레이어와 부딪치는 몸통 상자). 입력: IX = 객체.
; 타입 34h~39h는 상자만 다르고, 보스 본체가 매 틱 자기 좌표를 바로 앞 칸인 짝 객체에 복사한다.
z_objA_init_34:
    ldx #<(d_objA3x_box_1)          ; 3:AF1D ld hl,objA3x_box_1                 보스 3의 몸통 상자
    stx zL0
    ldx #>(d_objA3x_box_1)
    stx zH0
    bra z_L_AF39                    ; 3:AF20 jr L_AF39

; ---- objA_init_35   원본 3:AF22  (원본 파일 6F22h)
; 타입 35h의 초기화: 보스 2의 짝 객체.
z_objA_init_35:
    ldx #<(d_objA3x_box_2)          ; 3:AF22 ld hl,objA3x_box_2                 보스 2의 몸통 상자
    stx zL0
    ldx #>(d_objA3x_box_2)
    stx zH0
    bra z_L_AF39                    ; 3:AF25 jr L_AF39

; ---- objA_init_36   원본 3:AF27  (원본 파일 6F27h)
; 타입 36h의 초기화: 보스 4의 짝 객체.
z_objA_init_36:
    ldx #<(d_objA3x_box_3)          ; 3:AF27 ld hl,objA3x_box_3                 보스 4의 몸통 상자
    stx zL0
    ldx #>(d_objA3x_box_3)
    stx zH0
    bra z_L_AF39                    ; 3:AF2A jr L_AF39

; ---- objA_init_37   원본 3:AF2C  (원본 파일 6F2Ch)
; 타입 37h의 초기화: 보스 5의 짝 객체.
z_objA_init_37:
    ldx #<(d_objA3x_box_4)          ; 3:AF2C ld hl,objA3x_box_4                 보스 5의 몸통 상자
    stx zL0
    ldx #>(d_objA3x_box_4)
    stx zH0
    bra z_L_AF39                    ; 3:AF2F jr L_AF39

; ---- objA_init_38   원본 3:AF31  (원본 파일 6F31h)
; 타입 38h의 초기화: 보스 6의 짝 객체.
z_objA_init_38:
    ldx #<(d_objA3x_box_5)          ; 3:AF31 ld hl,objA3x_box_5                 보스 6의 몸통 상자
    stx zL0
    ldx #>(d_objA3x_box_5)
    stx zH0
    bra z_L_AF39                    ; 3:AF34 jr L_AF39

; ---- objA_init_39   원본 3:AF36  (원본 파일 6F36h)
; 타입 39h의 초기화: 보스 1의 짝 객체. 끝의 L_AF39는 34h~39h가 같이 쓴다.
z_objA_init_39:
    ldx #<(d_objA3x_box_0)          ; 3:AF36 ld hl,objA3x_box_0                 보스 1의 몸통 상자
    stx zL0
    ldx #>(d_objA3x_box_0)
    stx zH0
z_L_AF39:
    ldy #$06                        ; 3:AF39 ld (ix+006h),000h                  스스로는 움직이지 않음
    cla
    sta (zIX),y
    ldy #$10                        ; 3:AF3D ld (ix+010h),037h                  +10h: 그림 37h
    lda #$37
    sta (zIX),y
    jmp z_obj_set_hitbox_kind3      ; 3:AF41 jp obj_set_hitbox_kind3            처음에는 판정 없음. 등장이 끝나면 플레이어와만 판정

; ---- kill_small_enemies   원본 3:AF5C  (원본 파일 6F5Ch)
; 화면의 일반 적(타입 01h~1Ah)을 모두 폭발로 바꾼다. 점수와 아이템은 주지 않는다. 파괴: AF, BC, DE, HL, IX.
; 호출: 뱅크 2 95C7h(조각상 메시지를 본 뒤).
z_kill_small_enemies:
    ldx #<g_enemyA                  ; 3:AF5C ld hl,g_enemyA                     객체 A 10칸
    stx zL0
    ldx #>g_enemyA
    stx zH0
    ldx #$0A                        ; 3:AF5F ld b,00ah
    stx zB0
z_L_AF61:
    lda (zHL0)                      ; 3:AF61 ld a,(hl)                          +00h: 타입
                                    ; 3:AF62 and a
    beq z_L_AF73                    ; 3:AF63 jr z,L_AF73                        빈 칸은 건너뜀
    cmp #$1B                        ; 3:AF65 cp 01bh                            1Bh 이상(보스, 탄, 깃털 등)은 그대로 둔다
    bcs z_L_AF73                    ; 3:AF67 jr nc,L_AF73
    ldx zB0                         ; 3:AF69 push bc
    phx
    ldx zC0
    phx
    ldx zH0                         ; 3:AF6A push hl
    phx
    ldx zL0
    phx
    ldx zH0                         ; 3:AF6B push hl
    phx
    ldx zL0
    phx
    plx                             ; 3:AF6C pop ix                             IX = 이 칸
    stx zIX
    plx
    stx zIX+1
    jsr z_obj_turn_into_explosion   ; 3:AF6E call obj_turn_into_explosion       타입 2Ch로 바꾼다
    plx                             ; 3:AF71 pop hl
    stx zL0
    plx
    stx zH0
    plx                             ; 3:AF72 pop bc
    stx zC0
    plx
    stx zB0
z_L_AF73:
    ldx #<$0080                     ; 3:AF73 ld de,00080h                       칸 간격 80h바이트
    stx zE0
    stz zD0
    clc                             ; 3:AF76 add hl,de
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    dec zB0                         ; 3:AF77 djnz L_AF61
    bne z_L_AF61
    rts                             ; 3:AF79 ret

; ---- burst_8way   원본 3:B625  (원본 파일 7625h)
; IX 객체를 지우고 그 자리에서 적 탄을 8방향으로 쏜다.
; 입력: IX = 터질 객체. 적 탄의 빈 칸이 4개 미만이면 아무것도 하지 않는다. 파괴: A, BC, DE, HL, F
; 호출: 뱅크 2 9EA8h, 그리고 objA_upd_23 (B605h에서 분기하거나 위에서 이어짐).
; 빈 칸은 4개만 확인하고 8발을 요청하므로 실제로 나가는 수는 8보다 적을 수 있다.
z_burst_8way:
    ldx #<g_enemy_shots             ; 3:B625 ld hl,g_enemy_shots
    stx zL0
    ldx #>g_enemy_shots
    stx zH0
    ldx #<$0080                     ; 3:B628 ld de,00080h                       적 탄 한 칸의 크기 80h
    stx zE0
    stz zD0
    ldx #<$0804                     ; 3:B62B ld bc,00804h                       B = 칸 8개, C = 필요한 빈 칸 4개
    stx zC0
    ldx #>$0804
    stx zB0
    cla                             ; 3:B62E xor a
z_L_B62F:
    cmp (zHL0)                      ; 3:B62F cp (hl)                            0이면 빈 칸
    bne z_L_B635                    ; 3:B630 jr nz,L_B635
    dec zC0                         ; 3:B632 dec c                              빈 칸 하나를 셈
    beq z_L_B639                    ; 3:B633 jr z,L_B639                        4개를 찾았으면 발사
z_L_B635:
    clc                             ; 3:B635 add hl,de
    sax
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    sax
    dec zB0                         ; 3:B636 djnz L_B62F
    bne z_L_B62F
    rts                             ; 3:B638 ret                                모자라면 객체를 남긴 채 돌아감

; 빈 칸이 충분할 때: 표의 속도 8개로 한 발씩 쏜다.
z_L_B639:
    lda #$01                        ; 3:B639 ld a,001h                          플레이어가 가까이 있어도 탄이 나가게 한다
    sta g_shot_near_ok              ; 3:B63B ld (g_shot_near_ok),a
    jsr z_obj_free                  ; 3:B63E call obj_free                      터지는 객체를 지움. +3, +5의 좌표는 남아 있어 아래에서 쓴다
    ldx #$08                        ; 3:B641 ld b,008h                          8방향
    stx zB0
    ldx #<(d_tbl_burst_8way)        ; 3:B643 ld hl,tbl_burst_8way
    stx zL0
    ldx #>(d_tbl_burst_8way)
    stx zH0
z_L_B646:
    ldx zB0                         ; 3:B646 push bc
    phx
    ldx zC0
    phx
                                    ; 3:B647 ld a,c                             쓰이지 않는 값 (B658h에서 덮어씀)
    lda (zHL0)                      ; 3:B648 ld e,(hl)                          DE = X 속도
    sta zE0
    inc zL0                         ; 3:B649 inc hl
    bne m3_B649
    inc zH0
m3_B649:
    lda (zHL0)                      ; 3:B64A ld d,(hl)
    sta zD0
    inc zL0                         ; 3:B64B inc hl
    bne m3_B64B
    inc zH0
m3_B64B:
    lda (zHL0)                      ; 3:B64C ld c,(hl)                          BC = Y 속도
    sta zC0
    inc zL0                         ; 3:B64D inc hl
    bne m3_B64D
    inc zH0
m3_B64D:
    lda (zHL0)                      ; 3:B64E ld b,(hl)
    sta zB0
    ldx zH0                         ; 3:B64F push hl                            표의 읽기 위치 보존
    phx
    ldx zL0
    phx
    ldx zB0                         ; 3:B650 ld h,b                             HL = Y 속도
    stx zH0
    ldx zC0                         ; 3:B651 ld l,c
    stx zL0
    ldy #$05                        ; 3:B652 ld b,(ix+005h)                     B = 발사 X
    lda (zIX),y
    sta zB0
    ldy #$03                        ; 3:B655 ld c,(ix+003h)                     C = 발사 Y
    lda (zIX),y
    sta zC0
    lda #$03                        ; 3:B658 ld a,003h                          적 탄 종류 3
    jsr z_enemy_fire_params         ; 3:B65A call enemy_fire_params             IX는 보존된다
    plx                             ; 3:B65D pop hl
    stx zL0
    plx
    stx zH0
    plx                             ; 3:B65E pop bc
    stx zC0
    plx
    stx zB0
    inc zL0                         ; 3:B65F inc hl                             다음 항목으로
    bne m3_B65F
    inc zH0
m3_B65F:
    dec zB0                         ; 3:B660 djnz L_B646
    bne z_L_B646
    cla                             ; 3:B662 xor a
    sta g_shot_near_ok              ; 3:B663 ld (g_shot_near_ok),a              가까운 거리 발사 허용을 끔
    lda g_snd_ch0_id                ; 3:B666 ld a,(g_snd_ch0_id)
                                    ; 3:B669 or a
    bne r3_B66A                     ; 3:B66A ret z                              채널 0이 비어 있으면 효과음 생략
    rts
r3_B66A:
    lda #$1E                        ; 3:B66B ld a,01eh                          1Eh = 폭탄이 터지는 효과음
    jmp sound_request_filtered      ; 3:B66D jp sound_request_filtered
