# Contra (Konami GX633, 1987) 디스어셈블 소스

MAME 부모 세트 `contra`(US/Asia set 1)의 메인(HD6309E)과 사운드(MC6809E) 프로그램 전체 소스, 그래픽/PROM 자산.
재조립 결과는 원본 ROM과 바이트 단위로 같다. 자체 어셈블러(tools/asm6809.py)와 lwasm 4.23 두 가지로 확인했다.
이름과 주석은 분석하면서 붙인 것이며 원래의 심볼이 아니다. 코드 해석은 정적 분석이 바탕이고, 버그 후보와 주요 동작은 MAME에서 실행해 확인했다(강제로 만든 상황은 그렇게 적음). 실제 기판에서는 확인하지 않았다.
MAME에서 메인 명령의 97.7 %, 사운드 명령의 92.7 %가 실행되었고, 실행된 주소는 모두 목록의 명령 시작과 일치한다(2026-12-26). 실행되었다는 것이 그 해석이 옳다는 증명은 아니다.

## 빌드
    python3 -I tools/build.py          # src/ -> build/ 633i02.17a, 633m03.18a, 633e01.12a + 원본 비교
    python3 -I tools/gfx.py build      # assets/ -> 그래픽 ROM 4개, PROM 4개 + 원본 비교
    python3 -I tools/gfx.py extract    # roms/ -> assets/ (수정한 PNG를 덮어쓴다)
    cd src/main; lwasm --6809 --raw -o main.bin main.asm   # 다른 어셈블러 (src/sound도 같음)

문법은 lwasm 스타일(`<<` 5비트, `<` direct, `>` 16비트).
코드를 바꾸면 `rom_checksums`($80E6)의 두 합도 고쳐야 전원 검사를 통과한다(`tools/fix.py`는 자동으로 계산).

## 재배치와 수정
코드를 밀어 옮긴 ROM을 `runtime/` 아래에 만들어 MAME에서 원본과 프레임 단위로 비교했다. 132번의 실행 중 128번이 같았고, 나머지 4번은 모두 한 시나리오(s6god)에서 원작 버그 AB11이 코드 바이트를 데이터로 읽기 때문이었다(docs/suspected-bugs.md).
떨어뜨리면 안 되는 자리는 `analysis/map/keep_together.txt`에 있다.

    python3 -I tools/fix.py roms_fix all          # 원작 버그 수정본: runtime/roms_fix/contra.zip
    K_ROMS=roms_fix tools/mame.sh lib.lua 60      # 그 세트를 창 없이 실행

## PC 엔진판 (1.00)
정식판: `pce/release/contra-1.00.pce`. 버전 기록과 올리는 방법: `pce/CHANGELOG.md`.
`pce/build/contra.pce`(1 MB HuCard)는 이 소스를 옮긴 PC 엔진용 게임이다. 설계, 확인한 범위, 다른 점: `pce/PLAN.md`. 한글 주석이 달린 완전한 소스: `pce/src/`(따로 조립된다: `sh pce/src/build.sh`).

    python3 -I pce/tools/build.py gfx snd         # src/, regions/, roms/ -> pce/build/contra.pce
    python3 -I pce/tools/make_source.py           # pce/src 를 다시 만들고 같은 ROM이 되는지 확인

## 데이터 편집
스테이지 맵, 블록, 적 배치, 적의 HP와 크기, 미로, 팔레트, 화면 문장을 텍스트 파일로 고쳐 새 세트를 만든다. `src/`와 `roms/`는 바뀌지 않는다.

    python3 -I tools/edit.py extract              # src/ -> edit/*.txt (형식은 각 파일 머리말). 이미 있으면 --force 필요
    python3 -I tools/edit.py preview              # edit/ -> edit/preview/*.png: 맵과 적 위치(노란 숫자 = 적 종류), 미로 경로 출력
    python3 -I tools/edit.py build roms_이름       # edit/ -> runtime/roms_이름/contra.zip (--fixes all 을 붙이면 버그 수정도 적용)
    python3 -I tools/edit.py check                # 왕복 변환과 맵 해석 점검

목록은 뱅크의 빈 자리만큼 늘어날 수 있고 포인터와 체크섬은 자동으로 맞춰진다. 없는 번호, 끊긴 미로, 맵보다 긴 스테이지 등은 오류로 멈춘다. 그래픽은 `tools/gfx.py`로 따로 바꾼다.
한계: 음악, 애니메이션, 데모 입력은 편집 대상이 아니다. 타이틀 데모는 녹화된 입력이라 스테이지 0을 바꾸면 어긋난다. 적을 많이 늘리면 빈 기록이 모자랄 수 있다(칩 1은 26칸, 칩 2는 12칸).

## 구성
| 위치 | 내용 |
|---|---|
| src/main | main.asm이 뱅크 0-B와 고정 ROM을 순서대로 include. ram.inc = 하드웨어와 RAM 이름 |
| src/main/bankN* | 뱅크 N($6000-$7FFF). bank6_boss_* 큰 보스, bankA_* 플레이어/보병 그림, bankB_* 스테이지 적 |
| src/main (나머지) | 고정 ROM: boot_and_flow, play_frame, player_*, foot_enemies*, foes_corridor(기지), spawn, stage_flow, map_draw, enemy_types_1-4, data_* |
| src/sound | driver, music_*(연주기, 음색, 곡), fx_*(효과음 프로그램), command_tables |
| assets | 그래픽 시트(PNG, 모니터 방향으로 90도 회전), PROM(16진 텍스트) |
| docs/overview.md | 프로그램 구조, 물체 기록, 스테이지, 뱅크, 사운드 |
| docs/set-differences.md | 다른 MAME 세트와의 메인 프로그램 차이 |
| docs/mazes.md | 기지 두 곳의 미로 지도와 경로 |
| docs/sound-commands.md | 사운드 명령 번호, 뜻(추론), 요청하는 곳 |
| docs/suspected-bugs.md | 원작 버그 후보와 확인 정도 |
| analysis/pseudocode | C 유사 의사코드 14개 파일과 공통 자료형 contra.h (컴파일해 게임으로 쓰는 용도는 아님. MAME 기록과의 비교 결과는 아래) |
| docs/unreached-code.md | 한 번도 실행되지 않은 코드와 그 이유 |
| analysis/bugs | 범위별 버그 근거, 판정, 수정 제안 |
| analysis/fixes/fixes.txt | 소스 수준의 버그 수정 33개. tools/fix.py로 적용, tools/fix_test.py로 측정 |
| edit/, tools/edit.py | 편집용 텍스트와 도구 |
| analysis/gryzorm | gryzorm의 두 번째 CPU 프로그램 디스어셈블 |
| tools/gryzorm.py | 복제판 gryzorm의 섞인 프로그램 ROM을 푸는 도구 |
| tools/pv_build.py, tools/pv.py, tools/pv | 메인 의사코드를 컴파일해 MAME에서 기록한 호출과 RAM을 비교 |
| pce/asm, pce/tools | PC 엔진판의 손으로 쓴 부분, 번역기와 그림/소리 변환기 |
| pce/src | PC 엔진판의 완전한 소스(생성물) |
| pce/test | 아케이드와 PC 엔진판을 MAME에서 나란히 돌려 비교하는 스크립트 |
| tools/mame, tools/covcheck.py | MAME 자동 플레이, 실행 범위 기록, 목록과 대조 |
| analysis/evidence | 버그 문서가 근거로 드는 MAME 스크립트(범위별), 실행 로그 묶음 logs.tar.xz, 화면 데이터 vram |
| analysis/coverage/all.cov | 실행 155회에서 모은 실행 주소와 데이터 읽기(중복 제거) |
| runtime, build, edit/preview, pce/gen | 도구가 만드는 출력. 보관하지 않으며 위의 명령으로 다시 만든다 |
| references | 하드웨어, YM2151, 실제 기판에서 확인된 사실(real_board.md)과 출처 |
| ghidra/contra.gpr | Ghidra 12.2 프로젝트 (이름과 주석 포함) |

## 소스 재생성
`src/`는 생성물이다. 이름, 주석, 데이터 배치는 `analysis/notes/<cpu>/*.notes`에서 고친다(형식: tools/gen.py 머리말).

    python3 -I tools/gen.py main --check   # 노트 검사
    python3 -I tools/gen.py main           # src/main 재생성 (직접 고친 내용은 사라짐)
    tools/run_ghidra.sh main               # Ghidra 데이터베이스에 반영하고 저장
    python3 -I tools/show.py main b0:6111 6160    # 간단한 목록 보기

점프 테이블과 코드 시작점은 `analysis/map/`에 있다. 바꾼 뒤에는 `tools/iterate.sh`(메인) 또는 `tools/run_ghidra.sh sound`와 `tools/flows_sound.py`를 실행한다.

## 의사코드의 확인 정도
메인 의사코드 함수 825개 중 816개를 MAME에서 기록한 호출 19,709번으로 비교해 19,687번이 원본과 같은 RAM 결과를 냈다. 나머지 22번은 비교 방법의 한계로 판단했다: 자동 플레이가 기록 중에 배리어 값을 쓴 경우 6번, 매개변수를 재현하지 못한 경우 13번(eshoot_place, eshoot_lob; 부르는 쪽 함수에서는 일치), 복귀 주소를 버리는 루틴, 끼어든 인터럽트, 반복문 중간의 재진입 각 1번.
기록하지 못한 9개는 부팅(main_start), 인터럽트(irq_handler), 죽음 처리 7개(die_*, dying*)다. 죽음 처리는 호출로 들어가지 않아 따로 기록되지 않으며, 부르는 쪽 함수에 포함되어 비교되었다.
드문 루틴 일부(foe4_*, foe10_edge_stopper, target_11_main, sway_1b_main, object_explode, jumper_jump_fall, svc_draw_pattern, 빈 루틴 등)는 tools/mame/force.lua로 적 종류나 조건을 강제해 기록했다. 의사코드의 확인일 뿐, 게임에서 자연스럽게 나온다는 근거는 아니다. 함수마다 기록된 호출이 모든 분기를 지나는 것은 아니다. 비교한 것은 RAM이며 화면 출력은 비교하지 않았다. 목록은 analysis/pseudocode/pv_result.txt.

    zsh tools/pv/go.sh          # 첫 실행: 비교 프로그램과 runtime/pv/list.txt를 만든다(기록이 없으면 비교는 비어 있음)
    zsh tools/pv/traces.sh      # MAME에서 호출 기록(이어서 traces2-5.sh). 전부 약 430MB, 보관하지 않는다
    zsh tools/pv/go.sh          # 비교 -> runtime/pv/result.txt

## 다른 세트
사운드와 그래픽은 10개 세트가 모두 같고, `contrab`의 메인도 같다. 나머지 세트의 차이는 docs/set-differences.md (7개 세트는 실행해서 확인).
