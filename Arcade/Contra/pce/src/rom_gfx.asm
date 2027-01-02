; 그림 자료

; 모두 아케이드의 그래픽 ROM에서 만들었다. 논리 색 = 아케이드 팔레트의 번호 0-63(칩 1은 0-31, 칩 2는 32-63); 실제 색은 실행 중에 옮긴다(video/colors.asm)

        .segment "STRIPS"             ; 뱅크 27부터
; 맵의 띠(32픽셀)마다 24바이트: 블록 조합 8개의 번호(pair.bin), 팔레트 변경 목록의 위치 3바이트, 빈 5바이트
        .incbin "gfx/strip.bin"

        .segment "PALLOG"             ; 뱅크 28부터
; 띠마다 바뀌는 팔레트 칸: 수, 이어서 (칸 번호, 논리 색)
        .incbin "gfx/plog.bin"

        .segment "SLOTS"             ; 뱅크 29부터
; 무늬의 번호 -> VRAM의 타일 번호. 스테이지마다 한 벌. 함께 보이는 무늬들이 겹치지 않게 미리 배정했다
        .incbin "gfx/slot.bin"

        .segment "PAIRS"             ; 뱅크 32부터
; 두 배경 층의 블록 조합: 4 x 4 타일의 워드(팔레트 << 12 | 무늬 번호)
        .incbin "gfx/pair.bin"

        .segment "SCENES"             ; 뱅크 37부터
; 한 화면짜리 그림(타이틀, 기지의 방, 보스 방), 블록 교체, 처음 팔레트. 위치: gfx.inc 의 sc_lo, sc_hi, sc_bk
        .incbin "gfx/scene.bin"

        .segment "PATTERNS"             ; 뱅크 42부터
; 배경의 무늬, VDC 형식으로 32바이트씩
        .incbin "gfx/pat.bin"

        .segment "CELLDIR"             ; 뱅크 80부터
; 스프라이트 셀의 목록, 칩 << 12 | 번호마다 4바이트: 주소, 뱅크, 빈 줄 수 << 4 | (줄 수 - 1). 0 = 빈 셀
        .incbin "gfx/celldir.bin"

        .segment "CELLS"             ; 뱅크 84부터
; 16 x 16 스프라이트 셀: 면 0-3, 빈 줄은 뺐다
        .incbin "gfx/cells.bin"

        .segment "FONT"             ; 뱅크 124부터
; 글자 0-63, 점수 줄의 글자, 스프라이트 팔레트 16개의 논리 색, 글자 64-255(로고), 폭포수
        .incbin "gfx/font.bin"
        .incbin "gfx/hudfont.bin"
        .incbin "gfx/sprpal.bin"
        .incbin "gfx/fontx.bin"
        .incbin "gfx/water.bin"
