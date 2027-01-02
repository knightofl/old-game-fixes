* fx_triples_center - 시작 주소 $D93C
* 가운데에서 울리는 효과음 묶음.

* 사운드 $2E의 음색 데이터: 양쪽, 피드백 7, 연결 0 = 캐리어 1개(C2)
fx_2e_patch
        FCB    $F8,$00,$00,$03,$0A,$1F,$9F,$C0,$B0,$00,$0C,$10,$90,$80,$02,$00,$10,$1A,$90,$00,$32,$00,$00,$1F,$90,$00,$0F ; D93C

* 사운드 $2E: 양쪽, 최대 2000틱(4.00초). C#2에서 시작, 감쇠 $00. 음높이가 $0A보다 높은 동안 30틱마다 1단계 아래로. 2틱마다 떨림(표 rnd_semitones, 128항목, 합 +0).
* 마지막 1000틱에는 감쇠가 36틱마다 1씩 는다(약 $1B까지. 소리를 끝낼 한계 $70에는 이르지 않음). 음량 단계가 있는 틱에는 미끄러짐과 떨림이 쉰다.
* 메인 CPU가 D8CD DA20 DB2D E89C EADF 에서 요청. 게임에서: 아주 큰 폭발: 핵과 보스
fx_2e_start
        LDU    #fx_2e_patch             ; D957 ced93c  양쪽, 연결 0
        JSR    ym_load_effect           ; D95A bd8474  키 오프, 음색 데이터를 채널에 씀
        LDD    #$07D0                   ; D95D cc07d0  2000틱(4.00초)
        STD    fx2e_timer               ; D960 fd6260
        CLR    fx2e_glide_tick          ; D963 7f6262
        LDA    #$20                     ; D966 8620  음 C#2
        STA    fx2e_pitch               ; D968 b76265
        JSR    ym_set_note              ; D96B bdf39d
        CLR    fx2e_wob_tick            ; D96E 7f6263
        CLR    fx2e_fade_tick           ; D971 7f6264
        LDA    #$00                     ; D974 8600  시작 감쇠 $00
        STA    fx2e_atten               ; D976 b76267  다음 단계용으로 보관
        LDB    #$00                     ; D979 c600  음색 데이터의 연결 0
        JSR    ym_set_level             ; D97B bdf3e5
        CLR    fx2e_wob_idx             ; D97E 7f6266  표의 처음
        JSR    ym_key_on                ; D981 bd84e3
        LDU    #fx_2e_step              ; D984 ced98a  다음 틱부터의 핸들러
        STU    ,Y                       ; D987 efa4
        RTS                             ; D989 39
fx_2e_step
        LDX    fx2e_timer               ; D98A be6260  남은 틱
        LEAX   <<-1,X                   ; D98D 301f  한 틱 감소
        STX    fx2e_timer               ; D98F bf6260
        BNE    loc_D997                 ; D992 2603
        JMP    fx_end_center            ; D994 7edf05  시간이 다 됨
loc_D997
        CMPX   #$03E8                   ; D997 8c03e8  음량은 마지막 1000틱에만 줄어듦
        BCC    loc_D9BD                 ; D99A 2421
        INC    fx2e_fade_tick           ; D99C 7c6264
        LDA    fx2e_fade_tick           ; D99F b66264
        CMPA   #$24                     ; D9A2 8124  36틱마다: 음량 단계
        BNE    loc_D9BD                 ; D9A4 2617
        CLR    fx2e_fade_tick           ; D9A6 7f6264
        LDA    fx2e_atten               ; D9A9 b66267
        ADDA   #$01                     ; D9AC 8b01  한 단계(0.75 dB) 작게
        CMPA   #$70                     ; D9AE 8170  너무 작음: 끝
        LBCC   fx_end_center            ; D9B0 10240551
        STA    fx2e_atten               ; D9B4 b76267  다음 단계용으로 보관
        LDB    #$00                     ; D9B7 c600  음색 데이터의 연결 0
        JSR    ym_set_level             ; D9B9 bdf3e5
        RTS                             ; D9BC 39
loc_D9BD
        INC    fx2e_glide_tick          ; D9BD 7c6262
        LDA    fx2e_glide_tick          ; D9C0 b66262
        CMPA   #$1E                     ; D9C3 811e  30틱마다: 미끄러짐
        BNE    loc_D9D8                 ; D9C5 2611
        CLR    fx2e_glide_tick          ; D9C7 7f6262
        LDA    fx2e_pitch               ; D9CA b66265
        CMPA   #$0A                     ; D9CD 810a  미끄러짐의 하한
        BLE    loc_D9D8                 ; D9CF 2f07
        DECA                            ; D9D1 4a  한 단계 아래로
        STA    fx2e_pitch               ; D9D2 b76265
        JSR    ym_set_note              ; D9D5 bdf39d  새 음높이, 보이스는 계속 울림
loc_D9D8
        INC    fx2e_wob_tick            ; D9D8 7c6263
        LDA    fx2e_wob_tick            ; D9DB b66263
        CMPA   #$02                     ; D9DE 8102  2틱마다: 떨림
        BNE    loc_D9FB                 ; D9E0 2619
        CLR    fx2e_wob_tick            ; D9E2 7f6263
        INC    fx2e_wob_idx             ; D9E5 7c6266  표의 다음 항목
        LDB    fx2e_wob_idx             ; D9E8 f66266
        ANDB   #$7F                     ; D9EB c47f  128단계짜리 표
        LDX    #rnd_semitones           ; D9ED 8ef493
        LDA    fx2e_pitch               ; D9F0 b66265
        ADDA   B,X                      ; D9F3 ab85  부호 있는 변화량, 변수에 보관
        STA    fx2e_pitch               ; D9F5 b76265
        JSR    ym_set_note              ; D9F8 bdf39d  새 음높이, 보이스는 계속 울림
loc_D9FB
        RTS                             ; D9FB 39

* 사운드 $2D의 음색 데이터: 양쪽, 피드백 7, 연결 0 = 캐리어 1개(C2)
fx_2d_patch
        FCB    $F8,$00,$00,$44,$0A,$1F,$9F,$C0,$B0,$20,$0C,$10,$90,$80,$02,$50,$10,$1A,$90,$00,$32,$70,$00,$1F,$90,$00,$0F ; D9FC

* 사운드 $2D: 양쪽, 최대 1232틱(2.47초). C#2에서 시작, 감쇠 $02. 음높이가 $0A보다 높은 동안 30틱마다 1단계 아래로. 2틱마다 떨림(표 rnd_semitones, 128항목, 합 +0).
* 마지막 1000틱에는 감쇠가 36틱마다 1씩 는다(약 $1D까지. 소리를 끝낼 한계 $70에는 이르지 않음). 음량 단계가 있는 틱에는 미끄러짐과 떨림이 쉰다.
* 메인 CPU가 A262 D1EF 에서 요청. 게임에서: 큰 폭발(적 탄 유형 3, 사망음)
fx_2d_start
        LDU    #fx_2d_patch             ; DA17 ced9fc  양쪽, 연결 0
        JSR    ym_load_effect           ; DA1A bd8474  키 오프, 음색 데이터를 채널에 씀
        LDD    #$04D0                   ; DA1D cc04d0  1232틱(2.47초)
        STD    fx2d_timer               ; DA20 fd6258
        CLR    fx2d_glide_tick          ; DA23 7f625a
        LDA    #$20                     ; DA26 8620  음 C#2
        STA    fx2d_pitch               ; DA28 b7625d
        JSR    ym_set_note              ; DA2B bdf39d
        CLR    fx2d_wob_tick            ; DA2E 7f625b
        CLR    fx2d_fade_tick           ; DA31 7f625c
        LDA    #$02                     ; DA34 8602  시작 감쇠 $02
        STA    fx2d_atten               ; DA36 b7625f  다음 단계용으로 보관
        LDB    #$00                     ; DA39 c600  음색 데이터의 연결 0
        JSR    ym_set_level             ; DA3B bdf3e5
        CLR    fx2d_wob_idx             ; DA3E 7f625e  표의 처음
        JSR    ym_key_on                ; DA41 bd84e3
        LDU    #fx_2d_step              ; DA44 ceda4a  다음 틱부터의 핸들러
        STU    ,Y                       ; DA47 efa4
        RTS                             ; DA49 39
fx_2d_step
        LDX    fx2d_timer               ; DA4A be6258  남은 틱
        LEAX   <<-1,X                   ; DA4D 301f  한 틱 감소
        STX    fx2d_timer               ; DA4F bf6258
        BNE    loc_DA57                 ; DA52 2603
        LBRA   fx_end_center            ; DA54 1604ae  시간이 다 됨
loc_DA57
        CMPX   #$03E8                   ; DA57 8c03e8  음량은 마지막 1000틱에만 줄어듦
        BCC    loc_DA7D                 ; DA5A 2421
        INC    fx2d_fade_tick           ; DA5C 7c625c
        LDA    fx2d_fade_tick           ; DA5F b6625c
        CMPA   #$24                     ; DA62 8124  36틱마다: 음량 단계
        BNE    loc_DA7D                 ; DA64 2617
        CLR    fx2d_fade_tick           ; DA66 7f625c
        LDA    fx2d_atten               ; DA69 b6625f
        ADDA   #$01                     ; DA6C 8b01  한 단계(0.75 dB) 작게
        CMPA   #$70                     ; DA6E 8170  너무 작음: 끝
        LBCC   fx_end_center            ; DA70 10240491
        STA    fx2d_atten               ; DA74 b7625f  다음 단계용으로 보관
        LDB    #$00                     ; DA77 c600  음색 데이터의 연결 0
        JSR    ym_set_level             ; DA79 bdf3e5
        RTS                             ; DA7C 39
loc_DA7D
        INC    fx2d_glide_tick          ; DA7D 7c625a
        LDA    fx2d_glide_tick          ; DA80 b6625a
        CMPA   #$1E                     ; DA83 811e  30틱마다: 미끄러짐
        BNE    loc_DA98                 ; DA85 2611
        CLR    fx2d_glide_tick          ; DA87 7f625a
        LDA    fx2d_pitch               ; DA8A b6625d
        CMPA   #$0A                     ; DA8D 810a  미끄러짐의 하한
        BLE    loc_DA98                 ; DA8F 2f07
        DECA                            ; DA91 4a  한 단계 아래로
        STA    fx2d_pitch               ; DA92 b7625d
        JSR    ym_set_note              ; DA95 bdf39d  새 음높이, 보이스는 계속 울림
loc_DA98
        INC    fx2d_wob_tick            ; DA98 7c625b
        LDA    fx2d_wob_tick            ; DA9B b6625b
        CMPA   #$02                     ; DA9E 8102  2틱마다: 떨림
        BNE    loc_DABB                 ; DAA0 2619
        CLR    fx2d_wob_tick            ; DAA2 7f625b
        INC    fx2d_wob_idx             ; DAA5 7c625e  표의 다음 항목
        LDB    fx2d_wob_idx             ; DAA8 f6625e
        ANDB   #$7F                     ; DAAB c47f  128단계짜리 표
        LDX    #rnd_semitones           ; DAAD 8ef493
        LDA    fx2d_pitch               ; DAB0 b6625d
        ADDA   B,X                      ; DAB3 ab85  부호 있는 변화량, 변수에 보관
        STA    fx2d_pitch               ; DAB5 b7625d
        JSR    ym_set_note              ; DAB8 bdf39d  새 음높이, 보이스는 계속 울림
loc_DABB
        RTS                             ; DABB 39

* 사운드 $2A의 음색 데이터: 양쪽, 피드백 7, 연결 2 = 캐리어 1개(C2)
fx_2a_patch
        FCB    $FA,$00,$00,$4C,$00,$18,$9F,$C0,$B0,$20,$0A,$10,$90,$80,$04,$52,$10,$16,$90,$00,$34,$70,$00,$12,$90,$00,$03 ; DABC

* 사운드 $2A: 양쪽, 최대 1024틱(2.05초). D3에서 시작, 감쇠 $05. 음높이가 $10보다 높은 동안 10틱마다 1단계 아래로. 틱마다 떨림(표 rnd_semitones, 128항목, 합 +0).
* 마지막 640틱에는 감쇠가 16틱마다 1씩 는다(약 $2C까지. 소리를 끝낼 한계 $40에는 이르지 않음). 음량 단계가 있는 틱에는 미끄러짐과 떨림이 쉰다.
* 메인 CPU 리스팅에서 사운드 테스트 목록 b2:6901 외에는 직접 요청을 찾지 못함
fx_2a_start
        LDU    #fx_2a_patch             ; DAD7 cedabc  양쪽, 연결 2
        JSR    ym_load_effect           ; DADA bd8474  키 오프, 음색 데이터를 채널에 씀
        LDD    #$0400                   ; DADD cc0400  1024틱(2.05초)
        STD    fx2a_timer               ; DAE0 fd6240
        CLR    fx2a_glide_tick          ; DAE3 7f6242
        LDA    #$31                     ; DAE6 8631  음 D3
        STA    fx2a_pitch               ; DAE8 b76245
        JSR    ym_set_note              ; DAEB bdf39d
        CLR    fx2a_wob_tick            ; DAEE 7f6243
        CLR    fx2a_fade_tick           ; DAF1 7f6244
        LDA    #$05                     ; DAF4 8605  시작 감쇠 $05
        STA    fx2a_atten               ; DAF6 b76247  다음 단계용으로 보관
        LDB    #$02                     ; DAF9 c602  음색 데이터의 연결 2
        JSR    ym_set_level             ; DAFB bdf3e5
        CLR    fx2a_wob_idx             ; DAFE 7f6246  표의 처음
        JSR    ym_key_on                ; DB01 bd84e3
        LDU    #fx_2a_step              ; DB04 cedb0a  다음 틱부터의 핸들러
        STU    ,Y                       ; DB07 efa4
        RTS                             ; DB09 39
fx_2a_step
        LDX    fx2a_timer               ; DB0A be6240  남은 틱
        LEAX   <<-1,X                   ; DB0D 301f  한 틱 감소
        STX    fx2a_timer               ; DB0F bf6240
        BNE    loc_DB17                 ; DB12 2603
        JMP    fx_end_center            ; DB14 7edf05  시간이 다 됨
loc_DB17
        CMPX   #$0280                   ; DB17 8c0280  음량은 마지막 640틱에만 줄어듦
        BCC    loc_DB3D                 ; DB1A 2421
        INC    fx2a_fade_tick           ; DB1C 7c6244
        LDA    fx2a_fade_tick           ; DB1F b66244
        CMPA   #$10                     ; DB22 8110  16틱마다: 음량 단계
        BNE    loc_DB3D                 ; DB24 2617
        CLR    fx2a_fade_tick           ; DB26 7f6244
        LDA    fx2a_atten               ; DB29 b66247
        ADDA   #$01                     ; DB2C 8b01  한 단계(0.75 dB) 작게
        CMPA   #$40                     ; DB2E 8140  너무 작음: 끝
        LBCC   fx_end_center            ; DB30 102403d1
        STA    fx2a_atten               ; DB34 b76247  다음 단계용으로 보관
        LDB    #$02                     ; DB37 c602  음색 데이터의 연결 2
        JSR    ym_set_level             ; DB39 bdf3e5
        RTS                             ; DB3C 39
loc_DB3D
        INC    fx2a_glide_tick          ; DB3D 7c6242
        LDA    fx2a_glide_tick          ; DB40 b66242
        CMPA   #$0A                     ; DB43 810a  10틱마다: 미끄러짐
        BNE    loc_DB58                 ; DB45 2611
        CLR    fx2a_glide_tick          ; DB47 7f6242
        LDA    fx2a_pitch               ; DB4A b66245
        CMPA   #$10                     ; DB4D 8110  미끄러짐의 하한
        BLE    loc_DB58                 ; DB4F 2f07
        DECA                            ; DB51 4a  한 단계 아래로
        STA    fx2a_pitch               ; DB52 b76245
        JSR    ym_set_note              ; DB55 bdf39d  새 음높이, 보이스는 계속 울림
loc_DB58
        INC    fx2a_wob_tick            ; DB58 7c6243
        LDA    fx2a_wob_tick            ; DB5B b66243
        CMPA   #$01                     ; DB5E 8101  틱마다: 떨림
        BNE    loc_DB7B                 ; DB60 2619
        CLR    fx2a_wob_tick            ; DB62 7f6243
        INC    fx2a_wob_idx             ; DB65 7c6246  표의 다음 항목
        LDB    fx2a_wob_idx             ; DB68 f66246
        ANDB   #$7F                     ; DB6B c47f  128단계짜리 표
        LDX    #rnd_semitones           ; DB6D 8ef493
        LDA    fx2a_pitch               ; DB70 b66245
        ADDA   B,X                      ; DB73 ab85  부호 있는 변화량, 변수에 보관
        STA    fx2a_pitch               ; DB75 b76245
        JSR    ym_set_note              ; DB78 bdf39d  새 음높이, 보이스는 계속 울림
loc_DB7B
        RTS                             ; DB7B 39

* 사운드 $27의 음색 데이터: 양쪽, 피드백 0, 연결 2 = 캐리어 1개(C2)
fx_27_patch
        FCB    $C2,$00,$00,$40,$00,$18,$9F,$C0,$B0,$21,$10,$12,$90,$80,$04,$15,$12,$1B,$90,$00,$34,$70,$00,$12,$90,$00,$03 ; DB7C

* 사운드 $27: 양쪽, 최대 832틱(1.67초). E4에서 시작, 감쇠 $06. 음높이가 $10보다 높은 동안 8틱마다 1단계 아래로. 틱마다 떨림(표 rnd_semitones, 128항목, 합 +0).
* 마지막 576틱에는 감쇠가 16틱마다 1씩 는다(약 $29까지. 소리를 끝낼 한계 $40에는 이르지 않음). 음량 단계가 있는 틱에는 미끄러짐과 떨림이 쉰다.
* 메인 CPU가 b0:77B3 b0:783B b0:794C 에서 요청. 게임에서: 병사가 죽음
fx_27_start
        LDU    #fx_27_patch             ; DB97 cedb7c  양쪽, 연결 2
        JSR    ym_load_effect           ; DB9A bd8474  키 오프, 음색 데이터를 채널에 씀
        LDD    #$0340                   ; DB9D cc0340  832틱(1.67초)
        STD    fx27_timer               ; DBA0 fd6228
        CLR    fx27_glide_tick          ; DBA3 7f622a
        LDA    #$3F                     ; DBA6 863f  음 E4
        STA    fx27_pitch               ; DBA8 b7622d
        JSR    ym_set_note              ; DBAB bdf39d
        CLR    fx27_wob_tick            ; DBAE 7f622b
        CLR    fx27_fade_tick           ; DBB1 7f622c
        LDA    #$06                     ; DBB4 8606  시작 감쇠 $06
        STA    fx27_atten               ; DBB6 b7622f  다음 단계용으로 보관
        LDB    #$02                     ; DBB9 c602  음색 데이터의 연결 2
        JSR    ym_set_level             ; DBBB bdf3e5
        CLR    fx27_wob_idx             ; DBBE 7f622e  표의 처음
        JSR    ym_key_on                ; DBC1 bd84e3
        LDU    #fx_27_step              ; DBC4 cedbca  다음 틱부터의 핸들러
        STU    ,Y                       ; DBC7 efa4
        RTS                             ; DBC9 39
fx_27_step
        LDX    fx27_timer               ; DBCA be6228  남은 틱
        LEAX   <<-1,X                   ; DBCD 301f  한 틱 감소
        STX    fx27_timer               ; DBCF bf6228
        BNE    loc_DBD7                 ; DBD2 2603
        JMP    fx_end_center            ; DBD4 7edf05  시간이 다 됨
loc_DBD7
        CMPX   #$0240                   ; DBD7 8c0240  음량은 마지막 576틱에만 줄어듦
        BCC    loc_DBFD                 ; DBDA 2421
        INC    fx27_fade_tick           ; DBDC 7c622c
        LDA    fx27_fade_tick           ; DBDF b6622c
        CMPA   #$10                     ; DBE2 8110  16틱마다: 음량 단계
        BNE    loc_DBFD                 ; DBE4 2617
        CLR    fx27_fade_tick           ; DBE6 7f622c
        LDA    fx27_atten               ; DBE9 b6622f
        ADDA   #$01                     ; DBEC 8b01  한 단계(0.75 dB) 작게
        CMPA   #$40                     ; DBEE 8140  너무 작음: 끝
        LBCC   fx_end_center            ; DBF0 10240311
        STA    fx27_atten               ; DBF4 b7622f  다음 단계용으로 보관
        LDB    #$02                     ; DBF7 c602  음색 데이터의 연결 2
        JSR    ym_set_level             ; DBF9 bdf3e5
        RTS                             ; DBFC 39
loc_DBFD
        INC    fx27_glide_tick          ; DBFD 7c622a
        LDA    fx27_glide_tick          ; DC00 b6622a
        CMPA   #$08                     ; DC03 8108  8틱마다: 미끄러짐
        BNE    loc_DC18                 ; DC05 2611
        CLR    fx27_glide_tick          ; DC07 7f622a
        LDA    fx27_pitch               ; DC0A b6622d
        CMPA   #$10                     ; DC0D 8110  미끄러짐의 하한
        BLE    loc_DC18                 ; DC0F 2f07
        DECA                            ; DC11 4a  한 단계 아래로
        STA    fx27_pitch               ; DC12 b7622d
        JSR    ym_set_note              ; DC15 bdf39d  새 음높이, 보이스는 계속 울림
loc_DC18
        INC    fx27_wob_tick            ; DC18 7c622b
        LDA    fx27_wob_tick            ; DC1B b6622b
        CMPA   #$01                     ; DC1E 8101  틱마다: 떨림
        BNE    loc_DC3B                 ; DC20 2619
        CLR    fx27_wob_tick            ; DC22 7f622b
        INC    fx27_wob_idx             ; DC25 7c622e  표의 다음 항목
        LDB    fx27_wob_idx             ; DC28 f6622e
        ANDB   #$7F                     ; DC2B c47f  128단계짜리 표
        LDX    #rnd_semitones           ; DC2D 8ef493
        LDA    fx27_pitch               ; DC30 b6622d
        ADDA   B,X                      ; DC33 ab85  부호 있는 변화량, 변수에 보관
        STA    fx27_pitch               ; DC35 b7622d
        JSR    ym_set_note              ; DC38 bdf39d  새 음높이, 보이스는 계속 울림
loc_DC3B
        RTS                             ; DC3B 39

* 사운드 $24의 음색 데이터: 양쪽, 피드백 7, 연결 0 = 캐리어 1개(C2)
fx_24_patch
        FCB    $F8,$00,$00,$44,$0A,$1F,$9F,$C0,$B0,$20,$0C,$10,$90,$80,$02,$50,$10,$1A,$90,$00,$32,$70,$00,$1F,$90,$00,$0F ; DC3C

* 사운드 $24: 양쪽, 최대 1232틱(2.47초). C#2에서 시작, 감쇠 $02. 음높이가 $0A보다 높은 동안 30틱마다 1단계 아래로. 2틱마다 떨림(표 rnd_semitones, 128항목, 합 +0).
* 마지막 1000틱에는 감쇠가 36틱마다 1씩 는다(약 $1D까지. 소리를 끝낼 한계 $70에는 이르지 않음). 음량 단계가 있는 틱에는 미끄러짐과 떨림이 쉰다.
* 메인 CPU가 D1A5 에서 요청. 게임에서: 진행 중인 사망 10/11 의 끝, 모두 죽음
fx_24_start
        LDU    #fx_24_patch             ; DC57 cedc3c  양쪽, 연결 0
        JSR    ym_load_effect           ; DC5A bd8474  키 오프, 음색 데이터를 채널에 씀
        LDD    #$04D0                   ; DC5D cc04d0  1232틱(2.47초)
        STD    fx24_timer               ; DC60 fd6210
        CLR    fx24_glide_tick          ; DC63 7f6212
        LDA    #$20                     ; DC66 8620  음 C#2
        STA    fx24_pitch               ; DC68 b76215
        JSR    ym_set_note              ; DC6B bdf39d
        CLR    fx24_wob_tick            ; DC6E 7f6213
        CLR    fx24_fade_tick           ; DC71 7f6214
        LDA    #$02                     ; DC74 8602  시작 감쇠 $02
        STA    fx24_atten               ; DC76 b76217  다음 단계용으로 보관
        LDB    #$00                     ; DC79 c600  음색 데이터의 연결 0
        JSR    ym_set_level             ; DC7B bdf3e5
        CLR    fx24_wob_idx             ; DC7E 7f6216  표의 처음
        JSR    ym_key_on                ; DC81 bd84e3
        LDU    #fx_24_step              ; DC84 cedc8a  다음 틱부터의 핸들러
        STU    ,Y                       ; DC87 efa4
        RTS                             ; DC89 39
fx_24_step
        LDX    fx24_timer               ; DC8A be6210  남은 틱
        LEAX   <<-1,X                   ; DC8D 301f  한 틱 감소
        STX    fx24_timer               ; DC8F bf6210
        BNE    loc_DC97                 ; DC92 2603
        LBRA   fx_end_center            ; DC94 16026e  시간이 다 됨
loc_DC97
        CMPX   #$03E8                   ; DC97 8c03e8  음량은 마지막 1000틱에만 줄어듦
        BCC    loc_DCBD                 ; DC9A 2421
        INC    fx24_fade_tick           ; DC9C 7c6214
        LDA    fx24_fade_tick           ; DC9F b66214
        CMPA   #$24                     ; DCA2 8124  36틱마다: 음량 단계
        BNE    loc_DCBD                 ; DCA4 2617
        CLR    fx24_fade_tick           ; DCA6 7f6214
        LDA    fx24_atten               ; DCA9 b66217
        ADDA   #$01                     ; DCAC 8b01  한 단계(0.75 dB) 작게
        CMPA   #$70                     ; DCAE 8170  너무 작음: 끝
        LBCC   fx_end_center            ; DCB0 10240251
        STA    fx24_atten               ; DCB4 b76217  다음 단계용으로 보관
        LDB    #$00                     ; DCB7 c600  음색 데이터의 연결 0
        JSR    ym_set_level             ; DCB9 bdf3e5
        RTS                             ; DCBC 39
loc_DCBD
        INC    fx24_glide_tick          ; DCBD 7c6212
        LDA    fx24_glide_tick          ; DCC0 b66212
        CMPA   #$1E                     ; DCC3 811e  30틱마다: 미끄러짐
        BNE    loc_DCD8                 ; DCC5 2611
        CLR    fx24_glide_tick          ; DCC7 7f6212
        LDA    fx24_pitch               ; DCCA b66215
        CMPA   #$0A                     ; DCCD 810a  미끄러짐의 하한
        BLE    loc_DCD8                 ; DCCF 2f07
        DECA                            ; DCD1 4a  한 단계 아래로
        STA    fx24_pitch               ; DCD2 b76215
        JSR    ym_set_note              ; DCD5 bdf39d  새 음높이, 보이스는 계속 울림
loc_DCD8
        INC    fx24_wob_tick            ; DCD8 7c6213
        LDA    fx24_wob_tick            ; DCDB b66213
        CMPA   #$02                     ; DCDE 8102  2틱마다: 떨림
        BNE    loc_DCFB                 ; DCE0 2619
        CLR    fx24_wob_tick            ; DCE2 7f6213
        INC    fx24_wob_idx             ; DCE5 7c6216  표의 다음 항목
        LDB    fx24_wob_idx             ; DCE8 f66216
        ANDB   #$7F                     ; DCEB c47f  128단계짜리 표
        LDX    #rnd_semitones           ; DCED 8ef493
        LDA    fx24_pitch               ; DCF0 b66215
        ADDA   B,X                      ; DCF3 ab85  부호 있는 변화량, 변수에 보관
        STA    fx24_pitch               ; DCF5 b76215
        JSR    ym_set_note              ; DCF8 bdf39d  새 음높이, 보이스는 계속 울림
loc_DCFB
        RTS                             ; DCFB 39

* 사운드 $21의 음색 데이터: 양쪽, 피드백 7, 연결 2 = 캐리어 1개(C2)
fx_21_patch
        FCB    $FA,$00,$00,$4C,$00,$18,$9F,$C0,$B0,$20,$0A,$10,$90,$80,$04,$52,$10,$16,$90,$00,$34,$70,$00,$12,$90,$00,$03 ; DCFC

* 사운드 $21: 양쪽, 최대 1024틱(2.05초). D3에서 시작, 감쇠 $05. 음높이가 $10보다 높은 동안 10틱마다 1단계 아래로. 틱마다 떨림(표 rnd_semitones, 128항목, 합 +0).
* 마지막 640틱에는 감쇠가 16틱마다 1씩 는다(약 $2C까지. 소리를 끝낼 한계 $40에는 이르지 않음). 음량 단계가 있는 틱에는 미끄러짐과 떨림이 쉰다.
* 메인 CPU가 b0:7A9F 에서 요청. 게임에서: 피날레의 물체가 폭발(object_explode)
fx_21_start
        LDU    #fx_21_patch             ; DD17 cedcfc  양쪽, 연결 2
        JSR    ym_load_effect           ; DD1A bd8474  키 오프, 음색 데이터를 채널에 씀
        LDD    #$0400                   ; DD1D cc0400  1024틱(2.05초)
        STD    fx21_timer               ; DD20 fd61f8
        CLR    fx21_glide_tick          ; DD23 7f61fa
        LDA    #$31                     ; DD26 8631  음 D3
        STA    fx21_pitch               ; DD28 b761fd
        JSR    ym_set_note              ; DD2B bdf39d
        CLR    fx21_wob_tick            ; DD2E 7f61fb
        CLR    fx21_fade_tick           ; DD31 7f61fc
        LDA    #$05                     ; DD34 8605  시작 감쇠 $05
        STA    fx21_atten               ; DD36 b761ff  다음 단계용으로 보관
        LDB    #$02                     ; DD39 c602  음색 데이터의 연결 2
        JSR    ym_set_level             ; DD3B bdf3e5
        CLR    fx21_wob_idx             ; DD3E 7f61fe  표의 처음
        JSR    ym_key_on                ; DD41 bd84e3
        LDU    #fx_21_step              ; DD44 cedd4a  다음 틱부터의 핸들러
        STU    ,Y                       ; DD47 efa4
        RTS                             ; DD49 39
fx_21_step
        LDX    fx21_timer               ; DD4A be61f8  남은 틱
        LEAX   <<-1,X                   ; DD4D 301f  한 틱 감소
        STX    fx21_timer               ; DD4F bf61f8
        BNE    loc_DD57                 ; DD52 2603
        JMP    fx_end_center            ; DD54 7edf05  시간이 다 됨
loc_DD57
        CMPX   #$0280                   ; DD57 8c0280  음량은 마지막 640틱에만 줄어듦
        BCC    loc_DD7D                 ; DD5A 2421
        INC    fx21_fade_tick           ; DD5C 7c61fc
        LDA    fx21_fade_tick           ; DD5F b661fc
        CMPA   #$10                     ; DD62 8110  16틱마다: 음량 단계
        BNE    loc_DD7D                 ; DD64 2617
        CLR    fx21_fade_tick           ; DD66 7f61fc
        LDA    fx21_atten               ; DD69 b661ff
        ADDA   #$01                     ; DD6C 8b01  한 단계(0.75 dB) 작게
        CMPA   #$40                     ; DD6E 8140  너무 작음: 끝
        LBCC   fx_end_center            ; DD70 10240191
        STA    fx21_atten               ; DD74 b761ff  다음 단계용으로 보관
        LDB    #$02                     ; DD77 c602  음색 데이터의 연결 2
        JSR    ym_set_level             ; DD79 bdf3e5
        RTS                             ; DD7C 39
loc_DD7D
        INC    fx21_glide_tick          ; DD7D 7c61fa
        LDA    fx21_glide_tick          ; DD80 b661fa
        CMPA   #$0A                     ; DD83 810a  10틱마다: 미끄러짐
        BNE    loc_DD98                 ; DD85 2611
        CLR    fx21_glide_tick          ; DD87 7f61fa
        LDA    fx21_pitch               ; DD8A b661fd
        CMPA   #$10                     ; DD8D 8110  미끄러짐의 하한
        BLE    loc_DD98                 ; DD8F 2f07
        DECA                            ; DD91 4a  한 단계 아래로
        STA    fx21_pitch               ; DD92 b761fd
        JSR    ym_set_note              ; DD95 bdf39d  새 음높이, 보이스는 계속 울림
loc_DD98
        INC    fx21_wob_tick            ; DD98 7c61fb
        LDA    fx21_wob_tick            ; DD9B b661fb
        CMPA   #$01                     ; DD9E 8101  틱마다: 떨림
        BNE    loc_DDBB                 ; DDA0 2619
        CLR    fx21_wob_tick            ; DDA2 7f61fb
        INC    fx21_wob_idx             ; DDA5 7c61fe  표의 다음 항목
        LDB    fx21_wob_idx             ; DDA8 f661fe
        ANDB   #$7F                     ; DDAB c47f  128단계짜리 표
        LDX    #rnd_semitones           ; DDAD 8ef493
        LDA    fx21_pitch               ; DDB0 b661fd
        ADDA   B,X                      ; DDB3 ab85  부호 있는 변화량, 변수에 보관
        STA    fx21_pitch               ; DDB5 b761fd
        JSR    ym_set_note              ; DDB8 bdf39d  새 음높이, 보이스는 계속 울림
loc_DDBB
        RTS                             ; DDBB 39

* 사운드 $1E의 음색 데이터: 양쪽, 피드백 0, 연결 2 = 캐리어 1개(C2)
fx_1e_patch
        FCB    $C2,$00,$00,$40,$00,$18,$9F,$C0,$B0,$21,$10,$12,$90,$80,$04,$15,$12,$1B,$90,$00,$34,$70,$00,$12,$90,$00,$03 ; DDBC

* 사운드 $1E: 양쪽, 최대 832틱(1.67초). E4에서 시작, 감쇠 $06. 음높이가 $10보다 높은 동안 8틱마다 1단계 아래로. 틱마다 떨림(표 rnd_semitones, 128항목, 합 +0).
* 마지막 576틱에는 감쇠가 16틱마다 1씩 는다(약 $29까지. 소리를 끝낼 한계 $40에는 이르지 않음). 음량 단계가 있는 틱에는 미끄러짐과 떨림이 쉰다.
* 메인 CPU가 8AE5 에서 요청. 게임에서: 폭발, 기지의 적을 맞힌 탄(스테이지 유형 5)
fx_1e_start
        LDU    #fx_1e_patch             ; DDD7 ceddbc  양쪽, 연결 2
        JSR    ym_load_effect           ; DDDA bd8474  키 오프, 음색 데이터를 채널에 씀
        LDD    #$0340                   ; DDDD cc0340  832틱(1.67초)
        STD    fx1e_timer               ; DDE0 fd61e0
        CLR    fx1e_glide_tick          ; DDE3 7f61e2
        LDA    #$3F                     ; DDE6 863f  음 E4
        STA    fx1e_pitch               ; DDE8 b761e5
        JSR    ym_set_note              ; DDEB bdf39d
        CLR    fx1e_wob_tick            ; DDEE 7f61e3
        CLR    fx1e_fade_tick           ; DDF1 7f61e4
        LDA    #$06                     ; DDF4 8606  시작 감쇠 $06
        STA    fx1e_atten               ; DDF6 b761e7  다음 단계용으로 보관
        LDB    #$02                     ; DDF9 c602  음색 데이터의 연결 2
        JSR    ym_set_level             ; DDFB bdf3e5
        CLR    fx1e_wob_idx             ; DDFE 7f61e6  표의 처음
        JSR    ym_key_on                ; DE01 bd84e3
        LDU    #fx_1e_step              ; DE04 cede0a  다음 틱부터의 핸들러
        STU    ,Y                       ; DE07 efa4
        RTS                             ; DE09 39
fx_1e_step
        LDX    fx1e_timer               ; DE0A be61e0  남은 틱
        LEAX   <<-1,X                   ; DE0D 301f  한 틱 감소
        STX    fx1e_timer               ; DE0F bf61e0
        BNE    loc_DE17                 ; DE12 2603
        JMP    fx_end_center            ; DE14 7edf05  시간이 다 됨
loc_DE17
        CMPX   #$0240                   ; DE17 8c0240  음량은 마지막 576틱에만 줄어듦
        BCC    loc_DE3D                 ; DE1A 2421
        INC    fx1e_fade_tick           ; DE1C 7c61e4
        LDA    fx1e_fade_tick           ; DE1F b661e4
        CMPA   #$10                     ; DE22 8110  16틱마다: 음량 단계
        BNE    loc_DE3D                 ; DE24 2617
        CLR    fx1e_fade_tick           ; DE26 7f61e4
        LDA    fx1e_atten               ; DE29 b661e7
        ADDA   #$01                     ; DE2C 8b01  한 단계(0.75 dB) 작게
        CMPA   #$40                     ; DE2E 8140  너무 작음: 끝
        LBCC   fx_end_center            ; DE30 102400d1
        STA    fx1e_atten               ; DE34 b761e7  다음 단계용으로 보관
        LDB    #$02                     ; DE37 c602  음색 데이터의 연결 2
        JSR    ym_set_level             ; DE39 bdf3e5
        RTS                             ; DE3C 39
loc_DE3D
        INC    fx1e_glide_tick          ; DE3D 7c61e2
        LDA    fx1e_glide_tick          ; DE40 b661e2
        CMPA   #$08                     ; DE43 8108  8틱마다: 미끄러짐
        BNE    loc_DE58                 ; DE45 2611
        CLR    fx1e_glide_tick          ; DE47 7f61e2
        LDA    fx1e_pitch               ; DE4A b661e5
        CMPA   #$10                     ; DE4D 8110  미끄러짐의 하한
        BLE    loc_DE58                 ; DE4F 2f07
        DECA                            ; DE51 4a  한 단계 아래로
        STA    fx1e_pitch               ; DE52 b761e5
        JSR    ym_set_note              ; DE55 bdf39d  새 음높이, 보이스는 계속 울림
loc_DE58
        INC    fx1e_wob_tick            ; DE58 7c61e3
        LDA    fx1e_wob_tick            ; DE5B b661e3
        CMPA   #$01                     ; DE5E 8101  틱마다: 떨림
        BNE    loc_DE7B                 ; DE60 2619
        CLR    fx1e_wob_tick            ; DE62 7f61e3
        INC    fx1e_wob_idx             ; DE65 7c61e6  표의 다음 항목
        LDB    fx1e_wob_idx             ; DE68 f661e6
        ANDB   #$7F                     ; DE6B c47f  128단계짜리 표
        LDX    #rnd_semitones           ; DE6D 8ef493
        LDA    fx1e_pitch               ; DE70 b661e5
        ADDA   B,X                      ; DE73 ab85  부호 있는 변화량, 변수에 보관
        STA    fx1e_pitch               ; DE75 b761e5
        JSR    ym_set_note              ; DE78 bdf39d  새 음높이, 보이스는 계속 울림
loc_DE7B
        RTS                             ; DE7B 39

* 사운드 $24 둘째 보이스의 음색 데이터: 양쪽, 피드백 7, 연결 0 = 캐리어 1개(C2)
fx_24_second_patch
        FCB    $F8,$00,$00,$44,$0A,$1F,$9F,$C0,$B3,$20,$0C,$10,$90,$80,$02,$50,$10,$1A,$90,$00,$32,$70,$00,$1F,$90,$C0,$0F ; DE7C

* 사운드 $24의 둘째 보이스, 양쪽: 잦아드는 메아리. 128틱(0.26초) 기다린 뒤 129틱마다 음색 데이터를 다시 울리며 매번 3단계(2.25 dB) 작아진다: 8번, 감쇠 $08~$1D.
* 명령에 효과음 슬롯을 하나 더 줄 수 있었을 때 fx_table_part2 에서 시작된다. 한 번 울리는 동안의 미끄러짐과 떨림은 첫째 보이스와 같다.
fx_24_second_start
        LDD    #$0080                   ; DE97 cc0080  먼저 0.26 초 무음
        STD    fx24_second_timer        ; DE9A fd6310
        LDU    #fx_24_second_wait       ; DE9D cedea3  다음 틱부터의 핸들러
        STU    ,Y                       ; DEA0 efa4  먼저 기다림
        RTS                             ; DEA2 39
fx_24_second_wait
        LDX    fx24_second_timer        ; DEA3 be6310  남은 틱
        LEAX   <<-1,X                   ; DEA6 301f  한 틱 감소
        STX    fx24_second_timer        ; DEA8 bf6310
        BNE    loc_DEE8                 ; DEAB 263b
        LDU    #fx_24_second_begin      ; DEAD cedeb3  다음 틱부터의 핸들러
        STU    ,Y                       ; DEB0 efa4  한 틱 뒤 연속 타격 시작
        RTS                             ; DEB2 39
fx_24_second_begin
        LDA    #$08                     ; DEB3 8608  시작 감쇠 $08
        STA    fx24_second_atten        ; DEB5 b76317  다음 단계용으로 보관
fx_24_second_burst
        LDU    #fx_24_second_patch      ; DEB8 cede7c  양쪽, 연결 0
        JSR    ym_load_effect           ; DEBB bd8474  키 오프, 음색 데이터를 채널에 씀
        LDD    #$0080                   ; DEBE cc0080  타격당 128 틱
        STD    fx24_second_timer        ; DEC1 fd6310
        LDA    #$20                     ; DEC4 8620  음 C#2
        STA    fx24_second_pitch        ; DEC6 b76315
        JSR    ym_set_note              ; DEC9 bdf39d
        LDA    fx24_second_atten        ; DECC b66317
        LDB    #$00                     ; DECF c600  음색 데이터의 연결 0
        JSR    ym_set_level             ; DED1 bdf3e5
        CLR    fx24_second_glide_tick   ; DED4 7f6312
        CLR    fx24_second_wob_tick     ; DED7 7f6313
        CLR    fx24_second_fade_tick    ; DEDA 7f6314
        CLR    fx24_second_wob_idx      ; DEDD 7f6316  표의 처음
        JSR    ym_key_on                ; DEE0 bd84e3
        LDU    #fx_24_second_step       ; DEE3 cedee9  다음 틱부터의 핸들러
        STU    ,Y                       ; DEE6 efa4
loc_DEE8
        RTS                             ; DEE8 39
fx_24_second_step
        LDX    fx24_second_timer        ; DEE9 be6310  남은 틱
        LEAX   <<-1,X                   ; DEEC 301f  한 틱 감소
        STX    fx24_second_timer        ; DEEE bf6310
        BNE    loc_DF0B                 ; DEF1 2618
        LDA    fx24_second_atten        ; DEF3 b66317
        ADDA   #$03                     ; DEF6 8b03  다음 타격: 3단계 작게
        CMPA   #$20                     ; DEF8 8120  마지막 타격이 끝남: 끝
        BCC    fx_end_center            ; DEFA 2409
        STA    fx24_second_atten        ; DEFC b76317  다음 단계용으로 보관
        LDU    #fx_24_second_burst      ; DEFF cedeb8  다음 틱부터의 핸들러
        STU    ,Y                       ; DF02 efa4
        RTS                             ; DF04 39

* 양쪽에서 울리는 효과음의 끝, fx_end 와 같음
fx_end_center
        LDU    #chan_stop               ; DF05 ce80ed  보이스 정지: 키 오프, 슬롯 해제
        STU    ,Y                       ; DF08 efa4
        RTS                             ; DF0A 39
loc_DF0B
        INC    fx24_second_glide_tick   ; DF0B 7c6312
        LDA    fx24_second_glide_tick   ; DF0E b66312
        CMPA   #$1E                     ; DF11 811e  30틱마다: 미끄러짐
        BNE    loc_DF26                 ; DF13 2611
        CLR    fx24_second_glide_tick   ; DF15 7f6312
        LDA    fx24_second_pitch        ; DF18 b66315
        CMPA   #$0A                     ; DF1B 810a  미끄러짐의 하한
        BLE    loc_DF26                 ; DF1D 2f07
        DECA                            ; DF1F 4a  한 단계 아래로
        STA    fx24_second_pitch        ; DF20 b76315
        JSR    ym_set_note              ; DF23 bdf39d  새 음높이, 보이스는 계속 울림
loc_DF26
        INC    fx24_second_wob_tick     ; DF26 7c6313
        LDA    fx24_second_wob_tick     ; DF29 b66313
        CMPA   #$02                     ; DF2C 8102  2틱마다: 떨림
        BNE    loc_DEE8                 ; DF2E 26b8
        CLR    fx24_second_wob_tick     ; DF30 7f6313
        INC    fx24_second_wob_idx      ; DF33 7c6316  표의 다음 항목
        LDB    fx24_second_wob_idx      ; DF36 f66316
        ANDB   #$7F                     ; DF39 c47f  128단계짜리 표
        LDX    #rnd_semitones           ; DF3B 8ef493
        LDA    fx24_second_pitch        ; DF3E b66315
        ADDA   B,X                      ; DF41 ab85  부호 있는 변화량, 변수에 보관
        STA    fx24_second_pitch        ; DF43 b76315
        JSR    ym_set_note              ; DF46 bdf39d  새 음높이, 보이스는 계속 울림
        RTS                             ; DF49 39

* 사운드 $21 둘째 보이스의 음색 데이터: 양쪽, 피드백 7, 연결 2 = 캐리어 1개(C2)
fx_21_second_patch
        FCB    $FA,$00,$00,$4C,$00,$18,$9F,$C0,$B3,$20,$0A,$10,$90,$80,$04,$52,$10,$16,$90,$00,$34,$70,$00,$1A,$90,$C0,$0F ; DF4A

* 사운드 $21의 둘째 보이스, 양쪽: 잦아드는 메아리. 128틱(0.26초) 기다린 뒤 129틱마다 음색 데이터를 다시 울리며 매번 3단계(2.25 dB) 작아진다: 7번, 감쇠 $0B~$1D.
* 명령에 효과음 슬롯을 하나 더 줄 수 있었을 때 fx_table_part2 에서 시작된다. 한 번 울리는 동안의 미끄러짐과 떨림은 첫째 보이스와 같다.
fx_21_second_start
        LDD    #$0080                   ; DF65 cc0080  먼저 0.26 초 무음
        STD    fx21_second_timer        ; DF68 fd62f8
        LDU    #fx_21_second_wait       ; DF6B cedf71  다음 틱부터의 핸들러
        STU    ,Y                       ; DF6E efa4  먼저 기다림
        RTS                             ; DF70 39
fx_21_second_wait
        LDX    fx21_second_timer        ; DF71 be62f8  남은 틱
        LEAX   <<-1,X                   ; DF74 301f  한 틱 감소
        STX    fx21_second_timer        ; DF76 bf62f8
        BNE    loc_DFB6                 ; DF79 263b
        LDU    #fx_21_second_begin      ; DF7B cedf81  다음 틱부터의 핸들러
        STU    ,Y                       ; DF7E efa4  한 틱 뒤 연속 타격 시작
        RTS                             ; DF80 39
fx_21_second_begin
        LDA    #$0B                     ; DF81 860b  시작 감쇠 $0B
        STA    fx21_second_atten        ; DF83 b762ff  다음 단계용으로 보관
fx_21_second_burst
        LDU    #fx_21_second_patch      ; DF86 cedf4a  양쪽, 연결 2
        JSR    ym_load_effect           ; DF89 bd8474  키 오프, 음색 데이터를 채널에 씀
        LDD    #$0080                   ; DF8C cc0080  타격당 128 틱
        STD    fx21_second_timer        ; DF8F fd62f8
        LDA    #$31                     ; DF92 8631  음 D3
        STA    fx21_second_pitch        ; DF94 b762fd
        JSR    ym_set_note              ; DF97 bdf39d
        CLR    fx21_second_glide_tick   ; DF9A 7f62fa
        CLR    fx21_second_wob_tick     ; DF9D 7f62fb
        CLR    fx21_second_fade_tick    ; DFA0 7f62fc
        LDA    fx21_second_atten        ; DFA3 b662ff
        LDB    #$02                     ; DFA6 c602  음색 데이터의 연결 2
        JSR    ym_set_level             ; DFA8 bdf3e5
        CLR    fx21_second_wob_idx      ; DFAB 7f62fe  표의 처음
        JSR    ym_key_on                ; DFAE bd84e3
        LDU    #fx_21_second_step       ; DFB1 cedfb7  다음 틱부터의 핸들러
        STU    ,Y                       ; DFB4 efa4
loc_DFB6
        RTS                             ; DFB6 39
fx_21_second_step
        LDX    fx21_second_timer        ; DFB7 be62f8  남은 틱
        LEAX   <<-1,X                   ; DFBA 301f  한 틱 감소
        STX    fx21_second_timer        ; DFBC bf62f8
        BNE    loc_DFD5                 ; DFBF 2614
        LDA    fx21_second_atten        ; DFC1 b662ff
        ADDA   #$03                     ; DFC4 8b03  다음 타격: 3단계 작게
        CMPA   #$20                     ; DFC6 8120  마지막 타격이 끝남: 끝
        LBCC   fx_end_center            ; DFC8 1024ff39
        STA    fx21_second_atten        ; DFCC b762ff  다음 단계용으로 보관
        LDU    #fx_21_second_burst      ; DFCF cedf86  다음 틱부터의 핸들러
        STU    ,Y                       ; DFD2 efa4
        RTS                             ; DFD4 39
loc_DFD5
        INC    fx21_second_glide_tick   ; DFD5 7c62fa
        LDA    fx21_second_glide_tick   ; DFD8 b662fa
        CMPA   #$0A                     ; DFDB 810a  10틱마다: 미끄러짐
        BNE    loc_DFF0                 ; DFDD 2611
        CLR    fx21_second_glide_tick   ; DFDF 7f62fa
        LDA    fx21_second_pitch        ; DFE2 b662fd
        CMPA   #$10                     ; DFE5 8110  미끄러짐의 하한
        BLE    loc_DFF0                 ; DFE7 2f07
        DECA                            ; DFE9 4a  한 단계 아래로
        STA    fx21_second_pitch        ; DFEA b762fd
        JSR    ym_set_note              ; DFED bdf39d  새 음높이, 보이스는 계속 울림
loc_DFF0
        INC    fx21_second_wob_tick     ; DFF0 7c62fb
        LDA    fx21_second_wob_tick     ; DFF3 b662fb
        CMPA   #$01                     ; DFF6 8101  틱마다: 떨림
        BNE    loc_DFB6                 ; DFF8 26bc
        CLR    fx21_second_wob_tick     ; DFFA 7f62fb
        INC    fx21_second_wob_idx      ; DFFD 7c62fe  표의 다음 항목
        LDB    fx21_second_wob_idx      ; E000 f662fe
        ANDB   #$7F                     ; E003 c47f  128단계짜리 표
        LDX    #rnd_semitones           ; E005 8ef493
        LDA    fx21_second_pitch        ; E008 b662fd
        ADDA   B,X                      ; E00B ab85  부호 있는 변화량, 변수에 보관
        STA    fx21_second_pitch        ; E00D b762fd
        JSR    ym_set_note              ; E010 bdf39d  새 음높이, 보이스는 계속 울림
        RTS                             ; E013 39

* 사운드 $1E 둘째 보이스의 음색 데이터: 양쪽, 피드백 0, 연결 2 = 캐리어 1개(C2)
fx_1e_second_patch
        FCB    $C2,$00,$00,$40,$00,$18,$9F,$C0,$B3,$21,$10,$12,$90,$80,$04,$15,$12,$1B,$90,$00,$34,$70,$00,$14,$90,$C0,$0F ; E014

* 사운드 $1E의 둘째 보이스, 양쪽: 잦아드는 메아리. 128틱(0.26초) 기다린 뒤 129틱마다 음색 데이터를 다시 울리며 매번 3단계(2.25 dB) 작아진다: 7번, 감쇠 $0C~$1E.
* 명령에 효과음 슬롯을 하나 더 줄 수 있었을 때 fx_table_part2 에서 시작된다. 한 번 울리는 동안의 미끄러짐과 떨림은 첫째 보이스와 같다.
fx_1e_second_start
        LDD    #$0080                   ; E02F cc0080  먼저 0.26 초 무음
        STD    fx1e_second_timer        ; E032 fd62e0
        LDU    #fx_1e_second_wait       ; E035 cee03b  다음 틱부터의 핸들러
        STU    ,Y                       ; E038 efa4  먼저 기다림
        RTS                             ; E03A 39
fx_1e_second_wait
        LDX    fx1e_second_timer        ; E03B be62e0  남은 틱
        LEAX   <<-1,X                   ; E03E 301f  한 틱 감소
        STX    fx1e_second_timer        ; E040 bf62e0
        BNE    loc_E09E                 ; E043 2659
        LDU    #fx_1e_second_begin      ; E045 cee04b  다음 틱부터의 핸들러
        STU    ,Y                       ; E048 efa4  한 틱 뒤 연속 타격 시작
        RTS                             ; E04A 39
fx_1e_second_begin
        LDA    #$0C                     ; E04B 860c  시작 감쇠 $0C
        STA    fx1e_second_atten        ; E04D b762e7  다음 단계용으로 보관
fx_1e_second_burst
        LDU    #fx_1e_second_patch      ; E050 cee014  양쪽, 연결 2
        JSR    ym_load_effect           ; E053 bd8474  키 오프, 음색 데이터를 채널에 씀
        LDD    #$0080                   ; E056 cc0080  타격당 128 틱
        STD    fx1e_second_timer        ; E059 fd62e0
        LDA    #$36                     ; E05C 8636  음 G3
        STA    fx1e_second_pitch        ; E05E b762e5
        JSR    ym_set_note              ; E061 bdf39d
        CLR    fx1e_second_glide_tick   ; E064 7f62e2
        CLR    fx1e_second_wob_tick     ; E067 7f62e3
        CLR    fx1e_second_fade_tick    ; E06A 7f62e4
        LDA    fx1e_second_atten        ; E06D b662e7
        LDB    #$02                     ; E070 c602  음색 데이터의 연결 2
        JSR    ym_set_level             ; E072 bdf3e5
        CLR    fx1e_second_wob_idx      ; E075 7f62e6  표의 처음
        JSR    ym_key_on                ; E078 bd84e3
        LDU    #fx_1e_second_step       ; E07B cee081  다음 틱부터의 핸들러
        STU    ,Y                       ; E07E efa4
        RTS                             ; E080 39
fx_1e_second_step
        LDX    fx1e_second_timer        ; E081 be62e0  남은 틱
        LEAX   <<-1,X                   ; E084 301f  한 틱 감소
        STX    fx1e_second_timer        ; E086 bf62e0
        BNE    loc_E09F                 ; E089 2614
        LDA    fx1e_second_atten        ; E08B b662e7
        ADDA   #$03                     ; E08E 8b03  다음 타격: 3단계 작게
        CMPA   #$20                     ; E090 8120  마지막 타격이 끝남: 끝
        LBCC   fx_end_center            ; E092 1024fe6f
        STA    fx1e_second_atten        ; E096 b762e7  다음 단계용으로 보관
        LDU    #fx_1e_second_burst      ; E099 cee050  다음 틱부터의 핸들러
        STU    ,Y                       ; E09C efa4
loc_E09E
        RTS                             ; E09E 39
loc_E09F
        INC    fx1e_second_glide_tick   ; E09F 7c62e2
        LDA    fx1e_second_glide_tick   ; E0A2 b662e2
        CMPA   #$08                     ; E0A5 8108  8틱마다: 미끄러짐
        BNE    loc_E0BA                 ; E0A7 2611
        CLR    fx1e_second_glide_tick   ; E0A9 7f62e2
        LDA    fx1e_second_pitch        ; E0AC b662e5
        CMPA   #$10                     ; E0AF 8110  미끄러짐의 하한
        BLE    loc_E0BA                 ; E0B1 2f07
        DECA                            ; E0B3 4a  한 단계 아래로
        STA    fx1e_second_pitch        ; E0B4 b762e5
        JSR    ym_set_note              ; E0B7 bdf39d  새 음높이, 보이스는 계속 울림
loc_E0BA
        INC    fx1e_second_wob_tick     ; E0BA 7c62e3
        LDA    fx1e_second_wob_tick     ; E0BD b662e3
        CMPA   #$01                     ; E0C0 8101  틱마다: 떨림
        BNE    loc_E09E                 ; E0C2 26da
        CLR    fx1e_second_wob_tick     ; E0C4 7f62e3
        INC    fx1e_second_wob_idx      ; E0C7 7c62e6  표의 다음 항목
        LDB    fx1e_second_wob_idx      ; E0CA f662e6
        ANDB   #$7F                     ; E0CD c47f  128단계짜리 표
        LDX    #rnd_semitones           ; E0CF 8ef493
        LDA    fx1e_second_pitch        ; E0D2 b662e5
        ADDA   B,X                      ; E0D5 ab85  부호 있는 변화량, 변수에 보관
        STA    fx1e_second_pitch        ; E0D7 b762e5
        JSR    ym_set_note              ; E0DA bdf39d  새 음높이, 보이스는 계속 울림
        RTS                             ; E0DD 39
