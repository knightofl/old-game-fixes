# STATE

## 최신: Phase 8 버그 수정판과 한글 주석 완료 (2026-12-30)

- 보고서 `phase8/REPORT.md`. 원본 버그 11건을 고친 `Vigilante (Japan) (En) [bugfix].pce`를 만들었다. 원본 ROM은 그대로다.
- `disasm/build.sh`는 원본과 SHA-256 일치, `disasm/build.sh fixed`는 시험한 수정판(`phase8/fixed.sha256`)과 일치.
- 수정은 `scripts/disasm/fixes.py`, 줄 끝 한글 설명은 `scripts/disasm/korean.py`. `disasm/`은 생성물이라 직접 고치지 않는다.
  수정을 바꾸면 해시가 달라지므로, 시험한 뒤 `phase8/fixed.sha256`을 고치고 `gen.py`를 다시 실행할 것.
- 임시 파일 정리함: 에뮬레이터 홈, 재배치 시험의 중간 산출물, 자동 화면. 실행별 `.cdl`·`.xref`는
  `phase4/dynamic/merged.cdl`·`merged.xref`로 합쳤다(재생성 결과 동일 확인, 실행별 구분은 없어짐). `gen.py`의 입력이므로 지우지 말 것.
  phase5의 `.enemy`·`.look`·`.force`와 phase8의 `.fix`는 gzip으로 압축했다.
- Ghidra DB 변경 없음(Phase 2 저장 상태). REA 미사용.
- 미해결(선택): 개발용 모니터의 `$1C00` 장치, `$E48A`·`$2751`의 의도, 매달림 중 자연 피격 여부, 수정판의 사람 플레이·실기 확인.

## 다음 세션 프롬프트 (최신)

> AGENTS.md, WORKFLOW.md, analysis/STATE.md, analysis/phase8/REPORT.md를 읽고 현재 상태를 요약해줘.
> 그다음 내가 지정하는 부분만 작업하고 멈춰.

## 이전: Phase 7 미관측 동작 확인 (2026-12-30)

- 보고서 `phase7/REPORT.md`. 막대 적 상태 16 도달 불가와 매달림 피격 반복을 정정했다.

## 이전: Phase 6 의미 해석 완료 (2026-12-26)

- 보고서 `phase6/REPORT.md`(여기서 시작), 구역 문서 `phase6/parts/*.md`, 최종 소스 `disasm/`.
- 라벨 1145개와 RAM 271개에 이름과 한국어 설명. 형식 없는 바이트는 `$FF` 채움 8개뿐. 원본과 SHA-256 일치.
- 이름을 고치는 법: `phase6/parts/*.tsv` 수정 → `merge_parts.py`(충돌은 그 안의 `RENAME`, `RAM_NAMES`에서 정함) → `gen.py`.
  `phase4/names.tsv`는 분류 스크립트가 쓰는 내부 이름이라 바꾸지 않는다.
- 보스 격파는 5개 면 모두 실행으로 확인(`phase6/defeat.txt`). 실행 기록 `phase6/dynamic/run1–run4`.
- `objects.py`의 피격 판정 오류를 고쳐 `phase5/states.tsv`를 다시 만들었다.
- 재배치 시험: 원본의 범위 밖 읽기를 재현한 조건에서 전부 일치(REPORT 9절). 새 라벨을 붙이면 같은 숫자의 즉시값(VRAM 주소 등)이
  라벨로 잘못 바뀔 수 있으니, 라벨을 추가한 뒤에는 이 시험을 다시 돌릴 것. 숫자 고정은 `phase4/exprs.tsv`.
- 남은 것(선택): `phase6/REPORT.md` 10절. 필수 작업은 없다.

## 이전: Phase 5 적·보스 분석 완료 (2026-12-24)

- 보고서 `phase5/REPORT.md`, 표 `phase5/*.tsv`, 화면 `phase5/shots/`, 실행 기록 `phase5/dynamic/`.
- 추출기 `scripts/disasm/objects.py`(상태 머신·공격·HP), `stages.py`(스테이지 배치).
  실행 `scripts/mesen/{probe_runs,look_runs,attack_runs}.sh`, `probe_force.lua`.
  주의: `BOT_PROBE`를 쓸 때 `RUN_OUT`이 `analysis/<x>/<y>` 밖이면 `MESEN_SCRIPT_DIR`를 지정해야 한다.
  객체 좌표와 카메라(`$204D/E`)는 1/16 픽셀 단위(Phase 6에서 정정, 이전 표기 1/32는 오류).
- `names.tsv`: `stage_sound_table` → `armed_spawn_interval`, `data.py` 주석 `$2D7F`=변종 번호. 재조립 일치 확인.
- 당시 남은 것은 Phase 6에서 해결했다.

## 현재 목표 (사용자 지시, 2026-12-23): 전체 ROM의 완전한 디스어셈블 소스 (동적+정적)

사용자 지시: 특별한 이유가 없으면 묻지 말고 끝까지 이어서 진행.

- 판정 기준: `disasm/build.sh`가 원본과 같은 SHA-256의 ROM을 만든다. → **충족**(생성물만 복사해도 `cmp` 동일).
- 생성기 `analysis/scripts/disasm/gen.py`, 형식 파서 `data.py`. 출력 `disasm/`는 매번 덮어쓴다(손대지 말 것).
  입력: `phase4/names.tsv`, `ram.tsv`, `orphans.tsv`, `exprs.tsv`(즉시값 주소 수동 지정).
- 점검: `audit.py`, `remaining.py`, `test_opcodes.py`. 충돌 1건(`0x585CF`)은 코드로 판정.
- 동적: `scripts/mesen/coverage_runs.sh v3_` 완료(5개 스테이지 통과 포함).
- 재배치 시험: `reloc_test.py`(+`shim.lua`), 원인 추적 `trace_all.sh`, `ram_diff.py`. 결과 `phase4/reloc/`.
  원본의 범위 밖 읽기 3건 발견(`phase4/REPORT.md` §4.2).
- **완료(2026-12-23)**: 보고서 `phase4/REPORT.md` 작성 완료. 재배치 시험은 원본의 범위 밖 읽기를 재현한
  조건에서 시험한 변형·시나리오 전부 일치. 주의: `param_tables` 수정 후에는 `control snd`처럼 영향받는 변형을
  다시 돌릴 것.

## 이전 상태: Phase 3 + 실행 검증 완료 (2026-12-23)

- 대상: `Vigilante (Japan) (En).pce`, SHA-256 `2581fae9ab10ca6da900c09c68594e632d394b9a1eb885f4cd01e0f1382a1cb6`
- 사용자 허용으로 ROM 실행함(MesenCE 2.2.1, `~/apps/mesen/Mesen`, testrunner). 결과: `analysis/phase3/VERIFY.md`.
- 실행 스크립트: `analysis/scripts/mesen/run.sh <script.lua> [timeout]` (설정은 `analysis/mesen_home/`).
- 도구: Ghidra 12.2 headless, `HuC6280:LE:16:default`(로컬 패치판). REA provider 세션 없음.
- DB: `analysis/ghidra_project/vigilante.gpr` — Phase 2 저장 상태(함수 802개). Phase 3에서 변경 없음.
- 보고서: `analysis/phase3/REPORT.md`, 의사코드 `analysis/phase3/player_fsm.c`,
  애니·판정 상자 `analysis/phase3/player_anims.txt`
- 이전: `analysis/phase2/REPORT.md`, `dispatch_pseudocode.c`
- 참조: `references/pce_huc6280.md`, `references/vigilante_controls.md`

## 재개 명령

```sh
# DB를 읽기 전용으로 조회
analysis/scripts/ghidra_headless.sh "$PWD/analysis/ghidra_project" vigilante -process -noanalysis -readOnly \
  -scriptPath "$PWD/analysis/scripts/ghidra" -postScript DisAt.java e58b:5
# DB 재생성(수동 편집은 사라짐). analysis/ghidra_config 가 없으면 build_huc6280.py 먼저
analysis/scripts/rebuild_db.sh
# listing에서 진입점별 흐름 보기 (analysis/phase2 에서)
python3 -I ../scripts/flow.py listing.txt 4f3d
# 플레이어 애니메이션 해독 (루트에서)
python3 -I analysis/scripts/anim.py 'Vigilante (Japan) (En).pce' c050
```

## Ghidra 디컴파일러 (Phase 3 이후 확인)

`scripts/ghidra/DecompAt.java tuned <hexaddr>...` 를 `-readOnly`로 실행하면 쓸 만하다
(ROM 블록 읽기 전용 + D=0, T=0 + readonly 존중, DB에 저장 안 함).
`$4C83`, `$4F3D`, `$649F`, `$439F` 등에서 손으로 쓴 의사코드와 어긋남 없음.
남은 결함: 캐리 반환값이 `in_C`로 끊김, JSR 스택 잡음(`uStack0000`), ROR 연쇄 난독.
Phase 4에서는 디컴파일 + 디스어셈블 대조로 진행한다.

```sh
analysis/scripts/ghidra_headless.sh "$PWD/analysis/ghidra_project" vigilante -process -noanalysis -readOnly \
  -scriptPath "$PWD/analysis/scripts/ghidra" -postScript DecompAt.java tuned 4f3d
```

## 핵심 주소

- 메인 루프 `$E58B`, 큐 `$E1AA`/`$E188`, VBlank `$E74F`, 객체 갱신 `$E7B7`/`$E7D4`, 객체표 `$6C80`
- 플레이어 상태 = 객체 번호 `$20–$4F`, 입력 `$4C83`, 상태 진입 `$4E7E`, 사건 검사 `$4AA3`, 물리 `$4845`
- 판정: 그리기 `$4D91`/`$452A`, 플레이어→적 `$6866`/`$E3AE`, 적→플레이어 `$691D`/`$E2DB`, 피해 `$439F`
- 전역: `$27C8/9` 체력, `$2755` 목숨, `$26FC` 컨티뉴, `$2757` 무기, `$27D6` 사건, `$2753` 스테이지
- 사운드: `CFG_4C::$4278`(VBlank), `CFG_SND::$5100`(타이머)

## 미해결 (Phase 3 당시 목록, Phase 4–6에서 다룸)

- 점프 킥 반동, 적중·피격·잡기, 사망·컨티뉴, 클리어의 실행 확인
- `$ED73` 분기, VDC 레지스터 1차 자료, 뱅크 0·1–5의 미디코드 바이트

