; =============================================================================================
; 불새 봉황편 (火の鳥 鳳凰編, Konami RC747, MSX2) - 뱅크 4
; ROM 파일 08000h-09FFFh, 실행 창 6000h-7FFFh
; 데이터: 타일 스크립트와 타일 그림.
;
; 줄 끝 주석: CPU 주소, 설명. RAM 이름은 ram.inc, BIOS·매퍼 이름은 msx.inc에 있다.
; "(추정)"은 코드만으로 확정하지 못한 해석, "(용도 미확인)"은 쓰임을 찾지 못한 것이다.
; =============================================================================================

        include "msx.inc"
        include "ram.inc"

; ---- 다른 뱅크의 데이터 (줄 끝이 뱅크 번호)
tiles_b13_6368:                      equ 6368h     ; bank 13
tiles_b13_6568:                      equ 6568h     ; bank 13
tiles_b13_6768:                      equ 6768h     ; bank 13
tiles_b13_6960:                      equ 6960h     ; bank 13
tiles_b13_6D60:                      equ 6D60h     ; bank 13
tiles_b13_7150:                      equ 7150h     ; bank 13
tiles_b13_7550:                      equ 7550h     ; bank 13
tiles_b13_7D4B:                      equ 7D4Bh     ; bank 13
tiles_b13_7DAB:                      equ 7DABh     ; bank 13
tiles_b13_7DCB:                      equ 7DCBh     ; bank 13
tiles_b13_7E2B:                      equ 7E2Bh     ; bank 13
tiles_b13_7EAB:                      equ 7EABh     ; bank 13
tiles_b13_7ECB:                      equ 7ECBh     ; bank 13
tiles_b13_7F2B:                      equ 7F2Bh     ; bank 13
tiles_b13_7F4B:                      equ 7F4Bh     ; bank 13
tiles_b14_800B:                      equ 800Bh     ; bank 14
tiles_b14_804B:                      equ 804Bh     ; bank 14
tiles_b05_8088:                      equ 8088h     ; bank 5
tiles_b14_810B:                      equ 810Bh     ; bank 14
tiles_b05_8130:                      equ 8130h     ; bank 5
tiles_b05_8190:                      equ 8190h     ; bank 5
tiles_b14_81AB:                      equ 81ABh     ; bank 14
tiles_b14_830B:                      equ 830Bh     ; bank 14
tiles_b14_86DB:                      equ 86DBh     ; bank 14
tiles_b05_8790:                      equ 8790h     ; bank 5
tiles_b05_89F0:                      equ 89F0h     ; bank 5
tiles_b05_8A30:                      equ 8A30h     ; bank 5
tiles_b14_8A7B:                      equ 8A7Bh     ; bank 14
tiles_b05_8AB0:                      equ 8AB0h     ; bank 5
tiles_b14_8ADB:                      equ 8ADBh     ; bank 14
tiles_b14_8B3B:                      equ 8B3Bh     ; bank 14
tiles_b14_8B6B:                      equ 8B6Bh     ; bank 14
tiles_b14_8B83:                      equ 8B83h     ; bank 14
tiles_b14_8BCB:                      equ 8BCBh     ; bank 14
tiles_b14_8BFB:                      equ 8BFBh     ; bank 14
tiles_b14_8C5B:                      equ 8C5Bh     ; bank 14
tiles_b14_8C8B:                      equ 8C8Bh     ; bank 14
tiles_b05_8E88:                      equ 8E88h     ; bank 5
tiles_b05_8FA8:                      equ 8FA8h     ; bank 5
tiles_b05_92A8:                      equ 92A8h     ; bank 5
tiles_b05_94E8:                      equ 94E8h     ; bank 5
tiles_b05_95A8:                      equ 95A8h     ; bank 5
tiles_b08_95D0:                      equ 95D0h     ; bank 8
tiles_b05_95D8:                      equ 95D8h     ; bank 5
tiles_b08_98C0:                      equ 98C0h     ; bank 8
tiles_b05_98D8:                      equ 98D8h     ; bank 5
tiles_b05_9920:                      equ 9920h     ; bank 5
tiles_b08_9A10:                      equ 9A10h     ; bank 8
tiles_b08_9A30:                      equ 9A30h     ; bank 8
tiles_b05_9AB8:                      equ 9AB8h     ; bank 5
tiles_b05_9B00:                      equ 9B00h     ; bank 5
tiles_b11_9B20:                      equ 9B20h     ; bank 11
tiles_b05_9BF0:                      equ 9BF0h     ; bank 5
tiles_b05_9C68:                      equ 9C68h     ; bank 5
tiles_b11_9C70:                      equ 9C70h     ; bank 11
tiles_b05_9C98:                      equ 9C98h     ; bank 5
tiles_b08_9DB0:                      equ 9DB0h     ; bank 8
tiles_b05_9E9B:                      equ 9E9Bh     ; bank 5
tiles_b05_9EDB:                      equ 9EDBh     ; bank 5
tiles_b05_9F1B:                      equ 9F1Bh     ; bank 5
tiles_b05_9F5B:                      equ 9F5Bh     ; bank 5
tiles_b11_9F70:                      equ 9F70h     ; bank 11
tiles_b05_9F9B:                      equ 9F9Bh     ; bank 5
tiles_b06_A02B:                      equ 0A02Bh    ; bank 6
tiles_b12_A140:                      equ 0A140h    ; bank 12
tiles_b12_A2A0:                      equ 0A2A0h    ; bank 12
tiles_b12_A380:                      equ 0A380h    ; bank 12
tiles_b12_A390:                      equ 0A390h    ; bank 12
tiles_b12_A3F0:                      equ 0A3F0h    ; bank 12
tiles_b12_A477:                      equ 0A477h    ; bank 12
tiles_b12_A63F:                      equ 0A63Fh    ; bank 12
tiles_b12_A807:                      equ 0A807h    ; bank 12
tiles_b12_AB37:                      equ 0AB37h    ; bank 12
tiles_b09_AD48:                      equ 0AD48h    ; bank 9
tiles_b12_AD77:                      equ 0AD77h    ; bank 12
tiles_b09_ADB8:                      equ 0ADB8h    ; bank 9
tiles_b12_ADD7:                      equ 0ADD7h    ; bank 12
tiles_b09_AE28:                      equ 0AE28h    ; bank 9
tiles_b09_AF78:                      equ 0AF78h    ; bank 9
tiles_b12_AFC7:                      equ 0AFC7h    ; bank 12
tiles_b12_B087:                      equ 0B087h    ; bank 12
tiles_b09_B0F0:                      equ 0B0F0h    ; bank 9
tiles_b09_B0F8:                      equ 0B0F8h    ; bank 9
tiles_b09_B100:                      equ 0B100h    ; bank 9
tiles_b09_B118:                      equ 0B118h    ; bank 9
tiles_b09_B140:                      equ 0B140h    ; bank 9
tiles_b12_B157:                      equ 0B157h    ; bank 12
tiles_b12_B1C7:                      equ 0B1C7h    ; bank 12
tiles_b12_B1F7:                      equ 0B1F7h    ; bank 12
tiles_b12_B2E7:                      equ 0B2E7h    ; bank 12
tiles_b09_B2E8:                      equ 0B2E8h    ; bank 9
tiles_b12_B317:                      equ 0B317h    ; bank 12
tiles_b12_B337:                      equ 0B337h    ; bank 12
tiles_b09_B4D8:                      equ 0B4D8h    ; bank 9
tiles_b09_B548:                      equ 0B548h    ; bank 9
tiles_b12_B58F:                      equ 0B58Fh    ; bank 12
tiles_b09_B5A8:                      equ 0B5A8h    ; bank 9
tiles_b09_B5F8:                      equ 0B5F8h    ; bank 9
tiles_b12_B61F:                      equ 0B61Fh    ; bank 12
tiles_b12_B67F:                      equ 0B67Fh    ; bank 12
tiles_b12_B80F:                      equ 0B80Fh    ; bank 12
tiles_b12_B8DF:                      equ 0B8DFh    ; bank 12
tiles_b12_BA3F:                      equ 0BA3Fh    ; bank 12
tiles_b12_BB1F:                      equ 0BB1Fh    ; bank 12
tiles_b12_BB7F:                      equ 0BB7Fh    ; bank 12
tiles_b12_BBDF:                      equ 0BBDFh    ; bank 12
tiles_b12_BC3F:                      equ 0BC3Fh    ; bank 12
tiles_b12_BC9F:                      equ 0BC9Fh    ; bank 12
tiles_b12_BCFF:                      equ 0BCFFh    ; bank 12
tiles_b12_BD5F:                      equ 0BD5Fh    ; bank 12
tiles_b12_BD9F:                      equ 0BD9Fh    ; bank 12
tiles_b12_BDDF:                      equ 0BDDFh    ; bank 12
tiles_b12_BE3F:                      equ 0BE3Fh    ; bank 12
tiles_b12_BE9F:                      equ 0BE9Fh    ; bank 12

        org  6000h

; ---- tbl_area_tile_script_ptr   6000h-600Fh  (파일 08000h, 16바이트)
; 지역 묶음(g_area_group)별 타일 스크립트 주소. 0–5 = 스테이지 1–6, 6 = 보스 구역, 7 = 마지막 보스 구역.
; 읽는 곳: load_group_tile_sets.
tbl_area_tile_script_ptr:
        dw tilescript_stage1            ; 6000  [0] 지역 묶음 0
        dw tilescript_stage2            ; 6002  [1] 지역 묶음 1
        dw tilescript_stage3            ; 6004  [2] 지역 묶음 2
        dw tilescript_stage4            ; 6006  [3] 지역 묶음 3
        dw tilescript_stage5            ; 6008  [4] 지역 묶음 4
        dw tilescript_stage6            ; 600A  [5] 지역 묶음 5
        dw tilescript_boss_rooms        ; 600C  [6] 지역 묶음 6
        dw tilescript_boss_rooms        ; 600E  [7] 지역 묶음 7

; ---- 자료   6010h-601Fh  (파일 08010h, 16바이트)
; 읽는 코드나 표를 찾지 못한 16바이트 (용도 미확인).
        db 0F8h,63h,0F8h,63h,0F8h,63h,0F8h,63h,0F8h,63h,0F8h,63h,0F8h,63h,0F8h,63h  ; 6010

; ---- tilescript_stage1   6020h-6073h  (파일 08020h, 84바이트)
; 타일 스크립트: 스테이지 1.
; 레코드 {개수, 첫 타일, 속성, 원본 주소, 모드|뱅크}. FFh/FEh/FDh는 색 변환표, 00h는 끝. 읽는 곳: tile_script_run.
tilescript_stage1:
        db 0FDh,12h,34h,56h,9Fh         ; 6020  색 변환표: 픽셀 값 0–7 → 색 1,2,3,4,5,6,9,F
        db 1Dh,01h,00h                  ; 6025  타일 01h부터 29개, 속성 00h
        dw tiles_b04_6478               ; 6028  원본 그림
        db 0C4h                         ; 602A  3bpp, 뱅크 4부터 연속 세 뱅크를 매핑
        db 14h,1Eh,00h                  ; 602B  타일 1Eh부터 20개, 속성 00h
        dw tiles_b04_6478               ; 602E  원본 그림
        db 0E4h                         ; 6030  3bpp 좌우 뒤집기, 뱅크 4부터 연속 세 뱅크를 매핑
        db 2Eh,32h,05h                  ; 6031  타일 32h부터 46개, 속성 05h
        dw tiles_b04_6730               ; 6034  원본 그림
        db 0C4h                         ; 6036  3bpp, 뱅크 4부터 연속 세 뱅크를 매핑
        db 23h,60h,05h                  ; 6037  타일 60h부터 35개, 속성 05h
        dw tiles_b04_6730               ; 603A  원본 그림
        db 0E4h                         ; 603C  3bpp 좌우 뒤집기, 뱅크 4부터 연속 세 뱅크를 매핑
        db 0Bh,83h,00h                  ; 603D  타일 83h부터 11개, 속성 00h
        dw tiles_b04_6B80               ; 6040  원본 그림
        db 0C4h                         ; 6042  3bpp, 뱅크 4부터 연속 세 뱅크를 매핑
        db 07h,8Eh,00h                  ; 6043  타일 8Eh부터 7개, 속성 00h
        dw tiles_b04_6C88               ; 6046  원본 그림
        db 0C4h                         ; 6048  3bpp, 뱅크 4부터 연속 세 뱅크를 매핑
        db 0Ah,95h,00h                  ; 6049  타일 95h부터 10개, 속성 00h
        dw tiles_b04_6D30               ; 604C  원본 그림
        db 0C4h                         ; 604E  3bpp, 뱅크 4부터 연속 세 뱅크를 매핑
        db 06h,9Fh,00h                  ; 604F  타일 9Fh부터 6개, 속성 00h
        dw tiles_b04_6E20               ; 6052  원본 그림
        db 0C4h                         ; 6054  3bpp, 뱅크 4부터 연속 세 뱅크를 매핑
        db 0Bh,0A5h,00h                 ; 6055  타일 A5h부터 11개, 속성 00h
        dw tiles_b04_6B80               ; 6058  원본 그림
        db 0E4h                         ; 605A  3bpp 좌우 뒤집기, 뱅크 4부터 연속 세 뱅크를 매핑
        db 07h,0B0h,00h                 ; 605B  타일 B0h부터 7개, 속성 00h
        dw tiles_b04_6C88               ; 605E  원본 그림
        db 0E4h                         ; 6060  3bpp 좌우 뒤집기, 뱅크 4부터 연속 세 뱅크를 매핑
        db 05h,0B7h,28h                 ; 6061  타일 B7h부터 5개, 속성 28h
        dw tiles_b04_6EB0               ; 6064  원본 그림
        db 0C4h                         ; 6066  3bpp, 뱅크 4부터 연속 세 뱅크를 매핑
        db 04h,0BCh,28h                 ; 6067  타일 BCh부터 4개, 속성 28h
        dw tiles_b04_6EB0               ; 606A  원본 그림
        db 0E4h                         ; 606C  3bpp 좌우 뒤집기, 뱅크 4부터 연속 세 뱅크를 매핑
        db 06h,0F0h,05h                 ; 606D  타일 F0h부터 6개, 속성 05h
        dw tiles_b04_6F28               ; 6070  원본 그림
        db 04h                          ; 6072  4bpp, 뱅크 4부터 연속 세 뱅크를 매핑
        db 00h                          ; 6073  끝

; ---- tilescript_stage2   6074h-60C9h  (파일 08074h, 86바이트)
; 타일 스크립트: 스테이지 2.
; 레코드 {개수, 첫 타일, 속성, 원본 주소, 모드|뱅크}. FFh/FEh/FDh는 색 변환표, 00h는 끝. 읽는 곳: tile_script_run.
tilescript_stage2:
        db 23h,01h,20h                  ; 6074  타일 01h부터 35개, 속성 20h
        dw tiles_b04_7C28               ; 6077  원본 그림
        db 04h                          ; 6079  4bpp, 뱅크 4부터 연속 세 뱅크를 매핑
        db 01h,28h,20h                  ; 607A  타일 28h부터 1개, 속성 20h
        dw tiles_b04_7C28               ; 607D  원본 그림
        db 24h                          ; 607F  4bpp 좌우 뒤집기, 뱅크 4부터 연속 세 뱅크를 매핑
        db 0FFh,2Fh                     ; 6080  색 변환표: 픽셀 값 0–1 → 색 2,F
        db 15h,2Fh,20h                  ; 6082  타일 2Fh부터 21개, 속성 20h
        dw tiles_b05_8088               ; 6085  원본 그림
        db 44h                          ; 6087  1bpp, 뱅크 4부터 연속 세 뱅크를 매핑
        db 0FFh,21h                     ; 6088  색 변환표: 픽셀 값 0–1 → 색 2,1
        db 0Ch,44h,20h                  ; 608A  타일 44h부터 12개, 속성 20h
        dw tiles_b05_8130               ; 608D  원본 그림
        db 44h                          ; 608F  1bpp, 뱅크 4부터 연속 세 뱅크를 매핑
        db 30h,50h,05h                  ; 6090  타일 50h부터 48개, 속성 05h
        dw tiles_b05_8190               ; 6093  원본 그림
        db 04h                          ; 6095  4bpp, 뱅크 4부터 연속 세 뱅크를 매핑
        db 13h,80h,05h                  ; 6096  타일 80h부터 19개, 속성 05h
        dw tiles_b05_8790               ; 6099  원본 그림
        db 04h                          ; 609B  4bpp, 뱅크 4부터 연속 세 뱅크를 매핑
        db 02h,93h,20h                  ; 609C  타일 93h부터 2개, 속성 20h
        dw tiles_b05_89F0               ; 609F  원본 그림
        db 04h                          ; 60A1  4bpp, 뱅크 4부터 연속 세 뱅크를 매핑
        db 1Fh,0A0h,05h                 ; 60A2  타일 A0h부터 31개, 속성 05h
        dw tiles_b05_8190               ; 60A5  원본 그림
        db 24h                          ; 60A7  4bpp 좌우 뒤집기, 뱅크 4부터 연속 세 뱅크를 매핑
        db 04h,0F0h,05h                 ; 60A8  타일 F0h부터 4개, 속성 05h
        dw tiles_b05_8A30               ; 60AB  원본 그림
        db 04h                          ; 60AD  4bpp, 뱅크 4부터 연속 세 뱅크를 매핑
        db 0FEh,89h,0CFh                ; 60AE  색 변환표: 픽셀 값 0–3 → 색 8,9,C,F
        db 07h,0CDh,20h                 ; 60B1  타일 CDh부터 7개, 속성 20h
        dw tiles_b12_B157               ; 60B4  원본 그림
        db 8Ah                          ; 60B6  2bpp, 뱅크 10부터 연속 세 뱅크를 매핑
        db 03h,0D4h,20h                 ; 60B7  타일 D4h부터 3개, 속성 20h
        dw tiles_b12_B1C7               ; 60BA  원본 그림
        db 8Ah                          ; 60BC  2bpp, 뱅크 10부터 연속 세 뱅크를 매핑
        db 03h,0D7h,20h                 ; 60BD  타일 D7h부터 3개, 속성 20h
        dw tiles_b12_B1C7               ; 60C0  원본 그림
        db 0AAh                         ; 60C2  2bpp 좌우 뒤집기, 뱅크 10부터 연속 세 뱅크를 매핑
        db 03h,0E9h,20h                 ; 60C3  타일 E9h부터 3개, 속성 20h
        dw tiles_b12_B2E7               ; 60C6  원본 그림
        db 8Ah                          ; 60C8  2bpp, 뱅크 10부터 연속 세 뱅크를 매핑
        db 00h                          ; 60C9  끝

; ---- tilescript_stage3   60CAh-60FFh  (파일 080CAh, 54바이트)
; 타일 스크립트: 스테이지 3.
; 레코드 {개수, 첫 타일, 속성, 원본 주소, 모드|뱅크}. FFh/FEh/FDh는 색 변환표, 00h는 끝. 읽는 곳: tile_script_run.
tilescript_stage3:
        db 0FDh,12h,34h,56h,7Fh         ; 60CA  색 변환표: 픽셀 값 0–7 → 색 1,2,3,4,5,6,7,F
        db 29h,01h,05h                  ; 60CF  타일 01h부터 41개, 속성 05h
        dw tiles_b05_8AB0               ; 60D2  원본 그림
        db 0C4h                         ; 60D4  3bpp, 뱅크 4부터 연속 세 뱅크를 매핑
        db 1Fh,30h,05h                  ; 60D5  타일 30h부터 31개, 속성 05h
        dw tiles_b05_8AB0               ; 60D8  원본 그림
        db 0E4h                         ; 60DA  3bpp 좌우 뒤집기, 뱅크 4부터 연속 세 뱅크를 매핑
        db 0Ch,50h,28h                  ; 60DB  타일 50h부터 12개, 속성 28h
        dw tiles_b05_8E88               ; 60DE  원본 그림
        db 0C4h                         ; 60E0  3bpp, 뱅크 4부터 연속 세 뱅크를 매핑
        db 0Ah,5Ch,28h                  ; 60E1  타일 5Ch부터 10개, 속성 28h
        dw tiles_b05_8E88               ; 60E4  원본 그림
        db 0E4h                         ; 60E6  3bpp 좌우 뒤집기, 뱅크 4부터 연속 세 뱅크를 매핑
        db 20h,66h,00h                  ; 60E7  타일 66h부터 32개, 속성 00h
        dw tiles_b05_8FA8               ; 60EA  원본 그림
        db 0C4h                         ; 60EC  3bpp, 뱅크 4부터 연속 세 뱅크를 매핑
        db 18h,88h,00h                  ; 60ED  타일 88h부터 24개, 속성 00h
        dw tiles_b05_92A8               ; 60F0  원본 그림
        db 0C4h                         ; 60F2  3bpp, 뱅크 4부터 연속 세 뱅크를 매핑
        db 18h,0A4h,00h                 ; 60F3  타일 A4h부터 24개, 속성 00h
        dw tiles_b05_92A8               ; 60F6  원본 그림
        db 0E4h                         ; 60F8  3bpp 좌우 뒤집기, 뱅크 4부터 연속 세 뱅크를 매핑
        db 06h,0F0h,05h                 ; 60F9  타일 F0h부터 6개, 속성 05h
        dw tiles_b05_94E8               ; 60FC  원본 그림
        db 04h                          ; 60FE  4bpp, 뱅크 4부터 연속 세 뱅크를 매핑
        db 00h                          ; 60FF  끝

; ---- tilescript_stage4   6100h-613Eh  (파일 08100h, 63바이트)
; 타일 스크립트: 스테이지 4.
; 레코드 {개수, 첫 타일, 속성, 원본 주소, 모드|뱅크}. FFh/FEh/FDh는 색 변환표, 00h는 끝. 읽는 곳: tile_script_run.
tilescript_stage4:
        db 0FEh,34h,5Fh                 ; 6100  색 변환표: 픽셀 값 0–3 → 색 3,4,5,F
        db 24h,49h,05h                  ; 6103  타일 49h부터 36개, 속성 05h
        dw tiles_b12_AB37               ; 6106  원본 그림
        db 8Ah                          ; 6108  2bpp, 뱅크 10부터 연속 세 뱅크를 매핑
        db 1Fh,71h,05h                  ; 6109  타일 71h부터 31개, 속성 05h
        dw tiles_b12_ADD7               ; 610C  원본 그림
        db 8Ah                          ; 610E  2bpp, 뱅크 10부터 연속 세 뱅크를 매핑
        db 1Fh,94h,05h                  ; 610F  타일 94h부터 31개, 속성 05h
        dw tiles_b12_ADD7               ; 6112  원본 그림
        db 0AAh                         ; 6114  2bpp 좌우 뒤집기, 뱅크 10부터 연속 세 뱅크를 매핑
        db 0FDh,12h,34h,56h,7Fh         ; 6115  색 변환표: 픽셀 값 0–7 → 색 1,2,3,4,5,6,7,F
        db 13h,01h,00h                  ; 611A  타일 01h부터 19개, 속성 00h
        dw tiles_b12_A477               ; 611D  원본 그림
        db 0CAh                         ; 611F  3bpp, 뱅크 10부터 연속 세 뱅크를 매핑
        db 13h,14h,00h                  ; 6120  타일 14h부터 19개, 속성 00h
        dw tiles_b12_A63F               ; 6123  원본 그림
        db 0CAh                         ; 6125  3bpp, 뱅크 10부터 연속 세 뱅크를 매핑
        db 22h,27h,05h                  ; 6126  타일 27h부터 34개, 속성 05h
        dw tiles_b12_A807               ; 6129  원본 그림
        db 0CAh                         ; 612B  3bpp, 뱅크 10부터 연속 세 뱅크를 매핑
        db 04h,6Dh,05h                  ; 612C  타일 6Dh부터 4개, 속성 05h
        dw tiles_b12_AD77               ; 612F  원본 그림
        db 0CAh                         ; 6131  3bpp, 뱅크 10부터 연속 세 뱅크를 매핑
        db 04h,90h,05h                  ; 6132  타일 90h부터 4개, 속성 05h
        dw tiles_b12_AD77               ; 6135  원본 그림
        db 0EAh                         ; 6137  3bpp 좌우 뒤집기, 뱅크 10부터 연속 세 뱅크를 매핑
        db 06h,0F0h,05h                 ; 6138  타일 F0h부터 6개, 속성 05h
        dw tiles_b12_AFC7               ; 613B  원본 그림
        db 0Ah                          ; 613D  4bpp, 뱅크 10부터 연속 세 뱅크를 매핑
        db 00h                          ; 613E  끝

; ---- tilescript_stage5   613Fh-6168h  (파일 0813Fh, 42바이트)
; 타일 스크립트: 스테이지 5.
; 레코드 {개수, 첫 타일, 속성, 원본 주소, 모드|뱅크}. FFh/FEh/FDh는 색 변환표, 00h는 끝. 읽는 곳: tile_script_run.
tilescript_stage5:
        db 0FDh,12h,34h,58h,9Fh         ; 613F  색 변환표: 픽셀 값 0–7 → 색 1,2,3,4,5,8,9,F
        db 13h,03h,00h                  ; 6144  타일 03h부터 19개, 속성 00h
        dw tiles_b04_7028               ; 6147  원본 그림
        db 0C4h                         ; 6149  3bpp, 뱅크 4부터 연속 세 뱅크를 매핑
        db 1Eh,20h,00h                  ; 614A  타일 20h부터 30개, 속성 00h
        dw tiles_b04_71F0               ; 614D  원본 그림
        db 0C4h                         ; 614F  3bpp, 뱅크 4부터 연속 세 뱅크를 매핑
        db 20h,40h,05h                  ; 6150  타일 40h부터 32개, 속성 05h
        dw tiles_b04_74C0               ; 6153  원본 그림
        db 0C4h                         ; 6155  3bpp, 뱅크 4부터 연속 세 뱅크를 매핑
        db 27h,60h,05h                  ; 6156  타일 60h부터 39개, 속성 05h
        dw tiles_b04_77C0               ; 6159  원본 그림
        db 0C4h                         ; 615B  3bpp, 뱅크 4부터 연속 세 뱅크를 매핑
        db 06h,0F0h,05h                 ; 615C  타일 F0h부터 6개, 속성 05h
        dw tiles_b04_7B68               ; 615F  원본 그림
        db 04h                          ; 6161  4bpp, 뱅크 4부터 연속 세 뱅크를 매핑
        db 02h,01h,00h                  ; 6162  타일 01h부터 2개, 속성 00h
        dw tiles_b04_6FE8               ; 6165  원본 그림
        db 04h                          ; 6167  4bpp, 뱅크 4부터 연속 세 뱅크를 매핑
        db 00h                          ; 6168  끝

; ---- tilescript_stage6   6169h-61B2h  (파일 08169h, 74바이트)
; 타일 스크립트: 스테이지 6.
; 레코드 {개수, 첫 타일, 속성, 원본 주소, 모드|뱅크}. FFh/FEh/FDh는 색 변환표, 00h는 끝. 읽는 곳: tile_script_run.
tilescript_stage6:
        db 0FDh,12h,34h,58h,0CFh        ; 6169  색 변환표: 픽셀 값 0–7 → 색 1,2,3,4,5,8,C,F
        db 36h,01h,05h                  ; 616E  타일 01h부터 54개, 속성 05h
        dw tiles_b05_95A8               ; 6171  원본 그림
        db 0C4h                         ; 6173  3bpp, 뱅크 4부터 연속 세 뱅크를 매핑
        db 34h,37h,05h                  ; 6174  타일 37h부터 52개, 속성 05h
        dw tiles_b05_95D8               ; 6177  원본 그림
        db 0E4h                         ; 6179  3bpp 좌우 뒤집기, 뱅크 4부터 연속 세 뱅크를 매핑
        db 01h,23h,00h                  ; 617A  타일 23h부터 1개, 속성 00h
        dw tiles_b05_98D8               ; 617D  원본 그림
        db 0C4h                         ; 617F  3bpp, 뱅크 4부터 연속 세 뱅크를 매핑
        db 03h,26h,00h                  ; 6180  타일 26h부터 3개, 속성 00h
        dw tiles_b05_9920               ; 6183  원본 그림
        db 0C4h                         ; 6185  3bpp, 뱅크 4부터 연속 세 뱅크를 매핑
        db 01h,57h,00h                  ; 6186  타일 57h부터 1개, 속성 00h
        dw tiles_b05_98D8               ; 6189  원본 그림
        db 0E4h                         ; 618B  3bpp 좌우 뒤집기, 뱅크 4부터 연속 세 뱅크를 매핑
        db 03h,5Ah,00h                  ; 618C  타일 5Ah부터 3개, 속성 00h
        dw tiles_b05_9920               ; 618F  원본 그림
        db 0E4h                         ; 6191  3bpp 좌우 뒤집기, 뱅크 4부터 연속 세 뱅크를 매핑
        db 0Dh,70h,00h                  ; 6192  타일 70h부터 13개, 속성 00h
        dw tiles_b05_9AB8               ; 6195  원본 그림
        db 0C4h                         ; 6197  3bpp, 뱅크 4부터 연속 세 뱅크를 매핑
        db 0Ah,7Dh,00h                  ; 6198  타일 7Dh부터 10개, 속성 00h
        dw tiles_b05_9B00               ; 619B  원본 그림
        db 0E4h                         ; 619D  3bpp 좌우 뒤집기, 뱅크 4부터 연속 세 뱅크를 매핑
        db 0FFh,3Fh                     ; 619E  색 변환표: 픽셀 값 0–1 → 색 3,F
        db 15h,90h,00h                  ; 61A0  타일 90h부터 21개, 속성 00h
        dw tiles_b05_9BF0               ; 61A3  원본 그림
        db 44h                          ; 61A5  1bpp, 뱅크 4부터 연속 세 뱅크를 매핑
        db 06h,0A5h,00h                 ; 61A6  타일 A5h부터 6개, 속성 00h
        dw tiles_b05_9C68               ; 61A9  원본 그림
        db 64h                          ; 61AB  1bpp 좌우 뒤집기, 뱅크 4부터 연속 세 뱅크를 매핑
        db 06h,0F0h,05h                 ; 61AC  타일 F0h부터 6개, 속성 05h
        dw tiles_b05_9C98               ; 61AF  원본 그림
        db 04h                          ; 61B1  4bpp, 뱅크 4부터 연속 세 뱅크를 매핑
        db 00h                          ; 61B2  끝

; ---- tilescript_boss_rooms   61B3h-61E8h  (파일 081B3h, 54바이트)
; 타일 스크립트: 스테이지 1–5 보스 구역(지역 묶음 6).
; 레코드 {개수, 첫 타일, 속성, 원본 주소, 모드|뱅크}. FFh/FEh/FDh는 색 변환표, 00h는 끝. 읽는 곳: tile_script_run.
tilescript_boss_rooms:
        db 0FDh,01h,23h,45h,0CFh        ; 61B3  색 변환표: 픽셀 값 0–7 → 색 0,1,2,3,4,5,C,F
        db 19h,01h,05h                  ; 61B8  타일 01h부터 25개, 속성 05h
        dw tiles_b12_B337               ; 61BB  원본 그림
        db 0CAh                         ; 61BD  3bpp, 뱅크 10부터 연속 세 뱅크를 매핑
        db 0Ah,20h,00h                  ; 61BE  타일 20h부터 10개, 속성 00h
        dw tiles_b12_B58F               ; 61C1  원본 그림
        db 0CAh                         ; 61C3  3bpp, 뱅크 10부터 연속 세 뱅크를 매핑
        db 04h,2Ah,00h                  ; 61C4  타일 2Ah부터 4개, 속성 00h
        dw tiles_b12_B61F               ; 61C7  원본 그림
        db 0EAh                         ; 61C9  3bpp 좌우 뒤집기, 뱅크 10부터 연속 세 뱅크를 매핑
        db 0FEh,02h,4Fh                 ; 61CA  색 변환표: 픽셀 값 0–3 → 색 0,2,4,F
        db 19h,30h,00h                  ; 61CD  타일 30h부터 25개, 속성 00h
        dw tiles_b12_B67F               ; 61D0  원본 그림
        db 8Ah                          ; 61D2  2bpp, 뱅크 10부터 연속 세 뱅크를 매핑
        db 0FEh,08h,0CFh                ; 61D3  색 변환표: 픽셀 값 0–3 → 색 0,8,C,F
        db 0Dh,51h,05h                  ; 61D6  타일 51h부터 13개, 속성 05h
        dw tiles_b12_B80F               ; 61D9  원본 그림
        db 8Ah                          ; 61DB  2bpp, 뱅크 10부터 연속 세 뱅크를 매핑
        db 12h,5Eh,05h                  ; 61DC  타일 5Eh부터 18개, 속성 05h
        dw tiles_b12_B8DF               ; 61DF  원본 그림
        db 0Ah                          ; 61E1  4bpp, 뱅크 10부터 연속 세 뱅크를 매핑
        db 03h,70h,05h                  ; 61E2  타일 70h부터 3개, 속성 05h
        dw tiles_b12_BA3F               ; 61E5  원본 그림
        db 2Ah                          ; 61E7  4bpp 좌우 뒤집기, 뱅크 10부터 연속 세 뱅크를 매핑
        db 00h                          ; 61E8  끝

; ---- tilescript_stage_common_a   61E9h-6270h  (파일 081E9h, 136바이트)
; 타일 스크립트: 스테이지 공용 타일 1.
; 레코드 {개수, 첫 타일, 속성, 원본 주소, 모드|뱅크}. FFh/FEh/FDh는 색 변환표, 00h는 끝. 읽는 곳: tile_script_run.
tilescript_stage_common_a:
        db 0FDh,03h,56h,9Ch,0EFh        ; 61E9  색 변환표: 픽셀 값 0–7 → 색 0,3,5,6,9,C,E,F
        db 02h,00h,00h                  ; 61EE  타일 00h부터 2개, 속성 00h
        dw tiles_b14_8B83               ; 61F1  원본 그림
        db 0CDh                         ; 61F3  3bpp, 뱅크 13부터 연속 세 뱅크를 매핑
        db 04h,02h,00h                  ; 61F4  타일 02h부터 4개, 속성 00h
        dw tiles_b14_8A7B               ; 61F7  원본 그림
        db 0CDh                         ; 61F9  3bpp, 뱅크 13부터 연속 세 뱅크를 매핑
        db 04h,20h,00h                  ; 61FA  타일 20h부터 4개, 속성 00h
        dw tiles_b14_8ADB               ; 61FD  원본 그림
        db 0CDh                         ; 61FF  3bpp, 뱅크 13부터 연속 세 뱅크를 매핑
        db 04h,24h,00h                  ; 6200  타일 24h부터 4개, 속성 00h
        dw tiles_b14_8ADB               ; 6203  원본 그림
        db 0CDh                         ; 6205  3bpp, 뱅크 13부터 연속 세 뱅크를 매핑
        db 02h,25h,00h                  ; 6206  타일 25h부터 2개, 속성 00h
        dw tiles_b14_8B3B               ; 6209  원본 그림
        db 0CDh                         ; 620B  3bpp, 뱅크 13부터 연속 세 뱅크를 매핑
        db 04h,40h,00h                  ; 620C  타일 40h부터 4개, 속성 00h
        dw tiles_b14_8B6B               ; 620F  원본 그림
        db 0CDh                         ; 6211  3bpp, 뱅크 13부터 연속 세 뱅크를 매핑
        db 04h,44h,00h                  ; 6212  타일 44h부터 4개, 속성 00h
        dw tiles_b14_8B6B               ; 6215  원본 그림
        db 0CDh                         ; 6217  3bpp, 뱅크 13부터 연속 세 뱅크를 매핑
        db 02h,45h,00h                  ; 6218  타일 45h부터 2개, 속성 00h
        dw tiles_b14_8BCB               ; 621B  원본 그림
        db 0CDh                         ; 621D  3bpp, 뱅크 13부터 연속 세 뱅크를 매핑
        db 04h,60h,00h                  ; 621E  타일 60h부터 4개, 속성 00h
        dw tiles_b14_8BFB               ; 6221  원본 그림
        db 0CDh                         ; 6223  3bpp, 뱅크 13부터 연속 세 뱅크를 매핑
        db 04h,64h,00h                  ; 6224  타일 64h부터 4개, 속성 00h
        dw tiles_b14_8BFB               ; 6227  원본 그림
        db 0CDh                         ; 6229  3bpp, 뱅크 13부터 연속 세 뱅크를 매핑
        db 02h,65h,00h                  ; 622A  타일 65h부터 2개, 속성 00h
        dw tiles_b14_8C5B               ; 622D  원본 그림
        db 0CDh                         ; 622F  3bpp, 뱅크 13부터 연속 세 뱅크를 매핑
        db 08h,80h,00h                  ; 6230  타일 80h부터 8개, 속성 00h
        dw tiles_b14_8C8B               ; 6233  원본 그림
        db 0CDh                         ; 6235  3bpp, 뱅크 13부터 연속 세 뱅크를 매핑
        db 0FDh,01h,23h,69h,0EFh        ; 6236  색 변환표: 픽셀 값 0–7 → 색 0,1,2,3,6,9,E,F
        db 06h,0Ah,00h                  ; 623B  타일 0Ah부터 6개, 속성 00h
        dw tiles_b05_9F9B               ; 623E  원본 그림
        db 0C4h                         ; 6240  3bpp, 뱅크 4부터 연속 세 뱅크를 매핑
        db 06h,2Ah,00h                  ; 6241  타일 2Ah부터 6개, 속성 00h
        dw tiles_b06_A02B               ; 6244  원본 그림
        db 0C4h                         ; 6246  3bpp, 뱅크 4부터 연속 세 뱅크를 매핑
        db 0FDh,01h,23h,0ADh,0EFh       ; 6247  색 변환표: 픽셀 값 0–7 → 색 0,1,2,3,A,D,E,F
        db 06h,10h,00h                  ; 624C  타일 10h부터 6개, 속성 00h
        dw tiles_b05_9F9B               ; 624F  원본 그림
        db 0C4h                         ; 6251  3bpp, 뱅크 4부터 연속 세 뱅크를 매핑
        db 06h,30h,00h                  ; 6252  타일 30h부터 6개, 속성 00h
        dw tiles_b06_A02B               ; 6255  원본 그림
        db 0C4h                         ; 6257  3bpp, 뱅크 4부터 연속 세 뱅크를 매핑
        db 02h,08h,00h                  ; 6258  타일 08h부터 2개, 속성 00h
        dw tiles_b05_9E9B               ; 625B  원본 그림
        db 04h                          ; 625D  4bpp, 뱅크 4부터 연속 세 뱅크를 매핑
        db 02h,28h,00h                  ; 625E  타일 28h부터 2개, 속성 00h
        dw tiles_b05_9EDB               ; 6261  원본 그림
        db 04h                          ; 6263  4bpp, 뱅크 4부터 연속 세 뱅크를 매핑
        db 02h,48h,00h                  ; 6264  타일 48h부터 2개, 속성 00h
        dw tiles_b05_9F1B               ; 6267  원본 그림
        db 04h                          ; 6269  4bpp, 뱅크 4부터 연속 세 뱅크를 매핑
        db 02h,68h,00h                  ; 626A  타일 68h부터 2개, 속성 00h
        dw tiles_b05_9F5B               ; 626D  원본 그림
        db 04h                          ; 626F  4bpp, 뱅크 4부터 연속 세 뱅크를 매핑
        db 00h                          ; 6270  끝

; ---- tilescript_stage_common_b   6271h-62A4h  (파일 08271h, 52바이트)
; 타일 스크립트: 스테이지 공용 타일 2(지역 묶음 6 미만에서만).
; 레코드 {개수, 첫 타일, 속성, 원본 주소, 모드|뱅크}. FFh/FEh/FDh는 색 변환표, 00h는 끝. 읽는 곳: tile_script_run.
tilescript_stage_common_b:
        db 0FEh,89h,0CFh                ; 6271  색 변환표: 픽셀 값 0–3 → 색 8,9,C,F
        db 0Dh,0C0h,05h                 ; 6274  타일 C0h부터 13개, 속성 05h
        dw tiles_b12_B087               ; 6277  원본 그림
        db 8Ah                          ; 6279  2bpp, 뱅크 10부터 연속 세 뱅크를 매핑
        db 07h,0CDh,00h                 ; 627A  타일 CDh부터 7개, 속성 00h
        dw tiles_b12_B157               ; 627D  원본 그림
        db 8Ah                          ; 627F  2bpp, 뱅크 10부터 연속 세 뱅크를 매핑
        db 03h,0D4h,00h                 ; 6280  타일 D4h부터 3개, 속성 00h
        dw tiles_b12_B1C7               ; 6283  원본 그림
        db 8Ah                          ; 6285  2bpp, 뱅크 10부터 연속 세 뱅크를 매핑
        db 03h,0D7h,00h                 ; 6286  타일 D7h부터 3개, 속성 00h
        dw tiles_b12_B1C7               ; 6289  원본 그림
        db 0AAh                         ; 628B  2bpp 좌우 뒤집기, 뱅크 10부터 연속 세 뱅크를 매핑
        db 0Fh,0DAh,05h                 ; 628C  타일 DAh부터 15개, 속성 05h
        dw tiles_b12_B1F7               ; 628F  원본 그림
        db 8Ah                          ; 6291  2bpp, 뱅크 10부터 연속 세 뱅크를 매핑
        db 03h,0E9h,00h                 ; 6292  타일 E9h부터 3개, 속성 00h
        dw tiles_b12_B2E7               ; 6295  원본 그림
        db 8Ah                          ; 6297  2bpp, 뱅크 10부터 연속 세 뱅크를 매핑
        db 02h,0ECh,05h                 ; 6298  타일 ECh부터 2개, 속성 05h
        dw tiles_b12_B317               ; 629B  원본 그림
        db 8Ah                          ; 629D  2bpp, 뱅크 10부터 연속 세 뱅크를 매핑
        db 02h,0EEh,05h                 ; 629E  타일 EEh부터 2개, 속성 05h
        dw tiles_b12_B317               ; 62A1  원본 그림
        db 0AAh                         ; 62A3  2bpp 좌우 뒤집기, 뱅크 10부터 연속 세 뱅크를 매핑
        db 00h                          ; 62A4  끝

; ---- tilescript_stage_map   62A5h-62D1h  (파일 082A5h, 45바이트)
; 타일 스크립트: 스테이지 지도 화면.
; 레코드 {개수, 첫 타일, 속성, 원본 주소, 모드|뱅크}. FFh/FEh/FDh는 색 변환표, 00h는 끝. 읽는 곳: tile_script_run.
tilescript_stage_map:
        db 0FEh,07h,0BFh                ; 62A5  색 변환표: 픽셀 값 0–3 → 색 0,7,B,F
        db 0Eh,01h,00h                  ; 62A8  타일 01h부터 14개, 속성 00h
        dw tiles_b09_AD48               ; 62AB  원본 그림
        db 87h                          ; 62AD  2bpp, 뱅크 7부터 연속 세 뱅크를 매핑
        db 07h,0Fh,00h                  ; 62AE  타일 0Fh부터 7개, 속성 00h
        dw tiles_b09_ADB8               ; 62B1  원본 그림
        db 0A7h                         ; 62B3  2bpp 좌우 뒤집기, 뱅크 7부터 연속 세 뱅크를 매핑
        db 0FEh,07h,0EFh                ; 62B4  색 변환표: 픽셀 값 0–3 → 색 0,7,E,F
        db 1Fh,16h,00h                  ; 62B7  타일 16h부터 31개, 속성 00h
        dw tiles_b09_AE28               ; 62BA  원본 그림
        db 87h                          ; 62BC  2bpp, 뱅크 7부터 연속 세 뱅크를 매핑
        db 0Ah,35h,00h                  ; 62BD  타일 35h부터 10개, 속성 00h
        dw tiles_b09_AF78               ; 62C0  원본 그림
        db 0A7h                         ; 62C2  2bpp 좌우 뒤집기, 뱅크 7부터 연속 세 뱅크를 매핑
        db 0FFh,7Fh                     ; 62C3  색 변환표: 픽셀 값 0–1 → 색 7,F
        db 0Ch,40h,00h                  ; 62C5  타일 40h부터 12개, 속성 00h
        dw tiles_b13_7DCB               ; 62C8  원본 그림
        db 4Dh                          ; 62CA  1bpp, 뱅크 13부터 연속 세 뱅크를 매핑
        db 0Dh,50h,00h                  ; 62CB  타일 50h부터 13개, 속성 00h
        dw tiles_b13_7ECB               ; 62CE  원본 그림
        db 4Dh                          ; 62D0  1bpp, 뱅크 13부터 연속 세 뱅크를 매핑
        db 00h                          ; 62D1  끝

; ---- tilescript_area_map   62D2h-632Ah  (파일 082D2h, 89바이트)
; 타일 스크립트: 지역 지도 화면.
; 레코드 {개수, 첫 타일, 속성, 원본 주소, 모드|뱅크}. FFh/FEh/FDh는 색 변환표, 00h는 끝. 읽는 곳: tile_script_run.
tilescript_area_map:
        db 0FFh,0F9h                    ; 62D2  색 변환표: 픽셀 값 0–1 → 색 F,9
        db 01h,01h,00h                  ; 62D4  타일 01h부터 1개, 속성 00h
        dw tiles_b09_B0F0               ; 62D7  원본 그림
        db 47h                          ; 62D9  1bpp, 뱅크 7부터 연속 세 뱅크를 매핑
        db 3Eh,02h,00h                  ; 62DA  타일 02h부터 62개, 속성 00h
        dw tiles_b09_B0F8               ; 62DD  원본 그림
        db 47h                          ; 62DF  1bpp, 뱅크 7부터 연속 세 뱅크를 매핑
        db 3Eh,40h,00h                  ; 62E0  타일 40h부터 62개, 속성 00h
        dw tiles_b09_B2E8               ; 62E3  원본 그림
        db 47h                          ; 62E5  1bpp, 뱅크 7부터 연속 세 뱅크를 매핑
        db 0Ah,80h,00h                  ; 62E6  타일 80h부터 10개, 속성 00h
        dw tiles_b09_B0F8               ; 62E9  원본 그림
        db 67h                          ; 62EB  1bpp 좌우 뒤집기, 뱅크 7부터 연속 세 뱅크를 매핑
        db 0FEh,0F1h,9Eh                ; 62EC  색 변환표: 픽셀 값 0–3 → 색 F,1,9,E
        db 07h,90h,00h                  ; 62EF  타일 90h부터 7개, 속성 00h
        dw tiles_b09_B4D8               ; 62F2  원본 그림
        db 87h                          ; 62F4  2bpp, 뱅크 7부터 연속 세 뱅크를 매핑
        db 0FEh,0F1h,9Ah                ; 62F5  색 변환표: 픽셀 값 0–3 → 색 F,1,9,A
        db 06h,97h,00h                  ; 62F8  타일 97h부터 6개, 속성 00h
        dw tiles_b09_B548               ; 62FB  원본 그림
        db 87h                          ; 62FD  2bpp, 뱅크 7부터 연속 세 뱅크를 매핑
        db 0FEh,0F1h,9Ch                ; 62FE  색 변환표: 픽셀 값 0–3 → 색 F,1,9,C
        db 05h,9Dh,00h                  ; 6301  타일 9Dh부터 5개, 속성 00h
        dw tiles_b09_B5A8               ; 6304  원본 그림
        db 87h                          ; 6306  2bpp, 뱅크 7부터 연속 세 뱅크를 매핑
        db 0FEh,0F1h,9Dh                ; 6307  색 변환표: 픽셀 값 0–3 → 색 F,1,9,D
        db 06h,0A2h,00h                 ; 630A  타일 A2h부터 6개, 속성 00h
        dw tiles_b09_B5F8               ; 630D  원본 그림
        db 87h                          ; 630F  2bpp, 뱅크 7부터 연속 세 뱅크를 매핑
        db 0FFh,09h                     ; 6310  색 변환표: 픽셀 값 0–1 → 색 0,9
        db 01h,0A8h,00h                 ; 6312  타일 A8h부터 1개, 속성 00h
        dw tiles_b09_B0F8               ; 6315  원본 그림
        db 47h                          ; 6317  1bpp, 뱅크 7부터 연속 세 뱅크를 매핑
        db 01h,0A9h,00h                 ; 6318  타일 A9h부터 1개, 속성 00h
        dw tiles_b09_B140               ; 631B  원본 그림
        db 47h                          ; 631D  1bpp, 뱅크 7부터 연속 세 뱅크를 매핑
        db 01h,0AAh,00h                 ; 631E  타일 AAh부터 1개, 속성 00h
        dw tiles_b09_B100               ; 6321  원본 그림
        db 67h                          ; 6323  1bpp 좌우 뒤집기, 뱅크 7부터 연속 세 뱅크를 매핑
        db 01h,0ABh,00h                 ; 6324  타일 ABh부터 1개, 속성 00h
        dw tiles_b09_B118               ; 6327  원본 그림
        db 67h                          ; 6329  1bpp 좌우 뒤집기, 뱅크 7부터 연속 세 뱅크를 매핑
        db 00h                          ; 632A  끝

; ---- 자료   632Bh-632Bh  (파일 0832Bh, 1바이트)
; 읽는 코드나 표를 찾지 못한 1바이트 (용도 미확인).
        db 00h                          ; 632B

; ---- tilescript_ending_picture2   632Ch-6370h  (파일 0832Ch, 69바이트)
; 타일 스크립트: 엔딩 그림 2.
; 레코드 {개수, 첫 타일, 속성, 원본 주소, 모드|뱅크}. FFh/FEh/FDh는 색 변환표, 00h는 끝. 읽는 곳: tile_script_run.
tilescript_ending_picture2:
        db 0FFh,6Dh                     ; 632C  색 변환표: 픽셀 값 0–1 → 색 6,D
        db 2Ah,01h,00h                  ; 632E  타일 01h부터 42개, 속성 00h
        dw tiles_b11_9B20               ; 6331  원본 그림
        db 4Ah                          ; 6333  1bpp, 뱅크 10부터 연속 세 뱅크를 매핑
        db 0FEh,01h,6Dh                 ; 6334  색 변환표: 픽셀 값 0–3 → 색 0,1,6,D
        db 30h,2Bh,00h                  ; 6337  타일 2Bh부터 48개, 속성 00h
        dw tiles_b11_9C70               ; 633A  원본 그림
        db 8Ah                          ; 633C  2bpp, 뱅크 10부터 연속 세 뱅크를 매핑
        db 1Dh,5Bh,00h                  ; 633D  타일 5Bh부터 29개, 속성 00h
        dw tiles_b11_9F70               ; 6340  원본 그림
        db 8Ah                          ; 6342  2bpp, 뱅크 10부터 연속 세 뱅크를 매핑
        db 0FEh,01h,0AEh                ; 6343  색 변환표: 픽셀 값 0–3 → 색 0,1,A,E
        db 16h,78h,00h                  ; 6346  타일 78h부터 22개, 속성 00h
        dw tiles_b12_A140               ; 6349  원본 그림
        db 8Ah                          ; 634B  2bpp, 뱅크 10부터 연속 세 뱅크를 매핑
        db 0FEh,06h,0DEh                ; 634C  색 변환표: 픽셀 값 0–3 → 색 0,6,D,E
        db 0Eh,8Eh,00h                  ; 634F  타일 8Eh부터 14개, 속성 00h
        dw tiles_b12_A2A0               ; 6352  원본 그림
        db 8Ah                          ; 6354  2bpp, 뱅크 10부터 연속 세 뱅크를 매핑
        db 0FEh,06h,0AEh                ; 6355  색 변환표: 픽셀 값 0–3 → 색 0,6,A,E
        db 01h,9Ch,00h                  ; 6358  타일 9Ch부터 1개, 속성 00h
        dw tiles_b12_A380               ; 635B  원본 그림
        db 8Ah                          ; 635D  2bpp, 뱅크 10부터 연속 세 뱅크를 매핑
        db 0FEh,06h,0AEh                ; 635E  색 변환표: 픽셀 값 0–3 → 색 0,6,A,E
        db 06h,9Dh,00h                  ; 6361  타일 9Dh부터 6개, 속성 00h
        dw tiles_b12_A390               ; 6364  원본 그림
        db 8Ah                          ; 6366  2bpp, 뱅크 10부터 연속 세 뱅크를 매핑
        db 0FEh,0Ah,0DEh                ; 6367  색 변환표: 픽셀 값 0–3 → 색 0,A,D,E
        db 03h,0A3h,00h                 ; 636A  타일 A3h부터 3개, 속성 00h
        dw tiles_b12_A3F0               ; 636D  원본 그림
        db 8Ah                          ; 636F  2bpp, 뱅크 10부터 연속 세 뱅크를 매핑
        db 00h                          ; 6370  끝

; ---- tilescript_ending_picture1   6371h-6389h  (파일 08371h, 25바이트)
; 타일 스크립트: 엔딩 그림 1.
; 레코드 {개수, 첫 타일, 속성, 원본 주소, 모드|뱅크}. FFh/FEh/FDh는 색 변환표, 00h는 끝. 읽는 곳: tile_script_run.
tilescript_ending_picture1:
        db 0FEh,04h,8Ch                 ; 6371  색 변환표: 픽셀 값 0–3 → 색 0,4,8,C
        db 16h,01h,00h                  ; 6374  타일 01h부터 22개, 속성 00h
        dw tiles_b14_81AB               ; 6377  원본 그림
        db 8Dh                          ; 6379  2bpp, 뱅크 13부터 연속 세 뱅크를 매핑
        db 0FEh,01h,23h                 ; 637A  색 변환표: 픽셀 값 0–3 → 색 0,1,2,3
        db 3Dh,17h,00h                  ; 637D  타일 17h부터 61개, 속성 00h
        dw tiles_b14_830B               ; 6380  원본 그림
        db 8Dh                          ; 6382  2bpp, 뱅크 13부터 연속 세 뱅크를 매핑
        db 3Ah,54h,00h                  ; 6383  타일 54h부터 58개, 속성 00h
        dw tiles_b14_86DB               ; 6386  원본 그림
        db 8Dh                          ; 6388  2bpp, 뱅크 13부터 연속 세 뱅크를 매핑
        db 00h                          ; 6389  끝

; ---- tilescript_message_window   638Ah-63A2h  (파일 0838Ah, 25바이트)
; 타일 스크립트: 메시지 창.
; 레코드 {개수, 첫 타일, 속성, 원본 주소, 모드|뱅크}. FFh/FEh/FDh는 색 변환표, 00h는 끝. 읽는 곳: tile_script_run.
tilescript_message_window:
        db 0FEh,07h,0BCh                ; 638A  색 변환표: 픽셀 값 0–3 → 색 0,7,B,C
        db 30h,01h,00h                  ; 638D  타일 01h부터 48개, 속성 00h
        dw tiles_b08_95D0               ; 6390  원본 그림
        db 87h                          ; 6392  2bpp, 뱅크 7부터 연속 세 뱅크를 매핑
        db 15h,30h,00h                  ; 6393  타일 30h부터 21개, 속성 00h
        dw tiles_b08_98C0               ; 6396  원본 그림
        db 87h                          ; 6398  2bpp, 뱅크 7부터 연속 세 뱅크를 매핑
        db 0FEh,0Dh,0BCh                ; 6399  색 변환표: 픽셀 값 0–3 → 색 0,D,B,C
        db 02h,45h,00h                  ; 639C  타일 45h부터 2개, 속성 00h
        dw tiles_b08_9A10               ; 639F  원본 그림
        db 87h                          ; 63A1  2bpp, 뱅크 7부터 연속 세 뱅크를 매핑
        db 00h                          ; 63A2  끝

; ---- tilescript_common   63A3h-63F7h  (파일 083A3h, 85바이트)
; 타일 스크립트: 공통 타일(load_common_tiles).
; 레코드 {개수, 첫 타일, 속성, 원본 주소, 모드|뱅크}. FFh/FEh/FDh는 색 변환표, 00h는 끝. 읽는 곳: tile_script_run.
tilescript_common:
        db 0FFh,0Ch                     ; 63A3  색 변환표: 픽셀 값 0–1 → 색 0,C
        db 0Dh,00h,00h                  ; 63A5  타일 00h부터 13개, 속성 00h
        dw tiles_b13_7D4B               ; 63A8  원본 그림
        db 4Dh                          ; 63AA  1bpp, 뱅크 13부터 연속 세 뱅크를 매핑
        db 0FFh,0Dh                     ; 63AB  색 변환표: 픽셀 값 0–1 → 색 0,D
        db 11h,0Ch,00h                  ; 63AD  타일 0Ch부터 17개, 속성 00h
        dw tiles_b13_7DAB               ; 63B0  원본 그림
        db 4Dh                          ; 63B2  1bpp, 뱅크 13부터 연속 세 뱅크를 매핑
        db 0FFh,0Ch                     ; 63B3  색 변환표: 픽셀 값 0–1 → 색 0,C
        db 11h,1Ch,00h                  ; 63B5  타일 1Ch부터 17개, 속성 00h
        dw tiles_b13_7E2B               ; 63B8  원본 그림
        db 4Dh                          ; 63BA  1bpp, 뱅크 13부터 연속 세 뱅크를 매핑
        db 0FFh,0Dh                     ; 63BB  색 변환표: 픽셀 값 0–1 → 색 0,D
        db 11h,2Ch,00h                  ; 63BD  타일 2Ch부터 17개, 속성 00h
        dw tiles_b13_7EAB               ; 63C0  원본 그림
        db 4Dh                          ; 63C2  1bpp, 뱅크 13부터 연속 세 뱅크를 매핑
        db 0FFh,0Ch                     ; 63C3  색 변환표: 픽셀 값 0–1 → 색 0,C
        db 05h,3Ch,00h                  ; 63C5  타일 3Ch부터 5개, 속성 00h
        dw tiles_b13_7F2B               ; 63C8  원본 그림
        db 4Dh                          ; 63CA  1bpp, 뱅크 13부터 연속 세 뱅크를 매핑
        db 0FFh,0Dh                     ; 63CB  색 변환표: 픽셀 값 0–1 → 색 0,D
        db 19h,40h,00h                  ; 63CD  타일 40h부터 25개, 속성 00h
        dw tiles_b13_7F4B               ; 63D0  원본 그림
        db 4Dh                          ; 63D2  1bpp, 뱅크 13부터 연속 세 뱅크를 매핑
        db 0FFh,0Ch                     ; 63D3  색 변환표: 픽셀 값 0–1 → 색 0,C
        db 09h,58h,00h                  ; 63D5  타일 58h부터 9개, 속성 00h
        dw tiles_b14_800B               ; 63D8  원본 그림
        db 4Dh                          ; 63DA  1bpp, 뱅크 13부터 연속 세 뱅크를 매핑
        db 0FFh,0Dh                     ; 63DB  색 변환표: 픽셀 값 0–1 → 색 0,D
        db 19h,60h,00h                  ; 63DD  타일 60h부터 25개, 속성 00h
        dw tiles_b14_804B               ; 63E0  원본 그림
        db 4Dh                          ; 63E2  1bpp, 뱅크 13부터 연속 세 뱅크를 매핑
        db 0FFh,0Ch                     ; 63E3  색 변환표: 픽셀 값 0–1 → 색 0,C
        db 08h,78h,00h                  ; 63E5  타일 78h부터 8개, 속성 00h
        dw tiles_b14_810B               ; 63E8  원본 그림
        db 4Dh                          ; 63EA  1bpp, 뱅크 13부터 연속 세 뱅크를 매핑
        db 20h,80h,00h                  ; 63EB  타일 80h부터 32개, 속성 00h
        dw tiles_b08_9A30               ; 63EE  원본 그림
        db 07h                          ; 63F0  4bpp, 뱅크 7부터 연속 세 뱅크를 매핑
        db 20h,0A0h,00h                 ; 63F1  타일 A0h부터 32개, 속성 00h
        dw tiles_b08_9DB0               ; 63F4  원본 그림
        db 07h                          ; 63F6  4bpp, 뱅크 7부터 연속 세 뱅크를 매핑
        db 00h                          ; 63F7  끝

; ---- 자료   63F8h-63F8h  (파일 083F8h, 1바이트)
; 읽는 코드나 표를 찾지 못한 1바이트 (용도 미확인).
        db 00h                          ; 63F8

; ---- tilescript_stage_common_c   63F9h-6422h  (파일 083F9h, 42바이트)
; 타일 스크립트: 스테이지 공용 타일 3.
; 레코드 {개수, 첫 타일, 속성, 원본 주소, 모드|뱅크}. FFh/FEh/FDh는 색 변환표, 00h는 끝. 읽는 곳: tile_script_run.
tilescript_stage_common_c:
        db 0FDh,06h,78h,9Fh,00h         ; 63F9  색 변환표: 픽셀 값 0–7 → 색 0,6,7,8,9,F,0,0
        db 04h,1Ch,00h                  ; 63FE  타일 1Ch부터 4개, 속성 00h
        dw tiles_b12_BB1F               ; 6401  원본 그림
        db 0CAh                         ; 6403  3bpp, 뱅크 10부터 연속 세 뱅크를 매핑
        db 04h,3Ch,00h                  ; 6404  타일 3Ch부터 4개, 속성 00h
        dw tiles_b12_BB7F               ; 6407  원본 그림
        db 0CAh                         ; 6409  3bpp, 뱅크 10부터 연속 세 뱅크를 매핑
        db 04h,5Ch,00h                  ; 640A  타일 5Ch부터 4개, 속성 00h
        dw tiles_b12_BBDF               ; 640D  원본 그림
        db 0CAh                         ; 640F  3bpp, 뱅크 10부터 연속 세 뱅크를 매핑
        db 04h,7Ch,00h                  ; 6410  타일 7Ch부터 4개, 속성 00h
        dw tiles_b12_BC3F               ; 6413  원본 그림
        db 0CAh                         ; 6415  3bpp, 뱅크 10부터 연속 세 뱅크를 매핑
        db 04h,9Ch,00h                  ; 6416  타일 9Ch부터 4개, 속성 00h
        dw tiles_b12_BC9F               ; 6419  원본 그림
        db 0CAh                         ; 641B  3bpp, 뱅크 10부터 연속 세 뱅크를 매핑
        db 04h,0BCh,00h                 ; 641C  타일 BCh부터 4개, 속성 00h
        dw tiles_b12_BCFF               ; 641F  원본 그림
        db 0CAh                         ; 6421  3bpp, 뱅크 10부터 연속 세 뱅크를 매핑
        db 00h                          ; 6422  끝

; ---- tilescript_stage_common_d   6423h-642Fh  (파일 08423h, 13바이트)
; 타일 스크립트: 스테이지 공용 타일 4.
; 레코드 {개수, 첫 타일, 속성, 원본 주소, 모드|뱅크}. FFh/FEh/FDh는 색 변환표, 00h는 끝. 읽는 곳: tile_script_run.
tilescript_stage_common_d:
        db 02h,1Ah,00h                  ; 6423  타일 1Ah부터 2개, 속성 00h
        dw tiles_b12_BD5F               ; 6426  원본 그림
        db 0Ah                          ; 6428  4bpp, 뱅크 10부터 연속 세 뱅크를 매핑
        db 02h,3Ah,00h                  ; 6429  타일 3Ah부터 2개, 속성 00h
        dw tiles_b12_BD9F               ; 642C  원본 그림
        db 0Ah                          ; 642E  4bpp, 뱅크 10부터 연속 세 뱅크를 매핑
        db 00h                          ; 642F  끝

; ---- tilescript_stage_common_e   6430h-6442h  (파일 08430h, 19바이트)
; 타일 스크립트: 스테이지 공용 타일 5(보스 구역에서는 쓰지 않음).
; 레코드 {개수, 첫 타일, 속성, 원본 주소, 모드|뱅크}. FFh/FEh/FDh는 색 변환표, 00h는 끝. 읽는 곳: tile_script_run.
tilescript_stage_common_e:
        db 03h,1Dh,00h                  ; 6430  타일 1Dh부터 3개, 속성 00h
        dw tiles_b12_BDDF               ; 6433  원본 그림
        db 0Ah                          ; 6435  4bpp, 뱅크 10부터 연속 세 뱅크를 매핑
        db 03h,3Dh,00h                  ; 6436  타일 3Dh부터 3개, 속성 00h
        dw tiles_b12_BE3F               ; 6439  원본 그림
        db 0Ah                          ; 643B  4bpp, 뱅크 10부터 연속 세 뱅크를 매핑
        db 03h,5Dh,00h                  ; 643C  타일 5Dh부터 3개, 속성 00h
        dw tiles_b12_BE9F               ; 643F  원본 그림
        db 0Ah                          ; 6441  4bpp, 뱅크 10부터 연속 세 뱅크를 매핑
        db 00h                          ; 6442  끝

; ---- tilescript_title_a   6443h-6457h  (파일 08443h, 21바이트)
; 타일 스크립트: 타이틀 그림 A.
; 레코드 {개수, 첫 타일, 속성, 원본 주소, 모드|뱅크}. FFh/FEh/FDh는 색 변환표, 00h는 끝. 읽는 곳: tile_script_run.
tilescript_title_a:
        db 0FFh,0Ch                     ; 6443  색 변환표: 픽셀 값 0–1 → 색 0,C
        db 40h,01h,00h                  ; 6445  타일 01h부터 64개, 속성 00h
        dw tiles_b13_6368               ; 6448  원본 그림
        db 4Dh                          ; 644A  1bpp, 뱅크 13부터 연속 세 뱅크를 매핑
        db 40h,41h,00h                  ; 644B  타일 41h부터 64개, 속성 00h
        dw tiles_b13_6568               ; 644E  원본 그림
        db 4Dh                          ; 6450  1bpp, 뱅크 13부터 연속 세 뱅크를 매핑
        db 36h,81h,00h                  ; 6451  타일 81h부터 54개, 속성 00h
        dw tiles_b13_6768               ; 6454  원본 그림
        db 4Dh                          ; 6456  1bpp, 뱅크 13부터 연속 세 뱅크를 매핑
        db 00h                          ; 6457  끝

; ---- tilescript_title_b   6458h-6467h  (파일 08458h, 16바이트)
; 타일 스크립트: 타이틀 그림 B.
; 레코드 {개수, 첫 타일, 속성, 원본 주소, 모드|뱅크}. FFh/FEh/FDh는 색 변환표, 00h는 끝. 읽는 곳: tile_script_run.
tilescript_title_b:
        db 0FEh,07h,0CFh                ; 6458  색 변환표: 픽셀 값 0–3 → 색 0,7,C,F
        db 40h,01h,00h                  ; 645B  타일 01h부터 64개, 속성 00h
        dw tiles_b13_6960               ; 645E  원본 그림
        db 8Dh                          ; 6460  2bpp, 뱅크 13부터 연속 세 뱅크를 매핑
        db 31h,41h,00h                  ; 6461  타일 41h부터 49개, 속성 00h
        dw tiles_b13_6D60               ; 6464  원본 그림
        db 8Dh                          ; 6466  2bpp, 뱅크 13부터 연속 세 뱅크를 매핑
        db 00h                          ; 6467  끝

; ---- tilescript_title_logo   6468h-6477h  (파일 08468h, 16바이트)
; 타일 스크립트: 타이틀 로고.
; 레코드 {개수, 첫 타일, 속성, 원본 주소, 모드|뱅크}. FFh/FEh/FDh는 색 변환표, 00h는 끝. 읽는 곳: tile_script_run.
tilescript_title_logo:
        db 0FEh,07h,0CFh                ; 6468  색 변환표: 픽셀 값 0–3 → 색 0,7,C,F
        db 40h,01h,00h                  ; 646B  타일 01h부터 64개, 속성 00h
        dw tiles_b13_7150               ; 646E  원본 그림
        db 8Dh                          ; 6470  2bpp, 뱅크 13부터 연속 세 뱅크를 매핑
        db 0Bh,41h,00h                  ; 6471  타일 41h부터 11개, 속성 00h
        dw tiles_b13_7550               ; 6474  원본 그림
        db 8Dh                          ; 6476  2bpp, 뱅크 13부터 연속 세 뱅크를 매핑
        db 00h                          ; 6477  끝

; ---- tiles_b04_6478   6478h-672Fh  (파일 08478h, 696바이트)
; 8x8 타일 그림, 3bpp, 29개.
; 쓰는 곳: 스테이지 1의 타일 01h부터 29개; 스테이지 1의 타일 1Eh부터 20개.
tiles_b04_6478:
        incbin "../data/bank04/b04_6478_tiles_3bpp.bin"     ; 6478

; ---- tiles_b04_6730   6730h-6B7Fh  (파일 08730h, 1104바이트)
; 8x8 타일 그림, 3bpp, 46개.
; 쓰는 곳: 스테이지 1의 타일 32h부터 46개; 스테이지 1의 타일 60h부터 35개.
tiles_b04_6730:
        incbin "../data/bank04/b04_6730_tiles_3bpp.bin"     ; 6730

; ---- tiles_b04_6B80   6B80h-6C87h  (파일 08B80h, 264바이트)
; 8x8 타일 그림, 3bpp, 11개.
; 쓰는 곳: 스테이지 1의 타일 83h부터 11개; 스테이지 1의 타일 A5h부터 11개.
tiles_b04_6B80:
        incbin "../data/bank04/b04_6B80_tiles_3bpp.bin"     ; 6B80

; ---- tiles_b04_6C88   6C88h-6D2Fh  (파일 08C88h, 168바이트)
; 8x8 타일 그림, 3bpp, 7개.
; 쓰는 곳: 스테이지 1의 타일 8Eh부터 7개; 스테이지 1의 타일 B0h부터 7개.
tiles_b04_6C88:
        incbin "../data/bank04/b04_6C88_tiles_3bpp.bin"     ; 6C88

; ---- tiles_b04_6D30   6D30h-6E1Fh  (파일 08D30h, 240바이트)
; 8x8 타일 그림, 3bpp, 10개.
; 쓰는 곳: 스테이지 1의 타일 95h부터 10개.
tiles_b04_6D30:
        incbin "../data/bank04/b04_6D30_tiles_3bpp.bin"     ; 6D30

; ---- tiles_b04_6E20   6E20h-6EAFh  (파일 08E20h, 144바이트)
; 8x8 타일 그림, 3bpp, 6개.
; 쓰는 곳: 스테이지 1의 타일 9Fh부터 6개.
tiles_b04_6E20:
        incbin "../data/bank04/b04_6E20_tiles_3bpp.bin"     ; 6E20

; ---- tiles_b04_6EB0   6EB0h-6F27h  (파일 08EB0h, 120바이트)
; 8x8 타일 그림, 3bpp, 5개.
; 쓰는 곳: 스테이지 1의 타일 B7h부터 5개; 스테이지 1의 타일 BCh부터 4개.
tiles_b04_6EB0:
        incbin "../data/bank04/b04_6EB0_tiles_3bpp.bin"     ; 6EB0

; ---- tiles_b04_6F28   6F28h-6FE7h  (파일 08F28h, 192바이트)
; 8x8 타일 그림, 4bpp, 6개.
; 쓰는 곳: 스테이지 1의 타일 F0h부터 6개.
tiles_b04_6F28:
        incbin "../data/bank04/b04_6F28_tiles_4bpp.bin"     ; 6F28

; ---- tiles_b04_6FE8   6FE8h-7027h  (파일 08FE8h, 64바이트)
; 8x8 타일 그림, 4bpp, 2개.
; 쓰는 곳: 스테이지 5의 타일 01h부터 2개.
tiles_b04_6FE8:
        incbin "../data/bank04/b04_6FE8_tiles_4bpp.bin"     ; 6FE8

; ---- tiles_b04_7028   7028h-71EFh  (파일 09028h, 456바이트)
; 8x8 타일 그림, 3bpp, 19개.
; 쓰는 곳: 스테이지 5의 타일 03h부터 19개.
tiles_b04_7028:
        incbin "../data/bank04/b04_7028_tiles_3bpp.bin"     ; 7028

; ---- tiles_b04_71F0   71F0h-74BFh  (파일 091F0h, 720바이트)
; 8x8 타일 그림, 3bpp, 30개.
; 쓰는 곳: 스테이지 5의 타일 20h부터 30개.
tiles_b04_71F0:
        incbin "../data/bank04/b04_71F0_tiles_3bpp.bin"     ; 71F0

; ---- tiles_b04_74C0   74C0h-77BFh  (파일 094C0h, 768바이트)
; 8x8 타일 그림, 3bpp, 32개.
; 쓰는 곳: 스테이지 5의 타일 40h부터 32개.
tiles_b04_74C0:
        incbin "../data/bank04/b04_74C0_tiles_3bpp.bin"     ; 74C0

; ---- tiles_b04_77C0   77C0h-7B67h  (파일 097C0h, 936바이트)
; 8x8 타일 그림, 3bpp, 39개.
; 쓰는 곳: 스테이지 5의 타일 60h부터 39개.
tiles_b04_77C0:
        incbin "../data/bank04/b04_77C0_tiles_3bpp.bin"     ; 77C0

; ---- tiles_b04_7B68   7B68h-7C27h  (파일 09B68h, 192바이트)
; 8x8 타일 그림, 4bpp, 6개.
; 쓰는 곳: 스테이지 5의 타일 F0h부터 6개.
tiles_b04_7B68:
        incbin "../data/bank04/b04_7B68_tiles_4bpp.bin"     ; 7B68

; ---- tiles_b04_7C28   7C28h-7FFFh  (파일 09C28h, 984바이트)
; 8x8 타일 그림, 4bpp (뱅크 경계에 걸쳐 나뉜 조각).
; 쓰는 곳: 스테이지 2의 타일 01h부터 35개; 스테이지 2의 타일 28h부터 1개.
tiles_b04_7C28:
        incbin "../data/bank04/b04_7C28_tiles_4bpp.bin"     ; 7C28

; ---- 뱅크 4 끝
