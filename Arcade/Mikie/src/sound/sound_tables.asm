; sound_tables.asm - $1E37 부터

; 명령 번호 $00-$36 -> 시작 루틴
start_table:
        DW     mute_slot                ; 1E37
        DW     start_fx2                ; 1E39
        DW     start_fx2                ; 1E3B
        DW     start_fx2                ; 1E3D
        DW     start_fx2                ; 1E3F
        DW     start_fx2                ; 1E41
        DW     start_fx2                ; 1E43
        DW     start_fx2                ; 1E45
        DW     start_fx2                ; 1E47
        DW     start_fx2                ; 1E49
        DW     start_fx2                ; 1E4B
        DW     fx0b_start_rtn           ; 1E4D
        DW     fx0c_start_rtn           ; 1E4F
        DW     fx0d_start_rtn           ; 1E51
        DW     fx0e_start_rtn           ; 1E53
        DW     fx0f_start_rtn           ; 1E55
        DW     fx10_start_rtn           ; 1E57
        DW     fx11_start_rtn           ; 1E59
        DW     fx12_start_rtn           ; 1E5B
        DW     fx13_start_rtn           ; 1E5D
        DW     fx14_start_rtn           ; 1E5F
        DW     start_fx2                ; 1E61
        DW     start_fx2                ; 1E63
        DW     start_fx2                ; 1E65
        DW     start_fx2                ; 1E67
        DW     start_fx2                ; 1E69
        DW     start_fx2                ; 1E6B
        DW     start_fx2                ; 1E6D
        DW     start_fx2                ; 1E6F
        DW     start_fx2                ; 1E71
        DW     start_fx2                ; 1E73
        DW     start_fx2                ; 1E75
        DW     start_fx2                ; 1E77
        DW     start_song4_tone         ; 1E79
        DW     start_song4_noise        ; 1E7B
        DW     start_song4_tone         ; 1E7D
        DW     start_song4_tone         ; 1E7F
        DW     start_song4_noise        ; 1E81
        DW     start_song4_noise        ; 1E83
        DW     start_song4_tone         ; 1E85
        DW     start_song4_tone         ; 1E87
        DW     start_song4_noise        ; 1E89
        DW     start_song6              ; 1E8B
        DW     start_song6              ; 1E8D
        DW     start_song6              ; 1E8F
        DW     start_song6              ; 1E91
        DW     start_song6              ; 1E93
        DW     start_song6              ; 1E95
        DW     start_channel            ; 1E97
        DW     start_channel_noise3     ; 1E99
        DW     start_channel            ; 1E9B
        DW     start_channel            ; 1E9D
        DW     start_channel            ; 1E9F
        DW     start_channel            ; 1EA1
        DW     start_channel_noise7     ; 1EA3

; 명령 번호 $00-$36 -> 갱신 루틴 (0번은 쓰이지 않는다)
update_table:
        DW     sound_reset              ; 1EA5
        DW     update_fxrec1            ; 1EA7
        DW     update_fxrec1            ; 1EA9
        DW     update_fxrec1            ; 1EAB
        DW     update_fxrec1            ; 1EAD
        DW     update_fxrec1            ; 1EAF
        DW     update_fxrec1            ; 1EB1
        DW     update_fxrec1            ; 1EB3
        DW     update_fxrec1            ; 1EB5
        DW     update_fxrec1            ; 1EB7
        DW     update_fxrec1            ; 1EB9
        DW     fx0b_update              ; 1EBB
        DW     fx0c_update              ; 1EBD
        DW     fx0d_update              ; 1EBF
        DW     fx0e_update              ; 1EC1
        DW     fx0f_update              ; 1EC3
        DW     fx10_update              ; 1EC5
        DW     fx11_update              ; 1EC7
        DW     fx12_update              ; 1EC9
        DW     fx13_update              ; 1ECB
        DW     fx14_update              ; 1ECD
        DW     update_fxrec1            ; 1ECF
        DW     update_fxrec1            ; 1ED1
        DW     update_fxrec1            ; 1ED3
        DW     update_fxrec1            ; 1ED5
        DW     update_fxrec1            ; 1ED7
        DW     update_fxrec1            ; 1ED9
        DW     update_fxrec1            ; 1EDB
        DW     update_fxrec1            ; 1EDD
        DW     update_fxrec1            ; 1EDF
        DW     update_fxrec1            ; 1EE1
        DW     update_fxrec1            ; 1EE3
        DW     update_fxrec1            ; 1EE5
        DW     update_rec1              ; 1EE7
        DW     update_rec1              ; 1EE9
        DW     update_rec1              ; 1EEB
        DW     update_rec1              ; 1EED
        DW     update_rec1              ; 1EEF
        DW     update_rec1              ; 1EF1
        DW     update_rec1              ; 1EF3
        DW     update_rec1              ; 1EF5
        DW     update_rec1              ; 1EF7
        DW     update_rec1              ; 1EF9
        DW     update_rec1              ; 1EFB
        DW     update_rec1              ; 1EFD
        DW     update_rec1              ; 1EFF
        DW     update_rec1              ; 1F01
        DW     update_rec1              ; 1F03
        DW     update_fxrec2            ; 1F05
        DW     update_rec2              ; 1F07
        DW     update_rec3              ; 1F09
        DW     update_rec4              ; 1F0B
        DW     update_rec5              ; 1F0D
        DW     update_rec6              ; 1F0F
        DW     update_rec2              ; 1F11

; 숨은 문구. 각 바이트의 부호를 뒤집으면 ASCII "COPYRIGHT by KONAMI 1984"가 된다. 읽는 코드는 없다.
hidden_text:
        DB     $BD,$B1,$B0,$A7,$AE,$B7,$B9,$B8,$AC,$E0,$9E,$87 ; 1F13          "COPYRIGHT by"
        DB     $E0,$B5,$B1,$B2,$BF,$B3,$B7,$E0,$CF,$C7,$C8,$CC ; 1F1F          " KONAMI 1984"

; 빈 공간
        DS     $2000-*,$FF              ; 1F2B
