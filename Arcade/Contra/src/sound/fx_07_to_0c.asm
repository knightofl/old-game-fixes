* fx_07_to_0c - 시작 주소 $EEC2
* 효과음 프로그램 $07-$0C.

* 사운드 $0C의 음색 데이터: 양쪽, 피드백 5, 연결 5 = 캐리어 3개
fx_0c_patch
        FCB    $ED,$00,$00,$31,$10,$1F,$08,$07,$09,$50,$00,$DF,$06,$06,$19,$20,$00,$5F,$09,$06,$19,$70,$00,$9F,$86,$01,$29 ; EEC2

* 사운드 $0C : 양쪽, 최대 832 틱( 1.67 초). A2 에서 시작, 감쇠 $0C . 음높이가 $0A 보다 높은 동안 16 틱마다 1단계 아래로. 2틱마다 떨림(표 rnd_semitones, 128 항목, 합 +0).
* 마지막 576틱에는 감쇠가 12틱마다 1씩 는다(약 $3B까지. 소리를 끝낼 한계 $70에는 이르지 않음). 음량 단계가 있는 틱에는 미끄러짐과 떨림이 쉰다.
* 메인 CPU가 ACDF F100 에서 요청. 게임에서: 적 탄 종류 2와 3, 보병 유형 C
fx_0c_start
        LDU    #fx_0c_patch             ; EEDD ceeec2  양쪽, 연결 5
        JSR    ym_load_effect           ; EEE0 bd8474  키 오프, 음색 데이터를 채널에 씀
        LDD    #$0340                   ; EEE3 cc0340  832틱(1.67초)
        STD    fx0c_timer               ; EEE6 fd6168
        CLR    fx0c_glide_tick          ; EEE9 7f616a
        LDA    #$20                     ; EEEC 8620  반음 32 = A2
        STA    fx0c_pitch               ; EEEE b7616d
        JSR    ym_set_semitone          ; EEF1 bdf3c3
        CLR    fx0c_wob_tick            ; EEF4 7f616b
        CLR    fx0c_fade_tick           ; EEF7 7f616c
        LDA    #$0C                     ; EEFA 860c  시작 감쇠 $0C
        STA    fx0c_atten               ; EEFC b7616f  다음 단계용으로 보관
        LDB    #$05                     ; EEFF c605  음색 데이터의 연결 5
        JSR    ym_set_level             ; EF01 bdf3e5
        CLR    fx0c_wob_idx             ; EF04 7f616e  표의 처음
        JSR    ym_key_on                ; EF07 bd84e3
        LDU    #fx_0c_step              ; EF0A ceef10  다음 틱부터의 핸들러
        STU    ,Y                       ; EF0D efa4
        RTS                             ; EF0F 39
fx_0c_step
        LDX    fx0c_timer               ; EF10 be6168  남은 틱
        LEAX   <<-1,X                   ; EF13 301f  한 틱 감소
        STX    fx0c_timer               ; EF15 bf6168
        BNE    loc_EF1D                 ; EF18 2603
        JMP    fx_end                   ; EF1A 7ecb2d  시간이 다 됨
loc_EF1D
        CMPX   #$0240                   ; EF1D 8c0240  음량은 마지막 576틱에만 줄어듦
        BCC    loc_EF43                 ; EF20 2421
        INC    fx0c_fade_tick           ; EF22 7c616c
        LDA    fx0c_fade_tick           ; EF25 b6616c
        CMPA   #$0C                     ; EF28 810c  12틱마다: 음량 단계
        BNE    loc_EF43                 ; EF2A 2617
        CLR    fx0c_fade_tick           ; EF2C 7f616c
        LDA    fx0c_atten               ; EF2F b6616f
        ADDA   #$01                     ; EF32 8b01  한 단계(0.75 dB) 작게
        CMPA   #$70                     ; EF34 8170  너무 작음: 끝
        LBCC   fx_end                   ; EF36 1024dbf3
        STA    fx0c_atten               ; EF3A b7616f  다음 단계용으로 보관
        LDB    #$05                     ; EF3D c605  음색 데이터의 연결 5
        JSR    ym_set_level             ; EF3F bdf3e5
        RTS                             ; EF42 39
loc_EF43
        INC    fx0c_glide_tick          ; EF43 7c616a
        LDA    fx0c_glide_tick          ; EF46 b6616a
        CMPA   #$10                     ; EF49 8110  16틱마다: 미끄러짐
        BNE    loc_EF5E                 ; EF4B 2611
        CLR    fx0c_glide_tick          ; EF4D 7f616a
        LDA    fx0c_pitch               ; EF50 b6616d
        CMPA   #$0A                     ; EF53 810a  미끄러짐의 하한
        BLE    loc_EF5E                 ; EF55 2f07
        DECA                            ; EF57 4a  한 단계 아래로
        STA    fx0c_pitch               ; EF58 b7616d
        JSR    ym_set_semitone          ; EF5B bdf3c3  새 음높이, 보이스는 계속 울림
loc_EF5E
        INC    fx0c_wob_tick            ; EF5E 7c616b
        LDA    fx0c_wob_tick            ; EF61 b6616b
        CMPA   #$02                     ; EF64 8102  2틱마다: 떨림
        BNE    loc_EF81                 ; EF66 2619
        CLR    fx0c_wob_tick            ; EF68 7f616b
        INC    fx0c_wob_idx             ; EF6B 7c616e  표의 다음 항목
        LDB    fx0c_wob_idx             ; EF6E f6616e
        ANDB   #$7F                     ; EF71 c47f  128단계짜리 표
        LDX    #rnd_semitones           ; EF73 8ef493
        LDA    fx0c_pitch               ; EF76 b6616d
        ADDA   B,X                      ; EF79 ab85  부호 있는 변화량, 변수에 보관
        STA    fx0c_pitch               ; EF7B b7616d
        JSR    ym_set_semitone          ; EF7E bdf3c3  새 음높이, 보이스는 계속 울림
loc_EF81
        RTS                             ; EF81 39

* 사운드 $0B 의 음색 데이터: 왼쪽, 피드백 5, 연결 5 = 캐리어 3개
fx_0b_patch
        FCB    $6D,$00,$00,$31,$10,$1F,$08,$07,$09,$50,$00,$DF,$06,$06,$19,$20,$00,$5F,$09,$06,$19,$70,$00,$9F,$86,$01,$29 ; EF82

* 사운드 $0B : 왼쪽, 최대 832 틱( 1.67 초). A2 에서 시작, 감쇠 $0C . 음높이가 $0A 보다 높은 동안 16 틱마다 1단계 아래로. 2틱마다 떨림(표 rnd_semitones, 128 항목, 합 +0).
* 마지막 576틱에는 감쇠가 12틱마다 1씩 는다(약 $3B까지. 소리를 끝낼 한계 $70에는 이르지 않음). 음량 단계가 있는 틱에는 미끄러짐과 떨림이 쉰다.
* 메인 CPU 리스팅에서 사운드 테스트 목록 b2:6901 외에는 직접 요청을 찾지 못함
fx_0b_start
        LDU    #fx_0b_patch             ; EF9D ceef82  왼쪽, 연결 5
        JSR    ym_load_effect           ; EFA0 bd8474  키 오프, 음색 데이터를 채널에 씀
        LDD    #$0340                   ; EFA3 cc0340  832틱(1.67초)
        STD    fx0b_timer               ; EFA6 fd6160
        CLR    fx0b_glide_tick          ; EFA9 7f6162
        LDA    #$20                     ; EFAC 8620  반음 32 = A2
        STA    fx0b_pitch               ; EFAE b76165
        JSR    ym_set_semitone          ; EFB1 bdf3c3
        CLR    fx0b_wob_tick            ; EFB4 7f6163
        CLR    fx0b_fade_tick           ; EFB7 7f6164
        LDA    #$0C                     ; EFBA 860c  시작 감쇠 $0C
        STA    fx0b_atten               ; EFBC b76167  다음 단계용으로 보관
        LDB    #$05                     ; EFBF c605  음색 데이터의 연결 5
        JSR    fx_set_level_side        ; EFC1 bde0de
        CLR    fx0b_wob_idx             ; EFC4 7f6166  표의 처음
        JSR    ym_key_on                ; EFC7 bd84e3
        LDU    #fx_0b_step              ; EFCA ceefd0  다음 틱부터의 핸들러
        STU    ,Y                       ; EFCD efa4
        RTS                             ; EFCF 39
fx_0b_step
        LDX    fx0b_timer               ; EFD0 be6160  남은 틱
        LEAX   <<-1,X                   ; EFD3 301f  한 틱 감소
        STX    fx0b_timer               ; EFD5 bf6160
        BNE    loc_EFDD                 ; EFD8 2603
        JMP    fx_end                   ; EFDA 7ecb2d  시간이 다 됨
loc_EFDD
        CMPX   #$0240                   ; EFDD 8c0240  음량은 마지막 576틱에만 줄어듦
        BCC    loc_F003                 ; EFE0 2421
        INC    fx0b_fade_tick           ; EFE2 7c6164
        LDA    fx0b_fade_tick           ; EFE5 b66164
        CMPA   #$0C                     ; EFE8 810c  12틱마다: 음량 단계
        BNE    loc_F003                 ; EFEA 2617
        CLR    fx0b_fade_tick           ; EFEC 7f6164
        LDA    fx0b_atten               ; EFEF b66167
        ADDA   #$01                     ; EFF2 8b01  한 단계(0.75 dB) 작게
        CMPA   #$70                     ; EFF4 8170  너무 작음: 끝
        LBCC   fx_end                   ; EFF6 1024db33
        STA    fx0b_atten               ; EFFA b76167  다음 단계용으로 보관
        LDB    #$05                     ; EFFD c605  음색 데이터의 연결 5
        JSR    fx_set_level_side        ; EFFF bde0de
        RTS                             ; F002 39
loc_F003
        INC    fx0b_glide_tick          ; F003 7c6162
        LDA    fx0b_glide_tick          ; F006 b66162
        CMPA   #$10                     ; F009 8110  16틱마다: 미끄러짐
        BNE    loc_F01E                 ; F00B 2611
        CLR    fx0b_glide_tick          ; F00D 7f6162
        LDA    fx0b_pitch               ; F010 b66165
        CMPA   #$0A                     ; F013 810a  미끄러짐의 하한
        BLE    loc_F01E                 ; F015 2f07
        DECA                            ; F017 4a  한 단계 아래로
        STA    fx0b_pitch               ; F018 b76165
        JSR    ym_set_semitone          ; F01B bdf3c3  새 음높이, 보이스는 계속 울림
loc_F01E
        INC    fx0b_wob_tick            ; F01E 7c6163
        LDA    fx0b_wob_tick            ; F021 b66163
        CMPA   #$02                     ; F024 8102  2틱마다: 떨림
        BNE    loc_F041                 ; F026 2619
        CLR    fx0b_wob_tick            ; F028 7f6163
        INC    fx0b_wob_idx             ; F02B 7c6166  표의 다음 항목
        LDB    fx0b_wob_idx             ; F02E f66166
        ANDB   #$7F                     ; F031 c47f  128단계짜리 표
        LDX    #rnd_semitones           ; F033 8ef493
        LDA    fx0b_pitch               ; F036 b66165
        ADDA   B,X                      ; F039 ab85  부호 있는 변화량, 변수에 보관
        STA    fx0b_pitch               ; F03B b76165
        JSR    ym_set_semitone          ; F03E bdf3c3  새 음높이, 보이스는 계속 울림
loc_F041
        RTS                             ; F041 39

* 사운드 $0A 의 음색 데이터: 오른쪽, 피드백 5, 연결 5 = 캐리어 3개
fx_0a_patch
        FCB    $AD,$00,$00,$31,$10,$1F,$08,$07,$09,$50,$00,$DF,$06,$06,$19,$20,$00,$5F,$09,$06,$19,$70,$00,$9F,$86,$01,$29 ; F042

* 사운드 $0A : 오른쪽, 최대 832 틱( 1.67 초). A2 에서 시작, 감쇠 $0C . 음높이가 $0A 보다 높은 동안 16 틱마다 1단계 아래로. 2틱마다 떨림(표 rnd_semitones, 128 항목, 합 +0).
* 마지막 576틱에는 감쇠가 12틱마다 1씩 는다(약 $3B까지. 소리를 끝낼 한계 $70에는 이르지 않음). 음량 단계가 있는 틱에는 미끄러짐과 떨림이 쉰다.
* 메인 CPU 리스팅에서 사운드 테스트 목록 b2:6901 외에는 직접 요청을 찾지 못함
fx_0a_start
        LDU    #fx_0a_patch             ; F05D cef042  오른쪽, 연결 5
        JSR    ym_load_effect           ; F060 bd8474  키 오프, 음색 데이터를 채널에 씀
        LDD    #$0340                   ; F063 cc0340  832틱(1.67초)
        STD    fx0a_timer               ; F066 fd6158
        CLR    fx0a_glide_tick          ; F069 7f615a
        LDA    #$20                     ; F06C 8620  반음 32 = A2
        STA    fx0a_pitch               ; F06E b7615d
        JSR    ym_set_semitone          ; F071 bdf3c3
        CLR    fx0a_wob_tick            ; F074 7f615b
        CLR    fx0a_fade_tick           ; F077 7f615c
        LDA    #$0C                     ; F07A 860c  시작 감쇠 $0C
        STA    fx0a_atten               ; F07C b7615f  다음 단계용으로 보관
        LDB    #$05                     ; F07F c605  음색 데이터의 연결 5
        JSR    fx_set_level_side        ; F081 bde0de
        CLR    fx0a_wob_idx             ; F084 7f615e  표의 처음
        JSR    ym_key_on                ; F087 bd84e3
        LDU    #fx_0a_step              ; F08A cef090  다음 틱부터의 핸들러
        STU    ,Y                       ; F08D efa4
        RTS                             ; F08F 39
fx_0a_step
        LDX    fx0a_timer               ; F090 be6158  남은 틱
        LEAX   <<-1,X                   ; F093 301f  한 틱 감소
        STX    fx0a_timer               ; F095 bf6158
        BNE    loc_F09D                 ; F098 2603
        JMP    fx_end                   ; F09A 7ecb2d  시간이 다 됨
loc_F09D
        CMPX   #$0240                   ; F09D 8c0240  음량은 마지막 576틱에만 줄어듦
        BCC    loc_F0C3                 ; F0A0 2421
        INC    fx0a_fade_tick           ; F0A2 7c615c
        LDA    fx0a_fade_tick           ; F0A5 b6615c
        CMPA   #$0C                     ; F0A8 810c  12틱마다: 음량 단계
        BNE    loc_F0C3                 ; F0AA 2617
        CLR    fx0a_fade_tick           ; F0AC 7f615c
        LDA    fx0a_atten               ; F0AF b6615f
        ADDA   #$01                     ; F0B2 8b01  한 단계(0.75 dB) 작게
        CMPA   #$70                     ; F0B4 8170  너무 작음: 끝
        LBCC   fx_end                   ; F0B6 1024da73
        STA    fx0a_atten               ; F0BA b7615f  다음 단계용으로 보관
        LDB    #$05                     ; F0BD c605  음색 데이터의 연결 5
        JSR    fx_set_level_side        ; F0BF bde0de
        RTS                             ; F0C2 39
loc_F0C3
        INC    fx0a_glide_tick          ; F0C3 7c615a
        LDA    fx0a_glide_tick          ; F0C6 b6615a
        CMPA   #$10                     ; F0C9 8110  16틱마다: 미끄러짐
        BNE    loc_F0DE                 ; F0CB 2611
        CLR    fx0a_glide_tick          ; F0CD 7f615a
        LDA    fx0a_pitch               ; F0D0 b6615d
        CMPA   #$0A                     ; F0D3 810a  미끄러짐의 하한
        BLE    loc_F0DE                 ; F0D5 2f07
        DECA                            ; F0D7 4a  한 단계 아래로
        STA    fx0a_pitch               ; F0D8 b7615d
        JSR    ym_set_semitone          ; F0DB bdf3c3  새 음높이, 보이스는 계속 울림
loc_F0DE
        INC    fx0a_wob_tick            ; F0DE 7c615b
        LDA    fx0a_wob_tick            ; F0E1 b6615b
        CMPA   #$02                     ; F0E4 8102  2틱마다: 떨림
        BNE    loc_F101                 ; F0E6 2619
        CLR    fx0a_wob_tick            ; F0E8 7f615b
        INC    fx0a_wob_idx             ; F0EB 7c615e  표의 다음 항목
        LDB    fx0a_wob_idx             ; F0EE f6615e
        ANDB   #$7F                     ; F0F1 c47f  128단계짜리 표
        LDX    #rnd_semitones           ; F0F3 8ef493
        LDA    fx0a_pitch               ; F0F6 b6615d
        ADDA   B,X                      ; F0F9 ab85  부호 있는 변화량, 변수에 보관
        STA    fx0a_pitch               ; F0FB b7615d
        JSR    ym_set_semitone          ; F0FE bdf3c3  새 음높이, 보이스는 계속 울림
loc_F101
        RTS                             ; F101 39

* 사운드 $09의 음색 데이터: 양쪽, 피드백 4, 연결 0 = 캐리어 1개(C2)
fx_09_patch
        FCB    $E0,$00,$00,$00,$10,$DF,$04,$42,$25,$73,$18,$5F,$08,$00,$C5,$31,$18,$10,$1F,$02,$25,$00,$10,$5F,$18,$0B,$05 ; F102

* 사운드 $09 : 양쪽. 1부: A2 에서 16 틱, 그중 8틱에서 감쇠가 4씩 는다(0에서 $20 까지). 2부, 새 키 온 없음: F3 을 최대 레벨로 8틱, 그 뒤 21 틱짜리 13 단계, 단계마다 1 작게, 5/8반음 낮게(297 틱, 0.59 초).
* 메인 CPU가 F0FB 에서 요청. 게임에서: 적 탄 종류 1
fx_09_start
        LDU    #fx_09_patch             ; F11D cef102  양쪽, 연결 0
        JSR    ym_load_effect           ; F120 bd8474  키 오프, 음색 데이터를 채널에 씀
        LDD    #$0800                   ; F123 cc0800  A2
        JSR    ym_set_pitch             ; F126 bd850c
        LDD    #$0000                   ; F129 cc0000  감쇠 $00, 연결 0
        STA    fx09_atten               ; F12C b76154  다음 단계용으로 보관
        JSR    ym_set_level             ; F12F bdf3e5
        LDD    #$180E                   ; F132 cc180e  첫 구간 24 틱, 구간 14 개
        STD    fx09_tick                ; F135 fd6150
        LDU    #fx_09_step1             ; F138 cef140  다음 틱부터의 핸들러
        STU    ,Y                       ; F13B efa4
        JMP    ym_key_on                ; F13D 7e84e3
fx_09_step1
        DEC    fx09_tick                ; F140 7a6150
        LDA    fx09_tick                ; F143 b66150
        CMPA   #$08                     ; F146 8108  $17 부터 9까지: 1부
        BHI    loc_F18C                 ; F148 2242
        LDU    #fx_09_step2             ; F14A cef161  다음 틱부터의 핸들러
        STU    ,Y                       ; F14D efa4
        LDD    #$0A00                   ; F14F cc0a00  2부에는 새 키 온 없음
        STD    fx09_pitch               ; F152 fd6152
        JSR    ym_set_pitch             ; F155 bd850c  새 음높이, 보이스는 계속 울림
        LDD    #$0000                   ; F158 cc0000  감쇠 $00, 연결 0
        STA    fx09_atten               ; F15B b76154  다음 단계용으로 보관
        JMP    ym_set_level             ; F15E 7ef3e5  최대 레벨로 되돌림
fx_09_step2
        DEC    fx09_tick                ; F161 7a6150
        LBNE   fx_rts_c                 ; F164 10260036  아직 이 단계
        DEC    fx09_repeats             ; F168 7a6151
        LBEQ   fx_end                   ; F16B 1027d9be  13 단계 끝남
        LDA    #$15                     ; F16F 8615  단계당 21틱
        STA    fx09_tick                ; F171 b76150
        LDA    fx09_atten               ; F174 b66154
        ADDA   #$01                     ; F177 8b01  1단계 작게
        STA    fx09_atten               ; F179 b76154  다음 단계용으로 보관
        CLRB                            ; F17C 5f  음색 데이터의 연결 0
        JSR    ym_set_level             ; F17D bdf3e5
        LDD    fx09_pitch               ; F180 fc6152
        ADDD   #$FFD8                   ; F183 c3ffd8  -40/64 반음
        STD    fx09_pitch               ; F186 fd6152
        JMP    ym_set_pitch             ; F189 7e850c  새 음높이, 보이스는 계속 울림
loc_F18C
        BITA   #$02                     ; F18C 8502  네 틱마다 두 틱
        LBEQ   fx_rts_c                 ; F18E 1027000c
        LDA    fx09_atten               ; F192 b66154
        ADDA   #$04                     ; F195 8b04  4단계(3 dB) 작게
        STA    fx09_atten               ; F197 b76154  다음 단계용으로 보관
        CLRB                            ; F19A 5f  음색 데이터의 연결 0
        JSR    ym_set_level             ; F19B bdf3e5
fx_rts_c
        RTS                             ; F19E 39

* 사운드 $08의 음색 데이터: 왼쪽, 피드백 4, 연결 0 = 캐리어 1개(C2)
fx_08_patch
        FCB    $60,$00,$00,$00,$10,$DF,$04,$42,$25,$73,$18,$5F,$08,$00,$C5,$31,$18,$10,$1F,$02,$25,$00,$10,$5F,$18,$0B,$05 ; F19F

* 사운드 $08 : 왼쪽. 1부: A2 에서 16 틱, 그중 8틱에서 감쇠가 4씩 는다(0에서 $20 까지). 2부, 새 키 온 없음: F3 을 최대 레벨로 8틱, 그 뒤 21 틱짜리 13 단계, 단계마다 1 작게, 5/8반음 낮게(297 틱, 0.59 초).
* 메인 CPU 리스팅에서 사운드 테스트 목록 b2:6901 외에는 직접 요청을 찾지 못함
fx_08_start
        LDU    #fx_08_patch             ; F1BA cef19f  왼쪽, 연결 0
        JSR    ym_load_effect           ; F1BD bd8474  키 오프, 음색 데이터를 채널에 씀
        LDD    #$0800                   ; F1C0 cc0800  A2
        JSR    ym_set_pitch             ; F1C3 bd850c
        LDD    #$0000                   ; F1C6 cc0000  감쇠 $00, 연결 0
        STA    fx08_atten               ; F1C9 b7614c  다음 단계용으로 보관
        JSR    fx_set_level_side        ; F1CC bde0de
        LDD    #$180E                   ; F1CF cc180e  첫 구간 24 틱, 구간 14 개
        STD    fx08_tick                ; F1D2 fd6148
        LDU    #fx_08_step1             ; F1D5 cef1dd  다음 틱부터의 핸들러
        STU    ,Y                       ; F1D8 efa4
        JMP    ym_key_on                ; F1DA 7e84e3
fx_08_step1
        DEC    fx08_tick                ; F1DD 7a6148
        LDA    fx08_tick                ; F1E0 b66148
        CMPA   #$08                     ; F1E3 8108  $17 부터 9까지: 1부
        BHI    loc_F229                 ; F1E5 2242
        LDU    #fx_08_step2             ; F1E7 cef1fe  다음 틱부터의 핸들러
        STU    ,Y                       ; F1EA efa4
        LDD    #$0A00                   ; F1EC cc0a00  2부에는 새 키 온 없음
        STD    fx08_pitch               ; F1EF fd614a
        JSR    ym_set_pitch             ; F1F2 bd850c  새 음높이, 보이스는 계속 울림
        LDD    #$0000                   ; F1F5 cc0000  감쇠 $00, 연결 0
        STA    fx08_atten               ; F1F8 b7614c  다음 단계용으로 보관
        JMP    fx_set_level_side        ; F1FB 7ee0de  최대 레벨로 되돌림
fx_08_step2
        DEC    fx08_tick                ; F1FE 7a6148
        LBNE   fx_rts_c                 ; F201 1026ff99  아직 이 단계
        DEC    fx08_repeats             ; F205 7a6149
        LBEQ   fx_end                   ; F208 1027d921  13 단계 끝남
        LDA    #$15                     ; F20C 8615  단계당 21틱
        STA    fx08_tick                ; F20E b76148
        LDA    fx08_atten               ; F211 b6614c
        ADDA   #$01                     ; F214 8b01  1단계 작게
        STA    fx08_atten               ; F216 b7614c  다음 단계용으로 보관
        CLRB                            ; F219 5f  음색 데이터의 연결 0
        JSR    fx_set_level_side        ; F21A bde0de
        LDD    fx08_pitch               ; F21D fc614a
        ADDD   #$FFD8                   ; F220 c3ffd8  -40/64 반음
        STD    fx08_pitch               ; F223 fd614a
        JMP    ym_set_pitch             ; F226 7e850c  새 음높이, 보이스는 계속 울림
loc_F229
        BITA   #$02                     ; F229 8502  네 틱마다 두 틱
        LBEQ   fx_rts_c                 ; F22B 1027ff6f
        LDA    fx08_atten               ; F22F b6614c
        ADDA   #$04                     ; F232 8b04  4단계(3 dB) 작게
        STA    fx08_atten               ; F234 b7614c  다음 단계용으로 보관
        CLRB                            ; F237 5f  음색 데이터의 연결 0
        JMP    fx_set_level_side        ; F238 7ee0de

* 사운드 $07의 음색 데이터: 오른쪽, 피드백 4, 연결 0 = 캐리어 1개(C2)
fx_07_patch
        FCB    $A0,$00,$00,$00,$10,$DF,$04,$42,$25,$73,$18,$5F,$08,$00,$C5,$31,$18,$10,$1F,$02,$25,$00,$10,$5F,$18,$0B,$05 ; F23B

* 사운드 $07 : 오른쪽. 1부: A2 에서 16 틱, 그중 8틱에서 감쇠가 4씩 는다(0에서 $20 까지). 2부, 새 키 온 없음: F3 을 최대 레벨로 8틱, 그 뒤 21 틱짜리 13 단계, 단계마다 1 작게, 5/8반음 낮게(297 틱, 0.59 초).
* 메인 CPU가 AD52 에서 요청. 게임에서: 보병 유형 C, 약점 명중 검사( $09 의 오른쪽 버전)
fx_07_start
        LDU    #fx_07_patch             ; F256 cef23b  오른쪽, 연결 0
        JSR    ym_load_effect           ; F259 bd8474  키 오프, 음색 데이터를 채널에 씀
        LDD    #$0800                   ; F25C cc0800  A2
        JSR    ym_set_pitch             ; F25F bd850c
        LDD    #$0000                   ; F262 cc0000  감쇠 $00, 연결 0
        STA    fx07_atten               ; F265 b76144  다음 단계용으로 보관
        JSR    fx_set_level_side        ; F268 bde0de
        LDD    #$180E                   ; F26B cc180e  첫 구간 24 틱, 구간 14 개
        STD    fx07_tick                ; F26E fd6140
        LDU    #fx_07_step1             ; F271 cef279  다음 틱부터의 핸들러
        STU    ,Y                       ; F274 efa4
        JMP    ym_key_on                ; F276 7e84e3
fx_07_step1
        DEC    fx07_tick                ; F279 7a6140
        LDA    fx07_tick                ; F27C b66140
        CMPA   #$08                     ; F27F 8108  $17 부터 9까지: 1부
        BHI    loc_F2C5                 ; F281 2242
        LDU    #fx_07_step2             ; F283 cef29a  다음 틱부터의 핸들러
        STU    ,Y                       ; F286 efa4
        LDD    #$0A00                   ; F288 cc0a00  2부에는 새 키 온 없음
        STD    fx07_pitch               ; F28B fd6142
        JSR    ym_set_pitch             ; F28E bd850c  새 음높이, 보이스는 계속 울림
        LDD    #$0000                   ; F291 cc0000  감쇠 $00, 연결 0
        STA    fx07_atten               ; F294 b76144  다음 단계용으로 보관
        JMP    fx_set_level_side        ; F297 7ee0de  최대 레벨로 되돌림
fx_07_step2
        DEC    fx07_tick                ; F29A 7a6140
        LBNE   fx_rts_c                 ; F29D 1026fefd  아직 이 단계
        DEC    fx07_repeats             ; F2A1 7a6141
        LBEQ   fx_end                   ; F2A4 1027d885  13 단계 끝남
        LDA    #$15                     ; F2A8 8615  단계당 21틱
        STA    fx07_tick                ; F2AA b76140
        LDA    fx07_atten               ; F2AD b66144
        ADDA   #$01                     ; F2B0 8b01  1단계 작게
        STA    fx07_atten               ; F2B2 b76144  다음 단계용으로 보관
        CLRB                            ; F2B5 5f  음색 데이터의 연결 0
        JSR    fx_set_level_side        ; F2B6 bde0de
        LDD    fx07_pitch               ; F2B9 fc6142
        ADDD   #$FFD8                   ; F2BC c3ffd8  -40/64 반음
        STD    fx07_pitch               ; F2BF fd6142
        JMP    ym_set_pitch             ; F2C2 7e850c  새 음높이, 보이스는 계속 울림
loc_F2C5
        BITA   #$02                     ; F2C5 8502  네 틱마다 두 틱
        LBEQ   fx_rts_c                 ; F2C7 1027fed3
        LDA    fx07_atten               ; F2CB b66144
        ADDA   #$04                     ; F2CE 8b04  4단계(3 dB) 작게
        STA    fx07_atten               ; F2D0 b76144  다음 단계용으로 보관
        CLRB                            ; F2D3 5f  음색 데이터의 연결 0
        JMP    fx_set_level_side        ; F2D4 7ee0de
