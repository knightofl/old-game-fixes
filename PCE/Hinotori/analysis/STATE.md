# 현재 상태 (2027-01-02)

불새 봉황편(MSX2)을 PC 엔진으로 옮기는 프로젝트. **6단계(검증)까지 끝났다.** 부팅에서 엔딩까지 이어진다.

| 자료 | 위치 |
|---|---|
| 이식 계획 (기종 대응, 조작, 가상 키보드, 단계) | `port-plan.md` |
| PCE 하드웨어 사실과 출처 | `../references/pce-port-hardware.md` |
| 원본 소스와 분석 (읽기만 한다) | `../../hinotori/` |
| ca65, MesenCE 사용법 | `../../vigilante/references/`, `../../vigilante/disasm/build.sh` |

## 사용자가 정한 것
- 펑션키는 6버튼 패드에 배정한다. 암호 입력에는 가상 키보드를 추가한다.
- 원본 버그는 해로운 것만 고친다. 글은 일본어 원본대로. 일시정지에는 두 패드 모두 선택 메뉴를 넣는다. 에뮬레이터 실행은 승인됨.

## 지금까지의 결과
- 1단계(`phase1/report.md`): Z80→HuC6280 소스 변환 방식 채택.
- 2단계(`phase2/report.md`): 적·탄·객체 B·아이템·배치·구역 이동이 도는 플레이 ROM. 원본과 35,600건 비교 모두 일치,
  틱 최대 81,489 cycle(기준 119,000). 만들기: `sh build.sh`.
- 3단계(`phase3/report.md`): 보스 6종, 팔레트 변화, 무기별 탄 그림, 줄 단위 가리기. 비교 76,969건 모두 일치, 틱 최대 90,323 cycle.
- 4단계(`phase4/report.md`): 음악과 효과음. 드라이버 비교 133,772건, 요청 번호 63,935건 모두 일치. 귀 확인과 실제 기기 확인은 하지 않았다.
- 5단계(`phase5/report.md`): 타이틀, 데모, 모든 창, 암호와 가상 키보드, 게임 오버, 엔딩. 로직 비교 66,911건 일치, 창 그림은 원본 VRAM과 픽셀 일치,
  창을 섞은 무작위 360,000프레임에서 멈춤 0.
- 6단계(`phase6/report.md`): 데모 3편 6,000틱이 원본과 같음, PCE 암호가 원본에서 통함, 회귀 89,643건 일치. 이식판 버그 2개를 고침.
- **현재 버전 1.00** (사용자 승인, 일본어판)
  - 일본어판 `../release/hinotori_v1.00.pce`, sha256 `ce373fc98af302414964d147a70dc53daea815945d041e8c5eb3a0149dae4423` (0.93과 같은 내용)
  - 한글판 `../release/hinotori_kr_v1.00.pce`, sha256 `dc17050ff09ecd5b924f132f0175bdb94d060cfa6d96aa150f588c87a766a657` (사용자 테스트 전)
  - 공통 매뉴얼 `../release/manual.md`. 조작이나 암호가 바뀌면 함께 고친다.

## 버전과 빌드
- 버전은 `../VERSION`에 적는다. 0.90에서 시작해 버그를 고칠 때마다 0.01씩 올린다(0.91, 0.92 …). **1.00은 사용자가 테스트하고 승인할 때만 붙인다.** 그 뒤에도 0.01씩 올린다. 바꾼 내용은 `../CHANGELOG.md`에 적는다.
- `sh build.sh`가 `../build/`에 만들고 `../release/hinotori_v버전.pce`로 복사한다. 같은 버전의 배포본과 내용이 다르면 덮어쓰지 않고 멈춘다.
- `../build/`는 중간 산출물이라 지워 두었다. 시험 도구는 `build/`를 쓰므로 먼저 `sh build.sh`를 돌린다(약 10초).

## 파일
- `../tools/z80to6280.py` + `phase2_cfg.py`: 변환기와 설정(RAM 배치, 고쳐 넣을 곳, 갈아 끼우는 뱅크, 비교에서 뺄 주소)
- `../src/play.s`, `play.cfg`, `zregs.*`: 커널(화면, 입력, 적재, 그리기). `TEST`를 정의하면 비교용 ROM
- `../tools/convert_area.py`, `dump_areas.sh`, `msx_area.tcl`: 구역 자료
- `../tools/fuzz_run.sh`, `fuzz_doors.sh`, `cases.py`, `speed.py`: 원본과 비교, 속도
- `../tools/fuzz_boss.sh`, `fuzz_types.sh`: 보스전, 드문 적과 연출의 캡처
- `../src/sound.s`: 사운드 드라이버와 PSG 출력. `play.s`가 끼워 넣는다
- `../tools/fuzz_sound.sh`, `cmp_sound.sh`, `psg_wav.py`: 사운드 캡처, 비교, 합성
- `../tools/shot.sh`, `montage.py`: 조작하면서 화면 저장
- `../src/screen.s`, `../tools/phase5_cfg.py`, `../tools/screens.py`: 화면 엔진, 상태 기계의 변환 설정, 그림 시트
- `../tools/screen.sh`(+`screen.lua`), `cmp_window.sh`(+`msx_window.tcl`, `cmp_window.py`), `fuzz_screens.sh`, `keyboard_keys.py`: 화면 시험
- `../tools/demo.sh`(+`msx_demo.tcl`, `demo.lua`, `cmp_demo.py`), `msx_password.tcl`: 데모 틱 비교, 원본에 암호 입력

- `../tools/record_wav.py`, `psg_log.lua`: Mesen이 실제로 내는 소리 녹음, 부팅부터의 PSG 기록

## 공개용 패치
- 원본 ROM → PCE판 BPS: `python3 -I tools/make_patch.py 원본.rom release/이름.pce release/이름.bps`. 버전을 올리면 두 판 모두 다시 만들고 `README.md`의 파일 이름도 고친다.
- RomPatcher.js로도 풀려 `.pce`와 같은 것을 확인했다. 패치에는 변환된 그림과 코드가 약 120KB 들어 있다.
- GitHub에는 `*.pce`, `*.rom`, `build/`를 올리지 않는다(`.gitignore`). 아직 올리지 않았다.

## 한글판
- `sh build.sh kr`. 일본어판은 `sh build.sh`. 시험 도구는 `build/`에 마지막으로 만든 쪽을 쓴다. 버전은 `VERSION` 하나를 함께 쓰므로 고칠 때 둘 다 만든다.
- `../tools/korean.py`: 한글을 그림 시트의 가나 자리(시트 3, 9, 새 시트 10)에 그리고, 글 자료를 바꿔 넣는다(원본의 낱말 사전 방식으로 압축).
- 메시지의 글자 수는 원본과 같게 빈칸으로 채워져 있어 진행 시간이 같다.
- 화면 비교: `MSX_ROM=.../korean-patch/build/hinotori-kr.rom sh tools/cmp_window.sh msg 18 6 "C4BD=번호(16진)"`

## 전체 디스어셈블 소스
- `disassembly-source/`: 1.00 두 판을 그 폴더만으로 조립하는 ca65 소스(5MB, 약 6만 9천 줄). 조립 결과가 배포본과 바이트까지 같다. 설명은 그 안의 `README.md`, 루틴 찾아보기는 `INDEX.md`.
- 만드는 법: `sh tools/make_disasm.sh`(두 판 빌드 → `tools/make_disasm.py`로 원본 한글 주석을 주소로 맞춰 병합 → 조립해 비교). 파일 나누기·제목·이식 자리 설명은 `tools/disasm_notes.py`, 손으로 쓴 README와 빌드 스크립트는 `tools/disasm/`에 있다. 생성된 폴더를 직접 고치면 다음 생성 때 지워진다.
- 버전을 올리면 `tools/disasm/build.sh`와 `tools/disasm/README.md`의 SHA-256과 버전도 바꾼다.
- 원작의 코드와 자료가 그대로 들어 있어 `.gitignore`에 넣어 두었다. 공개 여부는 사용자가 정한다.

## 구조 메모
- 음량은 원본과 비슷하다고 사용자가 확인했다. 키우지 않는다.
- 색 0은 `zTP`가 0이면 테두리 색으로 보인다(원본 R#8 bit5). 그룹 6·7에서만 1.
- 뱅크: 0 커널, 1~4 플레이, 5 BOSS, 6 ENEMY, 7 SYS(사운드, 화면의 새 루틴), 8~11 SCR(상태 기계와 창), 12부터 자료, 87부터 화면 시트. 총 128뱅크(1MB)를 다 쓰지는 않지만 파일은 1MB.
- 커널 `main`이 틱마다 `read_pad` → `scr_tick`. 플레이는 `k_play_update`가 PLAY 뱅크로 바꿔 부른다. `zMode`: 0 플레이, 1 비트맵, 2 엔딩.
- 남은 자리: SCR 약 85바이트, 플레이 상주 약 1KB, 커널 약 2.8KB, SYS 약 3.5KB, 제로 페이지 약 75바이트. 새 코드는 SYS나 커널에 둔다.
- 이름이 `g_…`인 즉시값은 변환기가 새 RAM 주소로 바꾼다. 좌표로 쓰인 곳은 `patches`에서 숫자로 고쳐야 한다.

## 남은 것
- 귀 확인, 사람이 하는 통 플레이, 실제 기기 확인.

## 다음 세션 프롬프트
> hinotori_pce를 플레이하며 찾은 문제를 고쳐. `analysis/STATE.md`와 `analysis/phase6/report.md`를 읽고, 아래 문제를 원본과 비교해 원인을 찾아: (스테이지, 한 일, 암호)
