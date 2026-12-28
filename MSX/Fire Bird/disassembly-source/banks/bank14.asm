; =============================================================================================
; 불새 봉황편 (火の鳥 鳳凰編, Konami RC747, MSX2) - 뱅크 14
; ROM 파일 1C000h-1DFFFh, 실행 창 8000h-9FFFh
; 타일 그림, 데모 입력, 사운드 드라이버와 사운드 데이터.
;
; 줄 끝 주석: CPU 주소, 설명. RAM 이름은 ram.inc, BIOS·매퍼 이름은 msx.inc에 있다.
; "(추정)"은 코드만으로 확정하지 못한 해석, "(용도 미확인)"은 쓰임을 찾지 못한 것이다.
; =============================================================================================

        include "msx.inc"
        include "ram.inc"

; ---- 다른 뱅크의 데이터 (줄 끝이 뱅크 번호)
snd_seq_15:                          equ 0A05Ah    ; bank 15
snd_seq_16:                          equ 0A08Bh    ; bank 15
snd_seq_17:                          equ 0A08Ch    ; bank 15
snd_seq_18:                          equ 0A0C5h    ; bank 15
snd_seq_19:                          equ 0A0F4h    ; bank 15
snd_seq_1A:                          equ 0A135h    ; bank 15
snd_seq_1B:                          equ 0A1A2h    ; bank 15
snd_seq_1C:                          equ 0A1A3h    ; bank 15
snd_seq_1D:                          equ 0A1B6h    ; bank 15
snd_seq_1E:                          equ 0A1EBh    ; bank 15
snd_seq_1F:                          equ 0A23Bh    ; bank 15
snd_seq_20:                          equ 0A258h    ; bank 15
snd_seq_21:                          equ 0A287h    ; bank 15
snd_seq_23:                          equ 0A2B8h    ; bank 15
snd_seq_25:                          equ 0A33Ch    ; bank 15
snd_seq_26:                          equ 0A349h    ; bank 15
snd_seq_27:                          equ 0A34Ah    ; bank 15
snd_seq_28:                          equ 0A3D9h    ; bank 15
snd_seq_29:                          equ 0A464h    ; bank 15
snd_seq_2A:                          equ 0A491h    ; bank 15
snd_seq_2B:                          equ 0A500h    ; bank 15
snd_seq_2C:                          equ 0A519h    ; bank 15
snd_seq_2D:                          equ 0A51Ah    ; bank 15
snd_seq_30:                          equ 0A51Bh    ; bank 15
snd_seq_31:                          equ 0A547h    ; bank 15
snd_seq_32:                          equ 0A5B1h    ; bank 15
snd_seq_33:                          equ 0A5B2h    ; bank 15
snd_seq_34:                          equ 0A621h    ; bank 15
snd_seq_35:                          equ 0A65Ah    ; bank 15
snd_seq_36:                          equ 0A65Bh    ; bank 15
snd_seq_37:                          equ 0A68Ah    ; bank 15
snd_seq_38:                          equ 0A833h    ; bank 15
snd_seq_39:                          equ 0AA4Bh    ; bank 15
snd_seq_3A:                          equ 0AC35h    ; bank 15
snd_seq_3B:                          equ 0AD88h    ; bank 15
snd_seq_3C:                          equ 0AE12h    ; bank 15
snd_seq_3D:                          equ 0AF4Eh    ; bank 15
snd_seq_3E:                          equ 0AFBBh    ; bank 15
snd_seq_3F:                          equ 0B054h    ; bank 15
snd_seq_40:                          equ 0B103h    ; bank 15
snd_seq_41:                          equ 0B1D6h    ; bank 15
snd_seq_42:                          equ 0B237h    ; bank 15
snd_seq_43:                          equ 0B2C4h    ; bank 15
snd_seq_44:                          equ 0B33Eh    ; bank 15
snd_seq_45:                          equ 0B3B6h    ; bank 15
snd_seq_46:                          equ 0B421h    ; bank 15
snd_seq_49:                          equ 0B48Fh    ; bank 15
snd_seq_47:                          equ 0B4CCh    ; bank 15
snd_seq_4A:                          equ 0B55Bh    ; bank 15
snd_seq_48:                          equ 0B5ABh    ; bank 15
snd_seq_4B:                          equ 0B619h    ; bank 15
snd_seq_4C:                          equ 0B6A2h    ; bank 15
snd_seq_4F:                          equ 0B6AEh    ; bank 15
snd_seq_50:                          equ 0B71Dh    ; bank 15
snd_seq_51:                          equ 0B790h    ; bank 15
snd_seq_54:                          equ 0B807h    ; bank 15
snd_seq_55:                          equ 0B884h    ; bank 15
snd_seq_56:                          equ 0B8BFh    ; bank 15
snd_seq_59:                          equ 0B8F0h    ; bank 15
snd_seq_61:                          equ 0B936h    ; bank 15
snd_seq_62:                          equ 0B977h    ; bank 15
snd_seq_63:                          equ 0B998h    ; bank 15
snd_seq_58:                          equ 0B9BCh    ; bank 15
snd_seq_65:                          equ 0BA4Bh    ; bank 15
snd_seq_66:                          equ 0BAA2h    ; bank 15
snd_seq_67:                          equ 0BACFh    ; bank 15
snd_seq_68:                          equ 0BBD6h    ; bank 15
snd_seq_69:                          equ 0BCCDh    ; bank 15
snd_seq_6A:                          equ 0BE12h    ; bank 15
snd_seq_6B:                          equ 0BE37h    ; bank 15
snd_seq_6C:                          equ 0BE65h    ; bank 15
snd_seq_6D:                          equ 0BE8Dh    ; bank 15
snd_seq_6E:                          equ 0BECCh    ; bank 15
snd_seq_6F:                          equ 0BF02h    ; bank 15
snd_seq_70:                          equ 0BF2Dh    ; bank 15
snd_seq_71:                          equ 0BF3Bh    ; bank 15
snd_seq_24:                          equ 0BF49h    ; bank 15

        org  8000h

; ---- 앞 뱅크에서 이어지는 부분   8000h-8012h  (파일 1C000h, 19바이트)
; 8x8 타일 그림, 1bpp. 공통 타일 스크립트(tilescript_common)가 읽는 그림 네 묶음이 이어져 있다.
; 8000h는 뱅크 13 tiles_b13_7F4B의 뒷부분이고, 800Bh, 804Bh, 810Bh에서 새 묶음이 시작된다.
; 앞 묶음의 마지막 타일 1개가 다음 묶음의 첫 타일과 겹친다(800Bh, 804Bh, 810Bh의 8바이트).
; 읽는 루틴: 뱅크 0 tile_script_run(54CCh). 창 6000h-BFFFh에 연속된 뱅크를 열어 두므로 뱅크 경계를 넘어 읽힌다.
        incbin "../data/bank14/b14_8000_tiles_1bpp.bin"     ; 8000
tiles_b14_800B:
        incbin "../data/bank14/b14_800B_tiles_1bpp.bin"     ; 800B  공통 타일 58h부터 9개의 시작. 앞 묶음(타일 40h부터 25개)의 마지막 타일이기도 함
        incbin "../data/bank14/b14_8013_tiles_1bpp.bin"     ; 8013
tiles_b14_804B:
        incbin "../data/bank14/b14_804B_tiles_1bpp.bin"     ; 804B  공통 타일 60h부터 25개의 시작
        incbin "../data/bank14/b14_8053_tiles_1bpp.bin"     ; 8053
tiles_b14_810B:
        incbin "../data/bank14/b14_810B_tiles_1bpp.bin"     ; 810B  공통 타일 78h부터 8개의 시작
        incbin "../data/bank14/b14_8113_tiles_1bpp.bin"     ; 8113

; ---- 자료   814Bh-819Ah  (파일 1C14Bh, 80바이트)
; 읽는 코드나 표를 찾지 못한 80바이트 (용도 미확인). 타일 스크립트, 표, 사운드 번호 어디에서도 가리키지 않는다.
        db 10h,1Ch,19h,0FFh,18h,0FFh,0DBh,0FFh,0DAh,0FEh,98h,1Ah,0FFh,18h,18h,10h   ; 814B
        db 00h,18h,38h,36h,63h,0C1h,0FFh,00h,0FFh,0D5h,0D5h,0FFh,0D5h,0D5h,0D7h,83h ; 815B
        db 00h,04h,3Eh,04h,0Ch,0C8h,9Eh,06h,86h,96h,0BCh,0ACh,8Ch,8Fh,9Bh,0A0h      ; 816B
        db 00h,0C0h,0FFh,0C1h,0D5h,0DDh,0D5h,0D5h,0D5h,0DDh,0C1h,0FFh,81h,00h,0FFh,0FFh     ; 817B
        db 00h,80h,0C0h,80h,80h,80h,80h,80h,80h,80h,80h,80h,00h,00h,0E0h,0C0h       ; 818B

; ---- 자료   819Bh-81AAh  (파일 1C19Bh, 16바이트)
; 00h로 채워진 빈 영역 16바이트. 읽는 코드나 표를 찾지 못했다.
        ds 16,00h                       ; 819B  00h 채움

; ---- tiles_b14_81AB   81ABh-830Ah  (파일 1C1ABh, 352바이트)
; 8x8 타일 그림, 2bpp, 22개. 타일 스크립트가 가리키는 원본이다.
; 쓰는 곳: 엔딩 그림 1의 타일 01h부터 22개.
tiles_b14_81AB:
        incbin "../data/bank14/b14_81AB_tiles_2bpp.bin"     ; 81AB

; ---- tiles_b14_830B   830Bh-86DAh  (파일 1C30Bh, 976바이트)
; 8x8 타일 그림, 2bpp, 61개. 타일 스크립트가 가리키는 원본이다.
; 쓰는 곳: 엔딩 그림 1의 타일 17h부터 61개.
tiles_b14_830B:
        incbin "../data/bank14/b14_830B_tiles_2bpp.bin"     ; 830B

; ---- tiles_b14_86DB   86DBh-8A7Ah  (파일 1C6DBh, 928바이트)
; 8x8 타일 그림, 2bpp, 58개. 타일 스크립트가 가리키는 원본이다.
; 쓰는 곳: 엔딩 그림 1의 타일 54h부터 58개.
tiles_b14_86DB:
        incbin "../data/bank14/b14_86DB_tiles_2bpp.bin"     ; 86DB

; ---- tiles_b14_8A7B   8A7Bh-8ADAh  (파일 1CA7Bh, 96바이트)
; 8x8 타일 그림, 3bpp, 4개. 타일 스크립트가 가리키는 원본이다.
; 쓰는 곳: 스테이지 공용 타일 1의 타일 02h부터 4개.
tiles_b14_8A7B:
        incbin "../data/bank14/b14_8A7B_tiles_3bpp.bin"     ; 8A7B

; ---- tiles_b14_8ADB   8ADBh-8B3Ah  (파일 1CADBh, 96바이트)
; 8x8 타일 그림, 3bpp, 4개. 타일 스크립트가 가리키는 원본이다.
; 쓰는 곳: 스테이지 공용 타일 1의 타일 20h부터 4개와 24h부터 4개. 같은 그림을 두 번 쓴다.
tiles_b14_8ADB:
        incbin "../data/bank14/b14_8ADB_tiles_3bpp.bin"     ; 8ADB

; ---- tiles_b14_8B3B   8B3Bh-8B6Ah  (파일 1CB3Bh, 48바이트)
; 8x8 타일 그림, 3bpp, 2개. 타일 스크립트가 가리키는 원본이다.
; 쓰는 곳: 스테이지 공용 타일 1의 타일 25h부터 2개.
tiles_b14_8B3B:
        incbin "../data/bank14/b14_8B3B_tiles_3bpp.bin"     ; 8B3B

; ---- tiles_b14_8B6B   8B6Bh-8B82h  (파일 1CB6Bh, 24바이트)
; 8x8 타일 그림, 3bpp. 타일 스크립트는 여기서 4개(96바이트, 8BCAh까지)를 읽는다. 이 블록은 그 첫 타일이다.
; 쓰는 곳: 스테이지 공용 타일 1의 타일 40h부터 4개와 44h부터 4개.
tiles_b14_8B6B:
        incbin "../data/bank14/b14_8B6B_tiles_3bpp.bin"     ; 8B6B

; ---- tiles_b14_8B83   8B83h-8BB2h  (파일 1CB83h, 48바이트)
; 8x8 타일 그림, 3bpp, 2개. 타일 스크립트가 가리키는 원본이다.
; 쓰는 곳: 스테이지 공용 타일 1의 타일 00h부터 2개. tiles_b14_8B6B에서 읽는 4개의 두 번째, 세 번째이기도 하다.
; 뒤의 8BB3h 24바이트는 그 네 번째 타일이다.
tiles_b14_8B83:
        incbin "../data/bank14/b14_8B83_tiles_3bpp.bin"     ; 8B83
        incbin "../data/bank14/b14_8BB3_tiles_3bpp.bin"     ; 8BB3

; ---- tiles_b14_8BCB   8BCBh-8BFAh  (파일 1CBCBh, 48바이트)
; 8x8 타일 그림, 3bpp, 2개. 타일 스크립트가 가리키는 원본이다.
; 쓰는 곳: 스테이지 공용 타일 1의 타일 45h부터 2개.
tiles_b14_8BCB:
        incbin "../data/bank14/b14_8BCB_tiles_3bpp.bin"     ; 8BCB

; ---- tiles_b14_8BFB   8BFBh-8C5Ah  (파일 1CBFBh, 96바이트)
; 8x8 타일 그림, 3bpp, 4개. 타일 스크립트가 가리키는 원본이다.
; 쓰는 곳: 스테이지 공용 타일 1의 타일 60h부터 4개와 64h부터 4개. 같은 그림을 두 번 쓴다.
tiles_b14_8BFB:
        incbin "../data/bank14/b14_8BFB_tiles_3bpp.bin"     ; 8BFB

; ---- tiles_b14_8C5B   8C5Bh-8C8Ah  (파일 1CC5Bh, 48바이트)
; 8x8 타일 그림, 3bpp, 2개. 타일 스크립트가 가리키는 원본이다.
; 쓰는 곳: 스테이지 공용 타일 1의 타일 65h부터 2개.
tiles_b14_8C5B:
        incbin "../data/bank14/b14_8C5B_tiles_3bpp.bin"     ; 8C5B

; ---- tiles_b14_8C8B   8C8Bh-8D4Ah  (파일 1CC8Bh, 192바이트)
; 8x8 타일 그림, 3bpp, 8개. 타일 스크립트가 가리키는 원본이다.
; 쓰는 곳: 스테이지 공용 타일 1의 타일 80h부터 8개.
tiles_b14_8C8B:
        incbin "../data/bank14/b14_8C8B_tiles_3bpp.bin"     ; 8C8B

; ---- tbl_demo_caption_ptr   8D4Bh-8D54h  (파일 1CD4Bh, 10바이트)
; 데모 자막 문자열의 주소 표. 색인 = 자막 번호(0-4), 한 항목 2바이트.
; 읽는 곳: 뱅크 1 demo_caption_draw_wait(649Fh).
tbl_demo_caption_ptr:
        dw demo_caption_text_0          ; 8D4B  자막 0: JUMP / SHOT2 키
        dw demo_caption_text_1          ; 8D4D  자막 1: F2 무기 바꾸기
        dw demo_caption_text_2          ; 8D4F  자막 2: F3 아이템 표시
        dw demo_caption_text_3          ; 8D51  자막 3: F4 지역 지도
        dw demo_caption_text_4          ; 8D53  자막 4: F5 스테이지 지도

; ---- demo_caption_text_0   8D55h-8D68h  (파일 1CD55h, 20바이트)
; 데모 자막 0 "JUMP >SHOT2 KEY". 문자 코드는 ASCII 배치와 같다. 자막 다섯 개의 형식이 모두 같다.
; FDh dx dy = 글자를 찍지 않고 X에 dx, Y에 dy를 더한다. FD 08 00은 한 칸 띄기다. FFh = 끝.
; 읽는 루틴: 뱅크 0 draw_text_run_scrolled(4FC8h).
demo_caption_text_0:
        db 4Ah,55h,4Dh,50h              ; 8D55  "JUMP"
        db 0FDh,08h,00h                 ; 8D59  한 칸 띄기
        db 3Eh,53h,48h,4Fh,54h,32h      ; 8D5C  ">SHOT2"
        db 0FDh,08h,00h                 ; 8D62  한 칸 띄기
        db 4Bh,45h,59h                  ; 8D65  "KEY"
        db 0FFh                         ; 8D68  끝

; ---- demo_caption_text_1   8D69h-8D7Ch  (파일 1CD69h, 20바이트)
; 데모 자막 1 "F2 >SHOT CHANGE". 무기를 바꾸는 키 설명.
demo_caption_text_1:
        db 46h,32h                      ; 8D69  "F2"
        db 0FDh,08h,00h                 ; 8D6B  한 칸 띄기
        db 3Eh,53h,48h,4Fh,54h          ; 8D6E  ">SHOT"
        db 0FDh,08h,00h                 ; 8D73  한 칸 띄기
        db 43h,48h,41h,4Eh,47h,45h      ; 8D76  "CHANGE"
        db 0FFh                         ; 8D7C  끝

; ---- demo_caption_text_2   8D7Dh-8D8Eh  (파일 1CD7Dh, 18바이트)
; 데모 자막 2 "F3 >ITEM DISP". 아이템 표시 키 설명.
demo_caption_text_2:
        db 46h,33h                      ; 8D7D  "F3"
        db 0FDh,08h,00h                 ; 8D7F  한 칸 띄기
        db 3Eh,49h,54h,45h,4Dh          ; 8D82  ">ITEM"
        db 0FDh,08h,00h                 ; 8D87  한 칸 띄기
        db 44h,49h,53h,50h              ; 8D8A  "DISP"
        db 0FFh                         ; 8D8E  끝

; ---- demo_caption_text_3   8D8Fh-8D9Fh  (파일 1CD8Fh, 17바이트)
; 데모 자막 3 "F4 >AREA MAP". 지역 지도 키 설명.
demo_caption_text_3:
        db 46h,34h                      ; 8D8F  "F4"
        db 0FDh,08h,00h                 ; 8D91  한 칸 띄기
        db 3Eh,41h,52h,45h,41h          ; 8D94  ">AREA"
        db 0FDh,08h,00h                 ; 8D99  한 칸 띄기
        db 4Dh,41h,50h                  ; 8D9C  "MAP"
        db 0FFh                         ; 8D9F  끝

; ---- demo_caption_text_4   8DA0h-8DB1h  (파일 1CDA0h, 18바이트)
; 데모 자막 4 "F5 >STAGE MAP". 스테이지 지도 키 설명.
demo_caption_text_4:
        db 46h,35h                      ; 8DA0  "F5"
        db 0FDh,08h,00h                 ; 8DA2  한 칸 띄기
        db 3Eh,53h,54h,41h,47h,45h      ; 8DA5  ">STAGE"
        db 0FDh,08h,00h                 ; 8DAB  한 칸 띄기
        db 4Dh,41h,50h                  ; 8DAE  "MAP"
        db 0FFh                         ; 8DB1  끝

; ---- tbl_demo_caption_pos_ptr   8DB2h-8DB7h  (파일 1CDB2h, 6바이트)
; 데모마다 어떤 자막을 어디에 띄울지 적은 목록의 주소 표. 색인 = g_demo_index, 한 항목 2바이트.
; 읽는 곳: 뱅크 1 L_6454(645Ch). demo_start가 g_demo_index를 먼저 늘리므로 재생 순서는 1, 2, 0이다.
tbl_demo_caption_pos_ptr:
        dw demo_caption_pos_0           ; 8DB2  g_demo_index = 0: 자막 3개
        dw demo_caption_pos_1           ; 8DB4  g_demo_index = 1: 자막 1개
        dw demo_caption_pos_2           ; 8DB6  g_demo_index = 2: 자막 3개

; ---- demo_caption_pos_1   8DB8h-8DCCh  (파일 1CDB8h, 21바이트)
; 데모 자막 목록. 한 항목 3바이트 {자막 번호, X, Y}. X, Y는 글자를 쓰기 시작할 화면 좌표다.
; 색인 = g_demo_caption_index. 입력 기록의 FEh를 만날 때마다 1씩 늘므로 항목 수는 기록 안의 FEh 수와 같다.
demo_caption_pos_1:
        db 00h,50h,60h                  ; 8DB8  데모 1: 자막 0(점프), X 50h, Y 60h
demo_caption_pos_2:
        db 00h,50h,50h                  ; 8DBB  데모 2: 자막 0(점프), X 50h, Y 50h
        db 01h,50h,70h                  ; 8DBE  데모 2: 자막 1(F2), X 50h, Y 70h
        db 03h,50h,7Ch                  ; 8DC1  데모 2: 자막 3(F4), X 50h, Y 7Ch
demo_caption_pos_0:
        db 00h,50h,78h                  ; 8DC4  데모 0: 자막 0(점프), X 50h, Y 78h
        db 02h,50h,70h                  ; 8DC7  데모 0: 자막 2(F3), X 50h, Y 70h
        db 04h,50h,70h                  ; 8DCA  데모 0: 자막 4(F5), X 50h, Y 70h

; ---- demo_input_stream_1   8DCDh-8F19h  (파일 1CDCDh, 333바이트)
; g_demo_index = 1일 때의 데모 입력 기록. 가장 먼저 재생된다. 한 항목 2바이트 {입력, 프레임 수}.
; 입력 값: 80h 미만 = g_input_held에 넣을 방향과 버튼. FEh = 자막 표시. FFh = 데모 끝.
; 80h-FDh = 키 입력. bit2-4가 g_fkey123_pressed(F1-F3), bit0-1이 g_row7_pressed(F4, F5)로 간다.
; 읽는 루틴: 뱅크 1 demo_input_read(63F6h). 위치를 먼저 1 늘리고 읽으므로 처음에는 0번 항목(FFh 01h)을 건너뛴다.
demo_input_stream_1:
        db 0FFh,01h,10h,47h,18h,0Eh,10h,32h,11h,12h,10h,0Bh,14h,09h,16h,04h         ; 8DCD  첫 항목 {FFh, 01h}은 건너뜀. 다음 항목부터 {입력, 프레임 수}
        db 12h,0Ch,14h,14h,10h,0Eh,1Ah,08h,18h,0Bh,10h,11h,14h,11h,15h,08h          ; 8DDD
        db 10h,18h,12h,0Ch,10h,19h,11h,05h,18h,1Bh,10h,30h,18h,0Fh,10h,0Eh          ; 8DED
        db 14h,10h,15h,05h,11h,05h,19h,01h,18h,17h,10h,0Bh,12h,0Eh,10h,0Ch          ; 8DFD
        db 12h,06h,18h,04h,10h,03h,12h,02h,10h,01h,14h,26h,10h,0Ch,00h,0B5h         ; 8E0D
        db 10h,01h,18h,0Fh,19h,02h,11h,07h,14h,0Ch,10h,21h,11h,12h,10h,03h          ; 8E1D
        db 18h,04h,10h,0Bh,18h,04h,10h,11h,18h,07h,10h,1Eh,12h,14h,10h,1Ch          ; 8E2D
        db 11h,15h,10h,15h,14h,30h,10h,5Bh,11h,0Dh,10h,0Eh,14h,07h,10h,0Ch          ; 8E3D
        db 12h,02h,10h,05h,12h,0Ch,10h,0Dh,18h,28h,10h,19h,18h,0Ch,10h,23h          ; 8E4D
        db 14h,12h,10h,10h,14h,07h,10h,11h,12h,0Eh,10h,01h,12h,0Eh,10h,1Ch          ; 8E5D
        db 18h,08h,10h,12h,14h,0Ah,10h,07h,18h,3Ch,10h,17h,14h,1Dh,10h,0Ch          ; 8E6D
        db 11h,09h,0FEh,01h,31h,08h,11h,0Fh,10h,5Bh,14h,06h,10h,2Dh,18h,0Fh         ; 8E7D
        db 10h,49h,14h,1Eh,10h,28h,14h,02h,10h,12h,14h,03h,10h,12h,18h,03h          ; 8E8D
        db 10h,10h,18h,1Ch,10h,35h,14h,0Dh,10h,08h,12h,0Fh,10h,0Dh,18h,07h          ; 8E9D
        db 10h,10h,11h,12h,10h,07h,18h,10h,10h,01h,12h,0Bh,10h,15h,12h,0Ah          ; 8EAD
        db 10h,0Ch,14h,11h,10h,65h,18h,04h,10h,4Dh,18h,02h,10h,47h,11h,10h          ; 8EBD
        db 10h,0Ah,14h,01h,10h,07h,14h,2Ch,10h,26h,11h,1Dh,10h,07h,14h,08h          ; 8ECD
        db 10h,03h,12h,0Bh,10h,03h,18h,08h,10h,09h,11h,0Ch,10h,09h,11h,0Ah          ; 8EDD
        db 10h,19h,14h,11h,16h,02h,12h,12h,10h,02h,14h,0Bh,10h,12h,14h,0Bh          ; 8EED
        db 10h,1Dh,12h,14h,18h,19h,10h,1Eh,14h,05h,10h,2Eh,14h,12h,10h,0Dh          ; 8EFD
        db 14h,05h,15h,02h,11h,0Ch,10h,10h,11h,0Fh,10h,11h  ; 8F0D
        db 0FFh                         ; 8F19

; ---- demo_input_stream_2   8F1Ah-90E6h  (파일 1CF1Ah, 461바이트)
; g_demo_index = 2일 때의 데모 입력 기록. 두 번째로 재생된다. 형식은 demo_input_stream_1과 같다.
; 자막 세 번(FEh)을 띄우고, 뒤의 두 번은 바로 F2(88h)와 F4(81h)를 누른다.
demo_input_stream_2:
        db 0FFh,01h,10h,4Ah,11h,17h,0FEh,01h,31h,09h,11h,04h,10h,23h,12h,08h        ; 8F1A  첫 항목 {FFh, 01h}은 건너뜀. FEh = 자막 표시
        db 10h,08h,12h,09h,10h,1Dh,18h,06h,1Ah,06h,12h,0Eh,10h,0Ah,18h,04h          ; 8F2A
        db 19h,04h,39h,02h,31h,02h,11h,04h,10h,26h,14h,04h,15h,02h,35h,05h          ; 8F3A
        db 15h,04h,14h,06h,16h,01h,12h,16h,10h,0Dh,12h,04h,10h,02h,14h,04h          ; 8F4A
        db 16h,01h,12h,05h,10h,07h,14h,05h,10h,0Ah,12h,0Eh,10h,04h,11h,04h          ; 8F5A
        db 31h,08h,11h,10h,10h,03h,12h,0Ch,10h,03h,12h,02h,10h,03h,11h,01h          ; 8F6A
        db 31h,05h,11h,06h,10h,03h,12h,17h,10h,06h,14h,01h,34h,05h,14h,09h          ; 8F7A
        db 10h,19h,12h,03h,1Ah,04h,12h,01h,10h,11h,12h,04h,32h,04h,12h,06h          ; 8F8A
        db 10h,10h,11h,07h,31h,06h,11h,12h,15h,0Fh,14h,05h,18h,10h,38h,04h          ; 8F9A
        db 18h,0Bh,10h,13h,11h,02h,31h,04h,11h,1Dh,15h,01h,14h,03h,10h,06h          ; 8FAA
        db 14h,05h,10h,02h,12h,20h,16h,06h,12h,10h,10h,02h,14h,08h,15h,03h          ; 8FBA
        db 11h,07h,15h,02h,14h,09h,10h,09h,11h,01h,15h,01h,11h,04h,19h,01h          ; 8FCA
        db 18h,05h,1Ah,0Ch,12h,02h,16h,0Ah,12h,02h,1Ah,04h,12h,04h,10h,03h          ; 8FDA
        db 11h,02h,31h,03h,30h,02h,10h,1Bh,14h,35h,15h,02h,35h,04h,15h,02h          ; 8FEA
        db 14h,18h,16h,09h,14h,04h,16h,06h,14h,04h,16h,02h,10h,07h,00h,07h          ; 8FFA
        db 0FEh,01h,88h,01h,00h,25h,08h,04h,00h,0Ah,08h,03h,00h,0Fh,08h,03h         ; 900A
        db 00h,26h,10h,15h,14h,23h,10h,0Eh,12h,06h,10h,05h,12h,03h,10h,0Eh          ; 901A
        db 14h,07h,15h,03h,11h,07h,19h,01h,18h,04h,1Ah,01h,12h,0Bh,1Ah,05h          ; 902A
        db 18h,05h,38h,06h,18h,1Ch,39h,05h,19h,17h,18h,0Dh,1Ah,07h,18h,02h          ; 903A
        db 1Ah,04h,18h,09h,1Ah,03h,10h,0Dh,12h,08h,10h,05h,11h,09h,10h,01h          ; 904A
        db 18h,02h,38h,05h,18h,2Bh,1Ch,01h,14h,04h,34h,04h,14h,23h,16h,0Eh          ; 905A
        db 14h,12h,15h,04h,35h,04h,15h,03h,11h,03h,10h,02h,18h,1Eh,1Ah,04h          ; 906A
        db 12h,08h,16h,02h,14h,02h,10h,01h,11h,02h,15h,01h,35h,06h,15h,0Ah          ; 907A
        db 11h,08h,10h,02h,18h,02h,10h,04h,19h,07h,39h,03h,19h,04h,18h,06h          ; 908A
        db 10h,13h,11h,02h,15h,06h,11h,05h,15h,02h,14h,08h,16h,02h,36h,03h          ; 909A
        db 16h,01h,12h,15h,18h,03h,10h,07h,18h,04h,1Ah,03h,12h,0Eh,1Ah,03h          ; 90AA
        db 18h,03h,19h,02h,39h,01h,31h,02h,11h,12h,10h,18h,0FEh,01h,81h,01h         ; 90BA
        db 10h,02h,00h,8Fh,10h,02h,14h,0Ah,15h,02h,35h,06h,15h,0Ch,11h,03h          ; 90CA
        db 10h,04h,18h,18h,1Bh,01h,1Ah,33h,12h,03h,02h,01h  ; 90DA
        db 0FFh                         ; 90E6

; ---- demo_input_stream_0   90E7h-92EBh  (파일 1D0E7h, 517바이트)
; g_demo_index = 0일 때의 데모 입력 기록. 세 번째로 재생된다. 형식은 demo_input_stream_1과 같다.
; 자막 세 번(FEh)을 띄우고, 뒤의 두 번은 바로 F3(90h)과 F5(82h)를 누른다.
; 항목이 258개인데 읽는 위치(C10Dh)는 8비트다. 255번 다음에 0번으로 돌아가 첫 항목의 FFh를 읽고 끝난다.
; 그래서 마지막 5바이트(92E7h-92EBh, 항목 256과 257, 끝 표시)는 읽히지 않는다.
demo_input_stream_0:
        db 0FFh,01h,10h,0Dh,14h,07h,10h,01h,11h,04h,10h,01h,00h,02h,10h,03h         ; 90E7  첫 항목은 시작 때 건너뛰지만, 위치가 한 바퀴 돌면 이 FFh가 데모를 끝냄
        db 00h,02h,10h,02h,00h,01h,02h,01h,12h,03h,02h,02h,12h,03h,02h,01h          ; 90F7
        db 12h,03h,02h,02h,12h,02h,00h,03h,10h,02h,00h,02h,10h,03h,00h,02h          ; 9107
        db 10h,02h,00h,03h,10h,02h,02h,02h,12h,03h,02h,02h,12h,03h,02h,02h          ; 9117
        db 12h,03h,02h,02h,12h,03h,02h,02h,12h,03h,00h,02h,10h,02h,11h,12h          ; 9127
        db 10h,01h,00h,02h,12h,01h,10h,02h,00h,02h,10h,03h,01h,02h,11h,09h          ; 9137
        db 19h,02h,18h,01h,10h,07h,11h,01h,01h,03h,11h,03h,10h,04h,12h,02h          ; 9147
        db 02h,01h,12h,04h,02h,01h,12h,04h,02h,01h,12h,03h,02h,02h,12h,03h          ; 9157
        db 02h,02h,12h,03h,02h,02h,12h,03h,02h,02h,12h,07h,02h,02h,12h,03h          ; 9167
        db 02h,02h,12h,07h,02h,01h,12h,05h,10h,04h,00h,01h,10h,05h,14h,0Fh          ; 9177
        db 10h,0Bh,18h,06h,10h,05h,18h,17h,10h,02h,11h,05h,10h,01h,14h,03h          ; 9187
        db 10h,02h,11h,04h,10h,04h,11h,01h,0FEh,01h,31h,05h,11h,33h,15h,06h         ; 9197
        db 14h,04h,10h,06h,12h,06h,10h,01h,18h,08h,1Ah,06h,12h,06h,16h,04h          ; 91A7
        db 14h,03h,10h,0Ah,14h,0Ch,10h,1Fh,0FEh,01h,90h,01h,10h,31h,00h,8Ch         ; 91B7
        db 10h,02h,1Ah,0Dh,12h,02h,10h,12h,14h,02h,10h,25h,14h,0Eh,10h,13h          ; 91C7
        db 18h,06h,10h,0Eh,1Ah,01h,18h,06h,1Ah,04h,12h,05h,10h,12h,11h,10h          ; 91D7
        db 10h,1Dh,18h,11h,10h,08h,30h,01h,20h,02h,00h,01h,10h,03h,00h,01h          ; 91E7
        db 10h,02h,00h,02h,10h,01h,00h,02h,10h,01h,02h,02h,12h,02h,1Ah,03h          ; 91F7
        db 12h,06h,00h,03h,10h,01h,12h,01h,10h,06h,11h,02h,01h,05h,04h,03h          ; 9207
        db 14h,05h,15h,04h,01h,08h,11h,03h,15h,02h,14h,06h,16h,03h,12h,07h          ; 9217
        db 10h,01h,14h,19h,16h,0Bh,14h,0Bh,15h,01h,11h,12h,10h,17h,11h,07h          ; 9227
        db 10h,02h,14h,13h,10h,01h,11h,03h,10h,09h,18h,02h,10h,0Bh,12h,09h          ; 9237
        db 10h,01h,18h,02h,1Ah,02h,12h,07h,16h,03h,14h,05h,10h,09h,14h,03h          ; 9247
        db 15h,01h,11h,08h,15h,02h,14h,03h,10h,03h,12h,01h,1Ah,05h,12h,0Ah          ; 9257
        db 1Ah,02h,18h,01h,1Ah,06h,12h,01h,10h,06h,14h,04h,15h,03h,11h,11h          ; 9267
        db 14h,04h,10h,04h,14h,06h,10h,02h,12h,0Fh,1Ah,01h,18h,07h,10h,0Ah          ; 9277
        db 14h,01h,10h,01h,11h,08h,10h,02h,18h,04h,10h,01h,12h,08h,10h,07h          ; 9287
        db 12h,04h,10h,02h,14h,0Ah,15h,01h,11h,05h,10h,03h,18h,05h,1Ah,04h          ; 9297
        db 18h,0Ch,1Ah,06h,12h,05h,10h,03h,14h,02h,10h,03h,14h,02h,10h,07h          ; 92A7
        db 14h,0Ah,11h,02h,10h,04h,18h,05h,10h,12h,12h,01h,16h,03h,14h,12h          ; 92B7
        db 10h,01h,18h,0Dh,10h,1Ch,0FEh,01h,82h,01h,10h,08h,00h,61h,10h,02h         ; 92C7
        db 11h,0Fh,19h,04h,18h,06h,19h,04h,18h,06h,10h,0Eh,14h,11h,16h,07h          ; 92D7
        db 12h,0Ch,10h,05h              ; 92E7
        db 0FFh                         ; 92EB

; ---- 자료   92ECh-93FFh  (파일 1D2ECh, 276바이트)
; FFh로 채워진 빈 영역 276바이트. 읽는 코드나 표를 찾지 못했다.
        ds 276,0FFh                     ; 92EC  FFh 채움

; ---- snd_request   9400h  (파일 1D400h)
; 사운드 재생을 요청한다. 사운드 번호에 따라 채널 1개, 3개, 4개의 구조체를 초기화한다. PSG에는 직접 쓰지 않는다.
; 입력: A = 사운드 번호(01h-77h). 출력: 채널 구조체, g_snd_save_lock. 파괴: A, BC, DE, HL, F.
; 번호 01h-36h = 효과음(채널 3 하나), 37h-6Fh = 음악(채널 0-2), 70h 이상 = 채널 0-3 전부.
; 4Ch(스크롤 정지 곡)와 70h(일시정지)는 먼저 지금의 음악 채널 0-2를 g_snd_saved에 보관한다.
; 부르는 곳: 뱅크 0 sound_request(41E4h, 뱅크 14/15를 열고 부름), snd_fade_step.
snd_request:
        ld   c,a                        ; 9400  C = 사운드 번호. 끝까지 C에 둔다
        ld   a,(g_snd_save_lock)        ; 9401  이미 보관해 둔 음악이 있으면
        or   a                          ; 9404
        jr   nz,b14_L_9420              ; 9405  덮어쓰지 않도록 보관을 건너뜀
        ld   a,c                        ; 9407  A = 새 사운드 번호
        cp   070h                       ; 9408  70h: 보관만 하고 잠그지 않음
        jr   z,b14_L_9416               ; 940A  잠금 없이 보관으로
        cp   04ch                       ; 940C  4Ch: 보관하고 잠금
        jp   nz,b14_L_9420              ; 940E  그 밖의 번호는 보관하지 않음
        ld   a,001h                     ; 9411  1 = 보관 중. 되살릴 때까지 다시 보관하지 않음
        ld   (g_snd_save_lock),a        ; 9413
b14_L_9416:
        ld   a,c                        ; 9416  보관하는 동안 번호를 A로 넘김
        ld   hl,g_snd_ch                ; 9417  원본: 채널 0-2 구조체
        ld   de,g_snd_saved             ; 941A  대상: 보관 영역
        call snd_copy_music_state       ; 941D  60h바이트 복사. 돌아오면 C = 사운드 번호, g_snd_resume_req = 0

; 번호로 쓸 채널 수(B)와 첫 채널(HL = 그 채널의 +02h)을 정한다.
b14_L_9420:
        ld   hl,g_snd_ch0_id            ; 9420  음악은 채널 0부터 쓴다. HL = 채널 0의 +02h
        ld   b,001h                     ; 9423  B = 쓸 채널 수. 효과음은 1
        ld   a,c                        ; 9425  A = 새 사운드 번호
        cp   037h                       ; 9426  37h 미만 = 효과음
        jp   c,b14_L_943F               ; 9428  효과음은 우선순위 검사로
        cp   070h                       ; 942B  70h 이상이면 채널이 하나 더 필요
        jp   c,b14_L_9431               ; 942D  70h 미만이면 3채널
        inc  b                          ; 9430  70h 이상: 4채널
b14_L_9431:
        inc  b                          ; 9431  37h-6Fh: 3채널
        inc  b                          ; 9432
        cp   052h                       ; 9433  52h 미만의 음악은
        jp   c,b14_L_9454               ; 9435  울리는 효과음을 그대로 둠
        xor  a                          ; 9438  52h 이상의 음악은 효과음 채널을 끔
        ld   (g_snd_ch3_id),a           ; 9439  효과음 채널을 비움
        jp   b14_L_9454                 ; 943C

; 효과음의 우선순위 검사. 번호가 클수록 우선이고, 같은 번호는 처음부터 다시 울린다.
; 채널 0의 곡이 43h이고 지금 효과음이 0Dh(착지)면 0Bh로 낮춰 비교하므로, 점프음(0Bh)이 착지음을 끊을 수 있다.
b14_L_943F:
        ld   l,072h                     ; 943F  HL = C072h: 채널 3의 +02h(재생 중인 효과음 번호)
        ld   a,(g_snd_ch2_id)           ; 9441  PSG C를 함께 쓰는 음악 채널 2의 번호
        cp   052h                       ; 9444  52h 이상의 음악이 울리는 중이면
        ret  nc                         ; 9446  효과음 요청을 버림
        ld   a,(g_snd_ch0_id)           ; 9447  채널 0의 곡 번호
        cp   043h                       ; 944A  43h = 보스전이 끝난 뒤 트는 곡
        ld   a,(hl)                     ; 944C  지금 울리는 효과음 번호. ld는 플래그를 바꾸지 않음
        call z,snd_remap_priority_0d_to_0b; 944D  곡 43h일 때만 0Dh → 0Bh
        ld   e,a                        ; 9450
        ld   a,c                        ; 9451
        cp   e                          ; 9452  새 번호 - 지금 번호
        ret  c                          ; 9453  새 번호가 더 작으면 요청을 버림

; DE = 시퀀스 주소 표에서 이 번호의 자리(9C47h + 번호*2). 채널이 여럿이면 이어지는 항목을 차례로 쓴다.
b14_L_9454:
        ld   a,c                        ; 9454  A = 새 사운드 번호
        ld   de,tbl_sound_id_ptr_base   ; 9455  9C47h = tbl_sound_id_ptr - 2. 번호가 1부터라서 뺀 값
        add  a,a                        ; 9458  번호*2. 80h 이상이면 자리올림
        jp   nc,b14_L_945D              ; 9459  자리올림이 없으면 그대로
        inc  d                          ; 945C  번호*2의 자리올림을 상위 바이트에
b14_L_945D:
        add  a,e                        ; 945D  표의 기준 주소 하위를 더함
        ld   e,a                        ; 945E
        jp   nc,b14_L_9463              ; 945F  하위 바이트 덧셈의 자리올림이 없으면 그대로
        inc  d                          ; 9462
b14_L_9463:
        dec  l                          ; 9463  +02h에서 +00h로: 채널 구조체의 처음
        dec  l                          ; 9464

; 채널 구조체 하나를 초기화한다. B번 반복. 구조체는 256바이트 경계를 넘지 않으므로 L만 움직인다.
; 옥타브, 박자 단위, 음량 설정(+06h-+09h, +0Ch, +0Dh)은 지우지 않아 앞 곡의 값이 남는다.
b14_L_9465:
        ld   (hl),001h                  ; 9465  +00h 남은 틱 = 1: 다음 틱에 바로 첫 명령을 읽음
        inc  l                          ; 9467  L을 +02h로
        inc  l                          ; 9468
        ld   (hl),c                     ; 9469  +02h 재생 중인 사운드 번호
        inc  l                          ; 946A
        ld   a,(de)                     ; 946B  시퀀스 주소 하위 바이트
        ld   (hl),a                     ; 946C  +03h 읽기 위치 하위
        inc  l                          ; 946D
        inc  de                         ; 946E
        ld   a,(de)                     ; 946F
        ld   (hl),a                     ; 9470  +04h 읽기 위치 상위
        ld   a,007h                     ; 9471  L을 +04h에서 +0Bh로
        add  a,l                        ; 9473
        ld   l,a                        ; 9474
        xor  a                          ; 9475
        ld   (hl),a                     ; 9476  +0Bh 반복 카운터 = 0
        ld   a,003h                     ; 9477  L을 +0Bh에서 +0Eh로
        add  a,l                        ; 9479
        ld   l,a                        ; 947A
        ld   a,001h                     ; 947B
        ld   (hl),a                     ; 947D  +0Eh = 1: 음악 모드로 시작
        inc  l                          ; 947E  +0Eh → +0Fh로 이동
        dec  a                          ; 947F
        ld   (hl),a                     ; 9480  +0Fh 비브라토와 디튠 플래그 = 0
        inc  l                          ; 9481
        ld   (hl),a                     ; 9482  +10h 리듬 세트 = 없음
        ld   a,009h                     ; 9483  L을 +10h에서 +19h로
        add  a,l                        ; 9485
        ld   l,a                        ; 9486
        ld   (hl),000h                  ; 9487  +19h 복귀 주소 상위 = 0: 서브루틴 안이 아님
        ld   a,007h                     ; 9489  L을 +19h에서 다음 채널의 +00h로 (구조체 크기 20h)
        add  a,l                        ; 948B
        ld   l,a                        ; 948C
        inc  de                         ; 948D  표의 다음 항목 = 다음 채널의 시퀀스
        djnz b14_L_9465                 ; 948E  채널 수만큼 반복
        ret                             ; 9490

; ---- snd_remap_priority_0d_to_0b   9491h  (파일 1D491h)
; A가 0Dh면 0Bh로 바꾼다. snd_request가 착지음의 우선순위를 점프음과 같게 낮출 때 쓴다.
; 입력/출력: A = 사운드 번호. 파괴: F.
snd_remap_priority_0d_to_0b:
        cp   00dh                       ; 9491  0Dh = 착지음
        ret  nz                         ; 9493  다른 번호는 그대로
        ld   a,00bh                     ; 9494  0Bh = 점프음의 번호
        ret                             ; 9496

; ---- snd_tick   9497h  (파일 1D497h)
; 사운드 드라이버의 한 틱. 화면 인터럽트마다 한 번, 뱅크 14/15가 열린 상태에서 불린다.
; 순서: 믹서 다시 쓰기 → 보관한 음악 되살리기 → 페이드아웃 → 채널 0-3을 차례로 진행.
; 부르는 곳: 뱅크 0 isr_htimi(4073h). 파괴: AF, BC, DE, HL, IX와 보조 레지스터.
; exx를 홀수 번(11번) 하므로 주 레지스터와 보조 레지스터가 바뀐 채로 돌아간다.
snd_tick:
        ld   a,(g_snd_mixer)            ; 9497  저장해 둔 믹서 값을 PSG R7에 다시 씀
        call snd_write_mixer            ; 949A  믹서 레지스터 출력
        exx                             ; 949D  보조 레지스터에 반복 변수를 둠
        ld   b,004h                     ; 949E  B' = 채널 수 4
        ld   de,00020h                  ; 94A0  DE' = 채널 구조체의 크기 20h
        exx                             ; 94A3
        xor  a                          ; 94A4
        ld   (g_snd_restored_flag),a    ; 94A5  이번 틱에 되살렸다는 표시를 지움
        ld   a,(g_snd_resume_req)       ; 94A8  되살리기 요청이 있는가 (뱅크 0의 일시정지 끝, 스크롤 정지 끝)
        or   a                          ; 94AB
        jp   z,b14_L_94C1               ; 94AC  요청이 없으면 건너뜀
        ld   a,c                        ; 94AF  복사 루틴이 C로 되돌려 줄 값. 여기서는 의미 없음
        ld   hl,g_snd_saved             ; 94B0  원본: 보관 영역
        ld   de,g_snd_ch                ; 94B3  대상: 채널 0-2 구조체
        call snd_copy_music_state       ; 94B6  되살림. 돌아오면 A = 0, g_snd_resume_req = 0
        ld   (g_snd_save_lock),a        ; 94B9  보관 잠금 해제
        ld   a,001h                     ; 94BC  1 = 이번 틱에 되살림
        ld   (g_snd_restored_flag),a    ; 94BE  음이 이어지는 채널도 PSG 값을 다시 쓰게 함

; 페이드아웃을 진행한 뒤 채널 반복을 준비한다. C = PSG 톤 주기 상위 레지스터 번호(1, 3, 5, 7)이며 채널 구분에도 쓴다.
b14_L_94C1:
        ld   a,(g_snd_fade_next_id)     ; 94C1  0이 아니면 페이드아웃 중
        or   a                          ; 94C4  다음에 틀 번호가 있는가
        call nz,snd_fade_step           ; 94C5  16틱마다 음량을 1씩 낮춤
        ld   c,001h                     ; 94C8  C = 1: 채널 0 = PSG A (R0, R1)
        ld   ix,g_snd_ch                ; 94CA  IX = 채널 0 구조체
        exx                             ; 94CE  반복문의 처음과 짝을 맞추는 exx

; 채널 하나를 처리한다. 쉬는 음악 채널은 매 틱 끝내기 처리를 해서 음량 0을 쓴다.
b14_L_94CF:
        exx                             ; 94CF  주 레지스터로 (C = 채널 구분)
        ld   a,(ix+002h)                ; 94D0  +02h 사운드 번호. 0이면 쉬는 채널
        or   a                          ; 94D3
        push af                         ; 94D4  처리하기 전의 판정을 보관
        call nz,snd_channel_step        ; 94D5  울리는 채널만 진행
        pop  af                         ; 94D8  처리하기 전의 판정을 되찾음
        jp   nz,b14_L_94E2              ; 94D9  울리던 채널이면 아래의 무음 처리를 건너뜀
        ld   a,c                        ; 94DC
        cp   007h                       ; 94DD  7 = 효과음 채널. 쉬고 있으면 아무것도 하지 않음
        call nz,snd_end_or_return       ; 94DF  쉬는 음악 채널: 무음을 씀
b14_L_94E2:
        inc  c                          ; 94E2  다음 채널: C += 2
        inc  c                          ; 94E3
        exx                             ; 94E4  보조 레지스터로 (B' = 남은 채널, DE' = 20h)
        add  ix,de                      ; 94E5  다음 채널 구조체
        djnz b14_L_94CF                 ; 94E7  채널 4개를 모두 처리할 때까지
        ret                             ; 94E9

; ---- snd_channel_step   94EAh  (파일 1D4EAh)
; 울리는 채널 하나를 한 틱 진행한다. 음악 모드면 snd_music_tick으로 넘기고, 원시 모드(효과음)는 여기서 처리한다.
; 입력: IX = 채널 구조체, C = 1/3/5/7. 파괴: AF, B, DE, HL. 효과음 채널이면 C가 5로 바뀐 채 끝날 수 있다.
; 부르는 곳: snd_tick, snd_end_or_return(복귀), snd_cmd_FE(다음 명령을 바로 읽을 때).
snd_channel_step:
        ld   a,(ix+00eh)                ; 94EA  +0Eh 0 = 원시 모드, 1 = 음악 모드
        or   a                          ; 94ED
        jp   nz,snd_music_tick          ; 94EE
        ld   (ix+010h),a                ; 94F1  원시 모드에서는 리듬 세트를 쓰지 않음 (A = 0)
        dec  (ix+000h)                  ; 94F4  +00h 남은 틱
        jp   nz,snd_refresh_if_restored ; 94F7  단계가 이어지는 동안은 되살린 틱에만 다시 씀

; 다음 명령을 읽는다. 두 모드가 함께 쓴다. FEh = 제어 명령, FFh = 끝 또는 복귀.
b14_L_94FA:
        ld   l,(ix+003h)                ; 94FA  HL = 시퀀스 읽기 위치
        ld   h,(ix+004h)                ; 94FD
        ld   a,(hl)                     ; 9500  A = 명령 바이트
        cp   0feh                       ; 9501  FEh: 모드 전환, 호출, 반복
        jp   z,snd_cmd_FE               ; 9503  FEh 제어 명령으로
        jp   nc,snd_end_or_return       ; 9506  FFh(FEh보다 큼): 끝 또는 복귀

; 모드에 맞는 해석기로 보낸다. 서브루틴 호출(FE FF) 직후에도 여기로 오며, 그때는 첫 바이트의 FEh/FFh 검사가 없다.
b14_L_9509:
        ld   a,(ix+00eh)                ; 9509  +0Eh 모드
        or   a                          ; 950C
        ld   a,(hl)                     ; 950D  명령 바이트. ld는 플래그를 바꾸지 않음
        jp   nz,snd_parse_music         ; 950E  1이면 음악 명령, 0이면 아래 원시 단계

; ---- snd_parse_raw   9511h  (파일 1D511h)
; PSG 단계 하나를 읽어 출력한다. 효과음(원시 모드)과 리듬 타악이 함께 쓴다.
; 형식: [2m 길이 [R12 R11]] [1f] vp [pp]. 대괄호는 생략할 수 있는 부분이다.
; 2m: m bit0 = 노이즈, bit1 = 톤, bit3 = 하드웨어 포락선, bit2 = 진행 중인 포락선을 건드리지 않음. "20 길이" = 무음.
; 1f: 노이즈 주기 = f*2. vp pp: v = 음량(포락선이면 모양), p:pp = 12비트 톤 주기. 노이즈만이면 pp가 없다.
; 입력: A = (HL), HL = 단계 위치, IX, C. +10h가 0이 아니면 타악으로 보고 위치와 길이를 다른 필드에 둔다.
snd_parse_raw:
        and  0f0h                       ; 9511  상위 4비트로 머리 바이트(2m)인지 본다
        cp   020h                       ; 9513
        jp   nz,b14_L_9552              ; 9515  머리가 없으면 앞 단계의 설정과 길이를 그대로 씀
        ld   a,(hl)                     ; 9518  머리 바이트 전체를 저장
        ld   (ix+005h),a                ; 9519  +05h 믹서 비트와 포락선 비트
        inc  hl                         ; 951C
        ld   a,(ix+010h)                ; 951D  +10h 리듬 세트 번호. 0이 아니면 타악
        or   a                          ; 9520
        ld   a,(hl)                     ; 9521  단계 길이(틱). ld는 플래그를 바꾸지 않음
        jr   nz,b14_L_9527              ; 9522  타악이면 음표 길이(+01h)를 덮어쓰지 않음
        ld   (ix+001h),a                ; 9524  +01h 단계 길이 (효과음)
b14_L_9527:
        ld   (ix+014h),a                ; 9527  +14h 단계 길이 (타악이 씀)
        inc  hl                         ; 952A
        ld   a,(ix+005h)                ; 952B  방금 읽은 머리 바이트
        cp   020h                       ; 952E  20h = 톤도 노이즈도 없음: 무음 단계
        jp   nz,b14_L_9539              ; 9530
        dec  hl                         ; 9533  나중에 HL+1을 저장하므로 하나 되돌림
        xor  a                          ; 9534
        ld   b,a                        ; 9535  음량 0. 톤 주기(DE)는 정해지지 않지만 믹서가 꺼져 들리지 않음
        jp   b14_L_9585                 ; 9536  위치 저장과 출력으로

; 하드웨어 포락선 주기를 읽는다. bit3 = 1이고 bit2 = 0일 때만 R12, R11 두 바이트가 있다.
b14_L_9539:
        bit  3,a                        ; 9539  bit3 = 0: 포락선을 쓰지 않음
        jp   z,b14_L_9552               ; 953B
        bit  2,a                        ; 953E  bit2 = 1: 진행 중인 포락선을 그대로 둠
        jr   nz,b14_L_9552              ; 9540
        ld   a,(hl)                     ; 9542  첫 바이트 = 주기 상위
        ld   e,a                        ; 9543
        ld   a,00ch                     ; 9544  PSG R12 = 포락선 주기 상위
        call WRTPSG                     ; 9546
        inc  hl                         ; 9549
        ld   a,(hl)                     ; 954A  둘째 바이트 = 주기 하위
        ld   e,a                        ; 954B
        ld   a,00bh                     ; 954C  PSG R11 = 포락선 주기 하위
        call WRTPSG                     ; 954E
        inc  hl                         ; 9551

; 노이즈 주기 바이트(1f)가 있으면 R6에 쓴다. 채널 0, 1은 효과음이 울리는 중에도 R6을 바꾼다.
b14_L_9552:
        ld   a,(hl)                     ; 9552  다음 바이트
        and  0f0h                       ; 9553
        cp   010h                       ; 9555  1xh = 노이즈 주기
        jp   nz,b14_L_9572              ; 9557  없으면 음량으로
        ld   a,(hl)                     ; 955A  노이즈 값 f = 0-15
        and  00fh                       ; 955B
        add  a,a                        ; 955D  노이즈 주기 = f*2 (0-30)
        ld   e,a                        ; 955E
        ld   a,c                        ; 955F
        cp   005h                       ; 9560  음악 채널 2(PSG C)인가
        jp   nz,b14_L_956C              ; 9562  다른 채널은 바로 씀
        ld   a,(g_snd_ch3_id)           ; 9565  효과음이 울리는 중인가
        or   a                          ; 9568
        jp   nz,b14_L_9571              ; 9569  음악 채널 2는 효과음 중에 노이즈 주기를 바꾸지 않음
b14_L_956C:
        ld   a,006h                     ; 956C  PSG R6 = 노이즈 주기 (세 채널 공용)
        call WRTPSG                     ; 956E  노이즈 주기 출력
b14_L_9571:
        inc  hl                         ; 9571  노이즈 바이트를 지나감

; 음량과 톤 주기(vp pp)를 읽는다. B = 음량*16, DE = 톤 주기.
b14_L_9572:
        ld   a,(hl)                     ; 9572  vp 바이트
        and  0f0h                       ; 9573
        ld   b,a                        ; 9575  B = 음량 v (상위 4비트)
        xor  (hl)                       ; 9576  상위 4비트를 지워 p만 남김
        ld   d,a                        ; 9577  D = 톤 주기 상위 4비트
        ld   e,000h                     ; 9578
        ld   a,(ix+005h)                ; 957A  +05h 믹서 비트
        and  003h                       ; 957D
        cp   001h                       ; 957F  노이즈만 켜짐
        jr   z,b14_L_9585               ; 9581  톤이 없으면 pp 바이트도 없음
        inc  hl                         ; 9583  pp 바이트로
        ld   e,(hl)                     ; 9584  E = 톤 주기 하위 8비트

; 다음 단계의 위치를 저장한다. HL은 마지막으로 읽은 바이트를 가리킨다.
b14_L_9585:
        ld   a,(ix+010h)                ; 9585  +10h 0이 아니면 타악
        or   a                          ; 9588
        jp   nz,b14_L_978F              ; 9589  타악: 위치를 +11h/+12h에
        call snd_set_ptr                ; 958C  효과음: HL+1을 +03h/+04h에

; 읽은 단계를 PSG로 내보내고 단계 길이를 센다. 입력: DE = 톤 주기, B = 음량*16.
b14_L_958F:
        ex   de,hl                      ; 958F
        ld   (ix+015h),l                ; 9590  +15h/+16h 톤 주기
        ld   (ix+016h),h                ; 9593
        call snd_write_tone_gated       ; 9596  효과음에 막히지 않으면 톤 주기 출력
        ld   a,b                        ; 9599  음량을 하위 4비트로 옮김
        rrca                            ; 959A
        rrca                            ; 959B
        rrca                            ; 959C
        rrca                            ; 959D
        ld   (ix+017h),a                ; 959E  +17h 출력할 음량
        ld   a,(ix+010h)                ; 95A1  타악인가
        or   a                          ; 95A4
        jp   z,b14_L_95B1               ; 95A5
        ld   a,(ix+014h)                ; 95A8  타악: 단계 길이(+14h)를
        ld   (ix+013h),a                ; 95AB  +13h 단계의 남은 틱에
        jp   snd_write_volume_gated     ; 95AE  음량과 믹서 출력
b14_L_95B1:
        ld   a,(ix+001h)                ; 95B1  효과음: 단계 길이(+01h)를
        ld   (ix+000h),a                ; 95B4  +00h 남은 틱에
        jp   snd_write_volume_gated     ; 95B7  음량과 믹서 출력

; ---- snd_music_tick   95BAh  (파일 1D5BAh)
; 음악 모드의 한 틱. 음이 끝나면 다음 명령을 읽고, 아니면 타악, 비브라토, 음량 포락선을 진행한다.
; 입력: IX = 채널 구조체, C. 들어오는 곳: snd_channel_step.
snd_music_tick:
        dec  (ix+000h)                  ; 95BA  +00h 음의 남은 틱
        jp   z,b14_L_94FA               ; 95BD  0이 되면 다음 명령을 읽음
        ld   a,(g_snd_hold)             ; 95C0  0이 아니면 음악 채널이 시간만 세고 소리는 바꾸지 않음
        or   a                          ; 95C3
        ret  nz                         ; 95C4  비브라토와 포락선도 멈춤
        ld   a,(ix+010h)                ; 95C5  +10h 리듬 세트 번호
        or   a                          ; 95C8
        jp   nz,snd_drum_tick           ; 95C9  타악 채널은 타악 단계 진행
        bit  2,(ix+00fh)                ; 95CC  +0Fh bit2 = 비브라토 켬
        call nz,snd_vibrato             ; 95D0  비브라토 진행

; 음량 포락선. 감쇠(처음 d틱, 매 틱 1씩 감소) → 유지 → 릴리스(남은 틱이 r 이하, 매 틱 1씩 감소).
; +0Ah는 음 시작 때 d + 길이다. 감쇠 중에는 한 틱에 2씩 줄어들어 d틱 뒤에 남은 틱(+00h)과 같아진다.
        dec  (ix+00ah)                  ; 95D3  +0Ah 감쇠 카운터
        ld   a,(ix+00ah)                ; 95D6
        cp   (ix+000h)                  ; 95D9  남은 틱과 같으면 감쇠가 끝난 것
        jp   nz,b14_L_95EA              ; 95DC  다르면 감쇠 중
        ld   e,a                        ; 95DF
        ld   a,(ix+00dh)                ; 95E0  +0Dh 릴리스 틱 r
        cp   e                          ; 95E3  r - 남은 틱
        jp   nc,b14_L_95ED              ; 95E4  남은 틱이 r 이하: 릴리스
        jp   snd_refresh_if_restored    ; 95E7  유지: 음량을 바꾸지 않음
b14_L_95EA:
        dec  (ix+00ah)                  ; 95EA  감쇠 중에는 카운터를 한 번 더 줄임
b14_L_95ED:
        ld   a,(ix+008h)                ; 95ED  +08h 현재 음량
        dec  a                          ; 95F0
        jp   m,snd_refresh_if_restored  ; 95F1  이미 0이면 더 줄이지 않음
        ld   (ix+008h),a                ; 95F4  줄인 음량을 저장
        ld   (ix+017h),a                ; 95F7  +17h 출력할 음량도 함께 바꿈
        jp   snd_write_volume_gated     ; 95FA  음량과 믹서 출력

; ---- snd_vibrato   95FDh  (파일 1D5FDh)
; 비브라토. 음 시작 후 10틱을 기다린 다음, 일정 간격마다 톤 주기를 -폭, +폭으로 번갈아 바꾼다.
; +1Ch 매개변수(EC xx): 상위 4비트 = 전환 간격(틱), 하위 4비트 = 폭. 지연 10틱은 고정이다.
; 입력: IX, C. 파괴: AF, B, DE, HL. 부르는 곳: snd_music_tick.
snd_vibrato:
        bit  0,(ix+00fh)                ; 95FD  +0Fh bit0 = 지연이 끝남
        jp   nz,b14_L_9614              ; 9601  지연이 끝났으면 흔들기로
        ld   a,(ix+01ah)                ; 9604  +1Ah 비브라토 카운터
        inc  a                          ; 9607
        cp   00ah                       ; 9608  10틱 지연
        jp   c,b14_L_9657               ; 960A  아직이면 카운터만 저장
        inc  (ix+00fh)                  ; 960D  bit0을 켬: 다음 틱부터 흔들기 시작
        xor  a                          ; 9610  카운터를 0부터 다시 셈
        jp   b14_L_9657                 ; 9611

; 지연이 끝난 뒤: 전환 간격이 되면 방향을 뒤집고 톤 주기를 바꾼다.
b14_L_9614:
        ld   a,(ix+01ch)                ; 9614  +1Ch 매개변수
        and  0f0h                       ; 9617  상위 4비트 = 전환 간격
        rrca                            ; 9619
        rrca                            ; 961A
        rrca                            ; 961B
        rrca                            ; 961C
        ld   e,a                        ; 961D  E = 간격(틱). 0과 1은 모두 매 틱 전환
        ld   a,(ix+01ah)                ; 961E  +1Ah 카운터
        inc  a                          ; 9621
        cp   e                          ; 9622
        jp   c,b14_L_9657               ; 9623  간격이 안 되었으면 카운터만 저장
        ld   e,(ix+015h)                ; 9626  DE = 현재 톤 주기(+15h/+16h)
        ld   d,(ix+016h)                ; 9629
        ld   a,(ix+01ch)                ; 962C
        and  00fh                       ; 962F  하위 4비트 = 폭
        ld   b,a                        ; 9631
        ld   a,(ix+01bh)                ; 9632  +1Bh 방향. 00h와 FFh를 오감
        cpl                             ; 9635  방향을 뒤집음
        ld   (ix+01bh),a                ; 9636
        and  a                          ; 9639  새 방향을 판정
        ld   a,e                        ; 963A
        jp   nz,b14_L_9647              ; 963B  FFh(첫 전환)면 뺌: 음이 높아짐
        add  a,b                        ; 963E  00h면 더함: 원래 주기로 돌아옴
        ld   e,a                        ; 963F
        jp   nc,b14_L_964D              ; 9640
        inc  d                          ; 9643  자리올림
        jp   b14_L_964D                 ; 9644
b14_L_9647:
        sub  b                          ; 9647  톤 주기 - 폭
        ld   e,a                        ; 9648
        jp   nc,b14_L_964D              ; 9649
        dec  d                          ; 964C  빌림
b14_L_964D:
        ld   (ix+015h),e                ; 964D  바뀐 주기를 저장
        ld   (ix+016h),d                ; 9650
        call snd_write_tone_gated       ; 9653  새 주기 출력
        xor  a                          ; 9656  카운터를 0부터 다시 셈
b14_L_9657:
        ld   (ix+01ah),a                ; 9657  +1Ah 카운터 저장
        ret                             ; 965A

; ---- snd_parse_music   965Bh  (파일 1D65Bh)
; 음악 명령을 읽는다. 설정 명령을 처리하면서 음표 바이트가 나올 때까지 진행한다.
; 형식: ([Dt] [Fv dr] (E8 | EC xx | EF))* [Dt] [Fv dr] [E0-E7 | E9-EB/ED/EE xx] 음표.
; Dt = 박자 단위 t틱. Fv dr = 시작 음량 v+1, 감쇠 d틱, 릴리스 r틱.
; 입력: HL = 읽을 위치, IX, C. FEh/FFh 검사는 94FAh에만 있으므로 설정 명령 뒤에는 FEh/FFh가 올 수 없다.
snd_parse_music:
        ld   a,(hl)                     ; 965B
        and  0f0h                       ; 965C
        cp   0d0h                       ; 965E  Dxh = 박자 단위
        ld   a,(hl)                     ; 9660  원래 바이트를 다시 읽음. ld는 플래그를 바꾸지 않음
        jp   nz,b14_L_966B              ; 9661  박자 단위가 아니면 다음 검사로
        and  00fh                       ; 9664
        ld   (ix+006h),a                ; 9666  +06h 박자 단위(틱)
        inc  hl                         ; 9669
        ld   a,(hl)                     ; 966A

; 음량 설정(Fv dr)을 읽는다.
b14_L_966B:
        cp   0f0h                       ; 966B  F0h 이상 = 음량 설정
        jp   c,b14_L_9689               ; 966D  F0h 미만이면 다음 검사로
        and  00fh                       ; 9670
        inc  a                          ; 9672  v+1. v = 0Fh면 10h가 되어 포락선 모드 비트가 서지만, 확인된 곡에는 없음
        ld   (ix+007h),a                ; 9673  +07h 시작 음량
        inc  hl                         ; 9676
        ld   a,(hl)                     ; 9677  두 번째 바이트 dr
        and  0f0h                       ; 9678  상위 4비트 d
        rrca                            ; 967A
        rrca                            ; 967B
        rrca                            ; 967C
        rrca                            ; 967D
        ld   (ix+00ch),a                ; 967E  +0Ch 감쇠 틱
        ld   a,(hl)                     ; 9681
        and  00fh                       ; 9682  하위 4비트 r
        ld   (ix+00dh),a                ; 9684  +0Dh 릴리스 틱
        inc  hl                         ; 9687
        ld   a,(hl)                     ; 9688

; Ex 명령을 가른다. E0h 미만이면 음표다.
b14_L_9689:
        cp   0e0h                       ; 9689  E0h 미만은 음표
        jp   c,b14_L_96E0               ; 968B
        and  00fh                       ; 968E  명령 번호 0-0Fh
        cp   008h                       ; 9690
        jp   c,b14_L_96DB               ; 9692  E0h-E7h: 옥타브
        jr   z,b14_L_96D3               ; 9695  E8h: 디튠
        cp   00ch                       ; 9697
        jp   z,b14_L_96C7               ; 9699  ECh: 비브라토
        cp   00fh                       ; 969C
        jp   z,b14_L_96A9               ; 969E  EFh: 효과 해제
        inc  hl                         ; 96A1  나머지(E9h-EBh, EDh, EEh): 리듬 세트 선택
        ld   a,(hl)                     ; 96A2  리듬 세트 번호를 읽음
        ld   (ix+010h),a                ; 96A3  +10h 리듬 세트 번호. 0이 아니면 음표가 타악이 됨
        jp   b14_L_96DE                 ; 96A6  다음 바이트는 곧바로 음표로 읽음

; EFh: 비브라토, 디튠, 리듬을 모두 해제한다. 그 뒤 다음 명령을 계속 읽는다.
b14_L_96A9:
        xor  a                          ; 96A9
        ld   (ix+00fh),a                ; 96AA  +0Fh 비브라토와 디튠 해제
        ld   (ix+010h),a                ; 96AD  +10h 리듬 해제: 보통 음으로 돌아감
        inc  hl                         ; 96B0
        ld   a,(g_snd_hold)             ; 96B1  소리 억제 중이 아니면
        or   a                          ; 96B4
        jp   z,snd_parse_music          ; 96B5  다음 명령으로
        xor  a                          ; 96B8
        ld   (ix+005h),a                ; 96B9  +05h 믹서 비트 = 0: 톤과 노이즈 끔
        ld   (ix+017h),a                ; 96BC  +17h 출력할 음량 = 0
        push hl                         ; 96BF
        call snd_write_volume_gated     ; 96C0  무음을 씀. 채널 3이면 C가 5로 바뀐 채 돌아옴
        pop  hl                         ; 96C3
        jp   snd_parse_music            ; 96C4

; EC xx: 비브라토를 켜고 매개변수를 저장한다.
b14_L_96C7:
        set  2,(ix+00fh)                ; 96C7  +0Fh bit2 = 비브라토 켬
        inc  hl                         ; 96CB
        ld   a,(hl)                     ; 96CC  매개변수 바이트
        ld   (ix+01ch),a                ; 96CD  +1Ch 매개변수 (상위 = 전환 간격, 하위 = 폭)
        jp   b14_L_96D7                 ; 96D0

; E8h: 디튠을 켠다. 톤 주기를 출력할 때 1을 더한다.
b14_L_96D3:
        set  3,(ix+00fh)                ; 96D3  +0Fh bit3 = 디튠 켬
b14_L_96D7:
        inc  hl                         ; 96D7  다음 명령으로
        jp   snd_parse_music            ; 96D8  설정 명령을 계속 읽음

; E0h-E7h: 옥타브. 숫자가 클수록 낮은 음이다. 뒤에는 반드시 음표가 온다.
b14_L_96DB:
        ld   (ix+009h),a                ; 96DB  +09h 옥타브: 톤 주기를 왼쪽으로 민 횟수
b14_L_96DE:
        inc  hl                         ; 96DE  명령 검사 없이 다음 바이트를 음표로 읽음
        ld   a,(hl)                     ; 96DF

; 음표 바이트. 상위 4비트 = 음높이(0-11, 12 = 쉼표) 또는 타악 번호, 하위 4비트 = 길이-1.
b14_L_96E0:
        and  00fh                       ; 96E0  길이-1
        ld   b,a                        ; 96E2
        ld   a,(ix+006h)                ; 96E3  +06h 박자 단위. ld는 플래그를 바꾸지 않음
        jr   z,b14_L_96ED               ; 96E6  길이가 1이면 박자 단위 그대로
b14_L_96E8:
        add  a,(ix+006h)                ; 96E8  박자 단위 * 길이 (8비트)
        djnz b14_L_96E8                 ; 96EB  길이-1번 더함
b14_L_96ED:
        ld   (ix+001h),a                ; 96ED  +01h 음 길이(틱)
        ld   a,(hl)                     ; 96F0
        call snd_set_ptr                ; 96F1  다음 읽기 위치 = HL+1. A는 그대로
        and  0f0h                       ; 96F4  상위 4비트
        rrca                            ; 96F6
        rrca                            ; 96F7
        rrca                            ; 96F8
        rrca                            ; 96F9
        ld   b,a                        ; 96FA  B = 음높이 또는 타악 번호
        ld   a,(ix+010h)                ; 96FB  +10h 리듬 세트가 있으면
        or   a                          ; 96FE
        jr   nz,b14_L_974F              ; 96FF  타악으로

; 새 음을 시작한다. 음량과 비브라토 상태를 초기화하고, 주기 표와 옥타브로 톤 주기를 구해 출력한다.
        ld   a,b                        ; 9701
        sub  00ch                       ; 9702  12 = 쉼표
        jp   z,b14_L_97A3               ; 9704  쉼표 처리로
        ld   a,(ix+007h)                ; 9707  +07h 시작 음량을
        ld   (ix+008h),a                ; 970A  +08h 현재 음량과
        ld   (ix+017h),a                ; 970D  +17h 출력할 음량에
        res  0,(ix+00fh)                ; 9710  비브라토 지연을 처음부터 다시
        xor  a                          ; 9714
        ld   (ix+01ah),a                ; 9715  +1Ah 비브라토 카운터 = 0
        ld   (ix+01bh),a                ; 9718  +1Bh 비브라토 방향 = 0: 첫 전환은 빼기
        ld   e,(ix+001h)                ; 971B  E = 음 길이
        ld   (ix+000h),e                ; 971E  +00h 남은 틱 = 음 길이
        ld   a,(g_snd_hold)             ; 9721  소리 억제 중이면
        or   a                          ; 9724
        ret  nz                         ; 9725  PSG에 쓰지 않음
        ld   a,(ix+00ch)                ; 9726  +0Ch 감쇠 틱
        add  a,e                        ; 9729
        ld   (ix+00ah),a                ; 972A  +0Ah 감쇠 카운터 = 감쇠 틱 + 길이
        ld   a,b                        ; 972D
        ld   hl,snd_note_periods        ; 972E  옥타브 0의 톤 주기 12개
        add  a,l                        ; 9731  음높이를 더해 자리를 구함
        ld   l,a                        ; 9732
        jr   nc,b14_L_9736              ; 9733
        inc  h                          ; 9735
b14_L_9736:
        ld   l,(hl)                     ; 9736  L = 옥타브 0의 톤 주기
        ld   h,000h                     ; 9737
        ld   a,(ix+009h)                ; 9739  +09h 옥타브
        or   a                          ; 973C
        jr   z,b14_L_9743               ; 973D  0이면 그대로
        ld   b,a                        ; 973F
b14_L_9740:
        add  hl,hl                      ; 9740  옥타브마다 주기 2배 = 한 옥타브 낮은 음
        djnz b14_L_9740                 ; 9741
b14_L_9743:
        ld   (ix+015h),l                ; 9743  +15h/+16h 톤 주기
        ld   (ix+016h),h                ; 9746
        call snd_write_tone_gated       ; 9749  톤 주기 출력
        jp   snd_write_volume_gated     ; 974C  음량과 믹서 출력

; 타악을 시작한다. 리듬 세트 표에서 타악 번호의 단계 목록을 찾아 첫 단계를 바로 출력한다.
; 입력: A = 리듬 세트 번호(1부터), B = 타악 번호(0-11). 번호 12도 쉼표로 다루지 않는다.
; 첫 단계에는 FFh 검사가 없어 FFh만 있는 타악을 치면 안 된다. 확인된 곡에는 그런 곳이 없다.
b14_L_974F:
        add  a,a                        ; 974F
        ld   de,snd_rhythm_set_ptr_base ; 9750  9974h = tbl_rhythm_set_ptr - 2. 세트 번호가 1부터라서 앞의 코드 주소를 기준으로 씀
        add  a,e                        ; 9753  + 세트 번호*2
        ld   e,a                        ; 9754
        jr   nc,b14_L_9758              ; 9755
        inc  d                          ; 9757
b14_L_9758:
        ld   a,(de)                     ; 9758  HL = 세트의 타악 표
        ld   l,a                        ; 9759
        inc  de                         ; 975A
        ld   a,(de)                     ; 975B
        ld   h,a                        ; 975C
        ld   a,(ix+001h)                ; 975D  음 길이를 남은 틱에
        ld   (ix+000h),a                ; 9760
        ld   a,(g_snd_hold)             ; 9763  소리 억제 중이면
        or   a                          ; 9766
        ret  nz                         ; 9767  단계를 시작하지 않음
        ld   a,b                        ; 9768  타악 번호*2
        add  a,a                        ; 9769
        add  a,l                        ; 976A
        ld   l,a                        ; 976B
        jr   nc,b14_L_976F              ; 976C
        inc  h                          ; 976E
b14_L_976F:
        ld   e,(hl)                     ; 976F  DE = 타악 단계 목록
        ld   (ix+011h),e                ; 9770  +11h/+12h 타악 단계 위치
        inc  hl                         ; 9773
        ld   d,(hl)                     ; 9774
        ld   (ix+012h),d                ; 9775
        ex   de,hl                      ; 9778  HL = 첫 단계
        ld   a,(hl)                     ; 9779
        jp   snd_parse_raw              ; 977A  +10h가 0이 아니므로 타악으로 처리됨

; ---- snd_drum_tick   977Dh  (파일 1D77Dh)
; 타악 채널의 한 틱. 단계가 끝나면 다음 단계를 읽고, 목록이 끝나면(FFh) 음표가 끝날 때까지 무음으로 둔다.
snd_drum_tick:
        dec  (ix+013h)                  ; 977D  +13h 단계의 남은 틱
        ret  nz                         ; 9780  단계가 이어지는 중
        ld   l,(ix+011h)                ; 9781  HL = 다음 단계 위치
        ld   h,(ix+012h)                ; 9784
        ld   a,(hl)                     ; 9787
        cp   0ffh                       ; 9788  FFh = 목록의 끝
        jr   z,b14_L_9799               ; 978A  끝이면 무음으로
        jp   snd_parse_raw              ; 978C  다음 단계를 읽어 출력

; 타악 단계의 다음 위치를 저장하고 출력으로 돌아간다. HL은 마지막으로 읽은 바이트를 가리킨다.
b14_L_978F:
        inc  hl                         ; 978F
        ld   (ix+011h),l                ; 9790  +11h/+12h 다음 단계 위치
        ld   (ix+012h),h                ; 9793
        jp   b14_L_958F                 ; 9796  톤 주기와 음량 출력으로

; 타악 목록 끝: 톤과 노이즈를 끄고 음량 0을 쓴다. +13h가 0에서 줄어들어, 긴 음표면 256틱 뒤에 다시 온다.
b14_L_9799:
        xor  a                          ; 9799
        ld   (ix+005h),a                ; 979A  +05h 믹서 비트 = 0
        ld   (ix+017h),a                ; 979D  +17h 출력할 음량 = 0
        jp   snd_write_volume_gated     ; 97A0  무음 출력

; 쉼표. 톤 주기와 출력 음량을 0으로 한다.
; +08h(현재 음량)와 비브라토 상태는 지우지 않아, 다음 틱의 포락선이 앞 음의 음량에서 이어 쓸 수 있다.
b14_L_97A3:
        xor  a                          ; 97A3
        ld   (ix+015h),a                ; 97A4  +15h/+16h 톤 주기 = 0
        ld   (ix+016h),a                ; 97A7
        ld   (ix+017h),a                ; 97AA  +17h 출력할 음량 = 0
        ld   a,(ix+001h)                ; 97AD  쉼표 길이를 남은 틱에
        ld   (ix+000h),a                ; 97B0
        call snd_write_tone_gated       ; 97B3  주기 0 출력. 음악 모드라 +05h는 톤만 켬이 됨
        jp   snd_write_volume_gated     ; 97B6  음량 0 출력

; ---- snd_end_or_return   97B9h  (파일 1D7B9h)
; 시퀀스의 FFh 처리. 서브루틴 안이면 복귀해서 바로 이어 읽고, 아니면 채널을 끝낸다.
; 입력: IX, C. 부르는 곳: snd_channel_step의 FFh, snd_tick(쉬는 음악 채널).
snd_end_or_return:
        ld   a,(ix+019h)                ; 97B9  +19h 복귀 주소 상위. 0이면 서브루틴 안이 아님
        or   a                          ; 97BC
        jp   z,b14_L_97D4               ; 97BD  0이면 채널 끝
        ld   (ix+004h),a                ; 97C0  읽기 위치 = 복귀 주소
        ld   a,(ix+018h)                ; 97C3
        ld   (ix+003h),a                ; 97C6
        ld   (ix+019h),000h             ; 97C9  복귀 주소를 비움 (한 단계만 기억함)
        ld   (ix+000h),001h             ; 97CD  남은 틱 1: 아래에서 0이 되어 바로 읽음
        jp   snd_channel_step           ; 97D1  같은 틱에 이어서 읽음

; 채널을 끝내고 무음으로 만든다. 효과음 채널이면 PSG C를 음악 채널 2에 돌려준다.
; 돌려줄 때 음악 채널 2의 실제 음량(+08h)이 아니라 고정값 8을 쓴다. 다음 음량 변화까지 그 값이 남는다.
b14_L_97D4:
        xor  a                          ; 97D4
        ld   (ix+002h),a                ; 97D5  +02h 사운드 번호 = 0: 쉬는 채널
        ld   (ix+005h),a                ; 97D8  +05h 믹서 비트 = 0
        ld   (ix+00bh),a                ; 97DB  +0Bh 반복 카운터 = 0
        ld   (ix+010h),a                ; 97DE  +10h 리듬 세트 = 없음
        ld   (ix+015h),a                ; 97E1  +15h/+16h 톤 주기 = 0
        ld   (ix+016h),a                ; 97E4
        ld   (ix+017h),a                ; 97E7  +17h 출력할 음량 = 0
        ld   (ix+01bh),a                ; 97EA  +1Bh 비브라토 방향 = 0
        ld   a,c                        ; 97ED
        cp   007h                       ; 97EE  7 = 효과음 채널
        jp   c,snd_write_volume_gated   ; 97F0  음악 채널은 음량 0을 쓰고 끝
        dec  c                          ; 97F3  C = 5: PSG C의 레지스터
        dec  c                          ; 97F4
        ld   ix,g_snd_ch2               ; 97F5  IX = 음악 채널 2
        ld   (ix+017h),008h             ; 97F9  출력 음량을 8로 고정
        call snd_write_tone             ; 97FD  음악의 톤 주기를 다시 씀
        jp   snd_write_volume           ; 9800  음량과 믹서를 다시 씀

; ---- snd_refresh_if_restored   9803h  (파일 1D803h)
; 보관한 음악을 되살린 틱에만 톤 주기와 음량을 다시 쓴다. 다른 틱에는 아무것도 하지 않는다.
; 입력: IX, C. 부르는 곳: 단계가 이어지는 원시 모드, 유지 중이거나 음량이 0인 음악 모드.
snd_refresh_if_restored:
        ld   a,(g_snd_restored_flag)    ; 9803  이번 틱에 되살렸는가
        or   a                          ; 9806
        ret  z                          ; 9807  아니면 PSG 값이 그대로이므로 끝
        call snd_write_tone_gated       ; 9808  톤 주기를 다시 씀
        jp   snd_write_volume_gated     ; 980B  음량과 믹서를 다시 씀

; ---- snd_write_tone_gated   980Eh  (파일 1D80Eh)
; 톤 주기를 출력하되, PSG C는 효과음이 울리는 동안 효과음 채널만 쓰게 한다.
; 입력: IX, C = 1/3/5/7. C는 보존된다. 파괴: AF, E, HL.
snd_write_tone_gated:
        ld   a,(g_snd_ch3_id)           ; 980E  E = 재생 중인 효과음 번호 (0 = 없음)
        ld   e,a                        ; 9811
        ld   a,c                        ; 9812
        cp   005h                       ; 9813  5 = 음악 채널 2
        jp   c,snd_write_tone           ; 9815  채널 0, 1은 그대로 출력
        jp   nz,b14_L_9821              ; 9818  7 = 효과음 채널
        ld   a,e                        ; 981B
        or   a                          ; 981C
        ret  nz                         ; 981D  효과음 중이면 음악 채널 2는 출력하지 않음
        jp   snd_write_tone             ; 981E

; 효과음 채널: C를 7에서 5로 바꿔 PSG C에 쓰고 되돌린다.
b14_L_9821:
        ld   a,e                        ; 9821
        or   a                          ; 9822
        ret  z                          ; 9823  효과음이 없으면 쓰지 않음
        dec  c                          ; 9824  레지스터 7 → 5: PSG C의 톤 주기
        dec  c                          ; 9825
        call snd_write_tone             ; 9826
        inc  c                          ; 9829  C를 7로 되돌림
        inc  c                          ; 982A
        ret                             ; 982B

; ---- snd_write_tone   982Ch  (파일 1D82Ch)
; 톤 주기를 PSG 레지스터 C(상위)와 C-1(하위)에 쓴다. 디튠이면 1을 더해 쓴다.
; 입력: IX, C = 1/3/5. 파괴: AF, E, HL. 음악 모드의 보통 음이면 +05h를 2(톤만)로 바꾼다.
snd_write_tone:
        ld   l,(ix+015h)                ; 982C  HL = 톤 주기
        ld   h,(ix+016h)                ; 982F
        bit  3,(ix+00fh)                ; 9832  +0Fh bit3 = 디튠
        jp   z,b14_L_983A               ; 9836
        inc  hl                         ; 9839  출력 값에만 1을 더함. 저장된 주기는 그대로
b14_L_983A:
        ld   a,c                        ; 983A  레지스터 C = 1/3/5: 주기 상위
        ld   e,h                        ; 983B
        call WRTPSG                     ; 983C  주기 상위 출력
        ld   a,c                        ; 983F
        dec  a                          ; 9840  레지스터 C-1 = 0/2/4: 주기 하위
        ld   e,l                        ; 9841
        call WRTPSG                     ; 9842  주기 하위 출력
        ld   a,(ix+010h)                ; 9845  +10h 리듬 세트
        or   a                          ; 9848
        ret  nz                         ; 9849  타악은 단계가 정한 믹서 비트를 유지
        ld   a,(ix+00eh)                ; 984A  +0Eh 모드
        or   a                          ; 984D
        ret  z                          ; 984E  원시 모드도 유지
        ld   (ix+005h),002h             ; 984F  +05h = 2: 톤만 켬
        ret                             ; 9853

; ---- snd_note_periods   9854h-985Fh  (파일 1D854h, 12바이트)
; 옥타브 0의 톤 주기 12개(C, C#, D, ... B 순). 한 항목 1바이트, 색인 = 음높이.
; 값은 107, 101, 95, 90, 85, 80, 76, 71, 67, 64, 60, 57. 아래 옥타브는 이 값을 왼쪽으로 민다.
; 읽는 곳: 새 음 처리(972Eh). 음높이 13-15는 표 밖을 읽지만 확인된 곡에는 없다.
snd_note_periods:
        db 6Bh,65h,5Fh,5Ah,55h,50h,4Ch,47h,43h,40h,3Ch,39h  ; 9854  C, C#, D, D#, E, F, F#, G, G#, A, A#, B

; ---- snd_fade_step   9860h  (파일 1D860h)
; 페이드아웃 한 틱. 16틱마다 감쇠량을 1 늘리고, 9가 되면(144틱) g_snd_fade_next_id를 새로 재생한다.
; 입력: 없음. 파괴: AF, BC, DE, HL. 부르는 곳: snd_tick(g_snd_fade_next_id가 0이 아닐 때).
snd_fade_step:
        ld   hl,g_snd_fade_ticks        ; 9860
        inc  (hl)                       ; 9863  틱 카운터
        ld   a,(hl)                     ; 9864
        cp   010h                       ; 9865  16틱이 안 되었으면 끝
        ret  c                          ; 9867
        ld   (hl),000h                  ; 9868  카운터를 다시 0부터
        inc  hl                         ; 986A  다음 변수인 감쇠량(g_snd_fade_atten)으로
        inc  (hl)                       ; 986B  감쇠량 +1: 음악 음량이 1 낮아짐
        ld   a,(hl)                     ; 986C
        cp   009h                       ; 986D  9 미만이면 계속
        ret  c                          ; 986F
        xor  a                          ; 9870
        ld   hl,g_snd_fade_next_id      ; 9871
        ld   e,(hl)                     ; 9874  E = 이어서 재생할 번호
        ld   (hl),a                     ; 9875  g_snd_fade_next_id = 0: 페이드 끝
        inc  l                          ; 9876
        ld   (hl),a                     ; 9877  틱 카운터(g_snd_fade_ticks) = 0
        inc  l                          ; 9878
        ld   (hl),a                     ; 9879  g_snd_fade_atten = 0: 음량을 원래대로
        ld   a,e                        ; 987A  A = 이어서 재생할 번호
        jp   snd_request                ; 987B  새 번호 재생을 요청하고 끝

; ---- snd_write_volume_gated   987Eh  (파일 1D87Eh)
; 음량과 믹서를 출력하되, PSG C는 효과음이 울리는 동안 효과음 채널만 쓰게 한다.
; 입력: IX, C = 1/3/5/7. 파괴: AF, B, DE, H.
; 채널 3이면 C를 7에서 5로 바꾼 채 돌아간다. snd_write_tone_gated와 달리 되돌리지 않는다.
snd_write_volume_gated:
        ld   a,(g_snd_ch3_id)           ; 987E  E = 재생 중인 효과음 번호 (0 = 없음)
        ld   e,a                        ; 9881
        ld   a,c                        ; 9882
        cp   005h                       ; 9883  5 = 음악 채널 2
        jp   c,snd_write_volume         ; 9885  채널 0, 1은 그대로 출력
        jp   nz,b14_L_9891              ; 9888  7 = 효과음 채널
        ld   a,e                        ; 988B
        or   a                          ; 988C
        ret  nz                         ; 988D  효과음 중이면 음악 채널 2는 출력하지 않음
        jp   snd_write_volume           ; 988E

; 효과음 채널: C를 5로 바꾸고 아래 snd_write_volume으로 이어진다.
b14_L_9891:
        ld   a,e                        ; 9891
        or   a                          ; 9892
        ret  z                          ; 9893  효과음이 없으면 쓰지 않음
        dec  c                          ; 9894  채널 구분 7 → 5: PSG C. 되돌리지 않음
        dec  c                          ; 9895

; ---- snd_write_volume   9896h  (파일 1D896h)
; 믹서와 음량 레지스터를 쓴다. 페이드아웃 감쇠와 하드웨어 포락선을 처리한다.
; 입력: IX, C = 1/3/5. 파괴: AF, B, DE, H.
; 페이드 중 음량 - 감쇠가 음수면 0을 쓰지 않고 그냥 돌아가므로, 음량 레지스터에 이전 값이 남는다.
snd_write_volume:
        call snd_set_mixer              ; 9896  믹서 비트를 먼저 반영
        ld   a,c                        ; 9899
        rrca                            ; 989A  C = 1/3/5를 80h/81h/82h로 바꿈
        add  a,088h                     ; 989B  D = 8/9/10: 음량 레지스터 번호
        ld   d,a                        ; 989D
        ld   h,(ix+017h)                ; 989E  H = +17h 출력할 음량
        ld   a,(ix+00eh)                ; 98A1  +0Eh 모드
        or   a                          ; 98A4
        jr   z,b14_L_98B8               ; 98A5  원시 모드(효과음)는 페이드의 영향을 받지 않음
        ld   a,(g_snd_fade_atten)       ; 98A7  페이드아웃 감쇠량
        or   a                          ; 98AA
        jp   z,b14_L_98B8               ; 98AB  0이면 그대로
        ld   e,a                        ; 98AE
        ld   a,h                        ; 98AF
        sub  e                          ; 98B0  음량 - 감쇠량
        ret  m                          ; 98B1  음수면 쓰지 않음
        bit  3,(ix+005h)                ; 98B2  +05h bit3 = 하드웨어 포락선
        ret  nz                         ; 98B6  포락선이면 페이드 중에는 쓰지 않음
        ld   h,a                        ; 98B7  줄인 음량

; 하드웨어 포락선이면 음량 대신 R13에 모양을 쓰고, 음량 레지스터는 포락선 모드(10h)로 둔다.
b14_L_98B8:
        ld   a,(ix+005h)                ; 98B8
        bit  3,a                        ; 98BB  bit3 = 하드웨어 포락선
        jp   z,b14_L_98CC               ; 98BD  아니면 음량을 그대로 씀
        bit  2,a                        ; 98C0  bit2 = 진행 중인 포락선을 유지
        ret  nz                         ; 98C2  R13에 쓰면 포락선이 처음부터 다시 시작되므로 쓰지 않음
        ld   e,h                        ; 98C3  음량 자리의 값이 포락선 모양
        ld   a,00dh                     ; 98C4  PSG R13 = 포락선 모양 (쓰는 순간 시작)
        call WRTPSG                     ; 98C6  포락선 시작
        ld   a,010h                     ; 98C9  음량 레지스터 bit4 = 포락선이 음량을 정함
        ld   h,a                        ; 98CB
b14_L_98CC:
        ld   a,d                        ; 98CC  R8/R9/R10 = 음량
        ld   e,h                        ; 98CD
        jp   WRTPSG                     ; 98CE  음량 레지스터 출력

; ---- snd_copy_music_state   98D1h  (파일 1D8D1h)
; 음악 채널 0-2의 구조체(60h바이트)를 복사하고 되살리기 요청을 지운다. 보관과 되살리기에 함께 쓴다.
; 입력: HL = 원본, DE = 대상, A = 보존할 값. 출력: C = 들어올 때의 A, A = 0, B = 0. 파괴: DE, HL, F.
; 부르는 곳: snd_request(보관), snd_tick(되살리기).
snd_copy_music_state:
        ld   bc,00060h                  ; 98D1  구조체 20h바이트 x 3채널
        ldir                            ; 98D4  HL에서 DE로 복사
        ld   c,a                        ; 98D6  사운드 번호를 C로 되돌림
        xor  a                          ; 98D7
        ld   (g_snd_resume_req),a       ; 98D8  되살리기 요청을 지움
        ret                             ; 98DB

; ---- snd_cmd_FE   98DCh  (파일 1D8DCh)
; 시퀀스의 FEh 명령. FE 00 = 음악/원시 모드 전환, FE FF 하위 상위 = 서브루틴 호출, FE n 하위 상위 = 구간 반복.
; 반복은 구간을 모두 n번 재생한다. n = 82h-FEh면 카운터가 늘지 않아 끝없이 반복한다(데이터에는 FEh만 있음).
; 입력: HL = FEh의 위치, IX, C. 반복 카운터(+0Bh)는 채널에 하나뿐이라 반복을 겹칠 수 없다.
snd_cmd_FE:
        inc  hl                         ; 98DC  두 번째 바이트 n
        ld   a,(hl)                     ; 98DD
        or   a                          ; 98DE
        jr   z,b14_L_990E               ; 98DF  00h: 모드 전환
        inc  a                          ; 98E1  FFh면 0이 됨
        jr   z,b14_L_9920               ; 98E2  FFh: 서브루틴 호출
        ld   a,(ix+00bh)                ; 98E4  +0Bh 끝낸 반복 횟수
        inc  a                          ; 98E7
        cp   (hl)                       ; 98E8  이번까지의 횟수 - n
        jr   z,b14_L_98FF               ; 98E9  n번을 다 돌았으면 다음 명령으로
        jp   m,b14_L_98EF               ; 98EB  음수(아직 부족)면 늘린 값을 저장
        dec  a                          ; 98EE  양수(n이 82h 이상): 카운터를 늘리지 않아 무한 반복
b14_L_98EF:
        ld   (ix+00bh),a                ; 98EF  반복 카운터 저장
        inc  hl                         ; 98F2
        ld   a,(hl)                     ; 98F3
        ld   (ix+003h),a                ; 98F4  읽기 위치 = 구간의 처음 (하위)
        inc  hl                         ; 98F7
        ld   a,(hl)                     ; 98F8
        ld   (ix+004h),a                ; 98F9  읽기 위치 상위
        jp   b14_L_9908                 ; 98FC  구간의 처음부터 다시 읽음

; 반복 끝: 주소 2바이트를 건너뛰고 카운터를 지운다.
b14_L_98FF:
        inc  hl                         ; 98FF  주소 바이트를 건너뜀
        inc  hl                         ; 9900
        xor  a                          ; 9901
        ld   (ix+00bh),a                ; 9902  다음 반복 명령을 위해 카운터 = 0
b14_L_9905:
        call snd_set_ptr                ; 9905  다음 읽기 위치 = HL+1
b14_L_9908:
        inc  (ix+000h)                  ; 9908  남은 틱 0 → 1: 아래에서 다시 0이 되어 바로 읽음
        jp   snd_channel_step           ; 990B  같은 틱에 다음 명령을 이어서 읽음

; FE 00: +0Eh를 0과 1 사이에서 바꾼다. 모든 채널이 음악 모드로 시작하므로 효과음은 이 명령으로 시작한다.
b14_L_990E:
        ld   a,(ix+00eh)                ; 990E  +0Eh 모드
        or   a                          ; 9911
        jr   z,b14_L_991A               ; 9912
        dec  (ix+00eh)                  ; 9914  음악(1) → 원시(0)
        jp   b14_L_9905                 ; 9917  다음 명령으로
b14_L_991A:
        inc  (ix+00eh)                  ; 991A  원시(0) → 음악(1)
        jp   b14_L_9905                 ; 991D  다음 명령으로

; FE FF 하위 상위: 서브루틴을 호출한다. 복귀 주소는 하나만 기억하므로 겹쳐 부를 수 없다.
b14_L_9920:
        inc  hl                         ; 9920
        ld   e,(hl)                     ; 9921  DE = 서브루틴 주소
        ld   (ix+003h),e                ; 9922  +03h/+04h 읽기 위치
        inc  hl                         ; 9925
        ld   d,(hl)                     ; 9926
        ld   (ix+004h),d                ; 9927
        inc  hl                         ; 992A
        ld   (ix+018h),l                ; 992B  +18h/+19h 복귀 주소 = 명령 다음 위치
        ld   (ix+019h),h                ; 992E  복귀 주소 상위. 0이 아니면 서브루틴 안
        ex   de,hl                      ; 9931
        jp   b14_L_9509                 ; 9932  첫 바이트의 FEh/FFh 검사 없이 바로 해석

; ---- snd_set_ptr   9935h  (파일 1D935h)
; 다음 읽기 위치를 HL+1로 저장한다. 입력: HL = 마지막으로 읽은 바이트, IX. 출력: HL+1. A와 플래그는 보존된다.
snd_set_ptr:
        inc  hl                         ; 9935
        ld   (ix+003h),l                ; 9936  +03h/+04h 시퀀스 읽기 위치
        ld   (ix+004h),h                ; 9939
        ret                             ; 993C

; ---- snd_set_mixer   993Dh  (파일 1D93Dh)
; 채널의 톤과 노이즈 켜짐 비트를 믹서 값에 반영하고 PSG R7에 쓴다. 끝나면 아래 snd_write_mixer로 이어진다.
; 입력: IX, C = 1/3/5. 파괴: AF, B, DE. PSG 믹서는 비트가 0일 때 켜짐이다.
snd_set_mixer:
        ld   a,(g_snd_mixer)            ; 993D
        ld   e,a                        ; 9940  E = 지금 믹서 값
        ld   a,(ix+005h)                ; 9941
        and  003h                       ; 9944  bit0 = 노이즈, bit1 = 톤
        ld   d,a                        ; 9946  D = 이 채널의 켜짐 비트
        ld   a,c                        ; 9947
        cp   001h                       ; 9948  C = 1/3/5 → 채널 비트 1/2/4
        jr   z,b14_L_994D               ; 994A  1은 그대로
        dec  a                          ; 994C  채널 1, 2: 3 → 2, 5 → 4
b14_L_994D:
        ld   b,a                        ; 994D  B = 채널 비트. R7의 톤 비트 자리와 같음
        bit  1,d                        ; 994E  +05h bit1 = 톤
        call z,snd_mixer_set_bits       ; 9950  톤이 꺼짐: 비트를 1로
        bit  1,d                        ; 9953
        call nz,snd_mixer_clear_bits    ; 9955  톤이 켜짐: 비트를 0으로
        ld   a,b                        ; 9958
        rlca                            ; 9959  톤 비트 << 3 = 노이즈 비트 자리
        rlca                            ; 995A
        rlca                            ; 995B
        bit  0,d                        ; 995C  +05h bit0 = 노이즈
        call z,snd_mixer_set_bits       ; 995E  노이즈가 꺼짐: 비트를 1로
        bit  0,d                        ; 9961
        call nz,snd_mixer_clear_bits    ; 9963  노이즈가 켜짐: 비트를 0으로. A = 새 믹서 값

; ---- snd_write_mixer   9966h  (파일 1D966h)
; 믹서 값을 저장하고 PSG R7에 쓴다. 입력: A = 믹서 값. 파괴: AF, E. 부르는 곳: snd_tick, snd_set_mixer(이어짐).
snd_write_mixer:
        ld   (g_snd_mixer),a            ; 9966  읽을 수 있게 RAM에도 보관
        ld   e,a                        ; 9969
        ld   a,007h                     ; 996A  PSG R7 = 믹서
        jp   WRTPSG                     ; 996C  믹서 출력

; ---- snd_mixer_clear_bits   996Fh  (파일 1D96Fh)
; E에서 A의 비트를 지운다(E = E AND NOT A). 결과는 A에도 남는다. snd_set_mixer의 보조 루틴.
snd_mixer_clear_bits:
        cpl                             ; 996F  지울 비트만 0인 마스크
        and  e                          ; 9970
        ld   e,a                        ; 9971
        ret                             ; 9972

; ---- snd_mixer_set_bits   9973h  (파일 1D973h)
; E에 A의 비트를 켠다(E = E OR A). 결과는 A에도 남는다. 9974h의 ld e,a, ret으로 이어진다. snd_set_mixer의 보조 루틴.
snd_mixer_set_bits:
        or   e                          ; 9973  믹서에서 1 = 끔

; ---- snd_rhythm_set_ptr_base   9974h  (파일 1D974h)
; snd_mixer_set_bits의 끝 두 명령이다. 이 주소를 리듬 세트 표의 기준으로도 쓴다.
; 세트 번호가 1부터라서 9974h + 세트*2가 바로 뒤 tbl_rhythm_set_ptr의 항목이 된다. 세트 0의 항목은 없다.
snd_rhythm_set_ptr_base:
        ld   e,a                        ; 9974  코드이면서 리듬 세트 표의 기준 주소
        ret                             ; 9975

; ---- tbl_rhythm_set_ptr   9976h-997Fh  (파일 1D976h, 10바이트)
; 리듬 세트 표의 주소. 색인 = 세트 번호(1-5, 기준 9974h), 한 항목 2바이트.
; 찾는 순서: 세트 → 타악 번호 → 원시 단계 목록. 읽는 곳: 974Fh.
tbl_rhythm_set_ptr:
        dw tbl_rhythm_set_1             ; 9976  리듬 세트 1
        dw tbl_rhythm_set_2             ; 9978  리듬 세트 2
        dw tbl_rhythm_set_3             ; 997A  리듬 세트 3
        dw tbl_rhythm_set_4             ; 997C  리듬 세트 4
        dw tbl_rhythm_set_5             ; 997E  리듬 세트 5

; ---- tbl_rhythm_set_1   9980h-9997h  (파일 1D980h, 24바이트)
; 리듬 세트 1의 타악 표. 색인 = 타악 번호(음표의 상위 4비트, 0-11), 한 항목 2바이트 = 단계 목록의 주소.
; 읽는 곳: 976Fh.
tbl_rhythm_set_1:
        dw snd_rhythm_1_00              ; 9980  타악 0
        dw snd_rhythm_1_01              ; 9982  타악 1
        dw snd_rhythm_1_02              ; 9984  타악 2
        dw snd_rhythm_1_03              ; 9986  타악 3
        dw snd_rhythm_1_04              ; 9988  타악 4
        dw snd_rhythm_1_04              ; 998A  타악 5
        dw snd_rhythm_1_04              ; 998C  타악 6
        dw snd_rhythm_1_07              ; 998E  타악 7
        dw snd_rhythm_1_08              ; 9990  타악 8
        dw snd_rhythm_1_09              ; 9992  타악 9
        dw snd_rhythm_1_10              ; 9994  타악 10
        dw snd_rhythm_1_11              ; 9996  타악 11

; ---- snd_rhythm_1_00   9998h-9A8Bh  (파일 1D998h, 244바이트)
; 리듬 세트 1의 단계 목록. 형식은 snd_parse_raw와 같고 FFh로 끝난다. 한 줄이 단계 하나다.
; 여기는 타악 0.
snd_rhythm_1_00:
        db 21h,01h,10h,0A0h,0FFh        ; 9998  노이즈, 1틱, 노이즈 주기 0, 음량 10 / 끝

; 리듬 세트 1 타악 1
snd_rhythm_1_01:
        db 23h,01h,10h,0BAh,00h         ; 999D  톤+노이즈, 1틱, 노이즈 주기 0, 음량 11, 톤 주기 2560
        db 21h,04h,10h,90h              ; 99A2  노이즈, 4틱, 노이즈 주기 0, 음량 9
        db 80h                          ; 99A6  음량 8
        db 70h                          ; 99A7  음량 7
        db 60h,0FFh                     ; 99A8  음량 6 / 끝

; 리듬 세트 1 타악 2
snd_rhythm_1_02:
        db 21h,01h,15h,0A0h             ; 99AA  노이즈, 1틱, 노이즈 주기 10, 음량 10
        db 22h,01h,0A2h,00h             ; 99AE  톤, 1틱, 음량 10, 톤 주기 512
        db 21h,02h,18h,60h              ; 99B2  노이즈, 2틱, 노이즈 주기 16, 음량 6
        db 50h                          ; 99B6  음량 5
        db 21h,01h,13h,50h,0FFh         ; 99B7  노이즈, 1틱, 노이즈 주기 6, 음량 5 / 끝

; 리듬 세트 1 타악 3
snd_rhythm_1_03:
        db 23h,01h,13h,0B1h,0A0h        ; 99BC  톤+노이즈, 1틱, 노이즈 주기 6, 음량 11, 톤 주기 416
        db 22h,01h,0B2h,00h             ; 99C1  톤, 1틱, 음량 11, 톤 주기 512
        db 82h,70h                      ; 99C5  음량 8, 톤 주기 624
        db 63h,30h,0FFh                 ; 99C7  음량 6, 톤 주기 816 / 끝

; 리듬 세트 1 타악 4, 5, 6
snd_rhythm_1_04:
        db 0FFh                         ; 99CA  끝

; 리듬 세트 1 타악 7
snd_rhythm_1_07:
        db 22h,01h,0A1h,0A0h            ; 99CB  톤, 1틱, 음량 10, 톤 주기 416
        db 91h,0AAh                     ; 99CF  음량 9, 톤 주기 426
        db 91h,0B5h                     ; 99D1  음량 9, 톤 주기 437
        db 81h,0C0h                     ; 99D3  음량 8, 톤 주기 448
        db 81h,0CAh                     ; 99D5  음량 8, 톤 주기 458
        db 81h,0D5h                     ; 99D7  음량 8, 톤 주기 469
        db 71h,0E0h                     ; 99D9  음량 7, 톤 주기 480
        db 71h,0EAh                     ; 99DB  음량 7, 톤 주기 490
        db 71h,0F5h                     ; 99DD  음량 7, 톤 주기 501
        db 72h,00h                      ; 99DF  음량 7, 톤 주기 512
        db 62h,0Ah                      ; 99E1  음량 6, 톤 주기 522
        db 62h,15h                      ; 99E3  음량 6, 톤 주기 533
        db 62h,20h                      ; 99E5  음량 6, 톤 주기 544
        db 62h,2Ah                      ; 99E7  음량 6, 톤 주기 554
        db 62h,35h                      ; 99E9  음량 6, 톤 주기 565
        db 62h,40h                      ; 99EB  음량 6, 톤 주기 576
        db 52h,4Ah                      ; 99ED  음량 5, 톤 주기 586
        db 52h,55h                      ; 99EF  음량 5, 톤 주기 597
        db 42h,60h,0FFh                 ; 99F1  음량 4, 톤 주기 608 / 끝

; 리듬 세트 1 타악 8
snd_rhythm_1_08:
        db 22h,01h,0B2h,00h             ; 99F4  톤, 1틱, 음량 11, 톤 주기 512
        db 0A2h,0Ah                     ; 99F8  음량 10, 톤 주기 522
        db 0A2h,15h                     ; 99FA  음량 10, 톤 주기 533
        db 92h,20h                      ; 99FC  음량 9, 톤 주기 544
        db 92h,2Ah                      ; 99FE  음량 9, 톤 주기 554
        db 92h,35h                      ; 9A00  음량 9, 톤 주기 565
        db 82h,40h                      ; 9A02  음량 8, 톤 주기 576
        db 82h,4Ah                      ; 9A04  음량 8, 톤 주기 586
        db 82h,55h                      ; 9A06  음량 8, 톤 주기 597
        db 82h,60h                      ; 9A08  음량 8, 톤 주기 608
        db 72h,6Ah                      ; 9A0A  음량 7, 톤 주기 618
        db 72h,75h                      ; 9A0C  음량 7, 톤 주기 629
        db 72h,80h                      ; 9A0E  음량 7, 톤 주기 640
        db 72h,8Ah                      ; 9A10  음량 7, 톤 주기 650
        db 72h,95h                      ; 9A12  음량 7, 톤 주기 661
        db 62h,0A0h                     ; 9A14  음량 6, 톤 주기 672
        db 62h,0AAh                     ; 9A16  음량 6, 톤 주기 682
        db 62h,0B5h                     ; 9A18  음량 6, 톤 주기 693
        db 62h,0C0h                     ; 9A1A  음량 6, 톤 주기 704
        db 52h,0CAh                     ; 9A1C  음량 5, 톤 주기 714
        db 52h,0D5h                     ; 9A1E  음량 5, 톤 주기 725
        db 42h,0E0h,0FFh                ; 9A20  음량 4, 톤 주기 736 / 끝

; 리듬 세트 1 타악 9
snd_rhythm_1_09:
        db 22h,01h,0C3h,00h             ; 9A23  톤, 1틱, 음량 12, 톤 주기 768
        db 0B3h,0Ah                     ; 9A27  음량 11, 톤 주기 778
        db 0B3h,15h                     ; 9A29  음량 11, 톤 주기 789
        db 0A3h,20h                     ; 9A2B  음량 10, 톤 주기 800
        db 0A3h,2Ah                     ; 9A2D  음량 10, 톤 주기 810
        db 0A3h,35h                     ; 9A2F  음량 10, 톤 주기 821
        db 93h,40h                      ; 9A31  음량 9, 톤 주기 832
        db 93h,4Ah                      ; 9A33  음량 9, 톤 주기 842
        db 93h,55h                      ; 9A35  음량 9, 톤 주기 853
        db 93h,60h                      ; 9A37  음량 9, 톤 주기 864
        db 83h,6Ah                      ; 9A39  음량 8, 톤 주기 874
        db 83h,75h                      ; 9A3B  음량 8, 톤 주기 885
        db 83h,80h                      ; 9A3D  음량 8, 톤 주기 896
        db 83h,8Ah                      ; 9A3F  음량 8, 톤 주기 906
        db 83h,95h                      ; 9A41  음량 8, 톤 주기 917
        db 73h,0A0h                     ; 9A43  음량 7, 톤 주기 928
        db 73h,0AAh                     ; 9A45  음량 7, 톤 주기 938
        db 73h,0B5h                     ; 9A47  음량 7, 톤 주기 949
        db 63h,0C0h                     ; 9A49  음량 6, 톤 주기 960
        db 63h,0CAh                     ; 9A4B  음량 6, 톤 주기 970
        db 53h,0D5h                     ; 9A4D  음량 5, 톤 주기 981
        db 43h,0E0h,0FFh                ; 9A4F  음량 4, 톤 주기 992 / 끝

; 리듬 세트 1 타악 10
snd_rhythm_1_10:
        db 22h,01h,0D4h,00h             ; 9A52  톤, 1틱, 음량 13, 톤 주기 1024
        db 0C4h,15h                     ; 9A56  음량 12, 톤 주기 1045
        db 0B4h,30h                     ; 9A58  음량 11, 톤 주기 1072
        db 0B4h,45h                     ; 9A5A  음량 11, 톤 주기 1093
        db 0A4h,60h                     ; 9A5C  음량 10, 톤 주기 1120
        db 0A4h,75h                     ; 9A5E  음량 10, 톤 주기 1141
        db 0A4h,90h                     ; 9A60  음량 10, 톤 주기 1168
        db 94h,0B0h                     ; 9A62  음량 9, 톤 주기 1200
        db 94h,0D0h                     ; 9A64  음량 9, 톤 주기 1232
        db 94h,0F0h                     ; 9A66  음량 9, 톤 주기 1264
        db 95h,10h                      ; 9A68  음량 9, 톤 주기 1296
        db 85h,30h                      ; 9A6A  음량 8, 톤 주기 1328
        db 85h,50h                      ; 9A6C  음량 8, 톤 주기 1360
        db 84h,70h                      ; 9A6E  음량 8, 톤 주기 1136
        db 84h,90h                      ; 9A70  음량 8, 톤 주기 1168
        db 84h,0B0h                     ; 9A72  음량 8, 톤 주기 1200
        db 74h,0D0h                     ; 9A74  음량 7, 톤 주기 1232
        db 74h,0F0h                     ; 9A76  음량 7, 톤 주기 1264
        db 65h,10h                      ; 9A78  음량 6, 톤 주기 1296
        db 55h,30h,0FFh                 ; 9A7A  음량 5, 톤 주기 1328 / 끝

; 리듬 세트 1 타악 11
snd_rhythm_1_11:
        db 2Ah,01h,03h,00h,93h,0D0h     ; 9A7D  톤, 1틱, 하드웨어 포락선 주기 0300h, 음량 9, 톤 주기 976
        db 2Eh,01h,96h,00h              ; 9A83  톤, 1틱, 음량 9, 톤 주기 1536
        db 97h,00h                      ; 9A87  음량 9, 톤 주기 1792
        db 98h,00h,0FFh                 ; 9A89  음량 9, 톤 주기 2048 / 끝

; ---- tbl_rhythm_set_2   9A8Ch-9AA3h  (파일 1DA8Ch, 24바이트)
; 리듬 세트 2의 타악 표. 형식은 tbl_rhythm_set_1과 같다.
tbl_rhythm_set_2:
        dw snd_rhythm_2_00              ; 9A8C  타악 0
        dw snd_rhythm_2_01              ; 9A8E  타악 1
        dw snd_rhythm_2_01              ; 9A90  타악 2
        dw snd_rhythm_2_03              ; 9A92  타악 3
        dw snd_rhythm_2_04              ; 9A94  타악 4
        dw snd_rhythm_2_05              ; 9A96  타악 5
        dw snd_rhythm_2_06              ; 9A98  타악 6
        dw snd_rhythm_2_07              ; 9A9A  타악 7
        dw snd_rhythm_2_08              ; 9A9C  타악 8
        dw snd_rhythm_2_09              ; 9A9E  타악 9
        dw snd_rhythm_2_10              ; 9AA0  타악 10
        dw snd_rhythm_2_11              ; 9AA2  타악 11

; ---- snd_rhythm_2_00   9AA4h-9B10h  (파일 1DAA4h, 109바이트)
; 리듬 세트 2의 단계 목록. 형식은 snd_parse_raw와 같고 FFh로 끝난다. FFh 하나뿐인 목록은 빈 타악이다.
; 여기는 타악 0.
snd_rhythm_2_00:
        db 22h,03h,80h,36h              ; 9AA4  톤, 3틱, 음량 8, 톤 주기 54
        db 70h,36h                      ; 9AA8  음량 7, 톤 주기 54
        db 60h,36h                      ; 9AAA  음량 6, 톤 주기 54
        db 50h,36h                      ; 9AAC  음량 5, 톤 주기 54
        db 40h,36h                      ; 9AAE  음량 4, 톤 주기 54
        db 30h,36h,0FFh                 ; 9AB0  음량 3, 톤 주기 54 / 끝

; 리듬 세트 2 타악 1, 2
snd_rhythm_2_01:
        db 0FFh                         ; 9AB3  끝

; 리듬 세트 2 타악 3
snd_rhythm_2_03:
        db 22h,03h,80h,2Dh              ; 9AB4  톤, 3틱, 음량 8, 톤 주기 45
        db 70h,2Dh                      ; 9AB8  음량 7, 톤 주기 45
        db 60h,2Dh                      ; 9ABA  음량 6, 톤 주기 45
        db 50h,2Dh                      ; 9ABC  음량 5, 톤 주기 45
        db 40h,2Dh                      ; 9ABE  음량 4, 톤 주기 45
        db 30h,2Dh,0FFh                 ; 9AC0  음량 3, 톤 주기 45 / 끝

; 리듬 세트 2 타악 4
snd_rhythm_2_04:
        db 0FFh                         ; 9AC3  끝

; 리듬 세트 2 타악 5
snd_rhythm_2_05:
        db 22h,03h,80h,28h              ; 9AC4  톤, 3틱, 음량 8, 톤 주기 40
        db 70h,28h                      ; 9AC8  음량 7, 톤 주기 40
        db 60h,28h                      ; 9ACA  음량 6, 톤 주기 40
        db 50h,28h                      ; 9ACC  음량 5, 톤 주기 40
        db 40h,28h                      ; 9ACE  음량 4, 톤 주기 40
        db 30h,28h,0FFh                 ; 9AD0  음량 3, 톤 주기 40 / 끝

; 리듬 세트 2 타악 6
snd_rhythm_2_06:
        db 0FFh                         ; 9AD3  끝

; 리듬 세트 2 타악 7
snd_rhythm_2_07:
        db 22h,03h,80h,24h              ; 9AD4  톤, 3틱, 음량 8, 톤 주기 36
        db 70h,24h                      ; 9AD8  음량 7, 톤 주기 36
        db 60h,24h                      ; 9ADA  음량 6, 톤 주기 36
        db 50h,24h                      ; 9ADC  음량 5, 톤 주기 36
        db 40h,24h                      ; 9ADE  음량 4, 톤 주기 36
        db 30h,24h,0FFh                 ; 9AE0  음량 3, 톤 주기 36 / 끝

; 리듬 세트 2 타악 8
snd_rhythm_2_08:
        db 22h,03h,80h,22h              ; 9AE3  톤, 3틱, 음량 8, 톤 주기 34
        db 70h,22h                      ; 9AE7  음량 7, 톤 주기 34
        db 60h,22h                      ; 9AE9  음량 6, 톤 주기 34
        db 50h,22h                      ; 9AEB  음량 5, 톤 주기 34
        db 40h,22h                      ; 9AED  음량 4, 톤 주기 34
        db 30h,22h,0FFh                 ; 9AEF  음량 3, 톤 주기 34 / 끝

; 리듬 세트 2 타악 9
snd_rhythm_2_09:
        db 22h,03h,80h,20h              ; 9AF2  톤, 3틱, 음량 8, 톤 주기 32
        db 70h,20h                      ; 9AF6  음량 7, 톤 주기 32
        db 60h,20h                      ; 9AF8  음량 6, 톤 주기 32
        db 50h,20h                      ; 9AFA  음량 5, 톤 주기 32
        db 40h,20h                      ; 9AFC  음량 4, 톤 주기 32
        db 30h,20h,0FFh                 ; 9AFE  음량 3, 톤 주기 32 / 끝

; 리듬 세트 2 타악 10
snd_rhythm_2_10:
        db 22h,03h,80h,1Eh              ; 9B01  톤, 3틱, 음량 8, 톤 주기 30
        db 70h,1Eh                      ; 9B05  음량 7, 톤 주기 30
        db 60h,1Eh                      ; 9B07  음량 6, 톤 주기 30
        db 50h,1Eh                      ; 9B09  음량 5, 톤 주기 30
        db 40h,1Eh                      ; 9B0B  음량 4, 톤 주기 30
        db 30h,1Eh,0FFh                 ; 9B0D  음량 3, 톤 주기 30 / 끝

; 리듬 세트 2 타악 11
snd_rhythm_2_11:
        db 0FFh                         ; 9B10  끝

; ---- tbl_rhythm_set_3   9B11h-9B28h  (파일 1DB11h, 24바이트)
; 리듬 세트 3의 타악 표. 형식은 tbl_rhythm_set_1과 같다.
tbl_rhythm_set_3:
        dw snd_rhythm_3_00              ; 9B11  타악 0
        dw snd_rhythm_3_01              ; 9B13  타악 1
        dw snd_rhythm_3_01              ; 9B15  타악 2
        dw snd_rhythm_3_03              ; 9B17  타악 3
        dw snd_rhythm_3_04              ; 9B19  타악 4
        dw snd_rhythm_3_05              ; 9B1B  타악 5
        dw snd_rhythm_3_06              ; 9B1D  타악 6
        dw snd_rhythm_3_07              ; 9B1F  타악 7
        dw snd_rhythm_3_08              ; 9B21  타악 8
        dw snd_rhythm_3_09              ; 9B23  타악 9
        dw snd_rhythm_3_10              ; 9B25  타악 10
        dw snd_rhythm_3_11              ; 9B27  타악 11

; ---- snd_rhythm_3_00   9B29h-9B76h  (파일 1DB29h, 78바이트)
; 리듬 세트 3의 단계 목록. 형식은 snd_parse_raw와 같고 FFh로 끝난다.
; 여기는 타악 0.
snd_rhythm_3_00:
        db 22h,03h,80h,1Bh              ; 9B29  톤, 3틱, 음량 8, 톤 주기 27
        db 70h,1Bh                      ; 9B2D  음량 7, 톤 주기 27
        db 60h,1Bh                      ; 9B2F  음량 6, 톤 주기 27
        db 50h,1Bh                      ; 9B31  음량 5, 톤 주기 27
        db 40h,1Bh                      ; 9B33  음량 4, 톤 주기 27
        db 30h,1Bh,0FFh                 ; 9B35  음량 3, 톤 주기 27 / 끝

; 리듬 세트 3 타악 1, 2
snd_rhythm_3_01:
        db 0FFh                         ; 9B38  끝

; 리듬 세트 3 타악 3
snd_rhythm_3_03:
        db 22h,03h,80h,5Ah              ; 9B39  톤, 3틱, 음량 8, 톤 주기 90
        db 70h,5Ah                      ; 9B3D  음량 7, 톤 주기 90
        db 60h,5Ah                      ; 9B3F  음량 6, 톤 주기 90
        db 50h,5Ah                      ; 9B41  음량 5, 톤 주기 90
        db 40h,5Ah                      ; 9B43  음량 4, 톤 주기 90
        db 30h,5Ah,0FFh                 ; 9B45  음량 3, 톤 주기 90 / 끝

; 리듬 세트 3 타악 4
snd_rhythm_3_04:
        db 0FFh                         ; 9B48  끝

; 리듬 세트 3 타악 5
snd_rhythm_3_05:
        db 22h,03h,80h,50h              ; 9B49  톤, 3틱, 음량 8, 톤 주기 80
        db 70h,50h                      ; 9B4D  음량 7, 톤 주기 80
        db 60h,50h                      ; 9B4F  음량 6, 톤 주기 80
        db 50h,50h                      ; 9B51  음량 5, 톤 주기 80
        db 40h,50h                      ; 9B53  음량 4, 톤 주기 80
        db 30h,50h,0FFh                 ; 9B55  음량 3, 톤 주기 80 / 끝

; 리듬 세트 3 타악 6
snd_rhythm_3_06:
        db 0FFh                         ; 9B58  끝

; 리듬 세트 3 타악 7
snd_rhythm_3_07:
        db 22h,03h,80h,47h              ; 9B59  톤, 3틱, 음량 8, 톤 주기 71
        db 70h,47h                      ; 9B5D  음량 7, 톤 주기 71
        db 60h,47h                      ; 9B5F  음량 6, 톤 주기 71
        db 50h,47h                      ; 9B61  음량 5, 톤 주기 71
        db 40h,47h                      ; 9B63  음량 4, 톤 주기 71
        db 30h,47h,0FFh                 ; 9B65  음량 3, 톤 주기 71 / 끝

; 리듬 세트 3 타악 8
snd_rhythm_3_08:
        db 22h,03h,80h,43h              ; 9B68  톤, 3틱, 음량 8, 톤 주기 67
        db 70h,43h                      ; 9B6C  음량 7, 톤 주기 67
        db 60h,43h                      ; 9B6E  음량 6, 톤 주기 67
        db 50h,43h                      ; 9B70  음량 5, 톤 주기 67
        db 40h,43h                      ; 9B72  음량 4, 톤 주기 67
        db 30h,43h,0FFh                 ; 9B74  음량 3, 톤 주기 67 / 끝

; ---- 자료   9B77h-9B77h  (파일 1DB77h, 1바이트)
; 읽는 코드나 표를 찾지 못한 1바이트 (용도 미확인). 값 FFh는 빈 타악 목록과 같다.
        db 0FFh                         ; 9B77

; ---- snd_rhythm_3_09   9B78h-9B96h  (파일 1DB78h, 31바이트)
; 리듬 세트 3의 나머지 단계 목록(타악 9-11). 형식은 snd_parse_raw와 같다.
; 여기는 타악 9.
snd_rhythm_3_09:
        db 22h,03h,80h,40h              ; 9B78  톤, 3틱, 음량 8, 톤 주기 64
        db 70h,40h                      ; 9B7C  음량 7, 톤 주기 64
        db 60h,40h                      ; 9B7E  음량 6, 톤 주기 64
        db 50h,40h                      ; 9B80  음량 5, 톤 주기 64
        db 40h,40h                      ; 9B82  음량 4, 톤 주기 64
        db 30h,40h,0FFh                 ; 9B84  음량 3, 톤 주기 64 / 끝

; 리듬 세트 3 타악 10
snd_rhythm_3_10:
        db 22h,03h,80h,3Ch              ; 9B87  톤, 3틱, 음량 8, 톤 주기 60
        db 70h,3Ch                      ; 9B8B  음량 7, 톤 주기 60
        db 60h,3Ch                      ; 9B8D  음량 6, 톤 주기 60
        db 50h,3Ch                      ; 9B8F  음량 5, 톤 주기 60
        db 40h,3Ch                      ; 9B91  음량 4, 톤 주기 60
        db 30h,3Ch,0FFh                 ; 9B93  음량 3, 톤 주기 60 / 끝

; 리듬 세트 3 타악 11
snd_rhythm_3_11:
        db 0FFh                         ; 9B96  끝

; ---- tbl_rhythm_set_4   9B97h-9BAEh  (파일 1DB97h, 24바이트)
; 리듬 세트 4의 타악 표. 12개 항목이 모두 단계 목록이 아니라 다음 표(tbl_rhythm_set_5)의 주소를 가리킨다.
; 확인된 곡은 세트 1, 2, 3, 5만 고르므로 쓰이지 않는다. 고르면 주소 표를 단계로 잘못 읽게 된다.
tbl_rhythm_set_4:
        dw tbl_rhythm_set_5             ; 9B97  12개 항목이 모두 9BAFh
        dw tbl_rhythm_set_5             ; 9B99  타악 1
        dw tbl_rhythm_set_5             ; 9B9B  타악 2
        dw tbl_rhythm_set_5             ; 9B9D  타악 3
        dw tbl_rhythm_set_5             ; 9B9F  타악 4
        dw tbl_rhythm_set_5             ; 9BA1  타악 5
        dw tbl_rhythm_set_5             ; 9BA3  타악 6
        dw tbl_rhythm_set_5             ; 9BA5  타악 7
        dw tbl_rhythm_set_5             ; 9BA7  타악 8
        dw tbl_rhythm_set_5             ; 9BA9  타악 9
        dw tbl_rhythm_set_5             ; 9BAB  타악 10
        dw tbl_rhythm_set_5             ; 9BAD  타악 11

; ---- tbl_rhythm_set_5   9BAFh-9BC6h  (파일 1DBAFh, 24바이트)
; 리듬 세트 5의 타악 표와, 바로 뒤에 이어지는 단계 목록(9BC7h-9C48h). 표의 형식은 tbl_rhythm_set_1과 같다.
; 단계 목록의 형식은 snd_parse_raw와 같고 FFh로 끝난다. 세트 4의 표도 이 주소를 가리킨다.
; 9C47h(타악 10의 끝 표시 FFh)는 사운드 번호 표의 기준 주소 tbl_sound_id_ptr_base로도 쓰인다.
tbl_rhythm_set_5:
        dw snd_rhythm_5_00              ; 9BAF  타악 0
        dw snd_rhythm_5_01              ; 9BB1  타악 1
        dw snd_rhythm_5_02              ; 9BB3  타악 2
        dw snd_rhythm_5_03              ; 9BB5  타악 3
        dw snd_rhythm_5_04              ; 9BB7  타악 4
        dw snd_rhythm_5_04              ; 9BB9  타악 5
        dw snd_rhythm_5_04              ; 9BBB  타악 6
        dw snd_rhythm_5_07              ; 9BBD  타악 7
        dw snd_rhythm_5_08              ; 9BBF  타악 8
        dw snd_rhythm_5_09              ; 9BC1  타악 9
        dw snd_rhythm_5_10              ; 9BC3  타악 10
        dw snd_rhythm_5_11              ; 9BC5  타악 11

; 리듬 세트 5 타악 0
snd_rhythm_5_00:
        db 22h                          ; 9BC7  톤, 1틱, 음량 9, 톤 주기 17
        db 01h,90h                      ; 9BC8
        db 11h                          ; 9BCA
        db 80h,16h                      ; 9BCB  음량 8, 톤 주기 22
        db 22h,04h,80h,1Bh              ; 9BCD  톤, 4틱, 음량 8, 톤 주기 27
        db 70h,1Bh                      ; 9BD1  음량 7, 톤 주기 27
        db 60h,1Bh                      ; 9BD3  음량 6, 톤 주기 27
        db 50h,1Bh                      ; 9BD5  음량 5, 톤 주기 27
        db 40h,1Bh                      ; 9BD7  음량 4, 톤 주기 27
        db 30h,1Bh,0FFh                 ; 9BD9  음량 3, 톤 주기 27 / 끝

; 리듬 세트 5 타악 1
snd_rhythm_5_01:
        db 0FFh                         ; 9BDC  끝

; 리듬 세트 5 타악 2
snd_rhythm_5_02:
        db 22h,01h,90h,0Eh              ; 9BDD  톤, 1틱, 음량 9, 톤 주기 14
        db 80h,13h                      ; 9BE1  음량 8, 톤 주기 19
        db 22h,04h,80h,18h              ; 9BE3  톤, 4틱, 음량 8, 톤 주기 24
        db 70h,18h                      ; 9BE7  음량 7, 톤 주기 24
        db 60h,18h                      ; 9BE9  음량 6, 톤 주기 24
        db 50h,18h                      ; 9BEB  음량 5, 톤 주기 24
        db 40h,18h                      ; 9BED  음량 4, 톤 주기 24
        db 30h,18h,0FFh                 ; 9BEF  음량 3, 톤 주기 24 / 끝

; 리듬 세트 5 타악 3
snd_rhythm_5_03:
        db 22h,01h,0A0h,50h             ; 9BF2  톤, 1틱, 음량 10, 톤 주기 80
        db 90h,55h                      ; 9BF6  음량 9, 톤 주기 85
        db 22h,04h,80h,5Ah              ; 9BF8  톤, 4틱, 음량 8, 톤 주기 90
        db 70h,5Ah                      ; 9BFC  음량 7, 톤 주기 90
        db 60h,5Ah                      ; 9BFE  음량 6, 톤 주기 90
        db 50h,5Ah                      ; 9C00  음량 5, 톤 주기 90
        db 40h,5Ah                      ; 9C02  음량 4, 톤 주기 90
        db 30h,5Ah,0FFh                 ; 9C04  음량 3, 톤 주기 90 / 끝

; 리듬 세트 5 타악 4, 5, 6
snd_rhythm_5_04:
        db 0FFh                         ; 9C07  끝

; 리듬 세트 5 타악 7
snd_rhythm_5_07:
        db 22h,01h,0A0h,3Dh             ; 9C08  톤, 1틱, 음량 10, 톤 주기 61
        db 90h,42h                      ; 9C0C  음량 9, 톤 주기 66
        db 22h,04h,80h,47h              ; 9C0E  톤, 4틱, 음량 8, 톤 주기 71
        db 70h,47h                      ; 9C12  음량 7, 톤 주기 71
        db 60h,47h                      ; 9C14  음량 6, 톤 주기 71
        db 50h,47h                      ; 9C16  음량 5, 톤 주기 71
        db 40h,47h                      ; 9C18  음량 4, 톤 주기 71
        db 30h,47h,0FFh                 ; 9C1A  음량 3, 톤 주기 71 / 끝

; 리듬 세트 5 타악 8
snd_rhythm_5_08:
        db 0FFh                         ; 9C1D  끝

; 리듬 세트 5 타악 9
snd_rhythm_5_09:
        db 22h,01h,0A0h,36h             ; 9C1E  톤, 1틱, 음량 10, 톤 주기 54
        db 90h,3Bh                      ; 9C22  음량 9, 톤 주기 59
        db 22h,04h,80h,40h              ; 9C24  톤, 4틱, 음량 8, 톤 주기 64
        db 70h,40h                      ; 9C28  음량 7, 톤 주기 64
        db 60h,40h                      ; 9C2A  음량 6, 톤 주기 64
        db 50h,40h                      ; 9C2C  음량 5, 톤 주기 64
        db 40h,40h                      ; 9C2E  음량 4, 톤 주기 64
        db 30h,40h,0FFh                 ; 9C30  음량 3, 톤 주기 64 / 끝

; 리듬 세트 5 타악 10
snd_rhythm_5_10:
        db 22h,01h,0A0h,32h             ; 9C33  톤, 1틱, 음량 10, 톤 주기 50
        db 90h,37h                      ; 9C37  음량 9, 톤 주기 55
        db 22h,04h,80h,3Ch              ; 9C39  톤, 4틱, 음량 8, 톤 주기 60
        db 70h,3Ch                      ; 9C3D  음량 7, 톤 주기 60
        db 60h,3Ch                      ; 9C3F  음량 6, 톤 주기 60
        db 50h,3Ch                      ; 9C41  음량 5, 톤 주기 60
        db 40h,3Ch                      ; 9C43  음량 4, 톤 주기 60
        db 30h,3Ch                      ; 9C45  음량 3, 톤 주기 60
tbl_sound_id_ptr_base:
        db 0FFh                         ; 9C47  끝

; 리듬 세트 5 타악 11
snd_rhythm_5_11:
        db 0FFh                         ; 9C48  끝

; ---- tbl_sound_id_ptr   9C49h-9D36h  (파일 1DC49h, 238바이트)
; 사운드 번호별 시퀀스 주소 표. 번호 01h-77h의 119항목, 한 항목 2바이트.
; 주소 = 9C47h + 번호*2. 음악은 채널마다 항목이 하나씩이라 요청한 번호부터 3개 또는 4개가 이어서 쓰인다.
; 읽는 루틴: snd_request(9454h). 주소는 뱅크 14(8000h 창)와 뱅크 15(A000h 창)를 함께 가리킨다.
tbl_sound_id_ptr:
        dw snd_seq_01                   ; 9C49  [01h] 효과음
        dw snd_seq_02                   ; 9C4B  [02h] 효과음
        dw snd_seq_03                   ; 9C4D  [03h] 효과음
        dw snd_seq_04                   ; 9C4F  [04h] 효과음
        dw snd_seq_05                   ; 9C51  [05h] 효과음
        dw snd_seq_06                   ; 9C53  [06h] 효과음
        dw snd_seq_06                   ; 9C55  [07h] 효과음
        dw snd_seq_08                   ; 9C57  [08h] 효과음
        dw snd_seq_09                   ; 9C59  [09h] 효과음
        dw snd_seq_0A                   ; 9C5B  [0Ah] 효과음
        dw snd_seq_0B                   ; 9C5D  [0Bh] 효과음
        dw snd_seq_0C                   ; 9C5F  [0Ch] 효과음
        dw snd_seq_0D                   ; 9C61  [0Dh] 효과음
        dw snd_seq_0E                   ; 9C63  [0Eh] 효과음
        dw snd_seq_0F                   ; 9C65  [0Fh] 효과음
        dw snd_seq_10                   ; 9C67  [10h] 효과음
        dw snd_seq_11                   ; 9C69  [11h] 효과음
        dw snd_seq_12                   ; 9C6B  [12h] 효과음
        dw snd_seq_13                   ; 9C6D  [13h] 효과음
        dw snd_seq_14                   ; 9C6F  [14h] 효과음
        dw snd_seq_15                   ; 9C71  [15h] 효과음
        dw snd_seq_16                   ; 9C73  [16h] 효과음
        dw snd_seq_17                   ; 9C75  [17h] 효과음(얼굴에서 아이템 나옴)
        dw snd_seq_18                   ; 9C77  [18h] 효과음(효과 아이템)
        dw snd_seq_19                   ; 9C79  [19h] 효과음
        dw snd_seq_1A                   ; 9C7B  [1Ah] 효과음(가면 파괴)
        dw snd_seq_1B                   ; 9C7D  [1Bh] 효과음
        dw snd_seq_1C                   ; 9C7F  [1Ch] 효과음(스테이지 2 보스 낙하탄)
        dw snd_seq_1D                   ; 9C81  [1Dh] 효과음(폭탄·확산)
        dw snd_seq_1E                   ; 9C83  [1Eh] 효과음(8방향 탄)
        dw snd_seq_1F                   ; 9C85  [1Fh] 효과음
        dw snd_seq_20                   ; 9C87  [20h] 효과음
        dw snd_seq_21                   ; 9C89  [21h] 효과음(화면의 적 일괄 파괴)
        dw snd_seq_12                   ; 9C8B  [22h] 효과음
        dw snd_seq_23                   ; 9C8D  [23h] 효과음(문 열림)
        dw snd_seq_24                   ; 9C8F  [24h] 효과음(구역 시작)
        dw snd_seq_25                   ; 9C91  [25h] 효과음
        dw snd_seq_26                   ; 9C93  [26h] 효과음
        dw snd_seq_27                   ; 9C95  [27h] 효과음(순간이동)
        dw snd_seq_28                   ; 9C97  [28h] 효과음(번호 0Fh 이상 아이템)
        dw snd_seq_29                   ; 9C99  [29h] 효과음
        dw snd_seq_2A                   ; 9C9B  [2Ah] 효과음
        dw snd_seq_2B                   ; 9C9D  [2Bh] 효과음
        dw snd_seq_2C                   ; 9C9F  [2Ch] 효과음
        dw snd_seq_2D                   ; 9CA1  [2Dh] 효과음
        dw snd_seq_2E                   ; 9CA3  [2Eh] 효과음
        dw snd_seq_2F                   ; 9CA5  [2Fh] 효과음
        dw snd_seq_30                   ; 9CA7  [30h] 효과음(보스 피격)
        dw snd_seq_31                   ; 9CA9  [31h] 효과음(마지막 보스 피격)
        dw snd_seq_32                   ; 9CAB  [32h] 효과음
        dw snd_seq_33                   ; 9CAD  [33h] 효과음
        dw snd_seq_34                   ; 9CAF  [34h] 효과음(메시지 창)
        dw snd_seq_35                   ; 9CB1  [35h] 효과음
        dw snd_seq_36                   ; 9CB3  [36h] 효과음(잔기 증가)
        dw snd_seq_37                   ; 9CB5  [37h] 곡 37h(스테이지 1–5 일반 구역) 채널 1
        dw snd_seq_38                   ; 9CB7  [38h] 곡 37h(스테이지 1–5 일반 구역) 채널 2
        dw snd_seq_39                   ; 9CB9  [39h] 곡 37h(스테이지 1–5 일반 구역) 채널 3
        dw snd_seq_3A                   ; 9CBB  [3Ah] 곡 3Ah(스테이지 6 일반 구역) 채널 1
        dw snd_seq_3B                   ; 9CBD  [3Bh] 곡 3Ah(스테이지 6 일반 구역) 채널 2
        dw snd_seq_3C                   ; 9CBF  [3Ch] 곡 3Ah(스테이지 6 일반 구역) 채널 3
        dw snd_seq_3D                   ; 9CC1  [3Dh] 곡 3Dh(보스 구역) 채널 1
        dw snd_seq_3E                   ; 9CC3  [3Eh] 곡 3Dh(보스 구역) 채널 2
        dw snd_seq_3F                   ; 9CC5  [3Fh] 곡 3Dh(보스 구역) 채널 3
        dw snd_seq_40                   ; 9CC7  [40h] 곡 40h(마지막 보스 구역) 채널 1
        dw snd_seq_41                   ; 9CC9  [41h] 곡 40h(마지막 보스 구역) 채널 2
        dw snd_seq_42                   ; 9CCB  [42h] 곡 40h(마지막 보스 구역) 채널 3
        dw snd_seq_43                   ; 9CCD  [43h] 곡 43h(보스 격파 뒤) 채널 1
        dw snd_seq_44                   ; 9CCF  [44h] 곡 43h(보스 격파 뒤) 채널 2
        dw snd_seq_45                   ; 9CD1  [45h] 곡 43h(보스 격파 뒤) 채널 3
        dw snd_seq_46                   ; 9CD3  [46h] 곡 46h(엔딩) 채널 1
        dw snd_seq_47                   ; 9CD5  [47h] 곡 46h(엔딩) 채널 2
        dw snd_seq_48                   ; 9CD7  [48h] 곡 46h(엔딩) 채널 3
        dw snd_seq_49                   ; 9CD9  [49h] 곡 49h(암호 화면) 채널 1
        dw snd_seq_4A                   ; 9CDB  [4Ah] 곡 49h(암호 화면) 채널 2
        dw snd_seq_4B                   ; 9CDD  [4Bh] 곡 49h(암호 화면) 채널 3
        dw snd_seq_4C                   ; 9CDF  [4Ch] 곡 4Ch(스크롤 정지(모래시계)) 채널 1
        dw snd_seq_24                   ; 9CE1  [4Dh] 곡 4Ch(스크롤 정지(모래시계)) 채널 2
        dw snd_seq_24                   ; 9CE3  [4Eh] 곡 4Ch(스크롤 정지(모래시계)) 채널 3
        dw snd_seq_4F                   ; 9CE5  [4Fh] 곡 4Fh(스테이지 1–5 보스 격파) 채널 1
        dw snd_seq_50                   ; 9CE7  [50h] 곡 4Fh(스테이지 1–5 보스 격파) 채널 2
        dw snd_seq_51                   ; 9CE9  [51h] 곡 4Fh(스테이지 1–5 보스 격파) 채널 3
        dw snd_seq_4F                   ; 9CEB  [52h] 곡 52h(스테이지 6 보스 격파) 채널 1
        dw snd_seq_51                   ; 9CED  [53h] 곡 52h(스테이지 6 보스 격파) 채널 2
        dw snd_seq_54                   ; 9CEF  [54h] 곡 52h(스테이지 6 보스 격파) 채널 3
        dw snd_seq_55                   ; 9CF1  [55h] 곡 55h(보스 구역 출구) 채널 1
        dw snd_seq_56                   ; 9CF3  [56h] 곡 55h(보스 구역 출구) 채널 2
        dw snd_seq_55                   ; 9CF5  [57h] 곡 55h(보스 구역 출구) 채널 3
        dw snd_seq_58                   ; 9CF7  [58h] 곡 58h(암호 수락, 지도에서 스테이지 이동) 채널 1
        dw snd_seq_59                   ; 9CF9  [59h] 곡 58h(암호 수락, 지도에서 스테이지 이동) 채널 2
        dw snd_seq_59                   ; 9CFB  [5Ah] 곡 58h(암호 수락, 지도에서 스테이지 이동) 채널 3
        dw snd_seq_24                   ; 9CFD  [5Bh] 곡 5Bh(쓰는 장면 미확인) 채널 1
        dw snd_seq_24                   ; 9CFF  [5Ch] 곡 5Bh(쓰는 장면 미확인) 채널 2
        dw snd_seq_24                   ; 9D01  [5Dh] 곡 5Bh(쓰는 장면 미확인) 채널 3
        dw snd_seq_24                   ; 9D03  [5Eh] 곡 5Eh(쓰는 장면 미확인) 채널 1
        dw snd_seq_24                   ; 9D05  [5Fh] 곡 5Eh(쓰는 장면 미확인) 채널 2
        dw snd_seq_24                   ; 9D07  [60h] 곡 5Eh(쓰는 장면 미확인) 채널 3
        dw snd_seq_61                   ; 9D09  [61h] 곡 61h(타이틀) 채널 1
        dw snd_seq_62                   ; 9D0B  [62h] 곡 61h(타이틀) 채널 2
        dw snd_seq_63                   ; 9D0D  [63h] 곡 61h(타이틀) 채널 3
        dw snd_seq_58                   ; 9D0F  [64h] 곡 64h(플레이 시작) 채널 1
        dw snd_seq_65                   ; 9D11  [65h] 곡 64h(플레이 시작) 채널 2
        dw snd_seq_66                   ; 9D13  [66h] 곡 64h(플레이 시작) 채널 3
        dw snd_seq_67                   ; 9D15  [67h] 곡 67h(쓰는 장면 미확인) 채널 1
        dw snd_seq_68                   ; 9D17  [68h] 곡 67h(쓰는 장면 미확인) 채널 2
        dw snd_seq_69                   ; 9D19  [69h] 곡 67h(쓰는 장면 미확인) 채널 3
        dw snd_seq_6A                   ; 9D1B  [6Ah] 곡 6Ah(사망) 채널 1
        dw snd_seq_6B                   ; 9D1D  [6Bh] 곡 6Ah(사망) 채널 2
        dw snd_seq_6C                   ; 9D1F  [6Ch] 곡 6Ah(사망) 채널 3
        dw snd_seq_6D                   ; 9D21  [6Dh] 곡 6Dh(게임 오버) 채널 1
        dw snd_seq_6E                   ; 9D23  [6Eh] 곡 6Dh(게임 오버) 채널 2
        dw snd_seq_6F                   ; 9D25  [6Fh] 곡 6Dh(게임 오버) 채널 3
        dw snd_seq_70                   ; 9D27  [70h] 곡 70h(일시정지) 채널 1
        dw snd_seq_71                   ; 9D29  [71h] 곡 70h(일시정지) 채널 2
        dw snd_seq_24                   ; 9D2B  [72h] 곡 70h(일시정지) 채널 3
        dw snd_seq_24                   ; 9D2D  [73h] 곡 70h(일시정지) 채널 4
        dw snd_seq_24                   ; 9D2F  [74h] 74h(소리 정지) 채널 1
        dw snd_seq_24                   ; 9D31  [75h] 74h(소리 정지) 채널 2
        dw snd_seq_24                   ; 9D33  [76h] 74h(소리 정지) 채널 3
        dw snd_seq_24                   ; 9D35  [77h] 74h(소리 정지) 채널 4

; ---- snd_seq_2E   9D37h-9FFFh  (파일 1DD37h, 713바이트)
; 사운드 시퀀스. 뱅크 15로 이어지며, 한 줄이 드라이버 명령 하나다. 시작 주소는 tbl_sound_id_ptr에 있다.
; 두 모드 공통: FFh = 끝 또는 복귀, FE 00 = 모드 전환, FE FF 하위 상위 = 호출, FE n 하위 상위 = n번 반복.
; 원시 모드(효과음) 형식은 snd_parse_raw, 음악 모드 형식은 snd_parse_music의 머리말에 있다.
; 이 뱅크의 효과음: 2Eh 데모 자막 표시, 2Fh 지도 화면 열기, 01h 비밀번호 입력, 02h 커서 이동,
; 05h-0Ah 무기 발사(06h와 07h는 같은 자료), 0Bh 점프, 0Ch 물에 들어감, 0Dh 착지, 0Fh 적 종류 14h의 비행,
; 10h 적 명중, 11h 탄 파괴, 12h 폭발(22h도 같은 자료, 화면 전체 폭발), 13h 순간이동 블록 나타남, 14h 몸통 공격 중.
; 04h는 강화 메뉴에서 가진 양이 가격보다 모자랄 때(뱅크 9 BF13h) 난다. 03h와 0Eh는 FFh 하나뿐인 빈 소리다.
; 여기는 효과음 2Eh.
snd_seq_2E:
        db 0FEh,00h                     ; 9D37  효과음(직접 지정) 형식으로 전환
snd_b14_9D39:
        db 22h,01h,90h,30h              ; 9D39  톤, 1틱, 음량 9, 톤 주기 48
        db 0B0h,30h                     ; 9D3D  음량 11, 톤 주기 48
        db 0A0h,30h                     ; 9D3F  음량 10, 톤 주기 48
        db 90h,20h                      ; 9D41  음량 9, 톤 주기 32
        db 70h,10h                      ; 9D43  음량 7, 톤 주기 16
        db 22h,02h,0A0h,40h             ; 9D45  톤, 2틱, 음량 10, 톤 주기 64
        db 80h,40h                      ; 9D49  음량 8, 톤 주기 64
        db 70h,40h                      ; 9D4B  음량 7, 톤 주기 64
        db 60h,40h                      ; 9D4D  음량 6, 톤 주기 64
        db 50h,40h                      ; 9D4F  음량 5, 톤 주기 64
        db 40h,40h                      ; 9D51  음량 4, 톤 주기 64
        db 0FEh,02h                     ; 9D53  여기까지 2번 연주
        dw snd_b14_9D39                 ; 9D55
        db 0FFh                         ; 9D57  끝

; 효과음 2Fh.
snd_seq_2F:
        db 0FEh,00h                     ; 9D58  효과음(직접 지정) 형식으로 전환
snd_b14_9D5A:
        db 22h,01h,0A0h,20h             ; 9D5A  톤, 1틱, 음량 10, 톤 주기 32
        db 22h,04h,0B0h,40h             ; 9D5E  톤, 4틱, 음량 11, 톤 주기 64
        db 22h,01h,0A0h,20h             ; 9D62  톤, 1틱, 음량 10, 톤 주기 32
        db 0A0h,10h                     ; 9D66  음량 10, 톤 주기 16
        db 20h,02h                      ; 9D68  무음 2틱
        db 0FEh,02h                     ; 9D6A  여기까지 2번 연주
        dw snd_b14_9D5A                 ; 9D6C
        db 0FFh                         ; 9D6E  끝

; 효과음 01h.
snd_seq_01:
        db 0FEh,00h                     ; 9D6F  효과음(직접 지정) 형식으로 전환
        db 21h,01h,14h,0C0h             ; 9D71  노이즈, 1틱, 노이즈 주기 8, 음량 12
        db 23h,01h,10h,80h,30h          ; 9D75  톤+노이즈, 1틱, 노이즈 주기 0, 음량 8, 톤 주기 48
        db 20h,05h                      ; 9D7A  무음 5틱
        db 21h,01h,10h,0C0h,0FFh        ; 9D7C  노이즈, 1틱, 노이즈 주기 0, 음량 12 / 끝

; 효과음 02h.
snd_seq_02:
        db 0FEh,00h                     ; 9D81  효과음(직접 지정) 형식으로 전환
        db 22h,01h,0B0h,10h             ; 9D83  톤, 1틱, 음량 11, 톤 주기 16
        db 0A0h,15h                     ; 9D87  음량 10, 톤 주기 21
        db 70h,10h                      ; 9D89  음량 7, 톤 주기 16
        db 0C0h,1Ah                     ; 9D8B  음량 12, 톤 주기 26
        db 22h,03h,0A0h,1Ah             ; 9D8D  톤, 3틱, 음량 10, 톤 주기 26
        db 90h,1Ah                      ; 9D91  음량 9, 톤 주기 26
        db 22h,05h,80h,1Ah              ; 9D93  톤, 5틱, 음량 8, 톤 주기 26
        db 22h,08h,70h,1Ah              ; 9D97  톤, 8틱, 음량 7, 톤 주기 26
        db 60h,1Ah                      ; 9D9B  음량 6, 톤 주기 26
        db 50h,1Ah                      ; 9D9D  음량 5, 톤 주기 26
        db 40h,1Ah                      ; 9D9F  음량 4, 톤 주기 26
        db 30h,1Ah,0FFh                 ; 9DA1  음량 3, 톤 주기 26 / 끝

; 효과음 03h.
snd_seq_03:
        db 0FFh                         ; 9DA4  끝

; 효과음 04h.
snd_seq_04:
        db 0FEh,00h                     ; 9DA5  효과음(직접 지정) 형식으로 전환
        db 2Ah,04h,00h,21h,80h,00h      ; 9DA7  톤, 4틱, 하드웨어 포락선 주기 0021h, 음량 8, 톤 주기 0
        db 20h,02h                      ; 9DAD  무음 2틱
        db 2Ah,0Eh,00h,21h,80h,00h,0FFh         ; 9DAF  톤, 14틱, 하드웨어 포락선 주기 0021h, 음량 8, 톤 주기 0 / 끝

; 효과음 05h.
snd_seq_05:
        db 0FEh,00h                     ; 9DB6  효과음(직접 지정) 형식으로 전환
        db 23h,01h,10h,0D0h,0Fh         ; 9DB8  톤+노이즈, 1틱, 노이즈 주기 0, 음량 13, 톤 주기 15
        db 20h,01h                      ; 9DBD  무음 1틱
        db 23h,01h,10h,0C0h,80h         ; 9DBF  톤+노이즈, 1틱, 노이즈 주기 0, 음량 12, 톤 주기 128
        db 14h,0A0h,90h                 ; 9DC4  노이즈 주기 8, 음량 10, 톤 주기 144
        db 18h,80h,0A0h                 ; 9DC7  노이즈 주기 16, 음량 8, 톤 주기 160
        db 21h,01h,1Ch,60h              ; 9DCA  노이즈, 1틱, 노이즈 주기 24, 음량 6
        db 1Fh,50h,0FFh                 ; 9DCE  노이즈 주기 30, 음량 5 / 끝

; 효과음 06h, 효과음 07h.
snd_seq_06:
        db 0FEh,00h                     ; 9DD1  효과음(직접 지정) 형식으로 전환
        db 21h,02h,1Ah,0A0h             ; 9DD3  노이즈, 2틱, 노이즈 주기 20, 음량 10
        db 23h,01h,10h,0D3h,00h         ; 9DD7  톤+노이즈, 1틱, 노이즈 주기 0, 음량 13, 톤 주기 768
        db 0A1h,0A0h                    ; 9DDC  음량 10, 톤 주기 416
        db 12h,0A1h,0B5h                ; 9DDE  노이즈 주기 4, 음량 10, 톤 주기 437
        db 0B2h,00h                     ; 9DE1  음량 11, 톤 주기 512
        db 0B2h,40h                     ; 9DE3  음량 11, 톤 주기 576
        db 16h,0C2h,80h                 ; 9DE5  노이즈 주기 12, 음량 12, 톤 주기 640
        db 0B2h,0C0h                    ; 9DE8  음량 11, 톤 주기 704
        db 0A3h,00h                     ; 9DEA  음량 10, 톤 주기 768
        db 23h,02h,1Ch,95h,00h          ; 9DEC  톤+노이즈, 2틱, 노이즈 주기 24, 음량 9, 톤 주기 1280
        db 96h,60h                      ; 9DF1  음량 9, 톤 주기 1632
        db 82h,00h                      ; 9DF3  음량 8, 톤 주기 512
        db 10h,84h,80h                  ; 9DF5  노이즈 주기 0, 음량 8, 톤 주기 1152
        db 82h,0D0h                     ; 9DF8  음량 8, 톤 주기 720
        db 82h,0A0h,0FFh                ; 9DFA  음량 8, 톤 주기 672 / 끝

; 효과음 08h.
snd_seq_08:
        db 0FEh,00h                     ; 9DFD  효과음(직접 지정) 형식으로 전환
        db 23h,01h,15h,0D1h,00h         ; 9DFF  톤+노이즈, 1틱, 노이즈 주기 10, 음량 13, 톤 주기 256
        db 0E3h,00h                     ; 9E04  음량 14, 톤 주기 768
        db 0C0h,80h                     ; 9E06  음량 12, 톤 주기 128
        db 20h,01h                      ; 9E08  무음 1틱
        db 22h,01h,0C2h,0A0h            ; 9E0A  톤, 1틱, 음량 12, 톤 주기 672
        db 0C1h,60h                     ; 9E0E  음량 12, 톤 주기 352
        db 20h,01h                      ; 9E10  무음 1틱
        db 23h,03h,93h,0F0h             ; 9E12  톤+노이즈, 3틱, 음량 9, 톤 주기 1008
        db 93h,80h                      ; 9E16  음량 9, 톤 주기 896
        db 0A3h,20h                     ; 9E18  음량 10, 톤 주기 800
        db 0A2h,0B0h                    ; 9E1A  음량 10, 톤 주기 688
        db 0B2h,0A0h                    ; 9E1C  음량 11, 톤 주기 672
        db 0B2h,70h                     ; 9E1E  음량 11, 톤 주기 624
        db 0B2h,0A0h                    ; 9E20  음량 11, 톤 주기 672
        db 0A3h,00h                     ; 9E22  음량 10, 톤 주기 768
        db 94h,00h                      ; 9E24  음량 9, 톤 주기 1024
        db 85h,00h                      ; 9E26  음량 8, 톤 주기 1280
        db 76h,00h                      ; 9E28  음량 7, 톤 주기 1536
        db 67h,00h,0FFh                 ; 9E2A  음량 6, 톤 주기 1792 / 끝

; 효과음 09h.
snd_seq_09:
        db 0FEh,00h                     ; 9E2D  효과음(직접 지정) 형식으로 전환
        db 22h,01h,0B2h,70h             ; 9E2F  톤, 1틱, 음량 11, 톤 주기 624
        db 23h,01h,1Fh,0F0h,0A0h        ; 9E33  톤+노이즈, 1틱, 노이즈 주기 30, 음량 15, 톤 주기 160
        db 20h,03h                      ; 9E38  무음 3틱
        db 22h,01h,0B2h,0A0h            ; 9E3A  톤, 1틱, 음량 11, 톤 주기 672
        db 0D1h,0C0h                    ; 9E3E  음량 13, 톤 주기 448
        db 0C2h,1Ah                     ; 9E40  음량 12, 톤 주기 538
        db 0D2h,40h                     ; 9E42  음량 13, 톤 주기 576
        db 0C2h,6Ah                     ; 9E44  음량 12, 톤 주기 618
        db 0B2h,0D0h                    ; 9E46  음량 11, 톤 주기 720
        db 0A5h,00h                     ; 9E48  음량 10, 톤 주기 1280
        db 96h,60h                      ; 9E4A  음량 9, 톤 주기 1632
        db 82h,00h                      ; 9E4C  음량 8, 톤 주기 512
        db 83h,00h                      ; 9E4E  음량 8, 톤 주기 768
        db 20h,02h                      ; 9E50  무음 2틱
        db 22h,01h,92h,1Ah              ; 9E52  톤, 1틱, 음량 9, 톤 주기 538
        db 0A2h,40h                     ; 9E56  음량 10, 톤 주기 576
        db 0A2h,6Ah                     ; 9E58  음량 10, 톤 주기 618
        db 92h,0D0h                     ; 9E5A  음량 9, 톤 주기 720
        db 95h,00h                      ; 9E5C  음량 9, 톤 주기 1280
        db 86h,60h                      ; 9E5E  음량 8, 톤 주기 1632
        db 72h,00h                      ; 9E60  음량 7, 톤 주기 512
        db 63h,00h,0FFh                 ; 9E62  음량 6, 톤 주기 768 / 끝

; 효과음 0Ah.
snd_seq_0A:
        db 0FEh,00h                     ; 9E65  효과음(직접 지정) 형식으로 전환
        db 23h,01h,1Ah,0A0h,3Ah         ; 9E67  톤+노이즈, 1틱, 노이즈 주기 20, 음량 10, 톤 주기 58
        db 22h,01h,0A0h,3Ah             ; 9E6C  톤, 1틱, 음량 10, 톤 주기 58
        db 90h,70h                      ; 9E70  음량 9, 톤 주기 112
        db 0B0h,4Ah                     ; 9E72  음량 11, 톤 주기 74
        db 0B0h,40h                     ; 9E74  음량 11, 톤 주기 64
        db 0A0h,45h                     ; 9E76  음량 10, 톤 주기 69
        db 90h,30h                      ; 9E78  음량 9, 톤 주기 48
        db 80h,30h                      ; 9E7A  음량 8, 톤 주기 48
        db 70h,30h                      ; 9E7C  음량 7, 톤 주기 48
        db 20h,04h                      ; 9E7E  무음 4틱
        db 22h,01h,0A0h,3Ch             ; 9E80  톤, 1틱, 음량 10, 톤 주기 60
        db 90h,3Ah                      ; 9E84  음량 9, 톤 주기 58
        db 80h,30h                      ; 9E86  음량 8, 톤 주기 48
        db 70h,30h                      ; 9E88  음량 7, 톤 주기 48
        db 60h,30h                      ; 9E8A  음량 6, 톤 주기 48
        db 20h,04h                      ; 9E8C  무음 4틱
        db 22h,01h,70h,3Ch              ; 9E8E  톤, 1틱, 음량 7, 톤 주기 60
        db 70h,3Ah                      ; 9E92  음량 7, 톤 주기 58
        db 60h,30h                      ; 9E94  음량 6, 톤 주기 48
        db 50h,30h                      ; 9E96  음량 5, 톤 주기 48
        db 40h,30h                      ; 9E98  음량 4, 톤 주기 48
        db 20h,04h                      ; 9E9A  무음 4틱
        db 22h,01h,60h,3Ch              ; 9E9C  톤, 1틱, 음량 6, 톤 주기 60
        db 60h,3Ah                      ; 9EA0  음량 6, 톤 주기 58
        db 50h,30h                      ; 9EA2  음량 5, 톤 주기 48
        db 40h,30h                      ; 9EA4  음량 4, 톤 주기 48
        db 30h,30h,0FFh                 ; 9EA6  음량 3, 톤 주기 48 / 끝

; 효과음 0Bh.
snd_seq_0B:
        db 0FEh,00h                     ; 9EA9  효과음(직접 지정) 형식으로 전환
        db 23h,01h,1Ah,0D0h,80h         ; 9EAB  톤+노이즈, 1틱, 노이즈 주기 20, 음량 13, 톤 주기 128
        db 14h,0D2h,00h                 ; 9EB0  노이즈 주기 8, 음량 13, 톤 주기 512
        db 21h,01h,10h,0B0h             ; 9EB3  노이즈, 1틱, 노이즈 주기 0, 음량 11
        db 1Fh,0B0h                     ; 9EB7  노이즈 주기 30, 음량 11
snd_b14_9EB9:
        db 10h,0A0h                     ; 9EB9  노이즈 주기 0, 음량 10
        db 1Fh,0A0h                     ; 9EBB  노이즈 주기 30, 음량 10
        db 0FEh,0Ah                     ; 9EBD  여기까지 10번 연주
        dw snd_b14_9EB9                 ; 9EBF
        db 10h,90h                      ; 9EC1  노이즈 주기 0, 음량 9
        db 1Fh,90h                      ; 9EC3  노이즈 주기 30, 음량 9
        db 21h,02h,10h,70h              ; 9EC5  노이즈, 2틱, 노이즈 주기 0, 음량 7
        db 1Fh,70h                      ; 9EC9  노이즈 주기 30, 음량 7
        db 10h,60h                      ; 9ECB  노이즈 주기 0, 음량 6
        db 1Fh,60h                      ; 9ECD  노이즈 주기 30, 음량 6
        db 10h,50h                      ; 9ECF  노이즈 주기 0, 음량 5
        db 1Fh,50h,0FFh                 ; 9ED1  노이즈 주기 30, 음량 5 / 끝

; 효과음 0Ch.
snd_seq_0C:
        db 0FEh,00h                     ; 9ED4  효과음(직접 지정) 형식으로 전환
        db 23h,01h,10h,0D2h,10h         ; 9ED6  톤+노이즈, 1틱, 노이즈 주기 0, 음량 13, 톤 주기 528
        db 21h,01h,12h,0B0h             ; 9EDB  노이즈, 1틱, 노이즈 주기 4, 음량 11
        db 14h,90h                      ; 9EDF  노이즈 주기 8, 음량 9
        db 16h,0A0h                     ; 9EE1  노이즈 주기 12, 음량 10
        db 1Ah,80h                      ; 9EE3  노이즈 주기 20, 음량 8
        db 23h,02h,10h,0D3h,00h         ; 9EE5  톤+노이즈, 2틱, 노이즈 주기 0, 음량 13, 톤 주기 768
        db 21h,02h,13h,90h              ; 9EEA  노이즈, 2틱, 노이즈 주기 6, 음량 9
        db 16h,0C0h                     ; 9EEE  노이즈 주기 12, 음량 12
        db 1Ch,0B0h                     ; 9EF0  노이즈 주기 24, 음량 11
        db 1Fh,0A0h                     ; 9EF2  노이즈 주기 30, 음량 10
        db 90h                          ; 9EF4  음량 9
        db 20h,01h                      ; 9EF5  무음 1틱
        db 21h,02h,10h,0B0h             ; 9EF7  노이즈, 2틱, 노이즈 주기 0, 음량 11
        db 13h,80h                      ; 9EFB  노이즈 주기 6, 음량 8
        db 16h,0A0h                     ; 9EFD  노이즈 주기 12, 음량 10
        db 1Ch,90h                      ; 9EFF  노이즈 주기 24, 음량 9
        db 1Fh,80h,0FFh                 ; 9F01  노이즈 주기 30, 음량 8 / 끝

; 효과음 0Dh.
snd_seq_0D:
        db 0FEh,00h                     ; 9F04  효과음(직접 지정) 형식으로 전환
        db 23h,01h,10h,0D2h,00h         ; 9F06  톤+노이즈, 1틱, 노이즈 주기 0, 음량 13, 톤 주기 512
        db 20h,02h                      ; 9F0B  무음 2틱
        db 23h,01h,1Ah,0D3h,00h,0FFh            ; 9F0D  톤+노이즈, 1틱, 노이즈 주기 20, 음량 13, 톤 주기 768 / 끝

; 효과음 0Eh.
snd_seq_0E:
        db 0FFh                         ; 9F13  끝

; 효과음 0Fh.
snd_seq_0F:
        db 0FEh,00h                     ; 9F14  효과음(직접 지정) 형식으로 전환
        db 22h,01h,0B0h,40h             ; 9F16  톤, 1틱, 음량 11, 톤 주기 64
        db 0B0h,80h                     ; 9F1A  음량 11, 톤 주기 128
        db 0B0h,50h                     ; 9F1C  음량 11, 톤 주기 80
        db 0B0h,90h                     ; 9F1E  음량 11, 톤 주기 144
        db 20h,02h                      ; 9F20  무음 2틱
        db 22h,01h,90h,40h              ; 9F22  톤, 1틱, 음량 9, 톤 주기 64
        db 90h,80h                      ; 9F26  음량 9, 톤 주기 128
        db 90h,50h                      ; 9F28  음량 9, 톤 주기 80
        db 90h,0A0h                     ; 9F2A  음량 9, 톤 주기 160
        db 20h,02h                      ; 9F2C  무음 2틱
        db 22h,01h,70h,40h              ; 9F2E  톤, 1틱, 음량 7, 톤 주기 64
        db 70h,80h                      ; 9F32  음량 7, 톤 주기 128
        db 70h,50h                      ; 9F34  음량 7, 톤 주기 80
        db 70h,0A0h,0FFh                ; 9F36  음량 7, 톤 주기 160 / 끝

; 효과음 10h.
snd_seq_10:
        db 0FEh,00h                     ; 9F39  효과음(직접 지정) 형식으로 전환
        db 22h,01h,0B0h,28h             ; 9F3B  톤, 1틱, 음량 11, 톤 주기 40
        db 90h,28h                      ; 9F3F  음량 9, 톤 주기 40
        db 80h,28h                      ; 9F41  음량 8, 톤 주기 40
        db 90h,28h                      ; 9F43  음량 9, 톤 주기 40
        db 60h,29h                      ; 9F45  음량 6, 톤 주기 41
        db 50h,28h                      ; 9F47  음량 5, 톤 주기 40
        db 40h,28h                      ; 9F49  음량 4, 톤 주기 40
        db 30h,28h,0FFh                 ; 9F4B  음량 3, 톤 주기 40 / 끝

; 효과음 11h.
snd_seq_11:
        db 0FEh,00h                     ; 9F4E  효과음(직접 지정) 형식으로 전환
        db 23h,01h,10h,80h,18h          ; 9F50  톤+노이즈, 1틱, 노이즈 주기 0, 음량 8, 톤 주기 24
        db 70h,10h                      ; 9F55  음량 7, 톤 주기 16
        db 90h,24h                      ; 9F57  음량 9, 톤 주기 36
        db 80h,10h                      ; 9F59  음량 8, 톤 주기 16
        db 0A0h,24h                     ; 9F5B  음량 10, 톤 주기 36
        db 90h,10h                      ; 9F5D  음량 9, 톤 주기 16
        db 0B0h,24h                     ; 9F5F  음량 11, 톤 주기 36
        db 90h,10h                      ; 9F61  음량 9, 톤 주기 16
        db 0A0h,24h                     ; 9F63  음량 10, 톤 주기 36
        db 90h,10h                      ; 9F65  음량 9, 톤 주기 16
        db 0A0h,24h                     ; 9F67  음량 10, 톤 주기 36
        db 80h,10h                      ; 9F69  음량 8, 톤 주기 16
        db 90h,24h                      ; 9F6B  음량 9, 톤 주기 36
        db 70h,10h                      ; 9F6D  음량 7, 톤 주기 16
        db 80h,24h                      ; 9F6F  음량 8, 톤 주기 36
        db 60h,10h                      ; 9F71  음량 6, 톤 주기 16
        db 70h,24h                      ; 9F73  음량 7, 톤 주기 36
        db 50h,10h                      ; 9F75  음량 5, 톤 주기 16
        db 60h,24h                      ; 9F77  음량 6, 톤 주기 36
        db 40h,10h                      ; 9F79  음량 4, 톤 주기 16
        db 50h,24h                      ; 9F7B  음량 5, 톤 주기 36
        db 30h,10h                      ; 9F7D  음량 3, 톤 주기 16
        db 40h,24h                      ; 9F7F  음량 4, 톤 주기 36
        db 30h,10h                      ; 9F81  음량 3, 톤 주기 16
        db 30h,24h,0FFh                 ; 9F83  음량 3, 톤 주기 36 / 끝

; 효과음 12h, 효과음 22h.
snd_seq_12:
        db 0FEh,00h                     ; 9F86  효과음(직접 지정) 형식으로 전환
        db 22h,01h,0A0h,25h             ; 9F88  톤, 1틱, 음량 10, 톤 주기 37
        db 0B0h,40h                     ; 9F8C  음량 11, 톤 주기 64
        db 00h,00h                      ; 9F8E  음량 0, 톤 주기 0
        db 0B0h,5Bh                     ; 9F90  음량 11, 톤 주기 91
        db 0B0h,80h                     ; 9F92  음량 11, 톤 주기 128
        db 00h,00h                      ; 9F94  음량 0, 톤 주기 0
        db 0B0h,0B0h                    ; 9F96  음량 11, 톤 주기 176
        db 0B0h,0DBh                    ; 9F98  음량 11, 톤 주기 219
        db 0C1h,43h                     ; 9F9A  음량 12, 톤 주기 323
        db 0C1h,84h                     ; 9F9C  음량 12, 톤 주기 388
        db 0B2h,00h                     ; 9F9E  음량 11, 톤 주기 512
        db 0B3h,00h                     ; 9FA0  음량 11, 톤 주기 768
        db 0A0h,0B0h                    ; 9FA2  음량 10, 톤 주기 176
        db 0A0h,0DBh                    ; 9FA4  음량 10, 톤 주기 219
        db 0B1h,43h                     ; 9FA6  음량 11, 톤 주기 323
        db 0B1h,84h                     ; 9FA8  음량 11, 톤 주기 388
        db 0A2h,00h                     ; 9FAA  음량 10, 톤 주기 512
        db 0A3h,00h                     ; 9FAC  음량 10, 톤 주기 768
        db 94h,05h                      ; 9FAE  음량 9, 톤 주기 1029
        db 90h,0B0h                     ; 9FB0  음량 9, 톤 주기 176
        db 90h,0DBh                     ; 9FB2  음량 9, 톤 주기 219
        db 0A1h,43h                     ; 9FB4  음량 10, 톤 주기 323
        db 0A1h,84h                     ; 9FB6  음량 10, 톤 주기 388
        db 92h,00h                      ; 9FB8  음량 9, 톤 주기 512
        db 93h,00h                      ; 9FBA  음량 9, 톤 주기 768
        db 84h,05h                      ; 9FBC  음량 8, 톤 주기 1029
        db 85h,50h,0FFh                 ; 9FBE  음량 8, 톤 주기 1360 / 끝

; 효과음 13h.
snd_seq_13:
        db 0FEh,00h                     ; 9FC1  효과음(직접 지정) 형식으로 전환
        db 22h,01h,0D0h,60h             ; 9FC3  톤, 1틱, 음량 13, 톤 주기 96
        db 20h,03h                      ; 9FC7  무음 3틱
        db 22h,01h,0D0h,4Ch             ; 9FC9  톤, 1틱, 음량 13, 톤 주기 76
        db 20h,09h                      ; 9FCD  무음 9틱
        db 22h,01h,0A0h,60h             ; 9FCF  톤, 1틱, 음량 10, 톤 주기 96
        db 20h,03h                      ; 9FD3  무음 3틱
        db 22h,01h,0A0h,4Ch             ; 9FD5  톤, 1틱, 음량 10, 톤 주기 76
        db 20h,08h                      ; 9FD9  무음 8틱
        db 22h,01h,70h,60h              ; 9FDB  톤, 1틱, 음량 7, 톤 주기 96
        db 20h,03h                      ; 9FDF  무음 3틱
        db 22h,01h,70h,4Ch,0FFh         ; 9FE1  톤, 1틱, 음량 7, 톤 주기 76 / 끝

; 효과음 14h.
snd_seq_14:
        db 0FEh,00h                     ; 9FE6  효과음(직접 지정) 형식으로 전환
        db 23h,01h,10h,0C0h,22h         ; 9FE8  톤+노이즈, 1틱, 노이즈 주기 0, 음량 12, 톤 주기 34
        db 0B0h,21h                     ; 9FED  음량 11, 톤 주기 33
        db 13h,0A0h,22h                 ; 9FEF  노이즈 주기 6, 음량 10, 톤 주기 34
        db 90h,22h                      ; 9FF2  음량 9, 톤 주기 34
        db 10h,0C0h,21h                 ; 9FF4  노이즈 주기 0, 음량 12, 톤 주기 33
        db 0B0h,20h                     ; 9FF7  음량 11, 톤 주기 32
        db 13h,0A0h,21h                 ; 9FF9  노이즈 주기 6, 음량 10, 톤 주기 33
        db 90h,21h                      ; 9FFC  음량 9, 톤 주기 33
        db 10h,0C0h                     ; 9FFE  노이즈 주기 0, 음량 12, 톤 주기 32

; ---- 뱅크 14 끝
