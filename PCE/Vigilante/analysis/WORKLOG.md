# 작업 로그

## 2026-12-23 Phase 1

- ROM 해시 확인, REA/IDA/Ghidra 가용성 확인. 두 도구 모두 HuC6280 미지원.
- IDA MCP에 다른 프로젝트(hinotori3) DB가 있어 건드리지 않음.
- `TiCoKH/Ghidra_HuC6280`을 `analysis/third_party/`에 clone(실행 코드 없음), 결함 확인 후 패치 빌드.
- 첫 SLEIGH 컴파일은 XDG 격리 전이라 `~/.config/ghidra/ghidra_12.2_PUBLIC/`의 `application.log`, `java_home.save`에 기록됨. 이후 빌드와 headless는 작업 디렉토리 안에서만 기록.
- opcode 256개 대조: 불일치 0.
- 뱅크 0 import, 벡터 시드 분석, 프로젝트 저장 및 재열기 확인(함수 26개).

## 2026-12-23 Phase 2

- 뱅크 1–5, overlay 9–10 / $4C–$4E 적재. 큐($E1AA/$E188), 객체표($6C80), 상태표($6386), 사운드/스크립트 분기표 시드.
- 정정: JMP ($2024)는 작업 큐 디스패치. 큐의 후속 레코드는 $E87A 뒤에서만 인자.
- SLEIGH 간접 JMP 괄호 표기 수정, opcode 256개 재검증(불일치 0), DB 재생성.
- analysis/work/bank0/ 는 재생성 때의 Bank0Triage 출력(Phase 1 산출물은 보존).

## 2026-12-23 Phase 3

- 객체 번호 $20–$4F가 플레이어 상태임을 확인($4C83 호출, $2755 차감, Run 컨티뉴).
- 이동·점프·공격·피격·잡기·부활 흐름을 phase3/player_fsm.c로 재구성.
- scripts/anim.py로 애니메이션 프레임과 피격/공격 상자 해독(ROM 뱅크 6). 적 공격 판정 $E2DB로 $27EE=피격 상자 확인.
- 점프·공격 tick 수는 디스어셈블 산술을 별도 Python으로 계산(실행 검증 아님).
- Ghidra DB 변경 없음. Tavily로 조작법 확인(검색 발췌만, 본문 추출 실패).
- 디컴파일러 시험: DecompAt.java 추가. tuned 모드에서 D 분기 잡음 제거, ROM 상수 접힘 확인. 로그 work/decomp_{test,tuned}.log.
- rizin 검토: rz-ghidra는 같은 Ghidra 디컴파일러라 추가 이득 없음으로 판단. 설치 안 함.

## 2026-12-23 Phase 3 실행 검증 (사용자 허용)

- MesenCE 2.2.1 testrunner로 ROM 실행. $30 생성($F483), 처리 순서, 지상 공격 이동 없음, $3C–$3F(매달림) 확인.
- 이동·공격·점프 tick 수가 정적 예측과 일치. 연타 창 설명 보완, 하강 중 입력은 착지 후 실행.
- 메모리 조작($2753, $2757, $27C9, $27D6)은 VERIFY.md에 명시. ROM 미수정.

## 2026-12-23 Phase 4: 전체 ROM 디스어셈블 소스

- `disasm/` 생성, 원본과 바이트 일치. 동적 커버리지 3차(5개 스테이지 통과 포함). 보고서 `phase4/REPORT.md`.
- 재배치 시험으로 숫자 포인터를 찾아 라벨화. 원본 게임의 범위 밖 읽기 3건 확인(REPORT §4.2).
- 실행은 MesenCE testrunner, ROM 원본은 수정하지 않음(시험용 변형 ROM은 `phase4/reloc/build/`). Ghidra DB 변경 없음.

## 2026-12-24 Phase 5: 적·보스 상태 머신, 공격·피해·HP

- 상수 전파 추출기로 객체별 상태표·공격값·HP를 뽑고, 레벨 데이터에서 출현 규칙을 해독. 보고서 `phase5/REPORT.md`.
- MesenCE 실행으로 피해량·보스 피해 표·재생 주기·상태 전이를 대조. 메모리 조작 내용은 보고서 §6.
- 이름 정정: `stage_sound_table` → `armed_spawn_interval`. `$2D7F` 표 주석을 "변종 번호"로. 재조립 일치 유지.
- Ghidra DB 변경 없음, REA 미사용. ROM 미수정.

## 2026-12-26 Phase 6: 전체 의미 해석

- 7개 구역으로 나눠 디스어셈블을 읽고 이름·설명·상태표를 작성. `merge_parts.py`로 합쳐 `gen.py`가 소스에 넣는다.
- 새 도구: `view.py`, `boxes.py`, `render.py`, `merge_parts.py`, `probe_box.lua`, `box_runs.sh`, `box_runs2.sh`, `defeat.py`.
- 실행: MesenCE, 봇 조작. 보스 게이지·무기를 메모리로 조작한 실행이 있음(REPORT §9). ROM 미수정, Ghidra DB 변경 없음, REA 미사용.
- 정정: 좌표 1/16px, 배치 열 32px, 피격 가능 상태(`objects.py`의 `$689D` 오인), `$27DB` bit1, 펀치 경직 상태.
- 재배치 시험으로 회귀 1건(`$E043`의 VRAM 주소가 라벨로 바뀜)을 찾아 고침. 도구 `vramdump.lua` 추가.

## 2026-12-30 Phase 7: 미관측 동작 실행 확인

- `probe_rest.lua`, `rest_runs.sh` 추가. `bot.lua`에 `REST_GOAL=hang`일 때 자동 오르기를 끄는 조건과 `BOT_NOGOD` 추가.
- 메모리 조작: god/ghost 모드, 무기 지급(총알 시험), `hit_events` bit0 주입(매달림 시험). ROM 미수정.
- 정정 2건(막대 적 펀치 경직, 매달림 피격)을 소스 설명과 보고서에 반영.

## 2026-12-30 Phase 8: 버그 수정판, 한글 주석, 정리

- `fixes.py`, `korean.py`, `probe_fix.lua`, `fix_runs.sh`, `fix_compare.py` 추가. `gen.py`가 `BUGFIX` 조건부 조립을 넣는다.
- 수정판을 원본과 같은 실행 24개씩으로 비교. 메모리 조작: god/ghost 모드, 무기 지급, 매달림 피격 비트 주입.
- 첫 시험에서 수정 5의 결함(벽에서 뒷걸음질만 함)을 찾아 보완했고, 원본 버그 `$B78B`를 새로 찾았다.
- 사용자 지시로 임시 파일을 삭제(9.7GB에서 36MB). Phase 1 시점의 Ghidra DB 백업(`work/`)도 삭제.
