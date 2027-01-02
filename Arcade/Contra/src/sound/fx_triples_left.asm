* fx_triples_left - 시작 주소 $E0DE
* 왼쪽에서 울리는 효과음 묶음.

* 한쪽에서만 울리는 효과음의 음량: ym_set_level 와 같으나 2단계(1.5 dB) 크다
* 입력: A = 감쇠, B = 음색 데이터의 연결(0-7). cur_channel 의 모든 캐리어에 TL을 쓴다. X, A, B는 보존되지 않음
fx_set_level_side
        PSHS   B,A                      ; E0DE 3406
        LDX    #alg_carriers            ; E0E0 8ec720  캐리어의 첫 레지스터와 개수, 연결마다 2바이트
        LSLB                            ; E0E3 58  연결마다 2바이트
        LDD    B,X                      ; E0E4 ec85
        ADDA   >cur_channel             ; E0E6 bb601b
        STB    <<1,S                    ; E0E9 e761  개수가 스택의 B를 대신함
fx_set_level_side_loop
        LDB    ,S                       ; E0EB e6e4
        ADDB   >fx_atten                ; E0ED fb6034  모든 효과음 공통 감쇠(8)
        SUBB   #$02                     ; E0F0 c002  한쪽뿐: 2단계 크게
        JSR    ym_write                 ; E0F2 bd8000
        ADDA   #$08                     ; E0F5 8b08  다음 오퍼레이터의 TL 레지스터
        DEC    <<1,S                    ; E0F7 6a61
        BNE    fx_set_level_side_loop   ; E0F9 26f0
        LEAS   <<2,S                    ; E0FB 3262
        RTS                             ; E0FD 39

* 사운드 $2C의 음색 데이터: 왼쪽, 피드백 7, 연결 0 = 캐리어 1개(C2)
fx_2c_patch
        FCB    $78,$00,$00,$44,$0A,$1F,$9F,$C0,$B0,$20,$0C,$10,$90,$80,$02,$50,$10,$1A,$90,$00,$32,$70,$00,$1F,$90,$00,$0F ; E0FE

* 사운드 $2C: 왼쪽, 최대 1232틱(2.47초). C#2에서 시작, 감쇠 $03. 음높이가 $0A보다 높은 동안 30틱마다 1단계 아래로. 2틱마다 떨림(표 rnd_semitones, 128항목, 합 +0).
* 마지막 1000틱에는 감쇠가 36틱마다 1씩 는다(약 $1E까지. 소리를 끝낼 한계 $70에는 이르지 않음). 음량 단계가 있는 틱에는 미끄러짐과 떨림이 쉰다.
* 메인 CPU 리스팅에서 사운드 테스트 목록 b2:6901 외에는 직접 요청을 찾지 못함
fx_2c_start
        LDU    #fx_2c_patch             ; E119 cee0fe  왼쪽, 연결 0
        JSR    ym_load_effect           ; E11C bd8474  키 오프, 음색 데이터를 채널에 씀
        LDD    #$04D0                   ; E11F cc04d0  1232틱(2.47초)
        STD    fx2c_timer               ; E122 fd6250
        CLR    fx2c_glide_tick          ; E125 7f6252
        LDA    #$20                     ; E128 8620  음 C#2
        STA    fx2c_pitch               ; E12A b76255
        JSR    ym_set_note              ; E12D bdf39d
        CLR    fx2c_wob_tick            ; E130 7f6253
        CLR    fx2c_fade_tick           ; E133 7f6254
        LDA    #$03                     ; E136 8603  시작 감쇠 $03
        STA    fx2c_atten               ; E138 b76257  다음 단계용으로 보관
        LDB    #$00                     ; E13B c600  음색 데이터의 연결 0
        JSR    fx_set_level_side        ; E13D bde0de
        CLR    fx2c_wob_idx             ; E140 7f6256  표의 처음
        JSR    ym_key_on                ; E143 bd84e3
        LDU    #fx_2c_step              ; E146 cee14c  다음 틱부터의 핸들러
        STU    ,Y                       ; E149 efa4
        RTS                             ; E14B 39
fx_2c_step
        LDX    fx2c_timer               ; E14C be6250  남은 틱
        LEAX   <<-1,X                   ; E14F 301f  한 틱 감소
        STX    fx2c_timer               ; E151 bf6250
        BNE    loc_E159                 ; E154 2603
        LBRA   fx_end_left              ; E156 1604ae  시간이 다 됨
loc_E159
        CMPX   #$03E8                   ; E159 8c03e8  음량은 마지막 1000틱에만 줄어듦
        BCC    loc_E17F                 ; E15C 2421
        INC    fx2c_fade_tick           ; E15E 7c6254
        LDA    fx2c_fade_tick           ; E161 b66254
        CMPA   #$24                     ; E164 8124  36틱마다: 음량 단계
        BNE    loc_E17F                 ; E166 2617
        CLR    fx2c_fade_tick           ; E168 7f6254
        LDA    fx2c_atten               ; E16B b66257
        ADDA   #$01                     ; E16E 8b01  한 단계(0.75 dB) 작게
        CMPA   #$70                     ; E170 8170  너무 작음: 끝
        LBCC   fx_end_left              ; E172 10240491
        STA    fx2c_atten               ; E176 b76257  다음 단계용으로 보관
        LDB    #$00                     ; E179 c600  음색 데이터의 연결 0
        JSR    fx_set_level_side        ; E17B bde0de
        RTS                             ; E17E 39
loc_E17F
        INC    fx2c_glide_tick          ; E17F 7c6252
        LDA    fx2c_glide_tick          ; E182 b66252
        CMPA   #$1E                     ; E185 811e  30틱마다: 미끄러짐
        BNE    loc_E19A                 ; E187 2611
        CLR    fx2c_glide_tick          ; E189 7f6252
        LDA    fx2c_pitch               ; E18C b66255
        CMPA   #$0A                     ; E18F 810a  미끄러짐의 하한
        BLE    loc_E19A                 ; E191 2f07
        DECA                            ; E193 4a  한 단계 아래로
        STA    fx2c_pitch               ; E194 b76255
        JSR    ym_set_note              ; E197 bdf39d  새 음높이, 보이스는 계속 울림
loc_E19A
        INC    fx2c_wob_tick            ; E19A 7c6253
        LDA    fx2c_wob_tick            ; E19D b66253
        CMPA   #$02                     ; E1A0 8102  2틱마다: 떨림
        BNE    loc_E1BD                 ; E1A2 2619
        CLR    fx2c_wob_tick            ; E1A4 7f6253
        INC    fx2c_wob_idx             ; E1A7 7c6256  표의 다음 항목
        LDB    fx2c_wob_idx             ; E1AA f66256
        ANDB   #$7F                     ; E1AD c47f  128단계짜리 표
        LDX    #rnd_semitones           ; E1AF 8ef493
        LDA    fx2c_pitch               ; E1B2 b66255
        ADDA   B,X                      ; E1B5 ab85  부호 있는 변화량, 변수에 보관
        STA    fx2c_pitch               ; E1B7 b76255
        JSR    ym_set_note              ; E1BA bdf39d  새 음높이, 보이스는 계속 울림
loc_E1BD
        RTS                             ; E1BD 39

* 사운드 $29의 음색 데이터: 왼쪽, 피드백 7, 연결 2 = 캐리어 1개(C2)
fx_29_patch
        FCB    $7A,$00,$00,$4C,$00,$18,$9F,$C0,$B0,$20,$0A,$10,$90,$80,$04,$52,$10,$16,$90,$00,$34,$70,$00,$12,$90,$00,$03 ; E1BE

* 사운드 $29: 왼쪽, 최대 1024틱(2.05초). D3에서 시작, 감쇠 $06. 음높이가 $10보다 높은 동안 10틱마다 1단계 아래로. 틱마다 떨림(표 rnd_semitones, 128항목, 합 +0).
* 마지막 640틱에는 감쇠가 16틱마다 1씩 는다(약 $2D까지. 소리를 끝낼 한계 $40에는 이르지 않음). 음량 단계가 있는 틱에는 미끄러짐과 떨림이 쉰다.
* 메인 CPU가 D1EA D1F9 에서 요청. 게임에서: 적이 죽음, 왼쪽 절반
fx_29_start
        LDU    #fx_29_patch             ; E1D9 cee1be  왼쪽, 연결 2
        JSR    ym_load_effect           ; E1DC bd8474  키 오프, 음색 데이터를 채널에 씀
        LDD    #$0400                   ; E1DF cc0400  1024틱(2.05초)
        STD    fx29_timer               ; E1E2 fd6238
        CLR    fx29_glide_tick          ; E1E5 7f623a
        LDA    #$31                     ; E1E8 8631  음 D3
        STA    fx29_pitch               ; E1EA b7623d
        JSR    ym_set_note              ; E1ED bdf39d
        CLR    fx29_wob_tick            ; E1F0 7f623b
        CLR    fx29_fade_tick           ; E1F3 7f623c
        LDA    #$06                     ; E1F6 8606  시작 감쇠 $06
        STA    fx29_atten               ; E1F8 b7623f  다음 단계용으로 보관
        LDB    #$02                     ; E1FB c602  음색 데이터의 연결 2
        JSR    fx_set_level_side        ; E1FD bde0de
        CLR    fx29_wob_idx             ; E200 7f623e  표의 처음
        JSR    ym_key_on                ; E203 bd84e3
        LDU    #fx_29_step              ; E206 cee20c  다음 틱부터의 핸들러
        STU    ,Y                       ; E209 efa4
        RTS                             ; E20B 39
fx_29_step
        LDX    fx29_timer               ; E20C be6238  남은 틱
        LEAX   <<-1,X                   ; E20F 301f  한 틱 감소
        STX    fx29_timer               ; E211 bf6238
        BNE    loc_E219                 ; E214 2603
        JMP    fx_end_left              ; E216 7ee607  시간이 다 됨
loc_E219
        CMPX   #$0280                   ; E219 8c0280  음량은 마지막 640틱에만 줄어듦
        BCC    loc_E23F                 ; E21C 2421
        INC    fx29_fade_tick           ; E21E 7c623c
        LDA    fx29_fade_tick           ; E221 b6623c
        CMPA   #$10                     ; E224 8110  16틱마다: 음량 단계
        BNE    loc_E23F                 ; E226 2617
        CLR    fx29_fade_tick           ; E228 7f623c
        LDA    fx29_atten               ; E22B b6623f
        ADDA   #$01                     ; E22E 8b01  한 단계(0.75 dB) 작게
        CMPA   #$40                     ; E230 8140  너무 작음: 끝
        LBCC   fx_end_left              ; E232 102403d1
        STA    fx29_atten               ; E236 b7623f  다음 단계용으로 보관
        LDB    #$02                     ; E239 c602  음색 데이터의 연결 2
        JSR    fx_set_level_side        ; E23B bde0de
        RTS                             ; E23E 39
loc_E23F
        INC    fx29_glide_tick          ; E23F 7c623a
        LDA    fx29_glide_tick          ; E242 b6623a
        CMPA   #$0A                     ; E245 810a  10틱마다: 미끄러짐
        BNE    loc_E25A                 ; E247 2611
        CLR    fx29_glide_tick          ; E249 7f623a
        LDA    fx29_pitch               ; E24C b6623d
        CMPA   #$10                     ; E24F 8110  미끄러짐의 하한
        BLE    loc_E25A                 ; E251 2f07
        DECA                            ; E253 4a  한 단계 아래로
        STA    fx29_pitch               ; E254 b7623d
        JSR    ym_set_note              ; E257 bdf39d  새 음높이, 보이스는 계속 울림
loc_E25A
        INC    fx29_wob_tick            ; E25A 7c623b
        LDA    fx29_wob_tick            ; E25D b6623b
        CMPA   #$01                     ; E260 8101  틱마다: 떨림
        BNE    loc_E27D                 ; E262 2619
        CLR    fx29_wob_tick            ; E264 7f623b
        INC    fx29_wob_idx             ; E267 7c623e  표의 다음 항목
        LDB    fx29_wob_idx             ; E26A f6623e
        ANDB   #$7F                     ; E26D c47f  128단계짜리 표
        LDX    #rnd_semitones           ; E26F 8ef493
        LDA    fx29_pitch               ; E272 b6623d
        ADDA   B,X                      ; E275 ab85  부호 있는 변화량, 변수에 보관
        STA    fx29_pitch               ; E277 b7623d
        JSR    ym_set_note              ; E27A bdf39d  새 음높이, 보이스는 계속 울림
loc_E27D
        RTS                             ; E27D 39

* 사운드 $26의 음색 데이터: 왼쪽, 피드백 0, 연결 2 = 캐리어 1개(C2)
fx_26_patch
        FCB    $42,$00,$00,$40,$00,$18,$9F,$C0,$B0,$21,$10,$12,$90,$80,$04,$15,$12,$1B,$90,$00,$34,$70,$00,$12,$90,$00,$03 ; E27E

* 사운드 $26: 왼쪽, 최대 832틱(1.67초). E4에서 시작, 감쇠 $0B. 음높이가 $10보다 높은 동안 8틱마다 1단계 아래로. 틱마다 떨림(표 rnd_semitones, 128항목, 합 +0).
* 마지막 576틱에는 감쇠가 16틱마다 1씩 는다(약 $2E까지. 소리를 끝낼 한계 $40에는 이르지 않음). 음량 단계가 있는 틱에는 미끄러짐과 떨림이 쉰다.
* 메인 CPU 리스팅에서 사운드 테스트 목록 b2:6901 외에는 직접 요청을 찾지 못함
fx_26_start
        LDU    #fx_26_patch             ; E299 cee27e  왼쪽, 연결 2
        JSR    ym_load_effect           ; E29C bd8474  키 오프, 음색 데이터를 채널에 씀
        LDD    #$0340                   ; E29F cc0340  832틱(1.67초)
        STD    fx26_timer               ; E2A2 fd6220
        CLR    fx26_glide_tick          ; E2A5 7f6222
        LDA    #$3F                     ; E2A8 863f  음 E4
        STA    fx26_pitch               ; E2AA b76225
        JSR    ym_set_note              ; E2AD bdf39d
        CLR    fx26_wob_tick            ; E2B0 7f6223
        CLR    fx26_fade_tick           ; E2B3 7f6224
        LDA    #$0B                     ; E2B6 860b  시작 감쇠 $0B
        STA    fx26_atten               ; E2B8 b76227  다음 단계용으로 보관
        LDB    #$02                     ; E2BB c602  음색 데이터의 연결 2
        JSR    fx_set_level_side        ; E2BD bde0de
        CLR    fx26_wob_idx             ; E2C0 7f6226  표의 처음
        JSR    ym_key_on                ; E2C3 bd84e3
        LDU    #fx_26_step              ; E2C6 cee2cc  다음 틱부터의 핸들러
        STU    ,Y                       ; E2C9 efa4
        RTS                             ; E2CB 39
fx_26_step
        LDX    fx26_timer               ; E2CC be6220  남은 틱
        LEAX   <<-1,X                   ; E2CF 301f  한 틱 감소
        STX    fx26_timer               ; E2D1 bf6220
        BNE    loc_E2D9                 ; E2D4 2603
        JMP    fx_end_left              ; E2D6 7ee607  시간이 다 됨
loc_E2D9
        CMPX   #$0240                   ; E2D9 8c0240  음량은 마지막 576틱에만 줄어듦
        BCC    loc_E2FF                 ; E2DC 2421
        INC    fx26_fade_tick           ; E2DE 7c6224
        LDA    fx26_fade_tick           ; E2E1 b66224
        CMPA   #$10                     ; E2E4 8110  16틱마다: 음량 단계
        BNE    loc_E2FF                 ; E2E6 2617
        CLR    fx26_fade_tick           ; E2E8 7f6224
        LDA    fx26_atten               ; E2EB b66227
        ADDA   #$01                     ; E2EE 8b01  한 단계(0.75 dB) 작게
        CMPA   #$40                     ; E2F0 8140  너무 작음: 끝
        LBCC   fx_end_left              ; E2F2 10240311
        STA    fx26_atten               ; E2F6 b76227  다음 단계용으로 보관
        LDB    #$02                     ; E2F9 c602  음색 데이터의 연결 2
        JSR    fx_set_level_side        ; E2FB bde0de
        RTS                             ; E2FE 39
loc_E2FF
        INC    fx26_glide_tick          ; E2FF 7c6222
        LDA    fx26_glide_tick          ; E302 b66222
        CMPA   #$08                     ; E305 8108  8틱마다: 미끄러짐
        BNE    loc_E31A                 ; E307 2611
        CLR    fx26_glide_tick          ; E309 7f6222
        LDA    fx26_pitch               ; E30C b66225
        CMPA   #$10                     ; E30F 8110  미끄러짐의 하한
        BLE    loc_E31A                 ; E311 2f07
        DECA                            ; E313 4a  한 단계 아래로
        STA    fx26_pitch               ; E314 b76225
        JSR    ym_set_note              ; E317 bdf39d  새 음높이, 보이스는 계속 울림
loc_E31A
        INC    fx26_wob_tick            ; E31A 7c6223
        LDA    fx26_wob_tick            ; E31D b66223
        CMPA   #$01                     ; E320 8101  틱마다: 떨림
        BNE    loc_E33D                 ; E322 2619
        CLR    fx26_wob_tick            ; E324 7f6223
        INC    fx26_wob_idx             ; E327 7c6226  표의 다음 항목
        LDB    fx26_wob_idx             ; E32A f66226
        ANDB   #$7F                     ; E32D c47f  128단계짜리 표
        LDX    #rnd_semitones           ; E32F 8ef493
        LDA    fx26_pitch               ; E332 b66225
        ADDA   B,X                      ; E335 ab85  부호 있는 변화량, 변수에 보관
        STA    fx26_pitch               ; E337 b76225
        JSR    ym_set_note              ; E33A bdf39d  새 음높이, 보이스는 계속 울림
loc_E33D
        RTS                             ; E33D 39

* 사운드 $23의 음색 데이터: 왼쪽, 피드백 7, 연결 0 = 캐리어 1개(C2)
fx_23_patch
        FCB    $78,$00,$00,$44,$0A,$1F,$9F,$C0,$B0,$20,$0C,$10,$90,$80,$02,$50,$10,$1A,$90,$00,$32,$70,$00,$1F,$90,$00,$0F ; E33E

* 사운드 $23: 왼쪽, 최대 1232틱(2.47초). C#2에서 시작, 감쇠 $03. 음높이가 $0A보다 높은 동안 30틱마다 1단계 아래로. 2틱마다 떨림(표 rnd_semitones, 128항목, 합 +0).
* 마지막 1000틱에는 감쇠가 36틱마다 1씩 는다(약 $1E까지. 소리를 끝낼 한계 $70에는 이르지 않음). 음량 단계가 있는 틱에는 미끄러짐과 떨림이 쉰다.
* 메인 CPU가 D203 에서 요청. 게임에서: 보스 부품의 폭발, 왼쪽
fx_23_start
        LDU    #fx_23_patch             ; E359 cee33e  왼쪽, 연결 0
        JSR    ym_load_effect           ; E35C bd8474  키 오프, 음색 데이터를 채널에 씀
        LDD    #$04D0                   ; E35F cc04d0  1232틱(2.47초)
        STD    fx23_timer               ; E362 fd6208
        CLR    fx23_glide_tick          ; E365 7f620a
        LDA    #$20                     ; E368 8620  음 C#2
        STA    fx23_pitch               ; E36A b7620d
        JSR    ym_set_note              ; E36D bdf39d
        CLR    fx23_wob_tick            ; E370 7f620b
        CLR    fx23_fade_tick           ; E373 7f620c
        LDA    #$03                     ; E376 8603  시작 감쇠 $03
        STA    fx23_atten               ; E378 b7620f  다음 단계용으로 보관
        LDB    #$00                     ; E37B c600  음색 데이터의 연결 0
        JSR    fx_set_level_side        ; E37D bde0de
        CLR    fx23_wob_idx             ; E380 7f620e  표의 처음
        JSR    ym_key_on                ; E383 bd84e3
        LDU    #fx_23_step              ; E386 cee38c  다음 틱부터의 핸들러
        STU    ,Y                       ; E389 efa4
        RTS                             ; E38B 39
fx_23_step
        LDX    fx23_timer               ; E38C be6208  남은 틱
        LEAX   <<-1,X                   ; E38F 301f  한 틱 감소
        STX    fx23_timer               ; E391 bf6208
        BNE    loc_E399                 ; E394 2603
        LBRA   fx_end_left              ; E396 16026e  시간이 다 됨
loc_E399
        CMPX   #$03E8                   ; E399 8c03e8  음량은 마지막 1000틱에만 줄어듦
        BCC    loc_E3BF                 ; E39C 2421
        INC    fx23_fade_tick           ; E39E 7c620c
        LDA    fx23_fade_tick           ; E3A1 b6620c
        CMPA   #$24                     ; E3A4 8124  36틱마다: 음량 단계
        BNE    loc_E3BF                 ; E3A6 2617
        CLR    fx23_fade_tick           ; E3A8 7f620c
        LDA    fx23_atten               ; E3AB b6620f
        ADDA   #$01                     ; E3AE 8b01  한 단계(0.75 dB) 작게
        CMPA   #$70                     ; E3B0 8170  너무 작음: 끝
        LBCC   fx_end_left              ; E3B2 10240251
        STA    fx23_atten               ; E3B6 b7620f  다음 단계용으로 보관
        LDB    #$00                     ; E3B9 c600  음색 데이터의 연결 0
        JSR    fx_set_level_side        ; E3BB bde0de
        RTS                             ; E3BE 39
loc_E3BF
        INC    fx23_glide_tick          ; E3BF 7c620a
        LDA    fx23_glide_tick          ; E3C2 b6620a
        CMPA   #$1E                     ; E3C5 811e  30틱마다: 미끄러짐
        BNE    loc_E3DA                 ; E3C7 2611
        CLR    fx23_glide_tick          ; E3C9 7f620a
        LDA    fx23_pitch               ; E3CC b6620d
        CMPA   #$0A                     ; E3CF 810a  미끄러짐의 하한
        BLE    loc_E3DA                 ; E3D1 2f07
        DECA                            ; E3D3 4a  한 단계 아래로
        STA    fx23_pitch               ; E3D4 b7620d
        JSR    ym_set_note              ; E3D7 bdf39d  새 음높이, 보이스는 계속 울림
loc_E3DA
        INC    fx23_wob_tick            ; E3DA 7c620b
        LDA    fx23_wob_tick            ; E3DD b6620b
        CMPA   #$02                     ; E3E0 8102  2틱마다: 떨림
        BNE    loc_E3FD                 ; E3E2 2619
        CLR    fx23_wob_tick            ; E3E4 7f620b
        INC    fx23_wob_idx             ; E3E7 7c620e  표의 다음 항목
        LDB    fx23_wob_idx             ; E3EA f6620e
        ANDB   #$7F                     ; E3ED c47f  128단계짜리 표
        LDX    #rnd_semitones           ; E3EF 8ef493
        LDA    fx23_pitch               ; E3F2 b6620d
        ADDA   B,X                      ; E3F5 ab85  부호 있는 변화량, 변수에 보관
        STA    fx23_pitch               ; E3F7 b7620d
        JSR    ym_set_note              ; E3FA bdf39d  새 음높이, 보이스는 계속 울림
loc_E3FD
        RTS                             ; E3FD 39

* 사운드 $20의 음색 데이터: 왼쪽, 피드백 7, 연결 2 = 캐리어 1개(C2)
fx_20_patch
        FCB    $7A,$00,$00,$4C,$00,$18,$9F,$C0,$B0,$20,$0A,$10,$90,$80,$04,$52,$10,$16,$90,$00,$34,$70,$00,$12,$90,$00,$03 ; E3FE

* 사운드 $20: 왼쪽, 최대 1024틱(2.05초). D3에서 시작, 감쇠 $06. 음높이가 $10보다 높은 동안 10틱마다 1단계 아래로. 틱마다 떨림(표 rnd_semitones, 128항목, 합 +0).
* 마지막 640틱에는 감쇠가 16틱마다 1씩 는다(약 $2D까지. 소리를 끝낼 한계 $40에는 이르지 않음). 음량 단계가 있는 틱에는 미끄러짐과 떨림이 쉰다.
* 메인 CPU 리스팅에서 사운드 테스트 목록 b2:6901 외에는 직접 요청을 찾지 못함
fx_20_start
        LDU    #fx_20_patch             ; E419 cee3fe  왼쪽, 연결 2
        JSR    ym_load_effect           ; E41C bd8474  키 오프, 음색 데이터를 채널에 씀
        LDD    #$0400                   ; E41F cc0400  1024틱(2.05초)
        STD    fx20_timer               ; E422 fd61f0
        CLR    fx20_glide_tick          ; E425 7f61f2
        LDA    #$31                     ; E428 8631  음 D3
        STA    fx20_pitch               ; E42A b761f5
        JSR    ym_set_note              ; E42D bdf39d
        CLR    fx20_wob_tick            ; E430 7f61f3
        CLR    fx20_fade_tick           ; E433 7f61f4
        LDA    #$06                     ; E436 8606  시작 감쇠 $06
        STA    fx20_atten               ; E438 b761f7  다음 단계용으로 보관
        LDB    #$02                     ; E43B c602  음색 데이터의 연결 2
        JSR    fx_set_level_side        ; E43D bde0de
        CLR    fx20_wob_idx             ; E440 7f61f6  표의 처음
        JSR    ym_key_on                ; E443 bd84e3
        LDU    #fx_20_step              ; E446 cee44c  다음 틱부터의 핸들러
        STU    ,Y                       ; E449 efa4
        RTS                             ; E44B 39
fx_20_step
        LDX    fx20_timer               ; E44C be61f0  남은 틱
        LEAX   <<-1,X                   ; E44F 301f  한 틱 감소
        STX    fx20_timer               ; E451 bf61f0
        BNE    loc_E459                 ; E454 2603
        JMP    fx_end_left              ; E456 7ee607  시간이 다 됨
loc_E459
        CMPX   #$0280                   ; E459 8c0280  음량은 마지막 640틱에만 줄어듦
        BCC    loc_E47F                 ; E45C 2421
        INC    fx20_fade_tick           ; E45E 7c61f4
        LDA    fx20_fade_tick           ; E461 b661f4
        CMPA   #$10                     ; E464 8110  16틱마다: 음량 단계
        BNE    loc_E47F                 ; E466 2617
        CLR    fx20_fade_tick           ; E468 7f61f4
        LDA    fx20_atten               ; E46B b661f7
        ADDA   #$01                     ; E46E 8b01  한 단계(0.75 dB) 작게
        CMPA   #$40                     ; E470 8140  너무 작음: 끝
        LBCC   fx_end_left              ; E472 10240191
        STA    fx20_atten               ; E476 b761f7  다음 단계용으로 보관
        LDB    #$02                     ; E479 c602  음색 데이터의 연결 2
        JSR    fx_set_level_side        ; E47B bde0de
        RTS                             ; E47E 39
loc_E47F
        INC    fx20_glide_tick          ; E47F 7c61f2
        LDA    fx20_glide_tick          ; E482 b661f2
        CMPA   #$0A                     ; E485 810a  10틱마다: 미끄러짐
        BNE    loc_E49A                 ; E487 2611
        CLR    fx20_glide_tick          ; E489 7f61f2
        LDA    fx20_pitch               ; E48C b661f5
        CMPA   #$10                     ; E48F 8110  미끄러짐의 하한
        BLE    loc_E49A                 ; E491 2f07
        DECA                            ; E493 4a  한 단계 아래로
        STA    fx20_pitch               ; E494 b761f5
        JSR    ym_set_note              ; E497 bdf39d  새 음높이, 보이스는 계속 울림
loc_E49A
        INC    fx20_wob_tick            ; E49A 7c61f3
        LDA    fx20_wob_tick            ; E49D b661f3
        CMPA   #$01                     ; E4A0 8101  틱마다: 떨림
        BNE    loc_E4BD                 ; E4A2 2619
        CLR    fx20_wob_tick            ; E4A4 7f61f3
        INC    fx20_wob_idx             ; E4A7 7c61f6  표의 다음 항목
        LDB    fx20_wob_idx             ; E4AA f661f6
        ANDB   #$7F                     ; E4AD c47f  128단계짜리 표
        LDX    #rnd_semitones           ; E4AF 8ef493
        LDA    fx20_pitch               ; E4B2 b661f5
        ADDA   B,X                      ; E4B5 ab85  부호 있는 변화량, 변수에 보관
        STA    fx20_pitch               ; E4B7 b761f5
        JSR    ym_set_note              ; E4BA bdf39d  새 음높이, 보이스는 계속 울림
loc_E4BD
        RTS                             ; E4BD 39

* 사운드 $1D의 음색 데이터: 왼쪽, 피드백 0, 연결 2 = 캐리어 1개(C2)
fx_1d_patch
        FCB    $42,$00,$00,$40,$00,$18,$9F,$C0,$B0,$21,$10,$12,$90,$80,$04,$15,$12,$1B,$90,$00,$34,$70,$00,$12,$90,$00,$03 ; E4BE

* 사운드 $1D: 왼쪽, 최대 832틱(1.67초). E4에서 시작, 감쇠 $0B. 음높이가 $10보다 높은 동안 8틱마다 1단계 아래로. 틱마다 떨림(표 rnd_semitones, 128항목, 합 +0).
* 마지막 576틱에는 감쇠가 16틱마다 1씩 는다(약 $2E까지. 소리를 끝낼 한계 $40에는 이르지 않음). 음량 단계가 있는 틱에는 미끄러짐과 떨림이 쉰다.
* 메인 CPU 리스팅에서 사운드 테스트 목록 b2:6901 외에는 직접 요청을 찾지 못함
fx_1d_start
        LDU    #fx_1d_patch             ; E4D9 cee4be  왼쪽, 연결 2
        JSR    ym_load_effect           ; E4DC bd8474  키 오프, 음색 데이터를 채널에 씀
        LDD    #$0340                   ; E4DF cc0340  832틱(1.67초)
        STD    fx1d_timer               ; E4E2 fd61d8
        CLR    fx1d_glide_tick          ; E4E5 7f61da
        LDA    #$3F                     ; E4E8 863f  음 E4
        STA    fx1d_pitch               ; E4EA b761dd
        JSR    ym_set_note              ; E4ED bdf39d
        CLR    fx1d_wob_tick            ; E4F0 7f61db
        CLR    fx1d_fade_tick           ; E4F3 7f61dc
        LDA    #$0B                     ; E4F6 860b  시작 감쇠 $0B
        STA    fx1d_atten               ; E4F8 b761df  다음 단계용으로 보관
        LDB    #$02                     ; E4FB c602  음색 데이터의 연결 2
        JSR    fx_set_level_side        ; E4FD bde0de
        CLR    fx1d_wob_idx             ; E500 7f61de  표의 처음
        JSR    ym_key_on                ; E503 bd84e3
        LDU    #fx_1d_step              ; E506 cee50c  다음 틱부터의 핸들러
        STU    ,Y                       ; E509 efa4
        RTS                             ; E50B 39
fx_1d_step
        LDX    fx1d_timer               ; E50C be61d8  남은 틱
        LEAX   <<-1,X                   ; E50F 301f  한 틱 감소
        STX    fx1d_timer               ; E511 bf61d8
        BNE    loc_E519                 ; E514 2603
        JMP    fx_end_left              ; E516 7ee607  시간이 다 됨
loc_E519
        CMPX   #$0240                   ; E519 8c0240  음량은 마지막 576틱에만 줄어듦
        BCC    loc_E53F                 ; E51C 2421
        INC    fx1d_fade_tick           ; E51E 7c61dc
        LDA    fx1d_fade_tick           ; E521 b661dc
        CMPA   #$10                     ; E524 8110  16틱마다: 음량 단계
        BNE    loc_E53F                 ; E526 2617
        CLR    fx1d_fade_tick           ; E528 7f61dc
        LDA    fx1d_atten               ; E52B b661df
        ADDA   #$01                     ; E52E 8b01  한 단계(0.75 dB) 작게
        CMPA   #$40                     ; E530 8140  너무 작음: 끝
        LBCC   fx_end_left              ; E532 102400d1
        STA    fx1d_atten               ; E536 b761df  다음 단계용으로 보관
        LDB    #$02                     ; E539 c602  음색 데이터의 연결 2
        JSR    fx_set_level_side        ; E53B bde0de
        RTS                             ; E53E 39
loc_E53F
        INC    fx1d_glide_tick          ; E53F 7c61da
        LDA    fx1d_glide_tick          ; E542 b661da
        CMPA   #$08                     ; E545 8108  8틱마다: 미끄러짐
        BNE    loc_E55A                 ; E547 2611
        CLR    fx1d_glide_tick          ; E549 7f61da
        LDA    fx1d_pitch               ; E54C b661dd
        CMPA   #$10                     ; E54F 8110  미끄러짐의 하한
        BLE    loc_E55A                 ; E551 2f07
        DECA                            ; E553 4a  한 단계 아래로
        STA    fx1d_pitch               ; E554 b761dd
        JSR    ym_set_note              ; E557 bdf39d  새 음높이, 보이스는 계속 울림
loc_E55A
        INC    fx1d_wob_tick            ; E55A 7c61db
        LDA    fx1d_wob_tick            ; E55D b661db
        CMPA   #$01                     ; E560 8101  틱마다: 떨림
        BNE    loc_E57D                 ; E562 2619
        CLR    fx1d_wob_tick            ; E564 7f61db
        INC    fx1d_wob_idx             ; E567 7c61de  표의 다음 항목
        LDB    fx1d_wob_idx             ; E56A f661de
        ANDB   #$7F                     ; E56D c47f  128단계짜리 표
        LDX    #rnd_semitones           ; E56F 8ef493
        LDA    fx1d_pitch               ; E572 b661dd
        ADDA   B,X                      ; E575 ab85  부호 있는 변화량, 변수에 보관
        STA    fx1d_pitch               ; E577 b761dd
        JSR    ym_set_note              ; E57A bdf39d  새 음높이, 보이스는 계속 울림
loc_E57D
        RTS                             ; E57D 39

* 사운드 $23 둘째 보이스의 음색 데이터: 왼쪽, 피드백 7, 연결 0 = 캐리어 1개(C2)
fx_23_second_patch
        FCB    $78,$00,$00,$44,$0A,$1F,$9F,$C0,$B3,$20,$0C,$10,$90,$80,$02,$50,$10,$1A,$90,$00,$32,$70,$00,$1F,$90,$C0,$0F ; E57E

* 사운드 $23의 둘째 보이스, 왼쪽: 잦아드는 메아리. 128틱(0.26초) 기다린 뒤 129틱마다 음색 데이터를 다시 울리며 매번 3단계(2.25 dB) 작아진다: 8번, 감쇠 $08~$1D.
* 명령에 효과음 슬롯을 하나 더 줄 수 있었을 때 fx_table_part2 에서 시작된다. 한 번 울리는 동안의 미끄러짐과 떨림은 첫째 보이스와 같다.
fx_23_second_start
        LDD    #$0080                   ; E599 cc0080  먼저 0.26 초 무음
        STD    fx23_second_timer        ; E59C fd6308
        LDU    #fx_23_second_wait       ; E59F cee5a5  다음 틱부터의 핸들러
        STU    ,Y                       ; E5A2 efa4  먼저 기다림
        RTS                             ; E5A4 39
fx_23_second_wait
        LDX    fx23_second_timer        ; E5A5 be6308  남은 틱
        LEAX   <<-1,X                   ; E5A8 301f  한 틱 감소
        STX    fx23_second_timer        ; E5AA bf6308
        BNE    loc_E5EA                 ; E5AD 263b
        LDU    #fx_23_second_begin      ; E5AF cee5b5  다음 틱부터의 핸들러
        STU    ,Y                       ; E5B2 efa4  한 틱 뒤 연속 타격 시작
        RTS                             ; E5B4 39
fx_23_second_begin
        LDA    #$08                     ; E5B5 8608  시작 감쇠 $08
        STA    fx23_second_atten        ; E5B7 b7630f  다음 단계용으로 보관
fx_23_second_burst
        LDU    #fx_23_second_patch      ; E5BA cee57e  왼쪽, 연결 0
        JSR    ym_load_effect           ; E5BD bd8474  키 오프, 음색 데이터를 채널에 씀
        LDD    #$0080                   ; E5C0 cc0080  타격당 128 틱
        STD    fx23_second_timer        ; E5C3 fd6308
        LDA    #$20                     ; E5C6 8620  음 C#2
        STA    fx23_second_pitch        ; E5C8 b7630d
        JSR    ym_set_note              ; E5CB bdf39d
        LDA    fx23_second_atten        ; E5CE b6630f
        LDB    #$00                     ; E5D1 c600  음색 데이터의 연결 0
        JSR    fx_set_level_side        ; E5D3 bde0de
        CLR    fx23_second_glide_tick   ; E5D6 7f630a
        CLR    fx23_second_wob_tick     ; E5D9 7f630b
        CLR    fx23_second_fade_tick    ; E5DC 7f630c
        CLR    fx23_second_wob_idx      ; E5DF 7f630e  표의 처음
        JSR    ym_key_on                ; E5E2 bd84e3
        LDU    #fx_23_second_step       ; E5E5 cee5eb  다음 틱부터의 핸들러
        STU    ,Y                       ; E5E8 efa4
loc_E5EA
        RTS                             ; E5EA 39
fx_23_second_step
        LDX    fx23_second_timer        ; E5EB be6308  남은 틱
        LEAX   <<-1,X                   ; E5EE 301f  한 틱 감소
        STX    fx23_second_timer        ; E5F0 bf6308
        BNE    loc_E60D                 ; E5F3 2618
        LDA    fx23_second_atten        ; E5F5 b6630f
        ADDA   #$03                     ; E5F8 8b03  다음 타격: 3단계 작게
        CMPA   #$20                     ; E5FA 8120  마지막 타격이 끝남: 끝
        BCC    fx_end_left              ; E5FC 2409
        STA    fx23_second_atten        ; E5FE b7630f  다음 단계용으로 보관
        LDU    #fx_23_second_burst      ; E601 cee5ba  다음 틱부터의 핸들러
        STU    ,Y                       ; E604 efa4
        RTS                             ; E606 39

* 왼쪽 효과음의 끝, fx_end 와 같음
fx_end_left
        LDU    #chan_stop               ; E607 ce80ed  보이스 정지: 키 오프, 슬롯 해제
        STU    ,Y                       ; E60A efa4
        RTS                             ; E60C 39
loc_E60D
        INC    fx23_second_glide_tick   ; E60D 7c630a
        LDA    fx23_second_glide_tick   ; E610 b6630a
        CMPA   #$1E                     ; E613 811e  30틱마다: 미끄러짐
        BNE    loc_E628                 ; E615 2611
        CLR    fx23_second_glide_tick   ; E617 7f630a
        LDA    fx23_second_pitch        ; E61A b6630d
        CMPA   #$0A                     ; E61D 810a  미끄러짐의 하한
        BLE    loc_E628                 ; E61F 2f07
        DECA                            ; E621 4a  한 단계 아래로
        STA    fx23_second_pitch        ; E622 b7630d
        JSR    ym_set_note              ; E625 bdf39d  새 음높이, 보이스는 계속 울림
loc_E628
        INC    fx23_second_wob_tick     ; E628 7c630b
        LDA    fx23_second_wob_tick     ; E62B b6630b
        CMPA   #$02                     ; E62E 8102  2틱마다: 떨림
        BNE    loc_E5EA                 ; E630 26b8
        CLR    fx23_second_wob_tick     ; E632 7f630b
        INC    fx23_second_wob_idx      ; E635 7c630e  표의 다음 항목
        LDB    fx23_second_wob_idx      ; E638 f6630e
        ANDB   #$7F                     ; E63B c47f  128단계짜리 표
        LDX    #rnd_semitones           ; E63D 8ef493
        LDA    fx23_second_pitch        ; E640 b6630d
        ADDA   B,X                      ; E643 ab85  부호 있는 변화량, 변수에 보관
        STA    fx23_second_pitch        ; E645 b7630d
        JSR    ym_set_note              ; E648 bdf39d  새 음높이, 보이스는 계속 울림
        RTS                             ; E64B 39

* 사운드 $20 둘째 보이스의 음색 데이터: 왼쪽, 피드백 7, 연결 2 = 캐리어 1개(C2)
fx_20_second_patch
        FCB    $7A,$00,$00,$4C,$00,$18,$9F,$C0,$B3,$20,$0A,$10,$90,$80,$04,$52,$10,$16,$90,$00,$34,$70,$00,$1A,$90,$C0,$0F ; E64C

* 사운드 $20의 둘째 보이스, 왼쪽: 잦아드는 메아리. 128틱(0.26초) 기다린 뒤 129틱마다 음색 데이터를 다시 울리며 매번 3단계(2.25 dB) 작아진다: 7번, 감쇠 $0B~$1D.
* 명령에 효과음 슬롯을 하나 더 줄 수 있었을 때 fx_table_part2 에서 시작된다. 한 번 울리는 동안의 미끄러짐과 떨림은 첫째 보이스와 같다.
fx_20_second_start
        LDD    #$0080                   ; E667 cc0080  먼저 0.26 초 무음
        STD    fx20_second_timer        ; E66A fd62f0
        LDU    #fx_20_second_wait       ; E66D cee673  다음 틱부터의 핸들러
        STU    ,Y                       ; E670 efa4  먼저 기다림
        RTS                             ; E672 39
fx_20_second_wait
        LDX    fx20_second_timer        ; E673 be62f0  남은 틱
        LEAX   <<-1,X                   ; E676 301f  한 틱 감소
        STX    fx20_second_timer        ; E678 bf62f0
        BNE    loc_E6B8                 ; E67B 263b
        LDU    #fx_20_second_begin      ; E67D cee683  다음 틱부터의 핸들러
        STU    ,Y                       ; E680 efa4  한 틱 뒤 연속 타격 시작
        RTS                             ; E682 39
fx_20_second_begin
        LDA    #$0B                     ; E683 860b  시작 감쇠 $0B
        STA    fx20_second_atten        ; E685 b762f7  다음 단계용으로 보관
fx_20_second_burst
        LDU    #fx_20_second_patch      ; E688 cee64c  왼쪽, 연결 2
        JSR    ym_load_effect           ; E68B bd8474  키 오프, 음색 데이터를 채널에 씀
        LDD    #$0080                   ; E68E cc0080  타격당 128 틱
        STD    fx20_second_timer        ; E691 fd62f0
        LDA    #$31                     ; E694 8631  음 D3
        STA    fx20_second_pitch        ; E696 b762f5
        JSR    ym_set_note              ; E699 bdf39d
        CLR    fx20_second_glide_tick   ; E69C 7f62f2
        CLR    fx20_second_wob_tick     ; E69F 7f62f3
        CLR    fx20_second_fade_tick    ; E6A2 7f62f4
        LDA    fx20_second_atten        ; E6A5 b662f7
        LDB    #$02                     ; E6A8 c602  음색 데이터의 연결 2
        JSR    fx_set_level_side        ; E6AA bde0de
        CLR    fx20_second_wob_idx      ; E6AD 7f62f6  표의 처음
        JSR    ym_key_on                ; E6B0 bd84e3
        LDU    #fx_20_second_step       ; E6B3 cee6b9  다음 틱부터의 핸들러
        STU    ,Y                       ; E6B6 efa4
loc_E6B8
        RTS                             ; E6B8 39
fx_20_second_step
        LDX    fx20_second_timer        ; E6B9 be62f0  남은 틱
        LEAX   <<-1,X                   ; E6BC 301f  한 틱 감소
        STX    fx20_second_timer        ; E6BE bf62f0
        BNE    loc_E6D7                 ; E6C1 2614
        LDA    fx20_second_atten        ; E6C3 b662f7
        ADDA   #$03                     ; E6C6 8b03  다음 타격: 3단계 작게
        CMPA   #$20                     ; E6C8 8120  마지막 타격이 끝남: 끝
        LBCC   fx_end_left              ; E6CA 1024ff39
        STA    fx20_second_atten        ; E6CE b762f7  다음 단계용으로 보관
        LDU    #fx_20_second_burst      ; E6D1 cee688  다음 틱부터의 핸들러
        STU    ,Y                       ; E6D4 efa4
        RTS                             ; E6D6 39
loc_E6D7
        INC    fx20_second_glide_tick   ; E6D7 7c62f2
        LDA    fx20_second_glide_tick   ; E6DA b662f2
        CMPA   #$0A                     ; E6DD 810a  10틱마다: 미끄러짐
        BNE    loc_E6F2                 ; E6DF 2611
        CLR    fx20_second_glide_tick   ; E6E1 7f62f2
        LDA    fx20_second_pitch        ; E6E4 b662f5
        CMPA   #$10                     ; E6E7 8110  미끄러짐의 하한
        BLE    loc_E6F2                 ; E6E9 2f07
        DECA                            ; E6EB 4a  한 단계 아래로
        STA    fx20_second_pitch        ; E6EC b762f5
        JSR    ym_set_note              ; E6EF bdf39d  새 음높이, 보이스는 계속 울림
loc_E6F2
        INC    fx20_second_wob_tick     ; E6F2 7c62f3
        LDA    fx20_second_wob_tick     ; E6F5 b662f3
        CMPA   #$01                     ; E6F8 8101  틱마다: 떨림
        BNE    loc_E6B8                 ; E6FA 26bc
        CLR    fx20_second_wob_tick     ; E6FC 7f62f3
        INC    fx20_second_wob_idx      ; E6FF 7c62f6  표의 다음 항목
        LDB    fx20_second_wob_idx      ; E702 f662f6
        ANDB   #$7F                     ; E705 c47f  128단계짜리 표
        LDX    #rnd_semitones           ; E707 8ef493
        LDA    fx20_second_pitch        ; E70A b662f5
        ADDA   B,X                      ; E70D ab85  부호 있는 변화량, 변수에 보관
        STA    fx20_second_pitch        ; E70F b762f5
        JSR    ym_set_note              ; E712 bdf39d  새 음높이, 보이스는 계속 울림
        RTS                             ; E715 39

* 사운드 $1D 둘째 보이스의 음색 데이터: 왼쪽, 피드백 0, 연결 2 = 캐리어 1개(C2)
fx_1d_second_patch
        FCB    $42,$00,$00,$40,$00,$18,$9F,$C0,$B3,$21,$10,$12,$90,$80,$04,$15,$12,$1B,$90,$00,$34,$70,$00,$14,$90,$C0,$0F ; E716

* 사운드 $1D의 둘째 보이스, 왼쪽: 잦아드는 메아리. 128틱(0.26초) 기다린 뒤 129틱마다 음색 데이터를 다시 울리며 매번 3단계(2.25 dB) 작아진다: 7번, 감쇠 $0D~$1F.
* 명령에 효과음 슬롯을 하나 더 줄 수 있었을 때 fx_table_part2 에서 시작된다. 한 번 울리는 동안의 미끄러짐과 떨림은 첫째 보이스와 같다.
fx_1d_second_start
        LDD    #$0080                   ; E731 cc0080  먼저 0.26 초 무음
        STD    fx1d_second_timer        ; E734 fd62d8
        LDU    #fx_1d_second_wait       ; E737 cee73d  다음 틱부터의 핸들러
        STU    ,Y                       ; E73A efa4  먼저 기다림
        RTS                             ; E73C 39
fx_1d_second_wait
        LDX    fx1d_second_timer        ; E73D be62d8  남은 틱
        LEAX   <<-1,X                   ; E740 301f  한 틱 감소
        STX    fx1d_second_timer        ; E742 bf62d8
        BNE    loc_E7A0                 ; E745 2659
        LDU    #fx_1d_second_begin      ; E747 cee74d  다음 틱부터의 핸들러
        STU    ,Y                       ; E74A efa4  한 틱 뒤 연속 타격 시작
        RTS                             ; E74C 39
fx_1d_second_begin
        LDA    #$0D                     ; E74D 860d  시작 감쇠 $0D
        STA    fx1d_second_atten        ; E74F b762df  다음 단계용으로 보관
fx_1d_second_burst
        LDU    #fx_1d_second_patch      ; E752 cee716  왼쪽, 연결 2
        JSR    ym_load_effect           ; E755 bd8474  키 오프, 음색 데이터를 채널에 씀
        LDD    #$0080                   ; E758 cc0080  타격당 128 틱
        STD    fx1d_second_timer        ; E75B fd62d8
        LDA    #$36                     ; E75E 8636  음 G3
        STA    fx1d_second_pitch        ; E760 b762dd
        JSR    ym_set_note              ; E763 bdf39d
        CLR    fx1d_second_glide_tick   ; E766 7f62da
        CLR    fx1d_second_wob_tick     ; E769 7f62db
        CLR    fx1d_second_fade_tick    ; E76C 7f62dc
        LDA    fx1d_second_atten        ; E76F b662df
        LDB    #$02                     ; E772 c602  음색 데이터의 연결 2
        JSR    fx_set_level_side        ; E774 bde0de
        CLR    fx1d_second_wob_idx      ; E777 7f62de  표의 처음
        JSR    ym_key_on                ; E77A bd84e3
        LDU    #fx_1d_second_step       ; E77D cee783  다음 틱부터의 핸들러
        STU    ,Y                       ; E780 efa4
        RTS                             ; E782 39
fx_1d_second_step
        LDX    fx1d_second_timer        ; E783 be62d8  남은 틱
        LEAX   <<-1,X                   ; E786 301f  한 틱 감소
        STX    fx1d_second_timer        ; E788 bf62d8
        BNE    loc_E7A1                 ; E78B 2614
        LDA    fx1d_second_atten        ; E78D b662df
        ADDA   #$03                     ; E790 8b03  다음 타격: 3단계 작게
        CMPA   #$20                     ; E792 8120  마지막 타격이 끝남: 끝
        LBCC   fx_end_left              ; E794 1024fe6f
        STA    fx1d_second_atten        ; E798 b762df  다음 단계용으로 보관
        LDU    #fx_1d_second_burst      ; E79B cee752  다음 틱부터의 핸들러
        STU    ,Y                       ; E79E efa4
loc_E7A0
        RTS                             ; E7A0 39
loc_E7A1
        INC    fx1d_second_glide_tick   ; E7A1 7c62da
        LDA    fx1d_second_glide_tick   ; E7A4 b662da
        CMPA   #$08                     ; E7A7 8108  8틱마다: 미끄러짐
        BNE    loc_E7BC                 ; E7A9 2611
        CLR    fx1d_second_glide_tick   ; E7AB 7f62da
        LDA    fx1d_second_pitch        ; E7AE b662dd
        CMPA   #$10                     ; E7B1 8110  미끄러짐의 하한
        BLE    loc_E7BC                 ; E7B3 2f07
        DECA                            ; E7B5 4a  한 단계 아래로
        STA    fx1d_second_pitch        ; E7B6 b762dd
        JSR    ym_set_note              ; E7B9 bdf39d  새 음높이, 보이스는 계속 울림
loc_E7BC
        INC    fx1d_second_wob_tick     ; E7BC 7c62db
        LDA    fx1d_second_wob_tick     ; E7BF b662db
        CMPA   #$01                     ; E7C2 8101  틱마다: 떨림
        BNE    loc_E7A0                 ; E7C4 26da
        CLR    fx1d_second_wob_tick     ; E7C6 7f62db
        INC    fx1d_second_wob_idx      ; E7C9 7c62de  표의 다음 항목
        LDB    fx1d_second_wob_idx      ; E7CC f662de
        ANDB   #$7F                     ; E7CF c47f  128단계짜리 표
        LDX    #rnd_semitones           ; E7D1 8ef493
        LDA    fx1d_second_pitch        ; E7D4 b662dd
        ADDA   B,X                      ; E7D7 ab85  부호 있는 변화량, 변수에 보관
        STA    fx1d_second_pitch        ; E7D9 b762dd
        JSR    ym_set_note              ; E7DC bdf39d  새 음높이, 보이스는 계속 울림
        RTS                             ; E7DF 39
