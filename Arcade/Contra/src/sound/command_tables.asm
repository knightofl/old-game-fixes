* command_tables - 시작 주소 $F2D7
* 사운드 명령 번호에 대한 시작 루틴 표.

* 사운드 명령 $00-$3B 의 시작 루틴, 인덱스는 명령 * 2 ( 81FA ). $1C-$24 (채널 둘)는 첫째 부분.
fx_table
        FDB    chan_stop                ; F2D7  $00 무음: 표를 읽기 전에 처리됨
        FDB    fx_01_start              ; F2D9  $01
        FDB    fx_02_start              ; F2DB  $02
        FDB    fx_03_start              ; F2DD  $03
        FDB    fx_04_start              ; F2DF  $04
        FDB    fx_05_start              ; F2E1  $05
        FDB    fx_06_start              ; F2E3  $06
        FDB    fx_07_start              ; F2E5  $07
        FDB    fx_08_start              ; F2E7  $08
        FDB    fx_09_start              ; F2E9  $09
        FDB    fx_0a_start              ; F2EB  $0A
        FDB    fx_0b_start              ; F2ED  $0B
        FDB    fx_0c_start              ; F2EF  $0C
        FDB    fx_0d_start              ; F2F1  $0D
        FDB    fx_0e_start              ; F2F3  $0E
        FDB    fx_0f_start              ; F2F5  $0F
        FDB    fx_10_start              ; F2F7  $10
        FDB    fx_11_start              ; F2F9  $11
        FDB    fx_12_start              ; F2FB  $12
        FDB    fx_13_start              ; F2FD  $13
        FDB    fx_14_start              ; F2FF  $14
        FDB    fx_15_start              ; F301  $15
        FDB    fx_16_start              ; F303  $16
        FDB    fx_17_start              ; F305  $17
        FDB    fx_18_start              ; F307  $18
        FDB    fx_19_start              ; F309  $19
        FDB    fx_1a_start              ; F30B  $1A
        FDB    fx_1b_start              ; F30D  $1B
        FDB    fx_1c_start              ; F30F  $1C, 채널 둘, 부분 1
        FDB    fx_1d_start              ; F311  $1D, 채널 둘, 부분 1
        FDB    fx_1e_start              ; F313  $1E, 채널 둘, 부분 1
        FDB    fx_1f_start              ; F315  $1F, 채널 둘, 부분 1
        FDB    fx_20_start              ; F317  $20, 채널 둘, 부분 1
        FDB    fx_21_start              ; F319  $21, 채널 둘, 부분 1
        FDB    fx_22_start              ; F31B  $22, 채널 둘, 부분 1
        FDB    fx_23_start              ; F31D  $23, 채널 둘, 부분 1
        FDB    fx_24_start              ; F31F  $24, 채널 둘, 부분 1
        FDB    fx_25_start              ; F321  $25
        FDB    fx_26_start              ; F323  $26
        FDB    fx_27_start              ; F325  $27
        FDB    fx_28_start              ; F327  $28
        FDB    fx_29_start              ; F329  $29
        FDB    fx_2a_start              ; F32B  $2A
        FDB    fx_2b_start              ; F32D  $2B
        FDB    fx_2c_start              ; F32F  $2C
        FDB    fx_2d_start              ; F331  $2D
        FDB    fx_2e_start              ; F333  $2E
        FDB    fx_2f_start              ; F335  $2F
        FDB    fx_30_start              ; F337  $30
        FDB    fx_31_start              ; F339  $31
        FDB    fx_32_start              ; F33B  $32
        FDB    fx_33_start              ; F33D  $33
        FDB    fx_34_start              ; F33F  $34
        FDB    fx_35_start              ; F341  $35
        FDB    fx_36_start              ; F343  $36
        FDB    fx_37_start              ; F345  $37
        FDB    fx_38_start              ; F347  $38
        FDB    fx_39_start              ; F349  $39
        FDB    fx_3a_start              ; F34B  $3A
        FDB    fx_3b_start              ; F34D  $3B

* 모노: 인터럽트에서 하는 명령 $00-$3B 의 변환( 85AB ). $07-$09 -> $09, $0A-$0C -> $0C, $1C-$2D : 셋씩 묶인 조(왼쪽, 오른쪽, 가운데) -> 그 마지막 것.
fx_mono_map
        FCB    $00,$01,$02,$03,$04,$05,$06,$09,$09,$09,$0C,$0C,$0C,$0D,$0E,$0F ; F34F  $00-$0F
        FCB    $10,$11,$12,$13,$14,$15,$16,$17,$18,$19,$1A,$1B,$1E,$1E,$1E,$21 ; F35F  $10-$1F
        FCB    $21,$21,$24,$24,$24,$27,$27,$27,$2A,$2A,$2A,$2D,$2D,$2D,$2E,$2F ; F36F  $20-$2F
        FCB    $30,$31,$32,$33,$34,$35,$36,$37,$38,$39,$3A,$3B ; F37F  $30-$3B

* 채널 둘을 쓰는 효과음 $1C-$24 의 둘째 부분, 인덱스는 (명령 - $1C ) * 2 ( 81F5 ). 채널 0-2 중 다른 채널에서 실행된다
fx_table_part2
        FDB    fx_1c_second_start       ; F38B  $1C, 부분 2
        FDB    fx_1d_second_start       ; F38D  $1D, 부분 2
        FDB    fx_1e_second_start       ; F38F  $1E, 부분 2
        FDB    fx_1f_second_start       ; F391  $1F, 부분 2
        FDB    fx_20_second_start       ; F393  $20, 부분 2
        FDB    fx_21_second_start       ; F395  $21, 부분 2
        FDB    fx_22_second_start       ; F397  $22, 부분 2
        FDB    fx_23_second_start       ; F399  $23, 부분 2
        FDB    fx_24_second_start       ; F39B  $24, 부분 2

* 음 코드로 cur_channel 의 음높이 설정. 입력: A = 옥타브 b6-4, 반음 b3-0 (0 = C#, 11 = C, 12-15 = 다음 옥타브). 키 소수부 0. X 보존.
ym_set_note
        PSHS   X                        ; F39D 3410
        TFR    A,B                      ; F39F 1f89
        ANDA   #$0F                     ; F3A1 840f
        ANDB   #$70                     ; F3A3 c470  옥타브
        STB    >pitch_tmp               ; F3A5 f76021
        LDX    #note_keycodes           ; F3A8 8ef403
        LDB    A,X                      ; F3AB e686  YM2151의 음 값(3, 7, 11 은 빠짐)
        ADDB   >pitch_tmp               ; F3AD fb6021  옥타브 + 음
        LDA    #$28                     ; F3B0 8628  키 코드 레지스터
        ORA    >cur_channel             ; F3B2 ba601b
        JSR    ym_write                 ; F3B5 bd8000
        LDD    #$3000                   ; F3B8 cc3000  키 소수부 0
        ORA    >cur_channel             ; F3BB ba601b
        PULS   X                        ; F3BE 3510
        JMP    ym_write                 ; F3C0 7e8000

* cur_channel 의 음높이 설정. 입력: A = 반음 0-95 (0 = C#0, 더 크거나 음수인 값은 모듈로 96 ). 키 소수부 0. X 보존.
ym_set_semitone
        PSHS   X                        ; F3C3 3410
loc_F3C5
        CMPA   #$60                     ; F3C5 8160  모듈로 96
        BCS    loc_F3CD                 ; F3C7 2504
        SUBA   #$60                     ; F3C9 8060  한 바퀴 = 8옥타브
        BRA    loc_F3C5                 ; F3CB 20f8
loc_F3CD
        LDX    #semitone_keycodes       ; F3CD 8e8537
        LDB    A,X                      ; F3D0 e686  키 코드
        LDA    #$28                     ; F3D2 8628
        ORA    >cur_channel             ; F3D4 ba601b
        JSR    ym_write                 ; F3D7 bd8000
        LDD    #$3000                   ; F3DA cc3000  키 소수부 0
        ORA    >cur_channel             ; F3DD ba601b
        PULS   X                        ; F3E0 3510
        JMP    ym_write                 ; F3E2 7e8000

* 효과음의 음량. 입력: A = 감쇠, B = 매개변수 블록의 연결(0-7). 모든 캐리어의 TL = A + fx_atten
ym_set_level
        PSHS   B,A                      ; F3E5 3406  레벨은 ,S, B는 1,S
        LDX    #alg_carriers            ; F3E7 8ec720
        LSLB                            ; F3EA 58
        LDD    B,X                      ; F3EB ec85  첫 캐리어 레지스터, 캐리어 수
        ADDA   >cur_channel             ; F3ED bb601b
        STB    <<1,S                    ; F3F0 e761  카운터
loc_F3F2
        LDB    ,S                       ; F3F2 e6e4
        ADDB   >fx_atten                ; F3F4 fb6034  효과음의 전체 레벨. $7F 로 제한하지 않는다
        JSR    ym_write                 ; F3F7 bd8000
        ADDA   #$08                     ; F3FA 8b08  다음 오퍼레이터
        DEC    <<1,S                    ; F3FC 6a61  캐리어를 모두 썼나?
        BNE    loc_F3F2                 ; F3FE 26f2
        LEAS   <<2,S                    ; F400 3262
        RTS                             ; F402 39

* 반음 0-15 의 YM2151 음 값(0 = C#). $0F 보다 큰 값은 다음 옥타브에 속한다
note_keycodes
        FCB    $00,$01,$02,$04,$05,$06,$08,$09,$0A,$0C,$0D,$0E,$10,$11,$12,$13 ; F403  마지막 항목은 $14 (E)여야 한다. $13 은 정규 음 값이 아니지만 칩은 같은 음을 내므로(ymfm: 음 3 = 음 4) 들리는 차이는 없다

* 쓰이지 않음: 참조 없음. 아래 표와 같은 꼴이며 양쪽으로 3씩 더 크다
rnd_semitones_wide
        FCB    $FB,$09,$F6,$FC,$05,$06,$F7,$07,$F8,$0B,$FC,$03,$F9,$07,$09,$F8 ; F413
        FCB    $08,$F8,$05,$FB,$09,$FC,$F9,$F8,$06,$07,$FA,$07,$04,$04,$F8,$FA ; F423
        FCB    $F8,$0B,$FC,$03,$F9,$07,$09,$F8,$FB,$09,$F6,$FC,$05,$06,$F7,$07 ; F433
        FCB    $08,$F8,$05,$FB,$09,$FC,$F9,$F8,$06,$07,$FA,$07,$04,$04,$F8,$FA ; F443
        FCB    $F8,$0B,$FC,$03,$F9,$07,$09,$F8,$08,$F8,$05,$FB,$09,$FC,$F9,$F8 ; F453
        FCB    $FB,$09,$F6,$FC,$05,$06,$F7,$07,$06,$07,$FA,$07,$04,$04,$F8,$FA ; F463
        FCB    $F8,$0B,$FC,$03,$F9,$07,$09,$F8,$08,$F8,$05,$FB,$09,$FC,$F9,$F8 ; F473
        FCB    $06,$07,$FA,$07,$04,$04,$F8,$FA,$FB,$09,$F6,$FC,$05,$06,$F7,$07 ; F483

* 무작위처럼 보이는 순서의 부호 있는 반음 변화량, 8개 묶음마다 합이 0에 가깝다. 인덱스 = 카운터 AND $7F . 효과음이 음 코드나 반음에 더한다.
rnd_semitones
        FCB    $FE,$06,$F9,$FF,$02,$03,$FA,$04,$FB,$08,$FF,$00,$FC,$04,$06,$FB ; F493
        FCB    $05,$FB,$02,$FE,$06,$FF,$FC,$FB,$03,$04,$FD,$04,$01,$01,$FB,$FD ; F4A3
        FCB    $FB,$08,$FF,$00,$FC,$04,$06,$FB,$FE,$06,$F9,$FF,$02,$03,$FA,$04 ; F4B3
        FCB    $05,$FB,$02,$FE,$06,$FF,$FC,$FB,$03,$04,$FD,$04,$01,$01,$FB,$FD ; F4C3
        FCB    $FB,$08,$FF,$00,$FC,$04,$06,$FB,$05,$FB,$02,$FE,$06,$FF,$FC,$FB ; F4D3
        FCB    $FE,$06,$F9,$FF,$02,$03,$FA,$04,$03,$04,$FD,$04,$01,$01,$FB,$FD ; F4E3
        FCB    $FB,$08,$FF,$00,$FC,$04,$06,$FB,$05,$FB,$02,$FE,$06,$FF,$FC,$FB ; F4F3
        FCB    $03,$04,$FD,$04,$01,$01,$FB,$FD,$FE,$06,$F9,$FF,$02,$03,$FA,$04 ; F503

* 효과음 CFAF 와 CFB4 가 음 코드에 더하는 부호 있는 변화량. 인덱스 = 카운터 AND $0F 이므로 첫 줄만 쓰인다
fx_note_steps
        FCB    $01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$F1 ; F513  15 번 위로, 그 뒤 15 번 아래로
        FCB    $08,$00,$00,$00,$00,$F0,$00,$00,$00,$00,$00,$08,$00,$00,$00,$00 ; F523  쓰이지 않음
        FCB    $02,$02,$02,$02,$02,$02,$02,$01,$FE,$FE,$FE,$FE,$FE,$FE,$FE,$FF ; F533  쓰이지 않음

* 쓰이지 않는 ROM
        FILL   $FF,2741                 ; F543

* 6809 벡터
sound_vectors
        FDB    sound_irq                ; FFF8  IRQ: 메인 CPU의 명령
        FDB    $FFFF                    ; FFFA  SWI, 쓰이지 않음
        FDB    $FFFF                    ; FFFC  NMI, 쓰이지 않음
        FDB    sound_reset              ; FFFE  RESET
