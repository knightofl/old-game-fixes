; =============================================================================================
; 불새 봉황편 (火の鳥 鳳凰編, Konami RC747, MSX2) - 뱅크 7
; ROM 파일 0E000h-0FFFFh, 실행 창 6000h-7FFFh
; 데이터: 구역별 적 그림 목록과 스프라이트 그림.
;
; 줄 끝 주석: CPU 주소, 설명. RAM 이름은 ram.inc, BIOS·매퍼 이름은 msx.inc에 있다.
; "(추정)"은 코드만으로 확정하지 못한 해석, "(용도 미확인)"은 쓰임을 찾지 못한 것이다.
; =============================================================================================

        include "msx.inc"
        include "ram.inc"

; ---- 다른 뱅크의 데이터 (줄 끝이 뱅크 번호)
sprite_b08_85B3:                     equ 85B3h     ; bank 8
sprite_b08_886D:                     equ 886Dh     ; bank 8
sprite_b08_8C19:                     equ 8C19h     ; bank 8
sprite_b08_8DE0:                     equ 8DE0h     ; bank 8
sprite_b08_90A2:                     equ 90A2h     ; bank 8
sprite_b08_9398:                     equ 9398h     ; bank 8
sprite_b08_93E7:                     equ 93E7h     ; bank 8
sprite_b08_9429:                     equ 9429h     ; bank 8
sprite_b08_9467:                     equ 9467h     ; bank 8
sprite_b08_94A4:                     equ 94A4h     ; bank 8
sprite_b08_94E6:                     equ 94E6h     ; bank 8
sprite_b08_9528:                     equ 9528h     ; bank 8
sprite_b08_9569:                     equ 9569h     ; bank 8

        org  6000h

; ---- tbl_area_sprite_list_ptr   6000h-602Fh  (파일 0E000h, 48바이트)
; 구역(g_area)별 적 그림 목록 주소.
tbl_area_sprite_list_ptr:
        dw sprlist_b07_605C             ; 6000  [0] 구역 0(스테이지 1, 1열)
        dw sprlist_b07_605C             ; 6002  [1] 구역 1(스테이지 1, 2열)
        dw sprlist_b07_606B             ; 6004  [2] 구역 2(스테이지 1, 3열)
        dw sprlist_b07_607E             ; 6006  [3] 구역 3(스테이지 2, 1열)
        dw sprlist_b07_607E             ; 6008  [4] 구역 4(스테이지 2, 2열)
        dw sprlist_b07_6093             ; 600A  [5] 구역 5(스테이지 2, 3열)
        dw sprlist_b07_60A6             ; 600C  [6] 구역 6(스테이지 3, 1열)
        dw sprlist_b07_60A6             ; 600E  [7] 구역 7(스테이지 3, 2열)
        dw sprlist_b07_60A6             ; 6010  [8] 구역 8(스테이지 3, 3열)
        dw sprlist_b07_60B3             ; 6012  [9] 구역 9(스테이지 4, 1열)
        dw sprlist_b07_60C4             ; 6014  [10] 구역 10(스테이지 4, 2열)
        dw sprlist_b07_60D1             ; 6016  [11] 구역 11(스테이지 4, 3열)
        dw sprlist_b07_60E0             ; 6018  [12] 구역 12(스테이지 5, 1열)
        dw sprlist_b07_60F3             ; 601A  [13] 구역 13(스테이지 5, 2열)
        dw sprlist_b07_6104             ; 601C  [14] 구역 14(스테이지 5, 3열)
        dw sprlist_b07_6115             ; 601E  [15] 구역 15(스테이지 6, 1열)
        dw sprlist_b07_612A             ; 6020  [16] 구역 16(스테이지 6, 2열)
        dw sprlist_b07_6135             ; 6022  [17] 구역 17(스테이지 6, 3열)
        dw sprlist_b07_6146             ; 6024  [18] 구역 18(스테이지 1 보스 구역)
        dw sprlist_b07_614D             ; 6026  [19] 구역 19(스테이지 2 보스 구역)
        dw sprlist_b07_6156             ; 6028  [20] 구역 20(스테이지 3 보스 구역)
        dw sprlist_b07_615D             ; 602A  [21] 구역 21(스테이지 4 보스 구역)
        dw sprlist_b07_6162             ; 602C  [22] 구역 22(스테이지 5 보스 구역)
        dw sprlist_b07_6169             ; 602E  [23] 구역 23(스테이지 6 보스 구역)

; ---- spriteload_common   6030h-604Bh  (파일 0E030h, 28바이트)
; 게임 공통 스프라이트 읽기 목록(sprite_script_run).
; 0 = RLE {원본, VRAM}, 1 = 좌우 뒤집기 {VRAM 원본, 개수, VRAM 대상}, 2 이상 = 비압축 {원본, 길이, VRAM}, FFh 끝.
spriteload_common:
        db 00h                          ; 6030  RLE 전개 → VRAM F880h
        dw sprite_b07_70BC              ; 6031
        db 80h,0F8h                     ; 6033
        db 00h                          ; 6035  RLE 전개 → VRAM F8C0h
        dw sprite_b07_7173              ; 6036
        db 0C0h,0F8h                    ; 6038
        db 00h                          ; 603A  RLE 전개 → VRAM F940h
        dw sprite_b07_72D5              ; 603B
        db 40h,0F9h                     ; 603D
        db 00h                          ; 603F  RLE 전개 → VRAM FA40h
        dw sprite_b07_72C0              ; 6040
        db 40h,0FAh                     ; 6042
        db 02h                          ; 6044  그대로 복사: 32바이트 → VRAM FA60h
        dw sprite_b07_7153              ; 6045
        db 20h,00h,60h,0FAh             ; 6047
        db 0FFh                         ; 604B  끝

; ---- spritescript_b07_604C   604Ch-605Bh  (파일 0E04Ch, 16바이트)
; 타이틀 등 스테이지가 아닌 화면 스프라이트 읽기 목록(sprite_script_run).
; 0 = RLE {원본, VRAM}, 1 = 좌우 뒤집기 {VRAM 원본, 개수, VRAM 대상}, 2 이상 = 비압축 {원본, 길이, VRAM}, FFh 끝.
spritescript_b07_604C:
        db 00h                          ; 604C  RLE 전개 → VRAM F800h
        dw sprite_b07_73DA              ; 604D
        db 00h,0F8h                     ; 604F
        db 00h                          ; 6051  RLE 전개 → VRAM F880h
        dw sprite_b07_73C0              ; 6052
        db 80h,0F8h                     ; 6054
        db 00h                          ; 6056  RLE 전개 → VRAM F8A0h
        dw sprite_b07_73C7              ; 6057
        db 0A0h,0F8h                    ; 6059
        db 0FFh                         ; 605B  끝

; ---- sprlist_b07_605C   605Ch-606Ah  (파일 0E05Ch, 15바이트)
; 구역 0, 1에서 읽어 둘 적 그림 목록. {그림 번호, 놓을 패턴 번호}, FFh 끝.
; 그림 번호는 tbl_type_sprite_desc의 색인이다. 읽는 곳: load_type_sprite_list.
sprlist_b07_605C:
        db 0Bh,50h                      ; 605C  객체 A 0Dh(납작한 것) 그림 → 패턴 50h (VRAM FA80h)
        db 0Ah,68h                      ; 605E  객체 A 0Ch(이빨 난 네모 얼굴) 그림 → 패턴 68h (VRAM FB40h)
        db 02h,70h                      ; 6060  객체 A 03h(뿔 난 머리) 그림 → 패턴 70h (VRAM FB80h)
        db 13h,80h                      ; 6062  객체 A 15h(회색 바위) 그림 → 패턴 80h (VRAM FC00h)
        db 06h,90h                      ; 6064  객체 A 07h(웅크린 괴물) 그림 → 패턴 90h (VRAM FC80h)
        db 10h,0A0h                     ; 6066  객체 A 12h(날벌레) 그림 → 패턴 A0h (VRAM FD00h)
        db 00h,0B0h                     ; 6068  객체 A 01h(날개 달린 작은 괴물) 그림 → 패턴 B0h (VRAM FD80h)
        db 0FFh                         ; 606A  끝

; ---- sprlist_b07_606B   606Bh-607Dh  (파일 0E06Bh, 19바이트)
; 구역 2에서 읽어 둘 적 그림 목록. {그림 번호, 놓을 패턴 번호}, FFh 끝.
; 그림 번호는 tbl_type_sprite_desc의 색인이다. 읽는 곳: load_type_sprite_list.
sprlist_b07_606B:
        db 0Bh,58h                      ; 606B  객체 A 0Dh(납작한 것) 그림 → 패턴 58h (VRAM FAC0h)
        db 0Ah,50h                      ; 606D  객체 A 0Ch(이빨 난 네모 얼굴) 그림 → 패턴 50h (VRAM FA80h)
        db 02h,90h                      ; 606F  객체 A 03h(뿔 난 머리) 그림 → 패턴 90h (VRAM FC80h)
        db 13h,70h                      ; 6071  객체 A 15h(회색 바위) 그림 → 패턴 70h (VRAM FB80h)
        db 06h,80h                      ; 6073  객체 A 07h(웅크린 괴물) 그림 → 패턴 80h (VRAM FC00h)
        db 10h,0A0h                     ; 6075  객체 A 12h(날벌레) 그림 → 패턴 A0h (VRAM FD00h)
        db 00h,0B0h                     ; 6077  객체 A 01h(날개 달린 작은 괴물) 그림 → 패턴 B0h (VRAM FD80h)
        db 03h,0D0h                     ; 6079  객체 A 04h(붉은 뿔 악마) 그림 → 패턴 D0h (VRAM FE80h)
        db 04h,0F8h                     ; 607B  객체 A 05h(붉은 뿔 머리) 그림 → 패턴 F8h (VRAM FFC0h)
        db 0FFh                         ; 607D  끝

; ---- sprlist_b07_607E   607Eh-6092h  (파일 0E07Eh, 21바이트)
; 구역 3, 4에서 읽어 둘 적 그림 목록. {그림 번호, 놓을 패턴 번호}, FFh 끝.
; 그림 번호는 tbl_type_sprite_desc의 색인이다. 읽는 곳: load_type_sprite_list.
sprlist_b07_607E:
        db 01h,50h                      ; 607E  객체 A 02h(괴물 얼굴) 그림 → 패턴 50h (VRAM FA80h)
        db 0Eh,58h                      ; 6080  객체 A 10h(땅속 머리) 그림 → 패턴 58h (VRAM FAC0h)
        db 0Fh,78h                      ; 6082  객체 A 11h(미로 배회형) 그림 → 패턴 78h (VRAM FBC0h)
        db 11h,88h                      ; 6084  객체 A 13h(해골) 그림 → 패턴 88h (VRAM FC40h)
        db 0Bh,90h                      ; 6086  객체 A 0Dh(납작한 것) 그림 → 패턴 90h (VRAM FC80h)
        db 05h,0A8h                     ; 6088  객체 A 06h(웃는 둥근 머리) 그림 → 패턴 A8h (VRAM FD40h)
        db 0Ch,0B8h                     ; 608A  객체 A 0Eh(방울 모양 괴물) 그림 → 패턴 B8h (VRAM FDC0h)
        db 0Ah,0C8h                     ; 608C  객체 A 0Ch(이빨 난 네모 얼굴) 그림 → 패턴 C8h (VRAM FE40h)
        db 14h,0D0h                     ; 608E  객체 A 16h 그림 → 패턴 D0h (VRAM FE80h)
        db 13h,0E0h                     ; 6090  객체 A 15h(회색 바위) 그림 → 패턴 E0h (VRAM FF00h)
        db 0FFh                         ; 6092  끝

; ---- sprlist_b07_6093   6093h-60A5h  (파일 0E093h, 19바이트)
; 구역 5에서 읽어 둘 적 그림 목록. {그림 번호, 놓을 패턴 번호}, FFh 끝.
; 그림 번호는 tbl_type_sprite_desc의 색인이다. 읽는 곳: load_type_sprite_list.
sprlist_b07_6093:
        db 03h,50h                      ; 6093  객체 A 04h(붉은 뿔 악마) 그림 → 패턴 50h (VRAM FA80h)
        db 0Eh,78h                      ; 6095  객체 A 10h(땅속 머리) 그림 → 패턴 78h (VRAM FBC0h)
        db 0Bh,98h                      ; 6097  객체 A 0Dh(납작한 것) 그림 → 패턴 98h (VRAM FCC0h)
        db 08h,0B0h                     ; 6099  객체 A 0Ah(눈알 머리) 그림 → 패턴 B0h (VRAM FD80h)
        db 09h,0B0h                     ; 609B  객체 A 0Bh(눈알 몸통) 그림 → 패턴 B0h (VRAM FD80h)
        db 04h,0C0h                     ; 609D  객체 A 05h(붉은 뿔 머리) 그림 → 패턴 C0h (VRAM FE00h)
        db 05h,0C8h                     ; 609F  객체 A 06h(웃는 둥근 머리) 그림 → 패턴 C8h (VRAM FE40h)
        db 12h,0D8h                     ; 60A1  객체 A 14h(세 갈래 회전체) 그림 → 패턴 D8h (VRAM FEC0h)
        db 13h,0E8h                     ; 60A3  객체 A 15h(회색 바위) 그림 → 패턴 E8h (VRAM FF40h)
        db 0FFh                         ; 60A5  끝

; ---- sprlist_b07_60A6   60A6h-60B2h  (파일 0E0A6h, 13바이트)
; 구역 6, 7, 8에서 읽어 둘 적 그림 목록. {그림 번호, 놓을 패턴 번호}, FFh 끝.
; 그림 번호는 tbl_type_sprite_desc의 색인이다. 읽는 곳: load_type_sprite_list.
sprlist_b07_60A6:
        db 0Dh,50h                      ; 60A6  객체 A 0Fh(큰 도약 괴물) 그림 → 패턴 50h (VRAM FA80h)
        db 0Eh,70h                      ; 60A8  객체 A 10h(땅속 머리) 그림 → 패턴 70h (VRAM FB80h)
        db 05h,90h                      ; 60AA  객체 A 06h(웃는 둥근 머리) 그림 → 패턴 90h (VRAM FC80h)
        db 01h,0A0h                     ; 60AC  객체 A 02h(괴물 얼굴) 그림 → 패턴 A0h (VRAM FD00h)
        db 10h,0B0h                     ; 60AE  객체 A 12h(날벌레) 그림 → 패턴 B0h (VRAM FD80h)
        db 13h,0C0h                     ; 60B0  객체 A 15h(회색 바위) 그림 → 패턴 C0h (VRAM FE00h)
        db 0FFh                         ; 60B2  끝

; ---- sprlist_b07_60B3   60B3h-60C3h  (파일 0E0B3h, 17바이트)
; 구역 9에서 읽어 둘 적 그림 목록. {그림 번호, 놓을 패턴 번호}, FFh 끝.
; 그림 번호는 tbl_type_sprite_desc의 색인이다. 읽는 곳: load_type_sprite_list.
sprlist_b07_60B3:
        db 12h,50h                      ; 60B3  객체 A 14h(세 갈래 회전체) 그림 → 패턴 50h (VRAM FA80h)
        db 10h,60h                      ; 60B5  객체 A 12h(날벌레) 그림 → 패턴 60h (VRAM FB00h)
        db 0Bh,70h                      ; 60B7  객체 A 0Dh(납작한 것) 그림 → 패턴 70h (VRAM FB80h)
        db 15h,88h                      ; 60B9  객체 A 17h(천을 쓴 형상) 그림 → 패턴 88h (VRAM FC40h)
        db 05h,90h                      ; 60BB  객체 A 06h(웃는 둥근 머리) 그림 → 패턴 90h (VRAM FC80h)
        db 08h,0A0h                     ; 60BD  객체 A 0Ah(눈알 머리) 그림 → 패턴 A0h (VRAM FD00h)
        db 09h,0A0h                     ; 60BF  객체 A 0Bh(눈알 몸통) 그림 → 패턴 A0h (VRAM FD00h)
        db 13h,0B0h                     ; 60C1  객체 A 15h(회색 바위) 그림 → 패턴 B0h (VRAM FD80h)
        db 0FFh                         ; 60C3  끝

; ---- sprlist_b07_60C4   60C4h-60D0h  (파일 0E0C4h, 13바이트)
; 구역 10에서 읽어 둘 적 그림 목록. {그림 번호, 놓을 패턴 번호}, FFh 끝.
; 그림 번호는 tbl_type_sprite_desc의 색인이다. 읽는 곳: load_type_sprite_list.
sprlist_b07_60C4:
        db 13h,50h                      ; 60C4  객체 A 15h(회색 바위) 그림 → 패턴 50h (VRAM FA80h)
        db 0Bh,60h                      ; 60C6  객체 A 0Dh(납작한 것) 그림 → 패턴 60h (VRAM FB00h)
        db 15h,78h                      ; 60C8  객체 A 17h(천을 쓴 형상) 그림 → 패턴 78h (VRAM FBC0h)
        db 12h,80h                      ; 60CA  객체 A 14h(세 갈래 회전체) 그림 → 패턴 80h (VRAM FC00h)
        db 07h,90h                      ; 60CC  객체 A 09h(작은 도깨비) 그림 → 패턴 90h (VRAM FC80h)
        db 0Eh,0A0h                     ; 60CE  객체 A 10h(땅속 머리) 그림 → 패턴 A0h (VRAM FD00h)
        db 0FFh                         ; 60D0  끝

; ---- sprlist_b07_60D1   60D1h-60DFh  (파일 0E0D1h, 15바이트)
; 구역 11에서 읽어 둘 적 그림 목록. {그림 번호, 놓을 패턴 번호}, FFh 끝.
; 그림 번호는 tbl_type_sprite_desc의 색인이다. 읽는 곳: load_type_sprite_list.
sprlist_b07_60D1:
        db 12h,50h                      ; 60D1  객체 A 14h(세 갈래 회전체) 그림 → 패턴 50h (VRAM FA80h)
        db 15h,60h                      ; 60D3  객체 A 17h(천을 쓴 형상) 그림 → 패턴 60h (VRAM FB00h)
        db 01h,68h                      ; 60D5  객체 A 02h(괴물 얼굴) 그림 → 패턴 68h (VRAM FB40h)
        db 17h,70h                      ; 60D7  객체 A 19h(해골 병사) 그림 → 패턴 70h (VRAM FB80h)
        db 0Eh,90h                      ; 60D9  객체 A 10h(땅속 머리) 그림 → 패턴 90h (VRAM FC80h)
        db 07h,0B0h                     ; 60DB  객체 A 09h(작은 도깨비) 그림 → 패턴 B0h (VRAM FD80h)
        db 28h,0FCh                     ; 60DD  객체 A 00h 그림 → 패턴 FCh (VRAM FFE0h)
        db 0FFh                         ; 60DF  끝

; ---- sprlist_b07_60E0   60E0h-60F2h  (파일 0E0E0h, 19바이트)
; 구역 12에서 읽어 둘 적 그림 목록. {그림 번호, 놓을 패턴 번호}, FFh 끝.
; 그림 번호는 tbl_type_sprite_desc의 색인이다. 읽는 곳: load_type_sprite_list.
sprlist_b07_60E0:
        db 0Bh,50h                      ; 60E0  객체 A 0Dh(납작한 것) 그림 → 패턴 50h (VRAM FA80h)
        db 12h,68h                      ; 60E2  객체 A 14h(세 갈래 회전체) 그림 → 패턴 68h (VRAM FB40h)
        db 07h,78h                      ; 60E4  객체 A 09h(작은 도깨비) 그림 → 패턴 78h (VRAM FBC0h)
        db 16h,88h                      ; 60E6  객체 A 18h(붉은 병사) 그림 → 패턴 88h (VRAM FC40h)
        db 15h,0A8h                     ; 60E8  객체 A 17h(천을 쓴 형상) 그림 → 패턴 A8h (VRAM FD40h)
        db 18h,0B0h                     ; 60EA  객체 A 1Ah(마른 인간형) 그림 → 패턴 B0h (VRAM FD80h)
        db 06h,0D0h                     ; 60EC  객체 A 07h(웅크린 괴물) 그림 → 패턴 D0h (VRAM FE80h)
        db 13h,0E0h                     ; 60EE  객체 A 15h(회색 바위) 그림 → 패턴 E0h (VRAM FF00h)
        db 28h,0FCh                     ; 60F0  객체 A 00h 그림 → 패턴 FCh (VRAM FFE0h)
        db 0FFh                         ; 60F2  끝

; ---- sprlist_b07_60F3   60F3h-6103h  (파일 0E0F3h, 17바이트)
; 구역 13에서 읽어 둘 적 그림 목록. {그림 번호, 놓을 패턴 번호}, FFh 끝.
; 그림 번호는 tbl_type_sprite_desc의 색인이다. 읽는 곳: load_type_sprite_list.
sprlist_b07_60F3:
        db 16h,50h                      ; 60F3  객체 A 18h(붉은 병사) 그림 → 패턴 50h (VRAM FA80h)
        db 13h,70h                      ; 60F5  객체 A 15h(회색 바위) 그림 → 패턴 70h (VRAM FB80h)
        db 11h,80h                      ; 60F7  객체 A 13h(해골) 그림 → 패턴 80h (VRAM FC00h)
        db 18h,88h                      ; 60F9  객체 A 1Ah(마른 인간형) 그림 → 패턴 88h (VRAM FC40h)
        db 06h,0A8h                     ; 60FB  객체 A 07h(웅크린 괴물) 그림 → 패턴 A8h (VRAM FD40h)
        db 15h,0B8h                     ; 60FD  객체 A 17h(천을 쓴 형상) 그림 → 패턴 B8h (VRAM FDC0h)
        db 17h,0C0h                     ; 60FF  객체 A 19h(해골 병사) 그림 → 패턴 C0h (VRAM FE00h)
        db 28h,0FCh                     ; 6101  객체 A 00h 그림 → 패턴 FCh (VRAM FFE0h)
        db 0FFh                         ; 6103  끝

; ---- sprlist_b07_6104   6104h-6114h  (파일 0E104h, 17바이트)
; 구역 14에서 읽어 둘 적 그림 목록. {그림 번호, 놓을 패턴 번호}, FFh 끝.
; 그림 번호는 tbl_type_sprite_desc의 색인이다. 읽는 곳: load_type_sprite_list.
sprlist_b07_6104:
        db 16h,50h                      ; 6104  객체 A 18h(붉은 병사) 그림 → 패턴 50h (VRAM FA80h)
        db 13h,70h                      ; 6106  객체 A 15h(회색 바위) 그림 → 패턴 70h (VRAM FB80h)
        db 11h,80h                      ; 6108  객체 A 13h(해골) 그림 → 패턴 80h (VRAM FC00h)
        db 17h,88h                      ; 610A  객체 A 19h(해골 병사) 그림 → 패턴 88h (VRAM FC40h)
        db 06h,0A8h                     ; 610C  객체 A 07h(웅크린 괴물) 그림 → 패턴 A8h (VRAM FD40h)
        db 0Fh,0B8h                     ; 610E  객체 A 11h(미로 배회형) 그림 → 패턴 B8h (VRAM FDC0h)
        db 12h,0C8h                     ; 6110  객체 A 14h(세 갈래 회전체) 그림 → 패턴 C8h (VRAM FE40h)
        db 28h,0FCh                     ; 6112  객체 A 00h 그림 → 패턴 FCh (VRAM FFE0h)
        db 0FFh                         ; 6114  끝

; ---- sprlist_b07_6115   6115h-6129h  (파일 0E115h, 21바이트)
; 구역 15에서 읽어 둘 적 그림 목록. {그림 번호, 놓을 패턴 번호}, FFh 끝.
; 그림 번호는 tbl_type_sprite_desc의 색인이다. 읽는 곳: load_type_sprite_list.
sprlist_b07_6115:
        db 02h,50h                      ; 6115  객체 A 03h(뿔 난 머리) 그림 → 패턴 50h (VRAM FA80h)
        db 0Ah,60h                      ; 6117  객체 A 0Ch(이빨 난 네모 얼굴) 그림 → 패턴 60h (VRAM FB00h)
        db 08h,68h                      ; 6119  객체 A 0Ah(눈알 머리) 그림 → 패턴 68h (VRAM FB40h)
        db 09h,68h                      ; 611B  객체 A 0Bh(눈알 몸통) 그림 → 패턴 68h (VRAM FB40h)
        db 12h,78h                      ; 611D  객체 A 14h(세 갈래 회전체) 그림 → 패턴 78h (VRAM FBC0h)
        db 27h,88h                      ; 611F  객체 A 2Ah(지그재그 선) 그림 → 패턴 88h (VRAM FC40h)
        db 18h,90h                      ; 6121  객체 A 1Ah(마른 인간형) 그림 → 패턴 90h (VRAM FC80h)
        db 11h,0B0h                     ; 6123  객체 A 13h(해골) 그림 → 패턴 B0h (VRAM FD80h)
        db 0Eh,0B8h                     ; 6125  객체 A 10h(땅속 머리) 그림 → 패턴 B8h (VRAM FDC0h)
        db 28h,0FCh                     ; 6127  객체 A 00h 그림 → 패턴 FCh (VRAM FFE0h)
        db 0FFh                         ; 6129  끝

; ---- sprlist_b07_612A   612Ah-6134h  (파일 0E12Ah, 11바이트)
; 구역 16에서 읽어 둘 적 그림 목록. {그림 번호, 놓을 패턴 번호}, FFh 끝.
; 그림 번호는 tbl_type_sprite_desc의 색인이다. 읽는 곳: load_type_sprite_list.
sprlist_b07_612A:
        db 06h,50h                      ; 612A  객체 A 07h(웅크린 괴물) 그림 → 패턴 50h (VRAM FA80h)
        db 27h,60h                      ; 612C  객체 A 2Ah(지그재그 선) 그림 → 패턴 60h (VRAM FB00h)
        db 0Ch,68h                      ; 612E  객체 A 0Eh(방울 모양 괴물) 그림 → 패턴 68h (VRAM FB40h)
        db 11h,78h                      ; 6130  객체 A 13h(해골) 그림 → 패턴 78h (VRAM FBC0h)
        db 0Eh,80h                      ; 6132  객체 A 10h(땅속 머리) 그림 → 패턴 80h (VRAM FC00h)
        db 0FFh                         ; 6134  끝

; ---- sprlist_b07_6135   6135h-6145h  (파일 0E135h, 17바이트)
; 구역 17에서 읽어 둘 적 그림 목록. {그림 번호, 놓을 패턴 번호}, FFh 끝.
; 그림 번호는 tbl_type_sprite_desc의 색인이다. 읽는 곳: load_type_sprite_list.
sprlist_b07_6135:
        db 27h,50h                      ; 6135  객체 A 2Ah(지그재그 선) 그림 → 패턴 50h (VRAM FA80h)
        db 15h,58h                      ; 6137  객체 A 17h(천을 쓴 형상) 그림 → 패턴 58h (VRAM FAC0h)
        db 0Ch,60h                      ; 6139  객체 A 0Eh(방울 모양 괴물) 그림 → 패턴 60h (VRAM FB00h)
        db 01h,70h                      ; 613B  객체 A 02h(괴물 얼굴) 그림 → 패턴 70h (VRAM FB80h)
        db 11h,78h                      ; 613D  객체 A 13h(해골) 그림 → 패턴 78h (VRAM FBC0h)
        db 16h,80h                      ; 613F  객체 A 18h(붉은 병사) 그림 → 패턴 80h (VRAM FC00h)
        db 13h,0A0h                     ; 6141  객체 A 15h(회색 바위) 그림 → 패턴 A0h (VRAM FD00h)
        db 28h,0FCh                     ; 6143  객체 A 00h 그림 → 패턴 FCh (VRAM FFE0h)
        db 0FFh                         ; 6145  끝

; ---- sprlist_b07_6146   6146h-614Ch  (파일 0E146h, 7바이트)
; 구역 18에서 읽어 둘 적 그림 목록. {그림 번호, 놓을 패턴 번호}, FFh 끝.
; 그림 번호는 tbl_type_sprite_desc의 색인이다. 읽는 곳: load_type_sprite_list.
sprlist_b07_6146:
        db 19h,50h                      ; 6146  객체 A 1Bh(스테이지 1 보스) 그림 → 패턴 50h (VRAM FA80h)
        db 1Fh,0B0h                     ; 6148  객체 A 24h(불기둥) 그림 → 패턴 B0h (VRAM FD80h)
        db 1Eh,0F0h                     ; 614A  객체 A 21h(불꽃) 그림 → 패턴 F0h (VRAM FF80h)
        db 0FFh                         ; 614C  끝

; ---- sprlist_b07_614D   614Dh-6155h  (파일 0E14Dh, 9바이트)
; 구역 19에서 읽어 둘 적 그림 목록. {그림 번호, 놓을 패턴 번호}, FFh 끝.
; 그림 번호는 tbl_type_sprite_desc의 색인이다. 읽는 곳: load_type_sprite_list.
sprlist_b07_614D:
        db 1Ah,50h                      ; 614D  객체 A 1Dh(스테이지 2 보스) 그림 → 패턴 50h (VRAM FA80h)
        db 20h,0D0h                     ; 614F  객체 A 22h(단검) 그림 → 패턴 D0h (VRAM FE80h)
        db 21h,0D8h                     ; 6151  객체 A 23h(폭탄) 그림 → 패턴 D8h (VRAM FEC0h)
        db 1Eh,0F0h                     ; 6153  객체 A 21h(불꽃) 그림 → 패턴 F0h (VRAM FF80h)
        db 0FFh                         ; 6155  끝

; ---- sprlist_b07_6156   6156h-615Ch  (파일 0E156h, 7바이트)
; 구역 20에서 읽어 둘 적 그림 목록. {그림 번호, 놓을 패턴 번호}, FFh 끝.
; 그림 번호는 tbl_type_sprite_desc의 색인이다. 읽는 곳: load_type_sprite_list.
sprlist_b07_6156:
        db 1Bh,50h                      ; 6156  객체 A 1Ch(스테이지 3 보스) 그림 → 패턴 50h (VRAM FA80h)
        db 22h,94h                      ; 6158  객체 A 29h(붉은 소용돌이) 그림 → 패턴 94h (VRAM FCA0h)
        db 1Eh,0F0h                     ; 615A  객체 A 21h(불꽃) 그림 → 패턴 F0h (VRAM FF80h)
        db 0FFh                         ; 615C  끝

; ---- sprlist_b07_615D   615Dh-6161h  (파일 0E15Dh, 5바이트)
; 구역 21에서 읽어 둘 적 그림 목록. {그림 번호, 놓을 패턴 번호}, FFh 끝.
; 그림 번호는 tbl_type_sprite_desc의 색인이다. 읽는 곳: load_type_sprite_list.
sprlist_b07_615D:
        db 23h,9Ch                      ; 615D  객체 A 25h(푸른 가시) 그림 → 패턴 9Ch (VRAM FCE0h)
        db 1Eh,0F0h                     ; 615F  객체 A 21h(불꽃) 그림 → 패턴 F0h (VRAM FF80h)
        db 0FFh                         ; 6161  끝

; ---- sprlist_b07_6162   6162h-6168h  (파일 0E162h, 7바이트)
; 구역 22에서 읽어 둘 적 그림 목록. {그림 번호, 놓을 패턴 번호}, FFh 끝.
; 그림 번호는 tbl_type_sprite_desc의 색인이다. 읽는 곳: load_type_sprite_list.
sprlist_b07_6162:
        db 1Ch,50h                      ; 6162  객체 A 1Fh(스테이지 5 보스) 그림 → 패턴 50h (VRAM FA80h)
        db 24h,0B0h                     ; 6164  객체 A 26h(회색 갈고리) 그림 → 패턴 B0h (VRAM FD80h)
        db 1Eh,0F0h                     ; 6166  객체 A 21h(불꽃) 그림 → 패턴 F0h (VRAM FF80h)
        db 0FFh                         ; 6168  끝

; ---- sprlist_b07_6169   6169h-6171h  (파일 0E169h, 9바이트)
; 구역 23에서 읽어 둘 적 그림 목록. {그림 번호, 놓을 패턴 번호}, FFh 끝.
; 그림 번호는 tbl_type_sprite_desc의 색인이다. 읽는 곳: load_type_sprite_list.
sprlist_b07_6169:
        db 1Dh,50h                      ; 6169  객체 A 20h(스테이지 6 보스) 그림 → 패턴 50h (VRAM FA80h)
        db 25h,0B0h                     ; 616B  객체 A 27h(푸른 수리검) 그림 → 패턴 B0h (VRAM FD80h)
        db 26h,0B0h                     ; 616D  객체 A 28h(푸른 수리검) 그림 → 패턴 B0h (VRAM FD80h)
        db 1Eh,0F0h                     ; 616F  객체 A 21h(불꽃) 그림 → 패턴 F0h (VRAM FF80h)
        db 0FFh                         ; 6171  끝

; ---- 자료   6172h-6172h  (파일 0E172h, 1바이트)
; 읽는 코드나 표를 찾지 못한 1바이트 (용도 미확인).
        db 0FFh                         ; 6172

; ---- tbl_type_sprite_desc   6173h-6268h  (파일 0E173h, 246바이트)
; 적 그림 정보. 항목 6바이트 {객체 A 종류, 저장 형식, 원본 주소, 길이}.
; 저장 형식: 0 = RLE, 1·FFh = 읽지 않음, 그 밖 = 비압축. 놓인 패턴 번호는 CF00h + 종류에 기록된다. 읽는 곳: load_type_sprite.
tbl_type_sprite_desc:
        db 01h,00h                      ; 6173  [00h] 객체 A 01h(날개 달린 작은 괴물), RLE
        dw sprite_b07_6F77              ; 6175  그림 주소
        db 00h,01h,02h,00h              ; 6177  [01h] 객체 A 02h(괴물 얼굴), RLE
        dw sprite_b07_6C52              ; 617B  그림 주소
        db 40h,00h,03h,00h              ; 617D  [02h] 객체 A 03h(뿔 난 머리), RLE
        dw sprite_b07_699A              ; 6181  그림 주소
        db 80h,00h,04h,00h              ; 6183  [03h] 객체 A 04h(붉은 뿔 악마), RLE
        dw sprite_b07_6790              ; 6187  그림 주소
        db 00h,01h,05h,00h              ; 6189  [04h] 객체 A 05h(붉은 뿔 머리), RLE
        dw sprite_b07_6893              ; 618D  그림 주소
        db 40h,00h,06h,00h              ; 618F  [05h] 객체 A 06h(웃는 둥근 머리), RLE
        dw sprite_b07_6917              ; 6193  그림 주소
        db 80h,00h,07h,00h              ; 6195  [06h] 객체 A 07h(웅크린 괴물), RLE
        dw sprite_b07_6A1D              ; 6199  그림 주소
        db 80h,00h,09h,00h              ; 619B  [07h] 객체 A 09h(작은 도깨비), RLE
        dw sprite_b07_6AA0              ; 619F  그림 주소
        db 80h,00h,0Ah,00h              ; 61A1  [08h] 객체 A 0Ah(눈알 머리), RLE
        dw sprite_b07_6E0D              ; 61A5  그림 주소
        db 80h,00h,0Bh,00h              ; 61A7  [09h] 객체 A 0Bh(눈알 몸통), RLE
        dw sprite_b07_6E0D              ; 61AB  그림 주소
        db 80h,00h,0Ch,00h              ; 61AD  [0Ah] 객체 A 0Ch(이빨 난 네모 얼굴), RLE
        dw sprite_b07_68D5              ; 61B1  그림 주소
        db 40h,00h,0Dh,00h              ; 61B3  [0Bh] 객체 A 0Dh(납작한 것), RLE
        dw sprite_b07_6BA6              ; 61B7  그림 주소
        db 0C0h,00h,0Eh,00h             ; 61B9  [0Ch] 객체 A 0Eh(방울 모양 괴물), RLE
        dw sprite_b07_6B23              ; 61BD  그림 주소
        db 80h,00h,0Fh,00h              ; 61BF  [0Dh] 객체 A 0Fh(큰 도약 괴물), RLE
        dw sprite_b07_6C94              ; 61C3  그림 주소
        db 00h,01h,10h,00h              ; 61C5  [0Eh] 객체 A 10h(땅속 머리), RLE
        dw sprite_b07_6E90              ; 61C9  그림 주소
        db 00h,01h,11h,00h              ; 61CB  [0Fh] 객체 A 11h(미로 배회형), RLE
        dw sprite_b07_6D8A              ; 61CF  그림 주소
        db 80h,00h,12h,00h              ; 61D1  [10h] 객체 A 12h(날벌레), RLE
        dw sprite_b07_6649              ; 61D5  그림 주소
        db 80h,00h,13h,00h              ; 61D7  [11h] 객체 A 13h(해골), RLE
        dw sprite_b07_66CC              ; 61DB  그림 주소
        db 40h,00h,14h,00h              ; 61DD  [12h] 객체 A 14h(세 갈래 회전체), RLE
        dw sprite_b07_670E              ; 61E1  그림 주소
        db 80h,00h,15h,00h              ; 61E3  [13h] 객체 A 15h(회색 바위), RLE
        dw sprite_b07_65C9              ; 61E7  그림 주소
        db 80h,00h,16h,00h              ; 61E9  [14h] 객체 A 16h, RLE
        dw sprite_b07_6504              ; 61ED  그림 주소
        db 80h,00h,17h,00h              ; 61EF  [15h] 객체 A 17h(천을 쓴 형상), RLE
        dw sprite_b07_6587              ; 61F3  그림 주소
        db 40h,00h,18h,00h              ; 61F5  [16h] 객체 A 18h(붉은 병사), RLE
        dw sprite_b07_642A              ; 61F9  그림 주소
        db 00h,01h,19h,00h              ; 61FB  [17h] 객체 A 19h(해골 병사), RLE
        dw sprite_b07_6269              ; 61FF  그림 주소
        db 00h,01h,1Ah,00h              ; 6201  [18h] 객체 A 1Ah(마른 인간형), RLE
        dw sprite_b07_6335              ; 6205  그림 주소
        db 00h,01h,1Bh,00h              ; 6207  [19h] 객체 A 1Bh(스테이지 1 보스), RLE
        dw sprite_b08_85B3              ; 620B  그림 주소
        db 00h,03h,1Dh,00h              ; 620D  [1Ah] 객체 A 1Dh(스테이지 2 보스), RLE
        dw sprite_b08_886D              ; 6211  그림 주소
        db 00h,04h,1Ch,00h              ; 6213  [1Bh] 객체 A 1Ch(스테이지 3 보스), RLE
        dw sprite_b08_8C19              ; 6217  그림 주소
        db 20h,02h,1Fh,00h              ; 6219  [1Ch] 객체 A 1Fh(스테이지 5 보스), RLE
        dw sprite_b08_8DE0              ; 621D  그림 주소
        db 00h,03h,20h,00h              ; 621F  [1Dh] 객체 A 20h(스테이지 6 보스), RLE
        dw sprite_b08_90A2              ; 6223  그림 주소
        db 00h,03h,21h,00h              ; 6225  [1Eh] 객체 A 21h(불꽃), RLE
        dw sprite_b08_9569              ; 6229  그림 주소
        db 80h,00h,24h,00h              ; 622B  [1Fh] 객체 A 24h(불기둥), RLE
        dw sprite_b08_9398              ; 622F  그림 주소
        db 80h,00h,22h,00h              ; 6231  [20h] 객체 A 22h(단검), RLE
        dw sprite_b08_9429              ; 6235  그림 주소
        db 40h,00h,23h,00h              ; 6237  [21h] 객체 A 23h(폭탄), RLE
        dw sprite_b08_93E7              ; 623B  그림 주소
        db 40h,00h,29h,00h              ; 623D  [22h] 객체 A 29h(붉은 소용돌이), RLE
        dw sprite_b08_9467              ; 6241  그림 주소
        db 40h,00h,25h,00h              ; 6243  [23h] 객체 A 25h(푸른 가시), RLE
        dw sprite_b08_94A4              ; 6247  그림 주소
        db 40h,00h,26h,00h              ; 6249  [24h] 객체 A 26h(회색 갈고리), RLE
        dw sprite_b08_94E6              ; 624D  그림 주소
        db 40h,00h,27h,00h              ; 624F  [25h] 객체 A 27h(푸른 수리검), RLE
        dw sprite_b08_9528              ; 6253  그림 주소
        db 40h,00h,28h,00h              ; 6255  [26h] 객체 A 28h(푸른 수리검), RLE
        dw sprite_b08_9528              ; 6259  그림 주소
        db 40h,00h,2Ah,00h              ; 625B  [27h] 객체 A 2Ah(지그재그 선), RLE
        dw sprite_b07_707A              ; 625F  그림 주소
        db 40h,00h,00h,02h              ; 6261  [28h] 객체 A 00h, 비압축 32바이트
        dw sprite_b07_7133              ; 6265  그림 주소
        db 20h,00h                      ; 6267

; ---- sprite_b07_6269   6269h-6334h  (파일 0E269h, 204바이트)
; 스프라이트 그림, RLE 압축(rle_unpack_to_vram).
; 쓰는 객체: 객체 A 19h(해골 병사).
sprite_b07_6269:
        incbin "../data/bank07/b07_6269_sprite_rle.bin"     ; 6269

; ---- sprite_b07_6335   6335h-6429h  (파일 0E335h, 245바이트)
; 스프라이트 그림, RLE 압축(rle_unpack_to_vram).
; 쓰는 객체: 객체 A 1Ah(마른 인간형).
sprite_b07_6335:
        incbin "../data/bank07/b07_6335_sprite_rle.bin"     ; 6335

; ---- sprite_b07_642A   642Ah-6503h  (파일 0E42Ah, 218바이트)
; 스프라이트 그림, RLE 압축(rle_unpack_to_vram).
; 쓰는 객체: 객체 A 18h(붉은 병사).
sprite_b07_642A:
        incbin "../data/bank07/b07_642A_sprite_rle.bin"     ; 642A

; ---- sprite_b07_6504   6504h-6586h  (파일 0E504h, 131바이트)
; 스프라이트 그림, RLE 압축(rle_unpack_to_vram).
; 쓰는 객체: 객체 A 16h.
sprite_b07_6504:
        incbin "../data/bank07/b07_6504_sprite_rle.bin"     ; 6504

; ---- sprite_b07_6587   6587h-65C8h  (파일 0E587h, 66바이트)
; 스프라이트 그림, RLE 압축(rle_unpack_to_vram).
; 쓰는 객체: 객체 A 17h(천을 쓴 형상).
sprite_b07_6587:
        incbin "../data/bank07/b07_6587_sprite_rle.bin"     ; 6587

; ---- sprite_b07_65C9   65C9h-6648h  (파일 0E5C9h, 128바이트)
; 스프라이트 그림, RLE 압축(rle_unpack_to_vram).
; 쓰는 객체: 객체 A 15h(회색 바위).
sprite_b07_65C9:
        incbin "../data/bank07/b07_65C9_sprite_rle.bin"     ; 65C9

; ---- sprite_b07_6649   6649h-66CBh  (파일 0E649h, 131바이트)
; 스프라이트 그림, RLE 압축(rle_unpack_to_vram).
; 쓰는 객체: 객체 A 12h(날벌레).
sprite_b07_6649:
        incbin "../data/bank07/b07_6649_sprite_rle.bin"     ; 6649

; ---- sprite_b07_66CC   66CCh-670Dh  (파일 0E6CCh, 66바이트)
; 스프라이트 그림, RLE 압축(rle_unpack_to_vram).
; 쓰는 객체: 객체 A 13h(해골).
sprite_b07_66CC:
        incbin "../data/bank07/b07_66CC_sprite_rle.bin"     ; 66CC

; ---- sprite_b07_670E   670Eh-678Fh  (파일 0E70Eh, 130바이트)
; 스프라이트 그림, RLE 압축(rle_unpack_to_vram).
; 쓰는 객체: 객체 A 14h(세 갈래 회전체).
sprite_b07_670E:
        incbin "../data/bank07/b07_670E_sprite_rle.bin"     ; 670E

; ---- sprite_b07_6790   6790h-6892h  (파일 0E790h, 259바이트)
; 스프라이트 그림, RLE 압축(rle_unpack_to_vram).
; 쓰는 객체: 객체 A 04h(붉은 뿔 악마).
sprite_b07_6790:
        incbin "../data/bank07/b07_6790_sprite_rle.bin"     ; 6790

; ---- sprite_b07_6893   6893h-68D4h  (파일 0E893h, 66바이트)
; 스프라이트 그림, RLE 압축(rle_unpack_to_vram).
; 쓰는 객체: 객체 A 05h(붉은 뿔 머리).
sprite_b07_6893:
        incbin "../data/bank07/b07_6893_sprite_rle.bin"     ; 6893

; ---- sprite_b07_68D5   68D5h-6916h  (파일 0E8D5h, 66바이트)
; 스프라이트 그림, RLE 압축(rle_unpack_to_vram).
; 쓰는 객체: 객체 A 0Ch(이빨 난 네모 얼굴).
sprite_b07_68D5:
        incbin "../data/bank07/b07_68D5_sprite_rle.bin"     ; 68D5

; ---- sprite_b07_6917   6917h-6999h  (파일 0E917h, 131바이트)
; 스프라이트 그림, RLE 압축(rle_unpack_to_vram).
; 쓰는 객체: 객체 A 06h(웃는 둥근 머리).
sprite_b07_6917:
        incbin "../data/bank07/b07_6917_sprite_rle.bin"     ; 6917

; ---- sprite_b07_699A   699Ah-6A1Ch  (파일 0E99Ah, 131바이트)
; 스프라이트 그림, RLE 압축(rle_unpack_to_vram).
; 쓰는 객체: 객체 A 03h(뿔 난 머리).
sprite_b07_699A:
        incbin "../data/bank07/b07_699A_sprite_rle.bin"     ; 699A

; ---- sprite_b07_6A1D   6A1Dh-6A9Fh  (파일 0EA1Dh, 131바이트)
; 스프라이트 그림, RLE 압축(rle_unpack_to_vram).
; 쓰는 객체: 객체 A 07h(웅크린 괴물).
sprite_b07_6A1D:
        incbin "../data/bank07/b07_6A1D_sprite_rle.bin"     ; 6A1D

; ---- sprite_b07_6AA0   6AA0h-6B22h  (파일 0EAA0h, 131바이트)
; 스프라이트 그림, RLE 압축(rle_unpack_to_vram).
; 쓰는 객체: 객체 A 09h(작은 도깨비).
sprite_b07_6AA0:
        incbin "../data/bank07/b07_6AA0_sprite_rle.bin"     ; 6AA0

; ---- sprite_b07_6B23   6B23h-6BA5h  (파일 0EB23h, 131바이트)
; 스프라이트 그림, RLE 압축(rle_unpack_to_vram).
; 쓰는 객체: 객체 A 0Eh(방울 모양 괴물).
sprite_b07_6B23:
        incbin "../data/bank07/b07_6B23_sprite_rle.bin"     ; 6B23

; ---- sprite_b07_6BA6   6BA6h-6C51h  (파일 0EBA6h, 172바이트)
; 스프라이트 그림, RLE 압축(rle_unpack_to_vram).
; 쓰는 객체: 객체 A 0Dh(납작한 것).
sprite_b07_6BA6:
        incbin "../data/bank07/b07_6BA6_sprite_rle.bin"     ; 6BA6

; ---- sprite_b07_6C52   6C52h-6C93h  (파일 0EC52h, 66바이트)
; 스프라이트 그림, RLE 압축(rle_unpack_to_vram).
; 쓰는 객체: 객체 A 02h(괴물 얼굴).
sprite_b07_6C52:
        incbin "../data/bank07/b07_6C52_sprite_rle.bin"     ; 6C52

; ---- sprite_b07_6C94   6C94h-6D89h  (파일 0EC94h, 246바이트)
; 스프라이트 그림, RLE 압축(rle_unpack_to_vram).
; 쓰는 객체: 객체 A 0Fh(큰 도약 괴물).
sprite_b07_6C94:
        incbin "../data/bank07/b07_6C94_sprite_rle.bin"     ; 6C94

; ---- sprite_b07_6D8A   6D8Ah-6E0Ch  (파일 0ED8Ah, 131바이트)
; 스프라이트 그림, RLE 압축(rle_unpack_to_vram).
; 쓰는 객체: 객체 A 11h(미로 배회형).
sprite_b07_6D8A:
        incbin "../data/bank07/b07_6D8A_sprite_rle.bin"     ; 6D8A

; ---- sprite_b07_6E0D   6E0Dh-6E8Fh  (파일 0EE0Dh, 131바이트)
; 스프라이트 그림, RLE 압축(rle_unpack_to_vram).
; 쓰는 객체: 객체 A 0Ah(눈알 머리), 객체 A 0Bh(눈알 몸통).
sprite_b07_6E0D:
        incbin "../data/bank07/b07_6E0D_sprite_rle.bin"     ; 6E0D

; ---- sprite_b07_6E90   6E90h-6F76h  (파일 0EE90h, 231바이트)
; 스프라이트 그림, RLE 압축(rle_unpack_to_vram).
; 쓰는 객체: 객체 A 10h(땅속 머리).
sprite_b07_6E90:
        incbin "../data/bank07/b07_6E90_sprite_rle.bin"     ; 6E90

; ---- sprite_b07_6F77   6F77h-7079h  (파일 0EF77h, 259바이트)
; 스프라이트 그림, RLE 압축(rle_unpack_to_vram).
; 쓰는 객체: 객체 A 01h(날개 달린 작은 괴물).
sprite_b07_6F77:
        incbin "../data/bank07/b07_6F77_sprite_rle.bin"     ; 6F77

; ---- sprite_b07_707A   707Ah-70ADh  (파일 0F07Ah, 52바이트)
; 스프라이트 그림, RLE 압축(rle_unpack_to_vram).
; 쓰는 객체: 객체 A 2Ah(지그재그 선).
sprite_b07_707A:
        incbin "../data/bank07/b07_707A_sprite_rle.bin"     ; 707A

; ---- tbl_weapon_pattern_ptr   70AEh-70BBh  (파일 0F0AEh, 14바이트)
; 무기(g_weapon)별 탄 그림 주소. 읽는 곳: load_weapon_sprite_pattern.
tbl_weapon_pattern_ptr:
        dw sprite_b07_70D3              ; 70AE  [0] 무기 0
        dw sprite_b07_70F3              ; 70B0  [1] 무기 1
        dw sprite_b07_70F3              ; 70B2  [2] 무기 2
        dw sprite_b07_7113              ; 70B4  [3] 무기 3
        dw sprite_b07_7113              ; 70B6  [4] 무기 4
        dw sprite_b07_7113              ; 70B8  [5] 무기 5
        dw sprite_b07_7113              ; 70BA  [6] 무기 6

; ---- sprite_b07_70BC   70BCh-70D2h  (파일 0F0BCh, 23바이트)
; 스프라이트 그림, RLE 압축(rle_unpack_to_vram).
; spriteload_* 목록이 가리킨다.
sprite_b07_70BC:
        incbin "../data/bank07/b07_70BC_sprite_rle.bin"     ; 70BC

; ---- sprite_b07_70D3   70D3h-70F2h  (파일 0F0D3h, 32바이트)
; 스프라이트 그림, 비압축 16x16 패턴.
; 무기 0의 탄 그림. load_weapon_sprite_pattern이 VRAM F8A0h에 32바이트를 복사한다.
sprite_b07_70D3:
        incbin "../data/bank07/b07_70D3_weapon_sprites.bin" ; 70D3

; ---- sprite_b07_70F3   70F3h-7112h  (파일 0F0F3h, 32바이트)
; 스프라이트 그림, 비압축 16x16 패턴.
; 무기 1, 2의 탄 그림. load_weapon_sprite_pattern이 VRAM F8A0h에 32바이트를 복사한다.
sprite_b07_70F3:
        incbin "../data/bank07/b07_70F3_weapon_sprites.bin" ; 70F3

; ---- sprite_b07_7113   7113h-7132h  (파일 0F113h, 32바이트)
; 스프라이트 그림, 비압축 16x16 패턴.
; 무기 3, 4, 5, 6의 탄 그림. load_weapon_sprite_pattern이 VRAM F8A0h에 32바이트를 복사한다.
sprite_b07_7113:
        incbin "../data/bank07/b07_7113_weapon_sprites.bin" ; 7113

; ---- sprite_b07_7133   7133h-7152h  (파일 0F133h, 32바이트)
; 스프라이트 그림, 비압축 16x16 패턴.
; 쓰는 객체: 객체 A 00h.
sprite_b07_7133:
        incbin "../data/bank07/b07_7133_sprite_raw.bin"     ; 7133

; ---- sprite_b07_7153   7153h-7172h  (파일 0F153h, 32바이트)
; 스프라이트 그림, 비압축 16x16 패턴.
; spriteload_* 목록이 가리킨다.
sprite_b07_7153:
        incbin "../data/bank07/b07_7153_sprite_raw.bin"     ; 7153

; ---- sprite_b07_7173   7173h-71C4h  (파일 0F173h, 82바이트)
; 스프라이트 그림, RLE 압축(rle_unpack_to_vram).
; spriteload_* 목록이 가리킨다.
sprite_b07_7173:
        incbin "../data/bank07/b07_7173_sprite_rle.bin"     ; 7173

; ---- 자료   71C5h-72BFh  (파일 0F1C5h, 251바이트)
; 읽는 코드나 표를 찾지 못한 251바이트 (용도 미확인).
        db 01h,06h,08h,08h,30h,70h,78h,3Eh,1Ch,34h,7Eh,7Fh,7Eh,3Ch,1Eh,07h          ; 71C5
        db 0C0h,30h,0C8h,68h,24h,04h,08h,30h,18h,14h,3Ch,7Ch,3Ch,98h,0B0h,0C0h      ; 71D5
        db 01h,07h,0Fh,0Fh,3Fh,7Fh,7Fh,3Fh,1Fh,3Fh,7Bh,75h,7Bh,3Fh,1Fh,07h          ; 71E5
        db 0C0h,0F0h,38h,98h,0DCh,0FCh,0F8h,0F0h,0F8h,0FCh,0ECh,0D4h,0ECh,0F8h,0F0h,0C0h    ; 71F5
        db 00h,00h,00h,03h,0Ch,10h,10h,60h,0E6h,0FCh,60h,4Ch,0C6h,0E0h,7Ch,1Fh      ; 7205
        db 00h,00h,00h,0E0h,18h,64h,34h,02h,32h,1Ch,06h,19h,31h,82h,1Ch,0E0h        ; 7215
        db 00h,00h,00h,03h,0Fh,1Fh,1Fh,7Fh,0FFh,0FFh,7Fh,7Fh,0FFh,0FFh,7Fh,1Fh      ; 7225
        db 00h,00h,00h,0E0h,0F8h,9Ch,0CCh,0FEh,0FEh,0FCh,0FEh,0FFh,0FFh,0FEh,0FCh,0E0h      ; 7235
        db 04h,00h,8Ch,01h,03h,03h,07h,0E9h,0F0h,0B3h,67h,36h,29h,6Dh,74h,05h       ; 7245
        db 00h,02h,80h,89h,0C0h,6Eh,0FEh,0F2h,0F4h,0E8h,0DCh,0BEh,0AEh,04h,00h,8Ch  ; 7255
        db 01h,02h,02h,06h,0EEh,0BFh,0DFh,5Dh,3Fh,3Eh,5Eh,4Fh,05h,00h,02h,80h       ; 7265
        db 0C9h,0C0h,0AEh,1Ah,9Eh,4Ch,0D8h,3Ch,7Ah,0F2h,0B7h,0F5h,0ABh,0A4h,0A4h,0AEh       ; 7275
        db 7Fh,3Fh,5Eh,6Ch,3Eh,16h,1Ch,3Ch,3Eh,16h,0D5h,0DBh,0AFh,4Bh,4Fh,0EBh      ; 7285
        db 0BEh,0BCh,7Eh,32h,7Ch,68h,38h,3Ch,7Ch,68h,0DFh,0BEh,0CFh,0F7h,0D7h,0EBh  ; 7295
        db 51h,33h,66h,7Ch,3Ah,1Eh,14h,24h,2Ah,16h,7Bh,0FDh,0E1h,0DDh,0D1h,0ADh     ; 72A5
        db 0D2h,0FCh,7Ah,3Eh,5Ch,78h,28h,24h,54h,68h,00h    ; 72B5

; ---- sprite_b07_72C0   72C0h-72D4h  (파일 0F2C0h, 21바이트)
; 스프라이트 그림, RLE 압축(rle_unpack_to_vram).
; spriteload_* 목록이 가리킨다.
sprite_b07_72C0:
        incbin "../data/bank07/b07_72C0_sprite_rle.bin"     ; 72C0

; ---- sprite_b07_72D5   72D5h-73BFh  (파일 0F2D5h, 235바이트)
; 스프라이트 그림, RLE 압축(rle_unpack_to_vram).
; spriteload_* 목록이 가리킨다.
sprite_b07_72D5:
        incbin "../data/bank07/b07_72D5_sprite_rle.bin"     ; 72D5

; ---- sprite_b07_73C0   73C0h-73C6h  (파일 0F3C0h, 7바이트)
; 스프라이트 그림, RLE 압축(rle_unpack_to_vram).
; spriteload_* 목록이 가리킨다.
sprite_b07_73C0:
        incbin "../data/bank07/b07_73C0_sprite_rle.bin"     ; 73C0

; ---- sprite_b07_73C7   73C7h-73D9h  (파일 0F3C7h, 19바이트)
; 스프라이트 그림, RLE 압축(rle_unpack_to_vram).
; spriteload_* 목록이 가리킨다.
sprite_b07_73C7:
        incbin "../data/bank07/b07_73C7_sprite_rle.bin"     ; 73C7

; ---- sprite_b07_73DA   73DAh-7456h  (파일 0F3DAh, 125바이트)
; 스프라이트 그림, RLE 압축(rle_unpack_to_vram).
; spriteload_* 목록이 가리킨다.
sprite_b07_73DA:
        incbin "../data/bank07/b07_73DA_sprite_rle.bin"     ; 73DA

; ---- sprite_b07_7457   7457h-7579h  (파일 0F457h, 291바이트)
; 스프라이트 그림, RLE 압축(rle_unpack_to_vram).
; 가리키는 코드·표를 찾지 못했다. 앞뒤 그림과 빈틈없이 이어져 풀리므로 쓰이지 않은 그림으로 본다(추정).
sprite_b07_7457:
        incbin "../data/bank07/b07_7457_sprite_rle_unreferenced.bin"    ; 7457

; ---- sprite_b07_757A   757Ah-764Ch  (파일 0F57Ah, 211바이트)
; 스프라이트 그림, RLE 압축(rle_unpack_to_vram).
; 가리키는 코드·표를 찾지 못했다. 앞뒤 그림과 빈틈없이 이어져 풀리므로 쓰이지 않은 그림으로 본다(추정).
sprite_b07_757A:
        incbin "../data/bank07/b07_757A_sprite_rle_unreferenced.bin"    ; 757A

; ---- sprite_b07_764D   764Dh-770Bh  (파일 0F64Dh, 191바이트)
; 스프라이트 그림, RLE 압축(rle_unpack_to_vram).
; 가리키는 코드·표를 찾지 못했다. 앞뒤 그림과 빈틈없이 이어져 풀리므로 쓰이지 않은 그림으로 본다(추정).
sprite_b07_764D:
        incbin "../data/bank07/b07_764D_sprite_rle_unreferenced.bin"    ; 764D

; ---- sprite_b07_770C   770Ch-77F5h  (파일 0F70Ch, 234바이트)
; 스프라이트 그림, RLE 압축(rle_unpack_to_vram).
; 가리키는 코드·표를 찾지 못했다. 앞뒤 그림과 빈틈없이 이어져 풀리므로 쓰이지 않은 그림으로 본다(추정).
sprite_b07_770C:
        incbin "../data/bank07/b07_770C_sprite_rle_unreferenced.bin"    ; 770C

; ---- sprite_b07_77F6   77F6h-78DFh  (파일 0F7F6h, 234바이트)
; 스프라이트 그림, RLE 압축(rle_unpack_to_vram).
; 가리키는 코드·표를 찾지 못했다. 앞뒤 그림과 빈틈없이 이어져 풀리므로 쓰이지 않은 그림으로 본다(추정).
sprite_b07_77F6:
        incbin "../data/bank07/b07_77F6_sprite_rle_unreferenced.bin"    ; 77F6

; ---- sprite_b07_78E0   78E0h-79C8h  (파일 0F8E0h, 233바이트)
; 스프라이트 그림, RLE 압축(rle_unpack_to_vram).
; 가리키는 코드·표를 찾지 못했다. 앞뒤 그림과 빈틈없이 이어져 풀리므로 쓰이지 않은 그림으로 본다(추정).
sprite_b07_78E0:
        incbin "../data/bank07/b07_78E0_sprite_rle_unreferenced.bin"    ; 78E0

; ---- sprite_b07_79C9   79C9h-7AB4h  (파일 0F9C9h, 236바이트)
; 스프라이트 그림, RLE 압축(rle_unpack_to_vram).
; 가리키는 코드·표를 찾지 못했다. 앞뒤 그림과 빈틈없이 이어져 풀리므로 쓰이지 않은 그림으로 본다(추정).
sprite_b07_79C9:
        incbin "../data/bank07/b07_79C9_sprite_rle_unreferenced.bin"    ; 79C9

; ---- sprite_b07_7AB5   7AB5h-7B9Ch  (파일 0FAB5h, 232바이트)
; 스프라이트 그림, RLE 압축(rle_unpack_to_vram).
; 가리키는 코드·표를 찾지 못했다. 앞뒤 그림과 빈틈없이 이어져 풀리므로 쓰이지 않은 그림으로 본다(추정).
sprite_b07_7AB5:
        incbin "../data/bank07/b07_7AB5_sprite_rle_unreferenced.bin"    ; 7AB5

; ---- sprite_b07_7B9D   7B9Dh-7C73h  (파일 0FB9Dh, 215바이트)
; 스프라이트 그림, RLE 압축(rle_unpack_to_vram).
; 가리키는 코드·표를 찾지 못했다. 앞뒤 그림과 빈틈없이 이어져 풀리므로 쓰이지 않은 그림으로 본다(추정).
sprite_b07_7B9D:
        incbin "../data/bank07/b07_7B9D_sprite_rle_unreferenced.bin"    ; 7B9D

; ---- sprite_b07_7C74   7C74h-7D4Ch  (파일 0FC74h, 217바이트)
; 스프라이트 그림, RLE 압축(rle_unpack_to_vram).
; 가리키는 코드·표를 찾지 못했다. 앞뒤 그림과 빈틈없이 이어져 풀리므로 쓰이지 않은 그림으로 본다(추정).
sprite_b07_7C74:
        incbin "../data/bank07/b07_7C74_sprite_rle_unreferenced.bin"    ; 7C74

; ---- sprite_b07_7D4D   7D4Dh-7DF1h  (파일 0FD4Dh, 165바이트)
; 스프라이트 그림, RLE 압축(rle_unpack_to_vram).
; 가리키는 코드·표를 찾지 못했다. 앞뒤 그림과 빈틈없이 이어져 풀리므로 쓰이지 않은 그림으로 본다(추정).
sprite_b07_7D4D:
        incbin "../data/bank07/b07_7D4D_sprite_rle_unreferenced.bin"    ; 7D4D

; ---- sprite_b07_7DF2   7DF2h-7E76h  (파일 0FDF2h, 133바이트)
; 스프라이트 그림, RLE 압축(rle_unpack_to_vram).
; 가리키는 코드·표를 찾지 못했다. 앞뒤 그림과 빈틈없이 이어져 풀리므로 쓰이지 않은 그림으로 본다(추정).
sprite_b07_7DF2:
        incbin "../data/bank07/b07_7DF2_sprite_rle_unreferenced.bin"    ; 7DF2

; ---- sprite_b07_7E77   7E77h-7F12h  (파일 0FE77h, 156바이트)
; 스프라이트 그림, RLE 압축(rle_unpack_to_vram).
; 가리키는 코드·표를 찾지 못했다. 앞뒤 그림과 빈틈없이 이어져 풀리므로 쓰이지 않은 그림으로 본다(추정).
sprite_b07_7E77:
        incbin "../data/bank07/b07_7E77_sprite_rle_unreferenced.bin"    ; 7E77

; ---- sprite_b07_7F13   7F13h-7FFBh  (파일 0FF13h, 233바이트)
; 스프라이트 그림, RLE 압축(rle_unpack_to_vram).
; 가리키는 코드·표를 찾지 못했다. 앞뒤 그림과 빈틈없이 이어져 풀리므로 쓰이지 않은 그림으로 본다(추정).
sprite_b07_7F13:
        incbin "../data/bank07/b07_7F13_sprite_rle_unreferenced.bin"    ; 7F13

; ---- sprite_b07_7FFC   7FFCh-7FFFh  (파일 0FFFCh, 4바이트)
; 스프라이트 그림, RLE 압축(rle_unpack_to_vram).
; 가리키는 코드·표를 찾지 못했다. 앞뒤 그림과 빈틈없이 이어져 풀리므로 쓰이지 않은 그림으로 본다(추정).
sprite_b07_7FFC:
        incbin "../data/bank07/b07_7FFC_sprite_rle_unreferenced.bin"    ; 7FFC

; ---- 뱅크 7 끝
