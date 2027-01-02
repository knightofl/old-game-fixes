; 아케이드 ROM의 뱅크 1. 게임은 여기의 표와 자료를 예전 주소 그대로 $6000의 창에서 읽는다. 워드는 상위 바이트가 먼저(.dbyt).
; 사이에 있는 6809 코드는 실행되지 않는다(주소를 지키려고 남겨 두었다. 표의 끝 뒤를 읽는 루틴도 있다). [이름] = ram.inc 에 주소가 있는 이름

        .segment "ARC1"

; bank1 - 시작 주소 $6000, 뱅크 1
; 맵 띠: 스크롤 스테이지 맵의 재료(띠 하나 = 32픽셀 폭, 블록 8개).

; 맵 띠 000-0FF: 스크롤 방향을 가로지르는 블록 번호 8개, 타일 주소가 커지는 순서. 띠 하나 = 스테이지 맵의 32 픽셀.
; C3A4, C472 에서 읽음. 200 이후의 띠는 뱅크 2에 있게 되지만(C344-C389) 쓰는 맵이 없다.
; [map_strips]
        .dbyt $0000,$0000,$0000,$0000,$0000,$000F,$000F,$000F ; 6000  띠 00
        .dbyt $0000,$0019,$001B,$001D,$0001,$0005,$0009,$000D ; 6010  띠 01
        .dbyt $0000,$001A,$001C,$00E0,$0002,$0006,$000A,$000E ; 6020  띠 02
        .dbyt $0000,$0000,$00E1,$00E6,$0003,$0007,$000B,$000F ; 6030  띠 03
        .dbyt $0000,$0000,$00E1,$00E6,$0004,$0008,$000C,$000F ; 6040  띠 04
        .dbyt $0000,$0000,$00E2,$00E7,$0010,$0011,$0013,$0016 ; 6050  띠 05
        .dbyt $0000,$0000,$00E3,$00E8,$0004,$0012,$0014,$0017 ; 6060  띠 06
        .dbyt $0000,$0000,$00E4,$00E9,$0003,$0007,$0015,$0018 ; 6070  띠 07
        .dbyt $0000,$0000,$00E1,$00E6,$0004,$0008,$002B,$002C ; 6080  띠 08
        .dbyt $0000,$0000,$00E2,$00E7,$0010,$0029,$002A,$002D ; 6090  띠 09
        .dbyt $0000,$0000,$00E3,$00E8,$0004,$0008,$0015,$0018 ; 60A0  띠 0A
        .dbyt $0000,$0000,$00E4,$00E9,$0003,$0011,$0013,$0016 ; 60B0  띠 0B
        .dbyt $0000,$0000,$00E1,$00E5,$0004,$0012,$0014,$0017 ; 60C0  띠 0C
        .dbyt $0000,$0000,$00CF,$00D0,$002E,$002F,$0030,$000F ; 60D0  띠 0D
        .dbyt $0000,$0000,$0000,$0036,$0031,$0032,$0028,$000F ; 60E0  띠 0E
        .dbyt $0000,$0000,$0000,$0036,$0033,$0034,$0028,$000F ; 60F0  띠 0F
        .dbyt $0000,$0000,$0000,$0036,$0033,$0034,$0028,$000F ; 6100  띠 10
        .dbyt $0000,$0000,$0000,$0036,$003E,$003F,$0028,$000F ; 6110  띠 11
        .dbyt $0000,$0000,$0000,$0036,$003C,$003D,$0009,$000F ; 6120  띠 12
        .dbyt $0000,$0000,$0047,$003A,$003B,$0006,$000A,$000E ; 6130  띠 13
        .dbyt $0000,$0000,$0048,$0039,$0004,$0008,$002B,$002C ; 6140  띠 14
        .dbyt $0000,$0049,$0001,$0040,$0010,$0029,$002A,$002D ; 6150  띠 15
        .dbyt $00AC,$00AD,$0010,$0029,$0041,$0043,$0045,$000F ; 6160  띠 16
        .dbyt $00A5,$00A9,$0004,$0008,$0042,$0044,$000B,$000F ; 6170  띠 17
        .dbyt $00A6,$00AA,$0003,$004A,$004D,$004C,$0009,$000D ; 6180  띠 18
        .dbyt $00A7,$00AB,$0004,$004B,$0003,$0006,$000A,$000E ; 6190  띠 19
        .dbyt $00A4,$00A8,$0010,$004E,$004F,$0050,$000B,$000F ; 61A0  띠 1A
        .dbyt $00A5,$00A9,$0004,$0008,$0051,$0052,$009F,$000F ; 61B0  띠 1B
        .dbyt $00A6,$00AA,$0053,$0054,$0055,$0028,$0057,$0059 ; 61C0  띠 1C
        .dbyt $00AE,$00AF,$0004,$0008,$0056,$005E,$0058,$005A ; 61D0  띠 1D
        .dbyt $0000,$00D1,$0010,$0061,$0065,$005F,$0060,$005B ; 61E0  띠 1E
        .dbyt $0000,$0064,$0063,$0062,$0010,$0006,$005D,$005C ; 61F0  띠 1F
        .dbyt $0070,$006F,$006E,$006D,$0004,$0008,$0073,$0076 ; 6200  띠 20
        .dbyt $0069,$006C,$006B,$006A,$0010,$0029,$0075,$0077 ; 6210  띠 21
        .dbyt $0069,$0068,$0067,$0066,$0004,$0008,$0074,$0078 ; 6220  띠 22
        .dbyt $0069,$006C,$006B,$006A,$0003,$0011,$0071,$0079 ; 6230  띠 23
        .dbyt $0069,$0068,$0067,$0066,$0004,$0012,$0072,$007A ; 6240  띠 24
        .dbyt $0069,$0068,$0067,$0066,$0004,$0012,$0092,$0098 ; 6250  띠 25
        .dbyt $0069,$006C,$006B,$006A,$0003,$0029,$0093,$0095 ; 6260  띠 26
        .dbyt $0069,$0068,$0067,$0091,$0087,$0088,$0094,$0096 ; 6270  띠 27
        .dbyt $0069,$008E,$008C,$00DD,$0086,$0085,$0084,$0097 ; 6280  띠 28
        .dbyt $0090,$008D,$00BF,$00DB,$00DC,$0082,$0080,$0081 ; 6290  띠 29
        .dbyt $008F,$007E,$00BC,$00BD,$00BE,$007D,$007B,$007C ; 62A0  띠 2A
        .dbyt $0004,$0004,$0004,$0004,$0004,$0004,$0004,$0004 ; 62B0  띠 2B
        .dbyt $0066,$0066,$0066,$0066,$0066,$0066,$0066,$0066 ; 62C0  띠 2C
        .dbyt $008F,$007E,$007F,$007B,$00F1,$00ED,$00F2,$00F3 ; 62D0  띠 2D
        .dbyt $008F,$007E,$007F,$007B,$00F1,$00ED,$00F4,$00F5 ; 62E0  띠 2E
        .dbyt $008F,$007E,$007F,$007B,$00FA,$00EE,$00F6,$00F3 ; 62F0  띠 2F
        .dbyt $008F,$007E,$007F,$007B,$00FB,$00FC,$00F7,$00F9 ; 6300  띠 30
        .dbyt $0069,$006C,$006B,$006A,$0010,$0011,$0075,$0077 ; 6310  띠 31
        .dbyt $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; 6320  띠 32
        .dbyt $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; 6330  띠 33
        .dbyt $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; 6340  띠 34
        .dbyt $0134,$0135,$0115,$0115,$0115,$0115,$0133,$0134 ; 6350  띠 35
        .dbyt $010F,$010E,$013A,$0114,$0114,$0114,$0132,$010B ; 6360  띠 36
        .dbyt $0100,$0109,$0108,$0131,$0130,$012D,$0109,$0108 ; 6370  띠 37
        .dbyt $010C,$010B,$012E,$013B,$0110,$012C,$010D,$010C ; 6380  띠 38
        .dbyt $0109,$0108,$0127,$0119,$0119,$012A,$0129,$0109 ; 6390  띠 39
        .dbyt $010F,$010E,$011B,$0119,$0119,$0119,$0128,$010B ; 63A0  띠 3A
        .dbyt $0102,$0109,$0139,$0136,$0136,$0137,$0138,$0108 ; 63B0  띠 3B
        .dbyt $0103,$0102,$0126,$0119,$0119,$012B,$010F,$010E ; 63C0  띠 3C
        .dbyt $0106,$0105,$011C,$0119,$0119,$0113,$010A,$0101 ; 63D0  띠 3D
        .dbyt $010D,$010C,$011B,$0118,$0118,$0116,$010E,$010B ; 63E0  띠 3E
        .dbyt $010A,$0109,$0110,$0117,$0117,$0117,$0109,$0108 ; 63F0  띠 3F
        .dbyt $010C,$010B,$011D,$0119,$0119,$0113,$0100,$0103 ; 6400  띠 40
        .dbyt $0109,$0110,$0119,$0119,$0119,$0125,$010C,$010B ; 6410  띠 41
        .dbyt $010D,$0122,$0119,$0119,$0113,$0100,$0109,$0108 ; 6420  띠 42
        .dbyt $010A,$0121,$0119,$0119,$0112,$010E,$0106,$0105 ; 6430  띠 43
        .dbyt $011E,$0120,$011F,$0119,$0119,$0124,$0123,$0101 ; 6440  띠 44
        .dbyt $010F,$010E,$011C,$0119,$0119,$0113,$010A,$0101 ; 6450  띠 45
        .dbyt $010D,$010C,$011B,$0118,$0118,$0116,$010E,$010B ; 6460  띠 46
        .dbyt $010A,$0109,$0108,$0117,$0117,$0117,$0109,$0108 ; 6470  띠 47
        .dbyt $0143,$0142,$0141,$0140,$013F,$013E,$013D,$013C ; 6480  띠 48
        .dbyt $014B,$014A,$0149,$0148,$0147,$0146,$0145,$0144 ; 6490  띠 49
        .dbyt $0186,$0185,$0184,$0183,$014F,$014E,$014D,$014C ; 64A0  띠 4A
        .dbyt $018E,$018D,$018C,$018B,$018A,$0189,$0188,$0187 ; 64B0  띠 4B
        .dbyt $0196,$0195,$0194,$0193,$0192,$0191,$0190,$018F ; 64C0  띠 4C
        .dbyt $0197,$0197,$0197,$0197,$019A,$019A,$019A,$019A ; 64D0  띠 4D
        .dbyt $0197,$0197,$0197,$0198,$0199,$019A,$019A,$019A ; 64E0  띠 4E
        .dbyt $0197,$0197,$019B,$019C,$019D,$019A,$019A,$019A ; 64F0  띠 4F
        .dbyt $0197,$00CB,$00CC,$00CD,$00CE,$019A,$019A,$019A ; 6500  띠 50
        .dbyt $0197,$00C0,$00C1,$00C2,$00C3,$019A,$019A,$019A ; 6510  띠 51
        .dbyt $0197,$00C4,$00C5,$00C6,$00C7,$019A,$019A,$019A ; 6520  띠 52
        .dbyt $0197,$0197,$00C8,$00C9,$00CA,$019A,$019A,$019A ; 6530  띠 53
        .dbyt $0197,$0197,$019E,$019F,$01A0,$019A,$019A,$019A ; 6540  띠 54
        .dbyt $0197,$0197,$0197,$01A1,$01A2,$019A,$019A,$019A ; 6550  띠 55
        .dbyt $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; 6560  띠 56
        .dbyt $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; 6570  띠 57
        .dbyt $00FF,$00FE,$00FF,$00FD,$00DA,$00D9,$00D8,$00FF ; 6580  띠 58
        .dbyt $00D9,$00D8,$00FD,$00DA,$00FF,$00FE,$00D9,$00DA ; 6590  띠 59
        .dbyt $00FD,$00DA,$00D9,$00D8,$00FF,$00FE,$00D9,$00D8 ; 65A0  띠 5A
        .dbyt $01BC,$01BD,$01BE,$01BE,$01C4,$01C5,$01C6,$01C7 ; 65B0  띠 5B
        .dbyt $01C0,$01C1,$01C2,$01C2,$01C3,$01C8,$01C9,$01CA ; 65C0  띠 5C
        .dbyt $01BC,$01BD,$01BE,$01BE,$01BF,$01C5,$01C6,$01C7 ; 65D0  띠 5D
        .dbyt $01F4,$01F5,$01CF,$01D3,$01CB,$01C5,$01C6,$01C7 ; 65E0  띠 5E
        .dbyt $0000,$0000,$01D0,$01D4,$01CC,$01C8,$01C9,$01CA ; 65F0  띠 5F
        .dbyt $0000,$0000,$01D1,$01D5,$01CD,$01C5,$01C6,$01C7 ; 6600  띠 60
        .dbyt $0000,$0000,$0177,$01D6,$01CE,$01C5,$01C6,$01C7 ; 6610  띠 61
        .dbyt $0000,$0000,$0000,$0000,$01D2,$01D7,$01D8,$01D9 ; 6620  띠 62
        .dbyt $0000,$0000,$0000,$0000,$0000,$01DA,$01E0,$01DC ; 6630  띠 63
        .dbyt $0000,$0000,$0000,$0000,$0000,$01DA,$01DF,$01DC ; 6640  띠 64
        .dbyt $0000,$0000,$0000,$01E2,$01E3,$01E4,$01DD,$01DC ; 6650  띠 65
        .dbyt $0000,$0000,$0000,$01E5,$01E6,$01E7,$01DE,$01DC ; 6660  띠 66
        .dbyt $0000,$0000,$0000,$01E8,$01E9,$01EA,$01DF,$01DC ; 6670  띠 67
        .dbyt $0000,$0000,$0000,$01E5,$01E6,$01E7,$01DD,$01DC ; 6680  띠 68
        .dbyt $0000,$0000,$0000,$01EB,$01EC,$01ED,$01DE,$01DC ; 6690  띠 69
        .dbyt $0000,$0000,$0000,$0000,$01CF,$01F2,$01EE,$01DC ; 66A0  띠 6A
        .dbyt $0000,$0000,$0000,$0000,$01D0,$01D4,$01EF,$01DC ; 66B0  띠 6B
        .dbyt $0000,$0000,$0000,$0000,$01D1,$01D5,$01F0,$01DC ; 66C0  띠 6C
        .dbyt $0000,$0000,$0000,$0000,$0177,$01F3,$01F1,$01DC ; 66D0  띠 6D
        .dbyt $0000,$0000,$0000,$0000,$0000,$01DA,$01EF,$01DC ; 66E0  띠 6E
        .dbyt $0000,$0000,$0000,$0000,$01FA,$01FE,$01FF,$01DC ; 66F0  띠 6F
        .dbyt $0000,$0000,$0000,$0000,$01F6,$01F7,$01FC,$01FD ; 6700  띠 70
        .dbyt $0000,$0000,$0000,$0000,$01F6,$01F7,$01F8,$01F9 ; 6710  띠 71
        .dbyt $0000,$0000,$0000,$0000,$01F6,$01FB,$01FC,$01FD ; 6720  띠 72
        .dbyt $0000,$0000,$0000,$0000,$01F6,$01F7,$01FC,$01FD ; 6730  띠 73
        .dbyt $0000,$0000,$0000,$0000,$01F6,$01FB,$01F8,$01F9 ; 6740  띠 74
        .dbyt $0000,$0000,$0000,$0000,$0274,$01F7,$01FC,$01FD ; 6750  띠 75
        .dbyt $0000,$0000,$0000,$0000,$0273,$0000,$01F6,$01F9 ; 6760  띠 76
        .dbyt $0000,$0000,$026B,$026C,$026D,$026E,$0272,$01F9 ; 6770  띠 77
        .dbyt $0000,$0000,$0261,$0268,$0269,$026A,$0271,$01F9 ; 6780  띠 78
        .dbyt $0000,$0000,$025C,$025D,$0289,$0266,$0270,$01F9 ; 6790  띠 79
        .dbyt $0000,$0000,$0261,$0262,$0263,$0264,$026F,$01F9 ; 67A0  띠 7A
        .dbyt $0000,$0000,$025A,$025E,$025F,$0265,$0270,$01F9 ; 67B0  띠 7B
        .dbyt $0000,$0000,$025A,$025B,$025C,$025D,$01F6,$01F9 ; 67C0  띠 7C
        .dbyt $0275,$0276,$0276,$0277,$0278,$027C,$01F6,$01F9 ; 67D0  띠 7D
        .dbyt $0275,$0276,$0279,$027A,$027B,$027D,$0272,$01F9 ; 67E0  띠 7E
        .dbyt $0275,$0276,$027E,$027D,$027F,$026A,$0271,$01F9 ; 67F0  띠 7F
        .dbyt $0284,$025A,$0280,$026A,$0281,$0282,$0283,$01F9 ; 6800  띠 80
        .dbyt $0275,$0276,$0285,$0286,$0287,$0290,$0292,$01F9 ; 6810  띠 81
        .dbyt $0284,$025A,$0289,$028A,$0289,$028A,$01F6,$01F9 ; 6820  띠 82
        .dbyt $0275,$0276,$0289,$028A,$0289,$028A,$01F6,$01F9 ; 6830  띠 83
        .dbyt $0275,$0276,$0289,$028B,$028C,$028B,$0293,$01F9 ; 6840  띠 84
        .dbyt $0284,$025A,$028D,$028E,$028F,$0291,$0271,$01F9 ; 6850  띠 85
        .dbyt $0275,$0276,$0295,$0294,$0287,$0286,$0292,$01F9 ; 6860  띠 86
        .dbyt $0275,$0276,$0000,$0000,$0289,$028B,$0293,$01F9 ; 6870  띠 87
        .dbyt $0284,$025A,$0000,$0000,$028D,$0291,$0271,$01F9 ; 6880  띠 88
        .dbyt $0275,$025A,$0000,$0000,$0295,$0294,$0292,$01F9 ; 6890  띠 89
        .dbyt $0000,$0000,$0000,$0000,$01FA,$0297,$0296,$01F9 ; 68A0  띠 8A
        .dbyt $02B9,$02B9,$02BA,$02BB,$02BC,$01FB,$01F8,$01F9 ; 68B0  띠 8B
        .dbyt $02B4,$02B5,$02B6,$02B7,$02B8,$01F7,$01FC,$01FD ; 68C0  띠 8C
        .dbyt $02AD,$02AE,$02AF,$02B0,$02B1,$02B2,$02B3,$01F9 ; 68D0  띠 8D
        .dbyt $029F,$02A0,$02A1,$02A2,$02A3,$02A4,$02A5,$01F9 ; 68E0  띠 8E
        .dbyt $02A6,$02A7,$02A8,$02A2,$02A3,$02AB,$02AC,$01F9 ; 68F0  띠 8F
        .dbyt $02A6,$02A7,$02A8,$02A2,$02A3,$02A9,$02AA,$01F9 ; 6900  띠 90
        .dbyt $0298,$0299,$029A,$029B,$029C,$029D,$029E,$01F9 ; 6910  띠 91
        .dbyt $02AD,$02AE,$02AF,$02BD,$02A3,$02A4,$02A5,$01F9 ; 6920  띠 92
        .dbyt $029F,$02A0,$02A1,$02A4,$02BE,$02BF,$02A5,$01F9 ; 6930  띠 93
        .dbyt $02A3,$02AD,$02AE,$02AF,$02C0,$02C1,$02A5,$01F9 ; 6940  띠 94
        .dbyt $02AD,$02AD,$02AE,$02AF,$02C2,$02C1,$02A5,$01F9 ; 6950  띠 95
        .dbyt $02A3,$02AD,$02AE,$02AF,$02C3,$02C1,$02A5,$01F9 ; 6960  띠 96
        .dbyt $02A4,$02A4,$02A4,$02A4,$02A4,$02A4,$02A5,$01F9 ; 6970  띠 97
        .dbyt $02A4,$02A4,$02A4,$02A4,$02A4,$02A4,$02A5,$01F9 ; 6980  띠 98
        .dbyt $02AD,$02AE,$02AF,$02A2,$02A3,$02A4,$02A5,$01F9 ; 6990  띠 99
        .dbyt $0316,$03A6,$039E,$039E,$039E,$039E,$03A2,$0312 ; 69A0  띠 9A
        .dbyt $0316,$03A7,$03A5,$039F,$039F,$03A0,$03A1,$0316 ; 69B0  띠 9B
        .dbyt $03AD,$03AC,$03AB,$03AA,$03A4,$03A3,$03B0,$03AF ; 69C0  띠 9C
        .dbyt $03AC,$038E,$03A9,$03A8,$030A,$0310,$0317,$0379 ; 69D0  띠 9D
        .dbyt $038D,$0398,$0397,$0396,$030A,$0311,$0312,$030E ; 69E0  띠 9E
        .dbyt $0317,$0316,$0306,$030A,$030A,$0393,$0394,$0395 ; 69F0  띠 9F
        .dbyt $039D,$039C,$039B,$038F,$038F,$0390,$038C,$0391 ; 6A00  띠 A0
        .dbyt $0392,$039A,$0399,$030A,$030A,$030F,$0312,$030E ; 6A10  띠 A1
        .dbyt $0301,$0303,$0308,$0309,$030A,$0311,$0312,$0313 ; 6A20  띠 A2
        .dbyt $0300,$0302,$0306,$030A,$030A,$0310,$0317,$0316 ; 6A30  띠 A3
        .dbyt $0301,$0303,$0305,$030A,$030A,$030F,$0314,$0315 ; 6A40  띠 A4
        .dbyt $0300,$0302,$0304,$0307,$030B,$030C,$030D,$030E ; 6A50  띠 A5
        .dbyt $0327,$032B,$032F,$032E,$0320,$031F,$031E,$031D ; 6A60  띠 A6
        .dbyt $0331,$0330,$032D,$0378,$0326,$0324,$0325,$0310 ; 6A70  띠 A7
        .dbyt $032A,$0328,$0329,$0328,$0321,$0322,$0323,$030F ; 6A80  띠 A8
        .dbyt $0301,$0303,$0313,$0326,$0305,$030A,$030B,$030C ; 6A90  띠 A9
        .dbyt $0300,$036D,$0317,$0316,$0372,$0373,$036F,$036E ; 6AA0  띠 AA
        .dbyt $0368,$0369,$0369,$0371,$036A,$0331,$036B,$036C ; 6AB0  띠 AB
        .dbyt $0306,$030A,$030A,$030F,$0314,$036A,$0319,$0326 ; 6AC0  띠 AC
        .dbyt $0305,$030A,$030A,$030C,$0370,$030E,$0317,$0316 ; 6AD0  띠 AD
        .dbyt $037D,$037C,$030F,$0313,$0312,$037A,$0375,$0374 ; 6AE0  띠 AE
        .dbyt $037E,$0384,$030C,$0317,$0316,$0377,$0378,$0379 ; 6AF0  띠 AF
        .dbyt $037A,$0383,$0382,$0376,$037B,$0375,$0375,$0374 ; 6B00  띠 B0
        .dbyt $037F,$037F,$0381,$0380,$030F,$0379,$0314,$0315 ; 6B10  띠 B1
        .dbyt $0301,$0303,$0308,$0309,$0311,$0312,$0313,$030E ; 6B20  띠 B2
        .dbyt $0300,$0302,$0306,$030A,$0310,$0317,$031B,$031A ; 6B30  띠 B3
        .dbyt $0301,$0303,$0305,$030A,$030F,$0319,$0317,$0316 ; 6B40  띠 B4
        .dbyt $0300,$0302,$0304,$030A,$0311,$0318,$031C,$030E ; 6B50  띠 B5
        .dbyt $038B,$038E,$0308,$0309,$0386,$038D,$038C,$038A ; 6B60  띠 B6
        .dbyt $0300,$0302,$0389,$0388,$0387,$030D,$030E,$0317 ; 6B70  띠 B7
        .dbyt $0327,$0314,$032A,$0331,$0385,$0329,$032A,$0326 ; 6B80  띠 B8
        .dbyt $0328,$032A,$030E,$0317,$0316,$0317,$0314,$032A ; 6B90  띠 B9
        .dbyt $0329,$0355,$0329,$0355,$0329,$0355,$0329,$0355 ; 6BA0  띠 BA
        .dbyt $0361,$0367,$034E,$0354,$0353,$0350,$0366,$0364 ; 6BB0  띠 BB
        .dbyt $0360,$035C,$034D,$0352,$0351,$034F,$0362,$0365 ; 6BC0  띠 BC
        .dbyt $035E,$035D,$034C,$034A,$0349,$034B,$035F,$0363 ; 6BD0  띠 BD
        .dbyt $0358,$0357,$0346,$0344,$0343,$0345,$035B,$0359 ; 6BE0  띠 BE
        .dbyt $033A,$0348,$0342,$0340,$033F,$0341,$035A,$0338 ; 6BF0  띠 BF
        .dbyt $0339,$0356,$033E,$033B,$033C,$033D,$0347,$0337 ; 6C00  띠 C0
        .dbyt $0332,$0332,$0336,$0335,$0334,$0333,$0332,$0332 ; 6C10  띠 C1
        .dbyt $02C4,$02C5,$02C6,$0000,$0000,$02C7,$02C8,$02D8 ; 6C20  띠 C2
        .dbyt $02C9,$02CA,$02CB,$0000,$0000,$02CC,$02CD,$02D8 ; 6C30  띠 C3
        .dbyt $02CE,$02CF,$02D0,$0000,$0000,$02D1,$02D2,$02D9 ; 6C40  띠 C4
        .dbyt $02D3,$02D4,$02D5,$0000,$0000,$02D6,$02D7,$02D8 ; 6C50  띠 C5
        .dbyt $02DA,$02DB,$02DC,$0000,$0000,$02C7,$02C8,$02D8 ; 6C60  띠 C6
        .dbyt $02DD,$02DE,$02DF,$0000,$0000,$02CC,$02CD,$02D8 ; 6C70  띠 C7
        .dbyt $02E0,$02E1,$02E2,$0000,$0000,$02D1,$02D2,$02D9 ; 6C80  띠 C8
        .dbyt $02E3,$02E4,$0000,$0000,$0000,$02D6,$02D7,$02D8 ; 6C90  띠 C9
        .dbyt $02E5,$02DB,$02DC,$0000,$0000,$02ED,$02EE,$02EF ; 6CA0  띠 CA
        .dbyt $02E6,$02E7,$02E8,$02E9,$02E9,$02F0,$02F1,$02F2 ; 6CB0  띠 CB
        .dbyt $02EA,$02EA,$02EB,$02EB,$02EB,$02EA,$02EA,$02EA ; 6CC0  띠 CC
        .dbyt $02EC,$02EC,$02EC,$02EC,$02EC,$02EC,$02EC,$02EC ; 6CD0  띠 CD
        .dbyt $0000,$0000,$0000,$0000,$0000,$02C7,$02C8,$02D8 ; 6CE0  띠 CE
        .dbyt $0000,$0000,$0000,$0000,$0000,$02CC,$02CD,$02D8 ; 6CF0  띠 CF
        .dbyt $0000,$0000,$0000,$0000,$0000,$02D1,$02D2,$02D9 ; 6D00  띠 D0
        .dbyt $0000,$0000,$0000,$0000,$0000,$02D6,$02D7,$02D8 ; 6D10  띠 D1
        .dbyt $0000,$0000,$01A3,$01A4,$01C4,$01C5,$01C6,$01C7 ; 6D20  띠 D2
        .dbyt $0000,$0000,$01A5,$01A6,$01C3,$01C8,$01C9,$01CA ; 6D30  띠 D3
        .dbyt $0000,$0000,$01A3,$01A4,$01BF,$01C5,$01C6,$01C7 ; 6D40  띠 D4
        .dbyt $0000,$0000,$01A7,$01A8,$01C3,$01C5,$01C6,$01C7 ; 6D50  띠 D5
        .dbyt $01A9,$01AA,$01AB,$01AB,$01AC,$01AD,$01AE,$014D ; 6D60  띠 D6
        .dbyt $03B6,$03B7,$03B8,$03B9,$03BA,$03BB,$03B6,$03B7 ; 6D70  띠 D7
        .dbyt $03BC,$03BD,$03BE,$03BF,$03C0,$03C1,$03BC,$03BD ; 6D80  띠 D8
        .dbyt $03C2,$03C3,$03BE,$03BF,$03C0,$03C1,$03C2,$03C3 ; 6D90  띠 D9
        .dbyt $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; 6DA0  띠 DA
        .dbyt $0000,$0000,$01CF,$01D3,$01CB,$01C5,$01C6,$01C7 ; 6DB0  띠 DB
        .dbyt $02C4,$02C5,$02C6,$0000,$013F,$0149,$02C8,$02D8 ; 6DC0  띠 DC
        .dbyt $02C9,$02CA,$02CB,$0000,$0000,$02CC,$02CD,$02D8 ; 6DD0  띠 DD
        .dbyt $01F4,$01F5,$0000,$0000,$03E2,$03E3,$03E4,$03E5 ; 6DE0  띠 DE
        .dbyt $03D2,$03D3,$03D4,$03D5,$03D6,$03D7,$02D7,$02D8 ; 6DF0  띠 DF
        .dbyt $03CD,$03DF,$03CE,$03CF,$03CF,$03D0,$03D1,$02EF ; 6E00  띠 E0
        .dbyt $03C7,$03E0,$03C9,$03CA,$03CA,$03CB,$03CC,$02F2 ; 6E10  띠 E1
        .dbyt $03C5,$03C5,$03C6,$03C6,$03C6,$03C5,$03C5,$03C5 ; 6E20  띠 E2
        .dbyt $03C4,$03C4,$03C4,$03C4,$03C4,$03C4,$03C4,$03C4 ; 6E30  띠 E3
        .dbyt $0000,$0000,$0000,$0000,$0000,$03D8,$03D9,$03DA ; 6E40  띠 E4
        .dbyt $0000,$0000,$0000,$0000,$0000,$03DB,$03DC,$01F9 ; 6E50  띠 E5
        .dbyt $03E1,$03E1,$03E1,$03E1,$03E1,$03E1,$03DE,$01F9 ; 6E60  띠 E6
        .dbyt $0000,$0000,$0000,$0000,$0000,$0000,$03DC,$01F9 ; 6E70  띠 E7
        .dbyt $02A4,$02A4,$02A4,$02B7,$02A4,$02A4,$02A5,$01F9 ; 6E80  띠 E8
        .dbyt $0000,$0000,$0000,$0000,$013E,$0148,$02D7,$02D8 ; 6E90  띠 E9
        .dbyt $03E6,$03E7,$03E8,$03E9,$03F7,$03FB,$03FB,$03FB ; 6EA0  띠 EA
        .dbyt $03EA,$03EB,$03EC,$03ED,$03F8,$03FB,$03FB,$03FB ; 6EB0  띠 EB
        .dbyt $03EF,$03F0,$03F1,$03F2,$03F9,$03FB,$03FB,$03FB ; 6EC0  띠 EC
        .dbyt $03F3,$03F4,$03F5,$03F6,$03FA,$03FB,$03FB,$03FB ; 6ED0  띠 ED
        .dbyt $0449,$044A,$044B,$044C,$044D,$044E,$0449,$0449 ; 6EE0  띠 EE
        .dbyt $0449,$0449,$0449,$0449,$0449,$0449,$0449,$0449 ; 6EF0  띠 EF
        .dbyt $0449,$0400,$0401,$0402,$0403,$0404,$0449,$0449 ; 6F00  띠 F0
        .dbyt $0405,$0406,$0407,$0408,$0409,$0449,$040A,$0449 ; 6F10  띠 F1
        .dbyt $040B,$040C,$040D,$040E,$040F,$0449,$0410,$0449 ; 6F20  띠 F2
        .dbyt $0411,$0412,$0413,$0414,$0415,$0449,$0416,$0449 ; 6F30  띠 F3
        .dbyt $0449,$0417,$0418,$0419,$041A,$041B,$0449,$0449 ; 6F40  띠 F4
        .dbyt $041C,$041D,$041E,$041F,$0420,$0449,$0421,$0449 ; 6F50  띠 F5
        .dbyt $0422,$0423,$0424,$0425,$0426,$0449,$0427,$0449 ; 6F60  띠 F6
        .dbyt $0449,$0449,$0428,$0429,$042A,$042B,$0449,$0449 ; 6F70  띠 F7
        .dbyt $042C,$042D,$042E,$042F,$0430,$0449,$0431,$0449 ; 6F80  띠 F8
        .dbyt $0449,$0449,$0449,$0432,$0433,$0434,$0449,$0449 ; 6F90  띠 F9
        .dbyt $0449,$0435,$0436,$0437,$0438,$0449,$0439,$0449 ; 6FA0  띠 FA
        .dbyt $0449,$0449,$043A,$043B,$043C,$043D,$0449,$0449 ; 6FB0  띠 FB
        .dbyt $0449,$0449,$0449,$043E,$043F,$0449,$0440,$0449 ; 6FC0  띠 FC
        .dbyt $0449,$0449,$0441,$0442,$0443,$0444,$0449,$0449 ; 6FD0  띠 FD
        .dbyt $0449,$0449,$0449,$0445,$0446,$0449,$0449,$0449 ; 6FE0  띠 FE
        .dbyt $0449,$0449,$0449,$0447,$0448,$0449,$0449,$0449 ; 6FF0  띠 FF

; 쓰이지 않음, 모두 FF
; [b1_free]
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7000
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7010
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7020
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7030
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7040
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7050
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7060
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7070
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7080
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7090
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 70A0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 70B0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 70C0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 70D0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 70E0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 70F0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7100
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7110
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7120
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7130
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7140
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7150
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7160
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7170
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7180
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7190
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 71A0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 71B0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 71C0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 71D0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 71E0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 71F0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7200
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7210
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7220
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7230
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7240
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7250
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7260
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7270
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7280
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7290
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 72A0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 72B0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 72C0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 72D0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 72E0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 72F0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7300
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7310
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7320
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7330
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7340
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7350
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7360
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7370
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7380
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7390
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 73A0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 73B0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 73C0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 73D0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 73E0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 73F0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7400
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7410
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7420
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7430
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7440
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7450
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7460
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7470
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7480
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7490
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 74A0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 74B0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 74C0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 74D0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 74E0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 74F0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7500
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7510
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7520
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7530
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7540
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7550
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7560
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7570
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7580
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7590
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 75A0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 75B0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 75C0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 75D0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 75E0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 75F0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7600
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7610
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7620
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7630
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7640
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7650
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7660
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7670
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7680
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7690
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 76A0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 76B0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 76C0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 76D0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 76E0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 76F0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7700
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7710
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7720
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7730
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7740
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7750
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7760
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7770
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7780
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7790
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 77A0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 77B0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 77C0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 77D0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 77E0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 77F0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7800
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7810
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7820
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7830
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7840
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7850
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7860
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7870
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7880
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7890
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 78A0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 78B0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 78C0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 78D0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 78E0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 78F0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7900
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7910
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7920
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7930
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7940
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7950
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7960
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7970
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7980
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7990
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 79A0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 79B0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 79C0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 79D0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 79E0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 79F0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7A00
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7A10
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7A20
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7A30
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7A40
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7A50
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7A60
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7A70
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7A80
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7A90
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7AA0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7AB0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7AC0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7AD0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7AE0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7AF0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7B00
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7B10
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7B20
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7B30
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7B40
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7B50
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7B60
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7B70
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7B80
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7B90
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7BA0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7BB0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7BC0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7BD0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7BE0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7BF0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7C00
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7C10
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7C20
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7C30
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7C40
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7C50
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7C60
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7C70
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7C80
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7C90
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7CA0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7CB0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7CC0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7CD0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7CE0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7CF0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7D00
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7D10
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7D20
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7D30
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7D40
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7D50
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7D60
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7D70
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7D80
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7D90
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7DA0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7DB0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7DC0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7DD0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7DE0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7DF0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7E00
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7E10
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7E20
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7E30
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7E40
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7E50
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7E60
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7E70
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7E80
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7E90
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7EA0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7EB0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7EC0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7ED0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7EE0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7EF0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7F00
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7F10
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7F20
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7F30
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7F40
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7F50
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7F60
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7F70
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7F80
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7F90
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7FA0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7FB0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7FC0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7FD0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7FE0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7FF0
