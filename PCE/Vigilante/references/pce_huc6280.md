# PC Engine / HuC6280 참조 노트

외부 자료는 `references/raw/`에 원본을 보관한다(2026-12-23 수집). 다시 검색하지 말 것.

## HuCard 384 KiB 매핑 (확인: 두 에뮬레이터 소스 일치)

| 물리 뱅크 (8 KiB) | ROM 파일 오프셋 |
|---|---|
| `$00–$1F` | `(bank) * 0x2000` → `0x00000–0x3FFFF` |
| `$20–$3F` | `$00–$1F`의 미러 |
| `$40–$7F` | `0x40000 + (bank & 0x0F) * 0x2000` → `0x40000–0x5FFFF` (16뱅크 반복) |

- https://github.com/libretro/beetle-pce-libretro/blob/master/mednafen/pce/huc.cpp (`m_len == 0x60000`)
- https://github.com/mamedev/mame/blob/master/src/devices/bus/pce/pce_slot.cpp (`rom_map_setup`, `size == 0x60000`)

## CPU 동작 (MAME)

- https://github.com/mamedev/mame/blob/master/src/devices/cpu/h6280/h6280.cpp , `h6280.h`, `6280dasm.cpp`
- 벡터: `$FFF6` IRQ2/BRK, `$FFF8` IRQ1, `$FFFA` TIMER, `$FFFC` NMI, `$FFFE` RESET
- 리셋 시 MPR 배열이 0으로 초기화됨(MAME `device_reset`) → `$E000–$FFFF` = 뱅크 0
- `TAM #mask`: mask의 모든 set bit에 해당하는 MPR에 A 저장. `TMA #mask`는 MPR → A
- `ST0/ST1/ST2 #imm`: 물리 VDC 포트 오프셋 0/2/3 쓰기
- `TSB/TRB`: N,V는 원래 메모리 값의 bit7/6, 결과를 메모리에 씀
- `TST #imm,addr`: 인코딩 순서는 즉시값 → 주소

## Ghidra 지원

- 기본 Ghidra 12.2와 IDA 9.4에는 HuC6280 모듈이 없다(65C02까지).
- 사용 모듈: https://github.com/TiCoKH/Ghidra_HuC6280 commit `09bfc1cb46abe0bcee47ab33a124f093d1af945a`.
  라이선스 파일이 없으므로 재배포하지 말 것.
- 패치 내역은 `analysis/scripts/build_huc6280.py` 참고.
- 원본 모듈은 간접 `JMP`를 괄호 없이 표시한다. 패치판은 `JMP (0xnnnn)`으로 표시.
- overlay 블록을 쓰면 overlay 밖으로의 참조는 기본 공간(뱅크 1–5)으로 풀리므로 호출 지점 참조를 수동 지정해야 한다.

## 미확인

- Hudson 공식 매뉴얼은 아직 대조하지 않았다.
- VDC 상태/레지스터 비트 의미는 아직 1차 자료를 확보하지 않았다.
