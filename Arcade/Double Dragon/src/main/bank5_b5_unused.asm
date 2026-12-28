* bank5_b5_unused - starts at $77FB

* $77FB-$7FFF is not part of the game: nothing refers to it and it is Z80 code. It is the memory of the development computer that was behind the
* program when the ROM was made: the top of a 32 KB CP/M 2.2 system (calls to $6C06 = BDOS), at the same addresses as in that computer.
* Rest of the BDOS up to $79FF, the BIOS with its jump table at $7A00, its tables and its work RAM.
* Table formats: CP/M 2.2 manual, section 6, http://www.cpm.z80.de/manuals/archive/cpm22htm/ch6.htm
b5_unused_cpm
        FCB    $FB,$7B,$9E,$DA,$06,$78,$73,$2B,$70,$2B,$71,$CD,$2D,$73,$C3,$E4 ; 77FB  end of the BDOS code
        FCB    $77,$E1,$C9,$2A,$43,$6F,$11,$20,$00,$CD,$A5,$77,$21,$21,$00,$19 ; 780B
        FCB    $71,$23,$70,$23,$77,$C9,$2A,$AF,$79,$3A,$42,$6F,$4F,$CD,$EA,$70 ; 781B
        FCB    $E5,$EB,$CD,$59,$6F,$E1,$CC,$47,$6F,$7D,$1F,$D8,$2A,$AF,$79,$4D ; 782B
        FCB    $44,$CD,$0B,$71,$22,$AF,$79,$C3,$A3,$72,$3A,$D6,$79,$21,$42,$6F ; 783B
        FCB    $BE,$C8,$77,$C3,$21,$78,$3E,$FF,$32,$DE,$79,$2A,$43,$6F,$7E,$E6 ; 784B
        FCB    $1F,$3D,$32,$D6,$79,$FE,$1E,$D2,$75,$78,$3A,$42,$6F,$32,$DF,$79 ; 785B
        FCB    $7E,$32,$E0,$79,$E6,$E0,$77,$CD,$45,$78,$3A,$41,$6F,$2A,$43,$6F ; 786B
        FCB    $B6,$77,$C9,$3E,$22,$C3,$01,$6F,$21,$00,$00,$22,$AD,$79,$22,$AF ; 787B
        FCB    $79,$AF,$32,$42,$6F,$21,$80,$00,$22,$B1,$79,$CD,$DA,$71,$C3,$21 ; 788B
        FCB    $78,$CD,$72,$71,$CD,$51,$78,$C3,$51,$74,$CD,$51,$78,$C3,$A2,$74 ; 789B
        FCB    $0E,$00,$EB,$7E,$FE,$3F,$CA,$C2,$78,$CD,$A6,$70,$7E,$FE,$3F,$C4 ; 78AB
        FCB    $72,$71,$CD,$51,$78,$0E,$0F,$CD,$18,$73,$C3,$E9,$71,$2A,$D9,$79 ; 78BB
        FCB    $22,$43,$6F,$CD,$51,$78,$CD,$2D,$73,$C3,$E9,$71,$CD,$51,$78,$CD ; 78CB
        FCB    $9C,$73,$C3,$01,$73,$CD,$51,$78,$C3,$BC,$75,$CD,$51,$78,$C3,$FE ; 78DB
        FCB    $75,$CD,$72,$71,$CD,$51,$78,$C3,$24,$75,$CD,$51,$78,$CD,$16,$74 ; 78EB
        FCB    $C3,$01,$73,$2A,$AF,$79,$C3,$29,$79,$3A,$42,$6F,$C3,$01,$6F,$EB ; 78FB
        FCB    $22,$B1,$79,$C3,$DA,$71,$2A,$BF,$79,$C3,$29,$79,$2A,$AD,$79,$C3 ; 790B
        FCB    $29,$79,$CD,$51,$78,$CD,$3B,$74,$C3,$01,$73,$2A,$BB,$79,$22,$45 ; 791B
        FCB    $6F,$C9,$3A,$D6,$79,$FE,$FF,$C2,$3B,$79,$3A,$41,$6F,$C3,$01,$6F ; 792B
        FCB    $E6,$1F,$32,$41,$6F,$C9,$CD,$51,$78,$C3,$93,$77,$CD,$51,$78,$C3 ; 793B
        FCB    $9C,$77,$CD,$51,$78,$C3,$D2,$77,$2A,$43,$6F,$7D,$2F,$5F,$7C,$2F ; 794B
        FCB    $2A,$AF,$79,$A4,$57,$7D,$A3,$5F,$2A,$AD,$79,$EB,$22,$AF,$79,$7D ; 795B
        FCB    $A3,$6F,$7C,$A2,$67,$22,$AD,$79,$C9,$3A,$DE,$79,$B7,$CA,$91,$79 ; 796B
        FCB    $2A,$43,$6F,$36,$00,$3A,$E0,$79,$B7,$CA,$91,$79,$77,$3A,$DF,$79 ; 797B
        FCB    $32,$D6,$79,$CD,$45,$78,$2A,$0F,$6F,$F9,$2A,$45,$6F,$7D,$44,$C9 ; 798B
        FCB    $CD,$51,$78,$3E,$02,$32,$D5,$79,$0E,$00,$CD,$07,$77,$CC,$03,$76 ; 799B
        FCB    $C9,$E5,$00,$00,$01,$00,$80,$00,$35,$7A,$37,$7A,$39,$7A,$02,$7C ; 79AB
        FCB    $8D,$7A,$FE,$7C,$82,$7C,$1A,$00,$03,$07,$00,$F2,$00,$3F,$00,$C0 ; 79BB
        FCB    $00,$10,$00,$02,$00,$73,$7A,$00,$FF,$00,$01,$FF,$00,$0F,$CD,$6B ; 79CB
        FCB    $00,$00,$FF,$00,$00,$00,$4C,$00,$4C,$00,$4B,$02,$48,$02,$00,$0C ; 79DB
        FCB    $00,$03,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 79EB
        FCB    $00,$00,$00,$00,$00      ; 79FB

* BIOS jump table, 17 entries of C3 lo hi (Z80 JP)
b5_unused_cpm_bios
        FCB    $C3,$9C,$7A              ; 7A00  BOOT, cold start
        FCB    $C3,$F1,$7A              ; 7A03  WBOOT, warm start
        FCB    $C3,$5C,$7B              ; 7A06  CONST, key pressed
        FCB    $C3,$61,$7B              ; 7A09  CONIN, read a key
        FCB    $C3,$72,$7B              ; 7A0C  CONOUT, print a character
        FCB    $C3,$7E,$7B              ; 7A0F  LIST, printer
        FCB    $C3,$8E,$7B              ; 7A12  PUNCH
        FCB    $C3,$9A,$7B              ; 7A15  READER
        FCB    $C3,$A5,$7B              ; 7A18  HOME, track 0
        FCB    $C3,$AE,$7B              ; 7A1B  SELDSK, choose the drive
        FCB    $C3,$CA,$7B              ; 7A1E  SETTRK
        FCB    $C3,$D2,$7B              ; 7A21  SETSEC
        FCB    $C3,$E0,$7B              ; 7A24  SETDMA
        FCB    $C3,$EC,$7B              ; 7A27  READ
        FCB    $C3,$F2,$7B              ; 7A2A  WRITE
        FCB    $C3,$8A,$7B              ; 7A2D  LISTST, printer ready
        FCB    $C3,$DA,$7B              ; 7A30  SECTRAN, sector number translation

* Disk parameter headers of 4 drives, 16 bytes each, words low byte first: sector table $7A73, 3 work words, directory buffer $7C02, parameters $7A8D, ...
        FCB    $73,$7A,$11,$00,$16,$00,$3C,$02,$02,$7C,$8D,$7A,$FE,$7C,$82,$7C ; 7A33  drive A
        FCB    $73,$7A,$00,$00,$00,$00,$00,$00,$02,$7C,$8D,$7A,$0E,$7D,$A1,$7C ; 7A43  drive B
        FCB    $73,$7A,$00,$00,$00,$00,$00,$00,$02,$7C,$8D,$7A,$1E,$7D,$C0,$7C ; 7A53  drive C
        FCB    $73,$7A,$00,$00,$00,$00,$00,$00,$02,$7C,$8D,$7A,$2E,$7D,$DF,$7C ; 7A63  drive D

* Order of the 26 sectors of a track, every sixth one (standard 8 inch disk)
        FCB    $01,$07,$0D,$13,$19,$05,$0B,$11,$17,$03,$09,$0F,$15 ; 7A73
        FCB    $02,$08,$0E,$14,$1A,$06,$0C,$12,$18,$04,$0A,$10,$16 ; 7A80

* Disk parameters: 26 sectors per track, blocks of 1 KB, 243 blocks, 64 directory entries, 2 system tracks
        FCB    $1A,$00,$03,$07,$00,$F2,$00,$3F,$00,$C0,$00,$10,$00,$02,$00 ; 7A8D
        FCB    $AF,$32,$04,$00,$21,$B1,$7A,$7E,$B7,$CA,$3A,$7B,$E5,$4F,$CD,$72 ; 7A9C  code of BOOT: prints the texts below, then starts the system
        FCB    $7B,$E1,$23,$18,$F2      ; 7AAC
        FCB    $53,$59,$53,$2D,$38,$30,$20,$53,$79,$73,$74,$65,$6D,$20,$73,$74,$61,$72,$74,$65,$72,$20,$43,$50,$2F,$4D,$20,$56,$65,$72,$73,$69,$6F,$6E,$20,$32,$2E,$32 ; 7AB1  "SYS-80 System starter CP/M Version 2.2"
        FCB    $0D,$0A,$00              ; 7AD7
        FCC    /RDBIOS VERSION 00.00/   ; 7ADA
        FCB    $0D,$0A,$00,$31,$80,$00,$0E,$00,$CD,$AE,$7B,$CD,$A5,$7B,$06,$2C ; 7AEE  rest of the BIOS code, from $7AF1 on WBOOT
        FCB    $0E,$00,$16,$02,$21,$00,$64,$C5,$D5,$E5,$4A,$CD,$D2,$7B,$C1,$C5 ; 7AFE
        FCB    $CD,$E0,$7B,$CD,$EC,$7B,$FE,$00,$C2,$F1,$7A,$E1,$11,$80,$00,$19 ; 7B0E
        FCB    $D1,$C1,$05,$CA,$3A,$7B,$14,$7A,$FE,$1B,$DA,$05,$7B,$16,$01,$0C ; 7B1E
        FCB    $C5,$D5,$E5,$CD,$CA,$7B,$E1,$D1,$C1,$C3,$05,$7B,$3E,$C3,$32,$00 ; 7B2E
        FCB    $00,$21,$03,$7A,$22,$01,$00,$32,$05,$00,$21,$06,$6C,$22,$06,$00 ; 7B3E
        FCB    $01,$80,$00,$CD,$E0,$7B,$FB,$3A,$04,$00,$4F,$C3,$00,$64,$CD,$06 ; 7B4E
        FCB    $F8,$A7,$C9,$CD,$5C,$7B,$CA,$61,$7B,$CD,$03,$F8,$E6,$7F,$FE,$7F ; 7B5E
        FCB    $C0,$3E,$08,$C9,$CD,$0C,$F8,$A7,$CA,$72,$7B,$79,$CD,$09,$F8,$C9 ; 7B6E
        FCB    $CD,$8A,$7B,$A7,$CA,$7E,$7B,$79,$CD,$1B,$F8,$C9,$CD,$1E,$F8,$C9 ; 7B7E
        FCB    $CD,$18,$F8,$A7,$CA,$8E,$7B,$79,$CD,$15,$F8,$C9,$CD,$12,$F8,$A7 ; 7B8E
        FCB    $CA,$9A,$7B,$CD,$0F,$F8,$C9,$0E,$00,$32,$FB,$7B,$CD,$39,$F8,$C9 ; 7B9E
        FCB    $21,$00,$00,$79,$32,$01,$7C,$FE,$01,$D0,$CD,$33,$F8,$3A,$01,$7C ; 7BAE
        FCB    $6F,$26,$00,$29,$29,$29,$29,$11,$33,$7A,$19,$C9,$79,$32,$FB,$7B ; 7BBE
        FCB    $CD,$3C,$F8,$C9,$79,$32,$FD,$7B,$CD,$3F,$F8,$C9,$EB,$09,$6E,$26 ; 7BCE
        FCB    $00,$C9,$D5,$69,$60,$22,$FF,$7B,$EB,$CD,$4B,$F8,$D1,$C9,$CD,$45 ; 7BDE
        FCB    $F8,$E6,$98,$C9,$CD,$48,$F8,$E6,$98,$C9,$3E,$01,$C9,$18,$3E,$0E ; 7BEE
        FCB    $06,$80,$00,$00          ; 7BFE

* Directory buffer with 4 entries of the disk: user number, name and type, then extent, 2 bytes, number of records, then the block numbers
b5_unused_cpm_dir
        FCB    $00                      ; 7C02
        FCC    /SYSTEM  COM/            ; 7C03
        FCB    $00,$00,$00,$4C          ; 7C0E
        FCB    $40,$41,$42,$43,$44,$45,$46,$47,$48,$49,$00,$00,$00,$00,$00,$00 ; 7C12
        FCB    $00                      ; 7C22
        FCC    /WBOOT   COM/            ; 7C23
        FCB    $00,$00,$00,$44          ; 7C2E
        FCB    $4A,$4B,$4C,$4D,$4E,$4F,$50,$51,$52,$00,$00,$00,$00,$00,$00,$00 ; 7C32
        FCB    $00                      ; 7C42
        FCC    /INIT    COM/            ; 7C43
        FCB    $00,$00,$00,$0D          ; 7C4E
        FCB    $53,$54,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 7C52
        FCB    $00                      ; 7C62
        FCC    /ZSID    COM/            ; 7C63
        FCB    $00,$00,$00,$50          ; 7C6E
        FCB    $55,$56,$57,$58,$59,$5A,$5B,$5C,$5D,$5E,$00,$00,$00,$00,$00,$00 ; 7C72
        FCB    $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$F8,$00,$00,$00 ; 7C82  block map of drive A; the maps of B, C and D and the directory checksums follow. Behind them memory that was never written
        FILL   $00,108                  ; 7C92
        FCB    $44,$D1,$A0,$78,$49,$80,$80,$80,$80,$80,$80,$80,$80,$80,$80,$80 ; 7CFE
        FILL   $00,130                  ; 7D0E
        FCB    $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7D90
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$40 ; 7DA0
        FCB    $2D,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7DB0
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 7DC0
        FCB    $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7DD0
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 7DE0
        FCB    $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7DF0
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 7E00
        FCB    $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7E10
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$40 ; 7E20
        FCB    $7D,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7E30
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 7E40
        FCB    $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7E50
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 7E60
        FCB    $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7E70
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 7E80
        FCB    $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7E90
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$40 ; 7EA0
        FCB    $2D,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7EB0
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 7EC0
        FCB    $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7ED0
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 7EE0
        FCB    $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7EF0
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 7F00
        FCB    $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7F10
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$40 ; 7F20
        FCB    $2D,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7F30
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 7F40
        FCB    $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7F50
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 7F60
        FCB    $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7F70
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 7F80
        FCB    $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7F90
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$40 ; 7FA0
        FCB    $2D,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7FB0
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 7FC0
        FCB    $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7FD0
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 7FE0
        FCB    $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7FF0
