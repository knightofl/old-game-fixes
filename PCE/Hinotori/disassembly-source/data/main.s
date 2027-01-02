; =============================================================================================
; 자료 뱅크 (물리 뱅크 12~)
; 이 순서가 그대로 ROM의 순서다. 한 조각이 뱅크 하나(8KB) 또는 몇 개를 채운다.
; =============================================================================================

.include "data.inc"
.segment "BANKS"

.include "data/area_00.s"               ; 뱅크 12: 스테이지 1(斬), 열 0
.include "data/area_01.s"               ; 뱅크 13: 스테이지 1(斬), 열 1
.include "data/area_02.s"               ; 뱅크 14: 스테이지 1(斬), 열 2
.include "data/area_03.s"               ; 뱅크 15: 스테이지 2(凶), 열 0
.include "data/area_04.s"               ; 뱅크 16: 스테이지 2(凶), 열 1
.include "data/area_05.s"               ; 뱅크 17: 스테이지 2(凶), 열 2
.include "data/area_06.s"               ; 뱅크 18: 스테이지 3(邪), 열 0
.include "data/area_07.s"               ; 뱅크 19: 스테이지 3(邪), 열 1
.include "data/area_08.s"               ; 뱅크 20: 스테이지 3(邪), 열 2
.include "data/area_09.s"               ; 뱅크 21: 스테이지 4(狂), 열 0
.include "data/area_10.s"               ; 뱅크 22: 스테이지 4(狂), 열 1
.include "data/area_11.s"               ; 뱅크 23: 스테이지 4(狂), 열 2
.include "data/area_12.s"               ; 뱅크 24: 스테이지 5(武), 열 0
.include "data/area_13.s"               ; 뱅크 25: 스테이지 5(武), 열 1
.include "data/area_14.s"               ; 뱅크 26: 스테이지 5(武), 열 2
.include "data/area_15.s"               ; 뱅크 27: 스테이지 6(怒), 열 0
.include "data/area_16.s"               ; 뱅크 28: 스테이지 6(怒), 열 1
.include "data/area_17.s"               ; 뱅크 29: 스테이지 6(怒), 열 2
.include "data/area_18.s"               ; 뱅크 30: 스테이지 1(斬)의 보스 구역
.include "data/area_19.s"               ; 뱅크 31: 스테이지 2(凶)의 보스 구역
.include "data/area_20.s"               ; 뱅크 32: 스테이지 3(邪)의 보스 구역
.include "data/area_21.s"               ; 뱅크 33: 스테이지 4(狂)의 보스 구역
.include "data/area_22.s"               ; 뱅크 34: 스테이지 5(武)의 보스 구역
.include "data/area_23.s"               ; 뱅크 35: 스테이지 6(怒)의 보스 구역
.include "data/graphics_00.s"           ; 뱅크 36~38: 스테이지 1(斬)의 일반 구역
.include "data/graphics_01.s"           ; 뱅크 39~41: 스테이지 2(凶)의 일반 구역
.include "data/graphics_02.s"           ; 뱅크 42~44: 스테이지 3(邪)의 일반 구역
.include "data/graphics_03.s"           ; 뱅크 45~47: 스테이지 4(狂)의 일반 구역
.include "data/graphics_04.s"           ; 뱅크 48~50: 스테이지 5(武)의 일반 구역
.include "data/graphics_05.s"           ; 뱅크 51~53: 스테이지 6(怒)의 일반 구역
.include "data/graphics_06.s"           ; 뱅크 54~56: 스테이지 1(斬)의 보스 구역
.include "data/graphics_07.s"           ; 뱅크 57~59: 스테이지 2(凶)의 보스 구역
.include "data/graphics_08.s"           ; 뱅크 60~62: 스테이지 3(邪)의 보스 구역
.include "data/graphics_09.s"           ; 뱅크 63~65: 스테이지 4(狂)의 보스 구역
.include "data/graphics_10.s"           ; 뱅크 66~68: 스테이지 5(武)의 보스 구역
.include "data/graphics_11.s"           ; 뱅크 69~71: 스테이지 6(怒)의 보스 구역
.include "data/player.s"                ; 뱅크 72: 플레이어와 무기 그림
.include "data/start_ram.s"             ; 뱅크 73: 새 게임 RAM
.include "data/sound_14.s"              ; 뱅크 74: 원본 뱅크 14: 사운드 표와 시퀀스
.include "data/sound_15.s"              ; 뱅크 75: 원본 뱅크 15: 사운드 시퀀스

; 뱅크 76~86: 서로 다른 16x16 스프라이트 그림 663개 (128바이트씩, 뱅크마다 64개). 번호는 area_NN의 cells 표가 가리킨다.
sprite_cells:
    .incbin "data/bin/sprite_cells.bin"
    .res 5248,$FF

; 뱅크 87~: 비트맵 화면(창, 타이틀, 엔딩)의 그림. 시트 하나 = 256x256 그림의 8x8 타일 1024칸이 가리키는 타일 번호 (2바이트씩).
.ifdef KOREAN                       ; 한글판
    .incbin "data/bin/sheet_00.bin"             ; 시트 0: 공용(일시정지, 구입, 정보, 암호)
    .incbin "data/bin/sheet_01.bin"             ; 시트 1: 지역 지도
    .incbin "data/bin/sheet_02.bin"             ; 시트 2: 스테이지 지도와 커서
    .incbin "data/bin/ko/sheet_03.bin"          ; 시트 3: 메시지 창
    .incbin "data/bin/ko/sheet_04.bin"          ; 시트 4: 타이틀 그림 1
    .incbin "data/bin/ko/sheet_05.bin"          ; 시트 5: 타이틀 그림 2
    .incbin "data/bin/ko/sheet_06.bin"          ; 시트 6: 타이틀 로고
    .incbin "data/bin/ko/sheet_07.bin"          ; 시트 7: 부팅 로고
    .incbin "data/bin/ko/sheet_08.bin"          ; 시트 8: 엔딩 그림 1과 불사조
    .incbin "data/bin/ko/sheet_09.bin"          ; 시트 9: 엔딩 그림 2와 글자
    .incbin "data/bin/ko/sheet_10.bin"          ; 시트 10: 숨은 엔딩 메시지의 한글
    .res 0,$FF
    .incbin "data/bin/ending_sprites.bin"       ; 엔딩의 스프라이트 그림 16칸
    .incbin "data/bin/ko/sheet_tiles.bin"       ; 시트가 가리키는 서로 다른 8x8 타일 1785개
    .res 224,$FF
.else                               ; 일본어판
    .incbin "data/bin/sheet_00.bin"             ; 시트 0: 공용(일시정지, 구입, 정보, 암호)
    .incbin "data/bin/sheet_01.bin"             ; 시트 1: 지역 지도
    .incbin "data/bin/sheet_02.bin"             ; 시트 2: 스테이지 지도와 커서
    .incbin "data/bin/ja/sheet_03.bin"          ; 시트 3: 메시지 창
    .incbin "data/bin/ja/sheet_04.bin"          ; 시트 4: 타이틀 그림 1
    .incbin "data/bin/ja/sheet_05.bin"          ; 시트 5: 타이틀 그림 2
    .incbin "data/bin/ja/sheet_06.bin"          ; 시트 6: 타이틀 로고
    .incbin "data/bin/ja/sheet_07.bin"          ; 시트 7: 부팅 로고
    .incbin "data/bin/ja/sheet_08.bin"          ; 시트 8: 엔딩 그림 1과 불사조
    .incbin "data/bin/ja/sheet_09.bin"          ; 시트 9: 엔딩 그림 2와 글자
    .res 2048,$FF
    .incbin "data/bin/ending_sprites.bin"       ; 엔딩의 스프라이트 그림 16칸
    .incbin "data/bin/ja/sheet_tiles.bin"       ; 시트가 가리키는 서로 다른 8x8 타일 1667개
    .res 4000,$FF
.endif
