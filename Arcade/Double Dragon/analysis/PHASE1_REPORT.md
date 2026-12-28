# Phase 1: 대상 식별과 분석 환경

## OBSERVED
- `ddragon.zip` SHA-256 26ecc2fd46094935b464ec51e02d5cf24102ff6ae914e9da48398afbd0c25d70, 118개 파일. 부모 세트와 클론이 합쳐진 MAME 세트.
- 부모 세트 `ddragon` (World set 1) 23개 파일의 크기, CRC32, SHA1이 MAME 드라이버와 모두 일치 (독립 검증: `tools/build_regions.py`, 표: `rom_map.json`).
- 벡터: 메인 RESET 8000 / NMI 8056 / FIRQ 8092 / IRQ 80B0 / SWI,SWI2,SWI3 80B9. 사운드 RESET 8000 / IRQ 880D / FIRQ 8885. 서브 RESET C009 (FFFE).
- Ghidra 첫 자동 분석 (도달한 코드만):

| 프로그램 | 언어 | 코드 바이트 | 정의된 데이터 | 미정의 | 함수 | 오류 북마크 |
|---|---|---|---|---|---|---|
| main 고정 32K | H6309:BE:16 | 7563 | 65 | 25140 | 96 | 0 |
| main bank0-5 96K | H6309:BE:16 | 0 | 451 | 97853 | 0 | - |
| sound 32K | 6809:BE:16 | 2011 | 123 | 30634 | 38 | 0 |
| sub 16K | 없음 | - | - | - | - | - |

- 뱅크 섀도 변수는 `<$3A`, 하드웨어 레지스터는 $3808. 고정 ROM의 $3808 쓰기 31곳.
- 고정 ROM에서 4000-7FFF로 가는 직접 흐름 71개. 간접 흐름: main 7개(8BEC AEF4 B4CB B5CA BA1B BBC8 E086), sound 1개(8405).
- 뱅크 루틴: FF24 = 섀도를 $0E3D에 저장, 뱅크 0 선택 / FF34 = 복원.
  FC28 = $0E43에 저장, 뱅크 5 / FC3A = 복원. FDA0 = $0E46에 저장, 뱅크 1 / FDB2 = 복원.
  FC82 = 섀도 OR A0 / FC8F = 뱅크 0. FF4A = 섀도 OR 60.
- Bank 6, 7은 ROM 미장착.

## INFERRED
- FC82는 직전 뱅크가 0일 때 뱅크 5, FF4A는 뱅크 3을 고른다. OR 연산이라 직전 뱅크에 따라 결과가 달라진다.
- FE80-FF0x의 `JMP $4xxx` 스텁은 호출자가 고른 뱅크(대부분 0으로 추정)에서 실행된다.

## UNKNOWN
- 71개 흐름 각각의 대상 뱅크, 간접 점프 테이블의 범위.
- 미정의 영역의 코드/데이터 구분.
- 실제 6309 전용 명령 사용 여부. Ghidra의 H6309 설명에는 "missing many instructions"라고 적혀 있다.

## 도구 한계
- REA `open_binary`의 raw-binary 아키텍처는 6502, 8051, x86, x86_64, arm, arm64, m68k뿐이다(스키마로 확인, 호출은 하지 않음).
  그래서 REA를 거치지 않고 Ghidra 12.2 headless를 직접 썼다. REA Evidence ID는 없다.
- Ghidra 12.2에는 HD63701/6801 언어가 없다. 서브 CPU용 SLEIGH 모듈을 만들어야 한다.
- 이 SLEIGH는 직접 JSR/JMP(extended)도 computed로 표시한다. `ReportDD.java`에서 걸러낸다.
