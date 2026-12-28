; =============================================================================================
; 불새 봉황편 (火の鳥 鳳凰編, Konami RC747, MSX2) - 뱅크 3
; ROM 파일 06000h-07FFFh, 실행 창 A000h-BFFFh
; 기본 배치의 셋째 창. 적(객체 A)의 나머지 동작, 보스 6종, 장치 동작.
; 앞부분 A000h-A04Eh는 뱅크 2 끝의 루틴에서 이어진다.
;
; 줄 끝 주석: CPU 주소, 설명. RAM 이름은 ram.inc, BIOS·매퍼 이름은 msx.inc에 있다.
; "(추정)"은 코드만으로 확정하지 못한 해석, "(용도 미확인)"은 쓰임을 찾지 못한 것이다.
; =============================================================================================

        include "msx.inc"
        include "ram.inc"

; ---- 다른 뱅크의 루틴 (줄 끝이 뱅크 번호)
add_hl_a:                            equ 40A4h     ; bank 0
jump_inline_table:                   equ 40AEh     ; bank 0
sound_request_filtered:              equ 41ACh     ; bank 0
set_state:                           equ 432Eh     ; bank 0
add_score:                           equ 4815h     ; bank 0
read_word_table_de:                  equ 486Ch     ; bank 0
terrain_solid_at:                    equ 48FBh     ; bank 0
terrain_attr_at:                     equ 4913h     ; bank 0
palette_set:                         equ 4D03h     ; bank 0
palette_load_list:                   equ 4D3Fh     ; bank 0
vdp_copy_logical_wrap_dy:            equ 51F2h     ; bank 0
vdp_copy_rect_wrap_dy:               equ 5226h     ; bank 0
vdp_copy_rect_wrap_sy:               equ 5252h     ; bank 0
obj_b_init_slot:                     equ 6134h     ; bank 1
obj_b_load_part:                     equ 6160h     ; bank 1
obj_b_load_hitbox:                   equ 6184h     ; bank 1
obj_b_load_next_part:                equ 61A3h     ; bank 1
obj_b_list_terminate:                equ 61CDh     ; bank 1
objB_flush_pending_parts:            equ 623Ch     ; bank 1
objB_hit_damage_lookup:              equ 62E0h     ; bank 1
obj_apply_accel:                     equ 68F7h     ; bank 1
obj_add_de_to_x:                     equ 6937h     ; bank 1
obj_turn_into_explosion:             equ 699Dh     ; bank 1
obj_apply_damage:                    equ 69F3h     ; bank 1
obj_free:                            equ 6A83h     ; bank 1
obj_free_hl:                         equ 6A86h     ; bank 1
object_a_alloc:                      equ 6D62h     ; bank 1
object_a_alloc_with_param:           equ 6D64h     ; bank 1
obj_set_colors:                      equ 6EF3h     ; bank 1
obj_write_sprite_colors:             equ 6EF9h     ; bank 1
copy6_to_ix:                         equ 7068h     ; bank 1
obj_load_motion_template:            equ 7071h     ; bank 1
obj_set_hitbox_kind3:                equ 707Eh     ; bank 1
obj_set_hitbox:                      equ 7082h     ; bank 1
neg_vy:                              equ 7093h     ; bank 1
neg_vx:                              equ 7097h     ; bank 1
neg_ay:                              equ 709Bh     ; bank 1
neg_ax:                              equ 709Fh     ; bank 1
abs_dy_player:                       equ 70B1h     ; bank 1
abs_dx_player:                       equ 70BBh     ; bank 1
cmp_player_y:                        equ 70CDh     ; bank 1
cmp_player_x:                        equ 70D4h     ; bank 1
anim_two_frames:                     equ 70EFh     ; bank 1
anim_colors:                         equ 70FDh     ; bank 1
scroll_follow_y:                     equ 710Dh     ; bank 1
free_if_near_after_column_change:    equ 7117h     ; bank 1
free_if_within_bc:                   equ 7121h     ; bank 1
fire_timer_tick:                     equ 712Eh     ; bank 1
fire_timer_reload:                   equ 713Dh     ; bank 1
aim_velocity_at_point:               equ 7169h     ; bank 1
aim_velocity_at_player:              equ 7187h     ; bank 1
bounce_x_between:                    equ 7191h     ; bank 1
hit_sound:                           equ 71A2h     ; bank 1
item_spawn:                          equ 73E1h     ; bank 1
obj_b_free:                          equ 75CCh     ; bank 1
enemy_fire_at_obj_not_near:          equ 7803h     ; bank 1
enemy_fire_at_obj:                   equ 7807h     ; bank 1
enemy_fire_params:                   equ 7817h     ; bank 1
objA_30_init_motion:                 equ 78EBh     ; bank 1
set_vy:                              equ 792Ah     ; bank 1
set_vx:                              equ 7931h     ; bank 1
neg_de:                              equ 79E9h     ; bank 1
rnd:                                 equ 987Fh     ; bank 2
formation03_init_at_player_x:        equ 9C20h     ; bank 2
formation_init_common:               equ 9DECh     ; bank 2

; ---- 다른 뱅크의 데이터 (줄 끝이 뱅크 번호)
tbl_obj_a_colors:                    equ 6FAAh     ; bank 1
tbl_sine:                            equ 7A4Fh     ; bank 1

        org  0A000h

; 타입 0Ah(뱀형 적의 머리) 초기화의 뒷부분. 뱅크 2 9FF7h objA_init_0A이 판정 상자까지 넣고 뱅크 경계를 넘어 이어진다.
; 이동 값과 목표점을 넣고, 몸통(타입 0Bh)을 최대 4개 만들어 사슬로 잇는다.
; 입력: IX = 머리. 파괴: A, BC, DE, HL, IY. 돌아갈 때 IX는 머리가 아니라 마지막에 다룬 객체 칸일 수 있다.
; 머리의 +50h부터 몸통 주소를 차례로 적고 FFh로 끝낸다. 머리의 +17h/+18h는 마지막 몸통을 가리킨다.
; 맞았을 때 이 목록과 연결을 snake_redirect_hit(뱅크 2 9FA7h)이 읽어, 꼬리부터 없어지게 한다.
        ld   hl,objA_param_A04F         ; A000  X 속도 0480h, 가속 켬, 모양 14h, 타이머 40h
        call obj_load_motion_template   ; A003  11바이트를 IX+07h~11h에 복사
        push ix                         ; A006
        pop  iy                         ; A008  IY = 머리 (IX는 생성 때 바뀜)
        ld   (ix+019h),010h             ; A00A  +19h = 목표 Y 10h
        ld   (ix+01ah),080h             ; A00E  +1Ah = 목표 X 80h (화면 가운데)
        push ix                         ; A012
        pop  hl                         ; A014
        ld   (g_snake_prev_node),hl     ; A015  직전 마디 = 머리. objA_init_0B가 읽음
        ld   (0e810h),hl                ; A018  머리 주소. 각 몸통의 +1Ah에 들어감
        ld   de,00050h                  ; A01B  +50h = 몸통 주소 목록
        add  hl,de                      ; A01E
        ld   b,004h                     ; A01F  몸통은 최대 4개
L_A021:
        push bc                         ; A021
        push hl                         ; A022
        ld   e,(iy+003h)                ; A023  몸통의 시작 Y = 머리 Y
        ld   d,(iy+005h)                ; A026  시작 X = 머리 X
        ld   c,00bh                     ; A029  타입 0Bh
        call object_a_alloc             ; A02B  성공하면 IX = 새 몸통, 안에서 objA_init_0B 실행
        pop  hl                         ; A02E
        pop  bc                         ; A02F
        ld   a,(g_alloc_ok)             ; A030  생성 결과 (1 성공, 0 실패)
        and  a                          ; A033
        jr   z,L_A043                   ; A034  빈 칸이나 스프라이트가 없으면 여기까지만 잇는다
        push ix                         ; A036
        pop  de                         ; A038  DE = 새 몸통 주소
        ld   (hl),e                     ; A039  목록에 주소를 하위, 상위 순으로 적음
        inc  l                          ; A03A
        ld   (hl),d                     ; A03B
        inc  l                          ; A03C
        ld   (g_snake_prev_node),de     ; A03D  다음 몸통이 따라갈 직전 마디를 갱신
        djnz L_A021                     ; A041

; 목록을 닫고, 머리가 마지막 마디를 가리키게 한다.
L_A043:
        ld   (hl),0ffh                  ; A043  목록 끝 표시
        ld   hl,(g_snake_prev_node)     ; A045  마지막 마디 (하나도 못 만들었으면 머리 자신)
        ld   (iy+017h),l                ; A048  +17h/+18h = 마지막 마디 주소
        ld   (iy+018h),h                ; A04B
        ret                             ; A04E

; ---- objA_param_A04F   A04Fh-A059h  (파일 0604Fh, 11바이트)
; 타입 0Ah의 이동 템플릿 11바이트. obj_load_motion_template이 IX+07h~11h에 복사한다.
; 순서(이하 모든 템플릿 공통): Y 속도, X 속도(각 8.8), 가속 켬(+0Bh), Y 가속도, X 가속도(각 8.8), 모양, 타이머.
objA_param_A04F:
        db 00h,00h,80h,04h,01h,00h,00h,00h,00h,14h,40h      ; A04F  Y 속도 0, X 속도 0480h(4.5), 가속 켬, 모양 14h, 타이머 40h

; ---- objA_box_A05A   A05Ah-A05Dh  (파일 0605Ah, 4바이트)
; 타입 0Ah와 0Bh의 판정 상자 4바이트. obj_set_hitbox가 IX+70h~73h에 복사한다.
; 순서(이하 모든 상자 공통): 위 끝 dY, 왼쪽 끝 dX(부호 있음), 높이, 너비.
objA_box_A05A:
        db 0EDh,0F5h,18h,15h            ; A05A  dY -13h, dX -0Bh, 높이 18h, 너비 15h

; ---- objA_upd_0A   A05Eh  (파일 0605Eh)
; 적 타입 0Ah(뱀의 머리, 눈알 모양, 스테이지 2·4·6)의 매 틱 갱신. 목표점 쪽으로 가속해 그 둘레를 흔들리며 난다.
; 입력: IX = 머리. 파괴: A, HL과 사격 루틴이 쓰는 레지스터. 호출: 뱅크 1 tbl_obj_a_update.
; 속도와 위치는 여기서 고치지 않는다. 뱅크 1 enemyA_update_slots가 가속도와 속도를 적용한다.
; 세로 가속도는 거리 x 16, 가로 가속도는 거리 그대로여서 세로로 훨씬 세게 당겨진다.
objA_upd_0A:
        call snake_fire_timer_tick      ; A05E  40h틱마다 사격
        ld   a,(ix+019h)                ; A061  +19h = 목표 Y
        sub  (ix+003h)                  ; A064  목표 Y - 현재 Y
        ld   h,000h                     ; A067  H = 부호 확장 (양수)
        jr   nc,L_A06C                  ; A069  목표가 아래이거나 같으면 양수
        dec  h                          ; A06B  목표가 위: H = FFh
L_A06C:
        ld   l,a                        ; A06C
        add  hl,hl                      ; A06D  여기부터 네 번 두 배: 거리 x 16
        add  hl,hl                      ; A06E
        add  hl,hl                      ; A06F
        add  hl,hl                      ; A070
        ld   (ix+00ch),l                ; A071  +0Ch/+0Dh = Y 가속도
        ld   (ix+00dh),h                ; A074
        ld   a,(ix+01ah)                ; A077  +1Ah = 목표 X
        sub  (ix+005h)                  ; A07A  목표 X - 현재 X
        ld   h,000h                     ; A07D
        jr   nc,L_A082                  ; A07F  목표가 오른쪽이거나 같으면 양수
        dec  h                          ; A081  목표가 왼쪽: H = FFh
L_A082:
        ld   l,a                        ; A082
        ld   (ix+00eh),l                ; A083  +0Eh/+0Fh = X 가속도 (배율 없음)
        ld   (ix+00fh),h                ; A086
        ld   a,(g_scroll_delta)         ; A089  이번 틱의 스크롤 픽셀 수
        and  a                          ; A08C
        ret  z                          ; A08D  스크롤이 없으면 끝
        inc  (ix+003h)                  ; A08E  화면을 따라 1픽셀 내림 (스크롤 양과 무관하게 1)
        inc  (ix+019h)                  ; A091  목표 Y도 함께 내림
        ret                             ; A094

; ---- objA_init_0B   A095h  (파일 06095h)
; 적 타입 0Bh(뱀의 몸통)의 초기화. 직전 마디와 머리 주소를 기억하고 위치 기록 8칸을 현재 위치로 채운다.
; 입력: IX = 몸통, g_snake_prev_node = 직전 마디, E810h = 머리. 파괴: A, B, DE, HL.
; 호출: 뱅크 1 tbl_obj_a_init (A02Bh의 object_a_alloc을 거쳐 온다).
objA_init_0B:
        ld   hl,objA_box_A05A           ; A095  머리와 같은 상자
        call obj_set_hitbox             ; A098
        ld   hl,(g_snake_prev_node)     ; A09B  바로 앞 마디 (첫 몸통이면 머리)
        ld   (ix+017h),l                ; A09E  +17h/+18h = 따라갈 앞 마디 주소
        ld   (ix+018h),h                ; A0A1
        xor  a                          ; A0A4
        ld   (ix+019h),a                ; A0A5  +19h = 위치 기록의 순환 색인
        ld   (ix+006h),a                ; A0A8  +06h = 0: 속도로 움직이지 않음
        ld   (ix+010h),014h             ; A0AB  모양 14h
        ld   (ix+011h),040h             ; A0AF  사격 타이머 40h
        ld   hl,(0e810h)                ; A0B3  머리 주소
        ld   (ix+01ah),l                ; A0B6  +1Ah/+1Bh = 머리 주소. 몸통 공격에 맞을 때 뱅크 1 7E60h가 읽음
        ld   (ix+01bh),h                ; A0B9
        push ix                         ; A0BC
        pop  hl                         ; A0BE
        ld   de,00040h                  ; A0BF  +40h = 위치 기록 {Y, X} 8칸
        add  hl,de                      ; A0C2
        ld   e,(ix+003h)                ; A0C3  E = 현재 Y
        ld   d,(ix+005h)                ; A0C6  D = 현재 X
        ld   b,008h                     ; A0C9  8칸 모두 같은 위치로
L_A0CB:
        ld   (hl),e                     ; A0CB  Y 기록
        inc  l                          ; A0CC
        ld   (hl),d                     ; A0CD  X 기록
        inc  l                          ; A0CE
        djnz L_A0CB                     ; A0CF
        ret                             ; A0D1

; ---- objA_upd_0B   A0D2h  (파일 060D2h)
; 적 타입 0Bh(뱀의 몸통)의 매 틱 갱신. 앞 마디가 8틱 전에 있던 자리로 옮긴다.
; 위치 기록 8칸을 돌려 쓰며, 한 칸을 읽어 자기 위치로 삼고 그 칸에 앞 마디의 현재 위치를 적는다.
; 입력: IX = 몸통. 파괴: A, BC, DE, HL. 호출: 뱅크 1 tbl_obj_a_update.
objA_upd_0B:
        call snake_fire_timer_tick      ; A0D2  40h틱마다 사격
        ld   l,(ix+017h)                ; A0D5  앞 마디의 주소
        ld   h,(ix+018h)                ; A0D8
        inc  l                          ; A0DB  세 번 더해 앞 마디의 +03h(Y)로
        inc  l                          ; A0DC
        inc  l                          ; A0DD
        ld   e,(hl)                     ; A0DE  E = 앞 마디의 Y
        inc  l                          ; A0DF  앞 마디의 +05h(X)로
        inc  l                          ; A0E0
        ld   d,(hl)                     ; A0E1  D = 앞 마디의 X
        push ix                         ; A0E2
        pop  hl                         ; A0E4
        ld   bc,00040h                  ; A0E5  +40h = 위치 기록
        add  hl,bc                      ; A0E8
        ld   a,(ix+019h)                ; A0E9  이번에 쓸 칸
        inc  (ix+019h)                  ; A0EC  다음 틱은 다음 칸
        and  007h                       ; A0EF  8칸 순환
        add  a,a                        ; A0F1  칸마다 2바이트
        call add_hl_a                   ; A0F2
        ld   a,(hl)                     ; A0F5  8틱 전 앞 마디의 Y
        ld   (ix+003h),a                ; A0F6
        ld   (hl),e                     ; A0F9  같은 칸에 현재 Y 저장
        inc  l                          ; A0FA
        ld   a,(hl)                     ; A0FB  8틱 전 앞 마디의 X
        ld   (ix+005h),a                ; A0FC
        ld   (hl),d                     ; A0FF  현재 X 저장
        ret                             ; A100

; ---- snake_fire_timer_tick   A101h  (파일 06101h)
; 뱀의 사격 타이머. +11h를 줄여 0이 되면 40h로 되돌리고 플레이어를 향해 쏜다.
; 입력: IX = 객체. 호출: objA_upd_0A, objA_upd_0B. 랭크와 상관없이 간격이 같다.
snake_fire_timer_tick:
        dec  (ix+011h)                  ; A101  +11h = 사격 타이머
        ret  nz                         ; A104
        ld   (ix+011h),040h             ; A105  64틱 간격
        jp   enemy_fire_at_obj          ; A109  플레이어가 가로세로 모두 30h 안이면 보통 쏘지 않음

; ---- formation07_init_objA0C   A10Ch  (파일 0610Ch)
; 편대 종류 7의 초기화: 타입 0Ch 하나를 예약한다. 뱅크 1 formation_init_table에서 온다.
; formation13_init_objA17도 이 루틴을 부른 뒤 타입만 17h로 바꾼다.
; 입력: IX = 편대 슬롯, IX+06h = 배치 자료의 바이트(상위 4비트 X, 하위 4비트 인자).
formation07_init_objA0C:
        ld   hl,formation_tpl_A112      ; A10C  타입 0Ch 틀
        jp   formation_init_common      ; A10F  X = 상위 4비트 + 8, 인자 = 하위 4비트

; ---- formation_tpl_A112   A112h-A117h  (파일 06112h, 6바이트)
; 편대 틀 6바이트. formation_init_common이 슬롯 +00h~+05h에 복사한다.
; 순서(이하 모든 편대 틀 공통): 남은 생성 수, 첫 생성까지 틱, 생성 간격, 객체 타입, Y, X(곧 배치 값으로 덮어씀).
formation_tpl_A112:
        db 01h,01h,00h,0Ch,00h,00h      ; A112  1개, 1틱 뒤, 타입 0Ch, Y 0

; ---- objA_init_0C   A118h  (파일 06118h)
; 적 타입 0Ch(네모난 이빨 얼굴, 네 방향 도약, 스테이지 1·2·6)의 초기화. 타입 17h의 초기화도 이 루틴을 부른다.
; 입력: IX = 객체. 파괴: A, BC, DE, HL, AF'. 호출: 뱅크 1 tbl_obj_a_init, objA_init_17.
objA_init_0C:
        call free_if_near_after_column_change; A118  열 변경 직후 가까우면 제거. 타이머를 켜는 코드가 없어 효과 없음
        ld   hl,objA0C_box              ; A11B
        call obj_set_hitbox             ; A11E
        ld   (ix+006h),000h             ; A121  속도 적용을 끔. 도약은 표로 좌표를 직접 바꿈
        ld   hl,objA0C_param            ; A125
        jp   obj_load_motion_template   ; A128

; ---- objA0C_param   A12Bh-A135h  (파일 0612Bh, 11바이트)
; 타입 0Ch의 이동 템플릿(형식은 A04Fh와 같음).
objA0C_param:
        db 00h,01h,00h,00h,00h,00h,00h,00h,00h,16h,10h      ; A12B  Y 속도 0100h(+06h = 0이라 쓰이지 않음), 모양 16h, 대기 10h틱

; ---- objA0C_box   A136h-A139h  (파일 06136h, 4바이트)
; 타입 0Ch의 판정 상자(형식은 A05Ah와 같음).
objA0C_box:
        db 0EDh,0F5h,18h,15h            ; A136  dY -13h, dX -0Bh, 높이 18h, 너비 15h

; ---- objA_upd_0C   A13Ah  (파일 0613Ah)
; 적 타입 0Ch의 매 틱 갱신. 배경과 함께 내려가면서 상태(+01h)별 처리기로 간다.
; 상태: 0 대기, 1 방향 고르기, 2~5 위·아래·왼쪽·오른쪽 도약, 6 착지 뒤 다시 도약.
; 입력: IX = 객체. 호출: 뱅크 1 tbl_obj_a_update.
objA_upd_0C:
        call scroll_follow_y            ; A13A  Y에 이번 틱의 스크롤을 더함
        ld   a,(ix+001h)                ; A13D  +01h = 상태
        call jump_inline_table          ; A140  바로 뒤 표에서 상태 0~6의 처리기로 점프

; ---- b03_jtab_A143   A143h-A150h  (파일 06143h, 14바이트)
; 타입 0Ch의 상태 처리기 표. A140h의 jump_inline_table이 읽는다. 색인 = 상태(0부터).
b03_jtab_A143:
        dw jumper_st0_wait              ; A143  상태 0: 대기
        dw jumper_choose_dir            ; A145  상태 1: 방향 고르기
        dw jumper_jump_up               ; A147  상태 2: 위로 도약
        dw jumper_jump_down             ; A149  상태 3: 아래로 도약
        dw jumper_jump_left             ; A14B  상태 4: 왼쪽 도약
        dw jumper_jump_right            ; A14D  상태 5: 오른쪽 도약
        dw jumper_st6_rechoose_jump     ; A14F  상태 6: 착지 뒤 다시 도약

; ---- jumper_st6_rechoose_jump   A151h  (파일 06151h)
; 상태 6. 착지하고 4틱 뒤, 가로세로 중 플레이어와 더 멀리 떨어진 축으로 다시 뛴다. 상태 1과 달리 줄이 맞지 않아도 뛴다.
; 뛸 곳이 막히면 상태 6에 남아 다음 틱에 또 시도한다. 타입 0Ch와 17h가 함께 쓴다.
; 실패가 이어져 +11h가 80h에서 7Fh로 넘어가면 0이 될 때까지 다시 기다린다.
jumper_st6_rechoose_jump:
        dec  (ix+011h)                  ; A151  +11h = 남은 대기
        jp   m,L_A158                   ; A154  0을 지나 음수: 대기가 끝났으므로 계속 시도
        ret  nz                         ; A157  아직 양수면 대기
L_A158:
        ld   a,(g_player_y)             ; A158  여기부터 C = 플레이어와의 세로 거리
        sub  (ix+003h)                  ; A15B
        jr   nc,L_A162                  ; A15E  음수면 부호를 뒤집어 절댓값
        neg                             ; A160
L_A162:
        ld   c,a                        ; A162
        ld   a,(g_player_x)             ; A163  여기부터 A = 가로 거리
        sub  (ix+005h)                  ; A166
        jr   nc,L_A16D                  ; A169  음수면 절댓값으로
        neg                             ; A16B
L_A16D:
        cp   c                          ; A16D  가로 거리와 세로 거리 비교
        jr   nc,L_A191                  ; A16E  가로가 더 멀거나 같으면 좌우 도약
        jr   L_A1AF                     ; A170  세로가 더 멀면 위아래 도약

; ---- jumper_st0_wait   A172h  (파일 06172h)
; 상태 0. +11h틱을 기다린 뒤 상태 1로 간다. 타입 0Ch, 0Fh, 17h가 함께 쓴다.
jumper_st0_wait:
        dec  (ix+011h)                  ; A172  +11h = 대기 타이머
        ret  nz                         ; A175
        inc  (ix+001h)                  ; A176  상태 1로
        ret                             ; A179

; ---- jumper_choose_dir   A17Ah  (파일 0617Ah)
; 상태 1. 플레이어와 가로나 세로로 줄이 맞을 때(±10h)만 그쪽으로 뛴다. 맞지 않으면 기다린다.
; 도약할 상태 번호를 C에 넣고 jumper_set_state로 간다. 착지점(20h픽셀 앞)이 땅이 아니면 상태를 바꾸지 않고 돌아간다.
; 타입 0Ch의 상태 1이며, 타입 17h의 상태 1(AA15h)도 부른다.
jumper_choose_dir:
        ld   a,(g_player_x)             ; A17A
        sub  (ix+005h)                  ; A17D
        add  a,010h                     ; A180  -10h~+0Fh를 0~1Fh로 옮겨 한 번에 비교
        cp   020h                       ; A182
        jr   c,L_A1AF                   ; A184  가로 위치가 거의 같으면 위아래 도약
        ld   a,(g_player_y)             ; A186  세로도 같은 방법으로 검사
        sub  (ix+003h)                  ; A189
        add  a,010h                     ; A18C
        cp   020h                       ; A18E
        ret  nc                         ; A190  둘 다 어긋나면 이번 틱은 그대로

; 좌우 도약. 플레이어가 있는 쪽으로 20h픽셀 앞을 조사한다.
L_A191:
        ld   a,(g_player_x)             ; A191
        sub  (ix+005h)                  ; A194  플레이어 X - 객체 X
        jr   c,L_A1A4                   ; A197  carry = 플레이어가 왼쪽
        ld   hl,02000h                  ; A199  오른쪽 20h픽셀: H = X 변위 +20h, L = Y 변위 0
        call jumper_probe_landing       ; A19C
        ret  c                          ; A19F  착지할 수 없으면 포기
        ld   c,005h                     ; A1A0  상태 5: 오른쪽 도약
        jr   jumper_set_state           ; A1A2
L_A1A4:
        ld   hl,0e000h                  ; A1A4  왼쪽 20h픽셀: 값 E000h(H = -20h). g_map_ring 주소로 쓰는 것이 아님
        call jumper_probe_landing       ; A1A7
        ret  c                          ; A1AA  착지할 수 없으면 포기
        ld   c,004h                     ; A1AB  상태 4: 왼쪽 도약
        jr   jumper_set_state           ; A1AD

; 위아래 도약. 플레이어가 있는 쪽으로 20h픽셀 앞을 조사한다.
L_A1AF:
        ld   a,(g_player_y)             ; A1AF
        sub  (ix+003h)                  ; A1B2  플레이어 Y - 객체 Y
        jr   c,L_A1C2                   ; A1B5  carry = 플레이어가 위
        ld   hl,00020h                  ; A1B7  아래로 20h픽셀: L = Y 변위 +20h, H = X 변위 0
        call jumper_probe_landing       ; A1BA
        ret  c                          ; A1BD
        ld   c,003h                     ; A1BE  상태 3: 아래로 도약
        jr   jumper_set_state           ; A1C0
L_A1C2:
        ld   hl,000e0h                  ; A1C2  위로 20h픽셀: L = Y 변위 -20h(E0h)
        call jumper_probe_landing       ; A1C5
        ret  c                          ; A1C8
        ld   c,002h                     ; A1C9  상태 2: 위로 도약. 아래로 이어짐

; ---- jumper_set_state   A1CBh  (파일 061CBh)
; 상태를 C로 바꾸고 도약용 변수를 지운다. 타입 0Fh의 방향 고르기(A561h)도 부른다.
; 입력: IX = 객체, C = 새 상태. 출력: A = 0. 파괴: F.
jumper_set_state:
        ld   (ix+001h),c                ; A1CB
        xor  a                          ; A1CE
        ld   (ix+011h),a                ; A1CF  +11h 타이머
        ld   (ix+017h),a                ; A1D2  +17h = 도약 단계 (표의 색인)
        ld   (ix+018h),a                ; A1D5  +18h = 착지 표시
        ret                             ; A1D8

; ---- jumper_probe_landing   A1D9h  (파일 061D9h)
; 도약의 착지점을 검사한다. 지형 속성이 00h(땅)나 20h(얕은 곳)면 뛸 수 있다.
; 입력: IX = 객체, L = Y 변위, H = X 변위(부호 있는 바이트). 출력: carry = 1이면 착지 불가. 파괴: A, DE, HL.
jumper_probe_landing:
        ld   a,(ix+003h)                ; A1D9
        add  a,l                        ; A1DC
        ld   e,a                        ; A1DD  E = 조사할 Y
        ld   a,(ix+005h)                ; A1DE
        add  a,h                        ; A1E1
        ld   d,a                        ; A1E2  D = 조사할 X
        call terrain_attr_at            ; A1E3  A = 그 자리 타일의 지형 속성
        cp   000h                       ; A1E6
        ret  z                          ; A1E8  땅: carry = 0으로 돌아감
        cp   020h                       ; A1E9  20h = 얕은 곳
        ret  z                          ; A1EB
        scf                             ; A1EC  그 밖은 착지 불가
        ret                             ; A1ED

; ---- hopper_short_jump_down   A1EEh  (파일 061EEh)
; 타입 0Fh의 상태 7: 아래로 짧게(8단계, 모두 +15픽셀) 뛴다.
; 아래 도약이지만 전용 표가 있으므로 부호를 뒤집지 않고 그대로 더한다.
hopper_short_jump_down:
        ld   hl,tbl_jump_arc_8c         ; A1EE  짧은 아래 도약 표
        jr   L_A1F6                     ; A1F1

; ---- hopper_short_jump_up   A1F3h  (파일 061F3h)
; 타입 0Fh의 상태 6: 위로 짧게(8단계, 모두 -15픽셀) 뛴다.
hopper_short_jump_up:
        ld   hl,tbl_jump_arc_8b         ; A1F3  짧은 위 도약 표
L_A1F6:
        ld   c,001h                     ; A1F6  C = 1: 표의 값을 부호 그대로 더함
        ld   a,(ix+017h)                ; A1F8  +17h = 도약 단계
        cp   008h                       ; A1FB  8단계를 다 썼는가
        jr   z,L_A241                   ; A1FD  끝났으면 착지 처리
        jr   L_A22E                     ; A1FF

; ---- hopper_long_jump_up   A201h  (파일 06201h)
; 타입 0Fh의 상태 2: 위로 길게(32단계, 모두 -96픽셀) 뛴다.
hopper_long_jump_up:
        ld   hl,tbl_jump_arc_32b        ; A201  긴 위아래 도약 표
        ld   b,020h                     ; A204  32단계
        jr   L_A20D                     ; A206

; ---- jumper_jump_up   A208h  (파일 06208h)
; 상태 2: 위로 뛴다(22단계, 모두 -37픽셀). 타입 0Ch와 17h가 쓴다.
jumper_jump_up:
        ld   hl,tbl_jump_arc_22b        ; A208  보통 위아래 도약 표
        ld   b,016h                     ; A20B  22단계
L_A20D:
        ld   c,001h                     ; A20D  C = 1: 부호 그대로
        ld   a,(ix+017h)                ; A20F  +17h = 도약 단계
        cp   b                          ; A212
        jr   z,L_A241                   ; A213  다 썼으면 착지 처리
        jr   L_A22E                     ; A215  아직이면 한 단계 이동

; ---- hopper_long_jump_down   A217h  (파일 06217h)
; 타입 0Fh의 상태 3: 아래로 길게(32단계, 모두 +92픽셀) 뛴다. 위 도약 표를 거꾸로 읽고 부호를 뒤집는다.
hopper_long_jump_down:
        ld   hl,tbl_jump_arc_32b        ; A217  긴 위아래 도약 표
        ld   b,020h                     ; A21A  32단계
        jr   L_A223                     ; A21C

; ---- jumper_jump_down   A21Eh  (파일 0621Eh)
; 상태 3: 아래로 뛴다(22단계, 모두 +37픽셀). 타입 0Ch와 17h가 쓴다.
; 위 도약 표를 뒤에서부터 읽고 부호를 뒤집는다. 색인이 단계 수부터 1까지여서 첫 값은 표 바로 뒤의 바이트다
; (22단계 표는 다음 표의 F8h, 32단계 표는 tbl_jump_arc_8의 FCh). 표의 0번 값은 쓰지 않는다.
jumper_jump_down:
        ld   hl,tbl_jump_arc_22b        ; A21E  보통 위아래 도약 표
        ld   b,016h                     ; A221  22단계
L_A223:
        ld   c,000h                     ; A223  C = 0: 부호를 뒤집어 더함
        ld   a,(ix+017h)                ; A225  +17h = 도약 단계
        cp   b                          ; A228
        jr   z,L_A241                   ; A229  다 썼으면 착지 처리
        sub  b                          ; A22B  단계 - 전체
        neg                             ; A22C  부호를 바꿔 색인 = 전체 - 단계 (전체~1)

; 도약 한 단계: 표에서 Y 변화량을 읽어 Y에 더한다.
; 입력: HL = 도약 표, A = 색인, C = 1이면 부호 그대로, 0이면 반전.
L_A22E:
        inc  (ix+017h)                  ; A22E  다음 틱의 단계
        call add_hl_a                   ; A231
        ld   a,(hl)                     ; A234  이번 단계의 Y 변화량
        dec  c                          ; A235  C가 1이었으면 zero
        jr   z,L_A23A                   ; A236  부호 그대로
        neg                             ; A238  아래 도약: 부호 반전
L_A23A:
        add  a,(ix+003h)                ; A23A  Y에 더함 (X는 이미 바뀌었거나 그대로)
        ld   (ix+003h),a                ; A23D
        ret                             ; A240

; 도약 끝(착지). 상태 6으로 바꾸고 4틱 쉰다. 타입 0Fh는 +18h를 보고 상태 0으로 다시 바꾼다(A4EDh).
L_A241:
        ld   (ix+001h),006h             ; A241  상태 6: 착지 뒤
        ld   (ix+018h),001h             ; A245  +18h = 착지 표시
        ld   (ix+011h),004h             ; A249  다음 행동까지 4틱
        ret                             ; A24D

; ---- hopper_long_jump_left   A24Eh  (파일 0624Eh)
; 타입 0Fh의 상태 4: 왼쪽으로 길게(틱마다 3픽셀, 32단계) 뛴다.
hopper_long_jump_left:
        ld   de,0fd00h                  ; A24E  X 변화 -3.0
L_A251:
        call obj_add_de_to_x            ; A251  X(+04h/+05h)에 DE를 더함
        ld   c,020h                     ; A254  32단계
        ld   hl,tbl_jump_arc_32         ; A256  긴 좌우 도약의 Y 곡선
        jr   L_A266                     ; A259

; ---- jumper_jump_left   A25Bh  (파일 0625Bh)
; 상태 4: 왼쪽으로 뛴다(틱마다 2.5픽셀, 22단계). 타입 0Ch와 17h가 쓴다.
jumper_jump_left:
        ld   de,0fd80h                  ; A25B  X 변화 -2.5
L_A25E:
        call obj_add_de_to_x            ; A25E  X에 더함
        ld   c,016h                     ; A261  22단계
        ld   hl,tbl_jump_arc_22         ; A263  보통 좌우 도약의 Y 곡선

; 좌우 도약 한 단계. X는 이미 옮겼고 여기서는 솟았다 내려오는 Y 곡선을 더한다.
; 입력: HL = 곡선 표, C = 단계 수. 끝나는 틱에도 X는 한 번 더 움직인다.
L_A266:
        ld   a,(ix+017h)                ; A266  A = 이번 단계
        inc  (ix+017h)                  ; A269  다음 틱의 단계
        cp   c                          ; A26C
        jr   z,L_A241                   ; A26D  다 썼으면 착지 처리
        call add_hl_a                   ; A26F
        ld   a,(hl)                     ; A272  Y 변화량
        jr   L_A23A                     ; A273  부호 그대로 Y에 더함

; ---- hopper_short_jump_left   A275h  (파일 06275h)
; 타입 0Fh의 상태 8: 왼쪽으로 짧게(틱마다 1픽셀, 8단계) 뛴다.
hopper_short_jump_left:
        dec  (ix+005h)                  ; A275  X를 1픽셀 왼쪽으로
L_A278:
        ld   c,008h                     ; A278  8단계
        ld   hl,tbl_jump_arc_8          ; A27A  짧은 좌우 도약의 Y 곡선
        jr   L_A266                     ; A27D

; ---- hopper_short_jump_right   A27Fh  (파일 0627Fh)
; 타입 0Fh의 상태 9: 오른쪽으로 짧게 뛴다. 방향 말고는 상태 8과 같다.
hopper_short_jump_right:
        inc  (ix+005h)                  ; A27F  X를 1픽셀 오른쪽으로
        jr   L_A278                     ; A282

; ---- hopper_long_jump_right   A284h  (파일 06284h)
; 타입 0Fh의 상태 5: 오른쪽으로 길게 뛴다. 방향 말고는 상태 4와 같다.
hopper_long_jump_right:
        ld   de,00300h                  ; A284  X 변화 +3.0
        jr   L_A251                     ; A287

; ---- jumper_jump_right   A289h  (파일 06289h)
; 상태 5: 오른쪽으로 뛴다. 방향 말고는 A25Bh와 같다. 타입 0Ch와 17h가 쓴다.
jumper_jump_right:
        ld   de,00280h                  ; A289  X 변화 +2.5
        jr   L_A25E                     ; A28C

; ---- tbl_jump_arc_22   A28Eh-A2A3h  (파일 0628Eh, 22바이트)
; 보통 좌우 도약의 Y 변화량 22개(부호 있는 바이트, 음수 = 위). 색인 = 도약 단계(+17h, 0부터).
; 가장 높을 때 -32픽셀, 합은 0이다. 읽는 곳: A263h.
tbl_jump_arc_22:
        db 0F7h,0FBh,0FCh,0FCh,0FEh,0FEh,0FEh,0FEh,0FFh,0FFh,00h,00h,01h,01h,02h,02h        ; A28E
        db 02h,02h,04h,04h,05h,09h      ; A29E

; ---- tbl_jump_arc_32   A2A4h-A2C3h  (파일 062A4h, 32바이트)
; 긴 좌우 도약의 Y 변화량 32개. 가장 높을 때 -32픽셀, 합은 0이다. 읽는 곳: A256h(타입 0Fh).
tbl_jump_arc_32:
        db 0FAh,0FCh,0FDh,0FDh,0FEh,0FDh,0FEh,0FEh,0FEh,0FFh,0FFh,0FFh,0FFh,00h,0FFh,00h    ; A2A4
        db 00h,01h,00h,01h,01h,01h,01h,02h,02h,02h,03h,02h,03h,03h,04h,06h          ; A2B4

; ---- tbl_jump_arc_22b   A2C4h-A2D9h  (파일 062C4h, 22바이트)
; 보통 위 도약의 Y 변화량 22개. 합 -37픽셀, 가장 높을 때 -44픽셀. 읽는 곳: A208h(위), A21Eh(아래, 거꾸로).
tbl_jump_arc_22b:
        db 0F8h,0FAh,0FBh,0FCh,0FEh,0FEh,0FEh,0FEh,0FEh,0FEh,0FEh,0FEh,0FFh,0FFh,0FFh,0FFh  ; A2C4
        db 0FFh,00h,01h,02h,02h,02h     ; A2D4

; ---- tbl_jump_arc_32b   A2DAh-A2F9h  (파일 062DAh, 32바이트)
; 긴 위 도약의 Y 변화량 32개. 합 -96픽셀, 가장 높을 때 -111픽셀. 읽는 곳: A201h(위), A217h(아래, 거꾸로).
; 첫 바이트 F8h는 바로 앞 22개짜리 표를 거꾸로 읽을 때의 첫 값으로도 쓰인다.
tbl_jump_arc_32b:
        db 0F8h,0F9h,0F9h,0FAh,0FAh,0FAh,0FBh,0FBh,0FBh,0FBh,0FBh,0FBh,0FCh,0FCh,0FCh,0FCh  ; A2DA
        db 0FCh,0FDh,0FDh,0FDh,0FDh,0FDh,0FDh,0FEh,0FFh,00h,01h,02h,02h,03h,03h,04h ; A2EA

; ---- tbl_jump_arc_8   A2FAh-A301h  (파일 062FAh, 8바이트)
; 짧은 좌우 도약의 Y 변화량 8개. 가장 높을 때 -7픽셀, 합은 0이다. 읽는 곳: A27Ah(타입 0Fh).
; 첫 바이트 FCh는 바로 앞 32개짜리 표를 거꾸로 읽을 때의 첫 값으로도 쓰인다.
tbl_jump_arc_8:
        db 0FCh,0FEh,0FFh,00h,00h,01h,02h,04h   ; A2FA

; ---- tbl_jump_arc_8b   A302h-A309h  (파일 06302h, 8바이트)
; 짧은 위 도약의 Y 변화량 8개. 합 -15픽셀, 가장 높을 때 -21픽셀. 읽는 곳: A1F3h(타입 0Fh).
tbl_jump_arc_8b:
        db 0FAh,0FBh,0FBh,0FDh,0FEh,00h,03h,03h ; A302

; ---- tbl_jump_arc_8c   A30Ah-A311h  (파일 0630Ah, 8바이트)
; 짧은 아래 도약의 Y 변화량 8개. 조금 솟았다가(-6픽셀) 내려가며 합은 +15픽셀이다. 읽는 곳: A1EEh(타입 0Fh).
tbl_jump_arc_8c:
        db 0FDh,0FDh,00h,02h,03h,05h,05h,06h    ; A30A

; ---- formation08_init_objA0D   A312h  (파일 06312h)
; 편대 종류 8의 초기화: 타입 0Dh 하나를 예약한다. 입력: IX = 편대 슬롯. 호출: 뱅크 1 formation_init_table.
formation08_init_objA0D:
        ld   hl,formation_tpl_A318      ; A312  타입 0Dh 틀
        jp   formation_init_common      ; A315  X와 인자는 배치 자료의 바이트에서 나눔

; ---- formation_tpl_A318   A318h-A31Dh  (파일 06318h, 6바이트)
; 편대 틀(형식은 A112h와 같음).
formation_tpl_A318:
        db 01h,01h,00h,0Dh,20h,00h      ; A318  1개, 1틱 뒤, 타입 0Dh, Y 20h

; ---- objA_init_0D   A31Eh  (파일 0631Eh)
; 적 타입 0Dh(납작한 모양, 스테이지 1·2·4·5)의 초기화. 땅에서 솟아오른 뒤 플레이어에게 돌진하는 적이다.
; 플레이어와 가로세로 모두 20h픽셀 안이면 나오지 않는다. 입력: IX = 객체. 호출: 뱅크 1 tbl_obj_a_init.
objA_init_0D:
        ld   bc,02020h                  ; A31E  B = 세로 20h, C = 가로 20h
        call free_if_within_bc          ; A321  이 범위 안에 플레이어가 있으면 객체를 없앰
        ld   hl,objA0D_box              ; A324
        call obj_set_hitbox             ; A327
        ld   (ix+010h),019h             ; A32A  모양 19h
        ld   (ix+011h),008h             ; A32E  첫 모양으로 8틱
        ld   de,00000h                  ; A332
        ld   (ix+017h),d                ; A335  +17h = 0: 모양 바꾸기 단계
        call set_vy                     ; A338  Y 속도 0
        jp   set_vx                     ; A33B  X 속도 0

; ---- objA0D_box   A33Eh-A341h  (파일 0633Eh, 4바이트)
; 타입 0Dh의 판정 상자(형식은 A05Ah와 같음).
objA0D_box:
        db 0EDh,0F5h,18h,15h            ; A33E  dY -13h, dX -0Bh, 높이 18h, 너비 15h

; ---- objA_upd_0D   A342h  (파일 06342h)
; 적 타입 0Dh의 매 틱 갱신. 상태 0에서 모양을 19h, 18h로 바꾸며 솟고(8틱씩, 판정 없음),
; 상태 1에서 모양 17h로 10h틱 머문 뒤 플레이어를 조준한 속도로 날아간다(상태 2).
; 입력: IX = 객체. 호출: 뱅크 1 tbl_obj_a_update.
objA_upd_0D:
        ld   a,(ix+001h)                ; A342  +01h = 상태
        dec  a                          ; A345
        jr   z,L_A36F                   ; A346  상태 1: 다 솟은 뒤 대기
        ret  p                          ; A348  상태 2 이상: 속도대로 날기만 함
        ld   (ix+074h),003h             ; A349  상태 0: 솟는 동안 판정 없음(+74h = 3)
        call scroll_follow_y            ; A34D  배경과 함께 내려감
        dec  (ix+011h)                  ; A350  현재 모양의 남은 틱
        ret  nz                         ; A353
        bit  0,(ix+017h)                ; A354  +17h bit0: 두 번째 모양까지 보였는가
        jr   nz,L_A362                  ; A358
        inc  (ix+017h)                  ; A35A  표시해 두고
        ld   bc,01808h                  ; A35D  모양 18h로 8틱
        jr   L_A368                     ; A360
L_A362:
        inc  (ix+001h)                  ; A362  상태 1로
        ld   bc,01710h                  ; A365  모양 17h로 10h틱
L_A368:
        ld   (ix+010h),b                ; A368  +10h = 모양
        ld   (ix+011h),c                ; A36B  +11h = 타이머
        ret                             ; A36E

; 상태 1. 판정을 켜고 10h틱 기다렸다가 돌진한다.
L_A36F:
        ld   (ix+074h),000h             ; A36F  +74h = 0: 탄과 플레이어 모두 판정
        call scroll_follow_y            ; A373
        dec  (ix+011h)                  ; A376  대기 타이머
        ret  nz                         ; A379
        inc  (ix+001h)                  ; A37A  상태 2: 돌진
        ld   a,0a0h                     ; A37D  속력 A0h + 랭크
        jp   aim_velocity_at_player     ; A37F  지금의 플레이어 위치를 향한 속도를 넣음

; ---- objA_init_0E   A382h  (파일 06382h)
; 적 타입 0Eh(방울 모양 괴물, 스테이지 2·6)의 초기화. 위로 오른 뒤 원을 돌고 다시 위로 나간다.
; 입력: IX = 객체. 호출: 뱅크 1 tbl_obj_a_init.
objA_init_0E:
        ld   hl,objA0E_box              ; A382
        call obj_set_hitbox             ; A385
        bit  7,(ix+005h)                ; A388  X가 80h 이상인가
        ld   a,000h                     ; A38C  왼쪽 절반: 0
        jr   z,L_A391                   ; A38E  zero = 왼쪽 절반 (ld는 플래그를 바꾸지 않음)
        inc  a                          ; A390  오른쪽 절반: 1
L_A391:
        ld   (ix+017h),a                ; A391  +17h = 도는 방향과 중심이 놓일 쪽
        ld   b,030h                     ; A394  첫 사격까지의 기본 틱
        call fire_timer_reload          ; A396  +61h = 기본값 + 난수(0~0Fh) - 랭크 x 2
        ld   hl,objA0E_param            ; A399
        jp   obj_load_motion_template   ; A39C

; ---- objA0E_param   A39Fh-A3A9h  (파일 0639Fh, 11바이트)
; 타입 0Eh의 이동 템플릿(형식은 A04Fh와 같음).
objA0E_param:
        db 00h,0FCh,00h,00h,00h,00h,00h,00h,00h,1Ah,20h     ; A39F  Y 속도 FC00h(-4, 위로), 모양 1Ah, 20h틱

; ---- objA0E_box   A3AAh-A3ADh  (파일 063AAh, 4바이트)
; 타입 0Eh의 판정 상자(형식은 A05Ah와 같음).
objA0E_box:
        db 0EDh,0F5h,18h,15h            ; A3AA  dY -13h, dX -0Bh, 높이 18h, 너비 15h

; ---- objA_upd_0E   A3AEh  (파일 063AEh)
; 적 타입 0Eh의 매 틱 갱신. 상태 0 상승(20h틱), 1 원운동(약 192틱, 세 바퀴), 2 다시 상승해 화면 밖으로.
; 입력: IX = 객체. 호출: 뱅크 1 tbl_obj_a_update.
objA_upd_0E:
        ld   bc,01a08h                  ; A3AE  모양 1Ah/1Bh를 8틱마다 번갈아
        call anim_two_frames            ; A3B1
        ld   b,030h                     ; A3B4  사격 간격의 기본값
        call fire_timer_tick            ; A3B6  랭크 0이면 쏘지 않음
        ld   a,(ix+001h)                ; A3B9  +01h = 상태
        dec  a                          ; A3BC
        jr   z,L_A3EA                   ; A3BD  상태 1: 원운동
        ret  p                          ; A3BF  상태 2: 속도대로 올라가기만 함
        dec  (ix+011h)                  ; A3C0  상태 0: 남은 상승 틱
        ret  nz                         ; A3C3
        inc  (ix+001h)                  ; A3C4  상태 1로
        ld   (ix+006h),000h             ; A3C7  속도 적용을 끄고 좌표를 직접 계산
        ld   (ix+011h),030h             ; A3CB  원운동 길이 30h (4틱마다 1 감소)
        ld   (ix+018h),080h             ; A3CF  +18h = 각도 80h에서 시작
        ld   a,(ix+003h)                ; A3D3
        ld   (ix+01ah),a                ; A3D6  +1Ah = 원의 중심 Y = 현재 Y
        bit  0,(ix+017h)                ; A3D9  왼쪽 절반에서 나왔는가
        ld   a,040h                     ; A3DD  왼쪽: 중심은 40h 오른쪽
        jr   z,L_A3E3                   ; A3DF
        ld   a,0c0h                     ; A3E1  오른쪽: 중심은 40h 왼쪽
L_A3E3:
        add  a,(ix+005h)                ; A3E3
        ld   (ix+01bh),a                ; A3E6  +1Bh = 원의 중심 X
        ret                             ; A3E9

; 상태 1. 원을 돌다가 시간이 다 되면 속도를 되살려 위로 나간다.
L_A3EA:
        call orbit_position             ; A3EA  이번 틱의 원 위 좌표
        ld   a,(g_play_frame_counter)   ; A3ED
        and  003h                       ; A3F0  플레이 4프레임마다 한 번만
        ret  nz                         ; A3F2
        dec  (ix+011h)                  ; A3F3  남은 원운동 시간
        ret  nz                         ; A3F6
        inc  (ix+001h)                  ; A3F7  상태 2로
        ld   (ix+006h),001h             ; A3FA  속도 적용을 다시 켬
        ld   de,00000h                  ; A3FE  X 속도 0
        call set_vx                     ; A401
        ld   de,0fc00h                  ; A404  Y 속도 -4: 위로 나감
        jp   set_vy                     ; A407

; ---- orbit_position   A40Ah  (파일 0640Ah)
; 각도를 4 늘리고 중심에서 최대 63픽셀 떨어진 원 위의 좌표를 구해 넣는다. 한 바퀴는 256(64틱)이다.
; 왼쪽 절반에서 나온 적은 시계 방향, 오른쪽 절반에서 나온 적은 시계 반대 방향으로 돈다.
; 입력: IX = 객체. 파괴: A, C, HL. 호출: objA_upd_0E.
orbit_position:
        ld   a,004h                     ; A40A  틱마다 각도 +4
        add  a,(ix+018h)                ; A40C
        ld   (ix+018h),a                ; A40F  +18h = 각도
        call sine_quarter_lookup        ; A412  sin(각도) / 4
        add  a,(ix+01ah)                ; A415  중심 Y를 더함
        ld   (ix+003h),a                ; A418
        bit  0,(ix+017h)                ; A41B  도는 방향
        ld   a,040h                     ; A41F  왼쪽 절반: 90도 앞선 각도
        jr   z,L_A425                   ; A421
        ld   a,0c0h                     ; A423  오른쪽 절반: 90도 늦은 각도
L_A425:
        add  a,(ix+018h)                ; A425  X에 쓸 각도
        call sine_quarter_lookup        ; A428
        add  a,(ix+01bh)                ; A42B  중심 X를 더함
        ld   (ix+005h),a                ; A42E
        ret                             ; A431

; ---- sine_quarter_lookup   A432h  (파일 06432h)
; 각도의 사인값을 1/4로 줄여 돌려준다.
; 입력: A = 각도(256 = 한 바퀴). 출력: A = 부호 있는 값(-63~63). 파괴: C, F, HL.
sine_quarter_lookup:
        ld   c,a                        ; A432  부호 판정용으로 보관
        bit  6,a                        ; A433  bit6 = 90~180도, 270~360도 구간
        jr   z,L_A438                   ; A435
        cpl                             ; A437  이 구간은 표를 거꾸로 읽음
L_A438:
        and  03fh                       ; A438  사분면 안의 위치 0~3Fh
        ld   hl,tbl_sine                ; A43A  0~90도의 사인 표 (0~FFh)
        call add_hl_a                   ; A43D
        ld   a,(hl)                     ; A440
        srl  a                          ; A441  두 번 밀어 1/4로
        srl  a                          ; A443
        bit  7,c                        ; A445  bit7 = 180도 이상
        ret  z                          ; A447  180도 미만이면 양수 그대로
        neg                             ; A448
        ret                             ; A44A

; ---- formation09_init_objA0F   A44Bh  (파일 0644Bh)
; 편대 종류 9의 초기화: 타입 0Fh 하나를 예약한다. 입력: IX = 편대 슬롯. 호출: 뱅크 1 formation_init_table.
formation09_init_objA0F:
        ld   hl,formation_tpl_A451      ; A44B  타입 0Fh 틀
        jp   formation_init_common      ; A44E

; ---- formation_tpl_A451   A451h-A456h  (파일 06451h, 6바이트)
; 편대 틀(형식은 A112h와 같음).
formation_tpl_A451:
        db 01h,01h,00h,0Fh,00h,00h      ; A451  1개, 1틱 뒤, 타입 0Fh, Y 0

; ---- objA_init_0F   A457h  (파일 06457h)
; 적 타입 0Fh(크게 뛰는 괴물, 스테이지 3)의 초기화. 깊은 곳(속성 28h)만 골라 뛰어다닌다.
; 입력: IX = 객체. 호출: 뱅크 1 tbl_obj_a_init.
objA_init_0F:
        call free_if_near_after_column_change; A457  열 변경 직후용. 타이머를 켜는 코드가 없어 효과 없음
        ld   hl,objA0F_box              ; A45A
        call obj_set_hitbox             ; A45D
        call obj_a0f_reload_fire_timer  ; A460  사격 타이머 +1Fh
        ld   hl,objA0F_param            ; A463  Y 속도 1.0: 늘 1픽셀씩 내려감 (+06h는 생성 때 1)
        jp   obj_load_motion_template   ; A466

; ---- obj_a0f_reload_fire_timer   A469h  (파일 06469h)
; 타입 0Fh의 사격 타이머를 다시 채운다: +1Fh = 17h - 랭크/2. 입력: IX = 객체. 파괴: A, F.
obj_a0f_reload_fire_timer:
        ld   a,(g_rank)                 ; A469
        srl  a                          ; A46C  랭크의 절반
        sub  017h                       ; A46E  절반 - 17h
        neg                             ; A470  부호를 뒤집어 17h - 절반
        ld   (ix+01fh),a                ; A472  랭크가 높을수록 자주 쏨
        ret                             ; A475

; ---- objA0F_param   A476h-A480h  (파일 06476h, 11바이트)
; 타입 0Fh의 이동 템플릿(형식은 A04Fh와 같음).
objA0F_param:
        db 00h,01h,00h,00h,00h,00h,00h,00h,00h,1Ch,14h      ; A476  Y 속도 0100h(1.0), 모양 1Ch, 대기 14h틱

; ---- objA0F_box   A481h-A484h  (파일 06481h, 4바이트)
; 타입 0Fh의 판정 상자(형식은 A05Ah와 같음). 다른 적보다 위아래로 길다.
objA0F_box:
        db 0DDh,0F5h,28h,15h            ; A481  dY -23h, dX -0Bh, 높이 28h, 너비 15h

; ---- objA_upd_0F   A485h  (파일 06485h)
; 적 타입 0Fh의 매 틱 갱신. 사격, 모양, 판정을 처리한 뒤 상태별 처리기로 간다.
; 상태: 0 대기, 1 방향 고르기, 2~5 긴 도약(위·아래·왼쪽·오른쪽), 6~9 짧은 도약(같은 순서).
; 상태가 2 이상이면 hopper_land_reset_state를 스택에 넣어, 도약 처리기의 ret 뒤에 이어서 실행되게 한다.
; 입력: IX = 객체. 호출: 뱅크 1 tbl_obj_a_update.
objA_upd_0F:
        call obj_a0f_fire_tick          ; A485  타이머가 다 되면 발사
        call obj_a0f_set_shape_by_state ; A488  땅 위와 도약 중의 모양
        call obj_a0f_update_hitbox_kind ; A48B  높이 떠 있는 동안의 판정 대상
        ld   hl,hopper_land_reset_state ; A48E  도약 처리기가 끝난 뒤 돌아갈 곳
        ld   a,(ix+001h)                ; A491  +01h = 상태
        cp   002h                       ; A494
        jr   c,L_A499                   ; A496  상태 0, 1은 착지 검사가 필요 없음
        push hl                         ; A498  처리기의 ret가 이리로 가게 함
L_A499:
        call jump_inline_table          ; A499  바로 뒤 표에서 상태 0~9의 처리기로 점프

; ---- b03_jtab_A49C   A49Ch-A4AFh  (파일 0649Ch, 20바이트)
; 타입 0Fh의 상태 처리기 표(10개). A499h의 jump_inline_table이 읽는다. 색인 = 상태(0부터).
; 상태 8은 hopper_short_jump_left(왼쪽 짧게), 9는 hopper_short_jump_right(오른쪽 짧게)다.
b03_jtab_A49C:
        dw jumper_st0_wait              ; A49C  상태 0: 대기
        dw hopper_choose_dir            ; A49E  상태 1: 방향 고르기
        dw hopper_long_jump_up          ; A4A0  상태 2: 위로 길게
        dw hopper_long_jump_down        ; A4A2  상태 3: 아래로 길게
        dw hopper_long_jump_left        ; A4A4  상태 4: 왼쪽 길게
        dw hopper_long_jump_right       ; A4A6  상태 5: 오른쪽 길게
        dw hopper_short_jump_up         ; A4A8  상태 6: 위로 짧게
        dw hopper_short_jump_down       ; A4AA  상태 7: 아래로 짧게
        dw hopper_short_jump_left       ; A4AC  [8]
        dw hopper_short_jump_right      ; A4AE  [9]

; ---- obj_a0f_update_hitbox_kind   A4B0h  (파일 064B0h)
; 긴 도약으로 높이 떠 있는 동안(상태 2~5, 단계 04h~1Bh)은 플레이어와 부딪히지 않고 탄에만 맞게 한다.
; 그 밖에는 +74h를 0으로 되돌려 둘 다 판정한다. 입력: IX = 객체. 파괴: A, F. 호출: objA_upd_0F.
obj_a0f_update_hitbox_kind:
        ld   a,(ix+001h)                ; A4B0
        sub  002h                       ; A4B3  상태 2~5를 0~3으로
        cp   004h                       ; A4B5
        jr   nc,L_A4C7                  ; A4B7  긴 도약이 아님
        ld   a,(ix+017h)                ; A4B9  +17h = 도약 단계
        sub  004h                       ; A4BC  단계 4~1Bh를 0~17h로
        cp   018h                       ; A4BE
        jr   nc,L_A4C7                  ; A4C0  뛰기 직후이거나 착지 직전
        set  0,(ix+074h)                ; A4C2  +74h = 1: 탄만 판정
        ret                             ; A4C6
L_A4C7:
        xor  a                          ; A4C7
        ld   (ix+074h),a                ; A4C8  +74h = 0: 탄과 플레이어 모두 판정
        ret                             ; A4CB

; ---- obj_a0f_set_shape_by_state   A4CCh  (파일 064CCh)
; 타입 0Fh의 모양을 정한다: 상태 0·1이면 1Ch, 도약 중(2 이상)이면 1Dh. 파괴: A, C, F.
obj_a0f_set_shape_by_state:
        ld   c,01ch                     ; A4CC  멈춰 있을 때의 모양
        ld   a,(ix+001h)                ; A4CE
        cp   002h                       ; A4D1
        jr   c,L_A4D7                   ; A4D3  상태 0, 1
        ld   c,01dh                     ; A4D5  도약 중의 모양
L_A4D7:
        ld   (ix+010h),c                ; A4D7  +10h = 모양
        ret                             ; A4DA

; ---- obj_a0f_fire_tick   A4DBh  (파일 064DBh)
; 타입 0Fh의 사격 타이머. +1Fh를 줄여 0이 되면 쏘고 다시 채운다. 입력: IX = 객체.
; 버그: 상태를 읽은 뒤 플래그를 만드는 명령이 없어 A4DEh의 ret z는 앞에서 온 플래그를 본다.
; 이곳까지 오는 길(jump_inline_table의 덧셈)에서는 늘 zero = 0이라 상태 0에서도 타이머가 줄고 쏜다.
obj_a0f_fire_tick:
        ld   a,(ix+001h)                ; A4DB  +01h = 상태. ld는 플래그를 바꾸지 않음
        ret  z                          ; A4DE  상태 0이면 쉬려던 것(추정). 실제로는 돌아가지 않음
        dec  (ix+01fh)                  ; A4DF  +1Fh = 사격 타이머
        ret  nz                         ; A4E2
        push ix                         ; A4E3
        call enemy_fire_at_obj_not_near ; A4E5  가까우면 쏘지 않는 조건으로 발사
        pop  ix                         ; A4E8
        jp   obj_a0f_reload_fire_timer  ; A4EA  타이머를 다시 채움

; ---- hopper_land_reset_state   A4EDh  (파일 064EDh)
; 타입 0Fh의 착지 처리. A498h가 스택에 넣은 이 주소로 도약 처리기의 ret가 들어온다.
; 도약이 끝났으면(+18h = 1) 처리기가 넣은 상태 6을 0으로 덮어쓴다. 상태 6은 이 타입에서 위쪽 짧은 도약이기 때문이다.
hopper_land_reset_state:
        ld   a,(ix+018h)                ; A4ED  +18h = 착지 표시
        and  a                          ; A4F0

; ---- hopper_land_reset_state_retz   A4F1h  (파일 064F1h)
; 앞 루틴의 계속이다. 이 라벨로 직접 들어오는 코드는 찾지 못했다.
hopper_land_reset_state_retz:
        ret  z                          ; A4F1  아직 도약 중
        ld   (ix+001h),000h             ; A4F2  상태 0: 대기
        ld   (ix+011h),004h             ; A4F6  4틱 쉼
        ret                             ; A4FA

; ---- hopper_choose_dir   A4FBh  (파일 064FBh)
; 타입 0Fh의 상태 1. 플레이어와 더 멀리 떨어진 축부터 시도하고, 안 되면 다른 축, 그래도 안 되면 아무 방향이나 고른다.
; 입력: IX = 객체. 시도 루틴은 성공하면 상태까지 바꾸고 carry = 0으로 돌아온다.
hopper_choose_dir:
        ld   bc,00000h                  ; A4FB  쓰이지 않음 (C는 조사할 때 다시 넣음)
        ld   a,(g_player_y)             ; A4FE
        sub  (ix+003h)                  ; A501  플레이어와의 세로 거리
        jr   nc,L_A508                  ; A504  음수면 절댓값으로
        neg                             ; A506
L_A508:
        ld   e,a                        ; A508  E = 세로 거리
        ld   a,(g_player_x)             ; A509
        sub  (ix+005h)                  ; A50C  가로 거리
        jr   nc,L_A513                  ; A50F  음수면 절댓값으로
        neg                             ; A511
L_A513:
        cp   e                          ; A513  가로 거리와 세로 거리 비교
        jr   c,L_A520                   ; A514  세로가 더 멀면 위아래부터
        call hopper_try_horizontal      ; A516  좌우부터 시도
        ret  nc                         ; A519  성공
        call hopper_try_vertical_toward_player; A51A  위아래 시도
        ret  nc                         ; A51D
        jr   L_A566                     ; A51E  둘 다 막힘: 무작위 순서로
L_A520:
        call hopper_try_vertical_toward_player; A520  위아래부터 시도
        ret  nc                         ; A523  성공
        call hopper_try_horizontal      ; A524  좌우 시도
        ret  nc                         ; A527
        jr   L_A566                     ; A528  둘 다 막힘: 무작위 순서로

; ---- hopper_try_horizontal   A52Ah  (파일 0652Ah)
; 좌우 도약을 시도한다. 되면 긴 도약(상태 4·5)이나 짧은 도약(8·9)으로 바꾼다. 출력: carry = 1이면 실패.
; 버그: 플레이어 X를 객체의 X(+05h)가 아니라 Y(+03h)와 비교한다. 그래서 플레이어 반대쪽으로 뛸 수 있다.
hopper_try_horizontal:
        ld   a,(g_player_x)             ; A52A
        cp   (ix+003h)                  ; A52D  +03h는 객체의 Y다. X라면 +05h여야 함
        jr   c,L_A53C                   ; A530  플레이어 X < 객체 Y면 왼쪽
        ld   a,003h                     ; A532  방향 3 = 오른쪽
        call hopper_try_dir             ; A534
        ret  c                          ; A537  뛸 곳이 없음
        ld   c,005h                     ; A538  상태 5의 기준값 (짧으면 +4)
        jr   L_A55F                     ; A53A
L_A53C:
        ld   a,002h                     ; A53C  방향 2 = 왼쪽
        call hopper_try_dir             ; A53E
        ret  c                          ; A541  뛸 곳이 없음
        ld   c,004h                     ; A542  상태 4의 기준값 (짧으면 +4)
        jr   L_A55F                     ; A544

; ---- hopper_try_vertical_toward_player   A546h  (파일 06546h)
; 플레이어 쪽 위아래 도약을 시도한다. 되면 상태 2·3(길게)이나 6·7(짧게)로 바꾼다. 출력: carry = 1이면 실패.
hopper_try_vertical_toward_player:
        ld   a,(g_player_y)             ; A546
        cp   (ix+003h)                  ; A549  플레이어 Y와 객체 Y 비교
        jr   c,L_A558                   ; A54C  carry = 플레이어가 위
        ld   a,001h                     ; A54E  방향 1 = 아래
        call hopper_try_dir             ; A550
        ret  c                          ; A553  뛸 곳이 없음
        ld   c,003h                     ; A554  상태 3의 기준값
        jr   L_A55F                     ; A556
L_A558:
        xor  a                          ; A558  방향 0 = 위
        call hopper_try_dir             ; A559
        ret  c                          ; A55C  뛸 곳이 없음
        ld   c,002h                     ; A55D  상태 2의 기준값

; 상태를 정한다. 입력: C = 긴 도약의 상태(2~5), A = 0(길게)이나 4(짧게). 출력: carry = 0(성공).
L_A55F:
        add  a,c                        ; A55F  짧은 도약이면 상태 6~9
        ld   c,a                        ; A560
        call jumper_set_state           ; A561  단계와 착지 표시도 지움
        xor  a                          ; A564  carry = 0: 성공
        ret                             ; A565

; 두 축이 다 막혔을 때. 네 방향을 난수로 고른 순서대로 모두 시도한다. 전부 막히면 8틱 쉰다.
L_A566:
        ld   a,r                        ; A566  R 레지스터를 난수로
        and  00ch                       ; A568  4바이트짜리 행 0~3의 시작 위치
        ld   hl,tbl_hopper_dir_order    ; A56A
        call add_hl_a                   ; A56D
        ld   b,004h                     ; A570  네 방향
L_A572:
        push hl                         ; A572
        push bc                         ; A573
        ld   a,(hl)                     ; A574  시도할 방향 (0 위, 1 아래, 2 왼쪽, 3 오른쪽)
        call hopper_try_dir             ; A575
        pop  bc                         ; A578
        pop  hl                         ; A579
        jr   nc,L_A588                  ; A57A  뛸 수 있음 (A = 0이나 4)
        inc  hl                         ; A57C  다음 방향
        djnz L_A572                     ; A57D
        ld   (ix+001h),000h             ; A57F  모두 막힘: 상태 0
        ld   (ix+011h),008h             ; A583  8틱 대기
        ret                             ; A587
L_A588:
        ld   c,(hl)                     ; A588  C = 성공한 방향
        inc  c                          ; A589  두 번 더해 상태 = 방향 + 2
        inc  c                          ; A58A
        jr   L_A55F                     ; A58B  거리(A)를 더해 상태를 바꿈

; ---- tbl_hopper_dir_order   A58Dh-A59Ch  (파일 0658Dh, 16바이트)
; 방향을 시도할 순서 4행 x 4개(0 위, 1 아래, 2 왼쪽, 3 오른쪽). A566h가 R & 0Ch로 행을 고른다.
tbl_hopper_dir_order:
        db 00h,01h,02h,03h              ; A58D  위, 아래, 왼쪽, 오른쪽
        db 03h,01h,02h,00h              ; A591  오른쪽, 아래, 왼쪽, 위
        db 01h,03h,00h,02h              ; A595  아래, 오른쪽, 위, 왼쪽
        db 02h,00h,03h,01h              ; A599  왼쪽, 위, 오른쪽, 아래

; ---- hopper_try_dir   A59Dh  (파일 0659Dh)
; 한 방향의 착지점을 60h픽셀 앞(긴 도약), 10h픽셀 앞(짧은 도약) 순서로 조사한다.
; 입력: A = 방향(0~3), IX = 객체. 출력: carry = 0이면 A = 0(길게)이나 4(짧게), carry = 1이면 실패.
hopper_try_dir:
        ld   (g_scratch),a              ; A59D  두 번째 조사를 위해 방향 보관
        ld   c,060h                     ; A5A0  긴 도약의 거리
        call hopper_probe_spot_attr28   ; A5A2
        ld   a,000h                     ; A5A5  0 = 긴 도약 (ld는 carry를 바꾸지 않음)
        ret  nc                         ; A5A7  긴 도약 가능
        ld   a,(g_scratch)              ; A5A8
        ld   c,010h                     ; A5AB  짧은 도약의 거리
        call hopper_probe_spot_attr28   ; A5AD
        ld   a,004h                     ; A5B0  4 = 짧은 도약. carry는 조사 결과 그대로
        ret                             ; A5B2

; ---- hopper_probe_spot_attr28   A5B3h  (파일 065B3h)
; 조사점의 지형 속성이 28h(깊은 곳)인지 본다. 입력: A = 방향, C = 거리. 출력: carry = 0이면 28h, 1이면 아님.
hopper_probe_spot_attr28:
        call hopper_calc_probe_point    ; A5B3  DE = 조사할 좌표
        ret  c                          ; A5B6  화면을 벗어나면 실패
        call terrain_attr_at            ; A5B7  A = 지형 속성
        cp   028h                       ; A5BA
        ret  z                          ; A5BC  깊은 곳: carry = 0
        scf                             ; A5BD  그 밖은 실패
        ret                             ; A5BE

; ---- hopper_calc_probe_point   A5BFh  (파일 065BFh)
; 객체에서 A 방향으로 C픽셀 떨어진 좌표를 구한다.
; 입력: IX = 객체, A = 방향(0 위, 1 아래, 2 왼쪽, 3 오른쪽), C = 거리.
; 출력: D = X, E = Y, carry = 1이면 화면 밖(아래쪽만 D0h, 나머지는 바이트 범위 기준). 파괴: A, F.
hopper_calc_probe_point:
        ld   e,(ix+003h)                ; A5BF  E = 객체 Y
        ld   d,(ix+005h)                ; A5C2  D = 객체 X
        dec  a                          ; A5C5
        jr   z,L_A5D2                   ; A5C6  방향 1: 아래
        dec  a                          ; A5C8
        jr   z,L_A5D9                   ; A5C9  방향 2: 왼쪽
        dec  a                          ; A5CB
        jr   z,L_A5DD                   ; A5CC  방향 3: 오른쪽
        ld   a,e                        ; A5CE  방향 0: 위
        sub  c                          ; A5CF  0보다 작아지면 carry
        ld   e,a                        ; A5D0
        ret                             ; A5D1
L_A5D2:
        ld   a,e                        ; A5D2
        add  a,c                        ; A5D3  아래쪽 좌표
        ld   e,a                        ; A5D4
        cp   0d0h                       ; A5D5  D0h 이상이면 화면 밖
        ccf                             ; A5D7  D0h 이상일 때 carry = 1이 되게 뒤집음
        ret                             ; A5D8
L_A5D9:
        ld   a,d                        ; A5D9
        sub  c                          ; A5DA  0보다 작아지면 carry
        ld   d,a                        ; A5DB
        ret                             ; A5DC
L_A5DD:
        ld   a,d                        ; A5DD
        add  a,c                        ; A5DE  FFh를 넘으면 carry
        ld   d,a                        ; A5DF
        ret                             ; A5E0

; ---- formation10_init_objA10_x4   A5E1h  (파일 065E1h)
; 편대 종류 10의 초기화: 편대 슬롯을 쓰지 않고 타입 10h 네 개를 바로 가로로 늘어놓는다(간격 10h픽셀, Y = 0).
; 입력: IX = 편대 슬롯, IX+06h = 배치 자료의 바이트(여기서는 전체가 첫 X). 호출: 뱅크 1 formation_init_table.
formation10_init_objA10_x4:
        ld   a,(ix+006h)                ; A5E1  첫 번째의 X
        ld   d,a                        ; A5E4
        ld   e,000h                     ; A5E5  Y = 0 (화면 위 끝)
        ld   b,004h                     ; A5E7  4개
L_A5E9:
        push bc                         ; A5E9
        push de                         ; A5EA
        ld   c,010h                     ; A5EB  타입 10h
        call object_a_alloc             ; A5ED  IX가 바뀌지만 이후 쓰지 않음
        pop  de                         ; A5F0
        ld   a,d                        ; A5F1
        add  a,010h                     ; A5F2  다음은 16픽셀 오른쪽
        ld   d,a                        ; A5F4
        pop  bc                         ; A5F5
        djnz L_A5E9                     ; A5F6  빈 칸이 없어도 네 번 모두 시도
        ret                             ; A5F8

; ---- objA_init_08   A5F9h  (파일 065F9h)
; 타입 08h의 초기화. 아무것도 하지 않는다. 쓰이지 않는 타입이다(스프라이트 수도 0).
objA_init_08:
        ret                             ; A5F9

; ---- objA_upd_08   A5FAh  (파일 065FAh)
; 타입 08h의 매 틱 갱신. 아무것도 하지 않는다.
objA_upd_08:
        ret                             ; A5FA

; ---- objA_init_10   A5FBh  (파일 065FBh)
; 적 타입 10h(땅속에서 솟는 머리, 스테이지 2·3·4·6)의 초기화. 숨은 상태로 시작한다. 끝은 아래로 이어진다.
; 입력: IX = 객체. 호출: 뱅크 1 tbl_obj_a_init.
objA_init_10:
        ld   hl,objA10_box              ; A5FB
        call obj_set_hitbox_kind3       ; A5FE  상자와 함께 +74h = 3(판정 없음)을 넣음
        ld   (ix+006h),000h             ; A601  속도로 움직이지 않음
        ld   a,(ix+015h)                ; A605  읽기만 하고 쓰지 않음 (바로 아래서 A를 지움)
        ld   (ix+015h),000h             ; A608  +15h = 생성 인자를 지움 (부숴도 아이템 없음)

; ---- turret10_enter_hidden   A60Ch  (파일 0660Ch)
; 포대를 숨긴다: 보이지 않고 맞지도 않는 채로 1Eh틱 기다리게 한다.
; 입력: IX = 객체. 파괴: A, F. 호출: objA_init_10에서 이어짐, objA_upd_10의 상태 4.
turret10_enter_hidden:
        xor  a                          ; A60C
        ld   (ix+010h),021h             ; A60D  모양 21h: 가장 낮게 솟은 그림
        ld   (ix+014h),a                ; A611  +14h = 0: 보이지 않음
        ld   (ix+017h),001h             ; A614  +17h = 솟는 단계, 1부터
        ld   (ix+025h),a                ; A618  첫 스프라이트의 색 0
        ld   (ix+02ah),a                ; A61B  둘째 스프라이트의 색 0
        ld   (ix+074h),003h             ; A61E  판정 없음
        ld   (ix+011h),01eh             ; A622  1Eh틱 숨어 있음
        ret                             ; A626

; ---- objA10_box   A627h-A62Ah  (파일 06627h, 4바이트)
; 타입 10h의 판정 상자(형식은 A05Ah와 같음).
objA10_box:
        db 0EDh,0F5h,18h,15h            ; A627  dY -13h, dX -0Bh, 높이 18h, 너비 15h

; ---- objA_upd_10   A62Bh  (파일 0662Bh)
; 적 타입 10h의 매 틱 갱신. 배경에 붙어 내려가며 솟기, 사격, 숨기를 되풀이한다.
; 상태: 0 숨음(1Eh틱), 1 솟기, 2 사격, 3 내려가기, 4 사라지기 직전. 입력: IX = 객체.
; 호출: 뱅크 1 tbl_obj_a_update.
objA_upd_10:
        call scroll_follow_y            ; A62B  배경과 함께 내려감
        ld   a,(ix+001h)                ; A62E  +01h = 상태
        dec  a                          ; A631
        jr   z,L_A64D                   ; A632  상태 1: 솟기
        dec  a                          ; A634
        jr   z,L_A665                   ; A635  상태 2: 사격
        dec  a                          ; A637
        jr   z,L_A677                   ; A638  상태 3: 내려가기
        jp   p,L_A68A                   ; A63A  상태 4: 사라지기 직전
        dec  (ix+011h)                  ; A63D  상태 0: 남은 숨는 시간
        ret  nz                         ; A640
        ld   (ix+014h),001h             ; A641  보이게 함
        ld   (ix+011h),004h             ; A645  4틱 뒤 첫 단계
        inc  (ix+001h)                  ; A649  상태 1로
        ret                             ; A64C

; 상태 1. 4틱마다 모양을 20h, 1Fh, 1Eh로 바꾸며 솟는다. 첫 단계부터 판정이 켜진다.
L_A64D:
        dec  (ix+011h)                  ; A64D  단계의 남은 틱
        ret  nz                         ; A650
        ld   (ix+074h),000h             ; A651  탄과 플레이어 모두 판정
        call turret10_set_step_shape    ; A655  단계에 맞는 모양, 타이머 4틱
        inc  (ix+017h)                  ; A658  다음 단계
        ld   a,(ix+017h)                ; A65B
        cp   004h                       ; A65E  단계 3까지 보였는가
        ret  c                          ; A660
        inc  (ix+001h)                  ; A661  상태 2로
        ret                             ; A664

; 상태 2. 다 솟고 4틱 뒤에 한 발 쏘고 상태 3으로 간다.
L_A665:
        dec  (ix+011h)                  ; A665
        ret  nz                         ; A668
        inc  (ix+001h)                  ; A669  상태 3으로
        ld   (ix+011h),008h             ; A66C  8틱 뒤 내려가기 시작
        ld   (ix+017h),002h             ; A670  단계 2(모양 1Fh)부터 거꾸로
        jp   enemy_fire_at_obj          ; A674  플레이어를 향해 발사

; 상태 3. 모양을 1Fh, 20h, 21h로 바꾸며 내려간다.
L_A677:
        dec  (ix+011h)                  ; A677
        ret  nz                         ; A67A
        call turret10_set_step_shape    ; A67B  단계에 맞는 모양, 타이머 4틱
        dec  (ix+017h)                  ; A67E  이전 단계
        ret  p                          ; A681  단계 0까지는 계속
        ld   (ix+074h),003h             ; A682  다 내려가면 판정 없음
        inc  (ix+001h)                  ; A686  상태 4로
        ret                             ; A689

; 상태 4. 4틱 뒤 완전히 숨고 처음으로 돌아간다.
L_A68A:
        dec  (ix+011h)                  ; A68A
        ret  nz                         ; A68D
        call turret10_enter_hidden      ; A68E  보이지 않게 하고 1Eh틱 대기
        ld   (ix+001h),000h             ; A691  상태 0으로
        ret                             ; A695

; ---- turret10_set_step_shape   A696h  (파일 06696h)
; 솟는 단계(+17h)에 맞는 모양을 넣고 타이머를 4틱으로 한다. 입력: IX = 객체. 파괴: A, F, HL. 호출: objA_upd_10.
turret10_set_step_shape:
        ld   hl,tbl_objA10_shape_step   ; A696
        ld   a,(ix+017h)                ; A699  +17h = 단계 0~3
        call add_hl_a                   ; A69C
        ld   a,(hl)                     ; A69F
        ld   (ix+010h),a                ; A6A0  +10h = 모양
        ld   (ix+011h),004h             ; A6A3  한 단계 4틱
        ret                             ; A6A7

; ---- tbl_objA10_shape_step   A6A8h-A6ABh  (파일 066A8h, 4바이트)
; 타입 10h의 단계별 모양 번호. 색인 = +17h(0 가장 낮음 ~ 3 다 솟음). 읽는 루틴: turret10_set_step_shape.
tbl_objA10_shape_step:
        db 21h,20h,1Fh,1Eh              ; A6A8  단계 0, 1, 2, 3

; ---- formation11_init_objA11   A6ACh  (파일 066ACh)
; 편대 종류 11의 초기화: 타입 11h 하나를 예약한다. 입력: IX = 편대 슬롯. 호출: 뱅크 1 formation_init_table.
formation11_init_objA11:
        ld   hl,formation_tpl_A6B2      ; A6AC  타입 11h 틀
        jp   formation_init_common      ; A6AF

; ---- formation_tpl_A6B2   A6B2h-A6B7h  (파일 066B2h, 6바이트)
; 편대 틀(형식은 A112h와 같음).
formation_tpl_A6B2:
        db 01h,01h,00h,11h,00h,00h      ; A6B2  1개, 1틱 뒤, 타입 11h, Y 0

; ---- objA_init_11   A6B8h  (파일 066B8h)
; 적 타입 11h(손가락이나 풀 같은 모양, 스테이지 2·5)의 초기화. 벽을 피해 배회하는 적이다.
; 입력: IX = 객체. 호출: 뱅크 1 tbl_obj_a_init.
objA_init_11:
        call free_if_near_after_column_change; A6B8  열 변경 직후용. 타이머를 켜는 코드가 없어 효과 없음
        ld   hl,objA11_box              ; A6BB
        call obj_set_hitbox             ; A6BE
        ld   hl,objA11_param            ; A6C1
        call obj_load_motion_template   ; A6C4
        ld   (ix+006h),001h             ; A6C7  속도 적용을 켬: 내려오며 등장
        ld   b,020h                     ; A6CB  첫 사격까지의 기본 틱
        jp   fire_timer_reload          ; A6CD  +61h = 기본값 + 난수(0~0Fh) - 랭크 x 2

; ---- objA11_param   A6D0h-A6DAh  (파일 066D0h, 11바이트)
; 타입 11h의 이동 템플릿(형식은 A04Fh와 같음).
objA11_param:
        db 80h,01h,00h,00h,00h,00h,00h,00h,00h,22h,10h      ; A6D0  Y 속도 0180h(1.5), 모양 22h, 10h틱

; ---- objA11_box   A6DBh-A6DEh  (파일 066DBh, 4바이트)
; 타입 11h의 판정 상자(형식은 A05Ah와 같음).
objA11_box:
        db 0EDh,0F5h,18h,15h            ; A6DB  dY -13h, dX -0Bh, 높이 18h, 너비 15h

; ---- objA_upd_11   A6DFh  (파일 066DFh)
; 적 타입 11h의 매 틱 갱신. 멈췄거나 가로로 갈 때는 배경과 함께 내려가고, 세로로 갈 때는 제 속도로만 움직인다.
; 상태: 0 내려오며 등장, 1 방향 고르기, 2 이동(최대 20h틱). 입력: IX = 객체. 호출: 뱅크 1 tbl_obj_a_update.
objA_upd_11:
        ld   bc,02208h                  ; A6DF  모양 22h/23h를 8틱마다 번갈아
        call anim_two_frames            ; A6E2
        call obj_a11_fire_tick          ; A6E5  랭크 0에서도 쏨
        xor  a                          ; A6E8
        cp   (ix+006h)                  ; A6E9  +06h = 0이면 멈춰 있음
        jr   z,L_A6F3                   ; A6EC  멈춤: 배경을 따라감
        cp   (ix+008h)                  ; A6EE  Y 속도의 상위 바이트
        jr   nz,L_A6F6                  ; A6F1  0이 아니면 세로로 이동 중
L_A6F3:
        call scroll_follow_y            ; A6F3  Y에 스크롤을 더함
L_A6F6:
        ld   a,(ix+001h)                ; A6F6  +01h = 상태
        call jump_inline_table          ; A6F9  바로 뒤 표에서 상태 0~2의 처리기로 점프

; ---- b03_jtab_A6FC   A6FCh-A701h  (파일 066FCh, 6바이트)
; 타입 11h의 상태 처리기 표. A6F9h의 jump_inline_table이 읽는다. 색인 = 상태(0부터).
b03_jtab_A6FC:
        dw wander_st0_initial_wait      ; A6FC  상태 0: 등장
        dw wander_st1_choose_dir        ; A6FE  상태 1: 방향 고르기
        dw wander_st2_move              ; A700  상태 2: 이동

; ---- wander_st0_initial_wait   A702h  (파일 06702h)
; 상태 0. 10h틱 동안 내려온 뒤 상태 1로 간다.
wander_st0_initial_wait:
        dec  (ix+011h)                  ; A702  남은 등장 시간
        ret  nz                         ; A705
        ld   (ix+011h),020h             ; A706  상태 1이 다시 넣는 값
        ld   (ix+07bh),000h             ; A70A  +7Bh = 방향 고르기 횟수
        jr   L_A71D                     ; A70E

; ---- wander_st1_choose_dir   A710h  (파일 06710h)
; 상태 1. 멈춰서 방향을 고르고 상태 2로 간다.
wander_st1_choose_dir:
        ld   (ix+006h),000h             ; A710  속도 적용을 끔. 이동은 상태 2가 다시 켬
        ld   (ix+011h),020h             ; A714  한 번에 최대 20h틱 이동
        call wander_choose_dir          ; A718  X, Y 속도를 정함
        jr   L_A71D                     ; A71B  바로 다음 줄로 가므로 없어도 되는 점프

; 다음 상태로 간다.
L_A71D:
        inc  (ix+001h)                  ; A71D  상태 0에서 1로, 1에서 2로
        ret                             ; A720

; 이전 상태로 돌아간다. 이동(상태 2)을 마치고 방향을 다시 고를 때 쓴다.
L_A721:
        dec  (ix+001h)                  ; A721  상태 2에서 1로
        ret                             ; A724

; ---- wander_reset_state   A725h  (파일 06725h)
; 상태를 0으로 되돌린다. 호출하는 코드를 찾지 못함.
wander_reset_state:
        xor  a                          ; A725
        ld   (ix+001h),a                ; A726  상태 0
        ret                             ; A729

; ---- wander_advance_choice_counter   A72Ah  (파일 0672Ah)
; 방향 고르기 횟수(+7Bh)를 0~3에서 돌린다. 출력: A = 새 값, 0이면 zero. 파괴: F.
wander_advance_choice_counter:
        ld   a,(ix+07bh)                ; A72A
        inc  a                          ; A72D  다음 횟수
        and  003h                       ; A72E  네 번에 한 번 0이 됨
        ld   (ix+07bh),a                ; A730
        ret                             ; A733

; ---- obj_a11_fire_tick   A734h  (파일 06734h)
; 타입 11h의 사격 타이머. +61h가 0이 되면 다시 채우고 플레이어를 향해 쏜다. 입력: IX = 객체.
; 공용 fire_timer_tick과 달리 랭크 0에서도 쏜다.
obj_a11_fire_tick:
        dec  (ix+061h)                  ; A734  +61h = 사격 타이머
        ret  nz                         ; A737
        ld   b,030h                     ; A738  간격의 기본값 30h
        call fire_timer_reload          ; A73A  난수를 더하고 랭크 x 2를 뺌
        jp   enemy_fire_at_obj          ; A73D

; ---- wander_st2_move   A740h  (파일 06740h)
; 상태 2. 벽에 닿거나 20h틱이 지나면 상태 1로 돌아가 방향을 다시 고른다.
wander_st2_move:
        call wander_step_check_wall     ; A740  carry = 벽
        jr   c,L_A721                   ; A743  벽: 다시 고르기
        dec  (ix+011h)                  ; A745  남은 이동 틱
        jr   z,L_A721                   ; A748  시간이 다 됨: 다시 고르기
        ret                             ; A74A

; ---- wander_choose_dir   A74Bh  (파일 0674Bh)
; 이동 방향을 고른다. 네 번에 한 번은 플레이어 쪽(가로 먼저), 나머지 세 번은 난수다. 입력: IX = 객체.
wander_choose_dir:
        call wander_advance_choice_counter; A74B  횟수를 늘림
        ld   a,(ix+07bh)                ; A74E  0이면 플레이어를 쫓을 차례
        or   a                          ; A751
        jr   nz,L_A782                  ; A752  1~3: 난수로 고르기
        call wander_turn_toward_player_x; A754  가로 방향으로 쫓기
        ret  nz                         ; A757  X가 달라 방향이 정해짐
        call wander_turn_toward_player_y; A758  X가 같으면 세로로 쫓기
        ret  nz                         ; A75B
        jr   wander_turn_toward_player_x; A75C  둘 다 같음: 속도를 바꾸지 않고 돌아감

; ---- wander_turn_toward_player_x   A75Eh  (파일 0675Eh)
; 플레이어가 있는 좌우 방향으로 속도를 정한다. 입력: IX = 객체. 출력: X가 같으면 zero(속도 그대로), 아니면 NZ.
wander_turn_toward_player_x:
        call cmp_player_x               ; A75E  플레이어 X와 객체 X 비교
        ret  z                          ; A761  같으면 아무것도 하지 않음
        jr   nc,L_A76A                  ; A762  플레이어가 오른쪽
        call wander_set_velocity_left   ; A764  플레이어가 왼쪽
        or   001h                       ; A767  NZ로 만들어 정해졌음을 알림
        ret                             ; A769
L_A76A:
        call wander_set_velocity_right  ; A76A  오른쪽 속도
        or   001h                       ; A76D  NZ로 만들어 정해졌음을 알림
        ret                             ; A76F

; ---- wander_turn_toward_player_y   A770h  (파일 06770h)
; 플레이어가 있는 위아래 방향으로 속도를 정한다. 입력과 출력은 A75Eh와 같다(기준은 Y).
wander_turn_toward_player_y:
        call cmp_player_y               ; A770  플레이어 Y와 객체 Y 비교
        ret  z                          ; A773  같으면 아무것도 하지 않음
        jr   nc,L_A77C                  ; A774  플레이어가 아래
        call wander_set_velocity_up     ; A776  위로 가는 속도
        or   001h                       ; A779  NZ로 만듦
        ret                             ; A77B
L_A77C:
        call wander_set_velocity_down   ; A77C  아래로 가는 속도
        or   001h                       ; A77F  NZ로 만듦
        ret                             ; A781

; 난수로 여덟 가지 중 하나를 고른다: 오른쪽 2, 왼쪽 2, 아래 1, 위 1, 플레이어 쪽 세로 1, 플레이어 쪽 가로 1.
L_A782:
        call rnd                        ; A782
        and  007h                       ; A785  난수 0~7
        call jump_inline_table          ; A787  바로 뒤 표에서 난수 0~7의 루틴으로 점프

; ---- b03_jtab_A78A   A78Ah-A799h  (파일 0678Ah, 16바이트)
; 난수로 고르는 이동 방향 표. A787h의 jump_inline_table이 읽는다. 색인 = 난수 & 7(0부터).
b03_jtab_A78A:
        dw wander_set_velocity_right            ; A78A  오른쪽
        dw wander_set_velocity_right            ; A78C  오른쪽
        dw wander_set_velocity_left     ; A78E  왼쪽
        dw wander_set_velocity_left     ; A790  왼쪽
        dw wander_set_velocity_down     ; A792  아래
        dw wander_set_velocity_up       ; A794  위
        dw wander_turn_toward_player_y          ; A796  플레이어 쪽 위아래
        dw wander_turn_toward_player_x          ; A798  플레이어 쪽 좌우

; ---- wander_set_velocity_up   A79Ah  (파일 0679Ah)
; 위로 가는 속도를 넣는다. 입력: IX = 객체. 파괴: DE, HL.
wander_set_velocity_up:
        ld   hl,tbl_wander_velocity     ; A79A  위: X 0, Y -2.0
        jr   L_A7AC                     ; A79D

; ---- wander_set_velocity_down   A79Fh  (파일 0679Fh)
; 아래로 가는 속도를 넣는다.
wander_set_velocity_down:
        ld   hl,tbl_wander_velocity_1   ; A79F  아래: X 0, Y +2.0
        jr   L_A7AC                     ; A7A2

; ---- wander_set_velocity_right   A7A4h  (파일 067A4h)
; 오른쪽으로 가는 속도를 넣는다. 플레이어가 오른쪽에 있거나 난수가 0·1일 때 쓴다.
wander_set_velocity_right:
        ld   hl,tbl_wander_velocity_2   ; A7A4  오른쪽: X +2.0, Y 0
        jr   L_A7AC                     ; A7A7

; ---- wander_set_velocity_left   A7A9h  (파일 067A9h)
; 왼쪽으로 가는 속도를 넣는다. 플레이어가 왼쪽에 있거나 난수가 2·3일 때 쓴다.
wander_set_velocity_left:
        ld   hl,tbl_wander_velocity_3   ; A7A9  왼쪽: X -2.0, Y 0
L_A7AC:
        ld   e,(hl)                     ; A7AC  HL의 {X 속도, Y 속도}를 읽음. 먼저 X
        inc  hl                         ; A7AD
        ld   d,(hl)                     ; A7AE
        inc  hl                         ; A7AF
        push hl                         ; A7B0
        call set_vx                     ; A7B1  +09h/+0Ah에 저장
        pop  hl                         ; A7B4  이어서 Y 속도
        ld   e,(hl)                     ; A7B5
        inc  hl                         ; A7B6
        ld   d,(hl)                     ; A7B7
        jp   set_vy                     ; A7B8  +07h/+08h에 저장

; ---- tbl_wander_velocity   A7BBh-A7CAh  (파일 067BBh, 16바이트)
; 타입 11h의 방향별 속도 {X 속도, Y 속도}(각 8.8 워드) 네 벌. 위, 아래, 오른쪽, 왼쪽 순서다. 읽는 곳: A7ACh.
tbl_wander_velocity:
        dw 0000h                        ; A7BB  위: X 속도 0
        dw 0FE00h                       ; A7BD  위: Y 속도 -2.0
tbl_wander_velocity_1:
        dw 0000h                        ; A7BF  아래: X 속도 0
        dw 0200h                        ; A7C1  아래: Y 속도 +2.0
tbl_wander_velocity_2:
        dw 0200h                        ; A7C3  오른쪽: X 속도 +2.0
        dw 0000h                        ; A7C5  오른쪽: Y 속도 0
tbl_wander_velocity_3:
        dw 0FE00h                       ; A7C7  왼쪽: X 속도 -2.0
        dw 0000h                        ; A7C9  왼쪽: Y 속도 0

; ---- wander_step_check_wall   A7CBh  (파일 067CBh)
; 다음 틱의 위치에서 벽에 닿는지 본다. 오른쪽 아래(+8, +8)와 왼쪽 위(-8, -8) 두 점을 조사한다.
; 입력: IX = 객체. 출력: carry = 1이면 벽(속도 적용도 끔), 0이면 이동 가능(속도 적용 켬). 파괴: A, B, DE, HL.
wander_step_check_wall:
        ld   (ix+006h),001h             ; A7CB  +06h = 1: 속도 적용을 켬
        ld   b,008h                     ; A7CF  첫 점은 중심에서 +8
        ld   a,(ix+008h)                ; A7D1  Y 속도의 정수부
        add  a,b                        ; A7D4
        ld   l,a                        ; A7D5  L = Y 변위
        ld   a,(ix+00ah)                ; A7D6  X 속도의 정수부
        add  a,b                        ; A7D9
        ld   h,a                        ; A7DA  H = X 변위
        ld   e,(ix+003h)                ; A7DB  E = 객체 Y
        ld   d,(ix+005h)                ; A7DE  D = 객체 X
        add  hl,de                      ; A7E1  X와 Y를 한꺼번에 더함
        push de                         ; A7E2
        ex   de,hl                      ; A7E3  D = X, E = Y로 맞춤
        call terrain_solid_at           ; A7E4  carry = 막힌 타일(속성 bit0)
        pop  de                         ; A7E7
        jr   c,L_A7FC                   ; A7E8  막힘
        ld   b,0f8h                     ; A7EA  둘째 점은 중심에서 -8
        ld   a,(ix+008h)                ; A7EC
        add  a,b                        ; A7EF
        ld   l,a                        ; A7F0  L = Y 변위
        ld   a,(ix+00ah)                ; A7F1
        add  a,b                        ; A7F4
        ld   h,a                        ; A7F5  H = X 변위
        add  hl,de                      ; A7F6  Y 합의 자리올림이 X에 1 더해질 수 있음
        ex   de,hl                      ; A7F7
        call terrain_solid_at           ; A7F8
        ret  nc                         ; A7FB  두 점 모두 비었으면 이동
L_A7FC:
        xor  a                          ; A7FC
        ld   (ix+006h),a                ; A7FD  멈춤: 속도 적용을 끔
        scf                             ; A800  carry = 1: 벽
        ret                             ; A801

; ---- objA_init_12   A802h  (파일 06802h)
; 적 타입 12h(날벌레 모양, 스테이지 1·3·4)의 초기화. 나온 순간의 플레이어 위치로 곧장 날아간다.
; 입력: IX = 객체. 호출: 뱅크 1 tbl_obj_a_init.
objA_init_12:
        call obj_a12_init_common        ; A802  사격 지연, 상자, 시작 X
        ld   a,080h                     ; A805  속력 80h + 랭크
        call aim_velocity_at_player     ; A807  플레이어를 향한 X, Y 속도
        ld   (ix+00bh),000h             ; A80A  가속 끔
        ld   (ix+010h),024h             ; A80E  모양 24h
        ret                             ; A812

; ---- objA_upd_12   A813h  (파일 06813h)
; 적 타입 12h의 매 틱 갱신. 날갯짓과 사격만 한다. 이동은 뱅크 1이 속도로 처리한다.
objA_upd_12:
        ld   bc,02404h                  ; A813  모양 24h/25h를 4틱마다 번갈아
        call anim_two_frames            ; A816
        jp   obj_a_high_rank_fire_tick  ; A819  랭크 0Ch 이상에서만 쏨

; ---- objA_init_14   A81Ch  (파일 0681Ch)
; 적 타입 14h(세 갈래 회전체, 스테이지 4·5·6)의 초기화. 좌우 가장자리에서 튕기며 위로 오른다.
; 입력: IX = 객체. 호출: 뱅크 1 tbl_obj_a_init.
objA_init_14:
        ld   hl,objA14_param            ; A81C
        call objA_load_tpl_and_column   ; A81F  이동 값, 사격 지연, 상자, 시작 X
        ld   a,(ix+005h)                ; A822
        sra  a                          ; A825  산술 이동: 30h, 50h, B0h, D0h가 18h, 28h, D8h, E8h로
        ld   (ix+005h),a                ; A827
        cp   080h                       ; A82A  화면 왼쪽인가
        ld   de,00220h                  ; A82C  오른쪽에서 나오면 +2.125(바깥쪽)로 시작
        jr   nc,L_A834                  ; A82F  오른쪽 절반
        ld   de,0fde0h                  ; A831  왼쪽에서 나오면 -2.125(바깥쪽)로 시작
L_A834:
        jp   set_vx                     ; A834  가장자리에서 곧 반대로 튕김

; ---- objA14_param   A837h-A841h  (파일 06837h, 11바이트)
; 타입 14h의 이동 템플릿(형식은 A04Fh와 같음).
objA14_param:
        db 80h,0FEh,00h,00h,00h,00h,00h,00h,00h,28h,00h     ; A837  Y 속도 FE80h(-1.5, 위로), 모양 28h

; ---- objA_upd_14   A842h  (파일 06842h)
; 적 타입 14h의 매 틱 갱신. 효과음을 내며 오르고, 좌우 가장자리에 닿으면 X 속도를 뒤집는다.
; 입력: IX = 객체. 호출: 뱅크 1 tbl_obj_a_update.
objA_upd_14:
        ld   a,(g_snd_ch0_id)           ; A842  채널 0에서 재생 중인 소리
        or   a                          ; A845
        jr   z,L_A852                   ; A846  아무것도 없으면 효과음을 내지 않음
        ld   a,(g_snd_ch3_id)           ; A848  채널 3의 소리
        ld   b,a                        ; A84B
        ld   a,00fh                     ; A84C  0Fh = 이 적의 효과음
        cp   b                          ; A84E
        call nz,sound_request_filtered  ; A84F  이미 나고 있지 않을 때만 요청
L_A852:
        ld   bc,02804h                  ; A852  모양 28h/29h를 4틱마다 번갈아
        call anim_two_frames            ; A855
        call obj_a_high_rank_fire_tick  ; A858  랭크 0Ch 이상에서만 쏨
        call obj_a14_reached_side_edge  ; A85B  진행 방향의 가장자리에 닿았는가
        ret  nc                         ; A85E  아니면 그대로
        ld   e,(ix+009h)                ; A85F  X 속도
        ld   d,(ix+00ah)                ; A862
        call neg_de                     ; A865  부호 반전
        jp   set_vx                     ; A868  반대쪽으로

; ---- obj_a14_reached_side_edge   A86Bh  (파일 0686Bh)
; 진행 방향의 화면 가장자리에 닿았는지 본다. 입력: IX = 객체.
; 출력: carry = 1이면 닿음(왼쪽으로 가며 X < 20h, 오른쪽으로 가며 X >= E0h). 파괴: A.
obj_a14_reached_side_edge:
        ld   a,(ix+005h)                ; A86B
        bit  7,(ix+00ah)                ; A86E  X 속도의 부호
        jr   z,L_A877                   ; A872  오른쪽으로 가는 중
        cp   020h                       ; A874  왼쪽: 20h 미만이면 carry
        ret                             ; A876
L_A877:
        cp   0e0h                       ; A877  오른쪽 경계 E0h
        ccf                             ; A879  E0h 이상일 때 carry가 되게 뒤집음
        ret                             ; A87A

; ---- obj_a_high_rank_fire_tick   A87Bh  (파일 0687Bh)
; 랭크가 0Ch 이상일 때만 도는 사격 타이머. +17h가 0이 되면 다시 채우고 쏜다.
; 입력: IX = 객체. 호출: objA_upd_12, objA_upd_14.
obj_a_high_rank_fire_tick:
        ld   a,(g_rank)                 ; A87B
        cp   00ch                       ; A87E  랭크 0Ch 미만은 쏘지 않음
        ret  c                          ; A880
        dec  (ix+017h)                  ; A881  +17h = 사격 타이머
        ret  nz                         ; A884
        call obj_a_reload_fire_delay_30 ; A885  기본값 30h로 다시 채움
        jp   enemy_fire_at_obj_not_near ; A888  가까우면 쏘지 않는 조건으로 발사

; ---- obj_a_reload_fire_delay_30   A88Bh  (파일 0688Bh)
; 사격 지연을 기본값 30h로 정한다. 아래로 이어진다.
obj_a_reload_fire_delay_30:
        ld   c,030h                     ; A88B  기본값 30h

; ---- obj_a_set_random_fire_delay   A88Dh  (파일 0688Dh)
; 사격 지연을 정한다: +17h = C + 난수(0~7) - 랭크 x 2, 최소 6.
; 입력: IX = 객체, C = 기본값. 파괴: A, C, F.
obj_a_set_random_fire_delay:
        ld   a,r                        ; A88D  R 레지스터를 난수로
        and  007h                       ; A88F  난수 0~7
        add  a,c                        ; A891
        ld   c,a                        ; A892  C = 기본값 + 난수
        ld   a,(g_rank)                 ; A893
        add  a,a                        ; A896  랭크 x 2
        sub  c                          ; A897
        neg                             ; A898  부호를 뒤집어 C - 랭크 x 2
        ld   c,a                        ; A89A
        cp   006h                       ; A89B  부호 있는 비교: 6보다 작은가
        jp   p,L_A8A2                   ; A89D  6 이상이면 그대로
        ld   c,006h                     ; A8A0  최소 6틱
L_A8A2:
        ld   (ix+017h),c                ; A8A2
        ret                             ; A8A5

; ---- objA_load_tpl_and_column   A8A6h  (파일 068A6h)
; 이동 템플릿을 넣고 이어서 사격 지연, 상자, 시작 X까지 정한다. 입력: IX = 객체, HL = 템플릿. 호출: objA_init_14.
objA_load_tpl_and_column:
        call obj_load_motion_template   ; A8A6  11바이트를 IX+07h~11h에 복사

; ---- obj_a12_init_common   A8A9h  (파일 068A9h)
; 타입 12h와 14h의 공통 초기화: 사격 지연과 판정 상자를 넣는다. 아래 objA_set_column_x로 이어진다.
obj_a12_init_common:
        ld   c,010h                     ; A8A9  첫 사격은 기본값 10h로 빠르게
        call obj_a_set_random_fire_delay; A8AB
        ld   hl,objA12_box              ; A8AE  두 타입이 같은 상자를 씀
        call obj_set_hitbox             ; A8B1

; ---- objA_set_column_x   A8B4h  (파일 068B4h)
; 시작 X를 네 자리에서 돌아가며 정한다. 나올 때마다 다음 자리로 넘어가고 여러 타입이 순환 색인을 함께 쓴다.
; 입력: IX = 객체. 파괴: A, BC, F, HL. 호출: A8A9h에서 이어짐, 뱅크 2 objA_init_06과 objA_init_09.
objA_set_column_x:
        ld   hl,g_objA12_x_idx          ; A8B4
        inc  (hl)                       ; A8B7  먼저 늘리고 읽으므로 첫 값은 색인 1(50h)
        ld   a,(hl)                     ; A8B8
        and  003h                       ; A8B9  네 자리 순환
        ld   hl,tbl_objA_column_x       ; A8BB
        call add_hl_a                   ; A8BE
        ld   a,(hl)                     ; A8C1
        ld   (ix+005h),a                ; A8C2  X 좌표
        jp   free_if_near_after_column_change; A8C5  열 변경 직후용. 타이머를 켜는 코드가 없어 효과 없음

; ---- objA12_box   A8C8h-A8CBh  (파일 068C8h, 4바이트)
; 타입 12h와 14h의 판정 상자(형식은 A05Ah와 같음).
objA12_box:
        db 0EDh,0F5h,18h,15h            ; A8C8  dY -13h, dX -0Bh, 높이 18h, 너비 15h

; ---- tbl_objA_column_x   A8CCh-A8CFh  (파일 068CCh, 4바이트)
; 시작 X 4개. 색인 = g_objA12_x_idx & 3(0부터). 읽는 루틴: objA_set_column_x.
tbl_objA_column_x:
        db 30h,50h,0B0h,0D0h            ; A8CC  왼쪽 둘, 오른쪽 둘

; ---- objA_init_13   A8D0h  (파일 068D0h)
; 적 타입 13h(해골, 스테이지 2·5·6)의 초기화. 정해진 점을 향해 날다가 도중에 플레이어 쪽으로 방향을 바꾼다.
; 입력: IX = 객체. 호출: 뱅크 1 tbl_obj_a_init.
; 버그: 표의 기록은 3바이트인데 색인은 2씩 커져서, 네 번 중 두 번은 어긋난 자리를 읽는다.
; 실제 {타이머, 목표 Y, 목표 X}: {18h,50h,30h}, {30h,28h,70h}, {70h,D0h,18h}, {18h,50h,D0h}.
objA_init_13:
        call free_if_near_after_column_change; A8D0  열 변경 직후용. 타이머를 켜는 코드가 없어 효과 없음
        ld   hl,objA13_box              ; A8D3
        call obj_set_hitbox             ; A8D6
        ld   (ix+010h),026h             ; A8D9  모양 26h
        ld   hl,g_autospawn_x_idx2      ; A8DD  자동 출현과 함께 쓰는 순환 색인
        inc  (hl)                       ; A8E0
        ld   a,(hl)                     ; A8E1
        and  003h                       ; A8E2  경로 번호 0~3
        add  a,a                        ; A8E4  x 2. 기록이 3바이트이므로 x 3이어야 함
        ld   hl,tbl_objA13_variant      ; A8E5
        call add_hl_a                   ; A8E8
        ld   a,(hl)                     ; A8EB
        ld   (ix+011h),a                ; A8EC  +11h = 방향을 바꿀 때까지의 틱
        inc  hl                         ; A8EF
        ld   c,(hl)                     ; A8F0  C = 목표 Y
        inc  hl                         ; A8F1
        ld   b,(hl)                     ; A8F2  B = 목표 X
        ld   a,090h                     ; A8F3  속력 90h (랭크를 더하지 않음)
        jp   aim_velocity_at_point      ; A8F5  그 점을 향한 속도를 넣음

; ---- tbl_objA13_variant   A8F8h-A903h  (파일 068F8h, 12바이트)
; 타입 13h의 경로 기록 4개. 한 기록은 {방향 전환까지 틱, 목표 Y, 목표 X} 3바이트로 보인다. 읽는 곳: A8E5h.
; 읽는 간격이 2바이트여서 기록이 겹쳐 읽히고, 마지막 기록(A901h~A903h)은 읽히지 않는다.
tbl_objA13_variant:
        db 18h,50h,30h                  ; A8F8  18h틱, Y 50h, X 30h
        db 28h,70h,0D0h                 ; A8FB  28h틱, Y 70h, X D0h
        db 18h,50h,0D0h                 ; A8FE  18h틱, Y 50h, X D0h
        db 28h,70h,30h                  ; A901  28h틱, Y 70h, X 30h (읽히지 않음)

; ---- objA13_box   A904h-A907h  (파일 06904h, 4바이트)
; 타입 13h의 판정 상자(형식은 A05Ah와 같음).
objA13_box:
        db 0EDh,0F5h,18h,15h            ; A904  dY -13h, dX -0Bh, 높이 18h, 너비 15h

; ---- objA_upd_13   A908h  (파일 06908h)
; 적 타입 13h의 매 틱 갱신. +11h틱 뒤 한 번만 플레이어 쪽으로 방향을 바꾼다. 입력: IX = 객체.
objA_upd_13:
        ld   a,(ix+001h)                ; A908  +01h = 상태
        dec  a                          ; A90B
        ret  z                          ; A90C  상태 1: 이미 바꿈. 곧장 날기만 함
        dec  (ix+011h)                  ; A90D  방향 전환까지 남은 틱
        ret  nz                         ; A910
        inc  (ix+001h)                  ; A911  상태 1로
        ld   a,090h                     ; A914  속력 90h + 랭크
        jp   aim_velocity_at_player     ; A916

; ---- formation12_init_objA15   A919h  (파일 06919h)
; 편대 종류 12의 초기화: 타입 15h 하나를 예약한다. 입력: IX = 편대 슬롯. 호출: 뱅크 1 formation_init_table.
formation12_init_objA15:
        ld   hl,formation_tpl_A91F      ; A919  타입 15h 틀
        jp   formation_init_common      ; A91C

; ---- formation_tpl_A91F   A91Fh-A924h  (파일 0691Fh, 6바이트)
; 편대 틀(형식은 A112h와 같음).
formation_tpl_A91F:
        db 01h,01h,00h,15h,00h,00h      ; A91F  1개, 1틱 뒤, 타입 15h, Y 0

; ---- objA_init_15   A925h  (파일 06925h)
; 적 타입 15h(회색 바위, 스테이지 1~6)의 초기화. 가만히 있다가 플레이어가 다가오면 옆으로 돌진한다.
; 입력: IX = 객체. 호출: 뱅크 1 tbl_obj_a_init.
objA_init_15:
        ld   hl,objA15_box              ; A925
        call obj_set_hitbox             ; A928
        ld   (ix+006h),000h             ; A92B  속도 적용을 끔: 돌진할 때 켬
        ld   hl,objA15_param            ; A92F
        jp   obj_load_motion_template   ; A932

; ---- objA15_param   A935h-A93Fh  (파일 06935h, 11바이트)
; 타입 15h의 이동 템플릿(형식은 A04Fh와 같음).
objA15_param:
        db 00h,00h,00h,04h,00h,00h,00h,00h,00h,2Ah,10h      ; A935  X 속도 0400h(+4), 모양 2Ah, 10h틱

; ---- objA15_box   A940h-A943h  (파일 06940h, 4바이트)
; 타입 15h의 판정 상자(형식은 A05Ah와 같음). 다른 적보다 작다.
objA15_box:
        db 0F1h,0F8h,10h,10h            ; A940  dY -0Fh, dX -08h, 높이 10h, 너비 10h

; ---- objA_upd_15   A944h  (파일 06944h)
; 적 타입 15h의 매 틱 갱신. 상태 0 매복, 1 떨며 기다림, 2 돌진(10h틱, 64픽셀), 3 멈춤(이후 배경만 따라감).
; 입력: IX = 객체. 호출: 뱅크 1 tbl_obj_a_update.
objA_upd_15:
        call hit_sound                  ; A944  피해를 입은 틱이면 효과음 10h
        call scroll_follow_y            ; A947  배경과 함께 내려감
        ld   a,(ix+001h)                ; A94A  +01h = 상태
        dec  a                          ; A94D
        jr   z,L_A962                   ; A94E  상태 1: 떨기
        dec  a                          ; A950
        jr   z,L_A97E                   ; A951  상태 2: 돌진
        ret  p                          ; A953  상태 3 이상: 아무것도 하지 않음
        call abs_dy_player              ; A954  상태 0: 플레이어와의 세로 거리
        cp   030h                       ; A957  30h픽셀 안으로 들어왔는가
        ret  nc                         ; A959
        inc  (ix+001h)                  ; A95A  상태 1로
        ld   (ix+011h),010h             ; A95D  돌진할 틱 수
        ret                             ; A961

; 상태 1. 제자리에서 떨다가 세로 10h, 가로 40h픽셀 안에 플레이어가 들어오면 그쪽으로 돌진한다.
L_A962:
        call obj_a15_shake_x            ; A962  좌우로 1픽셀씩 떪
        call abs_dy_player              ; A965
        cp   010h                       ; A968  세로로 거의 나란한가
        ret  nc                         ; A96A
        call abs_dx_player              ; A96B
        cp   040h                       ; A96E  가로 40h픽셀 안인가
        ret  nc                         ; A970
        inc  (ix+001h)                  ; A971  상태 2로
        inc  (ix+006h)                  ; A974  +06h = 1: 속도 적용을 켬
        call cmp_player_x               ; A977  carry = 플레이어가 왼쪽
        ret  nc                         ; A97A  오른쪽이면 +4 그대로
        jp   neg_vx                     ; A97B  왼쪽이면 X 속도 부호 반전

; 상태 2. 구르는 모양으로 10h틱 달린 뒤 멈춘다. 다시 움직이지는 않는다.
L_A97E:
        ld   bc,02a04h                  ; A97E  모양 2Ah/2Bh를 4틱마다 번갈아
        call anim_two_frames            ; A981
        dec  (ix+011h)                  ; A984  남은 돌진 틱
        ret  nz                         ; A987
        inc  (ix+001h)                  ; A988  상태 3으로
        dec  (ix+006h)                  ; A98B  +06h = 0: 멈춤
        ret                             ; A98E

; ---- obj_a15_shake_x   A98Fh  (파일 0698Fh)
; X를 1픽셀씩 흔든다. 2프레임은 오른쪽, 다음 2프레임은 왼쪽이다. 입력: IX = 객체. 파괴: A, F. 호출: objA_upd_15.
obj_a15_shake_x:
        ld   a,(g_play_frame_counter)   ; A98F
        and  002h                       ; A992  2프레임마다 바뀌는 비트
        ld   a,001h                     ; A994  오른쪽 +1
        jr   z,L_A99A                   ; A996
        neg                             ; A998  왼쪽 -1
L_A99A:
        add  a,(ix+005h)                ; A99A  X에 더함
        ld   (ix+005h),a                ; A99D
        ret                             ; A9A0

; ---- spawn_3_objA16_near_player   A9A1h  (파일 069A1h)
; 플레이어 둘레에 타입 16h 세 개를 만든다. 좌우 중 화면이 더 넓게 남은 쪽에 놓는다. 입력: 없음.
; 부르는 곳은 뱅크 1 659Fh(call_b03_a9a1_if_c4c8_cf16)뿐이고, 그 루틴을 호출하는 코드는 찾지 못했다.
spawn_3_objA16_near_player:
        ld   bc,00316h                  ; A9A1  B = 3개, C = 타입 16h
        ld   hl,tbl_objA_spawn_offsets  ; A9A4  {dY, dX} 3벌
L_A9A7:
        push bc                         ; A9A7
        ld   a,(g_player_y)             ; A9A8  플레이어 Y + dY
        add  a,(hl)                     ; A9AB
        ld   e,a                        ; A9AC  E = 만들 Y
        inc  hl                         ; A9AD
        ld   a,(g_player_x)             ; A9AE
        ld   b,a                        ; A9B1
        cp   080h                       ; A9B2  플레이어가 화면 왼쪽 절반인가
        ld   a,(hl)                     ; A9B4  dX (ld는 carry를 바꾸지 않음)
        jr   c,L_A9B9                   ; A9B5  왼쪽 절반이면 오른쪽에 놓음
        neg                             ; A9B7  오른쪽 절반이면 왼쪽에 놓음
L_A9B9:
        add  a,b                        ; A9B9
        ld   d,a                        ; A9BA  D = 만들 X
        push hl                         ; A9BB
        call object_a_alloc             ; A9BC  타입 C인 객체를 (D, E)에 만듦
        pop  hl                         ; A9BF
        inc  hl                         ; A9C0  다음 벌로
        pop  bc                         ; A9C1
        djnz L_A9A7                     ; A9C2
        ret                             ; A9C4

; ---- tbl_objA_spawn_offsets   A9C5h-A9CAh  (파일 069C5h, 6바이트)
; 타입 16h 세 개를 만들 자리 {dY, dX}. 플레이어 기준이며 dX는 화면 안쪽 방향이다. 읽는 곳: A9A4h(호출 경로 없음).
tbl_objA_spawn_offsets:
        db 0B0h,10h                     ; A9C5  80픽셀 위, 16픽셀 옆
        db 0B0h,50h                     ; A9C7  80픽셀 위, 80픽셀 옆
        db 00h,60h                      ; A9C9  같은 높이, 96픽셀 옆

; ---- objA_init_16   A9CBh  (파일 069CBh)
; 적 타입 16h(갈색 괴물)의 초기화. 나온 순간의 플레이어 위치로 곧장 날아간다.
; 입력: IX = 객체. 호출: 뱅크 1 tbl_obj_a_init. 타입 16h를 만드는 코드로는 호출 경로 없는 A9A1h만 확인했다.
objA_init_16:
        ld   hl,objA16_box              ; A9CB
        call obj_set_hitbox             ; A9CE
        ld   (ix+010h),02ch             ; A9D1  모양 2Ch
        ld   a,090h                     ; A9D5  속력 90h + 랭크
        jp   aim_velocity_at_player     ; A9D7  플레이어를 향한 X, Y 속도

; ---- objA16_box   A9DAh-A9DDh  (파일 069DAh, 4바이트)
; 타입 16h의 판정 상자 {dY, dX, 높이, 너비}. 바로 앞의 objA_init_16이 obj_set_hitbox로 +70h~+73h에 복사한다.
objA16_box:
        db 0EDh,0F5h,18h,15h            ; A9DA  객체 기준 Y -19~+4, X -11~+9

; ---- objA_upd_16   A9DEh  (파일 069DEh)
; 타입 16h의 갱신: 두 그림을 번갈아 보여 주기만 한다. 플레이어 쪽으로 곧장 날아가는 속도는 초기화에서 정해진다.
; 입력: IX = 객체. 갈색 괴물로 보인다. 뱅크 1의 갱신 분기표에서 부른다.
objA_upd_16:
        ld   bc,02c04h                  ; A9DE  그림 2Ch/2Dh를 4틱마다 교대
        jp   anim_two_frames            ; A9E1

; ---- formation13_init_objA17   A9E4h  (파일 069E4h)
; 편대 종류 13: 타입 17h 한 마리를 내보내는 편대 슬롯을 만든다.
; 입력: IX = 편대 슬롯(객체가 아님). 뱅크 1 formation_init_table에서 부른다.
formation13_init_objA17:
        call formation07_init_objA0C    ; A9E4  타입 0Ch용 기록 6바이트로 슬롯을 채운다
        ld   (ix+003h),017h             ; A9E7  슬롯 +03h: 타입만 17h로 바꾼다
        ret                             ; A9EB

; ---- objA_init_17   A9ECh  (파일 069ECh)
; 타입 17h의 초기화: 처음에는 보이지 않고 판정도 없다. 나머지는 타입 0Ch와 같다.
; 천을 뒤집어쓴 듯한 모습의 도약형 적. 스테이지 4, 5, 6에 나온다. 입력: IX = 객체.
objA_init_17:
        xor  a                          ; A9EC
        ld   (ix+014h),a                ; A9ED  +14h = 0: 보이지 않음
        ld   (ix+01ah),a                ; A9F0  +1Ah = 0: 아직 점멸을 시작하지 않음
        ld   (ix+01dh),a                ; A9F3  +1Dh = 0: 출현 점멸을 한 적 없음
        call objA_init_0C               ; A9F6  상자, 그림, 대기 시간은 타입 0Ch와 공통
        ld   (ix+074h),003h             ; A9F9  +74h = 3: 판정 없음
        ret                             ; A9FD

; ---- objA_upd_17   A9FEh  (파일 069FEh)
; 타입 17h의 갱신. 배경을 따라 움직이며 상태별 처리로 분기한다.
; 상태 1만 고유하고 나머지는 타입 0Ch의 도약 루틴을 같이 쓴다. 입력: IX = 객체.
objA_upd_17:
        call scroll_follow_y            ; A9FE  스크롤만큼 Y를 옮겨 땅에 붙어 있게 한다
        ld   a,(ix+001h)                ; AA01  +01h: 상태
        call jump_inline_table          ; AA04  상태 0~6: A172 AA15 A208 A21E A25B A289 A151

; ---- b03_jtab_AA07   AA07h-AA14h  (파일 06A07h, 14바이트)
; 타입 17h의 상태 분기표 (색인 = +01h, 0부터). 상태 2~5는 도약 방향이다.
b03_jtab_AA07:
        dw jumper_st0_wait              ; AA07  [0] 잠시 대기
        dw objA17_st1_blink_before_jump         ; AA09  [1] 방향을 고르고, 첫 도약 전에는 점멸
        dw jumper_jump_up               ; AA0B  [2] 위로 도약
        dw jumper_jump_down             ; AA0D  [3] 아래로 도약
        dw jumper_jump_left             ; AA0F  [4] 왼쪽으로 도약
        dw jumper_jump_right            ; AA11  [5] 오른쪽으로 도약
        dw jumper_st6_rechoose_jump     ; AA13  [6] 다음 도약 방향을 다시 고름

; ---- objA17_st1_blink_before_jump   AA15h  (파일 06A15h)
; 타입 17h의 상태 1: 도약 방향을 고른다. 첫 도약 때만 고른 상태를 미뤄 두고 16틱 점멸하며 나타난다.
; 입력: IX = 객체. 다시 이 상태로 와도 +1Dh가 0이 아니면 점멸 없이 바로 도약한다.
objA17_st1_blink_before_jump:
        ld   a,(ix+01ah)                ; AA15  +1Ah: 점멸 중이면 0이 아님
        and  a                          ; AA18
        jr   nz,L_AA3E                  ; AA19
        call jumper_choose_dir          ; AA1B  갈 수 있는 쪽이면 상태를 2~5로 바꾼다
        ld   a,(ix+001h)                ; AA1E
        cp   001h                       ; AA21  여전히 1이면 도약할 곳을 찾지 못한 것
        ret  z                          ; AA23
        ld   a,(ix+01dh)                ; AA24  +1Dh: 출현 점멸을 이미 했는가
        and  a                          ; AA27
        ret  nz                         ; AA28  했으면 고른 상태 그대로 도약
        ld   a,(ix+001h)                ; AA29
        ld   (ix+01bh),a                ; AA2C  +1Bh: 고른 도약 상태를 보관
        ld   (ix+001h),001h             ; AA2F  점멸이 끝날 때까지 상태 1에 머문다
        inc  (ix+01ah)                  ; AA33  점멸 시작
        ld   (ix+01ch),010h             ; AA36  +1Ch: 점멸 16틱
        inc  (ix+01dh)                  ; AA3A  다음부터는 점멸하지 않음
        ret                             ; AA3D

; 출현 점멸 중: 한 틱 걸러 보였다 사라진다. 끝나면 판정을 켜고 보관한 도약 상태로 넘어간다.
L_AA3E:
        ld   a,(g_play_frame_counter)   ; AA3E
        and  001h                       ; AA41  홀수 틱에만 보임
        ld   (ix+014h),a                ; AA43  +14h: 표시 여부
        dec  (ix+01ch)                  ; AA46  점멸 남은 틱
        ret  nz                         ; AA49
        ld   (ix+014h),001h             ; AA4A  이제부터 계속 보임
        ld   (ix+074h),000h             ; AA4E  +74h = 0: 플레이어와 탄 모두 판정
        ld   a,(ix+01bh)                ; AA52  보관해 둔 도약 상태
        ld   (ix+001h),a                ; AA55
        ret                             ; AA58

; ---- formation14_init_objA18   AA59h  (파일 06A59h)
; 편대 종류 14: 플레이어의 X에서 타입 18h 하나를 내보내는 편대 슬롯을 만든다.
; 입력: IX = 편대 슬롯. 뱅크 1 formation_init_table에서 부른다.
formation14_init_objA18:
        call formation03_init_at_player_x; AA59  타입 04h용 기록 + X = 플레이어 X
        ld   (ix+003h),018h             ; AA5C  슬롯 +03h: 타입을 18h로 바꾼다
        ret                             ; AA60

; ---- formation15_init_objA19   AA61h  (파일 06A61h)
; 편대 종류 15: 플레이어의 반대쪽 절반에서 타입 19h 하나를 내보내는 편대 슬롯을 만든다.
; 입력: IX = 편대 슬롯. 파괴: AF, B, HL 등. 호출: 뱅크 1 formation_init_table, 아래 formation16_init_objA1A.
formation15_init_objA19:
        ld   hl,formation_tpl_AA76      ; AA61  타입 19h의 슬롯 기록
        call copy6_to_ix                ; AA64
        ld   a,(g_player_x)             ; AA67
        cp   080h                       ; AA6A  플레이어가 화면 오른쪽 절반인가
        ld   b,040h                     ; AA6C  플레이어가 오른쪽이면 왼쪽(40h)에서 출현
        jr   nc,L_AA72                  ; AA6E
        ld   b,0c0h                     ; AA70  플레이어가 왼쪽이면 오른쪽(C0h)에서 출현
L_AA72:
        ld   (ix+005h),b                ; AA72  슬롯 +05h: 출현 X
        ret                             ; AA75

; ---- formation_tpl_AA76   AA76h-AA7Bh  (파일 06A76h, 6바이트)
; 편대 슬롯의 처음 6바이트: {남은 수, 타이머, 간격, 타입, Y, X}. copy6_to_ix로 복사한다.
formation_tpl_AA76:
        db 01h,01h,00h,19h,00h,00h      ; AA76  1마리, 타이머 1틱, 타입 19h, Y = 0. X는 뒤에서 덮어씀

; ---- formation16_init_objA1A   AA7Ch  (파일 06A7Ch)
; 편대 종류 16: 플레이어의 반대쪽 절반에서 타입 1Ah 하나를 내보내는 편대 슬롯을 만든다.
; 입력: IX = 편대 슬롯. 뱅크 1 formation_init_table에서 부른다.
formation16_init_objA1A:
        call formation15_init_objA19    ; AA7C  타입 19h와 같은 방법으로 X를 정한다
        ld   (ix+003h),01ah             ; AA7F  슬롯 +03h: 타입을 1Ah로 바꾼다
        ret                             ; AA83

; ---- objA_init_18   AA84h  (파일 06A84h)
; 타입 18h의 초기화: 다가오며 타입 30h를 떨어뜨리는 적. 붉은 병사로 보이며 스테이지 5에 나온다.
; 입력: IX = 객체. 투하 간격은 15h - g_rank틱으로, 타입 19h·1Ah의 사격 간격보다 짧다.
objA_init_18:
        call free_if_near_after_column_change; AA84  열을 옮긴 직후 플레이어 근처면 해제 (아래는 계속 실행)
        ld   (ix+01ah),000h             ; AA87  +1Ah: 종류 구분 0 = 타입 18h
        ld   hl,objA18_param            ; AA8B
        call obj_a18_init_common        ; AA8E  이동값, 상자, 타이머 공통 설정
        ld   a,(g_rank)                 ; AA91
        ld   b,a                        ; AA94
        ld   a,015h                     ; AA95  투하 간격 = 21 - 랭크
        sub  b                          ; AA97
        ld   (ix+01bh),a                ; AA98  +1Bh: 공격 간격 (공통 설정값을 덮어씀)
        ld   (ix+019h),a                ; AA9B  +19h: 공격까지 남은 틱
        ret                             ; AA9E

; ---- objA18_param   AA9Fh-AAA9h  (파일 06A9Fh, 11바이트)
; 타입 18h의 이동값 11바이트. obj_load_motion_template이 +07h~+11h에 복사한다.
; {Y 속도(2), X 속도(2), 가속 사용, Y 가속(2), X 가속(2), 그림, 타이머}. 속도와 가속은 8.8, 하위 바이트 먼저.
objA18_param:
        db 00h,00h,00h,00h,01h,40h,00h,00h,00h,56h,00h      ; AA9F  가속 사용, Y 가속 0040h(+0.25), 그림 56h

; ---- objA_init_19   AAAAh  (파일 06AAAh)
; 타입 19h의 초기화: 다가오며 총을 쏘는 적. 무장한 해골로 보이며 스테이지 4, 5에 나온다.
; 입력: IX = 객체. 끝나면 아래 obj_a18_init_common으로 이어진다.
objA_init_19:
        ld   (ix+01ah),001h             ; AAAA  +1Ah: 종류 구분 1 = 타입 19h
        ld   hl,objA19_param            ; AAAE  그림만 타입 18h와 다름

; ---- obj_a18_init_common   AAB1h  (파일 06AB1h)
; 타입 18h, 19h, 1Ah의 공통 초기화. 이동값과 상자를 넣고, 랭크에 따라 공격 간격과 이동 시간을 정한다.
; 입력: IX = 객체, HL = 이동값 11바이트. 파괴: AF, BC, DE, HL, AF'.
obj_a18_init_common:
        call obj_load_motion_template   ; AAB1  HL의 11바이트를 +07h~+11h에 복사
        ld   hl,objA18_box              ; AAB4
        call obj_set_hitbox             ; AAB7  판정 종류도 0(플레이어와 탄)으로 둔다
        ld   a,(g_rank)                 ; AABA
        ld   b,a                        ; AABD
        ld   a,01ah                     ; AABE  공격 간격 = 26 - 랭크
        sub  b                          ; AAC0
        ld   (ix+01bh),a                ; AAC1  +1Bh: 공격 간격
        ld   (ix+019h),a                ; AAC4  +19h: 공격까지 남은 틱
        ld   a,b                        ; AAC7
        srl  a                          ; AAC8  랭크 / 4
        srl  a                          ; AACA
        ld   b,a                        ; AACC
        ld   a,009h                     ; AACD  가속·감속 시간 = 9 - 랭크/4틱
        sub  b                          ; AACF
        ld   (ix+018h),a                ; AAD0  +18h: 가속 시간의 기준값
        ld   (ix+017h),a                ; AAD3  +17h: 현재 상태의 남은 틱
        ret                             ; AAD6

; ---- objA19_param   AAD7h-AAE1h  (파일 06AD7h, 11바이트)
; 타입 19h의 이동값 11바이트 (형식은 AA9Fh와 같음).
objA19_param:
        db 00h,00h,00h,00h,01h,40h,00h,00h,00h,58h,00h      ; AAD7  가속 사용, Y 가속 0040h(+0.25), 그림 58h

; ---- objA18_box   AAE2h-AAE5h  (파일 06AE2h, 4바이트)
; 타입 18h, 19h, 1Ah의 판정 상자 {dY, dX, 높이, 너비}.
objA18_box:
        db 0DDh,0F5h,28h,15h            ; AAE2  객체 기준 Y -35~+4, X -11~+9

; ---- objA_init_1A   AAE6h  (파일 06AE6h)
; 타입 1Ah의 초기화: 위에서 비스듬히 내려와 플레이어 위에서 멈춰 쏘는 적. 마른 인간형, 스테이지 5와 6.
; 입력: IX = 객체. 4마리를 격파할 때마다 아이템 01h가 나온다(뱅크 1 6971h).
objA_init_1A:
        ld   (ix+01ah),002h             ; AAE6  +1Ah: 종류 구분 2 = 타입 1Ah
        ld   hl,objA1A_param            ; AAEA
        call obj_a18_init_common        ; AAED
        bit  7,(ix+005h)                ; AAF0  X의 bit7: 화면 오른쪽 절반인가
        ret  z                          ; AAF4  왼쪽에서 나왔으면 오른쪽으로 그대로 진행
        jp   neg_vx                     ; AAF5  오른쪽에서 나왔으면 왼쪽으로 진행

; ---- objA1A_param   AAF8h-AB02h  (파일 06AF8h, 11바이트)
; 타입 1Ah의 이동값 11바이트 (형식은 AA9Fh와 같음).
objA1A_param:
        db 00h,03h,00h,04h,00h,00h,00h,00h,00h,5Ah,00h      ; AAF8  Y 속도 0300h(+3), X 속도 0400h(+4), 가속 없음, 그림 5Ah

; ---- objA_upd_18   AB03h  (파일 06B03h)
; 타입 18h와 19h의 갱신: 벽과 추적을 처리하고 상태별로 분기한다.
; 상태 0에서 가속하며 내려오고, 1에서 감속해 멈추고, 2에서 48틱 서서 공격한 뒤 0으로 돌아간다. 입력: IX = 객체.
objA_upd_18:
        call walker_wall_chase          ; AB03  벽 반전. 타입 18h는 X 속도도 플레이어 쪽으로 정한다
        call obj_a_follow_scroll_get_state; AB06  스크롤을 따라가고 A = 상태
        call jump_inline_table          ; AB09  상태 0~2: AB12 AB24 AB3B (타입 18h, 19h 공용)

; ---- b03_jtab_AB0C   AB0Ch-AB11h  (파일 06B0Ch, 6바이트)
; 타입 18h, 19h의 상태 분기표 (색인 = +01h, 0부터).
b03_jtab_AB0C:
        dw walker_st0_accel_down        ; AB0C  [0] 아래로 가속
        dw walker_st1_decel_then_stop           ; AB0E  [1] 감속한 뒤 정지
        dw walker_st2_stand_attack      ; AB10  [2] 서서 공격

; ---- walker_st0_accel_down   AB12h  (파일 06B12h)
; 상태 0: Y 가속으로 아래쪽 속도를 붙인다. 시간이 되면 가속을 뒤집어 감속 상태로 넘긴다.
; 이름의 sway와 달리 위아래로 흔들리지 않는다. 가속과 감속을 합쳐 한 번 내려오는 동작이다.
walker_st0_accel_down:
        call walker_anim                ; AB12
        dec  (ix+017h)                  ; AB15  +17h: 남은 가속 시간
        ret  nz                         ; AB18
        call neg_ay                     ; AB19  이제부터 감속
        ld   a,(ix+018h)                ; AB1C  감속 시간도 가속 시간과 같음
        ld   (ix+017h),a                ; AB1F
        jr   L_AB81                     ; AB22  상태 1로

; ---- walker_st1_decel_then_stop   AB24h  (파일 06B24h)
; 상태 1: 감속한다. 시간이 되면 이동과 가속을 멈추고 48틱 동안 서 있는 상태로 넘긴다.
walker_st1_decel_then_stop:
        call walker_anim                ; AB24
        dec  (ix+017h)                  ; AB27  남은 감속 시간
        ret  nz                         ; AB2A
        ld   (ix+017h),030h             ; AB2B  서 있는 시간 48틱
        xor  a                          ; AB2F
        ld   (ix+006h),a                ; AB30  +06h = 0: 속도를 좌표에 더하지 않음
        ld   (ix+00bh),a                ; AB33  +0Bh = 0: 가속하지 않음
        call neg_ay                     ; AB36  다음 전진을 위해 가속을 다시 아래쪽으로
        jr   L_AB81                     ; AB39  상태 2로

; ---- walker_st2_stand_attack   AB3Bh  (파일 06B3Bh)
; 상태 2: 48틱 서서 공격한다. 끝나면 이동을 다시 켜고 상태 0으로 돌아간다.
walker_st2_stand_attack:
        call walker_attack_timer        ; AB3B  간격마다 투하(18h) 또는 사격(19h)
        dec  (ix+017h)                  ; AB3E  남은 정지 시간
        ret  nz                         ; AB41
        ld   a,001h                     ; AB42
        ld   (ix+006h),a                ; AB44  속도 사용
        ld   (ix+00bh),a                ; AB47  가속 사용
        ld   a,(ix+018h)                ; AB4A
        ld   (ix+017h),a                ; AB4D  다시 가속 시간만큼 센다
        call obj_a19_rush_toward_player_x; AB50  타입 19h는 X 속도를 플레이어 쪽 4픽셀로
        ld   (ix+001h),000h             ; AB53  상태 0으로
        ret                             ; AB57

; ---- objA_upd_1A   AB58h  (파일 06B58h)
; 타입 1Ah의 갱신: 벽에서 X 속도를 뒤집고 상태별로 분기한다. 입력: IX = 객체.
; 내려오기(0) → 멈춰 사격(1) → 위로 올라감(2) → 떠나감(3) 순서로 한 번만 진행한다.
objA_upd_1A:
        call walker_wall_chase          ; AB58  타입 1Ah는 벽 반전만 적용된다
        call obj_a_follow_scroll_get_state; AB5B
        call jump_inline_table          ; AB5E  상태 0~3: AB69 AB85 AB95 ABB9

; ---- b03_jtab_AB61   AB61h-AB68h  (파일 06B61h, 8바이트)
; 타입 1Ah의 상태 분기표 (색인 = +01h, 0부터).
b03_jtab_AB61:
        dw objA1A_st0_fly_until_over_player     ; AB61  [0] 플레이어의 바로 위까지 비행
        dw objA1A_st1_hover_attack      ; AB63  [1] 멈춰서 사격
        dw objA1A_st2_rise_to_ceiling           ; AB65  [2] 벽을 만날 때까지 상승
        dw objA1A_st3_leave_anim        ; AB67  [3] 정해진 속도로 떠나감

; ---- objA1A_st0_fly_until_over_player   AB69h  (파일 06B69h)
; 타입 1Ah의 상태 0: 비스듬히 내려오다가 플레이어 위쪽에서 X가 맞으면 멈춘다.
; L_AB81(상태 번호 +1)은 타입 18h~1Ah의 여러 상태가 같이 쓰는 꼬리이다.
objA1A_st0_fly_until_over_player:
        ld   bc,05a08h                  ; AB69  그림 5Ah/5Bh를 8틱마다 교대
        call anim_two_frames            ; AB6C
        call cmp_player_y               ; AB6F  캐리 = 플레이어가 객체보다 위
        ret  c                          ; AB72  이미 플레이어를 지나쳐 내려왔으면 계속 비행
        call abs_dx_player              ; AB73
        cp   008h                       ; AB76  X 차이가 8픽셀 미만인가
        ret  nc                         ; AB78
        ld   (ix+006h),000h             ; AB79  이동 정지
        ld   (ix+017h),030h             ; AB7D  멈춰 있는 시간 48틱
L_AB81:
        inc  (ix+001h)                  ; AB81  다음 상태로 (공용 꼬리)
        ret                             ; AB84

; ---- objA1A_st1_hover_attack   AB85h  (파일 06B85h)
; 타입 1Ah의 상태 1: 48틱 동안 멈춰 쏜 뒤 위로 방향을 바꾼다.
objA1A_st1_hover_attack:
        call walker_attack_timer        ; AB85  간격마다 플레이어 쪽으로 사격
        dec  (ix+017h)                  ; AB88  남은 정지 시간
        ret  nz                         ; AB8B
        call neg_vy                     ; AB8C  Y 속도 +3 → -3: 상승
        ld   (ix+006h),001h             ; AB8F  이동 다시 시작
        jr   L_AB81                     ; AB93

; ---- objA1A_st2_rise_to_ceiling   AB95h  (파일 06B95h)
; 타입 1Ah의 상태 2: 위쪽 16픽셀에 벽이 나올 때까지 올라간 뒤 마지막 돌진 방향을 정한다.
; 플레이어가 자기보다 위에 있으면 똑바로 아래로, 아니면 플레이어를 겨누어 날아간다.
objA1A_st2_rise_to_ceiling:
        ld   bc,05a08h                  ; AB95  그림 5Ah/5Bh를 8틱마다 교대
        call anim_two_frames            ; AB98
        call obj_a_probe_solid_16px_above; AB9B  캐리 = 16픽셀 위가 벽
        ret  nc                         ; AB9E  벽이 없으면 계속 상승
        call cmp_player_y               ; AB9F  캐리 = 플레이어가 객체보다 위
        jr   nc,L_ABB2                  ; ABA2  플레이어가 같은 높이거나 아래면 조준
        ld   de,00000h                  ; ABA4  X 속도 0
        call set_vx                     ; ABA7
        ld   de,00300h                  ; ABAA  Y 속도 +3: 똑바로 아래로
        call set_vy                     ; ABAD
        jr   L_AB81                     ; ABB0
L_ABB2:
        ld   a,080h                     ; ABB2  빠르기 80h (루틴 안에서 랭크를 더함)
        call aim_velocity_at_player     ; ABB4
        jr   L_AB81                     ; ABB7

; ---- objA1A_st3_leave_anim   ABB9h  (파일 06BB9h)
; 타입 1Ah의 상태 3: 정한 속도로 계속 날아가며 그림만 바꾼다. 화면 밖에서 공통 처리가 해제한다.
objA1A_st3_leave_anim:
        ld   bc,05a08h                  ; ABB9  그림 5Ah/5Bh를 8틱마다 교대
        jp   anim_two_frames            ; ABBC

; ---- walker_anim   ABBFh  (파일 06BBFh)
; 타입 18h와 19h의 걷는 그림을 8틱마다 바꾼다. 입력: IX = 객체. 파괴: AF, BC.
walker_anim:
        ld   a,(ix+01ah)                ; ABBF  +1Ah: 0 = 타입 18h, 1 = 타입 19h
        and  a                          ; ABC2
        ld   b,056h                     ; ABC3  타입 18h: 그림 56h/57h
        jr   z,L_ABC9                   ; ABC5
        ld   b,058h                     ; ABC7  타입 19h: 그림 58h/59h
L_ABC9:
        ld   c,008h                     ; ABC9  8틱마다 교대
        jp   anim_two_frames            ; ABCB

; ---- obj_a_follow_scroll_get_state   ABCEh  (파일 06BCEh)
; 스크롤만큼 Y를 옮기고 상태 번호를 돌려준다. 입력: IX = 객체. 출력: A = +01h(상태).
; 호출: objA_upd_18, objA_upd_1A.
obj_a_follow_scroll_get_state:
        call scroll_follow_y            ; ABCE  땅에 붙어 있는 것처럼 Y를 옮긴다
        ld   a,(ix+001h)                ; ABD1
        ret                             ; ABD4

; ---- walker_attack_timer   ABD5h  (파일 06BD5h)
; 공격 간격을 세고, 때가 되면 공격한다. 타입 18h는 타입 30h를 만들고 19h·1Ah는 탄을 쏜다.
; 입력: IX = 객체. 보존: IX. 호출: 타입 18h/19h의 상태 2, 타입 1Ah의 상태 1.
walker_attack_timer:
        dec  (ix+019h)                  ; ABD5  +19h: 공격까지 남은 틱
        ret  nz                         ; ABD8
        ld   a,(ix+01bh)                ; ABD9  +1Bh: 공격 간격으로 다시 채움
        ld   (ix+019h),a                ; ABDC
        ld   a,(ix+01ah)                ; ABDF  +1Ah: 0 = 타입 18h
        and  a                          ; ABE2
        jp   nz,enemy_fire_at_obj       ; ABE3  타입 19h, 1Ah는 플레이어 쪽으로 사격
        ld   d,(ix+005h)                ; ABE6  X = 자기 위치
        ld   e,(ix+003h)                ; ABE9  Y = 자기 위치
        ld   c,030h                     ; ABEC  떨어지는 객체 (타입 30h)
        push ix                         ; ABEE  할당 루틴이 IX를 새 객체로 바꾸므로 보관
        call object_a_alloc             ; ABF0
        pop  ix                         ; ABF3
        ret                             ; ABF5

; ---- obj_a19_rush_toward_player_x   ABF6h  (파일 06BF6h)
; 타입 19h가 다시 움직일 때 X 속도를 플레이어 쪽 4픽셀로 정한다. 플레이어가 위에 있으면 바꾸지 않는다.
; 입력: IX = 객체. L_AC02는 walker_wall_chase도 쓴다: DE = 속도 크기, 플레이어가 왼쪽이면 부호를 뒤집는다.
obj_a19_rush_toward_player_x:
        ld   a,(ix+01ah)                ; ABF6
        or   a                          ; ABF9
        ret  z                          ; ABFA  타입 18h(+1Ah = 0)는 적용하지 않음
        call cmp_player_y               ; ABFB  캐리 = 플레이어가 객체보다 위
        ret  c                          ; ABFE
        ld   de,00400h                  ; ABFF  0400h = 틱마다 4픽셀
L_AC02:
        call cmp_player_x               ; AC02  캐리 = 플레이어가 왼쪽
        call c,neg_de                   ; AC05  왼쪽이면 음수 속도로
        jp   set_vx                     ; AC08  X 속도 = DE

; ---- walker_wall_chase   AC0Bh  (파일 06C0Bh)
; 진행 방향 8픽셀 앞이 벽이면 X 속도를 뒤집는다. 타입 18h는 이어서 X 속도를 플레이어 쪽 1픽셀로 다시 정한다.
; 입력: IX = 객체. 호출: objA_upd_18, objA_upd_1A.
; 둘째 검사는 뒤집힌 방향을 본다. 그래서 한쪽에만 벽이 있으면 타입 18h는 벽 쪽이라도 플레이어를 향한다(버그로 추정).
walker_wall_chase:
        call walker_probe_wall_ahead    ; AC0B  캐리 = 진행 방향 앞이 벽
        call c,neg_vx                   ; AC0E  벽이면 X 속도 반전
        ld   a,(ix+01ah)                ; AC11  +1Ah: 0 = 타입 18h
        and  a                          ; AC14
        ret  nz                         ; AC15  타입 19h, 1Ah는 반전만 하고 끝
        call abs_dx_player              ; AC16
        and  a                          ; AC19  Z = 플레이어와 X가 같음
        ld   de,00000h                  ; AC1A  같으면 X 속도 0
        jr   z,L_AC02                   ; AC1D
        call walker_probe_wall_ahead    ; AC1F  뒤집었다면 반대 방향을 검사하게 된다
        ld   de,00000h                  ; AC22  그쪽도 벽이면 X 속도 0
        jr   c,L_AC02                   ; AC25
        ld   de,00100h                  ; AC27  0100h = 플레이어 쪽으로 틱마다 1픽셀
        jr   L_AC02                     ; AC2A

; ---- walker_probe_wall_ahead   AC2Ch  (파일 06C2Ch)
; X 속도의 방향으로 8픽셀 떨어진 곳이 벽인지 검사한다. 입력: IX = 객체. 출력: 캐리 = 벽. 파괴: AF, DE, HL.
walker_probe_wall_ahead:
        bit  7,(ix+00ah)                ; AC2C  X 속도(상위 바이트)의 부호
        ld   a,008h                     ; AC30  오른쪽이나 정지면 +8
        jr   z,L_AC36                   ; AC32
        neg                             ; AC34  왼쪽이면 -8
L_AC36:
        add  a,(ix+005h)                ; AC36
        ld   d,a                        ; AC39  D = 검사할 X
        ld   e,(ix+003h)                ; AC3A  E = 객체 Y
        call terrain_solid_at           ; AC3D  캐리 = 지형 속성 bit0 (막힌 지형)
        ret                             ; AC40

; ---- obj_a_probe_solid_16px_above   AC41h  (파일 06C41h)
; 객체의 16픽셀 위가 벽인지 검사한다. 입력: IX = 객체. 출력: 캐리 = 벽. 호출: objA1A_st2_rise_to_ceiling.
obj_a_probe_solid_16px_above:
        ld   d,(ix+005h)                ; AC41
        ld   a,0f0h                     ; AC44  F0h = -16: 위쪽으로 16픽셀
        add  a,(ix+003h)                ; AC46
        ld   e,a                        ; AC49  E = 검사할 Y
        call terrain_solid_at           ; AC4A  캐리 = 막힌 지형
        ret                             ; AC4D

; ---- objA_init_2F   AC4Eh  (파일 06C4Eh)
; 타입 2Fh의 초기화: 아이템이 이미 한도일 때 아이템 대신 나오는 점수 표시. 숫자 그림으로 보인다.
; 입력: IX = 객체. item_spawn(뱅크 1)이 만든다. 점수는 나오는 순간 더한다.
objA_init_2F:
        ld   hl,objA2F_box              ; AC4E  크기 0인 상자
        call obj_set_hitbox             ; AC51  판정 종류는 0이지만 크기가 없다
        ld   hl,objA2F_param            ; AC54
        call obj_load_motion_template   ; AC57  위로 1픽셀씩, 8틱
        ld   hl,0000ah                  ; AC5A  점수 +10
        jp   add_score                  ; AC5D

; ---- objA2F_param   AC60h-AC6Ah  (파일 06C60h, 11바이트)
; 타입 2Fh의 이동값 11바이트. {Y 속도(2), X 속도(2), 가속 사용, Y 가속(2), X 가속(2), 그림, 타이머}.
objA2F_param:
        db 00h,0FFh,00h,00h,00h,00h,00h,00h,00h,51h,08h     ; AC60  Y 속도 FF00h(-1), 그림 51h, 타이머 8틱

; ---- objA2F_box   AC6Bh-AC6Eh  (파일 06C6Bh, 4바이트)
; 타입 2Fh의 판정 상자 {dY, dX, 높이, 너비}.
objA2F_box:
        db 00h,00h,00h,00h              ; AC6B  크기 0

; ---- objA_upd_2F   AC6Fh  (파일 06C6Fh)
; 타입 2Fh의 갱신: 8틱 동안 떠오르고(상태 0), 멈춰서 24틱 더 보인 뒤(상태 1) 사라진다. 입력: IX = 객체.
objA_upd_2F:
        ld   a,(ix+001h)                ; AC6F  +01h: 상태
        dec  a                          ; AC72
        jr   z,L_AC85                   ; AC73  상태 1이면 정지 표시로
        dec  (ix+011h)                  ; AC75  +11h: 떠오르는 남은 틱
        ret  nz                         ; AC78
        inc  (ix+001h)                  ; AC79  상태 1로
        ld   (ix+006h),000h             ; AC7C  이동 정지
        ld   (ix+011h),018h             ; AC80  24틱 더 표시
        ret                             ; AC84
L_AC85:
        call scroll_follow_y            ; AC85  멈춘 뒤에는 배경과 함께 움직임
        dec  (ix+011h)                  ; AC88  표시 남은 틱
        ret  nz                         ; AC8B
        jp   obj_free                   ; AC8C

; ---- objA_init_2D   AC8Fh  (파일 06C8Fh)
; 타입 2Dh(아이템 06h, 자원 +10)와 2Eh(아이템 08h, 자원 +1)의 공용 초기화. 붉은 깃털로 보인다.
; 입력: IX = 객체. 점수 10점/1점은 주웠을 때가 아니라 나오는 순간 더한다.
objA_init_2D:
        ld   a,(g_cheat_big_pickups)    ; AC8F  큰 깃털 치트 (init_2D, init_2E 공용)
        or   a                          ; AC92
        jr   z,L_AC99                   ; AC93
        ld   (ix+000h),02dh             ; AC95  치트면 2Eh도 2Dh(+10)로 바꾼다
L_AC99:
        ld   hl,objA2D_box              ; AC99
        call obj_set_hitbox             ; AC9C
        ld   (ix+017h),000h             ; AC9F  +17h: 버튼 누른 횟수 (읽는 코드를 찾지 못함)
        ld   (ix+074h),001h             ; ACA3  +74h = 1: 탄과만 판정. 줍기는 갱신 루틴이 직접 검사
        ld   a,(ix+000h)                ; ACA7
        cp   02dh                       ; ACAA  큰 깃털인가
        ld   hl,0000ah                  ; ACAC  큰 깃털은 점수 10 (플래그는 그대로)
        jr   z,L_ACB4                   ; ACAF
        ld   hl,00001h                  ; ACB1  작은 깃털은 점수 1
L_ACB4:
        call add_score                  ; ACB4  줍기 전에 미리 점수를 준다
        ld   hl,objA2D_param            ; ACB7
        call obj_load_motion_template   ; ACBA  좌우로 흔들리며 내려오는 이동값
        ld   a,(ix+005h)                ; ACBD
        cp   080h                       ; ACC0  왼쪽 절반에서 나왔으면 오른쪽으로 출발
        ret  c                          ; ACC2
        jp   neg_vx                     ; ACC3  오른쪽 절반이면 왼쪽으로 출발

; ---- objA2D_param   ACC6h-ACD0h  (파일 06CC6h, 11바이트)
; 타입 2Dh/2Eh의 이동값 11바이트 (형식은 AC60h와 같음).
objA2D_param:
        db 80h,00h,0FFh,05h,01h,00h,00h,40h,00h,4Fh,01h     ; ACC6  Y 속도 +0.5, X 속도 05FFh(약 +6), 가속 사용, X 가속 0040h, 그림 4Fh

; ---- objA2D_box   ACD1h-ACD4h  (파일 06CD1h, 4바이트)
; 타입 2Dh/2Eh의 판정 상자 {dY, dX, 높이, 너비}.
objA2D_box:
        db 0F1h,0F8h,10h,10h            ; ACD1  객체 기준 Y -15~0, X -8~+7

; ---- objA_upd_2D   ACD5h  (파일 06CD5h)
; 타입 2Dh/2Eh의 갱신: 좌우로 흔들리게 하고, 플레이어와 닿으면 자원을 준다. 입력: IX = 객체.
; 큰 깃털만 색이 깜박인다. 닿았는지는 L_ACFB에서 검사한다.
objA_upd_2D:
        ld   a,(ix+000h)                ; ACD5  타입 (upd_2D, upd_2E 공용)
        cp   02dh                       ; ACD8
        ld   b,004h                     ; ACDA  4틱마다 색 교대
        ld   de,objA2D_colour           ; ACDC  색 0Ch 한 바이트
        call z,anim_colors              ; ACDF  큰 깃털(2Dh)만 깜박임
        call obj_a2d_count_fire_presses ; ACE2  버튼 A를 누른 횟수를 센다
        call obj_a2d_oscillate_x        ; ACE5  X 속도와 위치 조정
        ld   a,(g_player_state)         ; ACE8
        cp   002h                       ; ACEB  플레이어 사망 중이면 줍지 못함
        ret  z                          ; ACED
        jr   L_ACFB                     ; ACEE

; ---- objA2D_colour   ACF0h-ACF0h  (파일 06CF0h, 1바이트)
; 큰 깃털이 깜박일 때의 색 (스프라이트 1개분). anim_colors가 읽는다.
objA2D_colour:
        db 0Ch                          ; ACF0  색 12

; ---- obj_a2d_count_fire_presses   ACF1h  (파일 06CF1h)
; 버튼 A가 새로 눌릴 때마다 +17h를 1 늘린다. 입력: IX = 객체. 이 값을 읽는 코드를 찾지 못함.
obj_a2d_count_fire_presses:
        ld   a,(g_input_pressed)        ; ACF1
        and  010h                       ; ACF4  bit4 = 버튼 A
        ret  z                          ; ACF6
        inc  (ix+017h)                  ; ACF7  누른 횟수
        ret                             ; ACFA

; 깃털과 플레이어가 닿았는지 검사하고, 닿았으면 g_powerup_currency에 10 또는 1을 더한다(상한 200).
; 입력: IX = 객체. objA_upd_2D에서 이어진다. 사각형 검사는 부호 없는 비교 한 번으로 양쪽 끝을 본다.
L_ACFB:
        ld   a,(g_player_draw_x)        ; ACFB  화면에 그려진 플레이어 X
        sub  (ix+005h)                  ; ACFE
        add  a,00ch                     ; AD01
        cp   018h                       ; AD03  X 차이(플레이어 - 깃털)가 -12~+11인가
        ret  nc                         ; AD05
        ld   a,(g_player_draw_y)        ; AD06  점프 높이를 뺀, 화면에 그려진 Y
        add  a,008h                     ; AD09
        sub  (ix+003h)                  ; AD0B
        cp   020h                       ; AD0E  Y 차이(플레이어 - 깃털)가 -8~+23인가
        ret  nc                         ; AD10
        ld   a,(ix+000h)                ; AD11
        cp   02dh                       ; AD14  큰 깃털인가
        ld   a,001h                     ; AD16  작은 깃털은 자원 +1
        jr   nz,L_AD1C                  ; AD18
        ld   a,00ah                     ; AD1A  큰 깃털은 자원 +10
L_AD1C:
        ld   hl,g_powerup_currency      ; AD1C
        add  a,(hl)                     ; AD1F  가진 자원에 더한다
        ld   d,0c8h                     ; AD20  상한 C8h = 200
        cp   d                          ; AD22
        jr   c,L_AD26                   ; AD23  상한 미만이면 그대로
        ld   a,d                        ; AD25
L_AD26:
        ld   (hl),a                     ; AD26
        ld   a,(ix+000h)                ; AD27
        cp   02dh                       ; AD2A
        ld   a,020h                     ; AD2C  큰 깃털 획득음 20h
        jr   z,L_AD32                   ; AD2E
        ld   a,01fh                     ; AD30  작은 깃털 획득음 1Fh
L_AD32:
        call sound_request_filtered     ; AD32
        jp   obj_free                   ; AD35  주운 깃털 제거

; ---- obj_a2d_oscillate_x   AD38h  (파일 06D38h)
; 깃털을 좌우로 흔든다: X를 화면 가운데로 당기고, X 속도의 크기가 0600h를 넘으면 X 가속을 뒤집는다.
; 입력: IX = 객체. 파괴: AF, BC, DE, HL.
obj_a2d_oscillate_x:
        call obj_a2d_ease_x_to_center   ; AD38  가운데 쪽으로 차이의 1/16만큼 이동
        ld   a,(ix+005h)                ; AD3B
        ld   (ix+078h),a                ; AD3E  +78h: 현재 X (읽는 코드를 찾지 못함)
        ld   c,(ix+009h)                ; AD41  BC = X 속도 (8.8)
        ld   b,(ix+00ah)                ; AD44
        ld   a,b                        ; AD47
        or   a                          ; AD48  부호 검사. 캐리도 0으로 만든다
        jp   p,L_AD53                   ; AD49  양수면 그대로
        ld   a,c                        ; AD4C  음수면 부호를 뒤집어 크기로
        cpl                             ; AD4D
        ld   c,a                        ; AD4E
        ld   a,b                        ; AD4F
        cpl                             ; AD50
        ld   b,a                        ; AD51
        inc  bc                         ; AD52
L_AD53:
        ld   hl,00600h                  ; AD53  한도 0600h = 6픽셀
        sbc  hl,bc                      ; AD56  캐리 = 한도를 넘음
        ret  nc                         ; AD58
        jp   neg_ax                     ; AD59  가속 방향 반전

; ---- obj_a2d_ease_x_to_center   AD5Ch  (파일 06D5Ch)
; X(8.8)에 (80h - X)의 1/16을 더해 화면 가운데로 끌어당긴다. 입력: IX = 객체. 파괴: AF, DE, HL.
obj_a2d_ease_x_to_center:
        ld   a,080h                     ; AD5C  화면 가운데 X = 80h
        sub  (ix+005h)                  ; AD5E  가운데까지의 차이 (부호 있음)
        ld   l,a                        ; AD61
        rlca                            ; AD62  부호 비트를 캐리로
        sbc  a,a                        ; AD63  음수면 FFh, 아니면 0: 16비트로 부호 확장
        ld   h,a                        ; AD64
        ld   d,(ix+005h)                ; AD65  DE = 현재 X (8.8)
        ld   e,(ix+004h)                ; AD68
        add  hl,hl                      ; AD6B  네 번 더해 16배 = 8.8로는 차이의 1/16
        add  hl,hl                      ; AD6C
        add  hl,hl                      ; AD6D
        add  hl,hl                      ; AD6E
        add  hl,de                      ; AD6F  새 X (8.8)
        ld   (ix+005h),h                ; AD70  X 정수부
        ld   (ix+004h),l                ; AD73  X 소수부
        ret                             ; AD76

; ---- objA_init_2A   AD77h  (파일 06D77h)
; 타입 2Ah의 초기화: 객체 B 종류 8이 뱉는 지그재그 선 모양의 탄. 8틱 멈췄다가 발사된다. 입력: IX = 객체.
objA_init_2A:
        ld   hl,objA2A_box              ; AD77
        call obj_set_hitbox             ; AD7A
        ld   (ix+006h),000h             ; AD7D  처음에는 움직이지 않음
        ld   (ix+010h),04dh             ; AD81  +10h: 그림 4Dh
        ld   (ix+011h),008h             ; AD85  +11h: 멈춰 있는 8틱
        ret                             ; AD89

; ---- objA2A_box   AD8Ah-AD8Dh  (파일 06D8Ah, 4바이트)
; 타입 2Ah의 판정 상자 {dY, dX, 높이, 너비}.
objA2A_box:
        db 0F1h,0F8h,10h,10h            ; AD8A  객체 기준 Y -15~0, X -8~+7

; ---- objA_upd_2A   AD8Eh  (파일 06D8Eh)
; 타입 2Ah의 갱신: 상태 0에서 8틱 기다린 뒤 플레이어를 겨누어 날아간다(상태 1). 입력: IX = 객체.
; 첫 호출이 객체를 해제해도 돌아와서 나머지 처리를 계속하므로, 빈 칸에도 필드를 쓴다.
objA_upd_2A:
        call objA_shootable_no_score    ; AD8E  탄에 맞으면 피해 계산과 격파
        ld   bc,04d01h                  ; AD91  그림 4Dh/4Eh를 매 틱 교대
        call anim_two_frames            ; AD94
        ld   a,(ix+001h)                ; AD97
        dec  a                          ; AD9A  상태 1이면 정한 속도로 날아가기만 함
        ret  z                          ; AD9B
        call scroll_follow_y            ; AD9C  대기 중에는 배경과 함께 움직임
        dec  (ix+011h)                  ; AD9F  남은 대기 틱
        ret  nz                         ; ADA2
        inc  (ix+001h)                  ; ADA3  상태 1로
        inc  (ix+006h)                  ; ADA6  +06h = 1: 이동 시작
        ld   a,060h                     ; ADA9  빠르기 60h (루틴 안에서 랭크를 더함)
        jp   aim_velocity_at_player     ; ADAB

; ---- objA_init_2B   ADAEh  (파일 06DAEh)
; 타입 2Bh의 초기화: 얼굴 장치가 쏘는 흰 점 모양의 탄. 나오자마자 플레이어 쪽으로 날아간다. 입력: IX = 객체.
objA_init_2B:
        ld   hl,objA2B_box              ; ADAE
        call obj_set_hitbox             ; ADB1
        ld   (ix+010h),03ch             ; ADB4  +10h: 그림 3Ch
        ld   a,058h                     ; ADB8  빠르기 58h (루틴 안에서 랭크를 더함)
        jp   aim_velocity_at_player     ; ADBA

; ---- objA2B_box   ADBDh-ADC0h  (파일 06DBDh, 4바이트)
; 타입 2Bh의 판정 상자 {dY, dX, 높이, 너비}.
objA2B_box:
        db 0F6h,0FDh,07h,07h            ; ADBD  객체 기준 Y -10~-4, X -3~+3

; ---- objA_upd_2B   ADC1h  (파일 06DC1h)
; 타입 2Bh의 갱신: 탄에 맞으면 피해를 계산하고 격파되면 사라진다. 이동은 공통 처리가 한다.
objA_upd_2B:
        jp   objA_shootable_no_score    ; ADC1  피격과 격파만 처리

; ---- objA_init_30   ADC4h  (파일 06DC4h)
; 타입 30h의 초기화: 타입 18h가 떨어뜨리는, 떨어지는 몸처럼 보이는 객체. 입력: IX = 객체.
; 플레이어와 너무 가까우면 해제하지만, 돌아와서 나머지 초기화는 그대로 실행한다.
objA_init_30:
        ld   bc,02810h                  ; ADC4  Y 차이 28h 미만, X 차이 10h 미만이면
        call free_if_within_bc          ; ADC7  해제
        ld   hl,objA30_box              ; ADCA
        call obj_set_hitbox             ; ADCD
        ld   a,(g_stage)                ; ADD0
        cp   005h                       ; ADD3  스테이지 5에서만
        jr   nz,L_ADDB                  ; ADD5
        ld   (ix+025h),00fh             ; ADD7  +25h: 첫 스프라이트의 색 = 0Fh
L_ADDB:
        jp   objA_30_init_motion        ; ADDB  아래로 5픽셀씩, 플레이어 쪽으로 가속하는 이동값

; ---- objA30_box   ADDEh-ADE1h  (파일 06DDEh, 4바이트)
; 타입 30h의 판정 상자 {dY, dX, 높이, 너비}.
objA30_box:
        db 0F1h,0F8h,10h,10h            ; ADDE  객체 기준 Y -15~0, X -8~+7

; ---- objA_upd_30   ADE2h  (파일 06DE2h)
; 타입 30h의 갱신: 탄에 맞으면 피해를 계산하고 격파되면 사라진다. 이동과 가속은 공통 처리가 한다.
objA_upd_30:
        jp   objA_shootable_no_score    ; ADE2  피격과 격파만 처리

; ---- boss_update   ADE5h  (파일 06DE5h)
; 보스전의 한 틱 처리: 시작 조건을 검사하고, 진행 중인 보스의 관리 루틴으로 분기한다.
; 호출: 뱅크 0 5C7Bh(평소), 5CC9h(플레이어 사망 중). 보스 본체의 움직임은 객체 A 갱신에서 처리한다.
boss_update:
        call boss_trigger               ; ADE5  보스 구역의 끝에 닿았으면 보스전 시작
        ld   a,(g_D400)                 ; ADE8  진행 중인 보스 번호 (0 = 없음)
        dec  a                          ; ADEB
        ret  m                          ; ADEC  보스전이 아니면 끝
        call jump_inline_table          ; ADED  번호 - 1로 분기

; ---- b03_jtab_ADF0   ADF0h-ADFBh  (파일 06DF0h, 12바이트)
; 보스 관리 루틴 분기표 (색인 = g_D400 - 1 = 스테이지 - 1). 주소가 번호순이 아닌 것은 정상이다.
b03_jtab_ADF0:
        dw boss1_control                ; ADF0  [0] 스테이지 1 보스
        dw boss2_control                ; ADF2  [1] 스테이지 2 보스
        dw boss3_control                ; ADF4  [2] 스테이지 3 보스
        dw boss4_control                ; ADF6  [3] 스테이지 4 보스
        dw boss5_control                ; ADF8  [4] 스테이지 5 보스
        dw boss6_control                ; ADFA  [5] 스테이지 6 보스

; ---- boss_body_damage   ADFCh  (파일 06DFCh)
; 보스 본체가 맞았을 때의 처리: 피격색, 소리, HP 감소, 격파 기록. 여섯 보스의 갱신 루틴이 매 틱 처음에 부른다.
; 입력: IX = 보스 본체. 출력: 격파되면 g_boss_dead = 1, g_boss_dead_yx = 격파된 자리.
; g_boss_kill_count는 여기서 늘리기만 하고, 다른 곳에서 읽는 코드를 찾지 못함.
boss_body_damage:
        ld   a,(ix+025h)                ; ADFC  +25h: 첫 스프라이트의 색 (bit7 = 전송 완료)
        cp   08ch                       ; ADFF  피격색 0Ch가 이미 화면에 나갔는가
        ld   de,tbl_obj_a_colors        ; AE01
        call z,obj_set_colors           ; AE04  나갔으면 타입의 원래 색으로 복구
        ld   a,(g_player_state)         ; AE07
        cp   002h                       ; AE0A  플레이어 사망 중이면
        jr   nz,L_AE12                  ; AE0C
        ld   (ix+013h),000h             ; AE0E  피격을 무시
L_AE12:
        ld   a,(ix+013h)                ; AE12  +13h: 피격 플래그
        and  00bh                       ; AE15  탄 비트(0, 1, 3)만. bit2(몸 접촉)는 제외
        ret  z                          ; AE17
        ld   a,(g_area)                 ; AE18
        cp   017h                       ; AE1B  지역 17h = 스테이지 6 보스 구역
        ld   a,030h                     ; AE1D  보통 피격음 30h
        jr   nz,L_AE23                  ; AE1F
        ld   a,031h                     ; AE21  스테이지 6 보스는 31h
L_AE23:
        call sound_request_filtered     ; AE23
        ld   de,tbl_colors_boss_hit     ; AE26  스프라이트를 모두 색 12로
        call obj_write_sprite_colors    ; AE29
        call obj_apply_damage           ; AE2C  HP를 줄인다. 캐리 = 격파
        ret  nc                         ; AE2F
        ld   l,(ix+003h)                ; AE30  격파된 Y
        ld   h,(ix+005h)                ; AE33  격파된 X
        ld   (g_boss_dead_yx),hl        ; AE36
        xor  a                          ; AE39
        ld   (ix+068h),a                ; AE3A  +68h = 0: 짝 객체와 좌표 공유를 끊음
        inc  a                          ; AE3D
        ld   (g_boss_dead),a            ; AE3E  보스 격파 표시
        ld   a,(g_boss_kill_count)      ; AE41  격파 수 +1
        inc  a                          ; AE44
        ld   (g_boss_kill_count),a      ; AE45
        ret                             ; AE48

; ---- tbl_colors_boss_hit   AE49h-AE54h  (파일 06E49h, 12바이트)
; 보스가 맞았을 때 쓰는 스프라이트 색 12개. AE26h에서 obj_write_sprite_colors에 넘긴다.
tbl_colors_boss_hit:
        db 0Ch,0Ch,0Ch,0Ch,0Ch,0Ch,0Ch,0Ch,0Ch,0Ch,0Ch,0Ch  ; AE49  모두 색 12

; ---- objA_shootable_no_score   AE55h  (파일 06E55h)
; 탄에 맞으면 HP를 줄이고, 격파되면 점수나 폭발 없이 소리만 내고 사라진다. 입력: IX = 객체.
; 타입 24h, 2Ah, 2Bh, 30h와 다른 보스 탄들이 쓴다. 객체를 해제해도 호출자로 돌아간다.
objA_shootable_no_score:
        ld   a,(ix+013h)                ; AE55  +13h: 피격 플래그
        and  a                          ; AE58
        ret  z                          ; AE59  맞지 않았으면 끝
        call obj_apply_damage           ; AE5A  캐리 = HP가 다함
        ret  nc                         ; AE5D
        ld   a,011h                     ; AE5E  격파음 11h
        call sound_request_filtered     ; AE60
        jp   obj_free                   ; AE63

; ---- boss_end_wait   AE66h  (파일 06E66h)
; 보스 1~5의 관리 단계 2: 폭발 뒤 대기가 끝나면 보스전을 끝내고 스크롤을 다시 움직인다.
; 보스 6의 관리 루틴은 이 루틴을 쓰지 않는다.
boss_end_wait:
        ld   hl,g_boss_end_timer        ; AE66  폭발 뒤 대기 (3Ch틱에서 감소)
        dec  (hl)                       ; AE69
        ret  nz                         ; AE6A
        xor  a                          ; AE6B
        ld   (g_D400),a                 ; AE6C  진행 중인 보스 없음
        ld   (g_boss_hp_now),a          ; AE6F  남은 HP 기록 지움
        ld   (g_boss_hp_carry),a        ; AE72  이어받을 HP도 지움
        ld   hl,g_scroll_freeze_req     ; AE75
        res  0,(hl)                     ; AE78  bit0 = 보스전의 스크롤 정지 요청 해제
        ld   a,043h                     ; AE7A  소리 43h (보스전 뒤의 음악으로 추정)
        jp   sound_request_filtered     ; AE7C

; ---- boss_drop_item   AE7Fh  (파일 06E7Fh)
; 격파한 자리에 스테이지별 영목(다른 스테이지의 문을 여는 아이템)을 놓는다. 이미 가졌으면 놓지 않는다.
; 호출: 보스 1~5의 관리 루틴. 스테이지 6에서 부르면 표 밖을 읽지만 그런 호출은 없다.
boss_drop_item:
        ld   a,(g_stage)                ; AE7F
        ld   hl,L_AE9C+2                ; AE82  AE9Eh = 표의 바로 앞. 스테이지가 1부터이므로
        call add_hl_a                   ; AE85
        ld   a,(hl)                     ; AE88  표 값 n = 1~5
        ld   b,a                        ; AE89
        add  a,a                        ; AE8A
        add  a,a                        ; AE8B  아이템 보유 칸은 4바이트 간격
        ld   hl,g_item_door2_keys_6     ; AE8C  아이템 1Bh의 칸 + 4n = 아이템 1Bh + n의 칸
        call add_hl_a                   ; AE8F
        ld   a,(hl)                     ; AE92  가진 개수
        and  a                          ; AE93
        ret  nz                         ; AE94  이미 가졌으면 놓지 않음
        ld   a,01bh                     ; AE95
        add  a,b                        ; AE97  아이템 번호 = 1Bh + n
        ld   de,(g_boss_dead_yx)        ; AE98  D = X, E = Y: 격파된 자리

; 영목을 놓고 끝낸다. 이 JP 명령의 마지막 바이트 주소(AE9Eh)가 바로 뒤 표의 기준(색인 0)으로 쓰인다.
L_AE9C:
        jp   item_spawn                 ; AE9C  한도에 걸리면 아이템 대신 점수 표시가 나온다

; ---- tbl_boss_item_by_stage   AE9Fh-AEA3h  (파일 06E9Fh, 5바이트)
; 스테이지 1~5의 보스가 주는 영목 번호 n (아이템 번호 = 1Bh + n). 기준 주소는 AE9Eh, 색인은 스테이지(1부터).
; 차례로 充(20h), 天(1Ch), 空(1Dh), 水(1Eh), 明(1Fh).
tbl_boss_item_by_stage:
        db 05h,01h,02h,03h,04h          ; AE9F  스테이지 1~5

; ---- boss_appear_blink   AEA4h  (파일 06EA4h)
; 보스의 등장 연출: 처음에는 계속 보이고, 남은 시간이 38h 아래면 2틱 간격으로 점멸한다. 끝나면 상태를 1 늘린다.
; 입력: IX = 보스. 출력: Z = 아직 등장 중, NZ = 이번 틱에 끝남. 호출: 보스 1, 2, 3, 5, 6의 상태 0.
boss_appear_blink:
        ld   (ix+006h),000h             ; AEA4  등장 중에는 움직이지 않음
        dec  (ix+011h)                  ; AEA8  +11h: 등장 남은 틱
        jr   z,L_AEC7                   ; AEAB
        ld   a,(ix+011h)                ; AEAD
        cp   038h                       ; AEB0  38h틱 이상 남았으면 점멸하지 않음
        jr   nc,L_AEC2                  ; AEB2
        ld   a,(g_play_frame_counter)   ; AEB4
        and  002h                       ; AEB7  프레임 카운터 bit1: 2틱마다 바뀜
        ld   c,000h                     ; AEB9  0 = 안 보임
        jr   z,L_AEBE                   ; AEBB
        inc  c                          ; AEBD  1 = 보임
L_AEBE:
        ld   a,001h                     ; AEBE  A = 1: 등장 중
        jr   L_AECD                     ; AEC0
L_AEC2:
        ld   a,001h                     ; AEC2  계속 보이고 등장 중
        ld   c,a                        ; AEC4
        jr   L_AECD                     ; AEC5
L_AEC7:
        inc  (ix+001h)                  ; AEC7  상태를 1 늘림
        xor  a                          ; AECA  A = 0: 등장 끝
        ld   c,001h                     ; AECB  끝나면 항상 보이게
L_AECD:
        ld   (ix+014h),c                ; AECD  +14h: 표시 여부
        ld   (g_boss_appearing),a       ; AED0  짝 객체(34h~39h)는 이 값이 0이 되어야 부딪침
        xor  001h                       ; AED3  등장 중 1 → Z, 끝 0 → NZ
        ret                             ; AED5

; ---- boss_hp_carry_apply   AED6h  (파일 06ED6h)
; 보스를 다시 만났을 때 HP를 이어받는다. 보스전 도중에 끊긴 기록이 없으면 타입의 기본 HP 그대로 둔다.
; 새 HP = (직전에 이어받은 HP 또는 기본 HP + 끊길 때의 HP) / 2. 재도전을 쉽게 하려는 것으로 보인다(추정).
; 입력: IX = 보스. 호출: 각 보스의 초기화.
boss_hp_carry_apply:
        ld   a,(g_boss_hp_now)          ; AED6  지난번에 끊길 때 남은 HP
        and  a                          ; AED9
        ret  z                          ; AEDA  0이면 처음 만난 것
        ld   b,a                        ; AEDB
        ld   a,(g_boss_hp_carry)        ; AEDC  직전에 이어받은 HP
        and  a                          ; AEDF
        jr   nz,L_AEE5                  ; AEE0  두 번째 재도전부터는 이 값을 쓴다
        ld   a,(ix+012h)                ; AEE2  첫 재도전이면 +12h: 타입의 기본 HP
L_AEE5:
        add  a,b                        ; AEE5
        srl  a                          ; AEE6  두 값의 평균
        ld   (ix+012h),a                ; AEE8  +12h: 시작 HP
        ld   a,b                        ; AEEB
        ld   (g_boss_hp_carry),a        ; AEEC  다음 재도전의 기준 = 이번에 끊긴 HP
        ret                             ; AEEF

; ---- boss_hp_carry_publish   AEF0h  (파일 06EF0h)
; 보스의 현재 HP를 매 틱 기록해 둔다. 재도전 때 boss_hp_carry_apply가 읽는다. 입력: IX = 보스.
boss_hp_carry_publish:
        ld   a,(ix+012h)                ; AEF0  +12h: 현재 HP
        ld   (g_boss_hp_now),a          ; AEF3
        ret                             ; AEF6

; ---- boss_explode_at   AEF7h  (파일 06EF7h)
; 보스 폭발: 객체 A를 모두 지우고, 격파된 자리 둘레에 폭발(타입 2Ch)을 B개 만든다.
; 입력: HL = {dY, dX} 쌍의 표, B = 개수. 출력: g_boss_end_timer = 60틱. 파괴: AF, BC, DE, HL, IX.
; 호출: 보스 1~6의 관리 루틴.
boss_explode_at:
        push hl                         ; AEF7
        push bc                         ; AEF8
        call objA_free_all              ; AEF9  보스 본체, 짝 객체, 탄까지 모두 제거
        pop  bc                         ; AEFC
        pop  hl                         ; AEFD
        ld   c,02ch                     ; AEFE  폭발 객체 (타입 2Ch)
L_AF00:
        ld   a,(g_boss_dead_yx)         ; AF00  격파된 Y (워드의 하위 바이트)
        ld   e,(hl)                     ; AF03  표의 dY (부호 있음)
        inc  hl                         ; AF04
        add  a,e                        ; AF05
        ld   e,a                        ; AF06  E = 폭발 Y
        ld   a,(g_boss_dead_x)          ; AF07  격파된 X
        ld   d,(hl)                     ; AF0A  표의 dX (부호 있음)
        inc  hl                         ; AF0B
        add  a,d                        ; AF0C
        ld   d,a                        ; AF0D  D = 폭발 X
        push hl                         ; AF0E
        push bc                         ; AF0F
        call object_a_alloc             ; AF10  폭발 하나 생성
        pop  bc                         ; AF13
        pop  hl                         ; AF14
        djnz L_AF00                     ; AF15  폭발 개수만큼
        ld   a,03ch                     ; AF17  폭발 뒤 60틱 대기
        ld   (g_boss_end_timer),a       ; AF19
        ret                             ; AF1C

; ---- objA_init_34   AF1Dh  (파일 06F1Dh)
; 타입 34h의 초기화: 보스 3의 짝 객체(플레이어와 부딪치는 몸통 상자). 입력: IX = 객체.
; 타입 34h~39h는 상자만 다르고, 보스 본체가 매 틱 자기 좌표를 바로 앞 칸인 짝 객체에 복사한다.
objA_init_34:
        ld   hl,objA3x_box_1            ; AF1D  보스 3의 몸통 상자
        jr   L_AF39                     ; AF20

; ---- objA_init_35   AF22h  (파일 06F22h)
; 타입 35h의 초기화: 보스 2의 짝 객체.
objA_init_35:
        ld   hl,objA3x_box_2            ; AF22  보스 2의 몸통 상자
        jr   L_AF39                     ; AF25

; ---- objA_init_36   AF27h  (파일 06F27h)
; 타입 36h의 초기화: 보스 4의 짝 객체.
objA_init_36:
        ld   hl,objA3x_box_3            ; AF27  보스 4의 몸통 상자
        jr   L_AF39                     ; AF2A

; ---- objA_init_37   AF2Ch  (파일 06F2Ch)
; 타입 37h의 초기화: 보스 5의 짝 객체.
objA_init_37:
        ld   hl,objA3x_box_4            ; AF2C  보스 5의 몸통 상자
        jr   L_AF39                     ; AF2F

; ---- objA_init_38   AF31h  (파일 06F31h)
; 타입 38h의 초기화: 보스 6의 짝 객체.
objA_init_38:
        ld   hl,objA3x_box_5            ; AF31  보스 6의 몸통 상자
        jr   L_AF39                     ; AF34

; ---- objA_init_39   AF36h  (파일 06F36h)
; 타입 39h의 초기화: 보스 1의 짝 객체. 끝의 L_AF39는 34h~39h가 같이 쓴다.
objA_init_39:
        ld   hl,objA3x_box_0            ; AF36  보스 1의 몸통 상자
L_AF39:
        ld   (ix+006h),000h             ; AF39  스스로는 움직이지 않음
        ld   (ix+010h),037h             ; AF3D  +10h: 그림 37h
        jp   obj_set_hitbox_kind3       ; AF41  처음에는 판정 없음. 등장이 끝나면 플레이어와만 판정

; ---- objA3x_box_0   AF44h-AF47h  (파일 06F44h, 4바이트)
; 타입 39h(보스 1)의 판정 상자 {dY, dX, 높이, 너비}.
objA3x_box_0:
        db 0E1h,0F0h,20h,20h            ; AF44  Y -31~0, X -16~+15

; ---- objA3x_box_1   AF48h-AF4Bh  (파일 06F48h, 4바이트)
; 타입 34h(보스 3)의 판정 상자 {dY, dX, 높이, 너비}.
objA3x_box_1:
        db 0E1h,0F7h,20h,13h            ; AF48  Y -31~0, X -9~+9

; ---- objA3x_box_2   AF4Ch-AF4Fh  (파일 06F4Ch, 4바이트)
; 타입 35h(보스 2)의 판정 상자 {dY, dX, 높이, 너비}.
objA3x_box_2:
        db 0E1h,0F4h,20h,18h            ; AF4C  Y -31~0, X -12~+11

; ---- objA3x_box_3   AF50h-AF53h  (파일 06F50h, 4바이트)
; 타입 36h(보스 4)의 판정 상자 {dY, dX, 높이, 너비}.
objA3x_box_3:
        db 0D1h,0F4h,30h,1Ch            ; AF50  Y -47~0, X -12~+15

; ---- objA3x_box_4   AF54h-AF57h  (파일 06F54h, 4바이트)
; 타입 37h(보스 5)의 판정 상자 {dY, dX, 높이, 너비}.
objA3x_box_4:
        db 0D1h,0F0h,30h,20h            ; AF54  Y -47~0, X -16~+15

; ---- objA3x_box_5   AF58h-AF5Bh  (파일 06F58h, 4바이트)
; 타입 38h(보스 6)의 판정 상자 {dY, dX, 높이, 너비}. 보스 5의 상자와 같은 값이다.
objA3x_box_5:
        db 0D1h,0F0h,30h,20h            ; AF58  Y -47~0, X -16~+15

; ---- kill_small_enemies   AF5Ch  (파일 06F5Ch)
; 화면의 일반 적(타입 01h~1Ah)을 모두 폭발로 바꾼다. 점수와 아이템은 주지 않는다. 파괴: AF, BC, DE, HL, IX.
; 호출: 뱅크 2 95C7h(조각상 메시지를 본 뒤).
kill_small_enemies:
        ld   hl,g_enemyA                ; AF5C  객체 A 10칸
        ld   b,00ah                     ; AF5F
L_AF61:
        ld   a,(hl)                     ; AF61  +00h: 타입
        and  a                          ; AF62
        jr   z,L_AF73                   ; AF63  빈 칸은 건너뜀
        cp   01bh                       ; AF65  1Bh 이상(보스, 탄, 깃털 등)은 그대로 둔다
        jr   nc,L_AF73                  ; AF67
        push bc                         ; AF69
        push hl                         ; AF6A
        push hl                         ; AF6B
        pop  ix                         ; AF6C  IX = 이 칸
        call obj_turn_into_explosion    ; AF6E  타입 2Ch로 바꾼다
        pop  hl                         ; AF71
        pop  bc                         ; AF72
L_AF73:
        ld   de,00080h                  ; AF73  칸 간격 80h바이트
        add  hl,de                      ; AF76
        djnz L_AF61                     ; AF77
        ret                             ; AF79

; ---- objA_free_all   AF7Ah  (파일 06F7Ah)
; 객체 A 10칸을 모두 해제하고 쓰던 스프라이트를 화면에서 치운다. 파괴: AF, BC, DE, HL. 호출: boss_explode_at.
objA_free_all:
        ld   hl,g_enemyA                ; AF7A  객체 A 10칸
        ld   b,00ah                     ; AF7D
L_AF7F:
        ld   a,(hl)                     ; AF7F
        and  a                          ; AF80
        jr   z,L_AF8A                   ; AF81  빈 칸은 건너뜀
        push bc                         ; AF83
        push hl                         ; AF84
        call obj_free_hl                ; AF85  타입을 0으로, 스프라이트는 숨김
        pop  hl                         ; AF88
        pop  bc                         ; AF89
L_AF8A:
        ld   de,00080h                  ; AF8A  칸 간격 80h바이트
        add  hl,de                      ; AF8D
        djnz L_AF7F                     ; AF8E
        ret                             ; AF90

; ---- boss_spawn_intro_pair   AF91h  (파일 06F91h)
; 보스 등장 장식(타입 21h) 두 개를 화면 양 끝에 만든다. 둘째는 아래 루틴으로 이어져 만든다.
; 파괴: AF, BC, DE, HL, IX. 보스의 초기화가 마지막에 부른다.
boss_spawn_intro_pair:
        ld   hl,rec_boss_intro_a        ; AF91  왼쪽 끝에서 시작하는 것
        call obj_a_alloc_from_3byte_record; AF94
        ld   hl,rec_boss_intro_b        ; AF97  오른쪽 끝에서 시작하는 것

; ---- obj_a_alloc_from_3byte_record   AF9Ah  (파일 06F9Ah)
; 3바이트 기록 {타입, X, Y}로 객체 A 하나를 만든다. 입력: HL = 기록. 출력: g_alloc_ok(1 = 성공), IX = 새 객체.
obj_a_alloc_from_3byte_record:
        ld   c,(hl)                     ; AF9A  타입
        inc  hl                         ; AF9B
        ld   d,(hl)                     ; AF9C  나올 X 좌표
        inc  hl                         ; AF9D
        ld   e,(hl)                     ; AF9E  나올 Y 좌표
        jp   object_a_alloc             ; AF9F

; ---- rec_boss_intro_a   AFA2h-AFA4h  (파일 06FA2h, 3바이트)
; 등장 장식 1의 기록 {타입, X, Y}. obj_a_alloc_from_3byte_record가 읽는다.
rec_boss_intro_a:
        db 21h,06h,5Dh                  ; AFA2  타입 21h, X = 06h, Y = 5Dh

; ---- rec_boss_intro_b   AFA5h-AFA7h  (파일 06FA5h, 3바이트)
; 등장 장식 2의 기록 {타입, X, Y}.
rec_boss_intro_b:
        db 21h,0FAh,03h                 ; AFA5  타입 21h, X = FAh, Y = 03h

; ---- objA_init_21   AFA8h  (파일 06FA8h)
; 타입 21h의 초기화: 보스가 나올 때 둘레를 도는 불꽃. 두 개가 서로 반대 방향에서 들어온다. 입력: IX = 객체.
objA_init_21:
        ld   hl,objA21_param            ; AFA8
        call obj_load_motion_template   ; AFAB  속도, 가속, 그림, 비행 시간을 넣는다
        xor  a                          ; AFAE
        ld   (ix+016h),a                ; AFAF  +16h: 궤도 색인 0에서 시작
        bit  7,(ix+005h)                ; AFB2  X의 bit7: 오른쪽 끝에서 나온 것인가
        ret  z                          ; AFB6
        ld   (ix+016h),006h             ; AFB7  오른쪽 것은 궤도의 반대편(색인 6)에서 시작
        call neg_vy                     ; AFBB  속도와 Y 가속을 모두 반대로
        call neg_vx                     ; AFBE
        jp   neg_ay                     ; AFC1

; ---- objA21_param   AFC4h-AFCEh  (파일 06FC4h, 11바이트)
; 타입 21h의 이동값 {Y 속도(2), X 속도(2), 가속 사용, Y 가속(2), X 가속(2), 그림, 타이머}.
; X는 8비트라 왼쪽 끝을 넘으면 화면 오른쪽으로 돌아 나온다.
objA21_param:
        db 00h,0F0h,00h,0F0h,01h,0C8h,00h,00h,00h,4Bh,07h   ; AFC4  Y 속도 -16, X 속도 -16, Y 가속 00C8h(+0.78), 그림 4Bh, 7틱

; ---- objA_upd_21   AFCFh  (파일 06FCFh)
; 타입 21h의 갱신: 상태 0은 궤도까지 날아가고, 상태 1은 12점 궤도를 56틱 돌다 사라진다. 입력: IX = 객체.
objA_upd_21:
        ld   bc,04b04h                  ; AFCF  그림 4Bh/4Ch를 4틱마다 교대
        call anim_two_frames            ; AFD2
        ld   b,(ix+001h)                ; AFD5  +01h: 상태
        djnz L_B002                     ; AFD8  상태 1이 아니면(0이면) 날아가는 중
        dec  (ix+011h)                  ; AFDA  궤도를 도는 남은 틱
        jr   nz,L_AFE2                  ; AFDD
        jp   obj_free                   ; AFDF  다 돌았으면 해제
L_AFE2:
        ld   a,(ix+016h)                ; AFE2  궤도 색인 0~11
        add  a,a                        ; AFE5  항목은 2바이트
        ld   hl,tbl_objA21_orbit        ; AFE6
        call add_hl_a                   ; AFE9
        ld   a,(ix+016h)                ; AFEC
        inc  a                          ; AFEF
        cp   00ch                       ; AFF0  12점을 다 돌면 0으로
        jr   c,L_AFF5                   ; AFF2
        xor  a                          ; AFF4
L_AFF5:
        ld   (ix+016h),a                ; AFF5  다음 틱에 쓸 색인
        ld   a,(hl)                     ; AFF8
        ld   (ix+003h),a                ; AFF9  표의 Y를 그대로 좌표로
        inc  hl                         ; AFFC
        ld   a,(hl)                     ; AFFD
        ld   (ix+005h),a                ; AFFE  표의 X를 그대로 좌표로
        ret                             ; B001

; 상태 0: 7틱이 지나면 직선 이동을 끝내고 궤도 상태로 넘어간다.
L_B002:
        dec  (ix+011h)                  ; B002  +11h: 남은 비행 틱
        ret  nz                         ; B005
        xor  a                          ; B006
        ld   (ix+006h),a                ; B007  속도 사용 안 함 (좌표는 표에서 직접 쓴다)
        ld   (ix+00bh),a                ; B00A  가속 사용 안 함
        ld   (ix+011h),038h             ; B00D  궤도를 56틱 돈다
        inc  (ix+001h)                  ; B011  상태 1로
        ret                             ; B014

; ---- tbl_objA21_orbit   B015h-B02Ch  (파일 07015h, 24바이트)
; 등장 장식의 궤도 {Y, X} 12점. objA_upd_21이 매 틱 한 점씩 옮긴다. 색인 0이 위쪽, 6이 아래쪽이다.
tbl_objA21_orbit:
        db 11h,77h                      ; B015
        db 19h,69h                      ; B017
        db 27h,61h                      ; B019
        db 37h,61h                      ; B01B
        db 46h,69h                      ; B01D
        db 4Eh,77h                      ; B01F
        db 4Eh,88h                      ; B021
        db 49h,97h                      ; B023
        db 37h,9Fh                      ; B025
        db 27h,9Fh                      ; B027
        db 19h,97h                      ; B029
        db 11h,88h                      ; B02B

; ---- boss_trigger   B02Dh  (파일 0702Dh)
; 보스전의 시작 조건을 검사한다. 보스 구역(지역 12h 이상)에서 스크롤 위치가 23h일 때 한 번 시작한다.
; 스테이지 6에서는 마음의 구슬 5개가 모두 있어야 하고, 하나라도 없으면 메시지 28h를 띄운다.
; 출력: g_D400 = 스테이지 번호, g_boss_step = 0. 파괴: AF, BC, DE, HL. 호출: boss_update(매 틱).
boss_trigger:
        ld   a,(g_D400)                 ; B02D
        and  a                          ; B030
        ret  nz                         ; B031  이미 보스전 중
        ld   a,(g_area)                 ; B032
        sub  012h                       ; B035  12h(18) 이상이 보스 구역
        ret  c                          ; B037  일반 지역이면 끝
        ld   hl,00023h                  ; B038  보스가 나오는 스크롤 위치
        ld   bc,(g_scroll_pos)          ; B03B
        and  a                          ; B03F  빼기 전에 캐리를 지운다
        sbc  hl,bc                      ; B040
        ret  nz                         ; B042  정확히 그 위치일 때만
        ld   a,(g_boss_dead)            ; B043  이미 격파했거나 구슬 부족으로 끝났는가
        and  a                          ; B046
        ret  nz                         ; B047
        ld   a,(g_stage)                ; B048
        cp   006h                       ; B04B  스테이지 6인가
        jr   nz,L_B060                  ; B04D  아니면 A = 스테이지 번호로 바로 시작
        ld   hl,g_item_hearts           ; B04F  마음의 구슬 5개의 보유 칸
        ld   b,005h                     ; B052
        xor  a                          ; B054
L_B055:
        cp   (hl)                       ; B055
        jr   z,L_B070                   ; B056  하나라도 0이면 시작하지 않음
        ld   de,00004h                  ; B058  보유 칸 간격 4바이트
        add  hl,de                      ; B05B
        djnz L_B055                     ; B05C
        ld   a,006h                     ; B05E  보스 번호 6

; 보스전 시작: 스크롤을 멈추고 보스 번호를 기록한다. 입력: A = 보스 번호(1~6).
L_B060:
        ld   hl,g_scroll_freeze_req     ; B060
        set  0,(hl)                     ; B063  bit0 = 보스전의 스크롤 정지 요청
        ld   l,a                        ; B065  L = 보스 번호, H = 0
        ld   h,000h                     ; B066
        ld   (g_D400),hl                ; B068  g_boss_step도 함께 0으로
        xor  a                          ; B06B
        ld   (g_boss_dead),a            ; B06C  격파 표시 지움
        ret                             ; B06F

; 마음의 구슬이 모자랄 때: 메시지를 띄우고, 같은 자리에서 다시 검사하지 않도록 g_boss_dead를 1로 둔다.
L_B070:
        ld   a,001h                     ; B070
        ld   (g_boss_dead),a            ; B072  보스는 없지만 다시 검사하지 않게 한다
        ld   a,028h                     ; B075  메시지 28h: 마음의 구슬 다섯 개가 필요하다
        ld   (g_message_no),a           ; B077
        ld   a,012h                     ; B07A  게임 상태 12h = 메시지 표시
        jp   set_state                  ; B07C

; ---- boss1_control   B07Fh  (파일 0707Fh)
; 스테이지 1 보스(斬鬼로 추정)의 관리. g_boss_step: 0 = 생성, 1 = 격파 기다림, 2 이상 = 폭발 뒤 대기.
; 호출: boss_update의 분기표. 파괴: AF, BC, DE, HL, IX.
; L_B098(단계 +1)은 다른 보스의 관리 루틴도 쓰는 공용 꼬리이다.
boss1_control:
        ld   a,(g_boss_step)            ; B07F
        dec  a                          ; B082  단계 0이면 음수, 1이면 0
        jr   z,L_B09D                   ; B083  단계 1: 격파 기다림
        jp   p,boss_end_wait            ; B085  단계 2 이상: 폭발 뒤 대기
        ld   c,039h                     ; B088  짝 객체를 먼저 만든다 (본체의 바로 앞 칸이 되도록)
        ld   de,08030h                  ; B08A  위치 X = 80h, Y = 30h
        call object_a_alloc             ; B08D
        ld   c,01bh                     ; B090  보스 본체 타입 1Bh
        ld   de,08030h                  ; B092  짝 객체와 같은 위치
        call object_a_alloc             ; B095
L_B098:
        ld   hl,g_boss_step             ; B098  단계 +1 (공용 꼬리)
        inc  (hl)                       ; B09B
        ret                             ; B09C

; 단계 1: 보스가 격파되면 영목, 점수, 폭발을 처리하고 다음 단계로 넘어간다.
L_B09D:
        ld   a,(g_boss_dead)            ; B09D
        and  a                          ; B0A0
        ret  z                          ; B0A1  아직 살아 있으면 끝
        call boss_drop_item             ; B0A2  充의 영목(아이템 20h)
        ld   hl,g_boss_defeated_bits    ; B0A5  격파한 보스 비트
        set  0,(hl)                     ; B0A8  bit0 = 스테이지 1 보스 격파
        ld   hl,00064h                  ; B0AA  점수 +100
        call add_score                  ; B0AD
        ld   a,04fh                     ; B0B0  격파음 4Fh
        call sound_request_filtered     ; B0B2
        ld   b,006h                     ; B0B5  폭발 6개
        ld   hl,tbl_boss1_explosions    ; B0B7
        call boss_explode_at            ; B0BA
        jr   L_B098                     ; B0BD

; ---- tbl_boss1_explosions   B0BFh-B0CAh  (파일 070BFh, 12바이트)
; 보스 1의 폭발 위치 {dY, dX} 6쌍. 격파된 자리에 더한다. boss_explode_at이 읽는다.
tbl_boss1_explosions:
        db 00h,00h                      ; B0BF  0, 0
        db 0F7h,0F5h                    ; B0C1  -9, -11
        db 0F6h,01h                     ; B0C3  -10, +1
        db 0F8h,0Bh                     ; B0C5  -8, +11
        db 0F0h,0FBh                    ; B0C7  -16, -5
        db 0EEh,05h                     ; B0C9  -18, +5

; ---- objA_init_1B   B0CBh  (파일 070CBh)
; 스테이지 1 보스 본체(타입 1Bh, 푸른 거인)의 초기화. 기본 HP는 32. 입력: IX = 객체.
objA_init_1B:
        ld   hl,objA1B_box              ; B0CB
        call obj_set_hitbox_kind3       ; B0CE  등장이 끝날 때까지 판정 없음
        ld   hl,objA1B_param            ; B0D1
        call obj_load_motion_template   ; B0D4  이동값과 등장 시간 64틱
        call boss_hp_carry_apply        ; B0D7  재도전이면 HP를 이어받는다
        xor  a                          ; B0DA
        ld   (ix+016h),a                ; B0DB  +16h: 갈 수 있는 방향 비트
        ld   (ix+019h),a                ; B0DE  +19h: 이번 이동에서 이미 쐈다는 표시
        ld   (ix+068h),001h             ; B0E1  +68h bit0 = 1: 앞 칸의 짝 객체에 좌표를 복사
        jp   boss_spawn_intro_pair      ; B0E5  등장 장식 두 개. 여기서 IX가 바뀐다

; ---- objA1B_param   B0E8h-B0F2h  (파일 070E8h, 11바이트)
; 보스 1의 이동값 {Y 속도(2), X 속도(2), 가속 사용, Y 가속(2), X 가속(2), 그림, 타이머}.
objA1B_param:
        db 00h,00h,00h,08h,00h,00h,00h,00h,00h,2Eh,40h      ; B0E8  X 속도 0800h(+8), 그림 2Eh, 등장 시간 64틱

; ---- objA1B_box   B0F3h-B0F6h  (파일 070F3h, 4바이트)
; 보스 1 본체의 판정 상자 {dY, dX, 높이, 너비}.
objA1B_box:
        db 0E1h,0F6h,20h,19h            ; B0F3  Y -31~0, X -10~+14

; ---- objA_upd_1B   B0F7h  (파일 070F7h)
; 보스 1 본체의 갱신: 피격을 처리하고 살아 있으면 상태별로 분기한다. 입력: IX = 보스.
objA_upd_1B:
        call boss_body_damage           ; B0F7  피격색, HP 감소, 격파 기록
        ld   a,(g_boss_dead)            ; B0FA
        and  a                          ; B0FD
        ret  nz                         ; B0FE  격파되었으면 아무것도 하지 않음
        call boss_hp_carry_publish      ; B0FF  재도전용으로 남은 HP를 기록
        ld   a,(ix+001h)                ; B102  +01h: 상태
        call jump_inline_table          ; B105  상태 0~4: B112 B123 B191 B1C0 B259

; ---- b03_jtab_B108   B108h-B111h  (파일 07108h, 10바이트)
; 보스 1의 상태 분기표 (색인 = +01h, 0부터).
b03_jtab_B108:
        dw boss1_st0_appear             ; B108  [0] 등장 점멸
        dw boss1_st1_move               ; B10A  [1] 상하좌우로 이동
        dw boss1_st2_stop_and_fire      ; B10C  [2] 멈춰서 발사
        dw boss1_st3_shake_choose_move          ; B10E  [3] 좌우로 떨고 다음 이동 선택
        dw boss1_st4_fire_in_line       ; B110  [4] 플레이어와 X가 맞을 때의 발사

; ---- boss1_st0_appear   B112h  (파일 07112h)
; 상태 0: 등장 점멸이 끝나면 처음 9틱의 이동(오른쪽 8픽셀씩)을 시작한다.
boss1_st0_appear:
        call boss_appear_blink          ; B112
        ret  z                          ; B115  Z = 아직 등장 중
        ld   (ix+006h),001h             ; B116  이동 시작
        ld   (ix+011h),009h             ; B11A  +11h: 이동 9틱
        ld   (ix+074h),000h             ; B11E  +74h = 0: 플레이어와 탄 모두 판정
        ret                             ; B122

; ---- boss1_st1_move   B123h  (파일 07123h)
; 상태 1: 정해진 틱 동안 한 방향으로 움직인다. 좌우로 가다 플레이어와 X가 맞으면 멈춰서 쏜다.
; 이동이 끝나면 다음에 갈 수 있는 방향을 +16h에 모으고, 난수로 발사(3/4) 또는 바로 다음 이동(1/4)을 고른다.
boss1_st1_move:
        ld   bc,02e08h                  ; B123  그림 2Eh/2Fh를 8틱마다 교대
        call anim_two_frames            ; B126
        ld   a,(ix+00ah)                ; B129  +0Ah: X 속도의 정수부
        and  a                          ; B12C
        jr   z,L_B14E                   ; B12D  상하로 움직이는 중이면 조준 검사를 하지 않음
        bit  0,(ix+019h)                ; B12F  이번 이동에서 이미 쐈는가
        jr   nz,L_B14E                  ; B133
        ld   a,(g_player_x)             ; B135  플레이어와의 X 차이
        sub  (ix+005h)                  ; B138
        add  a,004h                     ; B13B
        cp   008h                       ; B13D  차이가 -4~+3이면
        jr   c,L_B187                   ; B13F  상태 4로 가서 발사
        ld   a,(ix+005h)                ; B141  보스의 X
        add  a,034h                     ; B144
        cp   068h                       ; B146  X가 34h 이상 CCh 미만인가
        jr   nc,L_B14E                  ; B148
        ld   (ix+011h),001h             ; B14A  화면 끝에 가까우면 이번 틱에 이동을 끝낸다
L_B14E:
        dec  (ix+011h)                  ; B14E  남은 이동 틱
        ret  nz                         ; B151
        ld   a,(ix+003h)                ; B152  보스의 Y
        cp   048h                       ; B155  위쪽 자리(48h 미만)인가
        ld   c,001h                     ; B157  bit0 = 아래로 갈 수 있음
        jr   c,L_B15D                   ; B159
        ld   c,002h                     ; B15B  bit1 = 위로 갈 수 있음
L_B15D:
        ld   a,(ix+005h)                ; B15D
        cp   060h                       ; B160  X가 60h 이상이면
        jr   c,L_B166                   ; B162
        set  3,c                        ; B164  bit3 = 왼쪽으로 갈 수 있음
L_B166:
        cp   0a0h                       ; B166  X가 A0h 미만이면
        jr   nc,L_B16C                  ; B168
        set  2,c                        ; B16A  bit2 = 오른쪽으로 갈 수 있음
L_B16C:
        ld   (ix+016h),c                ; B16C  +16h: 갈 수 있는 방향 비트
        call rnd                        ; B16F
        and  003h                       ; B172
        jp   z,L_B1DC                   ; B174  1/4 확률: 쏘지 않고 바로 다음 이동을 고름
        ld   (ix+00ah),000h             ; B177  X 속도 정지
        ld   (ix+008h),000h             ; B17B  Y 속도 정지
L_B17F:
        ld   (ix+018h),008h             ; B17F  +18h: 발사 동작 8틱
        inc  (ix+001h)                  ; B183  상태 2로 (B187h에서 오면 4로)
        ret                             ; B186

; 이동 중 플레이어와 X가 맞은 경우: 이동을 멈추고 상태 4로 간다. 남은 이동 틱(+11h)과 속도는 그대로 둔다.
L_B187:
        ld   (ix+001h),003h             ; B187  바로 뒤에서 1이 더해져 상태 4가 된다
        ld   (ix+006h),000h             ; B18B  좌표를 멈춘다
        jr   L_B17F                     ; B18F

; ---- boss1_st2_stop_and_fire   B191h  (파일 07191h)
; 상태 2: 8틱 동안 멈춰 있고 그 가운데 한 번 쏜다. 끝나면 떠는 상태로 넘어간다. 상태 4도 L_B1A6으로 쏜다.
boss1_st2_stop_and_fire:
        dec  (ix+018h)                  ; B191  +18h: 발사 동작 남은 틱
        ld   a,(ix+018h)                ; B194
        cp   006h                       ; B197
        jr   z,L_B1A6                   ; B199  6틱 남았을 때 발사
        ret  nc                         ; B19B  7이면 아직 기다림
        and  a                          ; B19C
        ret  nz                         ; B19D  1~5면 쏜 뒤의 대기
        ld   (ix+011h),002h             ; B19E  떠는 상태의 카운터는 2에서 시작
        inc  (ix+001h)                  ; B1A2  상태 3으로
        ret                             ; B1A5

; 보스 1의 발사: 던지는 그림으로 바꾸고 자기 자리에 타입 24h를 만든다. 입력: IX = 보스. 파괴에 IX 포함.
L_B1A6:
        ld   (ix+010h),030h             ; B1A6  그림 30h (발사 자세)
        ld   a,(g_snd_ch0_id)           ; B1AA  채널 0에서 무언가 재생 중일 때만
        or   a                          ; B1AD
        jr   z,L_B1B5                   ; B1AE
        ld   a,029h                     ; B1B0  발사음 29h
        call sound_request_filtered     ; B1B2
L_B1B5:
        ld   c,024h                     ; B1B5  낙하탄 타입 24h
        ld   e,(ix+003h)                ; B1B7  보스의 위치에서
        ld   d,(ix+005h)                ; B1BA
        jp   object_a_alloc             ; B1BD

; ---- boss1_st3_shake_choose_move   B1C0h  (파일 071C0h)
; 상태 3: 24틱 동안 좌우로 4픽셀씩 떨고, 끝나면 L_B1DC에서 다음 이동을 고른다.
boss1_st3_shake_choose_move:
        ld   bc,02e08h                  ; B1C0  그림 2Eh/2Fh를 8틱마다 교대
        call anim_two_frames            ; B1C3
        ld   a,(ix+011h)                ; B1C6  +11h: 떠는 카운터 (2에서 1Ah까지)
        cp   01ah                       ; B1C9
        jr   nc,L_B1DC                  ; B1CB  1Ah가 되면 다음 이동 선택
        bit  2,a                        ; B1CD  4틱마다 방향이 바뀜
        ld   a,004h                     ; B1CF  오른쪽 +4
        jr   nz,L_B1D5                  ; B1D1
        neg                             ; B1D3  왼쪽 -4
L_B1D5:
        ld   (ix+00ah),a                ; B1D5  +0Ah: X 속도 정수부
        inc  (ix+011h)                  ; B1D8
        ret                             ; B1DB

; 다음 이동 방향을 고른다. 반은 플레이어 쪽 좌우 이동, 반은 상하 또는 좌우를 난수로 정한다.
; 입력: IX = 보스, +16h = 갈 수 있는 방향(bit0 아래, 1 위, 2 오른쪽, 3 왼쪽). 출력: 속도, 이동 틱, 상태 1.
L_B1DC:
        ld   (ix+019h),000h             ; B1DC  새 이동에서 다시 조준할 수 있게 한다
        call rnd                        ; B1E0
        and  001h                       ; B1E3
        jr   z,L_B209                   ; B1E5  1/2 확률: 플레이어 쪽으로
        call rnd                        ; B1E7
        ld   c,003h                     ; B1EA  상하 방향 비트
        and  001h                       ; B1EC
        jr   z,L_B1F2                   ; B1EE
        ld   c,00ch                     ; B1F0  좌우 방향 비트
L_B1F2:
        ld   a,(ix+016h)                ; B1F2
        and  c                          ; B1F5  고른 축에서 갈 수 있는 방향만
        cp   00ch                       ; B1F6  좌우 둘 다 가능할 때만 0Ch
        jr   c,L_B222                   ; B1F8  하나로 정해졌으면 그 방향으로
        push af                         ; B1FA  좌우 둘 다 가능하면 난수로 하나를 고름
        call rnd                        ; B1FB
        and  001h                       ; B1FE
        ld   c,008h                     ; B200  왼쪽
        jr   z,L_B206                   ; B202
        ld   c,004h                     ; B204  오른쪽
L_B206:
        pop  af                         ; B206  좌우 둘 다 가능한 값 0Ch를 되찾음
        jr   L_B219                     ; B207

; 플레이어가 있는 쪽의 좌우 방향을 고른다. 그쪽으로 갈 수 없으면 상하로 움직인다.
L_B209:
        ld   a,(g_player_x)             ; B209
        ld   c,(ix+005h)                ; B20C  보스의 X
        cp   c                          ; B20F  캐리 = 플레이어가 왼쪽
        ld   c,004h                     ; B210  오른쪽 (플래그는 그대로)
        jr   nc,L_B216                  ; B212
        ld   c,008h                     ; B214  왼쪽
L_B216:
        ld   a,(ix+016h)                ; B216
L_B219:
        and  c                          ; B219  갈 수 있는 방향인가
        and  a                          ; B21A
        jr   nz,L_B222                  ; B21B  갈 수 있으면 그 방향
        ld   a,(ix+016h)                ; B21D
        and  003h                       ; B220  아니면 상하 가운데 가능한 쪽

; 방향 비트를 이동 기록으로 바꾸어 속도와 이동 틱을 넣고 상태 1로 간다. 입력: A = 방향 비트.
L_B222:
        bit  0,a                        ; B222  bit0: 아래
        ld   hl,rec_boss1_move_0        ; B224
        jr   nz,L_B23A                  ; B227
        bit  1,a                        ; B229  bit1: 위
        ld   hl,rec_boss1_move_1        ; B22B
        jr   nz,L_B23A                  ; B22E
        bit  2,a                        ; B230  bit2: 오른쪽
        ld   hl,rec_boss1_move_2        ; B232
        jr   nz,L_B23A                  ; B235
        ld   hl,rec_boss1_move_3        ; B237  나머지: 왼쪽
L_B23A:
        ld   a,(hl)                     ; B23A
        ld   (ix+008h),a                ; B23B  +08h: Y 속도 정수부
        inc  hl                         ; B23E
        ld   a,(hl)                     ; B23F
        ld   (ix+00ah),a                ; B240  +0Ah: X 속도 정수부
        inc  hl                         ; B243
        ld   a,(hl)                     ; B244
        ld   (ix+011h),a                ; B245  +11h: 이동 틱
        ld   (ix+001h),001h             ; B248  상태 1 = 이동
        ret                             ; B24C

; ---- rec_boss1_move_0   B24Dh-B24Fh  (파일 0724Dh, 3바이트)
; 보스 1의 이동 기록: 아래 {Y 속도, X 속도, 틱 수}. 속도는 정수부만. L_B23A가 읽는다.
rec_boss1_move_0:
        db 06h,00h,09h                  ; B24D  아래로 6픽셀씩 9틱

; ---- rec_boss1_move_1   B250h-B252h  (파일 07250h, 3바이트)
; 보스 1의 이동 기록: 위 {Y 속도, X 속도, 틱 수}.
rec_boss1_move_1:
        db 0FAh,00h,09h                 ; B250  위로 6픽셀씩 9틱

; ---- rec_boss1_move_2   B253h-B255h  (파일 07253h, 3바이트)
; 보스 1의 이동 기록: 오른쪽 {Y 속도, X 속도, 틱 수}.
rec_boss1_move_2:
        db 00h,08h,09h                  ; B253  오른쪽으로 8픽셀씩 9틱

; ---- rec_boss1_move_3   B256h-B258h  (파일 07256h, 3바이트)
; 보스 1의 이동 기록: 왼쪽 {Y 속도, X 속도, 틱 수}.
rec_boss1_move_3:
        db 00h,0F8h,09h                 ; B256  왼쪽으로 8픽셀씩 9틱

; ---- boss1_st4_fire_in_line   B259h  (파일 07259h)
; 상태 4: 플레이어와 X가 맞아 멈춘 동안 한 번 쏘고, 멈추기 전의 이동을 이어서 한다.
boss1_st4_fire_in_line:
        dec  (ix+018h)                  ; B259  +18h: 발사 동작 남은 틱
        ld   a,(ix+018h)                ; B25C
        cp   006h                       ; B25F
        jp   z,L_B1A6                   ; B261  6틱 남았을 때 발사
        ret  nc                         ; B264  7이면 아직 기다림
        and  a                          ; B265
        ret  nz                         ; B266  1~5면 쏜 뒤의 대기
        inc  (ix+019h)                  ; B267  이번 이동에서는 더 쏘지 않음
        inc  (ix+006h)                  ; B26A  이동 다시 시작 (0 → 1)
        ld   (ix+001h),001h             ; B26D  상태 1로
        ret                             ; B271

; ---- objA_init_24   B272h  (파일 07272h)
; 타입 24h의 초기화: 보스 1이 쏘는 떨어지는 불기둥. 입력: IX = 객체.
; X 가속은 처음의 X 차이에 비례하고 최대 0020h이며, 플레이어 쪽을 향한다.
objA_init_24:
        ld   hl,objA24_box              ; B272
        call obj_set_hitbox             ; B275  판정 종류 0: 플레이어와 탄 모두
        ld   hl,objA24_param            ; B278
        call obj_load_motion_template   ; B27B
        ld   a,(g_player_x)             ; B27E  X 차이 = 플레이어 - 탄
        ld   c,(ix+005h)                ; B281
        sub  c                          ; B284
        ld   b,000h                     ; B285  B = 0: 플레이어가 오른쪽
        jr   nc,L_B28C                  ; B287
        neg                             ; B289  왼쪽이면 차이의 크기로
        inc  b                          ; B28B  B = 1: 플레이어가 왼쪽
L_B28C:
        cp   020h                       ; B28C  최대 20h로 제한
        jr   c,L_B292                   ; B28E
        ld   a,020h                     ; B290
L_B292:
        ld   (ix+00eh),a                ; B292  +0Eh: X 가속의 하위 바이트 (8.8의 소수부)
        bit  0,b                        ; B295
        ret  z                          ; B297
        jp   neg_ax                     ; B298  플레이어가 왼쪽이면 가속도 왼쪽으로

; ---- objA24_param   B29Bh-B2A5h  (파일 0729Bh, 11바이트)
; 타입 24h의 이동값 {Y 속도(2), X 속도(2), 가속 사용, Y 가속(2), X 가속(2), 그림, 타이머}.
objA24_param:
        db 00h,05h,00h,00h,01h,00h,00h,00h,00h,3Eh,00h      ; B29B  Y 속도 0500h(+5), 가속 사용, 그림 3Eh

; ---- objA24_box   B2A6h-B2A9h  (파일 072A6h, 4바이트)
; 타입 24h의 판정 상자 {dY, dX, 높이, 너비}.
objA24_box:
        db 0E6h,0F8h,1Ah,10h            ; B2A6  Y -26~-1, X -8~+7

; ---- objA_upd_24   B2AAh  (파일 072AAh)
; 타입 24h의 갱신: 탄에 맞으면 피해를 계산하고 격파되면 사라진다. 이동과 가속은 공통 처리가 한다.
objA_upd_24:
        jp   objA_shootable_no_score    ; B2AA  피격과 격파만 처리

; ---- boss3_control   B2ADh  (파일 072ADh)
; 스테이지 3 보스(邪鬼)의 관리. 단계 구성은 boss1_control과 같다. 호출: boss_update의 분기표.
boss3_control:
        ld   a,(g_boss_step)            ; B2AD
        dec  a                          ; B2B0  단계 0이면 음수, 1이면 0
        jr   z,L_B2C9                   ; B2B1  단계 1: 격파 기다림
        jp   p,boss_end_wait            ; B2B3  단계 2 이상: 폭발 뒤 대기
        ld   c,034h                     ; B2B6  짝 객체 타입 34h를 먼저 만든다
        ld   de,08030h                  ; B2B8  위치 X = 80h, Y = 30h
        call object_a_alloc             ; B2BB
        ld   c,01ch                     ; B2BE  보스 본체 타입 1Ch
        ld   de,08030h                  ; B2C0  짝 객체와 같은 위치
        call object_a_alloc             ; B2C3
        jp   L_B098                     ; B2C6  단계 +1

; 단계 1: 보스 3이 격파되면 영목, 점수, 폭발을 처리하고 다음 단계로 넘어간다.
L_B2C9:
        ld   a,(g_boss_dead)            ; B2C9
        and  a                          ; B2CC
        ret  z                          ; B2CD  아직 살아 있으면 끝
        call boss_drop_item             ; B2CE  空의 영목(아이템 1Dh)
        ld   hl,g_boss_defeated_bits    ; B2D1  격파한 보스 비트
        set  2,(hl)                     ; B2D4  bit2 = 스테이지 3 보스 격파
        ld   hl,00064h                  ; B2D6  점수 +100
        call add_score                  ; B2D9
        ld   a,04fh                     ; B2DC  격파음 4Fh
        call sound_request_filtered     ; B2DE
        ld   b,006h                     ; B2E1  폭발 6개
        ld   hl,tbl_boss3_explosions    ; B2E3
        call boss_explode_at            ; B2E6
        jp   L_B098                     ; B2E9

; ---- tbl_boss3_explosions   B2ECh-B2F7h  (파일 072ECh, 12바이트)
; 보스 3의 폭발 위치 {dY, dX} 6쌍. 격파된 자리에 더한다. boss_explode_at이 읽는다.
tbl_boss3_explosions:
        db 01h,0FDh                     ; B2EC  +1, -3
        db 0FDh,05h                     ; B2EE  -3, +5
        db 0F9h,0FAh                    ; B2F0  -7, -6
        db 0F7h,00h                     ; B2F2  -9, 0
        db 0F5h,06h                     ; B2F4  -11, +6
        db 0EFh,0FFh                    ; B2F6  -17, -1

; ---- objA_init_1C   B2F8h  (파일 072F8h)
; 스테이지 3 보스 본체(타입 1Ch, 거대한 얼굴)의 초기화. 기본 HP는 30. 입력: IX = 객체.
; 끝에 닿았다는 표시 +18h는 여기서도 할당 루틴에서도 지우지 않는다. 옛 값이 남으면 첫 반전을 건너뛸 수 있다.
objA_init_1C:
        ld   hl,objA1C_box              ; B2F8
        call obj_set_hitbox_kind3       ; B2FB  등장이 끝날 때까지 판정 없음
        ld   hl,objA1C_param            ; B2FE
        call obj_load_motion_template   ; B301  이동값과 등장 시간 64틱
        call boss_hp_carry_apply        ; B304  재도전이면 HP를 이어받는다
        ld   (ix+017h),000h             ; B307  +17h: 물결의 반주기 번호 (짝수 = 하강, 홀수 = 상승)
        ld   (ix+016h),034h             ; B30B  +16h: 이동 시간 52틱
        ld   (ix+068h),001h             ; B30F  +68h bit0 = 1: 앞 칸의 짝 객체에 좌표를 복사
        jp   boss_spawn_intro_pair      ; B313  등장 장식 두 개

; ---- objA1C_param   B316h-B320h  (파일 07316h, 11바이트)
; 보스 3의 이동값 {Y 속도(2), X 속도(2), 가속 사용, Y 가속(2), X 가속(2), 그림, 타이머}.
objA1C_param:
        db 00h,00h,00h,04h,00h,00h,00h,00h,00h,31h,40h      ; B316  X 속도 0400h(+4), 그림 31h, 등장 시간 64틱

; ---- objA1C_box   B321h-B324h  (파일 07321h, 4바이트)
; 보스 3 본체의 판정 상자 {dY, dX, 높이, 너비}. 몸통(짝 객체의 상자)보다 작아 탄에 맞는 곳이 좁다.
objA1C_box:
        db 0F8h,0F8h,07h,11h            ; B321  Y -8~-2, X -8~+8

; ---- objA_upd_1C   B325h  (파일 07325h)
; 보스 3 본체의 갱신. 상태 0 = 등장(B3CDh), 1 = 물결 모양으로 이동(여기), 2 = 멈춰서 발사(B3A0h). 입력: IX = 보스.
; 상태 1: 좌우로 4픽셀씩 가면서 Y는 14틱마다 표를 앞뒤로 번갈아 읽어 오르내린다. 52틱 뒤 발사 상태로 간다.
objA_upd_1C:
        call boss_body_damage           ; B325  피격색, HP 감소, 격파 기록
        ld   a,(g_boss_dead)            ; B328
        and  a                          ; B32B  여기서 지운 캐리를 B350h의 SBC까지 쓴다
        ret  nz                         ; B32C  격파되었으면 끝
        call boss_hp_carry_publish      ; B32D  재도전용으로 남은 HP를 기록
        ld   b,(ix+001h)                ; B330
        djnz L_B39E                     ; B333  상태 1이 아니면 B39Eh로
        dec  (ix+016h)                  ; B335  남은 이동 틱
        jr   z,L_B384                   ; B338  다 되면 발사 상태로
        ld   a,(ix+017h)                ; B33A
        bit  0,a                        ; B33D  반주기 번호의 짝홀 (플래그를 B345h까지 유지)
        ld   a,(ix+011h)                ; B33F  +11h: 표 색인 0~13
        ld   e,a                        ; B342
        ld   d,000h                     ; B343
        jr   nz,L_B34D                  ; B345  홀수면 표를 뒤에서부터
        ld   hl,tbl_boss3_wave_dy       ; B347  짝수: 앞에서부터 읽어 내려간다
        add  hl,de                      ; B34A
        jr   L_B352                     ; B34B
L_B34D:
        ld   hl,tbl_boss3_wave_dy_last  ; B34D  홀수: 마지막 항목에서 거꾸로 읽어 올라간다
        sbc  hl,de                      ; B350
L_B352:
        ld   a,(hl)                     ; B352
        add  a,030h                     ; B353  기준 Y = 30h
        ld   (ix+003h),a                ; B355  Y는 속도가 아니라 표에서 직접 쓴다
        ld   a,(ix+005h)                ; B358
        add  a,02bh                     ; B35B
        cp   056h                       ; B35D  X가 2Bh 미만이거나 D5h 이상인가
        jr   nc,L_B36F                  ; B35F  화면 안쪽이면 표시를 지우러
        ld   a,(ix+018h)                ; B361  +18h: 이 끝에서 이미 방향을 바꿨는가
        and  a                          ; B364
        jr   nz,L_B373                  ; B365
        inc  (ix+018h)                  ; B367  끝에 있는 동안 한 번만 바꾼다
        call neg_vx                     ; B36A  X 방향 반전
        jr   L_B373                     ; B36D

; 안쪽으로 돌아왔으면 끝 표시를 지우고, 물결의 색인을 한 칸 나아가게 한다.
L_B36F:
        ld   (ix+018h),000h             ; B36F
L_B373:
        inc  (ix+011h)                  ; B373  표 색인 +1
        ld   a,(ix+011h)                ; B376
        cp   00eh                       ; B379  14틱 = 반주기
        ret  c                          ; B37B
        ld   (ix+011h),000h             ; B37C
        inc  (ix+017h)                  ; B380  다음 반주기는 반대 방향
        ret                             ; B383

; 이동 시간이 끝남: 멈추고 발사 상태(2)로 간다. 이때 +16h는 0이며 발사 카운터로 다시 쓰인다.
L_B384:
        xor  a                          ; B384
        inc  (ix+001h)                  ; B385  상태 2로
        ld   (ix+006h),a                ; B388  좌표 이동 정지
        ld   (ix+010h),032h             ; B38B  그림 32h (발사 자세)
        ret                             ; B38F

; ---- tbl_boss3_wave_dy   B390h-B39Dh  (파일 07390h, 14바이트)
; 보스 3의 물결 이동용 Y 변위 14개(부호 있음, -7~+48). Y = 30h + 값.
; +17h가 짝수면 B390h + n, 홀수면 B39Dh - n을 읽는다 (n = 0~13).
tbl_boss3_wave_dy:
        db 0F9h,0FBh,0FEh,02h,07h,0Dh,14h,1Bh,21h,26h,2Ah,2Dh,2Fh       ; B390  앞의 13개: 위에서 아래로
tbl_boss3_wave_dy_last:
        db 30h                          ; B39D  마지막 항목 = 거꾸로 읽을 때의 시작

; 상태 2: 64틱 동안 멈춰서 16틱마다 타입 29h를 하나씩, 모두 4발 쏜다. 끝나면 상태 1로 돌아간다.
L_B39E:
        djnz L_B3CD                     ; B39E  상태 0이면 등장 처리로
        ld   a,(ix+016h)                ; B3A0  +16h: 발사 카운터 0~3Fh
        and  00fh                       ; B3A3  16틱마다 Z (B3AFh까지 유지)
        ld   d,(ix+005h)                ; B3A5  보스의 X

; ---- L_B3A8   B3A8h  (파일 073A8h)
; 상태 2의 이어지는 부분. 따로 불리는 입구가 아니라 바로 위에서 이어진다. 입력: Z = 이번 틱에 쏨, D = X.
L_B3A8:
        ld   e,(ix+003h)                ; B3A8  보스의 Y
        ld   c,029h                     ; B3AB  부메랑처럼 보이는 탄 (타입 29h)
        push ix                         ; B3AD
        call z,object_a_alloc           ; B3AF  16틱마다 한 번만
        pop  ix                         ; B3B2
        inc  (ix+016h)                  ; B3B4
        ld   a,(ix+016h)                ; B3B7
        cp   040h                       ; B3BA  64틱이 지났는가
        ret  c                          ; B3BC
        dec  (ix+001h)                  ; B3BD  상태 1로
        ld   (ix+006h),001h             ; B3C0  이동 다시 시작
        ld   (ix+010h),031h             ; B3C4  그림 31h (평소 모습)
        ld   (ix+016h),034h             ; B3C8  이동 시간 52틱
        ret                             ; B3CC

; 상태 0: 등장 점멸이 끝나면 판정과 이동을 켠다. 상태 번호는 boss_appear_blink가 1로 올린다.
L_B3CD:
        call boss_appear_blink          ; B3CD
        ret  z                          ; B3D0  Z = 아직 등장 중
        ld   (ix+074h),000h             ; B3D1  +74h = 0: 플레이어와 탄 모두 판정
        ld   (ix+006h),001h             ; B3D5  이동 시작
        ret                             ; B3D9

; ---- objA_init_29   B3DAh  (파일 073DAh)
; 객체 A 타입 29h 초기화: 스테이지 3 보스 邪鬼가 던지는 부메랑 (붉은 소용돌이 모양).
; 입력: IX = 새 객체. 플레이어 쪽으로 출발하도록 속도와 가속도의 좌우를 정한다.
; 호출: 뱅크 1 tbl_obj_a_init.
objA_init_29:
        ld   a,(g_snd_ch0_id)           ; B3DA  채널 0에 재생 중인 소리가 있을 때만 효과음을 낸다
        or   a                          ; B3DD
        jr   z,L_B3E5                   ; B3DE
        ld   a,02ah                     ; B3E0  2Ah = 부메랑을 던지는 효과음
        call sound_request_filtered     ; B3E2
L_B3E5:
        ld   hl,objA29_box              ; B3E5  판정 상자 {dy, dx, 높이, 폭}
        call obj_set_hitbox             ; B3E8  상자를 +70h에 복사하고 +74h = 0 (탄·플레이어 모두 판정)
        ld   hl,objA29_param            ; B3EB  왼쪽으로 던지는 값으로 된 초기값
        call obj_load_motion_template   ; B3EE  11바이트를 +07h~+11h에 복사
        ld   a,(g_player_x)             ; B3F1
        ld   c,(ix+005h)                ; B3F4  +5 = 부메랑의 X
        cp   c                          ; B3F7  carry = 플레이어가 왼쪽에 있음
        ld   (ix+016h),000h             ; B3F8  +16h = 0: 왼쪽으로 던짐 (ld는 플래그를 바꾸지 않음)
        ret  c                          ; B3FC  왼쪽이면 초기값 그대로 쓴다
        ld   (ix+016h),001h             ; B3FD  +16h = 1: 오른쪽으로 던짐
        call neg_vx                     ; B401  X 속도를 반대로
        jp   neg_ax                     ; B404  X 가속도도 반대로 하고 돌아감

; ---- objA29_param   B407h-B411h  (파일 07407h, 11바이트)
; 타입 29h의 초기값 11바이트. obj_load_motion_template이 +07h~+11h에 복사한다.
; vy = 0100h(1.0), vx = FC00h(-4.0), 가속 켬(1), ay = 0, ax = 0050h(+0.3125), 모양 41h, 타이머 17h.
objA29_param:
        db 00h,01h,00h,0FCh,01h,00h,00h,50h,00h,41h,17h     ; B407

; ---- objA29_box   B412h-B415h  (파일 07412h, 4바이트)
; 타입 29h의 판정 상자 {dy = -0Fh, dx = -8, 높이 10h, 폭 10h}.
objA29_box:
        db 0F1h,0F8h,10h,10h            ; B412

; ---- objA_upd_29   B416h  (파일 07416h)
; 객체 A 타입 29h 갱신: 邪鬼의 부메랑. 타이머가 끝날 때마다 가로 가속도를 뒤집어 좌우로 오가게 한다.
; 입력: IX = 객체. 호출: 뱅크 1 tbl_obj_a_update.
; 다음 반전까지의 시간은 플레이어가 어느 쪽에 있는지에 따라 15h 또는 19h틱이다.
; 첫 호출에서 객체가 지워져도 돌아와 나머지 코드를 계속 실행한다 (지운 칸의 값만 바뀜).
objA_upd_29:
        call objA_shootable_no_score    ; B416  맞았으면 HP를 줄이고, 0이 되면 지운다 (점수 없음)
        dec  (ix+011h)                  ; B419  +11h = 다음 반전까지의 틱
        ret  nz                         ; B41C
        ld   a,(ix+016h)                ; B41D  +16h = 처음 던진 방향 (0 왼쪽, 1 오른쪽)
        and  a                          ; B420  이 플래그를 B427h에서 쓴다
        ld   a,(g_player_x)             ; B421
        ld   c,(ix+005h)                ; B424
        jr   z,L_B435                   ; B427  왼쪽으로 던진 것
        cp   c                          ; B429  carry = 플레이어가 부메랑의 왼쪽
        ld   a,015h                     ; B42A  오른쪽으로 던졌고 플레이어가 왼쪽: 15h틱
        jr   c,L_B430                   ; B42C
        ld   a,019h                     ; B42E  플레이어가 오른쪽이거나 같은 X: 19h틱
L_B430:
        ld   (ix+011h),a                ; B430  다음 반전까지의 시간
        jr   L_B43F                     ; B433
L_B435:
        cp   c                          ; B435  carry = 플레이어가 부메랑의 왼쪽
        ld   a,019h                     ; B436  왼쪽으로 던졌고 플레이어가 왼쪽: 19h틱
        jr   c,L_B43C                   ; B438
        ld   a,015h                     ; B43A  플레이어가 오른쪽이거나 같은 X: 15h틱
L_B43C:
        ld   (ix+011h),a                ; B43C  다음 반전까지의 시간
L_B43F:
        call obj_apply_accel            ; B43F  뒤집기 전의 가속도를 한 번 더 더한다
        jp   neg_ax                     ; B442  가로 가속도의 방향을 뒤집음

; ---- boss2_control   B445h  (파일 07445h)
; 스테이지 2 보스 凶鬼전의 진행 관리. boss_update가 g_D400 = 2일 때 매 틱 부른다.
; g_boss_step: 0 = 보스 생성, 1 = 격파를 기다림, 2 이상 = 폭발 뒤 대기(boss_end_wait).
boss2_control:
        ld   a,(g_boss_step)            ; B445
        dec  a                          ; B448
        jr   z,L_B461                   ; B449  단계 1: 격파 확인
        jp   p,boss_end_wait            ; B44B  단계 2 이상: 폭발이 끝나기를 기다림
        ld   c,035h                     ; B44E  35h = 凶鬼의 접촉 판정용 보조 객체. 본체보다 먼저 만들어 앞 칸을 차지하게 한다
        ld   de,08030h                  ; B450  만들 자리: X 80h, Y 30h
        call object_a_alloc             ; B453
        ld   c,01dh                     ; B456  1Dh = 凶鬼 본체
        ld   de,08030h                  ; B458  보조 객체와 같은 자리
        call object_a_alloc             ; B45B
        jp   L_B098                     ; B45E  g_boss_step을 1 올리고 끝

; 단계 1: 보스가 죽었으면 보상을 주고 폭발을 만든 뒤 다음 단계로 간다.
L_B461:
        ld   a,(g_boss_dead)            ; B461
        and  a                          ; B464  아직 살아 있으면 끝
        ret  z                          ; B465
        call boss_drop_item             ; B466  이 스테이지의 영목을 이미 갖고 있지 않으면 떨어뜨린다
        ld   hl,g_boss_defeated_bits    ; B469
        set  1,(hl)                     ; B46C  bit1 = 보스 2 격파
        ld   hl,00064h                  ; B46E  점수 64h(100)
        call add_score                  ; B471
        ld   a,04fh                     ; B474  4Fh = 보스 격파음
        call sound_request_filtered     ; B476
        ld   hl,tbl_boss2_explosions    ; B479  폭발 위치 표
        ld   b,006h                     ; B47C  폭발 6개
        call boss_explode_at            ; B47E  객체 A를 모두 지우고, 죽은 자리 둘레에 폭발을 만든다
        jp   L_B098                     ; B481  g_boss_step을 1 올리고 끝

; ---- tbl_boss2_explosions   B484h-B48Fh  (파일 07484h, 12바이트)
; 凶鬼 격파 폭발 6개의 위치. {dy, dx}, 죽은 자리(g_boss_dead_yx)에 더한다. boss_explode_at이 읽는다.
tbl_boss2_explosions:
        db 00h,0FAh                     ; B484  dy 0, dx -6
        db 0FEh,06h                     ; B486  dy -2, dx +6
        db 0F6h,0FFh                    ; B488  dy -0Ah, dx -1
        db 0F0h,0F5h                    ; B48A  dy -10h, dx -0Bh
        db 0F1h,0Ah                     ; B48C  dy -0Fh, dx +0Ah
        db 0EDh,02h                     ; B48E  dy -13h, dx +2

; ---- objA_init_1D   B490h  (파일 07490h)
; 객체 A 타입 1Dh 초기화: 스테이지 2 보스 凶鬼 본체 (주황색의 땅딸막한 괴물).
; 입력: IX = 새 객체. 플레이어 쪽으로 수평 이동하도록 속도를 정한다. 호출: 뱅크 1 tbl_obj_a_init.
objA_init_1D:
        ld   hl,objA1D_box              ; B490
        call obj_set_hitbox_kind3       ; B493  +74h = 3: 나타나는 동안에는 충돌 판정이 없다
        call boss_hp_carry_apply        ; B496  재도전이면 전에 깎은 HP를 반영한다
        ld   (ix+011h),040h             ; B499  +11h = 등장 연출 40h틱
        ld   (ix+010h),034h             ; B49D  +10h = 모양 34h
        ld   (ix+068h),001h             ; B4A1  +68h bit0: 매 틱 좌표를 앞 칸(보조 객체 35h)에 복사
        ld   a,(g_player_x)             ; B4A5
        sub  (ix+005h)                  ; B4A8  carry = 플레이어가 왼쪽
        ld   de,00300h                  ; B4AB  오른쪽으로 3.0
        jr   nc,L_B4B3                  ; B4AE
        ld   de,0fd00h                  ; B4B0  왼쪽으로 -3.0
L_B4B3:
        call set_vx                     ; B4B3  +9 = X 속도 (등장이 끝난 뒤에 쓰임)
        ld   de,00000h                  ; B4B6  세로로는 움직이지 않음
        call set_vy                     ; B4B9
        jp   boss_spawn_intro_pair      ; B4BC  등장 연출용 객체 2개를 만들고 돌아감

; ---- objA1D_box   B4BFh-B4C2h  (파일 074BFh, 4바이트)
; 凶鬼 본체의 판정 상자 {dy = -14h, dx = -9, 높이 0Bh, 폭 12h}.
objA1D_box:
        db 0ECh,0F7h,0Bh,12h            ; B4BF

; ---- objA_upd_1D   B4C3h  (파일 074C3h)
; 객체 A 타입 1Dh 갱신: 스테이지 2 보스 凶鬼. 입력: IX = 객체. 호출: 뱅크 1 tbl_obj_a_update.
; +1(상태): 0 = 점멸하며 등장, 1 = 좌우 왕복하며 공격, 2 = 폭탄을 던지고 잠깐 멈춤.
objA_upd_1D:
        call boss_body_damage           ; B4C3  탄에 맞았으면 HP를 줄이고 죽음을 판정한다
        ld   a,(g_boss_dead)            ; B4C6
        and  a                          ; B4C9
        ret  nz                         ; B4CA  죽었으면 뒷일은 boss2_control이 맡는다
        call boss_hp_carry_publish      ; B4CB  현재 HP를 g_boss_hp_now에 기록
        ld   a,(ix+001h)                ; B4CE  +1 = 상태
        dec  a                          ; B4D1
        jr   z,L_B4EF                   ; B4D2  상태 1
        jp   p,L_B515                   ; B4D4  상태 2
        call boss_appear_blink          ; B4D7  상태 0: 점멸. 끝나면 상태를 1로 올린다
        ret  z                          ; B4DA  zero = 아직 등장 중
        ld   (ix+006h),001h             ; B4DB  +6 bit0 = 1: 이동 시작
        ld   (ix+011h),040h             ; B4DF  +11h = 첫 방향 전환까지 40h틱
        xor  a                          ; B4E3
        ld   (ix+016h),a                ; B4E4  +16h = 공격 단계 0
        ld   (ix+017h),020h             ; B4E7  +17h = 첫 공격까지 20h틱
        ld   (ix+074h),a                ; B4EB  +74h = 0: 충돌 판정을 켬
        ret                             ; B4EE

; 상태 1: 좌우로 오가며 공격 단계를 진행한다. 무작위 간격으로 방향을 바꾼다.
L_B4EF:
        ld   bc,03308h                  ; B4EF  모양 33h/34h를 8틱마다 번갈아
        call anim_two_frames            ; B4F2
        call boss2_attack_substate      ; B4F5  낙하탄과 폭탄 공격
        dec  (ix+011h)                  ; B4F8  방향 전환 타이머. 상태 2로 막 넘어간 틱에도 실행되어 8이 7이 된다
        jr   nz,L_B50B                  ; B4FB
        call neg_vx                     ; B4FD  반대 방향으로
        call rnd                        ; B500
        and  00fh                       ; B503  난수 0~0Fh
        add  a,a                        ; B505
        add  a,040h                     ; B506  다음 전환까지 40h~5Eh틱 (짝수)
        ld   (ix+011h),a                ; B508
L_B50B:
        ld   bc,0da26h                  ; B50B  X가 DAh 이상이면 왼쪽으로, 26h 미만이면 오른쪽으로
        ld   de,00300h                  ; B50E  튕긴 뒤의 속력 3.0
        call bounce_x_between           ; B511
        ret                             ; B514

; 상태 2: 폭탄을 던진 뒤의 정지. 시간이 끝나면 상태 1로 돌아간다.
L_B515:
        dec  (ix+011h)                  ; B515  +11h = 정지 시간
        ret  nz                         ; B518
        dec  (ix+001h)                  ; B519  상태 1로
        ld   (ix+006h),001h             ; B51C  다시 이동 시작
        ld   (ix+011h),040h             ; B520  방향 전환까지 40h틱
        ld   (ix+016h),000h             ; B524  공격 단계를 처음(대기)으로
        call rnd                        ; B528
        and  00fh                       ; B52B  난수 0~0Fh
        add  a,a                        ; B52D
        add  a,020h                     ; B52E  다음 공격까지 20h~3Eh틱 (짝수)
        ld   (ix+017h),a                ; B530  +17h = 공격 대기 시간
        ret                             ; B533

; ---- boss2_attack_substate   B534h  (파일 07534h)
; 凶鬼의 공격 단계(+16h)를 진행한다. 입력: IX = 보스. 호출: 상태 1의 L_B4EF.
; 0 = 대기, 1 = 1Fh틱 동안 낙하탄 3발(타입 22h), 2 = 20h틱 뒤 폭탄 1발(타입 23h)을 던지고 멈춤.
boss2_attack_substate:
        ld   a,(ix+016h)                ; B534  +16h = 공격 단계
        dec  a                          ; B537
        jr   z,L_B549                   ; B538  단계 1: 낙하탄
        jp   p,L_B56C                   ; B53A  단계 2: 폭탄
        dec  (ix+017h)                  ; B53D  단계 0: +17h = 남은 대기 시간
        ret  nz                         ; B540
        ld   (ix+017h),01fh             ; B541  낙하탄 단계의 길이 1Fh틱
L_B545:
        inc  (ix+016h)                  ; B545  다음 공격 단계로
        ret                             ; B548

; 공격 단계 1: 남은 시간이 18h, 10h, 08h일 때 한 발씩 떨어뜨린다.
L_B549:
        ld   a,(ix+017h)                ; B549
        and  007h                       ; B54C  8의 배수일 때만 발사
        jr   nz,L_B562                  ; B54E
        ld   c,022h                     ; B550  22h = 낙하탄(단검 모양)
        call alloc_child_at_self        ; B552  보스 자리에 만든다
        jr   z,L_B562                   ; B555  zero = 빈 칸이 없어 만들지 못함
        ld   a,(g_snd_ch0_id)           ; B557  채널 0에 재생 중인 소리가 있을 때만
        or   a                          ; B55A
        jr   z,L_B562                   ; B55B
        ld   a,01ch                     ; B55D  1Ch = 낙하탄 효과음
        call sound_request_filtered     ; B55F
L_B562:
        dec  (ix+017h)                  ; B562  단계의 남은 시간
        ret  nz                         ; B565
        ld   (ix+017h),020h             ; B566  폭탄을 던지기 전 대기 20h틱
        jr   L_B545                     ; B56A  공격 단계 2로

; 공격 단계 2: 대기가 끝나면 상태 2로 옮기고 플레이어 쪽을 보며 폭탄을 던진다.
L_B56C:
        dec  (ix+017h)                  ; B56C  던지기 전 대기
        ret  nz                         ; B56F
        inc  (ix+001h)                  ; B570  +1: 상태 2 (정지)로
        ld   (ix+006h),000h             ; B573  +6 = 0: 이동을 멈춤
        ld   (ix+011h),008h             ; B577  정지 시간 8틱 (돌아가서 바로 1 줄어 7이 됨)
        call boss2_set_facing_shape     ; B57B  플레이어 쪽을 보는 모양으로
        ld   c,023h                     ; B57E  23h = 폭탄
        call alloc_child_at_self        ; B580
        ret  z                          ; B583  만들지 못했으면 소리도 없음
        ld   a,(g_snd_ch0_id)           ; B584
        or   a                          ; B587
        ret  z                          ; B588  채널 0이 비어 있으면 효과음 생략
        ld   a,01dh                     ; B589  1Dh = 보스가 탄을 쏘는 효과음
        jp   sound_request_filtered     ; B58B

; ---- alloc_child_at_self   B58Eh  (파일 0758Eh)
; IX 객체와 같은 자리에 타입 C의 객체 A를 만든다. IX는 보존한다.
; 입력: IX = 부모, C = 타입. 출력: zero = 실패, A = g_alloc_ok. 파괴: A, BC, DE, HL, F
; 호출: boss2_attack_substate 두 곳 (B552h, B580h).
alloc_child_at_self:
        ld   d,(ix+005h)                ; B58E  부모의 X
        ld   e,(ix+003h)                ; B591  부모의 Y
        push ix                         ; B594  object_a_alloc이 IX를 새 객체로 바꾸므로 보존
        call object_a_alloc             ; B596
        pop  ix                         ; B599
        ld   a,(g_alloc_ok)             ; B59B  1 = 성공, 0 = 실패
        and  a                          ; B59E  결과를 zero 플래그로 전함
        ret                             ; B59F

; ---- boss2_set_facing_shape   B5A0h  (파일 075A0h)
; 凶鬼가 플레이어 쪽을 보게 한다. 입력: IX = 보스. 출력: +10h(모양). 파괴: A, B, F
; 플레이어가 왼쪽이면 36h, 오른쪽이거나 같은 X면 35h.
boss2_set_facing_shape:
        call cmp_player_x               ; B5A0  carry = 플레이어가 왼쪽
        ld   b,035h                     ; B5A3  35h = 오른쪽을 보는 모양
        jr   nc,L_B5A8                  ; B5A5
        inc  b                          ; B5A7  36h = 왼쪽을 보는 모양
L_B5A8:
        ld   (ix+010h),b                ; B5A8  +10h = 모양
        ret                             ; B5AB

; ---- objA_init_22   B5ACh  (파일 075ACh)
; 객체 A 타입 22h 초기화: 凶鬼의 낙하탄 (단검 모양). 속도 5.0으로 곧게 떨어진다.
; 입력: IX = 새 객체. 호출: 뱅크 1 tbl_obj_a_init.
objA_init_22:
        ld   hl,objA22_box              ; B5AC
        call obj_set_hitbox             ; B5AF  탄과 플레이어 모두에 판정이 있다
        ld   (ix+010h),03fh             ; B5B2  +10h = 모양 3Fh
        ld   de,00500h                  ; B5B6  아래로 5.0
        call set_vy                     ; B5B9
        ld   de,00000h                  ; B5BC  가로로는 움직이지 않음
        jp   set_vx                     ; B5BF

; ---- objA22_box   B5C2h-B5C5h  (파일 075C2h, 4바이트)
; 타입 22h의 판정 상자 {dy = -0Fh, dx = -8, 높이 10h, 폭 10h}.
objA22_box:
        db 0F1h,0F8h,10h,10h            ; B5C2

; ---- objA_init_23   B5C6h  (파일 075C6h)
; 객체 A 타입 23h 초기화: 凶鬼의 둥근 폭탄. 보스에서 플레이어 쪽으로 10h만큼 옆에서 출발한다.
; 입력: IX = 새 객체. 호출: 뱅크 1 tbl_obj_a_init.
objA_init_23:
        ld   hl,objA23_box              ; B5C6
        call obj_set_hitbox             ; B5C9
        ld   hl,objA23_param            ; B5CC  오른쪽으로 던지는 값으로 된 초기값
        call obj_load_motion_template   ; B5CF  11바이트를 +07h~+11h에 복사
        call cmp_player_x               ; B5D2  carry = 플레이어가 왼쪽
        ld   a,(ix+005h)                ; B5D5  ld는 플래그를 바꾸지 않아 B5DAh까지 carry가 남는다
        ld   b,010h                     ; B5D8  오른쪽으로 10h
        jr   nc,L_B5DE                  ; B5DA
        ld   b,0f0h                     ; B5DC  왼쪽으로 10h
L_B5DE:
        add  a,b                        ; B5DE
        ld   (ix+005h),a                ; B5DF  +5 = 출발 X
        bit  7,b                        ; B5E2  bit7 = 1: 왼쪽으로 던짐
        ret  z                          ; B5E4  오른쪽이면 초기값 그대로
        call neg_vx                     ; B5E5  왼쪽이면 속도와 가속도를 모두 반대로
        jp   neg_ax                     ; B5E8

; ---- objA23_param   B5EBh-B5F5h  (파일 075EBh, 11바이트)
; 타입 23h의 초기값 11바이트 (+07h~+11h).
; vy = 0200h(2.0), vx = 0199h(약 1.6), 가속 켬, ay = 0, ax = FFEDh(약 -0.07), 모양 40h, 타이머 28h.
objA23_param:
        db 00h,02h,99h,01h,01h,00h,00h,0EDh,0FFh,40h,28h    ; B5EB

; ---- objA23_box   B5F6h-B5F9h  (파일 075F6h, 4바이트)
; 타입 23h의 판정 상자 {dy = -0Fh, dx = -8, 높이 10h, 폭 10h}.
objA23_box:
        db 0F1h,0F8h,10h,10h            ; B5F6

; ---- objA_upd_22   B5FAh  (파일 075FAh)
; 객체 A 타입 22h 갱신: 凶鬼의 낙하탄. 피격 처리만 하고, 이동은 객체 A 공통 갱신이 맡는다.
; 호출: 뱅크 1 tbl_obj_a_update.
objA_upd_22:
        jp   objA_shootable_no_score    ; B5FA  맞으면 HP를 줄이고 0이 되면 지운다 (점수 없음)

; ---- objA_upd_23   B5FDh  (파일 075FDh)
; 객체 A 타입 23h 갱신: 凶鬼의 폭탄. 28h틱 날아가고 3Ch틱 멈춘 뒤 8방향으로 터진다.
; 입력: IX = 객체. 탄에 맞거나 플레이어에 닿으면 바로 터진다. 호출: 뱅크 1 tbl_obj_a_update.
; 마지막에는 바로 아래 burst_8way로 이어진다.
objA_upd_23:
        ld   a,(ix+013h)                ; B5FD  +13h = 이번 틱의 피격 표시 (탄 또는 플레이어 접촉)
        and  a                          ; B600
        ld   (ix+013h),000h             ; B601  표시를 지움 (플래그는 그대로)
        jr   nz,burst_8way              ; B605  맞았으면 바로 폭발
        ld   a,(ix+001h)                ; B607
        dec  a                          ; B60A
        jr   z,L_B61D                   ; B60B  상태 1: 멈춘 채 폭발을 기다림
        dec  (ix+011h)                  ; B60D  상태 0: 날아가는 시간
        ret  nz                         ; B610
        inc  (ix+001h)                  ; B611  상태 1로
        ld   (ix+006h),000h             ; B614  +6 = 0: 그 자리에 멈춤
        ld   (ix+011h),03ch             ; B618  폭발까지 3Ch틱
        ret                             ; B61C
L_B61D:
        dec  (ix+011h)                  ; B61D  폭발까지 남은 시간
        ret  nz                         ; B620
        ld   (ix+011h),00ah             ; B621  적 탄 칸이 모자라 터지지 못하면 0Ah틱 뒤에 다시 시도

; ---- burst_8way   B625h  (파일 07625h)
; IX 객체를 지우고 그 자리에서 적 탄을 8방향으로 쏜다.
; 입력: IX = 터질 객체. 적 탄의 빈 칸이 4개 미만이면 아무것도 하지 않는다. 파괴: A, BC, DE, HL, F
; 호출: 뱅크 2 9EA8h, 그리고 objA_upd_23 (B605h에서 분기하거나 위에서 이어짐).
; 빈 칸은 4개만 확인하고 8발을 요청하므로 실제로 나가는 수는 8보다 적을 수 있다.
burst_8way:
        ld   hl,g_enemy_shots           ; B625
        ld   de,00080h                  ; B628  적 탄 한 칸의 크기 80h
        ld   bc,00804h                  ; B62B  B = 칸 8개, C = 필요한 빈 칸 4개
        xor  a                          ; B62E
L_B62F:
        cp   (hl)                       ; B62F  0이면 빈 칸
        jr   nz,L_B635                  ; B630
        dec  c                          ; B632  빈 칸 하나를 셈
        jr   z,L_B639                   ; B633  4개를 찾았으면 발사
L_B635:
        add  hl,de                      ; B635
        djnz L_B62F                     ; B636
        ret                             ; B638  모자라면 객체를 남긴 채 돌아감

; 빈 칸이 충분할 때: 표의 속도 8개로 한 발씩 쏜다.
L_B639:
        ld   a,001h                     ; B639  플레이어가 가까이 있어도 탄이 나가게 한다
        ld   (g_shot_near_ok),a         ; B63B
        call obj_free                   ; B63E  터지는 객체를 지움. +3, +5의 좌표는 남아 있어 아래에서 쓴다
        ld   b,008h                     ; B641  8방향
        ld   hl,tbl_burst_8way          ; B643
L_B646:
        push bc                         ; B646
        ld   a,c                        ; B647  쓰이지 않는 값 (B658h에서 덮어씀)
        ld   e,(hl)                     ; B648  DE = X 속도
        inc  hl                         ; B649
        ld   d,(hl)                     ; B64A
        inc  hl                         ; B64B
        ld   c,(hl)                     ; B64C  BC = Y 속도
        inc  hl                         ; B64D
        ld   b,(hl)                     ; B64E
        push hl                         ; B64F  표의 읽기 위치 보존
        ld   h,b                        ; B650  HL = Y 속도
        ld   l,c                        ; B651
        ld   b,(ix+005h)                ; B652  B = 발사 X
        ld   c,(ix+003h)                ; B655  C = 발사 Y
        ld   a,003h                     ; B658  적 탄 종류 3
        call enemy_fire_params          ; B65A  IX는 보존된다
        pop  hl                         ; B65D
        pop  bc                         ; B65E
        inc  hl                         ; B65F  다음 항목으로
        djnz L_B646                     ; B660
        xor  a                          ; B662
        ld   (g_shot_near_ok),a         ; B663  가까운 거리 발사 허용을 끔
        ld   a,(g_snd_ch0_id)           ; B666
        or   a                          ; B669
        ret  z                          ; B66A  채널 0이 비어 있으면 효과음 생략
        ld   a,01eh                     ; B66B  1Eh = 폭탄이 터지는 효과음
        jp   sound_request_filtered     ; B66D

; ---- tbl_burst_8way   B670h-B68Fh  (파일 07670h, 32바이트)
; 8방향 탄의 속도 8개. {vx, vy} 워드 두 개씩, 8.8 고정소수점. burst_8way가 읽는다.
; 순서: 아래, 위, 오른쪽, 왼쪽(속력 5.0), 오른쪽 아래, 오른쪽 위, 왼쪽 아래, 왼쪽 위(각 축 038Bh = 약 3.5).
tbl_burst_8way:
        dw 0000h                        ; B670  아래: vx = 0
        dw 0500h                        ; B672  vy = +5.0
        dw 0000h                        ; B674  위: vx = 0
        dw 0FB00h                       ; B676  vy = -5.0
        dw 0500h                        ; B678  오른쪽: vx = +5.0
        dw 0000h                        ; B67A  vy = 0
        dw 0FB00h                       ; B67C  왼쪽: vx = -5.0
        dw 0000h                        ; B67E  vy = 0
        dw 038Bh                        ; B680
        dw 038Bh                        ; B682
        dw 038Bh                        ; B684
        dw 0FC75h                       ; B686
        dw 0FC75h                       ; B688
        dw 038Bh                        ; B68A
        dw 0FC75h                       ; B68C
        dw 0FC75h                       ; B68E

; ---- boss4_control   B690h  (파일 07690h)
; 스테이지 4 보스 狂鬼전의 진행 관리. boss_update가 g_D400 = 4일 때 매 틱 부른다.
; g_boss_step: 0 = 보스 생성, 1 = 격파를 기다림, 2 이상 = 폭발 뒤 대기(boss_end_wait).
boss4_control:
        ld   a,(g_boss_step)            ; B690
        dec  a                          ; B693
        jr   z,L_B6AC                   ; B694  단계 1: 격파 확인
        jp   p,boss_end_wait            ; B696  단계 2 이상: 폭발이 끝나기를 기다림
        ld   c,036h                     ; B699  36h = 狂鬼의 접촉 판정용 보조 객체 (본체의 앞 칸)
        ld   de,08046h                  ; B69B  만들 자리: X 80h, Y 46h
        call object_a_alloc             ; B69E
        ld   c,01eh                     ; B6A1  1Eh = 狂鬼 본체
        ld   de,08046h                  ; B6A3
        call object_a_alloc             ; B6A6
        jp   L_B098                     ; B6A9  g_boss_step을 1 올리고 끝

; 단계 1: 보스가 죽었으면 보상을 주고 폭발을 만든 뒤 다음 단계로 간다.
L_B6AC:
        ld   a,(g_boss_dead)            ; B6AC
        and  a                          ; B6AF
        ret  z                          ; B6B0  아직 살아 있으면 끝
        call boss_drop_item             ; B6B1  이 스테이지의 영목을 이미 갖고 있지 않으면 떨어뜨린다
        ld   hl,g_boss_defeated_bits    ; B6B4
        set  3,(hl)                     ; B6B7  bit3 = 보스 4 격파
        ld   hl,00064h                  ; B6B9  점수 64h(100)
        call add_score                  ; B6BC
        ld   a,04fh                     ; B6BF  4Fh = 보스 격파음
        call sound_request_filtered     ; B6C1
        ld   hl,tbl_boss45_explosions   ; B6C4
        ld   b,008h                     ; B6C7  폭발 8개
        call boss_explode_at            ; B6C9  객체 A를 모두 지우고 폭발을 만든다
        ld   a,008h                     ; B6CC  색 8번
        ld   de,04404h                  ; B6CE  D = 빨강 4·파랑 4, E = 초록 4 (회색)
        call palette_set                ; B6D1  피격 점멸로 흰색일 수 있는 색 8만 다시 정한다
        jp   L_B098                     ; B6D4  g_boss_step을 1 올리고 끝

; ---- tbl_boss45_explosions   B6D7h-B6E6h  (파일 076D7h, 16바이트)
; 狂鬼와 武鬼가 함께 쓰는 격파 폭발 8개의 위치. {dy, dx}, 죽은 자리에 더한다. boss_explode_at이 읽는다.
tbl_boss45_explosions:
        db 02h,03h                      ; B6D7  dy +2, dx +3
        db 0FBh,0F8h                    ; B6D9  dy -5, dx -8
        db 0F5h,0FFh                    ; B6DB  dy -0Bh, dx -1
        db 0EFh,09h                     ; B6DD  dy -11h, dx +9
        db 0E9h,0F7h                    ; B6DF  dy -17h, dx -9
        db 0EBh,01h                     ; B6E1  dy -15h, dx +1
        db 0E2h,04h                     ; B6E3  dy -1Eh, dx +4
        db 0DEh,0F9h                    ; B6E5  dy -22h, dx -7

; ---- objA_init_1E   B6E7h  (파일 076E7h)
; 객체 A 타입 1Eh 초기화: 스테이지 4 보스 狂鬼 본체 (큰 낫을 든 황갈색 무사).
; 스프라이트가 아니라 32x48 그림을 배경에 복사해 그린다. 나타날 자리의 배경을 먼저 저장한다.
; 입력: IX = 새 객체. 호출: 뱅크 1 tbl_obj_a_init.
objA_init_1E:
        ld   hl,objA1E_box              ; B6E7
        call obj_set_hitbox_kind3       ; B6EA  +74h = 3: 나타나는 동안에는 충돌 판정이 없다
        call boss_hp_carry_apply        ; B6ED  재도전이면 전에 깎은 HP를 반영한다
        xor  a                          ; B6F0
        ld   (ix+006h),a                ; B6F1  +6 = 0: 속도로 움직이지 않음 (순간이동만 함)
        ld   (ix+010h),037h             ; B6F4  +10h = 모양 37h (이 타입은 스프라이트 수가 0)
        ld   (ix+011h),040h             ; B6F8  +11h = 등장 연출 40h틱
        ld   (ix+016h),a                ; B6FC  +16h = 위치 번호 0
        inc  a                          ; B6FF
        ld   (ix+068h),a                ; B700  +68h bit0: 매 틱 좌표를 앞 칸(보조 객체 36h)에 복사
        ld   (g_boss_appearing),a       ; B703  등장 중 표시. 보조 객체의 접촉 판정이 꺼진다
        call boss4_save_bg              ; B706  나타날 자리의 배경을 저장
        jp   boss_spawn_intro_pair      ; B709  등장 연출용 객체 2개를 만들고 돌아감

; ---- objA1E_box   B70Ch-B70Fh  (파일 0770Ch, 4바이트)
; 狂鬼 본체의 판정 상자 {dy = -2Dh, dx = -7, 높이 0Ch, 폭 12h}.
objA1E_box:
        db 0D3h,0F9h,0Ch,12h            ; B70C

; ---- objA_upd_1E   B710h  (파일 07710h)
; 객체 A 타입 1Eh 갱신: 스테이지 4 보스 狂鬼. 입력: IX = 객체. 호출: 뱅크 1 tbl_obj_a_update.
; 다른 보스와 달리 죽은 틱에도 돌아가지 않고 상태 처리를 계속한다.
; 상태 0 점멸 등장, 1 대기 뒤 발사, 2 대기 뒤 사라짐, 3 다음 자리로 이동, 4 다시 나타남.
objA_upd_1E:
        call boss4_palette_flash        ; B710  피격 표시(+13h)가 지워지기 전에 색을 정한다
        call boss_body_damage           ; B713  탄에 맞았으면 HP를 줄이고 죽음을 판정한다
        ld   a,(g_boss_dead)            ; B716  이번 틱에 죽었는가
        and  a                          ; B719
        jr   z,L_B71F                   ; B71A  살아 있음
        call boss4_restore_bg           ; B71C  죽었으면 배경을 되돌려 보스 그림을 지운다
L_B71F:
        call boss_hp_carry_publish      ; B71F  현재 HP를 g_boss_hp_now에 기록
        ld   a,(ix+001h)                ; B722  +1 = 상태 (0~4)
        call jump_inline_table          ; B725  뒤따르는 표로 분기. 돌아오지 않음

; ---- b03_jtab_B728   B728h-B731h  (파일 07728h, 10바이트)
; 狂鬼의 상태별 처리 표 (워드 5개, 색인 = +1).
b03_jtab_B728:
        dw boss4_st0_blink_in           ; B728  [0] 점멸하며 등장
        dw boss4_st1_wait_then_fire     ; B72A  [1] 기다렸다가 7방향으로 발사
        dw boss4_st2_wait_then_vanish           ; B72C  [2] 기다렸다가 사라짐
        dw boss4_st3_relocate           ; B72E  [3] 다음 자리로 옮김
        dw boss4_st4_reappear           ; B730  [4] 다시 나타남

; ---- boss4_st0_blink_in   B732h  (파일 07732h)
; 상태 0: 배경과 보스 그림을 번갈아 그려 깜박이며 나타난다. 입력: IX = 보스.
boss4_st0_blink_in:
        dec  (ix+011h)                  ; B732  +11h = 남은 등장 시간
        jr   z,L_B741                   ; B735
        bit  1,(ix+011h)                ; B737  2틱마다 바뀌는 비트
        jp   nz,boss4_restore_bg        ; B73B  배경만 보이게 그린다
        jp   boss4_draw_body            ; B73E  보스 그림을 그린다
L_B741:
        inc  (ix+001h)                  ; B741  상태 1로
        ld   (ix+011h),018h             ; B744  발사까지 18h틱
        xor  a                          ; B748
        ld   (ix+074h),a                ; B749  +74h = 0: 충돌 판정을 켬
        ld   (g_boss_appearing),a       ; B74C  등장 끝. 보조 객체의 접촉 판정도 켜진다
        jp   boss4_draw_body            ; B74F  보스 그림을 남긴다

; ---- boss4_st1_wait_then_fire   B752h  (파일 07752h)
; 상태 1: 18h틱 기다렸다가 7방향 탄을 쏘고 상태 2로 간다.
boss4_st1_wait_then_fire:
        dec  (ix+011h)                  ; B752  +11h = 발사까지 남은 시간
        ret  nz                         ; B755
        inc  (ix+001h)                  ; B756  상태 2로
        ld   (ix+011h),018h             ; B759  사라질 때까지 18h틱
        jp   boss4_fire_spread          ; B75D

; ---- boss4_st2_wait_then_vanish   B760h  (파일 07760h)
; 상태 2: 18h틱 기다렸다가 배경을 되돌려 사라지고 상태 3으로 간다.
boss4_st2_wait_then_vanish:
        dec  (ix+011h)                  ; B760  +11h = 사라질 때까지 남은 시간
        ret  nz                         ; B763
        inc  (ix+001h)                  ; B764  상태 3으로
        ld   (ix+011h),030h             ; B767  숨어 있는 시간 30h틱
        ld   (ix+074h),003h             ; B76B  +74h = 3: 충돌 판정을 끔
        ld   a,001h                     ; B76F
        ld   (g_boss_appearing),a       ; B771  보조 객체의 접촉 판정도 끔
        jr   boss4_restore_bg           ; B774  저장한 배경으로 덮어 지움

; ---- boss4_st3_relocate   B776h  (파일 07776h)
; 상태 3: 숨은 시간이 끝나면 다음 위치 번호의 좌표로 옮기고 그 자리의 배경을 저장한다.
; 위치는 1, 2, … 9 차례로 돌고 다시 1로 간다. 상태 4는 다음 틱에 실행된다.
boss4_st3_relocate:
        dec  (ix+011h)                  ; B776  +11h = 숨어 있는 시간
        ret  nz                         ; B779
        inc  (ix+001h)                  ; B77A  상태 4로
        inc  (ix+016h)                  ; B77D  +16h = 다음 위치 번호
        ld   a,(ix+016h)                ; B780
        cp   009h                       ; B783  carry = 아직 1~8
        jr   c,L_B78B                   ; B785
        ld   (ix+016h),000h             ; B787  9가 되면 0으로. A에는 9가 남아 이번에는 9번 위치를 쓴다
L_B78B:
        add  a,a                        ; B78B  항목 하나가 2바이트
        ld   hl,L_B79B+1                ; B78C  표 기준 = 아래 jp의 피연산자 주소 (항목 0은 읽히지 않음)
        call add_hl_a                   ; B78F
        ld   a,(hl)                     ; B792  첫 바이트 = X
        ld   (ix+005h),a                ; B793
        inc  hl                         ; B796
        ld   a,(hl)                     ; B797  둘째 바이트 = Y
        ld   (ix+003h),a                ; B798
L_B79B:
        jp   boss4_save_bg              ; B79B  새 자리의 배경을 저장

; ---- tbl_boss4_positions   B79Eh-B7AFh  (파일 0779Eh, 18바이트)
; 狂鬼가 나타나는 위치 9개 {X, Y}. boss4_st3_relocate가 B79Ch + 2*n (n = 1~9)으로 읽는다.
; 항목 0은 B79Bh에 있는 jp의 피연산자이며 읽히지 않는다. +16h가 9에서 0으로 돌아가는 틱에도 A는 9라서
; 항목 9(B7AEh)가 쓰인다. 항목 9는 처음 나타나는 자리와 같다.
tbl_boss4_positions:
        db 0C0h,42h                     ; B79E  [1] X C0h, Y 42h
        db 90h,59h                      ; B7A0  [2] X 90h, Y 59h
        db 40h,4Fh                      ; B7A2  [3] X 40h, Y 4Fh
        db 60h,3Ch                      ; B7A4  [4] X 60h, Y 3Ch
        db 0B0h,50h                     ; B7A6  [5] X B0h, Y 50h
        db 70h,38h                      ; B7A8  [6] X 70h, Y 38h
        db 0A0h,45h                     ; B7AA  [7] X A0h, Y 45h
        db 50h,5Dh                      ; B7AC  [8] X 50h, Y 5Dh
        db 80h,46h                      ; B7AE

; ---- boss4_st4_reappear   B7B0h  (파일 077B0h)
; 상태 4: 새 자리에 보스 그림을 그리고 판정을 켠 뒤 상태 1로 간다.
boss4_st4_reappear:
        ld   (ix+001h),001h             ; B7B0  상태 1(발사 대기)로
        ld   (ix+011h),018h             ; B7B4  발사까지 18h틱
        xor  a                          ; B7B8
        ld   (ix+074h),a                ; B7B9  +74h = 0: 충돌 판정을 켬
        ld   (g_boss_appearing),a       ; B7BC  보조 객체의 접촉 판정도 켬
        jr   boss4_draw_body            ; B7BF  보스 그림을 그린다

; ---- boss4_save_bg   B7C1h  (파일 077C1h)
; 보스가 설 자리의 배경 32x48을 화면에서 페이지 1의 (E0h, 40h)로 저장한다. 입력: IX = 보스.
; 호출: objA_init_1E, boss4_st3_relocate. boss4_restore_bg가 같은 자리로 되돌린다.
boss4_save_bg:
        ld   a,(ix+005h)                ; B7C1
        sub  010h                       ; B7C4  그림 왼쪽 = 보스 X - 10h
        ld   h,a                        ; B7C6  H = 원본 X
        ld   a,(g_vscroll_px)           ; B7C7  세로 스크롤을 더해 VRAM의 Y로 바꾼다
        add  a,(ix+003h)                ; B7CA
        sub  02fh                       ; B7CD  그림 위쪽 = 보스 Y - 2Fh
        ld   l,a                        ; B7CF  L = 원본 Y
        ld   de,0e040h                  ; B7D0  대상: X E0h, Y 40h
        ld   bc,02030h                  ; B7D3  폭 20h, 높이 30h
        ld   a,004h                     ; B7D6  4 = 페이지 0에서 페이지 1로
        jp   vdp_copy_rect_wrap_sy      ; B7D8  원본이 256행 경계를 넘으면 둘로 나눠 복사

; ---- boss4_restore_bg   B7DBh  (파일 077DBh)
; 저장해 둔 배경 32x48을 화면에 되돌려 보스를 지운다. 입력: IX = 보스.
; 호출: objA_upd_1E(격파), boss4_st0_blink_in, boss4_st2_wait_then_vanish.
boss4_restore_bg:
        ld   a,(ix+005h)                ; B7DB
        sub  010h                       ; B7DE  그림 왼쪽 = 보스 X - 10h
        ld   d,a                        ; B7E0  D = 대상 X
        ld   a,(g_vscroll_px)           ; B7E1  세로 스크롤을 더해 VRAM의 Y로 바꾼다
        add  a,(ix+003h)                ; B7E4
        sub  02fh                       ; B7E7  그림 위쪽 = 보스 Y - 2Fh
        ld   e,a                        ; B7E9  E = 대상 Y
        ld   hl,0e040h                  ; B7EA  원본: 저장 자리 (E0h, 40h)
        ld   bc,02030h                  ; B7ED  폭 20h, 높이 30h
        ld   a,001h                     ; B7F0  1 = 페이지 1에서 페이지 0으로
        jp   vdp_copy_rect_wrap_dy      ; B7F2  대상이 256행 경계를 넘으면 둘로 나눠 복사

; ---- boss4_draw_body   B7F5h  (파일 077F5h)
; 보스 그림 32x48을 색 0을 투명하게 하여 화면에 그린다. 입력: IX = 보스.
; 호출: boss4_st0_blink_in, boss4_st4_reappear.
boss4_draw_body:
        ld   a,(ix+005h)                ; B7F5
        sub  010h                       ; B7F8  그림 왼쪽 = 보스 X - 10h
        ld   d,a                        ; B7FA  D = 대상 X
        ld   a,(g_vscroll_px)           ; B7FB  세로 스크롤을 더해 VRAM의 Y로 바꾼다
        add  a,(ix+003h)                ; B7FE
        sub  02fh                       ; B801  그림 위쪽 = 보스 Y - 2Fh
        ld   e,a                        ; B803  E = 대상 Y
        ld   hl,0e0b0h                  ; B804  원본: 그림 시트의 (E0h, B0h)
        ld   bc,02030h                  ; B807  폭 20h, 높이 30h
        ld   a,048h                     ; B80A  페이지 1에서 페이지 0으로, 논리 연산 8(TIMP: 색 0은 건너뜀)
        jp   vdp_copy_logical_wrap_dy   ; B80C  대상이 256행 경계를 넘으면 둘로 나눠 복사

; ---- boss4_fire_spread   B80Fh  (파일 0780Fh)
; 보스 자리에서 타입 25h 탄 7발을 반원 모양으로 쏜다. 입력: IX = 보스. 호출: boss4_st1_wait_then_fire.
boss4_fire_spread:
        ld   bc,00725h                  ; B80F  B = 7발, C = 타입 25h
        ld   d,(ix+005h)                ; B812  D = 발사 X
        ld   e,(ix+003h)                ; B815  E = 발사 Y
L_B818:
        ld   a,b                        ; B818
        ld   (g_boss_shot_no),a         ; B819  탄 번호 7~1. objA_init_25가 속도를 고를 때 읽는다
        push bc                         ; B81C
        push de                         ; B81D
        push ix                         ; B81E  object_a_alloc이 IX를 바꾸므로 보존
        call object_a_alloc             ; B820
        pop  ix                         ; B823
        pop  de                         ; B825
        pop  bc                         ; B826
        djnz L_B818                     ; B827
        ld   a,(g_snd_ch0_id)           ; B829
        or   a                          ; B82C
        ret  z                          ; B82D  채널 0이 비어 있으면 효과음 생략
        ld   a,01dh                     ; B82E  1Dh = 보스가 탄을 쏘는 효과음
        jp   sound_request_filtered     ; B830

; ---- boss4_palette_flash   B833h  (파일 07833h)
; 狂鬼가 탄에 맞은 틱에는 색 6~9를 흰색으로, 아니면 원래 색으로 매 틱 다시 정한다.
; 입력: IX = 보스. 호출: objA_upd_1E. 보스 그림은 그림 시트 (E0h, B0h)의 32x48 블록이라 팔레트로 점멸시킨다.
; 격파된 틱에 흰색으로 바뀐 색 6, 7, 9는 이 보스전 코드가 되돌리지 않는다.
boss4_palette_flash:
        ld   a,(ix+013h)                ; B833  +13h = 이번 틱의 피격 표시
        and  00bh                       ; B836  탄에 맞은 비트만 본다 (bit2 = 플레이어 접촉은 제외)
        ld   hl,palette_boss4_normal    ; B838  맞지 않았을 때의 색
        jr   z,L_B840                   ; B83B
        ld   hl,palette_boss4_hit       ; B83D  맞았을 때의 색
L_B840:
        jp   palette_load_list          ; B840

; ---- palette_boss4_normal   B843h-B84Fh  (파일 07843h, 13바이트)
; 狂鬼의 평소 색 4개. {색 번호, 빨강·파랑, 초록}, FFh로 끝. palette_load_list가 읽는다.
palette_boss4_normal:
        db 06h,63h,05h                  ; B843  색 6: R6 G5 B3
        db 07h,31h,02h                  ; B846  색 7: R3 G2 B1
        db 08h,42h,02h                  ; B849  색 8: R4 G2 B2
        db 09h,42h,03h                  ; B84C  색 9: R4 G3 B2
        db 0FFh                         ; B84F  목록 끝

; ---- palette_boss4_hit   B850h-B85Ch  (파일 07850h, 13바이트)
; 狂鬼가 맞았을 때의 색. 색 6~9를 모두 흰색(R7 G7 B7)으로. 형식은 위와 같다.
palette_boss4_hit:
        db 06h,77h,07h                  ; B850  색 6: 흰색
        db 07h,77h,07h                  ; B853  색 7: 흰색
        db 08h,77h,07h                  ; B856  색 8: 흰색
        db 09h,77h,07h                  ; B859  색 9: 흰색
        db 0FFh                         ; B85C  목록 끝

; ---- objA_init_25   B85Dh  (파일 0785Dh)
; 객체 A 타입 25h 초기화: 狂鬼의 부채꼴 탄 (푸른 가시 모양).
; 입력: IX = 새 객체, g_boss_shot_no = 1~7. 호출: 뱅크 1 tbl_obj_a_init.
; 표는 아래쪽 반원의 속도이며, 플레이어가 보스보다 위에 있으면 위아래를 뒤집는다.
objA_init_25:
        ld   hl,objA25_box              ; B85D
        call obj_set_hitbox             ; B860  탄과 플레이어 모두에 판정이 있다
        ld   (ix+010h),042h             ; B863  +10h = 모양 42h
        ld   hl,L_B87F+2                ; B867  표 기준 = 표 바로 앞 4바이트 (항목 0은 코드라 쓰이지 않음)
        ld   a,(g_boss_shot_no)         ; B86A  탄 번호 1~7
        add  a,a                        ; B86D  항목 하나가 4바이트
        add  a,a                        ; B86E
        call add_hl_a                   ; B86F
        ld   e,(hl)                     ; B872  앞 워드 = X 속도
        inc  hl                         ; B873
        ld   d,(hl)                     ; B874
        call set_vx                     ; B875
        inc  hl                         ; B878
        ld   e,(hl)                     ; B879  뒤 워드 = Y 속도
        inc  hl                         ; B87A
        ld   d,(hl)                     ; B87B
        call cmp_player_y               ; B87C  carry = 플레이어가 탄보다 위
L_B87F:
        call c,neg_de                   ; B87F  위에 있으면 위로 쏜다
        jp   set_vy                     ; B882

; ---- tbl_objA25_velocity   B885h-B8A0h  (파일 07885h, 28바이트)
; 타입 25h의 속도 7개 {vx, vy}, 8.8 고정소수점, 속력 5.0. B881h + 4*g_boss_shot_no(1~7)로 읽는다.
; 1 = 오른쪽부터 4 = 아래를 거쳐 7 = 왼쪽까지 30도 간격이다.
tbl_objA25_velocity:
        dw 0500h                        ; B885  [1] vx = +5.0
        dw 0000h                        ; B887  vy = 0
        dw 0453h                        ; B889  [2] vx = 약 +4.3
        dw 0280h                        ; B88B  vy = +2.5
        dw 0280h                        ; B88D  [3] vx = +2.5
        dw 0453h                        ; B88F  vy = 약 +4.3
        dw 0000h                        ; B891  [4] vx = 0
        dw 0500h                        ; B893  vy = +5.0
        dw 0FD80h                       ; B895
        dw 0453h                        ; B897
        dw 0FBADh                       ; B899
        dw 0280h                        ; B89B
        dw 0FB00h                       ; B89D
        dw 0000h                        ; B89F

; ---- objA25_box   B8A1h-B8A4h  (파일 078A1h, 4바이트)
; 타입 25h의 판정 상자 {dy = -0Fh, dx = -8, 높이 10h, 폭 10h}.
objA25_box:
        db 0F1h,0F8h,10h,10h            ; B8A1

; ---- objA_upd_25   B8A5h  (파일 078A5h)
; 객체 A 타입 25h 갱신: 狂鬼의 부채꼴 탄. 피격 처리만 하고, 이동은 객체 A 공통 갱신이 맡는다.
; 호출: 뱅크 1 tbl_obj_a_update.
objA_upd_25:
        jp   objA_shootable_no_score    ; B8A5  맞으면 HP를 줄이고 0이 되면 지운다 (점수 없음)

; ---- boss5_control   B8A8h  (파일 078A8h)
; 스테이지 5 보스 武鬼전의 진행 관리. boss_update가 g_D400 = 5일 때 매 틱 부른다.
; g_boss_step: 0 = 보스 생성, 1 = 격파를 기다림, 2 이상 = 폭발 뒤 대기(boss_end_wait).
boss5_control:
        ld   a,(g_boss_step)            ; B8A8
        dec  a                          ; B8AB
        jr   z,L_B8C4                   ; B8AC  단계 1: 격파 확인
        jp   p,boss_end_wait            ; B8AE  단계 2 이상: 폭발이 끝나기를 기다림
        ld   c,037h                     ; B8B1  37h = 武鬼의 접촉 판정용 보조 객체 (본체의 앞 칸)
        ld   de,08046h                  ; B8B3  만들 자리: X 80h, Y 46h
        call object_a_alloc             ; B8B6
        ld   c,01fh                     ; B8B9  1Fh = 武鬼 본체
        ld   de,08046h                  ; B8BB
        call object_a_alloc             ; B8BE
        jp   L_B098                     ; B8C1  g_boss_step을 1 올리고 끝

; 단계 1: 보스가 죽었으면 보상을 주고 폭발을 만든 뒤 다음 단계로 간다.
L_B8C4:
        ld   a,(g_boss_dead)            ; B8C4
        and  a                          ; B8C7
        ret  z                          ; B8C8  아직 살아 있으면 끝
        call boss_drop_item             ; B8C9  이 스테이지의 영목을 이미 갖고 있지 않으면 떨어뜨린다
        ld   hl,g_boss_defeated_bits    ; B8CC
        set  4,(hl)                     ; B8CF  bit4 = 보스 5 격파
        ld   hl,00064h                  ; B8D1  점수 64h(100)
        call add_score                  ; B8D4
        ld   a,04fh                     ; B8D7  4Fh = 보스 격파음
        call sound_request_filtered     ; B8D9
        ld   b,008h                     ; B8DC  폭발 8개
        ld   hl,tbl_boss45_explosions   ; B8DE  狂鬼와 같은 위치 표를 쓴다
        call boss_explode_at            ; B8E1
        jp   L_B098                     ; B8E4  g_boss_step을 1 올리고 끝

; ---- objA_init_1F   B8E7h  (파일 078E7h)
; 객체 A 타입 1Fh 초기화: 스테이지 5 보스 武鬼 본체 (금빛 뿔 괴물).
; 입력: IX = 새 객체. 호출: 뱅크 1 tbl_obj_a_init.
objA_init_1F:
        ld   hl,objA1F_box              ; B8E7
        call obj_set_hitbox_kind3       ; B8EA  +74h = 3: 나타나는 동안에는 충돌 판정이 없다
        call boss_hp_carry_apply        ; B8ED  재도전이면 전에 깎은 HP를 반영한다
        ld   (ix+010h),038h             ; B8F0  +10h = 모양 38h
        ld   (ix+011h),040h             ; B8F4  +11h = 등장 연출 40h틱
        ld   (ix+018h),005h             ; B8F8  +18h = 정해진 이동을 할 때까지 5번
        ld   (ix+068h),001h             ; B8FC  +68h bit0: 매 틱 좌표를 앞 칸(보조 객체 37h)에 복사
        jp   boss_spawn_intro_pair      ; B900  등장 연출용 객체 2개를 만들고 돌아감

; ---- objA1F_box   B903h-B906h  (파일 07903h, 4바이트)
; 武鬼 본체의 판정 상자 {dy = -2Ch, dx = -9, 높이 0Fh, 폭 12h}.
objA1F_box:
        db 0D4h,0F7h,0Fh,12h            ; B903

; ---- objA_upd_1F   B907h  (파일 07907h)
; 객체 A 타입 1Fh 갱신: 스테이지 5 보스 武鬼. 다섯 자리 사이를 도약하며 다섯 갈래 탄을 쏜다.
; 입력: IX = 객체. 호출: 뱅크 1 tbl_obj_a_update.
; +1(상태): 0 = 등장, 1~5 = 그 번호의 자리에서 대기, 6 = 이동 중. +16h = 도착할 자리.
; +17h = 발사까지 남은 도착 횟수, +18h = 정해진 이동까지 남은 횟수.
; 자리(속도로 계산): 1 = (80h, 46h), 2 = (38h, 5Eh), 3 = (80h, 5Eh), 4 = (C8h, 5Eh), 5 = (80h, 76h).
objA_upd_1F:
        call boss_body_damage           ; B907  탄에 맞았으면 HP를 줄이고 죽음을 판정한다
        ld   a,(g_boss_dead)            ; B90A
        and  a                          ; B90D
        ret  nz                         ; B90E  죽었으면 뒷일은 boss5_control이 맡는다
        call boss_hp_carry_publish      ; B90F  현재 HP를 g_boss_hp_now에 기록
        ld   bc,03810h                  ; B912  모양 38h/39h를 10h틱마다 번갈아
        call anim_two_frames            ; B915
        ld   a,(ix+001h)                ; B918  +1 = 상태 (0~6)
        call jump_inline_table          ; B91B  뒤따르는 표로 분기. 돌아오지 않음

; ---- b03_jtab_B91E   B91Eh-B92Bh  (파일 0791Eh, 14바이트)
; 武鬼의 상태별 처리 표 (워드 7개, 색인 = +1).
b03_jtab_B91E:
        dw boss5_st0_appear             ; B91E  [0] 점멸하며 등장
        dw boss5_st1_pos1_choose_move           ; B920  [1] 자리 1 (위 가운데)
        dw boss5_st2_pos2_choose_move           ; B922  [2] 자리 2 (왼쪽)
        dw boss5_st3_pos3_choose_move           ; B924  [3] 자리 3 (가운데)
        dw boss5_st4_pos4_choose_move           ; B926  [4] 자리 4 (오른쪽)
        dw boss5_st5_pos5_choose_move           ; B928  [5] 자리 5 (아래 가운데)
        dw boss5_st6_moving             ; B92A  [6] 이동 중

; ---- boss5_st0_appear   B92Ch  (파일 0792Ch)
; 상태 0: 점멸하며 나타난다. 끝나면 boss_appear_blink가 상태를 1로 올린다.
boss5_st0_appear:
        call boss_appear_blink          ; B92C
        ret  z                          ; B92F  zero = 아직 등장 중
        xor  a                          ; B930
        ld   (ix+074h),a                ; B931  +74h = 0: 충돌 판정을 켬
        inc  a                          ; B934
        ld   (ix+006h),a                ; B935  +6 = 1: 이동 허용 (속도는 아직 정하지 않음)
        ld   (ix+011h),a                ; B938  다음 틱에 바로 첫 이동을 고른다
        ld   (ix+017h),a                ; B93B  +17h = 1: 첫 도착 때 바로 발사
        ret                             ; B93E

; ---- boss5_st1_pos1_choose_move   B93Fh  (파일 0793Fh)
; 자리 1(위 가운데)에서 다음 이동을 고른다. 이동 번호는 tbl_boss5_moves의 1~16.
; +18h = 0이면 이동 1. 가로로 10h 이상, 세로로 50h 이상 떨어졌으면 이동 1(아래로), 아니면 플레이어 쪽 2나 3.
boss5_st1_pos1_choose_move:
        dec  (ix+011h)                  ; B93F  +11h = 이 자리에서 기다리는 시간
        ret  nz                         ; B942
        ld   a,(ix+018h)                ; B943  +18h = 0이면 정해진 이동을 할 차례
        and  a                          ; B946
        ld   a,001h                     ; B947  이동 1: 아래의 자리 3으로
        ld   (ix+011h),004h             ; B949  세로 이동은 4틱
        jp   z,L_BA14                   ; B94D  정해진 이동 (ld는 플래그를 바꾸지 않음)
        call abs_dx_player              ; B950  플레이어와의 가로 거리
        cp   010h                       ; B953
        jr   c,L_B965                   ; B955  10h 미만: 옆으로 비킨다
        call abs_dy_player              ; B957  플레이어와의 세로 거리
        cp   050h                       ; B95A
        ld   a,001h                     ; B95C  이동 1: 자리 3으로
        ld   (ix+011h),004h             ; B95E  세로 이동 4틱
        jp   nc,L_BA14                  ; B962  세로로 50h 이상 떨어져 있으면 이동 1
L_B965:
        call cmp_player_x               ; B965  carry = 플레이어가 왼쪽
        ld   a,002h                     ; B968  이동 2: 왼쪽 자리 2로
        jr   c,L_B96D                   ; B96A
        inc  a                          ; B96C  이동 3: 오른쪽 자리 4로
L_B96D:
        jp   L_BA10                     ; B96D

; ---- boss5_st2_pos2_choose_move   B970h  (파일 07970h)
; 자리 2(왼쪽)에서 다음 이동을 고른다. +18h = 0이면 이동 6, 세로로 50h 이상 떨어졌으면 4, 아니면 5.
; B987h는 거리가 아니라 방금 A에 넣은 이동 번호 4를 30h와 비교하므로 늘 carry가 켜진다(버그로 보임).
; 그래서 이동 6은 정해진 차례에만 나온다.
boss5_st2_pos2_choose_move:
        dec  (ix+011h)                  ; B970  +11h = 이 자리에서 기다리는 시간
        ret  nz                         ; B973
        ld   a,(ix+018h)                ; B974  +18h = 0이면 정해진 이동을 할 차례
        and  a                          ; B977
        ld   a,006h                     ; B978  이동 6: 오른쪽의 자리 3으로
        jp   z,L_BA10                   ; B97A
        call abs_dy_player              ; B97D  플레이어와의 세로 거리
        cp   050h                       ; B980
        ld   a,004h                     ; B982  이동 4: 자리 5(아래 가운데)로
        jp   nc,L_BA10                  ; B984  세로로 50h 이상 떨어져 있음
        cp   030h                       ; B987  A가 이미 4라서 항상 carry = 1 (거리를 비교하려던 것으로 보임)
        ld   a,005h                     ; B989  이동 5: 자리 1(위 가운데)로
        jr   c,L_B98E                   ; B98B
        inc  a                          ; B98D  실행되지 않음: 이동 6
L_B98E:
        jp   L_BA10                     ; B98E

; ---- boss5_st3_pos3_choose_move   B991h  (파일 07991h)
; 자리 3(가운데)에서 다음 이동을 고른다. +18h = 0이면 이동 9. 가로 10h 이상, 세로 50h 이상 떨어졌으면 이동 7,
; 아니면 플레이어 쪽 9나 10. B9B2h도 이동 번호를 비교하는 같은 실수라서 이동 8은 한 번도 선택되지 않는다.
boss5_st3_pos3_choose_move:
        dec  (ix+011h)                  ; B991  +11h = 이 자리에서 기다리는 시간
        ret  nz                         ; B994
        ld   a,(ix+018h)                ; B995  +18h = 0이면 정해진 이동을 할 차례
        and  a                          ; B998
        ld   a,009h                     ; B999  이동 9: 왼쪽의 자리 2로
        jp   z,L_BA10                   ; B99B
        call abs_dx_player              ; B99E  플레이어와의 가로 거리
        cp   010h                       ; B9A1
        jr   c,L_B9BC                   ; B9A3  10h 미만: 옆으로 비킨다
        call abs_dy_player              ; B9A5  플레이어와의 세로 거리
        cp   050h                       ; B9A8
        ld   a,007h                     ; B9AA  이동 7: 아래의 자리 5로
        ld   (ix+011h),004h             ; B9AC  세로 이동 4틱
        jr   nc,L_BA14                  ; B9B0  세로로 50h 이상 떨어져 있음
        cp   030h                       ; B9B2  A가 이미 7이라서 항상 carry = 1
        ld   a,008h                     ; B9B4  이동 8: 위의 자리 1로 (선택되지 않음)
        ld   (ix+011h),004h             ; B9B6  아래로 이어지면 L_BA10이 0Ch로 덮어쓴다
        jr   nc,L_BA14                  ; B9BA  성립하지 않는 분기
L_B9BC:
        call cmp_player_x               ; B9BC  carry = 플레이어가 왼쪽
        ld   a,009h                     ; B9BF  이동 9: 왼쪽 자리 2로
        jr   c,L_B9C4                   ; B9C1
        inc  a                          ; B9C3  이동 10: 오른쪽 자리 4로
L_B9C4:
        jr   L_BA10                     ; B9C4

; ---- boss5_st4_pos4_choose_move   B9C6h  (파일 079C6h)
; 자리 4(오른쪽)에서 다음 이동을 고른다. +18h = 0이면 이동 13, 세로로 50h 이상 떨어졌으면 11, 아니면 12.
; B9DBh도 이동 번호를 비교하는 같은 실수라서 이동 13은 정해진 차례에만 나온다.
boss5_st4_pos4_choose_move:
        dec  (ix+011h)                  ; B9C6  +11h = 이 자리에서 기다리는 시간
        ret  nz                         ; B9C9
        ld   a,(ix+018h)                ; B9CA  +18h = 0이면 정해진 이동을 할 차례
        and  a                          ; B9CD
        ld   a,00dh                     ; B9CE  이동 13: 왼쪽의 자리 3으로
        jr   z,L_BA10                   ; B9D0
        call abs_dy_player              ; B9D2  플레이어와의 세로 거리
        cp   050h                       ; B9D5
        ld   a,00bh                     ; B9D7  이동 11: 자리 5(아래 가운데)로
        jr   nc,L_BA10                  ; B9D9  세로로 50h 이상 떨어져 있음
        cp   030h                       ; B9DB  A가 이미 0Bh라서 항상 carry = 1
        ld   a,00ch                     ; B9DD  이동 12: 자리 1(위 가운데)로
        jr   c,L_B9E2                   ; B9DF
        inc  a                          ; B9E1  실행되지 않음: 이동 13
L_B9E2:
        jr   L_BA10                     ; B9E2

; ---- boss5_st5_pos5_choose_move   B9E4h  (파일 079E4h)
; 자리 5(아래 가운데)에서 다음 이동을 고른다. +18h = 0이면 이동 14.
; 가로로 10h 이상, 세로로 30h 이상 떨어졌으면 14(위로), 아니면 플레이어 쪽 15나 16. 여기서는 거리를 바르게 비교한다.
boss5_st5_pos5_choose_move:
        dec  (ix+011h)                  ; B9E4  +11h = 이 자리에서 기다리는 시간
        ret  nz                         ; B9E7
        ld   a,(ix+018h)                ; B9E8  +18h = 0이면 정해진 이동을 할 차례
        and  a                          ; B9EB
        ld   a,00eh                     ; B9EC  이동 14: 위의 자리 3으로
        ld   (ix+011h),004h             ; B9EE  세로 이동 4틱
        jr   z,L_BA14                   ; B9F2
        call abs_dx_player              ; B9F4  플레이어와의 가로 거리
        cp   010h                       ; B9F7
        jr   c,L_BA08                   ; B9F9  10h 미만: 옆으로 비킨다
        call abs_dy_player              ; B9FB  플레이어와의 세로 거리
        cp   030h                       ; B9FE
        ld   a,00eh                     ; BA00  이동 14
        ld   (ix+011h),004h             ; BA02
        jr   nc,L_BA14                  ; BA06  세로로 30h 이상 떨어져 있음
L_BA08:
        call cmp_player_x               ; BA08  carry = 플레이어가 왼쪽
        ld   a,00fh                     ; BA0B  이동 15: 왼쪽 자리 2로
        jr   c,L_BA10                   ; BA0D
        inc  a                          ; BA0F  이동 16: 오른쪽 자리 4로

; 고른 이동을 시작한다. 입력: A = 이동 번호(1~16). 가로·대각선 이동은 L_BA10, 세로 이동은 L_BA14로 들어온다.
L_BA10:
        ld   (ix+011h),00ch             ; BA10  가로·대각선 이동은 12틱
L_BA14:
        ld   (ix+001h),006h             ; BA14  상태 6(이동 중)으로
        ld   (ix+006h),001h             ; BA18  +6 bit0 = 1: 이동 시작
        jr   boss5_start_move           ; BA1C  이동 번호로 목적지와 속도를 정한다

; ---- boss5_st6_moving   BA1Eh  (파일 07A1Eh)
; 상태 6: 이동 시간이 끝나면 멈춰 도착한 자리의 상태로 바꾼다. 첫 도착과 그 뒤 5번째 도착마다 탄을 쏜다.
boss5_st6_moving:
        dec  (ix+011h)                  ; BA1E  +11h = 이동에 남은 시간
        ret  nz                         ; BA21
        ld   a,(ix+018h)                ; BA22  +18h = 0이면 방금 정해진 이동을 마친 것
        and  a                          ; BA25
        jr   nz,L_BA2C                  ; BA26
        ld   (ix+018h),006h             ; BA28  다시 센다. 바로 아래에서 1 줄어 5가 된다
L_BA2C:
        dec  (ix+018h)                  ; BA2C  정해진 이동까지 남은 횟수
        ld   (ix+006h),000h             ; BA2F  +6 = 0: 멈춤
        ld   (ix+011h),00ah             ; BA33  도착한 자리에서 0Ah틱 기다림
        ld   a,(ix+016h)                ; BA37  +16h = 도착한 자리 번호
        ld   (ix+001h),a                ; BA3A  그 번호가 곧 다음 상태
        dec  (ix+017h)                  ; BA3D  +17h = 발사까지 남은 도착 횟수
        ret  nz                         ; BA40
        ld   (ix+017h),005h             ; BA41  다음 발사는 5번 도착한 뒤
        jp   boss5_fire_spread          ; BA45  다섯 갈래 탄을 쏘고 끝

; 이동 번호로 도착할 자리와 속도를 정한다. 입력: IX = 보스, A = 이동 번호(1~16).
boss5_start_move:
        add  a,a                        ; BA48  항목 하나가 2바이트
        ld   hl,L_BA67+1                ; BA49  표 기준 BA68h = 아래 jp의 피연산자 (항목 0은 쓰이지 않음)
        call add_hl_a                   ; BA4C
        ld   a,(hl)                     ; BA4F  첫 바이트 = 도착할 자리
        ld   (ix+016h),a                ; BA50  +16h에 기억해 두고 도착할 때 상태로 쓴다
        inc  hl                         ; BA53
        ld   a,(hl)                     ; BA54  둘째 바이트 = 속도 번호 (0~7)
        add  a,a                        ; BA55  속도 항목은 4바이트
        add  a,a                        ; BA56
        ld   hl,tbl_boss5_velocity      ; BA57
        call add_hl_a                   ; BA5A
        ld   e,(hl)                     ; BA5D  앞 워드 = X 속도
        inc  hl                         ; BA5E
        ld   d,(hl)                     ; BA5F
        call set_vx                     ; BA60
        inc  hl                         ; BA63
        ld   e,(hl)                     ; BA64  뒤 워드 = Y 속도
        inc  hl                         ; BA65
        ld   d,(hl)                     ; BA66
L_BA67:
        jp   set_vy                     ; BA67

; ---- tbl_boss5_moves   BA6Ah-BA89h  (파일 07A6Ah, 32바이트)
; 武鬼의 이동 16가지 {도착할 자리, 속도 번호}. boss5_start_move이 BA68h + 2*이동 번호(1~16)로 읽는다.
; 1~3은 자리 1, 4~6은 자리 2, 7~10은 자리 3, 11~13은 자리 4, 14~16은 자리 5에서 출발한다.
; 9~16의 {자리, 속도}: {2,6} {4,2} {5,5} {1,7} {3,6} {3,0} {2,7} {4,1}.
tbl_boss5_moves:
        db 03h,04h                      ; BA6A  [1] 자리 1 → 3, 아래
        db 02h,05h                      ; BA6C  [2] 자리 1 → 2, 왼쪽 아래
        db 04h,03h                      ; BA6E  [3] 자리 1 → 4, 오른쪽 아래
        db 05h,03h                      ; BA70  [4] 자리 2 → 5, 오른쪽 아래
        db 01h,01h                      ; BA72  [5] 자리 2 → 1, 오른쪽 위
        db 03h,02h                      ; BA74  [6] 자리 2 → 3, 오른쪽
        db 05h,04h                      ; BA76  [7] 자리 3 → 5, 아래
        db 01h,00h                      ; BA78  [8] 자리 3 → 1, 위 (선택되지 않음)
        db 02h,06h                      ; BA7A
        db 04h,02h                      ; BA7C
        db 05h,05h                      ; BA7E
        db 01h,07h                      ; BA80
        db 03h,06h                      ; BA82
        db 03h,00h                      ; BA84
        db 02h,07h                      ; BA86
        db 04h,01h                      ; BA88

; ---- tbl_boss5_velocity   BA8Ah-BAA9h  (파일 07A8Ah, 32바이트)
; 武鬼의 속도 8가지 {vx, vy}, 8.8 고정소수점. 0 위, 1 오른쪽 위, 2 오른쪽, 3 오른쪽 아래,
; 4 아래, 5 왼쪽 아래, 6 왼쪽, 7 왼쪽 위. 가로·세로는 6.0, 대각선의 세로 성분은 2.0.
tbl_boss5_velocity:
        dw 0000h                        ; BA8A  [0] 위: vx = 0
        dw 0FA00h                       ; BA8C  vy = -6.0
        dw 0600h                        ; BA8E  [1] 오른쪽 위: vx = +6.0
        dw 0FE00h                       ; BA90  vy = -2.0
        dw 0600h                        ; BA92  [2] 오른쪽: vx = +6.0
        dw 0000h                        ; BA94  vy = 0
        dw 0600h                        ; BA96  [3] 오른쪽 아래: vx = +6.0
        dw 0200h                        ; BA98  vy = +2.0
        dw 0000h                        ; BA9A
        dw 0600h                        ; BA9C
        dw 0FA00h                       ; BA9E
        dw 0200h                        ; BAA0
        dw 0FA00h                       ; BAA2
        dw 0000h                        ; BAA4
        dw 0FA00h                       ; BAA6
        dw 0FE00h                       ; BAA8

; 武鬼의 자리에서 타입 26h 탄 5발을 쏜다. 입력: IX = 보스. 호출: boss5_st6_moving (BA45h).
; object_a_alloc이 IX를 바꾸는데 되돌리지 않는다. 뒤에서 IX를 쓰지 않아 문제는 없다.
boss5_fire_spread:
        ld   bc,00526h                  ; BAAA  B = 5발, C = 타입 26h
        ld   d,(ix+005h)                ; BAAD  D = 발사 X
        ld   e,(ix+003h)                ; BAB0  E = 발사 Y
L_BAB3:
        ld   a,b                        ; BAB3
        ld   (g_boss_shot_no),a         ; BAB4  탄 번호 5~1. objA_init_26이 속도를 고를 때 읽는다
        push bc                         ; BAB7
        push de                         ; BAB8
        call object_a_alloc             ; BAB9
        pop  de                         ; BABC
        pop  bc                         ; BABD
        djnz L_BAB3                     ; BABE
        ld   a,(g_snd_ch0_id)           ; BAC0
        or   a                          ; BAC3
        ret  z                          ; BAC4  채널 0이 비어 있으면 효과음 생략
        ld   a,01dh                     ; BAC5  1Dh = 보스가 탄을 쏘는 효과음
        jp   sound_request_filtered     ; BAC7

; ---- objA_init_26   BACAh  (파일 07ACAh)
; 객체 A 타입 26h 초기화: 武鬼의 탄 (회색 갈고리 모양). 아래로 4.0, 가로 속도는 탄 번호마다 다르다.
; 입력: IX = 새 객체, g_boss_shot_no = 1~5. 호출: 뱅크 1 tbl_obj_a_init.
objA_init_26:
        ld   hl,objA26_box              ; BACA
        call obj_set_hitbox             ; BACD  탄과 플레이어 모두에 판정이 있다
        ld   (ix+010h),043h             ; BAD0  +10h = 모양 43h
        ld   a,(g_boss_shot_no)         ; BAD4  탄 번호 1~5
        ld   de,tbl_objA26_vx_base      ; BAD7  표 기준 = 표 바로 앞 워드 (항목 0은 쓰이지 않음)
        call read_word_table_de         ; BADA  DE = 가로 속도
        call set_vx                     ; BADD
        ld   de,00400h                  ; BAE0  아래로 4.0
        jp   set_vy                     ; BAE3

; ---- objA26_box   BAE6h-BAE9h  (파일 07AE6h, 4바이트)
; 타입 26h의 판정 상자 {dy = -0Fh, dx = -8, 높이 10h, 폭 10h}.
; 뒤 2바이트(BAE8h)는 가로 속도 표의 기준 주소를 겸하지만 속도로 읽히지는 않는다.
objA26_box:
        db 0F1h,0F8h                    ; BAE6  dy = -0Fh, dx = -8
tbl_objA26_vx_base:
        db 10h,10h                      ; BAE8  높이 10h, 폭 10h

; ---- tbl_objA26_vx   BAEAh-BAF3h  (파일 07AEAh, 10바이트)
; 타입 26h의 가로 속도 5개 (8.8 고정소수점). objA_init_26이 BAE8h + 2*g_boss_shot_no(1~5)로 읽는다.
tbl_objA26_vx:
        dw 01B6h                        ; BAEA  [1] 약 +1.7
        dw 0FE4Ah                       ; BAEC  [2] 약 -1.7
        dw 0FC94h                       ; BAEE  [3] 약 -3.4
        dw 0000h                        ; BAF0  [4] 0 (바로 아래로)
        dw 036Ch                        ; BAF2  [5] 약 +3.4

; ---- objA_upd_26   BAF4h  (파일 07AF4h)
; 객체 A 타입 26h 갱신: 武鬼의 탄. 화면 아래쪽에 닿으면 한 번만 튀어 곧장 위로 올라간다.
; 입력: IX = 객체. 호출: 뱅크 1 tbl_obj_a_update.
objA_upd_26:
        call objA_shootable_no_score    ; BAF4  맞았으면 HP를 줄이고, 0이 되면 지운다
        ld   bc,04304h                  ; BAF7  모양 43h/44h를 4틱마다 번갈아
        call anim_two_frames            ; BAFA
        ld   a,(ix+060h)                ; BAFD  +60h = 애니메이션 카운터
        and  003h                       ; BB00  4틱에 한 번만 소리를 낸다
        jr   nz,L_BB14                  ; BB02
        ld   a,(g_snd_ch0_id)           ; BB04
        or   a                          ; BB07
        jr   z,L_BB14                   ; BB08  채널 0이 비어 있으면 효과음 생략
        ld   a,(g_snd_ch3_id)           ; BB0A  채널 3에서 재생 중인 소리
        ld   b,a                        ; BB0D
        ld   a,02bh                     ; BB0E  2Bh = 탄이 나는 효과음
        cp   b                          ; BB10
        call nz,sound_request_filtered  ; BB11  이미 나고 있으면 다시 요청하지 않는다
L_BB14:
        ld   a,(ix+001h)                ; BB14  +1 = 상태 (0 내려감, 1 올라감)
        dec  a                          ; BB17
        ret  z                          ; BB18  이미 튀었으면 그대로 올라간다
        ld   a,(ix+003h)                ; BB19
        cp   0cfh                       ; BB1C  Y가 CFh 이상이면 화면 아래쪽에 닿은 것
        ret  c                          ; BB1E
        inc  (ix+001h)                  ; BB1F  상태 1로
        ld   de,00000h                  ; BB22  가로 이동을 멈춤
        call set_vx                     ; BB25
        ld   de,0fc00h                  ; BB28  위로 4.0
        jp   set_vy                     ; BB2B

; ---- boss6_control   BB2Eh  (파일 07B2Eh)
; 스테이지 6 보스 怒鬼전의 진행 관리. boss_update가 g_D400 = 6일 때 매 틱 부른다.
; g_boss_step: 0 = 보스 생성, 1 = 격파를 기다림, 2 이상 = 폭발 뒤 엔딩으로 (boss6_end_wait).
boss6_control:
        ld   a,(g_boss_step)            ; BB2E
        dec  a                          ; BB31
        jr   z,L_BB4A                   ; BB32  단계 1: 격파 확인
        jp   p,boss6_end_wait           ; BB34  단계 2 이상: 엔딩을 기다림
        ld   c,038h                     ; BB37  38h = 怒鬼의 접촉 판정용 보조 객체 (본체의 앞 칸)
        ld   de,08046h                  ; BB39  만들 자리: X 80h, Y 46h
        call object_a_alloc             ; BB3C
        ld   c,020h                     ; BB3F  20h = 怒鬼 본체
        ld   de,08046h                  ; BB41
        call object_a_alloc             ; BB44
        jp   L_B098                     ; BB47  g_boss_step을 1 올리고 끝

; 단계 1: 보스가 죽었으면 폭발을 만들고 다음 단계로 간다.
; 다른 보스와 달리 아이템을 떨어뜨리지 않고 g_boss_defeated_bits에도 기록하지 않는다.
L_BB4A:
        ld   a,(g_boss_dead)            ; BB4A
        and  a                          ; BB4D
        ret  z                          ; BB4E  아직 살아 있으면 끝
        ld   hl,00064h                  ; BB4F  점수 64h(100)
        call add_score                  ; BB52
        ld   a,052h                     ; BB55  52h = 마지막 보스 격파음 (다른 보스는 4Fh)
        call sound_request_filtered     ; BB57
        ld   hl,tbl_boss6_explosions    ; BB5A
        ld   b,00ah                     ; BB5D  폭발 10개
        call boss_explode_at            ; BB5F  객체 A를 모두 지우고 폭발을 만든다
        jp   L_B098                     ; BB62  g_boss_step을 1 올리고 끝

; ---- tbl_boss6_explosions   BB65h-BB78h  (파일 07B65h, 20바이트)
; 怒鬼 격파 폭발 10개의 위치. {dy, dx}, 죽은 자리에 더한다. boss_explode_at이 읽는다.
tbl_boss6_explosions:
        db 01h,0F8h                     ; BB65  dy +1, dx -8
        db 0FFh,0Ah                     ; BB67  dy -1, dx +0Ah
        db 0FCh,02h                     ; BB69  dy -4, dx +2
        db 0F6h,0FBh                    ; BB6B  dy -0Ah, dx -5
        db 0F1h,08h                     ; BB6D  dy -0Fh, dx +8
        db 0EDh,0F9h                    ; BB6F  dy -13h, dx -7
        db 0ECh,02h                     ; BB71  dy -14h, dx +2
        db 0E3h,00h                     ; BB73  dy -1Dh, dx 0
        db 0E1h,09h                     ; BB75
        db 0DFh,0F7h                    ; BB77

; 단계 2 이상: 폭발 뒤 3Ch틱이 지나면 보스전을 끝내고 게임 상태 0Ch(엔딩)로 간다. 호출: boss6_control.
; boss_end_wait를 거치지 않으므로 스크롤 정지 요청과 보스 HP 기록은 여기서 지우지 않는다.
boss6_end_wait:
        ld   hl,g_boss_end_timer        ; BB79  boss_explode_at이 3Ch로 정한 대기 시간
        dec  (hl)                       ; BB7C
        ret  nz                         ; BB7D
        xor  a                          ; BB7E
        ld   (g_D400),a                 ; BB7F  진행 중인 보스 없음
        ld   a,00ch                     ; BB82  상태 0Ch = 엔딩
        jp   set_state                  ; BB84

; ---- objA_init_20   BB87h  (파일 07B87h)
; 객체 A 타입 20h 초기화: 스테이지 6 보스 怒鬼 본체 (팔이 여럿인 푸른 무사).
; 입력: IX = 새 객체. 호출: 뱅크 1 tbl_obj_a_init.
objA_init_20:
        ld   hl,objA20_box              ; BB87
        call obj_set_hitbox_kind3       ; BB8A  +74h = 3: 나타나는 동안에는 충돌 판정이 없다
        ld   hl,objA20_param            ; BB8D
        call obj_load_motion_template   ; BB90  11바이트를 +07h~+11h에 복사
        call boss_hp_carry_apply        ; BB93  재도전이면 전에 깎은 HP를 반영한다
        ld   (ix+016h),050h             ; BB96  +16h = 방향 전환 카운터 50h
        ld   (ix+017h),020h             ; BB9A  +17h = 첫 투하까지 20h틱
        ld   (ix+068h),001h             ; BB9E  +68h bit0: 매 틱 좌표를 앞 칸(보조 객체 38h)에 복사
        jp   boss_spawn_intro_pair      ; BBA2  등장 연출용 객체 2개를 만들고 돌아감

; ---- objA20_param   BBA5h-BBAFh  (파일 07BA5h, 11바이트)
; 怒鬼 본체의 초기값 11바이트 (+07h~+11h).
; vy = 0, vx = 0300h(3.0), 가속 끔, ay = 0, ax = 0, 모양 3Ah, 타이머 40h(등장 연출).
objA20_param:
        db 00h,00h,00h,03h,00h,00h,00h,00h,00h,3Ah,40h      ; BBA5

; ---- objA20_box   BBB0h-BBB3h  (파일 07BB0h, 4바이트)
; 怒鬼 본체의 판정 상자 {dy = -2Bh, dx = -6, 높이 0Eh, 폭 0Bh}.
objA20_box:
        db 0D5h,0FAh,0Eh,0Bh            ; BBB0

; ---- objA_upd_20   BBB4h  (파일 07BB4h)
; 객체 A 타입 20h 갱신: 스테이지 6 보스 怒鬼. 입력: IX = 객체. 호출: 뱅크 1 tbl_obj_a_update.
; +1(상태): 0 = 점멸하며 등장, 1 = 좌우 왕복, 2 = 내려옴, 3 = 올라감. 1~3에서 20h틱마다 탄을 떨어뜨린다.
; 탄을 만든 틱에는 boss6_drop_projectiles가 IX를 새 탄의 칸으로 바꾼 채 돌아온다(버그로 보임).
; 그 틱의 타이머 감소는 보스가 아니라 마지막에 만든 탄에 적용된다.
objA_upd_20:
        call boss_body_damage           ; BBB4  탄에 맞았으면 HP를 줄이고 죽음을 판정한다
        ld   a,(g_boss_dead)            ; BBB7
        and  a                          ; BBBA
        ret  nz                         ; BBBB  죽었으면 뒷일은 boss6_control이 맡는다
        call boss_hp_carry_publish      ; BBBC  현재 HP를 g_boss_hp_now에 기록
        ld   a,(ix+001h)                ; BBBF  +1 = 상태
        dec  a                          ; BBC2
        jr   z,L_BBDD                   ; BBC3  상태 1: 좌우 왕복
        dec  a                          ; BBC5
        jp   z,L_BC18                   ; BBC6  상태 2: 내려옴
        jp   p,L_BC32                   ; BBC9  상태 3: 올라감
        call boss_appear_blink          ; BBCC  상태 0: 점멸. 끝나면 상태를 1로 올린다
        ret  z                          ; BBCF  zero = 아직 등장 중
        ld   (ix+006h),001h             ; BBD0  +6 = 1: 이동 시작
        ld   (ix+011h),070h             ; BBD4  +11h = 내려올 때까지의 카운터 70h (2틱에 1씩 감소)
        ld   (ix+074h),000h             ; BBD8  +74h = 0: 충돌 판정을 켬
        ret                             ; BBDC

; 상태 1: 속력 3.0으로 좌우를 오가며 탄을 떨어뜨리고, 때가 되면 내려온다.
L_BBDD:
        ld   bc,03a08h                  ; BBDD  모양 3Ah/3Bh를 8틱마다 번갈아
        call anim_two_frames            ; BBE0
        ld   bc,0d030h                  ; BBE3  X가 D0h 이상이면 왼쪽으로, 30h 미만이면 오른쪽으로
        ld   de,00300h                  ; BBE6  튕긴 뒤의 속력 3.0
        call bounce_x_between           ; BBE9
        call boss6_drop_projectiles     ; BBEC  탄을 만든 틱에는 여기서부터 IX가 탄을 가리킨다
        ld   a,(g_play_frame_counter)   ; BBEF
        and  001h                       ; BBF2  아래 카운터는 2틱에 한 번만 줄인다
        ret  nz                         ; BBF4
        dec  (ix+016h)                  ; BBF5  +16h = 방향 전환까지 남은 수
        jr   nz,L_BC01                  ; BBF8
        ld   (ix+016h),050h             ; BBFA  다시 50h (160틱)
        jp   neg_vx                     ; BBFE  좌우 방향을 바꾸고 끝
L_BC01:
        dec  (ix+011h)                  ; BC01  +11h = 내려올 때까지 남은 수
        ret  nz                         ; BC04
        inc  (ix+001h)                  ; BC05  상태 2로
        ld   (ix+011h),028h             ; BC08  내려오는 시간 28h틱
        ld   de,00000h                  ; BC0C  가로 이동을 멈춤
        call set_vx                     ; BC0F
        ld   de,00300h                  ; BC12  아래로 3.0
        jp   set_vy                     ; BC15

; 상태 2: 28h틱 동안 내려온다.
L_BC18:
        ld   bc,03a08h                  ; BC18  모양 3Ah/3Bh를 8틱마다 번갈아
        call anim_two_frames            ; BC1B
        call boss6_drop_projectiles     ; BC1E  탄을 만든 틱에는 IX가 탄으로 바뀐다
        dec  (ix+011h)                  ; BC21  +11h = 내려오는 데 남은 시간
        ret  nz                         ; BC24
        inc  (ix+001h)                  ; BC25  상태 3으로
        ld   (ix+011h),028h             ; BC28  올라가는 시간 28h틱
        ld   de,0fd00h                  ; BC2C  위로 3.0
        jp   set_vy                     ; BC2F

; 상태 3: 28h틱 동안 올라간 뒤 상태 1로 돌아간다.
L_BC32:
        ld   bc,03a08h                  ; BC32  모양 3Ah/3Bh를 8틱마다 번갈아
        call anim_two_frames            ; BC35
        call boss6_drop_projectiles     ; BC38  탄을 만든 틱에는 IX가 탄으로 바뀐다
        dec  (ix+011h)                  ; BC3B  +11h = 올라가는 데 남은 시간
        ret  nz                         ; BC3E
        ld   (ix+001h),001h             ; BC3F  상태 1로
        call rnd                        ; BC43
        and  01fh                       ; BC46  난수 0~1Fh
        add  a,070h                     ; BC48  다음에 내려올 때까지의 카운터 70h~8Fh
        ld   (ix+011h),a                ; BC4A
        ld   (ix+016h),050h             ; BC4D  방향 전환 카운터
        ld   de,00300h                  ; BC51  오른쪽으로 3.0
        call set_vx                     ; BC54
        ld   de,00000h                  ; BC57  세로 이동을 멈춤
        jp   set_vy                     ; BC5A

; ---- boss6_drop_projectiles   BC5Dh  (파일 07C5Dh)
; 怒鬼가 20h틱마다 탄 3발을 만든다: 곧장 떨어지는 27h 하나, 조준하는 28h 둘.
; 입력: IX = 보스. 호출: 상태 1, 2, 3 (BBECh, BC1Eh, BC38h). 파괴: A, BC, DE, HL, F
; IX를 보존하지 않는다. 탄을 만들면 IX는 마지막으로 잡은 객체 칸을 가리킨 채 돌아간다.
boss6_drop_projectiles:
        dec  (ix+017h)                  ; BC5D  +17h = 다음 투하까지 남은 시간
        ret  nz                         ; BC60
        ld   (ix+017h),020h             ; BC61  다음 투하는 20h틱 뒤
        ld   d,(ix+005h)                ; BC65  D = 발사 X
        ld   e,(ix+003h)                ; BC68  E = 발사 Y
        ld   c,027h                     ; BC6B  27h = 곧장 떨어지는 탄
        push de                         ; BC6D
        call object_a_alloc             ; BC6E  빈 칸이 있으면 IX가 새 객체로 바뀐다
        pop  de                         ; BC71
        ld   bc,00228h                  ; BC72  B = 2발, C = 타입 28h
L_BC75:
        push de                         ; BC75  만들 자리를 다시 쓰려고 보존
        push bc                         ; BC76
        call object_a_alloc_with_param  ; BC77  B(2, 1)가 새 객체의 +15h에 들어가 목표 쪽을 가른다
        pop  bc                         ; BC7A
        pop  de                         ; BC7B
        djnz L_BC75                     ; BC7C
        ld   hl,g_boss_shot_no          ; BC7E  다음 투하 때 28h의 조준 자리를 바꾸는 번호
        inc  (hl)                       ; BC81
        ld   a,(g_snd_ch0_id)           ; BC82
        or   a                          ; BC85
        ret  z                          ; BC86  채널 0이 비어 있으면 효과음 생략
        ld   a,019h                     ; BC87  19h = 탄을 떨어뜨리는 효과음
        jp   sound_request_filtered     ; BC89

; ---- objA_init_27   BC8Ch  (파일 07C8Ch)
; 객체 A 타입 27h 초기화: 怒鬼의 낙하탄 (푸른 표창 모양). 속도 4.0으로 곧게 떨어진다.
; 입력: IX = 새 객체. 호출: 뱅크 1 tbl_obj_a_init.
objA_init_27:
        ld   hl,objA27_box              ; BC8C
        call obj_set_hitbox             ; BC8F  탄과 플레이어 모두에 판정이 있다
        ld   (ix+010h),045h             ; BC92  +10h = 모양 45h
        ld   de,00000h                  ; BC96  가로로는 움직이지 않음
        call set_vx                     ; BC99
        ld   de,00400h                  ; BC9C  아래로 4.0
        jp   set_vy                     ; BC9F

; ---- objA27_box   BCA2h-BCA5h  (파일 07CA2h, 4바이트)
; 타입 27h와 28h가 함께 쓰는 판정 상자 {dy = -0Fh, dx = -8, 높이 10h, 폭 10h}.
objA27_box:
        db 0F1h,0F8h,10h,10h            ; BCA2

; ---- objA_upd_27   BCA6h  (파일 07CA6h)
; 객체 A 타입 27h 갱신: 怒鬼의 낙하탄. 피격 처리와 회전 그림만 맡는다. 호출: 뱅크 1 tbl_obj_a_update.
objA_upd_27:
        call objA_shootable_no_score    ; BCA6  맞았으면 HP를 줄이고, 0이 되면 지운다
        ld   bc,04504h                  ; BCA9  모양 45h/46h를 4틱마다 번갈아
        jp   anim_two_frames            ; BCAC

; ---- objA_init_28   BCAFh  (파일 07CAFh)
; 객체 A 타입 28h 초기화: 怒鬼의 조준탄 (푸른 표창 모양). 먼저 왼쪽이나 오른쪽의 정해진 지점으로 날아간다.
; 입력: IX = 새 객체, +15h = 2 또는 1, g_boss_shot_no = 투하 횟수. 호출: 뱅크 1 tbl_obj_a_init.
objA_init_28:
        ld   hl,objA27_box              ; BCAF
        call obj_set_hitbox             ; BCB2  탄과 플레이어 모두에 판정이 있다
        ld   (ix+010h),045h             ; BCB5  +10h = 모양 45h
        ld   hl,tbl_objA28_variant      ; BCB9
        ld   a,(g_boss_shot_no)         ; BCBC
        and  003h                       ; BCBF  투하할 때마다 0~3을 차례로
        add  a,a                        ; BCC1
        add  a,a                        ; BCC2  항목 하나가 4바이트
        call add_hl_a                   ; BCC3
        ld   a,(hl)                     ; BCC6
        ld   (ix+011h),a                ; BCC7  +11h = 플레이어를 다시 조준할 때까지의 시간
        inc  hl                         ; BCCA
        ld   c,(hl)                     ; BCCB  C = 목표 Y
        bit  0,(ix+015h)                ; BCCC  +15h: 1이면 두 번째로 만든 탄
        ld   (ix+015h),000h             ; BCD0  다 쓴 값을 지움 (플래그는 그대로)
        inc  hl                         ; BCD4
        jr   z,L_BCD8                   ; BCD5  +15h = 2(첫 번째 탄): 왼쪽 목표
        inc  hl                         ; BCD7  두 번째 탄: 오른쪽 목표
L_BCD8:
        ld   b,(hl)                     ; BCD8  B = 목표 X
        ld   a,0b0h                     ; BCD9  속력 값 B0h
        jp   aim_velocity_at_point      ; BCDB  목표를 향한 속도를 계산해 넣고 돌아감

; ---- tbl_objA28_variant   BCDEh-BCEDh  (파일 07CDEh, 16바이트)
; 타입 28h의 첫 목표 4가지. {시간, 목표 Y, 왼쪽 목표 X, 오른쪽 목표 X}. 색인 = g_boss_shot_no & 3.
tbl_objA28_variant:
        db 10h,50h,30h,0D0h             ; BCDE  [0] 10h틱, Y 50h, X 30h 또는 D0h
        db 10h,70h,30h,0D0h             ; BCE2  [1] 10h틱, Y 70h, X 30h 또는 D0h
        db 20h,0C0h,30h,0D0h            ; BCE6  [2] 20h틱, Y C0h, X 30h 또는 D0h
        db 20h,0B0h,30h,0D0h            ; BCEA  [3] 20h틱, Y B0h, X 30h 또는 D0h

; ---- objA_upd_28   BCEEh  (파일 07CEEh)
; 객체 A 타입 28h 갱신: 怒鬼의 조준탄. 정해진 시간이 지나면 한 번만 플레이어 쪽으로 방향을 바꾼다.
; 입력: IX = 객체. 호출: 뱅크 1 tbl_obj_a_update.
objA_upd_28:
        call objA_shootable_no_score    ; BCEE  맞았으면 HP를 줄이고, 0이 되면 지운다
        ld   bc,04504h                  ; BCF1  모양 45h/46h를 4틱마다 번갈아
        call anim_two_frames            ; BCF4
        ld   a,(ix+001h)                ; BCF7  +1 = 상태 (0 정해진 지점으로, 1 플레이어 쪽으로)
        dec  a                          ; BCFA
        ret  z                          ; BCFB  이미 방향을 바꿨으면 그대로 날아간다
        dec  (ix+011h)                  ; BCFC  방향을 바꿀 때까지 남은 시간
        ret  nz                         ; BCFF
        inc  (ix+001h)                  ; BD00  상태 1로
        ld   a,0b0h                     ; BD03  속력 값 B0h (랭크만큼 더해진다)
        jp   aim_velocity_at_player     ; BD05  플레이어를 향한 속도를 계산해 넣고 돌아감

; ---- objB_upd_06   BD08h  (파일 07D08h)
; 객체 B 종류 6 갱신: 순간이동 블록 한 쌍. 입력: IX = 객체. 호출: 뱅크 1의 객체 B 갱신 표.
; 숨은 블록을 쏘면 그 자리에 「転」이, 40h픽셀 떨어진 곳에 「生」이 나타난다. 「転」에 닿으면 「生」으로 옮겨진다
; (메시지 33번이 말하는 블록). +1(상태): 0 = 숨어 있음, 1 = 도착 쪽이 화면에 들어오길 기다림, 2 = 작동 중.
objB_upd_06:
        call objB_flush_pending_parts   ; BD08  그릴 차례인 부품이 있으면 표시한다
        ld   a,(ix+001h)                ; BD0B  +1 = 상태
        dec  a                          ; BD0E
        jr   z,L_BD40                   ; BD0F  상태 1
        jp   p,L_BD78                   ; BD11  상태 2
        ld   de,00101h                  ; BD14  피격 비트별 피해: bit0 = 1, bit1 = 1
        ld   hl,00001h                  ; BD17  bit2(플레이어 접촉) = 0, bit3 = 1
        ld   a,(ix+055h)                ; BD1A  +55h = 판정 상자의 피격 표시
        call objB_hit_damage_lookup     ; BD1D  피해량을 A로 받고 피격 표시를 지운다
        neg                             ; BD20  피해량을 빼려고 부호를 바꿈
        add  a,(ix+043h)                ; BD22  +43h = HP (처음에 1)
        ld   (ix+043h),a                ; BD25
        ret  nc                         ; BD28  carry = 0: 탄에 맞지 않았음
        ld   (ix+046h),0a0h             ; BD29  부품 0(원래 자리 블록)과 부품 2(「転」)를 그리게 함
        ld   (ix+001h),001h             ; BD2D  상태 1로
        ld   (ix+056h),001h             ; BD31  +56h = 1: 이제 플레이어 접촉만 판정
        ld   a,013h                     ; BD35  13h = 블록이 나타나는 효과음
        call sound_request_filtered     ; BD37
        ld   hl,0000ah                  ; BD3A  점수 0Ah(10)
        jp   add_score                  ; BD3D

; 상태 1: 「生」 쪽 블록이 화면에 들어오면 그리게 하고 상태 2로 간다. 먼저 원래 자리의 Y를 확인한다.
L_BD40:
        ld   a,(ix+029h)                ; BD40  +29h = 도착 자리의 세로 차이 (0, 40h, C0h)
        or   a                          ; BD43
        ld   a,(ix+003h)                ; BD44  A = 원래 자리의 Y (플래그는 그대로)
        jr   z,L_BD59                   ; BD47  가로로 떨어진 쌍
        jp   p,L_BD53                   ; BD49  도착 자리가 아래쪽
        sub  040h                       ; BD4C  도착 자리가 40h 위쪽
        cp   098h                       ; BD4E  원래 자리의 Y가 40h~D7h일 때만 진행
        ret  nc                         ; BD50
        jr   L_BD5C                     ; BD51
L_BD53:
        dec  a                          ; BD53
        cp   0d8h                       ; BD54  아래쪽이면 Y가 1~D8h일 때만 진행
        ret  nc                         ; BD56
        jr   L_BD5C                     ; BD57
L_BD59:
        cp   0d8h                       ; BD59  가로 쌍이면 Y가 D8h 미만일 때만 진행
        ret  nc                         ; BD5B

; 도착 자리의 Y가 화면 안인지 확인하고, 맞으면 도착 쪽 두 부품을 그리게 한다.
L_BD5C:
        ld   a,(ix+003h)                ; BD5C
        add  a,(ix+029h)                ; BD5F  도착 자리의 Y
        add  a,018h                     ; BD62  위로 18h까지 벗어난 것도 허용
        cp   0c0h                       ; BD64
        ret  nc                         ; BD66  도착 자리의 Y가 -18h~A7h가 아니면 기다림
        set  7,(ix+028h)                ; BD67  부품 1(도착 자리 블록)을 그리게 함
        set  7,(ix+038h)                ; BD6B  부품 3(「生」)을 그리게 함
        ld   (ix+001h),002h             ; BD6F  상태 2로
        set  0,(ix+05eh)                ; BD73  +5Eh = 둘째 판정 상자의 종류. 상자가 하나뿐이라 효과 없음(추정)
        ret                             ; BD77

; 상태 2: 플레이어가 「転」에 닿으면 「生」 자리로 옮기고 블록을 없앤다.
L_BD78:
        ld   a,(ix+055h)                ; BD78
        and  004h                       ; BD7B  bit2 = 플레이어가 닿음
        ret  z                          ; BD7D
        ld   a,(g_player_state)         ; BD7E
        cp   001h                       ; BD81  점프 중이면 무시
        ret  z                          ; BD83
        cp   002h                       ; BD84  사망 중이면 무시
        ret  z                          ; BD86
        ld   a,(ix+003h)                ; BD87
        add  a,(ix+029h)                ; BD8A  도착 자리의 Y
        ld   c,a                        ; BD8D  아래에서 다시 쓰려고 C에 둔다
        sub  020h                       ; BD8E  화면 가장자리는 제외
        cp   0a0h                       ; BD90
        ret  nc                         ; BD92  도착 자리의 Y가 20h~BFh일 때만 옮긴다
        ld   a,(ix+005h)                ; BD93
        add  a,(ix+02ah)                ; BD96  도착 자리의 X
        add  a,008h                     ; BD99  16x16 블록의 가운데로
        ld   (g_player_x),a             ; BD9B
        ld   a,c                        ; BD9E
        add  a,008h                     ; BD9F  세로도 가운데로
        ld   (g_player_y),a             ; BDA1
        ld   (ix+055h),000h             ; BDA4  피격 표시를 지움
        ld   a,002h                     ; BDA8  도착 직후 2틱 동안 몸통 공격 상태로 둔다 (적과 겹칠 때를 위한 것으로 추정)
        ld   (g_ram_timer),a            ; BDAA

; ---- obj_b06_teleport_finish   BDADh  (파일 07DADh)
; 순간이동을 마무리한다: 효과음을 내고 객체 B를 없앤다. 입력: IX = 객체.
; objB_upd_06에서 이어지기만 하며, 따로 호출하는 코드는 찾지 못함.
obj_b06_teleport_finish:
        ld   a,027h                     ; BDAD  27h = 순간이동 효과음
        call sound_request_filtered     ; BDAF
        jp   obj_b_free                 ; BDB2  한 번 쓰면 블록이 사라진다

; ---- objB_init_06   BDB5h  (파일 07DB5h)
; 객체 B 종류 6 초기화: 순간이동 블록 한 쌍을 만든다. 처음에는 아무것도 그리지 않아 보이지 않는다.
; 입력: IX = 새 객체, g_spawn_param = 배치 인자. 호출: 뱅크 1의 객체 B 초기화 표.
; 인자의 bit7~3 = X, bit1~0 = 도착 방향 (0 아래, 1 위, 2 오른쪽, 3 왼쪽으로 40h픽셀).
; 부품 0 = 원래 자리 블록, 1 = 도착 자리 블록, 2 = 「転」, 3 = 「生」.
objB_init_06:
        call obj_b_init_slot            ; BDB5  칸을 지우고 종류와 Y(F8h)를 넣는다
        ld   (ix+043h),001h             ; BDB8  +43h = 한 번 맞으면 나타나게 하는 HP 1
        ld   de,objB06_part_rec         ; BDBC  네 부품 모두 같은 자료에서 시작한다
        call obj_b_load_part            ; BDBF  부품 0을 +20h에
        ld   de,objB06_part_rec         ; BDC2
        call obj_b_load_next_part       ; BDC5  부품 1을 +28h에
        ld   de,objB06_part_rec         ; BDC8
        call obj_b_load_next_part       ; BDCB  부품 2를 +30h에
        ld   de,objB06_part_rec         ; BDCE
        call obj_b_load_next_part       ; BDD1  부품 3을 +38h에. 뒤이어 HL = +40h
        ld   (ix+036h),060h             ; BDD4  부품 2의 원본 X 60h
        ld   (ix+035h),090h             ; BDD8  부품 2의 원본 Y 90h: 「転」 그림
        ld   (ix+03eh),070h             ; BDDC  부품 3의 원본 X 70h
        ld   (ix+03dh),090h             ; BDE0  부품 3의 원본 Y 90h: 「生」 그림
        call obj_b_list_terminate       ; BDE4  +40h에 0을 써서 부품 목록을 끝냄
        ld   de,objB06_hitbox_rec       ; BDE7
        call obj_b_load_hitbox          ; BDEA  판정 상자 하나를 +50h에
        call obj_b_list_terminate       ; BDED  판정 상자 목록의 끝
        ld   a,(g_spawn_param)          ; BDF0  배치 인자
        ld   c,a                        ; BDF3
        and  0f8h                       ; BDF4  상위 5비트 = X (8픽셀 단위)
        ld   (ix+005h),a                ; BDF6  +5 = 블록의 X
        xor  c                          ; BDF9  X 부분을 지워 하위 3비트만 남김
        and  003h                       ; BDFA  bit1~0 = 도착 방향
        xor  001h                       ; BDFC  bit0을 뒤집음
        ld   c,a                        ; BDFE
        ld   a,040h                     ; BDFF  이동 거리 40h
        rr   c                          ; BE01  carry = 인자 bit0의 반대
        jr   c,L_BE05+1                 ; BE03  bit0 = 0이면 neg의 가운데로 뛰어 부호를 바꾸지 않는다
L_BE05:
        neg                             ; BE05  -40h (위나 왼쪽). BE06h로 들어오면 ld b,h로 실행되며 B는 쓰이지 않음
        rr   c                          ; BE07  carry = 인자 bit1 (1 = 가로)
        jr   c,L_BE13                   ; BE09
        add  a,(ix+029h)                ; BE0B  +29h = 부품 1의 세로 차이
        ld   (ix+029h),a                ; BE0E
        jr   L_BE19                     ; BE11

; 도착 방향이 가로일 때: 부품 1의 가로 차이(+2Ah)에 더한다.
L_BE13:
        add  a,(ix+02ah)                ; BE13  +2Ah = 부품 1의 가로 차이
        ld   (ix+02ah),a                ; BE16

; 「生」 부품을 도착 자리 블록에 맞춘다. 뒤의 원본 좌표 네 줄은 앞에서 이미 넣은 값을 다시 쓰는 것이다.
L_BE19:
        ld   a,(ix+02ah)                ; BE19  도착 자리의 가로 차이
        ld   (ix+03ah),a                ; BE1C  부품 3도 같은 가로 위치로
        ld   a,(ix+029h)                ; BE1F  도착 자리의 세로 차이
        ld   (ix+039h),a                ; BE22  부품 3도 같은 세로 위치로
        ld   (ix+036h),060h             ; BE25  BDD4h와 같은 값 (중복)
        ld   (ix+035h),090h             ; BE29
        ld   (ix+03eh),070h             ; BE2D
        ld   (ix+03dh),090h             ; BE31
        ret                             ; BE35

; ---- objB06_part_rec   BE36h-BE3Ch  (파일 07E36h, 7바이트)
; 순간이동 블록의 부품 자료 7바이트. {종류 4(투명 복사), dy, dx, 높이 10h, 폭 10h, 원본 Y B0h, 원본 X 70h}.
; obj_b_load_part는 7바이트를, obj_b_load_next_part는 8바이트를 복사한다.
; 따라서 부품 1~3의 여덟째 바이트에는 바로 뒤 BE3Dh의 80h가 들어간다 (이 종류의 그리기에서는 읽지 않음).
objB06_part_rec:
        db 04h,00h,00h,10h,10h,0B0h,70h         ; BE36

; ---- objB06_hitbox_rec   BE3Dh-BE42h  (파일 07E3Dh, 6바이트)
; 순간이동 블록의 판정 상자 6바이트. {80h = 상자 하나뿐, dy, dx, 높이 10h, 폭 10h, 판정 종류 0}.
; 판정 종류 0은 탄과 플레이어 모두를 판정한다. obj_b_load_hitbox가 +50h~+54h와 +56h에 넣는다.
objB06_hitbox_rec:
        db 80h,00h,00h,10h,10h,00h      ; BE3D

; ---- fill_bank3_end   BE43h-BFFFh  (파일 07E43h, 445바이트)
; 뱅크 3 끝까지의 빈 공간 445바이트 (FFh). 읽는 코드를 찾지 못함.
fill_bank3_end:
        ds 445,0FFh                     ; BE43  뱅크 끝까지 FFh로 채움

; ---- 뱅크 3 끝
