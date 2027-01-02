; 그림 자료

; 모두 아케이드의 그래픽 ROM과 색 PROM에서 만들었다(pce/tools/make_gfx.py). build.sh가 고른 세트의 폴더 gfx/mikie 나 gfx/mikiej 에서 읽는다

        .segment "COMBOS"             ; 뱅크 15부터
; 타일 조합 표 2048개: (색 RAM 비트 5-7 = 번호 비트 8과 두 뒤집기, 타일 번호) -> BAT 워드. 앞 2 KB = 아래 바이트, 뒤 2 KB = 위 바이트. PC 엔진의 타일은 뒤집을 수 없어 뒤집은 그림을 따로 둔다
        .incbin "combo.bin"

        .segment "PALETTES"             ; 뱅크 16부터
; 색 뱅크 8개 x (배경 256색 + 스프라이트 256색), 9비트 색 G R B
        .incbin "palette.bin"

        .segment "TILES"             ; 뱅크 17부터
; 배경 타일, VDC 형식으로 32바이트씩. 시작할 때 모두 VRAM에 올린다
        .incbin "tiles.bin"

        .segment "SPRITES"             ; 뱅크 22부터
; 스프라이트 무늬 512개(두 묶음 x 256), 16 x 16, 128바이트씩. 쓰일 때 캐시에 올린다
        .incbin "sprites.bin"
