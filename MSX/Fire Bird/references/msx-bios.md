# MSX BIOS / 훅 / 키 매트릭스 (이 ROM에서 쓰는 것)

조사일: 2026-12-20.

## BIOS 진입점
출처: https://map.grauw.nl/resources/msxbios.php

| 주소 | 이름 | 기능 | 입력 → 출력 |
|---|---|---|---|
| 000C | RDSLT | 다른 슬롯 1바이트 읽기 (DI 상태로 복귀) | A=슬롯ID, HL → A |
| 0024 | ENASLT | 페이지의 슬롯 영구 전환 | A=슬롯ID, H bit6-7=페이지 |
| 0047 | WRTVDP | VDP 레지스터 쓰기 | B=값, C=레지스터 |
| 005F | CHGMOD | 화면 모드 | A=모드 |
| 0093 | WRTPSG | PSG 쓰기 | A=레지스터, E=값 |
| 0096 | RDPSG | PSG 읽기 | A=레지스터 → A |
| 009F | CHGET | 문자 입력(대기) | → A |
| 0138 | RSLREG | 기본 슬롯 레지스터 읽기 | → A |
| 0141 | SNSMAT | 키 매트릭스 행 읽기 (눌림=0) | A=행 → A |
| 0156 | KILBUF | 키 버퍼 비우기 | |
| 00E1 | TAPION | 모터 켜고 헤더 읽기 | 실패 시 CF |
| 00E4 | TAPIN | 테이프에서 1바이트 읽기 | → A, 실패 시 CF |
| 00E7 | TAPIOF | 읽기 중지 | |
| 00EA | TAPOON | 모터 켜고 헤더 쓰기 | A=0 짧은/그 외 긴 헤더, 실패 시 CF |
| 00ED | TAPOUT | 1바이트 쓰기 | A=값, 실패 시 CF |
| 00F0 | TAPOOF | 쓰기 중지 | |

## `WRTVDP`(`0047h`)의 복귀값 — 2026-12-23
출처: 사용자 제공 `msx_systemroms.7z`의 `fs-a1_basic-bios2.rom`, IDA 디스어셈블. `hb-f1xd_basic-bios2.rom`은
`0047h–0049h`, `0612h–063Dh`가 바이트 동일.
- `0047h: jp 0612h`. `C=0`이 아니고 `C<8`이면 `0629h`: `ld a,b; di; out (99h),a; ld a,c; or 80h; ei; out (99h),a;
  push hl; ld a,b; ld b,0; ld hl,0F3DFh; add hl,bc; ld (hl),a; pop hl; ret`.
- 따라서 그 경로의 복귀 시 `A` = 넣은 `B`(레지스터 값), `B = 0`. `C ≥ 8`과 `C = 0` 일부 경로는 다른 분기(`061Dh`, `0621h`)다.

## 시스템 훅
출처: https://www.msx.org/wiki/System_hooks
- FD9A H.KEYI: 인터럽트 루틴 시작 시 호출
- FD9F H.TIMI: VBlank 인터럽트에서 VDP 상태 읽은 직후 호출 (이 게임이 사용)

## 키 매트릭스 (행 6-8)
출처: https://www.msx.org/wiki/Keyboard_Matrices

| 행 | b7 | b6 | b5 | b4 | b3 | b2 | b1 | b0 |
|---|---|---|---|---|---|---|---|---|
| 4 (International) | R | Q | P | O | N | M | L | K |
| 6 | F3 | F2 | F1 | CODE/かな | CAPS | GRAPH | CTRL | SHIFT |
| 7 | RET | SELECT | BS | STOP | TAB | ESC | F5 | F4 |
| 8 | → | ↓ | ↑ | ← | DEL | INS | HOME | SPACE |

행 4는 배열에 따라 다름(일본 가나 배열 표기는 별도).

## PSG와 조이스틱
PSG가 조이스틱 포트를 담당: https://www.msx.org/wiki/PSG
코드는 R15에 8Fh를 쓰고 R14를 읽음(관측). 레지스터 비트 정의 문서는 아직 저장하지 않음.

## 실제 MSX2 BIOS의 `0038h` (인터럽트 처리기) — 2026-12-23

출처: 사용자 제공 `~/rea-work/msx_systemroms.7z`의 `machines/panasonic/fs-a1_basic-bios2.rom`(SHA-1 `0081ea0d…`).
IDA(z80)로 사본 BIOS 사본(작업 뒤 삭제)을 디스어셈블. `machines/sony/hb-f1xd_basic-bios2.rom`은
`0038h–003Ah`, `0C3Ch–0D11h`, `1479h–148Fh`가 바이트 동일.

- `0038h: jp 0C3Ch`
- `0C3C–0C48`: `push hl,de,bc,af / exx / ex af,af' / push hl,de,bc,af,iy,ix`
- `0C4A: call FD9Ah`(H.KEYI), `0C4D: call 1479h`(포트 `BAh` bit4 확인 뒤 `in a,(99h)`), `0C50: jp p,0D02h`,
  F 플래그가 서 있을 때만 `0C53: call FD9Fh`(H.TIMI) 뒤 `ei`와 BIOS 프레임 처리
- `0D02–0D11`: 모두 `pop`(교대 레지스터 포함), `ei; ret`
- 따라서 일반 코드에서 `rst 38h`를 실행하면 레지스터는 보존되고 인터럽트는 허용 상태로 돌아온다. 그 순간 VDP F 플래그가
  서 있으면 H.TIMI가 그 자리에서 불린다. 포트 `99h` 읽기는 현재 `R#15`가 가리키는 상태 레지스터를 읽는다.
