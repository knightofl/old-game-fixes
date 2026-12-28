# Kicker / Shao-lin's Road (Konami GX477) 디스어셈블 소스

프로그램 ROM($6000-$FFFF, 40KB) 전체의 6809 어셈블리 소스와 그래픽/PROM 자산.
재조립 결과는 원본과 바이트 단위로 같다. kicker, shaolins, shaolinb 세 세트는 프로그램이 같고 그래픽만 다르다.

## 빌드
    python3 -I tools/build.py        # src/main.asm -> build/477l03.d9, 477l04.d10, 477l05.d11 + 원본 비교
    python3 -I tools/gfx.py build    # assets/ -> 그래픽/PROM ROM + 원본 비교

문법은 lwasm 스타일(`<<` 5비트, `<` 8비트/direct, `>` 16비트)이며 lwasm 4.23으로도 원본과 같은 결과가 나오는 것을 확인했다(`cd src; lwasm --6809 --raw -o kicker.bin main.asm`).
코드를 수정하면 `rom_checksum_tbl`($FC63)의 체크섬도 고쳐야 자가 진단을 통과한다.

## 게임 수정하기
    python3 -I tools/build.py --mod  # 체크섬을 자동으로 맞춰 build_mod/ 에 저장 (원본과 달라도 됨)

- 빈 공간은 약 900바이트이고, 코드가 늘면 끝부분의 `FILL`이 자동으로 줄어든다.
- 코드/데이터 사이에 바이트를 넣어 주소를 밀어도 동작하는 것을 시험했다(tools/relocate.py, tools/reloc_test.sh).
- 예외: `$AEC3-$AF9B`의 6바이트 사운드 요청 루틴은 서로 붙어 있어야 한다.
- 명령을 추가하면 실행 시간이 달라지고, short branch 범위를 넘으면 어셈블러가 오류를 낸다.

### 원작 버그 수정판
    python3 -I tools/bugfix.py                    # build_fix/flame-score/kicker.zip
    python3 -I tools/bugfix.py flame score throw  # build_fix/flame-score-throw/kicker.zip

- flame: 보스 불꽃의 첫 단계가 보이지 않던 문제. score: 점수 표시가 떠 있을 때 이전 점수가 다시 들어가던 문제.
- throw: 적의 투척 빈도가 난이도를 따르게 하는 고난도 변형. 원작의 의도가 불분명하므로 버그 수정으로 보지 않으며 기본에서 제외했다.
- `src/`는 바뀌지 않는다. MAME에서는 체크섬 경고가 나오는 것이 정상이다.

## src/
| 파일 | 내용 |
|---|---|
| main.asm, ram.inc | 전체 include, 하드웨어/RAM 이름 |
| boot_main, irq_coins | 초기화, 작업 큐 루프, IRQ, 입력, 코인 |
| attract, game_flow | 타이틀/데모, 게임 상태 흐름 |
| screen_tasks, task_anim, sprites_timers | 화면 출력 작업, 애니메이션, 스프라이트 |
| player, enemies, boss, doors_hud, stage_hazards | 게임 로직 |
| sound_command, sound | 사운드 명령, NMI 드라이버(SN76489A x2) |
| test_mode, selftest | 서비스 모드, 리셋/자가 진단 |
| boss_intro | 첫 적 무리를 물리친 뒤 보너스 계산과 보스 등장 |
| data_* | 테이블, 스테이지 맵, 액터, 음악, 기타 데이터 |

## 소스 재생성
`src/`는 생성물이다. 이름과 주석은 `analysis/notes/*.notes`, 점프 테이블은 `analysis/map/`에서 고친다.

    tools/run.sh                     # Ghidra DB 갱신 및 덤프
    python3 -I tools/gen.py          # src/ 재생성 (src/를 직접 고친 내용은 사라짐)

## C 형태 의사코드
analysis/pseudocode/ : 게임 로직을 읽기 위한 자료. 06_sound.c를 빼면 컴파일해 실행하는 용도가 아니다.
각 함수의 `@XXXX`는 src/ 주석에 있는 ROM 주소다.
`06_sound.c`(사운드 드라이버)만은 실제로 실행되는 C 코드이며, `tools/sound_test.sh`로 MAME의 사운드 칩 출력과 비교한다. 검사: `python3 -I tools/pseudo_check.py`

## 실행 확인 (MAME)
    tools/mame.sh trace.lua 200      # 창 없이 실행, 기록은 runtime/log/

MAME으로 확인한 내용과 원작 버그: references/runtime-findings.md

원작 버그, 수정판, PC엔진판의 차이: docs/bugs-and-differences.md

## 주의
- 이름과 주석은 정적 분석에 따른 해석이며 원작의 심볼이 아니다. 주석의 `?`는 추측이다.
- 하드웨어 사양 출처: references/
