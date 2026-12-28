; =============================================================================================
; 불새 봉황편 (火の鳥 鳳凰編, Konami RC747, MSX2) - 뱅크 11
; ROM 파일 16000h-17FFFh, 실행 창 8000h-9FFFh
; 데이터: 구역별 맵 블록과 엔딩 타일 그림.
;
; 줄 끝 주석: CPU 주소, 설명. RAM 이름은 ram.inc, BIOS·매퍼 이름은 msx.inc에 있다.
; "(추정)"은 코드만으로 확정하지 못한 해석, "(용도 미확인)"은 쓰임을 찾지 못한 것이다.
; =============================================================================================

        include "msx.inc"
        include "ram.inc"

        org  8000h

; ---- 앞 뱅크에서 이어지는 부분   8000h-813Fh  (파일 16000h, 320바이트)
; 구역 0의 맵 블록. 한 줄이 블록 하나 = 가로로 놓인 메타타일 번호 8개(32타일 폭).
; 앞 뱅크의 map_blocks_area00에서 이어진다.
        db 3Eh,0Ah,00h,01h,13h,24h,6Bh,3Bh      ; 8000  블록 08h
        db 3Ah,1Ah,03h,00h,2Fh,2Ah,6Ch,11h      ; 8008  블록 09h
        db 3Ah,1Dh,00h,13h,62h,21h,03h,06h      ; 8010  블록 0Ah
        db 3Ah,4Ch,57h,4Dh,2Ah,1Ah,13h,31h      ; 8018  블록 0Bh
        db 36h,5Ch,5Eh,5Dh,2Ch,1Ch,16h,3Bh      ; 8020  블록 0Ch
        db 3Ah,4Ch,58h,4Dh,2Dh,1Ah,15h,3Bh      ; 8028  블록 0Dh
        db 36h,5Ch,5Eh,5Dh,2Ch,1Ch,19h,3Fh      ; 8030  블록 0Eh
        db 36h,1Dh,02h,15h,2Ah,1Ch,0Dh,3Fh      ; 8038  블록 0Fh
        db 36h,4Ch,57h,4Dh,2Ch,63h,08h,11h      ; 8040  블록 10h
        db 3Ah,5Ch,5Fh,5Dh,2Dh,64h,1Bh,03h      ; 8048  블록 11h
        db 3Ah,1Dh,03h,00h,23h,2Ch,26h,26h      ; 8050  블록 12h
        db 3Eh,0Ah,00h,01h,00h,66h,23h,2Dh      ; 8058  블록 13h
        db 3Ch,0Ch,01h,00h,01h,02h,03h,22h      ; 8060  블록 14h
        db 3Eh,0Ah,00h,01h,00h,01h,00h,06h      ; 8068  블록 15h
        db 3Eh,0Ch,01h,00h,01h,00h,13h,31h      ; 8070  블록 16h
        db 3Ch,0Ah,02h,01h,00h,01h,16h,33h      ; 8078  블록 17h
        db 3Eh,0Ch,13h,24h,1Ah,03h,19h,3Bh      ; 8080  블록 18h
        db 10h,09h,15h,2Ch,1Ch,01h,0Bh,3Fh      ; 8088  블록 19h
        db 07h,00h,2Fh,2Dh,1Ah,00h,08h,11h      ; 8090  블록 1Ah
        db 30h,26h,62h,2Ah,1Ch,01h,02h,06h      ; 8098  블록 1Bh
        db 32h,2Ch,2Dh,65h,67h,00h,13h,31h      ; 80A0  블록 1Ch
        db 36h,21h,22h,25h,00h,02h,16h,3Bh      ; 80A8  블록 1Dh
        db 3Ah,1Ah,01h,00h,01h,00h,19h,3Bh      ; 80B0  블록 1Eh
        db 3Ah,1Dh,00h,02h,00h,01h,0Bh,3Fh      ; 80B8  블록 1Fh
        db 3Eh,0Ah,01h,00h,03h,00h,0Dh,3Fh      ; 80C0  블록 20h
        db 3Ah,1Ah,00h,01h,00h,01h,0Bh,3Fh      ; 80C8  블록 21h
        db 36h,1Ch,02h,00h,01h,03h,15h,3Bh      ; 80D0  블록 22h
        db 3Ah,4Ch,56h,58h,58h,57h,4Dh,37h      ; 80D8  블록 23h
        db 36h,41h,4Ah,4Ah,53h,60h,5Dh,3Bh      ; 80E0  블록 24h
        db 36h,42h,4Ah,4Ah,55h,04h,19h,37h      ; 80E8  블록 25h
        db 36h,41h,4Ah,4Ah,5Ah,56h,4Dh,3Bh      ; 80F0  블록 26h
        db 3Ah,40h,53h,60h,61h,52h,46h,3Bh      ; 80F8  블록 27h
        db 3Ah,40h,55h,04h,05h,54h,44h,3Bh      ; 8100  블록 28h
        db 3Ah,42h,5Ah,56h,58h,5Bh,43h,37h      ; 8108  블록 29h
        db 36h,5Ch,61h,52h,4Ah,4Ah,45h,37h      ; 8110  블록 2Ah
        db 36h,1Dh,05h,54h,4Ah,4Ah,46h,3Bh      ; 8118  블록 2Bh
        db 3Ah,4Ch,58h,5Bh,4Ah,4Ah,46h,3Bh      ; 8120  블록 2Ch
        db 36h,5Ch,5Fh,5Eh,5Eh,5Fh,5Dh,3Bh      ; 8128  블록 2Dh
        db 3Ah,1Dh,01h,00h,01h,02h,19h,3Bh      ; 8130  블록 2Eh
        db 3Eh,0Ch,03h,01h,02h,01h,0Bh,3Fh      ; 8138  블록 2Fh

; ---- map_blocks_area01   8140h-82BFh  (파일 16140h, 384바이트)
; 구역 1의 맵 블록. 한 줄이 블록 하나 = 가로로 놓인 메타타일 번호 8개(32타일 폭).
map_blocks_area01:
        db 3Eh,3Eh,3Eh,0Ah,0Dh,3Fh,3Fh,3Fh      ; 8140  블록 00h
        db 3Eh,3Eh,0Eh,09h,08h,0Fh,3Fh,3Fh      ; 8148  블록 01h
        db 3Eh,0Eh,09h,03h,00h,08h,0Fh,3Dh      ; 8150  블록 02h
        db 3Ch,0Ch,01h,00h,01h,00h,0Bh,39h      ; 8158  블록 03h
        db 38h,0Ah,00h,01h,00h,02h,15h,37h      ; 8160  블록 04h
        db 3Ah,1Dh,01h,00h,01h,00h,17h,37h      ; 8168  블록 05h
        db 36h,1Ch,02h,01h,00h,01h,19h,3Bh      ; 8170  블록 06h
        db 3Ah,1Dh,03h,00h,01h,00h,0Bh,3Fh      ; 8178  블록 07h
        db 3Eh,0Ah,00h,01h,00h,03h,0Dh,3Fh      ; 8180  블록 08h
        db 10h,09h,01h,00h,01h,00h,19h,37h      ; 8188  블록 09h
        db 07h,02h,00h,13h,24h,26h,35h,3Bh      ; 8190  블록 0Ah
        db 30h,26h,26h,27h,2Ch,50h,0Fh,3Fh      ; 8198  블록 0Bh
        db 32h,48h,4Bh,1Fh,66h,4Fh,08h,11h      ; 81A0  블록 0Ch
        db 3Ah,42h,5Ah,56h,57h,59h,00h,06h      ; 81A8  블록 0Dh
        db 36h,5Ch,61h,52h,4Ah,5Ah,4Dh,35h      ; 81B0  블록 0Eh
        db 3Ah,6Bh,26h,2Eh,2Eh,2Eh,2Eh,3Bh      ; 81B8  블록 0Fh
        db 10h,6Dh,23h,2Dh,2Ch,2Dh,21h,11h      ; 81C0  블록 10h
        db 07h,01h,02h,23h,2Ch,2Ah,1Ah,06h      ; 81C8  블록 11h
        db 30h,1Bh,01h,00h,23h,2Ch,28h,31h      ; 81D0  블록 12h
        db 36h,26h,1Bh,03h,19h,2Ah,1Eh,37h      ; 81D8  블록 13h
        db 20h,2Dh,26h,1Bh,15h,2Dh,1Eh,3Bh      ; 81E0  블록 14h
        db 07h,23h,2Ch,1Ch,16h,2Ch,1Eh,3Bh      ; 81E8  블록 15h
        db 30h,1Eh,2Ah,1Ah,19h,2Dh,1Eh,37h      ; 81F0  블록 16h
        db 3Ah,1Eh,2Dh,1Ah,16h,2Ch,6Bh,3Bh      ; 81F8  블록 17h
        db 36h,1Eh,2Ch,1Ch,15h,2Dh,6Eh,3Bh      ; 8200  블록 18h
        db 3Ah,1Eh,2Ch,1Ch,16h,2Dh,1Ch,11h      ; 8208  블록 19h
        db 10h,2Fh,2Ah,1Ah,19h,2Ch,63h,06h      ; 8210  블록 1Ah
        db 13h,62h,2Ch,1Ah,16h,2Ah,64h,31h      ; 8218  블록 1Bh
        db 27h,2Dh,21h,01h,00h,23h,2Ch,33h      ; 8220  블록 1Ch
        db 29h,21h,03h,00h,01h,00h,23h,37h      ; 8228  블록 1Dh
        db 32h,1Ah,00h,01h,00h,01h,15h,37h      ; 8230  블록 1Eh
        db 3Ah,1Ch,01h,00h,01h,03h,19h,3Bh      ; 8238  블록 1Fh
        db 3Ah,1Dh,02h,01h,01h,00h,0Bh,3Fh      ; 8240  블록 20h
        db 3Eh,0Ch,00h,02h,00h,01h,0Dh,3Fh      ; 8248  블록 21h
        db 3Ch,0Ah,01h,00h,01h,00h,0Bh,3Fh      ; 8250  블록 22h
        db 38h,1Ch,00h,01h,00h,01h,0Dh,3Fh      ; 8258  블록 23h
        db 3Ah,1Ah,01h,00h,01h,03h,0Bh,3Dh      ; 8260  블록 24h
        db 36h,1Dh,00h,01h,00h,01h,0Dh,39h      ; 8268  블록 25h
        db 3Eh,1Dh,02h,00h,01h,00h,0Bh,3Bh      ; 8270  블록 26h
        db 36h,1Dh,00h,01h,00h,01h,0Dh,3Bh      ; 8278  블록 27h
        db 3Ch,0Ch,01h,03h,01h,02h,0Bh,3Dh      ; 8280  블록 28h
        db 38h,34h,26h,1Ah,13h,24h,35h,39h      ; 8288  블록 29h
        db 3Ah,3Ah,2Ch,1Ch,16h,2Dh,3Bh,3Bh      ; 8290  블록 2Ah
        db 3Eh,3Ah,6Fh,70h,71h,72h,37h,3Fh      ; 8298  블록 2Bh
        db 3Eh,36h,73h,74h,75h,76h,37h,3Fh      ; 82A0  블록 2Ch
        db 3Eh,3Ah,77h,78h,79h,7Ah,3Fh,3Fh      ; 82A8  블록 2Dh
        db 3Eh,3Eh,32h,1Ch,19h,3Bh,3Fh,3Fh      ; 82B0  블록 2Eh
        db 3Eh,36h,3Ah,1Ch,0Bh,3Fh,3Fh,3Fh      ; 82B8  블록 2Fh

; ---- map_blocks_area02   82C0h-843Fh  (파일 162C0h, 384바이트)
; 구역 2의 맵 블록. 한 줄이 블록 하나 = 가로로 놓인 메타타일 번호 8개(32타일 폭).
map_blocks_area02:
        db 3Eh,0Ah,15h,2Ch,1Ah,01h,0Dh,3Fh      ; 82C0  블록 00h
        db 3Eh,0Ch,16h,2Dh,1Ch,00h,0Bh,3Fh      ; 82C8  블록 01h
        db 3Eh,0Ah,17h,2Ch,1Ah,01h,0Dh,3Fh      ; 82D0  블록 02h
        db 3Ah,1Ch,15h,2Ah,1Ah,00h,0Bh,3Fh      ; 82D8  블록 03h
        db 3Ah,1Dh,17h,2Dh,1Ch,03h,0Dh,3Dh      ; 82E0  블록 04h
        db 36h,1Ch,16h,2Dh,1Ch,00h,0Bh,39h      ; 82E8  블록 05h
        db 3Ah,1Dh,15h,2Ch,1Ah,01h,16h,37h      ; 82F0  블록 06h
        db 3Ch,0Ah,17h,2Ah,1Ch,03h,17h,3Bh      ; 82F8  블록 07h
        db 38h,0Ch,16h,2Ch,1Ch,01h,19h,37h      ; 8300  블록 08h
        db 3Ah,1Ch,15h,2Ah,1Ah,00h,0Bh,3Fh      ; 8308  블록 09h
        db 3Ah,1Ch,16h,2Ah,1Ch,01h,0Dh,3Fh      ; 8310  블록 0Ah
        db 3Ah,1Dh,17h,2Ch,1Ah,02h,0Bh,3Fh      ; 8318  블록 0Bh
        db 10h,09h,2Fh,2Dh,1Ah,00h,0Dh,3Dh      ; 8320  블록 0Ch
        db 07h,13h,62h,2Ch,1Ch,00h,0Bh,39h      ; 8328  블록 0Dh
        db 34h,27h,2Dh,21h,03h,01h,16h,3Bh      ; 8330  블록 0Eh
        db 3Ah,21h,66h,00h,01h,00h,15h,37h      ; 8338  블록 0Fh
        db 10h,01h,00h,01h,00h,01h,17h,3Bh      ; 8340  블록 10h
        db 07h,00h,01h,00h,01h,00h,19h,3Bh      ; 8348  블록 11h
        db 30h,1Bh,00h,01h,00h,02h,0Bh,3Fh      ; 8350  블록 12h
        db 36h,1Dh,02h,00h,01h,00h,0Dh,3Fh      ; 8358  블록 13h
        db 3Ah,1Dh,00h,01h,00h,01h,0Bh,3Dh      ; 8360  블록 14h
        db 3Ch,0Ah,01h,00h,02h,00h,0Dh,39h      ; 8368  블록 15h
        db 38h,0Ch,00h,01h,00h,03h,16h,3Bh      ; 8370  블록 16h
        db 3Ah,1Dh,01h,00h,01h,00h,19h,37h      ; 8378  블록 17h
        db 3Ah,4Ch,58h,57h,58h,58h,4Dh,3Bh      ; 8380  블록 18h
        db 10h,5Eh,5Dh,2Eh,40h,53h,60h,11h      ; 8388  블록 19h
        db 07h,00h,2Fh,2Ch,41h,55h,04h,06h      ; 8390  블록 1Ah
        db 34h,26h,62h,2Dh,42h,5Ah,4Dh,35h      ; 8398  블록 1Bh
        db 32h,21h,22h,66h,5Eh,5Eh,5Dh,3Bh      ; 83A0  블록 1Ch
        db 36h,1Ah,01h,00h,01h,03h,19h,37h      ; 83A8  블록 1Dh
        db 3Ah,1Ch,00h,02h,00h,00h,0Bh,3Fh      ; 83B0  블록 1Eh
        db 3Ah,1Dh,01h,00h,01h,00h,0Dh,37h      ; 83B8  블록 1Fh
        db 3Eh,0Ah,00h,01h,00h,01h,0Bh,3Dh      ; 83C0  블록 20h
        db 3Eh,0Ch,01h,00h,01h,00h,0Dh,39h      ; 83C8  블록 21h
        db 3Ch,0Ah,02h,01h,00h,01h,16h,3Bh      ; 83D0  블록 22h
        db 38h,0Ch,01h,00h,01h,03h,17h,37h      ; 83D8  블록 23h
        db 3Ah,1Ch,18h,26h,1Ah,01h,19h,3Bh      ; 83E0  블록 24h
        db 3Ah,4Ch,49h,2Ch,1Ch,00h,0Bh,3Fh      ; 83E8  블록 25h
        db 36h,69h,5Dh,2Dh,1Ah,01h,0Dh,3Dh      ; 83F0  블록 26h
        db 3Ah,14h,4Dh,2Ah,1Ch,02h,0Bh,39h      ; 83F8  블록 27h
        db 36h,5Ch,6Ah,2Ch,1Ah,01h,0Dh,3Fh      ; 8400  블록 28h
        db 36h,4Ch,68h,2Dh,1Ah,00h,0Bh,3Fh      ; 8408  블록 29h
        db 3Ah,5Ch,5Dh,2Ch,1Ah,01h,0Dh,3Dh      ; 8410  블록 2Ah
        db 3Ah,1Ch,17h,2Ch,1Ch,03h,0Bh,39h      ; 8418  블록 2Bh
        db 36h,1Dh,15h,2Ah,1Ch,01h,0Dh,3Fh      ; 8420  블록 2Ch
        db 3Ah,1Dh,16h,2Dh,1Ah,00h,0Bh,3Fh      ; 8428  블록 2Dh
        db 3Eh,0Ah,15h,2Dh,1Ch,02h,0Dh,3Fh      ; 8430  블록 2Eh
        db 3Eh,0Ch,16h,2Ch,1Ch,00h,0Bh,3Fh      ; 8438  블록 2Fh

; ---- map_blocks_area03   8440h-85BFh  (파일 16440h, 384바이트)
; 구역 3의 맵 블록. 한 줄이 블록 하나 = 가로로 놓인 메타타일 번호 8개(32타일 폭).
map_blocks_area03:
        db 00h,32h,32h,32h,32h,32h,02h,03h      ; 8440  블록 00h
        db 04h,32h,32h,32h,32h,32h,06h,07h      ; 8448  블록 01h
        db 00h,32h,32h,32h,32h,32h,02h,03h      ; 8450  블록 02h
        db 04h,32h,32h,32h,32h,3Eh,0Ah,0Bh      ; 8458  블록 03h
        db 00h,32h,32h,32h,2Eh,27h,0Eh,0Fh      ; 8460  블록 04h
        db 04h,27h,32h,3Eh,3Dh,3Ch,06h,07h      ; 8468  블록 05h
        db 00h,3Ah,2Eh,3Ch,27h,43h,02h,03h      ; 8470  블록 06h
        db 04h,42h,41h,3Dh,27h,3Dh,0Ah,0Bh      ; 8478  블록 07h
        db 00h,40h,27h,2Eh,3Eh,32h,0Eh,0Fh      ; 8480  블록 08h
        db 04h,3Dh,3Eh,32h,32h,32h,36h,37h      ; 8488  블록 09h
        db 00h,2Eh,32h,32h,32h,2Eh,24h,22h      ; 8490  블록 0Ah
        db 04h,32h,32h,32h,32h,32h,27h,32h      ; 8498  블록 0Bh
        db 00h,32h,32h,32h,32h,32h,08h,09h      ; 84A0  블록 0Ch
        db 04h,32h,32h,32h,32h,42h,0Ah,0Bh      ; 84A8  블록 0Dh
        db 00h,32h,32h,27h,43h,2Eh,0Eh,0Fh      ; 84B0  블록 0Eh
        db 04h,32h,32h,3Eh,27h,32h,06h,07h      ; 84B8  블록 0Fh
        db 00h,32h,32h,32h,32h,32h,02h,03h      ; 84C0  블록 10h
        db 2Ah,2Bh,32h,32h,32h,32h,06h,07h      ; 84C8  블록 11h
        db 1Ah,2Fh,01h,32h,32h,27h,02h,03h      ; 84D0  블록 12h
        db 29h,52h,1Eh,17h,32h,32h,06h,07h      ; 84D8  블록 13h
        db 1Ch,50h,1Ah,1Bh,2Eh,32h,02h,03h      ; 84E0  블록 14h
        db 32h,31h,1Eh,1Fh,27h,32h,0Ah,0Bh      ; 84E8  블록 15h
        db 34h,35h,21h,1Bh,32h,43h,0Eh,0Fh      ; 84F0  블록 16h
        db 38h,39h,25h,26h,2Eh,32h,06h,07h      ; 84F8  블록 17h
        db 00h,27h,43h,3Ch,3Eh,2Eh,02h,03h      ; 8500  블록 18h
        db 04h,41h,3Ch,3Eh,27h,32h,0Ah,0Bh      ; 8508  블록 19h
        db 00h,3Ch,3Eh,2Eh,32h,32h,0Eh,0Fh      ; 8510  블록 1Ah
        db 04h,27h,32h,32h,32h,32h,06h,07h      ; 8518  블록 1Bh
        db 00h,32h,32h,32h,32h,27h,02h,03h      ; 8520  블록 1Ch
        db 04h,32h,32h,32h,32h,32h,06h,07h      ; 8528  블록 1Dh
        db 00h,32h,15h,16h,17h,32h,02h,03h      ; 8530  블록 1Eh
        db 04h,27h,19h,1Ah,1Bh,43h,0Ah,0Bh      ; 8538  블록 1Fh
        db 00h,32h,1Dh,1Eh,1Fh,32h,0Eh,0Fh      ; 8540  블록 20h
        db 3Fh,2Eh,19h,1Ah,1Bh,42h,0Ah,0Bh      ; 8548  블록 21h
        db 1Ch,32h,1Dh,1Eh,1Fh,27h,0Eh,0Fh      ; 8550  블록 22h
        db 32h,32h,19h,1Ah,1Bh,32h,06h,07h      ; 8558  블록 23h
        db 20h,32h,1Dh,1Eh,1Fh,32h,02h,03h      ; 8560  블록 24h
        db 1Ch,27h,19h,1Ah,1Bh,43h,06h,07h      ; 8568  블록 25h
        db 32h,32h,31h,1Eh,1Fh,32h,02h,03h      ; 8570  블록 26h
        db 14h,18h,30h,21h,1Bh,32h,0Ah,0Bh      ; 8578  블록 27h
        db 23h,22h,22h,25h,26h,27h,0Eh,0Fh      ; 8580  블록 28h
        db 3Ah,3Eh,32h,32h,2Eh,3Eh,06h,07h      ; 8588  블록 29h
        db 01h,32h,32h,3Eh,32h,27h,02h,03h      ; 8590  블록 2Ah
        db 04h,3Ah,3Ch,3Ah,3Ch,2Eh,0Ah,0Bh      ; 8598  블록 2Bh
        db 00h,2Eh,3Dh,3Ch,27h,41h,0Eh,0Fh      ; 85A0  블록 2Ch
        db 04h,43h,42h,2Eh,32h,27h,06h,07h      ; 85A8  블록 2Dh
        db 00h,40h,3Eh,32h,3Eh,32h,02h,03h      ; 85B0  블록 2Eh
        db 04h,32h,32h,32h,32h,32h,06h,07h      ; 85B8  블록 2Fh

; ---- map_blocks_area04   85C0h-873Fh  (파일 165C0h, 384바이트)
; 구역 4의 맵 블록. 한 줄이 블록 하나 = 가로로 놓인 메타타일 번호 8개(32타일 폭).
map_blocks_area04:
        db 1Ah,1Ah,21h,1Bh,19h,21h,1Ah,1Ah      ; 85C0  블록 00h
        db 38h,39h,25h,26h,24h,22h,2Ch,2Dh      ; 85C8  블록 01h
        db 00h,41h,3Eh,2Eh,3Ah,42h,02h,03h      ; 85D0  블록 02h
        db 04h,3Eh,32h,27h,32h,32h,0Ah,0Bh      ; 85D8  블록 03h
        db 00h,27h,32h,32h,32h,2Eh,0Eh,0Fh      ; 85E0  블록 04h
        db 04h,32h,32h,32h,32h,32h,06h,07h      ; 85E8  블록 05h
        db 00h,32h,32h,32h,32h,42h,02h,03h      ; 85F0  블록 06h
        db 04h,32h,32h,32h,2Eh,27h,0Ah,0Bh      ; 85F8  블록 07h
        db 00h,32h,32h,32h,32h,32h,0Eh,0Fh      ; 8600  블록 08h
        db 3Fh,32h,32h,32h,32h,3Eh,02h,03h      ; 8608  블록 09h
        db 1Ch,32h,32h,32h,32h,32h,06h,07h      ; 8610  블록 0Ah
        db 2Eh,32h,32h,32h,32h,27h,31h,1Eh      ; 8618  블록 0Bh
        db 34h,12h,14h,18h,14h,18h,30h,21h      ; 8620  블록 0Ch
        db 38h,39h,23h,22h,23h,22h,22h,22h      ; 8628  블록 0Dh
        db 00h,40h,3Ch,41h,3Eh,3Dh,43h,3Eh      ; 8630  블록 0Eh
        db 04h,3Ch,42h,3Eh,3Dh,27h,0Ch,0Dh      ; 8638  블록 0Fh
        db 00h,41h,3Ch,3Dh,3Eh,43h,02h,03h      ; 8640  블록 10h
        db 04h,2Eh,27h,3Eh,2Eh,40h,06h,07h      ; 8648  블록 11h
        db 00h,3Ch,3Dh,3Eh,42h,32h,02h,03h      ; 8650  블록 12h
        db 04h,3Ah,27h,3Dh,3Eh,43h,0Ah,0Bh      ; 8658  블록 13h
        db 00h,3Ch,3Ah,3Eh,27h,32h,0Eh,0Fh      ; 8660  블록 14h
        db 04h,41h,32h,32h,32h,32h,0Ah,0Bh      ; 8668  블록 15h
        db 00h,32h,32h,32h,32h,32h,0Eh,0Fh      ; 8670  블록 16h
        db 04h,32h,32h,32h,32h,32h,06h,07h      ; 8678  블록 17h
        db 00h,32h,32h,32h,32h,32h,02h,03h      ; 8680  블록 18h
        db 04h,32h,32h,32h,27h,32h,0Ah,0Bh      ; 8688  블록 19h
        db 00h,32h,32h,32h,32h,42h,0Eh,0Fh      ; 8690  블록 1Ah
        db 04h,32h,32h,32h,32h,3Eh,06h,07h      ; 8698  블록 1Bh
        db 00h,32h,32h,32h,2Eh,32h,02h,03h      ; 86A0  블록 1Ch
        db 04h,32h,32h,32h,32h,32h,06h,07h      ; 86A8  블록 1Dh
        db 00h,32h,32h,32h,32h,32h,02h,03h      ; 86B0  블록 1Eh
        db 04h,32h,2Eh,32h,32h,32h,0Ah,0Bh      ; 86B8  블록 1Fh
        db 00h,43h,32h,27h,32h,3Eh,0Eh,0Fh      ; 86C0  블록 20h
        db 04h,32h,32h,32h,32h,32h,0Ah,0Bh      ; 86C8  블록 21h
        db 00h,32h,32h,32h,32h,2Eh,0Eh,0Fh      ; 86D0  블록 22h
        db 04h,32h,32h,32h,32h,32h,06h,07h      ; 86D8  블록 23h
        db 00h,32h,32h,32h,32h,3Eh,02h,03h      ; 86E0  블록 24h
        db 04h,32h,32h,3Eh,3Dh,27h,06h,07h      ; 86E8  블록 25h
        db 00h,32h,3Eh,3Dh,3Ch,3Dh,02h,03h      ; 86F0  블록 26h
        db 00h,43h,27h,3Eh,3Dh,42h,06h,07h      ; 86F8  블록 27h
        db 2Ah,2Bh,40h,2Eh,3Ch,41h,31h,1Eh      ; 8700  블록 28h
        db 1Ah,2Fh,12h,13h,11h,12h,35h,1Ah      ; 8708  블록 29h
        db 1Ah,1Ah,1Ah,1Fh,19h,1Ah,1Ah,1Ah      ; 8710  블록 2Ah
        db 1Ah,1Ah,44h,45h,46h,47h,1Ah,1Ah      ; 8718  블록 2Bh
        db 1Ah,1Ah,48h,49h,4Ah,4Bh,1Ah,1Ah      ; 8720  블록 2Ch
        db 1Ah,1Ah,4Ch,4Dh,4Eh,4Fh,1Ah,1Ah      ; 8728  블록 2Dh
        db 1Ah,1Ah,1Ah,1Fh,19h,1Ah,1Ah,1Ah      ; 8730  블록 2Eh
        db 1Ah,1Ah,1Ah,1Fh,1Dh,1Ah,1Ah,1Ah      ; 8738  블록 2Fh

; ---- map_blocks_area05   8740h-88BFh  (파일 16740h, 384바이트)
; 구역 5의 맵 블록. 한 줄이 블록 하나 = 가로로 놓인 메타타일 번호 8개(32타일 폭).
map_blocks_area05:
        db 00h,32h,1Dh,1Eh,1Fh,32h,02h,03h      ; 8740  블록 00h
        db 04h,27h,19h,1Ah,1Bh,42h,0Ah,0Bh      ; 8748  블록 01h
        db 00h,32h,1Dh,1Eh,1Fh,32h,0Eh,0Fh      ; 8750  블록 02h
        db 04h,32h,19h,1Ah,1Bh,2Eh,06h,07h      ; 8758  블록 03h
        db 00h,32h,1Dh,1Eh,1Fh,32h,02h,03h      ; 8760  블록 04h
        db 1Ah,20h,52h,21h,1Bh,43h,06h,07h      ; 8768  블록 05h
        db 38h,1Ch,51h,25h,26h,27h,02h,03h      ; 8770  블록 06h
        db 00h,3Ch,3Eh,3Ch,42h,41h,06h,07h      ; 8778  블록 07h
        db 00h,3Eh,41h,3Eh,2Eh,3Dh,02h,03h      ; 8780  블록 08h
        db 04h,43h,3Dh,3Ah,3Eh,40h,0Ah,0Bh      ; 8788  블록 09h
        db 00h,3Dh,27h,32h,32h,32h,0Eh,0Fh      ; 8790  블록 0Ah
        db 04h,32h,32h,32h,32h,32h,06h,07h      ; 8798  블록 0Bh
        db 3Bh,32h,32h,32h,32h,2Eh,02h,03h      ; 87A0  블록 0Ch
        db 1Ch,32h,32h,32h,43h,32h,0Ah,0Bh      ; 87A8  블록 0Dh
        db 32h,27h,32h,42h,27h,32h,0Eh,0Fh      ; 87B0  블록 0Eh
        db 05h,11h,12h,13h,32h,32h,0Ah,0Bh      ; 87B8  블록 0Fh
        db 00h,1Dh,1Eh,1Fh,32h,32h,0Eh,0Fh      ; 87C0  블록 10h
        db 04h,19h,1Ah,1Bh,32h,32h,06h,07h      ; 87C8  블록 11h
        db 00h,1Dh,1Eh,1Fh,32h,32h,02h,03h      ; 87D0  블록 12h
        db 04h,19h,1Ah,1Bh,43h,32h,36h,37h      ; 87D8  블록 13h
        db 00h,1Dh,1Eh,1Fh,32h,3Eh,24h,22h      ; 87E0  블록 14h
        db 04h,19h,1Ah,1Bh,27h,32h,32h,3Eh      ; 87E8  블록 15h
        db 00h,1Dh,1Eh,1Fh,32h,32h,08h,09h      ; 87F0  블록 16h
        db 04h,19h,1Ah,1Bh,32h,32h,06h,07h      ; 87F8  블록 17h
        db 00h,52h,1Eh,1Fh,32h,32h,02h,03h      ; 8800  블록 18h
        db 04h,50h,21h,1Bh,3Eh,3Ch,0Ah,0Bh      ; 8808  블록 19h
        db 00h,24h,25h,26h,41h,32h,0Eh,0Fh      ; 8810  블록 1Ah
        db 04h,40h,2Eh,42h,43h,3Dh,06h,07h      ; 8818  블록 1Bh
        db 00h,3Ch,3Dh,3Ah,3Dh,3Eh,02h,03h      ; 8820  블록 1Ch
        db 04h,3Dh,3Ah,3Eh,32h,32h,06h,07h      ; 8828  블록 1Dh
        db 00h,2Eh,3Ch,3Ah,3Ch,40h,02h,03h      ; 8830  블록 1Eh
        db 04h,3Ah,41h,3Ch,3Eh,2Eh,06h,07h      ; 8838  블록 1Fh
        db 00h,27h,3Ch,3Eh,3Ch,41h,02h,03h      ; 8840  블록 20h
        db 04h,3Ch,3Dh,3Ch,27h,3Eh,36h,37h      ; 8848  블록 21h
        db 00h,40h,3Eh,32h,32h,3Eh,24h,22h      ; 8850  블록 22h
        db 2Ah,2Bh,32h,32h,32h,32h,32h,3Eh      ; 8858  블록 23h
        db 1Ah,2Fh,18h,14h,18h,10h,18h,14h      ; 8860  블록 24h
        db 38h,39h,22h,23h,22h,22h,22h,23h      ; 8868  블록 25h
        db 00h,3Dh,42h,32h,27h,42h,43h,27h      ; 8870  블록 26h
        db 04h,2Eh,11h,34h,34h,14h,18h,14h      ; 8878  블록 27h
        db 00h,32h,1Dh,1Eh,39h,23h,22h,23h      ; 8880  블록 28h
        db 04h,32h,19h,1Ah,1Bh,3Ah,27h,3Eh      ; 8888  블록 29h
        db 00h,27h,1Dh,1Eh,1Fh,27h,08h,09h      ; 8890  블록 2Ah
        db 04h,3Ah,19h,1Ah,1Bh,43h,06h,07h      ; 8898  블록 2Bh
        db 00h,27h,1Dh,1Eh,1Fh,27h,02h,03h      ; 88A0  블록 2Ch
        db 04h,27h,19h,1Ah,1Bh,3Eh,06h,07h      ; 88A8  블록 2Dh
        db 00h,2Eh,1Dh,1Eh,1Fh,42h,02h,03h      ; 88B0  블록 2Eh
        db 04h,32h,19h,1Ah,1Bh,3Eh,06h,07h      ; 88B8  블록 2Fh

; ---- map_blocks_area06   88C0h-8A3Fh  (파일 168C0h, 384바이트)
; 구역 6의 맵 블록. 한 줄이 블록 하나 = 가로로 놓인 메타타일 번호 8개(32타일 폭).
map_blocks_area06:
        db 01h,17h,08h,0Ah,0Eh,0Ah,05h,22h      ; 88C0  블록 00h
        db 02h,07h,09h,0Bh,10h,08h,06h,23h      ; 88C8  블록 01h
        db 01h,03h,0Ah,0Eh,14h,09h,24h,22h      ; 88D0  블록 02h
        db 02h,04h,0Eh,0Ah,0Eh,0Ah,06h,23h      ; 88D8  블록 03h
        db 01h,03h,11h,21h,08h,0Eh,05h,22h      ; 88E0  블록 04h
        db 02h,0Dh,0Eh,0Ch,16h,0Ah,25h,23h      ; 88E8  블록 05h
        db 01h,0Fh,0Ah,14h,09h,0Bh,26h,22h      ; 88F0  블록 06h
        db 02h,15h,0Bh,0Ah,0Eh,0Eh,06h,23h      ; 88F8  블록 07h
        db 01h,03h,0Ah,0Eh,0Ah,10h,1Bh,22h      ; 8900  블록 08h
        db 02h,04h,10h,08h,0Ah,14h,1Ch,23h      ; 8908  블록 09h
        db 01h,03h,0Ch,16h,0Eh,0Eh,05h,18h      ; 8910  블록 0Ah
        db 02h,04h,0Ch,16h,0Ah,11h,21h,1Eh      ; 8918  블록 0Bh
        db 01h,03h,14h,09h,0Bh,0Ah,14h,1Ah      ; 8920  블록 0Ch
        db 02h,04h,0Eh,0Ah,0Ah,0Ah,06h,23h      ; 8928  블록 0Dh
        db 01h,17h,08h,0Eh,10h,08h,05h,22h      ; 8930  블록 0Eh
        db 02h,07h,09h,0Bh,14h,27h,06h,23h      ; 8938  블록 0Fh
        db 01h,03h,0Ah,0Ah,0Ah,0Eh,05h,22h      ; 8940  블록 10h
        db 02h,04h,10h,1Eh,08h,0Eh,06h,23h      ; 8948  블록 11h
        db 01h,03h,14h,1Ah,09h,0Bh,25h,22h      ; 8950  블록 12h
        db 02h,04h,0Eh,0Eh,0Ah,0Eh,26h,18h      ; 8958  블록 13h
        db 18h,03h,0Ah,0Ah,0Ah,0Eh,10h,08h      ; 8960  블록 14h
        db 08h,0Ah,0Eh,0Ah,0Ah,0Eh,28h,27h      ; 8968  블록 15h
        db 09h,0Bh,2Ah,0Eh,29h,0Eh,26h,22h      ; 8970  블록 16h
        db 02h,2Ch,2Bh,0Eh,0Eh,0Eh,06h,23h      ; 8978  블록 17h
        db 18h,03h,0Eh,0Eh,0Eh,0Ah,05h,22h      ; 8980  블록 18h
        db 10h,08h,0Eh,0Ah,0Ah,0Ah,06h,23h      ; 8988  블록 19h
        db 14h,09h,0Bh,0Ah,0Eh,0Ah,05h,22h      ; 8990  블록 1Ah
        db 02h,0Dh,0Ah,18h,18h,2Dh,18h,23h      ; 8998  블록 1Bh
        db 01h,03h,0Eh,18h,29h,30h,29h,22h      ; 89A0  블록 1Ch
        db 02h,0Fh,0Ah,0Eh,0Ah,0Eh,06h,23h      ; 89A8  블록 1Dh
        db 01h,15h,0Bh,10h,08h,0Ah,05h,18h      ; 89B0  블록 1Eh
        db 02h,04h,0Ah,14h,27h,11h,21h,1Eh      ; 89B8  블록 1Fh
        db 01h,03h,0Eh,0Eh,0Ah,0Eh,14h,1Ah      ; 89C0  블록 20h
        db 02h,04h,10h,08h,0Eh,0Ah,06h,23h      ; 89C8  블록 21h
        db 01h,03h,14h,09h,0Bh,10h,08h,22h      ; 89D0  블록 22h
        db 02h,04h,0Eh,0Ah,0Eh,14h,27h,23h      ; 89D8  블록 23h
        db 01h,10h,08h,0Eh,0Eh,0Eh,05h,22h      ; 89E0  블록 24h
        db 02h,14h,09h,0Bh,10h,08h,06h,23h      ; 89E8  블록 25h
        db 01h,03h,0Eh,0Eh,14h,27h,05h,22h      ; 89F0  블록 26h
        db 02h,04h,0Eh,0Ah,0Eh,0Eh,06h,23h      ; 89F8  블록 27h
        db 01h,03h,11h,21h,08h,0Eh,05h,22h      ; 8A00  블록 28h
        db 02h,04h,0Ah,14h,09h,0Bh,25h,23h      ; 8A08  블록 29h
        db 01h,2Ah,0Eh,0Ah,0Eh,0Eh,26h,22h      ; 8A10  블록 2Ah
        db 02h,2Bh,0Ah,0Eh,0Eh,0Ah,06h,23h      ; 8A18  블록 2Bh
        db 01h,03h,0Eh,0Ah,11h,21h,1Bh,22h      ; 8A20  블록 2Ch
        db 02h,04h,10h,08h,0Eh,14h,1Ch,23h      ; 8A28  블록 2Dh
        db 01h,03h,14h,09h,0Bh,0Eh,05h,22h      ; 8A30  블록 2Eh
        db 02h,04h,0Eh,0Ah,0Eh,0Ah,06h,23h      ; 8A38  블록 2Fh

; ---- map_blocks_area07   8A40h-8BBFh  (파일 16A40h, 384바이트)
; 구역 7의 맵 블록. 한 줄이 블록 하나 = 가로로 놓인 메타타일 번호 8개(32타일 폭).
map_blocks_area07:
        db 01h,18h,18h,2Bh,2Ah,18h,18h,22h      ; 8A40  블록 00h
        db 02h,04h,0Ah,0Eh,2Bh,29h,06h,23h      ; 8A48  블록 01h
        db 01h,0Fh,0Eh,0Eh,0Eh,0Eh,05h,22h      ; 8A50  블록 02h
        db 02h,15h,0Bh,10h,08h,0Ah,29h,23h      ; 8A58  블록 03h
        db 01h,03h,0Eh,14h,27h,0Eh,06h,22h      ; 8A60  블록 04h
        db 02h,04h,0Ah,0Eh,0Eh,0Eh,06h,23h      ; 8A68  블록 05h
        db 01h,03h,10h,08h,0Eh,0Eh,05h,22h      ; 8A70  블록 06h
        db 02h,04h,14h,27h,0Ah,2Ah,25h,23h      ; 8A78  블록 07h
        db 01h,03h,0Ah,0Ah,0Ah,2Bh,26h,18h      ; 8A80  블록 08h
        db 18h,18h,18h,18h,18h,18h,2Dh,18h      ; 8A88  블록 09h
        db 18h,0Ah,0Eh,0Eh,0Ah,18h,2Eh,08h      ; 8A90  블록 0Ah
        db 10h,08h,0Ah,0Ah,2Ah,18h,14h,27h      ; 8A98  블록 0Bh
        db 14h,09h,0Bh,0Ah,2Bh,01h,18h,22h      ; 8AA0  블록 0Ch
        db 02h,0Dh,0Ah,0Ah,0Ah,02h,01h,18h      ; 8AA8  블록 0Dh
        db 01h,03h,11h,21h,08h,18h,18h,01h      ; 8AB0  블록 0Eh
        db 02h,04h,0Ah,14h,27h,18h,01h,18h      ; 8AB8  블록 0Fh
        db 02h,18h,18h,18h,18h,18h,18h,18h      ; 8AC0  블록 10h
        db 01h,10h,1Eh,1Eh,08h,11h,21h,08h      ; 8AC8  블록 11h
        db 02h,14h,1Ah,1Ah,09h,0Bh,14h,27h      ; 8AD0  블록 12h
        db 18h,18h,18h,18h,18h,18h,18h,18h      ; 8AD8  블록 13h
        db 29h,29h,29h,29h,29h,0Ah,2Ah,22h      ; 8AE0  블록 14h
        db 29h,0Ah,0Ah,0Eh,0Ah,0Ah,2Bh,22h      ; 8AE8  블록 15h
        db 02h,2Ch,0Eh,0Ah,0Ah,0Eh,29h,22h      ; 8AF0  블록 16h
        db 01h,03h,0Ah,0Eh,2Ah,0Ah,06h,23h      ; 8AF8  블록 17h
        db 02h,0Dh,2Ah,0Ah,2Bh,0Ah,05h,22h      ; 8B00  블록 18h
        db 01h,0Dh,2Bh,0Eh,29h,0Ah,25h,23h      ; 8B08  블록 19h
        db 02h,29h,29h,0Ah,0Eh,0Eh,26h,22h      ; 8B10  블록 1Ah
        db 01h,0Eh,0Eh,0Ah,0Ah,0Ah,06h,23h      ; 8B18  블록 1Bh
        db 02h,17h,08h,0Ah,29h,29h,29h,22h      ; 8B20  블록 1Ch
        db 18h,07h,09h,0Bh,0Ah,0Ah,06h,23h      ; 8B28  블록 1Dh
        db 18h,18h,18h,18h,29h,0Eh,29h,22h      ; 8B30  블록 1Eh
        db 10h,08h,0Ah,18h,0Eh,0Ah,0Eh,23h      ; 8B38  블록 1Fh
        db 14h,27h,0Ah,18h,29h,29h,29h,22h      ; 8B40  블록 20h
        db 22h,18h,2Ah,18h,0Eh,0Eh,0Eh,23h      ; 8B48  블록 21h
        db 23h,18h,2Bh,18h,18h,18h,2Ah,22h      ; 8B50  블록 22h
        db 01h,29h,29h,0Ah,0Eh,29h,2Bh,23h      ; 8B58  블록 23h
        db 02h,04h,0Eh,0Eh,0Ah,0Ah,05h,22h      ; 8B60  블록 24h
        db 01h,03h,10h,1Eh,1Eh,08h,06h,23h      ; 8B68  블록 25h
        db 01h,04h,14h,1Ah,1Ah,27h,05h,22h      ; 8B70  블록 26h
        db 01h,03h,0Ah,0Ah,0Ah,0Ah,06h,23h      ; 8B78  블록 27h
        db 01h,04h,11h,21h,08h,0Ah,05h,22h      ; 8B80  블록 28h
        db 02h,18h,18h,0Ch,16h,18h,18h,23h      ; 8B88  블록 29h
        db 01h,22h,01h,0Ch,16h,22h,23h,22h      ; 8B90  블록 2Ah
        db 01h,18h,31h,32h,33h,34h,22h,23h      ; 8B98  블록 2Bh
        db 02h,23h,35h,36h,37h,38h,22h,22h      ; 8BA0  블록 2Ch
        db 01h,18h,39h,3Ah,3Bh,3Ch,18h,23h      ; 8BA8  블록 2Dh
        db 02h,22h,18h,14h,27h,18h,22h,22h      ; 8BB0  블록 2Eh
        db 01h,18h,18h,2Ah,29h,18h,18h,23h      ; 8BB8  블록 2Fh

; ---- map_blocks_area08   8BC0h-8D3Fh  (파일 16BC0h, 384바이트)
; 구역 8의 맵 블록. 한 줄이 블록 하나 = 가로로 놓인 메타타일 번호 8개(32타일 폭).
map_blocks_area08:
        db 01h,04h,0Eh,11h,21h,08h,05h,22h      ; 8BC0  블록 00h
        db 01h,17h,08h,0Eh,14h,27h,06h,23h      ; 8BC8  블록 01h
        db 02h,07h,09h,0Bh,0Eh,0Eh,05h,22h      ; 8BD0  블록 02h
        db 01h,03h,0Eh,0Eh,0Eh,0Eh,06h,23h      ; 8BD8  블록 03h
        db 02h,04h,10h,08h,0Eh,0Eh,05h,22h      ; 8BE0  블록 04h
        db 01h,03h,14h,27h,0Eh,2Ah,25h,23h      ; 8BE8  블록 05h
        db 02h,04h,0Ah,0Ah,0Ah,2Bh,26h,23h      ; 8BF0  블록 06h
        db 01h,17h,08h,0Ah,0Ah,0Ah,06h,23h      ; 8BF8  블록 07h
        db 02h,07h,27h,11h,21h,08h,05h,22h      ; 8C00  블록 08h
        db 18h,03h,0Eh,0Eh,14h,27h,06h,23h      ; 8C08  블록 09h
        db 10h,08h,0Eh,0Eh,0Ah,0Ah,05h,22h      ; 8C10  블록 0Ah
        db 14h,09h,0Bh,0Ah,10h,08h,25h,23h      ; 8C18  블록 0Bh
        db 02h,04h,0Ah,0Eh,0Ch,16h,26h,22h      ; 8C20  블록 0Ch
        db 01h,17h,08h,0Ah,14h,27h,29h,18h      ; 8C28  블록 0Dh
        db 02h,07h,09h,0Bh,0Ah,0Eh,05h,22h      ; 8C30  블록 0Eh
        db 18h,03h,0Ah,11h,21h,08h,06h,23h      ; 8C38  블록 0Fh
        db 18h,18h,18h,18h,14h,27h,05h,22h      ; 8C40  블록 10h
        db 10h,1Eh,08h,18h,0Ah,0Ah,06h,23h      ; 8C48  블록 11h
        db 14h,1Ah,27h,18h,0Ah,10h,1Bh,22h      ; 8C50  블록 12h
        db 01h,18h,2Dh,18h,0Ah,14h,1Ch,23h      ; 8C58  블록 13h
        db 18h,29h,30h,29h,0Ah,0Eh,05h,18h      ; 8C60  블록 14h
        db 01h,03h,0Eh,0Ah,0Eh,0Ah,10h,1Eh      ; 8C68  블록 15h
        db 01h,04h,11h,21h,08h,0Ah,14h,1Ah      ; 8C70  블록 16h
        db 01h,03h,0Eh,14h,27h,0Eh,06h,23h      ; 8C78  블록 17h
        db 02h,18h,18h,18h,18h,18h,18h,18h      ; 8C80  블록 18h
        db 01h,03h,0Ah,0Ah,0Ah,0Eh,10h,1Eh      ; 8C88  블록 19h
        db 02h,04h,10h,1Eh,08h,0Ah,14h,1Ah      ; 8C90  블록 1Ah
        db 01h,03h,14h,1Ah,09h,0Bh,06h,23h      ; 8C98  블록 1Bh
        db 02h,04h,0Eh,0Eh,0Eh,0Eh,05h,22h      ; 8CA0  블록 1Ch
        db 01h,17h,08h,0Ah,0Eh,0Ah,06h,23h      ; 8CA8  블록 1Dh
        db 02h,07h,09h,0Bh,10h,08h,29h,22h      ; 8CB0  블록 1Eh
        db 02h,03h,0Ah,0Ah,14h,27h,25h,23h      ; 8CB8  블록 1Fh
        db 01h,04h,29h,0Ah,29h,29h,26h,22h      ; 8CC0  블록 20h
        db 02h,03h,0Eh,0Ah,0Eh,0Ah,06h,23h      ; 8CC8  블록 21h
        db 02h,04h,10h,1Eh,08h,0Eh,05h,18h      ; 8CD0  블록 22h
        db 02h,03h,0Ch,00h,16h,0Ah,29h,18h      ; 8CD8  블록 23h
        db 02h,04h,14h,1Ah,27h,0Ah,05h,22h      ; 8CE0  블록 24h
        db 02h,03h,0Ah,0Ah,0Ah,0Ah,06h,23h      ; 8CE8  블록 25h
        db 02h,04h,0Ah,11h,21h,08h,05h,22h      ; 8CF0  블록 26h
        db 02h,17h,08h,0Ah,14h,27h,06h,23h      ; 8CF8  블록 27h
        db 02h,07h,09h,0Bh,0Ah,0Ah,05h,22h      ; 8D00  블록 28h
        db 02h,03h,0Ah,0Ah,0Eh,0Ah,06h,23h      ; 8D08  블록 29h
        db 02h,0Dh,18h,18h,18h,18h,29h,18h      ; 8D10  블록 2Ah
        db 01h,03h,0Ah,10h,08h,0Ah,06h,23h      ; 8D18  블록 2Bh
        db 02h,0Fh,0Ah,14h,09h,0Bh,05h,22h      ; 8D20  블록 2Ch
        db 01h,15h,0Bh,0Ah,0Eh,0Eh,06h,23h      ; 8D28  블록 2Dh
        db 02h,04h,0Ah,0Eh,0Eh,29h,29h,22h      ; 8D30  블록 2Eh
        db 01h,03h,0Eh,0Ah,0Ah,0Eh,06h,23h      ; 8D38  블록 2Fh

; ---- map_blocks_area09   8D40h-8EBFh  (파일 16D40h, 384바이트)
; 구역 9의 맵 블록. 한 줄이 블록 하나 = 가로로 놓인 메타타일 번호 8개(32타일 폭).
map_blocks_area09:
        db 05h,03h,00h,00h,00h,01h,02h,04h      ; 8D40  블록 00h
        db 05h,49h,00h,0Eh,00h,00h,28h,04h      ; 8D48  블록 01h
        db 05h,2Ah,38h,01h,37h,00h,4Ah,04h      ; 8D50  블록 02h
        db 05h,49h,00h,00h,00h,37h,02h,04h      ; 8D58  블록 03h
        db 05h,2Ah,37h,00h,0Eh,01h,28h,04h      ; 8D60  블록 04h
        db 05h,49h,01h,00h,00h,37h,4Ah,04h      ; 8D68  블록 05h
        db 05h,49h,00h,0Eh,00h,00h,28h,04h      ; 8D70  블록 06h
        db 05h,49h,00h,00h,00h,38h,4Ah,04h      ; 8D78  블록 07h
        db 05h,2Ah,0Eh,00h,00h,00h,28h,04h      ; 8D80  블록 08h
        db 05h,03h,00h,00h,0Eh,00h,02h,04h      ; 8D88  블록 09h
        db 23h,07h,00h,33h,11h,31h,2Eh,04h      ; 8D90  블록 0Ah
        db 25h,24h,39h,26h,15h,17h,2Ch,04h      ; 8D98  블록 0Bh
        db 27h,26h,3Bh,0Fh,0Fh,0Fh,0Fh,0Dh      ; 8DA0  블록 0Ch
        db 0Fh,0Fh,35h,00h,01h,37h,0Eh,00h      ; 8DA8  블록 0Dh
        db 00h,01h,00h,0Eh,00h,00h,00h,06h      ; 8DB0  블록 0Eh
        db 07h,00h,00h,37h,00h,0Eh,02h,04h      ; 8DB8  블록 0Fh
        db 05h,03h,0Eh,00h,37h,00h,28h,04h      ; 8DC0  블록 10h
        db 05h,2Ah,00h,38h,0Eh,00h,4Ah,04h      ; 8DC8  블록 11h
        db 05h,03h,01h,0Eh,00h,37h,02h,04h      ; 8DD0  블록 12h
        db 05h,49h,00h,37h,37h,38h,4Ah,04h      ; 8DD8  블록 13h
        db 05h,2Ah,00h,0Eh,00h,00h,28h,04h      ; 8DE0  블록 14h
        db 05h,2Ah,00h,00h,37h,00h,02h,04h      ; 8DE8  블록 15h
        db 05h,49h,37h,00h,0Eh,37h,28h,04h      ; 8DF0  블록 16h
        db 05h,03h,38h,00h,37h,37h,02h,04h      ; 8DF8  블록 17h
        db 05h,2Ah,00h,00h,00h,01h,02h,04h      ; 8E00  블록 18h
        db 05h,49h,0Ah,12h,11h,12h,36h,0Dh      ; 8E08  블록 19h
        db 05h,19h,0Bh,1Ch,20h,16h,14h,32h      ; 8E10  블록 1Ah
        db 05h,2Ah,0Fh,0Ch,1Ah,0Bh,15h,0Bh      ; 8E18  블록 1Bh
        db 05h,1Dh,12h,00h,36h,0Fh,1Ah,0Bh      ; 8E20  블록 1Ch
        db 05h,15h,16h,11h,12h,38h,36h,0Fh      ; 8E28  블록 1Dh
        db 0Ch,1Ah,0Bh,15h,16h,12h,11h,11h      ; 8E30  블록 1Eh
        db 32h,36h,0Fh,1Ah,0Bh,1Ch,20h,20h      ; 8E38  블록 1Fh
        db 05h,03h,00h,36h,0Fh,1Ah,0Bh,0Bh      ; 8E40  블록 20h
        db 05h,03h,38h,00h,01h,36h,0Fh,0Fh      ; 8E48  블록 21h
        db 05h,2Ah,00h,37h,00h,00h,0Eh,00h      ; 8E50  블록 22h
        db 05h,03h,00h,37h,0Eh,37h,37h,06h      ; 8E58  블록 23h
        db 05h,2Ah,00h,00h,01h,00h,02h,04h      ; 8E60  블록 24h
        db 05h,03h,0Ah,00h,00h,38h,02h,04h      ; 8E68  블록 25h
        db 05h,2Bh,0Bh,2Ah,00h,00h,02h,04h      ; 8E70  블록 26h
        db 05h,2Bh,0Bh,1Dh,12h,00h,36h,0Dh      ; 8E78  블록 27h
        db 05h,19h,0Bh,15h,16h,11h,31h,31h      ; 8E80  블록 28h
        db 05h,2Ah,0Fh,1Ah,0Bh,15h,17h,1Ch      ; 8E88  블록 29h
        db 05h,03h,00h,36h,0Fh,0Ch,0Fh,0Ch      ; 8E90  블록 2Ah
        db 05h,49h,00h,00h,00h,00h,01h,00h      ; 8E98  블록 2Bh
        db 05h,2Ah,0Eh,00h,00h,38h,00h,06h      ; 8EA0  블록 2Ch
        db 05h,49h,00h,01h,00h,00h,28h,04h      ; 8EA8  블록 2Dh
        db 05h,2Ah,01h,00h,01h,00h,28h,04h      ; 8EB0  블록 2Eh
        db 05h,03h,38h,00h,00h,00h,02h,04h      ; 8EB8  블록 2Fh

; ---- map_blocks_area10   8EC0h-903Fh  (파일 16EC0h, 384바이트)
; 구역 10의 맵 블록. 한 줄이 블록 하나 = 가로로 놓인 메타타일 번호 8개(32타일 폭).
map_blocks_area10:
        db 05h,19h,0Bh,03h,02h,22h,29h,22h      ; 8EC0  블록 00h
        db 05h,19h,0Bh,2Ah,36h,0Fh,1Ah,0Bh      ; 8EC8  블록 01h
        db 05h,2Bh,0Bh,49h,01h,00h,36h,0Fh      ; 8ED0  블록 02h
        db 05h,2Bh,0Bh,2Ah,00h,00h,00h,00h      ; 8ED8  블록 03h
        db 05h,19h,0Bh,03h,01h,0Eh,00h,06h      ; 8EE0  블록 04h
        db 05h,2Bh,0Bh,49h,00h,38h,02h,04h      ; 8EE8  블록 05h
        db 05h,19h,0Bh,49h,00h,01h,4Ah,04h      ; 8EF0  블록 06h
        db 05h,19h,0Bh,2Ah,00h,00h,28h,04h      ; 8EF8  블록 07h
        db 05h,2Bh,0Bh,03h,00h,00h,02h,04h      ; 8F00  블록 08h
        db 05h,2Ah,0Fh,35h,0Eh,00h,28h,22h      ; 8F08  블록 09h
        db 05h,1Dh,31h,12h,01h,00h,36h,0Fh      ; 8F10  블록 0Ah
        db 05h,15h,17h,16h,14h,31h,18h,32h      ; 8F18  블록 0Bh
        db 0Ch,0Fh,1Ah,0Bh,15h,17h,1Ch,0Bh      ; 8F20  블록 0Ch
        db 01h,00h,36h,0Fh,0Fh,0Fh,1Ah,0Bh      ; 8F28  블록 0Dh
        db 07h,00h,00h,00h,00h,00h,02h,0Bh      ; 8F30  블록 0Eh
        db 05h,03h,00h,0Eh,01h,00h,36h,0Fh      ; 8F38  블록 0Fh
        db 05h,2Ah,00h,01h,00h,00h,00h,00h      ; 8F40  블록 10h
        db 05h,49h,00h,37h,00h,00h,01h,06h      ; 8F48  블록 11h
        db 05h,03h,00h,37h,01h,00h,02h,04h      ; 8F50  블록 12h
        db 05h,49h,00h,0Eh,00h,00h,4Ah,04h      ; 8F58  블록 13h
        db 05h,2Ah,00h,00h,37h,37h,28h,04h      ; 8F60  블록 14h
        db 05h,2Ah,01h,00h,01h,00h,28h,04h      ; 8F68  블록 15h
        db 05h,03h,00h,37h,38h,00h,02h,22h      ; 8F70  블록 16h
        db 05h,49h,0Eh,00h,00h,01h,36h,0Fh      ; 8F78  블록 17h
        db 05h,03h,00h,0Eh,01h,00h,00h,00h      ; 8F80  블록 18h
        db 0Ch,35h,00h,00h,00h,00h,00h,06h      ; 8F88  블록 19h
        db 12h,00h,38h,00h,01h,00h,02h,04h      ; 8F90  블록 1Ah
        db 16h,11h,31h,12h,00h,00h,02h,22h      ; 8F98  블록 1Bh
        db 0Bh,15h,17h,16h,11h,12h,36h,0Fh      ; 8FA0  블록 1Ch
        db 0Fh,0Fh,1Ah,2Ch,15h,16h,11h,31h      ; 8FA8  블록 1Dh
        db 12h,00h,00h,0Dh,1Ah,0Bh,15h,17h      ; 8FB0  블록 1Eh
        db 16h,11h,14h,12h,36h,0Fh,0Ch,0Fh      ; 8FB8  블록 1Fh
        db 0Bh,15h,15h,16h,11h,11h,32h,00h      ; 8FC0  블록 20h
        db 0Fh,0Dh,1Ah,0Bh,20h,20h,04h,1Eh      ; 8FC8  블록 21h
        db 00h,00h,36h,1Ah,0Bh,0Bh,04h,08h      ; 8FD0  블록 22h
        db 07h,0Eh,37h,36h,0Fh,1Ah,04h,08h      ; 8FD8  블록 23h
        db 05h,03h,00h,00h,00h,02h,04h,08h      ; 8FE0  블록 24h
        db 24h,03h,00h,0Eh,00h,28h,04h,08h      ; 8FE8  블록 25h
        db 26h,03h,00h,00h,00h,02h,04h,08h      ; 8FF0  블록 26h
        db 0Fh,35h,00h,00h,00h,02h,22h,29h      ; 8FF8  블록 27h
        db 31h,11h,12h,00h,01h,36h,0Fh,0Ch      ; 9000  블록 28h
        db 17h,15h,16h,00h,00h,0Ah,00h,00h      ; 9008  블록 29h
        db 0Fh,1Ah,0Bh,03h,02h,04h,1Eh,1Fh      ; 9010  블록 2Ah
        db 00h,02h,3Dh,3Eh,3Fh,40h,08h,09h      ; 9018  블록 2Bh
        db 07h,02h,41h,42h,43h,44h,08h,09h      ; 9020  블록 2Ch
        db 05h,2Bh,45h,46h,47h,48h,08h,09h      ; 9028  블록 2Dh
        db 05h,19h,0Bh,03h,28h,04h,08h,09h      ; 9030  블록 2Eh
        db 05h,2Bh,0Bh,2Ah,02h,04h,08h,09h      ; 9038  블록 2Fh

; ---- map_blocks_area11   9040h-91BFh  (파일 17040h, 384바이트)
; 구역 11의 맵 블록. 한 줄이 블록 하나 = 가로로 놓인 메타타일 번호 8개(32타일 폭).
map_blocks_area11:
        db 05h,1Dh,31h,12h,00h,00h,28h,04h      ; 9040  블록 00h
        db 05h,15h,17h,16h,30h,00h,2Eh,04h      ; 9048  블록 01h
        db 0Ch,0Fh,1Ah,0Bh,17h,39h,2Ch,04h      ; 9050  블록 02h
        db 00h,00h,36h,0Fh,0Fh,3Ch,1Ah,04h      ; 9058  블록 03h
        db 07h,00h,00h,00h,00h,00h,28h,04h      ; 9060  블록 04h
        db 05h,2Ah,00h,38h,00h,00h,02h,04h      ; 9068  블록 05h
        db 05h,49h,37h,00h,37h,00h,28h,04h      ; 9070  블록 06h
        db 05h,2Ah,00h,0Eh,01h,00h,02h,04h      ; 9078  블록 07h
        db 05h,2Ah,37h,37h,37h,38h,28h,04h      ; 9080  블록 08h
        db 05h,03h,01h,00h,00h,01h,4Ah,04h      ; 9088  블록 09h
        db 0Ch,35h,37h,01h,00h,0Eh,28h,04h      ; 9090  블록 0Ah
        db 32h,01h,00h,00h,00h,0Eh,02h,04h      ; 9098  블록 0Bh
        db 05h,03h,00h,37h,00h,00h,02h,0Bh      ; 90A0  블록 0Ch
        db 05h,1Dh,12h,00h,37h,37h,36h,0Dh      ; 90A8  블록 0Dh
        db 05h,15h,16h,32h,31h,14h,11h,34h      ; 90B0  블록 0Eh
        db 0Ch,1Ah,0Bh,0Bh,17h,15h,15h,04h      ; 90B8  블록 0Fh
        db 00h,36h,0Fh,0Fh,0Fh,0Fh,1Ah,04h      ; 90C0  블록 10h
        db 07h,00h,37h,37h,00h,00h,02h,04h      ; 90C8  블록 11h
        db 05h,03h,00h,37h,00h,37h,02h,04h      ; 90D0  블록 12h
        db 05h,2Ah,38h,00h,0Eh,00h,28h,04h      ; 90D8  블록 13h
        db 05h,03h,01h,00h,00h,37h,4Ah,04h      ; 90E0  블록 14h
        db 05h,2Ah,37h,00h,01h,00h,28h,04h      ; 90E8  블록 15h
        db 05h,03h,00h,37h,00h,0Eh,02h,04h      ; 90F0  블록 16h
        db 0Ch,35h,00h,0Eh,37h,37h,02h,04h      ; 90F8  블록 17h
        db 00h,01h,37h,01h,00h,00h,02h,04h      ; 9100  블록 18h
        db 07h,00h,00h,0Eh,00h,00h,28h,04h      ; 9108  블록 19h
        db 05h,03h,00h,01h,00h,00h,4Ah,04h      ; 9110  블록 1Ah
        db 05h,03h,00h,00h,00h,38h,02h,04h      ; 9118  블록 1Bh
        db 0Ch,35h,00h,00h,0Eh,00h,02h,04h      ; 9120  블록 1Ch
        db 32h,31h,11h,12h,00h,00h,4Ah,22h      ; 9128  블록 1Dh
        db 0Bh,17h,15h,16h,12h,00h,36h,0Fh      ; 9130  블록 1Eh
        db 0Fh,0Fh,1Ah,0Bh,16h,32h,11h,34h      ; 9138  블록 1Fh
        db 00h,00h,36h,1Ah,0Bh,0Bh,15h,04h      ; 9140  블록 20h
        db 07h,00h,00h,36h,0Fh,0Fh,1Ah,04h      ; 9148  블록 21h
        db 05h,03h,0Eh,00h,00h,00h,02h,04h      ; 9150  블록 22h
        db 05h,03h,00h,00h,0Eh,00h,02h,04h      ; 9158  블록 23h
        db 05h,10h,14h,12h,00h,00h,02h,04h      ; 9160  블록 24h
        db 23h,05h,20h,16h,00h,01h,28h,04h      ; 9168  블록 25h
        db 25h,24h,0Bh,0Bh,2Ah,37h,4Ah,04h      ; 9170  블록 26h
        db 27h,26h,39h,0Bh,03h,00h,02h,04h      ; 9178  블록 27h
        db 0Fh,0Fh,3Ah,0Bh,2Ah,01h,28h,04h      ; 9180  블록 28h
        db 11h,11h,2Eh,0Bh,2Ah,00h,28h,04h      ; 9188  블록 29h
        db 15h,15h,0Bh,0Bh,49h,01h,28h,04h      ; 9190  블록 2Ah
        db 05h,1Bh,0Ch,0Fh,35h,00h,28h,04h      ; 9198  블록 2Bh
        db 05h,2Ah,38h,00h,37h,37h,02h,04h      ; 91A0  블록 2Ch
        db 05h,03h,00h,00h,01h,00h,28h,04h      ; 91A8  블록 2Dh
        db 05h,49h,01h,0Eh,37h,00h,4Ah,04h      ; 91B0  블록 2Eh
        db 05h,2Ah,37h,00h,0Eh,00h,28h,04h      ; 91B8  블록 2Fh

; ---- map_blocks_area12   91C0h-933Fh  (파일 171C0h, 384바이트)
; 구역 12의 맵 블록. 한 줄이 블록 하나 = 가로로 놓인 메타타일 번호 8개(32타일 폭).
map_blocks_area12:
        db 4Ah,07h,00h,02h,01h,00h,1Eh,26h      ; 91C0  블록 00h
        db 49h,19h,03h,00h,00h,00h,0Fh,13h      ; 91C8  블록 01h
        db 49h,1Ah,01h,02h,02h,00h,00h,02h      ; 91D0  블록 02h
        db 4Ah,1Ah,02h,01h,00h,01h,04h,22h      ; 91D8  블록 03h
        db 4Ah,1Bh,01h,00h,00h,00h,1Ch,4Ch      ; 91E0  블록 04h
        db 49h,07h,01h,01h,00h,01h,1Dh,4Dh      ; 91E8  블록 05h
        db 49h,07h,02h,00h,01h,02h,1Eh,26h      ; 91F0  블록 06h
        db 4Ah,07h,00h,01h,02h,03h,0Fh,13h      ; 91F8  블록 07h
        db 49h,07h,02h,02h,00h,01h,02h,01h      ; 9200  블록 08h
        db 4Ah,07h,01h,00h,00h,00h,04h,22h      ; 9208  블록 09h
        db 4Ah,07h,00h,02h,00h,01h,06h,4Ch      ; 9210  블록 0Ah
        db 49h,07h,01h,02h,01h,02h,06h,4Bh      ; 9218  블록 0Bh
        db 4Ah,07h,04h,20h,28h,51h,2Ah,3Eh      ; 9220  블록 0Ch
        db 49h,07h,06h,30h,08h,18h,12h,12h      ; 9228  블록 0Dh
        db 4Ah,07h,06h,32h,07h,01h,02h,00h      ; 9230  블록 0Eh
        db 4Ah,19h,06h,24h,2Eh,51h,29h,42h      ; 9238  블록 0Fh
        db 49h,1Ah,0Fh,13h,12h,18h,09h,4Bh      ; 9240  블록 10h
        db 4Ah,1Ah,03h,00h,01h,00h,06h,4Ch      ; 9248  블록 11h
        db 49h,1Bh,00h,01h,00h,02h,06h,4Dh      ; 9250  블록 12h
        db 49h,07h,02h,00h,02h,01h,06h,4Bh      ; 9258  블록 13h
        db 37h,2Fh,2Ch,36h,2Dh,21h,0Ch,4Ch      ; 9260  블록 14h
        db 12h,12h,09h,48h,0Eh,30h,0Bh,4Dh      ; 9268  블록 15h
        db 00h,00h,1Ch,30h,52h,31h,55h,4Dh      ; 9270  블록 16h
        db 23h,05h,1Dh,32h,54h,32h,10h,4Ch      ; 9278  블록 17h
        db 4Ah,19h,1Eh,32h,52h,30h,1Fh,4Dh      ; 9280  블록 18h
        db 49h,1Bh,06h,30h,53h,31h,52h,4Ch      ; 9288  블록 19h
        db 3Bh,2Fh,2Ah,25h,54h,32h,53h,4Dh      ; 9290  블록 1Ah
        db 3Fh,08h,12h,15h,17h,32h,54h,4Ch      ; 9298  블록 1Bh
        db 3Bh,2Fh,50h,51h,2Eh,3Ah,55h,4Bh      ; 92A0  블록 1Ch
        db 3Fh,08h,18h,18h,09h,31h,10h,4Bh      ; 92A8  블록 1Dh
        db 49h,07h,01h,02h,06h,31h,52h,4Dh      ; 92B0  블록 1Eh
        db 49h,07h,02h,00h,06h,32h,54h,4Bh      ; 92B8  블록 1Fh
        db 3Dh,2Fh,56h,2Dh,2Ah,25h,0Bh,4Ch      ; 92C0  블록 20h
        db 49h,08h,57h,13h,12h,12h,17h,4Ch      ; 92C8  블록 21h
        db 49h,19h,00h,01h,00h,02h,1Ch,4Dh      ; 92D0  블록 22h
        db 31h,1Ah,02h,00h,01h,00h,1Dh,4Dh      ; 92D8  블록 23h
        db 4Ah,1Bh,00h,02h,01h,02h,1Dh,4Bh      ; 92E0  블록 24h
        db 31h,19h,02h,00h,02h,00h,1Eh,4Dh      ; 92E8  블록 25h
        db 4Ah,1Bh,01h,02h,00h,01h,1Ch,4Ch      ; 92F0  블록 26h
        db 49h,07h,03h,00h,02h,00h,1Dh,4Dh      ; 92F8  블록 27h
        db 49h,19h,00h,01h,00h,02h,1Eh,4Dh      ; 9300  블록 28h
        db 4Ah,1Ah,02h,00h,02h,01h,1Ch,4Bh      ; 9308  블록 29h
        db 49h,1Bh,01h,02h,00h,02h,1Eh,4Ch      ; 9310  블록 2Ah
        db 49h,07h,02h,00h,01h,00h,1Ch,4Ch      ; 9318  블록 2Bh
        db 48h,07h,00h,02h,00h,02h,1Dh,4Dh      ; 9320  블록 2Ch
        db 49h,19h,01h,00h,02h,01h,1Dh,4Ch      ; 9328  블록 2Dh
        db 4Ah,1Bh,00h,02h,00h,02h,1Dh,4Dh      ; 9330  블록 2Eh
        db 4Ah,07h,02h,00h,01h,00h,06h,4Dh      ; 9338  블록 2Fh

; ---- map_blocks_area13   9340h-94BFh  (파일 17340h, 384바이트)
; 구역 13의 맵 블록. 한 줄이 블록 하나 = 가로로 놓인 메타타일 번호 8개(32타일 폭).
map_blocks_area13:
        db 3Eh,38h,49h,19h,1Ch,4Bh,40h,4Eh      ; 9340  블록 00h
        db 12h,09h,30h,1Ah,1Dh,4Dh,4Eh,4Fh      ; 9348  블록 01h
        db 03h,06h,32h,1Ah,1Eh,4Ch,4Eh,4Eh      ; 9350  블록 02h
        db 23h,0Ch,31h,1Bh,06h,4Bh,4Eh,4Eh      ; 9358  블록 03h
        db 4Ah,0Bh,30h,07h,06h,4Ch,4Eh,40h      ; 9360  블록 04h
        db 49h,0Bh,31h,0Dh,34h,4Eh,4Eh,4Eh      ; 9368  블록 05h
        db 38h,2Eh,3Ah,52h,35h,56h,38h,3Eh      ; 9370  블록 06h
        db 12h,09h,30h,53h,32h,58h,12h,12h      ; 9378  블록 07h
        db 00h,06h,32h,54h,30h,19h,00h,01h      ; 9380  블록 08h
        db 23h,0Ch,32h,55h,32h,1Ah,04h,22h      ; 9388  블록 09h
        db 4Ah,52h,31h,10h,30h,1Bh,1Ch,4Bh      ; 9390  블록 0Ah
        db 49h,53h,31h,10h,31h,07h,1Dh,4Ch      ; 9398  블록 0Bh
        db 27h,54h,30h,1Fh,32h,07h,1Eh,26h      ; 93A0  블록 0Ch
        db 15h,17h,32h,55h,32h,07h,0Fh,13h      ; 93A8  블록 0Dh
        db 01h,06h,31h,10h,30h,07h,01h,02h      ; 93B0  블록 0Eh
        db 44h,2Ah,25h,1Fh,24h,2Fh,2Ch,42h      ; 93B8  블록 0Fh
        db 3Fh,08h,15h,16h,13h,12h,09h,4Ch      ; 93C0  블록 10h
        db 49h,19h,02h,00h,02h,01h,1Ch,4Dh      ; 93C8  블록 11h
        db 4Ah,1Ah,00h,02h,00h,02h,1Dh,4Dh      ; 93D0  블록 12h
        db 49h,1Ah,03h,00h,02h,01h,1Eh,4Ch      ; 93D8  블록 13h
        db 4Ah,1Bh,00h,02h,00h,02h,1Ch,4Bh      ; 93E0  블록 14h
        db 49h,07h,02h,02h,02h,00h,1Dh,4Ch      ; 93E8  블록 15h
        db 49h,19h,00h,01h,00h,02h,1Dh,4Bh      ; 93F0  블록 16h
        db 4Ah,1Bh,02h,00h,02h,00h,1Eh,4Bh      ; 93F8  블록 17h
        db 49h,19h,00h,01h,02h,00h,1Ch,4Dh      ; 9400  블록 18h
        db 4Ah,1Ah,02h,00h,01h,02h,1Eh,4Dh      ; 9408  블록 19h
        db 49h,1Bh,00h,02h,00h,03h,1Ch,4Ch      ; 9410  블록 1Ah
        db 49h,07h,01h,00h,02h,00h,1Dh,4Ch      ; 9418  블록 1Bh
        db 4Ah,07h,00h,01h,00h,02h,1Dh,4Bh      ; 9420  블록 1Ch
        db 49h,07h,02h,00h,02h,01h,1Eh,4Dh      ; 9428  블록 1Dh
        db 3Bh,2Fh,50h,2Dh,51h,29h,2Ah,3Ch      ; 9430  블록 1Eh
        db 49h,08h,18h,12h,18h,12h,09h,4Dh      ; 9438  블록 1Fh
        db 49h,19h,02h,00h,02h,01h,1Ch,4Bh      ; 9440  블록 20h
        db 4Ah,1Bh,00h,01h,00h,02h,1Dh,4Bh      ; 9448  블록 21h
        db 49h,19h,02h,00h,02h,00h,1Eh,4Ch      ; 9450  블록 22h
        db 49h,1Ah,03h,02h,00h,01h,1Ch,4Dh      ; 9458  블록 23h
        db 49h,1Bh,01h,00h,01h,00h,1Dh,4Ch      ; 9460  블록 24h
        db 49h,07h,00h,02h,00h,02h,1Eh,4Dh      ; 9468  블록 25h
        db 4Ah,19h,02h,00h,01h,00h,1Eh,26h      ; 9470  블록 26h
        db 49h,1Bh,00h,02h,00h,02h,0Fh,13h      ; 9478  블록 27h
        db 4Ah,07h,02h,00h,01h,00h,02h,01h      ; 9480  블록 28h
        db 40h,47h,23h,05h,04h,22h,46h,47h      ; 9488  블록 29h
        db 40h,4Eh,49h,07h,1Ch,4Ch,4Eh,4Fh      ; 9490  블록 2Ah
        db 4Eh,4Eh,5Ah,5Bh,5Ch,5Dh,40h,4Eh      ; 9498  블록 2Bh
        db 4Eh,4Eh,5Eh,5Fh,60h,61h,4Eh,4Fh      ; 94A0  블록 2Ch
        db 4Eh,4Eh,62h,63h,64h,65h,4Eh,4Eh      ; 94A8  블록 2Dh
        db 40h,4Eh,49h,19h,06h,4Ch,4Eh,4Eh      ; 94B0  블록 2Eh
        db 4Eh,4Eh,49h,1Bh,06h,4Bh,4Eh,40h      ; 94B8  블록 2Fh

; ---- map_blocks_area14   94C0h-963Fh  (파일 174C0h, 384바이트)
; 구역 14의 맵 블록. 한 줄이 블록 하나 = 가로로 놓인 메타타일 번호 8개(32타일 폭).
map_blocks_area14:
        db 49h,07h,01h,02h,00h,02h,1Ch,4Ch      ; 94C0  블록 00h
        db 4Ah,19h,03h,01h,02h,01h,1Dh,4Dh      ; 94C8  블록 01h
        db 49h,1Ah,00h,02h,00h,02h,1Eh,4Bh      ; 94D0  블록 02h
        db 4Ah,1Ah,02h,01h,02h,00h,1Ch,4Dh      ; 94D8  블록 03h
        db 49h,1Bh,00h,02h,00h,02h,1Dh,4Dh      ; 94E0  블록 04h
        db 4Ah,07h,02h,00h,01h,00h,1Dh,4Ch      ; 94E8  블록 05h
        db 37h,2Fh,51h,2Ch,21h,05h,1Eh,4Dh      ; 94F0  블록 06h
        db 12h,12h,18h,09h,30h,19h,1Ch,4Dh      ; 94F8  블록 07h
        db 03h,01h,02h,06h,32h,1Ah,1Dh,4Bh      ; 9500  블록 08h
        db 45h,2Dh,50h,2Ah,3Ah,1Bh,1Eh,4Ch      ; 9508  블록 09h
        db 3Fh,08h,18h,09h,48h,07h,06h,4Dh      ; 9510  블록 0Ah
        db 4Ah,07h,01h,06h,32h,07h,06h,4Dh      ; 9518  블록 0Bh
        db 37h,2Fh,56h,39h,38h,21h,0Ch,4Bh      ; 9520  블록 0Ch
        db 12h,12h,59h,30h,0Eh,32h,52h,4Ch      ; 9528  블록 0Dh
        db 02h,00h,06h,31h,0Bh,31h,53h,4Bh      ; 9530  블록 0Eh
        db 44h,2Fh,2Ah,37h,2Eh,25h,54h,4Dh      ; 9538  블록 0Fh
        db 49h,08h,12h,12h,12h,12h,17h,4Dh      ; 9540  블록 10h
        db 49h,19h,02h,01h,00h,02h,1Ch,4Ch      ; 9548  블록 11h
        db 49h,1Ah,00h,02h,00h,03h,1Dh,4Dh      ; 9550  블록 12h
        db 4Ah,1Ah,01h,00h,02h,01h,1Eh,4Bh      ; 9558  블록 13h
        db 4Ah,1Bh,00h,02h,00h,02h,06h,26h      ; 9560  블록 14h
        db 49h,07h,02h,00h,02h,00h,0Fh,13h      ; 9568  블록 15h
        db 49h,07h,00h,01h,00h,02h,01h,00h      ; 9570  블록 16h
        db 49h,19h,01h,00h,02h,00h,04h,22h      ; 9578  블록 17h
        db 48h,1Ah,02h,00h,02h,00h,06h,4Bh      ; 9580  블록 18h
        db 49h,1Bh,00h,02h,01h,02h,1Ch,4Ch      ; 9588  블록 19h
        db 4Ah,19h,03h,00h,02h,00h,1Dh,4Dh      ; 9590  블록 1Ah
        db 48h,1Bh,00h,02h,00h,01h,1Dh,4Dh      ; 9598  블록 1Bh
        db 49h,07h,02h,00h,02h,00h,1Eh,4Bh      ; 95A0  블록 1Ch
        db 49h,19h,00h,01h,00h,02h,1Ch,4Ch      ; 95A8  블록 1Dh
        db 49h,1Ah,00h,02h,01h,02h,1Dh,4Dh      ; 95B0  블록 1Eh
        db 4Ah,1Bh,02h,00h,02h,00h,1Eh,4Bh      ; 95B8  블록 1Fh
        db 49h,19h,01h,02h,00h,02h,1Ch,4Ch      ; 95C0  블록 20h
        db 48h,1Bh,02h,00h,02h,03h,1Dh,4Bh      ; 95C8  블록 21h
        db 4Ah,07h,00h,01h,00h,02h,1Dh,4Dh      ; 95D0  블록 22h
        db 49h,19h,02h,00h,02h,00h,1Eh,4Dh      ; 95D8  블록 23h
        db 4Ah,1Bh,01h,02h,00h,02h,06h,4Ch      ; 95E0  블록 24h
        db 49h,07h,02h,00h,02h,01h,1Ch,4Bh      ; 95E8  블록 25h
        db 37h,2Fh,2Dh,21h,05h,02h,1Dh,4Dh      ; 95F0  블록 26h
        db 12h,12h,09h,31h,19h,00h,1Dh,4Dh      ; 95F8  블록 27h
        db 01h,02h,1Ch,32h,1Ah,00h,1Eh,4Ch      ; 9600  블록 28h
        db 23h,05h,1Dh,32h,1Bh,02h,06h,4Bh      ; 9608  블록 29h
        db 4Ah,19h,1Dh,30h,19h,01h,1Ch,4Dh      ; 9610  블록 2Ah
        db 49h,1Ah,1Dh,31h,1Bh,00h,1Dh,4Ch      ; 9618  블록 2Bh
        db 48h,1Ah,1Eh,33h,07h,02h,1Dh,4Dh      ; 9620  블록 2Ch
        db 49h,1Bh,0Fh,14h,11h,01h,1Eh,4Bh      ; 9628  블록 2Dh
        db 4Ah,07h,00h,02h,00h,02h,06h,4Bh      ; 9630  블록 2Eh
        db 49h,07h,02h,01h,02h,00h,06h,4Ch      ; 9638  블록 2Fh

; ---- map_blocks_area15   9640h-97BFh  (파일 17640h, 384바이트)
; 구역 15의 맵 블록. 한 줄이 블록 하나 = 가로로 놓인 메타타일 번호 8개(32타일 폭).
map_blocks_area15:
        db 0Ch,0Ch,0Ch,0Ch,14h,00h,04h,00h      ; 9640  블록 00h
        db 0Fh,19h,0Fh,0Eh,09h,01h,04h,01h      ; 9648  블록 01h
        db 12h,1Bh,19h,0Fh,05h,00h,04h,00h      ; 9650  블록 02h
        db 02h,0Dh,0Fh,0Fh,09h,01h,08h,0Ch      ; 9658  블록 03h
        db 03h,06h,0Eh,19h,05h,00h,10h,11h      ; 9660  블록 04h
        db 02h,0Dh,19h,0Fh,0Ah,0Ch,0Ch,0Ch      ; 9668  블록 05h
        db 03h,1Ch,11h,10h,11h,10h,11h,10h      ; 9670  블록 06h
        db 02h,08h,0Ch,0Ch,0Ch,0Ch,14h,00h      ; 9678  블록 07h
        db 03h,06h,0Eh,0Fh,0Fh,19h,09h,01h      ; 9680  블록 08h
        db 02h,06h,19h,1Ah,10h,11h,10h,00h      ; 9688  블록 09h
        db 03h,0Dh,0Fh,0Ah,0Ch,0Ch,14h,01h      ; 9690  블록 0Ah
        db 02h,06h,0Fh,0Fh,0Fh,0Fh,05h,00h      ; 9698  블록 0Bh
        db 03h,02h,12h,13h,12h,1Bh,05h,01h      ; 96A0  블록 0Ch
        db 02h,17h,16h,16h,16h,18h,05h,00h      ; 96A8  블록 0Dh
        db 03h,06h,0Fh,0Fh,0Fh,0Fh,05h,01h      ; 96B0  블록 0Eh
        db 02h,06h,1Ah,10h,11h,10h,11h,00h      ; 96B8  블록 0Fh
        db 03h,06h,0Ah,0Ch,0Ch,0Ch,0Ch,0Ch      ; 96C0  블록 10h
        db 02h,06h,0Fh,0Fh,0Fh,0Fh,0Fh,0Fh      ; 96C8  블록 11h
        db 03h,13h,12h,13h,10h,11h,10h,11h      ; 96D0  블록 12h
        db 02h,17h,16h,16h,14h,01h,00h,01h      ; 96D8  블록 13h
        db 03h,06h,0Fh,0Eh,05h,00h,01h,00h      ; 96E0  블록 14h
        db 02h,13h,12h,1Bh,05h,01h,2Ch,01h      ; 96E8  블록 15h
        db 03h,17h,16h,07h,0Ah,0Ch,2Eh,00h      ; 96F0  블록 16h
        db 02h,06h,0Fh,19h,0Eh,0Fh,05h,01h      ; 96F8  블록 17h
        db 03h,0Dh,0Eh,0Fh,0Fh,0Fh,05h,00h      ; 9700  블록 18h
        db 02h,06h,0Fh,19h,0Fh,0Eh,09h,01h      ; 9708  블록 19h
        db 03h,06h,19h,0Fh,19h,0Fh,05h,00h      ; 9710  블록 1Ah
        db 02h,06h,0Eh,0Fh,0Fh,19h,09h,01h      ; 9718  블록 1Bh
        db 03h,0Dh,0Fh,0Fh,19h,0Eh,05h,00h      ; 9720  블록 1Ch
        db 02h,06h,0Fh,0Fh,0Fh,0Fh,05h,01h      ; 9728  블록 1Dh
        db 03h,06h,19h,0Fh,0Eh,0Fh,09h,00h      ; 9730  블록 1Eh
        db 02h,06h,0Fh,0Fh,19h,0Eh,05h,01h      ; 9738  블록 1Fh
        db 03h,0Dh,0Fh,0Fh,19h,0Fh,05h,00h      ; 9740  블록 20h
        db 02h,06h,0Fh,0Fh,0Fh,19h,09h,01h      ; 9748  블록 21h
        db 03h,0Dh,0Eh,19h,19h,0Fh,05h,00h      ; 9750  블록 22h
        db 02h,06h,19h,0Fh,0Fh,0Eh,05h,01h      ; 9758  블록 23h
        db 03h,0Dh,0Fh,0Eh,0Fh,19h,09h,00h      ; 9760  블록 24h
        db 02h,06h,0Fh,19h,0Fh,0Fh,05h,01h      ; 9768  블록 25h
        db 03h,06h,0Fh,0Fh,0Fh,0Eh,05h,00h      ; 9770  블록 26h
        db 02h,06h,0Eh,0Fh,19h,0Fh,05h,01h      ; 9778  블록 27h
        db 03h,06h,0Eh,0Fh,19h,0Fh,09h,00h      ; 9780  블록 28h
        db 02h,0Dh,0Fh,19h,0Fh,0Eh,05h,01h      ; 9788  블록 29h
        db 03h,06h,19h,0Eh,0Fh,19h,05h,00h      ; 9790  블록 2Ah
        db 02h,06h,0Fh,0Fh,0Fh,0Fh,05h,01h      ; 9798  블록 2Bh
        db 03h,0Dh,0Eh,0Fh,19h,0Fh,09h,00h      ; 97A0  블록 2Ch
        db 02h,06h,0Fh,0Fh,0Fh,0Fh,09h,01h      ; 97A8  블록 2Dh
        db 03h,0Dh,19h,0Fh,0Eh,19h,05h,00h      ; 97B0  블록 2Eh
        db 02h,12h,13h,12h,13h,12h,1Dh,01h      ; 97B8  블록 2Fh

; ---- map_blocks_area16   97C0h-993Fh  (파일 177C0h, 384바이트)
; 구역 16의 맵 블록. 한 줄이 블록 하나 = 가로로 놓인 메타타일 번호 8개(32타일 폭).
map_blocks_area16:
        db 03h,02h,03h,06h,05h,01h,00h,01h      ; 97C0  블록 00h
        db 02h,17h,16h,07h,15h,0Ch,14h,00h      ; 97C8  블록 01h
        db 03h,0Dh,19h,0Eh,0Fh,0Fh,05h,01h      ; 97D0  블록 02h
        db 16h,18h,0Fh,19h,0Fh,19h,09h,00h      ; 97D8  블록 03h
        db 13h,12h,13h,12h,1Bh,0Fh,05h,01h      ; 97E0  블록 04h
        db 16h,16h,14h,02h,06h,19h,05h,00h      ; 97E8  블록 05h
        db 02h,1Bh,05h,03h,06h,0Eh,05h,01h      ; 97F0  블록 06h
        db 03h,06h,05h,02h,06h,19h,09h,00h      ; 97F8  블록 07h
        db 02h,12h,13h,03h,2Ch,10h,11h,01h      ; 9800  블록 08h
        db 03h,17h,16h,16h,2Dh,0Ch,14h,00h      ; 9808  블록 09h
        db 02h,0Dh,0Fh,19h,0Fh,0Eh,05h,01h      ; 9810  블록 0Ah
        db 03h,06h,0Eh,0Fh,0Fh,19h,05h,00h      ; 9818  블록 0Bh
        db 02h,06h,0Fh,0Fh,0Fh,0Fh,05h,01h      ; 9820  블록 0Ch
        db 03h,06h,0Fh,0Fh,0Fh,0Fh,09h,00h      ; 9828  블록 0Dh
        db 02h,06h,0Fh,0Fh,1Ah,10h,00h,01h      ; 9830  블록 0Eh
        db 03h,13h,12h,13h,1Dh,00h,17h,0Ch      ; 9838  블록 0Fh
        db 16h,16h,14h,03h,04h,01h,06h,0Fh      ; 9840  블록 10h
        db 0Fh,0Fh,09h,02h,04h,00h,1Ch,11h      ; 9848  블록 11h
        db 12h,1Bh,05h,03h,04h,01h,04h,01h      ; 9850  블록 12h
        db 02h,06h,05h,02h,04h,00h,04h,00h      ; 9858  블록 13h
        db 03h,06h,15h,16h,1Fh,0Ch,0Bh,01h      ; 9860  블록 14h
        db 02h,0Dh,0Fh,0Fh,0Fh,0Fh,05h,00h      ; 9868  블록 15h
        db 03h,06h,0Fh,0Fh,0Fh,0Fh,09h,01h      ; 9870  블록 16h
        db 02h,06h,0Fh,0Fh,0Fh,0Eh,09h,00h      ; 9878  블록 17h
        db 03h,0Dh,19h,19h,19h,0Fh,05h,01h      ; 9880  블록 18h
        db 02h,0Dh,0Eh,0Fh,0Fh,19h,05h,00h      ; 9888  블록 19h
        db 03h,06h,19h,0Fh,19h,0Fh,05h,01h      ; 9890  블록 1Ah
        db 02h,06h,0Fh,0Eh,0Fh,0Fh,05h,00h      ; 9898  블록 1Bh
        db 03h,0Dh,19h,19h,0Fh,0Eh,09h,01h      ; 98A0  블록 1Ch
        db 02h,06h,0Eh,0Fh,0Fh,0Fh,05h,00h      ; 98A8  블록 1Dh
        db 03h,0Dh,0Fh,0Fh,0Fh,0Eh,05h,01h      ; 98B0  블록 1Eh
        db 02h,06h,19h,0Fh,19h,19h,09h,00h      ; 98B8  블록 1Fh
        db 03h,06h,0Fh,0Fh,0Fh,0Fh,09h,01h      ; 98C0  블록 20h
        db 02h,06h,0Eh,0Fh,0Fh,0Eh,05h,00h      ; 98C8  블록 21h
        db 03h,0Dh,0Fh,19h,0Fh,0Fh,05h,01h      ; 98D0  블록 22h
        db 02h,06h,19h,0Fh,19h,0Eh,09h,00h      ; 98D8  블록 23h
        db 03h,0Dh,0Eh,19h,0Fh,0Fh,09h,01h      ; 98E0  블록 24h
        db 02h,06h,19h,0Fh,19h,19h,05h,00h      ; 98E8  블록 25h
        db 03h,06h,19h,0Fh,0Eh,0Fh,15h,0Ch      ; 98F0  블록 26h
        db 02h,0Dh,0Fh,0Fh,0Fh,0Fh,0Fh,0Eh      ; 98F8  블록 27h
        db 03h,13h,12h,1Bh,1Ah,10h,11h,10h      ; 9900  블록 28h
        db 03h,02h,03h,06h,05h,01h,00h,01h      ; 9908  블록 29h
        db 02h,03h,02h,06h,05h,00h,01h,00h      ; 9910  블록 2Ah
        db 02h,03h,20h,21h,22h,23h,01h,00h      ; 9918  블록 2Bh
        db 03h,02h,24h,25h,26h,27h,00h,01h      ; 9920  블록 2Ch
        db 02h,03h,28h,29h,2Ah,2Bh,01h,00h      ; 9928  블록 2Dh
        db 03h,02h,03h,06h,05h,01h,00h,01h      ; 9930  블록 2Eh
        db 02h,03h,02h,06h,05h,00h,01h,00h      ; 9938  블록 2Fh

; ---- map_blocks_area17   9940h-9ABFh  (파일 17940h, 384바이트)
; 구역 17의 맵 블록. 한 줄이 블록 하나 = 가로로 놓인 메타타일 번호 8개(32타일 폭).
map_blocks_area17:
        db 03h,0Dh,0Fh,0Fh,19h,0Eh,15h,0Ch      ; 9940  블록 00h
        db 02h,06h,19h,0Fh,0Fh,0Fh,19h,0Fh      ; 9948  블록 01h
        db 03h,06h,19h,0Fh,0Eh,0Fh,1Ah,10h      ; 9950  블록 02h
        db 02h,06h,0Fh,0Fh,0Fh,19h,05h,00h      ; 9958  블록 03h
        db 03h,06h,0Eh,0Fh,19h,0Fh,05h,01h      ; 9960  블록 04h
        db 02h,0Dh,19h,0Fh,0Fh,0Eh,09h,00h      ; 9968  블록 05h
        db 03h,06h,0Eh,19h,0Fh,19h,05h,01h      ; 9970  블록 06h
        db 02h,06h,19h,19h,0Fh,0Fh,09h,00h      ; 9978  블록 07h
        db 03h,06h,19h,0Eh,0Fh,19h,05h,01h      ; 9980  블록 08h
        db 02h,0Dh,0Fh,0Fh,19h,0Fh,05h,00h      ; 9988  블록 09h
        db 03h,06h,0Fh,19h,0Eh,19h,09h,01h      ; 9990  블록 0Ah
        db 02h,0Dh,19h,0Fh,19h,0Eh,05h,00h      ; 9998  블록 0Bh
        db 03h,06h,0Eh,19h,0Fh,0Eh,05h,01h      ; 99A0  블록 0Ch
        db 02h,0Dh,19h,0Fh,19h,0Fh,05h,00h      ; 99A8  블록 0Dh
        db 03h,0Dh,0Fh,0Fh,0Fh,19h,09h,01h      ; 99B0  블록 0Eh
        db 16h,18h,19h,0Eh,19h,0Fh,05h,00h      ; 99B8  블록 0Fh
        db 0Eh,0Fh,0Fh,0Fh,19h,19h,05h,01h      ; 99C0  블록 10h
        db 12h,1Bh,19h,0Fh,19h,0Fh,09h,00h      ; 99C8  블록 11h
        db 02h,0Dh,0Eh,19h,0Fh,19h,05h,01h      ; 99D0  블록 12h
        db 03h,06h,19h,19h,0Eh,0Fh,05h,00h      ; 99D8  블록 13h
        db 02h,06h,19h,0Fh,0Fh,0Fh,09h,01h      ; 99E0  블록 14h
        db 03h,0Dh,0Fh,0Eh,19h,19h,05h,00h      ; 99E8  블록 15h
        db 02h,06h,19h,0Fh,19h,0Fh,09h,01h      ; 99F0  블록 16h
        db 03h,06h,0Eh,19h,0Fh,0Eh,05h,00h      ; 99F8  블록 17h
        db 02h,06h,0Eh,0Fh,0Fh,0Fh,09h,01h      ; 9A00  블록 18h
        db 03h,0Dh,0Fh,0Fh,19h,0Eh,05h,00h      ; 9A08  블록 19h
        db 02h,06h,19h,19h,0Fh,19h,09h,01h      ; 9A10  블록 1Ah
        db 03h,06h,0Fh,0Fh,19h,19h,05h,00h      ; 9A18  블록 1Bh
        db 02h,0Dh,0Eh,0Fh,19h,0Fh,05h,01h      ; 9A20  블록 1Ch
        db 03h,06h,19h,19h,0Fh,19h,05h,00h      ; 9A28  블록 1Dh
        db 02h,0Dh,0Eh,0Fh,19h,0Fh,05h,01h      ; 9A30  블록 1Eh
        db 03h,06h,19h,0Fh,19h,19h,09h,00h      ; 9A38  블록 1Fh
        db 02h,06h,0Eh,0Fh,0Fh,0Fh,05h,01h      ; 9A40  블록 20h
        db 03h,0Dh,19h,19h,0Eh,0Fh,05h,00h      ; 9A48  블록 21h
        db 02h,06h,0Fh,0Eh,0Fh,19h,05h,01h      ; 9A50  블록 22h
        db 03h,0Dh,19h,0Fh,0Eh,19h,09h,00h      ; 9A58  블록 23h
        db 02h,0Dh,0Fh,0Fh,0Fh,0Fh,09h,01h      ; 9A60  블록 24h
        db 03h,13h,12h,1Eh,10h,11h,10h,00h      ; 9A68  블록 25h
        db 16h,14h,02h,04h,00h,17h,14h,01h      ; 9A70  블록 26h
        db 0Fh,05h,03h,04h,01h,06h,05h,00h      ; 9A78  블록 27h
        db 12h,1Dh,02h,04h,00h,06h,05h,01h      ; 9A80  블록 28h
        db 02h,04h,03h,04h,01h,06h,05h,00h      ; 9A88  블록 29h
        db 03h,04h,02h,04h,00h,06h,05h,01h      ; 9A90  블록 2Ah
        db 02h,04h,03h,04h,01h,06h,05h,00h      ; 9A98  블록 2Bh
        db 03h,08h,16h,1Fh,0Ch,18h,05h,02h      ; 9AA0  블록 2Ch
        db 02h,06h,19h,0Fh,0Eh,0Eh,09h,00h      ; 9AA8  블록 2Dh
        db 03h,0Dh,0Eh,0Fh,19h,19h,05h,01h      ; 9AB0  블록 2Eh
        db 02h,0Dh,0Fh,19h,0Fh,19h,05h,00h      ; 9AB8  블록 2Fh

; ---- map_blocks_boss_rooms   9AC0h-9B1Fh  (파일 17AC0h, 96바이트)
; 구역 0의 맵 블록. 한 줄이 블록 하나 = 가로로 놓인 메타타일 번호 8개(32타일 폭).
; 앞 뱅크의 map_blocks_area00에서 이어진다.
map_blocks_boss_rooms:
        db 00h,00h,00h,0Dh,0Eh,00h,00h,00h      ; 9AC0  블록 00h
        db 00h,01h,01h,0Fh,10h,01h,01h,00h      ; 9AC8  블록 01h
        db 00h,04h,04h,04h,04h,04h,0Ah,00h      ; 9AD0  블록 02h
        db 00h,06h,03h,03h,03h,08h,05h,00h      ; 9AD8  블록 03h
        db 00h,08h,03h,03h,03h,03h,0Bh,00h      ; 9AE0  블록 04h
        db 00h,09h,03h,03h,03h,03h,0Bh,00h      ; 9AE8  블록 05h
        db 00h,09h,03h,03h,03h,03h,0Bh,00h      ; 9AF0  블록 06h
        db 00h,09h,03h,03h,03h,03h,05h,00h      ; 9AF8  블록 07h
        db 00h,06h,03h,03h,03h,08h,05h,00h      ; 9B00  블록 08h
        db 00h,02h,02h,09h,0Ch,02h,02h,00h      ; 9B08  블록 09h
        db 00h,0Dh,0Eh,00h,00h,0Dh,0Eh,00h      ; 9B10  블록 0Ah
        db 00h,0Fh,10h,01h,01h,0Fh,10h,00h      ; 9B18  블록 0Bh

; ---- tiles_b11_9B20   9B20h-9C6Fh  (파일 17B20h, 336바이트)
; 8x8 타일 그림, 1bpp, 42개.
; 쓰는 곳: 엔딩 그림 2의 타일 01h부터 42개.
tiles_b11_9B20:
        incbin "../data/bank11/b11_9B20_tiles_1bpp.bin"     ; 9B20

; ---- tiles_b11_9C70   9C70h-9F6Fh  (파일 17C70h, 768바이트)
; 8x8 타일 그림, 2bpp, 48개.
; 쓰는 곳: 엔딩 그림 2의 타일 2Bh부터 48개.
tiles_b11_9C70:
        incbin "../data/bank11/b11_9C70_tiles_2bpp.bin"     ; 9C70

; ---- tiles_b11_9F70   9F70h-9FFFh  (파일 17F70h, 144바이트)
; 8x8 타일 그림, 2bpp, 9개.
; 쓰는 곳: 엔딩 그림 2의 타일 5Bh부터 29개.
tiles_b11_9F70:
        incbin "../data/bank11/b11_9F70_tiles_2bpp.bin"     ; 9F70

; ---- 뱅크 11 끝
