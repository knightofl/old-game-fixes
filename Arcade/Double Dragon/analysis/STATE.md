# STATE
- 목표: 원본과 바이트 단위로 같은 바이너리로 재조립되는, 주석 달린 전체 디스어셈블 소스 (CPU 3개).
- 대상: 부모 세트 `ddragon`. 클론은 범위 밖. 동적 분석은 2026-12-24에 승인됨.
- 완료: 1~7단계와 심화 분석(주석, 의사코드, 버그, 재배치). 이식판 설명은 `pce/README.md`.

## 이미지 SHA-256
- regions/main_fixed_8000.bin a2984302c1d1cd157e42cc42814d0216879f14d14fdd23fb0c44ed156ffccd95
- regions/sound_8000.bin 25a7d9163d8aa777dbfa723f3be1ddc08e640cc089fa9c14906aa90a870b79ac
- regions/sub_c000.bin 7d4fd0b11bea5abfc6f4052f6aef0ec9741c7f8a46383cc64e01de628e35d39f

## 주소와 maincpu region 오프셋
- 고정 8000-FFFF: 오프셋 = 주소 (21j-1.26 파일 오프셋 = 주소-8000)
- 뱅크 b: 오프셋 = 10000 + b*4000 + (주소-4000). 파일: b/2번째 뱅크 ROM, 파일 오프셋 = (b%2)*4000 + (주소-4000)
- sound: 파일 오프셋 = 주소-8000. sub: 파일 오프셋 = 주소-C000

## Ghidra (12.2, headless 직접 사용)
- 프로젝트 `ghidra/ddragon.gpr`: `main_fixed_8000.bin` (H6309, bank0-5 오버레이), `sound_8000.bin` (6809).
- 로그에 "Save succeeded"가 있고, 별도 프로세스로 다시 열어 같은 수치를 확인했다. 디스크에 지속됨.
- REA 세션은 연 적이 없다. REA 체크포인트 미사용.
- 스크립트: `tools/ghidra_scripts/SetupDD.java`(맵), `ReportDD.java`(보고). 출력: `analysis/ghidra_export/`.

## 단계 계획 (사용자가 2026-12-24에 동적 분석 포함 전 과정을 승인, 단계 사이에 멈추지 않음)
1. [완료] 식별과 환경
2. [완료] 메인 CPU: 뱅크 흐름, 점프 테이블
3. [완료] 서브 CPU: HD63701 SLEIGH (`tools/gen_sleigh.py`, `ghidra/ext/HD63701`, 설정은 `ghidra/config`)
4. [완료] 사운드 CPU 코드 확정
5. [완료] `src/` 생성, 재조립 결과가 원본과 일치 (`tools/gen.py`, `tools/build.py`)
6. [완료] 이름, 주석, 데이터 구조 (`analysis/notes/<cpu>/*.notes`, 규칙은 `analysis/ANNOTATE.md`)

## 도구 순서
`tools/iterate.sh`(Ghidra+표) -> `tools/gen.py CPU` -> `tools/build.py`. 실행 추적: `tools/mame.sh cov.lua 초`.

## 결과 (2026-12-24, 두 번째 주석 작업까지)
- 재조립: ROM 6개 모두 원본과 동일(`tools/build.py`). 자동 이름: 루틴 0, 데이터 0, RAM 0. 지역 분기 라벨(loc_)만 자동 이름이다.
- 주석: 메인 40 %(23066개 중 9340개), 사운드 45 %, 서브 42 %. 주석 없는 구간은 길어야 8명령. "?"로 남은 주석 0개. 규칙은 `analysis/ANNOTATE2.md`.
- 실행 확인: 메인 86.9 %(3020개 미실행), 사운드 76.0 %, 서브 97.0 %. 미실행 코드는 이유가 notes에 있고 해석은 정적이다.
- 의사코드 15개 파일(`analysis/pseudocode/`, 검사 `tools/pseudo_check.py`). 사운드와 서브 CPU는 C로 재생해 MAME 기록과 차이 0.
- 원작 버그: `analysis/BUGS.md`(색인), `analysis/bugs/*.md`(근거). 수정판 `tools/bugfix.py` -> `build_fix/`, 기본 29개와 선택 10개.
- 재배치 시험: 코드와 데이터를 다르게 민 ROM 3개(`tools/relocate.py 1 data`, `5 data`, `2 code`)가 2인 전 미션 39100회차, 미션 4와 엔딩 10601회차에서 모든 회차의 화면이 원본과 같다.
  데모와 체력 보충 없는 게임은 프레임, 음원 쓰기까지 같다. 나머지는 원작의 표 밖 읽기(b4:4154) 때문에 몇 사이클 어긋나는 곳이 있다. 표 밖 읽기 b0:78B3은 시험에서 막고(K_ITEMFIX), b1:5A8F와 b1:5B6C는 주변을 고정했다.
  배치 규칙: 지도 화면은 $4000 + $200 x 번호로 계산되므로 붙어 있어야 한다.
  이 시험으로 숨은 주소를 찾아 라벨로 바꿨다: b4:4167, b0:6B39, `col_grid_*` 표 100개.
- 그래픽: `tools/gfx.py`로 그래픽 ROM 13개와 PROM 2개가 왕복 일치. ADPCM은 WAV로 꺼내기만 한다.
- Ghidra DB: 라벨과 주석 전부 반영해 저장(`tools/ghidra_names.py`, `NamesDD.java`, `tools/run_ghidra.sh`가 자동 실행).

## 7단계 PC엔진 이식 [완료] - pce/PLAN.md 를 먼저 읽는다
- 빌드: `python3 -I pce/tools/build.py [gfx] [snd]` -> `pce/build/ddragon.pce` (1 MB, 128뱅크 모두 사용).
- 소리: `pce/tools/make_snd.py`(음색, 곡, 샘플 변환) + `pce/asm/snd.s`(원본 곡 데이터를 읽는 PSG 연주기). 비교: `tools/sndrec.sh "01:15,FD:1"`.
- 비교: `tools/multi.sh "이름|환경변수"`, 그림: `K_SHOTS` + `tools/pce_sheet.py`, `tools/crop.py`, 속도: `tools/mame/pceprof.lua` + `tools/pceprof.py`.
- 2026-12-24에 고친 것: 이벤트 타일 열 번호(먼 호출이 X를 바꿈), 스프라이트 깊이 정렬 누락, 최종 보스 뒤 spawn_mission 4의 표 밖 읽기,
  샘플 상위 니블, 타이틀 배경 번쩍임, 경기 중 CREDIT 제거, 스프라이트 표 2벌로 회차 겹치기(속도).
- 추가로 고친 것: 스태프롤 표 페이지와 STAFF 뒤 타일, 정지 화면의 글자 스프라이트(GAME OVER -> CONTINUE), 물체 10개 이상일 때 2프레임 회차.
- RAM 비교(최종 롬): 6가지 진행 101001회차 차이 0(엔딩, 스태프롤 포함). 소리 명령 순서 7271개 차이 0(`tools/mame/cmdsync.lua`, `tools/cmddiff.py`).
- 스태프롤 부근의 RAM 차이는 해결했다: b3:7285 사용자 코드(X = $2000)와 `credits_clear`의 view_x.
- 스테이지 클리어 뒤 곡 0E를 넣었다. 05, 08, 0B는 게임이 시작시키지 않아 뺐다.
- 최종 ROM SHA-256: b7c6fa0dae7ff028724527eadb4b1ff0e9fce71312c25c5a44d7c9fecffa7ae1
- 확인: MAME(전체), Mednafen(타이틀, 데모). 실기 미확인.

## 소스 마무리 [완료]
- 이식판 소스: `pce/src/` (파일 137개). 만들기: `python3 -I pce/tools/build.py`, `python3 -I pce/tools/make_source.py`. 폴더만 따로 복사해 빌드해도 롬이 같다.
  손으로 쓴 부분은 `pce/asm`, 번역된 부분의 주석은 `analysis/notes/main`에서 온다. `pce/src`는 직접 고치지 않는다.
- 악보(`rom_sound.asm`)는 음표와 명령 단위로 풀었고, 아케이드 뱅크 0-5는 표마다 설명을 붙였다. 그 안의 6809 코드는 실행되지 않지만 롬을 같게 하려고 둔다.
- 손으로 쓴 이식 코드의 주석 비율은 32-43 %, 주석 없는 명령이 9개 이상 이어지는 곳은 없다.
- 주의: 수정판(`build_fix`)을 실행한 `.cov` 기록을 `runtime/log/`에 두면 원본에 없는 명령이 분석에 섞인다. `runtime/log/fixrom/`에 둔다.

## 버그 수정판 이식 [완료, 2026-12-25]
- 결과물: `fixed/pce/src/ddragon_fixed.pce`, SHA-256 4b7df76b7b484e9fe48dfe41013cd51b6d6f791c5145038a7fa0598d815a02cc. 원본 이식판의 롬은 그대로다(위의 해시).
- `fixed/`는 `tools/make_fixed.py`가 만들고 도구는 심볼릭 링크로 같이 쓴다. 표시 파일은 `fixed/bugfix.mark`. 바뀐 명령의 주석은 `fixed/notes/{main,sound}.notes`.
- 다시 만들기(순서대로): `python3 -I tools/make_fixed.py`; `fixed/tools/run_ghidra.sh sound`; `fixed/tools/iterate.sh`; `python3 -I tools/make_fixed.py notes`; `python3 -I fixed/tools/gen.py main|sound|sub`;
  `python3 -I fixed/tools/build.py`; `python3 -I fixed/pce/tools/build.py gfx snd`; `python3 -I fixed/pce/tools/make_source.py`.
- 시험: `tools/fixed_test.sh`(같은 입력 비교), `tools/fixed_forced.sh [short]`(강제 상황), `tools/fixcov.py`(수정별 실행 여부). `sync.lua`에 K_POKEAT, K_JOY, K_FORCE, K_KEEPTO를 더했다(설명은 파일 안).
- 결과: 7가지 진행 123485회차 RAM 차이 0. 메인 CPU 수정은 모두 실행 확인.
- 사용자용 문서: `docs/`(버그, 고친 점, 이식판 차이). 수정 목록이 바뀌면 함께 고친다.

## 셔터 구멍 수정 (2026-12-25)
- 증상: 미션 1 시작 장면에서 여인이 맞는 16프레임 동안 셔터에 16x16 네모. 이식판만의 문제(한 줄 19칸, 한계 16칸).
- 수정: `pce/tools/make_gfx.py`의 `tighten`이 셔터 패널(형식 $14, 포즈 1-5)을 6칸에서 5칸으로 다시 자른다. 코드 변경 없음. 두 이식판 롬의 해시가 바뀌었다(위는 새 값, 이전 값은 36cafa54..., 0af65df6...).
- 확인: 이전 롬과 900프레임 비교에서 문제의 16프레임만 다름. RAM 비교 5가지 진행 19300회차 차이 0. 전 미션 장기 비교는 이전 롬으로 한 것이다.
- 도구: `tools/mame/introshot.lua`(시작 장면 캡처), `introvram.lua` + `tools/sprlimit.py`(한 줄 한계로 사라진 점 세기), `introarc.lua`(아케이드 쪽).

## 조작 변경 (2026-12-25)
- 잘못: 버튼 3을 점프로 알고 배치했다. 실제는 1 발차기, 2 점프, 3 주먹(표 8F0B, 93FB)이라 주먹이 I + II에서만 나갔다.
- 지금: I 주먹, II 발차기, SELECT / III / I + II 점프. `pce/asm/main.s`의 `read_pads`(CLR마다 바뀌는 6버튼 패드를 위해 한 프레임에 두 번 읽음)와 `fight_keys`(2프레임 대기, 최소 7프레임 유지).
- 시험: `tools/mame/padtest.lua`로 2버튼, 6버튼, 멀티탭 2번 자리. sync.lua는 joy를 덮어쓰므로 RAM 비교에는 이 부분이 들어가지 않는다.
- 위의 해시는 이 변경까지 넣은 값이다.

## 플레이 시험 지적 수정 (2026-12-26)
- 샘플 속도: 데이터는 3496 Hz인데 타이머가 6991 Hz로 돌아 모든 샘플이 두 배 빠르고 한 옥타브 높았다. `snd.s`의 `sample`에서 TIM_CNT = 1. 시작 장면은 명령 80의 2프레임 뒤에 99가 와서 타격음이 끊겼다: `make_snd.py`가 99(여기서만 쓰임, $B492)에 80의 나머지를 섞는다.
- 다리: 아래쪽 상태 표시가 한 줄 16칸 중 14칸(5칸은 빈칸)을 써서 y 208 아래 캐릭터가 지워졌다. `txt_draw`가 쓰인 반쪽을 ts_pal b5/b6에 적고 `txt_put`이 빈 반쪽을 뺀다. 데모 225장면에서 사라진 점 22327 -> 2532. 남은 것은 캐릭터가 여럿 겹칠 때다.
- 데모 중 키: `attract_keys`(native.s), `leave`(main.s). RUN = 시작 화면($8144), I/II/SELECT = 타이틀($80BA).
- 6버튼 배치: `fight_keys`, `pad_taps`, `sixtab`(native.s 끝, $C000 쪽 뱅크). SELECT = 박치기, IV 팔꿈치, V 돌려차기 점프, VI 날아차기.
- 시험 도구: `introsnd.lua`, `smprate.lua`, `tools/wavseg.py`(소리), `demoshot.lua`, `satseq.lua` + `tools/sprseq.py`(사라진 점), `demokey.lua`(데모 중 키), `padtest.lua`.
- 비교: 원본 1인/2인 5000회차씩과 첫 데모 1482회차, 수정판 5000회차 2가지 모두 RAM 차이 0. 두 번째 데모부터는 이전 롬도 같은 곳(1483)에서 달라진다. 전 미션 장기 비교는 이전 롬으로 한 것이다.

## 정리와 백업 (2026-12-28)
- `runtime/`은 시험용 임시 폴더다. 남겨야 하는 것은 `roms`(링크), `log/*.cov`, `log/fixrom/`, `prof/*.hist`뿐이고 나머지는 언제든 지워도 된다.
- 근거로 인용하는 스크립트는 `tools/`로 옮겼다: `multi.sh`, `sndrec.sh`(전 sc.sh), `romsizes.py`(전 an2.py), `sub_replay.c`, `mame/chk_*.lua`, `mame/subrec.lua`. 수정판 시험 기록은 `analysis/bugs/fixed_*.log`.
- 백업: `tools/backup.sh [이름]` -> `backup/이름.zip`(맥 도트 파일 없음). 맥의 `tar`는 `._*`를 끼워 넣으므로 쓰지 않는다.

## 남은 것
- 실기 미확인. 수정판과 이식판을 사람이 플레이하거나 귀로 들어 보지는 않았다.
- `analysis/BUGS.md` 4절: 같은 길이로 고칠 수 없어 남긴 버그. 두 이식판에도 남아 있다.
- 선택지로 남은 의문은 각 `analysis/bugs/*.md`의 "open", "likely" 항목.

## 다음 세션 프롬프트
"analysis/STATE.md를 읽어라. 소스 분석, 이식판, 버그 수정판(`fixed/`)과 문서(`docs/`)는 완료 상태다. 플레이나 실기에서 발견된 문제를 고쳐라. 공통 도구를 바꾸면 두 롬의 해시를 다시 확인해라."
