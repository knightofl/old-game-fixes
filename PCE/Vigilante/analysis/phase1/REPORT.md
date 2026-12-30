# Phase 1: 대상 식별, 도구 준비, 뱅크 0 triage

## 대상 (OBSERVED)

- `Vigilante (Japan) (En).pce`, 393,216 bytes
- SHA-256 `2581fae9ab10ca6da900c09c68594e632d394b9a1eb885f4cd01e0f1382a1cb6`
- SHA-1 `a43ddb6b9d70c7597788abd363b5df719b70bc46`, MD5 `4333192a22a121772356d3821d445a69`, CRC32 `E4124FE0`
- 512바이트 복사기 헤더 없음(크기가 8 KiB의 배수). 벡터가 자연스러우므로 비트 반전 덤프 아님(INFERRED)

## 도구와 제약

- REA `open_binary(raw-binary)`의 architecture 목록에 HuC6280이 없어, 코드 분석은 **Ghidra 12.2 headless를 직접 실행**했다(REA 증거 아님).
- REA 증거: `inspect_byte_entropy`, `inspect_file_strings` → `rea_evidence.json`. 문자열 결과는 코드 바이트의 우연한 일치가 대부분으로 보인다(INFERRED, 앞부분만 확인).
- HuC6280 SLEIGH: 외부 모듈 + 로컬 패치(TST zp 피연산자 순서, BSR=call, BRK 벡터, TSB/TRB writeback, T모드 ORA, ST0-2/TAM/TMA/블록전송 p-code, CD BIOS 심볼 제거, 표기).
- **독립 검증**(`../work/opcode_check.txt`): 256 opcode를 MAME 표와 대조, 정상 234개의 니모닉·길이·피연산자 불일치 0. 미정의 22개는 디코드되지 않음. p-code 의미는 검증하지 않았다.
- 남은 p-code 한계: ADC의 V 플래그, decimal 모드 ADC/SBC, SET(T 플래그)은 ADC/AND/EOR/ORA에만 반영. 의사코드는 디스어셈블과 대조할 것.

## 벡터 (뱅크 0, `vectors.tsv`)

| 벡터 | 대상 | 파일 오프셋 |
|---|---|---|
| RESET | `$E521` | `0x00521` |
| IRQ1 | `$E6A1` | `0x006A1` |
| TIMER | `$E681` | `0x00681` |
| NMI, IRQ2/BRK | `$E6A0` (`RTI`만 있음) | `0x006A0` |

## OBSERVED (디스어셈블)

- `isr_reset`: `TAM`으로 MPR0=`$FF`, MPR1=`$F8` → `TII $2000,$2001,$1FFF`(RAM 0 채움) → MPR2..6=뱅크 1..5 → 초기화 호출 → `CLI` → `$E58B`
- `$E545`의 `TMA #$80` 결과는 바로 다음 `CLA`로 버려진다.
- `$E58B–$E594`: `$E58A`를 push한 뒤 `JSR $E188`, `JMP ($2024)`
- `$E61B` / `$E640`: MPR2..6을 `$33–$37`에 저장하고 뱅크 1..5 매핑 / 복원
- `isr_timer`: MPR2,3 저장 → 뱅크 9,10 → `JSR $5100` → 복원
- `$E02F`: `$E10A`의 8바이트를 `$2200`으로 복사, `$2201/$2202`를 패치한 뒤 `JSR $2200`. 스텁 디코드: `TIA $0000,$0002,$0060` / `RTS`
- `$E02F`: MPR5 = `(계산값 & $1F) + $0D`, MPR6 = MPR5+1
- `$E000`: `$22D8/$22D9` 플래그에 따라 `TIA`로 `$22DA` 또는 `$24DA`의 512바이트를 `$0404`로 전송

## INFERRED

- `JMP ($2024)`는 상태 핸들러 디스패치이고, 핸들러의 `RTS`가 `$E58B`로 돌아와 메인 루프를 이룬다.
- `$E02F`는 그래픽 데이터를 VRAM에 올린다(64워드 단위, `$2F`가 남은 개수).
- `$E000`은 팔레트 갱신이다(`$0402–$0405`가 VCE).
- 타이머 인터럽트의 뱅크 9/10 코드는 사운드 드라이버일 수 있다.

## 관측된 뱅크 매핑 호출

| 호출 지점 | 뱅크 | 대상 | 파일 오프셋 |
|---|---|---|---|
| reset `$E574` | 2 (`$6000`) | `$6B7F` | `0x04B7F` |
| reset `$E577` | 2 (`$6000`) | `$64BB` | `0x044BB` |
| `$E659` | `$4C` | `$4049` | `0x58049` |
| `$E674` | `$4C–$4E` | `$4278` | `0x58278` |
| `$E694` (timer) | 9,10 | `$5100` | `0x13100` |

## 분석 범위

- 뱅크 0에서 함수 26개, 코드 1,490 / 8,192 bytes. 나머지는 데이터, 미도달 코드, 패딩이 섞여 있다.
- 주요 미도달 구간: `$E20F–$E489`, `$E4DB–$E520`, `$E7FA–$E858`, `$E87A–$F801`, `$F8E2–$FFFF`(대부분 `FF`).
- 뱅크 1–47은 분석하지 않았다.

> 정정(Phase 2): `JMP ($2024)`는 상태 핸들러가 아니라 작업 큐 디스패치다. `../phase2/REPORT.md` 참고.

## UNKNOWN

- `$2024`에 쓰이는 핸들러 목록
- 각 뱅크의 용도, `$E02F`의 뱅크 인덱스 값 범위
- IRQ1의 VDC 상태 비트 의미(1차 자료 미확보)
- 재구성할 "선택된 동작"이 아직 지정되지 않았다.

## 산출물

`bank00_listing.txt`, `vectors.tsv`, `functions.tsv`, `mpr_sites.tsv`, `flows_outside_bank00.tsv`, `ghidra_import.log`, `rea_evidence.json`
