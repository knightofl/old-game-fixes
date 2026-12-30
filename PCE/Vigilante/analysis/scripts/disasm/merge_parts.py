"""Merge analysis/phase6/parts/*.tsv into the tables the generator reads.

routines.tsv         group, addr, final name, description        (gen.py: names and comments in the source)
phase4/ram.tsv       address, name, comment                      (gen.py: ram.inc)
object_fields.tsv    object field address, name, user, meaning   (fields whose use depends on the object)
Rows of one part never overwrite another silently: every clash must be settled in PREFER / RAM_NAMES below.
"""
import collections
import pathlib
import re

ROOT = pathlib.Path(__file__).resolve().parents[3]
PH6 = ROOT / "analysis/phase6"
PARTS = PH6 / "parts"

# "never executed" goes out of date with every run; the evidence tag on each instruction line says it instead
STALE = re.compile(r"\s*\((?:그 갈래는 )?실행 기록(?:도)? 없음\)|(?<=[.\s])(?:실행된 적 없음|실행 기록 없음|실행 기록에는 나오지 않았다|"
                   r"실행 기록에서는 관측되지 않은 코드)\.|이며 실행 기록에는 없다(?=\.)")

PREFER = {("main", a): "boss34" for a in ("B4BF", "B4C3", "B4DF", "B517", "B51B", "B51F", "B523", "B527", "B531")}
# better names for labels whose working name turned out to be misleading
RENAME = {
    ("bank00", "E818"): "obj_00_unlink",
    ("bank00", "E83B"): "obj_1f_frozen",
    ("bank00", "E83C"): "obj_1e_remove_when_childless",
    ("bank00", "F1C6"): "flow_01_power_on",
    ("bank00", "F1EF"): "flow_02_logo_wait",
    ("bank00", "F208"): "flow_03_logo_fade_wait",
    ("bank00", "F219"): "flow_06_title_clear",
    ("bank00", "F237"): "flow_07_title_intro_start",
    ("bank00", "F258"): "flow_08_demo_prepare",
    ("bank00", "F295"): "flow_09_run_pressed",
    ("bank00", "F2B5"): "flow_0a_start_screen",
    ("bank00", "F30C"): "flow_0b_wait_run",
    ("bank00", "F351"): "flow_0c_start_clear",
    ("bank00", "F373"): "flow_0d_start_delay",
    ("bank00", "F37F"): "flow_10_stage_intro",
    ("bank00", "F3AC"): "flow_11_intro_wait",
    ("bank00", "F3BB"): "flow_12_load_stage",
    ("bank00", "F462"): "flow_13_spawn_player",
    ("bank00", "F4C7"): "flow_14_playing",
    ("bank00", "F4ED"): "flow_15_stage_cleared",
    ("bank00", "F509"): "flow_16_ending_start",
    ("bank00", "F517"): "flow_17_ending_wait",
    ("bank00", "F527"): "flow_18_play_ended",
    ("bank00", "F539"): "flow_19_back_to_title",
    ("bank00", "F544"): "flow_1a_unused",
    ("bank00", "F545"): "flow_1b_next",
    ("bank00", "F561"): "flow_1c_unused",
    ("bank00", "F562"): "title_f0_intro_init",
    ("bank00", "F57B"): "title_f1_load",
    ("bank00", "F58B"): "title_f2_slide_in",
    ("bank00", "F5F3"): "title_f3_wait_fade",
    ("bank00", "F607"): "text_62_blink",
    ("bank00", "F658"): "text_63_typewriter",
    ("bank00", "F761"): "fade_d0_init",
    ("bank00", "F771"): "fade_d1_step",
    ("bank00", "F92B"): "no_spawn_zone_8c_init",
    ("bank00", "F939"): "no_spawn_zone_8d",
    ("bank00", "F944"): "no_spawn_zone_state_table",
    ("bank00", "F9AB"): "timer_a6_init",
    ("bank00", "F9B9"): "timer_a7_count",
    ("bank00", "FA01"): "boss_regen_ae_reload",
    ("bank00", "FA0B"): "boss_regen_af_wait",
    ("bank00", "FA37"): "bonus_a4_init",
    ("bank00", "FA47"): "bonus_a5_count",
    ("bank00", "FA52"): "bonus_state_table",
    ("main", "C931"): "boss2_ctl_wait_frames",
    ("main", "452A"): "anim_draw_frame",
    ("main", "5503"): "player_3c_gap_fall",
    ("main", "5546"): "player_3d_gap_catch",
    ("main", "556A"): "player_3e_gap_hang",
    ("main", "55E1"): "player_3f_gap_climb",
}
DROP = {("main", "6E90"), ("main", "6EB0")}      # not table starts; see data.py levels()
ADD = {
    ("main", "6E80"): ("armed_spawn_interval", "출현기 하나가 졸개를 이 수만큼 낸 다음에 무장 적을 낸다. 행은 armed_interval_row(항상 0), 열은 면."),
    ("main", "6E94"): ("armed_type_cycle", "무장 적으로 낼 배치 레코드 번호. 면×8 + (순번 & 7)."),
    ("main", "6EBC"): ("spawn_records", "배치 레코드 44개: 객체 번호 / x 보정(하위 4비트×16px + 상위 4비트×1px) / y(하위 4비트+8이 상위 바이트, 상위 4비트×1px) / obj_param2."),
}
RAM_NAMES = {
    "2208": "clear_bonus_busy", "220C": "ancestor_slot_tmp", "2213": "sprite_pattern_base_lo", "2214": "sprite_pattern_base_hi",
    "2217": "dyn_sprite_list", "26DE": "satb_front_lo", "26E0": "satb_back_lo", "26E7": "level_clear_arg",
    "26EE": "map_last_column", "26EF": "player_vel_x_sign", "2704": "start_lives", "2706": "sprites_left",
    "2707": "game_paused", "2709": "stage_walk_speed", "270A": "player_start_x_hi", "2710": "metatile_base_lo",
    "2751": "armed_interval_row", "275F": "punch_chain_count", "278E": "enemy_box_list_ptr_lo", "278F": "enemy_box_list_ptr_hi",
    "27D8": "combo_last_kind", "27D9": "combo_step", "2800": "spawned_columns",
    "Z:07": "pad_new_accum", "Z:0B": "pause_block", "Z:2E": "draw_dynamic_flag", "Z:2F": "dyn_sprite_count",
    "Z:4B": "level_objects_ptr_lo", "Z:4F": "scroll_main_x_lo", "Z:55": "scroll_parallax_x_lo",
    "27CE": "last_world_x_lo", "27D0": "last_world_y_lo", "27C0": "death_pos_x_lo", "27C2": "player_screen_y_lo", "2C83": "obj_anim_speed", "27DD": "boss_result_flags", "27DB": "spawn_flags",
}
# fields and globals of the shared engine (GUIDE.md) that no part had to name
EXTRA = {
    "27CE": ("last_world_x_lo", "마지막으로 화면 좌표를 계산한 객체의 x"), "27CF": ("last_world_x_hi", ""),
    "27D0": ("last_world_y_lo", "같은 객체의 y"), "27D1": ("last_world_y_hi", ""),
    "27C0": ("death_pos_x_lo", "사망한 x, 부활 위치"), "27C1": ("death_pos_x_hi", ""),
    "27C2": ("player_screen_y_lo", "읽는 코드 없음"), "27C3": ("player_screen_y_hi", ""),
    "27CA": ("game_events", "bit0 플레이어 처리 끝, bit1 5면 마돈나 도착, bit2 목표 진행 신호, bit3 목표 도달, bit4 시간 0, bit5 체력 0, bit7 클리어 연출 시작"),
    "27C6": ("player_public_flags", "$01 버튼 새로 누름(잡힘) $02 걷기 $04 앉기 $08 공중 $10 경직 $20 펀치/무기 $40 잡힘 $80 킥"),
    "27D6": ("hit_events", "bit0 정수 피해, bit1 소수 피해, bit2 앞이 막힘, bit3 보스1 붙잡기, bit4 보스5 들어올림, bit7 플레이어 공격 적중"),
    "27D7": ("hit_reaction", "$04 뒤로 32프레임 $08 뒤로 16 $10/$20 제자리 8 $80 뒤로 48, 없음 제자리 16"),
    "27DB": ("spawn_flags", "bit0 졸개 출현 중지, bit1 구역 출현 중지, bit2 플레이어 사망~무적(적 행동 정지), bit3 클리어 연출"),
    "27DD": ("boss_result_flags", "bit7 보스 격파 완료, bit6 적 공격으로 체력 0(읽는 코드 없음)"),
    "2D7F": ("obj_gravity", "플레이어는 중력, 적은 변종 번호"),
    "2D40": ("obj_hit_latch", "bit0 내 공격 적중, bit1 맞음, bit2 보스 HP 0, bit3 벽, bit4 y 정점, bit5 y 감속, bit6 x 정지, bit7 x 가감 방향"),
    "2950": ("obj_tree_depth", "bit0-4 트리 깊이, bit6 정지(job_e87a 대기)"),
    "298F": ("obj_next_slot", "갱신 순서의 다음 슬롯"),
    "29CE": ("obj_var_29CE", ""), "2A0D": ("obj_param0", "obj_spawn의 $22"), "2A4C": ("obj_param1", "obj_spawn의 $23"),
    "2ACA": ("obj_param2", "배치 레코드 4번째 바이트에서 온 인자"), "2DFD": ("obj_anim_ptr_lo", "재생 중인 애니 레코드 주소"), "2E3C": ("obj_anim_ptr_hi", ""),
    "2E7B": ("obj_vel_x_frac", "x 속도 소수부"), "2EBA": ("obj_vel_y_frac", "y 속도 소수부"),
    "2F38": ("obj_var_2F38", ""), "2F77": ("obj_var_2F77", ""), "2FB6": ("obj_var_2FB6", ""), "2FF5": ("obj_var_2FF5", ""),
    "3073": ("obj_var_3073", ""), "30B2": ("obj_var_30B2", ""),
    "278A": ("rng_a_lo", "난수 상태(피보나치식)"), "278B": ("rng_a_hi", ""), "278C": ("rng_b_lo", ""), "278D": ("rng_b_hi", ""),
    "27B9": ("player_x_lo", "플레이어 월드 x, 1/16px 단위"), "27BA": ("player_x_hi", ""), "27BB": ("player_y_lo", "플레이어 월드 y, 1/16px 단위. 위쪽이 +"), "27BC": ("player_y_hi", ""),
    "27BD": ("player_anim_ptr_lo", "플레이어 애니 레코드 주소(뱅크 6)"), "27BE": ("player_anim_ptr_hi", ""), "27BF": ("player_dir", "bit7 왼쪽"),
    "27C4": ("player_screen_x_lo", "플레이어 화면 x(px)"), "27C5": ("player_screen_x_hi", ""),
    "27CB": ("grabbers_left", "왼쪽에서 붙잡은 졸개 수"), "27CC": ("grabbers_right", "오른쪽에서 붙잡은 졸개 수"),
    "27D2": ("obj_player_dx_lo", "플레이어 화면 x - 객체 화면 x (px)"), "27D3": ("obj_player_dx_hi", "부호 = 방향"),
    "27D4": ("anim_box_list_ptr_lo", "방금 그린 프레임의 상자 포인터 목록"), "27D5": ("anim_box_list_ptr_hi", ""),
    "27DA": ("spawn_budget", "동시 출현 예산, 4에서 시작"),
    "27E1": ("obj_screen_x_lo", "화면 안 = 96-415"), "27E2": ("obj_screen_x_hi", ""),
    "27E3": ("obj_screen_y_lo", "위쪽이 +, 지면 176"), "27E4": ("obj_screen_y_hi", ""),
    "27E6": ("box_x_lo", "화면 좌표로 바꾼 상자 중심"), "27E7": ("box_x_hi", ""), "27E8": ("box_y_lo", "화면 좌표로 바꾼 상자 중심 y"), "27E9": ("box_y_hi", ""),
    "27EA": ("box_w", "비교 중인 상자의 폭"), "27EB": ("box_h", "비교 중인 상자의 높이"),
    "2702": ("frame_counter", "프레임 카운터"), "2708": ("game_active", "0이면 데모"),
    "2781": ("score_hi", "점수 BCD 상위"), "2780": ("score_lo", "점수 BCD 하위. 표시값은 10배"),
    "Z:5D": ("pad_held", "누르고 있는 버튼. $01 I, $02 II, $04 Select, $08 Run, $10 위, $20 오른쪽, $40 아래, $80 왼쪽"), "Z:67": ("pad_pressed", "새로 눌린 버튼"),
    "0000": ("VDC_AR", "쓰기=레지스터 선택, 읽기=상태"),
    "0002": ("VDC_DL", "VDC 데이터 하위"),
    "0003": ("VDC_DH", "VDC 데이터 상위"),
    "0400": ("VCE_CR", "색상 칩 제어"),
    "0402": ("VCE_CTA_LO", "색 번호 하위"),
    "0403": ("VCE_CTA_HI", "색 번호 상위"),
    "0404": ("VCE_CTW_LO", "색 값 하위"),
    "0405": ("VCE_CTW_HI", "색 값 상위"),
    "0800": ("PSG_CHSEL", "음원 채널 선택"),
    "0801": ("PSG_MAINVOL", "전체 음량"),
    "0802": ("PSG_FREQ_LO", "주파수 하위"),
    "0803": ("PSG_FREQ_HI", "주파수 상위"),
    "0804": ("PSG_CTRL", "채널 켜기, DDA, 음량"),
    "0805": ("PSG_CHVOL", "채널 좌우 음량"),
    "0806": ("PSG_WAVE", "파형 데이터"),
    "0807": ("PSG_NOISE", "잡음 켜기와 주파수"),
    "0808": ("PSG_LFO_FREQ", "LFO 주파수"),
    "0809": ("PSG_LFO_CTRL", "LFO 제어"),
    "0C00": ("TIMER_LATCH", "타이머 주기"),
    "0C01": ("TIMER_CTRL", "타이머 켜기"),
    "1000": ("JOYPAD_PORT", "패드 입출력 포트"),
    "1402": ("IRQ_DISABLE", "인터럽트 금지 비트"),
    "1403": ("IRQ_STATUS", "인터럽트 상태, 쓰면 타이머 인터럽트 해제"),
    "2024": ("job_vector", "작업 큐 핸들러로 가는 간접 점프 주소"),
    "2026": ("dispatch_vector", "상태 핸들러로 가는 간접 점프 주소"),
    "22D8": ("palette_bg_pending", "0이 아니면 배경 팔레트 전송 대기"),
    "22D9": ("palette_spr_pending", "0이 아니면 스프라이트 팔레트 전송 대기"),
    "22DA": ("palette_bg_buf", "배경 팔레트 버퍼(256색, 512바이트)"),
    "24DA": ("palette_spr_buf", "스프라이트 팔레트 버퍼(256색, 512바이트)"),
    "26FC": ("continues", "남은 컨티뉴 수"),
    "2755": ("lives", "남은 목숨"),
    "27C8": ("player_hp_lo", "플레이어 체력의 소수부"),
    "27C9": ("player_hp_hi", "플레이어 체력의 정수부(가득 = $70)"),
    "27DC": ("boss_hp", "보스 체력"),
    "27DE": ("attacker_dir", "플레이어를 때린 적의 방향"),
    "27EE": ("player_hurtbox", "플레이어 피격 상자(화면 좌표)"),
    "27F6": ("player_attackbox", "플레이어 공격 상자(화면 좌표)"),
    "270F": ("game_timer", "남은 시간 BCD"), "2753": ("stage_index", "현재 면(0–4)"), "2757": ("weapon", "들고 있는 무기. 0 맨손, 1 쌍절곤"),
    "2811": ("job_queue", "VBlank 작업 큐. 4바이트 항목의 256바이트 링"), "2911": ("obj_type", "객체 번호. 플레이어는 이 번호가 곧 동작 상태"),
    "2A8B": ("obj_dir_flags", "bit7=왼쪽을 봄"), "2B09": ("obj_vel_x", "x 속도, 1/16px/프레임(부호 있음)"),
    "2B48": ("obj_vel_y", "y 속도, 1/16px/프레임(부호 있음, 위쪽이 +)"), "2B87": ("obj_x_lo", "월드 x, 1/16px 단위"), "2BC6": ("obj_x_hi", ""),
    "2C05": ("obj_y_lo", "월드 y, 1/16px 단위. 위쪽이 +"), "2C44": ("obj_y_hi", ""),
    "2C83": ("obj_anim_speed", "애니 속도 마스크. 0이면 정지, $0F면 레코드가 정한 속도"), "2CC2": ("obj_anim_count", "애니 카운터. 상위 4비트가 그림 번호"),
    "2D01": ("obj_state", "상태 번호. 플레이어는 상태 플래그"), "2DBE": ("obj_timer", "프레임 타이머"),
    "2EF9": ("obj_hp", "적의 체력. 플레이어는 점프 초속"), "3034": ("obj_counter_limit", "애니 카운터나 대기의 끝 값"),
    "Z:45": ("job_write_idx", "작업 큐 쓰기 인덱스"), "Z:46": ("job_read_idx", "작업 큐 읽기 인덱스"),
    "Z:4D": ("camera_x_lo", "카메라 월드 x, 1/16px 단위"), "Z:4E": ("camera_x_hi", ""),
}


def rows(path, n):
    for line in path.read_text().splitlines():
        if line.strip() and not line.startswith("#"):
            p = line.split("\t")
            assert len(p) == n, (path.name, line[:90])
            yield p


def main():
    routines = {}
    for f in sorted(PARTS.glob("*.tsv")):
        if f.name.count(".") > 1:
            continue
        part = f.stem
        for g, a, name, text in rows(f, 4):
            k = (g, a.upper().lstrip("$"))
            if k in DROP or k in ADD:
                continue
            if k in routines and PREFER.get(k) != part:
                assert k in PREFER, (k, part, routines[k])
                continue
            routines[k] = (RENAME.get(k, name), STALE.sub("", text).strip())
    routines.update(ADD)
    (PH6 / "routines.tsv").write_text("# group\taddr\tname\tdescription (merged by scripts/disasm/merge_parts.py; edit parts/)\n" + "".join(
        f"{g}\t{a}\t{n}\t{t}\n" for (g, a), (n, t) in sorted(routines.items())))

    named, texts = {}, collections.defaultdict(list)
    for f in sorted(PARTS.glob("*.ram.tsv")):
        for a, name, text in rows(f, 3):
            a = a.upper().lstrip("$")
            a = a if a.startswith("Z:") else a.zfill(4)
            texts[a].append((f.name.split(".")[0], text))
            if a in EXTRA:
                name = EXTRA[a][0]
            name = RAM_NAMES.get(a, name)
            if name != "-":
                assert named.get(a, name) == name, (a, named[a], name)
                named[a] = name
    ram_file = ROOT / "analysis/phase4/ram.tsv"
    head, old = [], {}
    for line in ram_file.read_text().splitlines():
        if line.startswith("#"):
            head.append(line)
        elif line.strip():
            p = line.split("\t") + [""]
            old[p[0].upper()] = (p[1], p[2])
    out = dict(old)
    for a, (n, c) in EXTRA.items():
        out[a] = (n, c)
    for a, n in named.items():
        per_object = 0x2911 <= int(a.removeprefix("Z:"), 16) < 0x30F1
        c = out.get(a, ("", ""))[1] or ("객체별 용도는 object_fields.tsv" if per_object else texts[a][0][1])
        out[a] = (out[a][0] if a in old and a not in RAM_NAMES else n, c.replace(" | ", " "))
    out = {a: (n, c or ("객체별 용도는 object_fields.tsv" if a in texts and 0x2911 <= int(a.removeprefix("Z:"), 16) < 0x30F1 else c))
           for a, (n, c) in out.items()}
    note = {n: c for n, c in out.values()}
    out = {a: (n, c or (f"{note[n[:-3] + '_lo']} (상위 바이트)" if n.endswith("_hi") and note.get(n[:-3] + "_lo") else c)) for a, (n, c) in out.items()}
    per = "객체별 용도는 object_fields.tsv"
    out = {a: (n, f"객체마다 용도가 다르다. 아래 '객체별 필드 용도' 참고" if c == per else c) for a, (n, c) in out.items()}
    twice = [n for n, k in collections.Counter(n for n, _ in out.values()).items() if k > 1]
    assert not twice, twice
    key = lambda a: (a.startswith("Z:"), int(a.removeprefix("Z:"), 16))
    ram_file.write_text("\n".join(head + [f"{'z:' + a[2:] if a.startswith('Z:') else a}\t{n}\t{c}".rstrip("\t")
                                          for a, (n, c) in sorted(out.items(), key=lambda kv: key(kv[0]))]) + "\n")
    with (PH6 / "object_fields.tsv").open("w") as f:
        f.write("addr\tname\tpart\tuse\n")
        for a in sorted((a for a in texts if not a.startswith("Z:") and 0x2911 <= int(a, 16) < 0x30F1)):
            for part, t in texts[a]:
                f.write(f"{a}\t{out.get(a, ('-',))[0]}\t{part}\t{t}\n")
    print("routines", len(routines), "| ram names", len(out), "| fields without a name", [a for a in texts if a not in out])


if __name__ == "__main__":
    main()
