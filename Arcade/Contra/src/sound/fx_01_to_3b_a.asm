* fx_01_to_3b_a - 시작 주소 $C845
* 효과음 프로그램 $01-$3B, 앞부분.

* 효과음 프로그램 $01-$3B . 시작 루틴: 표 fx_table (명령 번호 * 2)과 fx_table_part2 ($1C-$24 의 둘째 보이스).
* 모든 효과음은 보이스 슬롯 하나(YM2151 채널 0-2)에서 돈다. 핸들러는 틱( 2.0025 ms)마다 한 번 Y = 슬롯의 핸들러 워드 포인터로 호출된다.
* LDU #x / STU ,Y는 다음 틱부터 x를 핸들러로 삼고, fx_end 는 거기에 보이스 정지 루틴을 넣는다. 효과음의 변수는 고정 RAM이므로 같은 효과음이 동시에 두 번 울릴 수 없다.
* 음색 데이터 = 27 바이트: +0 레지스터 $20 (b7 오른쪽, b6 왼쪽, b5-3 피드백, b2-0 연결)  +1 레지스터 $30 음높이 소수부  +2 레지스터 $38 LFO 감도, 이어서 4 * 6바이트, 오퍼레이터 M1 C1 M2 C2 순:
* +0 DT1/MUL ($40)  +1 TL ($60), b7 = 효과음 감쇠를 더함  +2 KS/AR ($80)  +3 AMS/D1R ($A0)  +4 DT2/D2R ($C0)  +5 D1L/RR ($E0)
* 감쇠: 1 = 0.75 dB, 캐리어의 TL을 대신한다. 연결: YM2151 오퍼레이터 알고리즘 0-7, 어느 오퍼레이터가 캐리어인지 정한다.
* 음높이는 세 종류: 8비트 반음(0 = C#0), 압축 음(b6-4 옥타브, b3-0 반음, 0 = C#), 1/64 반음 단위의 16 비트. 주석의 음이름은 MUL과 디튠을 적용하기 전의 YM2151 음이다.
* 압축 음에서 반음 값 C-F는 다음 옥타브로 넘어간다: 바이트를 줄이는 미끄러짐은 x0에서 아래 옥타브의 반음 15 로 뛰어 3반음 올라간 뒤 다시 내려간다.
* 떨림: 단계마다 표 값을 저장된 음높이에 더한다(ADDED). 그래서 음높이가 이리저리 움직이며 표의 합만큼 밀려간다.
* 사운드 $07-$0C 와 $1C-$2E 는 오른쪽 / 왼쪽 / 양쪽의 세 개 한 벌이다. 모노에서는 fx_mono_map 가 앞의 둘을 셋째로 바꾼다.
* 사운드 $18의 음색 데이터: 양쪽, 피드백 2, 연결 5 = 캐리어 3개
fx_18_patch
        FCB    $D5,$00,$00,$03,$19,$1F,$0A,$01,$FF,$03,$10,$1F,$85,$00,$29,$05,$10,$1F,$81,$00,$2A,$02,$10,$1F,$82,$00,$19 ; C845

* 사운드 $18 : 160 틱( 0.32 초). A1 에서 시작. 5틱마다 떨림, 32 틱마다 -3과 0을 번갈아 뜀.
* 메인 CPU 리스팅에서 사운드 테스트 목록 b2:6901 외에는 직접 요청을 찾지 못함
fx_18_start
        LDU    #fx_18_patch             ; C860 cec845  양쪽, 연결 5
        JSR    ym_load_effect           ; C863 bd8474  키 오프, 음색 데이터를 채널에 씀
        LDD    #$0C05                   ; C866 cc0c05  감쇠 $0C, 연결 5
        JSR    ym_set_level             ; C869 bdf3e5
        LDD    #$00A0                   ; C86C cc00a0  160틱(0.32초)
        STD    fx18_timer               ; C86F fd61c0
        LDA    #$18                     ; C872 8618  음 A1
        STA    fx18_pitch               ; C874 b761c6
        JSR    ym_set_note              ; C877 bdf39d
        JSR    ym_key_on                ; C87A bd84e3
        CLR    fx18_wob_tick            ; C87D 7f61c2
        CLR    fx18_jump_tick           ; C880 7f61c3
        CLR    fx18_wob_idx             ; C883 7f61c4  표의 처음
        CLR    fx18_jump_flip           ; C886 7f61c5
        LDU    #fx_18_step              ; C889 cec88f  다음 틱부터의 핸들러
        STU    ,Y                       ; C88C efa4
        RTS                             ; C88E 39
fx_18_step
        LDX    fx18_timer               ; C88F be61c0  남은 틱
        LEAX   <<-1,X                   ; C892 301f  한 틱 감소
        STX    fx18_timer               ; C894 bf61c0
        BNE    loc_C89C                 ; C897 2603
        JMP    fx_end                   ; C899 7ecb2d  시간이 다 됨
loc_C89C
        INC    fx18_jump_tick           ; C89C 7c61c3
        LDA    fx18_jump_tick           ; C89F b661c3
        CMPA   #$20                     ; C8A2 8120  32틱마다
        BCS    loc_C8C0                 ; C8A4 251a
        CLR    fx18_jump_tick           ; C8A6 7f61c3
        LDA    fx18_jump_flip           ; C8A9 b661c5
        BEQ    loc_C8B5                 ; C8AC 2707  첫째, 셋째 ... 도약: 3 낮춤
        LDA    #$00                     ; C8AE 8600  이번에는 변화 없음
        CLR    fx18_jump_flip           ; C8B0 7f61c5
        BRA    loc_C8BA                 ; C8B3 2005
loc_C8B5
        LDA    #$FD                     ; C8B5 86fd  -3
        INC    fx18_jump_flip           ; C8B7 7c61c5
loc_C8BA
        ADDA   fx18_pitch               ; C8BA bb61c6
        STA    fx18_pitch               ; C8BD b761c6
loc_C8C0
        INC    fx18_wob_tick            ; C8C0 7c61c2
        LDA    fx18_wob_tick            ; C8C3 b661c2
        CMPA   #$05                     ; C8C6 8105  5틱마다
        BNE    loc_C8E3                 ; C8C8 2619
        CLR    fx18_wob_tick            ; C8CA 7f61c2
        INC    fx18_wob_idx             ; C8CD 7c61c4  다음 항목
        LDA    fx18_wob_idx             ; C8D0 b661c4
        ANDA   #$7F                     ; C8D3 847f  128단계짜리 표
        LDX    #rnd_semitones           ; C8D5 8ef493
        LDA    A,X                      ; C8D8 a686
        ADDA   fx18_pitch               ; C8DA bb61c6
        STA    fx18_pitch               ; C8DD b761c6
        JSR    ym_set_note              ; C8E0 bdf39d  새 음높이, 보이스는 계속 울림
loc_C8E3
        RTS                             ; C8E3 39

* 사운드 $19의 음색 데이터: 양쪽, 피드백 7, 연결 5 = 캐리어 3개
fx_19_patch
        FCB    $FD,$00,$00,$10,$1F,$9E,$1D,$00,$07,$41,$00,$DE,$1D,$C0,$05,$71,$00,$9F,$1F,$80,$08,$21,$00,$DF,$1F,$40,$0A ; C8E4

* 사운드 $19 : 64 틱( 0.26 초)씩 두 번. 음높이는 틱마다 C#4와 C#3(한 옥타브)을 오간다. 감쇠는 8틱마다 1씩 늘고 두 번째에 처음부터 다시 시작한다.
* 메인 CPU가 E5CA 에서 요청. 게임에서: 보행 로봇(유형 20 )의 발소리
fx_19_start
        LDU    #fx_19_patch             ; C8FF cec8e4  양쪽, 연결 5
        JSR    ym_load_effect           ; C902 bd8474  키 오프, 음색 데이터를 채널에 씀
        LDD    #$0705                   ; C905 cc0705  감쇠 $07, 연결 5
        STA    fx19_atten               ; C908 b761ca  다음 단계용으로 보관
        JSR    ym_set_level             ; C90B bdf3e5
        LDD    #$0C00                   ; C90E cc0c00  C#4
        JSR    ym_set_pitch             ; C911 bd850c
        LDD    #$4002                   ; C914 cc4002  64틱짜리 구간 2개
        STD    fx19_tick                ; C917 fd61c8
        LDU    #fx_19_step              ; C91A cec922  다음 틱부터의 핸들러
        STU    ,Y                       ; C91D efa4
        JMP    ym_key_on                ; C91F 7e84e3
fx_19_step
        DEC    fx19_tick                ; C922 7a61c8
        BEQ    loc_C94E                 ; C925 2727
        LDA    fx19_tick                ; C927 b661c8
        ANDA   #$07                     ; C92A 8407  8틱마다
        BNE    loc_C93B                 ; C92C 260d
        LDA    fx19_atten               ; C92E b661ca
        ADDA   #$01                     ; C931 8b01  한 단계(0.75 dB) 작게
        STA    fx19_atten               ; C933 b761ca  다음 단계용으로 보관
        LDB    #$05                     ; C936 c605  음색 데이터의 연결 5
        JSR    ym_set_level             ; C938 bdf3e5
loc_C93B
        LDA    fx19_tick                ; C93B b661c8
        BITA   #$01                     ; C93E 8501  틱마다 번갈아
        BEQ    loc_C948                 ; C940 2706
        LDD    #$0900                   ; C942 cc0900  낮은 음 C#3
        JMP    ym_set_pitch             ; C945 7e850c  새 음높이, 보이스는 계속 울림
loc_C948
        LDD    #$0C00                   ; C948 cc0c00  높은 음 C#4
        JMP    ym_set_pitch             ; C94B 7e850c  새 음높이, 보이스는 계속 울림
loc_C94E
        DEC    fx19_repeats             ; C94E 7a61c9
        LBEQ   fx_end                   ; C951 102701d8
        LDA    #$40                     ; C955 8640  두 번째: 시작 음량으로 되돌림
        STA    fx19_tick                ; C957 b761c8
        LDD    #$0705                   ; C95A cc0705  감쇠 $07, 연결 5
        STA    fx19_atten               ; C95D b761ca  다음 단계용으로 보관
        JMP    ym_set_level             ; C960 7ef3e5

* 사운드 $0E의 음색 데이터: 양쪽, 피드백 7, 연결 3 = 캐리어 1개(C2)
fx_0e_patch
        FCB    $FB,$00,$00,$33,$26,$D4,$04,$C4,$F7,$36,$21,$9F,$08,$05,$27,$30,$12,$DF,$07,$04,$37,$31,$00,$5F,$85,$C2,$AC ; C963

* 사운드 $0E : 양쪽, 최대 192 틱( 0.38 초). D#4에서 시작, 감쇠 $05 . 5틱마다 1단계 아래로, 하한 없음. 틱마다 떨림(표 rnd_semitones, 16 항목, 합 +2).
* 마지막 144틱에는 감쇠가 7틱마다 1씩 는다(약 $19까지. 소리를 끝낼 한계 $70에는 이르지 않음). 음량 단계가 있는 틱에는 미끄러짐과 떨림이 쉰다.
* 메인 CPU가 9941 에서 요청. 게임에서: 플레이어 소총, 기지 스테이지
fx_0e_start
        LDU    #fx_0e_patch             ; C97E cec963  양쪽, 연결 3
        JSR    ym_load_effect           ; C981 bd8474  키 오프, 음색 데이터를 채널에 씀
        LDD    #$00C0                   ; C984 cc00c0  192틱(0.38초)
        STD    fx0e_timer               ; C987 fd6178
        CLR    fx0e_glide_tick          ; C98A 7f617a
        LDA    #$32                     ; C98D 8632  반음 50 = D#4
        STA    fx0e_pitch               ; C98F b7617d
        JSR    ym_set_semitone          ; C992 bdf3c3
        CLR    fx0e_wob_tick            ; C995 7f617b
        CLR    fx0e_fade_tick           ; C998 7f617c
        LDA    #$05                     ; C99B 8605  시작 감쇠 $05
        STA    fx0e_atten               ; C99D b7617f  다음 단계용으로 보관
        LDB    #$03                     ; C9A0 c603  음색 데이터의 연결 3
        JSR    ym_set_level             ; C9A2 bdf3e5
        CLR    fx0e_wob_idx             ; C9A5 7f617e  표의 처음
        JSR    ym_key_on                ; C9A8 bd84e3
        LDU    #fx_0e_step              ; C9AB cec9b1  다음 틱부터의 핸들러
        STU    ,Y                       ; C9AE efa4
        RTS                             ; C9B0 39
fx_0e_step
        LDX    fx0e_timer               ; C9B1 be6178  남은 틱
        LEAX   <<-1,X                   ; C9B4 301f  한 틱 감소
        STX    fx0e_timer               ; C9B6 bf6178
        BNE    loc_C9BE                 ; C9B9 2603
        JMP    fx_end                   ; C9BB 7ecb2d  시간이 다 됨
loc_C9BE
        CMPX   #$0090                   ; C9BE 8c0090  음량은 마지막 144틱에만 줄어듦
        BCC    loc_C9E4                 ; C9C1 2421
        INC    fx0e_fade_tick           ; C9C3 7c617c
        LDA    fx0e_fade_tick           ; C9C6 b6617c
        CMPA   #$07                     ; C9C9 8107  7틱마다: 음량 단계
        BNE    loc_C9E4                 ; C9CB 2617
        CLR    fx0e_fade_tick           ; C9CD 7f617c
        LDA    fx0e_atten               ; C9D0 b6617f
        ADDA   #$01                     ; C9D3 8b01  한 단계(0.75 dB) 작게
        CMPA   #$70                     ; C9D5 8170  너무 작음: 끝
        LBCC   fx_end                   ; C9D7 10240152
        STA    fx0e_atten               ; C9DB b7617f  다음 단계용으로 보관
        LDB    #$03                     ; C9DE c603  음색 데이터의 연결 3
        JSR    ym_set_level             ; C9E0 bdf3e5
        RTS                             ; C9E3 39
loc_C9E4
        INC    fx0e_glide_tick          ; C9E4 7c617a
        LDA    fx0e_glide_tick          ; C9E7 b6617a
        CMPA   #$05                     ; C9EA 8105  5틱마다: 미끄러짐
        BNE    loc_C9FB                 ; C9EC 260d
        CLR    fx0e_glide_tick          ; C9EE 7f617a
        LDA    fx0e_pitch               ; C9F1 b6617d
        DECA                            ; C9F4 4a  한 단계 아래로
        STA    fx0e_pitch               ; C9F5 b7617d
        JSR    ym_set_semitone          ; C9F8 bdf3c3  새 음높이, 보이스는 계속 울림
loc_C9FB
        INC    fx0e_wob_tick            ; C9FB 7c617b
        LDA    fx0e_wob_tick            ; C9FE b6617b
        CMPA   #$01                     ; CA01 8101  틱마다: 떨림
        BNE    loc_CA1E                 ; CA03 2619
        CLR    fx0e_wob_tick            ; CA05 7f617b
        INC    fx0e_wob_idx             ; CA08 7c617e  표의 다음 항목
        LDB    fx0e_wob_idx             ; CA0B f6617e
        ANDB   #$0F                     ; CA0E c40f  16단계짜리 표
        LDX    #rnd_semitones           ; CA10 8ef493
        LDA    fx0e_pitch               ; CA13 b6617d
        ADDA   B,X                      ; CA16 ab85  부호 있는 변화량, 변수에 보관
        STA    fx0e_pitch               ; CA18 b7617d
        JSR    ym_set_semitone          ; CA1B bdf3c3  새 음높이, 보이스는 계속 울림
loc_CA1E
        RTS                             ; CA1E 39

* 사운드 $0F의 음색 데이터: 양쪽, 피드백 7, 연결 3 = 캐리어 1개(C2)
fx_0f_patch
        FCB    $FB,$00,$00,$33,$26,$D4,$04,$C4,$F7,$36,$21,$9F,$08,$05,$27,$30,$12,$DF,$07,$04,$37,$31,$00,$5F,$85,$C2,$AC ; CA1F

* 사운드 $0F : 양쪽, 최대 704 틱( 1.41 초). A4 에서 시작, 감쇠 $05 . 5틱마다 1단계 아래로, 하한 없음. 틱마다 떨림(표 rnd_semitones, 16 항목, 합 +2).
* 마지막 576틱에는 감쇠가 7틱마다 1씩 는다(약 $57까지. 소리를 끝낼 한계 $70에는 이르지 않음). 음량 단계가 있는 틱에는 미끄러짐과 떨림이 쉰다.
* 메인 CPU가 9E24 에서 요청. 게임에서: 플레이어 소총
fx_0f_start
        LDU    #fx_0f_patch             ; CA3A ceca1f  양쪽, 연결 3
        JSR    ym_load_effect           ; CA3D bd8474  키 오프, 음색 데이터를 채널에 씀
        LDD    #$02C0                   ; CA40 cc02c0  704틱(1.41초)
        STD    fx0f_timer               ; CA43 fd6180
        CLR    fx0f_glide_tick          ; CA46 7f6182
        LDA    #$38                     ; CA49 8638  반음 56 = A4
        STA    fx0f_pitch               ; CA4B b76185
        JSR    ym_set_semitone          ; CA4E bdf3c3
        CLR    fx0f_wob_tick            ; CA51 7f6183
        CLR    fx0f_fade_tick           ; CA54 7f6184
        LDA    #$05                     ; CA57 8605  시작 감쇠 $05
        STA    fx0f_atten               ; CA59 b76187  다음 단계용으로 보관
        LDB    #$03                     ; CA5C c603  음색 데이터의 연결 3
        JSR    ym_set_level             ; CA5E bdf3e5
        CLR    fx0f_wob_idx             ; CA61 7f6186  표의 처음
        JSR    ym_key_on                ; CA64 bd84e3
        LDU    #fx_0f_step              ; CA67 ceca6d  다음 틱부터의 핸들러
        STU    ,Y                       ; CA6A efa4
        RTS                             ; CA6C 39
fx_0f_step
        LDX    fx0f_timer               ; CA6D be6180  남은 틱
        LEAX   <<-1,X                   ; CA70 301f  한 틱 감소
        STX    fx0f_timer               ; CA72 bf6180
        BNE    loc_CA7A                 ; CA75 2603
        JMP    fx_end                   ; CA77 7ecb2d  시간이 다 됨
loc_CA7A
        CMPX   #$0240                   ; CA7A 8c0240  음량은 마지막 576틱에만 줄어듦
        BCC    loc_CAA0                 ; CA7D 2421
        INC    fx0f_fade_tick           ; CA7F 7c6184
        LDA    fx0f_fade_tick           ; CA82 b66184
        CMPA   #$07                     ; CA85 8107  7틱마다: 음량 단계
        BNE    loc_CAA0                 ; CA87 2617
        CLR    fx0f_fade_tick           ; CA89 7f6184
        LDA    fx0f_atten               ; CA8C b66187
        ADDA   #$01                     ; CA8F 8b01  한 단계(0.75 dB) 작게
        CMPA   #$70                     ; CA91 8170  너무 작음: 끝
        LBCC   fx_end                   ; CA93 10240096
        STA    fx0f_atten               ; CA97 b76187  다음 단계용으로 보관
        LDB    #$03                     ; CA9A c603  음색 데이터의 연결 3
        JSR    ym_set_level             ; CA9C bdf3e5
        RTS                             ; CA9F 39
loc_CAA0
        INC    fx0f_glide_tick          ; CAA0 7c6182
        LDA    fx0f_glide_tick          ; CAA3 b66182
        CMPA   #$05                     ; CAA6 8105  5틱마다: 미끄러짐
        BNE    loc_CAB7                 ; CAA8 260d
        CLR    fx0f_glide_tick          ; CAAA 7f6182
        LDA    fx0f_pitch               ; CAAD b66185
        DECA                            ; CAB0 4a  한 단계 아래로
        STA    fx0f_pitch               ; CAB1 b76185
        JSR    ym_set_semitone          ; CAB4 bdf3c3  새 음높이, 보이스는 계속 울림
loc_CAB7
        INC    fx0f_wob_tick            ; CAB7 7c6183
        LDA    fx0f_wob_tick            ; CABA b66183
        CMPA   #$01                     ; CABD 8101  틱마다: 떨림
        BNE    loc_CADA                 ; CABF 2619
        CLR    fx0f_wob_tick            ; CAC1 7f6183
        INC    fx0f_wob_idx             ; CAC4 7c6186  표의 다음 항목
        LDB    fx0f_wob_idx             ; CAC7 f66186
        ANDB   #$0F                     ; CACA c40f  16단계짜리 표
        LDX    #rnd_semitones           ; CACC 8ef493
        LDA    fx0f_pitch               ; CACF b66185
        ADDA   B,X                      ; CAD2 ab85  부호 있는 변화량, 변수에 보관
        STA    fx0f_pitch               ; CAD4 b76185
        JSR    ym_set_semitone          ; CAD7 bdf3c3  새 음높이, 보이스는 계속 울림
loc_CADA
        RTS                             ; CADA 39

* 사운드 $37의 음색 데이터: 양쪽, 피드백 0, 연결 1 = 캐리어 1개(C2)
fx_37_patch
        FCB    $C1,$00,$00,$00,$08,$1A,$02,$01,$33,$00,$08,$1A,$02,$C1,$33,$00,$0C,$1A,$0C,$01,$33,$00,$06,$1F,$82,$C1,$36 ; CADB

* 사운드 $37 : 250 틱( 0.50 초). C#4에서 시작, 틱마다 떨림(표 rnd_semitones, 32 항목, 합 +0), 음이 $17 보다 높은 동안 64 틱마다 압축 음에서 $0C 뺌.
* 메인 CPU가 8BCA 8C5A 8FB8 8FE7 9522 에서 요청. 게임에서: 물: 들어감, 나옴, 잠수, 죽음
fx_37_start
        LDU    #fx_37_patch             ; CAF6 cecadb  양쪽, 연결 1
        JSR    ym_load_effect           ; CAF9 bd8474  키 오프, 음색 데이터를 채널에 씀
        LDA    #$07                     ; CAFC 8607  시작 감쇠 $07
        LDB    #$01                     ; CAFE c601  음색 데이터의 연결 1
        JSR    ym_set_level             ; CB00 bdf3e5
        LDD    #$00FA                   ; CB03 cc00fa  250틱(0.50초)
        STD    fx37_timer               ; CB06 fd62a8
        CLR    fx37_glide_tick          ; CB09 7f62aa
        LDA    #$40                     ; CB0C 8640  음 C#4
        STA    fx37_pitch               ; CB0E b762ac
        JSR    ym_set_note              ; CB11 bdf39d
        CLR    fx37_unused              ; CB14 7f62ab
        CLR    fx37_wob_idx             ; CB17 7f62ad  표의 처음
        JSR    ym_key_on                ; CB1A bd84e3
        LDU    #fx_37_step              ; CB1D cecb23  다음 틱부터의 핸들러
        STU    ,Y                       ; CB20 efa4
        RTS                             ; CB22 39
fx_37_step
        LDX    fx37_timer               ; CB23 be62a8  남은 틱
        LEAX   <<-1,X                   ; CB26 301f  한 틱 감소
        STX    fx37_timer               ; CB28 bf62a8
        BNE    loc_CB33                 ; CB2B 2606

* 효과음의 끝: 다음 틱의 핸들러는 보이스 정지 루틴(키 오프, 슬롯 해제)
fx_end  LDU    #chan_stop               ; CB2D ce80ed  보이스 정지: 키 오프, 슬롯 해제
        STU    ,Y                       ; CB30 efa4
        RTS                             ; CB32 39
loc_CB33
        INC    fx37_glide_tick          ; CB33 7c62aa
        LDA    fx37_glide_tick          ; CB36 b662aa
        CMPA   #$40                     ; CB39 8140  64틱마다
        BNE    loc_CB4F                 ; CB3B 2612
        CLR    fx37_glide_tick          ; CB3D 7f62aa
        LDA    fx37_pitch               ; CB40 b662ac
        CMPA   #$17                     ; CB43 8117  도약의 하한
        BLE    loc_CB4F                 ; CB45 2f08
        SUBA   #$0C                     ; CB47 800c  $0C 낮춤
        STA    fx37_pitch               ; CB49 b762ac
        JSR    ym_set_note              ; CB4C bdf39d  새 음높이, 보이스는 계속 울림
loc_CB4F
        INC    fx37_wob_idx             ; CB4F 7c62ad  표의 다음 항목
        LDB    fx37_wob_idx             ; CB52 f662ad
        ANDB   #$1F                     ; CB55 c41f  32단계짜리 표
        LDX    #rnd_semitones           ; CB57 8ef493
        LDA    fx37_pitch               ; CB5A b662ac
        ADDA   B,X                      ; CB5D ab85  부호 있는 변화량, 변수에 보관
        STA    fx37_pitch               ; CB5F b762ac
        JSR    ym_set_note              ; CB62 bdf39d  새 음높이, 보이스는 계속 울림
        RTS                             ; CB65 39

* 사운드 $11 전반부의 음색 데이터: 양쪽, 피드백 7, 연결 0 = 캐리어 1개( C2 )
fx_11_patch1
        FCB    $F8,$00,$00,$08,$14,$1F,$9F,$C0,$B4,$00,$0A,$1F,$90,$80,$04,$00,$10,$1F,$90,$00,$34,$00,$03,$1F,$90,$00,$04 ; CB66

* 사운드 $11 후반부의 음색 데이터: 양쪽, 피드백 7, 연결 4 = 캐리어 2개
fx_11_patch2
        FCB    $FC,$00,$00,$01,$00,$1F,$90,$DF,$B0,$01,$05,$1F,$80,$8F,$0F,$03,$00,$1F,$90,$DF,$B0,$00,$07,$1F,$90,$80,$0F ; CB81

* 사운드 $11 : 128 틱( 0.26 초), 음색 데이터가 다른 두 부분. 전반부는 D1, 감쇠 2. 64 틱 뒤 둘째 음색 데이터로 새로 키 온, C#2, 감쇠 $14 .
* 둘 다: 음이 $0A 보다 높은 동안 5틱마다 1단계 아래로, 2틱마다 떨림(표 rnd_semitones, 32 항목).
* 메인 CPU가 994F 9E3C A9E4 에서 요청. 게임에서: 기관총, 보병 유형 7의 발사
fx_11_start
        LDU    #fx_11_patch1            ; CB9C cecb66  양쪽, 연결 0
        JSR    ym_load_effect           ; CB9F bd8474  키 오프, 음색 데이터를 채널에 씀
        LDA    #$02                     ; CBA2 8602  시작 감쇠 $02
        LDB    #$00                     ; CBA4 c600  음색 데이터의 연결 0
        JSR    ym_set_level             ; CBA6 bdf3e5
        LDD    #$0080                   ; CBA9 cc0080  128틱(0.26초)
        STD    fx11_timer               ; CBAC fd6190
        CLR    fx11_glide_tick          ; CBAF 7f6192
        LDA    #$11                     ; CBB2 8611  음 D1
        STA    fx11_pitch               ; CBB4 b76194
        JSR    ym_set_note              ; CBB7 bdf39d
        CLR    fx11_wob_tick            ; CBBA 7f6193
        CLR    fx11_wob_idx             ; CBBD 7f6195  표의 처음
        JSR    ym_key_on                ; CBC0 bd84e3
        LDU    #fx_11_step              ; CBC3 cecbc9  다음 틱부터의 핸들러
        STU    ,Y                       ; CBC6 efa4
        RTS                             ; CBC8 39
fx_11_step
        LDX    fx11_timer               ; CBC9 be6190  남은 틱
        LEAX   <<-1,X                   ; CBCC 301f  한 틱 감소
        STX    fx11_timer               ; CBCE bf6190
        BNE    loc_CBD6                 ; CBD1 2603
        JMP    fx_end                   ; CBD3 7ecb2d  시간이 다 됨
loc_CBD6
        CMPX   #$0040                   ; CBD6 8c0040  중간: 음색 데이터 교체
        BNE    loc_CBF6                 ; CBD9 261b
        JSR    ym_key_off               ; CBDB bd84fc  이전 음을 끔
        LDU    #fx_11_patch2            ; CBDE cecb81  양쪽, 연결 4
        JSR    ym_load_effect           ; CBE1 bd8474  키 오프, 음색 데이터를 채널에 씀
        LDA    #$14                     ; CBE4 8614  시작 감쇠 $14
        LDB    #$04                     ; CBE6 c604  음색 데이터의 연결 4
        JSR    ym_set_level             ; CBE8 bdf3e5
        LDA    #$20                     ; CBEB 8620  음 C#2
        STA    fx11_pitch               ; CBED b76194
        JSR    ym_set_note              ; CBF0 bdf39d
        JSR    ym_key_on                ; CBF3 bd84e3
loc_CBF6
        INC    fx11_glide_tick          ; CBF6 7c6192
        LDA    fx11_glide_tick          ; CBF9 b66192
        CMPA   #$05                     ; CBFC 8105  5틱마다: 미끄러짐
        BNE    loc_CC11                 ; CBFE 2611
        CLR    fx11_glide_tick          ; CC00 7f6192
        LDA    fx11_pitch               ; CC03 b66194
        CMPA   #$0A                     ; CC06 810a  미끄러짐의 하한
        BLE    loc_CC11                 ; CC08 2f07
        DECA                            ; CC0A 4a  한 단계 아래로
        STA    fx11_pitch               ; CC0B b76194
        JSR    ym_set_note              ; CC0E bdf39d  새 음높이, 보이스는 계속 울림
loc_CC11
        INC    fx11_wob_tick            ; CC11 7c6193
        LDA    fx11_wob_tick            ; CC14 b66193
        CMPA   #$02                     ; CC17 8102  2틱마다: 떨림
        BNE    loc_CC34                 ; CC19 2619
        CLR    fx11_wob_tick            ; CC1B 7f6193
        INC    fx11_wob_idx             ; CC1E 7c6195  표의 다음 항목
        LDB    fx11_wob_idx             ; CC21 f66195
        ANDB   #$1F                     ; CC24 c41f  32단계짜리 표
        LDX    #rnd_semitones           ; CC26 8ef493
        LDA    fx11_pitch               ; CC29 b66194
        ADDA   B,X                      ; CC2C ab85  부호 있는 변화량, 변수에 보관
        STA    fx11_pitch               ; CC2E b76194
        JSR    ym_set_note              ; CC31 bdf39d  새 음높이, 보이스는 계속 울림
loc_CC34
        RTS                             ; CC34 39

* 사운드 $10의 음색 데이터: 양쪽, 피드백 6, 연결 3 = 캐리어 1개(C2)
fx_10_patch
        FCB    $F3,$00,$00,$71,$1B,$0C,$0C,$01,$A3,$70,$00,$14,$07,$01,$A4,$38,$11,$0C,$0A,$00,$61,$3F,$04,$18,$06,$0C,$16 ; CC35

* 사운드 $10 : 새 키 온 없이 떨어지는 음높이: A4 에서 64 틱 동안 틱당 1/8반음(8반음), 그 뒤 768 틱 동안 틱당 1/16 반음(48 반음, 1.54 초).
* 메인 CPU가 96EA 97C6 99D2 9EDB 에서 요청. 게임에서: 레이저, 닫힌 기지 벽의 감전
fx_10_start
        LDU    #fx_10_patch             ; CC50 cecc35  양쪽, 연결 3
        JSR    ym_load_effect           ; CC53 bd8474  키 오프, 음색 데이터를 채널에 씀
        LDA    #$05                     ; CC56 8605  시작 감쇠 $05
        LDB    #$03                     ; CC58 c603  음색 데이터의 연결 3
        JSR    ym_set_level             ; CC5A bdf3e5
        LDD    #$0E00                   ; CC5D cc0e00  A4
        STD    fx10_pitch               ; CC60 fd618a
        LDD    #$0040                   ; CC63 cc0040  64틱(0.13초)
        STD    fx10_timer               ; CC66 fd6188
        JSR    ym_key_on                ; CC69 bd84e3
        LDD    #fx_10_step1             ; CC6C cccc72  미끄러짐의 첫 부분
        STD    ,Y                       ; CC6F eda4
loc_CC71
        RTS                             ; CC71 39
fx_10_step1
        LDD    fx10_pitch               ; CC72 fc618a
        ADDD   #$FFF8                   ; CC75 c3fff8  틱당 -8/64반음
        STD    fx10_pitch               ; CC78 fd618a
        JSR    ym_set_pitch             ; CC7B bd850c  새 음높이, 보이스는 계속 울림
        LDD    fx10_timer               ; CC7E fc6188
        SUBD   #$0001                   ; CC81 830001
        STD    fx10_timer               ; CC84 fd6188
        BNE    loc_CC71                 ; CC87 26e8
        LDD    #$0300                   ; CC89 cc0300  768틱(1.54초)
        STD    fx10_timer               ; CC8C fd6188
        LDD    #fx_10_step2             ; CC8F cccc95  더 느린 둘째 부분
        STD    ,Y                       ; CC92 eda4
        RTS                             ; CC94 39
fx_10_step2
        LDD    fx10_pitch               ; CC95 fc618a
        ADDD   #$FFFC                   ; CC98 c3fffc  틱당 -4/64반음
        STD    fx10_pitch               ; CC9B fd618a
        JSR    ym_set_pitch             ; CC9E bd850c  새 음높이, 보이스는 계속 울림
        LDD    fx10_timer               ; CCA1 fc6188
        SUBD   #$0001                   ; CCA4 830001
        STD    fx10_timer               ; CCA7 fd6188
        BNE    loc_CC71                 ; CCAA 26c5
        LDD    #chan_stop               ; CCAC cc80ed  보이스의 끝
        STD    ,Y                       ; CCAF eda4
        RTS                             ; CCB1 39

* 쓰이지 않는 효과음의 음색 데이터: 양쪽, 피드백 6, 연결 3 = 캐리어 1개( C2 )
fx_unused_patch
        FCB    $F3,$00,$00,$71,$30,$0C,$0C,$01,$A3,$70,$00,$14,$07,$01,$A4,$38,$11,$0C,$0A,$00,$61,$3F,$04,$18,$06,$0C,$18 ; CCB2

* 쓰이지 않음: 표 항목도 참조도 없음. 사운드 $10 의 사본으로 자체 변수를 쓰며, 감쇠가 5 대신 $0A 이고 둘째 부분이 더 짧다(32 틱).
fx_unused_start
        LDU    #fx_unused_patch         ; CCCD ceccb2  양쪽, 연결 3
        JSR    ym_load_effect           ; CCD0 bd8474  키 오프, 음색 데이터를 채널에 씀
        LDD    #$0A03                   ; CCD3 cc0a03  감쇠 $0A, 연결 3
        JSR    ym_set_level             ; CCD6 bdf3e5
        LDD    #$0E00                   ; CCD9 cc0e00  A4
        STD    fx_unused_pitch          ; CCDC fd61ba
        LDD    #$0040                   ; CCDF cc0040  64틱(0.13초)
        STD    fx_unused_timer          ; CCE2 fd61b8
        JSR    ym_key_on                ; CCE5 bd84e3
        LDD    #fx_unused_step1         ; CCE8 ccccee  미끄러짐의 첫 부분
        STD    ,Y                       ; CCEB eda4
loc_CCED
        RTS                             ; CCED 39
fx_unused_step1
        LDD    fx_unused_pitch          ; CCEE fc61ba
        ADDD   #$FFF8                   ; CCF1 c3fff8  틱당 -8/64반음
        STD    fx_unused_pitch          ; CCF4 fd61ba
        JSR    ym_set_pitch             ; CCF7 bd850c  새 음높이, 보이스는 계속 울림
        LDD    fx_unused_timer          ; CCFA fc61b8
        SUBD   #$0001                   ; CCFD 830001
        STD    fx_unused_timer          ; CD00 fd61b8
        BNE    loc_CCED                 ; CD03 26e8
        LDD    #$0020                   ; CD05 cc0020  32틱(0.06초)
        STD    fx_unused_timer          ; CD08 fd61b8
        LDD    #fx_unused_step2         ; CD0B cccd11  더 느린 둘째 부분
        STD    ,Y                       ; CD0E eda4
        RTS                             ; CD10 39
fx_unused_step2
        LDD    fx_unused_pitch          ; CD11 fc61ba
        ADDD   #$FFFC                   ; CD14 c3fffc  틱당 -4/64반음
        STD    fx_unused_pitch          ; CD17 fd61ba
        JSR    ym_set_pitch             ; CD1A bd850c  새 음높이, 보이스는 계속 울림
        LDD    fx_unused_timer          ; CD1D fc61b8
        SUBD   #$0001                   ; CD20 830001
        STD    fx_unused_timer          ; CD23 fd61b8
        BNE    loc_CCED                 ; CD26 26c5
        LDD    #chan_stop               ; CD28 cc80ed  보이스의 끝
        STD    ,Y                       ; CD2B eda4
        RTS                             ; CD2D 39

* 사운드 $06 첫째 부분의 음색 데이터: 양쪽, 피드백 3, 연결 0 = 캐리어 1개(C2)
fx_06_patch1
        FCB    $D8,$00,$00,$01,$08,$0A,$00,$00,$0F,$00,$11,$0B,$00,$00,$0F,$01,$08,$0E,$00,$00,$0F,$01,$88,$15,$80,$00,$0F ; CD2E

* 사운드 $06 둘째 부분의 음색 데이터: 양쪽, 피드백 7, 연결 1 = 캐리어 1개(C2)
fx_06_patch2
        FCB    $F9,$00,$00,$4F,$08,$1F,$00,$DF,$FF,$4F,$08,$1F,$00,$DF,$FF,$4F,$08,$1F,$00,$1F,$FF,$4F,$87,$1F,$00,$1F,$FF ; CD49

* 사운드 $06 : 1부: A1 에서 160 틱( 0.32 초) 동안 천천히 커짐(어택 레이트 $0A-$15 ). 2부: 다른 음색 데이터, 모든 MUL 15, F6, 24 틱짜리 9단계, 매번 3씩 작아짐.
* 메인 CPU가 A8C7 A9A2 에서 요청. 게임에서: 스테이지 유형 3의 적이 들어옴 / 열림(보병 유형 4, 7)
fx_06_start
        LDU    #fx_06_patch1            ; CD64 cecd2e  양쪽, 연결 0
        JSR    ym_load_effect           ; CD67 bd8474  키 오프, 음색 데이터를 채널에 씀
        LDA    #$0A                     ; CD6A 860a  시작 감쇠 $0A
        LDB    #$00                     ; CD6C c600  음색 데이터의 연결 0
        JSR    ym_set_level             ; CD6E bdf3e5
        LDA    #$A0                     ; CD71 86a0  160틱(0.32초)
        STA    fx06_tick                ; CD73 b76138
        LDD    #$0500                   ; CD76 cc0500  A1
        STD    fx06_pitch               ; CD79 fd613a
        JSR    ym_set_pitch             ; CD7C bd850c
        JSR    ym_key_on                ; CD7F bd84e3
        LDU    #fx_06_step1             ; CD82 cecd88  다음 틱부터의 핸들러
        STU    ,Y                       ; CD85 efa4
        RTS                             ; CD87 39
fx_06_step1
        DEC    fx06_tick                ; CD88 7a6138
        BNE    loc_CDD3                 ; CD8B 2646
        LDA    #$18                     ; CD8D 8618  2부의 첫 단계: 24 틱
        STA    fx06_tick                ; CD8F b76138
        JSR    ym_key_off               ; CD92 bd84fc  이전 음을 끔
        LDU    #fx_06_patch2            ; CD95 cecd49  양쪽, 연결 1
        JSR    ym_load_effect           ; CD98 bd8474  키 오프, 음색 데이터를 채널에 씀
        LDD    #$1300                   ; CD9B cc1300  F6
        STD    fx06_pitch               ; CD9E fd613a
        JSR    ym_set_pitch             ; CDA1 bd850c
        LDD    #$0F01                   ; CDA4 cc0f01  감쇠 $0F, 연결 1
        STA    fx06_atten               ; CDA7 b76139  다음 단계용으로 보관
        JSR    ym_set_level             ; CDAA bdf3e5
        JSR    ym_key_on                ; CDAD bd84e3
        LDU    #fx_06_step2             ; CDB0 cecdb6  다음 틱부터의 핸들러
        STU    ,Y                       ; CDB3 efa4
        RTS                             ; CDB5 39
fx_06_step2
        DEC    fx06_tick                ; CDB6 7a6138
        BNE    loc_CDD3                 ; CDB9 2618
        LDA    #$18                     ; CDBB 8618  단계당 24틱
        STA    fx06_tick                ; CDBD b76138
        LDA    fx06_atten               ; CDC0 b66139
        ADDA   #$03                     ; CDC3 8b03  3단계(2.25 dB) 작게
        STA    fx06_atten               ; CDC5 b76139  다음 단계용으로 보관
        CMPA   #$28                     ; CDC8 8128  9단계 뒤( $0F ... $27 )
        LBCC   fx_end                   ; CDCA 1024fd5f
        LDB    #$01                     ; CDCE c601  음색 데이터의 연결 1
        JSR    ym_set_level             ; CDD0 bdf3e5
loc_CDD3
        RTS                             ; CDD3 39

* 사운드 $02의 음색 데이터: 양쪽, 피드백 6, 연결 3 = 캐리어 1개(C2)
fx_02_patch
        FCB    $F3,$00,$00,$70,$23,$0C,$00,$C1,$A3,$70,$08,$1F,$1E,$41,$A4,$31,$08,$0C,$09,$00,$01,$30,$10,$14,$86,$00,$06 ; CDD4

* 사운드 $02 : 끝없는 음 B2 . 사운드 $01 이 fx02_on 을 지울 때까지(또는 번호가 더 높은 명령이 슬롯을 차지할 때까지) 울린다.
* 메인 CPU 리스팅에서 요청을 찾지 못함
fx_02_start
        LDU    #fx_02_patch             ; CDEF cecdd4  양쪽, 연결 3
        JSR    ym_load_effect           ; CDF2 bd8474  키 오프, 음색 데이터를 채널에 씀
        LDA    #$10                     ; CDF5 8610  시작 감쇠 $10
        LDB    #$03                     ; CDF7 c603  음색 데이터의 연결 3
        JSR    ym_set_level             ; CDF9 bdf3e5
        LDA    #$01                     ; CDFC 8601  사운드 $01 까지 끝없이
        STA    fx02_on                  ; CDFE b76118
        LDA    #$2A                     ; CE01 862a  음 B2
        JSR    ym_set_note              ; CE03 bdf39d
        JSR    ym_key_on                ; CE06 bd84e3
        LDU    #fx_02_step              ; CE09 cece0f  다음 틱부터의 핸들러
        STU    ,Y                       ; CE0C efa4
        RTS                             ; CE0E 39
fx_02_step
        LDA    fx02_on                  ; CE0F b66118  시간 제한 없음
        BNE    loc_CE17                 ; CE12 2603
        JMP    fx_end                   ; CE14 7ecb2d  사운드 $01 이 플래그를 지움: 정지
loc_CE17
        RTS                             ; CE17 39

* 사운드 $01 : 사운드 $02 를 멈춘다: 그 플래그를 지우고 자기 보이스도 끝낸다.
* 메인 CPU 리스팅에서 요청을 찾지 못함
fx_01_start
        CLR    fx02_on                  ; CE18 7f6118  사운드 $02 의 보이스에 끝내라고 알림
        JMP    fx_end                   ; CE1B 7ecb2d  시간이 다 됨

* 사운드 $2F의 음색 데이터: 양쪽, 피드백 0, 연결 4 = 캐리어 2개
fx_2f_patch
        FCB    $C4,$00,$00,$00,$10,$0C,$00,$1F,$C0,$0F,$0C,$1F,$01,$1E,$F6,$00,$03,$1E,$00,$1F,$50,$0A,$0E,$1F,$80,$DF,$56 ; CE1E

* 사운드 $33 과 $34 의 음색 데이터: 양쪽, 피드백 0, 연결 4 = 캐리어 2개
fx_33_34_patch
        FCB    $C4,$00,$00,$00,$18,$0C,$00,$1F,$C0,$00,$0C,$5F,$01,$1E,$F6,$00,$08,$1E,$00,$1F,$50,$09,$0E,$1F,$80,$DF,$56 ; CE39

* 사운드 $32의 음색 데이터: 양쪽, 피드백 0, 연결 4 = 캐리어 2개
fx_32_patch
        FCB    $C4,$00,$00,$3D,$20,$0C,$00,$1F,$C0,$76,$08,$12,$01,$1E,$F6,$3D,$16,$1E,$00,$1F,$50,$54,$0E,$10,$80,$DF,$56 ; CE54

* 사운드 $2F : 키 온 한 번, G#1, 512 틱( 1.03 초). 변화는 모두 엔벨로프에 있다.
* 메인 CPU가 D550 에서 요청. 게임에서: 무기 상자가 열림
fx_2f_start
        LDU    #fx_2f_patch             ; CE6F cece1e  양쪽, 연결 4
        JSR    ym_load_effect           ; CE72 bd8474  키 오프, 음색 데이터를 채널에 씀
        LDD    #$0C04                   ; CE75 cc0c04  감쇠 $0C, 연결 4
        JSR    ym_set_level             ; CE78 bdf3e5
        LDD    #$0200                   ; CE7B cc0200  512틱(1.03초)
        STD    fx2f_timer               ; CE7E fd6268
        LDA    #$17                     ; CE81 8617  음 G#1
        JSR    ym_set_note              ; CE83 bdf39d
        JSR    ym_key_on                ; CE86 bd84e3
        LDU    #fx_2f_step              ; CE89 cece8f  다음 틱부터의 핸들러
        STU    ,Y                       ; CE8C efa4
        RTS                             ; CE8E 39
fx_2f_step
        LDX    fx2f_timer               ; CE8F be6268  남은 틱
        LEAX   <<-1,X                   ; CE92 301f  한 틱 감소
        STX    fx2f_timer               ; CE94 bf6268
        BNE    fx_rts_a                 ; CE97 2631
        JMP    fx_end                   ; CE99 7ecb2d  시간이 다 됨

* 사운드 $33: 키 온 한 번, D2, 160틱(0.32초).
* 메인 CPU가 DF0D 에서 요청. 게임에서: 표적 11 의 웅웅거림, 64 프레임마다
fx_33_start
        LDU    #fx_33_34_patch          ; CE9C cece39  양쪽, 연결 4
        JSR    ym_load_effect           ; CE9F bd8474  키 오프, 음색 데이터를 채널에 씀
        LDA    #$0A                     ; CEA2 860a  시작 감쇠 $0A
        LDB    #$04                     ; CEA4 c604  음색 데이터의 연결 4
        JSR    ym_set_level             ; CEA6 bdf3e5
        LDD    #$00A0                   ; CEA9 cc00a0  160틱(0.32초)
        STD    fx33_timer               ; CEAC fd6270
        LDA    #$21                     ; CEAF 8621  음 D2
        JSR    ym_set_note              ; CEB1 bdf39d
        JSR    ym_key_on                ; CEB4 bd84e3
        LDU    #fx_33_step              ; CEB7 cecebd  다음 틱부터의 핸들러
        STU    ,Y                       ; CEBA efa4
        RTS                             ; CEBC 39
fx_33_step
        LDX    fx33_timer               ; CEBD be6270  남은 틱
        LEAX   <<-1,X                   ; CEC0 301f  한 틱 감소
        STX    fx33_timer               ; CEC2 bf6270
        BNE    fx_rts_a                 ; CEC5 2603
        JMP    fx_end                   ; CEC7 7ecb2d  시간이 다 됨
fx_rts_a
        RTS                             ; CECA 39

* 사운드 $34 : $33 과 같은 음색 데이터, 한 옥타브 위( D3 ), 2단계 작게, 160 틱.
* 메인 CPU 리스팅에서 사운드 테스트 목록 b2:6901 외에는 직접 요청을 찾지 못함
fx_34_start
        LDU    #fx_33_34_patch          ; CECB cece39  양쪽, 연결 4
        JSR    ym_load_effect           ; CECE bd8474  키 오프, 음색 데이터를 채널에 씀
        LDD    #$0C04                   ; CED1 cc0c04  감쇠 $0C, 연결 4
        JSR    ym_set_level             ; CED4 bdf3e5
        LDD    #$00A0                   ; CED7 cc00a0  160틱(0.32초)
        STD    fx34_timer               ; CEDA fd6278
        LDA    #$31                     ; CEDD 8631  음 D3
        JSR    ym_set_note              ; CEDF bdf39d
        JSR    ym_key_on                ; CEE2 bd84e3
        LDU    #fx_34_step              ; CEE5 ceceeb  다음 틱부터의 핸들러
        STU    ,Y                       ; CEE8 efa4
        RTS                             ; CEEA 39
fx_34_step
        LDX    fx34_timer               ; CEEB be6278  남은 틱
        LEAX   <<-1,X                   ; CEEE 301f  한 틱 감소
        STX    fx34_timer               ; CEF0 bf6278
        BNE    fx_rts_a                 ; CEF3 26d5
        JMP    fx_end                   ; CEF5 7ecb2d  시간이 다 됨

* 사운드 $32: 키 온 한 번, D2, 160틱(0.32초).
* 메인 CPU가 DEAC 에서 요청. 게임에서: 기지의 표적 10, 64 프레임마다
fx_32_start
        LDU    #fx_32_patch             ; CEF8 cece54  양쪽, 연결 4
        JSR    ym_load_effect           ; CEFB bd8474  키 오프, 음색 데이터를 채널에 씀
        LDD    #$0D04                   ; CEFE cc0d04  감쇠 $0D, 연결 4
        JSR    ym_set_level             ; CF01 bdf3e5
        LDD    #$00A0                   ; CF04 cc00a0  160틱(0.32초)
        STD    fx32_timer               ; CF07 fd6280
        LDA    #$21                     ; CF0A 8621  음 D2
        JSR    ym_set_note              ; CF0C bdf39d
        JSR    ym_key_on                ; CF0F bd84e3
        LDU    #fx_32_step              ; CF12 cecf18  다음 틱부터의 핸들러
        STU    ,Y                       ; CF15 efa4
        RTS                             ; CF17 39
fx_32_step
        LDX    fx32_timer               ; CF18 be6280  남은 틱
        LEAX   <<-1,X                   ; CF1B 301f  한 틱 감소
        STX    fx32_timer               ; CF1D bf6280
        BNE    fx_rts_a                 ; CF20 26a8
        JMP    fx_end                   ; CF22 7ecb2d  시간이 다 됨

* 사운드 $03의 음색 데이터: 양쪽, 피드백 5, 연결 3 = 캐리어 1개(C2)
fx_03_patch
        FCB    $EB,$00,$00,$40,$20,$0D,$00,$1F,$C0,$40,$08,$5F,$01,$1E,$F0,$20,$08,$1E,$00,$1F,$50,$77,$11,$12,$80,$DF,$57 ; CF25

* 사운드 $03 : 384 틱( 0.77 초): A3, 48 틱 뒤 새 키 온 없이 E4 .
* 메인 CPU가 89FB 에서 요청. 게임에서: 추가 목숨
fx_03_start
        LDU    #fx_03_patch             ; CF40 cecf25  양쪽, 연결 3
        JSR    ym_load_effect           ; CF43 bd8474  키 오프, 음색 데이터를 채널에 씀
        LDA    #$12                     ; CF46 8612  시작 감쇠 $12
        LDB    #$03                     ; CF48 c603  음색 데이터의 연결 3
        JSR    ym_set_level             ; CF4A bdf3e5
        LDD    #$0180                   ; CF4D cc0180  384틱(0.77초)
        STD    fx03_timer               ; CF50 fd6120
        LDA    #$38                     ; CF53 8638  음 A3
        JSR    ym_set_note              ; CF55 bdf39d
        JSR    ym_key_on                ; CF58 bd84e3
        LDU    #fx_03_step              ; CF5B cecf61  다음 틱부터의 핸들러
        STU    ,Y                       ; CF5E efa4
        RTS                             ; CF60 39
fx_03_step
        LDX    fx03_timer               ; CF61 be6120  남은 틱
        LEAX   <<-1,X                   ; CF64 301f  한 틱 감소
        STX    fx03_timer               ; CF66 bf6120
        BNE    loc_CF6E                 ; CF69 2603
        JMP    fx_end                   ; CF6B 7ecb2d  시간이 다 됨
loc_CF6E
        CMPX   #$0150                   ; CF6E 8c0150  시작하고 48 틱 뒤
        BNE    loc_CF78                 ; CF71 2605
        LDA    #$43                     ; CF73 8643  둘째 음 E4, 새 키 온 없음
        JSR    ym_set_note              ; CF75 bdf39d  새 음높이, 보이스는 계속 울림
loc_CF78
        RTS                             ; CF78 39

* 사운드 $15의 음색 데이터: 양쪽, 피드백 0, 연결 4 = 캐리어 2개
fx_15_patch
        FCB    $C4,$00,$00,$78,$0A,$1F,$00,$00,$F5,$38,$00,$1A,$00,$0F,$F6,$32,$05,$1F,$00,$00,$F5,$72,$00,$1A,$00,$0F,$F7 ; CF79

* 사운드 $14의 음색 데이터: 양쪽, 피드백 0, 연결 4 = 캐리어 2개
fx_14_patch
        FCB    $C4,$00,$00,$78,$0A,$1F,$00,$00,$F5,$38,$00,$1A,$00,$0F,$F5,$7F,$40,$DF,$00,$C0,$FF,$3F,$00,$DF,$00,$00,$FA ; CF94

* 사운드 $15 : $14 와 같은 프로그램, 다른 음색 데이터.
* 메인 CPU가 B551 D0E4 D9A2 D9EB DAAF DAF8 E125 E1B7 ... 에서 요청. 게임에서: 명중했으나 적이 살아남음
fx_15_start
        LDU    #fx_15_patch             ; CFAF cecf79  양쪽, 연결 4
        BRA    fx_14_15_start           ; CFB2 2003

* 사운드 $14 : 32 틱( 64 ms). C#4에서 시작. 틱마다 fx_note_steps 의 값을 더하고(16 항목, 합 +0), 세 틱마다 1을 더 더한다.
* 메인 CPU가 935D 에서 요청. 게임에서: 플레이어 탄이 기지 뒷벽에서 끝남
fx_14_start
        LDU    #fx_14_patch             ; CFB4 cecf94  양쪽, 연결 4

* $14 와 $15 의 공통 부분, U = 음색 데이터
fx_14_15_start
        JSR    ym_load_effect           ; CFB7 bd8474  키 오프, 음색 데이터를 채널에 씀
        LDA    #$08                     ; CFBA 8608  시작 감쇠 $08
        LDB    #$04                     ; CFBC c604  음색 데이터의 연결 4
        JSR    ym_set_level             ; CFBE bdf3e5
        LDD    #$0020                   ; CFC1 cc0020  32틱(0.06초)
        STD    fx14_timer               ; CFC4 fd61a8
        LDA    #$40                     ; CFC7 8640  음 C#4
        STA    fx14_pitch               ; CFC9 b761aa
        JSR    ym_set_note              ; CFCC bdf39d
        CLR    fx14_wob_idx             ; CFCF 7f61ab  표의 처음
        CLR    fx14_glide_tick          ; CFD2 7f61ac
        JSR    ym_key_on                ; CFD5 bd84e3
        LDU    #fx_14_15_step           ; CFD8 cecfde  다음 틱부터의 핸들러
        STU    ,Y                       ; CFDB efa4
        RTS                             ; CFDD 39
fx_14_15_step
        LDX    fx14_timer               ; CFDE be61a8  남은 틱
        LEAX   <<-1,X                   ; CFE1 301f  한 틱 감소
        STX    fx14_timer               ; CFE3 bf61a8
        BNE    loc_CFEB                 ; CFE6 2603
        JMP    fx_end                   ; CFE8 7ecb2d  시간이 다 됨
loc_CFEB
        INC    fx14_wob_idx             ; CFEB 7c61ab  표의 다음 항목
        LDB    fx14_wob_idx             ; CFEE f661ab
        ANDB   #$0F                     ; CFF1 c40f  16단계짜리 표
        LDX    #fx_note_steps           ; CFF3 8ef513  여기서만 쓰는 16 단계짜리 표
        LDA    fx14_pitch               ; CFF6 b661aa
        ADDA   B,X                      ; CFF9 ab85  부호 있는 변화량
        INC    fx14_glide_tick          ; CFFB 7c61ac  3까지 셈
        LDB    fx14_glide_tick          ; CFFE f661ac
        CMPB   #$03                     ; D001 c103  세 틱마다
        BNE    loc_D009                 ; D003 2604
        CLR    fx14_glide_tick          ; D005 7f61ac
        INCA                            ; D008 4c  한 단계 위로
loc_D009
        STA    fx14_pitch               ; D009 b761aa
        JSR    ym_set_note              ; D00C bdf39d  새 음높이, 보이스는 계속 울림
        RTS                             ; D00F 39

* 사운드 $0D의 음색 데이터: 양쪽, 피드백 7, 연결 4 = 캐리어 2개
fx_0d_patch
        FCB    $FC,$00,$00,$01,$20,$14,$00,$01,$1A,$02,$00,$14,$8F,$00,$16,$00,$12,$18,$00,$54,$A5,$01,$00,$14,$81,$00,$16 ; D010

* 사운드 $0D : 384 틱( 0.77 초). G2 에서 시작, 틱마다 떨림(표 rnd_semitones, 128 항목, 합 +0). 마지막 100 틱에는 15 틱마다 2씩 낮추며 0 아래로는 가지 않음.
* 메인 CPU가 E959 에서 요청. 게임에서: 방출기 30-33
fx_0d_start
        LDU    #fx_0d_patch             ; D02B ced010  양쪽, 연결 4
        JSR    ym_load_effect           ; D02E bd8474  키 오프, 음색 데이터를 채널에 씀
        LDD    #$0704                   ; D031 cc0704  감쇠 $07, 연결 4
        JSR    ym_set_level             ; D034 bdf3e5
        LDD    #$0180                   ; D037 cc0180  384틱(0.77초)
        STD    fx0d_timer               ; D03A fd6170
        CLR    fx0d_unused              ; D03D 7f6172
        LDA    #$26                     ; D040 8626  음 G2
        STA    fx0d_pitch               ; D042 b76173
        JSR    ym_set_note              ; D045 bdf39d
        CLR    fx0d_glide_tick          ; D048 7f6175
        CLR    fx0d_wob_idx             ; D04B 7f6174  표의 처음
        JSR    ym_key_on                ; D04E bd84e3
        LDU    #fx_0d_step              ; D051 ced057  다음 틱부터의 핸들러
        STU    ,Y                       ; D054 efa4
        RTS                             ; D056 39
fx_0d_step
        LDX    fx0d_timer               ; D057 be6170  남은 틱
        LEAX   <<-1,X                   ; D05A 301f  한 틱 감소
        STX    fx0d_timer               ; D05C bf6170
        BNE    loc_D068                 ; D05F 2607
        LDU    #chan_stop               ; D061 ce80ed  시간 끝: 정지, 음높이 변화 없음
        STU    ,Y                       ; D064 efa4
        BRA    loc_D098                 ; D066 2030
loc_D068
        INC    fx0d_wob_idx             ; D068 7c6174  표의 다음 항목
        LDB    fx0d_wob_idx             ; D06B f66174
        ANDB   #$7F                     ; D06E c47f  128단계짜리 표
        LDX    #rnd_semitones           ; D070 8ef493
        LDA    fx0d_pitch               ; D073 b66173
        ADDA   B,X                      ; D076 ab85  부호 있는 변화량
        LDX    fx0d_timer               ; D078 be6170  남은 틱
        CMPX   #$0064                   ; D07B 8c0064  마지막 100틱
        BCC    loc_D092                 ; D07E 2412
        INC    fx0d_glide_tick          ; D080 7c6175
        LDB    fx0d_glide_tick          ; D083 f66175
        CMPB   #$0F                     ; D086 c10f  15틱마다
        BNE    loc_D092                 ; D088 2608
        CLR    fx0d_glide_tick          ; D08A 7f6175
        SUBA   #$02                     ; D08D 8002  미끄러짐: 2 낮춤
        BPL    loc_D092                 ; D08F 2a01  0 아래로는 안 감
        CLRA                            ; D091 4f
loc_D092
        STA    fx0d_pitch               ; D092 b76173
        JSR    ym_set_note              ; D095 bdf39d  새 음높이, 보이스는 계속 울림
loc_D098
        RTS                             ; D098 39

* 사운드 $3B의 음색 데이터: 양쪽, 피드백 0, 연결 7 = 캐리어 4개
fx_3b_patch
        FCB    $C7,$00,$00,$72,$40,$0C,$0C,$01,$0F,$74,$00,$10,$07,$01,$0F,$38,$00,$0C,$0A,$00,$0F,$32,$20,$10,$00,$0C,$1F ; D099

* 사운드 $3B : 159 틱( 0.32 초). A2 에서 시작, 음높이가 8틱에 7반음씩 거듭 오른다(모듈로 96 반음).
* 버그: 새 감쇠를 저장하지 않는다: 5틱 뒤 레벨이 3에서 4로 바뀌고 그대로 머문다(측정함). 아마 다른 효과음 같은 페이드를 의도했을 것이다.
* 메인 CPU가 81D3 에서 요청. 게임에서: 동전
fx_3b_start
        LDU    #fx_3b_patch             ; D0B4 ced099  양쪽, 연결 7
        JSR    ym_load_effect           ; D0B7 bd8474  키 오프, 음색 데이터를 채널에 씀
        LDD    #$0307                   ; D0BA cc0307  감쇠 $03, 연결 7
        STA    fx3b_atten               ; D0BD b762cd  다음 단계용으로 보관
        JSR    ym_set_level             ; D0C0 bdf3e5
        LDD    #$009F                   ; D0C3 cc009f  159틱(0.32초)
        STD    fx3b_timer               ; D0C6 fd62c8
        LDA    #$20                     ; D0C9 8620  반음 32 = A2
        STA    fx3b_pitch               ; D0CB b762cb
        JSR    ym_set_semitone          ; D0CE bdf3c3
        CLR    fx3b_fade_tick           ; D0D1 7f62ca
        CLR    fx3b_wob_idx             ; D0D4 7f62cc  표의 처음
        JSR    ym_key_on                ; D0D7 bd84e3
        LDU    #fx_3b_step              ; D0DA ced0e0  다음 틱부터의 핸들러
        STU    ,Y                       ; D0DD efa4
        RTS                             ; D0DF 39
fx_3b_step
        LDX    fx3b_timer               ; D0E0 be62c8  남은 틱
        LEAX   <<-1,X                   ; D0E3 301f  한 틱 감소
        STX    fx3b_timer               ; D0E5 bf62c8
        BNE    loc_D0ED                 ; D0E8 2603
        JMP    fx_end                   ; D0EA 7ecb2d  시간이 다 됨
loc_D0ED
        INC    fx3b_fade_tick           ; D0ED 7c62ca
        LDA    fx3b_fade_tick           ; D0F0 b662ca
        CMPA   #$05                     ; D0F3 8105  5틱마다
        BNE    loc_D104                 ; D0F5 260d
        CLR    fx3b_fade_tick           ; D0F7 7f62ca
        LDA    fx3b_atten               ; D0FA b662cd  ADDA 결과를 저장하지 않아 이 값은 늘 3
        ADDA   #$01                     ; D0FD 8b01  늘 4
        LDB    #$07                     ; D0FF c607  음색 데이터의 연결 7
        JSR    ym_set_level             ; D101 bdf3e5
loc_D104
        INC    fx3b_wob_idx             ; D104 7c62cc  표의 다음 항목
        LDB    fx3b_wob_idx             ; D107 f662cc
        ANDB   #$07                     ; D10A c407  8단계짜리 표
        LDX    #fx_3b_pitch_steps       ; D10C 8ed11b  변화량 +1 (7번), 0
        LDA    fx3b_pitch               ; D10F b662cb
        ADDA   B,X                      ; D112 ab85  부호 있는 변화량, 변수에 보관
        STA    fx3b_pitch               ; D114 b762cb
        JSR    ym_set_semitone          ; D117 bdf3c3  새 음높이, 보이스는 계속 울림
        RTS                             ; D11A 39

* 사운드 $3B의 부호 있는 반음 변화량, 틱마다 하나
fx_3b_pitch_steps
        FCB    $01,$01,$01,$01,$01,$01,$01,$00 ; D11B

* 사운드 $04의 음색 데이터: 양쪽, 피드백 0, 연결 2 = 캐리어 1개(C2)
fx_04_patch
        FCB    $C2,$00,$00,$02,$10,$1F,$1A,$3C,$FF,$01,$10,$16,$1C,$C7,$3F,$03,$06,$0E,$1B,$3F,$FF,$00,$10,$DF,$80,$1F,$FF ; D123

* 사운드 $04 : 71 틱( 0.14 초). C#2에서 시작. 틱마다 표의 한 단계: 16 틱에 7반음 위로, 6반음 아래로. 감쇠는 32 틱마다 1씩 는다.
* 레벨 호출은 연결 1을 넘기지만 음색 데이터는 2다: 둘 다 캐리어가 C2 뿐이라 차이 없음.
* 메인 CPU가 D0EB EA7B EACB 에서 요청. 게임에서: 탄이 장갑에 맞음(그 부위에 피해를 입지 않는 적, 마지막 보스)
fx_04_start
        LDU    #fx_04_patch             ; D13E ced123  양쪽, 연결 2
        JSR    ym_load_effect           ; D141 bd8474  키 오프, 음색 데이터를 채널에 씀
        LDD    #$0701                   ; D144 cc0701  감쇠 $07, 연결 1 (음색 데이터는 2)
        STA    fx04_atten               ; D147 b761b6  다음 단계용으로 보관
        JSR    ym_set_level             ; D14A bdf3e5
        LDD    #$0047                   ; D14D cc0047  71틱(0.14초)
        STD    fx04_timer               ; D150 fd61b0
        LDA    #$18                     ; D153 8618  반음 24 = C#2
        STA    fx04_pitch               ; D155 b761b4
        JSR    ym_set_semitone          ; D158 bdf3c3
        CLR    fx04_fade_tick           ; D15B 7f61b2
        CLR    fx04_wob_tick            ; D15E 7f61b3
        CLR    fx04_wob_idx             ; D161 7f61b5  표의 처음
        JSR    ym_key_on                ; D164 bd84e3
        LDU    #fx_04_step              ; D167 ced16d  다음 틱부터의 핸들러
        STU    ,Y                       ; D16A efa4
        RTS                             ; D16C 39
fx_04_step
        LDX    fx04_timer               ; D16D be61b0  남은 틱
        LEAX   <<-1,X                   ; D170 301f  한 틱 감소
        STX    fx04_timer               ; D172 bf61b0
        BNE    loc_D17A                 ; D175 2603
        JMP    fx_end                   ; D177 7ecb2d  시간이 다 됨
loc_D17A
        INC    fx04_fade_tick           ; D17A 7c61b2
        LDA    fx04_fade_tick           ; D17D b661b2
        CMPA   #$20                     ; D180 8120  32틱마다: 음량 단계
        BNE    loc_D194                 ; D182 2610
        CLR    fx04_fade_tick           ; D184 7f61b2
        LDA    fx04_atten               ; D187 b661b6
        ADDA   #$01                     ; D18A 8b01  한 단계(0.75 dB) 작게
        STA    fx04_atten               ; D18C b761b6  다음 단계용으로 보관
        LDB    #$01                     ; D18F c601  연결 1, 그러나 음색 데이터는 2
        JSR    ym_set_level             ; D191 bdf3e5
loc_D194
        INC    fx04_wob_tick            ; D194 7c61b3
        LDA    fx04_wob_tick            ; D197 b661b3
        CMPA   #$01                     ; D19A 8101  늘 도달: 틱마다 한 단계
        BCS    loc_D1B7                 ; D19C 2519
        CLR    fx04_wob_tick            ; D19E 7f61b3
        INC    fx04_wob_idx             ; D1A1 7c61b5  표의 다음 항목
        LDB    fx04_wob_idx             ; D1A4 f661b5
        ANDB   #$0F                     ; D1A7 c40f  16단계짜리 표
        LDX    #fx_04_pitch_steps       ; D1A9 8ed1b8  7 위로, 6 아래로
        LDA    fx04_pitch               ; D1AC b661b4
        ADDA   B,X                      ; D1AF ab85  부호 있는 변화량, 변수에 보관
        STA    fx04_pitch               ; D1B1 b761b4
        JSR    ym_set_semitone          ; D1B4 bdf3c3  새 음높이, 보이스는 계속 울림
loc_D1B7
        RTS                             ; D1B7 39

* 사운드 $04의 부호 있는 반음 변화량, 틱마다 하나
fx_04_pitch_steps
        FCB    $01,$01,$01,$01,$01,$01,$01,$00 ; D1B8
        FCB    $FF,$FF,$FF,$FF,$FF,$FF,$00,$00 ; D1C0

* 사운드 $13의 음색 데이터: 양쪽, 피드백 3, 연결 4 = 캐리어 2개
fx_13_patch
        FCB    $DC,$00,$00,$08,$06,$DF,$04,$C0,$1F,$03,$00,$DF,$1F,$00,$0F,$03,$06,$1F,$00,$C0,$A8,$06,$00,$DF,$00,$C0,$2F ; D1C8

* 사운드 $13 : 272 틱( 0.54 초). A2 에서 시작: 16 틱 동안 틱마다 1반음 아래로, 그 뒤 5틱마다 1반음 위로. 마지막 128 틱에는 감쇠가 8틱마다 1씩 는다.
* fx13_fade_tick 을 여기서 지우지 않는다: 첫 음량 단계가 최대 7틱 일찍 온다(해 없음).
* 메인 CPU가 9A25 9F24 에서 요청. 게임에서: 스프레드 건
fx_13_start
        LDU    #fx_13_patch             ; D1E3 ced1c8  양쪽, 연결 4
        JSR    ym_load_effect           ; D1E6 bd8474  키 오프, 음색 데이터를 채널에 씀
        LDD    #$0A04                   ; D1E9 cc0a04  감쇠 $0A, 연결 4
        STA    fx13_atten               ; D1EC b761a5  다음 단계용으로 보관
        JSR    ym_set_level             ; D1EF bdf3e5
        LDD    #$0110                   ; D1F2 cc0110  272틱(0.54초)
        STD    fx13_timer               ; D1F5 fd61a0
        LDA    #$20                     ; D1F8 8620  반음 32 = A2
        STA    fx13_pitch               ; D1FA b761a4
        JSR    ym_set_semitone          ; D1FD bdf3c3
        CLR    fx13_glide_tick          ; D200 7f61a3
        JSR    ym_key_on                ; D203 bd84e3
        LDU    #fx_13_step              ; D206 ced20c  다음 틱부터의 핸들러
        STU    ,Y                       ; D209 efa4
        RTS                             ; D20B 39
fx_13_step
        LDX    fx13_timer               ; D20C be61a0  남은 틱
        LEAX   <<-1,X                   ; D20F 301f  한 틱 감소
        STX    fx13_timer               ; D211 bf61a0
        BNE    loc_D219                 ; D214 2603
        JMP    fx_end                   ; D216 7ecb2d  시간이 다 됨
loc_D219
        CMPX   #$0100                   ; D219 8c0100  처음 16 틱
        BCS    loc_D227                 ; D21C 2509
        DEC    fx13_pitch               ; D21E 7a61a4  빠른 하강: 틱당 1반음
        LDA    fx13_pitch               ; D221 b661a4
        JMP    loc_D259                 ; D224 7ed259
loc_D227
        CMPX   #$0080                   ; D227 8c0080  마지막 128틱
        BCC    loc_D244                 ; D22A 2418
        INC    fx13_fade_tick           ; D22C 7c61a2
        LDA    fx13_fade_tick           ; D22F b661a2
        CMPA   #$08                     ; D232 8108  8틱마다
        BCS    loc_D244                 ; D234 250e
        CLR    fx13_fade_tick           ; D236 7f61a2
        INC    fx13_atten               ; D239 7c61a5
        LDA    fx13_atten               ; D23C b661a5  한 단계 작게
        LDB    #$04                     ; D23F c604  음색 데이터의 연결 4
        JSR    ym_set_level             ; D241 bdf3e5
loc_D244
        INC    fx13_glide_tick          ; D244 7c61a3
        LDA    fx13_glide_tick          ; D247 b661a3
        CMPA   #$05                     ; D24A 8105  5틱마다
        BCS    loc_D25C                 ; D24C 250e
        CLR    fx13_glide_tick          ; D24E 7f61a3
        LDA    fx13_pitch               ; D251 b661a4
        ADDA   #$01                     ; D254 8b01  1반음 위로
        STA    fx13_pitch               ; D256 b761a4
loc_D259
        JSR    ym_set_semitone          ; D259 bdf3c3  새 음높이, 보이스는 계속 울림
loc_D25C
        RTS                             ; D25C 39
