; =============================================================================================
; 불새 봉황편 (火の鳥 鳳凰編, Konami RC747, MSX2) - 뱅크 6
; ROM 파일 0C000h-0DFFFh, 실행 창 A000h-BFFFh
; 엔딩, 암호 화면, 아이템 정보, 메시지 화면. 엔딩 그림과 플레이어 그림, 글도 들어 있다.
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
sound_request:                       equ 41C1h     ; bank 0
next_substate:                       equ 4348h     ; bank 0
set_state_from_b:                    equ 43EDh     ; bank 0
return_to_boot_seq:                  equ 4447h     ; bank 0
draw_bcd_digits:                     equ 4850h     ; bank 0
read_word_table_de:                  equ 486Ch     ; bank 0
read_word_table_hl:                  equ 4875h     ; bank 0
reload_font_and_area_tiles:          equ 4881h     ; bank 0
reload_area_tile_graphics:           equ 488Ah     ; bank 0
bin16_to_bcd:                        equ 4893h     ; bank 0
popup_window_open:                   equ 4941h     ; bank 0
popup_window_open_at_de:             equ 4944h     ; bank 0
fill_rect_scrolled:                  equ 4961h     ; bank 0
popup_window_close_reload_tiles:     equ 4972h     ; bank 0
popup_window_close_from_de:          equ 497Bh     ; bank 0
sprite_table_flip:                   equ 4B4Dh     ; bank 0
sprite_upload:                       equ 4B7Ah     ; bank 0
vdp_apply_vscroll:                   equ 4C65h     ; bank 0
screen_clear_and_enable:             equ 4C8Dh     ; bank 0
screen_disable:                      equ 4CA3h     ; bank 0
sprites_disable:                     equ 4CEDh     ; bank 0
sprites_enable:                      equ 4CF8h     ; bank 0
palette_set:                         equ 4D03h     ; bank 0
vdp_fill_rect:                       equ 4E0Bh     ; bank 0
vdp_copy_rect:                       equ 4E47h     ; bank 0
draw_text_list_scrolled:             equ 4FBEh     ; bank 0
erase_text_list_scrolled:            equ 4FC2h     ; bank 0
draw_text_run_scrolled:              equ 4FC8h     ; bank 0
draw_char_scrolled:                  equ 4FE7h     ; bank 0
copy_tile_rect_to_ring:              equ 51C2h     ; bank 0
copy_tile_rect_to_buffer_ea00:       equ 51C8h     ; bank 0
vdp_copy_logical_scrolled:           equ 51EAh     ; bank 0
load_tiles_at_block:                 equ 5469h     ; bank 0
load_message_window_tiles:           equ 558Ah     ; bank 0
load_ending_tiles_picture1:          equ 5592h     ; bank 0
load_ending_tiles_picture2:          equ 559Ah     ; bank 0
load_area_palettes:                  equ 55A2h     ; bank 0
palette_load_list_banked4:           equ 55C6h     ; bank 0
sprite_script_run_banked:            equ 563Eh     ; bank 0
load_weapon_sprite_pattern:          equ 566Eh     ; bank 0
blit_ring_to_screen:                 equ 589Fh     ; bank 0
draw_map_tile_rect:                  equ 58ADh     ; bank 0
draw_buffer_ea00_screen:             equ 58DCh     ; bank 0
map_setup:                           equ 5900h     ; bank 0
draw_title_logo:                     equ 5AC0h     ; bank 0
palette_fade_in_2_entries:           equ 5B25h     ; bank 0
palette_fade_out_2_entries:          equ 5B31h     ; bank 0
palette_fade_begin:                  equ 5B5Eh     ; bank 0
palette_fade_set_target:             equ 5B70h     ; bank 0
mem_clear_bc_plus_1:                 equ 5DE9h     ; bank 0
obj_b_init_slot:                     equ 6134h     ; bank 1
obj_b_load_part:                     equ 6160h     ; bank 1
obj_b_load_next_part:                equ 61A3h     ; bank 1
obj_b_list_terminate:                equ 61CDh     ; bank 1
objB_flush_pending_parts:            equ 623Ch     ; bank 1
play_latch_destroy_freeze_requests:  equ 6654h     ; bank 1
enemyA_update_slots:                 equ 681Ch     ; bank 1
obj_apply_accel:                     equ 68F7h     ; bank 1
enemyA_apply_shapes:                 equ 6B1Fh     ; bank 1
enemyA_sprites_to_sat:               equ 6BDAh     ; bank 1
object_a_alloc:                      equ 6D62h     ; bank 1
anim_colors:                         equ 70FDh     ; bank 1
spawn_obj_b_kind_from_b:             equ 7349h     ; bank 1
spawn_state_clear:                   equ 74E7h     ; bank 1
enemyB_update_all:                   equ 7537h     ; bank 1
obj_b_free:                          equ 75CCh     ; bank 1
enemyB_draw_all:                     equ 7601h     ; bank 1
set_vy:                              equ 792Ah     ; bank 1
enemyA_array_clear:                  equ 7B01h     ; bank 1
item_state2_show_icon:               equ 7B5Eh     ; bank 1
shot_power_apply:                    equ 7FA9h     ; bank 1
clear_timed_item_effects:            equ 80CFh     ; bank 2
tile16_index_to_sheet_xy:            equ 819Bh     ; bank 2
player_set_restart_after_death:      equ 882Ch     ; bank 2
rnd:                                 equ 987Fh     ; bank 2

; ---- 다른 뱅크의 데이터 (줄 끝이 뱅크 번호)
spritescript_b07_604C:               equ 604Ch     ; bank 7
tilescript_title_logo:               equ 6468h     ; bank 4
palette_b05_9E18:                    equ 9E18h     ; bank 5

        org  0A000h

; ---- 앞 뱅크에서 이어지는 부분   A000h-A02Ah  (파일 0C000h, 43바이트)
; 뱅크 5 9F9Bh에서 시작한 tiles_b05_9F9B의 나머지 43바이트.
; 3bpp 타일 6개(144바이트)가 뱅크 5 끝의 101바이트와 여기에 걸쳐 있다.
; 뱅크 4의 타일 스크립트가 원본 주소로 쓴다. 읽을 때는 뱅크 4·5·6이 함께 매핑되어 이어져 보인다.
        incbin "../data/bank06/b06_A000_tiles_3bpp.bin"     ; A000

; ---- tiles_b06_A02B   A02Bh-A0BAh  (파일 0C02Bh, 144바이트)
; 3bpp 타일 6개(144바이트, 타일당 24바이트). 뱅크 4의 타일 스크립트가 원본 주소로 쓴다.
; 읽는 루틴: 뱅크 0의 tile_script_run.
tiles_b06_A02B:
        incbin "../data/bank06/b06_A02B_tiles_3bpp.bin"     ; A02B

; ---- tbl_player_pattern_ptr   A0BBh-A10Ah  (파일 0C0BBh, 80바이트)
; 플레이어 그림 프레임마다 스프라이트 패턴 두 벌의 주소를 담은 표. 20프레임 x 4바이트.
; 항목: {F800h에 올릴 패턴 주소, F840h에 올릴 패턴 주소}. 패턴은 각각 64바이트.
; 읽는 루틴: 뱅크 2의 player_upload_sprite_patterns. g_player_anim_frame이 4의 배수라 그대로 바이트 색인이 된다.
; 프레임 5~8은 같은 그림을 가리키고, 프레임 17~19는 프레임 10~12와 같다.
tbl_player_pattern_ptr:
        dw player_b06_A10B              ; A0BB  프레임 0의 첫째 벌
        dw player_b06_A14B              ; A0BD  프레임 0의 둘째 벌
        dw player_b06_A18B              ; A0BF  프레임 1의 첫째 벌
        dw player_b06_A1CB              ; A0C1  프레임 1의 둘째 벌
        dw player_b06_A20B              ; A0C3  프레임 2의 첫째 벌
        dw player_b06_A24B              ; A0C5  프레임 2의 둘째 벌
        dw player_b06_A28B              ; A0C7  프레임 3의 첫째 벌
        dw player_b06_A2CB              ; A0C9  프레임 3의 둘째 벌
        dw player_b06_A30B              ; A0CB  [8]
        dw player_b06_A34B              ; A0CD  [9]
        dw player_b06_A50B              ; A0CF  [10]
        dw player_b06_A54B              ; A0D1  [11]
        dw player_b06_A50B              ; A0D3  [12]
        dw player_b06_A54B              ; A0D5  [13]
        dw player_b06_A50B              ; A0D7  [14]
        dw player_b06_A54B              ; A0D9  [15]
        dw player_b06_A50B              ; A0DB  [16]
        dw player_b06_A54B              ; A0DD  [17]
        dw player_b06_A54B              ; A0DF  [18]
        dw player_b06_A58B              ; A0E1  [19]
        dw player_b06_A64B              ; A0E3  [20]
        dw player_b06_A68B              ; A0E5  [21]
        dw player_b06_A6CB              ; A0E7  [22]
        dw player_b06_A70B              ; A0E9  [23]
        dw player_b06_A74B              ; A0EB  [24]
        dw player_b06_A78B              ; A0ED  [25]
        dw player_b06_A38B              ; A0EF  [26]
        dw player_b06_A3CB              ; A0F1  [27]
        dw player_b06_A48B              ; A0F3  [28]
        dw player_b06_A4CB              ; A0F5  [29]
        dw player_b06_A40B              ; A0F7  [30]
        dw player_b06_A44B              ; A0F9  [31]
        dw player_b06_A5CB              ; A0FB  [32]
        dw player_b06_A60B              ; A0FD  [33]
        dw player_b06_A64B              ; A0FF  [34]
        dw player_b06_A68B              ; A101  [35]
        dw player_b06_A6CB              ; A103  [36]
        dw player_b06_A70B              ; A105  [37]
        dw player_b06_A74B              ; A107  [38]
        dw player_b06_A78B              ; A109  [39]

; ---- player_b06_A10B   A10Bh-A14Ah  (파일 0C10Bh, 64바이트)
; 플레이어 스프라이트 패턴 64바이트(16x16 두 장).
; 쓰임: 프레임 0의 첫째 벌(VRAM F800h). player_upload_sprite_patterns가 복사한다.
player_b06_A10B:
        incbin "../data/bank06/b06_A10B_player_sprites.bin" ; A10B

; ---- player_b06_A14B   A14Bh-A18Ah  (파일 0C14Bh, 64바이트)
; 플레이어 스프라이트 패턴 64바이트(16x16 두 장).
; 쓰임: 프레임 0의 둘째 벌(VRAM F840h). player_upload_sprite_patterns가 복사한다.
player_b06_A14B:
        incbin "../data/bank06/b06_A14B_player_sprites.bin" ; A14B

; ---- player_b06_A18B   A18Bh-A1CAh  (파일 0C18Bh, 64바이트)
; 플레이어 스프라이트 패턴 64바이트(16x16 두 장).
; 쓰임: 프레임 1의 첫째 벌(VRAM F800h). player_upload_sprite_patterns가 복사한다.
player_b06_A18B:
        incbin "../data/bank06/b06_A18B_player_sprites.bin" ; A18B

; ---- player_b06_A1CB   A1CBh-A20Ah  (파일 0C1CBh, 64바이트)
; 플레이어 스프라이트 패턴 64바이트(16x16 두 장).
; 쓰임: 프레임 1의 둘째 벌(VRAM F840h). player_upload_sprite_patterns가 복사한다.
player_b06_A1CB:
        incbin "../data/bank06/b06_A1CB_player_sprites.bin" ; A1CB

; ---- player_b06_A20B   A20Bh-A24Ah  (파일 0C20Bh, 64바이트)
; 플레이어 스프라이트 패턴 64바이트(16x16 두 장).
; 쓰임: 프레임 2의 첫째 벌(VRAM F800h). player_upload_sprite_patterns가 복사한다.
player_b06_A20B:
        incbin "../data/bank06/b06_A20B_player_sprites.bin" ; A20B

; ---- player_b06_A24B   A24Bh-A28Ah  (파일 0C24Bh, 64바이트)
; 플레이어 스프라이트 패턴 64바이트(16x16 두 장).
; 쓰임: 프레임 2의 둘째 벌(VRAM F840h). player_upload_sprite_patterns가 복사한다.
player_b06_A24B:
        incbin "../data/bank06/b06_A24B_player_sprites.bin" ; A24B

; ---- player_b06_A28B   A28Bh-A2CAh  (파일 0C28Bh, 64바이트)
; 플레이어 스프라이트 패턴 64바이트(16x16 두 장).
; 쓰임: 프레임 3의 첫째 벌(VRAM F800h). player_upload_sprite_patterns가 복사한다.
player_b06_A28B:
        incbin "../data/bank06/b06_A28B_player_sprites.bin" ; A28B

; ---- player_b06_A2CB   A2CBh-A30Ah  (파일 0C2CBh, 64바이트)
; 플레이어 스프라이트 패턴 64바이트(16x16 두 장).
; 쓰임: 프레임 3의 둘째 벌(VRAM F840h). player_upload_sprite_patterns가 복사한다.
player_b06_A2CB:
        incbin "../data/bank06/b06_A2CB_player_sprites.bin" ; A2CB

; ---- player_b06_A30B   A30Bh-A34Ah  (파일 0C30Bh, 64바이트)
; 플레이어 스프라이트 패턴 64바이트(16x16 두 장).
; 쓰임: 프레임 4의 첫째 벌(VRAM F800h). player_upload_sprite_patterns가 복사한다.
player_b06_A30B:
        incbin "../data/bank06/b06_A30B_player_sprites.bin" ; A30B

; ---- player_b06_A34B   A34Bh-A38Ah  (파일 0C34Bh, 64바이트)
; 플레이어 스프라이트 패턴 64바이트(16x16 두 장).
; 쓰임: 프레임 4의 둘째 벌(VRAM F840h). player_upload_sprite_patterns가 복사한다.
player_b06_A34B:
        incbin "../data/bank06/b06_A34B_player_sprites.bin" ; A34B

; ---- player_b06_A38B   A38Bh-A3CAh  (파일 0C38Bh, 64바이트)
; 플레이어 스프라이트 패턴 64바이트(16x16 두 장).
; 쓰임: 프레임 13의 첫째 벌(VRAM F800h). player_upload_sprite_patterns가 복사한다.
player_b06_A38B:
        incbin "../data/bank06/b06_A38B_player_sprites.bin" ; A38B

; ---- player_b06_A3CB   A3CBh-A40Ah  (파일 0C3CBh, 64바이트)
; 플레이어 스프라이트 패턴 64바이트(16x16 두 장).
; 쓰임: 프레임 13의 둘째 벌(VRAM F840h). player_upload_sprite_patterns가 복사한다.
player_b06_A3CB:
        incbin "../data/bank06/b06_A3CB_player_sprites.bin" ; A3CB

; ---- player_b06_A40B   A40Bh-A44Ah  (파일 0C40Bh, 64바이트)
; 플레이어 스프라이트 패턴 64바이트(16x16 두 장).
; 쓰임: 프레임 15의 첫째 벌(VRAM F800h). player_upload_sprite_patterns가 복사한다.
player_b06_A40B:
        incbin "../data/bank06/b06_A40B_player_sprites.bin" ; A40B

; ---- player_b06_A44B   A44Bh-A48Ah  (파일 0C44Bh, 64바이트)
; 플레이어 스프라이트 패턴 64바이트(16x16 두 장).
; 쓰임: 프레임 15의 둘째 벌(VRAM F840h). player_upload_sprite_patterns가 복사한다.
player_b06_A44B:
        incbin "../data/bank06/b06_A44B_player_sprites.bin" ; A44B

; ---- player_b06_A48B   A48Bh-A4CAh  (파일 0C48Bh, 64바이트)
; 플레이어 스프라이트 패턴 64바이트(16x16 두 장).
; 쓰임: 프레임 14의 첫째 벌(VRAM F800h). player_upload_sprite_patterns가 복사한다.
player_b06_A48B:
        incbin "../data/bank06/b06_A48B_player_sprites.bin" ; A48B

; ---- player_b06_A4CB   A4CBh-A50Ah  (파일 0C4CBh, 64바이트)
; 플레이어 스프라이트 패턴 64바이트(16x16 두 장).
; 쓰임: 프레임 14의 둘째 벌(VRAM F840h). player_upload_sprite_patterns가 복사한다.
player_b06_A4CB:
        incbin "../data/bank06/b06_A4CB_player_sprites.bin" ; A4CB

; ---- player_b06_A50B   A50Bh-A54Ah  (파일 0C50Bh, 64바이트)
; 플레이어 스프라이트 패턴 64바이트(16x16 두 장).
; 쓰임: 프레임 5·6·7·8의 첫째 벌(VRAM F800h). player_upload_sprite_patterns가 복사한다.
player_b06_A50B:
        incbin "../data/bank06/b06_A50B_player_sprites.bin" ; A50B

; ---- player_b06_A54B   A54Bh-A58Ah  (파일 0C54Bh, 64바이트)
; 플레이어 스프라이트 패턴 64바이트(16x16 두 장).
; 쓰임: 프레임 9의 첫째 벌(VRAM F800h), 프레임 5·6·7·8의 둘째 벌(VRAM F840h). player_upload_sprite_patterns가 복사한다.
player_b06_A54B:
        incbin "../data/bank06/b06_A54B_player_sprites.bin" ; A54B

; ---- player_b06_A58B   A58Bh-A5CAh  (파일 0C58Bh, 64바이트)
; 플레이어 스프라이트 패턴 64바이트(16x16 두 장).
; 쓰임: 프레임 9의 둘째 벌(VRAM F840h). player_upload_sprite_patterns가 복사한다.
player_b06_A58B:
        incbin "../data/bank06/b06_A58B_player_sprites.bin" ; A58B

; ---- player_b06_A5CB   A5CBh-A60Ah  (파일 0C5CBh, 64바이트)
; 플레이어 스프라이트 패턴 64바이트(16x16 두 장).
; 쓰임: 프레임 16의 첫째 벌(VRAM F800h). player_upload_sprite_patterns가 복사한다.
player_b06_A5CB:
        incbin "../data/bank06/b06_A5CB_player_sprites.bin" ; A5CB

; ---- player_b06_A60B   A60Bh-A64Ah  (파일 0C60Bh, 64바이트)
; 플레이어 스프라이트 패턴 64바이트(16x16 두 장).
; 쓰임: 프레임 16의 둘째 벌(VRAM F840h). player_upload_sprite_patterns가 복사한다.
player_b06_A60B:
        incbin "../data/bank06/b06_A60B_player_sprites.bin" ; A60B

; ---- player_b06_A64B   A64Bh-A68Ah  (파일 0C64Bh, 64바이트)
; 플레이어 스프라이트 패턴 64바이트(16x16 두 장).
; 쓰임: 프레임 10·17의 첫째 벌(VRAM F800h). player_upload_sprite_patterns가 복사한다.
player_b06_A64B:
        incbin "../data/bank06/b06_A64B_player_sprites.bin" ; A64B

; ---- player_b06_A68B   A68Bh-A6CAh  (파일 0C68Bh, 64바이트)
; 플레이어 스프라이트 패턴 64바이트(16x16 두 장).
; 쓰임: 프레임 10·17의 둘째 벌(VRAM F840h). player_upload_sprite_patterns가 복사한다.
player_b06_A68B:
        incbin "../data/bank06/b06_A68B_player_sprites.bin" ; A68B

; ---- player_b06_A6CB   A6CBh-A70Ah  (파일 0C6CBh, 64바이트)
; 플레이어 스프라이트 패턴 64바이트(16x16 두 장).
; 쓰임: 프레임 11·18의 첫째 벌(VRAM F800h). player_upload_sprite_patterns가 복사한다.
player_b06_A6CB:
        incbin "../data/bank06/b06_A6CB_player_sprites.bin" ; A6CB

; ---- player_b06_A70B   A70Bh-A74Ah  (파일 0C70Bh, 64바이트)
; 플레이어 스프라이트 패턴 64바이트(16x16 두 장).
; 쓰임: 프레임 11·18의 둘째 벌(VRAM F840h). player_upload_sprite_patterns가 복사한다.
player_b06_A70B:
        incbin "../data/bank06/b06_A70B_player_sprites.bin" ; A70B

; ---- player_b06_A74B   A74Bh-A78Ah  (파일 0C74Bh, 64바이트)
; 플레이어 스프라이트 패턴 64바이트(16x16 두 장).
; 쓰임: 프레임 12·19의 첫째 벌(VRAM F800h). player_upload_sprite_patterns가 복사한다.
player_b06_A74B:
        incbin "../data/bank06/b06_A74B_player_sprites.bin" ; A74B

; ---- player_b06_A78B   A78Bh-A7CAh  (파일 0C78Bh, 64바이트)
; 플레이어 스프라이트 패턴 64바이트(16x16 두 장).
; 쓰임: 프레임 12·19의 둘째 벌(VRAM F840h). player_upload_sprite_patterns가 복사한다.
player_b06_A78B:
        incbin "../data/bank06/b06_A78B_player_sprites.bin" ; A78B

; ---- tilemap_ending_phoenix   A7CBh-A88Ah  (파일 0C7CBh, 192바이트)
; 엔딩 비행 장면의 불사조 그림. 타일 번호 24열 x 8행이며, 64x64 그림 3장이 가로로 붙어 있다.
; ending_st0_setup_scene1이 VRAM 페이지 1의 (0, 90h)에 조립해 두고, 객체 B 종류 9가 64픽셀씩 잘라 쓴다.
; 0은 타일 0번이다. 타일은 load_ending_tiles_picture1이 올린다.
tilemap_ending_phoenix:
        db 54h,55h,3Ah,5Ah,5Bh,39h,5Fh,60h,00h,00h,00h,68h,69h,00h,00h,00h,00h,00h,00h,7Ch,7Dh,00h,00h,00h; A7CB  1번째 줄
        db 17h,56h,58h,5Ch,5Dh,5Eh,61h,1Eh,00h,00h,00h,6Ah,6Bh,00h,00h,00h,00h,00h,00h,7Eh,4Fh,00h,00h,00h; A7E3  2번째 줄
        db 18h,46h,57h,59h,62h,63h,21h,1Dh,35h,42h,6Ch,6Dh,6Eh,6Fh,43h,36h,00h,00h,3Ch,7Fh,80h,38h,00h,00h; A7FB  3번째 줄
        db 00h,19h,1Ah,64h,65h,20h,1Ch,00h,70h,71h,72h,73h,74h,75h,76h,77h,00h,00h,81h,82h,83h,84h,00h,00h; A813  4번째 줄
        db 00h,00h,1Fh,66h,47h,1Bh,00h,00h,2Dh,78h,48h,49h,4Ah,4Bh,2Eh,2Fh,00h,00h,85h,86h,87h,88h,00h,00h; A82B  5번째 줄
        db 00h,00h,3Eh,67h,40h,34h,00h,00h,00h,33h,4Ch,79h,29h,2Bh,00h,00h,00h,3Dh,89h,50h,52h,8Ah,37h,00h; A843  6번째 줄
        db 00h,00h,8Dh,27h,26h,25h,3Fh,00h,00h,00h,7Ah,4Dh,2Ah,00h,00h,00h,00h,44h,30h,53h,8Bh,8Ch,3Bh,00h; A85B  7번째 줄
        db 00h,00h,00h,28h,24h,23h,22h,00h,00h,00h,7Bh,45h,2Ch,00h,00h,00h,00h,00h,32h,31h,51h,00h,00h,00h; A873  8번째 줄

; ---- tilemap_ending_A88B   A88Bh-A96Ah  (파일 0C88Bh, 224바이트)
; 둘째 엔딩 장면의 그림. 타일 번호 16열 x 14행. 타일은 load_ending_tiles_picture2가 올린다.
; ending_put_tile_block_16x14가 화면 (40h, 10h) 자리의 링 버퍼에 놓는다.
tilemap_ending_A88B:
        db 00h,40h,41h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,66h,6Ah,6Bh          ; A88B  1번째 줄
        db 42h,43h,44h,45h,00h,00h,00h,00h,00h,00h,00h,66h,67h,68h,6Ch,6Dh          ; A89B  2번째 줄
        db 47h,22h,20h,46h,00h,00h,00h,60h,61h,62h,64h,65h,1Fh,25h,28h,6Eh          ; A8AB  3번째 줄
        db 48h,23h,21h,0Fh,4Ch,4Dh,0Eh,29h,07h,63h,18h,1Ah,1Bh,26h,6Fh,50h          ; A8BB  4번째 줄
        db 49h,4Ah,24h,4Bh,4Eh,0Dh,09h,08h,06h,15h,16h,19h,1Ch,27h,51h,00h          ; A8CB  5번째 줄
        db 00h,30h,31h,4Fh,32h,0Ch,0Ah,05h,11h,13h,17h,1Dh,1Eh,52h,00h,00h          ; A8DB  6번째 줄
        db 00h,00h,80h,8Fh,33h,34h,01h,01h,12h,14h,53h,54h,55h,56h,00h,57h          ; A8EB  7번째 줄
        db 00h,00h,81h,35h,36h,37h,0Bh,2Ah,10h,04h,90h,91h,5Bh,5Ah,59h,58h          ; A8FB  8번째 줄
        db 00h,00h,9Bh,0A1h,0A3h,0A2h,38h,02h,03h,3Bh,3Ch,92h,7Ah,00h,00h,00h       ; A90B  9번째 줄
        db 70h,71h,72h,9Ch,8Eh,82h,98h,39h,3Ah,3Dh,3Eh,94h,00h,79h,00h,00h          ; A91B  10번째 줄
        db 00h,00h,00h,77h,2Bh,9Dh,9Eh,9Ah,5Ch,3Fh,95h,93h,00h,7Eh,00h,00h          ; A92B  11번째 줄
        db 73h,74h,75h,76h,85h,86h,7Bh,9Fh,5Dh,96h,0A0h,0A5h,69h,7Dh,00h,00h        ; A93B  12번째 줄
        db 00h,00h,83h,84h,87h,00h,89h,8Ah,8Bh,8Ch,97h,7Ch,7Fh,99h,5Eh,5Fh          ; A94B  13번째 줄
        db 00h,00h,88h,00h,00h,00h,00h,00h,00h,8Dh,78h,0A4h,2Ch,2Dh,2Eh,2Fh         ; A95B  14번째 줄

; ---- tilemap_ending_A96B   A96Bh-A9CAh  (파일 0C96Bh, 96바이트)
; 비행 장면 아래쪽에 깔리는 띠 그림. 타일 번호 32열 x 3행(화면 전체 폭).
; ending_put_tile_strip_32x3이 화면 y=BCh 자리의 링 버퍼에 놓는다.
tilemap_ending_A96B:
        db 07h,05h,10h,06h,0Dh,04h,0Eh,0Fh,0Dh,04h,0Eh,0Fh,07h,05h,10h,06h,07h,05h,10h,06h,0Dh,04h,0Eh,0Fh,0Dh,04h,0Eh,0Fh,07h,05h,10h,06h; A96B  1번째 줄
        db 13h,14h,15h,16h,11h,12h,08h,0Bh,11h,12h,08h,09h,13h,14h,15h,16h,11h,12h,15h,16h,11h,12h,08h,0Bh,11h,12h,08h,09h,13h,14h,15h,16h; A98B  2번째 줄
        db 00h,00h,00h,02h,0Ch,0Ah,03h,01h,02h,0Ah,03h,01h,01h,00h,01h,02h,03h,01h,03h,02h,0Ch,0Ah,03h,01h,02h,0Ah,03h,01h,01h,00h,00h,00h; A9AB  3번째 줄

; ---- tbl_text_ptr_b06_A9CB   A9CBh-A9D0h  (파일 0C9CBh, 6바이트)
; 엔딩 글 3쪽의 주소 표. 색인은 g_ending_page(0~2).
; ending_st7_page_text가 1쪽과 2쪽을 읽는다. 첫 항목(0쪽)은 ending_st6_fade_in_text1이 직접 그린다.
tbl_text_ptr_b06_A9CB:
        dw text_b06_A9D1                ; A9CB  [0] 단계 6이 표를 거치지 않고 그린다
        dw text_b06_AA26                ; A9CD  [1]
        dw text_b06_AA7A                ; A9CF  [2]

; ---- text_b06_A9D1   A9D1h-AA25h  (파일 0C9D1h, 85바이트)
; 엔딩 글 1쪽. 형식: x, y, 글자들. FEh x y = 새 위치, FDh dx dy = 상대 이동, FFh = 끝.
; 글자 코드: 60h부터 가나, 30h~5Ah는 숫자와 영문, A9h는 빈칸. 탁점은 따로 한 칸을 쓴다.
; 원문: がおうよ、ついにあなたは/ただしいこころをもった にんげんに/うまれかわることが できました。
;   /あなたじしんとの たたかいに かったのです。
; 뜻: 가오우여, 마침내 당신은 올바른 마음을 지닌 인간으로 다시 태어날 수 있었습니다.
;   당신 자신과의 싸움에 이긴 것입니다.
text_b06_A9D1:
        db 48h,90h                      ; A9D1  x=48h, y=90h
        db 65h,92h,64h,62h,85h,94h,71h,61h,75h,60h,74h,6Fh,79h          ; A9D3  「がおうよ、ついにあなたは」
        db 0FEh,30h,0A0h                ; A9E0  새 위치 (30h, A0h)
        db 6Fh,6Fh,92h,6Bh,61h,69h,69h,8Ah,8Ch,82h,91h,6Fh,0A9h,75h,8Dh,68h         ; A9E3  「ただしいこころをもった にんげんに」
        db 92h,8Dh,75h                  ; A9F3
        db 0FEh,38h,0B0h                ; A9F6  새 위치 (38h, B0h)
        db 62h,7Eh,89h,65h,8Bh,88h,69h,73h,65h,92h,72h,92h,66h,7Eh,6Bh,6Fh          ; A9F9  「うまれかわることが できました。」
        db 95h                          ; AA09
        db 0FEh,20h,0C0h                ; AA0A
        db 60h,74h,6Fh,6Bh,92h,6Bh,8Dh,73h,78h,0A9h,6Fh,6Fh,65h,61h,75h,0A9h        ; AA0D
        db 65h,91h,6Fh,78h,72h,92h,6Ch,95h      ; AA1D
        db 0FFh                         ; AA25

; ---- text_b06_AA26   AA26h-AA79h  (파일 0CA26h, 84바이트)
; 엔딩 글 2쪽. 형식은 1쪽과 같다.
; 원문: しかし、これで あんしんしては いけません。/あくりょうたちは いつも
;   /にんげんのこころのなかに はいりこもうと/すきを うかがっているのです。
; 뜻: 그러나 이것으로 안심해서는 안 됩니다. 악령들은 언제나 인간의 마음속에 파고들려고
;   틈을 엿보고 있는 것입니다.
text_b06_AA26:
        db 28h,90h                      ; AA26  x=28h, y=90h
        db 6Bh,65h,6Bh,94h,69h,89h,72h,92h,60h,8Dh,6Bh,8Dh,6Bh,72h,79h,0A9h         ; AA28  「しかし、これで あんしんしては いけません。」
        db 61h,68h,7Eh,6Dh,8Dh,95h      ; AA38
        db 0FEh,50h,0A0h                ; AA3E  새 위치 (50h, A0h)
        db 60h,67h,87h,90h,62h,6Fh,70h,79h,0A9h,61h,71h,82h ; AA41  「あくりょうたちは いつも」
        db 0FEh,30h,0B0h                ; AA4D  새 위치 (30h, B0h)
        db 75h,8Dh,68h,92h,8Dh,78h,69h,69h,8Ah,78h,74h,65h,75h,0A9h,79h,61h         ; AA50  「にんげんのこころのなかに はいりこもうと」
        db 87h,69h,82h,62h,73h          ; AA60
        db 0FEh,40h,0C0h                ; AA65
        db 6Ch,66h,8Ch,0A9h,62h,65h,65h,92h,91h,72h,61h,88h,78h,72h,92h,6Ch         ; AA68
        db 95h                          ; AA78
        db 0FFh                         ; AA79

; ---- text_b06_AA7A   AA7Ah-AAB0h  (파일 0CA7Ah, 55바이트)
; 엔딩 글 3쪽(마지막). 형식은 1쪽과 같다.
; 원문: がおうよ、さあ おゆきなさい。/あたらしい あなたのみちを、/このよに あいの あるかぎり。
; 뜻: 가오우여, 자, 가십시오. 새로운 당신의 길을, 이 세상에 사랑이 있는 한.
text_b06_AA7A:
        db 40h,90h                      ; AA7A  x=40h, y=90h
        db 65h,92h,64h,62h,85h,94h,6Ah,60h,0A9h,64h,84h,66h,74h,6Ah,61h,95h         ; AA7C  「がおうよ、さあ おゆきなさい。」
        db 0FEh,48h,0A0h                ; AA8C  새 위치 (48h, A0h)
        db 60h,6Fh,86h,6Bh,61h,0A9h,60h,74h,6Fh,78h,7Fh,70h,8Ch,94h     ; AA8F  「あたらしい あなたのみちを、」
        db 0FEh,40h,0B0h                ; AA9D  새 위치 (40h, B0h)
        db 69h,78h,85h,75h,0A9h,60h,61h,78h,0A9h,60h,88h,65h,66h,92h,87h,95h        ; AAA0  「このよに あいの あるかぎり。」
        db 0FFh                         ; AAB0  끝

; ---- text_b06_AAB1   AAB1h-AAF0h  (파일 0CAB1h, 64바이트)
; 숨은 메시지. 엔딩 단계 8에서 HOME 키를 누르면 나온다(ending_hidden_message). 형식은 엔딩 글과 같다.
; 원문: おめでとう。/おつかれさまでした。/あけみからの あいの ことばは、/FULLITEMDAYOON よ。
; 뜻: 축하합니다. 수고하셨습니다. 아케미가 전하는 사랑의 말은 FULLITEMDAYOON이에요.
; FULLITEMDAYOON은 암호 화면에서 쓰는 키워드 가운데 하나(keyword_06)와 같은 문자열이다.
text_b06_AAB1:
        db 68h,90h                      ; AAB1  x=68h, y=90h
        db 64h,81h,72h,92h,73h,62h,95h          ; AAB3  「おめでとう。」
        db 0FEh,58h,0A0h                ; AABA  새 위치 (58h, A0h)
        db 64h,71h,65h,89h,6Ah,7Eh,72h,92h,6Bh,6Fh,95h      ; AABD  「おつかれさまでした。」
        db 0FEh,48h,0B0h                ; AAC8  새 위치 (48h, B0h)
        db 60h,68h,7Fh,65h,86h,78h,0A9h,60h,61h,78h,0A9h,69h,73h,79h,92h,79h        ; AACB  「あけみからの あいの ことばは、」
        db 94h                          ; AADB
        db 0FEh,48h,0C0h                ; AADC  새 위치 (48h, C0h)
        db 46h,55h,4Ch,4Ch,49h,54h,45h,4Dh,44h,41h,59h,4Fh,4Fh,4Eh,0A9h,85h         ; AADF
tbl_credit_list1_base:
        db 95h                          ; AAEF
        db 0FFh                         ; AAF0

; ---- tbl_credit_line_ptr   AAF1h-AB30h  (파일 0CAF1h, 64바이트)
; 제작진 자막의 줄 순서표. 워드 32개이며 두 묶음으로 나뉜다. 읽는 루틴: ending_print_next_credit_line.
; 첫 묶음: tbl_credit_list1_base(AAEFh) + 2n, n = 1~25. AB23h의 FFFFh에서 끝난다.
; 둘째 묶음: tbl_credit_list2_ptr(AB23h) + 2n, n = 1~5. AB2Fh의 FFFFh에서 끝난다.
; 번호가 1부터라 두 기준 주소의 워드 자체는 읽지 않는다. AB23h는 첫 묶음의 끝표이자 둘째 묶음의 기준이다.
tbl_credit_line_ptr:
        dw text_b06_AB33                ; AAF1  [1] STAFF
        dw text_b06_AB31                ; AAF3  [2] 빈 줄
        dw text_b06_AB3A                ; AAF5  [3] PROGRAMMER
        dw text_b06_AB57                ; AAF7  [4]
        dw text_b06_AB61                ; AAF9  [5]
        dw text_b06_AB71                ; AAFB  [6]
        dw text_b06_AB31                ; AAFD  [7] 빈 줄
        dw text_b06_AB83                ; AAFF  [8]
        dw text_b06_AB31                ; AB01  [9]
        dw text_b06_AB91                ; AB03  [10]
        dw text_b06_ABAA                ; AB05  [11]
        dw text_b06_ABB7                ; AB07  [12]
        dw text_b06_AB31                ; AB09  [13]
        dw text_b06_ABC7                ; AB0B  [14]
        dw text_b06_AB31                ; AB0D  [15]
        dw text_b06_ABD9                ; AB0F  [16]
        dw text_b06_ABF2                ; AB11  [17]
        dw text_b06_AB31                ; AB13  [18]
        dw text_b06_AB31                ; AB15  [19]
        dw text_b06_ABFF                ; AB17  [20]
        dw text_b06_AB31                ; AB19  [21]
        dw text_b06_AC12                ; AB1B  [22]
        dw text_b06_AC1F                ; AB1D  [23]
        dw text_b06_AB31                ; AB1F  [24]
        dw text_b06_AC2A                ; AB21  [25]
tbl_credit_list2_ptr:
        dw 0FFFFh                       ; AB23  [26]
        dw text_b06_AC33                ; AB25  [27]
        dw text_b06_AC3E                ; AB27  [28]
        dw text_b06_AC42                ; AB29  [29]
        dw text_b06_AB31                ; AB2B  [30]
        dw text_b06_AC4A                ; AB2D  [31]
        dw 0FFFFh                       ; AB2F  [32]

; ---- text_b06_AB31   AB31h-AB32h  (파일 0CB31h, 2바이트)
; 제작진 자막의 빈 줄. 글자 없이 바로 끝난다.
; 자막 문자열의 형식: x 1바이트, 글자들, FFh. y는 코드가 D8h로 준다. A9h는 빈칸.
text_b06_AB31:
        db 00h                          ; AB31  x=0
        db 0FFh                         ; AB32  끝

; ---- text_b06_AB33   AB33h-AB39h  (파일 0CB33h, 7바이트)
; 제작진 자막 「STAFF」. 형식: x, 글자들, FFh.
text_b06_AB33:
        db 68h                          ; AB33  x=68h
        db 53h,54h,41h,46h,46h          ; AB34
        db 0FFh                         ; AB39  끝

; ---- text_b06_AB3A   AB3Ah-AB56h  (파일 0CB3Ah, 29바이트)
; 제작진 자막 「PROGRAMMER  ULTRAMAN ADACHI」. 형식: x, 글자들, FFh.
text_b06_AB3A:
        db 10h                          ; AB3A  x=10h
        db 50h,52h,4Fh,47h,52h,41h,4Dh,4Dh,45h,52h,0A9h,0A9h,55h,4Ch,54h,52h        ; AB3B
        db 41h,4Dh,41h,4Eh,0A9h,41h,44h,41h,43h,48h,49h     ; AB4B
        db 0FFh                         ; AB56  끝

; ---- text_b06_AB57   AB57h-AB60h  (파일 0CB57h, 10바이트)
; 제작진 자막 「ADDE EDA」. 형식: x, 글자들, FFh.
text_b06_AB57:
        db 70h                          ; AB57  x=70h
        db 41h,44h,44h,45h,0A9h,45h,44h,41h     ; AB58
        db 0FFh                         ; AB60  끝

; ---- text_b06_AB61   AB61h-AB70h  (파일 0CB61h, 16바이트)
; 제작진 자막 「YOSHIMOTO OHTA」. 형식: x, 글자들, FFh.
text_b06_AB61:
        db 70h                          ; AB61  x=70h
        db 59h,4Fh,53h,48h,49h,4Dh,4Fh,54h,4Fh,0A9h,4Fh,48h,54h,41h     ; AB62
        db 0FFh                         ; AB70  끝

; ---- text_b06_AB71   AB71h-AB82h  (파일 0CB71h, 18바이트)
; 제작진 자막 「DARENANDA SUZUKI」. 형식: x, 글자들, FFh.
text_b06_AB71:
        db 70h                          ; AB71  x=70h
        db 44h,41h,52h,45h,4Eh,41h,4Eh,44h,41h,0A9h,53h,55h,5Ah,55h,4Bh,49h         ; AB72
        db 0FFh                         ; AB82  끝

; ---- text_b06_AB83   AB83h-AB90h  (파일 0CB83h, 14바이트)
; 제작진 자막 「27INCH NAGAE」. 형식: x, 글자들, FFh.
text_b06_AB83:
        db 70h                          ; AB83  x=70h
        db 32h,37h,49h,4Eh,43h,48h,0A9h,4Eh,41h,47h,41h,45h ; AB84
        db 0FFh                         ; AB90  끝

; ---- text_b06_AB91   AB91h-ABA9h  (파일 0CB91h, 25바이트)
; 제작진 자막 「DESIGNER    SHU IWAMOTO」. 형식: x, 글자들, FFh.
text_b06_AB91:
        db 10h                          ; AB91  x=10h
        db 44h,45h,53h,49h,47h,4Eh,45h,52h,0A9h,0A9h,0A9h,0A9h,53h,48h,55h,0A9h     ; AB92
        db 49h,57h,41h,4Dh,4Fh,54h,4Fh          ; ABA2
        db 0FFh                         ; ABA9  끝

; ---- text_b06_ABAA   ABAAh-ABB6h  (파일 0CBAAh, 13바이트)
; 제작진 자막 「KI MIZUTANI」. 형식: x, 글자들, FFh.
text_b06_ABAA:
        db 70h                          ; ABAA  x=70h
        db 4Bh,49h,0A9h,4Dh,49h,5Ah,55h,54h,41h,4Eh,49h     ; ABAB
        db 0FFh                         ; ABB6  끝

; ---- text_b06_ABB7   ABB7h-ABC6h  (파일 0CBB7h, 16바이트)
; 제작진 자막 「HAAAA MAKITANI」. 형식: x, 글자들, FFh.
text_b06_ABB7:
        db 70h                          ; ABB7  x=70h
        db 48h,41h,41h,41h,41h,0A9h,4Dh,41h,4Bh,49h,54h,41h,4Eh,49h     ; ABB8
        db 0FFh                         ; ABC6  끝

; ---- text_b06_ABC7   ABC7h-ABD8h  (파일 0CBC7h, 18바이트)
; 제작진 자막 「METALSLAVE NAOKI」. 형식: x, 글자들, FFh.
text_b06_ABC7:
        db 70h                          ; ABC7  x=70h
        db 4Dh,45h,54h,41h,4Ch,53h,4Ch,41h,56h,45h,0A9h,4Eh,41h,4Fh,4Bh,49h         ; ABC8
        db 0FFh                         ; ABD8  끝

; ---- text_b06_ABD9   ABD9h-ABF1h  (파일 0CBD9h, 25바이트)
; 제작진 자막 「SOUND       MOAI SASAKI」. 형식: x, 글자들, FFh.
text_b06_ABD9:
        db 10h                          ; ABD9  x=10h
        db 53h,4Fh,55h,4Eh,44h,0A9h,0A9h,0A9h,0A9h,0A9h,0A9h,0A9h,4Dh,4Fh,41h,49h   ; ABDA
        db 0A9h,53h,41h,53h,41h,4Bh,49h         ; ABEA
        db 0FFh                         ; ABF1  끝

; ---- text_b06_ABF2   ABF2h-ABFEh  (파일 0CBF2h, 13바이트)
; 제작진 자막 「SG FURUKAWA」. 형식: x, 글자들, FFh.
text_b06_ABF2:
        db 70h                          ; ABF2  x=70h
        db 53h,47h,0A9h,46h,55h,52h,55h,4Bh,41h,57h,41h     ; ABF3
        db 0FFh                         ; ABFE  끝

; ---- text_b06_ABFF   ABFFh-AC11h  (파일 0CBFFh, 19바이트)
; 제작진 자막 「SPECIAL THANKS TO」. 형식: x, 글자들, FFh.
text_b06_ABFF:
        db 38h                          ; ABFF  x=38h
        db 53h,50h,45h,43h,49h,41h,4Ch,0A9h,54h,48h,41h,4Eh,4Bh,53h,0A9h,54h        ; AC00
        db 4Fh                          ; AC10
        db 0FFh                         ; AC11  끝

; ---- text_b06_AC12   AC12h-AC1Eh  (파일 0CC12h, 13바이트)
; 제작진 자막 「AKEMI KAMIO」. 형식: x, 글자들, FFh.
text_b06_AC12:
        db 50h                          ; AC12  x=50h
        db 41h,4Bh,45h,4Dh,49h,0A9h,4Bh,41h,4Dh,49h,4Fh     ; AC13
        db 0FFh                         ; AC1E  끝

; ---- text_b06_AC1F   AC1Fh-AC29h  (파일 0CC1Fh, 11바이트)
; 제작진 자막 「ROOM 1013」. 형식: x, 글자들, FFh.
text_b06_AC1F:
        db 58h                          ; AC1F  x=58h
        db 52h,4Fh,4Fh,4Dh,0A9h,31h,30h,31h,33h ; AC20
        db 0FFh                         ; AC29  끝

; ---- text_b06_AC2A   AC2Ah-AC32h  (파일 0CC2Ah, 9바이트)
; 제작진 자막 「AND YOU」. 형식: x, 글자들, FFh.
text_b06_AC2A:
        db 60h                          ; AC2A  x=60h
        db 41h,4Eh,44h,0A9h,59h,4Fh,55h         ; AC2B
        db 0FFh                         ; AC32  끝

; ---- text_b06_AC33   AC33h-AC3Dh  (파일 0CC33h, 11바이트)
; 제작진 자막 「PRESENTED」. 형식: x, 글자들, FFh.
text_b06_AC33:
        db 58h                          ; AC33  x=58h
        db 50h,52h,45h,53h,45h,4Eh,54h,45h,44h  ; AC34
        db 0FFh                         ; AC3D  끝

; ---- text_b06_AC3E   AC3Eh-AC41h  (파일 0CC3Eh, 4바이트)
; 제작진 자막 「BY」. 형식: x, 글자들, FFh.
text_b06_AC3E:
        db 78h                          ; AC3E  x=78h
        db 42h,59h                      ; AC3F
        db 0FFh                         ; AC41  끝

; ---- text_b06_AC42   AC42h-AC49h  (파일 0CC42h, 8바이트)
; 제작진 자막 「KONAMI」. 형식: x, 글자들, FFh.
text_b06_AC42:
        db 68h                          ; AC42  x=68h
        db 4Bh,4Fh,4Eh,41h,4Dh,49h      ; AC43
        db 0FFh                         ; AC49  끝

; ---- text_b06_AC4A   AC4Ah-AC57h  (파일 0CC4Ah, 14바이트)
; 제작진 자막 「©KONAMI 1987」. 형식: x, 글자들, FFh.
text_b06_AC4A:
        db 50h                          ; AC4A  x=50h
        db 3Ah,4Bh,4Fh,4Eh,41h,4Dh,49h,0A9h,31h,39h,38h,37h ; AC4B
        db 0FFh                         ; AC57  끝

; ---- 자료   AC58h-ACFFh  (파일 0CC58h, 168바이트)
; 쓰지 않는 자리. FFh로 채운 168바이트이며 읽는 코드를 찾지 못했다.
        ds 168,0FFh                     ; AC58  채움 값 FFh

; ---- ending_update   AD00h  (파일 0CD00h)
; 엔딩의 한 틱을 처리한다. 프레임 카운터를 올리고 g_ending_step에 맞는 단계로 간다.
; 호출: 뱅크 0의 state12_ending. 뱅크 6이 A000h 창에 매핑된 상태다.
; 단계 처리기의 ret은 state12_ending로 돌아간다. 파괴: AF, DE, HL과 각 단계가 쓰는 레지스터.
ending_update:
        ld   hl,g_play_frame_counter    ; AD00  점멸·색 변화·자막 간격의 기준 카운터
        inc  (hl)                       ; AD03
        ld   a,(g_ending_step)          ; AD04  엔딩 단계 0~17
        call jump_inline_table          ; AD07  바로 뒤 표의 A번째 주소로 점프

; ---- tbl_ending_steps   AD0Ah-AD2Dh  (파일 0CD0Ah, 36바이트)
; 엔딩 단계 0~17의 분기표. jump_inline_table이 A를 색인으로 읽는다.
; 0~3 비행 장면, 4~8 글 장면, 9~12 제목 그림과 「完」, 13~16 제작진 자막, 17 부팅 순서로 복귀.
; 단계 5·10·16은 같은 대기 루틴(ending_st_wait_countdown), 17은 뱅크 0의 return_to_boot_seq이다.
tbl_ending_steps:
        dw ending_st0_setup_scene1      ; AD0A  [0] 비행 장면 화면 만들기
        dw ending_st1_init_flight_objects       ; AD0C  [1] 30틱 대기 뒤 객체 생성
        dw ending_st2_fade_in           ; AD0E  [2] 화면이 밝아짐
        dw ending_st3_flight            ; AD10  [3] 비행
        dw ending_st4_setup_scene2      ; AD12  [4] 어두워진 뒤 둘째 화면 만들기
        dw ending_st_wait_countdown     ; AD14  [5] 15틱 대기
        dw ending_st6_fade_in_text1     ; AD16  [6] 밝아진 뒤 글 1쪽
        dw ending_st7_page_text         ; AD18  [7] 글 2쪽과 3쪽으로 넘기기
        dw ending_st8_wait_hidden_key           ; AD1A  [8]
        dw ending_st9_setup_scene3      ; AD1C  [9]
        dw ending_st_wait_countdown     ; AD1E  [10]
        dw ending_st11_fade_in_draw_block       ; AD20  [11]
        dw ending_st12_wait_queue_song67        ; AD22  [12]
        dw ending_st13_scroll_credits           ; AD24  [13]
        dw ending_st14_wait_after_credits       ; AD26  [14]
        dw ending_st15_queue_song74     ; AD28  [15]
        dw ending_st_wait_countdown     ; AD2A  [16]
        dw return_to_boot_seq           ; AD2C  [17]

; ---- ending_st0_setup_scene1   AD2Eh  (파일 0CD2Eh)
; 엔딩 단계 0: 화면을 어둡게 한 뒤 비행 장면의 타일과 배경을 만든다.
; 페이드가 끝날 때까지 매 틱 다시 들어온다. 끝나면 대기 30을 넣고 다음 단계로 간다.
ending_st0_setup_scene1:
        call ending_transition          ; AD2E  g_ending_fade_in = 0이므로 어두워지는 쪽
        ld   a,(g_ending_fade_done)     ; AD31  페이드가 끝났는지
        or   a                          ; AD34
        ret  z                          ; AD35  아직 어두워지는 중
        call map_setup                  ; AD36  스크롤 변수 초기화
        call screen_clear_and_enable    ; AD39  화면을 지우고 표시를 켠다
        ld   bc,00f07h                  ; AD3C  R#7 = 0Fh: 화면 바깥 색을 15번으로
        call WRTVDP                     ; AD3F
        call load_ending_tiles_picture1 ; AD42  비행 장면의 타일을 페이지 1에 올린다
        ld   a,005h                     ; AD45  복사 원본과 대상 모두 페이지 1
        ld   (g_vdp_copy_page),a        ; AD47
        ld   hl,tilemap_ending_phoenix  ; AD4A  불사조 3장 그림의 타일 배치
        ld   bc,01808h                  ; AD4D  24열 x 8행
        ld   de,00090h                  ; AD50  놓을 자리 x=0, y=90h
        call draw_map_tile_rect         ; AD53  페이지 1에 불사조 그림을 조립
        call ending_clear_map_ring      ; AD56  배경 링 버퍼를 타일 0으로
        call ending_put_tile_strip_32x3 ; AD59  아래쪽 띠 그림
        call blit_ring_to_screen        ; AD5C  링 버퍼 32x32타일을 화면에 그린다
        ld   a,01eh                     ; AD5F  다음 단계의 대기 30틱
        jr   b06_L_ADAE                 ; AD61

; ---- ending_st1_init_flight_objects   AD63h  (파일 0CD63h)
; 엔딩 단계 1: 30틱을 기다린 뒤 스프라이트 패턴을 올리고 비행 장면의 객체를 만든다.
ending_st1_init_flight_objects:
        ld   hl,g_countdown             ; AD63  단계 0이 넣은 30부터 감소
        dec  (hl)                       ; AD66
        ret  nz                         ; AD67  아직 대기 중
        ld   hl,spritescript_b07_604C   ; AD68  엔딩용 스프라이트 패턴 목록(뱅크 7)
        call sprite_script_run_banked   ; AD6B
        call ending_clear_type31_33_sprite_base; AD6E  타입 31h~33h의 패턴 시작 번호 = 0
        call ending_init_objects        ; AD71  주인공과 별 8개, 타이머 준비
        jr   ending_next_step           ; AD74  단계 2로

; ---- ending_st2_fade_in   AD76h  (파일 0CD76h)
; 엔딩 단계 2: 객체를 움직이면서 비행 장면의 팔레트로 밝아진다. 끝나면 단계 3.
ending_st2_fade_in:
        call ending_update_objects      ; AD76
        ld   hl,palette_ending_B0A0     ; AD79  비행 장면의 목표 팔레트
        call ending_transition_with_flag_cd83; AD7C
        ld   a,(g_ending_fade_done)     ; AD7F  페이드가 끝났는지
        or   a                          ; AD82
        ret  z                          ; AD83  아직 밝아지는 중
        jr   ending_next_step           ; AD84  단계 3으로

; ---- ending_st3_flight   AD86h  (파일 0CD86h)
; 엔딩 단계 3: 비행 장면을 진행한다.
; 다음 단계로 넘기는 일은 비행 대본의 마지막 항목(명령 5 = ending_next_step)이 한다.
ending_st3_flight:
        call ending_flight_update       ; AD86  가속, 스크롤, 대본 처리
        jp   ending_update_objects      ; AD89  객체 갱신과 스프라이트 표시

; ---- ending_st4_setup_scene2   AD8Ch  (파일 0CD8Ch)
; 엔딩 단계 4: 어두워진 뒤 둘째 장면의 그림을 그리고 반짝이는 별을 만든다.
; 끝나면 15틱 대기를 넣고 단계 5로 간다.
ending_st4_setup_scene2:
        call ending_update_objects      ; AD8C  어두워지는 동안에도 객체를 움직인다
        call ending_transition          ; AD8F  어두워지는 쪽 페이드
        ld   a,(g_ending_fade_done)     ; AD92  페이드가 끝났는지
        or   a                          ; AD95
        ret  z                          ; AD96  아직 어두워지는 중
        call map_setup                  ; AD97  스크롤 변수 초기화
        call screen_clear_and_enable    ; AD9A  화면을 지우고 표시를 켠다
        call load_ending_tiles_picture2 ; AD9D  둘째 장면의 타일
        call ending_clear_map_ring      ; ADA0  배경 링 버퍼를 타일 0으로
        call ending_put_tile_block_16x14; ADA3  16열 x 14행 그림을 놓는다
        call blit_ring_to_screen        ; ADA6  링 버퍼 전체를 화면에 그린다
        call ending_spawn_sparkles      ; ADA9  타입 33h 객체 10개
        ld   a,00fh                     ; ADAC  다음 단계의 대기 15틱

; 여러 단계가 함께 쓰는 끝부분: A를 대기 틱으로 넣고 다음 단계로 간다.
; A = 0이면 먼저 1을 빼는 방식이라 256틱을 기다린다.
b06_L_ADAE:
        ld   (g_countdown),a            ; ADAE  A = 다음 단계의 대기 틱

; ---- ending_next_step   ADB1h  (파일 0CDB1h)
; 엔딩 단계를 1 올린다. 비행 대본의 명령 5로도 불린다. 파괴: HL, F.
ending_next_step:
        ld   hl,g_ending_step           ; ADB1
        inc  (hl)                       ; ADB4
        ret                             ; ADB5

; ---- ending_st_wait_countdown   ADB6h  (파일 0CDB6h)
; 엔딩 단계 5·10·16: g_countdown이 0이 될 때까지 기다린 뒤 다음 단계로 간다.
; 단계 8의 끝에서도 이리로 점프한다.
ending_st_wait_countdown:
        ld   hl,g_countdown             ; ADB6  이 단계 직전에 넣은 값부터 감소
        dec  (hl)                       ; ADB9
        ret  nz                         ; ADBA  아직 대기 중
        jr   ending_next_step           ; ADBB

; ---- ending_st6_fade_in_text1   ADBDh  (파일 0CDBDh)
; 엔딩 단계 6: 글 장면의 팔레트로 밝아진 뒤 글 1쪽을 그린다. 다음 대기는 256틱.
ending_st6_fade_in_text1:
        call ending_update_objects      ; ADBD
        ld   hl,palette_ending_B0C0     ; ADC0  글 장면의 목표 팔레트
        call ending_transition_with_flag_cd83; ADC3
        ld   a,(g_ending_fade_done)     ; ADC6  페이드가 끝났는지
        or   a                          ; ADC9
        ret  z                          ; ADCA  아직 밝아지는 중
        ld   hl,text_b06_A9D1           ; ADCB  글 1쪽
        call draw_text_list_scrolled    ; ADCE
        xor  a                          ; ADD1  0을 넣으면 256틱 대기
        jr   b06_L_ADAE                 ; ADD2

; ---- ending_st7_page_text   ADD4h  (파일 0CDD4h)
; 엔딩 단계 7: 글을 어둡게 했다가 다음 쪽을 그려 밝게 하기를 두 번 한다.
; g_ending_substep: 0 = 읽을 시간 대기, 1 = 어두워지고 새 쪽 그리기, 2 = 밝아지기.
; 3쪽이 다 밝아진 다음 틱에 단계 8로 간다. 이때 g_countdown은 0이라 단계 8이 256틱 이어진다.
ending_st7_page_text:
        call ending_update_objects      ; ADD4
        ld   a,(g_ending_substep)       ; ADD7  글 넘기기의 부단계
        dec  a                          ; ADDA  부단계 1이면 0, 2면 양수, 0이면 음수
        jr   z,b06_L_ADFC               ; ADDB  부단계 1: 어둡게
        jp   p,b06_L_AE1B               ; ADDD  부단계 2: 밝게
        ld   a,(g_ending_page)          ; ADE0  부단계 0: 지금 보이는 쪽
        cp   002h                       ; ADE3  마지막 쪽(3쪽)까지 보였는지
        jr   z,ending_next_step         ; ADE5  다 보였으면 단계 8로
        ld   hl,g_countdown             ; ADE7  한 쪽을 256틱 동안 보인다
        dec  (hl)                       ; ADEA
        ret  nz                         ; ADEB  아직 읽는 시간
        ld   hl,g_ending_color12        ; ADEC  색 12의 현재값 = 흰색
        ld   (hl),077h                  ; ADEF  77h = 빨강 7, 파랑 7
        inc  hl                         ; ADF1
        ld   (hl),007h                  ; ADF2  07h = 초록 7

; 색 바꾸기 횟수를 7로 놓고 부단계를 올린다(0에서 1, 1에서 2).
b06_L_ADF4:
        ld   a,007h                     ; ADF4  7단계면 흰색과 검은색 사이를 다 간다
        ld   (g_ending_color_count),a   ; ADF6
        jp   b06_L_AEE3                 ; ADF9  부단계를 1 올린다

; 부단계 1: 글자 색을 다 어둡게 했으면 글 자리를 지우고 다음 쪽을 그린다.
b06_L_ADFC:
        call ending_fade_out_color12    ; ADFC
        ret  nz                         ; ADFF  아직 어두워지는 중
        ld   hl,00090h                  ; AE00  지울 자리 x=0, y=90h
        ld   bc,00040h                  ; AE03  폭 256(0), 높이 40h
        ld   a,000h                     ; AE06  색 0으로 지운다
        call fill_rect_scrolled         ; AE08
        ld   hl,g_ending_page           ; AE0B  다음 쪽 번호
        inc  (hl)                       ; AE0E
        ld   a,(hl)                     ; AE0F
        ld   hl,tbl_text_ptr_b06_A9CB   ; AE10  글 쪽 주소 표
        call read_word_table_hl         ; AE13  HL = 새 쪽의 주소
        call draw_text_list_scrolled    ; AE16  색 12가 검은색이라 아직 보이지 않는다(추정)
        jr   b06_L_ADF4                 ; AE19

; 부단계 2: 글자 색을 다 밝게 했으면 부단계 0으로 돌아가 다시 256틱을 기다린다.
b06_L_AE1B:
        call ending_fade_in_color12     ; AE1B
        ret  nz                         ; AE1E  아직 밝아지는 중
        xor  a                          ; AE1F
        ld   (g_countdown),a            ; AE20  0 = 256틱 대기
        ld   (g_ending_substep),a       ; AE23  부단계 0으로
        ret                             ; AE26

; ---- ending_st8_wait_hidden_key   AE27h  (파일 0CE27h)
; 엔딩 단계 8: 256틱 동안 기다리며 HOME 키를 살핀다. 대기가 끝나면 단계 9로 간다.
; 숨은 메시지가 나오면 대기가 처음부터 다시 시작된다.
ending_st8_wait_hidden_key:
        call ending_update_objects      ; AE27
        ld   a,(g_ending_secret_shown)  ; AE2A  숨은 메시지를 이미 보였는지
        and  a                          ; AE2D
        call z,ending_hidden_message    ; AE2E  아직이면 HOME 키 확인
        jp   ending_st_wait_countdown   ; AE31  대기 1 감소, 0이면 다음 단계

; ---- ending_hidden_message   AE34h  (파일 0CE34h)
; HOME 키가 눌렸으면 글 자리를 지우고 숨은 메시지를 한 번만 보인다.
; 출력: g_ending_secret_shown = 1, g_countdown = 0(256틱). 호출: ending_st8_wait_hidden_key.
ending_hidden_message:
        ld   a,008h                     ; AE34  키보드 행 8 (스페이스, HOME, INS, DEL, 방향키)
        call SNSMAT                     ; AE36
        bit  1,a                        ; AE39  bit1 = HOME. 눌리면 0
        ret  nz                         ; AE3B  안 눌림
        ld   hl,00090h                  ; AE3C  지울 자리 x=0, y=90h
        ld   bc,00040h                  ; AE3F  폭 256(0), 높이 40h
        ld   a,000h                     ; AE42  색 0으로 지운다
        call fill_rect_scrolled         ; AE44
        ld   a,034h                     ; AE47  효과음 34h
        call sound_request_filtered     ; AE49
        ld   hl,text_b06_AAB1           ; AE4C  숨은 메시지
        call draw_text_list_scrolled    ; AE4F
        xor  a                          ; AE52
        ld   (g_countdown),a            ; AE53  0 = 256틱을 다시 기다린다
        inc  a                          ; AE56
        ld   (g_ending_secret_shown),a  ; AE57  다시 나오지 않게 표시
        ret                             ; AE5A

; ---- ending_st9_setup_scene3   AE5Bh  (파일 0CE5Bh)
; 엔딩 단계 9: 어두워진 뒤 제목 로고 화면을 만든다. 단계 10이 30틱 기다린다.
ending_st9_setup_scene3:
        call ending_transition          ; AE5B  어두워지는 쪽 페이드
        ld   a,(g_ending_fade_done)     ; AE5E  페이드가 끝났는지
        or   a                          ; AE61
        ret  z                          ; AE62  아직 어두워지는 중
        call map_setup                  ; AE63  스크롤 변수 초기화
        call screen_clear_and_enable    ; AE66  화면을 지우고 표시를 켠다
        ld   hl,tilescript_title_logo   ; AE69  제목 로고 타일의 스크립트(뱅크 4)
        ld   a,004h                     ; AE6C  타일을 올릴 위치: 페이지 1의 처음
        call load_tiles_at_block        ; AE6E
        ld   de,05020h                  ; AE71  첫째 로고 「火の鳥」의 위치 x=50h, y=20h
        ld   hl,06050h                  ; AE74  둘째 로고 「鳳凰編」의 위치 x=60h, y=50h
        call draw_title_logo            ; AE77  두 로고를 화면에 그린다
        ld   a,01eh                     ; AE7A  다음 단계의 대기 30틱
        jp   b06_L_ADAE                 ; AE7C

; ---- ending_st11_fade_in_draw_block   AE7Fh  (파일 0CE7Fh)
; 엔딩 단계 11: 화면이 밝아진 뒤 「完」을 그린다. 다음 대기는 256틱.
ending_st11_fade_in_draw_block:
        ld   hl,palette_ending_B0C0     ; AE7F  글 장면과 같은 목표 팔레트
        call ending_transition_with_flag_cd83; AE82
        ld   a,(g_ending_fade_done)     ; AE85  페이드가 끝났는지
        or   a                          ; AE88
        ret  z                          ; AE89  아직 밝아지는 중
        call ending_copy_32x32_block_to_screen; AE8A  32x32픽셀 글자 「完」
        xor  a                          ; AE8D  0 = 256틱 대기
        jp   b06_L_ADAE                 ; AE8E

; ---- ending_st12_wait_queue_song67   AE91h  (파일 0CE91h)
; 엔딩 단계 12: 「完」을 256틱 보인다. 남은 틱이 90일 때 사운드 67h를 예약한다.
ending_st12_wait_queue_song67:
        ld   hl,g_countdown             ; AE91  0에서 시작해 256틱
        dec  (hl)                       ; AE94
        jr   z,b06_L_AEA1               ; AE95  대기 끝
        ld   a,(hl)                     ; AE97
        cp   05ah                       ; AE98  90틱이 남은 때인지
        ret  nz                         ; AE9A  그 밖의 틱은 할 일 없음
        ld   a,067h                     ; AE9B  페이드아웃 뒤에 재생할 사운드
        ld   (g_snd_fade_next_id),a     ; AE9D
        ret                             ; AEA0

; 대기가 끝나면 자막의 부단계를 0으로 하고 단계 13으로 간다.
b06_L_AEA1:
        xor  a                          ; AEA1
        ld   (g_ending_substep),a       ; AEA2  자막 부단계 0부터
        ld   a,008h                     ; AEA5  자막이 나오기 전의 대기 횟수 8 (32틱 단위)
        jp   b06_L_ADAE                 ; AEA7

; ---- ending_st13_scroll_credits   AEAAh  (파일 0CEAAh)
; 엔딩 단계 13: 제작진 자막을 매 틱 0.5픽셀씩 위로 올린다. 객체는 갱신하지 않는다.
; 32틱(16픽셀)마다 새 줄 자리를 지우고 부단계 하나를 처리한다.
ending_st13_scroll_credits:
        ld   hl,(g_scroll_fine)         ; AEAA
        ld   de,00080h                  ; AEAD  0.5픽셀 (8.8 고정소수점)
        add  hl,de                      ; AEB0
        ld   (g_scroll_fine),hl         ; AEB1  스크롤 값이 늘면 그림이 위로 올라간다
        call vdp_apply_vscroll          ; AEB4  세로 스크롤을 VDP에 반영
        call sprite_table_flip          ; AEB7  스프라이트 표 교대
        call sprite_upload              ; AEBA
        ld   a,(g_play_frame_counter)   ; AEBD  32틱에 한 번만
        and  01fh                       ; AEC0
        ret  nz                         ; AEC2  이번 틱은 스크롤만
        ld   hl,000f0h                  ; AEC3  x=0, y=F0h (화면 아래쪽 바깥)
        ld   bc,00010h                  ; AEC6  폭 256(0), 높이 16
        ld   a,000h                     ; AEC9  색 0으로 지운다
        call fill_rect_scrolled         ; AECB
        ld   a,(g_ending_substep)       ; AECE  자막 부단계 0~4
        call jump_inline_table          ; AED1  바로 뒤 표의 A번째 주소로 점프

; ---- tbl_ending_credit_substeps   AED4h-AEDDh  (파일 0CED4h, 10바이트)
; 제작진 자막의 부단계 분기표. 색인은 g_ending_substep이며 32틱마다 한 번 처리한다.
tbl_ending_credit_substeps:
        dw ending_credits_sub0_wait     ; AED4  [0] 시작 전 대기
        dw ending_credits_sub1_print_list1      ; AED6  [1] 첫 묶음 출력
        dw ending_credits_sub2_wait_reset       ; AED8  [2] 대기 뒤 줄 번호 초기화
        dw ending_credits_sub3_print_list2      ; AEDA  [3] 둘째 묶음 출력
        dw ending_credits_sub4_wait_done        ; AEDC  [4] 대기 뒤 단계 14로

; ---- ending_credits_sub0_wait   AEDEh  (파일 0CEDEh)
; 자막 부단계 0: g_countdown번(8 x 32틱) 기다린 뒤 부단계를 올린다.
ending_credits_sub0_wait:
        ld   hl,g_countdown             ; AEDE  32틱마다 1 감소
        dec  (hl)                       ; AEE1
        ret  nz                         ; AEE2  아직 대기 중

; g_ending_substep을 1 올린다. 단계 7의 글 넘기기도 함께 쓴다.
b06_L_AEE3:
        ld   hl,g_ending_substep        ; AEE3
        inc  (hl)                       ; AEE6
        ret                             ; AEE7

; ---- ending_credits_sub1_print_list1   AEE8h  (파일 0CEE8h)
; 자막 부단계 1: 첫 묶음(STAFF~AND YOU)에서 다음 줄을 출력한다. 아래로 이어진다.
ending_credits_sub1_print_list1:
        ld   hl,tbl_credit_list1_base   ; AEE8  줄 번호가 1부터라 표보다 2바이트 앞이 기준

; ---- ending_print_next_credit_line   AEEBh  (파일 0CEEBh)
; 자막의 다음 줄을 화면 아래쪽(y=D8h)에 그린다. 묶음의 끝이면 부단계를 올린다.
; 입력: HL = 묶음의 기준 주소(항목 n = HL + 2n). 출력: g_credit_line + 1, g_countdown = 9.
; 호출: ending_credits_sub3_print_list2. ending_credits_sub1_print_list1에서도 이어진다.
ending_print_next_credit_line:
        ld   a,(g_credit_line)          ; AEEB  이번에 그릴 줄 번호 (1부터)
        inc  a                          ; AEEE
        ld   (g_credit_line),a          ; AEEF
        call read_word_table_hl         ; AEF2  HL = 문자열 주소, 끝이면 FFFFh
        ld   a,h                        ; AEF5
        inc  a                          ; AEF6  상위 바이트 FFh면 0이 되어 Z
        ld   a,009h                     ; AEF7  묶음이 끝난 뒤의 대기 9 (ld는 플래그를 바꾸지 않는다)
        ld   (g_countdown),a            ; AEF9
        jr   z,b06_L_AEE3               ; AEFC  묶음 끝: 다음 부단계
        ld   d,(hl)                     ; AEFE  문자열 첫 바이트 = x
        inc  hl                         ; AEFF
        ld   e,0d8h                     ; AF00  y = D8h, 보이는 화면 바로 아래
        ld   c,0ffh                     ; AF02  글자를 그대로 그리는 마스크 (0이면 지우기)
        jp   draw_text_run_scrolled     ; AF04

; ---- ending_credits_sub2_wait_reset   AF07h  (파일 0CF07h)
; 자막 부단계 2: 9 x 32틱 기다린 뒤 줄 번호를 0으로 되돌려 둘째 묶음을 준비한다.
ending_credits_sub2_wait_reset:
        ld   hl,g_countdown             ; AF07  32틱마다 1 감소
        dec  (hl)                       ; AF0A
        ret  nz                         ; AF0B  아직 대기 중
        xor  a                          ; AF0C
        ld   (g_credit_line),a          ; AF0D  둘째 묶음도 1번 줄부터
        jr   b06_L_AEE3                 ; AF10  부단계 3으로

; ---- ending_credits_sub3_print_list2   AF12h  (파일 0CF12h)
; 자막 부단계 3: 둘째 묶음(PRESENTED~©KONAMI 1987)에서 다음 줄을 출력한다.
; 대기 횟수를 9 대신 5로 덮어쓰므로 묶음이 끝난 뒤 5 x 32틱을 기다린다.
ending_credits_sub3_print_list2:
        ld   hl,tbl_credit_list2_ptr    ; AF12  첫 묶음의 끝표 자리가 기준
        call ending_print_next_credit_line; AF15
        ld   a,005h                     ; AF18  ending_print_next_credit_line이 넣은 9를 바꾼다
        ld   (g_countdown),a            ; AF1A
        ret                             ; AF1D

; ---- ending_credits_sub4_wait_done   AF1Eh  (파일 0CF1Eh)
; 자막 부단계 4: 5 x 32틱 기다린 뒤 대기 120을 넣고 단계 14로 간다. 스크롤은 멈춘다.
ending_credits_sub4_wait_done:
        ld   hl,g_countdown             ; AF1E  32틱마다 1 감소
        dec  (hl)                       ; AF21
        ret  nz                         ; AF22  아직 대기 중
        ld   a,078h                     ; AF23  다음 단계의 대기 120틱
        jp   b06_L_ADAE                 ; AF25

; ---- ending_st15_queue_song74   AF28h  (파일 0CF28h)
; 엔딩 단계 15: 페이드아웃 뒤에 재생할 사운드 74h를 예약하고 대기 90을 넣는다.
; 단계 16이 90틱을 기다리고, 단계 17이 부팅 순서로 돌아간다.
ending_st15_queue_song74:
        ld   a,074h                     ; AF28  사운드 74h
        ld   (g_snd_fade_next_id),a     ; AF2A
        ld   a,05ah                     ; AF2D  다음 단계의 대기 90틱
        jp   b06_L_ADAE                 ; AF2F

; ---- ending_st14_wait_after_credits   AF32h  (파일 0CF32h)
; 엔딩 단계 14: 마지막 자막이 멈춘 화면을 120틱 보인다.
; 끝에 넣는 대기값 10은 다음 틱에 단계 15가 90으로 덮어써 쓰이지 않는다.
ending_st14_wait_after_credits:
        ld   hl,g_countdown             ; AF32  단계 13이 넣은 120부터 감소
        dec  (hl)                       ; AF35
        ret  nz                         ; AF36  아직 대기 중
        ld   a,00ah                     ; AF37  쓰이지 않는 값
        jp   b06_L_ADAE                 ; AF39

; ---- ending_transition_with_flag_cd83   AF3Ch  (파일 0CF3Ch)
; 목표 팔레트로 밝아지는 페이드를 진행한다. 아래 ending_transition으로 이어진다.
; 입력: HL = 목표 팔레트 32바이트(첫 틱에만 읽는다). 출력: 끝나면 g_ending_fade_done = 1.
ending_transition_with_flag_cd83:
        ld   a,001h                     ; AF3C
        ld   (g_ending_fade_in),a       ; AF3E  1 = 밝아지는 쪽

; ---- ending_transition   AF41h  (파일 0CF41h)
; 엔딩의 팔레트 페이드를 한 틱 진행한다. 끝날 때까지 매 틱 부른다.
; 입력: g_ending_fade_in(0 어둡게, 1 밝게), 밝게 할 때 HL = 목표 팔레트.
; 출력: g_ending_fade_done(1 = 끝남). 틱마다 팔레트 2색을 한 단계씩 바꾸므로 64틱이 걸린다.
ending_transition:
        ld   a,(g_ending_fade_step)     ; AF41  0 = 준비, 1 = 진행 중
        dec  a                          ; AF44
        jr   z,b06_L_AF5E               ; AF45  준비가 끝났으면 진행
        push hl                         ; AF47
        call palette_fade_begin         ; AF48  현재 팔레트를 읽고 카운터를 80h로
        pop  hl                         ; AF4B
        ld   a,(g_ending_fade_in)       ; AF4C
        and  a                          ; AF4F
        jr   z,b06_L_AF55               ; AF50  어두워지는 쪽은 목표가 필요 없다
        call palette_fade_set_target    ; AF52  HL의 32바이트를 목표 팔레트로

; 첫 틱의 끝: 완료 표시를 지우고 진행 상태로 바꾼다.
b06_L_AF55:
        xor  a                          ; AF55
        ld   (g_ending_fade_done),a     ; AF56  아직 끝나지 않음
        ld   hl,g_ending_fade_step      ; AF59
        inc  (hl)                       ; AF5C  준비에서 진행으로
        ret                             ; AF5D

; 둘째 틱부터: 방향에 맞게 2색씩 바꾼다.
b06_L_AF5E:
        ld   a,(g_ending_fade_in)       ; AF5E
        and  a                          ; AF61
        jr   nz,b06_L_AF74              ; AF62  1이면 밝아지는 쪽
        call palette_fade_out_2_entries ; AF64  2색을 검은색 쪽으로 한 단계
        ret  nz                         ; AF67  카운터가 남아 있음

; 페이드가 끝났을 때: 방향과 진행 상태를 지우고 완료를 표시한다.
b06_L_AF68:
        xor  a                          ; AF68
        ld   (g_ending_fade_in),a       ; AF69  다음 페이드의 기본은 어두워지는 쪽
        ld   (g_ending_fade_step),a     ; AF6C  다음에는 준비부터
        inc  a                          ; AF6F
        ld   (g_ending_fade_done),a     ; AF70  완료
        ret                             ; AF73

; 밝아지는 쪽: 2색을 목표에 한 단계 가깝게 하고, 카운터가 다 되면 위의 완료 처리로 간다.
b06_L_AF74:
        call palette_fade_in_2_entries  ; AF74  2색을 목표 쪽으로 한 단계
        ret  nz                         ; AF77  카운터가 남아 있음
        jr   b06_L_AF68                 ; AF78

; ---- ending_update_objects   AF7Ah  (파일 0CF7Ah)
; 엔딩에서 매 틱 하는 객체 처리: 스크롤 반영, 객체 A와 B 갱신, 스프라이트 전송.
; 플레이 중의 갱신과 달리 플레이어, 탄, 아이템은 처리하지 않는다. 파괴: 전체로 보면 된다.
ending_update_objects:
        call vdp_apply_vscroll          ; AF7A  세로 스크롤을 VDP에 반영
        call sprite_table_flip          ; AF7D  스프라이트 표 교대
        call play_latch_destroy_freeze_requests; AF80  일괄 파괴와 스크롤 정지 요청 정리
        call enemyA_update_slots        ; AF83  객체 A: 동작과 이동
        call enemyA_apply_shapes        ; AF86  객체 A: 모양 번호를 스프라이트 배치로
        call enemyA_sprites_to_sat      ; AF89  객체 A: 좌표를 스프라이트 속성으로
        call enemyB_update_all          ; AF8C  객체 B: 불사조
        call enemyB_draw_all            ; AF8F  객체 B: 바뀐 부품을 화면에 그린다
        call sprite_upload              ; AF92  스프라이트 속성을 VRAM으로
        ret                             ; AF95

; ---- ending_clear_type31_33_sprite_base   AF96h  (파일 0CF96h)
; 엔딩 객체 타입 31h~33h의 스프라이트 패턴 시작 번호를 0으로 한다. 파괴: AF, B, HL.
ending_clear_type31_33_sprite_base:
        ld   a,031h                     ; AF96  타입 31h부터
        ld   hl,g_type_sprite_base      ; AF98
        call add_hl_a                   ; AF9B  HL = CF00h + 31h 칸
        ld   b,003h                     ; AF9E  타입 31h, 32h, 33h
        xor  a                          ; AFA0
b06_L_AFA1:
        ld   (hl),a                     ; AFA1
        inc  hl                         ; AFA2
        djnz b06_L_AFA1                 ; AFA3
        ret                             ; AFA5

; ---- ending_clear_map_ring   AFA6h  (파일 0CFA6h)
; 배경 링 버퍼 400h바이트(32x32타일)를 0으로 채운다.
ending_clear_map_ring:
        ld   hl,g_map_ring              ; AFA6
        ld   bc,003ffh                  ; AFA9  길이 - 1
        jp   mem_clear_bc_plus_1        ; AFAC

; ---- ending_put_tile_strip_32x3   AFAFh  (파일 0CFAFh)
; 비행 장면의 띠 그림 32열 x 3행을 링 버퍼에 놓는다.
ending_put_tile_strip_32x3:
        ld   hl,tilemap_ending_A96B     ; AFAF
        ld   bc,02003h                  ; AFB2  32열 x 3행
        ld   de,000bch                  ; AFB5  놓을 자리 x=0, y=BCh
        jr   b06_L_AFC3                 ; AFB8

; ---- ending_put_tile_block_16x14   AFBAh  (파일 0CFBAh)
; 둘째 장면의 그림 16열 x 14행을 링 버퍼에 놓는다.
ending_put_tile_block_16x14:
        ld   hl,tilemap_ending_A88B     ; AFBA
        ld   bc,0100eh                  ; AFBD  16열 x 14행
        ld   de,04010h                  ; AFC0  놓을 자리 x=40h, y=10h
b06_L_AFC3:
        jp   copy_tile_rect_to_ring     ; AFC3  화면 좌표를 링 버퍼 주소로 바꿔 복사

; ---- script_timer_step_next_entry   AFC6h  (파일 0CFC6h)
; 대본 타이머를 1 줄이고, 0이 되면 표에서 다음 항목을 읽는다.
; 입력: HL = 남은 틱, A = 항목 번호, DE = 표. 항목: {명령, 인자, 다음 항목까지의 틱(워드)}.
; 출력: 대기 중이면 NZ, HL = 남은 틱. 0이 되면 Z, A = 명령, B = 인자, HL = 새 틱 수.
; 파괴: DE, 보조 AF. 호출: ending_flight_update. 인자 B는 호출한 쪽에서 쓰지 않는다.
script_timer_step_next_entry:
        ex   af,af'                     ; AFC6  항목 번호를 보관
        dec  hl                         ; AFC7
        ld   a,h                        ; AFC8  16비트 값이 0인지
        or   l                          ; AFC9
        ret  nz                         ; AFCA  아직 대기 중 (NZ)
        ex   af,af'                     ; AFCB  항목 번호를 되찾는다
        add  a,a                        ; AFCC
        add  a,a                        ; AFCD  항목당 4바이트
        ld   l,a                        ; AFCE
        ld   h,000h                     ; AFCF
        add  hl,de                      ; AFD1
        ld   a,(hl)                     ; AFD2  +0 명령
        inc  hl                         ; AFD3
        ld   b,(hl)                     ; AFD4  +1 인자
        inc  hl                         ; AFD5
        ld   e,(hl)                     ; AFD6  +2 다음 항목까지의 틱 (워드)
        inc  hl                         ; AFD7
        ld   d,(hl)                     ; AFD8
        ex   de,hl                      ; AFD9  HL = 새 틱 수
        cp   a                          ; AFDA  Z를 세워 새 항목을 읽었음을 알린다
        ret                             ; AFDB

; 비행 대본의 명령 A를 실행한다. ending_flight_update의 끝에서 점프해 온다.
b06_L_AFDC:
        call jump_inline_table          ; AFDC  바로 뒤 표의 A번째 주소로 점프

; ---- b06_jtab_AFDF   AFDFh-AFEAh  (파일 0CFDFh, 12바이트)
; 비행 대본의 명령 분기표. 색인은 tbl_ending_flight_script 항목의 첫 바이트.
b06_jtab_AFDF:
        dw ending_flight_start_accel_obj1       ; AFDF  [0] 주인공 쪽 가속 시작
        dw ending_flight_start_accel_obj2       ; AFE1  [1] 배경 쪽 가속 시작
        dw ending_flight_spawn_objB09           ; AFE3  [2] 불사조 생성
        dw ending_flight_inc_objB09_state       ; AFE5  [3] 불사조: 점멸에서 표시로
        dw ending_flight_inc_objB09_state       ; AFE7  [4] 불사조: 표시에서 퇴장으로
        dw ending_next_step             ; AFE9  [5] 엔딩 단계 4로

; ---- ending_flight_spawn_objB09   AFEBh  (파일 0CFEBh)
; 비행 대본 명령 2: 객체 B 종류 9(불사조)를 만든다.
ending_flight_spawn_objB09:
        ld   b,009h                     ; AFEB  객체 B 종류 9
        jp   spawn_obj_b_kind_from_b    ; AFED

; ---- ending_flight_inc_objB09_state   AFF0h  (파일 0CFF0h)
; 비행 대본 명령 3·4: 불사조의 상태를 1 올린다(0 점멸, 1 표시, 2 퇴장).
; 객체 B가 불사조 하나뿐이라 항상 0번 칸이다.
ending_flight_inc_objB09_state:
        ld   hl,g_enemyB_state          ; AFF0  객체 B 0번 칸의 상태
        inc  (hl)                       ; AFF3
        ret                             ; AFF4

; ---- noop_unused_aff5   AFF5h  (파일 0CFF5h)
; 아무것도 하지 않는 ret. 호출하는 코드를 찾지 못함.
noop_unused_aff5:
        ret                             ; AFF5

; ---- ending_copy_32x32_block_to_screen   AFF6h  (파일 0CFF6h)
; 페이지 1의 (E0h, 90h)에 있는 32x32픽셀 글자 「完」을 화면 (70h, 90h)에 복사한다.
; 스크롤이 0일 때 부르므로 스크롤 보정이 없다. 호출: ending_st11_fade_in_draw_block.
ending_copy_32x32_block_to_screen:
        ld   de,07090h                  ; AFF6  대상 x=70h, y=90h
        ld   hl,0e090h                  ; AFF9  원본 x=E0h, y=90h
        ld   bc,02020h                  ; AFFC  32 x 32픽셀
        ld   a,001h                     ; AFFF  원본 페이지 1, 대상 페이지 0
        jp   vdp_copy_rect              ; B001

; ---- ending_scroll_by_object_speed   B004h  (파일 0D004h)
; 비행 장면의 배경을 g_ending_obj1의 속도만큼 아래로 내린다. 32픽셀을 움직이면 멈춘다.
; 화면 아래로 빠져나간 줄을 지워, 위쪽으로 돌아 나올 때 빈 줄이 되게 한다.
; 출력: g_scroll_fine, g_flight_scroll_stop. 호출: ending_flight_update.
ending_scroll_by_object_speed:
        ld   a,(g_flight_scroll_stop)   ; B004
        and  a                          ; B007  1이면 이미 다 움직였다
        ret  nz                         ; B008
        ld   hl,(g_scroll_fine)         ; B009
        ld   de,(0ce87h)                ; B00C  g_ending_obj1 +7/+8: 속도 (8.8)
        and  a                          ; B010
        sbc  hl,de                      ; B011  스크롤 값이 줄면 그림이 아래로 내려간다
        ld   (g_scroll_fine),hl         ; B013
        ld   a,(0ce98h)                 ; B016  g_ending_obj1 +18h: 움직인 거리의 정수부
        sub  020h                       ; B019  32픽셀을 넘었는지
        jr   c,b06_L_B022               ; B01B  아직이면 계속
        ld   a,001h                     ; B01D
        ld   (g_flight_scroll_stop),a   ; B01F  다음 틱부터 스크롤 정지

; 빠져나간 두 줄을 지운다.
b06_L_B022:
        ld   hl,000d5h                  ; B022  x=0, y=D5h (보이는 화면 바로 아래)
        ld   bc,00002h                  ; B025  폭 256(0), 높이 2
        ld   a,000h                     ; B028  색 0으로 지운다
        jp   fill_rect_scrolled         ; B02A

; ---- ending_fade_out_color12   B02Dh  (파일 0D02Dh)
; 글자 색(팔레트 12)을 2틱마다 한 단계 어둡게 한다.
; 출력: Z = 정한 횟수를 다 바꿈, NZ = 진행 중이거나 쉬는 틱. 호출: ending_st7_page_text.
ending_fade_out_color12:
        ld   a,(g_play_frame_counter)   ; B02D
        and  001h                       ; B030  짝수 틱에만 바꾼다
        ret  nz                         ; B032  쉬는 틱 (NZ)
        ld   hl,g_ending_color12        ; B033  색 12의 현재값 2바이트
        ld   c,00ch                     ; B036  팔레트 번호 12
        call palette_color_step_darker  ; B038
        ld   hl,g_ending_color_count    ; B03B
        dec  (hl)                       ; B03E  남은 횟수가 0이면 Z
        ret                             ; B03F

; ---- palette_color_step_darker   B040h  (파일 0D040h)
; 팔레트 색 하나를 빨강·파랑·초록 모두 1씩 어둡게 하고 VDP에 쓴다. 0에서 멈춘다.
; 입력: HL = 색값 2바이트(첫 바이트 = 빨강·파랑, 둘째 = 초록), C = 팔레트 번호.
; 파괴: AF, DE, HL. 끝에서 palette_set으로 점프한다.
palette_color_step_darker:
        ld   a,(hl)                     ; B040
        and  0f0h                       ; B041  빨강
        jr   z,b06_L_B047               ; B043  이미 0
        sub  010h                       ; B045  빨강 1 감소
b06_L_B047:
        ld   d,a                        ; B047  바뀐 빨강을 보관
        ld   a,(hl)                     ; B048
        and  00fh                       ; B049  파랑
        jr   z,b06_L_B04E               ; B04B  이미 0
        dec  a                          ; B04D  파랑 1 감소
b06_L_B04E:
        or   d                          ; B04E  빨강과 파랑을 합친다
        ld   (hl),a                     ; B04F
        ld   d,a                        ; B050  palette_set의 빨강·파랑
        inc  hl                         ; B051
        ld   a,(hl)                     ; B052
        and  00fh                       ; B053  초록
        jr   z,b06_L_B058               ; B055  이미 0
        dec  a                          ; B057  초록 1 감소
b06_L_B058:
        ld   (hl),a                     ; B058
        ld   e,a                        ; B059  palette_set의 초록
        ld   a,c                        ; B05A  팔레트 번호
        jp   palette_set                ; B05B

; ---- ending_fade_in_color12   B05Eh  (파일 0D05Eh)
; 글자 색(팔레트 12)을 2틱마다 한 단계 밝게 한다. 상한은 빨강·파랑·초록 모두 7.
; 출력: Z = 정한 횟수를 다 바꿈, NZ = 진행 중이거나 쉬는 틱. 호출: ending_st7_page_text.
ending_fade_in_color12:
        ld   a,(g_play_frame_counter)   ; B05E
        and  001h                       ; B061  짝수 틱에만 바꾼다
        ret  nz                         ; B063  쉬는 틱 (NZ)
        ld   hl,g_ending_color12        ; B064  색 12의 현재값 2바이트
        ld   bc,0070ch                  ; B067  B = 빨강 상한 7, C = 팔레트 12
        exx                             ; B06A
        ld   bc,00707h                  ; B06B  B' = 파랑 상한, C' = 초록 상한
        exx                             ; B06E
        call palette_color_step_brighter; B06F
        ld   hl,g_ending_color_count    ; B072
        dec  (hl)                       ; B075  남은 횟수가 0이면 Z
        ret                             ; B076

; ---- palette_color_step_brighter   B077h  (파일 0D077h)
; 팔레트 색 하나를 1씩 밝게 하고 VDP에 쓴다.
; 입력: HL = 색값 2바이트, B = 빨강 상한, B' = 파랑 상한, C' = 초록 상한, C = 팔레트 번호.
; 버그: 빨강은 상위 4비트인데 상한 07h와 그대로 비교해 같아질 수 없다. 제대로 하려면 70h여야 한다.
; 여기서는 0에서 7번만 올리므로 70h에서 끝나 결과에는 문제가 없다. 파괴: AF, B, DE, HL.
palette_color_step_brighter:
        ld   a,(hl)                     ; B077
        and  0f0h                       ; B078  빨강 (상위 4비트)
        cp   b                          ; B07A  07h와는 같아질 수 없는 비교
        jr   z,b06_L_B07F               ; B07B
        add  a,010h                     ; B07D  빨강 1 증가
b06_L_B07F:
        ld   d,a                        ; B07F  바뀐 빨강을 보관
        exx                             ; B080
        ld   a,b                        ; B081  파랑 상한
        exx                             ; B082
        ld   b,a                        ; B083  비교용 B로 옮긴다
        ld   a,(hl)                     ; B084
        and  00fh                       ; B085  파랑
        cp   b                          ; B087  상한이면 그대로
        jr   z,b06_L_B08B               ; B088
        inc  a                          ; B08A  파랑 1 증가
b06_L_B08B:
        or   d                          ; B08B  빨강과 파랑을 합친다
        ld   (hl),a                     ; B08C
        ld   d,a                        ; B08D  palette_set의 빨강·파랑
        exx                             ; B08E
        ld   a,c                        ; B08F  초록 상한
        exx                             ; B090
        ld   b,a                        ; B091
        inc  hl                         ; B092
        ld   a,(hl)                     ; B093
        and  00fh                       ; B094  초록
        cp   b                          ; B096  상한이면 그대로
        jr   z,b06_L_B09A               ; B097
        inc  a                          ; B099  초록 1 증가
b06_L_B09A:
        ld   (hl),a                     ; B09A
        ld   e,a                        ; B09B  palette_set의 초록
        ld   a,c                        ; B09C  팔레트 번호
        jp   palette_set                ; B09D

; ---- palette_ending_B0A0   B0A0h-B0BFh  (파일 0D0A0h, 32바이트)
; 비행 장면의 목표 팔레트. 16색 x 2바이트 = {빨강 x 16 + 파랑, 초록}, 각 0~7.
; ending_st2_fade_in이 ending_transition에 넘긴다.
palette_ending_B0A0:
        db 00h,00h,53h,04h,61h,02h,71h,00h      ; B0A0  색 0~3: 검정 / R5 G4 B3 / R6 G2 B1 / R7 G0 B1
        db 24h,03h,77h,07h,00h,00h,00h,00h      ; B0A8  색 4~7: R2 G3 B4 / 흰색 / 검정 / 검정
        db 24h,02h,00h,00h,00h,00h,00h,00h      ; B0B0  색 8~11: R2 G2 B4 / 검정 / 검정 / 검정
        db 12h,01h,51h,01h,74h,05h,00h,00h      ; B0B8  색 12~15: R1 G1 B2 / R5 G1 B1 / R7 G5 B4 / 검정

; ---- palette_ending_B0C0   B0C0h-B0DFh  (파일 0D0C0h, 32바이트)
; 글 장면과 마지막 로고 장면의 목표 팔레트. 형식은 위와 같다.
; ending_st6_fade_in_text1과 ending_st11_fade_in_draw_block이 쓴다. 색 12가 글자 색이다.
palette_ending_B0C0:
        db 00h,00h,00h,00h,00h,00h,00h,00h      ; B0C0  색 0~3: 모두 검정
        db 00h,00h,00h,00h,57h,05h,00h,00h      ; B0C8  색 4~7: 검정 / 검정 / R5 G5 B7 / 검정
        db 00h,00h,00h,00h,70h,00h,00h,00h      ; B0D0  색 8~11: 검정 / 검정 / R7 G0 B0 / 검정
        db 77h,07h,77h,07h,72h,03h,00h,00h      ; B0D8  색 12~15: 흰색 / 흰색 / R7 G3 B2 / 검정

; ---- tbl_ending_flight_script   B0E0h-B0F7h  (파일 0D0E0h, 24바이트)
; 비행 장면의 대본. 4바이트 항목 6개 = {명령, 인자(쓰지 않음), 다음 항목까지의 틱(워드)}.
; 처음 60틱을 기다린 뒤(ending_init_objects) 항목 0부터 실행한다.
; 읽는 루틴: script_timer_step_next_entry. 명령은 b06_jtab_AFDF의 색인이다.
tbl_ending_flight_script:
        db 00h,00h,08h,00h              ; B0E0  주인공 쪽 가속 시작, 8틱 뒤 다음
        db 01h,00h,0F0h,00h             ; B0E4  배경 쪽 가속 시작, 240틱 뒤 다음
        db 02h,00h,5Ah,00h              ; B0E8  불사조 생성(점멸), 90틱 뒤 다음
        db 03h,00h,5Ah,00h              ; B0EC  불사조 표시, 90틱 뒤 다음
        db 04h,00h,78h,00h              ; B0F0  불사조 퇴장, 120틱 뒤 다음
        db 05h,00h,00h,00h              ; B0F4  엔딩 단계 4로

; ---- ending_spawn_hero   B0F8h  (파일 0D0F8h)
; 비행 장면의 주인공(객체 A 타입 31h)을 만든다. 배열을 지운 직후라 항상 0번 칸이다.
ending_spawn_hero:
        ld   de,080dch                  ; B0F8  x=80h, y=DCh (y는 objA_init_31이 CCh로 바꾼다)
        ld   c,031h                     ; B0FB  타입 31h
        jp   object_a_alloc             ; B0FD

; ---- ending_spawn_stars   B100h  (파일 0D100h)
; 비행 장면의 별(객체 A 타입 32h) 8개를 표의 자리에 만든다. 파괴: AF, BC, DE, HL, IX.
ending_spawn_stars:
        ld   b,008h                     ; B100
        ld   c,032h                     ; B102  타입 32h
        ld   hl,tbl_ending_star_init    ; B104  별의 위치표
b06_L_B107:
        ld   e,(hl)                     ; B107  E = 처음 y
        inc  hl                         ; B108
        ld   d,(hl)                     ; B109  D = 처음 x
        inc  hl                         ; B10A
        push bc                         ; B10B
        push hl                         ; B10C
        call object_a_alloc             ; B10D  빈 칸에 만들고 초기화 루틴까지 부른다
        pop  hl                         ; B110
        pop  bc                         ; B111
        djnz b06_L_B107                 ; B112
        ret                             ; B114

; ---- tbl_ending_star_init   B115h-B124h  (파일 0D115h, 16바이트)
; 비행 장면의 별 8개의 처음 위치. {y, x} 2바이트씩.
tbl_ending_star_init:
        db 20h,80h,40h,50h              ; B115
        db 50h,0B0h,60h,0A0h            ; B119
        db 70h,60h,90h,0C0h             ; B11D
        db 0A0h,0C0h,0B0h,40h           ; B121

; ---- objA_upd_31   B125h  (파일 0D125h)
; 객체 A 타입 31h(엔딩의 주인공)의 갱신. y = CCh - (작업 영역 0의 거리 - 작업 영역 1의 거리).
; 주인공 쪽이 8틱 먼저 가속하므로 그 차이만큼 화면 위로 떠오른다(계산하면 y = 약 4Bh까지).
; 입력: IX = 객체. 출력: ix+2/+3(y 8.8). 파괴: AF, BC, DE, HL과 보조 레지스터.
; 호출: 뱅크 1의 객체 A 갱신 표(뱅크 6이 매핑된 엔딩에서만).
objA_upd_31:
        ld   hl,g_ending_obj0           ; B125  주인공 쪽 작업 영역
        ld   de,00017h                  ; B128  +17h~+19h: 움직인 거리 (24비트, 하위 8비트가 소수부)
        add  hl,de                      ; B12B
        ld   e,(hl)                     ; B12C  C:DE = 주인공 쪽 거리
        inc  hl                         ; B12D
        ld   d,(hl)                     ; B12E
        inc  hl                         ; B12F
        ld   c,(hl)                     ; B130  최상위 바이트
        exx                             ; B131
        ld   hl,g_ending_obj1           ; B132  배경 쪽 작업 영역
        ld   de,00017h                  ; B135
        add  hl,de                      ; B138
        ld   e,(hl)                     ; B139  C':DE' = 배경 쪽 거리
        inc  hl                         ; B13A
        ld   d,(hl)                     ; B13B
        inc  hl                         ; B13C
        ld   c,(hl)                     ; B13D  최상위 바이트
        exx                             ; B13E
        call sub24_c_de_minus_shadow    ; B13F  C:DE = 두 거리의 차
        push bc                         ; B142  차를 보조 레지스터로 옮긴다
        push de                         ; B143
        exx                             ; B144
        pop  de                         ; B145
        pop  bc                         ; B146
        exx                             ; B147
        ld   hl,000cch                  ; B148  기준 y = CCh
        ld   e,000h                     ; B14B
        ld   d,l                        ; B14D  C:DE = 00CC00h (기준 y를 24비트로)
        ld   c,h                        ; B14E
        call sub24_c_de_minus_shadow    ; B14F  기준 y에서 차를 뺀다
        ld   (ix+002h),e                ; B152  +2 y의 소수부
        ld   (ix+003h),d                ; B155  +3 y의 정수부
        ld   a,(ix+011h)                ; B158  +11h: 8에서 1까지 되풀이하는 카운터 (읽어 쓰는 곳을 찾지 못함)
        dec  a                          ; B15B
        ld   (ix+011h),a                ; B15C
        ret  nz                         ; B15F  0이 되면 다시 8
        ld   (ix+011h),008h             ; B160
        ret                             ; B164

; ---- sub24_c_de_minus_shadow   B165h  (파일 0D165h)
; 24비트 뺄셈: C:DE = C:DE - C':DE'. 파괴: AF, HL. 보조 레지스터는 그대로다.
sub24_c_de_minus_shadow:
        ex   de,hl                      ; B165  HL = 빼일 값의 하위 16비트
        exx                             ; B166
        push de                         ; B167  DE'를 가져온다
        exx                             ; B168
        pop  de                         ; B169
        and  a                          ; B16A
        sbc  hl,de                      ; B16B  하위 16비트를 뺀다
        ld   a,c                        ; B16D
        exx                             ; B16E
        sbc  a,c                        ; B16F  최상위 바이트는 빌림까지 함께 뺀다
        exx                             ; B170
        ex   de,hl                      ; B171  결과의 하위 16비트를 DE로
        ld   c,a                        ; B172
        ret                             ; B173

; ---- objA_upd_32   B174h  (파일 0D174h)
; 객체 A 타입 32h(비행 장면의 별)의 갱신. 8틱마다 색을 바꾸고 배경 속도로 아래로 흐른다.
; 화면 아래(y >= D4h)로 나가면 y = 0으로 되돌린다. 입력: IX. 호출: 뱅크 1의 객체 A 갱신 표.
objA_upd_32:
        ld   b,008h                     ; B174  위상의 bit3이 0인 8틱 동안
        ld   de,tbl_objA32_colors       ; B176  이 색을 쓰고, 나머지 8틱은 기본 색
        call anim_colors                ; B179
        ld   hl,g_ending_obj1           ; B17C  배경 쪽 작업 영역
        ld   de,00007h                  ; B17F  +7/+8: 속도 (8.8)
        add  hl,de                      ; B182
        ld   e,(hl)                     ; B183  DE = 배경 쪽 속도
        inc  hl                         ; B184
        ld   d,(hl)                     ; B185
        call scale_de_by_7_8_per_object_slot; B186  객체 칸마다 속도를 조금씩 다르게
        call set_vy                     ; B189  y 속도로 넣는다. 이동은 공통 처리가 한다
        ld   a,(ix+003h)                ; B18C
        cp   0d4h                       ; B18F  보이는 화면의 아래 끝(212)
        ret  c                          ; B191  아직 화면 안
        xor  a                          ; B192
        ld   (ix+003h),a                ; B193  위쪽 끝에서 다시 시작
        ret                             ; B196

; ---- tbl_objA32_colors   B197h-B198h  (파일 0D197h, 2바이트)
; 별의 점멸 색 2바이트(스프라이트 2장). anim_colors가 읽는다.
tbl_objA32_colors:
        db 05h,0Fh                      ; B197  색 5와 색 15

; ---- scale_de_by_7_8_per_object_slot   B199h  (파일 0D199h)
; DE에서 1/8을 빼는 일을 n번 한다. n = 객체 칸 번호로 정한 0~3.
; 입력: IX = 객체, DE = 속도. 출력: DE = 약 속도 x (7/8)^n. 파괴: AF, HL.
; 마지막 sbc가 밀려난 비트까지 빼므로 1/8은 반올림한 값이다. 호출: objA_upd_32.
scale_de_by_7_8_per_object_slot:
        push ix                         ; B199  객체 주소 = D700h + 80h x 칸 번호
        pop  hl                         ; B19B
        add  hl,hl                      ; B19C  bit7~8을 상위 바이트로 올린다
        ld   a,h                        ; B19D
        and  003h                       ; B19E  n = (칸 번호 + 2) & 3
        inc  a                          ; B1A0  아래에서 먼저 빼는 만큼 1을 더한다
b06_L_B1A1:
        dec  a                          ; B1A1
        ret  z                          ; B1A2  n번을 다 했다
        push de                         ; B1A3  줄이기 전의 속도
        sra  d                          ; B1A4  부호를 지키며 8로 나눈다
        rr   e                          ; B1A6
        sra  d                          ; B1A8
        rr   e                          ; B1AA
        sra  d                          ; B1AC
        rr   e                          ; B1AE  마지막에 밀려난 비트가 carry에 남는다
        pop  hl                         ; B1B0  HL = 줄이기 전의 속도
        sbc  hl,de                      ; B1B1  1/8을 뺀다 (carry가 반올림 역할)
        ex   de,hl                      ; B1B3
        jr   b06_L_B1A1                 ; B1B4

; ---- objA_init_32   B1B6h  (파일 0D1B6h)
; 객체 A 타입 32h의 초기화. 모양 53h를 정하고 b06_L_B392에서 색 변화의 위상을 정한다.
objA_init_32:
        ld   (ix+010h),053h             ; B1B6  +10h 모양 번호
        jp   b06_L_B392                 ; B1BA  색 변화 위상을 난수로

; ---- objA_init_31   B1BDh  (파일 0D1BDh)
; 객체 A 타입 31h의 초기화. 속도로 움직이는 공통 처리를 끄고 처음 y와 모양을 정한다.
objA_init_31:
        xor  a                          ; B1BD
        ld   (ix+006h),a                ; B1BE  +6 = 0: 좌표를 갱신 루틴이 직접 정한다
        ld   (ix+011h),008h             ; B1C1  +11h 카운터 (용도 미확인)
        ld   (ix+010h),052h             ; B1C5  +10h 모양 번호
        ld   (ix+003h),0cch             ; B1C9  +3 처음 y
        ret                             ; B1CD

; ---- ending_init_objects   B1CEh  (파일 0D1CEh)
; 비행 장면의 타이머, 작업 영역, 객체를 준비한다. 호출: ending_st1_init_flight_objects.
; 작업 영역의 거리와 속도는 state12_ending가 엔딩 영역을 0으로 지울 때 함께 0이 된다.
ending_init_objects:
        xor  a                          ; B1CE
        ld   (g_flight_index),a         ; B1CF  대본의 항목 0부터
        ld   h,a                        ; B1D2
        ld   l,03ch                     ; B1D3  첫 항목까지 60틱
        ld   (g_flight_timer),hl        ; B1D5
        ld   hl,g_ending_obj0           ; B1D8  주인공 쪽
        call ending_set_obj_field0c_first; B1DB
        ld   hl,g_ending_obj1           ; B1DE  배경 쪽
        call ending_set_obj_field0c_second; B1E1
        call enemyA_array_clear         ; B1E4  객체 A 10칸을 비운다
        call spawn_state_clear          ; B1E7  객체 B와 아이템을 비운다
        call ending_spawn_hero          ; B1EA  타입 31h
        call ending_spawn_stars         ; B1ED  타입 32h 8개
        ret                             ; B1F0

; ---- ending_set_obj_field0c_first   B1F1h  (파일 0D1F1h)
; 주인공 쪽 작업 영역의 y 가속도(+0Ch 워드)를 0010h로 정한다.
; 입력: HL = 작업 영역. 파괴: AF, DE, HL.
ending_set_obj_field0c_first:
        ld   de,00010h                  ; B1F1  틱마다 1/16픽셀씩 빨라진다
        jr   b06_L_B1F9                 ; B1F4

; ---- ending_set_obj_field0c_second   B1F6h  (파일 0D1F6h)
; 배경 쪽 작업 영역의 y 가속도를 정한다. 값이 위와 같아 두 진입점의 동작은 똑같다.
ending_set_obj_field0c_second:
        ld   de,00010h                  ; B1F6  틱마다 1/16픽셀씩 빨라진다
b06_L_B1F9:
        ld   a,00ch                     ; B1F9  +0Ch: obj_apply_accel이 +7/+8에 더하는 가속도
        add  a,l                        ; B1FB
        ld   l,a                        ; B1FC
        ld   (hl),e                     ; B1FD  가속도 하위 바이트
        inc  hl                         ; B1FE
        ld   (hl),d                     ; B1FF
        ret                             ; B200

; ---- ending_flight_update   B201h  (파일 0D201h)
; 비행 장면의 한 틱: 두 작업 영역을 움직이고, 배경을 스크롤하고, 대본을 진행한다.
; 호출: ending_st3_flight. 대본 항목을 실행하면 그 처리기의 ret으로 돌아간다.
ending_flight_update:
        call ending_move_two_objects    ; B201  가속과 거리 누적
        call ending_scroll_by_object_speed; B204  배경 스크롤
        ld   hl,(g_flight_timer)        ; B207  남은 틱
        ld   a,(g_flight_index)         ; B20A  다음에 실행할 항목 번호
        ld   de,tbl_ending_flight_script; B20D
        call script_timer_step_next_entry; B210
        ld   (g_flight_timer),hl        ; B213  남은 틱 또는 새 틱 수
        ret  nz                         ; B216  아직 대기 중
        ld   hl,g_flight_index          ; B217
        inc  (hl)                       ; B21A  다음 항목으로
        jp   b06_L_AFDC                 ; B21B  A = 이번 항목의 명령

; ---- ending_move_two_objects   B21Eh  (파일 0D21Eh)
; 두 작업 영역을 차례로 움직인다. 둘째는 아래 루틴으로 이어져 처리한다.
ending_move_two_objects:
        ld   ix,g_ending_obj0           ; B21E  주인공 쪽
        call ending_obj_move_capped_accel; B222
        ld   ix,g_ending_obj1           ; B225  배경 쪽

; ---- ending_obj_move_capped_accel   B229h  (파일 0D229h)
; 작업 영역 하나의 속도를 거리에 더한다. 가속 중이면 먼저 속도를 올린다.
; 속도가 1000h(틱마다 16픽셀)를 넘으면 가속을 끄고 그 속도를 유지한다.
; 입력: IX = 작업 영역. 파괴: AF, DE, HL.
ending_obj_move_capped_accel:
        ld   a,(ix+00bh)                ; B229  +0Bh 가속 중 표시
        or   a                          ; B22C
        call nz,obj_apply_accel         ; B22D  속도 += 가속도
        ld   h,(ix+018h)                ; B230  +17h/+18h 거리의 하위 16비트
        ld   l,(ix+017h)                ; B233
        ld   d,(ix+008h)                ; B236  +7/+8 속도 (8.8)
        ld   e,(ix+007h)                ; B239
        xor  a                          ; B23C
        add  hl,de                      ; B23D  거리 += 속도
        adc  a,(ix+019h)                ; B23E  올림을 최상위 바이트에 더한다
        ld   (ix+019h),a                ; B241  +19h 거리의 최상위 바이트
        ld   (ix+018h),h                ; B244
        ld   (ix+017h),l                ; B247
        ld   hl,01000h                  ; B24A  속도 상한
        or   a                          ; B24D
        sbc  hl,de                      ; B24E  속도가 상한보다 크면 carry
        ret  nc                         ; B250  아직 상한 이하
        ld   (ix+00bh),000h             ; B251  가속 끝
        ret                             ; B255

; ---- ending_flight_start_accel_obj1   B256h  (파일 0D256h)
; 비행 대본 명령 0: 주인공 쪽 작업 영역의 가속을 시작한다.
ending_flight_start_accel_obj1:
        ld   ix,g_ending_obj0           ; B256  주인공 쪽
        jr   b06_L_B260                 ; B25A

; ---- ending_flight_start_accel_obj2   B25Ch  (파일 0D25Ch)
; 비행 대본 명령 1: 배경 쪽 작업 영역의 가속을 시작한다. 파괴: AF, HL, IX.
ending_flight_start_accel_obj2:
        ld   ix,g_ending_obj1           ; B25C  배경 쪽
b06_L_B260:
        push ix                         ; B260
        pop  hl                         ; B262
        ld   a,006h                     ; B263  +6: 이동 켜기 표시 (이 작업 영역에서는 읽지 않는다)
        add  a,l                        ; B265
        ld   l,a                        ; B266
        ld   (hl),001h                  ; B267
        ld   a,005h                     ; B269  앞의 6에 5를 더해 +0Bh로
        add  a,l                        ; B26B
        ld   l,a                        ; B26C
        ld   (hl),001h                  ; B26D  가속 중 표시
        ret                             ; B26F

; ---- objB_upd_09   B270h  (파일 0D270h)
; 객체 B 종류 9(엔딩 비행 장면의 불사조)의 갱신. +1의 상태로 나눠 처리한다.
; 호출: 뱅크 1의 객체 B 갱신 표 7568h(뱅크 6이 매핑된 엔딩에서만). 입력: IX = 객체.
objB_upd_09:
        call objB_flush_pending_parts   ; B270  +46h에 표시된 부품 중 화면 안의 것을 다시 그리게 한다
        ld   a,(ix+001h)                ; B273  +1 상태 (비행 대본이 올린다)
        call jump_inline_table          ; B276  바로 뒤 표로 점프

; ---- b06_jtab_B279   B279h-B27Eh  (파일 0D279h, 6바이트)
; 불사조의 상태 분기표. 색인은 객체 +1.
b06_jtab_B279:
        dw objB09_st0_blink             ; B279  [0] 점멸
        dw objB09_st1_show              ; B27B  [1] 계속 표시
        dw objB09_st2_leave_up          ; B27D  [2] 위로 퇴장

; ---- objB09_st0_blink   B27Fh  (파일 0D27Fh)
; 불사조 상태 0: 2틱마다 불사조와 주인공을 함께 보였다 감췄다 한다.
; +46h는 다시 그릴 부품 표시. bit7·6 = 그림 위·아래 절반, bit5·4 = 지우기용 채우기.
objB09_st0_blink:
        call objB09_animate_4frames     ; B27F  날개 그림 갱신
        ld   a,(g_play_frame_counter)   ; B282
        rrca                            ; B285  카운터의 bit1을 carry로
        rrca                            ; B286
        jr   c,b06_L_B293               ; B287  1이면 감추는 2틱
        ld   a,001h                     ; B289  주인공(객체 A 0번 칸)의 표시를 켠다
        ld   (g_enemyA0_f14),a          ; B28B
        ld   (ix+046h),0c0h             ; B28E  불사조 위·아래 절반을 그린다
        ret                             ; B292

; 감추는 2틱.
b06_L_B293:
        xor  a                          ; B293
        ld   (g_enemyA0_f14),a          ; B294  +14h = 0이면 주인공을 그리지 않는다
        ld   (ix+046h),030h             ; B297  불사조 자리를 색 FFh로 채워 지운다
        ret                             ; B29B

; ---- objB09_st1_show   B29Ch  (파일 0D29Ch)
; 불사조 상태 1: 주인공은 감추고 불사조만 계속 보인다. 주인공이 불사조로 바뀐 모습이다.
objB09_st1_show:
        xor  a                          ; B29C
        ld   (g_enemyA0_f14),a          ; B29D  주인공을 감춘다
        call objB09_animate_4frames     ; B2A0
        ld   (ix+046h),0c0h             ; B2A3  위·아래 절반을 매 틱 다시 그린다
        ret                             ; B2A7

; ---- objB09_st2_leave_up   B2A8h  (파일 0D2A8h)
; 불사조 상태 2: 화면 전체를 틱마다 1픽셀 올리며 불사조를 화면 위로 내보낸다.
; 객체의 y도 1 줄여서 VRAM 안의 불사조 자리는 그대로이고 자취가 남지 않는다.
; bit7이나 bit6이 남아 있으면 그 절반이 화면 밖이라 그리지 못했다는 뜻이다.
; 알아 둘 점: obj_b_free로 가는 분기는 성립하지 않는다. 불사조는 y = FFh에서 멈춘 채 장면이 끝난다.
objB09_st2_leave_up:
        xor  a                          ; B2A8
        ld   (g_enemyA0_f14),a          ; B2A9  주인공을 감춘 채로 둔다
        bit  7,(ix+046h)                ; B2AC  위 절반이 화면 밖인지
        call nz,objB09_erase_all        ; B2B0  밖이면 불사조 자리 전체를 지운다
        bit  6,(ix+046h)                ; B2B3  아래 절반도 화면 밖인지
        jr   nz,b06_L_B2E7              ; B2B7  밖이면 더 움직이지 않는다
        ld   a,(ix+046h)                ; B2B9
        xor  0c0h                       ; B2BC  두 비트가 다 켜져 있으면 0
        jp   z,obj_b_free               ; B2BE  bit6이 0일 때만 오므로 0이 될 수 없다
        call objB09_animate_4frames     ; B2C1
        ld   (ix+046h),0c0h             ; B2C4  위·아래 절반을 다시 그린다
        ld   hl,(g_scroll_fine)         ; B2C8
        ld   de,00100h                  ; B2CB  1픽셀 (8.8)
        add  hl,de                      ; B2CE
        ld   (g_scroll_fine),hl         ; B2CF  화면이 1픽셀 올라간다
        ld   h,(ix+003h)                ; B2D2  HL = y 좌표 (8.8)
        ld   l,(ix+002h)                ; B2D5
        or   a                          ; B2D8
        sbc  hl,de                      ; B2D9  y도 1픽셀 위로
        ld   (ix+003h),h                ; B2DB
        ld   (ix+002h),l                ; B2DE
        ret                             ; B2E1

; ---- objB09_erase_all   B2E2h  (파일 0D2E2h)
; 부품 2(64x64 채우기)의 bit7을 켜서 불사조 자리를 지우게 한다.
objB09_erase_all:
        set  7,(ix+030h)                ; B2E2  +30h 부품 2의 종류. bit7 = 그리기 요청
        ret                             ; B2E6

; 아래 절반까지 화면 밖일 때. 부품 3(아래 절반 채우기)의 bit6을 켠다.
; 그리기는 bit7만 보므로 이 명령은 효과가 없다. bit7을 켜려던 실수로 보인다(추정).
b06_L_B2E7:
        set  6,(ix+038h)                ; B2E7  +38h 부품 3의 종류
        ret                             ; B2EB

; ---- objB09_animate_4frames   B2ECh  (파일 0D2ECh)
; 불사조의 날개 그림을 8틱마다 바꾼다. 표를 3, 2, 1, 0 순서로 돈다.
; 입력: IX. 출력: ix+26h, ix+2Eh(부품 0·1의 원본 x). 파괴: AF, HL.
objB09_animate_4frames:
        dec  (ix+006h)                  ; B2EC  +6 다음 그림까지의 틱
        ret  nz                         ; B2EF  아직 같은 그림
        ld   (ix+006h),008h             ; B2F0
        ld   a,(ix+048h)                ; B2F4  +48h 표의 색인
        dec  a                          ; B2F7
        jp   p,b06_L_B2FD               ; B2F8  0에서 더 줄이면 음수
        ld   a,003h                     ; B2FB  3으로 되돌린다
b06_L_B2FD:
        ld   (ix+048h),a                ; B2FD
        ld   hl,tbl_objB09_pattern      ; B300  원본 x의 표
        call read_word_table_hl         ; B303
        ld   (ix+026h),h                ; B306  +26h 부품 0(위 절반)의 원본 x
        ld   (ix+02eh),l                ; B309  +2Eh 부품 1(아래 절반)의 원본 x
        ret                             ; B30C

; ---- tbl_objB09_pattern   B30Dh-B314h  (파일 0D30Dh, 8바이트)
; 불사조 그림의 원본 x 표. 워드의 두 바이트가 위·아래 절반의 x이며 값이 같다.
; 그림 3장(0, 40h, 80h)을 가운데 그림을 거쳐 오가게 한다.
tbl_objB09_pattern:
        dw 0000h                        ; B30D  첫째 그림
        dw 4040h                        ; B30F  둘째 그림
        dw 8080h                        ; B311  셋째 그림
        dw 4040h                        ; B313  둘째 그림

; ---- objB_init_09   B315h  (파일 0D315h)
; 객체 B 종류 9(불사조)의 초기화. 위치를 정하고 부품 4개를 붙인다.
; 호출: 뱅크 1의 생성 표 737Eh(ending_flight_spawn_objB09가 만들 때). 입력: IX = 객체.
objB_init_09:
        call obj_b_init_slot            ; B315  객체 칸을 지우고 종류를 쓴다
        ld   (ix+005h),060h             ; B318  +5 x (부품의 왼쪽 끝)
        ld   (ix+003h),060h             ; B31C  +3 y (부품의 아래쪽 끝)
        ld   (ix+006h),001h             ; B320  +6 첫 갱신에서 바로 그림을 정하게
        ld   de,objB09_part_rec_0       ; B324  부품 0: 그림 위 절반
        call obj_b_load_part            ; B327
        ld   de,objB09_part_rec_1       ; B32A  부품 1: 그림 아래 절반
        call obj_b_load_next_part       ; B32D
        ld   de,objB09_part_rec_2       ; B330  부품 2: 전체 지우기
        call obj_b_load_next_part       ; B333
        ld   de,objB09_part_rec_3       ; B336  부품 3: 아래 절반 지우기
        call obj_b_load_next_part       ; B339
        jp   obj_b_list_terminate       ; B33C  부품 목록의 끝

; ---- objB09_part_rec_0   B33Fh-B345h  (파일 0D33Fh, 7바이트)
; 불사조 부품 0: 그림의 위 절반. {종류, dy, dx, 높이, 폭, 원본 y, 원본 x}.
; 종류 03h = 페이지 1에서 복사. 원본 x는 objB09_animate_4frames가 바꾼다.
objB09_part_rec_0:
        db 03h,0C0h,00h,20h,40h,90h,00h         ; B33F  dy=-40h, 높이 20h, 폭 40h, 원본 y=90h

; ---- objB09_part_rec_1   B346h-B34Ch  (파일 0D346h, 7바이트)
; 불사조 부품 1: 그림의 아래 절반. 형식은 부품 0과 같다.
; obj_b_load_next_part가 8바이트를 복사하므로 다음 기록의 첫 바이트까지 +2Fh에 들어간다.
objB09_part_rec_1:
        db 03h,0E0h,00h,20h,40h,0B0h,00h        ; B346  dy=-20h, 높이 20h, 폭 40h, 원본 y=B0h

; ---- objB09_part_rec_2   B34Dh-B353h  (파일 0D34Dh, 7바이트)
; 불사조 부품 2: 그림 자리 전체를 색 FFh로 채워 지운다. {0Bh, dy, dx, 높이, 폭, 미사용, 색}.
objB09_part_rec_2:
        db 0Bh,0C0h,00h,40h,40h,00h,0FFh        ; B34D  dy=-40h, 높이 40h, 폭 40h, 색 FFh

; ---- objB09_part_rec_3   B354h-B35Ah  (파일 0D354h, 7바이트)
; 불사조 부품 3: 그림의 아래 절반을 색 FFh로 채워 지운다. 형식은 부품 2와 같다.
; 8바이트를 복사하므로 마지막 바이트는 바로 뒤 코드 B35Bh의 첫 바이트(CDh)다.
objB09_part_rec_3:
        db 0Bh,0E0h,00h,20h,40h,00h,0FFh        ; B354  dy=-20h, 높이 20h, 폭 40h, 색 FFh

; ---- ending_spawn_sparkles   B35Bh  (파일 0D35Bh)
; 둘째 장면의 반짝이는 별(객체 A 타입 33h) 10개를 만든다. 먼저 이전 장면의 객체를 모두 지운다.
; 호출: ending_st4_setup_scene2. 파괴: AF, BC, DE, HL, IX.
ending_spawn_sparkles:
        call spawn_state_clear          ; B35B  객체 B(불사조)와 아이템을 비운다
        call enemyA_array_clear         ; B35E  객체 A를 비운다
        ld   b,00ah                     ; B361  객체 A의 칸 수와 같은 10개
        ld   c,033h                     ; B363  타입 33h
        ld   hl,tbl_ending_twinkle_init ; B365  별의 위치표
b06_L_B368:
        ld   e,(hl)                     ; B368  E = 놓을 y
        inc  hl                         ; B369
        ld   d,(hl)                     ; B36A  D = 놓을 x
        inc  hl                         ; B36B
        push bc                         ; B36C
        push hl                         ; B36D
        call object_a_alloc             ; B36E
        pop  hl                         ; B371
        pop  bc                         ; B372
        djnz b06_L_B368                 ; B373
        ret                             ; B375

; ---- tbl_ending_twinkle_init   B376h-B389h  (파일 0D376h, 20바이트)
; 둘째 장면의 별 10개의 위치. {y, x} 2바이트씩.
tbl_ending_twinkle_init:
        db 60h,20h,40h,28h              ; B376
        db 20h,30h,70h,34h              ; B37A
        db 10h,50h,20h,70h              ; B37E
        db 10h,0A0h,30h,0C8h            ; B382
        db 50h,0D8h,78h,0D0h            ; B386

; ---- objA_init_33   B38Ah  (파일 0D38Ah)
; 객체 A 타입 33h의 초기화. 움직이지 않게 하고 모양 54h를 정한다.
objA_init_33:
        ld   (ix+006h),000h             ; B38A  +6 = 0: 이동하지 않음
        ld   (ix+010h),054h             ; B38E  +10h 모양 번호

; 별이 저마다 다르게 반짝이도록 색 변화의 위상을 난수와 좌표로 정한다. 타입 32h도 함께 쓴다.
b06_L_B392:
        call rnd                        ; B392
        add  a,(ix+003h)                ; B395  y를 더한다
        adc  a,(ix+005h)                ; B398  x와 올림을 더한다
        ld   (ix+060h),a                ; B39B  +60h 색 변화 카운터
        ret                             ; B39E

; ---- objA_upd_33   B39Fh  (파일 0D39Fh)
; 객체 A 타입 33h(둘째 장면의 별)의 갱신. 8틱마다 색만 바꾼다.
; 호출: 뱅크 1의 객체 A 갱신 표(뱅크 6이 매핑된 엔딩에서만).
objA_upd_33:
        ld   b,008h                     ; B39F  위상의 bit3으로 8틱씩 번갈아
        ld   de,tbl_objA33_colors       ; B3A1  한쪽 8틱에 쓸 색, 나머지는 기본 색
        jp   anim_colors                ; B3A4

; ---- tbl_objA33_colors   B3A7h-B3A7h  (파일 0D3A7h, 1바이트)
; 둘째 장면 별의 점멸 색(스프라이트 1장).
tbl_objA33_colors:
        db 0Fh                          ; B3A7  색 15

; ---- password_screen   B3A8h  (파일 0D3A8h)
; 암호 화면의 한 틱. g_password_step에 맞는 처리로 간다.
; 0 = 창을 열고 현재 암호 표시, 1 = HOME 키나 버튼 A 대기, 2 = 입력, 3 = 검사, 4 = 창 닫기, 5 = 끝.
; 아래로 이어지는 부분이 단계 0이다. 단계가 5가 되면 호출한 쪽이 다음 게임 상태로 넘긴다.
; 호출: 뱅크 0(45A7h, 뱅크 6이 매핑된 상태). 파괴: AF, BC, DE, HL과 보조 레지스터.
password_screen:
        ld   a,(g_password_step)        ; B3A8
        dec  a                          ; B3AB
        jr   z,b06_L_B40F               ; B3AC  단계 1: 키 대기
        dec  a                          ; B3AE
        jp   z,b06_L_B78C               ; B3AF  단계 2: 한 줄 입력
        dec  a                          ; B3B2
        jp   z,password_check           ; B3B3  단계 3: 키워드와 암호 검사
        dec  a                          ; B3B6
        jp   z,b06_L_BA36               ; B3B7  단계 4: 창 닫기
        jp   p,b06_L_BA4A               ; B3BA  단계 5 이상: 할 일 없음. 단계 0은 음수라 통과
        ld   hl,01720h                  ; B3BD  창 자리 x=17h, y=20h
        ld   a,0cch                     ; B3C0  테두리 색 (바이트에 2픽셀)
        ld   bc,0d040h                  ; B3C2  창 크기 폭 D0h, 높이 40h
        call popup_window_open          ; B3C5  아래 화면을 페이지 1에 보관하고 채운다
        ld   a,0ffh                     ; B3C8  창 안쪽 색
        ld   hl,01923h                  ; B3CA  테두리를 3픽셀 남긴 안쪽
        ld   bc,0ca3ah                  ; B3CD  폭 CAh, 높이 3Ah
        call fill_rect_scrolled         ; B3D0
        ld   hl,text_b06_B3EC           ; B3D3  제목 「PASSWORD」
        call draw_text_list_scrolled    ; B3D6
        ld   hl,text_b06_B3F7           ; B3D9  안내 「ENTRY>PUSH HOME KEY」
        call draw_text_list_scrolled    ; B3DC
        call password_show_current_code ; B3DF  현재 진행 상황의 암호
        ld   a,049h                     ; B3E2  암호 화면의 사운드 49h
        call sound_request_filtered     ; B3E4

; 암호 화면의 단계를 1 올린다. 단계 0~4가 함께 쓴다.
b06_L_B3E7:
        ld   hl,g_password_step         ; B3E7
        inc  (hl)                       ; B3EA
        ret                             ; B3EB

; ---- text_b06_B3EC   B3ECh-B3F6h  (파일 0D3ECh, 11바이트)
; 암호 창의 제목 「PASSWORD」. 형식: x, y, 글자들, FFh.
text_b06_B3EC:
        db 50h,28h                      ; B3EC  x=50h, y=28h
        db 50h,41h,53h,53h,57h,4Fh,52h,44h      ; B3EE
        db 0FFh                         ; B3F6  끝

; ---- text_b06_B3F7   B3F7h-B40Eh  (파일 0D3F7h, 24바이트)
; 암호 창의 안내 「ENTRY>PUSH HOME KEY」(HOME 키를 누르면 입력). 0은 8x8을 색 FFh로 채우는 빈칸.
; 좌표를 뺀 text_b06_B3F9부터는 21칸이며, 암호 21글자를 지울 때 길이를 맞추는 데도 쓴다.
text_b06_B3F7:
        db 38h,48h                      ; B3F7  x=38h, y=48h
text_b06_B3F9:
        db 45h,4Eh,54h,52h,59h,3Eh,50h,55h,53h,48h,00h,48h,4Fh,4Dh,45h,00h          ; B3F9  글자 19칸과 빈칸 2칸
        db 4Bh,45h,59h,00h,00h          ; B409
        db 0FFh                         ; B40E  끝

; 암호 화면 단계 1: HOME 키면 입력 단계로, 버튼 A면 창 닫기로 간다.
b06_L_B40F:
        ld   a,008h                     ; B40F  키보드 행 8
        call SNSMAT                     ; B411
        bit  1,a                        ; B414  bit1 = HOME. 눌리면 0
        jr   z,b06_L_B42B               ; B416  HOME이 눌림
        ld   a,(g_input_pressed)        ; B418
        and  010h                       ; B41B  버튼 A (스페이스 등)
        ret  z                          ; B41D  아무것도 안 눌림
        ld   a,05bh                     ; B41E  페이드아웃 뒤에 재생할 사운드
        ld   (g_snd_fade_next_id),a     ; B420
        ld   a,004h                     ; B423  단계 4: 창 닫기
        ld   (g_password_step),a        ; B425
        jp   b06_L_BA36                 ; B428  같은 틱에 바로 닫기를 시도한다

; 안내 글과 표시한 암호를 지우고 단계 2(입력)로 간다.
b06_L_B42B:
        ld   hl,text_b06_B3F7           ; B42B  안내 글 자리를 빈칸으로 덮는다
        call erase_text_list_scrolled   ; B42E
        ld   de,03038h                  ; B431  암호를 표시한 자리 x=30h, y=38h
        ld   c,000h                     ; B434  글자 코드를 모두 0으로 만드는 마스크 = 지우기
        ld   hl,text_b06_B3F9           ; B436  21칸 길이를 맞추는 데만 쓴다
        call draw_text_run_scrolled     ; B439
        jr   b06_L_B3E7                 ; B43C

; ---- password_show_current_code   B43Eh  (파일 0D43Eh)
; 현재 진행 상황을 암호 21글자로 만들어 표시하고 입력 버퍼를 준비한다.
; 순서: 값 21개 만들기, 첫 값을 열쇠로 XOR, 글자로 바꾸기, 그리기. 호출: password_screen 단계 0.
password_show_current_code:
        call password_encode            ; B43E  값 21개를 g_password_out에
        ld   hl,g_password_out          ; B441
        call password_xor               ; B444  첫 값을 뺀 20개를 뒤섞는다
        ld   hl,g_password_out          ; B447
        call password_values_to_chars   ; B44A  0~31을 글자로 바꾼다
        ld   hl,g_password_print_pos    ; B44D  좌표 2바이트부터가 글 목록 형식이다
        call draw_text_list_scrolled    ; B450
        call password_init_input_buffer ; B453  이어질 입력 단계 준비
        ret                             ; B456

; ---- password_init_input_buffer   B457h  (파일 0D457h)
; 암호 입력 버퍼 80h바이트를 FFh로 채우고, 표시 좌표와 커서를 처음으로 돌린다.
; 파괴: BC, DE, HL.
password_init_input_buffer:
        ld   hl,04830h                  ; B457  입력한 글자를 표시할 자리 x=30h, y=48h
        ld   (g_password_input_pos),hl  ; B45A
        ld   hl,g_password_input        ; B45D
        ld   (g_password_cursor),hl     ; B460  커서를 첫 글자로
        ld   de,0e983h                  ; B463  버퍼의 둘째 바이트 (g_password_input + 1)
        ld   bc,0007fh                  ; B466  80h - 1바이트
        ld   (hl),0ffh                  ; B469  FFh = 글자 없음, 글 목록의 끝
        ldir                            ; B46B
        ret                             ; B46D

; ---- password_xor   B46Eh  (파일 0D46Eh)
; 값 배열을 ROM 바이트로 XOR한다. 첫 값(소금값)이 열쇠의 시작 위치를 정하고 자신은 바뀌지 않는다.
; 입력: HL = 값 배열(FFh로 끝남). 열쇠: 뱅크 0의 5000h + 첫 값부터 차례로. 결과는 5비트.
; 같은 계산을 두 번 하면 원래 값이 되므로 만들 때와 풀 때 함께 쓴다. 파괴: AF, DE, HL.
password_xor:
        ld   a,(hl)                     ; B46E  소금값 0~31
        ld   e,a                        ; B46F
        ex   de,hl                      ; B470  DE = 값 배열
        ld   h,050h                     ; B471  HL = 5000h + 소금값
        inc  de                         ; B473  소금값은 건너뛴다
b06_L_B474:
        ld   a,(de)                     ; B474
        cp   0ffh                       ; B475  배열의 끝인지
        ret  z                          ; B477
        xor  (hl)                       ; B478  ROM 바이트와 XOR
        and  01fh                       ; B479  5비트만 남긴다
        ld   (de),a                     ; B47B
        inc  de                         ; B47C
        inc  hl                         ; B47D
        jr   b06_L_B474                 ; B47E

; ---- password_put_value_and_xor   B480h  (파일 0D480h)
; 암호 값 하나를 기록하고 검사용 XOR에 더한다.
; 입력: A = 값, BC = 쓸 자리, D = 지금까지의 XOR. 출력: BC + 1, D 갱신. 파괴: AF.
; 31보다 큰 값은 31로 자른다. 호출: password_encode.
password_put_value_and_xor:
        cp   01fh                       ; B480  5비트에 들어가는지
        jr   c,b06_L_B486               ; B482
        ld   a,01fh                     ; B484  넘치면 31
b06_L_B486:
        ld   (bc),a                     ; B486
        inc  bc                         ; B487
        xor  d                          ; B488  자른 뒤의 값으로 검사값 계산
        ld   d,a                        ; B489
        ret                             ; B48A

; ---- password_encode   B48Bh  (파일 0D48Bh)
; 현재 진행 상황을 5비트 값 21개로 만들어 g_password_out에 쓴다. 끝은 FFh.
; 0 소금값, 1 지역, 2·3 스크롤 위치, 4 잔기, 5·6 플레이어 x·y, 7 속도와 여섯째 영목 등,
; 8·9 영목(보스 구역·문 2), 10 사격 단계와 이동권, 11 영목(문 3), 12 구입용 자원, 13 장비 유지,
; 14 지역 지도 횟수, 15 스테이지 지도, 16 좌표 검사값, 17 마음의 구슬, 18 무기, 19 랭크, 20 XOR.
; 출력: g_password_print_pos, g_password_out. 호출: password_show_current_code.
password_encode:
        call player_set_restart_after_death; B48B  마지막 안전 위치로 재시작 기록을 만든다
        ld   d,000h                     ; B48E  검사용 XOR의 시작값
        ld   bc,03830h                  ; B490  표시 좌표 x=30h, y=38h
        ld   (g_password_print_pos),bc  ; B493
        ld   bc,g_password_out          ; B497  BC = 값을 쓸 자리
        ld   a,r                        ; B49A  값 0: 소금값. R 레지스터를 난수로 쓴다
        rrca                            ; B49C
        rrca                            ; B49D
        and  01fh                       ; B49E  5비트
        call password_put_value_and_xor ; B4A0  31 이하이므로 그대로 들어간다
        ld   a,(g_restart_area)         ; B4A3  값 1: 재시작 지역
        call password_put_value_and_xor ; B4A6
        ld   a,(g_column)               ; B4A9  보스 구역(3)인지
        cp   003h                       ; B4AC
        ld   a,(g_restart_pos)          ; B4AE  스크롤 위치의 하위 바이트 (플래그는 그대로)
        jr   nz,b06_L_B4B5              ; B4B1
        ld   a,01fh                     ; B4B3  보스 구역은 항상 1Fh
b06_L_B4B5:
        ld   h,a                        ; B4B5
        and  00fh                       ; B4B6  값 2: 스크롤 위치의 하위 4비트
        call password_put_value_and_xor ; B4B8  하위 4비트를 기록
        ld   a,h                        ; B4BB  상위 4비트를 내린다
        rrca                            ; B4BC
        rrca                            ; B4BD
        rrca                            ; B4BE
        rrca                            ; B4BF
        and  00fh                       ; B4C0
        call password_put_value_and_xor ; B4C2  값 3: 스크롤 위치의 상위 4비트
        ld   a,(g_rest_bcd)             ; B4C5  값 4: 잔기, BCD를 이진수로
        ld   l,a                        ; B4C8
        and  00fh                       ; B4C9  일의 자리
        ld   h,a                        ; B4CB
        xor  l                          ; B4CC  십의 자리만 남긴다
        rrca                            ; B4CD
        rrca                            ; B4CE
        rrca                            ; B4CF
        rrca                            ; B4D0  A = 십의 자리 숫자
        add  a,a                        ; B4D1  십의 자리 x 2
        ld   l,a                        ; B4D2
        add  a,a                        ; B4D3
        add  a,a                        ; B4D4  십의 자리 x 8
        add  a,l                        ; B4D5  8배 + 2배 = 10배
        add  a,h                        ; B4D6  일의 자리를 더한다
        call password_put_value_and_xor ; B4D7  32 이상은 31로 잘린다
        ld   a,(g_restart_x)            ; B4DA  값 5: 재시작 x
        rrca                            ; B4DD  8픽셀 단위로 줄인다
        rrca                            ; B4DE
        rrca                            ; B4DF
        and  01fh                       ; B4E0
        call password_put_value_and_xor ; B4E2
        ld   a,(g_restart_y)            ; B4E5  값 6: 재시작 y
        rrca                            ; B4E8  8픽셀 단위로 줄인다
        rrca                            ; B4E9
        rrca                            ; B4EA
        and  01fh                       ; B4EB
        call password_put_value_and_xor ; B4ED
        ld   a,(g_item_boss_door_keys_6); B4F0  값 7 bit3: 보스 구역 입구의 여섯째 영목
        and  001h                       ; B4F3
        rlca                            ; B4F5
        ld   l,a                        ; B4F6
        ld   a,(g_item_door2_keys_6)    ; B4F7  값 7 bit2: 문 2의 여섯째 영목
        and  001h                       ; B4FA
        or   l                          ; B4FC
        rlca                            ; B4FD  두 비트를 bit3·2 자리로
        rlca                            ; B4FE
        ld   l,a                        ; B4FF
        ld   a,(g_area_map_bits)        ; B500  값 7 bit4: 스테이지 6의 지역 지도
        and  020h                       ; B503  bit5 = 여섯째 스테이지
        rrca                            ; B505  bit5를 bit4 자리로
        or   l                          ; B506
        ld   l,a                        ; B507
        ld   a,(g_item_speed_lv)        ; B508  값 7 bit1·0: 이동 속도 단계
        and  003h                       ; B50B
        or   l                          ; B50D
        call password_put_value_and_xor ; B50E
        ld   hl,g_item_boss_door_keys   ; B511  값 8: 보스 구역 입구의 영목 1~5
        call password_pack5             ; B514  4바이트 간격 칸 5개의 bit0을 모은다
        call password_put_value_and_xor ; B517
        ld   hl,g_item_door2_keys       ; B51A  값 9: 문 2의 영목 1~5
        call password_pack5             ; B51D
        call password_put_value_and_xor ; B520
        ld   a,(g_warp_tickets)         ; B523  값 10 bit3: 스테이지 이동권 (수는 버리고 있는지만)
        or   a                          ; B526
        ld   l,000h                     ; B527
        jr   z,b06_L_B52D               ; B529  이동권 없음
        ld   l,010h                     ; B52B  아래에서 한 칸 내려가 bit3이 된다
b06_L_B52D:
        ld   a,(g_stage_map_bits)       ; B52D  값 10 bit4: 스테이지 6의 스테이지 지도
        and  020h                       ; B530  bit5 = 여섯째 스테이지
        or   l                          ; B532
        rrca                            ; B533  bit5·4를 bit4·3으로
        ld   l,a                        ; B534
        ld   a,(g_shot_power)           ; B535  값 10 bit2~0: 사격 단계
        and  007h                       ; B538
        or   l                          ; B53A
        call password_put_value_and_xor ; B53B  값 10을 기록
        ld   hl,g_item_door3_keys       ; B53E  값 11: 문 3의 영목 1~5
        call password_pack5             ; B541
        call password_put_value_and_xor ; B544
        ld   a,(g_powerup_currency)     ; B547  값 12: 구입용 자원을 4로 나눈 값
        rrca                            ; B54A
        rrca                            ; B54B
        and  03fh                       ; B54C  여섯 비트지만 32 이상은 31로 잘린다
        call password_put_value_and_xor ; B54E
        ld   a,(g_keep_equip_stock)     ; B551  값 13: 장비를 지키는 횟수
        call password_put_value_and_xor ; B554
        ld   a,(g_area_map_uses)        ; B557  값 14: 지역 지도 사용 횟수
        and  01fh                       ; B55A
        call password_put_value_and_xor ; B55C
        ld   a,(g_stage_map_bits)       ; B55F  값 15: 스테이지 1~5의 스테이지 지도
        and  01fh                       ; B562
        call password_put_value_and_xor ; B564
        ld   a,(0e907h)                 ; B567  값 16: 이미 쓴 값 5 (재시작 x)
        ld   h,a                        ; B56A
        ld   a,(0e908h)                 ; B56B  값 6 (재시작 y)
        add  a,h                        ; B56E  두 좌표의 합을 검사값으로
        and  01fh                       ; B56F
        call password_put_value_and_xor ; B571
        ld   hl,g_item_hearts           ; B574  값 17: 마음의 구슬 5개
        call password_pack5             ; B577
        call password_put_value_and_xor ; B57A
        ld   a,(g_weapon)               ; B57D  값 18: 장비한 무기
        call password_put_value_and_xor ; B580
        ld   a,(g_rank)                 ; B583  값 19: 난이도 랭크
        call password_put_value_and_xor ; B586
        ld   a,d                        ; B589  값 20: 앞 20개 값의 XOR
        and  01fh                       ; B58A
        call password_put_value_and_xor ; B58C
        ld   a,0ffh                     ; B58F  끝 표시
        ld   (bc),a                     ; B591
        ret                             ; B592  값 21개와 끝 표시가 완성됨

; ---- password_char_swap_dec   B593h  (파일 0D593h)
; 입력한 암호 글자를 값으로 바꾸기 전에 바꿔 읽는다: 'Z' → '0', 'Y' → 'O'.
; 입력/출력: A = 글자. 파괴: F. 호출: password_chars_to_values.
; 화면의 암호는 0과 O 대신 Z와 Y로 나온다(password_char_swap_enc). 그래서 0과 Z, O와 Y는 같은 글자로 통한다.
password_char_swap_dec:
        cp   05ah                       ; B593  'Z'인가
        jr   nz,b06_L_B599              ; B595
        ld   a,030h                     ; B597  'Z'는 숫자 '0'(값 0)
b06_L_B599:
        cp   059h                       ; B599  'Y'인가
        ret  nz                         ; B59B  다른 글자는 그대로
        ld   a,04fh                     ; B59C  'Y'는 글자 'O'(값 24)
        ret                             ; B59E

; ---- password_char_swap_enc   B59Fh  (파일 0D59Fh)
; 표시할 암호 글자에서 헷갈리는 두 글자를 바꾼다: '0' → 'Z', 'O' → 'Y'.
; 입력/출력: A = 글자. 파괴: F. 호출: password_values_to_chars.
password_char_swap_enc:
        cp   030h                       ; B59F  숫자 '0'인가
        jr   nz,b06_L_B5A5              ; B5A1
        ld   a,05ah                     ; B5A3  '0' 대신 'Z'
b06_L_B5A5:
        cp   04fh                       ; B5A5  글자 'O'인가
        ret  nz                         ; B5A7  다른 글자는 그대로
        ld   a,059h                     ; B5A8  'O' 대신 'Y'
        ret                             ; B5AA

; ---- char_to_upper   B5ABh  (파일 0D5ABh)
; A가 'a'~'z'이면 대문자로 바꾼다. 그 밖의 값은 그대로 둔다.
; 입력/출력: A = 문자. 파괴: F. 호출: 암호 입력(B79Fh).
char_to_upper:
        cp   061h                       ; B5AB  'a'보다 작은가
        ret  c                          ; B5AD  소문자가 아님
        cp   07bh                       ; B5AE  'z' 다음 코드
        ret  nc                         ; B5B0  소문자가 아님
        sub  020h                       ; B5B1  소문자와 대문자의 차이 20h
        ret                             ; B5B3

; ---- password_pack5   B5B4h  (파일 0D5B4h)
; 4바이트 간격으로 놓인 아이템 칸 5개의 bit0을 모아 5비트 값으로 만든다. 첫 칸이 bit4가 된다.
; 입력: HL = 첫 칸. 출력: A = 0~1Fh. 파괴: F와 대체 레지스터 BC, E, HL.
; 호출: password_encode. exx로 BC(출력 위치)와 D(검사용 누적값)를 보존한다.
password_pack5:
        push hl                         ; B5B4
        exx                             ; B5B5  대체 레지스터로 작업. HL만 스택으로 넘긴다
        pop  hl                         ; B5B6
        ld   e,000h                     ; B5B7  E에 비트를 모은다
        ld   bc,00004h                  ; B5B9  아이템 칸의 간격 = 4바이트
        ld   a,(hl)                     ; B5BC  첫째 칸
        rra                             ; B5BD  보유 표시 bit0을 carry로
        rl   e                          ; B5BE  E의 아래쪽으로 밀어 넣음
        add  hl,bc                      ; B5C0
        ld   a,(hl)                     ; B5C1  둘째 칸
        rra                             ; B5C2
        rl   e                          ; B5C3  bit3이 될 비트
        add  hl,bc                      ; B5C5
        ld   a,(hl)                     ; B5C6  셋째 칸
        rra                             ; B5C7
        rl   e                          ; B5C8  bit2가 될 비트
        add  hl,bc                      ; B5CA
        ld   a,(hl)                     ; B5CB  넷째 칸
        rra                             ; B5CC
        rl   e                          ; B5CD  bit1이 될 비트
        add  hl,bc                      ; B5CF
        ld   a,(hl)                     ; B5D0  다섯째 칸
        rra                             ; B5D1
        rl   e                          ; B5D2  bit0이 될 비트
        ld   a,e                        ; B5D4
        and  01fh                       ; B5D5  5비트만 남김
        exx                             ; B5D7  원래 레지스터로 복귀
        ret                             ; B5D8

; ---- password_unpack5   B5D9h  (파일 0D5D9h)
; password_pack5의 반대. 5비트 값을 4바이트 간격의 칸 5개에 한 비트씩 나눠 넣는다. bit4가 첫 칸.
; 입력: A = 값, HL = 첫 칸(미리 0이어야 0 또는 1이 된다). 파괴: AF와 대체 레지스터 BC, HL.
; 호출: password_decode_fields. 칸의 옛 값을 왼쪽으로 밀고 bit0에 넣는 방식이다.
password_unpack5:
        push hl                         ; B5D9
        exx                             ; B5DA  대체 레지스터로 작업. HL만 스택으로 넘긴다
        pop  hl                         ; B5DB
        ld   bc,00004h                  ; B5DC  아이템 칸의 간격
        rlca                            ; B5DF  세 번 돌려 bit4를 bit7로 옮긴다
        rlca                            ; B5E0
        rlca                            ; B5E1
        rl   a                          ; B5E2  값의 bit4를 carry로
        rl   (hl)                       ; B5E4  첫째 칸의 bit0으로
        add  hl,bc                      ; B5E6
        rl   a                          ; B5E7  값의 bit3
        rl   (hl)                       ; B5E9  둘째 칸
        add  hl,bc                      ; B5EB
        rl   a                          ; B5EC  값의 bit2
        rl   (hl)                       ; B5EE  셋째 칸
        add  hl,bc                      ; B5F0
        rl   a                          ; B5F1  값의 bit1
        rl   (hl)                       ; B5F3  넷째 칸
        add  hl,bc                      ; B5F5
        rl   a                          ; B5F6  값의 bit0
        rl   (hl)                       ; B5F8  다섯째 칸
        and  01fh                       ; B5FA  이 결과를 쓰는 호출자는 없음
        exx                             ; B5FC  원래 레지스터로 복귀
        ret                             ; B5FD

; ---- password_decode_fields   B5FEh  (파일 0D5FEh)
; 해독된 암호 값(E982h부터, 한 글자에 5비트)을 풀어 게임 상태에 넣는다.
; 입력: g_password_input에 XOR을 푼 값들. 첫 값(E982h)은 XOR 열쇠라서 건너뛴다. 값 0 = 열쇠로 센다.
; 값: 1 지역, 2·3 스크롤 위치 하위/상위 4비트, 4 잔기, 5 X/8, 6 Y/8, 7~11 플래그 묶음, 12 자원/4, 13 장비 유지,
; 14 지역 지도 횟수, 15 스테이지 지도 비트, 16 검사값, 17 마음의 구슬, 18 무기, 19 랭크, 20 전체 XOR 검사값.
; 값 5와 6의 합이 값 16과 다르면 아무것도 넣지 않고 돌아간다. 성공은 g_restart_flag = 80h로만 알린다.
; 지역, 무기, 랭크의 범위는 확인하지 않는다. 호출: password_check. 만드는 쪽은 password_encode.
password_decode_fields:
        ld   bc,0e983h                  ; B5FE  값 1부터. BC = 읽을 위치
        ld   a,(bc)                     ; B601  값 1: 재시작 지역
        inc  bc                         ; B602
        ld   (0ec0ah),a                 ; B603  EC00h~EC14h에 풀어 두고 검사한 뒤 반영
        ld   a,(bc)                     ; B606  값 2: 스크롤 위치의 하위 4비트
        inc  bc                         ; B607
        ld   h,a                        ; B608
        ld   a,(bc)                     ; B609  값 3: 스크롤 위치의 상위 4비트
        inc  bc                         ; B60A
        add  a,a                        ; B60B  네 번 두 배 = 상위 4비트 자리로
        add  a,a                        ; B60C
        add  a,a                        ; B60D
        add  a,a                        ; B60E
        or   h                          ; B60F  두 니블을 합침
        ld   l,a                        ; B610
        ld   h,000h                     ; B611  상위 바이트는 항상 0
        ld   (0ec10h),hl                ; B613  재시작 스크롤 위치
        ld   a,(bc)                     ; B616  값 4: 잔기 (이진 0~31)
        inc  bc                         ; B617
        ld   (0ec12h),a                 ; B618
        ld   a,(bc)                     ; B61B  값 5: 재시작 X / 8
        add  a,a                        ; B61C  세 번 두 배 = 픽셀로
        add  a,a                        ; B61D
        add  a,a                        ; B61E
        inc  bc                         ; B61F
        ld   (0ec13h),a                 ; B620  재시작 X
        ld   a,(bc)                     ; B623  값 6: 재시작 Y / 8
        add  a,a                        ; B624  세 번 두 배 = 픽셀로
        add  a,a                        ; B625
        add  a,a                        ; B626
        inc  bc                         ; B627
        ld   (0ec14h),a                 ; B628  재시작 Y
        ld   a,(bc)                     ; B62B  값 7: bit0-1 속도, bit2 아이템 1Bh, bit3 아이템 15h, bit4 지역 지도
        inc  bc                         ; B62C
        ld   (g_password_values),a      ; B62D
        ld   a,(bc)                     ; B630  값 8: 아이템 10h~14h (보스 구역 입구의 영목)
        inc  bc                         ; B631
        ld   (0ec01h),a                 ; B632
        ld   a,(bc)                     ; B635  값 9: 아이템 16h~1Ah (종류 2 문의 영목)
        inc  bc                         ; B636
        ld   (0ec02h),a                 ; B637
        ld   a,(bc)                     ; B63A  값 10: bit0-2 사격 단계, bit3 이동권, bit4 스테이지 지도 bit5
        inc  bc                         ; B63B
        ld   (0ec03h),a                 ; B63C
        ld   a,(bc)                     ; B63F  값 11: 아이템 1Ch~20h (보스가 주는 영목)
        inc  bc                         ; B640
        ld   (0ec04h),a                 ; B641
        ld   a,(bc)                     ; B644  값 12: 무기 구입용 자원 / 4
        inc  bc                         ; B645
        ld   (0ec05h),a                 ; B646
        ld   a,(bc)                     ; B649  값 13: 장비 유지 횟수
        inc  bc                         ; B64A
        ld   (0ec06h),a                 ; B64B
        ld   a,(bc)                     ; B64E  값 14: 지역 지도 횟수
        inc  bc                         ; B64F
        ld   (0ec07h),a                 ; B650
        ld   a,(bc)                     ; B653  값 15: 스테이지 지도 비트 0~4
        inc  bc                         ; B654
        ld   (0ec08h),a                 ; B655
        ld   a,(0e987h)                 ; B658  값 5 (X / 8)
        ld   h,a                        ; B65B
        ld   a,(0e988h)                 ; B65C  값 6 (Y / 8)
        add  a,h                        ; B65F  두 값의 합의 하위 5비트가 검사값
        and  01fh                       ; B660
        ld   h,a                        ; B662
        ld   a,(bc)                     ; B663  값 16: 암호에 든 검사값
        inc  bc                         ; B664
        sub  h                          ; B665
        ret  nz                         ; B666  다르면 실패. g_restart_flag를 건드리지 않음

; 값 5+6 검사를 통과한 뒤. 아이템 칸을 모두 비우고 풀어 둔 값을 게임 변수에 넣는다.
        push hl                         ; B667
        push de                         ; B668
        push bc                         ; B669
        ld   hl,g_item_speed_lv         ; B66A  아이템 보유 칸 전체
        ld   bc,000afh                  ; B66D  C850h~C8FFh의 B0h바이트를 0으로
        call mem_clear_bc_plus_1        ; B670
        pop  bc                         ; B673
        pop  de                         ; B674
        pop  hl                         ; B675
        ld   a,(bc)                     ; B676  값 17: 마음의 구슬 5개
        inc  bc                         ; B677
        ld   (0ec09h),a                 ; B678
        ld   a,(bc)                     ; B67B  값 18: 장비한 무기 (범위 검사 없음)
        inc  bc                         ; B67C
        ld   (g_weapon),a               ; B67D
        ld   a,(bc)                     ; B680  값 19: 난이도 랭크 (범위 검사 없음)
        ld   (g_rank),a                 ; B681
        ld   a,(0ec0ah)                 ; B684
        ld   (g_restart_area),a         ; B687  암호로 받은 지역에서 재시작
        ld   hl,(0ec10h)                ; B68A
        ld   (g_restart_pos),hl         ; B68D  재시작할 스크롤 위치
        ld   a,(0ec12h)                 ; B690  잔기는 이진값으로 들어 있음
        ld   l,a                        ; B693
        ld   h,000h                     ; B694
        call bin16_to_bcd               ; B696  BCD로 되돌림. E = 하위 두 자리
        ld   a,e                        ; B699
        ld   (g_rest_bcd),a             ; B69A  남은 수
        ld   a,(0ec13h)                 ; B69D
        ld   (g_restart_x),a            ; B6A0  재시작 X
        ld   a,(0ec14h)                 ; B6A3
        ld   (g_restart_y),a            ; B6A6  재시작 Y
        ld   a,(g_password_values)      ; B6A9
        and  003h                       ; B6AC  bit0-1 = 이동 속도 단계
        ld   (g_item_speed_lv),a        ; B6AE
        ld   a,(0ec03h)                 ; B6B1
        and  007h                       ; B6B4  bit0-2 = 사격 단계
        ld   (g_shot_power),a           ; B6B6
        ld   a,(0ec05h)                 ; B6B9  자원은 4로 나눈 값 (한 글자라서 최대 31)
        add  a,a                        ; B6BC  네 배로 되돌림. 나머지 1~3은 잃는다
        add  a,a                        ; B6BD
        ld   (g_powerup_currency),a     ; B6BE  최대 124
        ld   a,(0ec06h)                 ; B6C1
        ld   (g_keep_equip_stock),a     ; B6C4  장비 유지 횟수
        ld   a,(0ec07h)                 ; B6C7
        ld   (g_area_map_uses),a        ; B6CA  지역 지도 횟수만 복원. g_area_map_bits는 0으로 남음
        ld   a,(0ec03h)                 ; B6CD  스테이지 지도의 여섯째 비트는 값 10에 있음
        and  010h                       ; B6D0  bit4 = 스테이지 6의 지도
        rlca                            ; B6D2  bit5 자리로
        ld   l,a                        ; B6D3
        ld   a,(0ec08h)                 ; B6D4
        or   l                          ; B6D7  비트 0~4와 합침
        ld   (g_stage_map_bits),a       ; B6D8
        call count_set_bits_a           ; B6DB  얻은 지도 수를 셈
        ld   (g_stage_map_count),a      ; B6DE  지도 화면에 그릴 스테이지 수(F5로 열어도 줄지 않음)
        ld   a,(0ec03h)                 ; B6E1
        and  008h                       ; B6E4  bit3 = 이동권을 갖고 있었음
        jr   z,b06_L_B6ED               ; B6E6
        ld   a,001h                     ; B6E8  원래 몇 장이든 1장만 돌려줌
        ld   (g_warp_tickets),a         ; B6EA

; 영목과 구슬 칸을 되살리고, 점수를 지우고, 재시작을 요청한다. password_decode_fields의 뒷부분.
b06_L_B6ED:
        ld   a,(g_password_values)      ; B6ED
        and  004h                       ; B6F0  값 7의 bit2 = 아이템 1Bh
        rrca                            ; B6F2  두 번 돌려 bit0으로
        rrca                            ; B6F3
        ld   (g_item_door2_keys_6),a    ; B6F4  종류 2 문의 여섯째 영목
        ld   a,(0ec01h)                 ; B6F7  값 8
        ld   hl,g_item_boss_door_keys   ; B6FA  아이템 10h~14h
        call password_unpack5           ; B6FD
        ld   a,(0ec02h)                 ; B700
        ld   hl,g_item_door2_keys       ; B703  아이템 16h~1Ah
        call password_unpack5           ; B706
        ld   a,(g_password_values)      ; B709
        and  008h                       ; B70C  값 7의 bit3 = 아이템 15h
        rrca                            ; B70E  세 번 돌려 bit0으로
        rrca                            ; B70F
        rrca                            ; B710
        ld   (g_item_boss_door_keys_6),a; B711  보스 구역 입구의 여섯째 영목
        ld   a,(0ec04h)                 ; B714
        ld   hl,g_item_door3_keys       ; B717  아이템 1Ch~20h
        call password_unpack5           ; B71A
        ld   a,(0ec09h)                 ; B71D
        ld   hl,g_item_hearts           ; B720  아이템 24h~28h
        call password_unpack5           ; B723
        ld   hl,g_score                 ; B726  점수는 암호에 없으므로 0으로
        ld   bc,00002h                  ; B729  C158h~C15Ah의 3바이트
        call mem_clear_bc_plus_1        ; B72C
        ld   a,080h                     ; B72F  80h: 지역 변경 요청이자 성공 표시
        ld   (g_stage),a                ; B731  있을 수 없는 번호. 지역에 들어갈 때 스테이지가 바뀐 것으로 처리됨
        ld   (g_restart_flag),a         ; B734  bit7 = 다음 틱에 g_restart_area로 이동
        call shot_power_apply           ; B737  사격 단계에 맞춰 탄 수와 수명을 정함
        call load_weapon_sprite_pattern ; B73A  장비한 무기의 탄 그림을 올림
        call clear_timed_item_effects   ; B73D  시간제 아이템 효과를 끔
        ld   a,005h                     ; B740
        ld   (g_next_state),a           ; B742  암호 화면이 끝나면 상태 5(플레이)로
        ld   a,058h                     ; B745  58h = 암호 수락 곡
        call sound_request_filtered     ; B747
        jp   screen_disable             ; B74A  새 지역을 그릴 때까지 화면을 끔

; ---- count_set_bits_a   B74Dh  (파일 0D74Dh)
; A에서 1인 비트의 수를 센다.
; 입력: A. 출력: A = 0~8. 파괴: BC, F. 호출: password_decode_fields(얻은 스테이지 지도 수 계산).
count_set_bits_a:
        ld   bc,00800h                  ; B74D  B = 8비트, C = 개수 0
b06_L_B750:
        rra                             ; B750  다음 비트를 carry로
        jr   nc,b06_L_B754              ; B751  0인 비트는 세지 않음
        inc  c                          ; B753
b06_L_B754:
        djnz b06_L_B750                 ; B754  8비트 반복
        ld   a,c                        ; B756
        ret                             ; B757

; ---- password_values_to_chars   B758h  (파일 0D758h)
; 값 문자열을 화면에 보일 암호 글자로 그 자리에서 바꾼다.
; 입력: HL = 값들(FFh로 끝남). 파괴: AF, C, HL. 호출: password_show_current_code.
password_values_to_chars:
        ld   a,(hl)                     ; B758
        cp   0ffh                       ; B759  문자열의 끝인가
        ret  z                          ; B75B
        call password_value_to_char     ; B75C  값 0~31 → '0'~'9', 'A'~'V'
        call password_char_swap_enc     ; B75F  헷갈리는 '0'과 'O'를 'Z'와 'Y'로
        ld   (hl),a                     ; B762
        inc  hl                         ; B763
        jr   password_values_to_chars   ; B764  다음 글자

; ---- password_value_to_char   B766h  (파일 0D766h)
; 값을 글자로 바꾼다: 0~9는 '0'~'9', 10 이상은 'A'부터.
; 입력: A = 값. 출력: A = 글자. 파괴: C, F. 호출: password_values_to_chars.
password_value_to_char:
        cp   00ah                       ; B766  숫자로 나타낼 값인가
        ld   c,030h                     ; B768  숫자의 시작 '0'
        jr   c,b06_L_B76E               ; B76A
        ld   c,037h                     ; B76C  37h = 'A' - 10. 10이 'A'가 되게 함
b06_L_B76E:
        add  a,c                        ; B76E  글자 코드
        ret                             ; B76F

; ---- password_chars_to_values   B770h  (파일 0D770h)
; 입력한 암호 글자들을 값으로 그 자리에서 바꾼다. FFh에서 멈춘다.
; 입력: HL = 글자들. 파괴: AF, HL. 호출: password_check. 범위를 벗어난 글자의 carry는 확인하지 않는다.
password_chars_to_values:
        ld   a,(hl)                     ; B770
        cp   0ffh                       ; B771  입력의 끝인가
        ret  z                          ; B773
        call password_char_swap_dec     ; B774  'Z'와 'Y'를 '0'과 'O'로
        call password_char_to_value     ; B777  글자 → 값. carry는 쓰지 않음
        ld   (hl),a                     ; B77A
        inc  hl                         ; B77B
        jr   password_chars_to_values   ; B77C  다음 글자

; ---- password_char_to_value   B77Eh  (파일 0D77Eh)
; 글자를 값으로 바꾼다: '0'~'9' → 0~9, 'A'부터 → 10 이상.
; 입력: A = 글자. 출력: A = 값, carry = '0'보다 작거나 값이 23h 이상. 파괴: F.
; 3Ah~40h는 걸러지지 않고 3~9가 되지만, 입력 단계에서 막으므로 들어오지 않는다. 호출: password_chars_to_values.
password_char_to_value:
        sub  030h                       ; B77E  '0'을 뺀다
        ret  c                          ; B780  '0'보다 작은 글자
        cp   00ah                       ; B781  숫자였는가
        ccf                             ; B783  carry를 뒤집어 정상이면 0이 되게 함
        ret  nc                         ; B784  숫자면 끝
        sub  007h                       ; B785  'A'가 10이 되도록
        ret  c                          ; B787  10 이상에서 7을 빼므로 성립하지 않음
        cp   023h                       ; B788  23h = 'Z'의 값. 여기부터 범위 밖
        ccf                             ; B78A  carry = 23h 이상
        ret                             ; B78B

; 암호 화면 단계 2: 키보드로 암호를 입력받는다. password_screen이 뛰어온다.
; CHGET이 키를 기다리는 동안 게임 틱은 이 호출 안에 머문다. RETURN을 누르면 다음 단계(판정)로 간다.
; 받는 글자는 0~9와 A~Z, 최대 21자. BS는 한 글자를 지운다.
b06_L_B78C:
        call KILBUF                     ; B78C  단계에 들어올 때 키 버퍼를 비움
b06_L_B78F:
        ld   hl,g_password_input_pos    ; B78F  앞 2바이트가 화면 좌표, 그 뒤가 입력한 글자들
        call draw_text_list_scrolled    ; B792  입력 줄을 다시 그림
b06_L_B795:
        call KILBUF                     ; B795  밀린 키를 버림
        xor  a                          ; B798  0 = 가나 입력 모드 해제
        ld   (KANAST),a                 ; B799  BIOS 작업 영역의 가나 모드 표시
        call CHGET                      ; B79C  키가 눌릴 때까지 기다림
        call char_to_upper              ; B79F  소문자를 대문자로. 키워드 aaaaa는 그래서 입력할 수 없음
        cp   008h                       ; B7A2  BS 키
        jr   z,b06_L_B7DC               ; B7A4  한 글자 지움
        cp   00dh                       ; B7A6  RETURN 키
        jp   z,b06_L_B3E7               ; B7A8  단계를 1 올려 판정으로
        cp   030h                       ; B7AB  '0'보다 작은 문자
        jr   c,b06_L_B795               ; B7AD  무시하고 다시 기다림
        cp   05bh                       ; B7AF  'Z' 다음 코드
        jr   nc,b06_L_B795              ; B7B1  무시
        ld   c,a                        ; B7B3  글자를 보관
        cp   041h                       ; B7B4  'A' 이상이면 영문자
        jr   nc,b06_L_B7BC              ; B7B6
        cp   03ah                       ; B7B8  '9' 다음 코드
        jr   nc,b06_L_B795              ; B7BA  3Ah~40h의 기호는 무시

; 받은 글자를 커서 자리에 넣고 다시 그린다.
b06_L_B7BC:
        ld   de,(g_password_cursor)     ; B7BC
        ld   a,e                        ; B7C0  커서 주소의 하위 바이트로 길이를 봄
        cp   097h                       ; B7C1  E982h + 21자 = E997h
        jr   nc,b06_L_B78F              ; B7C3  21자가 다 찼으면 넣지 않음
        ld   a,c                        ; B7C5
        ld   (de),a                     ; B7C6  글자를 입력 버퍼에 저장
        inc  de                         ; B7C7
        ld   (g_password_cursor),de     ; B7C8  커서를 한 칸 뒤로
        ld   a,001h                     ; B7CC  01h = 글자 입력 효과음
        call sound_request_filtered     ; B7CE
        jr   b06_L_B78F                 ; B7D1  다시 그리고 다음 키를 기다림

; ---- password_backspace_bounded   B7D3h  (파일 0D7D3h)
; 커서가 E995h보다 앞일 때만 한 글자를 지우는 입구. 호출하는 코드를 찾지 못함.
; 조건에 맞으면 바로 아래의 BS 처리(B7DCh)로 이어진다.
password_backspace_bounded:
        ld   de,(g_password_cursor)     ; B7D3
        ld   a,e                        ; B7D7  커서 주소의 하위 바이트
        cp   095h                       ; B7D8  19자 이상 입력했는가
        jr   nc,b06_L_B78F              ; B7DA  그렇다면 지우지 않음

; BS: 마지막 글자를 지운다. 지운 자리에는 끝 표시 FFh가 아니라 00h를 쓴다.
; 그래서 지운 뒤 RETURN을 누르면 버퍼에 00h가 남아 판정에 들어간다.
b06_L_B7DC:
        ld   de,(g_password_cursor)     ; B7DC
        ld   a,e                        ; B7E0  커서 주소의 하위 바이트
        cp   082h                       ; B7E1  82h = 버퍼 시작. 입력한 글자가 없음
        jr   z,b06_L_B78F               ; B7E3  지울 것이 없음
        dec  de                         ; B7E5  마지막 글자로
        xor  a                          ; B7E6  00h = 빈칸으로 그려지는 코드
        ld   (de),a                     ; B7E7
        ld   (g_password_cursor),de     ; B7E8  커서를 한 칸 앞으로
        jr   b06_L_B78F                 ; B7EC  입력 줄을 다시 그림

; ---- password_xor_check   B7EEh  (파일 0D7EEh)
; 입력한 암호 값 전체의 XOR을 구한다. 올바른 암호면 0이다(마지막 값이 앞 값들의 XOR이므로).
; 입력: g_password_input(FFh로 끝남). 출력: A. 파괴: D, HL, F. 호출: password_check.
password_xor_check:
        xor  a                          ; B7EE  누적값 0에서 시작
        ld   hl,g_password_input        ; B7EF
b06_L_B7F2:
        ld   d,(hl)                     ; B7F2
        inc  hl                         ; B7F3
        inc  d                          ; B7F4  FFh면 0이 됨
        ret  z                          ; B7F5  끝. A = 누적 XOR
        dec  d                          ; B7F6  원래 값으로
        xor  d                          ; B7F7  누적
        jr   b06_L_B7F2                 ; B7F8

; ---- password_check   B7FAh  (파일 0D7FAh)
; 암호 화면 단계 3: 입력을 판정해 CORRECT나 WRONG을 표시하고 다음 단계로 간다.
; 순서: 키워드 비교 → 글자를 값으로 → XOR 풀기 → 전체 XOR 검사 → password_decode_fields. 호출: password_screen.
; 성공 여부를 g_restart_flag = 80h로만 보므로, 들어올 때 이미 80h였다면 값 16 검사가 실패해도 CORRECT가 된다.
; 입력 길이는 확인하지 않는다.
password_check:
        call password_match_keywords    ; B7FA  먼저 키워드 17개와 비교
        jr   nz,b06_L_B822              ; B7FD  NZ = 키워드로 처리함
        ld   hl,g_password_input        ; B7FF  키워드가 아니면 상태 암호로 해석
        call password_chars_to_values   ; B802  글자 → 값 0~31
        ld   hl,g_password_input        ; B805
        call password_xor               ; B808  첫 값을 열쇠로 하여 나머지의 XOR을 푼다
        call password_xor_check         ; B80B  모든 값의 XOR
        or   a                          ; B80E
        jr   nz,b06_L_B827              ; B80F  0이 아니면 틀린 암호
        call password_decode_fields     ; B811  값을 풀어 게임 상태에 반영
        ld   a,(g_restart_flag)         ; B814
        cp   080h                       ; B817  80h = 반영까지 끝남
        jr   nz,b06_L_B827              ; B819  값 5+6 검사에서 실패
        ld   a,(g_password_out)         ; B81B  화면에 보여 준 암호의 첫 글자. 입력 버퍼를 보려던 것으로 추정
        cp   0ffh                       ; B81E  글자는 FFh가 될 수 없어 항상 통과
        jr   z,b06_L_B827               ; B820

; 맞은 경우: 제목 PASSWORD를 지우고 CORRECT를 쓴다.
b06_L_B822:
        call password_show_correct      ; B822  CORRECT 표시
        jr   b06_L_B833                 ; B825

; 틀린 경우: 제목 PASSWORD를 지우고 WRONG을 쓴다.
b06_L_B827:
        ld   hl,text_b06_B3EC           ; B827  제목 PASSWORD
        call erase_text_list_scrolled   ; B82A  같은 자리를 빈칸으로 지움
        ld   hl,text_b06_B84A           ; B82D  글 WRONG을 같은 자리에
        call draw_text_list_scrolled    ; B830

; 두 경우 공통: 소리를 줄이기 시작하고 다음 단계로 간다.
b06_L_B833:
        ld   a,01eh                     ; B833  이 화면에는 이 타이머를 읽는 코드가 없음
        ld   (g_state_timer),a          ; B835
        ld   a,05bh                     ; B838  5Bh = 곧바로 끝나는 빈 소리. 지금 곡을 줄인 뒤 멈추게 한다
        ld   (g_snd_fade_next_id),a     ; B83A
        jp   b06_L_B3E7                 ; B83D  단계를 1 올림. 다음은 소리가 끝나기를 기다리는 단계

; ---- text_b06_B840   B840h-B849h  (파일 0D840h, 10바이트)
; 글: CORRECT. 앞 2바이트는 화면 좌표(x, y), 그 뒤는 문자 코드, FFh 끝.
; 글 안에서 FEh x y는 위치 이동, FDh dx dy는 상대 이동이다. 읽는 곳: password_show_correct.
text_b06_B840:
        db 50h,28h                      ; B840  x = 50h, y = 28h
        db 43h,4Fh,52h,52h,45h,43h,54h          ; B842  "CORRECT"
        db 0FFh                         ; B849  끝

; ---- text_b06_B84A   B84Ah-B851h  (파일 0D84Ah, 8바이트)
; 글: WRONG. 형식은 위와 같다(x, y, 문자 코드, FFh 끝). 읽는 곳: password_check(B82Dh).
text_b06_B84A:
        db 50h,28h                      ; B84A  x = 50h, y = 28h
        db 57h,52h,4Fh,4Eh,47h          ; B84C  "WRONG"
        db 0FFh                         ; B851  끝

; ---- password_show_correct   B852h  (파일 0D852h)
; 제목 PASSWORD를 지우고 같은 자리에 CORRECT를 쓴다.
; 파괴: AF, BC, DE, HL. 호출: password_check.
password_show_correct:
        ld   hl,text_b06_B3EC           ; B852  제목 PASSWORD
        call erase_text_list_scrolled   ; B855  같은 길이만큼 빈칸으로 지움
        ld   hl,text_b06_B840           ; B858  글 CORRECT를 같은 자리에
        jp   draw_text_list_scrolled    ; B85B

; ---- password_match_keywords   B85Eh  (파일 0D85Eh)
; 입력을 키워드 17개와 차례로 비교하고, 맞으면 그 효과를 실행한다.
; 출력: A = g_password_keyword_matched, NZ = 키워드로 처리함. 파괴: 모든 주 레지스터. 호출: password_check.
password_match_keywords:
        xor  a                          ; B85E
        ld   (g_password_keyword_matched),a; B85F  일치 표시를 지움
        ld   hl,00000h                  ; B862  0 = 다음 상태를 정하지 않음
        ld   (g_next_state),hl          ; B865  하위 상태까지 함께 지움
        ld   b,011h                     ; B868  11h = 17개. 번호 16부터 0까지 거꾸로
b06_L_B86A:
        push bc                         ; B86A
        call password_try_keyword       ; B86B  B-1번 키워드와 비교. 효과 코드의 ret도 여기로 돌아옴
        pop  bc                         ; B86E
        djnz b06_L_B86A                 ; B86F
        ld   a,(g_password_keyword_matched); B871  하나라도 맞았는가
        or   a                          ; B874
        ret                             ; B875

; ---- password_try_keyword   B876h  (파일 0D876h)
; 키워드 하나를 입력과 비교하고, 맞으면 문자열 바로 뒤의 효과 코드로 뛴다.
; 입력: B = 키워드 번호 + 1. 파괴: AF, DE, HL(효과 코드는 BC도). 호출: password_match_keywords.
; 한 키워드는 한 번만 쓸 수 있다. 사용 표시는 g_keyword_used + B(C601h~C611h)에 남고 새 게임 때 지워진다.
; 길이 검사가 한 글자 뒤를 보므로 키워드 뒤에 아무 글자나 하나 더 붙여도 맞는 것으로 친다.
; 반대로 그 뒤쪽 자리에 BS가 남긴 00h가 있으면 맞지 않는다.
password_try_keyword:
        ld   de,password_keyword_ptrs   ; B876  키워드 주소표 (색인 0부터)
        ld   a,b                        ; B879
        dec  a                          ; B87A  표 색인 = B - 1
        call read_word_table_de         ; B87B  DE = 키워드 문자열
        ld   hl,g_password_input        ; B87E
b06_L_B881:
        ld   a,(de)                     ; B881  키워드의 다음 글자
        inc  de                         ; B882
        or   a                          ; B883  00h면 키워드의 끝
        jr   nz,b06_L_B89B              ; B884  아직 비교할 글자가 남음
        inc  hl                         ; B886  입력[길이]를 보지 않고 한 칸 건너뜀
        ld   a,(hl)                     ; B887  입력[길이+1]
        inc  a                          ; B888  FFh면 0이 됨
        ret  nz                         ; B889  입력이 더 길면 불일치
        ld   hl,g_keyword_used          ; B88A  사용 여부 배열
        ld   a,b                        ; B88D  B는 1~17이므로 첫 바이트는 쓰지 않음
        call add_hl_a                   ; B88E
        ld   a,(hl)                     ; B891  이미 쓴 키워드인가
        or   a                          ; B892
        ret  nz                         ; B893  두 번째부터는 불일치로 처리
        inc  a                          ; B894
        ld   (g_password_keyword_matched),a; B895  일치 표시 = 1
        ld   (hl),a                     ; B898  이 키워드를 사용함으로 표시
        ex   de,hl                      ; B899  HL = 문자열의 00h 바로 뒤
        jp   (hl)                       ; B89A  그곳에 있는 효과 코드로 뜀
b06_L_B89B:
        cp   (hl)                       ; B89B  입력 글자와 비교
        inc  hl                         ; B89C
        ret  nz                         ; B89D  다르면 불일치
        jr   b06_L_B881                 ; B89E  다음 글자

; ---- password_keyword_ptrs   B8A0h-B8C1h  (파일 0D8A0h, 34바이트)
; 키워드 문자열의 주소표. 워드 17개, 색인 = 키워드 번호 0~16. 읽는 곳: password_try_keyword.
; 각 문자열은 00h로 끝나고, 바로 뒤에 그 키워드의 효과 코드가 붙어 있다.
password_keyword_ptrs:
        dw keyword_00                   ; B8A0  [0] KINOOOIHITODANE: 영목 전부
        dw keyword_01                   ; B8A2  [1] HANEYOKAGAYAKE: 구입용 자원이 모두 큰 것
        dw keyword_02                   ; B8A4  [2] ULTRABOX: 장비 유지 9
        dw keyword_03                   ; B8A6  [3] TURBO: 이동 속도 3단계
        dw keyword_04                   ; B8A8  [4] METALSLAVE: 구입용 자원 200
        dw keyword_05                   ; B8AA  [5] HOIHOIHOINOHOI: 스테이지 이동권 9
        dw keyword_06                   ; B8AC  [6] FULLITEMDAYOON: 아이템 01h~0Fh 칸을 1로
        dw keyword_07                   ; B8AE  [7] GAOOOOOOOOOOH: 잔기 +10
        dw keyword_08                   ; B8B0  [8]
        dw keyword_09                   ; B8B2  [9]
        dw keyword_10                   ; B8B4  [10]
        dw keyword_11                   ; B8B6  [11]
        dw keyword_12                   ; B8B8  [12]
        dw keyword_13                   ; B8BA  [13]
        dw keyword_14                   ; B8BC  [14]
        dw keyword_15                   ; B8BE  [15]
        dw keyword_16                   ; B8C0  [16]

; ---- keyword_16   B8C2h-B8CBh  (파일 0D8C2h, 10바이트)
; 키워드 16번 "SUPERBALL"(00h 끝). 뒤의 코드가 효과다.
; 효과: 마음의 구슬 5개(아이템 24h~28h)를 모두 가진 것으로 한다.
keyword_16:
        db 53h,55h,50h,45h,52h,42h,41h,4Ch,4Ch,00h          ; B8C2  "SUPERBALL"

; SUPERBALL의 효과: C8DCh~C8EFh의 14h바이트를 1로 채운다. 채우기는 b06_L_B8EA를 함께 쓴다.
        ld   hl,g_item_hearts           ; B8CC  아이템 24h(첫째 구슬) 칸
        ld   bc,00013h                  ; B8CF  채울 바이트 수 - 1. 4바이트 칸 5개
        jr   b06_L_B8EA                 ; B8D2  1로 채우고 돌아감

; ---- keyword_00   B8D4h-B8E3h  (파일 0D8D4h, 16바이트)
; 키워드 0번 "KINOOOIHITODANE"(00h 끝). 뒤의 코드가 효과다.
; 효과: 영목(아이템 10h~20h)을 모두 가진 것으로 한다. 이어진 아이템 21h 칸까지 채운다.
keyword_00:
        db 4Bh,49h,4Eh,4Fh,4Fh,4Fh,49h,48h,49h,54h,4Fh,44h,41h,4Eh,45h,00h          ; B8D4  "KINOOOIHITODANE"

; KINOOOIHITODANE의 효과: C88Ch~C8D3h의 48h바이트를 1로 채운다. 아래 채우기 코드로 이어진다.
        ld   hl,g_item_boss_door_keys   ; B8E4  아이템 10h(첫째 영목) 칸
        ld   bc,00047h                  ; B8E7  채울 바이트 수 - 1. 4바이트 칸 18개

; HL부터 BC+1바이트를 1로 채운다. b06_L_B8EC로 들어오면 A의 값으로 채운다.
; 파괴: A, BC, DE, HL. 키워드 0, 6, 9, 16번의 효과가 함께 쓴다.
b06_L_B8EA:
        ld   a,001h                     ; B8EA  채울 값 = 1
b06_L_B8EC:
        ld   d,h                        ; B8EC  DE = HL + 1 로 두고 겹치는 복사로 채운다
        ld   e,l                        ; B8ED
        inc  de                         ; B8EE
        ld   (hl),a                     ; B8EF  첫 바이트를 써 두면
        ldir                            ; B8F0  뒤로 계속 복사됨
        ret                             ; B8F2

; ---- keyword_01   B8F3h-B901h  (파일 0D8F3h, 15바이트)
; 키워드 1번 "HANEYOKAGAYAKE"(00h 끝). 뒤의 코드가 효과다.
; 효과: 무기 구입용 자원(깃털)이 모두 큰 것(+10)으로 나온다. 뱅크 3 AC8Fh가 표시를 읽는다.
keyword_01:
        db 48h,41h,4Eh,45h,59h,4Fh,4Bh,41h,47h,41h,59h,41h,4Bh,45h,00h  ; B8F3  "HANEYOKAGAYAKE"
        ld   a,001h                     ; B902  표시만 켠다
        ld   (g_cheat_big_pickups),a    ; B904  작은 것(타입 2Eh)도 큰 것(2Dh)으로 바뀜
        ret                             ; B907

; ---- keyword_02   B908h-B910h  (파일 0D908h, 9바이트)
; 키워드 2번 "ULTRABOX"(00h 끝). 뒤의 코드가 효과다.
; 효과: 컨티뉴 때 장비를 지키는 횟수(아이템 09h)를 9로 한다.
keyword_02:
        db 55h,4Ch,54h,52h,41h,42h,4Fh,58h,00h  ; B908  "ULTRABOX"
        ld   a,009h                     ; B911  9회
        ld   (g_keep_equip_stock),a     ; B913  장비 유지 횟수
        ret                             ; B916

; ---- keyword_03   B917h-B91Ch  (파일 0D917h, 6바이트)
; 키워드 3번 "TURBO"(00h 끝). 뒤의 코드가 효과다.
; 효과: 이동 속도(아이템 01h)를 3단계로 한다.
keyword_03:
        db 54h,55h,52h,42h,4Fh,00h      ; B917  "TURBO"
        ld   a,003h                     ; B91D  3 = 가장 빠른 단계
        ld   (g_item_speed_lv),a        ; B91F  이동 속도 단계
        ret                             ; B922

; ---- keyword_04   B923h-B92Dh  (파일 0D923h, 11바이트)
; 키워드 4번 "METALSLAVE"(00h 끝). 뒤의 코드가 효과다.
; 효과: 무기 구입용 자원을 200으로 한다.
keyword_04:
        db 4Dh,45h,54h,41h,4Ch,53h,4Ch,41h,56h,45h,00h      ; B923  "METALSLAVE"
        ld   a,0c8h                     ; B92E  C8h = 200개
        ld   (g_powerup_currency),a     ; B930  무기 구입용 자원
        ret                             ; B933

; ---- keyword_05   B934h-B942h  (파일 0D934h, 15바이트)
; 키워드 5번 "HOIHOIHOINOHOI"(00h 끝). 뒤의 코드가 효과다.
; 효과: 스테이지 이동권(아이템 0Eh)을 9장으로 한다.
keyword_05:
        db 48h,4Fh,49h,48h,4Fh,49h,48h,4Fh,49h,4Eh,4Fh,48h,4Fh,49h,00h  ; B934  "HOIHOIHOINOHOI"
        ld   a,009h                     ; B943  9장
        ld   (g_warp_tickets),a         ; B945  스테이지 이동권
        ret                             ; B948

; ---- keyword_06   B949h-B957h  (파일 0D949h, 15바이트)
; 키워드 6번 "FULLITEMDAYOON"(00h 끝). 뒤의 코드가 효과다.
; 효과: 아이템 01h~0Fh의 칸(C850h~C88Bh) 3Ch바이트를 모두 1로 한다.
; 칸의 네 바이트를 다 채우므로 무적 같은 시간제 타이머와 지도 비트, g_screen_clear_now도 1이 된다.
keyword_06:
        db 46h,55h,4Ch,4Ch,49h,54h,45h,4Dh,44h,41h,59h,4Fh,4Fh,4Eh,00h  ; B949  "FULLITEMDAYOON"
        ld   hl,g_item_speed_lv         ; B958  아이템 01h의 칸부터
        ld   bc,0003bh                  ; B95B  채울 바이트 수 - 1. 4바이트 칸 15개
        jr   b06_L_B8EA                 ; B95E  1로 채우고 돌아감

; ---- keyword_07   B960h-B96Dh  (파일 0D960h, 14바이트)
; 키워드 7번 "GAOOOOOOOOOOH"(00h 끝). 뒤의 코드가 효과다.
; 효과: 남은 수(잔기)를 10 늘린다. 90 이상이면 그대로 둔다.
keyword_07:
        db 47h,41h,4Fh,4Fh,4Fh,4Fh,4Fh,4Fh,4Fh,4Fh,4Fh,4Fh,48h,00h      ; B960  "GAOOOOOOOOOOH"
        ld   a,(g_rest_bcd)             ; B96E  남은 수 (BCD)
        add  a,010h                     ; B971  BCD로 +10
        daa                             ; B973  십진 보정
        ret  c                          ; B974  100을 넘으면 저장하지 않음
        ld   (g_rest_bcd),a             ; B975
        ret                             ; B978

; ---- keyword_08   B979h-B989h  (파일 0D979h, 17바이트)
; 키워드 8번 "ENDDEMOGAMITAINA"(00h 끝). 뒤의 코드가 효과다.
; 효과: 암호 화면을 닫은 뒤 상태 12(엔딩)로 간다.
keyword_08:
        db 45h,4Eh,44h,44h,45h,4Dh,4Fh,47h,41h,4Dh,49h,54h,41h,49h,4Eh,41h          ; B979  "ENDDEMOGAMITAINA"
        db 00h                          ; B989  문자열의 끝
        ld   hl,0000ch                  ; B98A  0Ch = 상태 12(엔딩), 상위 바이트 = 하위 상태 0
        ld   (g_next_state),hl          ; B98D  암호 화면이 끝날 때 g_state로 옮겨짐
        xor  a                          ; B990
        ld   (g_scroll_delta),a         ; B991  스크롤 이동량을 지움
        ld   (g_snd_save_lock),a        ; B994  일시정지 때 저장한 곡을 버림
        ld   (g_snd_saved0_id),a        ; B997  저장된 채널 0~2도 비움
        ld   (g_snd_saved1_id),a        ; B99A  채널 1
        ld   (g_snd_saved2_id),a        ; B99D  채널 2
        ld   a,014h                     ; B9A0  14h = 20개
        ld   (g_enemyA_sat_count),a     ; B9A2  객체 A에 줄 스프라이트 수. 엔딩 준비(뱅크 0 4633h)에서 다시 20h로 바뀜
        ret                             ; B9A5

; ---- keyword_09   B9A6h-B9ABh  (파일 0D9A6h, 6바이트)
; 키워드 9번 "aaaaa"(소문자 61h, 00h 끝). 뒤의 코드가 효과다.
; 효과: 디버그·무적 치트를 켜고 아이템 칸 C850h~C8F7h를 모두 3으로 채운다.
; 입력은 char_to_upper를 거쳐 대문자만 저장되므로 키보드로는 맞출 수 없다.
keyword_09:
        db 61h,61h,61h,61h,61h,00h      ; B9A6  "aaaaa" (소문자)
        ld   a,001h                     ; B9AC  치트를 켠다
        ld   (g_cheat_C4D1),a           ; B9AE  피격 무효, 지도와 이동권을 매 틱 6으로 채움(뱅크 0 5C54h)
        ld   hl,g_item_speed_lv         ; B9B1  아이템 01h의 칸부터
        ld   bc,000a7h                  ; B9B4  채울 바이트 수 - 1. 4바이트 칸 42개
        ld   a,003h                     ; B9B7  채울 값 = 3
        jp   b06_L_B8EC                 ; B9B9  A를 유지한 채 채우기로

; ---- keyword_10   B9BCh-B9C6h  (파일 0D9BCh, 11바이트)
; 키워드 10번 "KOKOWADOKO"(00h 끝). 뒤의 코드가 효과다.
; 효과: 지역 지도(F4, 아이템 0Ah)를 6회로 하고, 여섯 스테이지의 지도를 모두 얻은 것으로 한다.
keyword_10:
        db 4Bh,4Fh,4Bh,4Fh,57h,41h,44h,4Fh,4Bh,4Fh,00h      ; B9BC  "KOKOWADOKO"
        ld   a,006h                     ; B9C7  6회
        ld   (g_area_map_uses),a        ; B9C9  지역 지도 사용 횟수
        ld   a,03fh                     ; B9CC  3Fh = 스테이지 1~6
        ld   (g_area_map_bits),a        ; B9CE  지역 지도를 얻은 스테이지 비트
        ret                             ; B9D1

; ---- keyword_11   B9D2h-B9E1h  (파일 0D9D2h, 16바이트)
; 키워드 11번 "NANDANANDANANDA"(00h 끝). 뒤의 코드가 효과다.
; 효과: 죽어도 남은 수(잔기)가 줄지 않는다. 뱅크 0 441Ah가 표시를 읽는다.
keyword_11:
        db 4Eh,41h,4Eh,44h,41h,4Eh,41h,4Eh,44h,41h,4Eh,41h,4Eh,44h,41h,00h          ; B9D2  "NANDANANDANANDA"
        ld   a,001h                     ; B9E2  표시만 켠다
        ld   (g_cheat_inf_rest),a       ; B9E4  잔기 유지
        ret                             ; B9E7

; ---- keyword_12   B9E8h-B9F0h  (파일 0D9E8h, 9바이트)
; 키워드 12번 "AUTOSHOT"(00h 끝). 뒤의 코드가 효과다.
; 효과: 사격을 3단계로 하고 자동 연사를 켠다. 뱅크 2 weapon_fire_input이 표시를 읽는다.
; 무기 6이 아니면 발사 처리가 사격 단계를 다시 4로 바꾼다(뱅크 2 8F5Ch).
keyword_12:
        db 41h,55h,54h,4Fh,53h,48h,4Fh,54h,00h  ; B9E8  "AUTOSHOT"
        ld   a,003h                     ; B9F1  단계 3이자 자동 연사 표시(0이 아니면 켜짐)
        ld   (g_shot_power),a           ; B9F3  사격 단계
        ld   (g_cheat_autofire),a       ; B9F6  버튼을 누르고 있으면 8틱마다 발사
        jp   shot_power_apply           ; B9F9  탄 수와 수명을 다시 정함. 단계 3은 표 밖의 06h, 00h를 읽음

; ---- keyword_13   B9FCh-BA09h  (파일 0D9FCh, 14바이트)
; 키워드 13번 "ILOVEHINOTORI"(00h 끝). 뒤의 코드가 효과다.
; 효과: 피격 무효. player_update(뱅크 2 8600h)가 매 틱 g_player_hp를 7Fh로 되돌린다.
keyword_13:
        db 49h,4Ch,4Fh,56h,45h,48h,49h,4Eh,4Fh,54h,4Fh,52h,49h,00h      ; B9FC  "ILOVEHINOTORI"
        ld   a,001h                     ; BA0A  표시만 켠다
        ld   (g_cheat_invincible),a     ; BA0C  피격 무효
        ret                             ; BA0F

; ---- keyword_14   BA10h-BA1Bh  (파일 0DA10h, 12바이트)
; 키워드 14번 "DOKODEMOMAP"(00h 끝). 뒤의 코드가 효과다.
; 효과: 여섯 스테이지의 스테이지 지도(F5, 아이템 0Bh)를 모두 얻은 것으로 한다.
keyword_14:
        db 44h,4Fh,4Bh,4Fh,44h,45h,4Dh,4Fh,4Dh,41h,50h,00h  ; BA10  "DOKODEMOMAP"
        ld   a,006h                     ; BA1C  6개 스테이지
        ld   (g_stage_map_count),a      ; BA1E  얻은 스테이지 지도의 수
        ld   a,03fh                     ; BA21  3Fh = 스테이지 1~6
        ld   (g_stage_map_bits),a       ; BA23  스테이지 지도를 얻은 스테이지 비트
        ret                             ; BA26

; ---- keyword_15   BA27h-BA2Dh  (파일 0DA27h, 7바이트)
; 키워드 15번 "HAYAME"(00h 끝). 뒤의 코드가 효과다.
; 효과: 사격(아이템 04h)을 3단계로 한다. 자동 연사는 켜지 않는다.
keyword_15:
        db 48h,41h,59h,41h,4Dh,45h,00h          ; BA27  "HAYAME"
        ld   a,003h                     ; BA2E  3단계
        ld   (g_shot_power),a           ; BA30  사격 단계
        jp   shot_power_apply           ; BA33  탄 수와 수명을 다시 정함

; 암호 화면 단계 4: 소리가 끝나기를 기다렸다가 창을 닫는다. password_screen에서 온다.
; 창을 닫으면 단계 5가 되고, 뱅크 0의 일시정지 처리(45B2h)가 g_next_state에 따라 다음 상태로 보낸다.
b06_L_BA36:
        ld   a,(g_snd_ch0_id)           ; BA36  채널 0에서 재생 중인 소리
        or   a                          ; BA39
        ret  nz                         ; BA3A  아직 나고 있으면 다음 틱에 다시 확인
        ld   hl,01720h                  ; BA3B  창의 왼쪽 위: x = 17h, y = 20h
        ld   bc,0d040h                  ; BA3E  창의 크기: 폭 D0h, 높이 40h
        call popup_window_close_reload_tiles; BA41  가려진 화면을 되돌리고 타일 그림을 다시 올림
        call sprites_enable             ; BA44  창을 열 때 끈 스프라이트를 켬
        jp   b06_L_B3E7                 ; BA47  단계 5 = 끝

; 암호 화면 단계 5 이상: 할 일이 없다. password_screen에서 온다.
b06_L_BA4A:
        ret                             ; BA4A

; ---- item_info_screen_update   BA4Bh  (파일 0DA4Bh)
; 상태 17: F3 아이템 정보 화면. 단계 0 창 열기 → 1 보유 아이템 그리기 → 2 키 대기 → 3 닫고 플레이로.
; 입력: B = g_substate. 파괴: 모든 주 레지스터. 호출: 뱅크 0 state17_key_F3(4662h).
item_info_screen_update:
        ld   a,b                        ; BA4B
        dec  a                          ; BA4C
        jp   z,b06_L_BA9A               ; BA4D  단계 1: 아이템 그리기
        dec  a                          ; BA50
        jp   z,b06_L_BAA0               ; BA51  단계 2: 키 대기
        jp   p,b06_L_BAA8               ; BA54  단계 3 이상: 닫기. 단계 0은 음수라 통과
        ld   hl,01720h                  ; BA57  창의 왼쪽 위: x = 17h, y = 20h
        ld   de,01018h                  ; BA5A  가려질 화면을 페이지 1의 x = 10h, y = 18h에 보관
        ld   a,0cch                     ; BA5D  색 12로 채운 바탕(테두리가 됨)
        ld   bc,0d058h                  ; BA5F  폭 D0h, 높이 58h
        call popup_window_open_at_de    ; BA62  스크롤도 멈춤(g_scroll_freeze bit1)
        ld   a,0ffh                     ; BA65  색 15로 안쪽을 채움
        ld   hl,01923h                  ; BA67  테두리에서 안으로: x = 19h, y = 23h
        ld   bc,0ca52h                  ; BA6A  폭 CAh, 높이 52h
        call fill_rect_scrolled         ; BA6D
        ld   hl,text_b06_BA87           ; BA70  제목 ITEM INFORMATION
        call draw_text_list_scrolled    ; BA73
        call next_substate              ; BA76  다음 틱부터 단계 1
        ld   de,06810h                  ; BA79  DE와 BC는 sprites_disable이 쓰지 않는 값
        ld   bc,0e068h                  ; BA7C
        call sprites_disable            ; BA7F  창을 가리지 않게 스프라이트를 끔
        ld   a,034h                     ; BA82  34h = 창을 여는 효과음
        jp   sound_request_filtered     ; BA84

; ---- text_b06_BA87   BA87h-BA99h  (파일 0DA87h, 19바이트)
; 글: ITEM INFORMATION(낱말 사이는 40h). 앞 2바이트는 화면 좌표(x, y), 그 뒤는 문자 코드, FFh 끝.
; 읽는 곳: item_info_screen_update(BA70h).
text_b06_BA87:
        db 40h,28h                      ; BA87  x = 40h, y = 28h
        db 49h,54h,45h,4Dh,40h,49h,4Eh,46h,4Fh,52h,4Dh,41h,54h,49h,4Fh,4Eh          ; BA89  "ITEM INFORMATION"
        db 0FFh                         ; BA99  끝

; 아이템 정보 화면 단계 1: 가진 아이템을 모두 그리고 다음 단계로 간다.
b06_L_BA9A:
        call item_info_draw_owned_items ; BA9A  한 틱에 전부 그림
        jp   next_substate              ; BA9D

; 아이템 정보 화면 단계 2: 아무 입력이나 새로 눌릴 때까지 기다린다.
b06_L_BAA0:
        ld   a,(g_input_pressed)        ; BAA0  새로 눌린 입력
        or   a                          ; BAA3
        ret  z                          ; BAA4  없으면 계속 표시
        jp   next_substate              ; BAA5  닫는 단계로

; 아이템 정보 화면 단계 3: 창을 닫고 팔레트, 스프라이트, 타일 그림을 되돌린 뒤 플레이로 돌아간다.
b06_L_BAA8:
        ld   hl,01720h                  ; BAA8  창의 왼쪽 위
        ld   de,01018h                  ; BAAB  보관해 둔 페이지 1의 위치
        ld   bc,0d058h                  ; BAAE  폭 D0h, 높이 58h
        call popup_window_close_from_de ; BAB1  가려진 화면을 되돌림. 스크롤 정지 요청도 끔
        call load_area_palettes         ; BAB4
        call sprites_enable             ; BAB7
        call reload_area_tile_graphics  ; BABA
        ld   b,005h                     ; BABD  상태 5 = 플레이
        jp   set_state_from_b           ; BABF

; ---- item_info_draw_owned_items   BAC2h  (파일 0DAC2h)
; 아이템 칸 41개를 훑어 0이 아닌 것만 그린다.
; 파괴: 모든 주 레지스터. 호출: 아이템 정보 화면 단계 1.
item_info_draw_owned_items:
        ld   hl,g_item_speed_lv         ; BAC2  아이템 01h의 칸
        ld   de,00004h                  ; BAC5  칸의 간격 = 4바이트
        ld   b,029h                     ; BAC8  29h = 41개. B가 아이템 번호 계산에도 쓰임
b06_L_BACA:
        ld   a,(hl)                     ; BACA  칸의 첫 바이트 = 개수, 단계, 보유 표시
        or   a                          ; BACB
        push hl                         ; BACC
        push de                         ; BACD
        push bc                         ; BACE
        call nz,item_info_draw_one_item ; BACF  가진 것만 그림
        pop  bc                         ; BAD2
        pop  de                         ; BAD3
        pop  hl                         ; BAD4
        add  hl,de                      ; BAD5  다음 아이템 칸
        djnz b06_L_BACA                 ; BAD6
        ret                             ; BAD8

; ---- item_info_draw_one_item   BAD9h  (파일 0DAD9h)
; 아이템 하나의 그림을 정해진 자리에 그리고, 필요하면 개수도 쓴다.
; 입력: A = 칸의 값, B = 2Ah - 아이템 번호. 파괴: AF, BC, DE, HL. 호출: item_info_draw_owned_items.
; 자리는 tbl_item_info_pos에서 읽는다. x가 0이면 그리지 않고, x의 bit0이 1이면 그림만 그린다.
item_info_draw_one_item:
        ld   (g_item_count_tmp),a       ; BAD9  개수를 숫자 출력용으로 보관
        ld   a,02ah                     ; BADC  아이템 번호 = 2Ah - B (1~29h)
        sub  b                          ; BADE
        ld   (0e801h),a                 ; BADF  g_scratch에 만드는 임시 아이템 칸의 +1 = 번호
        ld   de,tbl_item_info_pos       ; BAE2
        dec  a                          ; BAE5  표 색인 = 번호 - 1
        call read_word_table_de         ; BAE6  E = 화면 y, D = 화면 x
        ld   a,d                        ; BAE9
        or   a                          ; BAEA  x = 0이면 이 화면에 나오지 않는 아이템
        ret  z                          ; BAEB
        res  0,d                        ; BAEC  표시용 bit0을 지워 실제 x로
        rrca                            ; BAEE  원래 x의 bit0을 carry로
        jr   c,b06_L_BB03               ; BAEF  1이면 개수를 쓰지 않음
        push de                         ; BAF1
        ld   hl,g_item_count_tmp        ; BAF2  숫자로 쓸 값 (BCD로 해석됨)
        ld   b,001h                     ; BAF5  1바이트 = 두 자리
        ld   a,d                        ; BAF7
        add  a,010h                     ; BAF8  그림 오른쪽, x + 10h
        ld   d,a                        ; BAFA
        ld   a,e                        ; BAFB
        add  a,004h                     ; BAFC  그림 위쪽에서 4픽셀 아래
        ld   e,a                        ; BAFE
        call draw_bcd_digits            ; BAFF  개수 두 자리
        pop  de                         ; BB02

; 임시 아이템 칸을 채워 뱅크 1의 아이템 그림 루틴에 넘긴다.
b06_L_BB03:
        ld   hl,g_scratch               ; BB03  임시 아이템 칸 E800h
        ld   a,e                        ; BB06
        ld   (0e802h),a                 ; BB07  +2 = 화면 y
        ld   a,d                        ; BB0A
        ld   (0e803h),a                 ; BB0B  +3 = 화면 x
        jp   item_state2_show_icon      ; BB0E  번호에 맞는 16x16 그림을 그림

; ---- tbl_item_info_pos   BB11h-BB68h  (파일 0DB11h, 88바이트)
; 아이템 정보 화면의 그림 위치. {y, x} 2바이트씩 44개, 색인 = 아이템 번호 - 1. 앞의 41개만 읽는다.
; x = 00h는 표시하지 않음, x의 bit0 = 1은 개수 없이 그림만 그림을 뜻한다. 읽는 곳: item_info_draw_one_item.
; 개수도 쓰는 것: 01h, 04h, 09h, 0Ah, 0Bh. 그림만: 0Eh, 10h~20h(영목), 24h~28h(구슬).
tbl_item_info_pos:
        db 38h,1Ah,38h,00h,23h,00h,38h,5Ah      ; BB11  아이템 01h~04h (01h와 04h만 표시)
        db 23h,00h,38h,00h,38h,00h,38h,00h      ; BB19  아이템 05h~08h (모두 표시하지 않음)
        db 4Dh,1Ah,4Dh,42h,4Dh,6Ah,4Dh,00h      ; BB21  아이템 09h~0Ch (0Ch는 표시하지 않음)
        db 38h,00h,38h,43h,23h,00h,38h,83h      ; BB29  아이템 0Dh~10h (0Eh와 10h만 표시)
        db 38h,93h,38h,0A3h,38h,0B3h,38h,0C3h   ; BB31  아이템 11h~14h
        db 38h,0D3h,62h,83h,62h,93h,62h,0A3h    ; BB39  아이템 15h~18h
        db 62h,0B3h,62h,0C3h,62h,0D3h,4Dh,93h   ; BB41  아이템 19h~1Ch
        db 4Dh,0A3h,4Dh,0B3h,4Dh,0C3h,4Dh,0D3h  ; BB49  아이템 1Dh~20h
        db 4Dh,00h,4Dh,00h,4Dh,00h,62h,23h      ; BB51
        db 62h,33h,62h,43h,62h,53h,62h,63h      ; BB59
        db 62h,00h,62h,00h,62h,00h,62h,00h      ; BB61

; ---- message_screen_update   BB69h  (파일 0DB69h)
; 상태 18: 조각상의 메시지 창. 단계 0 창 열기 → 1 한 틱에 한 글자씩 표시 → 2 이상 키를 기다려 닫기.
; 입력: B = g_substate, g_message_no. 파괴: 모든 주 레지스터. 호출: 뱅크 0 state18_message(4675h).
; 메시지 번호는 조각상(뱅크 2 95B1h)과, 구슬이 모자란 스테이지 6 보스 입구(뱅크 3 B077h, 40번)가 넣는다.
message_screen_update:
        ld   a,b                        ; BB69
        dec  a                          ; BB6A
        jp   z,b06_L_BBBF               ; BB6B  단계 1: 글자 표시
        jp   p,b06_L_BD0C               ; BB6E  단계 2 이상: 닫기 대기. 단계 0은 음수라 통과
        call load_message_window_tiles  ; BB71  창에 넣을 그림의 타일을 올림 (지역 타일을 덮어 씀)
        ld   hl,01720h                  ; BB74  창의 왼쪽 위: x = 17h, y = 20h
        ld   de,01018h                  ; BB77  가려질 화면을 페이지 1의 x = 10h, y = 18h에 보관
        ld   a,0cch                     ; BB7A  색 12로 채운 바탕(테두리가 됨)
        ld   bc,0d060h                  ; BB7C  폭 D0h, 높이 60h
        call popup_window_open_at_de    ; BB7F
        ld   a,0ffh                     ; BB82  색 15로 안쪽을 채움
        ld   hl,01923h                  ; BB84  테두리에서 안으로: x = 19h, y = 23h
        ld   bc,0ca5ah                  ; BB87  폭 CAh, 높이 5Ah
        call fill_rect_scrolled         ; BB8A
        call message_box_init           ; BB8D  첫 글자부터 표시하도록 준비
        call next_substate              ; BB90  다음 틱부터 단계 1
        call sprites_disable            ; BB93  창을 가리지 않게 스프라이트를 끔
        ld   hl,g_probes                ; BB96  32x32칸 타일 버퍼로 빌려 쓰는 영역 EA00h
        ld   bc,003ffh                  ; BB99  400h바이트를 0(빈칸)으로
        call mem_clear_bc_plus_1        ; BB9C
        ld   hl,tilemap_message_window  ; BB9F  글 위쪽에 놓을 그림의 타일 배치
        ld   de,04728h                  ; BBA2  x = 47h, y = 28h → 8열, 5행
        ld   bc,01006h                  ; BBA5  가로 16칸, 세로 6칸
        call copy_tile_rect_to_buffer_ea00; BBA8  EA00h 버퍼에 배치를 넣음
        ld   de,00808h                  ; BBAB  여기의 DE와 BC는 아래 루틴이 쓰지 않음
        ld   bc,01006h                  ; BBAE
        ld   hl,palette_b05_9E18        ; BBB1  메시지 창의 색 7, 11, 12 (뱅크 5)
        call palette_load_list_banked4  ; BBB4
        call draw_buffer_ea00_screen    ; BBB7  버퍼에서 0이 아닌 칸만 화면에 그림
        ld   a,034h                     ; BBBA  34h = 창을 여는 효과음
        jp   sound_request              ; BBBC

; 메시지 창 단계 1: 원문을 E800h에 펼친 뒤, 이번 틱에 보일 글자 하나를 그린다.
; 매 틱 처음부터 다시 펼치고 다시 센다.
b06_L_BBBF:
        ld   a,078h                     ; BBBF  78h = 120. 상태 18에는 이 값을 줄이는 코드가 없음
        ld   (g_state_timer),a          ; BBC1
        ld   a,(g_message_no)           ; BBC4  메시지 번호 = (스테이지-1)*8 + 조각상 번호
        ld   hl,tbl_message_ptr         ; BBC7
        call read_word_table_hl         ; BBCA  HL = 메시지 원문
        call text_expand_to_e800        ; BBCD  낱말 코드를 풀어 E800h로
        jr   b06_L_BC13                 ; BBD0  글자 그리기로

; ---- text_expand_to_e800   BBD2h  (파일 0DBD2h)
; 메시지 원문을 펼쳐 g_scratch(E800h)에 넣고 끝에 FFh를 붙인다.
; 입력: HL = 원문. 파괴: AF, DE, HL. 호출: 메시지 창 단계 1.
text_expand_to_e800:
        ld   de,g_scratch               ; BBD2  펼친 글을 놓을 곳
        call text_expand_tokens         ; BBD5
        ld   a,0ffh                     ; BBD8  끝 표시
        ld   (de),a                     ; BBDA
        ret                             ; BBDB

; ---- text_expand_tokens   BBDCh  (파일 0DBDCh)
; FFh가 나올 때까지 복사하면서 C0h 이상의 바이트는 사전의 낱말로 펼친다.
; 입력: HL = 원문, DE = 쓸 곳. 출력: DE = 다음에 쓸 곳. FFh는 복사하지 않는다. 파괴: AF, HL.
; 호출: text_expand_to_e800, 그리고 text_expand_dictionary_word가 되부른다(낱말 안에 낱말이 올 수 있음).
text_expand_tokens:
        ld   a,(hl)                     ; BBDC
        cp   0ffh                       ; BBDD  글의 끝인가
        ret  z                          ; BBDF
        inc  hl                         ; BBE0
        cp   0c0h                       ; BBE1  C0h 이상이면 carry가 0
        call nc,text_expand_dictionary_word; BBE3  낱말을 펼쳐 씀. carry 0으로 돌아옴
        jr   nc,text_expand_tokens      ; BBE6  낱말이었으면 다음 바이트로
        ld   (de),a                     ; BBE8  보통 글자와 제어 코드는 그대로 복사
        inc  de                         ; BBE9
        jr   text_expand_tokens         ; BBEA

; ---- text_expand_dictionary_word   BBECh  (파일 0DBECh)
; 낱말 코드(C0h~D2h) 하나를 사전에서 찾아 펼친다.
; 입력: A = 낱말 코드, DE = 쓸 곳. 출력: DE = 다음에 쓸 곳, carry = 0. HL 보존. 파괴: AF.
; 호출: text_expand_tokens.
text_expand_dictionary_word:
        push hl                         ; BBEC  원문의 읽기 위치를 보존
        push de                         ; BBED
        sub  0c0h                       ; BBEE  사전 색인 = 코드 - C0h
        ld   hl,tbl_dictionary_ptr      ; BBF0
        call read_word_table_hl         ; BBF3  HL = 낱말 문자열. DE가 바뀔 수 있어 앞에서 보존
        pop  de                         ; BBF6
        call text_expand_tokens         ; BBF7  낱말 안의 낱말까지 펼침(재귀)
        pop  hl                         ; BBFA
        or   a                          ; BBFB  carry = 0. 호출자가 낱말 처리였음을 알게 함
        ret                             ; BBFC

; ---- message_box_init   BBFDh  (파일 0DBFDh)
; 메시지 창의 표시 글자 수를 1로 하고, 아래로 이어져 글 영역을 정한다.
; 파괴: BC. 호출: 메시지 창 단계 0.
message_box_init:
        ld   bc,00001h                  ; BBFD  첫 틱에는 한 글자까지
        ld   (g_msg_char_count),bc      ; BC00

; ---- message_box_set_window   BC04h  (파일 0DC04h)
; 메시지의 글 영역을 정한다: 왼쪽 05h열, 폭 16h칸, 위 0Bh행, 높이 4줄.
; 파괴: BC. 호출: b06_L_BC13과 제어 코드 7Eh 처리. message_box_init에서도 이어진다.
message_box_set_window:
        ld   bc,01605h                  ; BC04  하위 = 왼쪽 열 05h, 상위 = 폭 16h
        ld   (g_msg_win_left),bc        ; BC07  g_msg_win_left와 g_msg_win_width
        ld   bc,0040bh                  ; BC0B  하위 = 위쪽 행 0Bh, 상위 = 높이 04h
        ld   (g_msg_win_top),bc         ; BC0E  g_msg_win_top과 g_msg_win_height
        ret                             ; BC12

; 펼친 글을 처음부터 세어 g_msg_char_count번째 글자까지 커서를 옮기고, 그 글자만 그린다.
; D = 글자 열, E = 글자 행, BC = 센 글자 수. 글이 끝나면 다음 단계로 넘어간다.
b06_L_BC13:
        call message_box_set_window     ; BC13
        ld   bc,00000h                  ; BC16  센 글자 수
        ld   a,(g_msg_win_left)         ; BC19
        dec  a                          ; BC1C  커서는 먼저 움직이고 그리므로 한 칸 왼쪽에서 시작
        ld   d,a                        ; BC1D
        ld   a,(g_msg_win_top)          ; BC1E
        ld   e,a                        ; BC21  첫 줄
        ld   hl,g_scratch               ; BC22  펼친 글
b06_L_BC25:
        push bc                         ; BC25
        call message_next_char          ; BC26  글자 하나만큼 커서를 옮김
        pop  bc                         ; BC29
        call c,message_end_next_substate_or_trap; BC2A  carry = 글의 끝(A = 0)이거나 영역이 가득 참(A = 1)
        inc  bc                         ; BC2D
        or   a                          ; BC2E  아래 뺄셈을 위해 carry를 0으로
        push hl                         ; BC2F
        ld   hl,(g_msg_char_count)      ; BC30  이번 틱에 그릴 글자의 번호
        sbc  hl,bc                      ; BC33
        pop  hl                         ; BC35
        jr   nz,b06_L_BC25              ; BC36  아직 그 글자가 아님
        inc  bc                         ; BC38  다음 틱에는 한 글자 더
        ld   (g_msg_char_count),bc      ; BC39
        cp   07eh                       ; BC3D  A는 글자가 아니라 커서 계산의 나머지라서 7Eh가 될 수 없음
        jr   z,b06_L_BC86               ; BC3F  그래서 영역 지우기로는 가지 않음
        ld   a,(g_msg_win_top)          ; BC41  몇째 줄인지 구함
        sub  e                          ; BC44
        neg                             ; BC45  줄 번호 = 현재 행 - 위쪽 행
        add  a,a                        ; BC47  4배
        add  a,a                        ; BC48
        ld   c,a                        ; BC49
        add  a,a                        ; BC4A  8배
        add  a,c                        ; BC4B  줄 간격 = 12픽셀
        ld   e,a                        ; BC4C
        ld   a,(g_msg_win_top)          ; BC4D
        add  a,a                        ; BC50  위쪽 행 * 8 = 픽셀
        add  a,a                        ; BC51
        add  a,a                        ; BC52
        add  a,e                        ; BC53
        ld   e,a                        ; BC54  E = 화면 y
        ld   a,d                        ; BC55
        add  a,a                        ; BC56  열 * 8
        add  a,a                        ; BC57
        add  a,a                        ; BC58
        ld   d,a                        ; BC59  D = 화면 x
        dec  hl                         ; BC5A  방금 처리한 글자로 되돌아감
        ld   a,(hl)                     ; BC5B
        cp   080h                       ; BC5C  80h 이상은 한자 그림
        jr   nc,b06_L_BC65              ; BC5E
        add  a,030h                     ; BC60  메시지 글자 코드 + 30h = 글꼴의 문자 코드
        jp   draw_char_scrolled         ; BC62  글자 하나를 그리고 끝

; 80h 이상의 글자: 16x16 한자 그림을 복사한다. 두 칸을 차지하며 커서는 둘째 칸에 있다.
b06_L_BC65:
        sub  080h                       ; BC65  그림 번호
        push de                         ; BC67
        call tile16_index_to_sheet_xy   ; BC68  원본 그림 시트에서의 위치
        ex   de,hl                      ; BC6B  HL = 원본 위치
        pop  de                         ; BC6C
        ld   a,d                        ; BC6D
        sub  008h                       ; BC6E  첫째 칸으로 8픽셀 왼쪽
        ld   d,a                        ; BC70
        ld   a,e                        ; BC71
        sub  004h                       ; BC72  줄 가운데에 맞게 4픽셀 위
        ld   e,a                        ; BC74
        ld   a,048h                     ; BC75  48h = 색 0은 건너뛰는 복사 방식
        ld   bc,01010h                  ; BC77  16x16 픽셀
        jp   vdp_copy_logical_scrolled  ; BC7A

; ---- message_end_next_substate_or_trap   BC7Dh  (파일 0DC7Dh)
; message_next_char가 carry로 돌아왔을 때의 처리.
; 입력: A = 0이면 글의 끝, 1이면 영역이 가득 참. 가득 차면 제자리에서 무한 반복한다(게임이 멈춤).
; 지금 있는 메시지는 모두 3줄이라 멈추는 일은 없다. 호출: BC2Ah.
message_end_next_substate_or_trap:
        dec  a                          ; BC7D  A가 1이었는가
        jr   z,b06_L_BC84               ; BC7E  영역이 넘침
        pop  hl                         ; BC80  BC2Ah로 돌아갈 주소를 버림
        jp   next_substate              ; BC81  단계 2(닫기 대기)로. 메시지 창의 호출자로 돌아감
b06_L_BC84:
        jr   b06_L_BC84                 ; BC84  무한 반복

; 글 영역 전체를 색 0으로 지운다. 제어 코드 7Eh용이지만 BC3Fh의 조건이 맞을 수 없어 실행되지 않는다.
b06_L_BC86:
        ld   a,(g_msg_win_left)         ; BC86  왼쪽 열
        add  a,a                        ; BC89  8배 = 픽셀
        add  a,a                        ; BC8A
        add  a,a                        ; BC8B
        ld   h,a                        ; BC8C  H = 픽셀 x
        ld   a,(g_msg_win_top)          ; BC8D
        add  a,a                        ; BC90  8배 = 픽셀
        add  a,a                        ; BC91
        add  a,a                        ; BC92
        ld   l,a                        ; BC93  L = y (세로 스크롤을 더하지 않음)
        ld   a,(g_msg_win_width)        ; BC94
        add  a,a                        ; BC97  8배 = 픽셀
        add  a,a                        ; BC98
        add  a,a                        ; BC99
        ld   b,a                        ; BC9A  B = 폭
        ld   a,(g_msg_win_height)       ; BC9B
        add  a,a                        ; BC9E  8배 = 픽셀
        add  a,a                        ; BC9F
        add  a,a                        ; BCA0
        ld   c,a                        ; BCA1  C = 높이
        ld   d,000h                     ; BCA2  색 0
        jp   vdp_fill_rect              ; BCA4

; ---- message_next_char   BCA7h  (파일 0DCA7h)
; 펼친 글에서 글자 하나를 읽고 그 글자 자리로 커서를 옮긴다.
; 입력: HL = 읽을 위치, D/E = 커서. 출력: HL, D/E 갱신, carry = 1이면 A = 0(끝) 또는 1(영역이 가득 참).
; 제어 코드: 7Eh 처음 위치로, 7Fh 줄바꿈, FFh 끝. 80h 이상은 두 칸짜리 한자 그림이다.
; 20h는 직전 글자가 영역의 첫 열에 놓였을 때만 건너뛴다. 줄 앞의 20h를 모두 건너뛰는 것은 아니다.
; 호출: BC26h.
message_next_char:
        ld   a,(hl)                     ; BCA7
        inc  hl                         ; BCA8
        cp   07eh                       ; BCA9  7Eh: 영역 처음으로
        jr   z,b06_L_BCDF               ; BCAB
        cp   07fh                       ; BCAD  7Fh: 줄바꿈
        jr   z,b06_L_BCD4               ; BCAF
        cp   0ffh                       ; BCB1  FFh: 글의 끝
        jr   z,b06_L_BCD1               ; BCB3
        cp   080h                       ; BCB5  80h 이상: 두 칸 글자
        jr   nc,b06_L_BCC5              ; BCB7
        cp   020h                       ; BCB9  20h인가
        jr   nz,message_advance_cursor_check_full; BCBB  보통 글자는 한 칸 옮김
        ld   a,(g_msg_win_left)         ; BCBD
        cp   d                          ; BCC0  커서가 아직 첫 열에 있는가
        jr   nz,message_advance_cursor_check_full; BCC1  아니면 보통 글자처럼 처리
        jr   message_next_char          ; BCC3  건너뛰고 다음 글자

; 두 칸 글자: 커서를 두 번 옮긴다(한 번은 호출, 한 번은 아래로 이어져서).
; 첫 이동에서 영역이 가득 차도 그 carry는 둘째 이동이 덮어써서 알 수 없다.
b06_L_BCC5:
        call message_advance_cursor_check_full; BCC5  첫째 칸

; ---- message_advance_cursor_check_full   BCC8h  (파일 0DCC8h)
; 커서를 한 칸 옮긴다. 영역이 가득 찼으면 A = 1, carry = 1로 돌아간다.
; 입력/출력: D/E = 커서. HL 보존. 파괴: AF. 호출: message_next_char(이어지기도 함).
message_advance_cursor_check_full:
        push hl                         ; BCC8
        call message_cursor_advance     ; BCC9
        pop  hl                         ; BCCC
        ret  nc                         ; BCCD  아직 자리가 있음
        ld   a,001h                     ; BCCE  1 = 넘침 표시. carry는 그대로 1
        ret                             ; BCD0

; FFh: 글의 끝을 알린다.
b06_L_BCD1:
        xor  a                          ; BCD1  A = 0은 끝이라는 뜻
        scf                             ; BCD2  carry = 1: 더 그릴 글자가 없음
        ret                             ; BCD3

; 7Fh: 줄바꿈. 커서를 오른쪽 끝 바깥에 두어 다음 글자가 아랫줄 첫 열로 가게 한다.
b06_L_BCD4:
        push hl                         ; BCD4
        ld   hl,g_msg_win_left          ; BCD5  왼쪽 열
        ld   a,(hl)                     ; BCD8
        inc  hl                         ; BCD9  바로 뒤 바이트 = 폭
        add  a,(hl)                     ; BCDA
        ld   d,a                        ; BCDB  D = 왼쪽 + 폭
        pop  hl                         ; BCDC
        jr   message_next_char          ; BCDD  줄바꿈 다음 글자를 이어서 처리

; 7Eh: 커서를 영역의 처음으로 되돌린다. 지금 있는 메시지에는 쓰이지 않는다.
b06_L_BCDF:
        call message_box_set_window     ; BCDF
        ld   bc,00000h                  ; BCE2  호출자가 BC를 복원하므로 효과 없음
        ld   a,(g_msg_win_left)         ; BCE5
        dec  a                          ; BCE8  첫 글자 바로 왼쪽
        ld   d,a                        ; BCE9
        ld   a,(g_msg_win_top)          ; BCEA
        ld   e,a                        ; BCED
        ret                             ; BCEE  carry = 0. A에는 위쪽 행 0Bh가 남음

; ---- message_cursor_advance   BCEFh  (파일 0DCEFh)
; 커서를 오른쪽으로 한 칸 옮기고, 폭을 넘으면 다음 줄 첫 열로 보낸다.
; 입력/출력: D = 열, E = 행. 출력: carry = 1이면 아래로도 넘쳐 왼쪽 위로 되돌렸음. 파괴: A, HL.
; 호출: message_advance_cursor_check_full.
message_cursor_advance:
        inc  d                          ; BCEF  다음 열
        ld   a,d                        ; BCF0
        ld   hl,g_msg_win_left          ; BCF1
        sub  (hl)                       ; BCF4  영역 안에서의 열
        inc  hl                         ; BCF5
        cp   (hl)                       ; BCF6  폭과 비교
        ccf                             ; BCF7  carry = 폭을 벗어남
        ret  nc                         ; BCF8  같은 줄에 자리가 있음
        ld   a,(g_msg_win_left)         ; BCF9
        ld   d,a                        ; BCFC  첫 열로
        inc  e                          ; BCFD  다음 줄
        ld   a,e                        ; BCFE
        inc  hl                         ; BCFF
        sub  (hl)                       ; BD00  영역 안에서의 줄
        inc  hl                         ; BD01
        cp   (hl)                       ; BD02  높이와 비교
        ccf                             ; BD03  carry = 높이를 벗어남
        ret  nc                         ; BD04  새 줄에 자리가 있음
        dec  hl                         ; BD05  HL을 위쪽 행으로
        ld   e,(hl)                     ; BD06  E = 첫 줄
        dec  hl                         ; BD07  HL을 왼쪽 열로
        dec  hl                         ; BD08
        ld   d,(hl)                     ; BD09  D = 첫 열
        scf                             ; BD0A  영역이 가득 찼음
        ret                             ; BD0B

; 메시지 창 단계 2: 입력이 들어오면 창을 닫고 플레이로 돌아간다.
; 타이머가 0이고 데모 중이면 입력 없이 닫는 분기가 있으나, 상태 18에서 타이머를 줄이는 코드를 찾지 못했다.
b06_L_BD0C:
        ld   a,(g_state_timer)          ; BD0C
        or   a                          ; BD0F  단계 1이 넣은 78h가 남아 있는가
        jr   nz,b06_L_BD19              ; BD10  남아 있으면 입력을 확인
        ld   a,(g_flags)                ; BD12
        and  001h                       ; BD15  bit0 = 데모 재생 중
        jr   nz,b06_L_BD1E              ; BD17  데모면 바로 닫음
b06_L_BD19:
        ld   a,(g_input_pressed)        ; BD19  새로 눌린 입력
        or   a                          ; BD1C
        ret  z                          ; BD1D  없으면 계속 표시
b06_L_BD1E:
        ld   hl,01720h                  ; BD1E  창의 왼쪽 위
        ld   de,01018h                  ; BD21  보관해 둔 페이지 1의 위치
        ld   bc,0d060h                  ; BD24  폭 D0h, 높이 60h
        call popup_window_close_from_de ; BD27  가려진 화면을 되돌림. 스크롤 정지 요청도 끔
        call load_area_palettes         ; BD2A  메시지 창이 바꾼 색을 되돌림
        call sprites_enable             ; BD2D
        call reload_font_and_area_tiles ; BD30  덮어 쓴 글꼴과 지역 타일을 다시 올림
        xor  a                          ; BD33
        ld   (g_message_no),a           ; BD34  메시지 번호를 지움
        ld   hl,00005h                  ; BD37  상태 5(플레이), 하위 상태 0
        ld   (g_state),hl               ; BD3A  워드로 써서 g_substate도 함께 지움
        ret                             ; BD3D

; ---- tilemap_message_window   BD3Eh-BD9Dh  (파일 0DD3Eh, 96바이트)
; 메시지 창 위쪽 그림의 타일 배치. 가로 16칸 x 세로 6칸, 0은 빈칸.
; 읽는 곳: message_screen_update(BB9Fh). copy_tile_rect_to_buffer_ea00으로 EA00h 버퍼에 옮긴다.
tilemap_message_window:
        db 00h,00h,00h,00h,00h,00h,00h,01h,02h,03h,04h,05h,06h,07h,08h,09h          ; BD3E  1행
        db 0Ah,0Bh,00h,00h,00h,00h,0Ch,0Dh,0Eh,0Fh,10h,11h,12h,00h,13h,14h          ; BD4E  2행
        db 15h,16h,17h,18h,00h,19h,1Ah,1Bh,1Ch,1Dh,1Eh,1Fh,20h,21h,22h,23h          ; BD5E  3행
        db 00h,45h,24h,25h,26h,27h,28h,29h,2Ah,2Bh,2Ch,2Dh,2Eh,2Fh,30h,00h          ; BD6E  4행
        db 00h,46h,31h,32h,33h,34h,35h,36h,37h,38h,39h,3Ah,3Bh,3Ch,3Dh,00h          ; BD7E  5행
        db 00h,00h,00h,00h,00h,00h,00h,3Eh,3Fh,40h,41h,42h,43h,44h,00h,00h          ; BD8E  6행

; ---- tbl_dictionary_ptr   BD9Eh-BDC3h  (파일 0DD9Eh, 38바이트)
; 메시지에 쓰는 낱말의 주소표. 워드 19개, 색인 = 낱말 코드 - C0h. 읽는 곳: text_expand_dictionary_word.
; 글자 코드: 30h부터 あいうえお 순서의 히라가나, 62h 탁점, 64h 쉼표, 65h 마침표. 탁점은 한 칸을 따로 쓴다.
tbl_dictionary_ptr:
        dw dictionary_text_00           ; BD9E  [C0h] がおうよ、
        dw dictionary_text_01           ; BDA0  [C1h] もん
        dw dictionary_text_02           ; BDA2  [C2h] れいぼく
        dw dictionary_text_03           ; BDA4  [C3h] のもんをとおるためには、
        dw dictionary_text_04           ; BDA6  [C4h] をたおし、
        dw dictionary_text_05           ; BDA8  [C5h] のれいぼくをてに
        dw dictionary_text_06           ; BDAA  [C6h] いれなければなりません。
        dw dictionary_text_07           ; BDAC  [C7h] さあ、おゆきなさい。
        dw dictionary_text_08           ; BDAE  [8] 토큰 C8h
        dw dictionary_text_09           ; BDB0  [9] 토큰 C9h
        dw dictionary_text_10           ; BDB2  [10] 토큰 CAh
        dw dictionary_text_11           ; BDB4  [11] 토큰 CBh
        dw dictionary_text_12           ; BDB6  [12] 토큰 CCh
        dw dictionary_text_13           ; BDB8  [13] 토큰 CDh
        dw dictionary_text_14           ; BDBA  [14] 토큰 CEh
        dw dictionary_text_15           ; BDBC  [15] 토큰 CFh
        dw dictionary_text_16           ; BDBE  [16] 토큰 D0h
        dw dictionary_text_17           ; BDC0  [17] 토큰 D1h
        dw dictionary_text_18           ; BDC2  [18] 토큰 D2h

; ---- dictionary_text_00   BDC4h-BDCAh  (파일 0DDC4h, 7바이트)
; 낱말 C0h: がおうよ、 (아왕이여,)
dictionary_text_00:
        db 35h,62h,34h,32h,55h,64h      ; BDC4  「がおうよ、」
        db 0FFh                         ; BDCA

; ---- dictionary_text_01   BDCBh-BDCDh  (파일 0DDCBh, 3바이트)
; 낱말 C1h: もん (문)
dictionary_text_01:
        db 52h,5Dh                      ; BDCB  「もん」
        db 0FFh                         ; BDCD

; ---- dictionary_text_02   BDCEh-BDD3h  (파일 0DDCEh, 6바이트)
; 낱말 C2h: れいぼく (영목)
dictionary_text_02:
        db 59h,31h,4Dh,62h,37h          ; BDCE  「れいぼく」
        db 0FFh                         ; BDD3

; ---- dictionary_text_03   BDD4h-BDDCh  (파일 0DDD4h, 9바이트)
; 낱말 C3h: のもんをとおるためには、 (~의 문을 지나려면). 안에 낱말 C1h, CCh를 쓴다.
dictionary_text_03:
        db 48h,0C1h,5Ch,43h,34h,58h,0CCh,64h    ; BDD4  「の[C1]をとおる[CC]、」
        db 0FFh                         ; BDDC

; ---- dictionary_text_04   BDDDh-BDE2h  (파일 0DDDDh, 6바이트)
; 낱말 C4h: をたおし、 (~을 쓰러뜨리고)
dictionary_text_04:
        db 5Ch,3Fh,34h,3Bh,64h          ; BDDD  「をたおし、」
        db 0FFh                         ; BDE2

; ---- dictionary_text_05   BDE3h-BDE8h  (파일 0DDE3h, 6바이트)
; 낱말 C5h: のれいぼくをてに (~의 영목을 손에). 안에 낱말 C2h를 쓴다.
dictionary_text_05:
        db 48h,0C2h,5Ch,42h,45h         ; BDE3  「の[C2]をてに」
        db 0FFh                         ; BDE8

; ---- dictionary_text_06   BDE9h-BDF6h  (파일 0DDE9h, 14바이트)
; 낱말 C6h: いれなければなりません。 (넣어야 합니다)
dictionary_text_06:
        db 31h,59h,44h,38h,59h,49h,62h,44h,57h,4Eh,3Dh,5Dh,65h          ; BDE9  「いれなければなりません。」
        db 0FFh                         ; BDF6

; ---- dictionary_text_07   BDF7h-BE01h  (파일 0DDF7h, 11바이트)
; 낱말 C7h: さあ、おゆきなさい。 (자, 가거라)
dictionary_text_07:
        db 3Ah,30h,64h,34h,54h,36h,44h,3Ah,31h,65h          ; BDF7  「さあ、おゆきなさい。」
        db 0FFh                         ; BE01

; ---- dictionary_text_08   BE02h-BE0Ch  (파일 0DE02h, 11바이트)
; 낱말 C8h: にまわりこみなさい。 (~으로 돌아 들어가라)
dictionary_text_08:
        db 45h,4Eh,5Bh,57h,39h,4Fh,44h,3Ah,31h,65h          ; BE02  「にまわりこみなさい。」
        db 0FFh                         ; BE0C

; ---- dictionary_text_09   BE0Dh-BE12h  (파일 0DE0Dh, 6바이트)
; 낱말 C9h: ところで (곳에서). 이 코드를 쓰는 메시지나 낱말은 없다. 메시지 1, 3은 글자를 그대로 적었다.
dictionary_text_09:
        db 43h,39h,5Ah,42h,62h          ; BE0D  「ところで」
        db 0FFh                         ; BE12

; ---- dictionary_text_10   BE13h-BE17h  (파일 0DE13h, 5바이트)
; 낱말 CAh: ひだり (왼쪽)
dictionary_text_10:
        db 4Ah,3Fh,62h,57h              ; BE13  「ひだり」
        db 0FFh                         ; BE17

; ---- dictionary_text_11   BE18h-BE1Ah  (파일 0DE18h, 3바이트)
; 낱말 CBh: ぬま (늪)
dictionary_text_11:
        db 46h,4Eh                      ; BE18  「ぬま」
        db 0FFh                         ; BE1A

; ---- dictionary_text_12   BE1Bh-BE1Fh  (파일 0DE1Bh, 5바이트)
; 낱말 CCh: ためには (~하려면). 낱말 C3h와 CFh 안에서 쓴다.
dictionary_text_12:
        db 3Fh,51h,45h,49h              ; BE1B  「ためには」
        db 0FFh                         ; BE1F

; ---- dictionary_text_13   BE20h-BE28h  (파일 0DE20h, 9바이트)
; 낱말 CDh: のれいぼくをもつている (~의 영목을 가지고 있다). 안에 낱말 C2h를 쓴다.
dictionary_text_13:
        db 48h,0C2h,5Ch,52h,41h,42h,31h,58h     ; BE20  「の[C2]をもつている」
        db 0FFh                         ; BE28

; ---- dictionary_text_14   BE29h-BE2Ch  (파일 0DE29h, 4바이트)
; 낱말 CEh: なら、 (~라면)
dictionary_text_14:
        db 44h,56h,64h                  ; BE29  「なら、」
        db 0FFh                         ; BE2C

; ---- dictionary_text_15   BE2Dh-BE34h  (파일 0DE2Dh, 8바이트)
; 낱말 CFh: もんをとおるためには、 (문을 지나려면). 안에 낱말 C1h, CCh를 쓴다.
dictionary_text_15:
        db 0C1h,5Ch,43h,34h,58h,0CCh,64h        ; BE2D  「[C1]をとおる[CC]、」
        db 0FFh                         ; BE34

; ---- dictionary_text_16   BE35h-BE39h  (파일 0DE35h, 5바이트)
; 낱말 D0h: このさき (이 앞)
dictionary_text_16:
        db 39h,48h,3Ah,36h              ; BE35  「このさき」
        db 0FFh                         ; BE39

; ---- dictionary_text_17   BE3Ah-BE3Dh  (파일 0DE3Ah, 4바이트)
; 낱말 D1h: みぎ (오른쪽)
dictionary_text_17:
        db 4Fh,36h,62h                  ; BE3A  「みぎ」
        db 0FFh                         ; BE3D

; ---- dictionary_text_18   BE3Eh-BE42h  (파일 0DE3Eh, 5바이트)
; 낱말 D2h: ひつよう (필요)
dictionary_text_18:
        db 4Ah,41h,55h,32h              ; BE3E  「ひつよう」
        db 0FFh                         ; BE42

; ---- tbl_message_ptr   BE43h-BEA2h  (파일 0DE43h, 96바이트)
; 메시지 원문의 주소표. 워드 48개, 색인 = g_message_no = (스테이지 - 1) * 8 + 조각상 번호.
; 0000h는 쓰지 않는 번호다. 있는 것은 0~3, 8, 9, 16, 24, 32, 33, 40번. 읽는 곳: 메시지 창 단계 1(BBC7h).
tbl_message_ptr:
        dw message_text_00              ; BE43  [0] 스테이지 1: 天의 문
        dw message_text_01              ; BE45  [1] 늪을 넘은 곳에서 왼쪽
        dw message_text_02              ; BE47  [2] 문과 같은 이름의 영목
        dw message_text_03              ; BE49  [3] 이 앞의 늪에서 왼쪽
        dw 0000h                        ; BE4B  [4] 없음
        dw 0000h                        ; BE4D  [5] 없음
        dw 0000h                        ; BE4F  [6] 없음
        dw 0000h                        ; BE51  [7] 없음
        dw message_text_08              ; BE53  [8] 스테이지 2
        dw message_text_09              ; BE55  [9] 스테이지 2
        dw 0000h                        ; BE57  [10] 스테이지 2
        dw 0000h                        ; BE59  [11] 스테이지 2
        dw 0000h                        ; BE5B  [12] 스테이지 2
        dw 0000h                        ; BE5D  [13] 스테이지 2
        dw 0000h                        ; BE5F  [14] 스테이지 2
        dw 0000h                        ; BE61  [15] 스테이지 2
        dw message_text_16              ; BE63  [16] 스테이지 3
        dw 0000h                        ; BE65  [17] 스테이지 3
        dw 0000h                        ; BE67  [18] 스테이지 3
        dw 0000h                        ; BE69  [19] 스테이지 3
        dw 0000h                        ; BE6B  [20] 스테이지 3
        dw 0000h                        ; BE6D  [21] 스테이지 3
        dw 0000h                        ; BE6F  [22] 스테이지 3
        dw 0000h                        ; BE71  [23] 스테이지 3
        dw message_text_24              ; BE73  [24] 스테이지 4
        dw 0000h                        ; BE75  [25] 스테이지 4
        dw 0000h                        ; BE77  [26] 스테이지 4
        dw 0000h                        ; BE79  [27] 스테이지 4
        dw 0000h                        ; BE7B  [28] 스테이지 4
        dw 0000h                        ; BE7D  [29] 스테이지 4
        dw 0000h                        ; BE7F  [30] 스테이지 4
        dw 0000h                        ; BE81  [31] 스테이지 4
        dw message_text_32              ; BE83  [32] 스테이지 5
        dw message_text_33              ; BE85  [33] 스테이지 5
        dw 0000h                        ; BE87  [34] 스테이지 5
        dw 0000h                        ; BE89  [35] 스테이지 5
        dw 0000h                        ; BE8B  [36] 스테이지 5
        dw 0000h                        ; BE8D  [37] 스테이지 5
        dw 0000h                        ; BE8F  [38] 스테이지 5
        dw 0000h                        ; BE91  [39] 스테이지 5
        dw message_text_40              ; BE93  [40] 스테이지 6
        dw 0000h                        ; BE95  [41] 스테이지 6
        dw 0000h                        ; BE97  [42] 스테이지 6
        dw 0000h                        ; BE99  [43] 스테이지 6
        dw 0000h                        ; BE9B  [44] 스테이지 6
        dw 0000h                        ; BE9D  [45] 스테이지 6
        dw 0000h                        ; BE9F  [46] 스테이지 6
        dw 0000h                        ; BEA1  [47] 스테이지 6

; ---- message_text_00   BEA3h-BEAEh  (파일 0DEA3h, 12바이트)
; 메시지 0(스테이지 1): "아왕이여, 天의 문을 지나려면 / 凶鬼를 쓰러뜨리고 天의 영목을 손에 / 넣어야 한다."
; 형식: 히라가나 코드, 80h 이상 한자 그림, C0h 이상 낱말, 7Fh 줄바꿈, FFh 끝. 다른 메시지도 같다.
message_text_00:
        db 0C0h,96h,0C3h,7Fh,89h,9Bh,0C4h,96h,0C5h,7Fh,0C6h ; BEA3  「[C0][그림 16][C3]/[그림 09][그림 1B][C4][그림 16][C5]/[C6]」
        db 0FFh                         ; BEAE

; ---- message_text_08   BEAFh-BEBAh  (파일 0DEAFh, 12바이트)
; 메시지 8(스테이지 2): "아왕이여, 空의 문을 지나려면 / 邪鬼를 쓰러뜨리고 空의 영목을 손에 / 넣어야 한다."
message_text_08:
        db 0C0h,97h,0C3h,7Fh,8Ah,9Bh,0C4h,97h,0C5h,7Fh,0C6h ; BEAF  「[C0][그림 17][C3]/[그림 0A][그림 1B][C4][그림 17][C5]/[C6]」
        db 0FFh                         ; BEBA

; ---- message_text_16   BEBBh-BEC6h  (파일 0DEBBh, 12바이트)
; 메시지 16(스테이지 3): "아왕이여, 水의 문을 지나려면 / 狂鬼를 쓰러뜨리고 水의 영목을 손에 / 넣어야 한다."
message_text_16:
        db 0C0h,98h,0C3h,7Fh,8Bh,9Bh,0C4h,98h,0C5h,7Fh,0C6h ; BEBB  「[C0][그림 18][C3]/[그림 0B][그림 1B][C4][그림 18][C5]/[C6]」
        db 0FFh                         ; BEC6

; ---- message_text_24   BEC7h-BED2h  (파일 0DEC7h, 12바이트)
; 메시지 24(스테이지 4): "아왕이여, 明의 문을 지나려면 / 武鬼를 쓰러뜨리고 明의 영목을 손에 / 넣어야 한다."
message_text_24:
        db 0C0h,99h,0C3h,7Fh,8Ch,9Bh,0C4h,99h,0C5h,7Fh,0C6h ; BEC7  「[C0][그림 19][C3]/[그림 0C][그림 1B][C4][그림 19][C5]/[C6]」
        db 0FFh                         ; BED2

; ---- message_text_32   BED3h-BEDEh  (파일 0DED3h, 12바이트)
; 메시지 32(스테이지 5): "아왕이여, 充의 문을 지나려면 / 邪鬼를 쓰러뜨리고 充의 영목을 손에 / 넣어야 한다."
; 글과 달리 코드에서 充의 영목(아이템 20h)을 주는 것은 스테이지 1(斬)의 보스다.
message_text_32:
        db 0C0h,9Ah,0C3h,7Fh,8Ah,9Bh,0C4h,9Ah,0C5h,7Fh,0C6h ; BED3  「[C0][그림 1A][C3]/[그림 0A][그림 1B][C4][그림 1A][C5]/[C6]」
        db 0FFh                         ; BEDE

; ---- message_text_40   BEDFh-BEFFh  (파일 0DEDFh, 33바이트)
; 메시지 40(스테이지 6): "아왕이여, 怒鬼와 싸우려면 / 마음의 구슬이 다섯 개 필요하다. / 자, 가거라."
; 구슬 다섯 개를 다 갖지 않고 마지막 보스 자리에 가면 뱅크 3 B077h가 띄운다.
message_text_40:
        db 0C0h,8Dh,9Bh,43h,3Fh,3Fh,35h,32h,3Fh,51h,45h,49h,64h,7Fh,39h,39h         ; BEDF  「[C0][그림 0D][그림 1B]とたたかうためには、/ここ」
        db 5Ah,48h,3Fh,4Eh,35h,62h,31h,41h,41h,0D2h,42h,62h,3Ch,65h,7Fh,0C7h        ; BEEF  「ろのたまがいつつ[D2]です。/[C7]」
        db 0FFh                         ; BEFF

; ---- message_text_01   BF00h-BF14h  (파일 0DF00h, 21바이트)
; 메시지 1(스테이지 1): "아왕이여, 斬의 영목을 가지고 있다면 / 이 늪을 넘은 곳에서 왼쪽 / 으로 돌아 들어가라."
message_text_01:
        db 0C0h,88h,0CDh,7Fh,0CEh,39h,48h,0CBh,5Ch,39h,33h,3Fh,43h,39h,5Ah,42h      ; BF00  「[C0][그림 08][CD]/[CE]この[CB]をこえたところて」
        db 62h,0CAh,7Fh,0C8h            ; BF10  「゙[CA]/[C8]」
        db 0FFh                         ; BF14

; ---- message_text_02   BF15h-BF2Eh  (파일 0DF15h, 26바이트)
; 메시지 2(스테이지 1): "아왕이여, 문을 지나려면 문의 / 이름과 같은 영목이 필요하다. / 자, 가거라."
message_text_02:
        db 0C0h,0CFh,0C1h,48h,7Fh,44h,4Eh,33h,43h,34h,44h,3Bh,62h,0C2h,35h,62h      ; BF15  「[C0][CF][C1]の/なまえとおなじ[C2]が」
        db 0D2h,45h,7Fh,44h,57h,4Eh,3Ch,65h,0C7h            ; BF25  「[D2]に/なります。[C7]」
        db 0FFh                         ; BF2E

; ---- message_text_03   BF2Fh-BF40h  (파일 0DF2Fh, 18바이트)
; 메시지 3(스테이지 1): "아왕이여, 斬의 영목을 가지고 있다면 / 이 앞의 늪에서 왼쪽 / 으로 돌아 들어가라."
message_text_03:
        db 0C0h,88h,0CDh,7Fh,0CEh,0D0h,48h,0CBh,48h,43h,39h,5Ah,42h,62h,0CAh,7Fh    ; BF2F  「[C0][그림 08][CD]/[CE][D0]の[CB]のところで[CA]/」
        db 0C8h                         ; BF3F  「[C8]」
        db 0FFh                         ; BF40

; ---- message_text_09   BF41h-BF61h  (파일 0DF41h, 33바이트)
; 메시지 9(스테이지 2): "아왕이여, 凶의 영목을 가지고 있다면 / 이 앞에서 오른쪽으로 꺾어라. / 鬼의 문이 있을 것이다."
message_text_09:
        db 0C0h,89h,0CDh,7Fh,0CEh,0D0h,5Ch,0D1h,45h,4Eh,35h,62h,57h,44h,3Ah,31h     ; BF41  「[C0][그림 09][CD]/[CE][D0]を[D1]にまがりなさい」
        db 65h,7Fh,9Bh,48h,0C1h,35h,62h,30h,58h,49h,3Ch,62h,42h,62h,3Ch,65h         ; BF51  「。/[그림 1B]の[C1]があるはずです。」
        db 0FFh                         ; BF61

; ---- message_text_33   BF62h-BF8Ah  (파일 0DF62h, 41바이트)
; 메시지 33(스테이지 5): "아왕이여, 武의 세계부터는 転 / 과 生을 잘 쓰지 않으면 나아갈 / 수 없다. 자, 가거라."
; 転과 生은 순간이동 블록에 그려진 글자다.
message_text_33:
        db 0C0h,8Ch,48h,3Dh,35h,31h,35h,56h,3Ah,36h,49h,64h,86h,7Fh,43h,87h         ; BF62  「[C0][그림 0C]のせかいからさきは、[그림 06]/と[그림 07]」
        db 5Ch,32h,4Eh,37h,41h,35h,31h,39h,44h,3Ah,44h,38h,59h,49h,62h,3Ch          ; BF72  「をうまくつかいこなさなければす」
        db 3Ch,7Fh,51h,4Eh,3Dh,5Dh,65h,0C7h     ; BF82  「す/めません。[C7]」
        db 0FFh                         ; BF8A

; ---- 자료   BF8Bh-BFFFh  (파일 0DF8Bh, 117바이트)
; 뱅크 6의 남는 자리. FFh 117바이트. 읽는 코드를 찾지 못함.
        ds 117,0FFh                     ; BF8B  FFh로 채운 빈자리

; ---- 뱅크 6 끝
