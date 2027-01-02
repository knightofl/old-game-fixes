* fx_triples_right - 시작 주소 $E7E0
* 오른쪽에서 울리는 효과음 묶음.

* 사운드 $2B의 음색 데이터: 오른쪽, 피드백 7, 연결 0 = 캐리어 1개(C2)
fx_2b_patch
        FCB    $B8,$00,$00,$44,$0A,$1F,$9F,$C0,$B0,$20,$0C,$10,$90,$80,$02,$50,$10,$1A,$90,$00,$32,$70,$00,$1F,$90,$00,$0F ; E7E0

* 사운드 $2B: 오른쪽, 최대 1232틱(2.47초). C#2에서 시작, 감쇠 $03. 음높이가 $0A보다 높은 동안 30틱마다 1단계 아래로. 2틱마다 떨림(표 rnd_semitones, 128항목, 합 +0).
* 마지막 1000틱에는 감쇠가 36틱마다 1씩 는다(약 $1E까지. 소리를 끝낼 한계 $70에는 이르지 않음). 음량 단계가 있는 틱에는 미끄러짐과 떨림이 쉰다.
* 메인 CPU 리스팅에서 사운드 테스트 목록 b2:6901 외에는 직접 요청을 찾지 못함
fx_2b_start
        LDU    #fx_2b_patch             ; E7FB cee7e0  오른쪽, 연결 0
        JSR    ym_load_effect           ; E7FE bd8474  키 오프, 음색 데이터를 채널에 씀
        LDD    #$04D0                   ; E801 cc04d0  1232틱(2.47초)
        STD    fx2b_timer               ; E804 fd6248
        CLR    fx2b_glide_tick          ; E807 7f624a
        LDA    #$20                     ; E80A 8620  음 C#2
        STA    fx2b_pitch               ; E80C b7624d
        JSR    ym_set_note              ; E80F bdf39d
        CLR    fx2b_wob_tick            ; E812 7f624b
        CLR    fx2b_fade_tick           ; E815 7f624c
        LDA    #$03                     ; E818 8603  시작 감쇠 $03
        STA    fx2b_atten               ; E81A b7624f  다음 단계용으로 보관
        LDB    #$00                     ; E81D c600  음색 데이터의 연결 0
        JSR    fx_set_level_side        ; E81F bde0de
        CLR    fx2b_wob_idx             ; E822 7f624e  표의 처음
        JSR    ym_key_on                ; E825 bd84e3
        LDU    #fx_2b_step              ; E828 cee82e  다음 틱부터의 핸들러
        STU    ,Y                       ; E82B efa4
        RTS                             ; E82D 39
fx_2b_step
        LDX    fx2b_timer               ; E82E be6248  남은 틱
        LEAX   <<-1,X                   ; E831 301f  한 틱 감소
        STX    fx2b_timer               ; E833 bf6248
        BNE    loc_E83B                 ; E836 2603
        LBRA   fx_end_right             ; E838 1604ae  시간이 다 됨
loc_E83B
        CMPX   #$03E8                   ; E83B 8c03e8  음량은 마지막 1000틱에만 줄어듦
        BCC    loc_E861                 ; E83E 2421
        INC    fx2b_fade_tick           ; E840 7c624c
        LDA    fx2b_fade_tick           ; E843 b6624c
        CMPA   #$24                     ; E846 8124  36틱마다: 음량 단계
        BNE    loc_E861                 ; E848 2617
        CLR    fx2b_fade_tick           ; E84A 7f624c
        LDA    fx2b_atten               ; E84D b6624f
        ADDA   #$01                     ; E850 8b01  한 단계(0.75 dB) 작게
        CMPA   #$70                     ; E852 8170  너무 작음: 끝
        LBCC   fx_end_right             ; E854 10240491
        STA    fx2b_atten               ; E858 b7624f  다음 단계용으로 보관
        LDB    #$00                     ; E85B c600  음색 데이터의 연결 0
        JSR    fx_set_level_side        ; E85D bde0de
        RTS                             ; E860 39
loc_E861
        INC    fx2b_glide_tick          ; E861 7c624a
        LDA    fx2b_glide_tick          ; E864 b6624a
        CMPA   #$1E                     ; E867 811e  30틱마다: 미끄러짐
        BNE    loc_E87C                 ; E869 2611
        CLR    fx2b_glide_tick          ; E86B 7f624a
        LDA    fx2b_pitch               ; E86E b6624d
        CMPA   #$0A                     ; E871 810a  미끄러짐의 하한
        BLE    loc_E87C                 ; E873 2f07
        DECA                            ; E875 4a  한 단계 아래로
        STA    fx2b_pitch               ; E876 b7624d
        JSR    ym_set_note              ; E879 bdf39d  새 음높이, 보이스는 계속 울림
loc_E87C
        INC    fx2b_wob_tick            ; E87C 7c624b
        LDA    fx2b_wob_tick            ; E87F b6624b
        CMPA   #$02                     ; E882 8102  2틱마다: 떨림
        BNE    loc_E89F                 ; E884 2619
        CLR    fx2b_wob_tick            ; E886 7f624b
        INC    fx2b_wob_idx             ; E889 7c624e  표의 다음 항목
        LDB    fx2b_wob_idx             ; E88C f6624e
        ANDB   #$7F                     ; E88F c47f  128단계짜리 표
        LDX    #rnd_semitones           ; E891 8ef493
        LDA    fx2b_pitch               ; E894 b6624d
        ADDA   B,X                      ; E897 ab85  부호 있는 변화량, 변수에 보관
        STA    fx2b_pitch               ; E899 b7624d
        JSR    ym_set_note              ; E89C bdf39d  새 음높이, 보이스는 계속 울림
loc_E89F
        RTS                             ; E89F 39

* 사운드 $28의 음색 데이터: 오른쪽, 피드백 7, 연결 2 = 캐리어 1개(C2)
fx_28_patch
        FCB    $BA,$00,$00,$4C,$00,$18,$9F,$C0,$B0,$20,$0A,$10,$90,$80,$04,$52,$10,$16,$90,$00,$34,$70,$00,$12,$90,$00,$03 ; E8A0

* 사운드 $28: 오른쪽, 최대 1024틱(2.05초). D3에서 시작, 감쇠 $06. 음높이가 $10보다 높은 동안 10틱마다 1단계 아래로. 틱마다 떨림(표 rnd_semitones, 128항목, 합 +0).
* 마지막 640틱에는 감쇠가 16틱마다 1씩 는다(약 $2D까지. 소리를 끝낼 한계 $40에는 이르지 않음). 음량 단계가 있는 틱에는 미끄러짐과 떨림이 쉰다.
* 메인 CPU가 D1E5 에서 요청. 게임에서: 적이 죽음, 화면의 오른쪽 절반
fx_28_start
        LDU    #fx_28_patch             ; E8BB cee8a0  오른쪽, 연결 2
        JSR    ym_load_effect           ; E8BE bd8474  키 오프, 음색 데이터를 채널에 씀
        LDD    #$0400                   ; E8C1 cc0400  1024틱(2.05초)
        STD    fx28_timer               ; E8C4 fd6230
        CLR    fx28_glide_tick          ; E8C7 7f6232
        LDA    #$31                     ; E8CA 8631  음 D3
        STA    fx28_pitch               ; E8CC b76235
        JSR    ym_set_note              ; E8CF bdf39d
        CLR    fx28_wob_tick            ; E8D2 7f6233
        CLR    fx28_fade_tick           ; E8D5 7f6234
        LDA    #$06                     ; E8D8 8606  시작 감쇠 $06
        STA    fx28_atten               ; E8DA b76237  다음 단계용으로 보관
        LDB    #$02                     ; E8DD c602  음색 데이터의 연결 2
        JSR    fx_set_level_side        ; E8DF bde0de
        CLR    fx28_wob_idx             ; E8E2 7f6236  표의 처음
        JSR    ym_key_on                ; E8E5 bd84e3
        LDU    #fx_28_step              ; E8E8 cee8ee  다음 틱부터의 핸들러
        STU    ,Y                       ; E8EB efa4
        RTS                             ; E8ED 39
fx_28_step
        LDX    fx28_timer               ; E8EE be6230  남은 틱
        LEAX   <<-1,X                   ; E8F1 301f  한 틱 감소
        STX    fx28_timer               ; E8F3 bf6230
        BNE    loc_E8FB                 ; E8F6 2603
        JMP    fx_end_right             ; E8F8 7eece9  시간이 다 됨
loc_E8FB
        CMPX   #$0280                   ; E8FB 8c0280  음량은 마지막 640틱에만 줄어듦
        BCC    loc_E921                 ; E8FE 2421
        INC    fx28_fade_tick           ; E900 7c6234
        LDA    fx28_fade_tick           ; E903 b66234
        CMPA   #$10                     ; E906 8110  16틱마다: 음량 단계
        BNE    loc_E921                 ; E908 2617
        CLR    fx28_fade_tick           ; E90A 7f6234
        LDA    fx28_atten               ; E90D b66237
        ADDA   #$01                     ; E910 8b01  한 단계(0.75 dB) 작게
        CMPA   #$40                     ; E912 8140  너무 작음: 끝
        LBCC   fx_end_right             ; E914 102403d1
        STA    fx28_atten               ; E918 b76237  다음 단계용으로 보관
        LDB    #$02                     ; E91B c602  음색 데이터의 연결 2
        JSR    fx_set_level_side        ; E91D bde0de
        RTS                             ; E920 39
loc_E921
        INC    fx28_glide_tick          ; E921 7c6232
        LDA    fx28_glide_tick          ; E924 b66232
        CMPA   #$0A                     ; E927 810a  10틱마다: 미끄러짐
        BNE    loc_E93C                 ; E929 2611
        CLR    fx28_glide_tick          ; E92B 7f6232
        LDA    fx28_pitch               ; E92E b66235
        CMPA   #$10                     ; E931 8110  미끄러짐의 하한
        BLE    loc_E93C                 ; E933 2f07
        DECA                            ; E935 4a  한 단계 아래로
        STA    fx28_pitch               ; E936 b76235
        JSR    ym_set_note              ; E939 bdf39d  새 음높이, 보이스는 계속 울림
loc_E93C
        INC    fx28_wob_tick            ; E93C 7c6233
        LDA    fx28_wob_tick            ; E93F b66233
        CMPA   #$01                     ; E942 8101  틱마다: 떨림
        BNE    loc_E95F                 ; E944 2619
        CLR    fx28_wob_tick            ; E946 7f6233
        INC    fx28_wob_idx             ; E949 7c6236  표의 다음 항목
        LDB    fx28_wob_idx             ; E94C f66236
        ANDB   #$7F                     ; E94F c47f  128단계짜리 표
        LDX    #rnd_semitones           ; E951 8ef493
        LDA    fx28_pitch               ; E954 b66235
        ADDA   B,X                      ; E957 ab85  부호 있는 변화량, 변수에 보관
        STA    fx28_pitch               ; E959 b76235
        JSR    ym_set_note              ; E95C bdf39d  새 음높이, 보이스는 계속 울림
loc_E95F
        RTS                             ; E95F 39

* 사운드 $25의 음색 데이터: 오른쪽, 피드백 0, 연결 2 = 캐리어 1개(C2)
fx_25_patch
        FCB    $82,$00,$00,$40,$00,$18,$9F,$C0,$B0,$21,$10,$12,$90,$80,$04,$15,$12,$1B,$90,$00,$34,$70,$00,$12,$90,$00,$03 ; E960

* 사운드 $25: 오른쪽, 최대 832틱(1.67초). E4에서 시작, 감쇠 $0B. 음높이가 $10보다 높은 동안 8틱마다 1단계 아래로. 틱마다 떨림(표 rnd_semitones, 128항목, 합 +0).
* 마지막 576틱에는 감쇠가 16틱마다 1씩 는다(약 $2E까지. 소리를 끝낼 한계 $40에는 이르지 않음). 음량 단계가 있는 틱에는 미끄러짐과 떨림이 쉰다.
* 메인 CPU 리스팅에서 사운드 테스트 목록 b2:6901 외에는 직접 요청을 찾지 못함
fx_25_start
        LDU    #fx_25_patch             ; E97B cee960  오른쪽, 연결 2
        JSR    ym_load_effect           ; E97E bd8474  키 오프, 음색 데이터를 채널에 씀
        LDD    #$0340                   ; E981 cc0340  832틱(1.67초)
        STD    fx25_timer               ; E984 fd6218
        CLR    fx25_glide_tick          ; E987 7f621a
        LDA    #$3F                     ; E98A 863f  음 E4
        STA    fx25_pitch               ; E98C b7621d
        JSR    ym_set_note              ; E98F bdf39d
        CLR    fx25_wob_tick            ; E992 7f621b
        CLR    fx25_fade_tick           ; E995 7f621c
        LDA    #$0B                     ; E998 860b  시작 감쇠 $0B
        STA    fx25_atten               ; E99A b7621f  다음 단계용으로 보관
        LDB    #$02                     ; E99D c602  음색 데이터의 연결 2
        JSR    fx_set_level_side        ; E99F bde0de
        CLR    fx25_wob_idx             ; E9A2 7f621e  표의 처음
        JSR    ym_key_on                ; E9A5 bd84e3
        LDU    #fx_25_step              ; E9A8 cee9ae  다음 틱부터의 핸들러
        STU    ,Y                       ; E9AB efa4
        RTS                             ; E9AD 39
fx_25_step
        LDX    fx25_timer               ; E9AE be6218  남은 틱
        LEAX   <<-1,X                   ; E9B1 301f  한 틱 감소
        STX    fx25_timer               ; E9B3 bf6218
        BNE    loc_E9BB                 ; E9B6 2603
        JMP    fx_end_right             ; E9B8 7eece9  시간이 다 됨
loc_E9BB
        CMPX   #$0240                   ; E9BB 8c0240  음량은 마지막 576틱에만 줄어듦
        BCC    loc_E9E1                 ; E9BE 2421
        INC    fx25_fade_tick           ; E9C0 7c621c
        LDA    fx25_fade_tick           ; E9C3 b6621c
        CMPA   #$10                     ; E9C6 8110  16틱마다: 음량 단계
        BNE    loc_E9E1                 ; E9C8 2617
        CLR    fx25_fade_tick           ; E9CA 7f621c
        LDA    fx25_atten               ; E9CD b6621f
        ADDA   #$01                     ; E9D0 8b01  한 단계(0.75 dB) 작게
        CMPA   #$40                     ; E9D2 8140  너무 작음: 끝
        LBCC   fx_end_right             ; E9D4 10240311
        STA    fx25_atten               ; E9D8 b7621f  다음 단계용으로 보관
        LDB    #$02                     ; E9DB c602  음색 데이터의 연결 2
        JSR    fx_set_level_side        ; E9DD bde0de
        RTS                             ; E9E0 39
loc_E9E1
        INC    fx25_glide_tick          ; E9E1 7c621a
        LDA    fx25_glide_tick          ; E9E4 b6621a
        CMPA   #$08                     ; E9E7 8108  8틱마다: 미끄러짐
        BNE    loc_E9FC                 ; E9E9 2611
        CLR    fx25_glide_tick          ; E9EB 7f621a
        LDA    fx25_pitch               ; E9EE b6621d
        CMPA   #$10                     ; E9F1 8110  미끄러짐의 하한
        BLE    loc_E9FC                 ; E9F3 2f07
        DECA                            ; E9F5 4a  한 단계 아래로
        STA    fx25_pitch               ; E9F6 b7621d
        JSR    ym_set_note              ; E9F9 bdf39d  새 음높이, 보이스는 계속 울림
loc_E9FC
        INC    fx25_wob_tick            ; E9FC 7c621b
        LDA    fx25_wob_tick            ; E9FF b6621b
        CMPA   #$01                     ; EA02 8101  틱마다: 떨림
        BNE    loc_EA1F                 ; EA04 2619
        CLR    fx25_wob_tick            ; EA06 7f621b
        INC    fx25_wob_idx             ; EA09 7c621e  표의 다음 항목
        LDB    fx25_wob_idx             ; EA0C f6621e
        ANDB   #$7F                     ; EA0F c47f  128단계짜리 표
        LDX    #rnd_semitones           ; EA11 8ef493
        LDA    fx25_pitch               ; EA14 b6621d
        ADDA   B,X                      ; EA17 ab85  부호 있는 변화량, 변수에 보관
        STA    fx25_pitch               ; EA19 b7621d
        JSR    ym_set_note              ; EA1C bdf39d  새 음높이, 보이스는 계속 울림
loc_EA1F
        RTS                             ; EA1F 39

* 사운드 $22의 음색 데이터: 오른쪽, 피드백 7, 연결 0 = 캐리어 1개(C2)
fx_22_patch
        FCB    $B8,$00,$00,$44,$0A,$1F,$9F,$C0,$B0,$20,$0C,$10,$90,$80,$02,$50,$10,$1A,$90,$00,$32,$70,$00,$1F,$90,$00,$0F ; EA20

* 사운드 $22: 오른쪽, 최대 1232틱(2.47초). C#2에서 시작, 감쇠 $03. 음높이가 $0A보다 높은 동안 30틱마다 1단계 아래로. 2틱마다 떨림(표 rnd_semitones, 128항목, 합 +0).
* 마지막 1000틱에는 감쇠가 36틱마다 1씩 는다(약 $1E까지. 소리를 끝낼 한계 $70에는 이르지 않음). 음량 단계가 있는 틱에는 미끄러짐과 떨림이 쉰다.
* 메인 CPU가 D1FE 에서 요청. 게임에서: 보스 부품의 폭발, 오른쪽
fx_22_start
        LDU    #fx_22_patch             ; EA3B ceea20  오른쪽, 연결 0
        JSR    ym_load_effect           ; EA3E bd8474  키 오프, 음색 데이터를 채널에 씀
        LDD    #$04D0                   ; EA41 cc04d0  1232틱(2.47초)
        STD    fx22_timer               ; EA44 fd6200
        CLR    fx22_glide_tick          ; EA47 7f6202
        LDA    #$20                     ; EA4A 8620  음 C#2
        STA    fx22_pitch               ; EA4C b76205
        JSR    ym_set_note              ; EA4F bdf39d
        CLR    fx22_wob_tick            ; EA52 7f6203
        CLR    fx22_fade_tick           ; EA55 7f6204
        LDA    #$03                     ; EA58 8603  시작 감쇠 $03
        STA    fx22_atten               ; EA5A b76207  다음 단계용으로 보관
        LDB    #$00                     ; EA5D c600  음색 데이터의 연결 0
        JSR    fx_set_level_side        ; EA5F bde0de
        CLR    fx22_wob_idx             ; EA62 7f6206  표의 처음
        JSR    ym_key_on                ; EA65 bd84e3
        LDU    #fx_22_step              ; EA68 ceea6e  다음 틱부터의 핸들러
        STU    ,Y                       ; EA6B efa4
        RTS                             ; EA6D 39
fx_22_step
        LDX    fx22_timer               ; EA6E be6200  남은 틱
        LEAX   <<-1,X                   ; EA71 301f  한 틱 감소
        STX    fx22_timer               ; EA73 bf6200
        BNE    loc_EA7B                 ; EA76 2603
        LBRA   fx_end_right             ; EA78 16026e  시간이 다 됨
loc_EA7B
        CMPX   #$03E8                   ; EA7B 8c03e8  음량은 마지막 1000틱에만 줄어듦
        BCC    loc_EAA1                 ; EA7E 2421
        INC    fx22_fade_tick           ; EA80 7c6204
        LDA    fx22_fade_tick           ; EA83 b66204
        CMPA   #$24                     ; EA86 8124  36틱마다: 음량 단계
        BNE    loc_EAA1                 ; EA88 2617
        CLR    fx22_fade_tick           ; EA8A 7f6204
        LDA    fx22_atten               ; EA8D b66207
        ADDA   #$01                     ; EA90 8b01  한 단계(0.75 dB) 작게
        CMPA   #$70                     ; EA92 8170  너무 작음: 끝
        LBCC   fx_end_right             ; EA94 10240251
        STA    fx22_atten               ; EA98 b76207  다음 단계용으로 보관
        LDB    #$00                     ; EA9B c600  음색 데이터의 연결 0
        JSR    fx_set_level_side        ; EA9D bde0de
        RTS                             ; EAA0 39
loc_EAA1
        INC    fx22_glide_tick          ; EAA1 7c6202
        LDA    fx22_glide_tick          ; EAA4 b66202
        CMPA   #$1E                     ; EAA7 811e  30틱마다: 미끄러짐
        BNE    loc_EABC                 ; EAA9 2611
        CLR    fx22_glide_tick          ; EAAB 7f6202
        LDA    fx22_pitch               ; EAAE b66205
        CMPA   #$0A                     ; EAB1 810a  미끄러짐의 하한
        BLE    loc_EABC                 ; EAB3 2f07
        DECA                            ; EAB5 4a  한 단계 아래로
        STA    fx22_pitch               ; EAB6 b76205
        JSR    ym_set_note              ; EAB9 bdf39d  새 음높이, 보이스는 계속 울림
loc_EABC
        INC    fx22_wob_tick            ; EABC 7c6203
        LDA    fx22_wob_tick            ; EABF b66203
        CMPA   #$02                     ; EAC2 8102  2틱마다: 떨림
        BNE    loc_EADF                 ; EAC4 2619
        CLR    fx22_wob_tick            ; EAC6 7f6203
        INC    fx22_wob_idx             ; EAC9 7c6206  표의 다음 항목
        LDB    fx22_wob_idx             ; EACC f66206
        ANDB   #$7F                     ; EACF c47f  128단계짜리 표
        LDX    #rnd_semitones           ; EAD1 8ef493
        LDA    fx22_pitch               ; EAD4 b66205
        ADDA   B,X                      ; EAD7 ab85  부호 있는 변화량, 변수에 보관
        STA    fx22_pitch               ; EAD9 b76205
        JSR    ym_set_note              ; EADC bdf39d  새 음높이, 보이스는 계속 울림
loc_EADF
        RTS                             ; EADF 39

* 사운드 $1F의 음색 데이터: 오른쪽, 피드백 7, 연결 2 = 캐리어 1개(C2)
fx_1f_patch
        FCB    $BA,$00,$00,$4C,$00,$18,$9F,$C0,$B0,$20,$0A,$10,$90,$80,$04,$52,$10,$16,$90,$00,$34,$70,$00,$12,$90,$00,$03 ; EAE0

* 사운드 $1F: 오른쪽, 최대 1024틱(2.05초). D3에서 시작, 감쇠 $06. 음높이가 $10보다 높은 동안 10틱마다 1단계 아래로. 틱마다 떨림(표 rnd_semitones, 128항목, 합 +0).
* 마지막 640틱에는 감쇠가 16틱마다 1씩 는다(약 $2D까지. 소리를 끝낼 한계 $40에는 이르지 않음). 음량 단계가 있는 틱에는 미끄러짐과 떨림이 쉰다.
* 메인 CPU가 D1F4 에서 요청. 게임에서: 폭발(사망음)
fx_1f_start
        LDU    #fx_1f_patch             ; EAFB ceeae0  오른쪽, 연결 2
        JSR    ym_load_effect           ; EAFE bd8474  키 오프, 음색 데이터를 채널에 씀
        LDD    #$0400                   ; EB01 cc0400  1024틱(2.05초)
        STD    fx1f_timer               ; EB04 fd61e8
        CLR    fx1f_glide_tick          ; EB07 7f61ea
        LDA    #$31                     ; EB0A 8631  음 D3
        STA    fx1f_pitch               ; EB0C b761ed
        JSR    ym_set_note              ; EB0F bdf39d
        CLR    fx1f_wob_tick            ; EB12 7f61eb
        CLR    fx1f_fade_tick           ; EB15 7f61ec
        LDA    #$06                     ; EB18 8606  시작 감쇠 $06
        STA    fx1f_atten               ; EB1A b761ef  다음 단계용으로 보관
        LDB    #$02                     ; EB1D c602  음색 데이터의 연결 2
        JSR    fx_set_level_side        ; EB1F bde0de
        CLR    fx1f_wob_idx             ; EB22 7f61ee  표의 처음
        JSR    ym_key_on                ; EB25 bd84e3
        LDU    #fx_1f_step              ; EB28 ceeb2e  다음 틱부터의 핸들러
        STU    ,Y                       ; EB2B efa4
        RTS                             ; EB2D 39
fx_1f_step
        LDX    fx1f_timer               ; EB2E be61e8  남은 틱
        LEAX   <<-1,X                   ; EB31 301f  한 틱 감소
        STX    fx1f_timer               ; EB33 bf61e8
        BNE    loc_EB3B                 ; EB36 2603
        JMP    fx_end_right             ; EB38 7eece9  시간이 다 됨
loc_EB3B
        CMPX   #$0280                   ; EB3B 8c0280  음량은 마지막 640틱에만 줄어듦
        BCC    loc_EB61                 ; EB3E 2421
        INC    fx1f_fade_tick           ; EB40 7c61ec
        LDA    fx1f_fade_tick           ; EB43 b661ec
        CMPA   #$10                     ; EB46 8110  16틱마다: 음량 단계
        BNE    loc_EB61                 ; EB48 2617
        CLR    fx1f_fade_tick           ; EB4A 7f61ec
        LDA    fx1f_atten               ; EB4D b661ef
        ADDA   #$01                     ; EB50 8b01  한 단계(0.75 dB) 작게
        CMPA   #$40                     ; EB52 8140  너무 작음: 끝
        LBCC   fx_end_right             ; EB54 10240191
        STA    fx1f_atten               ; EB58 b761ef  다음 단계용으로 보관
        LDB    #$02                     ; EB5B c602  음색 데이터의 연결 2
        JSR    fx_set_level_side        ; EB5D bde0de
        RTS                             ; EB60 39
loc_EB61
        INC    fx1f_glide_tick          ; EB61 7c61ea
        LDA    fx1f_glide_tick          ; EB64 b661ea
        CMPA   #$0A                     ; EB67 810a  10틱마다: 미끄러짐
        BNE    loc_EB7C                 ; EB69 2611
        CLR    fx1f_glide_tick          ; EB6B 7f61ea
        LDA    fx1f_pitch               ; EB6E b661ed
        CMPA   #$10                     ; EB71 8110  미끄러짐의 하한
        BLE    loc_EB7C                 ; EB73 2f07
        DECA                            ; EB75 4a  한 단계 아래로
        STA    fx1f_pitch               ; EB76 b761ed
        JSR    ym_set_note              ; EB79 bdf39d  새 음높이, 보이스는 계속 울림
loc_EB7C
        INC    fx1f_wob_tick            ; EB7C 7c61eb
        LDA    fx1f_wob_tick            ; EB7F b661eb
        CMPA   #$01                     ; EB82 8101  틱마다: 떨림
        BNE    loc_EB9F                 ; EB84 2619
        CLR    fx1f_wob_tick            ; EB86 7f61eb
        INC    fx1f_wob_idx             ; EB89 7c61ee  표의 다음 항목
        LDB    fx1f_wob_idx             ; EB8C f661ee
        ANDB   #$7F                     ; EB8F c47f  128단계짜리 표
        LDX    #rnd_semitones           ; EB91 8ef493
        LDA    fx1f_pitch               ; EB94 b661ed
        ADDA   B,X                      ; EB97 ab85  부호 있는 변화량, 변수에 보관
        STA    fx1f_pitch               ; EB99 b761ed
        JSR    ym_set_note              ; EB9C bdf39d  새 음높이, 보이스는 계속 울림
loc_EB9F
        RTS                             ; EB9F 39

* 사운드 $1C의 음색 데이터: 오른쪽, 피드백 0, 연결 2 = 캐리어 1개(C2)
fx_1c_patch
        FCB    $82,$00,$00,$40,$00,$18,$9F,$C0,$B0,$21,$10,$12,$90,$80,$04,$15,$12,$1B,$90,$00,$34,$70,$00,$12,$90,$00,$03 ; EBA0

* 사운드 $1C: 오른쪽, 최대 832틱(1.67초). E4에서 시작, 감쇠 $0B. 음높이가 $10보다 높은 동안 8틱마다 1단계 아래로. 틱마다 떨림(표 rnd_semitones, 128항목, 합 +0).
* 마지막 576틱에는 감쇠가 16틱마다 1씩 는다(약 $2E까지. 소리를 끝낼 한계 $40에는 이르지 않음). 음량 단계가 있는 틱에는 미끄러짐과 떨림이 쉰다.
* 메인 CPU 리스팅에서 사운드 테스트 목록 b2:6901 외에는 직접 요청을 찾지 못함
fx_1c_start
        LDU    #fx_1c_patch             ; EBBB ceeba0  오른쪽, 연결 2
        JSR    ym_load_effect           ; EBBE bd8474  키 오프, 음색 데이터를 채널에 씀
        LDD    #$0340                   ; EBC1 cc0340  832틱(1.67초)
        STD    fx1c_timer               ; EBC4 fd61d0
        CLR    fx1c_glide_tick          ; EBC7 7f61d2
        LDA    #$3F                     ; EBCA 863f  음 E4
        STA    fx1c_pitch               ; EBCC b761d5
        JSR    ym_set_note              ; EBCF bdf39d
        CLR    fx1c_wob_tick            ; EBD2 7f61d3
        CLR    fx1c_fade_tick           ; EBD5 7f61d4
        LDA    #$0B                     ; EBD8 860b  시작 감쇠 $0B
        STA    fx1c_atten               ; EBDA b761d7  다음 단계용으로 보관
        LDB    #$02                     ; EBDD c602  음색 데이터의 연결 2
        JSR    fx_set_level_side        ; EBDF bde0de
        CLR    fx1c_wob_idx             ; EBE2 7f61d6  표의 처음
        JSR    ym_key_on                ; EBE5 bd84e3
        LDU    #fx_1c_step              ; EBE8 ceebee  다음 틱부터의 핸들러
        STU    ,Y                       ; EBEB efa4
        RTS                             ; EBED 39
fx_1c_step
        LDX    fx1c_timer               ; EBEE be61d0  남은 틱
        LEAX   <<-1,X                   ; EBF1 301f  한 틱 감소
        STX    fx1c_timer               ; EBF3 bf61d0
        BNE    loc_EBFB                 ; EBF6 2603
        JMP    fx_end_right             ; EBF8 7eece9  시간이 다 됨
loc_EBFB
        CMPX   #$0240                   ; EBFB 8c0240  음량은 마지막 576틱에만 줄어듦
        BCC    loc_EC21                 ; EBFE 2421
        INC    fx1c_fade_tick           ; EC00 7c61d4
        LDA    fx1c_fade_tick           ; EC03 b661d4
        CMPA   #$10                     ; EC06 8110  16틱마다: 음량 단계
        BNE    loc_EC21                 ; EC08 2617
        CLR    fx1c_fade_tick           ; EC0A 7f61d4
        LDA    fx1c_atten               ; EC0D b661d7
        ADDA   #$01                     ; EC10 8b01  한 단계(0.75 dB) 작게
        CMPA   #$40                     ; EC12 8140  너무 작음: 끝
        LBCC   fx_end_right             ; EC14 102400d1
        STA    fx1c_atten               ; EC18 b761d7  다음 단계용으로 보관
        LDB    #$02                     ; EC1B c602  음색 데이터의 연결 2
        JSR    fx_set_level_side        ; EC1D bde0de
        RTS                             ; EC20 39
loc_EC21
        INC    fx1c_glide_tick          ; EC21 7c61d2
        LDA    fx1c_glide_tick          ; EC24 b661d2
        CMPA   #$08                     ; EC27 8108  8틱마다: 미끄러짐
        BNE    loc_EC3C                 ; EC29 2611
        CLR    fx1c_glide_tick          ; EC2B 7f61d2
        LDA    fx1c_pitch               ; EC2E b661d5
        CMPA   #$10                     ; EC31 8110  미끄러짐의 하한
        BLE    loc_EC3C                 ; EC33 2f07
        DECA                            ; EC35 4a  한 단계 아래로
        STA    fx1c_pitch               ; EC36 b761d5
        JSR    ym_set_note              ; EC39 bdf39d  새 음높이, 보이스는 계속 울림
loc_EC3C
        INC    fx1c_wob_tick            ; EC3C 7c61d3
        LDA    fx1c_wob_tick            ; EC3F b661d3
        CMPA   #$01                     ; EC42 8101  틱마다: 떨림
        BNE    loc_EC5F                 ; EC44 2619
        CLR    fx1c_wob_tick            ; EC46 7f61d3
        INC    fx1c_wob_idx             ; EC49 7c61d6  표의 다음 항목
        LDB    fx1c_wob_idx             ; EC4C f661d6
        ANDB   #$7F                     ; EC4F c47f  128단계짜리 표
        LDX    #rnd_semitones           ; EC51 8ef493
        LDA    fx1c_pitch               ; EC54 b661d5
        ADDA   B,X                      ; EC57 ab85  부호 있는 변화량, 변수에 보관
        STA    fx1c_pitch               ; EC59 b761d5
        JSR    ym_set_note              ; EC5C bdf39d  새 음높이, 보이스는 계속 울림
loc_EC5F
        RTS                             ; EC5F 39

* 사운드 $22 둘째 보이스의 음색 데이터: 오른쪽, 피드백 7, 연결 0 = 캐리어 1개(C2)
fx_22_second_patch
        FCB    $B8,$00,$00,$44,$0A,$1F,$9F,$C0,$B3,$20,$0C,$10,$90,$80,$02,$50,$10,$1A,$90,$00,$32,$70,$00,$1F,$90,$C0,$0F ; EC60

* 사운드 $22의 둘째 보이스, 오른쪽: 잦아드는 메아리. 128틱(0.26초) 기다린 뒤 129틱마다 음색 데이터를 다시 울리며 매번 3단계(2.25 dB) 작아진다: 8번, 감쇠 $08~$1D.
* 명령에 효과음 슬롯을 하나 더 줄 수 있었을 때 fx_table_part2 에서 시작된다. 한 번 울리는 동안의 미끄러짐과 떨림은 첫째 보이스와 같다.
fx_22_second_start
        LDD    #$0080                   ; EC7B cc0080  먼저 0.26 초 무음
        STD    fx22_second_timer        ; EC7E fd6300
        LDU    #fx_22_second_wait       ; EC81 ceec87  다음 틱부터의 핸들러
        STU    ,Y                       ; EC84 efa4  먼저 기다림
        RTS                             ; EC86 39
fx_22_second_wait
        LDX    fx22_second_timer        ; EC87 be6300  남은 틱
        LEAX   <<-1,X                   ; EC8A 301f  한 틱 감소
        STX    fx22_second_timer        ; EC8C bf6300
        BNE    loc_ECCC                 ; EC8F 263b
        LDU    #fx_22_second_begin      ; EC91 ceec97  다음 틱부터의 핸들러
        STU    ,Y                       ; EC94 efa4  한 틱 뒤 연속 타격 시작
        RTS                             ; EC96 39
fx_22_second_begin
        LDA    #$08                     ; EC97 8608  시작 감쇠 $08
        STA    fx22_second_atten        ; EC99 b76307  다음 단계용으로 보관
fx_22_second_burst
        LDU    #fx_22_second_patch      ; EC9C ceec60  오른쪽, 연결 0
        JSR    ym_load_effect           ; EC9F bd8474  키 오프, 음색 데이터를 채널에 씀
        LDD    #$0080                   ; ECA2 cc0080  타격당 128 틱
        STD    fx22_second_timer        ; ECA5 fd6300
        LDA    #$20                     ; ECA8 8620  음 C#2
        STA    fx22_second_pitch        ; ECAA b76305
        JSR    ym_set_note              ; ECAD bdf39d
        LDA    fx22_second_atten        ; ECB0 b66307
        LDB    #$00                     ; ECB3 c600  음색 데이터의 연결 0
        JSR    fx_set_level_side        ; ECB5 bde0de
        CLR    fx22_second_glide_tick   ; ECB8 7f6302
        CLR    fx22_second_wob_tick     ; ECBB 7f6303
        CLR    fx22_second_fade_tick    ; ECBE 7f6304
        CLR    fx22_second_wob_idx      ; ECC1 7f6306  표의 처음
        JSR    ym_key_on                ; ECC4 bd84e3
        LDU    #fx_22_second_step       ; ECC7 ceeccd  다음 틱부터의 핸들러
        STU    ,Y                       ; ECCA efa4
loc_ECCC
        RTS                             ; ECCC 39
fx_22_second_step
        LDX    fx22_second_timer        ; ECCD be6300  남은 틱
        LEAX   <<-1,X                   ; ECD0 301f  한 틱 감소
        STX    fx22_second_timer        ; ECD2 bf6300
        BNE    loc_ECEF                 ; ECD5 2618
        LDA    fx22_second_atten        ; ECD7 b66307
        ADDA   #$03                     ; ECDA 8b03  다음 타격: 3단계 작게
        CMPA   #$20                     ; ECDC 8120  마지막 타격이 끝남: 끝
        BCC    fx_end_right             ; ECDE 2409
        STA    fx22_second_atten        ; ECE0 b76307  다음 단계용으로 보관
        LDU    #fx_22_second_burst      ; ECE3 ceec9c  다음 틱부터의 핸들러
        STU    ,Y                       ; ECE6 efa4
        RTS                             ; ECE8 39

* 오른쪽 효과음의 끝, fx_end 와 같음
fx_end_right
        LDU    #chan_stop               ; ECE9 ce80ed  보이스 정지: 키 오프, 슬롯 해제
        STU    ,Y                       ; ECEC efa4
        RTS                             ; ECEE 39
loc_ECEF
        INC    fx22_second_glide_tick   ; ECEF 7c6302
        LDA    fx22_second_glide_tick   ; ECF2 b66302
        CMPA   #$1E                     ; ECF5 811e  30틱마다: 미끄러짐
        BNE    loc_ED0A                 ; ECF7 2611
        CLR    fx22_second_glide_tick   ; ECF9 7f6302
        LDA    fx22_second_pitch        ; ECFC b66305
        CMPA   #$0A                     ; ECFF 810a  미끄러짐의 하한
        BLE    loc_ED0A                 ; ED01 2f07
        DECA                            ; ED03 4a  한 단계 아래로
        STA    fx22_second_pitch        ; ED04 b76305
        JSR    ym_set_note              ; ED07 bdf39d  새 음높이, 보이스는 계속 울림
loc_ED0A
        INC    fx22_second_wob_tick     ; ED0A 7c6303
        LDA    fx22_second_wob_tick     ; ED0D b66303
        CMPA   #$02                     ; ED10 8102  2틱마다: 떨림
        BNE    loc_ECCC                 ; ED12 26b8
        CLR    fx22_second_wob_tick     ; ED14 7f6303
        INC    fx22_second_wob_idx      ; ED17 7c6306  표의 다음 항목
        LDB    fx22_second_wob_idx      ; ED1A f66306
        ANDB   #$7F                     ; ED1D c47f  128단계짜리 표
        LDX    #rnd_semitones           ; ED1F 8ef493
        LDA    fx22_second_pitch        ; ED22 b66305
        ADDA   B,X                      ; ED25 ab85  부호 있는 변화량, 변수에 보관
        STA    fx22_second_pitch        ; ED27 b76305
        JSR    ym_set_note              ; ED2A bdf39d  새 음높이, 보이스는 계속 울림
        RTS                             ; ED2D 39

* 사운드 $1F 둘째 보이스의 음색 데이터: 오른쪽, 피드백 7, 연결 2 = 캐리어 1개(C2)
fx_1f_second_patch
        FCB    $BA,$00,$00,$4C,$00,$18,$9F,$C0,$B3,$20,$0A,$10,$90,$80,$04,$52,$10,$16,$90,$00,$34,$70,$00,$1A,$90,$C0,$0F ; ED2E

* 사운드 $1F의 둘째 보이스, 오른쪽: 잦아드는 메아리. 128틱(0.26초) 기다린 뒤 129틱마다 음색 데이터를 다시 울리며 매번 3단계(2.25 dB) 작아진다: 7번, 감쇠 $0B~$1D.
* 명령에 효과음 슬롯을 하나 더 줄 수 있었을 때 fx_table_part2 에서 시작된다. 한 번 울리는 동안의 미끄러짐과 떨림은 첫째 보이스와 같다.
fx_1f_second_start
        LDD    #$0080                   ; ED49 cc0080  먼저 0.26 초 무음
        STD    fx1f_second_timer        ; ED4C fd62e8
        LDU    #fx_1f_second_wait       ; ED4F ceed55  다음 틱부터의 핸들러
        STU    ,Y                       ; ED52 efa4  먼저 기다림
        RTS                             ; ED54 39
fx_1f_second_wait
        LDX    fx1f_second_timer        ; ED55 be62e8  남은 틱
        LEAX   <<-1,X                   ; ED58 301f  한 틱 감소
        STX    fx1f_second_timer        ; ED5A bf62e8
        BNE    loc_ED9A                 ; ED5D 263b
        LDU    #fx_1f_second_begin      ; ED5F ceed65  다음 틱부터의 핸들러
        STU    ,Y                       ; ED62 efa4  한 틱 뒤 연속 타격 시작
        RTS                             ; ED64 39
fx_1f_second_begin
        LDA    #$0B                     ; ED65 860b  시작 감쇠 $0B
        STA    fx1f_second_atten        ; ED67 b762ef  다음 단계용으로 보관
fx_1f_second_burst
        LDU    #fx_1f_second_patch      ; ED6A ceed2e  오른쪽, 연결 2
        JSR    ym_load_effect           ; ED6D bd8474  키 오프, 음색 데이터를 채널에 씀
        LDD    #$0080                   ; ED70 cc0080  타격당 128 틱
        STD    fx1f_second_timer        ; ED73 fd62e8
        LDA    #$31                     ; ED76 8631  음 D3
        STA    fx1f_second_pitch        ; ED78 b762ed
        JSR    ym_set_note              ; ED7B bdf39d
        CLR    fx1f_second_glide_tick   ; ED7E 7f62ea
        CLR    fx1f_second_wob_tick     ; ED81 7f62eb
        CLR    fx1f_second_fade_tick    ; ED84 7f62ec
        LDA    fx1f_second_atten        ; ED87 b662ef
        LDB    #$02                     ; ED8A c602  음색 데이터의 연결 2
        JSR    fx_set_level_side        ; ED8C bde0de
        CLR    fx1f_second_wob_idx      ; ED8F 7f62ee  표의 처음
        JSR    ym_key_on                ; ED92 bd84e3
        LDU    #fx_1f_second_step       ; ED95 ceed9b  다음 틱부터의 핸들러
        STU    ,Y                       ; ED98 efa4
loc_ED9A
        RTS                             ; ED9A 39
fx_1f_second_step
        LDX    fx1f_second_timer        ; ED9B be62e8  남은 틱
        LEAX   <<-1,X                   ; ED9E 301f  한 틱 감소
        STX    fx1f_second_timer        ; EDA0 bf62e8
        BNE    loc_EDB9                 ; EDA3 2614
        LDA    fx1f_second_atten        ; EDA5 b662ef
        ADDA   #$03                     ; EDA8 8b03  다음 타격: 3단계 작게
        CMPA   #$20                     ; EDAA 8120  마지막 타격이 끝남: 끝
        LBCC   fx_end_right             ; EDAC 1024ff39
        STA    fx1f_second_atten        ; EDB0 b762ef  다음 단계용으로 보관
        LDU    #fx_1f_second_burst      ; EDB3 ceed6a  다음 틱부터의 핸들러
        STU    ,Y                       ; EDB6 efa4
        RTS                             ; EDB8 39
loc_EDB9
        INC    fx1f_second_glide_tick   ; EDB9 7c62ea
        LDA    fx1f_second_glide_tick   ; EDBC b662ea
        CMPA   #$0A                     ; EDBF 810a  10틱마다: 미끄러짐
        BNE    loc_EDD4                 ; EDC1 2611
        CLR    fx1f_second_glide_tick   ; EDC3 7f62ea
        LDA    fx1f_second_pitch        ; EDC6 b662ed
        CMPA   #$10                     ; EDC9 8110  미끄러짐의 하한
        BLE    loc_EDD4                 ; EDCB 2f07
        DECA                            ; EDCD 4a  한 단계 아래로
        STA    fx1f_second_pitch        ; EDCE b762ed
        JSR    ym_set_note              ; EDD1 bdf39d  새 음높이, 보이스는 계속 울림
loc_EDD4
        INC    fx1f_second_wob_tick     ; EDD4 7c62eb
        LDA    fx1f_second_wob_tick     ; EDD7 b662eb
        CMPA   #$01                     ; EDDA 8101  틱마다: 떨림
        BNE    loc_ED9A                 ; EDDC 26bc
        CLR    fx1f_second_wob_tick     ; EDDE 7f62eb
        INC    fx1f_second_wob_idx      ; EDE1 7c62ee  표의 다음 항목
        LDB    fx1f_second_wob_idx      ; EDE4 f662ee
        ANDB   #$7F                     ; EDE7 c47f  128단계짜리 표
        LDX    #rnd_semitones           ; EDE9 8ef493
        LDA    fx1f_second_pitch        ; EDEC b662ed
        ADDA   B,X                      ; EDEF ab85  부호 있는 변화량, 변수에 보관
        STA    fx1f_second_pitch        ; EDF1 b762ed
        JSR    ym_set_note              ; EDF4 bdf39d  새 음높이, 보이스는 계속 울림
        RTS                             ; EDF7 39

* 사운드 $1C 둘째 보이스의 음색 데이터: 오른쪽, 피드백 0, 연결 2 = 캐리어 1개(C2)
fx_1c_second_patch
        FCB    $82,$00,$00,$40,$00,$18,$9F,$C0,$B3,$21,$10,$12,$90,$80,$04,$15,$12,$1B,$90,$00,$34,$70,$00,$14,$90,$C0,$0F ; EDF8

* 사운드 $1C의 둘째 보이스, 오른쪽: 잦아드는 메아리. 128틱(0.26초) 기다린 뒤 129틱마다 음색 데이터를 다시 울리며 매번 3단계(2.25 dB) 작아진다: 7번, 감쇠 $0D~$1F.
* 명령에 효과음 슬롯을 하나 더 줄 수 있었을 때 fx_table_part2 에서 시작된다. 한 번 울리는 동안의 미끄러짐과 떨림은 첫째 보이스와 같다.
fx_1c_second_start
        LDD    #$0080                   ; EE13 cc0080  먼저 0.26 초 무음
        STD    fx1c_second_timer        ; EE16 fd62d0
        LDU    #fx_1c_second_wait       ; EE19 ceee1f  다음 틱부터의 핸들러
        STU    ,Y                       ; EE1C efa4  먼저 기다림
        RTS                             ; EE1E 39
fx_1c_second_wait
        LDX    fx1c_second_timer        ; EE1F be62d0  남은 틱
        LEAX   <<-1,X                   ; EE22 301f  한 틱 감소
        STX    fx1c_second_timer        ; EE24 bf62d0
        BNE    loc_EE82                 ; EE27 2659
        LDU    #fx_1c_second_begin      ; EE29 ceee2f  다음 틱부터의 핸들러
        STU    ,Y                       ; EE2C efa4  한 틱 뒤 연속 타격 시작
        RTS                             ; EE2E 39
fx_1c_second_begin
        LDA    #$0D                     ; EE2F 860d  시작 감쇠 $0D
        STA    fx1c_second_atten        ; EE31 b762d7  다음 단계용으로 보관
fx_1c_second_burst
        LDU    #fx_1c_second_patch      ; EE34 ceedf8  오른쪽, 연결 2
        JSR    ym_load_effect           ; EE37 bd8474  키 오프, 음색 데이터를 채널에 씀
        LDD    #$0080                   ; EE3A cc0080  타격당 128 틱
        STD    fx1c_second_timer        ; EE3D fd62d0
        LDA    #$36                     ; EE40 8636  음 G3
        STA    fx1c_second_pitch        ; EE42 b762d5
        JSR    ym_set_note              ; EE45 bdf39d
        CLR    fx1c_second_glide_tick   ; EE48 7f62d2
        CLR    fx1c_second_wob_tick     ; EE4B 7f62d3
        CLR    fx1c_second_fade_tick    ; EE4E 7f62d4
        LDA    fx1c_second_atten        ; EE51 b662d7
        LDB    #$02                     ; EE54 c602  음색 데이터의 연결 2
        JSR    fx_set_level_side        ; EE56 bde0de
        CLR    fx1c_second_wob_idx      ; EE59 7f62d6  표의 처음
        JSR    ym_key_on                ; EE5C bd84e3
        LDU    #fx_1c_second_step       ; EE5F ceee65  다음 틱부터의 핸들러
        STU    ,Y                       ; EE62 efa4
        RTS                             ; EE64 39
fx_1c_second_step
        LDX    fx1c_second_timer        ; EE65 be62d0  남은 틱
        LEAX   <<-1,X                   ; EE68 301f  한 틱 감소
        STX    fx1c_second_timer        ; EE6A bf62d0
        BNE    loc_EE83                 ; EE6D 2614
        LDA    fx1c_second_atten        ; EE6F b662d7
        ADDA   #$03                     ; EE72 8b03  다음 타격: 3단계 작게
        CMPA   #$20                     ; EE74 8120  마지막 타격이 끝남: 끝
        LBCC   fx_end_right             ; EE76 1024fe6f
        STA    fx1c_second_atten        ; EE7A b762d7  다음 단계용으로 보관
        LDU    #fx_1c_second_burst      ; EE7D ceee34  다음 틱부터의 핸들러
        STU    ,Y                       ; EE80 efa4
loc_EE82
        RTS                             ; EE82 39
loc_EE83
        INC    fx1c_second_glide_tick   ; EE83 7c62d2
        LDA    fx1c_second_glide_tick   ; EE86 b662d2
        CMPA   #$08                     ; EE89 8108  8틱마다: 미끄러짐
        BNE    loc_EE9E                 ; EE8B 2611
        CLR    fx1c_second_glide_tick   ; EE8D 7f62d2
        LDA    fx1c_second_pitch        ; EE90 b662d5
        CMPA   #$10                     ; EE93 8110  미끄러짐의 하한
        BLE    loc_EE9E                 ; EE95 2f07
        DECA                            ; EE97 4a  한 단계 아래로
        STA    fx1c_second_pitch        ; EE98 b762d5
        JSR    ym_set_note              ; EE9B bdf39d  새 음높이, 보이스는 계속 울림
loc_EE9E
        INC    fx1c_second_wob_tick     ; EE9E 7c62d3
        LDA    fx1c_second_wob_tick     ; EEA1 b662d3
        CMPA   #$01                     ; EEA4 8101  틱마다: 떨림
        BNE    loc_EE82                 ; EEA6 26da
        CLR    fx1c_second_wob_tick     ; EEA8 7f62d3
        INC    fx1c_second_wob_idx      ; EEAB 7c62d6  표의 다음 항목
        LDB    fx1c_second_wob_idx      ; EEAE f662d6
        ANDB   #$7F                     ; EEB1 c47f  128단계짜리 표
        LDX    #rnd_semitones           ; EEB3 8ef493
        LDA    fx1c_second_pitch        ; EEB6 b662d5
        ADDA   B,X                      ; EEB9 ab85  부호 있는 변화량, 변수에 보관
        STA    fx1c_second_pitch        ; EEBB b762d5
        JSR    ym_set_note              ; EEBE bdf39d  새 음높이, 보이스는 계속 울림
        RTS                             ; EEC1 39
