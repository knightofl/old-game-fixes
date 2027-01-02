# Mikie (GX469) 분석 상태

목표였던 소스 생성과 한글 주석을 마쳤고, 주요 의문은 MAME으로 확인했다(references/runtime-findings.md). REA Evidence는 없다(REA가 6809/Z80을 지원하지 않아 Ghidra 12.2 headless 사용).

| 항목 | 결과 |
|---|---|
| 메인 CPU | 12,865 명령, 주석 8,063 (62 %), 모든 루틴에 이름과 머리 주석 |
| 사운드 CPU | 1,147 명령, 주석 751 (65 %), 모든 루틴에 이름과 머리 주석, 곡 데이터 모두 해독 |
| 재조립 | 프로그램 ROM 4개 원본과 일치. 메인은 lwasm 4.23으로도 일치 |
| 그래픽/PROM | 네 세트 왕복 일치 |
| Ghidra DB | mikie_main, mikie_sound 저장 확인 (Save succeeded) |

Ghidra 목록의 bad 2건($6659 -> $0400, $6E80 -> $D791)은 복제 방지 코드의 의도된 폭주 분기다.

미해결 사항: docs/findings.md

원작 버그 수정판: `tools/bugfix.py` -> `build_fix/`. 원본과의 비교는 references/runtime-findings.md

## mikiehs (hs/)
| 항목 | 결과 |
|---|---|
| 메인 / 사운드 | 12,731 / 1,011 명령, 주석 62 % / 64 %, 모든 루틴에 이름과 머리 주석 |
| 재조립 | 프로그램 ROM 4개 원본과 일치, 메인은 lwasm으로도 일치 |
| Ghidra DB | hs/analysis/ghidra (Save succeeded) |
| 차이 정리 | docs/mikiehs.md |
| 버그 수정판 | hs/tools/bugfix.py -> hs/build_fix/, MAME에서 원본과 비교해 확인 |

## PC 엔진판 (pce/)
현재 버전 1.0. 버그를 고치면 0.01씩 올리고 pce/CHANGELOG.md에 적는다.

| 항목 | 결과 |
|---|---|
| ROM | pce/build/mikie.pce, pce/build/mikiej.pce(신입사원 석돌이 = 아케이드 mikiej, 그림만 다르다), 각 256 KB, 뱅크 31/32 사용 |
| 소스 | pce/src: 109개 파일, 약 59,900줄(한글 주석 줄 약 12,500). 이것만으로 조립한 두 ROM이 같다 |
| 게임 진행 | 40개 조건(6,000-12,000프레임)과 순위 입력 조건에서 프레임마다 RAM $2800-$37FF 일치. 남은 차이 3바이트는 무료 플레이 설정. mikiej는 방 0, 1, 2, 4, 6을 3,000프레임씩 확인 |
| 화면 | MAME에서 점 단위 비교. 배경의 깜박임이 스프라이트보다 1-2프레임 이르다 |
| 소리 | 명령 $01-$2F의 칩 레지스터가 틱 단위로 일치. 녹음으로 음높이 확인 |
| 미확인 | 실제 기기, MAME 이외의 에뮬레이터 |

설계와 남은 차이: pce/PLAN.md

## 다음 세션 프롬프트
계획한 작업은 모두 끝났다. 남은 것은 PC 엔진판의 실제 기기 확인과 docs/findings.md의 미확인 항목이다.
"analysis/STATE.md와 pce/PLAN.md를 읽고, PC 엔진판을 실제 기기(또는 다른 에뮬레이터)에서 돌려 본 이 결과를 고쳐 줘."
