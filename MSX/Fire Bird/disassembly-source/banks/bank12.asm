; =============================================================================================
; 불새 봉황편 (火の鳥 鳳凰編, Konami RC747, MSX2) - 뱅크 12
; ROM 파일 18000h-19FFFh, 실행 창 A000h-BFFFh
; 데이터: 맵 목록과 타일 그림.
;
; 줄 끝 주석: CPU 주소, 설명. RAM 이름은 ram.inc, BIOS·매퍼 이름은 msx.inc에 있다.
; "(추정)"은 코드만으로 확정하지 못한 해석, "(용도 미확인)"은 쓰임을 찾지 못한 것이다.
; =============================================================================================

        include "msx.inc"
        include "ram.inc"

        org  0A000h

; ---- 앞 뱅크에서 이어지는 부분   A000h-A13Fh  (파일 18000h, 320바이트)
; 8x8 타일 그림, 2bpp, 20개.
        incbin "../data/bank12/b12_A000_tiles_2bpp.bin"     ; A000

; ---- tiles_b12_A140   A140h-A29Fh  (파일 18140h, 352바이트)
; 8x8 타일 그림, 2bpp, 22개.
; 쓰는 곳: 엔딩 그림 2의 타일 78h부터 22개.
tiles_b12_A140:
        incbin "../data/bank12/b12_A140_tiles_2bpp.bin"     ; A140

; ---- tiles_b12_A2A0   A2A0h-A37Fh  (파일 182A0h, 224바이트)
; 8x8 타일 그림, 2bpp, 14개.
; 쓰는 곳: 엔딩 그림 2의 타일 8Eh부터 14개.
tiles_b12_A2A0:
        incbin "../data/bank12/b12_A2A0_tiles_2bpp.bin"     ; A2A0

; ---- tiles_b12_A380   A380h-A38Fh  (파일 18380h, 16바이트)
; 8x8 타일 그림, 2bpp, 1개.
; 쓰는 곳: 엔딩 그림 2의 타일 9Ch부터 1개.
tiles_b12_A380:
        incbin "../data/bank12/b12_A380_tiles_2bpp.bin"     ; A380

; ---- tiles_b12_A390   A390h-A3EFh  (파일 18390h, 96바이트)
; 8x8 타일 그림, 2bpp, 6개.
; 쓰는 곳: 엔딩 그림 2의 타일 9Dh부터 6개.
tiles_b12_A390:
        incbin "../data/bank12/b12_A390_tiles_2bpp.bin"     ; A390

; ---- tiles_b12_A3F0   A3F0h-A41Fh  (파일 183F0h, 48바이트)
; 8x8 타일 그림, 2bpp, 3개.
; 쓰는 곳: 엔딩 그림 2의 타일 A3h부터 3개.
tiles_b12_A3F0:
        incbin "../data/bank12/b12_A3F0_tiles_2bpp.bin"     ; A3F0

; ---- 자료   A420h-A423h  (파일 18420h, 4바이트)
; 읽는 코드나 표를 찾지 못한 4바이트 (용도 미확인).
        db 0Bh,0Ah,09h,08h              ; A420

; ---- map_wrap_prefix_A424   A424h-A42Bh  (파일 18424h, 8바이트)
; 맵 목록의 -8…-1번째 항목. 마지막 8개의 사본이라 0행 아래를 그릴 때 맵 끝과 이어진다.
; 읽는 곳: 59E5h(음수 위치로 색인할 때).
map_wrap_prefix_A424:
        db 07h,06h,05h,04h,03h,02h,01h,00h      ; A424  아래에서 위로 블록 번호

; ---- map_list_stage_areas   A42Ch-A45Eh  (파일 1842Ch, 51바이트)
; 일반 구역(0–17)의 맵 목록. 블록 번호를 화면 아래쪽(진행 시작)부터 적었다.
; FFh 뒤 두 바이트 = 이어질 목록 주소, FCh = 스크롤 정지. 읽는 곳: map_list_ptr_for_pos와 57B8h.
map_list_stage_areas:
        db 2Fh,2Eh,2Dh,2Ch,2Bh,2Ah,29h,28h,27h,26h,25h,24h,23h,22h,21h,20h          ; A42C  아래에서 위로 블록 번호
        db 1Fh,1Eh,1Dh,1Ch,1Bh,1Ah,19h,18h,17h,16h,15h,14h,13h,12h,11h,10h          ; A43C  아래에서 위로 블록 번호
        db 0Fh,0Eh,0Dh,0Ch,0Bh,0Ah,09h,08h,07h,06h,05h,04h,03h,02h,01h,00h          ; A44C  아래에서 위로 블록 번호
        db 0FFh,00h,00h                 ; A45C  점프: FFh 뒤의 주소로 목록이 이어진다

; ---- map_list_boss_rooms_a   A45Fh-A46Ah  (파일 1845Fh, 12바이트)
; 보스 구역의 맵 목록 A(구역 18, 19, 21, 23). 형식은 map_list_stage_areas와 같다.
map_list_boss_rooms_a:
        db 09h,08h,07h,06h,05h,04h,03h,02h,01h,00h,00h      ; A45F  아래에서 위로 블록 번호
        db 0FCh                         ; A46A  스크롤 정지

; ---- map_list_boss_rooms_b   A46Bh-A476h  (파일 1846Bh, 12바이트)
; 보스 구역의 맵 목록 B(구역 20, 22). 형식은 map_list_stage_areas와 같다.
map_list_boss_rooms_b:
        db 09h,08h,07h,06h,05h,04h,03h,02h,0Bh,0Ah,00h      ; A46B  아래에서 위로 블록 번호
        db 0FCh                         ; A476  스크롤 정지

; ---- tiles_b12_A477   A477h-A63Eh  (파일 18477h, 456바이트)
; 8x8 타일 그림, 3bpp, 19개.
; 쓰는 곳: 스테이지 4의 타일 01h부터 19개.
tiles_b12_A477:
        incbin "../data/bank12/b12_A477_tiles_3bpp.bin"     ; A477

; ---- tiles_b12_A63F   A63Fh-A806h  (파일 1863Fh, 456바이트)
; 8x8 타일 그림, 3bpp, 19개.
; 쓰는 곳: 스테이지 4의 타일 14h부터 19개.
tiles_b12_A63F:
        incbin "../data/bank12/b12_A63F_tiles_3bpp.bin"     ; A63F

; ---- tiles_b12_A807   A807h-AB36h  (파일 18807h, 816바이트)
; 8x8 타일 그림, 3bpp, 34개.
; 쓰는 곳: 스테이지 4의 타일 27h부터 34개.
tiles_b12_A807:
        incbin "../data/bank12/b12_A807_tiles_3bpp.bin"     ; A807

; ---- tiles_b12_AB37   AB37h-AD76h  (파일 18B37h, 576바이트)
; 8x8 타일 그림, 2bpp, 36개.
; 쓰는 곳: 스테이지 4의 타일 49h부터 36개.
tiles_b12_AB37:
        incbin "../data/bank12/b12_AB37_tiles_2bpp.bin"     ; AB37

; ---- tiles_b12_AD77   AD77h-ADD6h  (파일 18D77h, 96바이트)
; 8x8 타일 그림, 3bpp, 4개.
; 쓰는 곳: 스테이지 4의 타일 6Dh부터 4개; 스테이지 4의 타일 90h부터 4개.
tiles_b12_AD77:
        incbin "../data/bank12/b12_AD77_tiles_3bpp.bin"     ; AD77

; ---- tiles_b12_ADD7   ADD7h-AFC6h  (파일 18DD7h, 496바이트)
; 8x8 타일 그림, 2bpp, 31개.
; 쓰는 곳: 스테이지 4의 타일 71h부터 31개; 스테이지 4의 타일 94h부터 31개.
tiles_b12_ADD7:
        incbin "../data/bank12/b12_ADD7_tiles_2bpp.bin"     ; ADD7

; ---- tiles_b12_AFC7   AFC7h-B086h  (파일 18FC7h, 192바이트)
; 8x8 타일 그림, 4bpp, 6개.
; 쓰는 곳: 스테이지 4의 타일 F0h부터 6개.
tiles_b12_AFC7:
        incbin "../data/bank12/b12_AFC7_tiles_4bpp.bin"     ; AFC7

; ---- tiles_b12_B087   B087h-B156h  (파일 19087h, 208바이트)
; 8x8 타일 그림, 2bpp, 13개.
; 쓰는 곳: 스테이지 공용 타일 2(지역 묶음 6 미만에서만)의 타일 C0h부터 13개.
tiles_b12_B087:
        incbin "../data/bank12/b12_B087_tiles_2bpp.bin"     ; B087

; ---- tiles_b12_B157   B157h-B1C6h  (파일 19157h, 112바이트)
; 8x8 타일 그림, 2bpp, 7개.
; 쓰는 곳: 스테이지 2의 타일 CDh부터 7개; 스테이지 공용 타일 2(지역 묶음 6 미만에서만)의 타일 CDh부터 7개.
tiles_b12_B157:
        incbin "../data/bank12/b12_B157_tiles_2bpp.bin"     ; B157

; ---- tiles_b12_B1C7   B1C7h-B1F6h  (파일 191C7h, 48바이트)
; 8x8 타일 그림, 2bpp, 3개.
; 쓰는 곳: 스테이지 2의 타일 D4h부터 3개; 스테이지 2의 타일 D7h부터 3개.
;         스테이지 공용 타일 2(지역 묶음 6 미만에서만)의 타일 D4h부터 3개; 스테이지 공용 타일 2(지역 묶음 6 미만에서만)의 타일 D7h부터 3개.
tiles_b12_B1C7:
        incbin "../data/bank12/b12_B1C7_tiles_2bpp.bin"     ; B1C7

; ---- tiles_b12_B1F7   B1F7h-B2E6h  (파일 191F7h, 240바이트)
; 8x8 타일 그림, 2bpp, 15개.
; 쓰는 곳: 스테이지 공용 타일 2(지역 묶음 6 미만에서만)의 타일 DAh부터 15개.
tiles_b12_B1F7:
        incbin "../data/bank12/b12_B1F7_tiles_2bpp.bin"     ; B1F7

; ---- tiles_b12_B2E7   B2E7h-B316h  (파일 192E7h, 48바이트)
; 8x8 타일 그림, 2bpp, 3개.
; 쓰는 곳: 스테이지 2의 타일 E9h부터 3개; 스테이지 공용 타일 2(지역 묶음 6 미만에서만)의 타일 E9h부터 3개.
tiles_b12_B2E7:
        incbin "../data/bank12/b12_B2E7_tiles_2bpp.bin"     ; B2E7

; ---- tiles_b12_B317   B317h-B336h  (파일 19317h, 32바이트)
; 8x8 타일 그림, 2bpp, 2개.
; 쓰는 곳: 스테이지 공용 타일 2(지역 묶음 6 미만에서만)의 타일 ECh부터 2개; 스테이지 공용 타일 2(지역 묶음 6 미만에서만)의 타일 EEh부터 2개.
tiles_b12_B317:
        incbin "../data/bank12/b12_B317_tiles_2bpp.bin"     ; B317

; ---- tiles_b12_B337   B337h-B58Eh  (파일 19337h, 600바이트)
; 8x8 타일 그림, 3bpp, 25개.
; 쓰는 곳: 스테이지 1–5 보스 구역(지역 묶음 6)의 타일 01h부터 25개.
tiles_b12_B337:
        incbin "../data/bank12/b12_B337_tiles_3bpp.bin"     ; B337

; ---- tiles_b12_B58F   B58Fh-B67Eh  (파일 1958Fh, 240바이트)
; 8x8 타일 그림, 3bpp, 10개.
; 쓰는 곳: 스테이지 1–5 보스 구역(지역 묶음 6)의 타일 20h부터 10개; 스테이지 1–5 보스 구역(지역 묶음 6)의 타일 2Ah부터 4개.
tiles_b12_B58F:
        incbin "../data/bank12/b12_B58F_tiles_3bpp.bin"     ; B58F
tiles_b12_B61F:
        incbin "../data/bank12/b12_B61F_tiles_3bpp.bin"     ; B61F

; ---- tiles_b12_B67F   B67Fh-B80Eh  (파일 1967Fh, 400바이트)
; 8x8 타일 그림, 2bpp, 25개.
; 쓰는 곳: 스테이지 1–5 보스 구역(지역 묶음 6)의 타일 30h부터 25개.
tiles_b12_B67F:
        incbin "../data/bank12/b12_B67F_tiles_2bpp.bin"     ; B67F

; ---- tiles_b12_B80F   B80Fh-B8DEh  (파일 1980Fh, 208바이트)
; 8x8 타일 그림, 2bpp, 13개.
; 쓰는 곳: 스테이지 1–5 보스 구역(지역 묶음 6)의 타일 51h부터 13개.
tiles_b12_B80F:
        incbin "../data/bank12/b12_B80F_tiles_2bpp.bin"     ; B80F

; ---- tiles_b12_B8DF   B8DFh-BB1Eh  (파일 198DFh, 576바이트)
; 8x8 타일 그림, 4bpp, 18개.
; 쓰는 곳: 스테이지 1–5 보스 구역(지역 묶음 6)의 타일 5Eh부터 18개; 스테이지 1–5 보스 구역(지역 묶음 6)의 타일 70h부터 3개.
tiles_b12_B8DF:
        incbin "../data/bank12/b12_B8DF_tiles_4bpp.bin"     ; B8DF
tiles_b12_BA3F:
        incbin "../data/bank12/b12_BA3F_tiles_4bpp.bin"     ; BA3F

; ---- tiles_b12_BB1F   BB1Fh-BB7Eh  (파일 19B1Fh, 96바이트)
; 8x8 타일 그림, 3bpp, 4개.
; 쓰는 곳: 스테이지 공용 타일 3의 타일 1Ch부터 4개.
tiles_b12_BB1F:
        incbin "../data/bank12/b12_BB1F_tiles_3bpp.bin"     ; BB1F

; ---- tiles_b12_BB7F   BB7Fh-BBDEh  (파일 19B7Fh, 96바이트)
; 8x8 타일 그림, 3bpp, 4개.
; 쓰는 곳: 스테이지 공용 타일 3의 타일 3Ch부터 4개.
tiles_b12_BB7F:
        incbin "../data/bank12/b12_BB7F_tiles_3bpp.bin"     ; BB7F

; ---- tiles_b12_BBDF   BBDFh-BC3Eh  (파일 19BDFh, 96바이트)
; 8x8 타일 그림, 3bpp, 4개.
; 쓰는 곳: 스테이지 공용 타일 3의 타일 5Ch부터 4개.
tiles_b12_BBDF:
        incbin "../data/bank12/b12_BBDF_tiles_3bpp.bin"     ; BBDF

; ---- tiles_b12_BC3F   BC3Fh-BC9Eh  (파일 19C3Fh, 96바이트)
; 8x8 타일 그림, 3bpp, 4개.
; 쓰는 곳: 스테이지 공용 타일 3의 타일 7Ch부터 4개.
tiles_b12_BC3F:
        incbin "../data/bank12/b12_BC3F_tiles_3bpp.bin"     ; BC3F

; ---- tiles_b12_BC9F   BC9Fh-BCFEh  (파일 19C9Fh, 96바이트)
; 8x8 타일 그림, 3bpp, 4개.
; 쓰는 곳: 스테이지 공용 타일 3의 타일 9Ch부터 4개.
tiles_b12_BC9F:
        incbin "../data/bank12/b12_BC9F_tiles_3bpp.bin"     ; BC9F

; ---- tiles_b12_BCFF   BCFFh-BD5Eh  (파일 19CFFh, 96바이트)
; 8x8 타일 그림, 3bpp, 4개.
; 쓰는 곳: 스테이지 공용 타일 3의 타일 BCh부터 4개.
tiles_b12_BCFF:
        incbin "../data/bank12/b12_BCFF_tiles_3bpp.bin"     ; BCFF

; ---- tiles_b12_BD5F   BD5Fh-BD9Eh  (파일 19D5Fh, 64바이트)
; 8x8 타일 그림, 4bpp, 2개.
; 쓰는 곳: 스테이지 공용 타일 4의 타일 1Ah부터 2개.
tiles_b12_BD5F:
        incbin "../data/bank12/b12_BD5F_tiles_4bpp.bin"     ; BD5F

; ---- tiles_b12_BD9F   BD9Fh-BDDEh  (파일 19D9Fh, 64바이트)
; 8x8 타일 그림, 4bpp, 2개.
; 쓰는 곳: 스테이지 공용 타일 4의 타일 3Ah부터 2개.
tiles_b12_BD9F:
        incbin "../data/bank12/b12_BD9F_tiles_4bpp.bin"     ; BD9F

; ---- tiles_b12_BDDF   BDDFh-BE3Eh  (파일 19DDFh, 96바이트)
; 8x8 타일 그림, 4bpp, 3개.
; 쓰는 곳: 스테이지 공용 타일 5(보스 구역에서는 쓰지 않음)의 타일 1Dh부터 3개.
tiles_b12_BDDF:
        incbin "../data/bank12/b12_BDDF_tiles_4bpp.bin"     ; BDDF

; ---- tiles_b12_BE3F   BE3Fh-BE9Eh  (파일 19E3Fh, 96바이트)
; 8x8 타일 그림, 4bpp, 3개.
; 쓰는 곳: 스테이지 공용 타일 5(보스 구역에서는 쓰지 않음)의 타일 3Dh부터 3개.
tiles_b12_BE3F:
        incbin "../data/bank12/b12_BE3F_tiles_4bpp.bin"     ; BE3F

; ---- tiles_b12_BE9F   BE9Fh-BEFEh  (파일 19E9Fh, 96바이트)
; 8x8 타일 그림, 4bpp, 3개.
; 쓰는 곳: 스테이지 공용 타일 5(보스 구역에서는 쓰지 않음)의 타일 5Dh부터 3개.
tiles_b12_BE9F:
        incbin "../data/bank12/b12_BE9F_tiles_4bpp.bin"     ; BE9F

; ---- 자료   BEFFh-BFFFh  (파일 19EFFh, 257바이트)
; FFh로 채워진 빈 영역 257바이트.
        ds 257,0FFh                     ; BEFF

; ---- 뱅크 12 끝
