* driver - 시작 주소 $8000
* 사운드 드라이버: 메인 CPU의 명령 수신, 채널과 음량 관리, YM2151 쓰기.

* YM2151 레지스터 A = B로 쓴다. A, B와 인덱스 레지스터는 보존.
ym_write
        STB    >ym_data_tmp             ; 8000 f76022  상태를 읽는 데 B가 필요하다
loc_8003
        LDB    IO_YM_DATA               ; 8003 f62001
        ANDB   #$80                     ; 8006 c480  b7 = 앞의 쓰기로 바쁨
        BNE    loc_8003                 ; 8008 26f9
        STA    IO_YM_ADDR               ; 800A b72000
loc_800D
        LDB    IO_YM_DATA               ; 800D f62001  주소를 쓴 뒤에도 기다린다
        ANDB   #$80                     ; 8010 c480
        BNE    loc_800D                 ; 8012 26f9
        LDB    >ym_data_tmp             ; 8014 f66022  값
        STB    IO_YM_DATA               ; 8017 f72001
        RTS                             ; 801A 39

* 타이머 B를 다시 시작한다(정지, 플래그 지움, $F9 넣음, 실행): 7 * 1024 / 3.579545 MHz = 2.0025 ms 뒤에 오버플로한다. 이것이 드라이버의 틱이며 초당 약 499 번.
ym_timer_restart
        LDD    #$1439                   ; 801B cc1439  두 플래그를 지운다, 타이머 B 정지
        BSR    ym_write                 ; 801E 8de0
        LDD    #$12F9                   ; 8020 cc12f9  타이머 B 값: 256 - 7
        BSR    ym_write                 ; 8023 8ddb
        LDD    #$143B                   ; 8025 cc143b  타이머 B가 도는 상태로 같은 것
        BRA    ym_write                 ; 8028 20d6

* RESET: RAM을 지우고 YM2151 을 무음으로 한 뒤 주 루프: 틱마다 한 바퀴
sound_reset
        LDY    #chan0_command           ; 802A 108e6000  6000-67FE 를 지운다
        CLRA                            ; 802E 4f
loc_802F
        STA    ,Y+                      ; 802F a7a0
        CMPY   #$67FF                   ; 8031 108c67ff
        BNE    loc_802F                 ; 8035 26f8
        LDS    #$6800                   ; 8037 10ce6800  스택은 RAM 꼭대기
        LDA    #$60                     ; 803B 8660  다이렉트 페이지 60
        TFR    A,DP                     ; 803D 1f8b
        ANDCC  #$EF                     ; 803F 1cef  인터럽트 켬: 명령 래치만 쓴다
        JSR    sound_silence            ; 8041 bd82b5  무음, 모든 슬롯 유휴
        LDA    #$07                     ; 8044 8607  음악의 전체 감쇠
        STA    >music_atten             ; 8046 b76031
        LDA    #$08                     ; 8049 8608  효과음의 전체 감쇠: 0.75 dB 더 작게
        STA    >fx_atten                ; 804B b76034
        BSR    ym_timer_restart         ; 804E 8dcb
        LDD    #$0800                   ; 8050 cc0800  키 오프, 채널 0-7
loc_8053
        BSR    ym_write                 ; 8053 8dab
        LDB    >ym_data_tmp             ; 8055 f66022  채널 번호, ym_write 뒤에도 남아 있다
        INCB                            ; 8058 5c
        CMPB   #$08                     ; 8059 c108
        BNE    loc_8053                 ; 805B 26f6
sound_main_loop
        ORCC   #$10                     ; 805D 1a10  버그, 입증됨: 여기부터 8065 사이에 온 명령은 응답만 되고 사라진다(플레이 중 전체 명령의 0.4 %). 기판의 인터럽트 플립플롭(13D)은 4000-5FFF 의 어느 접근으로도 지워진다, MAME와 같다
        STA    IO_IRQ_ACK               ; 805F b74000
        STA    IO_IRQ_ACK               ; 8062 b74000
        ANDCC  #$EF                     ; 8065 1cef
loc_8067
        LDA    IO_YM_DATA               ; 8067 b62001
        ANDA   #$02                     ; 806A 8402  b1 = 타이머 B 오버플로: 틱을 기다린다
        BEQ    loc_8067                 ; 806C 27f9
        BSR    ym_timer_restart         ; 806E 8dab  다음 틱은 여기부터 센다
        LDA    >cmd_pending             ; 8070 b66028  인터럽트가 설정한다
        BEQ    loc_807B                 ; 8073 2706
        CLR    >cmd_pending             ; 8075 7f6028
        JSR    command_dispatch         ; 8078 bd80f8  소리를 시작하거나 멈춘다
loc_807B
        LDA    >fade_active             ; 807B b6602c  0 = 페이드 없음
        BEQ    loc_80D2                 ; 807E 2752
        DEC    >fade_timer              ; 8080 7a602f  리셋 뒤 설정되지 않는다: 첫 페이드의 첫 단계는 256 틱이 걸린다(측정함), 무해
        BNE    loc_80D2                 ; 8083 264d
        LDA    #$3C                     ; 8085 863c  60 틱 = 단계당 0.12 초
        STA    >fade_timer              ; 8087 b7602f
        LDA    >fade_atten              ; 808A b6602e
        ADDA   #$02                     ; 808D 8b02  1.5 dB 더 작게
        CMPA   #$7F                     ; 808F 817f  최대 감쇠를 넘지 않는다
        BHI    loc_8096                 ; 8091 2203
        STA    >fade_atten              ; 8093 b7602e
loc_8096
        INC    >fade_steps              ; 8096 7c602d  한 단계 더
        LDA    #$12                     ; 8099 8612  페이드아웃: 18 단계 = 2.2 초, $24 = 27 dB
        TST    >queued_tune             ; 809B 7d6037  곡이 기다리고 있다
        BEQ    loc_80A2                 ; 809E 2702
        SUBA   #$06                     ; 80A0 8006  그러면 12 단계만 = 1.4 초
loc_80A2
        CMPA   >fade_steps              ; 80A2 b1602d
        BHI    loc_80D2                 ; 80A5 222b
        LDA    #$00                     ; 80A7 8600  페이드 끝. 0 = 곡 없음
        CLR    >fade_active             ; 80A9 7f602c
        CLR    >fade_steps              ; 80AC 7f602d
        TST    >queued_tune             ; 80AF 7d6037  기다리던 곡을 시작하는가?
        BNE    loc_80C3                 ; 80B2 260f
        TST    >extra_tracks            ; 80B4 7d6036  채널 8개를 다 쓰는 곡인가?
        BEQ    loc_80BE                 ; 80B7 2705
        JSR    sound_silence            ; 80B9 bd82b5  그러면 효과음까지 모두 무음으로 한다
        BRA    loc_80D2                 ; 80BC 2014
loc_80BE
        JSR    music_stop               ; 80BE bd8362  채널 3-7 을 멈춘다
        BRA    loc_80D2                 ; 80C1 200f
loc_80C3
        CLR    >fade_atten              ; 80C3 7f602e  다시 최대 음량
        LDA    >queued_tune             ; 80C6 b66037
        STA    >cmd_number              ; 80C9 b7601c  곡의 명령 번호
        CLR    >queued_tune             ; 80CC 7f6037
        JSR    music_start              ; 80CF bd8323
loc_80D2
        LDY    #chan0_handler           ; 80D2 108e6001  채널 0-8 의 슬롯
        LDB    #$09                     ; 80D6 c609
        STB    >slot_count              ; 80D8 f7601f
        CLR    >cur_channel             ; 80DB 7f601b  채널 8은 존재하지 않는다: 그 슬롯은 쓰이지 않는다
loc_80DE
        JSR    [,Y]                     ; 80DE adb4  Y는 계속 처리기 주소를 가리킨다
        LEAY   <<3,Y                    ; 80E0 3123  다음 슬롯
        INC    >cur_channel             ; 80E2 7c601b
        DEC    >slot_count              ; 80E5 7a601f
        BNE    loc_80DE                 ; 80E8 26f4
        JMP    sound_main_loop          ; 80EA 7e805d

* 끝난 소리의 처리기: 키 오프, 슬롯 비움(번호 0), 이제부터 처리기 = RTS
chan_stop
        JSR    ym_key_off               ; 80ED bd84fc
        CLR    <<-1,Y                   ; 80F0 6f3f  비어 있음, 가장 낮은 우선순위
        LDU    #chan_idle               ; 80F2 ce80f7
        STU    ,Y                       ; 80F5 efa4  이후 틱에는 할 일이 없다
chan_idle
        RTS                             ; 80F7 39

* 명령 cmd_number 를 실행한다: 0 무음; $01-$3B 효과음; $40-$4D 곡; $70 스테레오, $71 모노; $80 음악 페이드아웃; 나머지는 모두 무시한다.
* 효과음 번호 = 우선순위. 채널 0-2 가운데 비었거나 번호가 더 낮은 슬롯을 차지한다. 이미 울리는 효과음은 자기 슬롯에서 다시 시작한다.
command_dispatch
        LDA    >cmd_number              ; 80F8 b6601c
        LBEQ   sound_silence            ; 80FB 102701b6  모두 무음으로 한다
        CMPA   #$70                     ; 80FF 8170  스테레오
        LBEQ   command_stereo           ; 8101 10270122
        CMPA   #$71                     ; 8105 8171  모노
        LBEQ   command_mono             ; 8107 10270125
        CMPA   #$80                     ; 810B 8180  페이드아웃
        BNE    loc_8115                 ; 810D 2606
        LDA    #$01                     ; 810F 8601  나머지는 주 루프가 한다
        STA    >fade_active             ; 8111 b7602c
        RTS                             ; 8114 39
loc_8115
        BITA   #$40                     ; 8115 8540  b6: 곡
        LBNE   command_music            ; 8117 102601d2
        CMPA   #$3B                     ; 811B 813b  가장 높은 효과음 번호
        LBHI   command_ignored          ; 811D 10220193
        CLRB                            ; 8121 5f  B = 슬롯 번호
        LDX    #chan0_command           ; 8122 8e6000
        CMPA   ,X                       ; 8125 a184  채널 0이 이미 울리고 있는가?
        BEQ    loc_814C                 ; 8127 2723
        INCB                            ; 8129 5c
        LDX    #chan1_command           ; 812A 8e6003
        CMPA   ,X                       ; 812D a184  채널 1인가?
        BEQ    loc_814C                 ; 812F 271b
        INCB                            ; 8131 5c
        CMPA   >chan2_command           ; 8132 b16006  채널 2인가?
        BEQ    loc_814C                 ; 8135 2715
        LDU    #command_group_2f        ; 8137 ce8251  $2F-$34: 이 그룹은 한 번에 하나만
        JSR    command_find_group       ; 813A bd8234
        LBEQ   loc_81CC                 ; 813D 1027008b  그룹에 속한 소리의 슬롯 B를 차지한다
        LDU    #command_group_14        ; 8141 ce8260  $14, $15: 마찬가지
        JSR    command_find_group       ; 8144 bd8234
        BNE    command_pick_slots       ; 8147 2638
        JMP    loc_81CC                 ; 8149 7e81cc  항상 분기: 여기서 Z가 켜져 있다
loc_814C
        JSR    command_is_double        ; 814C bd8216  효과음이 이미 슬롯 B에서 울린다
        BEQ    loc_81CC                 ; 814F 277b  채널 하나: 그 자리에서 다시 시작한다
        PSHS   B                        ; 8151 3404  채널 둘: 첫 슬롯
loc_8153
        CMPB   #$02                     ; 8153 c102  둘째 슬롯을 찾는다
        BEQ    loc_8160                 ; 8155 2709
        LEAX   <<3,X                    ; 8157 3003
        INCB                            ; 8159 5c
        CMPA   ,X                       ; 815A a184  같은 번호
        BEQ    loc_817A                 ; 815C 271c
        BRA    loc_8153                 ; 815E 20f3
loc_8160
        CLRB                            ; 8160 5f  찾지 못함: 번호가 가장 낮은 슬롯을 차지한다
        LDA    >chan0_command           ; 8161 b66000
        CMPA   >chan1_command           ; 8164 b16003  슬롯 0이 슬롯 1보다 높다
        BHI    loc_8170                 ; 8167 2207
        CMPA   >chan2_command           ; 8169 b16006
        BHI    loc_8170                 ; 816C 2202  또는 슬롯 2보다
        BRA    loc_817A                 ; 816E 200a
loc_8170
        INCB                            ; 8170 5c  슬롯 1 또는 2
        LDA    >chan1_command           ; 8171 b66003
        CMPA   >chan2_command           ; 8174 b16006
        BCS    loc_817A                 ; 8177 2501
        INCB                            ; 8179 5c
loc_817A
        ORB    #$10                     ; 817A ca10  b4: 효과음의 둘째 부분
        JSR    effect_start             ; 817C bd81d0
        BRA    loc_81CA                 ; 817F 2049  그다음 먼저 찾은 슬롯에 첫 부분

* 새 효과음: 슬롯을 정렬한다. B = 번호가 가장 낮은 슬롯, A = 그다음 슬롯(두 채널 효과음의 둘째 부분용)
command_pick_slots
        LDA    >chan2_command           ; 8181 b66006  A = 슬롯 2, B = 슬롯 1
        LDB    >chan1_command           ; 8184 f66003
        CMPA   >chan1_command           ; 8187 b16003
        BCS    loc_81A5                 ; 818A 2519  슬롯 2이 슬롯 1보다 낮다
        CMPB   >chan0_command           ; 818C f16000
        BCS    loc_8196                 ; 818F 2505  슬롯 1이 슬롯 0보다 낮다
        LDD    #$0100                   ; 8191 cc0100  순서 0, 1
        BRA    loc_81BC                 ; 8194 2026
loc_8196
        CMPA   >chan0_command           ; 8196 b16000
        BCS    loc_81A0                 ; 8199 2505  슬롯 2이 슬롯 0보다 낮다
        LDD    #$0001                   ; 819B cc0001  순서 1, 0
        BRA    loc_81BC                 ; 819E 201c
loc_81A0
        LDD    #$0201                   ; 81A0 cc0201  순서 1, 2
        BRA    loc_81BC                 ; 81A3 2017
loc_81A5
        CMPA   >chan0_command           ; 81A5 b16000
        BCS    loc_81AF                 ; 81A8 2505  슬롯 2가 가장 낮다
        LDD    #$0200                   ; 81AA cc0200  순서 0, 2
        BRA    loc_81BC                 ; 81AD 200d
loc_81AF
        CMPB   >chan0_command           ; 81AF f16000
        BCS    loc_81B9                 ; 81B2 2505  슬롯 1이 슬롯 0보다 낮다
        LDD    #$0002                   ; 81B4 cc0002  순서 2, 0
        BRA    loc_81BC                 ; 81B7 2003
loc_81B9
        LDD    #$0102                   ; 81B9 cc0102  순서 2, 1
loc_81BC
        JSR    command_is_double        ; 81BC bd8216  번호가 $1C-$24 인가?
        BEQ    loc_81CC                 ; 81BF 270b  아니오: 채널 하나, 슬롯 B
        PSHS   B                        ; 81C1 3404
        TFR    A,B                      ; 81C3 1f89  둘째 부분을 슬롯 A에
        ORB    #$10                     ; 81C5 ca10
        JSR    effect_start             ; 81C7 bd81d0
loc_81CA
        PULS   B                        ; 81CA 3504
loc_81CC
        JSR    effect_start             ; 81CC bd81d0  첫 부분, 또는 유일한 부분
        RTS                             ; 81CF 39

* 번호가 거기서 울리는 번호보다 낮지 않으면 슬롯 B AND 3에서 효과음 cmd_number 를 시작한다. B의 b4 = 둘째 부분(표 fx_table_part2). 모든 레지스터 보존.
effect_start
        PSHS   U,X,B,A                  ; 81D0 3456
        LDX    #chan0_command           ; 81D2 8e6000
        ANDB   #$03                     ; 81D5 c403  슬롯 0-2
loc_81D7
        TSTB                            ; 81D7 5d
        BEQ    loc_81DF                 ; 81D8 2705
        LEAX   <<3,X                    ; 81DA 3003  X = 슬롯
        DECB                            ; 81DC 5a
        BRA    loc_81D7                 ; 81DD 20f8
loc_81DF
        LDA    >cmd_number              ; 81DF b6601c
        CMPA   ,X                       ; 81E2 a184  번호가 곧 우선순위
        BCS    loc_8214                 ; 81E4 252e  더 낮음: 새 효과음을 버린다
        STA    ,X+                      ; 81E6 a780
        JSR    command_is_double        ; 81E8 bd8216  두 채널 효과음인가?
        BEQ    loc_81FA                 ; 81EB 270d
        LDB    <<1,S                    ; 81ED e661
        BITB   #$10                     ; 81EF c510  둘째 부분인가?
        BEQ    loc_81FA                 ; 81F1 2707
        SUBA   #$1C                     ; 81F3 801c  명령 $1C 부터의 인덱스
        LDU    #fx_table_part2          ; 81F5 cef38b
        BRA    loc_81FD                 ; 81F8 2003
loc_81FA
        LDU    #fx_table                ; 81FA cef2d7  모든 효과음의 표. A = 명령
loc_81FD
        LSLA                            ; 81FD 48
        LDD    A,U                      ; 81FE ecc6  시작 루틴
        STD    ,X                       ; 8200 ed84
        LDA    <<1,S                    ; 8202 a661  다시 슬롯 번호
        ANDA   #$03                     ; 8204 8403
        LDU    #release_regs_slot       ; 8206 ce826f  이 채널의 이전 소리를 빨리 끝낸다
loc_8209
        TSTA                            ; 8209 4d
        BEQ    loc_8211                 ; 820A 2705
        LEAU   <<5,U                    ; 820C 3345  슬롯당 5바이트
        DECA                            ; 820E 4a
        BRA    loc_8209                 ; 820F 20f8
loc_8211
        JSR    ym_fast_release          ; 8211 bd8390  릴리스 속도 15
loc_8214
        PULS   A,B,X,U,PC               ; 8214 35d6

* cmd_number 가 두 채널 효과음($1C-$24)인가? 출력: Z = 0 예, Z = 1 아니오. A 보존.
command_is_double
        PSHS   A                        ; 8216 3402
        LDA    >cmd_number              ; 8218 b6601c
        CMPA   #$1C                     ; 821B 811c
        BCS    loc_8223                 ; 821D 2504  $1C 미만: 아니오
        CMPA   #$25                     ; 821F 8125
        BCS    loc_8225                 ; 8221 2502  여기서 Z는 0
loc_8223
        ORCC   #$04                     ; 8223 1a04  아니오
loc_8225
        PULS   A,PC                     ; 8225 3582
command_stereo
        PSHS   A                        ; 8227 3402
        LDA    #$01                     ; 8229 8601  번호를 더는 변환하지 않는다, 패닝은 데이터대로
        STA    >stereo_mode             ; 822B b76035
        PULS   A,PC                     ; 822E 3582
command_mono
        CLR    >stereo_mode             ; 8230 7f6035  번호를 변환하고 음악 음색을 가운데로 패닝한다
        RTS                             ; 8233 39

* 배타 그룹. 입력: A = 명령, U = 검사 루틴(그룹에 속하면 Z = 1). 출력: 명령과 그 슬롯의 효과음이 모두 그룹에 속하면 Z = 1, B = 슬롯.
command_find_group
        PSHS   X,A                      ; 8234 3412
        JSR    ,U                       ; 8236 adc4  새 명령이 그룹에 속하는가?
        BNE    loc_824F                 ; 8238 2615
        CLRB                            ; 823A 5f
        LDX    #chan0_command           ; 823B 8e6000  슬롯 0-2
loc_823E
        LDA    ,X                       ; 823E a684
        JSR    ,U                       ; 8240 adc4  울리는 효과음이 그룹에 속하는가?
        BEQ    loc_824F                 ; 8242 270b
        INCB                            ; 8244 5c
        CMPB   #$03                     ; 8245 c103
        BCC    loc_824D                 ; 8247 2404
        LEAX   <<3,X                    ; 8249 3003
        BRA    loc_823E                 ; 824B 20f1
loc_824D
        ANDCC  #$FB                     ; 824D 1cfb  없음: Z = 0
loc_824F
        PULS   A,X,PC                   ; 824F 3592

* 그룹 검사: $2F-$34 이면 Z = 1
command_group_2f
        CMPA   #$2F                     ; 8251 812f
        BCS    loc_825D                 ; 8253 2508
        CMPA   #$35                     ; 8255 8135
        BCC    loc_825D                 ; 8257 2404
        ORCC   #$04                     ; 8259 1a04  속한다
        BRA    loc_825F                 ; 825B 2002
loc_825D
        ANDCC  #$FB                     ; 825D 1cfb  속하지 않는다
loc_825F
        RTS                             ; 825F 39

* 그룹 검사: $14, $15 이면 Z = 1
command_group_14
        CMPA   #$14                     ; 8260 8114
        BCS    loc_826C                 ; 8262 2508
        CMPA   #$16                     ; 8264 8116
        BCC    loc_826C                 ; 8266 2404
        ORCC   #$04                     ; 8268 1a04  속한다
        BRA    loc_826E                 ; 826A 2002
loc_826C
        ANDCC  #$FB                     ; 826C 1cfb  속하지 않는다
loc_826E
        RTS                             ; 826E 39

* 채널 0, 1, 2의 오퍼레이터 4개의 D1L/RR 레지스터. 인덱스 슬롯 * 5. 0 = 끝. 8206 에서 읽는다.
release_regs_slot
        FCB    $E0,$E8,$F0,$F8,$00      ; 826F  채널 0
        FCB    $E1,$E9,$F1,$F9,$00      ; 8274  채널 1
        FCB    $E2,$EA,$F2,$FA,$00      ; 8279  채널 2

* 채널 3-7 용으로 같은 것(오퍼레이터 M1, M2, C1, C2 차례). 0 = 끝. 838D 에서 읽는다.
release_regs_music
        FCB    $E3,$E4,$E5,$E6,$E7      ; 827E
        FCB    $EB,$EC,$ED,$EE,$EF      ; 8283
        FCB    $F3,$F4,$F5,$F6,$F7      ; 8288
        FCB    $FB,$FC,$FD,$FE,$FF      ; 828D
        FCB    $00                      ; 8292

* 모든 채널용으로 같은 것. 실행되지 않는 경로인 8388 에서 읽는다.
release_regs_all
        FCB    $E0,$E1,$E2,$E3,$E4,$E5,$E6,$E7 ; 8293
        FCB    $E8,$E9,$EA,$EB,$EC,$ED,$EE,$EF ; 829B
        FCB    $F0,$F1,$F2,$F3,$F4,$F5,$F6,$F7 ; 82A3
        FCB    $F8,$F9,$FA,$FB,$FC,$FD,$FE,$FF ; 82AB
        FCB    $00                      ; 82B3
command_ignored
        RTS                             ; 82B4 39

* 모든 채널을 무음으로: 모든 오퍼레이터의 TL = $7F, 슬롯 9개를 모두 비우고 처리기는 chan_stop
sound_silence
        CLR    >op_reg                  ; 82B5 7f6033
loc_82B8
        LDD    #$6004                   ; 82B8 cc6004  A = 첫 TL 레지스터, 오퍼레이터 4개
        ADDA   >op_reg                  ; 82BB bb6033  이 채널의
        STB    >tl_count                ; 82BE f7601e
loc_82C1
        LDB    #$7F                     ; 82C1 c67f  가장 작은 소리
        JSR    ym_write                 ; 82C3 bd8000
        ADDA   #$08                     ; 82C6 8b08  다음 오퍼레이터
        DEC    >tl_count                ; 82C8 7a601e
        BNE    loc_82C1                 ; 82CB 26f4
        INC    >op_reg                  ; 82CD 7c6033
        LDA    #$08                     ; 82D0 8608  채널 8개
        CMPA   >op_reg                  ; 82D2 b16033
        BNE    loc_82B8                 ; 82D5 26e1
        LDB    #$09                     ; 82D7 c609  슬롯 9개
        LDU    #chan0_command           ; 82D9 ce6000
        STB    >loop_count              ; 82DC f76020
loc_82DF
        CLRA                            ; 82DF 4f  번호 0
        STA    ,U+                      ; 82E0 a7c0
        LDD    #chan_stop               ; 82E2 cc80ed  다음 틱에 키 오프
        STD    ,U++                     ; 82E5 edc1
        DEC    >loop_count              ; 82E7 7a6020
        BNE    loc_82DF                 ; 82EA 26f3
        RTS                             ; 82EC 39

* 명령 $40-$4D: 곡을 시작한다. $43 과 $48 은 먼저 이전 음악을 페이드아웃하고, 나머지는 바로 시작한다. $49 와 $4D 는 채널 0-2 도 쓴다.
command_music
        CMPA   #$4D                     ; 82ED 814d  곡은 14 개뿐
        BHI    command_ignored          ; 82EF 22c3
        CLR    >extra_tracks            ; 82F1 7f6036  채널 0-2 에 있는 $49 나 $4D 의 트랙은 새 곡이 멈추지 않는다(강제로 만들어 입증됨). 플레이 중에는 생기지 않는다: $00 이나 곡의 끝이 먼저 온다
        CLR    >queued_tune             ; 82F4 7f6037
        CLR    >fade_atten              ; 82F7 7f602e  최대 음량
        CLR    >fade_active             ; 82FA 7f602c  버그, 입증됨: fade_steps 값이 그대로 남아, 끊긴 페이드 다음의 페이드가 더 짧다(관찰: 18 단계 대신 10 단계)
        CMPA   #$49                     ; 82FD 8149  트랙이 세 개 더 있는 곡
        BNE    loc_8305                 ; 82FF 2604
        LDB    #$02                     ; 8301 c602
        BRA    loc_830B                 ; 8303 2006
loc_8305
        CMPA   #$4D                     ; 8305 814d
        BNE    loc_8310                 ; 8307 2607  마찬가지
        LDB    #$01                     ; 8309 c601
loc_830B
        STB    >extra_tracks            ; 830B f76036
        BRA    music_start              ; 830E 2013
loc_8310
        CMPA   #$43                     ; 8310 8143  먼저 이전 음악을 페이드아웃한다
        BNE    loc_8316                 ; 8312 2602
        BRA    music_start_after_fade   ; 8314 2004
loc_8316
        CMPA   #$48                     ; 8316 8148  마찬가지
        BNE    music_start              ; 8318 2609
music_start_after_fade
        STA    >queued_tune             ; 831A b76037  주 루프가 80CF 에서 시작한다
        LDB    #$01                     ; 831D c601  곡 $43, $48 : 음악이 없을 때도 1.4초를 기다린다
        STB    >fade_active             ; 831F f7602c
        RTS                             ; 8322 39

* 곡 A($40-$4D)를 채널 3-7 에서 시작한다. extra_tracks 이면 채널 0-2 에서도. 트랙 기록은 채널 3의 첫 틱에 설정한다.
music_start
        ANDA   #$3F                     ; 8323 843f
        STA    >tune_number             ; 8325 b76038  곡의 인덱스
        TST    >extra_tracks            ; 8328 7d6036
        BEQ    loc_833F                 ; 832B 2712  채널 3-7 만
        LDU    #music_ch0_first         ; 832D ce85da  채널 0-2 의 효과음은 끊긴다
        STU    >chan0_handler           ; 8330 ff6001
        LDU    #music_ch1_first         ; 8333 ce85e0
        STU    >chan1_handler           ; 8336 ff6004
        LDU    #music_ch2_first         ; 8339 ce85e6
        STU    >chan2_handler           ; 833C ff6007
loc_833F
        STA    >chan3_command           ; 833F b76009  곡 번호, $40 말고는 0이 되지 않는다
        LDU    #music_ch3_first         ; 8342 ce85b9  모든 트랙 기록도 초기화한다
        STU    >chan3_handler           ; 8345 ff600a
        LDU    #music_ch4_first         ; 8348 ce85c2  채널 4
        STU    >chan4_handler           ; 834B ff600d
        LDU    #music_ch5_first         ; 834E ce85c8
        STU    >chan5_handler           ; 8351 ff6010
        LDU    #music_ch6_first         ; 8354 ce85ce  채널 6
        STU    >chan6_handler           ; 8357 ff6013
        LDU    #music_ch7_first         ; 835A ce85d4
        STU    >chan7_handler           ; 835D ff6016
        BRA    music_release_old        ; 8360 202b  이전 음표를 빨리 릴리스한다

* 채널 3-7 을 멈춘다(페이드 뒤). 입력: A = 0
music_stop
        STA    >chan3_command           ; 8362 b76009  슬롯 비어 있음
        LDU    #chan_stop               ; 8365 ce80ed  다음 틱에 키 오프
        STU    >chan3_handler           ; 8368 ff600a
        LDU    #chan_stop               ; 836B ce80ed
        STU    >chan4_handler           ; 836E ff600d  채널 4
        LDU    #chan_stop               ; 8371 ce80ed
        STU    >chan5_handler           ; 8374 ff6010
        LDU    #chan_stop               ; 8377 ce80ed
        STU    >chan6_handler           ; 837A ff6013  채널 6
        LDU    #chan_stop               ; 837D ce80ed
        STU    >chan7_handler           ; 8380 ff6016
        TST    >extra_tracks            ; 8383 7d6036
        BEQ    music_release_old        ; 8386 2705  항상 분기: 유일하게 호출한 쪽이 extra_tracks 를 먼저 검사한다
        LDU    #release_regs_all        ; 8388 ce8293  쓰이지 않음: 모든 채널
        BRA    ym_fast_release          ; 838B 2003
music_release_old
        LDU    #release_regs_music      ; 838D ce827e

* 목록 U의 레지스터에 $1F (D1L 1, 릴리스 속도 15)를 쓴다, 0 = 끝
ym_fast_release
        LDB    #$1F                     ; 8390 c61f
loc_8392
        LDA    ,U+                      ; 8392 a6c0
        LBEQ   command_ignored          ; 8394 1027ff1c  목록의 끝
        JSR    ym_write                 ; 8398 bd8000
        BRA    loc_8392                 ; 839B 20f5

* U부터 레지스터, 값 쌍을 0 한 쌍이 나올 때까지 쓴다
ym_write_list
        LDD    ,U++                     ; 839D ecc1
        LBEQ   command_ignored          ; 839F 1027ff11  목록의 끝
        JSR    ym_write                 ; 83A3 bd8000
        BRA    ym_write_list            ; 83A6 20f5

* U에 있는 27 바이트 음색을 넣는다, TL은 그대로(음량 명령이 캐리어를 설정한다). 모노에서는 음색이 양쪽에서 들린다. 끝나면 U는 블록 뒤.
* 블록: +0 오른쪽 b7, 왼쪽 b6, 피드백 b5-3, 연결 b2-0; +1 KF; +2 PMS b6-4, AMS b1-0; 그다음 오퍼레이터 M1, C1, M2, C2 용 4 x 6바이트:
* DT1/MUL, TL, KS/AR, AMS-EN/D1R, DT2/D2R, D1L/RR. 효과음과 드럼 블록도 형식이 같고, 거기서는 TL 바이트의 b7 이 캐리어를 표시한다.
ym_load_voice
        JSR    ym_key_off               ; 83A8 bd84fc
        LDA    #$20                     ; 83AB 8620  오른쪽/왼쪽, 피드백, 연결
        ADDA   >cur_channel             ; 83AD bb601b
        LDB    ,U+                      ; 83B0 e6c0
        TST    >stereo_mode             ; 83B2 7d6035  스테레오: 음색의 패닝
        BNE    loc_83B9                 ; 83B5 2602
        ORB    #$C0                     ; 83B7 cac0  모노: 양쪽
loc_83B9
        JSR    ym_write                 ; 83B9 bd8000
        LDA    #$30                     ; 83BC 8630  KF(음높이 소수부)
        ADDA   >cur_channel             ; 83BE bb601b
        LDB    ,U+                      ; 83C1 e6c0
        JSR    ym_write                 ; 83C3 bd8000
        LDA    #$38                     ; 83C6 8638  LFO 감도
        ADDA   >cur_channel             ; 83C8 bb601b
        LDB    ,U+                      ; 83CB e6c0
        JSR    ym_write                 ; 83CD bd8000
        LDA    #$40                     ; 83D0 8640  오퍼레이터 M1
        BSR    ym_load_operator         ; 83D2 8d15
        LDA    #$50                     ; 83D4 8650  C1
        BSR    ym_load_operator         ; 83D6 8d11
        LDA    #$48                     ; 83D8 8648  M2
        BSR    ym_load_operator         ; 83DA 8d0d
        LDA    #$58                     ; 83DC 8658  C2
        BSR    ym_load_operator         ; 83DE 8d09
        RTS                             ; 83E0 39
ym_write_next_unused
        ADDA   >cur_channel             ; 83E1 bb601b  쓰이지 않음: 호출하는 곳 없음. 레지스터 A + 채널에 한 바이트를 쓴다
        LDB    ,U+                      ; 83E4 e6c0
        JMP    ym_write                 ; 83E6 7e8000

* U에서 6바이트를 레지스터 A + 채널, + $20, ... $E0 + x 까지 복사한다
ym_load_operator
        ADDA   >cur_channel             ; 83E9 bb601b
loc_83EC
        LDB    ,U+                      ; 83EC e6c0
        JSR    ym_write                 ; 83EE bd8000
        ADDA   #$20                     ; 83F1 8b20  같은 오퍼레이터의 다음 레지스터 그룹
        TFR    A,B                      ; 83F3 1f89
        ANDB   #$F0                     ; 83F5 c4f0  합이 $00 이나 $10 으로 넘쳤다: 끝
        CMPB   #$20                     ; 83F7 c120
        BCC    loc_83EC                 ; 83F9 24f1
        RTS                             ; 83FB 39

* 드럼 음색용 매개변수 블록 U를 넣는다: 캐리어의 TL + music_atten + fade_atten. 패닝은 항상 블록대로
ym_load_drum
        JSR    ym_key_off               ; 83FC bd84fc
        LDA    #$20                     ; 83FF 8620  오른쪽/왼쪽, 피드백, 연결
        ADDA   >cur_channel             ; 8401 bb601b
        LDB    ,U+                      ; 8404 e6c0
        JSR    ym_write                 ; 8406 bd8000
        LDA    #$30                     ; 8409 8630  KF(음높이 소수부)
        ADDA   >cur_channel             ; 840B bb601b
        LDB    ,U+                      ; 840E e6c0
        JSR    ym_write                 ; 8410 bd8000
        LDA    #$38                     ; 8413 8638  LFO 감도
        ADDA   >cur_channel             ; 8415 bb601b
        LDB    ,U+                      ; 8418 e6c0
        JSR    ym_write                 ; 841A bd8000
        LDA    #$01                     ; 841D 8601  오퍼레이터의 둘째 바이트가 TL
        STA    >tl_next                 ; 841F b76032
        LDA    #$40                     ; 8422 8640  오퍼레이터 M1
        BSR    ym_load_operator_drum    ; 8424 8d1c
        LDA    #$01                     ; 8426 8601
        STA    >tl_next                 ; 8428 b76032
        LDA    #$50                     ; 842B 8650  C1
        BSR    ym_load_operator_drum    ; 842D 8d13
        LDA    #$01                     ; 842F 8601
        STA    >tl_next                 ; 8431 b76032
        LDA    #$48                     ; 8434 8648  M2
        BSR    ym_load_operator_drum    ; 8436 8d0a
        LDA    #$01                     ; 8438 8601
        STA    >tl_next                 ; 843A b76032
        LDA    #$58                     ; 843D 8658  C2
        BSR    ym_load_operator_drum    ; 843F 8d01
        RTS                             ; 8441 39

* U에서 6바이트를 오퍼레이터 A의 레지스터에 복사한다. b7 이 켜진 TL은 캐리어이고 음악 음량을 받는다
ym_load_operator_drum
        ADDA   >cur_channel             ; 8442 bb601b
loc_8445
        LDB    ,U+                      ; 8445 e6c0
loc_8447
        JSR    ym_write                 ; 8447 bd8000
        ADDA   #$20                     ; 844A 8b20  다음 레지스터 그룹
        TFR    A,B                      ; 844C 1f89
        ANDB   #$F0                     ; 844E c4f0  넘침: 끝
        CMPB   #$20                     ; 8450 c120
        BCC    loc_8455                 ; 8452 2401
        RTS                             ; 8454 39
loc_8455
        LDB    >tl_next                 ; 8455 f66032  이 바이트가 TL인가?
        BEQ    loc_8445                 ; 8458 27eb
        LDB    ,U+                      ; 845A e6c0
        BITB   #$80                     ; 845C c580  캐리어
        BEQ    loc_846E                 ; 845E 270e
        ANDB   #$7F                     ; 8460 c47f  자체 레벨
        ADDB   >music_atten             ; 8462 fb6031  음악의 전체 레벨
        ADDB   >fade_atten              ; 8465 fb602e  페이드
        CMPB   #$7F                     ; 8468 c17f
        BLS    loc_846E                 ; 846A 2302
        LDB    #$7F                     ; 846C c67f  제한: 가장 작은 소리
loc_846E
        CLR    >tl_next                 ; 846E 7f6032  나머지 바이트는 그대로 복사한다
        JMP    loc_8447                 ; 8471 7e8447

* 효과음용 매개변수 블록 U를 넣는다: 캐리어의 TL + fx_atten. 패닝은 항상 블록대로
ym_load_effect
        JSR    ym_key_off               ; 8474 bd84fc
        LDA    #$20                     ; 8477 8620  오른쪽/왼쪽, 피드백, 연결
        ADDA   >cur_channel             ; 8479 bb601b
        LDB    ,U+                      ; 847C e6c0
        JSR    ym_write                 ; 847E bd8000
        LDA    #$30                     ; 8481 8630  KF(음높이 소수부)
        ADDA   >cur_channel             ; 8483 bb601b
        LDB    ,U+                      ; 8486 e6c0
        JSR    ym_write                 ; 8488 bd8000
        LDA    #$38                     ; 848B 8638  LFO 감도
        ADDA   >cur_channel             ; 848D bb601b
        LDB    ,U+                      ; 8490 e6c0
        JSR    ym_write                 ; 8492 bd8000
        LDA    #$01                     ; 8495 8601  오퍼레이터의 둘째 바이트가 TL
        STA    >tl_next                 ; 8497 b76032
        LDA    #$40                     ; 849A 8640  오퍼레이터 M1
        BSR    ym_load_operator_effect  ; 849C 8d1c
        LDA    #$01                     ; 849E 8601
        STA    >tl_next                 ; 84A0 b76032
        LDA    #$50                     ; 84A3 8650  C1
        BSR    ym_load_operator_effect  ; 84A5 8d13
        LDA    #$01                     ; 84A7 8601
        STA    >tl_next                 ; 84A9 b76032
        LDA    #$48                     ; 84AC 8648  M2
        BSR    ym_load_operator_effect  ; 84AE 8d0a
        LDA    #$01                     ; 84B0 8601
        STA    >tl_next                 ; 84B2 b76032
        LDA    #$58                     ; 84B5 8658  C2
        BSR    ym_load_operator_effect  ; 84B7 8d01
        RTS                             ; 84B9 39

* ym_load_operator_drum 과 같고 효과음 음량을 쓴다
ym_load_operator_effect
        ADDA   >cur_channel             ; 84BA bb601b
loc_84BD
        LDB    ,U+                      ; 84BD e6c0
loc_84BF
        JSR    ym_write                 ; 84BF bd8000
        ADDA   #$20                     ; 84C2 8b20  다음 레지스터 그룹
        TFR    A,B                      ; 84C4 1f89
        ANDB   #$F0                     ; 84C6 c4f0  넘침: 끝
        CMPB   #$20                     ; 84C8 c120
        BCC    loc_84CD                 ; 84CA 2401
        RTS                             ; 84CC 39
loc_84CD
        LDB    >tl_next                 ; 84CD f66032  이 바이트가 TL인가?
        BEQ    loc_84BD                 ; 84D0 27eb
        LDB    ,U+                      ; 84D2 e6c0
        BITB   #$80                     ; 84D4 c580  캐리어
        BEQ    loc_84DD                 ; 84D6 2705
        ANDB   #$7F                     ; 84D8 c47f
        ADDB   >fx_atten                ; 84DA fb6034  효과음의 전체 레벨. $7F 로 제한하지 않는다
loc_84DD
        CLR    >tl_next                 ; 84DD 7f6032
        JMP    loc_84BF                 ; 84E0 7e84bf

* 키 온, cur_channel 의 오퍼레이터 4개 모두
ym_key_on
        LDA    >lfo_reset               ; 84E3 b6601d
        BEQ    loc_84F2                 ; 84E6 270a  모든 곡에서 0
        LDD    #$0102                   ; 84E8 cc0102  테스트 레지스터 b1: LFO를 처음으로 되돌린다
        JSR    ym_write                 ; 84EB bd8000
        CLRB                            ; 84EE 5f  그리고 돌린다
        JSR    ym_write                 ; 84EF bd8000
loc_84F2
        LDB    >cur_channel             ; 84F2 f6601b
        ORB    #$78                     ; 84F5 ca78  오퍼레이터 M1, C1, M2, C2
        LDA    #$08                     ; 84F7 8608
        JMP    ym_write                 ; 84F9 7e8000

* 키 오프, cur_channel. 출력: A = 8
ym_key_off
        LDB    >cur_channel             ; 84FC f6601b
        CMPB   #$08                     ; 84FF c108
        LBEQ   command_ignored          ; 8501 1027fdaf  슬롯 8에는 채널이 없다
        ANDB   #$07                     ; 8505 c407  오퍼레이터 비트 0
        LDA    #$08                     ; 8507 8608
        JMP    ym_write                 ; 8509 7e8000

* cur_channel 의 음높이. 입력: D = 1/64 반음 단위 음높이(0 = C#0, $0E40 = 57 반음 = A#4). X 보존.
ym_set_pitch
        PSHS   X                        ; 850C 3410
        LSLB                            ; 850E 58  D * 4: A = 반음, B = 키 소수부(b7-2)
        ROLA                            ; 850F 49
        LSLB                            ; 8510 58
        ROLA                            ; 8511 49
        STA    >pitch_tmp               ; 8512 b76021
        LDA    #$30                     ; 8515 8630
        ADDA   >cur_channel             ; 8517 bb601b
        JSR    ym_write                 ; 851A bd8000  KF(음높이 소수부)
        LDB    >pitch_tmp               ; 851D f66021
loc_8520
        CMPB   #$60                     ; 8520 c160  반음 모듈로 96
        BCS    loc_8528                 ; 8522 2504
        SUBB   #$60                     ; 8524 c060
        BRA    loc_8520                 ; 8526 20f8
loc_8528
        LDX    #semitone_keycodes       ; 8528 8e8537
        LDB    B,X                      ; 852B e685  반음의 키 코드
        LDA    #$28                     ; 852D 8628
        ORA    >cur_channel             ; 852F ba601b
        PULS   X                        ; 8532 3510
        JMP    ym_write                 ; 8534 7e8000

* 반음 0-95 의 YM2151 키 코드(옥타브 b6-4, 음 b3-0), 0 = C#0. 한 줄에 한 옥타브 C#-C.
semitone_keycodes
        FCB    $00,$01,$02,$04,$05,$06,$08,$09,$0A,$0C,$0D,$0E ; 8537
        FCB    $10,$11,$12,$14,$15,$16,$18,$19,$1A,$1C,$1D,$1E ; 8543
        FCB    $20,$21,$22,$24,$25,$26,$28,$29,$2A,$2C,$2D,$2E ; 854F
        FCB    $30,$31,$32,$34,$35,$36,$38,$39,$3A,$3C,$3D,$3E ; 855B
        FCB    $40,$41,$42,$44,$45,$46,$48,$49,$4A,$4C,$4D,$4E ; 8567
        FCB    $50,$51,$52,$54,$55,$56,$58,$59,$5A,$5C,$5D,$5E ; 8573
        FCB    $60,$61,$62,$64,$65,$66,$68,$69,$6A,$6C,$6D,$6E ; 857F
        FCB    $70,$71,$72,$74,$75,$76,$78,$79,$7A,$7C,$7D,$7E ; 858B

* IRQ: 메인 CPU가 명령을 보냈다. 명령은 메인 루프가 실행한다.
sound_irq
        STA    IO_IRQ_ACK               ; 8597 b74000
        STA    IO_IRQ_ACK               ; 859A b74000
        LDA    >IO_SOUNDLATCH           ; 859D b60000  명령
        TST    >stereo_mode             ; 85A0 7d6035  스테레오: 번호 그대로
        BNE    loc_85B0                 ; 85A3 260b
        CMPA   #$3B                     ; 85A5 813b  곡과 제어 명령은 변환하지 않음
        LBHI   loc_85B0                 ; 85A7 10220005
        LDX    #fx_mono_map             ; 85AB 8ef34f  모노: 효과음의 좌/우 버전을 하나로
        LDA    A,X                      ; 85AE a686
loc_85B0
        STA    >cmd_number              ; 85B0 b7601c
        LDA    #$01                     ; 85B3 8601  다음 틱에 확인됨
        STA    >cmd_pending             ; 85B5 b76028
        RTI                             ; 85B8 3b

* 채널 3에서 곡의 첫 틱: 모든 채널의 트랙 기록을 준비한다. 그 뒤로는 핸들러가 트랙을 연주한다
music_ch3_first
        JSR    music_init_tracks        ; 85B9 bdc7e1  첫 틱: 모든 트랙 기록
        LDU    #music_ch3_tick          ; 85BC ce85ec  다음 틱부터
        STU    ,Y                       ; 85BF efa4
        RTS                             ; 85C1 39

* 첫 틱, 채널 4: 아직 할 일 없음. 기록은 같은 틱에 채널 3이 준비한다
music_ch4_first
        LDU    #music_ch4_tick          ; 85C2 ce85fb  다음 틱부터 연주
        STU    ,Y                       ; 85C5 efa4
        RTS                             ; 85C7 39
music_ch5_first
        LDU    #music_ch5_tick          ; 85C8 ce8600  마찬가지
        STU    ,Y                       ; 85CB efa4
        RTS                             ; 85CD 39
music_ch6_first
        LDU    #music_ch6_tick          ; 85CE ce8605  마찬가지
        STU    ,Y                       ; 85D1 efa4
        RTS                             ; 85D3 39
music_ch7_first
        LDU    #music_ch7_tick          ; 85D4 ce860a  마찬가지
        STU    ,Y                       ; 85D7 efa4
        RTS                             ; 85D9 39

* 곡 $49 와 $4D 의 추가 채널 셋: 기록은 이 틱의 뒤쪽에서 채널 3이 준비한다
music_ch0_first
        LDU    #music_ch0_tick          ; 85DA ce860f  마찬가지
        STU    ,Y                       ; 85DD efa4
        RTS                             ; 85DF 39
music_ch1_first
        LDU    #music_ch1_tick          ; 85E0 ce8614  마찬가지
        STU    ,Y                       ; 85E3 efa4
        RTS                             ; 85E5 39
music_ch2_first
        LDU    #music_ch2_tick          ; 85E6 ce8619  마찬가지
        STU    ,Y                       ; 85E9 efa4
        RTS                             ; 85EB 39

* 음악 채널 핸들러: X의 트랙 기록을 한 틱 연주한다
music_ch3_tick
        LDX    #trk_ch3                 ; 85EC 8e6039
music_run_track
        JSR    music_track_tick         ; 85EF bdc594
        INCA                            ; 85F2 4c  $FF: 트랙이 끝났음
        BNE    loc_85FA                 ; 85F3 2605
        LDU    #chan_stop               ; 85F5 ce80ed  다음 틱에 채널 해제
        STU    ,Y                       ; 85F8 efa4
loc_85FA
        RTS                             ; 85FA 39
music_ch4_tick
        LDX    #trk_ch4                 ; 85FB 8e6049  채널 4
        BRA    music_run_track          ; 85FE 20ef
music_ch5_tick
        LDX    #trk_ch5                 ; 8600 8e6059  채널 5
        BRA    music_run_track          ; 8603 20ea
music_ch6_tick
        LDX    #trk_ch6                 ; 8605 8e6069  채널 6
        BRA    music_run_track          ; 8608 20e5
music_ch7_tick
        LDX    #trk_ch7                 ; 860A 8e6079  채널 7
        BRA    music_run_track          ; 860D 20e0
music_ch0_tick
        LDX    #trk_ch0                 ; 860F 8e6089  채널 0
        BRA    music_run_track          ; 8612 20db
music_ch1_tick
        LDX    #trk_ch1                 ; 8614 8e6099  채널 1
        BRA    music_run_track          ; 8617 20d6
music_ch2_tick
        LDX    #trk_ch2                 ; 8619 8e60a9  채널 2
        BRA    music_run_track          ; 861C 20d1

* 쓰이지 않음: 호출하는 곳 없음. 입력: B = 연결 * 2: 캐리어 수. 아래 루프는 연주기가 C5C6 에서 하듯 음량에 페이드를 더한다
music_fade_unused
        LDU    #alg_carriers            ; 861E cec720
        LDD    B,U                      ; 8621 ecc5
        ADDA   >cur_channel             ; 8623 bb601b  첫 캐리어 레지스터
        STB    >tl_count                ; 8626 f7601e
        RTS                             ; 8629 39
loc_862A
        ADDB   >fade_atten              ; 862A fb602e  음량 + 페이드
        JSR    ym_write                 ; 862D bd8000
        ADDA   #$08                     ; 8630 8b08  다음 오퍼레이터
        DEC    >tl_count                ; 8632 7a601e
        BNE    loc_862A                 ; 8635 26f3
        RTS                             ; 8637 39

* 드럼 3의 매개변수 블록(형식: ym_load_voice)
drum3_params
        FCB    $C0,$00,$00              ; 8638  왼쪽+오른쪽, 피드백 0, 연결 0
        FCB    $40,$00,$1F,$00,$00,$0C  ; 863B  M1: DT1 4 MUL 0, TL 0, KS 0 AR 31, D1R 0, DT2 0 D2R 0, D1L 0 RR 12
        FCB    $40,$02,$1A,$11,$00,$C6  ; 8641  C1: DT1 4 MUL 0, TL 2, KS 0 AR 26, D1R 17, DT2 0 D2R 0, D1L 12 RR 6
        FCB    $40,$06,$1D,$10,$13,$16  ; 8647  M2: DT1 4 MUL 0, TL 6, KS 0 AR 29, D1R 16, DT2 0 D2R 19, D1L 1 RR 6
        FCB    $40,$84,$1A,$10,$13,$16  ; 864D  C2 (캐리어): DT1 4 MUL 0, TL 4 + 감쇠, KS 0 AR 26, D1R 16, DT2 0 D2R 19, D1L 1 RR 6
