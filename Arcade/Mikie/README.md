# Mikie (Konami GX469, 1984) 디스어셈블 소스

프로그램 ROM 4개 전체의 어셈블리 소스(메인 6809 40KB, 사운드 Z80 8KB)와 그래픽/PROM 자산.
재조립 결과는 원본과 바이트 단위로 같다. 대상은 부모 세트 `mikie`이며 mikiej, mikiek은 프로그램이 같고 그래픽만 다르다.
mikiehs(High School Graffiti)는 프로그램이 달라 `hs/`에 소스를 따로 만들었다. 차이는 docs/mikiehs.md에 있다.

## 빌드
    python3 -I tools/build.py        # src/ -> build/, 원본과 비교
    python3 -I tools/gfx.py build    # assets/ -> 그래픽/PROM ROM, 원본과 비교

메인은 lwasm 4.23으로도 같은 결과가 나온다: `cd src/main; lwasm --6809 --raw -o main.bin main.asm`
코드를 고치면 자가 진단의 ROM 합($FB6D 표, 사운드는 $0140)도 맞춰야 한다. 화면의 KONAMI 문구를 고치면 복제 방지 코드가 동작한다(docs/findings.md).

## mikiehs 소스 (hs/)
    python3 -I hs/tools/build.py     # hs/src -> hs/build, 원본과 비교
    python3 -I hs/tools/gen.py       # hs/analysis/*/notes -> hs/src
    hs/tools/run.sh main             # Ghidra DB (hs/analysis/ghidra)

`hs/tools`는 `../tools`의 심볼릭 링크다. 주석은 `hs/analysis/*/notes`에서 고친다.

## src/main (6809)
| 파일 | 내용 |
|---|---|
| main.asm, ram.inc | 전체 include, 하드웨어/RAM 이름 |
| boot_main, attract_mode, player_opening | 초기화와 IRQ, 대기 화면과 데모, 오프닝 |
| game_flow, game_over, stage_intro | 게임 상태 흐름, 이름 입력, 방 시작 연출 |
| screen_tasks, sprite_build | 화면 출력 작업, 스프라이트 |
| player_move, player_stairs, player_lane | 주인공 이동 (방, 복도의 계단, 비탈) |
| headbutt, item_throw, hearts, heart_goal | 박치기, 던지기, 하트와 표시판 |
| zone_check, room_init, room_step, room_timers, room_events, door_events | 벽/좌석 판정, 방과 문 처리, 주기 처리, 피격 |
| enemy_path, enemy_rooms, enemy_corridor, enemies_hall2, teacher | 길 찾기와 적 |
| sound_request, scene_ending | 사운드 요청, 엔딩 |
| test_mode, selftest | 서비스 모드, 자가 진단 |
| data_* | 표, 방 배치, 메시지, 애니메이션 |

## src/sound (Z80)
sound_main(리셋, 명령 해석, 슬롯), sequencer(음악 연주기), sound_data(곡), sound_fx(효과음 루틴), sound_tables

## 주석 고치기
`src/`는 생성물이므로 직접 고치면 다음 생성 때 사라진다. 이름과 주석은 `analysis/{main,sound}/notes/`, 코드 범위와 표는 `analysis/{main,sound}/map/`에서 고친다.

    python3 -I tools/gen.py                     # src/ 재생성
    python3 -I tools/view.py 6c74 6d00          # 최신 notes로 목록 보기 (사운드는 sound START END)
    python3 -I tools/view.py --check 6000 cf59  # 주석 비율과 충돌 검사
    tools/run.sh main; tools/run.sh sound       # Ghidra DB에 저장

## 원작 버그 수정판
    python3 -I tools/bugfix.py                 # build_fix/path-rank-items-aim-patrol/mikie.zip
    python3 -I hs/tools/bugfix.py              # mikiehs용. hs/build_fix/ 에 만든다
    python3 -I tools/bugfix.py rank items      # 원하는 것만 골라서

- path 추적자의 길 찾기, rank 순위표의 STEP, items 빈자리 표시 시간, aim 없는 상대 조준, patrol 멈춘 채 남는 추적자
- sound(효과음 $0B의 둘째 채널)는 원작에서 들리던 소리가 바뀌므로 기본에서 뺐다. 넣으려면 여섯 이름을 모두 적는다
- `src/`는 바뀌지 않고 고친 소스는 출력 폴더의 `src/`에 있다. 자가 진단의 ROM 합도 맞춘다. MAME의 체크섬 경고는 정상이다

## 실행 확인 (MAME)
    M_TAG=test M_STAGE=4 M_SNAP=600 tools/mame.sh probe.lua 120   # 무작위 플레이. 로그는 runtime/log, 화면은 runtime/snap
    M_SET=mikiehs M_TAG=hs M_STAGE=2 M_SNAP=600 tools/mame.sh probe.lua 120
    M_TAG=c_rank M_CASE=rank tools/mame.sh cases.lua 60           # 특정 조건 확인

## PC 엔진판 (pce/), 버전 1.0
버전 기록과 체크섬은 pce/CHANGELOG.md에 있다.

    python3 pce/tools/build.py               # pce/build/mikie.pce, mikiej.pce(신입사원 석돌이). 256 KB HuCard. cc65 필요
    python3 -I pce/tools/make_source.py      # 한글 주석 소스 pce/src를 만들고, 그것만으로 조립한 ROM이 같은지 확인
    sh pce/src/build.sh                      # pce/src만으로 조립

조작: 방향 패드, II와 I = 버튼 1과 2, RUN = 1인용 시작과 일시 정지, SELECT = 2인용 시작. 설계와 원작과의 차이는 pce/PLAN.md, 소스 읽는 법은 pce/src/README.md

## 주의
- 코드 해석은 정적 분석이고, 주요 의문은 MAME으로 확인했다(references/runtime-findings.md). 이름과 주석은 해석이며 원작의 심볼이 아니다. `?`가 붙은 주석은 추측이다.
- `loc_XXXX`는 루틴 안의 짧은 분기 위치로, 일부러 주소 이름을 그대로 두었다.
- 하드웨어 자료와 출처: references/mame-mikie-hardware.md
