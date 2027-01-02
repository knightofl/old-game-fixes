; sound_tables.asm - $1C01 부터

; 명령 번호 $00-$36 -> 시작 루틴
start_table:
        DW     mute_slot                ; 1C01
        DW     start_fx2                ; 1C03
        DW     start_fx2                ; 1C05
        DW     start_fx2                ; 1C07
        DW     start_fx2                ; 1C09
        DW     start_fx2                ; 1C0B
        DW     start_fx2                ; 1C0D
        DW     start_fx2                ; 1C0F
        DW     start_fx2                ; 1C11
        DW     start_fx2                ; 1C13
        DW     start_fx2                ; 1C15
        DW     start_fx2                ; 1C17
        DW     none0c_start             ; 1C19
        DW     fx0d_start_rtn           ; 1C1B
        DW     fx0e_start_rtn           ; 1C1D
        DW     fx0f_start_rtn           ; 1C1F
        DW     fx10_start_rtn           ; 1C21
        DW     fx11_start_rtn           ; 1C23
        DW     fx12_start_rtn           ; 1C25
        DW     start_fx2                ; 1C27
        DW     start_fx2                ; 1C29
        DW     start_fx2                ; 1C2B
        DW     start_fx2                ; 1C2D
        DW     start_fx2                ; 1C2F
        DW     start_fx2                ; 1C31
        DW     start_fx2                ; 1C33
        DW     start_fx2                ; 1C35
        DW     start_fx2                ; 1C37
        DW     start_fx2                ; 1C39
        DW     start_fx2                ; 1C3B
        DW     start_fx2                ; 1C3D
        DW     start_fx2                ; 1C3F
        DW     silence_start            ; 1C41
        DW     start_song4_tone         ; 1C43
        DW     start_song4_noise        ; 1C45
        DW     start_song4_tone         ; 1C47
        DW     start_song4_tone         ; 1C49
        DW     start_song4_noise        ; 1C4B
        DW     start_song4_noise        ; 1C4D
        DW     start_song4_tone         ; 1C4F
        DW     start_song4_tone         ; 1C51
        DW     start_song4_noise        ; 1C53
        DW     start_song6              ; 1C55
        DW     start_song6              ; 1C57
        DW     start_song6              ; 1C59
        DW     start_song6              ; 1C5B
        DW     start_song6              ; 1C5D
        DW     start_song6              ; 1C5F
        DW     start_channel            ; 1C61
        DW     start_channel_noise3     ; 1C63
        DW     start_channel            ; 1C65
        DW     start_channel            ; 1C67
        DW     start_channel            ; 1C69
        DW     start_channel            ; 1C6B
        DW     start_channel_noise7     ; 1C6D

; 명령 번호 $00-$36 -> 갱신 루틴 (0번은 쓰이지 않는다)
update_table:
        DW     sound_reset              ; 1C6F
        DW     update_fxrec1            ; 1C71
        DW     update_fxrec1            ; 1C73
        DW     update_fxrec1            ; 1C75
        DW     update_fxrec1            ; 1C77
        DW     update_fxrec1            ; 1C79
        DW     update_fxrec1            ; 1C7B
        DW     update_fxrec1            ; 1C7D
        DW     update_fxrec1            ; 1C7F
        DW     update_fxrec1            ; 1C81
        DW     update_fxrec1            ; 1C83
        DW     update_fxrec1            ; 1C85
        DW     none0c_update            ; 1C87
        DW     fx0d_update              ; 1C89
        DW     fx0e_update              ; 1C8B
        DW     fx0f_update              ; 1C8D
        DW     fx10_update              ; 1C8F
        DW     fx11_update              ; 1C91
        DW     fx12_update              ; 1C93
        DW     update_fxrec1            ; 1C95
        DW     update_fxrec1            ; 1C97
        DW     update_fxrec1            ; 1C99
        DW     update_fxrec1            ; 1C9B
        DW     update_fxrec1            ; 1C9D
        DW     update_fxrec1            ; 1C9F
        DW     update_fxrec1            ; 1CA1
        DW     update_fxrec1            ; 1CA3
        DW     update_fxrec1            ; 1CA5
        DW     update_fxrec1            ; 1CA7
        DW     update_fxrec1            ; 1CA9
        DW     update_fxrec1            ; 1CAB
        DW     update_fxrec1            ; 1CAD
        DW     silence_update           ; 1CAF
        DW     update_rec1              ; 1CB1
        DW     update_rec1              ; 1CB3
        DW     update_rec1              ; 1CB5
        DW     update_rec1              ; 1CB7
        DW     update_rec1              ; 1CB9
        DW     update_rec1              ; 1CBB
        DW     update_rec1              ; 1CBD
        DW     update_rec1              ; 1CBF
        DW     update_rec1              ; 1CC1
        DW     update_rec1              ; 1CC3
        DW     update_rec1              ; 1CC5
        DW     update_rec1              ; 1CC7
        DW     update_rec1              ; 1CC9
        DW     update_rec1              ; 1CCB
        DW     update_rec1              ; 1CCD
        DW     update_fxrec2            ; 1CCF
        DW     update_rec2              ; 1CD1
        DW     update_rec3              ; 1CD3
        DW     update_rec4              ; 1CD5
        DW     update_rec5              ; 1CD7
        DW     update_rec6              ; 1CD9
        DW     update_rec2              ; 1CDB

; 숨은 문구. 각 바이트의 부호를 뒤집으면 ASCII "COPYRIGHT by KONAMI 1984"가 된다. 읽는 코드는 없다.
hidden_text:
        DB     $BD,$B1,$B0,$A7,$AE,$B7,$B9,$B8,$AC,$E0,$9E,$87 ; 1CDD          "COPYRIGHT by"
        DB     $E0,$B5,$B1,$B2,$BF,$B3,$B7,$E0,$CF,$C7,$C8,$CC ; 1CE9          " KONAMI 1984"

; 빈 공간
        DS     $2000-*,$FF              ; 1CF5
