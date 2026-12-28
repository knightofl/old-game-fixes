# Double Dragon 하드웨어 요약 (재검색 불필요)

출처: MAME `src/mame/technos/ddragon.cpp`, 커밋 774a180df2b6ef9c53e48337792256817c50f768
https://github.com/mamedev/mame/blob/774a180df2b6ef9c53e48337792256817c50f768/src/mame/technos/ddragon.cpp
로컬 사본: `mame_ddragon.cpp`, `mame_ddragon.h`, `mame_ddragon_v.cpp`. 에뮬레이터 소스이며 제조사 문서는 아니다.

| CPU | 칩 | ROM | CPU 주소 |
|---|---|---|---|
| 메인 | HD63C09EP (6309, 3 MHz) | 21j-1.26 | 8000-FFFF 고정 |
| 메인 뱅크 | | 21j-2-3.25 / 21a-3.24 / 21j-4.23 | 4000-7FFF, 뱅크 0-1 / 2-3 / 4-5 (6-7 미장착) |
| 서브(스프라이트) | HD63701Y0P MCU | 21jm-0.ic55 | 내부 ROM C000-FFFF |
| 사운드 | HD68A09P (6809) | 21j-0-1 | 8000-FFFF |

## 메인
0000-0FFF RAM, 1000-13FF 팔레트, 1800-1FFF FG VRAM, 2000-21FF 공유 RAM(27FF까지 미러),
2800-2FFF 스프라이트 RAM, 3000-37FF BG VRAM,
3800 P1, 3801 P2, 3802 EXTRA, 3803 DSW0, 3804 DSW1, 3809/380A 스크롤 X/Y 하위,
380B-380F 인터럽트 ack 계열(오프셋별 의미는 드라이버 `interrupt_ack` 참조).
3808 W: b0 X스크롤 상위, b1 Y스크롤 상위, b2 /화면반전, b3 /서브 RESET, b4 서브 HALT, b7-5 ROM 뱅크.
NMI = VBLANK, FIRQ = vcount bit3 상승(약 1 ms), IRQ = 서브 CPU 포트6 b1 상승.
공유 RAM은 서브 CPU가 RESET/HALT일 때만 메인이 접근 가능.

## 서브
8000-81FF 공유 RAM. 포트6($17) b0=0 이면 서브 IRQ 해제, b1 상승이면 메인 IRQ.

## 사운드
0000-0FFF RAM, 1000 사운드래치 R, 1800 ADPCM 상태 R, 2800-2801 YM2151,
3800-3807 W ADPCM (offset>>1: 0 시작, 1 끝, 2 위치, 3 정지; offset&1 = 칩). IRQ=래치, FIRQ=YM2151.
