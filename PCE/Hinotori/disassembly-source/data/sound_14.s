; =============================================================================================
; 원본 뱅크 14: 사운드 표와 시퀀스
; 물리 뱅크 74, CPU $8000에 올려 읽는다. 시퀀스 안의 주소가 절대 주소라서 원본과 같은 자리에 통째로 둔다.
; 줄 끝 주석 = 원본의 CPU 주소와 설명. 시퀀스 해석은 kernel/sound.s의 드라이버가 한다.
; 앞쪽의 그림·자막과 Z80 드라이버 코드(Z80 명령이 적힌 줄)는 PC 엔진에서 실행하거나 읽지 않는다.
; =============================================================================================

.scope sound_14
.org $8000                      ; 라벨이 실행할 때의 주소를 갖게 한다

; 다른 뱅크에 있는 시퀀스의 주소
snd_seq_15 = $A05A
snd_seq_16 = $A08B
snd_seq_17 = $A08C
snd_seq_18 = $A0C5
snd_seq_19 = $A0F4
snd_seq_1A = $A135
snd_seq_1B = $A1A2
snd_seq_1C = $A1A3
snd_seq_1D = $A1B6
snd_seq_1E = $A1EB
snd_seq_1F = $A23B
snd_seq_20 = $A258
snd_seq_21 = $A287
snd_seq_23 = $A2B8
snd_seq_24 = $BF49
snd_seq_25 = $A33C
snd_seq_26 = $A349
snd_seq_27 = $A34A
snd_seq_28 = $A3D9
snd_seq_29 = $A464
snd_seq_2A = $A491
snd_seq_2B = $A500
snd_seq_2C = $A519
snd_seq_2D = $A51A
snd_seq_30 = $A51B
snd_seq_31 = $A547
snd_seq_32 = $A5B1
snd_seq_33 = $A5B2
snd_seq_34 = $A621
snd_seq_35 = $A65A
snd_seq_36 = $A65B
snd_seq_37 = $A68A
snd_seq_38 = $A833
snd_seq_39 = $AA4B
snd_seq_3A = $AC35
snd_seq_3B = $AD88
snd_seq_3C = $AE12
snd_seq_3D = $AF4E
snd_seq_3E = $AFBB
snd_seq_3F = $B054
snd_seq_40 = $B103
snd_seq_41 = $B1D6
snd_seq_42 = $B237
snd_seq_43 = $B2C4
snd_seq_44 = $B33E
snd_seq_45 = $B3B6
snd_seq_46 = $B421
snd_seq_47 = $B4CC
snd_seq_48 = $B5AB
snd_seq_49 = $B48F
snd_seq_4A = $B55B
snd_seq_4B = $B619
snd_seq_4C = $B6A2
snd_seq_4F = $B6AE
snd_seq_50 = $B71D
snd_seq_51 = $B790
snd_seq_54 = $B807
snd_seq_55 = $B884
snd_seq_56 = $B8BF
snd_seq_58 = $B9BC
snd_seq_59 = $B8F0
snd_seq_61 = $B936
snd_seq_62 = $B977
snd_seq_63 = $B998
snd_seq_65 = $BA4B
snd_seq_66 = $BAA2
snd_seq_67 = $BACF
snd_seq_68 = $BBD6
snd_seq_69 = $BCCD
snd_seq_6A = $BE12
snd_seq_6B = $BE37
snd_seq_6C = $BE65
snd_seq_6D = $BE8D
snd_seq_6E = $BECC
snd_seq_6F = $BF02
snd_seq_70 = $BF2D
snd_seq_71 = $BF3B

; ---- 앞 뱅크에서 이어지는 부분   8000h-8012h  (원본 파일 1C000h, 19바이트)
; 8x8 타일 그림, 1bpp. 공통 타일 스크립트(tilescript_common)가 읽는 그림 네 묶음이 이어져 있다.
; 8000h는 뱅크 13 tiles_b13_7F4B의 뒷부분이고, 800Bh, 804Bh, 810Bh에서 새 묶음이 시작된다.
; 앞 묶음의 마지막 타일 1개가 다음 묶음의 첫 타일과 겹친다(800Bh, 804Bh, 810Bh의 8바이트).
; 읽는 루틴: 뱅크 0 tile_script_run(54CCh). 창 6000h-BFFFh에 연속된 뱅크를 열어 두므로 뱅크 경계를 넘어 읽힌다.
    .incbin "data/bin/sound_bank/b14_8000_tiles_1bpp.bin" ; 8000

tiles_b14_800B:
    .incbin "data/bin/sound_bank/b14_800B_tiles_1bpp.bin" ; 800B  공통 타일 58h부터 9개의 시작. 앞 묶음(타일 40h부터 25개)의 마지막 타일이기도 함
    .incbin "data/bin/sound_bank/b14_8013_tiles_1bpp.bin" ; 8013

tiles_b14_804B:
    .incbin "data/bin/sound_bank/b14_804B_tiles_1bpp.bin" ; 804B  공통 타일 60h부터 25개의 시작
    .incbin "data/bin/sound_bank/b14_8053_tiles_1bpp.bin" ; 8053

tiles_b14_810B:
    .incbin "data/bin/sound_bank/b14_810B_tiles_1bpp.bin" ; 810B  공통 타일 78h부터 8개의 시작
    .incbin "data/bin/sound_bank/b14_8113_tiles_1bpp.bin" ; 8113

; ---- 자료   814Bh-819Ah  (원본 파일 1C14Bh, 80바이트)
; 읽는 코드나 표를 찾지 못한 80바이트 (용도 미확인). 타일 스크립트, 표, 사운드 번호 어디에서도 가리키지 않는다.
    .byte $10,$1C,$19,$FF,$18,$FF,$DB,$FF,$DA,$FE,$98,$1A,$FF,$18,$18,$10 ; 814B
    .byte $00,$18,$38,$36,$63,$C1,$FF,$00,$FF,$D5,$D5,$FF,$D5,$D5,$D7,$83 ; 815B
    .byte $00,$04,$3E,$04,$0C,$C8,$9E,$06,$86,$96,$BC,$AC,$8C,$8F,$9B,$A0 ; 816B
    .byte $00,$C0,$FF,$C1,$D5,$DD,$D5,$D5,$D5,$DD,$C1,$FF,$81,$00,$FF,$FF ; 817B
    .byte $00,$80,$C0,$80,$80,$80,$80,$80,$80,$80,$80,$80,$00,$00,$E0,$C0 ; 818B

; ---- 자료   819Bh-81AAh  (원본 파일 1C19Bh, 16바이트)
; 00h로 채워진 빈 영역 16바이트. 읽는 코드나 표를 찾지 못했다.
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 819B  00h 채움

; ---- tiles_b14_81AB   81ABh-830Ah  (원본 파일 1C1ABh, 352바이트)
; 8x8 타일 그림, 2bpp, 22개. 타일 스크립트가 가리키는 원본이다.
; 쓰는 곳: 엔딩 그림 1의 타일 01h부터 22개.
tiles_b14_81AB:
    .incbin "data/bin/sound_bank/b14_81AB_tiles_2bpp.bin" ; 81AB

; ---- tiles_b14_830B   830Bh-86DAh  (원본 파일 1C30Bh, 976바이트)
; 8x8 타일 그림, 2bpp, 61개. 타일 스크립트가 가리키는 원본이다.
; 쓰는 곳: 엔딩 그림 1의 타일 17h부터 61개.
tiles_b14_830B:
    .incbin "data/bin/sound_bank/b14_830B_tiles_2bpp.bin" ; 830B

; ---- tiles_b14_86DB   86DBh-8A7Ah  (원본 파일 1C6DBh, 928바이트)
; 8x8 타일 그림, 2bpp, 58개. 타일 스크립트가 가리키는 원본이다.
; 쓰는 곳: 엔딩 그림 1의 타일 54h부터 58개.
tiles_b14_86DB:
    .incbin "data/bin/sound_bank/b14_86DB_tiles_2bpp.bin" ; 86DB

; ---- tiles_b14_8A7B   8A7Bh-8ADAh  (원본 파일 1CA7Bh, 96바이트)
; 8x8 타일 그림, 3bpp, 4개. 타일 스크립트가 가리키는 원본이다.
; 쓰는 곳: 스테이지 공용 타일 1의 타일 02h부터 4개.
tiles_b14_8A7B:
    .incbin "data/bin/sound_bank/b14_8A7B_tiles_3bpp.bin" ; 8A7B

; ---- tiles_b14_8ADB   8ADBh-8B3Ah  (원본 파일 1CADBh, 96바이트)
; 8x8 타일 그림, 3bpp, 4개. 타일 스크립트가 가리키는 원본이다.
; 쓰는 곳: 스테이지 공용 타일 1의 타일 20h부터 4개와 24h부터 4개. 같은 그림을 두 번 쓴다.
tiles_b14_8ADB:
    .incbin "data/bin/sound_bank/b14_8ADB_tiles_3bpp.bin" ; 8ADB

; ---- tiles_b14_8B3B   8B3Bh-8B6Ah  (원본 파일 1CB3Bh, 48바이트)
; 8x8 타일 그림, 3bpp, 2개. 타일 스크립트가 가리키는 원본이다.
; 쓰는 곳: 스테이지 공용 타일 1의 타일 25h부터 2개.
tiles_b14_8B3B:
    .incbin "data/bin/sound_bank/b14_8B3B_tiles_3bpp.bin" ; 8B3B

; ---- tiles_b14_8B6B   8B6Bh-8B82h  (원본 파일 1CB6Bh, 24바이트)
; 8x8 타일 그림, 3bpp. 타일 스크립트는 여기서 4개(96바이트, 8BCAh까지)를 읽는다. 이 블록은 그 첫 타일이다.
; 쓰는 곳: 스테이지 공용 타일 1의 타일 40h부터 4개와 44h부터 4개.
tiles_b14_8B6B:
    .incbin "data/bin/sound_bank/b14_8B6B_tiles_3bpp.bin" ; 8B6B

; ---- tiles_b14_8B83   8B83h-8BB2h  (원본 파일 1CB83h, 48바이트)
; 8x8 타일 그림, 3bpp, 2개. 타일 스크립트가 가리키는 원본이다.
; 쓰는 곳: 스테이지 공용 타일 1의 타일 00h부터 2개. tiles_b14_8B6B에서 읽는 4개의 두 번째, 세 번째이기도 하다.
; 뒤의 8BB3h 24바이트는 그 네 번째 타일이다.
tiles_b14_8B83:
    .incbin "data/bin/sound_bank/b14_8B83_tiles_3bpp.bin" ; 8B83
    .incbin "data/bin/sound_bank/b14_8BB3_tiles_3bpp.bin" ; 8BB3

; ---- tiles_b14_8BCB   8BCBh-8BFAh  (원본 파일 1CBCBh, 48바이트)
; 8x8 타일 그림, 3bpp, 2개. 타일 스크립트가 가리키는 원본이다.
; 쓰는 곳: 스테이지 공용 타일 1의 타일 45h부터 2개.
tiles_b14_8BCB:
    .incbin "data/bin/sound_bank/b14_8BCB_tiles_3bpp.bin" ; 8BCB

; ---- tiles_b14_8BFB   8BFBh-8C5Ah  (원본 파일 1CBFBh, 96바이트)
; 8x8 타일 그림, 3bpp, 4개. 타일 스크립트가 가리키는 원본이다.
; 쓰는 곳: 스테이지 공용 타일 1의 타일 60h부터 4개와 64h부터 4개. 같은 그림을 두 번 쓴다.
tiles_b14_8BFB:
    .incbin "data/bin/sound_bank/b14_8BFB_tiles_3bpp.bin" ; 8BFB

; ---- tiles_b14_8C5B   8C5Bh-8C8Ah  (원본 파일 1CC5Bh, 48바이트)
; 8x8 타일 그림, 3bpp, 2개. 타일 스크립트가 가리키는 원본이다.
; 쓰는 곳: 스테이지 공용 타일 1의 타일 65h부터 2개.
tiles_b14_8C5B:
    .incbin "data/bin/sound_bank/b14_8C5B_tiles_3bpp.bin" ; 8C5B

; ---- tiles_b14_8C8B   8C8Bh-8D4Ah  (원본 파일 1CC8Bh, 192바이트)
; 8x8 타일 그림, 3bpp, 8개. 타일 스크립트가 가리키는 원본이다.
; 쓰는 곳: 스테이지 공용 타일 1의 타일 80h부터 8개.
tiles_b14_8C8B:
    .incbin "data/bin/sound_bank/b14_8C8B_tiles_3bpp.bin" ; 8C8B

; ---- tbl_demo_caption_ptr   8D4Bh-8D54h  (원본 파일 1CD4Bh, 10바이트)
; 데모 자막 문자열의 주소 표. 색인 = 자막 번호(0-4), 한 항목 2바이트.
; 읽는 곳: 뱅크 1 demo_caption_draw_wait(649Fh).
tbl_demo_caption_ptr:
    .word demo_caption_text_0                       ; 8D4B  자막 0: JUMP / SHOT2 키
    .word demo_caption_text_1                       ; 8D4D  자막 1: F2 무기 바꾸기
    .word demo_caption_text_2                       ; 8D4F  자막 2: F3 아이템 표시
    .word demo_caption_text_3                       ; 8D51  자막 3: F4 지역 지도
    .word demo_caption_text_4                       ; 8D53  자막 4: F5 스테이지 지도

; ---- demo_caption_text_0   8D55h-8D68h  (원본 파일 1CD55h, 20바이트)
; 데모 자막 0 "JUMP >SHOT2 KEY". 문자 코드는 ASCII 배치와 같다. 자막 다섯 개의 형식이 모두 같다.
; FDh dx dy = 글자를 찍지 않고 X에 dx, Y에 dy를 더한다. FD 08 00은 한 칸 띄기다. FFh = 끝.
; 읽는 루틴: 뱅크 0 draw_text_run_scrolled(4FC8h).
demo_caption_text_0:
    .byte $4A,$55,$4D,$50                           ; 8D55  "JUMP"
    .byte $FD,$08,$00                               ; 8D59  한 칸 띄기
    .byte $3E,$53,$48,$4F,$54,$32                   ; 8D5C  ">SHOT2"
    .byte $FD,$08,$00                               ; 8D62  한 칸 띄기
    .byte $4B,$45,$59                               ; 8D65  "KEY"
    .byte $FF                                       ; 8D68  끝

; ---- demo_caption_text_1   8D69h-8D7Ch  (원본 파일 1CD69h, 20바이트)
; 데모 자막 1 "F2 >SHOT CHANGE". 무기를 바꾸는 키 설명.
demo_caption_text_1:
    .byte $46,$32                                   ; 8D69  "F2"
    .byte $FD,$08,$00                               ; 8D6B  한 칸 띄기
    .byte $3E,$53,$48,$4F,$54                       ; 8D6E  ">SHOT"
    .byte $FD,$08,$00                               ; 8D73  한 칸 띄기
    .byte $43,$48,$41,$4E,$47,$45                   ; 8D76  "CHANGE"
    .byte $FF                                       ; 8D7C  끝

; ---- demo_caption_text_2   8D7Dh-8D8Eh  (원본 파일 1CD7Dh, 18바이트)
; 데모 자막 2 "F3 >ITEM DISP". 아이템 표시 키 설명.
demo_caption_text_2:
    .byte $46,$33                                   ; 8D7D  "F3"
    .byte $FD,$08,$00                               ; 8D7F  한 칸 띄기
    .byte $3E,$49,$54,$45,$4D                       ; 8D82  ">ITEM"
    .byte $FD,$08,$00                               ; 8D87  한 칸 띄기
    .byte $44,$49,$53,$50                           ; 8D8A  "DISP"
    .byte $FF                                       ; 8D8E  끝

; ---- demo_caption_text_3   8D8Fh-8D9Fh  (원본 파일 1CD8Fh, 17바이트)
; 데모 자막 3 "F4 >AREA MAP". 지역 지도 키 설명.
demo_caption_text_3:
    .byte $46,$34                                   ; 8D8F  "F4"
    .byte $FD,$08,$00                               ; 8D91  한 칸 띄기
    .byte $3E,$41,$52,$45,$41                       ; 8D94  ">AREA"
    .byte $FD,$08,$00                               ; 8D99  한 칸 띄기
    .byte $4D,$41,$50                               ; 8D9C  "MAP"
    .byte $FF                                       ; 8D9F  끝

; ---- demo_caption_text_4   8DA0h-8DB1h  (원본 파일 1CDA0h, 18바이트)
; 데모 자막 4 "F5 >STAGE MAP". 스테이지 지도 키 설명.
demo_caption_text_4:
    .byte $46,$35                                   ; 8DA0  "F5"
    .byte $FD,$08,$00                               ; 8DA2  한 칸 띄기
    .byte $3E,$53,$54,$41,$47,$45                   ; 8DA5  ">STAGE"
    .byte $FD,$08,$00                               ; 8DAB  한 칸 띄기
    .byte $4D,$41,$50                               ; 8DAE  "MAP"
    .byte $FF                                       ; 8DB1  끝

; ---- tbl_demo_caption_pos_ptr   8DB2h-8DB7h  (원본 파일 1CDB2h, 6바이트)
; 데모마다 어떤 자막을 어디에 띄울지 적은 목록의 주소 표. 색인 = g_demo_index, 한 항목 2바이트.
; 읽는 곳: 뱅크 1 L_6454(645Ch). demo_start가 g_demo_index를 먼저 늘리므로 재생 순서는 1, 2, 0이다.
tbl_demo_caption_pos_ptr:
    .word demo_caption_pos_0                        ; 8DB2  g_demo_index = 0: 자막 3개
    .word demo_caption_pos_1                        ; 8DB4  g_demo_index = 1: 자막 1개
    .word demo_caption_pos_2                        ; 8DB6  g_demo_index = 2: 자막 3개

; ---- demo_caption_pos_1   8DB8h-8DCCh  (원본 파일 1CDB8h, 21바이트)
; 데모 자막 목록. 한 항목 3바이트 {자막 번호, X, Y}. X, Y는 글자를 쓰기 시작할 화면 좌표다.
; 색인 = g_demo_caption_index. 입력 기록의 FEh를 만날 때마다 1씩 늘므로 항목 수는 기록 안의 FEh 수와 같다.
demo_caption_pos_1:
    .byte $00,$50,$60                               ; 8DB8  데모 1: 자막 0(점프), X 50h, Y 60h

demo_caption_pos_2:
    .byte $00,$50,$50                               ; 8DBB  데모 2: 자막 0(점프), X 50h, Y 50h
    .byte $01,$50,$70                               ; 8DBE  데모 2: 자막 1(F2), X 50h, Y 70h
    .byte $03,$50,$7C                               ; 8DC1  데모 2: 자막 3(F4), X 50h, Y 7Ch

demo_caption_pos_0:
    .byte $00,$50,$78                               ; 8DC4  데모 0: 자막 0(점프), X 50h, Y 78h
    .byte $02,$50,$70                               ; 8DC7  데모 0: 자막 2(F3), X 50h, Y 70h
    .byte $04,$50,$70                               ; 8DCA  데모 0: 자막 4(F5), X 50h, Y 70h

; ---- demo_input_stream_1   8DCDh-8F19h  (원본 파일 1CDCDh, 333바이트)
; g_demo_index = 1일 때의 데모 입력 기록. 가장 먼저 재생된다. 한 항목 2바이트 {입력, 프레임 수}.
; 입력 값: 80h 미만 = g_input_held에 넣을 방향과 버튼. FEh = 자막 표시. FFh = 데모 끝.
; 80h-FDh = 키 입력. bit2-4가 g_fkey123_pressed(F1-F3), bit0-1이 g_row7_pressed(F4, F5)로 간다.
; 읽는 루틴: 뱅크 1 demo_input_read(63F6h). 위치를 먼저 1 늘리고 읽으므로 처음에는 0번 항목(FFh 01h)을 건너뛴다.
demo_input_stream_1:
    .byte $FF,$01,$10,$47,$18,$0E,$10,$32,$11,$12,$10,$0B,$14,$09,$16,$04 ; 8DCD  첫 항목 {FFh, 01h}은 건너뜀. 다음 항목부터 {입력, 프레임 수}
    .byte $12,$0C,$14,$14,$10,$0E,$1A,$08,$18,$0B,$10,$11,$14,$11,$15,$08 ; 8DDD
    .byte $10,$18,$12,$0C,$10,$19,$11,$05,$18,$1B,$10,$30,$18,$0F,$10,$0E ; 8DED
    .byte $14,$10,$15,$05,$11,$05,$19,$01,$18,$17,$10,$0B,$12,$0E,$10,$0C ; 8DFD
    .byte $12,$06,$18,$04,$10,$03,$12,$02,$10,$01,$14,$26,$10,$0C,$00,$B5 ; 8E0D
    .byte $10,$01,$18,$0F,$19,$02,$11,$07,$14,$0C,$10,$21,$11,$12,$10,$03 ; 8E1D
    .byte $18,$04,$10,$0B,$18,$04,$10,$11,$18,$07,$10,$1E,$12,$14,$10,$1C ; 8E2D
    .byte $11,$15,$10,$15,$14,$30,$10,$5B,$11,$0D,$10,$0E,$14,$07,$10,$0C ; 8E3D
    .byte $12,$02,$10,$05,$12,$0C,$10,$0D,$18,$28,$10,$19,$18,$0C,$10,$23 ; 8E4D
    .byte $14,$12,$10,$10,$14,$07,$10,$11,$12,$0E,$10,$01,$12,$0E,$10,$1C ; 8E5D
    .byte $18,$08,$10,$12,$14,$0A,$10,$07,$18,$3C,$10,$17,$14,$1D,$10,$0C ; 8E6D
    .byte $11,$09,$FE,$01,$31,$08,$11,$0F,$10,$5B,$14,$06,$10,$2D,$18,$0F ; 8E7D
    .byte $10,$49,$14,$1E,$10,$28,$14,$02,$10,$12,$14,$03,$10,$12,$18,$03 ; 8E8D
    .byte $10,$10,$18,$1C,$10,$35,$14,$0D,$10,$08,$12,$0F,$10,$0D,$18,$07 ; 8E9D
    .byte $10,$10,$11,$12,$10,$07,$18,$10,$10,$01,$12,$0B,$10,$15,$12,$0A ; 8EAD
    .byte $10,$0C,$14,$11,$10,$65,$18,$04,$10,$4D,$18,$02,$10,$47,$11,$10 ; 8EBD
    .byte $10,$0A,$14,$01,$10,$07,$14,$2C,$10,$26,$11,$1D,$10,$07,$14,$08 ; 8ECD
    .byte $10,$03,$12,$0B,$10,$03,$18,$08,$10,$09,$11,$0C,$10,$09,$11,$0A ; 8EDD
    .byte $10,$19,$14,$11,$16,$02,$12,$12,$10,$02,$14,$0B,$10,$12,$14,$0B ; 8EED
    .byte $10,$1D,$12,$14,$18,$19,$10,$1E,$14,$05,$10,$2E,$14,$12,$10,$0D ; 8EFD
    .byte $14,$05,$15,$02,$11,$0C,$10,$10,$11,$0F,$10,$11 ; 8F0D
    .byte $FF                                       ; 8F19

; ---- demo_input_stream_2   8F1Ah-90E6h  (원본 파일 1CF1Ah, 461바이트)
; g_demo_index = 2일 때의 데모 입력 기록. 두 번째로 재생된다. 형식은 demo_input_stream_1과 같다.
; 자막 세 번(FEh)을 띄우고, 뒤의 두 번은 바로 F2(88h)와 F4(81h)를 누른다.
demo_input_stream_2:
    .byte $FF,$01,$10,$4A,$11,$17,$FE,$01,$31,$09,$11,$04,$10,$23,$12,$08 ; 8F1A  첫 항목 {FFh, 01h}은 건너뜀. FEh = 자막 표시
    .byte $10,$08,$12,$09,$10,$1D,$18,$06,$1A,$06,$12,$0E,$10,$0A,$18,$04 ; 8F2A
    .byte $19,$04,$39,$02,$31,$02,$11,$04,$10,$26,$14,$04,$15,$02,$35,$05 ; 8F3A
    .byte $15,$04,$14,$06,$16,$01,$12,$16,$10,$0D,$12,$04,$10,$02,$14,$04 ; 8F4A
    .byte $16,$01,$12,$05,$10,$07,$14,$05,$10,$0A,$12,$0E,$10,$04,$11,$04 ; 8F5A
    .byte $31,$08,$11,$10,$10,$03,$12,$0C,$10,$03,$12,$02,$10,$03,$11,$01 ; 8F6A
    .byte $31,$05,$11,$06,$10,$03,$12,$17,$10,$06,$14,$01,$34,$05,$14,$09 ; 8F7A
    .byte $10,$19,$12,$03,$1A,$04,$12,$01,$10,$11,$12,$04,$32,$04,$12,$06 ; 8F8A
    .byte $10,$10,$11,$07,$31,$06,$11,$12,$15,$0F,$14,$05,$18,$10,$38,$04 ; 8F9A
    .byte $18,$0B,$10,$13,$11,$02,$31,$04,$11,$1D,$15,$01,$14,$03,$10,$06 ; 8FAA
    .byte $14,$05,$10,$02,$12,$20,$16,$06,$12,$10,$10,$02,$14,$08,$15,$03 ; 8FBA
    .byte $11,$07,$15,$02,$14,$09,$10,$09,$11,$01,$15,$01,$11,$04,$19,$01 ; 8FCA
    .byte $18,$05,$1A,$0C,$12,$02,$16,$0A,$12,$02,$1A,$04,$12,$04,$10,$03 ; 8FDA
    .byte $11,$02,$31,$03,$30,$02,$10,$1B,$14,$35,$15,$02,$35,$04,$15,$02 ; 8FEA
    .byte $14,$18,$16,$09,$14,$04,$16,$06,$14,$04,$16,$02,$10,$07,$00,$07 ; 8FFA
    .byte $FE,$01,$88,$01,$00,$25,$08,$04,$00,$0A,$08,$03,$00,$0F,$08,$03 ; 900A
    .byte $00,$26,$10,$15,$14,$23,$10,$0E,$12,$06,$10,$05,$12,$03,$10,$0E ; 901A
    .byte $14,$07,$15,$03,$11,$07,$19,$01,$18,$04,$1A,$01,$12,$0B,$1A,$05 ; 902A
    .byte $18,$05,$38,$06,$18,$1C,$39,$05,$19,$17,$18,$0D,$1A,$07,$18,$02 ; 903A
    .byte $1A,$04,$18,$09,$1A,$03,$10,$0D,$12,$08,$10,$05,$11,$09,$10,$01 ; 904A
    .byte $18,$02,$38,$05,$18,$2B,$1C,$01,$14,$04,$34,$04,$14,$23,$16,$0E ; 905A
    .byte $14,$12,$15,$04,$35,$04,$15,$03,$11,$03,$10,$02,$18,$1E,$1A,$04 ; 906A
    .byte $12,$08,$16,$02,$14,$02,$10,$01,$11,$02,$15,$01,$35,$06,$15,$0A ; 907A
    .byte $11,$08,$10,$02,$18,$02,$10,$04,$19,$07,$39,$03,$19,$04,$18,$06 ; 908A
    .byte $10,$13,$11,$02,$15,$06,$11,$05,$15,$02,$14,$08,$16,$02,$36,$03 ; 909A
    .byte $16,$01,$12,$15,$18,$03,$10,$07,$18,$04,$1A,$03,$12,$0E,$1A,$03 ; 90AA
    .byte $18,$03,$19,$02,$39,$01,$31,$02,$11,$12,$10,$18,$FE,$01,$81,$01 ; 90BA
    .byte $10,$02,$00,$8F,$10,$02,$14,$0A,$15,$02,$35,$06,$15,$0C,$11,$03 ; 90CA
    .byte $10,$04,$18,$18,$1B,$01,$1A,$33,$12,$03,$02,$01 ; 90DA
    .byte $FF                                       ; 90E6

; ---- demo_input_stream_0   90E7h-92EBh  (원본 파일 1D0E7h, 517바이트)
; g_demo_index = 0일 때의 데모 입력 기록. 세 번째로 재생된다. 형식은 demo_input_stream_1과 같다.
; 자막 세 번(FEh)을 띄우고, 뒤의 두 번은 바로 F3(90h)과 F5(82h)를 누른다.
; 항목이 258개인데 읽는 위치(C10Dh)는 8비트다. 255번 다음에 0번으로 돌아가 첫 항목의 FFh를 읽고 끝난다.
; 그래서 마지막 5바이트(92E7h-92EBh, 항목 256과 257, 끝 표시)는 읽히지 않는다.
demo_input_stream_0:
    .byte $FF,$01,$10,$0D,$14,$07,$10,$01,$11,$04,$10,$01,$00,$02,$10,$03 ; 90E7  첫 항목은 시작 때 건너뛰지만, 위치가 한 바퀴 돌면 이 FFh가 데모를 끝냄
    .byte $00,$02,$10,$02,$00,$01,$02,$01,$12,$03,$02,$02,$12,$03,$02,$01 ; 90F7
    .byte $12,$03,$02,$02,$12,$02,$00,$03,$10,$02,$00,$02,$10,$03,$00,$02 ; 9107
    .byte $10,$02,$00,$03,$10,$02,$02,$02,$12,$03,$02,$02,$12,$03,$02,$02 ; 9117
    .byte $12,$03,$02,$02,$12,$03,$02,$02,$12,$03,$00,$02,$10,$02,$11,$12 ; 9127
    .byte $10,$01,$00,$02,$12,$01,$10,$02,$00,$02,$10,$03,$01,$02,$11,$09 ; 9137
    .byte $19,$02,$18,$01,$10,$07,$11,$01,$01,$03,$11,$03,$10,$04,$12,$02 ; 9147
    .byte $02,$01,$12,$04,$02,$01,$12,$04,$02,$01,$12,$03,$02,$02,$12,$03 ; 9157
    .byte $02,$02,$12,$03,$02,$02,$12,$03,$02,$02,$12,$07,$02,$02,$12,$03 ; 9167
    .byte $02,$02,$12,$07,$02,$01,$12,$05,$10,$04,$00,$01,$10,$05,$14,$0F ; 9177
    .byte $10,$0B,$18,$06,$10,$05,$18,$17,$10,$02,$11,$05,$10,$01,$14,$03 ; 9187
    .byte $10,$02,$11,$04,$10,$04,$11,$01,$FE,$01,$31,$05,$11,$33,$15,$06 ; 9197
    .byte $14,$04,$10,$06,$12,$06,$10,$01,$18,$08,$1A,$06,$12,$06,$16,$04 ; 91A7
    .byte $14,$03,$10,$0A,$14,$0C,$10,$1F,$FE,$01,$90,$01,$10,$31,$00,$8C ; 91B7
    .byte $10,$02,$1A,$0D,$12,$02,$10,$12,$14,$02,$10,$25,$14,$0E,$10,$13 ; 91C7
    .byte $18,$06,$10,$0E,$1A,$01,$18,$06,$1A,$04,$12,$05,$10,$12,$11,$10 ; 91D7
    .byte $10,$1D,$18,$11,$10,$08,$30,$01,$20,$02,$00,$01,$10,$03,$00,$01 ; 91E7
    .byte $10,$02,$00,$02,$10,$01,$00,$02,$10,$01,$02,$02,$12,$02,$1A,$03 ; 91F7
    .byte $12,$06,$00,$03,$10,$01,$12,$01,$10,$06,$11,$02,$01,$05,$04,$03 ; 9207
    .byte $14,$05,$15,$04,$01,$08,$11,$03,$15,$02,$14,$06,$16,$03,$12,$07 ; 9217
    .byte $10,$01,$14,$19,$16,$0B,$14,$0B,$15,$01,$11,$12,$10,$17,$11,$07 ; 9227
    .byte $10,$02,$14,$13,$10,$01,$11,$03,$10,$09,$18,$02,$10,$0B,$12,$09 ; 9237
    .byte $10,$01,$18,$02,$1A,$02,$12,$07,$16,$03,$14,$05,$10,$09,$14,$03 ; 9247
    .byte $15,$01,$11,$08,$15,$02,$14,$03,$10,$03,$12,$01,$1A,$05,$12,$0A ; 9257
    .byte $1A,$02,$18,$01,$1A,$06,$12,$01,$10,$06,$14,$04,$15,$03,$11,$11 ; 9267
    .byte $14,$04,$10,$04,$14,$06,$10,$02,$12,$0F,$1A,$01,$18,$07,$10,$0A ; 9277
    .byte $14,$01,$10,$01,$11,$08,$10,$02,$18,$04,$10,$01,$12,$08,$10,$07 ; 9287
    .byte $12,$04,$10,$02,$14,$0A,$15,$01,$11,$05,$10,$03,$18,$05,$1A,$04 ; 9297
    .byte $18,$0C,$1A,$06,$12,$05,$10,$03,$14,$02,$10,$03,$14,$02,$10,$07 ; 92A7
    .byte $14,$0A,$11,$02,$10,$04,$18,$05,$10,$12,$12,$01,$16,$03,$14,$12 ; 92B7
    .byte $10,$01,$18,$0D,$10,$1C,$FE,$01,$82,$01,$10,$08,$00,$61,$10,$02 ; 92C7
    .byte $11,$0F,$19,$04,$18,$06,$19,$04,$18,$06,$10,$0E,$14,$11,$16,$07 ; 92D7
    .byte $12,$0C,$10,$05                           ; 92E7
    .byte $FF                                       ; 92EB

; ---- 자료   92ECh-93FFh  (원본 파일 1D2ECh, 276바이트)
; FFh로 채워진 빈 영역 276바이트. 읽는 코드나 표를 찾지 못했다.
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 92EC  FFh 채움
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
    .byte $FF,$FF,$FF,$FF

; ---- snd_request   9400h  (원본 파일 1D400h)
; 사운드 재생을 요청한다. 사운드 번호에 따라 채널 1개, 3개, 4개의 구조체를 초기화한다. PSG에는 직접 쓰지 않는다.
; 입력: A = 사운드 번호(01h-77h). 출력: 채널 구조체, g_snd_save_lock. 파괴: A, BC, DE, HL, F.
; 번호 01h-36h = 효과음(채널 3 하나), 37h-6Fh = 음악(채널 0-2), 70h 이상 = 채널 0-3 전부.
; 4Ch(스크롤 정지 곡)와 70h(일시정지)는 먼저 지금의 음악 채널 0-2를 g_snd_saved에 보관한다.
; 부르는 곳: 뱅크 0 sound_request(41E4h, 뱅크 14/15를 열고 부름), snd_fade_step.
snd_request:
    .byte $4F                                       ; 9400  ld c,a   C = 사운드 번호. 끝까지 C에 둔다
    .byte $3A,$F2,$C0                               ; 9401  ld a,(g_snd_save_lock)   이미 보관해 둔 음악이 있으면
    .byte $B7                                       ; 9404  or a
    .byte $20,$19                                   ; 9405  jr nz,b14_L_9420   덮어쓰지 않도록 보관을 건너뜀
    .byte $79                                       ; 9407  ld a,c   A = 새 사운드 번호
    .byte $FE,$70                                   ; 9408  cp 070h   70h: 보관만 하고 잠그지 않음
    .byte $28,$0A                                   ; 940A  jr z,b14_L_9416   잠금 없이 보관으로
    .byte $FE,$4C                                   ; 940C  cp 04ch   4Ch: 보관하고 잠금
    .byte $C2,$20,$94                               ; 940E  jp nz,b14_L_9420   그 밖의 번호는 보관하지 않음
    .byte $3E,$01                                   ; 9411  ld a,001h   1 = 보관 중. 되살릴 때까지 다시 보관하지 않음
    .byte $32,$F2,$C0                               ; 9413  ld (g_snd_save_lock),a

b14_L_9416:
    .byte $79                                       ; 9416  ld a,c   보관하는 동안 번호를 A로 넘김
    .byte $21,$10,$C0                               ; 9417  ld hl,g_snd_ch   원본: 채널 0-2 구조체
    .byte $11,$90,$C0                               ; 941A  ld de,g_snd_saved   대상: 보관 영역
    .byte $CD,$D1,$98                               ; 941D  call snd_copy_music_state   60h바이트 복사. 돌아오면 C = 사운드 번호, g_snd_resume_req = 0

; 번호로 쓸 채널 수(B)와 첫 채널(HL = 그 채널의 +02h)을 정한다.
b14_L_9420:
    .byte $21,$12,$C0                               ; 9420  ld hl,g_snd_ch0_id   음악은 채널 0부터 쓴다. HL = 채널 0의 +02h
    .byte $06,$01                                   ; 9423  ld b,001h   B = 쓸 채널 수. 효과음은 1
    .byte $79                                       ; 9425  ld a,c   A = 새 사운드 번호
    .byte $FE,$37                                   ; 9426  cp 037h   37h 미만 = 효과음
    .byte $DA,$3F,$94                               ; 9428  jp c,b14_L_943F   효과음은 우선순위 검사로
    .byte $FE,$70                                   ; 942B  cp 070h   70h 이상이면 채널이 하나 더 필요
    .byte $DA,$31,$94                               ; 942D  jp c,b14_L_9431   70h 미만이면 3채널
    .byte $04                                       ; 9430  inc b   70h 이상: 4채널

b14_L_9431:
    .byte $04                                       ; 9431  inc b   37h-6Fh: 3채널
    .byte $04                                       ; 9432  inc b
    .byte $FE,$52                                   ; 9433  cp 052h   52h 미만의 음악은
    .byte $DA,$54,$94                               ; 9435  jp c,b14_L_9454   울리는 효과음을 그대로 둠
    .byte $AF                                       ; 9438  xor a   52h 이상의 음악은 효과음 채널을 끔
    .byte $32,$72,$C0                               ; 9439  ld (g_snd_ch3_id),a   효과음 채널을 비움
    .byte $C3,$54,$94                               ; 943C  jp b14_L_9454

; 효과음의 우선순위 검사. 번호가 클수록 우선이고, 같은 번호는 처음부터 다시 울린다.
; 채널 0의 곡이 43h이고 지금 효과음이 0Dh(착지)면 0Bh로 낮춰 비교하므로, 점프음(0Bh)이 착지음을 끊을 수 있다.
b14_L_943F:
    .byte $2E,$72                                   ; 943F  ld l,072h   HL = C072h: 채널 3의 +02h(재생 중인 효과음 번호)
    .byte $3A,$52,$C0                               ; 9441  ld a,(g_snd_ch2_id)   PSG C를 함께 쓰는 음악 채널 2의 번호
    .byte $FE,$52                                   ; 9444  cp 052h   52h 이상의 음악이 울리는 중이면
    .byte $D0                                       ; 9446  ret nc   효과음 요청을 버림
    .byte $3A,$12,$C0                               ; 9447  ld a,(g_snd_ch0_id)   채널 0의 곡 번호
    .byte $FE,$43                                   ; 944A  cp 043h   43h = 보스전이 끝난 뒤 트는 곡
    .byte $7E                                       ; 944C  ld a,(hl)   지금 울리는 효과음 번호. ld는 플래그를 바꾸지 않음
    .byte $CC,$91,$94                               ; 944D  call z,snd_remap_priority_0d_to_0b   곡 43h일 때만 0Dh → 0Bh
    .byte $5F                                       ; 9450  ld e,a
    .byte $79                                       ; 9451  ld a,c
    .byte $BB                                       ; 9452  cp e   새 번호 - 지금 번호
    .byte $D8                                       ; 9453  ret c   새 번호가 더 작으면 요청을 버림

; DE = 시퀀스 주소 표에서 이 번호의 자리(9C47h + 번호*2). 채널이 여럿이면 이어지는 항목을 차례로 쓴다.
b14_L_9454:
    .byte $79                                       ; 9454  ld a,c   A = 새 사운드 번호
    .byte $11,$47,$9C                               ; 9455  ld de,tbl_sound_id_ptr_base   9C47h = tbl_sound_id_ptr - 2. 번호가 1부터라서 뺀 값
    .byte $87                                       ; 9458  add a,a   번호*2. 80h 이상이면 자리올림
    .byte $D2,$5D,$94                               ; 9459  jp nc,b14_L_945D   자리올림이 없으면 그대로
    .byte $14                                       ; 945C  inc d   번호*2의 자리올림을 상위 바이트에

b14_L_945D:
    .byte $83                                       ; 945D  add a,e   표의 기준 주소 하위를 더함
    .byte $5F                                       ; 945E  ld e,a
    .byte $D2,$63,$94                               ; 945F  jp nc,b14_L_9463   하위 바이트 덧셈의 자리올림이 없으면 그대로
    .byte $14                                       ; 9462  inc d

b14_L_9463:
    .byte $2D                                       ; 9463  dec l   +02h에서 +00h로: 채널 구조체의 처음
    .byte $2D                                       ; 9464  dec l

; 채널 구조체 하나를 초기화한다. B번 반복. 구조체는 256바이트 경계를 넘지 않으므로 L만 움직인다.
; 옥타브, 박자 단위, 음량 설정(+06h-+09h, +0Ch, +0Dh)은 지우지 않아 앞 곡의 값이 남는다.
b14_L_9465:
    .byte $36,$01                                   ; 9465  ld (hl),001h   +00h 남은 틱 = 1: 다음 틱에 바로 첫 명령을 읽음
    .byte $2C                                       ; 9467  inc l   L을 +02h로
    .byte $2C                                       ; 9468  inc l
    .byte $71                                       ; 9469  ld (hl),c   +02h 재생 중인 사운드 번호
    .byte $2C                                       ; 946A  inc l
    .byte $1A                                       ; 946B  ld a,(de)   시퀀스 주소 하위 바이트
    .byte $77                                       ; 946C  ld (hl),a   +03h 읽기 위치 하위
    .byte $2C                                       ; 946D  inc l
    .byte $13                                       ; 946E  inc de
    .byte $1A                                       ; 946F  ld a,(de)
    .byte $77                                       ; 9470  ld (hl),a   +04h 읽기 위치 상위
    .byte $3E,$07                                   ; 9471  ld a,007h   L을 +04h에서 +0Bh로
    .byte $85                                       ; 9473  add a,l
    .byte $6F                                       ; 9474  ld l,a
    .byte $AF                                       ; 9475  xor a
    .byte $77                                       ; 9476  ld (hl),a   +0Bh 반복 카운터 = 0
    .byte $3E,$03                                   ; 9477  ld a,003h   L을 +0Bh에서 +0Eh로
    .byte $85                                       ; 9479  add a,l
    .byte $6F                                       ; 947A  ld l,a
    .byte $3E,$01                                   ; 947B  ld a,001h
    .byte $77                                       ; 947D  ld (hl),a   +0Eh = 1: 음악 모드로 시작
    .byte $2C                                       ; 947E  inc l   +0Eh → +0Fh로 이동
    .byte $3D                                       ; 947F  dec a
    .byte $77                                       ; 9480  ld (hl),a   +0Fh 비브라토와 디튠 플래그 = 0
    .byte $2C                                       ; 9481  inc l
    .byte $77                                       ; 9482  ld (hl),a   +10h 리듬 세트 = 없음
    .byte $3E,$09                                   ; 9483  ld a,009h   L을 +10h에서 +19h로
    .byte $85                                       ; 9485  add a,l
    .byte $6F                                       ; 9486  ld l,a
    .byte $36,$00                                   ; 9487  ld (hl),000h   +19h 복귀 주소 상위 = 0: 서브루틴 안이 아님
    .byte $3E,$07                                   ; 9489  ld a,007h   L을 +19h에서 다음 채널의 +00h로 (구조체 크기 20h)
    .byte $85                                       ; 948B  add a,l
    .byte $6F                                       ; 948C  ld l,a
    .byte $13                                       ; 948D  inc de   표의 다음 항목 = 다음 채널의 시퀀스
    .byte $10,$D5                                   ; 948E  djnz b14_L_9465   채널 수만큼 반복
    .byte $C9                                       ; 9490  ret

; ---- snd_remap_priority_0d_to_0b   9491h  (원본 파일 1D491h)
; A가 0Dh면 0Bh로 바꾼다. snd_request가 착지음의 우선순위를 점프음과 같게 낮출 때 쓴다.
; 입력/출력: A = 사운드 번호. 파괴: F.
snd_remap_priority_0d_to_0b:
    .byte $FE,$0D                                   ; 9491  cp 00dh   0Dh = 착지음
    .byte $C0                                       ; 9493  ret nz   다른 번호는 그대로
    .byte $3E,$0B                                   ; 9494  ld a,00bh   0Bh = 점프음의 번호
    .byte $C9                                       ; 9496  ret

; ---- snd_tick   9497h  (원본 파일 1D497h)
; 사운드 드라이버의 한 틱. 화면 인터럽트마다 한 번, 뱅크 14/15가 열린 상태에서 불린다.
; 순서: 믹서 다시 쓰기 → 보관한 음악 되살리기 → 페이드아웃 → 채널 0-3을 차례로 진행.
; 부르는 곳: 뱅크 0 isr_htimi(4073h). 파괴: AF, BC, DE, HL, IX와 보조 레지스터.
; exx를 홀수 번(11번) 하므로 주 레지스터와 보조 레지스터가 바뀐 채로 돌아간다.
snd_tick:
    .byte $3A,$F0,$C0                               ; 9497  ld a,(g_snd_mixer)   저장해 둔 믹서 값을 PSG R7에 다시 씀
    .byte $CD,$66,$99                               ; 949A  call snd_write_mixer   믹서 레지스터 출력
    .byte $D9                                       ; 949D  exx   보조 레지스터에 반복 변수를 둠
    .byte $06,$04                                   ; 949E  ld b,004h   B' = 채널 수 4
    .byte $11,$20,$00                               ; 94A0  ld de,00020h   DE' = 채널 구조체의 크기 20h
    .byte $D9                                       ; 94A3  exx
    .byte $AF                                       ; 94A4  xor a
    .byte $32,$F3,$C0                               ; 94A5  ld (g_snd_restored_flag),a   이번 틱에 되살렸다는 표시를 지움
    .byte $3A,$F1,$C0                               ; 94A8  ld a,(g_snd_resume_req)   되살리기 요청이 있는가 (뱅크 0의 일시정지 끝, 스크롤 정지 끝)
    .byte $B7                                       ; 94AB  or a
    .byte $CA,$C1,$94                               ; 94AC  jp z,b14_L_94C1   요청이 없으면 건너뜀
    .byte $79                                       ; 94AF  ld a,c   복사 루틴이 C로 되돌려 줄 값. 여기서는 의미 없음
    .byte $21,$90,$C0                               ; 94B0  ld hl,g_snd_saved   원본: 보관 영역
    .byte $11,$10,$C0                               ; 94B3  ld de,g_snd_ch   대상: 채널 0-2 구조체
    .byte $CD,$D1,$98                               ; 94B6  call snd_copy_music_state   되살림. 돌아오면 A = 0, g_snd_resume_req = 0
    .byte $32,$F2,$C0                               ; 94B9  ld (g_snd_save_lock),a   보관 잠금 해제
    .byte $3E,$01                                   ; 94BC  ld a,001h   1 = 이번 틱에 되살림
    .byte $32,$F3,$C0                               ; 94BE  ld (g_snd_restored_flag),a   음이 이어지는 채널도 PSG 값을 다시 쓰게 함

; 페이드아웃을 진행한 뒤 채널 반복을 준비한다. C = PSG 톤 주기 상위 레지스터 번호(1, 3, 5, 7)이며 채널 구분에도 쓴다.
b14_L_94C1:
    .byte $3A,$F4,$C0                               ; 94C1  ld a,(g_snd_fade_next_id)   0이 아니면 페이드아웃 중
    .byte $B7                                       ; 94C4  or a   다음에 틀 번호가 있는가
    .byte $C4,$60,$98                               ; 94C5  call nz,snd_fade_step   16틱마다 음량을 1씩 낮춤
    .byte $0E,$01                                   ; 94C8  ld c,001h   C = 1: 채널 0 = PSG A (R0, R1)
    .byte $DD,$21,$10,$C0                           ; 94CA  ld ix,g_snd_ch   IX = 채널 0 구조체
    .byte $D9                                       ; 94CE  exx   반복문의 처음과 짝을 맞추는 exx

; 채널 하나를 처리한다. 쉬는 음악 채널은 매 틱 끝내기 처리를 해서 음량 0을 쓴다.
b14_L_94CF:
    .byte $D9                                       ; 94CF  exx   주 레지스터로 (C = 채널 구분)
    .byte $DD,$7E,$02                               ; 94D0  ld a,(ix+002h)   +02h 사운드 번호. 0이면 쉬는 채널
    .byte $B7                                       ; 94D3  or a
    .byte $F5                                       ; 94D4  push af   처리하기 전의 판정을 보관
    .byte $C4,$EA,$94                               ; 94D5  call nz,snd_channel_step   울리는 채널만 진행
    .byte $F1                                       ; 94D8  pop af   처리하기 전의 판정을 되찾음
    .byte $C2,$E2,$94                               ; 94D9  jp nz,b14_L_94E2   울리던 채널이면 아래의 무음 처리를 건너뜀
    .byte $79                                       ; 94DC  ld a,c
    .byte $FE,$07                                   ; 94DD  cp 007h   7 = 효과음 채널. 쉬고 있으면 아무것도 하지 않음
    .byte $C4,$B9,$97                               ; 94DF  call nz,snd_end_or_return   쉬는 음악 채널: 무음을 씀

b14_L_94E2:
    .byte $0C                                       ; 94E2  inc c   다음 채널: C += 2
    .byte $0C                                       ; 94E3  inc c
    .byte $D9                                       ; 94E4  exx   보조 레지스터로 (B' = 남은 채널, DE' = 20h)
    .byte $DD,$19                                   ; 94E5  add ix,de   다음 채널 구조체
    .byte $10,$E6                                   ; 94E7  djnz b14_L_94CF   채널 4개를 모두 처리할 때까지
    .byte $C9                                       ; 94E9  ret

; ---- snd_channel_step   94EAh  (원본 파일 1D4EAh)
; 울리는 채널 하나를 한 틱 진행한다. 음악 모드면 snd_music_tick으로 넘기고, 원시 모드(효과음)는 여기서 처리한다.
; 입력: IX = 채널 구조체, C = 1/3/5/7. 파괴: AF, B, DE, HL. 효과음 채널이면 C가 5로 바뀐 채 끝날 수 있다.
; 부르는 곳: snd_tick, snd_end_or_return(복귀), snd_cmd_FE(다음 명령을 바로 읽을 때).
snd_channel_step:
    .byte $DD,$7E,$0E                               ; 94EA  ld a,(ix+00eh)   +0Eh 0 = 원시 모드, 1 = 음악 모드
    .byte $B7                                       ; 94ED  or a
    .byte $C2,$BA,$95                               ; 94EE  jp nz,snd_music_tick
    .byte $DD,$77,$10                               ; 94F1  ld (ix+010h),a   원시 모드에서는 리듬 세트를 쓰지 않음 (A = 0)
    .byte $DD,$35,$00                               ; 94F4  dec (ix+000h)   +00h 남은 틱
    .byte $C2,$03,$98                               ; 94F7  jp nz,snd_refresh_if_restored   단계가 이어지는 동안은 되살린 틱에만 다시 씀

; 다음 명령을 읽는다. 두 모드가 함께 쓴다. FEh = 제어 명령, FFh = 끝 또는 복귀.
b14_L_94FA:
    .byte $DD,$6E,$03                               ; 94FA  ld l,(ix+003h)   HL = 시퀀스 읽기 위치
    .byte $DD,$66,$04                               ; 94FD  ld h,(ix+004h)
    .byte $7E                                       ; 9500  ld a,(hl)   A = 명령 바이트
    .byte $FE,$FE                                   ; 9501  cp 0feh   FEh: 모드 전환, 호출, 반복
    .byte $CA,$DC,$98                               ; 9503  jp z,snd_cmd_FE   FEh 제어 명령으로
    .byte $D2,$B9,$97                               ; 9506  jp nc,snd_end_or_return   FFh(FEh보다 큼): 끝 또는 복귀

; 모드에 맞는 해석기로 보낸다. 서브루틴 호출(FE FF) 직후에도 여기로 오며, 그때는 첫 바이트의 FEh/FFh 검사가 없다.
b14_L_9509:
    .byte $DD,$7E,$0E                               ; 9509  ld a,(ix+00eh)   +0Eh 모드
    .byte $B7                                       ; 950C  or a
    .byte $7E                                       ; 950D  ld a,(hl)   명령 바이트. ld는 플래그를 바꾸지 않음
    .byte $C2,$5B,$96                               ; 950E  jp nz,snd_parse_music   1이면 음악 명령, 0이면 아래 원시 단계

; ---- snd_parse_raw   9511h  (원본 파일 1D511h)
; PSG 단계 하나를 읽어 출력한다. 효과음(원시 모드)과 리듬 타악이 함께 쓴다.
; 형식: [2m 길이 [R12 R11]] [1f] vp [pp]. 대괄호는 생략할 수 있는 부분이다.
; 2m: m bit0 = 노이즈, bit1 = 톤, bit3 = 하드웨어 포락선, bit2 = 진행 중인 포락선을 건드리지 않음. "20 길이" = 무음.
; 1f: 노이즈 주기 = f*2. vp pp: v = 음량(포락선이면 모양), p:pp = 12비트 톤 주기. 노이즈만이면 pp가 없다.
; 입력: A = (HL), HL = 단계 위치, IX, C. +10h가 0이 아니면 타악으로 보고 위치와 길이를 다른 필드에 둔다.
snd_parse_raw:
    .byte $E6,$F0                                   ; 9511  and 0f0h   상위 4비트로 머리 바이트(2m)인지 본다
    .byte $FE,$20                                   ; 9513  cp 020h
    .byte $C2,$52,$95                               ; 9515  jp nz,b14_L_9552   머리가 없으면 앞 단계의 설정과 길이를 그대로 씀
    .byte $7E                                       ; 9518  ld a,(hl)   머리 바이트 전체를 저장
    .byte $DD,$77,$05                               ; 9519  ld (ix+005h),a   +05h 믹서 비트와 포락선 비트
    .byte $23                                       ; 951C  inc hl
    .byte $DD,$7E,$10                               ; 951D  ld a,(ix+010h)   +10h 리듬 세트 번호. 0이 아니면 타악
    .byte $B7                                       ; 9520  or a
    .byte $7E                                       ; 9521  ld a,(hl)   단계 길이(틱). ld는 플래그를 바꾸지 않음
    .byte $20,$03                                   ; 9522  jr nz,b14_L_9527   타악이면 음표 길이(+01h)를 덮어쓰지 않음
    .byte $DD,$77,$01                               ; 9524  ld (ix+001h),a   +01h 단계 길이 (효과음)

b14_L_9527:
    .byte $DD,$77,$14                               ; 9527  ld (ix+014h),a   +14h 단계 길이 (타악이 씀)
    .byte $23                                       ; 952A  inc hl
    .byte $DD,$7E,$05                               ; 952B  ld a,(ix+005h)   방금 읽은 머리 바이트
    .byte $FE,$20                                   ; 952E  cp 020h   20h = 톤도 노이즈도 없음: 무음 단계
    .byte $C2,$39,$95                               ; 9530  jp nz,b14_L_9539
    .byte $2B                                       ; 9533  dec hl   나중에 HL+1을 저장하므로 하나 되돌림
    .byte $AF                                       ; 9534  xor a
    .byte $47                                       ; 9535  ld b,a   음량 0. 톤 주기(DE)는 정해지지 않지만 믹서가 꺼져 들리지 않음
    .byte $C3,$85,$95                               ; 9536  jp b14_L_9585   위치 저장과 출력으로

; 하드웨어 포락선 주기를 읽는다. bit3 = 1이고 bit2 = 0일 때만 R12, R11 두 바이트가 있다.
b14_L_9539:
    .byte $CB,$5F                                   ; 9539  bit 3,a   bit3 = 0: 포락선을 쓰지 않음
    .byte $CA,$52,$95                               ; 953B  jp z,b14_L_9552
    .byte $CB,$57                                   ; 953E  bit 2,a   bit2 = 1: 진행 중인 포락선을 그대로 둠
    .byte $20,$10                                   ; 9540  jr nz,b14_L_9552
    .byte $7E                                       ; 9542  ld a,(hl)   첫 바이트 = 주기 상위
    .byte $5F                                       ; 9543  ld e,a
    .byte $3E,$0C                                   ; 9544  ld a,00ch   PSG R12 = 포락선 주기 상위
    .byte $CD,$93,$00                               ; 9546  call WRTPSG
    .byte $23                                       ; 9549  inc hl
    .byte $7E                                       ; 954A  ld a,(hl)   둘째 바이트 = 주기 하위
    .byte $5F                                       ; 954B  ld e,a
    .byte $3E,$0B                                   ; 954C  ld a,00bh   PSG R11 = 포락선 주기 하위
    .byte $CD,$93,$00                               ; 954E  call WRTPSG
    .byte $23                                       ; 9551  inc hl

; 노이즈 주기 바이트(1f)가 있으면 R6에 쓴다. 채널 0, 1은 효과음이 울리는 중에도 R6을 바꾼다.
b14_L_9552:
    .byte $7E                                       ; 9552  ld a,(hl)   다음 바이트
    .byte $E6,$F0                                   ; 9553  and 0f0h
    .byte $FE,$10                                   ; 9555  cp 010h   1xh = 노이즈 주기
    .byte $C2,$72,$95                               ; 9557  jp nz,b14_L_9572   없으면 음량으로
    .byte $7E                                       ; 955A  ld a,(hl)   노이즈 값 f = 0-15
    .byte $E6,$0F                                   ; 955B  and 00fh
    .byte $87                                       ; 955D  add a,a   노이즈 주기 = f*2 (0-30)
    .byte $5F                                       ; 955E  ld e,a
    .byte $79                                       ; 955F  ld a,c
    .byte $FE,$05                                   ; 9560  cp 005h   음악 채널 2(PSG C)인가
    .byte $C2,$6C,$95                               ; 9562  jp nz,b14_L_956C   다른 채널은 바로 씀
    .byte $3A,$72,$C0                               ; 9565  ld a,(g_snd_ch3_id)   효과음이 울리는 중인가
    .byte $B7                                       ; 9568  or a
    .byte $C2,$71,$95                               ; 9569  jp nz,b14_L_9571   음악 채널 2는 효과음 중에 노이즈 주기를 바꾸지 않음

b14_L_956C:
    .byte $3E,$06                                   ; 956C  ld a,006h   PSG R6 = 노이즈 주기 (세 채널 공용)
    .byte $CD,$93,$00                               ; 956E  call WRTPSG   노이즈 주기 출력

b14_L_9571:
    .byte $23                                       ; 9571  inc hl   노이즈 바이트를 지나감

; 음량과 톤 주기(vp pp)를 읽는다. B = 음량*16, DE = 톤 주기.
b14_L_9572:
    .byte $7E                                       ; 9572  ld a,(hl)   vp 바이트
    .byte $E6,$F0                                   ; 9573  and 0f0h
    .byte $47                                       ; 9575  ld b,a   B = 음량 v (상위 4비트)
    .byte $AE                                       ; 9576  xor (hl)   상위 4비트를 지워 p만 남김
    .byte $57                                       ; 9577  ld d,a   D = 톤 주기 상위 4비트
    .byte $1E,$00                                   ; 9578  ld e,000h
    .byte $DD,$7E,$05                               ; 957A  ld a,(ix+005h)   +05h 믹서 비트
    .byte $E6,$03                                   ; 957D  and 003h
    .byte $FE,$01                                   ; 957F  cp 001h   노이즈만 켜짐
    .byte $28,$02                                   ; 9581  jr z,b14_L_9585   톤이 없으면 pp 바이트도 없음
    .byte $23                                       ; 9583  inc hl   pp 바이트로
    .byte $5E                                       ; 9584  ld e,(hl)   E = 톤 주기 하위 8비트

; 다음 단계의 위치를 저장한다. HL은 마지막으로 읽은 바이트를 가리킨다.
b14_L_9585:
    .byte $DD,$7E,$10                               ; 9585  ld a,(ix+010h)   +10h 0이 아니면 타악
    .byte $B7                                       ; 9588  or a
    .byte $C2,$8F,$97                               ; 9589  jp nz,b14_L_978F   타악: 위치를 +11h/+12h에
    .byte $CD,$35,$99                               ; 958C  call snd_set_ptr   효과음: HL+1을 +03h/+04h에

; 읽은 단계를 PSG로 내보내고 단계 길이를 센다. 입력: DE = 톤 주기, B = 음량*16.
b14_L_958F:
    .byte $EB                                       ; 958F  ex de,hl
    .byte $DD,$75,$15                               ; 9590  ld (ix+015h),l   +15h/+16h 톤 주기
    .byte $DD,$74,$16                               ; 9593  ld (ix+016h),h
    .byte $CD,$0E,$98                               ; 9596  call snd_write_tone_gated   효과음에 막히지 않으면 톤 주기 출력
    .byte $78                                       ; 9599  ld a,b   음량을 하위 4비트로 옮김
    .byte $0F                                       ; 959A  rrca
    .byte $0F                                       ; 959B  rrca
    .byte $0F                                       ; 959C  rrca
    .byte $0F                                       ; 959D  rrca
    .byte $DD,$77,$17                               ; 959E  ld (ix+017h),a   +17h 출력할 음량
    .byte $DD,$7E,$10                               ; 95A1  ld a,(ix+010h)   타악인가
    .byte $B7                                       ; 95A4  or a
    .byte $CA,$B1,$95                               ; 95A5  jp z,b14_L_95B1
    .byte $DD,$7E,$14                               ; 95A8  ld a,(ix+014h)   타악: 단계 길이(+14h)를
    .byte $DD,$77,$13                               ; 95AB  ld (ix+013h),a   +13h 단계의 남은 틱에
    .byte $C3,$7E,$98                               ; 95AE  jp snd_write_volume_gated   음량과 믹서 출력

b14_L_95B1:
    .byte $DD,$7E,$01                               ; 95B1  ld a,(ix+001h)   효과음: 단계 길이(+01h)를
    .byte $DD,$77,$00                               ; 95B4  ld (ix+000h),a   +00h 남은 틱에
    .byte $C3,$7E,$98                               ; 95B7  jp snd_write_volume_gated   음량과 믹서 출력

; ---- snd_music_tick   95BAh  (원본 파일 1D5BAh)
; 음악 모드의 한 틱. 음이 끝나면 다음 명령을 읽고, 아니면 타악, 비브라토, 음량 포락선을 진행한다.
; 입력: IX = 채널 구조체, C. 들어오는 곳: snd_channel_step.
snd_music_tick:
    .byte $DD,$35,$00                               ; 95BA  dec (ix+000h)   +00h 음의 남은 틱
    .byte $CA,$FA,$94                               ; 95BD  jp z,b14_L_94FA   0이 되면 다음 명령을 읽음
    .byte $3A,$F7,$C0                               ; 95C0  ld a,(g_snd_hold)   0이 아니면 음악 채널이 시간만 세고 소리는 바꾸지 않음
    .byte $B7                                       ; 95C3  or a
    .byte $C0                                       ; 95C4  ret nz   비브라토와 포락선도 멈춤
    .byte $DD,$7E,$10                               ; 95C5  ld a,(ix+010h)   +10h 리듬 세트 번호
    .byte $B7                                       ; 95C8  or a
    .byte $C2,$7D,$97                               ; 95C9  jp nz,snd_drum_tick   타악 채널은 타악 단계 진행
    .byte $DD,$CB,$0F,$56                           ; 95CC  bit 2,(ix+00fh)   +0Fh bit2 = 비브라토 켬
    .byte $C4,$FD,$95                               ; 95D0  call nz,snd_vibrato   비브라토 진행

; 음량 포락선. 감쇠(처음 d틱, 매 틱 1씩 감소) → 유지 → 릴리스(남은 틱이 r 이하, 매 틱 1씩 감소).
; +0Ah는 음 시작 때 d + 길이다. 감쇠 중에는 한 틱에 2씩 줄어들어 d틱 뒤에 남은 틱(+00h)과 같아진다.
    .byte $DD,$35,$0A                               ; 95D3  dec (ix+00ah)   +0Ah 감쇠 카운터
    .byte $DD,$7E,$0A                               ; 95D6  ld a,(ix+00ah)
    .byte $DD,$BE,$00                               ; 95D9  cp (ix+000h)   남은 틱과 같으면 감쇠가 끝난 것
    .byte $C2,$EA,$95                               ; 95DC  jp nz,b14_L_95EA   다르면 감쇠 중
    .byte $5F                                       ; 95DF  ld e,a
    .byte $DD,$7E,$0D                               ; 95E0  ld a,(ix+00dh)   +0Dh 릴리스 틱 r
    .byte $BB                                       ; 95E3  cp e   r - 남은 틱
    .byte $D2,$ED,$95                               ; 95E4  jp nc,b14_L_95ED   남은 틱이 r 이하: 릴리스
    .byte $C3,$03,$98                               ; 95E7  jp snd_refresh_if_restored   유지: 음량을 바꾸지 않음

b14_L_95EA:
    .byte $DD,$35,$0A                               ; 95EA  dec (ix+00ah)   감쇠 중에는 카운터를 한 번 더 줄임

b14_L_95ED:
    .byte $DD,$7E,$08                               ; 95ED  ld a,(ix+008h)   +08h 현재 음량
    .byte $3D                                       ; 95F0  dec a
    .byte $FA,$03,$98                               ; 95F1  jp m,snd_refresh_if_restored   이미 0이면 더 줄이지 않음
    .byte $DD,$77,$08                               ; 95F4  ld (ix+008h),a   줄인 음량을 저장
    .byte $DD,$77,$17                               ; 95F7  ld (ix+017h),a   +17h 출력할 음량도 함께 바꿈
    .byte $C3,$7E,$98                               ; 95FA  jp snd_write_volume_gated   음량과 믹서 출력

; ---- snd_vibrato   95FDh  (원본 파일 1D5FDh)
; 비브라토. 음 시작 후 10틱을 기다린 다음, 일정 간격마다 톤 주기를 -폭, +폭으로 번갈아 바꾼다.
; +1Ch 매개변수(EC xx): 상위 4비트 = 전환 간격(틱), 하위 4비트 = 폭. 지연 10틱은 고정이다.
; 입력: IX, C. 파괴: AF, B, DE, HL. 부르는 곳: snd_music_tick.
snd_vibrato:
    .byte $DD,$CB,$0F,$46                           ; 95FD  bit 0,(ix+00fh)   +0Fh bit0 = 지연이 끝남
    .byte $C2,$14,$96                               ; 9601  jp nz,b14_L_9614   지연이 끝났으면 흔들기로
    .byte $DD,$7E,$1A                               ; 9604  ld a,(ix+01ah)   +1Ah 비브라토 카운터
    .byte $3C                                       ; 9607  inc a
    .byte $FE,$0A                                   ; 9608  cp 00ah   10틱 지연
    .byte $DA,$57,$96                               ; 960A  jp c,b14_L_9657   아직이면 카운터만 저장
    .byte $DD,$34,$0F                               ; 960D  inc (ix+00fh)   bit0을 켬: 다음 틱부터 흔들기 시작
    .byte $AF                                       ; 9610  xor a   카운터를 0부터 다시 셈
    .byte $C3,$57,$96                               ; 9611  jp b14_L_9657

; 지연이 끝난 뒤: 전환 간격이 되면 방향을 뒤집고 톤 주기를 바꾼다.
b14_L_9614:
    .byte $DD,$7E,$1C                               ; 9614  ld a,(ix+01ch)   +1Ch 매개변수
    .byte $E6,$F0                                   ; 9617  and 0f0h   상위 4비트 = 전환 간격
    .byte $0F                                       ; 9619  rrca
    .byte $0F                                       ; 961A  rrca
    .byte $0F                                       ; 961B  rrca
    .byte $0F                                       ; 961C  rrca
    .byte $5F                                       ; 961D  ld e,a   E = 간격(틱). 0과 1은 모두 매 틱 전환
    .byte $DD,$7E,$1A                               ; 961E  ld a,(ix+01ah)   +1Ah 카운터
    .byte $3C                                       ; 9621  inc a
    .byte $BB                                       ; 9622  cp e
    .byte $DA,$57,$96                               ; 9623  jp c,b14_L_9657   간격이 안 되었으면 카운터만 저장
    .byte $DD,$5E,$15                               ; 9626  ld e,(ix+015h)   DE = 현재 톤 주기(+15h/+16h)
    .byte $DD,$56,$16                               ; 9629  ld d,(ix+016h)
    .byte $DD,$7E,$1C                               ; 962C  ld a,(ix+01ch)
    .byte $E6,$0F                                   ; 962F  and 00fh   하위 4비트 = 폭
    .byte $47                                       ; 9631  ld b,a
    .byte $DD,$7E,$1B                               ; 9632  ld a,(ix+01bh)   +1Bh 방향. 00h와 FFh를 오감
    .byte $2F                                       ; 9635  cpl   방향을 뒤집음
    .byte $DD,$77,$1B                               ; 9636  ld (ix+01bh),a
    .byte $A7                                       ; 9639  and a   새 방향을 판정
    .byte $7B                                       ; 963A  ld a,e
    .byte $C2,$47,$96                               ; 963B  jp nz,b14_L_9647   FFh(첫 전환)면 뺌: 음이 높아짐
    .byte $80                                       ; 963E  add a,b   00h면 더함: 원래 주기로 돌아옴
    .byte $5F                                       ; 963F  ld e,a
    .byte $D2,$4D,$96                               ; 9640  jp nc,b14_L_964D
    .byte $14                                       ; 9643  inc d   자리올림
    .byte $C3,$4D,$96                               ; 9644  jp b14_L_964D

b14_L_9647:
    .byte $90                                       ; 9647  sub b   톤 주기 - 폭
    .byte $5F                                       ; 9648  ld e,a
    .byte $D2,$4D,$96                               ; 9649  jp nc,b14_L_964D
    .byte $15                                       ; 964C  dec d   빌림

b14_L_964D:
    .byte $DD,$73,$15                               ; 964D  ld (ix+015h),e   바뀐 주기를 저장
    .byte $DD,$72,$16                               ; 9650  ld (ix+016h),d
    .byte $CD,$0E,$98                               ; 9653  call snd_write_tone_gated   새 주기 출력
    .byte $AF                                       ; 9656  xor a   카운터를 0부터 다시 셈

b14_L_9657:
    .byte $DD,$77,$1A                               ; 9657  ld (ix+01ah),a   +1Ah 카운터 저장
    .byte $C9                                       ; 965A  ret

; ---- snd_parse_music   965Bh  (원본 파일 1D65Bh)
; 음악 명령을 읽는다. 설정 명령을 처리하면서 음표 바이트가 나올 때까지 진행한다.
; 형식: ([Dt] [Fv dr] (E8 | EC xx | EF))* [Dt] [Fv dr] [E0-E7 | E9-EB/ED/EE xx] 음표.
; Dt = 박자 단위 t틱. Fv dr = 시작 음량 v+1, 감쇠 d틱, 릴리스 r틱.
; 입력: HL = 읽을 위치, IX, C. FEh/FFh 검사는 94FAh에만 있으므로 설정 명령 뒤에는 FEh/FFh가 올 수 없다.
snd_parse_music:
    .byte $7E                                       ; 965B  ld a,(hl)
    .byte $E6,$F0                                   ; 965C  and 0f0h
    .byte $FE,$D0                                   ; 965E  cp 0d0h   Dxh = 박자 단위
    .byte $7E                                       ; 9660  ld a,(hl)   원래 바이트를 다시 읽음. ld는 플래그를 바꾸지 않음
    .byte $C2,$6B,$96                               ; 9661  jp nz,b14_L_966B   박자 단위가 아니면 다음 검사로
    .byte $E6,$0F                                   ; 9664  and 00fh
    .byte $DD,$77,$06                               ; 9666  ld (ix+006h),a   +06h 박자 단위(틱)
    .byte $23                                       ; 9669  inc hl
    .byte $7E                                       ; 966A  ld a,(hl)

; 음량 설정(Fv dr)을 읽는다.
b14_L_966B:
    .byte $FE,$F0                                   ; 966B  cp 0f0h   F0h 이상 = 음량 설정
    .byte $DA,$89,$96                               ; 966D  jp c,b14_L_9689   F0h 미만이면 다음 검사로
    .byte $E6,$0F                                   ; 9670  and 00fh
    .byte $3C                                       ; 9672  inc a   v+1. v = 0Fh면 10h가 되어 포락선 모드 비트가 서지만, 확인된 곡에는 없음
    .byte $DD,$77,$07                               ; 9673  ld (ix+007h),a   +07h 시작 음량
    .byte $23                                       ; 9676  inc hl
    .byte $7E                                       ; 9677  ld a,(hl)   두 번째 바이트 dr
    .byte $E6,$F0                                   ; 9678  and 0f0h   상위 4비트 d
    .byte $0F                                       ; 967A  rrca
    .byte $0F                                       ; 967B  rrca
    .byte $0F                                       ; 967C  rrca
    .byte $0F                                       ; 967D  rrca
    .byte $DD,$77,$0C                               ; 967E  ld (ix+00ch),a   +0Ch 감쇠 틱
    .byte $7E                                       ; 9681  ld a,(hl)
    .byte $E6,$0F                                   ; 9682  and 00fh   하위 4비트 r
    .byte $DD,$77,$0D                               ; 9684  ld (ix+00dh),a   +0Dh 릴리스 틱
    .byte $23                                       ; 9687  inc hl
    .byte $7E                                       ; 9688  ld a,(hl)

; Ex 명령을 가른다. E0h 미만이면 음표다.
b14_L_9689:
    .byte $FE,$E0                                   ; 9689  cp 0e0h   E0h 미만은 음표
    .byte $DA,$E0,$96                               ; 968B  jp c,b14_L_96E0
    .byte $E6,$0F                                   ; 968E  and 00fh   명령 번호 0-0Fh
    .byte $FE,$08                                   ; 9690  cp 008h
    .byte $DA,$DB,$96                               ; 9692  jp c,b14_L_96DB   E0h-E7h: 옥타브
    .byte $28,$3C                                   ; 9695  jr z,b14_L_96D3   E8h: 디튠
    .byte $FE,$0C                                   ; 9697  cp 00ch
    .byte $CA,$C7,$96                               ; 9699  jp z,b14_L_96C7   ECh: 비브라토
    .byte $FE,$0F                                   ; 969C  cp 00fh
    .byte $CA,$A9,$96                               ; 969E  jp z,b14_L_96A9   EFh: 효과 해제
    .byte $23                                       ; 96A1  inc hl   나머지(E9h-EBh, EDh, EEh): 리듬 세트 선택
    .byte $7E                                       ; 96A2  ld a,(hl)   리듬 세트 번호를 읽음
    .byte $DD,$77,$10                               ; 96A3  ld (ix+010h),a   +10h 리듬 세트 번호. 0이 아니면 음표가 타악이 됨
    .byte $C3,$DE,$96                               ; 96A6  jp b14_L_96DE   다음 바이트는 곧바로 음표로 읽음

; EFh: 비브라토, 디튠, 리듬을 모두 해제한다. 그 뒤 다음 명령을 계속 읽는다.
b14_L_96A9:
    .byte $AF                                       ; 96A9  xor a
    .byte $DD,$77,$0F                               ; 96AA  ld (ix+00fh),a   +0Fh 비브라토와 디튠 해제
    .byte $DD,$77,$10                               ; 96AD  ld (ix+010h),a   +10h 리듬 해제: 보통 음으로 돌아감
    .byte $23                                       ; 96B0  inc hl
    .byte $3A,$F7,$C0                               ; 96B1  ld a,(g_snd_hold)   소리 억제 중이 아니면
    .byte $B7                                       ; 96B4  or a
    .byte $CA,$5B,$96                               ; 96B5  jp z,snd_parse_music   다음 명령으로
    .byte $AF                                       ; 96B8  xor a
    .byte $DD,$77,$05                               ; 96B9  ld (ix+005h),a   +05h 믹서 비트 = 0: 톤과 노이즈 끔
    .byte $DD,$77,$17                               ; 96BC  ld (ix+017h),a   +17h 출력할 음량 = 0
    .byte $E5                                       ; 96BF  push hl
    .byte $CD,$7E,$98                               ; 96C0  call snd_write_volume_gated   무음을 씀. 채널 3이면 C가 5로 바뀐 채 돌아옴
    .byte $E1                                       ; 96C3  pop hl
    .byte $C3,$5B,$96                               ; 96C4  jp snd_parse_music

; EC xx: 비브라토를 켜고 매개변수를 저장한다.
b14_L_96C7:
    .byte $DD,$CB,$0F,$D6                           ; 96C7  set 2,(ix+00fh)   +0Fh bit2 = 비브라토 켬
    .byte $23                                       ; 96CB  inc hl
    .byte $7E                                       ; 96CC  ld a,(hl)   매개변수 바이트
    .byte $DD,$77,$1C                               ; 96CD  ld (ix+01ch),a   +1Ch 매개변수 (상위 = 전환 간격, 하위 = 폭)
    .byte $C3,$D7,$96                               ; 96D0  jp b14_L_96D7

; E8h: 디튠을 켠다. 톤 주기를 출력할 때 1을 더한다.
b14_L_96D3:
    .byte $DD,$CB,$0F,$DE                           ; 96D3  set 3,(ix+00fh)   +0Fh bit3 = 디튠 켬

b14_L_96D7:
    .byte $23                                       ; 96D7  inc hl   다음 명령으로
    .byte $C3,$5B,$96                               ; 96D8  jp snd_parse_music   설정 명령을 계속 읽음

; E0h-E7h: 옥타브. 숫자가 클수록 낮은 음이다. 뒤에는 반드시 음표가 온다.
b14_L_96DB:
    .byte $DD,$77,$09                               ; 96DB  ld (ix+009h),a   +09h 옥타브: 톤 주기를 왼쪽으로 민 횟수

b14_L_96DE:
    .byte $23                                       ; 96DE  inc hl   명령 검사 없이 다음 바이트를 음표로 읽음
    .byte $7E                                       ; 96DF  ld a,(hl)

; 음표 바이트. 상위 4비트 = 음높이(0-11, 12 = 쉼표) 또는 타악 번호, 하위 4비트 = 길이-1.
b14_L_96E0:
    .byte $E6,$0F                                   ; 96E0  and 00fh   길이-1
    .byte $47                                       ; 96E2  ld b,a
    .byte $DD,$7E,$06                               ; 96E3  ld a,(ix+006h)   +06h 박자 단위. ld는 플래그를 바꾸지 않음
    .byte $28,$05                                   ; 96E6  jr z,b14_L_96ED   길이가 1이면 박자 단위 그대로

b14_L_96E8:
    .byte $DD,$86,$06                               ; 96E8  add a,(ix+006h)   박자 단위 * 길이 (8비트)
    .byte $10,$FB                                   ; 96EB  djnz b14_L_96E8   길이-1번 더함

b14_L_96ED:
    .byte $DD,$77,$01                               ; 96ED  ld (ix+001h),a   +01h 음 길이(틱)
    .byte $7E                                       ; 96F0  ld a,(hl)
    .byte $CD,$35,$99                               ; 96F1  call snd_set_ptr   다음 읽기 위치 = HL+1. A는 그대로
    .byte $E6,$F0                                   ; 96F4  and 0f0h   상위 4비트
    .byte $0F                                       ; 96F6  rrca
    .byte $0F                                       ; 96F7  rrca
    .byte $0F                                       ; 96F8  rrca
    .byte $0F                                       ; 96F9  rrca
    .byte $47                                       ; 96FA  ld b,a   B = 음높이 또는 타악 번호
    .byte $DD,$7E,$10                               ; 96FB  ld a,(ix+010h)   +10h 리듬 세트가 있으면
    .byte $B7                                       ; 96FE  or a
    .byte $20,$4E                                   ; 96FF  jr nz,b14_L_974F   타악으로

; 새 음을 시작한다. 음량과 비브라토 상태를 초기화하고, 주기 표와 옥타브로 톤 주기를 구해 출력한다.
    .byte $78                                       ; 9701  ld a,b
    .byte $D6,$0C                                   ; 9702  sub 00ch   12 = 쉼표
    .byte $CA,$A3,$97                               ; 9704  jp z,b14_L_97A3   쉼표 처리로
    .byte $DD,$7E,$07                               ; 9707  ld a,(ix+007h)   +07h 시작 음량을
    .byte $DD,$77,$08                               ; 970A  ld (ix+008h),a   +08h 현재 음량과
    .byte $DD,$77,$17                               ; 970D  ld (ix+017h),a   +17h 출력할 음량에
    .byte $DD,$CB,$0F,$86                           ; 9710  res 0,(ix+00fh)   비브라토 지연을 처음부터 다시
    .byte $AF                                       ; 9714  xor a
    .byte $DD,$77,$1A                               ; 9715  ld (ix+01ah),a   +1Ah 비브라토 카운터 = 0
    .byte $DD,$77,$1B                               ; 9718  ld (ix+01bh),a   +1Bh 비브라토 방향 = 0: 첫 전환은 빼기
    .byte $DD,$5E,$01                               ; 971B  ld e,(ix+001h)   E = 음 길이
    .byte $DD,$73,$00                               ; 971E  ld (ix+000h),e   +00h 남은 틱 = 음 길이
    .byte $3A,$F7,$C0                               ; 9721  ld a,(g_snd_hold)   소리 억제 중이면
    .byte $B7                                       ; 9724  or a
    .byte $C0                                       ; 9725  ret nz   PSG에 쓰지 않음
    .byte $DD,$7E,$0C                               ; 9726  ld a,(ix+00ch)   +0Ch 감쇠 틱
    .byte $83                                       ; 9729  add a,e
    .byte $DD,$77,$0A                               ; 972A  ld (ix+00ah),a   +0Ah 감쇠 카운터 = 감쇠 틱 + 길이
    .byte $78                                       ; 972D  ld a,b
    .byte $21,$54,$98                               ; 972E  ld hl,snd_note_periods   옥타브 0의 톤 주기 12개
    .byte $85                                       ; 9731  add a,l   음높이를 더해 자리를 구함
    .byte $6F                                       ; 9732  ld l,a
    .byte $30,$01                                   ; 9733  jr nc,b14_L_9736
    .byte $24                                       ; 9735  inc h

b14_L_9736:
    .byte $6E                                       ; 9736  ld l,(hl)   L = 옥타브 0의 톤 주기
    .byte $26,$00                                   ; 9737  ld h,000h
    .byte $DD,$7E,$09                               ; 9739  ld a,(ix+009h)   +09h 옥타브
    .byte $B7                                       ; 973C  or a
    .byte $28,$04                                   ; 973D  jr z,b14_L_9743   0이면 그대로
    .byte $47                                       ; 973F  ld b,a

b14_L_9740:
    .byte $29                                       ; 9740  add hl,hl   옥타브마다 주기 2배 = 한 옥타브 낮은 음
    .byte $10,$FD                                   ; 9741  djnz b14_L_9740

b14_L_9743:
    .byte $DD,$75,$15                               ; 9743  ld (ix+015h),l   +15h/+16h 톤 주기
    .byte $DD,$74,$16                               ; 9746  ld (ix+016h),h
    .byte $CD,$0E,$98                               ; 9749  call snd_write_tone_gated   톤 주기 출력
    .byte $C3,$7E,$98                               ; 974C  jp snd_write_volume_gated   음량과 믹서 출력

; 타악을 시작한다. 리듬 세트 표에서 타악 번호의 단계 목록을 찾아 첫 단계를 바로 출력한다.
; 입력: A = 리듬 세트 번호(1부터), B = 타악 번호(0-11). 번호 12도 쉼표로 다루지 않는다.
; 첫 단계에는 FFh 검사가 없어 FFh만 있는 타악을 치면 안 된다. 확인된 곡에는 그런 곳이 없다.
b14_L_974F:
    .byte $87                                       ; 974F  add a,a
    .byte $11,$74,$99                               ; 9750  ld de,snd_rhythm_set_ptr_base   9974h = tbl_rhythm_set_ptr - 2. 세트 번호가 1부터라서 앞의 코드 주소를 기준으로 씀
    .byte $83                                       ; 9753  add a,e   + 세트 번호*2
    .byte $5F                                       ; 9754  ld e,a
    .byte $30,$01                                   ; 9755  jr nc,b14_L_9758
    .byte $14                                       ; 9757  inc d

b14_L_9758:
    .byte $1A                                       ; 9758  ld a,(de)   HL = 세트의 타악 표
    .byte $6F                                       ; 9759  ld l,a
    .byte $13                                       ; 975A  inc de
    .byte $1A                                       ; 975B  ld a,(de)
    .byte $67                                       ; 975C  ld h,a
    .byte $DD,$7E,$01                               ; 975D  ld a,(ix+001h)   음 길이를 남은 틱에
    .byte $DD,$77,$00                               ; 9760  ld (ix+000h),a
    .byte $3A,$F7,$C0                               ; 9763  ld a,(g_snd_hold)   소리 억제 중이면
    .byte $B7                                       ; 9766  or a
    .byte $C0                                       ; 9767  ret nz   단계를 시작하지 않음
    .byte $78                                       ; 9768  ld a,b   타악 번호*2
    .byte $87                                       ; 9769  add a,a
    .byte $85                                       ; 976A  add a,l
    .byte $6F                                       ; 976B  ld l,a
    .byte $30,$01                                   ; 976C  jr nc,b14_L_976F
    .byte $24                                       ; 976E  inc h

b14_L_976F:
    .byte $5E                                       ; 976F  ld e,(hl)   DE = 타악 단계 목록
    .byte $DD,$73,$11                               ; 9770  ld (ix+011h),e   +11h/+12h 타악 단계 위치
    .byte $23                                       ; 9773  inc hl
    .byte $56                                       ; 9774  ld d,(hl)
    .byte $DD,$72,$12                               ; 9775  ld (ix+012h),d
    .byte $EB                                       ; 9778  ex de,hl   HL = 첫 단계
    .byte $7E                                       ; 9779  ld a,(hl)
    .byte $C3,$11,$95                               ; 977A  jp snd_parse_raw   +10h가 0이 아니므로 타악으로 처리됨

; ---- snd_drum_tick   977Dh  (원본 파일 1D77Dh)
; 타악 채널의 한 틱. 단계가 끝나면 다음 단계를 읽고, 목록이 끝나면(FFh) 음표가 끝날 때까지 무음으로 둔다.
snd_drum_tick:
    .byte $DD,$35,$13                               ; 977D  dec (ix+013h)   +13h 단계의 남은 틱
    .byte $C0                                       ; 9780  ret nz   단계가 이어지는 중
    .byte $DD,$6E,$11                               ; 9781  ld l,(ix+011h)   HL = 다음 단계 위치
    .byte $DD,$66,$12                               ; 9784  ld h,(ix+012h)
    .byte $7E                                       ; 9787  ld a,(hl)
    .byte $FE,$FF                                   ; 9788  cp 0ffh   FFh = 목록의 끝
    .byte $28,$0D                                   ; 978A  jr z,b14_L_9799   끝이면 무음으로
    .byte $C3,$11,$95                               ; 978C  jp snd_parse_raw   다음 단계를 읽어 출력

; 타악 단계의 다음 위치를 저장하고 출력으로 돌아간다. HL은 마지막으로 읽은 바이트를 가리킨다.
b14_L_978F:
    .byte $23                                       ; 978F  inc hl
    .byte $DD,$75,$11                               ; 9790  ld (ix+011h),l   +11h/+12h 다음 단계 위치
    .byte $DD,$74,$12                               ; 9793  ld (ix+012h),h
    .byte $C3,$8F,$95                               ; 9796  jp b14_L_958F   톤 주기와 음량 출력으로

; 타악 목록 끝: 톤과 노이즈를 끄고 음량 0을 쓴다. +13h가 0에서 줄어들어, 긴 음표면 256틱 뒤에 다시 온다.
b14_L_9799:
    .byte $AF                                       ; 9799  xor a
    .byte $DD,$77,$05                               ; 979A  ld (ix+005h),a   +05h 믹서 비트 = 0
    .byte $DD,$77,$17                               ; 979D  ld (ix+017h),a   +17h 출력할 음량 = 0
    .byte $C3,$7E,$98                               ; 97A0  jp snd_write_volume_gated   무음 출력

; 쉼표. 톤 주기와 출력 음량을 0으로 한다.
; +08h(현재 음량)와 비브라토 상태는 지우지 않아, 다음 틱의 포락선이 앞 음의 음량에서 이어 쓸 수 있다.
b14_L_97A3:
    .byte $AF                                       ; 97A3  xor a
    .byte $DD,$77,$15                               ; 97A4  ld (ix+015h),a   +15h/+16h 톤 주기 = 0
    .byte $DD,$77,$16                               ; 97A7  ld (ix+016h),a
    .byte $DD,$77,$17                               ; 97AA  ld (ix+017h),a   +17h 출력할 음량 = 0
    .byte $DD,$7E,$01                               ; 97AD  ld a,(ix+001h)   쉼표 길이를 남은 틱에
    .byte $DD,$77,$00                               ; 97B0  ld (ix+000h),a
    .byte $CD,$0E,$98                               ; 97B3  call snd_write_tone_gated   주기 0 출력. 음악 모드라 +05h는 톤만 켬이 됨
    .byte $C3,$7E,$98                               ; 97B6  jp snd_write_volume_gated   음량 0 출력

; ---- snd_end_or_return   97B9h  (원본 파일 1D7B9h)
; 시퀀스의 FFh 처리. 서브루틴 안이면 복귀해서 바로 이어 읽고, 아니면 채널을 끝낸다.
; 입력: IX, C. 부르는 곳: snd_channel_step의 FFh, snd_tick(쉬는 음악 채널).
snd_end_or_return:
    .byte $DD,$7E,$19                               ; 97B9  ld a,(ix+019h)   +19h 복귀 주소 상위. 0이면 서브루틴 안이 아님
    .byte $B7                                       ; 97BC  or a
    .byte $CA,$D4,$97                               ; 97BD  jp z,b14_L_97D4   0이면 채널 끝
    .byte $DD,$77,$04                               ; 97C0  ld (ix+004h),a   읽기 위치 = 복귀 주소
    .byte $DD,$7E,$18                               ; 97C3  ld a,(ix+018h)
    .byte $DD,$77,$03                               ; 97C6  ld (ix+003h),a
    .byte $DD,$36,$19,$00                           ; 97C9  ld (ix+019h),000h   복귀 주소를 비움 (한 단계만 기억함)
    .byte $DD,$36,$00,$01                           ; 97CD  ld (ix+000h),001h   남은 틱 1: 아래에서 0이 되어 바로 읽음
    .byte $C3,$EA,$94                               ; 97D1  jp snd_channel_step   같은 틱에 이어서 읽음

; 채널을 끝내고 무음으로 만든다. 효과음 채널이면 PSG C를 음악 채널 2에 돌려준다.
; 돌려줄 때 음악 채널 2의 실제 음량(+08h)이 아니라 고정값 8을 쓴다. 다음 음량 변화까지 그 값이 남는다.
b14_L_97D4:
    .byte $AF                                       ; 97D4  xor a
    .byte $DD,$77,$02                               ; 97D5  ld (ix+002h),a   +02h 사운드 번호 = 0: 쉬는 채널
    .byte $DD,$77,$05                               ; 97D8  ld (ix+005h),a   +05h 믹서 비트 = 0
    .byte $DD,$77,$0B                               ; 97DB  ld (ix+00bh),a   +0Bh 반복 카운터 = 0
    .byte $DD,$77,$10                               ; 97DE  ld (ix+010h),a   +10h 리듬 세트 = 없음
    .byte $DD,$77,$15                               ; 97E1  ld (ix+015h),a   +15h/+16h 톤 주기 = 0
    .byte $DD,$77,$16                               ; 97E4  ld (ix+016h),a
    .byte $DD,$77,$17                               ; 97E7  ld (ix+017h),a   +17h 출력할 음량 = 0
    .byte $DD,$77,$1B                               ; 97EA  ld (ix+01bh),a   +1Bh 비브라토 방향 = 0
    .byte $79                                       ; 97ED  ld a,c
    .byte $FE,$07                                   ; 97EE  cp 007h   7 = 효과음 채널
    .byte $DA,$7E,$98                               ; 97F0  jp c,snd_write_volume_gated   음악 채널은 음량 0을 쓰고 끝
    .byte $0D                                       ; 97F3  dec c   C = 5: PSG C의 레지스터
    .byte $0D                                       ; 97F4  dec c
    .byte $DD,$21,$50,$C0                           ; 97F5  ld ix,g_snd_ch2   IX = 음악 채널 2
    .byte $DD,$36,$17,$08                           ; 97F9  ld (ix+017h),008h   출력 음량을 8로 고정
    .byte $CD,$2C,$98                               ; 97FD  call snd_write_tone   음악의 톤 주기를 다시 씀
    .byte $C3,$96,$98                               ; 9800  jp snd_write_volume   음량과 믹서를 다시 씀

; ---- snd_refresh_if_restored   9803h  (원본 파일 1D803h)
; 보관한 음악을 되살린 틱에만 톤 주기와 음량을 다시 쓴다. 다른 틱에는 아무것도 하지 않는다.
; 입력: IX, C. 부르는 곳: 단계가 이어지는 원시 모드, 유지 중이거나 음량이 0인 음악 모드.
snd_refresh_if_restored:
    .byte $3A,$F3,$C0                               ; 9803  ld a,(g_snd_restored_flag)   이번 틱에 되살렸는가
    .byte $B7                                       ; 9806  or a
    .byte $C8                                       ; 9807  ret z   아니면 PSG 값이 그대로이므로 끝
    .byte $CD,$0E,$98                               ; 9808  call snd_write_tone_gated   톤 주기를 다시 씀
    .byte $C3,$7E,$98                               ; 980B  jp snd_write_volume_gated   음량과 믹서를 다시 씀

; ---- snd_write_tone_gated   980Eh  (원본 파일 1D80Eh)
; 톤 주기를 출력하되, PSG C는 효과음이 울리는 동안 효과음 채널만 쓰게 한다.
; 입력: IX, C = 1/3/5/7. C는 보존된다. 파괴: AF, E, HL.
snd_write_tone_gated:
    .byte $3A,$72,$C0                               ; 980E  ld a,(g_snd_ch3_id)   E = 재생 중인 효과음 번호 (0 = 없음)
    .byte $5F                                       ; 9811  ld e,a
    .byte $79                                       ; 9812  ld a,c
    .byte $FE,$05                                   ; 9813  cp 005h   5 = 음악 채널 2
    .byte $DA,$2C,$98                               ; 9815  jp c,snd_write_tone   채널 0, 1은 그대로 출력
    .byte $C2,$21,$98                               ; 9818  jp nz,b14_L_9821   7 = 효과음 채널
    .byte $7B                                       ; 981B  ld a,e
    .byte $B7                                       ; 981C  or a
    .byte $C0                                       ; 981D  ret nz   효과음 중이면 음악 채널 2는 출력하지 않음
    .byte $C3,$2C,$98                               ; 981E  jp snd_write_tone

; 효과음 채널: C를 7에서 5로 바꿔 PSG C에 쓰고 되돌린다.
b14_L_9821:
    .byte $7B                                       ; 9821  ld a,e
    .byte $B7                                       ; 9822  or a
    .byte $C8                                       ; 9823  ret z   효과음이 없으면 쓰지 않음
    .byte $0D                                       ; 9824  dec c   레지스터 7 → 5: PSG C의 톤 주기
    .byte $0D                                       ; 9825  dec c
    .byte $CD,$2C,$98                               ; 9826  call snd_write_tone
    .byte $0C                                       ; 9829  inc c   C를 7로 되돌림
    .byte $0C                                       ; 982A  inc c
    .byte $C9                                       ; 982B  ret

; ---- snd_write_tone   982Ch  (원본 파일 1D82Ch)
; 톤 주기를 PSG 레지스터 C(상위)와 C-1(하위)에 쓴다. 디튠이면 1을 더해 쓴다.
; 입력: IX, C = 1/3/5. 파괴: AF, E, HL. 음악 모드의 보통 음이면 +05h를 2(톤만)로 바꾼다.
snd_write_tone:
    .byte $DD,$6E,$15                               ; 982C  ld l,(ix+015h)   HL = 톤 주기
    .byte $DD,$66,$16                               ; 982F  ld h,(ix+016h)
    .byte $DD,$CB,$0F,$5E                           ; 9832  bit 3,(ix+00fh)   +0Fh bit3 = 디튠
    .byte $CA,$3A,$98                               ; 9836  jp z,b14_L_983A
    .byte $23                                       ; 9839  inc hl   출력 값에만 1을 더함. 저장된 주기는 그대로

b14_L_983A:
    .byte $79                                       ; 983A  ld a,c   레지스터 C = 1/3/5: 주기 상위
    .byte $5C                                       ; 983B  ld e,h
    .byte $CD,$93,$00                               ; 983C  call WRTPSG   주기 상위 출력
    .byte $79                                       ; 983F  ld a,c
    .byte $3D                                       ; 9840  dec a   레지스터 C-1 = 0/2/4: 주기 하위
    .byte $5D                                       ; 9841  ld e,l
    .byte $CD,$93,$00                               ; 9842  call WRTPSG   주기 하위 출력
    .byte $DD,$7E,$10                               ; 9845  ld a,(ix+010h)   +10h 리듬 세트
    .byte $B7                                       ; 9848  or a
    .byte $C0                                       ; 9849  ret nz   타악은 단계가 정한 믹서 비트를 유지
    .byte $DD,$7E,$0E                               ; 984A  ld a,(ix+00eh)   +0Eh 모드
    .byte $B7                                       ; 984D  or a
    .byte $C8                                       ; 984E  ret z   원시 모드도 유지
    .byte $DD,$36,$05,$02                           ; 984F  ld (ix+005h),002h   +05h = 2: 톤만 켬
    .byte $C9                                       ; 9853  ret

; ---- snd_note_periods   9854h-985Fh  (원본 파일 1D854h, 12바이트)
; 옥타브 0의 톤 주기 12개(C, C#, D, ... B 순). 한 항목 1바이트, 색인 = 음높이.
; 값은 107, 101, 95, 90, 85, 80, 76, 71, 67, 64, 60, 57. 아래 옥타브는 이 값을 왼쪽으로 민다.
; 읽는 곳: 새 음 처리(972Eh). 음높이 13-15는 표 밖을 읽지만 확인된 곡에는 없다.
snd_note_periods:
    .byte $6B,$65,$5F,$5A,$55,$50,$4C,$47,$43,$40,$3C,$39 ; 9854  C, C#, D, D#, E, F, F#, G, G#, A, A#, B

; ---- snd_fade_step   9860h  (원본 파일 1D860h)
; 페이드아웃 한 틱. 16틱마다 감쇠량을 1 늘리고, 9가 되면(144틱) g_snd_fade_next_id를 새로 재생한다.
; 입력: 없음. 파괴: AF, BC, DE, HL. 부르는 곳: snd_tick(g_snd_fade_next_id가 0이 아닐 때).
snd_fade_step:
    .byte $21,$F5,$C0                               ; 9860  ld hl,g_snd_fade_ticks
    .byte $34                                       ; 9863  inc (hl)   틱 카운터
    .byte $7E                                       ; 9864  ld a,(hl)
    .byte $FE,$10                                   ; 9865  cp 010h   16틱이 안 되었으면 끝
    .byte $D8                                       ; 9867  ret c
    .byte $36,$00                                   ; 9868  ld (hl),000h   카운터를 다시 0부터
    .byte $23                                       ; 986A  inc hl   다음 변수인 감쇠량(g_snd_fade_atten)으로
    .byte $34                                       ; 986B  inc (hl)   감쇠량 +1: 음악 음량이 1 낮아짐
    .byte $7E                                       ; 986C  ld a,(hl)
    .byte $FE,$09                                   ; 986D  cp 009h   9 미만이면 계속
    .byte $D8                                       ; 986F  ret c
    .byte $AF                                       ; 9870  xor a
    .byte $21,$F4,$C0                               ; 9871  ld hl,g_snd_fade_next_id
    .byte $5E                                       ; 9874  ld e,(hl)   E = 이어서 재생할 번호
    .byte $77                                       ; 9875  ld (hl),a   g_snd_fade_next_id = 0: 페이드 끝
    .byte $2C                                       ; 9876  inc l
    .byte $77                                       ; 9877  ld (hl),a   틱 카운터(g_snd_fade_ticks) = 0
    .byte $2C                                       ; 9878  inc l
    .byte $77                                       ; 9879  ld (hl),a   g_snd_fade_atten = 0: 음량을 원래대로
    .byte $7B                                       ; 987A  ld a,e   A = 이어서 재생할 번호
    .byte $C3,$00,$94                               ; 987B  jp snd_request   새 번호 재생을 요청하고 끝

; ---- snd_write_volume_gated   987Eh  (원본 파일 1D87Eh)
; 음량과 믹서를 출력하되, PSG C는 효과음이 울리는 동안 효과음 채널만 쓰게 한다.
; 입력: IX, C = 1/3/5/7. 파괴: AF, B, DE, H.
; 채널 3이면 C를 7에서 5로 바꾼 채 돌아간다. snd_write_tone_gated와 달리 되돌리지 않는다.
snd_write_volume_gated:
    .byte $3A,$72,$C0                               ; 987E  ld a,(g_snd_ch3_id)   E = 재생 중인 효과음 번호 (0 = 없음)
    .byte $5F                                       ; 9881  ld e,a
    .byte $79                                       ; 9882  ld a,c
    .byte $FE,$05                                   ; 9883  cp 005h   5 = 음악 채널 2
    .byte $DA,$96,$98                               ; 9885  jp c,snd_write_volume   채널 0, 1은 그대로 출력
    .byte $C2,$91,$98                               ; 9888  jp nz,b14_L_9891   7 = 효과음 채널
    .byte $7B                                       ; 988B  ld a,e
    .byte $B7                                       ; 988C  or a
    .byte $C0                                       ; 988D  ret nz   효과음 중이면 음악 채널 2는 출력하지 않음
    .byte $C3,$96,$98                               ; 988E  jp snd_write_volume

; 효과음 채널: C를 5로 바꾸고 아래 snd_write_volume으로 이어진다.
b14_L_9891:
    .byte $7B                                       ; 9891  ld a,e
    .byte $B7                                       ; 9892  or a
    .byte $C8                                       ; 9893  ret z   효과음이 없으면 쓰지 않음
    .byte $0D                                       ; 9894  dec c   채널 구분 7 → 5: PSG C. 되돌리지 않음
    .byte $0D                                       ; 9895  dec c

; ---- snd_write_volume   9896h  (원본 파일 1D896h)
; 믹서와 음량 레지스터를 쓴다. 페이드아웃 감쇠와 하드웨어 포락선을 처리한다.
; 입력: IX, C = 1/3/5. 파괴: AF, B, DE, H.
; 페이드 중 음량 - 감쇠가 음수면 0을 쓰지 않고 그냥 돌아가므로, 음량 레지스터에 이전 값이 남는다.
snd_write_volume:
    .byte $CD,$3D,$99                               ; 9896  call snd_set_mixer   믹서 비트를 먼저 반영
    .byte $79                                       ; 9899  ld a,c
    .byte $0F                                       ; 989A  rrca   C = 1/3/5를 80h/81h/82h로 바꿈
    .byte $C6,$88                                   ; 989B  add a,088h   D = 8/9/10: 음량 레지스터 번호
    .byte $57                                       ; 989D  ld d,a
    .byte $DD,$66,$17                               ; 989E  ld h,(ix+017h)   H = +17h 출력할 음량
    .byte $DD,$7E,$0E                               ; 98A1  ld a,(ix+00eh)   +0Eh 모드
    .byte $B7                                       ; 98A4  or a
    .byte $28,$11                                   ; 98A5  jr z,b14_L_98B8   원시 모드(효과음)는 페이드의 영향을 받지 않음
    .byte $3A,$F6,$C0                               ; 98A7  ld a,(g_snd_fade_atten)   페이드아웃 감쇠량
    .byte $B7                                       ; 98AA  or a
    .byte $CA,$B8,$98                               ; 98AB  jp z,b14_L_98B8   0이면 그대로
    .byte $5F                                       ; 98AE  ld e,a
    .byte $7C                                       ; 98AF  ld a,h
    .byte $93                                       ; 98B0  sub e   음량 - 감쇠량
    .byte $F8                                       ; 98B1  ret m   음수면 쓰지 않음
    .byte $DD,$CB,$05,$5E                           ; 98B2  bit 3,(ix+005h)   +05h bit3 = 하드웨어 포락선
    .byte $C0                                       ; 98B6  ret nz   포락선이면 페이드 중에는 쓰지 않음
    .byte $67                                       ; 98B7  ld h,a   줄인 음량

; 하드웨어 포락선이면 음량 대신 R13에 모양을 쓰고, 음량 레지스터는 포락선 모드(10h)로 둔다.
b14_L_98B8:
    .byte $DD,$7E,$05                               ; 98B8  ld a,(ix+005h)
    .byte $CB,$5F                                   ; 98BB  bit 3,a   bit3 = 하드웨어 포락선
    .byte $CA,$CC,$98                               ; 98BD  jp z,b14_L_98CC   아니면 음량을 그대로 씀
    .byte $CB,$57                                   ; 98C0  bit 2,a   bit2 = 진행 중인 포락선을 유지
    .byte $C0                                       ; 98C2  ret nz   R13에 쓰면 포락선이 처음부터 다시 시작되므로 쓰지 않음
    .byte $5C                                       ; 98C3  ld e,h   음량 자리의 값이 포락선 모양
    .byte $3E,$0D                                   ; 98C4  ld a,00dh   PSG R13 = 포락선 모양 (쓰는 순간 시작)
    .byte $CD,$93,$00                               ; 98C6  call WRTPSG   포락선 시작
    .byte $3E,$10                                   ; 98C9  ld a,010h   음량 레지스터 bit4 = 포락선이 음량을 정함
    .byte $67                                       ; 98CB  ld h,a

b14_L_98CC:
    .byte $7A                                       ; 98CC  ld a,d   R8/R9/R10 = 음량
    .byte $5C                                       ; 98CD  ld e,h
    .byte $C3,$93,$00                               ; 98CE  jp WRTPSG   음량 레지스터 출력

; ---- snd_copy_music_state   98D1h  (원본 파일 1D8D1h)
; 음악 채널 0-2의 구조체(60h바이트)를 복사하고 되살리기 요청을 지운다. 보관과 되살리기에 함께 쓴다.
; 입력: HL = 원본, DE = 대상, A = 보존할 값. 출력: C = 들어올 때의 A, A = 0, B = 0. 파괴: DE, HL, F.
; 부르는 곳: snd_request(보관), snd_tick(되살리기).
snd_copy_music_state:
    .byte $01,$60,$00                               ; 98D1  ld bc,00060h   구조체 20h바이트 x 3채널
    .byte $ED,$B0                                   ; 98D4  ldir   HL에서 DE로 복사
    .byte $4F                                       ; 98D6  ld c,a   사운드 번호를 C로 되돌림
    .byte $AF                                       ; 98D7  xor a
    .byte $32,$F1,$C0                               ; 98D8  ld (g_snd_resume_req),a   되살리기 요청을 지움
    .byte $C9                                       ; 98DB  ret

; ---- snd_cmd_FE   98DCh  (원본 파일 1D8DCh)
; 시퀀스의 FEh 명령. FE 00 = 음악/원시 모드 전환, FE FF 하위 상위 = 서브루틴 호출, FE n 하위 상위 = 구간 반복.
; 반복은 구간을 모두 n번 재생한다. n = 82h-FEh면 카운터가 늘지 않아 끝없이 반복한다(데이터에는 FEh만 있음).
; 입력: HL = FEh의 위치, IX, C. 반복 카운터(+0Bh)는 채널에 하나뿐이라 반복을 겹칠 수 없다.
snd_cmd_FE:
    .byte $23                                       ; 98DC  inc hl   두 번째 바이트 n
    .byte $7E                                       ; 98DD  ld a,(hl)
    .byte $B7                                       ; 98DE  or a
    .byte $28,$2D                                   ; 98DF  jr z,b14_L_990E   00h: 모드 전환
    .byte $3C                                       ; 98E1  inc a   FFh면 0이 됨
    .byte $28,$3C                                   ; 98E2  jr z,b14_L_9920   FFh: 서브루틴 호출
    .byte $DD,$7E,$0B                               ; 98E4  ld a,(ix+00bh)   +0Bh 끝낸 반복 횟수
    .byte $3C                                       ; 98E7  inc a
    .byte $BE                                       ; 98E8  cp (hl)   이번까지의 횟수 - n
    .byte $28,$14                                   ; 98E9  jr z,b14_L_98FF   n번을 다 돌았으면 다음 명령으로
    .byte $FA,$EF,$98                               ; 98EB  jp m,b14_L_98EF   음수(아직 부족)면 늘린 값을 저장
    .byte $3D                                       ; 98EE  dec a   양수(n이 82h 이상): 카운터를 늘리지 않아 무한 반복

b14_L_98EF:
    .byte $DD,$77,$0B                               ; 98EF  ld (ix+00bh),a   반복 카운터 저장
    .byte $23                                       ; 98F2  inc hl
    .byte $7E                                       ; 98F3  ld a,(hl)
    .byte $DD,$77,$03                               ; 98F4  ld (ix+003h),a   읽기 위치 = 구간의 처음 (하위)
    .byte $23                                       ; 98F7  inc hl
    .byte $7E                                       ; 98F8  ld a,(hl)
    .byte $DD,$77,$04                               ; 98F9  ld (ix+004h),a   읽기 위치 상위
    .byte $C3,$08,$99                               ; 98FC  jp b14_L_9908   구간의 처음부터 다시 읽음

; 반복 끝: 주소 2바이트를 건너뛰고 카운터를 지운다.
b14_L_98FF:
    .byte $23                                       ; 98FF  inc hl   주소 바이트를 건너뜀
    .byte $23                                       ; 9900  inc hl
    .byte $AF                                       ; 9901  xor a
    .byte $DD,$77,$0B                               ; 9902  ld (ix+00bh),a   다음 반복 명령을 위해 카운터 = 0

b14_L_9905:
    .byte $CD,$35,$99                               ; 9905  call snd_set_ptr   다음 읽기 위치 = HL+1

b14_L_9908:
    .byte $DD,$34,$00                               ; 9908  inc (ix+000h)   남은 틱 0 → 1: 아래에서 다시 0이 되어 바로 읽음
    .byte $C3,$EA,$94                               ; 990B  jp snd_channel_step   같은 틱에 다음 명령을 이어서 읽음

; FE 00: +0Eh를 0과 1 사이에서 바꾼다. 모든 채널이 음악 모드로 시작하므로 효과음은 이 명령으로 시작한다.
b14_L_990E:
    .byte $DD,$7E,$0E                               ; 990E  ld a,(ix+00eh)   +0Eh 모드
    .byte $B7                                       ; 9911  or a
    .byte $28,$06                                   ; 9912  jr z,b14_L_991A
    .byte $DD,$35,$0E                               ; 9914  dec (ix+00eh)   음악(1) → 원시(0)
    .byte $C3,$05,$99                               ; 9917  jp b14_L_9905   다음 명령으로

b14_L_991A:
    .byte $DD,$34,$0E                               ; 991A  inc (ix+00eh)   원시(0) → 음악(1)
    .byte $C3,$05,$99                               ; 991D  jp b14_L_9905   다음 명령으로

; FE FF 하위 상위: 서브루틴을 호출한다. 복귀 주소는 하나만 기억하므로 겹쳐 부를 수 없다.
b14_L_9920:
    .byte $23                                       ; 9920  inc hl
    .byte $5E                                       ; 9921  ld e,(hl)   DE = 서브루틴 주소
    .byte $DD,$73,$03                               ; 9922  ld (ix+003h),e   +03h/+04h 읽기 위치
    .byte $23                                       ; 9925  inc hl
    .byte $56                                       ; 9926  ld d,(hl)
    .byte $DD,$72,$04                               ; 9927  ld (ix+004h),d
    .byte $23                                       ; 992A  inc hl
    .byte $DD,$75,$18                               ; 992B  ld (ix+018h),l   +18h/+19h 복귀 주소 = 명령 다음 위치
    .byte $DD,$74,$19                               ; 992E  ld (ix+019h),h   복귀 주소 상위. 0이 아니면 서브루틴 안
    .byte $EB                                       ; 9931  ex de,hl
    .byte $C3,$09,$95                               ; 9932  jp b14_L_9509   첫 바이트의 FEh/FFh 검사 없이 바로 해석

; ---- snd_set_ptr   9935h  (원본 파일 1D935h)
; 다음 읽기 위치를 HL+1로 저장한다. 입력: HL = 마지막으로 읽은 바이트, IX. 출력: HL+1. A와 플래그는 보존된다.
snd_set_ptr:
    .byte $23                                       ; 9935  inc hl
    .byte $DD,$75,$03                               ; 9936  ld (ix+003h),l   +03h/+04h 시퀀스 읽기 위치
    .byte $DD,$74,$04                               ; 9939  ld (ix+004h),h
    .byte $C9                                       ; 993C  ret

; ---- snd_set_mixer   993Dh  (원본 파일 1D93Dh)
; 채널의 톤과 노이즈 켜짐 비트를 믹서 값에 반영하고 PSG R7에 쓴다. 끝나면 아래 snd_write_mixer로 이어진다.
; 입력: IX, C = 1/3/5. 파괴: AF, B, DE. PSG 믹서는 비트가 0일 때 켜짐이다.
snd_set_mixer:
    .byte $3A,$F0,$C0                               ; 993D  ld a,(g_snd_mixer)
    .byte $5F                                       ; 9940  ld e,a   E = 지금 믹서 값
    .byte $DD,$7E,$05                               ; 9941  ld a,(ix+005h)
    .byte $E6,$03                                   ; 9944  and 003h   bit0 = 노이즈, bit1 = 톤
    .byte $57                                       ; 9946  ld d,a   D = 이 채널의 켜짐 비트
    .byte $79                                       ; 9947  ld a,c
    .byte $FE,$01                                   ; 9948  cp 001h   C = 1/3/5 → 채널 비트 1/2/4
    .byte $28,$01                                   ; 994A  jr z,b14_L_994D   1은 그대로
    .byte $3D                                       ; 994C  dec a   채널 1, 2: 3 → 2, 5 → 4

b14_L_994D:
    .byte $47                                       ; 994D  ld b,a   B = 채널 비트. R7의 톤 비트 자리와 같음
    .byte $CB,$4A                                   ; 994E  bit 1,d   +05h bit1 = 톤
    .byte $CC,$73,$99                               ; 9950  call z,snd_mixer_set_bits   톤이 꺼짐: 비트를 1로
    .byte $CB,$4A                                   ; 9953  bit 1,d
    .byte $C4,$6F,$99                               ; 9955  call nz,snd_mixer_clear_bits   톤이 켜짐: 비트를 0으로
    .byte $78                                       ; 9958  ld a,b
    .byte $07                                       ; 9959  rlca   톤 비트 << 3 = 노이즈 비트 자리
    .byte $07                                       ; 995A  rlca
    .byte $07                                       ; 995B  rlca
    .byte $CB,$42                                   ; 995C  bit 0,d   +05h bit0 = 노이즈
    .byte $CC,$73,$99                               ; 995E  call z,snd_mixer_set_bits   노이즈가 꺼짐: 비트를 1로
    .byte $CB,$42                                   ; 9961  bit 0,d
    .byte $C4,$6F,$99                               ; 9963  call nz,snd_mixer_clear_bits   노이즈가 켜짐: 비트를 0으로. A = 새 믹서 값

; ---- snd_write_mixer   9966h  (원본 파일 1D966h)
; 믹서 값을 저장하고 PSG R7에 쓴다. 입력: A = 믹서 값. 파괴: AF, E. 부르는 곳: snd_tick, snd_set_mixer(이어짐).
snd_write_mixer:
    .byte $32,$F0,$C0                               ; 9966  ld (g_snd_mixer),a   읽을 수 있게 RAM에도 보관
    .byte $5F                                       ; 9969  ld e,a
    .byte $3E,$07                                   ; 996A  ld a,007h   PSG R7 = 믹서
    .byte $C3,$93,$00                               ; 996C  jp WRTPSG   믹서 출력

; ---- snd_mixer_clear_bits   996Fh  (원본 파일 1D96Fh)
; E에서 A의 비트를 지운다(E = E AND NOT A). 결과는 A에도 남는다. snd_set_mixer의 보조 루틴.
snd_mixer_clear_bits:
    .byte $2F                                       ; 996F  cpl   지울 비트만 0인 마스크
    .byte $A3                                       ; 9970  and e
    .byte $5F                                       ; 9971  ld e,a
    .byte $C9                                       ; 9972  ret

; ---- snd_mixer_set_bits   9973h  (원본 파일 1D973h)
; E에 A의 비트를 켠다(E = E OR A). 결과는 A에도 남는다. 9974h의 ld e,a, ret으로 이어진다. snd_set_mixer의 보조 루틴.
snd_mixer_set_bits:
    .byte $B3                                       ; 9973  or e   믹서에서 1 = 끔

; ---- snd_rhythm_set_ptr_base   9974h  (원본 파일 1D974h)
; snd_mixer_set_bits의 끝 두 명령이다. 이 주소를 리듬 세트 표의 기준으로도 쓴다.
; 세트 번호가 1부터라서 9974h + 세트*2가 바로 뒤 tbl_rhythm_set_ptr의 항목이 된다. 세트 0의 항목은 없다.
snd_rhythm_set_ptr_base:
    .byte $5F                                       ; 9974  ld e,a   코드이면서 리듬 세트 표의 기준 주소
    .byte $C9                                       ; 9975  ret

; ---- tbl_rhythm_set_ptr   9976h-997Fh  (원본 파일 1D976h, 10바이트)
; 리듬 세트 표의 주소. 색인 = 세트 번호(1-5, 기준 9974h), 한 항목 2바이트.
; 찾는 순서: 세트 → 타악 번호 → 원시 단계 목록. 읽는 곳: 974Fh.
tbl_rhythm_set_ptr:
    .word tbl_rhythm_set_1                          ; 9976  리듬 세트 1
    .word tbl_rhythm_set_2                          ; 9978  리듬 세트 2
    .word tbl_rhythm_set_3                          ; 997A  리듬 세트 3
    .word tbl_rhythm_set_4                          ; 997C  리듬 세트 4
    .word tbl_rhythm_set_5                          ; 997E  리듬 세트 5

; ---- tbl_rhythm_set_1   9980h-9997h  (원본 파일 1D980h, 24바이트)
; 리듬 세트 1의 타악 표. 색인 = 타악 번호(음표의 상위 4비트, 0-11), 한 항목 2바이트 = 단계 목록의 주소.
; 읽는 곳: 976Fh.
tbl_rhythm_set_1:
    .word snd_rhythm_1_00                           ; 9980  타악 0
    .word snd_rhythm_1_01                           ; 9982  타악 1
    .word snd_rhythm_1_02                           ; 9984  타악 2
    .word snd_rhythm_1_03                           ; 9986  타악 3
    .word snd_rhythm_1_04                           ; 9988  타악 4
    .word snd_rhythm_1_04                           ; 998A  타악 5
    .word snd_rhythm_1_04                           ; 998C  타악 6
    .word snd_rhythm_1_07                           ; 998E  타악 7
    .word snd_rhythm_1_08                           ; 9990  타악 8
    .word snd_rhythm_1_09                           ; 9992  타악 9
    .word snd_rhythm_1_10                           ; 9994  타악 10
    .word snd_rhythm_1_11                           ; 9996  타악 11

; ---- snd_rhythm_1_00   9998h-9A8Bh  (원본 파일 1D998h, 244바이트)
; 리듬 세트 1의 단계 목록. 형식은 snd_parse_raw와 같고 FFh로 끝난다. 한 줄이 단계 하나다.
; 여기는 타악 0.
snd_rhythm_1_00:
    .byte $21,$01,$10,$A0,$FF                       ; 9998  노이즈, 1틱, 노이즈 주기 0, 음량 10 / 끝

; 리듬 세트 1 타악 1
snd_rhythm_1_01:
    .byte $23,$01,$10,$BA,$00                       ; 999D  톤+노이즈, 1틱, 노이즈 주기 0, 음량 11, 톤 주기 2560
    .byte $21,$04,$10,$90                           ; 99A2  노이즈, 4틱, 노이즈 주기 0, 음량 9
    .byte $80                                       ; 99A6  음량 8
    .byte $70                                       ; 99A7  음량 7
    .byte $60,$FF                                   ; 99A8  음량 6 / 끝

; 리듬 세트 1 타악 2
snd_rhythm_1_02:
    .byte $21,$01,$15,$A0                           ; 99AA  노이즈, 1틱, 노이즈 주기 10, 음량 10
    .byte $22,$01,$A2,$00                           ; 99AE  톤, 1틱, 음량 10, 톤 주기 512
    .byte $21,$02,$18,$60                           ; 99B2  노이즈, 2틱, 노이즈 주기 16, 음량 6
    .byte $50                                       ; 99B6  음량 5
    .byte $21,$01,$13,$50,$FF                       ; 99B7  노이즈, 1틱, 노이즈 주기 6, 음량 5 / 끝

; 리듬 세트 1 타악 3
snd_rhythm_1_03:
    .byte $23,$01,$13,$B1,$A0                       ; 99BC  톤+노이즈, 1틱, 노이즈 주기 6, 음량 11, 톤 주기 416
    .byte $22,$01,$B2,$00                           ; 99C1  톤, 1틱, 음량 11, 톤 주기 512
    .byte $82,$70                                   ; 99C5  음량 8, 톤 주기 624
    .byte $63,$30,$FF                               ; 99C7  음량 6, 톤 주기 816 / 끝

; 리듬 세트 1 타악 4, 5, 6
snd_rhythm_1_04:
    .byte $FF                                       ; 99CA  끝

; 리듬 세트 1 타악 7
snd_rhythm_1_07:
    .byte $22,$01,$A1,$A0                           ; 99CB  톤, 1틱, 음량 10, 톤 주기 416
    .byte $91,$AA                                   ; 99CF  음량 9, 톤 주기 426
    .byte $91,$B5                                   ; 99D1  음량 9, 톤 주기 437
    .byte $81,$C0                                   ; 99D3  음량 8, 톤 주기 448
    .byte $81,$CA                                   ; 99D5  음량 8, 톤 주기 458
    .byte $81,$D5                                   ; 99D7  음량 8, 톤 주기 469
    .byte $71,$E0                                   ; 99D9  음량 7, 톤 주기 480
    .byte $71,$EA                                   ; 99DB  음량 7, 톤 주기 490
    .byte $71,$F5                                   ; 99DD  음량 7, 톤 주기 501
    .byte $72,$00                                   ; 99DF  음량 7, 톤 주기 512
    .byte $62,$0A                                   ; 99E1  음량 6, 톤 주기 522
    .byte $62,$15                                   ; 99E3  음량 6, 톤 주기 533
    .byte $62,$20                                   ; 99E5  음량 6, 톤 주기 544
    .byte $62,$2A                                   ; 99E7  음량 6, 톤 주기 554
    .byte $62,$35                                   ; 99E9  음량 6, 톤 주기 565
    .byte $62,$40                                   ; 99EB  음량 6, 톤 주기 576
    .byte $52,$4A                                   ; 99ED  음량 5, 톤 주기 586
    .byte $52,$55                                   ; 99EF  음량 5, 톤 주기 597
    .byte $42,$60,$FF                               ; 99F1  음량 4, 톤 주기 608 / 끝

; 리듬 세트 1 타악 8
snd_rhythm_1_08:
    .byte $22,$01,$B2,$00                           ; 99F4  톤, 1틱, 음량 11, 톤 주기 512
    .byte $A2,$0A                                   ; 99F8  음량 10, 톤 주기 522
    .byte $A2,$15                                   ; 99FA  음량 10, 톤 주기 533
    .byte $92,$20                                   ; 99FC  음량 9, 톤 주기 544
    .byte $92,$2A                                   ; 99FE  음량 9, 톤 주기 554
    .byte $92,$35                                   ; 9A00  음량 9, 톤 주기 565
    .byte $82,$40                                   ; 9A02  음량 8, 톤 주기 576
    .byte $82,$4A                                   ; 9A04  음량 8, 톤 주기 586
    .byte $82,$55                                   ; 9A06  음량 8, 톤 주기 597
    .byte $82,$60                                   ; 9A08  음량 8, 톤 주기 608
    .byte $72,$6A                                   ; 9A0A  음량 7, 톤 주기 618
    .byte $72,$75                                   ; 9A0C  음량 7, 톤 주기 629
    .byte $72,$80                                   ; 9A0E  음량 7, 톤 주기 640
    .byte $72,$8A                                   ; 9A10  음량 7, 톤 주기 650
    .byte $72,$95                                   ; 9A12  음량 7, 톤 주기 661
    .byte $62,$A0                                   ; 9A14  음량 6, 톤 주기 672
    .byte $62,$AA                                   ; 9A16  음량 6, 톤 주기 682
    .byte $62,$B5                                   ; 9A18  음량 6, 톤 주기 693
    .byte $62,$C0                                   ; 9A1A  음량 6, 톤 주기 704
    .byte $52,$CA                                   ; 9A1C  음량 5, 톤 주기 714
    .byte $52,$D5                                   ; 9A1E  음량 5, 톤 주기 725
    .byte $42,$E0,$FF                               ; 9A20  음량 4, 톤 주기 736 / 끝

; 리듬 세트 1 타악 9
snd_rhythm_1_09:
    .byte $22,$01,$C3,$00                           ; 9A23  톤, 1틱, 음량 12, 톤 주기 768
    .byte $B3,$0A                                   ; 9A27  음량 11, 톤 주기 778
    .byte $B3,$15                                   ; 9A29  음량 11, 톤 주기 789
    .byte $A3,$20                                   ; 9A2B  음량 10, 톤 주기 800
    .byte $A3,$2A                                   ; 9A2D  음량 10, 톤 주기 810
    .byte $A3,$35                                   ; 9A2F  음량 10, 톤 주기 821
    .byte $93,$40                                   ; 9A31  음량 9, 톤 주기 832
    .byte $93,$4A                                   ; 9A33  음량 9, 톤 주기 842
    .byte $93,$55                                   ; 9A35  음량 9, 톤 주기 853
    .byte $93,$60                                   ; 9A37  음량 9, 톤 주기 864
    .byte $83,$6A                                   ; 9A39  음량 8, 톤 주기 874
    .byte $83,$75                                   ; 9A3B  음량 8, 톤 주기 885
    .byte $83,$80                                   ; 9A3D  음량 8, 톤 주기 896
    .byte $83,$8A                                   ; 9A3F  음량 8, 톤 주기 906
    .byte $83,$95                                   ; 9A41  음량 8, 톤 주기 917
    .byte $73,$A0                                   ; 9A43  음량 7, 톤 주기 928
    .byte $73,$AA                                   ; 9A45  음량 7, 톤 주기 938
    .byte $73,$B5                                   ; 9A47  음량 7, 톤 주기 949
    .byte $63,$C0                                   ; 9A49  음량 6, 톤 주기 960
    .byte $63,$CA                                   ; 9A4B  음량 6, 톤 주기 970
    .byte $53,$D5                                   ; 9A4D  음량 5, 톤 주기 981
    .byte $43,$E0,$FF                               ; 9A4F  음량 4, 톤 주기 992 / 끝

; 리듬 세트 1 타악 10
snd_rhythm_1_10:
    .byte $22,$01,$D4,$00                           ; 9A52  톤, 1틱, 음량 13, 톤 주기 1024
    .byte $C4,$15                                   ; 9A56  음량 12, 톤 주기 1045
    .byte $B4,$30                                   ; 9A58  음량 11, 톤 주기 1072
    .byte $B4,$45                                   ; 9A5A  음량 11, 톤 주기 1093
    .byte $A4,$60                                   ; 9A5C  음량 10, 톤 주기 1120
    .byte $A4,$75                                   ; 9A5E  음량 10, 톤 주기 1141
    .byte $A4,$90                                   ; 9A60  음량 10, 톤 주기 1168
    .byte $94,$B0                                   ; 9A62  음량 9, 톤 주기 1200
    .byte $94,$D0                                   ; 9A64  음량 9, 톤 주기 1232
    .byte $94,$F0                                   ; 9A66  음량 9, 톤 주기 1264
    .byte $95,$10                                   ; 9A68  음량 9, 톤 주기 1296
    .byte $85,$30                                   ; 9A6A  음량 8, 톤 주기 1328
    .byte $85,$50                                   ; 9A6C  음량 8, 톤 주기 1360
    .byte $84,$70                                   ; 9A6E  음량 8, 톤 주기 1136
    .byte $84,$90                                   ; 9A70  음량 8, 톤 주기 1168
    .byte $84,$B0                                   ; 9A72  음량 8, 톤 주기 1200
    .byte $74,$D0                                   ; 9A74  음량 7, 톤 주기 1232
    .byte $74,$F0                                   ; 9A76  음량 7, 톤 주기 1264
    .byte $65,$10                                   ; 9A78  음량 6, 톤 주기 1296
    .byte $55,$30,$FF                               ; 9A7A  음량 5, 톤 주기 1328 / 끝

; 리듬 세트 1 타악 11
snd_rhythm_1_11:
    .byte $2A,$01,$03,$00,$93,$D0                   ; 9A7D  톤, 1틱, 하드웨어 포락선 주기 0300h, 음량 9, 톤 주기 976
    .byte $2E,$01,$96,$00                           ; 9A83  톤, 1틱, 음량 9, 톤 주기 1536
    .byte $97,$00                                   ; 9A87  음량 9, 톤 주기 1792
    .byte $98,$00,$FF                               ; 9A89  음량 9, 톤 주기 2048 / 끝

; ---- tbl_rhythm_set_2   9A8Ch-9AA3h  (원본 파일 1DA8Ch, 24바이트)
; 리듬 세트 2의 타악 표. 형식은 tbl_rhythm_set_1과 같다.
tbl_rhythm_set_2:
    .word snd_rhythm_2_00                           ; 9A8C  타악 0
    .word snd_rhythm_2_01                           ; 9A8E  타악 1
    .word snd_rhythm_2_01                           ; 9A90  타악 2
    .word snd_rhythm_2_03                           ; 9A92  타악 3
    .word snd_rhythm_2_04                           ; 9A94  타악 4
    .word snd_rhythm_2_05                           ; 9A96  타악 5
    .word snd_rhythm_2_06                           ; 9A98  타악 6
    .word snd_rhythm_2_07                           ; 9A9A  타악 7
    .word snd_rhythm_2_08                           ; 9A9C  타악 8
    .word snd_rhythm_2_09                           ; 9A9E  타악 9
    .word snd_rhythm_2_10                           ; 9AA0  타악 10
    .word snd_rhythm_2_11                           ; 9AA2  타악 11

; ---- snd_rhythm_2_00   9AA4h-9B10h  (원본 파일 1DAA4h, 109바이트)
; 리듬 세트 2의 단계 목록. 형식은 snd_parse_raw와 같고 FFh로 끝난다. FFh 하나뿐인 목록은 빈 타악이다.
; 여기는 타악 0.
snd_rhythm_2_00:
    .byte $22,$03,$80,$36                           ; 9AA4  톤, 3틱, 음량 8, 톤 주기 54
    .byte $70,$36                                   ; 9AA8  음량 7, 톤 주기 54
    .byte $60,$36                                   ; 9AAA  음량 6, 톤 주기 54
    .byte $50,$36                                   ; 9AAC  음량 5, 톤 주기 54
    .byte $40,$36                                   ; 9AAE  음량 4, 톤 주기 54
    .byte $30,$36,$FF                               ; 9AB0  음량 3, 톤 주기 54 / 끝

; 리듬 세트 2 타악 1, 2
snd_rhythm_2_01:
    .byte $FF                                       ; 9AB3  끝

; 리듬 세트 2 타악 3
snd_rhythm_2_03:
    .byte $22,$03,$80,$2D                           ; 9AB4  톤, 3틱, 음량 8, 톤 주기 45
    .byte $70,$2D                                   ; 9AB8  음량 7, 톤 주기 45
    .byte $60,$2D                                   ; 9ABA  음량 6, 톤 주기 45
    .byte $50,$2D                                   ; 9ABC  음량 5, 톤 주기 45
    .byte $40,$2D                                   ; 9ABE  음량 4, 톤 주기 45
    .byte $30,$2D,$FF                               ; 9AC0  음량 3, 톤 주기 45 / 끝

; 리듬 세트 2 타악 4
snd_rhythm_2_04:
    .byte $FF                                       ; 9AC3  끝

; 리듬 세트 2 타악 5
snd_rhythm_2_05:
    .byte $22,$03,$80,$28                           ; 9AC4  톤, 3틱, 음량 8, 톤 주기 40
    .byte $70,$28                                   ; 9AC8  음량 7, 톤 주기 40
    .byte $60,$28                                   ; 9ACA  음량 6, 톤 주기 40
    .byte $50,$28                                   ; 9ACC  음량 5, 톤 주기 40
    .byte $40,$28                                   ; 9ACE  음량 4, 톤 주기 40
    .byte $30,$28,$FF                               ; 9AD0  음량 3, 톤 주기 40 / 끝

; 리듬 세트 2 타악 6
snd_rhythm_2_06:
    .byte $FF                                       ; 9AD3  끝

; 리듬 세트 2 타악 7
snd_rhythm_2_07:
    .byte $22,$03,$80,$24                           ; 9AD4  톤, 3틱, 음량 8, 톤 주기 36
    .byte $70,$24                                   ; 9AD8  음량 7, 톤 주기 36
    .byte $60,$24                                   ; 9ADA  음량 6, 톤 주기 36
    .byte $50,$24                                   ; 9ADC  음량 5, 톤 주기 36
    .byte $40,$24                                   ; 9ADE  음량 4, 톤 주기 36
    .byte $30,$24,$FF                               ; 9AE0  음량 3, 톤 주기 36 / 끝

; 리듬 세트 2 타악 8
snd_rhythm_2_08:
    .byte $22,$03,$80,$22                           ; 9AE3  톤, 3틱, 음량 8, 톤 주기 34
    .byte $70,$22                                   ; 9AE7  음량 7, 톤 주기 34
    .byte $60,$22                                   ; 9AE9  음량 6, 톤 주기 34
    .byte $50,$22                                   ; 9AEB  음량 5, 톤 주기 34
    .byte $40,$22                                   ; 9AED  음량 4, 톤 주기 34
    .byte $30,$22,$FF                               ; 9AEF  음량 3, 톤 주기 34 / 끝

; 리듬 세트 2 타악 9
snd_rhythm_2_09:
    .byte $22,$03,$80,$20                           ; 9AF2  톤, 3틱, 음량 8, 톤 주기 32
    .byte $70,$20                                   ; 9AF6  음량 7, 톤 주기 32
    .byte $60,$20                                   ; 9AF8  음량 6, 톤 주기 32
    .byte $50,$20                                   ; 9AFA  음량 5, 톤 주기 32
    .byte $40,$20                                   ; 9AFC  음량 4, 톤 주기 32
    .byte $30,$20,$FF                               ; 9AFE  음량 3, 톤 주기 32 / 끝

; 리듬 세트 2 타악 10
snd_rhythm_2_10:
    .byte $22,$03,$80,$1E                           ; 9B01  톤, 3틱, 음량 8, 톤 주기 30
    .byte $70,$1E                                   ; 9B05  음량 7, 톤 주기 30
    .byte $60,$1E                                   ; 9B07  음량 6, 톤 주기 30
    .byte $50,$1E                                   ; 9B09  음량 5, 톤 주기 30
    .byte $40,$1E                                   ; 9B0B  음량 4, 톤 주기 30
    .byte $30,$1E,$FF                               ; 9B0D  음량 3, 톤 주기 30 / 끝

; 리듬 세트 2 타악 11
snd_rhythm_2_11:
    .byte $FF                                       ; 9B10  끝

; ---- tbl_rhythm_set_3   9B11h-9B28h  (원본 파일 1DB11h, 24바이트)
; 리듬 세트 3의 타악 표. 형식은 tbl_rhythm_set_1과 같다.
tbl_rhythm_set_3:
    .word snd_rhythm_3_00                           ; 9B11  타악 0
    .word snd_rhythm_3_01                           ; 9B13  타악 1
    .word snd_rhythm_3_01                           ; 9B15  타악 2
    .word snd_rhythm_3_03                           ; 9B17  타악 3
    .word snd_rhythm_3_04                           ; 9B19  타악 4
    .word snd_rhythm_3_05                           ; 9B1B  타악 5
    .word snd_rhythm_3_06                           ; 9B1D  타악 6
    .word snd_rhythm_3_07                           ; 9B1F  타악 7
    .word snd_rhythm_3_08                           ; 9B21  타악 8
    .word snd_rhythm_3_09                           ; 9B23  타악 9
    .word snd_rhythm_3_10                           ; 9B25  타악 10
    .word snd_rhythm_3_11                           ; 9B27  타악 11

; ---- snd_rhythm_3_00   9B29h-9B76h  (원본 파일 1DB29h, 78바이트)
; 리듬 세트 3의 단계 목록. 형식은 snd_parse_raw와 같고 FFh로 끝난다.
; 여기는 타악 0.
snd_rhythm_3_00:
    .byte $22,$03,$80,$1B                           ; 9B29  톤, 3틱, 음량 8, 톤 주기 27
    .byte $70,$1B                                   ; 9B2D  음량 7, 톤 주기 27
    .byte $60,$1B                                   ; 9B2F  음량 6, 톤 주기 27
    .byte $50,$1B                                   ; 9B31  음량 5, 톤 주기 27
    .byte $40,$1B                                   ; 9B33  음량 4, 톤 주기 27
    .byte $30,$1B,$FF                               ; 9B35  음량 3, 톤 주기 27 / 끝

; 리듬 세트 3 타악 1, 2
snd_rhythm_3_01:
    .byte $FF                                       ; 9B38  끝

; 리듬 세트 3 타악 3
snd_rhythm_3_03:
    .byte $22,$03,$80,$5A                           ; 9B39  톤, 3틱, 음량 8, 톤 주기 90
    .byte $70,$5A                                   ; 9B3D  음량 7, 톤 주기 90
    .byte $60,$5A                                   ; 9B3F  음량 6, 톤 주기 90
    .byte $50,$5A                                   ; 9B41  음량 5, 톤 주기 90
    .byte $40,$5A                                   ; 9B43  음량 4, 톤 주기 90
    .byte $30,$5A,$FF                               ; 9B45  음량 3, 톤 주기 90 / 끝

; 리듬 세트 3 타악 4
snd_rhythm_3_04:
    .byte $FF                                       ; 9B48  끝

; 리듬 세트 3 타악 5
snd_rhythm_3_05:
    .byte $22,$03,$80,$50                           ; 9B49  톤, 3틱, 음량 8, 톤 주기 80
    .byte $70,$50                                   ; 9B4D  음량 7, 톤 주기 80
    .byte $60,$50                                   ; 9B4F  음량 6, 톤 주기 80
    .byte $50,$50                                   ; 9B51  음량 5, 톤 주기 80
    .byte $40,$50                                   ; 9B53  음량 4, 톤 주기 80
    .byte $30,$50,$FF                               ; 9B55  음량 3, 톤 주기 80 / 끝

; 리듬 세트 3 타악 6
snd_rhythm_3_06:
    .byte $FF                                       ; 9B58  끝

; 리듬 세트 3 타악 7
snd_rhythm_3_07:
    .byte $22,$03,$80,$47                           ; 9B59  톤, 3틱, 음량 8, 톤 주기 71
    .byte $70,$47                                   ; 9B5D  음량 7, 톤 주기 71
    .byte $60,$47                                   ; 9B5F  음량 6, 톤 주기 71
    .byte $50,$47                                   ; 9B61  음량 5, 톤 주기 71
    .byte $40,$47                                   ; 9B63  음량 4, 톤 주기 71
    .byte $30,$47,$FF                               ; 9B65  음량 3, 톤 주기 71 / 끝

; 리듬 세트 3 타악 8
snd_rhythm_3_08:
    .byte $22,$03,$80,$43                           ; 9B68  톤, 3틱, 음량 8, 톤 주기 67
    .byte $70,$43                                   ; 9B6C  음량 7, 톤 주기 67
    .byte $60,$43                                   ; 9B6E  음량 6, 톤 주기 67
    .byte $50,$43                                   ; 9B70  음량 5, 톤 주기 67
    .byte $40,$43                                   ; 9B72  음량 4, 톤 주기 67
    .byte $30,$43,$FF                               ; 9B74  음량 3, 톤 주기 67 / 끝

; ---- 자료   9B77h-9B77h  (원본 파일 1DB77h, 1바이트)
; 읽는 코드나 표를 찾지 못한 1바이트 (용도 미확인). 값 FFh는 빈 타악 목록과 같다.
    .byte $FF                                       ; 9B77

; ---- snd_rhythm_3_09   9B78h-9B96h  (원본 파일 1DB78h, 31바이트)
; 리듬 세트 3의 나머지 단계 목록(타악 9-11). 형식은 snd_parse_raw와 같다.
; 여기는 타악 9.
snd_rhythm_3_09:
    .byte $22,$03,$80,$40                           ; 9B78  톤, 3틱, 음량 8, 톤 주기 64
    .byte $70,$40                                   ; 9B7C  음량 7, 톤 주기 64
    .byte $60,$40                                   ; 9B7E  음량 6, 톤 주기 64
    .byte $50,$40                                   ; 9B80  음량 5, 톤 주기 64
    .byte $40,$40                                   ; 9B82  음량 4, 톤 주기 64
    .byte $30,$40,$FF                               ; 9B84  음량 3, 톤 주기 64 / 끝

; 리듬 세트 3 타악 10
snd_rhythm_3_10:
    .byte $22,$03,$80,$3C                           ; 9B87  톤, 3틱, 음량 8, 톤 주기 60
    .byte $70,$3C                                   ; 9B8B  음량 7, 톤 주기 60
    .byte $60,$3C                                   ; 9B8D  음량 6, 톤 주기 60
    .byte $50,$3C                                   ; 9B8F  음량 5, 톤 주기 60
    .byte $40,$3C                                   ; 9B91  음량 4, 톤 주기 60
    .byte $30,$3C,$FF                               ; 9B93  음량 3, 톤 주기 60 / 끝

; 리듬 세트 3 타악 11
snd_rhythm_3_11:
    .byte $FF                                       ; 9B96  끝

; ---- tbl_rhythm_set_4   9B97h-9BAEh  (원본 파일 1DB97h, 24바이트)
; 리듬 세트 4의 타악 표. 12개 항목이 모두 단계 목록이 아니라 다음 표(tbl_rhythm_set_5)의 주소를 가리킨다.
; 확인된 곡은 세트 1, 2, 3, 5만 고르므로 쓰이지 않는다. 고르면 주소 표를 단계로 잘못 읽게 된다.
tbl_rhythm_set_4:
    .word tbl_rhythm_set_5                          ; 9B97  12개 항목이 모두 9BAFh
    .word tbl_rhythm_set_5                          ; 9B99  타악 1
    .word tbl_rhythm_set_5                          ; 9B9B  타악 2
    .word tbl_rhythm_set_5                          ; 9B9D  타악 3
    .word tbl_rhythm_set_5                          ; 9B9F  타악 4
    .word tbl_rhythm_set_5                          ; 9BA1  타악 5
    .word tbl_rhythm_set_5                          ; 9BA3  타악 6
    .word tbl_rhythm_set_5                          ; 9BA5  타악 7
    .word tbl_rhythm_set_5                          ; 9BA7  타악 8
    .word tbl_rhythm_set_5                          ; 9BA9  타악 9
    .word tbl_rhythm_set_5                          ; 9BAB  타악 10
    .word tbl_rhythm_set_5                          ; 9BAD  타악 11

; ---- tbl_rhythm_set_5   9BAFh-9BC6h  (원본 파일 1DBAFh, 24바이트)
; 리듬 세트 5의 타악 표와, 바로 뒤에 이어지는 단계 목록(9BC7h-9C48h). 표의 형식은 tbl_rhythm_set_1과 같다.
; 단계 목록의 형식은 snd_parse_raw와 같고 FFh로 끝난다. 세트 4의 표도 이 주소를 가리킨다.
; 9C47h(타악 10의 끝 표시 FFh)는 사운드 번호 표의 기준 주소 tbl_sound_id_ptr_base로도 쓰인다.
tbl_rhythm_set_5:
    .word snd_rhythm_5_00                           ; 9BAF  타악 0
    .word snd_rhythm_5_01                           ; 9BB1  타악 1
    .word snd_rhythm_5_02                           ; 9BB3  타악 2
    .word snd_rhythm_5_03                           ; 9BB5  타악 3
    .word snd_rhythm_5_04                           ; 9BB7  타악 4
    .word snd_rhythm_5_04                           ; 9BB9  타악 5
    .word snd_rhythm_5_04                           ; 9BBB  타악 6
    .word snd_rhythm_5_07                           ; 9BBD  타악 7
    .word snd_rhythm_5_08                           ; 9BBF  타악 8
    .word snd_rhythm_5_09                           ; 9BC1  타악 9
    .word snd_rhythm_5_10                           ; 9BC3  타악 10
    .word snd_rhythm_5_11                           ; 9BC5  타악 11

; 리듬 세트 5 타악 0
snd_rhythm_5_00:
    .byte $22                                       ; 9BC7  톤, 1틱, 음량 9, 톤 주기 17
    .byte $01,$90                                   ; 9BC8
    .byte $11                                       ; 9BCA
    .byte $80,$16                                   ; 9BCB  음량 8, 톤 주기 22
    .byte $22,$04,$80,$1B                           ; 9BCD  톤, 4틱, 음량 8, 톤 주기 27
    .byte $70,$1B                                   ; 9BD1  음량 7, 톤 주기 27
    .byte $60,$1B                                   ; 9BD3  음량 6, 톤 주기 27
    .byte $50,$1B                                   ; 9BD5  음량 5, 톤 주기 27
    .byte $40,$1B                                   ; 9BD7  음량 4, 톤 주기 27
    .byte $30,$1B,$FF                               ; 9BD9  음량 3, 톤 주기 27 / 끝

; 리듬 세트 5 타악 1
snd_rhythm_5_01:
    .byte $FF                                       ; 9BDC  끝

; 리듬 세트 5 타악 2
snd_rhythm_5_02:
    .byte $22,$01,$90,$0E                           ; 9BDD  톤, 1틱, 음량 9, 톤 주기 14
    .byte $80,$13                                   ; 9BE1  음량 8, 톤 주기 19
    .byte $22,$04,$80,$18                           ; 9BE3  톤, 4틱, 음량 8, 톤 주기 24
    .byte $70,$18                                   ; 9BE7  음량 7, 톤 주기 24
    .byte $60,$18                                   ; 9BE9  음량 6, 톤 주기 24
    .byte $50,$18                                   ; 9BEB  음량 5, 톤 주기 24
    .byte $40,$18                                   ; 9BED  음량 4, 톤 주기 24
    .byte $30,$18,$FF                               ; 9BEF  음량 3, 톤 주기 24 / 끝

; 리듬 세트 5 타악 3
snd_rhythm_5_03:
    .byte $22,$01,$A0,$50                           ; 9BF2  톤, 1틱, 음량 10, 톤 주기 80
    .byte $90,$55                                   ; 9BF6  음량 9, 톤 주기 85
    .byte $22,$04,$80,$5A                           ; 9BF8  톤, 4틱, 음량 8, 톤 주기 90
    .byte $70,$5A                                   ; 9BFC  음량 7, 톤 주기 90
    .byte $60,$5A                                   ; 9BFE  음량 6, 톤 주기 90
    .byte $50,$5A                                   ; 9C00  음량 5, 톤 주기 90
    .byte $40,$5A                                   ; 9C02  음량 4, 톤 주기 90
    .byte $30,$5A,$FF                               ; 9C04  음량 3, 톤 주기 90 / 끝

; 리듬 세트 5 타악 4, 5, 6
snd_rhythm_5_04:
    .byte $FF                                       ; 9C07  끝

; 리듬 세트 5 타악 7
snd_rhythm_5_07:
    .byte $22,$01,$A0,$3D                           ; 9C08  톤, 1틱, 음량 10, 톤 주기 61
    .byte $90,$42                                   ; 9C0C  음량 9, 톤 주기 66
    .byte $22,$04,$80,$47                           ; 9C0E  톤, 4틱, 음량 8, 톤 주기 71
    .byte $70,$47                                   ; 9C12  음량 7, 톤 주기 71
    .byte $60,$47                                   ; 9C14  음량 6, 톤 주기 71
    .byte $50,$47                                   ; 9C16  음량 5, 톤 주기 71
    .byte $40,$47                                   ; 9C18  음량 4, 톤 주기 71
    .byte $30,$47,$FF                               ; 9C1A  음량 3, 톤 주기 71 / 끝

; 리듬 세트 5 타악 8
snd_rhythm_5_08:
    .byte $FF                                       ; 9C1D  끝

; 리듬 세트 5 타악 9
snd_rhythm_5_09:
    .byte $22,$01,$A0,$36                           ; 9C1E  톤, 1틱, 음량 10, 톤 주기 54
    .byte $90,$3B                                   ; 9C22  음량 9, 톤 주기 59
    .byte $22,$04,$80,$40                           ; 9C24  톤, 4틱, 음량 8, 톤 주기 64
    .byte $70,$40                                   ; 9C28  음량 7, 톤 주기 64
    .byte $60,$40                                   ; 9C2A  음량 6, 톤 주기 64
    .byte $50,$40                                   ; 9C2C  음량 5, 톤 주기 64
    .byte $40,$40                                   ; 9C2E  음량 4, 톤 주기 64
    .byte $30,$40,$FF                               ; 9C30  음량 3, 톤 주기 64 / 끝

; 리듬 세트 5 타악 10
snd_rhythm_5_10:
    .byte $22,$01,$A0,$32                           ; 9C33  톤, 1틱, 음량 10, 톤 주기 50
    .byte $90,$37                                   ; 9C37  음량 9, 톤 주기 55
    .byte $22,$04,$80,$3C                           ; 9C39  톤, 4틱, 음량 8, 톤 주기 60
    .byte $70,$3C                                   ; 9C3D  음량 7, 톤 주기 60
    .byte $60,$3C                                   ; 9C3F  음량 6, 톤 주기 60
    .byte $50,$3C                                   ; 9C41  음량 5, 톤 주기 60
    .byte $40,$3C                                   ; 9C43  음량 4, 톤 주기 60
    .byte $30,$3C                                   ; 9C45  음량 3, 톤 주기 60

tbl_sound_id_ptr_base:
    .byte $FF                                       ; 9C47  끝

; 리듬 세트 5 타악 11
snd_rhythm_5_11:
    .byte $FF                                       ; 9C48  끝

; ---- tbl_sound_id_ptr   9C49h-9D36h  (원본 파일 1DC49h, 238바이트)
; 사운드 번호별 시퀀스 주소 표. 번호 01h-77h의 119항목, 한 항목 2바이트.
; 주소 = 9C47h + 번호*2. 음악은 채널마다 항목이 하나씩이라 요청한 번호부터 3개 또는 4개가 이어서 쓰인다.
; 읽는 루틴: snd_request(9454h). 주소는 뱅크 14(8000h 창)와 뱅크 15(A000h 창)를 함께 가리킨다.
tbl_sound_id_ptr:
    .word snd_seq_01                                ; 9C49  [01h] 효과음
    .word snd_seq_02                                ; 9C4B  [02h] 효과음
    .word snd_seq_03                                ; 9C4D  [03h] 효과음
    .word snd_seq_04                                ; 9C4F  [04h] 효과음
    .word snd_seq_05                                ; 9C51  [05h] 효과음
    .word snd_seq_06                                ; 9C53  [06h] 효과음
    .word snd_seq_06                                ; 9C55  [07h] 효과음
    .word snd_seq_08                                ; 9C57  [08h] 효과음
    .word snd_seq_09                                ; 9C59  [09h] 효과음
    .word snd_seq_0A                                ; 9C5B  [0Ah] 효과음
    .word snd_seq_0B                                ; 9C5D  [0Bh] 효과음
    .word snd_seq_0C                                ; 9C5F  [0Ch] 효과음
    .word snd_seq_0D                                ; 9C61  [0Dh] 효과음
    .word snd_seq_0E                                ; 9C63  [0Eh] 효과음
    .word snd_seq_0F                                ; 9C65  [0Fh] 효과음
    .word snd_seq_10                                ; 9C67  [10h] 효과음
    .word snd_seq_11                                ; 9C69  [11h] 효과음
    .word snd_seq_12                                ; 9C6B  [12h] 효과음
    .word snd_seq_13                                ; 9C6D  [13h] 효과음
    .word snd_seq_14                                ; 9C6F  [14h] 효과음
    .word snd_seq_15                                ; 9C71  [15h] 효과음
    .word snd_seq_16                                ; 9C73  [16h] 효과음
    .word snd_seq_17                                ; 9C75  [17h] 효과음(얼굴에서 아이템 나옴)
    .word snd_seq_18                                ; 9C77  [18h] 효과음(효과 아이템)
    .word snd_seq_19                                ; 9C79  [19h] 효과음
    .word snd_seq_1A                                ; 9C7B  [1Ah] 효과음(가면 파괴)
    .word snd_seq_1B                                ; 9C7D  [1Bh] 효과음
    .word snd_seq_1C                                ; 9C7F  [1Ch] 효과음(스테이지 2 보스 낙하탄)
    .word snd_seq_1D                                ; 9C81  [1Dh] 효과음(폭탄·확산)
    .word snd_seq_1E                                ; 9C83  [1Eh] 효과음(8방향 탄)
    .word snd_seq_1F                                ; 9C85  [1Fh] 효과음
    .word snd_seq_20                                ; 9C87  [20h] 효과음
    .word snd_seq_21                                ; 9C89  [21h] 효과음(화면의 적 일괄 파괴)
    .word snd_seq_12                                ; 9C8B  [22h] 효과음
    .word snd_seq_23                                ; 9C8D  [23h] 효과음(문 열림)
    .word snd_seq_24                                ; 9C8F  [24h] 효과음(구역 시작)
    .word snd_seq_25                                ; 9C91  [25h] 효과음
    .word snd_seq_26                                ; 9C93  [26h] 효과음
    .word snd_seq_27                                ; 9C95  [27h] 효과음(순간이동)
    .word snd_seq_28                                ; 9C97  [28h] 효과음(번호 0Fh 이상 아이템)
    .word snd_seq_29                                ; 9C99  [29h] 효과음
    .word snd_seq_2A                                ; 9C9B  [2Ah] 효과음
    .word snd_seq_2B                                ; 9C9D  [2Bh] 효과음
    .word snd_seq_2C                                ; 9C9F  [2Ch] 효과음
    .word snd_seq_2D                                ; 9CA1  [2Dh] 효과음
    .word snd_seq_2E                                ; 9CA3  [2Eh] 효과음
    .word snd_seq_2F                                ; 9CA5  [2Fh] 효과음
    .word snd_seq_30                                ; 9CA7  [30h] 효과음(보스 피격)
    .word snd_seq_31                                ; 9CA9  [31h] 효과음(마지막 보스 피격)
    .word snd_seq_32                                ; 9CAB  [32h] 효과음
    .word snd_seq_33                                ; 9CAD  [33h] 효과음
    .word snd_seq_34                                ; 9CAF  [34h] 효과음(메시지 창)
    .word snd_seq_35                                ; 9CB1  [35h] 효과음
    .word snd_seq_36                                ; 9CB3  [36h] 효과음(잔기 증가)
    .word snd_seq_37                                ; 9CB5  [37h] 곡 37h(스테이지 1–5 일반 구역) 채널 1
    .word snd_seq_38                                ; 9CB7  [38h] 곡 37h(스테이지 1–5 일반 구역) 채널 2
    .word snd_seq_39                                ; 9CB9  [39h] 곡 37h(스테이지 1–5 일반 구역) 채널 3
    .word snd_seq_3A                                ; 9CBB  [3Ah] 곡 3Ah(스테이지 6 일반 구역) 채널 1
    .word snd_seq_3B                                ; 9CBD  [3Bh] 곡 3Ah(스테이지 6 일반 구역) 채널 2
    .word snd_seq_3C                                ; 9CBF  [3Ch] 곡 3Ah(스테이지 6 일반 구역) 채널 3
    .word snd_seq_3D                                ; 9CC1  [3Dh] 곡 3Dh(보스 구역) 채널 1
    .word snd_seq_3E                                ; 9CC3  [3Eh] 곡 3Dh(보스 구역) 채널 2
    .word snd_seq_3F                                ; 9CC5  [3Fh] 곡 3Dh(보스 구역) 채널 3
    .word snd_seq_40                                ; 9CC7  [40h] 곡 40h(마지막 보스 구역) 채널 1
    .word snd_seq_41                                ; 9CC9  [41h] 곡 40h(마지막 보스 구역) 채널 2
    .word snd_seq_42                                ; 9CCB  [42h] 곡 40h(마지막 보스 구역) 채널 3
    .word snd_seq_43                                ; 9CCD  [43h] 곡 43h(보스 격파 뒤) 채널 1
    .word snd_seq_44                                ; 9CCF  [44h] 곡 43h(보스 격파 뒤) 채널 2
    .word snd_seq_45                                ; 9CD1  [45h] 곡 43h(보스 격파 뒤) 채널 3
    .word snd_seq_46                                ; 9CD3  [46h] 곡 46h(엔딩) 채널 1
    .word snd_seq_47                                ; 9CD5  [47h] 곡 46h(엔딩) 채널 2
    .word snd_seq_48                                ; 9CD7  [48h] 곡 46h(엔딩) 채널 3
    .word snd_seq_49                                ; 9CD9  [49h] 곡 49h(암호 화면) 채널 1
    .word snd_seq_4A                                ; 9CDB  [4Ah] 곡 49h(암호 화면) 채널 2
    .word snd_seq_4B                                ; 9CDD  [4Bh] 곡 49h(암호 화면) 채널 3
    .word snd_seq_4C                                ; 9CDF  [4Ch] 곡 4Ch(스크롤 정지(모래시계)) 채널 1
    .word snd_seq_24                                ; 9CE1  [4Dh] 곡 4Ch(스크롤 정지(모래시계)) 채널 2
    .word snd_seq_24                                ; 9CE3  [4Eh] 곡 4Ch(스크롤 정지(모래시계)) 채널 3
    .word snd_seq_4F                                ; 9CE5  [4Fh] 곡 4Fh(스테이지 1–5 보스 격파) 채널 1
    .word snd_seq_50                                ; 9CE7  [50h] 곡 4Fh(스테이지 1–5 보스 격파) 채널 2
    .word snd_seq_51                                ; 9CE9  [51h] 곡 4Fh(스테이지 1–5 보스 격파) 채널 3
    .word snd_seq_4F                                ; 9CEB  [52h] 곡 52h(스테이지 6 보스 격파) 채널 1
    .word snd_seq_51                                ; 9CED  [53h] 곡 52h(스테이지 6 보스 격파) 채널 2
    .word snd_seq_54                                ; 9CEF  [54h] 곡 52h(스테이지 6 보스 격파) 채널 3
    .word snd_seq_55                                ; 9CF1  [55h] 곡 55h(보스 구역 출구) 채널 1
    .word snd_seq_56                                ; 9CF3  [56h] 곡 55h(보스 구역 출구) 채널 2
    .word snd_seq_55                                ; 9CF5  [57h] 곡 55h(보스 구역 출구) 채널 3
    .word snd_seq_58                                ; 9CF7  [58h] 곡 58h(암호 수락, 지도에서 스테이지 이동) 채널 1
    .word snd_seq_59                                ; 9CF9  [59h] 곡 58h(암호 수락, 지도에서 스테이지 이동) 채널 2
    .word snd_seq_59                                ; 9CFB  [5Ah] 곡 58h(암호 수락, 지도에서 스테이지 이동) 채널 3
    .word snd_seq_24                                ; 9CFD  [5Bh] 곡 5Bh(쓰는 장면 미확인) 채널 1
    .word snd_seq_24                                ; 9CFF  [5Ch] 곡 5Bh(쓰는 장면 미확인) 채널 2
    .word snd_seq_24                                ; 9D01  [5Dh] 곡 5Bh(쓰는 장면 미확인) 채널 3
    .word snd_seq_24                                ; 9D03  [5Eh] 곡 5Eh(쓰는 장면 미확인) 채널 1
    .word snd_seq_24                                ; 9D05  [5Fh] 곡 5Eh(쓰는 장면 미확인) 채널 2
    .word snd_seq_24                                ; 9D07  [60h] 곡 5Eh(쓰는 장면 미확인) 채널 3
    .word snd_seq_61                                ; 9D09  [61h] 곡 61h(타이틀) 채널 1
    .word snd_seq_62                                ; 9D0B  [62h] 곡 61h(타이틀) 채널 2
    .word snd_seq_63                                ; 9D0D  [63h] 곡 61h(타이틀) 채널 3
    .word snd_seq_58                                ; 9D0F  [64h] 곡 64h(플레이 시작) 채널 1
    .word snd_seq_65                                ; 9D11  [65h] 곡 64h(플레이 시작) 채널 2
    .word snd_seq_66                                ; 9D13  [66h] 곡 64h(플레이 시작) 채널 3
    .word snd_seq_67                                ; 9D15  [67h] 곡 67h(쓰는 장면 미확인) 채널 1
    .word snd_seq_68                                ; 9D17  [68h] 곡 67h(쓰는 장면 미확인) 채널 2
    .word snd_seq_69                                ; 9D19  [69h] 곡 67h(쓰는 장면 미확인) 채널 3
    .word snd_seq_6A                                ; 9D1B  [6Ah] 곡 6Ah(사망) 채널 1
    .word snd_seq_6B                                ; 9D1D  [6Bh] 곡 6Ah(사망) 채널 2
    .word snd_seq_6C                                ; 9D1F  [6Ch] 곡 6Ah(사망) 채널 3
    .word snd_seq_6D                                ; 9D21  [6Dh] 곡 6Dh(게임 오버) 채널 1
    .word snd_seq_6E                                ; 9D23  [6Eh] 곡 6Dh(게임 오버) 채널 2
    .word snd_seq_6F                                ; 9D25  [6Fh] 곡 6Dh(게임 오버) 채널 3
    .word snd_seq_70                                ; 9D27  [70h] 곡 70h(일시정지) 채널 1
    .word snd_seq_71                                ; 9D29  [71h] 곡 70h(일시정지) 채널 2
    .word snd_seq_24                                ; 9D2B  [72h] 곡 70h(일시정지) 채널 3
    .word snd_seq_24                                ; 9D2D  [73h] 곡 70h(일시정지) 채널 4
    .word snd_seq_24                                ; 9D2F  [74h] 74h(소리 정지) 채널 1
    .word snd_seq_24                                ; 9D31  [75h] 74h(소리 정지) 채널 2
    .word snd_seq_24                                ; 9D33  [76h] 74h(소리 정지) 채널 3
    .word snd_seq_24                                ; 9D35  [77h] 74h(소리 정지) 채널 4

; ---- snd_seq_2E   9D37h-9FFFh  (원본 파일 1DD37h, 713바이트)
; 사운드 시퀀스. 뱅크 15로 이어지며, 한 줄이 드라이버 명령 하나다. 시작 주소는 tbl_sound_id_ptr에 있다.
; 두 모드 공통: FFh = 끝 또는 복귀, FE 00 = 모드 전환, FE FF 하위 상위 = 호출, FE n 하위 상위 = n번 반복.
; 원시 모드(효과음) 형식은 snd_parse_raw, 음악 모드 형식은 snd_parse_music의 머리말에 있다.
; 이 뱅크의 효과음: 2Eh 데모 자막 표시, 2Fh 지도 화면 열기, 01h 비밀번호 입력, 02h 커서 이동,
; 05h-0Ah 무기 발사(06h와 07h는 같은 자료), 0Bh 점프, 0Ch 물에 들어감, 0Dh 착지, 0Fh 적 종류 14h의 비행,
; 10h 적 명중, 11h 탄 파괴, 12h 폭발(22h도 같은 자료, 화면 전체 폭발), 13h 순간이동 블록 나타남, 14h 몸통 공격 중.
; 04h는 강화 메뉴에서 가진 양이 가격보다 모자랄 때(뱅크 9 BF13h) 난다. 03h와 0Eh는 FFh 하나뿐인 빈 소리다.
; 여기는 효과음 2Eh.
snd_seq_2E:
    .byte $FE,$00                                   ; 9D37  효과음(직접 지정) 형식으로 전환

snd_b14_9D39:
    .byte $22,$01,$90,$30                           ; 9D39  톤, 1틱, 음량 9, 톤 주기 48
    .byte $B0,$30                                   ; 9D3D  음량 11, 톤 주기 48
    .byte $A0,$30                                   ; 9D3F  음량 10, 톤 주기 48
    .byte $90,$20                                   ; 9D41  음량 9, 톤 주기 32
    .byte $70,$10                                   ; 9D43  음량 7, 톤 주기 16
    .byte $22,$02,$A0,$40                           ; 9D45  톤, 2틱, 음량 10, 톤 주기 64
    .byte $80,$40                                   ; 9D49  음량 8, 톤 주기 64
    .byte $70,$40                                   ; 9D4B  음량 7, 톤 주기 64
    .byte $60,$40                                   ; 9D4D  음량 6, 톤 주기 64
    .byte $50,$40                                   ; 9D4F  음량 5, 톤 주기 64
    .byte $40,$40                                   ; 9D51  음량 4, 톤 주기 64
    .byte $FE,$02                                   ; 9D53  여기까지 2번 연주
    .word snd_b14_9D39                              ; 9D55
    .byte $FF                                       ; 9D57  끝

; 효과음 2Fh.
snd_seq_2F:
    .byte $FE,$00                                   ; 9D58  효과음(직접 지정) 형식으로 전환

snd_b14_9D5A:
    .byte $22,$01,$A0,$20                           ; 9D5A  톤, 1틱, 음량 10, 톤 주기 32
    .byte $22,$04,$B0,$40                           ; 9D5E  톤, 4틱, 음량 11, 톤 주기 64
    .byte $22,$01,$A0,$20                           ; 9D62  톤, 1틱, 음량 10, 톤 주기 32
    .byte $A0,$10                                   ; 9D66  음량 10, 톤 주기 16
    .byte $20,$02                                   ; 9D68  무음 2틱
    .byte $FE,$02                                   ; 9D6A  여기까지 2번 연주
    .word snd_b14_9D5A                              ; 9D6C
    .byte $FF                                       ; 9D6E  끝

; 효과음 01h.
snd_seq_01:
    .byte $FE,$00                                   ; 9D6F  효과음(직접 지정) 형식으로 전환
    .byte $21,$01,$14,$C0                           ; 9D71  노이즈, 1틱, 노이즈 주기 8, 음량 12
    .byte $23,$01,$10,$80,$30                       ; 9D75  톤+노이즈, 1틱, 노이즈 주기 0, 음량 8, 톤 주기 48
    .byte $20,$05                                   ; 9D7A  무음 5틱
    .byte $21,$01,$10,$C0,$FF                       ; 9D7C  노이즈, 1틱, 노이즈 주기 0, 음량 12 / 끝

; 효과음 02h.
snd_seq_02:
    .byte $FE,$00                                   ; 9D81  효과음(직접 지정) 형식으로 전환
    .byte $22,$01,$B0,$10                           ; 9D83  톤, 1틱, 음량 11, 톤 주기 16
    .byte $A0,$15                                   ; 9D87  음량 10, 톤 주기 21
    .byte $70,$10                                   ; 9D89  음량 7, 톤 주기 16
    .byte $C0,$1A                                   ; 9D8B  음량 12, 톤 주기 26
    .byte $22,$03,$A0,$1A                           ; 9D8D  톤, 3틱, 음량 10, 톤 주기 26
    .byte $90,$1A                                   ; 9D91  음량 9, 톤 주기 26
    .byte $22,$05,$80,$1A                           ; 9D93  톤, 5틱, 음량 8, 톤 주기 26
    .byte $22,$08,$70,$1A                           ; 9D97  톤, 8틱, 음량 7, 톤 주기 26
    .byte $60,$1A                                   ; 9D9B  음량 6, 톤 주기 26
    .byte $50,$1A                                   ; 9D9D  음량 5, 톤 주기 26
    .byte $40,$1A                                   ; 9D9F  음량 4, 톤 주기 26
    .byte $30,$1A,$FF                               ; 9DA1  음량 3, 톤 주기 26 / 끝

; 효과음 03h.
snd_seq_03:
    .byte $FF                                       ; 9DA4  끝

; 효과음 04h.
snd_seq_04:
    .byte $FE,$00                                   ; 9DA5  효과음(직접 지정) 형식으로 전환
    .byte $2A,$04,$00,$21,$80,$00                   ; 9DA7  톤, 4틱, 하드웨어 포락선 주기 0021h, 음량 8, 톤 주기 0
    .byte $20,$02                                   ; 9DAD  무음 2틱
    .byte $2A,$0E,$00,$21,$80,$00,$FF               ; 9DAF  톤, 14틱, 하드웨어 포락선 주기 0021h, 음량 8, 톤 주기 0 / 끝

; 효과음 05h.
snd_seq_05:
    .byte $FE,$00                                   ; 9DB6  효과음(직접 지정) 형식으로 전환
    .byte $23,$01,$10,$D0,$0F                       ; 9DB8  톤+노이즈, 1틱, 노이즈 주기 0, 음량 13, 톤 주기 15
    .byte $20,$01                                   ; 9DBD  무음 1틱
    .byte $23,$01,$10,$C0,$80                       ; 9DBF  톤+노이즈, 1틱, 노이즈 주기 0, 음량 12, 톤 주기 128
    .byte $14,$A0,$90                               ; 9DC4  노이즈 주기 8, 음량 10, 톤 주기 144
    .byte $18,$80,$A0                               ; 9DC7  노이즈 주기 16, 음량 8, 톤 주기 160
    .byte $21,$01,$1C,$60                           ; 9DCA  노이즈, 1틱, 노이즈 주기 24, 음량 6
    .byte $1F,$50,$FF                               ; 9DCE  노이즈 주기 30, 음량 5 / 끝

; 효과음 06h, 효과음 07h.
snd_seq_06:
    .byte $FE,$00                                   ; 9DD1  효과음(직접 지정) 형식으로 전환
    .byte $21,$02,$1A,$A0                           ; 9DD3  노이즈, 2틱, 노이즈 주기 20, 음량 10
    .byte $23,$01,$10,$D3,$00                       ; 9DD7  톤+노이즈, 1틱, 노이즈 주기 0, 음량 13, 톤 주기 768
    .byte $A1,$A0                                   ; 9DDC  음량 10, 톤 주기 416
    .byte $12,$A1,$B5                               ; 9DDE  노이즈 주기 4, 음량 10, 톤 주기 437
    .byte $B2,$00                                   ; 9DE1  음량 11, 톤 주기 512
    .byte $B2,$40                                   ; 9DE3  음량 11, 톤 주기 576
    .byte $16,$C2,$80                               ; 9DE5  노이즈 주기 12, 음량 12, 톤 주기 640
    .byte $B2,$C0                                   ; 9DE8  음량 11, 톤 주기 704
    .byte $A3,$00                                   ; 9DEA  음량 10, 톤 주기 768
    .byte $23,$02,$1C,$95,$00                       ; 9DEC  톤+노이즈, 2틱, 노이즈 주기 24, 음량 9, 톤 주기 1280
    .byte $96,$60                                   ; 9DF1  음량 9, 톤 주기 1632
    .byte $82,$00                                   ; 9DF3  음량 8, 톤 주기 512
    .byte $10,$84,$80                               ; 9DF5  노이즈 주기 0, 음량 8, 톤 주기 1152
    .byte $82,$D0                                   ; 9DF8  음량 8, 톤 주기 720
    .byte $82,$A0,$FF                               ; 9DFA  음량 8, 톤 주기 672 / 끝

; 효과음 08h.
snd_seq_08:
    .byte $FE,$00                                   ; 9DFD  효과음(직접 지정) 형식으로 전환
    .byte $23,$01,$15,$D1,$00                       ; 9DFF  톤+노이즈, 1틱, 노이즈 주기 10, 음량 13, 톤 주기 256
    .byte $E3,$00                                   ; 9E04  음량 14, 톤 주기 768
    .byte $C0,$80                                   ; 9E06  음량 12, 톤 주기 128
    .byte $20,$01                                   ; 9E08  무음 1틱
    .byte $22,$01,$C2,$A0                           ; 9E0A  톤, 1틱, 음량 12, 톤 주기 672
    .byte $C1,$60                                   ; 9E0E  음량 12, 톤 주기 352
    .byte $20,$01                                   ; 9E10  무음 1틱
    .byte $23,$03,$93,$F0                           ; 9E12  톤+노이즈, 3틱, 음량 9, 톤 주기 1008
    .byte $93,$80                                   ; 9E16  음량 9, 톤 주기 896
    .byte $A3,$20                                   ; 9E18  음량 10, 톤 주기 800
    .byte $A2,$B0                                   ; 9E1A  음량 10, 톤 주기 688
    .byte $B2,$A0                                   ; 9E1C  음량 11, 톤 주기 672
    .byte $B2,$70                                   ; 9E1E  음량 11, 톤 주기 624
    .byte $B2,$A0                                   ; 9E20  음량 11, 톤 주기 672
    .byte $A3,$00                                   ; 9E22  음량 10, 톤 주기 768
    .byte $94,$00                                   ; 9E24  음량 9, 톤 주기 1024
    .byte $85,$00                                   ; 9E26  음량 8, 톤 주기 1280
    .byte $76,$00                                   ; 9E28  음량 7, 톤 주기 1536
    .byte $67,$00,$FF                               ; 9E2A  음량 6, 톤 주기 1792 / 끝

; 효과음 09h.
snd_seq_09:
    .byte $FE,$00                                   ; 9E2D  효과음(직접 지정) 형식으로 전환
    .byte $22,$01,$B2,$70                           ; 9E2F  톤, 1틱, 음량 11, 톤 주기 624
    .byte $23,$01,$1F,$F0,$A0                       ; 9E33  톤+노이즈, 1틱, 노이즈 주기 30, 음량 15, 톤 주기 160
    .byte $20,$03                                   ; 9E38  무음 3틱
    .byte $22,$01,$B2,$A0                           ; 9E3A  톤, 1틱, 음량 11, 톤 주기 672
    .byte $D1,$C0                                   ; 9E3E  음량 13, 톤 주기 448
    .byte $C2,$1A                                   ; 9E40  음량 12, 톤 주기 538
    .byte $D2,$40                                   ; 9E42  음량 13, 톤 주기 576
    .byte $C2,$6A                                   ; 9E44  음량 12, 톤 주기 618
    .byte $B2,$D0                                   ; 9E46  음량 11, 톤 주기 720
    .byte $A5,$00                                   ; 9E48  음량 10, 톤 주기 1280
    .byte $96,$60                                   ; 9E4A  음량 9, 톤 주기 1632
    .byte $82,$00                                   ; 9E4C  음량 8, 톤 주기 512
    .byte $83,$00                                   ; 9E4E  음량 8, 톤 주기 768
    .byte $20,$02                                   ; 9E50  무음 2틱
    .byte $22,$01,$92,$1A                           ; 9E52  톤, 1틱, 음량 9, 톤 주기 538
    .byte $A2,$40                                   ; 9E56  음량 10, 톤 주기 576
    .byte $A2,$6A                                   ; 9E58  음량 10, 톤 주기 618
    .byte $92,$D0                                   ; 9E5A  음량 9, 톤 주기 720
    .byte $95,$00                                   ; 9E5C  음량 9, 톤 주기 1280
    .byte $86,$60                                   ; 9E5E  음량 8, 톤 주기 1632
    .byte $72,$00                                   ; 9E60  음량 7, 톤 주기 512
    .byte $63,$00,$FF                               ; 9E62  음량 6, 톤 주기 768 / 끝

; 효과음 0Ah.
snd_seq_0A:
    .byte $FE,$00                                   ; 9E65  효과음(직접 지정) 형식으로 전환
    .byte $23,$01,$1A,$A0,$3A                       ; 9E67  톤+노이즈, 1틱, 노이즈 주기 20, 음량 10, 톤 주기 58
    .byte $22,$01,$A0,$3A                           ; 9E6C  톤, 1틱, 음량 10, 톤 주기 58
    .byte $90,$70                                   ; 9E70  음량 9, 톤 주기 112
    .byte $B0,$4A                                   ; 9E72  음량 11, 톤 주기 74
    .byte $B0,$40                                   ; 9E74  음량 11, 톤 주기 64
    .byte $A0,$45                                   ; 9E76  음량 10, 톤 주기 69
    .byte $90,$30                                   ; 9E78  음량 9, 톤 주기 48
    .byte $80,$30                                   ; 9E7A  음량 8, 톤 주기 48
    .byte $70,$30                                   ; 9E7C  음량 7, 톤 주기 48
    .byte $20,$04                                   ; 9E7E  무음 4틱
    .byte $22,$01,$A0,$3C                           ; 9E80  톤, 1틱, 음량 10, 톤 주기 60
    .byte $90,$3A                                   ; 9E84  음량 9, 톤 주기 58
    .byte $80,$30                                   ; 9E86  음량 8, 톤 주기 48
    .byte $70,$30                                   ; 9E88  음량 7, 톤 주기 48
    .byte $60,$30                                   ; 9E8A  음량 6, 톤 주기 48
    .byte $20,$04                                   ; 9E8C  무음 4틱
    .byte $22,$01,$70,$3C                           ; 9E8E  톤, 1틱, 음량 7, 톤 주기 60
    .byte $70,$3A                                   ; 9E92  음량 7, 톤 주기 58
    .byte $60,$30                                   ; 9E94  음량 6, 톤 주기 48
    .byte $50,$30                                   ; 9E96  음량 5, 톤 주기 48
    .byte $40,$30                                   ; 9E98  음량 4, 톤 주기 48
    .byte $20,$04                                   ; 9E9A  무음 4틱
    .byte $22,$01,$60,$3C                           ; 9E9C  톤, 1틱, 음량 6, 톤 주기 60
    .byte $60,$3A                                   ; 9EA0  음량 6, 톤 주기 58
    .byte $50,$30                                   ; 9EA2  음량 5, 톤 주기 48
    .byte $40,$30                                   ; 9EA4  음량 4, 톤 주기 48
    .byte $30,$30,$FF                               ; 9EA6  음량 3, 톤 주기 48 / 끝

; 효과음 0Bh.
snd_seq_0B:
    .byte $FE,$00                                   ; 9EA9  효과음(직접 지정) 형식으로 전환
    .byte $23,$01,$1A,$D0,$80                       ; 9EAB  톤+노이즈, 1틱, 노이즈 주기 20, 음량 13, 톤 주기 128
    .byte $14,$D2,$00                               ; 9EB0  노이즈 주기 8, 음량 13, 톤 주기 512
    .byte $21,$01,$10,$B0                           ; 9EB3  노이즈, 1틱, 노이즈 주기 0, 음량 11
    .byte $1F,$B0                                   ; 9EB7  노이즈 주기 30, 음량 11

snd_b14_9EB9:
    .byte $10,$A0                                   ; 9EB9  노이즈 주기 0, 음량 10
    .byte $1F,$A0                                   ; 9EBB  노이즈 주기 30, 음량 10
    .byte $FE,$0A                                   ; 9EBD  여기까지 10번 연주
    .word snd_b14_9EB9                              ; 9EBF
    .byte $10,$90                                   ; 9EC1  노이즈 주기 0, 음량 9
    .byte $1F,$90                                   ; 9EC3  노이즈 주기 30, 음량 9
    .byte $21,$02,$10,$70                           ; 9EC5  노이즈, 2틱, 노이즈 주기 0, 음량 7
    .byte $1F,$70                                   ; 9EC9  노이즈 주기 30, 음량 7
    .byte $10,$60                                   ; 9ECB  노이즈 주기 0, 음량 6
    .byte $1F,$60                                   ; 9ECD  노이즈 주기 30, 음량 6
    .byte $10,$50                                   ; 9ECF  노이즈 주기 0, 음량 5
    .byte $1F,$50,$FF                               ; 9ED1  노이즈 주기 30, 음량 5 / 끝

; 효과음 0Ch.
snd_seq_0C:
    .byte $FE,$00                                   ; 9ED4  효과음(직접 지정) 형식으로 전환
    .byte $23,$01,$10,$D2,$10                       ; 9ED6  톤+노이즈, 1틱, 노이즈 주기 0, 음량 13, 톤 주기 528
    .byte $21,$01,$12,$B0                           ; 9EDB  노이즈, 1틱, 노이즈 주기 4, 음량 11
    .byte $14,$90                                   ; 9EDF  노이즈 주기 8, 음량 9
    .byte $16,$A0                                   ; 9EE1  노이즈 주기 12, 음량 10
    .byte $1A,$80                                   ; 9EE3  노이즈 주기 20, 음량 8
    .byte $23,$02,$10,$D3,$00                       ; 9EE5  톤+노이즈, 2틱, 노이즈 주기 0, 음량 13, 톤 주기 768
    .byte $21,$02,$13,$90                           ; 9EEA  노이즈, 2틱, 노이즈 주기 6, 음량 9
    .byte $16,$C0                                   ; 9EEE  노이즈 주기 12, 음량 12
    .byte $1C,$B0                                   ; 9EF0  노이즈 주기 24, 음량 11
    .byte $1F,$A0                                   ; 9EF2  노이즈 주기 30, 음량 10
    .byte $90                                       ; 9EF4  음량 9
    .byte $20,$01                                   ; 9EF5  무음 1틱
    .byte $21,$02,$10,$B0                           ; 9EF7  노이즈, 2틱, 노이즈 주기 0, 음량 11
    .byte $13,$80                                   ; 9EFB  노이즈 주기 6, 음량 8
    .byte $16,$A0                                   ; 9EFD  노이즈 주기 12, 음량 10
    .byte $1C,$90                                   ; 9EFF  노이즈 주기 24, 음량 9
    .byte $1F,$80,$FF                               ; 9F01  노이즈 주기 30, 음량 8 / 끝

; 효과음 0Dh.
snd_seq_0D:
    .byte $FE,$00                                   ; 9F04  효과음(직접 지정) 형식으로 전환
    .byte $23,$01,$10,$D2,$00                       ; 9F06  톤+노이즈, 1틱, 노이즈 주기 0, 음량 13, 톤 주기 512
    .byte $20,$02                                   ; 9F0B  무음 2틱
    .byte $23,$01,$1A,$D3,$00,$FF                   ; 9F0D  톤+노이즈, 1틱, 노이즈 주기 20, 음량 13, 톤 주기 768 / 끝

; 효과음 0Eh.
snd_seq_0E:
    .byte $FF                                       ; 9F13  끝

; 효과음 0Fh.
snd_seq_0F:
    .byte $FE,$00                                   ; 9F14  효과음(직접 지정) 형식으로 전환
    .byte $22,$01,$B0,$40                           ; 9F16  톤, 1틱, 음량 11, 톤 주기 64
    .byte $B0,$80                                   ; 9F1A  음량 11, 톤 주기 128
    .byte $B0,$50                                   ; 9F1C  음량 11, 톤 주기 80
    .byte $B0,$90                                   ; 9F1E  음량 11, 톤 주기 144
    .byte $20,$02                                   ; 9F20  무음 2틱
    .byte $22,$01,$90,$40                           ; 9F22  톤, 1틱, 음량 9, 톤 주기 64
    .byte $90,$80                                   ; 9F26  음량 9, 톤 주기 128
    .byte $90,$50                                   ; 9F28  음량 9, 톤 주기 80
    .byte $90,$A0                                   ; 9F2A  음량 9, 톤 주기 160
    .byte $20,$02                                   ; 9F2C  무음 2틱
    .byte $22,$01,$70,$40                           ; 9F2E  톤, 1틱, 음량 7, 톤 주기 64
    .byte $70,$80                                   ; 9F32  음량 7, 톤 주기 128
    .byte $70,$50                                   ; 9F34  음량 7, 톤 주기 80
    .byte $70,$A0,$FF                               ; 9F36  음량 7, 톤 주기 160 / 끝

; 효과음 10h.
snd_seq_10:
    .byte $FE,$00                                   ; 9F39  효과음(직접 지정) 형식으로 전환
    .byte $22,$01,$B0,$28                           ; 9F3B  톤, 1틱, 음량 11, 톤 주기 40
    .byte $90,$28                                   ; 9F3F  음량 9, 톤 주기 40
    .byte $80,$28                                   ; 9F41  음량 8, 톤 주기 40
    .byte $90,$28                                   ; 9F43  음량 9, 톤 주기 40
    .byte $60,$29                                   ; 9F45  음량 6, 톤 주기 41
    .byte $50,$28                                   ; 9F47  음량 5, 톤 주기 40
    .byte $40,$28                                   ; 9F49  음량 4, 톤 주기 40
    .byte $30,$28,$FF                               ; 9F4B  음량 3, 톤 주기 40 / 끝

; 효과음 11h.
snd_seq_11:
    .byte $FE,$00                                   ; 9F4E  효과음(직접 지정) 형식으로 전환
    .byte $23,$01,$10,$80,$18                       ; 9F50  톤+노이즈, 1틱, 노이즈 주기 0, 음량 8, 톤 주기 24
    .byte $70,$10                                   ; 9F55  음량 7, 톤 주기 16
    .byte $90,$24                                   ; 9F57  음량 9, 톤 주기 36
    .byte $80,$10                                   ; 9F59  음량 8, 톤 주기 16
    .byte $A0,$24                                   ; 9F5B  음량 10, 톤 주기 36
    .byte $90,$10                                   ; 9F5D  음량 9, 톤 주기 16
    .byte $B0,$24                                   ; 9F5F  음량 11, 톤 주기 36
    .byte $90,$10                                   ; 9F61  음량 9, 톤 주기 16
    .byte $A0,$24                                   ; 9F63  음량 10, 톤 주기 36
    .byte $90,$10                                   ; 9F65  음량 9, 톤 주기 16
    .byte $A0,$24                                   ; 9F67  음량 10, 톤 주기 36
    .byte $80,$10                                   ; 9F69  음량 8, 톤 주기 16
    .byte $90,$24                                   ; 9F6B  음량 9, 톤 주기 36
    .byte $70,$10                                   ; 9F6D  음량 7, 톤 주기 16
    .byte $80,$24                                   ; 9F6F  음량 8, 톤 주기 36
    .byte $60,$10                                   ; 9F71  음량 6, 톤 주기 16
    .byte $70,$24                                   ; 9F73  음량 7, 톤 주기 36
    .byte $50,$10                                   ; 9F75  음량 5, 톤 주기 16
    .byte $60,$24                                   ; 9F77  음량 6, 톤 주기 36
    .byte $40,$10                                   ; 9F79  음량 4, 톤 주기 16
    .byte $50,$24                                   ; 9F7B  음량 5, 톤 주기 36
    .byte $30,$10                                   ; 9F7D  음량 3, 톤 주기 16
    .byte $40,$24                                   ; 9F7F  음량 4, 톤 주기 36
    .byte $30,$10                                   ; 9F81  음량 3, 톤 주기 16
    .byte $30,$24,$FF                               ; 9F83  음량 3, 톤 주기 36 / 끝

; 효과음 12h, 효과음 22h.
snd_seq_12:
    .byte $FE,$00                                   ; 9F86  효과음(직접 지정) 형식으로 전환
    .byte $22,$01,$A0,$25                           ; 9F88  톤, 1틱, 음량 10, 톤 주기 37
    .byte $B0,$40                                   ; 9F8C  음량 11, 톤 주기 64
    .byte $00,$00                                   ; 9F8E  음량 0, 톤 주기 0
    .byte $B0,$5B                                   ; 9F90  음량 11, 톤 주기 91
    .byte $B0,$80                                   ; 9F92  음량 11, 톤 주기 128
    .byte $00,$00                                   ; 9F94  음량 0, 톤 주기 0
    .byte $B0,$B0                                   ; 9F96  음량 11, 톤 주기 176
    .byte $B0,$DB                                   ; 9F98  음량 11, 톤 주기 219
    .byte $C1,$43                                   ; 9F9A  음량 12, 톤 주기 323
    .byte $C1,$84                                   ; 9F9C  음량 12, 톤 주기 388
    .byte $B2,$00                                   ; 9F9E  음량 11, 톤 주기 512
    .byte $B3,$00                                   ; 9FA0  음량 11, 톤 주기 768
    .byte $A0,$B0                                   ; 9FA2  음량 10, 톤 주기 176
    .byte $A0,$DB                                   ; 9FA4  음량 10, 톤 주기 219
    .byte $B1,$43                                   ; 9FA6  음량 11, 톤 주기 323
    .byte $B1,$84                                   ; 9FA8  음량 11, 톤 주기 388
    .byte $A2,$00                                   ; 9FAA  음량 10, 톤 주기 512
    .byte $A3,$00                                   ; 9FAC  음량 10, 톤 주기 768
    .byte $94,$05                                   ; 9FAE  음량 9, 톤 주기 1029
    .byte $90,$B0                                   ; 9FB0  음량 9, 톤 주기 176
    .byte $90,$DB                                   ; 9FB2  음량 9, 톤 주기 219
    .byte $A1,$43                                   ; 9FB4  음량 10, 톤 주기 323
    .byte $A1,$84                                   ; 9FB6  음량 10, 톤 주기 388
    .byte $92,$00                                   ; 9FB8  음량 9, 톤 주기 512
    .byte $93,$00                                   ; 9FBA  음량 9, 톤 주기 768
    .byte $84,$05                                   ; 9FBC  음량 8, 톤 주기 1029
    .byte $85,$50,$FF                               ; 9FBE  음량 8, 톤 주기 1360 / 끝

; 효과음 13h.
snd_seq_13:
    .byte $FE,$00                                   ; 9FC1  효과음(직접 지정) 형식으로 전환
    .byte $22,$01,$D0,$60                           ; 9FC3  톤, 1틱, 음량 13, 톤 주기 96
    .byte $20,$03                                   ; 9FC7  무음 3틱
    .byte $22,$01,$D0,$4C                           ; 9FC9  톤, 1틱, 음량 13, 톤 주기 76
    .byte $20,$09                                   ; 9FCD  무음 9틱
    .byte $22,$01,$A0,$60                           ; 9FCF  톤, 1틱, 음량 10, 톤 주기 96
    .byte $20,$03                                   ; 9FD3  무음 3틱
    .byte $22,$01,$A0,$4C                           ; 9FD5  톤, 1틱, 음량 10, 톤 주기 76
    .byte $20,$08                                   ; 9FD9  무음 8틱
    .byte $22,$01,$70,$60                           ; 9FDB  톤, 1틱, 음량 7, 톤 주기 96
    .byte $20,$03                                   ; 9FDF  무음 3틱
    .byte $22,$01,$70,$4C,$FF                       ; 9FE1  톤, 1틱, 음량 7, 톤 주기 76 / 끝

; 효과음 14h.
snd_seq_14:
    .byte $FE,$00                                   ; 9FE6  효과음(직접 지정) 형식으로 전환
    .byte $23,$01,$10,$C0,$22                       ; 9FE8  톤+노이즈, 1틱, 노이즈 주기 0, 음량 12, 톤 주기 34
    .byte $B0,$21                                   ; 9FED  음량 11, 톤 주기 33
    .byte $13,$A0,$22                               ; 9FEF  노이즈 주기 6, 음량 10, 톤 주기 34
    .byte $90,$22                                   ; 9FF2  음량 9, 톤 주기 34
    .byte $10,$C0,$21                               ; 9FF4  노이즈 주기 0, 음량 12, 톤 주기 33
    .byte $B0,$20                                   ; 9FF7  음량 11, 톤 주기 32
    .byte $13,$A0,$21                               ; 9FF9  노이즈 주기 6, 음량 10, 톤 주기 33
    .byte $90,$21                                   ; 9FFC  음량 9, 톤 주기 33
    .byte $10,$C0                                   ; 9FFE  노이즈 주기 0, 음량 12, 톤 주기 32
.reloc
.endscope
