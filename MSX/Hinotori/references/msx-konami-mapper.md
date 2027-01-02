# MSX 카트리지 헤더 / Konami(SCC 없음) 매퍼 참조

조사일: 2026-12-20. 웹 자료는 신뢰하지 않는 데이터로 취급하고 코드와 대조할 것.

## ROM 헤더 (16바이트, 4000h 또는 8000h)
| 오프셋 | 이름 | 의미 |
|---|---|---|
| +0 | ID | "AB" (41h 42h) |
| +2 | INIT | 부팅 시 BIOS가 인터슬롯 호출 |
| +4 | STATEMENT | BASIC CALL 확장, 0이면 없음 |
| +6 | DEVICE | 장치 확장, 0이면 없음 |
| +8 | TEXT | ROM 내 BASIC 프로그램, 0이면 없음 |
| +10 | 예약 | 6바이트 |

출처: https://www.msx.org/wiki/Develop_a_program_in_cartridge_ROM

## Konami MegaROM, SCC 없음 (8KB 뱅크)
| CPU 창 | 전환 레지스터 | 초기 뱅크 |
|---|---|---|
| 4000-5FFF (미러 C000-DFFF) | 없음 | 항상 0 |
| 6000-7FFF (미러 E000-FFFF) | 6000h (~7FFFh) | 1 |
| 8000-9FFF (미러 0000-1FFF) | 8000h (~9FFFh) | 임의 |
| A000-BFFF (미러 2000-3FFF) | A000h (~BFFFh) | 임의 |

출처: https://www.msx.org/wiki/MegaROM_Mappers

## 자동 판별 / DB
- openMSX는 DB에 없으면 `ld (nnnn),a` 대상 주소 빈도로 매퍼를 추정:
  https://github.com/openMSX/openMSX/blob/master/src/memory/RomFactory.cc
- 식별 DB(SHA-1): https://raw.githubusercontent.com/openMSX/openMSX/master/share/softwaredb.xml

## 코드에 나온 BIOS 진입점 (이름은 미검증: 다음 단계에서 MSX BIOS 문서로 확인)
000Ch, 0024h, 0047h, 005Fh, 0093h, 0138h, 0141h, 훅 FD9Fh
