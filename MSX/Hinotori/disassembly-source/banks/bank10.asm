; =============================================================================================
; 불새 봉황편 (火の鳥 鳳凰編, Konami RC747, MSX2) - 뱅크 10
; ROM 파일 14000h-15FFFh, 실행 창 6000h-7FFFh
; 데이터: 맵 메타타일과 구역 0의 블록.
;
; 줄 끝 주석: CPU 주소, 설명. RAM 이름은 ram.inc, BIOS·매퍼 이름은 msx.inc에 있다.
; "(추정)"은 코드만으로 확정하지 못한 해석, "(용도 미확인)"은 쓰임을 찾지 못한 것이다.
; =============================================================================================

        include "msx.inc"
        include "ram.inc"

        org  6000h

; ---- map_metatiles_group0   6000h-67AFh  (파일 14000h, 1968바이트)
; 지역 묶음 0의 메타타일 123개. 하나가 4x4 타일(16바이트, 위에서 아래로 네 줄)이다.
; 읽는 곳: 맵 줄 그리기(59E5h).
map_metatiles_group0:
        db 17h,18h,16h,19h              ; 6000  메타타일 00h
        db 19h,15h,1Ah,15h              ; 6004
        db 15h,1Ah,16h,19h              ; 6008
        db 16h,17h,18h,15h              ; 600C
        db 16h,16h,1Ah,15h              ; 6010  메타타일 01h
        db 17h,18h,16h,17h              ; 6014
        db 15h,16h,15h,18h              ; 6018
        db 1Ah,19h,16h,1Ah              ; 601C
        db 17h,1Ah,16h,15h              ; 6020  메타타일 02h
        db 18h,1Bh,18h,15h              ; 6024
        db 15h,1Ah,16h,19h              ; 6028
        db 16h,15h,1Ah,18h              ; 602C
        db 18h,17h,18h,1Bh              ; 6030  메타타일 03h
        db 1Ah,16h,15h,1Ah              ; 6034
        db 15h,1Ah,1Bh,15h              ; 6038
        db 18h,17h,19h,16h              ; 603C
        db 1Eh,1Ah,15h,16h              ; 6040  메타타일 04h
        db 17h,19h,16h,1Ah              ; 6044
        db 1Fh,17h,15h,16h              ; 6048
        db 19h,1Ah,16h,19h              ; 604C
        db 18h,16h,16h,01h              ; 6050  메타타일 05h
        db 16h,15h,19h,16h              ; 6054
        db 1Ah,19h,1Ah,02h              ; 6058
        db 15h,1Ah,15h,17h              ; 605C
        db 16h,19h,16h,17h              ; 6060  메타타일 06h
        db 15h,18h,15h,1Ah              ; 6064
        db 16h,1Ah,16h,16h              ; 6068
        db 16h,17h,18h,0Dh              ; 606C
        db 15h,17h,16h,19h              ; 6070  메타타일 07h
        db 16h,1Ah,18h,15h              ; 6074
        db 19h,16h,15h,1Ah              ; 6078
        db 2Ah,18h,19h,17h              ; 607C
        db 16h,18h,16h,06h              ; 6080  메타타일 08h
        db 16h,19h,17h,15h              ; 6084
        db 16h,17h,16h,1Ah              ; 6088
        db 18h,16h,18h,17h              ; 608C
        db 23h,16h,18h,19h              ; 6090  메타타일 09h
        db 17h,1Ah,17h,16h              ; 6094
        db 19h,15h,16h,17h              ; 6098
        db 15h,16h,19h,16h              ; 609C
        db 28h,21h,20h,17h              ; 60A0  메타타일 0Ah
        db 29h,22h,1Ah,19h              ; 60A4
        db 23h,21h,21h,16h              ; 60A8
        db 2Ah,03h,16h,17h              ; 60AC
        db 17h,03h,04h,0Bh              ; 60B0  메타타일 0Bh
        db 16h,1Ah,05h,0Ch              ; 60B4
        db 15h,04h,04h,06h              ; 60B8
        db 17h,16h,20h,0Dh              ; 60BC
        db 28h,21h,20h,15h              ; 60C0  메타타일 0Ch
        db 29h,22h,03h,17h              ; 60C4
        db 23h,03h,22h,03h              ; 60C8
        db 2Ah,21h,20h,16h              ; 60CC
        db 16h,03h,04h,0Bh              ; 60D0  메타타일 0Dh
        db 15h,20h,05h,0Ch              ; 60D4
        db 20h,05h,20h,06h              ; 60D8
        db 17h,03h,04h,0Dh              ; 60DC
        db 28h,26h,25h,24h              ; 60E0  메타타일 0Eh
        db 29h,20h,16h,19h              ; 60E4
        db 23h,18h,16h,15h              ; 60E8
        db 2Ah,17h,1Ah,16h              ; 60EC
        db 07h,08h,09h,0Bh              ; 60F0  메타타일 0Fh
        db 15h,19h,03h,0Ch              ; 60F4
        db 18h,16h,17h,06h              ; 60F8
        db 17h,15h,1Ah,0Dh              ; 60FC
        db 28h,26h,25h,24h              ; 6100  메타타일 10h
        db 29h,20h,17h,15h              ; 6104
        db 27h,18h,16h,19h              ; 6108
        db 17h,15h,1Ah,17h              ; 610C
        db 07h,08h,09h,0Bh              ; 6110  메타타일 11h
        db 15h,17h,03h,0Ch              ; 6114
        db 19h,16h,18h,0Ah              ; 6118
        db 17h,1Ah,15h,17h              ; 611C
        db 95h,18h,16h,06h              ; 6120  메타타일 12h
        db 96h,17h,17h,15h              ; 6124
        db 97h,16h,15h,1Ah              ; 6128
        db 83h,15h,18h,17h              ; 612C
        db 17h,15h,16h,18h              ; 6130  메타타일 13h
        db 17h,1Ah,16h,0Eh              ; 6134
        db 19h,15h,0Fh,84h              ; 6138
        db 16h,17h,10h,87h              ; 613C
        db 0ACh,0BCh,0BBh,91h           ; 6140  메타타일 14h
        db 0ADh,0BFh,0BBh,0BBh          ; 6144
        db 0ACh,0BEh,0BBh,0BBh          ; 6148
        db 0ADh,0BDh,0BBh,0BBh          ; 614C
        db 19h,15h,0Eh,86h              ; 6150  메타타일 15h
        db 18h,16h,10h,85h              ; 6154
        db 17h,19h,0Eh,86h              ; 6158
        db 1Ah,17h,10h,85h              ; 615C
        db 16h,19h,0Eh,86h              ; 6160  메타타일 16h
        db 18h,15h,10h,85h              ; 6164
        db 17h,18h,0Fh,86h              ; 6168
        db 19h,15h,11h,87h              ; 616C
        db 16h,19h,0Fh,86h              ; 6170  메타타일 17h
        db 17h,18h,11h,85h              ; 6174
        db 19h,15h,0Fh,86h              ; 6178
        db 15h,1Ah,11h,87h              ; 617C
        db 0A3h,0A2h,94h,8Ah            ; 6180  메타타일 18h
        db 0B1h,0BBh,0B8h,8Bh           ; 6184
        db 0B2h,0BBh,0B9h,8Ah           ; 6188
        db 0B1h,0BBh,0B8h,8Bh           ; 618C
        db 16h,19h,0Fh,86h              ; 6190  메타타일 19h
        db 18h,15h,11h,85h              ; 6194
        db 1Ah,18h,0Eh,86h              ; 6198
        db 15h,1Ah,10h,88h              ; 619C
        db 95h,15h,19h,16h              ; 61A0  메타타일 1Ah
        db 96h,16h,15h,17h              ; 61A4
        db 97h,15h,1Ah,18h              ; 61A8
        db 83h,18h,15h,1Ah              ; 61AC
        db 19h,15h,17h,1Ah              ; 61B0  메타타일 1Bh
        db 2Bh,18h,16h,17h              ; 61B4
        db 0A6h,2Ch,1Ah,18h             ; 61B8
        db 0A9h,2Dh,15h,1Ah             ; 61BC
        db 0A8h,2Ch,18h,17h             ; 61C0  메타타일 1Ch
        db 0A7h,2Dh,15h,1Ah             ; 61C4
        db 0A8h,2Bh,16h,15h             ; 61C8
        db 0A9h,2Dh,17h,19h             ; 61CC
        db 0A8h,2Ch,18h,1Ah             ; 61D0  메타타일 1Dh
        db 0A7h,2Eh,16h,15h             ; 61D4
        db 0A8h,2Bh,15h,19h             ; 61D8
        db 0AAh,2Dh,1Ah,17h             ; 61DC
        db 95h,17h,0Fh,86h              ; 61E0  메타타일 1Eh
        db 96h,1Ah,10h,85h              ; 61E4
        db 97h,15h,0Fh,86h              ; 61E8
        db 83h,16h,11h,87h              ; 61EC
        db 0A7h,98h,1Ch,1Dh             ; 61F0  메타타일 1Fh
        db 1Ah,17h,1Ah,17h              ; 61F4
        db 15h,18h,17h,16h              ; 61F8
        db 17h,17h,15h,19h              ; 61FC
        db 28h,26h,87h,56h              ; 6200  메타타일 20h
        db 29h,20h,0A5h,57h             ; 6204
        db 27h,18h,11h,85h              ; 6208
        db 17h,15h,1Ah,0A5h             ; 620C
        db 55h,0A9h,0ABh,1Dh            ; 6210  메타타일 21h
        db 57h,83h,19h,15h              ; 6214
        db 0A7h,2Eh,15h,1Ah             ; 6218
        db 83h,18h,16h,17h              ; 621C
        db 1Ch,1Dh,1Ch,1Dh              ; 6220  메타타일 22h
        db 16h,19h,15h,17h              ; 6224
        db 17h,15h,16h,15h              ; 6228
        db 18h,1Ah,17h,16h              ; 622C
        db 1Dh,89h,87h,55h              ; 6230  메타타일 23h
        db 15h,19h,0A5h,57h             ; 6234
        db 1Ah,15h,11h,85h              ; 6238
        db 17h,16h,18h,0A5h             ; 623C
        db 0Fh,84h,32h,84h              ; 6240  메타타일 24h
        db 84h,5Dh,33h,58h              ; 6244
        db 55h,56h,55h,56h              ; 6248
        db 57h,58h,57h,58h              ; 624C
        db 89h,85h,0A7h,2Eh             ; 6250  메타타일 25h
        db 16h,19h,15h,17h              ; 6254
        db 17h,15h,16h,15h              ; 6258
        db 18h,1Ah,17h,16h              ; 625C
        db 32h,84h,32h,84h              ; 6260  메타타일 26h
        db 33h,58h,33h,58h              ; 6264
        db 55h,56h,55h,56h              ; 6268
        db 57h,58h,57h,58h              ; 626C
        db 32h,84h,32h,86h              ; 6270  메타타일 27h
        db 33h,58h,33h,58h              ; 6274
        db 55h,56h,55h,56h              ; 6278
        db 57h,58h,57h,58h              ; 627C
        db 0A8h,2Ch,16h,18h             ; 6280  메타타일 28h
        db 0A7h,2Dh,16h,0Eh             ; 6284
        db 97h,15h,0Fh,84h              ; 6288
        db 83h,16h,10h,87h              ; 628C
        db 55h,56h,55h,56h              ; 6290  메타타일 29h
        db 57h,58h,57h,58h              ; 6294
        db 55h,56h,55h,56h              ; 6298
        db 62h,58h,57h,58h              ; 629C
        db 55h,56h,55h,56h              ; 62A0  메타타일 2Ah
        db 57h,58h,57h,58h              ; 62A4
        db 55h,56h,55h,56h              ; 62A8
        db 57h,58h,57h,58h              ; 62AC
        db 55h,56h,55h,56h              ; 62B0  메타타일 2Bh
        db 57h,58h,57h,58h              ; 62B4
        db 55h,56h,55h,56h              ; 62B8
        db 57h,58h,57h,34h              ; 62BC
        db 55h,56h,55h,56h              ; 62C0  메타타일 2Ch
        db 57h,59h,5Ah,58h              ; 62C4
        db 55h,5Bh,5Ch,56h              ; 62C8
        db 57h,58h,57h,58h              ; 62CC
        db 59h,5Ah,55h,56h              ; 62D0  메타타일 2Dh
        db 5Bh,5Ch,57h,58h              ; 62D4
        db 55h,56h,59h,5Ah              ; 62D8
        db 57h,58h,5Bh,5Ch              ; 62DC
        db 5Eh,5Fh,5Eh,5Fh              ; 62E0  메타타일 2Eh
        db 33h,58h,33h,58h              ; 62E4
        db 55h,56h,55h,56h              ; 62E8
        db 57h,58h,57h,58h              ; 62EC
        db 16h,19h,0Eh,86h              ; 62F0  메타타일 2Fh
        db 18h,15h,10h,85h              ; 62F4
        db 0Fh,84h,32h,86h              ; 62F8
        db 10h,87h,33h,58h              ; 62FC
        db 63h,60h,0A6h,2Ch             ; 6300  메타타일 30h
        db 66h,64h,58h,0A6h             ; 6304
        db 67h,65h,56h,55h              ; 6308
        db 69h,68h,69h,57h              ; 630C
        db 0Fh,84h,32h,35h              ; 6310  메타타일 31h
        db 84h,58h,36h,38h              ; 6314
        db 55h,56h,37h,39h              ; 6318
        db 57h,3Bh,3Ah,3Bh              ; 631C
        db 6Ah,55h,56h,55h              ; 6320  메타타일 32h
        db 6Ch,6Bh,58h,57h              ; 6324
        db 6Dh,65h,56h,55h              ; 6328
        db 6Fh,6Eh,69h,57h              ; 632C
        db 55h,56h,55h,3Ch              ; 6330  메타타일 33h
        db 57h,58h,3Dh,3Eh              ; 6334
        db 55h,56h,37h,3Fh              ; 6338
        db 57h,3Bh,40h,41h              ; 633C
        db 63h,60h,0A6h,60h             ; 6340  메타타일 34h
        db 66h,64h,58h,61h              ; 6344
        db 67h,65h,56h,55h              ; 6348
        db 69h,68h,69h,57h              ; 634C
        db 32h,84h,32h,35h              ; 6350  메타타일 35h
        db 33h,58h,36h,38h              ; 6354
        db 55h,56h,37h,39h              ; 6358
        db 57h,3Bh,3Ah,3Bh              ; 635C
        db 6Ah,70h,6Ah,55h              ; 6360  메타타일 36h
        db 72h,71h,6Ch,6Bh              ; 6364
        db 6Dh,73h,67h,65h              ; 6368
        db 6Fh,6Eh,69h,68h              ; 636C
        db 55h,3Ch,42h,3Ch              ; 6370  메타타일 37h
        db 3Dh,3Eh,43h,44h              ; 6374
        db 37h,39h,45h,3Fh              ; 6378
        db 3Ah,3Bh,40h,41h              ; 637C
        db 75h,74h,63h,76h              ; 6380  메타타일 38h
        db 78h,77h,78h,64h              ; 6384
        db 6Dh,7Ah,79h,65h              ; 6388
        db 6Fh,6Eh,7Ch,7Bh              ; 638C
        db 48h,35h,46h,47h              ; 6390  메타타일 39h
        db 36h,4Ah,49h,4Ah              ; 6394
        db 37h,4Bh,4Ch,3Fh              ; 6398
        db 4Dh,4Eh,40h,41h              ; 639C
        db 75h,74h,6Ah,55h              ; 63A0  메타타일 3Ah
        db 78h,77h,78h,6Bh              ; 63A4
        db 6Dh,7Ah,79h,65h              ; 63A8
        db 6Fh,6Eh,7Ch,7Bh              ; 63AC
        db 55h,3Ch,46h,47h              ; 63B0  메타타일 3Bh
        db 3Dh,4Ah,49h,4Ah              ; 63B4
        db 37h,4Bh,4Ch,3Fh              ; 63B8
        db 4Dh,4Eh,40h,41h              ; 63BC
        db 75h,74h,7Eh,7Dh              ; 63C0  메타타일 3Ch
        db 78h,77h,78h,7Fh              ; 63C4
        db 6Dh,7Ah,79h,80h              ; 63C8
        db 6Fh,6Eh,82h,81h              ; 63CC
        db 4Fh,50h,46h,47h              ; 63D0  메타타일 3Dh
        db 51h,4Ah,49h,4Ah              ; 63D4
        db 52h,4Bh,4Ch,3Fh              ; 63D8
        db 53h,54h,40h,41h              ; 63DC
        db 75h,74h,7Eh,7Dh              ; 63E0  메타타일 3Eh
        db 78h,77h,78h,7Fh              ; 63E4
        db 6Dh,7Ah,79h,80h              ; 63E8
        db 6Fh,6Eh,7Ch,7Bh              ; 63EC
        db 4Fh,50h,46h,47h              ; 63F0  메타타일 3Fh
        db 51h,4Ah,49h,4Ah              ; 63F4
        db 52h,4Bh,4Ch,3Fh              ; 63F8
        db 4Dh,4Eh,40h,41h              ; 63FC
        db 99h,0BBh,0BBh,0BBh           ; 6400  메타타일 40h
        db 9Ah,0BBh,0BBh,0BBh           ; 6404
        db 9Bh,0BBh,0BBh,0BBh           ; 6408
        db 9Ch,0BBh,0BBh,0BBh           ; 640C
        db 0ACh,0BCh,0BBh,0BBh          ; 6410  메타타일 41h
        db 0ADh,0BFh,0BBh,0BBh          ; 6414
        db 0ACh,0BEh,0BBh,0BBh          ; 6418
        db 0ADh,0BDh,0BBh,0BBh          ; 641C
        db 0ACh,0BEh,0BBh,0BBh          ; 6420  메타타일 42h
        db 0ADh,0BDh,0BBh,0BBh          ; 6424
        db 0ACh,0BCh,0BBh,0BBh          ; 6428
        db 0ADh,0BFh,0BBh,0BBh          ; 642C
        db 0BBh,0BBh,0B9h,8Ah           ; 6430  메타타일 43h
        db 0BBh,0BBh,0B8h,8Bh           ; 6434
        db 0BBh,0BBh,0B9h,8Ah           ; 6438
        db 0BBh,0BBh,0B8h,8Bh           ; 643C
        db 0BBh,0BBh,0B9h,8Ah           ; 6440  메타타일 44h
        db 0BBh,0BBh,0B8h,8Bh           ; 6444
        db 0BBh,0BBh,0B7h,8Ah           ; 6448
        db 0BBh,0BBh,0BAh,8Bh           ; 644C
        db 0BBh,0BBh,0B7h,8Ah           ; 6450  메타타일 45h
        db 0BBh,0BBh,0BAh,8Bh           ; 6454
        db 0BBh,0BBh,0B9h,8Ah           ; 6458
        db 0BBh,0BBh,0B8h,8Bh           ; 645C
        db 0BBh,0BBh,0B7h,8Ah           ; 6460  메타타일 46h
        db 0BBh,0BBh,0BAh,8Bh           ; 6464
        db 0BBh,0BBh,0B7h,8Ah           ; 6468
        db 0BBh,0BBh,0BAh,8Bh           ; 646C
        db 9Dh,9Eh,9Dh,9Eh              ; 6470  메타타일 47h
        db 0BBh,0BBh,0BBh,0BBh          ; 6474
        db 0BBh,0BBh,0BBh,0BBh          ; 6478
        db 0BBh,0BBh,0BBh,0BBh          ; 647C
        db 0ACh,0AEh,9Dh,9Eh            ; 6480  메타타일 48h
        db 0ADh,0BFh,0BBh,0BBh          ; 6484
        db 0ACh,0BEh,0BBh,0BBh          ; 6488
        db 0ADh,0BDh,0BBh,0BBh          ; 648C
        db 0B3h,0BBh,0B9h,8Ah           ; 6490  메타타일 49h
        db 0BBh,0BBh,0B8h,8Bh           ; 6494
        db 0BBh,0BBh,0B7h,8Ah           ; 6498
        db 0BBh,0BBh,0BAh,8Bh           ; 649C
        db 0BBh,0BBh,0BBh,0BBh          ; 64A0  메타타일 4Ah
        db 0BBh,0BBh,0BBh,0BBh          ; 64A4
        db 0BBh,0BBh,0BBh,0BBh          ; 64A8
        db 0BBh,0BBh,0BBh,0BBh          ; 64AC
        db 9Dh,9Eh,8Ch,8Bh              ; 64B0  메타타일 4Bh
        db 0BBh,0BBh,0BBh,8Fh           ; 64B4
        db 0BBh,0BBh,0BBh,90h           ; 64B8
        db 0BBh,0BBh,0BBh,8Fh           ; 64BC
        db 0ACh,0B6h,0A1h,9Fh           ; 64C0  메타타일 4Ch
        db 0ADh,0BDh,0BBh,0BBh          ; 64C4
        db 0ACh,0BCh,0BBh,0BBh          ; 64C8
        db 0ADh,0BFh,0BBh,0BBh          ; 64CC
        db 0A1h,0A2h,94h,8Ah            ; 64D0  메타타일 4Dh
        db 0BBh,0BBh,0B8h,8Bh           ; 64D4
        db 0BBh,0BBh,0B7h,8Ah           ; 64D8
        db 0BBh,0BBh,0B8h,8Bh           ; 64DC
        db 0ADh,0BFh,0BBh,0BBh          ; 64E0  메타타일 4Eh
        db 0B1h,0BBh,0BBh,0BBh          ; 64E4
        db 0B2h,0BBh,0BBh,0BBh          ; 64E8
        db 0B1h,0BBh,0BBh,0BBh          ; 64EC
        db 0ADh,0BFh,0BBh,8Eh           ; 64F0  메타타일 4Fh
        db 0B1h,0BBh,0BBh,8Fh           ; 64F4
        db 0B2h,0BBh,0BBh,90h           ; 64F8
        db 0B1h,0BBh,0BBh,8Fh           ; 64FC
        db 0ACh,0AEh,8Ch,8Bh            ; 6500  메타타일 50h
        db 0ADh,0BFh,0BBh,8Fh           ; 6504
        db 0ACh,0BEh,0BBh,90h           ; 6508
        db 0ADh,0BDh,0BBh,8Fh           ; 650C
        db 0A3h,0A0h,9Fh,0A2h           ; 6510  메타타일 51h
        db 0B1h,0BBh,0BBh,0BBh          ; 6514
        db 0B2h,0BBh,0BBh,0BBh          ; 6518
        db 0B1h,0BBh,0BBh,0BBh          ; 651C
        db 0B4h,0BBh,0BBh,0BBh          ; 6520  메타타일 52h
        db 0B5h,0BBh,0BBh,0BBh          ; 6524
        db 0B2h,0BBh,0BBh,0BBh          ; 6528
        db 0B1h,0BBh,0BBh,0BBh          ; 652C
        db 0BBh,0BBh,0BBh,92h           ; 6530  메타타일 53h
        db 0BBh,0BBh,0BBh,93h           ; 6534
        db 0BBh,0BBh,0BBh,90h           ; 6538
        db 0BBh,0BBh,0BBh,8Fh           ; 653C
        db 0B0h,0BBh,0BBh,0BBh          ; 6540  메타타일 54h
        db 0B1h,0BBh,0BBh,0BBh          ; 6544
        db 0B2h,0BBh,0BBh,0BBh          ; 6548
        db 0B1h,0BBh,0BBh,0BBh          ; 654C
        db 0BBh,0BBh,0BBh,8Eh           ; 6550  메타타일 55h
        db 0BBh,0BBh,0BBh,8Fh           ; 6554
        db 0BBh,0BBh,0BBh,90h           ; 6558
        db 0BBh,0BBh,0BBh,8Fh           ; 655C
        db 0A0h,9Fh,0A0h,9Fh            ; 6560  메타타일 56h
        db 0BBh,0BBh,0BBh,0BBh          ; 6564
        db 0BBh,0BBh,0BBh,0BBh          ; 6568
        db 0BBh,0BBh,0BBh,0BBh          ; 656C
        db 0A1h,0A2h,0A0h,9Fh           ; 6570  메타타일 57h
        db 0BBh,0BBh,0BBh,0BBh          ; 6574
        db 0BBh,0BBh,0BBh,0BBh          ; 6578
        db 0BBh,0BBh,0BBh,0BBh          ; 657C
        db 0A0h,9Fh,0A1h,0A2h           ; 6580  메타타일 58h
        db 0BBh,0BBh,0BBh,0BBh          ; 6584
        db 0BBh,0BBh,0BBh,0BBh          ; 6588
        db 0BBh,0BBh,0BBh,0BBh          ; 658C
        db 0B3h,0BBh,0BBh,8Eh           ; 6590  메타타일 59h
        db 0BBh,0BBh,0BBh,8Fh           ; 6594
        db 0BBh,0BBh,0BBh,90h           ; 6598
        db 0BBh,0BBh,0BBh,8Fh           ; 659C
        db 0BBh,0BBh,0BBh,91h           ; 65A0  메타타일 5Ah
        db 0BBh,0BBh,0BBh,0BBh          ; 65A4
        db 0BBh,0BBh,0BBh,0BBh          ; 65A8
        db 0BBh,0BBh,0BBh,0BBh          ; 65AC
        db 0B3h,0BBh,0BBh,0BBh          ; 65B0  메타타일 5Bh
        db 0BBh,0BBh,0BBh,0BBh          ; 65B4
        db 0BBh,0BBh,0BBh,0BBh          ; 65B8
        db 0BBh,0BBh,0BBh,0BBh          ; 65BC
        db 0AFh,2Fh,13h,14h             ; 65C0  메타타일 5Ch
        db 0A7h,2Eh,17h,18h             ; 65C4
        db 0A8h,2Bh,15h,19h             ; 65C8
        db 0AAh,2Dh,16h,15h             ; 65CC
        db 31h,30h,12h,8Dh              ; 65D0  메타타일 5Dh
        db 17h,18h,11h,85h              ; 65D4
        db 15h,19h,0Eh,86h              ; 65D8
        db 16h,15h,1Ah,87h              ; 65DC
        db 13h,14h,13h,14h              ; 65E0  메타타일 5Eh
        db 16h,1Ah,17h,19h              ; 65E4
        db 18h,16h,18h,16h              ; 65E8
        db 15h,19h,15h,17h              ; 65EC
        db 31h,30h,31h,30h              ; 65F0  메타타일 5Fh
        db 16h,1Ah,17h,19h              ; 65F4
        db 18h,16h,18h,16h              ; 65F8
        db 15h,19h,15h,17h              ; 65FC
        db 31h,30h,31h,30h              ; 6600  메타타일 60h
        db 19h,15h,18h,16h              ; 6604
        db 1Fh,17h,1Ah,17h              ; 6608
        db 16h,15h,17h,15h              ; 660C
        db 13h,14h,13h,14h              ; 6610  메타타일 61h
        db 15h,18h,16h,19h              ; 6614
        db 16h,1Ah,15h,02h              ; 6618
        db 17h,15h,16h,15h              ; 661C
        db 32h,86h,55h,56h              ; 6620  메타타일 62h
        db 33h,58h,57h,58h              ; 6624
        db 55h,56h,55h,56h              ; 6628
        db 57h,58h,57h,58h              ; 662C
        db 0A8h,2Bh,19h,16h             ; 6630  메타타일 63h
        db 0A7h,2Dh,15h,18h             ; 6634
        db 0A8h,60h,0A6h,2Ch            ; 6638
        db 57h,61h,0A9h,2Dh             ; 663C
        db 55h,56h,0A8h,2Ch             ; 6640  메타타일 64h
        db 57h,58h,57h,0A6h             ; 6644
        db 55h,56h,55h,56h              ; 6648
        db 57h,58h,57h,58h              ; 664C
        db 55h,56h,55h,56h              ; 6650  메타타일 65h
        db 57h,58h,57h,58h              ; 6654
        db 55h,56h,55h,0A9h             ; 6658
        db 57h,58h,57h,83h              ; 665C
        db 89h,85h,0A7h,0ABh            ; 6660  메타타일 66h
        db 16h,19h,15h,17h              ; 6664
        db 17h,15h,16h,15h              ; 6668
        db 18h,1Ah,17h,16h              ; 666C
        db 95h,15h,19h,16h              ; 6670  메타타일 67h
        db 96h,16h,15h,18h              ; 6674
        db 2Ch,15h,1Ah,18h              ; 6678
        db 15h,18h,15h,1Ah              ; 667C
        db 0B3h,0BBh,0B7h,8Ah           ; 6680  메타타일 68h
        db 0BBh,0BBh,0BAh,8Bh           ; 6684
        db 0BBh,0BBh,0B9h,8Ah           ; 6688
        db 0BBh,0BBh,0B8h,8Bh           ; 668C
        db 0ACh,0BEh,0BBh,92h           ; 6690  메타타일 69h
        db 0ADh,0BDh,0BBh,93h           ; 6694
        db 0ACh,0BCh,0BBh,90h           ; 6698
        db 0ADh,0BFh,0BBh,8Fh           ; 669C
        db 0B4h,0BBh,0B9h,8Ah           ; 66A0  메타타일 6Ah
        db 0B5h,0BBh,0B8h,8Bh           ; 66A4
        db 0B2h,0BBh,0B7h,8Ah           ; 66A8
        db 0B1h,0BBh,0BAh,8Bh           ; 66AC
        db 0C1h,0C1h,0C1h,0C1h          ; 66B0  메타타일 6Bh
        db 0C2h,0C2h,0C2h,0C2h          ; 66B4
        db 0C8h,0C3h,0C4h,0CBh          ; 66B8
        db 0C9h,0C5h,0C5h,0CCh          ; 66BC
        db 0CAh,0C6h,0C7h,0C0h          ; 66C0  메타타일 6Ch
        db 0A7h,2Eh,15h,1Bh             ; 66C4
        db 97h,18h,17h,15h              ; 66C8
        db 83h,15h,1Ah,17h              ; 66CC
        db 0CAh,0C6h,0C7h,0C0h          ; 66D0  메타타일 6Dh
        db 15h,18h,16h,19h              ; 66D4
        db 16h,1Ah,15h,1Bh              ; 66D8
        db 17h,15h,16h,15h              ; 66DC
        db 0CAh,0C6h,0C7h,0C0h          ; 66E0  메타타일 6Eh
        db 0A7h,2Eh,10h,85h             ; 66E4
        db 97h,1Ah,0Fh,84h              ; 66E8
        db 83h,17h,10h,88h              ; 66EC
        db 55h,56h,0ECh,0DAh            ; 66F0  메타타일 6Fh
        db 57h,59h,0EDh,0DBh            ; 66F4
        db 55h,5Bh,0F4h,0DEh            ; 66F8
        db 57h,58h,57h,0E0h             ; 66FC
        db 0DAh,0CEh,0CEh,0CEh          ; 6700  메타타일 70h
        db 0DBh,0D1h,0CFh,0D0h          ; 6704
        db 0DFh,0E9h,0D4h,0D2h          ; 6708
        db 0E1h,0D1h,0D5h,00h           ; 670C
        db 0CEh,0CEh,0CEh,0DAh          ; 6710  메타타일 71h
        db 0CFh,0D1h,0CFh,0DCh          ; 6714
        db 0D2h,0D7h,0E9h,0DEh          ; 6718
        db 00h,0D8h,0D1h,0E6h           ; 671C
        db 0DAh,0EEh,55h,56h            ; 6720  메타타일 72h
        db 0DBh,0EFh,57h,58h            ; 6724
        db 0DFh,0F5h,59h,5Ah            ; 6728
        db 0E1h,58h,5Bh,5Ch             ; 672C
        db 59h,5Ah,55h,0E2h             ; 6730  메타타일 73h
        db 5Bh,5Ch,57h,0E3h             ; 6734
        db 55h,56h,59h,0E4h             ; 6738
        db 57h,58h,57h,0E5h             ; 673C
        db 0E1h,0EAh,0D6h,0D3h          ; 6740  메타타일 74h
        db 0E1h,16h,15h,16h             ; 6744
        db 0E1h,15h,1Ah,18h             ; 6748
        db 0E1h,18h,15h,1Ah             ; 674C
        db 0D3h,0D9h,0EBh,0E5h          ; 6750  메타타일 75h
        db 18h,15h,10h,0E3h             ; 6754
        db 17h,18h,0Fh,0E4h             ; 6758
        db 19h,15h,11h,0E5h             ; 675C
        db 0E1h,56h,55h,56h             ; 6760  메타타일 76h
        db 0E1h,58h,57h,58h             ; 6764
        db 0E1h,56h,55h,56h             ; 6768
        db 0E1h,58h,57h,34h             ; 676C
        db 55h,56h,55h,0E7h             ; 6770  메타타일 77h
        db 57h,58h,5Bh,0F0h             ; 6774
        db 55h,56h,55h,56h              ; 6778
        db 62h,58h,57h,58h              ; 677C
        db 0E8h,2Ch,18h,17h             ; 6780  메타타일 78h
        db 0F1h,2Dh,15h,1Ah             ; 6784
        db 0A8h,2Ch,16h,15h             ; 6788
        db 0A9h,2Eh,17h,19h             ; 678C
        db 16h,19h,0Eh,0E7h             ; 6790  메타타일 79h
        db 18h,15h,11h,0F2h             ; 6794
        db 17h,18h,0Fh,86h              ; 6798
        db 1Ah,15h,11h,87h              ; 679C
        db 0E8h,56h,55h,3Ch             ; 67A0  메타타일 7Ah
        db 0F3h,58h,3Dh,3Eh             ; 67A4
        db 55h,56h,37h,3Fh              ; 67A8
        db 57h,3Bh,40h,41h              ; 67AC

; ---- map_metatiles_group1   67B0h-6CDFh  (파일 147B0h, 1328바이트)
; 지역 묶음 1의 메타타일 83개. 하나가 4x4 타일(16바이트, 위에서 아래로 네 줄)이다.
; 읽는 곳: 맵 줄 그리기(59E5h).
map_metatiles_group1:
        db 50h,51h,52h,6Fh              ; 67B0  메타타일 00h
        db 53h,54h,55h,70h              ; 67B4
        db 56h,57h,58h,71h              ; 67B8
        db 59h,5Ah,5Bh,72h              ; 67BC
        db 67h,68h,69h,0B6h             ; 67C0  메타타일 01h
        db 53h,54h,55h,70h              ; 67C4
        db 56h,57h,58h,71h              ; 67C8
        db 59h,5Ah,5Bh,72h              ; 67CC
        db 2Fh,45h,32h,33h              ; 67D0  메타타일 02h
        db 0Bh,0Ch,0Ah,33h              ; 67D4
        db 46h,0Dh,03h,3Ah              ; 67D8
        db 45h,46h,42h,43h              ; 67DC
        db 77h,0A2h,0A1h,0A0h           ; 67E0  메타타일 03h
        db 78h,0A5h,0A4h,0A3h           ; 67E4
        db 79h,0A8h,0A7h,0A6h           ; 67E8
        db 7Ah,0ABh,0AAh,0A9h           ; 67EC
        db 5Ch,5Dh,5Eh,73h              ; 67F0  메타타일 04h
        db 60h,61h,0BAh,74h             ; 67F4
        db 62h,63h,0BBh,75h             ; 67F8
        db 64h,65h,0BCh,76h             ; 67FC
        db 67h,68h,69h,0B6h             ; 6800  메타타일 05h
        db 60h,61h,0BAh,74h             ; 6804
        db 62h,63h,0BBh,75h             ; 6808
        db 64h,65h,0BCh,76h             ; 680C
        db 2Fh,2Fh,35h,36h              ; 6810  메타타일 06h
        db 2Fh,45h,3Dh,3Eh              ; 6814
        db 45h,37h,38h,39h              ; 6818
        db 2Fh,3Fh,40h,41h              ; 681C
        db 7Bh,0AEh,0ADh,0ACh           ; 6820  메타타일 07h
        db 7Ch,6Ah,0B1h,0B0h            ; 6824
        db 7Dh,6Bh,0B3h,0B2h            ; 6828
        db 7Eh,6Ch,0B5h,0B4h            ; 682C
        db 2Fh,45h,2Fh,2Fh              ; 6830  메타타일 08h
        db 0Bh,0Ch,0Ah,31h              ; 6834
        db 46h,0Dh,03h,3Ah              ; 6838
        db 45h,46h,42h,43h              ; 683C
        db 66h,0B9h,0B8h,0B7h           ; 6840  메타타일 09h
        db 78h,0A5h,0A4h,0A3h           ; 6844
        db 79h,0A8h,0A7h,0A6h           ; 6848
        db 7Ah,0ABh,0AAh,0A9h           ; 684C
        db 2Fh,2Fh,35h,36h              ; 6850  메타타일 0Ah
        db 45h,35h,3Dh,3Eh              ; 6854
        db 2Fh,3Dh,1Eh,1Fh              ; 6858
        db 37h,38h,20h,93h              ; 685C
        db 7Bh,0AEh,0ADh,0ACh           ; 6860  메타타일 0Bh
        db 7Ch,6Ah,0B1h,0B0h            ; 6864
        db 7Fh,6Bh,0B3h,0B2h            ; 6868
        db 80h,6Ch,0B5h,0B4h            ; 686C
        db 2Fh,2Fh,2Fh,2Fh              ; 6870  메타타일 0Ch
        db 2Fh,45h,3Dh,31h              ; 6874
        db 45h,37h,38h,39h              ; 6878
        db 2Fh,3Fh,40h,41h              ; 687C
        db 66h,0B9h,0B8h,0B7h           ; 6880  메타타일 0Dh
        db 7Ch,6Ah,0B1h,0B0h            ; 6884
        db 7Dh,6Bh,0B3h,0B2h            ; 6888
        db 7Eh,6Ch,0B5h,0B4h            ; 688C
        db 3Fh,40h,21h,94h              ; 6890  메타타일 0Eh
        db 2Fh,30h,22h,23h              ; 6894
        db 46h,0Dh,03h,3Ah              ; 6898
        db 45h,46h,42h,43h              ; 689C
        db 81h,0A2h,0A1h,0A0h           ; 68A0  메타타일 0Fh
        db 82h,0A5h,0A4h,0A3h           ; 68A4
        db 79h,0A8h,0A7h,0A6h           ; 68A8
        db 7Ah,0ABh,0AAh,0A9h           ; 68AC
        db 8Ah,0B8h,0B7h,8Bh            ; 68B0  메타타일 10h
        db 0A5h,0A4h,0A3h,0BAh          ; 68B4
        db 0A8h,0A7h,0A6h,0BBh          ; 68B8
        db 83h,84h,85h,86h              ; 68BC
        db 2Fh,45h,2Fh,66h              ; 68C0  메타타일 11h
        db 0Ch,0Ah,31h,78h              ; 68C4
        db 0Dh,03h,3Ah,79h              ; 68C8
        db 46h,42h,43h,7Ah              ; 68CC
        db 0B9h,0B8h,0B7h,69h           ; 68D0  메타타일 12h
        db 0A5h,0A4h,0A3h,0BAh          ; 68D4
        db 0A8h,0A7h,0A6h,0BBh          ; 68D8
        db 0ABh,0AAh,0A9h,0BCh          ; 68DC
        db 0B6h,0Ch,4Fh,45h             ; 68E0  메타타일 13h
        db 74h,0Dh,0Eh,44h              ; 68E4
        db 75h,46h,4Eh,2Fh              ; 68E8
        db 76h,45h,0Bh,0Ch              ; 68EC
        db 8Ah,0B8h,0B7h,8Bh            ; 68F0  메타타일 14h
        db 0A5h,0A4h,0A3h,0BAh          ; 68F4
        db 0A8h,0A7h,0A6h,0BBh          ; 68F8
        db 87h,88h,89h,86h              ; 68FC
        db 2Fh,45h,2Fh,66h              ; 6900  메타타일 15h
        db 45h,3Dh,31h,7Ch              ; 6904
        db 37h,38h,39h,7Dh              ; 6908
        db 3Fh,40h,41h,7Eh              ; 690C
        db 0B9h,0B8h,0B7h,69h           ; 6910  메타타일 16h
        db 6Ah,0B1h,0B0h,55h            ; 6914
        db 6Bh,0B3h,0B2h,58h            ; 6918
        db 6Ch,0B5h,0B4h,5Bh            ; 691C
        db 0B6h,2Fh,2Fh,2Fh             ; 6920  메타타일 17h
        db 70h,45h,0Bh,0Ch              ; 6924
        db 71h,46h,4Eh,2Fh              ; 6928
        db 72h,2Fh,2Fh,2Fh              ; 692C
        db 8Ah,0B8h,0B7h,8Bh            ; 6930  메타타일 18h
        db 6Ah,0B1h,0B0h,55h            ; 6934
        db 6Bh,0B3h,0B2h,58h            ; 6938
        db 83h,84h,85h,86h              ; 693C
        db 45h,32h,33h,77h              ; 6940  메타타일 19h
        db 0Ch,0Ah,33h,78h              ; 6944
        db 0Dh,03h,3Ah,79h              ; 6948
        db 46h,42h,43h,7Ah              ; 694C
        db 0A2h,0A1h,0A0h,5Eh           ; 6950  메타타일 1Ah
        db 0A5h,0A4h,0A3h,0BAh          ; 6954
        db 0A8h,0A7h,0A6h,0BBh          ; 6958
        db 0ABh,0AAh,0A9h,0BCh          ; 695C
        db 73h,45h,0Bh,0Ch              ; 6960  메타타일 1Bh
        db 74h,0Ch,4Fh,45h              ; 6964
        db 75h,0Dh,0Eh,44h              ; 6968
        db 76h,46h,4Eh,2Fh              ; 696C
        db 02h,34h,34h,04h              ; 6970  메타타일 1Ch
        db 3Bh,3Ch,05h,0Ch              ; 6974
        db 45h,46h,4Eh,2Fh              ; 6978
        db 2Fh,2Fh,2Fh,2Fh              ; 697C
        db 45h,35h,36h,7Bh              ; 6980  메타타일 1Dh
        db 2Fh,3Dh,3Eh,7Ch              ; 6984
        db 37h,38h,39h,7Dh              ; 6988
        db 3Fh,40h,41h,7Eh              ; 698C
        db 0AEh,0ADh,0ACh,52h           ; 6990  메타타일 1Eh
        db 6Ah,0B1h,0B0h,55h            ; 6994
        db 6Bh,0B3h,0B2h,58h            ; 6998
        db 6Ch,0B5h,0B4h,5Bh            ; 699C
        db 6Fh,2Fh,2Fh,2Fh              ; 69A0  메타타일 1Fh
        db 70h,47h,48h,49h              ; 69A4
        db 71h,4Bh,4Ch,4Dh              ; 69A8
        db 72h,2Fh,2Fh,2Fh              ; 69AC
        db 67h,68h,69h,0B6h             ; 69B0  메타타일 20h
        db 53h,54h,55h,70h              ; 69B4
        db 56h,57h,58h,71h              ; 69B8
        db 83h,84h,5Bh,72h              ; 69BC
        db 0A2h,0A1h,0A0h,5Eh           ; 69C0  메타타일 21h
        db 0A5h,0A4h,0A3h,0BAh          ; 69C4
        db 0A8h,0A7h,0A6h,0BBh          ; 69C8
        db 83h,84h,85h,86h              ; 69CC
        db 02h,34h,34h,34h              ; 69D0  메타타일 22h
        db 3Bh,3Ch,3Bh,3Ch              ; 69D4
        db 0Bh,0Ch,4Fh,45h              ; 69D8
        db 46h,0Dh,0Eh,44h              ; 69DC
        db 06h,07h,08h,34h              ; 69E0  메타타일 23h
        db 3Bh,3Ch,3Bh,3Ch              ; 69E4
        db 2Fh,47h,48h,49h              ; 69E8
        db 4Ah,4Bh,4Ch,4Dh              ; 69EC
        db 2Fh,45h,30h,3Ah              ; 69F0  메타타일 24h
        db 0Bh,0Ch,4Fh,30h              ; 69F4
        db 46h,0Dh,0Eh,2Fh              ; 69F8
        db 45h,46h,4Eh,2Fh              ; 69FC
        db 02h,34h,34h,34h              ; 6A00  메타타일 25h
        db 3Bh,3Ch,3Bh,05h              ; 6A04
        db 2Fh,47h,2Fh,4Dh              ; 6A08
        db 48h,49h,47h,2Fh              ; 6A0C
        db 09h,0Ch,4Fh,45h              ; 6A10  메타타일 26h
        db 46h,0Dh,0Eh,44h              ; 6A14
        db 45h,46h,4Eh,2Fh              ; 6A18
        db 2Fh,45h,0Bh,0Ch              ; 6A1C
        db 2Fh,48h,49h,2Fh              ; 6A20  메타타일 27h
        db 47h,2Fh,2Fh,4Ah              ; 6A24
        db 2Fh,47h,4Dh,2Fh              ; 6A28
        db 47h,4Ah,2Fh,2Fh              ; 6A2C
        db 45h,35h,36h,7Bh              ; 6A30  메타타일 28h
        db 2Fh,3Dh,3Eh,7Ch              ; 6A34
        db 2Fh,30h,3Ah,7Dh              ; 6A38
        db 45h,42h,43h,7Eh              ; 6A3C
        db 0AEh,0ADh,0ACh,52h           ; 6A40  메타타일 29h
        db 6Ah,0B1h,0B0h,55h            ; 6A44
        db 6Bh,0B3h,0B2h,58h            ; 6A48
        db 83h,84h,85h,86h              ; 6A4C
        db 5Ch,5Dh,5Eh,73h              ; 6A50  메타타일 2Ah
        db 60h,61h,0BAh,74h             ; 6A54
        db 62h,63h,0B2h,58h             ; 6A58
        db 64h,65h,0B4h,5Bh             ; 6A5C
        db 2Fh,2Fh,2Fh,2Fh              ; 6A60  메타타일 2Bh
        db 2Fh,45h,0Bh,0Ch              ; 6A64
        db 8Dh,1Ch,4Eh,2Fh              ; 6A68
        db 55h,8Eh,2Fh,2Fh              ; 6A6C
        db 0BEh,0BDh,0BEh,0BDh          ; 6A70  메타타일 2Ch
        db 38h,38h,28h,0AFh             ; 6A74
        db 30h,40h,38h,39h              ; 6A78
        db 2Fh,30h,40h,41h              ; 6A7C
        db 0AEh,0ADh,0ADh,0ACh          ; 6A80  메타타일 2Dh
        db 6Ah,0B1h,0B1h,0B0h           ; 6A84
        db 7Dh,6Bh,0B3h,0B2h            ; 6A88
        db 7Eh,6Ch,0B5h,0B4h            ; 6A8C
        db 2Fh,2Fh,2Fh,2Fh              ; 6A90  메타타일 2Eh
        db 2Fh,47h,48h,49h              ; 6A94
        db 4Ah,4Bh,4Ch,4Dh              ; 6A98
        db 2Fh,2Fh,2Fh,2Fh              ; 6A9C
        db 0A2h,0A1h,0B7h,8Bh           ; 6AA0  메타타일 2Fh
        db 0A5h,0A4h,0A3h,0BAh          ; 6AA4
        db 0A8h,0A7h,0A6h,0BBh          ; 6AA8
        db 0ABh,0AAh,0A9h,0BCh          ; 6AAC
        db 8Ah,8Ch,0A0h,5Eh             ; 6AB0  메타타일 30h
        db 0A5h,0A4h,0A3h,0BAh          ; 6AB4
        db 0A8h,0A7h,0A6h,0BBh          ; 6AB8
        db 83h,84h,85h,86h              ; 6ABC
        db 45h,35h,36h,7Bh              ; 6AC0  메타타일 31h
        db 2Fh,3Dh,1Dh,7Ch              ; 6AC4
        db 37h,38h,90h,8Fh              ; 6AC8
        db 3Fh,40h,92h,91h              ; 6ACC
        db 2Fh,2Fh,2Fh,2Fh              ; 6AD0  메타타일 32h
        db 2Fh,2Fh,2Fh,2Fh              ; 6AD4
        db 2Fh,2Fh,2Fh,2Fh              ; 6AD8
        db 2Fh,2Fh,2Fh,2Fh              ; 6ADC
        db 77h,0A2h,0A1h,0A0h           ; 6AE0  메타타일 33h
        db 78h,0A5h,0A4h,0A3h           ; 6AE4
        db 79h,0A8h,0A7h,0A6h           ; 6AE8
        db 7Ah,0ABh,85h,86h             ; 6AEC
        db 8Ah,0B8h,0B7h,8Bh            ; 6AF0  메타타일 34h
        db 0A5h,0A4h,0A3h,0BAh          ; 6AF4
        db 0A8h,0A7h,0A6h,0BBh          ; 6AF8
        db 0ABh,0AAh,0A9h,0BCh          ; 6AFC
        db 8Ah,8Ch,0A0h,5Eh             ; 6B00  메타타일 35h
        db 0A5h,0A4h,0A3h,0BAh          ; 6B04
        db 0A8h,0A7h,0A6h,0BBh          ; 6B08
        db 0ABh,0AAh,0A9h,0BCh          ; 6B0C
        db 48h,49h,35h,36h              ; 6B10  메타타일 36h
        db 2Fh,2Fh,3Dh,3Eh              ; 6B14
        db 47h,4Dh,30h,3Ah              ; 6B18
        db 4Ah,2Fh,42h,43h              ; 6B1C
        db 7Bh,0AEh,0ADh,0ACh           ; 6B20  메타타일 37h
        db 7Ch,6Ah,0B1h,0B0h            ; 6B24
        db 7Dh,6Bh,0B3h,0B2h            ; 6B28
        db 7Eh,6Ch,85h,86h              ; 6B2C
        db 5Ch,5Dh,62h,63h              ; 6B30  메타타일 38h
        db 60h,61h,64h,65h              ; 6B34
        db 62h,63h,0BBh,75h             ; 6B38
        db 64h,65h,0BCh,76h             ; 6B3C
        db 6Dh,6Eh,6Dh,6Eh              ; 6B40  메타타일 39h
        db 5Fh,01h,3Bh,3Ch              ; 6B44
        db 3Bh,1Bh,4Fh,45h              ; 6B48
        db 46h,0Dh,0Eh,44h              ; 6B4C
        db 2Fh,2Fh,2Fh,2Fh              ; 6B50  메타타일 3Ah
        db 2Fh,2Fh,2Fh,2Fh              ; 6B54
        db 0Bh,0Ch,4Fh,45h              ; 6B58
        db 46h,0Dh,0Eh,44h              ; 6B5C
        db 50h,51h,52h,6Fh              ; 6B60  메타타일 3Bh
        db 53h,54h,55h,70h              ; 6B64
        db 56h,57h,58h,71h              ; 6B68
        db 83h,84h,5Bh,72h              ; 6B6C
        db 2Fh,45h,0Bh,0Ch              ; 6B70  메타타일 3Ch
        db 0Bh,0Ch,4Fh,45h              ; 6B74
        db 46h,0Dh,0Eh,44h              ; 6B78
        db 45h,46h,4Eh,2Fh              ; 6B7C
        db 0Bh,0Ch,4Fh,45h              ; 6B80  메타타일 3Dh
        db 46h,0Dh,0Eh,44h              ; 6B84
        db 45h,46h,4Eh,2Fh              ; 6B88
        db 2Fh,45h,0Bh,0Ch              ; 6B8C
        db 2Fh,2Fh,2Fh,2Fh              ; 6B90  메타타일 3Eh
        db 2Fh,45h,0Bh,0Ch              ; 6B94
        db 45h,46h,4Eh,2Fh              ; 6B98
        db 2Fh,2Fh,2Fh,2Fh              ; 6B9C
        db 5Ch,5Dh,5Eh,73h              ; 6BA0  메타타일 3Fh
        db 60h,61h,0BAh,74h             ; 6BA4
        db 62h,63h,0BBh,75h             ; 6BA8
        db 83h,84h,0BCh,76h             ; 6BAC
        db 2Fh,45h,0Bh,0Ch              ; 6BB0  메타타일 40h
        db 0Fh,10h,11h,2Fh              ; 6BB4
        db 16h,17h,18h,44h              ; 6BB8
        db 45h,46h,4Eh,2Fh              ; 6BBC
        db 45h,46h,4Eh,2Fh              ; 6BC0  메타타일 41h
        db 44h,12h,13h,1Ah              ; 6BC4
        db 2Fh,19h,1Ah,2Fh              ; 6BC8
        db 2Fh,45h,0Bh,0Ch              ; 6BCC
        db 47h,2Fh,1Ah,2Fh              ; 6BD0  메타타일 42h
        db 2Fh,13h,1Ah,14h              ; 6BD4
        db 15h,14h,2Fh,47h              ; 6BD8
        db 4Ah,47h,48h,49h              ; 6BDC
        db 45h,2Fh,47h,49h              ; 6BE0  메타타일 43h
        db 2Fh,13h,2Fh,4Dh              ; 6BE4
        db 47h,14h,15h,45h              ; 6BE8
        db 45h,46h,4Eh,2Fh              ; 6BEC
        db 0A2h,0A1h,0ECh,0DAh          ; 6BF0  메타타일 44h
        db 0A5h,0A4h,0EDh,0DBh          ; 6BF4
        db 0A8h,0A7h,0F2h,0DEh          ; 6BF8
        db 0ABh,0AAh,0A9h,0E0h          ; 6BFC
        db 0DAh,0CEh,0CEh,0CEh          ; 6C00  메타타일 45h
        db 0DBh,0D1h,0CFh,0D0h          ; 6C04
        db 0DFh,0E9h,0D4h,0D2h          ; 6C08
        db 0E1h,0D1h,0D5h,0CDh          ; 6C0C
        db 0CEh,0CEh,0CEh,0DAh          ; 6C10  메타타일 46h
        db 0CFh,0D1h,0CFh,0DCh          ; 6C14
        db 0D2h,0D7h,0E9h,0DEh          ; 6C18
        db 0CDh,0D8h,0D1h,0E6h          ; 6C1C
        db 0DAh,0EEh,0A0h,5Eh           ; 6C20  메타타일 47h
        db 0DBh,0EFh,0A3h,0BAh          ; 6C24
        db 0DFh,0F3h,0A6h,0BBh          ; 6C28
        db 0E1h,0AAh,0A9h,0BCh          ; 6C2C
        db 0A2h,0A1h,0A0h,0E2h          ; 6C30  메타타일 48h
        db 0A5h,0A4h,0A3h,0E3h          ; 6C34
        db 0A8h,0A7h,0A6h,0E4h          ; 6C38
        db 0ABh,0AAh,0A9h,0E5h          ; 6C3C
        db 0E1h,0EAh,0D6h,0D3h          ; 6C40  메타타일 49h
        db 0E1h,47h,48h,49h             ; 6C44
        db 0E1h,4Bh,4Ch,4Dh             ; 6C48
        db 0E1h,2Fh,2Fh,2Fh             ; 6C4C
        db 0D3h,0D9h,0EBh,0E5h          ; 6C50  메타타일 4Ah
        db 0Ch,0Ah,33h,0E3h             ; 6C54
        db 0Dh,03h,3Ah,0E4h             ; 6C58
        db 46h,42h,43h,0E5h             ; 6C5C
        db 0E1h,0A1h,0A0h,5Eh           ; 6C60  메타타일 4Bh
        db 0E1h,0A4h,0A3h,0BAh          ; 6C64
        db 0E1h,0A7h,0A6h,0BBh          ; 6C68
        db 0E1h,0AAh,0A9h,0BCh          ; 6C6C
        db 0A2h,0A1h,0A0h,0E7h          ; 6C70  메타타일 4Ch
        db 0A5h,0A4h,0A3h,0BAh          ; 6C74
        db 0A8h,0A7h,0A6h,0BBh          ; 6C78
        db 0ABh,0AAh,0A9h,0BCh          ; 6C7C
        db 0E8h,45h,0Bh,0Ch             ; 6C80  메타타일 4Dh
        db 0F0h,0Ch,4Fh,45h             ; 6C84
        db 75h,0Dh,0Eh,44h              ; 6C88
        db 76h,46h,4Eh,2Fh              ; 6C8C
        db 45h,35h,36h,0E7h             ; 6C90  메타타일 4Eh
        db 2Fh,3Dh,3Eh,0F1h             ; 6C94
        db 37h,38h,39h,7Dh              ; 6C98
        db 3Fh,40h,41h,7Eh              ; 6C9C
        db 0E8h,0A1h,0A0h,5Eh           ; 6CA0  메타타일 4Fh
        db 0A5h,0A4h,0A3h,0BAh          ; 6CA4
        db 0A8h,0A7h,0A6h,0BBh          ; 6CA8
        db 0ABh,0AAh,0A9h,0BCh          ; 6CAC
        db 0CAh,0C6h,0C7h,0C0h          ; 6CB0  메타타일 50h
        db 0Ch,0Ah,33h,78h              ; 6CB4
        db 0Dh,03h,3Ah,79h              ; 6CB8
        db 46h,42h,43h,7Ah              ; 6CBC
        db 0CAh,0C6h,0C7h,0C0h          ; 6CC0  메타타일 51h
        db 0Bh,0Ch,4Fh,30h              ; 6CC4
        db 46h,0Dh,0Eh,2Fh              ; 6CC8
        db 45h,46h,4Eh,2Fh              ; 6CCC
        db 0C1h,0C1h,0C1h,0C1h          ; 6CD0  메타타일 52h
        db 0C2h,0C2h,0C2h,0C2h          ; 6CD4
        db 0C8h,0C3h,0C4h,0CBh          ; 6CD8
        db 0C9h,0C5h,0C5h,0CCh          ; 6CDC

; ---- map_metatiles_group2   6CE0h-70AFh  (파일 14CE0h, 976바이트)
; 지역 묶음 2의 메타타일 61개. 하나가 4x4 타일(16바이트, 위에서 아래로 네 줄)이다.
; 읽는 곳: 맵 줄 그리기(59E5h).
map_metatiles_group2:
        db 84h,85h,0B9h,84h             ; 6CE0  메타타일 00h
        db 0B9h,84h,9Dh,85h             ; 6CE4
        db 9Bh,0B9h,0B9h,0BAh           ; 6CE8
        db 0BAh,9Dh,85h,84h             ; 6CEC
        db 01h,02h,03h,04h              ; 6CF0  메타타일 01h
        db 05h,06h,07h,08h              ; 6CF4
        db 09h,0Ah,0Bh,0Ch              ; 6CF8
        db 0Dh,0Eh,0Fh,10h              ; 6CFC
        db 11h,12h,13h,14h              ; 6D00  메타타일 02h
        db 15h,16h,17h,18h              ; 6D04
        db 19h,1Ah,1Bh,0Ch              ; 6D08
        db 1Ch,1Dh,3Dh,1Fh              ; 6D0C
        db 5Fh,5Ah,58h,5Bh              ; 6D10  메타타일 03h
        db 57h,5Ah,5Bh,5Ah              ; 6D14
        db 55h,59h,5Ah,59h              ; 6D18
        db 5Dh,65h,58h,5Bh              ; 6D1C
        db 60h,57h,58h,5Ah              ; 6D20  메타타일 04h
        db 5Eh,59h,5Bh,64h              ; 6D24
        db 55h,58h,58h,5Ah              ; 6D28
        db 5Ch,64h,59h,57h              ; 6D2C
        db 5Bh,65h,63h,53h              ; 6D30  메타타일 05h
        db 65h,65h,65h,63h              ; 6D34
        db 5Bh,65h,57h,61h              ; 6D38
        db 58h,5Bh,58h,51h              ; 6D3C
        db 64h,5Ah,63h,54h              ; 6D40  메타타일 06h
        db 5Bh,58h,59h,52h              ; 6D44
        db 5Ah,5Ah,58h,61h              ; 6D48
        db 58h,65h,57h,50h              ; 6D4C
        db 8Fh,0B9h,9Dh,84h             ; 6D50  메타타일 07h
        db 0A6h,84h,84h,85h             ; 6D54
        db 9Bh,0B9h,0B7h,0B9h           ; 6D58
        db 0A4h,6Ah,6Bh,8Dh             ; 6D5C
        db 83h,0B4h,82h,79h             ; 6D60  메타타일 08h
        db 84h,0B9h,84h,94h             ; 6D64
        db 84h,85h,92h,0ACh             ; 6D68
        db 84h,84h,84h,91h              ; 6D6C
        db 9Dh,85h,74h,75h              ; 6D70  메타타일 09h
        db 0B9h,0BBh,6Fh,70h            ; 6D74
        db 9Bh,85h,0B7h,6Ch             ; 6D78
        db 6Ah,8Dh,6Ah,0AAh             ; 6D7C
        db 58h,5Bh,5Ah,5Bh              ; 6D80  메타타일 0Ah
        db 57h,58h,5Bh,65h              ; 6D84
        db 5Bh,5Ah,5Bh,5Bh              ; 6D88
        db 65h,5Ah,57h,58h              ; 6D8C
        db 76h,58h,5Bh,58h              ; 6D90  메타타일 0Bh
        db 71h,57h,59h,5Bh              ; 6D94
        db 6Dh,59h,5Bh,5Ah              ; 6D98
        db 56h,58h,5Ah,65h              ; 6D9C
        db 90h,0B8h,0B9h,84h            ; 6DA0  메타타일 0Ch
        db 6Eh,0B8h,84h,85h             ; 6DA4
        db 0B1h,0BBh,85h,84h            ; 6DA8
        db 6Eh,0B9h,84h,0B9h            ; 6DAC
        db 0A5h,9Ah,66h,79h             ; 6DB0  메타타일 0Dh
        db 0A6h,84h,84h,94h             ; 6DB4
        db 9Bh,84h,84h,78h              ; 6DB8
        db 0A4h,6Ah,6Ah,0AAh            ; 6DBC
        db 58h,5Bh,5Ah,5Bh              ; 6DC0  메타타일 0Eh
        db 5Bh,5Ah,5Bh,59h              ; 6DC4
        db 64h,59h,63h,64h              ; 6DC8
        db 58h,5Bh,59h,5Bh              ; 6DCC
        db 0A5h,9Ah,98h,0B3h            ; 6DD0  메타타일 0Fh
        db 0A6h,84h,9Dh,0B5h            ; 6DD4
        db 9Bh,9Ch,84h,0B5h             ; 6DD8
        db 0A4h,92h,0AEh,0B2h           ; 6DDC
        db 97h,0B4h,66h,0B4h            ; 6DE0  메타타일 10h
        db 99h,0B9h,0B8h,0B9h           ; 6DE4
        db 99h,84h,0B9h,84h             ; 6DE8
        db 96h,92h,0B8h,85h             ; 6DEC
        db 5Ah,5Bh,5Ah,7Bh              ; 6DF0  메타타일 11h
        db 5Bh,65h,57h,7Dh              ; 6DF4
        db 5Bh,59h,5Ah,7Fh              ; 6DF8
        db 58h,5Bh,65h,63h              ; 6DFC
        db 84h,9Eh,98h,0A7h             ; 6E00  메타타일 12h
        db 84h,85h,84h,9Eh              ; 6E04
        db 9Eh,0BBh,9Dh,9Ch             ; 6E08
        db 85h,9Dh,84h,9Fh              ; 6E0C
        db 97h,0B4h,82h,66h             ; 6E10  메타타일 13h
        db 99h,0B9h,84h,0B8h            ; 6E14
        db 96h,92h,0B8h,84h             ; 6E18
        db 0A8h,0B8h,9Dh,0B9h           ; 6E1C
        db 6Eh,0B8h,0B9h,84h            ; 6E20  메타타일 14h
        db 0B1h,0BBh,84h,0B9h           ; 6E24
        db 6Eh,9Bh,9Ch,0B9h             ; 6E28
        db 8Eh,6Ah,6Bh,8Dh              ; 6E2C
        db 8Bh,0BBh,74h,75h             ; 6E30  메타타일 15h
        db 0BBh,0B9h,6Fh,70h            ; 6E34
        db 9Bh,0BAh,0B7h,6Ch            ; 6E38
        db 0A4h,0A9h,6Ah,0AAh           ; 6E3C
        db 0B9h,84h,9Fh,95h             ; 6E40  메타타일 16h
        db 0B9h,85h,92h,8Ch             ; 6E44
        db 9Dh,0BAh,84h,91h             ; 6E48
        db 84h,84h,9Fh,95h              ; 6E4C
        db 8Bh,0B4h,82h,66h             ; 6E50  메타타일 17h
        db 0BAh,84h,0B9h,0BAh           ; 6E54
        db 0B8h,84h,85h,84h             ; 6E58
        db 93h,84h,84h,9Dh              ; 6E5C
        db 20h,3Ah,39h,38h              ; 6E60  메타타일 18h
        db 21h,3Eh,3Dh,3Ch              ; 6E64
        db 22h,23h,24h,25h              ; 6E68
        db 26h,27h,28h,29h              ; 6E6C
        db 8Fh,0B9h,0B6h,89h            ; 6E70  메타타일 19h
        db 0A6h,84h,9Dh,8Ah             ; 6E74
        db 9Bh,9Dh,84h,0BAh             ; 6E78
        db 0A4h,6Ah,9Bh,0B9h            ; 6E7C
        db 9Dh,9Bh,84h,0B9h             ; 6E80  메타타일 1Ah
        db 0B7h,9Fh,9Dh,84h             ; 6E84
        db 9Dh,9Bh,84h,9Dh              ; 6E88
        db 8Dh,6Ah,6Bh,8Dh              ; 6E8C
        db 66h,82h,98h,0A7h             ; 6E90  메타타일 1Bh
        db 9Eh,9Dh,84h,9Eh              ; 6E94
        db 85h,0B9h,84h,9Ch             ; 6E98
        db 84h,84h,9Dh,0AFh             ; 6E9C
        db 84h,84h,9Dh,0ABh             ; 6EA0  메타타일 1Ch
        db 85h,84h,9Dh,8Ah              ; 6EA4
        db 0B9h,9Eh,9Bh,0B7h            ; 6EA8
        db 0A9h,6Bh,7Ah,88h             ; 6EAC
        db 0A4h,0AEh,82h,66h            ; 6EB0  메타타일 1Dh
        db 8Bh,0BAh,0B9h,0BAh           ; 6EB4
        db 0B8h,85h,0B9h,84h            ; 6EB8
        db 0B9h,84h,84h,84h             ; 6EBC
        db 0B4h,82h,66h,83h             ; 6EC0  메타타일 1Eh
        db 84h,0BAh,0B8h,84h            ; 6EC4
        db 0B9h,0B8h,84h,84h            ; 6EC8
        db 84h,84h,85h,92h              ; 6ECC
        db 0A5h,9Ah,9Dh,0ABh            ; 6ED0  메타타일 1Fh
        db 0A6h,84h,84h,8Ah             ; 6ED4
        db 84h,84h,9Dh,0B8h             ; 6ED8
        db 9Dh,9Ch,7Ah,88h              ; 6EDC
        db 8Bh,0B4h,0BAh,84h            ; 6EE0  메타타일 20h
        db 0BAh,84h,84h,0B9h            ; 6EE4
        db 0B8h,84h,9Dh,0AEh            ; 6EE8
        db 9Bh,0BAh,84h,85h             ; 6EEC
        db 7Ch,0B4h,82h,66h             ; 6EF0  메타타일 21h
        db 7Eh,84h,0B9h,0BAh            ; 6EF4
        db 80h,92h,0B8h,84h             ; 6EF8
        db 0A8h,0B8h,84h,0B9h           ; 6EFC
        db 33h,32h,31h,30h              ; 6F00  메타타일 22h
        db 37h,36h,35h,34h              ; 6F04
        db 3Bh,3Ah,39h,38h              ; 6F08
        db 3Fh,3Eh,3Dh,3Ch              ; 6F0C
        db 43h,42h,41h,40h              ; 6F10  메타타일 23h
        db 47h,46h,45h,44h              ; 6F14
        db 3Bh,4Ah,49h,48h              ; 6F18
        db 4Eh,4Dh,4Ch,4Bh              ; 6F1C
        db 76h,58h,59h,53h              ; 6F20  메타타일 24h
        db 71h,57h,59h,63h              ; 6F24
        db 6Dh,59h,57h,61h              ; 6F28
        db 56h,58h,5Ah,51h              ; 6F2C
        db 97h,66h,98h,89h              ; 6F30  메타타일 25h
        db 99h,0B9h,0B8h,8Ah            ; 6F34
        db 96h,92h,0BBh,9Ch             ; 6F38
        db 6Eh,0B8h,0B7h,88h            ; 6F3C
        db 6Eh,85h,9Dh,0A7h             ; 6F40  메타타일 26h
        db 0B1h,9Fh,9Dh,9Eh             ; 6F44
        db 6Eh,9Bh,0AEh,9Ch             ; 6F48
        db 8Eh,6Bh,7Ah,88h              ; 6F4C
        db 9Dh,85h,84h,0B5h             ; 6F50  메타타일 27h
        db 0B9h,0BBh,92h,0ACh           ; 6F54
        db 9Bh,85h,0B7h,91h             ; 6F58
        db 6Ah,8Dh,6Ah,0AAh             ; 6F5C
        db 90h,0B8h,0B9h,84h            ; 6F60  메타타일 28h
        db 6Eh,0B8h,84h,9Dh             ; 6F64
        db 0B1h,0BBh,9Ch,0B7h           ; 6F68
        db 6Eh,0AEh,9Bh,3Eh             ; 6F6C
        db 97h,0B4h,82h,79h             ; 6F70  메타타일 29h
        db 90h,9Dh,84h,94h              ; 6F74
        db 6Eh,0B8h,85h,95h             ; 6F78
        db 8Eh,6Ah,0A9h,0AAh            ; 6F7C
        db 97h,9Ah,82h,79h              ; 6F80  메타타일 2Ah
        db 90h,9Dh,85h,94h              ; 6F84
        db 6Eh,0B8h,0BBh,94h            ; 6F88
        db 90h,9Dh,9Fh,0ACh             ; 6F8C
        db 0B0h,9Ch,0B9h,0ACh           ; 6F90  메타타일 2Bh
        db 0B1h,9Fh,0B9h,0B5h           ; 6F94
        db 6Eh,9Dh,0AEh,0ACh            ; 6F98
        db 8Eh,8Dh,6Bh,0AAh             ; 6F9C
        db 5Ch,57h,59h,5Ah              ; 6FA0  메타타일 2Ch
        db 5Fh,63h,58h,5Bh              ; 6FA4
        db 55h,5Ah,65h,5Ah              ; 6FA8
        db 5Ch,57h,59h,5Bh              ; 6FAC
        db 0C1h,0C1h,0C1h,0C1h          ; 6FB0  메타타일 2Dh
        db 0C2h,0C2h,0C2h,0C2h          ; 6FB4
        db 0C8h,0C3h,0C4h,0CBh          ; 6FB8
        db 0C9h,0C5h,0C5h,0CCh          ; 6FBC
        db 0CAh,0C6h,0C7h,0C0h          ; 6FC0  메타타일 2Eh
        db 99h,0B9h,0B9h,0B9h           ; 6FC4
        db 99h,84h,0B8h,84h             ; 6FC8
        db 96h,92h,0B9h,85h             ; 6FCC
        db 0CAh,0C6h,0C7h,0C0h          ; 6FD0  메타타일 2Fh
        db 90h,9Dh,85h,94h              ; 6FD4
        db 6Eh,0B8h,0BBh,94h            ; 6FD8
        db 90h,9Bh,9Fh,0ACh             ; 6FDC
        db 0CAh,0C6h,0C7h,0C0h          ; 6FE0  메타타일 30h
        db 0B1h,9Fh,0B9h,0B5h           ; 6FE4
        db 6Eh,9Dh,0AEh,0ACh            ; 6FE8
        db 8Eh,8Dh,6Dh,0AAh             ; 6FEC
        db 33h,32h,0ECh,0DAh            ; 6FF0  메타타일 31h
        db 37h,36h,0EDh,0DBh            ; 6FF4
        db 3Bh,3Ah,0F4h,0DEh            ; 6FF8
        db 21h,3Eh,3Dh,0E0h             ; 6FFC
        db 0DAh,0CEh,0CEh,0CEh          ; 7000  메타타일 32h
        db 0DBh,0D1h,0CFh,0D0h          ; 7004
        db 0DFh,0E9h,0D4h,0D2h          ; 7008
        db 0E1h,0D1h,0D5h,0CDh          ; 700C
        db 0CEh,0CEh,0CEh,0DAh          ; 7010  메타타일 33h
        db 0CFh,0D1h,0CFh,0DCh          ; 7014
        db 0D2h,0D7h,0E9h,0DEh          ; 7018
        db 0CDh,0D8h,0D1h,0E6h          ; 701C
        db 0CEh,0EEh,39h,38h            ; 7020  메타타일 34h
        db 0DBh,0EFh,3Dh,3Ch            ; 7024
        db 0DFh,0F5h,24h,25h            ; 7028
        db 0E1h,27h,28h,29h             ; 702C
        db 33h,32h,31h,0E2h             ; 7030  메타타일 35h
        db 37h,36h,35h,0E3h             ; 7034
        db 3Bh,3Ah,39h,0E4h             ; 7038
        db 3Fh,3Eh,3Dh,0E5h             ; 703C
        db 0E1h,0EAh,0D6h,0D3h          ; 7040  메타타일 36h
        db 0E1h,0B8h,85h,85h            ; 7044
        db 0E1h,0BBh,84h,84h            ; 7048
        db 0E1h,0B9h,85h,0B9h           ; 704C
        db 0D3h,0D9h,0EBh,0E5h          ; 7050  메타타일 37h
        db 0B9h,85h,92h,0E3h            ; 7054
        db 9Dh,0BAh,84h,0E4h            ; 7058
        db 84h,84h,9Fh,0E5h             ; 705C
        db 0E1h,3Ah,39h,38h             ; 7060  메타타일 38h
        db 0E1h,3Eh,3Dh,3Ch             ; 7064
        db 0E1h,23h,24h,25h             ; 7068
        db 0E1h,27h,28h,29h             ; 706C
        db 33h,32h,31h,0E7h             ; 7070  메타타일 39h
        db 37h,36h,35h,0F0h             ; 7074
        db 3Bh,3Ah,39h,38h              ; 7078
        db 3Fh,3Eh,3Dh,3Ch              ; 707C
        db 0E8h,0B8h,0B9h,84h           ; 7080  메타타일 3Ah
        db 0F1h,0B8h,85h,85h            ; 7084
        db 0B1h,0BBh,84h,84h            ; 7088
        db 6Eh,0B9h,85h,0B9h            ; 708C
        db 0B9h,84h,0B9h,0E7h           ; 7090  메타타일 3Bh
        db 0B9h,85h,84h,0F2h            ; 7094
        db 9Dh,0BAh,84h,91h             ; 7098
        db 84h,84h,9Fh,95h              ; 709C
        db 0E8h,3Ah,39h,38h             ; 70A0  메타타일 3Ch
        db 0F3h,3Eh,3Dh,3Ch             ; 70A4
        db 22h,23h,24h,25h              ; 70A8
        db 26h,27h,28h,29h              ; 70AC

; ---- map_metatiles_group3   70B0h-755Fh  (파일 150B0h, 1200바이트)
; 지역 묶음 3의 메타타일 75개. 하나가 4x4 타일(16바이트, 위에서 아래로 네 줄)이다.
; 읽는 곳: 맵 줄 그리기(59E5h).
map_metatiles_group3:
        db 10h,01h,03h,02h              ; 70B0  메타타일 00h
        db 10h,02h,02h,10h              ; 70B4
        db 01h,03h,10h,02h              ; 70B8
        db 10h,10h,02h,03h              ; 70BC
        db 02h,01h,10h,01h              ; 70C0  메타타일 01h
        db 03h,02h,02h,02h              ; 70C4
        db 02h,10h,07h,09h              ; 70C8
        db 10h,02h,10h,02h              ; 70CC
        db 08h,07h,08h,0Bh              ; 70D0  메타타일 02h
        db 01h,02h,03h,0Ah              ; 70D4
        db 10h,03h,02h,14h              ; 70D8
        db 01h,07h,09h,0Dh              ; 70DC
        db 1Bh,06h,08h,03h              ; 70E0  메타타일 03h
        db 0Ch,07h,09h,02h              ; 70E4
        db 15h,10h,10h,10h              ; 70E8
        db 26h,03h,01h,10h              ; 70EC
        db 49h,81h,71h,72h              ; 70F0  메타타일 04h
        db 82h,83h,73h,74h              ; 70F4
        db 8Eh,84h,75h,76h              ; 70F8
        db 8Fh,85h,77h,78h              ; 70FC
        db 95h,94h,8Bh,4Ah              ; 7100  메타타일 05h
        db 97h,96h,86h,8Ch              ; 7104
        db 99h,98h,87h,88h              ; 7108
        db 9Bh,9Ah,8Dh,89h              ; 710C
        db 03h,27h,3Ah,39h              ; 7110  메타타일 06h
        db 10h,31h,73h,74h              ; 7114
        db 2Dh,84h,75h,76h              ; 7118
        db 32h,85h,77h,78h              ; 711C
        db 3Bh,3Ch,28h,02h              ; 7120  메타타일 07h
        db 97h,96h,86h,29h              ; 7124
        db 99h,98h,87h,33h              ; 7128
        db 9Bh,9Ah,8Dh,34h              ; 712C
        db 79h,7Ah,54h,55h              ; 7130  메타타일 08h
        db 7Bh,7Ch,58h,59h              ; 7134
        db 7Dh,7Eh,5Ch,5Dh              ; 7138
        db 7Fh,80h,60h,61h              ; 713C
        db 56h,57h,9Dh,9Ch              ; 7140  메타타일 09h
        db 5Ah,5Bh,9Fh,9Eh              ; 7144
        db 5Eh,5Fh,0A1h,0A0h            ; 7148
        db 62h,63h,0A3h,0A2h            ; 714C
        db 2Ch,35h,36h,2Ah              ; 7150  메타타일 0Ah
        db 2Eh,83h,86h,2Bh              ; 7154
        db 2Fh,84h,87h,37h              ; 7158
        db 30h,85h,8Dh,38h              ; 715C
        db 0ADh,81h,8Bh,4Ah             ; 7160  메타타일 0Bh
        db 82h,83h,86h,8Ch              ; 7164
        db 8Eh,84h,87h,88h              ; 7168
        db 8Fh,85h,8Dh,89h              ; 716C
        db 11h,12h,1Ch,13h              ; 7170  메타타일 0Ch
        db 10h,02h,02h,10h              ; 7174
        db 10h,02h,03h,10h              ; 7178
        db 01h,10h,03h,03h              ; 717C
        db 1Fh,1Dh,1Eh,20h              ; 7180  메타타일 0Dh
        db 02h,02h,03h,10h              ; 7184
        db 03h,10h,02h,10h              ; 7188
        db 10h,10h,10h,01h              ; 718C
        db 07h,07h,09h,10h              ; 7190  메타타일 0Eh
        db 01h,07h,06h,09h              ; 7194
        db 03h,02h,10h,01h              ; 7198
        db 07h,09h,03h,10h              ; 719C
        db 13h,1Ch,1Ch,13h              ; 71A0  메타타일 0Fh
        db 02h,02h,03h,10h              ; 71A4
        db 03h,01h,02h,10h              ; 71A8
        db 02h,10h,10h,01h              ; 71AC
        db 1Bh,06h,09h,03h              ; 71B0  메타타일 10h
        db 0Ch,10h,02h,10h              ; 71B4
        db 15h,03h,10h,01h              ; 71B8
        db 26h,6Fh,90h,3Eh              ; 71BC
        db 03h,06h,09h,02h              ; 71C0  메타타일 11h
        db 01h,03h,10h,02h              ; 71C4
        db 10h,01h,10h,03h              ; 71C8
        db 03h,10h,92h,91h              ; 71CC
        db 10h,02h,02h,10h              ; 71D0  메타타일 12h
        db 10h,07h,09h,10h              ; 71D4
        db 10h,10h,02h,03h              ; 71D8
        db 93h,92h,10h,10h              ; 71DC
        db 2Ch,35h,8Bh,4Ah              ; 71E0  메타타일 13h
        db 2Eh,83h,86h,8Ch              ; 71E4
        db 2Fh,84h,87h,88h              ; 71E8
        db 30h,85h,8Dh,89h              ; 71EC
        db 01h,10h,10h,10h              ; 71F0  메타타일 14h
        db 10h,01h,01h,03h              ; 71F4
        db 03h,10h,02h,02h              ; 71F8
        db 02h,10h,6Fh,93h              ; 71FC
        db 3Fh,40h,0A4h,8Ah             ; 7200  메타타일 15h
        db 86h,8Ch,0A6h,0A5h            ; 7204
        db 87h,88h,0A7h,0B1h            ; 7208
        db 8Dh,89h,0A8h,0B2h            ; 720C
        db 0ADh,81h,3Dh,03h             ; 7210  메타타일 16h
        db 82h,83h,86h,2Bh              ; 7214
        db 8Eh,84h,87h,37h              ; 7218
        db 8Fh,85h,8Dh,38h              ; 721C
        db 64h,0AEh,0A4h,64h            ; 7220  메타타일 17h
        db 0AFh,0A9h,0A6h,0AFh          ; 7224
        db 0ABh,0AAh,0A7h,0ABh          ; 7228
        db 0ACh,0B0h,0A8h,0ACh          ; 722C
        db 02h,02h,03h,10h              ; 7230  메타타일 18h
        db 03h,10h,02h,10h              ; 7234
        db 10h,01h,06h,07h              ; 7238
        db 93h,92h,10h,01h              ; 723C
        db 1Bh,10h,07h,0Bh              ; 7240  메타타일 19h
        db 0Ch,01h,03h,0Ah              ; 7244
        db 15h,08h,09h,14h              ; 7248
        db 26h,10h,02h,0Dh              ; 724C
        db 21h,22h,21h,6Ch              ; 7250  메타타일 1Ah
        db 03h,10h,01h,25h              ; 7254
        db 10h,02h,10h,14h              ; 7258
        db 06h,08h,09h,0Dh              ; 725C
        db 68h,22h,1Ch,13h              ; 7260  메타타일 1Bh
        db 24h,03h,01h,10h              ; 7264
        db 15h,08h,07h,09h              ; 7268
        db 26h,10h,03h,10h              ; 726C
        db 0ADh,81h,3Fh,40h             ; 7270  메타타일 1Ch
        db 82h,83h,86h,8Ch              ; 7274
        db 8Eh,84h,87h,88h              ; 7278
        db 8Fh,85h,8Dh,89h              ; 727C
        db 1Bh,06h,09h,10h              ; 7280  메타타일 1Dh
        db 0Ch,03h,01h,10h              ; 7284
        db 15h,01h,02h,02h              ; 7288
        db 26h,10h,92h,91h              ; 728C
        db 41h,42h,43h,44h              ; 7290  메타타일 1Eh
        db 7Bh,7Ch,58h,59h              ; 7294
        db 7Dh,7Eh,5Ch,5Dh              ; 7298
        db 7Fh,80h,60h,61h              ; 729C
        db 45h,46h,47h,48h              ; 72A0  메타타일 1Fh
        db 5Ah,5Bh,9Fh,9Eh              ; 72A4
        db 5Eh,5Fh,0A1h,0A0h            ; 72A8
        db 62h,63h,0A3h,0A2h            ; 72AC
        db 3Fh,40h,0A4h,8Ah             ; 72B0  메타타일 20h
        db 86h,8Ch,0A6h,0A5h            ; 72B4
        db 87h,88h,0A7h,0B1h            ; 72B8
        db 8Dh,6Bh,0A8h,0B2h            ; 72BC
        db 68h,22h,21h,6Ch              ; 72C0  메타타일 21h
        db 24h,03h,09h,25h              ; 72C4
        db 15h,03h,02h,14h              ; 72C8
        db 26h,02h,03h,0Dh              ; 72CC
        db 49h,81h,50h,4Bh              ; 72D0  메타타일 22h
        db 82h,83h,86h,8Ch              ; 72D4
        db 8Eh,84h,87h,88h              ; 72D8
        db 8Fh,85h,8Dh,89h              ; 72DC
        db 4Ch,4Dh,4Eh,4Fh              ; 72E0  메타타일 23h
        db 51h,5Bh,9Fh,9Eh              ; 72E4
        db 5Eh,5Fh,0A1h,0A0h            ; 72E8
        db 62h,63h,0A3h,0A2h            ; 72EC
        db 95h,94h,8Bh,4Ah              ; 72F0  메타타일 24h
        db 97h,96h,86h,8Ch              ; 72F4
        db 99h,98h,87h,88h              ; 72F8
        db 52h,9Ah,8Dh,89h              ; 72FC
        db 95h,94h,9Dh,9Ch              ; 7300  메타타일 25h
        db 5Ah,5Bh,9Fh,9Eh              ; 7304
        db 5Eh,5Fh,0A1h,0A0h            ; 7308
        db 52h,63h,0A3h,53h             ; 730C
        db 8Bh,4Ah,8Bh,4Ah              ; 7310  메타타일 26h
        db 86h,8Ch,86h,8Ch              ; 7314
        db 87h,88h,87h,88h              ; 7318
        db 8Dh,89h,8Dh,89h              ; 731C
        db 8Bh,4Ah,49h,81h              ; 7320  메타타일 27h
        db 86h,8Ch,82h,83h              ; 7324
        db 87h,88h,8Eh,84h              ; 7328
        db 8Dh,89h,8Fh,85h              ; 732C
        db 01h,07h,08h,0Bh              ; 7330  메타타일 28h
        db 02h,10h,10h,16h              ; 7334
        db 03h,01h,10h,17h              ; 7338
        db 02h,02h,03h,0Dh              ; 733C
        db 65h,81h,67h,66h              ; 7340  메타타일 29h
        db 82h,83h,86h,8Ch              ; 7344
        db 8Eh,84h,87h,88h              ; 7348
        db 8Fh,85h,8Dh,89h              ; 734C
        db 1Bh,08h,10h,01h              ; 7350  메타타일 2Ah
        db 0Ch,06h,09h,02h              ; 7354
        db 18h,07h,01h,03h              ; 7358
        db 19h,10h,10h,10h              ; 735C
        db 1Bh,06h,08h,0Bh              ; 7360  메타타일 2Bh
        db 0Ch,01h,03h,0Ah              ; 7364
        db 18h,02h,02h,14h              ; 7368
        db 19h,03h,09h,0Dh              ; 736C
        db 49h,81h,69h,4Ah              ; 7370  메타타일 2Ch
        db 82h,83h,86h,8Ch              ; 7374
        db 8Eh,84h,87h,88h              ; 7378
        db 8Fh,85h,8Dh,89h              ; 737C
        db 10h,10h,03h,10h              ; 7380  메타타일 2Dh
        db 10h,03h,01h,10h              ; 7384
        db 02h,10h,02h,03h              ; 7388
        db 10h,10h,90h,3Eh              ; 738C
        db 03h,02h,07h,0Bh              ; 7390  메타타일 2Eh
        db 02h,03h,10h,0Ah              ; 7394
        db 10h,02h,10h,1Ah              ; 7398
        db 91h,92h,90h,6Ah              ; 739C
        db 10h,07h,09h,01h              ; 73A0  메타타일 2Fh
        db 01h,10h,02h,10h              ; 73A4
        db 10h,01h,03h,02h              ; 73A8
        db 03h,10h,6Fh,93h              ; 73AC
        db 01h,03h,01h,10h              ; 73B0  메타타일 30h
        db 02h,02h,03h,10h              ; 73B4
        db 03h,10h,02h,10h              ; 73B8
        db 90h,3Eh,91h,92h              ; 73BC
        db 01h,03h,02h,02h              ; 73C0  메타타일 31h
        db 02h,02h,07h,09h              ; 73C4
        db 03h,01h,10h,02h              ; 73C8
        db 70h,6Dh,92h,70h              ; 73CC
        db 07h,09h,01h,10h              ; 73D0  메타타일 32h
        db 10h,02h,10h,03h              ; 73D4
        db 01h,03h,02h,10h              ; 73D8
        db 6Eh,6Fh,90h,3Eh              ; 73DC
        db 10h,07h,09h,01h              ; 73E0  메타타일 33h
        db 01h,10h,02h,10h              ; 73E4
        db 10h,01h,03h,02h              ; 73E8
        db 6Dh,90h,6Dh,3Eh              ; 73EC
        db 02h,02h,03h,10h              ; 73F0  메타타일 34h
        db 03h,10h,02h,10h              ; 73F4
        db 10h,01h,10h,01h              ; 73F8
        db 01h,92h,90h,3Eh              ; 73FC
        db 05h,03h,01h,10h              ; 7400  메타타일 35h
        db 10h,02h,02h,02h              ; 7404
        db 10h,10h,03h,10h              ; 7408
        db 01h,10h,02h,10h              ; 740C
        db 07h,09h,03h,04h              ; 7410  메타타일 36h
        db 02h,03h,06h,09h              ; 7414
        db 10h,01h,10h,01h              ; 7418
        db 02h,10h,03h,10h              ; 741C
        db 02h,02h,02h,03h              ; 7420  메타타일 37h
        db 01h,03h,10h,02h              ; 7424
        db 02h,10h,01h,10h              ; 7428
        db 10h,03h,10h,02h              ; 742C
        db 10h,02h,10h,03h              ; 7430  메타타일 38h
        db 07h,09h,02h,01h              ; 7434
        db 02h,07h,06h,09h              ; 7438
        db 10h,01h,03h,10h              ; 743C
        db 0C1h,0C1h,0C1h,0C1h          ; 7440  메타타일 39h
        db 0C2h,0C2h,0C2h,0C2h          ; 7444
        db 0C8h,0C3h,0C4h,0CBh          ; 7448
        db 0C9h,0C5h,0C5h,0CCh          ; 744C
        db 0CAh,0C6h,0C7h,0C0h          ; 7450  메타타일 3Ah
        db 01h,08h,09h,0Ah              ; 7454
        db 10h,02h,10h,14h              ; 7458
        db 01h,10h,03h,0Dh              ; 745C
        db 0CAh,0C6h,0C7h,0C0h          ; 7460  메타타일 3Bh
        db 0Ch,02h,01h,03h              ; 7464
        db 15h,07h,06h,10h              ; 7468
        db 26h,10h,03h,10h              ; 746C
        db 0CAh,0C6h,0C7h,0C0h          ; 7470  메타타일 3Ch
        db 06h,07h,09h,02h              ; 7474
        db 10h,01h,10h,03h              ; 7478
        db 03h,10h,02h,01h              ; 747C
        db 49h,76h,0ECh,0DAh            ; 7480  메타타일 3Dh
        db 82h,83h,0EDh,0DBh            ; 7484
        db 8Eh,84h,0F4h,0DEh            ; 7488
        db 8Fh,85h,8Dh,0E0h             ; 748C
        db 0DAh,0CEh,0CEh,0CEh          ; 7490  메타타일 3Eh
        db 0DBh,0D1h,0CFh,0D1h          ; 7494
        db 0DFh,0E9h,0D4h,0D2h          ; 7498
        db 0E1h,0D1h,0D5h,0CDh          ; 749C
        db 0CEh,0CEh,0CEh,0DAh          ; 74A0  메타타일 3Fh
        db 0CFh,0D0h,0CFh,0DCh          ; 74A4
        db 0D2h,0D7h,0E9h,0DEh          ; 74A8
        db 0CDh,0D8h,0D1h,0E6h          ; 74AC
        db 0DAh,0EEh,71h,72h            ; 74B0  메타타일 40h
        db 0CFh,0EFh,73h,74h            ; 74B4
        db 0DFh,0F5h,75h,76h            ; 74B8
        db 0E1h,85h,77h,78h             ; 74BC
        db 0ADh,81h,8Bh,0E3h            ; 74C0  메타타일 41h
        db 82h,83h,86h,0E4h             ; 74C4
        db 8Eh,84h,87h,0E5h             ; 74C8
        db 8Fh,85h,8Dh,0E5h             ; 74CC
        db 0E1h,0EBh,0D6h,0D3h          ; 74D0  메타타일 42h
        db 0E1h,05h,07h,09h             ; 74D4
        db 0E1h,03h,10h,01h             ; 74D8
        db 0E1h,10h,02h,10h             ; 74DC
        db 0D3h,0D9h,0EAh,0E0h          ; 74E0  메타타일 43h
        db 07h,01h,04h,0E3h             ; 74E4
        db 10h,02h,10h,0E5h             ; 74E8
        db 08h,09h,02h,0E2h             ; 74EC
        db 0E1h,85h,71h,72h             ; 74F0  메타타일 44h
        db 0E1h,81h,73h,74h             ; 74F4
        db 0E1h,84h,75h,76h             ; 74F8
        db 0E1h,85h,77h,78h             ; 74FC
        db 0ADh,81h,8Bh,0E7h            ; 7500  메타타일 45h
        db 82h,83h,86h,0F0h             ; 7504
        db 8Eh,84h,87h,88h              ; 7508
        db 8Fh,85h,8Dh,89h              ; 750C
        db 0E8h,07h,09h,08h             ; 7510  메타타일 46h
        db 0F1h,02h,10h,10h             ; 7514
        db 15h,10h,01h,08h              ; 7518
        db 1Bh,03h,10h,02h              ; 751C
        db 09h,01h,10h,0E7h             ; 7520  메타타일 47h
        db 03h,02h,10h,0F2h             ; 7524
        db 06h,07h,09h,14h              ; 7528
        db 10h,10h,02h,0Dh              ; 752C
        db 0E8h,85h,71h,72h             ; 7530  메타타일 48h
        db 0F3h,81h,73h,74h             ; 7534
        db 8Eh,84h,75h,76h              ; 7538
        db 8Fh,85h,77h,78h              ; 753C
        db 1Bh,02h,03h,10h              ; 7540  메타타일 49h
        db 0Ch,07h,08h,03h              ; 7544
        db 15h,10h,02h,01h              ; 7548
        db 26h,08h,06h,09h              ; 754C
        db 02h,03h,10h,0Bh              ; 7550  메타타일 4Ah
        db 06h,08h,09h,0Ah              ; 7554
        db 10h,01h,02h,14h              ; 7558
        db 10h,02h,03h,0Dh              ; 755C

; ---- map_metatiles_group4   7560h-7BBFh  (파일 15560h, 1632바이트)
; 지역 묶음 4의 메타타일 102개. 하나가 4x4 타일(16바이트, 위에서 아래로 네 줄)이다.
; 읽는 곳: 맵 줄 그리기(59E5h).
map_metatiles_group4:
        db 02h,01h,01h,01h              ; 7560  메타타일 00h
        db 01h,01h,02h,01h              ; 7564
        db 01h,01h,01h,01h              ; 7568
        db 01h,02h,01h,01h              ; 756C
        db 01h,01h,01h,02h              ; 7570  메타타일 01h
        db 01h,01h,01h,01h              ; 7574
        db 01h,01h,01h,01h              ; 7578
        db 01h,01h,01h,01h              ; 757C
        db 01h,02h,01h,01h              ; 7580  메타타일 02h
        db 01h,01h,01h,01h              ; 7584
        db 02h,01h,01h,01h              ; 7588
        db 01h,01h,01h,02h              ; 758C
        db 02h,01h,01h,01h              ; 7590  메타타일 03h
        db 01h,09h,0Ah,01h              ; 7594
        db 01h,01h,01h,01h              ; 7598
        db 01h,01h,01h,02h              ; 759C
        db 01h,01h,01h,01h              ; 75A0  메타타일 04h
        db 02h,01h,01h,01h              ; 75A4
        db 01h,01h,0Dh,0Fh              ; 75A8
        db 01h,01h,0Eh,39h              ; 75AC
        db 01h,01h,01h,01h              ; 75B0  메타타일 05h
        db 01h,01h,01h,01h              ; 75B4
        db 10h,01h,01h,01h              ; 75B8
        db 13h,01h,01h,01h              ; 75BC
        db 01h,01h,0Bh,23h              ; 75C0  메타타일 06h
        db 01h,01h,0Ch,24h              ; 75C4
        db 02h,01h,0Bh,25h              ; 75C8
        db 01h,01h,01h,26h              ; 75CC
        db 11h,01h,01h,01h              ; 75D0  메타타일 07h
        db 12h,01h,01h,01h              ; 75D4
        db 11h,01h,01h,01h              ; 75D8
        db 13h,01h,02h,01h              ; 75DC
        db 27h,28h,27h,28h              ; 75E0  메타타일 08h
        db 14h,15h,03h,15h              ; 75E4
        db 11h,01h,01h,01h              ; 75E8
        db 13h,01h,01h,01h              ; 75EC
        db 27h,28h,27h,29h              ; 75F0  메타타일 09h
        db 03h,15h,03h,2Ah              ; 75F4
        db 01h,01h,0Ch,25h              ; 75F8
        db 01h,01h,01h,26h              ; 75FC
        db 01h,01h,01h,02h              ; 7600  메타타일 0Ah
        db 01h,02h,01h,01h              ; 7604
        db 10h,01h,0Dh,0Fh              ; 7608
        db 13h,01h,0Eh,39h              ; 760C
        db 11h,01h,0Bh,23h              ; 7610  메타타일 0Bh
        db 12h,01h,0Ch,24h              ; 7614
        db 11h,01h,0Bh,25h              ; 7618
        db 13h,01h,01h,26h              ; 761C
        db 02h,01h,0Bh,23h              ; 7620  메타타일 0Ch
        db 01h,01h,0Ch,24h              ; 7624
        db 10h,01h,0Bh,25h              ; 7628
        db 13h,01h,01h,26h              ; 762C
        db 11h,01h,01h,02h              ; 7630  메타타일 0Dh
        db 12h,01h,01h,01h              ; 7634
        db 11h,01h,0Dh,0Fh              ; 7638
        db 13h,01h,0Eh,39h              ; 763C
        db 27h,28h,27h,29h              ; 7640  메타타일 0Eh
        db 14h,15h,03h,2Ah              ; 7644
        db 11h,01h,0Bh,25h              ; 7648
        db 13h,01h,01h,26h              ; 764C
        db 01h,01h,0Bh,2Bh              ; 7650  메타타일 0Fh
        db 02h,01h,01h,04h              ; 7654
        db 01h,01h,01h,01h              ; 7658
        db 01h,01h,01h,02h              ; 765C
        db 11h,0Bh,20h,35h              ; 7660  메타타일 10h
        db 12h,0Ch,34h,36h              ; 7664
        db 11h,0Bh,34h,36h              ; 7668
        db 13h,01h,21h,37h              ; 766C
        db 12h,01h,01h,01h              ; 7670  메타타일 11h
        db 05h,02h,01h,02h              ; 7674
        db 01h,01h,01h,02h              ; 7678
        db 02h,01h,01h,01h              ; 767C
        db 27h,28h,27h,28h              ; 7680  메타타일 12h
        db 03h,15h,03h,15h              ; 7684
        db 01h,01h,02h,02h              ; 7688
        db 01h,01h,01h,01h              ; 768C
        db 2Ch,27h,28h,28h              ; 7690  메타타일 13h
        db 15h,03h,15h,15h              ; 7694
        db 01h,01h,01h,01h              ; 7698
        db 01h,01h,01h,01h              ; 769C
        db 2Ch,27h,28h,2Dh              ; 76A0  메타타일 14h
        db 15h,03h,15h,15h              ; 76A4
        db 02h,01h,01h,01h              ; 76A8
        db 01h,01h,01h,01h              ; 76AC
        db 27h,28h,28h,2Dh              ; 76B0  메타타일 15h
        db 03h,15h,15h,15h              ; 76B4
        db 01h,01h,01h,01h              ; 76B8
        db 01h,01h,01h,02h              ; 76BC
        db 12h,01h,0Bh,2Bh              ; 76C0  메타타일 16h
        db 05h,01h,01h,04h              ; 76C4
        db 01h,01h,01h,02h              ; 76C8
        db 01h,01h,01h,02h              ; 76CC
        db 12h,01h,0Bh,23h              ; 76D0  메타타일 17h
        db 05h,02h,0Ch,24h              ; 76D4
        db 01h,01h,0Bh,25h              ; 76D8
        db 02h,01h,01h,26h              ; 76DC
        db 2Eh,2Fh,30h,31h              ; 76E0  메타타일 18h
        db 3Bh,3Ch,3Ch,3Dh              ; 76E4
        db 01h,01h,01h,01h              ; 76E8
        db 01h,01h,01h,02h              ; 76EC
        db 11h,01h,01h,01h              ; 76F0  메타타일 19h
        db 22h,01h,01h,01h              ; 76F4
        db 32h,06h,01h,02h              ; 76F8
        db 33h,12h,01h,01h              ; 76FC
        db 32h,11h,01h,01h              ; 7700  메타타일 1Ah
        db 33h,12h,01h,01h              ; 7704
        db 32h,11h,01h,01h              ; 7708
        db 33h,12h,01h,01h              ; 770C
        db 32h,11h,02h,01h              ; 7710  메타타일 1Bh
        db 33h,12h,01h,01h              ; 7714
        db 32h,11h,01h,01h              ; 7718
        db 3Ah,01h,01h,01h              ; 771C
        db 01h,01h,0Bh,23h              ; 7720  메타타일 1Ch
        db 02h,01h,0Ch,24h              ; 7724
        db 01h,01h,0Bh,23h              ; 7728
        db 01h,01h,07h,24h              ; 772C
        db 01h,0Bh,20h,35h              ; 7730  메타타일 1Dh
        db 01h,0Ch,34h,36h              ; 7734
        db 01h,0Bh,34h,36h              ; 7738
        db 01h,01h,21h,37h              ; 773C
        db 01h,01h,08h,38h              ; 7740  메타타일 1Eh
        db 01h,01h,0Bh,24h              ; 7744
        db 01h,01h,0Ch,23h              ; 7748
        db 01h,01h,01h,26h              ; 774C
        db 11h,01h,08h,38h              ; 7750  메타타일 1Fh
        db 12h,02h,0Bh,24h              ; 7754
        db 11h,01h,0Ch,25h              ; 7758
        db 13h,01h,01h,26h              ; 775C
        db 57h,58h,59h,5Ah              ; 7760  메타타일 20h
        db 5Eh,5Fh,60h,61h              ; 7764
        db 46h,65h,66h,67h              ; 7768
        db 6Fh,6Bh,6Ah,51h              ; 776C
        db 5Bh,58h,5Ch,5Dh              ; 7770  메타타일 21h
        db 62h,63h,64h,4Bh              ; 7774
        db 68h,65h,66h,4Ch              ; 7778
        db 6Fh,6Bh,6Ah,4Dh              ; 777C
        db 57h,58h,59h,5Ah              ; 7780  메타타일 22h
        db 5Eh,5Fh,60h,61h              ; 7784
        db 46h,65h,66h,69h              ; 7788
        db 6Fh,6Bh,6Dh,6Bh              ; 778C
        db 5Bh,58h,5Ch,5Dh              ; 7790  메타타일 23h
        db 62h,63h,64h,4Bh              ; 7794
        db 65h,69h,66h,4Ch              ; 7798
        db 6Ch,6Bh,6Ah,4Dh              ; 779C
        db 47h,70h,7Ch,71h              ; 77A0  메타타일 24h
        db 48h,72h,6Ch,6Bh              ; 77A4
        db 4Ah,68h,73h,74h              ; 77A8
        db 40h,41h,42h,42h              ; 77AC
        db 6Bh,70h,7Ch,4Eh              ; 77B0  메타타일 25h
        db 62h,63h,6Ch,4Fh              ; 77B4
        db 68h,68h,73h,50h              ; 77B8
        db 41h,42h,42h,43h              ; 77BC
        db 47h,70h,65h,69h              ; 77C0  메타타일 26h
        db 48h,72h,6Ch,6Bh              ; 77C4
        db 4Ah,68h,73h,74h              ; 77C8
        db 40h,41h,42h,42h              ; 77CC
        db 6Ch,70h,7Ch,4Eh              ; 77D0  메타타일 27h
        db 62h,63h,6Ch,4Fh              ; 77D4
        db 68h,68h,73h,50h              ; 77D8
        db 41h,42h,42h,43h              ; 77DC
        db 5Bh,58h,75h,5Ah              ; 77E0  메타타일 28h
        db 77h,78h,79h,61h              ; 77E4
        db 68h,72h,6Ch,74h              ; 77E8
        db 41h,44h,45h,42h              ; 77EC
        db 5Bh,58h,59h,5Ah              ; 77F0  메타타일 29h
        db 77h,7Ah,60h,61h              ; 77F4
        db 68h,69h,52h,74h              ; 77F8
        db 41h,42h,41h,42h              ; 77FC
        db 5Bh,58h,75h,76h              ; 7800  메타타일 2Ah
        db 77h,7Ah,60h,61h              ; 7804
        db 68h,69h,52h,74h              ; 7808
        db 41h,42h,41h,42h              ; 780C
        db 57h,58h,75h,76h              ; 7810  메타타일 2Bh
        db 5Eh,5Fh,60h,61h              ; 7814
        db 46h,65h,66h,67h              ; 7818
        db 6Fh,6Bh,6Ah,51h              ; 781C
        db 5Bh,58h,75h,5Ah              ; 7820  메타타일 2Ch
        db 6Eh,6Ch,6Dh,6Eh              ; 7824
        db 68h,73h,54h,74h              ; 7828
        db 41h,42h,41h,42h              ; 782C
        db 5Bh,58h,75h,5Ah              ; 7830  메타타일 2Dh
        db 6Eh,6Ch,6Dh,6Eh              ; 7834
        db 68h,6Dh,6Ch,74h              ; 7838
        db 41h,44h,45h,42h              ; 783C
        db 84h,58h,75h,76h              ; 7840  메타타일 2Eh
        db 77h,7Ah,60h,61h              ; 7844
        db 68h,73h,52h,74h              ; 7848
        db 41h,42h,41h,42h              ; 784C
        db 84h,58h,75h,5Ah              ; 7850  메타타일 2Fh
        db 77h,78h,79h,61h              ; 7854
        db 68h,72h,6Ch,74h              ; 7858
        db 41h,44h,45h,42h              ; 785C
        db 47h,7Bh,7Ch,4Eh              ; 7860  메타타일 30h
        db 48h,7Dh,7Eh,4Fh              ; 7864
        db 49h,7Fh,80h,4Eh              ; 7868
        db 6Fh,81h,6Ah,4Dh              ; 786C
        db 47h,70h,7Ch,4Eh              ; 7870  메타타일 31h
        db 48h,6Eh,6Ch,4Fh              ; 7874
        db 49h,65h,66h,4Eh              ; 7878
        db 6Fh,6Bh,6Ah,4Dh              ; 787C
        db 53h,70h,7Ch,86h              ; 7880  메타타일 32h
        db 6Fh,6Eh,6Ch,4Fh              ; 7884
        db 53h,65h,66h,86h              ; 7888
        db 6Fh,6Bh,6Ah,4Fh              ; 788C
        db 47h,70h,7Ch,4Eh              ; 7890  메타타일 33h
        db 48h,72h,6Ch,4Fh              ; 7894
        db 4Ah,68h,73h,4Eh              ; 7898
        db 40h,41h,42h,4Dh              ; 789C
        db 57h,58h,75h,76h              ; 78A0  메타타일 34h
        db 5Eh,5Fh,60h,61h              ; 78A4
        db 46h,65h,66h,69h              ; 78A8
        db 6Fh,6Bh,6Dh,6Bh              ; 78AC
        db 47h,7Bh,6Ch,6Eh              ; 78B0  메타타일 35h
        db 48h,7Dh,7Eh,6Ch              ; 78B4
        db 49h,7Fh,61h,66h              ; 78B8
        db 6Fh,81h,6Dh,82h              ; 78BC
        db 5Bh,58h,75h,5Ah              ; 78C0  메타타일 36h
        db 77h,78h,79h,61h              ; 78C4
        db 68h,65h,66h,67h              ; 78C8
        db 6Fh,6Bh,6Ah,51h              ; 78CC
        db 6Bh,70h,7Ch,71h              ; 78D0  메타타일 37h
        db 62h,63h,6Ch,6Dh              ; 78D4
        db 73h,69h,54h,74h              ; 78D8
        db 41h,42h,41h,42h              ; 78DC
        db 6Bh,70h,65h,69h              ; 78E0  메타타일 38h
        db 62h,63h,6Dh,6Bh              ; 78E4
        db 68h,73h,54h,74h              ; 78E8
        db 41h,42h,41h,42h              ; 78EC
        db 5Bh,58h,75h,76h              ; 78F0  메타타일 39h
        db 77h,78h,79h,61h              ; 78F4
        db 68h,65h,66h,67h              ; 78F8
        db 6Fh,6Bh,6Ah,51h              ; 78FC
        db 6Bh,70h,7Ch,4Eh              ; 7900  메타타일 3Ah
        db 62h,63h,6Ch,4Fh              ; 7904
        db 68h,65h,7Ch,4Eh              ; 7908
        db 6Fh,6Bh,6Ch,4Fh              ; 790C
        db 6Bh,70h,6Eh,6Ch              ; 7910  메타타일 3Bh
        db 62h,63h,6Ch,6Dh              ; 7914
        db 6Eh,65h,66h,67h              ; 7918
        db 6Ch,6Bh,6Ah,51h              ; 791C
        db 6Bh,6Dh,65h,69h              ; 7920  메타타일 3Ch
        db 62h,7Bh,6Ch,6Bh              ; 7924
        db 68h,7Dh,7Eh,70h              ; 7928
        db 6Fh,6Bh,62h,63h              ; 792C
        db 6Eh,65h,6Ah,6Eh              ; 7930  메타타일 3Dh
        db 6Ch,6Bh,6Eh,65h              ; 7934
        db 6Ch,70h,66h,67h              ; 7938
        db 62h,63h,6Ah,51h              ; 793C
        db 6Eh,65h,6Ah,6Eh              ; 7940  메타타일 3Eh
        db 6Ch,6Bh,6Eh,65h              ; 7944
        db 68h,6Dh,6Ch,74h              ; 7948
        db 41h,44h,45h,42h              ; 794C
        db 6Bh,70h,7Ch,85h              ; 7950  메타타일 3Fh
        db 62h,63h,6Ch,4Fh              ; 7954
        db 6Eh,65h,7Ch,4Eh              ; 7958
        db 6Ch,71h,6Ch,4Fh              ; 795C
        db 65h,7Ch,7Ch,71h              ; 7960  메타타일 40h
        db 6Bh,72h,6Ch,6Ch              ; 7964
        db 6Eh,65h,70h,6Eh              ; 7968
        db 6Ch,6Bh,6Eh,6Ch              ; 796C
        db 65h,7Bh,7Ch,71h              ; 7970  메타타일 41h
        db 62h,7Dh,7Eh,6Eh              ; 7974
        db 6Eh,7Fh,79h,6Eh              ; 7978
        db 6Ch,81h,6Dh,6Ch              ; 797C
        db 5Bh,58h,59h,5Ah              ; 7980  메타타일 42h
        db 77h,78h,79h,61h              ; 7984
        db 68h,65h,6Ah,6Eh              ; 7988
        db 6Fh,6Bh,6Eh,65h              ; 798C
        db 5Bh,58h,75h,5Ah              ; 7990  메타타일 43h
        db 62h,6Ch,6Dh,6Eh              ; 7994
        db 68h,65h,6Ah,6Eh              ; 7998
        db 6Fh,6Bh,6Eh,65h              ; 799C
        db 5Bh,58h,59h,5Ah              ; 79A0  메타타일 44h
        db 77h,78h,79h,5Ah              ; 79A4
        db 6Eh,65h,66h,67h              ; 79A8
        db 6Ch,6Bh,6Ah,51h              ; 79AC
        db 5Bh,58h,75h,5Ah              ; 79B0  메타타일 45h
        db 62h,6Ch,6Dh,6Eh              ; 79B4
        db 6Eh,65h,66h,67h              ; 79B8
        db 6Ch,6Bh,6Ah,51h              ; 79BC
        db 5Bh,58h,75h,5Ah              ; 79C0  메타타일 46h
        db 77h,78h,79h,61h              ; 79C4
        db 6Eh,65h,6Ah,6Eh              ; 79C8
        db 6Ch,6Bh,6Eh,65h              ; 79CC
        db 5Bh,58h,75h,5Ah              ; 79D0  메타타일 47h
        db 6Eh,6Ch,6Dh,6Eh              ; 79D4
        db 6Eh,65h,6Ah,6Eh              ; 79D8
        db 6Ch,6Bh,6Eh,65h              ; 79DC
        db 47h,70h,7Ch,85h              ; 79E0  메타타일 48h
        db 48h,6Eh,6Ch,4Fh              ; 79E4
        db 49h,65h,66h,4Eh              ; 79E8
        db 6Fh,6Bh,6Ah,4Dh              ; 79EC
        db 66h,70h,7Ch,4Eh              ; 79F0  메타타일 49h
        db 6Ah,6Eh,6Ch,4Fh              ; 79F4
        db 6Eh,65h,66h,4Eh              ; 79F8
        db 6Ch,6Bh,6Ah,4Dh              ; 79FC
        db 65h,7Bh,7Ch,4Eh              ; 7A00  메타타일 4Ah
        db 6Bh,7Dh,7Eh,4Fh              ; 7A04
        db 70h,7Fh,80h,4Eh              ; 7A08
        db 6Eh,81h,6Ah,4Dh              ; 7A0C
        db 47h,70h,65h,65h              ; 7A10  메타타일 4Bh
        db 48h,6Eh,6Ch,6Bh              ; 7A14
        db 49h,65h,66h,70h              ; 7A18
        db 6Fh,6Bh,6Ah,6Eh              ; 7A1C
        db 47h,7Bh,6Ch,6Eh              ; 7A20  메타타일 4Ch
        db 48h,7Dh,7Eh,6Ch              ; 7A24
        db 49h,7Fh,79h,66h              ; 7A28
        db 6Fh,81h,6Dh,6Ah              ; 7A2C
        db 53h,70h,6Eh,65h              ; 7A30  메타타일 4Dh
        db 6Fh,6Eh,6Ch,6Bh              ; 7A34
        db 53h,70h,66h,70h              ; 7A38
        db 6Fh,6Eh,6Ch,6Bh              ; 7A3C
        db 6Eh,66h,70h,6Ch              ; 7A40  메타타일 4Eh
        db 6Bh,6Ah,6Eh,6Ch              ; 7A44
        db 70h,6Eh,65h,66h              ; 7A48
        db 6Eh,6Ch,6Bh,6Ah              ; 7A4C
        db 65h,7Bh,6Ch,6Eh              ; 7A50  메타타일 4Fh
        db 6Bh,7Dh,7Eh,6Ch              ; 7A54
        db 70h,7Fh,80h,66h              ; 7A58
        db 6Eh,81h,6Dh,6Ah              ; 7A5C
        db 5Bh,58h,59h,5Ah              ; 7A60  메타타일 50h
        db 77h,78h,79h,6Eh              ; 7A64
        db 67h,6Ch,65h,54h              ; 7A68
        db 55h,82h,83h,56h              ; 7A6C
        db 5Bh,58h,75h,5Ah              ; 7A70  메타타일 51h
        db 70h,69h,65h,6Eh              ; 7A74
        db 67h,6Ch,65h,54h              ; 7A78
        db 55h,82h,83h,56h              ; 7A7C
        db 11h,01h,0Bh,23h              ; 7A80  메타타일 52h
        db 22h,01h,0Ch,24h              ; 7A84
        db 32h,06h,0Bh,23h              ; 7A88
        db 33h,12h,01h,26h              ; 7A8C
        db 32h,11h,0Bh,23h              ; 7A90  메타타일 53h
        db 33h,12h,0Ch,24h              ; 7A94
        db 32h,11h,0Bh,23h              ; 7A98
        db 33h,12h,01h,26h              ; 7A9C
        db 32h,11h,0Bh,23h              ; 7AA0  메타타일 54h
        db 33h,12h,0Ch,24h              ; 7AA4
        db 32h,11h,0Bh,23h              ; 7AA8
        db 3Ah,01h,01h,26h              ; 7AAC
        db 11h,01h,0Bh,23h              ; 7AB0  메타타일 55h
        db 12h,01h,0Ch,24h              ; 7AB4
        db 11h,01h,0Bh,23h              ; 7AB8
        db 13h,01h,07h,24h              ; 7ABC
        db 0C1h,0C1h,0C1h,0C1h          ; 7AC0  메타타일 56h
        db 0C2h,0C2h,0C2h,0C2h          ; 7AC4
        db 0C8h,0C3h,0C4h,0CBh          ; 7AC8
        db 0C9h,0C5h,0C5h,0CCh          ; 7ACC
        db 0CAh,0C6h,0C7h,0C0h          ; 7AD0  메타타일 57h
        db 05h,01h,01h,08h              ; 7AD4
        db 01h,01h,02h,01h              ; 7AD8
        db 02h,01h,01h,01h              ; 7ADC
        db 0CAh,0C6h,0C7h,0C0h          ; 7AE0  메타타일 58h
        db 12h,01h,01h,04h              ; 7AE4
        db 11h,01h,02h,01h              ; 7AE8
        db 13h,02h,01h,01h              ; 7AEC
        db 0CAh,0C6h,0C7h,0C0h          ; 7AF0  메타타일 59h
        db 05h,01h,0Bh,20h              ; 7AF4
        db 01h,01h,0Ch,25h              ; 7AF8
        db 01h,01h,01h,26h              ; 7AFC
        db 6Eh,66h,0ECh,0DAh            ; 7B00  메타타일 5Ah
        db 6Bh,6Ah,0EDh,0DBh            ; 7B04
        db 70h,6Eh,0F4h,0DEh            ; 7B08
        db 6Eh,6Ch,6Bh,0E0h             ; 7B0C
        db 0DAh,0CEh,0CEh,0CEh          ; 7B10  메타타일 5Bh
        db 0DBh,0D1h,0CFh,0D0h          ; 7B14
        db 0DFh,0E9h,0D4h,0D2h          ; 7B18
        db 0E1h,0D1h,0D5h,00h           ; 7B1C
        db 0CEh,0CEh,0CEh,0DAh          ; 7B20  메타타일 5Ch
        db 0CFh,0D1h,0CFh,0DCh          ; 7B24
        db 0D2h,0D7h,0E9h,0DEh          ; 7B28
        db 00h,0D8h,0D1h,0E6h           ; 7B2C
        db 0DAh,0EEh,6Eh,65h            ; 7B30  메타타일 5Dh
        db 0DBh,0EFh,6Ch,6Bh            ; 7B34
        db 0DFh,0F5h,66h,70h            ; 7B38
        db 0E1h,6Bh,6Dh,6Eh             ; 7B3C
        db 6Eh,66h,70h,0E2h             ; 7B40  메타타일 5Eh
        db 6Bh,6Ah,6Eh,0E3h             ; 7B44
        db 70h,6Eh,65h,0E4h             ; 7B48
        db 6Eh,6Ch,6Bh,0E5h             ; 7B4C
        db 0E1h,0EAh,0D6h,0D3h          ; 7B50  메타타일 5Fh
        db 0E1h,01h,01h,01h             ; 7B54
        db 0E1h,01h,02h,01h             ; 7B58
        db 0E1h,01h,01h,02h             ; 7B5C
        db 0D3h,0D9h,0EBh,0E5h          ; 7B60  메타타일 60h
        db 01h,01h,0Ch,0E3h             ; 7B64
        db 01h,02h,0Bh,0E4h             ; 7B68
        db 01h,01h,01h,0E5h             ; 7B6C
        db 0E1h,70h,6Eh,65h             ; 7B70  메타타일 61h
        db 0E1h,6Eh,6Ch,6Bh             ; 7B74
        db 0E1h,65h,66h,70h             ; 7B78
        db 0E1h,6Bh,6Ah,6Eh             ; 7B7C
        db 6Eh,66h,70h,0E7h             ; 7B80  메타타일 62h
        db 6Bh,6Ah,6Ch,0F0h             ; 7B84
        db 70h,6Eh,7Ch,4Eh              ; 7B88
        db 6Eh,6Ch,6Ch,4Fh              ; 7B8C
        db 0E8h,01h,01h,01h             ; 7B90  메타타일 63h
        db 0F1h,01h,02h,01h             ; 7B94
        db 11h,01h,01h,01h              ; 7B98
        db 13h,02h,01h,01h              ; 7B9C
        db 01h,01h,01h,0E7h             ; 7BA0  메타타일 64h
        db 01h,02h,0Bh,0F2h             ; 7BA4
        db 01h,01h,0Ch,25h              ; 7BA8
        db 02h,01h,01h,26h              ; 7BAC
        db 0E1h,7Bh,6Ch,6Eh             ; 7BB0  메타타일 65h
        db 0F3h,7Dh,7Eh,6Ch             ; 7BB4
        db 49h,7Fh,79h,66h              ; 7BB8
        db 6Fh,81h,6Dh,6Ah              ; 7BBC

; ---- map_metatiles_group5   7BC0h-7EAFh  (파일 15BC0h, 752바이트)
; 지역 묶음 5의 메타타일 47개. 하나가 4x4 타일(16바이트, 위에서 아래로 네 줄)이다.
; 읽는 곳: 맵 줄 그리기(59E5h).
map_metatiles_group5:
        db 03h,04h,05h,06h              ; 7BC0  메타타일 00h
        db 07h,08h,09h,0Ah              ; 7BC4
        db 0Bh,0Ch,0Dh,0Eh              ; 7BC8
        db 0Fh,1Dh,1Eh,1Fh              ; 7BCC
        db 10h,11h,12h,13h              ; 7BD0  메타타일 01h
        db 14h,15h,16h,17h              ; 7BD4
        db 18h,19h,1Ah,1Bh              ; 7BD8
        db 1Ch,20h,21h,22h              ; 7BDC
        db 3Ah,39h,38h,37h              ; 7BE0  메타타일 02h
        db 3Eh,3Dh,3Ch,3Bh              ; 7BE4
        db 42h,41h,40h,3Fh              ; 7BE8
        db 53h,52h,51h,43h              ; 7BEC
        db 47h,46h,45h,44h              ; 7BF0  메타타일 03h
        db 4Bh,4Ah,49h,48h              ; 7BF4
        db 4Fh,4Eh,4Dh,4Ch              ; 7BF8
        db 56h,55h,54h,50h              ; 7BFC
        db 86h,0A7h,0A1h,7Ch            ; 7C00  메타타일 04h
        db 7Dh,0A5h,9Fh,73h             ; 7C04
        db 86h,0A7h,0A1h,7Ch            ; 7C08
        db 7Dh,0A5h,9Fh,73h             ; 7C0C
        db 90h,91h,0A1h,7Ch             ; 7C10  메타타일 05h
        db 9Ah,9Bh,9Fh,73h              ; 7C14
        db 92h,96h,0A1h,7Ch             ; 7C18
        db 97h,92h,9Fh,73h              ; 7C1C
        db 86h,0A7h,92h,93h             ; 7C20  메타타일 06h
        db 7Dh,0A5h,9Ch,92h             ; 7C24
        db 86h,0A7h,90h,91h             ; 7C28
        db 7Dh,0A5h,98h,99h             ; 7C2C
        db 72h,0A7h,92h,93h             ; 7C30  메타타일 07h
        db 71h,0A5h,9Ch,92h             ; 7C34
        db 9Dh,9Dh,90h,91h              ; 7C38
        db 97h,92h,98h,99h              ; 7C3C
        db 86h,0A7h,0A1h,73h            ; 7C40  메타타일 08h
        db 7Dh,0A5h,9Fh,70h             ; 7C44
        db 86h,0A7h,9Dh,9Eh             ; 7C48
        db 7Dh,0A5h,98h,0A0h            ; 7C4C
        db 90h,0A3h,7Bh,27h             ; 7C50  메타타일 09h
        db 9Ah,0A4h,73h,26h             ; 7C54
        db 92h,0A0h,74h,28h             ; 7C58
        db 97h,0A2h,75h,23h             ; 7C5C
        db 90h,91h,0A1h,73h             ; 7C60  메타타일 0Ah
        db 9Ah,9Bh,9Fh,70h              ; 7C64
        db 92h,96h,9Dh,9Eh              ; 7C68
        db 97h,92h,98h,90h              ; 7C6C
        db 72h,0A7h,0A1h,7Ch            ; 7C70  메타타일 0Bh
        db 71h,0A5h,9Fh,73h             ; 7C74
        db 9Dh,9Dh,0A1h,7Ch             ; 7C78
        db 97h,92h,9Fh,73h              ; 7C7C
        db 2Eh,2Fh,30h,01h              ; 7C80  메타타일 0Ch
        db 2Ah,2Bh,2Ch,02h              ; 7C84
        db 9Dh,9Eh,9Dh,9Eh              ; 7C88
        db 97h,92h,98h,90h              ; 7C8C
        db 5Bh,85h,0A9h,93h             ; 7C90  메타타일 0Dh
        db 5Ah,7Dh,0AAh,92h             ; 7C94
        db 5Ch,7Eh,0A6h,91h             ; 7C98
        db 57h,7Fh,0A8h,99h             ; 7C9C
        db 90h,91h,92h,93h              ; 7CA0  메타타일 0Eh
        db 9Ah,94h,95h,92h              ; 7CA4
        db 92h,96h,90h,91h              ; 7CA8
        db 97h,92h,98h,99h              ; 7CAC
        db 90h,91h,92h,93h              ; 7CB0  메타타일 0Fh
        db 9Ah,9Bh,9Ch,92h              ; 7CB4
        db 92h,96h,90h,91h              ; 7CB8
        db 97h,92h,98h,99h              ; 7CBC
        db 10h,36h,32h,29h              ; 7CC0  메타타일 10h
        db 14h,15h,16h,17h              ; 7CC4
        db 18h,19h,1Ah,1Bh              ; 7CC8
        db 1Ch,20h,21h,22h              ; 7CCC
        db 03h,35h,24h,25h              ; 7CD0  메타타일 11h
        db 07h,08h,09h,0Ah              ; 7CD4
        db 0Bh,0Ch,0Dh,0Eh              ; 7CD8
        db 0Fh,1Dh,1Eh,1Fh              ; 7CDC
        db 5Dh,66h,6Ah,44h              ; 7CE0  메타타일 12h
        db 4Bh,4Ah,49h,48h              ; 7CE4
        db 4Fh,4Eh,4Dh,4Ch              ; 7CE8
        db 56h,55h,54h,50h              ; 7CEC
        db 59h,58h,69h,37h              ; 7CF0  메타타일 13h
        db 3Eh,3Dh,3Ch,3Bh              ; 7CF4
        db 42h,41h,40h,3Fh              ; 7CF8
        db 53h,52h,51h,43h              ; 7CFC
        db 2Eh,2Fh,30h,31h              ; 7D00  메타타일 14h
        db 2Ah,2Bh,33h,34h              ; 7D04
        db 9Eh,9Dh,76h,77h              ; 7D08
        db 97h,92h,0A1h,73h             ; 7D0C
        db 90h,91h,0A1h,7Ah             ; 7D10  메타타일 15h
        db 9Ah,9Bh,9Fh,79h              ; 7D14
        db 92h,96h,9Dh,9Dh              ; 7D18
        db 97h,92h,91h,92h              ; 7D1C
        db 65h,64h,63h,62h              ; 7D20  메타타일 16h
        db 61h,60h,5Fh,5Eh              ; 7D24
        db 9Dh,9Eh,9Dh,9Eh              ; 7D28
        db 97h,92h,98h,90h              ; 7D2C
        db 65h,64h,63h,62h              ; 7D30  메타타일 17h
        db 68h,67h,5Fh,5Eh              ; 7D34
        db 81h,80h,9Dh,9Eh              ; 7D38
        db 7Dh,0A7h,98h,90h             ; 7D3C
        db 84h,0A7h,98h,99h             ; 7D40  메타타일 18h
        db 83h,0A5h,92h,92h             ; 7D44
        db 9Dh,9Eh,9Ch,92h              ; 7D48
        db 9Ah,9Bh,9Ch,92h              ; 7D4C
        db 97h,92h,98h,99h              ; 7D50  메타타일 19h
        db 90h,91h,92h,93h              ; 7D54
        db 9Ah,9Bh,9Ch,92h              ; 7D58
        db 92h,96h,90h,91h              ; 7D5C
        db 90h,91h,99h,78h              ; 7D60  메타타일 1Ah
        db 9Ah,94h,9Fh,73h              ; 7D64
        db 92h,96h,0A1h,7Ch             ; 7D68
        db 97h,92h,9Fh,73h              ; 7D6C
        db 82h,91h,92h,93h              ; 7D70  메타타일 1Bh
        db 7Dh,0A5h,9Ch,92h             ; 7D74
        db 86h,0A7h,90h,90h             ; 7D78
        db 7Dh,0A5h,98h,99h             ; 7D7C
        db 86h,0A7h,99h,78h             ; 7D80  메타타일 1Ch
        db 7Dh,0A5h,9Fh,73h             ; 7D84
        db 86h,0A7h,0A1h,7Ch            ; 7D88
        db 7Dh,0A5h,9Fh,73h             ; 7D8C
        db 82h,97h,0A1h,7Ch             ; 7D90  메타타일 1Dh
        db 7Dh,0A5h,9Fh,73h             ; 7D94
        db 86h,0A7h,0A1h,7Ch            ; 7D98
        db 7Dh,0A5h,9Fh,73h             ; 7D9C
        db 82h,9Bh,99h,78h              ; 7DA0  메타타일 1Eh
        db 7Dh,0A5h,9Fh,73h             ; 7DA4
        db 86h,0A7h,0A1h,7Ch            ; 7DA8
        db 7Dh,0A5h,9Fh,73h             ; 7DAC
        db 72h,0A7h,0A1h,73h            ; 7DB0  메타타일 1Fh
        db 71h,0A5h,9Fh,70h             ; 7DB4
        db 9Dh,9Dh,9Dh,9Eh              ; 7DB8
        db 97h,92h,98h,90h              ; 7DBC
        db 3Ah,39h,0ECh,0DAh            ; 7DC0  메타타일 20h
        db 3Eh,3Dh,0EDh,0DBh            ; 7DC4
        db 42h,41h,0F4h,0DEh            ; 7DC8
        db 53h,52h,51h,0E0h             ; 7DCC
        db 0DAh,0CEh,0CEh,0CEh          ; 7DD0  메타타일 21h
        db 0DBh,0D1h,0CFh,0D0h          ; 7DD4
        db 0DFh,0E9h,0D4h,0D2h          ; 7DD8
        db 0E1h,0D1h,0D5h,00h           ; 7DDC
        db 0CEh,0CEh,0CEh,0DAh          ; 7DE0  메타타일 22h
        db 0CFh,0D1h,0CFh,0DCh          ; 7DE4
        db 0D2h,0D7h,0E9h,0DEh          ; 7DE8
        db 00h,0D8h,0D1h,0E6h           ; 7DEC
        db 0DAh,0EEh,05h,06h            ; 7DF0  메타타일 23h
        db 0CFh,0EFh,09h,0Ah            ; 7DF4
        db 0DFh,0F5h,0Dh,0Eh            ; 7DF8
        db 0E1h,1Dh,1Eh,1Fh             ; 7DFC
        db 47h,46h,45h,0E2h             ; 7E00  메타타일 24h
        db 4Bh,4Ah,49h,0E3h             ; 7E04
        db 4Fh,4Eh,4Dh,0E4h             ; 7E08
        db 56h,55h,54h,0E5h             ; 7E0C
        db 0E1h,0EAh,0D6h,0D3h          ; 7E10  메타타일 25h
        db 0E1h,0A5h,92h,93h            ; 7E14
        db 0E1h,0A7h,9Ch,92h            ; 7E18
        db 0E1h,0A5h,90h,91h            ; 7E1C
        db 0D3h,0D9h,0EBh,0E5h          ; 7E20  메타타일 26h
        db 90h,91h,9Fh,0E3h             ; 7E24
        db 9Ah,9Bh,0A1h,0E4h            ; 7E28
        db 92h,96h,9Fh,0E5h             ; 7E2C
        db 0E1h,11h,12h,13h             ; 7E30  메타타일 27h
        db 0E1h,15h,16h,17h             ; 7E34
        db 0E1h,19h,1Ah,1Bh             ; 7E38
        db 0E1h,20h,21h,22h             ; 7E3C
        db 3Ah,39h,38h,0E7h             ; 7E40  메타타일 28h
        db 3Eh,3Dh,3Ch,0F0h             ; 7E44
        db 42h,41h,40h,3Fh              ; 7E48
        db 53h,52h,51h,43h              ; 7E4C
        db 0E8h,0A7h,98h,99h            ; 7E50  메타타일 29h
        db 0F1h,0A5h,92h,93h            ; 7E54
        db 86h,0A7h,9Ch,92h             ; 7E58
        db 7Dh,0A5h,90h,91h             ; 7E5C
        db 97h,92h,0A1h,0E7h            ; 7E60  메타타일 2Ah
        db 90h,91h,9Fh,0F2h             ; 7E64
        db 9Ah,9Bh,0A1h,7Ch             ; 7E68
        db 92h,96h,9Fh,73h              ; 7E6C
        db 0E8h,04h,05h,06h             ; 7E70  메타타일 2Bh
        db 0F3h,08h,09h,0Ah             ; 7E74
        db 0Bh,0Ch,0Dh,0Eh              ; 7E78
        db 0Fh,1Dh,1Eh,1Fh              ; 7E7C
        db 0C1h,0C1h,0C1h,0C1h          ; 7E80  메타타일 2Ch
        db 0C2h,0C2h,0C2h,0C2h          ; 7E84
        db 0C8h,0C3h,0C4h,0CBh          ; 7E88
        db 0C9h,0C5h,0C5h,0CCh          ; 7E8C
        db 0CAh,0C6h,0C7h,0C0h          ; 7E90  메타타일 2Dh
        db 9Dh,9Eh,9Dh,9Eh              ; 7E94
        db 92h,96h,90h,91h              ; 7E98
        db 97h,92h,98h,99h              ; 7E9C
        db 0CAh,0C6h,0C7h,0C0h          ; 7EA0  메타타일 2Eh
        db 9Dh,9Eh,9Dh,00h              ; 7EA4
        db 92h,96h,0A1h,7Ch             ; 7EA8
        db 97h,92h,9Fh,73h              ; 7EAC

; ---- map_metatiles_group6_7   7EB0h-7FBFh  (파일 15EB0h, 272바이트)
; 지역 묶음 6, 7의 메타타일 17개. 하나가 4x4 타일(16바이트, 위에서 아래로 네 줄)이다.
; 읽는 곳: 맵 줄 그리기(59E5h).
map_metatiles_group6_7:
        db 01h,02h,09h,0Ah              ; 7EB0  메타타일 00h
        db 03h,04h,0Bh,0Ch              ; 7EB4
        db 05h,06h,0Dh,0Eh              ; 7EB8
        db 07h,08h,0Fh,10h              ; 7EBC
        db 01h,02h,09h,0Ah              ; 7EC0  메타타일 01h
        db 03h,04h,0Bh,0Ch              ; 7EC4
        db 11h,12h,15h,16h              ; 7EC8
        db 13h,14h,17h,18h              ; 7ECC
        db 19h,02h,09h,0Ah              ; 7ED0  메타타일 02h
        db 03h,04h,0Bh,0Ch              ; 7ED4
        db 05h,06h,0Dh,0Eh              ; 7ED8
        db 07h,08h,0Fh,10h              ; 7EDC
        db 30h,31h,32h,33h              ; 7EE0  메타타일 03h
        db 34h,35h,36h,37h              ; 7EE4
        db 38h,39h,3Ah,3Bh              ; 7EE8
        db 3Ch,3Dh,3Eh,3Fh              ; 7EEC
        db 48h,48h,48h,48h              ; 7EF0  메타타일 04h
        db 44h,42h,40h,47h              ; 7EF4
        db 38h,39h,3Ah,3Bh              ; 7EF8
        db 3Ch,3Dh,3Eh,3Fh              ; 7EFC
        db 30h,31h,22h,23h              ; 7F00  메타타일 05h
        db 34h,35h,24h,25h              ; 7F04
        db 38h,39h,3Ah,43h              ; 7F08
        db 3Ch,3Dh,3Eh,21h              ; 7F0C
        db 30h,31h,32h,33h              ; 7F10  메타타일 06h
        db 20h,35h,36h,37h              ; 7F14
        db 46h,26h,27h,3Ah              ; 7F18
        db 3Bh,28h,29h,3Fh              ; 7F1C
        db 30h,31h,32h,33h              ; 7F20  메타타일 07h
        db 34h,35h,36h,37h              ; 7F24
        db 26h,27h,39h,3Ah              ; 7F28
        db 28h,29h,3Eh,3Fh              ; 7F2C
        db 30h,31h,32h,33h              ; 7F30  메타타일 08h
        db 34h,35h,36h,37h              ; 7F34
        db 38h,39h,2Bh,2Ah              ; 7F38
        db 3Ch,3Dh,2Dh,2Ch              ; 7F3C
        db 30h,31h,32h,33h              ; 7F40  메타타일 09h
        db 20h,35h,36h,37h              ; 7F44
        db 46h,39h,3Ah,3Bh              ; 7F48
        db 3Ch,3Dh,3Eh,3Fh              ; 7F4C
        db 48h,48h,48h,48h              ; 7F50  메타타일 0Ah
        db 44h,42h,40h,41h              ; 7F54
        db 37h,38h,39h,43h              ; 7F58
        db 3Ch,3Dh,3Eh,21h              ; 7F5C
        db 30h,31h,32h,45h              ; 7F60  메타타일 0Bh
        db 34h,35h,36h,41h              ; 7F64
        db 38h,39h,3Ah,43h              ; 7F68
        db 3Ch,3Dh,3Eh,21h              ; 7F6C
        db 30h,31h,32h,33h              ; 7F70  메타타일 0Ch
        db 34h,35h,36h,41h              ; 7F74
        db 38h,39h,3Ah,43h              ; 7F78
        db 3Ch,3Dh,3Eh,21h              ; 7F7C
        db 65h,53h,53h,53h              ; 7F80  메타타일 0Dh
        db 66h,54h,55h,56h              ; 7F84
        db 5Eh,63h,69h,51h              ; 7F88
        db 5Fh,5Dh,68h,48h              ; 7F8C
        db 53h,53h,53h,6Ch              ; 7F90  메타타일 0Eh
        db 55h,56h,54h,6Dh              ; 7F94
        db 51h,70h,57h,64h              ; 7F98
        db 48h,6Fh,58h,61h              ; 7F9C
        db 5Fh,5Dh,6Ah,52h              ; 7FA0  메타타일 0Fh
        db 5Fh,5Ch,48h,48h              ; 7FA4
        db 60h,5Bh,48h,48h              ; 7FA8
        db 72h,67h,48h,48h              ; 7FAC
        db 52h,71h,59h,61h              ; 7FB0  메타타일 10h
        db 48h,48h,58h,61h              ; 7FB4
        db 48h,48h,5Ah,62h              ; 7FB8
        db 48h,48h,6Eh,6Bh              ; 7FBC

; ---- map_blocks_area00   7FC0h-7FFFh  (파일 15FC0h, 64바이트)
; 구역 0의 맵 블록. 한 줄이 블록 하나 = 가로로 놓인 메타타일 번호 8개(32타일 폭).
map_blocks_area00:
        db 3Eh,0Ah,00h,01h,00h,03h,0Dh,3Fh      ; 7FC0  블록 00h
        db 3Eh,0Ch,01h,00h,01h,00h,16h,3Bh      ; 7FC8  블록 01h
        db 3Eh,0Ah,02h,01h,00h,01h,19h,37h      ; 7FD0  블록 02h
        db 3Eh,0Ch,03h,00h,01h,00h,19h,3Bh      ; 7FD8  블록 03h
        db 3Eh,0Ah,00h,01h,00h,02h,0Dh,3Fh      ; 7FE0  블록 04h
        db 3Ah,1Dh,03h,00h,01h,00h,0Bh,3Fh      ; 7FE8  블록 05h
        db 36h,1Dh,00h,01h,00h,01h,0Dh,3Fh      ; 7FF0  블록 06h
        db 3Eh,0Ch,01h,00h,01h,02h,0Bh,3Fh      ; 7FF8  블록 07h

; ---- 뱅크 10 끝
