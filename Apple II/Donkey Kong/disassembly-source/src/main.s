; ==========================================================================
; Donkey Kong (Apple II, Atari 1983) - 다시 어셈블할 수 있는 디스어셈블리
;
;   어셈블러: ca65 / ld65 (cc65 패키지)
;   빌드    : python build.py
;
;   VERSION = 0   원본 "430b - Donkey Kong.dsk"
;   VERSION = 1   ManiacMansion 패치 v1.0
;   VERSION = 2   ManiacMansion 패치 v1.0b (낙하 속도만 다름)
;   INFINITE_LIVES = 1  죽어도 목숨이 줄지 않는 테스트용
; ==========================================================================
.ifndef VERSION
VERSION = 0
.endif
.ifndef INFINITE_LIVES
INFINITE_LIVES = 0
.endif

.include "symbols.inc"

.segment "PROGRAM"                      ; $0800-$9FFF, 로더가 한 번에 읽는 부분
.org $0800                              ; 리스팅 파일에 실제 주소가 나오도록

.include "gfx/sprites_low.s"            ; $0800 마리오, 콩

.assert * = HIRES1, error, "로딩 화면은 $2000 에 있어야 한다"
.if VERSION = 0                         ; $2000 로딩 화면. 게임 중에는 화면 메모리로 쓴다
.incbin "../assets/loading_original.bin"
.else
.incbin "../assets/loading_patched.bin"
.endif

.assert * = $4000, error, "로더가 $4000 으로 점프한다"
.include "01_init.s"
.include "02_mainloop.s"
.include "03_barrels.s"
.include "04_fireballs.s"
.include "05_rivets_lifts.s"
.include "06_fires.s"
.include "07_springs.s"
.include "08_pies.s"
.include "09_wildbarrel.s"
.include "10_kong.s"
.include "11_clear.s"
.include "12_loader.s"
.include "13_score.s"
.include "14_collision.s"
.include "15_ui_sound.s"
.include "16_tables.s"
.include "gfx/sprites_high.s"
.include "17_leftover.s"
