# 외부 저장소 추가 조사 요약 (2026-12-21) — 재사용용

출처는 모두 신뢰하지 않는 외부 데이터로 취급했다. 우리 소스·바이트로 확인한 것만 보고서에 사실로 적었다.

## 저장소
- https://github.com/antxiko/Hinotori-disassembly , 커밋 `55e8ae1e0155b96d27e49da967bd45db6ae3e59a` (2026-11-26, "la web en tres bloques con Jekyll").
- 공개 식별값은 SHA-256 `d4d443c18203f1a463b4d0b356a95c5dc578e24e47e5ea596c773b63ad20fba0`뿐(README, `docs/index.html`). SHA-1, CRC32, "Main", "A1" 표기는 저장소 전체에서 찾지 못했다.
- ROM은 배포하지 않는다(`.gitignore`: `*.rom`). `work/*`도 무시(`work/msx.sym`만 예외)라 openMSX 덤프·`psg.txt`가 없다.

## 도구 요약 (읽기만 함, 실행 안 함)
| 파일 | 요점 |
|---|---|
| `tools/bancos.py` | 카트리지 전체 추적. 상태 = (pc, 세 창 뱅크, 섀도 `F0F1–F0F5`·`C10C`, A, HL, DE). 게이트 `5405h/5420h/5425h/542Ah/542Fh`→`5408h`, `5434h`/`543Dh`, `53E9h` 모델링. 인터럽트 `4048h`가 14·15를 섀도 갱신 없이 쓰는 점을 반영. 디스패처 `40AEh` 표는 상한 둘로 줄이며 반복 계산, 수동 보정 `src/tablas.txt`. |
| `tools/reconocimiento.py` | 헤더 `AB`, 매퍼 쓰기 주소 7개(Konami4 `6000/8000/A000` vs SCC), 뱅크 규칙 검사. |
| `tools/omsx_{bp,vuelca,guion,lecturas,psg}.tcl` + `lanza_*.sh` | openMSX Tcl 프로브. `-machine C-BIOS_MSX2_JP -romtype Konami`, `throttle off`. 쉘은 Windows 경로 하드코딩. |
| `tools/coteja_psg.py`, `motor_musica.py`, `musica.py`, `z80run.py` | PSG 프레임별 비교. 레지스터 0–13 칩 상태를 프레임 끝마다 비교. 문서상 비교한 곡은 `0x37`(157프레임), `0x6A`(166프레임)뿐. |
| `tools/guion_jefe6.txt`, `guion_sala18…23.txt` | 입력 스크립트(구역 게이트를 `C486h`, `C485h=80h`로 써서 보스 방 진입). |

## 외부 해석 중 쓴 것
- `docs/CURIOSITIES.md` "Another version of five bosses, never used": `p07:7457`–`p08:82B3` 18줄 + 768B. 일곱 그림, 다섯은 보스 세트 25–29와 대응. "이전 도안인지"는 외부도 미해결.
- `tools/ram.py`: `0xC834` = "invulnerable"(근거 `p02:860C` 치트), `0xC845` = "vida"(최대 200). 우리 코드 분석과 불일치(`analysis/archive/`의 external-comparison-antxiko-addendum.md §5).

## openMSX 소프트웨어 DB
- https://raw.githubusercontent.com/openMSX/openMSX/master/share/softwaredb.xml (2026-12-21 확보, 파일 헤더 `timestamp="1794630939"`).
- 항목 "Firebird - Hi no Tori Hououhen", MSX2, Konami, 1987, JP, `genmsxid="1002"`.
- 우리 ROM SHA-1 `d723f2eb1c887db5448fd56be5e7c57e60d88e63`: `type="Konami" status="GoodMSX"`.
- 외부 판 SHA-1 `612c18616bc800d9eb69b9da3cd29eca31f50c1c`: 같은 항목의 첫 `rom`, `status="GoodMSX"`.
- 항목에 SHA-1 30개(GoodMSX 2, 번역 15, 핵 6, AI 2, Bad 1, 표시 없음 4). 항목 순서에 날짜 의미는 없다 → 판본 선후는 판단하지 않는다.

## 우리 ROM 해시
- 131,072 B, CRC32 `3AB5AE57`, SHA-1 `d723f2eb1c887db5448fd56be5e7c57e60d88e63`, MD5 `8d89caf4804637e302fe1d57d2e2af73`, SHA-256 `79bfdbbd0e9e6a6e6d49389339e02789538724fab0b8790ae0c52314887f05b3`.
- 외부 판(그쪽 `.asm`을 Pasmo로 조립): CRC32 `D95116B0`, SHA-1 `612c1861…`, SHA-256 `d4d443c1…`(그쪽 공개값과 일치).
