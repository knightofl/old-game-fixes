; =============================================================================================
; 불새 봉황편 (火の鳥 鳳凰編, Konami RC747, MSX2) - 뱅크 13
; ROM 파일 1A000h-1BFFFh, 실행 창 6000h-7FFFh
; 데이터: 글꼴, 타이틀 타일 그림과 타일맵.
;
; 줄 끝 주석: CPU 주소, 설명. RAM 이름은 ram.inc, BIOS·매퍼 이름은 msx.inc에 있다.
; "(추정)"은 코드만으로 확정하지 못한 해석, "(용도 미확인)"은 쓰임을 찾지 못한 것이다.
; =============================================================================================

        include "msx.inc"
        include "ram.inc"

        org  6000h

; ---- font_main_glyphs   6000h-6157h  (파일 1A000h, 344바이트)
; 글꼴 43자, 1bpp 8바이트씩(숫자·기호·영문). 읽는 곳: 55F3h. 앞부분은 스프라이트 채움 그림으로도 쓴다(55F9h).
font_main_glyphs:
        incbin "../data/bank13/b13_6000_font_1bpp.bin"      ; 6000
font_sprite_extra_glyphs:
        incbin "../data/bank13/b13_6088_font_1bpp.bin"      ; 6088

; ---- font_blank_glyph   6158h-615Fh  (파일 1A158h, 8바이트)
; 빈 글자. 읽는 곳: 55E7h.
font_blank_glyph:
        incbin "../data/bank13/b13_6158_font_1bpp.bin"      ; 6158

; ---- font_b13_6160   6160h-61B7h  (파일 1A160h, 88바이트)
; 글자 모양의 8x8 칸 11개. 가리키는 코드를 찾지 못했다.
font_b13_6160:
        incbin "../data/bank13/b13_6160_font_unreferenced.bin"          ; 6160

; ---- font_extra_glyphs   61B8h-6367h  (파일 1A1B8h, 432바이트)
; 글꼴 54자, 1bpp(히라가나와 문장 부호). 읽는 곳: 5637h.
font_extra_glyphs:
        incbin "../data/bank13/b13_61B8_font_1bpp.bin"      ; 61B8

; ---- tiles_b13_6368   6368h-6567h  (파일 1A368h, 512바이트)
; 8x8 타일 그림, 1bpp, 64개.
; 쓰는 곳: 타이틀 그림 A의 타일 01h부터 64개.
tiles_b13_6368:
        incbin "../data/bank13/b13_6368_tiles_1bpp.bin"     ; 6368

; ---- tiles_b13_6568   6568h-6767h  (파일 1A568h, 512바이트)
; 8x8 타일 그림, 1bpp, 64개.
; 쓰는 곳: 타이틀 그림 A의 타일 41h부터 64개.
tiles_b13_6568:
        incbin "../data/bank13/b13_6568_tiles_1bpp.bin"     ; 6568

; ---- tiles_b13_6768   6768h-6917h  (파일 1A768h, 432바이트)
; 8x8 타일 그림, 1bpp, 54개.
; 쓰는 곳: 타이틀 그림 A의 타일 81h부터 54개.
tiles_b13_6768:
        incbin "../data/bank13/b13_6768_tiles_1bpp.bin"     ; 6768

; ---- 자료   6918h-695Fh  (파일 1A918h, 72바이트)
; 00h로 채워진 빈 영역 72바이트.
        ds 72,00h                       ; 6918

; ---- tiles_b13_6960   6960h-6D5Fh  (파일 1A960h, 1024바이트)
; 8x8 타일 그림, 2bpp, 64개.
; 쓰는 곳: 타이틀 그림 B의 타일 01h부터 64개.
tiles_b13_6960:
        incbin "../data/bank13/b13_6960_tiles_2bpp.bin"     ; 6960

; ---- tiles_b13_6D60   6D60h-706Fh  (파일 1AD60h, 784바이트)
; 8x8 타일 그림, 2bpp, 49개.
; 쓰는 곳: 타이틀 그림 B의 타일 41h부터 49개.
tiles_b13_6D60:
        incbin "../data/bank13/b13_6D60_tiles_2bpp.bin"     ; 6D60

; ---- 자료   7070h-714Fh  (파일 1B070h, 224바이트)
; 00h로 채워진 빈 영역 224바이트.
        ds 224,00h                      ; 7070

; ---- tiles_b13_7150   7150h-754Fh  (파일 1B150h, 1024바이트)
; 8x8 타일 그림, 2bpp, 64개.
; 쓰는 곳: 타이틀 로고의 타일 01h부터 64개.
tiles_b13_7150:
        incbin "../data/bank13/b13_7150_tiles_2bpp.bin"     ; 7150

; ---- tiles_b13_7550   7550h-75FFh  (파일 1B550h, 176바이트)
; 8x8 타일 그림, 2bpp, 11개.
; 쓰는 곳: 타이틀 로고의 타일 41h부터 11개.
tiles_b13_7550:
        incbin "../data/bank13/b13_7550_tiles_2bpp.bin"     ; 7550

; ---- 자료   7600h-763Fh  (파일 1B600h, 64바이트)
; 00h로 채워진 빈 영역 64바이트.
        ds 64,00h                       ; 7600

; ---- tilemap_title_a   7640h-787Fh  (파일 1B640h, 576바이트)
; 타이틀 그림 A의 타일맵, 32x18.
tilemap_title_a:
        db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,41h,42h,43h,44h,45h,46h,47h,00h,00h,00h,48h,49h,4Ah,4Bh,00h; 7640  1번째 줄
        db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,4Ch,4Dh,4Eh,4Fh,50h,51h,52h,53h,54h,55h,56h,57h,58h,59h,5Ah; 7660  2번째 줄
        db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,01h,02h,03h,04h,05h,5Bh,5Ch,5Dh,00h,5Eh,5Fh,60h,61h,62h,63h,64h,65h,66h,67h,68h,69h; 7680  3번째 줄
        db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,06h,07h,08h,09h,0Ah,6Ah,6Bh,00h,00h,6Ch,49h,6Dh,6Eh,6Fh,70h,71h,72h,73h,74h,75h,76h; 76A0  4번째 줄
        db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,0Bh,0Ch,0Dh,0Eh,0Fh,77h,00h,00h,00h,56h,57h,58h,59h,5Ah,78h,79h,7Ah,7Bh,7Ch,7Dh,7Eh; 76C0  5번째 줄
        db 00h,00h,00h,00h,00h,00h,00h,00h,00h,10h,11h,12h,13h,14h,15h,16h,00h,00h,00h,7Fh,65h,66h,67h,68h,69h,80h,81h,82h,83h,84h,85h,86h; 76E0  6번째 줄
        db 00h,00h,00h,00h,00h,00h,00h,00h,00h,17h,18h,19h,1Ah,1Bh,1Ch,00h,00h,00h,00h,71h,72h,73h,74h,75h,41h,42h,43h,44h,45h,46h,47h,2Fh; 7700  7번째 줄
        db 00h,00h,00h,00h,00h,1Dh,1Eh,1Fh,00h,20h,21h,22h,23h,00h,00h,00h,00h,00h,78h,79h,7Ah,7Bh,7Ch,7Dh,4Ch,4Dh,4Eh,4Fh,50h,51h,52h,53h; 7720  8번째 줄
        db 00h,00h,00h,00h,00h,00h,24h,25h,26h,00h,00h,27h,28h,00h,00h,00h,00h,00h,87h,88h,89h,7Bh,8Ah,5Bh,5Ch,00h,00h,00h,8Bh,60h,61h,00h; 7740  9번째 줄
        db 00h,00h,00h,00h,00h,29h,2Ah,2Bh,2Ch,00h,00h,00h,00h,00h,00h,00h,00h,8Ch,8Dh,8Eh,8Fh,90h,91h,92h,00h,00h,93h,00h,00h,94h,95h,96h; 7760  10번째 줄
        db 00h,00h,00h,00h,00h,2Dh,2Eh,00h,2Fh,30h,31h,32h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,97h,98h,99h; 7780  11번째 줄
        db 00h,00h,00h,00h,00h,00h,00h,00h,00h,17h,33h,34h,35h,0B5h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,0B6h; 77A0  12번째 줄
        db 00h,00h,00h,00h,00h,00h,00h,00h,00h,36h,37h,38h,39h,3Ah,3Bh,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h; 77C0  13번째 줄
        db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,3Ch,3Dh,3Eh,3Fh,40h,30h,00h,00h,00h,9Ah,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,9Bh,9Ch; 77E0  14번째 줄
        db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,17h,33h,9Dh,00h,9Eh,9Fh,0A0h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h; 7800  15번째 줄
        db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,36h,37h,38h,0A1h,0A2h,0A3h,0A4h,0A5h,0A6h,0A7h,0A8h,0A9h,00h,00h,00h,00h,0AAh; 7820  16번째 줄
        db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,3Ch,3Dh,00h,00h,00h,0ABh,0ACh,0ADh,0AEh,0AFh,0B0h,0B1h,0ACh,0B2h,0B3h,0B4h; 7840  17번째 줄
        db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h; 7860  18번째 줄

; ---- 자료   7880h-799Fh  (파일 1B880h, 288바이트)
; 00h로 채워진 빈 영역 288바이트.
        ds 288,00h                      ; 7880

; ---- tilemap_title_b   79A0h-7BDFh  (파일 1B9A0h, 576바이트)
; 타이틀 그림 B의 타일맵, 32x18.
tilemap_title_b:
        db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h; 79A0  1번째 줄
        db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h; 79C0  2번째 줄
        db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,16h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h; 79E0  3번째 줄
        db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,17h,18h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h; 7A00  4번째 줄
        db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,19h,1Ah,1Bh,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h; 7A20  5번째 줄
        db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,1Ch,1Dh,1Eh,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h; 7A40  6번째 줄
        db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,01h,1Fh,20h,21h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h; 7A60  7번째 줄
        db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,02h,03h,04h,22h,23h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h; 7A80  8번째 줄
        db 00h,00h,00h,00h,00h,00h,00h,00h,00h,05h,06h,00h,00h,07h,08h,09h,24h,25h,00h,00h,00h,00h,00h,00h,00h,2Fh,30h,31h,00h,00h,00h,00h; 7AA0  9번째 줄
        db 00h,00h,00h,00h,00h,00h,00h,00h,00h,0Ah,0Bh,0Ch,0Dh,0Eh,0Fh,10h,26h,00h,00h,00h,00h,00h,00h,00h,32h,33h,00h,34h,35h,00h,00h,00h; 7AC0  10번째 줄
        db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,11h,12h,6Fh,70h,27h,28h,29h,2Ah,2Bh,2Ch,2Dh,2Eh,36h,37h,38h,39h,3Ah,00h,00h,00h; 7AE0  11번째 줄
        db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,13h,14h,3Bh,3Ch,3Dh,3Eh,3Fh,40h,41h,42h,43h,44h,45h,71h,46h,47h,48h,00h; 7B00  12번째 줄
        db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,15h,49h,4Ah,4Bh,4Ch,4Dh,4Eh,4Fh,50h,51h,2Ch,2Dh,2Eh,52h,53h,54h,55h; 7B20  13번째 줄
        db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,56h,57h,58h,00h,59h,5Ah,5Bh,5Ch,5Dh,40h,41h,42h,5Eh,5Fh,00h,00h; 7B40  14번째 줄
        db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,60h,00h,00h,00h,61h,62h,63h,64h,65h,66h,67h,68h,69h,6Ah; 7B60  15번째 줄
        db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,6Bh,6Ch,6Dh,6Eh,00h; 7B80  16번째 줄
        db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h; 7BA0  17번째 줄
        db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h; 7BC0  18번째 줄

; ---- 자료   7BE0h-7CFFh  (파일 1BBE0h, 288바이트)
; 00h로 채워진 빈 영역 288바이트.
        ds 288,00h                      ; 7BE0

; ---- tilemap_logo_hinotori   7D00h-7D2Fh  (파일 1BD00h, 48바이트)
; 타이틀 로고 「火の鳥」의 타일맵, 12x4.
tilemap_logo_hinotori:
        db 01h,02h,03h,04h,05h,06h,07h,08h,09h,0Ah,0Bh,0Ch  ; 7D00  1번째 줄
        db 0Dh,0Eh,0Fh,10h,11h,12h,13h,14h,15h,16h,17h,18h  ; 7D0C  2번째 줄
        db 19h,1Ah,1Bh,1Ch,1Dh,1Eh,1Fh,20h,21h,22h,23h,24h  ; 7D18  3번째 줄
        db 25h,26h,27h,28h,29h,2Ah,2Bh,2Ch,2Dh,2Eh,2Fh,30h  ; 7D24  4번째 줄

; ---- tilemap_logo_houou_hen   7D30h-7D4Ah  (파일 1BD30h, 27바이트)
; 타이틀 로고 「鳳凰編」의 타일맵, 9x3.
tilemap_logo_houou_hen:
        db 31h,32h,33h,34h,35h,36h,37h,38h,39h  ; 7D30  1번째 줄
        db 3Ah,3Bh,3Ch,3Dh,3Eh,3Fh,40h,41h,42h  ; 7D39  2번째 줄
        db 43h,44h,45h,46h,47h,48h,49h,4Ah,4Bh  ; 7D42  3번째 줄

; ---- tiles_b13_7D4B   7D4Bh-7DB2h  (파일 1BD4Bh, 104바이트)
; 8x8 타일 그림, 1bpp, 13개.
; 쓰는 곳: 공통 타일(load_common_tiles)의 타일 00h부터 13개; 공통 타일(load_common_tiles)의 타일 0Ch부터 17개.
tiles_b13_7D4B:
        incbin "../data/bank13/b13_7D4B_tiles_1bpp.bin"     ; 7D4B
tiles_b13_7DAB:
        incbin "../data/bank13/b13_7DAB_tiles_1bpp.bin"     ; 7DAB
        incbin "../data/bank13/b13_7DB3_tiles_1bpp.bin"     ; 7DB3
tiles_b13_7DCB:
        incbin "../data/bank13/b13_7DCB_tiles_1bpp.bin"     ; 7DCB
tiles_b13_7E2B:
        incbin "../data/bank13/b13_7E2B_tiles_1bpp.bin"     ; 7E2B
        incbin "../data/bank13/b13_7E33_tiles_1bpp.bin"     ; 7E33
tiles_b13_7EAB:
        incbin "../data/bank13/b13_7EAB_tiles_1bpp.bin"     ; 7EAB
        incbin "../data/bank13/b13_7EB3_tiles_1bpp.bin"     ; 7EB3
tiles_b13_7ECB:
        incbin "../data/bank13/b13_7ECB_tiles_1bpp.bin"     ; 7ECB
tiles_b13_7F2B:
        incbin "../data/bank13/b13_7F2B_tiles_1bpp.bin"     ; 7F2B
        incbin "../data/bank13/b13_7F33_tiles_1bpp.bin"     ; 7F33
tiles_b13_7F4B:
        incbin "../data/bank13/b13_7F4B_tiles_1bpp.bin"     ; 7F4B
        incbin "../data/bank13/b13_7F53_tiles_1bpp.bin"     ; 7F53

; ---- 뱅크 13 끝
