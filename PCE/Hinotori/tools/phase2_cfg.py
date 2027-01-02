# 2단계에서 옮길 루틴과 RAM 배치. z80to6280.py와 cases.py가 읽는다.
src = str(__import__('pathlib').Path(__import__('sys').argv[0]).resolve().parents[2] / 'hinotori' / 'disassembly-source' / 'banks')
banks = [0, 1, 2, 3, 9]
data_banks = {9: ('spawn_', 'tbl_')}      # 자료만 쓰는 뱅크와 그 라벨
nops = {'set_bank_A000', 'debug_draw_scroll_pos'}
dead_flags = {0x7090}                      # 다른 호출 자리의 플래그가 섞여 들어온 것
unmapped = {'objA_%s_%s' % (a, b) for a in ('init', 'upd') for b in ('31', '32', '33')} | {'objB_init_09', 'objB_upd_09'}   # 엔딩 전용(뱅크 6)
unmapped_to = 'objA_init_08'               # ret만 있는 루틴
push_carry = set(range(0x71E9, 0x7207))
roots = [
    'player_update', 'weapon_update',
    'enemy_shot_apply_shapes', 'enemy_shot_sprites_to_sat', 'enemyA_apply_shapes', 'enemyA_sprites_to_sat',
    'collision_all',
    'rank_update', 'spawn_update', 'boss_update', 'enemyA_update_all', 'enemy_shot_update_all',
    'enemyB_update_all', 'enemyB_draw_all', 'item_update_all', 'column_wrap_check',
    'player_shots_update_motion', 'player_shots_release_and_draw', 'enemyA_update_slots',      # 사망 중의 틱
]
sys_roots = [    # 지역 적재와 틱의 앞부분
    'play_latch_destroy_freeze_requests', 'area_info_lookup', 'area_info_store', 'autospawn_timers_reset', 'reset_d413_d439',
    'clear_item_timers', 'clear_sat_buffer', 'set_default_scroll_speed', 'player_init_at_current_pos',
    'player_init_from_restart_point', 'area_objects_reset', 'stage_spawn_init', 'reset_spawn_indices',
]
roots += sys_roots
root_chain = {'area_info_lookup': 'area_info_store'}
# PCE 쪽에서 새로 쓰는 루틴 (지금은 빈 껍데기)
stubs = {   # 이름: 입력 레지스터
    'sound_request': 'a', 'sound_request_filtered': 'a', 'rnd_xor': 'ahl',
    'vdp_copy_rect_wrap_dy': 'abcdehl', 'vdp_copy_rect_wrap_sy': 'abcdehl', 'vdp_copy_logical_wrap_dy': 'abcdehl',
    'vdp_fill_rect_wrap_dy': 'abcdehl', 'screen_disable': '', 'palette_set': 'abcdehl', 'palette_load_list': 'abcdehl',
}

stub_banked = {n for n in stubs if n.startswith('vdp_')}      # 보조 묶음에서 부르면 _x를 붙인다

# {원본 시작, 끝, PCE 주소}. 낮은 바이트로 계산하는 배열은 낮은 바이트를 그대로 둔다.
rammap = [
    (0xC000, 0xC0FF, 0x2200), (0xC100, 0xC17F, 0x2300), (0xC200, 0xC207, 0x2380),
    (0xC300, 0xC39F, 0x2400), (0xC500, 0xC50F, 0x24A0), (0xC550, 0xC550, 0x24B0),
    (0xC580, 0xC587, 0x24B8), (0xC600, 0xC61F, 0x24C0),
    (0xC510, 0xC54F, 0x2500), (0xC440, 0xC4FF, 0x2540),
    (0xC800, 0xC8FF, 0x2600), (0xC900, 0xC9FF, 0x2700), (0xCA00, 0xCAFF, 0x2800),
    (0xCB00, 0xCB9F, 0x2900), (0xCF00, 0xCF4F, 0x29B0),
    (0xCC00, 0xCCFF, 0x2A00), (0xEA00, 0xEA1F, 0x2B00), (0xCD00, 0xCD8F, 0x2B20),
    (0xD000, 0xD3FF, 0x2C00), (0xE000, 0xE3FF, 0x3000),
    (0xD700, 0xDBFF, 0x3400), (0xDC00, 0xDFFF, 0x3900),
    (0xD400, 0xD45F, 0x3D00), (0xD500, 0xD59F, 0x3D60),
    (0xE600, 0xE67F, 0x3E00), (0xE680, 0xE69F, 0x3E80),   # E680h: 한 장에 1바이트로 줄인 색
    (0xEAFF, 0xEAFF, 0x2BFF),   # inc l로 EA00h에 들어가기 위한 시작값
    (0xE900, 0xE901, 0x3EC0),
    (0xE800, 0xE8FF, 0x3F00),
]
# 이 주소의 16비트 값은 RAM 주소다
ram_literals = {0x79A1, 0x7C33, 0x7CEA, 0x7D0E, 0x7D15, 0x7D75, 0x7DD8, 0x7E05, 0x7E0A, 0x8C8D, 0x8C9E}
# 주소처럼 보이지만 상수인 것
constants = {0x9C91, 0xA1A4, 0xB50B, 0xB7EA, 0xB804, 0xBBE3, 0xAD20, 0xAA70, 0xB7D0, 0x8B35}

# {주소: (뱅크, 다시 이어질 주소, 바꿔 넣을 Z80)}. 스프라이트 색은 16줄 대신 한 장에 1바이트만 둔다.
patches = {
    # 배경 저장 칸 사용표 CBxxh. 칸 0으로 반납하면 CB00h(배치 색인)까지 지우는 것도 원본 그대로다
    0x76BF: (1, 0x76C1, ['ld h,hi(0CB00h)']), 0x76CB: (1, 0x76CD, ['ld h,hi(0CB00h)']),
    0x7BBF: (1, 0x7BC1, ['ld h,hi(0CB00h)']), 0x7BF4: (1, 0x7BF6, ['ld d,hi(0CB00h)']),
    0x75D8: (1, 0x75F1, ['ret']),               # 효과 없는 부품 훑기 (technical-notes.md 버그 목록 1:75DDh)
    0x6862: (1, 0x686F, ['push hl', 'push de', 'push ix', 'pop hl', 'ld de,0ff83h', 'add hl,de', 'ld a,(ix+003h)', 'ld (hl),a',
                         'inc l', 'inc l', 'ld a,(ix+005h)', 'ld (hl),a', 'pop de', 'pop hl', 'ret']),   # ld (ix-7Dh),a
    # 돌아올 주소를 직접 쌓는 곳을 보통 호출로
    0xA48E: (3, 0xA499, ['ld a,(ix+001h)', 'cp 002h', 'jr c,P_A499', 'call P_A499', 'jp hopper_land_reset_state', 'P_A499:', 'nop']),
    0xB78C: (3, 0xB78F, ['ld hl,P_B79E-2']),
    0xB79E: (3, 0xB7A0, ['P_B79E:', 'db 0C0h,42h']),
    0xBA49: (3, 0xBA4C, ['ld hl,P_BA6A-2']),
    0xBA6A: (3, 0xBA6C, ['P_BA6A:', 'db 03h,04h']),
    0x988E: (2, 0x988F, ['call rnd_xor']),       # xor (hl): HL = 카운터를 주소로 읽는 난수
    0xAE82: (3, 0xAE85, ['ld hl,tbl_boss_item_by_stage-1']),
    0x6AD8: (1, 0x6ADD, ['ld a,(ix+000h)', 'add a,0b0h', 'ld e,a', 'ld d,hi(0CF00h)']),
    # 스프라이트 가리기: 색 줄을 지우는 대신 장마다 {아래 n줄, 또는 80h + 위 n줄}을 적는다
    0x8165: (2, 0x817A, ['push hl', 'push bc', 'ld b,a', 'ld a,l', 'rrca', 'rrca', 'and 03fh', 'add a,0a0h', 'ld l,a',
                         'ld h,hi(0E600h)', 'ld (hl),b', 'pop bc', 'pop hl', 'ret']),
    0x817A: (2, 0x818F, ['L_817A:', 'push hl', 'push bc', 'or 080h', 'ld b,a', 'ld a,l', 'rrca', 'rrca', 'and 03fh', 'add a,0a0h',
                         'ld l,a', 'ld h,hi(0E600h)', 'ld (hl),b', 'pop bc', 'pop hl', 'ret']),
    0x9E69: (2, 0x9E6B, ['jr nc,L_9E6E']),      # 원본은 9E6Dh의 rst 38h를 한 번 거친다. 인터럽트 처리 말고는 같다
    0xBE03: (3, 0xBE05, ['jr c,P_BE07']),
    0xBE07: (3, 0xBE09, ['P_BE07:', 'rr c']),
    0xB867: (3, 0xB86A, ['ld hl,tbl_objA25_velocity-4']),
    0x7437: (1, 0x7439, ['sub hi(0D000h)']),
    0x7FFF: (1, 0x8000, ['djnz L_7FEE', 'ret']),    # 뱅크 1과 2에 걸친 djnz와 8001h의 ret
    0x48E9: (0, 0x48EB, ['ld d,hi(0C900h)']),
    0x48F2: (0, 0x48F6, ['res 2,h', 'set 4,h']),
    0x48FF: (0, 0x4901, ['ld d,hi(0C900h)']),
    0x490A: (0, 0x490C, ['ld d,hi(0C900h)']),
    0x4917: (0, 0x4919, ['ld d,hi(0C900h)']),
    0x92A5: (2, 0x92A7, ['ld d,hi(0C900h)']),
    0x92B4: (2, 0x92B6, ['ld d,hi(0C900h)']),
    # 상태 버퍼의 색: 적과 적 탄
    0x6C4C: (1, 0x6C56, ['ld a,b', 'rrca', 'rrca', 'and 03fh', 'add a,08ah', 'ld l,a', 'ld h,hi(0E600h)']),
    0x6C5A: (1, 0x6C60, ['ld (de),a']),
    # 플레이어 몸과 그림자
    0x8C87: (2, 0x8C9D, ['ld de,00004h', 'ld b,004h', 'exx', 'ld hl,0e686h', 'exx',
                         'P_8C91:', 'ld a,(hl)', 'exx', 'ld (hl),a', 'inc l', 'exx', 'add hl,de', 'djnz P_8C91']),
    0x8C9E: (2, 0x8CA9, ['ld a,00fh', 'ld (0e69fh),a']),
    # 플레이어 탄 (만들 때 쓰는 색은 같은 틱에 덮이므로 생략)
    0x905A: (2, 0x906A, ['nop']),
    0x93B2: (2, 0x93C2, ['ld a,b', 'rrca', 'rrca', 'and 03fh', 'or 080h', 'ld l,a', 'ld h,hi(0E600h)', 'ld (hl),c']),
}
patches[0x8C87] = (2, 0x8C9D, patches[0x8C87][2])
ram_literals |= {0x8C87}
data_tail = {}
# 원본이 표 뒤의 코드 바이트까지 읽는 곳 (technical-notes.md 9절의 1:7FA9h, 1:7F79h)
after_label = {
    'tbl_shot_power': [0x06, 0x00, 0xB7, 0xC8],
    'tbl_item_limit': [0xCD],
    'objA2D_colour': [0x3A],                                            # 큰 깃털 두 번째 장의 색
    'objB_part_rec_82D3': [0x21, 0xD2, 0x62, 0x3E, 0x04, 0xCD, 0x69, 0x54],   # objB_init_05의 넘쳐 읽기
}
# ret 명령 바이트를 0번 항목으로 겸하는 표
ret_tables = {'tbl_object_a_sprite_count'}

# ---- cases.py가 쓰는 것
# RAM에 저장되는 RAM 주소의 상위 바이트. 새 배치에서는 값이 다른 것이 맞다.
page_values = {'weapon': [0xE805]}
page_default = [0xE804]
rom_words = {0xCB02: 'spawn_b_area'}      # ROM 자료 주소가 든 워드
ignore = [(0xC000, 0xC0FF), (0xC100, 0xC17F)]   # 사운드와 시스템: 인터럽트가 도중에 바꾼다
# enemyA 구간에서만 무시: ROM 자료 주소(E800h, 배치가 다름), 조준 탄에서 읽히지 않는 속도 칸(E805h~E808h,
# 레지스터에 남은 값), 뱀형 머리 주소의 상위 바이트(E811h). 만들어진 탄과 객체 필드는 그대로 비교한다.
ignore_seg = {'area': list(range(0xC300, 0xC302)) + list(range(0xC304, 0xC30A)) + [0xC30D] + list(range(0xE800, 0xE902))   # 지도 자료 주소
              + [0xE680] + list(range(0xC500, 0xC507)) + list(range(0xEA00, 0xEA20)),   # 덮어쓸 색, 타일 적재의 임시 메모리
              'enemyA': [0xE800, 0xE801, 0xE805, 0xE806, 0xE807, 0xE808, 0xE811]}
def color_line(k):            # 스프라이트 k의 색을 대표하는 줄
    return 0

# 갈아 끼우는 코드 뱅크($C000 창): 이름: (시작 루틴들, 물리 뱅크)
overlays = {
    'SYS': (sys_roots, 7),
    'ENEMY': (['objA_%s_%02X' % (k, n) for k in ('init', 'upd') for n in range(1, 0x1B) if n not in (8, 0x18, 0x19)], 6),
    'BOSS': (['objA_%s_%02X' % (k, n) for k in ('init', 'upd') for n in list(range(0x1B, 0x2C)) + [0x30]]
             + ['boss%d_control' % n for n in range(1, 7)], 5),
}
