; 아케이드 ROM의 뱅크 5. 게임은 여기의 표와 자료를 예전 주소 그대로 $6000의 창에서 읽는다. 워드는 상위 바이트가 먼저(.dbyt).
; 사이에 있는 6809 코드는 실행되지 않는다(주소를 지키려고 남겨 두었다. 표의 끝 뒤를 읽는 루틴도 있다). [이름] = ram.inc 에 주소가 있는 이름

        .segment "ARC5"

; bank5 - 시작 주소 $6000, 뱅크 5
; 블록 400 이상의 타일 코드, 블록의 색, 정지 화면 스테이지의 맵.

; 블록 400-44E: 32x32 픽셀 = 타일 코드 4개짜리 4줄. C3F0, C4C0, C68E, C7D4에서 읽음.
; [block_tiles_400]
        .byte $10,$10,$10,$10,$10,$0C,$10,$10,$10,$10,$10,$10,$10,$62,$10,$10 ; 6000  블록 400
        .byte $10,$55,$10,$10,$10,$5D,$10,$10,$10,$5D,$10,$10,$10,$51,$10,$10 ; 6010  블록 401
        .byte $10,$62,$10,$10,$10,$57,$10,$10,$10,$5F,$10,$10,$10,$62,$10,$10 ; 6020  블록 402
        .byte $10,$60,$10,$10,$10,$10,$10,$10,$10,$55,$10,$10,$10,$5D,$10,$10 ; 6030  블록 403
        .byte $10,$51,$10,$10,$10,$57,$10,$10,$10,$10,$10,$10,$10,$0C,$10,$10 ; 6040  블록 404
        .byte $10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10 ; 6050  블록 405
        .byte $10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10 ; 6060  블록 406
        .byte $10,$10,$10,$10,$10,$10,$10,$10,$10,$0C,$10,$10,$10,$10,$10,$10 ; 6070  블록 407
        .byte $10,$65,$10,$10,$10,$62,$10,$10,$10,$5F,$10,$10,$10,$64,$10,$10 ; 6080  블록 408
        .byte $10,$51,$10,$10,$10,$63,$10,$10,$10,$10,$10,$10,$10,$0C,$10,$10 ; 6090  블록 409
        .byte $87,$97,$A7,$B7,$86,$96,$A6,$B6,$85,$95,$A5,$B5,$84,$94,$A4,$B4 ; 60A0  블록 40A
        .byte $10,$10,$10,$10,$10,$10,$10,$10,$10,$0C,$10,$10,$10,$10,$10,$10 ; 60B0  블록 40B
        .byte $10,$5F,$10,$10,$10,$53,$10,$10,$10,$5C,$10,$10,$10,$51,$10,$10 ; 60C0  블록 40C
        .byte $10,$56,$10,$10,$10,$10,$10,$10,$10,$59,$10,$10,$10,$5B,$10,$10 ; 60D0  블록 40D
        .byte $10,$65,$10,$10,$10,$69,$10,$10,$10,$55,$10,$10,$10,$54,$10,$10 ; 60E0  블록 40E
        .byte $10,$59,$10,$10,$10,$58,$10,$10,$10,$10,$10,$10,$10,$0C,$10,$10 ; 60F0  블록 40F
        .byte $8F,$9F,$AF,$BF,$8E,$9E,$AE,$BE,$8D,$9D,$AD,$BD,$8C,$9C,$AC,$BC ; 6100  블록 410
        .byte $10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10 ; 6110  블록 411
        .byte $10,$0C,$10,$10,$10,$10,$10,$10,$10,$51,$10,$10,$10,$62,$10,$10 ; 6120  블록 412
        .byte $10,$52,$10,$10,$10,$5F,$10,$10,$10,$53,$10,$10,$10,$10,$10,$10 ; 6130  블록 413
        .byte $10,$59,$10,$10,$10,$58,$10,$10,$10,$53,$10,$10,$10,$59,$10,$10 ; 6140  블록 414
        .byte $10,$5F,$10,$10,$10,$5B,$10,$10,$10,$10,$10,$10,$10,$0C,$10,$10 ; 6150  블록 415
        .byte $CB,$DB,$EB,$FB,$CA,$DA,$EA,$FA,$C9,$D9,$E9,$F9,$C8,$D8,$E8,$F8 ; 6160  블록 416
        .byte $10,$10,$10,$10,$10,$10,$10,$10,$10,$0C,$10,$10,$10,$10,$10,$10 ; 6170  블록 417
        .byte $10,$63,$10,$10,$10,$53,$10,$10,$10,$59,$10,$10,$10,$58,$10,$10 ; 6180  블록 418
        .byte $10,$60,$10,$10,$10,$51,$10,$10,$10,$62,$10,$10,$10,$57,$10,$10 ; 6190  블록 419
        .byte $10,$10,$10,$10,$10,$5F,$10,$10,$10,$55,$10,$10,$10,$54,$10,$10 ; 61A0  블록 41A
        .byte $10,$59,$10,$10,$10,$66,$10,$10,$10,$10,$10,$10,$10,$0C,$10,$10 ; 61B0  블록 41B
        .byte $10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10 ; 61C0  블록 41C
        .byte $10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10 ; 61D0  블록 41D
        .byte $10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$0C,$10,$10 ; 61E0  블록 41E
        .byte $10,$10,$10,$10,$10,$5F,$10,$10,$10,$57,$10,$10,$10,$5E,$10,$10 ; 61F0  블록 41F
        .byte $10,$55,$10,$10,$10,$5B,$10,$10,$10,$10,$10,$10,$10,$0C,$10,$10 ; 6200  블록 420
        .byte $8B,$9B,$AB,$BB,$8A,$9A,$AA,$BA,$89,$99,$A9,$B9,$88,$98,$A8,$B8 ; 6210  블록 421
        .byte $10,$0C,$10,$10,$10,$10,$10,$10,$10,$5F,$10,$10,$10,$59,$10,$10 ; 6220  블록 422
        .byte $10,$62,$10,$10,$10,$5F,$10,$10,$10,$5E,$10,$10,$10,$10,$10,$10 ; 6230  블록 423
        .byte $10,$55,$10,$10,$10,$64,$10,$10,$10,$51,$10,$10,$10,$5E,$10,$10 ; 6240  블록 424
        .byte $10,$5F,$10,$10,$10,$59,$10,$10,$10,$63,$10,$10,$10,$63,$10,$10 ; 6250  블록 425
        .byte $10,$51,$10,$10,$10,$60,$10,$10,$10,$10,$10,$10,$10,$0C,$10,$10 ; 6260  블록 426
        .byte $C7,$D7,$E7,$F7,$C6,$D6,$E6,$F6,$C5,$D5,$E5,$F5,$C4,$D4,$E4,$F4 ; 6270  블록 427
        .byte $10,$0C,$10,$10,$10,$10,$10,$10,$10,$62,$10,$10,$10,$5F,$10,$10 ; 6280  블록 428
        .byte $10,$64,$10,$10,$10,$59,$10,$10,$10,$54,$10,$10,$10,$55,$10,$10 ; 6290  블록 429
        .byte $10,$10,$10,$10,$10,$54,$10,$10,$10,$5E,$10,$10,$10,$65,$10,$10 ; 62A0  블록 42A
        .byte $10,$5F,$10,$10,$10,$63,$10,$10,$10,$10,$10,$10,$10,$0C,$10,$10 ; 62B0  블록 42B
        .byte $10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10 ; 62C0  블록 42C
        .byte $10,$10,$10,$10,$10,$10,$10,$10,$10,$0C,$10,$10,$10,$10,$10,$10 ; 62D0  블록 42D
        .byte $10,$58,$10,$10,$10,$51,$10,$10,$10,$5A,$10,$10,$10,$10,$10,$10 ; 62E0  블록 42E
        .byte $10,$59,$10,$10,$10,$5B,$10,$10,$10,$65,$10,$10,$10,$6A,$10,$10 ; 62F0  블록 42F
        .byte $10,$51,$10,$10,$10,$5B,$10,$10,$10,$10,$10,$10,$10,$0C,$10,$10 ; 6300  블록 430
        .byte $C3,$D3,$E3,$F3,$C2,$D2,$E2,$F2,$C1,$D1,$E1,$F1,$C0,$D0,$E0,$F0 ; 6310  블록 431
        .byte $10,$0C,$10,$10,$10,$10,$10,$10,$10,$62,$10,$10,$10,$55,$10,$10 ; 6320  블록 432
        .byte $10,$55,$10,$10,$10,$5E,$10,$10,$10,$59,$10,$10,$10,$57,$10,$10 ; 6330  블록 433
        .byte $10,$5E,$10,$10,$10,$55,$10,$10,$10,$10,$10,$10,$10,$0C,$10,$10 ; 6340  블록 434
        .byte $10,$0C,$10,$10,$10,$10,$10,$10,$10,$5F,$10,$10,$10,$64,$10,$10 ; 6350  블록 435
        .byte $10,$5F,$10,$10,$10,$5D,$10,$10,$10,$51,$10,$10,$10,$5D,$10,$10 ; 6360  블록 436
        .byte $10,$51,$10,$10,$10,$69,$10,$10,$10,$10,$10,$10,$10,$5D,$10,$10 ; 6370  블록 437
        .byte $10,$5F,$10,$10,$10,$62,$10,$10,$10,$10,$10,$10,$10,$0C,$10,$10 ; 6380  블록 438
        .byte $CF,$DF,$EF,$FF,$CE,$DE,$EE,$FE,$CD,$DD,$ED,$FD,$CC,$DC,$EC,$FC ; 6390  블록 439
        .byte $10,$10,$10,$10,$10,$0C,$10,$10,$10,$10,$10,$10,$10,$69,$10,$10 ; 63A0  블록 43A
        .byte $10,$52,$10,$10,$10,$10,$10,$10,$10,$54,$10,$10,$10,$55,$10,$10 ; 63B0  블록 43B
        .byte $10,$64,$10,$10,$10,$53,$10,$10,$10,$55,$10,$10,$10,$62,$10,$10 ; 63C0  블록 43C
        .byte $10,$59,$10,$10,$10,$54,$10,$10,$10,$10,$10,$10,$10,$0C,$10,$10 ; 63D0  블록 43D
        .byte $10,$0C,$10,$10,$10,$10,$10,$10,$10,$59,$10,$10,$10,$5A,$10,$10 ; 63E0  블록 43E
        .byte $10,$5F,$10,$10,$10,$5B,$10,$10,$10,$10,$10,$10,$10,$0C,$10,$10 ; 63F0  블록 43F
        .byte $83,$93,$A3,$B3,$82,$92,$A2,$B2,$81,$91,$A1,$B1,$80,$90,$A0,$B0 ; 6400  블록 440
        .byte $10,$0C,$10,$10,$10,$10,$10,$10,$10,$69,$10,$10,$10,$52,$10,$10 ; 6410  블록 441
        .byte $10,$10,$10,$10,$10,$54,$10,$10,$10,$55,$10,$10,$10,$64,$10,$10 ; 6420  블록 442
        .byte $10,$5E,$10,$10,$10,$55,$10,$10,$10,$63,$10,$10,$10,$55,$10,$10 ; 6430  블록 443
        .byte $10,$62,$10,$10,$10,$60,$10,$10,$10,$10,$10,$10,$10,$0C,$10,$10 ; 6440  블록 444
        .byte $40,$40,$40,$40,$40,$7F,$4B,$40,$4F,$5F,$6F,$40,$4E,$5E,$6E,$7E ; 6450  블록 445
        .byte $40,$5D,$6D,$7D,$40,$5C,$6C,$7C,$40,$40,$40,$40,$40,$40,$40,$40 ; 6460  블록 446
        .byte $40,$40,$40,$40,$74,$40,$40,$40,$73,$40,$40,$40,$72,$40,$40,$40 ; 6470  블록 447
        .byte $71,$40,$40,$40,$70,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40 ; 6480  블록 448
        .byte $10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10 ; 6490  블록 449
        .byte $10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$0C,$10,$62,$10,$10,$10 ; 64A0  블록 44A
        .byte $55,$10,$5F,$10,$5E,$10,$52,$10,$57,$10,$5E,$10,$59,$10,$59,$10 ; 64B0  블록 44B
        .byte $63,$10,$5A,$10,$55,$10,$10,$10,$54,$10,$59,$10,$10,$10,$62,$10 ; 64C0  블록 44C
        .byte $5C,$10,$51,$10,$51,$10,$67,$10,$59,$10,$59,$10,$53,$10,$58,$10 ; 64D0  블록 44D
        .byte $55,$10,$63,$10,$60,$10,$59,$10,$63,$10,$10,$10,$10,$10,$0C,$10 ; 64E0  블록 44E

; 블록마다의 색 RAM 바이트(인덱스 = 블록 번호 000-44F), 타일 16 개 모두에 쓴다. 마지막 항목은 블록이 없다.
; [block_colours]
        .byte $80,$80,$80,$80,$80,$80,$80,$80,$80,$80,$80,$80,$80,$80,$80,$80 ; 64F0  블록 000-00F
        .byte $80,$08,$08,$08,$08,$08,$08,$08,$08,$08,$08,$08,$08,$08,$08,$88 ; 6500  블록 010-01F
        .byte $88,$88,$88,$88,$88,$88,$88,$88,$80,$08,$08,$08,$08,$08,$88,$88 ; 6510  블록 020-02F
        .byte $88,$88,$88,$88,$88,$88,$88,$88,$88,$88,$88,$88,$88,$88,$88,$88 ; 6520  블록 030-03F
        .byte $88,$10,$10,$10,$10,$80,$08,$88,$88,$08,$80,$80,$80,$80,$08,$10 ; 6530  블록 040-04F
        .byte $10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10 ; 6540  블록 050-05F
        .byte $10,$90,$90,$90,$90,$90,$90,$90,$90,$90,$90,$90,$90,$90,$90,$90 ; 6550  블록 060-06F
        .byte $90,$08,$08,$80,$80,$80,$18,$18,$18,$18,$18,$18,$18,$18,$18,$18 ; 6560  블록 070-07F
        .byte $18,$18,$18,$18,$18,$18,$18,$18,$18,$18,$18,$18,$18,$18,$18,$90 ; 6570  블록 080-08F
        .byte $90,$90,$98,$98,$98,$80,$80,$80,$98,$98,$98,$98,$98,$98,$98,$80 ; 6580  블록 090-09F
        .byte $20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20 ; 6590  블록 0A0-0AF
        .byte $08,$08,$08,$08,$08,$08,$08,$08,$98,$98,$98,$98,$28,$28,$28,$28 ; 65A0  블록 0B0-0BF
        .byte $88,$88,$88,$88,$88,$88,$88,$88,$88,$88,$88,$88,$88,$88,$88,$20 ; 65B0  블록 0C0-0CF
        .byte $20,$A0,$88,$88,$88,$00,$00,$00,$30,$30,$30,$28,$28,$28,$18,$30 ; 65C0  블록 0D0-0DF
        .byte $A0,$A0,$A0,$A0,$A0,$A0,$A0,$A0,$A0,$A0,$98,$98,$98,$98,$98,$A0 ; 65D0  블록 0E0-0EF
        .byte $A0,$A0,$A0,$A0,$A0,$A0,$A0,$A0,$A0,$A0,$A0,$A0,$A0,$30,$30,$30 ; 65E0  블록 0F0-0FF
        .byte $38,$38,$38,$38,$38,$38,$38,$38,$38,$38,$38,$38,$38,$38,$38,$38 ; 65F0  블록 100-10F
        .byte $38,$38,$38,$38,$38,$38,$38,$38,$38,$38,$38,$38,$38,$38,$38,$38 ; 6600  블록 110-11F
        .byte $38,$38,$38,$38,$38,$28,$28,$28,$30,$30,$30,$30,$30,$30,$30,$30 ; 6610  블록 120-12F
        .byte $30,$30,$30,$30,$30,$30,$30,$30,$30,$30,$30,$30,$30,$30,$A8,$A8 ; 6620  블록 130-13F
        .byte $A8,$A8,$A8,$A8,$A8,$A8,$A8,$A8,$F0,$F0,$E0,$50,$C8,$28,$C8,$C8 ; 6630  블록 140-14F
        .byte $28,$28,$28,$28,$28,$28,$28,$28,$28,$28,$28,$28,$28,$28,$28,$28 ; 6640  블록 150-15F
        .byte $A8,$A8,$A8,$A8,$A8,$30,$30,$30,$30,$30,$30,$30,$30,$30,$30,$30 ; 6650  블록 160-16F
        .byte $30,$30,$30,$30,$30,$30,$30,$E0,$30,$30,$30,$30,$30,$30,$30,$30 ; 6660  블록 170-17F
        .byte $30,$30,$30,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0 ; 6670  블록 180-18F
        .byte $C0,$C0,$C0,$C0,$C0,$C0,$C0,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 6680  블록 190-19F
        .byte $00,$00,$00,$60,$60,$60,$60,$60,$60,$60,$60,$60,$28,$28,$28,$30 ; 6690  블록 1A0-1AF
        .byte $30,$30,$28,$28,$28,$28,$28,$28,$28,$28,$28,$28,$60,$60,$60,$60 ; 66A0  블록 1B0-1BF
        .byte $60,$60,$60,$60,$60,$60,$60,$60,$60,$60,$60,$60,$60,$60,$60,$E0 ; 66B0  블록 1C0-1CF
        .byte $E0,$E0,$E0,$E0,$E0,$E0,$E0,$E0,$E0,$E0,$E0,$E0,$E0,$E0,$E0,$E0 ; 66C0  블록 1D0-1DF
        .byte $E0,$E0,$E0,$E0,$E0,$E0,$E0,$E0,$E0,$E0,$E0,$E0,$E0,$E0,$E0,$E0 ; 66D0  블록 1E0-1EF
        .byte $E0,$E0,$E0,$E0,$60,$60,$68,$68,$68,$68,$68,$68,$68,$68,$68,$68 ; 66E0  블록 1F0-1FF
        .byte $40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40 ; 66F0  블록 200-20F
        .byte $40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40 ; 6700  블록 210-21F
        .byte $40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40 ; 6710  블록 220-22F
        .byte $40,$40,$40,$40,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0 ; 6720  블록 230-23F
        .byte $C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0 ; 6730  블록 240-24F
        .byte $C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$E8,$E8,$E8,$E8,$E8,$E8 ; 6740  블록 250-25F
        .byte $E8,$E8,$E8,$E8,$E8,$E8,$E8,$E8,$E8,$E8,$E8,$E8,$E8,$E8,$E8,$68 ; 6750  블록 260-26F
        .byte $68,$68,$68,$68,$68,$E8,$E8,$E8,$E8,$E8,$E8,$E8,$E8,$E8,$E8,$E8 ; 6760  블록 270-27F
        .byte $E8,$E8,$E8,$68,$E8,$E8,$E8,$E8,$00,$E8,$E8,$E8,$E8,$E8,$E8,$E8 ; 6770  블록 280-28F
        .byte $E8,$E8,$68,$68,$E8,$E8,$68,$68,$70,$70,$70,$70,$70,$70,$70,$70 ; 6780  블록 290-29F
        .byte $70,$70,$70,$70,$70,$70,$70,$70,$70,$70,$70,$70,$70,$70,$70,$70 ; 6790  블록 2A0-2AF
        .byte $70,$70,$70,$70,$70,$70,$70,$70,$70,$70,$70,$70,$70,$70,$70,$70 ; 67A0  블록 2B0-2BF
        .byte $70,$70,$70,$70,$F0,$F0,$F0,$F0,$F0,$F0,$F0,$F0,$F0,$F0,$F0,$F0 ; 67B0  블록 2C0-2CF
        .byte $F0,$F0,$F0,$F0,$F0,$F0,$F0,$F0,$78,$78,$78,$78,$78,$78,$78,$78 ; 67C0  블록 2D0-2DF
        .byte $78,$78,$78,$78,$78,$78,$78,$78,$78,$78,$78,$78,$78,$F8,$F8,$F8 ; 67D0  블록 2E0-2EF
        .byte $F8,$F8,$F8,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 67E0  블록 2F0-2FF
        .byte $40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$C0,$C0,$C0,$C0,$C0 ; 67F0  블록 300-30F
        .byte $C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$40,$40,$40 ; 6800  블록 310-31F
        .byte $40,$40,$40,$C0,$40,$40,$C0,$40,$40,$40,$40,$40,$40,$40,$40,$C0 ; 6810  블록 320-32F
        .byte $C0,$40,$48,$48,$48,$48,$48,$48,$48,$48,$48,$48,$48,$48,$48,$48 ; 6820  블록 330-33F
        .byte $48,$48,$48,$48,$48,$48,$48,$48,$48,$C8,$C8,$C8,$C8,$C8,$C8,$C8 ; 6830  블록 340-34F
        .byte $C8,$C8,$C8,$C8,$C8,$40,$C8,$C8,$C8,$C8,$C8,$50,$C8,$50,$50,$50 ; 6840  블록 350-35F
        .byte $50,$50,$50,$50,$50,$50,$50,$50,$40,$40,$40,$40,$40,$40,$C0,$C0 ; 6850  블록 360-36F
        .byte $C0,$C0,$40,$40,$C0,$40,$40,$40,$40,$C0,$C0,$40,$C0,$C0,$40,$C0 ; 6860  블록 370-37F
        .byte $40,$40,$40,$40,$40,$C0,$C0,$C0,$40,$C0,$C0,$C0,$50,$50,$50,$50 ; 6870  블록 380-38F
        .byte $50,$50,$50,$50,$50,$50,$D0,$D0,$D0,$D0,$D0,$50,$C0,$D0,$D0,$D0 ; 6880  블록 390-39F
        .byte $D0,$D0,$D0,$D0,$D0,$D0,$D0,$D0,$D0,$D0,$D0,$D0,$D0,$D0,$D0,$50 ; 6890  블록 3A0-3AF
        .byte $50,$58,$58,$58,$58,$00,$08,$08,$08,$08,$08,$08,$08,$08,$08,$08 ; 68A0  블록 3B0-3BF
        .byte $08,$08,$08,$08,$78,$78,$F8,$78,$78,$78,$F8,$F8,$F8,$78,$78,$F8 ; 68B0  블록 3C0-3CF
        .byte $F8,$F8,$78,$78,$F8,$F8,$F8,$F8,$F8,$F8,$F8,$F8,$70,$70,$70,$E8 ; 68C0  블록 3D0-3DF
        .byte $E8,$E8,$D8,$D8,$D8,$D8,$C8,$C8,$C8,$C8,$C8,$C8,$C8,$C8,$C8,$C8 ; 68D0  블록 3E0-3EF
        .byte $C8,$C8,$C8,$C8,$C8,$C8,$C8,$50,$50,$50,$50,$50,$00,$00,$00,$00 ; 68E0  블록 3F0-3FF
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$B0,$00,$00,$00,$00,$00 ; 68F0  블록 400-40F
        .byte $B0,$00,$00,$00,$00,$00,$B0,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 6900  블록 410-41F
        .byte $00,$B0,$00,$00,$00,$00,$00,$B0,$00,$00,$00,$00,$00,$00,$00,$00 ; 6910  블록 420-42F
        .byte $00,$B0,$00,$00,$00,$00,$00,$00,$00,$B0,$00,$00,$00,$00,$00,$00 ; 6920  블록 430-43F
        .byte $B0,$00,$00,$00,$00,$B0,$B0,$B0,$B0,$00,$00,$00,$00,$00,$00,$00 ; 6930  블록 440-44F

; 스테이지 0, 칩 1: 띠 번호, 거리 32 픽셀마다 워드 하나; 인덱스 = 거리 / 32. 스테이지 길이 $654 픽셀은 처음 51 워드를 쓴다
; [map_a_stage0]
        .dbyt $0000,$0001,$0002,$0003,$0004,$0005,$0006,$0007 ; 6940  거리 0000
        .dbyt $0008,$0009,$000A,$000B,$000C,$000D,$000E,$000F ; 6950  거리 0100
        .dbyt $0010,$0011,$0012,$0013,$0014,$0015,$0016,$0017 ; 6960  거리 0200
        .dbyt $0018,$0019,$001A,$001B,$001C,$001D,$001E,$001F ; 6970  거리 0300
        .dbyt $0020,$0021,$0022,$0023,$0024,$0021,$0022,$0023 ; 6980  거리 0400
        .dbyt $0024,$0031,$0025,$0026,$0027,$0028,$0029,$002A ; 6990  거리 0500
        .dbyt $002D,$002E,$002F,$0030,$0024,$0021,$0022,$0023 ; 69A0  거리 0600
        .dbyt $0024,$0021,$0022,$0023,$0024,$0021,$0022,$0023 ; 69B0  거리 0700
        .dbyt $0024,$0021,$0022,$0023,$0024,$0021,$0022,$0023 ; 69C0  거리 0800
        .dbyt $0024,$0021,$0022,$0023,$0024,$0021,$0022,$0023 ; 69D0  거리 0900

; 스테이지 2(고정된 한 화면), 칩 2: 블록 번호, 8개짜리 8열, 왼쪽 위에서 아래로
; [map_a_stage2]
        .dbyt $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; 69E0
        .dbyt $0000,$0206,$020D,$0214,$021B,$0222,$0229,$0000 ; 69F0
        .dbyt $0000,$0207,$020E,$0215,$021C,$0223,$022A,$0000 ; 6A00
        .dbyt $0201,$0208,$020F,$0216,$021D,$0224,$022B,$0230 ; 6A10
        .dbyt $0202,$0209,$0210,$0217,$021E,$0225,$022C,$0231 ; 6A20
        .dbyt $0203,$020A,$0211,$0218,$021F,$0226,$022D,$0232 ; 6A30
        .dbyt $0204,$020B,$0212,$0219,$0220,$0227,$020B,$0233 ; 6A40
        .dbyt $0205,$020C,$0213,$021A,$0221,$0228,$022F,$0200 ; 6A50

; 스테이지 2, 칩 1: 블록 번호, 8개짜리 8열, 왼쪽 위에서 아래로
; [map_b_stage2]
        .dbyt $0128,$012A,$012F,$0131,$0133,$0135,$0137,$013C ; 6A60
        .dbyt $0128,$012B,$0130,$0132,$0134,$0136,$0138,$013C ; 6A70
        .dbyt $0128,$012C,$0000,$0000,$0000,$0000,$0139,$013C ; 6A80
        .dbyt $0129,$012D,$0000,$0000,$0000,$0000,$013A,$013D ; 6A90
        .dbyt $0000,$012E,$0000,$0000,$0000,$0000,$013B,$0000 ; 6AA0
        .dbyt $0000,$012E,$0000,$0000,$0000,$0000,$013B,$0000 ; 6AB0
        .dbyt $0000,$012E,$0000,$0000,$0000,$0000,$013B,$0000 ; 6AC0
        .dbyt $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; 6AD0

; 스테이지 3, 칩 1: 띠 번호, 거리 32픽셀마다 워드 하나; 인덱스 = 거리 / 32. 길이 $4EE픽셀
; [map_a_stage3]
        .dbyt $009A,$009B,$009C,$009D,$009E,$009F,$00A0,$00A1 ; 6AE0  거리 0000
        .dbyt $00A2,$00A3,$00A4,$00A5,$00A6,$00A7,$00A8,$00A9 ; 6AF0  거리 0100
        .dbyt $00AA,$00AB,$00AC,$00AD,$00AE,$00AF,$00B0,$00B1 ; 6B00  거리 0200
        .dbyt $00B2,$00B3,$00B4,$00B5,$00B6,$00B7,$00B8,$00B9 ; 6B10  거리 0300
        .dbyt $00BA,$00BB,$00BC,$00BD,$00BE,$00BF,$00C0,$00C1 ; 6B20  거리 0400

; 스테이지 5(고정된 한 화면), 칩 2: 블록 번호, 8개짜리 8열, 왼쪽 위에서 아래로
; [map_a_stage5]
        .dbyt $0234,$023B,$0243,$024B,$0252,$0259,$0189,$0190 ; 6B30
        .dbyt $0235,$023C,$0244,$024C,$0253,$0183,$018A,$0191 ; 6B40
        .dbyt $0235,$023D,$0245,$0245,$0245,$0245,$018B,$0191 ; 6B50
        .dbyt $0236,$023E,$0246,$024D,$0254,$0184,$018C,$0192 ; 6B60
        .dbyt $0237,$023F,$0247,$024E,$0255,$0185,$018D,$0193 ; 6B70
        .dbyt $0238,$0240,$0248,$024F,$0256,$0186,$018E,$0194 ; 6B80
        .dbyt $0239,$0241,$0249,$0250,$0257,$0187,$0241,$0195 ; 6B90
        .dbyt $023A,$0242,$024A,$0251,$0258,$0188,$018F,$0196 ; 6BA0

; 스테이지 5, 칩 1: 블록 번호, 8개짜리 8열, 왼쪽 위에서 아래로, 모두 블록 0
; [map_b_stage5]
        .dbyt $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; 6BB0
        .dbyt $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; 6BC0
        .dbyt $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; 6BD0
        .dbyt $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; 6BE0
        .dbyt $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; 6BF0
        .dbyt $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; 6C00
        .dbyt $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; 6C10
        .dbyt $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; 6C20

; 스테이지 6, 칩 1: 띠 번호, 거리 32픽셀마다 워드 하나; 인덱스 = 거리 / 32. 길이 $17DE픽셀
; [map_a_stage6]
        .dbyt $00D2,$00D3,$00D4,$00D3,$00D2,$00D3,$00D4,$00D3 ; 6C30  거리 0000
        .dbyt $00D2,$00D3,$00D4,$00D3,$00D2,$00D3,$00D4,$00D5 ; 6C40  거리 0100
        .dbyt $00DB,$005F,$0060,$005F,$0060,$005F,$0061,$0062 ; 6C50  거리 0200
        .dbyt $0063,$0064,$0065,$0066,$0067,$0068,$0069,$0064 ; 6C60  거리 0300
        .dbyt $006A,$006B,$006C,$006B,$006D,$0064,$0064,$0064 ; 6C70  거리 0400
        .dbyt $006A,$00D6,$005D,$005C,$005B,$005C,$005D,$005C ; 6C80  거리 0500
        .dbyt $005B,$005C,$005D,$005C,$005B,$005C,$005D,$00DE ; 6C90  거리 0600
        .dbyt $0070,$0070,$0071,$0072,$0071,$0073,$0074,$0073 ; 6CA0  거리 0700
        .dbyt $0075,$0076,$0077,$0078,$0079,$007A,$007B,$007C ; 6CB0  거리 0800
        .dbyt $007D,$007E,$007F,$0080,$0081,$0082,$0083,$0083 ; 6CC0  거리 0900
        .dbyt $0082,$0083,$0083,$0082,$0083,$0083,$0082,$0083 ; 6CD0  거리 0A00
        .dbyt $0083,$0084,$0085,$0086,$0087,$0088,$0089,$008A ; 6CE0  거리 0B00
        .dbyt $0070,$0071,$0072,$0071,$0073,$0074,$0073,$0074 ; 6CF0  거리 0C00
        .dbyt $008B,$008C,$008D,$008E,$008F,$0090,$008E,$0091 ; 6D00  거리 0D00
        .dbyt $0092,$0093,$0094,$0095,$0096,$00E8,$008E,$008E ; 6D10  거리 0E00
        .dbyt $008F,$0090,$008E,$0091,$0099,$008F,$0090,$008E ; 6D20  거리 0F00
        .dbyt $0091,$0092,$0093,$0094,$0095,$0096,$0097,$0098 ; 6D30  거리 1000
        .dbyt $00E6,$00E7,$00E7,$00E7,$00E7,$00E7,$00E7,$00E7 ; 6D40  거리 1100
        .dbyt $00E7,$00E5,$00E4,$00D1,$00CE,$00CF,$00D0,$00D1 ; 6D50  거리 1200
        .dbyt $00CE,$00CF,$00D0,$00D1,$00CE,$00CF,$00D0,$00E9 ; 6D60  거리 1300
        .dbyt $00DC,$00DD,$00C4,$00C5,$00C6,$00C7,$00C8,$00C9 ; 6D70  거리 1400
        .dbyt $00C6,$00C7,$00C8,$00C9,$00C6,$00C7,$00C8,$00C9 ; 6D80  거리 1500
        .dbyt $00C6,$00C7,$00C8,$00C9,$00C6,$00C7,$00C8,$00C9 ; 6D90  거리 1600
        .dbyt $00C6,$00C7,$00C8,$00DF,$00E0,$00E1,$00E2,$00E3 ; 6DA0  거리 1700
        .dbyt $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; 6DB0  거리 1800
        .dbyt $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; 6DC0  거리 1900

; 스테이지 7, 칩 1: 띠 번호, 거리 32픽셀마다 워드 하나; 인덱스 = 거리 / 32. 길이 $5FF픽셀
; [map_a_stage7]
        .dbyt $00EF,$00EF,$00EF,$00EF,$00EF,$00EF,$00EF,$00EF ; 6DD0  거리 0000
        .dbyt $00F0,$00EF,$00F1,$00EF,$00F2,$00EF,$00F3,$00EF ; 6DE0  거리 0100
        .dbyt $00F4,$00EF,$00F5,$00EF,$00EE,$00EF,$00F6,$00EF ; 6DF0  거리 0200
        .dbyt $00F7,$00EF,$00F8,$00EF,$00F9,$00EF,$00FA,$00EF ; 6E00  거리 0300
        .dbyt $00FB,$00EF,$00FC,$00EF,$00FD,$00EF,$00FE,$00FF ; 6E10  거리 0400
        .dbyt $00EF,$00EF,$00EF,$00EF,$00EF,$00EF,$00EF,$00EF ; 6E20  거리 0500
        .dbyt $00EF,$00EF                ; 6E30  거리 0600

; 표 $FC94의 기록 0에 쓰는 블록 번호(map_replace_blocks), 열 단위
; [blocks_replace_0]
        .dbyt $0000,$0001                ; 6E34
        .dbyt $0002,$0003                ; 6E38

; 읽는 곳을 찾지 못함: 표 $FC94 의 목록들 사이에 있는 블록 번호 5개
; [blocks_replace_unused]
        .dbyt $0004,$0005,$0006,$0007,$0008 ; 6E3C

; 표 $FC94의 기록 1에 쓰는 블록 번호(map_replace_blocks), 열 단위
; [blocks_replace_1]
        .dbyt $0099,$009B                ; 6E46

; 표 $FC94의 기록 4에 쓰는 블록 번호(map_replace_blocks), 열 단위
; [blocks_replace_4]
        .dbyt $0000,$0000                ; 6E4A

; 표 $FC94의 기록 2에 쓰는 블록 번호(map_replace_blocks), 열 단위
; [blocks_replace_2]
        .dbyt $0000,$0000                ; 6E4E

; 표 $FC94의 기록 3에 쓰는 블록 번호(map_replace_blocks), 열 단위
; [blocks_replace_3]
        .dbyt $009A,$009C                ; 6E52

; 표 $FC94의 기록 5에 쓰는 블록 번호(map_replace_blocks), 열 단위
; [blocks_replace_5]
        .dbyt $00EF,$00EC,$00EA          ; 6E56
        .dbyt $00ED,$00ED,$00EB          ; 6E5C
        .dbyt $00F0,$00F8,$00DE          ; 6E62

; 표 $FC94의 기록 7에 쓰는 블록 번호(map_replace_blocks), 열 단위
; [blocks_replace_7]
        .dbyt $01AD,$01AE                ; 6E68

; 표 $FC94의 기록 8에 쓰는 블록 번호(map_replace_blocks), 열 단위
; [blocks_replace_8]
        .dbyt $03B2,$03B1                ; 6E6C
        .dbyt $03B4,$03B3                ; 6E70

; 표 $FC94의 기록 6에 쓰는 블록 번호(map_replace_blocks), 열 단위
; [blocks_replace_6]
        .dbyt $00DF                      ; 6E74

; 쓰이지 않음, 모두 FF
; [b5_free]
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 6E76
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 6E86
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 6E96
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 6EA6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 6EB6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 6EC6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 6ED6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 6EE6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 6EF6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 6F06
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 6F16
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 6F26
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 6F36
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 6F46
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 6F56
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 6F66
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 6F76
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 6F86
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 6F96
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 6FA6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 6FB6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 6FC6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 6FD6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 6FE6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 6FF6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7006
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7016
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7026
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7036
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7046
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7056
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7066
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7076
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7086
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7096
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 70A6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 70B6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 70C6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 70D6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 70E6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 70F6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7106
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7116
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7126
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7136
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7146
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7156
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7166
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7176
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7186
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7196
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 71A6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 71B6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 71C6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 71D6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 71E6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 71F6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7206
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7216
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7226
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7236
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7246
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7256
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7266
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7276
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7286
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7296
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 72A6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 72B6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 72C6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 72D6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 72E6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 72F6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7306
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7316
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7326
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7336
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7346
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7356
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7366
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7376
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7386
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7396
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 73A6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 73B6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 73C6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 73D6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 73E6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 73F6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7406
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7416
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7426
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7436
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7446
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7456
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7466
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7476
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7486
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7496
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 74A6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 74B6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 74C6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 74D6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 74E6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 74F6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7506
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7516
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7526
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7536
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7546
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7556
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7566
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7576
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7586
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7596
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 75A6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 75B6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 75C6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 75D6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 75E6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 75F6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7606
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7616
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7626
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7636
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7646
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7656
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7666
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7676
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7686
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7696
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 76A6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 76B6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 76C6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 76D6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 76E6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 76F6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7706
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7716
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7726
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7736
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7746
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7756
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7766
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7776
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7786
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7796
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 77A6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 77B6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 77C6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 77D6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 77E6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 77F6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7806
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7816
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7826
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7836
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7846
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7856
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7866
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7876
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7886
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7896
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 78A6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 78B6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 78C6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 78D6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 78E6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 78F6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7906
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7916
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7926
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7936
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7946
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7956
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7966
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7976
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7986
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7996
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 79A6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 79B6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 79C6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 79D6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 79E6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 79F6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7A06
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7A16
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7A26
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7A36
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7A46
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7A56
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7A66
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7A76
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7A86
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7A96
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7AA6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7AB6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7AC6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7AD6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7AE6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7AF6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7B06
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7B16
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7B26
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7B36
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7B46
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7B56
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7B66
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7B76
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7B86
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7B96
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7BA6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7BB6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7BC6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7BD6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7BE6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7BF6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7C06
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7C16
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7C26
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7C36
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7C46
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7C56
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7C66
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7C76
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7C86
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7C96
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7CA6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7CB6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7CC6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7CD6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7CE6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7CF6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7D06
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7D16
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7D26
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7D36
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7D46
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7D56
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7D66
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7D76
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7D86
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7D96
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7DA6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7DB6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7DC6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7DD6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7DE6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7DF6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7E06
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7E16
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7E26
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7E36
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7E46
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7E56
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7E66
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7E76
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7E86
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7E96
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7EA6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7EB6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7EC6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7ED6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7EE6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7EF6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7F06
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7F16
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7F26
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7F36
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7F46
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7F56
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7F66
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7F76
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7F86
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7F96
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7FA6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7FB6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7FC6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7FD6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7FE6
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7FF6
