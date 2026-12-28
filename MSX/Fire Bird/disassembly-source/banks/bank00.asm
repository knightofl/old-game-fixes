; =============================================================================================
; 불새 봉황편 (火の鳥 鳳凰編, Konami RC747, MSX2) - 뱅크 0
; ROM 파일 00000h-01FFFh, 실행 창 4000h-5FFFh 고정
; 상주 뱅크. 시작·메인 루프·게임 상태, VDP·입력·뱅크 전환, 타일·팔레트, 맵 스크롤을 맡는다.
;
; 줄 끝 주석: CPU 주소, 설명. RAM 이름은 ram.inc, BIOS·매퍼 이름은 msx.inc에 있다.
; "(추정)"은 코드만으로 확정하지 못한 해석, "(용도 미확인)"은 쓰임을 찾지 못한 것이다.
; =============================================================================================

        include "msx.inc"
        include "ram.inc"

; ---- 다른 뱅크의 루틴 (주소는 실행되는 창 기준, 뱅크 번호는 줄 끝)
menu_cursor_move:                    equ 6007h     ; bank 1
play_area_bgm:                       equ 60AEh     ; bank 1
noop_hook_play_update:               equ 60CFh     ; bank 1
demo_start:                          equ 6333h     ; bank 1
demo_play_update:                    equ 63CBh     ; bank 1
demo_input_step:                     equ 63D9h     ; bank 1
area_change:                         equ 64CBh     ; bank 1
column_wrap_check:                   equ 6506h     ; bank 1
area_info_store:                     equ 65AEh     ; bank 1
area_info_lookup:                    equ 65BDh     ; bank 1
area_from_stage_column:              equ 65F3h     ; bank 1
play_latch_destroy_freeze_requests:  equ 6654h     ; bank 1
boot_logo_setup:                     equ 668Ch     ; bank 1
boot_logo_reveal_step:               equ 66EEh     ; bank 1
noop_hook_area_setup:                equ 679Dh     ; bank 1
enemyA_update_all:                   equ 6819h     ; bank 1
enemyA_update_slots:                 equ 681Ch     ; bank 1
enemy_shot_apply_shapes:             equ 6B18h     ; bank 1
enemyA_apply_shapes:                 equ 6B1Fh     ; bank 1
enemy_shot_sprites_to_sat:           equ 6BD1h     ; bank 1
enemyA_sprites_to_sat:               equ 6BDAh     ; bank 1
rank_update:                         equ 7047h     ; bank 1
autospawn_timers_reset:              equ 72B2h     ; bank 1
spawn_update:                        equ 72EBh     ; bank 1
stage_spawn_init:                    equ 74C2h     ; bank 1
enemyB_update_all:                   equ 7537h     ; bank 1
enemyB_draw_all:                     equ 7601h     ; bank 1
enemy_shot_update_all:               equ 7755h     ; bank 1
area_objects_reset:                  equ 7AD3h     ; bank 1
reset_d413_d439:                     equ 7AEBh     ; bank 1
item_update_all:                     equ 7B13h     ; bank 1
probe_add_player:                    equ 7BFCh     ; bank 1
probe_add_shots:                     equ 7C33h     ; bank 1
collide_enemyB:                      equ 7C5Dh     ; bank 1
player_shots_mark_hit:               equ 7D75h     ; bank 1
collide_enemyA:                      equ 7D94h     ; bank 1
collide_items:                       equ 7E6Fh     ; bank 1
collide_enemy_shots:                 equ 7FD0h     ; bank 1
draw_tile16_icon_on_screen:          equ 818Fh     ; bank 2
state14_key_F4:                      equ 84FAh     ; bank 2
state15_key_F5:                      equ 8555h     ; bank 2
player_update:                       equ 8600h     ; bank 2
player_init_at_current_pos:          equ 8E36h     ; bank 2
player_init_from_restart_point:      equ 8E67h     ; bank 2
equip_reset_on_continue:             equ 8EB4h     ; bank 2
weapon_update:                       equ 8F46h     ; bank 2
player_shots_update_motion:          equ 9162h     ; bank 2
player_shots_release_and_draw:       equ 9368h     ; bank 2
player_upload_sprite_patterns:       equ 93D6h     ; bank 2
snd_request:                         equ 9400h     ; bank 14
snd_tick:                            equ 9497h     ; bank 14
ending_update:                       equ 0AD00h    ; bank 6
boss_update:                         equ 0ADE5h    ; bank 3
password_screen:                     equ 0B3A8h    ; bank 6
kk2_companion_launch:                equ 0B880h    ; bank 9
item_info_screen_update:             equ 0BA4Bh    ; bank 6
message_screen_update:               equ 0BB69h    ; bank 6
powerup_menu_update:                 equ 0BD38h    ; bank 9

; ---- 다른 뱅크의 데이터 (줄 끝이 뱅크 번호)
tbl_area_tile_script_ptr:            equ 6000h     ; bank 4
tbl_area_sprite_list_ptr:            equ 6000h     ; bank 7
map_metatiles_group0:                equ 6000h     ; bank 10
font_main_glyphs:                    equ 6000h     ; bank 13
spriteload_common:                   equ 6030h     ; bank 7
font_sprite_extra_glyphs:            equ 6088h     ; bank 13
font_blank_glyph:                    equ 6158h     ; bank 13
tbl_type_sprite_desc:                equ 6173h     ; bank 7
font_extra_glyphs:                   equ 61B8h     ; bank 13
tilescript_stage_common_a:           equ 61E9h     ; bank 4
tilescript_stage_common_b:           equ 6271h     ; bank 4
tilescript_ending_picture2:          equ 632Ch     ; bank 4
tilescript_ending_picture1:          equ 6371h     ; bank 4
tilescript_message_window:           equ 638Ah     ; bank 4
tilescript_common:                   equ 63A3h     ; bank 4
tilescript_stage_common_c:           equ 63F9h     ; bank 4
tilescript_stage_common_d:           equ 6423h     ; bank 4
tilescript_stage_common_e:           equ 6430h     ; bank 4
tilescript_title_a:                  equ 6443h     ; bank 4
tilescript_title_b:                  equ 6458h     ; bank 4
tilescript_title_logo:               equ 6468h     ; bank 4
map_metatiles_group1:                equ 67B0h     ; bank 10
map_metatiles_group2:                equ 6CE0h     ; bank 10
tbl_weapon_pattern_ptr:              equ 70AEh     ; bank 7
map_metatiles_group3:                equ 70B0h     ; bank 10
map_metatiles_group4:                equ 7560h     ; bank 10
tilemap_title_a:                     equ 7640h     ; bank 13
tilemap_title_b:                     equ 79A0h     ; bank 13
map_metatiles_group5:                equ 7BC0h     ; bank 10
tilemap_logo_hinotori:               equ 7D00h     ; bank 13
tilemap_logo_houou_hen:              equ 7D30h     ; bank 13
map_metatiles_group6_7:              equ 7EB0h     ; bank 10
map_blocks_area00:                   equ 7FC0h     ; bank 10
map_blocks_area01:                   equ 8140h     ; bank 11
map_blocks_area02:                   equ 82C0h     ; bank 11
map_blocks_area03:                   equ 8440h     ; bank 11
map_blocks_area04:                   equ 85C0h     ; bank 11
map_blocks_area05:                   equ 8740h     ; bank 11
map_blocks_area06:                   equ 88C0h     ; bank 11
map_blocks_area07:                   equ 8A40h     ; bank 11
map_blocks_area08:                   equ 8BC0h     ; bank 11
map_blocks_area09:                   equ 8D40h     ; bank 11
map_blocks_area10:                   equ 8EC0h     ; bank 11
map_blocks_area11:                   equ 9040h     ; bank 11
map_blocks_area12:                   equ 91C0h     ; bank 11
map_blocks_area13:                   equ 9340h     ; bank 11
map_blocks_area14:                   equ 94C0h     ; bank 11
map_blocks_area15:                   equ 9640h     ; bank 11
map_blocks_area16:                   equ 97C0h     ; bank 11
map_blocks_area17:                   equ 9940h     ; bank 11
map_blocks_boss_rooms:               equ 9AC0h     ; bank 11
tbl_sound_id_ptr:                    equ 9C49h     ; bank 14
palette_base:                        equ 9D58h     ; bank 5
tbl_palette_group_ptr:               equ 9D77h     ; bank 5
tbl_palette_area_ptr:                equ 9E2Ch     ; bank 5
map_list_stage_areas:                equ 0A42Ch    ; bank 12
map_list_boss_rooms_a:               equ 0A45Fh    ; bank 12
map_list_boss_rooms_b:               equ 0A46Bh    ; bank 12

        org  4000h

; ---- rom_header   4000h-400Fh  (파일 00000h, 16바이트)
; MSX 카트리지 머리. "AB" 표시와 시작 주소만 쓰고 나머지 항목은 0이다. BIOS가 INIT를 불러 게임이 시작된다.
; 형식: https://www.msx.org/wiki/Develop_a_program_in_cartridge_ROM
rom_header:
        db "AB"                         ; 4000  카트리지 표시
        dw cart_init                    ; 4002  INIT: 시작 주소
        dw 0,0,0                        ; 4004  STATEMENT, DEVICE, TEXT: 쓰지 않음
        db 0,0,0,0,0,0                  ; 400A  예약

; ---- game_master_block   4010h-4047h  (파일 00010h, 56바이트)
; 외부 카트리지용 정보 블록. 이 ROM에서 추적한 코드는 읽지 않는다.
; "C", "D"로 시작하는 Konami Game Master 블록으로 본다(추정, references/konami-game-master-header.md). 필드 뜻은 미확인.
game_master_block:
        db "C",0,"D",0                  ; 4010

; 외부 카트리지용 정보 블록(56바이트). 이 ROM에서 확인된 코드 중 여기를 읽는 것은 없다.
; "C","D"를 워드로 적은 코나미 Game Master용 블록으로 보인다(추정). references/konami-game-master-header.md
; 필드의 뜻은 미확인. 잔기·스테이지·사운드 채널의 RAM 주소와 사운드 표(tbl_sound_id_ptr)의 주소가 들어 있다.
        db 03h,00h,15h,00h,00h,00h,00h,04h,00h  ; 4014  값의 뜻 미확인
        dw g_stage_copy                 ; 401D  표시용 스테이지 번호의 주소
        db 00h,00h,06h                  ; 401F
        dw g_rest_bcd                   ; 4022  잔기의 주소
        db 00h,00h                      ; 4024
        dw g_newgame_clear_start        ; 4026  여기부터 4047h까지 워드 17개, 대부분 RAM 주소
        dw g_snd_hold                   ; 4028  사운드 정지 표시의 주소
        dw g_snd_ch0_id                 ; 402A  이어서 채널별 사운드 번호와 시퀀스 포인터의 주소
        dw g_snd_ch1_id                 ; 402C
        dw g_snd_ch2_id                 ; 402E
        dw g_snd_ch0_ptr                ; 4030
        dw 0C014h                       ; 4032
        dw 0C033h                       ; 4034
        dw 0C034h                       ; 4036
        dw 0C053h                       ; 4038
        dw 0C054h                       ; 403A
        dw tbl_sound_id_ptr             ; 403C
        dw g_snd_save_lock              ; 403E
        dw g_snd_fade_next_id           ; 4040
        dw g_snd_ch3_id                 ; 4042
        dw 0C073h                       ; 4044
        dw 0C074h                       ; 4046

; ---- isr_htimi   4048h  (파일 00048h)
; H.TIMI 훅 처리기(cart_init이 설치). 게임의 모든 처리가 이 VBlank 인터럽트 안에서 돈다.
; 다른 카트리지가 발견된 경우(g_other_cart_type이 0이 아님)에만 일시정지·한 프레임 진행 기능을 거친다.
isr_htimi:
        di                              ; 4048
        ld   a,(g_other_cart_type)      ; 4049  다른 슬롯에서 찾은 카트리지 종류 (0 = 없음)
        or   a                          ; 404C
        jp   nz,isr_pause_frame_step    ; 404D  있으면 STOP·";" 키 처리부터

; 프레임 본체: 사운드 드라이버를 한 번 돌리고, 앞 틱이 끝났으면 main_tick을 부른다.
; main_tick이 다음 VBlank까지 끝나지 않아도 사운드와 g_tick_count는 계속 진행된다.
L_4050:
        di                              ; 4050
        ld   hl,g_isr_lock              ; 4051  잠겨 있으면 이번 인터럽트는 아무것도 하지 않는다
        ld   a,(hl)                     ; 4054
        and  a                          ; 4055  0 = 풀림
        jr   nz,L_40A2                  ; 4056  잠김: 바로 복귀
        inc  (hl)                       ; 4058  snd_tick 도중의 재진입을 막는다
        ld   a,001h                     ; 4059  6000h 창 = 뱅크 1 (사본 g_shadow_*는 바꾸지 않음)
        ld   (MAPPER_6000),a            ; 405B
        ld   a,002h                     ; 405E
        ld   (MAPPER_8000),a            ; 4060  뱅크 2. 아래에서 곧 0Eh로 덮인다
        ld   a,003h                     ; 4063
        ld   (MAPPER_A000),a            ; 4065  뱅크 3. 아래에서 곧 0Fh로 덮인다
        di                              ; 4068
        ld   a,00fh                     ; 4069  사운드 자료가 있는 뱅크 15를 A000h에
        ld   (MAPPER_A000),a            ; 406B
        ld   a,00eh                     ; 406E  사운드 드라이버 뱅크 14를 8000h에
        ld   (MAPPER_8000),a            ; 4070
        call snd_tick                   ; 4073  뱅크 14 9497h. 뱅크 14·15가 매핑된 상태로 호출
        di                              ; 4076  snd_tick에서 돌아온 뒤 다시 인터럽트 금지
        ld   a,(g_shadow_bankA000)      ; 4077  끊긴 코드가 쓰던 뱅크 구성을 사본에서 복원
        ld   (MAPPER_A000),a            ; 407A
        ld   a,(g_shadow_bank8000)      ; 407D
        ld   (MAPPER_8000),a            ; 4080  8000h 창
        ld   a,(g_shadow_bank6000)      ; 4083  6000h 창까지 세 창 모두 복원
        ld   (MAPPER_6000),a            ; 4086
        xor  a                          ; 4089
        ld   (g_isr_lock),a             ; 408A  잠금 해제
        ld   hl,g_tick_count            ; 408D  main_tick의 속도 조절용 VBlank 계수
        inc  (hl)                       ; 4090
        ld   hl,g_main_tick_busy        ; 4091  main_tick 재진입 방지 표시
        bit  0,(hl)                     ; 4094  bit0 = 1이면 앞 틱이 아직 실행 중
        jp   nz,L_40A2                  ; 4096  실행 중이면 새 틱을 시작하지 않는다
        inc  (hl)                       ; 4099
        ei                              ; 409A  main_tick 동안 다음 VBlank를 받을 수 있게 허용
        call main_tick                  ; 409B
        xor  a                          ; 409E
        ld   (g_main_tick_busy),a       ; 409F  틱 끝. 다음 인터럽트부터 다시 시작 가능
L_40A2:
        ei                              ; 40A2
        ret                             ; 40A3

; ---- add_hl_a   40A4h  (파일 000A4h)
; HL에 A(0~255)를 더한다.
; 입력: HL, A. 출력: HL. 파괴: A, F. 뱅크 1, 2, 3, 6, 9에서도 부른다.
add_hl_a:
        add  a,l                        ; 40A4
        ld   l,a                        ; 40A5  하위 바이트 합
        ret  nc                         ; 40A6  하위 바이트에서 자리올림이 없으면 끝
        inc  h                          ; 40A7  자리올림을 H에
        ret                             ; 40A8

; ---- add_de_a   40A9h  (파일 000A9h)
; DE에 A(0~255)를 더한다. add_hl_a의 DE판.
; 입력: DE, A. 출력: DE. 파괴: A, F. 뱅크 1, 9에서도 부른다.
add_de_a:
        add  a,e                        ; 40A9
        ld   e,a                        ; 40AA
        ret  nc                         ; 40AB  자리올림이 없으면 끝
        inc  d                          ; 40AC  자리올림을 D에
        ret                             ; 40AD

; ---- jump_inline_table   40AEh  (파일 000AEh)
; call 바로 뒤에 놓인 주소 표에서 A번째 항목으로 점프한다.
; 입력: A = 색인(0부터). BC는 보존한다. 파괴: A, F, DE, HL.
; 복귀 주소를 꺼내 버리므로, 점프한 루틴의 ret은 이 루틴을 부른 쪽의 호출자에게 돌아간다.
jump_inline_table:
        pop  hl                         ; 40AE  복귀 주소 = 표의 시작
        add  a,a                        ; 40AF  항목 하나가 2바이트
        call add_hl_a                   ; 40B0  HL = 표 + 색인 x 2
        ld   e,(hl)                     ; 40B3  처리기 주소를 DE로 읽는다
        inc  hl                         ; 40B4
        ld   d,(hl)                     ; 40B5
        ex   de,hl                      ; 40B6
        jp   (hl)                       ; 40B7  선택한 처리기로 점프

; ---- cart_init   40B8h  (파일 000B8h)
; 카트리지 시작점(INIT). 페이지 2를 같은 슬롯으로 맞추고, RAM을 지우고, H.TIMI 훅을 건다.
; 다른 슬롯에서 종류 2(King Kong 2) 카트리지를 찾으면 boot_companion_kingkong2로 갈라진다.
; BIOS로 돌아가지 않는다. 설치 뒤에는 무한 루프에 머물고 인터럽트가 모든 일을 한다.
cart_init:
        di                              ; 40B8  초기화가 끝날 때까지 인터럽트 금지
        ld   sp,g_stack_top             ; 40B9  스택을 F0F0h에서 아래로 쓴다
        call RSLREG                     ; 40BC  기본 슬롯 레지스터(페이지마다 2비트)
        rrca                            ; 40BF  두 번 돌려 페이지 1의 비트를 bit1-0으로
        rrca                            ; 40C0
        and  003h                       ; 40C1  bit3-2 = 페이지 1(4000h)의 기본 슬롯
        ld   c,a                        ; 40C3
        ld   b,000h                     ; 40C4
        ld   hl,EXPTBL                  ; 40C6  EXPTBL[기본 슬롯]: bit7 = 확장 슬롯 여부
        add  hl,bc                      ; 40C9
        ld   a,(hl)                     ; 40CA
        and  080h                       ; 40CB  확장 표시만 남긴다
        or   c                          ; 40CD  슬롯 ID의 bit7과 기본 슬롯 번호를 합친다
        ld   c,a                        ; 40CE
        inc  hl                         ; 40CF  4바이트 뒤 = SLTTBL의 같은 슬롯 항목
        inc  hl                         ; 40D0
        inc  hl                         ; 40D1
        inc  hl                         ; 40D2
        ld   a,(hl)                     ; 40D3  확장 슬롯 레지스터의 사본
        and  00ch                       ; 40D4  bit3-2 = 페이지 1의 확장 슬롯 번호
        or   c                          ; 40D6  완성된 슬롯 ID
        ld   h,080h                     ; 40D7  H=80h: 페이지 2(8000h~BFFFh)를 고른다
        call ENASLT                     ; 40D9  페이지 2도 이 카트리지의 슬롯으로 바꾼다
        ld   hl,g_ram_start             ; 40DC  C000h~F0EFh를 0으로 지운다
        ld   de,0c001h                  ; 40DF
        ld   bc,030efh                  ; 40E2  스택 바로 아래(F0EFh)까지의 길이
        ld   (hl),000h                  ; 40E5
        ldir                            ; 40E7  첫 바이트의 0을 끝까지 복사한다
        ld   a,003h                     ; 40E9  A000h 창의 기본 뱅크 = 3
        ld   (g_bank_A000),a            ; 40EB
        call map_banks_1_2_C10C         ; 40EE  6000h/8000h/A000h = 뱅크 1/2/3
        call find_companion_cart        ; 40F1  다른 슬롯을 검사해 g_other_cart_type을 정한다
        ld   a,(g_other_cart_type)      ; 40F4
        cp   002h                       ; 40F7  2 = King Kong 2 서명과 일치
        jr   z,boot_companion_kingkong2 ; 40F9  뱅크 9의 전용 시작 경로로
        call map_banks_1_2_C10C         ; 40FB
        call video_init                 ; 40FE  화면 모드와 VDP 초기화
        di                              ; 4101  훅 세 바이트를 쓰는 동안 인터럽트 금지
        ld   a,0c3h                     ; 4102  C3h = JP 명령의 첫 바이트
        ld   (H_TIMI),a                 ; 4104
        ld   hl,isr_htimi               ; 4107  이어서 점프할 주소. H.TIMI = JP isr_htimi
        ld   (H_TIMI+1),hl              ; 410A  훅의 점프 주소를 쓴다
        xor  a                          ; 410D
        ld   (CLIKSW),a                 ; 410E  키 클릭 소리 끄기
        ld   (g_sheet_y_offset_flag),a  ; 4111  그림 시트의 Y 보정 없음
        ei                              ; 4114  여기서부터 인터럽트로 게임이 돌아간다
L_4115:
        jr   L_4115                     ; 4115  여기서 멈춰 있고 모든 처리는 H.TIMI에서 한다

; ---- boot_companion_kingkong2   4117h  (파일 00117h)
; King Kong 2와 함께 꽂혔을 때의 시작 경로. 뱅크 9의 kk2_companion_launch로 넘어가며 돌아오지 않는다.
boot_companion_kingkong2:
        ld   a,001h                     ; 4117  그림 시트의 Y에서 30h를 빼게 한다
        ld   (g_sheet_y_offset_flag),a  ; 4119
        ld   a,009h                     ; 411C  뱅크 9를 A000h에 (사본은 바꾸지 않음)
        ld   (MAPPER_A000),a            ; 411E
        jp   kk2_companion_launch       ; 4121  뱅크 9 B880h

; ---- isr_pause_frame_step   4124h  (파일 00124h)
; 다른 카트리지가 있을 때만 쓰는 일시정지. STOP은 정지와 해제, 정지 중 ";"은 한 프레임 진행이다.
; 정지 중에는 PSG 음량만 0으로 쓰고 끝내므로 사운드도 게임도 진행하지 않는다.
; 일반 F1 일시정지(state10_pause)와는 다른 기능이다.
isr_pause_frame_step:
        ld   a,007h                     ; 4124  키보드 행 7 (bit4 = STOP)
        call SNSMAT                     ; 4126
        cpl                             ; 4129  눌림이 0이므로 뒤집어 눌림 = 1로
        and  010h                       ; 412A  STOP만 남긴다
        ld   b,a                        ; 412C
        ld   a,001h                     ; 412D  행 1 (bit7 = 일본 배열의 ";")
        call SNSMAT                     ; 412F
        cpl                             ; 4132
        and  080h                       ; 4133  ";"만 남긴다
        or   b                          ; 4135  두 키를 합친다: bit4 = STOP, bit7 = ";"
        ld   hl,g_pause_keys_prev       ; 4136  직전 인터럽트 때의 키 상태
        ld   c,(hl)                     ; 4139
        ld   (hl),a                     ; 413A  이번 상태를 저장해 다음 비교에 쓴다
        xor  c                          ; 413B  달라진 비트
        and  (hl)                       ; 413C  그중 지금 눌린 것 = 새로 눌림
        ld   c,a                        ; 413D
        ld   hl,g_pause_flag            ; 413E  현재 정지 중인가
        ld   a,(hl)                     ; 4141
        or   a                          ; 4142
        jr   nz,L_4150                  ; 4143  정지 중이면 아래 L_4150
        bit  4,c                        ; 4145  STOP을 새로 눌렀나
        jp   z,L_4050                   ; 4147  아니면 평소대로 프레임 처리
        ld   (hl),c                     ; 414A  0이 아닌 값(10h 등)으로 정지 표시
        call psg_save_and_mute_volumes  ; 414B  현재 음량을 보관하고 소리를 끈다
        ei                              ; 414E  정지가 시작된 프레임은 처리하지 않고 끝
        ret                             ; 414F

; 정지 중의 키 처리. C = 새로 눌린 키.
L_4150:
        bit  7,c                        ; 4150  ";": 정지 표시는 그대로 두고 한 프레임만 진행
        jp   nz,L_415B                  ; 4152
        bit  4,c                        ; 4155  STOP: 정지 해제
        jr   z,L_4161                   ; 4157  둘 다 아니면 계속 정지
        xor  a                          ; 4159
        ld   (hl),a                     ; 415A  정지 표시를 지운다
L_415B:
        call psg_restore_volumes        ; 415B  보관한 음량을 되돌린 뒤
        jp   L_4050                     ; 415E  프레임을 한 번 처리한다
L_4161:
        call psg_mute_volumes           ; 4161  음소거를 매번 다시 써서 유지한다
        ei                              ; 4164
        ret                             ; 4165

; ---- psg_save_and_mute_volumes   4166h  (파일 00166h)
; PSG 음량 레지스터 R8~R10을 g_psg_vol_save_a/b/c에 보관하고, 아래 psg_mute_volumes로 이어진다.
; 호출: isr_pause_frame_step에서 정지가 시작될 때.
psg_save_and_mute_volumes:
        ld   a,008h                     ; 4166  R8 = 채널 A 음량
        call RDPSG                      ; 4168
        ld   (g_psg_vol_save_a),a       ; 416B
        ld   a,009h                     ; 416E  R9 = 채널 B 음량
        call RDPSG                      ; 4170
        ld   (g_psg_vol_save_b),a       ; 4173
        ld   a,00ah                     ; 4176  R10 = 채널 C 음량
        call RDPSG                      ; 4178
        ld   (g_psg_vol_save_c),a       ; 417B

; ---- psg_mute_volumes   417Eh  (파일 0017Eh)
; PSG R8, R9, R10에 0을 써서 세 채널을 음소거한다.
; WRTPSG가 A를 보존한다고 보고 inc a로 레지스터 번호를 넘긴다.
psg_mute_volumes:
        ld   e,000h                     ; 417E  음량 0
        ld   a,008h                     ; 4180  R8부터
        call WRTPSG                     ; 4182
        ld   e,000h                     ; 4185  WRTPSG 뒤 E를 다시 0으로
        inc  a                          ; 4187  채널 B (R9)
        call WRTPSG                     ; 4188
        ld   e,000h                     ; 418B
        inc  a                          ; 418D  채널 C (R10)
        jp   WRTPSG                     ; 418E

; ---- psg_restore_volumes   4191h  (파일 00191h)
; 보관해 둔 음량을 PSG R8~R10에 되돌린다. 파괴: A, E.
psg_restore_volumes:
        ld   a,(g_psg_vol_save_a)       ; 4191  채널 A
        ld   e,a                        ; 4194
        ld   a,008h                     ; 4195
        call WRTPSG                     ; 4197
        ld   a,(g_psg_vol_save_b)       ; 419A  채널 B
        ld   e,a                        ; 419D
        ld   a,009h                     ; 419E
        call WRTPSG                     ; 41A0
        ld   a,(g_psg_vol_save_c)       ; 41A3  채널 C
        ld   e,a                        ; 41A6
        ld   a,00ah                     ; 41A7
        jp   WRTPSG                     ; 41A9

; ---- sound_request_filtered   41ACh  (파일 001ACh)
; 사운드 A번을 요청한다. 단, 타이틀·데모 중 RETURN으로 소리를 끈 상태면 버린다.
; 입력: A = 사운드 번호. AF, BC, DE, HL 보존(버릴 때는 F가 바뀜). 끝에서 항상 인터럽트를 허용한다.
; g_flags bit6(게임 시작 뒤)이 1이면 음소거 표시와 상관없이 요청한다.
sound_request_filtered:
        di                              ; 41AC  뱅크를 바꾸는 동안 인터럽트 금지
        push hl                         ; 41AD
        ld   hl,g_flags                 ; 41AE
        bit  6,(hl)                     ; 41B1  bit6 = 1: 게임을 시작한 상태
        jp   nz,L_41C3                  ; 41B3  게임 중에는 항상 요청
        ld   hl,g_snd_filter_flags      ; 41B6  mute_attract_sound가 켜는 표시
        bit  0,(hl)                     ; 41B9  bit0 = 음소거 중
        jp   nz,L_41FD                  ; 41BB  음소거 상태면 요청하지 않고 복귀
        jp   L_41C3                     ; 41BE  아래 sound_request의 본체와 합류

; ---- sound_request   41C1h  (파일 001C1h)
; 사운드 A번을 조건 없이 요청한다. 뱅크 14·15를 잠시 매핑해 snd_request를 부르고 되돌린다.
; 입력: A = 사운드 번호. AF, BC, DE, HL 보존. 끝에서 항상 인터럽트를 허용한다.
sound_request:
        di                              ; 41C1  뱅크를 바꾸는 동안 인터럽트 금지
        push hl                         ; 41C2
L_41C3:
        push de                         ; 41C3
        push bc                         ; 41C4
        push af                         ; 41C5
        ld   c,a                        ; 41C6  사운드 번호를 잠시 C에
        ld   a,(g_shadow_bank8000)      ; 41C7  현재 8000h, A000h 창의 뱅크를 보관
        ld   (g_snd_saved_bank8000),a   ; 41CA
        ld   a,(g_shadow_bankA000)      ; 41CD
        ld   (g_snd_saved_bankA000),a   ; 41D0  A000h 창의 원래 뱅크 보관
        ld   a,00eh                     ; 41D3  뱅크 14 = 사운드 드라이버
        ld   (MAPPER_8000),a            ; 41D5
        ld   (g_shadow_bank8000),a      ; 41D8  사본도 바꿔 인터럽트가 이 구성으로 복원하게 한다
        ld   a,00fh                     ; 41DB  뱅크 15 = 사운드 자료
        ld   (MAPPER_A000),a            ; 41DD
        ld   (g_shadow_bankA000),a      ; 41E0
        ld   a,c                        ; 41E3
        call snd_request                ; 41E4  뱅크 14 9400h. A = 사운드 번호
        di                              ; 41E7  snd_request가 돌아온 뒤 다시 금지
        ld   a,(g_snd_saved_bank8000)   ; 41E8  원래 뱅크와 사본을 되돌린다
        ld   (MAPPER_8000),a            ; 41EB
        ld   (g_shadow_bank8000),a      ; 41EE
        ld   a,(g_snd_saved_bankA000)   ; 41F1  A000h 창도 되돌린다
        ld   (MAPPER_A000),a            ; 41F4
        ld   (g_shadow_bankA000),a      ; 41F7
        pop  af                         ; 41FA
        pop  bc                         ; 41FB
        pop  de                         ; 41FC
L_41FD:
        pop  hl                         ; 41FD
        ei                              ; 41FE  부르기 전 상태와 상관없이 인터럽트 허용
        ret                             ; 41FF

; ---- main_tick   4200h  (파일 00200h)
; 한 틱의 처리: 입력을 읽고 g_state가 가리키는 상태 처리기를 부른다.
; VBlank가 한 번만 지났으면 바로 돌아가므로 보통 VBlank 두 번에 한 번 실행된다.
; 호출: isr_htimi(인터럽트 허용 상태, 재진입은 g_main_tick_busy로 막음).
main_tick:
        ld   hl,g_tick_count            ; 4200  지난 실행 뒤로 지나간 VBlank 수
        ld   a,(hl)                     ; 4203
        cp   001h                       ; 4204  1이면 아직 한 번뿐: 다음 VBlank까지 기다림
        ret  z                          ; 4206  이번 VBlank는 쉰다
        ld   (hl),000h                  ; 4207  다시 세기 시작
        ld   a,003h                     ; 4209  A000h 창의 기본 뱅크 3
        ld   (g_bank_A000),a            ; 420B
        call map_banks_1_2_3            ; 420E  뱅크 1, 2, 3을 매핑
        ld   hl,g_flags                 ; 4211  bit0 = 데모 재생 중
        bit  0,(hl)                     ; 4214
        call z,read_input               ; 4216  데모가 아니면 실제 키보드와 조이스틱을 읽는다
        ld   hl,g_flags                 ; 4219
        bit  0,(hl)                     ; 421C
        call nz,demo_input_step         ; 421E  데모면 기록된 입력을 넣는다 (여기서 데모가 끝날 수 있음)
        ld   hl,g_flags                 ; 4221
        bit  0,(hl)                     ; 4224  데모가 계속 중인지 다시 검사
        jr   z,L_4235                   ; 4226  데모가 아니면 건너뛴다
        ld   a,(g_state)                ; 4228  데모 중에 창을 닫으면 상태 5로 돌아오므로
        cp   005h                       ; 422B  5 = 플레이 상태
        jr   nz,L_4235                  ; 422D
        ld   hl,00102h                  ; 422F  L=02h(상태 2), H=01h(단계 1): 데모 상태로 되돌린다
        ld   (g_state),hl               ; 4232  상태 2의 단계 1 (데모 재생)
L_4235:
        ld   hl,g_frame_counter         ; 4235
        inc  (hl)                       ; 4238  틱 계수. 점멸 주기 등에 쓴다
        ld   a,(g_override_ptr_hi)      ; 4239  g_override_ptr의 상위 바이트
        or   a                          ; 423C
        jp   nz,state11_override        ; 423D  0이 아니면 상태 대신 그 주소로 (0이 아닌 값을 쓰는 ROM 코드 없음)
        ld   bc,(g_state)               ; 4240  C = 상태, B = 단계 (한 번에 읽음)
        ld   a,c                        ; 4244
        ld   hl,g_flags                 ; 4245
        bit  0,(hl)                     ; 4248  데모 중이거나
        jr   nz,L_4250                  ; 424A  데모면 상태 번호와 상관없이 state_post를 거친다
        cp   003h                       ; 424C  상태 0~2(부팅, 타이틀, 데모)면
        jr   nc,L_4254                  ; 424E  상태 3 이상은 state_post 없이 분기
L_4250:
        ld   hl,state_post              ; 4250  처리기의 ret이 state_post로 가게 한다
        push hl                         ; 4253  처리기의 복귀 주소로 넣는다
L_4254:
        call jump_inline_table          ; 4254  A = 상태 번호, B = 단계. 처리기는 djnz를 이어 단계를 고른다

; ---- 자료   4257h-427Ch  (파일 00257h, 38바이트)
; g_state로 고르는 상태 처리기 표(19개, 0부터).
; 표에 보이지 않는 뒤쪽: 8 rest_inc, 9 c110_menu, 10 pause, 11 override, 12 엔딩, 13 F2, 14 F4,
; 15 F5, 16 nop, 17 F3, 18 메시지 창.
; 처리기는 B = g_substate를 받는다. B=0은 djnz 사슬을 모두 지나 마지막 블록(준비 단계)에 이른다.
        dw state00_boot_seq             ; 4257  [0] 부팅 로고
        dw state01_title                ; 4259  [1] 타이틀
        dw state02_demo                 ; 425B  [2] 데모
        dw state03_play_start           ; 425D  [3] PLAY START 표시와 새 게임 준비
        dw state04_stage_setup          ; 425F  [4] 스테이지 준비
        dw state05_play                 ; 4261  [5] 플레이
        dw state06_rest_check           ; 4263  [6] 사망 뒤 잔기 확인
        dw state07_game_over            ; 4265  [7] 게임 오버
        dw state08_rest_inc             ; 4267  [8]
        dw state09_c110_menu            ; 4269  [9]
        dw state10_pause                ; 426B  [10]
        dw state11_override             ; 426D  [11]
        dw state12_ending               ; 426F  [12]
        dw state13_key_F2               ; 4271  [13]
        dw state14_key_F4               ; 4273  [14]
        dw state15_key_F5               ; 4275  [15]
        dw state16_nop                  ; 4277  [16]
        dw state17_key_F3               ; 4279  [17]
        dw state18_message              ; 427B  [18]

; ---- state16_nop   427Dh  (파일 0027Dh)
; 상태 16. 아무 일도 하지 않는다. 이 상태 번호를 쓰는 코드는 찾지 못했다.
state16_nop:
        ret                             ; 427D

; ---- state00_boot_seq   427Eh  (파일 0027Eh)
; 상태 0: 부팅 로고. 단계 0 준비 → 1 로고 펼치기 → 2 대기 → 3 어둡게 → 4 타이틀 화면 만들기 → 상태 1.
state00_boot_seq:
        djnz L_4290                     ; 427E  B-1이 0이 아니면 다음 단계 검사 (통과 = 단계 1)
        call sprites_disable            ; 4280  스프라이트를 끈 채로
        call boot_logo_reveal_step      ; 4283  로고를 한 줄씩 더 펼친다
        ld   a,(g_boot_logo_done)       ; 4286  다 펼치면 1
        or   a                          ; 4289
        ret  z                          ; 428A  아직 펼치는 중
        ld   a,068h                     ; 428B  다음 단계의 대기 시간 104틱
        jp   set_timer_next_substate    ; 428D

; 단계 2: 로고를 보여 주며 104틱 기다린다.
L_4290:
        djnz L_429D                     ; 4290  통과 = 단계 2
        ld   hl,g_state_timer           ; 4292
        dec  (hl)                       ; 4295  g_state_timer 감소
        ret  nz                         ; 4296  아직 대기 중
        call palette_fade_begin         ; 4297  현재 팔레트를 읽고 페이드 카운터를 80h로
        jp   next_substate              ; 429A

; 단계 3: 화면을 어둡게 한다.
L_429D:
        djnz L_42AC                     ; 429D  통과 = 단계 3
        call palette_fade_out_2_entries ; 429F  한 번에 색 2개, 틱마다 6개를 어둡게
        call palette_fade_out_2_entries ; 42A2
        call palette_fade_out_2_entries ; 42A5
        ret  nz                         ; 42A8  Z = 페이드 카운터가 0 (마지막 호출의 결과)
        jp   next_substate              ; 42A9

; 단계 4: 타이틀 화면을 만들고 상태 1로 넘어간다.
L_42AC:
        djnz L_42B7                     ; 42AC  통과 = 단계 4
        call title_screen_blank_setup   ; 42AE  화면을 비우고 모든 색을 검게
        call title_screen_build         ; 42B1  타이틀 그림과 글자, 페이드 목표 팔레트 준비
        jp   next_state                 ; 42B4  상태 1 (타이틀)

; 단계 0: 화면을 지우고 로고를 준비한다.
L_42B7:
        call vdp_reset_vscroll          ; 42B7  R#23(세로 스크롤) = 0
        call screen_clear_and_enable    ; 42BA
        call boot_logo_setup            ; 42BD  로고 그림을 페이지 1에 그리고 카운터를 초기화
        jp   next_substate              ; 42C0

; ---- state01_title   42C3h  (파일 002C3h)
; 상태 1: 타이틀. 단계 0 밝게 → 1 대기 → 2 어둡게 → 상태 2(데모).
; 버튼으로 게임을 시작하는 처리는 이 뒤에 실행되는 state_post에 있다.
state01_title:
        djnz L_42D5                     ; 42C3  통과 = 단계 1
        ld   a,(g_frame_counter)        ; 42C5
        and  007h                       ; 42C8  8틱에 한 번만 타이머를 줄인다
        ret  nz                         ; 42CA  8의 배수 틱이 아니면 쉰다
        ld   hl,g_state_timer           ; 42CB
        dec  (hl)                       ; 42CE  대기 시간 감소
        ret  nz                         ; 42CF
        call palette_fade_begin         ; 42D0  시간이 다 되면 어둡게 할 준비
        jr   next_substate              ; 42D3

; 단계 2: 어둡게 한 뒤 데모로 넘어간다.
L_42D5:
        djnz L_42DE                     ; 42D5  통과 = 단계 2
        call palette_fade_out_2_entries ; 42D7  한 틱에 색 2개씩
        ret  nz                         ; 42DA  Z = 페이드 끝
        jp   next_state                 ; 42DB  상태 2 (데모)

; 단계 0: 타이틀을 밝게 하고 곡을 시작한다.
L_42DE:
        call palette_fade_in_2_entries  ; 42DE  목표 팔레트 쪽으로 색 2개씩
        ret  nz                         ; 42E1  아직 밝아지는 중
        ld   a,061h                     ; 42E2  61h = 타이틀 곡
        call sound_request              ; 42E4
        ld   a,01ch                     ; 42E7  대기 28회 x 8틱
        jr   set_timer_next_substate    ; 42E9

; ---- state02_demo   42EBh  (파일 002EBh)
; 상태 2: 데모 재생. 단계 0에서 준비하고 단계 1에서 플레이 갱신을 돌린다.
; 입력은 demo_input_step이 기록에서 넣는다. F1~F5도 기록된 값이며, 실제 입력은 state_post가 따로 본다.
state02_demo:
        djnz L_4339                     ; 42EB  단계 0은 L_4339
        call demo_play_update           ; 42ED  g_player_hp를 7Fh로 채우고 play_update를 부른다
        ld   a,(g_play_active)          ; 42F0  0이면 데모 종료
        or   a                          ; 42F3
        jr   z,L_4323                   ; 42F4  데모를 끝낸다
        ld   a,(g_fkey123_pressed)      ; 42F6  새로 눌린 기능 키: bit0 = F1, bit1 = F2, bit2 = F3
        rra                             ; 42F9  F1을 carry로
        ld   b,00ah                     ; 42FA  상태 10: 일시정지
        jp   c,set_state_from_b         ; 42FC
        rra                             ; 42FF  F2를 carry로
        ld   b,00dh                     ; 4300  F2 → 상태 13: 무기 구입 창
        jp   c,set_state_from_b         ; 4302
        rra                             ; 4305  F3을 carry로
        ld   b,011h                     ; 4306  F3 → 상태 17: 아이템 정보 화면
        jp   c,set_state_from_b         ; 4308
        ld   hl,g_restart_flag          ; 430B  bit7 = 지역 변경 요청
        bit  7,(hl)                     ; 430E
        call nz,area_change             ; 4310  요청이 있으면 지역을 다시 적재
        ld   a,(g_row7_pressed)         ; 4313  새로 눌린 키: bit0 = F4, bit1 = F5
        ld   b,00eh                     ; 4316  F4 → 상태 14: 지역 지도
        rrca                            ; 4318  F4를 carry로
        jp   c,set_state_from_b         ; 4319
        ld   b,00fh                     ; 431C  F5 → 상태 15: 스테이지 지도
        rrca                            ; 431E  F5를 carry로
        ret  nc                         ; 431F  눌린 것이 없으면 계속
        jp   set_state_from_b           ; 4320

; 데모 끝: 소리를 줄이며 끄고 부팅 로고(상태 0)로 돌아간다.
L_4323:
        ld   a,074h                     ; 4323  74h = 네 채널 모두 바로 끝나는 빈 곡 (소리 정지)
        ld   (g_snd_fade_next_id),a     ; 4325  페이드아웃이 끝나면 74h를 재생
        ld   hl,g_flags                 ; 4328
        res  0,(hl)                     ; 432B  데모 표시 해제
L_432D:
        xor  a                          ; 432D  상태 0. return_to_boot_seq도 여기로 온다

; ---- set_state   432Eh  (파일 0032Eh)
; 게임 상태를 A로 바꾼다. 단계 = 0, g_state_timer = 20h.
; 입력: A = 새 상태. 파괴: A(0이 됨), F. 새 처리기는 다음 틱에 불린다. 뱅크 1, 2, 3, 9에서도 부른다.
set_state:
        ld   (g_state),a                ; 432E
        ld   a,020h                     ; 4331  기본 타이머 32틱
        ld   (g_state_timer),a          ; 4333
        jp   L_4399                     ; 4336  단계를 0으로 하고 복귀

; 상태 2 단계 0: 화면을 지우고 다음 데모를 시작한다. 아래로 이어져 단계 1이 된다.
L_4339:
        call screen_clear_and_enable    ; 4339
        xor  a                          ; 433C
        ld   (g_demo_end_wait),a        ; 433D  데모 종료 대기 카운터를 지운다
        call demo_start                 ; 4340  데모 번호에 맞는 지역·무기로 플레이 준비
        ld   a,020h                     ; 4343  타이머 32 (이어지는 코드가 저장)

; ---- set_timer_next_substate   4345h  (파일 00345h)
; g_state_timer = A로 하고 아래 next_substate로 이어진다. 입력: A.
set_timer_next_substate:
        ld   (g_state_timer),a          ; 4345

; ---- next_substate   4348h  (파일 00348h)
; 현재 상태의 단계를 1 올린다. 파괴: HL, F. 뱅크 2, 6, 9에서도 부른다.
next_substate:
        ld   hl,g_substate              ; 4348
        inc  (hl)                       ; 434B
        ret                             ; 434C

; ---- state03_play_start   434Dh  (파일 0034Dh)
; 상태 3: 플레이 시작. 단계 0 곡 요청 → 1 "PLAY START" 점멸 → 2 새 게임 변수 초기화 → 상태 4.
state03_play_start:
        djnz L_4360                     ; 434D  통과 = 단계 1
        ld   hl,g_state_timer           ; 434F
        dec  (hl)                       ; 4352  "PLAY START" 표시 시간
        jr   z,next_substate            ; 4353  20틱이 지나면 단계 2로
        bit  1,(hl)                     ; 4355  타이머 bit1로 2틱마다 켜고 끈다 (ld는 플래그를 바꾸지 않음)
        ld   hl,txt_play_start          ; 4357  "PLAY START" 글자 목록
        jp   z,draw_text_list           ; 435A  bit1 = 0: 글자를 그린다
        jp   erase_text_list            ; 435D  bit1 = 1: 같은 자리를 지운다

; 단계 2: 플레이 화면과 새 게임 변수를 준비한다.
L_4360:
        djnz L_4371                     ; 4360  통과 = 단계 2
        call play_screen_init           ; 4362  화면을 지우고 기본 팔레트 적재
        call vdp_wait_command_end       ; 4365  VDP 명령이 끝날 때까지 대기
        call init_new_game_vars         ; 4368  잔기·점수·지역 등 초기화
        call apply_companion_menu_choices; 436B  동반 메뉴에서 정한 스테이지와 잔기를 덮어쓴다
        jp   next_state                 ; 436E  상태 4

; 단계 0: 이전 곡을 끊고 시작 곡을 요청한다.
L_4371:
        ld   a,074h                     ; 4371  74h = 빈 곡: 재생 중인 소리를 멈춘다
        call sound_request_filtered     ; 4373
        call vdp_wait_command_end       ; 4376
        ld   a,064h                     ; 4379  64h = 플레이 시작 곡
        call sound_request              ; 437B
        ld   a,014h                     ; 437E  "PLAY START"를 20틱 보여 준다
        jp   set_timer_next_substate    ; 4380

; ---- state04_stage_setup   4383h  (파일 00383h)
; 상태 4: 스테이지 준비. 단계 0에서 잔기를 하나 줄이고, 단계 1에서 지역을 적재한 뒤 상태 5로 간다.
state04_stage_setup:
        djnz L_439E                     ; 4383  단계 0은 L_439E
        call play_area_setup            ; 4385  타일·지도·플레이어·적 배치를 준비
        ld   hl,g_play_active           ; 4388
        ld   (hl),001h                  ; 438B  플레이 중 표시
        call sprites_enable             ; 438D  이어서 next_state로 상태 5

; ---- next_state   4390h  (파일 00390h)
; 다음 번호의 상태로 넘어간다. 단계 = 0, 타이머 = 20h. 파괴: A, F, HL.
next_state:
        ld   a,020h                     ; 4390  기본 타이머 32틱
        ld   (g_state_timer),a          ; 4392
        ld   hl,g_state                 ; 4395
        inc  (hl)                       ; 4398  상태 번호 + 1
L_4399:
        xor  a                          ; 4399  set_state도 여기로 와서 단계를 0으로 한다
        ld   (g_substate),a             ; 439A
        ret                             ; 439D

; 상태 4 단계 0: 잔기를 하나 줄이고 화면을 끈다.
L_439E:
        call vdp_apply_vscroll          ; 439E  g_vscroll_px를 VDP R#23에 쓴다
        ld   hl,g_rest_bcd              ; 43A1
        ld   a,(hl)                     ; 43A4
        or   a                          ; 43A5  잔기가 0이면 줄이지 않는다
        jr   z,L_43AC                   ; 43A6
        add  a,099h                     ; 43A8  BCD에서 99h를 더하는 것은 1을 빼는 것과 같다
        daa                             ; 43AA
        ld   (hl),a                     ; 43AB
L_43AC:
        call screen_disable             ; 43AC  단계 1의 적재가 보이지 않게 화면을 끈다
        call sprites_disable            ; 43AF  스프라이트도 끈다
        jp   next_substate              ; 43B2

; ---- state05_play   43B5h  (파일 003B5h)
; 상태 5: 플레이. 한 틱의 플레이를 갱신하고, 끝났는지와 기능 키를 확인한다.
; 키 우선순위: F1, F2, F3, F4, F5. 사망 연출 중에는 기능 키를 무시한다.
; area_change가 상태를 8로 바꿔도 여기로 돌아와 나머지를 계속 실행한다.
state05_play:
        ld   hl,g_restart_flag          ; 43B5  bit7 = 지역 변경 요청
        bit  7,(hl)                     ; 43B8
        call nz,area_change             ; 43BA  스테이지가 달라지면 안에서 상태 8로 바꾼다
        call play_update                ; 43BD  스크롤, 적, 플레이어, 충돌 등 전체 갱신
        ld   a,(g_play_active)          ; 43C0  사망 연출이 끝나면 0이 된다
        or   a                          ; 43C3
        jp   z,next_state               ; 43C4  상태 6: 잔기 확인
        ld   a,(g_player_state)         ; 43C7
        cp   002h                       ; 43CA  2 = 사망 중
        ret  z                          ; 43CC  사망 중에는 기능 키를 받지 않는다
        ld   a,(g_fkey123_pressed)      ; 43CD  새로 눌린 기능 키: bit0 = F1, bit1 = F2, bit2 = F3
        rra                             ; 43D0  F1을 carry로
        ld   b,00ah                     ; 43D1  F1 → 상태 10: 일시정지
        jr   c,set_state_from_b         ; 43D3
        rra                             ; 43D5  F2를 carry로
        ld   b,00dh                     ; 43D6  F2 → 상태 13: 무기 구입 창
        jr   c,set_state_from_b         ; 43D8
        rra                             ; 43DA  F3을 carry로
        ld   b,011h                     ; 43DB  F3 → 상태 17: 아이템 정보 화면
        jr   c,set_state_from_b         ; 43DD
        ld   a,(g_row7_pressed)         ; 43DF  새로 눌린 키: bit0 = F4, bit1 = F5
        ld   b,00eh                     ; 43E2  F4 → 상태 14: 지역 지도
        rrca                            ; 43E4  F4를 carry로
        jr   c,set_state_from_b         ; 43E5
        ld   b,00fh                     ; 43E7  F5 → 상태 15: 스테이지 지도
        rrca                            ; 43E9  F5를 carry로
        jr   c,set_state_from_b         ; 43EA
        ret                             ; 43EC

; ---- set_state_from_b   43EDh  (파일 003EDh)
; 상태를 B로 바꾼다. 입력: B = 새 상태. 단계와 타이머는 set_state가 정한다. 뱅크 2, 6, 9에서도 부른다.
set_state_from_b:
        ld   a,b                        ; 43ED
        jp   set_state                  ; 43EE

; ---- restart_in_next_area_unused   43F1h  (파일 003F1h)
; 다음 번호의 지역에서 다시 시작하도록 요청한다. 호출하는 코드를 찾지 못함(시험용으로 보임, 추정).
restart_in_next_area_unused:
        ld   hl,0001fh                  ; 43F1  지역의 시작 스크롤 위치
        ld   (g_restart_pos),hl         ; 43F4
        ld   hl,g_restart_area          ; 43F7
        inc  (hl)                       ; 43FA  지역 번호 + 1 (범위 검사 없음)
        ld   hl,g_restart_flag          ; 43FB
        set  7,(hl)                     ; 43FE  다음 틱에 area_change가 처리
        ret                             ; 4400

; ---- restart_in_prev_area_unused   4401h  (파일 00401h)
; 이전 번호의 지역에서 다시 시작하도록 요청한다. 호출하는 코드를 찾지 못함(시험용으로 보임, 추정).
restart_in_prev_area_unused:
        ld   hl,0001fh                  ; 4401  지역의 시작 스크롤 위치
        ld   (g_restart_pos),hl         ; 4404
        ld   hl,g_restart_area          ; 4407
        dec  (hl)                       ; 440A  지역 번호 - 1 (0 검사 없음)
        ld   hl,g_restart_flag          ; 440B
        set  7,(hl)                     ; 440E  다음 틱에 area_change가 처리
        ret                             ; 4410

; ---- state06_rest_check   4411h  (파일 00411h)
; 상태 6: 사망 뒤 잔기 확인. 잔기가 남았으면 상태 4(재시작), 0이면 게임 오버(상태 7)로 간다.
; 잔기 보전 치트가 켜져 있으면 1을 더해 상태 4의 감소를 상쇄한다.
; 치트 중 잔기가 99이면 더한 값이 00이 되어 저장은 건너뛰지만 게임 오버로 간다.
state06_rest_check:
        ld   hl,00000h                  ; 4411
        ld   (g_unused_c170),hl         ; 4414  쓰기만 하고 읽는 코드가 없는 워드
        ld   hl,g_rest_bcd              ; 4417  상태 4가 곧 줄일 잔기
        ld   a,(g_cheat_inf_rest)       ; 441A  키워드 NANDANANDANANDA
        or   a                          ; 441D
        ld   a,(hl)                     ; 441E
        jr   z,L_4427                   ; 441F  치트가 꺼져 있으면 그대로 검사 (ld는 플래그를 바꾸지 않음)
        add  a,001h                     ; 4421  BCD로 1을 더한다
        daa                             ; 4423  십진 보정. Z = 99에서 넘침
        jr   z,L_4427                   ; 4424  99 → 00이면 저장하지 않는다
        ld   (hl),a                     ; 4426
L_4427:
        or   a                          ; 4427  A = 잔기
        jr   nz,L_442C                  ; 4428  남아 있으면 재시작
        jr   L_4431                     ; 442A  0: 게임 오버
L_442C:
        ld   a,004h                     ; 442C  상태 4: 잔기를 줄이고 재시작. 컨티뉴도 여기로 온다
        jp   set_state                  ; 442E
L_4431:
        ld   a,06dh                     ; 4431  6Dh = 게임 오버 곡
        call sound_request_filtered     ; 4433
        jp   next_state                 ; 4436  상태 7

; ---- state07_game_over   4439h  (파일 00439h)
; 상태 7: 게임 오버. 단계 0 화면 표시 → 1 컨티뉴 선택 대기 → 2 곡이 끝나면 재시작.
; 선택 시간은 타이머가 아니라 게임 오버 곡의 길이다. 단계 0이 넣는 타이머 78h는 읽지 않는다.
state07_game_over:
        djnz L_4480                     ; 4439  통과 = 단계 1
        ld   a,(g_row7_pressed)         ; 443B
        and  002h                       ; 443E  bit1 = F5가 새로 눌림
        jr   nz,L_4451                  ; 4440  F5: 컨티뉴
        ld   a,(g_snd_ch0_id)           ; 4442  채널 0의 사운드 번호. 곡이 끝나면 0
        or   a                          ; 4445
        ret  nz                         ; 4446  곡이 재생되는 동안 계속 기다린다

; ---- return_to_boot_seq   4447h  (파일 00447h)
; 게임을 끝내고 부팅 로고(상태 0)로 돌아간다.
; 게임 오버 곡이 끝났을 때 위에서 이어지고, 엔딩 단계 표(뱅크 6)의 마지막 항목으로도 불린다.
return_to_boot_seq:
        ld   hl,g_flags                 ; 4447
        ld   a,(hl)                     ; 444A
        and  0bfh                       ; 444B  g_flags bit6(게임 중)을 끈다
        ld   (hl),a                     ; 444D
        jp   L_432D                     ; 444E  상태 0

; 컨티뉴를 골랐다: 잔기를 3으로 하고 점수를 지운 뒤 復活(부활) 그림을 표시한다.
L_4451:
        ld   a,003h                     ; 4451  잔기 3 (상태 4가 1을 줄임)
        ld   (g_rest_bcd),a             ; 4453  BCD 잔기
        xor  a                          ; 4456  A, H, L을 모두 0으로
        ld   h,a                        ; 4457
        ld   l,a                        ; 4458
        ld   (g_extend_counter),hl      ; 4459  추가 잔기용 누적 점수도 0
        ld   (g_score),hl               ; 445C  점수 24비트를 0으로
        ld   (g_score_hi),a             ; 445F
        ld   hl,02020h                  ; 4462  x=20h, y=20h (주소가 아니라 좌표. 아래 상수도 같음)
        ld   bc,0a080h                  ; 4465  폭 A0h, 높이 80h
        ld   d,000h                     ; 4468  페이지 0
        ld   a,0ffh                     ; 446A  색 15 두 픽셀
        call vdp_fill_rect              ; 446C  GAME OVER 글자가 있던 영역을 칠한다
        ld   hl,0c0a0h                  ; 446F  원본 x=C0h, y=A0h (RAM 주소가 아님). 復活(부활) 그림
        ld   de,07060h                  ; 4472  대상 x=70h, y=60h
        ld   a,048h                     ; 4475  원본 페이지 1, 대상 페이지 0, 논리 연산 TIMP(색 0은 투명)
        ld   bc,02010h                  ; 4477  폭 20h, 높이 10h
        call vdp_copy_logical_wrap_dy   ; 447A
        jp   next_substate              ; 447D  단계 2

; 단계 2: 재생 중인 곡이 끝나면 장비를 정리하고 상태 4로 재시작한다.
L_4480:
        djnz L_448C                     ; 4480  통과 = 단계 2
        ld   a,(g_snd_ch0_id)           ; 4482  채널 0의 곡이 끝났는가
        or   a                          ; 4485
        ret  nz                         ; 4486  곡이 끝날 때까지 기다린다
        call equip_reset_on_continue    ; 4487  장비 보존 아이템이 있으면 하나 쓰고 유지, 없으면 초기화
        jr   L_442C                     ; 448A  상태 4

; 단계 0: "GAME OVER"와 "F5 > CONTINUE"를 표시한다.
L_448C:
        call screen_clear_and_enable    ; 448C
        ld   hl,txt_game_over           ; 448F  "GAME  OVER" 글자 목록
        call draw_text_list_scrolled    ; 4492
        call draw_continue_prompt       ; 4495  "F5 > CONTINUE" 안내
        call nop_game_over_hook         ; 4498  빈 루틴
        ld   a,078h                     ; 449B  타이머 78h. 이 상태의 다른 단계는 읽지 않는다
        jp   set_timer_next_substate    ; 449D

; ---- state08_rest_inc   44A0h  (파일 004A0h)
; 상태 8: 스테이지가 바뀔 때 area_change가 고른다. 잔기를 1 늘리고 상태 4로 간다.
; 상태 4가 잔기를 1 줄이므로 결과는 그대로다. 상한 검사가 없어 99이면 00이 된다.
state08_rest_inc:
        ld   hl,g_rest_bcd              ; 44A0
        ld   a,(hl)                     ; 44A3
        add  a,001h                     ; 44A4  BCD 1 증가
        daa                             ; 44A6  십진 보정
        ld   (hl),a                     ; 44A7
        ld   a,004h                     ; 44A8  상태 4
        jp   set_state                  ; 44AA

; ---- state10_pause   44ADh  (파일 004ADh)
; 상태 10: F1 일시정지. 단계 0 창 열기 → 1 키 대기 → 2 닫고 복귀. 1에서 HOME을 누르면 3(암호 화면).
state10_pause:
        ld   a,(g_play_block_flag)      ; 44AD  0이 아닌 값을 쓰는 ROM 코드는 없음
        or   a                          ; 44B0
        ld   a,005h                     ; 44B1  막혀 있으면 상태 5로 되돌린다
        jp   nz,set_state               ; 44B3
        ld   a,b                        ; 44B6  B = 단계
        dec  a                          ; 44B7
        jp   z,L_4552                   ; 44B8  단계 1: 키 대기
        dec  a                          ; 44BB
        jp   z,L_4579                   ; 44BC  단계 2: 창 닫기
        jp   p,L_459F                   ; 44BF  부호 없음 = 단계 3 이상: 암호 화면. 단계 0은 음수라 통과
        call sprites_disable            ; 44C2  창 위에 스프라이트가 겹치지 않게 끈다
        ld   hl,03820h                  ; 44C5  창의 위치 x=38h, y=20h
        ld   a,0cch                     ; 44C8  색 12 두 픽셀 (테두리가 될 색)
        ld   bc,09040h                  ; 44CA  폭 90h, 높이 40h
        call popup_window_open          ; 44CD  가려질 배경을 페이지 1에 보관하고 창을 칠한다
        ld   hl,03a22h                  ; 44D0  창 안쪽 x=3Ah, y=22h (테두리 2픽셀)
        ld   a,(g_vscroll_px)           ; 44D3  세로 스크롤만큼 y를 옮긴다
        add  a,l                        ; 44D6
        ld   l,a                        ; 44D7
        ld   a,0ffh                     ; 44D8  색 15 두 픽셀
        ld   d,000h                     ; 44DA
        ld   bc,08c3ch                  ; 44DC  폭 8Ch, 높이 3Ch
        call vdp_fill_rect_wrap_dy      ; 44DF  화면 아래쪽에서 끊기면 둘로 나눠 칠한다
        ld   hl,txt_pause_screen        ; 44E2  PAUSE, STAGE, REST, SCORE 글자
        call draw_text_list_scrolled    ; 44E5
        ld   hl,(g_score)               ; 44E8  점수 24비트 이진값 = B:HL
        ld   a,(g_score_hi)             ; 44EB
        ld   b,a                        ; 44EE
        call bin24_to_bcd               ; 44EF  결과 BCD = C:D:E
        ld   hl,g_newgame_clear_start   ; 44F2  C155h~C157h를 BCD 임시 자리로 쓴다
        ld   (hl),e                     ; 44F5  최하위 두 자리부터 저장
        inc  hl                         ; 44F6
        ld   (hl),d                     ; 44F7
        inc  hl                         ; 44F8
        ld   (hl),c                     ; 44F9
        ld   de,08050h                  ; 44FA  점수 위치 x=80h, y=50h
        ld   b,003h                     ; 44FD  3바이트 = 6자리. HL은 최상위 바이트
        call draw_bcd_digits            ; 44FF  점수 6자리
        ld   hl,g_rest_bcd              ; 4502  잔기 2자리
        ld   de,09044h                  ; 4505  잔기 위치 x=90h, y=44h
        ld   b,001h                     ; 4508
        call draw_bcd_digits            ; 450A
        ld   a,(g_stage)                ; 450D
        dec  a                          ; 4510  스테이지 1~6 → 색인 0~5
        ld   hl,tbl_pause_icon_by_stage ; 4511  스테이지 이름 그림 번호 표
        call read_word_at_hl_plus_a     ; 4514  A = 표의 바이트 (HL에 들어가는 워드는 쓰지 않음)
        ld   hl,09034h                  ; 4517  그림 위치 x=90h, y=34h
        call draw_tile16_icon_on_screen ; 451A  스테이지 이름 한자(16x16)를 그린다
        call next_substate              ; 451D  단계 1: 키 대기
        ld   a,070h                     ; 4520  70h = 일시정지 곡. snd_request가 원래 곡의 채널을 보관한다
        jp   sound_request_filtered     ; 4522

; ---- txt_pause_screen   4525h-4548h  (파일 00525h, 36바이트)
; 일시정지 창의 글자. draw_text_list_scrolled가 읽는다.
; 형식: x, y, 글자들(0 = 빈칸). FEh = 새 x, y가 이어짐, FFh = 끝.
; 마지막 항목은 x=B0h, y=50h의 "00": 점수는 100점 단위로 저장하고 끝 두 자리는 글자로 붙인다.
txt_pause_screen:
        db 68h,28h                      ; 4525  x=68h, y=28h
        db "PAUSE",0FEh                 ; 4527
        db 58h,38h                      ; 452D  x=58h, y=38h
        db "STAGE",0FEh                 ; 452F
        db 58h,44h                      ; 4535  x=58h, y=44h
        db "REST",0FEh                  ; 4537
        db 48h,50h                      ; 453C  x=48h, y=50h
        db "SCORE",0FEh                 ; 453E
        db 0B0h,50h                     ; 4544  x, y 좌표
        db "00",0FFh                    ; 4546

; ---- tbl_pause_icon_by_stage   4549h-4551h  (파일 00549h, 9바이트)
; 일시정지 창에 그릴 스테이지 이름 그림 번호. 색인 = g_stage-1, state10_pause가 읽어 뱅크 2 818Fh에 넘긴다.
; 스테이지 1~6 = 08h~0Dh: 斬 凶 邪 狂 武 怒 (16x16 그림). 뒤의 3바이트를 읽는 경우는 찾지 못했다.
tbl_pause_icon_by_stage:
        db 08h,09h,0Ah,0Bh,0Ch,0Dh,1Bh,1Bh,01h  ; 4549  斬, 凶, 邪, 狂, 武, 怒, 이후 3바이트는 용도 미확인

; 상태 10 단계 1: 키를 기다린다. HOME이면 암호 화면, 다른 게임 입력이면 창을 닫는다.
L_4552:
        ld   a,008h                     ; 4552  키보드 행 8
        call SNSMAT                     ; 4554  A = 행 8의 상태
        bit  1,a                        ; 4557  bit1 = HOME (0 = 눌림)
        jr   z,L_4563                   ; 4559  HOME: 암호 화면으로
        ld   a,(g_input_pressed)        ; 455B  방향이나 버튼이 새로 눌렸나
        or   a                          ; 455E
        ret  z                          ; 455F  새 입력이 없으면 계속 대기
        jp   next_substate              ; 4560  단계 2: 닫기

; HOME: 일시정지 창을 닫고 단계 3(암호 화면)으로 간다.
L_4563:
        ld   hl,03820h                  ; 4563  창을 열 때와 같은 x, y
        ld   bc,09040h                  ; 4566  같은 폭과 높이
        call popup_window_close         ; 4569  보관한 배경을 되돌린다
        call reload_area_tile_graphics  ; 456C  배경 보관에 쓴 페이지 1의 타일을 다시 적재
        xor  a                          ; 456F
        ld   (g_password_step),a        ; 4570  암호 화면을 첫 단계부터
        ld   hl,g_substate              ; 4573
        ld   (hl),003h                  ; 4576  단계 3
        ret                             ; 4578

; 단계 2: 창을 닫고 상태 5(플레이)로 돌아간다. 곡도 되돌린다.
L_4579:
        ld   a,(g_snd_save_lock)        ; 4579  0이 아니면 시간 정지 곡(4Ch)이 채널을 보관해 둔 상태
        or   a                          ; 457C
        ld   a,001h                     ; 457D  복원 요청 값 (ld는 플래그를 바꾸지 않음)
        jp   z,L_4588                   ; 457F  보관 잠금이 없으면 A=1: 원래 곡을 되살리게 한다
        ld   a,04ch                     ; 4582  잠금 중이면 4Ch를 다시 시작한다
        call sound_request_filtered     ; 4584
        xor  a                          ; 4587  이때는 되살리지 않는다
L_4588:
        ld   (g_snd_resume_req),a       ; 4588  1이면 다음 snd_tick이 보관한 채널을 복원
        ld   hl,03820h                  ; 458B
        ld   bc,09040h                  ; 458E
        call popup_window_close         ; 4591  창을 닫고 배경을 되돌린다
        call sprites_enable             ; 4594  스프라이트를 다시 켠다
        call reload_area_tile_graphics  ; 4597  창이 덮어쓴 페이지 1의 타일을 다시 적재
        ld   b,005h                     ; 459A  상태 5
        jp   set_state_from_b           ; 459C

; 단계 3: 암호 화면. 뱅크 6의 password_screen을 끝날 때까지 매 틱 부른다.
; 끝나면 g_next_state로 갈 곳을 정한다. 0 = 상태 5, 그 밖 = 상태와 단계를 워드로 복사한다.
L_459F:
        ld   a,006h                     ; 459F  뱅크 6을 A000h에
        ld   (g_bank_A000),a            ; 45A1
        call set_bank_A000              ; 45A4
        call password_screen            ; 45A7  뱅크 6 B3A8h
        ld   a,003h                     ; 45AA  기본 뱅크 3으로 되돌린다
        ld   (g_bank_A000),a            ; 45AC
        call set_bank_A000              ; 45AF
        ld   a,(g_password_step)        ; 45B2
        cp   005h                       ; 45B5  5 = 암호 화면 종료
        ret  nz                         ; 45B7  암호 화면이 아직 진행 중
        ld   a,(g_next_state)           ; 45B8  암호나 키워드가 정한 다음 상태
        ld   b,a                        ; 45BB
        cp   005h                       ; 45BC  5 = 상태 암호를 받아들임
        call z,consume_snd_save_lock    ; 45BE  보관 잠금을 풀고, 잠겨 있었으면 B=0
        ld   a,b                        ; 45C1  잠금 해제 결과를 반영한 값
        or   a                          ; 45C2
        jr   nz,L_45D3                  ; 45C3  0이 아니면 원래 곡을 되살리지 않는다
        ld   a,(g_snd_save_lock)        ; 45C5  시간 정지 곡이 재생 중이었나
        or   a                          ; 45C8
        ld   a,001h                     ; 45C9  복원 요청 값 (플래그는 그대로)
        jp   z,L_45D4                   ; 45CB  아니면 A=1: 보관한 곡을 복원
        ld   a,04ch                     ; 45CE  4Ch = 시간 정지 곡을 다시 시작
        call sound_request_filtered     ; 45D0
L_45D3:
        xor  a                          ; 45D3
L_45D4:
        ld   (g_snd_resume_req),a       ; 45D4  다음 snd_tick이 볼 복원 요청
        call sprites_enable             ; 45D7  스프라이트를 다시 켠다
        ld   a,(g_next_state)           ; 45DA  다음 상태가 정해졌는가
        or   a                          ; 45DD
        ld   b,005h                     ; 45DE  상태 5 (플레이)
        jp   z,set_state_from_b         ; 45E0  0이면 플레이로 복귀
        ld   hl,(g_next_state)          ; 45E3  L = 상태, H = 단계
        ld   (g_state),hl               ; 45E6  g_state와 g_substate를 함께 쓴다 (타이머는 그대로)
        ld   hl,00000h                  ; 45E9
        ld   (g_next_state),hl          ; 45EC  요청을 지운다
        ret                             ; 45EF

; ---- consume_snd_save_lock   45F0h  (파일 005F0h)
; 사운드 보관 잠금(g_snd_save_lock)을 푼다. 잠겨 있었으면 B=0, 아니면 B를 그대로 둔다.
; 입력: B. 출력: B. 파괴: A, C, F, HL. 호출: state10_pause(다음 상태가 5일 때).
consume_snd_save_lock:
        ld   c,000h                     ; 45F0
        ld   hl,g_snd_save_lock         ; 45F2
        ld   a,(hl)                     ; 45F5
        ld   (hl),c                     ; 45F6  잠금 해제
        or   a                          ; 45F7  이전 잠금 값을 검사
        ret  z                          ; 45F8  원래 풀려 있었으면 B 유지
        ld   b,000h                     ; 45F9  잠겨 있었음을 0으로 알린다
        ret                             ; 45FB

; ---- state11_override   45FCh  (파일 005FCh)
; 상태 11: g_override_ptr에 든 주소로 점프한다. main_tick은 상위 바이트가 0이 아니면 상태와 상관없이 부른다.
; ROM 안에서 상위 바이트에 0이 아닌 값을 쓰는 코드를 찾지 못했으므로 보통 실행되지 않는다.
state11_override:
        ld   hl,(g_override_ptr)        ; 45FC
        ld   a,h                        ; 45FF
        or   a                          ; 4600
        ret  z                          ; 4601  주소의 상위 바이트가 0이면 하지 않는다
        jp   (hl)                       ; 4602  지정한 처리기로 점프

; ---- state12_ending   4603h  (파일 00603h)
; 상태 12: 엔딩. 단계 0에서 준비하고 단계 1에서 뱅크 6의 ending_update를 매 틱 부른다.
state12_ending:
        djnz L_4621                     ; 4603  단계 0은 L_4621
        ld   hl,g_tick_count            ; 4605  main_tick이 0으로 만든 뒤 다시 센 VBlank 수
        ld   a,(hl)                     ; 4608
        cp   001h                       ; 4609  정확히 1인지 본다
        ret  z                          ; 460B  그 사이 VBlank가 정확히 한 번 지났으면 이번 틱은 쉰다
        ld   (hl),000h                  ; 460C  다시 세기 시작
        ld   a,006h                     ; 460E  뱅크 6을 A000h에
        ld   (g_bank_A000),a            ; 4610
        call set_bank_A000              ; 4613
        call ending_update              ; 4616  뱅크 6 AD00h
        ld   a,003h                     ; 4619  기본 뱅크 3으로 되돌린다
        ld   (g_bank_A000),a            ; 461B
        jp   set_bank_A000              ; 461E

; 단계 0: 글꼴과 공용 타일을 올리고 엔딩 변수를 지운다.
L_4621:
        call load_font_tiles            ; 4621  기본 글꼴
        call load_font_tiles_extra      ; 4624  추가 글꼴 (페이지 1)
        call load_common_tiles          ; 4627  공용 타일
        ld   hl,g_ending_step           ; 462A  엔딩 작업 영역의 시작 CD00h
        ld   bc,00200h                  ; 462D  BC+1바이트를 지운다: CD00h~CF00h
        call mem_clear_bc_plus_1        ; 4630
        ld   a,020h                     ; 4633  객체 A가 스프라이트 32개를 모두 쓸 수 있게
        ld   (g_enemyA_sat_count),a     ; 4635
        xor  a                          ; 4638
        ld   (g_enemy_shot_sat_count),a ; 4639  적 탄에는 배정하지 않는다
        ld   (g_scroll_delta),a         ; 463C  스크롤 정지
        ld   a,046h                     ; 463F  46h = 엔딩 곡 (요청하는 곳은 여기뿐)
        call sound_request_filtered     ; 4641
        jp   next_substate              ; 4644

; ---- state13_key_F2   4647h  (파일 00647h)
; 상태 13: F2 무기 구입 창. 뱅크 9의 powerup_menu_update를 부른다. B = 단계를 그대로 넘긴다.
state13_key_F2:
        ld   a,009h                     ; 4647
        ld   (g_bank_A000),a            ; 4649  A000h 창에 쓸 뱅크 9
        call map_banks_1_2_C10C         ; 464C  뱅크 1, 2, 9를 매핑 (BC 보존)
        call powerup_menu_update        ; 464F  뱅크 9 BD38h
        ld   a,003h                     ; 4652  뱅크 1, 2, 3으로 되돌린다
        ld   (g_bank_A000),a            ; 4654
        jp   map_banks_1_2_C10C         ; 4657  뱅크를 되돌리고 복귀

; ---- state17_key_F3   465Ah  (파일 0065Ah)
; 상태 17: F3 아이템 정보 화면. 뱅크 6의 item_info_screen_update를 부른다. B = 단계를 그대로 넘긴다.
state17_key_F3:
        ld   a,006h                     ; 465A
        ld   (g_bank_A000),a            ; 465C  A000h 창에 쓸 뱅크 6
        call map_banks_1_2_C10C         ; 465F
        call item_info_screen_update    ; 4662  뱅크 6 BA4Bh
        ld   a,003h                     ; 4665  뱅크 1, 2, 3으로 되돌린다
        ld   (g_bank_A000),a            ; 4667
        jp   map_banks_1_2_C10C         ; 466A  뱅크를 되돌리고 복귀

; ---- state18_message   466Dh  (파일 0066Dh)
; 상태 18: 조각상의 메시지 창. 뱅크 6의 message_screen_update를 부른다. B = 단계를 그대로 넘긴다.
state18_message:
        ld   a,006h                     ; 466D
        ld   (g_bank_A000),a            ; 466F  A000h 창에 쓸 뱅크 6
        call map_banks_1_2_C10C         ; 4672
        call message_screen_update      ; 4675  뱅크 6 BB69h
        ld   a,003h                     ; 4678  뱅크 1, 2, 3으로 되돌린다
        ld   (g_bank_A000),a            ; 467A
        jp   map_banks_1_2_C10C         ; 467D  뱅크를 되돌리고 복귀

; ---- state_post   4680h  (파일 00680h)
; 상태 0~2이거나 데모 중일 때 상태 처리기 뒤에 이어 실행된다(main_tick이 주소를 스택에 넣어 둠).
; RETURN = 소리 끄기. 타이틀에서 버튼 = 게임 시작. 그 밖의 상태에서 아무 입력 = 타이틀로.
state_post:
        ld   a,007h                     ; 4680  키보드 행 7
        call SNSMAT                     ; 4682
        bit  7,a                        ; 4685  bit7 = RETURN (0 = 눌림)
        call z,mute_attract_sound       ; 4687  RETURN을 누르고 있으면 소리를 끈다
        call read_joy_and_keys          ; 468A  데모 입력과 별개로 실제 키를 읽는다
        ld   hl,g_attract_input_held    ; 468D  전용 눌림 상태 (C150h = 새로 눌림)
        call update_edge_held           ; 4690  A = 새로 눌린 입력
        or   a                          ; 4693
        ret  z                          ; 4694  새 입력이 없으면 끝
        ld   hl,g_state_timer           ; 4695
        ld   (hl),00ah                  ; 4698  타이틀 대기 타이머를 다시 10으로
        ld   hl,g_state                 ; 469A
        ld   b,(hl)                     ; 469D
        djnz L_46B9                     ; 469E  통과 = 상태 1(타이틀)
        and  030h                       ; 46A0  bit4, 5 = 버튼 A, B
        ret  z                          ; 46A2  방향키만 눌렀으면 시작하지 않는다
        ld   a,040h                     ; 46A3  bit6 = 게임 중, bit0(데모) = 0
        ld   (g_flags),a                ; 46A5  게임 시작 표시
        push hl                         ; 46A8
        call palette_apply_title        ; 46A9  페이드 도중이어도 타이틀 팔레트를 바로 적용
        pop  hl                         ; 46AC
        ld   a,(g_other_cart_type)      ; 46AD  다른 카트리지가 있으면
        or   a                          ; 46B0
        jr   nz,enter_companion_menu    ; 46B1  스테이지와 잔기를 고르는 메뉴로
        ld   (hl),003h                  ; 46B3  상태 3: 플레이 시작
        inc  hl                         ; 46B5
        ld   (hl),000h                  ; 46B6  단계 0
        ret                             ; 46B8

; 타이틀이 아닌 상태(부팅 로고, 데모)에서 입력이 있었다: 데모를 끝내고 타이틀을 바로 보여 준다.
L_46B9:
        push hl                         ; 46B9
        ld   hl,g_flags                 ; 46BA
        bit  0,(hl)                     ; 46BD  데모 중이었나
        jr   z,L_46C6                   ; 46BF  데모가 아니면 페이드 없이
        ld   a,074h                     ; 46C1  74h = 빈 곡. 데모 곡을 서서히 줄여 끝낸다
        ld   (g_snd_fade_next_id),a     ; 46C3
L_46C6:
        res  0,(hl)                     ; 46C6  데모 표시 해제
        pop  hl                         ; 46C8
        ld   (hl),001h                  ; 46C9  상태 1
        inc  hl                         ; 46CB
        ld   (hl),001h                  ; 46CC  단계 1: 밝아지는 과정을 건너뛴다
        ld   hl,g_flags                 ; 46CE
        bit  0,(hl)                     ; 46D1  바로 위 46C6h에서 껐으므로 항상 0
        ld   a,074h                     ; 46D3
        call nz,sound_request_filtered  ; 46D5  따라서 이 호출은 실행되지 않는다
        jp   L_5A3B                     ; 46D8  화면을 끄고 타이틀을 다시 그린다

; ---- mute_attract_sound   46DBh  (파일 006DBh)
; 타이틀·데모의 소리를 끈다. state_post에서 RETURN이 눌려 있을 때 부른다.
; 이후 sound_request_filtered의 요청도 버려진다. 이 표시를 0으로 되돌리는 코드는 부팅 때의 RAM 지우기뿐이다.
; 타이틀 곡(61h)이 재생 중이면 표시만 켜고 곡은 끊지 않는다.
mute_attract_sound:
        ld   a,001h                     ; 46DB
        ld   (g_snd_filter_flags),a     ; 46DD  bit0 = 1: 걸러지는 요청을 버린다
        ld   a,(g_snd_ch0_id)           ; 46E0
        cp   061h                       ; 46E3  61h = 타이틀 곡
        ret  z                          ; 46E5  타이틀 곡은 그대로 둔다
        xor  a                          ; 46E6
        ld   (g_snd_ch0_id),a           ; 46E7  채널 0~2의 사운드 번호를 0으로 = 재생 중지
        ld   (g_snd_ch1_id),a           ; 46EA
        ld   (g_snd_ch2_id),a           ; 46ED
        ld   (g_snd_saved0_id),a        ; 46F0  보관해 둔 채널의 번호도 0으로
        ld   (g_snd_saved1_id),a        ; 46F3
        ld   (g_snd_saved2_id),a        ; 46F6
        ret                             ; 46F9

; ---- apply_companion_menu_choices   46FAh  (파일 006FAh)
; 동반 카트리지 메뉴에서 고른 스테이지와 잔기를 새 게임에 적용한다. 고른 것이 없으면 그냥 돌아간다.
; 이어지는 5FDBh: bit0이면 스테이지(0은 1로, 상한 6), bit1이면 뱅크 1 6000h로 이어져 g_rest_bcd를 쓴다.
; 호출: state03_play_start(새 게임 초기화 바로 뒤).
apply_companion_menu_choices:
        ld   hl,g_menu_selected         ; 46FA
        ld   a,(hl)                     ; 46FD  bit0 = 스테이지 지정, bit1 = 잔기 지정
        or   a                          ; 46FE
        ret  z                          ; 46FF  메뉴를 거치지 않았으면 그대로
        ld   (hl),000h                  ; 4700  한 번만 적용한다
        jp   L_5FDB                     ; 4702  A = 위 비트

; ---- enter_companion_menu   4705h  (파일 00705h)
; 동반 카트리지 메뉴(상태 9)로 들어간다. 스테이지 1, 잔기 3을 기본값으로 둔다.
enter_companion_menu:
        xor  a                          ; 4705
        ld   (g_menu_selected),a        ; 4706  아직 고른 항목 없음
        ld   a,001h                     ; 4709
        ld   (g_menu_stage_bcd),a       ; 470B  스테이지 (BCD)
        ld   (g_menu_stage),a           ; 470E  스테이지 (이진)
        ld   a,003h                     ; 4711  기본 잔기 3
        ld   (g_menu_rest_bcd),a        ; 4713  잔기 (BCD)
        ld   a,009h                     ; 4716  상태 9
        jp   set_state                  ; 4718

; ---- draw_continue_prompt   471Bh  (파일 0071Bh)
; 게임 오버 화면에 "F5 > CONTINUE"를 그린다. 호출: state07_game_over.
draw_continue_prompt:
        ld   hl,txt_continue_prompt     ; 471B
        jp   draw_text_list_scrolled    ; 471E

; ---- txt_continue_prompt   4721h-4734h  (파일 00721h, 20바이트)
; 컨티뉴 안내 글자. draw_text_list_scrolled가 읽는다.
; 형식: x, y, 글자들(0 = 빈칸). FEh = 새 x, y가 이어짐, FFh = 끝.
txt_continue_prompt:
        db 50h,68h                      ; 4721  x=50h, y=68h
        db "F5",0FEh                    ; 4723
        db 64h,68h                      ; 4726  x=64h, y=68h
        db ">",0FEh                     ; 4728
        db 70h,68h                      ; 472A  x=70h, y=68h
        db "CONTINUE",0FFh              ; 472C

; ---- state09_c110_menu   4735h  (파일 00735h)
; 상태 9: 다른 카트리지가 있을 때의 시작 메뉴. 단계 0 그리기 → 1 항목 선택 → 2 숫자 입력 → 0.
; 항목: 0 START GAME, 1 MODIFY STAGE NUMBER, 2 MODIFY PLAYER NUMBER(잔기).
state09_c110_menu:
        djnz L_476D                     ; 4735  통과 = 단계 1
        ld   a,(g_input_pressed)        ; 4737
        and  033h                       ; 473A  bit0 상, bit1 하, bit4·5 버튼
        ret  z                          ; 473C  해당 입력이 없으면 대기
        and  003h                       ; 473D  상/하만 남긴다
        jp   nz,menu_cursor_move        ; 473F  커서를 위아래로 옮긴다
        ld   a,(g_menu_cursor)          ; 4742  버튼을 눌렀다: 커서 위치
        or   a                          ; 4745
        jp   nz,L_4753                  ; 4746  1, 2는 숫자 입력으로
        call companion_menu_clear_window; 4749  0 = START GAME: 메뉴를 지우고
        ld   hl,00003h                  ; 474C  상태 3, 단계 0
        ld   (g_state),hl               ; 474F
        ret                             ; 4752

; 숫자 입력 안내를 띄우고 단계 2로 간다.
L_4753:
        dec  a                          ; 4753  커서 1이면 0이 된다
        jr   z,L_4761                   ; 4754  1 = 스테이지, 2 = 잔기
        ld   hl,0b8b8h                  ; 4756  입력 칸 x=B8h, y=B8h
        ld   (g_menu_input_xy),hl       ; 4759
        call menu_prompt_player_number  ; 475C  "PLAYER NUMBER"와 현재 값
        jr   L_476A                     ; 475F
L_4761:
        ld   hl,0b0b8h                  ; 4761  입력 칸 x=B0h, y=B8h
        ld   (g_menu_input_xy),hl       ; 4764
        call menu_prompt_stage_number   ; 4767  "STAGE NUMBER"와 현재 값
L_476A:
        jp   next_substate              ; 476A

; 단계 2: 숫자 키를 받고 RETURN으로 확정한다.
L_476D:
        djnz L_47A2                     ; 476D  단계 0은 L_47A2
        call read_return_key_edge       ; 476F  NZ = RETURN이 새로 눌림
        jr   nz,L_4777                  ; 4772
        jp   L_5F4F                     ; 4774  아니면 숫자 키를 처리하고 돌아간다

; RETURN: 입력한 값을 저장하고 단계 0으로 돌아가 메뉴를 다시 그린다.
; 4780h는 숫자를 쳤는지 보려는 검사로 보이지만(추정), read_input이 매 틱 RETURN이 든 행 7로 덮어쓴다.
; 그래서 숫자 없이 RETURN만 눌러도 보통 0이 저장된다.
L_4777:
        ld   a,(g_menu_cursor)          ; 4777  1 = 스테이지, 2 = 잔기. 그대로 비트로 쓴다
        ld   b,a                        ; 477A
        ld   hl,g_menu_selected         ; 477B
        or   (hl)                       ; 477E  고른 항목 비트를 더한다
        ld   (hl),a                     ; 477F
        ld   a,(g_row7_held)            ; 4780  행 7의 눌림 상태 (숫자 처리가 FFh를 써 둔 값이기도 함)
        or   a                          ; 4783
        jr   z,L_4798                   ; 4784  0이면 값을 저장하지 않는다
        ld   a,(g_menu_digits_bin)      ; 4786  D = 이진값
        ld   d,a                        ; 4789
        ld   a,(g_menu_digits_bcd)      ; 478A  A = BCD 값
        bit  0,b                        ; 478D  bit0 = 1이면 스테이지
        jr   z,L_479D                   ; 478F  bit0 = 0이면 잔기 쪽
        ld   (g_menu_stage_bcd),a       ; 4791  스테이지 BCD
        ld   a,d                        ; 4794
        ld   (g_menu_stage),a           ; 4795  스테이지 이진값
L_4798:
        xor  a                          ; 4798
        ld   (g_substate),a             ; 4799  단계 0
        ret                             ; 479C
L_479D:
        ld   (g_menu_rest_bcd),a        ; 479D  잔기는 BCD만 저장
        jr   L_4798                     ; 47A0

; 단계 0: 메뉴를 그리고 입력용 변수를 지운다.
L_47A2:
        call companion_menu_draw        ; 47A2
        xor  a                          ; 47A5
        ld   hl,g_digit_keys_held       ; 47A6  C118h부터
        ld   de,g_digit_keys_held_hi    ; 47A9
        ld   bc,0000eh                  ; 47AC  15바이트(C118h~C126h)를 0으로. 커서와 행 7 상태도 포함
        ld   (hl),000h                  ; 47AF  0을 다음 바이트로 계속 복사한다
        ldir                            ; 47B1
        jp   next_substate              ; 47B3

; ---- init_new_game_vars   47B6h  (파일 007B6h)
; 새 게임의 변수를 초기화한다: C155h~F000h를 지우고 잔기, 무기, 지역의 첫 값을 넣는다.
; 파괴: A, F, BC, DE, HL. 호출: state03_play_start와 뱅크 1 demo_start. 아래 init_restart_point로 이어진다.
; 다른 판본(antxiko/Hinotori-disassembly의 대상 ROM)은 여기서 C0F2h도 지우지만 이 ROM은 지우지 않는다.
init_new_game_vars:
        ld   hl,g_newgame_clear_start   ; 47B6
        ld   bc,02eabh                  ; 47B9  C155h + 2EABh = F000h까지
        ld   d,h                        ; 47BC  DE = HL + 1 (겹치는 복사로 채움)
        ld   e,l                        ; 47BD
        inc  e                          ; 47BE
        ld   (hl),000h                  ; 47BF  0을 끝까지 복사한다
        ldir                            ; 47C1
        ld   hl,tbl_new_game_rest       ; 47C3  잔기 03h, C161h = 00h, C162h = 01h
        ld   de,g_rest_bcd              ; 47C6
        ld   bc,00003h                  ; 47C9
        ldir                            ; 47CC  3바이트 복사
        xor  a                          ; 47CE
        ld   (g_weapon),a               ; 47CF  기본 무기
        ld   (g_powerup_currency),a     ; 47D2  구입용 자원 0
        ld   a,007h                     ; 47D5
        ld   (g_unused_c843),a          ; 47D7  쓰기만 하고 읽는 코드가 없음
        ld   a,010h                     ; 47DA  탄의 수명 16
        ld   (g_shot_lifetime),a        ; 47DC
        ld   hl,0ffb4h                  ; 47DF  두 바이트를 함께 쓴다: 지연 1 = B4h, 지연 2 = FFh
        ld   (g_autospawn_delay),hl     ; 47E2
        ld   a,001h                     ; 47E5  동시에 쏠 수 있는 탄 1발
        ld   (g_shot_max),a             ; 47E7
        ld   (g_area),a                 ; 47EA  지역 1에서 시작 (스테이지 1)
        ld   (g_restart_area),a         ; 47ED  재시작 지역도 1

; ---- init_restart_point   47F0h  (파일 007F0h)
; 현재 지역의 스테이지 정보를 저장하고, 재시작 위치와 안전 위치를 지역의 시작점으로 맞춘다.
; 입력: A = 지역 번호. 파괴: A, F, DE, HL. 메뉴에서 스테이지를 고른 경우 5FFAh에서도 부른다.
init_restart_point:
        call area_info_lookup           ; 47F0  D = 스테이지, E = 그룹, A = 열
        call area_info_store            ; 47F3  g_stage, g_area_group, g_column에 저장
        ld   a,080h                     ; 47F6  X와 Y를 모두 80h로
        ld   (g_restart_x),a            ; 47F8
        ld   (g_restart_y),a            ; 47FB
        ld   (g_safe_x),a               ; 47FE  안전 위치도 같은 좌표
        ld   (g_safe_y),a               ; 4801
        xor  a                          ; 4804
        ld   (g_safe_fine),a            ; 4805  스크롤 미세값 0
        ld   hl,0001fh                  ; 4808  시작 스크롤 위치 (타일 행 31)
        ld   (g_restart_pos),hl         ; 480B
        ld   (g_safe_pos),hl            ; 480E
        ret                             ; 4811

; ---- tbl_new_game_rest   4812h-4814h  (파일 00812h, 3바이트)
; 새 게임의 첫 값. init_new_game_vars가 C160h~C162h로 복사한다.
; 순서: 잔기 3(BCD), g_stage_copy 0, C162h = 1(용도 미확인).
tbl_new_game_rest:
        db 03h,00h,01h                  ; 4812  잔기, 표시용 스테이지, C162h

; ---- add_score   4815h  (파일 00815h)
; 점수에 HL을 더한다(이진, 100점 단위). 누적 1000(= 100,000점)마다 잔기를 1 늘린다.
; 입력: HL = 더할 값. 파괴: A, F, DE, HL. 뱅크 1, 2, 3에서 부른다.
; 한 번 부를 때 잔기는 최대 1개 늘고, 남은 누적은 다음 호출로 넘어간다.
add_score:
        push hl                         ; 4815  더할 값은 뒤에서 다시 쓴다
        ld   de,(g_extend_counter)      ; 4816
        add  hl,de                      ; 481A
        ld   (g_extend_counter),hl      ; 481B  추가 잔기용 누적
        ld   de,003e8h                  ; 481E  1000 (표시로는 100,000점)
        or   a                          ; 4821
        sbc  hl,de                      ; 4822  누적 - 1000
        jr   c,L_483B                   ; 4824  1000 미만이면 잔기 처리 생략
        ld   (g_extend_counter),hl      ; 4826  1000을 뺀 나머지를 저장
        ld   a,(g_rest_bcd)             ; 4829
        add  a,001h                     ; 482C  BCD 1 증가
        daa                             ; 482E  십진 보정. Z = 99에서 넘침
        jr   nz,L_4833                  ; 482F
        ld   a,099h                     ; 4831  99에서 넘치면 99로 고정
L_4833:
        ld   (g_rest_bcd),a             ; 4833
        ld   a,036h                     ; 4836  36h = 잔기 증가 효과음 (99여도 난다)
        call sound_request_filtered     ; 4838
L_483B:
        pop  hl                         ; 483B  HL = 더할 값
        or   a                          ; 483C  carry를 지운다 (adc를 쓰기 위해)
        ld   de,(g_score)               ; 483D
        adc  hl,de                      ; 4841  점수 하위 16비트에 더한다
        ld   (g_score),hl               ; 4843
        ret  nc                         ; 4846  넘치지 않으면 끝
        ld   a,(g_score_hi)             ; 4847
        inc  a                          ; 484A  상위 바이트로 자리올림
        ld   (g_score_hi),a             ; 484B
        ret                             ; 484E

; ---- nop_game_over_hook   484Fh  (파일 0084Fh)
; 아무 일도 하지 않는 빈 루틴. 게임 오버 화면에서 컨티뉴 안내 뒤에 불린다.
nop_game_over_hook:
        ret                             ; 484F

; ---- draw_bcd_digits   4850h  (파일 00850h)
; BCD 수를 B바이트(자리 수 = B x 2) 그린다. 앞자리의 0도 그린다.
; 입력: HL = 최상위 바이트(주소를 줄여 가며 읽음), B = 바이트 수, D = x, E = y.
; 출력: D는 다음 글자 위치. 뱅크 1, 6, 9에서도 부른다.
draw_bcd_digits:
        ld   a,(hl)                     ; 4850
        rra                             ; 4851  상위 4비트를 아래로 내린다
        rra                             ; 4852  네 번 돌려 상위 4비트를 옮긴다
        rra                             ; 4853
        rra                             ; 4854
        call draw_digit_advance         ; 4855  앞자리
        ld   a,(hl)                     ; 4858  뒷자리 (상위 4비트는 호출한 쪽에서 버림)
        call draw_digit_advance         ; 4859
        dec  hl                         ; 485C  한 단계 낮은 자리의 바이트
        djnz draw_bcd_digits            ; 485D  남은 바이트 반복
        ret                             ; 485F

; ---- draw_digit_advance   4860h  (파일 00860h)
; 숫자 한 자리를 그리고 x를 8 늘린다. 입력: A의 하위 4비트, D = x, E = y. 출력: D += 8.
draw_digit_advance:
        and  00fh                       ; 4860  하위 4비트만 쓴다
        add  a,030h                     ; 4862  "0"의 문자 코드 30h
        call draw_char_scrolled         ; 4864  세로 스크롤을 더한 위치에 그린다
        ld   a,d                        ; 4867
        add  a,008h                     ; 4868  글자 폭 8픽셀
        ld   d,a                        ; 486A
        ret                             ; 486B

; ---- read_word_table_de   486Ch  (파일 0086Ch)
; DE가 가리키는 워드 표에서 A번째 항목을 읽는다.
; 입력: DE = 표, A = 색인(0~255). 출력: DE = 항목. 파괴: HL, F. 뱅크 1, 2, 3, 6에서 부른다.
read_word_table_de:
        ld   l,a                        ; 486C
        ld   h,000h                     ; 486D  HL = 색인
        add  hl,hl                      ; 486F  16비트로 2배 하므로 색인 80h 이상도 안전
        add  hl,de                      ; 4870  표의 항목 주소
        ld   e,(hl)                     ; 4871  하위 바이트부터 읽는다
        inc  hl                         ; 4872
        ld   d,(hl)                     ; 4873
        ret                             ; 4874

; ---- read_word_table_hl   4875h  (파일 00875h)
; HL이 가리키는 워드 표에서 A번째 항목을 읽는다. 아래로 이어진다.
; 입력: HL = 표, A = 색인. 출력: HL = 항목. 8비트로 2배 하므로 색인은 7Fh까지만 맞다.
read_word_table_hl:
        add  a,a                        ; 4875  항목 하나가 2바이트

; ---- read_word_at_hl_plus_a   4876h  (파일 00876h)
; HL + A에 있는 워드를 읽는다. 입력: HL, A = 바이트 거리. 출력: HL = 워드, A = 하위 바이트.
read_word_at_hl_plus_a:
        call add_hl_a                   ; 4876
        ld   a,(hl)                     ; 4879  하위 바이트
        inc  hl                         ; 487A
        ld   h,(hl)                     ; 487B  상위 바이트
        ld   l,a                        ; 487C
        ret                             ; 487D

; ---- reload_all_tile_graphics   487Eh  (파일 0087Eh)
; 페이지 1의 타일을 전부 다시 적재한다: 공용 타일, 글꼴, 지역 타일. 아래 두 루틴으로 이어진다.
; 부르는 곳: popup_window_close_reload_tiles, 뱅크 2의 상태 14와 15.
reload_all_tile_graphics:
        call load_common_tiles          ; 487E

; ---- reload_font_and_area_tiles   4881h  (파일 00881h)
; 글꼴과 지역 타일을 다시 적재한다. 아래로 이어진다. 메시지 창(뱅크 6)이 닫힐 때도 부른다.
reload_font_and_area_tiles:
        call load_font_tiles_extra      ; 4881
        call load_font_tiles            ; 4884
        call nop_area_load_hook         ; 4887  빈 루틴

; ---- reload_area_tile_graphics   488Ah  (파일 0088Ah)
; 지역 그룹의 타일을 다시 적재한다. 창이 배경을 페이지 1에 보관하며 덮은 타일을 되살리는 데 쓴다.
; 이어지는 L_55D1은 페이지 1의 (0,0) 8x8을 칠하고(색은 A에 남은 값) load_font_tiles(55DCh)로 이어진다.
; 뱅크 6, 9에서도 부른다.
reload_area_tile_graphics:
        call load_group_tile_sets       ; 488A
        call noop_hook_area_setup       ; 488D  빈 루틴 (뱅크 1)
        jp   L_55D1                     ; 4890  빈칸 타일과 기본 글꼴까지 적재

; ---- bin16_to_bcd   4893h  (파일 00893h)
; 16비트 이진수 HL을 BCD로 바꾼다. B=0으로 하고 아래 24비트 변환으로 이어진다.
; 뱅크 1, 6, 9에서 부른다.
bin16_to_bcd:
        ld   b,000h                     ; 4893  상위 8비트를 0으로

; ---- bin24_to_bcd   4895h  (파일 00895h)
; 24비트 이진수 B:HL을 BCD 6자리 C:D:E로 바꾼다. 999,999를 넘는 자리는 버려진다.
; 입력: B:HL. 출력: C:D:E(C가 최상위). 파괴: A, F, B, HL, 보조 레지스터 B'.
; 이진수를 위에서부터 한 비트씩 밀어내며 BCD 쪽을 2배 하고 그 비트를 더한다.
bin24_to_bcd:
        exx                             ; 4895  보조 레지스터로 바꿔 반복 횟수를 둔다
        ld   b,018h                     ; 4896  24비트를 처리 (B' = 반복 횟수)
        exx                             ; 4898
        ld   de,00000h                  ; 4899  결과를 0으로
        ld   c,d                        ; 489C
L_489D:
        add  hl,hl                      ; 489D  이진수를 왼쪽으로 1비트
        ld   a,b                        ; 489E
        adc  a,a                        ; 489F  밀려난 최상위 비트가 carry에 남는다
        ld   b,a                        ; 48A0
        ld   a,e                        ; 48A1
        adc  a,a                        ; 48A2  BCD 값 x 2 + carry
        daa                             ; 48A3  십진 보정. 자리올림은 다음 두 자리로
        ld   e,a                        ; 48A4
        ld   a,d                        ; 48A5
        adc  a,a                        ; 48A6  가운데 두 자리
        daa                             ; 48A7
        ld   d,a                        ; 48A8
        ld   a,c                        ; 48A9
        adc  a,a                        ; 48AA  최상위 두 자리
        daa                             ; 48AB
        ld   c,a                        ; 48AC
        exx                             ; 48AD
        dec  b                          ; 48AE  남은 비트 수
        exx                             ; 48AF
        jr   nz,L_489D                  ; 48B0  exx는 플래그를 바꾸지 않으므로 dec b의 결과
        ret                             ; 48B2

; ---- add_tile_offset_from_xy   48B3h  (파일 008B3h)
; 32칸 폭의 타일 버퍼 HL에 픽셀 좌표의 타일 위치를 더한다: HL += (y/8)*32 + x/8.
; 입력: HL = 버퍼, D = x, E = y. 출력: HL. 파괴: A, F, DE. 호출: copy_tile_rect_to_buffer_ea00.
add_tile_offset_from_xy:
        push hl                         ; 48B3
        ld   a,e                        ; 48B4  스크롤을 더하지 않은 y
        call ring_addr_from_xy          ; 48B5  x는 D로 그대로 넘긴다
        ld   de,02000h                  ; 48B8  E000h + 2000h = 0: 링 버퍼 기준 주소를 없앤다
        add  hl,de                      ; 48BB
        pop  de                         ; 48BC  원래의 버퍼 주소
        add  hl,de                      ; 48BD
        ret                             ; 48BE

; ---- screen_to_ring_addr   48BFh  (파일 008BFh)
; 화면 좌표의 타일이 든 지도 링 버퍼 주소를 구한다. 세로 스크롤을 더하고 아래로 이어진다.
; 입력: D = x, E = 화면 y. 출력: HL = 링 주소. 파괴: A, F, DE. 뱅크 1, 2에서도 부른다.
screen_to_ring_addr:
        ld   a,(g_vscroll_px)           ; 48BF  현재 세로 스크롤
        add  a,e                        ; 48C2  화면 y → 스크롤된 그림의 y (256에서 순환)

; ---- ring_addr_from_xy   48C3h  (파일 008C3h)
; 픽셀 좌표를 링 버퍼 주소로 바꾼다: HL = g_map_ring + (A/8)*32 + D/8.
; 입력: A = y, D = x. 출력: HL. 파괴: A, F, DE.
ring_addr_from_xy:
        rrca                            ; 48C3  y / 8 = 타일 행 0~31
        rrca                            ; 48C4
        rrca                            ; 48C5
        and  01fh                       ; 48C6  회전으로 들어온 비트를 지운다
        ld   h,a                        ; 48C8  H = 행, A = x로 두고 H:A를 3비트 오른쪽으로 민다
        ld   a,d                        ; 48C9
        srl  h                          ; 48CA
        rra                             ; 48CC  H에서 나온 비트가 A의 위로 들어간다
        srl  h                          ; 48CD
        rra                             ; 48CF
        srl  h                          ; 48D0
        rra                             ; 48D2
        ld   l,a                        ; 48D3  L = (행 x 32 + x / 8)의 하위 바이트
        ld   de,g_map_ring              ; 48D4  링 버퍼의 시작 E000h
        add  hl,de                      ; 48D7
        ret                             ; 48D8

; ---- ring_scan_for_attr_bit0   48D9h  (파일 008D9h)
; 시작 타일에서 A바이트 간격으로 B칸을 훑어 속성 bit0(막힘) 타일을 찾는다. 호출하는 코드를 찾지 못함.
; 입력: D = x, E = y, A = 간격(부호 있음), B = 칸 수. 출력: carry = 찾음.
; 못 찾으면 보조 레지스터로 바뀐 채 돌아간다. AND E7h는 400h 크기의 링을 바르게 순환시키지도 못한다.
ring_scan_for_attr_bit0:
        push af                         ; 48D9
        ld   a,b                        ; 48DA
        exx                             ; 48DB
        ld   b,a                        ; 48DC  B' = 칸 수
        exx                             ; 48DD
        call screen_to_ring_addr        ; 48DE  HL = 시작 타일의 링 주소
        pop  af                         ; 48E1
        ld   b,000h                     ; 48E2
        ld   c,a                        ; 48E4  BC = 부호 확장한 간격
        add  a,a                        ; 48E5
        jr   nc,L_48E9                  ; 48E6  bit7 = 0이면 양수
        dec  b                          ; 48E8  음수: 상위 바이트를 FFh로
L_48E9:
        ld   d,0c9h                     ; 48E9  D = C9h: tbl_tile_attr(C900h)의 상위 바이트
        exx                             ; 48EB
L_48EC:
        exx                             ; 48EC
        ld   e,(hl)                     ; 48ED  E = 타일 번호
        ld   a,(de)                     ; 48EE
        rra                             ; 48EF  bit0 = 막힘을 carry로
        ret  c                          ; 48F0  찾으면 carry = 1로 복귀
        add  hl,bc                      ; 48F1  다음 칸으로
        ld   a,h                        ; 48F2
        and  0e7h                       ; 48F3  주소를 버퍼 안으로 되돌리려는 마스크 (bit2가 남아 맞지 않음)
        ld   h,a                        ; 48F5
        exx                             ; 48F6
        djnz L_48EC                     ; 48F7  남은 칸을 반복
        xor  a                          ; 48F9  carry = 0: 찾지 못함
        ret                             ; 48FA

; ---- terrain_solid_at   48FBh  (파일 008FBh)
; 화면 좌표의 지형이 막혀 있는지 검사한다.
; 입력: D = x, E = 화면 y. 출력: carry = 속성 bit0(막힘), A = 타일 번호, D = 속성. 파괴: E, HL.
; 뱅크 2, 3에서 부른다.
terrain_solid_at:
        call screen_to_ring_addr        ; 48FB  HL = 그 자리의 링 버퍼 주소
        ld   e,(hl)                     ; 48FE  타일 번호
        ld   d,0c9h                     ; 48FF  tbl_tile_attr의 상위 바이트. DE = 속성 주소
        ld   a,(de)                     ; 4901  지형 속성
        ld   d,a                        ; 4902  속성 전체도 D로 돌려준다
        rrca                            ; 4903  bit0을 carry로
        ld   a,e                        ; 4904  A = 타일 번호
        ret                             ; 4905

; ---- terrain_shot_block_at   4906h  (파일 00906h)
; 화면 좌표의 지형이 탄을 막는지 검사한다.
; 입력: D = x, E = 화면 y. 출력: carry = 속성 bit2(탄을 막음), A = 타일 번호, D = 속성. 파괴: E, HL.
; 뱅크 1, 2에서 부른다.
terrain_shot_block_at:
        call screen_to_ring_addr        ; 4906  HL = 그 자리의 링 버퍼 주소
        ld   e,(hl)                     ; 4909  타일 번호
        ld   d,0c9h                     ; 490A  D = C9h: tbl_tile_attr의 상위 바이트
        ld   a,(de)                     ; 490C  지형 속성
        ld   d,a                        ; 490D  속성 전체도 D로 돌려준다
        rrca                            ; 490E  세 번 돌려 bit2를 carry로
        rrca                            ; 490F
        rrca                            ; 4910
        ld   a,e                        ; 4911  A = 타일 번호
        ret                             ; 4912

; ---- terrain_attr_at   4913h  (파일 00913h)
; 화면 좌표에 있는 배경 타일의 지형 속성을 읽는다.
; 입력: D = 화면 X, E = 화면 Y. 출력: A = 속성, DE = tbl_tile_attr 안의 주소. 파괴: HL, F
; 속성 값의 예: 00h 땅, 05h 벽, 20h 얕은 곳, 28h 깊은 곳.
; 호출: 뱅크 2(플레이어 이동 등), 뱅크 3
terrain_attr_at:
        call screen_to_ring_addr        ; 4913  HL = 그 좌표의 타일이 든 g_map_ring 주소 (세로 스크롤 반영)
        ld   e,(hl)                     ; 4916  E = 타일 번호 = 속성표의 색인
        ld   d,0c9h                     ; 4917  속성표 tbl_tile_attr(C900h)의 상위 바이트
        ld   a,(de)                     ; 4919  A = 그 타일의 지형 속성
        ret                             ; 491A

; ---- cp_hl_bc   491Bh  (파일 0091Bh)
; HL과 BC를 부호 없는 16비트로 비교한다. 플래그는 cp HL,BC와 같다(carry = HL < BC, zero = 같음).
; 파괴: A. 호출: 뱅크 2 hl_mod_bc
cp_hl_bc:
        ld   a,h                        ; 491B
        cp   b                          ; 491C  상위 바이트부터 비교
        ret  nz                         ; 491D  상위가 다르면 그 결과로 끝
        ld   a,l                        ; 491E
        cp   c                          ; 491F  상위가 같으면 하위 바이트로 결정
        ret                             ; 4920

; ---- cp_hl_de   4921h  (파일 00921h)
; HL과 DE를 부호 없는 16비트로 비교한다. carry = HL < DE, zero = 같음.
; 파괴: A. 호출: 뱅크 2 player_st3_drawn_in
cp_hl_de:
        ld   a,h                        ; 4921
        cp   d                          ; 4922  상위 바이트부터 비교
        ret  nz                         ; 4923  상위가 다르면 그 결과로 끝
        ld   a,l                        ; 4924
        cp   e                          ; 4925  상위가 같으면 하위 바이트로 결정
        ret                             ; 4926

; ---- draw_tile_snapped8_scrolled   4927h  (파일 00927h)
; 타일 A를 8픽셀 격자에 맞춘 자리에 그린다(스크롤 반영). 호출하는 코드를 찾지 못함.
; 입력: A = 타일 번호, D = 화면 X, E = 화면 Y. L_5024가 g_vdp_copy_page의 페이지 인자로 8x8을 복사한다.
draw_tile_snapped8_scrolled:
        ex   af,af'                     ; 4927  타일 번호를 AF'에 보관
        ld   a,(g_vscroll_px)           ; 4928  화면 Y + 세로 스크롤 = VRAM의 Y
        add  a,e                        ; 492B
        and  0f8h                       ; 492C  Y를 8의 배수로 내림
        ld   e,a                        ; 492E
        ld   a,d                        ; 492F
        and  0f8h                       ; 4930  X도 8의 배수로 내림
        ld   d,a                        ; 4932
        ex   af,af'                     ; 4933  A = 타일 번호 복구
        jp   L_5024                     ; 4934  타일 시트에서 8x8 고속 복사(HMMM)

; ---- draw_tile_transparent_scrolled   4937h  (파일 00937h)
; 타일 A를 색 0은 투명하게 두고 화면에 겹쳐 그린다(스크롤 반영).
; 입력: A = 타일 번호, D = 화면 X, E = 화면 Y. BC, HL 보존, E는 스크롤을 더한 값이 된다.
; 호출: draw_tile_rect_scrolled
draw_tile_transparent_scrolled:
        ex   af,af'                     ; 4937  타일 번호를 AF'에 보관
        ld   a,(g_vscroll_px)           ; 4938  화면 Y + 세로 스크롤 = VRAM의 Y (256에서 감김)
        add  a,e                        ; 493B
        ld   e,a                        ; 493C
        ex   af,af'                     ; 493D  A = 타일 번호 복구
        jp   L_5037                     ; 493E  페이지 1 → 0, TIMP 논리 복사(LMMM)

; ---- popup_window_open   4941h  (파일 00941h)
; 화면 위에 창을 연다. 창이 덮을 화면을 페이지 1의 (10h,0)에 저장하고 그 자리를 한 색으로 채운다.
; 입력: H = X, L = 화면 Y, B = 폭, C = 높이, A = 색 바이트(두 픽셀). 아래로 이어진다.
; 호출: 일시정지(44CDh), 뱅크 6 암호 화면, 뱅크 9 무기 구입 창. 모두 색 CCh(색 12)로 부른다.
popup_window_open:
        ld   de,01000h                  ; 4941  저장할 곳: 페이지 1의 X=10h, Y=0

; ---- popup_window_open_at_de   4944h  (파일 00944h)
; popup_window_open과 같지만 저장할 곳을 호출자가 정한다.
; 입력: DE = 페이지 1의 저장 위치(D = X, E = Y), 나머지는 위와 같다.
; g_scroll_freeze(C204h)의 bit1을 켠다. 닫을 때 지우는 것은 다른 바이트 g_scroll_freeze_req(C581h)의 bit1이다.
; C204h는 플레이가 재개되면 play_update가 매 틱 지우고 C581h에서 다시 받는다.
; 호출: 뱅크 6 item_info_screen_update, message_screen_update (둘 다 DE = 1018h)
popup_window_open_at_de:
        push af                         ; 4944  채울 색 보관
        ld   a,(g_scroll_freeze)        ; 4945
        set  1,a                        ; 4948  bit1 = 창이 열려 스크롤 정지
        ld   (g_scroll_freeze),a        ; 494A
        ld   a,(g_vscroll_px)           ; 494D  화면 Y + 세로 스크롤 = VRAM의 Y
        add  a,l                        ; 4950
        ld   l,a                        ; 4951
        push hl                         ; 4952  창 위치와 크기를 채우기용으로 보관
        push bc                         ; 4953
        ld   a,004h                     ; 4954  페이지 인자: 원본 0(화면), 대상 1
        call vdp_copy_rect_wrap_sy      ; 4956  화면을 저장. Y가 255를 넘으면 두 번에 나눔
        pop  bc                         ; 4959  창 위치와 크기 복구
        pop  hl                         ; 495A
        ld   d,000h                     ; 495B  채울 페이지 0
        pop  af                         ; 495D  A = 채울 색
        jp   vdp_fill_rect_wrap_dy      ; 495E  창 자리를 그 색으로 채운다

; ---- fill_rect_scrolled   4961h  (파일 00961h)
; 화면의 사각형을 한 색으로 채운다(스크롤 반영). 저장은 하지 않는다. 창의 안쪽을 칠할 때 쓴다.
; 입력: H = X, L = 화면 Y, B = 폭, C = 높이, A = 색 바이트. 호출: 뱅크 6, 9
fill_rect_scrolled:
        push af                         ; 4961  채울 색 보관
        ld   a,(g_vscroll_px)           ; 4962  화면 Y + 세로 스크롤 = VRAM의 Y
        add  a,l                        ; 4965
        ld   l,a                        ; 4966
        ld   d,000h                     ; 4967  페이지 0
        pop  af                         ; 4969  A = 채울 색
        jp   vdp_fill_rect_wrap_dy      ; 496A  Y가 255를 넘으면 두 번에 나누어 채움

; ---- popup_window_close   496Dh  (파일 0096Dh)
; popup_window_open으로 연 창을 닫고 저장한 화면을 되돌린다.
; 입력: H = X, L = 화면 Y, B = 폭, C = 높이 (열 때와 같은 값).
; 호출: 일시정지 해제(4569h, 4591h), 뱅크 9 무기 구입 창
popup_window_close:
        ld   de,01000h                  ; 496D  저장해 둔 곳: 페이지 1의 X=10h, Y=0
        jr   popup_window_close_from_de ; 4970  저장한 화면을 되돌리는 공통 처리로

; ---- popup_window_close_reload_tiles   4972h  (파일 00972h)
; 창을 닫은 뒤 타일 그림을 모두 다시 올린다.
; 입력은 popup_window_close와 같다. 호출: 뱅크 6 암호 화면을 끝낼 때
popup_window_close_reload_tiles:
        ld   de,01000h                  ; 4972  저장해 둔 곳: 페이지 1의 X=10h, Y=0
        call popup_window_close_from_de ; 4975  창을 닫고 화면 복원
        jp   reload_all_tile_graphics   ; 4978  공통 타일, 글꼴, 지역 타일을 다시 올림

; ---- popup_window_close_from_de   497Bh  (파일 0097Bh)
; 페이지 1에 저장한 화면을 되돌리고 복사가 끝날 때까지 기다린다.
; 입력: HL = 창의 화면 좌표(H = X, L = Y), DE = 페이지 1의 저장 위치, B = 폭, C = 높이
; 호출: 위의 두 루틴, 뱅크 6 (아이템 정보와 메시지 창)
; C581h의 bit1을 지우지만, ROM에서 이 비트를 켜는 코드는 찾지 못했다(여는 쪽은 C204h에 쓴다).
popup_window_close_from_de:
        ex   de,hl                      ; 497B  HL = 저장 위치(원본), DE = 화면 좌표(대상)
        ld   a,(g_vscroll_px)           ; 497C  화면 Y + 세로 스크롤 = VRAM의 Y
        add  a,e                        ; 497F
        ld   e,a                        ; 4980
        ld   a,001h                     ; 4981  페이지 인자: 원본 1, 대상 0
        call vdp_copy_rect_wrap_dy      ; 4983  화면으로 되돌림. Y가 255를 넘으면 두 번에 나눔
        ld   hl,g_scroll_freeze_req     ; 4986
        res  1,(hl)                     ; 4989  스크롤 정지 요청의 bit1 해제
        jp   vdp_wait_command_end       ; 498B  복사가 끝날 때까지 대기

; ---- screen_shake_r18_step   498Eh  (파일 0098Eh)
; 화면 위치 조정 레지스터 R#18을 바꾸어 화면을 흔든다. 호출하는 코드를 찾지 못함.
; 플레이 상태(5)에서 두 프레임에 한 번만 동작한다. g_shake_request는 이름과 달리 횟수를 세지 않는다:
; bit0 = 흔들기 요청. 요청이 있으면 표의 다음 값을 R#18에 쓰고, 없으면 R#18을 0으로 되돌리고 끝낸다.
; g_shake_index는 흔들기 표의 색인(0~5)이다. 두 변수에 요청을 써 넣는 코드도 찾지 못했다.
screen_shake_r18_step:
        ld   a,(g_state)                ; 498E
        cp   005h                       ; 4991  상태 5 = 플레이 중
        ret  nz                         ; 4993  플레이 중이 아니면 끝
        ld   hl,g_shake_request         ; 4994
        ld   a,(hl)                     ; 4997
        or   a                          ; 4998
        ret  z                          ; 4999  요청도 뒤처리도 없으면 끝
        ld   a,(g_play_frame_counter)   ; 499A
        and  001h                       ; 499D  짝수 프레임에만 처리
        ret  nz                         ; 499F
        bit  0,(hl)                     ; 49A0  zero = 새 요청이 없음
        res  0,(hl)                     ; 49A2  요청을 소비 (플래그는 그대로)
        jr   z,L_49BE                   ; 49A4  요청이 없으면 화면 위치를 되돌림
        set  7,(hl)                     ; 49A6  bit7: 다음 처리 때 되돌릴 것이 남았음
        ld   hl,tbl_cyclic_49C4         ; 49A8  R#18에 쓸 값의 순환표
        ld   a,(g_shake_index)          ; 49AB
        ld   e,a                        ; 49AE  현재 색인
        ld   c,001h                     ; 49AF  한 칸씩 전진
        call cyclic_table_next          ; 49B1  A = 표의 값, E = 새 색인
        ld   b,a                        ; 49B4  B = R#18에 쓸 값
        ld   a,e                        ; 49B5
        ld   (g_shake_index),a          ; 49B6  새 색인 저장
L_49B9:
        ld   c,012h                     ; 49B9  R#18: 상위 4비트 세로, 하위 4비트 가로 위치 조정
        jp   WRTVDP                     ; 49BB
L_49BE:
        ld   (hl),000h                  ; 49BE  흔들기 끝
        ld   b,000h                     ; 49C0  R#18 = 0: 화면을 원래 위치로
        jr   L_49B9                     ; 49C2  R#18 쓰기로

; ---- tbl_cyclic_49C4   49C4h-49CAh  (파일 009C4h, 7바이트)
; 화면 흔들기에서 R#18에 차례로 쓰는 값. cyclic_table_next의 형식: 항목 수, 이어서 항목들.
; 상위 니블 = 세로, 하위 니블 = 가로 조정. screen_shake_r18_step(호출자를 찾지 못함)만 읽는다.
tbl_cyclic_49C4:
        db 06h,0E0h,00h,10h,01h,20h,0Fh         ; 49C4  항목 6개: E0h, 00h, 10h, 01h, 20h, 0Fh

; ---- cyclic_table_next   49CBh  (파일 009CBh)
; 순환표의 다음 항목을 읽는다. 색인이 항목 수에 이르면 0으로 돌아간다.
; 입력: HL = 표(첫 바이트 = 항목 수), E = 현재 색인, C = 증가량. 출력: A = 항목, E = 새 색인. 파괴: D, HL, F
; 호출: 49B1h와 뱅크 1 6129h. 두 곳 모두 호출하는 코드를 찾지 못한 루틴 안이므로 실제로 쓰이지 않는 것으로 보인다.
cyclic_table_next:
        ld   d,000h                     ; 49CB  D = 0: 색인의 상위 바이트이자 되돌릴 값
        ld   a,e                        ; 49CD
        add  a,c                        ; 49CE  새 색인 = 현재 색인 + 증가량
        ld   e,a                        ; 49CF
        cp   (hl)                       ; 49D0  항목 수와 비교
        jr   c,L_49D4                   ; 49D1  항목 수보다 작으면 그대로
        ld   e,d                        ; 49D3  끝을 넘으면 색인 0
L_49D4:
        add  hl,de                      ; 49D4
        inc  hl                         ; 49D5  첫 바이트(항목 수)를 건너뜀
        ld   a,(hl)                     ; 49D6  A = 항목 값
        ret                             ; 49D7

; ---- vdp_copy_from_vram   49D8h  (파일 009D8h)
; VRAM에서 RAM으로 BC바이트를 읽는다.
; 입력: HL = VRAM 주소, DE = RAM 주소, BC = 길이(0이면 65536). 출력: DE = RAM 끝 다음, HL = 처음 VRAM 주소
; 파괴: A, BC, AF'. 호출: sprite_script_mirror_record, palette_fade_begin
vdp_copy_from_vram:
        call vdp_set_read_addr          ; 49D8  VDP에 읽기 시작 주소 설정
        call vdp_block_count_setup      ; 49DB  HL = RAM, DE = VRAM, B와 A = 반복 횟수
        ex   af,af'                     ; 49DE  바깥 반복 횟수를 AF'에 보관
        ld   a,(VDP_DR)                 ; 49DF  C = VDP 읽기 데이터 포트 (BIOS 0006h의 값)
        ld   c,a                        ; 49E2
        ex   af,af'                     ; 49E3  A = 바깥 반복 횟수
L_49E4:
        inir                            ; 49E4  B바이트 읽기 (B = 0이면 256바이트)
        dec  a                          ; 49E6  남은 묶음 수
        jr   nz,L_49E4                  ; 49E7
        ex   de,hl                      ; 49E9  HL = VRAM 주소, DE = RAM 끝
        ret                             ; 49EA

; ---- vdp_block_count_setup   49EBh  (파일 009EBh)
; 길이 BC를 otir/inir 이중 반복에 맞는 횟수로 바꾸고 DE와 HL을 맞바꾼다.
; 출력: B = 첫 묶음의 바이트 수(0 = 256), A = 묶음 수. 파괴: F
; 호출: vdp_copy_from_vram, vdp_copy_to_vram
vdp_block_count_setup:
        ex   de,hl                      ; 49EB  전송용으로 HL = RAM 쪽, DE = VRAM 쪽
        ld   a,c                        ; 49EC  zero = 길이의 하위 바이트가 0
        or   a                          ; 49ED
        ld   a,b                        ; 49EE  A = 길이의 상위 바이트 (256바이트 묶음 수)
        ld   b,c                        ; 49EF  B = 첫 묶음의 바이트 수. 플래그는 그대로
        ret  z                          ; 49F0  나머지가 없으면 상위 바이트가 곧 묶음 수
        inc  a                          ; 49F1  나머지 묶음 하나를 더함
        ret                             ; 49F2

; ---- vdp_copy_to_vram   49F3h  (파일 009F3h)
; RAM이나 ROM에서 VRAM으로 BC바이트를 쓴다.
; 입력: HL = 원본, DE = VRAM 주소, BC = 길이(0이면 65536). 출력: HL = 원본 끝 다음, DE = 처음 VRAM 주소
; 파괴: A, BC, AF'. 호출: 뱅크 0의 스프라이트·타일 전송, 뱅크 2
vdp_copy_to_vram:
        ex   de,hl                      ; 49F3  HL = VRAM 주소, DE = 원본
        call vdp_set_write_addr         ; 49F4  VDP에 쓰기 시작 주소 설정
        call vdp_block_count_setup      ; 49F7  HL = 원본, DE = VRAM, B와 A = 반복 횟수
        ex   af,af'                     ; 49FA  바깥 반복 횟수를 AF'에 보관
        ld   a,(VDP_DW)                 ; 49FB  C = VDP 쓰기 데이터 포트 (BIOS 0007h의 값)
        ld   c,a                        ; 49FE
        ex   af,af'                     ; 49FF  A = 바깥 반복 횟수
L_4A00:
        otir                            ; 4A00  B바이트 쓰기 (B = 0이면 256바이트)
        dec  a                          ; 4A02  남은 묶음 수
        jr   nz,L_4A00                  ; 4A03
        ret                             ; 4A05

; ---- vdp_fill   4A06h  (파일 00A06h)
; VRAM의 연속 영역을 한 값으로 채운다.
; 입력: HL = VRAM 주소, BC = 길이(0이면 65536), A = 값. DE, HL, A 보존. 파괴: BC, F
; 호출: hide_all_sprites, clear_vram_f300_block
vdp_fill:
        push de                         ; 4A06
        push af                         ; 4A07  채울 값 보관
        call vdp_set_write_addr         ; 4A08  VDP에 쓰기 시작 주소 설정
        ld   d,c                        ; 4A0B  D = 안쪽 반복 횟수 (0이면 256)
        ld   a,c                        ; 4A0C
        or   a                          ; 4A0D  길이의 하위 바이트가 0인가
        jr   z,L_4A11                   ; 4A0E  0이면 상위 바이트가 곧 묶음 수
        inc  b                          ; 4A10  나머지 묶음 하나를 더함
L_4A11:
        ld   a,(VDP_DW)                 ; 4A11  C = VDP 쓰기 데이터 포트
        ld   c,a                        ; 4A14
        pop  af                         ; 4A15  A = 채울 값
L_4A16:
        out  (c),a                      ; 4A16  한 바이트 쓰기. VRAM 주소는 VDP가 증가시킴
        dec  d                          ; 4A18  안쪽 반복: 묶음 안의 바이트
        jr   nz,L_4A16                  ; 4A19
        djnz L_4A16                     ; 4A1B  바깥 반복: 묶음 수
        pop  de                         ; 4A1D
        ret                             ; 4A1E

; ---- vdp_read_vram_byte   4A1Fh  (파일 00A1Fh)
; VRAM 한 바이트를 읽는다. 입력: HL = VRAM 주소. 출력: A. BC 보존
; 호출하는 코드를 찾지 못함.
vdp_read_vram_byte:
        push bc                         ; 4A1F
        call vdp_set_read_addr          ; 4A20  VDP에 읽기 주소 설정
        ld   a,(VDP_DR)                 ; 4A23  C = VDP 읽기 데이터 포트
        ld   c,a                        ; 4A26
        in   a,(c)                      ; 4A27  A = 읽은 바이트
        pop  bc                         ; 4A29
        ret                             ; 4A2A

; ---- vdp_write_vram_byte   4A2Bh  (파일 00A2Bh)
; VRAM 한 바이트를 쓴다. 입력: HL = VRAM 주소, A = 값. AF, BC 보존
; 호출하는 코드를 찾지 못함.
vdp_write_vram_byte:
        push bc                         ; 4A2B
        push af                         ; 4A2C  쓸 값 보관
        call vdp_set_write_addr         ; 4A2D  VDP에 쓰기 주소 설정
        ld   a,(VDP_DW)                 ; 4A30  C = VDP 쓰기 데이터 포트
        ld   c,a                        ; 4A33
        pop  af                         ; 4A34
        out  (c),a                      ; 4A35  한 바이트 쓰기
        pop  bc                         ; 4A37
        ret                             ; 4A38

; ---- vdp_set_write_addr   4A39h  (파일 00A39h)
; VDP의 VRAM 쓰기 시작 주소를 정한다. 입력: HL = VRAM 주소(페이지 0과 1, 64KB). 파괴: A, F
; 끝에서 항상 인터럽트를 켠다. 호출자가 di를 해 두었어도 풀린다.
vdp_set_write_addr:
        push bc                         ; 4A39
        ld   a,(VDP_DW)                 ; 4A3A  C = VDP 제어 포트(포트 #1) = 데이터 포트 + 1
        inc  a                          ; 4A3D
        ld   c,a                        ; 4A3E
        ld   a,h                        ; 4A3F  주소의 bit15-14를
        rlca                            ; 4A40
        rlca                            ; 4A41  bit1-0으로 옮긴다
        and  003h                       ; 4A42  R#14에 쓸 값 (주소의 bit16은 항상 0)
        di                              ; 4A44  두 바이트씩 쓰는 사이에 인터럽트가 끼지 않게 함
        out  (c),a                      ; 4A45
        ld   a,08eh                     ; 4A47  80h + 14: R#14(VRAM 주소 상위)에 쓰기
        out  (c),a                      ; 4A49
        ld   a,l                        ; 4A4B  주소의 bit7-0
        out  (c),a                      ; 4A4C
        ld   a,h                        ; 4A4E
        and  03fh                       ; 4A4F  주소의 bit13-8만 남김
        or   040h                       ; 4A51  bit6 = 1: 쓰기용 주소
        out  (c),a                      ; 4A53
        pop  bc                         ; 4A55
        ei                              ; 4A56
        ret                             ; 4A57

; ---- vdp_set_read_addr   4A58h  (파일 00A58h)
; VDP의 VRAM 읽기 시작 주소를 정한다. vdp_set_write_addr과 같고 마지막 바이트의 bit6만 0이다.
; 입력: HL = VRAM 주소. 파괴: A, F. 끝에서 항상 인터럽트를 켠다.
vdp_set_read_addr:
        push bc                         ; 4A58
        ld   a,(VDP_DW)                 ; 4A59  C = VDP 제어 포트(포트 #1)
        inc  a                          ; 4A5C
        ld   c,a                        ; 4A5D
        ld   a,h                        ; 4A5E  주소의 bit15-14를
        rlca                            ; 4A5F
        rlca                            ; 4A60  bit1-0으로 옮긴다
        and  003h                       ; 4A61  R#14에 쓸 값
        di                              ; 4A63  두 바이트씩 쓰는 사이에 인터럽트가 끼지 않게 함
        out  (c),a                      ; 4A64
        ld   a,08eh                     ; 4A66  80h + 14: R#14에 쓰기
        out  (c),a                      ; 4A68
        ld   a,l                        ; 4A6A  주소의 bit7-0
        out  (c),a                      ; 4A6B
        ld   a,h                        ; 4A6D
        and  03fh                       ; 4A6E  주소의 bit13-8. bit6 = 0: 읽기용 주소
        out  (c),a                      ; 4A70
        pop  bc                         ; 4A72
        ei                              ; 4A73
        ret                             ; 4A74

; BIOS를 거치지 않고 VDP 레지스터에 쓴다. 입력: C = 레지스터 번호, B = 값. 파괴: AF, C, AF'
; BIOS의 레지스터 사본은 고치지 않는다. 호출: vdp_apply_vscroll
L_4A75:
        ld   a,c                        ; 4A75
        ex   af,af'                     ; 4A76  레지스터 번호를 AF'에 보관
        ld   a,(VDP_DW)                 ; 4A77  C = VDP 제어 포트(포트 #1)
        inc  a                          ; 4A7A
        ld   c,a                        ; 4A7B
        ld   a,b                        ; 4A7C  먼저 값을 쓴다
        di                              ; 4A7D
        out  (c),a                      ; 4A7E
        ex   af,af'                     ; 4A80
        or   080h                       ; 4A81  bit7 = 1: 레지스터 쓰기 명령
        ei                              ; 4A83  ei는 다음 명령 뒤에 효력이 생기므로 아래 out까지 보호됨
        out  (c),a                      ; 4A84  이어서 레지스터 번호를 쓴다
        ret                             ; 4A86

; RLE 자료의 명령 80h: 이어지는 두 바이트를 새 VRAM 주소로 읽고 풀기를 계속한다.
L_4A87:
        ex   de,hl                      ; 4A87  HL = 압축 자료
        ld   e,(hl)                     ; 4A88  새 VRAM 주소의 하위 바이트
        inc  hl                         ; 4A89
        ld   d,(hl)                     ; 4A8A  새 VRAM 주소의 상위 바이트
        inc  hl                         ; 4A8B
        ex   de,hl                      ; 4A8C  HL = 새 VRAM 주소, DE = 다음 자료

; ---- rle_unpack_to_vram   4A8Dh  (파일 00A8Dh)
; RLE로 압축된 자료를 VRAM에 바로 푼다. 입력: DE = 압축 자료, HL = VRAM 주소. 파괴: AF, BC, DE, HL
; 형식: 00h 끝 / 01h~7Fh n, 값: 값을 n번 / 80h 하위, 상위: 새 VRAM 주소 / 81h~FFh: 뒤의 (n-80h)바이트를 그대로
; 호출: sprite_script_rle_record, 타입별 스프라이트 적재(56C7h)
rle_unpack_to_vram:
        call vdp_set_write_addr         ; 4A8D  VDP에 쓰기 시작 주소 설정
        ld   a,(VDP_DW)                 ; 4A90  C = VDP 쓰기 데이터 포트
        ld   c,a                        ; 4A93
L_4A94:
        ld   a,(de)                     ; 4A94  다음 명령 바이트
        and  a                          ; 4A95
        ret  z                          ; 4A96  00h = 끝
        inc  de                         ; 4A97
        ld   b,a                        ; 4A98  B = 명령 바이트 (반복이면 곧 횟수)
        and  07fh                       ; 4A99  bit7을 뺀 횟수
        cp   b                          ; 4A9B  같으면 bit7 = 0, 곧 반복 명령
        jr   z,L_4AA8                   ; 4A9C  01h~7Fh: 반복
        and  a                          ; 4A9E
        jr   z,L_4A87                   ; 4A9F  80h: 새 VRAM 주소
        ex   de,hl                      ; 4AA1  HL = 압축 자료 (otir용)
        ld   b,a                        ; 4AA2  그대로 복사할 바이트 수
        otir                            ; 4AA3  자료를 VRAM으로 그대로 복사
        ex   de,hl                      ; 4AA5  DE = 다음 자료
        jr   L_4A94                     ; 4AA6  다음 명령으로
L_4AA8:
        ld   a,(de)                     ; 4AA8  반복할 값
        inc  de                         ; 4AA9
L_4AAA:
        out  (c),a                      ; 4AAA  같은 값을 B번 쓰기
        djnz L_4AAA                     ; 4AAC  횟수만큼 반복
        jr   L_4A94                     ; 4AAE  다음 명령으로

; ---- sprite_script_run   4AB0h  (파일 00AB0h)
; 스프라이트 패턴을 올리는 스크립트를 끝까지 실행한다. 입력: HL = 스크립트
; 기록의 첫 바이트가 종류다. 00h: RLE {원본, VRAM} / 01h: 좌우 반전 {VRAM 원본, 패턴 수(1바이트), VRAM 대상}
; 02h~FEh: 그대로 복사 {원본, 길이, VRAM} / FFh: 끝. 따로 적지 않은 필드는 2바이트다.
; 호출: sprite_script_run_banked, load_area_sprite_patterns (뱅크 7~9를 매핑한 상태)
sprite_script_run:
        ld   a,(hl)                     ; 4AB0  기록의 종류
        inc  hl                         ; 4AB1
        inc  a                          ; 4AB2  FFh이면 0이 됨
        ret  z                          ; 4AB3  FFh = 스크립트 끝
        dec  a                          ; 4AB4
        or   a                          ; 4AB5
        jr   z,L_4AC0                   ; 4AB6  종류 0: RLE
        dec  a                          ; 4AB8
        jr   z,L_4AC5                   ; 4AB9  종류 1: 좌우 반전
        call sprite_script_raw_record   ; 4ABB  종류 2 이상: 그대로 복사
        jr   sprite_script_run          ; 4ABE  다음 기록으로
L_4AC0:
        call sprite_script_rle_record   ; 4AC0  압축된 패턴을 VRAM에 푼다
        jr   sprite_script_run          ; 4AC3  다음 기록으로
L_4AC5:
        call sprite_script_mirror_record; 4AC5  이미 올린 패턴을 뒤집어 다른 곳에 쓴다
        jr   sprite_script_run          ; 4AC8  다음 기록으로

; ---- sprite_script_rle_record   4ACAh  (파일 00ACAh)
; 스크립트 종류 0: 압축된 패턴을 VRAM에 푼다. 형식: 원본 주소, VRAM 주소 (각 2바이트)
; 입력: HL = 종류 다음 바이트. 출력: HL = 다음 기록
sprite_script_rle_record:
        ld   e,(hl)                     ; 4ACA  DE = 압축 자료 주소
        inc  hl                         ; 4ACB
        ld   d,(hl)                     ; 4ACC
        inc  hl                         ; 4ACD
        ld   a,(hl)                     ; 4ACE  VRAM 주소의 하위 바이트
        inc  hl                         ; 4ACF
        ld   b,(hl)                     ; 4AD0  VRAM 주소의 상위 바이트
        inc  hl                         ; 4AD1
        push hl                         ; 4AD2  다음 기록의 위치 보관
        ld   l,a                        ; 4AD3
        ld   h,b                        ; 4AD4  HL = VRAM 주소
        call rle_unpack_to_vram         ; 4AD5  압축 풀기
        pop  hl                         ; 4AD8
        ret                             ; 4AD9

; ---- sprite_script_mirror_record   4ADAh  (파일 00ADAh)
; 스크립트 종류 1: VRAM에 있는 16x16 패턴 n개를 좌우로 뒤집어 다른 VRAM 주소에 쓴다.
; 형식: VRAM 원본(2바이트), 패턴 수 n(1바이트), VRAM 대상(2바이트). 입력: HL. 출력: HL = 다음 기록
; 작업 영역은 E800h(원본)와 EC00h(결과). EC00h는 암호 화면의 g_password_values와 같은 주소를 빌려 쓴다.
; 두 영역의 간격이 400h이므로 n은 20h까지 안전하다.
sprite_script_mirror_record:
        ld   e,(hl)                     ; 4ADA  DE = VRAM 원본 주소
        inc  hl                         ; 4ADB
        ld   d,(hl)                     ; 4ADC
        inc  hl                         ; 4ADD
        ld   a,(hl)                     ; 4ADE  A = 패턴 수 n
        inc  hl                         ; 4ADF
        push hl                         ; 4AE0  스크립트 위치(대상 주소 필드) 보관
        ld   l,a                        ; 4AE1  n x 20h = 바이트 수 (16x16 패턴 하나가 20h바이트)
        ld   h,000h                     ; 4AE2
        add  hl,hl                      ; 4AE4
        add  hl,hl                      ; 4AE5
        add  hl,hl                      ; 4AE6
        add  hl,hl                      ; 4AE7
        add  hl,hl                      ; 4AE8
        ld   c,l                        ; 4AE9  BC = 바이트 수
        ld   b,h                        ; 4AEA
        ex   de,hl                      ; 4AEB  HL = VRAM 원본 주소
        push bc                         ; 4AEC  바이트 수 보관
        push af                         ; 4AED  패턴 수 보관
        ld   de,g_scratch               ; 4AEE  읽어 올 RAM 버퍼 E800h
        call vdp_copy_from_vram         ; 4AF1  VRAM에서 패턴을 읽어 온다
        pop  af                         ; 4AF4  A = 패턴 수
        call sprite_mirror_16x16        ; 4AF5  뒤집은 결과를 EC00h에 만든다
        pop  bc                         ; 4AF8
        pop  hl                         ; 4AF9
        ld   e,(hl)                     ; 4AFA  DE = VRAM 대상 주소
        inc  hl                         ; 4AFB
        ld   d,(hl)                     ; 4AFC
        inc  hl                         ; 4AFD
        push hl                         ; 4AFE  다음 기록의 위치 보관
        ld   hl,g_password_values       ; 4AFF  뒤집은 패턴이 든 EC00h
        call vdp_copy_to_vram           ; 4B02  뒤집은 패턴을 VRAM 대상에 쓴다
        pop  hl                         ; 4B05
        ret                             ; 4B06

; ---- sprite_script_raw_record   4B07h  (파일 00B07h)
; 스크립트 종류 2~FEh: 압축하지 않은 패턴을 VRAM에 복사한다. 형식: 원본, 길이, VRAM 주소 (각 2바이트)
; 입력: HL = 종류 다음 바이트. 출력: HL = 다음 기록
sprite_script_raw_record:
        ld   e,(hl)                     ; 4B07  DE = 원본 주소
        inc  hl                         ; 4B08
        ld   d,(hl)                     ; 4B09
        inc  hl                         ; 4B0A
        ld   c,(hl)                     ; 4B0B  BC = 길이
        inc  hl                         ; 4B0C
        ld   b,(hl)                     ; 4B0D
        inc  hl                         ; 4B0E
        ld   a,(hl)                     ; 4B0F  VRAM 주소의 하위 바이트
        inc  hl                         ; 4B10
        push hl                         ; 4B11  VRAM 주소 상위 바이트의 위치를 보관
        ld   h,(hl)                     ; 4B12  HL = VRAM 주소
        ld   l,a                        ; 4B13
        ex   de,hl                      ; 4B14  HL = 원본, DE = VRAM 주소
        call vdp_copy_to_vram           ; 4B15  원본을 VRAM에 복사
        pop  hl                         ; 4B18
        inc  hl                         ; 4B19  상위 바이트를 지나 다음 기록으로
        ret                             ; 4B1A

; ---- sprite_mirror_16x16   4B1Bh  (파일 00B1Bh)
; 16x16 스프라이트 패턴을 좌우로 뒤집는다. 입력: A = 패턴 수, 원본 = E800h. 결과 = EC00h
; 패턴은 왼쪽 열 16바이트, 오른쪽 열 16바이트 순서다. 비트를 뒤집고 두 열의 자리도 바꾼다.
sprite_mirror_16x16:
        ld   hl,g_scratch               ; 4B1B
        ld   de,0ec10h                  ; 4B1E  첫 패턴의 오른쪽 열 (EC00h + 10h)
        ld   c,a                        ; 4B21  C = 남은 패턴 수
L_4B22:
        call reverse_bits_16_bytes      ; 4B22  원본 왼쪽 열 → 결과 오른쪽 열
        ld   a,0e0h                     ; 4B25  E0h를 더해 DE에서 20h를 뺀다
        add  a,e                        ; 4B27
        ld   e,a                        ; 4B28
        jr   c,L_4B2C                   ; 4B29  carry = 상위 바이트에서 빌림 없음
        dec  d                          ; 4B2B
L_4B2C:
        call reverse_bits_16_bytes      ; 4B2C  원본 오른쪽 열 → 결과 왼쪽 열
        ld   a,020h                     ; 4B2F  다음 패턴의 오른쪽 열로
        call add_de_a                   ; 4B31
        dec  c                          ; 4B34
        jp   nz,L_4B22                  ; 4B35  모든 패턴을 처리할 때까지
        ret                             ; 4B38

; ---- reverse_bits_16_bytes   4B39h  (파일 00B39h)
; 16바이트를 비트 순서만 뒤집어 옮긴다. 입력: HL = 원본, DE = 대상. 출력: 둘 다 +10h
; 파괴: A, B, C'. 호출: sprite_mirror_16x16
reverse_bits_16_bytes:
        ld   b,010h                     ; 4B39  16x16 패턴의 한 열 = 16바이트
L_4B3B:
        ld   a,(hl)                     ; 4B3B
        inc  hl                         ; 4B3C
        exx                             ; 4B3D  비트 뒤집기에 보조 레지스터 C'를 쓴다
        ld   c,a                        ; 4B3E
        ld   a,001h                     ; 4B3F  표식 비트. 8번 밀리면 carry로 나와 반복을 끝냄
L_4B41:
        rr   c                          ; 4B41  원본의 최하위 비트를 carry로
        rla                             ; 4B43  carry를 결과의 최하위로 밀어 넣음
        jp   nc,L_4B41                  ; 4B44  표식이 나올 때까지 8번
        exx                             ; 4B47
        ld   (de),a                     ; 4B48  뒤집은 바이트 저장
        inc  de                         ; 4B49
        djnz L_4B3B                     ; 4B4A  한 열 16바이트 반복
        ret                             ; 4B4C

; ---- sprite_table_flip   4B4Dh  (파일 00B4Dh)
; 스프라이트 표 두 벌을 맞바꾼다. 방금 쓴 쪽을 화면에 표시하고 다음에 쓸 쪽을 다른 벌로 돌린다.
; 표시 전환은 R#5로 한다. EFh = 속성 F600h/색 F400h, E7h = 속성 F200h/색 F000h (R#11 = 01h)
; 파괴: AF, BC, HL. 호출: play_update, 뱅크 6 AEB7h와 AF7Dh. 뒤이어 sprite_upload가 다른 벌을 채운다.
sprite_table_flip:
        ld   hl,(g_sat_color_ptr)       ; 4B4D
        bit  2,h                        ; 4B50  bit2 = 1이면 직전에 쓴 곳이 F400h 쪽
        jr   z,L_4B67                   ; 4B52  F000h 쪽을 썼으면 아래로
        ld   hl,0f200h                  ; 4B54  다음에 쓸 속성표 = F200h
        ld   (g_sat_attr_ptr),hl        ; 4B57
        ld   hl,0f000h                  ; 4B5A  다음에 쓸 색표 = F000h
        ld   (g_sat_color_ptr),hl       ; 4B5D
        ld   c,005h                     ; 4B60  R#5: 스프라이트 속성표의 주소
        ld   b,0efh                     ; 4B62  방금 쓴 F600h 속성표를 표시
        jp   WRTVDP                     ; 4B64  표시 전환
L_4B67:
        ld   hl,0f600h                  ; 4B67  다음에 쓸 속성표 = F600h
        ld   (g_sat_attr_ptr),hl        ; 4B6A
        ld   hl,0f400h                  ; 4B6D  다음에 쓸 색표 = F400h
        ld   (g_sat_color_ptr),hl       ; 4B70
        ld   c,005h                     ; 4B73  R#5: 스프라이트 속성표의 주소
        ld   b,0e7h                     ; 4B75  방금 쓴 F200h 속성표를 표시
        jp   WRTVDP                     ; 4B77  표시 전환

; ---- sprite_upload   4B7Ah  (파일 00B7Ah)
; 스프라이트 버퍼(색 E400h, 속성 E600h)를 표시하지 않는 쪽 VRAM 표에 올린다.
; 틱마다 시작 항목을 바꾸어 순서를 섞는다. 한 줄에 겹친 스프라이트가 번갈아 사라지게 하려는 것(추정).
; g_sprite_rotate는 속성 버퍼 안의 바이트 오프셋(0~78h, 8 = 스프라이트 2개)이다.
; 파괴: AF, BC, DE, HL, AF'. 호출: play_update, 뱅크 6 AEBAh와 AF92h
sprite_upload:
        ld   hl,g_sprite_rotate         ; 4B7A
        ld   a,(hl)                     ; 4B7D
        add  a,068h                     ; 4B7E  시작 오프셋 -18h (스프라이트 6개 뒤로)
        and  078h                       ; 4B80  0~78h, 8의 배수로 감는다
        ld   (hl),a                     ; 4B82
        ld   a,(VDP_DW)                 ; 4B83  C = VDP 쓰기 데이터 포트
        ld   c,a                        ; 4B86
        call sprite_upload_colors_rotated; 4B87  같은 순서로 색 16바이트씩 먼저 올림
        ld   hl,(g_sat_attr_ptr)        ; 4B8A  이번에 쓸 속성표 (F200h 또는 F600h)
        call vdp_set_write_addr         ; 4B8D  속성표의 쓰기 주소 설정
        ld   a,(g_sprite_rotate)        ; 4B90  시작 오프셋
        ld   d,010h                     ; 4B93  스프라이트 2개씩 16번 = 32개
        ld   h,0e6h                     ; 4B95  속성 버퍼 g_sprite_attrs의 상위 바이트
L_4B97:
        ld   l,a                        ; 4B97  HL = 버퍼 안의 항목
        ex   af,af'                     ; 4B98  오프셋을 AF'에 보관
        ld   a,(g_vscroll_px)           ; 4B99
        ld   e,a                        ; 4B9C  E = 세로 스크롤 (둘째 항목에서 다시 씀)
        add  a,(hl)                     ; 4B9D  Y도 R#23만큼 밀리므로 스크롤을 더한다
        cp   0d8h                       ; 4B9E  D8h는 이후 스프라이트를 모두 끄는 값
        jr   nz,L_4BA3                  ; 4BA0  D8h가 아니면 그대로
        inc  a                          ; 4BA2  D8h를 피해 한 줄 옮김
L_4BA3:
        out  (c),a                      ; 4BA3  Y 출력
        inc  hl                         ; 4BA5
        outi                            ; 4BA6  X 출력
        outi                            ; 4BA8  패턴 번호 출력
        outi                            ; 4BAA  넷째 바이트 출력
        ld   a,e                        ; 4BAC  둘째 스프라이트의 Y + 스크롤
        add  a,(hl)                     ; 4BAD
        cp   0d8h                       ; 4BAE  여기서도 D8h를 피함
        jr   nz,L_4BB3                  ; 4BB0  D8h가 아니면 그대로
        inc  a                          ; 4BB2
L_4BB3:
        out  (c),a                      ; 4BB3  Y 출력
        inc  hl                         ; 4BB5
        outi                            ; 4BB6  X, 패턴 번호, 넷째 바이트
        outi                            ; 4BB8
        outi                            ; 4BBA
        ex   af,af'                     ; 4BBC  A = 오프셋
        add  a,048h                     ; 4BBD  다음 묶음: 스프라이트 18개 뒤
        and  078h                       ; 4BBF  80h(32개)에서 감는다
        dec  d                          ; 4BC1
        jr   nz,L_4B97                  ; 4BC2  32개를 모두 올릴 때까지
        ret                             ; 4BC4

; ---- sprite_upload_colors_rotated   4BC5h  (파일 00BC5h)
; 스프라이트 색 버퍼(E400h, 하나에 16바이트)를 sprite_upload와 같은 순서로 색표에 올린다.
; 입력: C = VDP 쓰기 데이터 포트. 파괴: AF, B, D, HL. 호출: sprite_upload
sprite_upload_colors_rotated:
        ld   hl,(g_sat_color_ptr)       ; 4BC5  이번에 쓸 색표 (F000h 또는 F400h)
        call vdp_set_write_addr         ; 4BC8  색표의 쓰기 주소 설정
        ld   a,(g_sprite_rotate)        ; 4BCB  속성 버퍼 기준의 시작 오프셋
        ld   d,010h                     ; 4BCE  스프라이트 2개씩 16번 = 32개
        add  a,a                        ; 4BD0  속성 오프셋 x 2 (아래에서 다시 2배 하여 x 4 = 색 오프셋)
L_4BD1:
        ld   h,072h                     ; 4BD1  7200h의 2배가 색 버퍼 g_sprite_colors(E400h)
        ld   l,a                        ; 4BD3
        add  hl,hl                      ; 4BD4  색 버퍼 안의 위치 = E400h + 2A
        ld   b,020h                     ; 4BD5  스프라이트 2개의 색 = 20h바이트
        otir                            ; 4BD7
        add  a,090h                     ; 4BD9  속성 오프셋 48h의 2배. 256에서 저절로 감김
        dec  d                          ; 4BDB
        jr   nz,L_4BD1                  ; 4BDC  32개를 모두 올릴 때까지
        ret                             ; 4BDE

; ---- sat_upload_unrotated_unused   4BDFh  (파일 00BDFh)
; 색과 속성 버퍼(E400h부터 280h바이트)를 순서를 섞지 않고 VRAM에 올린다. 호출하는 코드를 찾지 못함.
; 스크롤 보정이 없다. VRAM에서도 속성표가 색표 바로 뒤(+200h)라 한 번에 복사된다.
sat_upload_unrotated_unused:
        ld   hl,g_sprite_colors         ; 4BDF
        ld   de,(g_sat_color_ptr)       ; 4BE2  이번에 쓸 색표 (F000h 또는 F400h)
        ld   bc,00280h                  ; 4BE6  색 200h + 속성 80h바이트
        jp   vdp_copy_to_vram           ; 4BE9

; ---- vdp_put_tile8_mirrored   4BECh  (파일 00BECh)
; 4bpp 8x8 타일 하나를 좌우로 뒤집어 VRAM에 쓴다.
; 입력: HL = 원본 첫 줄의 마지막(넷째) 바이트, DE = VRAM 주소. 출력: HL += 20h, DE 보존. 파괴: AF, BC
; 줄마다 4바이트를 거꾸로 읽고 바이트 안의 두 픽셀(니블)도 맞바꾼다.
vdp_put_tile8_mirrored:
        push de                         ; 4BEC
        ld   a,(VDP_DW)                 ; 4BED  C = VDP 쓰기 데이터 포트
        ld   c,a                        ; 4BF0
        ld   b,008h                     ; 4BF1  8줄
L_4BF3:
        push bc                         ; 4BF3
        ex   de,hl                      ; 4BF4  HL = VRAM 주소
        call vdp_set_write_addr         ; 4BF5  이 줄의 쓰기 주소 설정
        ex   de,hl                      ; 4BF8
        ld   b,004h                     ; 4BF9  한 줄 = 4바이트 (8픽셀)
L_4BFB:
        ld   a,(hl)                     ; 4BFB
        dec  hl                         ; 4BFC  줄의 오른쪽에서 왼쪽으로
        rrca                            ; 4BFD  4비트 회전 = 두 픽셀을 맞바꿈
        rrca                            ; 4BFE
        rrca                            ; 4BFF
        rrca                            ; 4C00
        out  (c),a                      ; 4C01  뒤집은 두 픽셀 쓰기
        djnz L_4BFB                     ; 4C03  한 줄 끝까지
        ld   c,008h                     ; 4C05  B = 0이므로 BC = 8: 다음 줄의 마지막 바이트로
        add  hl,bc                      ; 4C07
        ex   de,hl                      ; 4C08
        ld   c,080h                     ; 4C09  화면 한 줄 = 80h바이트
        add  hl,bc                      ; 4C0B  VRAM 주소를 한 줄 아래로
        ex   de,hl                      ; 4C0C
        pop  bc                         ; 4C0D
        djnz L_4BF3                     ; 4C0E  8줄 반복
        pop  de                         ; 4C10
        ret                             ; 4C11

; 타일 B개를 좌우로 뒤집어 타일 시트에 이어 쓴다. 입력: HL = 첫 타일의 시작, DE = VRAM 주소, B = 개수
; 호출: 타일 펼치기 루틴들의 반전판(50C8h, 5121h, 5182h, 553Bh)이 여기로 점프한다.
L_4C12:
        inc  hl                         ; 4C12  첫 줄의 마지막 바이트로 (+3)
        inc  hl                         ; 4C13
        inc  hl                         ; 4C14
L_4C15:
        push bc                         ; 4C15  남은 타일 수 보관
        call vdp_put_tile8_mirrored     ; 4C16  뒤집어 쓰기. HL은 다음 타일로 넘어감
        ld   a,004h                     ; 4C19  다음 타일 칸: 4바이트(8픽셀) 오른쪽
        add  a,e                        ; 4C1B
        cp   080h                       ; 4C1C  줄 끝(80h바이트)에 닿았는가
        jr   nz,L_4C25                  ; 4C1E
        ld   a,004h                     ; 4C20  다음 타일 행: 8줄 x 80h = 400h바이트 아래
        add  a,d                        ; 4C22
        ld   d,a                        ; 4C23
        xor  a                          ; 4C24  행의 왼쪽 끝으로
L_4C25:
        ld   e,a                        ; 4C25
        pop  bc                         ; 4C26
        djnz L_4C15                     ; 4C27  남은 타일 반복
        ret                             ; 4C29

; ---- vdp_put_tile16_mirrored_broken   4C2Ah  (파일 00C2Ah)
; 16x16 타일의 좌우 반전판으로 보이지만 제대로 동작하지 않는다. 실행되는 경로를 찾지 못함.
; 부르는 곳은 아래 vdp_put_tile16_mirrored_run_broken뿐이고, 그 루틴의 호출자가 없다.
; djnz 두 개가 이 루틴이 아니라 vdp_put_tile8_mirrored의 반복(4BFBh, 4BF3h)으로 간다.
; 그래서 첫 줄은 8바이트, 나머지 15줄은 4바이트만 쓰고 4C11h에서 끝나며 4C43h 이후는 실행되지 않는다.
vdp_put_tile16_mirrored_broken:
        push de                         ; 4C2A
        ld   a,(VDP_DW)                 ; 4C2B  C = VDP 쓰기 데이터 포트
        ld   c,a                        ; 4C2E
        ld   b,010h                     ; 4C2F  16줄
        push bc                         ; 4C31
        ex   de,hl                      ; 4C32
        call vdp_set_write_addr         ; 4C33  첫 줄의 쓰기 주소 설정
        ex   de,hl                      ; 4C36
        ld   b,008h                     ; 4C37  한 줄 = 8바이트 (16픽셀)
        ld   a,(hl)                     ; 4C39
        dec  hl                         ; 4C3A  줄의 오른쪽에서 왼쪽으로
        rrca                            ; 4C3B  두 픽셀을 맞바꿈
        rrca                            ; 4C3C
        rrca                            ; 4C3D
        rrca                            ; 4C3E
        out  (c),a                      ; 4C3F
        djnz L_4BFB                     ; 4C41  잘못된 대상: 8x8 루틴의 안쪽 반복으로 넘어감
        ld   c,016h                     ; 4C43  실행되지 않음. 맞는 값은 10h일 것(16h는 십진 16의 착오로 추정)
        add  hl,bc                      ; 4C45
        ex   de,hl                      ; 4C46
        ld   c,080h                     ; 4C47  화면 한 줄 = 80h바이트
        add  hl,bc                      ; 4C49
        ex   de,hl                      ; 4C4A
        pop  bc                         ; 4C4B
        djnz L_4BF3                     ; 4C4C  역시 8x8 루틴 쪽을 가리킴
        pop  de                         ; 4C4E
        ret                             ; 4C4F

; ---- vdp_put_tile16_mirrored_run_broken   4C50h  (파일 00C50h)
; 위 루틴으로 16x16 타일 B개를 이어 쓴다. 호출하는 코드를 찾지 못함.
; 다음 행으로 갈 때 400h(8줄)만 내려간다. 16줄 타일이면 vdp_put_tile16_run_unused처럼 800h여야 맞다.
vdp_put_tile16_mirrored_run_broken:
        push bc                         ; 4C50  남은 타일 수 보관
        call vdp_put_tile16_mirrored_broken; 4C51
        ld   a,008h                     ; 4C54  다음 칸: 8바이트(16픽셀) 오른쪽
        add  a,e                        ; 4C56
        cp   080h                       ; 4C57  줄 끝(80h바이트)에 닿았는가
        jr   nz,L_4C60                  ; 4C59
        ld   a,004h                     ; 4C5B  400h바이트 아래 (8줄)
        add  a,d                        ; 4C5D
        ld   d,a                        ; 4C5E
        xor  a                          ; 4C5F  행의 왼쪽 끝으로
L_4C60:
        ld   e,a                        ; 4C60
        pop  bc                         ; 4C61
        djnz vdp_put_tile16_mirrored_run_broken; 4C62  남은 타일 반복
        ret                             ; 4C64

; ---- vdp_apply_vscroll   4C65h  (파일 00C65h)
; 세로 스크롤 값을 VDP에 반영한다. BIOS의 사본 RG23SAV도 함께 고친다.
; 파괴: AF, BC, AF'. 호출: play_update, 스테이지 준비, 뱅크 6 AEB4h와 AF7Ah
vdp_apply_vscroll:
        ld   a,(g_vscroll_px)           ; 4C65
        ld   (RG23SAV),a                ; 4C68  BIOS가 보관하는 R#23 사본
        ld   b,a                        ; 4C6B
        ld   c,017h                     ; 4C6C  R#23: 화면 맨 위에 표시할 VRAM 줄
        jp   L_4A75                     ; 4C6E  BIOS를 거치지 않고 레지스터 쓰기

; ---- vdp_reset_vscroll   4C71h  (파일 00C71h)
; VDP의 세로 스크롤을 0으로 되돌린다. g_vscroll_px는 고치지 않는다. 호출: 42B7h
vdp_reset_vscroll:
        ld   b,000h                     ; 4C71
        ld   c,017h                     ; 4C73  R#23: 화면 맨 위에 표시할 VRAM 줄
        jp   WRTVDP                     ; 4C75

; ---- play_screen_init   4C78h  (파일 00C78h)
; 새 게임의 플레이 화면을 준비한다. 화면을 끄고 지운 뒤 기본 팔레트를 넣고 다시 켠다.
; 호출: state03_play_start
play_screen_init:
        call screen_disable             ; 4C78  지우는 동안 화면을 끔
        call hide_all_sprites           ; 4C7B
        call clear_page0_color_ff       ; 4C7E  페이지 0을 색 15로 채우고 스크롤을 0으로
        ld   bc,00f07h                  ; 4C81  R#7 = 0Fh (C = 레지스터 07h, B = 값 0Fh): 바깥 테두리 색 15
        call WRTVDP                     ; 4C84
        call palette_load_default_list  ; 4C87  색 12~15만 넣는다
        jp   screen_enable              ; 4C8A

; ---- screen_clear_and_enable   4C8Dh  (파일 00C8Dh)
; 스프라이트를 숨기고 페이지 0을 색 15로 지운 뒤 화면을 켠다. 아래 screen_enable로 이어진다.
; 호출: 뱅크 0 (42BAh, 4339h, 448Ch), 뱅크 6 엔딩 쪽
screen_clear_and_enable:
        call hide_all_sprites           ; 4C8D
        call screen_disable             ; 4C90  지우는 동안 화면을 끔
        call clear_page0_color_ff       ; 4C93  페이지 0을 색 15로 채우고 스크롤을 0으로

; ---- screen_enable   4C96h  (파일 00C96h)
; 화면 표시와 스프라이트를 켠다. 파괴: AF, BC. 호출: 뱅크 0, 1
screen_enable:
        ld   a,(RG1SAV)                 ; 4C96  BIOS가 보관하는 R#1 사본
        or   040h                       ; 4C99  bit6 = 1: 화면 표시
        ld   b,a                        ; 4C9B
        ld   c,001h                     ; 4C9C  R#1에 쓰기
        call WRTVDP                     ; 4C9E
        jr   sprites_enable             ; 4CA1  스프라이트도 켠다

; ---- screen_disable   4CA3h  (파일 00CA3h)
; 화면 표시와 스프라이트를 끈다. 파괴: AF, BC. 호출: 뱅크 0, 1, 2, 6
screen_disable:
        ld   a,(RG1SAV)                 ; 4CA3  BIOS가 보관하는 R#1 사본
        and  0bfh                       ; 4CA6  bit6 = 0: 화면 끔 (테두리 색만 보임)
        ld   b,a                        ; 4CA8
        ld   c,001h                     ; 4CA9  R#1에 쓰기
        call WRTVDP                     ; 4CAB
        jr   sprites_disable            ; 4CAE  스프라이트도 끈다

; ---- clear_page0_color_00   4CB0h  (파일 00CB0h)
; 페이지 0 전체를 색 0으로 지우고 세로 스크롤을 0으로 되돌린다. 호출: 타이틀 쪽 5A6Ah
clear_page0_color_00:
        xor  a                          ; 4CB0
        ld   d,a                        ; 4CB1  D = 페이지 0
        jr   L_4CB7                     ; 4CB2  A = 색 바이트 00h로 채운다

; ---- clear_page0_color_ff   4CB4h  (파일 00CB4h)
; 페이지 0 전체를 색 15(FFh)로 지우고 세로 스크롤을 0으로 되돌린다.
; 색 15는 기본 팔레트에서 검정이다. 호출: play_screen_init, screen_clear_and_enable
clear_page0_color_ff:
        xor  a                          ; 4CB4
        ld   d,a                        ; 4CB5  D = 페이지 0
        dec  a                          ; 4CB6  A = FFh: 두 픽셀 모두 색 15
L_4CB7:
        ld   hl,00000h                  ; 4CB7  왼쪽 위 (0,0)
        ld   bc,00000h                  ; 4CBA  폭과 높이 0 = 256
        ld   (g_scroll_fine),hl         ; 4CBD  g_scroll_fine과 g_vscroll_px를 함께 0으로
        call vdp_fill_rect              ; 4CC0  256x256 전체를 채움
        ld   b,000h                     ; 4CC3
        ld   c,017h                     ; 4CC5  R#23: 세로 스크롤 레지스터도 0으로
        jp   WRTVDP                     ; 4CC7

; ---- hide_all_sprites   4CCAh  (파일 00CCAh)
; 스프라이트를 모두 화면 밖으로 보낸다. VRAM 속성표 두 벌과 RAM 버퍼를 고친다.
; VRAM은 80h바이트 전부를 E0h로 채우고, 버퍼는 Y만 E0h로 바꾼다. 파괴: AF, BC, HL
hide_all_sprites:
        ld   hl,0f600h                  ; 4CCA  속성표 둘째 벌
        ld   a,0e0h                     ; 4CCD  Y = E0h: 화면 아래쪽 밖
        ld   bc,00080h                  ; 4CCF  스프라이트 32개 x 4바이트
        call vdp_fill                   ; 4CD2  F600h 속성표를 숨김 값으로 채움
        ld   hl,g_sprite_attrs          ; 4CD5  RAM 속성 버퍼 E600h
        ld   b,020h                     ; 4CD8  스프라이트 32개
L_4CDA:
        ld   (hl),0e0h                  ; 4CDA  버퍼는 Y만 바꾼다
        inc  l                          ; 4CDC  다음 항목으로 (+4)
        inc  l                          ; 4CDD
        inc  l                          ; 4CDE
        inc  l                          ; 4CDF
        djnz L_4CDA                     ; 4CE0  버퍼 32개 반복
        ld   hl,0f200h                  ; 4CE2  속성표 첫째 벌
        ld   a,0e0h                     ; 4CE5
        ld   bc,00080h                  ; 4CE7  스프라이트 32개 x 4바이트
        jp   vdp_fill                   ; 4CEA  F200h 속성표를 숨김 값으로 채움

; ---- sprites_disable   4CEDh  (파일 00CEDh)
; 스프라이트 표시를 끈다. 파괴: AF, BC. 호출: 뱅크 0, 1, 2, 6, 9 (창이나 지도를 열 때 등)
sprites_disable:
        ld   a,(RG8SAV)                 ; 4CED  BIOS가 보관하는 R#8 사본
        or   002h                       ; 4CF0  bit1 = 1: 스프라이트 끔
        ld   b,a                        ; 4CF2
        ld   c,008h                     ; 4CF3  R#8에 쓰기
        jp   WRTVDP                     ; 4CF5

; ---- sprites_enable   4CF8h  (파일 00CF8h)
; 스프라이트 표시를 켠다. 파괴: AF, BC. 호출: 뱅크 0, 2, 6, 9
sprites_enable:
        ld   a,(RG8SAV)                 ; 4CF8  BIOS가 보관하는 R#8 사본
        and  0fdh                       ; 4CFB  bit1 = 0: 스프라이트 켬
        ld   b,a                        ; 4CFD
        ld   c,008h                     ; 4CFE  R#8에 쓰기
        jp   WRTVDP                     ; 4D00

; ---- palette_set   4D03h  (파일 00D03h)
; 팔레트의 색 하나를 바꾸고 같은 값을 VRAM F680h의 팔레트 사본에도 쓴다.
; 입력: A = 색 번호, D = 0RRR0BBB, E = 00000GGG. BC, DE, HL 보존, 파괴: AF
; VRAM 사본은 palette_fade_begin이 현재 색을 읽을 때 쓴다. 호출: 뱅크 0, 3, 6
palette_set:
        push bc                         ; 4D03
        push hl                         ; 4D04
        ld   b,a                        ; 4D05  B = 색 번호
        ld   a,(VDP_DW)                 ; 4D06  C = VDP 제어 포트(포트 #1)
        inc  a                          ; 4D09
        ld   c,a                        ; 4D0A
        di                              ; 4D0B  레지스터와 색 2바이트를 이어서 쓰는 동안 보호
        out  (c),b                      ; 4D0C
        ld   a,090h                     ; 4D0E  80h + 16: R#16 = 바꿀 색 번호
        out  (c),a                      ; 4D10
        inc  c                          ; 4D12  포트 #2: 팔레트 데이터
        out  (c),d                      ; 4D13  빨강과 파랑
        push af                         ; 4D15  두 번째 쓰기 전의 짧은 지연
        pop  af                         ; 4D16
        out  (c),e                      ; 4D17  초록
        dec  c                          ; 4D19  포트 #1로 되돌림
        ld   hl,0f680h                  ; 4D1A  VRAM의 팔레트 사본
        ld   a,b                        ; 4D1D
        add  a,a                        ; 4D1E  색 하나가 2바이트
        add  a,l                        ; 4D1F
        ld   l,a                        ; 4D20
        call vdp_set_write_addr         ; 4D21  사본의 쓰기 주소 설정. 여기서 인터럽트가 다시 켜짐
        dec  c                          ; 4D24  포트 #0: VRAM 데이터
        out  (c),d                      ; 4D25  사본에 빨강·파랑과 초록을 쓴다
        out  (c),e                      ; 4D27
        pop  hl                         ; 4D29
        pop  bc                         ; 4D2A
        ei                              ; 4D2B
        ret                             ; 4D2C

; ---- palette_load_default_list   4D2Dh  (파일 00D2Dh)
; 기본 팔레트(색 12~15)를 넣는다. 호출: play_screen_init, 뱅크 1 boot_logo_setup
palette_load_default_list:
        ld   hl,palette_default_list    ; 4D2D
        jr   palette_load_list          ; 4D30  목록을 끝까지 적용

; ---- palette_default_list   4D32h-4D3Eh  (파일 00D32h, 13바이트)
; 기본 팔레트 목록. 항목: {색 번호, 0RRR0BBB, 00000GGG}, FFh = 끝. palette_load_default_list가 쓴다.
palette_default_list:
        db 0Fh,00h,00h                  ; 4D32  색 15: R0 G0 B0 (검정)
        db 0Eh,74h,04h                  ; 4D35  색 14: R7 G4 B4
        db 0Dh,61h,01h                  ; 4D38  색 13: R6 G1 B1
        db 0Ch,77h,07h                  ; 4D3B  색 12: R7 G7 B7 (흰색)
        db 0FFh                         ; 4D3E  끝

; ---- palette_load_list   4D3Fh  (파일 00D3Fh)
; 팔레트 목록을 끝까지 적용한다. 입력: HL = 목록 {색 번호, 0RRR0BBB, 00000GGG}, FFh = 끝
; 출력: HL = 목록 끝 다음. 파괴: AF, DE. 호출: 뱅크 0, 1, 3
palette_load_list:
        ld   a,(hl)                     ; 4D3F  색 번호 또는 끝 표시
        inc  hl                         ; 4D40
        inc  a                          ; 4D41  FFh이면 0이 됨
        ret  z                          ; 4D42  FFh = 목록 끝
        dec  a                          ; 4D43  A = 색 번호 복구
        ld   d,(hl)                     ; 4D44  빨강과 파랑
        inc  hl                         ; 4D45
        ld   e,(hl)                     ; 4D46  초록
        inc  hl                         ; 4D47
        call palette_set                ; 4D48  색 하나를 바꾸고 VRAM 사본도 갱신
        jr   palette_load_list          ; 4D4B  다음 항목으로

; ---- vdp_wait_command_end   4D4Dh  (파일 00D4Dh)
; VDP 명령(복사, 채우기, 선)이 끝날 때까지 기다린다. 파괴: AF. 호출: 모든 VDP 명령 루틴, 뱅크 2
vdp_wait_command_end:
        ld   a,002h                     ; 4D4D  상태 레지스터 S#2
        call vdp_read_status_reg        ; 4D4F
        rra                             ; 4D52  bit0(CE, 명령 실행 중)을 carry로
        jr   c,vdp_wait_command_end     ; 4D53  아직 실행 중이면 다시 읽음
        ret                             ; 4D55

; ---- vdp_read_status_reg   4D56h  (파일 00D56h)
; VDP 상태 레지스터 하나를 읽는다. 입력: A = 번호. 출력: A = 값. BC, HL 보존
; 인터럽트 처리기가 S#0을 읽을 수 있도록 R#15를 0으로 되돌린다. 끝에서 인터럽트를 켠다.
vdp_read_status_reg:
        push bc                         ; 4D56
        push hl                         ; 4D57
        ld   hl,(VDP_DR)                ; 4D58  L = 읽기 포트 기준(0006h), H = 쓰기 포트 기준(0007h)
        inc  h                          ; 4D5B  H = 쓰기용 제어 포트
        inc  l                          ; 4D5C  L = 상태 읽기 포트
        ld   c,h                        ; 4D5D
        di                              ; 4D5E  R#15가 0이 아닌 동안 인터럽트를 막음
        out  (c),a                      ; 4D5F
        ld   a,08fh                     ; 4D61  80h + 15: R#15 = 읽을 상태 레지스터 번호
        out  (c),a                      ; 4D63
        ld   c,l                        ; 4D65
        in   a,(c)                      ; 4D66  상태 값 읽기
        push af                         ; 4D68  상태 값 보관
        xor  a                          ; 4D69  다시 S#0을 고른다
        ld   c,h                        ; 4D6A
        out  (c),a                      ; 4D6B
        ld   a,08fh                     ; 4D6D  80h + 15: R#15를 0으로
        out  (c),a                      ; 4D6F
        pop  af                         ; 4D71  A = 상태 값
        pop  hl                         ; 4D72
        pop  bc                         ; 4D73
        ei                              ; 4D74
        ret                             ; 4D75

; ---- vdp_draw_hline   4D76h  (파일 00D76h)
; 페이지 0에 가로선을 긋는다(VDP LINE 명령). 입력: H = X, L = Y, B = 길이, C = 색
; 파괴: AF, C, HL (HL = 길이-1과 색). 호출: vdp_draw_hline_keep_regs
vdp_draw_hline:
        call vdp_wait_command_end       ; 4D76  앞 명령이 끝나기를 기다림
        push bc                         ; 4D79  길이와 색 보관
        ld   a,(VDP_DW)                 ; 4D7A  C = VDP 제어 포트(포트 #1)
        inc  a                          ; 4D7D
        ld   c,a                        ; 4D7E
        ld   a,024h                     ; 4D7F  첫 레지스터 R#36
        di                              ; 4D81  R#17 설정부터 명령 쓰기까지 보호
        out  (c),a                      ; 4D82
        ld   a,091h                     ; 4D84  80h + 17: R#17 = 간접 쓰기 번호 (쓸 때마다 증가)
        out  (c),a                      ; 4D86
        inc  c                          ; 4D88  포트 #3: 간접 레지스터 쓰기
        inc  c                          ; 4D89
        out  (c),h                      ; 4D8A  R#36 시작 X
        xor  a                          ; 4D8C
        out  (c),a                      ; 4D8D  R#37 = 0 (대상 X의 상위)
        out  (c),l                      ; 4D8F  R#38 시작 Y
        out  (c),a                      ; 4D91  R#39 = 0: 페이지 0
        pop  hl                         ; 4D93  H = 길이, L = 색
        dec  h                          ; 4D94  끝점을 포함하므로 길이 - 1
        out  (c),h                      ; 4D95  R#40 긴 변 (가로)
        xor  a                          ; 4D97
        out  (c),a                      ; 4D98  R#41 = 0 (긴 변의 상위)
        xor  a                          ; 4D9A
        out  (c),a                      ; 4D9B  R#42 짧은 변 = 0: 기울지 않은 선
        out  (c),a                      ; 4D9D  R#43 = 0 (짧은 변의 상위)
        out  (c),l                      ; 4D9F  R#44 색
        out  (c),a                      ; 4DA1  R#45 = 0: 긴 변이 X, 오른쪽 방향
        ld   a,070h                     ; 4DA3  R#46 = 70h: LINE 명령 시작
        out  (c),a                      ; 4DA5
        ei                              ; 4DA7
        ret                             ; 4DA8

; ---- vdp_draw_vline   4DA9h  (파일 00DA9h)
; 페이지 0에 세로선을 긋는다. vdp_draw_hline과 같고 R#45만 1이다(긴 변이 Y).
; 입력: H = X, L = Y, B = 길이, C = 색. 파괴: AF, C, HL. 호출: vdp_draw_vline_keep_regs
vdp_draw_vline:
        call vdp_wait_command_end       ; 4DA9  앞 명령이 끝나기를 기다림
        push bc                         ; 4DAC  길이와 색 보관
        ld   a,(VDP_DW)                 ; 4DAD  C = VDP 제어 포트(포트 #1)
        inc  a                          ; 4DB0
        ld   c,a                        ; 4DB1
        ld   a,024h                     ; 4DB2  첫 레지스터 R#36
        di                              ; 4DB4
        out  (c),a                      ; 4DB5
        ld   a,091h                     ; 4DB7  R#17 = 36, 쓸 때마다 증가
        out  (c),a                      ; 4DB9
        inc  c                          ; 4DBB  포트 #3: 간접 레지스터 쓰기
        inc  c                          ; 4DBC
        out  (c),h                      ; 4DBD  R#36 시작 X
        xor  a                          ; 4DBF
        out  (c),a                      ; 4DC0  R#37 = 0 (대상 X의 상위)
        out  (c),l                      ; 4DC2  R#38 시작 Y
        out  (c),a                      ; 4DC4  R#39 = 0: 페이지 0
        pop  hl                         ; 4DC6  H = 길이, L = 색
        dec  h                          ; 4DC7  끝점을 포함하므로 길이 - 1
        out  (c),h                      ; 4DC8  R#40 긴 변 (세로)
        xor  a                          ; 4DCA
        out  (c),a                      ; 4DCB  R#41 = 0 (긴 변의 상위)
        xor  a                          ; 4DCD
        out  (c),a                      ; 4DCE  R#42 짧은 변 = 0
        out  (c),a                      ; 4DD0  R#43 = 0 (짧은 변의 상위)
        out  (c),l                      ; 4DD2  R#44 색
        inc  a                          ; 4DD4  bit0 = 1: 긴 변이 Y
        out  (c),a                      ; 4DD5  R#45 방향
        ld   a,070h                     ; 4DD7  R#46 = 70h: LINE 명령 시작
        out  (c),a                      ; 4DD9
        ei                              ; 4DDB
        ret                             ; 4DDC

; ---- vdp_draw_box_outline   4DDDh  (파일 00DDDh)
; 사각형 테두리를 선 네 개로 그린다. 입력: H = 왼쪽 X, L = 위쪽 Y, D = 폭, E = 높이, C = 색
; 호출: companion_menu_draw, clear_rect_draw_outline. 끝날 때 H는 오른쪽 변의 X
vdp_draw_box_outline:
        ld   b,e                        ; 4DDD  선 길이 = 높이
        call vdp_draw_vline_keep_regs   ; 4DDE  왼쪽 변
        ld   b,d                        ; 4DE1  선 길이 = 폭
        call vdp_draw_hline_keep_regs   ; 4DE2  위쪽 변
        push hl                         ; 4DE5
        ld   a,l                        ; 4DE6  아래쪽 변의 Y = Y + 높이 - 1
        dec  a                          ; 4DE7
        add  a,e                        ; 4DE8
        ld   l,a                        ; 4DE9
        ld   b,d                        ; 4DEA
        call vdp_draw_hline_keep_regs   ; 4DEB  아래쪽 변
        pop  hl                         ; 4DEE  왼쪽 위 좌표 복구
        ld   a,h                        ; 4DEF  오른쪽 변의 X = X + 폭 - 1
        dec  a                          ; 4DF0
        add  a,d                        ; 4DF1
        ld   h,a                        ; 4DF2
        ld   b,e                        ; 4DF3
        jp   vdp_draw_vline_keep_regs   ; 4DF4  오른쪽 변

; ---- vdp_draw_vline_keep_regs   4DF7h  (파일 00DF7h)
; 레지스터 BC, DE, HL을 보존하며 세로선을 긋는다. 입력은 vdp_draw_vline과 같다.
vdp_draw_vline_keep_regs:
        push hl                         ; 4DF7
        push de                         ; 4DF8
        push bc                         ; 4DF9
        call vdp_draw_vline             ; 4DFA  세로선. 원래 HL과 C를 바꾸는 루틴이다
        pop  bc                         ; 4DFD
        pop  de                         ; 4DFE
        pop  hl                         ; 4DFF
        ret                             ; 4E00

; ---- vdp_draw_hline_keep_regs   4E01h  (파일 00E01h)
; 레지스터 BC, DE, HL을 보존하며 가로선을 긋는다. 입력은 vdp_draw_hline과 같다.
vdp_draw_hline_keep_regs:
        push hl                         ; 4E01
        push de                         ; 4E02
        push bc                         ; 4E03
        call vdp_draw_hline             ; 4E04  가로선. 원래 HL과 C를 바꾸는 루틴이다
        pop  bc                         ; 4E07
        pop  de                         ; 4E08
        pop  hl                         ; 4E09
        ret                             ; 4E0A

; ---- vdp_fill_rect   4E0Bh  (파일 00E0Bh)
; 사각형을 한 색으로 채운다(VDP HMMV 명령, 바이트 단위). 명령만 걸고 끝나기를 기다리지 않는다.
; 입력: H = X, L = Y, D = 페이지, B = 폭, C = 높이 (0 = 256), A = 색 바이트(두 픽셀)
; 파괴: AF, C, HL, AF'. DE는 보존. 호출: 뱅크 0, 1, 6, 9
vdp_fill_rect:
        ex   af,af'                     ; 4E0B  색을 AF'에 보관
        call vdp_wait_command_end       ; 4E0C  앞 명령이 끝나기를 기다림
        push bc                         ; 4E0F  폭과 높이 보관
        ld   a,(VDP_DW)                 ; 4E10  C = VDP 제어 포트(포트 #1)
        inc  a                          ; 4E13
        ld   c,a                        ; 4E14
        ld   a,024h                     ; 4E15  첫 레지스터 R#36
        di                              ; 4E17
        out  (c),a                      ; 4E18
        ld   a,091h                     ; 4E1A  R#17 = 36, 쓸 때마다 증가
        out  (c),a                      ; 4E1C
        inc  c                          ; 4E1E  포트 #3: 간접 레지스터 쓰기
        inc  c                          ; 4E1F
        out  (c),h                      ; 4E20  R#36 대상 X
        xor  a                          ; 4E22
        out  (c),a                      ; 4E23  R#37 = 0 (대상 X의 상위)
        out  (c),l                      ; 4E25  R#38 대상 Y
        out  (c),d                      ; 4E27  R#39 대상 페이지
        pop  hl                         ; 4E29  H = 폭, L = 높이
        out  (c),h                      ; 4E2A  R#40 폭 하위
        cp   h                          ; 4E2C  폭이 0인가
        jr   nz,L_4E30                  ; 4E2D
        inc  a                          ; 4E2F  폭 0은 256: 상위 바이트를 1로
L_4E30:
        out  (c),a                      ; 4E30  R#41 폭 상위
        xor  a                          ; 4E32
        out  (c),l                      ; 4E33  R#42 높이 하위
        cp   l                          ; 4E35  높이가 0인가
        jr   nz,L_4E39                  ; 4E36
        inc  a                          ; 4E38  높이 0은 256
L_4E39:
        out  (c),a                      ; 4E39  R#43 높이 상위
        ex   af,af'                     ; 4E3B  A = 색 바이트
        out  (c),a                      ; 4E3C  R#44 색
        xor  a                          ; 4E3E
        out  (c),a                      ; 4E3F  R#45 = 0: 오른쪽, 아래쪽 방향
        ld   a,0c0h                     ; 4E41  R#46 = C0h: HMMV 명령 시작
        out  (c),a                      ; 4E43
        ei                              ; 4E45
        ret                             ; 4E46

; ---- vdp_copy_rect   4E47h  (파일 00E47h)
; VRAM의 사각형을 복사한다(VDP HMMM 명령, 바이트 단위). 명령만 걸고 끝나기를 기다리지 않는다.
; 입력: H,L = 원본 X,Y, D,E = 대상 X,Y, B = 폭, C = 높이, A = 페이지(bit1-0 원본, bit3-2 대상)
; 파괴: AF, C, HL, AF'. 채우기와 달리 폭과 높이의 상위 바이트가 늘 0이라 256은 지정할 수 없다.
; 호출: 뱅크 0의 타일 그리기와 창, 뱅크 1, 6
vdp_copy_rect:
        ex   af,af'                     ; 4E47  페이지 인자를 AF'에 보관
        call vdp_wait_command_end       ; 4E48  앞 명령이 끝나기를 기다림
        push bc                         ; 4E4B  폭과 높이 보관
        ld   a,(VDP_DW)                 ; 4E4C  C = VDP 제어 포트(포트 #1)
        inc  a                          ; 4E4F
        ld   c,a                        ; 4E50
        ld   a,020h                     ; 4E51  첫 레지스터 R#32
        di                              ; 4E53
        out  (c),a                      ; 4E54
        ld   a,091h                     ; 4E56  R#17 = 32, 쓸 때마다 증가
        out  (c),a                      ; 4E58
        inc  c                          ; 4E5A  포트 #3: 간접 레지스터 쓰기
        inc  c                          ; 4E5B
        out  (c),h                      ; 4E5C  R#32 원본 X
        xor  a                          ; 4E5E
        out  (c),a                      ; 4E5F  R#33 = 0 (원본 X의 상위)
        out  (c),l                      ; 4E61  R#34 원본 Y
        ex   af,af'                     ; 4E63  A = 페이지 인자
        ld   l,a                        ; 4E64
        and  003h                       ; 4E65  bit1-0 = 원본 페이지
        out  (c),a                      ; 4E67  R#35 원본 페이지
        out  (c),d                      ; 4E69  R#36 대상 X
        xor  a                          ; 4E6B
        out  (c),a                      ; 4E6C  R#37 = 0 (대상 X의 상위)
        out  (c),e                      ; 4E6E  R#38 대상 Y
        ld   a,l                        ; 4E70
        rra                             ; 4E71  bit3-2 = 대상 페이지
        rra                             ; 4E72
        and  003h                       ; 4E73
        out  (c),a                      ; 4E75  R#39 대상 페이지
        pop  hl                         ; 4E77  H = 폭, L = 높이
        out  (c),h                      ; 4E78  R#40 폭
        xor  a                          ; 4E7A
        out  (c),a                      ; 4E7B  R#41 = 0 (폭의 상위)
        out  (c),l                      ; 4E7D  R#42 높이
        out  (c),a                      ; 4E7F  R#43 = 0 (높이의 상위)
        out  (c),a                      ; 4E81  R#44 색 (이 명령에서는 쓰지 않음)
        out  (c),a                      ; 4E83  R#45 = 0: 오른쪽, 아래쪽 방향
        ld   a,0d0h                     ; 4E85  R#46 = D0h: HMMM 명령 시작
        out  (c),a                      ; 4E87
        ei                              ; 4E89
        ret                             ; 4E8A

; ---- vdp_copy_rect_logical   4E8Bh  (파일 00E8Bh)
; VRAM의 사각형을 논리 연산과 함께 복사한다(VDP LMMM 명령, 픽셀 단위). 끝나기를 기다리지 않는다.
; 입력: H,L = 원본 X,Y, D,E = 대상 X,Y, B = 폭, C = 높이
; A = bit7-6 원본 페이지, bit5-4 대상 페이지, bit3-0 논리 연산 (48h = 페이지 1 → 0, TIMP: 색 0은 투명)
; 파괴: AF, C, E, HL, AF'. 호출: 51FAh~521Bh의 Y 분할 루틴
vdp_copy_rect_logical:
        ex   af,af'                     ; 4E8B  인자 A를 AF'에 보관
        call vdp_wait_command_end       ; 4E8C  앞 명령이 끝나기를 기다림
        push bc                         ; 4E8F  폭과 높이 보관
        ld   a,(VDP_DW)                 ; 4E90  C = VDP 제어 포트(포트 #1)
        inc  a                          ; 4E93
        ld   c,a                        ; 4E94
        ld   a,020h                     ; 4E95  첫 레지스터 R#32
        di                              ; 4E97
        out  (c),a                      ; 4E98
        ld   a,091h                     ; 4E9A  R#17 = 32, 쓸 때마다 증가
        out  (c),a                      ; 4E9C
        inc  c                          ; 4E9E  포트 #3: 간접 레지스터 쓰기
        inc  c                          ; 4E9F
        out  (c),h                      ; 4EA0  R#32 원본 X
        xor  a                          ; 4EA2
        out  (c),a                      ; 4EA3  R#33 = 0 (원본 X의 상위)
        out  (c),l                      ; 4EA5  R#34 원본 Y
        ex   af,af'                     ; 4EA7  A = 페이지와 논리 연산
        rlca                            ; 4EA8  bit7-6을 bit1-0으로
        rlca                            ; 4EA9
        ld   l,a                        ; 4EAA  2비트 돌린 값을 보관
        and  003h                       ; 4EAB
        out  (c),a                      ; 4EAD  R#35 원본 페이지
        out  (c),d                      ; 4EAF  R#36 대상 X
        xor  a                          ; 4EB1
        out  (c),a                      ; 4EB2  R#37 = 0 (대상 X의 상위)
        out  (c),e                      ; 4EB4  R#38 대상 Y
        ld   a,l                        ; 4EB6
        ld   e,a                        ; 4EB7  E = 2비트 돌린 인자 (논리 연산용)
        rlca                            ; 4EB8  원래의 bit5-4를 bit1-0으로
        rlca                            ; 4EB9
        and  003h                       ; 4EBA
        out  (c),a                      ; 4EBC  R#39 대상 페이지
        pop  hl                         ; 4EBE  H = 폭, L = 높이
        out  (c),h                      ; 4EBF  R#40 폭
        xor  a                          ; 4EC1
        out  (c),a                      ; 4EC2  R#41 = 0 (폭의 상위)
        out  (c),l                      ; 4EC4  R#42 높이
        out  (c),a                      ; 4EC6  R#43 = 0 (높이의 상위)
        out  (c),a                      ; 4EC8  R#44 색 (이 명령에서는 쓰지 않음)
        out  (c),a                      ; 4ECA  R#45 = 0: 오른쪽, 아래쪽 방향
        ld   a,e                        ; 4ECC
        rra                             ; 4ECD  돌렸던 2비트를 되돌림
        rra                             ; 4ECE
        and  00fh                       ; 4ECF  논리 연산 번호만 남김
        or   090h                       ; 4ED1  90h | 논리 연산: LMMM 명령
        out  (c),a                      ; 4ED3  R#46: 명령 시작
        ei                              ; 4ED5
        ret                             ; 4ED6

; ---- glyph_run   4ED7h  (파일 00ED7h)
; 1bpp 글자 B개를 페이지 1의 타일 시트에 이어 그린다.
; 입력: HL = 글자 자료(하나에 8바이트), D = X, E = Y, B = 개수, C = 색(아래 루틴 참고)
; 호출: load_font_tiles, load_font_tiles_extra, 뱅크 1 boot_logo_draw
glyph_run:
        call glyph_1bpp_to_vram         ; 4ED7  한 글자 그리기. HL은 다음 글자로
        call advance_tile_cursor        ; 4EDA  X += 8, 오른쪽 끝에서 다음 행으로
        djnz glyph_run                  ; 4EDD  남은 글자 반복
        ret                             ; 4EDF

; ---- glyph_1bpp_to_vram   4EE0h  (파일 00EE0h)
; 1bpp 글자 하나를 4bpp로 펼쳐 페이지 1에 쓴다. 출력: HL += 8, BC와 DE 보존. 파괴: AF, AF'
; 입력: HL = 글자 자료, D = X, E = Y, C = 색(상위 니블 = 비트 0의 색, 하위 니블 = 비트 1의 색)
glyph_1bpp_to_vram:
        push bc                         ; 4EE0
        push de                         ; 4EE1
        push hl                         ; 4EE2
        push de                         ; 4EE3
        call expand_glyph_1bpp_to_buffer; 4EE4  g_scratch에 4bpp 20h바이트로 펼침
        pop  de                         ; 4EE7
        ld   b,d                        ; 4EE8  D와 E를 바꾸어 DE = Y x 256 + X
        ld   d,e                        ; 4EE9
        ld   e,b                        ; 4EEA
        srl  d                          ; 4EEB  2로 나누어 Y x 80h + X / 2 = 페이지 안의 주소
        rr   e                          ; 4EED
        ld   a,d                        ; 4EEF
        add  a,080h                     ; 4EF0  8000h를 더해 페이지 1로
        ld   d,a                        ; 4EF2
        ld   hl,g_scratch               ; 4EF3  펼쳐 둔 글자
        call vdp_put_tile8              ; 4EF6  8x8 타일 하나를 VRAM에 쓴다
        pop  hl                         ; 4EF9
        ld   bc,00008h                  ; 4EFA  다음 글자 (8바이트)
        add  hl,bc                      ; 4EFD
        pop  de                         ; 4EFE
        pop  bc                         ; 4EFF
        ret                             ; 4F00

; ---- vdp_put_tile8   4F01h  (파일 00F01h)
; 4bpp 8x8 타일 하나를 VRAM에 쓴다. 입력: HL = 원본 20h바이트, DE = VRAM 주소
; 출력: HL += 20h, DE 보존. 파괴: AF, BC, AF'. 호출: glyph_1bpp_to_vram, L_4F16
vdp_put_tile8:
        push de                         ; 4F01
        ld   b,008h                     ; 4F02  8줄
L_4F04:
        push bc                         ; 4F04
        ld   bc,00004h                  ; 4F05  한 줄 = 4바이트 (8픽셀)
        call vdp_copy_to_vram           ; 4F08  한 줄 쓰기. HL만 나아가고 DE는 그대로
        ex   de,hl                      ; 4F0B
        ld   bc,00080h                  ; 4F0C  화면 한 줄 = 80h바이트
        add  hl,bc                      ; 4F0F  VRAM 주소를 한 줄 아래로
        ex   de,hl                      ; 4F10
        pop  bc                         ; 4F11
        djnz L_4F04                     ; 4F12  8줄 반복
        pop  de                         ; 4F14
        ret                             ; 4F15

; 4bpp 타일 B개를 타일 시트에 이어 쓴다. 입력: HL = 원본, DE = VRAM 주소, B = 개수
; 호출: 타일 펼치기 루틴들(50B2h, 510Bh, 516Ch, 5537h)이 여기로 점프한다. 반전판은 L_4C12
L_4F16:
        push bc                         ; 4F16  남은 타일 수 보관
        call vdp_put_tile8              ; 4F17
        ld   a,004h                     ; 4F1A  다음 타일 칸: 4바이트(8픽셀) 오른쪽
        add  a,e                        ; 4F1C
        cp   080h                       ; 4F1D  줄 끝(80h바이트)에 닿았는가
        jr   nz,L_4F26                  ; 4F1F
        ld   a,004h                     ; 4F21  다음 타일 행: 400h바이트(8줄) 아래
        add  a,d                        ; 4F23
        ld   d,a                        ; 4F24
        xor  a                          ; 4F25  행의 왼쪽 끝으로
L_4F26:
        ld   e,a                        ; 4F26
        pop  bc                         ; 4F27
        djnz L_4F16                     ; 4F28  남은 타일 반복
        ret                             ; 4F2A

; ---- vdp_put_tile16_unused   4F2Bh  (파일 00F2Bh)
; 4bpp 16x16 타일 하나를 VRAM에 쓴다. 입력: HL = 원본 80h바이트, DE = VRAM 주소
; 부르는 곳은 아래 vdp_put_tile16_run_unused뿐이고, 그 루틴의 호출자를 찾지 못함.
vdp_put_tile16_unused:
        push de                         ; 4F2B
        ld   b,010h                     ; 4F2C  16줄
L_4F2E:
        push bc                         ; 4F2E
        ld   bc,00008h                  ; 4F2F  한 줄 = 8바이트 (16픽셀)
        call vdp_copy_to_vram           ; 4F32  한 줄 쓰기
        ex   de,hl                      ; 4F35
        ld   bc,00080h                  ; 4F36  화면 한 줄 = 80h바이트
        add  hl,bc                      ; 4F39  VRAM 주소를 한 줄 아래로
        ex   de,hl                      ; 4F3A
        pop  bc                         ; 4F3B
        djnz L_4F2E                     ; 4F3C  16줄 반복
        pop  de                         ; 4F3E
        ret                             ; 4F3F

; ---- vdp_put_tile16_run_unused   4F40h  (파일 00F40h)
; 4bpp 16x16 타일 B개를 이어 쓴다. 호출하는 코드를 찾지 못함.
vdp_put_tile16_run_unused:
        push bc                         ; 4F40  남은 타일 수 보관
        call vdp_put_tile16_unused      ; 4F41
        ld   a,008h                     ; 4F44  다음 칸: 8바이트(16픽셀) 오른쪽
        add  a,e                        ; 4F46
        cp   080h                       ; 4F47  줄 끝(80h바이트)에 닿았는가
        jr   nz,L_4F50                  ; 4F49
        ld   a,008h                     ; 4F4B  다음 행: 800h바이트(16줄) 아래
        add  a,d                        ; 4F4D
        ld   d,a                        ; 4F4E
        xor  a                          ; 4F4F  행의 왼쪽 끝으로
L_4F50:
        ld   e,a                        ; 4F50
        pop  bc                         ; 4F51
        djnz vdp_put_tile16_run_unused  ; 4F52  남은 타일 반복
        ret                             ; 4F54

; ---- expand_glyph_1bpp_to_buffer   4F55h  (파일 00F55h)
; 1bpp 글자 8바이트를 4bpp 20h바이트로 펼쳐 g_scratch(E800h)에 쓴다.
; 입력: HL = 글자 자료, C = 색(상위 니블 = 비트 0의 색, 하위 니블 = 비트 1의 색). 파괴: AF, B, DE, HL
; 호출: glyph_1bpp_to_vram
expand_glyph_1bpp_to_buffer:
        ld   b,008h                     ; 4F55  글자 8줄
        ld   de,g_scratch               ; 4F57  펼칠 버퍼
L_4F5A:
        push bc                         ; 4F5A
        push hl                         ; 4F5B
        ex   de,hl                      ; 4F5C  HL = 버퍼, DE = 글자 자료
        ld   a,(de)                     ; 4F5D  이 줄의 8픽셀
        ld   d,a                        ; 4F5E  D = 남은 픽셀 비트 (왼쪽이 bit7)
        ld   b,004h                     ; 4F5F  버퍼 4바이트 = 8픽셀
L_4F61:
        ld   a,c                        ; 4F61
        and  00fh                       ; 4F62  우선 비트 1의 색으로 둔다
        rl   d                          ; 4F64  왼쪽 픽셀을 carry로
        jr   c,L_4F6D                   ; 4F66  비트가 1이면 그 색 그대로
        xor  c                          ; 4F68  비트가 0: C의 상위 니블만 남김
        rrca                            ; 4F69  그 색을 하위 니블로 내림
        rrca                            ; 4F6A
        rrca                            ; 4F6B
        rrca                            ; 4F6C
L_4F6D:
        rld                             ; 4F6D  색 니블을 버퍼 바이트의 하위로 밀어 넣음
        ld   a,c                        ; 4F6F
        and  00fh                       ; 4F70  우선 비트 1의 색으로 둔다
        rl   d                          ; 4F72  오른쪽 픽셀을 carry로
        jr   c,L_4F7B                   ; 4F74  비트가 1이면 그 색 그대로
        xor  c                          ; 4F76  비트가 0: C의 상위 니블만 남김
        rrca                            ; 4F77  그 색을 하위 니블로 내림
        rrca                            ; 4F78
        rrca                            ; 4F79
        rrca                            ; 4F7A
L_4F7B:
        rld                             ; 4F7B  앞 픽셀은 상위로 올라가고 이 픽셀이 하위로
        inc  hl                         ; 4F7D
        djnz L_4F61                     ; 4F7E  버퍼 4바이트를 채울 때까지
        ex   de,hl                      ; 4F80  DE = 버퍼의 다음 줄
        pop  hl                         ; 4F81
        inc  hl                         ; 4F82  글자의 다음 줄
        pop  bc                         ; 4F83
        djnz L_4F5A                     ; 4F84  글자 8줄 반복
        ret                             ; 4F86

; ---- draw_text_list   4F87h  (파일 00F87h)
; 텍스트 목록을 화면(페이지 0)에 그린다. 스크롤은 더하지 않는다.
; 목록 형식: x, y, 문자들. 0 = 빈칸, FEh = 새 x,y가 이어짐, FFh = 끝.
; 입력: HL = 목록. 출력: HL = FFh 다음 주소, DE = 마지막 글자 다음 좌표. 파괴: AF, BC, AF'
; 타이틀·동반 카트리지 메뉴(뱅크 0)와 저장·불러오기 화면(뱅크 9)이 부른다.
draw_text_list:
        ld   c,0ffh                     ; 4F87  문자 마스크 FFh: 문자 코드를 그대로 쓴다
        jr   L_4F8D                     ; 4F89  아래 지우기 진입점의 마스크 설정을 건너뜀

; ---- erase_text_list   4F8Bh  (파일 00F8Bh)
; 같은 목록을 읽되 모든 문자를 코드 0(빈칸)으로 그려 글을 지운다.
; 입력: HL = 목록. 나머지는 draw_text_list와 같다.
; 주의: 목록에 FEh가 있으면 draw_text_list로 돌아가 마스크가 FFh가 되므로, 둘째 줄부터는 지우지 않고 그린다.
erase_text_list:
        ld   c,000h                     ; 4F8B  문자 마스크 0: 모든 문자가 빈칸이 됨
L_4F8D:
        ld   d,(hl)                     ; 4F8D  D = 첫 글자의 x
        inc  hl                         ; 4F8E
        ld   e,(hl)                     ; 4F8F  E = 첫 글자의 y
        inc  hl                         ; 4F90

; 문자 하나씩 처리하는 반복부. 제어 코드는 B를 1씩 늘려 0이 되는지로 가려낸다.
L_4F91:
        ld   a,(hl)                     ; 4F91  다음 문자 또는 제어 코드
        inc  hl                         ; 4F92
        ld   b,a                        ; 4F93  제어 코드 검사용 복사본 (A는 문자로 남김)
        inc  b                          ; 4F94  FFh였으면 0이 됨
        ret  z                          ; 4F95  FFh = 목록 끝
        inc  b                          ; 4F96  FEh였으면 여기서 0
        jr   z,draw_text_list           ; 4F97  FEh = 새 좌표부터 다시 (마스크도 FFh로 되돌아감)
        and  c                          ; 4F99  마스크 적용: 지우기면 0
        call draw_char                  ; 4F9A  (D,E)에 8x8 한 글자
        ld   a,d                        ; 4F9D
        add  a,008h                     ; 4F9E  다음 글자 칸 (x += 8)
        ld   d,a                        ; 4FA0
        jr   L_4F91                     ; 4FA1  다음 문자로

; ---- draw_char   4FA3h  (파일 00FA3h)
; 글자 하나(8x8)를 페이지 1의 글꼴에서 페이지 0의 (D,E)로 복사한다. HMMM이라 배경까지 덮는다.
; 입력: A = 문자 코드, D = x, E = y. 보존: BC, DE, HL. 파괴: AF, AF'
; 글꼴 위치: 문자 코드 + 10h를 타일 번호로 보고, 시트 y에 60h를 더한 곳. '0'(30h)은 (0,70h)이다.
; 코드 0은 페이지 1의 (0,0)에 있는 빈 글자를 복사한다.
draw_char:
        push bc                         ; 4FA3
        push hl                         ; 4FA4
        push de                         ; 4FA5
        or   a                          ; 4FA6  코드 0인가
        ld   h,a                        ; 4FA7  코드 0이면 원본 x = 0
        jr   z,L_4FB1                   ; 4FA8  0이면 A도 0이라 원본 y = 0
        add  a,010h                     ; 4FAA  글꼴은 타일 번호로 10h칸 뒤에 놓여 있음
        call tile_index_to_sheet_xy     ; 4FAC  H = 시트 x, A = 시트 y
        add  a,060h                     ; 4FAF  글꼴 영역은 y 60h만큼 아래
L_4FB1:
        ld   l,a                        ; 4FB1  L = 원본 y
        ld   bc,00808h                  ; 4FB2  크기 8x8
        ld   a,001h                     ; 4FB5  원본 페이지 1, 대상 페이지 0
        call vdp_copy_rect              ; 4FB7  VDP HMMM 명령 (바이트 단위 고속 복사)
        pop  de                         ; 4FBA
        pop  hl                         ; 4FBB
        pop  bc                         ; 4FBC
        ret                             ; 4FBD

; ---- draw_text_list_scrolled   4FBEh  (파일 00FBEh)
; draw_text_list와 같은 일을 하되 y에 g_vscroll_px를 더해, 스크롤된 화면의 제 위치에 그린다.
; 글자의 색 0은 투명하게 처리되고, 제어 코드 FDh(상대 이동)를 더 쓸 수 있다.
; 입력: HL = 목록. 출력: HL = FFh 다음 주소. 파괴: AF, BC, DE, AF'
; 게임 오버·일시정지(뱅크 0), 암호·엔딩(뱅크 6), 무기 구입 창(뱅크 9)이 부른다.
draw_text_list_scrolled:
        ld   c,0ffh                     ; 4FBE  문자 마스크 FFh: 그리기
        jr   L_4FC4                     ; 4FC0

; ---- erase_text_list_scrolled   4FC2h  (파일 00FC2h)
; 스크롤 좌표용 지우기. 문자마다 8x8을 색 15(FFh)로 칠한다.
; 입력: HL = 목록. draw_text_list_scrolled와 형식이 같다.
; 주의: 여기서도 FEh를 만나면 그리기로 바뀐다.
erase_text_list_scrolled:
        ld   c,000h                     ; 4FC2  문자 마스크 0: 지우기
L_4FC4:
        ld   d,(hl)                     ; 4FC4  D = 첫 글자의 x
        inc  hl                         ; 4FC5
        ld   e,(hl)                     ; 4FC6  E = y (화면 기준)
        inc  hl                         ; 4FC7

; ---- draw_text_run_scrolled   4FC8h  (파일 00FC8h)
; 스크롤 좌표용 문자 반복부. 좌표를 직접 정한 호출자는 이곳으로 들어온다.
; 입력: HL = 문자열, D = x, E = y, C = 문자 마스크(FFh 그리기, 0 지우기)
; 제어 코드: FFh 끝, FEh 새 x,y, FDh 뒤의 두 바이트를 x, y에 더함.
; 데모 자막(뱅크 1), 엔딩 자막과 암호 화면(뱅크 6), 무기 구입 창(뱅크 9)이 바로 부른다.
draw_text_run_scrolled:
        ld   a,(hl)                     ; 4FC8  다음 문자 또는 제어 코드
        inc  hl                         ; 4FC9
        ld   b,a                        ; 4FCA  제어 코드 검사용 복사본
        inc  b                          ; 4FCB  FFh 검사
        ret  z                          ; 4FCC  FFh = 끝
        inc  b                          ; 4FCD  FEh 검사
        jr   z,draw_text_list_scrolled  ; 4FCE  FEh = 새 좌표부터 다시 (마스크는 FFh가 됨)
        inc  b                          ; 4FD0  FDh 검사
        jr   z,L_4FDD                   ; 4FD1  FDh = 상대 이동
        and  c                          ; 4FD3  마스크 적용: 지우기면 0
        call draw_char_scrolled         ; 4FD4  스크롤을 더해 한 글자 그리기
        ld   a,d                        ; 4FD7
        add  a,008h                     ; 4FD8  다음 글자 칸 (x += 8)
        ld   d,a                        ; 4FDA
        jr   draw_text_run_scrolled     ; 4FDB  다음 문자로

; 제어 코드 FDh: 뒤따르는 dx, dy를 현재 좌표에 더한다. 8비트로 더하므로 음수 이동도 된다.
L_4FDD:
        ld   a,(hl)                     ; 4FDD  가로 이동량 dx
        add  a,d                        ; 4FDE  x에 dx를 더함
        ld   d,a                        ; 4FDF
        inc  hl                         ; 4FE0
        ld   a,(hl)                     ; 4FE1  세로 이동량 dy
        add  a,e                        ; 4FE2  y에 dy를 더함
        ld   e,a                        ; 4FE3
        inc  hl                         ; 4FE4
        jr   draw_text_run_scrolled     ; 4FE5  옮긴 좌표에서 이어서 처리

; ---- draw_char_scrolled   4FE7h  (파일 00FE7h)
; 글자 하나를 스크롤된 화면 위치에 그린다. 색 0 픽셀은 건너뛴다(투명 LMMM).
; 입력: A = 문자 코드, D = x, E = 화면 y. 보존: BC, DE, HL. 파괴: AF, AF'
; 코드 0은 글자를 복사하지 않고 8x8을 색 15로 칠한다. y가 256을 넘는 경우는 아래 루틴이 나눠 처리한다.
; draw_text_run_scrolled, draw_digit_advance, 뱅크 6의 메시지 출력이 쓴다.
draw_char_scrolled:
        push bc                         ; 4FE7
        push hl                         ; 4FE8
        push de                         ; 4FE9
        or   a                          ; 4FEA  코드 0(빈칸)인가
        ld   h,a                        ; 4FEB
        jr   z,L_5005                   ; 4FEC  빈칸은 색칠로 처리
        add  a,010h                     ; 4FEE  글꼴은 타일 번호로 10h칸 뒤
        call tile_index_to_sheet_xy     ; 4FF0  H = 시트 x, A = 시트 y
        add  a,060h                     ; 4FF3  글꼴 영역은 y 60h만큼 아래
        ld   l,a                        ; 4FF5
        ld   bc,00808h                  ; 4FF6  크기 8x8
        ld   a,(g_vscroll_px)           ; 4FF9  화면 y를 VRAM y로 바꾸기
        add  a,e                        ; 4FFC
        ld   e,a                        ; 4FFD  E = 스크롤을 더한 대상 y
        ld   a,048h                     ; 4FFE  페이지 1 -> 0, 논리 연산 TIMP (색 0은 투명)
        call vdp_copy_logical_wrap_dy   ; 5000  아래쪽 경계를 넘으면 둘로 나눠 복사
        jr   L_5015                     ; 5003

; 빈칸: 해당 칸을 색 15로 칠한다.
L_5005:
        ld   a,(g_vscroll_px)           ; 5005  화면 y를 VRAM y로 바꾸기
        add  a,e                        ; 5008
        ld   e,a                        ; 5009
        ex   de,hl                      ; 500A  H = x, L = y (채우기 루틴의 인자 순서)
        ld   a,0ffh                     ; 500B  두 픽셀 모두 색 15
        ld   d,000h                     ; 500D  대상 페이지 0
        ld   bc,00808h                  ; 500F  크기 8x8
        call vdp_fill_rect_wrap_dy      ; 5012  아래쪽 경계를 넘으면 둘로 나눠 채움
L_5015:
        pop  de                         ; 5015
        pop  hl                         ; 5016
        pop  bc                         ; 5017
        ret                             ; 5018

; ---- draw_char_repeat   5019h  (파일 01019h)
; 같은 글자를 B개 이어 그린다. 줄 끝에 닿으면 다음 줄로 넘어간다.
; 입력: A = 문자 코드, B = 개수, DE = 좌표. 출력: DE = 다음 좌표
; 호출하는 코드를 찾지 못함.
draw_char_repeat:
        push af                         ; 5019  문자 코드 보관
        call draw_char                  ; 501A  (D,E)에 한 글자
        call advance_tile_cursor        ; 501D  다음 칸, 줄 끝이면 다음 줄
        pop  af                         ; 5020
        djnz draw_char_repeat           ; 5021  B개 반복
        ret                             ; 5023

; 타일 하나(8x8)를 시트에서 (D,E)로 복사한다. 페이지는 g_vdp_copy_page가 정한다.
; 입력: A = 타일 번호, D = x, E = y. 보존: BC, DE, HL. 파괴: AF, AF'
; draw_map_tile과 draw_tile_snapped8_scrolled의 끝부분이다.
L_5024:
        push bc                         ; 5024
        push hl                         ; 5025
        push de                         ; 5026
        call tile_index_to_sheet_xy     ; 5027  H = 시트 x, L = 시트 y
        ld   bc,00808h                  ; 502A  크기 8x8
        ld   a,(g_vdp_copy_page)        ; 502D  보통 1(페이지 1 -> 0), 엔딩에서는 5(페이지 1 -> 1)
        call vdp_copy_rect              ; 5030  VDP HMMM 명령
        pop  de                         ; 5033
        pop  hl                         ; 5034
        pop  bc                         ; 5035
        ret                             ; 5036

; 타일 하나를 색 0을 투명하게 하여 페이지 1에서 페이지 0으로 복사한다.
; 입력: A = 타일 번호, D = x, E = VRAM y. 보존: BC, DE, HL
; draw_tile_transparent_scrolled가 점프해 온다.
L_5037:
        push bc                         ; 5037
        push hl                         ; 5038
        push de                         ; 5039
        call tile_index_to_sheet_xy     ; 503A  H = 시트 x, L = 시트 y
        ld   bc,00808h                  ; 503D  크기 8x8
        ld   a,048h                     ; 5040  페이지 1 -> 0, 논리 연산 TIMP (색 0은 투명)
        call vdp_copy_logical_wrap_dy   ; 5042  아래쪽 경계를 넘으면 둘로 나눠 복사
        pop  de                         ; 5045
        pop  hl                         ; 5046
        pop  bc                         ; 5047
        ret                             ; 5048

; ---- copy_tile_to_page1   5049h  (파일 01049h)
; 타일 하나를 페이지 1에서 페이지 1의 (D,E)로 복사한다.
; 입력: A = 타일 번호, D = x, E = y. 보존: BC, DE, HL
; 뱅크 1 6724h가 부른다.
copy_tile_to_page1:
        push bc                         ; 5049
        push hl                         ; 504A
        push de                         ; 504B
        call tile_index_to_sheet_xy     ; 504C  H = 시트 x, L = 시트 y
        ld   bc,00808h                  ; 504F  크기 8x8
        ld   a,005h                     ; 5052  원본·대상 모두 페이지 1 (bit0~1 원본, bit2~3 대상)
        call vdp_copy_rect              ; 5054  VDP HMMM 명령
        pop  de                         ; 5057
        pop  hl                         ; 5058
        pop  bc                         ; 5059
        ret                             ; 505A

; 32x8 조각을 페이지 1에서 페이지 0의 (D,E)로 복사한다.
; 입력: A = 타일 번호(D0h 이상일 때만 불림), D = x, E = y. 보존: BC, DE, HL
; n = A - CCh로 두고 원본 x = (n 나머지 8) * 32, y = 30h + (n / 8) * 8.
; L_588A만 점프해 오며, 그 조건인 g_map_wide_tile_flag의 bit0을 켜는 코드를 찾지 못했다.
L_505B:
        push bc                         ; 505B
        push hl                         ; 505C
        push de                         ; 505D
        sub  0cch                       ; 505E  n = 타일 번호 - CCh
        ld   h,a                        ; 5060
        and  0f8h                       ; 5061  n / 8 줄, 한 줄이 8픽셀
        add  a,030h                     ; 5063  조각 그림은 y = 30h부터
        ld   l,a                        ; 5065  L = 원본 y
        ld   a,h                        ; 5066  다시 n
        and  007h                       ; 5067  줄 안의 조각 번호 0~7
        add  a,a                        ; 5069  여기부터 다섯 번 더해 32를 곱함 (조각 폭)
        add  a,a                        ; 506A
        add  a,a                        ; 506B
        add  a,a                        ; 506C
        add  a,a                        ; 506D
        ld   h,a                        ; 506E  H = 원본 x
        ld   bc,02008h                  ; 506F  크기 32x8
        ld   a,001h                     ; 5072  페이지 1 -> 0
        call vdp_copy_rect              ; 5074  VDP HMMM 명령
        pop  de                         ; 5077
        pop  hl                         ; 5078
        pop  bc                         ; 5079
        ret                             ; 507A

; ---- tile_index_to_sheet_xy   507Bh  (파일 0107Bh)
; 타일 번호를 그림 시트의 픽셀 좌표로 바꾼다. 시트는 한 줄에 8x8 타일 32개다.
; 입력: A = 타일 번호. 출력: H = (A 나머지 32) * 8, L = A = (A / 32) * 8. 파괴: B, F
; g_sheet_y_offset_flag가 0이 아니면 y에서 30h를 뺀다. 이 값은 King Kong 2와 함께 부팅할 때만 1이다.
tile_index_to_sheet_xy:
        ld   b,a                        ; 507B  타일 번호 보관
        and  01fh                       ; 507C  줄 안의 칸 번호 0~31
        add  a,a                        ; 507E  아래까지 세 번 더해 8을 곱함
        add  a,a                        ; 507F
        add  a,a                        ; 5080
        ld   h,a                        ; 5081  H = 시트 x
        ld   a,b                        ; 5082
        and  0e0h                       ; 5083  줄 번호가 bit5~7에 있음
        rrca                            ; 5085  두 번 밀면 (A / 32) * 8
        rrca                            ; 5086
        ld   l,a                        ; 5087  L = 시트 y
        ld   a,(g_sheet_y_offset_flag)  ; 5088  동반 카트리지 화면에서 시트가 위로 올라가 있는지
        and  a                          ; 508B
        jr   z,L_5093                   ; 508C  보통은 그대로
        ld   a,l                        ; 508E
        sub  030h                       ; 508F  y를 30h(48픽셀) 올림
        ld   l,a                        ; 5091
        ret                             ; 5092
L_5093:
        ld   a,l                        ; 5093  A에도 y를 돌려줌
        ret                             ; 5094

; ---- advance_tile_cursor   5095h  (파일 01095h)
; 타일 좌표를 한 칸 오른쪽으로 옮긴다. x가 256을 넘어 0이 되면 y를 8 늘린다.
; 입출력: D = x, E = y. 파괴: AF
; glyph_run, 지도 그리기 루틴, 뱅크 1 6727h가 쓴다.
advance_tile_cursor:
        ld   a,d                        ; 5095
        add  a,008h                     ; 5096  한 칸(8픽셀) 오른쪽으로
        ld   d,a                        ; 5098
        ret  nz                         ; 5099  줄이 남았으면 끝
        ld   a,e                        ; 509A
        add  a,008h                     ; 509B  x가 0으로 돌아왔으면 y += 8
        ld   e,a                        ; 509D
        ret                             ; 509E

; 1bpp 타일 B개를 g_scratch에 4bpp로 펼친 뒤 VRAM에 올린다.
; 입력: HL = 원본, DE = VRAM 주소, B = 개수(최대 40h)
; 펼치는 동안 HL'가 출력 위치다. tile_decode_1bpp에서 점프해 온다.
L_509F:
        push bc                         ; 509F
        push de                         ; 50A0
        exx                             ; 50A1
        ld   hl,g_scratch               ; 50A2  HL' = 펼친 결과를 쓸 버퍼
        exx                             ; 50A5
L_50A6:
        push bc                         ; 50A6  남은 타일 수 보관
        call tiles_expand_1bpp          ; 50A7  타일 하나(8바이트 -> 32바이트)
        pop  bc                         ; 50AA
        djnz L_50A6                     ; 50AB  타일 B개 반복
        pop  de                         ; 50AD
        pop  bc                         ; 50AE
        ld   hl,g_scratch               ; 50AF  이제 버퍼가 원본
        jp   L_4F16                     ; 50B2  4bpp 타일 B개를 VRAM으로 올리고 복귀

; 509Fh와 같지만 마지막에 좌우를 뒤집어 올린다.
; 입력: HL = 원본, DE = VRAM 주소, B = 개수(최대 40h). tile_decode_1bpp_mirrored에서 온다.
L_50B5:
        push bc                         ; 50B5
        push de                         ; 50B6
        exx                             ; 50B7
        ld   hl,g_scratch               ; 50B8  HL' = 펼친 결과를 쓸 버퍼
        exx                             ; 50BB
L_50BC:
        push bc                         ; 50BC
        call tiles_expand_1bpp          ; 50BD  타일 하나(8바이트 -> 32바이트)
        pop  bc                         ; 50C0
        djnz L_50BC                     ; 50C1  타일 B개 반복
        pop  de                         ; 50C3
        pop  bc                         ; 50C4
        ld   hl,g_scratch               ; 50C5  이제 버퍼가 원본
        jp   L_4C12                     ; 50C8  좌우 반전하며 VRAM으로 올리고 복귀

; ---- tiles_expand_1bpp   50CBh  (파일 010CBh)
; 1bpp 타일 하나(8행, 8바이트)를 4bpp 32바이트로 펼친다.
; 입력: HL = 원본, HL' = 출력. 둘 다 다음 위치로 나아간다. 파괴: AF, BC, E, C', DE'
tiles_expand_1bpp:
        ld   b,008h                     ; 50CB  8행
L_50CD:
        ld   e,(hl)                     ; 50CD  한 행의 픽셀 8개
        inc  hl                         ; 50CE
        push bc                         ; 50CF
        call expand_1bpp_byte_to_4bpp   ; 50D0  1바이트 -> 4바이트
        pop  bc                         ; 50D3
        djnz L_50CD                     ; 50D4  8행 반복
        ret                             ; 50D6

; ---- expand_1bpp_byte_to_4bpp   50D7h  (파일 010D7h)
; 한 행 8비트를 픽셀 두 개씩 묶어 4바이트로 만든다. 색은 g_tile_color_map(C500h)에서 찾는다.
; 입력: E = 행 비트(bit7이 왼쪽), HL' = 출력. 비트 0/1이 색표의 항목 0/1이 된다.
expand_1bpp_byte_to_4bpp:
        ld   b,004h                     ; 50D7  출력 4바이트, 바이트마다 픽셀 2개
L_50D9:
        xor  a                          ; 50D9  A와 CF를 함께 지움
        rl   e                          ; 50DA  왼쪽 픽셀 비트를 CF로
        rla                             ; 50DC  A = 색 번호 0 또는 1
        exx                             ; 50DD
        ld   e,a                        ; 50DE  색표의 하위 주소
        ld   d,0c5h                     ; 50DF  C5h = g_tile_color_map의 상위 바이트
        ld   a,(de)                     ; 50E1  실제 색(0~15)
        add  a,a                        ; 50E2  아래까지 네 번 더해 상위 4비트로 옮김
        add  a,a                        ; 50E3
        add  a,a                        ; 50E4
        add  a,a                        ; 50E5
        ld   c,a                        ; 50E6  왼쪽 픽셀 색 보관
        exx                             ; 50E7
        xor  a                          ; 50E8  다음 픽셀을 위해 A와 CF를 지움
        rl   e                          ; 50E9  오른쪽 픽셀 비트를 CF로
        rla                             ; 50EB  A = 색 번호 0 또는 1
        exx                             ; 50EC
        ld   e,a                        ; 50ED
        ld   d,0c5h                     ; 50EE  같은 색표
        ld   a,(de)                     ; 50F0  오른쪽 픽셀의 실제 색
        or   c                          ; 50F1  왼쪽(상위)과 오른쪽(하위)을 합침
        ld   (hl),a                     ; 50F2  펼친 한 바이트 저장
        inc  hl                         ; 50F3
        exx                             ; 50F4
        djnz L_50D9                     ; 50F5  4바이트 반복
        ret                             ; 50F7

; 2bpp 타일 B개를 g_scratch에 4bpp로 펼친 뒤 VRAM에 올린다.
; 입력: HL = 원본, DE = VRAM 주소, B = 개수(최대 40h). tile_decode_2bpp에서 온다.
L_50F8:
        push bc                         ; 50F8
        push de                         ; 50F9
        exx                             ; 50FA
        ld   hl,g_scratch               ; 50FB  HL' = 펼친 결과를 쓸 버퍼
        exx                             ; 50FE
L_50FF:
        push bc                         ; 50FF
        call tiles_expand_2bpp          ; 5100  타일 하나(16바이트 -> 32바이트)
        pop  bc                         ; 5103
        djnz L_50FF                     ; 5104  타일 B개 반복
        pop  de                         ; 5106
        pop  bc                         ; 5107
        ld   hl,g_scratch               ; 5108  이제 버퍼가 원본
        jp   L_4F16                     ; 510B  VRAM으로 올리고 복귀

; 50F8h와 같지만 좌우를 뒤집어 올린다. tile_decode_2bpp_mirrored에서 온다.
L_510E:
        push bc                         ; 510E
        push de                         ; 510F
        exx                             ; 5110
        ld   hl,g_scratch               ; 5111  HL' = 펼친 결과를 쓸 버퍼
        exx                             ; 5114
L_5115:
        push bc                         ; 5115
        call tiles_expand_2bpp          ; 5116  타일 하나(16바이트 -> 32바이트)
        pop  bc                         ; 5119
        djnz L_5115                     ; 511A  타일 B개 반복
        pop  de                         ; 511C
        pop  bc                         ; 511D
        ld   hl,g_scratch               ; 511E  이제 버퍼가 원본
        jp   L_4C12                     ; 5121  좌우 반전하며 VRAM으로 올리고 복귀

; ---- tiles_expand_2bpp   5124h  (파일 01124h)
; 2bpp 타일 하나(8행, 16바이트)를 4bpp 32바이트로 펼친다.
; 입력: HL = 원본, HL' = 출력. 둘 다 다음 위치로 나아간다.
tiles_expand_2bpp:
        ld   b,008h                     ; 5124  8행
L_5126:
        push bc                         ; 5126
        call expand_2bpp_row_to_4bpp    ; 5127  한 행 2바이트 -> 4바이트
        pop  bc                         ; 512A
        djnz L_5126                     ; 512B  8행 반복
        ret                             ; 512D

; ---- expand_2bpp_row_to_4bpp   512Eh  (파일 0112Eh)
; 2bpp 한 행(플레인 2바이트)을 4바이트로 펼친다. 색 번호 0~3을 g_tile_color_map으로 바꾼다.
; 입력: HL = 원본, HL' = 출력. 첫 바이트가 색 번호의 bit0, 둘째 바이트가 bit1이다.
; 파괴: AF, B, DE, C', DE'
expand_2bpp_row_to_4bpp:
        ld   b,004h                     ; 512E  출력 4바이트, 바이트마다 픽셀 2개
        ld   e,(hl)                     ; 5130  E = 플레인 0 (색 번호 bit0)
        inc  hl                         ; 5131
        ld   d,(hl)                     ; 5132  D = 플레인 1 (색 번호 bit1)
        inc  hl                         ; 5133
L_5134:
        xor  a                          ; 5134  A와 CF를 함께 지움
        rl   d                          ; 5135  왼쪽 픽셀의 bit1부터 꺼냄
        rla                             ; 5137
        rl   e                          ; 5138  이어서 bit0
        rla                             ; 513A  A = 색 번호 0~3
        exx                             ; 513B
        ld   e,a                        ; 513C  색표의 하위 주소
        ld   d,0c5h                     ; 513D  C5h = g_tile_color_map의 상위 바이트
        ld   a,(de)                     ; 513F  실제 색(0~15)
        add  a,a                        ; 5140  아래까지 네 번 더해 상위 4비트로 옮김
        add  a,a                        ; 5141
        add  a,a                        ; 5142
        add  a,a                        ; 5143
        ld   c,a                        ; 5144  왼쪽 픽셀 색 보관
        exx                             ; 5145
        xor  a                          ; 5146  다음 픽셀을 위해 A와 CF를 지움
        rl   d                          ; 5147  오른쪽 픽셀의 bit1
        rla                             ; 5149
        rl   e                          ; 514A  오른쪽 픽셀의 bit0
        rla                             ; 514C  A = 색 번호 0~3
        exx                             ; 514D
        ld   e,a                        ; 514E
        ld   d,0c5h                     ; 514F  같은 색표
        ld   a,(de)                     ; 5151  오른쪽 픽셀의 실제 색
        or   c                          ; 5152  두 픽셀을 한 바이트로 합침
        ld   (hl),a                     ; 5153  펼친 한 바이트 저장
        inc  hl                         ; 5154
        exx                             ; 5155
        djnz L_5134                     ; 5156  4바이트 반복
        ret                             ; 5158

; 3bpp 타일 B개를 g_scratch에 4bpp로 펼친 뒤 VRAM에 올린다.
; 입력: HL = 원본, DE = VRAM 주소, B = 개수(최대 40h). tile_decode_3bpp에서 온다.
L_5159:
        push bc                         ; 5159
        push de                         ; 515A
        exx                             ; 515B
        ld   hl,g_scratch               ; 515C  HL' = 펼친 결과를 쓸 버퍼
        exx                             ; 515F
L_5160:
        push bc                         ; 5160
        call tiles_expand_3bpp          ; 5161  타일 하나(24바이트 -> 32바이트)
        pop  bc                         ; 5164
        djnz L_5160                     ; 5165  타일 B개 반복
        pop  de                         ; 5167
        pop  bc                         ; 5168
        ld   hl,g_scratch               ; 5169  이제 버퍼가 원본
        jp   L_4F16                     ; 516C  VRAM으로 올리고 복귀

; 5159h와 같지만 좌우를 뒤집어 올린다. tile_decode_3bpp_mirrored에서 온다.
L_516F:
        push bc                         ; 516F
        push de                         ; 5170
        exx                             ; 5171
        ld   hl,g_scratch               ; 5172  HL' = 펼친 결과를 쓸 버퍼
        exx                             ; 5175
L_5176:
        push bc                         ; 5176
        call tiles_expand_3bpp          ; 5177  타일 하나(24바이트 -> 32바이트)
        pop  bc                         ; 517A
        djnz L_5176                     ; 517B  타일 B개 반복
        pop  de                         ; 517D
        pop  bc                         ; 517E
        ld   hl,g_scratch               ; 517F  이제 버퍼가 원본
        jp   L_4C12                     ; 5182  좌우 반전하며 VRAM으로 올리고 복귀

; ---- tiles_expand_3bpp   5185h  (파일 01185h)
; 3bpp 타일 하나(8행, 24바이트)를 4bpp 32바이트로 펼친다.
; 입력: HL = 원본, HL' = 출력. 둘 다 다음 위치로 나아간다.
tiles_expand_3bpp:
        ld   b,008h                     ; 5185  8행
L_5187:
        push bc                         ; 5187
        call tile_row_expand_3bpp       ; 5188  한 행 3바이트 -> 4바이트
        pop  bc                         ; 518B
        djnz L_5187                     ; 518C  8행 반복
        ret                             ; 518E

; ---- tile_row_expand_3bpp   518Fh  (파일 0118Fh)
; 3bpp 한 행(플레인 3바이트)을 4바이트로 펼친다. 색 번호 0~7을 g_tile_color_map으로 바꾼다.
; 입력: HL = 원본, HL' = 출력. 바이트 순서대로 색 번호의 bit0, bit1, bit2이다.
; 파괴: AF, BC, DE, C', DE'
tile_row_expand_3bpp:
        ld   b,004h                     ; 518F  출력 4바이트, 바이트마다 픽셀 2개
        ld   e,(hl)                     ; 5191  E = 플레인 0 (색 번호 bit0)
        inc  hl                         ; 5192
        ld   d,(hl)                     ; 5193  D = 플레인 1 (색 번호 bit1)
        inc  hl                         ; 5194
        ld   c,(hl)                     ; 5195  C = 플레인 2 (색 번호 bit2)
        inc  hl                         ; 5196
L_5197:
        xor  a                          ; 5197  A와 CF를 함께 지움
        rl   c                          ; 5198  왼쪽 픽셀의 bit2
        rla                             ; 519A
        rl   d                          ; 519B  왼쪽 픽셀의 bit1
        rla                             ; 519D
        rl   e                          ; 519E  왼쪽 픽셀의 bit0
        rla                             ; 51A0  A = 색 번호 0~7
        exx                             ; 51A1
        ld   e,a                        ; 51A2
        ld   d,0c5h                     ; 51A3  C5h = g_tile_color_map의 상위 바이트
        ld   a,(de)                     ; 51A5  실제 색(0~15)
        add  a,a                        ; 51A6  아래까지 네 번 더해 상위 4비트로 옮김
        add  a,a                        ; 51A7
        add  a,a                        ; 51A8
        add  a,a                        ; 51A9
        ld   c,a                        ; 51AA  C'에 보관 (플레인 2가 든 C와는 다른 레지스터)
        exx                             ; 51AB
        xor  a                          ; 51AC  다음 픽셀을 위해 A와 CF를 지움
        rl   c                          ; 51AD  오른쪽 픽셀의 bit2
        rla                             ; 51AF
        rl   d                          ; 51B0  오른쪽 픽셀의 bit1
        rla                             ; 51B2
        rl   e                          ; 51B3  오른쪽 픽셀의 bit0
        rla                             ; 51B5  A = 색 번호 0~7
        exx                             ; 51B6
        ld   e,a                        ; 51B7
        ld   d,0c5h                     ; 51B8  같은 색표
        ld   a,(de)                     ; 51BA  오른쪽 픽셀의 실제 색
        or   c                          ; 51BB  두 픽셀을 한 바이트로 합침
        ld   (hl),a                     ; 51BC  펼친 한 바이트 저장
        inc  hl                         ; 51BD
        exx                             ; 51BE
        djnz L_5197                     ; 51BF  4바이트 반복
        ret                             ; 51C1

; ---- copy_tile_rect_to_ring   51C2h  (파일 011C2h)
; 타일 번호 사각형을 배경 지도 링 버퍼(g_map_ring)에 복사한다. 화면에는 그리지 않는다.
; 입력: HL = 타일 번호들, B = 가로 칸, C = 세로 칸, D = 화면 x, E = 화면 y(픽셀)
; 뱅크 6의 엔딩(AFC3h)이 점프해 온다.
copy_tile_rect_to_ring:
        push hl                         ; 51C2  원본 주소는 51CFh에서 DE로 꺼냄
        call screen_to_ring_addr        ; 51C3  HL = E000h + ((y + 스크롤) / 8) * 32 + x / 8
        jr   L_51CF                     ; 51C6  복사 부분은 아래 루틴과 공통

; ---- copy_tile_rect_to_buffer_ea00   51C8h  (파일 011C8h)
; 타일 번호 사각형을 g_probes(EA00h)부터의 32칸 폭 임시 버퍼에 복사한다. 스크롤은 더하지 않는다.
; 입력: HL = 타일 번호들, B = 가로 칸, C = 세로 칸, D = x, E = y(픽셀). 파괴: AF, BC, DE, HL, AF'
; 스테이지 지도(뱅크 2 83E1h)와 메시지 창(뱅크 6 BBA8h)이 부른다.
copy_tile_rect_to_buffer_ea00:
        push hl                         ; 51C8
        ld   hl,g_probes                ; 51C9  충돌 상자 영역을 화면 버퍼로 빌려 씀
        call add_tile_offset_from_xy    ; 51CC  목적지 칸 주소: (y / 8) * 32 + x / 8을 더함

; 위 두 루틴의 공통 복사부. 한 행을 끝낼 때마다 HL의 bit10을 지워 1KB 안에서 감는다.
; 링 버퍼는 E000h~E3FFh로 감긴다. EA00h 버퍼는 EC00h에 닿으면 EA00h가 아니라 E800h로 간다.
L_51CF:
        pop  de                         ; 51CF  DE = 원본
        ex   af,af'                     ; 51D0
        ld   a,b                        ; 51D1
        ex   af,af'                     ; 51D2  A' = 가로 칸 수 (행마다 다시 씀)
L_51D3:
        ex   af,af'                     ; 51D3
        ld   b,a                        ; 51D4  B = 이번 행의 칸 수
        ex   af,af'                     ; 51D5
        push hl                         ; 51D6  행의 시작 주소 보관
L_51D7:
        ld   a,(de)                     ; 51D7  타일 번호 하나 복사
        ld   (hl),a                     ; 51D8
        inc  hl                         ; 51D9
        inc  de                         ; 51DA
        djnz L_51D7                     ; 51DB  한 행의 칸 수만큼 반복
        pop  hl                         ; 51DD
        push de                         ; 51DE
        ld   de,00020h                  ; 51DF  버퍼 한 행은 32칸
        add  hl,de                      ; 51E2  다음 행의 같은 열
        pop  de                         ; 51E3
        res  2,h                        ; 51E4  1KB 경계를 넘으면 앞으로 되감음
        dec  c                          ; 51E6  남은 세로 칸 수
        jr   nz,L_51D3                  ; 51E7  행이 남았으면 다음 행
        ret                             ; 51E9

; ---- vdp_copy_logical_scrolled   51EAh  (파일 011EAh)
; 투명·논리 복사(LMMM)를 하되 대상 y에 g_vscroll_px를 더한다.
; 입력: A = 원본 페이지(bit6~7), 대상 페이지(bit4~5), 논리 연산(bit0~3)
; 입력: H,L = 원본 x,y, D,E = 대상 x와 화면 y, B,C = 폭과 높이. 파괴: AF, BC, DE, HL, AF'
; 지도 화면(뱅크 2), 메시지(뱅크 6), 무기 구입 창(뱅크 9)이 부른다.
vdp_copy_logical_scrolled:
        ex   af,af'                     ; 51EA  명령 인자를 A'에 보관
        ld   a,(g_vscroll_px)           ; 51EB  화면 y를 VRAM y로 바꾸기
        add  a,e                        ; 51EE
        ld   e,a                        ; 51EF  E = 스크롤을 더한 대상 y
        jr   L_51F4                     ; 51F0  A = 대상 y인 채로 공통부로

; ---- vdp_copy_logical_wrap_dy   51F2h  (파일 011F2h)
; LMMM 복사. 대상 y + 높이가 256을 넘으면 위아래 두 번으로 나눈다.
; 입력은 51EAh와 같고, E는 스크롤을 이미 더한 VRAM y이다.
vdp_copy_logical_wrap_dy:
        ex   af,af'                     ; 51F2  명령 인자를 A'에 보관
        ld   a,e                        ; 51F3  대상 y

; 경계 검사. 합이 정확히 256이면 넘치지 않으므로 나누지 않는다.
L_51F4:
        add  a,c                        ; 51F4  대상 y + 높이
        jr   z,L_51F9                   ; 51F5  딱 256: 한 번에
        jr   c,L_51FD                   ; 51F7  256 초과: 둘로 나눔
L_51F9:
        ex   af,af'                     ; 51F9  명령 인자를 되돌림
        jp   vdp_copy_rect_logical      ; 51FA  한 번에 복사하고 복귀

; 나눠 복사: 먼저 y~255 부분, 다음에 y = 0부터 나머지.
L_51FD:
        ex   af,af'                     ; 51FD
        push af                         ; 51FE  둘째 복사를 위해 인자를 모두 보관
        push bc                         ; 51FF
        push de                         ; 5200
        push hl                         ; 5201
        ex   af,af'                     ; 5202
        ld   a,e                        ; 5203  대상 y
        neg                             ; 5204  256 - y: 화면 메모리 아래 끝까지 남은 줄 수
        ld   c,a                        ; 5206  첫 조각의 높이
        ex   af,af'                     ; 5207
        call vdp_copy_rect_logical      ; 5208  첫 조각 복사
        pop  hl                         ; 520B
        pop  de                         ; 520C
        pop  bc                         ; 520D
        pop  af                         ; 520E
        ex   af,af'                     ; 520F  명령 인자는 다시 A'로
        ld   a,e                        ; 5210  첫 조각의 높이를 다시 계산
        neg                             ; 5211
        add  a,l                        ; 5213  원본 y를 그만큼 내림
        ld   l,a                        ; 5214
        ld   a,e                        ; 5215
        add  a,c                        ; 5216  y + 높이 - 256 = 남은 높이
        ld   c,a                        ; 5217  C = 둘째 조각의 높이
        ld   e,000h                     ; 5218  둘째 조각은 대상 y = 0부터
        ex   af,af'                     ; 521A
        jp   vdp_copy_rect_logical      ; 521B  둘째 조각 복사 후 복귀

; ---- vdp_copy_rect_scrolled   521Eh  (파일 0121Eh)
; 고속 복사(HMMM)를 하되 대상 y에 g_vscroll_px를 더한다.
; 입력: A = 원본 페이지(bit0~1), 대상 페이지(bit2~3), HL 원본, DE 대상, BC 크기
; 호출하는 코드를 찾지 못함.
vdp_copy_rect_scrolled:
        ex   af,af'                     ; 521E  페이지 인자를 A'에 보관
        ld   a,(g_vscroll_px)           ; 521F  화면 y를 VRAM y로 바꾸기
        add  a,e                        ; 5222
        ld   e,a                        ; 5223  E = 스크롤을 더한 대상 y
        jr   L_5228                     ; 5224  경계 검사는 아래 루틴과 공통

; ---- vdp_copy_rect_wrap_dy   5226h  (파일 01226h)
; HMMM 복사. 대상 y + 높이가 256을 넘으면 두 번으로 나눈다.
; 입력: A = 원본 페이지(bit0~1), 대상 페이지(bit2~3), H,L = 원본 x,y, D,E = 대상 x,y, B,C = 폭, 높이
; 파괴: AF, BC, DE, HL, AF'. 창 닫기, 객체 B의 배경 복원, 지도 화면, 보스 4가 쓴다.
vdp_copy_rect_wrap_dy:
        ex   af,af'                     ; 5226  페이지 인자를 A'에 보관
        ld   a,e                        ; 5227  대상 y
L_5228:
        add  a,c                        ; 5228  대상 y + 높이
        jr   z,L_522D                   ; 5229  딱 256: 한 번에
        jr   c,L_5231                   ; 522B  256 초과: 둘로 나눔
L_522D:
        ex   af,af'                     ; 522D
        jp   vdp_copy_rect              ; 522E  한 번에 복사하고 복귀

; 나눠 복사: 대상 y~255 부분과 y = 0부터의 나머지.
L_5231:
        ex   af,af'                     ; 5231
        push af                         ; 5232  둘째 복사를 위해 인자를 모두 보관
        push bc                         ; 5233
        push de                         ; 5234
        push hl                         ; 5235
        ex   af,af'                     ; 5236
        ld   a,e                        ; 5237  대상 y
        neg                             ; 5238  256 - y = 첫 조각의 높이
        ld   c,a                        ; 523A
        ex   af,af'                     ; 523B
        call vdp_copy_rect              ; 523C  첫 조각 복사
        pop  hl                         ; 523F
        pop  de                         ; 5240
        pop  bc                         ; 5241
        pop  af                         ; 5242
        ex   af,af'                     ; 5243  페이지 인자는 다시 A'로
        ld   a,e                        ; 5244
        neg                             ; 5245  첫 조각의 높이
        add  a,l                        ; 5247  원본 y를 그만큼 내림
        ld   l,a                        ; 5248
        ld   a,e                        ; 5249
        add  a,c                        ; 524A  남은 높이 = y + 높이 - 256
        ld   c,a                        ; 524B  C = 둘째 조각의 높이
        ld   e,000h                     ; 524C  둘째 조각은 대상 y = 0부터
        ex   af,af'                     ; 524E
        jp   vdp_copy_rect              ; 524F  둘째 조각 복사 후 복귀

; ---- vdp_copy_rect_wrap_sy   5252h  (파일 01252h)
; HMMM 복사. 이번에는 원본 y + 높이가 256을 넘을 때 두 번으로 나눈다.
; 입력은 5226h와 같다. 스크롤된 화면을 다른 곳에 보관할 때(창 열기, 배경 저장) 쓴다.
vdp_copy_rect_wrap_sy:
        ex   af,af'                     ; 5252  페이지 인자를 A'에 보관
        ld   a,l                        ; 5253  원본 y
        add  a,c                        ; 5254  원본 y + 높이
        jr   z,L_5259                   ; 5255  딱 256: 한 번에
        jr   c,L_525D                   ; 5257  256 초과: 둘로 나눔
L_5259:
        ex   af,af'                     ; 5259
        jp   vdp_copy_rect              ; 525A  한 번에 복사하고 복귀

; 나눠 복사: 원본 y~255 부분과 y = 0부터의 나머지.
L_525D:
        ex   af,af'                     ; 525D
        push af                         ; 525E  둘째 복사를 위해 인자를 모두 보관
        push bc                         ; 525F
        push de                         ; 5260
        push hl                         ; 5261
        ex   af,af'                     ; 5262
        ld   a,l                        ; 5263  원본 y
        neg                             ; 5264  256 - y = 첫 조각의 높이
        ld   c,a                        ; 5266
        ex   af,af'                     ; 5267
        call vdp_copy_rect              ; 5268  첫 조각 복사
        pop  hl                         ; 526B
        pop  de                         ; 526C
        pop  bc                         ; 526D
        pop  af                         ; 526E
        ex   af,af'                     ; 526F  페이지 인자는 다시 A'로
        ld   a,l                        ; 5270
        neg                             ; 5271  첫 조각의 높이
        add  a,e                        ; 5273  대상 y를 그만큼 내림
        ld   e,a                        ; 5274
        ld   a,l                        ; 5275
        add  a,c                        ; 5276  남은 높이 = 원본 y + 높이 - 256
        ld   c,a                        ; 5277  C = 둘째 조각의 높이
        ld   l,000h                     ; 5278  둘째 조각은 원본 y = 0부터
        ex   af,af'                     ; 527A
        jp   vdp_copy_rect              ; 527B  둘째 조각 복사 후 복귀

; ---- vdp_fill_rect_wrap_dy   527Eh  (파일 0127Eh)
; 사각형을 한 색으로 채운다(HMMV). y + 높이가 256을 넘으면 두 번으로 나눈다.
; 입력: A = 색 바이트(픽셀 2개), H,L = x,y, D = 페이지, B,C = 폭, 높이. 파괴: AF, BC, HL, AF'
; 창 바탕, 빈칸 글자, 객체 B, 지도 화면이 쓴다.
vdp_fill_rect_wrap_dy:
        ex   af,af'                     ; 527E  색을 A'에 보관
        ld   a,l                        ; 527F  대상 y
        add  a,c                        ; 5280  대상 y + 높이
        jr   z,L_5285                   ; 5281  딱 256: 한 번에
        jr   c,L_5289                   ; 5283  256 초과: 둘로 나눔
L_5285:
        ex   af,af'                     ; 5285
        jp   vdp_fill_rect              ; 5286  한 번에 채우고 복귀

; 나눠 채우기: y~255 부분과 y = 0부터의 나머지.
L_5289:
        ex   af,af'                     ; 5289
        push af                         ; 528A  둘째 채우기를 위해 인자를 모두 보관
        push bc                         ; 528B
        push de                         ; 528C
        push hl                         ; 528D
        ex   af,af'                     ; 528E
        ld   a,l                        ; 528F  대상 y
        neg                             ; 5290  256 - y = 첫 조각의 높이
        ld   c,a                        ; 5292
        ex   af,af'                     ; 5293
        call vdp_fill_rect              ; 5294  첫 조각 채우기
        pop  hl                         ; 5297
        pop  de                         ; 5298
        pop  bc                         ; 5299
        pop  af                         ; 529A
        ex   af,af'                     ; 529B  색은 다시 A'로
        ld   a,l                        ; 529C  529Fh에서 바로 덮이는 불필요한 계산 (복사 루틴의 흔적으로 보임)
        neg                             ; 529D
        ld   a,l                        ; 529F  다시 대상 y
        add  a,c                        ; 52A0  남은 높이 = y + 높이 - 256
        ld   c,a                        ; 52A1  C = 둘째 조각의 높이
        ld   l,000h                     ; 52A2  둘째 조각은 y = 0부터
        ex   af,af'                     ; 52A4
        jp   vdp_fill_rect              ; 52A5  둘째 조각을 채우고 복귀

; ---- video_init   52A8h  (파일 012A8h)
; 부팅 때 화면을 초기화하고 스프라이트 표 주소와 복사 페이지의 첫 값을 정한다.
; 입력: 없음. cart_init이 한 번 부른다.
video_init:
        call video_mode_setup           ; 52A8  SCREEN 5와 VDP 레지스터 준비
        ld   hl,0f600h                  ; 52AB  스프라이트 속성표 F600h
        ld   (g_sat_attr_ptr),hl        ; 52AE
        ld   hl,0f400h                  ; 52B1  스프라이트 색표 F400h
        ld   (g_sat_color_ptr),hl       ; 52B4
        ld   a,001h                     ; 52B7  타일 복사는 페이지 1 -> 페이지 0
        ld   (g_vdp_copy_page),a        ; 52B9
        ret                             ; 52BC

; ---- video_mode_setup   52BDh  (파일 012BDh)
; PSG 소리를 끄고 SCREEN 5로 바꾼 뒤 VRAM 일부를 지우고 VDP 레지스터를 정한다.
; 끝나면 스프라이트를 모두 숨기고 화면을 켠다.
; 여기서 직접 지우는 곳은 페이지 0의 y 216~255와 페이지 1 전체다. 페이지 0의 나머지는 CHGMOD에 맡긴다.
video_mode_setup:
        xor  a                          ; 52BD
        ld   (g_snd_hold),a             ; 52BE  사운드 정지 표시 해제
        ld   a,0bfh                     ; 52C1  톤·노이즈를 모두 끔, 포트 A 입력, 포트 B 출력
        ld   (g_snd_mixer),a            ; 52C3  드라이버가 쓸 믹서 값도 같게
        ld   e,a                        ; 52C6
        ld   a,007h                     ; 52C7  PSG R7 = 믹서
        call WRTPSG                     ; 52C9
        call sprites_disable            ; 52CC  준비 중 스프라이트 표시 끔
        ld   a,00fh                     ; 52CF  테두리 색 15
        ld   (BDRCLR),a                 ; 52D1  CHGMOD가 쓸 테두리 색
        ld   a,005h                     ; 52D4  SCREEN 5 (256x212, 16색)
        call CHGMOD                     ; 52D6
        call screen_disable             ; 52D9  지우는 동안 화면을 끔
        xor  a                          ; 52DC  채울 색 0
        ld   h,a                        ; 52DD
        ld   l,0d8h                     ; 52DE  시작 위치 x = 0, y = 216
        ld   b,a                        ; 52E0  폭 0 = 256
        ld   c,028h                     ; 52E1  높이 40: 212줄 화면 아래의 숨은 부분
        ld   d,a                        ; 52E3  페이지 0
        call vdp_fill_rect              ; 52E4  HMMV로 채움
        xor  a                          ; 52E7
        ld   h,a                        ; 52E8  시작 위치 x = 0, y = 0
        ld   l,a                        ; 52E9
        ld   b,a                        ; 52EA  폭과 높이 모두 0 = 256
        ld   c,a                        ; 52EB
        ld   d,001h                     ; 52EC  페이지 1 전체
        call vdp_fill_rect              ; 52EE
        call vdp_wait_command_end       ; 52F1  VDP 명령이 끝날 때까지 대기
        ld   b,004h                     ; 52F4  레지스터 4개
        ld   hl,tbl_vdp_init_regs       ; 52F6  {레지스터, 값} 표
L_52F9:
        push bc                         ; 52F9
        ld   c,(hl)                     ; 52FA  C = 레지스터 번호
        inc  hl                         ; 52FB
        ld   b,(hl)                     ; 52FC  B = 값
        inc  hl                         ; 52FD
        push hl                         ; 52FE
        call WRTVDP                     ; 52FF  BIOS로 써서 레지스터 사본도 갱신
        pop  hl                         ; 5302
        pop  bc                         ; 5303
        djnz L_52F9                     ; 5304  다음 레지스터
        call hide_all_sprites           ; 5306  모든 스프라이트를 화면 밖(Y = E0h)으로
        jp   screen_enable              ; 5309  화면과 스프라이트 표시를 켜고 복귀

; ---- tbl_vdp_init_regs   530Ch-5313h  (파일 0130Ch, 8바이트)
; VDP 레지스터 초기값 4쌍. {레지스터 번호, 값}. video_mode_setup이 읽는다.
tbl_vdp_init_regs:
        db 01h,62h                      ; 530C  R#1: 화면 표시, VBlank 인터럽트, 16x16 스프라이트
        db 05h,0EFh                     ; 530E  R#5: 스프라이트 속성표 F600h (색표는 F400h)
        db 06h,1Fh                      ; 5310  R#6: 스프라이트 패턴 F800h
        db 0Bh,01h                      ; 5312  R#11: 속성표 주소의 bit15~16 (= 8000h 쪽)

; ---- read_input   5314h  (파일 01314h)
; 입력을 읽는다. 아래 루틴을 부르기만 한다. main_tick이 데모 재생 중이 아닐 때만 부른다.
read_input:
        call read_function_keys_and_input; 5314
        ret                             ; 5317

; ---- read_function_keys_and_input   5318h  (파일 01318h)
; 기능 키, 키보드 행 7, 조이스틱과 방향 키를 읽어 눌림 상태와 새 눌림을 갱신한다.
; 출력: g_fkey123_*, g_row7_*, g_input_*. 모두 1 = 눌림. 파괴: AF, BC, DE, HL
; 조이스틱과 방향 키까지 읽고 나면 input_update_from_a로 이어진다.
read_function_keys_and_input:
        ld   a,006h                     ; 5318  키보드 행 6: F3, F2, F1이 bit7, 6, 5
        call SNSMAT                     ; 531A  0 = 눌림으로 돌려줌
        cpl                             ; 531D  눌림 = 1로 뒤집음
        rlca                            ; 531E  세 번 돌려 F1~F3을 bit0~2로
        rlca                            ; 531F
        rlca                            ; 5320
        and  007h                       ; 5321  F1 = bit0, F2 = bit1, F3 = bit2만 남김
        ld   hl,g_fkey123_held          ; 5323
        call update_edge_held           ; 5326  g_fkey123_held와 바로 앞의 pressed 갱신
        ld   a,007h                     ; 5329  키보드 행 7: RETURN, SELECT, BS, STOP, TAB, ESC, F5, F4
        call SNSMAT                     ; 532B
        cpl                             ; 532E  눌림 = 1로 뒤집음
        ld   c,a                        ; 532F  C = 현재 눌림 상태
        ld   hl,g_row7_held             ; 5330
        xor  (hl)                       ; 5333  직전 상태와 달라진 키
        and  c                          ; 5334  그중 지금 눌린 것 = 새 눌림
        ld   (hl),c                     ; 5335  g_row7_held = 현재 상태
        dec  hl                         ; 5336  pressed는 held 바로 앞 바이트
        ld   (hl),a                     ; 5337  g_row7_pressed = 새 눌림
        call read_joy_and_keys          ; 5338  A = 조이스틱과 키보드를 합친 입력

; ---- input_update_from_a   533Bh  (파일 0133Bh)
; A의 입력값으로 g_input_held와 g_input_pressed를 갱신한다.
; 입력: A = 입력 비트. 데모 재생(뱅크 1 6411h)은 기록된 입력을 이곳으로 넣는다.
input_update_from_a:
        ld   hl,g_input_held            ; 533B  아래 루틴이 앞 바이트 g_input_pressed도 갱신

; ---- update_edge_held   533Eh  (파일 0133Eh)
; 눌림 상태를 새 값으로 바꾸고, 바로 앞 바이트에 새로 눌린 비트를 쓴다.
; 입력: A = 현재 눌림, HL = held 주소. 출력: A = 새 눌림, HL = pressed 주소. 파괴: C, F
; state_post도 타이틀·데모 중의 입력(g_attract_input_held)에 쓴다.
update_edge_held:
        ld   c,(hl)                     ; 533E  C = 직전 상태
        ld   (hl),a                     ; 533F  현재 상태 저장
        xor  c                          ; 5340  달라진 비트
        and  (hl)                       ; 5341  그중 지금 눌린 것만 = 새 눌림
        dec  hl                         ; 5342  pressed는 held 바로 앞 바이트
        ld   (hl),a                     ; 5343
        ret                             ; 5344

; ---- read_joy_and_keys   5345h  (파일 01345h)
; 조이스틱 포트 1과 키보드를 읽어 하나의 입력값으로 합친다.
; 출력: A = bit0 상, 1 하, 2 좌, 3 우, 4 버튼 A, 5 버튼 B (1 = 눌림). 파괴: BC, DE, F
; 키보드: 방향 키, SPACE = 버튼 A, M 또는 N = 버튼 B(행 4의 국제 배열 기준).
; 복귀할 때 인터럽트를 허용한다.
read_joy_and_keys:
        ld   e,08fh                     ; 5345  R15 값: 조이스틱 포트 1 선택, 가나 LED 끔
        ld   a,00fh                     ; 5347  PSG R15 = 포트 B 출력
        call WRTPSG                     ; 5349
        ld   a,00eh                     ; 534C  R14 = 조이스틱 입력 (0 = 눌림)
        di                              ; 534E  PSG를 읽는 동안 인터럽트를 막음
        call RDPSG                      ; 534F
        ei                              ; 5352
        cpl                             ; 5353  눌림 = 1로 뒤집음
        and  03fh                       ; 5354  방향 4개와 버튼 2개만 남김
        push af                         ; 5356
        ld   a,004h                     ; 5357  키보드 행 4: M = bit2, N = bit3
        call SNSMAT                     ; 5359
        cpl                             ; 535C  눌림 = 1
        rlca                            ; 535D  두 번 돌려 M은 bit4, N은 bit5
        rlca                            ; 535E
        ld   c,a                        ; 535F  돌린 값을 보관해 두고 겹침
        rlca                            ; 5360  한 번 더 돌려 M도 bit5로
        or   c                          ; 5361  M과 N을 겹침
        and  020h                       ; 5362  bit5 = 버튼 B
        ld   e,a                        ; 5364  E = 버튼 B만 담긴 값
        ld   a,008h                     ; 5365  키보드 행 8: 우, 하, 상, 좌가 bit7~4, SPACE가 bit0
        call SNSMAT                     ; 5367
        cpl                             ; 536A  눌림 = 1
        rrca                            ; 536B  두 번 돌려 왼쪽 키(bit4)를 bit2로
        rrca                            ; 536C
        ld   b,a                        ; 536D
        and  004h                       ; 536E  bit2 = 좌
        or   e                          ; 5370  버튼 B와 합침
        ld   c,a                        ; 5371
        ld   a,b                        ; 5372  두 번 돌린 행 8 값
        rrca                            ; 5373  두 번 더 돌려 우는 bit3, SPACE는 bit4
        rrca                            ; 5374
        ld   b,a                        ; 5375
        and  018h                       ; 5376  bit3 = 우, bit4 = 버튼 A
        or   c                          ; 5378
        ld   c,a                        ; 5379
        ld   a,b                        ; 537A  네 번 돌린 행 8 값
        rrca                            ; 537B  한 번 더 돌려 상은 bit0, 하는 bit1
        and  003h                       ; 537C  bit0 = 상, bit1 = 하
        or   c                          ; 537E
        pop  bc                         ; 537F  B = 앞에서 보관한 조이스틱 값
        or   b                          ; 5380  조이스틱과 키보드를 합침
        ret                             ; 5381

; ---- txt_unref_5382   5382h-539Eh  (파일 01382h, 29바이트)
; 텍스트 목록: 화면 위쪽의 "HI-", "SCORE-", "P-", "STAGE-" 표시 (문자 @ = 40h는 긴 가로줄 글자).
; 형식: x, y, 문자들. 0 = 빈칸, FEh = 새 x,y, FFh = 끝. 다른 목록과 형식이 같다(추정).
; 이 자료를 읽는 코드를 찾지 못함.
txt_unref_5382:
        db 70h,00h                      ; 5382  x = 70h, y = 0
        db "HI@",0FEh                   ; 5384  최고 점수 표시로 보임
        db 08h,00h                      ; 5388  x = 08h, y = 0
        db "SCORE@",0FEh                ; 538A  점수
        db 0D4h,00h                     ; 5391  x = D4h, y = 0
        db "P@",0FEh                    ; 5393  남은 수 표시로 보임 (추정)
        db 6Ch,00h                      ; 5396  x = 6Ch, y = 0
        db "STAGE@",0FFh                ; 5398  스테이지, 목록 끝

; ---- txt_unref_539F   539Fh-53A9h  (파일 0139Fh, 11바이트)
; 텍스트 목록: "STAGE"와 빈칸 3개. 형식은 위와 같다(추정). 읽는 코드를 찾지 못함.
txt_unref_539F:
        db 60h,38h                      ; 539F  x = 60h, y = 38h
        db "STAGE",0,0,0,0FFh           ; 53A1  뒤의 빈칸 3개는 번호 자리로 보임 (추정)

; ---- txt_title_konami   53AAh-53CAh  (파일 013AAh, 33바이트)
; 타이틀의 저작권 줄과 "PUSH SPACE KEY". title_screen_build가 draw_text_list로 그린다.
; 형식: x, y, 문자들. 0 = 빈칸, FEh = 새 x,y, FFh = 끝.
txt_title_konami:
        db 48h,0B0h                     ; 53AA  x = 48h, y = B0h
        db ":",0,"KONAMI",0,"1987",0FEh         ; 53AC  문자 ':'(3Ah) 자리에는 저작권 기호 글자가 들어 있음
        db 08h,98h                      ; 53BA  x = 08h, y = 98h
        db "PUSH",0,"SPACE",0,"KEY",0FFh        ; 53BC  게임을 시작하면 같은 자리에 "PLAY START"가 덮어 씀

; ---- txt_play_start   53CBh-53DBh  (파일 013CBh, 17바이트)
; 시작할 때 깜박이는 "PLAY START". state03_play_start가 번갈아 그리고 지운다.
; 형식: x, y, 문자들. 0 = 빈칸, FFh = 끝.
txt_play_start:
        db 08h,98h                      ; 53CB  x = 08h, y = 98h ("PUSH SPACE KEY"와 같은 자리)
        db 0,0,"PLAY",0,"START",0,0,0FFh        ; 53CD  앞뒤 빈칸이 이전 글자를 지움

; ---- txt_game_over   53DCh-53E8h  (파일 013DCh, 13바이트)
; 게임 오버 화면의 "GAME  OVER". 상태 7의 L_448C가 draw_text_list_scrolled로 그린다.
; 형식: x, y, 문자들. 0 = 빈칸, FFh = 끝.
txt_game_over:
        db 58h,58h                      ; 53DC  x = 58h, y = 58h
        db "GAME",0,0,"OVER",0FFh       ; 53DE

; ---- map_banks_1_2_C10C   53E9h  (파일 013E9h)
; 기본 뱅크 배치로 되돌린다: 6000h = 1, 8000h = 2, A000h = g_bank_A000(보통 3).
; 보존: BC, DE, HL. 파괴: AF (A = g_bank_A000). 복귀할 때 인터럽트를 허용한다.
; 자료 뱅크를 쓰는 적재 루틴들이 끝에 부른다.
map_banks_1_2_C10C:
        di                              ; 53E9  창과 그림자 값이 어긋난 채 인터럽트가 걸리지 않게 함
        push hl                         ; 53EA
        ld   hl,g_shadow_bank6000       ; 53EB  그림자 F0F1h~F0F3h
        ld   a,001h                     ; 53EE
        ld   (MAPPER_6000),a            ; 53F0  6000h 창 = 뱅크 1
        ld   (hl),a                     ; 53F3
        inc  a                          ; 53F4
        ld   (MAPPER_8000),a            ; 53F5  8000h 창 = 뱅크 2
        inc  hl                         ; 53F8
        ld   (hl),a                     ; 53F9
        ld   a,(g_bank_A000)            ; 53FA  main_tick이 매번 3으로 돌려놓는 값
        ld   (MAPPER_A000),a            ; 53FD  A000h 창
        inc  hl                         ; 5400
        ld   (hl),a                     ; 5401  그림자에도 기록
        pop  hl                         ; 5402
        ei                              ; 5403
        ret                             ; 5404

; ---- map_banks_4_5_6   5405h  (파일 01405h)
; 뱅크 4, 5, 6을 세 창에 올린다. 타일 스크립트와 팔레트 자료용. 아래로 이어진다.
; tile_decode_dispatch는 이 주소를 복귀 주소로도 쓴다.
map_banks_4_5_6:
        di                              ; 5405
        ld   a,004h                     ; 5406  첫 뱅크 번호

; ---- map_banks_consecutive   5408h  (파일 01408h)
; 연속한 뱅크 A, A+1, A+2를 6000h, 8000h, A000h 창에 올리고 그림자에 적는다.
; 입력: A = 첫 뱅크. 출력: A = 첫 뱅크 + 2. 보존: BC, DE, HL. 복귀할 때 인터럽트를 허용한다.
map_banks_consecutive:
        di                              ; 5408
        push hl                         ; 5409
        ld   hl,g_shadow_bank6000       ; 540A  그림자 F0F1h~F0F3h
        ld   (MAPPER_6000),a            ; 540D  6000h 창 = A
        ld   (hl),a                     ; 5410
        inc  l                          ; 5411
        inc  a                          ; 5412
        ld   (MAPPER_8000),a            ; 5413  8000h 창 = A + 1
        ld   (hl),a                     ; 5416
        inc  l                          ; 5417
        inc  a                          ; 5418
        ld   (MAPPER_A000),a            ; 5419  A000h 창 = A + 2
        ld   (hl),a                     ; 541C  그림자에도 기록
        pop  hl                         ; 541D
        ei                              ; 541E
        ret                             ; 541F

; ---- map_banks_1_2_3   5420h  (파일 01420h)
; 뱅크 1, 2, 3(프로그램)을 올린다. main_tick이 매번 부른다.
map_banks_1_2_3:
        di                              ; 5420
        ld   a,001h                     ; 5421  첫 뱅크 번호
        jr   map_banks_consecutive      ; 5423

; ---- map_banks_7_8_9   5425h  (파일 01425h)
; 뱅크 7, 8, 9를 올린다. 스프라이트 자료용.
map_banks_7_8_9:
        di                              ; 5425
        ld   a,007h                     ; 5426  첫 뱅크 번호
        jr   map_banks_consecutive      ; 5428

; ---- map_banks_10_11_12   542Ah  (파일 0142Ah)
; 뱅크 10, 11, 12를 올린다. 지도 자료용(스크롤과 첫 화면 그리기).
map_banks_10_11_12:
        di                              ; 542A
        ld   a,00ah                     ; 542B  첫 뱅크 번호
        jr   map_banks_consecutive      ; 542D

; ---- map_banks_13_14_15   542Fh  (파일 0142Fh)
; 뱅크 13, 14, 15를 올린다. 글꼴과 타이틀 화면 자료용.
map_banks_13_14_15:
        di                              ; 542F
        ld   a,00dh                     ; 5430  첫 뱅크 번호
        jr   map_banks_consecutive      ; 5432

; ---- set_bank_A000   5434h  (파일 01434h)
; A000h 창만 뱅크 A로 바꾸고 그림자에 적는다. g_bank_A000은 바꾸지 않는다.
; 입력: A = 뱅크. A와 다른 레지스터는 그대로다. 복귀할 때 인터럽트를 허용한다.
set_bank_A000:
        di                              ; 5434
        ld   (g_shadow_bankA000),a      ; 5435  그림자를 먼저 기록
        ld   (MAPPER_A000),a            ; 5438  창 전환
        ei                              ; 543B
        ret                             ; 543C

; ---- set_bank_8000   543Dh  (파일 0143Dh)
; 8000h 창만 뱅크 A로 바꾸고 그림자에 적는다. 데모 입력을 읽을 때 뱅크 1 63EDh가 부른다.
; 입력: A = 뱅크. 복귀할 때 인터럽트를 허용한다.
set_bank_8000:
        di                              ; 543D
        ld   (g_shadow_bank8000),a      ; 543E  그림자를 먼저 기록
        ld   (MAPPER_8000),a            ; 5441  창 전환
        ei                              ; 5444
        ret                             ; 5445

; 타일 스크립트의 색 레코드. 바이트들을 4비트씩 풀어 g_tile_color_map에 넣는다.
; FFh = 1바이트(2색), FEh = 2바이트(4색), FDh = 4바이트(8색). 각각 1bpp, 2bpp, 3bpp에 맞는 크기다.
; 입력: A = FDh~FFh, ZF = (A가 FDh), HL = 색 바이트. tile_script_run에서 점프해 온다.
L_5446:
        ld   de,g_tile_color_map        ; 5446  1, 2, 3bpp 펼치기가 함께 쓰는 색표
        ld   b,004h                     ; 5449  FDh: 4바이트 = 8색
        jr   z,L_5455                   ; 544B  54D5h의 비교 결과를 그대로 씀
        cp   0feh                       ; 544D  2바이트짜리인지 검사
        ld   b,002h                     ; 544F  FEh: 2바이트 = 4색
        jr   z,L_5455                   ; 5451
        ld   b,001h                     ; 5453  FFh: 1바이트 = 2색

; 색 바이트를 상위 4비트, 하위 4비트 순서로 푼다.
; 끝나면 스크립트 실행 루틴을 다시 부르므로 색 레코드마다 호출이 한 겹 깊어진다.
L_5455:
        ld   a,(hl)                     ; 5455  색 두 개가 든 바이트
        ld   c,a                        ; 5456
        rrca                            ; 5457  상위 4비트를 내림
        rrca                            ; 5458
        rrca                            ; 5459
        rrca                            ; 545A
        and  00fh                       ; 545B
        ld   (de),a                     ; 545D  앞 색 번호의 실제 색
        inc  hl                         ; 545E
        inc  de                         ; 545F
        ld   a,c                        ; 5460
        and  00fh                       ; 5461  하위 4비트
        ld   (de),a                     ; 5463  다음 색 번호의 실제 색
        inc  de                         ; 5464
        djnz L_5455                     ; 5465  남은 색 바이트 반복
        jr   tile_script_run_restore_banks; 5467  나머지 레코드를 이어서 실행 (겹친 호출)

; ---- load_tiles_at_block   5469h  (파일 01469h)
; 타일 스크립트를 A * 64줄 위치(타일 8행 단위)에 풀어 놓는다. A에 8을 곱하고 아래로 이어진다.
; 입력: A = 위치 단위(4 = 페이지 1의 맨 위, 5 = 페이지 1의 y 40h), HL = 스크립트(뱅크 4~6)
; 메시지 창, 엔딩, 타이틀, 지도 화면이 쓴다.
load_tiles_at_block:
        add  a,a                        ; 5469  세 번 더해 8을 곱함: 타일 8행이 한 단위
        add  a,a                        ; 546A
        add  a,a                        ; 546B

; ---- load_tiles_at_row   546Ch  (파일 0146Ch)
; 타일 스크립트를 타일 A행 위치에 풀어 놓는다.
; 입력: A = 타일 행(20h = 페이지 1의 맨 위), HL = 스크립트(뱅크 4~6)
; 한 타일 행은 8줄 * 128바이트 = 400h바이트라 VRAM 상위 바이트가 4씩 는다.
load_tiles_at_row:
        add  a,a                        ; 546C  두 번 더해 4를 곱함
        add  a,a                        ; 546D
        ld   (g_tile_vram_hi_base),a    ; 546E  타일 0이 놓일 VRAM 상위 바이트
        jr   tile_script_run_restore_banks; 5471  HL의 스크립트 실행 후 기본 뱅크로

; ---- load_group_tile_sets   5473h  (파일 01473h)
; 지역에 맞는 배경 타일을 페이지 1에 올린다. 공용 스크립트들을 먼저, 지역 그룹 스크립트를 마지막에 푼다.
; 입력: g_column, g_area_group. 끝나면 기본 뱅크로 돌아온다.
; 지역 시작(5D3Dh), 창을 닫은 뒤 복구(reload_area_tile_graphics), 뱅크 1의 데모 쪽(L_6454)이 부른다.
; 스크립트가 tbl_tile_attr도 쓰므로, 나중에 푼 스크립트의 속성이 남는다.
load_group_tile_sets:
        ld   a,(g_column)               ; 5473  스테이지 안의 열 (1~3)
        cp   003h                       ; 5476  열 3에서는 아래 지우기를 건너뜀
        ld   hl,0e050h                  ; 5478  x = E0h, y = 50h (RAM 주소가 아님)
        ld   d,001h                     ; 547B  페이지 1
        ld   a,000h                     ; 547D  색 0. ld는 플래그를 바꾸지 않음
        ld   bc,02020h                  ; 547F  크기 32x32
        call nz,vdp_fill_rect           ; 5482  열 3이 아니면 그 칸을 지움
        ld   hl,tilescript_stage_common_c; 5485  공용 타일 C
        ld   a,036h                     ; 5488  행 36h = 페이지 1의 y B0h
        call load_tiles_at_row          ; 548A
        ld   hl,tilescript_stage_common_d; 548D  공용 타일 D
        ld   a,038h                     ; 5490  행 38h = 페이지 1의 y C0h
        call load_tiles_at_row          ; 5492
        ld   hl,tilescript_stage_common_e; 5495  공용 타일 E: 위에서 지운 칸에 놓는 그림
        ld   a,(g_column)               ; 5498
        cp   003h                       ; 549B  열 3 검사
        ld   a,02ah                     ; 549D  행 2Ah = 페이지 1의 y 50h
        call nz,load_tiles_at_row       ; 549F  열 3이 아닐 때만
        ld   hl,tilescript_stage_common_a; 54A2  공용 타일 A
        ld   a,005h                     ; 54A5  페이지 1의 y 40h
        call load_tiles_at_block        ; 54A7
        ld   a,080h                     ; 54AA  VRAM 8000h = 페이지 1의 맨 위. 아래 두 스크립트가 씀
        ld   (g_tile_vram_hi_base),a    ; 54AC
        ld   hl,tilescript_stage_common_b; 54AF  공용 타일 B
        ld   a,(g_area_group)           ; 54B2
        cp   006h                       ; 54B5  그룹 6, 7은 B를 쓰지 않음
        call c,tile_script_run_restore_banks; 54B7  그룹 0~5만 실행
        call map_banks_4_5_6            ; 54BA  포인터 표가 뱅크 4에 있음
        ld   a,(g_area_group)           ; 54BD
        ld   hl,tbl_area_tile_script_ptr; 54C0  뱅크 4의 워드 표, 색인 = g_area_group (0부터)
        call read_word_table_hl         ; 54C3  HL = 그 그룹의 스크립트. 아래로 이어져 실행

; ---- tile_script_run_restore_banks   54C6h  (파일 014C6h)
; 타일 스크립트를 실행하고 기본 뱅크로 되돌린다.
; 입력: HL = 스크립트, g_tile_vram_hi_base = 놓을 위치
tile_script_run_restore_banks:
        call tile_script_run            ; 54C6  끝(00h)까지 레코드 처리
        jp   map_banks_1_2_C10C         ; 54C9  기본 뱅크로 되돌리고 복귀

; ---- tile_script_run   54CCh  (파일 014CCh)
; 타일 스크립트 실행. 자료를 펼쳐 VRAM에 올리고 타일 속성을 채운다.
; 레코드: {개수 n, 첫 타일 번호, 속성, 원본 주소(2바이트), mode}. mode = 형식(bit5~7), 첫 뱅크(bit0~3)
; 첫 바이트가 FDh, FEh, FFh면 색 변환표 설정, 00h면 끝. n은 01h~FCh.
; 입력: HL = 스크립트(뱅크 4~6), g_tile_vram_hi_base. 복귀 때 뱅크 4~6이 올라가 있다.
tile_script_run:
        call map_banks_4_5_6            ; 54CC  앞 레코드가 원본 뱅크로 바꿨을 수 있어 매번 다시 올림
        ld   a,(hl)                     ; 54CF  n 또는 제어 코드
        ld   b,a                        ; 54D0  B = 펼칠 타일 수
        ld   c,a                        ; 54D1  C = 속성을 채울 수
        inc  hl                         ; 54D2
        or   a                          ; 54D3
        ret  z                          ; 54D4  00h = 스크립트 끝
        cp   0fdh                       ; 54D5  FDh 이상은 색 레코드
        jp   nc,L_5446                  ; 54D7  ZF에 FDh인지가 담겨 넘어감
        ld   e,(hl)                     ; 54DA  E = 첫 타일 번호
        ld   d,0c9h                     ; 54DB  C9h = tbl_tile_attr의 상위 바이트
        inc  hl                         ; 54DD
        ld   a,(hl)                     ; 54DE  지형 속성 값
        push de                         ; 54DF

; 타일 n개의 지형 속성을 같은 값으로 채운 뒤, 첫 타일의 VRAM 주소를 구해 펼치기 루틴을 부른다.
L_54E0:
        ld   (de),a                     ; 54E0  tbl_tile_attr[타일] = 속성
        inc  de                         ; 54E1
        dec  c                          ; 54E2
        jr   nz,L_54E0                  ; 54E3  n개 반복
        pop  de                         ; 54E5  E = 첫 타일 번호
        inc  hl                         ; 54E6
        ld   d,e                        ; 54E7
        ld   a,e                        ; 54E8
        and  01fh                       ; 54E9  줄 안의 칸 번호 0~31
        add  a,a                        ; 54EB  한 칸은 4바이트(8픽셀)
        add  a,a                        ; 54EC
        ld   e,a                        ; 54ED  VRAM 하위 바이트
        ld   a,d                        ; 54EE  다시 첫 타일 번호
        and  0e0h                       ; 54EF  줄 번호 * 32
        rrca                            ; 54F1  세 번 돌리면 줄 번호 * 4
        rrca                            ; 54F2
        rrca                            ; 54F3
        ld   d,a                        ; 54F4
        ld   a,(g_tile_vram_hi_base)    ; 54F5  스크립트가 놓일 기준
        add  a,d                        ; 54F8  줄마다 4 (400h바이트)
        ld   d,a                        ; 54F9  DE = 첫 타일의 VRAM 주소
        push hl                         ; 54FA  원본 주소를 가리키는 위치
        push de                         ; 54FB
        ld   e,(hl)                     ; 54FC  원본 주소 하위
        inc  hl                         ; 54FD
        ld   d,(hl)                     ; 54FE  원본 주소 상위
        inc  hl                         ; 54FF
        ld   a,(hl)                     ; 5500  A = mode (형식과 뱅크)
        inc  hl                         ; 5501
        ex   de,hl                      ; 5502  HL = 원본
        pop  de                         ; 5503  DE = VRAM 주소
        call tile_decode_dispatch       ; 5504  형식에 맞춰 펼쳐 올림 (돌아올 때 뱅크 4~6)
        pop  hl                         ; 5507
        inc  hl                         ; 5508  원본 주소 2바이트와 mode를 건너뜀
        inc  hl                         ; 5509
        inc  hl                         ; 550A
        jr   tile_script_run            ; 550B  다음 레코드

; ---- tile_decode_dispatch   550Dh  (파일 0150Dh)
; mode에 따라 타일 자료를 펼치는 루틴을 고른다.
; 입력: A = mode, B = 타일 수, HL = 원본, DE = VRAM 주소
; 형식(mode / 32): 0 = 4bpp, 2 = 1bpp, 4 = 2bpp, 6 = 3bpp. 홀수는 좌우 반전.
; B, DE, HL은 뒤쪽 레지스터에 숨겨 두고, 각 처리기가 첫 exx로 되돌린다.
tile_decode_dispatch:
        ld   c,a                        ; 550D  mode 보관
        and  00fh                       ; 550E  원본의 첫 뱅크 번호
        exx                             ; 5510
        call map_banks_consecutive      ; 5511  원본이 창 경계를 넘어도 되도록 연속 3개를 올림
        exx                             ; 5514
        ld   a,c                        ; 5515  다시 mode
        rlca                            ; 5516  세 번 돌려 상위 3비트를 아래로
        rlca                            ; 5517
        rlca                            ; 5518
        and  007h                       ; 5519  형식 번호 0~7
        exx                             ; 551B
        ld   hl,map_banks_4_5_6         ; 551C  처리기의 ret이 이곳을 거쳐 뱅크 4~6으로 되돌리게 함
        push hl                         ; 551F  처리기의 복귀 주소로 쌓음
        cp   008h                       ; 5520  범위 검사
        ret  nc                         ; 5522  0~7만 나오므로 실제로는 복귀하지 않음
        call jump_inline_table          ; 5523  바로 뒤의 표에서 처리기를 골라 점프

; ---- 자료   5526h-5535h  (파일 01526h, 16바이트)
; tile_decode_dispatch의 분기표 8개. 색인 = mode / 32. CALL jump_inline_table 바로 뒤의 워드들이다.
        dw tile_decode_4bpp             ; 5526  [0] 4bpp
        dw tile_decode_4bpp_mirrored            ; 5528  [1] 4bpp 좌우 반전
        dw tile_decode_1bpp             ; 552A  [2] 1bpp
        dw tile_decode_1bpp_mirrored            ; 552C  [3] 1bpp 좌우 반전
        dw tile_decode_2bpp             ; 552E  [4] 2bpp
        dw tile_decode_2bpp_mirrored            ; 5530  [5] 2bpp 좌우 반전
        dw tile_decode_3bpp             ; 5532  [6] 3bpp
        dw tile_decode_3bpp_mirrored            ; 5534  [7] 3bpp 좌우 반전

; ---- tile_decode_4bpp   5536h  (파일 01536h)
; 형식 0: 4bpp 자료를 그대로 올린다. 개수 제한이 없다.
tile_decode_4bpp:
        exx                             ; 5536  숨겨 둔 B, DE, HL을 되돌림
        jp   L_4F16                     ; 5537  타일 B개를 VRAM으로

; ---- tile_decode_4bpp_mirrored   553Ah  (파일 0153Ah)
; 형식 1: 4bpp 자료를 좌우 반전하여 올린다.
tile_decode_4bpp_mirrored:
        exx                             ; 553A  숨겨 둔 B, DE, HL을 되돌림
        jp   L_4C12                     ; 553B  반전하며 타일 B개를 VRAM으로

; ---- tile_decode_1bpp   553Eh  (파일 0153Eh)
; 형식 2: 1bpp 자료를 색 변환표로 펼쳐 올린다.
tile_decode_1bpp:
        exx                             ; 553E  숨겨 둔 B, DE, HL을 되돌림
        call clamp_tile_count_40h       ; 553F  임시 버퍼에 들어갈 40h개까지
        jp   L_509F                     ; 5542  펼쳐서 VRAM으로

; ---- tile_decode_1bpp_mirrored   5545h  (파일 01545h)
; 형식 3: 1bpp, 좌우 반전.
tile_decode_1bpp_mirrored:
        exx                             ; 5545  숨겨 둔 B, DE, HL을 되돌림
        call clamp_tile_count_40h       ; 5546  40h개까지
        jp   L_50B5                     ; 5549  펼쳐서 반전하며 VRAM으로

; ---- tile_decode_2bpp   554Ch  (파일 0154Ch)
; 형식 4: 2bpp 자료를 색 변환표로 펼쳐 올린다.
tile_decode_2bpp:
        exx                             ; 554C  숨겨 둔 B, DE, HL을 되돌림
        call clamp_tile_count_40h       ; 554D  40h개까지
        jp   L_50F8                     ; 5550  펼쳐서 VRAM으로

; ---- tile_decode_2bpp_mirrored   5553h  (파일 01553h)
; 형식 5: 2bpp, 좌우 반전.
tile_decode_2bpp_mirrored:
        exx                             ; 5553  숨겨 둔 B, DE, HL을 되돌림
        call clamp_tile_count_40h       ; 5554  40h개까지
        jp   L_510E                     ; 5557  펼쳐서 반전하며 VRAM으로

; ---- tile_decode_3bpp   555Ah  (파일 0155Ah)
; 형식 6: 3bpp 자료를 색 변환표로 펼쳐 올린다.
tile_decode_3bpp:
        exx                             ; 555A  숨겨 둔 B, DE, HL을 되돌림
        call clamp_tile_count_40h       ; 555B  40h개까지
        jp   L_5159                     ; 555E  펼쳐서 VRAM으로

; ---- tile_decode_3bpp_mirrored   5561h  (파일 01561h)
; 형식 7: 3bpp, 좌우 반전.
tile_decode_3bpp_mirrored:
        exx                             ; 5561  숨겨 둔 B, DE, HL을 되돌림
        call clamp_tile_count_40h       ; 5562  40h개까지
        jp   L_516F                     ; 5565  펼쳐서 반전하며 VRAM으로

; ---- copy_8x8_repeat_unused   5568h  (파일 01568h)
; 8x8 HMMM 복사를 B번 되풀이한다. 매번 좌표를 되돌리므로 같은 복사만 반복된다.
; 호출하는 코드를 찾지 못했고 분기표에도 없다. exx로 시작하는 점은 위 처리기들과 같다.
copy_8x8_repeat_unused:
        exx                             ; 5568
        ex   de,hl                      ; 5569  원본과 대상을 맞바꿈
L_556A:
        push hl                         ; 556A
        push de                         ; 556B
        push bc                         ; 556C
        ld   bc,00808h                  ; 556D  크기 8x8
        call vdp_copy_rect_wrap_dy      ; 5570  A(페이지 인자)는 이 루틴에서 정하지 않음
        pop  bc                         ; 5573
        pop  de                         ; 5574
        pop  hl                         ; 5575
        djnz L_556A                     ; 5576  좌표를 늘리지 않고 반복
        ret                             ; 5578

; ---- clamp_tile_count_40h   5579h  (파일 01579h)
; 타일 수를 40h개로 제한한다. 펼친 결과 40h * 32바이트 = 800h가 E800h~EFFFh에 딱 들어간다.
; 입출력: B = 타일 수. 파괴: AF. 1, 2, 3bpp 처리기 6개가 부른다.
; tbl_tile_attr에는 제한하기 전의 개수만큼 이미 채워져 있다.
clamp_tile_count_40h:
        ld   a,b                        ; 5579
        cp   040h                       ; 557A  임시 버퍼에 들어가는 한도와 비교
        jr   c,L_5580                   ; 557C  40h 미만이면 그대로
        ld   a,040h                     ; 557E  상한 64개
L_5580:
        ld   b,a                        ; 5580
        ret                             ; 5581

; ---- load_common_tiles   5582h  (파일 01582h)
; 공용 타일(tilescript_common)을 타일 행 32h, 곧 페이지 1의 y 90h에 푼다.
; 지역 시작, 상태 12(L_4621), 화면 전체 복구(reload_all_tile_graphics)에서 부른다.
load_common_tiles:
        ld   a,032h                     ; 5582  행 32h = 페이지 1의 y 90h
        ld   hl,tilescript_common       ; 5584  뱅크 4의 스크립트
        jp   load_tiles_at_row          ; 5587

; ---- load_message_window_tiles   558Ah  (파일 0158Ah)
; 메시지 창 타일을 페이지 1의 맨 위에 푼다. 지역 타일을 덮어 쓴다. 뱅크 6 BB71h가 부른다.
load_message_window_tiles:
        ld   hl,tilescript_message_window; 558A  뱅크 4의 스크립트
        ld   a,004h                     ; 558D  4 = 페이지 1의 맨 위
        jp   load_tiles_at_block        ; 558F

; ---- load_ending_tiles_picture1   5592h  (파일 01592h)
; 엔딩의 첫 그림 타일을 페이지 1의 맨 위에 푼다. 뱅크 6의 ending_st0_setup_scene1이 부른다.
load_ending_tiles_picture1:
        ld   a,004h                     ; 5592  4 = 페이지 1의 맨 위
        ld   hl,tilescript_ending_picture1; 5594  뱅크 4의 스크립트
        jp   load_tiles_at_block        ; 5597

; ---- load_ending_tiles_picture2   559Ah  (파일 0159Ah)
; 엔딩의 둘째 그림 타일을 페이지 1의 맨 위에 푼다. 뱅크 6의 ending_st4_setup_scene2가 부른다.
load_ending_tiles_picture2:
        ld   a,004h                     ; 559A  4 = 페이지 1의 맨 위
        ld   hl,tilescript_ending_picture2; 559C  뱅크 4의 스크립트
        jp   load_tiles_at_block        ; 559F

; ---- load_area_palettes   55A2h  (파일 015A2h)
; 팔레트를 기본, 지역 그룹, 지역 순서로 적용한다. 나중 것이 앞의 색을 덮는다.
; 입력: g_area_group, g_area. 자료는 뱅크 5에 있다. 끝나면 기본 뱅크로 돌아온다.
; 지역 시작과 뱅크 2, 6의 화면 복구에서 부른다.
load_area_palettes:
        call map_banks_4_5_6            ; 55A2  뱅크 5가 8000h 창에 올라옴
        ld   hl,palette_base            ; 55A5  모든 지역 공통 색
        call palette_load_list          ; 55A8  색 번호별로 VDP 팔레트에 씀
        ld   a,(g_area_group)           ; 55AB  지역 그룹 0~7
        ld   hl,tbl_palette_group_ptr   ; 55AE  워드 표, 색인 = g_area_group (0부터)
        call read_word_table_hl         ; 55B1  HL = 그룹의 팔레트 목록
        call palette_load_list          ; 55B4
        ld   a,(g_area)                 ; 55B7  지역 0~23
        ld   hl,tbl_palette_area_ptr    ; 55BA  워드 표, 색인 = g_area (0부터)
        call read_word_table_hl         ; 55BD  HL = 지역의 팔레트 목록
        call palette_load_list          ; 55C0
        jp   map_banks_1_2_C10C         ; 55C3  기본 뱅크로 되돌리고 복귀

; ---- palette_load_list_banked4   55C6h  (파일 015C6h)
; 뱅크 4~6에 있는 팔레트 목록 하나를 적용하고 기본 뱅크로 되돌린다.
; 입력: HL = 목록 {색 번호, 빨강·파랑, 초록}, FFh 끝. 스테이지 지도와 메시지 창이 쓴다.
palette_load_list_banked4:
        push hl                         ; 55C6
        call map_banks_4_5_6            ; 55C7
        pop  hl                         ; 55CA
        call palette_load_list          ; 55CB  목록 끝까지 색 설정
        jp   map_banks_1_2_C10C         ; 55CE

; 페이지 1의 (0,0) 8x8을 칠한 뒤 글꼴을 다시 올린다. reload_area_tile_graphics가 점프해 온다.
; 색 A는 여기서 정하지 않으며 앞 루틴이 남긴 값이다. 곧바로 빈 글자가 같은 칸을 덮으므로 영향이 없다.
L_55D1:
        ld   hl,00000h                  ; 55D1  위치 x = 0, y = 0
        ld   d,001h                     ; 55D4  페이지 1
        ld   bc,00808h                  ; 55D6  크기 8x8
        call vdp_fill_rect              ; 55D9

; ---- load_font_tiles   55DCh  (파일 015DCh)
; 기본 글꼴을 페이지 1에 올린다. 문자 30h~5Ah(숫자, 기호, A~Z) 43자와 빈 글자(코드 0).
; 자료는 뱅크 13의 1bpp 글자이고 끝나면 기본 뱅크로 돌아온다.
load_font_tiles:
        call map_banks_13_14_15         ; 55DC  글꼴이 뱅크 13에 있음
        ld   de,00000h                  ; 55DF  빈 글자의 위치 x = 0, y = 0
        ld   c,000h                     ; 55E2  글자색 0: 모양과 관계없이 빈칸이 됨
        ld   hl,font_blank_glyph        ; 55E4
        call glyph_1bpp_to_vram         ; 55E7  문자 코드 0이 복사할 원본
        ld   de,00070h                  ; 55EA  x = 0, y = 70h: 문자 30h의 자리
        ld   hl,font_main_glyphs        ; 55ED
        ld   bc,02b0ch                  ; 55F0  43자, 글자색 12
        call glyph_run                  ; 55F3  이어지는 칸에 차례로 펼침
        jp   map_banks_1_2_C10C         ; 55F6

; ---- fill_sprite_patterns_hex_digits   55F9h  (파일 015F9h)
; 스프라이트 패턴 표 전체(F800h~FFFFh)를 16진 숫자 글자로 채운다.
; 80h바이트 블록 = 글자 0~9(50h바이트) + A~F(30h바이트). 이것을 16번 되풀이한다.
; 뒤에 올리는 패턴이 덮지 않은 번호는 숫자 모양으로 남는다. 개발 때 확인용으로 보인다(추정).
; 지역 시작(5D3Ah)에서 부른다. 자료는 뱅크 13, 끝나면 기본 뱅크로 돌아온다.
fill_sprite_patterns_hex_digits:
        call map_banks_13_14_15         ; 55F9
        ld   hl,font_main_glyphs        ; 55FC  5606h에서 다시 넣으므로 없어도 되는 명령
        ld   de,0f800h                  ; 55FF  스프라이트 패턴 표의 시작
        ld   b,010h                     ; 5602  80h바이트 블록 16개 = 800h

; 블록 하나를 두 조각으로 나눠 올린다.
L_5604:
        push bc                         ; 5604
        push de                         ; 5605
        ld   hl,font_main_glyphs        ; 5606  글자 '0'부터
        ld   bc,00050h                  ; 5609  8바이트 * 10자
        push de                         ; 560C
        call vdp_copy_to_vram           ; 560D  0~9를 VRAM으로
        pop  hl                         ; 5610
        ld   bc,00050h                  ; 5611  바로 뒤 위치
        add  hl,bc                      ; 5614
        ex   de,hl                      ; 5615  DE = 둘째 조각의 VRAM 주소
        ld   hl,font_sprite_extra_glyphs; 5616  글자 'A'부터
        ld   bc,00030h                  ; 5619  8바이트 * 6자
        call vdp_copy_to_vram           ; 561C  A~F를 VRAM으로
        pop  hl                         ; 561F  블록의 시작 주소
        ld   bc,00080h                  ; 5620  다음 블록까지 80h
        add  hl,bc                      ; 5623
        ex   de,hl                      ; 5624
        pop  bc                         ; 5625
        djnz L_5604                     ; 5626  16번 반복
        jp   map_banks_1_2_C10C         ; 5628

; ---- load_font_tiles_extra   562Bh  (파일 0162Bh)
; 추가 글꼴 54자(문자 60h~95h, 히라가나와 부호)를 페이지 1에 올린다.
; 자료는 뱅크 13 61B8h의 1bpp 글자이고 끝나면 기본 뱅크로 돌아온다.
load_font_tiles_extra:
        call map_banks_13_14_15         ; 562B
        ld   de,08078h                  ; 562E  x = 80h, y = 78h: 문자 60h의 자리
        ld   hl,font_extra_glyphs       ; 5631  문자 60h부터의 글자 자료
        ld   bc,0360ch                  ; 5634  54자, 글자색 12
        call glyph_run                  ; 5637  줄 끝에서 다음 줄로 이어 가며 펼침
        jp   map_banks_1_2_C10C         ; 563A

; ---- nop_area_load_hook   563Dh  (파일 0163Dh)
; 아무 일도 하지 않는 빈 자리. 지역 적재(5D46h)와 글꼴 복구(4887h) 중에 불린다.
nop_area_load_hook:
        ret                             ; 563D

; ---- sprite_script_run_banked   563Eh  (파일 0163Eh)
; 뱅크 7~9의 스프라이트 스크립트를 실행하고 기본 뱅크로 되돌린다.
; 입력: HL = 스크립트. 뱅크 6의 엔딩 비행 장면 준비가 부른다.
sprite_script_run_banked:
        call map_banks_7_8_9            ; 563E  스프라이트 자료 뱅크
        call sprite_script_run          ; 5641
        jp   map_banks_1_2_C10C         ; 5644

; ---- load_area_sprite_patterns   5647h  (파일 01647h)
; 지역에서 쓸 스프라이트 패턴을 올린다. 공용 패턴을 먼저, 지역 g_area의 적 목록을 다음에 처리한다.
; 목록을 처리하면서 g_type_sprite_base(CF00h) 표에 객체 타입별 첫 패턴 번호가 기록된다.
; 지역 시작(5D49h)에서 부른다. 끝나면 기본 뱅크로 돌아온다.
load_area_sprite_patterns:
        call map_banks_7_8_9            ; 5647
        ld   hl,spriteload_common       ; 564A  뱅크 7의 공용 스크립트
        call sprite_script_run          ; 564D  플레이어·탄 등 공용 패턴을 VRAM으로 (추정)
        call map_banks_1_2_C10C         ; 5650  RAM 지우기는 뱅크와 무관하지만 잠시 되돌림
        ld   hl,g_type_sprite_base      ; 5653  타입별 패턴 번호 표
        ld   bc,000ffh                  ; 5656  256바이트 (BC + 1)
        call mem_clear_bc_plus_1        ; 5659  CF00h~CFFFh를 0으로
        call map_banks_7_8_9            ; 565C  지역 목록을 읽으려고 다시 올림
        ld   a,(g_area)                 ; 565F  지역 0~23
        ld   hl,tbl_area_sprite_list_ptr; 5662  뱅크 7의 워드 표
        call read_word_table_hl         ; 5665  HL = {설명 번호, 패턴 번호} 목록
        call load_type_sprite_list      ; 5668
        jp   map_banks_1_2_C10C         ; 566B

; ---- load_weapon_sprite_pattern   566Eh  (파일 0166Eh)
; 장비한 무기의 탄 패턴 하나(16x16, 20h바이트)를 VRAM F8A0h에 올린다.
; 입력: g_weapon(0~6). 끝나면 기본 뱅크로 돌아온다.
; 지역 시작, 컨티뉴(뱅크 2), 암호 적용(뱅크 6), 무기 구입(뱅크 9)이 부른다.
load_weapon_sprite_pattern:
        call map_banks_7_8_9            ; 566E
        ld   a,(g_weapon)               ; 5671
        ld   hl,tbl_weapon_pattern_ptr  ; 5674  뱅크 7의 워드 표, 색인은 0부터
        call read_word_table_hl         ; 5677  HL = 무기의 패턴 자료 (압축 없음)
        ld   de,0f8a0h                  ; 567A  패턴 번호 14h의 자리
        ld   bc,00020h                  ; 567D  16x16 한 장
        call vdp_copy_to_vram           ; 5680  패턴 14h~17h에 씀
        jp   map_banks_1_2_C10C         ; 5683

; ---- load_type_sprite_list   5686h  (파일 01686h)
; {설명 번호, 패턴 번호} 목록을 끝(FFh)까지 돌며 적 스프라이트를 하나씩 올린다.
; 입력: HL = 목록(뱅크 7~9를 올린 상태). load_area_sprite_patterns가 부른다.
load_type_sprite_list:
        ld   a,(hl)                     ; 5686  A = tbl_type_sprite_desc의 설명 번호
        cp   0ffh                       ; 5687  FFh = 목록 끝
        ret  z                          ; 5689
        inc  hl                         ; 568A
        ld   b,(hl)                     ; 568B  B = 올릴 패턴 번호
        inc  hl                         ; 568C
        push hl                         ; 568D
        call load_type_sprite           ; 568E  패턴을 올리고 CF00h 표에 번호 기록
        pop  hl                         ; 5691
        jr   load_type_sprite_list      ; 5692  다음 항목

; ---- load_type_sprite   5694h  (파일 01694h)
; 객체 타입 하나의 스프라이트 패턴을 VRAM F800h 표에 올린다.
; 입력: A = 뱅크 7의 tbl_type_sprite_desc 항목 번호(0부터), B = 패턴 시작 번호.
; 출력: CF00h + 타입 칸에 B. 파괴: AF, BC, DE, HL, IX.
; 항목 6바이트: {객체 타입, 종류, 원본 주소(워드), 길이(워드)}.
; 종류 00h = RLE 압축, 01h·FFh = 올리지 않음, 그 밖 = 그대로 복사.
; 호출: load_type_sprite_list. 뱅크 7·8·9가 매핑된 상태여야 한다.
load_type_sprite:
        ld   l,a                        ; 5694  HL = 항목 번호
        ld   h,000h                     ; 5695
        add  hl,hl                      ; 5697  번호 x 2
        ld   d,h                        ; 5698
        ld   e,l                        ; 5699
        add  hl,hl                      ; 569A  번호 x 4
        add  hl,de                      ; 569B  x4 + x2 = 항목당 6바이트
        ld   de,tbl_type_sprite_desc    ; 569C  뱅크 7의 표
        add  hl,de                      ; 569F
        ld   e,(hl)                     ; 56A0  +0 객체 타입
        inc  hl                         ; 56A1
        ld   d,0cfh                     ; 56A2  DE = CF00h + 타입 (g_type_sprite_base)
        ld   a,b                        ; 56A4
        ld   (de),a                     ; 56A5  타입별 패턴 시작 번호 기록
        push hl                         ; 56A6  항목의 +1을 가리킨 채 보관
        ld   l,a                        ; 56A7
        ld   h,000h                     ; 56A8
        add  hl,hl                      ; 56AA  패턴 하나가 8바이트이므로 번호 x 8
        add  hl,hl                      ; 56AB
        add  hl,hl                      ; 56AC
        ld   de,0f800h                  ; 56AD  스프라이트 패턴 표의 VRAM 주소
        add  hl,de                      ; 56B0
        push hl                         ; 56B1
        pop  ix                         ; 56B2  IX = 올릴 VRAM 주소
        pop  hl                         ; 56B4
        ld   a,(hl)                     ; 56B5  +1 종류
        inc  hl                         ; 56B6
        inc  a                          ; 56B7  FFh인지 검사
        ret  z                          ; 56B8  FFh: 올릴 그림 없음
        dec  a                          ; 56B9
        or   a                          ; 56BA
        jr   z,L_56C1                   ; 56BB  0: RLE 압축 그림
        dec  a                          ; 56BD
        ret  z                          ; 56BE  1: 번호만 기록하고 끝
        jr   L_56CA                     ; 56BF  2 이상: 압축하지 않은 그림

; 종류 0: RLE 원본을 VRAM에 풀어 쓴다. 항목의 길이 필드는 쓰지 않는다.
L_56C1:
        ld   e,(hl)                     ; 56C1  DE = +2 원본 주소
        inc  hl                         ; 56C2
        ld   d,(hl)                     ; 56C3
        push ix                         ; 56C4
        pop  hl                         ; 56C6  HL = VRAM 주소
        jp   rle_unpack_to_vram         ; 56C7  끝 표시(00h)까지 풀고 돌아간다

; 종류 2 이상: 원본을 길이만큼 그대로 VRAM에 복사한다.
L_56CA:
        ld   e,(hl)                     ; 56CA  DE = +2 원본 주소
        inc  hl                         ; 56CB
        ld   d,(hl)                     ; 56CC
        inc  hl                         ; 56CD
        ld   c,(hl)                     ; 56CE  BC = +4 길이
        inc  hl                         ; 56CF
        ld   b,(hl)                     ; 56D0
        ex   de,hl                      ; 56D1  HL = 원본 주소
        push ix                         ; 56D2
        pop  de                         ; 56D4  DE = VRAM 주소
        jp   vdp_copy_to_vram           ; 56D5  BC바이트를 옮기고 돌아간다

; ---- scroll_fine_add_speed   56D8h  (파일 016D8h)
; 스크롤 누적값에 속도를 더하고 움직인 픽셀 수만 구한다(행 그리기 없음).
; 출력: g_scroll_fine, g_scroll_delta. 파괴: AF, DE, HL.
; 호출하는 코드를 찾지 못함. scroll_step의 앞부분과 같은 계산이다.
scroll_fine_add_speed:
        ld   hl,(g_scroll_fine)         ; 56D8  8.8 고정소수점 누적값
        ld   a,h                        ; 56DB  더하기 전의 픽셀값
        ld   de,(g_scroll_speed)        ; 56DC  8.8 속도
        add  hl,de                      ; 56E0
        ld   (g_scroll_fine),hl         ; 56E1
        sub  h                          ; 56E4  옛 값 - 새 값 = 이번에 움직인 픽셀 수
        ld   (g_scroll_delta),a         ; 56E5
        ret                             ; 56E8

; 스크롤이 멈춘 틱: 움직인 픽셀 수를 0으로 하고 돌아간다. scroll_update에서 온다.
L_56E9:
        xor  a                          ; 56E9
        ld   (g_scroll_delta),a         ; 56EA  이번 틱에는 스크롤 이동 없음
        ret                             ; 56ED

; ---- scroll_update   56EEh  (파일 016EEh)
; 스크롤 정지 타이머를 처리하고, 멈춘 상태가 아니면 스크롤을 한 틱 진행한다.
; 출력: g_scroll_freeze, g_scroll_delta 등. 파괴: AF, BC, DE, HL과 보조 레지스터.
; 호출: play_update(플레이어 상태 2가 아닐 때).
scroll_update:
        ld   hl,g_scroll_stop_timer     ; 56EE  아이템 0Dh의 스크롤 정지 타이머
        ld   a,(hl)                     ; 56F1
        or   a                          ; 56F2
        jr   z,L_5700                   ; 56F3  0: 타이머가 돌지 않음
        dec  (hl)                       ; 56F5  타이머가 도는 틱마다 1 감소
        ld   a,001h                     ; 56F6  정지 표시와 사운드 복원 요청에 함께 쓸 값
        jr   nz,L_56FD                  ; 56F8  아직 남았으면 정지만 건다
        ld   (g_snd_resume_req),a       ; 56FA  다 됐으면 저장해 둔 사운드를 되살리라고 요청
L_56FD:
        ld   (g_scroll_freeze),a        ; 56FD  0이 된 틱까지도 스크롤은 멈춘다
L_5700:
        ld   a,(g_scroll_freeze)        ; 5700  보스·창 등 다른 이유의 정지도 여기 모인다
        or   a                          ; 5703
        jr   nz,L_56E9                  ; 5704  멈춤: 이동량을 0으로 하고 끝
        call map_banks_10_11_12         ; 5706  지도 자료가 있는 뱅크
        call scroll_step                ; 5709  단계 처리기의 ret은 이 다음으로 돌아온다
        jp   map_banks_1_2_C10C         ; 570C  기본 뱅크로 되돌린다

; ---- scroll_step   570Fh  (파일 0170Fh)
; 스크롤을 한 틱 진행한다. 8픽셀을 넘을 때마다 새 타일 행을 만들고 여러 틱에 나눠 그린다.
; 입력: g_scroll_speed(8.8, 보통 FF00h = 틱마다 -1픽셀), g_scroll_fine.
; 출력: g_scroll_fine, g_scroll_delta, g_row_transfer_step. 파괴: AF, BC, DE, HL과 보조 레지스터.
; 보통 속도에서는 단계 0~7이 정확히 8틱에 맞아 다음 행 전에 한 행을 다 그린다.
; 호출: scroll_update. 뱅크 10·11·12가 매핑되어 있어야 한다.
scroll_step:
        xor  a                          ; 570F  읽는 코드가 없는 g_unused_d404를 매 틱 0으로
        ld   (g_unused_d404),a          ; 5710  읽는 코드가 없는 변수
        ld   a,(g_scroll_hold_flag)     ; 5713  bit0 = 스크롤 정지 (켜는 코드를 찾지 못함)
        rra                             ; 5716  bit0을 carry로
        ret  c                          ; 5717  1이면 스크롤하지 않음
        ld   hl,(g_scroll_fine)         ; 5718
        ld   a,h                        ; 571B  더하기 전의 픽셀값
        ld   de,(g_scroll_speed)        ; 571C  8.8 속도. 음수면 화면이 위로 진행
        add  hl,de                      ; 5720
        ld   (g_scroll_fine),hl         ; 5721  상위 바이트가 g_vscroll_px
        sub  h                          ; 5724  옛 값 - 새 값 = 움직인 픽셀 수(진행할 때 양수)
        ld   (g_scroll_delta),a         ; 5725  객체와 플레이어가 함께 밀리는 양
        ld   a,h                        ; 5728  새 픽셀값
        and  007h                       ; 5729  타일 행 안의 위치 (0~7)
        ld   hl,g_vscroll_px_low3_prev  ; 572B  직전 틱의 하위 3비트
        cp   (hl)                       ; 572E  바뀌었는지 비교
        ld   (hl),a                     ; 572F  다음 틱을 위해 저장 (플래그는 그대로)
        jr   z,L_573A                   ; 5730  픽셀이 움직이지 않음
        cp   007h                       ; 5732  0에서 7로 넘어갔나 = 8픽셀 경계 통과
        jr   nz,L_573A                  ; 5734  같은 타일 행 안에서만 움직임
        xor  a                          ; 5736  새 행 처리를 단계 0부터 시작
        ld   (g_row_transfer_step),a    ; 5737
L_573A:
        ld   a,(g_row_transfer_step)    ; 573A  분기표 색인
        call jump_inline_table          ; 573D  바로 뒤의 표로 점프한다

; ---- 자료   5740h-5751h  (파일 01740h, 18바이트)
; scroll_step의 분기표. 색인 = g_row_transfer_step(0~8), 워드 9개. jump_inline_table이 읽는다.
; 0 = 새 행 만들기, 1~7 = 그 행을 나눠 그리기, 8 = 대기.
        dw scroll_step0_build_map_row           ; 5740  [0] 링 버퍼에 새 행을 만든다
        dw scroll_step1_draw_cols_00_04         ; 5742  [1] 열 0~4
        dw scroll_step2_draw_cols_05_09         ; 5744  [2] 열 5~9
        dw scroll_step3_draw_cols_10_14         ; 5746  [3] 열 10~14
        dw scroll_step4_draw_cols_15_19         ; 5748  [4] 열 15~19
        dw scroll_step5_draw_cols_20_24         ; 574A  [5] 열 20~24
        dw scroll_step6_draw_cols_25_29         ; 574C  [6] 열 25~29
        dw scroll_step7_draw_cols_30_31         ; 574E  [7] 열 30~31
        dw scroll_step8_idle            ; 5750  [8]

; ---- scroll_step0_build_map_row   5752h  (파일 01752h)
; 단계 0: 지도에서 새 행을 풀어 링 버퍼에 쓰고, 쓰기 위치와 스크롤 위치를 한 행 옮긴다.
; 출력: g_ring_write_ptr, g_scroll_pos, g_new_row_flag = 1. 이어서 단계를 1 올린다.
; 행 표시는 다음 단계 1에서 지워진다. 그 사이에 스크롤이 멈추면 1로 남아 있다.
scroll_step0_build_map_row:
        call map_unpack_row_at_scroll_pos; 5752  현재 스크롤 위치의 행을 링 버퍼에 푼다
        ld   hl,(g_ring_write_ptr)      ; 5755  이번에 쓴 행의 주소
        ld   de,0ffe0h                  ; 5758  -20h = 한 행 위로
        add  hl,de                      ; 575B
        ld   a,h                        ; 575C  주소의 상위 바이트만 고친다
        and  003h                       ; 575D  링 버퍼 400h바이트 안에서 감기
        or   0e0h                       ; 575F  E000h~E3FFh로 맞춘다
        ld   h,a                        ; 5761
        ld   (g_ring_write_ptr),hl      ; 5762
        call scroll_pos_advance         ; 5765  위치 +1, 목록의 제어 코드 처리
        ld   a,001h                     ; 5768
        ld   (g_new_row_flag),a         ; 576A  새 행이 생겼음. 객체 배치 등이 읽는다
        jr   L_57AE                     ; 576D

; ---- scroll_step1_draw_cols_00_04   576Fh  (파일 0176Fh)
; 단계 1: 새 행의 열 0~4를 그리고 새 행 표시를 지운다.
; DE는 주소가 아니다. D = 화면 X, E = 열 번호이며 단계 2~7도 같다.
scroll_step1_draw_cols_00_04:
        ld   de,00000h                  ; 576F  D = X 0, E = 열 0 (주소가 아님)
        call scroll_draw_row_5tiles     ; 5772  다섯 칸을 그린다
        xor  a                          ; 5775
        ld   (g_new_row_flag),a         ; 5776  새 행 표시는 여기서 꺼진다
        jr   L_57AE                     ; 5779

; ---- scroll_step2_draw_cols_05_09   577Bh  (파일 0177Bh)
; 단계 2: 새 행의 열 5~9를 그린다.
scroll_step2_draw_cols_05_09:
        ld   de,02805h                  ; 577B  X = 28h, 열 5
        call scroll_draw_row_5tiles     ; 577E  다섯 칸을 그린다
        jr   L_57AE                     ; 5781

; ---- scroll_step3_draw_cols_10_14   5783h  (파일 01783h)
; 단계 3: 새 행의 열 10~14를 그린다.
scroll_step3_draw_cols_10_14:
        ld   de,0500ah                  ; 5783  X = 50h, 열 10
        call scroll_draw_row_5tiles     ; 5786  다섯 칸을 그린다
        jr   L_57AE                     ; 5789

; ---- scroll_step4_draw_cols_15_19   578Bh  (파일 0178Bh)
; 단계 4: 새 행의 열 15~19를 그린다.
scroll_step4_draw_cols_15_19:
        ld   de,0780fh                  ; 578B  X = 78h, 열 15
        call scroll_draw_row_5tiles     ; 578E  다섯 칸을 그린다
        jr   L_57AE                     ; 5791

; ---- scroll_step5_draw_cols_20_24   5793h  (파일 01793h)
; 단계 5: 새 행의 열 20~24를 그린다.
scroll_step5_draw_cols_20_24:
        ld   de,0a014h                  ; 5793  X = A0h, 열 20
        call scroll_draw_row_5tiles     ; 5796  다섯 칸을 그린다
        jr   L_57AE                     ; 5799

; ---- scroll_step6_draw_cols_25_29   579Bh  (파일 0179Bh)
; 단계 6: 새 행의 열 25~29를 그린다.
scroll_step6_draw_cols_25_29:
        ld   de,0c819h                  ; 579B  X = C8h, 열 25
        call scroll_draw_row_5tiles     ; 579E  다섯 칸을 그린다
        jr   L_57AE                     ; 57A1

; ---- scroll_step7_draw_cols_30_31   57A3h  (파일 017A3h)
; 단계 7: 새 행의 남은 두 칸(열 30~31)을 그린다. 이 뒤로는 단계 8에서 기다린다.
scroll_step7_draw_cols_30_31:
        ld   de,0f01eh                  ; 57A3  X = F0h, 열 30
        ld   b,002h                     ; 57A6  남은 두 칸
        call scroll_draw_row_tiles      ; 57A8  B칸을 그린다
        jr   L_57AE                     ; 57AB

; ---- scroll_step8_idle   57ADh  (파일 017ADh)
; 단계 8: 한 행을 다 그렸으므로 다음 8픽셀 경계까지 아무것도 하지 않는다.
scroll_step8_idle:
        ret                             ; 57AD  단계를 올리지 않는다

; 단계 0~7의 공통 끝: 다음 틱에 할 단계로 넘어간다.
L_57AE:
        ld   hl,g_row_transfer_step     ; 57AE
        inc  (hl)                       ; 57B1  다음 단계로
        ret                             ; 57B2

; 점프나 건너뛰기로 스크롤 위치가 바뀐 뒤 그 자리의 목록 바이트를 다시 해석한다.
L_57B3:
        ld   hl,(g_scroll_pos)          ; 57B3  바뀐 위치
        jr   L_57BF                     ; 57B6

; ---- scroll_pos_advance   57B8h  (파일 017B8h)
; 스크롤 위치를 한 행 올리고, 그 자리의 지도 목록 제어 코드를 처리한다.
; 출력: g_scroll_pos, g_scroll_freeze_req 등. 파괴: AF, DE, HL.
; 목록은 블록 번호(1바이트 = 4행)의 나열이고, FCh 이상은 제어 코드이다.
;   FFh lo hi = 위치를 lo/hi로 바꿈,  FCh = 스크롤 정지
;   FEh lo hi = 이 스테이지의 보스를 깼으면 다음으로, 아니면 점프
;   FDh lo hi = 보스를 깼으면 점프, 아니면 다음으로
; ROM의 목록 3개에는 FFh와 FCh만 있고 FDh·FEh는 쓰이지 않는다. 호출: 단계 0.
scroll_pos_advance:
        ld   hl,(g_scroll_pos)          ; 57B8  위치를 한 행 올린 뒤 목록의 제어 코드를 본다
        inc  hl                         ; 57BB  한 행 위로
        ld   (g_scroll_pos),hl          ; 57BC
L_57BF:
        call map_list_ptr_for_pos       ; 57BF  HL = 이 위치의 목록 바이트
        ld   a,(hl)                     ; 57C2  블록 번호 또는 제어 코드
        inc  a                          ; 57C3  FFh이면 0이 된다
        jr   z,L_580E                   ; 57C4  FFh: 조건 없는 점프
        inc  a                          ; 57C6
        jr   z,L_57FC                   ; 57C7  FEh: 보스를 깨지 않았으면 점프
        inc  a                          ; 57C9
        jr   z,L_57D7                   ; 57CA  FDh: 보스를 깼으면 점프
        inc  a                          ; 57CC
        ret  nz                         ; 57CD  FCh도 아니면 보통 블록 번호
        xor  a                          ; 57CE
        ld   (g_new_row_flag),a         ; 57CF  효과 없음: 돌아간 뒤 576Ah가 1로 덮어쓴다
        inc  a                          ; 57D2  요청 비트로 쓸 1
        ld   (g_scroll_freeze_req),a    ; 57D3  FCh: bit0 = 스크롤 정지 요청
        ret                             ; 57D6

; FDh: 이 스테이지의 보스를 이미 깼으면 점프하고, 아니면 보스 구간으로 들어간다.
L_57D7:
        push hl                         ; 57D7  목록 위치 보관
        call test_stage_boss_defeated   ; 57D8  이 스테이지의 보스를 깼는지 검사
        pop  hl                         ; 57DB
        jr   nz,L_580E                  ; 57DC  깼음: 뒤의 두 바이트로 점프
        ld   a,001h                     ; 57DE  점프하지 않고 지나가는 표시
        ld   (g_unused_d404),a          ; 57E0  읽는 코드가 없는 변수
        ld   hl,g_boss_dead             ; 57E3  보스 격파 상태를 지운다
        ld   (hl),000h                  ; 57E6
        ld   hl,(g_scroll_pos)          ; 57E8  제어 코드 바로 앞 행의 위치
        dec  hl                         ; 57EB
        ld   (g_map_jump_pos),hl        ; 57EC  쓰기만 하고 읽는 코드는 없음

; 제어 코드 레코드(3바이트)를 건너뛴다. 목록 1바이트가 4행이므로 12행을 더한다.
L_57EF:
        ld   a,00ch                     ; 57EF  3바이트 x 4행
        ld   hl,(g_scroll_pos)          ; 57F1
        call add_hl_a                   ; 57F4  위치에 12행을 더한다
        ld   (g_scroll_pos),hl          ; 57F7
        jr   L_57B3                     ; 57FA  새 위치의 바이트를 다시 해석

; FEh: 이 스테이지의 보스를 깼으면 레코드를 건너뛰고, 아니면 점프한다.
L_57FC:
        push hl                         ; 57FC
        call test_stage_boss_defeated   ; 57FD  이 스테이지의 보스를 깼는지 검사
        pop  hl                         ; 5800
        jr   nz,L_5806                  ; 5801  깼음: 건너뛴다
        jp   L_580E                     ; 5803  아직임: 점프한다

; FEh에서 보스를 깬 경우: 기록한 위치를 지우고 레코드를 건너뛴다.
L_5806:
        ld   hl,00000h                  ; 5806  기록해 둔 위치를 지운다
        ld   (g_map_jump_pos),hl        ; 5809
        jr   L_57EF                     ; 580C

; 제어 코드 뒤의 워드를 새 스크롤 위치로 삼고 배치 색인을 처음으로 되돌린다.
L_580E:
        inc  hl                         ; 580E  제어 코드 다음 바이트
        ld   a,(hl)                     ; 580F  HL = 새 위치 (하위, 상위 순)
        inc  hl                         ; 5810
        ld   h,(hl)                     ; 5811
        ld   l,a                        ; 5812
        ld   (g_scroll_pos),hl          ; 5813
        call reset_spawn_indices        ; 5816  객체 배치 목록도 처음부터
        jr   L_57B3                     ; 5819  도착한 곳도 제어 코드일 수 있다

; ---- reset_spawn_indices   581Bh  (파일 0181Bh)
; 편대 목록과 객체 B 배치 목록의 색인을 0으로 한다. 파괴: A, HL. 호출: 57B8h의 점프 처리.
reset_spawn_indices:
        xor  a                          ; 581B
        ld   hl,g_formation_index       ; 581C  편대 목록 색인
        ld   (hl),a                     ; 581F
        ld   hl,g_spawn_index           ; 5820  객체 B 배치 목록 색인
        ld   (hl),a                     ; 5823
        ret                             ; 5824

; ---- map_list_ptr_for_pos   5825h  (파일 01825h)
; 현재 스크롤 위치에 해당하는 지도 목록의 주소를 구한다.
; 출력: HL = g_map_list + g_scroll_pos / 4. 파괴: DE, F. 호출: scroll_pos_advance.
map_list_ptr_for_pos:
        ld   hl,(g_scroll_pos)          ; 5825
        srl  h                          ; 5828  블록 하나가 4행이므로 2비트 오른쪽으로
        rr   l                          ; 582A
        srl  h                          ; 582C
        rr   l                          ; 582E  여기까지 HL = 위치 / 4
        ld   de,(g_map_list)            ; 5830  현재 지역의 블록 목록
        add  hl,de                      ; 5834
        ret                             ; 5835

; ---- test_stage_boss_defeated   5836h  (파일 01836h)
; 현재 스테이지의 보스를 깼는지 검사한다.
; 출력: 0이 아니면(NZ) 이미 깸. 파괴: A, HL. 호출: scroll_pos_advance의 FDh·FEh 처리.
; ROM의 지도 목록에 FDh·FEh가 없어 실제로는 불리지 않는 것으로 보인다(추정).
test_stage_boss_defeated:
        ld   a,(g_stage)                ; 5836  스테이지 번호 1~6
        dec  a                          ; 5839  스테이지 1이 bit0
        and  007h                       ; 583A  색인 0~7로 제한
        ld   hl,tbl_bit_mask            ; 583C
        call add_hl_a                   ; 583F  해당 비트의 마스크 주소
        ld   a,(g_boss_defeated_bits)   ; 5842  깬 보스의 비트들
        and  (hl)                       ; 5845  NZ = 이 스테이지의 보스를 깼음
        ret                             ; 5846

; ---- tbl_bit_mask   5847h-584Eh  (파일 01847h, 8바이트)
; 비트 마스크 8개(bit0~bit7). test_stage_boss_defeated이 (g_stage - 1) & 7로 읽는다.
tbl_bit_mask:
        db 01h,02h,04h,08h,10h,20h,40h,80h      ; 5847  bit0부터 bit7까지

; ---- scroll_draw_row_full   584Fh  (파일 0184Fh)
; 새 행의 32칸을 한 번에 그린다. 호출하는 코드를 찾지 못함.
scroll_draw_row_full:
        ld   de,00000h                  ; 584F  X = 0, 열 0
        ld   b,020h                     ; 5852  한 행 전체 32칸
        jr   scroll_draw_row_tiles      ; 5854

; ---- scroll_draw_row_5tiles   5856h  (파일 01856h)
; 새 행에서 5칸을 그린다. 입력: D = 화면 X, E = 열. 아래로 이어진다. 호출: 단계 1~6.
scroll_draw_row_5tiles:
        ld   b,005h                     ; 5856  한 틱에 그리는 칸 수

; ---- scroll_draw_row_tiles   5858h  (파일 01858h)
; 방금 링 버퍼에 만든 행에서 B칸을 화면 위쪽 바깥에 그린다.
; 입력: D = 화면 X, E = 열 번호, B = 칸 수. 파괴: AF, BC, DE, HL.
; 단계 0이 쓰기 위치를 이미 한 행 올렸으므로 20h를 더해 방금 만든 행을 찾는다.
; 그리는 곳은 화면 윗변보다 20h~27h라인 위여서 아직 보이지 않는다.
scroll_draw_row_tiles:
        push de                         ; 5858  화면 X를 보관
        ld   d,000h                     ; 5859  DE = 열 번호
        ld   hl,(g_ring_write_ptr)      ; 585B
        add  hl,de                      ; 585E  쓰기 위치 + 열
        ld   de,00020h                  ; 585F  한 행 아래 = 방금 만든 행
        add  hl,de                      ; 5862  쓰기 위치 + 열 + 20h
        res  2,h                        ; 5863  E400h를 넘으면 E000h로 감는다
        pop  de                         ; 5865
        ld   a,(g_vscroll_px)           ; 5866  화면 맨 위 라인의 VRAM Y
        sub  020h                       ; 5869  화면 위로 32라인
        and  0f8h                       ; 586B  타일 경계에 맞춘다
        ld   e,a                        ; 586D  DE = 그릴 좌표 (D = X, E = Y)
L_586E:
        ld   a,(hl)                     ; 586E  타일 번호
        call draw_map_tile              ; 586F
        inc  hl                         ; 5872
        call advance_tile_cursor        ; 5873  다음 칸 (X에 8을 더함)
        djnz L_586E                     ; 5876
        ret                             ; 5878

; ---- draw_map_tile   5879h  (파일 01879h)
; 배경 타일 한 장을 페이지 1의 그림 시트에서 화면으로 복사한다.
; 입력: A = 타일 번호, D = X, E = Y. BC, DE, HL은 보존한다.
; 보통은 L_5024에서 8x8을 복사한다. 원본 X = (번호 & 1Fh) x 8, Y = (번호 >> 5) x 8.
; g_map_wide_tile_flag의 bit0이 1이고 번호가 D0h 이상이면 32x8 조각을 그린다.
; 그 비트를 켜는 코드를 찾지 못해 32x8 경로는 실행되지 않는 것으로 보인다(추정).
draw_map_tile:
        push hl                         ; 5879  시트 원본은 X = (번호 & 1Fh) x 8, Y = (번호 >> 5) x 8, 페이지 1
        ld   hl,g_map_wide_tile_flag    ; 587A
        bit  0,(hl)                     ; 587D  32x8 조각을 쓰는지
        pop  hl                         ; 587F
        jp   z,L_5024                   ; 5880  0: 보통 8x8 타일
        cp   0d0h                       ; 5883  D0h 이상만 넓은 조각
        jr   nc,L_588A                  ; 5885
        jp   L_5024                     ; 5887  D0h 미만은 이때도 8x8

; 32x8 조각: X가 32의 배수일 때만 그린다.
; 그리지 않고 돌아갈 때는 ex af,af'를 되돌리지 않아 AF가 바뀐 채로 남는다.
L_588A:
        ex   af,af'                     ; 588A  타일 번호를 AF'에 보관
        ld   a,d                        ; 588B
        and  01fh                       ; 588C  X가 32의 배수인지
        ret  nz                         ; 588E  조각의 중간 칸은 그리지 않음
        ex   af,af'                     ; 588F  타일 번호를 되찾는다
        jp   L_505B                     ; 5890  32x8 조각 복사

; ---- draw_initial_map   5893h  (파일 01893h)
; 링 버퍼를 현재 스크롤 위치의 지도로 채우고 화면 전체를 그린다.
; 파괴: AF, BC, DE, HL과 보조 레지스터. 호출: 지역 적재(5D49h).
draw_initial_map:
        call map_banks_10_11_12         ; 5893  지도 자료가 있는 뱅크
        call map_fill_ring              ; 5896  32행을 모두 링 버퍼에 푼다
        call blit_ring_to_screen        ; 5899  링 버퍼 전체를 화면에 그린다
        jp   map_banks_1_2_C10C         ; 589C

; ---- blit_ring_to_screen   589Fh  (파일 0189Fh)
; 링 버퍼 전체(32x32 타일)를 페이지 0에 그린다. 아래 draw_map_tile_rect로 이어진다.
; 호출: draw_initial_map, 뱅크 6의 엔딩 장면 준비.
blit_ring_to_screen:
        ld   a,001h                     ; 589F  원본 = 페이지 1, 대상 = 페이지 0
        ld   (g_vdp_copy_page),a        ; 58A1
        ld   hl,g_map_ring              ; 58A4  링 버퍼의 처음부터 (스크롤 0일 때 화면 맨 위)
        ld   bc,02020h                  ; 58A7  가로 32칸, 세로 32칸
        ld   de,00000h                  ; 58AA  화면 (0,0)부터

; ---- draw_map_tile_rect   58ADh  (파일 018ADh)
; 타일 번호 배열을 직사각형으로 그린다. 번호 0도 그린다.
; 입력: HL = 번호 배열, B = 가로 칸, C = 세로 칸, D = X, E = Y.
; 출력: HL = 배열 끝. 파괴: AF, BC, DE. 직접 호출: 뱅크 6의 엔딩 첫 장면.
draw_map_tile_rect:
        push bc                         ; 58AD  가로 칸 수 보관
        push de                         ; 58AE  행의 시작 좌표 보관
L_58AF:
        ld   a,(hl)                     ; 58AF  타일 번호
        inc  hl                         ; 58B0
        call draw_map_tile              ; 58B1
        call advance_tile_cursor        ; 58B4  X += 8 (한 바퀴 돌면 Y += 8)
        djnz L_58AF                     ; 58B7
        pop  de                         ; 58B9  행의 시작 좌표로
        ld   a,e                        ; 58BA
        add  a,008h                     ; 58BB  한 타일 아래로
        ld   e,a                        ; 58BD
        pop  bc                         ; 58BE
        dec  c                          ; 58BF  남은 행 수
        jr   nz,draw_map_tile_rect      ; 58C0  다음 행은 HL을 이어서 쓴다
        ret                             ; 58C2

; ---- draw_tilemap   58C3h  (파일 018C3h)
; 타일 번호 배열을 직사각형으로 그리되 번호 0인 칸은 건너뛴다.
; 입력: HL = 번호 배열, B = 가로 칸, C = 세로 칸, D = X, E = Y. 파괴: AF, BC, DE, HL.
; 타일은 불투명하게 복사하며 스크롤값은 더하지 않는다. 호출: draw_title_screen.
draw_tilemap:
        push bc                         ; 58C3  가로 칸 수 보관
        push de                         ; 58C4  행의 시작 좌표 보관
L_58C5:
        ld   a,(hl)                     ; 58C5  타일 번호
        or   a                          ; 58C6  0 = 빈칸 (플래그는 inc hl 뒤에도 남는다)
        inc  hl                         ; 58C7
        jr   z,L_58CD                   ; 58C8  0이면 그리지 않고 다음 칸
        call draw_map_tile              ; 58CA
L_58CD:
        call advance_tile_cursor        ; 58CD  다음 칸 (X에 8을 더함)
        djnz L_58C5                     ; 58D0
        pop  de                         ; 58D2  행의 시작 좌표로
        ld   a,e                        ; 58D3
        add  a,008h                     ; 58D4  한 타일 아래로
        ld   e,a                        ; 58D6
        pop  bc                         ; 58D7
        dec  c                          ; 58D8  남은 행 수
        jr   nz,draw_tilemap            ; 58D9
        ret                             ; 58DB

; ---- draw_buffer_ea00_screen   58DCh  (파일 018DCh)
; EA00h 버퍼에 만들어 둔 32x32 타일 화면을 투명 복사로 그린다. 아래로 이어진다.
; 플레이 중 충돌 상자 목록(g_probes)으로 쓰는 주소를 화면 버퍼로 다시 쓴다.
; 호출: 뱅크 2의 F5 스테이지 지도, 뱅크 6의 메시지 화면.
draw_buffer_ea00_screen:
        ld   hl,g_probes                ; 58DC  화면 버퍼로 쓰는 EA00h
        ld   bc,02020h                  ; 58DF  가로 32칸, 세로 32칸
        ld   de,00000h                  ; 58E2  화면 (0,0)부터

; ---- draw_tile_rect_scrolled   58E5h  (파일 018E5h)
; 타일 번호 배열을 스크롤에 맞춰 투명 복사로 그린다. 번호 0인 칸은 건너뛴다.
; 입력: HL = 번호 배열, B = 가로 칸, C = 세로 칸, D = X, E = Y(화면 기준).
; 파괴: AF, BC, DE, HL. 색 0인 점은 배경이 비친다. 호출: draw_title_logo, 뱅크 2의 지역 지도.
draw_tile_rect_scrolled:
        push bc                         ; 58E5  가로 칸 수 보관
        push de                         ; 58E6  행의 시작 좌표 보관
L_58E7:
        ld   a,(hl)                     ; 58E7  타일 번호
        inc  hl                         ; 58E8
        or   a                          ; 58E9
        jr   z,L_58F1                   ; 58EA  0 = 빈칸
        push de                         ; 58EC  아래 루틴이 E에 스크롤값을 더하므로 보관
        call draw_tile_transparent_scrolled; 58ED  g_vscroll_px만큼 내린 자리에 투명 복사
        pop  de                         ; 58F0
L_58F1:
        call advance_tile_cursor        ; 58F1  다음 칸 (X에 8을 더함)
        djnz L_58E7                     ; 58F4
        pop  de                         ; 58F6  행의 시작 좌표로
        ld   a,e                        ; 58F7
        add  a,008h                     ; 58F8  한 타일 아래로
        ld   e,a                        ; 58FA
        pop  bc                         ; 58FB
        dec  c                          ; 58FC  남은 행 수
        jr   nz,draw_tile_rect_scrolled ; 58FD
        ret                             ; 58FF

; ---- map_setup   5900h  (파일 01900h)
; 현재 지역의 지도 자료 주소를 정하고 스크롤 상태를 초기화한다.
; 입력: g_area, g_area_group, g_restart_pos. 파괴: AF, HL.
; 출력: g_map_list, g_block_table, g_metatile_table, g_scroll_pos. 재시작 위치는 읽은 뒤 0으로 한다.
; 호출: 지역 적재(5D49h), 뱅크 6의 엔딩 장면 준비.
map_setup:
        ld   hl,tbl_map_list_by_area    ; 5900  지역별 블록 목록 표
        ld   a,(g_area)                 ; 5903
        call read_word_table_hl         ; 5906  HL = 표의 A번째 워드
        ld   (g_map_list),hl            ; 5909  현재 지역의 목록
        ld   hl,tbl_blocks_by_area      ; 590C  지역별 블록 표
        ld   a,(g_area)                 ; 590F
        call read_word_table_hl         ; 5912
        ld   (g_block_table),hl         ; 5915  현재 지역의 블록
        ld   hl,tbl_metatile_by_group   ; 5918  지역 그룹별 메타타일 표
        ld   a,(g_area_group)           ; 591B  이 표만 지역 그룹(0~7)으로 고른다
        call read_word_table_hl         ; 591E
        ld   (g_metatile_table),hl      ; 5921  현재 그룹의 메타타일
        ld   hl,(g_restart_pos)         ; 5924  재시작할 스크롤 위치
        ld   (g_scroll_pos),hl          ; 5927  여기부터 지도를 그린다
        ld   hl,00000h                  ; 592A
        ld   (g_restart_pos),hl         ; 592D  한 번 쓴 재시작 위치는 지운다
        ld   (g_scroll_fine),hl         ; 5930  스크롤 픽셀값도 0
        xor  a                          ; 5933
        ld   (g_row_transfer_step),a    ; 5934  행 전송 단계 0
        ld   (g_scroll_freeze_req),a    ; 5937  스크롤 정지 요청 해제
        ret                             ; 593A

; ---- tbl_metatile_by_group   593Bh-594Ah  (파일 0193Bh, 16바이트)
; 지역 그룹별 메타타일 표의 주소(뱅크 10). 색인 = g_area_group(0~7). map_setup이 읽는다.
; 메타타일 하나는 16바이트 = 4x4 타일 번호. 그룹 6과 7은 같은 표를 쓴다.
tbl_metatile_by_group:
        dw map_metatiles_group0         ; 593B  그룹 0
        dw map_metatiles_group1         ; 593D  그룹 1
        dw map_metatiles_group2         ; 593F  그룹 2
        dw map_metatiles_group3         ; 5941  그룹 3
        dw map_metatiles_group4         ; 5943  그룹 4
        dw map_metatiles_group5         ; 5945  그룹 5
        dw map_metatiles_group6_7       ; 5947  그룹 6
        dw map_metatiles_group6_7       ; 5949  그룹 7 (6과 같음)

; ---- tbl_blocks_by_area   594Bh-597Ah  (파일 0194Bh, 48바이트)
; 지역별 블록 표의 주소(뱅크 10~11). 색인 = g_area, 워드 24개. map_setup이 읽는다.
; 블록 하나는 8바이트 = 가로로 놓인 메타타일 번호 8개. 18~23(보스 구역)은 같은 표를 쓴다.
; 지역 24의 항목은 없다. 24를 넣으면 다음 표의 첫 워드를 읽게 된다.
tbl_blocks_by_area:
        dw map_blocks_area00            ; 594B  지역 0
        dw map_blocks_area01            ; 594D  지역 1
        dw map_blocks_area02            ; 594F  지역 2
        dw map_blocks_area03            ; 5951  지역 3
        dw map_blocks_area04            ; 5953  지역 4
        dw map_blocks_area05            ; 5955  지역 5
        dw map_blocks_area06            ; 5957  지역 6
        dw map_blocks_area07            ; 5959  지역 7
        dw map_blocks_area08            ; 595B  [8]
        dw map_blocks_area09            ; 595D  [9]
        dw map_blocks_area10            ; 595F  [10]
        dw map_blocks_area11            ; 5961  [11]
        dw map_blocks_area12            ; 5963  [12]
        dw map_blocks_area13            ; 5965  [13]
        dw map_blocks_area14            ; 5967  [14]
        dw map_blocks_area15            ; 5969  [15]
        dw map_blocks_area16            ; 596B  [16]
        dw map_blocks_area17            ; 596D  [17]
        dw map_blocks_boss_rooms        ; 596F  [18]
        dw map_blocks_boss_rooms        ; 5971  [19]
        dw map_blocks_boss_rooms        ; 5973  [20]
        dw map_blocks_boss_rooms        ; 5975  [21]
        dw map_blocks_boss_rooms        ; 5977  [22]
        dw map_blocks_boss_rooms        ; 5979  [23]

; ---- tbl_map_list_by_area   597Bh-59ACh  (파일 0197Bh, 50바이트)
; 지역별 블록 목록의 주소(뱅크 12). 색인 = g_area, 워드 25개. map_setup이 읽는다.
; 지역 0~17은 같은 목록(48블록 뒤 처음으로 되돌아감)을, 보스 구역은 11블록 뒤 멈추는 목록을 쓴다.
; 보스 구역의 목록은 두 가지로, 20·22는 b, 18·19·21·23은 a이다. 24는 일반 목록이다.
; 24번 항목이 실제로 쓰이는지는 확인하지 못했다.
tbl_map_list_by_area:
        dw map_list_stage_areas         ; 597B  지역 0
        dw map_list_stage_areas         ; 597D  지역 1
        dw map_list_stage_areas         ; 597F  지역 2
        dw map_list_stage_areas         ; 5981  지역 3
        dw map_list_stage_areas         ; 5983  지역 4
        dw map_list_stage_areas         ; 5985  지역 5
        dw map_list_stage_areas         ; 5987  지역 6
        dw map_list_stage_areas         ; 5989  지역 7
        dw map_list_stage_areas         ; 598B  [8]
        dw map_list_stage_areas         ; 598D  [9]
        dw map_list_stage_areas         ; 598F  [10]
        dw map_list_stage_areas         ; 5991  [11]
        dw map_list_stage_areas         ; 5993  [12]
        dw map_list_stage_areas         ; 5995  [13]
        dw map_list_stage_areas         ; 5997  [14]
        dw map_list_stage_areas         ; 5999  [15]
        dw map_list_stage_areas         ; 599B  [16]
        dw map_list_stage_areas         ; 599D  [17]
        dw map_list_boss_rooms_a        ; 599F  [18]
        dw map_list_boss_rooms_a        ; 59A1  [19]
        dw map_list_boss_rooms_b        ; 59A3  [20]
        dw map_list_boss_rooms_a        ; 59A5  [21]
        dw map_list_boss_rooms_b        ; 59A7  [22]
        dw map_list_boss_rooms_a        ; 59A9  [23]
        dw map_list_stage_areas         ; 59AB  [24]

; ---- map_fill_ring   59ADh  (파일 019ADh)
; 링 버퍼 32행을 현재 스크롤 위치에서 아래쪽으로 채운다.
; 출력: 링 버퍼 전체, g_ring_write_ptr = g_map_ring_bottom. 파괴: AF, BC, DE, HL과 보조 레지스터.
; g_scroll_pos의 행을 링의 27행에 두고, 28~31행과 0~26행에 한 행씩 아래 지도를 넣는다.
; 호출: draw_initial_map.
map_fill_ring:
        ld   hl,g_map_ring_bottom       ; 59AD  링의 27행부터 (화면 맨 위보다 5행 위)
        ld   (g_ring_write_ptr),hl      ; 59B0
        ld   hl,(g_scroll_pos)          ; 59B3  27행에 놓일 지도 위치
        ld   b,020h                     ; 59B6  링 전체 32행
        call map_fill_rows              ; 59B8
        ld   hl,g_map_ring_bottom       ; 59BB  다음 새 행도 27행부터 쓴다
        ld   (g_ring_write_ptr),hl      ; 59BE
        ret                             ; 59C1

; ---- map_fill_rows   59C2h  (파일 019C2h)
; 지도 행을 B개 풀어 링 버퍼에 위에서 아래로 쓴다.
; 입력: HL = 첫 행의 스크롤 위치, B = 행 수, g_ring_write_ptr. 파괴: AF, BC, DE, HL과 보조 레지스터.
map_fill_rows:
        push hl                         ; 59C2
        push bc                         ; 59C3
        call map_unpack_row             ; 59C4  HL 위치의 한 행을 푼다
        ld   hl,(g_ring_write_ptr)      ; 59C7
        ld   de,00020h                  ; 59CA  링에서 한 행 아래
        add  hl,de                      ; 59CD
        res  2,h                        ; 59CE  E400h를 넘으면 E000h로 감는다
        ld   (g_ring_write_ptr),hl      ; 59D0
        pop  bc                         ; 59D3
        pop  hl                         ; 59D4
        dec  hl                         ; 59D5  지도에서는 한 행 아래
        djnz map_fill_rows              ; 59D6
        ret                             ; 59D8

; 목록 바이트가 E0h 이상(블록 번호가 아님)일 때: 스크롤 위치를 3행 올려 다시 그린다.
; 호출자가 준 위치가 아니라 g_scroll_pos를 쓴다. 정상 진행에서는 오지 않는 것으로 보인다(추정).
L_59D9:
        ld   hl,(g_scroll_pos)          ; 59D9
        inc  hl                         ; 59DC  3행 위로
        inc  hl                         ; 59DD
        inc  hl                         ; 59DE
        ld   (g_scroll_pos),hl          ; 59DF

; ---- map_unpack_row_at_scroll_pos   59E2h  (파일 019E2h)
; 현재 스크롤 위치의 지도 한 행을 푼다. 아래 map_unpack_row로 이어진다. 호출: 단계 0.
map_unpack_row_at_scroll_pos:
        ld   hl,(g_scroll_pos)          ; 59E2

; ---- map_unpack_row   59E5h  (파일 019E5h)
; 지도 한 행(32타일)을 블록과 메타타일에서 풀어 링 버퍼에 쓴다. 화면에는 그리지 않는다.
; 입력: HL = 스크롤 위치(행 단위), g_ring_write_ptr. 파괴: AF, BC, DE, HL과 보조 레지스터.
; 목록[위치/4] = 블록 번호, 블록 = 메타타일 8개, 메타타일 = 4x4 타일.
; 부호 있는 나눗셈이라 위치가 음수면 목록 앞의 바이트(뱅크 12 A424h~)를 읽는다.
; 재시작 뒤처럼 위치가 1Fh보다 작을 때 아래쪽 행을 채우는 자료이다.
map_unpack_row:
        ld   c,l                        ; 59E5  하위 2비트(블록 안의 행)를 나중에 쓴다
        sra  h                          ; 59E6  부호를 지키며 HL / 4
        rr   l                          ; 59E8
        sra  h                          ; 59EA
        rr   l                          ; 59EC
        ld   de,(g_map_list)            ; 59EE  현재 지역의 블록 목록
        add  hl,de                      ; 59F2  HL = 이 행이 속한 목록 바이트
        ld   a,(hl)                     ; 59F3
        cp   0e0h                       ; 59F4  E0h 이상은 블록 번호가 아님
        jr   nc,L_59D9                  ; 59F6  제어 코드: 위치를 옮겨 다시
        ld   l,a                        ; 59F8  HL = 블록 번호
        ld   h,000h                     ; 59F9
        add  hl,hl                      ; 59FB  블록 하나가 8바이트
        add  hl,hl                      ; 59FC
        add  hl,hl                      ; 59FD
        ld   de,(g_block_table)         ; 59FE  현재 지역의 블록 표
        add  hl,de                      ; 5A02  HL = 블록의 메타타일 번호 8개
        ld   a,c                        ; 5A03
        and  003h                       ; 5A04  블록 안에서 몇 번째 행인가 (0 = 맨 아래)
        xor  003h                       ; 5A06  메타타일은 위에서 아래로 저장되어 뒤집는다
        add  a,a                        ; 5A08  한 행이 4바이트
        add  a,a                        ; 5A09
        exx                             ; 5A0A  보조 레지스터로 바꾼다
        ld   l,a                        ; 5A0B
        ld   h,000h                     ; 5A0C
        ld   de,(g_metatile_table)      ; 5A0E  현재 그룹의 메타타일 표
        add  hl,de                      ; 5A12  표 시작 + 행 위치
        ld   (g_metatile_row_ptr),hl    ; 5A13  모든 메타타일에 더할 기준 주소
        ld   de,(g_ring_write_ptr)      ; 5A16  DE' = 링 버퍼에 쓸 곳
        jp   L_5A1D                     ; 5A1A  바로 다음 줄로 가는 점프

; 메타타일 8개에서 같은 행의 타일 4개씩을 링 버퍼로 복사한다.
; HL = 메타타일 번호, B = 남은 개수, HL' = 타일 번호, DE' = 링 버퍼.
L_5A1D:
        exx                             ; 5A1D
        ld   b,008h                     ; 5A1E  가로 메타타일 8개
L_5A20:
        ld   a,(hl)                     ; 5A20  메타타일 번호
        inc  hl                         ; 5A21
        exx                             ; 5A22  복사용 레지스터로
        ld   h,000h                     ; 5A23  HL = 메타타일 번호
        ld   l,a                        ; 5A25
        add  hl,hl                      ; 5A26  메타타일 하나가 16바이트
        add  hl,hl                      ; 5A27
        add  hl,hl                      ; 5A28
        add  hl,hl                      ; 5A29
        ld   bc,(g_metatile_row_ptr)    ; 5A2A  고른 행의 기준 주소
        add  hl,bc                      ; 5A2E
        ldi                             ; 5A2F  타일 번호 4개 복사
        ldi                             ; 5A31
        ldi                             ; 5A33
        ldi                             ; 5A35
        exx                             ; 5A37  번호 읽기용 레지스터로
        djnz L_5A20                     ; 5A38
        ret                             ; 5A3A

; 타이틀 화면을 페이드 없이 바로 다시 그린다.
; 호출: state_post(시작 화면이나 데모 중 입력이 있을 때).
L_5A3B:
        call screen_disable             ; 5A3B  다시 그리는 동안 화면을 끈다
        call title_screen_blank_setup   ; 5A3E  화면을 지우고 타이틀을 한 번 그린다
        call title_screen_build         ; 5A41  다시 그리고 글자를 얹는다
        call vdp_wait_command_end       ; 5A44  VDP 명령이 끝나기를 기다린다
        call palette_apply_title        ; 5A47  완성된 팔레트를 바로 적용
        jp   screen_enable              ; 5A4A  다 그린 뒤 화면을 켠다

; ---- palette_apply_title   5A4Dh  (파일 01A4Dh)
; 타이틀 팔레트 16색을 페이드 없이 바로 설정한다. 파괴: AF, BC, DE, HL.
; 호출: L_5A3B, state_post.
palette_apply_title:
        ld   hl,palette_title_target    ; 5A4D  타이틀의 최종 팔레트
        ld   b,010h                     ; 5A50  16색
        ld   c,000h                     ; 5A52  색 0부터
L_5A54:
        ld   d,(hl)                     ; 5A54  첫 바이트 0RRR0BBB
        inc  hl                         ; 5A55
        ld   e,(hl)                     ; 5A56  둘째 바이트 00000GGG
        inc  hl                         ; 5A57
        ld   a,c                        ; 5A58  A = 색 번호
        inc  c                          ; 5A59
        call palette_set                ; 5A5A  VDP와 VRAM 사본에 함께 쓴다
        djnz L_5A54                     ; 5A5D
        ret                             ; 5A5F

; ---- title_screen_blank_setup   5A60h  (파일 01A60h)
; 타이틀을 그리기 전에 화면을 비우고 팔레트를 검게 한다.
; 스프라이트를 끄고 페이지 0을 색 0으로 지운 뒤 글꼴을 올린다. 파괴: AF, BC, DE, HL.
; ret이 없어 draw_title_screen과 draw_title_logo까지 이어지고, 화면을 켠 채 돌아온다.
; 호출: 부팅 순서(42AEh), L_5A3B.
title_screen_blank_setup:
        xor  a                          ; 5A60
        ld   (g_vscroll_px),a           ; 5A61  스크롤 0
        call sprites_disable            ; 5A64  VDP에서 스프라이트를 끈다
        call hide_all_sprites           ; 5A67  스프라이트를 모두 화면 밖으로
        call clear_page0_color_00       ; 5A6A  페이지 0 전체를 색 0으로
        call load_font_tiles            ; 5A6D  글꼴을 페이지 1의 그림 시트에 올린다
        xor  a                          ; 5A70
        ld   d,a                        ; 5A71  DE = 0000h = 검정
        ld   e,a                        ; 5A72
        ld   b,010h                     ; 5A73  16번 반복
L_5A75:
        inc  a                          ; 5A75  색 1부터 16까지. 16은 색 표의 범위를 넘고 색 0은 빠진다
        push af                         ; 5A76
        call palette_set                ; 5A77
        pop  af                         ; 5A7A
        djnz L_5A75                     ; 5A7B
        ld   b,000h                     ; 5A7D  R#7 = 0: 테두리 색 0
        ld   c,007h                     ; 5A7F
        call WRTVDP                     ; 5A81  돌아온 뒤 아래 루틴으로 이어진다

; ---- draw_title_screen   5A84h  (파일 01A84h)
; 타이틀 그림 두 장과 로고를 그린다. 아래 draw_title_logo로 이어진다.
; 그림마다 타일을 페이지 1에 올리고 32x18칸 타일맵을 겹쳐 그린다.
; 같은 타일 영역을 다시 쓰므로 올리기와 그리기를 번갈아 한다. 호출: title_screen_build.
draw_title_screen:
        ld   hl,tilescript_title_a      ; 5A84  첫 그림의 타일 목록
        ld   a,004h                     ; 5A87  올릴 위치: 4 = 페이지 1의 맨 위 (VRAM 8000h)
        call load_tiles_at_block        ; 5A89  타일을 올린다 (뱅크가 바뀐다)
        call map_banks_13_14_15         ; 5A8C  타일 적재가 뱅크를 바꿔 놓으므로 다시 매핑
        ld   hl,tilemap_title_a         ; 5A8F  뱅크 13의 타일맵 (위 호출로 13~15가 매핑됨)
        ld   bc,02012h                  ; 5A92  가로 32칸, 세로 18칸
        ld   de,00028h                  ; 5A95  그릴 자리: X = 0, Y = 28h
        call draw_tilemap               ; 5A98  불투명 복사
        ld   hl,tilescript_title_b      ; 5A9B  둘째 그림의 타일로 바꿔 올린다
        ld   a,004h                     ; 5A9E
        call load_tiles_at_block        ; 5AA0
        call map_banks_13_14_15         ; 5AA3  타일맵을 읽을 뱅크로 다시
        ld   hl,tilemap_title_b         ; 5AA6  0이 아닌 칸만 첫 그림 위에 얹는다
        ld   bc,02012h                  ; 5AA9  가로 32칸, 세로 18칸
        ld   de,00028h                  ; 5AAC  첫 그림과 같은 자리
        call draw_tilemap               ; 5AAF  겹쳐 그리기
        ld   hl,tilescript_title_logo   ; 5AB2  로고 타일
        ld   a,004h                     ; 5AB5
        call load_tiles_at_block        ; 5AB7
        ld   de,02008h                  ; 5ABA  「火の鳥」 로고 자리: X = 20h, Y = 08h
        ld   hl,08810h                  ; 5ABD  부제 로고 자리: X = 88h, Y = 10h (주소가 아님, 아래에서 DE로 꺼냄)

; ---- draw_title_logo   5AC0h  (파일 01AC0h)
; 로고 「火の鳥」와 부제 「鳳凰編」을 그리고 화면을 켠다.
; 입력: DE = 제목 로고의 X·Y, HL = 부제 로고의 X·Y. 파괴: AF, BC, DE, HL.
; 로고 타일(tilescript_title_logo)이 미리 올라가 있어야 한다.
; 호출: draw_title_screen에서 이어짐, 뱅크 6의 엔딩 세 번째 장면.
draw_title_logo:
        push hl                         ; 5AC0  부제 로고의 좌표 보관
        call map_banks_13_14_15         ; 5AC1
        ld   hl,tilemap_logo_hinotori   ; 5AC4  「火の鳥」 타일맵 (뱅크 13)
        ld   bc,00c04h                  ; 5AC7  가로 12칸, 세로 4칸
        call draw_tile_rect_scrolled    ; 5ACA  색 0을 투명하게 그린다
        ld   hl,tilemap_logo_houou_hen  ; 5ACD  「鳳凰編」 타일맵
        ld   bc,00903h                  ; 5AD0  가로 9칸, 세로 3칸
        pop  de                         ; 5AD3  부제 로고의 좌표
        call draw_tile_rect_scrolled    ; 5AD4  색 0을 투명하게 그린다
        call map_banks_1_2_C10C         ; 5AD7  기본 뱅크로 되돌린다
        jp   screen_enable              ; 5ADA  화면을 켜고 끝

; ---- txt_title_credits   5ADDh-5B06h  (파일 01ADDh, 42바이트)
; 타이틀 화면의 저작권 글자. title_screen_build가 draw_text_list로 그린다.
; 형식: X, Y, 글자들(0 = 빈칸), FEh = 새 X·Y, FFh = 끝.
txt_title_credits:
        db 38h,0B8h                     ; 5ADD  X, Y
        db ":",0,"KADOKAWA",0,"SHOTEN",0FEh     ; 5ADF
        db 38h,0C0h                     ; 5AF1  X, Y
        db ":",0,"TEZUKA",0,"PRODUCTION",0FFh   ; 5AF3

; ---- title_screen_build   5B07h  (파일 01B07h)
; 타이틀 그림과 글자를 그리고 팔레트 페이드를 준비한다. 파괴: AF, BC, DE, HL.
; 호출: 부팅 순서(42B1h), L_5A3B. 둘 다 title_screen_blank_setup 뒤라 같은 그림을 두 번 그린다.
title_screen_build:
        call map_banks_13_14_15         ; 5B07
        call draw_title_screen          ; 5B0A  그림과 로고
        call map_banks_1_2_C10C         ; 5B0D
        ld   hl,txt_title_credits       ; 5B10  KADOKAWA SHOTEN과 TEZUKA PRODUCTION 표시
        call draw_text_list             ; 5B13
        ld   hl,txt_title_konami        ; 5B16  KONAMI 1987과 PUSH SPACE KEY 표시
        call draw_text_list             ; 5B19
        call palette_fade_begin         ; 5B1C  지금 팔레트를 페이드의 출발점으로
        ld   hl,palette_title_target    ; 5B1F  페이드 목표 = 타이틀 팔레트
        jp   palette_fade_set_target    ; 5B22

; ---- palette_fade_in_2_entries   5B25h  (파일 01B25h)
; 페이드 인을 두 색만큼 진행한다. 출력: Z = 페이드 끝. 파괴: AF, BC, DE, HL과 보조 레지스터.
; 색을 15에서 0까지 차례로 돌며 한 번에 한 단계씩 바꾼다. 128번(색마다 8번)이면 끝난다.
; 호출: state01_title(42DEh), 뱅크 6의 엔딩 전환.
palette_fade_in_2_entries:
        call palette_fade_next_entry    ; 5B25  C = 색 번호, HL = 그 색의 현재값
        call palette_fade_in_entry      ; 5B28  목표 쪽으로 한 단계
        call palette_fade_next_entry    ; 5B2B  다음 색
        jp   palette_fade_in_entry      ; 5B2E  둘째 색의 Z 플래그가 결과가 된다

; ---- palette_fade_out_2_entries   5B31h  (파일 01B31h)
; 페이드 아웃을 두 색만큼 진행한다. 출력: Z = 페이드 끝. 파괴: AF, BC, DE, HL.
; 호출: 부팅 순서(429Fh), state01_title(42D7h), 뱅크 6의 엔딩 전환.
palette_fade_out_2_entries:
        call palette_fade_next_entry    ; 5B31  C = 색 번호, HL = 그 색의 현재값
        call palette_fade_out_entry     ; 5B34  검정 쪽으로 한 단계
        call palette_fade_next_entry    ; 5B37  다음 색
        jp   palette_fade_out_entry     ; 5B3A  둘째 색의 Z 플래그가 결과가 된다

; ---- rle_unpack_to_scratch   5B3Dh  (파일 01B3Dh)
; DE의 RLE 자료를 g_scratch(E800h)에 푼다. 호출하는 코드를 찾지 못함.
; 형식: 00h = 끝, 01h~7Fh n = 다음 바이트를 n번, 81h~FFh = 이어지는 (n & 7Fh)바이트를 그대로.
; 80h이면 쓰는 위치를 E800h로 되돌리고 계속한다. 파괴: AF, BC, DE, HL.
rle_unpack_to_scratch:
        ld   hl,g_scratch               ; 5B3D  푼 자료를 쓸 곳
L_5B40:
        ld   a,(de)                     ; 5B40
        and  a                          ; 5B41
        ret  z                          ; 5B42  00h = 끝
        inc  de                         ; 5B43
        ld   b,a                        ; 5B44  원래 값
        and  07fh                       ; 5B45  길이 부분
        cp   b                          ; 5B47  같으면 bit7 = 0
        jr   z,L_5B56                   ; 5B48  반복 구간
        and  a                          ; 5B4A
        jr   z,rle_unpack_to_scratch    ; 5B4B  80h: 출력 위치를 처음으로
        ex   de,hl                      ; 5B4D  HL = 원본, DE = 쓸 곳
        ld   c,a                        ; 5B4E  BC = 복사할 길이
        ld   b,000h                     ; 5B4F
        ldir                            ; 5B51  이어지는 바이트를 그대로 복사
        ex   de,hl                      ; 5B53  레지스터 역할을 되돌린다
        jr   L_5B40                     ; 5B54

; 반복 구간: 다음 바이트를 B번 쓴다.
L_5B56:
        ld   a,(de)                     ; 5B56  반복할 값
        inc  de                         ; 5B57
L_5B58:
        ld   (hl),a                     ; 5B58
        inc  hl                         ; 5B59
        djnz L_5B58                     ; 5B5A
        jr   L_5B40                     ; 5B5C  다음 구간으로

; ---- palette_fade_begin   5B5Eh  (파일 01B5Eh)
; 페이드를 시작한다: 현재 팔레트를 RAM에 복사하고 카운터를 80h로 한다.
; 출력: g_fade_palette_now, g_fade_counter. 파괴: AF, BC, DE, HL.
; 팔레트는 읽을 수 없으므로 palette_set이 VRAM F680h에 남긴 사본을 쓴다.
; 호출: 부팅 순서, state01_title, title_screen_build, 뱅크 6의 엔딩 전환.
palette_fade_begin:
        ld   hl,0f680h                  ; 5B5E  팔레트 사본의 VRAM 주소
        ld   de,g_fade_palette_now      ; 5B61
        ld   bc,00020h                  ; 5B64  16색 x 2바이트
        call vdp_copy_from_vram         ; 5B67
        ld   a,080h                     ; 5B6A  16색 x 8단계 = 128번
        ld   (g_fade_counter),a         ; 5B6C
        ret                             ; 5B6F

; ---- palette_fade_set_target   5B70h  (파일 01B70h)
; 페이드 인의 목표 팔레트를 복사한다. 입력: HL = 32바이트 팔레트. 파괴: BC, DE, HL.
; 호출: title_screen_build, 뱅크 6의 엔딩 전환.
palette_fade_set_target:
        ld   de,g_fade_palette_target   ; 5B70
        ld   bc,00020h                  ; 5B73  16색 x 2바이트
        ldir                            ; 5B76
        ret                             ; 5B78

; ---- palette_fade_next_entry   5B79h  (파일 01B79h)
; 페이드 카운터를 줄이고 이번에 바꿀 색을 고른다.
; 출력: C = 색 번호(카운터 & 0Fh), HL = g_fade_palette_now + 2 x C. 파괴: AF.
palette_fade_next_entry:
        ld   hl,g_fade_counter          ; 5B79
        dec  (hl)                       ; 5B7C  80h에서 0까지 감소
        ld   a,(hl)                     ; 5B7D
        and  00fh                       ; 5B7E  색 15, 14, … 0 순으로 돈다
        ld   c,a                        ; 5B80  색 번호는 호출자가 쓴다
        add  a,a                        ; 5B81  색 하나가 2바이트
        ld   hl,g_fade_palette_now      ; 5B82  현재 팔레트 버퍼
        jp   add_hl_a                   ; 5B85

; ---- palette_fade_out_entry   5B88h  (파일 01B88h)
; 색 하나의 R, B, G를 각각 1씩 줄인다. 0이면 그대로 둔다.
; 입력: HL = 현재값 주소, C = 색 번호. 출력: Z = 페이드 카운터가 0. 파괴: AF, DE, HL.
; 색 형식: 첫 바이트 0RRR0BBB, 둘째 바이트 00000GGG.
palette_fade_out_entry:
        ld   a,(hl)                     ; 5B88
        and  0f0h                       ; 5B89  상위 니블 = R
        jr   z,L_5B8F                   ; 5B8B  이미 0
        sub  010h                       ; 5B8D  R을 1 줄인다
L_5B8F:
        ld   d,a                        ; 5B8F  D = 새 R
        ld   a,(hl)                     ; 5B90
        and  00fh                       ; 5B91  하위 니블 = B
        jr   z,L_5B96                   ; 5B93  이미 0
        dec  a                          ; 5B95  B를 1 줄인다
L_5B96:
        or   d                          ; 5B96  R과 B를 합친다
        ld   (hl),a                     ; 5B97  RAM의 현재값 갱신
        ld   d,a                        ; 5B98  palette_set에 넘길 첫 바이트
        inc  hl                         ; 5B99
        ld   a,(hl)                     ; 5B9A
        and  00fh                       ; 5B9B  둘째 바이트 = G
        jr   z,L_5BA0                   ; 5B9D  이미 0
        dec  a                          ; 5B9F  G를 1 줄인다

; 페이드 인과 아웃의 공통 끝: 새 색을 저장하고 VDP에 쓴 뒤 끝났는지 알린다.
L_5BA0:
        ld   (hl),a                     ; 5BA0  G를 갱신
        inc  hl                         ; 5BA1
        ld   e,a                        ; 5BA2  palette_set에 넘길 둘째 바이트
        ld   a,c                        ; 5BA3  색 번호
        call palette_set                ; 5BA4  VDP와 VRAM 사본에 쓴다
        ld   a,(g_fade_counter)         ; 5BA7  남은 횟수
        and  a                          ; 5BAA  Z = 페이드 끝
        ret                             ; 5BAB

; ---- palette_fade_in_entry   5BACh  (파일 01BACh)
; 색 하나의 R, B, G를 목표값과 다르면 각각 1씩 늘린다.
; 입력: HL = 현재값 주소, C = 색 번호. 출력: Z = 카운터가 0. 파괴: AF, B, DE, HL, HL'.
; 늘리기만 하므로 현재값이 목표보다 큰 색은 맞춰지지 않는다. 검은 화면에서 시작해야 한다.
palette_fade_in_entry:
        ld   a,c                        ; 5BAC  색 번호
        exx                             ; 5BAD  목표 주소는 HL'에 둔다
        add  a,a                        ; 5BAE  색 하나가 2바이트
        ld   hl,g_fade_palette_target   ; 5BAF  목표 팔레트 버퍼
        call add_hl_a                   ; 5BB2  HL' = 이 색의 목표값
        exx                             ; 5BB5
        ld   a,(hl)                     ; 5BB6
        and  0f0h                       ; 5BB7  현재 R
        push af                         ; 5BB9
        exx                             ; 5BBA
        ld   a,(hl)                     ; 5BBB
        and  0f0h                       ; 5BBC  목표 R
        exx                             ; 5BBE
        ld   b,a                        ; 5BBF  B = 목표 R
        pop  af                         ; 5BC0
        cp   b                          ; 5BC1  현재와 목표 비교
        jr   z,L_5BC6                   ; 5BC2  같으면 그대로
        add  a,010h                     ; 5BC4  R을 1 늘린다
L_5BC6:
        ld   d,a                        ; 5BC6  D = 새 R
        ld   a,(hl)                     ; 5BC7
        and  00fh                       ; 5BC8  현재 B
        push af                         ; 5BCA
        exx                             ; 5BCB
        ld   a,(hl)                     ; 5BCC
        and  00fh                       ; 5BCD  목표 B
        inc  hl                         ; 5BCF  목표의 둘째 바이트로
        exx                             ; 5BD0
        ld   b,a                        ; 5BD1  B 레지스터 = 목표 B
        pop  af                         ; 5BD2
        cp   b                          ; 5BD3
        jr   z,L_5BD7                   ; 5BD4  같으면 그대로
        inc  a                          ; 5BD6  B를 1 늘린다
L_5BD7:
        or   d                          ; 5BD7  R과 B를 합친다
        ld   (hl),a                     ; 5BD8  RAM의 현재값 갱신
        ld   d,a                        ; 5BD9  palette_set에 넘길 첫 바이트
        inc  hl                         ; 5BDA
        ld   a,(hl)                     ; 5BDB  현재 G
        and  a                          ; 5BDC
        push af                         ; 5BDD
        exx                             ; 5BDE
        ld   a,(hl)                     ; 5BDF  목표 G
        exx                             ; 5BE0
        ld   b,a                        ; 5BE1
        pop  af                         ; 5BE2
        cp   b                          ; 5BE3  현재와 목표 비교
        jr   z,L_5BE7                   ; 5BE4  같으면 그대로
        inc  a                          ; 5BE6  G를 1 늘린다
L_5BE7:
        jr   L_5BA0                     ; 5BE7  저장과 VDP 쓰기는 페이드 아웃과 공유

; ---- palette_title_target   5BE9h-5C08h  (파일 01BE9h, 32바이트)
; 타이틀 화면 팔레트 16색. 색마다 {0RRR0BBB, 00000GGG}.
; palette_apply_title은 바로 설정하고, title_screen_build는 페이드 목표로 쓴다.
palette_title_target:
        db 70h,00h                      ; 5BE9  색 0: 빨강 7
        db 76h,06h                      ; 5BEB  색 1: 밝은 회색 (R7 G6 B6)
        db 75h,05h                      ; 5BED  색 2 (R7 G5 B5)
        db 74h,04h                      ; 5BEF  색 3 (R7 G4 B4)
        db 73h,03h                      ; 5BF1  색 4 (R7 G3 B3)
        db 60h,00h                      ; 5BF3  색 5: 빨강 6
        db 50h,00h                      ; 5BF5  색 6: 빨강 5
        db 40h,00h                      ; 5BF7  색 7: 빨강 4
        db 30h,00h                      ; 5BF9  색 8
        db 20h,00h                      ; 5BFB  색 9
        db 70h,00h                      ; 5BFD  색 10
        db 10h,00h                      ; 5BFF  색 11
        db 77h,07h                      ; 5C01  색 12
        db 00h,00h                      ; 5C03  색 13
        db 00h,00h                      ; 5C05  색 14
        db 00h,00h                      ; 5C07  색 15

; ---- data_unknown_5C09   5C09h-5C0Ch  (파일 01C09h, 4바이트)
; 용도 미확인 4바이트. 참조하는 코드를 찾지 못함.
data_unknown_5C09:
        db 0Ch,0Fh,0Ch,0Fh              ; 5C09

; ---- palette_list_unref_5C0D   5C0Dh-5C37h  (파일 01C0Dh, 43바이트)
; 참조를 찾지 못한 팔레트 목록. {색 번호, 0RRR0BBB, 00000GGG}가 이어지고 FFh로 끝난다.
; 형식은 palette_load_list의 목록과 맞는다(추정). 색 값은 palette_title_target과 같고 색 13·14만 없다.
palette_list_unref_5C0D:
        db 00h,70h,00h                  ; 5C0D  색 0
        db 01h,76h,06h                  ; 5C10  색 1
        db 02h,75h,05h                  ; 5C13  색 2
        db 03h,74h,04h                  ; 5C16  색 3
        db 04h,73h,03h                  ; 5C19  색 4
        db 05h,60h,00h                  ; 5C1C  색 5
        db 06h,50h,00h                  ; 5C1F  색 6
        db 07h,40h,00h                  ; 5C22  색 7
        db 08h,30h,00h                  ; 5C25  색 8
        db 09h,20h,00h                  ; 5C28  색 9
        db 0Ah,70h,00h                  ; 5C2B  색 10
        db 0Bh,10h,00h                  ; 5C2E  색 11
        db 0Ch,77h,07h                  ; 5C31  색 12
        db 0Fh,00h,00h                  ; 5C34  색 15
        db 0FFh                         ; 5C37  끝

; ---- play_update   5C38h  (파일 01C38h)
; 플레이 중 한 틱의 처리를 모두 한다. 파괴: 모든 레지스터.
; 먼저 직전 틱의 결과를 화면에 반영하고, 스크롤, 적, 플레이어, 무기, 충돌 순으로 갱신한다.
; 플레이어가 상태 2(사망)면 5CB0h의 짧은 순서로 간다.
; 호출: state05_play, 뱅크 1의 demo_play_update.
play_update:
        ld   hl,g_play_frame_counter    ; 5C38  점멸 위상 등에 쓰는 카운터
        inc  (hl)                       ; 5C3B
        call vdp_apply_vscroll          ; 5C3C  직전 틱의 스크롤값을 R#23에 쓴다
        call sprite_table_flip          ; 5C3F  다 써 둔 스프라이트 표를 보이고 다른 쪽을 쓸 준비
        or   a                          ; 5C42
        scf                             ; 5C43  carry를 1로 만든다
        call nc,clear_tile_attr_table   ; 5C44  바로 앞의 scf 때문에 절대 실행되지 않는다
        ld   a,006h                     ; 5C47  플레이어 그림이 있는 뱅크 6
        call set_bank_A000              ; 5C49  이 호출은 항상 실행된다 (실행되지 않는 것은 5C44h뿐)
        call player_upload_sprite_patterns; 5C4C  플레이어 프레임이 바뀌었으면 패턴 전송
        ld   a,003h                     ; 5C4F  보스 코드가 있는 기본 뱅크 3으로 되돌린다
        call set_bank_A000              ; 5C51
        ld   a,(g_cheat_C4D1)           ; 5C54  키워드 aaaaa의 치트
        or   a                          ; 5C57
        jr   z,L_5C65                   ; 5C58  치트가 꺼져 있음
        ld   a,006h                     ; 5C5A  매 틱 6개로 채운다
        ld   (g_area_map_uses),a        ; 5C5C  지역 지도 사용 횟수
        ld   (g_stage_map_count),a      ; 5C5F  스테이지 지도 사용 횟수
        ld   (g_warp_tickets),a         ; 5C62  스테이지 이동권

; 치트 처리 뒤의 본 순서. 요청 플래그를 확정하고 플레이어 상태에 따라 갈라진다.
L_5C65:
        call play_latch_destroy_freeze_requests; 5C65  일괄 파괴와 스크롤 정지 요청을 이번 틱 값으로 확정
        ld   a,(g_player_state)         ; 5C68
        cp   002h                       ; 5C6B  2 = 사망
        jr   z,L_5CB0                   ; 5C6D
        call scroll_update              ; 5C6F  스크롤 정지 처리와 한 틱 진행
        call noop_hook_play_update      ; 5C72  ret만 있는 빈 루틴
        call rank_update                ; 5C75  난이도 랭크 계산
        call spawn_update               ; 5C78  새 행에 맞춘 객체 배치
        call boss_update                ; 5C7B  보스 출현 조건과 보스 갱신
        call enemyA_update_all          ; 5C7E  자동 출현과 객체 A 갱신
        call enemy_shot_update_all      ; 5C81  적 탄 갱신
        call player_update              ; 5C84  이동, 점프, 사망 판정
        call weapon_update              ; 5C87  무기와 플레이어 탄 갱신
        call enemy_shot_apply_shapes    ; 5C8A  적 탄의 모양 적용
        call enemy_shot_sprites_to_sat  ; 5C8D  적 탄을 스프라이트 버퍼에 쓴다
        call enemyA_apply_shapes        ; 5C90
        call enemyA_sprites_to_sat      ; 5C93  객체 A를 스프라이트 버퍼에 쓴다
        call enemyB_update_all          ; 5C96  객체 B 갱신
        call enemyB_draw_all            ; 5C99  객체 B를 배경에 그린다
        call collision_all              ; 5C9C  충돌 판정
        call item_update_all            ; 5C9F  떨어진 아이템 갱신
        call column_wrap_check          ; 5CA2  화면 좌우 끝에서 옆 열로 넘어가는지 검사
        call sprite_upload              ; 5CA5  스프라이트 버퍼를 VRAM으로
        ld   hl,g_sprite_mask_timer     ; 5CA8  가림 처리 뒤 2틱을 세는 타이머
        ld   a,(hl)                     ; 5CAB
        or   a                          ; 5CAC
        ret  z                          ; 5CAD  이미 0
        dec  (hl)                       ; 5CAE
        ret                             ; 5CAF

; 플레이어 상태 2(사망)일 때의 순서. 스크롤, 배치, 무기 발사, 아이템, 열 이동을 하지 않는다.
; 객체 A는 새로 만들지 않고 있는 것만 움직인다. 가림 타이머도 줄이지 않는다.
L_5CB0:
        xor  a                          ; 5CB0
        ld   (g_scroll_delta),a         ; 5CB1  스크롤로 밀리는 양 없음
        call noop_hook_play_update      ; 5CB4  ret만 있는 빈 루틴
        call player_update              ; 5CB7  사망 연출 진행
        call player_shots_update_motion ; 5CBA  이미 쏜 탄은 계속 움직인다
        call player_shots_release_and_draw; 5CBD  끝난 탄을 치우고 나머지를 그린다
        call enemyA_update_slots        ; 5CC0  자동 출현 없이 있는 객체만 갱신
        call enemy_shot_update_all      ; 5CC3
        call enemyA_apply_shapes        ; 5CC6
        call boss_update                ; 5CC9  보스 갱신
        call enemyA_sprites_to_sat      ; 5CCC
        call enemy_shot_apply_shapes    ; 5CCF
        call enemy_shot_sprites_to_sat  ; 5CD2
        call enemyB_update_all          ; 5CD5
        call enemyB_draw_all            ; 5CD8  객체 B를 배경에 그린다
        call collision_all              ; 5CDB  충돌 판정
        jp   sprite_upload              ; 5CDE  스프라이트 버퍼를 VRAM으로

; ---- collision_all   5CE1h  (파일 01CE1h)
; 플레이어와 탄의 판정 상자를 목록에 넣고 모든 대상과 충돌을 검사한다.
; 판정 상자 목록은 g_probes. 호출: play_update의 두 순서.
collision_all:
        call probe_add_player           ; 5CE1  목록을 지우고 플레이어의 상자를 넣는다
        call probe_add_shots            ; 5CE4  플레이어 탄의 상자를 넣는다
        call collide_enemyB             ; 5CE7  객체 B와 판정
        call collide_enemyA             ; 5CEA  객체 A와 판정
        call collide_enemy_shots        ; 5CED  적 탄과 판정
        call collide_items              ; 5CF0  아이템과 판정
        call player_shots_mark_hit      ; 5CF3  맞은 탄에 표시한다
        ret                             ; 5CF6

; ---- clear_tile_attr_table   5CF7h  (파일 01CF7h)
; 타일 속성표 100h바이트를 0으로 지운다. 파괴: BC, DE, HL.
; 부르는 곳은 5C44h 하나인데 그 호출은 실행되지 않는다.
clear_tile_attr_table:
        ld   hl,tbl_tile_attr           ; 5CF7
        ld   de,tbl_tile_attr_1         ; 5CFA
        ld   (hl),000h                  ; 5CFD  첫 바이트 0을
        ld   bc,000ffh                  ; 5CFF  나머지 255바이트로 퍼뜨린다
        ldir                            ; 5D02
        ret                             ; 5D04

; ---- area_load_keep_tiles   5D05h  (파일 01D05h)
; 타일을 다시 올리지 않고 지역을 바꾼다. 같은 스테이지, 같은 지역 그룹으로 옮길 때 쓴다.
; 배경 타일·팔레트·음악은 그대로 두고 5D49h의 적재로 간다. 호출: 뱅크 1의 area_enter_after_gate.
area_load_keep_tiles:
        xor  a                          ; 5D05
        ld   (g_player_init_state_too),a; 5D06  0 = player_init_at_current_pos를 건너뜀
        call blank_screen_for_area_load ; 5D09
        jr   L_5D49                     ; 5D0C  타일과 팔레트 적재를 건너뛴다

; ---- area_load_tiles_and_bgm   5D0Eh  (파일 01D0Eh)
; 타일과 음악까지 새로 올리며 지역을 바꾼다. 같은 스테이지에서 지역 그룹이 달라질 때 쓴다.
; 아이템 타이머는 그대로 둔다. 호출: 뱅크 1의 64F1h.
area_load_tiles_and_bgm:
        xor  a                          ; 5D0E
        ld   (g_player_init_state_too),a; 5D0F  0 = player_init_at_current_pos를 건너뜀
        call blank_screen_for_area_load ; 5D12
        call play_area_bgm              ; 5D15  지역 그룹의 음악
        jr   L_5D31                     ; 5D18

; ---- reset_scroll_speed_and_blank   5D1Ah  (파일 01D1Ah)
; 스크롤 속도를 기본값으로 하고 화면을 비운다. 호출하는 코드를 찾지 못함.
reset_scroll_speed_and_blank:
        call set_default_scroll_speed   ; 5D1A
        jp   blank_screen_for_area_load ; 5D1D

; ---- play_area_setup   5D20h  (파일 01D20h)
; 플레이를 시작할 지역을 처음부터 모두 준비한다. 파괴: 모든 레지스터.
; 아이템 타이머를 지우고, 음악·타일·팔레트·지도·플레이어·배치를 준비한 뒤 화면을 켠다.
; 호출: state04_stage_setup, 뱅크 1의 데모 준비(638Fh).
play_area_setup:
        ld   a,001h                     ; 5D20
        ld   (g_player_init_state_too),a; 5D22  1 = 지형을 보고 플레이어 상태도 정한다
        call reset_d413_d439            ; 5D25  편대·무리 관련 변수 초기화
        call clear_item_timers          ; 5D28  스크롤 정지·무적·몸통 공격 타이머 해제
        call play_area_bgm              ; 5D2B  지역 그룹의 음악 (데모는 37h)
        call blank_screen_for_area_load ; 5D2E  화면을 끄고 스프라이트를 숨긴다

; 글꼴, 공통 타일, 지역 그룹 타일, 팔레트를 올린다. 아래로 이어진다.
L_5D31:
        call load_font_tiles            ; 5D31  글꼴
        call load_font_tiles_extra      ; 5D34  추가 글꼴
        call load_common_tiles          ; 5D37  지역에 상관없이 쓰는 타일
        call fill_sprite_patterns_hex_digits; 5D3A  공통 스프라이트 패턴
        call load_group_tile_sets       ; 5D3D  지역 그룹의 배경 타일과 지형 속성
        call noop_hook_area_setup       ; 5D40  ret만 있는 빈 루틴
        call load_area_palettes         ; 5D43  지역 팔레트
        call nop_area_load_hook         ; 5D46  ret만 있는 빈 루틴

; 지역의 스프라이트, 지도, 플레이어, 객체를 준비하고 화면을 켠다.
; 모드가 1이면 플레이어 초기화 둘을 모두 부른다. 위치는 언제나 재시작 기록에서 온다.
L_5D49:
        call load_area_sprite_patterns  ; 5D49  이 지역에 나오는 객체의 스프라이트
        call load_weapon_sprite_pattern ; 5D4C  장비한 무기의 스프라이트
        call clear_sat_buffer           ; 5D4F  스프라이트 속성 버퍼 비우기
        call set_default_scroll_speed   ; 5D52
        call map_setup                  ; 5D55  지도 자료 주소와 스크롤 위치
        call draw_initial_map           ; 5D58  화면 전체에 지도를 그린다
        ld   a,(g_player_init_state_too); 5D5B
        or   a                          ; 5D5E  0이면 아래 호출을 건너뛴다
        call nz,player_init_at_current_pos; 5D5F  점프 높이를 지우고 지형에 맞는 상태로
        call player_init_from_restart_point; 5D62  X·Y를 재시작 기록에서 읽고 탄과 타이머를 초기화
        call area_objects_reset         ; 5D65  객체 A, 적 탄, 편대, 보스 상태를 지운다
        call stage_spawn_init           ; 5D68  객체 B 배치 목록 준비
        call set_area_vdp_colors        ; 5D6B  테두리와 화면 모드 색
        call vdp_apply_vscroll          ; 5D6E  스크롤 0을 VDP에 반영
        call screen_enable              ; 5D71
        ld   a,002h                     ; 5D74  2틱 동안 시작 위치 근처의 객체 B를 없앤다
        ld   (g_area_start_timer),a     ; 5D76
        ld   a,024h                     ; 5D79  지역 시작 때 요청하는 사운드 24h
        jp   sound_request_filtered     ; 5D7B

; ---- restart_area_from_stage_copy   5D7Eh  (파일 01D7Eh)
; g_stage_copy의 스테이지에서 열 1의 지역을 재시작 지역으로 정한다.
; 지역 = (스테이지 - 1) x 3 + 1. 끝나면 g_stage_copy를 0으로 한다. 파괴: AF, BC, DE, HL.
; 호출하는 코드를 찾지 못함.
restart_area_from_stage_copy:
        ld   a,(g_stage_copy)           ; 5D7E
        dec  a                          ; 5D81  스테이지 1이 0
        ld   b,a                        ; 5D82
        add  a,a                        ; 5D83
        add  a,b                        ; 5D84  x 3 (스테이지마다 지역 3개)
        inc  a                          ; 5D85  + 1 = 열 1의 지역 (열은 0~2)
        ld   (g_restart_area),a         ; 5D86
        call area_info_lookup           ; 5D89  지역의 스테이지·그룹·열을 찾는다
        call area_info_store            ; 5D8C  찾은 값을 현재 지역 정보로 기록
        xor  a                          ; 5D8F
        ld   (g_stage_copy),a           ; 5D90
        ret                             ; 5D93

; ---- clear_item_timers   5D94h  (파일 01D94h)
; 아이템 효과 타이머 셋을 0으로 한다. 파괴: A, F. 호출: play_area_setup.
clear_item_timers:
        xor  a                          ; 5D94
        ld   (g_scroll_stop_timer),a    ; 5D95  스크롤 정지
        ld   (g_invincible_timer),a     ; 5D98  무적
        ld   (g_ram_timer),a            ; 5D9B  몸통 공격
        ret                             ; 5D9E

; ---- set_area_vdp_colors   5D9Fh  (파일 01D9Fh)
; 지역 그룹에 맞게 VDP R#8을 정하고, 테두리 색을 15, 색 15를 검정으로 한다.
; 파괴: AF, BC, DE. 호출: 지역 적재(5D49h).
; R#8의 bit5가 1이면 색 0이 투명이 아니라 팔레트의 색 0으로 보인다. bit1 = 0이라 스프라이트도 켜진다.
set_area_vdp_colors:
        ld   a,(g_area_group)           ; 5D9F
        cp   006h                       ; 5DA2  그룹 6·7인지 (carry = 0~5)
        jr   c,L_5DAF                   ; 5DA4  그룹 0~5
        ld   b,028h                     ; 5DA6  색 0을 불투명하게, 스프라이트 켬
        ld   c,008h                     ; 5DA8  VDP 모드 레지스터 R#8
        call WRTVDP                     ; 5DAA
        jr   L_5DB6                     ; 5DAD

; 지역 그룹 0~5: 색 0을 투명으로 둔다.
L_5DAF:
        ld   b,008h                     ; 5DAF  색 0 투명, 스프라이트 켬
        ld   c,008h                     ; 5DB1  VDP 모드 레지스터 R#8
        call WRTVDP                     ; 5DB3

; 테두리와 색 15를 정한다.
; palette_set의 색 번호는 C가 아니라 A이다. A는 WRTVDP가 남긴 0Fh에 의존한다(BIOS 동작).
L_5DB6:
        ld   bc,00f07h                  ; 5DB6  R#7 = 0Fh: 테두리 색 15
        call WRTVDP                     ; 5DB9
        ld   c,00fh                     ; 5DBC  palette_set은 이 C를 쓰지 않는다
        ld   de,00000h                  ; 5DBE  검정
        jp   palette_set                ; 5DC1  A에 남은 번호의 색을 검정으로

; ---- blank_screen_for_area_load   5DC4h  (파일 01DC4h)
; 지역을 적재하는 동안 화면을 끄고 스프라이트를 숨긴다. 파괴: AF, BC, DE, HL.
; 끝으로 뱅크 1의 autospawn_timers_reset이 자동 출현 타이머 6개를 20h로 한다.
; 호출: 지역 적재의 진입점 3개(5D05h, 5D0Eh, 5D20h).
blank_screen_for_area_load:
        call screen_disable             ; 5DC4
        call hide_all_sprites           ; 5DC7  스프라이트 속성표 두 벌과 버퍼를 E0h로
        call clear_vram_f300_block      ; 5DCA
        xor  a                          ; 5DCD
        ld   (g_unused_c10a),a          ; 5DCE  읽는 코드가 없는 변수
        ld   (g_boot_logo_rows),a       ; 5DD1  부팅 로고 카운터 정리
        jp   autospawn_timers_reset     ; 5DD4  뱅크 1의 루틴으로 이어진다

; ---- clear_vram_f300_block   5DD7h  (파일 01DD7h)
; VRAM F300h부터 80h바이트를 E0h로 채운다. 이 영역의 용도는 확인하지 못했다.
; 스프라이트 속성표(F200h, F600h)를 숨길 때와 같은 값이다. 호출: blank_screen_for_area_load.
clear_vram_f300_block:
        ld   hl,0f300h                  ; 5DD7
        ld   bc,00080h                  ; 5DDA  스프라이트 32개 x 4바이트와 같은 크기
        ld   a,0e0h                     ; 5DDD  화면 밖으로 보내는 Y값과 같음
        jp   vdp_fill                   ; 5DDF

; ---- set_default_scroll_speed   5DE2h  (파일 01DE2h)
; 스크롤 속도를 기본값으로 한다. 파괴: HL. 호출: 지역 적재(5D49h).
; FF00h는 8.8로 -1.0이라 틱마다 한 픽셀씩 위로 진행한다.
set_default_scroll_speed:
        ld   hl,0ff00h                  ; 5DE2  8.8 고정소수점 -1.0
        ld   (g_scroll_speed),hl        ; 5DE5
        ret                             ; 5DE8

; ---- mem_clear_bc_plus_1   5DE9h  (파일 01DE9h)
; HL부터 BC + 1바이트를 0으로 지운다. 파괴: BC, DE, HL.
; BC가 0이면 ldir이 65536번 돌므로 1 이상이어야 한다. 뱅크 0·1·2·6에서 널리 쓴다.
mem_clear_bc_plus_1:
        ld   e,l                        ; 5DE9
        ld   d,h                        ; 5DEA
        inc  de                         ; 5DEB  한 바이트 뒤를 대상으로
        ld   (hl),000h                  ; 5DEC  첫 바이트의 0을
        ldir                            ; 5DEE  뒤로 퍼뜨린다
        ret                             ; 5DF0

; ---- clear_sat_buffer   5DF1h  (파일 01DF1h)
; 스프라이트 속성 버퍼를 E0h로 채워 모두 화면 밖으로 보낸다. 파괴: BC, DE, HL.
; 80h바이트 버퍼보다 한 바이트 많은 E680h까지 쓴다. 호출: 지역 적재(5D49h).
clear_sat_buffer:
        ld   hl,g_sprite_attrs          ; 5DF1
        ld   de,g_sprite_attrs_x        ; 5DF4
        ld   (hl),0e0h                  ; 5DF7  화면 밖의 Y값
        ld   bc,00080h                  ; 5DF9  첫 바이트를 빼고 80h바이트
        ldir                            ; 5DFC
        ret                             ; 5DFE

; ---- find_companion_cart   5DFFh  (파일 01DFFh)
; 모든 슬롯에서 함께 꽂힌 Konami 카트리지를 찾아 종류를 기록한다.
; 출력: g_other_cart_type = 0 없음, 1 = 7FFAh/BFFAh 서명, 2 = 4010h 서명. 파괴: 모든 레지스터.
; 1은 Game Master나 Q-Bert, 2는 King Kong 2로 보인다(서명의 카트리지 번호로 추정).
; 슬롯 0부터 보며 처음 맞는 하나에서 끝난다. 호출: cart_init.
find_companion_cart:
        ld   bc,00400h                  ; 5DFF  B = 기본 슬롯 4개, C = 슬롯 0부터
        ld   hl,EXPTBL                  ; 5E02  슬롯별 확장 여부 표
L_5E05:
        push bc                         ; 5E05  슬롯 번호와 남은 수 보관
        push hl                         ; 5E06
        ld   a,(hl)                     ; 5E07  이 슬롯의 확장 표시
        bit  7,a                        ; 5E08  bit7 = 확장 슬롯
        jr   nz,L_5E1E                  ; 5E0A  확장 슬롯은 2차 슬롯마다 검사
        call companion_probe_slot       ; 5E0C  carry = 찾음, A = 종류

; 한 슬롯의 검사 결과를 받아 기록하거나 다음 슬롯으로 넘어간다.
L_5E0F:
        pop  hl                         ; 5E0F
        pop  bc                         ; 5E10
        jr   c,L_5E1A                   ; 5E11  찾음: A = 1 또는 2
        inc  hl                         ; 5E13  EXPTBL의 다음 슬롯
        inc  c                          ; 5E14  다음 슬롯 번호
        djnz L_5E05                     ; 5E15
        xor  a                          ; 5E17  끝까지 없음: 0
        jr   L_5E1A                     ; 5E18

; 찾은 종류를 기록한다.
L_5E1A:
        ld   (g_other_cart_type),a      ; 5E1A  0, 1, 2 가운데 하나
        ret                             ; 5E1D

; 확장 슬롯이면 2차 슬롯 넷을 모두 검사한다.
L_5E1E:
        call companion_probe_subslots   ; 5E1E
        jr   L_5E0F                     ; 5E21

; ---- companion_probe_subslots   5E23h  (파일 01E23h)
; 확장 슬롯의 2차 슬롯 4개를 차례로 검사한다.
; 입력: A = EXPTBL 값, C = 기본 슬롯 번호. 출력: carry = 찾음, A = 종류. 파괴: 모든 레지스터.
; 슬롯 지정 바이트: bit7 = 확장, bit3~2 = 2차 슬롯, bit1~0 = 기본 슬롯.
companion_probe_subslots:
        and  080h                       ; 5E23  확장 표시만 남긴다
        or   c                          ; 5E25
        ld   c,a                        ; 5E26  2차 슬롯 0부터
        ld   b,004h                     ; 5E27  2차 슬롯 4개
L_5E29:
        push bc                         ; 5E29
        call companion_probe_slot       ; 5E2A
        pop  bc                         ; 5E2D
        ret  c                          ; 5E2E  찾았으면 바로 돌아간다
        ld   a,c                        ; 5E2F
        add  a,004h                     ; 5E30  2차 슬롯 번호 + 1
        ld   c,a                        ; 5E32
        djnz L_5E29                     ; 5E33
        xor  a                          ; 5E35  carry = 0: 없음
        ret                             ; 5E36

; ---- companion_probe_slot   5E37h  (파일 01E37h)
; 슬롯 하나에서 서명을 찾는다. 입력: C = 슬롯 지정 바이트.
; 출력: carry = 찾음, A = 종류(1 또는 2). carry가 0이면 A는 뜻이 없다. 파괴: 모든 레지스터.
; 다른 판본(antxiko/Hinotori-disassembly)은 여기서 슬롯 번호를 F101h에 저장하지만 이 ROM은 하지 않는다.
companion_probe_slot:
        call companion_check_sig_xffa   ; 5E37
        ld   a,001h                     ; 5E3A  종류 1 (플래그는 바뀌지 않음)
        ret  c                          ; 5E3C  7FFAh나 BFFAh 서명이 맞음
        call companion_check_sig_4010   ; 5E3D
        ld   a,002h                     ; 5E40  종류 2. carry는 4010h 비교 결과
        ret                             ; 5E42

; ---- companion_check_sig_4010   5E43h  (파일 01E43h)
; 슬롯의 4010h에서 5바이트를 sig_companion_4010과 비교한다. 출력: carry = 일치.
companion_check_sig_4010:
        ld   de,sig_companion_4010      ; 5E43
        ld   hl,04010h                  ; 5E46  검사하는 슬롯의 4010h (RDSLT로 읽음). 이 ROM의 4010h가 아님
        ld   b,005h                     ; 5E49  비교할 바이트 수
        jr   slot_memcmp                ; 5E4B

; ---- companion_check_sig_xffa   5E4Dh  (파일 01E4Dh)
; 슬롯의 7FFAh에서 6바이트를 비교하고, 다르면 BFFAh도 비교한다. 출력: carry = 일치.
companion_check_sig_xffa:
        ld   de,sig_companion_7FFA      ; 5E4D
        ld   hl,07ffah                  ; 5E50  검사하는 슬롯의 7FFAh
        ld   b,006h                     ; 5E53  비교할 바이트 수
        call slot_memcmp                ; 5E55
        ret  c                          ; 5E58  7FFAh 서명이 맞음
        ld   de,sig_companion_BFFA      ; 5E59
        ld   hl,0bffah                  ; 5E5C  검사하는 슬롯의 BFFAh
        ld   b,006h                     ; 5E5F  아래 비교 루틴으로 이어진다

; ---- slot_memcmp   5E61h  (파일 01E61h)
; 다른 슬롯의 메모리를 이쪽 자료와 비교한다.
; 입력: C = 슬롯, HL = 그 슬롯의 주소, DE = 비교할 자료, B = 길이. 출력: carry = 모두 일치.
; 파괴: AF, B, DE, HL.
slot_memcmp:
        push bc                         ; 5E61  RDSLT가 망가뜨리는 레지스터 보관
        push de                         ; 5E62
        ld   a,c                        ; 5E63  슬롯 지정 바이트
        call RDSLT                      ; 5E64  A = 슬롯의 (HL) 한 바이트
        pop  de                         ; 5E67
        pop  bc                         ; 5E68
        ex   de,hl                      ; 5E69  HL = 비교할 자료
        cp   (hl)                       ; 5E6A  읽은 바이트와 비교
        ex   de,hl                      ; 5E6B
        jr   nz,L_5E74                  ; 5E6C  하나라도 다르면 실패
        inc  hl                         ; 5E6E
        inc  de                         ; 5E6F
        djnz slot_memcmp                ; 5E70
        scf                             ; 5E72  모두 같음
        ret                             ; 5E73

; 다른 바이트가 있음: carry를 0으로 하고 돌아간다.
L_5E74:
        and  a                          ; 5E74  carry를 0으로 = 불일치
        ret                             ; 5E75

; ---- sig_companion_7FFA   5E76h-5E7Bh  (파일 01E76h, 6바이트)
; 다른 카트리지의 7FFAh에 있는 서명 6바이트. companion_check_sig_xffa가 비교한다.
; 끝의 35h AAh는 카트리지 번호 RC735(The Game Master)로 보인다(추정).
sig_companion_7FFA:
        db 00h,30h,31h,13h,35h,0AAh     ; 5E76

; ---- sig_companion_4010   5E7Ch-5E80h  (파일 01E7Ch, 5바이트)
; 다른 카트리지의 4010h에 있는 서명 5바이트. companion_check_sig_4010이 비교한다.
; "CD" 뒤의 07h 45h는 RC745(King Kong 2)로 보인다(추정).
sig_companion_4010:
        db 43h,44h,07h,45h,0FFh         ; 5E7C

; ---- sig_companion_BFFA   5E81h-5E86h  (파일 01E81h, 6바이트)
; 다른 카트리지의 BFFAh에 있는 서명 6바이트. companion_check_sig_xffa가 비교한다.
; 07h 46h는 RC746(Q-Bert)으로 보인다(추정).
sig_companion_BFFA:
        db 0BAh,0B2h,86h,07h,46h,0AAh           ; 5E81

; ---- companion_menu_draw   5E87h  (파일 01E87h)
; 동반 카트리지 메뉴를 그린다: 창을 지우고 테두리와 글자를 얹는다.
; 항목: START GAME, MODIFY STAGE NUMBER, MODIFY PLAYER NUMBER. 파괴: AF, BC, DE, HL.
; 호출: 상태 9의 첫 단계(47A2h).
companion_menu_draw:
        call companion_menu_clear_window; 5E87  HL = 창의 좌표, DE = 크기를 돌려준다
        ld   c,00ch                     ; 5E8A  테두리 색 12
        call vdp_draw_box_outline       ; 5E8C  지운 영역의 가장자리에 테두리
        ld   hl,txt_companion_menu      ; 5E8F
        jp   draw_text_list             ; 5E92

; ---- companion_menu_clear_window   5E95h  (파일 01E95h)
; 메뉴 창을 색 0으로 지운다. 아래 fill_rect_color0으로 이어진다.
; 호출: companion_menu_draw, state09_c110_menu(START GAME을 골랐을 때).
companion_menu_clear_window:
        ld   hl,02098h                  ; 5E95  창의 위치: X = 20h, Y = 98h
        ld   bc,0c038h                  ; 5E98  폭 C0h, 높이 38h

; ---- fill_rect_color0   5E9Bh  (파일 01E9Bh)
; 직사각형을 색 0으로 채운다. 입력: H = X, L = Y, B = 폭, C = 높이(페이지 0).
; 출력: HL = 좌표, D = 폭, E = 높이(vdp_draw_box_outline의 입력과 같음). 파괴: AF, BC.
fill_rect_color0:
        xor  a                          ; 5E9B  색 0
        ld   d,000h                     ; 5E9C  페이지 0
        push bc                         ; 5E9E  크기는 나중에 DE로 돌려준다
        push hl                         ; 5E9F
        call vdp_fill_rect              ; 5EA0
        pop  hl                         ; 5EA3
        pop  de                         ; 5EA4  DE = 폭과 높이
        ret                             ; 5EA5

; ---- clear_rect_draw_outline   5EA6h  (파일 01EA6h)
; 직사각형을 지우고 색 12 테두리를 그린다. 호출하는 코드를 찾지 못함.
clear_rect_draw_outline:
        call fill_rect_color0           ; 5EA6
        ld   c,00ch                     ; 5EA9  테두리 색 12
        jp   vdp_draw_box_outline       ; 5EAB

; ---- txt_companion_menu   5EAEh-5EFAh  (파일 01EAEh, 77바이트)
; 동반 카트리지 메뉴의 글자. companion_menu_draw가 draw_text_list로 그린다.
; 형식: X, Y, 글자들(0 = 빈칸), FEh = 새 X·Y, FFh = 끝.
txt_companion_menu:
        db 58h,0A0h                     ; 5EAE  X, Y (제목)
        db "@@@MENU@@@",0FEh            ; 5EB0
        db 28h,0B0h                     ; 5EBB  X, Y (커서의 첫 위치)
        db ">",0FEh                     ; 5EBD
        db 30h,0B0h                     ; 5EBF  X, Y (첫째 항목)
        db "START",0,0,"GAME",0FEh      ; 5EC1
        db 30h,0B8h                     ; 5ECD  X, Y (둘째 항목)
        db "MODIFY",0,"STAGE",0,0,"NUMBER",0FEh ; 5ECF
        db 30h,0C0h                     ; 5EE4  x, y 좌표
        db "MODIFY",0,"PLAYER",0,"NUMBER",0FFh  ; 5EE6

; ---- menu_prompt_stage_number   5EFBh  (파일 01EFBh)
; 스테이지 번호 입력 화면: 안내 글과 현재 값을 그린다. 호출: 상태 9(4767h).
; 파괴: AF, BC, DE, HL.
menu_prompt_stage_number:
        ld   hl,txt_stage_number        ; 5EFB
        call menu_prompt_draw           ; 5EFE
        ld   hl,g_menu_stage_bcd        ; 5F01  표시할 BCD 값
        ld   de,0b0b8h                  ; 5F04  숫자 자리: X = B0h, Y = B8h

; 두 입력 화면의 공통 끝: BCD 한 바이트를 두 자리로 표시한다.
L_5F07:
        ld   b,001h                     ; 5F07  한 바이트 = 두 자리
        jp   draw_bcd_digits            ; 5F09

; ---- txt_stage_number   5F0Ch-5F1Bh  (파일 01F0Ch, 16바이트)
; 스테이지 번호 입력의 안내 글. menu_prompt_stage_number가 쓴다.
; 형식: X, Y, 글자들(0 = 빈칸), FEh = 새 X·Y, FFh = 끝.
txt_stage_number:
        db 48h,0B8h                     ; 5F0C  X, Y
        db "STAGE",0,"NUMBER/",0FFh     ; 5F0E

; ---- data_unknown_5F1C   5F1Ch-5F1Eh  (파일 01F1Ch, 3바이트)
; 용도 미확인 3바이트. 글자로 읽으면 "01"과 끝 표시 FFh이다. 참조하는 코드를 찾지 못함.
data_unknown_5F1C:
        db 30h,31h,0FFh                 ; 5F1C

; ---- menu_prompt_player_number   5F1Fh  (파일 01F1Fh)
; 남은 수(PLAYER NUMBER) 입력 화면: 안내 글과 현재 값을 그린다. 호출: 상태 9(475Ch).
; 파괴: AF, BC, DE, HL.
menu_prompt_player_number:
        ld   hl,txt_player_number       ; 5F1F
        call menu_prompt_draw           ; 5F22
        ld   hl,g_menu_rest_bcd         ; 5F25  표시할 BCD 값
        ld   de,0b8b8h                  ; 5F28  숫자 자리: X = B8h, Y = B8h
        jr   L_5F07                     ; 5F2B

; ---- menu_prompt_draw   5F2Dh  (파일 01F2Dh)
; 메뉴의 항목 줄을 지우고 안내 글을 그린다. 입력: HL = 글자 목록. 파괴: AF, BC, DE, HL.
menu_prompt_draw:
        push hl                         ; 5F2D  지우는 동안 글자 목록 보관
        call menu_clear_prompt_line     ; 5F2E
        pop  hl                         ; 5F31
        jp   draw_text_list             ; 5F32

; ---- txt_player_number   5F35h-5F45h  (파일 01F35h, 17바이트)
; 남은 수 입력의 안내 글. menu_prompt_player_number가 쓴다.
; 형식: X, Y, 글자들(0 = 빈칸), FEh = 새 X·Y, FFh = 끝.
txt_player_number:
        db 48h,0B8h                     ; 5F35  X, Y
        db "PLAYER",0,"NUMBER/",0FFh            ; 5F37

; ---- menu_clear_prompt_line   5F46h  (파일 01F46h)
; 메뉴 창에서 항목 세 줄이 있던 자리를 색 0으로 지운다(테두리와 제목은 남음).
menu_clear_prompt_line:
        ld   hl,024b0h                  ; 5F46  지울 자리: X = 24h, Y = B0h
        ld   bc,0b818h                  ; 5F49  폭 B8h, 높이 18h
        jp   fill_rect_color0           ; 5F4C

; 숫자 키 입력을 처리한다: 새 숫자를 아랫자리에 밀어 넣고 다시 표시한다.
; 출력: g_menu_digits_bcd, g_menu_digits_bin. 파괴: AF, BC, DE, HL.
; 새로 눌린 비트가 아니라 지금 눌린 키에서 가장 작은 숫자를 고른다.
; 그래서 작은 숫자를 누른 채 큰 숫자를 누르면 작은 숫자가 다시 들어간다. 호출: 상태 9(4774h).
L_5F4F:
        call read_digit_keys_edge       ; 5F4F  Z = 새로 눌린 숫자 키 없음
        ret  z                          ; 5F52  새 입력이 없으면 끝
        ld   hl,(g_digit_keys_held)     ; 5F53  L = 숫자 0~7, H = 숫자 8·9의 눌림 상태
        ld   d,000h                     ; 5F56  숫자 0부터 센다
        ld   b,008h                     ; 5F58  행 0의 8개
        ld   a,l                        ; 5F5A
        call find_first_set_bit         ; 5F5B
        jr   c,L_5F67                   ; 5F5E  찾음: D = 숫자
        ld   a,h                        ; 5F60  행 1 (숫자 8, 9)
        ld   b,002h                     ; 5F61  두 개. D는 8에서 이어진다
        call find_first_set_bit         ; 5F63
        ret  nc                         ; 5F66  눌린 숫자 없음

; 고른 숫자(D)를 입력값에 넣고 화면을 고친다.
L_5F67:
        push de                         ; 5F67  숫자 보관
        ld   hl,(g_menu_input_xy)       ; 5F68  숫자 칸의 좌표
        ld   bc,01008h                  ; 5F6B  두 글자 크기 (16x8)
        xor  a                          ; 5F6E  색 0
        ld   d,a                        ; 5F6F  페이지 0
        call vdp_fill_rect              ; 5F70  이전 숫자를 지운다
        pop  de                         ; 5F73
        ld   hl,g_row7_held             ; 5F74  RETURN 처리(4780h)가 0인지 보는 값
        ld   (hl),0ffh                  ; 5F77  0이 아니면 입력값을 확정한다
        ld   hl,g_menu_digits_bcd       ; 5F79
        ld   a,d                        ; 5F7C  새 숫자
        rld                             ; 5F7D  아랫자리를 윗자리로 밀고 새 숫자를 아랫자리에
        ld   de,(g_menu_input_xy)       ; 5F7F  숫자 칸의 좌표
        ld   b,001h                     ; 5F83  한 바이트 = 두 자리
        call draw_bcd_digits            ; 5F85  고친 숫자를 표시
        jp   L_5FB2                     ; 5F88  이진값도 갱신한다

; ---- find_first_set_bit   5F8Bh  (파일 01F8Bh)
; A에서 가장 낮은 1 비트를 찾는다.
; 입력: A, B = 검사할 비트 수, D = 시작 번호. 출력: carry = 찾음, D = 시작 번호 + 비트 위치.
; 못 찾으면 carry = 0이고 D는 B만큼 커진다. 파괴: AF, B. 호출: L_5F4F.
find_first_set_bit:
        rra                             ; 5F8B  최하위 비트를 carry로
        ret  c                          ; 5F8C  1이면 D가 답
        inc  d                          ; 5F8D  다음 비트 번호
        djnz find_first_set_bit         ; 5F8E
        ret                             ; 5F90

; ---- read_digit_keys_edge   5F91h  (파일 01F91h)
; 숫자 키 0~9에서 새로 눌린 것을 찾는다.
; 출력: D = 새로 눌린 0~7, E = 새로 눌린 8·9(bit0~1), Z = 없음. 파괴: AF, BC, HL.
; g_digit_keys_held의 두 바이트에 지금 상태를 남긴다. 호출: L_5F4F.
read_digit_keys_edge:
        xor  a                          ; 5F91  키보드 행 0 (숫자 0~7)
        call SNSMAT                     ; 5F92
        cpl                             ; 5F95  눌리면 1이 되도록 뒤집는다
        ld   d,a                        ; 5F96
        ld   a,001h                     ; 5F97  키보드 행 1
        call SNSMAT                     ; 5F99
        cpl                             ; 5F9C
        and  003h                       ; 5F9D  bit0 = 8, bit1 = 9만
        ld   e,a                        ; 5F9F
        ld   a,d                        ; 5FA0
        ld   hl,g_digit_keys_held       ; 5FA1
        ld   c,(hl)                     ; 5FA4  직전 상태
        ld   (hl),a                     ; 5FA5  지금 상태로 바꾼다
        xor  c                          ; 5FA6  바뀐 비트
        and  (hl)                       ; 5FA7  그중 지금 눌린 것 = 새로 눌림
        ld   d,a                        ; 5FA8
        ld   a,e                        ; 5FA9
        inc  hl                         ; 5FAA
        ld   c,(hl)                     ; 5FAB  숫자 8·9의 직전 상태
        ld   (hl),a                     ; 5FAC
        xor  c                          ; 5FAD  바뀐 비트
        and  (hl)                       ; 5FAE  새로 눌린 것
        ld   e,a                        ; 5FAF
        or   d                          ; 5FB0  둘 다 0이면 Z
        ret                             ; 5FB1

; 입력한 BCD 두 자리를 이진값으로 바꾼다. 출력: g_menu_digits_bin. 파괴: AF, BC, HL.
L_5FB2:
        ld   hl,g_menu_digits_bcd       ; 5FB2
        ld   a,(hl)                     ; 5FB5
        ld   c,a                        ; 5FB6  아랫자리용으로 보관
        rrca                            ; 5FB7  윗자리를 하위 니블로
        rrca                            ; 5FB8
        rrca                            ; 5FB9
        rrca                            ; 5FBA
        and  00fh                       ; 5FBB  십의 자리
        add  a,a                        ; 5FBD  십의 자리 x 2
        ld   b,a                        ; 5FBE
        add  a,a                        ; 5FBF  십의 자리 x 4
        add  a,a                        ; 5FC0  십의 자리 x 8
        add  a,b                        ; 5FC1  x 8에 x 2를 더해 x 10
        ld   b,a                        ; 5FC2
        ld   a,c                        ; 5FC3
        and  00fh                       ; 5FC4  일의 자리
        add  a,b                        ; 5FC6
        ld   (g_menu_digits_bin),a      ; 5FC7  이진값 0~99
        ret                             ; 5FCA

; ---- read_return_key_edge   5FCBh  (파일 01FCBh)
; RETURN 키가 새로 눌렸는지 검사한다. 출력: NZ = 새로 눌림. 파괴: AF, C, HL.
; 직전 상태를 g_return_key_held(C11Ah)에 둔다. 이 주소는 테이프 불러오기도 쓴다. 호출: 상태 9(476Fh).
read_return_key_edge:
        ld   a,007h                     ; 5FCB  키보드 행 7
        call SNSMAT                     ; 5FCD
        cpl                             ; 5FD0  눌리면 1이 되도록 뒤집는다
        and  080h                       ; 5FD1  bit7 = RETURN 키
        ld   hl,g_return_key_held       ; 5FD3
        ld   c,(hl)                     ; 5FD6  직전 상태
        ld   (hl),a                     ; 5FD7  지금 상태로 바꾼다
        xor  c                          ; 5FD8
        and  (hl)                       ; 5FD9  새로 눌렸으면 NZ
        ret                             ; 5FDA

; 동반 메뉴에서 바꾼 스테이지와 남은 수를 새 게임에 적용한다.
; 입력: A = 바꾼 항목(bit0 = 스테이지, bit1 = 남은 수). 파괴: AF와 호출한 루틴이 쓰는 레지스터.
; 스테이지는 1~6으로 자르고 열 1의 시작 위치로 간다. 호출: apply_companion_menu_choices.
L_5FDB:
        rra                             ; 5FDB  bit0 = 스테이지를 바꿨음
        push af                         ; 5FDC  남은 비트(남은 수) 보관
        jr   nc,L_5FFD                  ; 5FDD  스테이지는 그대로
        ld   a,(g_menu_stage)           ; 5FDF
        or   a                          ; 5FE2
        jr   nz,L_5FE6                  ; 5FE3  0은 1로 올린다
        inc  a                          ; 5FE5

; 스테이지 상한을 적용하고 현재 지역을 정한다.
L_5FE6:
        cp   006h                       ; 5FE6  6 이상인지
        jr   c,L_5FEC                   ; 5FE8
        ld   a,006h                     ; 5FEA  상한 6
L_5FEC:
        ld   (g_stage),a                ; 5FEC
        ld   a,001h                     ; 5FEF  열 1에서 시작 (열은 0~2)
        ld   (g_column),a               ; 5FF1
        call area_from_stage_column     ; 5FF4  A = 스테이지와 열에 맞는 지역
        ld   (g_area),a                 ; 5FF7  새 게임이 시작될 지역
        call init_restart_point         ; 5FFA  지역 정보와 재시작 위치(80h, 80h, 스크롤 1Fh)

; 남은 수를 바꿨으면 뱅크 1의 6000h로 이어져 g_menu_rest_bcd를 g_rest_bcd에 넣는다.
L_5FFD:
        pop  af                         ; 5FFD
        rra                             ; 5FFE  원래 bit1 = 남은 수를 바꿨음
        ret  nc                         ; 5FFF  바꿨으면 돌아가지 않고 뱅크 1의 6000h로 그대로 이어진다

; ---- 뱅크 0 끝
