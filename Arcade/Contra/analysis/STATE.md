# STATE
- 목표: 원본과 바이트 단위로 같게 재조립되는, 이름과 주석이 달린 전체 디스어셈블 소스 (메인 HD6309E, 사운드 6809). 정적 분석만 한다(MAME 실행은 사용자 승인 필요).
- 대상: 부모 세트 `contra` (US/Asia set 1). contra.zip SHA-256 b3df0cf606894f8bdc7c17ca53b5d081a4848ea505885f9cbe2be848fee5d3e7.
  10개 세트 모두 해시 확인(tools/build_regions.py). 사운드와 그래픽은 모든 세트가 같고, contrab의 메인도 contra와 같다. 나머지는 메인만 다르다(범위 밖).
- 각 이미지의 SHA-256: analysis/rom_map.json

## 도구
- Ghidra 12.2 헤드리스를 직접 사용(H6309, 6809). 프로젝트 `ghidra/contra.gpr`, 실행마다 저장("Save succeeded" 확인). REA raw-binary는 6809를 지원하지 않아 REA Evidence는 없다.
- `tools/iterate.sh`(메인: Ghidra <-> tools/flows.py 고정점), `tools/run_ghidra.sh sound` + `tools/flows_sound.py`, `tools/gen.py main|sound` -> src/, `tools/build.py` 비교.
- 손으로 정한 것: analysis/map/main.map, main.fix, sound.map. 나머지 map 파일은 생성물.
- 이름/주석: analysis/notes/<cpu>/*.notes (형식은 tools/gen.py 머리말, 작업 규칙 문서는 정리하면서 삭제)

## 주소
- $6000-$7FFF 뱅크 창(8 KB), $7000에 쓰면 선택. 뱅크 b(0-B): 메인 region 오프셋 b*2000. 뱅크 0-7 = 633i02.17a, 8-B = 633m03.18a 앞 32 KB, 고정 $8000-$FFFF = 633m03.18a 뒤 32 KB.
- 메인 DP = $10 (부트 $8000-$800B, b0:6111-616F는 0). 사운드 DP = $60. RESET $8000, IRQ $8186 / 사운드 RESET $802A, IRQ $8597.
- 코드가 있는 뱅크: 0, 2, 6, A, B. 나머지는 데이터.
- [r,U] 점프 테이블은 부호 있는 인덱스: 상태 -1, -2의 항목이 테이블 앞에 있다.

## 진행
- [완료] 코드 식별, 소스 생성, 세 ROM 재조립 일치 (2026-12-25)
- [진행] 1차 주석: analysis/notes/main/{f80,f8b,f9f,fae,fbe,fc9,fd5,fe0,b0a,b0b,b6,b2ab}.notes, sound/{driver,effects}.notes. 범위별 병렬 작업. 표 정보는 runtime/w_<이름>/tables.md
- SUSPECT 테이블 F4ED, F580, F5C6, FA44: 확인 완료, 길이와 대상 모두 정상
- [예정] 2차: 데이터 배치($F0F9-, 데이터 뱅크), README
- [완료] 그래픽/PROM 변환: tools/gfx.py extract|build, 8개 ROM 왕복 일치 (assets/). 시트는 모니터처럼 시계 방향 90도 회전
- [완료] 독립 검증: lwasm 4.23(../kicker/runtime/lwtools)으로 src/main, src/sound를 어셈블한 결과도 원본 ROM과 같음 (`cd src/main; lwasm --6809 --raw -o OUT main.asm`)
- 1차 주석 완료 범위: sound/effects (C845-F2D6). 의심 버그: D0FA(효과 $3B 감쇠 값 저장 안 함), D280($3A 연결 번호 2/4 불일치)
- 1차 주석 완료: 사운드 전체(driver, effects). 6035 = stereo_mode. 명령 목록 runtime/w_driver/commands.md, YM2151 references/ym2151.md. 사운드 소스 재생성 후 일치.
  이후 수정은 analysis/notes/ 를 직접 고친다(runtime/w_*의 생성 스크립트를 다시 돌리지 않는다)
  의심 버그(사운드): 89C2/8A04 드럼 타이머 주소, 82F1 $49/$4D의 0-2번 채널 트랙이 새 곡에서 멈추지 않음, 82FA fade_steps 잔류, 8080 리셋 직후 첫 페이드, F403 마지막 항목 $13
- 1차 주석 완료: f9f (9FB1-AED8). 의심 버그: A15D(적 탄 종류 6이 상태 표를 가리킴), A5D6(항상 1P와의 거리), A2E8, AC7E, bA:7158(끝 표시 누락). 미호출: AB9E ABCC ABDB ABF4 AD8A
- 1차 주석 완료: b0a (b0:6000-6FFF). 의심 버그: 6128-616A(DP=0으로 섀도 기록), 62ED("13D"/"18C" 표기 불일치), 68F4, 694A, 69F3, cmd_table 7번(813D)이 문자열을 가리킴
- 병합 때 할 일: `gen.py main --check`의 이름 충돌 정리(두 번째 이름을 지움), 1016 = join_request로 통일
- 사용 한도로 메인 10개 범위가 한 번 중단됐다가 재개됨. 중단 시점 저장분은 모두 남아 있었다. 그때 미완: fe0(EA0B-F0F8), fbe 일부, b2ab 전체(b2:6000-64A3, bA:72CA-768B, bB:6F18-7201), fae/fbe/fe0/b2ab의 tables.md
- 1차 주석 완료: f80 (8000-8B06). 의심 버그: 8675(1080/108C 대신 1082/108E를 지움: 추가 목숨 1회 설정에서 컨티뉴 뒤 보너스 없음), 85CA(스프라이트 목록 두 번), 87A0, 8A6E(b0:6232가 0이면 정지). 813D는 요청 없음
- 1차 주석 완료: f8b (8B07-9FAF). 의심 버그: 9013(무한 반복 가능), 9B87/9C73(스테이지 7 항목 없음). 좌표: -$0C = 칩 y(모니터 가로), -$0A = 칩 x(모니터 세로) - ANNOTATE.md의 초기 기술이 반대였음
- 1차 주석 완료: b0b (b0:7000-7FFF), b6 (전체). 의심 버그: b0:79A2(U 미설정으로 7939 진입), b0:7C04(순위 9/8), b0:705D; b6:69B9, 6A7D, 6B8B(빈 칸 없음 무시), 7080
- 병합 때: 1D40-1D89는 boss_* 접두어로 통일
- 1차 주석 완료: fc9 (C9AC-D598). 공통 적 루틴 규약: runtime/w_fc9/helpers.md. 의심 버그: CD42/CDEC(빈 칸이 없으면 목록 나머지를 잃음), 3FCC/3FCD 읽는 곳 없음. 미사용: D079, D0CC, D1B9, D1D4, D206
- 1차 주석 완료: fae (AED9-BE4F). 의심 버그: B3D5(가운데 병사 방향/속도 불일치), BC6F(오른쪽 생성점 y $12, 왼쪽 $32), B190(빈 탄이 없으면 타이머가 0에서 돌아 256프레임 뒤 재시도), BD9E 결과 버림. BDDD 미호출
- 1차 남은 범위: fbe, fd5, fe0, b2ab
- 1차 주석 완료: fd5 (D599-E020). 의심 버그: 적 종류 1E의 +$15 미초기화, 아이템 변형 &7인데 F4E7은 6항목. 1차 남은 범위: fbe, fe0, b2ab
- 1차 주석 완료: fbe (BE50-C9AB). 의심 버그: C979(분기 반대로 보임), C22B(없는 방 값 4), 맵 B 블록 종류를 ROM 6800-6BFF에 씀. 스테이지 종류 4는 쓰이지 않음. 1차 남은 범위: fe0, b2ab
- 병합 때: 10D9 = stage_clear(fbe) / 3B2D = boss_dead 로 구분, C274 scroll_reset 이름 변경
- [완료] 데이터 배치: 뱅크 1,3,4,5,7,8,9 전부 (analysis/notes/main/data_maps.notes, 이제 직접 수정). 형식 설명 runtime/w_fbe/tables.md
- 남은 배치: 고정 F0F9-FFFF, b2:64A4-, bA:6000-72C9, bA:768C-, bB:6000-6F17, bB:7202-
- [완료] 이름 충돌 통일(끝난 파일 대상): scroll_dx/dy(10B8/10B9), fight_lock(10E3), maze_walk/maze_dir(10E0/E1), stage_clear(10D9), boss_dead(3B2D), kill_all_enemies(3B2C), spawning_off(3B62), anim_events(10A1). 스크립트 runtime/merge.py [건너뛸 파일]; fe0, b2ab가 끝나면 인자 없이 다시 실행. 재생성 후 재조립 일치
- 1차 주석 완료: fe0 (E021-F0F8). 의심 버그: EF9E(8비트 거리 합 넘침), E674(사운드 $80을 매 프레임 요청). 미사용: E6BC E750 E87E/E882 EA88 EAFD F0F8, 3B0A 읽는 곳 없음
- [진행] 고정 ROM 테이블 F0F9-FFFF, B84E: analysis/notes/main/data_fixed.notes. 1차 남은 범위: b2ab. 그 다음: 뱅크 2/A/B 데이터
- [완료] 1차 주석: 메인 전 범위 (b2ab 포함). 10A1 = script_event로 통일. 의심 버그: b2:6C36(서비스 모드 목숨 표시 4, 실제 5), bA:7158 끝 표시 누락, bB:7AC9, bA:6F02/6F08/6F0E/7164
- [진행] 뱅크 2/A/B 데이터 배치: analysis/notes/main/data_banks.notes (파서 runtime/w_b2ab/walk.py)
- 문서: docs/overview.md(구조), docs/suspected-bugs.md(버그 후보, 직접 확인 여부 표시). README.md는 데이터 배치가 끝난 뒤 작성
- 고정 화면 스테이지(2, 5)는 맵 A = 칩 2, 맵 B = 칩 1 (스크롤 스테이지와 반대). data_maps.notes에서 수정함
- [완료] 고정 ROM 테이블 배치 F0F9-FFFF (data_fixed.notes), 재조립 일치. D1B9는 사용됨(기록 F383, 종류 15/2D). 남은 것: data_banks.notes(뱅크 2/A/B 데이터)

## 현재 상태 (2026-12-25, 위의 [진행]/[예정] 항목은 모두 끝났다)
- [완료] 코드 22,831 명령, 데이터 배치, 이름, 주석(메인 36 %, 사운드 41 %), 자동 이름의 루틴/데이터 0개. 재조립 일치(자체, lwasm), 그래픽/PROM 왕복 일치, Ghidra 저장 확인, README 작성
- 남은 선택 작업: (1) MAME 실행 확인 - 사용자 승인 필요: 버그 후보, 적 종류의 겉모습, 미해결 항목 (2) 2차 주석과 C 의사코드(../ddragon/analysis/ANNOTATE2.md) (3) 다른 세트의 메인 차이 (4) 재배치 시험
- 미해결 예: 타일 종류 1 2 3 5 6 7의 정확한 의미, 120A/12CA, 3399를 쓰는 곳, 곡 $40 채널 7의 도입부 길이, 읽는 곳이 없는 스크립트 21개(unused_*)
- 다음 세션 프롬프트: "analysis/STATE.md를 읽고 남은 선택 작업 중 (번호)를 진행하라."
- 2026-12-26: 사용자가 동적 분석(MAME 실행)을 승인함. 세트 비교 도구 tools/setdiff.py 작성
- 2차 작업 준비: tools/mame/{lib,trace,cov,watch,slots}.lua, tools/covcheck.py(실행 주소와 목록 대조: 어긋남 없음), analysis/ANNOTATE2.md(지침), analysis/pseudocode/contra.h. 첫 측정 실행률 메인 85.4 %, 사운드 63.0 %. 스테이지 7 = 엔딩 배경(실행 확인)
- [완료] docs/set-differences.md: 세트별 차이(정적). contra의 미사용 데모 기록/타이틀 타일은 일본판에서 쓰는 것
- [진행] 2차 분석(ANNOTATE2): player, foes, enemies_a, enemies_b 4개 작업 실행 중. 다음 묶음: main_flow(f80+b0a), stage_map(fbe+b0b), boss(b6 6684- + b2ab), sound
- [완료] 2차: enemies_b (E021-F102). 적 종류의 정체와 버그 판정은 analysis/bugs/enemies_b.md, 의사코드 06_enemy_types_2a/b.c
- b0:79A2: 무적(배리어)으로 스테이지 6 큰 적에 닿으면 게임 리셋. 시드 1, 2, 3에서 재현(무적은 K_GOD로 강제)
- [진행] 2차: player, foes, enemies_a, sound, flow, maps, boss
- 병합 때: 종류 20의 walker_* 이름을 바퀴 달린 장갑차에 맞게 전체에서 변경(fe0, data_fixed, data_banks, 의사코드 05/06; fae의 cfoe0_walker는 다른 것), bB:7AC9 설명 수정
- 2026-12-26 13:00: 사용 한도로 중단된 2차 분석 재개. 먼저 player, foes, enemies_a, sound(이어서 하기), 끝나면 flow, maps, boss(거의 처음부터; maps/boss/flow의 의사코드와 bugs 파일은 아직 없음). 세션 ID가 없으면 ANNOTATE2.md 기준으로 새로 시작하면 된다
- 새 AGENTS.md/WORKFLOW.md 적용: 관찰/추론/미확인 구분, analysis/WORKLOG.md. ROM 패치는 하지 않는다(실행과 RAM 쓰기만). Ghidra는 REA 세션이 아니라 독립 프로젝트 ghidra/contra.gpr이며 저장은 실행 로그의 "Save succeeded"로 확인
- [완료] 2차: enemies_a (C9AC-E020): 05_enemy_common.c, 05_enemy_types_1.c, bugs/enemies_a.md. CD66/CE19 반증(칸이 모자라지 않음). 종류 20 이름 walker_* -> car_* 완료
- [진행] flow 재개. maps 시작 때 전달할 것: fbe.notes의 "last room"은 "코어가 있는 방(b7)"이 정확함
- [완료] 2차: sound: 08_sound.c, bugs/sound.md, docs/sound-commands.md. 의사코드를 컴파일해 YM2151 쓰기를 MAME과 비교(runtime/w_sound/harness.py): 효과 117,178, 음악 288,185개 일치(하위 작업 보고). 규칙 변경 전 에뮬레이터 메모리에서 ROM 값을 바꾼 수정 시험 6개가 있었음(ROM 파일은 변경 없음, 옵션은 snd.lua에서 제거)
- [진행] player, foes, flow, maps. 자리가 나면 boss 재개(ses_d5060a18affeZf1GL4gJIx1fZD)
- [완료] 2차: player (8B07-9FAF, b6:6000-6683): 02_player.c, bugs/player.md. 9013 무한 반복 확인(강제 리셋), BDDD 이름을 player_set_body로 정정
- [진행] foes, flow, maps, boss
- lib.lua의 K_TWO=1은 2P만 참가시켰음(관찰: 1015=2). 고친 뒤 1015=3. 이전 "2인" 실행(two, w3, w5, mix, w_*two)은 실제로 2P 단독이었음. 2인 재측정: runtime/log/tp0-tp6
- [완료] 2차: foes (9FB1-BE4F): 03_foes_a/b.c, bugs/foes.md. 미해결: 큰 병사의 3연속 던지기(A39D, A1A0)는 실행에서 나오지 않음
- [진행] flow, maps, boss, 2인 실행률 측정(tp0-tp6). 셀 b7의 뜻은 maps가 판정 중(enemies_a: 코어 방 / foes: 모퉁이 뒤 첫 방도)
- [완료] 2차: maps (BE50-C9AB, b0:74F7-7FFF): 04_stage_map.c, 04_aim_collision_names.c, bugs/maps.md, docs/mazes.md. 셀 b7 = 핵이 있는 방(9칸 모두; 각각 모퉁이 다음 첫 방이기도 함). 79A2는 정상 플레이로는 사실상 도달 불가(추론)
- [진행] flow, boss, 2인 실행률 측정(tp0-tp6)
- 2인 실행률 측정(tp0-tp6) 끝: 메인 17158/18060 (95.0 %), 사운드 4420/4771 (92.6 %), 목록과 어긋남 없음
- [완료] 2차: flow (8000-8B06, b0:6000-6FFF, b0:7007-74F6): 01_main_flow_a/b.c, bugs/flow.md, references/k007452.md. 미확인: 코인 출력 b6, 000E에 $3F, RAM 이름 13D/18C, 8A6E의 의도
- 수정안 주의: 17A/18A 바이트 합 E686/5106 유지 필요, 80EA는 여분
- [진행] boss 하나 남음. 그 뒤: src 재생성, build, lwasm, Ghidra 저장, README/STATE 마무리

## 2026-12-26 13:40 2차 분석 병합
- 8개 범위 모두 의사코드(14개 파일), bugs/*.md, 노트 완료. boss는 파일 완료, 최종 보고(마지막 실행률 측정)만 남음
- src 재생성 -> 자체 어셈블러와 lwasm 4.23 모두 원본과 같음(main, sound), 그래픽/PROM 8개 일치
- Ghidra: 이름과 주석 main 19,635, sound 6,146개 적용, 실패 0, 두 프로그램 모두 "Save succeeded"(analysis/ghidra_*.log)
- 실행률: 메인 17,517/18,060 (97.0 %), 사운드 4,420/4,771 (92.6 %)
- 미해결(미확인): 코인 출력 b6, 000E에 쓰는 $3F, 작업 RAM 이름 13D/18C, 8A6E의 의도, D280, 큰 병사의 3연속 던지기(A39D) 미실행, 사운드 805D의 실제 기판 동작
- 하지 않은 것: 재배치(코드 밀기) 시험, 다른 세트의 실행, 수정안 시험(ROM 패치 금지)
- 다음 세션 프롬프트: "analysis/STATE.md를 읽고, 재배치 시험(빌드 산출물만 사용, 원본 ROM은 그대로)을 승인 여부부터 확인한 뒤 진행하라"
- [완료] 2차 분석 전체(8개 범위). boss 최종 보고 반영: roller_* -> lander_*, 남은 "BUG?" 표시 정리. 최종 재생성 후 재조립 2종 일치, Ghidra 저장 성공(main 19,637, sound 6,146)
- 최종 실행률: 메인 17,577/18,060 (97.3 %), 사운드 4,420/4,771 (92.6 %). 위의 97.0 %는 이전 값
- 추가 미확인: 큰 병사의 2인 표적 선택(6BAA-6BCD), 6CCD(손상된 상태의 3연속), 둘 다 코드로만 분석

## 2026-12-26 3차: 미확인 항목 확인 + 재배치 시험
- 사용자 승인: "미확인 요소확인이랑 재배치 시험 승인." -> 수정한 ROM을 runtime/ 아래에 따로 만들어 MAME에서 실행하는 것 허용(roms/, build/, src/는 그대로)
- 재배치: 메인 8부분, 사운드 2부분, 둘 다. 12개 시나리오씩 132번 실행 중 128번이 원본과 프레임 단위로 같다. 다른 4번은 모두 s6god이며 원작 버그 AB11(코드 바이트를 조준 데이터로 읽음) 때문이다. 떨어뜨리면 안 되는 자리는 analysis/map/keep_together.txt

## 2026-12-26 4차: 사용자 승인 "1,2,3,4"
- (1) 미실행 코드 분류와 실행 시도 (2) 버그 수정안을 넣은 ROM을 runtime/ 아래에 따로 만들어 MAME에서 검증 (3) 다른 세트 실행 확인 (4) 메인 의사코드를 떼어내 MAME과 비교 검증. roms/ 원본은 그대로 둔다
- [완료] (1) 미실행 코드: 메인 409, 사운드 349 명령을 이유별로 분류. docs/unreached-code.md (tools/unreached.py가 실행 기록과 대조). 새 시나리오는 runtime/reach.sh
- [완료] (2) 수정 33개를 소스 수준으로 작성(analysis/fixes/fixes.txt). 원본과 수정판의 측정값은 docs/suspected-bugs.md. 처음의 8F56 수정은 부족해 901E를 더했음. 89C4는 측정 못 함, 8A06은 확인 방법 없음. 전부 넣은 ROM은 12개 시나리오 150초를 리셋 없이 마침
- [완료] (3) 7개 세트 실행: docs/set-differences.md의 "실행 확인"
- [완료] (4) 메인 의사코드 검증: tools/pv_build.py, tools/pv.py, runtime/pv. 의사코드 오류와 빠진 본문(burst_init_sizes, burst_end_check, svc_draw_pattern, enemy_die, enemy_die_run, player_set_body)을 고쳤고, 새 버그 BB9A를 찾음
- 의사코드 비교 최종: 함수 782/825, 호출 19,427/19,449 일치. 설명된 22번은 README. 미확인으로 남은 것: 이름 입력(name_*) 함수의 의사코드 비교, 89C4 측정, D280의 의도, 8A6E의 원래 목적, 실제 기판의 동작, gryzor1 스테이지 1 데모가 gryzor보다 일찍 끝나는 이유
- 최종 검증: 재조립 3개 ROM(자체, lwasm)과 그래픽/PROM 일치, Ghidra "Save succeeded" 둘 다, pseudo_check와 pseudo_protos 통과
- 다음 세션 프롬프트: "analysis/STATE.md를 읽고, 이름 입력 함수의 의사코드 비교(runtime/pv/flow_pv.lua로 순위에 드는 게임 오버를 만들어 기록)를 진행하라"

## 2026-12-31 이어서
- [완료] 이름 입력 함수의 의사코드 비교(tools/mame/names_pv.lua: 게임 단계 7을 강제). 오류 1개 수정: 플레이어별 글자 수는 $3310과 $3315. 최종 791/825 함수, 19,528/19,550 호출
- [완료] 89C4 측정: 드럼 11이 27-255틱 -> 항상 42틱. b0:7D4D는 데모 소리를 끈 이름 입력에서 실행됨
- 위의 "미확인" 중 이름 입력과 89C4는 해결. 남은 것: 8A06(쓰는 곡 없음), D280의 의도, 8A6E의 원래 목적, 실제 기판, gryzor1 데모의 길이
- 위의 "다음 세션 프롬프트"는 끝난 일. 다음: "gryzor와 gryzor1의 스테이지 1 데모 길이가 다른 이유를 비교하라"

## 2026-12-31 마지막
- [완료] gryzor1 스테이지 1 데모가 짧은 원인: gryzor1에만 있는 두 바이트(B2C5, B2CC). 양방향 교체로 확인. docs/set-differences.md
- [완료] 의사코드 비교 799/825 함수, 19,561/19,583 호출(runtime/pv/traces4.sh 추가). 기록 없는 26개는 runtime/pv/result.txt에서 호출 수 0
- 위의 "다음 세션 프롬프트"(gryzor/gryzor1 비교)는 끝난 일. 이 환경에서 더 조사할 필수 항목 없음
- 미확인: 두 바이트가 손상인지 의도인지(다른 gryzor1 덤프 필요), 8A06(쓰는 곡 없음), D280의 의도, 8A6E의 원래 목적, 실제 기판
- 다음 세션 프롬프트(선택): "runtime/w_foes, runtime/w_enemies_a의 시나리오로 foe4_leaper, foe10_edge_stopper, target_11_main의 호출을 기록해 의사코드와 비교하라"

## 2026-12-31 강제 시나리오로 의사코드 비교 마무리
- [완료] 816/825 함수, 19,687/19,709 호출. 이번에 새로 비교한 함수에서 의사코드 오류 없음. 남은 9개: main_start, irq_handler, 죽음 처리 7개(호출로 들어가지 않음)
- 도구: tools/mame/force.lua(강제 조건), tools/mame/pvtrace.lua의 PV_WITH(시나리오), runtime/pv/traces5.sh(기록 전체)
- 주의: MAME 자동 실행 스크립트에서 dofile을 바꿔도 하위 스크립트에는 적용되지 않는다. lib.lua가 두 번 로드되면 먼저 만든 tap이 사라진다
- 위의 선택 프롬프트(foe4_leaper 등)는 끝난 일. 남은 것은 자료가 있어야 풀리는 미확인 항목뿐(다른 gryzor1 덤프, 실제 기판, 원작자의 의도)
- 다음 세션 프롬프트: 없음(새 자료나 새 목표가 있을 때 시작)

## 2026-12-31 데이터 편집 도구와 추가 검색
- [완료] tools/edit.py: extract / preview / build / check. 95블록 42,706바이트 왕복 동일, 맵 해석은 MAME의 타일 RAM과 대조(스테이지 0, 2, 5 전부 일치; 3은 스크롤 중인 줄만 다름; 6은 대조하지 않음). 문장, 적, 맵 띠, 미로 수정이 게임에 나타나는 것을 확인. 추가한 블록과 room_layout, 기지 4의 수정은 빌드만 확인
- [정정] b9:6DA0의 word_6DA0은 별도 데이터가 아니라 maze_stage4 마지막 칸의 끝 2바이트. 노트를 고치고 src 재생성(ROM 동일)
- [완료] 추가 검색: references/real_board.md. gryzorm의 프로그램 ROM 배선 해독(tools/gryzorm.py), gryzor set 1 기반임을 확인
- 미확인(자료를 찾지 못함): gryzor1의 두 바이트가 손상인지 의도인지, 8A6E의 원래 목적, D280의 의도
- 다음 세션 프롬프트(선택): "tools/edit.py에 팔레트와 적 능력치(hit points, 크기)를 추가하라" 또는 "gryzorm의 133곳 차이를 분석하라"

## 2026-12-31 편집 도구 확장과 gryzorm 분석
- [완료] tools/edit.py에 hitpoints.txt(29종의 크기와 HP)와 palettes.txt(색 목록, 세트 0-10) 추가. 167블록 44,022바이트 왕복 동일. MAME에서 종류 0D의 HP(6 -> 51)와 colours_02 변경을 확인. 다른 종류의 HP, 팔레트 세트 구성 변경은 빌드만 확인
- [완료] gryzorm의 차이 전부 분류(docs/set-differences.md): 비디오를 맡는 두 번째 6809 프로그램, 뱅크 전환 134곳 교체, 나머지 12구간
- 미확인: gryzorm의 89C8(b0:60E3 루틴의 정체), b10:6DEA 데이터 변경의 의도, $F800에 두 번 쓰는 이유. gryzor1 두 바이트, 8A6E, D280은 그대로
- 다음 세션 프롬프트: 정해진 남은 작업 없음. 새 목표를 지정할 것

## 2026-12-31 작업 디렉터리 정리
- runtime/(2.0 GB)의 임시 파일을 삭제했다. 위 기록의 옛 경로는 다음으로 바뀌었다: runtime/w_<범위>/의 스크립트 -> analysis/evidence/<범위>/, 실행 로그(runtime/w_*/*.txt, runtime/log/*.txt) -> analysis/evidence/logs.tar.xz, runtime/log/*.cov -> analysis/coverage/all.cov, runtime/pv의 입력과 스크립트 -> tools/pv/, runtime/pv/result.txt -> analysis/pseudocode/pv_result.txt, runtime/reach.sh -> tools/mame/reach.sh, runtime/w_fbe/tables.md -> analysis/evidence/data_formats_fbe.md, runtime/w_fc9/helpers.md -> analysis/evidence/enemy_helpers_fc9.md, runtime/w_driver/commands.md -> analysis/evidence/sound/driver_commands.md
- 보관하지 않은 것: 수정/재배치 시험용 ROM 세트, 프레임 기록, 의사코드 비교용 호출 기록(.trc), 스냅샷, 노트를 만들던 1회용 스크립트, ANNOTATE*.md. ROM 세트와 기록은 도구로 다시 만들 수 있다
- runtime/은 이제 임시 폴더다. 보관할 것은 여기에 두지 않는다

## 2026-12-31 PC 엔진 이식
- [완료] pce/build/contra.pce(1 MB HuCard)와 그 소스 pce/src(한글 주석, 단독 조립, 같은 ROM). 설계, 확인 범위, 다른 점: pce/PLAN.md. 원본 src/의 주석은 한글(영어 노트의 사본: analysis/evidence/notes_en.tar.xz)
- 상태 비교: 8개 스테이지 x 2500프레임이 아케이드와 일치(임시 변수 제외). 비교 도구는 pce/test
- 미확인: 실제 PC 엔진과 다른 에뮬레이터, 사람이 하는 전체 플레이, 귀로 듣는 소리의 평가, 최종 ROM으로 한 2인용 비교
- 남은 개선거리: 스테이지 5의 속도(약 94 %), 배경 두 층의 다른 속도, 음색 다듬기
- 다음 세션 프롬프트(선택): "pce/PLAN.md를 읽고 최종 ROM으로 2인용 비교(K_TWO=1)를 다시 돌린 뒤 스테이지 5의 속도를 개선하라"

## 2026-12-31 PC 엔진판: 배경 분리와 스프라이트 개선
- [완료] 스테이지 0, 6의 먼 층을 래스터 분할로 분리, 스테이지 3의 폭포수 움직임, 철탑과 야자수의 스프라이트화. 스프라이트의 빈 셀 제거, 점수 줄을 맨 뒤로, 넘칠 때 병사의 순서 교대. 확인 범위와 수치: pce/PLAN.md
- [정정] 코드 배치용 실행 통계(runtime/prof)를 정리하면서 지워 ROM이 재현되지 않았다. 다시 만들어 pce/tools/prof에 보관. 앞의 ROM과는 배치가 다르다
- 미확인: 실제 PC 엔진과 다른 에뮬레이터(래스터 분할의 줄 위치 포함), 사람이 하는 전체 플레이, 소리의 청취
- 위의 뒤에 속도 개선(아래)

## 2026-12-31 PC 엔진판: 속도 개선
- [완료] 색 갱신, 점수 글자, 스프라이트 캐시, 기록 훑기. 1300프레임에 늦은 그림: 스테이지 3 75 -> 22, 5 89 -> 37, 6 40 -> 18, 나머지 0. 상태 비교 통과, 화면은 이전 ROM과 82장 비교(다른 5장은 폭포의 위상, 한 프레임의 시차, 점수를 올리는 중의 한 장)
- 미확인: 실제 PC 엔진과 다른 에뮬레이터, 사람이 하는 전체 플레이, 소리의 청취
- 다음 세션 프롬프트: 정해진 남은 작업 없음. 직접 플레이한 뒤 고칠 것을 지정할 것

## 2027-01-01 작업 디렉터리 정리
- 다시 만들 수 있는 생성물을 지웠다: build/, edit/preview/, pce/gen/, pce/build의 목록 파일, runtime/. 지우기 전에 복사본에서 모두 없애고 다시 만들어 바이트 단위로 같음을 확인했다
- 보관: pce/build/contra.pce, 소스, 분석 결과, 도구, 원본 ROM, 자료. pce/tools/prof는 지우면 ROM이 달라지므로 반드시 둔다

## 2027-01-01 PC 엔진판: 플레이에서 나온 결함 수정
- [수정] 기지의 배경 타일이 글자 타일 40개(빈 타일 포함)를 덮던 것: 타이틀 아래에 남던 깨진 타일과 방 전환의 줄무늬의 원인. 글자를 1008번부터로 옮기고 한도를 검사한다
- [수정] 글자를 쓰는 중에 인터럽트가 들어오면 VDC 레지스터가 어긋날 수 있던 것(v_put)
- [수정] 그리는 과정, 옛 색, 지난 화면의 스프라이트가 전환 때 보이던 것: 다 그린 다음 켠다. 기지의 방은 숨은 반쪽에 그린다
- [수정] 타이틀 곡 4D와 엔딩 49: 8트랙 가운데 앞의 6개만 쓰던 것. 상관은 pce/PLAN.md
- 자동 시험이 놓친 까닭: 상태 비교는 RAM만 보고, 화면 비교는 전환의 순간을 찍지 않았다. pce/test/trans.sh 를 더하고 tune.sh 를 고쳤다
- 미확인: 사용자가 본 "글리치 캐릭터 두 개"가 위의 것과 같은지, 실제 PC 엔진과 다른 에뮬레이터, 귀로 듣는 평가, 사람이 하는 전체 플레이
- 다음 세션 프롬프트: "새 ROM을 플레이해 본 결과(어느 에뮬레이터인지 포함)를 바탕으로 남은 결함을 고쳐라"

## 2027-01-01 PC 엔진판: 두 번째 플레이의 지적
- [수정] 타이틀 곡의 박력: 스테이지 곡보다 약 4 dB 큰 원작의 비율로 맞추고 베이스를 두 채널로. 다른 곡의 음량은 원작의 비율 그대로 둔다(사용자 확인)
- [수정] PRESS START 화면의 아래가 잘리던 것: 글자 화면을 16줄 위로. FREE PLAY 삭제(사용자 요청)
- [수정] 물체 기록 지우기(869A, b0:721A)가 이식판의 색 대기열($1E00부터)을 지우던 것: 이름 입력 뒤 꺼진 화면과 테두리가 빨갛게 되었다
- 사용자 확인: 앞의 글리치는 없어진 것 같다
- 미확인: 실제 PC 엔진과 다른 에뮬레이터, 사람이 하는 전체 플레이
- 다음 세션 프롬프트: "새 ROM을 플레이해 본 결과를 바탕으로 남은 결함을 고쳐라"

## 2027-01-01 PC 엔진판 1.00
- 사용자가 첫 스테이지를 플레이해 통과시켰다. 이 ROM이 1.00이고, 버그를 고칠 때마다 0.01씩 올린다(pce/CHANGELOG.md)
- 임시 파일과 생성물을 지웠다. 도구와 원본 ROM은 다음 수정에 필요하므로 둔다
- 미확인: 둘째 스테이지부터의 사람 플레이, 실제 PC 엔진
- 다음 세션 프롬프트: "pce/CHANGELOG.md와 pce/PLAN.md를 읽고, 사용자가 알려 준 결함을 고쳐 1.01을 내라"
