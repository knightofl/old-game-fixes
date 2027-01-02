# 5단계: 화면(창, 타이틀, 데모, 게임 오버, 엔딩)의 상태 기계. 플레이와 다른 코드 뱅크 묶음(SCR)에 들어간다.
# RAM 배치와 스프라이트 쪽 패치는 phase2_cfg.py를 그대로 쓰고, 화면에서만 쓰는 자리를 더한다.
exec(compile(open(__import__('pathlib').Path(__import__('sys').argv[1]).parent / 'phase2_cfg.py', encoding='utf-8').read(), 'phase2_cfg.py', 'exec'))
ROM = open(src + '/../../Hinotori - Houou Hen (Japan).rom', 'rb').read()
banks = [0, 1, 2, 3, 5, 6, 9, 13, 14]
data_banks = {3: ('boss', 'objA', 'tbl_', 'hopper', 'jumper', 'wander'), 5: ('palette_', 'tbl_palette'), 13: ('tilemap_',), 14: ('demo_', 'tbl_demo')}
export_prefix = 's_'
segs = {'code': 'SCRCODE', 'tab': 'SCRDATA', 'data': 'SCRDATA'}
overlays = {}
root_chain = {}
roots = ['state00_boot_seq', 'state01_title', 'state02_demo', 'state03_play_start', 'state04_stage_setup', 'state05_play', 'state06_rest_check',
         'state07_game_over', 'state08_rest_inc', 'state10_pause', 'state12_ending', 'state13_key_F2', 'state14_key_F4', 'state15_key_F5',
         'state17_key_F3', 'state18_message', 'state_post', 'demo_input_step', 'input_update_from_a',
         'password_check', 'password_init_input_buffer', 'draw_text_list_scrolled', 'fill_rect_scrolled', 'draw_text_run_scrolled', 'draw_char_scrolled']

nops = {'set_bank_A000', 'set_bank_8000', 'map_banks_1_2_3', 'map_banks_1_2_C10C', 'map_banks_4_5_6', 'map_banks_13_14_15', 'map_banks_10_11_12',
        'vdp_wait_command_end', 'nop_game_over_hook', 'noop_hook_area_setup', 'nop_area_load_hook', 'KILBUF',
        'sprites_enable', 'sprites_disable', 'load_weapon_sprite_pattern', 'sprite_table_flip',
        'load_group_tile_sets', 'fill_sprite_patterns_hex_digits', 'load_area_sprite_patterns', 'load_font_tiles', 'load_font_tiles_extra', 'load_common_tiles', 'apply_companion_menu_choices',
        'stage_map_walk_nodes_nodraw', 'stage_map_empty_hook', 'vdp_apply_vscroll', 'vdp_reset_vscroll',
        'reload_all_tile_graphics', 'reload_font_and_area_tiles', 'reload_area_tile_graphics', 'debug_draw_scroll_pos', 'map_setup'}
stubs = {
    'sound_request': 'a', 'sound_request_filtered': 'a', 'rnd_xor': 'ahl',
    'vdp_copy_rect': 'abcdehl', 'vdp_copy_rect_logical': 'abcdehl', 'vdp_fill_rect': 'abcdehl',
    'vdp_copy_rect_wrap_dy': 'abcdehl', 'vdp_copy_rect_wrap_sy': 'abcdehl', 'vdp_copy_logical_wrap_dy': 'abcdehl', 'vdp_fill_rect_wrap_dy': 'abcdehl',
    'screen_disable': '', 'screen_enable': '', 'clear_page0_color_00': '', 'clear_page0_color_ff': '',
    'palette_set': 'abcdehl', 'palette_load_list': 'abcdehl', 'palette_fade_begin': '',
    'play_update': '', 'play_area_setup': '', 'area_load_keep_tiles': '', 'area_load_tiles_and_bgm': '', 'ram_clear': '', 'boot_logo_draw': '',
    'SNSMAT': 'a', 'WRTVDP': 'bc', 'win_save': '', 'hide_all_sprites': '', 'win_restore': '', 'vdp_copy_logical_scrolled': 'abcdehl', 'read_joy_and_keys': '', 'load_tiles_at_block': 'hl', 'load_tiles_at_row': 'hl',  'demo_caption': 'dehl', 'password_keyboard': '', 'pause_menu': '', 'sprite_upload': '',
    'sprite_script_run_banked': 'hl',
}
kernel_stubs = {'sound_request', 'sound_request_filtered', 'rnd_xor', 'palette_set', 'palette_load_list'}
stub_prefix = 'q_'
stub_banked = {n for n in stubs if n.startswith('vdp_')}

# 타일 스크립트 주소 대신 그림 시트 번호 (tools/screens.py의 순서)
values = {'tilescript_area_map': 1, 'tilescript_stage_map': 2, 'tilescript_message_window': 3, 'tilescript_title_a': 4, 'tilescript_title_b': 5,
          'tilescript_title_logo': 6, 'tilescript_ending_picture1': 8, 'tilescript_ending_picture2': 9, 'spritescript_b07_604C': 0}
# 엔딩에 나오는 객체만 옮긴다
import re as _re
_t = open(src + '/bank01.asm', encoding='utf-8').read() + open(src + '/bank02.asm', encoding='utf-8').read() + open(src + '/bank03.asm', encoding='utf-8').read()
force_unmapped = set(_re.findall(r'\bobj[AB]_(?:init|upd)_\w\w\b', _t)) - {'objA_init_31', 'objA_init_32', 'objA_init_33', 'objA_upd_31', 'objA_upd_32', 'objA_upd_33', 'objB_init_09', 'objB_upd_09'}
unmapped = set()
unmapped_to = 'state16_nop'

rammap = [(0xEA00, 0xEDFF, 0x3000), (0xE900, 0xE9FF, 0x3500), (0xCE00, 0xCEFF, 0x3900)] + \
         [m for m in rammap if m[0] not in (0xEA00, 0xE900, 0xEAFF, 0xDC00)]
constants |= {0x48B8}
ram_literals |= {0xBDE3, 0xBDF4, 0xB463, 0xB5FE, 0xB643}
constants |= {0x446F, 0x4756, 0x4761, 0x44FA, 0x5605, 0x5478, 0x8410, 0x84E4, 0xBDAA, 0xBE23, 0xBD76, 0xAFF9, 0xBA7C, 0x47DF, 0xBE84, 0x8472,
              0xBF05, 0xBEFA, 0xBD84, 0xBD8F, 0xBDD8, 0xBD56, 0xBD64, 0xB3C2, 0xB3CD, 0xBA3E, 0xBA5F, 0xBA6A, 0xBAAE, 0xBB7C, 0xBB87, 0xBD24, 0xBF4B, 0x85B6, 0x85F2}

W = lambda t: 'db ' + ','.join(str(ord(c)) if c != ' ' else '0' for c in t)
extra = {'pw_key': ['db ' + ','.join(map(str, ROM[0x1000:0x1034]))]}
_kw = {16: 0xB8CC, 0: 0xB8E4, 1: 0xB902, 2: 0xB911, 3: 0xB91D, 4: 0xB92E, 5: 0xB943, 6: 0xB958, 7: 0xB96E, 8: 0xB98A, 9: 0xB9AC, 10: 0xB9C7,
       11: 0xB9E2, 12: 0xB9F1, 13: 0xBA0A, 14: 0xBA1C, 15: 0xBA2E}
patches.update({
    # 패드에 맞춘 글
    0x4721: (0, 0x4735, ['db 048h,068h,"RUN",0feh,064h,068h,">",0feh,070h,068h,"CONTINUE",0ffh']),
    0x53BA: (0, 0x53CB, ['db 008h,098h,0,"PUSH",0,"RUN",0,"KEY",0,0ffh']),
    0xB3F9: (6, 0xB40F, ['db "ENTRY>PUSH",0,"SELECT",0,"KEY",0ffh']),
    0x8D5C: (14, 0x8D62, ['db ">I"']), 0x8D69: (14, 0x8D6B, ['db "III"']), 0x8D7D: (14, 0x8D7F, ['db "IV"']),
    0x8D8F: (14, 0x8D91, ['db "V"']), 0x8DA0: (14, 0x8DA2, ['db "VI"']),
    # 동반 카트리지 메뉴로 가는 길을 뺀다
    0x46AD: (0, 0x46B3, []),
    0x4C8D: (0, 0x4CA3, ['call hide_all_sprites', 'call screen_disable', 'call clear_page0_color_ff', 'jp screen_enable']),
    0x5088: (0, 0x5093, ['nop']),
    0xAFDA: (6, 0xAFDB, ['push hl', 'ld h,a', 'xor a', 'ld a,h', 'pop hl']),
    0xBE23: (9, 0xBE26, ['ld h,0e0h', 'ld l,000h']),       # g_map_ring이라는 이름이지만 그림 좌표다
    0xBE0F: (9, 0xBE12, ['nop']), 0xBE29: (9, 0xBE2A, ['ld a,043h']),
    # 창을 열고 닫는 저장과 복원은 비트맵 화면으로 바꾸고 되돌리는 일이 된다
    0x4956: (0, 0x4959, ['call win_save']), 0x4983: (0, 0x4986, ['call win_restore']),
    0x845B: (2, 0x845E, ['call win_save']), 0x8473: (2, 0x8476, ['call win_restore']),
    # 일시정지 창: 아래로 늘려 선택 메뉴를 넣는다. pause_menu = 0 대기, 1 닫기, 2 암호 화면
    0x44CA: (0, 0x44CD, ['ld bc,09088h']), 0x44DC: (0, 0x44DF, ['ld bc,08c84h']),
    0x4552: (0, 0x4563, ['call pause_menu', 'or a', 'ret z', 'dec a', 'jp z,next_substate']),
    0x48B8: (0, 0x48BB, ['ld de,0d000h']),       # 링 버퍼 주소(새 자리 $3000)에서 칸 번호만 남긴다
    # 데모 자막: 바쁜 대기 대신 시간으로 기다린다
    0x6479: (1, 0x649F, ['push de', 'ld hl,tbl_demo_caption_ptr', 'call read_word_table_hl', 'pop de', 'jp demo_caption']),
    0x47B6: (0, 0x47C3, ['call ram_clear']),
    0x642C: (1, 0x6432, ['demo_ptrs:', 'dw demo_input_stream_0,demo_input_stream_1,demo_input_stream_2']),
    0x6437: (1, 0x643A, ['ld de,demo_ptrs']),
    # 엔딩 작업 영역을 두 조각으로 지운다 (CD00h~CD8Fh, CE00h~CEFFh)
    0x462A: (0, 0x4633, ['ld hl,g_ending_step', 'ld bc,0008fh', 'call mem_clear_bc_plus_1', 'ld hl,g_ending_obj0', 'ld bc,000ffh', 'call mem_clear_bc_plus_1']),
    # 창 안의 암호 입력은 가상 키보드
    0xB78C: (6, 0xB7D3, ['jp password_keyboard']),
    0xB471: (6, 0xB473, ['ld h,000h', 'push de', 'ld de,pw_key', 'add hl,de', 'pop de']),
    # 돌아올 주소를 버리는 곳
    0xBC2A: (6, 0xBC2D, ['jp c,next_substate']),
    # 키워드의 효과 코드로 뛰기
    0xB899: (6, 0xB89B, ['ld a,b', 'dec a', 'call jump_inline_table'] + ['dw ' + ','.join(f'P_KW{k}' for k in range(17))]),
})
_src6 = {}
for _l in open(src + '/bank06.asm', encoding='utf-8'):
    _c, _, _m = _l.partition(';')
    _a = _re.match(r'\s*([0-9A-F]{4})\b', _m)
    if _a and _c.strip():
        _src6.setdefault(int(_a[1], 16), _re.sub(r'^\w+:\s*', '', _c).strip())
_ad = sorted(_src6)
for _k, _v in _kw.items():
    patches[_v] = (6, _ad[_ad.index(_v) + 1], [f'P_KW{_k}:', _src6[_v]])
import importlib.util as _iu
_ks = _iu.spec_from_file_location('korean', __import__('pathlib').Path(__import__('sys').argv[1]).parent / 'korean.py')
_kr = _iu.module_from_spec(_ks); _ks.loader.exec_module(_kr)
if _kr.ON:
    _kp, _kx = _kr.patches(src)
    patches.update(_kp); extra.update(_kx)
head = ['.import ' + ','.join(sorted('q_' + n for n in stubs if n not in kernel_stubs)), '.import ' + ','.join(sorted('q_' + n + '_x' for n in stub_banked))]
