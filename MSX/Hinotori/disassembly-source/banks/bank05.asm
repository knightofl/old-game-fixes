; =============================================================================================
; 불새 봉황편 (火の鳥 鳳凰編, Konami RC747, MSX2) - 뱅크 5
; ROM 파일 0A000h-0BFFFh, 실행 창 8000h-9FFFh
; 데이터: 타일 그림과 팔레트.
;
; 줄 끝 주석: CPU 주소, 설명. RAM 이름은 ram.inc, BIOS·매퍼 이름은 msx.inc에 있다.
; "(추정)"은 코드만으로 확정하지 못한 해석, "(용도 미확인)"은 쓰임을 찾지 못한 것이다.
; =============================================================================================

        include "msx.inc"
        include "ram.inc"

        org  8000h

; ---- 앞 뱅크에서 이어지는 부분   8000h-8087h  (파일 0A000h, 136바이트)
; 8x8 타일 그림, 4bpp (뱅크 경계에 걸쳐 나뉜 조각).
        incbin "../data/bank05/b05_8000_tiles_4bpp.bin"     ; 8000

; ---- tiles_b05_8088   8088h-812Fh  (파일 0A088h, 168바이트)
; 8x8 타일 그림, 1bpp, 21개.
; 쓰는 곳: 스테이지 2의 타일 2Fh부터 21개.
tiles_b05_8088:
        incbin "../data/bank05/b05_8088_tiles_1bpp.bin"     ; 8088

; ---- tiles_b05_8130   8130h-818Fh  (파일 0A130h, 96바이트)
; 8x8 타일 그림, 1bpp, 12개.
; 쓰는 곳: 스테이지 2의 타일 44h부터 12개.
tiles_b05_8130:
        incbin "../data/bank05/b05_8130_tiles_1bpp.bin"     ; 8130

; ---- tiles_b05_8190   8190h-878Fh  (파일 0A190h, 1536바이트)
; 8x8 타일 그림, 4bpp, 48개.
; 쓰는 곳: 스테이지 2의 타일 50h부터 48개; 스테이지 2의 타일 A0h부터 31개.
tiles_b05_8190:
        incbin "../data/bank05/b05_8190_tiles_4bpp.bin"     ; 8190

; ---- tiles_b05_8790   8790h-89EFh  (파일 0A790h, 608바이트)
; 8x8 타일 그림, 4bpp, 19개.
; 쓰는 곳: 스테이지 2의 타일 80h부터 19개.
tiles_b05_8790:
        incbin "../data/bank05/b05_8790_tiles_4bpp.bin"     ; 8790

; ---- tiles_b05_89F0   89F0h-8A2Fh  (파일 0A9F0h, 64바이트)
; 8x8 타일 그림, 4bpp, 2개.
; 쓰는 곳: 스테이지 2의 타일 93h부터 2개.
tiles_b05_89F0:
        incbin "../data/bank05/b05_89F0_tiles_4bpp.bin"     ; 89F0

; ---- tiles_b05_8A30   8A30h-8AAFh  (파일 0AA30h, 128바이트)
; 8x8 타일 그림, 4bpp, 4개.
; 쓰는 곳: 스테이지 2의 타일 F0h부터 4개.
tiles_b05_8A30:
        incbin "../data/bank05/b05_8A30_tiles_4bpp.bin"     ; 8A30

; ---- tiles_b05_8AB0   8AB0h-8E87h  (파일 0AAB0h, 984바이트)
; 8x8 타일 그림, 3bpp, 41개.
; 쓰는 곳: 스테이지 3의 타일 01h부터 41개; 스테이지 3의 타일 30h부터 31개.
tiles_b05_8AB0:
        incbin "../data/bank05/b05_8AB0_tiles_3bpp.bin"     ; 8AB0

; ---- tiles_b05_8E88   8E88h-8FA7h  (파일 0AE88h, 288바이트)
; 8x8 타일 그림, 3bpp, 12개.
; 쓰는 곳: 스테이지 3의 타일 50h부터 12개; 스테이지 3의 타일 5Ch부터 10개.
tiles_b05_8E88:
        incbin "../data/bank05/b05_8E88_tiles_3bpp.bin"     ; 8E88

; ---- tiles_b05_8FA8   8FA8h-92A7h  (파일 0AFA8h, 768바이트)
; 8x8 타일 그림, 3bpp, 32개.
; 쓰는 곳: 스테이지 3의 타일 66h부터 32개.
tiles_b05_8FA8:
        incbin "../data/bank05/b05_8FA8_tiles_3bpp.bin"     ; 8FA8

; ---- tiles_b05_92A8   92A8h-94E7h  (파일 0B2A8h, 576바이트)
; 8x8 타일 그림, 3bpp, 24개.
; 쓰는 곳: 스테이지 3의 타일 88h부터 24개; 스테이지 3의 타일 A4h부터 24개.
tiles_b05_92A8:
        incbin "../data/bank05/b05_92A8_tiles_3bpp.bin"     ; 92A8

; ---- tiles_b05_94E8   94E8h-95A7h  (파일 0B4E8h, 192바이트)
; 8x8 타일 그림, 4bpp, 6개.
; 쓰는 곳: 스테이지 3의 타일 F0h부터 6개.
tiles_b05_94E8:
        incbin "../data/bank05/b05_94E8_tiles_4bpp.bin"     ; 94E8

; ---- tiles_b05_95A8   95A8h-9AB7h  (파일 0B5A8h, 1296바이트)
; 8x8 타일 그림, 3bpp, 54개.
; 쓰는 곳: 스테이지 6의 타일 01h부터 54개; 스테이지 6의 타일 37h부터 52개.
;         스테이지 6의 타일 23h부터 1개; 스테이지 6의 타일 57h부터 1개.
;         스테이지 6의 타일 26h부터 3개; 스테이지 6의 타일 5Ah부터 3개.
tiles_b05_95A8:
        incbin "../data/bank05/b05_95A8_tiles_3bpp.bin"     ; 95A8
tiles_b05_95D8:
        incbin "../data/bank05/b05_95D8_tiles_3bpp.bin"     ; 95D8
tiles_b05_98D8:
        incbin "../data/bank05/b05_98D8_tiles_3bpp.bin"     ; 98D8
tiles_b05_9920:
        incbin "../data/bank05/b05_9920_tiles_3bpp.bin"     ; 9920

; ---- tiles_b05_9AB8   9AB8h-9BEFh  (파일 0BAB8h, 312바이트)
; 8x8 타일 그림, 3bpp, 13개.
; 쓰는 곳: 스테이지 6의 타일 70h부터 13개; 스테이지 6의 타일 7Dh부터 10개.
tiles_b05_9AB8:
        incbin "../data/bank05/b05_9AB8_tiles_3bpp.bin"     ; 9AB8
tiles_b05_9B00:
        incbin "../data/bank05/b05_9B00_tiles_3bpp.bin"     ; 9B00

; ---- tiles_b05_9BF0   9BF0h-9C97h  (파일 0BBF0h, 168바이트)
; 8x8 타일 그림, 1bpp, 21개.
; 쓰는 곳: 스테이지 6의 타일 90h부터 21개; 스테이지 6의 타일 A5h부터 6개.
tiles_b05_9BF0:
        incbin "../data/bank05/b05_9BF0_tiles_1bpp.bin"     ; 9BF0
tiles_b05_9C68:
        incbin "../data/bank05/b05_9C68_tiles_1bpp.bin"     ; 9C68

; ---- tiles_b05_9C98   9C98h-9D57h  (파일 0BC98h, 192바이트)
; 8x8 타일 그림, 4bpp, 6개.
; 쓰는 곳: 스테이지 6의 타일 F0h부터 6개.
tiles_b05_9C98:
        incbin "../data/bank05/b05_9C98_tiles_4bpp.bin"     ; 9C98

; ---- palette_base   9D58h-9D76h  (파일 0BD58h, 31바이트)
; 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list.
; 모든 구역에서 가장 먼저 읽는 기본 팔레트.
palette_base:
        db 06h,63h,05h                  ; 9D58  색 6: R6 G5 B3
        db 07h,74h,06h                  ; 9D5B  색 7: R7 G6 B4
        db 0Bh,62h,04h                  ; 9D5E  색 11: R6 G4 B2
        db 08h,44h,04h                  ; 9D61  색 8: R4 G4 B4
        db 09h,42h,03h                  ; 9D64  색 9: R4 G3 B2
        db 0Ah,71h,02h                  ; 9D67  색 10: R7 G2 B1
        db 0Dh,50h,01h                  ; 9D6A  색 13: R5 G1 B0
        db 0Eh,74h,05h                  ; 9D6D  색 14: R7 G5 B4
        db 0Ch,77h,07h                  ; 9D70  색 12: R7 G7 B7
        db 0Fh,00h,00h                  ; 9D73  색 15: R0 G0 B0
        db 0FFh                         ; 9D76  끝

; ---- tbl_palette_group_ptr   9D77h-9D86h  (파일 0BD77h, 16바이트)
; 지역 묶음(g_area_group)별 팔레트 목록 주소. 읽는 곳: load_area_palettes.
tbl_palette_group_ptr:
        dw palette_b05_9D87             ; 9D77  [0] 지역 묶음 0
        dw palette_b05_9D97             ; 9D79  [1] 지역 묶음 1
        dw palette_b05_9DAD             ; 9D7B  [2] 지역 묶음 2
        dw palette_b05_9DBD             ; 9D7D  [3] 지역 묶음 3
        dw palette_b05_9DCD             ; 9D7F  [4] 지역 묶음 4
        dw palette_b05_9DEF             ; 9D81  [5] 지역 묶음 5
        dw palette_b05_9E05             ; 9D83  [6] 지역 묶음 6
        dw palette_b05_9E05             ; 9D85  [7] 지역 묶음 7

; ---- palette_b05_9D87   9D87h-9D96h  (파일 0BD87h, 16바이트)
; 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list.
; 쓰는 지역 묶음: 0 (0–5 = 스테이지 1–6, 6 = 보스 구역, 7 = 마지막 보스 구역).
palette_b05_9D87:
        db 01h,31h,02h                  ; 9D87  색 1: R3 G2 B1
        db 02h,53h,04h                  ; 9D8A  색 2: R5 G4 B3
        db 03h,01h,02h                  ; 9D8D  색 3: R0 G2 B1
        db 04h,01h,04h                  ; 9D90  색 4: R0 G4 B1
        db 05h,43h,06h                  ; 9D93  색 5: R4 G6 B3
        db 0FFh                         ; 9D96  끝

; ---- palette_b05_9D97   9D97h-9DACh  (파일 0BD97h, 22바이트)
; 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list.
; 쓰는 지역 묶음: 1 (0–5 = 스테이지 1–6, 6 = 보스 구역, 7 = 마지막 보스 구역).
palette_b05_9D97:
        db 01h,14h,04h                  ; 9D97  색 1: R1 G4 B4
        db 02h,13h,03h                  ; 9D9A  색 2: R1 G3 B3
        db 03h,34h,06h                  ; 9D9D  색 3: R3 G6 B4
        db 04h,11h,03h                  ; 9DA0  색 4: R1 G3 B1
        db 05h,10h,01h                  ; 9DA3  색 5: R1 G1 B0
        db 06h,53h,04h                  ; 9DA6  색 6: R5 G4 B3
        db 09h,31h,02h                  ; 9DA9  색 9: R3 G2 B1
        db 0FFh                         ; 9DAC  끝

; ---- palette_b05_9DAD   9DADh-9DBCh  (파일 0BDADh, 16바이트)
; 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list.
; 쓰는 지역 묶음: 2 (0–5 = 스테이지 1–6, 6 = 보스 구역, 7 = 마지막 보스 구역).
palette_b05_9DAD:
        db 01h,75h,05h                  ; 9DAD  색 1: R7 G5 B5
        db 02h,43h,03h                  ; 9DB0  색 2: R4 G3 B3
        db 03h,31h,02h                  ; 9DB3  색 3: R3 G2 B1
        db 04h,10h,01h                  ; 9DB6  색 4: R1 G1 B0
        db 05h,21h,01h                  ; 9DB9  색 5: R2 G1 B1
        db 0FFh                         ; 9DBC  끝

; ---- palette_b05_9DBD   9DBDh-9DCCh  (파일 0BDBDh, 16바이트)
; 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list.
; 쓰는 지역 묶음: 3 (0–5 = 스테이지 1–6, 6 = 보스 구역, 7 = 마지막 보스 구역).
palette_b05_9DBD:
        db 01h,20h,01h                  ; 9DBD  색 1: R2 G1 B0
        db 02h,10h,00h                  ; 9DC0  색 2: R1 G0 B0
        db 03h,21h,01h                  ; 9DC3  색 3: R2 G1 B1
        db 04h,30h,02h                  ; 9DC6  색 4: R3 G2 B0
        db 05h,42h,03h                  ; 9DC9  색 5: R4 G3 B2
        db 0FFh                         ; 9DCC  끝

; ---- palette_b05_9DCD   9DCDh-9DEEh  (파일 0BDCDh, 34바이트)
; 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list.
; 쓰는 지역 묶음: 4 (0–5 = 스테이지 1–6, 6 = 보스 구역, 7 = 마지막 보스 구역).
palette_b05_9DCD:
        db 01h,00h,03h                  ; 9DCD  색 1: R0 G3 B0
        db 02h,30h,05h                  ; 9DD0  색 2: R3 G5 B0
        db 03h,30h,02h                  ; 9DD3  색 3: R3 G2 B0
        db 04h,35h,04h                  ; 9DD6  색 4: R3 G4 B5
        db 05h,56h,05h                  ; 9DD9  색 5: R5 G5 B6
        db 08h,55h,05h                  ; 9DDC  색 8: R5 G5 B5
        db 0Ah,70h,00h                  ; 9DDF  색 10: R7 G0 B0
        db 0Ch,77h,07h                  ; 9DE2  색 12: R7 G7 B7
        db 0Dh,61h,01h                  ; 9DE5  색 13: R6 G1 B1
        db 0Eh,74h,05h                  ; 9DE8  색 14: R7 G5 B4
        db 0Fh,00h,00h                  ; 9DEB  색 15: R0 G0 B0
        db 0FFh                         ; 9DEE  끝

; ---- palette_b05_9DEF   9DEFh-9E04h  (파일 0BDEFh, 22바이트)
; 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list.
; 쓰는 지역 묶음: 5 (0–5 = 스테이지 1–6, 6 = 보스 구역, 7 = 마지막 보스 구역).
palette_b05_9DEF:
        db 01h,64h,06h                  ; 9DEF  색 1: R6 G6 B4
        db 02h,43h,04h                  ; 9DF2  색 2: R4 G4 B3
        db 03h,20h,02h                  ; 9DF5  색 3: R2 G2 B0
        db 04h,32h,03h                  ; 9DF8  색 4: R3 G3 B2
        db 05h,70h,05h                  ; 9DFB  색 5: R7 G5 B0
        db 06h,63h,04h                  ; 9DFE  색 6: R6 G4 B3
        db 09h,42h,03h                  ; 9E01  색 9: R4 G3 B2
        db 0FFh                         ; 9E04  끝

; ---- palette_b05_9E05   9E05h-9E17h  (파일 0BE05h, 19바이트)
; 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list.
; 쓰는 지역 묶음: 6, 7 (0–5 = 스테이지 1–6, 6 = 보스 구역, 7 = 마지막 보스 구역).
palette_b05_9E05:
        db 00h,42h,03h                  ; 9E05  색 0: R4 G3 B2
        db 01h,53h,04h                  ; 9E08  색 1: R5 G4 B3
        db 02h,11h,01h                  ; 9E0B  색 2: R1 G1 B1
        db 03h,21h,01h                  ; 9E0E  색 3: R2 G1 B1
        db 04h,22h,02h                  ; 9E11  색 4: R2 G2 B2
        db 05h,32h,02h                  ; 9E14  색 5: R3 G2 B2
        db 0FFh                         ; 9E17  끝

; ---- palette_b05_9E18   9E18h-9E21h  (파일 0BE18h, 10바이트)
; 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list.
palette_b05_9E18:
        db 07h,07h,04h                  ; 9E18  색 7: R0 G4 B7
        db 0Bh,55h,05h                  ; 9E1B  색 11: R5 G5 B5
        db 0Ch,77h,07h                  ; 9E1E  색 12: R7 G7 B7
        db 0FFh                         ; 9E21  끝

; ---- palette_stage_map   9E22h-9E2Bh  (파일 0BE22h, 10바이트)
; 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list.
palette_stage_map:
        db 07h,42h,03h                  ; 9E22  색 7: R4 G3 B2
        db 0Bh,31h,02h                  ; 9E25  색 11: R3 G2 B1
        db 0Eh,64h,05h                  ; 9E28  색 14: R6 G5 B4
        db 0FFh                         ; 9E2B  끝

; ---- tbl_palette_area_ptr   9E2Ch-9E5Bh  (파일 0BE2Ch, 48바이트)
; 구역(g_area)별 팔레트 목록 주소. 공통, 지역 묶음 팔레트 뒤에 덧씌운다. 읽는 곳: load_area_palettes.
tbl_palette_area_ptr:
        dw palette_b05_9E5C             ; 9E2C  [0] 구역 0(스테이지 1, 1열)
        dw palette_b05_9E5D             ; 9E2E  [1] 구역 1(스테이지 1, 2열)
        dw palette_b05_9E5E             ; 9E30  [2] 구역 2(스테이지 1, 3열)
        dw palette_b05_9E5F             ; 9E32  [3] 구역 3(스테이지 2, 1열)
        dw palette_b05_9E60             ; 9E34  [4] 구역 4(스테이지 2, 2열)
        dw palette_b05_9E61             ; 9E36  [5] 구역 5(스테이지 2, 3열)
        dw palette_b05_9E62             ; 9E38  [6] 구역 6(스테이지 3, 1열)
        dw palette_b05_9E63             ; 9E3A  [7] 구역 7(스테이지 3, 2열)
        dw palette_b05_9E64             ; 9E3C  [8] 구역 8(스테이지 3, 3열)
        dw palette_b05_9E65             ; 9E3E  [9] 구역 9(스테이지 4, 1열)
        dw palette_b05_9E66             ; 9E40  [10] 구역 10(스테이지 4, 2열)
        dw palette_b05_9E67             ; 9E42  [11] 구역 11(스테이지 4, 3열)
        dw palette_b05_9E68             ; 9E44  [12] 구역 12(스테이지 5, 1열)
        dw palette_b05_9E69             ; 9E46  [13] 구역 13(스테이지 5, 2열)
        dw palette_b05_9E6A             ; 9E48  [14] 구역 14(스테이지 5, 3열)
        dw palette_b05_9E6B             ; 9E4A  [15] 구역 15(스테이지 6, 1열)
        dw palette_b05_9E6C             ; 9E4C  [16] 구역 16(스테이지 6, 2열)
        dw palette_b05_9E6D             ; 9E4E  [17] 구역 17(스테이지 6, 3열)
        dw palette_b05_9E6E             ; 9E50  [18] 구역 18(스테이지 1 보스 구역)
        dw palette_b05_9E75             ; 9E52  [19] 구역 19(스테이지 2 보스 구역)
        dw palette_b05_9E7C             ; 9E54  [20] 구역 20(스테이지 3 보스 구역)
        dw palette_b05_9E83             ; 9E56  [21] 구역 21(스테이지 4 보스 구역)
        dw palette_b05_9E8D             ; 9E58  [22] 구역 22(스테이지 5 보스 구역)
        dw palette_b05_9E94             ; 9E5A  [23] 구역 23(스테이지 6 보스 구역)

; ---- palette_b05_9E5C   9E5Ch-9E5Ch  (파일 0BE5Ch, 1바이트)
; 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list.
; 쓰는 구역: 0.
palette_b05_9E5C:
        db 0FFh                         ; 9E5C  끝

; ---- palette_b05_9E5D   9E5Dh-9E5Dh  (파일 0BE5Dh, 1바이트)
; 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list.
; 쓰는 구역: 1.
palette_b05_9E5D:
        db 0FFh                         ; 9E5D  끝

; ---- palette_b05_9E5E   9E5Eh-9E5Eh  (파일 0BE5Eh, 1바이트)
; 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list.
; 쓰는 구역: 2.
palette_b05_9E5E:
        db 0FFh                         ; 9E5E  끝

; ---- palette_b05_9E5F   9E5Fh-9E5Fh  (파일 0BE5Fh, 1바이트)
; 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list.
; 쓰는 구역: 3.
palette_b05_9E5F:
        db 0FFh                         ; 9E5F  끝

; ---- palette_b05_9E60   9E60h-9E60h  (파일 0BE60h, 1바이트)
; 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list.
; 쓰는 구역: 4.
palette_b05_9E60:
        db 0FFh                         ; 9E60  끝

; ---- palette_b05_9E61   9E61h-9E61h  (파일 0BE61h, 1바이트)
; 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list.
; 쓰는 구역: 5.
palette_b05_9E61:
        db 0FFh                         ; 9E61  끝

; ---- palette_b05_9E62   9E62h-9E62h  (파일 0BE62h, 1바이트)
; 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list.
; 쓰는 구역: 6.
palette_b05_9E62:
        db 0FFh                         ; 9E62  끝

; ---- palette_b05_9E63   9E63h-9E63h  (파일 0BE63h, 1바이트)
; 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list.
; 쓰는 구역: 7.
palette_b05_9E63:
        db 0FFh                         ; 9E63  끝

; ---- palette_b05_9E64   9E64h-9E64h  (파일 0BE64h, 1바이트)
; 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list.
; 쓰는 구역: 8.
palette_b05_9E64:
        db 0FFh                         ; 9E64  끝

; ---- palette_b05_9E65   9E65h-9E65h  (파일 0BE65h, 1바이트)
; 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list.
; 쓰는 구역: 9.
palette_b05_9E65:
        db 0FFh                         ; 9E65  끝

; ---- palette_b05_9E66   9E66h-9E66h  (파일 0BE66h, 1바이트)
; 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list.
; 쓰는 구역: 10.
palette_b05_9E66:
        db 0FFh                         ; 9E66  끝

; ---- palette_b05_9E67   9E67h-9E67h  (파일 0BE67h, 1바이트)
; 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list.
; 쓰는 구역: 11.
palette_b05_9E67:
        db 0FFh                         ; 9E67  끝

; ---- palette_b05_9E68   9E68h-9E68h  (파일 0BE68h, 1바이트)
; 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list.
; 쓰는 구역: 12.
palette_b05_9E68:
        db 0FFh                         ; 9E68  끝

; ---- palette_b05_9E69   9E69h-9E69h  (파일 0BE69h, 1바이트)
; 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list.
; 쓰는 구역: 13.
palette_b05_9E69:
        db 0FFh                         ; 9E69  끝

; ---- palette_b05_9E6A   9E6Ah-9E6Ah  (파일 0BE6Ah, 1바이트)
; 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list.
; 쓰는 구역: 14.
palette_b05_9E6A:
        db 0FFh                         ; 9E6A  끝

; ---- palette_b05_9E6B   9E6Bh-9E6Bh  (파일 0BE6Bh, 1바이트)
; 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list.
; 쓰는 구역: 15.
palette_b05_9E6B:
        db 0FFh                         ; 9E6B  끝

; ---- palette_b05_9E6C   9E6Ch-9E6Ch  (파일 0BE6Ch, 1바이트)
; 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list.
; 쓰는 구역: 16.
palette_b05_9E6C:
        db 0FFh                         ; 9E6C  끝

; ---- palette_b05_9E6D   9E6Dh-9E6Dh  (파일 0BE6Dh, 1바이트)
; 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list.
; 쓰는 구역: 17.
palette_b05_9E6D:
        db 0FFh                         ; 9E6D  끝

; ---- palette_b05_9E6E   9E6Eh-9E74h  (파일 0BE6Eh, 7바이트)
; 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list.
; 쓰는 구역: 18.
palette_b05_9E6E:
        db 07h,25h,03h                  ; 9E6E  색 7: R2 G3 B5
        db 0Bh,47h,05h                  ; 9E71  색 11: R4 G5 B7
        db 0FFh                         ; 9E74  끝

; ---- palette_b05_9E75   9E75h-9E7Bh  (파일 0BE75h, 7바이트)
; 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list.
; 쓰는 구역: 19.
palette_b05_9E75:
        db 07h,50h,02h                  ; 9E75  색 7: R5 G2 B0
        db 0Bh,43h,04h                  ; 9E78  색 11: R4 G4 B3
        db 0FFh                         ; 9E7B  끝

; ---- palette_b05_9E7C   9E7Ch-9E82h  (파일 0BE7Ch, 7바이트)
; 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list.
; 쓰는 구역: 20.
palette_b05_9E7C:
        db 07h,41h,02h                  ; 9E7C  색 7: R4 G2 B1
        db 0Bh,63h,04h                  ; 9E7F  색 11: R6 G4 B3
        db 0FFh                         ; 9E82  끝

; ---- palette_b05_9E83   9E83h-9E8Ch  (파일 0BE83h, 10바이트)
; 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list.
; 쓰는 구역: 21.
palette_b05_9E83:
        db 07h,31h,02h                  ; 9E83  색 7: R3 G2 B1
        db 08h,42h,02h                  ; 9E86  색 8: R4 G2 B2
        db 0Bh,26h,04h                  ; 9E89  색 11: R2 G4 B6
        db 0FFh                         ; 9E8C  끝

; ---- palette_b05_9E8D   9E8Dh-9E93h  (파일 0BE8Dh, 7바이트)
; 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list.
; 쓰는 구역: 22.
palette_b05_9E8D:
        db 07h,51h,03h                  ; 9E8D  색 7: R5 G3 B1
        db 0Bh,62h,05h                  ; 9E90  색 11: R6 G5 B2
        db 0FFh                         ; 9E93  끝

; ---- palette_b05_9E94   9E94h-9E9Ah  (파일 0BE94h, 7바이트)
; 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list.
; 쓰는 구역: 23.
palette_b05_9E94:
        db 07h,37h,05h                  ; 9E94  색 7: R3 G5 B7
        db 0Bh,15h,03h                  ; 9E97  색 11: R1 G3 B5
        db 0FFh                         ; 9E9A  끝

; ---- tiles_b05_9E9B   9E9Bh-9EDAh  (파일 0BE9Bh, 64바이트)
; 8x8 타일 그림, 4bpp, 2개.
; 쓰는 곳: 스테이지 공용 타일 1의 타일 08h부터 2개.
tiles_b05_9E9B:
        incbin "../data/bank05/b05_9E9B_tiles_4bpp.bin"     ; 9E9B

; ---- tiles_b05_9EDB   9EDBh-9F1Ah  (파일 0BEDBh, 64바이트)
; 8x8 타일 그림, 4bpp, 2개.
; 쓰는 곳: 스테이지 공용 타일 1의 타일 28h부터 2개.
tiles_b05_9EDB:
        incbin "../data/bank05/b05_9EDB_tiles_4bpp.bin"     ; 9EDB

; ---- tiles_b05_9F1B   9F1Bh-9F5Ah  (파일 0BF1Bh, 64바이트)
; 8x8 타일 그림, 4bpp, 2개.
; 쓰는 곳: 스테이지 공용 타일 1의 타일 48h부터 2개.
tiles_b05_9F1B:
        incbin "../data/bank05/b05_9F1B_tiles_4bpp.bin"     ; 9F1B

; ---- tiles_b05_9F5B   9F5Bh-9F9Ah  (파일 0BF5Bh, 64바이트)
; 8x8 타일 그림, 4bpp, 2개.
; 쓰는 곳: 스테이지 공용 타일 1의 타일 68h부터 2개.
tiles_b05_9F5B:
        incbin "../data/bank05/b05_9F5B_tiles_4bpp.bin"     ; 9F5B

; ---- tiles_b05_9F9B   9F9Bh-9FFFh  (파일 0BF9Bh, 101바이트)
; 8x8 타일 그림, 3bpp (뱅크 경계에 걸쳐 나뉜 조각).
; 쓰는 곳: 스테이지 공용 타일 1의 타일 0Ah부터 6개; 스테이지 공용 타일 1의 타일 10h부터 6개.
tiles_b05_9F9B:
        incbin "../data/bank05/b05_9F9B_tiles_3bpp.bin"     ; 9F9B

; ---- 뱅크 5 끝
