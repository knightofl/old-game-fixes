; =============================================================================================
; 불새 봉황편 (火の鳥 鳳凰編, Konami RC747, MSX2) - 뱅크 1
; ROM 파일 02000h-03FFFh, 실행 창 6000h-7FFFh
; 기본 배치(뱅크 1, 2, 3)의 첫 창. 데모, 구역 이동, 적·장치 생성과 표시, 충돌 판정, 아이템.
; 마지막 바이트 7FFFh의 DJNZ는 피연산자가 뱅크 2의 첫 바이트(8000h)에 있다.
;
; 줄 끝 주석: CPU 주소, 설명. RAM 이름은 ram.inc, BIOS·매퍼 이름은 msx.inc에 있다.
; "(추정)"은 코드만으로 확정하지 못한 해석, "(용도 미확인)"은 쓰임을 찾지 못한 것이다.
; =============================================================================================

        include "msx.inc"
        include "ram.inc"

; ---- 뱅크 0의 루틴
add_hl_a:                            equ 40A4h     ; bank 0
add_de_a:                            equ 40A9h     ; bank 0
jump_inline_table:                   equ 40AEh     ; bank 0
sound_request_filtered:              equ 41ACh     ; bank 0
sound_request:                       equ 41C1h     ; bank 0
set_state:                           equ 432Eh     ; bank 0
init_new_game_vars:                  equ 47B6h     ; bank 0
add_score:                           equ 4815h     ; bank 0
draw_bcd_digits:                     equ 4850h     ; bank 0
read_word_table_de:                  equ 486Ch     ; bank 0
read_word_table_hl:                  equ 4875h     ; bank 0
bin16_to_bcd:                        equ 4893h     ; bank 0
screen_to_ring_addr:                 equ 48BFh     ; bank 0
terrain_shot_block_at:               equ 4906h     ; bank 0
cyclic_table_next:                   equ 49CBh     ; bank 0
screen_enable:                       equ 4C96h     ; bank 0
screen_disable:                      equ 4CA3h     ; bank 0
hide_all_sprites:                    equ 4CCAh     ; bank 0
sprites_disable:                     equ 4CEDh     ; bank 0
palette_load_default_list:           equ 4D2Dh     ; bank 0
palette_load_list:                   equ 4D3Fh     ; bank 0
vdp_fill_rect:                       equ 4E0Bh     ; bank 0
vdp_copy_rect:                       equ 4E47h     ; bank 0
glyph_run:                           equ 4ED7h     ; bank 0
draw_char:                           equ 4FA3h     ; bank 0
draw_text_run_scrolled:              equ 4FC8h     ; bank 0
copy_tile_to_page1:                  equ 5049h     ; bank 0
advance_tile_cursor:                 equ 5095h     ; bank 0
vdp_copy_logical_wrap_dy:            equ 51F2h     ; bank 0
vdp_copy_rect_wrap_dy:               equ 5226h     ; bank 0
vdp_copy_rect_wrap_sy:               equ 5252h     ; bank 0
vdp_fill_rect_wrap_dy:               equ 527Eh     ; bank 0
input_update_from_a:                 equ 533Bh     ; bank 0
map_banks_1_2_C10C:                  equ 53E9h     ; bank 0
set_bank_A000:                       equ 5434h     ; bank 0
set_bank_8000:                       equ 543Dh     ; bank 0
load_group_tile_sets:                equ 5473h     ; bank 0
play_update:                         equ 5C38h     ; bank 0
area_load_keep_tiles:                equ 5D05h     ; bank 0
area_load_tiles_and_bgm:             equ 5D0Eh     ; bank 0
play_area_setup:                     equ 5D20h     ; bank 0
mem_clear_bc_plus_1:                 equ 5DE9h     ; bank 0

; ---- 다른 뱅크의 루틴 (줄 끝이 뱅크 번호)
enemy_shot_hit_player_check:         equ 8002h     ; bank 2
objB_upd_01:                         equ 801Bh     ; bank 2
objB_upd_03:                         equ 8025h     ; bank 2
objB_upd_02:                         equ 8037h     ; bank 2
objB_upd_04:                         equ 80A7h     ; bank 2
objB_upd_05:                         equ 80F3h     ; bank 2
tile16_index_to_sheet_xy:            equ 819Bh     ; bank 2
objB_init_05:                        equ 81AAh     ; bank 2
objB_init_04:                        equ 81E8h     ; bank 2
objB_init_01:                        equ 8231h     ; bank 2
objB_init_02:                        equ 8247h     ; bank 2
mod_192:                             equ 8884h     ; bank 2
objB_upd_15:                         equ 9577h     ; bank 2
objB_init_15:                        equ 95CAh     ; bank 2
objB_upd_12:                         equ 95FDh     ; bank 2
objB_init_12:                        equ 9731h     ; bank 2
objB_upd_08:                         equ 97AAh     ; bank 2
rnd:                                 equ 987Fh     ; bank 2
player_manhattan_distance:           equ 9893h     ; bank 2
objB_init_08:                        equ 98D4h     ; bank 2
objB_upd_10:                         equ 9925h     ; bank 2
objB_upd_11:                         equ 9934h     ; bank 2
objB_init_16:                        equ 9957h     ; bank 2
objB_init_10:                        equ 9967h     ; bank 2
objB_init_11:                        equ 9977h     ; bank 2
objA_init_01:                        equ 999Bh     ; bank 2
objA_upd_01:                         equ 99F2h     ; bank 2
formation01_init_8_slots:            equ 9AB7h     ; bank 2
objA_init_02:                        equ 9AF6h     ; bank 2
objA_upd_02:                         equ 9B17h     ; bank 2
formation02_init:                    equ 9B73h     ; bank 2
objA_init_03:                        equ 9B9Ch     ; bank 2
objA_upd_03:                         equ 9BD2h     ; bank 2
formation03_init_at_player_x:        equ 9C20h     ; bank 2
objA_init_04:                        equ 9C33h     ; bank 2
objA_upd_04:                         equ 9C55h     ; bank 2
objA_init_05:                        equ 9D0Ah     ; bank 2
objA_upd_05:                         equ 9D25h     ; bank 2
formation04_init:                    equ 9D44h     ; bank 2
objA_init_06:                        equ 9D50h     ; bank 2
objA_upd_06:                         equ 9D6Eh     ; bank 2
formation05_init:                    equ 9DE9h     ; bank 2
objA_init_07:                        equ 9E07h     ; bank 2
objA_upd_07:                         equ 9E3Bh     ; bank 2
objA_init_09:                        equ 9EFBh     ; bank 2
objA_upd_09:                         equ 9F1Fh     ; bank 2
snake_redirect_hit_keep_ix:          equ 9F9Fh     ; bank 2
formation06_init:                    equ 9FEBh     ; bank 2
objA_init_0A:                        equ 9FF7h     ; bank 2
objA_upd_0A:                         equ 0A05Eh    ; bank 3
objA_init_0B:                        equ 0A095h    ; bank 3
objA_upd_0B:                         equ 0A0D2h    ; bank 3
formation07_init_objA0C:             equ 0A10Ch    ; bank 3
objA_init_0C:                        equ 0A118h    ; bank 3
objA_upd_0C:                         equ 0A13Ah    ; bank 3
formation08_init_objA0D:             equ 0A312h    ; bank 3
objA_init_0D:                        equ 0A31Eh    ; bank 3
objA_upd_0D:                         equ 0A342h    ; bank 3
objA_init_0E:                        equ 0A382h    ; bank 3
objA_upd_0E:                         equ 0A3AEh    ; bank 3
formation09_init_objA0F:             equ 0A44Bh    ; bank 3
objA_init_0F:                        equ 0A457h    ; bank 3
objA_upd_0F:                         equ 0A485h    ; bank 3
formation10_init_objA10_x4:          equ 0A5E1h    ; bank 3
objA_init_08:                        equ 0A5F9h    ; bank 3
objA_upd_08:                         equ 0A5FAh    ; bank 3
objA_init_10:                        equ 0A5FBh    ; bank 3
objA_upd_10:                         equ 0A62Bh    ; bank 3
formation11_init_objA11:             equ 0A6ACh    ; bank 3
objA_init_11:                        equ 0A6B8h    ; bank 3
objA_upd_11:                         equ 0A6DFh    ; bank 3
objA_init_12:                        equ 0A802h    ; bank 3
objA_upd_12:                         equ 0A813h    ; bank 3
objA_init_14:                        equ 0A81Ch    ; bank 3
objA_upd_14:                         equ 0A842h    ; bank 3
objA_init_13:                        equ 0A8D0h    ; bank 3
objA_upd_13:                         equ 0A908h    ; bank 3
formation12_init_objA15:             equ 0A919h    ; bank 3
objA_init_15:                        equ 0A925h    ; bank 3
objA_upd_15:                         equ 0A944h    ; bank 3
spawn_3_objA16_near_player:          equ 0A9A1h    ; bank 3
objA_init_16:                        equ 0A9CBh    ; bank 3
objA_upd_16:                         equ 0A9DEh    ; bank 3
formation13_init_objA17:             equ 0A9E4h    ; bank 3
objA_init_17:                        equ 0A9ECh    ; bank 3
objA_upd_17:                         equ 0A9FEh    ; bank 3
formation14_init_objA18:             equ 0AA59h    ; bank 3
formation15_init_objA19:             equ 0AA61h    ; bank 3
formation16_init_objA1A:             equ 0AA7Ch    ; bank 3
objA_init_18:                        equ 0AA84h    ; bank 3
objA_init_19:                        equ 0AAAAh    ; bank 3
objA_init_1A:                        equ 0AAE6h    ; bank 3
objA_upd_18:                         equ 0AB03h    ; bank 3
objA_upd_1A:                         equ 0AB58h    ; bank 3
objA_init_2F:                        equ 0AC4Eh    ; bank 3
objA_upd_2F:                         equ 0AC6Fh    ; bank 3
objA_init_2D:                        equ 0AC8Fh    ; bank 3
objA_upd_2D:                         equ 0ACD5h    ; bank 3
objA_init_2A:                        equ 0AD77h    ; bank 3
objA_upd_2A:                         equ 0AD8Eh    ; bank 3
objA_init_2B:                        equ 0ADAEh    ; bank 3
objA_upd_2B:                         equ 0ADC1h    ; bank 3
objA_init_30:                        equ 0ADC4h    ; bank 3
objA_upd_30:                         equ 0ADE2h    ; bank 3
objA_init_34:                        equ 0AF1Dh    ; bank 3
objA_init_35:                        equ 0AF22h    ; bank 3
objA_init_36:                        equ 0AF27h    ; bank 3
objA_init_37:                        equ 0AF2Ch    ; bank 3
objA_init_38:                        equ 0AF31h    ; bank 3
objA_init_39:                        equ 0AF36h    ; bank 3
objA_init_21:                        equ 0AFA8h    ; bank 3
objA_upd_21:                         equ 0AFCFh    ; bank 3
objA_init_1B:                        equ 0B0CBh    ; bank 3
objA_upd_1B:                         equ 0B0F7h    ; bank 3
objA_upd_31:                         equ 0B125h    ; bank 6
objA_upd_32:                         equ 0B174h    ; bank 6
objA_init_32:                        equ 0B1B6h    ; bank 6
objA_init_31:                        equ 0B1BDh    ; bank 6
objB_upd_09:                         equ 0B270h    ; bank 6
objA_init_24:                        equ 0B272h    ; bank 3
objA_upd_24:                         equ 0B2AAh    ; bank 3
objA_init_1C:                        equ 0B2F8h    ; bank 3
objB_init_09:                        equ 0B315h    ; bank 6
objA_upd_1C:                         equ 0B325h    ; bank 3
objA_init_33:                        equ 0B38Ah    ; bank 6
objA_upd_33:                         equ 0B39Fh    ; bank 6
objA_init_29:                        equ 0B3DAh    ; bank 3
objA_upd_29:                         equ 0B416h    ; bank 3
objA_init_1D:                        equ 0B490h    ; bank 3
objA_upd_1D:                         equ 0B4C3h    ; bank 3
objA_init_22:                        equ 0B5ACh    ; bank 3
objA_init_23:                        equ 0B5C6h    ; bank 3
objA_upd_22:                         equ 0B5FAh    ; bank 3
objA_upd_23:                         equ 0B5FDh    ; bank 3
objA_init_1E:                        equ 0B6E7h    ; bank 3
objA_upd_1E:                         equ 0B710h    ; bank 3
objA_init_25:                        equ 0B85Dh    ; bank 3
objA_upd_25:                         equ 0B8A5h    ; bank 3
objA_init_1F:                        equ 0B8E7h    ; bank 3
objA_upd_1F:                         equ 0B907h    ; bank 3
objA_init_26:                        equ 0BACAh    ; bank 3
objA_upd_26:                         equ 0BAF4h    ; bank 3
objA_init_20:                        equ 0BB87h    ; bank 3
objA_upd_20:                         equ 0BBB4h    ; bank 3
objA_init_27:                        equ 0BC8Ch    ; bank 3
objA_upd_27:                         equ 0BCA6h    ; bank 3
objA_init_28:                        equ 0BCAFh    ; bank 3
objA_upd_28:                         equ 0BCEEh    ; bank 3
objB_upd_06:                         equ 0BD08h    ; bank 3
objB_init_06:                        equ 0BDB5h    ; bank 3

; ---- 다른 뱅크의 데이터 (줄 끝이 뱅크 번호)
tbl_demo_caption_ptr:                equ 8D4Bh     ; bank 14
tbl_demo_caption_pos_ptr:            equ 8DB2h     ; bank 14
demo_input_stream_1:                 equ 8DCDh     ; bank 14
demo_input_stream_2:                 equ 8F1Ah     ; bank 14
demo_input_stream_0:                 equ 90E7h     ; bank 14
b02_data_9407:                       equ 9407h     ; bank 2
tbl_spawn_object_b:                  equ 0A130h    ; bank 9
tbl_formation_object_a:              equ 0A162h    ; bank 9
tbl_autospawn_mask:                  equ 0A186h    ; bank 9
tbl_gate_dest:                       equ 0A269h    ; bank 9
gfx_boot_logo_1:                     equ 0AB3Ch    ; bank 9
gfx_boot_logo_2:                     equ 0ABA4h    ; bank 9
gfx_boot_logo_3:                     equ 0AC0Ch    ; bank 9

        org  6000h

; ---- menu_apply_rest_count   6000h  (파일 02000h)
; 동반 카트리지 메뉴에서 입력한 남은 수를 게임의 잔기에 넣는다.
; 출력: g_rest_bcd. 파괴: A
; CALL로 부르는 곳은 없다. 뱅크 0 끝의 5FFFh(ret nc)에서 carry가 1이면 뱅크 경계를 넘어 그대로 이어진다.
menu_apply_rest_count:
        ld   a,(g_menu_rest_bcd)        ; 6000  메뉴에서 입력한 값(BCD). 뱅크 0의 5FFFh에서 이어서 실행됨
        ld   (g_rest_bcd),a             ; 6003  잔기(BCD)로 사용
        ret                             ; 6006

; ---- menu_cursor_move   6007h  (파일 02007h)
; 동반 카트리지 메뉴의 커서를 위나 아래로 한 칸 옮긴다. 칸은 0~2이고 양 끝에서 반대쪽으로 돈다.
; 입력: A = 새로 눌린 방향 비트(bit0 상, bit1 하 중 하나 이상). 파괴: A, B, DE, HL, F
; 호출: 뱅크 0 state09_c110_menu(jp). 옛 자리를 지우고 새 자리에 커서를 그린다.
menu_cursor_move:
        rra                             ; 6007  bit0(상)을 carry로
        ld   a,001h                     ; 6008  아래: +1
        jr   nc,L_600E                  ; 600A  상이 아니면 +1 그대로
        ld   a,0ffh                     ; 600C  위: -1
L_600E:
        ld   b,a                        ; 600E  B = 이동 방향(+1 또는 -1)
        ld   hl,g_menu_cursor           ; 600F
        add  a,(hl)                     ; 6012  새 칸 = 현재 칸 + 방향
        and  003h                       ; 6013  0-1은 3, 2+1도 3이 된다
        cp   003h                       ; 6015  3은 없는 칸
        jr   nz,L_6020                  ; 6017  0~2면 그대로 사용
        ld   a,b                        ; 6019  어느 쪽으로 넘었는지 방향을 다시 본다
        add  a,a                        ; 601A  FFh면 carry = 1, 01h면 0
        ld   a,002h                     ; 601B  위로 넘었으면 마지막 칸 2 (플래그는 유지)
        jr   c,L_6020                   ; 601D  위로 이동한 경우
        xor  a                          ; 601F  아래로 넘었으면 첫 칸 0
L_6020:
        push af                         ; 6020
        push hl                         ; 6021
        ld   a,(hl)                     ; 6022  옮기기 전의 칸
        call menu_cursor_erase          ; 6023  옛 자리의 커서를 지운다
        pop  hl                         ; 6026
        pop  af                         ; 6027
        ld   (hl),a                     ; 6028  새 칸 저장
        jp   L_6030                     ; 6029  새 자리에 커서 글자를 그린다

; ---- menu_cursor_erase   602Ch  (파일 0202Ch)
; 메뉴 커서 자리에 빈 칸을 그려 커서를 지운다. L_6030으로 들어오면 대신 커서 글자를 그린다.
; 입력: A = 커서 칸(0~2). 화면 X는 28h, Y는 tbl_menu_cursor_y[A]
; 파괴: A, B, DE, HL, F
menu_cursor_erase:
        ld   b,000h                     ; 602C  글자 0 = 빈 칸
        jr   L_6032                     ; 602E  그리기 공통부로
L_6030:
        ld   b,03eh                     ; 6030  글자 3Eh = 커서 표시
L_6032:
        ld   hl,tbl_menu_cursor_y       ; 6032
        call add_hl_a                   ; 6035  HL = 표 + 칸 번호
        ld   e,(hl)                     ; 6038  E = 화면 Y
        ld   d,028h                     ; 6039  D = 화면 X
        ld   a,b                        ; 603B  그릴 글자 번호
        jp   draw_char                  ; 603C  8x8 글자 하나를 복사하고 끝낸다

; ---- tbl_menu_cursor_y   603Fh-6041h  (파일 0203Fh, 3바이트)
; 메뉴 커서의 화면 Y 좌표 3개. 색인 = g_menu_cursor(0~2). menu_cursor_erase와 L_6030이 읽는다.
tbl_menu_cursor_y:
        db 0B0h,0B8h,0C0h               ; 603F  시작, 스테이지 입력, 남은 수 입력 줄의 Y

; ---- restart_record_load_c498   6042h  (파일 02042h)
; 끌려가기 전에 저장한 귀환 기록 7바이트를 재시작 기록에 덮어쓴다. 호출하는 코드를 찾지 못함.
; g_return_rec(C498h~C49Eh) → g_restart_flag(C485h~C48Bh): 플래그, 지역, 위치 2, Y, X, 점프 높이
; 플래그 bit7이 1인 기록이면 다음 틱에 지역이 바뀐다. 파괴: BC, DE, HL, F
restart_record_load_c498:
        ld   hl,g_return_rec            ; 6042  원본: 귀환 기록
        ld   de,g_restart_flag          ; 6045  대상: 재시작 기록
        ld   bc,00007h                  ; 6048  두 기록의 필드 순서가 같아 통째로 복사
        ldir                            ; 604B
        ret                             ; 604D

; ---- rank_from_item_flags_on_new_row   604Eh  (파일 0204Eh)
; 새 타일 행으로 넘어간 틱에만 아래 rank_from_hearts_unused를 실행한다. 호출하는 코드를 찾지 못함.
rank_from_item_flags_on_new_row:
        ld   a,(g_new_row_flag)         ; 604E  이번 틱에 새 행으로 넘어갔는가
        or   a                          ; 6051
        ret  z                          ; 6052  아니면 끝. 맞으면 아래 루틴으로 이어진다

; ---- rank_from_hearts_unused   6053h  (파일 02053h)
; 마음의 구슬과 구입용 자원의 수로 난이도 랭크를 계산하는 옛 방식(추정). 위 604Eh에서만 이어진다.
; g_rank = 가진 구슬 칸 수(0~5) + min(자원, 1Fh)/8(0~3)
; 실제로 쓰는 랭크 계산은 무기와 g_stage_change_count를 더하는 rank_update(뱅크 1)이다. 파괴: A, BC, DE, HL, F
rank_from_hearts_unused:
        ld   hl,g_item_hearts           ; 6053  아이템 24h~28h의 보유 칸
        ld   de,00004h                  ; 6056  보유 칸은 4바이트 간격
        ld   bc,00500h                  ; 6059  B = 구슬 5개, C = 가진 개수
L_605C:
        ld   a,(hl)                     ; 605C
        or   a                          ; 605D  보유 여부. 다음 add hl은 zero 플래그를 바꾸지 않는다
        add  hl,de                      ; 605E  다음 구슬 칸
        jr   z,L_6062                   ; 605F  없으면 세지 않는다
        inc  c                          ; 6061  가진 구슬 수 + 1
L_6062:
        djnz L_605C                     ; 6062
        ld   a,(g_powerup_currency)     ; 6064  구입용 자원의 수
        cp   01fh                       ; 6067  1Fh를 상한으로
        jr   c,L_606D                   ; 6069
        ld   a,01fh                     ; 606B  넘으면 1Fh
L_606D:
        rrca                            ; 606D  여기부터 세 번 돌려 8로 나눈다
        rrca                            ; 606E
        rrca                            ; 606F
        and  003h                       ; 6070  bit3~4만 남긴다: 0~3
        add  a,c                        ; 6072  구슬 수를 더한다
        ld   (g_rank),a                 ; 6073  난이도 랭크 저장
        ret                             ; 6076

; ---- gate_warp   6077h  (파일 02077h)
; 문이나 출구 객체에 닿았을 때 그 객체가 가리키는 지역으로 이동을 예약한다.
; 입력: IX = 객체 B(종류 4 보스 구역 입구, 종류 5 보스 구역 출구). 바로 아래 gate_warp_by_index로 이어진다.
; 호출: 뱅크 2 objB_boss_door_st3_enter, L_8115
gate_warp:
        ld   a,(ix+014h)                ; 6077  +14h = 관문 번호(배치 항목의 인자에서 옴)

; ---- gate_warp_by_index   607Ah  (파일 0207Ah)
; 관문 번호로 도착지 기록을 찾아 재시작 기록에 복사하고 지역 변경을 요청한다.
; 입력: A = 관문 번호. 표 tbl_gate_dest(뱅크 9 A269h)는 한 항목이 6바이트: 지역, 위치 2, Y, X, 점프 높이
; 출력: g_restart_area~g_restart_height, g_restart_flag bit7 = 1. 파괴: A, BC, DE, HL, F
; 실제 지역 변경은 다음 틱에 상태 처리기가 bit7을 보고 area_change를 불러 한다.
; 배치 자료가 쓰는 관문은 0~13이다. 호출: gate_warp(이어짐), 뱅크 2 L_894C(관문 0)
gate_warp_by_index:
        push af                         ; 607A  관문 번호 보관
        ld   a,009h                     ; 607B  도착지 표가 있는 뱅크 9
        call set_bank_A000              ; 607D  A000h 창에 매핑
        pop  af                         ; 6080
        ld   de,tbl_gate_dest           ; 6081  도착지 표(뱅크 9, 한 항목 6바이트)
        ld   l,a                        ; 6084  HL = 관문 번호
        ld   h,000h                     ; 6085
        add  hl,hl                      ; 6087  번호 x 2
        ld   b,h                        ; 6088  BC = 번호 x 2
        ld   c,l                        ; 6089
        add  hl,hl                      ; 608A  번호 x 4
        add  hl,bc                      ; 608B  번호 x 6
        add  hl,de                      ; 608C  HL = 표의 해당 항목
        ld   de,g_restart_flag          ; 608D  재시작 기록의 첫 바이트(플래그)
        ex   de,hl                      ; 6090
        set  7,(hl)                     ; 6091  bit7 = 지역 변경 요청
        ex   de,hl                      ; 6093
        inc  de                         ; 6094  DE = g_restart_area(지역 번호 칸)
        ldi                             ; 6095  지역 번호
        ldi                             ; 6097  스크롤 위치 하위
        ldi                             ; 6099  스크롤 위치 상위
        ldi                             ; 609B  플레이어 Y
        ldi                             ; 609D  플레이어 X
        ldi                             ; 609F  점프 높이
        ld   a,003h                     ; 60A1  기본 뱅크 3
        jp   set_bank_A000              ; 60A3  A000h 창을 되돌리고 끝낸다

; ---- obj_y_in_range_d_to_e   60A6h  (파일 020A6h)
; 객체의 Y가 D 이상 E 미만인지 검사한다. 호출하는 코드를 찾지 못함.
; 입력: IX = 객체, D = 하한, E = 상한. 출력: carry = 1이면 범위 안. 파괴: A, F
obj_y_in_range_d_to_e:
        ld   a,(ix+003h)                ; 60A6  +03h = 객체 Y
        cp   d                          ; 60A9  Y < D면 carry = 1
        ccf                             ; 60AA  뒤집어서 Y >= D일 때 1
        ret  nc                         ; 60AB  하한보다 위쪽이면 carry = 0으로 끝
        cp   e                          ; 60AC  Y < E면 carry = 1
        ret                             ; 60AD

; ---- play_area_bgm   60AEh  (파일 020AEh)
; 현재 지역 그룹의 배경 음악을 요청한다. 데모 중에는 항상 37h를 요청한다.
; 입력: g_flags bit0, g_area_group. 파괴: A, DE, HL, F
; 호출: 뱅크 0 area_load_tiles_and_bgm, play_area_setup
play_area_bgm:
        ld   a,(g_flags)                ; 60AE  데모면 37h, 아니면 그룹별 표에서 고른다
        bit  0,a                        ; 60B1  bit0 = 데모 재생 중
        ld   a,037h                     ; 60B3  데모용 곡 번호 (플래그는 유지)
        jp   nz,sound_request_filtered  ; 60B5  데모면 37h로 요청
        ld   a,(g_area_group)           ; 60B8  지역 그룹(0~7)
        ld   hl,tbl_bgm_by_group        ; 60BB
        ld   e,a                        ; 60BE  색인 = 그룹
        ld   d,000h                     ; 60BF
        add  hl,de                      ; 60C1
        ld   a,(hl)                     ; 60C2  그룹의 곡 번호
        jp   sound_request_filtered     ; 60C3  걸러내기를 거쳐 요청

; ---- tbl_bgm_by_group   60C6h-60CEh  (파일 020C6h, 9바이트)
; 지역 그룹별 배경 음악 번호 9개. 색인 = g_area_group. play_area_bgm이 읽는다.
; 그룹 0~5는 스테이지 1~6, 6은 보스 구역, 7은 마지막 보스 구역이다. 지역 표에는 그룹 8이 없다.
tbl_bgm_by_group:
        db 37h,37h,37h,37h,37h,3Ah,3Dh,40h,3Ah  ; 60C6  스테이지 1~5 = 37h, 6 = 3Ah, 보스 = 3Dh, 마지막 보스 = 40h, 끝의 3Ah는 미사용

; ---- noop_hook_play_update   60CFh  (파일 020CFh)
; 아무 일도 하지 않는 빈 루틴이다. 뱅크 0 play_update의 두 갈래(5C72h, 5CB4h)가 부른다.
noop_hook_play_update:
        ret                             ; 60CF

; ---- debug_draw_scroll_pos   60D0h  (파일 020D0h)
; 디버그 표시: 스크롤 위치와 편대 목록 색인을 네 자리 십진수로 화면에 찍는다.
; g_cheat_C4D1이 0이면 아무것도 하지 않는다. 파괴: A, BC, DE, HL, F
; 호출: spawn_check_new_row(새 행으로 넘어간 틱)
debug_draw_scroll_pos:
        ld   a,(g_cheat_C4D1)           ; 60D0  디버그 치트가 켜져 있는가
        or   a                          ; 60D3
        ret  z                          ; 60D4  꺼져 있으면 끝
        ld   hl,(g_scroll_pos)          ; 60D5  스크롤 위치
        call bin16_to_bcd               ; 60D8  DE = BCD 네 자리
        ld   hl,g_scratch               ; 60DB  출력용 임시 버퍼
        ld   (hl),e                     ; 60DE  하위 두 자리
        inc  hl                         ; 60DF
        ld   (hl),d                     ; 60E0  상위 두 자리. HL은 상위 바이트에 남는다
        ld   b,002h                     ; 60E1  2바이트 = 네 자리
        ld   de,030b0h                  ; 60E3  화면 X = 30h, Y = B0h
        call draw_bcd_digits            ; 60E6  HL에서 아래 주소로 내려가며 출력
        ld   hl,(g_formation_index)     ; 60E9  편대 목록의 색인
        ld   h,000h                     ; 60EC  하위 바이트만 사용
        call bin16_to_bcd               ; 60EE  DE = BCD 네 자리
        ld   hl,g_scratch               ; 60F1
        ld   (hl),e                     ; 60F4  하위 두 자리
        inc  hl                         ; 60F5
        ld   (hl),d                     ; 60F6  상위 두 자리
        ld   b,002h                     ; 60F7  네 자리
        ld   de,0a0b0h                  ; 60F9  화면 X = A0h, Y = B0h
        jp   draw_bcd_digits            ; 60FC

; ---- player_restore_prev_pos_words   60FFh  (파일 020FFh)
; 플레이어를 직전 틱의 좌표로 되돌린다(8.8 고정소수점 두 값). 호출하는 코드를 찾지 못함.
; 출력: g_player_x16, g_player_y16. 파괴: HL
player_restore_prev_pos_words:
        ld   hl,(g_player_prev_x16)     ; 60FF  직전 X
        ld   (g_player_x16),hl          ; 6102  X를 되돌린다
        ld   hl,(g_player_prev_y16)     ; 6105  직전 Y
        ld   (g_player_y16),hl          ; 6108  Y를 되돌린다
        ret                             ; 610B

; ---- player_in_rect_of_obj   610Ch  (파일 0210Ch)
; 플레이어가 객체에 딸린 사각형 안에 있는지 검사한다.
; 입력: IX = 객체, D/E = 사각형 왼쪽 위의 X/Y 오프셋(부호 있음). +16h = 폭, +15h = 높이
; 출력: carry = 1이면 안. 파괴: A, F
; 호출: 뱅크 2 objB_boss_door_st3_enter(보스 구역 입구), objB_upd_05(출구)
player_in_rect_of_obj:
        ld   a,(g_player_draw_x)        ; 610C  플레이어의 화면 X
        sub  (ix+005h)                  ; 610F  +05h = 객체 X
        sub  d                          ; 6112  사각형 왼쪽 끝에서의 거리
        cp   (ix+016h)                  ; 6113  +16h = 폭. 왼쪽 밖이면 큰 수가 되어 걸러진다
        ret  nc                         ; 6116  좌우로 벗어나면 carry = 0
        ld   a,(g_player_draw_y)        ; 6117  플레이어의 화면 Y(점프 높이 반영)
        sub  (ix+003h)                  ; 611A  +03h = 객체 Y
        sub  e                          ; 611D  사각형 위쪽 끝에서의 거리
        cp   (ix+015h)                  ; 611E  +15h = 높이. 안쪽이면 carry = 1
        ret                             ; 6121

; ---- obj_cyclic_timer_tick   6122h  (파일 02122h)
; 객체 타이머가 끝날 때마다 순환 표에서 다음 지속 시간을 읽는다. 호출하는 코드를 찾지 못함.
; 입력: IX = 객체, HL = 표(첫 바이트 = 길이), C = 색인 증가량
; 출력: zero = 1이면 다음 항목으로 넘어감(A = 0). 파괴: A, DE, HL, F
obj_cyclic_timer_tick:
        dec  (ix+006h)                  ; 6122  +06h = 남은 틱
        ret  nz                         ; 6125  아직 남았으면 zero = 0으로 끝
        ld   e,(ix+007h)                ; 6126  +07h = 표 색인
        call cyclic_table_next          ; 6129  색인을 C만큼 올리고(끝이면 0) 값을 읽는다
        ld   (ix+007h),e                ; 612C  새 색인 저장
        ld   (ix+006h),a                ; 612F  읽은 값이 다음 지속 틱
        xor  a                          ; 6132  zero = 1로 "넘어감"을 알린다
        ret                             ; 6133

; ---- obj_b_init_slot   6134h  (파일 02134h)
; 객체 B 한 칸(80h바이트)을 초기화한다. 종류를 쓰고 나머지는 0, Y는 F8h(화면 바로 위)로 둔다.
; 입력: IX = 칸 주소, g_spawn_kind. 파괴: A, B, HL, F
; 칸이 80h바이트 경계에 있어 L만 올린다. 호출: 뱅크 2·3·6의 objB_init_xx, 뱅크 1 L_73BD
obj_b_init_slot:
        push ix                         ; 6134  HL = 칸의 첫 바이트
        pop  hl                         ; 6136
        ld   a,(g_spawn_kind)           ; 6137  만들 종류
        ld   (hl),a                     ; 613A  +00h = 종류
        xor  a                          ; 613B
        inc  l                          ; 613C
        ld   (hl),a                     ; 613D  +01h 상태 = 0
        inc  l                          ; 613E
        ld   (hl),a                     ; 613F  +02h도 0
        inc  l                          ; 6140
        ld   (hl),0f8h                  ; 6141  +03h Y = F8h: 화면 위 8픽셀에서 시작
        ld   b,01fh                     ; 6143  31회 x 4바이트 = +04h~+7Fh
L_6145:
        inc  l                          ; 6145
        ld   (hl),a                     ; 6146  A = 0으로 지운다
        inc  l                          ; 6147
        ld   (hl),a                     ; 6148
        inc  l                          ; 6149
        ld   (hl),a                     ; 614A
        inc  l                          ; 614B
        ld   (hl),a                     ; 614C
        djnz L_6145                     ; 614D  칸 끝까지 반복
        ret                             ; 614F

; ---- fill_zero_stride   6150h  (파일 02150h)
; 일정한 간격으로 떨어진 바이트 B개를 0으로 지운다. 객체 배열의 첫 바이트(사용 표시)를 지우는 데 쓴다.
; 입력: HL = 시작, DE = 간격, B = 개수. 파괴: A, B, HL, F
; 호출: spawn_state_clear, 뱅크 2 player_init_from_restart_point
fill_zero_stride:
        xor  a                          ; 6150
L_6151:
        ld   (hl),a                     ; 6151  현재 칸을 비운다
        add  hl,de                      ; 6152  다음 칸
        djnz L_6151                     ; 6153
        ret                             ; 6155

; ---- obj_timer06_dec   6156h  (파일 02156h)
; 객체의 +06h 타이머를 0이 될 때까지 1씩 줄인다. 호출하는 코드를 찾지 못함.
; 입력: IX = 객체. 출력: zero = 1이면 0에 이름. 파괴: A, F
obj_timer06_dec:
        ld   a,(ix+006h)                ; 6156  +06h = 타이머
        or   a                          ; 6159
        ret  z                          ; 615A  이미 0이면 그대로 둔다
        dec  a                          ; 615B
        ld   (ix+006h),a                ; 615C  줄인 값 저장
        ret                             ; 615F

; ---- obj_b_load_part   6160h  (파일 02160h)
; 객체 B의 첫 그림 조각(파트 0, +20h~+27h)을 원본 기록에서 채운다.
; 파트 8바이트: 종류(bit7 = 그리기 요청), dY, dX, 높이, 폭, 원본 그림 Y, 원본 그림 X, 보조값
; 입력: IX = 객체, DE = 원본 7바이트. 출력: HL = 객체+28h(다음 파트), DE = 원본+8. 파괴: A, BC, F
; 호출: 뱅크 2·3·6의 objB_init_xx. 이어서 obj_b_load_next_part와 obj_b_list_terminate를 쓴다.
obj_b_load_part:
        push ix                         ; 6160
        pop  hl                         ; 6162
        set  5,l                        ; 6163  L의 bit5를 켜서 +20h로
        ex   de,hl                      ; 6165  HL = 원본, DE = 파트 0
        ldi                             ; 6166  +20h 종류(bit7 = 그리기 요청)
        ldi                             ; 6168  +21h 객체 기준 Y 오프셋
        ldi                             ; 616A  +22h 객체 기준 X 오프셋
        ldi                             ; 616C  +23h 높이
        ldi                             ; 616E  +24h 폭
        ldi                             ; 6170  +25h 원본 그림의 Y
        ldi                             ; 6172  +26h 원본 그림의 X
        xor  a                          ; 6174
        ld   (de),a                     ; 6175  +27h 보조값 = 0
        inc  hl                         ; 6176  원본도 8바이트로 맞춰 건너뛴다
        inc  e                          ; 6177
        ex   de,hl                      ; 6178  HL = 다음 파트 자리로 되돌려 준다
        ret                             ; 6179

; ---- obj_b_clear_hitboxes   617Ah  (파일 0217Ah)
; 객체 B의 충돌 상자 목록을 비운다(+50h = 0). 호출하는 코드를 찾지 못함.
; 입력: IX = 객체. 파괴: HL
obj_b_clear_hitboxes:
        push ix                         ; 617A
        pop  hl                         ; 617C
        set  6,l                        ; 617D  L의 bit6과
        set  4,l                        ; 617F  bit4를 켜서 +50h로
        ld   (hl),000h                  ; 6181  첫 상자의 플래그 0 = 목록 끝
        ret                             ; 6183

; ---- obj_b_load_hitbox   6184h  (파일 02184h)
; 객체 B의 첫 충돌 상자(+50h~+57h)를 원본 기록에서 채운다.
; 상자 8바이트: 플래그, dY, dX, 높이, 폭, 맞은 결과, 판정 대상(bit0 플레이어만, bit1 탄만, 0 둘 다), 0
; 플래그 bit7 = 이 상자 하나만 검사, bit6 = 상자 5개를 모두 검사. 읽는 곳은 objB_vs_probes이다.
; 입력: IX = 객체, DE = 원본 6바이트. 출력: HL = 객체+59h, DE = 원본+9. 파괴: A, BC, F
; 둘째 상자의 플래그(+58h)까지 0으로 만들어 목록을 끝낸다. 호출: 뱅크 2·3의 objB_init_xx
obj_b_load_hitbox:
        push ix                         ; 6184
        pop  hl                         ; 6186
        set  6,l                        ; 6187  bit6과 bit4를 켜서 +50h로
        set  4,l                        ; 6189
        ex   de,hl                      ; 618B  HL = 원본, DE = 상자 0
        ldi                             ; 618C  +50h 플래그
        ldi                             ; 618E  +51h Y 오프셋
        ldi                             ; 6190  +52h X 오프셋
        ldi                             ; 6192  +53h 높이
        ldi                             ; 6194  +54h 폭
        inc  de                         ; 6196  +55h(맞은 결과)는 건너뛴다
        ldi                             ; 6197  +56h 판정 대상
        xor  a                          ; 6199
        ld   (de),a                     ; 619A  +57h도 0
        inc  e                          ; 619B
        ld   (de),a                     ; 619C  +58h = 0: 다음 상자 없음
        inc  e                          ; 619D
        inc  hl                         ; 619E  여기부터 원본 포인터를 +9까지 넘긴다
        inc  hl                         ; 619F
        inc  hl                         ; 61A0
        ex   de,hl                      ; 61A1  HL = 객체+59h
        ret                             ; 61A2

; ---- obj_b_load_next_part   61A3h  (파일 021A3h)
; 객체 B의 다음 그림 조각 하나를 8바이트 그대로 복사한다.
; 입력: HL = 대상(앞 호출이 돌려준 주소), DE = 원본. 출력: HL, DE 모두 +8. 파괴: BC, F
; 원본 기록이 7바이트인 곳에서는 +7에 바로 뒤 자료의 첫 바이트가 들어간다.
; 호출: 뱅크 2·3·6의 objB_init_xx
obj_b_load_next_part:
        ex   de,hl                      ; 61A3  HL = 원본, DE = 파트
        ldi                             ; 61A4  종류(bit7 = 그리기 요청)
        ldi                             ; 61A6  Y 오프셋
        ldi                             ; 61A8  X 오프셋
        ldi                             ; 61AA  높이
        ldi                             ; 61AC  폭
        ldi                             ; 61AE  원본 그림의 Y
        ldi                             ; 61B0  원본 그림의 X
        ldi                             ; 61B2  보조값(배경 저장 칸 번호로 다시 쓰임)
        ex   de,hl                      ; 61B4  HL = 다음 파트 자리
        ret                             ; 61B5

; ---- obj_b_load_hitbox_5bytes   61B6h  (파일 021B6h)
; 다음 충돌 상자 하나를 5바이트만 복사하고 나머지 3바이트는 0으로 채운다. 호출하는 코드를 찾지 못함.
; 입력: HL = 대상, DE = 원본. 출력: HL, DE 모두 +8. 파괴: A, BC, F
obj_b_load_hitbox_5bytes:
        ex   de,hl                      ; 61B6
        ldi                             ; 61B7  플래그
        ldi                             ; 61B9  Y 오프셋
        ldi                             ; 61BB  X 오프셋
        ldi                             ; 61BD  높이
        ldi                             ; 61BF  폭
        xor  a                          ; 61C1
        ld   (de),a                     ; 61C2  맞은 결과 = 0
        inc  e                          ; 61C3
        ld   (de),a                     ; 61C4  판정 대상 = 0: 플레이어와 탄 모두
        inc  e                          ; 61C5
        ld   (de),a                     ; 61C6  마지막 바이트 = 0
        inc  e                          ; 61C7
        inc  hl                         ; 61C8  원본도 8바이트로 맞춰 건너뛴다
        inc  hl                         ; 61C9
        inc  hl                         ; 61CA
        ex   de,hl                      ; 61CB  HL = 다음 상자 자리
        ret                             ; 61CC

; ---- obj_b_list_terminate   61CDh  (파일 021CDh)
; 파트나 충돌 상자 목록의 다음 자리에 0을 써서 목록을 끝낸다.
; 입력: HL = 끝낼 자리. 파괴: A, F. 호출: 뱅크 2·3·6의 objB_init_xx
obj_b_list_terminate:
        xor  a                          ; 61CD
        ld   (hl),a                     ; 61CE  종류나 플래그가 0이면 목록의 끝
        ret                             ; 61CF

; ---- obj_b_parts_redraw_at_top_edge   61D0h  (파일 021D0h)
; 그리기를 미룬 파트 가운데 화면 위 가장자리에 막 닿은 것을 다시 그리게 한다. 호출하는 코드를 찾지 못함.
; 입력: IX = 객체, +42h = 대기 비트(bit7~4 = 파트 0~3). 출력: carry = 1이면 대기 파트가 있었음
; 파괴: A, C, F
obj_b_parts_redraw_at_top_edge:
        ld   c,(ix+042h)                ; 61D0  +42h = 다시 그리기를 기다리는 파트
        ld   a,c                        ; 61D3
        or   a                          ; 61D4
        ret  z                          ; 61D5  없으면 carry = 0으로 끝
        bit  7,c                        ; 61D6  파트 0 대기
        call nz,objB_part0_redraw_at_top_edge; 61D8
        bit  6,c                        ; 61DB  파트 1 대기
        call nz,objB_part1_redraw_at_top_edge; 61DD
        bit  5,c                        ; 61E0  파트 2 대기
        call nz,objB_part2_redraw_at_top_edge; 61E2
        bit  4,c                        ; 61E5  파트 3 대기
        call nz,objB_part3_redraw_at_top_edge; 61E7
        scf                             ; 61EA  carry = 1: 처리할 파트가 있었다
        ret                             ; 61EB

; ---- objB_part0_redraw_at_top_edge   61ECh  (파일 021ECh)
; 파트 0의 아래 끝이 화면 바로 위(FFh)에 있으면 그리기를 요청하고 대기 비트를 지운다.
; 입력: IX = 객체. 파괴: A, F. 부르는 곳은 호출자가 없는 obj_b_parts_redraw_at_top_edge뿐이다.
objB_part0_redraw_at_top_edge:
        ld   a,(ix+003h)                ; 61EC  객체 Y
        add  a,(ix+021h)                ; 61EF  + 파트 dY
        add  a,(ix+023h)                ; 61F2  + 파트 높이 = 아래 끝
        inc  a                          ; 61F5  합이 FFh일 때만 0이 된다
        ret  nz                         ; 61F6  다른 위치면 그대로 둔다
        set  7,(ix+020h)                ; 61F7  파트 0에 그리기 요청
        res  7,(ix+042h)                ; 61FB  대기 비트 해제
        ret                             ; 61FF

; ---- objB_part1_redraw_at_top_edge   6200h  (파일 02200h)
; 파트 1(+28h)에 대해 objB_part0_redraw_at_top_edge와 같은 일을 한다. 대기 비트는 bit6이다.
objB_part1_redraw_at_top_edge:
        ld   a,(ix+003h)                ; 6200  객체 Y
        add  a,(ix+029h)                ; 6203  + 파트 dY
        add  a,(ix+02bh)                ; 6206  + 파트 높이 = 아래 끝
        inc  a                          ; 6209  합이 FFh일 때만 0이 된다
        ret  nz                         ; 620A
        set  7,(ix+028h)                ; 620B  파트 1에 그리기 요청
        res  6,(ix+042h)                ; 620F  대기 비트 해제
        ret                             ; 6213

; ---- objB_part2_redraw_at_top_edge   6214h  (파일 02214h)
; 파트 2(+30h)에 대해 objB_part0_redraw_at_top_edge와 같은 일을 한다. 대기 비트는 bit5이다.
objB_part2_redraw_at_top_edge:
        ld   a,(ix+003h)                ; 6214  객체 Y
        add  a,(ix+031h)                ; 6217  + 파트 dY
        add  a,(ix+033h)                ; 621A  + 파트 높이 = 아래 끝
        inc  a                          ; 621D  합이 FFh일 때만 0이 된다
        ret  nz                         ; 621E
        set  7,(ix+030h)                ; 621F  파트 2에 그리기 요청
        res  5,(ix+042h)                ; 6223  대기 비트 해제
        ret                             ; 6227

; ---- objB_part3_redraw_at_top_edge   6228h  (파일 02228h)
; 파트 3(+38h)에 대해 objB_part0_redraw_at_top_edge와 같은 일을 한다. 대기 비트는 bit4이다.
objB_part3_redraw_at_top_edge:
        ld   a,(ix+003h)                ; 6228  객체 Y
        add  a,(ix+039h)                ; 622B  + 파트 dY
        add  a,(ix+03bh)                ; 622E  + 파트 높이 = 아래 끝
        inc  a                          ; 6231  합이 FFh일 때만 0이 된다
        ret  nz                         ; 6232
        set  7,(ix+038h)                ; 6233  파트 3에 그리기 요청
        res  4,(ix+042h)                ; 6237  대기 비트 해제
        ret                             ; 623B

; ---- objB_flush_pending_parts   623Ch  (파일 0223Ch)
; 그리기를 미룬 파트 가운데 화면 안에 다 들어온 것을 그리게 한다.
; 입력: IX = 객체, +46h = 대기 비트(bit7~4 = 파트 0~3)
; 출력: carry = 1이면 이번 틱에 대기 파트가 있었음(부른 쪽은 이때 나머지 처리를 미루기도 한다). 파괴: A, C, F
; 호출: 뱅크 2·3·6의 객체 B 갱신 루틴(objB_upd_xx)
objB_flush_pending_parts:
        ld   c,(ix+046h)                ; 623C  +46h = 그리기를 기다리는 파트
        ld   a,c                        ; 623F
        or   a                          ; 6240
        ret  z                          ; 6241  없으면 carry = 0으로 끝
        bit  7,c                        ; 6242  파트 0 대기
        call nz,objB_part0_flush_if_visible; 6244
        bit  6,c                        ; 6247  파트 1 대기
        call nz,objB_part1_flush_if_visible; 6249
        bit  5,c                        ; 624C  파트 2 대기
        call nz,objB_part2_flush_if_visible; 624E
        bit  4,c                        ; 6251  파트 3 대기
        call nz,objB_part3_flush_if_visible; 6253
        scf                             ; 6256  carry = 1: 대기 파트가 있었다
        ret                             ; 6257

; ---- objB_part0_flush_if_visible   6258h  (파일 02258h)
; 파트 0이 그릴 수 있는 높이에 있으면 그리기를 요청하고 대기 비트를 지운다.
; 조건: 아래 끝 < D0h, 위 끝이 -20h 이상 C8h 미만(8비트 계산). 아니면 다음 틱에 다시 본다.
; 입력: IX = 객체. 파괴: A, F
objB_part0_flush_if_visible:
        ld   a,(ix+003h)                ; 6258  객체 Y
        add  a,(ix+021h)                ; 625B  + 파트 dY
        add  a,(ix+023h)                ; 625E  + 파트 높이 = 아래 끝
        cp   0d0h                       ; 6261  아래 끝이 D0h 이상이면
        ccf                             ; 6263  carry = 1로 바꾸어
        ret  c                          ; 6264  아직 그리지 않는다
        sub  (ix+023h)                  ; 6265  높이를 빼서 위 끝으로
        add  a,020h                     ; 6268  위로 20h까지 벗어난 위치를 0~1Fh로 옮긴다
        cp   0e8h                       ; 626A  위 끝이 C8h~DFh이면
        ccf                             ; 626C
        ret  c                          ; 626D  그리지 않는다
        set  7,(ix+020h)                ; 626E  파트 0에 그리기 요청
        res  7,(ix+046h)                ; 6272  대기 비트 해제
        ret                             ; 6276

; ---- objB_part1_flush_if_visible   6277h  (파일 02277h)
; 파트 1(+28h)에 대해 objB_part0_flush_if_visible과 같은 일을 한다. 대기 비트는 bit6이다.
objB_part1_flush_if_visible:
        ld   a,(ix+003h)                ; 6277  객체 Y
        add  a,(ix+029h)                ; 627A  + 파트 dY
        add  a,(ix+02bh)                ; 627D  + 파트 높이 = 아래 끝
        cp   0d0h                       ; 6280  아래 끝이 D0h 이상이면
        ccf                             ; 6282
        ret  c                          ; 6283  아직 그리지 않는다
        sub  (ix+02bh)                  ; 6284  높이를 빼서 위 끝으로
        add  a,020h                     ; 6287  위로 20h까지 벗어난 위치도 허용
        cp   0e8h                       ; 6289  위 끝이 C8h~DFh이면
        ccf                             ; 628B
        ret  c                          ; 628C  그리지 않는다
        set  7,(ix+028h)                ; 628D  파트 1에 그리기 요청
        res  6,(ix+046h)                ; 6291  대기 비트 해제
        ret                             ; 6295

; ---- objB_part2_flush_if_visible   6296h  (파일 02296h)
; 파트 2(+30h)에 대해 objB_part0_flush_if_visible과 같은 일을 한다. 대기 비트는 bit5이다.
objB_part2_flush_if_visible:
        ld   a,(ix+003h)                ; 6296  객체 Y
        add  a,(ix+031h)                ; 6299  + 파트 dY
        add  a,(ix+033h)                ; 629C  + 파트 높이 = 아래 끝
        cp   0d0h                       ; 629F  아래 끝이 D0h 이상이면
        ccf                             ; 62A1
        ret  c                          ; 62A2  아직 그리지 않는다
        sub  (ix+033h)                  ; 62A3  높이를 빼서 위 끝으로
        add  a,020h                     ; 62A6  위로 20h까지 벗어난 위치도 허용
        cp   0e8h                       ; 62A8  위 끝이 C8h~DFh이면
        ccf                             ; 62AA
        ret  c                          ; 62AB  그리지 않는다
        set  7,(ix+030h)                ; 62AC  파트 2에 그리기 요청
        res  5,(ix+046h)                ; 62B0  대기 비트 해제
        ret                             ; 62B4

; ---- objB_part3_flush_if_visible   62B5h  (파일 022B5h)
; 파트 3(+38h)에 대해 objB_part0_flush_if_visible과 같은 일을 한다. 대기 비트는 bit4이다.
objB_part3_flush_if_visible:
        ld   a,(ix+003h)                ; 62B5  객체 Y
        add  a,(ix+039h)                ; 62B8  + 파트 dY
        add  a,(ix+03bh)                ; 62BB  + 파트 높이 = 아래 끝
        cp   0d0h                       ; 62BE  아래 끝이 D0h 이상이면
        ccf                             ; 62C0
        ret  c                          ; 62C1  아직 그리지 않는다
        sub  (ix+03bh)                  ; 62C2  높이를 빼서 위 끝으로
        add  a,020h                     ; 62C5  위로 20h까지 벗어난 위치도 허용
        cp   0e8h                       ; 62C7  위 끝이 C8h~DFh이면
        ccf                             ; 62C9
        ret  c                          ; 62CA  그리지 않는다
        set  7,(ix+038h)                ; 62CB  파트 3에 그리기 요청
        res  4,(ix+046h)                ; 62CF  대기 비트 해제
        ret                             ; 62D3

; ---- objB_touch_damage_player   62D4h  (파일 022D4h)
; 객체 B가 맞은 결과로 피해량을 구하고, 플레이어와 닿았으면 플레이어의 피격 허용 횟수도 1 줄인다.
; 입력: A = 맞은 결과(+55h), D/E/H = bit0/1/2의 피해량. 출력: A = 객체가 받을 피해. 파괴: L, F(닿으면 HL)
; L을 플래그 보관에 쓰므로 부른 쪽이 L에 넣은 bit3의 피해량은 사라진다. bit3만 켜지면 08h가 피해가 된다.
; bit3은 무기 5의 탄이다. 부른 쪽은 L = 1을 주지만 실제 피해는 8이 되어 얼굴(HP 3)과 가면(HP 8)에 크게 든다.
; 호출: 뱅크 2 obj_b_face_take_damage, obj_b_mask_take_damage
objB_touch_damage_player:
        ld   l,a                        ; 62D4  플래그를 보관(부른 쪽의 L 값은 없어짐)
        call objB_hit_damage_lookup     ; 62D5  A = 켜진 비트에 해당하는 피해량
        bit  2,l                        ; 62D8  bit2 = 플레이어 몸과 접촉
        ret  z                          ; 62DA  접촉이 아니면 끝
        ld   hl,g_player_hp             ; 62DB
        dec  (hl)                       ; 62DE  플레이어의 피격 허용 횟수 - 1 (A의 피해량은 유지)
        ret                             ; 62DF

; ---- objB_hit_damage_lookup   62E0h  (파일 022E0h)
; 맞은 결과에서 가장 낮은 비트를 찾아 그에 해당하는 피해량을 고르고, 상자 5개의 결과를 지운다.
; 입력: A = 맞은 결과, D/E/H/L = bit0/1/2/3의 피해량, IX = 객체. 출력: A = 피해량(결과가 0이면 0). 파괴: A, F
; bit0 = 무기 0, bit1 = 무기 1~4와 6, bit2 = 플레이어 몸, bit3 = 무기 5
; 결과가 0이 아닌데 bit0~3이 모두 0이면 니블이 바뀐 값이 그대로 나간다(그런 입력이 있는지는 미확인).
; 호출: objB_touch_damage_player, 뱅크 3 objB_upd_06
objB_hit_damage_lookup:
        or   a                          ; 62E0
        ret  z                          ; 62E1  맞지 않았으면 피해 0
        ld   (ix+055h),000h             ; 62E2  상자 0의 맞은 결과를 지운다
        ld   (ix+05dh),000h             ; 62E6  상자 1
        ld   (ix+065h),000h             ; 62EA  상자 2
        ld   (ix+06dh),000h             ; 62EE  상자 3
        ld   (ix+075h),000h             ; 62F2  상자 4
        rrca                            ; 62F6  bit0: 무기 0
        jr   c,L_6303                   ; 62F7
        rrca                            ; 62F9  bit1: 무기 1~4, 6
        jr   c,L_6305                   ; 62FA
        rrca                            ; 62FC  bit2: 플레이어 몸
        jr   c,L_6307                   ; 62FD
        rrca                            ; 62FF  bit3: 무기 5
        jr   c,L_6309                   ; 6300
        ret                             ; 6302  해당 비트가 없으면 회전된 값 그대로
L_6303:
        ld   a,d                        ; 6303  bit0의 피해량
        ret                             ; 6304
L_6305:
        ld   a,e                        ; 6305  bit1의 피해량
        ret                             ; 6306
L_6307:
        ld   a,h                        ; 6307  bit2의 피해량
        ret                             ; 6308
L_6309:
        ld   a,l                        ; 6309  bit3의 피해량
        ret                             ; 630A

; ---- ring_set_tile   630Bh  (파일 0230Bh)
; 화면 좌표에 해당하는 지도 링 버퍼 칸의 타일 번호를 바꾼다. VRAM은 바꾸지 않는다.
; 입력: A = 타일 번호, D = 화면 X, E = 화면 Y. 출력: HL = 링 버퍼 주소. 파괴: DE, AF', F
; 호출: 뱅크 2 player_shot_terrain_interact, L_92F1 (탄으로 부순 지형)
ring_set_tile:
        ex   af,af'                     ; 630B  타일 번호를 AF'에 보관
        call screen_to_ring_addr        ; 630C  HL = 스크롤을 반영한 링 버퍼 주소
        ex   af,af'                     ; 630F
        ld   (hl),a                     ; 6310  타일 교체. 지형 판정도 이 번호를 따른다
        ret                             ; 6311

; ---- ring_fill_tile_rect_add_hl   6312h  (파일 02312h)
; 좌표 DE에 오프셋 HL을 더한 뒤 아래 ring_fill_tile_rect로 이어진다. 호출하는 코드를 찾지 못함.
; 입력: A = 타일 번호, D/E = X/Y, H/L = X/Y 오프셋, B/C = 가로/세로 타일 수
ring_fill_tile_rect_add_hl:
        ex   af,af'                     ; 6312  타일 번호 보관
        ld   a,h                        ; 6313
        add  a,d                        ; 6314  X + 오프셋
        ld   d,a                        ; 6315
        ld   a,l                        ; 6316
        add  a,e                        ; 6317  Y + 오프셋
        ld   e,a                        ; 6318
        ex   af,af'                     ; 6319  타일 번호를 되찾고 채우기로 이어진다

; ---- ring_fill_tile_rect   631Ah  (파일 0231Ah)
; 지도 링 버퍼의 직사각형을 한 가지 타일로 채운다. VRAM은 바꾸지 않는다.
; 입력: A = 타일 번호, D/E = 화면 X/Y, B = 가로 타일 수, C = 세로 타일 수. 파괴: A, BC, DE, HL, AF'
; 세로는 링 끝에서 처음으로 돌지만 가로는 돌지 않는다. 오른쪽 끝을 넘으면 다음 행에 쓴다.
; 호출: obj_b_part_fill_ring, 뱅크 2 objB_door_clear_terrain(열린 문의 지형 제거)
ring_fill_tile_rect:
        ex   af,af'                     ; 631A  타일 번호 보관
        call screen_to_ring_addr        ; 631B  HL = 왼쪽 위 칸의 링 버퍼 주소
        ld   a,b                        ; 631E  가로 수는 AF'에, 타일 번호는 A에 둔다
        ex   af,af'                     ; 631F
L_6320:
        ex   af,af'                     ; 6320  행마다 가로 수를 꺼내
        ld   b,a                        ; 6321  B에 다시 넣는다
        ex   af,af'                     ; 6322  A = 타일 번호
        push hl                         ; 6323  행의 첫 칸 보관
L_6324:
        ld   (hl),a                     ; 6324  한 칸 채우기
        inc  hl                         ; 6325
        djnz L_6324                     ; 6326  가로 수만큼 반복
        pop  hl                         ; 6328
        ld   de,00020h                  ; 6329  링 버퍼 한 행 = 32칸
        add  hl,de                      ; 632C
        res  2,h                        ; 632D  E400h를 넘으면 E000h 쪽으로 되돌린다
        dec  c                          ; 632F  남은 행 수
        jr   nz,L_6320                  ; 6330
        ret                             ; 6332

; ---- demo_start   6333h  (파일 02333h)
; 다음 데모를 시작한다. 데모 번호에 맞는 지역·위치·무기·아이템을 넣고 지역을 적재한다.
; 호출: 뱅크 0 L_4339(상태 2의 초기화 단계). 파괴: 모든 일반 레지스터
; 시작 기록은 올리기 전 번호로 고르고, 입력 자료와 자막은 올린 뒤의 g_demo_index로 고른다.
; 그래서 처음 재생하는 데모는 시작 기록 0과 입력 자료 1을 쓰고, 셋째는 기록 2와 입력 자료 0을 쓴다.
demo_start:
        ld   hl,g_flags                 ; 6333
        set  0,(hl)                     ; 6336  데모 재생 중 표시
        xor  a                          ; 6338
        ld   (g_demo_caption_flag),a    ; 6339  자막 대기 표시 해제
        call init_new_game_vars         ; 633C  새 게임 변수 초기화(C155h부터 지움. 데모 번호는 남는다)
        ld   hl,g_demo_index            ; 633F
        ld   a,(hl)                     ; 6342  이번 시작 기록 번호(0~2)
        inc  (hl)                       ; 6343  다음 번호로
        cp   002h                       ; 6344  이번이 0이나 1이면 올린 번호 그대로
        jr   c,L_634A                   ; 6346
        ld   (hl),000h                  ; 6348  2 다음은 0으로 돌아간다
L_634A:
        ld   b,a                        ; 634A  기록 하나 = 5바이트
        add  a,a                        ; 634B
        add  a,a                        ; 634C  번호 x 4
        add  a,b                        ; 634D  번호 x 5
        ld   hl,tbl_demo_start_records  ; 634E
        call add_hl_a                   ; 6351  HL = 시작 기록
        ld   a,(hl)                     ; 6354  +0 지역 번호
        ld   (g_restart_area),a         ; 6355  재시작 지역과
        ld   (g_area),a                 ; 6358  현재 지역에 모두 쓴다
        push hl                         ; 635B
        call area_info_lookup           ; 635C  지역의 스테이지·그룹·열을 찾아
        call area_info_store            ; 635F  전역 변수에 저장
        pop  hl                         ; 6362
        inc  hl                         ; 6363
        ld   e,(hl)                     ; 6364  +1 스크롤 위치(1바이트)
        ld   d,000h                     ; 6365
        ld   (g_restart_pos),de         ; 6367  재시작 위치로
        inc  hl                         ; 636B
        ld   a,(hl)                     ; 636C  +2 무기 번호
        ld   (g_weapon),a               ; 636D
        ld   a,(g_demo_index)           ; 6370  올린 번호가 0이면 셋째 데모
        and  a                          ; 6373
        jr   z,L_6382                   ; 6374  셋째는 아이템을 표에서 읽지 않는다
        inc  hl                         ; 6376
        ld   a,(hl)                     ; 6377  +3 이동 속도 단계
        ld   (g_item_speed_lv),a        ; 6378
        inc  hl                         ; 637B
        ld   a,(hl)                     ; 637C  +4 지역 지도 사용 횟수
        ld   (g_area_map_uses),a        ; 637D
        jr   L_638F                     ; 6380

; 셋째 데모: 아이템 보유 칸 전체를 01h로 채운다(효과 아이템, 영목, 구슬을 모두 가진 상태).
L_6382:
        ld   hl,g_item_speed_lv         ; 6382  아이템 01h의 칸부터
        ld   de,g_item_speed_lv_1       ; 6385
        ld   (hl),001h                  ; 6388  첫 바이트를 01h로
        ld   bc,0009fh                  ; 638A  A0h바이트: C850h~C8EFh
        ldir                            ; 638D  겹쳐 복사하여 채운다

; 공통 마무리: 사격 능력을 최대로 하고 지역을 적재한 뒤 데모 입력과 난수를 처음 상태로 맞춘다.
L_638F:
        call demo_give_full_shot_power  ; 638F  자원·사격 단계·자동 연사 설정
        call play_area_setup            ; 6392  지도, 타일, 객체, 음악을 준비하고 화면을 켠다
        ld   hl,00100h                  ; 6395  C10Dh = 0(입력 기록 번호), C10Eh = 1(남은 틱)
        ld   (g_demo_record_no),hl      ; 6398  첫 틱에 바로 기록 1을 읽게 된다
        xor  a                          ; 639B
        ld   (g_demo_caption_index),a   ; 639C  첫 자막부터
        ld   hl,00000h                  ; 639F  난수 카운터를 고정해 데모가 매번 같게 진행되도록 한다(추정)
        ld   (g_rnd_counter),hl         ; 63A2
        xor  a                          ; 63A5
        ld   (g_rnd_value),a            ; 63A6  난수값도 0
        inc  a                          ; 63A9
        ld   (g_play_active),a          ; 63AA  플레이 중으로 표시
        ret                             ; 63AD

; ---- tbl_demo_start_records   63AEh-63BAh  (파일 023AEh, 13바이트)
; 데모 시작 기록 3개, 5바이트 간격. demo_start가 올리기 전의 데모 번호로 읽는다.
; 필드: 지역, 스크롤 위치, 무기, 이동 속도 단계(C850h), 지역 지도 사용 횟수(C874h)
; 셋째 기록은 3바이트뿐이다. 나머지 두 값은 읽지 않고 C850h~C8EFh를 01h로 채운다.
tbl_demo_start_records:
        db 01h,1Fh,00h,00h,00h          ; 63AE  첫째: 지역 1, 위치 1Fh, 기본 무기
        db 07h,1Fh,03h,01h,01h          ; 63B3  둘째: 지역 7, 위치 1Fh, 무기 3, 속도 1, 지역 지도 1회
        db 10h,60h,02h                  ; 63B8  셋째: 지역 16, 위치 60h, 무기 2

; ---- demo_give_full_shot_power   63BBh  (파일 023BBh)
; 데모용으로 자원 40, 사격 단계 3, 자동 연사를 준다.
; 호출: demo_start. shot_power_apply로 이어진다.
; 사격 단계 3은 표의 끝을 넘어 다음 루틴의 첫 2바이트(06h, 00h)를 읽으므로 탄 수 6, 수명값 0이 된다.
demo_give_full_shot_power:
        ld   a,028h                     ; 63BB  구입용 자원 40개
        ld   (g_powerup_currency),a     ; 63BD
        ld   a,003h                     ; 63C0  사격 단계 3
        ld   (g_shot_power),a           ; 63C2
        ld   (g_cheat_autofire),a       ; 63C5  0이 아니면 자동 연사
        jp   shot_power_apply           ; 63C8  단계에 맞는 탄 수와 수명을 적용

; ---- demo_play_update   63CBh  (파일 023CBh)
; 데모 중의 한 틱을 진행한다. 끝내기 전 대기 중이면 화면을 멈춘 채 둔다.
; 호출: 뱅크 0 state02_demo
demo_play_update:
        ld   a,(g_demo_end_wait)        ; 63CB  데모 끝 대기 중인가
        or   a                          ; 63CE
        ret  nz                         ; 63CF  대기 중이면 게임을 진행하지 않는다
        ld   a,07fh                     ; 63D0  매 틱 피격 허용 횟수를 7Fh로 되돌려
        ld   (g_player_hp),a            ; 63D2  적에 닿아도 죽지 않게 한다
        call play_update                ; 63D5  일반 플레이와 같은 처리
        ret                             ; 63D8

; ---- demo_input_step   63D9h  (파일 023D9h)
; 데모의 입력을 한 틱 만든다. 끝 대기 중이면 대기 카운터를 줄이고 다 되면 데모를 끝낸다.
; 호출: 뱅크 0 main_tick(g_flags bit0 = 1일 때 실제 입력 대신), 뱅크 2의 F4·F5 지도 화면
demo_input_step:
        ld   hl,g_demo_end_wait         ; 63D9  끝내기 전 대기 카운터
        ld   a,(hl)                     ; 63DC
        or   a                          ; 63DD
        jr   z,L_63EB                   ; 63DE  대기 중이 아니면 입력 자료를 읽는다
        dec  (hl)                       ; 63E0  대기 카운터 - 1
        jr   z,L_6422                   ; 63E1  다 되었으면 데모 종료
        xor  a                          ; 63E3
        ld   (g_fkey123_pressed),a      ; 63E4  대기 중에는 기능 키 입력 없음
        ld   (g_row7_pressed),a         ; 63E7  F4·F5 등의 입력도 없음
        ret                             ; 63EA
L_63EB:
        ld   a,00eh                     ; 63EB  데모 입력 자료가 있는 뱅크 14
        call set_bank_8000              ; 63ED  8000h 창에 매핑
        call demo_input_read            ; 63F0  이번 틱의 입력을 만든다
        jp   map_banks_1_2_C10C         ; 63F3  6000h·8000h·A000h 창을 원래 뱅크로 되돌린다

; ---- demo_input_read   63F6h  (파일 023F6h)
; 데모 입력 자료에서 이번 틱의 입력을 읽는다. 자료는 {입력, 지속 틱} 2바이트 기록의 나열이다.
; 입력 값: 00h~7Fh 방향·버튼, 80h~FDh 기능 키, FEh 자막 표시, FFh 데모 끝
; 기록 번호(C10Dh)는 0에서 시작해 읽기 전에 1을 더하므로 0번 기록은 건너뛴다. 번호는 8비트라 255 다음은 0이다.
; 출력: g_input_pressed/held 또는 기능 키 변수. 파괴: 모든 일반 레지스터. 조건: 8000h 창에 뱅크 14
demo_input_read:
        xor  a                          ; 63F6  기능 키 입력을 먼저 지운다
        ld   (g_fkey123_pressed),a      ; 63F7
        ld   (g_row7_pressed),a         ; 63FA  F4·F5 쪽도 지운다
        ld   hl,g_countdown             ; 63FD  현재 기록의 남은 틱(C10Eh)
        dec  (hl)                       ; 6400
        jr   nz,L_640A                  ; 6401  남았으면 같은 기록을 계속 쓴다
        dec  hl                         ; 6403  HL = C10Dh, 기록 번호
        inc  (hl)                       ; 6404  다음 기록으로
        call demo_stream_get_record     ; 6405  E = 입력, D = 지속 틱
        inc  hl                         ; 6408  HL = C10Eh, 남은 틱
        ld   (hl),d                     ; 6409  새 기록의 지속 틱을 넣는다
L_640A:
        dec  hl                         ; 640A  HL = C10Dh, 기록 번호
        call demo_stream_get_record     ; 640B  현재 기록을 읽는다
        ld   a,e                        ; 640E  입력 바이트
        bit  7,a                        ; 640F  bit7 = 0이면 보통 입력
        jp   z,input_update_from_a      ; 6411  눌림 상태와 새로 눌림을 갱신하고 끝
        cp   0feh                       ; 6414  80h~FDh인가
        jr   c,L_6443                   ; 6416  그렇다면 기능 키
        cp   0ffh                       ; 6418  FFh인가
        jr   nz,L_6454                  ; 641A  FEh면 자막 표시
        ld   a,00fh                     ; 641C  FFh: 데모 끝. 15번 기다린다
        ld   (g_demo_end_wait),a        ; 641E  대기 카운터 시작
        ret                             ; 6421

; 데모를 끝낸다. 플레이 중 표시와 데모 표시를 지우면 상태 2가 다음 상태로 넘어간다.
L_6422:
        xor  a                          ; 6422
        ld   (g_play_active),a          ; 6423  플레이 끝
        ld   hl,g_flags                 ; 6426
        res  0,(hl)                     ; 6429  데모 표시 해제: 다음 틱부터 실제 입력을 읽음
        ret                             ; 642B

; ---- demo_data_ptrs_bank14   642Ch-6431h  (파일 0242Ch, 6바이트)
; 데모 입력 자료의 주소 3개(뱅크 14). 색인 = g_demo_index(올린 뒤의 값). demo_stream_get_record가 읽는다.
demo_data_ptrs_bank14:
        dw demo_input_stream_0          ; 642C  [0] 셋째로 재생하는 데모의 입력
        dw demo_input_stream_1          ; 642E  [1] 첫째로 재생하는 데모의 입력
        dw demo_input_stream_2          ; 6430  [2] 둘째로 재생하는 데모의 입력

; ---- demo_stream_get_record   6432h  (파일 02432h)
; 현재 데모의 입력 자료에서 (HL)번 기록 2바이트를 읽는다.
; 입력: HL = 기록 번호가 든 주소. 출력: E = 입력, D = 지속 틱, HL 유지. 파괴: A, B, F
; 호출: demo_input_read. 조건: 8000h 창에 뱅크 14
demo_stream_get_record:
        ld   b,(hl)                     ; 6432  B = 기록 번호
        push hl                         ; 6433
        ld   a,(g_demo_index)           ; 6434
        ld   de,demo_data_ptrs_bank14   ; 6437
        call read_word_table_de         ; 643A  DE = 이 데모의 입력 자료 주소
        ld   a,b                        ; 643D  기록 번호를 색인으로
        call read_word_table_de         ; 643E  DE = {입력, 지속 틱}
        pop  hl                         ; 6441
        ret                             ; 6442

; demo_input_read에서 이어지는 기능 키 기록 처리. bit4~2 = F3~F1, bit1~0 = F5·F4
; 예: 88h = F2, 81h = F4, 90h = F3, 82h = F5
L_6443:
        res  7,a                        ; 6443  기능 키 표시 bit7을 뺀다
        ld   b,a                        ; 6445
        and  01ch                       ; 6446  bit4~2만 남겨
        rrca                            ; 6448  bit2~0으로 내린다
        rrca                            ; 6449
        ld   (g_fkey123_pressed),a      ; 644A  새로 눌린 키: bit0 F1, bit1 F2, bit2 F3
        ld   a,b                        ; 644D
        and  003h                       ; 644E  나머지 두 비트: bit0 F4, bit1 F5
        ld   (g_row7_pressed),a         ; 6450  상태 2가 보고 해당 화면을 연다
        ret                             ; 6453

; demo_input_read에서 이어지는 자막 기록(FEh) 처리. 자막을 보여 주고 타일 그림을 다시 올린다.
; 자막 위치 기록은 3바이트: 자막 번호, 화면 X, 화면 Y(뱅크 14, 데모별로 나열)
L_6454:
        ld   a,02eh                     ; 6454  자막 표시음
        call sound_request              ; 6456
        ld   a,(g_demo_index)           ; 6459
        ld   de,tbl_demo_caption_pos_ptr; 645C  데모별 자막 위치 목록(뱅크 14가 아직 8000h에 있음)
        call read_word_table_de         ; 645F  DE = 이 데모의 목록
        ld   hl,g_demo_caption_index    ; 6462  이 데모에서 몇 번째 자막인가
        ld   a,(hl)                     ; 6465
        inc  (hl)                       ; 6466  다음 자막으로
        ld   b,a                        ; 6467
        add  a,a                        ; 6468  번호 x 3
        add  a,b                        ; 6469
        call add_de_a                   ; 646A  DE = 해당 위치 기록
        ex   de,hl                      ; 646D
        ld   a,(hl)                     ; 646E  자막 번호
        inc  hl                         ; 646F
        ld   d,(hl)                     ; 6470  화면 X
        inc  hl                         ; 6471
        ld   e,(hl)                     ; 6472  화면 Y
        call demo_show_caption          ; 6473  자막을 그리고 기다린 뒤 화면을 되돌린다
        jp   load_group_tile_sets       ; 6476  저장에 쓴 자리의 타일 그림을 다시 올린다

; ---- demo_show_caption   6479h  (파일 02479h)
; 데모 자막을 표시한다. 자막 자리 128x64를 VRAM 페이지 1로 옮겨 두고, 표시가 끝나면 되돌린다.
; 입력: A = 자막 번호, D/E = 화면 X/Y. 파괴: 모든 일반 레지스터. 호출: L_6454
; 저장 장소는 페이지 1의 (10h, 00h)이며 타일 그림이 있던 곳이라 부른 쪽이 다시 적재한다.
demo_show_caption:
        ex   de,hl                      ; 6479  H = 화면 X, L = 화면 Y
        push af                         ; 647A
        ld   a,(g_vscroll_px)           ; 647B
        add  a,l                        ; 647E  스크롤을 더해 VRAM의 Y로 바꾼다
        ld   l,a                        ; 647F
        ld   de,01000h                  ; 6480  저장 위치: X = 10h, Y = 00h
        ld   bc,08040h                  ; 6483  폭 80h, 높이 40h
        ld   a,004h                     ; 6486  페이지 0 → 페이지 1
        push de                         ; 6488
        push hl                         ; 6489
        call vdp_copy_rect_wrap_sy      ; 648A  원본의 Y가 아래 끝에서 도는 경우도 처리한다
        pop  de                         ; 648D  DE = 자막 위치
        pop  hl                         ; 648E  HL = 저장 위치
        pop  af                         ; 648F
        push hl                         ; 6490
        push de                         ; 6491
        call demo_caption_draw_wait     ; 6492  자막을 그리고 기다린다
        pop  de                         ; 6495  DE = 저장해 둔 원래 자리
        pop  hl                         ; 6496  HL = 저장 위치
        ld   bc,08040h                  ; 6497
        ld   a,001h                     ; 649A  페이지 1 → 페이지 0
        jp   vdp_copy_rect_wrap_dy      ; 649C  배경을 되돌리고 끝낸다

; ---- demo_caption_draw_wait   649Fh  (파일 0249Fh)
; 자막 문자열을 그리고 스페이스 키가 눌리거나 9000h번 확인할 때까지 기다린다. 그동안 게임은 멈춘다.
; 입력: A = 자막 번호, DE = 위치(E는 스크롤을 더한 Y). 파괴: 모든 일반 레지스터
; 출력: g_demo_caption_flag = 1이면 스페이스로 끝남, 0이면 시간이 다 됨. 이 값을 읽는 코드는 찾지 못함
demo_caption_draw_wait:
        ld   hl,tbl_demo_caption_ptr    ; 649F  자막 문자열 주소 표(뱅크 14)
        call read_word_table_hl         ; 64A2  HL = 문자열
        ld   a,(g_vscroll_px)           ; 64A5
        neg                             ; 64A8  출력 루틴이 스크롤을 다시 더하므로 미리 뺀다
        add  a,e                        ; 64AA
        ld   e,a                        ; 64AB  E = 화면 Y
        ld   c,0ffh                     ; 64AC  글자를 가리지 않는 마스크
        call draw_text_run_scrolled     ; 64AE  문자열 출력
        ld   hl,09000h                  ; 64B1  확인 횟수 36864번(주소가 아님)
L_64B4:
        ld   a,008h                     ; 64B4  키보드 행 8
        call SNSMAT                     ; 64B6  BIOS: 눌린 키의 비트는 0
        bit  0,a                        ; 64B9  bit0 = 스페이스
        ld   a,001h                     ; 64BB  플래그를 바꾸지 않고 1을 준비
        ld   (g_demo_caption_flag),a    ; 64BD
        ret  z                          ; 64C0  스페이스가 눌렸으면 끝
        dec  hl                         ; 64C1
        ld   a,h                        ; 64C2  남은 횟수가 0인가
        or   l                          ; 64C3
        jr   nz,L_64B4                  ; 64C4  아니면 계속 기다린다
        xor  a                          ; 64C6
        ld   (g_demo_caption_flag),a    ; 64C7  시간이 다 되었음
        ret                             ; 64CA

; ---- area_change   64CBh  (파일 024CBh)
; 예약된 지역 변경을 실행한다. 요청 비트를 지우고 바로 아래 area_enter_after_gate로 이어진다.
; 호출: 뱅크 0 state02_demo와 state05_play(g_restart_flag bit7 = 1일 때), 뱅크 2 L_85CA(스테이지 지도)
area_change:
        ld   hl,g_restart_flag          ; 64CB
        res  7,(hl)                     ; 64CE  지역 변경 요청을 지운다

; ---- area_enter_after_gate   64D0h  (파일 024D0h)
; 재시작 기록의 지역으로 들어간다. 무엇이 바뀌었는지에 따라 다시 적재하는 범위가 다르다.
; 스테이지·그룹이 같으면 지도와 객체만, 그룹만 다르면 음악과 타일까지, 스테이지가 다르면 상태 8부터 다시 시작한다.
; area_change에서만 이어지며 따로 부르는 곳은 없다. 파괴: 모든 일반 레지스터, AF'
area_enter_after_gate:
        ld   a,(g_restart_area)         ; 64D0  들어갈 지역
        ld   (g_area),a                 ; 64D3
        call area_info_lookup           ; 64D6  D = 스테이지, E = 그룹, A = 열
        ex   af,af'                     ; 64D9  새 열을 AF'에 보관
        ld   a,(g_stage)                ; 64DA
        cp   d                          ; 64DD  스테이지가 바뀌는가
        jr   nz,L_64F4                  ; 64DE  바뀌면 L_64F4
        ld   a,(g_area_group)           ; 64E0
        cp   e                          ; 64E3  그룹(타일·팔레트)이 바뀌는가
        jr   nz,L_64ED                  ; 64E4  바뀌면 L_64ED
        ex   af,af'                     ; 64E6
        call area_info_store            ; 64E7  새 스테이지·그룹·열 저장
        jp   area_load_keep_tiles       ; 64EA  타일은 그대로 두고 지도와 객체만 적재
L_64ED:
        ex   af,af'                     ; 64ED  같은 스테이지의 다른 그룹: 보스 구역에 들어갈 때
        call area_info_store            ; 64EE
        jp   area_load_tiles_and_bgm    ; 64F1  음악을 바꾸고 타일부터 적재

; 다른 스테이지로 갈 때: 난이도에 쓰는 횟수를 올리고 상태 8을 거쳐 스테이지를 다시 시작한다.
L_64F4:
        ex   af,af'                     ; 64F4  새 열을 되찾는다
        call area_info_store            ; 64F5
        ld   hl,g_stage_change_count    ; 64F8  스테이지를 옮긴 횟수(rank_update가 랭크에 더함)
        ld   a,(hl)                     ; 64FB
        cp   00ah                       ; 64FC  상한은 10
        jr   nc,L_6501                  ; 64FE
        inc  (hl)                       ; 6500  이미 거친 스테이지로 가도 1 증가
L_6501:
        ld   a,008h                     ; 6501  상태 8: 잔기 +1 뒤 상태 4로. 상태 4가 1을 빼므로 상쇄됨
        jp   set_state                  ; 6503

; ---- column_wrap_check   6506h  (파일 02506h)
; 플레이어가 화면 왼쪽·오른쪽 끝에 닿으면 같은 스테이지의 옆 열로 이동을 예약한다. 열 0~2는 좌우로 이어진다.
; 매 플레이 틱에 play_update(뱅크 0)가 부른다. 사망 중(상태 2)이거나 벽에 끼였으면 하지 않는다.
; 출력: g_restart_flag bit7과 재시작 기록, g_column. 파괴: A, BC, DE, HL, F
column_wrap_check:
        ld   a,(g_restart_mark)         ; 6506  지난 틱에 열 변경 기록을 만들었는가
        or   a                          ; 6509
        call nz,restart_record_mark_clear; 650A  그렇다면 표시를 지운다
        ld   a,(g_player_state)         ; 650D
        cp   002h                       ; 6510  상태 2 = 사망
        ret  z                          ; 6512
        ld   a,(g_player_stuck)         ; 6513
        or   a                          ; 6516  점프 중 벽에 끼인 상태인가
        ret  nz                         ; 6517
        ld   hl,g_column_change_timer   ; 6518  열이 바뀐 뒤의 카운터
        ld   a,(hl)                     ; 651B
        or   a                          ; 651C
        jr   z,L_6520                   ; 651D  0이면 그대로 둔다(0에서 켜는 코드를 찾지 못함)
        inc  (hl)                       ; 651F  켜져 있으면 1 증가
L_6520:
        ld   a,(g_player_x)             ; 6520
        cp   0f5h                       ; 6523  X >= F5h: 오른쪽 끝
        jr   nc,L_6532                  ; 6525
        cp   00ch                       ; 6527  X < 0Ch: 왼쪽 끝
        ret  nc                         ; 6529  그 사이면 이동 없음
        ld   d,0f2h                     ; 652A  왼쪽으로 나가면 새 열의 오른쪽 끝 X = F2h
        ld   a,(g_column)               ; 652C
        dec  a                          ; 652F  왼쪽 열
        jr   L_6538                     ; 6530
L_6532:
        ld   d,00eh                     ; 6532  오른쪽으로 나가면 새 열의 왼쪽 끝 X = 0Eh
        ld   a,(g_column)               ; 6534
        inc  a                          ; 6537  오른쪽 열
L_6538:
        cp   003h                       ; 6538  0~2면 carry = 1, 3이면 zero = 1
        jr   c,L_653E                   ; 653A  0~2는 그대로
        ld   a,002h                     ; 653C  3 이상(FFh 포함)의 후보 값 2. 플래그는 유지
L_653E:
        jr   nz,L_6541                  ; 653E  FFh(0에서 왼쪽)는 2
        xor  a                          ; 6540  3(2에서 오른쪽)은 0

; 새 열의 지역과 현재 위치·높이를 재시작 기록에 넣고 지역 변경을 요청한다.
L_6541:
        ld   (g_column),a               ; 6541
        call area_from_stage_column     ; 6544  A = 스테이지와 열로 구한 지역 번호
        ld   (g_restart_area),a         ; 6547  들어갈 지역
        ld   hl,(g_scroll_pos)          ; 654A  같은 높이에서 이어지도록 스크롤 위치를 유지
        ld   (g_restart_pos),hl         ; 654D
        ld   a,d                        ; 6550
        ld   (g_restart_x),a            ; 6551  반대쪽 끝의 X
        ld   a,080h                     ; 6554  bit7 = 지역 변경 요청
        ld   (g_restart_flag),a         ; 6556
        ld   hl,g_restart_mark          ; 6559
        ld   (hl),001h                  ; 655C  다음 틱에 지울 표시
        ld   a,(g_player_height)        ; 655E  점프 중이면 높이도 이어받는다
        ld   (g_restart_height),a       ; 6561
        ld   a,(g_vscroll_px)           ; 6564
        and  007h                       ; 6567  타일 안에서 남은 스크롤 픽셀(0~7)
        ld   c,a                        ; 6569
        ld   a,(g_player_y)             ; 656A
        add  a,c                        ; 656D  새 지도는 타일 경계에서 시작하므로 그만큼 Y를 내린다(추정)
        inc  a                          ; 656E  1픽셀 더 내린다
        ld   (g_restart_y),a            ; 656F
        ld   a,(g_player_y)             ; 6572
        cp   0c0h                       ; 6575  화면 아래쪽(C0h 이상)인가
        ret  c                          ; 6577  아니면 끝
        ld   a,(g_restart_y)            ; 6578
        sub  008h                       ; 657B  아래쪽이면 Y를 8픽셀 올리고
        ld   (g_restart_y),a            ; 657D
        ld   hl,(g_scroll_pos)          ; 6580
        dec  hl                         ; 6583  스크롤 위치를 한 행 내려 맞춘다
        ld   (g_restart_pos),hl         ; 6584
        ret                             ; 6587

; ---- restart_record_mark_clear   6588h  (파일 02588h)
; 열 변경 기록의 표시를 지운다. 먼저 부르는 noop_hook_restart_mark는 빈 루틴이다.
; 호출: column_wrap_check. 파괴: HL
restart_record_mark_clear:
        call noop_hook_restart_mark     ; 6588  빈 루틴
        ld   hl,g_restart_mark          ; 658B
        ld   (hl),000h                  ; 658E  열 변경 기록 표시 해제
        ret                             ; 6590

; ---- noop_hook_restart_mark   6591h  (파일 02591h)
; 아무 일도 하지 않는 빈 루틴이다. restart_record_mark_clear만 부른다.
noop_hook_restart_mark:
        ret                             ; 6591

; ---- call_b03_a9a1_if_c4c8_cf16   6592h  (파일 02592h)
; 열이 바뀐 직후(카운터 1~0Fh)에 플레이어 둘레에 타입 16h 적 3마리를 만든다. 호출하는 코드를 찾지 못함.
; 타입 16h의 그림이 적재되지 않은 지역이면 하지 않는다. A000h 창에 뱅크 3이 있어야 한다.
call_b03_a9a1_if_c4c8_cf16:
        ld   hl,g_column_change_timer   ; 6592
        ld   a,(hl)                     ; 6595
        dec  a                          ; 6596  카운터 1~0Fh를 0~0Eh로, 0은 FFh로
        cp   00fh                       ; 6597  범위 밖인가
        ret  nc                         ; 6599  0이거나 10h 이상이면 끝
        ld   a,(g_type16_sprite_base)   ; 659A  타입 16h의 스프라이트 패턴 번호
        or   a                          ; 659D
        ret  z                          ; 659E  0이면 그림이 없으므로 끝
        jp   spawn_3_objA16_near_player ; 659F  뱅크 3 A9A1h

; ---- area_info_load_from_restart   65A2h  (파일 025A2h)
; 재시작 기록의 지역으로 지역·스테이지·그룹·열 변수만 갱신한다. 적재는 하지 않는다. 호출하는 코드를 찾지 못함.
area_info_load_from_restart:
        ld   a,(g_restart_area)         ; 65A2  재시작할 지역
        ld   (g_area),a                 ; 65A5
        call area_info_lookup           ; 65A8  D = 스테이지, E = 그룹, A = 열
        jp   area_info_store            ; 65AB  전역 변수에 저장하고 끝낸다

; ---- area_info_store   65AEh  (파일 025AEh)
; 지역 정보를 전역 변수에 저장한다. area_info_lookup의 출력을 그대로 받는다.
; 입력: A = 열, D = 스테이지, E = 그룹. 파괴: A
; 호출: 뱅크 0 init_restart_point와 restart_area_from_stage_copy, demo_start, area_enter_after_gate 등
area_info_store:
        ld   (g_column),a               ; 65AE  열(0~2, 보스 구역은 3)
        ld   a,d                        ; 65B1
        ld   (g_stage),a                ; 65B2  스테이지(1~6)
        ld   (g_stage_copy),a           ; 65B5  화면 표시용 사본
        ld   a,e                        ; 65B8
        ld   (g_area_group),a           ; 65B9  타일·팔레트·음악을 고르는 그룹
        ret                             ; 65BC

; ---- area_info_lookup   65BDh  (파일 025BDh)
; 지역 번호로 스테이지·그룹·열을 찾는다.
; 입력: A = 지역. 출력: D = 스테이지, E = 그룹, A = 열. 파괴: HL, F
area_info_lookup:
        ld   de,tbl_area_info           ; 65BD
        ld   l,a                        ; 65C0
        add  a,a                        ; 65C1  지역 x 2
        add  a,l                        ; 65C2  지역 x 3
        ld   l,a                        ; 65C3
        ld   h,000h                     ; 65C4
        add  hl,de                      ; 65C6  HL = 표의 해당 항목
        ld   d,(hl)                     ; 65C7  +0 스테이지
        inc  hl                         ; 65C8
        ld   e,(hl)                     ; 65C9  +1 그룹
        inc  hl                         ; 65CA
        ld   a,(hl)                     ; 65CB  +2 열
        ret                             ; 65CC

; ---- restart_set_stage_start   65CDh  (파일 025CDh)
; 고른 스테이지의 가운데 열 시작 위치로 가도록 재시작 기록을 만든다.
; 입력: A = 스테이지(1~6). 출력: g_stage, g_column, 재시작 기록. 파괴: A, BC, HL, F
; 호출: 뱅크 2 L_85CA(스테이지 지도에서 이동권 사용). 바로 뒤에 area_change를 부른다.
; 여기서 g_stage를 먼저 바꾸므로 area_change는 같은 스테이지로 보고, 상태 8을 거치지 않는다.
restart_set_stage_start:
        ld   (g_stage),a                ; 65CD  새 스테이지
        ld   a,001h                     ; 65D0  가운데 열
        ld   (g_column),a               ; 65D2
        call area_from_stage_column     ; 65D5  A = 지역 번호
        ld   (g_restart_area),a         ; 65D8
        ld   a,080h                     ; 65DB  X = 80h(화면 가운데)
        ld   (g_restart_x),a            ; 65DD
        ld   (g_restart_flag),a         ; 65E0  같은 값 80h의 bit7이 지역 변경 요청이 된다
        ld   a,090h                     ; 65E3  시작 Y = 90h
        ld   (g_restart_y),a            ; 65E5
        xor  a                          ; 65E8  점프하지 않은 상태
        ld   (g_restart_height),a       ; 65E9
        ld   hl,0001fh                  ; 65EC  스테이지 시작 스크롤 위치
        ld   (g_restart_pos),hl         ; 65EF
        ret                             ; 65F2

; ---- area_from_stage_column   65F3h  (파일 025F3h)
; 스테이지와 열로 일반 지역 번호를 구한다: (스테이지 - 1) x 3 + 열
; 입력: g_stage, g_column. 출력: A = 지역(0~17). 파괴: BC, F
; 열이 3이면 0, 4 이상이면 2로 바꿔 계산한다. g_column 자체는 고치지 않는다.
; 호출: column_wrap_check, restart_set_stage_start, 뱅크 0 L_5FEC, 뱅크 2 player_set_restart_column1
area_from_stage_column:
        ld   a,(g_column)               ; 65F3
        cp   003h                       ; 65F6  0~2면 그대로
        jr   c,L_65FC                   ; 65F8
        ld   a,002h                     ; 65FA  3 이상의 후보 값 2 (플래그는 유지)
L_65FC:
        jr   nz,L_65FF                  ; 65FC  3이 아니면 이 값을 사용
        xor  a                          ; 65FE  3은 0으로
L_65FF:
        ld   c,a                        ; 65FF  C = 열
        ld   a,(g_stage)                ; 6600
        dec  a                          ; 6603  스테이지를 0부터 세어
        ld   b,a                        ; 6604
        add  a,a                        ; 6605  3을 곱한다
        add  a,b                        ; 6606
        add  a,c                        ; 6607  열을 더한다
        ret                             ; 6608

; ---- tbl_area_info   6609h-6653h  (파일 02609h, 75바이트)
; 지역 25개의 정보. 항목 3바이트: 스테이지, 그룹, 열. 색인 = 지역 번호. area_info_lookup이 읽는다.
; 0~17: 스테이지 1~6 x 열 0~2, 그룹 = 스테이지 - 1. 18~23: 스테이지 1~6의 보스 구역(열 3), 그룹 6, 마지막만 7
; 24번 {0, 0, 0}: 관문 표의 14~17번이 가리키지만, 배치 자료는 관문 0~13만 쓴다. 쓰이는 경로를 찾지 못함
tbl_area_info:
        db 01h,00h,00h                  ; 6609  지역 0: 스테이지 1 왼쪽 열
        db 01h,00h,01h                  ; 660C  지역 1: 스테이지 1 가운데 열
        db 01h,00h,02h                  ; 660F  지역 2: 스테이지 1 오른쪽 열
        db 02h,01h,00h                  ; 6612  지역 3: 스테이지 2 왼쪽 열
        db 02h,01h,01h                  ; 6615  지역 4: 스테이지 2 가운데 열
        db 02h,01h,02h                  ; 6618  지역 5: 스테이지 2 오른쪽 열
        db 03h,02h,00h                  ; 661B  지역 6: 스테이지 3 왼쪽 열
        db 03h,02h,01h                  ; 661E  지역 7: 스테이지 3 가운데 열
        db 03h,02h,02h                  ; 6621  [8]
        db 04h,03h,00h                  ; 6624  [9]
        db 04h,03h,01h                  ; 6627  [10]
        db 04h,03h,02h                  ; 662A  [11]
        db 05h,04h,00h                  ; 662D  [12]
        db 05h,04h,01h                  ; 6630  [13]
        db 05h,04h,02h                  ; 6633  [14]
        db 06h,05h,00h                  ; 6636  [15]
        db 06h,05h,01h                  ; 6639  [16]
        db 06h,05h,02h                  ; 663C  [17]
        db 01h,06h,03h                  ; 663F  [18]
        db 02h,06h,03h                  ; 6642  [19]
        db 03h,06h,03h                  ; 6645  [20]
        db 04h,06h,03h                  ; 6648  [21]
        db 05h,06h,03h                  ; 664B  [22]
        db 06h,07h,03h                  ; 664E  [23]
        db 00h,00h,00h                  ; 6651  [24]

; ---- play_latch_destroy_freeze_requests   6654h  (파일 02654h)
; 플레이 틱마다 일괄 파괴와 스크롤 정지 요청을 받아 이번 틱의 상태 변수로 옮긴다.
; 출력: g_screen_clear_now, g_scroll_freeze, g_area_start_timer. 파괴: A, HL, F
; 호출: 뱅크 0 play_update, 뱅크 6 ending_update_objects
play_latch_destroy_freeze_requests:
        ld   hl,g_area_start_timer      ; 6654  지역을 시작한 직후의 카운터(적재가 끝나면 2)
        ld   a,(hl)                     ; 6657
        or   a                          ; 6658
        call nz,area_start_timer_dec    ; 6659  0이 아니면 1 줄인다
        xor  a                          ; 665C
        ld   (g_screen_clear_now),a     ; 665D  지난 틱의 일괄 파괴를 끝낸다
        ld   (g_scroll_freeze),a        ; 6660  지난 틱의 스크롤 정지를 푼다
        call mass_destroy_latch         ; 6663  이번 틱에 일괄 파괴 요청이 있는가
        call scroll_freeze_latch        ; 6666  스크롤 정지 요청이 있는가
        ret                             ; 6669

; ---- area_start_timer_dec   666Ah  (파일 0266Ah)
; g_area_start_timer를 1 줄인다. 0이 아닌 동안 객체 B(얼굴·가면)가 플레이어 가까이에 있으면 없어진다.
; 입력: HL = 타이머 주소, A = 현재 값. 호출: play_latch_destroy_freeze_requests
area_start_timer_dec:
        cp   001h                       ; 666A  결과를 쓰는 곳이 없는 비교
        dec  (hl)                       ; 666C
        ret                             ; 666D

; ---- mass_destroy_latch   666Eh  (파일 0266Eh)
; 일괄 파괴 요청이 있으면 이번 한 틱만 유효한 g_screen_clear_now로 옮기고 효과음을 낸다.
; 호출: play_latch_destroy_freeze_requests. 파괴: A, HL, F
mass_destroy_latch:
        ld   a,(g_mass_destroy_req)     ; 666E  아이템 02h 등이 켜는 요청
        or   a                          ; 6671
        ret  z                          ; 6672  요청이 없으면 끝
        ld   (g_screen_clear_now),a     ; 6673  이번 틱의 적 처리에 알린다
        xor  a                          ; 6676
        ld   (g_mass_destroy_req),a     ; 6677  요청은 한 번만 쓴다
        ld   a,021h                     ; 667A  일괄 파괴 효과음
        jp   sound_request_filtered     ; 667C

; ---- scroll_freeze_latch   667Fh  (파일 0267Fh)
; 스크롤 정지 요청이 있으면 이번 틱의 스크롤을 멈춘다. 요청 비트는 건 쪽이 지울 때까지 남는다.
; 호출: play_latch_destroy_freeze_requests. 파괴: A, F
scroll_freeze_latch:
        ld   a,(g_scroll_freeze_req)    ; 667F  bit0 보스, bit1 창 열림 등
        or   a                          ; 6682
        ret  z                          ; 6683  요청이 없으면 끝
        ld   (g_scroll_freeze),a        ; 6684  스크롤 갱신을 막는다
        xor  a                          ; 6687
        ld   (g_scroll_delta),a         ; 6688  이번 틱의 스크롤 이동량 = 0
        ret                             ; 668B

; ---- boot_logo_setup   668Ch  (파일 0268Ch)
; 부팅 로고 화면을 준비한다. 로고는 안 보이는 페이지 1에 그려 두고 페이지 0은 흰색으로 채운다.
; 호출: 뱅크 0 L_42B7(상태 0의 첫 단계). 파괴: 모든 일반 레지스터
boot_logo_setup:
        call screen_disable             ; 668C  준비하는 동안 화면을 끈다
        call sprites_disable            ; 668F  스프라이트를 끈다
        call hide_all_sprites           ; 6692
        call palette_load_default_list  ; 6695  기본 팔레트를 넣고
        ld   hl,palette_boot_logo       ; 6698  로고용 색 0~3, 15를 덮어쓴다
        call palette_load_list          ; 669B
        ld   bc,00007h                  ; 669E  R#7 = 00h: 테두리 색 0
        call WRTVDP                     ; 66A1
        ld   b,00fh                     ; 66A4  곧바로 R#7 = 0Fh로 다시 쓴다
        ld   c,007h                     ; 66A6
        call WRTVDP                     ; 66A8  테두리 색 15(흰색)
        ld   hl,02840h                  ; 66AB  로고 자리: X = 28h, Y = 40h
        ld   bc,0a848h                  ; 66AE  폭 A8h, 높이 48h
        ld   a,0ffh                     ; 66B1  색 15 두 픽셀
        ld   d,001h                     ; 66B3  페이지 1의 로고 자리
        call vdp_fill_rect              ; 66B5
        xor  a                          ; 66B8  X, Y, 페이지, 폭, 높이를 모두 0으로
        ld   h,a                        ; 66B9
        ld   l,a                        ; 66BA
        ld   d,a                        ; 66BB
        ld   b,a                        ; 66BC
        ld   c,a                        ; 66BD
        dec  a                          ; 66BE  A = FFh: 색 15 두 픽셀
        call vdp_fill_rect              ; 66BF  폭·높이 0은 256: 페이지 0 전체
        ld   a,009h                     ; 66C2  로고 글자 모양이 있는 뱅크 9
        call set_bank_A000              ; 66C4
        call boot_logo_draw             ; 66C7  페이지 1에 로고를 조립한다
        ld   a,003h                     ; 66CA  기본 뱅크 3으로 되돌린다
        call set_bank_A000              ; 66CC
        call screen_enable              ; 66CF  화면을 켠다
        ld   hl,g_boot_logo_timer       ; 66D2
        ld   (hl),03ch                  ; 66D5  g_boot_logo_timer = 3Ch(다른 곳에서 읽지 않음)
        inc  hl                         ; 66D7
        ld   (hl),031h                  ; 66D8  g_boot_logo_rows = 31h: 펼치는 단계 수
        inc  hl                         ; 66DA
        ld   (hl),000h                  ; 66DB  g_boot_logo_done = 0(아직 펼치는 중)
        ret                             ; 66DD

; ---- palette_boot_logo   66DEh-66EDh  (파일 026DEh, 16바이트)
; 부팅 로고의 팔레트. palette_load_list 형식: {색 번호, 0RRR0BBB, 00000GGG}, FFh = 끝
; 색 0과 15는 같은 흰색이다. boot_logo_setup이 읽는다.
palette_boot_logo:
        db 00h,77h,07h                  ; 66DE  색 0: 흰색
        db 01h,70h,03h                  ; 66E1  색 1: 주황 (R7 G3 B0)
        db 02h,60h,01h                  ; 66E4  색 2: 빨강 (R6 G1 B0)
        db 03h,44h,04h                  ; 66E7  색 3: 회색 (R4 G4 B4)
        db 0Fh,77h,07h                  ; 66EA  색 15: 흰색
        db 0FFh                         ; 66ED  끝

; ---- boot_logo_reveal_step   66EEh  (파일 026EEh)
; 부팅 로고를 위에서부터 한 줄씩 늘려 가며 페이지 0에 보여 준다.
; 출력: 49번째 호출에서 g_boot_logo_done = 1. 파괴: 모든 일반 레지스터
; 호출: 뱅크 0 state00_boot_seq(매 틱). 보이는 높이는 1~48줄이다.
boot_logo_reveal_step:
        ld   hl,g_boot_logo_timer       ; 66EE
        dec  (hl)                       ; 66F1  g_boot_logo_timer를 1 줄인다
        ld   a,(hl)                     ; 66F2  읽은 값은 쓰지 않는다
        inc  hl                         ; 66F3
        dec  (hl)                       ; 66F4  g_boot_logo_rows: 남은 단계 - 1
        jr   nz,L_66FD                  ; 66F5  남았으면 한 줄 더 보여 준다
        ld   a,001h                     ; 66F7
        ld   (g_boot_logo_done),a       ; 66F9  모두 펼쳤음
        ret                             ; 66FC
L_66FD:
        ld   a,031h                     ; 66FD
        sub  (hl)                       ; 66FF  31h - 남은 단계 = 보여 줄 높이
        ld   c,a                        ; 6700  C = 높이(1~30h)
        ld   b,0a8h                     ; 6701  폭 A8h
        ld   hl,02840h                  ; 6703  원본: X = 28h, Y = 40h
        ld   de,02840h                  ; 6706  대상도 같은 좌표
        ld   a,001h                     ; 6709  페이지 1 → 페이지 0
        jp   vdp_copy_rect              ; 670B  위에서부터 다시 복사한다

; ---- text_draw_multiline   670Eh  (파일 0270Eh)
; 타일 번호열을 페이지 1에 그린다. 여러 줄을 지원한다.
; 입력: HL = 번호열, D/E = X/Y. 형식: FEh, dx = 줄의 시작 X에 dx를 더하고 8픽셀 아래로, FFh = 끝
; 파괴: A, C, DE, HL, F. 호출: boot_logo_draw
text_draw_multiline:
        push de                         ; 670E  이 줄의 시작 좌표 보관
L_670F:
        ld   a,(hl)                     ; 670F
        inc  hl                         ; 6710
        ld   c,a                        ; 6711  C = 타일 번호
        inc  a                          ; 6712  FFh면 0
        jr   z,L_672C                   ; 6713  문자열 끝
        inc  a                          ; 6715  FEh면 0
        jr   nz,L_6723                  ; 6716  보통 타일
        pop  de                         ; 6718  줄의 시작 좌표
        ld   a,(hl)                     ; 6719  dx(부호 있음)
        inc  hl                         ; 671A
        add  a,d                        ; 671B
        ld   d,a                        ; 671C  새 줄의 시작 X
        ld   a,008h                     ; 671D  한 줄 = 8픽셀
        add  a,e                        ; 671F
        ld   e,a                        ; 6720
        jr   text_draw_multiline        ; 6721  새 시작 좌표를 보관하고 계속
L_6723:
        ld   a,c                        ; 6723
        call copy_tile_to_page1         ; 6724  페이지 1 안에서 8x8 타일을 복사
        call advance_tile_cursor        ; 6727  X를 8 늘린다
        jr   L_670F                     ; 672A
L_672C:
        pop  de                         ; 672C  보관한 좌표를 버린다
        ret                             ; 672D

; ---- boot_logo_draw   672Eh  (파일 0272Eh)
; 부팅 로고를 페이지 1에 조립한다. 1비트 글자 52개를 타일 01h~34h로 펼친 뒤 번호열대로 늘어놓는다.
; 조건: A000h 창에 뱅크 9. 호출: boot_logo_setup. 파괴: 모든 일반 레지스터
boot_logo_draw:
        ld   hl,gfx_boot_logo_1         ; 672E  글자 모양 1(뱅크 9)
        ld   de,00800h                  ; 6731  타일 01h 자리: X = 08h, Y = 0
        ld   bc,00d01h                  ; 6734  13개, 색 1(주황)
        call glyph_run                  ; 6737
        ld   hl,gfx_boot_logo_2         ; 673A  글자 모양 2
        ld   de,07000h                  ; 673D  타일 0Eh 자리
        ld   bc,00d02h                  ; 6740  13개, 색 2(빨강)
        call glyph_run                  ; 6743
        ld   hl,gfx_boot_logo_3         ; 6746  글자 모양 3
        ld   de,0d800h                  ; 6749  타일 1Bh 자리: X = D8h, Y = 0(RAM 주소가 아님)
        ld   bc,01a03h                  ; 674C  26개, 색 3(회색)
        call glyph_run                  ; 674F
        ld   de,04040h                  ; 6752  로고의 시작 좌표: X = 40h, Y = 40h
        ld   hl,txt_boot_logo           ; 6755  로고의 타일 번호열
        call text_draw_multiline        ; 6758  여섯 줄로 조립
        ret                             ; 675B

; ---- txt_boot_logo   675Ch-679Ch  (파일 0275Ch, 65바이트)
; 부팅 로고의 타일 번호열 65바이트. text_draw_multiline 형식: FEh, dx = 새 줄(X += dx, Y += 8), FFh = 끝
; 01h~0Dh는 색 1, 0Eh~1Ah는 색 2, 1Bh~34h는 색 3으로 만든 타일이다.
txt_boot_logo:
        db 01h,02h,03h                  ; 675C  첫째 줄
        db 0FEh,0F8h                    ; 675F  새 줄: X - 8
        db 04h,05h,06h,07h              ; 6761  둘째 줄
        db 0FEh,0F0h                    ; 6765  새 줄: X - 10h
        db 08h,09h,0Ah,0Bh,0Eh,0Fh,10h,11h,1Bh,1Ch,1Dh,1Eh,1Fh,20h,21h,22h,23h,24h,25h,26h  ; 6767  셋째 줄
        db 0FEh,00h                     ; 677B  새 줄: X 그대로
        db 0Ch,02h,0Dh,12h,13h,14h,15h,27h,28h,29h,2Ah,2Bh,2Ch,2Dh,2Eh,2Fh,30h,31h,32h,33h,34h; 677D  넷째 줄
        db 0FEh,10h                     ; 6792  새 줄: X + 10h
        db 16h,19h,17h                  ; 6794
        db 0FEh,0F8h                    ; 6797  줄 바꿈
        db 18h,19h,1Ah                  ; 6799
        db 0FFh                         ; 679C  끝

; ---- noop_hook_area_setup   679Dh  (파일 0279Dh)
; 아무 일도 하지 않는 빈 루틴이다. 뱅크 0 reload_area_tile_graphics(488Dh)와 지역 적재(5D40h)가 부른다.
noop_hook_area_setup:
        ret                             ; 679D

; ---- tile_attr_apply_list_unused   679Eh  (파일 0279Eh)
; 지역 그룹별 목록에 따라 타일의 지형 속성과 부순 뒤의 타일 번호를 설정한다. 호출하는 코드를 찾지 못함.
; 목록 형식: {속성, 타일 번호}의 나열, FFh = 끝. 표 tbl_ptr_unref_67F6의 목록은 8개 모두 비어 있다.
; 속성이 00h, 05h, 40h, 60h, 61h이면 타일 번호를 g_break_tile_xx 변수에도 저장한다(67CCh 이후).
tile_attr_apply_list_unused:
        ld   a,(g_area_group)           ; 679E  색인 = 지역 그룹
        ld   de,tbl_ptr_unref_67F6      ; 67A1
        call read_word_table_de         ; 67A4  DE = 이 그룹의 목록
        ex   de,hl                      ; 67A7
L_67A8:
        ld   a,(hl)                     ; 67A8  속성 또는 끝 표시
        cp   0ffh                       ; 67A9  FFh = 목록 끝
        ret  z                          ; 67AB
        inc  hl                         ; 67AC
        ld   c,(hl)                     ; 67AD  C = 타일 번호
        inc  hl                         ; 67AE
        ld   b,0c9h                     ; 67AF  BC = C900h + 타일 번호
        ld   (bc),a                     ; 67B1  tbl_tile_attr에 속성을 쓴다
        cp   000h                       ; 67B2  속성 00h
        jr   z,L_67DE                   ; 67B4  C442h에 기록
        cp   005h                       ; 67B6  속성 05h
        jr   z,L_67E4                   ; 67B8  C443h에 기록
        cp   061h                       ; 67BA  속성 61h
        jr   z,L_67D2                   ; 67BC  C445h에 기록
        cp   060h                       ; 67BE  속성 60h
        jr   z,L_67D8                   ; 67C0  C441h에 기록
        cp   040h                       ; 67C2  속성 40h
        jr   z,L_67EA                   ; 67C4  C444h에 기록
        cp   000h                       ; 67C6  00h를 다시 비교: 위에서 이미 걸러짐
        jr   z,L_67F0                   ; 67C8  C446h에 기록하는 곳. 도달하지 않음
        jr   L_67A8                     ; 67CA  그 밖의 속성은 표에만 쓰고 다음 항목으로

; ---- tile_attr_apply_list_rec_c440   67CCh  (파일 027CCh)
; 지형 속성별 타일 번호를 기록하는 갈래들. 모두 67A8h의 목록 읽기 루프로 돌아간다.
; 입력: C = 타일 번호. 파괴: A. 이 갈래들을 쓰는 tile_attr_apply_list_unused(679Eh)를 호출하는 코드를 찾지 못함.
; 이 첫 갈래(C440h에 저장)로 오는 분기는 679Eh 안에도 없다.
tile_attr_apply_list_rec_c440:
        ld   a,c                        ; 67CC  C = 목록에서 읽은 타일 번호
        ld   (g_break_tile_51),a        ; 67CD  속성 51h/61h를 부순 자리에 놓을 타일
        jr   L_67A8                     ; 67D0  목록의 다음 쌍으로
L_67D2:
        ld   a,c                        ; 67D2  속성 61h의 타일 번호
        ld   (g_break_tile_c445),a      ; 67D3  쓰기만 하는 칸 (읽는 코드를 찾지 못함)
        jr   L_67A8                     ; 67D6
L_67D8:
        ld   a,c                        ; 67D8  속성 60h의 타일 번호
        ld   (g_break_tile_c441),a      ; 67D9  쓰기만 하는 칸 (읽는 코드를 찾지 못함)
        jr   L_67A8                     ; 67DC
L_67DE:
        ld   a,c                        ; 67DE  속성 00h의 타일 번호
        ld   (g_break_tile_50),a        ; 67DF  속성 50h 지형을 부쉈을 때 놓을 타일로 쓰인다
        jr   L_67A8                     ; 67E2
L_67E4:
        ld   a,c                        ; 67E4  속성 05h의 타일 번호
        ld   (g_break_tile_c443),a      ; 67E5  쓰기만 하는 칸 (읽는 코드를 찾지 못함)
        jr   L_67A8                     ; 67E8
L_67EA:
        ld   a,c                        ; 67EA  속성 40h의 타일 번호
        ld   (g_break_tile_c444),a      ; 67EB  쓰기만 하는 칸 (읽는 코드를 찾지 못함)
        jr   L_67A8                     ; 67EE

; 도달하지 않는 갈래. 67C6h에서 속성 00h를 다시 비교해 오지만, 00h는 앞의 67B4h에서 이미 67DEh로 빠진다.
L_67F0:
        ld   a,c                        ; 67F0
        ld   (g_break_tile_c446),a      ; 67F1  쓰기만 하는 칸 (읽는 코드를 찾지 못함)
        jr   L_67A8                     ; 67F4

; ---- tbl_ptr_unref_67F6   67F6h-6818h  (파일 027F6h, 35바이트)
; 미사용 루틴 679Eh가 읽는 포인터 표와 목록. 표 색인 = g_area_group(0~7).
; 목록 형식: {지형 속성, 타일 번호} 쌍의 반복, 속성 자리의 FFh = 끝. tbl_tile_attr[타일] = 속성으로 쓰인다.
; 포인터 여덟 개가 모두 빈 목록(6806h의 FFh)을 가리킨다. 뒤의 두 목록 6807h, 6814h를 가리키는 포인터는 없다.
tbl_ptr_unref_67F6:
        dw list_unref_6806              ; 67F6  지역 그룹 0: 빈 목록
        dw list_unref_6806              ; 67F8  지역 그룹 1: 빈 목록
        dw list_unref_6806              ; 67FA  지역 그룹 2: 빈 목록
        dw list_unref_6806              ; 67FC  지역 그룹 3: 빈 목록
        dw list_unref_6806              ; 67FE  지역 그룹 4: 빈 목록
        dw list_unref_6806              ; 6800  지역 그룹 5: 빈 목록
        dw list_unref_6806              ; 6802  지역 그룹 6: 빈 목록
        dw list_unref_6806              ; 6804  지역 그룹 7: 빈 목록
list_unref_6806:
        db 0FFh                         ; 6806
list_unref_6807:
        db 00h,01h                      ; 6807
        db 05h,70h                      ; 6809
        db 60h,2Eh                      ; 680B
        db 61h,2Fh                      ; 680D
        db 40h,00h                      ; 680F
        db 00h,0C9h                     ; 6811
        db 0FFh                         ; 6813
list_unref_6814:
        db 05h,02h                      ; 6814
        db 00h,5Ah                      ; 6816
        db 0FFh                         ; 6818

; ---- enemyA_update_all   6819h  (파일 02819h)
; 객체 A(적·보스·폭발 등)의 한 틱 처리: 먼저 새 객체를 만들고, 아래로 이어져 10칸을 갱신한다.
; 호출: 뱅크 0 5C7Eh(play_update의 평소 경로). 타입 처리 루틴 때문에 A000h 창은 뱅크 3이어야 한다.
enemyA_update_all:
        call object_a_spawners          ; 6819  예약 생성, 자동 출현, 편대 목록, 편대 슬롯 처리

; ---- enemyA_update_slots   681Ch  (파일 0281Ch)
; 객체 A 10칸을 차례로 갱신한다. 새로 만들지는 않는다.
; 칸마다: 일괄 파괴 변환 → 타입별 처리 → 가속 → 이동 → 색 → 짝 객체 위치 → 피격 → 화면 밖 해제.
; 파괴: AF, BC, DE, HL, IX. 호출: 6819h에서 이어짐, 뱅크 0 5CC0h(플레이어 사망 중), 뱅크 6 AF83h(엔딩).
; 타입 31h~33h의 처리 루틴은 뱅크 6에 있으므로 엔딩에서는 A000h 창이 뱅크 6이다.
enemyA_update_slots:
        ld   ix,g_enemyA                ; 681C  객체 A 배열의 첫 칸
        ld   b,00ah                     ; 6820  10칸
L_6822:
        ld   a,(ix+000h)                ; 6822  +00h: 객체 타입
        and  a                          ; 6825  0 = 빈 칸이면 건너뜀
        jr   z,L_685A                   ; 6826
        push bc                         ; 6828  남은 칸 수 보관
        ld   a,(g_screen_clear_now)     ; 6829  이번 틱이 적 일괄 파괴 중인가
        and  a                          ; 682C
        call nz,obj_screen_clear_convert; 682D  맞으면 흩어지는 객체(3Ah)로 바꿔 본다
        push ix                         ; 6830  처리 루틴이 IX를 바꿔도 되도록 보관
        call enemyA_dispatch            ; 6832  타입별 갱신 루틴
        pop  ix                         ; 6835
        bit  0,(ix+00bh)                ; 6837  +0Bh bit0: 가속 사용
        call nz,obj_apply_accel         ; 683B  속도 += 가속도
        bit  0,(ix+006h)                ; 683E  +06h bit0: 속도 사용
        call nz,obj_apply_velocity      ; 6842  좌표 += 속도
        call obj_update_colors          ; 6845  점멸 중이면 색을 지우고, 끝나면 되돌린다
        bit  0,(ix+068h)                ; 6848  +68h bit0: 바로 앞 칸의 짝 객체를 데리고 다님
        call nz,obj_copy_pos_to_prev_slot; 684C  내 좌표를 앞 칸에 복사
        ld   a,(ix+013h)                ; 684F  +13h: 충돌 검사가 적어 둔 피격 플래그
        and  a                          ; 6852
        call nz,enemyA_on_hit           ; 6853  피해 계산과 격파 처리
        call obj_free_if_offscreen      ; 6856  타입 처리에서 이미 해제된 칸도 이 검사를 거친다
        pop  bc                         ; 6859
L_685A:
        ld   de,00080h                  ; 685A  칸 간격 80h바이트
        add  ix,de                      ; 685D
        djnz L_6822                     ; 685F  다음 칸
        ret                             ; 6861

; ---- obj_copy_pos_to_prev_slot   6862h  (파일 02862h)
; 객체의 Y와 X 정수부를 바로 앞 칸(IX-80h)의 객체에 복사한다. +68h bit0이 켜진 객체가 매 틱 쓴다.
; 입력: IX. 파괴: A. 쓰는 곳은 IX-7Dh, IX-7Bh = 앞 칸의 +03h, +05h이며 뒤 칸(+83h/+85h)이 아니다.
; 보스는 부속 판정 객체(34h~39h)를 먼저 만들고 본체를 다음에 만들어 이 배치를 이용한다.
obj_copy_pos_to_prev_slot:
        ld   a,(ix+003h)                ; 6862  +03h: 객체 Y
        ld   (ix-07dh),a                ; 6865  앞 칸의 +03h (Y)
        ld   a,(ix+005h)                ; 6868  +05h: 객체 X
        ld   (ix-07bh),a                ; 686B  앞 칸의 +05h (X)
        ret                             ; 686E

; ---- enemyA_dispatch   686Fh  (파일 0286Fh)
; 타입별 갱신 루틴으로 분기한다. 입력: IX. 처리 루틴의 ret은 enemyA_update_slots로 돌아간다.
enemyA_dispatch:
        ld   a,(ix+000h)                ; 686F  +00h: 타입 (1~3Ah)
        dec  a                          ; 6872  표는 타입 1부터 시작한다
        call jump_inline_table          ; 6873  바로 뒤의 주소표에서 A번째로 점프

; ---- tbl_obj_a_update   6876h-68E9h  (파일 02876h, 116바이트)
; enemyA_dispatch의 갱신 루틴 주소표. 58항목, 색인 = 타입-1 (타입 01h~3Ah).
; 18h와 19h, 2Dh와 2Eh는 루틴을 같이 쓴다. 34h~39h는 모두 objA_upd_34이다.
; 31h~33h의 주소는 뱅크 6의 코드이다(엔딩). 나머지 A000h 이후 주소는 뱅크 3이다.
tbl_obj_a_update:
        dw objA_upd_01                  ; 6876  타입 01h
        dw objA_upd_02                  ; 6878  타입 02h
        dw objA_upd_03                  ; 687A  타입 03h
        dw objA_upd_04                  ; 687C  타입 04h
        dw objA_upd_05                  ; 687E  타입 05h
        dw objA_upd_06                  ; 6880  타입 06h
        dw objA_upd_07                  ; 6882  타입 07h
        dw objA_upd_08                  ; 6884  타입 08h
        dw objA_upd_09                  ; 6886  [8]
        dw objA_upd_0A                  ; 6888  [9]
        dw objA_upd_0B                  ; 688A  [10]
        dw objA_upd_0C                  ; 688C  [11]
        dw objA_upd_0D                  ; 688E  [12]
        dw objA_upd_0E                  ; 6890  [13]
        dw objA_upd_0F                  ; 6892  [14]
        dw objA_upd_10                  ; 6894  [15]
        dw objA_upd_11                  ; 6896  [16]
        dw objA_upd_12                  ; 6898  [17]
        dw objA_upd_13                  ; 689A  [18]
        dw objA_upd_14                  ; 689C  [19]
        dw objA_upd_15                  ; 689E  [20]
        dw objA_upd_16                  ; 68A0  [21]
        dw objA_upd_17                  ; 68A2  [22]
        dw objA_upd_18                  ; 68A4  [23]
        dw objA_upd_18                  ; 68A6  [24]
        dw objA_upd_1A                  ; 68A8  [25]
        dw objA_upd_1B                  ; 68AA  [26]
        dw objA_upd_1C                  ; 68AC  [27]
        dw objA_upd_1D                  ; 68AE  [28]
        dw objA_upd_1E                  ; 68B0  [29]
        dw objA_upd_1F                  ; 68B2  [30]
        dw objA_upd_20                  ; 68B4  [31]
        dw objA_upd_21                  ; 68B6  [32]
        dw objA_upd_22                  ; 68B8  [33]
        dw objA_upd_23                  ; 68BA  [34]
        dw objA_upd_24                  ; 68BC  [35]
        dw objA_upd_25                  ; 68BE  [36]
        dw objA_upd_26                  ; 68C0  [37]
        dw objA_upd_27                  ; 68C2  [38]
        dw objA_upd_28                  ; 68C4  [39]
        dw objA_upd_29                  ; 68C6  [40]
        dw objA_upd_2A                  ; 68C8  [41]
        dw objA_upd_2B                  ; 68CA  [42]
        dw objA_upd_2C                  ; 68CC  [43]
        dw objA_upd_2D                  ; 68CE  [44]
        dw objA_upd_2D                  ; 68D0  [45]
        dw objA_upd_2F                  ; 68D2  [46]
        dw objA_upd_30                  ; 68D4  [47]
        dw objA_upd_31                  ; 68D6  [48] 뱅크 6이 A000h에 있을 때 실행 (엔딩)
        dw objA_upd_32                  ; 68D8  [49] 뱅크 6이 A000h에 있을 때 실행 (엔딩)
        dw objA_upd_33                  ; 68DA  [50] 뱅크 6이 A000h에 있을 때 실행 (엔딩)
        dw objA_upd_34                  ; 68DC  [51]
        dw objA_upd_34                  ; 68DE  [52]
        dw objA_upd_34                  ; 68E0  [53]
        dw objA_upd_34                  ; 68E2  [54]
        dw objA_upd_34                  ; 68E4  [55]
        dw objA_upd_34                  ; 68E6  [56]
        dw objA_upd_3A                  ; 68E8  [57]

; ---- objA_upd_34   68EAh  (파일 028EAh)
; 타입 34h~39h(보스의 부속 판정 객체)의 공용 갱신. 보스가 나타나는 동안에는 판정을 끈다.
; 입력: IX. 출력: +74h = 판정 종류. 파괴: A, B, F
objA_upd_34:
        ld   a,(g_boss_appearing)       ; 68EA  타입 34h~39h 공용. 보스가 점멸하며 나타나는 중인가
        and  a                          ; 68ED
        ld   b,002h                     ; 68EE  판정 종류 2 = 플레이어와만 부딪침 (탄은 통과)
        jr   z,L_68F3                   ; 68F0  등장이 끝났으면 2 그대로
        inc  b                          ; 68F2  판정 종류 3 = 판정 없음
L_68F3:
        ld   (ix+074h),b                ; 68F3  +74h: 판정 종류
        ret                             ; 68F6

; ---- obj_apply_accel   68F7h  (파일 028F7h)
; 속도에 가속도를 더한다(16비트, 8.8 고정소수점). 입력: IX. 파괴: DE, HL, F
; 호출: 683Bh(+0Bh bit0이 켜진 객체). 뱅크 3과 뱅크 6의 코드도 직접 부른다.
obj_apply_accel:
        ld   e,(ix+00ch)                ; 68F7  +0Ch/0Dh: Y 가속도
        ld   d,(ix+00dh)                ; 68FA
        ld   l,(ix+007h)                ; 68FD  +07h/08h: Y 속도
        ld   h,(ix+008h)                ; 6900
        add  hl,de                      ; 6903  vy += ay (속도에 가속도)
        ld   (ix+007h),l                ; 6904  새 Y 속도 저장
        ld   (ix+008h),h                ; 6907
        ld   e,(ix+00eh)                ; 690A  +0Eh/0Fh: X 가속도
        ld   d,(ix+00fh)                ; 690D
        ld   l,(ix+009h)                ; 6910  +09h/0Ah: X 속도
        ld   h,(ix+00ah)                ; 6913
        add  hl,de                      ; 6916  vx += ax (속도에 가속도)
        ld   (ix+009h),l                ; 6917  새 X 속도 저장
        ld   (ix+00ah),h                ; 691A
        ret                             ; 691D

; ---- obj_apply_velocity   691Eh  (파일 0291Eh)
; 좌표에 속도를 더한다. Y를 갱신한 뒤 DE = X 속도로 아래 obj_add_de_to_x에 이어진다.
; 입력: IX. 파괴: DE, HL, F
obj_apply_velocity:
        ld   e,(ix+007h)                ; 691E  +07h/08h: Y 속도 (8.8)
        ld   d,(ix+008h)                ; 6921
        ld   l,(ix+002h)                ; 6924  +02h/03h: Y 좌표 (소수부/정수부)
        ld   h,(ix+003h)                ; 6927
        add  hl,de                      ; 692A  Y 좌표 += vy
        ld   (ix+002h),l                ; 692B  새 Y 좌표 저장
        ld   (ix+003h),h                ; 692E
        ld   e,(ix+009h)                ; 6931  +09h/0Ah: X 속도
        ld   d,(ix+00ah)                ; 6934  DE = X 속도

; ---- obj_add_de_to_x   6937h  (파일 02937h)
; X 좌표(+04h/05h, 8.8)에 DE를 더한다. 입력: IX, DE. 파괴: HL, F
; 호출: 위에서 이어짐, 뱅크 3 A251h·A25Eh(고정된 왼쪽 이동량).
obj_add_de_to_x:
        ld   l,(ix+004h)                ; 6937  +04h: X 소수부
        ld   h,(ix+005h)                ; 693A  +05h: X 정수부
        add  hl,de                      ; 693D  X 좌표 += DE
        ld   (ix+004h),l                ; 693E  새 X 좌표 저장
        ld   (ix+005h),h                ; 6941
        ret                             ; 6944

; ---- enemyA_on_hit   6945h  (파일 02945h)
; 피격 플래그가 있는 객체 A의 피해를 계산하고, 격파됐으면 점수·아이템·폭발을 처리한다.
; 입력: IX. 격파되지 않았으면 바로 돌아간다. 호출: 6853h, 뱅크 2 9FBDh·9FC9h.
; 아이템 번호는 +15h의 하위 4비트이다. 예외는 타입 01h, 0Eh, 1Ah이다.
enemyA_on_hit:
        call obj_apply_damage           ; 6945  carry = 격파됨
        ret  nc                         ; 6948  아직 체력이 남음
        ld   a,(ix+000h)                ; 6949
        cp   01bh                       ; 694C  타입 1Bh 이상(보스 등)은 여기서 점수를 주지 않는다
        jr   nc,L_695E                  ; 694E
        add  a,a                        ; 6950  점수표는 워드 단위
        ld   hl,tbl_score_by_type       ; 6951
        call add_hl_a                   ; 6954  HL = 표 + 타입*2
        ld   e,(hl)                     ; 6957  DE = 점수 워드
        inc  hl                         ; 6958
        ld   d,(hl)                     ; 6959
        ex   de,hl                      ; 695A  점수를 HL로
        call add_score                  ; 695B  HL만큼 점수를 더한다 (이진값)

; 타입별로 떨어뜨릴 아이템을 정한다. 아이템 번호는 A, 그 전까지는 B에 후보를 둔다.
L_695E:
        ld   a,(ix+000h)                ; 695E  플래그 외에 B도 아래 분기에서 쓴다
        cp   001h                       ; 6961  타입 01h: 무리를 전멸시키면 아이템 1
        ld   b,001h                     ; 6963  아이템 1 = 이동 속도
        jr   z,L_697E                   ; 6965  0번 무리 검사로
        cp   00eh                       ; 6967  타입 0Eh: 무리를 전멸시키면 아이템 4
        ld   b,004h                     ; 6969  아이템 4 = 사격 단계
        jr   z,L_697E                   ; 696B  타입 01h와 같은 처리
        cp   01ah                       ; 696D  타입 1Ah: 4마리마다 아이템 1
        jr   nz,L_698D                  ; 696F  그 밖의 타입은 +15h로 정한다
        ld   hl,g_type1a_kill_count     ; 6971  타입 1Ah의 격파 수
        inc  (hl)                       ; 6974  격파 수 증가
        ld   a,(hl)                     ; 6975
        and  003h                       ; 6976  4의 배수가 아니면 아이템 없음
        jr   nz,obj_turn_into_explosion ; 6978
        ld   a,001h                     ; 697A  아이템 1
        jr   L_6994                     ; 697C  아이템 생성으로

; 무리(타입 01h, 0Eh) 처리. +15h는 무리 번호(0~3)인데 0번 무리만 센다.
; 자동 출현 코드는 g_group_left의 4칸에 수를 나누어 적지만, 1~3번 칸을 읽는 코드는 찾지 못했다.
; 그래서 전멸 보상은 네 무리에 한 번꼴로만 가능하다. 화면 밖으로 나간 적은 수에서 빠지지 않는다.
L_697E:
        ld   hl,g_group_left            ; 697E  0번 무리의 남은 수
        ld   a,(ix+015h)                ; 6981  +15h: 무리 번호
        and  a                          ; 6984  0번 무리인가
        jr   nz,obj_turn_into_explosion ; 6985  1~3번 무리면 아이템 없이 폭발
        dec  (hl)                       ; 6987  남은 수 감소
        jr   nz,obj_turn_into_explosion ; 6988  아직 남은 적이 있으면 폭발만
        ld   a,b                        ; 698A  전멸: 위에서 정한 아이템 번호
        jr   L_6994                     ; 698B  아이템 생성으로

; 보통 타입: +15h의 하위 4비트가 아이템 번호이고 0이면 아이템이 없다.
L_698D:
        ld   a,(ix+015h)                ; 698D  +15h: 생성할 때 받은 인자
        and  00fh                       ; 6990  하위 4비트 = 아이템 번호
        jr   z,obj_turn_into_explosion  ; 6992  0이면 폭발만
L_6994:
        ld   d,(ix+005h)                ; 6994  아이템을 놓을 X는 D에, Y는 E에
        ld   e,(ix+003h)                ; 6997
        call item_spawn                 ; 699A  아이템 A를 그 자리에 만든다(한도에 걸리면 점수 표시). 이어서 폭발로

; ---- obj_turn_into_explosion   699Dh  (파일 0299Dh)
; 객체를 폭발(타입 2Ch)로 바꾼다. 스프라이트를 모두 반납한 뒤 2장을 다시 예약하고 아래로 이어진다.
; 입력: IX. 파괴: AF, B, DE, HL. 호출: enemyA_on_hit, objA_upd_3A, 뱅크 3 AF6Eh(타입 1Bh 미만을 모두 폭발).
; 주의: 원래 스프라이트가 1장이던 객체라면 둘째 항목(+26h)은 이번에 배정받은 칸이 아니다.
obj_turn_into_explosion:
        call obj_free                   ; 699D  칸을 비우고 스프라이트 항목 반납
        ld   (ix+000h),02ch             ; 69A0  타입 2Ch = 폭발
        ld   (ix+001h),000h             ; 69A4  +01h: 단계 0
        ld   (ix+020h),002h             ; 69A8  +20h: 스프라이트 2장
        ld   (ix+025h),00ah             ; 69AC  +25h: 첫째 스프라이트의 색
        ld   (ix+02ah),04ch             ; 69B0  +2Ah: 둘째 스프라이트의 색 (bit6 = CC, 앞 스프라이트와 색을 섞음)
        push ix                         ; 69B4
        pop  hl                         ; 69B6
        ld   a,l                        ; 69B7
        add  a,021h                     ; 69B8  +21h: 첫 항목의 속성표 위치
        ld   l,a                        ; 69BA
        ld   b,002h                     ; 69BB  스프라이트 2장
L_69BD:
        ld   a,(hl)                     ; 69BD  속성표 안의 위치 (g_sprite_attrs_enemyA 기준)
        ld   de,g_sprite_attrs_enemyA   ; 69BE  객체 A 몫의 속성 버퍼
        add  a,e                        ; 69C1
        ld   e,a                        ; 69C2
        ld   a,0e1h                     ; 69C3  Y = E1h: 사용 중이지만 화면 밖
        ld   (de),a                     ; 69C5  방금 반납한 항목을 다시 예약
        ld   a,l                        ; 69C6
        add  a,005h                     ; 69C7  스프라이트 항목 간격 5바이트
        ld   l,a                        ; 69C9
        djnz L_69BD                     ; 69CA  두 항목 모두 예약할 때까지

; ---- objA_init_2C   69CCh  (파일 029CCh)
; 폭발(타입 2Ch)의 초기화. 모양 47h부터 3틱 간격으로 시작하고 폭발음을 낸다. 화면에는 소용돌이처럼 보인다.
; 입력: IX. 파괴: AF, B. 699Dh에서 이어지거나, 타입 2Ch를 직접 만들 때 초기화 표에서 온다.
objA_init_2C:
        ld   (ix+006h),000h             ; 69CC  +06h: 이동하지 않음
        ld   (ix+010h),047h             ; 69D0  +10h: 첫 모양 47h (bit7 = 0이면 다시 그림)
        ld   (ix+011h),003h             ; 69D4  +11h: 다음 모양까지 3틱
        ld   (ix+074h),003h             ; 69D8  +74h: 판정 없음
        ld   a,(ix+062h)                ; 69DC  +62h: 일괄 파괴로 터진 표시
        and  a                          ; 69DF  0이면 보통 격파
        ld   b,012h                     ; 69E0  보통 폭발음 12h
        jr   z,L_69EA                   ; 69E2
        ld   b,022h                     ; 69E4  일괄 파괴 폭발음 22h
        ld   (ix+062h),000h             ; 69E6  표시를 지운다
L_69EA:
        ld   a,(g_D400)                 ; 69EA  진행 중인 보스 번호
        and  a                          ; 69ED
        ld   a,b                        ; 69EE
        call z,sound_request            ; 69EF  보스전이 아닐 때만 소리를 낸다
        ret                             ; 69F2

; ---- obj_apply_damage   69F3h  (파일 029F3h)
; 피격 플래그를 읽어 지우고 체력에서 피해를 뺀다. 출력: carry = 1이면 격파. 파괴: AF, B
; 피해: bit0 = 1, bit1 = 2, bit3 = 3. bit2(플레이어와 접촉)는 피해가 없다.
; 격파 판정은 남은 체력이 0, -1, -2일 때다. 무기 하나는 플래그 하나만 쓰므로 평소 피해는 3 이하이다.
; 호출: enemyA_on_hit, 뱅크 3 AE2Ch·AE5Ah(보스와 보스 쪽 객체).
obj_apply_damage:
        ld   a,(ix+013h)                ; 69F3  +13h: 피격 플래그
        ld   (ix+013h),000h             ; 69F6  읽었으니 지운다
        ld   b,(ix+012h)                ; 69FA  +12h: 체력
        bit  0,a                        ; 69FD  bit0: 피해 1
        jr   z,L_6A02                   ; 69FF
        dec  b                          ; 6A01
L_6A02:
        bit  1,a                        ; 6A02  bit1: 피해 2
        jr   z,L_6A08                   ; 6A04
        dec  b                          ; 6A06  2 감소
        dec  b                          ; 6A07
L_6A08:
        bit  3,a                        ; 6A08  bit3: 피해 3
        jr   z,L_6A0F                   ; 6A0A
        dec  b                          ; 6A0C  3 감소
        dec  b                          ; 6A0D
        dec  b                          ; 6A0E
L_6A0F:
        ld   (ix+012h),b                ; 6A0F  남은 체력 저장
        ld   a,b                        ; 6A12  A = 남은 체력
        inc  a                          ; 6A13  +2를 해서 -2~0을 0~2로 옮긴다
        inc  a                          ; 6A14
        cp   003h                       ; 6A15  carry = 남은 체력이 -2~0 (격파)
        ret                             ; 6A17

; ---- tbl_score_by_type   6A18h-6A4Dh  (파일 02A18h, 54바이트)
; 격파 점수표. 워드 27개, 색인 = 타입(00h~1Ah). enemyA_on_hit가 읽어 add_score에 넘긴다.
; 이진값이다. 가장 큰 값은 1Ah의 15, 08h와 15h는 0점이다. 타입 1Bh 이상은 표를 쓰지 않는다.
tbl_score_by_type:
        dw 0                            ; 6A18  타입 00h (없음)
        dw 1                            ; 6A1A  객체 A 01h(날개 달린 작은 괴물): 100점
        dw 1                            ; 6A1C  객체 A 02h(괴물 얼굴): 100점
        dw 2                            ; 6A1E  객체 A 03h(뿔 난 머리): 200점
        dw 10                           ; 6A20  객체 A 04h(붉은 뿔 악마): 1000점
        dw 2                            ; 6A22  객체 A 05h(붉은 뿔 머리): 200점
        dw 2                            ; 6A24  객체 A 06h(웃는 둥근 머리): 200점
        dw 1                            ; 6A26  객체 A 07h(웅크린 괴물): 100점
        dw 0                            ; 6A28  객체 A 08h: 0점
        dw 1                            ; 6A2A  객체 A 09h(작은 도깨비): 100점
        dw 2                            ; 6A2C  객체 A 0Ah(눈알 머리): 200점
        dw 2                            ; 6A2E  객체 A 0Bh(눈알 몸통): 200점
        dw 1                            ; 6A30  객체 A 0Ch(이빨 난 네모 얼굴): 100점
        dw 1                            ; 6A32  객체 A 0Dh(납작한 것): 100점
        dw 1                            ; 6A34  객체 A 0Eh(방울 모양 괴물): 100점
        dw 10                           ; 6A36  객체 A 0Fh(큰 도약 괴물): 1000점
        dw 2                            ; 6A38  객체 A 10h(땅속 머리): 200점
        dw 2                            ; 6A3A  객체 A 11h(미로 배회형): 200점
        dw 1                            ; 6A3C  객체 A 12h(날벌레): 100점
        dw 1                            ; 6A3E  객체 A 13h(해골): 100점
        dw 3                            ; 6A40  객체 A 14h(세 갈래 회전체): 300점
        dw 0                            ; 6A42  객체 A 15h(회색 바위): 0점
        dw 2                            ; 6A44  객체 A 16h: 200점
        dw 2                            ; 6A46  객체 A 17h(천을 쓴 형상): 200점
        dw 5                            ; 6A48  객체 A 18h(붉은 병사): 500점
        dw 10                           ; 6A4A  객체 A 19h(해골 병사): 1000점
        dw 15                           ; 6A4C  객체 A 1Ah(마른 인간형): 1500점

; ---- objA_upd_2C   6A4Eh  (파일 02A4Eh)
; 폭발(타입 2Ch)의 갱신. 모양 47h~4Ah를 차례로 보여 준 뒤 객체를 해제한다. 화면에는 소용돌이처럼 보인다.
; 입력: IX. 파괴: AF (해제할 때는 B, DE, HL도).
objA_upd_2C:
        dec  (ix+011h)                  ; 6A4E  +11h: 다음 모양까지 남은 틱
        ret  nz                         ; 6A51
        ld   a,(ix+001h)                ; 6A52  +01h: 지금까지 바꾼 횟수
        cp   003h                       ; 6A55
        jp   nc,obj_free                ; 6A57  세 번 바꾼 뒤면 끝: 객체 해제
        res  7,(ix+010h)                ; 6A5A  bit7(반영 완료)을 끄고
        inc  (ix+010h)                  ; 6A5E  다음 모양 번호로
        ld   a,(g_D400)                 ; 6A61  보스전인가
        and  a                          ; 6A64
        ld   a,003h                     ; 6A65  평소: 3틱 간격
        jr   z,L_6A6B                   ; 6A67
        ld   a,00ch                     ; 6A69  보스전: 12틱 간격으로 천천히
L_6A6B:
        ld   (ix+011h),a                ; 6A6B  다음 모양까지의 틱
        inc  (ix+001h)                  ; 6A6E  바꾼 횟수 증가
        ret                             ; 6A71

; ---- obj_free_if_offscreen   6A72h  (파일 02A72h)
; 화면 밖으로 나간 객체를 해제한다. 조건: Y >= E3h, X >= F8h, X < 07h 가운데 하나.
; 입력: IX. 조건에 맞으면 아래 obj_free로 이어진다.
obj_free_if_offscreen:
        ld   a,(ix+003h)                ; 6A72  +03h: 객체 Y
        cp   0e3h                       ; 6A75  아래쪽 경계
        jr   nc,obj_free                ; 6A77  아래로 나감 (위로 나가 값이 돌아간 경우 포함)
        ld   a,(ix+005h)                ; 6A79  +05h: 객체 X
        cp   0f8h                       ; 6A7C  오른쪽 경계
        jr   nc,obj_free                ; 6A7E  오른쪽 끝
        cp   007h                       ; 6A80  왼쪽 경계
        ret  nc                         ; 6A82  7 이상이면 화면 안. 미만이면 해제로 이어짐

; ---- obj_free   6A83h  (파일 02A83h)
; 객체 A 하나(IX)를 해제한다. HL = IX로 두고 아래로 이어진다. 파괴: AF, B, DE, HL
obj_free:
        push ix                         ; 6A83
        pop  hl                         ; 6A85

; ---- obj_free_hl   6A86h  (파일 02A86h)
; 객체 A 하나(HL = 칸의 시작)를 비우고 잡고 있던 스프라이트 항목을 모두 반납한다.
; 파괴: AF, B, DE, HL. 직접 호출: 뱅크 3 AF85h(객체 A 전부 해제).
obj_free_hl:
        ld   (hl),000h                  ; 6A86  타입 0 = 빈 칸
        set  5,l                        ; 6A88  칸 시작이 00h/80h이므로 L의 bit5를 켜면 +20h(스프라이트 수)
        ld   a,(hl)                     ; 6A8A
        and  a                          ; 6A8B
        ret  z                          ; 6A8C  스프라이트가 없는 타입
        ld   b,a                        ; 6A8D  반납할 항목 수
        inc  l                          ; 6A8E  +21h: 첫 항목의 속성표 위치
L_6A8F:
        ld   a,(hl)                     ; 6A8F
        ld   de,g_sprite_attrs_enemyA   ; 6A90  객체 A 몫의 속성 버퍼
        add  a,e                        ; 6A93
        ld   e,a                        ; 6A94
        ld   a,0e0h                     ; 6A95  Y = E0h: 비어 있는 항목 표시 (화면 밖)
        ld   (de),a                     ; 6A97  스프라이트 항목 반납
        ld   a,l                        ; 6A98
        add  a,005h                     ; 6A99  다음 스프라이트 항목 (5바이트 간격)
        ld   l,a                        ; 6A9B
        djnz L_6A8F                     ; 6A9C  모든 항목을 반납할 때까지
        ret                             ; 6A9E

; ---- obj_update_colors   6A9Fh  (파일 02A9Fh)
; 점멸 표시에 맞춰 스프라이트 색을 지우거나 타입의 원래 색으로 되돌린다. 입력: IX. 파괴: AF, B, DE, HL
; +14h = 0이면 색을 모두 0으로 써서 숨긴다. +14h가 0이 아니고 첫 색이 0이면 원래 색을 다시 쓴다.
obj_update_colors:
        ld   a,(ix+014h)                ; 6A9F  +14h: 0 = 이번 틱에는 숨김
        and  a                          ; 6AA2
        ld   de,tbl_colors_blink        ; 6AA3  0이 12개인 색 목록
        jp   z,obj_write_sprite_colors  ; 6AA6  숨길 때: 색 0을 쓰고 끝
        ld   a,(ix+025h)                ; 6AA9  +25h: 첫 스프라이트의 색
        and  07fh                       ; 6AAC  bit7(색표 반영 완료)은 빼고 본다
        ret  nz                         ; 6AAE  색이 남아 있으면 그대로
        ld   de,tbl_obj_a_colors        ; 6AAF  타입별 색 목록 포인터 표
        jp   obj_set_colors             ; 6AB2  타입의 원래 색으로 되돌린다

; ---- tbl_colors_blink   6AB5h-6AC0h  (파일 02AB5h, 12바이트)
; 숨길 때 쓰는 색 목록. 0이 12개로 스프라이트 최대 수(12장)와 같다. obj_update_colors가 읽는다.
tbl_colors_blink:
        db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h  ; 6AB5

; ---- obj_screen_clear_convert   6AC1h  (파일 02AC1h)
; 적 일괄 파괴: 보이는 일반 적을 플레이어 반대쪽으로 흩어지는 객체(타입 3Ah)로 바꾼다.
; 입력: IX. 파괴: AF, B, DE, HL. 호출: 682Dh(g_screen_clear_now가 0이 아닌 틱).
; 보스전 중이거나, 타입 1Bh 이상이거나, 점멸로 숨은 객체는 바꾸지 않는다.
; 스프라이트 수가 0인 타입(08h)이면 아래 루프가 256번 돌게 되지만, 08h를 만드는 코드는 찾지 못했다.
obj_screen_clear_convert:
        ld   a,(g_D400)                 ; 6AC1  진행 중인 보스 번호
        and  a                          ; 6AC4
        ret  nz                         ; 6AC5  보스전이면 하지 않음
        ld   a,(ix+000h)                ; 6AC6
        cp   01bh                       ; 6AC9  일반 적은 타입 1Bh 미만
        ret  nc                         ; 6ACB  보스·폭발·점수 표시 등은 제외
        ld   a,(ix+014h)                ; 6ACC  +14h: 0 = 지금 숨어 있음
        and  a                          ; 6ACF
        ret  z                          ; 6AD0
        push ix                         ; 6AD1
        pop  hl                         ; 6AD3
        ld   a,l                        ; 6AD4
        add  a,024h                     ; 6AD5  +24h: 첫 스프라이트의 패턴 번호
        ld   l,a                        ; 6AD7
        ld   e,(ix+000h)                ; 6AD8  타입 번호를 하위 바이트로
        ld   d,0cfh                     ; 6ADB  CF00h + 타입 = g_type_sprite_base의 항목
        ld   a,(de)                     ; 6ADD  A = 이 타입의 패턴 시작 번호
        ld   b,(ix+020h)                ; 6ADE  +20h: 스프라이트 수
L_6AE1:
        push af                         ; 6AE1
        add  a,(hl)                     ; 6AE2  상대 번호에 시작 번호를 더해 둔다 (타입이 바뀌므로)
        ld   (hl),a                     ; 6AE3
        pop  af                         ; 6AE4
        ld   de,00005h                  ; 6AE5  다음 스프라이트 항목
        add  hl,de                      ; 6AE8
        djnz L_6AE1                     ; 6AE9  모든 스프라이트를 바꿀 때까지
        ld   (ix+000h),03ah             ; 6AEB  타입 3Ah = 흩어지는 중
        ld   (ix+006h),001h             ; 6AEF  +06h: 속도 사용
        ld   (ix+00bh),000h             ; 6AF3  +0Bh: 가속 없음
        ld   (ix+011h),00ah             ; 6AF7  +11h: 10틱 뒤 폭발
        ld   a,0f0h                     ; 6AFB  속력 F0h (F0h 이상이면 g_rank를 더하지 않는다)
        call calc_aimed_velocity_with_speed; 6AFD  플레이어를 향한 속도: DE = X, HL = Y
        call neg_de                     ; 6B00  X 방향을 뒤집는다
        call set_vx                     ; 6B03  +09h/0Ah: X 속도 저장
        ex   de,hl                      ; 6B06  DE = Y 속도
        call neg_de                     ; 6B07  Y 방향도 뒤집는다
        jp   set_vy                     ; 6B0A  +07h/08h: Y 속도 저장

; ---- objA_upd_3A   6B0Dh  (파일 02B0Dh)
; 타입 3Ah(일괄 파괴로 흩어지는 적)의 갱신. 10틱 뒤 폭발로 바뀐다. 입력: IX
objA_upd_3A:
        dec  (ix+011h)                  ; 6B0D  +11h: 폭발까지 남은 틱
        ret  nz                         ; 6B10
        ld   (ix+062h),001h             ; 6B11  +62h = 1: 일괄 파괴용 폭발음(22h)을 쓰게 한다
        jp   obj_turn_into_explosion    ; 6B15  폭발로 바꾼다

; ---- enemy_shot_apply_shapes   6B18h  (파일 02B18h)
; 적 탄 8칸의 모양을 반영한다. 아래 enemyA_apply_shapes와 루프를 같이 쓴다. 호출: 뱅크 0 5C8Ah, 5CCFh.
enemy_shot_apply_shapes:
        ld   hl,g_enemy_shots           ; 6B18
        ld   b,008h                     ; 6B1B  적 탄 8칸
        jr   L_6B24                     ; 6B1D  공용 루프로

; ---- enemyA_apply_shapes   6B1Fh  (파일 02B1Fh)
; 객체 A 10칸 가운데 살아 있는 칸마다 sprite_shape_apply를 부른다. 파괴: AF, BC, DE, HL
; 호출: 뱅크 0 5C90h·5CC6h, 뱅크 6 AF86h(엔딩).
enemyA_apply_shapes:
        ld   hl,g_enemyA                ; 6B1F
        ld   b,00ah                     ; 6B22  객체 A 10칸
L_6B24:
        push bc                         ; 6B24
        push hl                         ; 6B25
        ld   a,(hl)                     ; 6B26  타입 0 = 빈 칸
        and  a                          ; 6B27
        call nz,sprite_shape_apply      ; 6B28  모양이 바뀐 객체의 스프라이트 배치를 채운다
        pop  hl                         ; 6B2B
        pop  bc                         ; 6B2C
        ld   de,00080h                  ; 6B2D  적 탄도 객체 A도 칸 간격은 80h
        add  hl,de                      ; 6B30
        djnz L_6B24                     ; 6B31  다음 칸
        ret                             ; 6B33

; ---- sprite_shape_apply   6B34h  (파일 02B34h)
; 객체의 모양 번호(+10h)에 맞춰 스프라이트마다 {Y 차이, X 차이, 패턴 번호}를 채운다.
; 입력: HL = 칸의 시작. 파괴: AF, BC, DE, HL과 HL'. 8000h 창은 뱅크 2여야 한다(모양 표가 뱅크 2에 있다).
; +10h의 bit7은 반영 완료 표시라서, 새 모양 번호를 쓰면 bit7이 꺼져 다음에 다시 반영된다.
; 스프라이트 항목 5바이트: +0 속성표 위치, +1 dy, +2 dx, +3 패턴, +4 색. 첫 항목은 객체 +21h.
; 모양 자료의 첫 바이트가 80h~83h면 정해진 배치에 패턴 번호만, 그 밖의 값이면 3바이트씩 직접 적혀 있다.
sprite_shape_apply:
        ld   a,l                        ; 6B34  +10h = 모양 번호, bit7 = 이미 반영함
        add  a,010h                     ; 6B35
        ld   l,a                        ; 6B37
        ld   a,(hl)                     ; 6B38
        bit  7,a                        ; 6B39
        ret  nz                         ; 6B3B  이미 반영했으면 할 일이 없다
        set  7,(hl)                     ; 6B3C  반영 완료 표시
        ld   de,b02_data_9407           ; 6B3E  뱅크 2의 모양 포인터 표 (모양 번호는 1부터)
        push hl                         ; 6B41
        call read_word_table_de         ; 6B42  DE = 모양 자료 주소
        pop  hl                         ; 6B45
        ld   a,l                        ; 6B46
        add  a,010h                     ; 6B47  +20h: 스프라이트 수
        ld   l,a                        ; 6B49
        ld   b,(hl)                     ; 6B4A
        ld   a,b                        ; 6B4B
        and  a                          ; 6B4C
        ret  z                          ; 6B4D  스프라이트가 없으면 끝
        inc  l                          ; 6B4E  +22h: 첫 항목의 dy
        inc  l                          ; 6B4F
        ld   a,(de)                     ; 6B50  첫 바이트 = 배치 형식
        cp   080h                       ; 6B51  80h: 16x32 배치
        jr   z,L_6B83                   ; 6B53
        cp   081h                       ; 6B55  81h: 16x16 배치
        jr   z,L_6B7D                   ; 6B57
        cp   082h                       ; 6B59  82h: 32x32 배치
        jr   z,L_6B77                   ; 6B5B
        cp   083h                       ; 6B5D  83h: 32x48 배치
        jr   z,L_6B71                   ; 6B5F
        ld   c,0ffh                     ; 6B61  ldi가 BC를 줄여도 B가 바뀌지 않게 C를 크게 둔다
        inc  de                         ; 6B63  형식 바이트를 건너뛴다

; 직접 지정 형식: 스프라이트마다 dy, dx, 패턴 3바이트를 그대로 복사한다.
L_6B64:
        ex   de,hl                      ; 6B64  HL = 모양 자료, DE = 객체 항목
        ldi                             ; 6B65  dy (Y 차이)
        ldi                             ; 6B67  dx (X 차이)
        ldi                             ; 6B69  패턴 번호
        ex   de,hl                      ; 6B6B
        inc  l                          ; 6B6C  색과 다음 항목의 속성표 위치는 건너뛴다
        inc  l                          ; 6B6D
        djnz L_6B64                     ; 6B6E  스프라이트 수만큼
        ret                             ; 6B70

; 정해진 배치의 {dy, dx} 표를 HL'에 고른다.
L_6B71:
        exx                             ; 6B71
        ld   hl,spr_preset_83_32x48     ; 6B72  형식 83h: 12장
        jr   L_6B87                     ; 6B75  배치 채우기로
L_6B77:
        exx                             ; 6B77
        ld   hl,spr_preset_82_32x32     ; 6B78  형식 82h: 8장
        jr   L_6B87                     ; 6B7B  배치 채우기로
L_6B7D:
        exx                             ; 6B7D
        ld   hl,spr_preset_81_16x16     ; 6B7E  형식 81h: 2장
        jr   L_6B87                     ; 6B81  배치 채우기로
L_6B83:
        exx                             ; 6B83
        ld   hl,spr_preset_80_16x32     ; 6B84  형식 80h: 4장

; 배치 표(HL')의 dy, dx와 모양 자료(DE)의 패턴 번호를 합쳐 항목을 채운다. 반복 수는 객체의 +20h이다.
L_6B87:
        exx                             ; 6B87  원래 레지스터로 돌아온다
L_6B88:
        exx                             ; 6B88
        ld   a,(hl)                     ; 6B89  표에서 dy
        inc  hl                         ; 6B8A
        exx                             ; 6B8B
        ld   (hl),a                     ; 6B8C  항목 +1: dy
        inc  l                          ; 6B8D
        exx                             ; 6B8E
        ld   a,(hl)                     ; 6B8F  표에서 dx
        inc  hl                         ; 6B90
        exx                             ; 6B91
        ld   (hl),a                     ; 6B92  항목 +2: dx
        inc  l                          ; 6B93
        inc  de                         ; 6B94  첫 바이트(형식) 다음부터 패턴 번호
        ld   a,(de)                     ; 6B95
        ld   (hl),a                     ; 6B96  항목 +3: 패턴 번호
        inc  l                          ; 6B97  색과 속성표 위치를 지나 다음 dy로
        inc  l                          ; 6B98
        inc  l                          ; 6B99
        djnz L_6B88                     ; 6B9A  스프라이트 수만큼
        ret                             ; 6B9C

; ---- spr_preset_80_16x32   6B9Dh-6BD0h  (파일 02B9Dh, 52바이트)
; 정해진 배치 네 가지의 {dy, dx} 표. sprite_shape_apply가 형식 80h~83h에서 읽는다.
; 16x16 스프라이트를 같은 자리에 두 장씩 겹쳐 색을 늘리므로 같은 쌍이 두 번씩 나온다.
; 80h: 4장(16x32), 81h: 2장(16x16), 82h: 8장(32x32), 83h: 12장(32x48). 기준점은 아래쪽 가운데이다.
spr_preset_80_16x32:
        db 0E1h,0F8h,0E1h,0F8h,0F1h,0F8h,0F1h,0F8h          ; 6B9D
spr_preset_81_16x16:
        db 0F1h,0F8h,0F1h,0F8h          ; 6BA5
spr_preset_82_32x32:
        db 0E1h,0F0h,0E1h,0F0h,0F1h,0F0h,0F1h,0F0h          ; 6BA9
        db 0E1h,00h,0E1h,00h,0F1h,00h,0F1h,00h  ; 6BB1
spr_preset_83_32x48:
        db 0D1h,0F0h,0D1h,0F0h,0E1h,0F0h,0E1h,0F0h          ; 6BB9
        db 0F1h,0F0h,0F1h,0F0h,0D1h,00h,0D1h,00h            ; 6BC1
        db 0E1h,00h,0E1h,00h,0F1h,00h,0F1h,00h  ; 6BC9

; ---- enemy_shot_sprites_to_sat   6BD1h  (파일 02BD1h)
; 적 탄 8칸을 스프라이트 속성·색 버퍼에 쓴다. 패턴 번호를 그대로 쓰도록 C = 0으로 둔다.
; 아래 enemyA_sprites_to_sat와 루프를 같이 쓴다. 호출: 뱅크 0 5C8Dh, 5CD2h.
enemy_shot_sprites_to_sat:
        ld   hl,g_enemy_shots           ; 6BD1
        ld   b,008h                     ; 6BD4  적 탄 8칸
        ld   c,000h                     ; 6BD6  0 = 타입별 패턴 시작 번호를 더하지 않음
        jr   L_6BE1                     ; 6BD8  공용 루프로

; ---- enemyA_sprites_to_sat   6BDAh  (파일 02BDAh)
; 객체 A 10칸을 스프라이트 속성·색 버퍼에 쓴다. 파괴: AF, BC, DE, HL과 HL'
; 호출: 뱅크 0 5C93h·5CCCh, 뱅크 6 AF89h(엔딩).
enemyA_sprites_to_sat:
        ld   hl,g_enemyA                ; 6BDA
        ld   b,00ah                     ; 6BDD  객체 A 10칸
        ld   c,001h                     ; 6BDF  1 = 타입별 패턴 시작 번호를 더함
L_6BE1:
        push bc                         ; 6BE1
        push hl                         ; 6BE2
        ld   a,(hl)                     ; 6BE3  타입 0 = 빈 칸
        and  a                          ; 6BE4
        call nz,obj_sprites_to_sat      ; 6BE5  C를 그대로 넘긴다
        pop  hl                         ; 6BE8
        pop  bc                         ; 6BE9
        ld   de,00080h                  ; 6BEA  다음 칸
        add  hl,de                      ; 6BED
        djnz L_6BE1                     ; 6BEE  다음 칸
        ret                             ; 6BF0

; ---- obj_sprites_to_sat   6BF1h  (파일 02BF1h)
; 객체 하나의 스프라이트를 속성 버퍼(Y, X, 패턴)와 색 버퍼(16줄)에 쓴다.
; 입력: HL = 칸의 시작, C = 0이면 패턴 시작 번호 없음. g_scratch에 패턴 시작 번호를 둔다.
; 색이 0인 스프라이트는 Y = E1h로 숨긴다. 색 버퍼는 색이 바뀌었을 때만(색 바이트의 bit7 = 0) 다시 쓴다.
obj_sprites_to_sat:
        ld   a,c                        ; 6BF1  항목은 +21h부터 5바이트씩: 속성표 위치, dy, dx, 패턴, 색
        and  a                          ; 6BF2
        jr   z,L_6BFD                   ; 6BF3  적 탄이면 시작 번호 0
        ld   a,(hl)                     ; 6BF5  객체 타입
        ld   de,g_type_sprite_base      ; 6BF6
        call add_de_a                   ; 6BF9  타입별 패턴 시작 번호 표의 항목
        ld   a,(de)                     ; 6BFC
L_6BFD:
        ld   (g_scratch),a              ; 6BFD  패턴 시작 번호 보관
        push hl                         ; 6C00
        exx                             ; 6C01  HL'에 객체 주소를 둔다
        pop  hl                         ; 6C02
        inc  l                          ; 6C03  +03h: Y 좌표
        inc  l                          ; 6C04
        inc  l                          ; 6C05
        exx                             ; 6C06
        set  5,l                        ; 6C07  +20h: 스프라이트 수
        ld   b,(hl)                     ; 6C09
        ld   a,b                        ; 6C0A
        and  a                          ; 6C0B
        ret  z                          ; 6C0C  그릴 스프라이트가 없음
        inc  l                          ; 6C0D  +21h: 첫 항목

; 스프라이트 한 장씩 처리하는 루프. HL = 항목, HL' = 객체의 Y, DE = 속성 버퍼.
L_6C0E:
        push bc                         ; 6C0E
        ld   a,(hl)                     ; 6C0F  속성표 안의 위치 (4의 배수)
        ld   b,a                        ; 6C10  색 버퍼 주소 계산용으로 보관
        inc  l                          ; 6C11
        ld   de,g_sprite_attrs_enemyA   ; 6C12  객체 A와 적 탄 모두 이 주소가 기준
        add  a,e                        ; 6C15  DE = 속성 버퍼의 항목
        ld   e,a                        ; 6C16
        ld   c,0ffh                     ; 6C17
        exx                             ; 6C19
        ld   a,(hl)                     ; 6C1A  객체의 Y
        exx                             ; 6C1B
        add  a,(hl)                     ; 6C1C  dy를 더한다
        ld   (de),a                     ; 6C1D  속성 Y
        inc  l                          ; 6C1E
        inc  de                         ; 6C1F
        exx                             ; 6C20
        inc  l                          ; 6C21  +05h(X)를 읽고 다시 +03h로
        inc  l                          ; 6C22
        ld   a,(hl)                     ; 6C23  객체의 X
        dec  l                          ; 6C24
        dec  l                          ; 6C25
        exx                             ; 6C26
        add  a,(hl)                     ; 6C27  dx를 더한다
        ld   (de),a                     ; 6C28  속성 X
        inc  l                          ; 6C29
        inc  de                         ; 6C2A
        ld   a,(g_scratch)              ; 6C2B  패턴 시작 번호
        add  a,(hl)                     ; 6C2E  + 상대 패턴 번호
        ld   (de),a                     ; 6C2F  속성 패턴
        inc  l                          ; 6C30
        inc  de                         ; 6C31
        ld   a,(hl)                     ; 6C32  색 바이트
        and  a                          ; 6C33
        jr   nz,L_6C3F                  ; 6C34  색이 있으면 보인다
        dec  e                          ; 6C36  속성 Y로 되돌아간다
        dec  e                          ; 6C37
        dec  e                          ; 6C38
        ld   a,0e1h                     ; 6C39  색 0: 화면 밖 Y로 숨긴다 (E0h는 빈 항목이라 쓰지 않음)
        ld   (de),a                     ; 6C3B  속성 Y를 덮어쓴다
        inc  e                          ; 6C3C  포인터를 제자리로
        inc  e                          ; 6C3D
        inc  e                          ; 6C3E

; 색 버퍼 갱신. 가림 처리로 색 버퍼가 바뀐 뒤 2틱 동안은 색을 강제로 다시 쓴다.
L_6C3F:
        ld   a,(g_sprite_mask_timer)    ; 6C3F  가림 처리 직후인가
        and  a                          ; 6C42
        jr   z,L_6C47                   ; 6C43
        res  7,(hl)                     ; 6C45  반영 완료 표시를 꺼서 다시 쓰게 한다
L_6C47:
        bit  7,(hl)                     ; 6C47  bit7 = 색 버퍼에 이미 반영함
        jr   nz,L_6C60                  ; 6C49  색이 그대로면 색 버퍼는 건드리지 않는다
        ex   de,hl                      ; 6C4B
        ld   hl,07250h                  ; 6C4C  주소가 아니다. (7250h + 2*위치)*2 = E4A0h + 4*위치 = 색 버퍼의 그 스프라이트
        ld   a,b                        ; 6C4F  속성표 위치
        add  a,a                        ; 6C50  속성표 위치*2
        ld   c,a                        ; 6C51
        ld   b,000h                     ; 6C52
        add  hl,bc                      ; 6C54
        add  hl,hl                      ; 6C55  두 배로 해서 E4A0h + 4*위치
        ex   de,hl                      ; 6C56  DE = 색 버퍼, HL = 색 바이트
        ld   a,(hl)                     ; 6C57  bit7이 꺼진 색 값
        set  7,(hl)                     ; 6C58  반영 완료 표시
        ld   b,010h                     ; 6C5A  스프라이트 한 장은 16줄
L_6C5C:
        ld   (de),a                     ; 6C5C  모든 줄을 같은 색으로
        inc  e                          ; 6C5D
        djnz L_6C5C                     ; 6C5E  16줄을 다 쓸 때까지
L_6C60:
        pop  bc                         ; 6C60
        inc  l                          ; 6C61  다음 스프라이트 항목
        djnz L_6C0E                     ; 6C62  다음 스프라이트
        ret                             ; 6C64

; ---- object_a_alloc_deferred   6C65h  (파일 02C65h)
; 예약된 객체 A 생성 요청이 있으면 처리한다. 요청 = 타입(C4C2h), Y·X(C4C3h), 인자(C4C5h).
; g_objA_request_type에 0이 아닌 값을 쓰는 코드를 찾지 못해, 이 ROM에서는 늘 바로 돌아가는 것으로 보인다.
object_a_alloc_deferred:
        ld   a,(g_objA_request_type)    ; 6C65  요청한 타입
        or   a                          ; 6C68
        ret  z                          ; 6C69  요청 없음
        ld   c,a                        ; 6C6A  C = 타입
        ld   de,(g_objA_request_yx)     ; 6C6B  E = 요청한 Y, D = 요청한 X
        ld   a,(g_objA_request_param)   ; 6C6F
        ld   b,a                        ; 6C72  B = 생성 인자
        ld   hl,00000h                  ; 6C73
        ld   (g_objA_request_type),hl   ; 6C76  타입과 Y를 지운다
        ld   (g_objA_request_x),hl      ; 6C79  X와 인자를 지운다
        jp   object_a_alloc_with_param  ; 6C7C  요청한 객체를 만든다

; ---- object_a_spawners   6C7Fh  (파일 02C7Fh)
; 한 틱의 객체 A 생성 처리: 예약 요청 → 자동 출현 → 편대 목록 → 편대 슬롯 10개.
; 호출: enemyA_update_all. 파괴: AF, BC, DE, HL, IX
object_a_spawners:
        call object_a_alloc_deferred    ; 6C7F  예약 요청 (이 ROM에서는 쓰이지 않는 듯함)
        call autospawn_update           ; 6C82  시간에 따라 나오는 적을 편대 슬롯에 넣는다
        call formation_list_step        ; 6C85  스크롤 위치에 따라 나오는 편대를 슬롯에 넣는다
        ld   a,(g_formation_off)        ; 6C88  0이 아닌 값을 쓰는 코드를 찾지 못함
        and  a                          ; 6C8B
        ret  nz                         ; 6C8C
        ld   hl,g_formation_slots       ; 6C8D  편대 슬롯 배열
        ld   b,00ah                     ; 6C90  슬롯 10개
L_6C92:
        push bc                         ; 6C92
        push hl                         ; 6C93
        call formation_slot_tick        ; 6C94  타이머가 다 된 슬롯이 적 하나를 만든다
        pop  hl                         ; 6C97
        pop  bc                         ; 6C98
        ld   de,00010h                  ; 6C99  슬롯 간격 10h바이트
        add  hl,de                      ; 6C9C
        djnz L_6C92                     ; 6C9D  다음 슬롯
        ret                             ; 6C9F

; ---- formation_list_step   6CA0h  (파일 02CA0h)
; 새 타일 행이 나온 틱에 지역의 편대 목록(뱅크 9)을 읽어, 스크롤 위치가 맞는 편대를 시작한다.
; 목록은 위치 순서이며 g_formation_index가 다음 항목을 가리킨다. 보스 구역(지역 18 이상)에서는 하지 않는다.
; 빈 슬롯이 없으면 색인을 그대로 두고 끝낸다. 다음 행에서는 위치가 지났으므로 그 편대는 건너뛴다.
; 파괴: AF, BC, DE, HL, IX, AF', DE', HL', BC'. A000h 창은 뱅크 9로 바꾸었다가 뱅크 3으로 되돌린다.
formation_list_step:
        ld   a,(g_new_row_flag)         ; 6CA0  스크롤이 새 타일 행으로 넘어간 틱에만 1
        dec  a                          ; 6CA3  1이면 Z
        ret  nz                         ; 6CA4
        ld   a,(g_area)                 ; 6CA5  지역 번호
        cp   012h                       ; 6CA8  18 이상 = 보스 구역
        ret  nc                         ; 6CAA
        ex   af,af'                     ; 6CAB  지역 번호를 AF'에 보관
        ld   a,009h                     ; 6CAC  편대 목록은 뱅크 9에 있다
        call set_bank_A000              ; 6CAE  A000h 창을 뱅크 9로
        ex   af,af'                     ; 6CB1
        ld   de,tbl_formation_object_a  ; 6CB2  지역별 목록 주소표 (뱅크 9, A000h 창)
        call read_word_table_de         ; 6CB5  DE = 이 지역의 목록
        ld   a,003h                     ; 6CB8  평소의 뱅크 3으로 되돌린다
        call set_bank_A000              ; 6CBA
        ld   a,(g_formation_index)      ; 6CBD  다음에 볼 항목 번호
        ld   c,a                        ; 6CC0
        add  a,a                        ; 6CC1  항목은 3바이트: 색인*3
        add  a,c                        ; 6CC2
        call add_de_a                   ; 6CC3  DE = 목록의 현재 항목

; 항목 하나를 읽어 현재 스크롤 위치와 비교하는 루프.
L_6CC6:
        ld   a,009h                     ; 6CC6  항목은 뱅크 9에 있다
        call set_bank_A000              ; 6CC8
        call formation_read_entry       ; 6CCB  HL = 위치, g_scratch = 편대 종류, carry = 1
        exx                             ; 6CCE  뱅크를 바꾸는 동안 읽은 값을 보호
        ld   a,003h                     ; 6CCF  초기화 루틴이 있는 뱅크 3으로 되돌린다
        call set_bank_A000              ; 6CD1
        exx                             ; 6CD4
        ret  z                          ; 6CD5  종류 0 = 목록의 끝 (뱅크 전환은 플래그를 바꾸지 않는다)
        ld   bc,(g_scroll_pos)          ; 6CD6  현재 스크롤 위치 (타일 행)
        sbc  hl,bc                      ; 6CDA  carry가 1이므로 HL = 위치 - 스크롤 - 1
        jr   c,L_6CF3                   ; 6CDC  이미 지난 항목: 건너뛰고 다음 항목
        ret  nz                         ; 6CDE  아직 멀었음. 위치 = 스크롤+1일 때만 시작한다
        push de                         ; 6CDF
        call formation_find_free_slot   ; 6CE0  HL = 빈 편대 슬롯
        pop  de                         ; 6CE3
        ret  nz                         ; 6CE4  빈 슬롯이 없음: 색인을 올리지 않고 끝
        push hl                         ; 6CE5  IX = 편대 슬롯
        pop  ix                         ; 6CE6
        ld   a,(0e801h)                 ; 6CE8  항목의 셋째 바이트 (인자)
        ld   (ix+006h),a                ; 6CEB  슬롯 +06h: 인자
        push de                         ; 6CEE
        call formation_init_dispatch    ; 6CEF  편대 종류별로 슬롯을 채운다
        pop  de                         ; 6CF2
L_6CF3:
        ld   hl,g_formation_index       ; 6CF3  다음 항목 번호
        inc  (hl)                       ; 6CF6
        inc  de                         ; 6CF7  DE는 셋째 바이트에 있었으므로 다음 항목의 처음으로
        jr   L_6CC6                     ; 6CF8  같은 위치의 다음 편대도 이어서 확인

; ---- formation_read_entry   6CFAh  (파일 02CFAh)
; 편대 목록의 3바이트 항목을 읽는다. 입력: DE = 항목. 뱅크 9가 A000h 창에 있어야 한다.
; 형식: +0 위치 하위 8비트, +1 bit0 = 위치의 9번째 비트, bit1~7 = 편대 종류, +2 인자.
; 출력: 종류가 0이면 Z. 아니면 NZ, carry = 1, HL = 위치, DE = 항목+2, g_scratch = 종류, E801h = 인자. 파괴: A
formation_read_entry:
        ld   a,(de)                     ; 6CFA
        ld   l,a                        ; 6CFB  위치 하위 바이트
        inc  de                         ; 6CFC
        ld   a,(de)                     ; 6CFD
        srl  a                          ; 6CFE  종류 = 둘째 바이트 >> 1
        ret  z                          ; 6D00  종류 0 = 끝
        ld   (g_scratch),a              ; 6D01  편대 종류 (1~16)
        ld   a,(de)                     ; 6D04  둘째 바이트를 다시 읽는다
        and  001h                       ; 6D05  위치의 9번째 비트
        ld   h,a                        ; 6D07
        inc  de                         ; 6D08
        ld   a,(de)                     ; 6D09
        ld   (0e801h),a                 ; 6D0A  인자
        scf                             ; 6D0D  carry를 켜고
        sbc  a,a                        ; 6D0E  A = FFh: NZ이면서 carry = 1로 돌아간다
        ret                             ; 6D0F

; ---- formation_find_free_slot   6D10h  (파일 02D10h)
; 빈 편대 슬롯을 찾는다. 출력: 있으면 Z와 HL = 슬롯, 없으면 NZ. 파괴: A, B, DE, HL
; 호출: 6CE0h, 자동 출현(7298h), 뱅크 2 9ABDh.
formation_find_free_slot:
        ld   hl,g_formation_slots       ; 6D10  편대 슬롯 10개, 간격 10h바이트
        ld   de,00010h                  ; 6D13
        ld   b,00ah                     ; 6D16
        xor  a                          ; 6D18  0과 비교하려고 A = 0
L_6D19:
        cp   (hl)                       ; 6D19  +00h(남은 수)가 0이면 빈 슬롯
        ret  z                          ; 6D1A  Z = 찾음
        add  hl,de                      ; 6D1B
        djnz L_6D19                     ; 6D1C  다 찾아도 없으면 마지막 비교의 NZ가 남는다
        ret                             ; 6D1E

; ---- formation_init_dispatch   6D1Fh  (파일 02D1Fh)
; 편대 종류별 초기화 루틴으로 분기한다. 입력: IX = 편대 슬롯, g_scratch = 종류(1~16), IX+06h = 인자.
formation_init_dispatch:
        ld   a,(g_scratch)              ; 6D1F  편대 종류
        dec  a                          ; 6D22  표는 종류 1부터 시작한다
        call jump_inline_table          ; 6D23  바로 뒤의 주소표로 분기

; ---- formation_init_table   6D26h-6D45h  (파일 02D26h, 32바이트)
; formation_init_dispatch의 주소표. 16항목, 색인 = 편대 종류-1. 앞의 6개는 뱅크 2, 나머지는 뱅크 3의 루틴이다.
; 범위 검사는 없지만 뱅크 9의 목록 18개에는 종류 1~16만 나온다.
formation_init_table:
        dw formation01_init_8_slots     ; 6D26  종류 1
        dw formation02_init             ; 6D28  종류 2
        dw formation03_init_at_player_x         ; 6D2A  종류 3: X = 플레이어의 X
        dw formation04_init             ; 6D2C  종류 4
        dw formation05_init             ; 6D2E  종류 5
        dw formation06_init             ; 6D30  종류 6
        dw formation07_init_objA0C      ; 6D32  종류 7: 타입 0Ch
        dw formation08_init_objA0D      ; 6D34  종류 8: 타입 0Dh
        dw formation09_init_objA0F      ; 6D36  [8]
        dw formation10_init_objA10_x4           ; 6D38  [9]
        dw formation11_init_objA11      ; 6D3A  [10]
        dw formation12_init_objA15      ; 6D3C  [11]
        dw formation13_init_objA17      ; 6D3E  [12]
        dw formation14_init_objA18      ; 6D40  [13]
        dw formation15_init_objA19      ; 6D42  [14]
        dw formation16_init_objA1A      ; 6D44  [15]

; ---- formation_slot_tick   6D46h  (파일 02D46h)
; 편대 슬롯 하나를 진행한다. 타이머가 다 되면 남은 수를 줄이고 적 하나를 만든다.
; 입력: HL = 슬롯. 슬롯: +0 남은 수, +1 타이머, +2 간격, +3 타입, +4 Y, +5 X, +6 인자.
; 생성에 실패해도 남은 수는 이미 줄어 있으므로 그 적은 나오지 않는다. 끝에서 object_a_alloc 쪽으로 점프한다.
formation_slot_tick:
        ld   a,(hl)                     ; 6D46
        and  a                          ; 6D47
        ret  z                          ; 6D48  남은 수 0 = 빈 슬롯
        inc  l                          ; 6D49
        dec  (hl)                       ; 6D4A  +1: 타이머 감소
        ret  nz                         ; 6D4B  아직 때가 아님
        dec  l                          ; 6D4C
        dec  (hl)                       ; 6D4D  +0: 남은 수 감소. 0이 되면 슬롯이 빈다
        inc  l                          ; 6D4E
        inc  l                          ; 6D4F
        ld   a,(hl)                     ; 6D50  +2: 생성 간격
        dec  l                          ; 6D51
        ld   (hl),a                     ; 6D52  +1: 타이머를 다시 건다
        inc  l                          ; 6D53
        inc  l                          ; 6D54
        ld   c,(hl)                     ; 6D55  C = 타입 (+3)
        inc  l                          ; 6D56
        ld   e,(hl)                     ; 6D57  E = Y 좌표 (+4)
        inc  l                          ; 6D58
        ld   d,(hl)                     ; 6D59  D = X 좌표 (+5)
        inc  l                          ; 6D5A
        ld   b,(hl)                     ; 6D5B  B = 인자 (+6)
        ld   a,b                        ; 6D5C
        and  a                          ; 6D5D
        jr   z,object_a_alloc           ; 6D5E  인자가 0이면 인자 없는 입구로 (결과는 같다)
        jr   object_a_alloc_with_param  ; 6D60

; ---- object_a_alloc   6D62h  (파일 02D62h)
; 인자 0으로 객체 A를 만드는 입구. 입력: C = 타입, E = Y, D = X. 아래로 이어진다.
object_a_alloc:
        xor  a                          ; 6D62
        ld   b,a                        ; 6D63  B = 인자 0

; ---- object_a_alloc_with_param   6D64h  (파일 02D64h)
; 객체 A를 하나 만든다: 빈 칸 찾기 → 스프라이트 항목 확보 → 필드 초기화 → 타입별 초기화.
; 입력: B = 인자(+15h), C = 타입, E = Y, D = X. 출력: g_alloc_ok = 1 성공, 0 실패.
; 파괴: AF, BC, DE, HL, IX(= 새 객체). 뱅크 2, 3, 6의 적·보스 코드가 부른다.
; 임시 변수: g_scratch 타입, E801h 좌표(Y, X), E803h 칸 주소, E805h 인자.
object_a_alloc_with_param:
        ld   a,b                        ; 6D64
        ld   (0e805h),a                 ; 6D65  인자 보관
        xor  a                          ; 6D68
        ld   (g_alloc_ok),a             ; 6D69  우선 실패로 둔다
        ld   a,c                        ; 6D6C
        ld   (g_scratch),a              ; 6D6D  타입 보관
        ld   (0e801h),de                ; 6D70  좌표 보관
        ld   hl,g_enemyA                ; 6D74
        ld   de,00080h                  ; 6D77
        ld   b,00ah                     ; 6D7A  객체 A 10칸
        xor  a                          ; 6D7C
L_6D7D:
        cp   (hl)                       ; 6D7D  타입 0 = 빈 칸
        jr   z,L_6D84                   ; 6D7E
        add  hl,de                      ; 6D80
        djnz L_6D7D                     ; 6D81
        ret                             ; 6D83  빈 칸이 없음 (g_alloc_ok = 0)

; 빈 칸을 찾은 뒤: 타입별 스프라이트 수를 읽고 0장, 1장, 2장 이상으로 나눈다.
L_6D84:
        push hl                         ; 6D84
        pop  ix                         ; 6D85  IX = 새 객체
        ld   (0e803h),hl                ; 6D87  칸 주소 보관
        ld   a,(g_scratch)              ; 6D8A  타입
        ld   hl,tbl_object_a_sprite_count; 6D8D
        call add_hl_a                   ; 6D90  스프라이트 수 표 + 타입
        ld   a,(hl)                     ; 6D93  이 타입의 스프라이트 수
        ld   (ix+020h),a                ; 6D94  +20h: 스프라이트 수
        ld   c,a                        ; 6D97  C = 앞으로 확보할 수
        and  a                          ; 6D98
        jp   z,L_6E25                   ; 6D99  0장이면 항목을 확보하지 않는다
        dec  a                          ; 6D9C
        jr   z,L_6E06                   ; 6D9D  1장이면 아무 빈 항목이나 쓴다

; 2장 이상: 속성표를 두 항목씩 묶어 훑으며 짝으로 확보한다(두 장을 겹쳐 색을 늘리므로 이웃해야 한다).
; E = 확보한 스프라이트 번호, D = 속성표 안의 위치, B = 남은 항목 수, C = 더 필요한 수.
; 버그: 짝의 첫 항목만 비어 있으면 E1h로 예약한 채 다음 짝으로 넘어가, 그 항목은 반납되지 않고 남는다.
        ld   de,00000h                  ; 6D9F
        ld   hl,g_sprite_attrs_enemyA   ; 6DA2  객체 A 몫의 첫 항목 (10번 스프라이트)
        ld   a,(g_enemyA_sat_count)     ; 6DA5  이 지역에서 객체 A가 쓸 항목 수 (모두 짝수)
        ld   b,a                        ; 6DA8
L_6DA9:
        ld   a,(hl)                     ; 6DA9
        cp   0e0h                       ; 6DAA  E0h = 빈 항목
        jr   nz,L_6DDC                  ; 6DAC  첫 항목이 사용 중: 다음 짝으로
        ld   (hl),0e1h                  ; 6DAE  E1h = 예약됨 (화면 밖)
        call obj_set_sprite_sat_slot    ; 6DB0  스프라이트 E의 속성표 위치 = D
        dec  c                          ; 6DB3  필요한 수를 모두 확보했나 (홀수일 때 마지막 한 장)
        jr   z,L_6E25                   ; 6DB4  끝났으면 초기화로
        inc  c                          ; 6DB6  아니면 되돌리고 짝의 둘째 항목을 본다
        push hl                         ; 6DB7  첫 항목 주소 보관
        inc  l                          ; 6DB8
        inc  l                          ; 6DB9
        inc  l                          ; 6DBA
        inc  l                          ; 6DBB
        ld   a,(hl)                     ; 6DBC
        cp   0e0h                       ; 6DBD  둘째 항목도 비었나
        pop  hl                         ; 6DBF
        jr   nz,L_6DDC                  ; 6DC0  사용 중이면 첫 항목은 E1h로 남겨 두고 다음 짝으로
        push bc                         ; 6DC2
        ld   b,002h                     ; 6DC3  짝의 두 항목
L_6DC5:
        ld   (hl),0e1h                  ; 6DC5  예약 (첫 항목은 다시 씀)
        call obj_set_sprite_sat_slot    ; 6DC7  속성표 위치 기록
        inc  e                          ; 6DCA  다음 스프라이트 번호
        inc  d                          ; 6DCB  속성표 위치 += 4
        inc  d                          ; 6DCC
        inc  d                          ; 6DCD
        inc  d                          ; 6DCE
        inc  l                          ; 6DCF  속성표 포인터 += 4
        inc  l                          ; 6DD0
        inc  l                          ; 6DD1
        inc  l                          ; 6DD2
        djnz L_6DC5                     ; 6DD3
        pop  bc                         ; 6DD5
        dec  c                          ; 6DD6  두 장 확보
        dec  c                          ; 6DD7
        jr   z,L_6E25                   ; 6DD8  모두 확보했으면 초기화로
        jr   L_6DE4                     ; 6DDA  다음 짝으로 (포인터는 이미 옮겼음)

; 짝 하나를 건너뛴다.
L_6DDC:
        ld   a,008h                     ; 6DDC  두 항목 = 8바이트
        add  a,l                        ; 6DDE
        ld   l,a                        ; 6DDF
        ld   a,008h                     ; 6DE0  속성표 위치도 8 증가
        add  a,d                        ; 6DE2
        ld   d,a                        ; 6DE3
L_6DE4:
        dec  b                          ; 6DE4  dec와 djnz로 남은 항목 수를 2씩 줄인다
        djnz L_6DA9                     ; 6DE5  남은 짝이 있으면 계속

; 항목이 모자라 실패: 이미 확보한 항목을 반납하고 g_alloc_ok = 0인 채 끝낸다.
        ld   a,(ix+020h)                ; 6DE7
        sub  c                          ; 6DEA  확보한 수 = 필요한 수 - 남은 수
        ret  z                          ; 6DEB  확보한 것이 없으면 그대로 끝
        ld   b,a                        ; 6DEC
        ld   de,(0e803h)                ; 6DED  만들던 객체의 칸
        ld   a,e                        ; 6DF1
        add  a,021h                     ; 6DF2  +21h: 첫 스프라이트의 속성표 위치
        ld   e,a                        ; 6DF4
L_6DF5:
        ld   hl,g_sprite_attrs_enemyA   ; 6DF5
        ld   a,(de)                     ; 6DF8  확보했던 속성표 위치
        call add_hl_a                   ; 6DF9  속성 버퍼의 항목 주소
        ld   (hl),0e0h                  ; 6DFC  빈 항목으로 되돌린다
        inc  e                          ; 6DFE  다음 스프라이트 항목 (5바이트 간격)
        inc  e                          ; 6DFF
        inc  e                          ; 6E00
        inc  e                          ; 6E01
        inc  e                          ; 6E02
        djnz L_6DF5                     ; 6E03  확보한 수만큼 반납
        ret                             ; 6E05

; 1장: 비어 있는 항목을 앞에서부터 하나 찾는다.
L_6E06:
        ld   de,00000h                  ; 6E06
        ld   hl,g_sprite_attrs_enemyA   ; 6E09
        ld   a,(g_enemyA_sat_count)     ; 6E0C  객체 A가 쓸 항목 수
        ld   b,a                        ; 6E0F
L_6E10:
        ld   a,(hl)                     ; 6E10
        cp   0e0h                       ; 6E11  E0h = 빈 항목
        jr   z,L_6E20                   ; 6E13
        inc  d                          ; 6E15  속성표 위치 += 4
        inc  d                          ; 6E16
        inc  d                          ; 6E17
        inc  d                          ; 6E18
        inc  l                          ; 6E19  속성표 포인터 += 4
        inc  l                          ; 6E1A
        inc  l                          ; 6E1B
        inc  l                          ; 6E1C
        djnz L_6E10                     ; 6E1D  다음 항목
        ret                             ; 6E1F  빈 항목이 없음: 실패
L_6E20:
        ld   (hl),0e1h                  ; 6E20  예약 (화면 밖)
        call obj_set_sprite_sat_slot    ; 6E22  스프라이트 0의 속성표 위치 기록

; 확보 성공: 공통 필드를 채운다. 여기서 정하지 않는 필드에는 앞 객체의 값이 남아 있을 수 있다.
L_6E25:
        ld   a,001h                     ; 6E25
        ld   (g_alloc_ok),a             ; 6E27  생성 성공 표시
        ld   hl,(0e803h)                ; 6E2A
        ld   a,(g_scratch)              ; 6E2D
        ld   (hl),a                     ; 6E30  +00h: 타입
        xor  a                          ; 6E31
        inc  l                          ; 6E32
        ld   (hl),a                     ; 6E33  +01h: 단계 0
        ld   de,(0e801h)                ; 6E34  E = Y, D = X (보관해 둔 좌표)
        inc  l                          ; 6E38
        ld   (hl),a                     ; 6E39  +02h: Y 소수부 0
        inc  l                          ; 6E3A
        ld   (hl),e                     ; 6E3B  +03h: Y 정수부
        inc  l                          ; 6E3C
        ld   (hl),a                     ; 6E3D  +04h: X 소수부 0
        inc  l                          ; 6E3E
        ld   (hl),d                     ; 6E3F  +05h: X 정수부
        inc  l                          ; 6E40
        ld   (hl),001h                  ; 6E41  +06h: 속도 사용
        ld   (ix+00bh),a                ; 6E43  +0Bh: 가속 사용 안 함
        ld   a,(g_scratch)              ; 6E46
        ld   hl,tbl_obj_a_health_base   ; 6E49
        call add_hl_a                   ; 6E4C  체력 표 + 타입
        ld   a,(hl)                     ; 6E4F
        ld   (ix+012h),a                ; 6E50  +12h: 체력
        ld   (ix+013h),000h             ; 6E53  +13h: 피격 플래그 없음
        ld   (ix+014h),001h             ; 6E57  +14h: 보임
        ld   a,(0e805h)                 ; 6E5B  보관해 둔 인자
        ld   (ix+015h),a                ; 6E5E  +15h: 생성 인자 (아이템 번호나 무리 번호)
        ld   a,(g_scratch)              ; 6E61
        ld   b,000h                     ; 6E64  타입 1Bh 이상은 +16h = 0
        cp   01bh                       ; 6E66  표는 타입 1Ah까지만 있다
        jr   nc,L_6E71                  ; 6E68
        ld   hl,tbl_obj_a_f16_base      ; 6E6A
        call add_hl_a                   ; 6E6D  +16h 값의 표 + 타입
        ld   b,(hl)                     ; 6E70
L_6E71:
        ld   (ix+016h),b                ; 6E71  +16h: 타입 1Bh 미만에서 읽는 코드를 찾지 못함 (용도 미확인)
        ld   de,tbl_obj_a_colors        ; 6E74
        call obj_set_colors             ; 6E77  타입의 색 목록을 적용
        ld   a,(ix+000h)                ; 6E7A
        dec  a                          ; 6E7D  표는 타입 1부터 시작한다
        call jump_inline_table          ; 6E7E  타입별 초기화 루틴으로 (끝나면 생성을 부른 곳으로 돌아감)

; ---- tbl_obj_a_init   6E81h-6EF2h  (파일 02E81h, 114바이트)
; 객체 A 생성 때 쓰는 타입별 초기화 루틴 주소표. 57항목, 색인 = 타입-1 (타입 01h~39h).
; 3Ah는 기존 객체를 바꿔서만 만들므로 없다. 2Dh와 2Eh는 루틴을 같이 쓴다. 31h~33h는 뱅크 6(엔딩)의 코드이다.
tbl_obj_a_init:
        dw objA_init_01                 ; 6E81  타입 01h
        dw objA_init_02                 ; 6E83  타입 02h
        dw objA_init_03                 ; 6E85  타입 03h
        dw objA_init_04                 ; 6E87  타입 04h
        dw objA_init_05                 ; 6E89  타입 05h
        dw objA_init_06                 ; 6E8B  타입 06h
        dw objA_init_07                 ; 6E8D  타입 07h
        dw objA_init_08                 ; 6E8F  타입 08h (바로 ret하는 루틴)
        dw objA_init_09                 ; 6E91  [8]
        dw objA_init_0A                 ; 6E93  [9]
        dw objA_init_0B                 ; 6E95  [10]
        dw objA_init_0C                 ; 6E97  [11]
        dw objA_init_0D                 ; 6E99  [12]
        dw objA_init_0E                 ; 6E9B  [13]
        dw objA_init_0F                 ; 6E9D  [14]
        dw objA_init_10                 ; 6E9F  [15]
        dw objA_init_11                 ; 6EA1  [16]
        dw objA_init_12                 ; 6EA3  [17]
        dw objA_init_13                 ; 6EA5  [18]
        dw objA_init_14                 ; 6EA7  [19]
        dw objA_init_15                 ; 6EA9  [20]
        dw objA_init_16                 ; 6EAB  [21]
        dw objA_init_17                 ; 6EAD  [22]
        dw objA_init_18                 ; 6EAF  [23]
        dw objA_init_19                 ; 6EB1  [24]
        dw objA_init_1A                 ; 6EB3  [25]
        dw objA_init_1B                 ; 6EB5  [26]
        dw objA_init_1C                 ; 6EB7  [27]
        dw objA_init_1D                 ; 6EB9  [28]
        dw objA_init_1E                 ; 6EBB  [29]
        dw objA_init_1F                 ; 6EBD  [30]
        dw objA_init_20                 ; 6EBF  [31]
        dw objA_init_21                 ; 6EC1  [32]
        dw objA_init_22                 ; 6EC3  [33]
        dw objA_init_23                 ; 6EC5  [34]
        dw objA_init_24                 ; 6EC7  [35]
        dw objA_init_25                 ; 6EC9  [36]
        dw objA_init_26                 ; 6ECB  [37]
        dw objA_init_27                 ; 6ECD  [38]
        dw objA_init_28                 ; 6ECF  [39]
        dw objA_init_29                 ; 6ED1  [40]
        dw objA_init_2A                 ; 6ED3  [41]
        dw objA_init_2B                 ; 6ED5  [42]
        dw objA_init_2C                 ; 6ED7  [43]
        dw objA_init_2D                 ; 6ED9  [44]
        dw objA_init_2D                 ; 6EDB  [45]
        dw objA_init_2F                 ; 6EDD  [46]
        dw objA_init_30                 ; 6EDF  [47]
        dw objA_init_31                 ; 6EE1  [48] 뱅크 6이 A000h에 있을 때 실행 (엔딩)
        dw objA_init_32                 ; 6EE3  [49] 뱅크 6이 A000h에 있을 때 실행 (엔딩)
        dw objA_init_33                 ; 6EE5  [50] 뱅크 6이 A000h에 있을 때 실행 (엔딩)
        dw objA_init_34                 ; 6EE7  [51]
        dw objA_init_35                 ; 6EE9  [52]
        dw objA_init_36                 ; 6EEB  [53]
        dw objA_init_37                 ; 6EED  [54]
        dw objA_init_38                 ; 6EEF  [55]
        dw objA_init_39                 ; 6EF1  [56]

; ---- obj_set_colors   6EF3h  (파일 02EF3h)
; 객체 타입의 색 목록을 찾아 아래 obj_write_sprite_colors로 이어진다.
; 입력: IX, DE = 타입별 색 목록 포인터 표(tbl_obj_a_colors). 파괴: AF, B, DE, HL
obj_set_colors:
        ld   a,(ix+000h)                ; 6EF3  +00h: 타입
        call read_word_table_de         ; 6EF6  DE = 표[타입]: 색 목록 주소

; ---- obj_write_sprite_colors   6EF9h  (파일 02EF9h)
; 색 목록(DE)을 스프라이트마다 한 바이트씩 항목의 색 칸(+25h부터 5바이트 간격)에 쓴다.
; 입력: IX, DE. 파괴: AF, B, DE, HL. 색의 bit7이 0이므로 다음 그리기 때 색 버퍼가 다시 채워진다.
obj_write_sprite_colors:
        ld   b,(ix+020h)                ; 6EF9  +20h: 스프라이트 수
        ld   a,b                        ; 6EFC
        and  a                          ; 6EFD
        ret  z                          ; 6EFE  스프라이트가 없는 타입
        push ix                         ; 6EFF
        pop  hl                         ; 6F01
        ld   a,l                        ; 6F02
        add  a,025h                     ; 6F03  +25h: 첫 스프라이트의 색
        ld   l,a                        ; 6F05
L_6F06:
        ld   a,(de)                     ; 6F06
        ld   (hl),a                     ; 6F07  bit0~3 = 색, bit6 = CC
        inc  de                         ; 6F08
        ld   a,l                        ; 6F09
        add  a,005h                     ; 6F0A  다음 항목의 색 칸
        ld   l,a                        ; 6F0C
        djnz L_6F06                     ; 6F0D  스프라이트 수만큼
        ret                             ; 6F0F

; ---- obj_set_sprite_sat_slot   6F10h  (파일 02F10h)
; 생성 중인 객체(E803h)의 스프라이트 E번 항목에 속성표 위치 D를 적는다. 파괴: AF (HL은 보존)
; 끝의 ret은 아래 6F1Fh에 있고, 그 바이트가 다음 표의 0번 항목을 겸한다.
obj_set_sprite_sat_slot:
        push hl                         ; 6F10
        ld   hl,(0e803h)                ; 6F11  생성 중인 객체의 칸
        ld   a,e                        ; 6F14
        add  a,a                        ; 6F15  A = E*5 (항목 크기)
        add  a,a                        ; 6F16
        add  a,e                        ; 6F17
        add  a,021h                     ; 6F18  +21h + 5*E: 속성표 위치 칸
        call add_hl_a                   ; 6F1A
        ld   (hl),d                     ; 6F1D  속성표 위치 기록
        pop  hl                         ; 6F1E

; ---- tbl_object_a_sprite_count   6F1Fh  (파일 02F1Fh)
; 앞 루틴의 ret이자 스프라이트 수 표의 0번 항목. 타입은 1부터이므로 0번은 읽히지 않는다.
tbl_object_a_sprite_count:
        ret                             ; 6F1F  스프라이트 수 표의 기준 주소 (+타입)

; ---- 자료   6F20h-701Dh  (파일 02F20h, 254바이트)
; 객체 A의 타입별 표 네 개. 타입이 1부터라서 각 표의 0번 자리가 앞 표의 마지막 바이트와 겹친다.
; 6F1Fh+t: 스프라이트 수, 6F58h+t: 체력(+12h의 초기값), 둘 다 t = 01h~39h.
; 6F91h+t: +16h의 초기값, t = 01h~1Ah. 6FAAh+2t: 색 목록 주소(워드), t = 01h~39h. 색 목록 표는 뱅크 3도 읽는다.
; 읽는 곳: object_a_alloc_with_param, obj_set_colors. 체력 80h는 맞아 죽지 않게 하는 큰 값으로 보인다(추정).
        db 02h,02h,02h,04h,02h,02h,02h,00h      ; 6F20  스프라이트 수: 타입 01h~08h (08h는 0장)
        db 02h,02h,02h,02h,02h,02h,04h,02h      ; 6F28  타입 09h~10h
        db 02h,02h,02h,02h,02h,02h,02h,04h      ; 6F30  타입 11h~18h
        db 04h,04h,08h,08h,08h,00h,0Ch,0Ch      ; 6F38  타입 19h~20h (1Eh는 0장, 1Fh와 20h는 12장)
        db 02h,02h,02h,04h,02h,01h,01h,01h      ; 6F40  타입 21h~28h
        db 02h,01h,01h,02h,02h,02h,01h,01h      ; 6F48  타입 29h~30h
        db 04h,02h,01h,00h,00h,00h,00h,00h      ; 6F50  타입 31h~38h
tbl_obj_a_health_base:
        db 00h                          ; 6F58  타입 39h의 스프라이트 수이자 체력 표의 0번 자리
        db 01h,01h,01h,0Ah,08h,01h,02h,80h      ; 6F59  체력: 타입 01h부터 8개
        db 01h,01h,01h,01h,01h,01h,03h,03h      ; 6F61  체력: 타입 09h부터
        db 03h,01h,01h,01h,03h,01h,01h,03h      ; 6F69  체력: 타입 11h부터
        db 07h,07h,20h,1Eh,1Eh,14h,28h,3Ch      ; 6F71  체력: 타입 19h부터
        db 80h,08h,01h,06h,04h,10h,03h,03h      ; 6F79  체력: 타입 21h부터
        db 06h,01h,02h,80h,80h,80h,80h,03h      ; 6F81  체력: 타입 29h부터
        db 80h,80h,80h,80h,80h,80h,80h,80h      ; 6F89  체력: 타입 31h부터
tbl_obj_a_f16_base:
        db 80h                          ; 6F91  타입 39h의 체력이자 다음 표의 0번 자리
        db 00h,02h,00h,00h,00h,02h,01h,00h      ; 6F92  +16h 초기값: 타입 01h부터
        db 01h,02h,02h,01h,02h,00h,01h,01h      ; 6F9A  +16h 초기값: 타입 09h부터
        db 01h,00h,01h,01h,01h,01h,01h,01h      ; 6FA2  +16h 초기값: 타입 11h부터
tbl_obj_a_colors:
        db 01h,01h                      ; 6FAA  +16h 초기값: 타입 19h, 1Ah. 색 목록 표의 0번 자리
        dw obj_colors_7028              ; 6FAC  객체 A 01h(날개 달린 작은 괴물)의 색 목록
        dw obj_colors_7028              ; 6FAE  객체 A 02h(괴물 얼굴)의 색 목록
        dw obj_colors_7028              ; 6FB0  객체 A 03h(뿔 난 머리)의 색 목록
        dw obj_colors_701E              ; 6FB2  객체 A 04h(붉은 뿔 악마)의 색 목록
        dw obj_colors_701E              ; 6FB4  객체 A 05h(붉은 뿔 머리)의 색 목록
        dw obj_colors_7028              ; 6FB6  객체 A 06h(웃는 둥근 머리)의 색 목록
        dw obj_colors_7028              ; 6FB8  객체 A 07h(웅크린 괴물)의 색 목록
        dw obj_colors_7028              ; 6FBA  객체 A 08h의 색 목록
        dw obj_colors_7028              ; 6FBC  객체 A 09h(작은 도깨비)의 색 목록
        dw obj_colors_7022              ; 6FBE  객체 A 0Ah(눈알 머리)의 색 목록
        dw obj_colors_7022              ; 6FC0  객체 A 0Bh(눈알 몸통)의 색 목록
        dw obj_colors_7028              ; 6FC2  객체 A 0Ch(이빨 난 네모 얼굴)의 색 목록
        dw obj_colors_7028              ; 6FC4  객체 A 0Dh(납작한 것)의 색 목록
        dw obj_colors_7028              ; 6FC6  객체 A 0Eh(방울 모양 괴물)의 색 목록
        dw obj_colors_7028              ; 6FC8  객체 A 0Fh(큰 도약 괴물)의 색 목록
        dw obj_colors_7028              ; 6FCA  객체 A 10h(땅속 머리)의 색 목록
        dw obj_colors_7028              ; 6FCC  객체 A 11h(미로 배회형)의 색 목록
        dw obj_colors_7022              ; 6FCE  객체 A 12h(날벌레)의 색 목록
        dw obj_colors_7028              ; 6FD0  객체 A 13h(해골)의 색 목록
        dw obj_colors_7028              ; 6FD2  객체 A 14h(세 갈래 회전체)의 색 목록
        dw obj_colors_7024              ; 6FD4  객체 A 15h(회색 바위)의 색 목록
        dw obj_colors_7028              ; 6FD6  객체 A 16h의 색 목록
        dw obj_colors_7026              ; 6FD8  객체 A 17h(천을 쓴 형상)의 색 목록
        dw obj_colors_701E              ; 6FDA  객체 A 18h(붉은 병사)의 색 목록
        dw obj_colors_7028              ; 6FDC  객체 A 19h(해골 병사)의 색 목록
        dw obj_colors_7028              ; 6FDE  객체 A 1Ah(마른 인간형)의 색 목록
        dw obj_colors_7028              ; 6FE0  객체 A 1Bh(스테이지 1 보스)의 색 목록
        dw obj_colors_7034              ; 6FE2  객체 A 1Ch(스테이지 3 보스)의 색 목록
        dw obj_colors_7028              ; 6FE4  객체 A 1Dh(스테이지 2 보스)의 색 목록
        dw obj_colors_7046              ; 6FE6  객체 A 1Eh(스테이지 4 보스)의 색 목록
        dw obj_colors_7028              ; 6FE8  객체 A 1Fh(스테이지 5 보스)의 색 목록
        dw obj_colors_7028              ; 6FEA  객체 A 20h(스테이지 6 보스)의 색 목록
        dw obj_colors_703D              ; 6FEC  객체 A 21h(불꽃)의 색 목록
        dw obj_colors_7022              ; 6FEE  객체 A 22h(단검)의 색 목록
        dw obj_colors_7028              ; 6FF0  객체 A 23h(폭탄)의 색 목록
        dw obj_colors_703F              ; 6FF2  객체 A 24h(불기둥)의 색 목록
        dw obj_colors_7022              ; 6FF4  객체 A 25h(푸른 가시)의 색 목록
        dw obj_colors_7024              ; 6FF6  객체 A 26h(회색 갈고리)의 색 목록
        dw obj_colors_7026              ; 6FF8  객체 A 27h(푸른 수리검)의 색 목록
        dw obj_colors_7026              ; 6FFA  객체 A 28h(푸른 수리검)의 색 목록
        dw obj_colors_703F              ; 6FFC  객체 A 29h(붉은 소용돌이)의 색 목록
        dw obj_colors_7043              ; 6FFE  객체 A 2Ah(지그재그 선)의 색 목록
        dw obj_colors_7043              ; 7000  객체 A 2Bh(흰 점)의 색 목록
        dw obj_colors_703D              ; 7002  객체 A 2Ch(폭발)의 색 목록
        dw obj_colors_703D              ; 7004  객체 A 2Dh(깃털)의 색 목록
        dw obj_colors_703D              ; 7006  객체 A 2Eh(깃털)의 색 목록
        dw obj_colors_7043              ; 7008  객체 A 2Fh(점수 표시)의 색 목록
        dw obj_colors_7043              ; 700A  객체 A 30h의 색 목록
        dw obj_colors_701E              ; 700C  객체 A 31h의 색 목록
        dw obj_colors_7044              ; 700E  객체 A 32h의 색 목록
        dw obj_colors_701E              ; 7010  객체 A 33h의 색 목록
        dw obj_colors_7046              ; 7012  객체 A 34h의 색 목록
        dw obj_colors_7046              ; 7014  객체 A 35h의 색 목록
        dw obj_colors_7046              ; 7016  객체 A 36h의 색 목록
        dw obj_colors_7046              ; 7018  객체 A 37h의 색 목록
        dw obj_colors_7046              ; 701A  객체 A 38h의 색 목록
        dw obj_colors_7046              ; 701C  객체 A 39h의 색 목록

; ---- obj_colors_701E   701Eh-7046h  (파일 0301Eh, 41바이트)
; 객체 A의 색 목록들. 스프라이트마다 한 바이트이고 tbl_obj_a_colors가 가리킨다.
; 하위 4비트 = 색 번호, bit6(40h) = CC(앞 스프라이트와 색을 OR). 두 장씩 겹쳐 세 가지 색을 낸다.
obj_colors_701E:
        db 0Dh,4Eh,0Dh,4Eh              ; 701E
obj_colors_7022:
        db 0Bh,4Ch                      ; 7022
obj_colors_7024:
        db 08h,4Fh                      ; 7024
obj_colors_7026:
        db 07h,4Ch                      ; 7026
obj_colors_7028:
        db 07h,4Bh,07h,4Bh,07h,4Bh,07h,4Bh,07h,4Bh,07h,4Bh  ; 7028
obj_colors_7034:
        db 07h,4Bh,07h,4Bh,07h,4Bh,07h,4Bh,0Fh  ; 7034
obj_colors_703D:
        db 0Ah,4Ch                      ; 703D
obj_colors_703F:
        db 0Ah,4Eh,0Ah,4Eh              ; 703F
obj_colors_7043:
        db 0Ch                          ; 7043
obj_colors_7044:
        db 08h,05h                      ; 7044
obj_colors_7046:
        db 00h                          ; 7046

; ---- rank_update   7047h  (파일 03047h)
; 난이도 랭크를 다시 계산한다: g_rank = min(15, g_stage_change_count + 무기별 값). 파괴: AF, C, HL
; 호출: 뱅크 0 5C75h(사망 중이 아닌 매 틱).
rank_update:
        ld   a,(g_stage_change_count)   ; 7047  스테이지를 옮길 때마다 1씩 느는 수 (최대 10)
        ld   c,a                        ; 704A
        ld   a,(g_weapon)               ; 704B  장비한 무기 번호
        ld   hl,tbl_rank_by_weapon      ; 704E
        call add_hl_a                   ; 7051  무기별 가산값
        ld   a,(hl)                     ; 7054  이 무기의 가산값
        add  a,c                        ; 7055  스테이지 쪽 값 + 무기 쪽 값
        cp   00fh                       ; 7056  상한 15
        jr   c,L_705C                   ; 7058  15 미만이면 그대로
        ld   a,00fh                     ; 705A
L_705C:
        ld   (g_rank),a                 ; 705C  적 속도와 사격 간격 등에 쓰인다
        ret                             ; 705F

; ---- tbl_rank_by_weapon   7060h-7067h  (파일 03060h, 8바이트)
; 무기 번호별 랭크 가산값 8개. rank_update가 g_weapon(0~6)으로 읽는다. 마지막 항목은 무기 번호 범위 밖이다.
tbl_rank_by_weapon:
        db 00h,02h,03h,03h,04h,04h,04h,04h      ; 7060

; ---- copy6_to_ix   7068h  (파일 03068h)
; 템플릿 6바이트(HL)를 IX가 가리키는 곳에 복사한다. 파괴: BC, DE, HL
; 편대 슬롯의 +00h~+05h(남은 수, 타이머, 간격, 타입, Y, X)를 채우는 데 쓴다. 뱅크 2와 3에서 호출.
copy6_to_ix:
        ld   bc,00006h                  ; 7068  6바이트: 인자(+06h)는 건드리지 않는다
        push ix                         ; 706B
        pop  de                         ; 706D  DE = 편대 슬롯
        ldir                            ; 706E
        ret                             ; 7070

; ---- obj_load_motion_template   7071h  (파일 03071h)
; 움직임 템플릿 11바이트(HL)를 객체의 +07h~+11h에 복사한다. 파괴: AF, BC, DE, HL
; 순서: Y 속도(2), X 속도(2), 가속 사용(1), Y 가속도(2), X 가속도(2), 모양 번호(1), 타이머(1).
; 호출: 뱅크 1 초기화 코드, 뱅크 2와 3의 타입별 초기화.
obj_load_motion_template:
        ld   bc,0000bh                  ; 7071  11바이트를 +07h~+11h에. 9번 바이트(0부터)가 모양 번호
        push ix                         ; 7074
        pop  de                         ; 7076
        ld   a,e                        ; 7077
        add  a,007h                     ; 7078  +07h: Y 속도부터
        ld   e,a                        ; 707A
        ldir                            ; 707B
        ret                             ; 707D

; ---- obj_set_hitbox_kind3   707Eh  (파일 0307Eh)
; 판정 상자를 넣되 판정 종류를 3(없음)으로 둔다. 입력과 파괴는 obj_set_hitbox와 같다. 뱅크 3에서 호출.
obj_set_hitbox_kind3:
        ld   a,003h                     ; 707E  판정 종류 3 = 판정 없음
        jr   L_7083                     ; 7080

; ---- obj_set_hitbox   7082h  (파일 03082h)
; 판정 상자 4바이트(HL)를 객체의 +70h~+73h에 넣고 판정 종류(+74h)를 0으로 둔다.
; 상자: dy, dx와 크기 두 바이트(Y쪽, X쪽 순서). 입력: IX, HL. 파괴: AF, AF', BC, DE, HL. 뱅크 2와 3에서 호출.
; 판정 종류: 0 = 플레이어와 탄 모두, 1 = 탄만, 2 = 플레이어만, 3 = 없음.
obj_set_hitbox:
        xor  a                          ; 7082  판정 종류 0 = 플레이어와 탄 모두
L_7083:
        ex   af,af'                     ; 7083  판정 종류를 AF'에 보관
        push ix                         ; 7084
        pop  de                         ; 7086
        ld   a,070h                     ; 7087  +70h: 상자 자리
        add  a,e                        ; 7089
        ld   e,a                        ; 708A
        ld   bc,00004h                  ; 708B  상자 4바이트
        ldir                            ; 708E
        ex   af,af'                     ; 7090  보관한 판정 종류
        ld   (de),a                     ; 7091  +74h: 판정 종류
        ret                             ; 7092

; ---- neg_vy   7093h  (파일 03093h)
; Y 속도(+07h/08h)의 부호를 뒤집는다. 입력: IX. 파괴: AF, DE, HL. 네 입구가 70A1h를 같이 쓴다. 뱅크 3에서 호출.
neg_vy:
        ld   a,008h                     ; 7093  Y 속도의 상위 바이트 위치
        jr   L_70A1                     ; 7095

; ---- neg_vx   7097h  (파일 03097h)
; X 속도(+09h/0Ah)의 부호를 뒤집는다. 뱅크 2와 3에서 호출.
neg_vx:
        ld   a,00ah                     ; 7097  X 속도의 상위 바이트 위치
        jr   L_70A1                     ; 7099

; ---- neg_ay   709Bh  (파일 0309Bh)
; Y 가속도(+0Ch/0Dh)의 부호를 뒤집는다. 뱅크 2와 3에서 호출.
neg_ay:
        ld   a,00dh                     ; 709B  Y 가속도의 상위 바이트 위치
        jr   L_70A1                     ; 709D

; ---- neg_ax   709Fh  (파일 0309Fh)
; X 가속도(+0Eh/0Fh)의 부호를 뒤집는다. 뱅크 1, 2, 3에서 호출.
; 70A1h부터는 공용 부분: 객체의 +(A-1), +A에 있는 워드를 부호 반전한다.
neg_ax:
        ld   a,00fh                     ; 709F  X 가속도의 상위 바이트 위치
L_70A1:
        push ix                         ; 70A1
        pop  hl                         ; 70A3
        call add_hl_a                   ; 70A4  HL = 객체 + A
        ld   d,(hl)                     ; 70A7  상위 바이트
        dec  hl                         ; 70A8
        ld   e,(hl)                     ; 70A9  하위 바이트
        call neg_de                     ; 70AA  DE의 부호를 뒤집는다
        ld   (hl),e                     ; 70AD  뒤집은 값을 다시 저장
        inc  hl                         ; 70AE
        ld   (hl),d                     ; 70AF
        ret                             ; 70B0

; ---- abs_dy_player   70B1h  (파일 030B1h)
; 플레이어와 객체의 Y 거리를 구한다. 입력: IX. 출력: A = |g_player_y - 객체 Y|. 파괴: F
abs_dy_player:
        ld   a,(g_player_y)             ; 70B1
        sub  (ix+003h)                  ; 70B4  +03h: 객체 Y
        ret  nc                         ; 70B7  플레이어가 같거나 아래쪽이면 그대로
        neg                             ; 70B8  음수면 부호를 뒤집는다
        ret                             ; 70BA

; ---- abs_dx_player   70BBh  (파일 030BBh)
; 플레이어와 객체의 X 거리를 구한다. 입력: IX. 출력: A = |g_player_x - 객체 X|. 파괴: F
abs_dx_player:
        ld   a,(g_player_x)             ; 70BB
        sub  (ix+005h)                  ; 70BE  +05h: 객체 X
        ret  nc                         ; 70C1  플레이어가 같거나 오른쪽이면 그대로
        neg                             ; 70C2  음수면 부호를 뒤집는다
        ret                             ; 70C4

; ---- neg_hl   70C5h  (파일 030C5h)
; HL = -HL. 파괴: A, HL. 호출하는 코드를 찾지 못함.
neg_hl:
        ld   a,h                        ; 70C5  비트를 모두 뒤집고
        cpl                             ; 70C6
        ld   h,a                        ; 70C7
        ld   a,l                        ; 70C8
        cpl                             ; 70C9
        ld   l,a                        ; 70CA
        inc  hl                         ; 70CB  1을 더한다 (2의 보수)
        ret                             ; 70CC

; ---- cmp_player_y   70CDh  (파일 030CDh)
; 플레이어와 객체의 Y를 비교한다. 입력: IX. 출력: carry = 플레이어가 위쪽(Y가 작음), Z = 같음. 파괴: A
cmp_player_y:
        ld   a,(g_player_y)             ; 70CD  carry = g_player_y < 객체 Y
        cp   (ix+003h)                  ; 70D0  +03h: 객체 Y
        ret                             ; 70D3

; ---- cmp_player_x   70D4h  (파일 030D4h)
; 플레이어와 객체의 X를 비교한다. 입력: IX. 출력: carry = 플레이어가 왼쪽(X가 작음), Z = 같음. 파괴: A
cmp_player_x:
        ld   a,(g_player_x)             ; 70D4  carry = g_player_x < 객체 X
        cp   (ix+005h)                  ; 70D7  +05h: 객체 X
        ret                             ; 70DA

; ---- obj_jitter_x_random   70DBh  (파일 030DBh)
; 객체의 X를 -15~+15 범위에서 무작위로 흔든다. 입력: IX. 호출하는 코드를 찾지 못함.
obj_jitter_x_random:
        call rnd                        ; 70DB  A = 난수
        and  08fh                       ; 70DE  bit7 = 부호, 하위 4비트 = 크기
        bit  7,a                        ; 70E0
        jr   z,L_70E8                   ; 70E2  양수
        res  7,a                        ; 70E4
        neg                             ; 70E6  음수로 바꾼다
L_70E8:
        add  a,(ix+005h)                ; 70E8  +05h: 객체 X에 더한다
        ld   (ix+005h),a                ; 70EB  새 X 저장
        ret                             ; 70EE

; ---- anim_two_frames   70EFh  (파일 030EFh)
; 두 모양을 번갈아 보여 준다. 입력: IX, B = 첫 모양 번호, C = 카운터 마스크. 파괴: AF, B
; 모양 = (카운터 & C)가 0이면 B, 아니면 B+1. 뱅크 2와 3의 많은 타입이 매 틱 부른다.
anim_two_frames:
        inc  (ix+060h)                  ; 70EF  +60h: 애니메이션 카운터
        ld   a,(ix+060h)                ; 70F2
        and  c                          ; 70F5  C는 바꾸는 주기를 정하는 비트
        jr   z,L_70F9                   ; 70F6
        inc  b                          ; 70F8  둘째 모양
L_70F9:
        ld   (ix+010h),b                ; 70F9  +10h: 모양 번호 (bit7이 꺼져 다시 반영됨)
        ret                             ; 70FC

; ---- anim_colors   70FDh  (파일 030FDh)
; 두 색 목록을 번갈아 적용한다. 입력: IX, B = 카운터 마스크, DE = 다른 색 목록. 파괴: AF, B, DE, HL
; (카운터 & B)가 0이면 DE의 색, 아니면 타입의 원래 색. 뱅크 2, 3, 6에서 호출.
anim_colors:
        inc  (ix+060h)                  ; 70FD  +60h: 애니메이션 카운터
        ld   a,(ix+060h)                ; 7100
        and  b                          ; 7103  B는 바꾸는 주기를 정하는 비트
        jp   z,obj_write_sprite_colors  ; 7104  0이면 DE의 색 목록
        ld   de,tbl_obj_a_colors        ; 7107  아니면 타입의 원래 색
        jp   obj_set_colors             ; 710A

; ---- scroll_follow_y   710Dh  (파일 0310Dh)
; 객체를 배경과 함께 움직인다: Y += 이번 틱의 스크롤 픽셀 수. 입력: IX. 파괴: AF
scroll_follow_y:
        ld   a,(g_scroll_delta)         ; 710D  이번 틱에 움직인 스크롤 픽셀 수
        add  a,(ix+003h)                ; 7110  +03h: 객체 Y
        ld   (ix+003h),a                ; 7113  새 Y 저장
        ret                             ; 7116

; ---- free_if_near_after_column_change   7117h  (파일 03117h)
; 열이 바뀐 직후(g_column_change_timer = 1~20h)라면 플레이어 가까이 생긴 객체를 없앤다.
; 입력: IX. 파괴: AF, BC, DE, HL. 뱅크 2와 3의 타입별 초기화가 부른다.
; 이 타이머를 0에서 시작하게 하는 코드를 찾지 못해, 실제로는 늘 711Dh에서 돌아가는 것으로 보인다.
free_if_near_after_column_change:
        ld   a,(g_column_change_timer)  ; 7117  0이면 멈춰 있음
        dec  a                          ; 711A  0은 FFh가 되어 아래에서 걸러진다
        cp   020h                       ; 711B
        ret  nc                         ; 711D  1~20h가 아니면 그대로 둔다
        ld   bc,04020h                  ; 711E  Y 거리 한도 40h, X 거리 한도 20h

; ---- free_if_within_bc   7121h  (파일 03121h)
; 플레이어와의 Y 거리가 B보다 작고 X 거리가 C보다 작으면 객체를 해제한다.
; 입력: IX, B, C. 파괴: AF (해제하면 B, DE, HL도). 뱅크 2와 3에서 직접 부르기도 한다.
free_if_within_bc:
        call abs_dy_player              ; 7121  A = Y 거리. B는 Y 한도, C는 X 한도
        cp   b                          ; 7124  carry = Y 거리가 한도보다 작음
        ret  nc                         ; 7125  Y가 충분히 멀다
        call abs_dx_player              ; 7126  A = X 거리
        cp   c                          ; 7129  carry = X 거리가 한도보다 작음
        ret  nc                         ; 712A  X가 충분히 멀다
        jp   obj_free                   ; 712B  너무 가까우므로 없앤다

; ---- fire_timer_tick   712Eh  (파일 0312Eh)
; 적의 사격 타이머를 1 줄이고, 0이 되면 타이머를 다시 정한 뒤 자기 위치에서 탄을 쏜다.
; 입력: IX = 객체 A, B = 다음 간격의 기본값(fire_timer_reload가 사용). 랭크 0이면 타이머도 줄지 않고 쏘지 않는다.
; 호출: 뱅크 2의 타입 01h, 07h, 09h 갱신, 뱅크 3의 타입 0Eh 갱신.
fire_timer_tick:
        ld   a,(g_rank)                 ; 712E  난이도 랭크
        and  a                          ; 7131
        ret  z                          ; 7132  랭크 0이면 쏘지 않음
        dec  (ix+061h)                  ; 7133  +61h = 사격 타이머
        ret  nz                         ; 7136  아직 시간이 남음
        call fire_timer_reload          ; 7137  호출자가 준 B로 다음 간격을 정함
        jp   enemy_fire_at_obj          ; 713A  탄 종류는 객체 타입으로 결정

; ---- fire_timer_reload   713Dh  (파일 0313Dh)
; 다음 사격까지의 간격을 +61h에 넣는다. 간격 = B + 난수(0~15) - 2 x 랭크, 최소 6.
; 입력: IX = 객체, B = 기본 간격. 출력: ix+61h. 파괴: A, D, HL, F
; 부르는 코드의 B는 20h, 30h, 40h이고 랭크는 최대 0Fh라서 뺄셈이 0 아래로 내려가지 않는다.
fire_timer_reload:
        ld   a,(g_rank)                 ; 713D  난이도 랭크
        add  a,a                        ; 7140  랭크 x 2
        ld   d,a                        ; 7141  간격에서 뺄 양을 보관
        call rnd                        ; 7142  A = 난수 (B, D는 보존됨)
        and  00fh                       ; 7145  난수 0~15
        add  a,b                        ; 7147  기본 간격을 더함
        sub  d                          ; 7148  랭크가 높을수록 짧아짐
        cp   006h                       ; 7149  6보다 짧은지 검사
        jr   nc,L_714F                  ; 714B  6 이상이면 그대로 사용
        ld   a,006h                     ; 714D  최소 간격 6
L_714F:
        ld   (ix+061h),a                ; 714F  +61h = 사격 타이머
        ret                             ; 7152

; ---- appear_blink_tick   7153h  (파일 03153h)
; 적이 나타날 때의 점멸을 처리한다. 2프레임마다 표시 여부를 바꾸고 +11h를 1 줄인다.
; 입력: IX = 객체 A. 출력: Z = 점멸이 끝남(표시 상태로 고정), NZ = 진행 중. 파괴: A, B
; 호출: 뱅크 2의 타입 02h와 03h 갱신. +14h가 0이면 obj_update_colors가 색을 0으로 만들어 보이지 않게 한다.
appear_blink_tick:
        ld   a,(g_play_frame_counter)   ; 7153  점멸 위상으로 쓰는 프레임 카운터
        and  002h                       ; 7156  bit1: 2프레임마다 바뀜
        ld   b,000h                     ; 7158  0 = 보이지 않음
        jr   z,L_715D                   ; 715A  bit1이 0이면 숨김
        inc  b                          ; 715C  1 = 보임
L_715D:
        ld   (ix+014h),b                ; 715D  +14h = 표시 여부
        dec  (ix+011h)                  ; 7160  +11h = 점멸 남은 시간
        ret  nz                         ; 7163  NZ = 아직 점멸 중
        ld   (ix+014h),001h             ; 7164  끝나면 항상 보이게 함 (LD라서 Z는 유지됨)
        ret                             ; 7168

; ---- aim_velocity_at_point   7169h  (파일 03169h)
; 지정한 화면 좌표를 향하는 속도를 계산해 객체의 속도에 넣는다.
; 입력: IX = 객체, A = 속력, B = 목표 X, C = 목표 Y. 출력: ix+7~+0Ah(vy, vx)
; 호출: 뱅크 3 A8F5h(타입 13h), BCDBh(보스 탄). 플레이어 조준과 달리 속력에 랭크를 더하지 않는다.
aim_velocity_at_point:
        ld   (g_scratch),a              ; 7169  속력을 계산 루틴에 넘김
        ld   a,b                        ; 716C  목표 X
        ld   (0e80bh),a                 ; 716D  E80Bh = 목표 X
        ld   a,c                        ; 7170  목표 Y
        ld   (0e80ah),a                 ; 7171  E80Ah = 목표 Y
        ld   d,(ix+005h)                ; 7174  +05h = 객체 X
        ld   e,(ix+003h)                ; 7177  +03h = 객체 Y
        call calc_aim_angle_to_point    ; 717A  목표와의 차이로 각도와 방향 부호를 구함
        call aim_velocity_from_angle    ; 717D  DE = X 속도, HL = Y 속도
        call set_vx                     ; 7180  X 속도 저장 (ix+9, +0Ah)
        ex   de,hl                      ; 7183  Y 속도를 DE로 옮김
        jp   set_vy                     ; 7184  Y 속도 저장 (ix+7, +8)

; ---- aim_velocity_at_player   7187h  (파일 03187h)
; 플레이어를 향하는 속도를 계산해 객체의 속도에 넣는다.
; 입력: IX = 객체, A = 속력. F0h보다 작으면 calc_aimed_velocity_with_speed가 g_rank를 더한다.
; 출력: ix+7~+0Ah(vy, vx). 호출: 뱅크 2, 3의 여러 적 처리.
aim_velocity_at_player:
        call calc_aimed_velocity_with_speed; 7187  DE = X 속도, HL = Y 속도
        call set_vx                     ; 718A  X 속도 저장
        ex   de,hl                      ; 718D  Y 속도를 DE로 옮김
        jp   set_vy                     ; 718E  Y 속도 저장

; ---- bounce_x_between   7191h  (파일 03191h)
; 객체가 좌우 한계를 넘으면 X 속도를 화면 안쪽 방향으로 정한다. 한계 안이면 그대로 둔다.
; 입력: IX = 객체, B = 오른쪽 한계, C = 왼쪽 한계, DE = 오른쪽으로 가는 속도(양수). 파괴: A, DE, F
; 호출: 뱅크 2 9C97h(타입 04h), 뱅크 3 B511h, BBE9h.
bounce_x_between:
        ld   a,(ix+005h)                ; 7191  +05h = 객체 X
        cp   b                          ; 7194
        jr   nc,L_719C                  ; 7195  X >= B: 오른쪽 한계에 닿음
        cp   c                          ; 7197
        ret  nc                         ; 7198  X >= C: 한계 안이므로 속도 유지
        jp   set_vx                     ; 7199  왼쪽 한계를 넘음: 오른쪽으로 (+DE)

; 오른쪽 한계: 속도의 부호를 뒤집어 왼쪽으로 보낸다.
L_719C:
        call neg_de                     ; 719C  DE의 부호를 바꿈
        jp   set_vx                     ; 719F  왼쪽으로 가는 속도

; ---- hit_sound   71A2h  (파일 031A2h)
; 이번에 맞은 표시가 있으면 피격음(사운드 10h)을 요청한다.
; 입력: IX = 객체 A. 호출: 뱅크 2의 타입 04h와 05h 갱신, 뱅크 3의 타입 15h 갱신.
hit_sound:
        ld   a,(ix+013h)                ; 71A2  +13h = 이번에 받은 피격 플래그
        and  00bh                       ; 71A5  피해를 주는 비트 0, 1, 3만 검사 (피해 1, 2, 3)
        ld   a,010h                     ; 71A7  사운드 10h (LD라서 플래그는 유지됨)
        jp   nz,sound_request_filtered  ; 71A9  맞았으면 재생 요청하고 복귀
        ret                             ; 71AC

; ---- autospawn_update   71ADh  (파일 031ADh)
; 지역 구간마다 정해진 비트에 따라 적 무리를 주기적으로 내보낸다(자동 출현).
; 호출: object_a_spawners에서 매 틱. g_autospawn_delay가 남아 있는 동안과 보스 구역(지역 18 이상)에서는 쉰다.
; 뱅크 9의 tbl_autospawn_mask가 지역별 6바이트 표를 가리킨다. 한 바이트가 스크롤 위치 32행 구간 하나를 맡는다.
; 비트와 적 타입: bit0 = 01h, bit1 = 09h, bit2 = 0Eh, bit3 = 12h, bit4 = 13h, bit5 = 14h.
autospawn_update:
        ld   hl,g_autospawn_delay       ; 71AD  새 게임 때 B4h에서 시작하는 대기
        ld   a,(hl)                     ; 71B0  남은 대기 시간
        and  a                          ; 71B1
        jr   z,L_71B6                   ; 71B2  대기가 끝났으면 진행
        dec  (hl)                       ; 71B4  대기 1 감소
        ret                             ; 71B5  기다리는 동안은 출현 없음

; 둘째 카운터도 줄이지만 결과로 분기하지 않는다. 출현에는 영향이 없다.
L_71B6:
        ld   hl,g_unused_d43c           ; 71B6  새 게임 때 FFh에서 시작
        ld   a,(hl)                     ; 71B9  0이면 줄이지 않음
        and  a                          ; 71BA
        jr   z,L_71BE                   ; 71BB  0이어도 아니어도 아래로 이어짐
        dec  (hl)                       ; 71BD  줄이기만 함
L_71BE:
        ld   a,(g_area)                 ; 71BE  지역 번호
        cp   012h                       ; 71C1  18 이상 = 보스 구역
        ret  nc                         ; 71C3  보스 구역에는 자동 출현이 없음
        call autospawn_timers_reset_on_section; 71C4  32행 구간이 새로 시작되면 타이머 6개를 초기화
        ld   a,009h                     ; 71C7  자동 출현 표가 있는 뱅크 9
        call set_bank_A000              ; 71C9  A000h 창에 뱅크 9
        ld   a,(g_area)                 ; 71CC  지역 번호 = 표 색인 (0부터)
        ld   de,tbl_autospawn_mask      ; 71CF  뱅크 9의 지역별 주소표
        call read_word_table_de         ; 71D2  DE = 이 지역의 6바이트 표
        ld   a,(g_scroll_pos)           ; 71D5  위치의 하위 바이트 (0~191)
        rlca                            ; 71D8  세 번 돌려 상위 3비트를 아래로
        rlca                            ; 71D9
        rlca                            ; 71DA
        and  007h                       ; 71DB  위치 / 32 = 구간 번호 0~5
        call add_de_a                   ; 71DD  DE = 구간의 바이트 주소
        ld   a,(de)                     ; 71E0  이 구간의 출현 비트
        ld   c,a                        ; 71E1  뱅크를 바꾸는 동안 보관
        ld   a,003h                     ; 71E2  기본 뱅크 3으로 되돌림
        call set_bank_A000              ; 71E4
        ld   a,c                        ; 71E7
        rra                             ; 71E8  bit0을 캐리로
        push af                         ; 71E9  나머지 비트를 보관
        call c,autospawn_type01         ; 71EA  bit0: 타입 01h 무리
        pop  af                         ; 71ED
        rra                             ; 71EE  bit1을 캐리로
        push af                         ; 71EF
        call c,autospawn_type09         ; 71F0  bit1: 타입 09h 무리
        pop  af                         ; 71F3
        rra                             ; 71F4  bit2를 캐리로
        push af                         ; 71F5
        call c,autospawn_type0E         ; 71F6  bit2: 타입 0Eh 무리
        pop  af                         ; 71F9
        rra                             ; 71FA  bit3을 캐리로
        push af                         ; 71FB
        call c,autospawn_type12         ; 71FC  bit3: 타입 12h 무리
        pop  af                         ; 71FF
        rra                             ; 7200  bit4를 캐리로
        push af                         ; 7201
        call c,autospawn_type13         ; 7202  bit4: 타입 13h 무리
        pop  af                         ; 7205
        rra                             ; 7206  bit5를 캐리로
        jr   c,L_727C                   ; 7207  bit5: 타입 14h 무리
        ret                             ; 7209

; ---- autospawn_type01   720Ah  (파일 0320Ah)
; bit0: 타입 01h 4마리를 내보낸다. X는 플레이어의 반대쪽(30h 또는 D0h)이다.
; 무리 번호(0~3)를 편대 슬롯의 인자에 넣고 g_group_left에 마릿수를 적는다.
; 남은 수를 줄이는 697Eh 코드는 무리 번호 0만 다룬다. 다른 번호의 무리는 전멸 아이템이 나오지 않는다.
autospawn_type01:
        ld   hl,g_autospawn_timer0      ; 720A  이 무리의 간격 타이머
        ld   de,autospawn_rec_01        ; 720D  타입 01h 출현 기록

; 타입 01h와 0Eh가 함께 쓰는 부분. 입력: HL = 타이머, DE = 7바이트 기록.
L_7210:
        ld   (g_scratch),de             ; 7210  기록 주소를 보관 (뒤에서 마릿수를 읽음)
        ld   c,064h                     ; 7214  간격 기본값 100틱
        call autospawn_tick_alloc_slot  ; 7216  때가 되면 편대 슬롯에 기록을 복사
        ret  nz                         ; 7219  아직이거나 빈 슬롯이 없음
        ld   a,(g_player_x)             ; 721A  플레이어가 어느 쪽에 있는지 검사
        cp   080h                       ; 721D  화면 가운데 80h
        ld   a,030h                     ; 721F  왼쪽에서 출현 (LD라서 캐리는 유지됨)
        jr   nc,L_7225                  ; 7221  플레이어가 오른쪽 절반이면 왼쪽을 사용
        ld   a,0d0h                     ; 7223  플레이어가 왼쪽 절반이면 오른쪽에서 출현
L_7225:
        ld   (de),a                     ; 7225  슬롯 +5 = 출현 X
        ld   hl,g_group_no              ; 7226  무리 번호 카운터
        ld   a,(hl)                     ; 7229
        inc  (hl)                       ; 722A  다음 무리를 위해 증가
        and  003h                       ; 722B  무리 번호 0~3
        inc  de                         ; 722D  슬롯 +6으로
        ld   (de),a                     ; 722E  슬롯 +6 = 인자 (객체의 +15h가 됨)
        ld   hl,g_group_left            ; 722F  무리별 남은 수 배열
        call add_hl_a                   ; 7232  이 무리의 칸
        ld   de,(g_scratch)             ; 7235  보관한 기록 주소
        ld   a,(de)                     ; 7239  기록의 첫 바이트 = 마릿수
        ld   (hl),a                     ; 723A  남은 수를 마릿수로 초기화
        ret                             ; 723B

; ---- autospawn_type09   723Ch  (파일 0323Ch)
; bit1: 타입 09h 4마리를 내보낸다. X는 tbl_autospawn_x에서 차례로 고른다.
autospawn_type09:
        ld   hl,g_autospawn_timer1      ; 723C  이 무리의 간격 타이머
        ld   de,autospawn_rec_09        ; 723F  타입 09h 출현 기록
        ld   c,0f0h                     ; 7242  간격 기본값 240틱
        call autospawn_tick_alloc_slot  ; 7244  때가 되면 편대 슬롯에 기록을 복사
        ret  nz                         ; 7247  아직이거나 빈 슬롯이 없음
        ld   hl,g_autospawn_x_idx1      ; 7248  이 무리의 X 순환 색인

; X 순환 색인을 먼저 1 늘리고 그 값으로 X를 고른다. 입력: HL = 색인 주소, DE = 슬롯 +5. 타입 13h도 쓴다.
L_724B:
        inc  (hl)                       ; 724B  늘린 다음에 쓰므로 처음 값은 색인 1
        ld   a,(hl)                     ; 724C
        and  003h                       ; 724D  색인 0~3
        ld   hl,tbl_autospawn_x         ; 724F  출현 X 네 가지
        call add_hl_a                   ; 7252
        ld   a,(hl)                     ; 7255  고른 X
        ld   (de),a                     ; 7256  슬롯 +5 = 출현 X
        ret                             ; 7257

; ---- autospawn_type0E   7258h  (파일 03258h)
; bit2: 타입 0Eh 4마리를 내보낸다. X와 무리 번호는 타입 01h와 같은 코드(7210h)로 정한다.
autospawn_type0E:
        ld   hl,g_autospawn_timer2      ; 7258  이 무리의 간격 타이머
        ld   de,autospawn_rec_0E        ; 725B  타입 0Eh 출현 기록
        jr   L_7210                     ; 725E  X와 무리 번호 처리는 공용

; ---- autospawn_type12   7260h  (파일 03260h)
; bit3: 타입 12h 5마리를 내보낸다. 슬롯의 X는 0 그대로이며 타입 12h의 초기화가 X를 정한다.
autospawn_type12:
        ld   hl,g_autospawn_timer3      ; 7260  이 무리의 간격 타이머
        ld   de,autospawn_rec_12        ; 7263  타입 12h 출현 기록
        ld   c,040h                     ; 7266  간격 기본값 64틱
        jr   autospawn_tick_alloc_slot  ; 7268  더 할 일이 없으므로 그대로 넘어감

; ---- autospawn_type13   726Ah  (파일 0326Ah)
; bit4: 타입 13h 5마리를 내보낸다. X는 g_autospawn_x_idx2로 차례로 고른다.
autospawn_type13:
        ld   hl,g_autospawn_timer4      ; 726A  이 무리의 간격 타이머
        ld   de,autospawn_rec_13        ; 726D  타입 13h 출현 기록
        ld   c,040h                     ; 7270  간격 기본값 64틱
        call autospawn_tick_alloc_slot  ; 7272  때가 되면 편대 슬롯에 기록을 복사
        ret  nz                         ; 7275  아직이거나 빈 슬롯이 없음
        ld   hl,g_autospawn_x_idx2      ; 7276  타입 13h의 초기화(뱅크 3)도 늘리는 색인
        jp   L_724B                     ; 7279  X를 골라 슬롯에 넣음

; bit5: 타입 14h 4마리를 내보내고 사운드 19h를 요청한다. 71ADh에서 점프해 온다.
L_727C:
        ld   hl,g_autospawn_timer5      ; 727C  이 무리의 간격 타이머
        ld   de,autospawn_rec_14        ; 727F  타입 14h 출현 기록
        ld   c,040h                     ; 7282  간격 기본값 64틱
        call autospawn_tick_alloc_slot  ; 7284  때가 되면 편대 슬롯에 기록을 복사
        ret  nz                         ; 7287  아직이거나 빈 슬롯이 없음
        ld   a,019h                     ; 7288  출현과 함께 내는 사운드 19h
        jp   sound_request_filtered     ; 728A

; ---- autospawn_tick_alloc_slot   728Dh  (파일 0328Dh)
; 자동 출현 타이머를 줄이고, 0이 되면 7바이트 기록을 빈 편대 슬롯에 복사한다.
; 입력: HL = 타이머, C = 간격 기본값, DE = 기록. 다음 간격 = C - 2 x 랭크.
; 출력: Z = 복사함(DE = 슬롯 +5), NZ = 아직이거나 빈 슬롯 없음. 파괴: A, BC, DE, HL
; 빈 슬롯이 없어도 타이머는 이미 다시 채워졌으므로 그 회차는 그냥 건너뛴다.
autospawn_tick_alloc_slot:
        dec  (hl)                       ; 728D  남은 간격 1 감소
        ret  nz                         ; 728E  아직 때가 아님
        ld   a,(g_rank)                 ; 728F  난이도 랭크
        add  a,a                        ; 7292  랭크 x 2
        sub  c                          ; 7293  2 x 랭크 - 간격 기본값
        neg                             ; 7294  부호를 바꿔 C - 2 x 랭크
        ld   (hl),a                     ; 7296  랭크가 높을수록 자주 나옴
        push de                         ; 7297
        call formation_find_free_slot   ; 7298  Z이면 HL = 빈 편대 슬롯 (10칸)
        pop  de                         ; 729B
        ret  nz                         ; 729C  빈 슬롯이 없음 (NZ로 복귀)
        ex   de,hl                      ; 729D  HL = 기록, DE = 슬롯
        ld   bc,00007h                  ; 729E  기록 한 개의 길이
        ldir                            ; 72A1  마릿수, 타이머, 간격, 타입, Y, X, 인자 복사
        dec  de                         ; 72A3  DE = 슬롯 +7에서 +5(X)로 되돌림
        dec  de                         ; 72A4
        xor  a                          ; 72A5  Z = 성공
        ret                             ; 72A6

; ---- autospawn_timers_reset_on_section   72A7h  (파일 032A7h)
; 새 타일 행이 나온 틱이고 스크롤 위치가 32의 배수이면 자동 출현 타이머를 초기화한다.
; 조건이 맞으면 autospawn_timers_reset으로 이어진다.
autospawn_timers_reset_on_section:
        ld   a,(g_new_row_flag)         ; 72A7  새 행이 만들어진 틱에만 1
        dec  a                          ; 72AA  1이면 Z
        ret  nz                         ; 72AB  새 행이 아님
        ld   a,(g_scroll_pos)           ; 72AC  스크롤 위치의 하위 바이트
        and  01fh                       ; 72AF  32행 구간의 시작인지 검사
        ret  nz                         ; 72B1  구간 중간이면 그대로 둠

; ---- autospawn_timers_reset   72B2h  (파일 032B2h)
; 자동 출현 타이머 6개(D430h~D435h)를 모두 20h로 맞춘다.
; 호출: 뱅크 0 5DD4h(지역을 불러오기 전 화면 지우기). 앞 루틴에서도 이어진다. 파괴: B, HL
autospawn_timers_reset:
        ld   hl,g_autospawn_timer0      ; 72B2  타이머 6개의 첫 주소
        ld   b,006h                     ; 72B5  타이머 개수
L_72B7:
        ld   (hl),020h                  ; 72B7  32틱 뒤에 첫 출현
        inc  hl                         ; 72B9
        djnz L_72B7                     ; 72BA  여섯 개를 모두 채움
        ret                             ; 72BC

; ---- autospawn_rec_01   72BDh-72EAh  (파일 032BDh, 46바이트)
; 자동 출현 기록 6개와 X 순환표. autospawn_tick_alloc_slot이 7바이트를 편대 슬롯(D500h)에 복사한다.
; 필드: 마릿수, 첫 타이머, 다음 마리까지의 간격, 객체 A 타입, Y, X, 인자(객체의 +15h).
; X와 인자가 0인 항목은 복사한 뒤 코드가 채우거나 객체의 초기화가 정한다. Y = DBh는 화면 아래쪽이다.
autospawn_rec_01:
        db 04h,01h,0Ah,01h,00h,00h,00h          ; 72BD  타입 01h: 4마리, 10틱 간격, Y = 0
autospawn_rec_09:
        db 04h,01h,08h,09h,00h,00h,00h          ; 72C4  타입 09h: 4마리, 8틱 간격, Y = 0
autospawn_rec_0E:
        db 04h,01h,06h,0Eh,0DBh,00h,00h         ; 72CB  타입 0Eh: 4마리, 6틱 간격, Y = DBh
autospawn_rec_12:
        db 05h,01h,04h,12h,00h,00h,00h          ; 72D2  타입 12h: 5마리, 4틱 간격, Y = 0
autospawn_rec_13:
        db 05h,01h,04h,13h,00h,00h,00h          ; 72D9  타입 13h: 5마리, 4틱 간격, Y = 0
autospawn_rec_14:
        db 04h,15h,04h,14h,0DBh,00h,00h         ; 72E0  타입 14h: 21틱 뒤부터 4마리, 4틱 간격, Y = DBh
tbl_autospawn_x:
        db 30h,0D0h,50h,0B0h            ; 72E7  출현 X 네 가지 (색인 0~3)

; ---- spawn_update   72EBh  (파일 032EBh)
; 객체 B의 생성을 매 틱 처리한다. 따로 요청이 있으면 그것을, 없으면 배치 목록을 본다.
; 호출: play_update(뱅크 0 5C78h). g_objB_request_kind에 0이 아닌 값을 쓰는 코드는 ROM에서 찾지 못했다.
spawn_update:
        ld   a,(g_objB_request_kind)    ; 72EB  직접 생성 요청의 종류
        or   a                          ; 72EE
        jr   z,spawn_check_new_row      ; 72EF  요청이 없으면 배치 목록 처리
        ld   (g_spawn_kind),a           ; 72F1  만들 종류
        ld   a,(g_objB_request_param)   ; 72F4  요청의 인자
        ld   (g_spawn_param),a          ; 72F7  초기화 루틴이 읽는 인자
        ld   hl,00000h                  ; 72FA  종류와 인자를 함께 지움
        ld   (g_objB_request_kind),hl   ; 72FD  요청을 처리한 것으로 표시
        ld   a,(g_spawn_kind)           ; 7300
        jp   spawn_obj_b_by_kind        ; 7303  요청한 종류를 바로 생성

; ---- spawn_check_new_row   7306h  (파일 03306h)
; 새 타일 행이 나온 틱에만 배치 목록을 확인한다.
; 현재 위치를 BC에, 다음 항목의 주소를 HL에 넣고 spawn_replay_at_pos로 이어진다.
spawn_check_new_row:
        ld   a,(g_new_row_flag)         ; 7306  새 행이 만들어진 틱인지 검사
        or   a                          ; 7309
        ret  z                          ; 730A  새 행이 아니면 할 일이 없음
        call debug_draw_scroll_pos      ; 730B  디버그 표시가 켜져 있으면 위치를 그림
        ld   bc,(g_scroll_pos)          ; 730E  BC = 현재 스크롤 위치
        ld   a,(g_spawn_index)          ; 7312  다음에 볼 항목 번호
        ld   l,a                        ; 7315
        ld   h,000h                     ; 7316  HL = 번호 (16비트)
        ld   e,a                        ; 7318  DE = 번호
        ld   d,h                        ; 7319
        add  hl,hl                      ; 731A  번호 x 2
        add  hl,de                      ; 731B  번호 x 3 (항목이 3바이트)
        ld   de,(g_spawn_list)          ; 731C  이 지역의 배치 목록 (뱅크 9)
        add  hl,de                      ; 7320  HL = 다음 항목의 주소

; ---- spawn_replay_at_pos   7321h  (파일 03321h)
; 배치 목록에서 현재 위치와 같은 항목을 모두 생성하고, 이미 지난 항목은 건너뛴다.
; 입력: HL = 항목 주소(뱅크 9), BC = 스크롤 위치. 처리한 항목마다 g_spawn_index를 1 늘린다.
; 항목 3바이트: 워드(bit0~8 = 위치, bit10~15 = 종류), 인자. 목록 끝 FFFFh는 위치 1FFh로 비교되어 항상 멈춘다.
; 지역 0의 넷째 항목(종류 0, 위치 1)은 앞의 위치 26h보다 작아서 늘 건너뛰므로 만들어지지 않는다.
spawn_replay_at_pos:
        ld   a,009h                     ; 7321  배치 목록이 있는 뱅크 9
        call set_bank_A000              ; 7323
        ld   e,(hl)                     ; 7326  위치의 하위 8비트
        inc  hl                         ; 7327
        ld   d,(hl)                     ; 7328  bit0 = 위치 bit8, bit2~7 = 종류
        inc  hl                         ; 7329
        ld   a,(hl)                     ; 732A  항목의 인자
        ld   (g_spawn_param),a          ; 732B  비교 결과와 관계없이 미리 저장
        inc  hl                         ; 732E
        ld   a,003h                     ; 732F  기본 뱅크 3으로 되돌림
        call set_bank_A000              ; 7331
        call spawn_entry_compare_pos    ; 7334  항목 위치와 현재 위치를 비교
        jr   c,L_7341                   ; 7337  캐리: 이미 지난 항목이므로 건너뜀
        ret  nz                         ; 7339  아직 앞에 있는 항목이면 끝
        push bc                         ; 733A
        push hl                         ; 733B
        call spawn_object               ; 733C  위치가 같으면 생성
        pop  hl                         ; 733F
        pop  bc                         ; 7340

; 다음 항목으로 넘어간다. HL을 보존하려고 보조 레지스터로 색인을 늘린다.
L_7341:
        exx                             ; 7341  HL(다음 항목 주소)을 지킴
        ld   hl,g_spawn_index           ; 7342
        inc  (hl)                       ; 7345  처리한 항목 수 1 증가
        exx                             ; 7346
        jr   spawn_replay_at_pos        ; 7347  같은 위치의 항목이 더 있는지 확인

; ---- spawn_obj_b_kind_from_b   7349h  (파일 03349h)
; B에 준 종류로 객체 B를 만든다.
; 호출: 뱅크 6 AFEDh(엔딩 비행 장면, 종류 9). 위치 표나 인자는 쓰지 않는다.
spawn_obj_b_kind_from_b:
        ld   a,c                        ; 7349  바로 덮어쓰이므로 효과 없음
        ld   a,b                        ; 734A  만들 종류
        ld   (g_spawn_kind),a           ; 734B  초기화 분기에서 쓸 종류
        jr   spawn_obj_b_by_kind        ; 734E  생성으로

; ---- spawn_object   7350h  (파일 03350h)
; 배치 항목의 상위 바이트에서 종류를 꺼내 객체 B를 만든다.
; 입력: D = 항목 워드의 상위 바이트. spawn_obj_b_by_kind로 이어진다.
spawn_object:
        ld   a,(g_spawn_index)          ; 7350  처리 중인 항목 번호
        ld   (g_unused_cb4c),a          ; 7353  기록만 함 (읽는 코드를 찾지 못함)
        dec  hl                         ; 7356  HL은 뒤에서 덮어쓰이므로 효과 없음
        ld   a,d                        ; 7357  bit2~7에 종류가 있음
        rrca                            ; 7358  두 번 돌려 종류를 하위 비트로
        rrca                            ; 7359
        and  03fh                       ; 735A  종류 0~63
        ld   (g_spawn_kind),a           ; 735C  초기화 분기에서 쓸 종류

; ---- spawn_obj_b_by_kind   735Fh  (파일 0335Fh)
; 종류에 맞는 빈 칸을 찾아 IX로 잡고 종류별 초기화 루틴으로 점프한다.
; 입력: A = 종류(칸 선택용), g_spawn_kind = 종류(분기용), g_spawn_param = 인자. 출력: IX = 새 객체 B
; 종류 6~1Fh는 0~5번 칸, 1~5는 6·7번 칸을 쓴다. 빈 칸이 없으면 아무것도 만들지 않는다.
spawn_obj_b_by_kind:
        cp   020h                       ; 735F  표에 있는 범위(1Fh 이하)인지 검사
        jp   nc,L_73BD                  ; 7361  20h 이상: 표를 쓰지 않는 경로
        cp   006h                       ; 7364  6보다 작은지 검사
        jp   c,L_7450                   ; 7366  종류 1~5: 6·7번 칸에서 찾음
        call obj_b_find_free_slot       ; 7369  0~5번 칸에서 빈 칸을 찾음
        ret  nz                         ; 736C  빈 칸이 없음
        push hl                         ; 736D  IX = 새 객체
        pop  ix                         ; 736E
        ld   (ix+040h),b                ; 7370  +40h = 남은 칸 수 (6~1). 갱신 때 칸 번호로 다시 씀

; 그림 부품을 비우고 종류별 초기화로 간다. HL = 객체의 시작 주소.
L_7373:
        set  5,l                        ; 7373  객체 +20h = 첫 부품
        xor  a                          ; 7375
        ld   (hl),a                     ; 7376  부품 종류 0 = 부품 없음
        ld   a,(g_spawn_kind)           ; 7377  만들 종류
        dec  a                          ; 737A  표는 종류 1부터 시작
        call jump_inline_table          ; 737B  바로 뒤의 주소표로 점프 (돌아오지 않음)

; ---- tbl_spawn_init_by_kind   737Eh-73BBh  (파일 0337Eh, 62바이트)
; 객체 B 초기화 주소표. 종류 1~1Fh, 색인 = 종류 - 1. spawn_obj_b_by_kind의 jump_inline_table이 읽는다.
; 종류 9는 뱅크 6의 주소라서 A000h 창에 뱅크 6이 있을 때(엔딩)만 맞다. 나머지는 뱅크 2와 3에 있다.
; 종류 7과 11h~1Fh는 비어 있다(spawn_obj_b_kind_none).
; 뒤쪽: 0Ah 숨은 영목, 0Bh 숨은 아이템, 0Ch~0Eh 입 벌린 얼굴, 0Fh 새 조각상, 10h 숨은 마음의 구슬.
; 배치 목록에 실제로 나오는 종류는 1~6, 8, 0Ah, 0Ch, 0Dh, 0Fh, 10h와 만들어지지 않는 종류 0 하나이다.
tbl_spawn_init_by_kind:
        dw objB_init_01                 ; 737E  종류 1: 스프라이트를 가리는 영역
        dw objB_init_02                 ; 7380  종류 2: 영목(아이템 16h~1Bh)으로 여는 문
        dw objB_init_02                 ; 7382  종류 3: 보스가 준 영목(1Ch~20h)으로 여는 문
        dw objB_init_04                 ; 7384  종류 4: 보스 구역 입구 (영목 10h~15h)
        dw objB_init_05                 ; 7386  종류 5: 보스 구역 출구
        dw objB_init_06                 ; 7388  종류 6: 순간이동 블록 한 쌍
        dw spawn_obj_b_kind_none        ; 738A  종류 7: 없음
        dw objB_init_08                 ; 738C  종류 8: 뿔 달린 큰 가면
        dw objB_init_09                 ; 738E  [8] 종류 9 = 엔딩의 불사조. 뱅크 6이 A000h에 있을 때 실행
        dw objB_init_10                 ; 7390  [9]
        dw objB_init_11                 ; 7392  [10]
        dw objB_init_12                 ; 7394  [11]
        dw objB_init_12                 ; 7396  [12]
        dw objB_init_12                 ; 7398  [13]
        dw objB_init_15                 ; 739A  [14]
        dw objB_init_16                 ; 739C  [15]
        dw spawn_obj_b_kind_none        ; 739E  [16]
        dw spawn_obj_b_kind_none        ; 73A0  [17]
        dw spawn_obj_b_kind_none        ; 73A2  [18]
        dw spawn_obj_b_kind_none        ; 73A4  [19]
        dw spawn_obj_b_kind_none        ; 73A6  [20]
        dw spawn_obj_b_kind_none        ; 73A8  [21]
        dw spawn_obj_b_kind_none        ; 73AA  [22]
        dw spawn_obj_b_kind_none        ; 73AC  [23]
        dw spawn_obj_b_kind_none        ; 73AE  [24]
        dw spawn_obj_b_kind_none        ; 73B0  [25]
        dw spawn_obj_b_kind_none        ; 73B2  [26]
        dw spawn_obj_b_kind_none        ; 73B4  [27]
        dw spawn_obj_b_kind_none        ; 73B6  [28]
        dw spawn_obj_b_kind_none        ; 73B8  [29]
        dw spawn_obj_b_kind_none        ; 73BA  [30]

; ---- spawn_obj_b_kind_none   73BCh  (파일 033BCh)
; 표의 빈 종류가 오는 곳. 아무것도 하지 않는다.
spawn_obj_b_kind_none:
        ret                             ; 73BC

; 종류 20h 이상일 때의 경로. 빈 칸을 찾지만 결과 HL을 IX로 옮기지 않아 호출자의 IX가 가리키는 곳을 초기화한다.
; 배치 목록에는 이런 종류가 없어 실제로 오는 경우를 찾지 못했다.
L_73BD:
        call obj_b_find_free_slot       ; 73BD  찾은 결과(HL, Z)를 쓰지 않음
        jp   obj_b_init_slot            ; 73C0  IX가 가리키는 칸을 초기화

; ---- item_spawn_from_spawn_record   73C3h  (파일 033C3h)
; 배치 항목의 종류와 인자로 화면 위쪽에 아이템을 만든다. 호출하는 코드를 찾지 못함.
; 아이템 번호 = 종류의 하위 4비트, X = 인자의 상위 4비트, Y = 세로 스크롤에 맞춘 화면 위 바깥쪽.
item_spawn_from_spawn_record:
        call item_find_free_slot        ; 73C3  빈 아이템 칸을 찾음 (Z = 있음)
        ret  nz                         ; 73C6  빈 칸이 없음
        ld   (hl),001h                  ; 73C7  +0 = 상태 1 (배경 저장 단계)
        inc  l                          ; 73C9
        ld   a,(g_spawn_kind)           ; 73CA  배치 항목의 종류
        and  00fh                       ; 73CD  아이템 번호 0~15
        ld   (hl),a                     ; 73CF  +1 = 아이템 번호
        inc  l                          ; 73D0
        ld   a,(g_vscroll_px)           ; 73D1  세로 스크롤 값
        and  00fh                       ; 73D4  16픽셀 안에서의 어긋남
        sub  018h                       ; 73D6  화면 위 바깥쪽 (-24 + 어긋남)
        ld   (hl),a                     ; 73D8  +2 = Y 좌표
        inc  l                          ; 73D9
        ld   a,(g_spawn_param)          ; 73DA  배치 항목의 인자
        and  0f0h                       ; 73DD  16픽셀 단위 X
        ld   (hl),a                     ; 73DF  +3 = X 좌표
        ret                             ; 73E0

; ---- item_spawn   73E1h  (파일 033E1h)
; 아이템을 내놓는다. 이미 한도만큼 가진 아이템이면 대신 점수 표시(객체 A 타입 2Fh)를 만든다.
; 입력: A = 아이템 번호, D = X, E = Y. IX는 보존한다.
; 호출: enemyA_on_hit(699Ah), 뱅크 2 96EEh와 9951h(객체 B), 뱅크 3 AE9Ch(보스).
item_spawn:
        ld   c,a                        ; 73E1  C = 아이템 번호
        push de                         ; 73E2
        push bc                         ; 73E3
        call item_check_limit           ; 73E4  캐리 = 보유 수가 한도보다 적음
        pop  bc                         ; 73E7
        pop  de                         ; 73E8
        ld   a,c                        ; 73E9  A = 아이템 번호 (LD라서 캐리는 유지됨)
        jr   nc,spawn_score_popup       ; 73EA  한도에 도달함: 점수 표시로
        push ix                         ; 73EC
        call item_spawn_kind            ; 73EE  번호에 맞는 방법으로 생성
        pop  ix                         ; 73F1
        ret                             ; 73F3

; ---- spawn_score_popup   73F4h  (파일 033F4h)
; 점수 표시용 객체 A(타입 2Fh)를 만든다. 입력: D = X, E = Y. IX는 보존한다.
; 호출: 뱅크 2 9701h. item_spawn에서도 온다.
spawn_score_popup:
        ld   c,02fh                     ; 73F4  객체 A 타입 2Fh
        push ix                         ; 73F6
        call object_a_alloc             ; 73F8  빈 객체 A 칸이 없으면 만들지 않음
        pop  ix                         ; 73FB
        ret                             ; 73FD

; ---- item_spawn_kind   73FEh  (파일 033FEh)
; 아이템 번호에 따라 객체 A 또는 배경에 그리는 타일 아이템을 만든다.
; 입력: A = 아이템 번호, D = X, E = Y, IX = 내놓는 객체. 깃털(6, 8)은 스프라이트 객체이고 나머지는 타일이다.
item_spawn_kind:
        cp   006h                       ; 73FE  6 = 큰 깃털(자원 +10)인지 검사
        jr   nz,L_7407                  ; 7400
        ld   c,02dh                     ; 7402  객체 A 타입 2Dh
        jp   object_a_alloc             ; 7404  큰 깃털 객체 생성
L_7407:
        cp   008h                       ; 7407  8 = 깃털(자원 +1)인지 검사
        ld   c,02eh                     ; 7409  객체 A 타입 2Eh (LD라서 Z는 유지됨)
        jp   z,object_a_alloc           ; 740B  깃털 객체 생성
        push de                         ; 740E
        push af                         ; 740F  아이템 번호를 보관
        call item_spawn_tile_check      ; 7410  놓을 자리의 타일을 검사
        pop  bc                         ; 7413  B = 아이템 번호 (Z는 유지됨)
        pop  de                         ; 7414
        ret  z                          ; 7415  놓을 수 없는 자리면 포기
        push bc                         ; 7416
        push de                         ; 7417
        call item_find_free_slot        ; 7418  빈 아이템 칸을 찾음
        pop  de                         ; 741B
        pop  bc                         ; 741C
        ret  nz                         ; 741D  빈 칸이 없음 (16개 모두 사용 중)
        ld   (hl),001h                  ; 741E  +0 = 상태 1 (배경 저장 단계)
        inc  l                          ; 7420
        ld   (hl),b                     ; 7421  +1 = 아이템 번호
        inc  l                          ; 7422
        ld   a,(g_vscroll_px)           ; 7423  세로 스크롤 값
        and  00fh                       ; 7426  16픽셀 안에서의 어긋남
        ld   c,a                        ; 7428
        add  a,e                        ; 7429  지도 기준의 Y로 바꿈
        and  0f8h                       ; 742A  8픽셀 타일 경계에 맞춤
        sub  c                          ; 742C  다시 화면 기준으로 되돌림
        ld   (hl),a                     ; 742D  +2 = Y 좌표
        inc  l                          ; 742E
        ld   a,d                        ; 742F
        and  0f8h                       ; 7430  X도 8픽셀 경계에 맞춤
        ld   (hl),a                     ; 7432  +3 = X 좌표
        ret                             ; 7433

; ---- item_spawn_tile_check   7434h  (파일 03434h)
; 아이템(16x16)이 덮을 타일 2x2칸 가운데 타일 0이 있으면 놓지 못하게 한다.
; 입력: IX = 내놓는 객체, D = X, E = Y. 출력: Z = 놓을 수 없음, NZ = 가능. 파괴: A, DE, HL
; IX가 객체 B(D000h~D3FFh)이면 검사하지 않고 허용한다.
item_spawn_tile_check:
        push ix                         ; 7434  IX의 상위 바이트를 A로 얻음
        pop  af                         ; 7436
        sub  0d0h                       ; 7437  객체 B 배열의 첫 페이지 D0h와 비교
        cp   004h                       ; 7439  D0h~D3h인지 검사
        ret  c                          ; 743B  객체 B가 내놓음: NZ로 복귀하여 허용
        call screen_to_ring_addr        ; 743C  HL = 그 자리의 배경 타일 (링 버퍼)
        xor  a                          ; 743F
        cp   (hl)                       ; 7440  왼쪽 위 타일이 0인지 검사
        ret  z                          ; 7441  타일 0이면 거절
        inc  hl                         ; 7442  오른쪽 위 타일
        cp   (hl)                       ; 7443
        ret  z                          ; 7444
        ld   de,00020h                  ; 7445  링 버퍼의 한 행 = 20h
        add  hl,de                      ; 7448  아래 행의 오른쪽 타일
        res  2,h                        ; 7449  버퍼 끝(E400h)을 넘으면 처음으로 돌림
        cp   (hl)                       ; 744B  오른쪽 아래 타일이 0인지 검사
        ret  z                          ; 744C
        dec  hl                         ; 744D  왼쪽 아래 타일
        cp   (hl)                       ; 744E  Z이면 거절
        ret                             ; 744F

; 종류 1~5의 생성: 6·7번 칸(D300h, D380h)에서 빈 칸을 찾는다. 735Fh에서 온다.
; 종류 0이 오면 표 색인이 FFh가 되어 코드 바이트를 주소로 읽지만, 실제로 오는 배치 항목은 없다.
L_7450:
        call obj_b_find_free_slot_d300  ; 7450  6·7번 칸에서 빈 칸을 찾음
        ret  nz                         ; 7453  빈 칸이 없음
        push hl                         ; 7454  IX = 새 객체
        pop  ix                         ; 7455
        ld   (ix+040h),b                ; 7457  +40h = 남은 칸 수 (2~1)
        jp   L_7373                     ; 745A  부품을 비우고 초기화로

; ---- spawn_obj_b_with_position   745Dh  (파일 0345Dh)
; 객체 B를 만들고 좌표와 +14h를 지정한 값으로 덮어쓴다. 바깥에서 도달하는 경로를 찾지 못함.
; 입력: A = 칸을 고르는 값이자 +14h에 넣을 값, D = X, E = Y. 실제 종류는 g_spawn_kind가 정한다.
; 생성에 실패했는지 검사하지 않아, 빈 칸이 없으면 이전 IX가 가리키는 곳에 쓴다.
spawn_obj_b_with_position:
        push af                         ; 745D
        push de                         ; 745E
        call spawn_obj_b_by_kind        ; 745F  g_spawn_kind의 종류로 생성
        pop  de                         ; 7462
        pop  af                         ; 7463
        ld   (ix+005h),d                ; 7464  +05h = X 좌표
        ld   (ix+003h),e                ; 7467  +03h = Y 좌표
        ld   (ix+014h),a                ; 746A  +14h = 인자
        ret                             ; 746D

; ---- spawn_restore_window   746Eh  (파일 0346Eh)
; 지역을 불러온 직후, 화면에 이미 들어와 있어야 할 객체 B를 되살린다.
; 위치를 33행 앞부터 현재까지 34번 진행하며, 한 행마다 배치 목록을 처음부터 훑고 객체를 8픽셀씩 내린다.
; 호출: stage_spawn_init. 파괴: 모든 주 레지스터
spawn_restore_window:
        ld   bc,(g_scroll_pos)          ; 746E  현재 스크롤 위치
        ld   hl,0ffdfh                  ; 7472  33행 앞 (-33)
        add  hl,bc                      ; 7475  33행 앞의 위치
        call mod_192                    ; 7476  0~191 범위로 맞춤 (지도는 192행에서 반복)
        ld   b,h                        ; 7479  BC = 재생할 위치
        ld   c,l                        ; 747A
        ld   a,022h                     ; 747B  34행만큼 반복

; 재생 위치가 192에 이르면 0으로 되돌린다.
L_747D:
        or   a                          ; 747D  뺄셈을 위해 캐리를 지움
        ld   hl,000bfh                  ; 747E  마지막 위치 191
        sbc  hl,bc                      ; 7481
        jr   nc,L_748B                  ; 7483  191 이하이면 그대로
        ld   hl,0ff40h                  ; 7485  한 바퀴인 192를 뺄 값
        add  hl,bc                      ; 7488  192를 뺀 위치
        ld   b,h                        ; 7489  처음 위치로 되돌린 값
        ld   c,l                        ; 748A

; 이 위치의 항목을 만들고 살아 있는 객체 B를 한 행만큼 내린다.
L_748B:
        push bc                         ; 748B
        push af                         ; 748C
        ld   hl,(g_spawn_list)          ; 748D  매번 목록의 처음부터 훑음
        call spawn_replay_at_pos        ; 7490  이 위치의 항목을 생성
        call obj_b_replay_scroll_all    ; 7493  객체 B를 8픽셀 아래로
        pop  af                         ; 7496
        pop  bc                         ; 7497
        inc  bc                         ; 7498  다음 위치
        dec  a                          ; 7499  남은 행 수
        jr   nz,L_747D                  ; 749A  현재 위치까지 반복
        ret                             ; 749C

; ---- item_find_free_slot   749Dh  (파일 0349Dh)
; 아이템 배열(16칸, 칸마다 10h바이트)에서 빈 칸을 찾는다.
; 출력: Z = 찾음(HL = 빈 칸), NZ = 모두 사용 중. 파괴: A, B, DE, HL
item_find_free_slot:
        ld   hl,g_items                 ; 749D  아이템 배열의 시작
        ld   de,00010h                  ; 74A0  칸 간격
        ld   b,010h                     ; 74A3  칸 수 16
        xor  a                          ; 74A5
L_74A6:
        cp   (hl)                       ; 74A6  상태 0 = 빈 칸
        ret  z                          ; 74A7  Z로 복귀
        add  hl,de                      ; 74A8  다음 칸
        djnz L_74A6                     ; 74A9
        ret                             ; 74AB

; ---- obj_b_find_free_slot_d300   74ACh  (파일 034ACh)
; 종류 1~5가 쓰는 객체 B의 6·7번 칸(D300h, D380h)에서 빈 칸을 찾는다.
; 출력은 obj_b_find_free_slot과 같다.
obj_b_find_free_slot_d300:
        ld   hl,g_enemyB_slot6          ; 74AC  6번 칸부터
        ld   b,002h                     ; 74AF  두 칸만 검사
        jr   L_74B8                     ; 74B1  찾기 루프는 공용

; ---- obj_b_find_free_slot   74B3h  (파일 034B3h)
; 객체 B의 0~5번 칸에서 빈 칸을 찾는다.
; 출력: Z = 찾음(HL = 빈 칸, B = 그 칸을 포함한 남은 칸 수), NZ = 모두 사용 중. 파괴: A, B, DE, HL
obj_b_find_free_slot:
        ld   b,006h                     ; 74B3  여섯 칸을 검사
        ld   hl,g_enemyB                ; 74B5  0번 칸부터
L_74B8:
        ld   de,00080h                  ; 74B8  칸 간격 80h
        xor  a                          ; 74BB
L_74BC:
        cp   (hl)                       ; 74BC  종류 0 = 빈 칸
        ret  z                          ; 74BD  Z로 복귀
        add  hl,de                      ; 74BE  다음 칸
        djnz L_74BC                     ; 74BF
        ret                             ; 74C1

; ---- stage_spawn_init   74C2h  (파일 034C2h)
; 지역을 시작할 때 객체 B 배치를 준비한다. 목록 주소를 정하고, 비우고, 화면에 보일 객체를 되살린다.
; 호출: 뱅크 0 5D68h. 되살리는 동안 늘어난 색인은 마지막에 0으로 되돌린다.
stage_spawn_init:
        call spawn_list_load            ; 74C2  이 지역의 배치 목록 주소
        call spawn_state_clear          ; 74C5  객체 B와 아이템을 비움
        call spawn_restore_window       ; 74C8  33행 앞부터 재생하여 객체를 되살림
        ld   hl,g_spawn_index           ; 74CB
        ld   (hl),000h                  ; 74CE  색인 0: 지난 항목은 다음 새 행에서 다시 건너뜀
        ret                             ; 74D0

; ---- spawn_list_load   74D1h  (파일 034D1h)
; 현재 지역의 객체 B 배치 목록 주소를 g_spawn_list에 넣는다. 표는 뱅크 9의 A130h에 있다.
spawn_list_load:
        ld   a,009h                     ; 74D1  배치 목록이 있는 뱅크 9
        call set_bank_A000              ; 74D3
        ld   hl,tbl_spawn_object_b      ; 74D6  뱅크 9의 지역별 주소표
        ld   a,(g_area)                 ; 74D9  지역 번호 = 표 색인 (0부터)
        call read_word_table_hl         ; 74DC  HL = 이 지역의 목록 주소
        ld   (g_spawn_list),hl          ; 74DF  나중에 항목을 읽을 때의 기준
        ld   a,003h                     ; 74E2  기본 뱅크 3으로 되돌림
        jp   set_bank_A000              ; 74E4

; ---- spawn_state_clear   74E7h  (파일 034E7h)
; 객체 B와 아이템을 모두 비우고 배치 색인과 배경 저장 칸 표시를 지운다. 파괴: A, BC, DE, HL
; 호출: stage_spawn_init, 뱅크 6 B1E7h와 B35Bh(엔딩). 객체는 첫 바이트(종류·상태)만 0으로 한다.
spawn_state_clear:
        xor  a                          ; 74E7
        ld   (g_spawn_index),a          ; 74E8  배치 목록의 처음부터
        ld   hl,g_enemyB                ; 74EB  객체 B 배열
        ld   de,00080h                  ; 74EE  칸 간격 80h
        ld   b,008h                     ; 74F1  8칸 모두
        call fill_zero_stride           ; 74F3  종류를 0으로 = 빈 칸
        ld   hl,g_items                 ; 74F6  아이템 배열
        ld   de,00010h                  ; 74F9  칸 간격 10h
        ld   b,010h                     ; 74FC  16칸 모두
        call fill_zero_stride           ; 74FE  상태를 0으로 = 빈 칸
        ld   hl,g_bg_save_slots         ; 7501  배경 저장 칸 사용 표시
        ld   bc,00017h                  ; 7504  18h바이트 (BC + 1)
        jp   mem_clear_bc_plus_1        ; 7507  24칸을 모두 반납

; ---- spawn_saved_obj_b_records   750Ah  (파일 0350Ah)
; g_saved_objb_recs의 3바이트 기록 두 개로 객체 B를 만들고 기록을 지운다. 호출하는 코드를 찾지 못함.
spawn_saved_obj_b_records:
        ld   hl,g_saved_objb_recs       ; 750A  기록 두 개의 시작
        call spawn_saved_obj_b_record   ; 750D  첫째 기록
        call spawn_saved_obj_b_record   ; 7510  둘째 기록 (첫 바이트가 0이면 HL이 그대로임)
        ld   hl,g_saved_objb_recs       ; 7513
        ld   bc,00005h                  ; 7516  6바이트 (BC + 1)
        jp   mem_clear_bc_plus_1        ; 7519  기록을 모두 지움

; ---- spawn_saved_obj_b_record   751Ch  (파일 0351Ch)
; 3바이트 기록 {값, Y, X} 하나로 객체 B 종류 2(문)를 만든다. 750Ah에서만 부르므로 도달하는 경로를 찾지 못함.
; 입력: HL = 기록. 출력: HL = 다음 기록(값이 0이면 그대로)
spawn_saved_obj_b_record:
        ld   a,002h                     ; 751C  종류는 항상 2
        ld   (g_spawn_kind),a           ; 751E
        ld   a,(hl)                     ; 7521  기록의 값 (+14h에 들어감)
        or   a                          ; 7522
        ret  z                          ; 7523  0 = 빈 기록
        inc  hl                         ; 7524
        ld   e,(hl)                     ; 7525  E = Y 좌표
        inc  hl                         ; 7526
        ld   d,(hl)                     ; 7527  D = X 좌표
        inc  hl                         ; 7528
        push hl                         ; 7529
        call spawn_obj_b_with_position  ; 752A  만들고 좌표를 덮어씀
        pop  hl                         ; 752D
        ret                             ; 752E

; ---- spawn_entry_compare_pos   752Fh  (파일 0352Fh)
; 배치 항목의 9비트 위치를 현재 위치와 비교한다.
; 입력: DE = 항목 워드, BC = 현재 위치. 출력: Z = 같음, 캐리 = 항목이 더 작음(이미 지남). 파괴: A
spawn_entry_compare_pos:
        ld   a,d                        ; 752F
        and  001h                       ; 7530  위치의 bit8만 남기고 종류를 제거
        cp   b                          ; 7532  상위 비트부터 비교
        ret  nz                         ; 7533  다르면 여기서 대소가 정해짐
        ld   a,e                        ; 7534
        cp   c                          ; 7535  하위 8비트 비교
        ret                             ; 7536

; ---- enemyB_update_all   7537h  (파일 03537h)
; 객체 B 8칸을 차례로 갱신한다.
; 호출: 뱅크 0 5C96h(플레이), 5CD5h(플레이어 사망 중), 뱅크 6 AF8Ch(엔딩). 파괴: 모든 주 레지스터
enemyB_update_all:
        ld   hl,g_enemyB                ; 7537  0번 칸부터
        ld   b,008h                     ; 753A  8칸
L_753C:
        ld   a,(hl)                     ; 753C  A = 종류
        or   a                          ; 753D
        jr   z,L_7547                   ; 753E  빈 칸은 건너뜀
        push bc                         ; 7540
        push hl                         ; 7541
        call enemyB_update              ; 7542  HL = 객체, A = 종류, B = 남은 칸 수
        pop  hl                         ; 7545
        pop  bc                         ; 7546
L_7547:
        ld   de,00080h                  ; 7547  다음 칸까지의 간격
        add  hl,de                      ; 754A
        djnz L_753C                     ; 754B
        ret                             ; 754D

; ---- enemyB_update   754Eh  (파일 0354Eh)
; 객체 B 하나를 스크롤만큼 내리고 종류별 갱신 루틴으로 점프한다.
; 입력: HL = 객체, A = 종류, B = 남은 칸 수(8~1). Y가 F0h~F3h가 되면 화면 아래로 나간 것으로 보고 없앤다.
; 새 객체의 Y는 F8h(화면 위 바깥)에서 시작하므로 이 범위에 걸리지 않는다.
enemyB_update:
        push hl                         ; 754E  IX = 객체
        pop  ix                         ; 754F
        ld   (ix+040h),b                ; 7551  +40h = 칸마다 다른 번호 8~1 (배경 저장 칸 번호로도 씀)
        ex   af,af'                     ; 7554  종류를 보조 A에 보관
        ld   a,(g_scroll_delta)         ; 7555  이번 틱에 움직인 스크롤 픽셀
        inc  l                          ; 7558  HL = 객체 +3 (Y)
        inc  l                          ; 7559
        inc  l                          ; 755A
        add  a,(hl)                     ; 755B  Y += 스크롤
        ld   (hl),a                     ; 755C
        sub  0f0h                       ; 755D  화면 아래 경계 F0h 기준
        cp   004h                       ; 755F  F0h~F3h인지 검사
        jr   c,L_75D1                   ; 7561  화면을 벗어남: 칸을 비움
        ex   af,af'                     ; 7563  종류를 되찾음
        dec  a                          ; 7564  표는 종류 1부터 시작
        call jump_inline_table          ; 7565  바로 뒤의 주소표로 점프 (돌아오지 않음)

; ---- tbl_obj_b_update_by_kind   7568h-75A5h  (파일 03568h, 62바이트)
; 객체 B 갱신 주소표. 종류 1~1Fh, 색인 = 종류 - 1. enemyB_update의 jump_inline_table이 읽는다.
; 종류 9는 뱅크 6의 주소라서 엔딩에서만 맞다. 종류 0Ch~0Eh는 같은 루틴, 10h는 0Ah와 같은 루틴이다.
; 종류 7과 11h~1Fh는 비어 있다(obj_b_upd_none).
tbl_obj_b_update_by_kind:
        dw objB_upd_01                  ; 7568  종류 1: 가림 영역
        dw objB_upd_02                  ; 756A  종류 2: 영목으로 여는 문
        dw objB_upd_03                  ; 756C  종류 3: 보스가 준 영목으로 여는 문
        dw objB_upd_04                  ; 756E  종류 4: 보스 구역 입구
        dw objB_upd_05                  ; 7570  종류 5: 보스 구역 출구
        dw objB_upd_06                  ; 7572  종류 6: 순간이동 블록
        dw obj_b_upd_none               ; 7574  종류 7: 없음
        dw objB_upd_08                  ; 7576  종류 8: 뿔 달린 큰 가면
        dw objB_upd_09                  ; 7578  [8] 종류 9 = 엔딩의 불사조. 뱅크 6이 A000h에 있을 때 실행
        dw objB_upd_10                  ; 757A  [9]
        dw objB_upd_11                  ; 757C  [10]
        dw objB_upd_12                  ; 757E  [11]
        dw objB_upd_12                  ; 7580  [12]
        dw objB_upd_12                  ; 7582  [13]
        dw objB_upd_15                  ; 7584  [14]
        dw objB_upd_10                  ; 7586  [15]
        dw obj_b_upd_none               ; 7588  [16]
        dw obj_b_upd_none               ; 758A  [17]
        dw obj_b_upd_none               ; 758C  [18]
        dw obj_b_upd_none               ; 758E  [19]
        dw obj_b_upd_none               ; 7590  [20]
        dw obj_b_upd_none               ; 7592  [21]
        dw obj_b_upd_none               ; 7594  [22]
        dw obj_b_upd_none               ; 7596  [23]
        dw obj_b_upd_none               ; 7598  [24]
        dw obj_b_upd_none               ; 759A  [25]
        dw obj_b_upd_none               ; 759C  [26]
        dw obj_b_upd_none               ; 759E  [27]
        dw obj_b_upd_none               ; 75A0  [28]
        dw obj_b_upd_none               ; 75A2  [29]
        dw obj_b_upd_none               ; 75A4  [30]

; ---- obj_b_upd_none   75A6h  (파일 035A6h)
; 표의 빈 종류가 오는 곳. 아무것도 하지 않는다.
obj_b_upd_none:
        ret                             ; 75A6

; ---- obj_b_replay_scroll_all   75A7h  (파일 035A7h)
; 초기 배치를 재생할 때 살아 있는 객체 B를 모두 한 행(8픽셀) 내린다. 호출: spawn_restore_window.
obj_b_replay_scroll_all:
        ld   hl,g_enemyB                ; 75A7  0번 칸부터
        ld   b,008h                     ; 75AA  8칸
L_75AC:
        ld   a,(hl)                     ; 75AC
        or   a                          ; 75AD
        jr   z,L_75B7                   ; 75AE  빈 칸은 건너뜀
        push hl                         ; 75B0
        push bc                         ; 75B1
        call obj_b_replay_scroll_8px    ; 75B2  8픽셀 내리고 화면을 벗어나면 비움
        pop  bc                         ; 75B5
        pop  hl                         ; 75B6
L_75B7:
        ld   de,00080h                  ; 75B7  다음 칸까지의 간격
        add  hl,de                      ; 75BA
        djnz L_75AC                     ; 75BB
        ret                             ; 75BD

; ---- obj_b_replay_scroll_8px   75BEh  (파일 035BEh)
; 객체 B 하나의 Y에 8을 더한다. 결과가 F0h~F8h이면 화면을 벗어난 것이므로 칸을 비운다.
; 입력: HL = 객체. 파괴: A, HL (칸을 비울 때는 B, DE도)
obj_b_replay_scroll_8px:
        ld   a,008h                     ; 75BE  타일 한 행 = 8픽셀
        inc  l                          ; 75C0  HL = 객체 +3 (Y)
        inc  l                          ; 75C1
        inc  l                          ; 75C2
        add  a,(hl)                     ; 75C3
        ld   (hl),a                     ; 75C4  Y를 8 늘림
        sub  0f0h                       ; 75C5  화면 아래 경계 F0h 기준
        cp   009h                       ; 75C7  F0h~F8h인지 검사
        jr   c,L_75D1                   ; 75C9  벗어났으면 해제
        ret                             ; 75CB

; ---- obj_b_free   75CCh  (파일 035CCh)
; 객체 B를 없앤다. 입력: IX = 객체. 호출: 뱅크 2, 3, 6의 객체 B 처리. 파괴: A, B, DE, HL
; 실제 효과는 종류 바이트를 0으로 만드는 것뿐이다. 이미 그려진 배경 그림은 지우지 않는다.
obj_b_free:
        push ix                         ; 75CC  HL = 객체
        pop  hl                         ; 75CE
        jr   L_75D4                     ; 75CF  종류를 지우는 곳으로

; 화면을 벗어난 경우의 입구. HL이 객체 +3을 가리키므로 처음으로 되돌린다.
L_75D1:
        dec  l                          ; 75D1  +3에서 객체의 시작으로
        dec  l                          ; 75D2
        dec  l                          ; 75D3

; 종류를 지우고 부품 4개를 훑는다. 이 루프는 메모리를 바꾸지 않으며 의도대로 동작하지 않는다.
; RET Z가 LD 뒤에 있어 부품 종류가 아니라 앞 명령의 Z를 본다. bit6이 없는 부품을 만나면 다음 부품에서 끝난다.
L_75D4:
        ld   (hl),000h                  ; 75D4  종류 0 = 빈 칸
        set  5,l                        ; 75D6  HL = 객체 +20h (첫 부품)
        ld   de,00008h                  ; 75D8  부품 하나의 길이
        ld   b,004h                     ; 75DB  부품은 최대 4개
L_75DD:
        ld   a,(hl)                     ; 75DD  부품의 종류
        ret  z                          ; 75DE  LD는 플래그를 바꾸지 않으므로 앞에서 남은 Z로 판정
        and  040h                       ; 75DF  bit6: 배경을 저장해 둔 부품
        jr   z,L_75ED                   ; 75E1  저장한 배경이 없음
        push bc                         ; 75E3
        push hl                         ; 75E4
        call obj_b_free_part_noop       ; 75E5  A = 40h로 부르므로 항상 바로 돌아옴
        pop  hl                         ; 75E8
        pop  bc                         ; 75E9
        ld   de,00004h                  ; 75EA  부품 길이의 절반이라 다음 부품이 아닌 +4를 가리킴
L_75ED:
        add  hl,de                      ; 75ED  다음 검사 위치
        djnz L_75DD                     ; 75EE
        ret                             ; 75F0

; ---- dec_cb44   75F1h  (파일 035F1h)
; g_unused_cb44를 1 줄인다. 호출하는 코드를 찾지 못했고 다른 쓰임도 없다.
dec_cb44:
        ld   a,(g_unused_cb44)          ; 75F1
        dec  a                          ; 75F4
        ld   (g_unused_cb44),a          ; 75F5  감소한 값 저장
        ret                             ; 75F8

; ---- obj_b_free_part_noop   75F9h  (파일 035F9h)
; 없앨 부품이 47h(배경 복원 대기)이면 뒷정리를 하려던 루틴으로 보인다(추정). 실제로는 아무 효과가 없다.
; 호출자는 75E5h뿐이다. 이때 A = 40h라서 비교가 항상 어긋나고, 점프하는 곳도 RET 하나뿐이다.
obj_b_free_part_noop:
        xor  047h                       ; 75F9  A = 47h이면 0이 됨
        and  00fh                       ; 75FB  하위 4비트만 비교
        ret  nz                         ; 75FD  A = 40h이면 7이 남아 항상 여기서 복귀
        jp   obj_b_part_draw_none_kind10; 75FE  대상은 RET뿐인 루틴

; ---- enemyB_draw_all   7601h  (파일 03601h)
; 객체 B 8칸의 그림 부품 가운데 다시 그릴 것을 그린다.
; 호출: 뱅크 0 5C99h, 5CD8h, 뱅크 6 AF8Fh. 항상 enemyB_update_all 바로 다음이다.
enemyB_draw_all:
        ld   hl,g_enemyB                ; 7601  0번 칸부터
        ld   b,008h                     ; 7604  8칸
L_7606:
        ld   a,(hl)                     ; 7606
        or   a                          ; 7607
        jr   z,L_7611                   ; 7608  빈 칸은 건너뜀
        push hl                         ; 760A
        push bc                         ; 760B
        call obj_b_draw_parts           ; 760C  HL = 객체
        pop  bc                         ; 760F
        pop  hl                         ; 7610
L_7611:
        ld   de,00080h                  ; 7611  다음 칸까지의 간격
        add  hl,de                      ; 7614
        djnz L_7606                     ; 7615
        ret                             ; 7617

; ---- obj_b_draw_parts   7618h  (파일 03618h)
; 객체 B 하나의 부품(최대 4개)을 훑어 다시 그리기 표시(bit7)가 있는 것만 그린다. 입력: HL = 객체.
; 부품 8바이트(객체 +20h부터): 종류, dy, dx, 높이, 너비, 원본 Y, 원본 X, 저장 칸 번호.
; 종류 0은 목록의 끝이다. 객체 좌표는 E900h(여기서는 g_password_print_pos와 다른 용도)에 둔다.
obj_b_draw_parts:
        push hl                         ; 7618  IX = 객체 (배경 저장에서 +40h를 읽음)
        pop  ix                         ; 7619
        inc  l                          ; 761B  HL = 객체 +3
        inc  l                          ; 761C
        inc  l                          ; 761D
        ld   e,(hl)                     ; 761E  E = 객체 Y
        inc  l                          ; 761F  HL = 객체 +5
        inc  l                          ; 7620
        ld   d,(hl)                     ; 7621  D = 객체 X
        ld   (g_password_print_pos),de  ; 7622  E900h = 객체 Y, E901h = 객체 X
        ld   de,0001bh                  ; 7626  +5에서 +20h까지의 거리
        ld   b,004h                     ; 7629  부품은 최대 4개

; 부품 하나를 검사한다. 두 번째부터는 DE = 8이다.
L_762B:
        add  hl,de                      ; 762B  HL = 다음 부품
        ld   a,(hl)                     ; 762C  부품의 종류
        or   a                          ; 762D
        ret  z                          ; 762E  0 = 목록 끝
        jp   p,L_7639                   ; 762F  bit7 = 0: 이번에는 그리지 않음
        push hl                         ; 7632
        push bc                         ; 7633
        call obj_b_part_draw_dispatch   ; 7634  종류별로 그림
        pop  bc                         ; 7637  처리 루틴이 EXX 상태를 바꿔도 스택에서 되찾음
        pop  hl                         ; 7638
L_7639:
        ld   de,00008h                  ; 7639  부품 하나의 길이
        djnz L_762B                     ; 763C
        ret                             ; 763E

; ---- obj_b_part_draw_dispatch   763Fh  (파일 0363Fh)
; 부품 종류의 하위 4비트로 그리기 방법을 골라 점프한다. 다시 그리기 표시(bit7)는 여기서 지워진다.
; 입력: A = 부품 종류, HL = 부품. 처리 루틴에는 보조 HL = 부품 +1(dy)로 넘어간다.
obj_b_part_draw_dispatch:
        and  00fh                       ; 763F  그리기 방법 1~12
        ret  z                          ; 7641  0이면 그릴 것이 없음
        ld   (hl),a                     ; 7642  bit4~7을 지워 저장 (bit7 = 다시 그리기 표시)
        inc  hl                         ; 7643  부품 +1 = dy
        dec  a                          ; 7644  표는 1부터 시작
        exx                             ; 7645  부품 주소를 보조 레지스터에 보관
        call jump_inline_table          ; 7646  바로 뒤의 주소표로 점프 (돌아오지 않음)

; ---- tbl_obj_b_part_draw   7649h-7660h  (파일 03649h, 24바이트)
; 부품 그리기 주소표 12개. 색인 = 종류의 하위 4비트 - 1. obj_b_part_draw_dispatch가 읽는다.
; 뒤쪽: 9와 0Ah = 하는 일 없음, 0Bh = 단색 사각형, 0Ch = 배경 타일 채우기. 0Dh~0Fh는 표를 벗어난다.
tbl_obj_b_part_draw:
        dw obj_b_part_draw_none         ; 7649  1: 하는 일 없음
        dw obj_b_part_save_bg           ; 764B  2: 배경을 저장
        dw obj_b_part_copy_page1        ; 764D  3: 페이지 1에서 그대로 복사
        dw obj_b_part_copy_page1_transparent    ; 764F  4: 페이지 1에서 투명색을 빼고 복사
        dw obj_b_part_draw_scan_only            ; 7651  5: 화면을 바꾸지 않음
        dw obj_b_part_draw_scan_only            ; 7653  6: 5와 같음
        dw obj_b_part_restore_bg        ; 7655  7: 저장한 배경을 복원
        dw obj_b_part_copy_page1        ; 7657  8: 3과 같음
        dw obj_b_part_draw_none_kind9           ; 7659  [8]
        dw obj_b_part_draw_none_kind10          ; 765B  [9]
        dw obj_b_part_fill_rect         ; 765D  [10]
        dw obj_b_part_fill_ring         ; 765F  [11]

; ---- obj_b_part_draw_none   7661h  (파일 03661h)
; 부품 종류 1: 아무것도 그리지 않는다.
obj_b_part_draw_none:
        ret                             ; 7661

; ---- obj_b_part_save_bg   7662h  (파일 03662h)
; 부품 종류 2: 부품이 덮을 화면 영역을 VRAM 페이지 1의 저장 칸에 복사한다.
; 부품을 47h(종류 7 = 복원, bit7 꺼짐)로 바꾸고 화면 위치, 저장 위치, 칸 번호를 적어 둔다.
; 저장 칸 번호는 객체 +40h이며 g_bg_save_slots의 사용 표시는 켜지 않는다.
obj_b_part_save_bg:
        exx                             ; 7662  HL = 부품 +1
        push hl                         ; 7663
        exx                             ; 7664  보조 쪽에서 저장 위치를 계산
        call bg_save_vram_pos_from_ix40 ; 7665  L = 저장 칸 번호, DE = 저장 위치 (D = X, E = Y)
        exx                             ; 7668  부품 주소를 다시 보관
        pop  hl                         ; 7669
        push hl                         ; 766A
        exx                             ; 766B
        push hl                         ; 766C  저장 칸 번호를 보관
        push de                         ; 766D  저장 위치를 보관
        exx                             ; 766E  HL = 부품 +1
        call obj_b_part_read_copy_params; 766F  DE = 화면 위치, BC = 크기
        ld   a,004h                     ; 7672  원본 페이지 0, 대상 페이지 1
        ex   de,hl                      ; 7674  HL = 화면 위치 (복사 원본)
        pop  de                         ; 7675  DE = 저장 위치 (복사 대상)
        push de                         ; 7676
        push hl                         ; 7677  화면 위치를 뒤에서 쓰려고 보관
        call vdp_copy_rect_wrap_sy      ; 7678  원본 Y가 256을 넘으면 둘로 나누어 복사
        pop  bc                         ; 767B  BC = 화면 위치 (B = X, C = Y)
        pop  de                         ; 767C  DE = 저장 위치
        pop  hl                         ; 767D
        ld   a,l                        ; 767E  A = 저장 칸 번호
        pop  hl                         ; 767F  HL = 부품 +1
        dec  l                          ; 7680
        ld   (hl),047h                  ; 7681  종류 7(복원) + bit6(배경을 저장해 둠)
        inc  l                          ; 7683
        ld   (hl),c                     ; 7684  dy 자리에 VRAM Y (스크롤이 더해진 값)
        inc  l                          ; 7685
        ld   (hl),b                     ; 7686  dx 자리에 화면 X
        inc  l                          ; 7687  높이와 너비는 그대로 둠
        inc  l                          ; 7688
        inc  l                          ; 7689
        ld   (hl),e                     ; 768A  원본 Y 자리에 저장 위치 Y
        inc  l                          ; 768B
        ld   (hl),d                     ; 768C  원본 X 자리에 저장 위치 X
        inc  l                          ; 768D
        ld   (hl),a                     ; 768E  마지막 바이트에 저장 칸 번호
        ret                             ; 768F

; ---- obj_b_part_copy_page1   7690h  (파일 03690h)
; 부품 종류 3과 8: VRAM 페이지 1의 그림을 화면에 그대로 복사한다.
obj_b_part_copy_page1:
        exx                             ; 7690  HL = 부품 +1
        call obj_b_part_read_copy_params; 7691  DE = 화면 위치, BC = 크기, HL = 원본
        ld   a,001h                     ; 7694  원본 페이지 1, 대상 페이지 0
        jp   vdp_copy_rect_wrap_dy      ; 7696  대상 Y가 256을 넘으면 둘로 나누어 복사

; ---- obj_b_part_copy_page1_transparent   7699h  (파일 03699h)
; 부품 종류 4: VRAM 페이지 1의 그림을 투명색(색 0)을 빼고 복사한다.
obj_b_part_copy_page1_transparent:
        exx                             ; 7699  HL = 부품 +1
        call obj_b_part_read_copy_params; 769A  DE = 화면 위치, BC = 크기, HL = 원본
        ld   a,048h                     ; 769D  원본 페이지 1, 대상 페이지 0, 논리 연산 TIMP
        jp   vdp_copy_logical_wrap_dy   ; 769F  LMMM 복사 (Y가 넘으면 둘로 나눔)

; ---- obj_b_part_draw_scan_only   76A2h  (파일 036A2h)
; 부품 종류 5와 6: 76F8h의 검색으로 간다. EXX 없이 가므로 HL은 부품이 아니라 이 코드의 주소이다.
; 메모리나 화면을 바꾸지 않으므로 효과가 없다.
obj_b_part_draw_scan_only:
        jr   L_76F8                     ; 76A2  읽기만 하는 검색 루프

; ---- obj_b_part_restore_bg   76A4h  (파일 036A4h)
; 부품 종류 7: 저장해 둔 배경을 화면에 되돌리고 저장 칸을 반납한다.
; 7662h가 적은 VRAM 위치를 그대로 쓰므로 객체의 현재 좌표나 스크롤을 더하지 않는다.
obj_b_part_restore_bg:
        exx                             ; 76A4  HL = 부품 +1
        ld   e,(hl)                     ; 76A5  E = 저장해 둔 VRAM Y
        inc  l                          ; 76A6
        ld   d,(hl)                     ; 76A7  D = 화면 X
        inc  l                          ; 76A8
        ld   c,(hl)                     ; 76A9  C = 높이
        inc  l                          ; 76AA
        ld   b,(hl)                     ; 76AB  B = 너비
        inc  l                          ; 76AC
        push de                         ; 76AD  화면 위치를 보관
        ld   e,(hl)                     ; 76AE  저장 위치 Y
        inc  l                          ; 76AF
        ld   d,(hl)                     ; 76B0  저장 위치 X
        inc  l                          ; 76B1
        ld   a,(hl)                     ; 76B2  저장 칸 번호
        ex   de,hl                      ; 76B3  HL = 저장 위치 (복사 원본)
        pop  de                         ; 76B4  DE = 화면 위치 (복사 대상)
        push af                         ; 76B5
        ld   a,001h                     ; 76B6  원본 페이지 1, 대상 페이지 0
        call vdp_copy_rect_wrap_dy      ; 76B8  배경 복원
        pop  af                         ; 76BB
        or   080h                       ; 76BC  칸 번호를 CB80h 배열의 하위 주소로
        ld   l,a                        ; 76BE
        ld   h,0cbh                     ; 76BF  사용 표시 배열의 페이지 CBh
        ld   (hl),000h                  ; 76C1  0 = 빈 저장 칸
        ret                             ; 76C3

; ---- obj_b_part_draw_none_kind9   76C4h  (파일 036C4h)
; 부품 종류 9: 아무것도 하지 않는다.
obj_b_part_draw_none_kind9:
        ret                             ; 76C4

; ---- obj_b_part_draw_none_kind10   76C5h  (파일 036C5h)
; 부품 종류 0Ah: 아무것도 하지 않는다. 75FEh의 점프 대상이기도 하다.
obj_b_part_draw_none_kind10:
        ret                             ; 76C5

; ---- bg_save_slot_free_from_part   76C6h  (파일 036C6h)
; 부품의 마지막 바이트에 적힌 저장 칸을 반납한다. 입력: HL = 부품. 호출하는 코드를 찾지 못함.
; 76A4h의 끝과 달리 칸 번호에 80h를 더하지 않으므로, 80h가 이미 붙은 번호라야 맞는다.
bg_save_slot_free_from_part:
        ld   a,l                        ; 76C6
        add  a,007h                     ; 76C7  부품 +7 = 저장 칸 번호
        ld   l,a                        ; 76C9
        ld   l,(hl)                     ; 76CA  칸 번호를 하위 주소로
        ld   h,0cbh                     ; 76CB  사용 표시 배열의 페이지 CBh
        ld   (hl),000h                  ; 76CD  0 = 빈 저장 칸
        ret                             ; 76CF

; ---- obj_b_part_fill_rect   76D0h  (파일 036D0h)
; 부품 종류 0Bh: 사각형을 한 가지 색으로 칠한다. 원본 X 자리의 바이트가 색이다.
obj_b_part_fill_rect:
        exx                             ; 76D0  HL = 부품 +1
        call obj_b_part_read_copy_params; 76D1  DE = 화면 위치, BC = 크기, HL = 원본 필드
        ex   de,hl                      ; 76D4  HL = 화면 위치, D = 원본 X 필드
        ld   a,d                        ; 76D5  색 바이트 (두 픽셀)
        ld   d,000h                     ; 76D6  대상 페이지 0
        jp   vdp_fill_rect_wrap_dy      ; 76D8  대상 Y가 256을 넘으면 둘로 나누어 칠함

; ---- obj_b_part_fill_ring   76DBh  (파일 036DBh)
; 부품 종류 0Ch: 배경 타일 링 버퍼의 사각형을 한 타일로 채운다. 원본 Y 자리의 바이트가 타일 번호이다.
; 화면 그림이 아니라 지형 판정에 쓰는 지도 자료를 바꾼다.
obj_b_part_fill_ring:
        exx                             ; 76DB  HL = 부품 +1
        call obj_b_part_read_copy_params; 76DC  DE = 화면 위치, BC = 크기, L = 타일 번호
        ld   a,(g_vscroll_px)           ; 76DF  앞에서 더한 세로 스크롤
        neg                             ; 76E2  부호를 바꿈
        add  a,e                        ; 76E4  스크롤을 빼서 화면 기준 Y로 되돌림
        ld   e,a                        ; 76E5
        ld   a,b                        ; 76E6  너비 (픽셀)
        rrca                            ; 76E7  8로 나눔
        rrca                            ; 76E8
        rrca                            ; 76E9
        and  01fh                       ; 76EA  너비 (타일 수)
        ld   b,a                        ; 76EC
        ld   a,c                        ; 76ED  높이 (픽셀)
        rrca                            ; 76EE  8로 나눔
        rrca                            ; 76EF
        rrca                            ; 76F0
        and  01fh                       ; 76F1  높이 (타일 수)
        ld   c,a                        ; 76F3
        ld   a,l                        ; 76F4  채울 타일 번호
        jp   ring_fill_tile_rect        ; 76F5  ring_fill_tile_rect가 스크롤을 다시 더함

; HL부터 4바이트 간격으로 B개를 읽어 A 이하인 첫 바이트를 찾는다.
; 부품 종류 5·6에서만 오고, 결과를 쓰는 곳이 없다.
L_76F8:
        ld   de,00004h                  ; 76F8  읽는 간격 4바이트
L_76FB:
        cp   (hl)                       ; 76FB
        ret  nc                         ; 76FC  값이 A 이하이면 끝
        add  hl,de                      ; 76FD  다음 바이트
        djnz L_76FB                     ; 76FE
        ret                             ; 7700

; ---- bg_save_alloc_vram_pos   7701h  (파일 03701h)
; 16x16 배경 저장 칸을 하나 잡고 그 칸의 VRAM 위치를 구한다.
; 출력: Z = 성공(L = 칸의 하위 주소 80h~97h, D = X, E = Y), NZ = 빈 칸 없음. 호출: 아이템 표시(7B3Eh).
bg_save_alloc_vram_pos:
        call bg_save_slot_alloc         ; 7701  빈 저장 칸을 잡음
        ret  nz                         ; 7704  빈 칸이 없음
        jr   L_770B                     ; 7705  L로 위치를 계산

; ---- bg_save_vram_pos_from_ix40   7707h  (파일 03707h)
; 객체 B의 +40h(1~8)를 저장 칸 번호로 삼아 VRAM 위치를 구한다. 호출: obj_b_part_save_bg.
; 출력: L = 칸 번호, D = X, E = Y(페이지 1), Z. 파괴: A, C
bg_save_vram_pos_from_ix40:
        ld   a,(ix+040h)                ; 7707  갱신 때 적은 칸 번호 8~1
        ld   l,a                        ; 770A  이 번호를 저장 칸으로 사용

; 칸 번호 n을 위치로 바꾼다. X = (n / 2) x 16, Y = C0h 또는 D0h(n이 홀수). n의 bit7은 계산에서 사라진다.
L_770B:
        ld   a,l                        ; 770B  L = 칸 번호
        add  a,a                        ; 770C  세 번 두 배로: 번호 x 8
        add  a,a                        ; 770D
        add  a,a                        ; 770E
        ld   c,a                        ; 770F  번호 x 8을 보관
        and  0f0h                       ; 7710  짝수 부분 x 8 = (번호 / 2) x 16
        ld   d,a                        ; 7712  D = 저장 칸 X
        ld   a,c                        ; 7713
        and  008h                       ; 7714  번호의 bit0
        add  a,a                        ; 7716  홀수 칸이면 16픽셀 아래
        add  a,0c0h                     ; 7717  저장 영역의 첫 Y = C0h
        ld   e,a                        ; 7719  E = 저장 칸 Y
        xor  a                          ; 771A  Z = 성공
        ret                             ; 771B

; ---- bg_save_slot_alloc   771Ch  (파일 0371Ch)
; 배경 저장 칸 24개를 뒤(CB97h)에서부터 살펴 빈 칸을 잡는다.
; 출력: Z = 성공(HL = 칸), NZ = 모두 사용 중. 파괴: A, B, HL
; 객체 B는 표시 없이 앞쪽 칸(1~8)을 쓰므로 뒤에서부터 잡아 겹침을 피하는 것으로 보인다(추정).
bg_save_slot_alloc:
        ld   hl,g_bg_save_slots_last    ; 771C  마지막 칸부터
        ld   b,018h                     ; 771F  칸 수 24
        xor  a                          ; 7721
L_7722:
        cp   (hl)                       ; 7722  0 = 빈 칸
        jr   z,L_7729                   ; 7723
        dec  hl                         ; 7725  앞 칸으로
        djnz L_7722                     ; 7726
        ret                             ; 7728  NZ = 빈 칸 없음
L_7729:
        ld   (hl),001h                  ; 7729  사용 중으로 표시 (Z는 유지됨)
        ret                             ; 772B

; ---- fill_32_bytes_with_c   772Ch  (파일 0372Ch)
; HL부터 32바이트를 C로 채운다. 호출하는 코드를 찾지 못함.
fill_32_bytes_with_c:
        ld   b,020h                     ; 772C  32바이트
L_772E:
        ld   (hl),c                     ; 772E  채우는 값
        inc  hl                         ; 772F
        djnz L_772E                     ; 7730
        ret                             ; 7732

; ---- find_stride_entry_above_a   7733h  (파일 03733h)
; HL부터 DE 간격으로 B개를 읽어 A보다 큰 첫 항목을 찾는다. 캐리 = 찾음. 호출하는 코드를 찾지 못함.
find_stride_entry_above_a:
        cp   (hl)                       ; 7733
        ret  c                          ; 7734  항목이 A보다 크면 끝
        add  hl,de                      ; 7735  다음 항목
        djnz find_stride_entry_above_a  ; 7736
        ret                             ; 7738

; ---- obj_b_part_read_copy_params   7739h  (파일 03739h)
; 부품의 필드를 VDP 복사에 쓸 값으로 바꾼다.
; 입력: HL = 부품 +1, E900h/E901h = 객체 Y/X. 파괴: A
; 출력: E = VRAM Y(세로 스크롤 포함), D = X, C = 높이, B = 너비, L = 원본 Y, H = 원본 X
obj_b_part_read_copy_params:
        ld   a,(g_password_print_pos)   ; 7739  객체 Y
        add  a,(hl)                     ; 773C  dy를 더함
        ld   e,a                        ; 773D
        ld   a,(g_vscroll_px)           ; 773E  세로 스크롤
        add  a,e                        ; 7741  화면 Y를 VRAM Y로 (256에서 돌아감)
        ld   e,a                        ; 7742
        inc  l                          ; 7743  부품 +2 = dx
        ld   a,(0e901h)                 ; 7744  객체 X
        add  a,(hl)                     ; 7747  dx를 더함
        ld   d,a                        ; 7748  D = 화면 X
        inc  l                          ; 7749
        ld   c,(hl)                     ; 774A  부품 +3 = 높이
        inc  l                          ; 774B
        ld   b,(hl)                     ; 774C  부품 +4 = 너비
        inc  l                          ; 774D
        push de                         ; 774E  화면 위치를 보관
        ld   e,(hl)                     ; 774F  부품 +5 = 원본 Y
        inc  l                          ; 7750
        ld   d,(hl)                     ; 7751  부품 +6 = 원본 X
        ex   de,hl                      ; 7752  HL = 원본 위치
        pop  de                         ; 7753  DE = 화면 위치
        ret                             ; 7754

; ---- enemy_shot_update_all   7755h  (파일 03755h)
; 적 탄 8개를 움직이고, 지형에 막히거나 화면을 벗어난 탄을 없앤다.
; 호출: 뱅크 0 5C81h(플레이), 5CC3h(플레이어 사망 중). 파괴: 모든 주 레지스터, IX
; 탄 칸: +0 종류, +2 Y, +4 X, +6 이동 여부, +7 vy, +9 vx, +0Bh 가속 여부, +0Ch ay, +0Eh ax, +11h 지형 무시.
; 좌표, 속도, 가속도는 모두 8.8 고정소수점 워드이다.
enemy_shot_update_all:
        ld   ix,g_enemy_shots           ; 7755  적 탄 배열
        ld   b,008h                     ; 7759  8칸
L_775B:
        ld   a,(ix+000h)                ; 775B  +0 = 탄 종류
        and  a                          ; 775E
        jp   z,L_77F9                   ; 775F  0 = 빈 칸
        push bc                         ; 7762
        bit  0,(ix+00bh)                ; 7763  +0Bh bit0 = 가속 사용
        jr   z,L_778F                   ; 7767  가속하지 않는 탄
        ld   e,(ix+00ch)                ; 7769  DE = Y 가속도
        ld   d,(ix+00dh)                ; 776C
        ld   l,(ix+007h)                ; 776F  HL = Y 속도
        ld   h,(ix+008h)                ; 7772
        add  hl,de                      ; 7775  Y 속도 += Y 가속도
        ld   (ix+007h),l                ; 7776  새 Y 속도 저장
        ld   (ix+008h),h                ; 7779
        ld   e,(ix+00eh)                ; 777C  DE = X 가속도
        ld   d,(ix+00fh)                ; 777F
        ld   l,(ix+009h)                ; 7782  HL = X 속도
        ld   h,(ix+00ah)                ; 7785
        add  hl,de                      ; 7788  X 속도 += X 가속도
        ld   (ix+009h),l                ; 7789  새 X 속도 저장
        ld   (ix+00ah),h                ; 778C

; 속도를 좌표에 더한다.
L_778F:
        bit  0,(ix+006h)                ; 778F  +6 bit0 = 이동 사용
        jr   z,L_77BB                   ; 7793  움직이지 않는 탄
        ld   e,(ix+007h)                ; 7795  DE = Y 속도
        ld   d,(ix+008h)                ; 7798
        ld   l,(ix+002h)                ; 779B  HL = Y 좌표 (8.8)
        ld   h,(ix+003h)                ; 779E
        add  hl,de                      ; 77A1  Y += Y 속도
        ld   (ix+002h),l                ; 77A2  새 Y 저장
        ld   (ix+003h),h                ; 77A5
        ld   e,(ix+009h)                ; 77A8  DE = X 속도
        ld   d,(ix+00ah)                ; 77AB
        ld   l,(ix+004h)                ; 77AE  HL = X 좌표 (8.8)
        ld   h,(ix+005h)                ; 77B1
        add  hl,de                      ; 77B4  X += X 속도
        ld   (ix+004h),l                ; 77B5  새 X 저장
        ld   (ix+005h),h                ; 77B8

; 탄을 없앨 조건을 검사한다. 지형 다음에 화면 경계를 본다.
L_77BB:
        bit  0,(ix+011h)                ; 77BB  +11h bit0 = 지형을 무시하는 탄
        jr   nz,L_77CC                  ; 77BF  벽을 통과하는 탄은 지형 검사를 생략
        ld   e,(ix+003h)                ; 77C1  E = Y 정수부
        ld   d,(ix+005h)                ; 77C4  D = X 정수부
        call terrain_shot_block_at      ; 77C7  캐리 = 탄을 막는 지형 (타일 속성 bit2)
        jr   c,L_77DE                   ; 77CA  벽에 맞음: 제거
L_77CC:
        ld   a,(ix+003h)                ; 77CC  Y 정수부
        cp   0dfh                       ; 77CF  화면 아래쪽 경계
        jr   nc,L_77DE                  ; 77D1  Y >= DFh: 제거 (위로 넘어간 값도 포함)
        ld   a,(ix+005h)                ; 77D3  X 정수부
        cp   0f8h                       ; 77D6  오른쪽 경계
        jr   nc,L_77DE                  ; 77D8  X >= F8h: 제거
        cp   007h                       ; 77DA  왼쪽 경계
        jr   nc,L_77F8                  ; 77DC  X >= 7: 화면 안이므로 유지

; 탄을 없애고 쓰던 스프라이트를 화면 밖으로 보낸다.
L_77DE:
        xor  a                          ; 77DE
        ld   (ix+000h),a                ; 77DF  종류 0 = 빈 칸
        push ix                         ; 77E2  HL = 탄 칸의 시작
        pop  hl                         ; 77E4
        set  5,l                        ; 77E5  +20h = 스프라이트 수
        ld   b,(hl)                     ; 77E7
        inc  l                          ; 77E8  +21h = 첫 스프라이트 항목 (5바이트씩)
L_77E9:
        ld   a,(hl)                     ; 77E9  항목의 첫 바이트 = 속성 버퍼 안의 거리
        ld   de,g_sprite_attrs_enemyA   ; 77EA  거리의 기준은 E628h (10번 스프라이트)
        add  a,e                        ; 77ED
        ld   e,a                        ; 77EE  DE = 이 스프라이트의 Y 주소
        ld   a,0e0h                     ; 77EF  E0h = 숨김이자 빈 스프라이트 표시
        ld   (de),a                     ; 77F1  스프라이트 반납
        ld   a,l                        ; 77F2
        add  a,005h                     ; 77F3  다음 5바이트 항목
        ld   l,a                        ; 77F5
        djnz L_77E9                     ; 77F6  이 탄의 스프라이트를 모두 반납
L_77F8:
        pop  bc                         ; 77F8
L_77F9:
        ld   de,00080h                  ; 77F9  다음 탄 칸까지의 간격
        add  ix,de                      ; 77FC
        dec  b                          ; 77FE
        jp   nz,L_775B                  ; 77FF  8칸을 모두 처리
        ret                             ; 7802

; ---- enemy_fire_at_obj_not_near   7803h  (파일 03803h)
; 가까이에서 쏘기 허용(g_shot_near_ok)을 끄고 enemy_fire_at_obj로 이어진다.
; 호출: 뱅크 3 A4E5h(타입 0Fh)와 A888h(랭크 0Ch 이상의 사격).
enemy_fire_at_obj_not_near:
        xor  a                          ; 7803
        ld   (g_shot_near_ok),a         ; 7804  플레이어가 가까우면 쏘지 않게 함

; ---- enemy_fire_at_obj   7807h  (파일 03807h)
; 객체의 현재 위치에서 탄을 쏜다. 탄 종류는 객체 타입으로 tbl_shot_kind_base에서 고른다.
; 입력: IX = 쏘는 객체 A. HL과 DE는 넘겨받은 값이 속도 칸에 들어가지만 종류 2와 4는 다시 계산한다.
; 호출: fire_timer_tick, 뱅크 2와 3의 적 처리.
enemy_fire_at_obj:
        ld   c,(ix+003h)                ; 7807  C = 발사 Y
        ld   b,(ix+005h)                ; 780A  B = 발사 X
        ld   a,(ix+000h)                ; 780D  쏘는 객체의 타입
        ld   (0e80fh),a                 ; 7810  기록만 함 (읽는 코드를 찾지 못함)
        push af                         ; 7813  타입을 스택으로 넘김
        xor  a                          ; 7814  탄 종류 0 = 타입으로 정하라는 뜻
        jr   L_7818                     ; 7815  위치 저장부터는 공용

; ---- enemy_fire_params   7817h  (파일 03817h)
; 종류, 위치, 속도를 지정하여 적 탄을 쏜다. IX는 보존한다.
; 입력: A = 탄 종류, B = X, C = Y, HL = Y 속도, DE = X 속도 (8.8)
; 호출: 뱅크 2 9DBEh(종류 1), 뱅크 3 B65Ah(8방향 탄, 종류 3).
enemy_fire_params:
        push af                         ; 7817  탄 종류를 스택으로 넘김

; 두 입구의 공통 부분. 플레이어와 가로세로 모두 30h 미만으로 가까우면 쏘지 않는다.
L_7818:
        ld   (g_scratch),a              ; 7818  0이면 객체 타입으로 종류를 정함
        pop  af                         ; 781B  객체 타입 또는 탄 종류
        ld   (0e801h),bc                ; 781C  발사 위치 (E801h = Y, E802h = X)
        ld   (0e805h),hl                ; 7820  Y 속도
        ld   (0e807h),de                ; 7823  X 속도
        ld   h,a                        ; 7827  H = 종류 표의 색인으로 쓸 객체 타입
        ld   a,(g_shot_near_ok)         ; 7828  가까이에서도 쏘도록 허용되었는지 검사
        and  a                          ; 782B
        jr   nz,L_783D                  ; 782C  허용이면 거리 검사 생략
        ld   d,b                        ; 782E  D = 발사 X
        ld   e,c                        ; 782F  E = 발사 Y
        call player_manhattan_distance  ; 7830  D = 가로 거리, E = 세로 거리
        ld   a,d                        ; 7833
        cp   030h                       ; 7834  48픽셀
        jp   nc,L_783D                  ; 7836  가로로 충분히 멂
        ld   a,e                        ; 7839  세로 거리
        cp   030h                       ; 783A
        ret  c                          ; 783C  둘 다 48픽셀 미만이면 쏘지 않음
L_783D:
        push ix                         ; 783D
        call enemy_shot_spawn           ; 783F  빈 칸이 있으면 탄을 만듦
        pop  ix                         ; 7842
        ret                             ; 7844

; ---- enemy_shot_spawn   7845h  (파일 03845h)
; 적 탄 하나를 만든다. 빈 칸과 빈 스프라이트를 잡아 필드를 채우고 종류별 속도 설정으로 점프한다.
; 입력: E800h = 탄 종류(0이면 H = 객체 타입으로 결정), E801h = 위치, E805h = Y 속도, E807h = X 속도
; 종류: 1 = 준 속도 그대로, 2 = 플레이어 조준, 3 = 지역 13h에서만 벽 통과, 4 = X 가속을 쓰는 탄.
; 빈 칸이나 빈 스프라이트가 없으면 만들지 않는다. IX를 새 탄으로 바꾼다.
enemy_shot_spawn:
        ld   a,(g_scratch)              ; 7845  지정한 탄 종류
        and  a                          ; 7848
        jr   nz,L_7856                  ; 7849  종류가 지정되어 있음
        ld   a,h                        ; 784B  객체 타입
        ld   hl,tbl_shot_kind_base      ; 784C  타입별 탄 종류 (타입 01h~1Ah)
        call add_hl_a                   ; 784F  색인 = 타입
        ld   a,(hl)                     ; 7852
        ld   (g_scratch),a              ; 7853  정해진 탄 종류

; 빈 탄 칸을 찾는다.
L_7856:
        ld   hl,g_enemy_shots           ; 7856  적 탄 배열
        ld   de,00080h                  ; 7859  칸 간격
        ld   b,008h                     ; 785C  8칸
        xor  a                          ; 785E
L_785F:
        cp   (hl)                       ; 785F  종류 0 = 빈 칸
        jr   z,L_7866                   ; 7860
        add  hl,de                      ; 7862
        djnz L_785F                     ; 7863
        ret                             ; 7865  빈 칸이 없음

; 30번 스프라이트부터 앞으로 가며 빈 스프라이트를 찾는다.
L_7866:
        push hl                         ; 7866  IX = 새 탄
        pop  ix                         ; 7867
        ld   (0e803h),hl                ; 7869  obj_set_sprite_sat_slot이 쓰는 주소
        ld   de,05000h                  ; 786C  D = 속성 버퍼 안의 거리(E628h 기준 50h), E = 항목 번호 0
        ld   hl,g_sprite_attrs_shotE    ; 786F  30번 스프라이트의 Y
        ld   a,(g_enemy_shot_sat_count) ; 7872  이 지역에서 적 탄에 허용된 스프라이트 수
        ld   b,a                        ; 7875  검사할 개수
L_7876:
        ld   a,(hl)                     ; 7876  스프라이트 Y
        cp   0e0h                       ; 7877  E0h = 비어 있음
        jr   z,L_7886                   ; 7879
        dec  d                          ; 787B  거리도 한 항목(4바이트)만큼 앞으로
        dec  d                          ; 787C
        dec  d                          ; 787D
        dec  d                          ; 787E
        dec  l                          ; 787F  앞 스프라이트로
        dec  l                          ; 7880
        dec  l                          ; 7881
        dec  l                          ; 7882
        djnz L_7876                     ; 7883
        ret                             ; 7885  빈 스프라이트가 없음

; 스프라이트를 잡고 탄의 필드를 채운다.
L_7886:
        ld   (hl),0e1h                  ; 7886  E1h = 사용 중이지만 아직 화면 밖
        call obj_set_sprite_sat_slot    ; 7888  +21h = 스프라이트까지의 거리 D
        ld   hl,(0e803h)                ; 788B  새 탄 칸의 시작
        ld   a,(g_scratch)              ; 788E  탄 종류
        ld   (hl),a                     ; 7891  +0 = 종류
        xor  a                          ; 7892
        inc  l                          ; 7893
        ld   (hl),a                     ; 7894  +1을 0으로
        ld   de,(0e801h)                ; 7895  E = 발사 Y, D = 발사 X
        inc  l                          ; 7899
        ld   (hl),a                     ; 789A  +2 = Y 소수부 0
        inc  l                          ; 789B
        ld   (hl),e                     ; 789C  +3 = Y 정수부
        inc  l                          ; 789D
        ld   (hl),a                     ; 789E  +4 = X 소수부 0
        inc  l                          ; 789F
        ld   (hl),d                     ; 78A0  +5 = X 정수부
        inc  l                          ; 78A1
        ld   (hl),001h                  ; 78A2  +6 = 이동 사용
        inc  l                          ; 78A4
        ld   de,(0e805h)                ; 78A5  Y 속도
        ld   (hl),e                     ; 78A9  +7, +8 = Y 속도
        inc  l                          ; 78AA
        ld   (hl),d                     ; 78AB
        ld   de,(0e807h)                ; 78AC  X 속도
        inc  l                          ; 78B0
        ld   (hl),e                     ; 78B1  +9, +0Ah = X 속도
        inc  l                          ; 78B2
        ld   (hl),d                     ; 78B3
        ld   (ix+00bh),a                ; 78B4  +0Bh = 0: 가속 없음
        ld   (ix+010h),03ch             ; 78B7  +10h = 모양 번호 3Ch
        ld   (ix+011h),a                ; 78BB  +11h = 0: 지형에 막힘
        ld   (ix+020h),001h             ; 78BE  +20h = 스프라이트 한 장
        ld   (ix+025h),00ah             ; 78C2  +25h = 스프라이트 색 0Ah
        ld   a,(ix+000h)                ; 78C6  탄 종류
        dec  a                          ; 78C9  표는 종류 1부터 시작
        call jump_inline_table          ; 78CA  뒤의 tbl_shot_setup으로 점프 (돌아오지 않음)

; ---- tbl_shot_setup   78CDh-78D4h  (파일 038CDh, 8바이트)
; enemy_shot_spawn의 분기표. 색인 = 탄 종류 - 1. CALL jump_inline_table 바로 뒤에 놓인 워드 4개다.
; 탄 종류는 g_scratch로 직접 주거나, 0이면 tbl_shot_kind_base에서 쏘는 객체의 타입으로 정한다.
tbl_shot_setup:
        dw shot1_setup_given_velocity           ; 78CD  종류 1: 호출자가 준 속도 그대로
        dw shot2_setup_aimed            ; 78CF  종류 2: 플레이어 조준
        dw shot3_setup_wall_pass_area13         ; 78D1  종류 3: 지역 13h에서 지형 통과
        dw objA_30_init_motion          ; 78D3  종류 4: 떨어지며 옆으로 가속

; ---- shot1_setup_given_velocity   78D5h  (파일 038D5h)
; 탄 종류 1의 초기화. enemy_shot_spawn이 이미 HL/DE로 받은 속도를 넣었으므로 할 일이 없다.
shot1_setup_given_velocity:
        ret                             ; 78D5

; ---- shot2_setup_aimed   78D6h  (파일 038D6h)
; 탄 종류 2의 초기화. 기본 속력 58h(+랭크)로 플레이어를 향하는 속도를 넣는다.
; 입력: IX = 탄 객체. 끝은 set_vy로 점프한다.
shot2_setup_aimed:
        call calc_aimed_velocity        ; 78D6  HL = Y 속도, DE = X 속도
        call set_vx                     ; 78D9  DE를 +09h/+0Ah(X 속도)에
        ex   de,hl                      ; 78DC  set_vy가 받는 DE로 Y 속도를 옮김
        jp   set_vy                     ; 78DD

; ---- shot3_setup_wall_pass_area13   78E0h  (파일 038E0h)
; 탄 종류 3의 초기화. 지역 13h(스테이지 2의 보스 구역)에서만 탄이 지형을 통과하게 한다. 속도는 받은 값 그대로다.
shot3_setup_wall_pass_area13:
        ld   a,(g_area)                 ; 78E0
        cp   013h                       ; 78E3  13h = 지역 19, 스테이지 2 보스 구역
        ret  nz                         ; 78E5  다른 지역이면 보통 탄과 같음
        ld   (ix+011h),001h             ; 78E6  +11h bit0 = 1: 적 탄 갱신(77BBh)이 지형 검사를 건너뜀
        ret                             ; 78EA

; ---- objA_30_init_motion   78EBh  (파일 038EBh)
; 아래로 떨어지면서 플레이어 쪽으로 가속하는 움직임을 넣는다. 탄 종류 4와 객체 타입 30h(뱅크 3 ADDBh)가 함께 쓴다.
; 입력: IX = 객체. 파괴: A, BC, DE, HL, AF'.
; cmp_player_x는 거리가 아니라 플레이어 X 자체를 돌려주므로, 아래의 10h 비교도 거리가 아니라 X 좌표로 한다.
; 거리 비교를 하려던 것으로 보인다(추정). 플레이어가 오른쪽이면서 X < 10h이거나, 왼쪽이면서 X = 0 또는 X > F0h일 때만
; 가속이 꺼진다.
objA_30_init_motion:
        ld   hl,tbl_motion_30           ; 78EB  Y 속도 0500h, X 가속도 0010h, 모양 3Dh
        call obj_load_motion_template   ; 78EE  11바이트를 IX+07h~11h에 복사
        call cmp_player_x               ; 78F1  A = 플레이어 X(거리 아님), carry = 플레이어가 왼쪽
        jr   nc,L_78FD                  ; 78F4  오른쪽이거나 같은 X면 가속도 부호 그대로
        neg                             ; 78F6  왼쪽: A = -플레이어 X
        ex   af,af'                     ; 78F8  neg_ax가 A를 깨므로 AF'에 보관
        call neg_ax                     ; 78F9  X 가속도(+0Eh/+0Fh) 부호 반전
        ex   af,af'                     ; 78FC  A = -플레이어 X로 되돌림
L_78FD:
        cp   010h                       ; 78FD  거리로 여긴 듯한 비교지만 실제로는 X 좌표
        ret  nc                         ; 78FF  10h 이상이면 가속 유지
        ld   (ix+00bh),000h             ; 7900  +0Bh = 0: 가속도 적용 끔
        ret                             ; 7904

; ---- tbl_motion_30   7905h-7929h  (파일 03905h, 37바이트)
; tbl_motion_30은 이동 템플릿 11바이트다. obj_load_motion_template이 IX+07h~11h에 복사한다.
; 순서: Y 속도, X 속도(각 8.8), 가속 켬(+0Bh), Y 가속도, X 가속도(각 8.8), 모양(+10h), +11h.
; 11번째 바이트는 tbl_shot_kind_base의 0번 항목과 겹친다.
; tbl_shot_kind_base[객체 타입] = 탄 종류(1~4). enemy_shot_spawn이 읽는다. 유효한 타입은 01h~1Ah이고 범위 검사는 없다.
tbl_motion_30:
        db 00h,05h,00h,00h,01h,00h,00h,10h,00h,3Dh          ; 7905  Y 속도 0500h, X 속도 0, 가속 켬, Y 가속도 0, X 가속도 0010h, 모양 3Dh
tbl_shot_kind_base:
        db 00h                          ; 790F  템플릿의 11번째 바이트(+11h = 0)이자 탄 종류 표의 0번
        db 02h,02h,02h,02h,02h,01h,02h,02h      ; 7910  타입 01h~08h (06h만 종류 1, 나머지는 조준탄)
        db 02h,02h,02h,02h,02h,02h,02h,02h      ; 7918  타입 09h~10h
        db 02h,02h,02h,02h,02h,02h,02h,04h      ; 7920  타입 11h~18h (18h는 종류 4)
        db 04h,04h                      ; 7928  타입 19h, 1Ah (종류 4)

; ---- set_vy   792Ah  (파일 0392Ah)
; 객체의 Y 속도를 넣는다. 입력: IX = 객체, DE = 속도(8.8, 아래가 양수). 여러 뱅크에서 부른다.
set_vy:
        ld   (ix+007h),e                ; 792A  +07h = Y 속도 소수부
        ld   (ix+008h),d                ; 792D  +08h = Y 속도 정수부
        ret                             ; 7930

; ---- set_vx   7931h  (파일 03931h)
; 객체의 X 속도를 넣는다. 입력: IX = 객체, DE = 속도(8.8, 오른쪽이 양수). 여러 뱅크에서 부른다.
set_vx:
        ld   (ix+009h),e                ; 7931  +09h = X 속도 소수부
        ld   (ix+00ah),d                ; 7934  +0Ah = X 속도 정수부
        ret                             ; 7937

; ---- set_ay   7938h  (파일 03938h)
; 객체의 Y 가속도를 넣는다. 입력: IX = 객체, DE = 가속도(8.8). 호출하는 코드를 찾지 못함.
set_ay:
        ld   (ix+00ch),e                ; 7938  +0Ch = Y 가속도 소수부
        ld   (ix+00dh),d                ; 793B  +0Dh = Y 가속도 정수부
        ret                             ; 793E

; ---- set_ax   793Fh  (파일 0393Fh)
; 객체의 X 가속도를 넣는다. 입력: IX = 객체, DE = 가속도(8.8). 호출하는 코드를 찾지 못함.
set_ax:
        ld   (ix+00eh),e                ; 793F  +0Eh = X 가속도 소수부
        ld   (ix+00fh),d                ; 7942  +0Fh = X 가속도 정수부
        ret                             ; 7945

; ---- calc_aimed_velocity   7946h  (파일 03946h)
; 기본 속력 58h로 플레이어 조준 속도를 구한다. 아래 calc_aimed_velocity_with_speed로 이어진다.
calc_aimed_velocity:
        ld   a,058h                     ; 7946  속력 58h: 최대 약 2.7픽셀/틱

; ---- calc_aimed_velocity_with_speed   7948h  (파일 03948h)
; 객체에서 플레이어로 향하는 속도를 구한다.
; 입력: IX = 객체, A = 속력. F0h 미만이면 g_rank를 더하고, F0h 이상이면 그대로 쓴다.
; 출력: HL = Y 속도, DE = X 속도(부호 있는 8.8). 파괴: AF, BC.
; 최종 속도 = 속력 × 사인값(0~FFh) / 32. 각도를 구한 뒤 aim_velocity_from_angle로 이어진다.
calc_aimed_velocity_with_speed:
        ld   e,(ix+003h)                ; 7948  E = 출발점 Y
        ld   d,(ix+005h)                ; 794B  D = 출발점 X
        cp   0f0h                       ; 794E  F0h 이상은 난이도와 무관한 고정 속력
        jr   nc,L_7956                  ; 7950  F0h 이상이면 랭크를 더하지 않음
        ld   hl,g_rank                  ; 7952  난이도 랭크만큼 빨라짐
        add  a,(hl)                     ; 7955
L_7956:
        ld   (g_scratch),a              ; 7956  g_scratch(E800h) = 속력
        call calc_aim_angle_to_player   ; 7959  E801h/E802h = 방향 부호, E808h = 각도

; ---- aim_velocity_from_angle   795Ch  (파일 0395Ch)
; 구해 둔 각도와 부호로 속도 두 성분을 만든다. aim_velocity_at_point(7169h)도 부른다.
; 입력: E800h = 속력, E801h = 위쪽이면 1, E802h = 왼쪽이면 1, E808h = 각도(0 수평 ~ 40h 수직).
; 출력: HL = Y 속도, DE = X 속도(8.8).
aim_velocity_from_angle:
        ld   a,(0e808h)                 ; 795C  각도 θ (01h~3Eh)
        ld   e,a                        ; 795F
        ld   d,000h                     ; 7960
        ld   a,e                        ; 7962
        sub  03fh                       ; 7963  A = 3Fh - θ: 코사인용 색인
        neg                             ; 7965  부호를 바꾸면 3Fh - θ
        ld   hl,tbl_sine                ; 7967  4분원 사인 표
        push hl                         ; 796A
        add  hl,de                      ; 796B
        ld   c,(hl)                     ; 796C  C = sin θ 값
        pop  hl                         ; 796D
        ld   e,a                        ; 796E
        add  hl,de                      ; 796F  같은 표를 코사인용 색인으로 읽음
        ld   a,(hl)                     ; 7970  A = sin(3Fh - θ), 곧 cos θ
        ld   (0e807h),a                 ; 7971  코사인값을 E807h에 보관
        ld   e,c                        ; 7974  E = sin θ를 곱할 값으로
        call scale_speed_by_sine        ; 7975  DE = 속력 × sin θ / 32
        ld   a,(0e801h)                 ; 7978  목표가 위쪽인가
        and  a                          ; 797B
        call nz,neg_de                  ; 797C  위쪽이면 Y 속도를 음수로
        ld   (0e803h),de                ; 797F  Y 속도를 E803h에 보관
        ld   a,(0e807h)                 ; 7983  E = cos θ를 곱할 값으로
        ld   e,a                        ; 7986
        call scale_speed_by_sine        ; 7987  DE = 속력 × cos θ / 32
        ld   a,(0e802h)                 ; 798A  목표가 왼쪽인가
        and  a                          ; 798D
        call nz,neg_de                  ; 798E  왼쪽이면 X 속도를 음수로
        ld   hl,(0e803h)                ; 7991  HL = Y 속도, DE = X 속도로 반환
        ret                             ; 7994

; ---- calc_aim_angle_to_player   7995h  (파일 03995h)
; 점(D = X, E = Y)에서 플레이어로 향하는 각도를 구한다. 목표 좌표를 채우고 calc_aim_angle_to_point로 이어진다.
calc_aim_angle_to_player:
        ld   a,(g_player_y)             ; 7995  목표 Y(E80Ah) = 플레이어 Y
        ld   (0e80ah),a                 ; 7998
        ld   a,(g_player_x)             ; 799B  목표 X(E80Bh) = 플레이어 X
        ld   (0e80bh),a                 ; 799E

; ---- calc_aim_angle_to_point   79A1h  (파일 039A1h)
; 점(D = X, E = Y)에서 목표(E80Bh = X, E80Ah = Y)로 향하는 각도를 표로 구한다. 파괴: AF, BC, E, HL.
; 출력: E801h = 목표가 위면 1, E802h = 왼쪽이면 1, E808h = 각도(0 수평 ~ 40h 수직).
; E809h(= A) = 전 방향 각도: 0 오른쪽, 40h 아래, 80h 왼쪽, C0h 위. E809h를 읽는 코드는 찾지 못함.
; 거리를 32픽셀 단위 8단계로만 나누므로 각도는 대략값이다.
calc_aim_angle_to_point:
        ld   hl,0e801h                  ; 79A1  HL = Y 부호 자리
        ld   (hl),000h                  ; 79A4  우선 아래쪽(0)으로 둠
        ld   a,(0e80ah)                 ; 79A6  목표 Y
        sub  e                          ; 79A9  dy = 목표 Y - 출발 Y
        jr   nc,L_79AF                  ; 79AA  carry가 없으면 목표가 아래(또는 같은 높이)
        neg                             ; 79AC  음수면 부호를 바꿔 |dy|
        inc  (hl)                       ; 79AE  E801h = 1: 목표가 위
L_79AF:
        inc  hl                         ; 79AF  HL = X 부호 자리(E802h)
        ld   (hl),000h                  ; 79B0  우선 오른쪽(0)으로 둠
        rra                             ; 79B2  두 번 오른쪽으로 밀고 38h를 남기면 (|dy| / 32) × 8
        rra                             ; 79B3
        and  038h                       ; 79B4  회전으로 섞인 carry도 여기서 버려짐
        ld   e,a                        ; 79B6  E = 표의 행 위치
        ld   a,(0e80bh)                 ; 79B7  목표 X
        sub  d                          ; 79BA  dx = 목표 X - 출발 X
        jr   nc,L_79C0                  ; 79BB  carry가 없으면 목표가 오른쪽(또는 같은 X)
        neg                             ; 79BD  음수면 부호를 바꿔 |dx|
        inc  (hl)                       ; 79BF  E802h = 1: 목표가 왼쪽
L_79C0:
        rra                             ; 79C0  다섯 번 밀어 |dx| / 32
        rra                             ; 79C1
        rra                             ; 79C2
        rra                             ; 79C3
        rra                             ; 79C4
        and  007h                       ; 79C5  열 0~7만 남김
        add  a,e                        ; 79C7  색인 = 행 × 8 + 열
        ld   hl,tbl_atan                ; 79C8  8×8 각도 표
        call add_hl_a                   ; 79CB
        ld   a,(hl)                     ; 79CE  A = 1사분면 각도
        ld   (0e808h),a                 ; 79CF  속도 계산이 읽는 각도
        ld   c,a                        ; 79D2  C에 θ를 보관
        ld   hl,(0e801h)                ; 79D3  L = Y 부호, H = X 부호
        ld   a,h                        ; 79D6
        ld   b,000h                     ; 79D7  기본은 오른쪽: 더할 값 0
        and  a                          ; 79D9  X 부호 검사
        jr   z,L_79DE                   ; 79DA  오른쪽이면 그대로
        ld   b,080h                     ; 79DC  왼쪽이면 80h(반 바퀴)를 더함
L_79DE:
        cp   l                          ; 79DE  두 부호가 같은가
        ld   a,c                        ; 79DF  A = θ (플래그는 유지)
        jr   z,L_79E4                   ; 79E0  같으면 +θ
        neg                             ; 79E2  다르면 -θ
L_79E4:
        add  a,b                        ; 79E4  오른쪽 아래 θ, 왼쪽 위 80h+θ, 오른쪽 위 -θ, 왼쪽 아래 80h-θ
        ld   (0e809h),a                 ; 79E5  전 방향 각도 (읽는 코드를 찾지 못함)
        ret                             ; 79E8

; ---- neg_de   79E9h  (파일 039E9h)
; DE의 부호를 바꾼다(2의 보수). 파괴: A. 뱅크 3에서도 부른다.
neg_de:
        ld   a,d                        ; 79E9
        cpl                             ; 79EA  비트를 뒤집고
        ld   d,a                        ; 79EB
        ld   a,e                        ; 79EC
        cpl                             ; 79ED
        ld   e,a                        ; 79EE
        inc  de                         ; 79EF  1을 더해 부호 반전
        ret                             ; 79F0

; ---- scale_speed_by_sine   79F1h  (파일 039F1h)
; 속력에 사인값을 곱해 속도로 바꾼다. DE = (g_scratch × E) >> 5.
; 입력: g_scratch(E800h) = 속력, E = 사인값(0~FFh). 출력: DE = 속도(8.8). 파괴: AF, B, HL.
scale_speed_by_sine:
        ld   a,(g_scratch)              ; 79F1  H = 속력
        ld   h,a                        ; 79F4
        call mul8_h_by_e                ; 79F5  HL = 속력 × 사인값
        xor  a                          ; 79F8  A = 17번째 이후의 비트를 받을 자리
        add  hl,hl                      ; 79F9  A:HL을 세 번 왼쪽으로 밀어 × 8
        adc  a,a                        ; 79FA  넘친 비트를 A에 모음
        add  hl,hl                      ; 79FB
        adc  a,a                        ; 79FC
        add  hl,hl                      ; 79FD
        adc  a,a                        ; 79FE
        ld   l,h                        ; 79FF  하위 바이트를 버려 / 256, 합쳐서 >> 5
        ld   h,a                        ; 7A00  넘친 비트가 속도의 정수부가 됨
        ex   de,hl                      ; 7A01  결과를 DE로
        ret                             ; 7A02

; ---- mul8_h_by_e   7A03h  (파일 03A03h)
; 8비트 곱셈. HL = H × E. 파괴: B, D(= 0), F.
mul8_h_by_e:
        ld   b,008h                     ; 7A03  곱하는 수의 8비트
        ld   l,000h                     ; 7A05  L = 0, D = 0 (DE = 곱해지는 수)
        ld   d,l                        ; 7A07
L_7A08:
        add  hl,hl                      ; 7A08  결과를 밀면서 H의 최상위 비트를 carry로
        jr   nc,L_7A0C                  ; 7A09  비트가 0이면 더하지 않음
        add  hl,de                      ; 7A0B  비트가 1이면 E를 더함
L_7A0C:
        djnz L_7A08                     ; 7A0C  8비트 반복
        ret                             ; 7A0E

; ---- tbl_atan   7A0Fh-7A8Eh  (파일 03A0Fh, 128바이트)
; 각도 표와 사인 표.
; tbl_atan: 8×8. 색인 = (|dy|/32) × 8 + (|dx|/32), 값 = 1사분면 각도(0 수평 ~ 40h 수직, 20h = 45도).
;   calc_aim_angle_to_point가 읽는다.
; tbl_sine(7A4Fh): 4분의 1 바퀴를 64단계로 나눈 사인값(00h~FFh).
;   aim_velocity_from_angle과 뱅크 3 sine_quarter_lookup(A432h)이 읽는다.
tbl_atan:
        db 20h,08h,04h,03h,02h,02h,01h,01h      ; 7A0F  |dy| 0~31, 왼쪽부터 |dx| 0~31, 32~63, ...
        db 38h,20h,15h,0Fh,0Ch,09h,08h,07h      ; 7A17  |dy| 32~63
        db 3Bh,2Bh,20h,19h,14h,10h,0Eh,0Ch      ; 7A1F  |dy| 64~95
        db 3Dh,31h,27h,20h,1Ah,16h,13h,11h      ; 7A27  |dy| 96~127
        db 3Dh,34h,2Ch,25h,20h,1Ch,18h,15h      ; 7A2F  |dy| 128~159
        db 3Eh,36h,2Fh,29h,24h,20h,1Ch,19h      ; 7A37  |dy| 160~191
        db 3Eh,38h,32h,2Ch,28h,23h,20h,1Dh      ; 7A3F  |dy| 192~223
        db 3Eh,39h,34h,2Fh,2Ah,26h,23h,20h      ; 7A47  |dy| 224~255
tbl_sine:
        db 00h,06h,0Ch,12h,19h,1Fh,26h,2Ch      ; 7A4F
        db 32h,38h,3Eh,44h,4Ah,50h,56h,5Ch      ; 7A57
        db 62h,68h,6Dh,73h,79h,7Eh,84h,89h      ; 7A5F
        db 8Eh,93h,99h,9Eh,0A2h,0A7h,0ACh,0B1h  ; 7A67
        db 0B5h,0B9h,0BEh,0C2h,0C6h,0CAh,0CEh,0D1h          ; 7A6F
        db 0D5h,0D8h,0DCh,0DFh,0E2h,0E5h,0E7h,0EAh          ; 7A77
        db 0EDh,0EFh,0F1h,0F3h,0F5h,0F7h,0F8h,0FAh          ; 7A7F
        db 0FBh,0FCh,0FDh,0FEh,0FEh,0FFh,0FFh,0FFh          ; 7A87

; 지역별로 객체 A와 적 탄이 쓸 스프라이트 항목 수를 정한다. area_objects_reset의 끝에서 이어진다.
set_sat_split_by_area:
        ld   a,(g_area)                 ; 7A8F  지역 번호 0~23
        add  a,a                        ; 7A92  항목이 2바이트
        ld   hl,tbl_sat_split_by_area   ; 7A93  지역별 {객체 A, 적 탄} 표
        call add_hl_a                   ; 7A96
        ld   a,(hl)                     ; 7A99
        ld   (g_enemyA_sat_count),a     ; 7A9A  첫 바이트: 객체 A의 항목 수
        inc  hl                         ; 7A9D
        ld   a,(hl)                     ; 7A9E
        ld   (g_enemy_shot_sat_count),a ; 7A9F  둘째 바이트: 적 탄의 항목 수
        ret                             ; 7AA2

; ---- tbl_sat_split_by_area   7AA3h-7AD2h  (파일 03AA3h, 48바이트)
; 지역별 스프라이트 항목 배분. 지역 0~23마다 {객체 A, 적 탄}. 바로 위 7A8Fh가 읽는다.
; 지역 0~17은 10h,08h. 보스 구역은 지역 19만 0Eh,08h이고 18과 20~23은 14h,01h다(보스가 스프라이트를 많이 쓴다).
tbl_sat_split_by_area:
        db 10h,08h                      ; 7AA3  지역 0: 객체 A 16개, 적 탄 8개
        db 10h,08h                      ; 7AA5  지역 1
        db 10h,08h                      ; 7AA7  지역 2
        db 10h,08h                      ; 7AA9  지역 3
        db 10h,08h                      ; 7AAB  지역 4
        db 10h,08h                      ; 7AAD  지역 5
        db 10h,08h                      ; 7AAF  지역 6
        db 10h,08h                      ; 7AB1  지역 7
        db 10h,08h                      ; 7AB3  구역 8(스테이지 3, 3열)
        db 10h,08h                      ; 7AB5  구역 9(스테이지 4, 1열)
        db 10h,08h                      ; 7AB7  구역 10(스테이지 4, 2열)
        db 10h,08h                      ; 7AB9  구역 11(스테이지 4, 3열)
        db 10h,08h                      ; 7ABB  구역 12(스테이지 5, 1열)
        db 10h,08h                      ; 7ABD  구역 13(스테이지 5, 2열)
        db 10h,08h                      ; 7ABF  구역 14(스테이지 5, 3열)
        db 10h,08h                      ; 7AC1  구역 15(스테이지 6, 1열)
        db 10h,08h                      ; 7AC3  구역 16(스테이지 6, 2열)
        db 10h,08h                      ; 7AC5  구역 17(스테이지 6, 3열)
        db 14h,01h                      ; 7AC7  구역 18(스테이지 1 보스 구역)
        db 0Eh,08h                      ; 7AC9  구역 19(스테이지 2 보스 구역)
        db 14h,01h                      ; 7ACB  구역 20(스테이지 3 보스 구역)
        db 14h,01h                      ; 7ACD  구역 21(스테이지 4 보스 구역)
        db 14h,01h                      ; 7ACF  구역 22(스테이지 5 보스 구역)
        db 14h,01h                      ; 7AD1  구역 23(스테이지 6 보스 구역)

; ---- area_objects_reset   7AD3h  (파일 03AD3h)
; 지역을 시작할 때 편대, 보스, 객체 A, 적 탄의 상태를 지운다. 뱅크 0의 지역 적재(5D65h)에서 부른다.
; 끝에서 7A8Fh로 점프해 스프라이트 항목 수를 정한다. 파괴: AF, BC, DE, HL.
area_objects_reset:
        xor  a                          ; 7AD3
        ld   (g_formation_index),a      ; 7AD4  편대 목록을 처음부터
        ld   (g_D400),a                 ; 7AD7  진행 중인 보스 없음
        ld   (g_boss_dead),a            ; 7ADA  보스 격파 표시 해제
        ld   (g_type1a_kill_count),a    ; 7ADD  타입 1Ah 격파 수
        call formation_slots_clear      ; 7AE0  편대 슬롯 10개
        call enemyA_array_clear         ; 7AE3  객체 A 10칸
        call enemy_shot_array_clear     ; 7AE6  적 탄 8칸
        jr   set_sat_split_by_area      ; 7AE9  지역별 스프라이트 배분으로

; ---- reset_d413_d439   7AEBh  (파일 03AEBh)
; g_unused_d413의 2바이트를 08h로, 적 무리 번호를 0으로 되돌린다. 뱅크 0 play_area_setup에서만 부른다.
; D413h/D414h를 읽는 코드는 찾지 못함(용도 미확인).
reset_d413_d439:
        ld   a,008h                     ; 7AEB
        ld   hl,g_unused_d413           ; 7AED  D413h와 D414h 모두 08h
        ld   (hl),a                     ; 7AF0
        inc  hl                         ; 7AF1  다음 바이트 D414h
        ld   (hl),a                     ; 7AF2
        xor  a                          ; 7AF3
        ld   (g_group_no),a             ; 7AF4  적 무리 번호를 0번부터
        ret                             ; 7AF7

; ---- formation_slots_clear   7AF8h  (파일 03AF8h)
; 편대 슬롯 10개(D500h부터 A0h바이트)를 0으로 지운다.
formation_slots_clear:
        ld   hl,g_formation_slots       ; 7AF8
        ld   bc,0009fh                  ; 7AFB  첫 바이트를 뺀 길이: 10칸 × 10h - 1
        jp   mem_clear_bc_plus_1        ; 7AFE

; ---- enemyA_array_clear   7B01h  (파일 03B01h)
; 객체 A 배열 10칸(D700h부터 500h바이트)을 0으로 지운다. 뱅크 6의 엔딩에서도 부른다.
enemyA_array_clear:
        ld   hl,g_enemyA                ; 7B01
        ld   bc,004ffh                  ; 7B04  10칸 × 80h - 1
        jp   mem_clear_bc_plus_1        ; 7B07

; ---- enemy_shot_array_clear   7B0Ah  (파일 03B0Ah)
; 적 탄 배열 8칸(DC00h부터 400h바이트)을 0으로 지운다.
enemy_shot_array_clear:
        ld   hl,g_enemy_shots           ; 7B0A
        ld   bc,003ffh                  ; 7B0D  8칸 × 80h - 1
        jp   mem_clear_bc_plus_1        ; 7B10

; ---- item_update_all   7B13h  (파일 03B13h)
; 아이템 16칸을 갱신한다. play_update가 충돌 판정(collision_all) 다음에 부른다. 파괴: AF, BC, DE, HL.
; 아이템 칸(10h바이트): +0 상태, +1 번호, +2 Y, +3 X, +4 배경 저장 칸 주소의 하위 바이트.
; 상태: 0 빈 칸, 1 배경 저장, 2 그림 표시, 3 대기(이때만 주울 수 있음), 4 주움(배경 복원).
item_update_all:
        ld   hl,g_items                 ; 7B13  아이템 배열 CC00h
        ld   de,00010h                  ; 7B16  칸 크기
        ld   b,010h                     ; 7B19  16칸
L_7B1B:
        ld   a,(hl)                     ; 7B1B  상태 0 = 빈 칸
        or   a                          ; 7B1C
        jr   z,L_7B2D                   ; 7B1D  빈 칸은 건너뜀
        ld   c,a                        ; 7B1F  C = 상태
        push hl                         ; 7B20
        push bc                         ; 7B21
        call item_scroll_or_despawn     ; 7B22  carry = 화면에 남아 있음
        call c,item_state_step          ; 7B25  남아 있을 때만 상태 처리
        pop  bc                         ; 7B28
        pop  hl                         ; 7B29
        ld   de,00010h                  ; 7B2A  호출이 DE를 깨므로 칸 크기를 다시 넣음
L_7B2D:
        add  hl,de                      ; 7B2D
        djnz L_7B1B                     ; 7B2E  16칸 반복
        ret                             ; 7B30

; ---- item_state_step   7B31h  (파일 03B31h)
; 아이템의 상태를 한 단계 처리한다. 입력: HL = 아이템 칸(+0), C = 상태.
; 상태 1은 여기서 화면의 16x16 배경을 페이지 1의 저장 칸에 복사하고 상태 2로 넘어간다.
; 저장 칸이 없으면 상태를 바꾸지 않아 다음 틱에 다시 시도한다.
item_state_step:
        ld   a,c                        ; 7B31
        dec  a                          ; 7B32  두 번 줄여 0이면 상태 2
        dec  a                          ; 7B33
        jr   z,item_state2_show_icon    ; 7B34  상태 2: 그림을 그림
        dec  a                          ; 7B36  한 번 더 줄여 0이면 상태 3, 음수면 상태 1
        jp   z,L_7BB1                   ; 7B37  상태 3: 할 일 없음
        jp   p,L_7BB2                   ; 7B3A  상태 4 이상: 배경을 되돌리고 없앰
        push hl                         ; 7B3D
        call bg_save_alloc_vram_pos     ; 7B3E  L = 저장 칸 주소 하위, DE = 저장 위치. NZ면 빈 칸 없음
        jp   nz,L_7BDA                  ; 7B41  저장 칸이 없으면 다음 틱으로 미룸
        ld   a,l                        ; 7B44  A = 저장 칸 주소의 하위 바이트
        pop  hl                         ; 7B45
        ld   (hl),002h                  ; 7B46  상태 2로
        push de                         ; 7B48  저장 위치를 잠시 보관
        set  2,l                        ; 7B49  L += 4: 배경 저장 칸 자리
        ld   (hl),a                     ; 7B4B  +4 = 저장 칸(CBxxh의 하위 바이트)
        dec  l                          ; 7B4C
        ld   d,(hl)                     ; 7B4D  D = 화면 X (+3)
        dec  l                          ; 7B4E
        ld   a,(g_vscroll_px)           ; 7B4F  화면 Y + 세로 스크롤 = VRAM의 줄
        add  a,(hl)                     ; 7B52  +2 = 화면 Y
        ld   e,a                        ; 7B53
        ex   de,hl                      ; 7B54  HL = 화면 쪽 (H = X, L = 줄)
        pop  de                         ; 7B55  DE = 저장 위치
        ld   a,004h                     ; 7B56  원본 페이지 0 → 대상 페이지 1
        ld   bc,01010h                  ; 7B58  16×16픽셀
        jp   vdp_copy_rect_wrap_sy      ; 7B5B  원본이 256줄 경계에 걸리면 나누어 복사

; ---- item_state2_show_icon   7B5Eh  (파일 03B5Eh)
; 상태 2: 아이템 그림을 그리고 상태 3(대기)으로 넘긴다. 입력: HL = 아이템 칸(+0).
; 뱅크 6의 아이템 정보 화면(BB0Eh)도 E800h에 임시 칸을 만들어 이 루틴으로 그림을 그린다.
item_state2_show_icon:
        ld   (hl),003h                  ; 7B5E  상태 3: 이제 주울 수 있음
        inc  l                          ; 7B60
        ld   a,(hl)                     ; 7B61  +1 = 아이템 번호
        cp   010h                       ; 7B62  10h 이상은 바탕 위에 한자를 얹는 그림
        jr   nc,L_7B7D                  ; 7B64  영목과 마음의 구슬은 바탕부터

; ---- item_draw_icon   7B66h  (파일 03B66h)
; 아이템 그림 하나를 화면에 그린다. 입력: A = 아이템 번호(그림 = 번호 + 1Fh), HL = 아이템 칸 + 1.
; 7B68h로 들어오면 A가 그림 번호 그 자체다. 색 0을 투명으로 하는 16x16 복사(페이지 1 → 0).
item_draw_icon:
        add  a,01fh                     ; 7B66  아이템 1의 그림이 20h번
L_7B68:
        call tile16_index_to_sheet_xy   ; 7B68  D = 원본 X, E = 원본 Y
        push de                         ; 7B6B
        inc  l                          ; 7B6C
        ld   a,(g_vscroll_px)           ; 7B6D  화면 Y + 세로 스크롤 = VRAM의 줄
        add  a,(hl)                     ; 7B70  +2 = 화면 Y
        inc  l                          ; 7B71
        ld   d,(hl)                     ; 7B72  D = 화면 X (+3)
        ld   e,a                        ; 7B73  E = 대상 줄
        pop  hl                         ; 7B74  HL = 그림 원본 위치
        ld   bc,01010h                  ; 7B75  16×16픽셀
        ld   a,048h                     ; 7B78  상위 4비트는 페이지, 하위 4비트는 논리 연산
        jp   vdp_copy_logical_wrap_dy   ; 7B7A  대상이 256줄 경계에 걸리면 나누어 복사

; 번호 10h 이상(영목, 마음의 구슬): 바탕 그림을 먼저 그리고 그 위에 한자 그림을 얹는다.
L_7B7D:
        push hl                         ; 7B7D
        push af                         ; 7B7E
        cp   024h                       ; 7B7F  24h 이상은 마음의 구슬
        ld   a,00ch                     ; 7B81  0Ch + 1Fh = 그림 2Bh: 흰 구슬 (carry는 그대로)
        jr   nc,L_7B87                  ; 7B83  구슬이면 0Ch 그대로
        ld   a,006h                     ; 7B85  06h + 1Fh = 그림 25h: 나무판
L_7B87:
        call item_draw_icon             ; 7B87  바탕을 먼저 그림
        pop  af                         ; 7B8A
        pop  hl                         ; 7B8B
        sub  010h                       ; 7B8C  표는 번호 10h부터
        ld   de,tbl_item_icon           ; 7B8E  한자 그림 번호 표
        call add_de_a                   ; 7B91
        ld   a,(de)                     ; 7B94  A = 한자 그림 번호
        jr   L_7B68                     ; 7B95  바탕 위에 겹쳐 그림

; ---- tbl_item_icon   7B97h-7BB0h  (파일 03B97h, 26바이트)
; 아이템 번호 10h~29h의 한자 그림 번호 26개. 색인 = 번호 - 10h. 위 7B8Eh가 읽는다.
; 바탕은 나무판(영목) 또는 흰 구슬(こころのたま, 마음의 구슬)이다.
;   10h~15h 斬凶邪狂武怒: 보스 구역 입구            16h~1Bh 刃亡如月行死: 객체 B 종류 2의 문
;   1Ch~21h 天空水明充鬼: 보스가 주는 영목            24h~28h 天空水明充: 마음의 구슬(怒鬼와 싸우려면 모두 필요)
; 22h, 23h, 29h의 값은 0이다.
tbl_item_icon:
        db 08h,09h,0Ah,0Bh,0Ch,0Dh,10h,11h,12h,13h,14h,15h,16h,17h,18h,19h          ; 7B97  번호 10h~1Fh
        db 1Ah,1Bh,00h,00h,16h,17h,18h,19h,1Ah,00h          ; 7BA7  번호 20h~29h

; 상태 3: 플레이어가 주울 때까지 아무것도 하지 않는다.
L_7BB1:
        ret                             ; 7BB1

; 상태 4: 저장해 둔 배경을 화면에 되돌리고 아이템 칸과 저장 칸을 비운다. 입력: HL = 아이템 칸(+0).
L_7BB2:
        ld   (hl),000h                  ; 7BB2  상태 0: 아이템 칸을 비움
        inc  l                          ; 7BB4
        inc  l                          ; 7BB5
        ld   a,(g_vscroll_px)           ; 7BB6  화면 Y + 세로 스크롤 = VRAM의 줄
        add  a,(hl)                     ; 7BB9  +2 = 화면 Y
        ld   e,a                        ; 7BBA  E = 대상 줄
        inc  l                          ; 7BBB
        ld   d,(hl)                     ; 7BBC  D = 화면 X (+3)
        inc  l                          ; 7BBD
        ld   l,(hl)                     ; 7BBE  +4 = 저장 칸 주소의 하위 바이트
        ld   h,0cbh                     ; 7BBF  HL = CBxxh: 배경 저장 칸의 사용 표시
        ld   (hl),000h                  ; 7BC1  저장 칸 반납
        ld   a,l                        ; 7BC3  칸 번호로 저장 위치를 다시 계산
        add  a,a                        ; 7BC4  × 8 (80h 비트는 넘쳐서 사라짐)
        add  a,a                        ; 7BC5
        add  a,a                        ; 7BC6
        ld   c,a                        ; 7BC7
        and  0f0h                       ; 7BC8  원본 X = (칸 / 2) × 16
        ld   h,a                        ; 7BCA  H = 원본 X
        ld   a,c                        ; 7BCB
        and  008h                       ; 7BCC  홀수 칸이면 8
        add  a,a                        ; 7BCE  홀수 칸이면 16줄 아래
        add  a,0c0h                     ; 7BCF  저장 영역은 C0h줄부터
        ld   l,a                        ; 7BD1  L = 원본 줄 C0h 또는 D0h
        ld   a,001h                     ; 7BD2  원본 페이지 1 → 대상 페이지 0
        ld   bc,01010h                  ; 7BD4  16×16픽셀
        jp   vdp_copy_rect_wrap_dy      ; 7BD7  대상이 256줄 경계에 걸리면 나누어 복사
L_7BDA:
        pop  hl                         ; 7BDA
        ret                             ; 7BDB

; ---- item_scroll_or_despawn   7BDCh  (파일 03BDCh)
; 스크롤에 맞춰 아이템을 내리고, 화면 아래로 나가면 없앤다. 입력: HL = 아이템 칸(+0).
; 출력: carry = 1이면 남아 있음(HL 보존), 0이면 없어짐. 파괴: A(없앨 때는 DE도).
; 스크롤이 움직인 틱마다 양과 상관없이 1픽셀만 내린다. 나갈 때 배경은 복원하지 않고 저장 칸만 반납한다.
; 배경을 저장하기 전(상태 1)에 나가면 +4에 남은 예전 값으로 엉뚱한 저장 칸을 비울 수 있다(발생은 확인 안 됨).
item_scroll_or_despawn:
        ld   a,(g_scroll_delta)         ; 7BDC
        or   a                          ; 7BDF  스크롤이 움직였는가
        scf                             ; 7BE0  carry = 1: 남아 있음 (Z는 그대로)
        ret  z                          ; 7BE1  멈춰 있으면 그대로 둠
        inc  l                          ; 7BE2
        inc  l                          ; 7BE3
        ld   a,(hl)                     ; 7BE4  +2 = 화면 Y
        inc  a                          ; 7BE5  스크롤 양과 무관하게 1만 더함
        ld   (hl),a                     ; 7BE6
        sub  0d0h                       ; 7BE7  Y가 D0h~D7h인가
        cp   008h                       ; 7BE9  범위 안이면 carry
        dec  l                          ; 7BEB
        dec  l                          ; 7BEC
        ccf                             ; 7BED  carry를 뒤집어 범위 밖이면 1
        ret  c                          ; 7BEE  아직 화면 안
        ld   (hl),000h                  ; 7BEF  상태 0: 아이템 제거
        set  2,l                        ; 7BF1  L += 4: 배경 저장 칸 자리
        ld   e,(hl)                     ; 7BF3  저장 칸 주소의 하위 바이트
        ld   d,0cbh                     ; 7BF4  DE = 저장 칸 CBxxh
        xor  a                          ; 7BF6  carry = 0: 없어졌음을 알림
        ld   (de),a                     ; 7BF7  배경 저장 칸 반납
        ret                             ; 7BF8

; item_pickup에서 번호가 2Ah 이상일 때 오는 곳. A = 3으로 돌아가지만 이 값을 쓰는 호출자는 없다.
L_7BF9:
        ld   a,003h                     ; 7BF9  호출자가 쓰지 않는 값
        ret                             ; 7BFB

; ---- probe_add_player   7BFCh  (파일 03BFCh)
; 충돌 판정 점 목록(g_probes)에 플레이어의 점 3개를 넣는다. collision_all이 매번 처음에 부른다.
; 목록 항목은 3바이트 {맞음 표시, Y, X}. EA00h~EA08h가 플레이어, EA09h부터가 플레이어 탄, FFh가 끝이다.
; 점: (x, y-4), (x+2, y-7), (x-2, y-7). 점프 높이는 빼지 않은 땅 위의 좌표다. 파괴: AF, BC, DE, HL.
probe_add_player:
        ld   hl,g_probes                ; 7BFC  EA00h의 값으로 목록 28바이트를 채움
        ld   de,g_probes_1              ; 7BFF
        ld   bc,0001bh                  ; 7C02  플레이어 3점 + 탄 6점 + 끝 표시 = 28바이트
        ldir                            ; 7C05  바로 앞 바이트를 계속 복사해 채움
        ld   a,(g_player_x)             ; 7C07  D = 플레이어 X
        ld   d,a                        ; 7C0A
        ld   a,(g_player_y)             ; 7C0B  E = 플레이어 Y
        ld   e,a                        ; 7C0E
        ld   hl,g_probes                ; 7C0F
        ld   (hl),000h                  ; 7C12  점 0: 맞음 표시 지움
        inc  l                          ; 7C14
        add  a,0fch                     ; 7C15  점 0의 Y = 플레이어 Y - 4
        ld   (hl),a                     ; 7C17  점 0의 Y
        inc  l                          ; 7C18  X는 그대로
        ld   (hl),d                     ; 7C19
        inc  l                          ; 7C1A
        ld   a,0f9h                     ; 7C1B  점 1과 2의 Y = 플레이어 Y - 7
        add  a,e                        ; 7C1D
        ld   e,a                        ; 7C1E
        ld   a,002h                     ; 7C1F
        add  a,d                        ; 7C21  점 1의 X = 플레이어 X + 2
        ld   (hl),000h                  ; 7C22  점 1: 맞음 표시 지움
        inc  l                          ; 7C24
        ld   (hl),e                     ; 7C25  점 1의 Y
        inc  l                          ; 7C26
        ld   (hl),a                     ; 7C27  점 1의 X
        inc  l                          ; 7C28
        ld   a,0feh                     ; 7C29  점 2의 X = 플레이어 X - 2
        add  a,d                        ; 7C2B
        ld   (hl),000h                  ; 7C2C  점 2: 맞음 표시 지움
        inc  l                          ; 7C2E
        ld   (hl),e                     ; 7C2F  점 2의 Y (점 1과 같음)
        inc  l                          ; 7C30
        ld   (hl),a                     ; 7C31  점 2의 X
        ret                             ; 7C32

; ---- probe_add_shots   7C33h  (파일 03C33h)
; 판정 점 목록에 살아 있는 플레이어 탄의 위치를 차례로 넣고 FFh로 끝낸다.
; 빈 칸은 건너뛰므로 목록의 순서는 살아 있는 탄의 순서다(player_shots_mark_hit이 같은 순서로 읽는다).
; 파괴: AF, B, DE, HL, IX와 HL'.
probe_add_shots:
        ld   hl,0ea09h                  ; 7C33  HL' = 플레이어 3점 다음
        exx                             ; 7C36  이후 HL' = 목록, HL = 탄 배열
        ld   hl,g_player_shots          ; 7C37
        ld   b,006h                     ; 7C3A  탄 6칸
L_7C3C:
        ld   a,(hl)                     ; 7C3C
        or   a                          ; 7C3D
        jr   z,L_7C52                   ; 7C3E  빈 칸은 목록에 넣지 않음
        push hl                         ; 7C40
        pop  ix                         ; 7C41
        exx                             ; 7C43
        ld   (hl),000h                  ; 7C44  맞음 표시 지움
        inc  l                          ; 7C46
        ld   a,(ix+003h)                ; 7C47  +03h = 탄 Y
        ld   (hl),a                     ; 7C4A  목록에 Y
        inc  l                          ; 7C4B
        ld   a,(ix+005h)                ; 7C4C  +05h = 탄 X
        ld   (hl),a                     ; 7C4F  목록에 X
        inc  l                          ; 7C50
        exx                             ; 7C51
L_7C52:
        ld   de,00020h                  ; 7C52  다음 탄 칸
        add  hl,de                      ; 7C55
        djnz L_7C3C                     ; 7C56  6칸 반복
        exx                             ; 7C58
        ld   (hl),0ffh                  ; 7C59  목록 끝 표시
        exx                             ; 7C5B
        ret                             ; 7C5C

; ---- collide_enemyB   7C5Dh  (파일 03C5Dh)
; 객체 B 8칸을 판정 점들과 비교한다. collision_all에서 부른다.
collide_enemyB:
        ld   hl,g_enemyB                ; 7C5D
        ld   b,008h                     ; 7C60  객체 B 8칸
L_7C62:
        ld   a,(hl)                     ; 7C62  종류 0 = 빈 칸
        or   a                          ; 7C63
        jr   z,L_7C6D                   ; 7C64  빈 칸은 건너뜀
        push hl                         ; 7C66
        push bc                         ; 7C67
        call objB_vs_probes             ; 7C68  맞은 결과는 객체의 상자 레코드에 기록됨
        pop  bc                         ; 7C6B
        pop  hl                         ; 7C6C
L_7C6D:
        ld   de,00080h                  ; 7C6D  칸 크기 80h
        add  hl,de                      ; 7C70
        djnz L_7C62                     ; 7C71
        ret                             ; 7C73

; ---- objB_vs_probes   7C74h  (파일 03C74h)
; 객체 B 하나의 판정 상자들을 판정 점과 비교하고, 맞은 상자에 피격 플래그를 적는다.
; 입력: HL = 객체 B(+0). 파괴: AF, BC, DE, HL, IY와 C', DE', HL'.
; 상자(8바이트, +50h부터): +0 플래그, +1 dY, +2 dX, +3 높이, +4 너비, +5 피격 플래그, +6 판정 대상.
; 플래그 bit7: 상자 1개뿐. bit6: 상자 5개를 각각 검사. 둘 다 0: 첫 상자(바깥)에 맞았을 때만 나머지 4개를 검사.
objB_vs_probes:
        inc  l                          ; 7C74
        inc  l                          ; 7C75
        inc  l                          ; 7C76
        ld   a,(hl)                     ; 7C77  +03h = 객체 Y
        ld   e,a                        ; 7C78
        cp   0f0h                       ; 7C79  Y가 F0h 이상이면 화면 위쪽 밖
        ret  nc                         ; 7C7B  화면 위쪽 밖이면 검사하지 않음
        inc  l                          ; 7C7C
        inc  l                          ; 7C7D
        ld   d,(hl)                     ; 7C7E  D = 객체 X (+05h)
        push de                         ; 7C7F  IY = 객체 위치 (상위 X, 하위 Y)
        pop  iy                         ; 7C80
        ld   de,0004bh                  ; 7C82  +05h + 4Bh = +50h: 첫 상자
        add  hl,de                      ; 7C85
        ld   a,(hl)                     ; 7C86
        or   a                          ; 7C87  플래그 0 = 상자 없음
        ret  z                          ; 7C88  상자가 없는 객체
        rlca                            ; 7C89  bit7을 carry로
        jp   c,L_7CC1                   ; 7C8A  상자 1개만
        rlca                            ; 7C8D  bit6을 carry로
        jp   c,L_7CBD                   ; 7C8E  상자 5개를 각각
        push hl                         ; 7C91
        call probes_vs_objB_box         ; 7C92  먼저 바깥 상자
        exx                             ; 7C95  C' = 이번 상자의 피격 플래그
        ld   a,c                        ; 7C96
        exx                             ; 7C97
        or   a                          ; 7C98  0 = 아무 점도 안 맞음
        pop  hl                         ; 7C99
        ret  z                          ; 7C9A  바깥에서 벗어나면 안쪽은 볼 필요 없음
        push hl                         ; 7C9B
        call objB_store_hit_flags       ; 7C9C  바깥 상자에도 피격을 기록
        pop  hl                         ; 7C9F
        ld   de,00008h                  ; 7CA0  상자 간격 8바이트
        ld   b,004h                     ; 7CA3  안쪽 상자 4개

; 상자를 차례로 검사하는 반복.
; 버그로 보임: 맞은 상자가 있으면 objB_store_hit_flags가 HL을 상자+5로 바꾸는데 되돌리지 않는다. 그 뒤의 상자는 5바이트
; 어긋난 자리에서 읽힌다. 첫 상자(7C9Bh)는 push/pop으로 보호한다. ROM의 객체에서 여기로 오는 상자 자료는 찾지 못함.
L_7CA5:
        add  hl,de                      ; 7CA5  다음 상자
L_7CA6:
        ld   a,(hl)                     ; 7CA6
        or   a                          ; 7CA7  플래그 0이면 상자 목록의 끝
        ret  z                          ; 7CA8
        push hl                         ; 7CA9
        push bc                         ; 7CAA
        call probes_vs_objB_box         ; 7CAB  C' = 이 상자의 피격 플래그
        exx                             ; 7CAE
        ld   a,c                        ; 7CAF
        exx                             ; 7CB0
        or   a                          ; 7CB1  맞은 점이 있는가
        pop  bc                         ; 7CB2
        pop  hl                         ; 7CB3
        call nz,objB_store_hit_flags    ; 7CB4  HL이 상자+5로 바뀐 채 돌아옴
        ld   de,00008h                  ; 7CB7  다음 상자까지 8바이트
        djnz L_7CA5                     ; 7CBA  남은 상자 반복
        ret                             ; 7CBC
L_7CBD:
        ld   b,005h                     ; 7CBD  바깥 상자 없이 5개 모두
        jr   L_7CA6                     ; 7CBF  첫 상자부터 검사 (HL을 더하지 않음)

; 상자가 하나뿐인 객체 B(플래그 bit7).
L_7CC1:
        push hl                         ; 7CC1
        call probes_vs_objB_box         ; 7CC2  C' = 피격 플래그
        pop  hl                         ; 7CC5
        exx                             ; 7CC6
        ld   a,c                        ; 7CC7
        exx                             ; 7CC8
        or   a                          ; 7CC9
        ret  z                          ; 7CCA  맞지 않았으면 기록하지 않음
        jp   objB_store_hit_flags       ; 7CCB  HL = 상자(+0)를 넘김

; ---- probes_vs_objB_box   7CCEh  (파일 03CCEh)
; 객체 B의 상자 하나를 판정 점들과 비교한다.
; 입력: HL = 상자 레코드, IY = 객체 위치(상위 X, 하위 Y). 출력: C' = 피격 플래그를 합친 값. 파괴: AF, BC, DE, HL.
; 상자 +6(판정 대상): 0 = 플레이어와 탄, bit0만 = 플레이어만, bit1만 = 탄만, 둘 다 = 판정 없음.
probes_vs_objB_box:
        exx                             ; 7CCE
        ld   c,000h                     ; 7CCF  C' = 0: 아직 맞은 점 없음
        exx                             ; 7CD1
        push iy                         ; 7CD2  E = 객체 Y, D = 객체 X
        pop  de                         ; 7CD4
        inc  l                          ; 7CD5
        ld   a,(hl)                     ; 7CD6  상자 +1 = Y 오프셋
        add  a,e                        ; 7CD7
        ld   e,a                        ; 7CD8  E = 상자 위쪽
        inc  l                          ; 7CD9
        ld   a,(hl)                     ; 7CDA  상자 +2 = X 오프셋
        add  a,d                        ; 7CDB
        ld   d,a                        ; 7CDC  D = 상자 왼쪽
        inc  l                          ; 7CDD
        ld   c,(hl)                     ; 7CDE  C = 높이
        inc  l                          ; 7CDF
        ld   b,(hl)                     ; 7CE0  B = 너비
        inc  l                          ; 7CE1
        inc  l                          ; 7CE2
        ld   a,(hl)                     ; 7CE3  상자 +6 = 판정 대상
        rrca                            ; 7CE4  bit0을 carry로
        jr   c,L_7D13                   ; 7CE5  bit0 = 1: 탄은 보지 않음
        rrca                            ; 7CE7  bit1을 carry로
        jr   c,L_7D0E                   ; 7CE8  bit1 = 1: 탄만
        ld   hl,0eaffh                  ; 7CEA  inc l로 L이 00h이 되어 EA00h부터 시작
        call probe_vs_box               ; 7CED  플레이어의 점 3개
        call probe_vs_box               ; 7CF0
        call probe_vs_box               ; 7CF3

; 플레이어 탄의 점 최대 6개를 검사한다. probe_vs_box는 목록 끝(FFh)에서 carry = 1로 돌아온다.
L_7CF6:
        call probe_vs_box               ; 7CF6  첫 번째 탄
        ret  c                          ; 7CF9  목록 끝이면 마침
        call probe_vs_box               ; 7CFA
        ret  c                          ; 7CFD
        call probe_vs_box               ; 7CFE  세 번째 탄
        ret  c                          ; 7D01
        call probe_vs_box               ; 7D02  네 번째 탄
        ret  c                          ; 7D05
        call probe_vs_box               ; 7D06  다섯 번째 탄
        ret  c                          ; 7D09
        call probe_vs_box               ; 7D0A  여섯 번째 탄이 마지막
        ret                             ; 7D0D
L_7D0E:
        ld   hl,0ea08h                  ; 7D0E  플레이어 점을 건너뛰고 EA09h부터
        jr   L_7CF6                     ; 7D11  탄 6개 검사로
L_7D13:
        rrca                            ; 7D13  bit1 검사 (bit0은 이미 1)
        ret  c                          ; 7D14  bit0과 bit1이 모두 1: 판정 없음
        ld   hl,0eaffh                  ; 7D15  bit0만: 플레이어의 점 3개만
        call probe_vs_box               ; 7D18
        call probe_vs_box               ; 7D1B
        jp   probe_vs_box               ; 7D1E

; ---- probe_vs_box   7D21h  (파일 03D21h)
; 판정 점 하나가 상자 안에 있는지 검사한다.
; 입력: HL = 직전 점의 마지막 바이트(목록은 EA00h~EAFFh 안에서 돈다), E = 위, D = 왼쪽, C = 높이, B = 너비.
; 상자 안: 위 < Y <= 위 + 높이, 왼쪽 < X <= 왼쪽 + 너비(8비트로 감김). 출력: HL = 이 점의 마지막 바이트.
; C'에 더하는 플래그: 탄이면 무기의 피해 플래그, 플레이어면 04h(접촉).
; carry = 1은 목록 끝(FFh)이거나 플레이어 접촉이 인정된 때다. 탄이 맞으면 0이다. 파괴: A, D'E', H'L'.
probe_vs_box:
        inc  l                          ; 7D21
        ld   a,(hl)                     ; 7D22  맞음 표시 자리. FFh = 목록 끝
        rlca                            ; 7D23  FFh면 bit7이 carry로 나옴
        ret  c                          ; 7D24  목록 끝이면 carry = 1
        inc  l                          ; 7D25
        ld   a,e                        ; 7D26
        sub  (hl)                       ; 7D27  위 - 점 Y
        add  a,c                        ; 7D28  높이를 더해 넘치면 Y가 범위 안
        inc  l                          ; 7D29
        ret  nc                         ; 7D2A  Y가 상자 밖 (carry = 0)
        ld   a,d                        ; 7D2B
        sub  (hl)                       ; 7D2C  왼쪽 - 점 X
        add  a,b                        ; 7D2D  너비를 더해 넘치면 X가 범위 안
        ret  nc                         ; 7D2E  X가 상자 밖 (carry = 0)
        dec  l                          ; 7D2F  HL을 맞음 표시로 되돌림
        dec  l                          ; 7D30
        ld   (hl),001h                  ; 7D31  점의 맞음 표시 = 1
        inc  l                          ; 7D33
        inc  l                          ; 7D34
        ld   a,l                        ; 7D35  점의 X 자리 주소로 종류를 구분
        cp   00ah                       ; 7D36  02h, 05h, 08h = 플레이어, 0Bh 이상 = 탄
        jr   c,L_7D4A                   ; 7D38  플레이어의 점이면 접촉 처리로
        exx                             ; 7D3A
        ld   a,(g_weapon)               ; 7D3B  탄: 장비한 무기가 피해를 정함
        ld   e,a                        ; 7D3E
        ld   d,000h                     ; 7D3F
        ld   hl,tbl_weapon_damage_flag  ; 7D41  무기별 피해 플래그 표
        add  hl,de                      ; 7D44
        ld   a,(hl)                     ; 7D45
        or   c                          ; 7D46
        ld   c,a                        ; 7D47  C'에 피해 플래그를 합침 (carry = 0)
        exx                             ; 7D48
        ret                             ; 7D49

; 플레이어의 점이 상자에 들어왔을 때. 점프 중이거나 무적이면 접촉으로 치지 않는다(맞음 표시는 이미 1).
L_7D4A:
        ld   a,(g_player_height)        ; 7D4A
        cp   002h                       ; 7D4D  높이 2 이상으로 떠 있으면 부딪히지 않음
        ret  nc                         ; 7D4F  접촉 아님 (carry = 0)
        ld   a,(g_invincible_timer)     ; 7D50
        or   a                          ; 7D53  아이템 03h의 무적 중
        ret  nz                         ; 7D54  접촉 아님 (carry = 0)
        exx                             ; 7D55
        ld   a,004h                     ; 7D56  bit2 = 플레이어 접촉
        or   c                          ; 7D58
        ld   c,a                        ; 7D59  C'에 접촉 플래그를 합침
        exx                             ; 7D5A
        scf                             ; 7D5B  carry = 1: 접촉 인정
        ret                             ; 7D5C

; ---- player_hit_allowance_dec   7D5Dh  (파일 03D5Dh)
; 남은 피격 횟수(g_player_hp)를 1 줄인다. exx로 HL을 보존한다. objA_vs_probes가 접촉한 점마다 부른다.
; 음수가 되면 player_timers_and_death_check(뱅크 2 8967h)가 사망 상태로 바꾼다.
player_hit_allowance_dec:
        exx                             ; 7D5D
        ld   hl,g_player_hp             ; 7D5E
        dec  (hl)                       ; 7D61  접촉한 점 하나마다 1
        exx                             ; 7D62
        ret                             ; 7D63

; ---- objB_store_hit_flags   7D64h  (파일 03D64h)
; 모아 둔 피격 플래그 C'를 상자의 +5에 적는다. 입력: HL = 상자(+0). 출력: HL = 상자 + 5(되돌리지 않음).
; 객체 B의 갱신 루틴이 이 값을 읽고 지운다(objB_hit_damage_lookup).
objB_store_hit_flags:
        set  2,l                        ; 7D64  상자 주소의 L은 8의 배수이므로 +4
        inc  l                          ; 7D66  +5 = 피격 플래그
        cp   004h                       ; 7D67  결과를 쓰지 않는 비교
        exx                             ; 7D69
        ld   a,c                        ; 7D6A  A = C' (피격 플래그)
        exx                             ; 7D6B
        ld   (hl),a                     ; 7D6C  상자 +5에 기록
        ret                             ; 7D6D

; ---- tbl_weapon_damage_flag   7D6Eh-7D74h  (파일 03D6Eh, 7바이트)
; 무기 번호(g_weapon 0~6)별 피해 플래그. probe_vs_box가 C'에 합친다.
; 01h = 피해 1, 02h = 피해 2, 08h = 피해 3(객체 A의 obj_apply_damage 기준). 04h는 플레이어 접촉에 쓴다.
tbl_weapon_damage_flag:
        db 01h,02h,02h,02h,02h,08h,02h          ; 7D6E  무기 0은 1, 무기 5(六)는 3, 나머지는 2의 피해

; ---- player_shots_mark_hit   7D75h  (파일 03D75h)
; 무언가에 맞은 플레이어 탄을 없앨 탄으로 표시한다. collision_all의 마지막 단계다.
; probe_add_shots와 같은 순서로 배열과 목록을 함께 따라간다.
player_shots_mark_hit:
        ld   hl,0ea09h                  ; 7D75  HL' = 첫 탄의 맞음 표시
        exx                             ; 7D78
        ld   hl,g_player_shots          ; 7D79
        ld   b,006h                     ; 7D7C  탄 6칸
L_7D7E:
        ld   a,(hl)                     ; 7D7E
        or   a                          ; 7D7F  빈 칸은 목록에도 없음
        jr   z,L_7D8D                   ; 7D80  빈 칸은 목록도 넘기지 않음
        exx                             ; 7D82
        ld   a,(hl)                     ; 7D83  A = 맞음 표시
        inc  l                          ; 7D84  다음 점으로 (3바이트)
        inc  l                          ; 7D85
        inc  l                          ; 7D86
        dec  a                          ; 7D87  표시가 1이면 Z
        exx                             ; 7D88
        jr   nz,L_7D8D                  ; 7D89  맞지 않은 탄은 그대로
        ld   (hl),0ffh                  ; 7D8B  종류 FFh = 제거할 탄
L_7D8D:
        ld   de,00020h                  ; 7D8D  다음 탄 칸
        add  hl,de                      ; 7D90
        djnz L_7D7E                     ; 7D91
        ret                             ; 7D93

; ---- collide_enemyA   7D94h  (파일 03D94h)
; 객체 A 10칸을 판정 점들과 비교하고 맞은 객체에 피격을 적용한다. collision_all에서 부른다.
; exx를 한 번만 하고 pop하므로 검사할 때마다 레지스터 묶음이 바뀐다. HL, BC, DE를 모두 새로 채우므로 문제는 없다.
collide_enemyA:
        ld   hl,g_enemyA                ; 7D94
        ld   b,00ah                     ; 7D97  객체 A 10칸
L_7D99:
        ld   a,(hl)                     ; 7D99
        or   a                          ; 7D9A  타입 0 = 빈 칸
        jr   z,L_7DAA                   ; 7D9B  빈 칸은 건너뜀
        push hl                         ; 7D9D
        push bc                         ; 7D9E
        call objA_vs_probes             ; 7D9F  IX = 객체, C' = 피격 플래그
        exx                             ; 7DA2  C = 피격 플래그가 되도록 묶음을 바꿈
        ld   a,c                        ; 7DA3
        or   a                          ; 7DA4
        call nz,objA_apply_hit_flags    ; 7DA5  하나라도 맞았으면 적용
        pop  bc                         ; 7DA8
        pop  hl                         ; 7DA9
L_7DAA:
        ld   de,00080h                  ; 7DAA  칸 크기 80h
        add  hl,de                      ; 7DAD
        djnz L_7D99                     ; 7DAE  10칸 반복
        ret                             ; 7DB0

; ---- objA_vs_probes   7DB1h  (파일 03DB1h)
; 객체 A의 판정 상자(+70h)를 판정 점들과 비교한다. 입력: HL = 객체(+0). 출력: IX = 객체, C' = 피격 플래그.
; 상자: +70h dY, +71h dX, +72h 높이, +73h 너비, +74h 대상(1 탄만, 2 플레이어만, 3 없음, 그 밖(보통 0) 둘 다).
; 플레이어 접촉은 점마다 g_player_hp를 1 줄인다. 점 3개가 모두 닿으면 한 번에 3이 준다.
objA_vs_probes:
        exx                             ; 7DB1
        ld   c,000h                     ; 7DB2  C' = 0: 아직 맞은 점 없음
        exx                             ; 7DB4
        push hl                         ; 7DB5  IX = 객체
        pop  ix                         ; 7DB6
        inc  l                          ; 7DB8
        inc  l                          ; 7DB9
        inc  l                          ; 7DBA
        ld   e,(hl)                     ; 7DBB  E = 객체 Y (+03h)
        inc  l                          ; 7DBC
        inc  l                          ; 7DBD
        ld   d,(hl)                     ; 7DBE  D = 객체 X (+05h)
        ld   a,l                        ; 7DBF
        add  a,06bh                     ; 7DC0  +05h + 6Bh = +70h: 판정 상자
        ld   l,a                        ; 7DC2
        ld   a,(hl)                     ; 7DC3
        add  a,e                        ; 7DC4  Y 오프셋을 더해 상자 위쪽
        ld   e,a                        ; 7DC5
        inc  l                          ; 7DC6
        ld   a,(hl)                     ; 7DC7
        add  a,d                        ; 7DC8  X 오프셋을 더해 상자 왼쪽
        ld   d,a                        ; 7DC9
        inc  l                          ; 7DCA
        ld   c,(hl)                     ; 7DCB  C = 높이
        inc  l                          ; 7DCC
        ld   b,(hl)                     ; 7DCD  B = 너비
        inc  l                          ; 7DCE
        ld   a,(hl)                     ; 7DCF  +74h = 판정 대상
        dec  a                          ; 7DD0
        jr   z,L_7E05                   ; 7DD1  1: 탄만
        dec  a                          ; 7DD3
        jr   z,L_7E0A                   ; 7DD4  2: 플레이어만
        dec  a                          ; 7DD6
        ret  z                          ; 7DD7  3: 판정 없음
        ld   hl,0eaffh                  ; 7DD8  그 밖: 플레이어 점부터 모두
        call probe_vs_box               ; 7DDB  플레이어의 점 1
        call c,player_hit_allowance_dec ; 7DDE  carry = 접촉 인정
        call probe_vs_box               ; 7DE1  플레이어의 점 2
        call c,player_hit_allowance_dec ; 7DE4  점마다 따로 감소
        call probe_vs_box               ; 7DE7  플레이어의 점 3
        call c,player_hit_allowance_dec ; 7DEA  점마다 따로 감소

; 플레이어 탄의 점 최대 6개를 검사한다. 목록 끝(FFh)에서 carry = 1로 마친다.
L_7DED:
        call probe_vs_box               ; 7DED  첫 번째 탄
        ret  c                          ; 7DF0  목록 끝
        call probe_vs_box               ; 7DF1
        ret  c                          ; 7DF4
        call probe_vs_box               ; 7DF5  세 번째 탄
        ret  c                          ; 7DF8
        call probe_vs_box               ; 7DF9  네 번째 탄
        ret  c                          ; 7DFC
        call probe_vs_box               ; 7DFD  다섯 번째 탄
        ret  c                          ; 7E00
        call probe_vs_box               ; 7E01  여섯 번째 탄이 마지막
        ret                             ; 7E04
L_7E05:
        ld   hl,0ea08h                  ; 7E05  플레이어 점을 건너뛰고 EA09h부터
        jr   L_7DED                     ; 7E08  탄 6개 검사로
L_7E0A:
        ld   hl,0eaffh                  ; 7E0A  플레이어의 점 3개만 검사
        call probe_vs_box               ; 7E0D
        call c,player_hit_allowance_dec ; 7E10  접촉이면 피격 횟수 감소
        call probe_vs_box               ; 7E13
        call c,player_hit_allowance_dec ; 7E16  점마다 따로 감소
        call probe_vs_box               ; 7E19
        call c,player_hit_allowance_dec ; 7E1C
        ret                             ; 7E1F

; ---- objA_apply_hit_flags   7E20h  (파일 03E20h)
; 객체 A에 피격을 적용한다. 입력: IX = 객체, C = 피격 플래그(bit0, 1, 3 탄의 피해, bit2 플레이어 접촉).
; 보통 객체: +13h에 플래그를 적어 두면 다음 갱신 때 obj_apply_damage가 HP(+12h)에서 뺀다.
; 몸통 공격(g_ram_timer) 중의 접촉은 HP를 1, 피해를 2로 만들어 반드시 쓰러뜨린다.
; 뱀형 적(0Ah 머리, 0Bh 몸통)은 snake_redirect_hit이 꼬리 쪽 마디부터 없앤다.
objA_apply_hit_flags:
        ld   a,(ix+000h)                ; 7E20  +00h = 객체 타입
        ld   (g_unused_hit_obj_type),a  ; 7E23  방금 맞은 타입 (읽는 코드를 찾지 못함)
        cp   00ah                       ; 7E26  0Ah = 뱀형 적의 머리
        jp   z,L_7E47                   ; 7E28
        cp   00bh                       ; 7E2B  0Bh = 뱀형 적의 몸통
        jp   z,L_7E59                   ; 7E2D
        ld   a,(g_ram_timer)            ; 7E30  몸통 공격 중인가
        or   a                          ; 7E33
        jr   z,L_7E3A                   ; 7E34  아니면 피격 플래그만 적음
        bit  2,c                        ; 7E36  플레이어가 부딪쳤는가
        jr   nz,L_7E3E                  ; 7E38  몸통 공격 중의 접촉이면 처치
L_7E3A:
        ld   (ix+013h),c                ; 7E3A  +13h = 피격 플래그. 접촉(bit2)만으로는 HP가 줄지 않음
        ret                             ; 7E3D
L_7E3E:
        ld   (ix+012h),001h             ; 7E3E  +12h = HP를 1로
        ld   (ix+013h),002h             ; 7E42  +13h = 피해 2: HP가 음수가 되어 처치됨
        ret                             ; 7E46

; 뱀의 머리(타입 0Ah): 탄에 맞거나 몸통 공격으로 부딪치면 마디 하나를 없앤다. 보통 접촉은 무시한다.
L_7E47:
        ld   a,(g_ram_timer)            ; 7E47  몸통 공격 타이머
        or   a                          ; 7E4A
        jr   z,L_7E52                   ; 7E4B  몸통 공격이 아니면 탄 피격만 봄
        bit  2,c                        ; 7E4D  플레이어 접촉
        jp   nz,snake_redirect_hit_keep_ix; 7E4F  +17h가 가리키는 마지막 마디로 피격을 넘김
L_7E52:
        ld   a,c                        ; 7E52
        and  00bh                       ; 7E53  탄의 피해 비트만 (접촉 04h 제외)
        ret  z                          ; 7E55  접촉뿐이면 무시
        jp   snake_redirect_hit_keep_ix ; 7E56  탄에 맞은 머리도 마지막 마디로 피격을 넘김

; 뱀의 몸통(타입 0Bh): 몸통 공격 중일 때만 반응하며, 머리를 통해 마지막 마디를 없앤다. 탄은 피해를 주지 못한다.
; 이때 플래그가 접촉인지 탄인지는 따지지 않는다.
L_7E59:
        ld   a,(g_ram_timer)            ; 7E59  몸통 공격 타이머
        or   a                          ; 7E5C
        ret  z                          ; 7E5D  몸통 공격이 아니면 무시
        push ix                         ; 7E5E
        ld   l,(ix+01ah)                ; 7E60  +1Ah/+1Bh = 머리 객체의 주소
        ld   h,(ix+01bh)                ; 7E63
        push hl                         ; 7E66  IX = 머리
        pop  ix                         ; 7E67
        call snake_redirect_hit_keep_ix ; 7E69  머리의 +17h가 가리키는 마디를 처치
        pop  ix                         ; 7E6C
        ret                             ; 7E6E

; ---- collide_items   7E6Fh  (파일 03E6Fh)
; 플레이어가 닿은 아이템을 줍는다. collision_all에서 부른다. 사망 상태(2)면 아무것도 하지 않는다.
; 버그로 보임: item_check_pickup은 실패하면 기준점 묶음, 성공하면 반복용 묶음으로 돌아오는데 7E91h는 늘 exx를 한다.
; 그래서 하나를 주운 뒤에는 두 묶음이 뒤바뀌고, 같은 틱의 나머지 아이템은 틀린 기준점(예: X 00h, Y 10h)으로 검사된다.
; 다음 틱에는 기준점을 새로 계산하므로 정상으로 돌아온다.
collide_items:
        ld   a,(g_player_state)         ; 7E6F
        cp   002h                       ; 7E72  2 = 사망
        ret  z                          ; 7E74  사망 중에는 줍지 못함
        ld   a,(g_player_draw_y)        ; 7E75  화면에 그리는 좌표를 씀 (점프 높이 반영)
        sub  002h                       ; 7E78
        ld   e,a                        ; 7E7A  E = 기준 Y = 그리기 Y - 2
        ld   a,(g_player_draw_x)        ; 7E7B
        sub  002h                       ; 7E7E
        ld   d,a                        ; 7E80  D = 기준 X = 그리기 X - 2
        exx                             ; 7E81  기준점은 다른 묶음(D', E')에 둠
        ld   hl,g_items                 ; 7E82
        ld   b,010h                     ; 7E85  아이템 16칸
L_7E87:
        ld   a,(hl)                     ; 7E87
        cp   003h                       ; 7E88  상태 3(대기)만 주울 수 있음
        jr   nz,L_7E94                  ; 7E8A  다른 상태는 건너뜀
        push hl                         ; 7E8C
        push bc                         ; 7E8D
        call item_check_pickup          ; 7E8E  실패하면 기준점 묶음인 채로 돌아옴
        exx                             ; 7E91  실패를 전제로 반복용 묶음으로 되돌림
        pop  bc                         ; 7E92
        pop  hl                         ; 7E93
L_7E94:
        ld   de,00010h                  ; 7E94  칸 크기 10h
        add  hl,de                      ; 7E97
        djnz L_7E87                     ; 7E98  16칸 반복
        ret                             ; 7E9A

; ---- item_check_pickup   7E9Bh  (파일 03E9Bh)
; 아이템 하나가 플레이어에 닿았는지 보고, 닿았으면 효과를 적용하고 1점을 더한다.
; 입력: HL = 아이템 칸(+0), D' = 기준 X, E' = 기준 Y.
; 닿는 범위: 아이템 X가 기준 X-14h~기준 X-1, Y가 기준 Y-14h~기준 Y-1.
; 실패하면 exx가 한 번 된 상태로, 성공하면 들어올 때의 묶음으로 돌아온다(위 collide_items의 버그 원인).
item_check_pickup:
        inc  l                          ; 7E9B
        inc  l                          ; 7E9C
        ld   a,(hl)                     ; 7E9D  +2 = 아이템 Y
        ex   af,af'                     ; 7E9E  Y는 AF'에 보관
        inc  l                          ; 7E9F
        ld   a,(hl)                     ; 7EA0  +3 = 아이템 X
        exx                             ; 7EA1  기준점 묶음으로
        sub  d                          ; 7EA2  X 차이
        add  a,014h                     ; 7EA3  넘치면 차이가 -14h~-1
        ret  nc                         ; 7EA5  X가 범위 밖: 묶음이 바뀐 채 복귀
        ex   af,af'                     ; 7EA6  A = 아이템 Y
        sub  e                          ; 7EA7  Y 차이
        add  a,014h                     ; 7EA8  넘치면 차이가 -14h~-1
        ret  nc                         ; 7EAA  Y가 범위 밖
        exx                             ; 7EAB  반복용 묶음으로 되돌아옴
        push af                         ; 7EAC
        push hl                         ; 7EAD
        push de                         ; 7EAE
        push bc                         ; 7EAF
        call item_pickup                ; 7EB0  HL = 아이템 칸 + 3을 넘김
        ld   hl,00001h                  ; 7EB3  줍기만 해도 1점
        call add_score                  ; 7EB6
        pop  bc                         ; 7EB9
        pop  de                         ; 7EBA
        pop  hl                         ; 7EBB
        pop  af                         ; 7EBC
        ret                             ; 7EBD

; ---- item_pickup   7EBEh  (파일 03EBEh)
; 아이템을 주웠을 때의 처리. 입력: HL = 아이템 칸 + 3. 상태를 4로 바꾸어 다음 갱신에서 지워지게 한다.
; 번호 01h~0Eh: 5점을 더하고 효과 루틴으로 분기(C = 번호). 0Fh~29h: 보유 표시와 10점. 호출자가 1점을 더 준다.
item_pickup:
        dec  l                          ; 7EBE
        dec  l                          ; 7EBF
        ld   a,(hl)                     ; 7EC0  +1 = 아이템 번호
        ld   c,a                        ; 7EC1  C = 번호: item_count_inc가 씀
        dec  l                          ; 7EC2
        ld   (hl),004h                  ; 7EC3  상태 4: 배경 복원 후 제거
        cp   00fh                       ; 7EC5  0Fh부터는 효과 없이 갖기만 하는 아이템
        jr   nc,L_7EF1                  ; 7EC7
        push af                         ; 7EC9
        ld   hl,00005h                  ; 7ECA  5점 (점수는 이진값)
        call add_score                  ; 7ECD  추가 잔기 계산도 함께 처리됨
        pop  af                         ; 7ED0
        dec  a                          ; 7ED1  분기표 색인 = 번호 - 1
        call jump_inline_table          ; 7ED2  바로 뒤의 분기표로 점프

; ---- tbl_item_effect   7ED5h-7EF0h  (파일 03ED5h, 28바이트)
; item_pickup의 분기표. 색인 = 아이템 번호 - 1(번호 01h~0Eh). CALL jump_inline_table 바로 뒤의 워드 14개다.
; 9번 item_fx_count_only, 0Ah와 0Bh item_fx_0A_0B_map, 0Ch item_fx_counter_01_0C,
; 0Dh item_fx_0D_scroll_stop, 0Eh item_fx_0E_warp_ticket.
tbl_item_effect:
        dw item_fx_counter_01_0C        ; 7ED5  01h 이동 속도
        dw item_fx_02_screen_clear      ; 7ED7  02h 화면의 적 일괄 파괴
        dw item_fx_03_invincible        ; 7ED9  03h 무적
        dw item_fx_04_shot_power        ; 7EDB  04h 사격 단계
        dw item_fx_05_ram_invincible            ; 7EDD  05h 몸통 공격
        dw item_fx_count_only           ; 7EDF  06h 큰 깃털
        dw item_fx_set_timer_13         ; 7EE1  07h (효과를 읽는 코드를 찾지 못함)
        dw item_fx_count_only           ; 7EE3  08h 깃털
        dw item_fx_count_only           ; 7EE5  [8]
        dw item_fx_0A_0B_map            ; 7EE7  [9]
        dw item_fx_0A_0B_map            ; 7EE9  [10]
        dw item_fx_counter_01_0C        ; 7EEB  [11]
        dw item_fx_0D_scroll_stop       ; 7EED  [12]
        dw item_fx_0E_warp_ticket       ; 7EEF  [13]

; 번호 0Fh 이상(영목, 마음의 구슬): 보유 칸을 1 늘리고 효과음 28h와 10점.
L_7EF1:
        cp   02ah                       ; 7EF1  2Ah 이상은 없는 번호
        jp   nc,L_7BF9                  ; 7EF3  처리하지 않고 돌아감
        call item_count_inc             ; 7EF6  한도(대부분 1)까지만 늘어남
        ld   a,028h                     ; 7EF9  효과음 28h
        call sound_request_filtered     ; 7EFB
        ld   hl,0000ah                  ; 7EFE  10점
        jp   add_score                  ; 7F01

; ---- item_fx_02_screen_clear   7F04h  (파일 03F04h)
; 아이템 02h(붉은 잎): 화면의 적 일괄 파괴를 요청한다. 보유 칸은 늘리지 않는다.
; 다음 플레이 틱에 mass_destroy_latch(666Eh)가 g_screen_clear_now로 옮기고 효과음 21h를 낸다.
item_fx_02_screen_clear:
        ld   a,001h                     ; 7F04
        ld   (g_mass_destroy_req),a     ; 7F06  요청만 남김
        ret                             ; 7F09

; ---- item_fx_0D_scroll_stop   7F0Ah  (파일 03F0Ah)
; 아이템 0Dh(모래시계): 5Ah틱 동안 스크롤을 멈춘다. scroll_update가 타이머를 줄이고, 끝나면 원래 곡을 되살린다.
; 사운드 4Ch는 연주 중이던 채널을 저장하고 시작하는 곡이다.
item_fx_0D_scroll_stop:
        call item_count_inc             ; 7F0A  HL = 이 아이템의 칸(g_scroll_stop_timer)
        ld   (hl),05ah                  ; 7F0D  90틱. 늘린 개수는 이 값으로 덮어씀
        ld   a,(g_snd_save_lock)        ; 7F0F  이미 다른 곡 위에 겹쳐 연주 중인가
        or   a                          ; 7F12
        ret  nz                         ; 7F13  그렇다면 곡을 다시 시작하지 않음
        ld   a,04ch                     ; 7F14  스크롤 정지 중의 곡
        jp   sound_request_filtered     ; 7F16

; ---- item_fx_03_invincible   7F19h  (파일 03F19h)
; 아이템 03h(항아리): 무적 타이머를 건다. 몸통 공격은 해제된다(두 효과는 함께 켜지지 않는다).
item_fx_03_invincible:
        xor  a                          ; 7F19  두 타이머는 함께 켜지지 않음
        ld   (g_ram_timer),a            ; 7F1A  몸통 공격 해제
        jr   item_fx_set_timer_13       ; 7F1D  C = 03h이므로 g_invincible_timer에 0Dh

; ---- item_fx_05_ram_invincible   7F1Fh  (파일 03F1Fh)
; 아이템 05h(호리병): 몸통 공격 타이머를 건다. 무적은 해제된다. 아래 item_fx_set_timer_13로 이어진다.
item_fx_05_ram_invincible:
        xor  a                          ; 7F1F
        ld   (g_invincible_timer),a     ; 7F20  무적 해제. 이어서 g_ram_timer에 0Dh

; ---- item_fx_set_timer_13   7F23h  (파일 03F23h)
; 아이템 칸을 타이머로 써서 0Dh를 넣는다. 입력: C = 번호(03h, 05h, 07h). 07h의 칸(C868h)을 읽는 코드는 찾지 못함.
; 03h와 05h의 타이머는 32프레임마다 1씩 준다(뱅크 2 8967h). 이름의 0D는 아이템 번호가 아니라 넣는 값이다.
item_fx_set_timer_13:
        call item_count_inc             ; 7F23  HL = 이 번호의 칸
        ld   (hl),00dh                  ; 7F26  0Dh × 32프레임. 늘린 개수는 덮어씀
        ld   a,018h                     ; 7F28  효과음 18h
        jp   sound_request_filtered     ; 7F2A

; ---- item_fx_counter_01_0C   7F2Dh  (파일 03F2Dh)
; 아이템 01h(신발, 이동 속도 단계)와 0Ch(효과를 읽는 코드 없음): 개수만 늘린다.
item_fx_counter_01_0C:
        call item_count_inc             ; 7F2D  한도: 01h는 3, 0Ch는 1
        call c,noop_hook_item_counter   ; 7F30  늘었을 때 부르지만 내용이 없는 루틴
        ld   a,018h                     ; 7F33  효과음 18h
        jp   sound_request_filtered     ; 7F35

; ---- item_fx_0A_0B_map   7F38h  (파일 03F38h)
; 아이템 0Ah(지역 지도)와 0Bh(스테이지 지도): 사용 횟수를 늘리고 현재 스테이지의 비트를 켠다.
; 횟수가 한도(6)에 닿아 있으면 비트도 켜지 않고 소리도 내지 않는다.
item_fx_0A_0B_map:
        call item_count_inc             ; 7F38  HL = g_area_map_uses 또는 g_stage_map_count
        ret  nc                         ; 7F3B  한도에 닿아 있음
        inc  hl                         ; 7F3C  다음 바이트 = 지도를 얻은 스테이지 비트
        ld   a,(g_stage)                ; 7F3D
        ld   b,a                        ; 7F40  B = 스테이지 번호(1~6)
        call bit_mask_from_index        ; 7F41  A = 1 << (스테이지 - 1)
        or   (hl)                       ; 7F44  이미 얻은 스테이지에 더함
        ld   (hl),a                     ; 7F45  지도를 볼 수 있는 스테이지 기록
        ld   a,018h                     ; 7F46  효과음 18h
        jp   sound_request_filtered     ; 7F48

; ---- item_fx_0E_warp_ticket   7F4Bh  (파일 03F4Bh)
; 아이템 0Eh(나침반): 스테이지 이동권(g_warp_tickets)을 늘린다.
item_fx_0E_warp_ticket:
        call item_count_inc             ; 7F4B  한도 1
        ld   a,018h                     ; 7F4E  효과음 18h
        jp   sound_request_filtered     ; 7F50

; ---- item_fx_count_only   7F53h  (파일 03F53h)
; 아이템 06h, 08h, 09h: 칸의 수만 늘린다. 09h는 g_keep_equip_stock(장비 유지)이다.
; 06h와 08h(깃털)는 item_spawn_kind가 객체 A 2Dh/2Eh로 바꾸어 내보내므로 보통 이 길로 오지 않는다.
item_fx_count_only:
        call item_count_inc             ; 7F53  한도: 06h와 08h는 C8h, 09h는 5
        ld   a,018h                     ; 7F56  효과음 18h
        jp   sound_request_filtered     ; 7F58

; ---- item_count_inc   7F5Bh  (파일 03F5Bh)
; 아이템 칸을 한도 안에서 1 늘린다. 입력: C = 번호.
; 출력: HL = 칸 주소(C84Ch + 4 × 번호), carry = 1이면 늘렸음. 파괴: A, B, DE.
item_count_inc:
        call item_check_limit           ; 7F5B  carry = 한도 미만, HL = 칸 주소
        ret  nc                         ; 7F5E  이미 한도
        inc  (hl)                       ; 7F5F  보유 수 + 1
        scf                             ; 7F60  inc와 상관없이 늘렸음을 알림
        ret                             ; 7F61

; ---- item_check_limit   7F62h  (파일 03F62h)
; 아이템을 더 가질 수 있는지 본다. 입력: C = 번호(1부터). 출력: carry = 1이면 한도 미만, HL = 칸 주소. 파괴: A, B, DE.
; item_spawn(73E1h)과 뱅크 2 96E2h도 불러서, 한도에 닿은 아이템은 내보내지 않는다.
item_check_limit:
        ld   a,c                        ; 7F62
        dec  a                          ; 7F63  칸은 번호 1부터
        add  a,a                        ; 7F64  칸 간격 4바이트
        add  a,a                        ; 7F65  합쳐서 × 4: 칸 하나가 4바이트
        ld   l,a                        ; 7F66
        ld   h,000h                     ; 7F67
        ld   de,g_item_speed_lv         ; 7F69  번호 1의 칸 C850h
        add  hl,de                      ; 7F6C
        ld   a,(hl)                     ; 7F6D  현재 보유 수 (또는 타이머)
        ex   de,hl                      ; 7F6E  DE = 칸 주소
        ld   b,000h                     ; 7F6F  BC = 번호 (한도 표 색인)
        ld   hl,tbl_item_limit          ; 7F71  표는 번호 0부터
        add  hl,bc                      ; 7F74
        cp   (hl)                       ; 7F75  보유 수 < 한도면 carry
        ex   de,hl                      ; 7F76  HL = 칸 주소로 되돌림
        ret                             ; 7F77

; ---- noop_hook_item_counter   7F78h  (파일 03F78h)
; 내용이 없는 루틴. item_fx_counter_01_0C가 개수를 늘렸을 때 부른다.
noop_hook_item_counter:
        ret                             ; 7F78

; ---- tbl_item_limit   7F79h-7FA0h  (파일 03F79h, 40바이트)
; 아이템 번호별 보유 한도 40바이트. 색인 = 번호(0번은 안 씀). item_check_limit이 읽는다.
; 01h 신발 3, 02h 붉은 잎 FFh, 03h 항아리 FFh, 04h 사격 단계 3, 05h 호리병 FFh, 06h 큰 깃털 C8h, 07h 미사용 3,
; 08h 깃털 C8h, 09h 장비 유지 5, 0Ah 지역 지도 6, 0Bh 스테이지 지도 6, 0Ch 미사용 1, 0Dh 모래시계 FFh, 0Eh 나침반 1.
; 0Fh~27h(영목, 마음의 구슬)는 모두 1이다.
; 표는 번호 27h에서 끝난다. 28h(마음의 구슬 充)는 표 밖, 곧 바로 뒤 item_fx_04_shot_power의 첫 바이트 CDh를
; 한도로 읽는다. 숨은 아이템은 보유 수가 0일 때만 나오므로 드러나는 차이는 없는 것으로 보인다(추정).
; 실제로 쓰이는 것이 확인된 가장 큰 번호는 28h다.
tbl_item_limit:
        db 01h,03h,0FFh,0FFh,03h,0FFh,0C8h,03h,0C8h,05h,06h,06h,01h,0FFh,01h,01h    ; 7F79  번호 00h~0Fh
        db 01h,01h,01h,01h,01h,01h,01h,01h,01h,01h,01h,01h,01h,01h,01h,01h          ; 7F89  번호 10h~1Fh
        db 01h,01h,01h,01h,01h,01h,01h,01h      ; 7F99  번호 20h~27h

; ---- item_fx_04_shot_power   7FA1h  (파일 03FA1h)
; 아이템 04h(붉은 벌레): 사격 단계를 올리고 탄 성능을 다시 정한다. 아래 shot_power_apply로 이어진다.
item_fx_04_shot_power:
        call item_count_inc             ; 7FA1  g_shot_power + 1 (한도 3)
        ld   a,018h                     ; 7FA4  효과음 18h
        call sound_request_filtered     ; 7FA6

; ---- shot_power_apply   7FA9h  (파일 03FA9h)
; 사격 단계에 맞는 동시 발사 수와 탄 수명을 정한다. 입력: g_shot_power. 파괴: A, DE, HL.
; 단계의 범위 검사는 없다. 뱅크 1(데모), 2(자동 연사), 6(암호, 키워드)에서도 부른다.
shot_power_apply:
        ld   a,(g_shot_power)           ; 7FA9  사격 단계 (0~2가 정상 항목)
        ld   de,tbl_shot_power          ; 7FAC
        call read_word_table_de         ; 7FAF  E = 동시 발사 수, D = 수명
        ld   a,e                        ; 7FB2
        ld   (g_shot_max),a             ; 7FB3  화면에 함께 있을 수 있는 탄 수
        ld   a,d                        ; 7FB6
        ld   (g_shot_lifetime),a        ; 7FB7  탄 수명(틱)
        ret                             ; 7FBA

; ---- tbl_shot_power   7FBBh-7FC0h  (파일 03FBBh, 6바이트)
; 사격 단계별 {동시 발사 수 g_shot_max, 탄 수명 g_shot_lifetime}. 단계 0~2의 세 항목뿐이다.
; 단계 3은 바로 뒤 7FC1h의 명령 바이트 06h, 00h를 읽는다. 발사 수 6, 수명 0이 되며, 수명은 첫 감소에서 FFh로 돌아
; 256틱이 된다. 단계 3은 아이템 04h(한도 3), 데모, 암호와 키워드로 될 수 있다.
; 자동 연사(g_cheat_autofire) 중에는 뱅크 2 8F5Ch가 단계를 4로 만들어 7FC3h의 B7h, C8h(발사 수 183, 수명 200)를
; 읽는다. 의도한 것인지는 알 수 없다.
tbl_shot_power:
        db 01h,12h                      ; 7FBB  단계 0: 1발, 수명 18틱
        db 03h,14h                      ; 7FBD  단계 1: 3발, 수명 20틱
        db 06h,16h                      ; 7FBF  단계 2: 6발, 수명 22틱

; ---- bit_index_from_mask   7FC1h  (파일 03FC1h)
; 켜져 있는 가장 낮은 비트의 번호를 구한다. bit_mask_from_index의 역함수로 보인다(추정).
; 입력: A = 비트값. 출력: B = 비트 번호 + 1(A가 0이면 0). 호출하는 코드를 찾지 못함.
; 첫 4바이트는 tbl_shot_power의 단계 3과 4로도 읽힌다.
bit_index_from_mask:
        ld   b,000h                     ; 7FC1  이 명령의 06h, 00h가 단계 3의 값으로 읽힘
        or   a                          ; 7FC3  or a와 ret z의 B7h, C8h가 단계 4의 값으로 읽힘
        ret  z                          ; 7FC4  켜진 비트가 없으면 0
L_7FC5:
        inc  b                          ; 7FC5
        rrca                            ; 7FC6  최하위 비트를 carry로
        jr   nc,L_7FC5                  ; 7FC7  1인 비트가 나올 때까지
        ret                             ; 7FC9

; ---- bit_mask_from_index   7FCAh  (파일 03FCAh)
; 번호를 비트값으로 바꾼다. 입력: B = 번호(1부터). 출력: A = 1 << (B - 1), B = 0.
; 지도 아이템이 스테이지 비트를 만들 때 쓴다.
bit_mask_from_index:
        ld   a,080h                     ; 7FCA  한 번 돌리면 01h
L_7FCC:
        rlca                            ; 7FCC  B번 왼쪽으로 회전
        djnz L_7FCC                     ; 7FCD  끝나면 1 << (B - 1)
        ret                             ; 7FCF

; ---- collide_enemy_shots   7FD0h  (파일 03FD0h)
; 적 탄 8칸이 플레이어에 맞았는지 검사한다. collision_all에서 부른다.
; 맞는 범위: 탄 X가 플레이어 X-6~X+5, Y가 플레이어 Y-10h~Y-1. 맞으면 탄을 없애고 g_player_hp를 1 줄인다.
; 점프 높이가 3 이상이거나 무적이면 검사하지 않는다. 마지막 djnz가 뱅크 경계에 걸쳐 있어 뱅크 2가 8000h에 있어야 한다.
collide_enemy_shots:
        ld   a,(g_player_height)        ; 7FD0  점프 높이(픽셀)
        cp   003h                       ; 7FD3  높이 3 이상이면 탄이 아래로 지나감
        ret  nc                         ; 7FD5
        ld   a,(g_invincible_timer)     ; 7FD6
        or   a                          ; 7FD9  아이템 03h의 무적 중
        ret  nz                         ; 7FDA  무적이면 탄이 그대로 지나감
        ld   a,(g_player_y)             ; 7FDB
        sub  010h                       ; 7FDE  판정 상자 위쪽
        ld   e,a                        ; 7FE0
        ld   a,(g_player_x)             ; 7FE1
        sub  006h                       ; 7FE4  판정 상자 왼쪽
        ld   d,a                        ; 7FE6
        exx                             ; 7FE7  기준점은 다른 묶음(D', E')에 둠
        ld   ix,g_enemy_shots           ; 7FE8  적 탄 배열
        ld   b,008h                     ; 7FEC  8칸
L_7FEE:
        ld   a,(ix+000h)                ; 7FEE
        or   a                          ; 7FF1  종류 0 = 빈 칸
        jr   z,L_7FFA                   ; 7FF2  빈 칸은 건너뜀
        push bc                         ; 7FF4
        call enemy_shot_hit_player_check; 7FF5  뱅크 2 8002h. exx로 기준점 묶음에 들어가 그대로 돌아옴
        exx                             ; 7FF8  반복용 묶음으로 되돌림
        pop  bc                         ; 7FF9
L_7FFA:
        ld   de,00080h                  ; 7FFA  칸 크기 80h
        add  ix,de                      ; 7FFD

; 뱅크 경계에 걸친 명령. DJNZ L_7FEE의 첫 바이트만 여기 있고, 변위(0EDh)는 뱅크 2의 첫 바이트다.
; 이 코드가 실행될 때 8000h에는 항상 뱅크 2가 있어야 한다.
        db   010h                       ; 7FFF  djnz L_7FEE의 명령 바이트만

; ---- 뱅크 1 끝
