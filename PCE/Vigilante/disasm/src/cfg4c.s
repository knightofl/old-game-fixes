; cfg4c: ROM 파일 0x58000-0x5DFFF, CPU 주소 $4000부터 배치
.segment "CFG4C"
.org $4000

; ==== ROM 파일 뱅크 $2C (0x58000) ====

; 요청 링 $3157(16칸)에서 하나를 꺼낸다. 읽기 인덱스 $3178, 쓰기 인덱스 $3177, 둘 다 15→0으로 줄어들며 돈다. 출력:
; 비었으면 Z=1, 아니면 A=소리 번호, Z=0.
snd_request_pop:
    ldy snd_request_read_idx                    ; 4000 AC 78 31         | snd_request_read_idx: 요청 링 읽기 인덱스
    cpy snd_request_write_idx                   ; 4003 CC 77 31         | snd_request_write_idx: 요청 링 쓰기 인덱스(sound_request가 갱신)
    beq L_2C_4016                               ; 4006 F0 0E            | Y = snd_request_write_idx이면 → L_2C_4016
    dec snd_request_read_idx                    ; 4008 CE 78 31
    bpl L_2C_4012                               ; 400B 10 05
    lda #$0F                                    ; 400D A9 0F
    sta snd_request_read_idx                    ; 400F 8D 78 31
L_2C_4012:
    lda snd_request_ring,y                      ; 4012 B9 57 31         | snd_request_ring: 소리 요청 링 16바이트($3157–$3166)
    iny                                         ; 4015 C8
L_2C_4016:
    rts                                         ; 4016 60


; 빈 논리 슬롯 큐 $3167(16칸)에서 번호를 꺼내 X로 준다. 읽기 $317A, 쓰기 $3179. 남은 슬롯이 없으면 Z=1.
snd_slot_alloc:
    ldy snd_free_slot_read_idx                  ; 4017 AC 7A 31         | snd_free_slot_read_idx: 빈 슬롯 링 읽기 인덱스
    cpy snd_free_slot_write_idx                 ; 401A CC 79 31         | snd_free_slot_write_idx: 빈 슬롯 링 쓰기 인덱스
    beq L_2C_402D                               ; 401D F0 0E            | Y = snd_free_slot_write_idx이면 → L_2C_402D
    dec snd_free_slot_read_idx                  ; 401F CE 7A 31
    bpl L_2C_4029                               ; 4022 10 05
    lda #$0F                                    ; 4024 A9 0F
    sta snd_free_slot_read_idx                  ; 4026 8D 7A 31
L_2C_4029:
    ldx snd_free_slot_ring,y                    ; 4029 BE 67 31         | snd_free_slot_ring: 빈 논리 슬롯 번호의 링 16바이트($3167–$3176)
    iny                                         ; 402C C8
L_2C_402D:
    rts                                         ; 402D 60

    ldx snd_slot_index                          ; 402E AE 7B 31 [orphan] | snd_slot_index: 이번에 갱신하는 슬롯 번호(11→0)
; 슬롯 X를 빈 슬롯 큐 $3167에 되돌리고 snd_slot_state와 snd_slot_is_sfx를 0으로 한다. 바로 앞 $402E–$4030은
; 실행되지 않는 `ldx $317B` 명령이다.
snd_slot_free:
    txa                                         ; 4031 8A
    ldy snd_free_slot_write_idx                 ; 4032 AC 79 31         | snd_free_slot_write_idx: 빈 슬롯 링 쓰기 인덱스
    sta snd_free_slot_ring,y                    ; 4035 99 67 31         | snd_free_slot_ring: 빈 논리 슬롯 번호의 링 16바이트($3167–$3176)
    dec snd_free_slot_write_idx                 ; 4038 CE 79 31
    bpl L_2C_4042                               ; 403B 10 05
    lda #$0F                                    ; 403D A9 0F
    sta snd_free_slot_write_idx                 ; 403F 8D 79 31
L_2C_4042:
    stz snd_slot_state,x                        ; 4042 9E 7E 31         | snd_slot_state: 슬롯 상태[12]
    stz snd_slot_is_sfx,x                       ; 4045 9E 8A 31         | snd_slot_is_sfx: [12] 1이면 효과음(매 프레임 갱신, 감쇠 없음)
    rts                                         ; 4048 60


; 리셋 때 한 번 호출($E659). 주 음량 $FF, LFO 끔, 템포 0, 빈 슬롯 큐에 1–11을 넣고(0번은 RAM이 0으로 지워진 덕에
; 첫 칸에 있음) PSG 6채널의 음량을 0으로 한다. $3155=$20은 읽는 곳이 없다.
snd_init:
    ldx #$FF                                    ; 4049 A2 FF
    stx PSG_MAINVOL                             ; 404B 8E 01 08         | PSG_MAINVOL: 전체 음량
    stz PSG_LFO_CTRL                            ; 404E 9C 09 08         | PSG_LFO_CTRL: LFO 제어
    stz snd_tempo                               ; 4051 9C 53 31         | snd_tempo: 템포
    ldy #$0F                                    ; 4054 A0 0F
    ldx #$0B                                    ; 4056 A2 0B
    lda #$01                                    ; 4058 A9 01
L_2C_405A:
    sta snd_free_slot_ring,y                    ; 405A 99 67 31         | snd_free_slot_ring: 빈 논리 슬롯 번호의 링 16바이트($3167–$3176)
    inc a                                       ; 405D 1A
    dey                                         ; 405E 88
    dex                                         ; 405F CA
    bne L_2C_405A                               ; 4060 D0 F8            | X 감소 결과가 아직 0이 아니면 → L_2C_405A
    sty snd_free_slot_write_idx                 ; 4062 8C 79 31         | snd_free_slot_write_idx: 빈 슬롯 링 쓰기 인덱스
    ldx #$05                                    ; 4065 A2 05
L_2C_4067:
    stx PSG_CHSEL                               ; 4067 8E 00 08         | PSG_CHSEL: 음원 채널 선택
    stz PSG_CHVOL                               ; 406A 9C 05 08         | PSG_CHVOL: 채널 좌우 음량
    dex                                         ; 406D CA
    bpl L_2C_4067                               ; 406E 10 F7
    lda #$20                                    ; 4070 A9 20
    sta snd_unused_3155                         ; 4072 8D 55 31         | snd_unused_3155: snd_init이 $20을 쓸 뿐 읽는 곳이 없다
    rts                                         ; 4075 60


; 슬롯 X의 악기 번호($31F6)로 PSG 채널에 파형 32바이트(wave_table + (번호&$3F)*32)를 쓰고, instrument_table +
; 번호*8의 앞 5바이트를 엔벨로프 값 $321A/$3226/$3232/$323E/$324A에 복사한다. 채널을 껐다가($40, $00) 파형을 쓴다.
snd_load_instrument:
    sei                                         ; 4076 78
    lda snd_slot_psg_channel,x                  ; 4077 BD A2 31         | snd_slot_psg_channel: [12] PSG 채널
    sta PSG_CHSEL                               ; 407A 8D 00 08         | PSG_CHSEL: 음원 채널 선택
    lda #$40                                    ; 407D A9 40
    sta PSG_CTRL                                ; 407F 8D 04 08         | PSG_CTRL: 채널 켜기, DDA, 음량
    lda #$00                                    ; 4082 A9 00
    sta PSG_CTRL                                ; 4084 8D 04 08
    stz $25                                     ; 4087 64 25
    lda snd_slot_instrument,x                   ; 4089 BD F6 31         | snd_slot_instrument: [12] 악기(=파형) 번호
    and #$3F                                    ; 408C 29 3F
    sta $24                                     ; 408E 85 24
    lda #$05                                    ; 4090 A9 05
L_2C_4092:
    asl $24                                     ; 4092 06 24
    rol $25                                     ; 4094 26 25
    dec a                                       ; 4096 3A
    bne L_2C_4092                               ; 4097 D0 F9            | A 감소 결과가 아직 0이 아니면 → L_2C_4092
    lda $24                                     ; 4099 A5 24
    clc                                         ; 409B 18
    adc #<wave_table                            ; 409C 69 ED
    sta $24                                     ; 409E 85 24
    lda $25                                     ; 40A0 A5 25
    adc #>wave_table                            ; 40A2 69 46
    sta $25                                     ; 40A4 85 25
    lda #$08                                    ; 40A6 A9 08
    sta $22                                     ; 40A8 85 22
    cly                                         ; 40AA C2
L_2C_40AB:
    lda ($24),y                                 ; 40AB B1 24
    sta PSG_WAVE                                ; 40AD 8D 06 08         | PSG_WAVE: 파형 데이터
    iny                                         ; 40B0 C8
    lda ($24),y                                 ; 40B1 B1 24
    sta PSG_WAVE                                ; 40B3 8D 06 08
    iny                                         ; 40B6 C8
    lda ($24),y                                 ; 40B7 B1 24
    sta PSG_WAVE                                ; 40B9 8D 06 08
    iny                                         ; 40BC C8
    lda ($24),y                                 ; 40BD B1 24
    sta PSG_WAVE                                ; 40BF 8D 06 08
    iny                                         ; 40C2 C8
    dec $22                                     ; 40C3 C6 22
    bne L_2C_40AB                               ; 40C5 D0 E4            | $22 감소 결과가 아직 0이 아니면 → L_2C_40AB
    cli                                         ; 40C7 58
    cly                                         ; 40C8 C2
    lda snd_slot_instrument,x                   ; 40C9 BD F6 31
    stz $25                                     ; 40CC 64 25
    asl a                                       ; 40CE 0A
    asl a                                       ; 40CF 0A
    asl a                                       ; 40D0 0A
    rol $25                                     ; 40D1 26 25
    sta $24                                     ; 40D3 85 24
    lda $24                                     ; 40D5 A5 24
    clc                                         ; 40D7 18
    adc #<instrument_table                      ; 40D8 69 CD
    sta $24                                     ; 40DA 85 24
    lda $25                                     ; 40DC A5 25
    adc #>instrument_table                      ; 40DE 69 4C
    sta $25                                     ; 40E0 85 25
    lda ($24),y                                 ; 40E2 B1 24
    sta snd_slot_env_attack,x                   ; 40E4 9D 1A 32         | snd_slot_env_attack: [12] 어택 증가량
    iny                                         ; 40E7 C8
    lda ($24),y                                 ; 40E8 B1 24
    sta snd_slot_env_decay,x                    ; 40EA 9D 26 32         | snd_slot_env_decay: [12] 디케이 감소량
    iny                                         ; 40ED C8
    lda ($24),y                                 ; 40EE B1 24
    sta snd_slot_env_sustain_level,x            ; 40F0 9D 32 32         | snd_slot_env_sustain_level: [12] 서스테인 레벨
    iny                                         ; 40F3 C8
    lda ($24),y                                 ; 40F4 B1 24
    sta snd_slot_env_sustain_rate,x             ; 40F6 9D 3E 32         | snd_slot_env_sustain_rate: [12] 서스테인 중 감소량
    iny                                         ; 40F9 C8
    lda ($24),y                                 ; 40FA B1 24
    sta snd_slot_env_release,x                  ; 40FC 9D 4A 32         | snd_slot_env_release: [12] 릴리스 감소량
    rts                                         ; 40FF 60


; 슬롯 X의 음 $31C6을 PSG에 쓴다. 잡음 플래그 $3292=0이면 period_table[max(음-11,0)]을 주파수로, 아니면 $80 OR
; (음&$1F)를 잡음 레지스터로 쓴다.
snd_write_pitch:
    lda snd_slot_noise,x                        ; 4100 BD 92 32         | snd_slot_noise: [12] 0이 아니면 잡음 모드
    bne L_2C_4128                               ; 4103 D0 23            | snd_slot_noise ≠ 0이면 → L_2C_4128
    sei                                         ; 4105 78
    lda snd_slot_psg_channel,x                  ; 4106 BD A2 31         | snd_slot_psg_channel: [12] PSG 채널
    sta PSG_CHSEL                               ; 4109 8D 00 08         | PSG_CHSEL: 음원 채널 선택
    stz PSG_NOISE                               ; 410C 9C 07 08         | PSG_NOISE: 잡음 켜기와 주파수
    lda snd_slot_note,x                         ; 410F BD C6 31         | snd_slot_note: [12] 음 번호(잡음 모드에서는 아래 5비트가 잡음 주파수)
    sec                                         ; 4112 38
    sbc #$0B                                    ; 4113 E9 0B
    bcs L_2C_4118                               ; 4115 B0 01            | 빌림이 없으면(0 이상) → L_2C_4118
    cla                                         ; 4117 62
L_2C_4118:
    asl a                                       ; 4118 0A
    tay                                         ; 4119 A8
    lda period_table,y                          ; 411A B9 0D 46
    sta PSG_FREQ_LO                             ; 411D 8D 02 08         | PSG_FREQ_LO: 주파수 하위
    lda period_table+1,y                        ; 4120 B9 0E 46
    sta PSG_FREQ_HI                             ; 4123 8D 03 08         | PSG_FREQ_HI: 주파수 상위
    cli                                         ; 4126 58
    rts                                         ; 4127 60

L_2C_4128:
    sei                                         ; 4128 78
    lda snd_slot_psg_channel,x                  ; 4129 BD A2 31
    sta PSG_CHSEL                               ; 412C 8D 00 08
    lda snd_slot_note,x                         ; 412F BD C6 31
    and #$1F                                    ; 4132 29 1F
    ora #$80                                    ; 4134 09 80
    sta PSG_NOISE                               ; 4136 8D 07 08
    cli                                         ; 4139 58
    rts                                         ; 413A 60


; 슬롯 X의 엔벨로프를 한 틱 진행한다. 단계 $320E&7로 dispatch_table_414F를 골라 점프.
snd_envelope_step:
    lda snd_slot_env_stage,x                    ; 413B BD 0E 32         | snd_slot_env_stage: [12] 엔벨로프 단계 0 어택, 1 디케이, 2 서스테인, 3 릴리스, 4 끝
    and #$07                                    ; 413E 29 07
    asl a                                       ; 4140 0A
    tay                                         ; 4141 A8
    lda snd_envelope_stage_table,y              ; 4142 B9 4F 41
    sta $24                                     ; 4145 85 24
    lda snd_envelope_stage_table+1,y            ; 4147 B9 50 41
    sta $25                                     ; 414A 85 25
    jmp (job_vector)                            ; 414C 6C 24 20


; 엔벨로프 단계별 처리 8항목: 0 어택, 1 디케이, 2 서스테인 감쇠, 3 릴리스, 4–7 끝(아무것도 안 함).
snd_envelope_stage_table:
    .word snd_env_attack                        ; [  0] $415F
    .word snd_env_decay                         ; [  1] $416F
    .word snd_env_sustain                       ; [  2] $4185
    .word snd_env_release                       ; [  3] $4197
    .word snd_env_done                          ; [  4] $41BA
    .word snd_env_done                          ; [  5] $41BA
    .word snd_env_done                          ; [  6] $41BA
    .word snd_env_done                          ; [  7] $41BA

; 단계 0: 레벨 $3202에 $321A를 더한다. 넘치면 $FF로 하고 단계 1로.
snd_env_attack:
    lda snd_slot_env_attack,x                   ; 415F BD 1A 32         | snd_slot_env_attack: [12] 어택 증가량
    clc                                         ; 4162 18
    adc snd_slot_env_level,x                    ; 4163 7D 02 32         | snd_slot_env_level: [12] 엔벨로프 레벨 0–255. PSG에는 1/8로 쓴다
    bcc L_2C_41A4                               ; 4166 90 3C            | 올림이 없으면 → L_2C_41A4
    inc snd_slot_env_stage,x                    ; 4168 FE 0E 32         | snd_slot_env_stage: [12] 엔벨로프 단계 0 어택, 1 디케이, 2 서스테인, 3 릴리스, 4 끝
    lda #$FF                                    ; 416B A9 FF
    bra L_2C_41A4                               ; 416D 80 35


; 단계 1: 레벨에서 $3226을 뺀다. $3232(서스테인 레벨)보다 낮아지면 그 값으로 하고 단계 2로. 0 아래면 레벨 0, 단계
; 2.
snd_env_decay:
    lda snd_slot_env_level,x                    ; 416F BD 02 32         | snd_slot_env_level: [12] 엔벨로프 레벨 0–255. PSG에는 1/8로 쓴다
    sec                                         ; 4172 38
    sbc snd_slot_env_decay,x                    ; 4173 FD 26 32         | snd_slot_env_decay: [12] 디케이 감소량
    bcc L_2C_4191                               ; 4176 90 19            | 빌림이 있으면(음수) → L_2C_4191
    cmp snd_slot_env_sustain_level,x            ; 4178 DD 32 32         | snd_slot_env_sustain_level: [12] 서스테인 레벨
    bcs L_2C_41A4                               ; 417B B0 27            | A >= snd_slot_env_sustain_level이면 → L_2C_41A4
    inc snd_slot_env_stage,x                    ; 417D FE 0E 32         | snd_slot_env_stage: [12] 엔벨로프 단계 0 어택, 1 디케이, 2 서스테인, 3 릴리스, 4 끝
    lda snd_slot_env_sustain_level,x            ; 4180 BD 32 32
    bra L_2C_41A4                               ; 4183 80 1F


; 단계 2: 레벨에서 $323E를 뺀다. 0 아래면 레벨 0, 단계 4(끝).
snd_env_sustain:
    lda snd_slot_env_level,x                    ; 4185 BD 02 32         | snd_slot_env_level: [12] 엔벨로프 레벨 0–255. PSG에는 1/8로 쓴다
    sec                                         ; 4188 38
    sbc snd_slot_env_sustain_rate,x             ; 4189 FD 3E 32         | snd_slot_env_sustain_rate: [12] 서스테인 중 감소량
    bcs L_2C_41A4                               ; 418C B0 16            | 빌림이 없으면(0 이상) → L_2C_41A4
    inc snd_slot_env_stage,x                    ; 418E FE 0E 32         | snd_slot_env_stage: [12] 엔벨로프 단계 0 어택, 1 디케이, 2 서스테인, 3 릴리스, 4 끝
L_2C_4191:
    inc snd_slot_env_stage,x                    ; 4191 FE 0E 32
    cla                                         ; 4194 62
    bra L_2C_41A4                               ; 4195 80 0D


; 단계 3: 레벨에서 $324A를 뺀다. 0 아래면 레벨 0, 단계 4. 값이 0인 악기는 릴리스 중에도 레벨이 유지된다.
; $41A4에서 레벨/8 OR $80을 PSG_CTRL(채널 음량 0–31)에 쓴다.
snd_env_release:
    lda snd_slot_env_level,x                    ; 4197 BD 02 32         | snd_slot_env_level: [12] 엔벨로프 레벨 0–255. PSG에는 1/8로 쓴다
    sec                                         ; 419A 38
    sbc snd_slot_env_release,x                  ; 419B FD 4A 32         | snd_slot_env_release: [12] 릴리스 감소량
    bcs L_2C_41A4                               ; 419E B0 04            | 빌림이 없으면(0 이상) → L_2C_41A4
    inc snd_slot_env_stage,x                    ; 41A0 FE 0E 32         | snd_slot_env_stage: [12] 엔벨로프 단계 0 어택, 1 디케이, 2 서스테인, 3 릴리스, 4 끝
    cla                                         ; 41A3 62
L_2C_41A4:
    sta snd_slot_env_level,x                    ; 41A4 9D 02 32
    lda snd_slot_psg_channel,x                  ; 41A7 BD A2 31         | snd_slot_psg_channel: [12] PSG 채널
    sei                                         ; 41AA 78
    sta PSG_CHSEL                               ; 41AB 8D 00 08         | PSG_CHSEL: 음원 채널 선택
    lda snd_slot_env_level,x                    ; 41AE BD 02 32
    lsr a                                       ; 41B1 4A
    lsr a                                       ; 41B2 4A
    lsr a                                       ; 41B3 4A
    ora #$80                                    ; 41B4 09 80
    sta PSG_CTRL                                ; 41B6 8D 04 08         | PSG_CTRL: 채널 켜기, DDA, 음량
    cli                                         ; 41B9 58

; 단계 4–7: rts.
snd_env_done:
    rts                                         ; 41BA 60


; 슬롯 X의 엔벨로프 단계를 3(릴리스)으로 바꾼다.
snd_envelope_release:
    lda #$03                                    ; 41BB A9 03
    sta snd_slot_env_stage,x                    ; 41BD 9D 0E 32         | snd_slot_env_stage: [12] 엔벨로프 단계 0 어택, 1 디케이, 2 서스테인, 3 릴리스, 4 끝
    rts                                         ; 41C0 60


; 슬롯 X의 음량 $31EA(좌우 4비트씩)를 PSG_CHVOL에 쓴다. 음악 슬롯이면 전역 감쇠 $3154를 한 바이트로 빼고 0 아래는
; 0으로 자른다. 효과음은 감쇠하지 않는다. 음이 시작될 때만 호출된다.
snd_write_volume:
    lda snd_slot_volume,x                       ; 41C1 BD EA 31         | snd_slot_volume: [12] 음표의 음량(위 4비트 왼쪽, 아래 4비트 오른쪽)
    sta $22                                     ; 41C4 85 22
    lda snd_slot_is_sfx,x                       ; 41C6 BD 8A 31         | snd_slot_is_sfx: [12] 1이면 효과음(매 프레임 갱신, 감쇠 없음)
    bne L_2C_41D7                               ; 41C9 D0 0C            | snd_slot_is_sfx ≠ 0이면 → L_2C_41D7
    lda $22                                     ; 41CB A5 22
    sec                                         ; 41CD 38
    sbc snd_music_attenuation                   ; 41CE ED 54 31         | snd_music_attenuation: 음악 음량에서 빼는 값(좌우 4비트씩)
    sta $22                                     ; 41D1 85 22
    bcs L_2C_41D7                               ; 41D3 B0 02            | 빌림이 없으면(0 이상) → L_2C_41D7
    stz $22                                     ; 41D5 64 22
L_2C_41D7:
    sei                                         ; 41D7 78
    lda snd_slot_psg_channel,x                  ; 41D8 BD A2 31         | snd_slot_psg_channel: [12] PSG 채널
    sta PSG_CHSEL                               ; 41DB 8D 00 08         | PSG_CHSEL: 음원 채널 선택
    lda $22                                     ; 41DE A5 22
    sta PSG_CHVOL                               ; 41E0 8D 05 08         | PSG_CHVOL: 채널 좌우 음량
    cli                                         ; 41E3 58
    rts                                         ; 41E4 60


; 슬롯 X가 쓰는 PSG 채널의 PSG_CHVOL을 0으로 한다.
snd_channel_mute:
    sei                                         ; 41E5 78
    lda snd_slot_psg_channel,x                  ; 41E6 BD A2 31         | snd_slot_psg_channel: [12] PSG 채널
    sta PSG_CHSEL                               ; 41E9 8D 00 08         | PSG_CHSEL: 음원 채널 선택
    cla                                         ; 41EC 62
    sta PSG_CHVOL                               ; 41ED 8D 05 08         | PSG_CHVOL: 채널 좌우 음량
    cli                                         ; 41F0 58
    rts                                         ; 41F1 60


; $3151에 템포 $3153을 더한다. 자리올림이 없으면 $317C=1(이번 프레임에 음악 틱), 있으면 0. 음악 틱 속도 = 프레임률
; × (256-템포)/256이라 템포 값이 클수록 느리다.
snd_tempo_step:
    stz snd_music_tick                          ; 41F2 9C 7C 31         | snd_music_tick: 1이면 이번 프레임이 음악 틱
    lda snd_tempo                               ; 41F5 AD 53 31         | snd_tempo: 템포
    clc                                         ; 41F8 18
    adc snd_tempo_accum                         ; 41F9 6D 51 31         | snd_tempo_accum: 템포 누산기
    sta snd_tempo_accum                         ; 41FC 8D 51 31
    bcc L_2C_4202                               ; 41FF 90 01            | 올림이 없으면 → L_2C_4202
    rts                                         ; 4201 60

L_2C_4202:
    inc snd_music_tick                          ; 4202 EE 7C 31
    rts                                         ; 4205 60


; 슬롯 X가 계속 재생해도 되는지 본다. 효과음이거나 곡 번호가 $3152(현재 곡)와 같으면 C=1. 다르면 슬롯 상태를
; 5(정지)로 바꾸고 C=0. 새 음악이 옛 음악을 밀어내는 방법이다.
snd_check_song_current:
    lda snd_slot_is_sfx,x                       ; 4206 BD 8A 31         | snd_slot_is_sfx: [12] 1이면 효과음(매 프레임 갱신, 감쇠 없음)
    sec                                         ; 4209 38
    beq L_2C_420D                               ; 420A F0 01
    rts                                         ; 420C 60

L_2C_420D:
    lda snd_slot_sound_id,x                     ; 420D BD 96 31         | snd_slot_sound_id: [12] 소리 번호
    cmp snd_current_song                        ; 4210 CD 52 31         | snd_current_song: 현재 음악 번호
    sec                                         ; 4213 38
    bne L_2C_4217                               ; 4214 D0 01
    rts                                         ; 4216 60

L_2C_4217:
    lda #$05                                    ; 4217 A9 05
    sta snd_slot_state,x                        ; 4219 9D 7E 31         | snd_slot_state: 슬롯 상태[12]
    clc                                         ; 421C 18
    rts                                         ; 421D 60

; 소리 번호 A($20–$3E)의 아래 5비트로 pcm_table에서 포인터를 $6E/$6F에 넣고, PSG 채널 5를 DDA 모드(제어 $FF, 음량
; $FF)로 켠 뒤 타이머 래치 2로 시작한다. 재생 중이면 즉시 덮어쓴다. 범위 검사는 없다(표는 12개).
snd_play_pcm:
    and #$1F                                    ; 421E 29 1F
    asl a                                       ; 4220 0A
    tay                                         ; 4221 A8
    lda pcm_table,y                             ; 4222 B9 55 9F
    sei                                         ; 4225 78
    sta snd_pcm_ptr_lo                          ; 4226 85 6E            | snd_pcm_ptr_lo: 재생 중인 PCM 위치 하위(뱅크 $09–$0A가 $4000–$7FFF에 있을 때의 주소)
    lda pcm_table+1,y                           ; 4228 B9 56 9F
    sta snd_pcm_ptr_hi                          ; 422B 85 6F            | snd_pcm_ptr_hi: 재생 중인 PCM 위치 상위
    lda #$05                                    ; 422D A9 05
    sta PSG_CHSEL                               ; 422F 8D 00 08         | PSG_CHSEL: 음원 채널 선택
    stz PSG_NOISE                               ; 4232 9C 07 08         | PSG_NOISE: 잡음 켜기와 주파수
    lda #$7F                                    ; 4235 A9 7F
    sta PSG_CTRL                                ; 4237 8D 04 08         | PSG_CTRL: 채널 켜기, DDA, 음량
    stz PSG_WAVE                                ; 423A 9C 06 08         | PSG_WAVE: 파형 데이터
    lda #$FF                                    ; 423D A9 FF
    sta PSG_CTRL                                ; 423F 8D 04 08
    sta PSG_CHVOL                               ; 4242 8D 05 08         | PSG_CHVOL: 채널 좌우 음량
    lda #$02                                    ; 4245 A9 02
    sta TIMER_LATCH                             ; 4247 8D 00 0C         | TIMER_LATCH: 타이머 주기
    lda #$01                                    ; 424A A9 01
    sta TIMER_CTRL                              ; 424C 8D 01 0C         | TIMER_CTRL: 타이머 켜기
    cli                                         ; 424F 58
    rts                                         ; 4250 60

; 소리 번호 $3F: 슬롯 하나를 상태 7(음악 페이드아웃)로 만든다. 간격 $31AE와 카운터 $31BA를 32로 둔다.
snd_start_fade:
    jsr snd_slot_alloc                          ; 4251 20 17 40         | 빈 논리 슬롯 큐 $3167(16칸)에서 번호를 꺼내 X로 준다
    bne L_2C_4257                               ; 4254 D0 01
    rts                                         ; 4256 60 [ghidra]

L_2C_4257:
    lda #$07                                    ; 4257 A9 07
    sta snd_slot_state,x                        ; 4259 9D 7E 31         | snd_slot_state: 슬롯 상태[12]
    lda #$20                                    ; 425C A9 20
    sta snd_slot_ptr_lo,x                       ; 425E 9D AE 31         | snd_slot_ptr_lo: [12] 스트림 위치 하위
    sta snd_slot_ptr_hi,x                       ; 4261 9D BA 31         | snd_slot_ptr_hi: [12] 스트림 위치 상위
    rts                                         ; 4264 60


; 일시정지 플래그 $2707이 0이면 주 음량 $FF로 하고 돌아간다. 0이 아니면 주 음량을 0으로 하고 반환 주소를 버려
; snd_vblank 전체를 끝낸다(음악 진행도 멈춤).
snd_pause_check:
    lda game_paused                             ; 4265 AD 07 27         | game_paused: 0이 아니면 일시정지
    beq L_2C_4272                               ; 4268 F0 08            | game_paused = 0이면 → L_2C_4272
    lda #$00                                    ; 426A A9 00
    sta PSG_MAINVOL                             ; 426C 8D 01 08         | PSG_MAINVOL: 전체 음량
    pla                                         ; 426F 68
    pla                                         ; 4270 68
    rts                                         ; 4271 60

L_2C_4272:
    lda #$FF                                    ; 4272 A9 FF
    sta PSG_MAINVOL                             ; 4274 8D 01 08
    rts                                         ; 4277 60


; 매 프레임($E674, game_vblank_logic 안) 호출되는 드라이버 본체. 일시정지 확인, 템포 계산, 슬롯 11→0 갱신 뒤
; 요청을 하나만 꺼내 처리한다.
; 요청: $FF 전부 정지, $40–$FE 번호&$1F 정지, $3F 페이드, $20–$3E PCM, $10–$1F 효과음, $00–$0F 음악.
snd_vblank:
    jsr snd_pause_check                         ; 4278 20 65 42         | 일시정지 플래그 $2707이 0이면 주 음량 $FF로 하고 돌아간다
    jsr snd_tempo_step                          ; 427B 20 F2 41         | $3151에 템포 $3153을 더한다
    lda #$0B                                    ; 427E A9 0B
    sta snd_slot_index                          ; 4280 8D 7B 31         | snd_slot_index: 이번에 갱신하는 슬롯 번호(11→0)
L_2C_4283:
    jsr snd_slot_update                         ; 4283 20 48 43         | 슬롯 번호 $317B를 X로 한 프레임 갱신한다
    dec snd_slot_index                          ; 4286 CE 7B 31
    bpl L_2C_4283                               ; 4289 10 F8
    jsr snd_request_pop                         ; 428B 20 00 40         | 요청 링 $3157(16칸)에서 하나를 꺼낸다
    bne L_2C_4291                               ; 428E D0 01
    rts                                         ; 4290 60

L_2C_4291:
    cmp #$FF                                    ; 4291 C9 FF
    bne L_2C_4298                               ; 4293 D0 03            | A ≠ $FF이면 → L_2C_4298
    jmp snd_stop_all                            ; 4295 4C 1D 43         | → 소리 번호 $FF: 상태가 0이나 5가 아닌 모든 슬롯을 5(정지)로 한다

L_2C_4298:
    cmp #$40                                    ; 4298 C9 40
    bcc L_2C_429F                               ; 429A 90 03            | A < $40이면 → L_2C_429F
    jmp snd_start_stop_song                     ; 429C 4C 31 43 [ghidra] | → 소리 번호 $40–$FE: 아래 5비트를 정지할 번호로 하여 슬롯 하나를 상태 6으로 만든다

L_2C_429F:
    cmp #$3F                                    ; 429F C9 3F
    bne L_2C_42A6                               ; 42A1 D0 03            | A ≠ $3F이면 → L_2C_42A6
    jmp snd_start_fade                          ; 42A3 4C 51 42         | → 소리 번호 $3F: 슬롯 하나를 상태 7(음악 페이드아웃)로 만든다

L_2C_42A6:
    cmp #$20                                    ; 42A6 C9 20
    bcc L_2C_42AD                               ; 42A8 90 03            | A < $20이면 → L_2C_42AD
    jmp snd_play_pcm                            ; 42AA 4C 1E 42         | → 소리 번호 A($20–$3E)의 아래 5비트로 pcm_table에서 포인터를 $6E/$6F에 넣고, PSG 채널…

L_2C_42AD:
    cmp #$10                                    ; 42AD C9 10
    bcc L_2C_42C3                               ; 42AF 90 12            | A < $10이면 → L_2C_42C3
    sta $22                                     ; 42B1 85 22
    and #$0F                                    ; 42B3 29 0F
    asl a                                       ; 42B5 0A
    tay                                         ; 42B6 A8
    lda snd_song_table_sfx,y                    ; 42B7 B9 09 9C
    sta $26                                     ; 42BA 85 26
    lda snd_song_table_sfx+1,y                  ; 42BC B9 0A 9C
    sta $27                                     ; 42BF 85 27
    bra snd_start_streams                       ; 42C1 80 0E            | → 곡 헤더 $26의 스트림 포인터를 $0000이 나올 때까지 읽어 각각 슬롯을 잡는다

L_2C_42C3:
    sta $22                                     ; 42C3 85 22
    asl a                                       ; 42C5 0A
    tay                                         ; 42C6 A8
    lda snd_song_table_music,y                  ; 42C7 B9 45 4E
    sta $26                                     ; 42CA 85 26
    lda snd_song_table_music+1,y                ; 42CC B9 46 4E
    sta $27                                     ; 42CF 85 27
; 곡 헤더 $26의 스트림 포인터를 $0000이 나올 때까지 읽어 각각 슬롯을 잡는다. 첫 바이트가 $Cx면 음악: 현재 곡
; $3152=번호, 상태 1. 아니면 효과음: 상태 8로 두고 끝낸다(스트림 하나만).
snd_start_streams:
    cly                                         ; 42D1 C2
    lda ($26),y                                 ; 42D2 B1 26
    sta $24                                     ; 42D4 85 24
    iny                                         ; 42D6 C8
    lda ($26),y                                 ; 42D7 B1 26
    sta $25                                     ; 42D9 85 25
    ora $24                                     ; 42DB 05 24
    bne L_2C_42E0                               ; 42DD D0 01
    rts                                         ; 42DF 60

L_2C_42E0:
    jsr snd_slot_alloc                          ; 42E0 20 17 40         | 빈 논리 슬롯 큐 $3167(16칸)에서 번호를 꺼내 X로 준다
    bne L_2C_42E6                               ; 42E3 D0 01
    rts                                         ; 42E5 60 [ghidra]

L_2C_42E6:
    stz snd_slot_is_sfx,x                       ; 42E6 9E 8A 31         | snd_slot_is_sfx: [12] 1이면 효과음(매 프레임 갱신, 감쇠 없음)
    lda $22                                     ; 42E9 A5 22
    sta snd_slot_sound_id,x                     ; 42EB 9D 96 31         | snd_slot_sound_id: [12] 소리 번호
    lda $24                                     ; 42EE A5 24
    sta snd_slot_ptr_lo,x                       ; 42F0 9D AE 31         | snd_slot_ptr_lo: [12] 스트림 위치 하위
    lda $25                                     ; 42F3 A5 25
    sta snd_slot_ptr_hi,x                       ; 42F5 9D BA 31         | snd_slot_ptr_hi: [12] 스트림 위치 상위
    lda ($24)                                   ; 42F8 B2 24
    and #$F0                                    ; 42FA 29 F0
    cmp #$C0                                    ; 42FC C9 C0
    bne L_2C_4317                               ; 42FE D0 17            | A ≠ $C0이면 → L_2C_4317
    lda snd_slot_sound_id,x                     ; 4300 BD 96 31
    sta snd_current_song                        ; 4303 8D 52 31         | snd_current_song: 현재 음악 번호
    inc snd_slot_state,x                        ; 4306 FE 7E 31         | snd_slot_state: 슬롯 상태[12]
    lda $26                                     ; 4309 A5 26
    clc                                         ; 430B 18
    adc #$02                                    ; 430C 69 02
    sta $26                                     ; 430E 85 26
    cla                                         ; 4310 62
    adc $27                                     ; 4311 65 27
    sta $27                                     ; 4313 85 27
    bra snd_start_streams                       ; 4315 80 BA            | → 곡 헤더 $26의 스트림 포인터를 $0000이 나올 때까지 읽어 각각 슬롯을 잡는다

L_2C_4317:
    lda #$08                                    ; 4317 A9 08
    sta snd_slot_state,x                        ; 4319 9D 7E 31
    rts                                         ; 431C 60

; 소리 번호 $FF: 상태가 0이나 5가 아닌 모든 슬롯을 5(정지)로 한다. 재생 중인 PCM 타이머는 멈추지 않는다.
snd_stop_all:
    ldx #$0B                                    ; 431D A2 0B
L_2C_431F:
    lda snd_slot_state,x                        ; 431F BD 7E 31         | snd_slot_state: 슬롯 상태[12]
    beq L_2C_432D                               ; 4322 F0 09            | snd_slot_state = 0이면 → L_2C_432D
    cmp #$05                                    ; 4324 C9 05
    beq L_2C_432D                               ; 4326 F0 05            | A = $05이면 → L_2C_432D
    lda #$05                                    ; 4328 A9 05
    sta snd_slot_state,x                        ; 432A 9D 7E 31
L_2C_432D:
    dex                                         ; 432D CA
    bpl L_2C_431F                               ; 432E 10 EF
    rts                                         ; 4330 60

; 소리 번호 $40–$FE: 아래 5비트를 정지할 번호로 하여 슬롯 하나를 상태 6으로 만든다. 요청하는 코드는 찾지 못했다.
snd_start_stop_song:
    and #$1F                                    ; 4331 29 1F [ghidra]
    sta snd_command_byte                        ; 4333 8D 7D 31 [ghidra] | snd_command_byte: 처리 중인 스트림 명령 바이트
    jsr snd_slot_alloc                          ; 4336 20 17 40 [ghidra] | 빈 논리 슬롯 큐 $3167(16칸)에서 번호를 꺼내 X로 준다
    bne L_2C_433C                               ; 4339 D0 01 [ghidra]
    rts                                         ; 433B 60 [ghidra]

L_2C_433C:
    lda #$06                                    ; 433C A9 06 [ghidra]
    sta snd_slot_state,x                        ; 433E 9D 7E 31 [ghidra] | snd_slot_state: 슬롯 상태[12]
    lda snd_command_byte                        ; 4341 AD 7D 31 [ghidra]
    sta snd_slot_sound_id,x                     ; 4344 9D 96 31 [ghidra] | snd_slot_sound_id: [12] 소리 번호
    rts                                         ; 4347 60 [ghidra]


; 슬롯 번호 $317B를 X로 한 프레임 갱신한다. 효과음($318A≠0)은 매 프레임, 그 외는 음악 틱($317C=1)에만
; snd_slot_state_table[$317E&$0F]로 점프.
snd_slot_update:
    ldx snd_slot_index                          ; 4348 AE 7B 31         | snd_slot_index: 이번에 갱신하는 슬롯 번호(11→0)
    lda snd_slot_is_sfx,x                       ; 434B BD 8A 31         | snd_slot_is_sfx: [12] 1이면 효과음(매 프레임 갱신, 감쇠 없음)
    ora snd_music_tick                          ; 434E 0D 7C 31         | snd_music_tick: 1이면 이번 프레임이 음악 틱
    bne L_2C_4354                               ; 4351 D0 01
    rts                                         ; 4353 60

L_2C_4354:
    lda snd_slot_state,x                        ; 4354 BD 7E 31         | snd_slot_state: 슬롯 상태[12]
    and #$0F                                    ; 4357 29 0F
    asl a                                       ; 4359 0A
    tay                                         ; 435A A8
    lda snd_slot_state_table,y                  ; 435B B9 68 43
    sta $26                                     ; 435E 85 26
    lda snd_slot_state_table+1,y                ; 4360 B9 69 43
    sta $27                                     ; 4363 85 27
    jmp (dispatch_vector)                       ; 4365 6C 26 20


; 슬롯 상태 16항목의 점프표. 0 비어 있음, 1 시작, 2 다음 음 읽기, 3 음 울림, 4 릴리스, 5 정지, 6 곡 정지 요청, 7
; 페이드, 8 효과음 대기, 9–15는 5와 같음.
snd_slot_state_table:
    .word snd_slot_s00_idle                     ; [  0] $4388
    .word snd_slot_s01_start                    ; [  1] $4389
    .word snd_slot_s02_next_note                ; [  2] $43E9
    .word snd_slot_s03_note_on                  ; [  3] $4471
    .word snd_slot_s04_released                 ; [  4] $449B
    .word snd_slot_s05_stop                     ; [  5] $44B2
    .word snd_slot_s06_stop_song                ; [  6] $44B8
    .word snd_slot_s07_fade                     ; [  7] $44D9
    .word snd_slot_s08_sfx_pending              ; [  8] $44F4
    .word snd_slot_s05_stop                     ; [  9] $44B2
    .word snd_slot_s05_stop                     ; [ 10] $44B2
    .word snd_slot_s05_stop                     ; [ 11] $44B2
    .word snd_slot_s05_stop                     ; [ 12] $44B2
    .word snd_slot_s05_stop                     ; [ 13] $44B2
    .word snd_slot_s05_stop                     ; [ 14] $44B2
    .word snd_slot_s05_stop                     ; [ 15] $44B2

; 상태 0: 아무것도 안 한다.
snd_slot_s00_idle:
    rts                                         ; 4388 60


; 상태 1: 스트림을 시작한다. 첫 바이트가 $Cx면 둘째 바이트를 PSG 채널로 하고 tempo_volume_table[곡 번호]로
; $3153/$3154를 정한다. 아니면 효과음으로 표시($318A=1)하고 PSG 채널 4를 쓴다. 다음 상태 2.
snd_slot_s01_start:
    stz snd_slot_noise,x                        ; 4389 9E 92 32         | snd_slot_noise: [12] 0이 아니면 잡음 모드
    lda snd_slot_ptr_lo,x                       ; 438C BD AE 31         | snd_slot_ptr_lo: [12] 스트림 위치 하위
    sta $26                                     ; 438F 85 26
    lda snd_slot_ptr_hi,x                       ; 4391 BD BA 31         | snd_slot_ptr_hi: [12] 스트림 위치 상위
    sta $27                                     ; 4394 85 27
    lda ($26)                                   ; 4396 B2 26
    and #$F0                                    ; 4398 29 F0
    cmp #$C0                                    ; 439A C9 C0
    beq L_2C_43B7                               ; 439C F0 19            | A = $C0이면 → L_2C_43B7
    inc snd_slot_is_sfx,x                       ; 439E FE 8A 31         | snd_slot_is_sfx: [12] 1이면 효과음(매 프레임 갱신, 감쇠 없음)
    lda #$04                                    ; 43A1 A9 04
    sta snd_slot_psg_channel,x                  ; 43A3 9D A2 31         | snd_slot_psg_channel: [12] PSG 채널
    lda #$02                                    ; 43A6 A9 02
    sta snd_slot_state,x                        ; 43A8 9D 7E 31         | snd_slot_state: 슬롯 상태[12]
    sei                                         ; 43AB 78
    lda snd_slot_psg_channel,x                  ; 43AC BD A2 31
    sta PSG_CHSEL                               ; 43AF 8D 00 08         | PSG_CHSEL: 음원 채널 선택
    stz PSG_NOISE                               ; 43B2 9C 07 08         | PSG_NOISE: 잡음 켜기와 주파수
    cli                                         ; 43B5 58
    rts                                         ; 43B6 60

L_2C_43B7:
    ldy #$01                                    ; 43B7 A0 01
    lda ($26),y                                 ; 43B9 B1 26
    sta snd_slot_psg_channel,x                  ; 43BB 9D A2 31
    lda $26                                     ; 43BE A5 26
    clc                                         ; 43C0 18
    adc #$02                                    ; 43C1 69 02
    sta $26                                     ; 43C3 85 26
    cla                                         ; 43C5 62
    adc $27                                     ; 43C6 65 27
    sta $27                                     ; 43C8 85 27
    lda $26                                     ; 43CA A5 26
    sta snd_slot_ptr_lo,x                       ; 43CC 9D AE 31
    lda $27                                     ; 43CF A5 27
    sta snd_slot_ptr_hi,x                       ; 43D1 9D BA 31
    inc snd_slot_state,x                        ; 43D4 FE 7E 31
    lda snd_slot_sound_id,x                     ; 43D7 BD 96 31         | snd_slot_sound_id: [12] 소리 번호
    asl a                                       ; 43DA 0A
    tay                                         ; 43DB A8
    lda tempo_volume_table,y                    ; 43DC B9 CD 46
    sta snd_tempo                               ; 43DF 8D 53 31         | snd_tempo: 템포
    lda tempo_volume_table+1,y                  ; 43E2 B9 CE 46
    sta snd_music_attenuation                   ; 43E5 8D 54 31         | snd_music_attenuation: 음악 음량에서 빼는 값(좌우 4비트씩)
    rts                                         ; 43E8 60


; 상태 2: 엔벨로프를 처음부터 시작하도록 지우고 스트림에서 명령을 처리하다가 음표를 만나면 울린 뒤 상태 3으로
; 간다.
snd_slot_s02_next_note:
    jsr snd_check_song_current                  ; 43E9 20 06 42         | 슬롯 X가 계속 재생해도 되는지 본다
    bcs L_2C_43EF                               ; 43EC B0 01            | snd_check_song_current 결과가 C=1이면 → L_2C_43EF
    rts                                         ; 43EE 60 [ghidra]

L_2C_43EF:
    stz snd_slot_env_level,x                    ; 43EF 9E 02 32         | snd_slot_env_level: [12] 엔벨로프 레벨 0–255. PSG에는 1/8로 쓴다
    stz snd_slot_env_stage,x                    ; 43F2 9E 0E 32         | snd_slot_env_stage: [12] 엔벨로프 단계 0 어택, 1 디케이, 2 서스테인, 3 릴리스, 4 끝
; 엔벨로프를 지우지 않고 다음 음을 읽는 입구. 게이트가 길이보다 긴(또는 0인) 음 다음에 쓰여 이음줄 효과를 낸다.
snd_next_note_tied:
    lda snd_slot_ptr_lo,x                       ; 43F5 BD AE 31         | snd_slot_ptr_lo: [12] 스트림 위치 하위
    sta $26                                     ; 43F8 85 26
    lda snd_slot_ptr_hi,x                       ; 43FA BD BA 31         | snd_slot_ptr_hi: [12] 스트림 위치 상위
    sta $27                                     ; 43FD 85 27
; $26의 바이트가 $80 이상이면 $317D에 두고 (값>>4)&7로 명령표를 골라 점프하고, 처리 뒤 다시 여기로 온다. $80
; 미만이면 4바이트 음표로 처리한다($4438).
snd_stream_parse:
    lda ($26)                                   ; 43FF B2 26
    bpl L_2C_4438                               ; 4401 10 35            | $26의 bit7이 0이면 → L_2C_4438
    sta snd_command_byte                        ; 4403 8D 7D 31         | snd_command_byte: 처리 중인 스트림 명령 바이트
    lsr a                                       ; 4406 4A
    lsr a                                       ; 4407 4A
    lsr a                                       ; 4408 4A
    and #$0E                                    ; 4409 29 0E
    tay                                         ; 440B A8
    lda snd_cmd_table,y                         ; 440C B9 19 44
    sta $24                                     ; 440F 85 24
    lda snd_cmd_table+1,y                       ; 4411 B9 1A 44
    sta $25                                     ; 4414 85 25
    jmp (job_vector)                            ; 4416 6C 24 20


; 스트림 명령 $8x–$Fx의 점프표 8항목. $Bx와 $Ex는 2바이트를 건너뛰기만 한다.
snd_cmd_table:
    .word snd_cmd_8x_attenuation                ; [  0] $4534
    .word snd_cmd_9x_noise                      ; [  1] $4514
    .word snd_cmd_ax_repeat                     ; [  2] $454A
    .word snd_cmd_bx_ex_skip                    ; [  3] $4429
    .word snd_cmd_cx_instrument                 ; [  4] $4592
    .word snd_cmd_dx_tempo                      ; [  5] $452B
    .word snd_cmd_bx_ex_skip                    ; [  6] $4429
    .word snd_cmd_fx_extended                   ; [  7] $45AB

; 명령 $Bx/$Ex: 인자 1바이트까지 2바이트를 건너뛴다. 효과 없음.
snd_cmd_bx_ex_skip:
    lda $26                                     ; 4429 A5 26
    clc                                         ; 442B 18
    adc #$02                                    ; 442C 69 02
    sta $26                                     ; 442E 85 26
    cla                                         ; 4430 62
    adc $27                                     ; 4431 65 27
    sta $27                                     ; 4433 85 27
    jmp snd_stream_parse                        ; 4435 4C FF 43         | → $26의 바이트가 $80 이상이면 $317D에 두고 (값>>4)&7로 명령표를 골라 점프하고, 처리…

L_2C_4438:
    sta snd_slot_note,x                         ; 4438 9D C6 31         | snd_slot_note: [12] 음 번호(잡음 모드에서는 아래 5비트가 잡음 주파수)
    ldy #$01                                    ; 443B A0 01
    lda ($26),y                                 ; 443D B1 26
    iny                                         ; 443F C8
    sta snd_slot_length,x                       ; 4440 9D D2 31         | snd_slot_length: [12] 음의 남은 틱
    lda ($26),y                                 ; 4443 B1 26
    iny                                         ; 4445 C8
    sta snd_slot_gate,x                         ; 4446 9D DE 31         | snd_slot_gate: [12] 릴리스까지 남은 틱
    lda ($26),y                                 ; 4449 B1 26
    sta snd_slot_volume,x                       ; 444B 9D EA 31         | snd_slot_volume: [12] 음표의 음량(위 4비트 왼쪽, 아래 4비트 오른쪽)
    jsr snd_write_pitch                         ; 444E 20 00 41         | 슬롯 X의 음 $31C6을 PSG에 쓴다
    jsr snd_write_volume                        ; 4451 20 C1 41         | 슬롯 X의 음량 $31EA(좌우 4비트씩)를 PSG_CHVOL에 쓴다
    jsr snd_envelope_step                       ; 4454 20 3B 41         | 슬롯 X의 엔벨로프를 한 틱 진행한다
    lda $26                                     ; 4457 A5 26
    clc                                         ; 4459 18
    adc #$04                                    ; 445A 69 04
    sta $26                                     ; 445C 85 26
    cla                                         ; 445E 62
    adc $27                                     ; 445F 65 27
    sta $27                                     ; 4461 85 27
    lda $26                                     ; 4463 A5 26
    sta snd_slot_ptr_lo,x                       ; 4465 9D AE 31         | snd_slot_ptr_lo: [12] 스트림 위치 하위
    lda $27                                     ; 4468 A5 27
    sta snd_slot_ptr_hi,x                       ; 446A 9D BA 31         | snd_slot_ptr_hi: [12] 스트림 위치 상위
    inc snd_slot_state,x                        ; 446D FE 7E 31         | snd_slot_state: 슬롯 상태[12]
    rts                                         ; 4470 60


; 상태 3: 길이 $31D2와 게이트 $31DE를 1씩 줄이고 엔벨로프를 진행한다. 길이가 먼저 끝나면 이음으로, 동시에 끝나면
; 새 어택으로 다음 음. 게이트가 먼저 끝나면 릴리스로 바꾸고 상태 4.
snd_slot_s03_note_on:
    jsr snd_check_song_current                  ; 4471 20 06 42         | 슬롯 X가 계속 재생해도 되는지 본다
    bcs L_2C_4477                               ; 4474 B0 01            | snd_check_song_current 결과가 C=1이면 → L_2C_4477
    rts                                         ; 4476 60

L_2C_4477:
    dec snd_slot_length,x                       ; 4477 DE D2 31         | snd_slot_length: [12] 음의 남은 틱
    bne L_2C_448A                               ; 447A D0 0E            | snd_slot_length 감소 결과가 아직 0이 아니면 → L_2C_448A
    dec snd_slot_state,x                        ; 447C DE 7E 31         | snd_slot_state: 슬롯 상태[12]
    dec snd_slot_gate,x                         ; 447F DE DE 31         | snd_slot_gate: [12] 릴리스까지 남은 틱
    bne L_2C_4487                               ; 4482 D0 03            | snd_slot_gate 감소 결과가 아직 0이 아니면 → L_2C_4487
    jmp snd_slot_s02_next_note                  ; 4484 4C E9 43         | → 상태 2: 엔벨로프를 처음부터 시작하도록 지우고 스트림에서 명령을 처리하다가 음표를…

L_2C_4487:
    jmp snd_next_note_tied                      ; 4487 4C F5 43         | → 엔벨로프를 지우지 않고 다음 음을 읽는 입구

L_2C_448A:
    dec snd_slot_gate,x                         ; 448A DE DE 31
    beq L_2C_4492                               ; 448D F0 03            | snd_slot_gate 감소 결과가 0이면 → L_2C_4492
    jmp snd_envelope_step                       ; 448F 4C 3B 41         | → 슬롯 X의 엔벨로프를 한 틱 진행한다

L_2C_4492:
    inc snd_slot_state,x                        ; 4492 FE 7E 31
    jsr snd_envelope_release                    ; 4495 20 BB 41         | 슬롯 X의 엔벨로프 단계를 3(릴리스)으로 바꾼다
    jmp snd_envelope_step                       ; 4498 4C 3B 41         | → 슬롯 X의 엔벨로프를 한 틱 진행한다


; 상태 4: 남은 길이 $31D2 동안 릴리스 엔벨로프를 진행하고 끝나면 다음 음을 읽는다.
snd_slot_s04_released:
    jsr snd_check_song_current                  ; 449B 20 06 42         | 슬롯 X가 계속 재생해도 되는지 본다
    bcs L_2C_44A1                               ; 449E B0 01            | snd_check_song_current 결과가 C=1이면 → L_2C_44A1
    rts                                         ; 44A0 60 [ghidra]

L_2C_44A1:
    dec snd_slot_length,x                       ; 44A1 DE D2 31         | snd_slot_length: [12] 음의 남은 틱
    bne L_2C_44AF                               ; 44A4 D0 09            | snd_slot_length 감소 결과가 아직 0이 아니면 → L_2C_44AF
    dec snd_slot_state,x                        ; 44A6 DE 7E 31         | snd_slot_state: 슬롯 상태[12]
    dec snd_slot_state,x                        ; 44A9 DE 7E 31
    jmp snd_slot_s02_next_note                  ; 44AC 4C E9 43         | → 상태 2: 엔벨로프를 처음부터 시작하도록 지우고 스트림에서 명령을 처리하다가 음표를…

L_2C_44AF:
    jmp snd_envelope_step                       ; 44AF 4C 3B 41         | → 슬롯 X의 엔벨로프를 한 틱 진행한다


; 상태 5(및 9–15): PSG 채널 음량을 0으로 하고 슬롯을 돌려준다.
snd_slot_s05_stop:
    jsr snd_channel_mute                        ; 44B2 20 E5 41         | 슬롯 X가 쓰는 PSG 채널의 PSG_CHVOL을 0으로 한다
    jmp snd_slot_free                           ; 44B5 4C 31 40         | → 슬롯 X를 빈 슬롯 큐 $3167에 되돌리고 snd_slot_state와 snd_slot_is_sfx를 0으로 한다


; 상태 6: 번호 $3196이 같은 재생 중 슬롯(상태 1–4)을 모두 5로 바꾸고 $3156을 1 늘린 뒤 자신을 돌려준다.
snd_slot_s06_stop_song:
    ldy #$0B                                    ; 44B8 A0 0B [ghidra]
L_2C_44BA:
    lda snd_slot_state,y                        ; 44BA B9 7E 31 [ghidra] | snd_slot_state: 슬롯 상태[12]
    beq L_2C_44D0                               ; 44BD F0 11 [ghidra]   | snd_slot_state = 0이면 → L_2C_44D0
    cmp #$05                                    ; 44BF C9 05 [ghidra]
    bcs L_2C_44D0                               ; 44C1 B0 0D [ghidra]   | A >= $05이면 → L_2C_44D0
    lda snd_slot_sound_id,y                     ; 44C3 B9 96 31 [ghidra] | snd_slot_sound_id: [12] 소리 번호
    cmp snd_slot_sound_id,x                     ; 44C6 DD 96 31 [ghidra] | snd_slot_sound_id: [12] 소리 번호
    bne L_2C_44D0                               ; 44C9 D0 05 [ghidra]   | A ≠ snd_slot_sound_id이면 → L_2C_44D0
    lda #$05                                    ; 44CB A9 05 [ghidra]
    sta snd_slot_state,y                        ; 44CD 99 7E 31 [ghidra] | snd_slot_state: 슬롯 상태[12]
L_2C_44D0:
    dey                                         ; 44D0 88 [ghidra]
    bpl L_2C_44BA                               ; 44D1 10 E7 [ghidra]
    inc snd_stop_song_count                     ; 44D3 EE 56 31 [ghidra] | snd_stop_song_count: snd_slot_s06_stop_song이 1 늘릴 뿐 읽는 곳이 없다
    jmp snd_slot_free                           ; 44D6 4C 31 40 [ghidra] | → 슬롯 X를 빈 슬롯 큐 $3167에 되돌리고 snd_slot_state와 snd_slot_is_sfx를 0으로 한다


; 상태 7: 음악 틱 32번마다 전역 감쇠 $3154에 $11을 더하고, 넘치면 슬롯을 돌려준다. 감쇠는 새로 시작하는 음에만
; 반영되며 음악을 멈추지는 않는다.
snd_slot_s07_fade:
    dec snd_slot_ptr_hi,x                       ; 44D9 DE BA 31         | snd_slot_ptr_hi: [12] 스트림 위치 상위
    beq L_2C_44DF                               ; 44DC F0 01            | snd_slot_ptr_hi 감소 결과가 0이면 → L_2C_44DF
    rts                                         ; 44DE 60

L_2C_44DF:
    lda snd_slot_ptr_lo,x                       ; 44DF BD AE 31         | snd_slot_ptr_lo: [12] 스트림 위치 하위
    sta snd_slot_ptr_hi,x                       ; 44E2 9D BA 31
    lda snd_music_attenuation                   ; 44E5 AD 54 31         | snd_music_attenuation: 음악 음량에서 빼는 값(좌우 4비트씩)
    clc                                         ; 44E8 18
    adc #$11                                    ; 44E9 69 11
    bcs L_2C_44F1                               ; 44EB B0 04            | 올림이 있으면 → L_2C_44F1
    sta snd_music_attenuation                   ; 44ED 8D 54 31
    rts                                         ; 44F0 60

L_2C_44F1:
    jmp snd_slot_free                           ; 44F1 4C 31 40         | → 슬롯 X를 빈 슬롯 큐 $3167에 되돌리고 snd_slot_state와 snd_slot_is_sfx를 0으로 한다


; 상태 8: 재생 중인 효과음 슬롯을 찾는다. 없으면 상태 1. 있으면 번호를 비교해 새 번호가 작거나 같을 때만 옛 슬롯을
; 돌려주고 자신이 시작한다. 새 번호가 크면 자신을 버린다(번호가 작을수록 우선).
snd_slot_s08_sfx_pending:
    lda #$01                                    ; 44F4 A9 01
    sta snd_slot_state,x                        ; 44F6 9D 7E 31         | snd_slot_state: 슬롯 상태[12]
    ldy #$0B                                    ; 44F9 A0 0B
L_2C_44FB:
    lda snd_slot_is_sfx,y                       ; 44FB B9 8A 31         | snd_slot_is_sfx: [12] 1이면 효과음(매 프레임 갱신, 감쇠 없음)
    bne L_2C_4504                               ; 44FE D0 04            | snd_slot_is_sfx ≠ 0이면 → L_2C_4504
    dey                                         ; 4500 88
    bpl L_2C_44FB                               ; 4501 10 F8
    rts                                         ; 4503 60

L_2C_4504:
    lda snd_slot_sound_id,y                     ; 4504 B9 96 31         | snd_slot_sound_id: [12] 소리 번호
    cmp snd_slot_sound_id,x                     ; 4507 DD 96 31         | snd_slot_sound_id: [12] 소리 번호
    bcs L_2C_450F                               ; 450A B0 03            | A >= snd_slot_sound_id이면 → L_2C_450F
    jmp snd_slot_free                           ; 450C 4C 31 40         | → 슬롯 X를 빈 슬롯 큐 $3167에 되돌리고 snd_slot_state와 snd_slot_is_sfx를 0으로 한다

L_2C_450F:
    tya                                         ; 450F 98
    tax                                         ; 4510 AA
    jmp snd_slot_free                           ; 4511 4C 31 40         | → 슬롯 X를 빈 슬롯 큐 $3167에 되돌리고 snd_slot_state와 snd_slot_is_sfx를 0으로 한다


; 명령 $9n: $3292=n. 0이 아니면 이후 음을 잡음으로 울리고, 0이면 PSG 잡음을 끈다. 둘째 바이트는 무시.
snd_cmd_9x_noise:
    lda snd_command_byte                        ; 4514 AD 7D 31         | snd_command_byte: 처리 중인 스트림 명령 바이트
    and #$0F                                    ; 4517 29 0F
    sta snd_slot_noise,x                        ; 4519 9D 92 32         | snd_slot_noise: [12] 0이 아니면 잡음 모드
    bne L_2C_453B                               ; 451C D0 1D            | $0F 비트 중 하나라도 1이면 → L_2C_453B
    sei                                         ; 451E 78 [ghidra]
    lda snd_slot_psg_channel,x                  ; 451F BD A2 31 [ghidra] | snd_slot_psg_channel: [12] PSG 채널
    sta PSG_CHSEL                               ; 4522 8D 00 08 [ghidra] | PSG_CHSEL: 음원 채널 선택
    stz PSG_NOISE                               ; 4525 9C 07 08 [ghidra] | PSG_NOISE: 잡음 켜기와 주파수
    cli                                         ; 4528 58 [ghidra]
    bra L_2C_453B                               ; 4529 80 10 [ghidra]


; 명령 $Dx nn: 템포 $3153=nn. 곡 데이터에서 쓰이지 않는다.
snd_cmd_dx_tempo:
    ldy #$01                                    ; 452B A0 01 [ghidra]
    lda ($26),y                                 ; 452D B1 26 [ghidra]
    sta snd_tempo                               ; 452F 8D 53 31 [ghidra] | snd_tempo: 템포
    bra L_2C_453B                               ; 4532 80 07 [ghidra]


; 명령 $8x nn: 음악 감쇠 $3154=nn. 곡 데이터에서 쓰이지 않는다.
; $453B는 2바이트 전진 뒤 snd_stream_parse로 가는 공용 끝부분.
snd_cmd_8x_attenuation:
    ldy #$01                                    ; 4534 A0 01 [ghidra]
    lda ($26),y                                 ; 4536 B1 26 [ghidra]
    sta snd_music_attenuation                   ; 4538 8D 54 31 [ghidra] | snd_music_attenuation: 음악 음량에서 빼는 값(좌우 4비트씩)
L_2C_453B:
    lda $26                                     ; 453B A5 26
    clc                                         ; 453D 18
    adc #$02                                    ; 453E 69 02
    sta $26                                     ; 4540 85 26
    cla                                         ; 4542 62
    adc $27                                     ; 4543 65 27
    sta $27                                     ; 4545 85 27
    jmp snd_stream_parse                        ; 4547 4C FF 43         | → $26의 바이트가 $80 이상이면 $317D에 두고 (값>>4)&7로 명령표를 골라 점프하고, 처리…


; 명령 $A0–$A7 nn: 반복 횟수 $3256=nn, 되돌아갈 위치를 다음 명령으로 기억한다. $A8–$AF: 횟수를 줄이고 0이 아니면
; 그 위치로 돌아간다. 전체 재생 횟수가 nn이며 중첩은 안 된다.
snd_cmd_ax_repeat:
    lda snd_command_byte                        ; 454A AD 7D 31         | snd_command_byte: 처리 중인 스트림 명령 바이트
    and #$08                                    ; 454D 29 08
    bne L_2C_4571                               ; 454F D0 20            | 비트가 켜져 있으면 → L_2C_4571
    ldy #$01                                    ; 4551 A0 01
    lda ($26),y                                 ; 4553 B1 26
    sta snd_slot_repeat_count,x                 ; 4555 9D 56 32         | snd_slot_repeat_count: [12] $Ax 반복의 남은 횟수
    lda $26                                     ; 4558 A5 26
    clc                                         ; 455A 18
    adc #$02                                    ; 455B 69 02
    sta $26                                     ; 455D 85 26
    cla                                         ; 455F 62
    adc $27                                     ; 4560 65 27
    sta $27                                     ; 4562 85 27
    lda $26                                     ; 4564 A5 26
    sta snd_slot_repeat_ptr_lo,x                ; 4566 9D 62 32         | snd_slot_repeat_ptr_lo: [12] $Ax 반복 시작 위치 하위
    lda $27                                     ; 4569 A5 27
    sta snd_slot_repeat_ptr_hi,x                ; 456B 9D 6E 32         | snd_slot_repeat_ptr_hi: [12] $Ax 반복 시작 위치 상위
    jmp snd_stream_parse                        ; 456E 4C FF 43         | → $26의 바이트가 $80 이상이면 $317D에 두고 (값>>4)&7로 명령표를 골라 점프하고, 처리…

L_2C_4571:
    dec snd_slot_repeat_count,x                 ; 4571 DE 56 32
    beq L_2C_4583                               ; 4574 F0 0D            | snd_slot_repeat_count 감소 결과가 0이면 → L_2C_4583
    lda snd_slot_repeat_ptr_lo,x                ; 4576 BD 62 32
    sta $26                                     ; 4579 85 26
    lda snd_slot_repeat_ptr_hi,x                ; 457B BD 6E 32
    sta $27                                     ; 457E 85 27
    jmp snd_stream_parse                        ; 4580 4C FF 43         | → $26의 바이트가 $80 이상이면 $317D에 두고 (값>>4)&7로 명령표를 골라 점프하고, 처리…

L_2C_4583:
    lda $26                                     ; 4583 A5 26
    clc                                         ; 4585 18
    adc #$02                                    ; 4586 69 02
    sta $26                                     ; 4588 85 26
    cla                                         ; 458A 62
    adc $27                                     ; 458B 65 27
    sta $27                                     ; 458D 85 27
    jmp snd_stream_parse                        ; 458F 4C FF 43         | → $26의 바이트가 $80 이상이면 $317D에 두고 (값>>4)&7로 명령표를 골라 점프하고, 처리…


; 명령 $Cx nn: 악기 번호 $31F6=nn, 파형과 엔벨로프를 바로 읽어 들인다.
snd_cmd_cx_instrument:
    ldy #$01                                    ; 4592 A0 01
    lda ($26),y                                 ; 4594 B1 26
    sta snd_slot_instrument,x                   ; 4596 9D F6 31         | snd_slot_instrument: [12] 악기(=파형) 번호
    jsr snd_load_instrument                     ; 4599 20 76 40         | 슬롯 X의 악기 번호($31F6)로 PSG 채널에 파형 32바이트(wave_table + (번호&$3F)*32)를…
    lda $26                                     ; 459C A5 26
    clc                                         ; 459E 18
    adc #$02                                    ; 459F 69 02
    sta $26                                     ; 45A1 85 26
    cla                                         ; 45A3 62
    adc $27                                     ; 45A4 65 27
    sta $27                                     ; 45A6 85 27
    jmp snd_stream_parse                        ; 45A8 4C FF 43         | → $26의 바이트가 $80 이상이면 $317D에 두고 (값>>4)&7로 명령표를 골라 점프하고, 처리…


; 명령 $Fx: 아래 3비트로 sound_ext_table을 골라 점프.
snd_cmd_fx_extended:
    lda snd_command_byte                        ; 45AB AD 7D 31         | snd_command_byte: 처리 중인 스트림 명령 바이트
    asl a                                       ; 45AE 0A
    and #$0E                                    ; 45AF 29 0E
    tay                                         ; 45B1 A8
    lda snd_cmd_ext_table,y                     ; 45B2 B9 BF 45
    sta $24                                     ; 45B5 85 24
    lda snd_cmd_ext_table+1,y                   ; 45B7 B9 C0 45
    sta $25                                     ; 45BA 85 25
    jmp (job_vector)                            ; 45BC 6C 24 20


; 확장 명령 8항목: 0–4 2바이트 건너뛰기, 5 재시작 위치 지정, 6 재시작 위치로, 7 끝.
snd_cmd_ext_table:
    .word snd_cmd_ext_skip                      ; [  0] $45CF
    .word snd_cmd_ext_skip                      ; [  1] $45CF
    .word snd_cmd_ext_skip                      ; [  2] $45CF
    .word snd_cmd_ext_skip                      ; [  3] $45CF
    .word snd_cmd_ext_skip                      ; [  4] $45CF
    .word snd_cmd_fd_set_restart                ; [  5] $45E7
    .word snd_cmd_fe_restart                    ; [  6] $4600
    .word snd_cmd_ff_end                        ; [  7] $45DE

; 확장 명령 0–4($F0–$F4, $F8–$FC): 2바이트를 건너뛴다. 곡 데이터에 이 명령이 없어 실행된 적 없지만 유효한 코드다.
snd_cmd_ext_skip:
    lda $26                                     ; 45CF A5 26 [orphan]
    clc                                         ; 45D1 18 [orphan]
    adc #$02                                    ; 45D2 69 02 [orphan]
    sta $26                                     ; 45D4 85 26 [orphan]
    cla                                         ; 45D6 62 [orphan]
    adc $27                                     ; 45D7 65 27 [orphan]
    sta $27                                     ; 45D9 85 27 [orphan]
    jmp snd_stream_parse                        ; 45DB 4C FF 43 [orphan] | → $26의 바이트가 $80 이상이면 $317D에 두고 (값>>4)&7로 명령표를 골라 점프하고, 처리…


; $F7/$FF: 채널을 음소거하고 상태 5로 한다. 1바이트 명령.
snd_cmd_ff_end:
    jsr snd_channel_mute                        ; 45DE 20 E5 41         | 슬롯 X가 쓰는 PSG 채널의 PSG_CHVOL을 0으로 한다
    lda #$05                                    ; 45E1 A9 05
    sta snd_slot_state,x                        ; 45E3 9D 7E 31         | snd_slot_state: 슬롯 상태[12]
    rts                                         ; 45E6 60


; $F5/$FD: 다음 명령의 위치를 $327A/$3286에 기억한다. 인자 1바이트는 무시(2바이트 명령).
snd_cmd_fd_set_restart:
    lda $26                                     ; 45E7 A5 26
    clc                                         ; 45E9 18
    adc #$02                                    ; 45EA 69 02
    sta $26                                     ; 45EC 85 26
    cla                                         ; 45EE 62
    adc $27                                     ; 45EF 65 27
    sta $27                                     ; 45F1 85 27
    lda $26                                     ; 45F3 A5 26
    sta snd_slot_restart_ptr_lo,x               ; 45F5 9D 7A 32         | snd_slot_restart_ptr_lo: [12] $FD가 기억한 위치 하위
    lda $27                                     ; 45F8 A5 27
    sta snd_slot_restart_ptr_hi,x               ; 45FA 9D 86 32         | snd_slot_restart_ptr_hi: [12] $FD가 기억한 위치 상위
    jmp snd_stream_parse                        ; 45FD 4C FF 43         | → $26의 바이트가 $80 이상이면 $317D에 두고 (값>>4)&7로 명령표를 골라 점프하고, 처리…


; $F6/$FE: $327A/$3286의 위치로 돌아간다. 1바이트 명령. 곡 전체 반복에 쓴다.
snd_cmd_fe_restart:
    lda snd_slot_restart_ptr_lo,x               ; 4600 BD 7A 32         | snd_slot_restart_ptr_lo: [12] $FD가 기억한 위치 하위
    sta $26                                     ; 4603 85 26
    lda snd_slot_restart_ptr_hi,x               ; 4605 BD 86 32         | snd_slot_restart_ptr_hi: [12] $FD가 기억한 위치 상위
    sta $27                                     ; 4608 85 27
    jmp snd_stream_parse                        ; 460A 4C FF 43         | → $26의 바이트가 $80 이상이면 $317D에 두고 (값>>4)&7로 명령표를 골라 점프하고, 처리…

; PSG 주기값 96개(8옥타브×12음). 음 번호 11이 첫 항목 $0D5D(약 32.7 Hz)이고 12마다 한 옥타브 오른다.
period_table:
    .word $0D5D,$0C9D,$0BE7,$0B3D,$0A9B,$0A03,$0973,$08EB,$086A,$07F2,$0780,$0714
    .word $06AF,$064F,$05F4,$059E,$054E,$0502,$04B9,$0476,$0435,$03F9,$03C0,$038A
    .word $0357,$0327,$02FA,$02CF,$02A7,$0281,$025D,$023B,$021B,$01FC,$01E0,$01C5
    .word $01AC,$0193,$017D,$0168,$0153,$0140,$012E,$011D,$010D,$00FE,$00F0,$00E3
    .word $00D6,$00CA,$00BE,$00B4,$00AA,$00A0,$0097,$008F,$0087,$007F,$0078,$0071
    .word $006B,$0065,$005F,$005A,$0055,$0050,$004B,$0046,$0043,$0040,$003C,$0039
    .word $0035,$0032,$0030,$002D,$002A,$0028,$0026,$0024,$0022,$0020,$001E,$001C
    .word $001B,$001A,$0019,$0018,$0017,$0017,$0016,$0015,$0015,$0014,$0014,$0013
; 음악 0–15마다 2바이트: 템포 $3153, 음량 감쇠 $3154($22 또는 $11). 기존 주석의 volume scale은 배율이 아니라 빼는
; 값이다.
tempo_volume_table:
    .byte $18,$22                           ; 곡 0: 템포, 감쇠
    .byte $5F,$22                           ; 곡 1: 템포, 감쇠
    .byte $40,$22                           ; 곡 2: 템포, 감쇠
    .byte $40,$22                           ; 곡 3: 템포, 감쇠
    .byte $40,$11                           ; 곡 4: 템포, 감쇠
    .byte $58,$22                           ; 곡 5: 템포, 감쇠
    .byte $20,$11                           ; 곡 6: 템포, 감쇠
    .byte $28,$22                           ; 곡 7: 템포, 감쇠
    .byte $30,$11                           ; 곡 8: 템포, 감쇠
    .byte $60,$11                           ; 곡 9: 템포, 감쇠
    .byte $40,$22                           ; 곡 10: 템포, 감쇠
    .byte $5F,$11                           ; 곡 11: 템포, 감쇠
    .byte $40,$11                           ; 곡 12: 템포, 감쇠
    .byte $24,$11                           ; 곡 13: 템포, 감쇠
    .byte $24,$11                           ; 곡 14: 템포, 감쇠
    .byte $00,$22                           ; 곡 15: 템포, 감쇠

; 표본 32개짜리 파형, 표본마다 5비트
; 32샘플 5비트 파형 47개. 악기 번호와 같은 번호를 쓴다.
wave_table:
    .byte $1F,$0C,$1E,$0B,$1D,$0A,$1B,$08,$19,$07,$18,$07,$18,$07,$18,$0B,$15,$0E,$13,$0C,$14,$08,$16,$05,$17,$00,$19,$01,$1A,$04,$1C,$06; 파형 0
    .byte $05,$1B,$05,$1B,$05,$1B,$05,$1B,$05,$1B,$10,$14,$19,$1E,$16,$0D,$1F,$1F,$1F,$1E,$12,$0C,$18,$0C,$13,$1C,$1F,$1E,$1D,$1B,$11,$0A; 파형 1
    .byte $10,$17,$10,$03,$10,$1D,$07,$1D,$06,$1C,$06,$1C,$05,$1B,$05,$0B,$10,$14,$1D,$13,$0D,$05,$02,$10,$1B,$06,$1B,$07,$1C,$07,$1D,$08; 파형 2
    .byte $10,$0C,$01,$07,$10,$16,$1F,$1D,$16,$09,$10,$12,$0E,$1A,$1E,$0F,$19,$10,$11,$10,$12,$10,$1F,$18,$10,$0C,$14,$03,$16,$03,$13,$10; 파형 3
    .byte $06,$1C,$04,$19,$01,$15,$00,$1C,$18,$1B,$19,$1B,$17,$1D,$13,$0C,$05,$14,$1D,$17,$1B,$13,$15,$11,$13,$11,$0C,$10,$19,$1C,$1A,$18; 파형 4
    .byte $10,$15,$1A,$1E,$1C,$1A,$19,$1A,$1C,$1D,$1E,$1A,$15,$13,$11,$0C,$05,$0C,$11,$13,$14,$13,$10,$0C,$07,$0B,$10,$14,$1A,$1E,$16,$10; 파형 5
    .byte $12,$1C,$10,$19,$1F,$1D,$13,$12,$00,$11,$02,$10,$03,$0F,$03,$0E,$03,$0E,$0D,$0A,$09,$1C,$10,$1C,$10,$1C,$11,$1D,$12,$1E,$13,$1E; 파형 6
    .byte $10,$1D,$1F,$1D,$17,$10,$17,$1E,$1F,$1F,$1E,$19,$15,$11,$09,$10,$1D,$10,$0C,$03,$01,$00,$00,$1A,$1B,$1A,$03,$01,$00,$02,$0D,$1A; 파형 7
    .byte $09,$1C,$1D,$1E,$0C,$1E,$0D,$1F,$0D,$0E,$0F,$0E,$1F,$1E,$1E,$1E,$0C,$1D,$0B,$1B,$09,$1A,$07,$16,$03,$11,$00,$11,$03,$17,$07,$1A; 파형 8
    .byte $1D,$1B,$17,$10,$07,$0E,$12,$15,$1D,$1B,$1A,$18,$16,$10,$17,$18,$19,$19,$1A,$07,$1B,$1C,$1C,$1C,$1D,$1D,$1D,$1D,$1C,$1C,$1B,$1B; 파형 9
    .byte $1F,$1E,$06,$03,$01,$00,$00,$01,$03,$06,$1F,$1E,$06,$03,$01,$00,$00,$01,$02,$06,$1E,$1F,$1E,$06,$02,$01,$00,$00,$01,$06,$1E,$1F; 파형 10
    .byte $10,$12,$17,$1F,$19,$10,$02,$10,$0A,$10,$18,$16,$14,$12,$10,$0F,$0D,$0B,$09,$07,$05,$04,$03,$02,$01,$0B,$10,$12,$13,$16,$17,$19; 파형 11
    .byte $1B,$04,$1B,$04,$1B,$04,$1B,$04,$1B,$04,$12,$1A,$1E,$0B,$16,$1E,$1F,$1F,$1E,$1D,$15,$0C,$19,$0C,$15,$1B,$1F,$1F,$1E,$1D,$17,$0D; 파형 12
    .byte $10,$15,$1B,$14,$16,$0F,$0C,$0C,$16,$13,$14,$0E,$11,$09,$0D,$06,$0A,$04,$11,$17,$1B,$19,$16,$13,$1A,$1E,$1F,$15,$18,$15,$11,$14; 파형 13
    .byte $11,$14,$15,$15,$15,$16,$16,$15,$14,$14,$10,$09,$14,$09,$14,$09,$14,$08,$14,$09,$14,$09,$14,$09,$15,$08,$16,$08,$15,$09,$14,$09; 파형 14
    .byte $19,$10,$08,$07,$08,$19,$14,$10,$0C,$07,$1A,$10,$07,$10,$1A,$10,$07,$18,$1A,$1B,$1B,$1A,$18,$07,$1A,$10,$07,$10,$1A,$10,$07,$10; 파형 15
    .byte $12,$15,$18,$1B,$1C,$1B,$19,$19,$1B,$1D,$1C,$1B,$19,$17,$14,$11,$0E,$0B,$09,$07,$06,$04,$04,$06,$07,$06,$07,$04,$05,$08,$0B,$10; 파형 16
    .byte $10,$15,$12,$10,$0E,$0A,$0B,$12,$18,$1F,$18,$10,$09,$00,$04,$0E,$17,$1B,$17,$12,$0F,$13,$17,$15,$12,$0D,$05,$02,$00,$01,$04,$0C; 파형 17
    .byte $10,$1D,$1D,$1B,$10,$03,$1B,$1E,$10,$1D,$12,$1C,$0A,$16,$03,$1D,$1D,$1B,$0A,$17,$09,$17,$04,$02,$02,$07,$1C,$03,$1C,$03,$1C,$03; 파형 18
    .byte $1F,$0C,$06,$1F,$01,$1A,$00,$1A,$00,$1F,$01,$1F,$03,$1F,$05,$1A,$06,$19,$06,$19,$06,$19,$02,$19,$00,$1D,$00,$1F,$07,$1F,$01,$1F; 파형 19
    .byte $10,$0E,$07,$15,$09,$1E,$10,$02,$10,$1B,$1D,$10,$02,$00,$00,$02,$10,$1E,$18,$1E,$14,$10,$09,$02,$00,$05,$10,$19,$1D,$1A,$14,$09; 파형 20
    .byte $10,$1B,$19,$1E,$1B,$1E,$1A,$0F,$07,$03,$04,$00,$04,$01,$08,$10,$1B,$18,$1F,$1B,$1D,$19,$10,$04,$01,$06,$05,$01,$04,$08,$0C,$10; 파형 21
    .byte $06,$1D,$06,$1D,$05,$1C,$05,$1C,$05,$1B,$05,$1B,$06,$1C,$06,$1C,$06,$1D,$06,$1D,$05,$1D,$05,$1D,$13,$06,$00,$06,$0C,$13,$18,$1D; 파형 22
    .byte $0F,$0B,$07,$03,$08,$05,$01,$00,$03,$07,$01,$09,$0C,$06,$08,$0C,$19,$16,$13,$19,$1F,$19,$1C,$1F,$1B,$15,$19,$1B,$19,$17,$15,$10; 파형 23
    .byte $15,$10,$18,$10,$19,$14,$0E,$08,$0D,$08,$1D,$18,$1D,$10,$15,$10,$1D,$04,$1C,$03,$1B,$02,$1B,$03,$1C,$03,$1D,$04,$1D,$05,$1E,$05; 파형 24
    .byte $1A,$0C,$18,$0D,$1B,$10,$16,$11,$18,$0C,$1B,$0F,$1B,$0E,$17,$0B,$11,$0E,$18,$10,$1B,$12,$1B,$11,$19,$10,$13,$1B,$0F,$1C,$11,$16; 파형 25
    .byte $10,$0D,$08,$01,$1C,$05,$10,$1C,$10,$03,$12,$13,$12,$0C,$0A,$0C,$13,$1F,$10,$07,$10,$1C,$06,$1A,$05,$1A,$18,$16,$18,$1A,$15,$10; 파형 26
    .byte $10,$1C,$05,$02,$18,$0E,$02,$18,$01,$17,$01,$06,$10,$13,$17,$18,$16,$06,$1E,$06,$1D,$05,$1B,$04,$19,$04,$18,$04,$17,$04,$16,$03; 파형 27
    .byte $10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10; 파형 28
    .byte $10,$19,$1F,$14,$05,$00,$0F,$1B,$12,$10,$0B,$02,$00,$00,$02,$0D,$16,$17,$15,$10,$07,$01,$00,$01,$10,$1B,$1E,$1F,$1E,$1B,$10,$09; 파형 29
    .byte $10,$0B,$07,$04,$02,$01,$00,$00,$00,$00,$01,$02,$04,$06,$08,$0A,$0E,$13,$17,$1C,$1E,$1F,$1F,$1F,$1F,$1F,$1E,$1D,$1B,$19,$14,$10; 파형 30
    .byte $03,$1C,$02,$1D,$02,$1D,$03,$1C,$18,$15,$1C,$03,$1D,$02,$1D,$02,$1D,$03,$1C,$06,$07,$1C,$03,$1D,$02,$1D,$02,$1D,$03,$1C,$19,$15; 파형 31
    .byte $1C,$03,$1D,$02,$1D,$02,$1D,$02,$1C,$03,$1D,$1E,$1F,$1F,$1E,$1D,$10,$03,$00,$03,$10,$1C,$04,$1B,$03,$1B,$04,$1A,$03,$01,$03,$10; 파형 32
    .byte $10,$0A,$1B,$02,$1E,$00,$1F,$01,$1D,$04,$17,$10,$13,$10,$13,$1C,$1E,$02,$01,$12,$13,$06,$05,$1E,$1F,$12,$1F,$19,$1F,$02,$15,$10; 파형 33
    .byte $14,$09,$16,$02,$1E,$00,$1C,$10,$1C,$1B,$10,$04,$05,$1A,$19,$10,$0A,$0D,$04,$1D,$10,$07,$10,$1D,$10,$08,$1E,$10,$1E,$10,$09,$10; 파형 34
    .byte $09,$1C,$08,$1B,$0C,$1B,$07,$1B,$0C,$1B,$08,$1C,$09,$18,$0A,$1E,$0A,$18,$09,$1C,$07,$1A,$06,$1A,$0B,$1A,$07,$1C,$0D,$1D,$0A,$1E; 파형 35
    .byte $1A,$0A,$1B,$0D,$1B,$0F,$1C,$0F,$1C,$0E,$1C,$0B,$1B,$0B,$1A,$09,$19,$01,$06,$14,$06,$14,$06,$16,$07,$17,$09,$18,$0B,$1A,$0D,$1B; 파형 36
    .byte $0F,$0A,$05,$06,$04,$06,$04,$07,$0B,$0F,$14,$17,$1A,$1C,$1A,$1E,$1C,$1F,$1D,$1F,$1D,$1F,$1D,$1E,$1A,$1C,$1B,$19,$17,$16,$14,$12; 파형 37
    .byte $10,$02,$10,$1D,$10,$01,$10,$1D,$10,$01,$10,$1D,$18,$10,$0A,$00,$01,$02,$10,$1D,$10,$04,$10,$1B,$10,$05,$10,$1A,$19,$18,$11,$10; 파형 38
    .byte $06,$1C,$0E,$1D,$08,$1D,$0E,$1C,$06,$14,$05,$1A,$05,$15,$06,$1C,$08,$1E,$09,$1D,$0E,$1C,$05,$1A,$04,$14,$04,$19,$05,$15,$07,$1D; 파형 39
    .byte $11,$15,$16,$19,$11,$15,$14,$0C,$08,$06,$03,$09,$07,$09,$0C,$14,$15,$18,$16,$14,$12,$0F,$09,$07,$06,$03,$0A,$07,$08,$0B,$0F,$10; 파형 40
    .byte $11,$17,$1F,$06,$02,$18,$1D,$1F,$18,$10,$07,$05,$11,$1D,$1A,$18,$15,$11,$0F,$11,$08,$01,$00,$01,$08,$0F,$13,$18,$13,$1C,$0B,$10; 파형 41
    .byte $07,$0A,$07,$10,$15,$13,$16,$10,$09,$07,$0B,$09,$10,$16,$1C,$1E,$1B,$1F,$1E,$1C,$10,$06,$01,$00,$04,$01,$06,$10,$1C,$18,$1C,$10; 파형 42
    .byte $0F,$19,$10,$06,$10,$1A,$11,$06,$0C,$18,$1B,$1B,$18,$10,$0A,$06,$1B,$10,$1A,$05,$1A,$17,$19,$13,$09,$04,$03,$04,$19,$1A,$12,$0A; 파형 43
    .byte $13,$0E,$09,$03,$09,$0D,$10,$14,$17,$1A,$18,$16,$14,$12,$10,$0F,$0D,$0B,$0A,$08,$06,$04,$07,$0A,$10,$13,$17,$1C,$19,$15,$13,$10; 파형 44
    .byte $10,$0D,$09,$06,$10,$16,$14,$12,$10,$0E,$0C,$0A,$08,$0C,$10,$15,$10,$0A,$10,$15,$12,$0F,$0C,$0A,$0C,$0E,$10,$12,$14,$16,$13,$10; 파형 45
    .byte $12,$15,$18,$1A,$1B,$1D,$1D,$1B,$1B,$1B,$1C,$1D,$1C,$1B,$18,$16,$13,$0E,$0A,$07,$04,$02,$04,$05,$05,$04,$03,$02,$04,$07,$0C,$10; 파형 46
; 악기 47개, 8바이트씩: 어택, 디케이, 서스테인 레벨, 서스테인 감쇠, 릴리스, 나머지 3바이트는 읽지 않고 모두 0.
instrument_table:
    .byte $FF,$04,$40,$20,$F8,$00,$00,$00   ; 악기 0: 엔벨로프(어택, 디케이, 서스테인, 감쇠, 릴리스)
    .byte $FF,$02,$00,$02,$00,$00,$00,$00   ; 악기 1: 엔벨로프(어택, 디케이, 서스테인, 감쇠, 릴리스)
    .byte $E0,$40,$50,$02,$00,$00,$00,$00   ; 악기 2: 엔벨로프(어택, 디케이, 서스테인, 감쇠, 릴리스)
    .byte $FF,$00,$80,$00,$F8,$00,$00,$00   ; 악기 3: 엔벨로프(어택, 디케이, 서스테인, 감쇠, 릴리스)
    .byte $FF,$02,$20,$12,$10,$00,$00,$00   ; 악기 4: 엔벨로프(어택, 디케이, 서스테인, 감쇠, 릴리스)
    .byte $40,$00,$80,$02,$00,$00,$00,$00   ; 악기 5: 엔벨로프(어택, 디케이, 서스테인, 감쇠, 릴리스)
    .byte $FF,$02,$80,$01,$00,$00,$00,$00   ; 악기 6: 엔벨로프(어택, 디케이, 서스테인, 감쇠, 릴리스)
    .byte $FF,$01,$80,$01,$01,$00,$00,$00   ; 악기 7: 엔벨로프(어택, 디케이, 서스테인, 감쇠, 릴리스)
    .byte $80,$02,$00,$04,$01,$00,$00,$00   ; 악기 8: 엔벨로프(어택, 디케이, 서스테인, 감쇠, 릴리스)
    .byte $FF,$40,$40,$04,$80,$00,$00,$00   ; 악기 9: 엔벨로프(어택, 디케이, 서스테인, 감쇠, 릴리스)
    .byte $F8,$02,$80,$02,$00,$00,$00,$00   ; 악기 10: 엔벨로프(어택, 디케이, 서스테인, 감쇠, 릴리스)
    .byte $80,$08,$80,$02,$FF,$00,$00,$00   ; 악기 11: 엔벨로프(어택, 디케이, 서스테인, 감쇠, 릴리스)
    .byte $FF,$02,$80,$01,$F8,$00,$00,$00   ; 악기 12: 엔벨로프(어택, 디케이, 서스테인, 감쇠, 릴리스)
    .byte $E0,$08,$80,$04,$01,$00,$00,$00   ; 악기 13: 엔벨로프(어택, 디케이, 서스테인, 감쇠, 릴리스)
    .byte $FF,$08,$40,$F8,$F8,$00,$00,$00   ; 악기 14: 엔벨로프(어택, 디케이, 서스테인, 감쇠, 릴리스)
    .byte $C0,$08,$80,$04,$02,$00,$00,$00   ; 악기 15: 엔벨로프(어택, 디케이, 서스테인, 감쇠, 릴리스)
    .byte $FF,$00,$E0,$00,$04,$00,$00,$00   ; 악기 16: 엔벨로프(어택, 디케이, 서스테인, 감쇠, 릴리스)
    .byte $C0,$00,$00,$08,$01,$00,$00,$00   ; 악기 17: 엔벨로프(어택, 디케이, 서스테인, 감쇠, 릴리스)
    .byte $C0,$01,$80,$02,$00,$00,$00,$00   ; 악기 18: 엔벨로프(어택, 디케이, 서스테인, 감쇠, 릴리스)
    .byte $FF,$00,$00,$08,$04,$00,$00,$00   ; 악기 19: 엔벨로프(어택, 디케이, 서스테인, 감쇠, 릴리스)
    .byte $80,$01,$00,$02,$01,$00,$00,$00   ; 악기 20: 엔벨로프(어택, 디케이, 서스테인, 감쇠, 릴리스)
    .byte $80,$02,$10,$02,$02,$00,$00,$00   ; 악기 21: 엔벨로프(어택, 디케이, 서스테인, 감쇠, 릴리스)
    .byte $FF,$08,$80,$02,$02,$00,$00,$00   ; 악기 22: 엔벨로프(어택, 디케이, 서스테인, 감쇠, 릴리스)
    .byte $FF,$08,$00,$04,$F8,$00,$00,$00   ; 악기 23: 엔벨로프(어택, 디케이, 서스테인, 감쇠, 릴리스)
    .byte $FF,$01,$00,$02,$00,$00,$00,$00   ; 악기 24: 엔벨로프(어택, 디케이, 서스테인, 감쇠, 릴리스)
    .byte $FF,$01,$00,$04,$00,$00,$00,$00   ; 악기 25: 엔벨로프(어택, 디케이, 서스테인, 감쇠, 릴리스)
    .byte $E0,$01,$00,$01,$01,$00,$00,$00   ; 악기 26: 엔벨로프(어택, 디케이, 서스테인, 감쇠, 릴리스)
    .byte $C0,$01,$00,$F8,$F8,$00,$00,$00   ; 악기 27: 엔벨로프(어택, 디케이, 서스테인, 감쇠, 릴리스)
    .byte $FF,$02,$80,$01,$F8,$00,$00,$00   ; 악기 28: 엔벨로프(어택, 디케이, 서스테인, 감쇠, 릴리스)
    .byte $FF,$08,$80,$02,$F8,$00,$00,$00   ; 악기 29: 엔벨로프(어택, 디케이, 서스테인, 감쇠, 릴리스)
    .byte $FF,$00,$00,$80,$80,$00,$00,$00   ; 악기 30: 엔벨로프(어택, 디케이, 서스테인, 감쇠, 릴리스)
    .byte $FF,$08,$C0,$02,$F8,$00,$00,$00   ; 악기 31: 엔벨로프(어택, 디케이, 서스테인, 감쇠, 릴리스)
    .byte $FF,$08,$00,$02,$F0,$00,$00,$00   ; 악기 32: 엔벨로프(어택, 디케이, 서스테인, 감쇠, 릴리스)
    .byte $FF,$01,$00,$02,$F8,$00,$00,$00   ; 악기 33: 엔벨로프(어택, 디케이, 서스테인, 감쇠, 릴리스)
    .byte $FF,$02,$00,$08,$F8,$00,$00,$00   ; 악기 34: 엔벨로프(어택, 디케이, 서스테인, 감쇠, 릴리스)
    .byte $E0,$02,$00,$02,$00,$00,$00,$00   ; 악기 35: 엔벨로프(어택, 디케이, 서스테인, 감쇠, 릴리스)
    .byte $F0,$01,$00,$02,$00,$00,$00,$00   ; 악기 36: 엔벨로프(어택, 디케이, 서스테인, 감쇠, 릴리스)
    .byte $FF,$02,$40,$02,$02,$00,$00,$00   ; 악기 37: 엔벨로프(어택, 디케이, 서스테인, 감쇠, 릴리스)
    .byte $FF,$01,$00,$20,$F8,$00,$00,$00   ; 악기 38: 엔벨로프(어택, 디케이, 서스테인, 감쇠, 릴리스)
    .byte $E0,$02,$00,$02,$00,$00,$00,$00   ; 악기 39: 엔벨로프(어택, 디케이, 서스테인, 감쇠, 릴리스)
    .byte $FF,$08,$80,$08,$F8,$00,$00,$00   ; 악기 40: 엔벨로프(어택, 디케이, 서스테인, 감쇠, 릴리스)
    .byte $FF,$04,$00,$F8,$F8,$00,$00,$00   ; 악기 41: 엔벨로프(어택, 디케이, 서스테인, 감쇠, 릴리스)
    .byte $FF,$08,$80,$08,$F8,$00,$00,$00   ; 악기 42: 엔벨로프(어택, 디케이, 서스테인, 감쇠, 릴리스)
    .byte $FF,$08,$80,$02,$F8,$00,$00,$00   ; 악기 43: 엔벨로프(어택, 디케이, 서스테인, 감쇠, 릴리스)
    .byte $FF,$08,$60,$08,$F8,$00,$00,$00   ; 악기 44: 엔벨로프(어택, 디케이, 서스테인, 감쇠, 릴리스)
    .byte $FF,$08,$00,$08,$F8,$00,$00,$00   ; 악기 45: 엔벨로프(어택, 디케이, 서스테인, 감쇠, 릴리스)
    .byte $FF,$10,$00,$80,$80,$00,$00,$00   ; 악기 46: 엔벨로프(어택, 디케이, 서스테인, 감쇠, 릴리스)
; 소리 번호 $00–$0F(음악)의 곡 헤더 포인터 16개. 2번과 15번은 빈 헤더.
snd_song_table_music:
    .word song_00,song_01,song_02,song_03,song_04,song_05,song_06,song_07,song_08,song_09,song_10,song_11,song_12,song_13,song_14,song_15; 곡 0–15
; 소리 번호 $00의 헤더(스트림 포인터 4개와 $0000). 1면 배경음악. 템포 $18(초당 약 54.4틱), 가장 긴 채널 3768틱(약
; 69.3초), 반복.
song_00:
    .word song_00_ch0                       ; 채널 스트림 0
    .word song_00_ch1                       ; 채널 스트림 1
    .word song_00_ch2                       ; 채널 스트림 2
    .word song_00_ch3                       ; 채널 스트림 3
    .word $0000                             ; 곡 헤더 끝
; 소리 번호 $01의 헤더(스트림 포인터 4개와 $0000). 타이틀 화면 음악. 템포 $5F(초당 약 37.7틱), 가장 긴 채널
; 396틱(약 10.5초), 반복.
song_01:
    .word song_01_ch0                       ; 채널 스트림 0
    .word song_01_ch1                       ; 채널 스트림 1
    .word song_01_ch2                       ; 채널 스트림 2
    .word song_01_ch3                       ; 채널 스트림 3
    .word $0000                             ; 곡 헤더 끝
; 소리 번호 $02의 헤더(스트림 포인터 0개와 $0000). 빈 곡(소리 없음). 스트림이 없어 요청해도 아무 일도 하지 않고
; 재생 중인 곡도 멈추지 않는다.
song_02:
    .word $0000                             ; 곡 헤더 끝
; 소리 번호 $03의 헤더(스트림 포인터 4개와 $0000). 2–4면 시작 장면 음악. 템포 $40(초당 약 45.0틱), 가장 긴 채널
; 384틱(약 8.5초), 한 번 재생.
song_03:
    .word song_03_ch0                       ; 채널 스트림 0
    .word song_03_ch1                       ; 채널 스트림 1
    .word song_03_ch2                       ; 채널 스트림 2
    .word song_03_ch3                       ; 채널 스트림 3
    .word $0000                             ; 곡 헤더 끝
; 소리 번호 $04의 헤더(스트림 포인터 4개와 $0000). 컨티뉴가 끝난 뒤의 게임 오버 음악[추정]. 템포 $40(초당 약
; 45.0틱), 가장 긴 채널 216틱(약 4.8초), 한 번 재생.
song_04:
    .word song_04_ch0                       ; 채널 스트림 0
    .word song_04_ch1                       ; 채널 스트림 1
    .word song_04_ch2                       ; 채널 스트림 2
    .word song_04_ch3                       ; 채널 스트림 3
    .word $0000                             ; 곡 헤더 끝
; 소리 번호 $05의 헤더(스트림 포인터 4개와 $0000). 면 클리어 음악[추정]. 템포 $58(초당 약 39.4틱), 가장 긴 채널
; 234틱(약 5.9초), 한 번 재생.
song_05:
    .word song_05_ch0                       ; 채널 스트림 0
    .word song_05_ch1                       ; 채널 스트림 1
    .word song_05_ch2                       ; 채널 스트림 2
    .word song_05_ch3                       ; 채널 스트림 3
    .word $0000                             ; 곡 헤더 끝
; 소리 번호 $06의 헤더(스트림 포인터 4개와 $0000). 컨티뉴 대기 음악[추정]. 템포 $20(초당 약 52.5틱), 가장 긴 채널
; 288틱(약 5.5초), 한 번 재생.
song_06:
    .word song_06_ch0                       ; 채널 스트림 0
    .word song_06_ch1                       ; 채널 스트림 1
    .word song_06_ch2                       ; 채널 스트림 2
    .word song_06_ch3                       ; 채널 스트림 3
    .word $0000                             ; 곡 헤더 끝
; 소리 번호 $07의 헤더(스트림 포인터 4개와 $0000). 면 시작 짧은 곡. 템포 $28(초당 약 50.6틱), 가장 긴 채널 80틱(약
; 1.6초), 한 번 재생.
song_07:
    .word song_07_ch0                       ; 채널 스트림 0
    .word song_07_ch1                       ; 채널 스트림 1
    .word song_07_ch2                       ; 채널 스트림 2
    .word song_07_ch3                       ; 채널 스트림 3
    .word $0000                             ; 곡 헤더 끝
; 소리 번호 $08의 헤더(스트림 포인터 4개와 $0000). 1면 시작 장면 첫 곡. 템포 $30(초당 약 48.8틱), 가장 긴 채널
; 80틱(약 1.6초), 한 번 재생.
song_08:
    .word song_08_ch0                       ; 채널 스트림 0
    .word song_08_ch1                       ; 채널 스트림 1
    .word song_08_ch2                       ; 채널 스트림 2
    .word song_08_ch3                       ; 채널 스트림 3
    .word $0000                             ; 곡 헤더 끝
; 소리 번호 $09의 헤더(스트림 포인터 4개와 $0000). 5면 시작 장면 음악. 템포 $60(초당 약 37.5틱), 가장 긴 채널
; 264틱(약 7.0초), 한 번 재생.
song_09:
    .word song_09_ch0                       ; 채널 스트림 0
    .word song_09_ch1                       ; 채널 스트림 1
    .word song_09_ch2                       ; 채널 스트림 2
    .word song_09_ch3                       ; 채널 스트림 3
    .word $0000                             ; 곡 헤더 끝
; 소리 번호 $0A의 헤더(스트림 포인터 4개와 $0000). 4면 배경음악. 템포 $40(초당 약 45.0틱), 가장 긴 채널 1152틱(약
; 25.6초), 반복.
song_10:
    .word song_10_ch0                       ; 채널 스트림 0
    .word song_10_ch1                       ; 채널 스트림 1
    .word song_10_ch2                       ; 채널 스트림 2
    .word song_10_ch3                       ; 채널 스트림 3
    .word $0000                             ; 곡 헤더 끝
; 소리 번호 $0B의 헤더(스트림 포인터 4개와 $0000). 엔딩 음악. 템포 $5F(초당 약 37.7틱), 가장 긴 채널 2016틱(약
; 53.4초), 한 번 재생.
song_11:
    .word song_11_ch0                       ; 채널 스트림 0
    .word song_11_ch1                       ; 채널 스트림 1
    .word song_11_ch2                       ; 채널 스트림 2
    .word song_11_ch3                       ; 채널 스트림 3
    .word $0000                             ; 곡 헤더 끝
; 소리 번호 $0C의 헤더(스트림 포인터 4개와 $0000). 2면 배경음악. 템포 $40(초당 약 45.0틱), 가장 긴 채널 2304틱(약
; 51.2초), 반복.
song_12:
    .word song_12_ch0                       ; 채널 스트림 0
    .word song_12_ch1                       ; 채널 스트림 1
    .word song_12_ch2                       ; 채널 스트림 2
    .word song_12_ch3                       ; 채널 스트림 3
    .word $0000                             ; 곡 헤더 끝
; 소리 번호 $0D의 헤더(스트림 포인터 4개와 $0000). 3면 배경음악. 템포 $24(초당 약 51.6틱), 가장 긴 채널 2112틱(약
; 41.0초), 반복.
song_13:
    .word song_13_ch0                       ; 채널 스트림 0
    .word song_13_ch1                       ; 채널 스트림 1
    .word song_13_ch2                       ; 채널 스트림 2
    .word song_13_ch3                       ; 채널 스트림 3
    .word $0000                             ; 곡 헤더 끝
; 소리 번호 $0E의 헤더(스트림 포인터 4개와 $0000). 5면 배경음악. 템포 $24(초당 약 51.6틱), 가장 긴 채널 1920틱(약
; 37.2초), 반복.
song_14:
    .word song_14_ch0                       ; 채널 스트림 0
    .word song_14_ch1                       ; 채널 스트림 1
    .word song_14_ch2                       ; 채널 스트림 2
    .word song_14_ch3                       ; 채널 스트림 3
    .word $0000                             ; 곡 헤더 끝
; 소리 번호 $0F의 헤더(스트림 포인터 0개와 $0000). 빈 곡(소리 없음). 스트림이 없어 요청해도 아무 일도 하지 않고
; 재생 중인 곡도 멈추지 않는다.
song_15:
    .word $0000                             ; 곡 헤더 끝
; 소리 번호 $00의 스트림 0. PSG 채널 0, 한 바퀴 3768틱, 처음 24틱 뒤부터 반복. 악기 1,4,6,8,16,19.
song_00_ch0:
    .byte $C0,$00                           ; 스트림 머리: PSG 채널 
    .byte $B0,$FD                           ; 효과 없음
    .byte $2D,$18,$02,$00                   ; 음 45, 길이 24틱, 게이트 2, 음량 0
    .byte $FD,$01                           ; 재시작 위치 지정
    .byte $C0,$10                           ; 악기
    .byte $27,$60,$60,$EE                   ; 음 39, 길이 96틱, 게이트 96, 음량 238
    .byte $C0,$04                           ; 악기
    .byte $31,$06,$03,$EE                   ; 음 49, 길이 6틱, 게이트 3, 음량 238
    .byte $33,$06,$03,$EE                   ; 음 51, 길이 6틱, 게이트 3, 음량 238
    .byte $31,$06,$03,$EE                   ; 음 49, 길이 6틱, 게이트 3, 음량 238
    .byte $2E,$06,$03,$EE                   ; 음 46, 길이 6틱, 게이트 3, 음량 238
    .byte $2C,$06,$03,$EE                   ; 음 44, 길이 6틱, 게이트 3, 음량 238
    .byte $2E,$06,$03,$EE                   ; 음 46, 길이 6틱, 게이트 3, 음량 238
    .byte $2C,$06,$03,$EE                   ; 음 44, 길이 6틱, 게이트 3, 음량 238
    .byte $2A,$06,$03,$EE                   ; 음 42, 길이 6틱, 게이트 3, 음량 238
    .byte $27,$06,$03,$EE                   ; 음 39, 길이 6틱, 게이트 3, 음량 238
    .byte $2A,$06,$03,$EE                   ; 음 42, 길이 6틱, 게이트 3, 음량 238
    .byte $27,$06,$03,$EE                   ; 음 39, 길이 6틱, 게이트 3, 음량 238
    .byte $25,$06,$03,$EE                   ; 음 37, 길이 6틱, 게이트 3, 음량 238
    .byte $C0,$06                           ; 악기
    .byte $A0,$03                           ; 반복
    .byte $3D,$06,$04,$EE                   ; 음 61, 길이 6틱, 게이트 4, 음량 238
    .byte $A8,$06                           ; 반복
    .byte $3F,$06,$06,$EE                   ; 음 63, 길이 6틱, 게이트 6, 음량 238
    .byte $C0,$10                           ; 악기
    .byte $2A,$60,$60,$EE                   ; 음 42, 길이 96틱, 게이트 96, 음량 238
    .byte $C0,$04                           ; 악기
    .byte $27,$06,$03,$00                   ; 음 39, 길이 6틱, 게이트 3, 음량 0
    .byte $27,$06,$03,$EE                   ; 음 39, 길이 6틱, 게이트 3, 음량 238
    .byte $33,$06,$03,$00                   ; 음 51, 길이 6틱, 게이트 3, 음량 0
    .byte $33,$06,$03,$EE                   ; 음 51, 길이 6틱, 게이트 3, 음량 238
    .byte $31,$06,$03,$EE                   ; 음 49, 길이 6틱, 게이트 3, 음량 238
    .byte $33,$06,$03,$EE                   ; 음 51, 길이 6틱, 게이트 3, 음량 238
    .byte $31,$06,$03,$EE                   ; 음 49, 길이 6틱, 게이트 3, 음량 238
    .byte $2E,$06,$03,$EE                   ; 음 46, 길이 6틱, 게이트 3, 음량 238
    .byte $31,$06,$03,$00                   ; 음 49, 길이 6틱, 게이트 3, 음량 0
    .byte $31,$06,$03,$EE                   ; 음 49, 길이 6틱, 게이트 3, 음량 238
    .byte $33,$06,$03,$00                   ; 음 51, 길이 6틱, 게이트 3, 음량 0
    .byte $33,$06,$03,$EE                   ; 음 51, 길이 6틱, 게이트 3, 음량 238
    .byte $C0,$06                           ; 악기
    .byte $A0,$03                           ; 반복
    .byte $3D,$06,$04,$EE                   ; 음 61, 길이 6틱, 게이트 4, 음량 238
    .byte $A8,$06                           ; 반복
    .byte $3F,$06,$06,$EE                   ; 음 63, 길이 6틱, 게이트 6, 음량 238
    .byte $C0,$13                           ; 악기
    .byte $37,$01,$01,$EE                   ; 음 55, 길이 1틱, 게이트 1, 음량 238
    .byte $38,$01,$01,$EE                   ; 음 56, 길이 1틱, 게이트 1, 음량 238
    .byte $39,$01,$01,$EE                   ; 음 57, 길이 1틱, 게이트 1, 음량 238
    .byte $3A,$01,$01,$EE                   ; 음 58, 길이 1틱, 게이트 1, 음량 238
    .byte $3B,$01,$01,$EE                   ; 음 59, 길이 1틱, 게이트 1, 음량 238
    .byte $3C,$01,$01,$EE                   ; 음 60, 길이 1틱, 게이트 1, 음량 238
    .byte $A0,$02                           ; 반복
    .byte $3D,$06,$06,$EE                   ; 음 61, 길이 6틱, 게이트 6, 음량 238
    .byte $3F,$0C,$0C,$EE                   ; 음 63, 길이 12틱, 게이트 12, 음량 238
    .byte $A8,$0C                           ; 반복
    .byte $3D,$06,$06,$EE                   ; 음 61, 길이 6틱, 게이트 6, 음량 238
    .byte $3F,$30,$30,$EE                   ; 음 63, 길이 48틱, 게이트 48, 음량 238
    .byte $42,$06,$06,$EE                   ; 음 66, 길이 6틱, 게이트 6, 음량 238
    .byte $44,$06,$06,$EE                   ; 음 68, 길이 6틱, 게이트 6, 음량 238
    .byte $A0,$03                           ; 반복
    .byte $44,$10,$08,$EE                   ; 음 68, 길이 16틱, 게이트 8, 음량 238
    .byte $A8,$10                           ; 반복
    .byte $44,$06,$06,$EE                   ; 음 68, 길이 6틱, 게이트 6, 음량 238
    .byte $46,$72,$72,$EE                   ; 음 70, 길이 114틱, 게이트 114, 음량 238
    .byte $45,$01,$01,$EE                   ; 음 69, 길이 1틱, 게이트 1, 음량 238
    .byte $44,$01,$01,$EE                   ; 음 68, 길이 1틱, 게이트 1, 음량 238
    .byte $43,$01,$01,$EE                   ; 음 67, 길이 1틱, 게이트 1, 음량 238
    .byte $42,$01,$01,$EE                   ; 음 66, 길이 1틱, 게이트 1, 음량 238
    .byte $41,$01,$01,$EE                   ; 음 65, 길이 1틱, 게이트 1, 음량 238
    .byte $40,$01,$01,$EE                   ; 음 64, 길이 1틱, 게이트 1, 음량 238
    .byte $3F,$01,$01,$EE                   ; 음 63, 길이 1틱, 게이트 1, 음량 238
    .byte $3E,$01,$01,$EE                   ; 음 62, 길이 1틱, 게이트 1, 음량 238
    .byte $3D,$01,$01,$EE                   ; 음 61, 길이 1틱, 게이트 1, 음량 238
    .byte $3C,$01,$01,$EE                   ; 음 60, 길이 1틱, 게이트 1, 음량 238
    .byte $3B,$01,$01,$EE                   ; 음 59, 길이 1틱, 게이트 1, 음량 238
    .byte $3A,$01,$01,$EE                   ; 음 58, 길이 1틱, 게이트 1, 음량 238
    .byte $C0,$08                           ; 악기
    .byte $A0,$03                           ; 반복
    .byte $42,$06,$06,$EE                   ; 음 66, 길이 6틱, 게이트 6, 음량 238
    .byte $A8,$06                           ; 반복
    .byte $3F,$06,$06,$EE                   ; 음 63, 길이 6틱, 게이트 6, 음량 238
    .byte $A0,$03                           ; 반복
    .byte $42,$06,$06,$AA                   ; 음 66, 길이 6틱, 게이트 6, 음량 170
    .byte $A8,$06                           ; 반복
    .byte $3F,$06,$06,$AA                   ; 음 63, 길이 6틱, 게이트 6, 음량 170
    .byte $C0,$13                           ; 악기
    .byte $A0,$06                           ; 반복
    .byte $46,$04,$04,$EE                   ; 음 70, 길이 4틱, 게이트 4, 음량 238
    .byte $44,$04,$04,$EE                   ; 음 68, 길이 4틱, 게이트 4, 음량 238
    .byte $42,$04,$04,$EE                   ; 음 66, 길이 4틱, 게이트 4, 음량 238
    .byte $3F,$04,$04,$EE                   ; 음 63, 길이 4틱, 게이트 4, 음량 238
    .byte $A8,$04                           ; 반복
    .byte $49,$03,$03,$EE                   ; 음 73, 길이 3틱, 게이트 3, 음량 238
    .byte $4A,$03,$03,$EE                   ; 음 74, 길이 3틱, 게이트 3, 음량 238
    .byte $4B,$4E,$4E,$EE                   ; 음 75, 길이 78틱, 게이트 78, 음량 238
    .byte $4A,$01,$01,$EE                   ; 음 74, 길이 1틱, 게이트 1, 음량 238
    .byte $49,$01,$01,$EE                   ; 음 73, 길이 1틱, 게이트 1, 음량 238
    .byte $48,$01,$01,$EE                   ; 음 72, 길이 1틱, 게이트 1, 음량 238
    .byte $47,$01,$01,$EE                   ; 음 71, 길이 1틱, 게이트 1, 음량 238
    .byte $46,$01,$01,$EE                   ; 음 70, 길이 1틱, 게이트 1, 음량 238
    .byte $45,$01,$01,$EE                   ; 음 69, 길이 1틱, 게이트 1, 음량 238
    .byte $44,$01,$01,$EE                   ; 음 68, 길이 1틱, 게이트 1, 음량 238
    .byte $43,$01,$01,$EE                   ; 음 67, 길이 1틱, 게이트 1, 음량 238
    .byte $42,$01,$01,$EE                   ; 음 66, 길이 1틱, 게이트 1, 음량 238
    .byte $41,$01,$01,$EE                   ; 음 65, 길이 1틱, 게이트 1, 음량 238
    .byte $40,$01,$01,$EE                   ; 음 64, 길이 1틱, 게이트 1, 음량 238
    .byte $3F,$01,$01,$EE                   ; 음 63, 길이 1틱, 게이트 1, 음량 238
    .byte $C0,$08                           ; 악기
    .byte $A0,$03                           ; 반복
    .byte $42,$06,$06,$EE                   ; 음 66, 길이 6틱, 게이트 6, 음량 238
    .byte $A8,$06                           ; 반복
    .byte $3F,$06,$06,$EE                   ; 음 63, 길이 6틱, 게이트 6, 음량 238
    .byte $C0,$13                           ; 악기
    .byte $31,$04,$04,$EE                   ; 음 49, 길이 4틱, 게이트 4, 음량 238
    .byte $2E,$04,$04,$EE                   ; 음 46, 길이 4틱, 게이트 4, 음량 238
    .byte $31,$04,$04,$EE                   ; 음 49, 길이 4틱, 게이트 4, 음량 238
    .byte $33,$04,$04,$EE                   ; 음 51, 길이 4틱, 게이트 4, 음량 238
    .byte $36,$04,$04,$EE                   ; 음 54, 길이 4틱, 게이트 4, 음량 238
    .byte $33,$04,$04,$EE                   ; 음 51, 길이 4틱, 게이트 4, 음량 238
    .byte $36,$04,$04,$EE                   ; 음 54, 길이 4틱, 게이트 4, 음량 238
    .byte $38,$04,$04,$EE                   ; 음 56, 길이 4틱, 게이트 4, 음량 238
    .byte $3A,$04,$04,$EE                   ; 음 58, 길이 4틱, 게이트 4, 음량 238
    .byte $38,$04,$04,$EE                   ; 음 56, 길이 4틱, 게이트 4, 음량 238
    .byte $3A,$04,$04,$EE                   ; 음 58, 길이 4틱, 게이트 4, 음량 238
    .byte $3D,$04,$04,$EE                   ; 음 61, 길이 4틱, 게이트 4, 음량 238
    .byte $3F,$04,$04,$EE                   ; 음 63, 길이 4틱, 게이트 4, 음량 238
    .byte $3D,$04,$04,$EE                   ; 음 61, 길이 4틱, 게이트 4, 음량 238
    .byte $3F,$04,$04,$EE                   ; 음 63, 길이 4틱, 게이트 4, 음량 238
    .byte $42,$04,$04,$EE                   ; 음 66, 길이 4틱, 게이트 4, 음량 238
    .byte $44,$04,$04,$EE                   ; 음 68, 길이 4틱, 게이트 4, 음량 238
    .byte $42,$04,$04,$EE                   ; 음 66, 길이 4틱, 게이트 4, 음량 238
    .byte $44,$04,$04,$EE                   ; 음 68, 길이 4틱, 게이트 4, 음량 238
    .byte $46,$04,$04,$EE                   ; 음 70, 길이 4틱, 게이트 4, 음량 238
    .byte $49,$04,$04,$EE                   ; 음 73, 길이 4틱, 게이트 4, 음량 238
    .byte $46,$04,$04,$EE                   ; 음 70, 길이 4틱, 게이트 4, 음량 238
    .byte $49,$04,$04,$EE                   ; 음 73, 길이 4틱, 게이트 4, 음량 238
    .byte $4B,$04,$04,$EE                   ; 음 75, 길이 4틱, 게이트 4, 음량 238
    .byte $50,$03,$03,$EE                   ; 음 80, 길이 3틱, 게이트 3, 음량 238
    .byte $51,$03,$03,$EE                   ; 음 81, 길이 3틱, 게이트 3, 음량 238
    .byte $52,$36,$36,$EE                   ; 음 82, 길이 54틱, 게이트 54, 음량 238
    .byte $4A,$01,$01,$EE                   ; 음 74, 길이 1틱, 게이트 1, 음량 238
    .byte $49,$01,$01,$EE                   ; 음 73, 길이 1틱, 게이트 1, 음량 238
    .byte $48,$01,$01,$EE                   ; 음 72, 길이 1틱, 게이트 1, 음량 238
    .byte $47,$01,$01,$EE                   ; 음 71, 길이 1틱, 게이트 1, 음량 238
    .byte $46,$01,$01,$EE                   ; 음 70, 길이 1틱, 게이트 1, 음량 238
    .byte $45,$01,$01,$EE                   ; 음 69, 길이 1틱, 게이트 1, 음량 238
    .byte $44,$01,$01,$EE                   ; 음 68, 길이 1틱, 게이트 1, 음량 238
    .byte $43,$01,$01,$EE                   ; 음 67, 길이 1틱, 게이트 1, 음량 238
    .byte $42,$01,$01,$EE                   ; 음 66, 길이 1틱, 게이트 1, 음량 238
    .byte $41,$01,$01,$EE                   ; 음 65, 길이 1틱, 게이트 1, 음량 238
    .byte $40,$01,$01,$EE                   ; 음 64, 길이 1틱, 게이트 1, 음량 238
    .byte $3F,$01,$01,$EE                   ; 음 63, 길이 1틱, 게이트 1, 음량 238
    .byte $C0,$08                           ; 악기
    .byte $A0,$03                           ; 반복
    .byte $42,$06,$06,$EE                   ; 음 66, 길이 6틱, 게이트 6, 음량 238
    .byte $A8,$06                           ; 반복
    .byte $3F,$06,$06,$EE                   ; 음 63, 길이 6틱, 게이트 6, 음량 238
    .byte $A0,$03                           ; 반복
    .byte $42,$06,$06,$AA                   ; 음 66, 길이 6틱, 게이트 6, 음량 170
    .byte $A8,$06                           ; 반복
    .byte $3F,$06,$06,$AA                   ; 음 63, 길이 6틱, 게이트 6, 음량 170
    .byte $3A,$01,$01,$00                   ; 음 58, 길이 1틱, 게이트 1, 음량 0
    .byte $3A,$05,$05,$EE                   ; 음 58, 길이 5틱, 게이트 5, 음량 238
    .byte $38,$07,$07,$EE                   ; 음 56, 길이 7틱, 게이트 7, 음량 238
    .byte $35,$05,$05,$EE                   ; 음 53, 길이 5틱, 게이트 5, 음량 238
    .byte $38,$12,$12,$EE                   ; 음 56, 길이 18틱, 게이트 18, 음량 238
    .byte $3A,$0C,$0C,$EE                   ; 음 58, 길이 12틱, 게이트 12, 음량 238
    .byte $3A,$06,$06,$AA                   ; 음 58, 길이 6틱, 게이트 6, 음량 170
    .byte $38,$06,$06,$AA                   ; 음 56, 길이 6틱, 게이트 6, 음량 170
    .byte $35,$06,$06,$AA                   ; 음 53, 길이 6틱, 게이트 6, 음량 170
    .byte $38,$12,$12,$99                   ; 음 56, 길이 18틱, 게이트 18, 음량 153
    .byte $3A,$0C,$0C,$99                   ; 음 58, 길이 12틱, 게이트 12, 음량 153
    .byte $33,$06,$06,$EE                   ; 음 51, 길이 6틱, 게이트 6, 음량 238
    .byte $35,$06,$06,$EE                   ; 음 53, 길이 6틱, 게이트 6, 음량 238
    .byte $31,$0C,$0C,$EE                   ; 음 49, 길이 12틱, 게이트 12, 음량 238
    .byte $33,$06,$06,$EE                   ; 음 51, 길이 6틱, 게이트 6, 음량 238
    .byte $31,$12,$12,$EE                   ; 음 49, 길이 18틱, 게이트 18, 음량 238
    .byte $33,$03,$03,$AA                   ; 음 51, 길이 3틱, 게이트 3, 음량 170
    .byte $34,$03,$03,$AA                   ; 음 52, 길이 3틱, 게이트 3, 음량 170
    .byte $35,$06,$06,$AA                   ; 음 53, 길이 6틱, 게이트 6, 음량 170
    .byte $31,$0C,$0C,$99                   ; 음 49, 길이 12틱, 게이트 12, 음량 153
    .byte $33,$06,$06,$99                   ; 음 51, 길이 6틱, 게이트 6, 음량 153
    .byte $31,$12,$12,$99                   ; 음 49, 길이 18틱, 게이트 18, 음량 153
    .byte $3A,$06,$06,$EE                   ; 음 58, 길이 6틱, 게이트 6, 음량 238
    .byte $38,$06,$06,$EE                   ; 음 56, 길이 6틱, 게이트 6, 음량 238
    .byte $35,$06,$06,$EE                   ; 음 53, 길이 6틱, 게이트 6, 음량 238
    .byte $38,$12,$12,$EE                   ; 음 56, 길이 18틱, 게이트 18, 음량 238
    .byte $3A,$0C,$0C,$EE                   ; 음 58, 길이 12틱, 게이트 12, 음량 238
    .byte $3A,$06,$06,$AA                   ; 음 58, 길이 6틱, 게이트 6, 음량 170
    .byte $38,$06,$06,$AA                   ; 음 56, 길이 6틱, 게이트 6, 음량 170
    .byte $35,$06,$06,$AA                   ; 음 53, 길이 6틱, 게이트 6, 음량 170
    .byte $38,$12,$12,$99                   ; 음 56, 길이 18틱, 게이트 18, 음량 153
    .byte $3A,$0C,$0C,$99                   ; 음 58, 길이 12틱, 게이트 12, 음량 153
    .byte $3A,$01,$01,$00                   ; 음 58, 길이 1틱, 게이트 1, 음량 0
    .byte $3A,$06,$06,$EE                   ; 음 58, 길이 6틱, 게이트 6, 음량 238
    .byte $38,$06,$06,$EE                   ; 음 56, 길이 6틱, 게이트 6, 음량 238
    .byte $35,$06,$06,$EE                   ; 음 53, 길이 6틱, 게이트 6, 음량 238
    .byte $33,$05,$05,$EE                   ; 음 51, 길이 5틱, 게이트 5, 음량 238
    .byte $31,$0C,$0C,$EE                   ; 음 49, 길이 12틱, 게이트 12, 음량 238
    .byte $2E,$0C,$0C,$AA                   ; 음 46, 길이 12틱, 게이트 12, 음량 170
    .byte $3A,$06,$06,$AA                   ; 음 58, 길이 6틱, 게이트 6, 음량 170
    .byte $38,$06,$06,$AA                   ; 음 56, 길이 6틱, 게이트 6, 음량 170
    .byte $35,$06,$06,$99                   ; 음 53, 길이 6틱, 게이트 6, 음량 153
    .byte $33,$06,$06,$99                   ; 음 51, 길이 6틱, 게이트 6, 음량 153
    .byte $31,$0C,$0C,$99                   ; 음 49, 길이 12틱, 게이트 12, 음량 153
    .byte $2E,$0C,$0C,$99                   ; 음 46, 길이 12틱, 게이트 12, 음량 153
    .byte $3A,$06,$06,$EE                   ; 음 58, 길이 6틱, 게이트 6, 음량 238
    .byte $38,$06,$06,$EE                   ; 음 56, 길이 6틱, 게이트 6, 음량 238
    .byte $35,$06,$06,$EE                   ; 음 53, 길이 6틱, 게이트 6, 음량 238
    .byte $38,$12,$12,$EE                   ; 음 56, 길이 18틱, 게이트 18, 음량 238
    .byte $3A,$0C,$0C,$EE                   ; 음 58, 길이 12틱, 게이트 12, 음량 238
    .byte $3A,$06,$06,$AA                   ; 음 58, 길이 6틱, 게이트 6, 음량 170
    .byte $38,$06,$06,$AA                   ; 음 56, 길이 6틱, 게이트 6, 음량 170
    .byte $35,$06,$06,$AA                   ; 음 53, 길이 6틱, 게이트 6, 음량 170
    .byte $38,$12,$12,$99                   ; 음 56, 길이 18틱, 게이트 18, 음량 153
    .byte $3A,$0C,$0C,$99                   ; 음 58, 길이 12틱, 게이트 12, 음량 153
    .byte $33,$06,$06,$EE                   ; 음 51, 길이 6틱, 게이트 6, 음량 238
    .byte $35,$06,$06,$EE                   ; 음 53, 길이 6틱, 게이트 6, 음량 238
    .byte $31,$0C,$0C,$EE                   ; 음 49, 길이 12틱, 게이트 12, 음량 238
    .byte $33,$06,$06,$EE                   ; 음 51, 길이 6틱, 게이트 6, 음량 238
    .byte $31,$12,$12,$EE                   ; 음 49, 길이 18틱, 게이트 18, 음량 238
    .byte $33,$03,$03,$AA                   ; 음 51, 길이 3틱, 게이트 3, 음량 170
    .byte $34,$03,$03,$AA                   ; 음 52, 길이 3틱, 게이트 3, 음량 170
    .byte $35,$06,$06,$AA                   ; 음 53, 길이 6틱, 게이트 6, 음량 170
    .byte $31,$0C,$0C,$99                   ; 음 49, 길이 12틱, 게이트 12, 음량 153
    .byte $33,$06,$06,$99                   ; 음 51, 길이 6틱, 게이트 6, 음량 153
    .byte $31,$12,$12,$99                   ; 음 49, 길이 18틱, 게이트 18, 음량 153
    .byte $3A,$06,$06,$EE                   ; 음 58, 길이 6틱, 게이트 6, 음량 238
    .byte $38,$06,$06,$EE                   ; 음 56, 길이 6틱, 게이트 6, 음량 238
    .byte $35,$06,$06,$EE                   ; 음 53, 길이 6틱, 게이트 6, 음량 238
    .byte $38,$12,$12,$EE                   ; 음 56, 길이 18틱, 게이트 18, 음량 238
    .byte $3A,$0C,$0C,$EE                   ; 음 58, 길이 12틱, 게이트 12, 음량 238
    .byte $3A,$06,$06,$AA                   ; 음 58, 길이 6틱, 게이트 6, 음량 170
    .byte $38,$06,$06,$AA                   ; 음 56, 길이 6틱, 게이트 6, 음량 170
    .byte $35,$06,$06,$AA                   ; 음 53, 길이 6틱, 게이트 6, 음량 170
    .byte $38,$12,$12,$99                   ; 음 56, 길이 18틱, 게이트 18, 음량 153
    .byte $3A,$0C,$0C,$99                   ; 음 58, 길이 12틱, 게이트 12, 음량 153
    .byte $3A,$04,$02,$EE                   ; 음 58, 길이 4틱, 게이트 2, 음량 238
    .byte $39,$04,$02,$EE                   ; 음 57, 길이 4틱, 게이트 2, 음량 238
    .byte $38,$04,$02,$EE                   ; 음 56, 길이 4틱, 게이트 2, 음량 238
    .byte $35,$04,$02,$EE                   ; 음 53, 길이 4틱, 게이트 2, 음량 238
    .byte $34,$04,$02,$EE                   ; 음 52, 길이 4틱, 게이트 2, 음량 238
    .byte $33,$04,$02,$EE                   ; 음 51, 길이 4틱, 게이트 2, 음량 238
    .byte $31,$0C,$0C,$EE                   ; 음 49, 길이 12틱, 게이트 12, 음량 238
    .byte $2E,$0C,$0C,$AA                   ; 음 46, 길이 12틱, 게이트 12, 음량 170
    .byte $3A,$04,$02,$AA                   ; 음 58, 길이 4틱, 게이트 2, 음량 170
    .byte $39,$04,$02,$AA                   ; 음 57, 길이 4틱, 게이트 2, 음량 170
    .byte $38,$04,$02,$99                   ; 음 56, 길이 4틱, 게이트 2, 음량 153
    .byte $35,$04,$02,$99                   ; 음 53, 길이 4틱, 게이트 2, 음량 153
    .byte $34,$04,$02,$99                   ; 음 52, 길이 4틱, 게이트 2, 음량 153
    .byte $33,$04,$02,$99                   ; 음 51, 길이 4틱, 게이트 2, 음량 153
    .byte $31,$0C,$0C,$88                   ; 음 49, 길이 12틱, 게이트 12, 음량 136
    .byte $2E,$0C,$0C,$88                   ; 음 46, 길이 12틱, 게이트 12, 음량 136
    .byte $C0,$01                           ; 악기
    .byte $A0,$0B                           ; 반복
    .byte $46,$04,$04,$EE                   ; 음 70, 길이 4틱, 게이트 4, 음량 238
    .byte $49,$04,$04,$EE                   ; 음 73, 길이 4틱, 게이트 4, 음량 238
    .byte $A8,$04                           ; 반복
    .byte $35,$01,$01,$EE                   ; 음 53, 길이 1틱, 게이트 1, 음량 238
    .byte $36,$01,$01,$EE                   ; 음 54, 길이 1틱, 게이트 1, 음량 238
    .byte $37,$01,$01,$EE                   ; 음 55, 길이 1틱, 게이트 1, 음량 238
    .byte $38,$01,$01,$EE                   ; 음 56, 길이 1틱, 게이트 1, 음량 238
    .byte $39,$01,$01,$EE                   ; 음 57, 길이 1틱, 게이트 1, 음량 238
    .byte $3A,$01,$01,$EE                   ; 음 58, 길이 1틱, 게이트 1, 음량 238
    .byte $3B,$01,$01,$EE                   ; 음 59, 길이 1틱, 게이트 1, 음량 238
    .byte $3C,$01,$01,$EE                   ; 음 60, 길이 1틱, 게이트 1, 음량 238
    .byte $49,$03,$03,$EE                   ; 음 73, 길이 3틱, 게이트 3, 음량 238
    .byte $4A,$03,$03,$EE                   ; 음 74, 길이 3틱, 게이트 3, 음량 238
    .byte $4B,$36,$36,$EE                   ; 음 75, 길이 54틱, 게이트 54, 음량 238
    .byte $4A,$01,$01,$EE                   ; 음 74, 길이 1틱, 게이트 1, 음량 238
    .byte $49,$01,$01,$EE                   ; 음 73, 길이 1틱, 게이트 1, 음량 238
    .byte $48,$01,$01,$EE                   ; 음 72, 길이 1틱, 게이트 1, 음량 238
    .byte $47,$01,$01,$EE                   ; 음 71, 길이 1틱, 게이트 1, 음량 238
    .byte $46,$01,$01,$EE                   ; 음 70, 길이 1틱, 게이트 1, 음량 238
    .byte $45,$01,$01,$EE                   ; 음 69, 길이 1틱, 게이트 1, 음량 238
    .byte $44,$01,$01,$EE                   ; 음 68, 길이 1틱, 게이트 1, 음량 238
    .byte $43,$01,$01,$EE                   ; 음 67, 길이 1틱, 게이트 1, 음량 238
    .byte $42,$01,$01,$EE                   ; 음 66, 길이 1틱, 게이트 1, 음량 238
    .byte $41,$01,$01,$EE                   ; 음 65, 길이 1틱, 게이트 1, 음량 238
    .byte $40,$01,$01,$EE                   ; 음 64, 길이 1틱, 게이트 1, 음량 238
    .byte $3F,$01,$01,$EE                   ; 음 63, 길이 1틱, 게이트 1, 음량 238
    .byte $4B,$0C,$0C,$AA                   ; 음 75, 길이 12틱, 게이트 12, 음량 170
    .byte $4A,$01,$01,$AA                   ; 음 74, 길이 1틱, 게이트 1, 음량 170
    .byte $49,$01,$01,$AA                   ; 음 73, 길이 1틱, 게이트 1, 음량 170
    .byte $48,$01,$01,$AA                   ; 음 72, 길이 1틱, 게이트 1, 음량 170
    .byte $47,$01,$01,$AA                   ; 음 71, 길이 1틱, 게이트 1, 음량 170
    .byte $46,$01,$01,$AA                   ; 음 70, 길이 1틱, 게이트 1, 음량 170
    .byte $45,$01,$01,$AA                   ; 음 69, 길이 1틱, 게이트 1, 음량 170
    .byte $44,$01,$01,$AA                   ; 음 68, 길이 1틱, 게이트 1, 음량 170
    .byte $43,$01,$01,$AA                   ; 음 67, 길이 1틱, 게이트 1, 음량 170
    .byte $42,$01,$01,$AA                   ; 음 66, 길이 1틱, 게이트 1, 음량 170
    .byte $41,$01,$01,$AA                   ; 음 65, 길이 1틱, 게이트 1, 음량 170
    .byte $40,$01,$01,$AA                   ; 음 64, 길이 1틱, 게이트 1, 음량 170
    .byte $3F,$01,$01,$AA                   ; 음 63, 길이 1틱, 게이트 1, 음량 170
    .byte $4B,$03,$03,$EE                   ; 음 75, 길이 3틱, 게이트 3, 음량 238
    .byte $4C,$03,$03,$EE                   ; 음 76, 길이 3틱, 게이트 3, 음량 238
    .byte $4D,$36,$36,$EE                   ; 음 77, 길이 54틱, 게이트 54, 음량 238
    .byte $4C,$01,$01,$EE                   ; 음 76, 길이 1틱, 게이트 1, 음량 238
    .byte $4B,$01,$01,$EE                   ; 음 75, 길이 1틱, 게이트 1, 음량 238
    .byte $4A,$01,$01,$EE                   ; 음 74, 길이 1틱, 게이트 1, 음량 238
    .byte $49,$01,$01,$EE                   ; 음 73, 길이 1틱, 게이트 1, 음량 238
    .byte $48,$01,$01,$EE                   ; 음 72, 길이 1틱, 게이트 1, 음량 238
    .byte $47,$01,$01,$EE                   ; 음 71, 길이 1틱, 게이트 1, 음량 238
    .byte $46,$01,$01,$EE                   ; 음 70, 길이 1틱, 게이트 1, 음량 238
    .byte $45,$01,$01,$EE                   ; 음 69, 길이 1틱, 게이트 1, 음량 238
    .byte $44,$01,$01,$EE                   ; 음 68, 길이 1틱, 게이트 1, 음량 238
    .byte $43,$01,$01,$EE                   ; 음 67, 길이 1틱, 게이트 1, 음량 238
    .byte $42,$01,$01,$EE                   ; 음 66, 길이 1틱, 게이트 1, 음량 238
    .byte $41,$01,$01,$EE                   ; 음 65, 길이 1틱, 게이트 1, 음량 238
    .byte $4D,$0C,$0C,$AA                   ; 음 77, 길이 12틱, 게이트 12, 음량 170
    .byte $4C,$01,$01,$AA                   ; 음 76, 길이 1틱, 게이트 1, 음량 170
    .byte $4B,$01,$01,$AA                   ; 음 75, 길이 1틱, 게이트 1, 음량 170
    .byte $4A,$01,$01,$AA                   ; 음 74, 길이 1틱, 게이트 1, 음량 170
    .byte $49,$01,$01,$AA                   ; 음 73, 길이 1틱, 게이트 1, 음량 170
    .byte $48,$01,$01,$AA                   ; 음 72, 길이 1틱, 게이트 1, 음량 170
    .byte $47,$01,$01,$AA                   ; 음 71, 길이 1틱, 게이트 1, 음량 170
    .byte $46,$01,$01,$AA                   ; 음 70, 길이 1틱, 게이트 1, 음량 170
    .byte $45,$01,$01,$AA                   ; 음 69, 길이 1틱, 게이트 1, 음량 170
    .byte $44,$01,$01,$AA                   ; 음 68, 길이 1틱, 게이트 1, 음량 170
    .byte $43,$01,$01,$AA                   ; 음 67, 길이 1틱, 게이트 1, 음량 170
    .byte $42,$01,$01,$AA                   ; 음 66, 길이 1틱, 게이트 1, 음량 170
    .byte $41,$01,$01,$AA                   ; 음 65, 길이 1틱, 게이트 1, 음량 170
    .byte $1B,$10,$10,$EE                   ; 음 27, 길이 16틱, 게이트 16, 음량 238
    .byte $27,$10,$10,$EE                   ; 음 39, 길이 16틱, 게이트 16, 음량 238
    .byte $2A,$10,$10,$EE                   ; 음 42, 길이 16틱, 게이트 16, 음량 238
    .byte $2E,$10,$10,$EE                   ; 음 46, 길이 16틱, 게이트 16, 음량 238
    .byte $31,$10,$10,$EE                   ; 음 49, 길이 16틱, 게이트 16, 음량 238
    .byte $33,$10,$10,$EE                   ; 음 51, 길이 16틱, 게이트 16, 음량 238
    .byte $36,$10,$10,$EE                   ; 음 54, 길이 16틱, 게이트 16, 음량 238
    .byte $38,$10,$10,$EE                   ; 음 56, 길이 16틱, 게이트 16, 음량 238
    .byte $3A,$10,$10,$EE                   ; 음 58, 길이 16틱, 게이트 16, 음량 238
    .byte $3D,$10,$10,$EE                   ; 음 61, 길이 16틱, 게이트 16, 음량 238
    .byte $3F,$10,$10,$EE                   ; 음 63, 길이 16틱, 게이트 16, 음량 238
    .byte $42,$10,$10,$EE                   ; 음 66, 길이 16틱, 게이트 16, 음량 238
    .byte $3D,$03,$03,$EE                   ; 음 61, 길이 3틱, 게이트 3, 음량 238
    .byte $3E,$03,$03,$EE                   ; 음 62, 길이 3틱, 게이트 3, 음량 238
    .byte $3F,$5A,$5A,$EE                   ; 음 63, 길이 90틱, 게이트 90, 음량 238
    .byte $3F,$18,$18,$AA                   ; 음 63, 길이 24틱, 게이트 24, 음량 170
    .byte $C0,$10                           ; 악기
    .byte $27,$18,$18,$EE                   ; 음 39, 길이 24틱, 게이트 24, 음량 238
    .byte $1B,$30,$30,$EE                   ; 음 27, 길이 48틱, 게이트 48, 음량 238
    .byte $C0,$08                           ; 악기
    .byte $A0,$06                           ; 반복
    .byte $4B,$04,$04,$EE                   ; 음 75, 길이 4틱, 게이트 4, 음량 238
    .byte $4E,$04,$05,$EE                   ; 음 78, 길이 4틱, 게이트 5, 음량 238
    .byte $52,$04,$05,$EE                   ; 음 82, 길이 4틱, 게이트 5, 음량 238
    .byte $4E,$04,$04,$EE                   ; 음 78, 길이 4틱, 게이트 4, 음량 238
    .byte $A8,$04                           ; 반복
    .byte $A0,$06                           ; 반복
    .byte $4B,$04,$04,$EE                   ; 음 75, 길이 4틱, 게이트 4, 음량 238
    .byte $4E,$04,$05,$EE                   ; 음 78, 길이 4틱, 게이트 5, 음량 238
    .byte $53,$04,$05,$EE                   ; 음 83, 길이 4틱, 게이트 5, 음량 238
    .byte $4E,$04,$04,$EE                   ; 음 78, 길이 4틱, 게이트 4, 음량 238
    .byte $A8,$04                           ; 반복
    .byte $A0,$05                           ; 반복
    .byte $4D,$04,$04,$EE                   ; 음 77, 길이 4틱, 게이트 4, 음량 238
    .byte $50,$04,$05,$EE                   ; 음 80, 길이 4틱, 게이트 5, 음량 238
    .byte $55,$04,$05,$EE                   ; 음 85, 길이 4틱, 게이트 5, 음량 238
    .byte $50,$04,$04,$EE                   ; 음 80, 길이 4틱, 게이트 4, 음량 238
    .byte $A8,$04                           ; 반복
    .byte $4D,$04,$04,$EE                   ; 음 77, 길이 4틱, 게이트 4, 음량 238
    .byte $50,$04,$04,$EE                   ; 음 80, 길이 4틱, 게이트 4, 음량 238
    .byte $C0,$01                           ; 악기
    .byte $35,$01,$01,$EE                   ; 음 53, 길이 1틱, 게이트 1, 음량 238
    .byte $36,$01,$01,$EE                   ; 음 54, 길이 1틱, 게이트 1, 음량 238
    .byte $37,$01,$01,$EE                   ; 음 55, 길이 1틱, 게이트 1, 음량 238
    .byte $38,$01,$01,$EE                   ; 음 56, 길이 1틱, 게이트 1, 음량 238
    .byte $39,$01,$01,$EE                   ; 음 57, 길이 1틱, 게이트 1, 음량 238
    .byte $3A,$01,$01,$EE                   ; 음 58, 길이 1틱, 게이트 1, 음량 238
    .byte $3B,$01,$01,$EE                   ; 음 59, 길이 1틱, 게이트 1, 음량 238
    .byte $3C,$01,$01,$EE                   ; 음 60, 길이 1틱, 게이트 1, 음량 238
    .byte $49,$03,$03,$EE                   ; 음 73, 길이 3틱, 게이트 3, 음량 238
    .byte $4A,$03,$03,$EE                   ; 음 74, 길이 3틱, 게이트 3, 음량 238
    .byte $4B,$36,$36,$EE                   ; 음 75, 길이 54틱, 게이트 54, 음량 238
    .byte $4A,$01,$01,$EE                   ; 음 74, 길이 1틱, 게이트 1, 음량 238
    .byte $49,$01,$01,$EE                   ; 음 73, 길이 1틱, 게이트 1, 음량 238
    .byte $48,$01,$01,$EE                   ; 음 72, 길이 1틱, 게이트 1, 음량 238
    .byte $47,$01,$01,$EE                   ; 음 71, 길이 1틱, 게이트 1, 음량 238
    .byte $46,$01,$01,$EE                   ; 음 70, 길이 1틱, 게이트 1, 음량 238
    .byte $45,$01,$01,$EE                   ; 음 69, 길이 1틱, 게이트 1, 음량 238
    .byte $44,$01,$01,$EE                   ; 음 68, 길이 1틱, 게이트 1, 음량 238
    .byte $43,$01,$01,$EE                   ; 음 67, 길이 1틱, 게이트 1, 음량 238
    .byte $42,$01,$01,$EE                   ; 음 66, 길이 1틱, 게이트 1, 음량 238
    .byte $41,$01,$01,$EE                   ; 음 65, 길이 1틱, 게이트 1, 음량 238
    .byte $40,$01,$01,$EE                   ; 음 64, 길이 1틱, 게이트 1, 음량 238
    .byte $3F,$01,$01,$EE                   ; 음 63, 길이 1틱, 게이트 1, 음량 238
    .byte $4B,$0C,$0C,$AA                   ; 음 75, 길이 12틱, 게이트 12, 음량 170
    .byte $4A,$01,$01,$AA                   ; 음 74, 길이 1틱, 게이트 1, 음량 170
    .byte $49,$01,$01,$AA                   ; 음 73, 길이 1틱, 게이트 1, 음량 170
    .byte $48,$01,$01,$AA                   ; 음 72, 길이 1틱, 게이트 1, 음량 170
    .byte $47,$01,$01,$AA                   ; 음 71, 길이 1틱, 게이트 1, 음량 170
    .byte $46,$01,$01,$AA                   ; 음 70, 길이 1틱, 게이트 1, 음량 170
    .byte $45,$01,$01,$AA                   ; 음 69, 길이 1틱, 게이트 1, 음량 170
    .byte $44,$01,$01,$AA                   ; 음 68, 길이 1틱, 게이트 1, 음량 170
    .byte $43,$01,$01,$AA                   ; 음 67, 길이 1틱, 게이트 1, 음량 170
    .byte $42,$01,$01,$AA                   ; 음 66, 길이 1틱, 게이트 1, 음량 170
    .byte $41,$01,$01,$AA                   ; 음 65, 길이 1틱, 게이트 1, 음량 170
    .byte $40,$01,$01,$AA                   ; 음 64, 길이 1틱, 게이트 1, 음량 170
    .byte $3F,$01,$01,$AA                   ; 음 63, 길이 1틱, 게이트 1, 음량 170
    .byte $C0,$08                           ; 악기
    .byte $3A,$01,$01,$00                   ; 음 58, 길이 1틱, 게이트 1, 음량 0
    .byte $3A,$05,$05,$EE                   ; 음 58, 길이 5틱, 게이트 5, 음량 238
    .byte $38,$07,$07,$EE                   ; 음 56, 길이 7틱, 게이트 7, 음량 238
    .byte $35,$05,$05,$EE                   ; 음 53, 길이 5틱, 게이트 5, 음량 238
    .byte $38,$12,$12,$EE                   ; 음 56, 길이 18틱, 게이트 18, 음량 238
    .byte $3A,$0C,$0C,$EE                   ; 음 58, 길이 12틱, 게이트 12, 음량 238
    .byte $3A,$06,$06,$AA                   ; 음 58, 길이 6틱, 게이트 6, 음량 170
    .byte $38,$06,$06,$AA                   ; 음 56, 길이 6틱, 게이트 6, 음량 170
    .byte $35,$06,$06,$AA                   ; 음 53, 길이 6틱, 게이트 6, 음량 170
    .byte $38,$12,$12,$99                   ; 음 56, 길이 18틱, 게이트 18, 음량 153
    .byte $3A,$0C,$0C,$99                   ; 음 58, 길이 12틱, 게이트 12, 음량 153
    .byte $33,$06,$06,$EE                   ; 음 51, 길이 6틱, 게이트 6, 음량 238
    .byte $35,$06,$06,$EE                   ; 음 53, 길이 6틱, 게이트 6, 음량 238
    .byte $31,$0C,$0C,$EE                   ; 음 49, 길이 12틱, 게이트 12, 음량 238
    .byte $33,$06,$06,$EE                   ; 음 51, 길이 6틱, 게이트 6, 음량 238
    .byte $31,$12,$12,$EE                   ; 음 49, 길이 18틱, 게이트 18, 음량 238
    .byte $33,$03,$03,$AA                   ; 음 51, 길이 3틱, 게이트 3, 음량 170
    .byte $34,$03,$03,$AA                   ; 음 52, 길이 3틱, 게이트 3, 음량 170
    .byte $35,$06,$06,$AA                   ; 음 53, 길이 6틱, 게이트 6, 음량 170
    .byte $31,$0C,$0C,$99                   ; 음 49, 길이 12틱, 게이트 12, 음량 153
    .byte $33,$06,$06,$99                   ; 음 51, 길이 6틱, 게이트 6, 음량 153
    .byte $31,$12,$12,$99                   ; 음 49, 길이 18틱, 게이트 18, 음량 153
    .byte $3A,$06,$06,$EE                   ; 음 58, 길이 6틱, 게이트 6, 음량 238
    .byte $38,$06,$06,$EE                   ; 음 56, 길이 6틱, 게이트 6, 음량 238
    .byte $35,$06,$06,$EE                   ; 음 53, 길이 6틱, 게이트 6, 음량 238
    .byte $38,$12,$12,$EE                   ; 음 56, 길이 18틱, 게이트 18, 음량 238
    .byte $3A,$0C,$0C,$EE                   ; 음 58, 길이 12틱, 게이트 12, 음량 238
    .byte $3A,$06,$06,$AA                   ; 음 58, 길이 6틱, 게이트 6, 음량 170
    .byte $38,$06,$06,$AA                   ; 음 56, 길이 6틱, 게이트 6, 음량 170
    .byte $35,$06,$06,$AA                   ; 음 53, 길이 6틱, 게이트 6, 음량 170
    .byte $38,$12,$12,$99                   ; 음 56, 길이 18틱, 게이트 18, 음량 153
    .byte $3A,$0C,$0C,$99                   ; 음 58, 길이 12틱, 게이트 12, 음량 153
    .byte $3A,$01,$01,$00                   ; 음 58, 길이 1틱, 게이트 1, 음량 0
    .byte $3A,$06,$06,$EE                   ; 음 58, 길이 6틱, 게이트 6, 음량 238
    .byte $38,$06,$06,$EE                   ; 음 56, 길이 6틱, 게이트 6, 음량 238
    .byte $35,$06,$06,$EE                   ; 음 53, 길이 6틱, 게이트 6, 음량 238
    .byte $33,$05,$05,$EE                   ; 음 51, 길이 5틱, 게이트 5, 음량 238
    .byte $31,$0C,$0C,$EE                   ; 음 49, 길이 12틱, 게이트 12, 음량 238
    .byte $2E,$0C,$0C,$AA                   ; 음 46, 길이 12틱, 게이트 12, 음량 170
    .byte $3A,$06,$06,$AA                   ; 음 58, 길이 6틱, 게이트 6, 음량 170
    .byte $38,$06,$06,$AA                   ; 음 56, 길이 6틱, 게이트 6, 음량 170
    .byte $35,$06,$06,$99                   ; 음 53, 길이 6틱, 게이트 6, 음량 153
    .byte $33,$06,$06,$99                   ; 음 51, 길이 6틱, 게이트 6, 음량 153
    .byte $31,$0C,$0C,$99                   ; 음 49, 길이 12틱, 게이트 12, 음량 153
    .byte $2E,$0C,$0C,$99                   ; 음 46, 길이 12틱, 게이트 12, 음량 153
    .byte $3A,$06,$06,$EE                   ; 음 58, 길이 6틱, 게이트 6, 음량 238
    .byte $38,$06,$06,$EE                   ; 음 56, 길이 6틱, 게이트 6, 음량 238
    .byte $35,$06,$06,$EE                   ; 음 53, 길이 6틱, 게이트 6, 음량 238
    .byte $38,$12,$12,$EE                   ; 음 56, 길이 18틱, 게이트 18, 음량 238
    .byte $3A,$0C,$0C,$EE                   ; 음 58, 길이 12틱, 게이트 12, 음량 238
    .byte $3A,$06,$06,$AA                   ; 음 58, 길이 6틱, 게이트 6, 음량 170
    .byte $38,$06,$06,$AA                   ; 음 56, 길이 6틱, 게이트 6, 음량 170
    .byte $35,$06,$06,$AA                   ; 음 53, 길이 6틱, 게이트 6, 음량 170
    .byte $38,$12,$12,$99                   ; 음 56, 길이 18틱, 게이트 18, 음량 153
    .byte $3A,$0C,$0C,$99                   ; 음 58, 길이 12틱, 게이트 12, 음량 153
    .byte $33,$06,$06,$EE                   ; 음 51, 길이 6틱, 게이트 6, 음량 238
    .byte $35,$06,$06,$EE                   ; 음 53, 길이 6틱, 게이트 6, 음량 238
    .byte $31,$0C,$0C,$EE                   ; 음 49, 길이 12틱, 게이트 12, 음량 238
    .byte $33,$06,$06,$EE                   ; 음 51, 길이 6틱, 게이트 6, 음량 238
    .byte $31,$12,$12,$EE                   ; 음 49, 길이 18틱, 게이트 18, 음량 238
    .byte $33,$03,$03,$AA                   ; 음 51, 길이 3틱, 게이트 3, 음량 170
    .byte $34,$03,$03,$AA                   ; 음 52, 길이 3틱, 게이트 3, 음량 170
    .byte $35,$06,$06,$AA                   ; 음 53, 길이 6틱, 게이트 6, 음량 170
    .byte $31,$0C,$0C,$99                   ; 음 49, 길이 12틱, 게이트 12, 음량 153
    .byte $33,$06,$06,$99                   ; 음 51, 길이 6틱, 게이트 6, 음량 153
    .byte $31,$12,$12,$99                   ; 음 49, 길이 18틱, 게이트 18, 음량 153
    .byte $3A,$06,$06,$EE                   ; 음 58, 길이 6틱, 게이트 6, 음량 238
    .byte $38,$06,$06,$EE                   ; 음 56, 길이 6틱, 게이트 6, 음량 238
    .byte $35,$06,$06,$EE                   ; 음 53, 길이 6틱, 게이트 6, 음량 238
    .byte $38,$12,$12,$EE                   ; 음 56, 길이 18틱, 게이트 18, 음량 238
    .byte $3A,$0C,$0C,$EE                   ; 음 58, 길이 12틱, 게이트 12, 음량 238
    .byte $3A,$06,$06,$AA                   ; 음 58, 길이 6틱, 게이트 6, 음량 170
    .byte $38,$06,$06,$AA                   ; 음 56, 길이 6틱, 게이트 6, 음량 170
    .byte $35,$06,$06,$AA                   ; 음 53, 길이 6틱, 게이트 6, 음량 170
    .byte $38,$12,$12,$99                   ; 음 56, 길이 18틱, 게이트 18, 음량 153
    .byte $3A,$0C,$0C,$99                   ; 음 58, 길이 12틱, 게이트 12, 음량 153
    .byte $3A,$04,$02,$EE                   ; 음 58, 길이 4틱, 게이트 2, 음량 238
    .byte $39,$04,$02,$EE                   ; 음 57, 길이 4틱, 게이트 2, 음량 238
    .byte $38,$04,$02,$EE                   ; 음 56, 길이 4틱, 게이트 2, 음량 238
    .byte $35,$04,$02,$EE                   ; 음 53, 길이 4틱, 게이트 2, 음량 238
    .byte $34,$04,$02,$EE                   ; 음 52, 길이 4틱, 게이트 2, 음량 238
    .byte $33,$04,$02,$EE                   ; 음 51, 길이 4틱, 게이트 2, 음량 238
    .byte $31,$0C,$0C,$EE                   ; 음 49, 길이 12틱, 게이트 12, 음량 238
    .byte $2E,$0C,$0C,$AA                   ; 음 46, 길이 12틱, 게이트 12, 음량 170
    .byte $3A,$04,$02,$AA                   ; 음 58, 길이 4틱, 게이트 2, 음량 170
    .byte $39,$04,$02,$AA                   ; 음 57, 길이 4틱, 게이트 2, 음량 170
    .byte $38,$04,$02,$99                   ; 음 56, 길이 4틱, 게이트 2, 음량 153
    .byte $35,$04,$02,$99                   ; 음 53, 길이 4틱, 게이트 2, 음량 153
    .byte $34,$04,$02,$99                   ; 음 52, 길이 4틱, 게이트 2, 음량 153
    .byte $33,$04,$02,$99                   ; 음 51, 길이 4틱, 게이트 2, 음량 153
    .byte $31,$0C,$0C,$88                   ; 음 49, 길이 12틱, 게이트 12, 음량 136
    .byte $2E,$0C,$0C,$88                   ; 음 46, 길이 12틱, 게이트 12, 음량 136
    .byte $FE                               ; 재시작 위치로 점프
    .byte $18,$B8,$08,$FF                   ; 도달하지 않는 나머지
; 소리 번호 $00의 스트림 1. PSG 채널 1, 한 바퀴 120틱, 처음 24틱 뒤부터 반복. 악기 9,12,30,41.
song_00_ch1:
    .byte $C0,$01                           ; 스트림 머리: PSG 채널 
    .byte $B0,$FD                           ; 효과 없음
    .byte $C0,$1E                           ; 악기
    .byte $36,$01,$03,$FF                   ; 음 54, 길이 1틱, 게이트 3, 음량 255
    .byte $35,$01,$03,$FF                   ; 음 53, 길이 1틱, 게이트 3, 음량 255
    .byte $34,$01,$03,$FF                   ; 음 52, 길이 1틱, 게이트 3, 음량 255
    .byte $33,$01,$03,$FF                   ; 음 51, 길이 1틱, 게이트 3, 음량 255
    .byte $32,$01,$03,$EE                   ; 음 50, 길이 1틱, 게이트 3, 음량 238
    .byte $31,$01,$01,$EE                   ; 음 49, 길이 1틱, 게이트 1, 음량 238
    .byte $31,$01,$03,$FF                   ; 음 49, 길이 1틱, 게이트 3, 음량 255
    .byte $30,$01,$03,$FF                   ; 음 48, 길이 1틱, 게이트 3, 음량 255
    .byte $2F,$01,$03,$FF                   ; 음 47, 길이 1틱, 게이트 3, 음량 255
    .byte $2E,$01,$03,$FF                   ; 음 46, 길이 1틱, 게이트 3, 음량 255
    .byte $2D,$01,$03,$EE                   ; 음 45, 길이 1틱, 게이트 3, 음량 238
    .byte $2C,$01,$01,$EE                   ; 음 44, 길이 1틱, 게이트 1, 음량 238
    .byte $2C,$01,$03,$FF                   ; 음 44, 길이 1틱, 게이트 3, 음량 255
    .byte $2B,$01,$03,$FF                   ; 음 43, 길이 1틱, 게이트 3, 음량 255
    .byte $2A,$01,$03,$FF                   ; 음 42, 길이 1틱, 게이트 3, 음량 255
    .byte $29,$01,$03,$FF                   ; 음 41, 길이 1틱, 게이트 3, 음량 255
    .byte $28,$01,$03,$EE                   ; 음 40, 길이 1틱, 게이트 3, 음량 238
    .byte $27,$01,$01,$EE                   ; 음 39, 길이 1틱, 게이트 1, 음량 238
    .byte $2C,$01,$03,$FF                   ; 음 44, 길이 1틱, 게이트 3, 음량 255
    .byte $2B,$01,$03,$FF                   ; 음 43, 길이 1틱, 게이트 3, 음량 255
    .byte $2A,$01,$03,$FF                   ; 음 42, 길이 1틱, 게이트 3, 음량 255
    .byte $29,$01,$03,$FF                   ; 음 41, 길이 1틱, 게이트 3, 음량 255
    .byte $28,$01,$03,$EE                   ; 음 40, 길이 1틱, 게이트 3, 음량 238
    .byte $27,$01,$01,$EE                   ; 음 39, 길이 1틱, 게이트 1, 음량 238
    .byte $FD,$FD                           ; 재시작 위치 지정
    .byte $C0,$0C                           ; 악기
    .byte $0F,$0C,$0C,$FF                   ; 음 15, 길이 12틱, 게이트 12, 음량 255
    .byte $C0,$0C                           ; 악기
    .byte $14,$06,$01,$FF                   ; 음 20, 길이 6틱, 게이트 1, 음량 255
    .byte $14,$06,$01,$FF                   ; 음 20, 길이 6틱, 게이트 1, 음량 255
    .byte $C0,$09                           ; 악기
    .byte $1E,$0C,$06,$FF                   ; 음 30, 길이 12틱, 게이트 6, 음량 255
    .byte $C0,$29                           ; 악기
    .byte $2C,$06,$01,$FF                   ; 음 44, 길이 6틱, 게이트 1, 음량 255
    .byte $2C,$06,$01,$FF                   ; 음 44, 길이 6틱, 게이트 1, 음량 255
    .byte $C0,$0C                           ; 악기
    .byte $0F,$0C,$0C,$FF                   ; 음 15, 길이 12틱, 게이트 12, 음량 255
    .byte $C0,$0C                           ; 악기
    .byte $14,$06,$01,$FF                   ; 음 20, 길이 6틱, 게이트 1, 음량 255
    .byte $14,$06,$01,$FF                   ; 음 20, 길이 6틱, 게이트 1, 음량 255
    .byte $C0,$09                           ; 악기
    .byte $1E,$0C,$06,$FF                   ; 음 30, 길이 12틱, 게이트 6, 음량 255
    .byte $C0,$0C                           ; 악기
    .byte $14,$06,$01,$FF                   ; 음 20, 길이 6틱, 게이트 1, 음량 255
    .byte $14,$06,$01,$FF                   ; 음 20, 길이 6틱, 게이트 1, 음량 255
    .byte $FE                               ; 재시작 위치로 점프
    .byte $0C,$B8,$0C,$FF                   ; 도달하지 않는 나머지
; 소리 번호 $00의 스트림 2. PSG 채널 2, 한 바퀴 120틱, 처음 24틱 뒤부터 반복. 악기 13,30,41.
song_00_ch2:
    .byte $C0,$02                           ; 스트림 머리: PSG 채널 
    .byte $B0,$FD                           ; 효과 없음
    .byte $C0,$29                           ; 악기
    .byte $19,$0C,$0C,$00                   ; 음 25, 길이 12틱, 게이트 12, 음량 0
    .byte $19,$06,$05,$EE                   ; 음 25, 길이 6틱, 게이트 5, 음량 238
    .byte $1B,$06,$05,$EE                   ; 음 27, 길이 6틱, 게이트 5, 음량 238
    .byte $FD,$01                           ; 재시작 위치 지정
    .byte $1E,$0C,$0C,$EE                   ; 음 30, 길이 12틱, 게이트 12, 음량 238
    .byte $1B,$0C,$05,$EE                   ; 음 27, 길이 12틱, 게이트 5, 음량 238
    .byte $20,$06,$05,$EE                   ; 음 32, 길이 6틱, 게이트 5, 음량 238
    .byte $22,$0C,$05,$EE                   ; 음 34, 길이 12틱, 게이트 5, 음량 238
    .byte $1E,$0C,$0C,$EE                   ; 음 30, 길이 12틱, 게이트 12, 음량 238
    .byte $1B,$06,$05,$EE                   ; 음 27, 길이 6틱, 게이트 5, 음량 238
    .byte $C0,$1E                           ; 악기
    .byte $2F,$01,$03,$EE                   ; 음 47, 길이 1틱, 게이트 3, 음량 238
    .byte $2E,$01,$03,$EE                   ; 음 46, 길이 1틱, 게이트 3, 음량 238
    .byte $2D,$01,$03,$EE                   ; 음 45, 길이 1틱, 게이트 3, 음량 238
    .byte $2C,$01,$03,$EE                   ; 음 44, 길이 1틱, 게이트 3, 음량 238
    .byte $2B,$01,$03,$DD                   ; 음 43, 길이 1틱, 게이트 3, 음량 221
    .byte $2A,$01,$01,$DD                   ; 음 42, 길이 1틱, 게이트 1, 음량 221
    .byte $29,$01,$03,$EE                   ; 음 41, 길이 1틱, 게이트 3, 음량 238
    .byte $28,$01,$03,$EE                   ; 음 40, 길이 1틱, 게이트 3, 음량 238
    .byte $27,$01,$03,$EE                   ; 음 39, 길이 1틱, 게이트 3, 음량 238
    .byte $26,$01,$03,$EE                   ; 음 38, 길이 1틱, 게이트 3, 음량 238
    .byte $25,$01,$03,$DD                   ; 음 37, 길이 1틱, 게이트 3, 음량 221
    .byte $24,$01,$01,$DD                   ; 음 36, 길이 1틱, 게이트 1, 음량 221
    .byte $C0,$0D                           ; 악기
    .byte $2A,$0C,$0C,$FF                   ; 음 42, 길이 12틱, 게이트 12, 음량 255
    .byte $C0,$29                           ; 악기
    .byte $19,$06,$05,$EE                   ; 음 25, 길이 6틱, 게이트 5, 음량 238
    .byte $1B,$06,$05,$EE                   ; 음 27, 길이 6틱, 게이트 5, 음량 238
    .byte $FE                               ; 재시작 위치로 점프
    .byte $01,$B8,$01,$FF                   ; 도달하지 않는 나머지
; 소리 번호 $00의 스트림 3. PSG 채널 3, 한 바퀴 3768틱, 처음 24틱 뒤부터 반복. 악기 1,8,16,17,25.
song_00_ch3:
    .byte $C0,$03                           ; 스트림 머리: PSG 채널 
    .byte $B0,$FD                           ; 효과 없음
    .byte $17,$18,$18,$00                   ; 음 23, 길이 24틱, 게이트 24, 음량 0
    .byte $FD,$01                           ; 재시작 위치 지정
    .byte $C0,$10                           ; 악기
    .byte $22,$C0,$BF,$EE                   ; 음 34, 길이 192틱, 게이트 191, 음량 238
    .byte $25,$C0,$BF,$EE                   ; 음 37, 길이 192틱, 게이트 191, 음량 238
    .byte $C0,$11                           ; 악기
    .byte $2B,$01,$01,$EE                   ; 음 43, 길이 1틱, 게이트 1, 음량 238
    .byte $2C,$01,$01,$EE                   ; 음 44, 길이 1틱, 게이트 1, 음량 238
    .byte $2D,$01,$01,$EE                   ; 음 45, 길이 1틱, 게이트 1, 음량 238
    .byte $2E,$01,$01,$EE                   ; 음 46, 길이 1틱, 게이트 1, 음량 238
    .byte $2F,$01,$01,$EE                   ; 음 47, 길이 1틱, 게이트 1, 음량 238
    .byte $30,$01,$01,$EE                   ; 음 48, 길이 1틱, 게이트 1, 음량 238
    .byte $31,$06,$06,$EE                   ; 음 49, 길이 6틱, 게이트 6, 음량 238
    .byte $33,$0C,$0C,$EE                   ; 음 51, 길이 12틱, 게이트 12, 음량 238
    .byte $31,$06,$06,$EE                   ; 음 49, 길이 6틱, 게이트 6, 음량 238
    .byte $33,$0C,$0C,$EE                   ; 음 51, 길이 12틱, 게이트 12, 음량 238
    .byte $31,$06,$06,$EE                   ; 음 49, 길이 6틱, 게이트 6, 음량 238
    .byte $33,$30,$30,$EE                   ; 음 51, 길이 48틱, 게이트 48, 음량 238
    .byte $36,$06,$06,$EE                   ; 음 54, 길이 6틱, 게이트 6, 음량 238
    .byte $38,$06,$06,$EE                   ; 음 56, 길이 6틱, 게이트 6, 음량 238
    .byte $A0,$03                           ; 반복
    .byte $38,$10,$06,$EE                   ; 음 56, 길이 16틱, 게이트 6, 음량 238
    .byte $A8,$10                           ; 반복
    .byte $38,$06,$06,$EE                   ; 음 56, 길이 6틱, 게이트 6, 음량 238
    .byte $3A,$72,$72,$EE                   ; 음 58, 길이 114틱, 게이트 114, 음량 238
    .byte $39,$01,$01,$EE                   ; 음 57, 길이 1틱, 게이트 1, 음량 238
    .byte $38,$01,$01,$EE                   ; 음 56, 길이 1틱, 게이트 1, 음량 238
    .byte $37,$01,$01,$EE                   ; 음 55, 길이 1틱, 게이트 1, 음량 238
    .byte $36,$01,$01,$EE                   ; 음 54, 길이 1틱, 게이트 1, 음량 238
    .byte $35,$01,$01,$EE                   ; 음 53, 길이 1틱, 게이트 1, 음량 238
    .byte $34,$01,$01,$EE                   ; 음 52, 길이 1틱, 게이트 1, 음량 238
    .byte $33,$01,$01,$EE                   ; 음 51, 길이 1틱, 게이트 1, 음량 238
    .byte $32,$01,$01,$EE                   ; 음 50, 길이 1틱, 게이트 1, 음량 238
    .byte $31,$01,$01,$EE                   ; 음 49, 길이 1틱, 게이트 1, 음량 238
    .byte $30,$01,$01,$EE                   ; 음 48, 길이 1틱, 게이트 1, 음량 238
    .byte $2F,$01,$01,$EE                   ; 음 47, 길이 1틱, 게이트 1, 음량 238
    .byte $2E,$01,$01,$EE                   ; 음 46, 길이 1틱, 게이트 1, 음량 238
    .byte $C0,$08                           ; 악기
    .byte $A0,$03                           ; 반복
    .byte $3D,$06,$06,$EE                   ; 음 61, 길이 6틱, 게이트 6, 음량 238
    .byte $A8,$06                           ; 반복
    .byte $3A,$06,$06,$EE                   ; 음 58, 길이 6틱, 게이트 6, 음량 238
    .byte $A0,$03                           ; 반복
    .byte $3D,$06,$06,$AA                   ; 음 61, 길이 6틱, 게이트 6, 음량 170
    .byte $A8,$06                           ; 반복
    .byte $3A,$06,$06,$AA                   ; 음 58, 길이 6틱, 게이트 6, 음량 170
    .byte $C0,$11                           ; 악기
    .byte $A0,$06                           ; 반복
    .byte $3A,$04,$04,$EE                   ; 음 58, 길이 4틱, 게이트 4, 음량 238
    .byte $38,$04,$04,$EE                   ; 음 56, 길이 4틱, 게이트 4, 음량 238
    .byte $36,$04,$04,$EE                   ; 음 54, 길이 4틱, 게이트 4, 음량 238
    .byte $33,$04,$04,$EE                   ; 음 51, 길이 4틱, 게이트 4, 음량 238
    .byte $A8,$04                           ; 반복
    .byte $3D,$06,$05,$EE                   ; 음 61, 길이 6틱, 게이트 5, 음량 238
    .byte $3F,$4E,$4E,$EE                   ; 음 63, 길이 78틱, 게이트 78, 음량 238
    .byte $3E,$01,$01,$EE                   ; 음 62, 길이 1틱, 게이트 1, 음량 238
    .byte $3D,$01,$01,$EE                   ; 음 61, 길이 1틱, 게이트 1, 음량 238
    .byte $3C,$01,$01,$EE                   ; 음 60, 길이 1틱, 게이트 1, 음량 238
    .byte $3B,$01,$01,$EE                   ; 음 59, 길이 1틱, 게이트 1, 음량 238
    .byte $3A,$01,$01,$EE                   ; 음 58, 길이 1틱, 게이트 1, 음량 238
    .byte $39,$01,$01,$EE                   ; 음 57, 길이 1틱, 게이트 1, 음량 238
    .byte $38,$01,$01,$EE                   ; 음 56, 길이 1틱, 게이트 1, 음량 238
    .byte $37,$01,$01,$EE                   ; 음 55, 길이 1틱, 게이트 1, 음량 238
    .byte $36,$01,$01,$EE                   ; 음 54, 길이 1틱, 게이트 1, 음량 238
    .byte $35,$01,$01,$EE                   ; 음 53, 길이 1틱, 게이트 1, 음량 238
    .byte $34,$01,$01,$EE                   ; 음 52, 길이 1틱, 게이트 1, 음량 238
    .byte $33,$01,$01,$EE                   ; 음 51, 길이 1틱, 게이트 1, 음량 238
    .byte $C0,$08                           ; 악기
    .byte $A0,$03                           ; 반복
    .byte $3D,$06,$06,$EE                   ; 음 61, 길이 6틱, 게이트 6, 음량 238
    .byte $A8,$06                           ; 반복
    .byte $3A,$06,$06,$EE                   ; 음 58, 길이 6틱, 게이트 6, 음량 238
    .byte $C0,$11                           ; 악기
    .byte $25,$04,$04,$EE                   ; 음 37, 길이 4틱, 게이트 4, 음량 238
    .byte $22,$04,$04,$EE                   ; 음 34, 길이 4틱, 게이트 4, 음량 238
    .byte $25,$04,$04,$EE                   ; 음 37, 길이 4틱, 게이트 4, 음량 238
    .byte $27,$04,$04,$EE                   ; 음 39, 길이 4틱, 게이트 4, 음량 238
    .byte $2A,$04,$04,$EE                   ; 음 42, 길이 4틱, 게이트 4, 음량 238
    .byte $27,$04,$04,$EE                   ; 음 39, 길이 4틱, 게이트 4, 음량 238
    .byte $2A,$04,$04,$EE                   ; 음 42, 길이 4틱, 게이트 4, 음량 238
    .byte $2C,$04,$04,$EE                   ; 음 44, 길이 4틱, 게이트 4, 음량 238
    .byte $2E,$04,$04,$EE                   ; 음 46, 길이 4틱, 게이트 4, 음량 238
    .byte $2C,$04,$04,$EE                   ; 음 44, 길이 4틱, 게이트 4, 음량 238
    .byte $2E,$04,$04,$EE                   ; 음 46, 길이 4틱, 게이트 4, 음량 238
    .byte $31,$04,$04,$EE                   ; 음 49, 길이 4틱, 게이트 4, 음량 238
    .byte $33,$04,$04,$EE                   ; 음 51, 길이 4틱, 게이트 4, 음량 238
    .byte $31,$04,$04,$EE                   ; 음 49, 길이 4틱, 게이트 4, 음량 238
    .byte $33,$04,$04,$EE                   ; 음 51, 길이 4틱, 게이트 4, 음량 238
    .byte $36,$04,$04,$EE                   ; 음 54, 길이 4틱, 게이트 4, 음량 238
    .byte $38,$04,$04,$EE                   ; 음 56, 길이 4틱, 게이트 4, 음량 238
    .byte $36,$04,$04,$EE                   ; 음 54, 길이 4틱, 게이트 4, 음량 238
    .byte $38,$04,$04,$EE                   ; 음 56, 길이 4틱, 게이트 4, 음량 238
    .byte $3A,$04,$04,$EE                   ; 음 58, 길이 4틱, 게이트 4, 음량 238
    .byte $3D,$04,$04,$EE                   ; 음 61, 길이 4틱, 게이트 4, 음량 238
    .byte $3A,$04,$04,$EE                   ; 음 58, 길이 4틱, 게이트 4, 음량 238
    .byte $3D,$04,$04,$EE                   ; 음 61, 길이 4틱, 게이트 4, 음량 238
    .byte $3F,$04,$04,$EE                   ; 음 63, 길이 4틱, 게이트 4, 음량 238
    .byte $44,$03,$03,$EE                   ; 음 68, 길이 3틱, 게이트 3, 음량 238
    .byte $45,$03,$03,$EE                   ; 음 69, 길이 3틱, 게이트 3, 음량 238
    .byte $46,$36,$36,$EE                   ; 음 70, 길이 54틱, 게이트 54, 음량 238
    .byte $3E,$01,$01,$EE                   ; 음 62, 길이 1틱, 게이트 1, 음량 238
    .byte $3D,$01,$01,$EE                   ; 음 61, 길이 1틱, 게이트 1, 음량 238
    .byte $3C,$01,$01,$EE                   ; 음 60, 길이 1틱, 게이트 1, 음량 238
    .byte $3B,$01,$01,$EE                   ; 음 59, 길이 1틱, 게이트 1, 음량 238
    .byte $3A,$01,$01,$EE                   ; 음 58, 길이 1틱, 게이트 1, 음량 238
    .byte $39,$01,$01,$EE                   ; 음 57, 길이 1틱, 게이트 1, 음량 238
    .byte $38,$01,$01,$EE                   ; 음 56, 길이 1틱, 게이트 1, 음량 238
    .byte $37,$01,$01,$EE                   ; 음 55, 길이 1틱, 게이트 1, 음량 238
    .byte $36,$01,$01,$EE                   ; 음 54, 길이 1틱, 게이트 1, 음량 238
    .byte $35,$01,$01,$EE                   ; 음 53, 길이 1틱, 게이트 1, 음량 238
    .byte $34,$01,$01,$EE                   ; 음 52, 길이 1틱, 게이트 1, 음량 238
    .byte $33,$01,$01,$EE                   ; 음 51, 길이 1틱, 게이트 1, 음량 238
    .byte $C0,$08                           ; 악기
    .byte $A0,$03                           ; 반복
    .byte $3D,$06,$06,$EE                   ; 음 61, 길이 6틱, 게이트 6, 음량 238
    .byte $A8,$06                           ; 반복
    .byte $3A,$06,$06,$EE                   ; 음 58, 길이 6틱, 게이트 6, 음량 238
    .byte $A0,$03                           ; 반복
    .byte $3D,$06,$06,$AA                   ; 음 61, 길이 6틱, 게이트 6, 음량 170
    .byte $A8,$06                           ; 반복
    .byte $3A,$06,$06,$AA                   ; 음 58, 길이 6틱, 게이트 6, 음량 170
    .byte $3F,$06,$06,$EE                   ; 음 63, 길이 6틱, 게이트 6, 음량 238
    .byte $3D,$06,$06,$EE                   ; 음 61, 길이 6틱, 게이트 6, 음량 238
    .byte $3A,$06,$06,$EE                   ; 음 58, 길이 6틱, 게이트 6, 음량 238
    .byte $3D,$12,$12,$EE                   ; 음 61, 길이 18틱, 게이트 18, 음량 238
    .byte $3F,$0C,$0C,$EE                   ; 음 63, 길이 12틱, 게이트 12, 음량 238
    .byte $3F,$06,$06,$AA                   ; 음 63, 길이 6틱, 게이트 6, 음량 170
    .byte $3D,$06,$06,$AA                   ; 음 61, 길이 6틱, 게이트 6, 음량 170
    .byte $3A,$06,$06,$AA                   ; 음 58, 길이 6틱, 게이트 6, 음량 170
    .byte $3D,$12,$12,$99                   ; 음 61, 길이 18틱, 게이트 18, 음량 153
    .byte $3F,$0C,$0C,$99                   ; 음 63, 길이 12틱, 게이트 12, 음량 153
    .byte $44,$03,$03,$EE                   ; 음 68, 길이 3틱, 게이트 3, 음량 238
    .byte $45,$03,$03,$EE                   ; 음 69, 길이 3틱, 게이트 3, 음량 238
    .byte $46,$06,$06,$EE                   ; 음 70, 길이 6틱, 게이트 6, 음량 238
    .byte $42,$0C,$0C,$EE                   ; 음 66, 길이 12틱, 게이트 12, 음량 238
    .byte $44,$06,$06,$EE                   ; 음 68, 길이 6틱, 게이트 6, 음량 238
    .byte $42,$12,$12,$EE                   ; 음 66, 길이 18틱, 게이트 18, 음량 238
    .byte $44,$03,$03,$AA                   ; 음 68, 길이 3틱, 게이트 3, 음량 170
    .byte $45,$03,$03,$AA                   ; 음 69, 길이 3틱, 게이트 3, 음량 170
    .byte $46,$06,$06,$AA                   ; 음 70, 길이 6틱, 게이트 6, 음량 170
    .byte $42,$0C,$0C,$99                   ; 음 66, 길이 12틱, 게이트 12, 음량 153
    .byte $44,$06,$06,$99                   ; 음 68, 길이 6틱, 게이트 6, 음량 153
    .byte $42,$12,$12,$99                   ; 음 66, 길이 18틱, 게이트 18, 음량 153
    .byte $3F,$06,$06,$EE                   ; 음 63, 길이 6틱, 게이트 6, 음량 238
    .byte $3D,$06,$06,$EE                   ; 음 61, 길이 6틱, 게이트 6, 음량 238
    .byte $3A,$06,$06,$EE                   ; 음 58, 길이 6틱, 게이트 6, 음량 238
    .byte $3D,$12,$12,$EE                   ; 음 61, 길이 18틱, 게이트 18, 음량 238
    .byte $3F,$0C,$0C,$EE                   ; 음 63, 길이 12틱, 게이트 12, 음량 238
    .byte $3F,$06,$06,$AA                   ; 음 63, 길이 6틱, 게이트 6, 음량 170
    .byte $3D,$06,$06,$AA                   ; 음 61, 길이 6틱, 게이트 6, 음량 170
    .byte $3A,$06,$06,$AA                   ; 음 58, 길이 6틱, 게이트 6, 음량 170
    .byte $3D,$12,$12,$99                   ; 음 61, 길이 18틱, 게이트 18, 음량 153
    .byte $3F,$0C,$0C,$99                   ; 음 63, 길이 12틱, 게이트 12, 음량 153
    .byte $3A,$01,$01,$00                   ; 음 58, 길이 1틱, 게이트 1, 음량 0
    .byte $3F,$06,$06,$EE                   ; 음 63, 길이 6틱, 게이트 6, 음량 238
    .byte $3D,$06,$06,$EE                   ; 음 61, 길이 6틱, 게이트 6, 음량 238
    .byte $3A,$06,$06,$EE                   ; 음 58, 길이 6틱, 게이트 6, 음량 238
    .byte $38,$05,$05,$EE                   ; 음 56, 길이 5틱, 게이트 5, 음량 238
    .byte $36,$0C,$0C,$EE                   ; 음 54, 길이 12틱, 게이트 12, 음량 238
    .byte $33,$0C,$0C,$EE                   ; 음 51, 길이 12틱, 게이트 12, 음량 238
    .byte $3F,$06,$06,$AA                   ; 음 63, 길이 6틱, 게이트 6, 음량 170
    .byte $3D,$06,$06,$AA                   ; 음 61, 길이 6틱, 게이트 6, 음량 170
    .byte $3A,$06,$06,$AA                   ; 음 58, 길이 6틱, 게이트 6, 음량 170
    .byte $38,$06,$06,$99                   ; 음 56, 길이 6틱, 게이트 6, 음량 153
    .byte $36,$0C,$0C,$99                   ; 음 54, 길이 12틱, 게이트 12, 음량 153
    .byte $33,$0C,$0C,$99                   ; 음 51, 길이 12틱, 게이트 12, 음량 153
    .byte $3F,$06,$06,$EE                   ; 음 63, 길이 6틱, 게이트 6, 음량 238
    .byte $3D,$06,$06,$EE                   ; 음 61, 길이 6틱, 게이트 6, 음량 238
    .byte $3A,$06,$06,$EE                   ; 음 58, 길이 6틱, 게이트 6, 음량 238
    .byte $3D,$12,$12,$EE                   ; 음 61, 길이 18틱, 게이트 18, 음량 238
    .byte $3F,$0C,$0C,$EE                   ; 음 63, 길이 12틱, 게이트 12, 음량 238
    .byte $3F,$06,$06,$AA                   ; 음 63, 길이 6틱, 게이트 6, 음량 170
    .byte $3D,$06,$06,$AA                   ; 음 61, 길이 6틱, 게이트 6, 음량 170
    .byte $3A,$06,$06,$AA                   ; 음 58, 길이 6틱, 게이트 6, 음량 170
    .byte $3D,$12,$12,$99                   ; 음 61, 길이 18틱, 게이트 18, 음량 153
    .byte $3F,$0C,$0C,$99                   ; 음 63, 길이 12틱, 게이트 12, 음량 153
    .byte $44,$03,$03,$EE                   ; 음 68, 길이 3틱, 게이트 3, 음량 238
    .byte $45,$03,$03,$EE                   ; 음 69, 길이 3틱, 게이트 3, 음량 238
    .byte $46,$06,$06,$EE                   ; 음 70, 길이 6틱, 게이트 6, 음량 238
    .byte $42,$0C,$0C,$EE                   ; 음 66, 길이 12틱, 게이트 12, 음량 238
    .byte $44,$06,$06,$EE                   ; 음 68, 길이 6틱, 게이트 6, 음량 238
    .byte $42,$12,$12,$EE                   ; 음 66, 길이 18틱, 게이트 18, 음량 238
    .byte $44,$03,$03,$AA                   ; 음 68, 길이 3틱, 게이트 3, 음량 170
    .byte $45,$03,$03,$AA                   ; 음 69, 길이 3틱, 게이트 3, 음량 170
    .byte $46,$06,$06,$AA                   ; 음 70, 길이 6틱, 게이트 6, 음량 170
    .byte $42,$0C,$0C,$99                   ; 음 66, 길이 12틱, 게이트 12, 음량 153
    .byte $44,$06,$06,$99                   ; 음 68, 길이 6틱, 게이트 6, 음량 153
    .byte $42,$12,$12,$99                   ; 음 66, 길이 18틱, 게이트 18, 음량 153
    .byte $3F,$06,$06,$EE                   ; 음 63, 길이 6틱, 게이트 6, 음량 238
    .byte $3D,$06,$06,$EE                   ; 음 61, 길이 6틱, 게이트 6, 음량 238
    .byte $3A,$06,$06,$EE                   ; 음 58, 길이 6틱, 게이트 6, 음량 238
    .byte $3D,$12,$12,$EE                   ; 음 61, 길이 18틱, 게이트 18, 음량 238
    .byte $3F,$0C,$0C,$EE                   ; 음 63, 길이 12틱, 게이트 12, 음량 238
    .byte $3F,$06,$06,$AA                   ; 음 63, 길이 6틱, 게이트 6, 음량 170
    .byte $3D,$06,$06,$AA                   ; 음 61, 길이 6틱, 게이트 6, 음량 170
    .byte $3A,$06,$06,$AA                   ; 음 58, 길이 6틱, 게이트 6, 음량 170
    .byte $3D,$12,$12,$99                   ; 음 61, 길이 18틱, 게이트 18, 음량 153
    .byte $3F,$0C,$0C,$99                   ; 음 63, 길이 12틱, 게이트 12, 음량 153
    .byte $3F,$04,$02,$EE                   ; 음 63, 길이 4틱, 게이트 2, 음량 238
    .byte $3E,$04,$02,$EE                   ; 음 62, 길이 4틱, 게이트 2, 음량 238
    .byte $3D,$04,$02,$EE                   ; 음 61, 길이 4틱, 게이트 2, 음량 238
    .byte $3A,$04,$02,$EE                   ; 음 58, 길이 4틱, 게이트 2, 음량 238
    .byte $39,$04,$02,$EE                   ; 음 57, 길이 4틱, 게이트 2, 음량 238
    .byte $38,$04,$02,$EE                   ; 음 56, 길이 4틱, 게이트 2, 음량 238
    .byte $36,$0C,$0C,$EE                   ; 음 54, 길이 12틱, 게이트 12, 음량 238
    .byte $33,$0C,$0C,$EE                   ; 음 51, 길이 12틱, 게이트 12, 음량 238
    .byte $3F,$04,$02,$AA                   ; 음 63, 길이 4틱, 게이트 2, 음량 170
    .byte $3E,$04,$02,$AA                   ; 음 62, 길이 4틱, 게이트 2, 음량 170
    .byte $3D,$04,$02,$AA                   ; 음 61, 길이 4틱, 게이트 2, 음량 170
    .byte $3A,$04,$02,$99                   ; 음 58, 길이 4틱, 게이트 2, 음량 153
    .byte $39,$04,$02,$99                   ; 음 57, 길이 4틱, 게이트 2, 음량 153
    .byte $38,$04,$02,$99                   ; 음 56, 길이 4틱, 게이트 2, 음량 153
    .byte $36,$0C,$0C,$99                   ; 음 54, 길이 12틱, 게이트 12, 음량 153
    .byte $33,$0C,$0C,$88                   ; 음 51, 길이 12틱, 게이트 12, 음량 136
    .byte $C0,$19                           ; 악기
    .byte $A0,$0B                           ; 반복
    .byte $2E,$04,$04,$EE                   ; 음 46, 길이 4틱, 게이트 4, 음량 238
    .byte $31,$04,$04,$EE                   ; 음 49, 길이 4틱, 게이트 4, 음량 238
    .byte $A8,$04                           ; 반복
    .byte $29,$01,$01,$EE                   ; 음 41, 길이 1틱, 게이트 1, 음량 238
    .byte $2A,$01,$01,$EE                   ; 음 42, 길이 1틱, 게이트 1, 음량 238
    .byte $2B,$01,$01,$EE                   ; 음 43, 길이 1틱, 게이트 1, 음량 238
    .byte $2C,$01,$01,$EE                   ; 음 44, 길이 1틱, 게이트 1, 음량 238
    .byte $2D,$01,$01,$EE                   ; 음 45, 길이 1틱, 게이트 1, 음량 238
    .byte $2E,$01,$01,$EE                   ; 음 46, 길이 1틱, 게이트 1, 음량 238
    .byte $2F,$01,$01,$EE                   ; 음 47, 길이 1틱, 게이트 1, 음량 238
    .byte $30,$01,$01,$EE                   ; 음 48, 길이 1틱, 게이트 1, 음량 238
    .byte $31,$03,$03,$EE                   ; 음 49, 길이 3틱, 게이트 3, 음량 238
    .byte $32,$03,$03,$EE                   ; 음 50, 길이 3틱, 게이트 3, 음량 238
    .byte $33,$36,$36,$EE                   ; 음 51, 길이 54틱, 게이트 54, 음량 238
    .byte $32,$01,$01,$EE                   ; 음 50, 길이 1틱, 게이트 1, 음량 238
    .byte $31,$01,$01,$EE                   ; 음 49, 길이 1틱, 게이트 1, 음량 238
    .byte $30,$01,$01,$EE                   ; 음 48, 길이 1틱, 게이트 1, 음량 238
    .byte $2F,$01,$01,$EE                   ; 음 47, 길이 1틱, 게이트 1, 음량 238
    .byte $2E,$01,$01,$EE                   ; 음 46, 길이 1틱, 게이트 1, 음량 238
    .byte $2D,$01,$01,$EE                   ; 음 45, 길이 1틱, 게이트 1, 음량 238
    .byte $2C,$01,$01,$EE                   ; 음 44, 길이 1틱, 게이트 1, 음량 238
    .byte $2B,$01,$01,$EE                   ; 음 43, 길이 1틱, 게이트 1, 음량 238
    .byte $2A,$01,$01,$EE                   ; 음 42, 길이 1틱, 게이트 1, 음량 238
    .byte $29,$01,$01,$EE                   ; 음 41, 길이 1틱, 게이트 1, 음량 238
    .byte $28,$01,$01,$EE                   ; 음 40, 길이 1틱, 게이트 1, 음량 238
    .byte $27,$01,$01,$EE                   ; 음 39, 길이 1틱, 게이트 1, 음량 238
    .byte $33,$0C,$0C,$AA                   ; 음 51, 길이 12틱, 게이트 12, 음량 170
    .byte $32,$01,$01,$AA                   ; 음 50, 길이 1틱, 게이트 1, 음량 170
    .byte $31,$01,$01,$AA                   ; 음 49, 길이 1틱, 게이트 1, 음량 170
    .byte $30,$01,$01,$AA                   ; 음 48, 길이 1틱, 게이트 1, 음량 170
    .byte $2F,$01,$01,$AA                   ; 음 47, 길이 1틱, 게이트 1, 음량 170
    .byte $2E,$01,$01,$AA                   ; 음 46, 길이 1틱, 게이트 1, 음량 170
    .byte $2D,$01,$01,$AA                   ; 음 45, 길이 1틱, 게이트 1, 음량 170
    .byte $2C,$01,$01,$AA                   ; 음 44, 길이 1틱, 게이트 1, 음량 170
    .byte $2B,$01,$01,$AA                   ; 음 43, 길이 1틱, 게이트 1, 음량 170
    .byte $2A,$01,$01,$AA                   ; 음 42, 길이 1틱, 게이트 1, 음량 170
    .byte $29,$01,$01,$AA                   ; 음 41, 길이 1틱, 게이트 1, 음량 170
    .byte $28,$01,$01,$AA                   ; 음 40, 길이 1틱, 게이트 1, 음량 170
    .byte $27,$01,$01,$AA                   ; 음 39, 길이 1틱, 게이트 1, 음량 170
    .byte $33,$03,$03,$EE                   ; 음 51, 길이 3틱, 게이트 3, 음량 238
    .byte $34,$03,$03,$EE                   ; 음 52, 길이 3틱, 게이트 3, 음량 238
    .byte $35,$36,$36,$EE                   ; 음 53, 길이 54틱, 게이트 54, 음량 238
    .byte $34,$01,$01,$EE                   ; 음 52, 길이 1틱, 게이트 1, 음량 238
    .byte $33,$01,$01,$EE                   ; 음 51, 길이 1틱, 게이트 1, 음량 238
    .byte $32,$01,$01,$EE                   ; 음 50, 길이 1틱, 게이트 1, 음량 238
    .byte $31,$01,$01,$EE                   ; 음 49, 길이 1틱, 게이트 1, 음량 238
    .byte $30,$01,$01,$EE                   ; 음 48, 길이 1틱, 게이트 1, 음량 238
    .byte $2F,$01,$01,$EE                   ; 음 47, 길이 1틱, 게이트 1, 음량 238
    .byte $2E,$01,$01,$EE                   ; 음 46, 길이 1틱, 게이트 1, 음량 238
    .byte $2D,$01,$01,$EE                   ; 음 45, 길이 1틱, 게이트 1, 음량 238
    .byte $2C,$01,$01,$EE                   ; 음 44, 길이 1틱, 게이트 1, 음량 238
    .byte $2B,$01,$01,$EE                   ; 음 43, 길이 1틱, 게이트 1, 음량 238
    .byte $2A,$01,$01,$EE                   ; 음 42, 길이 1틱, 게이트 1, 음량 238
    .byte $29,$01,$01,$EE                   ; 음 41, 길이 1틱, 게이트 1, 음량 238
    .byte $35,$0C,$0C,$AA                   ; 음 53, 길이 12틱, 게이트 12, 음량 170
    .byte $34,$01,$01,$AA                   ; 음 52, 길이 1틱, 게이트 1, 음량 170
    .byte $33,$01,$01,$AA                   ; 음 51, 길이 1틱, 게이트 1, 음량 170
    .byte $32,$01,$01,$AA                   ; 음 50, 길이 1틱, 게이트 1, 음량 170
    .byte $31,$01,$01,$AA                   ; 음 49, 길이 1틱, 게이트 1, 음량 170
    .byte $30,$01,$01,$AA                   ; 음 48, 길이 1틱, 게이트 1, 음량 170
    .byte $2F,$01,$01,$AA                   ; 음 47, 길이 1틱, 게이트 1, 음량 170
    .byte $2E,$01,$01,$AA                   ; 음 46, 길이 1틱, 게이트 1, 음량 170
    .byte $2D,$01,$01,$AA                   ; 음 45, 길이 1틱, 게이트 1, 음량 170
    .byte $2C,$01,$01,$AA                   ; 음 44, 길이 1틱, 게이트 1, 음량 170
    .byte $2B,$01,$01,$AA                   ; 음 43, 길이 1틱, 게이트 1, 음량 170
    .byte $2A,$01,$01,$AA                   ; 음 42, 길이 1틱, 게이트 1, 음량 170
    .byte $29,$01,$01,$AA                   ; 음 41, 길이 1틱, 게이트 1, 음량 170
    .byte $03,$10,$10,$EE                   ; 음 3, 길이 16틱, 게이트 16, 음량 238
    .byte $0F,$10,$10,$EE                   ; 음 15, 길이 16틱, 게이트 16, 음량 238
    .byte $12,$10,$10,$EE                   ; 음 18, 길이 16틱, 게이트 16, 음량 238
    .byte $16,$10,$10,$EE                   ; 음 22, 길이 16틱, 게이트 16, 음량 238
    .byte $19,$10,$10,$EE                   ; 음 25, 길이 16틱, 게이트 16, 음량 238
    .byte $1B,$10,$10,$EE                   ; 음 27, 길이 16틱, 게이트 16, 음량 238
    .byte $1E,$10,$10,$EE                   ; 음 30, 길이 16틱, 게이트 16, 음량 238
    .byte $20,$10,$10,$EE                   ; 음 32, 길이 16틱, 게이트 16, 음량 238
    .byte $22,$10,$10,$EE                   ; 음 34, 길이 16틱, 게이트 16, 음량 238
    .byte $25,$10,$10,$EE                   ; 음 37, 길이 16틱, 게이트 16, 음량 238
    .byte $27,$10,$10,$EE                   ; 음 39, 길이 16틱, 게이트 16, 음량 238
    .byte $2A,$10,$10,$EE                   ; 음 42, 길이 16틱, 게이트 16, 음량 238
    .byte $25,$03,$03,$EE                   ; 음 37, 길이 3틱, 게이트 3, 음량 238
    .byte $26,$03,$03,$EE                   ; 음 38, 길이 3틱, 게이트 3, 음량 238
    .byte $27,$5A,$5A,$EE                   ; 음 39, 길이 90틱, 게이트 90, 음량 238
    .byte $27,$18,$18,$AA                   ; 음 39, 길이 24틱, 게이트 24, 음량 170
    .byte $03,$18,$18,$EE                   ; 음 3, 길이 24틱, 게이트 24, 음량 238
    .byte $0F,$01,$01,$EE                   ; 음 15, 길이 1틱, 게이트 1, 음량 238
    .byte $0E,$01,$01,$EE                   ; 음 14, 길이 1틱, 게이트 1, 음량 238
    .byte $0D,$01,$01,$EE                   ; 음 13, 길이 1틱, 게이트 1, 음량 238
    .byte $0C,$01,$01,$EE                   ; 음 12, 길이 1틱, 게이트 1, 음량 238
    .byte $0B,$01,$01,$EE                   ; 음 11, 길이 1틱, 게이트 1, 음량 238
    .byte $0A,$01,$01,$EE                   ; 음 10, 길이 1틱, 게이트 1, 음량 238
    .byte $09,$01,$01,$EE                   ; 음 9, 길이 1틱, 게이트 1, 음량 238
    .byte $0A,$01,$01,$EE                   ; 음 10, 길이 1틱, 게이트 1, 음량 238
    .byte $0B,$01,$01,$EE                   ; 음 11, 길이 1틱, 게이트 1, 음량 238
    .byte $0C,$01,$01,$EE                   ; 음 12, 길이 1틱, 게이트 1, 음량 238
    .byte $0D,$01,$01,$EE                   ; 음 13, 길이 1틱, 게이트 1, 음량 238
    .byte $0E,$01,$01,$EE                   ; 음 14, 길이 1틱, 게이트 1, 음량 238
    .byte $0F,$01,$01,$EE                   ; 음 15, 길이 1틱, 게이트 1, 음량 238
    .byte $10,$01,$01,$EE                   ; 음 16, 길이 1틱, 게이트 1, 음량 238
    .byte $11,$01,$01,$EE                   ; 음 17, 길이 1틱, 게이트 1, 음량 238
    .byte $12,$01,$01,$EE                   ; 음 18, 길이 1틱, 게이트 1, 음량 238
    .byte $13,$01,$01,$EE                   ; 음 19, 길이 1틱, 게이트 1, 음량 238
    .byte $14,$01,$01,$EE                   ; 음 20, 길이 1틱, 게이트 1, 음량 238
    .byte $15,$01,$01,$EE                   ; 음 21, 길이 1틱, 게이트 1, 음량 238
    .byte $16,$01,$01,$EE                   ; 음 22, 길이 1틱, 게이트 1, 음량 238
    .byte $17,$01,$01,$EE                   ; 음 23, 길이 1틱, 게이트 1, 음량 238
    .byte $18,$01,$01,$EE                   ; 음 24, 길이 1틱, 게이트 1, 음량 238
    .byte $19,$01,$01,$EE                   ; 음 25, 길이 1틱, 게이트 1, 음량 238
    .byte $1A,$01,$01,$EE                   ; 음 26, 길이 1틱, 게이트 1, 음량 238
    .byte $1B,$01,$01,$EE                   ; 음 27, 길이 1틱, 게이트 1, 음량 238
    .byte $1C,$01,$01,$EE                   ; 음 28, 길이 1틱, 게이트 1, 음량 238
    .byte $1D,$01,$01,$EE                   ; 음 29, 길이 1틱, 게이트 1, 음량 238
    .byte $1E,$01,$01,$EE                   ; 음 30, 길이 1틱, 게이트 1, 음량 238
    .byte $1F,$01,$01,$EE                   ; 음 31, 길이 1틱, 게이트 1, 음량 238
    .byte $20,$01,$01,$EE                   ; 음 32, 길이 1틱, 게이트 1, 음량 238
    .byte $21,$01,$01,$EE                   ; 음 33, 길이 1틱, 게이트 1, 음량 238
    .byte $22,$01,$01,$EE                   ; 음 34, 길이 1틱, 게이트 1, 음량 238
    .byte $23,$01,$01,$EE                   ; 음 35, 길이 1틱, 게이트 1, 음량 238
    .byte $24,$01,$01,$EE                   ; 음 36, 길이 1틱, 게이트 1, 음량 238
    .byte $25,$01,$01,$EE                   ; 음 37, 길이 1틱, 게이트 1, 음량 238
    .byte $26,$01,$01,$EE                   ; 음 38, 길이 1틱, 게이트 1, 음량 238
    .byte $27,$01,$01,$EE                   ; 음 39, 길이 1틱, 게이트 1, 음량 238
    .byte $28,$01,$01,$EE                   ; 음 40, 길이 1틱, 게이트 1, 음량 238
    .byte $29,$01,$01,$EE                   ; 음 41, 길이 1틱, 게이트 1, 음량 238
    .byte $2A,$01,$01,$EE                   ; 음 42, 길이 1틱, 게이트 1, 음량 238
    .byte $2B,$01,$01,$EE                   ; 음 43, 길이 1틱, 게이트 1, 음량 238
    .byte $2C,$01,$01,$EE                   ; 음 44, 길이 1틱, 게이트 1, 음량 238
    .byte $2D,$01,$01,$EE                   ; 음 45, 길이 1틱, 게이트 1, 음량 238
    .byte $2E,$01,$01,$EE                   ; 음 46, 길이 1틱, 게이트 1, 음량 238
    .byte $2F,$01,$01,$EE                   ; 음 47, 길이 1틱, 게이트 1, 음량 238
    .byte $30,$01,$01,$EE                   ; 음 48, 길이 1틱, 게이트 1, 음량 238
    .byte $31,$01,$01,$EE                   ; 음 49, 길이 1틱, 게이트 1, 음량 238
    .byte $32,$01,$01,$EE                   ; 음 50, 길이 1틱, 게이트 1, 음량 238
    .byte $C0,$01                           ; 악기
    .byte $A0,$06                           ; 반복
    .byte $33,$04,$04,$FF                   ; 음 51, 길이 4틱, 게이트 4, 음량 255
    .byte $36,$04,$05,$FF                   ; 음 54, 길이 4틱, 게이트 5, 음량 255
    .byte $3A,$04,$05,$EE                   ; 음 58, 길이 4틱, 게이트 5, 음량 238
    .byte $36,$04,$04,$EE                   ; 음 54, 길이 4틱, 게이트 4, 음량 238
    .byte $A8,$04                           ; 반복
    .byte $A0,$06                           ; 반복
    .byte $33,$04,$04,$FF                   ; 음 51, 길이 4틱, 게이트 4, 음량 255
    .byte $36,$04,$05,$FF                   ; 음 54, 길이 4틱, 게이트 5, 음량 255
    .byte $3B,$04,$05,$EE                   ; 음 59, 길이 4틱, 게이트 5, 음량 238
    .byte $36,$04,$04,$EE                   ; 음 54, 길이 4틱, 게이트 4, 음량 238
    .byte $A8,$04                           ; 반복
    .byte $A0,$05                           ; 반복
    .byte $35,$04,$04,$EE                   ; 음 53, 길이 4틱, 게이트 4, 음량 238
    .byte $38,$04,$05,$EE                   ; 음 56, 길이 4틱, 게이트 5, 음량 238
    .byte $3D,$04,$05,$EE                   ; 음 61, 길이 4틱, 게이트 5, 음량 238
    .byte $38,$04,$04,$EE                   ; 음 56, 길이 4틱, 게이트 4, 음량 238
    .byte $A8,$04                           ; 반복
    .byte $35,$04,$04,$EE                   ; 음 53, 길이 4틱, 게이트 4, 음량 238
    .byte $38,$04,$04,$EE                   ; 음 56, 길이 4틱, 게이트 4, 음량 238
    .byte $C0,$19                           ; 악기
    .byte $29,$01,$01,$EE                   ; 음 41, 길이 1틱, 게이트 1, 음량 238
    .byte $2A,$01,$01,$EE                   ; 음 42, 길이 1틱, 게이트 1, 음량 238
    .byte $2B,$01,$01,$EE                   ; 음 43, 길이 1틱, 게이트 1, 음량 238
    .byte $2C,$01,$01,$EE                   ; 음 44, 길이 1틱, 게이트 1, 음량 238
    .byte $2D,$01,$01,$EE                   ; 음 45, 길이 1틱, 게이트 1, 음량 238
    .byte $2E,$01,$01,$EE                   ; 음 46, 길이 1틱, 게이트 1, 음량 238
    .byte $2F,$01,$01,$EE                   ; 음 47, 길이 1틱, 게이트 1, 음량 238
    .byte $30,$01,$01,$EE                   ; 음 48, 길이 1틱, 게이트 1, 음량 238
    .byte $31,$03,$03,$EE                   ; 음 49, 길이 3틱, 게이트 3, 음량 238
    .byte $32,$03,$03,$EE                   ; 음 50, 길이 3틱, 게이트 3, 음량 238
    .byte $33,$36,$36,$EE                   ; 음 51, 길이 54틱, 게이트 54, 음량 238
    .byte $32,$01,$01,$EE                   ; 음 50, 길이 1틱, 게이트 1, 음량 238
    .byte $31,$01,$01,$EE                   ; 음 49, 길이 1틱, 게이트 1, 음량 238
    .byte $30,$01,$01,$EE                   ; 음 48, 길이 1틱, 게이트 1, 음량 238
    .byte $2F,$01,$01,$EE                   ; 음 47, 길이 1틱, 게이트 1, 음량 238
    .byte $2E,$01,$01,$EE                   ; 음 46, 길이 1틱, 게이트 1, 음량 238
    .byte $2D,$01,$01,$EE                   ; 음 45, 길이 1틱, 게이트 1, 음량 238
    .byte $2C,$01,$01,$EE                   ; 음 44, 길이 1틱, 게이트 1, 음량 238
    .byte $2B,$01,$01,$EE                   ; 음 43, 길이 1틱, 게이트 1, 음량 238
    .byte $2A,$01,$01,$EE                   ; 음 42, 길이 1틱, 게이트 1, 음량 238
    .byte $29,$01,$01,$EE                   ; 음 41, 길이 1틱, 게이트 1, 음량 238
    .byte $28,$01,$01,$EE                   ; 음 40, 길이 1틱, 게이트 1, 음량 238
    .byte $27,$01,$01,$EE                   ; 음 39, 길이 1틱, 게이트 1, 음량 238
    .byte $33,$0C,$0C,$AA                   ; 음 51, 길이 12틱, 게이트 12, 음량 170
    .byte $32,$01,$01,$AA                   ; 음 50, 길이 1틱, 게이트 1, 음량 170
    .byte $31,$01,$01,$AA                   ; 음 49, 길이 1틱, 게이트 1, 음량 170
    .byte $30,$01,$01,$AA                   ; 음 48, 길이 1틱, 게이트 1, 음량 170
    .byte $2F,$01,$01,$AA                   ; 음 47, 길이 1틱, 게이트 1, 음량 170
    .byte $2E,$01,$01,$AA                   ; 음 46, 길이 1틱, 게이트 1, 음량 170
    .byte $2D,$01,$01,$AA                   ; 음 45, 길이 1틱, 게이트 1, 음량 170
    .byte $2C,$01,$01,$AA                   ; 음 44, 길이 1틱, 게이트 1, 음량 170
    .byte $2B,$01,$01,$AA                   ; 음 43, 길이 1틱, 게이트 1, 음량 170
    .byte $2A,$01,$01,$AA                   ; 음 42, 길이 1틱, 게이트 1, 음량 170
    .byte $29,$01,$01,$AA                   ; 음 41, 길이 1틱, 게이트 1, 음량 170
    .byte $28,$01,$01,$AA                   ; 음 40, 길이 1틱, 게이트 1, 음량 170
    .byte $27,$01,$01,$AA                   ; 음 39, 길이 1틱, 게이트 1, 음량 170
    .byte $C0,$08                           ; 악기
    .byte $3F,$06,$06,$EE                   ; 음 63, 길이 6틱, 게이트 6, 음량 238
    .byte $3D,$06,$06,$EE                   ; 음 61, 길이 6틱, 게이트 6, 음량 238
    .byte $3A,$06,$06,$EE                   ; 음 58, 길이 6틱, 게이트 6, 음량 238
    .byte $3D,$12,$12,$EE                   ; 음 61, 길이 18틱, 게이트 18, 음량 238
    .byte $3F,$0C,$0C,$EE                   ; 음 63, 길이 12틱, 게이트 12, 음량 238
    .byte $3F,$06,$06,$AA                   ; 음 63, 길이 6틱, 게이트 6, 음량 170
    .byte $3D,$06,$06,$AA                   ; 음 61, 길이 6틱, 게이트 6, 음량 170
    .byte $3A,$06,$06,$AA                   ; 음 58, 길이 6틱, 게이트 6, 음량 170
    .byte $3D,$12,$12,$99                   ; 음 61, 길이 18틱, 게이트 18, 음량 153
    .byte $3F,$0C,$0C,$99                   ; 음 63, 길이 12틱, 게이트 12, 음량 153
    .byte $44,$03,$03,$EE                   ; 음 68, 길이 3틱, 게이트 3, 음량 238
    .byte $45,$03,$03,$EE                   ; 음 69, 길이 3틱, 게이트 3, 음량 238
    .byte $46,$06,$06,$EE                   ; 음 70, 길이 6틱, 게이트 6, 음량 238
    .byte $42,$0C,$0C,$EE                   ; 음 66, 길이 12틱, 게이트 12, 음량 238
    .byte $44,$06,$06,$EE                   ; 음 68, 길이 6틱, 게이트 6, 음량 238
    .byte $42,$12,$12,$EE                   ; 음 66, 길이 18틱, 게이트 18, 음량 238
    .byte $44,$03,$03,$AA                   ; 음 68, 길이 3틱, 게이트 3, 음량 170
    .byte $45,$03,$03,$AA                   ; 음 69, 길이 3틱, 게이트 3, 음량 170
    .byte $46,$06,$06,$AA                   ; 음 70, 길이 6틱, 게이트 6, 음량 170
    .byte $42,$0C,$0C,$99                   ; 음 66, 길이 12틱, 게이트 12, 음량 153
    .byte $44,$06,$06,$99                   ; 음 68, 길이 6틱, 게이트 6, 음량 153
    .byte $42,$12,$12,$99                   ; 음 66, 길이 18틱, 게이트 18, 음량 153
    .byte $3F,$06,$06,$EE                   ; 음 63, 길이 6틱, 게이트 6, 음량 238
    .byte $3D,$06,$06,$EE                   ; 음 61, 길이 6틱, 게이트 6, 음량 238
    .byte $3A,$06,$06,$EE                   ; 음 58, 길이 6틱, 게이트 6, 음량 238
    .byte $3D,$12,$12,$EE                   ; 음 61, 길이 18틱, 게이트 18, 음량 238
    .byte $3F,$0C,$0C,$EE                   ; 음 63, 길이 12틱, 게이트 12, 음량 238
    .byte $3F,$06,$06,$AA                   ; 음 63, 길이 6틱, 게이트 6, 음량 170
    .byte $3D,$06,$06,$AA                   ; 음 61, 길이 6틱, 게이트 6, 음량 170
    .byte $3A,$06,$06,$AA                   ; 음 58, 길이 6틱, 게이트 6, 음량 170
    .byte $3D,$12,$12,$99                   ; 음 61, 길이 18틱, 게이트 18, 음량 153
    .byte $3F,$0C,$0C,$99                   ; 음 63, 길이 12틱, 게이트 12, 음량 153
    .byte $3A,$01,$01,$00                   ; 음 58, 길이 1틱, 게이트 1, 음량 0
    .byte $3F,$06,$06,$EE                   ; 음 63, 길이 6틱, 게이트 6, 음량 238
    .byte $3D,$06,$06,$EE                   ; 음 61, 길이 6틱, 게이트 6, 음량 238
    .byte $3A,$06,$06,$EE                   ; 음 58, 길이 6틱, 게이트 6, 음량 238
    .byte $38,$05,$05,$EE                   ; 음 56, 길이 5틱, 게이트 5, 음량 238
    .byte $36,$0C,$0C,$EE                   ; 음 54, 길이 12틱, 게이트 12, 음량 238
    .byte $33,$0C,$0C,$EE                   ; 음 51, 길이 12틱, 게이트 12, 음량 238
    .byte $3F,$06,$06,$AA                   ; 음 63, 길이 6틱, 게이트 6, 음량 170
    .byte $3D,$06,$06,$AA                   ; 음 61, 길이 6틱, 게이트 6, 음량 170
    .byte $3A,$06,$06,$AA                   ; 음 58, 길이 6틱, 게이트 6, 음량 170
    .byte $38,$06,$06,$99                   ; 음 56, 길이 6틱, 게이트 6, 음량 153
    .byte $36,$0C,$0C,$99                   ; 음 54, 길이 12틱, 게이트 12, 음량 153
    .byte $33,$0C,$0C,$99                   ; 음 51, 길이 12틱, 게이트 12, 음량 153
    .byte $3F,$06,$06,$EE                   ; 음 63, 길이 6틱, 게이트 6, 음량 238
    .byte $3D,$06,$06,$EE                   ; 음 61, 길이 6틱, 게이트 6, 음량 238
    .byte $3A,$06,$06,$EE                   ; 음 58, 길이 6틱, 게이트 6, 음량 238
    .byte $3D,$12,$12,$EE                   ; 음 61, 길이 18틱, 게이트 18, 음량 238
    .byte $3F,$0C,$0C,$EE                   ; 음 63, 길이 12틱, 게이트 12, 음량 238
    .byte $3F,$06,$06,$AA                   ; 음 63, 길이 6틱, 게이트 6, 음량 170
    .byte $3D,$06,$06,$AA                   ; 음 61, 길이 6틱, 게이트 6, 음량 170
    .byte $3A,$06,$06,$AA                   ; 음 58, 길이 6틱, 게이트 6, 음량 170
    .byte $3D,$12,$12,$99                   ; 음 61, 길이 18틱, 게이트 18, 음량 153
    .byte $3F,$0C,$0C,$99                   ; 음 63, 길이 12틱, 게이트 12, 음량 153
    .byte $44,$03,$03,$EE                   ; 음 68, 길이 3틱, 게이트 3, 음량 238
    .byte $45,$03,$03,$EE                   ; 음 69, 길이 3틱, 게이트 3, 음량 238
    .byte $46,$06,$06,$EE                   ; 음 70, 길이 6틱, 게이트 6, 음량 238
    .byte $42,$0C,$0C,$EE                   ; 음 66, 길이 12틱, 게이트 12, 음량 238
    .byte $44,$06,$06,$EE                   ; 음 68, 길이 6틱, 게이트 6, 음량 238
    .byte $42,$12,$12,$EE                   ; 음 66, 길이 18틱, 게이트 18, 음량 238
    .byte $44,$03,$03,$AA                   ; 음 68, 길이 3틱, 게이트 3, 음량 170
    .byte $45,$03,$03,$AA                   ; 음 69, 길이 3틱, 게이트 3, 음량 170
    .byte $46,$06,$06,$AA                   ; 음 70, 길이 6틱, 게이트 6, 음량 170
    .byte $42,$0C,$0C,$99                   ; 음 66, 길이 12틱, 게이트 12, 음량 153
    .byte $44,$06,$06,$99                   ; 음 68, 길이 6틱, 게이트 6, 음량 153
    .byte $42,$12,$12,$99                   ; 음 66, 길이 18틱, 게이트 18, 음량 153
    .byte $3F,$06,$06,$EE                   ; 음 63, 길이 6틱, 게이트 6, 음량 238
    .byte $3D,$06,$06,$EE                   ; 음 61, 길이 6틱, 게이트 6, 음량 238
    .byte $3A,$06,$06,$EE                   ; 음 58, 길이 6틱, 게이트 6, 음량 238
    .byte $3D,$12,$12,$EE                   ; 음 61, 길이 18틱, 게이트 18, 음량 238
    .byte $3F,$0C,$0C,$EE                   ; 음 63, 길이 12틱, 게이트 12, 음량 238
    .byte $3F,$06,$06,$AA                   ; 음 63, 길이 6틱, 게이트 6, 음량 170
    .byte $3D,$06,$06,$AA                   ; 음 61, 길이 6틱, 게이트 6, 음량 170
    .byte $3A,$06,$06,$AA                   ; 음 58, 길이 6틱, 게이트 6, 음량 170
    .byte $3D,$12,$12,$99                   ; 음 61, 길이 18틱, 게이트 18, 음량 153
    .byte $3F,$0C,$0C,$99                   ; 음 63, 길이 12틱, 게이트 12, 음량 153
    .byte $3F,$04,$02,$EE                   ; 음 63, 길이 4틱, 게이트 2, 음량 238
    .byte $3E,$04,$02,$EE                   ; 음 62, 길이 4틱, 게이트 2, 음량 238
    .byte $3D,$04,$02,$EE                   ; 음 61, 길이 4틱, 게이트 2, 음량 238
    .byte $3A,$04,$02,$EE                   ; 음 58, 길이 4틱, 게이트 2, 음량 238
    .byte $39,$04,$02,$EE                   ; 음 57, 길이 4틱, 게이트 2, 음량 238
    .byte $38,$04,$02,$EE                   ; 음 56, 길이 4틱, 게이트 2, 음량 238
    .byte $36,$0C,$0C,$EE                   ; 음 54, 길이 12틱, 게이트 12, 음량 238
    .byte $33,$0C,$0C,$EE                   ; 음 51, 길이 12틱, 게이트 12, 음량 238
    .byte $3F,$04,$02,$AA                   ; 음 63, 길이 4틱, 게이트 2, 음량 170
    .byte $3E,$04,$02,$AA                   ; 음 62, 길이 4틱, 게이트 2, 음량 170
    .byte $3D,$04,$02,$AA                   ; 음 61, 길이 4틱, 게이트 2, 음량 170
    .byte $3A,$04,$02,$99                   ; 음 58, 길이 4틱, 게이트 2, 음량 153
    .byte $39,$04,$02,$99                   ; 음 57, 길이 4틱, 게이트 2, 음량 153
    .byte $38,$04,$02,$99                   ; 음 56, 길이 4틱, 게이트 2, 음량 153
    .byte $36,$0C,$0C,$99                   ; 음 54, 길이 12틱, 게이트 12, 음량 153
    .byte $33,$0C,$0C,$88                   ; 음 51, 길이 12틱, 게이트 12, 음량 136
    .byte $FE                               ; 재시작 위치로 점프
    .byte $C0,$B8,$03,$FF                   ; 도달하지 않는 나머지
; 소리 번호 $01의 스트림 0. PSG 채널 0, 한 바퀴 396틱, 처음 12틱 뒤부터 반복. 악기 0,4,8,9,19,35.
song_01_ch0:
    .byte $C0,$00                           ; 스트림 머리: PSG 채널 
    .byte $B0,$01                           ; 효과 없음
    .byte $3A,$0C,$0C,$00                   ; 음 58, 길이 12틱, 게이트 12, 음량 0
    .byte $FD,$01                           ; 재시작 위치 지정
    .byte $3A,$A8,$48,$00                   ; 음 58, 길이 168틱, 게이트 72, 음량 0
    .byte $C0,$08                           ; 악기
    .byte $46,$06,$06,$FF                   ; 음 70, 길이 6틱, 게이트 6, 음량 255
    .byte $46,$06,$06,$FF                   ; 음 70, 길이 6틱, 게이트 6, 음량 255
    .byte $C0,$23                           ; 악기
    .byte $29,$06,$06,$FF                   ; 음 41, 길이 6틱, 게이트 6, 음량 255
    .byte $2C,$06,$06,$FF                   ; 음 44, 길이 6틱, 게이트 6, 음량 255
    .byte $2E,$06,$06,$FF                   ; 음 46, 길이 6틱, 게이트 6, 음량 255
    .byte $31,$06,$06,$FF                   ; 음 49, 길이 6틱, 게이트 6, 음량 255
    .byte $35,$06,$06,$FF                   ; 음 53, 길이 6틱, 게이트 6, 음량 255
    .byte $34,$0C,$06,$FF                   ; 음 52, 길이 12틱, 게이트 6, 음량 255
    .byte $35,$06,$06,$FF                   ; 음 53, 길이 6틱, 게이트 6, 음량 255
    .byte $C0,$09                           ; 악기
    .byte $A0,$04                           ; 반복
    .byte $16,$06,$06,$EE                   ; 음 22, 길이 6틱, 게이트 6, 음량 238
    .byte $A8,$06                           ; 반복
    .byte $16,$03,$03,$CC                   ; 음 22, 길이 3틱, 게이트 3, 음량 204
    .byte $16,$03,$03,$99                   ; 음 22, 길이 3틱, 게이트 3, 음량 153
    .byte $C0,$08                           ; 악기
    .byte $38,$06,$06,$FF                   ; 음 56, 길이 6틱, 게이트 6, 음량 255
    .byte $38,$03,$03,$DD                   ; 음 56, 길이 3틱, 게이트 3, 음량 221
    .byte $38,$03,$03,$AA                   ; 음 56, 길이 3틱, 게이트 3, 음량 170
    .byte $3A,$06,$06,$FF                   ; 음 58, 길이 6틱, 게이트 6, 음량 255
    .byte $C0,$13                           ; 악기
    .byte $4B,$02,$04,$EE                   ; 음 75, 길이 2틱, 게이트 4, 음량 238
    .byte $4C,$02,$04,$EE                   ; 음 76, 길이 2틱, 게이트 4, 음량 238
    .byte $4D,$02,$02,$EE                   ; 음 77, 길이 2틱, 게이트 2, 음량 238
    .byte $4B,$06,$06,$EE                   ; 음 75, 길이 6틱, 게이트 6, 음량 238
    .byte $4B,$03,$03,$CC                   ; 음 75, 길이 3틱, 게이트 3, 음량 204
    .byte $4B,$03,$03,$99                   ; 음 75, 길이 3틱, 게이트 3, 음량 153
    .byte $49,$06,$06,$EE                   ; 음 73, 길이 6틱, 게이트 6, 음량 238
    .byte $49,$03,$03,$CC                   ; 음 73, 길이 3틱, 게이트 3, 음량 204
    .byte $49,$03,$03,$99                   ; 음 73, 길이 3틱, 게이트 3, 음량 153
    .byte $46,$06,$06,$EE                   ; 음 70, 길이 6틱, 게이트 6, 음량 238
    .byte $46,$03,$03,$CC                   ; 음 70, 길이 3틱, 게이트 3, 음량 204
    .byte $46,$03,$03,$99                   ; 음 70, 길이 3틱, 게이트 3, 음량 153
    .byte $44,$06,$06,$EE                   ; 음 68, 길이 6틱, 게이트 6, 음량 238
    .byte $44,$03,$03,$CC                   ; 음 68, 길이 3틱, 게이트 3, 음량 204
    .byte $44,$03,$03,$99                   ; 음 68, 길이 3틱, 게이트 3, 음량 153
    .byte $41,$06,$06,$EE                   ; 음 65, 길이 6틱, 게이트 6, 음량 238
    .byte $3F,$06,$06,$EE                   ; 음 63, 길이 6틱, 게이트 6, 음량 238
    .byte $3D,$06,$06,$EE                   ; 음 61, 길이 6틱, 게이트 6, 음량 238
    .byte $3F,$0C,$0C,$EE                   ; 음 63, 길이 12틱, 게이트 12, 음량 238
    .byte $40,$06,$07,$EE                   ; 음 64, 길이 6틱, 게이트 7, 음량 238
    .byte $3F,$01,$02,$EE                   ; 음 63, 길이 1틱, 게이트 2, 음량 238
    .byte $3E,$01,$02,$EE                   ; 음 62, 길이 1틱, 게이트 2, 음량 238
    .byte $3D,$01,$02,$EE                   ; 음 61, 길이 1틱, 게이트 2, 음량 238
    .byte $3C,$01,$02,$EE                   ; 음 60, 길이 1틱, 게이트 2, 음량 238
    .byte $3B,$01,$02,$EE                   ; 음 59, 길이 1틱, 게이트 2, 음량 238
    .byte $3A,$01,$01,$EE                   ; 음 58, 길이 1틱, 게이트 1, 음량 238
    .byte $C0,$00                           ; 악기
    .byte $13,$06,$01,$EE                   ; 음 19, 길이 6틱, 게이트 1, 음량 238
    .byte $C0,$04                           ; 악기
    .byte $35,$06,$06,$DD                   ; 음 53, 길이 6틱, 게이트 6, 음량 221
    .byte $FE                               ; 재시작 위치로 점프
    .byte $04,$B8,$48,$FF                   ; 도달하지 않는 나머지
; 소리 번호 $01의 스트림 1. PSG 채널 1, 한 바퀴 96틱, 처음부터 반복. 악기 41.
song_01_ch1:
    .byte $C0,$01                           ; 스트림 머리: PSG 채널 
    .byte $B0,$FD                           ; 효과 없음
    .byte $FD,$FD                           ; 재시작 위치 지정
    .byte $C0,$29                           ; 악기
    .byte $16,$06,$06,$EE                   ; 음 22, 길이 6틱, 게이트 6, 음량 238
    .byte $19,$06,$06,$EE                   ; 음 25, 길이 6틱, 게이트 6, 음량 238
    .byte $16,$06,$06,$EE                   ; 음 22, 길이 6틱, 게이트 6, 음량 238
    .byte $1D,$06,$06,$EE                   ; 음 29, 길이 6틱, 게이트 6, 음량 238
    .byte $1D,$06,$06,$00                   ; 음 29, 길이 6틱, 게이트 6, 음량 0
    .byte $1D,$01,$03,$FF                   ; 음 29, 길이 1틱, 게이트 3, 음량 255
    .byte $1E,$01,$03,$FF                   ; 음 30, 길이 1틱, 게이트 3, 음량 255
    .byte $1F,$01,$03,$FF                   ; 음 31, 길이 1틱, 게이트 3, 음량 255
    .byte $20,$01,$03,$FF                   ; 음 32, 길이 1틱, 게이트 3, 음량 255
; ==== ROM 파일 뱅크 $2D (0x5A000) ====
    .byte $21,$01,$03,$EE                   ; 음 33, 길이 1틱, 게이트 3, 음량 238
    .byte $22,$01,$01,$EE                   ; 음 34, 길이 1틱, 게이트 1, 음량 238
    .byte $22,$06,$06,$00                   ; 음 34, 길이 6틱, 게이트 6, 음량 0
    .byte $20,$18,$18,$FF                   ; 음 32, 길이 24틱, 게이트 24, 음량 255
    .byte $12,$06,$06,$FF                   ; 음 18, 길이 6틱, 게이트 6, 음량 255
    .byte $13,$06,$06,$FF                   ; 음 19, 길이 6틱, 게이트 6, 음량 255
    .byte $1F,$06,$06,$FF                   ; 음 31, 길이 6틱, 게이트 6, 음량 255
    .byte $14,$06,$06,$EE                   ; 음 20, 길이 6틱, 게이트 6, 음량 238
    .byte $20,$06,$06,$FF                   ; 음 32, 길이 6틱, 게이트 6, 음량 255
    .byte $FE                               ; 재시작 위치로 점프
    .byte $01,$B8,$0C,$FF                   ; 도달하지 않는 나머지
; 소리 번호 $01의 스트림 2. PSG 채널 2, 한 바퀴 384틱, 처음부터 반복. 악기 12,30,44.
song_01_ch2:
    .byte $C0,$02                           ; 스트림 머리: PSG 채널 
    .byte $B0,$FD                           ; 효과 없음
    .byte $FD,$FD                           ; 재시작 위치 지정
    .byte $C0,$2C                           ; 악기
    .byte $1C,$01,$02,$FF                   ; 음 28, 길이 1틱, 게이트 2, 음량 255
    .byte $1B,$01,$02,$FF                   ; 음 27, 길이 1틱, 게이트 2, 음량 255
    .byte $1A,$01,$02,$FF                   ; 음 26, 길이 1틱, 게이트 2, 음량 255
    .byte $19,$01,$02,$FF                   ; 음 25, 길이 1틱, 게이트 2, 음량 255
    .byte $18,$01,$02,$FF                   ; 음 24, 길이 1틱, 게이트 2, 음량 255
    .byte $17,$01,$01,$FF                   ; 음 23, 길이 1틱, 게이트 1, 음량 255
    .byte $C0,$0C                           ; 악기
    .byte $A0,$03                           ; 반복
    .byte $1C,$06,$01,$FF                   ; 음 28, 길이 6틱, 게이트 1, 음량 255
    .byte $A8,$06                           ; 반복
    .byte $C0,$2C                           ; 악기
    .byte $2E,$06,$06,$FF                   ; 음 46, 길이 6틱, 게이트 6, 음량 255
    .byte $2E,$03,$03,$DD                   ; 음 46, 길이 3틱, 게이트 3, 음량 221
    .byte $2E,$03,$03,$AA                   ; 음 46, 길이 3틱, 게이트 3, 음량 170
    .byte $C0,$0C                           ; 악기
    .byte $58,$06,$01,$FF                   ; 음 88, 길이 6틱, 게이트 1, 음량 255
    .byte $58,$06,$01,$FF                   ; 음 88, 길이 6틱, 게이트 1, 음량 255
    .byte $C0,$2C                           ; 악기
    .byte $A0,$02                           ; 반복
    .byte $1C,$01,$02,$FF                   ; 음 28, 길이 1틱, 게이트 2, 음량 255
    .byte $1B,$01,$02,$FF                   ; 음 27, 길이 1틱, 게이트 2, 음량 255
    .byte $1A,$01,$02,$FF                   ; 음 26, 길이 1틱, 게이트 2, 음량 255
    .byte $19,$01,$02,$FF                   ; 음 25, 길이 1틱, 게이트 2, 음량 255
    .byte $18,$01,$02,$FF                   ; 음 24, 길이 1틱, 게이트 2, 음량 255
    .byte $17,$01,$01,$FF                   ; 음 23, 길이 1틱, 게이트 1, 음량 255
    .byte $A8,$01                           ; 반복
    .byte $C0,$0C                           ; 악기
    .byte $1C,$06,$01,$FF                   ; 음 28, 길이 6틱, 게이트 1, 음량 255
    .byte $1C,$06,$01,$FF                   ; 음 28, 길이 6틱, 게이트 1, 음량 255
    .byte $C0,$2C                           ; 악기
    .byte $1C,$01,$02,$FF                   ; 음 28, 길이 1틱, 게이트 2, 음량 255
    .byte $1B,$01,$02,$FF                   ; 음 27, 길이 1틱, 게이트 2, 음량 255
    .byte $1A,$01,$02,$FF                   ; 음 26, 길이 1틱, 게이트 2, 음량 255
    .byte $19,$01,$02,$FF                   ; 음 25, 길이 1틱, 게이트 2, 음량 255
    .byte $18,$01,$02,$FF                   ; 음 24, 길이 1틱, 게이트 2, 음량 255
    .byte $17,$01,$01,$FF                   ; 음 23, 길이 1틱, 게이트 1, 음량 255
    .byte $C0,$2C                           ; 악기
    .byte $2E,$06,$06,$FF                   ; 음 46, 길이 6틱, 게이트 6, 음량 255
    .byte $2E,$03,$03,$DD                   ; 음 46, 길이 3틱, 게이트 3, 음량 221
    .byte $2E,$03,$03,$AA                   ; 음 46, 길이 3틱, 게이트 3, 음량 170
    .byte $2E,$06,$06,$FF                   ; 음 46, 길이 6틱, 게이트 6, 음량 255
    .byte $2E,$03,$03,$DD                   ; 음 46, 길이 3틱, 게이트 3, 음량 221
    .byte $2E,$03,$03,$AA                   ; 음 46, 길이 3틱, 게이트 3, 음량 170
    .byte $C0,$0C                           ; 악기
    .byte $A0,$03                           ; 반복
    .byte $1C,$06,$01,$FF                   ; 음 28, 길이 6틱, 게이트 1, 음량 255
    .byte $A8,$06                           ; 반복
    .byte $C0,$2C                           ; 악기
    .byte $2E,$06,$06,$FF                   ; 음 46, 길이 6틱, 게이트 6, 음량 255
    .byte $2E,$03,$03,$DD                   ; 음 46, 길이 3틱, 게이트 3, 음량 221
    .byte $2E,$03,$03,$AA                   ; 음 46, 길이 3틱, 게이트 3, 음량 170
    .byte $C0,$0C                           ; 악기
    .byte $1C,$06,$01,$FF                   ; 음 28, 길이 6틱, 게이트 1, 음량 255
    .byte $1C,$06,$01,$FF                   ; 음 28, 길이 6틱, 게이트 1, 음량 255
    .byte $C0,$2C                           ; 악기
    .byte $A0,$02                           ; 반복
    .byte $1C,$01,$02,$FF                   ; 음 28, 길이 1틱, 게이트 2, 음량 255
    .byte $1B,$01,$02,$FF                   ; 음 27, 길이 1틱, 게이트 2, 음량 255
    .byte $1A,$01,$02,$FF                   ; 음 26, 길이 1틱, 게이트 2, 음량 255
    .byte $19,$01,$02,$FF                   ; 음 25, 길이 1틱, 게이트 2, 음량 255
    .byte $18,$01,$02,$FF                   ; 음 24, 길이 1틱, 게이트 2, 음량 255
    .byte $17,$01,$01,$FF                   ; 음 23, 길이 1틱, 게이트 1, 음량 255
    .byte $A8,$01                           ; 반복
    .byte $C0,$0C                           ; 악기
    .byte $1C,$06,$01,$FF                   ; 음 28, 길이 6틱, 게이트 1, 음량 255
    .byte $1C,$06,$01,$FF                   ; 음 28, 길이 6틱, 게이트 1, 음량 255
    .byte $A0,$02                           ; 반복
    .byte $C0,$2C                           ; 악기
    .byte $1C,$01,$02,$FF                   ; 음 28, 길이 1틱, 게이트 2, 음량 255
    .byte $1B,$01,$02,$FF                   ; 음 27, 길이 1틱, 게이트 2, 음량 255
    .byte $1A,$01,$02,$FF                   ; 음 26, 길이 1틱, 게이트 2, 음량 255
    .byte $19,$01,$02,$FF                   ; 음 25, 길이 1틱, 게이트 2, 음량 255
    .byte $18,$01,$02,$FF                   ; 음 24, 길이 1틱, 게이트 2, 음량 255
    .byte $17,$01,$01,$FF                   ; 음 23, 길이 1틱, 게이트 1, 음량 255
    .byte $C0,$1E                           ; 악기
    .byte $2F,$01,$02,$FF                   ; 음 47, 길이 1틱, 게이트 2, 음량 255
    .byte $2E,$01,$02,$FF                   ; 음 46, 길이 1틱, 게이트 2, 음량 255
    .byte $2D,$01,$02,$FF                   ; 음 45, 길이 1틱, 게이트 2, 음량 255
    .byte $2C,$01,$02,$FF                   ; 음 44, 길이 1틱, 게이트 2, 음량 255
    .byte $2B,$01,$02,$FF                   ; 음 43, 길이 1틱, 게이트 2, 음량 255
    .byte $2A,$01,$01,$FF                   ; 음 42, 길이 1틱, 게이트 1, 음량 255
    .byte $A8,$01                           ; 반복
    .byte $C0,$2C                           ; 악기
    .byte $1C,$01,$02,$FF                   ; 음 28, 길이 1틱, 게이트 2, 음량 255
    .byte $1B,$01,$02,$FF                   ; 음 27, 길이 1틱, 게이트 2, 음량 255
    .byte $1A,$01,$02,$FF                   ; 음 26, 길이 1틱, 게이트 2, 음량 255
    .byte $19,$01,$02,$FF                   ; 음 25, 길이 1틱, 게이트 2, 음량 255
    .byte $18,$01,$02,$FF                   ; 음 24, 길이 1틱, 게이트 2, 음량 255
    .byte $17,$01,$01,$FF                   ; 음 23, 길이 1틱, 게이트 1, 음량 255
    .byte $C0,$0C                           ; 악기
    .byte $1C,$06,$01,$FF                   ; 음 28, 길이 6틱, 게이트 1, 음량 255
    .byte $1C,$06,$01,$FF                   ; 음 28, 길이 6틱, 게이트 1, 음량 255
    .byte $1C,$06,$01,$FF                   ; 음 28, 길이 6틱, 게이트 1, 음량 255
    .byte $C0,$1E                           ; 악기
    .byte $2F,$01,$02,$FF                   ; 음 47, 길이 1틱, 게이트 2, 음량 255
    .byte $2E,$01,$02,$FF                   ; 음 46, 길이 1틱, 게이트 2, 음량 255
    .byte $2D,$01,$02,$FF                   ; 음 45, 길이 1틱, 게이트 2, 음량 255
    .byte $2C,$01,$02,$FF                   ; 음 44, 길이 1틱, 게이트 2, 음량 255
    .byte $2B,$01,$02,$FF                   ; 음 43, 길이 1틱, 게이트 2, 음량 255
    .byte $2A,$01,$02,$FF                   ; 음 42, 길이 1틱, 게이트 2, 음량 255
    .byte $29,$01,$02,$FF                   ; 음 41, 길이 1틱, 게이트 2, 음량 255
    .byte $28,$01,$02,$FF                   ; 음 40, 길이 1틱, 게이트 2, 음량 255
    .byte $27,$01,$02,$FF                   ; 음 39, 길이 1틱, 게이트 2, 음량 255
    .byte $26,$01,$02,$FF                   ; 음 38, 길이 1틱, 게이트 2, 음량 255
    .byte $25,$01,$02,$FF                   ; 음 37, 길이 1틱, 게이트 2, 음량 255
    .byte $24,$01,$01,$FF                   ; 음 36, 길이 1틱, 게이트 1, 음량 255
    .byte $C0,$0C                           ; 악기
    .byte $1C,$06,$01,$FF                   ; 음 28, 길이 6틱, 게이트 1, 음량 255
    .byte $1C,$06,$01,$FF                   ; 음 28, 길이 6틱, 게이트 1, 음량 255
    .byte $C0,$2C                           ; 악기
    .byte $A0,$02                           ; 반복
    .byte $1C,$01,$02,$FF                   ; 음 28, 길이 1틱, 게이트 2, 음량 255
    .byte $1B,$01,$02,$FF                   ; 음 27, 길이 1틱, 게이트 2, 음량 255
    .byte $1A,$01,$02,$FF                   ; 음 26, 길이 1틱, 게이트 2, 음량 255
    .byte $19,$01,$02,$FF                   ; 음 25, 길이 1틱, 게이트 2, 음량 255
    .byte $18,$01,$02,$FF                   ; 음 24, 길이 1틱, 게이트 2, 음량 255
    .byte $17,$01,$01,$FF                   ; 음 23, 길이 1틱, 게이트 1, 음량 255
    .byte $A8,$01                           ; 반복
    .byte $C0,$0C                           ; 악기
    .byte $1C,$06,$01,$FF                   ; 음 28, 길이 6틱, 게이트 1, 음량 255
    .byte $1C,$06,$01,$FF                   ; 음 28, 길이 6틱, 게이트 1, 음량 255
    .byte $A0,$02                           ; 반복
    .byte $C0,$2C                           ; 악기
    .byte $1C,$01,$02,$FF                   ; 음 28, 길이 1틱, 게이트 2, 음량 255
    .byte $1B,$01,$02,$FF                   ; 음 27, 길이 1틱, 게이트 2, 음량 255
    .byte $1A,$01,$02,$FF                   ; 음 26, 길이 1틱, 게이트 2, 음량 255
    .byte $19,$01,$02,$FF                   ; 음 25, 길이 1틱, 게이트 2, 음량 255
    .byte $18,$01,$02,$FF                   ; 음 24, 길이 1틱, 게이트 2, 음량 255
    .byte $17,$01,$01,$FF                   ; 음 23, 길이 1틱, 게이트 1, 음량 255
    .byte $C0,$1E                           ; 악기
    .byte $2F,$01,$02,$FF                   ; 음 47, 길이 1틱, 게이트 2, 음량 255
    .byte $2E,$01,$02,$FF                   ; 음 46, 길이 1틱, 게이트 2, 음량 255
    .byte $2D,$01,$02,$FF                   ; 음 45, 길이 1틱, 게이트 2, 음량 255
    .byte $2C,$01,$02,$FF                   ; 음 44, 길이 1틱, 게이트 2, 음량 255
    .byte $2B,$01,$02,$FF                   ; 음 43, 길이 1틱, 게이트 2, 음량 255
    .byte $2A,$01,$01,$FF                   ; 음 42, 길이 1틱, 게이트 1, 음량 255
    .byte $A8,$01                           ; 반복
    .byte $C0,$2C                           ; 악기
    .byte $1C,$01,$02,$FF                   ; 음 28, 길이 1틱, 게이트 2, 음량 255
    .byte $1B,$01,$02,$FF                   ; 음 27, 길이 1틱, 게이트 2, 음량 255
    .byte $1A,$01,$02,$FF                   ; 음 26, 길이 1틱, 게이트 2, 음량 255
    .byte $19,$01,$02,$FF                   ; 음 25, 길이 1틱, 게이트 2, 음량 255
    .byte $18,$01,$02,$FF                   ; 음 24, 길이 1틱, 게이트 2, 음량 255
    .byte $17,$01,$01,$FF                   ; 음 23, 길이 1틱, 게이트 1, 음량 255
    .byte $C0,$0C                           ; 악기
    .byte $1C,$06,$01,$FF                   ; 음 28, 길이 6틱, 게이트 1, 음량 255
    .byte $1C,$06,$01,$FF                   ; 음 28, 길이 6틱, 게이트 1, 음량 255
    .byte $1C,$06,$01,$FF                   ; 음 28, 길이 6틱, 게이트 1, 음량 255
    .byte $C0,$1E                           ; 악기
    .byte $2F,$01,$02,$FF                   ; 음 47, 길이 1틱, 게이트 2, 음량 255
    .byte $2E,$01,$02,$FF                   ; 음 46, 길이 1틱, 게이트 2, 음량 255
    .byte $2D,$01,$02,$FF                   ; 음 45, 길이 1틱, 게이트 2, 음량 255
    .byte $2C,$01,$02,$FF                   ; 음 44, 길이 1틱, 게이트 2, 음량 255
    .byte $2B,$01,$02,$FF                   ; 음 43, 길이 1틱, 게이트 2, 음량 255
    .byte $2A,$01,$02,$FF                   ; 음 42, 길이 1틱, 게이트 2, 음량 255
    .byte $29,$01,$02,$FF                   ; 음 41, 길이 1틱, 게이트 2, 음량 255
    .byte $28,$01,$02,$FF                   ; 음 40, 길이 1틱, 게이트 2, 음량 255
    .byte $27,$01,$02,$FF                   ; 음 39, 길이 1틱, 게이트 2, 음량 255
    .byte $26,$01,$02,$FF                   ; 음 38, 길이 1틱, 게이트 2, 음량 255
    .byte $25,$01,$02,$FF                   ; 음 37, 길이 1틱, 게이트 2, 음량 255
    .byte $24,$01,$01,$FF                   ; 음 36, 길이 1틱, 게이트 1, 음량 255
    .byte $C0,$0C                           ; 악기
    .byte $1C,$06,$01,$FF                   ; 음 28, 길이 6틱, 게이트 1, 음량 255
    .byte $1C,$06,$01,$FF                   ; 음 28, 길이 6틱, 게이트 1, 음량 255
    .byte $C0,$2C                           ; 악기
    .byte $A0,$02                           ; 반복
    .byte $1C,$01,$02,$FF                   ; 음 28, 길이 1틱, 게이트 2, 음량 255
    .byte $1B,$01,$02,$FF                   ; 음 27, 길이 1틱, 게이트 2, 음량 255
    .byte $1A,$01,$02,$FF                   ; 음 26, 길이 1틱, 게이트 2, 음량 255
    .byte $19,$01,$02,$FF                   ; 음 25, 길이 1틱, 게이트 2, 음량 255
    .byte $18,$01,$02,$FF                   ; 음 24, 길이 1틱, 게이트 2, 음량 255
    .byte $17,$01,$01,$FF                   ; 음 23, 길이 1틱, 게이트 1, 음량 255
    .byte $A8,$01                           ; 반복
    .byte $C0,$0C                           ; 악기
    .byte $1C,$06,$01,$FF                   ; 음 28, 길이 6틱, 게이트 1, 음량 255
    .byte $1C,$06,$01,$FF                   ; 음 28, 길이 6틱, 게이트 1, 음량 255
    .byte $C0,$2C                           ; 악기
    .byte $1C,$01,$02,$FF                   ; 음 28, 길이 1틱, 게이트 2, 음량 255
    .byte $1B,$01,$02,$FF                   ; 음 27, 길이 1틱, 게이트 2, 음량 255
    .byte $1A,$01,$02,$FF                   ; 음 26, 길이 1틱, 게이트 2, 음량 255
    .byte $19,$01,$02,$FF                   ; 음 25, 길이 1틱, 게이트 2, 음량 255
    .byte $18,$01,$02,$FF                   ; 음 24, 길이 1틱, 게이트 2, 음량 255
    .byte $17,$01,$01,$FF                   ; 음 23, 길이 1틱, 게이트 1, 음량 255
    .byte $C0,$1E                           ; 악기
    .byte $2F,$01,$02,$FF                   ; 음 47, 길이 1틱, 게이트 2, 음량 255
    .byte $2E,$01,$02,$FF                   ; 음 46, 길이 1틱, 게이트 2, 음량 255
    .byte $2D,$01,$02,$FF                   ; 음 45, 길이 1틱, 게이트 2, 음량 255
    .byte $2C,$01,$02,$FF                   ; 음 44, 길이 1틱, 게이트 2, 음량 255
    .byte $2B,$01,$02,$FF                   ; 음 43, 길이 1틱, 게이트 2, 음량 255
    .byte $2A,$01,$01,$FF                   ; 음 42, 길이 1틱, 게이트 1, 음량 255
    .byte $C0,$2C                           ; 악기
    .byte $1C,$01,$02,$FF                   ; 음 28, 길이 1틱, 게이트 2, 음량 255
    .byte $1B,$01,$02,$FF                   ; 음 27, 길이 1틱, 게이트 2, 음량 255
    .byte $1A,$01,$02,$FF                   ; 음 26, 길이 1틱, 게이트 2, 음량 255
    .byte $19,$01,$02,$FF                   ; 음 25, 길이 1틱, 게이트 2, 음량 255
    .byte $18,$01,$02,$FF                   ; 음 24, 길이 1틱, 게이트 2, 음량 255
    .byte $17,$01,$01,$FF                   ; 음 23, 길이 1틱, 게이트 1, 음량 255
    .byte $C0,$1E                           ; 악기
    .byte $2F,$01,$02,$FF                   ; 음 47, 길이 1틱, 게이트 2, 음량 255
    .byte $2E,$01,$02,$FF                   ; 음 46, 길이 1틱, 게이트 2, 음량 255
    .byte $2D,$01,$02,$FF                   ; 음 45, 길이 1틱, 게이트 2, 음량 255
    .byte $2C,$01,$02,$FF                   ; 음 44, 길이 1틱, 게이트 2, 음량 255
    .byte $2B,$01,$02,$FF                   ; 음 43, 길이 1틱, 게이트 2, 음량 255
    .byte $2A,$01,$01,$FF                   ; 음 42, 길이 1틱, 게이트 1, 음량 255
    .byte $FE                               ; 재시작 위치로 점프
    .byte $01,$B8,$01,$FF                   ; 도달하지 않는 나머지
; 소리 번호 $01의 스트림 3. PSG 채널 3, 한 바퀴 396틱, 처음 12틱 뒤부터 반복. 악기 4,8,9,12,17,35.
song_01_ch3:
    .byte $C0,$03                           ; 스트림 머리: PSG 채널 
    .byte $B0,$01                           ; 효과 없음
    .byte $C0,$0C                           ; 악기
    .byte $13,$06,$01,$EE                   ; 음 19, 길이 6틱, 게이트 1, 음량 238
    .byte $C0,$04                           ; 악기
    .byte $35,$06,$06,$FF                   ; 음 53, 길이 6틱, 게이트 6, 음량 255
    .byte $FD,$06                           ; 재시작 위치 지정
    .byte $C0,$0C                           ; 악기
    .byte $13,$03,$01,$EE                   ; 음 19, 길이 3틱, 게이트 1, 음량 238
    .byte $13,$03,$01,$EE                   ; 음 19, 길이 3틱, 게이트 1, 음량 238
    .byte $13,$06,$01,$EE                   ; 음 19, 길이 6틱, 게이트 1, 음량 238
    .byte $C0,$04                           ; 악기
    .byte $38,$06,$03,$FF                   ; 음 56, 길이 6틱, 게이트 3, 음량 255
    .byte $C0,$0C                           ; 악기
    .byte $13,$06,$01,$EE                   ; 음 19, 길이 6틱, 게이트 1, 음량 238
    .byte $C0,$04                           ; 악기
    .byte $3A,$06,$03,$FF                   ; 음 58, 길이 6틱, 게이트 3, 음량 255
    .byte $C0,$0C                           ; 악기
    .byte $13,$06,$01,$EE                   ; 음 19, 길이 6틱, 게이트 1, 음량 238
    .byte $C0,$04                           ; 악기
    .byte $3D,$06,$03,$FF                   ; 음 61, 길이 6틱, 게이트 3, 음량 255
    .byte $C0,$0C                           ; 악기
    .byte $13,$06,$01,$EE                   ; 음 19, 길이 6틱, 게이트 1, 음량 238
    .byte $C0,$04                           ; 악기
    .byte $3F,$06,$03,$FF                   ; 음 63, 길이 6틱, 게이트 3, 음량 255
    .byte $C0,$0C                           ; 악기
    .byte $13,$06,$01,$EE                   ; 음 19, 길이 6틱, 게이트 1, 음량 238
    .byte $C0,$04                           ; 악기
    .byte $3F,$03,$04,$FF                   ; 음 63, 길이 3틱, 게이트 4, 음량 255
    .byte $41,$03,$02,$FF                   ; 음 65, 길이 3틱, 게이트 2, 음량 255
    .byte $C0,$0C                           ; 악기
    .byte $13,$06,$01,$EE                   ; 음 19, 길이 6틱, 게이트 1, 음량 238
    .byte $C0,$04                           ; 악기
    .byte $3D,$06,$03,$FF                   ; 음 61, 길이 6틱, 게이트 3, 음량 255
    .byte $C0,$0C                           ; 악기
    .byte $13,$06,$01,$EE                   ; 음 19, 길이 6틱, 게이트 1, 음량 238
    .byte $C0,$04                           ; 악기
    .byte $3A,$18,$18,$FF                   ; 음 58, 길이 24틱, 게이트 24, 음량 255
    .byte $C0,$0C                           ; 악기
    .byte $A0,$04                           ; 반복
    .byte $13,$03,$01,$EE                   ; 음 19, 길이 3틱, 게이트 1, 음량 238
    .byte $A8,$03                           ; 반복
    .byte $13,$06,$01,$EE                   ; 음 19, 길이 6틱, 게이트 1, 음량 238
    .byte $13,$06,$01,$EE                   ; 음 19, 길이 6틱, 게이트 1, 음량 238
    .byte $C0,$04                           ; 악기
    .byte $38,$06,$03,$FF                   ; 음 56, 길이 6틱, 게이트 3, 음량 255
    .byte $35,$06,$03,$FF                   ; 음 53, 길이 6틱, 게이트 3, 음량 255
    .byte $34,$06,$03,$FF                   ; 음 52, 길이 6틱, 게이트 3, 음량 255
    .byte $33,$06,$03,$FF                   ; 음 51, 길이 6틱, 게이트 3, 음량 255
    .byte $C0,$0C                           ; 악기
    .byte $13,$03,$01,$EE                   ; 음 19, 길이 3틱, 게이트 1, 음량 238
    .byte $13,$03,$01,$EE                   ; 음 19, 길이 3틱, 게이트 1, 음량 238
    .byte $C0,$04                           ; 악기
    .byte $31,$06,$06,$FF                   ; 음 49, 길이 6틱, 게이트 6, 음량 255
    .byte $C0,$08                           ; 악기
    .byte $41,$06,$06,$FF                   ; 음 65, 길이 6틱, 게이트 6, 음량 255
    .byte $41,$06,$06,$FF                   ; 음 65, 길이 6틱, 게이트 6, 음량 255
    .byte $C0,$23                           ; 악기
    .byte $2E,$06,$06,$FF                   ; 음 46, 길이 6틱, 게이트 6, 음량 255
    .byte $31,$06,$06,$FF                   ; 음 49, 길이 6틱, 게이트 6, 음량 255
    .byte $33,$06,$06,$FF                   ; 음 51, 길이 6틱, 게이트 6, 음량 255
    .byte $35,$06,$06,$FF                   ; 음 53, 길이 6틱, 게이트 6, 음량 255
    .byte $3A,$06,$06,$FF                   ; 음 58, 길이 6틱, 게이트 6, 음량 255
    .byte $39,$0C,$06,$FF                   ; 음 57, 길이 12틱, 게이트 6, 음량 255
    .byte $3A,$06,$06,$FF                   ; 음 58, 길이 6틱, 게이트 6, 음량 255
    .byte $C0,$09                           ; 악기
    .byte $A0,$04                           ; 반복
    .byte $16,$06,$06,$FF                   ; 음 22, 길이 6틱, 게이트 6, 음량 255
    .byte $A8,$06                           ; 반복
    .byte $16,$03,$03,$DD                   ; 음 22, 길이 3틱, 게이트 3, 음량 221
    .byte $16,$03,$03,$AA                   ; 음 22, 길이 3틱, 게이트 3, 음량 170
    .byte $C0,$08                           ; 악기
    .byte $3D,$06,$06,$FF                   ; 음 61, 길이 6틱, 게이트 6, 음량 255
    .byte $3D,$03,$03,$DD                   ; 음 61, 길이 3틱, 게이트 3, 음량 221
    .byte $3D,$03,$03,$AA                   ; 음 61, 길이 3틱, 게이트 3, 음량 170
    .byte $3F,$06,$06,$FF                   ; 음 63, 길이 6틱, 게이트 6, 음량 255
    .byte $C0,$11                           ; 악기
    .byte $44,$02,$04,$EE                   ; 음 68, 길이 2틱, 게이트 4, 음량 238
    .byte $45,$02,$04,$EE                   ; 음 69, 길이 2틱, 게이트 4, 음량 238
    .byte $46,$02,$02,$EE                   ; 음 70, 길이 2틱, 게이트 2, 음량 238
    .byte $44,$06,$06,$EE                   ; 음 68, 길이 6틱, 게이트 6, 음량 238
    .byte $44,$03,$03,$CC                   ; 음 68, 길이 3틱, 게이트 3, 음량 204
    .byte $44,$03,$03,$99                   ; 음 68, 길이 3틱, 게이트 3, 음량 153
    .byte $41,$06,$06,$EE                   ; 음 65, 길이 6틱, 게이트 6, 음량 238
    .byte $41,$03,$03,$CC                   ; 음 65, 길이 3틱, 게이트 3, 음량 204
    .byte $41,$03,$03,$99                   ; 음 65, 길이 3틱, 게이트 3, 음량 153
    .byte $3F,$06,$06,$EE                   ; 음 63, 길이 6틱, 게이트 6, 음량 238
    .byte $3F,$03,$03,$CC                   ; 음 63, 길이 3틱, 게이트 3, 음량 204
    .byte $3F,$03,$03,$99                   ; 음 63, 길이 3틱, 게이트 3, 음량 153
    .byte $3D,$06,$06,$EE                   ; 음 61, 길이 6틱, 게이트 6, 음량 238
    .byte $3D,$03,$03,$CC                   ; 음 61, 길이 3틱, 게이트 3, 음량 204
    .byte $3D,$03,$03,$99                   ; 음 61, 길이 3틱, 게이트 3, 음량 153
    .byte $3A,$06,$06,$EE                   ; 음 58, 길이 6틱, 게이트 6, 음량 238
    .byte $38,$06,$06,$EE                   ; 음 56, 길이 6틱, 게이트 6, 음량 238
    .byte $35,$06,$06,$EE                   ; 음 53, 길이 6틱, 게이트 6, 음량 238
    .byte $38,$0C,$0C,$EE                   ; 음 56, 길이 12틱, 게이트 12, 음량 238
    .byte $39,$06,$07,$EE                   ; 음 57, 길이 6틱, 게이트 7, 음량 238
    .byte $38,$01,$02,$EE                   ; 음 56, 길이 1틱, 게이트 2, 음량 238
    .byte $37,$01,$02,$EE                   ; 음 55, 길이 1틱, 게이트 2, 음량 238
    .byte $36,$01,$02,$EE                   ; 음 54, 길이 1틱, 게이트 2, 음량 238
    .byte $35,$01,$02,$EE                   ; 음 53, 길이 1틱, 게이트 2, 음량 238
    .byte $34,$01,$02,$EE                   ; 음 52, 길이 1틱, 게이트 2, 음량 238
    .byte $33,$01,$01,$EE                   ; 음 51, 길이 1틱, 게이트 1, 음량 238
    .byte $38,$01,$02,$CC                   ; 음 56, 길이 1틱, 게이트 2, 음량 204
    .byte $37,$01,$02,$CC                   ; 음 55, 길이 1틱, 게이트 2, 음량 204
    .byte $36,$01,$02,$BB                   ; 음 54, 길이 1틱, 게이트 2, 음량 187
    .byte $35,$01,$02,$BB                   ; 음 53, 길이 1틱, 게이트 2, 음량 187
    .byte $34,$01,$02,$BB                   ; 음 52, 길이 1틱, 게이트 2, 음량 187
    .byte $33,$01,$01,$BB                   ; 음 51, 길이 1틱, 게이트 1, 음량 187
    .byte $38,$01,$02,$99                   ; 음 56, 길이 1틱, 게이트 2, 음량 153
    .byte $37,$01,$02,$99                   ; 음 55, 길이 1틱, 게이트 2, 음량 153
    .byte $36,$01,$02,$99                   ; 음 54, 길이 1틱, 게이트 2, 음량 153
    .byte $35,$01,$02,$99                   ; 음 53, 길이 1틱, 게이트 2, 음량 153
    .byte $34,$01,$02,$88                   ; 음 52, 길이 1틱, 게이트 2, 음량 136
    .byte $33,$01,$01,$88                   ; 음 51, 길이 1틱, 게이트 1, 음량 136
    .byte $FE                               ; 재시작 위치로 점프
    .byte $04,$B8,$48,$FF                   ; 도달하지 않는 나머지
; 소리 번호 $03의 스트림 0. PSG 채널 0, 한 바퀴 384틱, 끝에서 정지. 악기 15,34.
song_03_ch0:
    .byte $C0,$00                           ; 스트림 머리: PSG 채널 
    .byte $B0,$FD                           ; 효과 없음
    .byte $C0,$0F                           ; 악기
    .byte $29,$06,$06,$FF                   ; 음 41, 길이 6틱, 게이트 6, 음량 255
    .byte $C0,$22                           ; 악기
    .byte $17,$0C,$0C,$FF                   ; 음 23, 길이 12틱, 게이트 12, 음량 255
    .byte $14,$1E,$1E,$FF                   ; 음 20, 길이 30틱, 게이트 30, 음량 255
    .byte $12,$24,$24,$FF                   ; 음 18, 길이 36틱, 게이트 36, 음량 255
    .byte $10,$18,$18,$FF                   ; 음 16, 길이 24틱, 게이트 24, 음량 255
    .byte $12,$54,$54,$FF                   ; 음 18, 길이 84틱, 게이트 84, 음량 255
    .byte $C0,$0F                           ; 악기
    .byte $1D,$06,$06,$FF                   ; 음 29, 길이 6틱, 게이트 6, 음량 255
    .byte $C0,$22                           ; 악기
    .byte $17,$0C,$0C,$FF                   ; 음 23, 길이 12틱, 게이트 12, 음량 255
    .byte $14,$1E,$1E,$FF                   ; 음 20, 길이 30틱, 게이트 30, 음량 255
    .byte $12,$24,$24,$FF                   ; 음 18, 길이 36틱, 게이트 36, 음량 255
    .byte $10,$18,$18,$FF                   ; 음 16, 길이 24틱, 게이트 24, 음량 255
    .byte $0F,$30,$31,$FF                   ; 음 15, 길이 48틱, 게이트 49, 음량 255
    .byte $0F,$18,$19,$DD                   ; 음 15, 길이 24틱, 게이트 25, 음량 221
    .byte $0F,$0C,$0C,$AA                   ; 음 15, 길이 12틱, 게이트 12, 음량 170
    .byte $B8,$01                           ; 효과 없음
    .byte $FF                               ; 끝
; 소리 번호 $03의 스트림 1. PSG 채널 1, 한 바퀴 384틱, 끝에서 정지. 악기 12,17.
song_03_ch1:
    .byte $C0,$01                           ; 스트림 머리: PSG 채널 
    .byte $B0,$FD                           ; 효과 없음
    .byte $C0,$0C                           ; 악기
    .byte $A0,$03                           ; 반복
    .byte $17,$06,$01,$FF                   ; 음 23, 길이 6틱, 게이트 1, 음량 255
    .byte $A8,$06                           ; 반복
    .byte $C0,$11                           ; 악기
    .byte $33,$18,$19,$FF                   ; 음 51, 길이 24틱, 게이트 25, 음량 255
    .byte $33,$01,$02,$FF                   ; 음 51, 길이 1틱, 게이트 2, 음량 255
    .byte $33,$01,$02,$EE                   ; 음 51, 길이 1틱, 게이트 2, 음량 238
    .byte $33,$01,$02,$EE                   ; 음 51, 길이 1틱, 게이트 2, 음량 238
    .byte $33,$01,$02,$DD                   ; 음 51, 길이 1틱, 게이트 2, 음량 221
    .byte $33,$01,$02,$DD                   ; 음 51, 길이 1틱, 게이트 2, 음량 221
    .byte $33,$01,$01,$CC                   ; 음 51, 길이 1틱, 게이트 1, 음량 204
    .byte $31,$18,$19,$FF                   ; 음 49, 길이 24틱, 게이트 25, 음량 255
    .byte $31,$02,$04,$FF                   ; 음 49, 길이 2틱, 게이트 4, 음량 255
    .byte $31,$02,$04,$EE                   ; 음 49, 길이 2틱, 게이트 4, 음량 238
    .byte $31,$02,$04,$EE                   ; 음 49, 길이 2틱, 게이트 4, 음량 238
    .byte $31,$02,$04,$DD                   ; 음 49, 길이 2틱, 게이트 4, 음량 221
    .byte $31,$02,$04,$DD                   ; 음 49, 길이 2틱, 게이트 4, 음량 221
    .byte $31,$02,$02,$CC                   ; 음 49, 길이 2틱, 게이트 2, 음량 204
    .byte $2F,$0C,$0C,$FF                   ; 음 47, 길이 12틱, 게이트 12, 음량 255
    .byte $2F,$02,$04,$FF                   ; 음 47, 길이 2틱, 게이트 4, 음량 255
    .byte $2F,$02,$04,$DD                   ; 음 47, 길이 2틱, 게이트 4, 음량 221
    .byte $2F,$02,$04,$DD                   ; 음 47, 길이 2틱, 게이트 4, 음량 221
    .byte $2F,$02,$04,$CC                   ; 음 47, 길이 2틱, 게이트 4, 음량 204
    .byte $2F,$02,$04,$CC                   ; 음 47, 길이 2틱, 게이트 4, 음량 204
    .byte $2F,$02,$02,$BB                   ; 음 47, 길이 2틱, 게이트 2, 음량 187
    .byte $31,$30,$30,$FF                   ; 음 49, 길이 48틱, 게이트 48, 음량 255
    .byte $31,$18,$18,$DD                   ; 음 49, 길이 24틱, 게이트 24, 음량 221
    .byte $31,$0C,$0C,$CC                   ; 음 49, 길이 12틱, 게이트 12, 음량 204
    .byte $C0,$0C                           ; 악기
    .byte $A0,$03                           ; 반복
    .byte $17,$06,$01,$FF                   ; 음 23, 길이 6틱, 게이트 1, 음량 255
    .byte $A8,$06                           ; 반복
    .byte $C0,$11                           ; 악기
    .byte $33,$18,$19,$FF                   ; 음 51, 길이 24틱, 게이트 25, 음량 255
    .byte $33,$01,$02,$FF                   ; 음 51, 길이 1틱, 게이트 2, 음량 255
    .byte $33,$01,$02,$DD                   ; 음 51, 길이 1틱, 게이트 2, 음량 221
    .byte $33,$01,$02,$DD                   ; 음 51, 길이 1틱, 게이트 2, 음량 221
    .byte $33,$01,$02,$CC                   ; 음 51, 길이 1틱, 게이트 2, 음량 204
    .byte $33,$01,$02,$CC                   ; 음 51, 길이 1틱, 게이트 2, 음량 204
    .byte $33,$01,$01,$BB                   ; 음 51, 길이 1틱, 게이트 1, 음량 187
    .byte $31,$18,$19,$FF                   ; 음 49, 길이 24틱, 게이트 25, 음량 255
    .byte $31,$02,$04,$FF                   ; 음 49, 길이 2틱, 게이트 4, 음량 255
    .byte $31,$02,$04,$DD                   ; 음 49, 길이 2틱, 게이트 4, 음량 221
    .byte $31,$02,$04,$DD                   ; 음 49, 길이 2틱, 게이트 4, 음량 221
    .byte $31,$02,$04,$CC                   ; 음 49, 길이 2틱, 게이트 4, 음량 204
    .byte $31,$02,$04,$CC                   ; 음 49, 길이 2틱, 게이트 4, 음량 204
    .byte $31,$02,$02,$BB                   ; 음 49, 길이 2틱, 게이트 2, 음량 187
    .byte $2F,$0C,$0C,$FF                   ; 음 47, 길이 12틱, 게이트 12, 음량 255
    .byte $2F,$02,$04,$FF                   ; 음 47, 길이 2틱, 게이트 4, 음량 255
    .byte $2F,$02,$04,$DD                   ; 음 47, 길이 2틱, 게이트 4, 음량 221
    .byte $2F,$02,$04,$DD                   ; 음 47, 길이 2틱, 게이트 4, 음량 221
    .byte $2F,$02,$04,$CC                   ; 음 47, 길이 2틱, 게이트 4, 음량 204
    .byte $2F,$02,$04,$CC                   ; 음 47, 길이 2틱, 게이트 4, 음량 204
    .byte $2F,$02,$02,$BB                   ; 음 47, 길이 2틱, 게이트 2, 음량 187
    .byte $2E,$18,$18,$EE                   ; 음 46, 길이 24틱, 게이트 24, 음량 238
    .byte $2E,$18,$18,$CC                   ; 음 46, 길이 24틱, 게이트 24, 음량 204
    .byte $2E,$18,$18,$BB                   ; 음 46, 길이 24틱, 게이트 24, 음량 187
    .byte $2E,$0C,$0C,$88                   ; 음 46, 길이 12틱, 게이트 12, 음량 136
    .byte $B8,$01                           ; 효과 없음
    .byte $FF                               ; 끝
; 소리 번호 $03의 스트림 2. PSG 채널 2, 한 바퀴 384틱, 끝에서 정지. 악기 36.
song_03_ch2:
    .byte $C0,$02                           ; 스트림 머리: PSG 채널 
    .byte $B0,$FD                           ; 효과 없음
    .byte $C0,$24                           ; 악기
    .byte $A0,$02                           ; 반복
    .byte $44,$04,$06,$CC                   ; 음 68, 길이 4틱, 게이트 6, 음량 204
    .byte $43,$04,$06,$CC                   ; 음 67, 길이 4틱, 게이트 6, 음량 204
    .byte $A8,$04                           ; 반복
    .byte $A0,$02                           ; 반복
    .byte $44,$04,$06,$DD                   ; 음 68, 길이 4틱, 게이트 6, 음량 221
    .byte $43,$04,$06,$DD                   ; 음 67, 길이 4틱, 게이트 6, 음량 221
    .byte $A8,$04                           ; 반복
    .byte $A0,$02                           ; 반복
    .byte $44,$04,$06,$EE                   ; 음 68, 길이 4틱, 게이트 6, 음량 238
    .byte $43,$04,$06,$EE                   ; 음 67, 길이 4틱, 게이트 6, 음량 238
    .byte $A8,$04                           ; 반복
    .byte $A0,$02                           ; 반복
    .byte $44,$04,$06,$FF                   ; 음 68, 길이 4틱, 게이트 6, 음량 255
    .byte $43,$04,$06,$FF                   ; 음 67, 길이 4틱, 게이트 6, 음량 255
    .byte $A8,$04                           ; 반복
    .byte $A0,$02                           ; 반복
    .byte $44,$04,$06,$EE                   ; 음 68, 길이 4틱, 게이트 6, 음량 238
    .byte $43,$04,$06,$EE                   ; 음 67, 길이 4틱, 게이트 6, 음량 238
    .byte $A8,$04                           ; 반복
    .byte $44,$04,$06,$DD                   ; 음 68, 길이 4틱, 게이트 6, 음량 221
    .byte $43,$04,$06,$DD                   ; 음 67, 길이 4틱, 게이트 6, 음량 221
    .byte $44,$04,$06,$DD                   ; 음 68, 길이 4틱, 게이트 6, 음량 221
    .byte $43,$04,$04,$DD                   ; 음 67, 길이 4틱, 게이트 4, 음량 221
    .byte $A0,$02                           ; 반복
    .byte $42,$04,$06,$CC                   ; 음 66, 길이 4틱, 게이트 6, 음량 204
    .byte $41,$04,$06,$CC                   ; 음 65, 길이 4틱, 게이트 6, 음량 204
    .byte $A8,$04                           ; 반복
    .byte $A0,$02                           ; 반복
    .byte $42,$04,$06,$DD                   ; 음 66, 길이 4틱, 게이트 6, 음량 221
    .byte $41,$04,$06,$DD                   ; 음 65, 길이 4틱, 게이트 6, 음량 221
    .byte $A8,$04                           ; 반복
    .byte $A0,$02                           ; 반복
    .byte $42,$04,$06,$EE                   ; 음 66, 길이 4틱, 게이트 6, 음량 238
    .byte $41,$04,$06,$EE                   ; 음 65, 길이 4틱, 게이트 6, 음량 238
    .byte $A8,$04                           ; 반복
    .byte $A0,$02                           ; 반복
    .byte $42,$04,$06,$FF                   ; 음 66, 길이 4틱, 게이트 6, 음량 255
    .byte $41,$04,$06,$FF                   ; 음 65, 길이 4틱, 게이트 6, 음량 255
    .byte $A8,$04                           ; 반복
    .byte $A0,$02                           ; 반복
    .byte $43,$04,$06,$EE                   ; 음 67, 길이 4틱, 게이트 6, 음량 238
    .byte $42,$04,$06,$EE                   ; 음 66, 길이 4틱, 게이트 6, 음량 238
    .byte $A8,$04                           ; 반복
    .byte $43,$04,$06,$DD                   ; 음 67, 길이 4틱, 게이트 6, 음량 221
    .byte $42,$04,$06,$DD                   ; 음 66, 길이 4틱, 게이트 6, 음량 221
    .byte $43,$04,$06,$DD                   ; 음 67, 길이 4틱, 게이트 6, 음량 221
    .byte $42,$04,$04,$DD                   ; 음 66, 길이 4틱, 게이트 4, 음량 221
    .byte $A0,$02                           ; 반복
    .byte $44,$04,$06,$CC                   ; 음 68, 길이 4틱, 게이트 6, 음량 204
    .byte $43,$04,$06,$CC                   ; 음 67, 길이 4틱, 게이트 6, 음량 204
    .byte $A8,$04                           ; 반복
    .byte $A0,$02                           ; 반복
    .byte $44,$04,$06,$DD                   ; 음 68, 길이 4틱, 게이트 6, 음량 221
    .byte $43,$04,$06,$DD                   ; 음 67, 길이 4틱, 게이트 6, 음량 221
    .byte $A8,$04                           ; 반복
    .byte $A0,$02                           ; 반복
    .byte $44,$04,$06,$EE                   ; 음 68, 길이 4틱, 게이트 6, 음량 238
    .byte $43,$04,$06,$EE                   ; 음 67, 길이 4틱, 게이트 6, 음량 238
    .byte $A8,$04                           ; 반복
    .byte $A0,$02                           ; 반복
    .byte $44,$04,$06,$FF                   ; 음 68, 길이 4틱, 게이트 6, 음량 255
    .byte $43,$04,$06,$FF                   ; 음 67, 길이 4틱, 게이트 6, 음량 255
    .byte $A8,$04                           ; 반복
    .byte $A0,$02                           ; 반복
    .byte $44,$04,$06,$EE                   ; 음 68, 길이 4틱, 게이트 6, 음량 238
    .byte $43,$04,$06,$EE                   ; 음 67, 길이 4틱, 게이트 6, 음량 238
    .byte $A8,$04                           ; 반복
    .byte $44,$04,$06,$DD                   ; 음 68, 길이 4틱, 게이트 6, 음량 221
    .byte $43,$04,$06,$DD                   ; 음 67, 길이 4틱, 게이트 6, 음량 221
    .byte $44,$04,$06,$DD                   ; 음 68, 길이 4틱, 게이트 6, 음량 221
    .byte $43,$04,$04,$DD                   ; 음 67, 길이 4틱, 게이트 4, 음량 221
    .byte $3F,$04,$06,$BB                   ; 음 63, 길이 4틱, 게이트 6, 음량 187
    .byte $3E,$04,$06,$CC                   ; 음 62, 길이 4틱, 게이트 6, 음량 204
    .byte $3F,$04,$06,$DD                   ; 음 63, 길이 4틱, 게이트 6, 음량 221
    .byte $3E,$04,$04,$EE                   ; 음 62, 길이 4틱, 게이트 4, 음량 238
    .byte $3F,$04,$06,$FF                   ; 음 63, 길이 4틱, 게이트 6, 음량 255
    .byte $3E,$04,$06,$FF                   ; 음 62, 길이 4틱, 게이트 6, 음량 255
    .byte $3F,$04,$06,$FF                   ; 음 63, 길이 4틱, 게이트 6, 음량 255
    .byte $3E,$04,$04,$FF                   ; 음 62, 길이 4틱, 게이트 4, 음량 255
    .byte $3F,$04,$06,$EE                   ; 음 63, 길이 4틱, 게이트 6, 음량 238
    .byte $3E,$04,$06,$DD                   ; 음 62, 길이 4틱, 게이트 6, 음량 221
    .byte $3F,$04,$06,$CC                   ; 음 63, 길이 4틱, 게이트 6, 음량 204
    .byte $3E,$04,$04,$CC                   ; 음 62, 길이 4틱, 게이트 4, 음량 204
    .byte $3F,$04,$06,$BB                   ; 음 63, 길이 4틱, 게이트 6, 음량 187
    .byte $3E,$04,$06,$BB                   ; 음 62, 길이 4틱, 게이트 6, 음량 187
    .byte $3F,$04,$06,$BB                   ; 음 63, 길이 4틱, 게이트 6, 음량 187
    .byte $3E,$04,$04,$BB                   ; 음 62, 길이 4틱, 게이트 4, 음량 187
    .byte $3F,$04,$06,$AA                   ; 음 63, 길이 4틱, 게이트 6, 음량 170
    .byte $3E,$04,$06,$99                   ; 음 62, 길이 4틱, 게이트 6, 음량 153
    .byte $3F,$04,$06,$88                   ; 음 63, 길이 4틱, 게이트 6, 음량 136
    .byte $3E,$04,$04,$77                   ; 음 62, 길이 4틱, 게이트 4, 음량 119
    .byte $3F,$04,$06,$99                   ; 음 63, 길이 4틱, 게이트 6, 음량 153
    .byte $3E,$04,$06,$88                   ; 음 62, 길이 4틱, 게이트 6, 음량 136
    .byte $3F,$04,$06,$77                   ; 음 63, 길이 4틱, 게이트 6, 음량 119
    .byte $3E,$04,$04,$77                   ; 음 62, 길이 4틱, 게이트 4, 음량 119
    .byte $B8,$14                           ; 효과 없음
    .byte $FF                               ; 끝
; 소리 번호 $03의 스트림 3. PSG 채널 3, 한 바퀴 384틱, 끝에서 정지. 악기 3,12,30,43.
song_03_ch3:
    .byte $C0,$03                           ; 스트림 머리: PSG 채널 
    .byte $B0,$FD                           ; 효과 없음
    .byte $A0,$02                           ; 반복
    .byte $C0,$0C                           ; 악기
    .byte $14,$06,$01,$FF                   ; 음 20, 길이 6틱, 게이트 1, 음량 255
    .byte $C0,$2B                           ; 악기
    .byte $14,$06,$06,$FF                   ; 음 20, 길이 6틱, 게이트 6, 음량 255
    .byte $A8,$06                           ; 반복
    .byte $C0,$1E                           ; 악기
    .byte $2D,$01,$02,$FF                   ; 음 45, 길이 1틱, 게이트 2, 음량 255
    .byte $2C,$01,$02,$FF                   ; 음 44, 길이 1틱, 게이트 2, 음량 255
    .byte $2B,$01,$02,$FF                   ; 음 43, 길이 1틱, 게이트 2, 음량 255
    .byte $2A,$01,$02,$FF                   ; 음 42, 길이 1틱, 게이트 2, 음량 255
    .byte $29,$01,$02,$FF                   ; 음 41, 길이 1틱, 게이트 2, 음량 255
    .byte $28,$01,$01,$FF                   ; 음 40, 길이 1틱, 게이트 1, 음량 255
    .byte $C0,$0C                           ; 악기
    .byte $A0,$03                           ; 반복
    .byte $14,$06,$01,$FF                   ; 음 20, 길이 6틱, 게이트 1, 음량 255
    .byte $A8,$06                           ; 반복
    .byte $C0,$2B                           ; 악기
    .byte $14,$06,$06,$FF                   ; 음 20, 길이 6틱, 게이트 6, 음량 255
    .byte $C0,$0C                           ; 악기
    .byte $A0,$04                           ; 반복
    .byte $14,$06,$01,$FF                   ; 음 20, 길이 6틱, 게이트 1, 음량 255
    .byte $A8,$06                           ; 반복
    .byte $C0,$1E                           ; 악기
    .byte $2D,$01,$02,$FF                   ; 음 45, 길이 1틱, 게이트 2, 음량 255
    .byte $2C,$01,$02,$FF                   ; 음 44, 길이 1틱, 게이트 2, 음량 255
    .byte $2B,$01,$02,$FF                   ; 음 43, 길이 1틱, 게이트 2, 음량 255
    .byte $2A,$01,$02,$FF                   ; 음 42, 길이 1틱, 게이트 2, 음량 255
    .byte $29,$01,$02,$FF                   ; 음 41, 길이 1틱, 게이트 2, 음량 255
    .byte $28,$01,$01,$FF                   ; 음 40, 길이 1틱, 게이트 1, 음량 255
    .byte $C0,$2B                           ; 악기
    .byte $14,$06,$06,$FF                   ; 음 20, 길이 6틱, 게이트 6, 음량 255
    .byte $14,$06,$06,$FF                   ; 음 20, 길이 6틱, 게이트 6, 음량 255
    .byte $C0,$0C                           ; 악기
    .byte $14,$06,$01,$FF                   ; 음 20, 길이 6틱, 게이트 1, 음량 255
    .byte $14,$06,$01,$FF                   ; 음 20, 길이 6틱, 게이트 1, 음량 255
    .byte $C0,$2B                           ; 악기
    .byte $14,$06,$06,$FF                   ; 음 20, 길이 6틱, 게이트 6, 음량 255
    .byte $14,$06,$06,$FF                   ; 음 20, 길이 6틱, 게이트 6, 음량 255
    .byte $C0,$1E                           ; 악기
    .byte $2D,$01,$02,$FF                   ; 음 45, 길이 1틱, 게이트 2, 음량 255
    .byte $2C,$01,$02,$FF                   ; 음 44, 길이 1틱, 게이트 2, 음량 255
    .byte $2B,$01,$02,$FF                   ; 음 43, 길이 1틱, 게이트 2, 음량 255
    .byte $2A,$01,$02,$FF                   ; 음 42, 길이 1틱, 게이트 2, 음량 255
    .byte $29,$01,$02,$FF                   ; 음 41, 길이 1틱, 게이트 2, 음량 255
    .byte $28,$01,$01,$FF                   ; 음 40, 길이 1틱, 게이트 1, 음량 255
    .byte $C0,$0C                           ; 악기
    .byte $A0,$03                           ; 반복
    .byte $14,$06,$01,$FF                   ; 음 20, 길이 6틱, 게이트 1, 음량 255
    .byte $A8,$06                           ; 반복
    .byte $C0,$1E                           ; 악기
    .byte $2D,$01,$02,$FF                   ; 음 45, 길이 1틱, 게이트 2, 음량 255
    .byte $2C,$01,$02,$FF                   ; 음 44, 길이 1틱, 게이트 2, 음량 255
    .byte $2B,$01,$02,$FF                   ; 음 43, 길이 1틱, 게이트 2, 음량 255
    .byte $2A,$01,$02,$FF                   ; 음 42, 길이 1틱, 게이트 2, 음량 255
    .byte $29,$01,$02,$FF                   ; 음 41, 길이 1틱, 게이트 2, 음량 255
    .byte $28,$01,$01,$FF                   ; 음 40, 길이 1틱, 게이트 1, 음량 255
    .byte $C0,$0C                           ; 악기
    .byte $A0,$04                           ; 반복
    .byte $14,$06,$01,$FF                   ; 음 20, 길이 6틱, 게이트 1, 음량 255
    .byte $A8,$06                           ; 반복
    .byte $C0,$1E                           ; 악기
    .byte $2D,$01,$02,$FF                   ; 음 45, 길이 1틱, 게이트 2, 음량 255
    .byte $2C,$01,$02,$FF                   ; 음 44, 길이 1틱, 게이트 2, 음량 255
    .byte $2B,$01,$02,$FF                   ; 음 43, 길이 1틱, 게이트 2, 음량 255
    .byte $2A,$01,$02,$FF                   ; 음 42, 길이 1틱, 게이트 2, 음량 255
    .byte $29,$01,$02,$FF                   ; 음 41, 길이 1틱, 게이트 2, 음량 255
    .byte $28,$01,$01,$FF                   ; 음 40, 길이 1틱, 게이트 1, 음량 255
    .byte $C0,$2B                           ; 악기
    .byte $14,$06,$06,$FF                   ; 음 20, 길이 6틱, 게이트 6, 음량 255
    .byte $14,$06,$06,$FF                   ; 음 20, 길이 6틱, 게이트 6, 음량 255
    .byte $A0,$02                           ; 반복
    .byte $C0,$0C                           ; 악기
    .byte $14,$06,$01,$FF                   ; 음 20, 길이 6틱, 게이트 1, 음량 255
    .byte $C0,$2B                           ; 악기
    .byte $14,$06,$06,$FF                   ; 음 20, 길이 6틱, 게이트 6, 음량 255
    .byte $A8,$06                           ; 반복
    .byte $C0,$1E                           ; 악기
    .byte $2D,$01,$02,$FF                   ; 음 45, 길이 1틱, 게이트 2, 음량 255
    .byte $2C,$01,$02,$FF                   ; 음 44, 길이 1틱, 게이트 2, 음량 255
    .byte $2B,$01,$02,$FF                   ; 음 43, 길이 1틱, 게이트 2, 음량 255
    .byte $2A,$01,$02,$FF                   ; 음 42, 길이 1틱, 게이트 2, 음량 255
    .byte $29,$01,$02,$FF                   ; 음 41, 길이 1틱, 게이트 2, 음량 255
    .byte $28,$01,$01,$FF                   ; 음 40, 길이 1틱, 게이트 1, 음량 255
    .byte $C0,$0C                           ; 악기
    .byte $A0,$03                           ; 반복
    .byte $14,$06,$01,$FF                   ; 음 20, 길이 6틱, 게이트 1, 음량 255
    .byte $A8,$06                           ; 반복
    .byte $C0,$2B                           ; 악기
    .byte $14,$06,$06,$FF                   ; 음 20, 길이 6틱, 게이트 6, 음량 255
    .byte $C0,$0C                           ; 악기
    .byte $A0,$04                           ; 반복
    .byte $14,$06,$01,$FF                   ; 음 20, 길이 6틱, 게이트 1, 음량 255
    .byte $A8,$06                           ; 반복
    .byte $C0,$1E                           ; 악기
    .byte $2D,$01,$02,$FF                   ; 음 45, 길이 1틱, 게이트 2, 음량 255
    .byte $2C,$01,$02,$FF                   ; 음 44, 길이 1틱, 게이트 2, 음량 255
    .byte $2B,$01,$02,$FF                   ; 음 43, 길이 1틱, 게이트 2, 음량 255
    .byte $2A,$01,$02,$FF                   ; 음 42, 길이 1틱, 게이트 2, 음량 255
    .byte $29,$01,$02,$FF                   ; 음 41, 길이 1틱, 게이트 2, 음량 255
    .byte $28,$01,$01,$FF                   ; 음 40, 길이 1틱, 게이트 1, 음량 255
    .byte $C0,$2B                           ; 악기
    .byte $14,$06,$06,$FF                   ; 음 20, 길이 6틱, 게이트 6, 음량 255
    .byte $14,$06,$06,$FF                   ; 음 20, 길이 6틱, 게이트 6, 음량 255
    .byte $C0,$0C                           ; 악기
    .byte $14,$06,$01,$FF                   ; 음 20, 길이 6틱, 게이트 1, 음량 255
    .byte $14,$06,$01,$FF                   ; 음 20, 길이 6틱, 게이트 1, 음량 255
    .byte $C0,$03                           ; 악기
    .byte $1E,$0C,$08,$FF                   ; 음 30, 길이 12틱, 게이트 8, 음량 255
    .byte $1E,$0C,$08,$EE                   ; 음 30, 길이 12틱, 게이트 8, 음량 238
    .byte $1E,$0C,$08,$EE                   ; 음 30, 길이 12틱, 게이트 8, 음량 238
    .byte $1E,$0C,$08,$DD                   ; 음 30, 길이 12틱, 게이트 8, 음량 221
    .byte $1E,$0C,$08,$AA                   ; 음 30, 길이 12틱, 게이트 8, 음량 170
    .byte $1E,$0C,$08,$88                   ; 음 30, 길이 12틱, 게이트 8, 음량 136
    .byte $1E,$0C,$08,$55                   ; 음 30, 길이 12틱, 게이트 8, 음량 85
    .byte $B8,$14                           ; 효과 없음
    .byte $FF                               ; 끝
; 소리 번호 $04의 스트림 0. PSG 채널 0, 한 바퀴 216틱, 끝에서 정지. 악기 8,26,39.
song_04_ch0:
    .byte $C0,$00                           ; 스트림 머리: PSG 채널 
    .byte $B0,$FD                           ; 효과 없음
    .byte $C0,$08                           ; 악기
    .byte $3B,$06,$06,$00                   ; 음 59, 길이 6틱, 게이트 6, 음량 0
    .byte $3B,$09,$09,$EE                   ; 음 59, 길이 9틱, 게이트 9, 음량 238
    .byte $3B,$09,$09,$EE                   ; 음 59, 길이 9틱, 게이트 9, 음량 238
    .byte $3A,$09,$09,$EE                   ; 음 58, 길이 9틱, 게이트 9, 음량 238
    .byte $3A,$09,$09,$CC                   ; 음 58, 길이 9틱, 게이트 9, 음량 204
    .byte $39,$09,$09,$EE                   ; 음 57, 길이 9틱, 게이트 9, 음량 238
    .byte $39,$09,$09,$CC                   ; 음 57, 길이 9틱, 게이트 9, 음량 204
    .byte $C0,$27                           ; 악기
    .byte $43,$18,$18,$FF                   ; 음 67, 길이 24틱, 게이트 24, 음량 255
    .byte $43,$06,$06,$EE                   ; 음 67, 길이 6틱, 게이트 6, 음량 238
    .byte $43,$06,$06,$CC                   ; 음 67, 길이 6틱, 게이트 6, 음량 204
    .byte $43,$06,$06,$AA                   ; 음 67, 길이 6틱, 게이트 6, 음량 170
    .byte $C0,$1A                           ; 악기
    .byte $40,$09,$09,$FF                   ; 음 64, 길이 9틱, 게이트 9, 음량 255
    .byte $40,$09,$09,$CC                   ; 음 64, 길이 9틱, 게이트 9, 음량 204
    .byte $42,$09,$09,$FF                   ; 음 66, 길이 9틱, 게이트 9, 음량 255
    .byte $42,$09,$09,$CC                   ; 음 66, 길이 9틱, 게이트 9, 음량 204
    .byte $44,$30,$31,$FF                   ; 음 68, 길이 48틱, 게이트 49, 음량 255
    .byte $44,$0A,$31,$DD                   ; 음 68, 길이 10틱, 게이트 49, 음량 221
    .byte $44,$0A,$31,$BB                   ; 음 68, 길이 10틱, 게이트 49, 음량 187
    .byte $44,$0A,$0A,$99                   ; 음 68, 길이 10틱, 게이트 10, 음량 153
    .byte $B8,$30                           ; 효과 없음
    .byte $FF                               ; 끝
; 소리 번호 $04의 스트림 1. PSG 채널 1, 한 바퀴 216틱, 끝에서 정지. 악기 8,9,39.
song_04_ch1:
    .byte $C0,$01                           ; 스트림 머리: PSG 채널 
    .byte $B0,$FD                           ; 효과 없음
    .byte $C0,$08                           ; 악기
    .byte $36,$06,$06,$00                   ; 음 54, 길이 6틱, 게이트 6, 음량 0
    .byte $36,$09,$09,$EE                   ; 음 54, 길이 9틱, 게이트 9, 음량 238
    .byte $36,$09,$09,$CC                   ; 음 54, 길이 9틱, 게이트 9, 음량 204
    .byte $35,$09,$09,$EE                   ; 음 53, 길이 9틱, 게이트 9, 음량 238
    .byte $35,$09,$09,$CC                   ; 음 53, 길이 9틱, 게이트 9, 음량 204
    .byte $34,$09,$09,$EE                   ; 음 52, 길이 9틱, 게이트 9, 음량 238
    .byte $34,$09,$09,$CC                   ; 음 52, 길이 9틱, 게이트 9, 음량 204
    .byte $C0,$27                           ; 악기
    .byte $3D,$18,$18,$FF                   ; 음 61, 길이 24틱, 게이트 24, 음량 255
    .byte $3D,$06,$06,$EE                   ; 음 61, 길이 6틱, 게이트 6, 음량 238
    .byte $C0,$09                           ; 악기
    .byte $08,$06,$06,$FF                   ; 음 8, 길이 6틱, 게이트 6, 음량 255
    .byte $08,$06,$06,$FF                   ; 음 8, 길이 6틱, 게이트 6, 음량 255
    .byte $C0,$08                           ; 악기
    .byte $3B,$09,$09,$FF                   ; 음 59, 길이 9틱, 게이트 9, 음량 255
    .byte $3B,$09,$09,$CC                   ; 음 59, 길이 9틱, 게이트 9, 음량 204
    .byte $3D,$09,$09,$FF                   ; 음 61, 길이 9틱, 게이트 9, 음량 255
    .byte $3D,$09,$09,$CC                   ; 음 61, 길이 9틱, 게이트 9, 음량 204
    .byte $3F,$30,$31,$FF                   ; 음 63, 길이 48틱, 게이트 49, 음량 255
    .byte $3F,$0A,$31,$DD                   ; 음 63, 길이 10틱, 게이트 49, 음량 221
    .byte $3F,$0A,$31,$BB                   ; 음 63, 길이 10틱, 게이트 49, 음량 187
    .byte $3F,$0A,$0A,$99                   ; 음 63, 길이 10틱, 게이트 10, 음량 153
    .byte $B8,$30                           ; 효과 없음
    .byte $FF                               ; 끝
; 소리 번호 $04의 스트림 2. PSG 채널 2, 한 바퀴 216틱, 끝에서 정지. 악기 34.
song_04_ch2:
    .byte $C0,$02                           ; 스트림 머리: PSG 채널 
    .byte $B0,$FD                           ; 효과 없음
    .byte $C0,$22                           ; 악기
    .byte $17,$06,$06,$00                   ; 음 23, 길이 6틱, 게이트 6, 음량 0
    .byte $23,$06,$04,$EE                   ; 음 35, 길이 6틱, 게이트 4, 음량 238
    .byte $26,$06,$04,$EE                   ; 음 38, 길이 6틱, 게이트 4, 음량 238
    .byte $21,$06,$04,$EE                   ; 음 33, 길이 6틱, 게이트 4, 음량 238
    .byte $22,$06,$04,$EE                   ; 음 34, 길이 6틱, 게이트 4, 음량 238
    .byte $25,$06,$04,$EE                   ; 음 37, 길이 6틱, 게이트 4, 음량 238
    .byte $20,$06,$04,$EE                   ; 음 32, 길이 6틱, 게이트 4, 음량 238
    .byte $21,$0C,$08,$EE                   ; 음 33, 길이 12틱, 게이트 8, 음량 238
    .byte $20,$06,$04,$EE                   ; 음 32, 길이 6틱, 게이트 4, 음량 238
    .byte $1F,$06,$04,$EE                   ; 음 31, 길이 6틱, 게이트 4, 음량 238
    .byte $1F,$06,$04,$EE                   ; 음 31, 길이 6틱, 게이트 4, 음량 238
    .byte $1E,$06,$04,$EE                   ; 음 30, 길이 6틱, 게이트 4, 음량 238
    .byte $1E,$06,$04,$EE                   ; 음 30, 길이 6틱, 게이트 4, 음량 238
    .byte $1D,$06,$04,$EE                   ; 음 29, 길이 6틱, 게이트 4, 음량 238
    .byte $1D,$06,$07,$EE                   ; 음 29, 길이 6틱, 게이트 7, 음량 238
    .byte $1D,$06,$04,$EE                   ; 음 29, 길이 6틱, 게이트 4, 음량 238
    .byte $1C,$06,$04,$EE                   ; 음 28, 길이 6틱, 게이트 4, 음량 238
    .byte $20,$06,$04,$EE                   ; 음 32, 길이 6틱, 게이트 4, 음량 238
    .byte $23,$06,$04,$EE                   ; 음 35, 길이 6틱, 게이트 4, 음량 238
    .byte $1E,$06,$04,$EE                   ; 음 30, 길이 6틱, 게이트 4, 음량 238
    .byte $22,$06,$04,$EE                   ; 음 34, 길이 6틱, 게이트 4, 음량 238
    .byte $25,$06,$04,$EE                   ; 음 37, 길이 6틱, 게이트 4, 음량 238
    .byte $20,$30,$31,$EE                   ; 음 32, 길이 48틱, 게이트 49, 음량 238
    .byte $20,$04,$05,$EE                   ; 음 32, 길이 4틱, 게이트 5, 음량 238
    .byte $20,$04,$05,$EE                   ; 음 32, 길이 4틱, 게이트 5, 음량 238
    .byte $20,$04,$05,$EE                   ; 음 32, 길이 4틱, 게이트 5, 음량 238
    .byte $20,$04,$05,$DD                   ; 음 32, 길이 4틱, 게이트 5, 음량 221
    .byte $20,$04,$05,$DD                   ; 음 32, 길이 4틱, 게이트 5, 음량 221
    .byte $20,$02,$03,$DD                   ; 음 32, 길이 2틱, 게이트 3, 음량 221
    .byte $20,$02,$03,$DD                   ; 음 32, 길이 2틱, 게이트 3, 음량 221
    .byte $20,$02,$03,$CC                   ; 음 32, 길이 2틱, 게이트 3, 음량 204
    .byte $20,$02,$03,$BB                   ; 음 32, 길이 2틱, 게이트 3, 음량 187
    .byte $20,$02,$02,$99                   ; 음 32, 길이 2틱, 게이트 2, 음량 153
    .byte $B8,$18                           ; 효과 없음
    .byte $FF                               ; 끝
; 소리 번호 $04의 스트림 3. PSG 채널 3, 한 바퀴 216틱, 끝에서 정지. 악기 9,12,16,41,43.
song_04_ch3:
    .byte $C0,$03                           ; 스트림 머리: PSG 채널 
    .byte $B0,$FD                           ; 효과 없음
    .byte $C0,$0C                           ; 악기
    .byte $0F,$0C,$0C,$FF                   ; 음 15, 길이 12틱, 게이트 12, 음량 255
    .byte $C0,$0C                           ; 악기
    .byte $14,$06,$01,$FF                   ; 음 20, 길이 6틱, 게이트 1, 음량 255
    .byte $14,$06,$01,$FF                   ; 음 20, 길이 6틱, 게이트 1, 음량 255
    .byte $C0,$09                           ; 악기
    .byte $08,$0C,$06,$FF                   ; 음 8, 길이 12틱, 게이트 6, 음량 255
    .byte $C0,$29                           ; 악기
    .byte $14,$06,$01,$FF                   ; 음 20, 길이 6틱, 게이트 1, 음량 255
    .byte $14,$06,$01,$FF                   ; 음 20, 길이 6틱, 게이트 1, 음량 255
    .byte $C0,$0C                           ; 악기
    .byte $0F,$0C,$0C,$FF                   ; 음 15, 길이 12틱, 게이트 12, 음량 255
    .byte $C0,$0C                           ; 악기
    .byte $14,$06,$01,$FF                   ; 음 20, 길이 6틱, 게이트 1, 음량 255
    .byte $14,$06,$01,$FF                   ; 음 20, 길이 6틱, 게이트 1, 음량 255
    .byte $C0,$09                           ; 악기
    .byte $08,$0C,$06,$FF                   ; 음 8, 길이 12틱, 게이트 6, 음량 255
    .byte $C0,$0C                           ; 악기
    .byte $14,$06,$01,$FF                   ; 음 20, 길이 6틱, 게이트 1, 음량 255
    .byte $14,$06,$01,$FF                   ; 음 20, 길이 6틱, 게이트 1, 음량 255
    .byte $C0,$2B                           ; 악기
    .byte $19,$01,$03,$EE                   ; 음 25, 길이 1틱, 게이트 3, 음량 238
    .byte $17,$01,$03,$EE                   ; 음 23, 길이 1틱, 게이트 3, 음량 238
    .byte $15,$01,$03,$EE                   ; 음 21, 길이 1틱, 게이트 3, 음량 238
    .byte $13,$01,$03,$EE                   ; 음 19, 길이 1틱, 게이트 3, 음량 238
    .byte $11,$01,$03,$DD                   ; 음 17, 길이 1틱, 게이트 3, 음량 221
    .byte $0F,$01,$01,$DD                   ; 음 15, 길이 1틱, 게이트 1, 음량 221
    .byte $C0,$0C                           ; 악기
    .byte $0F,$06,$06,$FF                   ; 음 15, 길이 6틱, 게이트 6, 음량 255
    .byte $C0,$0C                           ; 악기
    .byte $14,$06,$01,$FF                   ; 음 20, 길이 6틱, 게이트 1, 음량 255
    .byte $14,$06,$01,$FF                   ; 음 20, 길이 6틱, 게이트 1, 음량 255
    .byte $C0,$09                           ; 악기
    .byte $08,$0C,$06,$FF                   ; 음 8, 길이 12틱, 게이트 6, 음량 255
    .byte $C0,$29                           ; 악기
    .byte $14,$06,$01,$FF                   ; 음 20, 길이 6틱, 게이트 1, 음량 255
    .byte $C0,$10                           ; 악기
    .byte $20,$30,$31,$FF                   ; 음 32, 길이 48틱, 게이트 49, 음량 255
    .byte $20,$04,$05,$FF                   ; 음 32, 길이 4틱, 게이트 5, 음량 255
    .byte $20,$04,$05,$FF                   ; 음 32, 길이 4틱, 게이트 5, 음량 255
    .byte $20,$04,$05,$FF                   ; 음 32, 길이 4틱, 게이트 5, 음량 255
    .byte $20,$04,$05,$EE                   ; 음 32, 길이 4틱, 게이트 5, 음량 238
    .byte $20,$04,$05,$EE                   ; 음 32, 길이 4틱, 게이트 5, 음량 238
    .byte $20,$02,$03,$EE                   ; 음 32, 길이 2틱, 게이트 3, 음량 238
    .byte $20,$02,$03,$EE                   ; 음 32, 길이 2틱, 게이트 3, 음량 238
    .byte $20,$02,$03,$CC                   ; 음 32, 길이 2틱, 게이트 3, 음량 204
    .byte $20,$02,$03,$BB                   ; 음 32, 길이 2틱, 게이트 3, 음량 187
    .byte $20,$02,$02,$99                   ; 음 32, 길이 2틱, 게이트 2, 음량 153
    .byte $B8,$01                           ; 효과 없음
    .byte $FF                               ; 끝
; 소리 번호 $05의 스트림 0. PSG 채널 0, 한 바퀴 234틱, 끝에서 정지. 악기 16.
song_05_ch0:
    .byte $C0,$00                           ; 스트림 머리: PSG 채널 
    .byte $B0,$FD                           ; 효과 없음
    .byte $C0,$10                           ; 악기
    .byte $10,$0C,$0C,$FF                   ; 음 16, 길이 12틱, 게이트 12, 음량 255
    .byte $10,$06,$06,$CC                   ; 음 16, 길이 6틱, 게이트 6, 음량 204
    .byte $10,$06,$06,$AA                   ; 음 16, 길이 6틱, 게이트 6, 음량 170
    .byte $12,$0C,$0C,$FF                   ; 음 18, 길이 12틱, 게이트 12, 음량 255
    .byte $12,$06,$06,$CC                   ; 음 18, 길이 6틱, 게이트 6, 음량 204
    .byte $12,$06,$06,$AA                   ; 음 18, 길이 6틱, 게이트 6, 음량 170
    .byte $14,$0C,$0C,$FF                   ; 음 20, 길이 12틱, 게이트 12, 음량 255
    .byte $14,$06,$06,$CC                   ; 음 20, 길이 6틱, 게이트 6, 음량 204
    .byte $14,$06,$06,$AA                   ; 음 20, 길이 6틱, 게이트 6, 음량 170
    .byte $16,$0C,$0C,$FF                   ; 음 22, 길이 12틱, 게이트 12, 음량 255
    .byte $16,$06,$06,$CC                   ; 음 22, 길이 6틱, 게이트 6, 음량 204
    .byte $16,$06,$06,$AA                   ; 음 22, 길이 6틱, 게이트 6, 음량 170
    .byte $17,$0C,$0C,$FF                   ; 음 23, 길이 12틱, 게이트 12, 음량 255
    .byte $17,$06,$06,$CC                   ; 음 23, 길이 6틱, 게이트 6, 음량 204
    .byte $17,$06,$06,$AA                   ; 음 23, 길이 6틱, 게이트 6, 음량 170
    .byte $19,$0C,$0C,$FF                   ; 음 25, 길이 12틱, 게이트 12, 음량 255
    .byte $19,$06,$06,$CC                   ; 음 25, 길이 6틱, 게이트 6, 음량 204
    .byte $19,$06,$06,$AA                   ; 음 25, 길이 6틱, 게이트 6, 음량 170
    .byte $03,$0C,$0C,$FF                   ; 음 3, 길이 12틱, 게이트 12, 음량 255
    .byte $03,$06,$06,$CC                   ; 음 3, 길이 6틱, 게이트 6, 음량 204
    .byte $0F,$0C,$0C,$FF                   ; 음 15, 길이 12틱, 게이트 12, 음량 255
    .byte $0F,$06,$06,$CC                   ; 음 15, 길이 6틱, 게이트 6, 음량 204
    .byte $1B,$0C,$0C,$FF                   ; 음 27, 길이 12틱, 게이트 12, 음량 255
    .byte $1B,$06,$06,$CC                   ; 음 27, 길이 6틱, 게이트 6, 음량 204
    .byte $27,$18,$18,$FF                   ; 음 39, 길이 24틱, 게이트 24, 음량 255
    .byte $27,$06,$06,$CC                   ; 음 39, 길이 6틱, 게이트 6, 음량 204
    .byte $27,$06,$06,$AA                   ; 음 39, 길이 6틱, 게이트 6, 음량 170
    .byte $B8,$10                           ; 효과 없음
    .byte $FF                               ; 끝
; 소리 번호 $05의 스트림 1. PSG 채널 1, 한 바퀴 234틱, 끝에서 정지. 악기 41.
song_05_ch1:
    .byte $C0,$01                           ; 스트림 머리: PSG 채널 
    .byte $B0,$FD                           ; 효과 없음
    .byte $C0,$29                           ; 악기
    .byte $1C,$06,$06,$FF                   ; 음 28, 길이 6틱, 게이트 6, 음량 255
    .byte $23,$06,$06,$FF                   ; 음 35, 길이 6틱, 게이트 6, 음량 255
    .byte $20,$06,$06,$FF                   ; 음 32, 길이 6틱, 게이트 6, 음량 255
    .byte $1C,$06,$06,$FF                   ; 음 28, 길이 6틱, 게이트 6, 음량 255
    .byte $1E,$06,$06,$FF                   ; 음 30, 길이 6틱, 게이트 6, 음량 255
    .byte $25,$06,$06,$FF                   ; 음 37, 길이 6틱, 게이트 6, 음량 255
    .byte $22,$06,$06,$FF                   ; 음 34, 길이 6틱, 게이트 6, 음량 255
    .byte $1E,$06,$06,$FF                   ; 음 30, 길이 6틱, 게이트 6, 음량 255
    .byte $20,$06,$06,$FF                   ; 음 32, 길이 6틱, 게이트 6, 음량 255
    .byte $27,$06,$06,$FF                   ; 음 39, 길이 6틱, 게이트 6, 음량 255
    .byte $23,$06,$06,$FF                   ; 음 35, 길이 6틱, 게이트 6, 음량 255
    .byte $20,$06,$06,$FF                   ; 음 32, 길이 6틱, 게이트 6, 음량 255
    .byte $22,$06,$06,$FF                   ; 음 34, 길이 6틱, 게이트 6, 음량 255
    .byte $29,$06,$06,$FF                   ; 음 41, 길이 6틱, 게이트 6, 음량 255
    .byte $25,$06,$06,$FF                   ; 음 37, 길이 6틱, 게이트 6, 음량 255
    .byte $22,$06,$06,$FF                   ; 음 34, 길이 6틱, 게이트 6, 음량 255
    .byte $23,$06,$06,$FF                   ; 음 35, 길이 6틱, 게이트 6, 음량 255
    .byte $2A,$06,$06,$FF                   ; 음 42, 길이 6틱, 게이트 6, 음량 255
    .byte $27,$06,$06,$FF                   ; 음 39, 길이 6틱, 게이트 6, 음량 255
    .byte $23,$06,$06,$FF                   ; 음 35, 길이 6틱, 게이트 6, 음량 255
    .byte $25,$06,$06,$FF                   ; 음 37, 길이 6틱, 게이트 6, 음량 255
    .byte $2C,$06,$06,$FF                   ; 음 44, 길이 6틱, 게이트 6, 음량 255
    .byte $29,$06,$06,$FF                   ; 음 41, 길이 6틱, 게이트 6, 음량 255
    .byte $25,$06,$06,$FF                   ; 음 37, 길이 6틱, 게이트 6, 음량 255
    .byte $0F,$12,$12,$FF                   ; 음 15, 길이 18틱, 게이트 18, 음량 255
    .byte $1B,$12,$12,$FF                   ; 음 27, 길이 18틱, 게이트 18, 음량 255
    .byte $27,$12,$12,$FF                   ; 음 39, 길이 18틱, 게이트 18, 음량 255
    .byte $33,$24,$24,$FF                   ; 음 51, 길이 36틱, 게이트 36, 음량 255
    .byte $B8,$24                           ; 효과 없음
    .byte $FF                               ; 끝
; 소리 번호 $05의 스트림 2. PSG 채널 2, 한 바퀴 234틱, 끝에서 정지. 악기 8.
song_05_ch2:
    .byte $C0,$02                           ; 스트림 머리: PSG 채널 
    .byte $B0,$FD                           ; 효과 없음
    .byte $C0,$08                           ; 악기
    .byte $34,$0C,$0C,$FF                   ; 음 52, 길이 12틱, 게이트 12, 음량 255
    .byte $34,$06,$06,$CC                   ; 음 52, 길이 6틱, 게이트 6, 음량 204
    .byte $34,$06,$06,$AA                   ; 음 52, 길이 6틱, 게이트 6, 음량 170
    .byte $36,$0C,$0C,$FF                   ; 음 54, 길이 12틱, 게이트 12, 음량 255
    .byte $36,$06,$06,$CC                   ; 음 54, 길이 6틱, 게이트 6, 음량 204
    .byte $36,$06,$06,$AA                   ; 음 54, 길이 6틱, 게이트 6, 음량 170
    .byte $38,$0C,$0C,$FF                   ; 음 56, 길이 12틱, 게이트 12, 음량 255
    .byte $38,$06,$06,$CC                   ; 음 56, 길이 6틱, 게이트 6, 음량 204
    .byte $38,$06,$06,$AA                   ; 음 56, 길이 6틱, 게이트 6, 음량 170
    .byte $3A,$0C,$0C,$FF                   ; 음 58, 길이 12틱, 게이트 12, 음량 255
    .byte $3A,$06,$06,$CC                   ; 음 58, 길이 6틱, 게이트 6, 음량 204
    .byte $3A,$06,$06,$AA                   ; 음 58, 길이 6틱, 게이트 6, 음량 170
    .byte $3B,$0C,$0C,$FF                   ; 음 59, 길이 12틱, 게이트 12, 음량 255
    .byte $3B,$06,$06,$CC                   ; 음 59, 길이 6틱, 게이트 6, 음량 204
    .byte $3B,$06,$06,$AA                   ; 음 59, 길이 6틱, 게이트 6, 음량 170
    .byte $3D,$0C,$0C,$FF                   ; 음 61, 길이 12틱, 게이트 12, 음량 255
    .byte $3D,$06,$06,$CC                   ; 음 61, 길이 6틱, 게이트 6, 음량 204
    .byte $3D,$06,$06,$AA                   ; 음 61, 길이 6틱, 게이트 6, 음량 170
    .byte $27,$0C,$0C,$FF                   ; 음 39, 길이 12틱, 게이트 12, 음량 255
    .byte $27,$06,$06,$CC                   ; 음 39, 길이 6틱, 게이트 6, 음량 204
    .byte $33,$0C,$0C,$FF                   ; 음 51, 길이 12틱, 게이트 12, 음량 255
    .byte $33,$06,$06,$CC                   ; 음 51, 길이 6틱, 게이트 6, 음량 204
    .byte $3F,$0C,$0C,$FF                   ; 음 63, 길이 12틱, 게이트 12, 음량 255
    .byte $3F,$06,$06,$CC                   ; 음 63, 길이 6틱, 게이트 6, 음량 204
    .byte $4B,$18,$18,$FF                   ; 음 75, 길이 24틱, 게이트 24, 음량 255
    .byte $4B,$06,$06,$CC                   ; 음 75, 길이 6틱, 게이트 6, 음량 204
    .byte $4B,$06,$06,$AA                   ; 음 75, 길이 6틱, 게이트 6, 음량 170
    .byte $B8,$02                           ; 효과 없음
    .byte $FF                               ; 끝
; 소리 번호 $05의 스트림 3. PSG 채널 3, 한 바퀴 234틱, 끝에서 정지. 악기 8.
song_05_ch3:
    .byte $C0,$03                           ; 스트림 머리: PSG 채널 
    .byte $B0,$FD                           ; 효과 없음
    .byte $C0,$08                           ; 악기
    .byte $44,$0C,$0C,$FF                   ; 음 68, 길이 12틱, 게이트 12, 음량 255
    .byte $44,$06,$06,$CC                   ; 음 68, 길이 6틱, 게이트 6, 음량 204
    .byte $44,$06,$06,$AA                   ; 음 68, 길이 6틱, 게이트 6, 음량 170
    .byte $46,$0C,$0C,$FF                   ; 음 70, 길이 12틱, 게이트 12, 음량 255
    .byte $46,$06,$06,$CC                   ; 음 70, 길이 6틱, 게이트 6, 음량 204
    .byte $46,$06,$06,$AA                   ; 음 70, 길이 6틱, 게이트 6, 음량 170
    .byte $47,$0C,$0C,$FF                   ; 음 71, 길이 12틱, 게이트 12, 음량 255
    .byte $47,$06,$06,$CC                   ; 음 71, 길이 6틱, 게이트 6, 음량 204
    .byte $47,$06,$06,$AA                   ; 음 71, 길이 6틱, 게이트 6, 음량 170
    .byte $49,$0C,$0C,$FF                   ; 음 73, 길이 12틱, 게이트 12, 음량 255
    .byte $49,$06,$06,$CC                   ; 음 73, 길이 6틱, 게이트 6, 음량 204
    .byte $49,$06,$06,$AA                   ; 음 73, 길이 6틱, 게이트 6, 음량 170
    .byte $4B,$0C,$0C,$FF                   ; 음 75, 길이 12틱, 게이트 12, 음량 255
    .byte $4B,$06,$06,$CC                   ; 음 75, 길이 6틱, 게이트 6, 음량 204
    .byte $4B,$06,$06,$AA                   ; 음 75, 길이 6틱, 게이트 6, 음량 170
    .byte $4D,$0C,$0C,$FF                   ; 음 77, 길이 12틱, 게이트 12, 음량 255
    .byte $4D,$06,$06,$CC                   ; 음 77, 길이 6틱, 게이트 6, 음량 204
    .byte $4D,$06,$06,$AA                   ; 음 77, 길이 6틱, 게이트 6, 음량 170
    .byte $36,$0C,$0C,$FF                   ; 음 54, 길이 12틱, 게이트 12, 음량 255
    .byte $36,$06,$06,$CC                   ; 음 54, 길이 6틱, 게이트 6, 음량 204
    .byte $42,$0C,$0C,$FF                   ; 음 66, 길이 12틱, 게이트 12, 음량 255
    .byte $42,$06,$06,$CC                   ; 음 66, 길이 6틱, 게이트 6, 음량 204
    .byte $4E,$0C,$0C,$FF                   ; 음 78, 길이 12틱, 게이트 12, 음량 255
    .byte $4E,$06,$06,$CC                   ; 음 78, 길이 6틱, 게이트 6, 음량 204
    .byte $5A,$18,$18,$FF                   ; 음 90, 길이 24틱, 게이트 24, 음량 255
    .byte $5A,$06,$06,$CC                   ; 음 90, 길이 6틱, 게이트 6, 음량 204
    .byte $5A,$06,$06,$AA                   ; 음 90, 길이 6틱, 게이트 6, 음량 170
    .byte $B8,$02                           ; 효과 없음
    .byte $FF                               ; 끝
; 소리 번호 $06의 스트림 0. PSG 채널 0, 한 바퀴 288틱, 끝에서 정지. 악기 7.
song_06_ch0:
    .byte $C0,$00                           ; 스트림 머리: PSG 채널 
    .byte $B0,$FD                           ; 효과 없음
    .byte $C0,$07                           ; 악기
    .byte $38,$06,$06,$FF                   ; 음 56, 길이 6틱, 게이트 6, 음량 255
    .byte $38,$06,$06,$CC                   ; 음 56, 길이 6틱, 게이트 6, 음량 204
    .byte $40,$06,$06,$FF                   ; 음 64, 길이 6틱, 게이트 6, 음량 255
    .byte $40,$06,$06,$CC                   ; 음 64, 길이 6틱, 게이트 6, 음량 204
    .byte $3C,$06,$06,$FF                   ; 음 60, 길이 6틱, 게이트 6, 음량 255
    .byte $3C,$06,$06,$CC                   ; 음 60, 길이 6틱, 게이트 6, 음량 204
    .byte $44,$06,$06,$FF                   ; 음 68, 길이 6틱, 게이트 6, 음량 255
    .byte $44,$06,$06,$CC                   ; 음 68, 길이 6틱, 게이트 6, 음량 204
    .byte $39,$06,$06,$FF                   ; 음 57, 길이 6틱, 게이트 6, 음량 255
    .byte $39,$06,$06,$CC                   ; 음 57, 길이 6틱, 게이트 6, 음량 204
    .byte $41,$06,$06,$FF                   ; 음 65, 길이 6틱, 게이트 6, 음량 255
    .byte $41,$06,$06,$CC                   ; 음 65, 길이 6틱, 게이트 6, 음량 204
    .byte $3D,$06,$06,$FF                   ; 음 61, 길이 6틱, 게이트 6, 음량 255
    .byte $3D,$06,$06,$CC                   ; 음 61, 길이 6틱, 게이트 6, 음량 204
    .byte $45,$06,$06,$FF                   ; 음 69, 길이 6틱, 게이트 6, 음량 255
    .byte $45,$06,$06,$CC                   ; 음 69, 길이 6틱, 게이트 6, 음량 204
    .byte $3A,$06,$06,$FF                   ; 음 58, 길이 6틱, 게이트 6, 음량 255
    .byte $3A,$06,$06,$CC                   ; 음 58, 길이 6틱, 게이트 6, 음량 204
    .byte $42,$06,$06,$FF                   ; 음 66, 길이 6틱, 게이트 6, 음량 255
    .byte $42,$06,$06,$CC                   ; 음 66, 길이 6틱, 게이트 6, 음량 204
    .byte $3E,$06,$06,$FF                   ; 음 62, 길이 6틱, 게이트 6, 음량 255
    .byte $3E,$06,$06,$CC                   ; 음 62, 길이 6틱, 게이트 6, 음량 204
    .byte $46,$06,$06,$FF                   ; 음 70, 길이 6틱, 게이트 6, 음량 255
    .byte $46,$06,$06,$CC                   ; 음 70, 길이 6틱, 게이트 6, 음량 204
    .byte $3B,$06,$06,$FF                   ; 음 59, 길이 6틱, 게이트 6, 음량 255
    .byte $3B,$06,$06,$CC                   ; 음 59, 길이 6틱, 게이트 6, 음량 204
    .byte $43,$06,$06,$FF                   ; 음 67, 길이 6틱, 게이트 6, 음량 255
    .byte $43,$06,$06,$CC                   ; 음 67, 길이 6틱, 게이트 6, 음량 204
    .byte $3F,$06,$06,$FF                   ; 음 63, 길이 6틱, 게이트 6, 음량 255
    .byte $3F,$06,$06,$CC                   ; 음 63, 길이 6틱, 게이트 6, 음량 204
    .byte $47,$06,$06,$FF                   ; 음 71, 길이 6틱, 게이트 6, 음량 255
    .byte $47,$06,$06,$CC                   ; 음 71, 길이 6틱, 게이트 6, 음량 204
    .byte $3C,$06,$06,$FF                   ; 음 60, 길이 6틱, 게이트 6, 음량 255
    .byte $3C,$06,$06,$CC                   ; 음 60, 길이 6틱, 게이트 6, 음량 204
    .byte $44,$06,$06,$FF                   ; 음 68, 길이 6틱, 게이트 6, 음량 255
    .byte $44,$06,$06,$CC                   ; 음 68, 길이 6틱, 게이트 6, 음량 204
    .byte $40,$06,$06,$FF                   ; 음 64, 길이 6틱, 게이트 6, 음량 255
    .byte $40,$06,$06,$CC                   ; 음 64, 길이 6틱, 게이트 6, 음량 204
    .byte $48,$06,$06,$FF                   ; 음 72, 길이 6틱, 게이트 6, 음량 255
    .byte $48,$06,$06,$CC                   ; 음 72, 길이 6틱, 게이트 6, 음량 204
    .byte $3D,$06,$06,$FF                   ; 음 61, 길이 6틱, 게이트 6, 음량 255
    .byte $3D,$06,$06,$CC                   ; 음 61, 길이 6틱, 게이트 6, 음량 204
    .byte $45,$06,$06,$FF                   ; 음 69, 길이 6틱, 게이트 6, 음량 255
    .byte $45,$06,$06,$CC                   ; 음 69, 길이 6틱, 게이트 6, 음량 204
    .byte $41,$06,$06,$FF                   ; 음 65, 길이 6틱, 게이트 6, 음량 255
    .byte $41,$06,$06,$CC                   ; 음 65, 길이 6틱, 게이트 6, 음량 204
    .byte $49,$06,$06,$FF                   ; 음 73, 길이 6틱, 게이트 6, 음량 255
    .byte $49,$06,$06,$CC                   ; 음 73, 길이 6틱, 게이트 6, 음량 204
    .byte $B8,$03                           ; 효과 없음
    .byte $FF                               ; 끝
; 소리 번호 $06의 스트림 1. PSG 채널 1, 한 바퀴 288틱, 끝에서 정지. 악기 9,12,30,41.
song_06_ch1:
    .byte $C0,$01                           ; 스트림 머리: PSG 채널 
    .byte $B0,$FD                           ; 효과 없음
    .byte $A0,$02                           ; 반복
    .byte $C0,$0C                           ; 악기
    .byte $0F,$0C,$0C,$FF                   ; 음 15, 길이 12틱, 게이트 12, 음량 255
    .byte $C0,$0C                           ; 악기
    .byte $14,$06,$01,$FF                   ; 음 20, 길이 6틱, 게이트 1, 음량 255
    .byte $14,$06,$01,$FF                   ; 음 20, 길이 6틱, 게이트 1, 음량 255
    .byte $C0,$09                           ; 악기
    .byte $08,$0C,$06,$FF                   ; 음 8, 길이 12틱, 게이트 6, 음량 255
    .byte $C0,$29                           ; 악기
    .byte $14,$06,$01,$FF                   ; 음 20, 길이 6틱, 게이트 1, 음량 255
    .byte $14,$06,$01,$FF                   ; 음 20, 길이 6틱, 게이트 1, 음량 255
    .byte $C0,$0C                           ; 악기
    .byte $0F,$0C,$0C,$FF                   ; 음 15, 길이 12틱, 게이트 12, 음량 255
    .byte $C0,$0C                           ; 악기
    .byte $14,$06,$01,$FF                   ; 음 20, 길이 6틱, 게이트 1, 음량 255
    .byte $14,$06,$01,$FF                   ; 음 20, 길이 6틱, 게이트 1, 음량 255
    .byte $C0,$09                           ; 악기
    .byte $08,$0C,$06,$FF                   ; 음 8, 길이 12틱, 게이트 6, 음량 255
    .byte $C0,$0C                           ; 악기
    .byte $14,$06,$01,$FF                   ; 음 20, 길이 6틱, 게이트 1, 음량 255
    .byte $14,$06,$01,$FF                   ; 음 20, 길이 6틱, 게이트 1, 음량 255
    .byte $A8,$02                           ; 반복
    .byte $A0,$02                           ; 반복
    .byte $C0,$1E                           ; 악기
    .byte $23,$02,$03,$EE                   ; 음 35, 길이 2틱, 게이트 3, 음량 238
    .byte $21,$02,$03,$EE                   ; 음 33, 길이 2틱, 게이트 3, 음량 238
    .byte $1E,$02,$02,$DD                   ; 음 30, 길이 2틱, 게이트 2, 음량 221
    .byte $2A,$02,$03,$EE                   ; 음 42, 길이 2틱, 게이트 3, 음량 238
    .byte $28,$02,$03,$EE                   ; 음 40, 길이 2틱, 게이트 3, 음량 238
    .byte $25,$02,$02,$DD                   ; 음 37, 길이 2틱, 게이트 2, 음량 221
    .byte $2F,$02,$03,$EE                   ; 음 47, 길이 2틱, 게이트 3, 음량 238
    .byte $2D,$02,$03,$EE                   ; 음 45, 길이 2틱, 게이트 3, 음량 238
    .byte $2A,$02,$02,$DD                   ; 음 42, 길이 2틱, 게이트 2, 음량 221
    .byte $29,$02,$03,$EE                   ; 음 41, 길이 2틱, 게이트 3, 음량 238
    .byte $27,$02,$03,$EE                   ; 음 39, 길이 2틱, 게이트 3, 음량 238
    .byte $24,$02,$02,$DD                   ; 음 36, 길이 2틱, 게이트 2, 음량 221
    .byte $36,$02,$03,$FF                   ; 음 54, 길이 2틱, 게이트 3, 음량 255
    .byte $34,$02,$03,$FF                   ; 음 52, 길이 2틱, 게이트 3, 음량 255
    .byte $31,$02,$02,$EE                   ; 음 49, 길이 2틱, 게이트 2, 음량 238
    .byte $31,$02,$03,$FF                   ; 음 49, 길이 2틱, 게이트 3, 음량 255
    .byte $2F,$02,$03,$FF                   ; 음 47, 길이 2틱, 게이트 3, 음량 255
    .byte $2C,$02,$02,$EE                   ; 음 44, 길이 2틱, 게이트 2, 음량 238
    .byte $2C,$02,$03,$FF                   ; 음 44, 길이 2틱, 게이트 3, 음량 255
    .byte $2A,$02,$03,$FF                   ; 음 42, 길이 2틱, 게이트 3, 음량 255
    .byte $27,$02,$02,$EE                   ; 음 39, 길이 2틱, 게이트 2, 음량 238
    .byte $2C,$02,$03,$FF                   ; 음 44, 길이 2틱, 게이트 3, 음량 255
    .byte $2A,$02,$03,$FF                   ; 음 42, 길이 2틱, 게이트 3, 음량 255
    .byte $27,$02,$02,$EE                   ; 음 39, 길이 2틱, 게이트 2, 음량 238
    .byte $A8,$01                           ; 반복
    .byte $B8,$01                           ; 효과 없음
    .byte $FF                               ; 끝
; 소리 번호 $06의 스트림 2. PSG 채널 2, 한 바퀴 288틱, 끝에서 정지. 악기 1.
song_06_ch2:
    .byte $C0,$02                           ; 스트림 머리: PSG 채널 
    .byte $B0,$FD                           ; 효과 없음
    .byte $C0,$01                           ; 악기
    .byte $19,$04,$02,$00                   ; 음 25, 길이 4틱, 게이트 2, 음량 0
    .byte $19,$18,$19,$FF                   ; 음 25, 길이 24틱, 게이트 25, 음량 255
    .byte $19,$0C,$0C,$CC                   ; 음 25, 길이 12틱, 게이트 12, 음량 204
    .byte $19,$0C,$0C,$BB                   ; 음 25, 길이 12틱, 게이트 12, 음량 187
    .byte $1A,$18,$19,$FF                   ; 음 26, 길이 24틱, 게이트 25, 음량 255
    .byte $1A,$0C,$0C,$CC                   ; 음 26, 길이 12틱, 게이트 12, 음량 204
    .byte $1A,$0C,$0C,$BB                   ; 음 26, 길이 12틱, 게이트 12, 음량 187
    .byte $1B,$18,$19,$FF                   ; 음 27, 길이 24틱, 게이트 25, 음량 255
    .byte $1B,$0C,$0C,$CC                   ; 음 27, 길이 12틱, 게이트 12, 음량 204
    .byte $1B,$0C,$0C,$BB                   ; 음 27, 길이 12틱, 게이트 12, 음량 187
    .byte $1C,$18,$19,$FF                   ; 음 28, 길이 24틱, 게이트 25, 음량 255
    .byte $1C,$0C,$0C,$CC                   ; 음 28, 길이 12틱, 게이트 12, 음량 204
    .byte $1C,$0C,$0C,$BB                   ; 음 28, 길이 12틱, 게이트 12, 음량 187
    .byte $1D,$18,$19,$FF                   ; 음 29, 길이 24틱, 게이트 25, 음량 255
    .byte $1D,$0C,$0C,$CC                   ; 음 29, 길이 12틱, 게이트 12, 음량 204
    .byte $1D,$0C,$0C,$BB                   ; 음 29, 길이 12틱, 게이트 12, 음량 187
    .byte $1E,$18,$19,$FF                   ; 음 30, 길이 24틱, 게이트 25, 음량 255
    .byte $1E,$0C,$0C,$CC                   ; 음 30, 길이 12틱, 게이트 12, 음량 204
    .byte $1E,$08,$08,$BB                   ; 음 30, 길이 8틱, 게이트 8, 음량 187
    .byte $B8,$03                           ; 효과 없음
    .byte $FF                               ; 끝
; 소리 번호 $06의 스트림 3. PSG 채널 3, 한 바퀴 288틱, 끝에서 정지. 악기 41.
song_06_ch3:
    .byte $C0,$03                           ; 스트림 머리: PSG 채널 
    .byte $B0,$FD                           ; 효과 없음
    .byte $C0,$29                           ; 악기
    .byte $14,$18,$18,$FF                   ; 음 20, 길이 24틱, 게이트 24, 음량 255
    .byte $15,$18,$18,$FF                   ; 음 21, 길이 24틱, 게이트 24, 음량 255
    .byte $16,$18,$18,$FF                   ; 음 22, 길이 24틱, 게이트 24, 음량 255
    .byte $17,$18,$18,$FF                   ; 음 23, 길이 24틱, 게이트 24, 음량 255
    .byte $18,$18,$18,$FF                   ; 음 24, 길이 24틱, 게이트 24, 음량 255
    .byte $19,$18,$18,$FF                   ; 음 25, 길이 24틱, 게이트 24, 음량 255
    .byte $1A,$18,$18,$FF                   ; 음 26, 길이 24틱, 게이트 24, 음량 255
    .byte $1B,$18,$18,$FF                   ; 음 27, 길이 24틱, 게이트 24, 음량 255
    .byte $1C,$18,$18,$FF                   ; 음 28, 길이 24틱, 게이트 24, 음량 255
    .byte $1D,$18,$18,$FF                   ; 음 29, 길이 24틱, 게이트 24, 음량 255
    .byte $1E,$18,$18,$FF                   ; 음 30, 길이 24틱, 게이트 24, 음량 255
    .byte $1F,$18,$18,$FF                   ; 음 31, 길이 24틱, 게이트 24, 음량 255
    .byte $B8,$03                           ; 효과 없음
    .byte $FF                               ; 끝
; 소리 번호 $07의 스트림 0. PSG 채널 0, 한 바퀴 80틱, 끝에서 정지. 악기 4.
song_07_ch0:
    .byte $C0,$00                           ; 스트림 머리: PSG 채널 
    .byte $B0,$FD                           ; 효과 없음
    .byte $C0,$04                           ; 악기
    .byte $03,$04,$04,$FF                   ; 음 3, 길이 4틱, 게이트 4, 음량 255
    .byte $06,$04,$04,$FF                   ; 음 6, 길이 4틱, 게이트 4, 음량 255
    .byte $0A,$04,$04,$FF                   ; 음 10, 길이 4틱, 게이트 4, 음량 255
    .byte $0F,$04,$04,$FF                   ; 음 15, 길이 4틱, 게이트 4, 음량 255
    .byte $12,$04,$04,$FF                   ; 음 18, 길이 4틱, 게이트 4, 음량 255
    .byte $16,$04,$04,$FF                   ; 음 22, 길이 4틱, 게이트 4, 음량 255
    .byte $1B,$04,$04,$FF                   ; 음 27, 길이 4틱, 게이트 4, 음량 255
    .byte $1E,$04,$04,$FF                   ; 음 30, 길이 4틱, 게이트 4, 음량 255
    .byte $22,$04,$04,$FF                   ; 음 34, 길이 4틱, 게이트 4, 음량 255
    .byte $27,$04,$04,$FF                   ; 음 39, 길이 4틱, 게이트 4, 음량 255
    .byte $2A,$04,$04,$FF                   ; 음 42, 길이 4틱, 게이트 4, 음량 255
    .byte $2E,$04,$04,$FF                   ; 음 46, 길이 4틱, 게이트 4, 음량 255
    .byte $33,$04,$04,$EE                   ; 음 51, 길이 4틱, 게이트 4, 음량 238
    .byte $36,$04,$04,$EE                   ; 음 54, 길이 4틱, 게이트 4, 음량 238
    .byte $3A,$04,$04,$DD                   ; 음 58, 길이 4틱, 게이트 4, 음량 221
    .byte $3F,$04,$04,$DD                   ; 음 63, 길이 4틱, 게이트 4, 음량 221
    .byte $42,$04,$04,$DD                   ; 음 66, 길이 4틱, 게이트 4, 음량 221
    .byte $46,$04,$04,$AA                   ; 음 70, 길이 4틱, 게이트 4, 음량 170
    .byte $4B,$04,$04,$88                   ; 음 75, 길이 4틱, 게이트 4, 음량 136
    .byte $4E,$04,$04,$55                   ; 음 78, 길이 4틱, 게이트 4, 음량 85
    .byte $B8,$01                           ; 효과 없음
    .byte $FF                               ; 끝
; 소리 번호 $07의 스트림 1. PSG 채널 1, 한 바퀴 80틱, 끝에서 정지. 악기 8.
song_07_ch1:
    .byte $C0,$01                           ; 스트림 머리: PSG 채널 
    .byte $B0,$FD                           ; 효과 없음
    .byte $C0,$08                           ; 악기
    .byte $22,$16,$16,$FF                   ; 음 34, 길이 22틱, 게이트 22, 음량 255
    .byte $22,$0A,$0A,$CC                   ; 음 34, 길이 10틱, 게이트 10, 음량 204
    .byte $20,$1C,$1C,$FF                   ; 음 32, 길이 28틱, 게이트 28, 음량 255
    .byte $20,$0A,$0A,$CC                   ; 음 32, 길이 10틱, 게이트 10, 음량 204
    .byte $20,$0A,$0A,$AA                   ; 음 32, 길이 10틱, 게이트 10, 음량 170
    .byte $B8,$01                           ; 효과 없음
    .byte $FF                               ; 끝
; 소리 번호 $07의 스트림 2. PSG 채널 2, 한 바퀴 80틱, 끝에서 정지. 악기 8.
song_07_ch2:
    .byte $C0,$02                           ; 스트림 머리: PSG 채널 
    .byte $B0,$FD                           ; 효과 없음
    .byte $C0,$08                           ; 악기
    .byte $52,$16,$16,$FF                   ; 음 82, 길이 22틱, 게이트 22, 음량 255
    .byte $52,$0A,$0A,$CC                   ; 음 82, 길이 10틱, 게이트 10, 음량 204
    .byte $50,$1C,$1C,$FF                   ; 음 80, 길이 28틱, 게이트 28, 음량 255
    .byte $50,$0A,$0A,$CC                   ; 음 80, 길이 10틱, 게이트 10, 음량 204
    .byte $50,$0A,$0A,$AA                   ; 음 80, 길이 10틱, 게이트 10, 음량 170
    .byte $B8,$01                           ; 효과 없음
    .byte $FF                               ; 끝
; 소리 번호 $07의 스트림 3. PSG 채널 3, 한 바퀴 80틱, 끝에서 정지. 악기 8.
song_07_ch3:
    .byte $C0,$03                           ; 스트림 머리: PSG 채널 
    .byte $B0,$FD                           ; 효과 없음
    .byte $C0,$08                           ; 악기
    .byte $42,$16,$16,$FF                   ; 음 66, 길이 22틱, 게이트 22, 음량 255
    .byte $42,$0A,$0A,$CC                   ; 음 66, 길이 10틱, 게이트 10, 음량 204
    .byte $41,$1C,$1C,$FF                   ; 음 65, 길이 28틱, 게이트 28, 음량 255
    .byte $41,$0A,$0A,$CC                   ; 음 65, 길이 10틱, 게이트 10, 음량 204
    .byte $41,$0A,$0A,$AA                   ; 음 65, 길이 10틱, 게이트 10, 음량 170
    .byte $B8,$01                           ; 효과 없음
    .byte $FF                               ; 끝
; 소리 번호 $08의 스트림 0. PSG 채널 0, 한 바퀴 80틱, 끝에서 정지. 악기 16.
song_08_ch0:
    .byte $C0,$00                           ; 스트림 머리: PSG 채널 
    .byte $B0,$FD                           ; 효과 없음
    .byte $C0,$10                           ; 악기
    .byte $1D,$10,$10,$FF                   ; 음 29, 길이 16틱, 게이트 16, 음량 255
    .byte $1E,$10,$10,$FF                   ; 음 30, 길이 16틱, 게이트 16, 음량 255
    .byte $1F,$10,$08,$FF                   ; 음 31, 길이 16틱, 게이트 8, 음량 255
    .byte $1F,$10,$08,$DD                   ; 음 31, 길이 16틱, 게이트 8, 음량 221
    .byte $1F,$10,$08,$AA                   ; 음 31, 길이 16틱, 게이트 8, 음량 170
    .byte $FF                               ; 끝
; 소리 번호 $08의 스트림 1. PSG 채널 1, 한 바퀴 80틱, 끝에서 정지. 악기 34.
song_08_ch1:
    .byte $C0,$01                           ; 스트림 머리: PSG 채널 
    .byte $B0,$FD                           ; 효과 없음
    .byte $C0,$22                           ; 악기
    .byte $25,$10,$0F,$FF                   ; 음 37, 길이 16틱, 게이트 15, 음량 255
    .byte $26,$10,$0F,$FF                   ; 음 38, 길이 16틱, 게이트 15, 음량 255
    .byte $27,$10,$0F,$FF                   ; 음 39, 길이 16틱, 게이트 15, 음량 255
    .byte $27,$10,$0F,$DD                   ; 음 39, 길이 16틱, 게이트 15, 음량 221
    .byte $27,$10,$0F,$AA                   ; 음 39, 길이 16틱, 게이트 15, 음량 170
    .byte $FF                               ; 끝
; 소리 번호 $08의 스트림 2. PSG 채널 2, 한 바퀴 80틱, 끝에서 정지. 악기 8.
song_08_ch2:
    .byte $C0,$02                           ; 스트림 머리: PSG 채널 
    .byte $B0,$FD                           ; 효과 없음
    .byte $C0,$08                           ; 악기
    .byte $35,$10,$0F,$FF                   ; 음 53, 길이 16틱, 게이트 15, 음량 255
    .byte $36,$10,$0F,$FF                   ; 음 54, 길이 16틱, 게이트 15, 음량 255
    .byte $37,$10,$0F,$FF                   ; 음 55, 길이 16틱, 게이트 15, 음량 255
    .byte $37,$10,$0F,$DD                   ; 음 55, 길이 16틱, 게이트 15, 음량 221
    .byte $37,$10,$0F,$AA                   ; 음 55, 길이 16틱, 게이트 15, 음량 170
    .byte $FF                               ; 끝
; 소리 번호 $08의 스트림 3. PSG 채널 3, 한 바퀴 80틱, 끝에서 정지. 악기 8.
song_08_ch3:
    .byte $C0,$03                           ; 스트림 머리: PSG 채널 
    .byte $B0,$FD                           ; 효과 없음
    .byte $C0,$08                           ; 악기
    .byte $54,$10,$0F,$FF                   ; 음 84, 길이 16틱, 게이트 15, 음량 255
    .byte $55,$10,$0F,$FF                   ; 음 85, 길이 16틱, 게이트 15, 음량 255
    .byte $56,$10,$0F,$FF                   ; 음 86, 길이 16틱, 게이트 15, 음량 255
    .byte $56,$10,$0F,$DD                   ; 음 86, 길이 16틱, 게이트 15, 음량 221
    .byte $56,$10,$0F,$AA                   ; 음 86, 길이 16틱, 게이트 15, 음량 170
    .byte $FF                               ; 끝
; 소리 번호 $09의 스트림 0. PSG 채널 0, 한 바퀴 262틱, 끝에서 정지. 악기 41.
song_09_ch0:
    .byte $C0,$00                           ; 스트림 머리: PSG 채널 
    .byte $B0,$FD                           ; 효과 없음
    .byte $C0,$29                           ; 악기
    .byte $12,$03,$03,$EE                   ; 음 18, 길이 3틱, 게이트 3, 음량 238
    .byte $14,$03,$03,$EE                   ; 음 20, 길이 3틱, 게이트 3, 음량 238
    .byte $17,$03,$03,$EE                   ; 음 23, 길이 3틱, 게이트 3, 음량 238
    .byte $19,$03,$03,$EE                   ; 음 25, 길이 3틱, 게이트 3, 음량 238
    .byte $1B,$03,$03,$EE                   ; 음 27, 길이 3틱, 게이트 3, 음량 238
    .byte $1E,$03,$03,$EE                   ; 음 30, 길이 3틱, 게이트 3, 음량 238
    .byte $20,$03,$03,$EE                   ; 음 32, 길이 3틱, 게이트 3, 음량 238
    .byte $23,$03,$03,$EE                   ; 음 35, 길이 3틱, 게이트 3, 음량 238
    .byte $20,$03,$03,$EE                   ; 음 32, 길이 3틱, 게이트 3, 음량 238
    .byte $23,$03,$03,$EE                   ; 음 35, 길이 3틱, 게이트 3, 음량 238
    .byte $25,$03,$03,$EE                   ; 음 37, 길이 3틱, 게이트 3, 음량 238
    .byte $27,$03,$03,$EE                   ; 음 39, 길이 3틱, 게이트 3, 음량 238
    .byte $25,$03,$03,$FF                   ; 음 37, 길이 3틱, 게이트 3, 음량 255
    .byte $27,$03,$03,$FF                   ; 음 39, 길이 3틱, 게이트 3, 음량 255
    .byte $2A,$03,$03,$FF                   ; 음 42, 길이 3틱, 게이트 3, 음량 255
    .byte $2C,$03,$03,$FF                   ; 음 44, 길이 3틱, 게이트 3, 음량 255
    .byte $15,$03,$03,$EE                   ; 음 21, 길이 3틱, 게이트 3, 음량 238
    .byte $17,$03,$03,$EE                   ; 음 23, 길이 3틱, 게이트 3, 음량 238
    .byte $1A,$03,$03,$EE                   ; 음 26, 길이 3틱, 게이트 3, 음량 238
    .byte $1C,$03,$03,$EE                   ; 음 28, 길이 3틱, 게이트 3, 음량 238
    .byte $1E,$03,$03,$EE                   ; 음 30, 길이 3틱, 게이트 3, 음량 238
    .byte $21,$03,$03,$EE                   ; 음 33, 길이 3틱, 게이트 3, 음량 238
    .byte $23,$03,$03,$EE                   ; 음 35, 길이 3틱, 게이트 3, 음량 238
    .byte $26,$03,$03,$EE                   ; 음 38, 길이 3틱, 게이트 3, 음량 238
    .byte $23,$03,$03,$EE                   ; 음 35, 길이 3틱, 게이트 3, 음량 238
    .byte $26,$03,$03,$EE                   ; 음 38, 길이 3틱, 게이트 3, 음량 238
    .byte $28,$03,$03,$EE                   ; 음 40, 길이 3틱, 게이트 3, 음량 238
    .byte $2A,$03,$03,$EE                   ; 음 42, 길이 3틱, 게이트 3, 음량 238
    .byte $28,$03,$03,$FF                   ; 음 40, 길이 3틱, 게이트 3, 음량 255
    .byte $2A,$03,$03,$FF                   ; 음 42, 길이 3틱, 게이트 3, 음량 255
    .byte $2D,$03,$03,$FF                   ; 음 45, 길이 3틱, 게이트 3, 음량 255
    .byte $2F,$03,$03,$FF                   ; 음 47, 길이 3틱, 게이트 3, 음량 255
    .byte $18,$03,$03,$EE                   ; 음 24, 길이 3틱, 게이트 3, 음량 238
    .byte $1A,$03,$03,$EE                   ; 음 26, 길이 3틱, 게이트 3, 음량 238
    .byte $1D,$03,$03,$EE                   ; 음 29, 길이 3틱, 게이트 3, 음량 238
    .byte $1F,$03,$03,$EE                   ; 음 31, 길이 3틱, 게이트 3, 음량 238
    .byte $21,$03,$03,$EE                   ; 음 33, 길이 3틱, 게이트 3, 음량 238
    .byte $24,$03,$03,$EE                   ; 음 36, 길이 3틱, 게이트 3, 음량 238
    .byte $26,$03,$03,$EE                   ; 음 38, 길이 3틱, 게이트 3, 음량 238
    .byte $29,$03,$03,$EE                   ; 음 41, 길이 3틱, 게이트 3, 음량 238
    .byte $26,$03,$03,$EE                   ; 음 38, 길이 3틱, 게이트 3, 음량 238
    .byte $29,$03,$03,$EE                   ; 음 41, 길이 3틱, 게이트 3, 음량 238
    .byte $2B,$03,$03,$EE                   ; 음 43, 길이 3틱, 게이트 3, 음량 238
    .byte $2D,$03,$03,$EE                   ; 음 45, 길이 3틱, 게이트 3, 음량 238
    .byte $2B,$03,$03,$FF                   ; 음 43, 길이 3틱, 게이트 3, 음량 255
    .byte $2D,$03,$03,$FF                   ; 음 45, 길이 3틱, 게이트 3, 음량 255
    .byte $30,$03,$03,$FF                   ; 음 48, 길이 3틱, 게이트 3, 음량 255
    .byte $32,$03,$03,$FF                   ; 음 50, 길이 3틱, 게이트 3, 음량 255
    .byte $1B,$03,$03,$EE                   ; 음 27, 길이 3틱, 게이트 3, 음량 238
    .byte $1D,$03,$03,$EE                   ; 음 29, 길이 3틱, 게이트 3, 음량 238
    .byte $20,$03,$03,$EE                   ; 음 32, 길이 3틱, 게이트 3, 음량 238
    .byte $22,$03,$03,$EE                   ; 음 34, 길이 3틱, 게이트 3, 음량 238
    .byte $24,$03,$03,$EE                   ; 음 36, 길이 3틱, 게이트 3, 음량 238
    .byte $27,$03,$03,$EE                   ; 음 39, 길이 3틱, 게이트 3, 음량 238
    .byte $29,$03,$03,$EE                   ; 음 41, 길이 3틱, 게이트 3, 음량 238
    .byte $2C,$03,$03,$EE                   ; 음 44, 길이 3틱, 게이트 3, 음량 238
    .byte $29,$03,$03,$EE                   ; 음 41, 길이 3틱, 게이트 3, 음량 238
    .byte $2C,$03,$03,$EE                   ; 음 44, 길이 3틱, 게이트 3, 음량 238
    .byte $2E,$03,$03,$EE                   ; 음 46, 길이 3틱, 게이트 3, 음량 238
    .byte $30,$03,$03,$EE                   ; 음 48, 길이 3틱, 게이트 3, 음량 238
    .byte $2E,$03,$03,$FF                   ; 음 46, 길이 3틱, 게이트 3, 음량 255
    .byte $30,$03,$03,$FF                   ; 음 48, 길이 3틱, 게이트 3, 음량 255
    .byte $33,$03,$03,$FF                   ; 음 51, 길이 3틱, 게이트 3, 음량 255
    .byte $35,$03,$03,$FF                   ; 음 53, 길이 3틱, 게이트 3, 음량 255
    .byte $08,$46,$45,$FF                   ; 음 8, 길이 70틱, 게이트 69, 음량 255
    .byte $FF                               ; 끝
; 소리 번호 $09의 스트림 1. PSG 채널 1, 한 바퀴 264틱, 끝에서 정지. 악기 16.
song_09_ch1:
    .byte $C0,$01                           ; 스트림 머리: PSG 채널 
    .byte $B0,$FD                           ; 효과 없음
    .byte $C0,$10                           ; 악기
    .byte $20,$18,$18,$FF                   ; 음 32, 길이 24틱, 게이트 24, 음량 255
    .byte $20,$06,$06,$EE                   ; 음 32, 길이 6틱, 게이트 6, 음량 238
    .byte $20,$06,$06,$CC                   ; 음 32, 길이 6틱, 게이트 6, 음량 204
    .byte $20,$06,$06,$AA                   ; 음 32, 길이 6틱, 게이트 6, 음량 170
    .byte $20,$06,$06,$99                   ; 음 32, 길이 6틱, 게이트 6, 음량 153
    .byte $23,$18,$18,$FF                   ; 음 35, 길이 24틱, 게이트 24, 음량 255
    .byte $23,$06,$06,$EE                   ; 음 35, 길이 6틱, 게이트 6, 음량 238
    .byte $23,$06,$06,$CC                   ; 음 35, 길이 6틱, 게이트 6, 음량 204
    .byte $23,$06,$06,$AA                   ; 음 35, 길이 6틱, 게이트 6, 음량 170
    .byte $23,$06,$06,$99                   ; 음 35, 길이 6틱, 게이트 6, 음량 153
    .byte $26,$18,$18,$FF                   ; 음 38, 길이 24틱, 게이트 24, 음량 255
    .byte $26,$06,$06,$EE                   ; 음 38, 길이 6틱, 게이트 6, 음량 238
    .byte $26,$06,$06,$CC                   ; 음 38, 길이 6틱, 게이트 6, 음량 204
    .byte $26,$06,$06,$AA                   ; 음 38, 길이 6틱, 게이트 6, 음량 170
    .byte $26,$06,$06,$99                   ; 음 38, 길이 6틱, 게이트 6, 음량 153
    .byte $29,$18,$18,$FF                   ; 음 41, 길이 24틱, 게이트 24, 음량 255
    .byte $29,$06,$06,$EE                   ; 음 41, 길이 6틱, 게이트 6, 음량 238
    .byte $29,$06,$06,$CC                   ; 음 41, 길이 6틱, 게이트 6, 음량 204
    .byte $29,$06,$06,$AA                   ; 음 41, 길이 6틱, 게이트 6, 음량 170
    .byte $29,$06,$06,$99                   ; 음 41, 길이 6틱, 게이트 6, 음량 153
    .byte $14,$18,$43,$FF                   ; 음 20, 길이 24틱, 게이트 67, 음량 255
    .byte $14,$06,$0D,$FF                   ; 음 20, 길이 6틱, 게이트 13, 음량 255
    .byte $14,$06,$0D,$FF                   ; 음 20, 길이 6틱, 게이트 13, 음량 255
    .byte $14,$06,$0D,$FF                   ; 음 20, 길이 6틱, 게이트 13, 음량 255
    .byte $14,$06,$0D,$EE                   ; 음 20, 길이 6틱, 게이트 13, 음량 238
    .byte $14,$06,$0D,$EE                   ; 음 20, 길이 6틱, 게이트 13, 음량 238
    .byte $14,$06,$0D,$CC                   ; 음 20, 길이 6틱, 게이트 13, 음량 204
    .byte $14,$06,$0D,$99                   ; 음 20, 길이 6틱, 게이트 13, 음량 153
    .byte $14,$06,$06,$77                   ; 음 20, 길이 6틱, 게이트 6, 음량 119
    .byte $FF                               ; 끝
; 소리 번호 $09의 스트림 2. PSG 채널 2, 한 바퀴 264틱, 끝에서 정지. 악기 8.
song_09_ch2:
    .byte $C0,$02                           ; 스트림 머리: PSG 채널 
    .byte $B0,$FD                           ; 효과 없음
    .byte $C0,$08                           ; 악기
    .byte $01,$02,$01,$00                   ; 음 1, 길이 2틱, 게이트 1, 음량 0
    .byte $12,$03,$03,$DD                   ; 음 18, 길이 3틱, 게이트 3, 음량 221
    .byte $14,$03,$03,$DD                   ; 음 20, 길이 3틱, 게이트 3, 음량 221
    .byte $17,$03,$03,$DD                   ; 음 23, 길이 3틱, 게이트 3, 음량 221
    .byte $19,$03,$03,$DD                   ; 음 25, 길이 3틱, 게이트 3, 음량 221
    .byte $1B,$03,$03,$DD                   ; 음 27, 길이 3틱, 게이트 3, 음량 221
    .byte $1E,$03,$03,$DD                   ; 음 30, 길이 3틱, 게이트 3, 음량 221
    .byte $20,$03,$03,$DD                   ; 음 32, 길이 3틱, 게이트 3, 음량 221
    .byte $23,$03,$03,$DD                   ; 음 35, 길이 3틱, 게이트 3, 음량 221
    .byte $20,$03,$03,$DD                   ; 음 32, 길이 3틱, 게이트 3, 음량 221
    .byte $23,$03,$03,$DD                   ; 음 35, 길이 3틱, 게이트 3, 음량 221
    .byte $25,$03,$03,$DD                   ; 음 37, 길이 3틱, 게이트 3, 음량 221
    .byte $27,$03,$03,$DD                   ; 음 39, 길이 3틱, 게이트 3, 음량 221
    .byte $25,$03,$03,$EE                   ; 음 37, 길이 3틱, 게이트 3, 음량 238
    .byte $27,$03,$03,$EE                   ; 음 39, 길이 3틱, 게이트 3, 음량 238
    .byte $2A,$03,$03,$EE                   ; 음 42, 길이 3틱, 게이트 3, 음량 238
    .byte $2C,$03,$03,$EE                   ; 음 44, 길이 3틱, 게이트 3, 음량 238
    .byte $15,$03,$03,$DD                   ; 음 21, 길이 3틱, 게이트 3, 음량 221
    .byte $17,$03,$03,$DD                   ; 음 23, 길이 3틱, 게이트 3, 음량 221
    .byte $1A,$03,$03,$DD                   ; 음 26, 길이 3틱, 게이트 3, 음량 221
    .byte $1C,$03,$03,$DD                   ; 음 28, 길이 3틱, 게이트 3, 음량 221
    .byte $1E,$03,$03,$DD                   ; 음 30, 길이 3틱, 게이트 3, 음량 221
    .byte $21,$03,$03,$DD                   ; 음 33, 길이 3틱, 게이트 3, 음량 221
    .byte $23,$03,$03,$DD                   ; 음 35, 길이 3틱, 게이트 3, 음량 221
    .byte $26,$03,$03,$DD                   ; 음 38, 길이 3틱, 게이트 3, 음량 221
    .byte $23,$03,$03,$DD                   ; 음 35, 길이 3틱, 게이트 3, 음량 221
    .byte $26,$03,$03,$DD                   ; 음 38, 길이 3틱, 게이트 3, 음량 221
    .byte $28,$03,$03,$DD                   ; 음 40, 길이 3틱, 게이트 3, 음량 221
    .byte $2A,$03,$03,$DD                   ; 음 42, 길이 3틱, 게이트 3, 음량 221
    .byte $28,$03,$03,$EE                   ; 음 40, 길이 3틱, 게이트 3, 음량 238
    .byte $2A,$03,$03,$EE                   ; 음 42, 길이 3틱, 게이트 3, 음량 238
    .byte $2D,$03,$03,$EE                   ; 음 45, 길이 3틱, 게이트 3, 음량 238
    .byte $2F,$03,$03,$EE                   ; 음 47, 길이 3틱, 게이트 3, 음량 238
    .byte $18,$03,$03,$DD                   ; 음 24, 길이 3틱, 게이트 3, 음량 221
    .byte $1A,$03,$03,$DD                   ; 음 26, 길이 3틱, 게이트 3, 음량 221
    .byte $1D,$03,$03,$DD                   ; 음 29, 길이 3틱, 게이트 3, 음량 221
    .byte $1F,$03,$03,$DD                   ; 음 31, 길이 3틱, 게이트 3, 음량 221
    .byte $21,$03,$03,$DD                   ; 음 33, 길이 3틱, 게이트 3, 음량 221
    .byte $24,$03,$03,$DD                   ; 음 36, 길이 3틱, 게이트 3, 음량 221
    .byte $26,$03,$03,$DD                   ; 음 38, 길이 3틱, 게이트 3, 음량 221
    .byte $29,$03,$03,$DD                   ; 음 41, 길이 3틱, 게이트 3, 음량 221
    .byte $26,$03,$03,$DD                   ; 음 38, 길이 3틱, 게이트 3, 음량 221
    .byte $29,$03,$03,$DD                   ; 음 41, 길이 3틱, 게이트 3, 음량 221
    .byte $2B,$03,$03,$DD                   ; 음 43, 길이 3틱, 게이트 3, 음량 221
    .byte $2D,$03,$03,$DD                   ; 음 45, 길이 3틱, 게이트 3, 음량 221
    .byte $2B,$03,$03,$EE                   ; 음 43, 길이 3틱, 게이트 3, 음량 238
    .byte $2D,$03,$03,$EE                   ; 음 45, 길이 3틱, 게이트 3, 음량 238
    .byte $30,$03,$03,$EE                   ; 음 48, 길이 3틱, 게이트 3, 음량 238
    .byte $32,$03,$03,$EE                   ; 음 50, 길이 3틱, 게이트 3, 음량 238
    .byte $1B,$03,$03,$DD                   ; 음 27, 길이 3틱, 게이트 3, 음량 221
    .byte $1D,$03,$03,$DD                   ; 음 29, 길이 3틱, 게이트 3, 음량 221
    .byte $20,$03,$03,$DD                   ; 음 32, 길이 3틱, 게이트 3, 음량 221
    .byte $22,$03,$03,$DD                   ; 음 34, 길이 3틱, 게이트 3, 음량 221
    .byte $24,$03,$03,$DD                   ; 음 36, 길이 3틱, 게이트 3, 음량 221
    .byte $27,$03,$03,$DD                   ; 음 39, 길이 3틱, 게이트 3, 음량 221
    .byte $29,$03,$03,$DD                   ; 음 41, 길이 3틱, 게이트 3, 음량 221
    .byte $2C,$03,$03,$DD                   ; 음 44, 길이 3틱, 게이트 3, 음량 221
    .byte $29,$03,$03,$DD                   ; 음 41, 길이 3틱, 게이트 3, 음량 221
    .byte $2C,$03,$03,$DD                   ; 음 44, 길이 3틱, 게이트 3, 음량 221
    .byte $2E,$03,$03,$DD                   ; 음 46, 길이 3틱, 게이트 3, 음량 221
    .byte $30,$03,$03,$DD                   ; 음 48, 길이 3틱, 게이트 3, 음량 221
    .byte $2E,$03,$03,$EE                   ; 음 46, 길이 3틱, 게이트 3, 음량 238
    .byte $30,$03,$03,$EE                   ; 음 48, 길이 3틱, 게이트 3, 음량 238
    .byte $33,$03,$03,$EE                   ; 음 51, 길이 3틱, 게이트 3, 음량 238
    .byte $35,$03,$03,$EE                   ; 음 53, 길이 3틱, 게이트 3, 음량 238
    .byte $08,$46,$45,$FF                   ; 음 8, 길이 70틱, 게이트 69, 음량 255
    .byte $FF                               ; 끝
; 소리 번호 $09의 스트림 3. PSG 채널 3, 한 바퀴 264틱, 끝에서 정지. 악기 8.
song_09_ch3:
    .byte $C0,$03                           ; 스트림 머리: PSG 채널 
    .byte $B0,$FD                           ; 효과 없음
    .byte $C0,$08                           ; 악기
    .byte $3F,$18,$18,$FF                   ; 음 63, 길이 24틱, 게이트 24, 음량 255
    .byte $3F,$06,$06,$EE                   ; 음 63, 길이 6틱, 게이트 6, 음량 238
    .byte $3F,$06,$06,$CC                   ; 음 63, 길이 6틱, 게이트 6, 음량 204
    .byte $3F,$06,$06,$AA                   ; 음 63, 길이 6틱, 게이트 6, 음량 170
    .byte $3F,$06,$06,$99                   ; 음 63, 길이 6틱, 게이트 6, 음량 153
    .byte $42,$18,$18,$FF                   ; 음 66, 길이 24틱, 게이트 24, 음량 255
    .byte $42,$06,$06,$EE                   ; 음 66, 길이 6틱, 게이트 6, 음량 238
    .byte $42,$06,$06,$CC                   ; 음 66, 길이 6틱, 게이트 6, 음량 204
    .byte $42,$06,$06,$AA                   ; 음 66, 길이 6틱, 게이트 6, 음량 170
    .byte $42,$06,$06,$99                   ; 음 66, 길이 6틱, 게이트 6, 음량 153
    .byte $45,$18,$18,$FF                   ; 음 69, 길이 24틱, 게이트 24, 음량 255
    .byte $45,$06,$06,$EE                   ; 음 69, 길이 6틱, 게이트 6, 음량 238
    .byte $45,$06,$06,$CC                   ; 음 69, 길이 6틱, 게이트 6, 음량 204
    .byte $45,$06,$06,$AA                   ; 음 69, 길이 6틱, 게이트 6, 음량 170
    .byte $45,$06,$06,$99                   ; 음 69, 길이 6틱, 게이트 6, 음량 153
    .byte $48,$18,$18,$FF                   ; 음 72, 길이 24틱, 게이트 24, 음량 255
    .byte $48,$06,$06,$EE                   ; 음 72, 길이 6틱, 게이트 6, 음량 238
    .byte $48,$06,$06,$CC                   ; 음 72, 길이 6틱, 게이트 6, 음량 204
    .byte $48,$06,$06,$AA                   ; 음 72, 길이 6틱, 게이트 6, 음량 170
    .byte $48,$06,$06,$99                   ; 음 72, 길이 6틱, 게이트 6, 음량 153
    .byte $33,$18,$3B,$FF                   ; 음 51, 길이 24틱, 게이트 59, 음량 255
    .byte $33,$06,$0D,$FF                   ; 음 51, 길이 6틱, 게이트 13, 음량 255
    .byte $33,$06,$0D,$FF                   ; 음 51, 길이 6틱, 게이트 13, 음량 255
    .byte $33,$06,$0D,$FF                   ; 음 51, 길이 6틱, 게이트 13, 음량 255
    .byte $33,$06,$0D,$EE                   ; 음 51, 길이 6틱, 게이트 13, 음량 238
    .byte $33,$06,$0E,$EE                   ; 음 51, 길이 6틱, 게이트 14, 음량 238
    .byte $33,$06,$0E,$CC                   ; 음 51, 길이 6틱, 게이트 14, 음량 204
    .byte $33,$06,$0E,$99                   ; 음 51, 길이 6틱, 게이트 14, 음량 153
    .byte $33,$06,$06,$77                   ; 음 51, 길이 6틱, 게이트 6, 음량 119
    .byte $FF                               ; 끝
; 소리 번호 $0A의 스트림 0. PSG 채널 0, 한 바퀴 1152틱, 처음부터 반복. 악기 6,8,12,16.
song_10_ch0:
    .byte $C0,$00                           ; 스트림 머리: PSG 채널 
    .byte $B0,$FD                           ; 효과 없음
    .byte $FD,$FD                           ; 재시작 위치 지정
    .byte $A0,$02                           ; 반복
    .byte $C0,$0C                           ; 악기
    .byte $17,$0C,$0C,$EE                   ; 음 23, 길이 12틱, 게이트 12, 음량 238
    .byte $19,$0C,$0C,$EE                   ; 음 25, 길이 12틱, 게이트 12, 음량 238
    .byte $12,$06,$01,$EE                   ; 음 18, 길이 6틱, 게이트 1, 음량 238
    .byte $14,$06,$01,$EE                   ; 음 20, 길이 6틱, 게이트 1, 음량 238
    .byte $1E,$06,$06,$EE                   ; 음 30, 길이 6틱, 게이트 6, 음량 238
    .byte $0D,$06,$01,$EE                   ; 음 13, 길이 6틱, 게이트 1, 음량 238
    .byte $0F,$06,$01,$EE                   ; 음 15, 길이 6틱, 게이트 1, 음량 238
    .byte $12,$06,$01,$EE                   ; 음 18, 길이 6틱, 게이트 1, 음량 238
    .byte $1C,$06,$06,$EE                   ; 음 28, 길이 6틱, 게이트 6, 음량 238
    .byte $13,$06,$01,$EE                   ; 음 19, 길이 6틱, 게이트 1, 음량 238
    .byte $14,$03,$01,$EE                   ; 음 20, 길이 3틱, 게이트 1, 음량 238
    .byte $16,$03,$01,$EE                   ; 음 22, 길이 3틱, 게이트 1, 음량 238
    .byte $17,$03,$01,$EE                   ; 음 23, 길이 3틱, 게이트 1, 음량 238
    .byte $16,$03,$01,$EE                   ; 음 22, 길이 3틱, 게이트 1, 음량 238
    .byte $C0,$08                           ; 악기
    .byte $3D,$06,$05,$EE                   ; 음 61, 길이 6틱, 게이트 5, 음량 238
    .byte $3D,$06,$05,$EE                   ; 음 61, 길이 6틱, 게이트 5, 음량 238
    .byte $A8,$06                           ; 반복
    .byte $A0,$02                           ; 반복
    .byte $C0,$0C                           ; 악기
    .byte $17,$0C,$0C,$EE                   ; 음 23, 길이 12틱, 게이트 12, 음량 238
    .byte $19,$0C,$0C,$EE                   ; 음 25, 길이 12틱, 게이트 12, 음량 238
    .byte $12,$06,$01,$EE                   ; 음 18, 길이 6틱, 게이트 1, 음량 238
    .byte $14,$06,$01,$EE                   ; 음 20, 길이 6틱, 게이트 1, 음량 238
    .byte $1E,$06,$06,$EE                   ; 음 30, 길이 6틱, 게이트 6, 음량 238
    .byte $0D,$06,$01,$EE                   ; 음 13, 길이 6틱, 게이트 1, 음량 238
    .byte $0F,$06,$01,$EE                   ; 음 15, 길이 6틱, 게이트 1, 음량 238
    .byte $12,$06,$01,$EE                   ; 음 18, 길이 6틱, 게이트 1, 음량 238
    .byte $1C,$06,$06,$EE                   ; 음 28, 길이 6틱, 게이트 6, 음량 238
    .byte $13,$06,$01,$EE                   ; 음 19, 길이 6틱, 게이트 1, 음량 238
    .byte $14,$03,$01,$EE                   ; 음 20, 길이 3틱, 게이트 1, 음량 238
    .byte $16,$03,$01,$EE                   ; 음 22, 길이 3틱, 게이트 1, 음량 238
    .byte $17,$03,$01,$EE                   ; 음 23, 길이 3틱, 게이트 1, 음량 238
    .byte $16,$03,$01,$EE                   ; 음 22, 길이 3틱, 게이트 1, 음량 238
    .byte $14,$03,$01,$EE                   ; 음 20, 길이 3틱, 게이트 1, 음량 238
    .byte $16,$03,$01,$EE                   ; 음 22, 길이 3틱, 게이트 1, 음량 238
    .byte $17,$03,$01,$EE                   ; 음 23, 길이 3틱, 게이트 1, 음량 238
    .byte $16,$03,$01,$EE                   ; 음 22, 길이 3틱, 게이트 1, 음량 238
    .byte $A8,$06                           ; 반복
    .byte $A0,$10                           ; 반복
    .byte $C0,$06                           ; 악기
    .byte $2F,$04,$03,$DD                   ; 음 47, 길이 4틱, 게이트 3, 음량 221
    .byte $30,$04,$03,$DD                   ; 음 48, 길이 4틱, 게이트 3, 음량 221
    .byte $31,$04,$03,$DD                   ; 음 49, 길이 4틱, 게이트 3, 음량 221
    .byte $2A,$04,$03,$DD                   ; 음 42, 길이 4틱, 게이트 3, 음량 221
    .byte $2B,$04,$03,$DD                   ; 음 43, 길이 4틱, 게이트 3, 음량 221
    .byte $2C,$04,$03,$DD                   ; 음 44, 길이 4틱, 게이트 3, 음량 221
    .byte $A8,$04                           ; 반복
    .byte $C0,$0C                           ; 악기
    .byte $17,$06,$06,$EE                   ; 음 23, 길이 6틱, 게이트 6, 음량 238
    .byte $14,$06,$01,$EE                   ; 음 20, 길이 6틱, 게이트 1, 음량 238
    .byte $19,$06,$06,$EE                   ; 음 25, 길이 6틱, 게이트 6, 음량 238
    .byte $14,$06,$01,$EE                   ; 음 20, 길이 6틱, 게이트 1, 음량 238
    .byte $15,$06,$01,$EE                   ; 음 21, 길이 6틱, 게이트 1, 음량 238
    .byte $17,$06,$06,$EE                   ; 음 23, 길이 6틱, 게이트 6, 음량 238
    .byte $15,$06,$01,$EE                   ; 음 21, 길이 6틱, 게이트 1, 음량 238
    .byte $19,$06,$06,$EE                   ; 음 25, 길이 6틱, 게이트 6, 음량 238
    .byte $14,$06,$01,$EE                   ; 음 20, 길이 6틱, 게이트 1, 음량 238
    .byte $15,$06,$01,$EE                   ; 음 21, 길이 6틱, 게이트 1, 음량 238
    .byte $17,$06,$06,$EE                   ; 음 23, 길이 6틱, 게이트 6, 음량 238
    .byte $14,$06,$01,$EE                   ; 음 20, 길이 6틱, 게이트 1, 음량 238
    .byte $19,$06,$06,$EE                   ; 음 25, 길이 6틱, 게이트 6, 음량 238
    .byte $15,$06,$01,$EE                   ; 음 21, 길이 6틱, 게이트 1, 음량 238
    .byte $17,$06,$06,$EE                   ; 음 23, 길이 6틱, 게이트 6, 음량 238
    .byte $14,$06,$01,$EE                   ; 음 20, 길이 6틱, 게이트 1, 음량 238
    .byte $17,$06,$06,$EE                   ; 음 23, 길이 6틱, 게이트 6, 음량 238
    .byte $14,$06,$01,$EE                   ; 음 20, 길이 6틱, 게이트 1, 음량 238
    .byte $19,$06,$06,$EE                   ; 음 25, 길이 6틱, 게이트 6, 음량 238
    .byte $14,$06,$01,$EE                   ; 음 20, 길이 6틱, 게이트 1, 음량 238
    .byte $15,$06,$01,$EE                   ; 음 21, 길이 6틱, 게이트 1, 음량 238
    .byte $17,$06,$06,$EE                   ; 음 23, 길이 6틱, 게이트 6, 음량 238
    .byte $14,$06,$01,$EE                   ; 음 20, 길이 6틱, 게이트 1, 음량 238
    .byte $15,$06,$01,$EE                   ; 음 21, 길이 6틱, 게이트 1, 음량 238
    .byte $C0,$10                           ; 악기
    .byte $23,$18,$14,$EE                   ; 음 35, 길이 24틱, 게이트 20, 음량 238
    .byte $22,$18,$14,$EE                   ; 음 34, 길이 24틱, 게이트 20, 음량 238
    .byte $C0,$0C                           ; 악기
    .byte $17,$06,$06,$EE                   ; 음 23, 길이 6틱, 게이트 6, 음량 238
    .byte $14,$06,$01,$EE                   ; 음 20, 길이 6틱, 게이트 1, 음량 238
    .byte $19,$06,$06,$EE                   ; 음 25, 길이 6틱, 게이트 6, 음량 238
    .byte $14,$06,$01,$EE                   ; 음 20, 길이 6틱, 게이트 1, 음량 238
    .byte $15,$06,$01,$EE                   ; 음 21, 길이 6틱, 게이트 1, 음량 238
    .byte $17,$06,$06,$EE                   ; 음 23, 길이 6틱, 게이트 6, 음량 238
    .byte $15,$06,$01,$EE                   ; 음 21, 길이 6틱, 게이트 1, 음량 238
    .byte $19,$06,$06,$EE                   ; 음 25, 길이 6틱, 게이트 6, 음량 238
    .byte $14,$06,$01,$EE                   ; 음 20, 길이 6틱, 게이트 1, 음량 238
    .byte $15,$06,$01,$EE                   ; 음 21, 길이 6틱, 게이트 1, 음량 238
    .byte $17,$06,$06,$EE                   ; 음 23, 길이 6틱, 게이트 6, 음량 238
    .byte $14,$06,$01,$EE                   ; 음 20, 길이 6틱, 게이트 1, 음량 238
    .byte $19,$06,$06,$EE                   ; 음 25, 길이 6틱, 게이트 6, 음량 238
    .byte $15,$06,$01,$EE                   ; 음 21, 길이 6틱, 게이트 1, 음량 238
    .byte $17,$06,$06,$EE                   ; 음 23, 길이 6틱, 게이트 6, 음량 238
    .byte $14,$06,$01,$EE                   ; 음 20, 길이 6틱, 게이트 1, 음량 238
    .byte $17,$06,$06,$EE                   ; 음 23, 길이 6틱, 게이트 6, 음량 238
    .byte $14,$06,$01,$EE                   ; 음 20, 길이 6틱, 게이트 1, 음량 238
    .byte $19,$06,$06,$EE                   ; 음 25, 길이 6틱, 게이트 6, 음량 238
    .byte $14,$06,$01,$EE                   ; 음 20, 길이 6틱, 게이트 1, 음량 238
    .byte $15,$06,$01,$EE                   ; 음 21, 길이 6틱, 게이트 1, 음량 238
    .byte $17,$06,$06,$EE                   ; 음 23, 길이 6틱, 게이트 6, 음량 238
    .byte $14,$06,$01,$EE                   ; 음 20, 길이 6틱, 게이트 1, 음량 238
    .byte $15,$06,$01,$EE                   ; 음 21, 길이 6틱, 게이트 1, 음량 238
    .byte $C0,$10                           ; 악기
    .byte $23,$18,$14,$EE                   ; 음 35, 길이 24틱, 게이트 20, 음량 238
    .byte $25,$18,$14,$EE                   ; 음 37, 길이 24틱, 게이트 20, 음량 238
    .byte $FE                               ; 재시작 위치로 점프
    .byte $0C,$B8,$05,$FF                   ; 도달하지 않는 나머지
; 소리 번호 $0A의 스트림 1. PSG 채널 1, 한 바퀴 1152틱, 처음부터 반복. 악기 1,8,12.
song_10_ch1:
    .byte $C0,$01                           ; 스트림 머리: PSG 채널 
    .byte $B0,$FD                           ; 효과 없음
    .byte $FD,$FD                           ; 재시작 위치 지정
    .byte $C0,$0C                           ; 악기
    .byte $47,$04,$07,$EE                   ; 음 71, 길이 4틱, 게이트 7, 음량 238
    .byte $48,$02,$07,$EE                   ; 음 72, 길이 2틱, 게이트 7, 음량 238
    .byte $49,$3C,$3C,$EE                   ; 음 73, 길이 60틱, 게이트 60, 음량 238
    .byte $49,$12,$12,$BB                   ; 음 73, 길이 18틱, 게이트 18, 음량 187
    .byte $C0,$08                           ; 악기
    .byte $38,$06,$05,$EE                   ; 음 56, 길이 6틱, 게이트 5, 음량 238
    .byte $38,$06,$05,$EE                   ; 음 56, 길이 6틱, 게이트 5, 음량 238
    .byte $C0,$0C                           ; 악기
    .byte $49,$04,$07,$EE                   ; 음 73, 길이 4틱, 게이트 7, 음량 238
    .byte $4A,$02,$07,$EE                   ; 음 74, 길이 2틱, 게이트 7, 음량 238
    .byte $4B,$3C,$3C,$EE                   ; 음 75, 길이 60틱, 게이트 60, 음량 238
    .byte $4B,$12,$12,$BB                   ; 음 75, 길이 18틱, 게이트 18, 음량 187
    .byte $C0,$08                           ; 악기
    .byte $38,$06,$05,$EE                   ; 음 56, 길이 6틱, 게이트 5, 음량 238
    .byte $38,$06,$05,$EE                   ; 음 56, 길이 6틱, 게이트 5, 음량 238
    .byte $C0,$0C                           ; 악기
    .byte $2A,$04,$07,$DD                   ; 음 42, 길이 4틱, 게이트 7, 음량 221
    .byte $2B,$02,$07,$DD                   ; 음 43, 길이 2틱, 게이트 7, 음량 221
    .byte $2C,$0C,$0C,$DD                   ; 음 44, 길이 12틱, 게이트 12, 음량 221
    .byte $2A,$04,$07,$DD                   ; 음 42, 길이 4틱, 게이트 7, 음량 221
    .byte $2B,$02,$07,$DD                   ; 음 43, 길이 2틱, 게이트 7, 음량 221
    .byte $2C,$0C,$0C,$DD                   ; 음 44, 길이 12틱, 게이트 12, 음량 221
    .byte $2A,$04,$07,$DD                   ; 음 42, 길이 4틱, 게이트 7, 음량 221
    .byte $2B,$02,$07,$DD                   ; 음 43, 길이 2틱, 게이트 7, 음량 221
    .byte $2C,$06,$06,$DD                   ; 음 44, 길이 6틱, 게이트 6, 음량 221
    .byte $2A,$04,$07,$DD                   ; 음 42, 길이 4틱, 게이트 7, 음량 221
    .byte $2B,$02,$07,$DD                   ; 음 43, 길이 2틱, 게이트 7, 음량 221
    .byte $2C,$06,$07,$DD                   ; 음 44, 길이 6틱, 게이트 7, 음량 221
    .byte $2A,$06,$07,$DD                   ; 음 42, 길이 6틱, 게이트 7, 음량 221
    .byte $28,$06,$07,$DD                   ; 음 40, 길이 6틱, 게이트 7, 음량 221
    .byte $2A,$0C,$0C,$DD                   ; 음 42, 길이 12틱, 게이트 12, 음량 221
    .byte $28,$0C,$0D,$DD                   ; 음 40, 길이 12틱, 게이트 13, 음량 221
    .byte $28,$60,$30,$DD                   ; 음 40, 길이 96틱, 게이트 48, 음량 221
    .byte $0B,$60,$60,$00                   ; 음 11, 길이 96틱, 게이트 96, 음량 0
    .byte $A0,$06                           ; 반복
    .byte $C0,$01                           ; 악기
    .byte $40,$04,$01,$EE                   ; 음 64, 길이 4틱, 게이트 1, 음량 238
    .byte $41,$04,$01,$EE                   ; 음 65, 길이 4틱, 게이트 1, 음량 238
    .byte $42,$04,$01,$EE                   ; 음 66, 길이 4틱, 게이트 1, 음량 238
    .byte $3B,$04,$01,$EE                   ; 음 59, 길이 4틱, 게이트 1, 음량 238
    .byte $3C,$04,$01,$EE                   ; 음 60, 길이 4틱, 게이트 1, 음량 238
    .byte $3D,$04,$01,$EE                   ; 음 61, 길이 4틱, 게이트 1, 음량 238
    .byte $36,$04,$01,$EE                   ; 음 54, 길이 4틱, 게이트 1, 음량 238
    .byte $37,$04,$01,$EE                   ; 음 55, 길이 4틱, 게이트 1, 음량 238
    .byte $38,$04,$01,$EE                   ; 음 56, 길이 4틱, 게이트 1, 음량 238
    .byte $32,$04,$01,$EE                   ; 음 50, 길이 4틱, 게이트 1, 음량 238
    .byte $33,$04,$01,$EE                   ; 음 51, 길이 4틱, 게이트 1, 음량 238
    .byte $34,$04,$01,$EE                   ; 음 52, 길이 4틱, 게이트 1, 음량 238
    .byte $A8,$04                           ; 반복
    .byte $C0,$08                           ; 악기
    .byte $3D,$0C,$06,$00                   ; 음 61, 길이 12틱, 게이트 6, 음량 0
    .byte $A0,$02                           ; 반복
    .byte $38,$06,$06,$DD                   ; 음 56, 길이 6틱, 게이트 6, 음량 221
    .byte $38,$0C,$06,$BB                   ; 음 56, 길이 12틱, 게이트 6, 음량 187
    .byte $37,$06,$06,$DD                   ; 음 55, 길이 6틱, 게이트 6, 음량 221
    .byte $37,$06,$06,$BB                   ; 음 55, 길이 6틱, 게이트 6, 음량 187
    .byte $A8,$06                           ; 반복
    .byte $38,$06,$06,$DD                   ; 음 56, 길이 6틱, 게이트 6, 음량 221
    .byte $38,$06,$06,$BB                   ; 음 56, 길이 6틱, 게이트 6, 음량 187
    .byte $37,$06,$06,$DD                   ; 음 55, 길이 6틱, 게이트 6, 음량 221
    .byte $37,$06,$06,$BB                   ; 음 55, 길이 6틱, 게이트 6, 음량 187
    .byte $23,$0C,$06,$00                   ; 음 35, 길이 12틱, 게이트 6, 음량 0
    .byte $38,$06,$06,$DD                   ; 음 56, 길이 6틱, 게이트 6, 음량 221
    .byte $38,$0C,$06,$BB                   ; 음 56, 길이 12틱, 게이트 6, 음량 187
    .byte $37,$06,$06,$DD                   ; 음 55, 길이 6틱, 게이트 6, 음량 221
    .byte $37,$0C,$06,$BB                   ; 음 55, 길이 12틱, 게이트 6, 음량 187
    .byte $3B,$0C,$0C,$DD                   ; 음 59, 길이 12틱, 게이트 12, 음량 221
    .byte $3B,$0C,$0C,$BB                   ; 음 59, 길이 12틱, 게이트 12, 음량 187
    .byte $3A,$0C,$0C,$DD                   ; 음 58, 길이 12틱, 게이트 12, 음량 221
    .byte $3A,$0C,$0C,$BB                   ; 음 58, 길이 12틱, 게이트 12, 음량 187
    .byte $3D,$0C,$06,$00                   ; 음 61, 길이 12틱, 게이트 6, 음량 0
    .byte $A0,$02                           ; 반복
    .byte $38,$06,$06,$DD                   ; 음 56, 길이 6틱, 게이트 6, 음량 221
    .byte $38,$0C,$06,$BB                   ; 음 56, 길이 12틱, 게이트 6, 음량 187
    .byte $37,$06,$06,$DD                   ; 음 55, 길이 6틱, 게이트 6, 음량 221
    .byte $37,$06,$06,$BB                   ; 음 55, 길이 6틱, 게이트 6, 음량 187
    .byte $A8,$06                           ; 반복
    .byte $38,$06,$06,$DD                   ; 음 56, 길이 6틱, 게이트 6, 음량 221
    .byte $38,$06,$06,$BB                   ; 음 56, 길이 6틱, 게이트 6, 음량 187
    .byte $37,$06,$06,$DD                   ; 음 55, 길이 6틱, 게이트 6, 음량 221
    .byte $37,$06,$06,$BB                   ; 음 55, 길이 6틱, 게이트 6, 음량 187
    .byte $23,$0C,$06,$00                   ; 음 35, 길이 12틱, 게이트 6, 음량 0
    .byte $38,$06,$06,$DD                   ; 음 56, 길이 6틱, 게이트 6, 음량 221
    .byte $38,$0C,$06,$BB                   ; 음 56, 길이 12틱, 게이트 6, 음량 187
    .byte $37,$06,$06,$DD                   ; 음 55, 길이 6틱, 게이트 6, 음량 221
    .byte $37,$0C,$06,$BB                   ; 음 55, 길이 12틱, 게이트 6, 음량 187
    .byte $3B,$0C,$0C,$DD                   ; 음 59, 길이 12틱, 게이트 12, 음량 221
    .byte $3B,$0C,$0C,$BB                   ; 음 59, 길이 12틱, 게이트 12, 음량 187
    .byte $3D,$0C,$0C,$DD                   ; 음 61, 길이 12틱, 게이트 12, 음량 221
    .byte $3D,$0C,$0C,$BB                   ; 음 61, 길이 12틱, 게이트 12, 음량 187
    .byte $FE                               ; 재시작 위치로 점프
    .byte $0C,$B8,$0C,$FF                   ; 도달하지 않는 나머지
; 소리 번호 $0A의 스트림 2. PSG 채널 2, 한 바퀴 1152틱, 처음부터 반복. 악기 4,8,16,17,41.
song_10_ch2:
    .byte $C0,$02                           ; 스트림 머리: PSG 채널 
    .byte $B0,$FD                           ; 효과 없음
    .byte $FD,$FD                           ; 재시작 위치 지정
    .byte $A0,$02                           ; 반복
    .byte $C0,$04                           ; 악기
    .byte $31,$06,$02,$DD                   ; 음 49, 길이 6틱, 게이트 2, 음량 221
    .byte $31,$0C,$02,$DD                   ; 음 49, 길이 12틱, 게이트 2, 음량 221
    .byte $31,$06,$02,$DD                   ; 음 49, 길이 6틱, 게이트 2, 음량 221
    .byte $34,$06,$02,$DD                   ; 음 52, 길이 6틱, 게이트 2, 음량 221
    .byte $31,$06,$02,$DD                   ; 음 49, 길이 6틱, 게이트 2, 음량 221
    .byte $34,$06,$02,$DD                   ; 음 52, 길이 6틱, 게이트 2, 음량 221
    .byte $38,$12,$06,$DD                   ; 음 56, 길이 18틱, 게이트 6, 음량 221
    .byte $37,$0C,$04,$DD                   ; 음 55, 길이 12틱, 게이트 4, 음량 221
    .byte $36,$0C,$04,$DD                   ; 음 54, 길이 12틱, 게이트 4, 음량 221
    .byte $34,$0C,$04,$DD                   ; 음 52, 길이 12틱, 게이트 4, 음량 221
    .byte $A8,$0C                           ; 반복
    .byte $C0,$11                           ; 악기
    .byte $25,$01,$07,$BB                   ; 음 37, 길이 1틱, 게이트 7, 음량 187
    .byte $26,$01,$07,$BB                   ; 음 38, 길이 1틱, 게이트 7, 음량 187
    .byte $27,$01,$0C,$BB                   ; 음 39, 길이 1틱, 게이트 12, 음량 187
    .byte $28,$01,$07,$BB                   ; 음 40, 길이 1틱, 게이트 7, 음량 187
    .byte $29,$01,$07,$BB                   ; 음 41, 길이 1틱, 게이트 7, 음량 187
    .byte $2A,$01,$0C,$BB                   ; 음 42, 길이 1틱, 게이트 12, 음량 187
    .byte $2B,$01,$07,$BB                   ; 음 43, 길이 1틱, 게이트 7, 음량 187
    .byte $2C,$01,$07,$BB                   ; 음 44, 길이 1틱, 게이트 7, 음량 187
    .byte $2D,$01,$06,$BB                   ; 음 45, 길이 1틱, 게이트 6, 음량 187
    .byte $2E,$01,$07,$BB                   ; 음 46, 길이 1틱, 게이트 7, 음량 187
    .byte $2F,$01,$07,$BB                   ; 음 47, 길이 1틱, 게이트 7, 음량 187
    .byte $30,$01,$02,$BB                   ; 음 48, 길이 1틱, 게이트 2, 음량 187
    .byte $31,$48,$49,$BB                   ; 음 49, 길이 72틱, 게이트 73, 음량 187
    .byte $30,$01,$03,$BB                   ; 음 48, 길이 1틱, 게이트 3, 음량 187
    .byte $2F,$01,$03,$BB                   ; 음 47, 길이 1틱, 게이트 3, 음량 187
    .byte $2E,$01,$03,$BB                   ; 음 46, 길이 1틱, 게이트 3, 음량 187
    .byte $2D,$01,$03,$BB                   ; 음 45, 길이 1틱, 게이트 3, 음량 187
    .byte $2C,$01,$03,$BB                   ; 음 44, 길이 1틱, 게이트 3, 음량 187
    .byte $2B,$01,$03,$BB                   ; 음 43, 길이 1틱, 게이트 3, 음량 187
    .byte $2A,$01,$03,$BB                   ; 음 42, 길이 1틱, 게이트 3, 음량 187
    .byte $29,$01,$03,$BB                   ; 음 41, 길이 1틱, 게이트 3, 음량 187
    .byte $28,$01,$03,$BB                   ; 음 40, 길이 1틱, 게이트 3, 음량 187
    .byte $27,$01,$03,$BB                   ; 음 39, 길이 1틱, 게이트 3, 음량 187
    .byte $26,$01,$03,$BB                   ; 음 38, 길이 1틱, 게이트 3, 음량 187
    .byte $25,$01,$03,$BB                   ; 음 37, 길이 1틱, 게이트 3, 음량 187
    .byte $19,$01,$03,$BB                   ; 음 25, 길이 1틱, 게이트 3, 음량 187
    .byte $1A,$01,$03,$BB                   ; 음 26, 길이 1틱, 게이트 3, 음량 187
    .byte $1B,$01,$03,$BB                   ; 음 27, 길이 1틱, 게이트 3, 음량 187
    .byte $1C,$01,$03,$BB                   ; 음 28, 길이 1틱, 게이트 3, 음량 187
    .byte $1D,$01,$03,$BB                   ; 음 29, 길이 1틱, 게이트 3, 음량 187
    .byte $1E,$01,$03,$BB                   ; 음 30, 길이 1틱, 게이트 3, 음량 187
    .byte $1F,$01,$03,$BB                   ; 음 31, 길이 1틱, 게이트 3, 음량 187
    .byte $20,$01,$03,$BB                   ; 음 32, 길이 1틱, 게이트 3, 음량 187
    .byte $21,$01,$03,$BB                   ; 음 33, 길이 1틱, 게이트 3, 음량 187
    .byte $22,$01,$03,$BB                   ; 음 34, 길이 1틱, 게이트 3, 음량 187
    .byte $23,$01,$03,$BB                   ; 음 35, 길이 1틱, 게이트 3, 음량 187
    .byte $24,$01,$03,$BB                   ; 음 36, 길이 1틱, 게이트 3, 음량 187
    .byte $25,$48,$48,$BB                   ; 음 37, 길이 72틱, 게이트 72, 음량 187
    .byte $24,$01,$03,$BB                   ; 음 36, 길이 1틱, 게이트 3, 음량 187
    .byte $23,$01,$03,$BB                   ; 음 35, 길이 1틱, 게이트 3, 음량 187
    .byte $22,$01,$03,$BB                   ; 음 34, 길이 1틱, 게이트 3, 음량 187
    .byte $21,$01,$03,$BB                   ; 음 33, 길이 1틱, 게이트 3, 음량 187
    .byte $20,$01,$03,$BB                   ; 음 32, 길이 1틱, 게이트 3, 음량 187
    .byte $1F,$01,$03,$BB                   ; 음 31, 길이 1틱, 게이트 3, 음량 187
    .byte $1E,$01,$03,$BB                   ; 음 30, 길이 1틱, 게이트 3, 음량 187
    .byte $1D,$01,$03,$BB                   ; 음 29, 길이 1틱, 게이트 3, 음량 187
    .byte $1C,$01,$03,$BB                   ; 음 28, 길이 1틱, 게이트 3, 음량 187
    .byte $1B,$01,$03,$BB                   ; 음 27, 길이 1틱, 게이트 3, 음량 187
    .byte $1A,$01,$03,$BB                   ; 음 26, 길이 1틱, 게이트 3, 음량 187
    .byte $19,$01,$01,$BB                   ; 음 25, 길이 1틱, 게이트 1, 음량 187
    .byte $C0,$10                           ; 악기
    .byte $25,$48,$3C,$FF                   ; 음 37, 길이 72틱, 게이트 60, 음량 255
    .byte $C0,$29                           ; 악기
    .byte $19,$06,$06,$EE                   ; 음 25, 길이 6틱, 게이트 6, 음량 238
    .byte $19,$06,$06,$EE                   ; 음 25, 길이 6틱, 게이트 6, 음량 238
    .byte $19,$06,$06,$00                   ; 음 25, 길이 6틱, 게이트 6, 음량 0
    .byte $19,$06,$06,$EE                   ; 음 25, 길이 6틱, 게이트 6, 음량 238
    .byte $C0,$10                           ; 악기
    .byte $24,$48,$3C,$FF                   ; 음 36, 길이 72틱, 게이트 60, 음량 255
    .byte $C0,$29                           ; 악기
    .byte $19,$06,$06,$EE                   ; 음 25, 길이 6틱, 게이트 6, 음량 238
    .byte $19,$06,$06,$EE                   ; 음 25, 길이 6틱, 게이트 6, 음량 238
    .byte $19,$06,$06,$00                   ; 음 25, 길이 6틱, 게이트 6, 음량 0
    .byte $19,$06,$06,$EE                   ; 음 25, 길이 6틱, 게이트 6, 음량 238
    .byte $C0,$10                           ; 악기
    .byte $23,$48,$3C,$FF                   ; 음 35, 길이 72틱, 게이트 60, 음량 255
    .byte $C0,$29                           ; 악기
    .byte $19,$06,$06,$EE                   ; 음 25, 길이 6틱, 게이트 6, 음량 238
    .byte $19,$06,$06,$EE                   ; 음 25, 길이 6틱, 게이트 6, 음량 238
    .byte $19,$06,$06,$00                   ; 음 25, 길이 6틱, 게이트 6, 음량 0
    .byte $19,$06,$06,$EE                   ; 음 25, 길이 6틱, 게이트 6, 음량 238
    .byte $C0,$10                           ; 악기
    .byte $24,$48,$3C,$FF                   ; 음 36, 길이 72틱, 게이트 60, 음량 255
    .byte $C0,$29                           ; 악기
    .byte $19,$01,$01,$EE                   ; 음 25, 길이 1틱, 게이트 1, 음량 238
    .byte $1A,$01,$01,$EE                   ; 음 26, 길이 1틱, 게이트 1, 음량 238
    .byte $1B,$02,$02,$EE                   ; 음 27, 길이 2틱, 게이트 2, 음량 238
    .byte $1C,$02,$02,$EE                   ; 음 28, 길이 2틱, 게이트 2, 음량 238
    .byte $1D,$02,$02,$EE                   ; 음 29, 길이 2틱, 게이트 2, 음량 238
    .byte $1E,$02,$02,$EE                   ; 음 30, 길이 2틱, 게이트 2, 음량 238
    .byte $1F,$02,$02,$EE                   ; 음 31, 길이 2틱, 게이트 2, 음량 238
    .byte $20,$02,$02,$EE                   ; 음 32, 길이 2틱, 게이트 2, 음량 238
    .byte $21,$02,$02,$EE                   ; 음 33, 길이 2틱, 게이트 2, 음량 238
    .byte $22,$02,$02,$EE                   ; 음 34, 길이 2틱, 게이트 2, 음량 238
    .byte $23,$02,$02,$EE                   ; 음 35, 길이 2틱, 게이트 2, 음량 238
    .byte $24,$02,$02,$EE                   ; 음 36, 길이 2틱, 게이트 2, 음량 238
    .byte $25,$02,$02,$EE                   ; 음 37, 길이 2틱, 게이트 2, 음량 238
    .byte $C0,$08                           ; 악기
    .byte $3D,$0C,$06,$00                   ; 음 61, 길이 12틱, 게이트 6, 음량 0
    .byte $A0,$02                           ; 반복
    .byte $3D,$06,$06,$DD                   ; 음 61, 길이 6틱, 게이트 6, 음량 221
    .byte $3D,$0C,$06,$BB                   ; 음 61, 길이 12틱, 게이트 6, 음량 187
    .byte $3C,$06,$06,$DD                   ; 음 60, 길이 6틱, 게이트 6, 음량 221
    .byte $3C,$06,$06,$BB                   ; 음 60, 길이 6틱, 게이트 6, 음량 187
    .byte $A8,$06                           ; 반복
    .byte $3D,$06,$06,$DD                   ; 음 61, 길이 6틱, 게이트 6, 음량 221
    .byte $3D,$06,$06,$BB                   ; 음 61, 길이 6틱, 게이트 6, 음량 187
    .byte $3C,$06,$06,$DD                   ; 음 60, 길이 6틱, 게이트 6, 음량 221
    .byte $3C,$06,$06,$BB                   ; 음 60, 길이 6틱, 게이트 6, 음량 187
    .byte $23,$0C,$06,$00                   ; 음 35, 길이 12틱, 게이트 6, 음량 0
    .byte $3D,$06,$06,$DD                   ; 음 61, 길이 6틱, 게이트 6, 음량 221
    .byte $3D,$0C,$06,$BB                   ; 음 61, 길이 12틱, 게이트 6, 음량 187
    .byte $3C,$06,$06,$DD                   ; 음 60, 길이 6틱, 게이트 6, 음량 221
    .byte $3C,$0C,$06,$BB                   ; 음 60, 길이 12틱, 게이트 6, 음량 187
    .byte $40,$0C,$0C,$DD                   ; 음 64, 길이 12틱, 게이트 12, 음량 221
    .byte $40,$0C,$0C,$BB                   ; 음 64, 길이 12틱, 게이트 12, 음량 187
    .byte $3F,$0C,$0C,$DD                   ; 음 63, 길이 12틱, 게이트 12, 음량 221
    .byte $3F,$0C,$0C,$BB                   ; 음 63, 길이 12틱, 게이트 12, 음량 187
    .byte $3D,$0C,$06,$00                   ; 음 61, 길이 12틱, 게이트 6, 음량 0
    .byte $A0,$02                           ; 반복
    .byte $3D,$06,$06,$DD                   ; 음 61, 길이 6틱, 게이트 6, 음량 221
    .byte $3D,$0C,$06,$BB                   ; 음 61, 길이 12틱, 게이트 6, 음량 187
    .byte $3C,$06,$06,$DD                   ; 음 60, 길이 6틱, 게이트 6, 음량 221
    .byte $3C,$06,$06,$BB                   ; 음 60, 길이 6틱, 게이트 6, 음량 187
    .byte $A8,$06                           ; 반복
    .byte $3D,$06,$06,$DD                   ; 음 61, 길이 6틱, 게이트 6, 음량 221
    .byte $3D,$06,$06,$BB                   ; 음 61, 길이 6틱, 게이트 6, 음량 187
    .byte $3C,$06,$06,$DD                   ; 음 60, 길이 6틱, 게이트 6, 음량 221
    .byte $3C,$06,$06,$BB                   ; 음 60, 길이 6틱, 게이트 6, 음량 187
    .byte $23,$0C,$06,$00                   ; 음 35, 길이 12틱, 게이트 6, 음량 0
    .byte $3D,$06,$06,$DD                   ; 음 61, 길이 6틱, 게이트 6, 음량 221
    .byte $3D,$0C,$06,$BB                   ; 음 61, 길이 12틱, 게이트 6, 음량 187
    .byte $3C,$06,$06,$DD                   ; 음 60, 길이 6틱, 게이트 6, 음량 221
    .byte $3C,$0C,$06,$BB                   ; 음 60, 길이 12틱, 게이트 6, 음량 187
    .byte $40,$0C,$0C,$DD                   ; 음 64, 길이 12틱, 게이트 12, 음량 221
    .byte $40,$0C,$0C,$BB                   ; 음 64, 길이 12틱, 게이트 12, 음량 187
    .byte $42,$0C,$0C,$DD                   ; 음 66, 길이 12틱, 게이트 12, 음량 221
    .byte $42,$0C,$0C,$BB                   ; 음 66, 길이 12틱, 게이트 12, 음량 187
    .byte $FE                               ; 재시작 위치로 점프
    .byte $0C,$B8,$06,$FF                   ; 도달하지 않는 나머지
; 소리 번호 $0A의 스트림 3. PSG 채널 3, 한 바퀴 1152틱, 처음부터 반복. 악기 9,44,45.
song_10_ch3:
    .byte $C0,$03                           ; 스트림 머리: PSG 채널 
    .byte $B0,$FD                           ; 효과 없음
    .byte $FD,$FD                           ; 재시작 위치 지정
    .byte $A0,$08                           ; 반복
    .byte $C0,$2C                           ; 악기
    .byte $28,$06,$0D,$DD                   ; 음 40, 길이 6틱, 게이트 13, 음량 221
    .byte $28,$03,$07,$BB                   ; 음 40, 길이 3틱, 게이트 7, 음량 187
    .byte $28,$03,$03,$99                   ; 음 40, 길이 3틱, 게이트 3, 음량 153
    .byte $28,$06,$0D,$DD                   ; 음 40, 길이 6틱, 게이트 13, 음량 221
    .byte $28,$03,$07,$BB                   ; 음 40, 길이 3틱, 게이트 7, 음량 187
    .byte $28,$03,$03,$99                   ; 음 40, 길이 3틱, 게이트 3, 음량 153
    .byte $C0,$2D                           ; 악기
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$EE                   ; 음 20, 길이 2틱, 게이트 2, 음량 238
    .byte $14,$02,$02,$EE                   ; 음 20, 길이 2틱, 게이트 2, 음량 238
    .byte $14,$03,$03,$BB                   ; 음 20, 길이 3틱, 게이트 3, 음량 187
    .byte $14,$03,$03,$99                   ; 음 20, 길이 3틱, 게이트 3, 음량 153
    .byte $14,$06,$06,$66                   ; 음 20, 길이 6틱, 게이트 6, 음량 102
    .byte $A8,$06                           ; 반복
    .byte $A0,$08                           ; 반복
    .byte $C0,$09                           ; 악기
    .byte $08,$0C,$0C,$FF                   ; 음 8, 길이 12틱, 게이트 12, 음량 255
    .byte $08,$0C,$0C,$FF                   ; 음 8, 길이 12틱, 게이트 12, 음량 255
    .byte $C0,$2D                           ; 악기
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$EE                   ; 음 20, 길이 2틱, 게이트 2, 음량 238
    .byte $14,$02,$02,$EE                   ; 음 20, 길이 2틱, 게이트 2, 음량 238
    .byte $14,$03,$03,$BB                   ; 음 20, 길이 3틱, 게이트 3, 음량 187
    .byte $14,$03,$03,$99                   ; 음 20, 길이 3틱, 게이트 3, 음량 153
    .byte $14,$06,$06,$66                   ; 음 20, 길이 6틱, 게이트 6, 음량 102
    .byte $A8,$06                           ; 반복
    .byte $A0,$08                           ; 반복
    .byte $C0,$2C                           ; 악기
    .byte $28,$06,$0D,$DD                   ; 음 40, 길이 6틱, 게이트 13, 음량 221
    .byte $28,$03,$07,$BB                   ; 음 40, 길이 3틱, 게이트 7, 음량 187
    .byte $28,$03,$03,$99                   ; 음 40, 길이 3틱, 게이트 3, 음량 153
    .byte $28,$06,$0D,$DD                   ; 음 40, 길이 6틱, 게이트 13, 음량 221
    .byte $28,$03,$07,$BB                   ; 음 40, 길이 3틱, 게이트 7, 음량 187
    .byte $28,$03,$03,$99                   ; 음 40, 길이 3틱, 게이트 3, 음량 153
    .byte $C0,$2D                           ; 악기
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$EE                   ; 음 20, 길이 2틱, 게이트 2, 음량 238
    .byte $14,$02,$02,$EE                   ; 음 20, 길이 2틱, 게이트 2, 음량 238
    .byte $14,$03,$03,$BB                   ; 음 20, 길이 3틱, 게이트 3, 음량 187
    .byte $14,$03,$03,$99                   ; 음 20, 길이 3틱, 게이트 3, 음량 153
    .byte $14,$06,$06,$66                   ; 음 20, 길이 6틱, 게이트 6, 음량 102
    .byte $A8,$06                           ; 반복
    .byte $FE                               ; 재시작 위치로 점프
    .byte $03,$B8,$06,$FF                   ; 도달하지 않는 나머지
; 소리 번호 $0B의 스트림 0. PSG 채널 0, 한 바퀴 2016틱, 끝에서 정지. 악기 8,17,20,21.
song_11_ch0:
    .byte $C0,$00                           ; 스트림 머리: PSG 채널 
    .byte $B0,$FD                           ; 효과 없음
    .byte $C0,$15                           ; 악기
    .byte $46,$18,$18,$FF                   ; 음 70, 길이 24틱, 게이트 24, 음량 255
    .byte $47,$0C,$06,$FF                   ; 음 71, 길이 12틱, 게이트 6, 음량 255
    .byte $44,$18,$18,$FF                   ; 음 68, 길이 24틱, 게이트 24, 음량 255
    .byte $46,$0C,$06,$FF                   ; 음 70, 길이 12틱, 게이트 6, 음량 255
    .byte $42,$18,$18,$FF                   ; 음 66, 길이 24틱, 게이트 24, 음량 255
    .byte $44,$0C,$06,$FF                   ; 음 68, 길이 12틱, 게이트 6, 음량 255
    .byte $41,$24,$12,$FF                   ; 음 65, 길이 36틱, 게이트 18, 음량 255
    .byte $41,$0C,$06,$FF                   ; 음 65, 길이 12틱, 게이트 6, 음량 255
    .byte $42,$0C,$06,$FF                   ; 음 66, 길이 12틱, 게이트 6, 음량 255
    .byte $44,$0C,$06,$FF                   ; 음 68, 길이 12틱, 게이트 6, 음량 255
    .byte $41,$0C,$06,$FF                   ; 음 65, 길이 12틱, 게이트 6, 음량 255
    .byte $3F,$24,$25,$FF                   ; 음 63, 길이 36틱, 게이트 37, 음량 255
    .byte $3F,$3C,$18,$FF                   ; 음 63, 길이 60틱, 게이트 24, 음량 255
    .byte $3B,$0C,$0C,$FF                   ; 음 59, 길이 12틱, 게이트 12, 음량 255
    .byte $3A,$0C,$0C,$FF                   ; 음 58, 길이 12틱, 게이트 12, 음량 255
    .byte $3B,$0C,$0C,$FF                   ; 음 59, 길이 12틱, 게이트 12, 음량 255
    .byte $3D,$18,$18,$FF                   ; 음 61, 길이 24틱, 게이트 24, 음량 255
    .byte $3B,$24,$24,$FF                   ; 음 59, 길이 36틱, 게이트 36, 음량 255
    .byte $C0,$14                           ; 악기
    .byte $2A,$18,$18,$00                   ; 음 42, 길이 24틱, 게이트 24, 음량 0
    .byte $2A,$0C,$0C,$DD                   ; 음 42, 길이 12틱, 게이트 12, 음량 221
    .byte $2A,$0C,$0C,$BB                   ; 음 42, 길이 12틱, 게이트 12, 음량 187
    .byte $2A,$18,$18,$00                   ; 음 42, 길이 24틱, 게이트 24, 음량 0
    .byte $2A,$0C,$0C,$DD                   ; 음 42, 길이 12틱, 게이트 12, 음량 221
    .byte $2A,$0C,$0C,$BB                   ; 음 42, 길이 12틱, 게이트 12, 음량 187
    .byte $31,$18,$18,$00                   ; 음 49, 길이 24틱, 게이트 24, 음량 0
    .byte $31,$0C,$0C,$DD                   ; 음 49, 길이 12틱, 게이트 12, 음량 221
    .byte $31,$0C,$0C,$BB                   ; 음 49, 길이 12틱, 게이트 12, 음량 187
    .byte $31,$18,$18,$00                   ; 음 49, 길이 24틱, 게이트 24, 음량 0
    .byte $31,$0C,$0C,$DD                   ; 음 49, 길이 12틱, 게이트 12, 음량 221
    .byte $31,$0C,$0C,$BB                   ; 음 49, 길이 12틱, 게이트 12, 음량 187
    .byte $0B,$18,$18,$00                   ; 음 11, 길이 24틱, 게이트 24, 음량 0
    .byte $2F,$0C,$0C,$DD                   ; 음 47, 길이 12틱, 게이트 12, 음량 221
    .byte $2F,$0C,$0C,$BB                   ; 음 47, 길이 12틱, 게이트 12, 음량 187
    .byte $2F,$18,$18,$00                   ; 음 47, 길이 24틱, 게이트 24, 음량 0
    .byte $2F,$0C,$0C,$DD                   ; 음 47, 길이 12틱, 게이트 12, 음량 221
    .byte $2F,$0C,$0C,$BB                   ; 음 47, 길이 12틱, 게이트 12, 음량 187
    .byte $31,$18,$18,$00                   ; 음 49, 길이 24틱, 게이트 24, 음량 0
    .byte $31,$0C,$0C,$DD                   ; 음 49, 길이 12틱, 게이트 12, 음량 221
    .byte $44,$02,$0C,$AA                   ; 음 68, 길이 2틱, 게이트 12, 음량 170
    .byte $45,$01,$0C,$AA                   ; 음 69, 길이 1틱, 게이트 12, 음량 170
    .byte $46,$15,$15,$AA                   ; 음 70, 길이 21틱, 게이트 21, 음량 170
    .byte $44,$24,$24,$AA                   ; 음 68, 길이 36틱, 게이트 36, 음량 170
    .byte $47,$18,$0C,$AA                   ; 음 71, 길이 24틱, 게이트 12, 음량 170
    .byte $47,$18,$18,$00                   ; 음 71, 길이 24틱, 게이트 24, 음량 0
    .byte $47,$18,$18,$00                   ; 음 71, 길이 24틱, 게이트 24, 음량 0
    .byte $47,$0C,$0C,$00                   ; 음 71, 길이 12틱, 게이트 12, 음량 0
    .byte $47,$0C,$0E,$AA                   ; 음 71, 길이 12틱, 게이트 14, 음량 170
    .byte $46,$18,$0C,$AA                   ; 음 70, 길이 24틱, 게이트 12, 음량 170
    .byte $46,$18,$18,$00                   ; 음 70, 길이 24틱, 게이트 24, 음량 0
    .byte $46,$18,$18,$00                   ; 음 70, 길이 24틱, 게이트 24, 음량 0
    .byte $46,$0C,$0C,$00                   ; 음 70, 길이 12틱, 게이트 12, 음량 0
    .byte $46,$0C,$0E,$AA                   ; 음 70, 길이 12틱, 게이트 14, 음량 170
    .byte $47,$18,$0C,$AA                   ; 음 71, 길이 24틱, 게이트 12, 음량 170
    .byte $47,$18,$18,$00                   ; 음 71, 길이 24틱, 게이트 24, 음량 0
    .byte $47,$18,$18,$00                   ; 음 71, 길이 24틱, 게이트 24, 음량 0
    .byte $47,$0C,$0C,$00                   ; 음 71, 길이 12틱, 게이트 12, 음량 0
    .byte $47,$06,$07,$AA                   ; 음 71, 길이 6틱, 게이트 7, 음량 170
    .byte $48,$06,$07,$AA                   ; 음 72, 길이 6틱, 게이트 7, 음량 170
    .byte $49,$48,$48,$AA                   ; 음 73, 길이 72틱, 게이트 72, 음량 170
    .byte $49,$18,$18,$88                   ; 음 73, 길이 24틱, 게이트 24, 음량 136
    .byte $C0,$08                           ; 악기
    .byte $A0,$02                           ; 반복
    .byte $3A,$0C,$0D,$CC                   ; 음 58, 길이 12틱, 게이트 13, 음량 204
    .byte $39,$01,$06,$CC                   ; 음 57, 길이 1틱, 게이트 6, 음량 204
    .byte $38,$01,$06,$CC                   ; 음 56, 길이 1틱, 게이트 6, 음량 204
    .byte $37,$01,$06,$CC                   ; 음 55, 길이 1틱, 게이트 6, 음량 204
    .byte $36,$01,$06,$CC                   ; 음 54, 길이 1틱, 게이트 6, 음량 204
    .byte $35,$01,$06,$CC                   ; 음 53, 길이 1틱, 게이트 6, 음량 204
    .byte $34,$01,$01,$CC                   ; 음 52, 길이 1틱, 게이트 1, 음량 204
    .byte $39,$01,$06,$AA                   ; 음 57, 길이 1틱, 게이트 6, 음량 170
    .byte $38,$01,$06,$AA                   ; 음 56, 길이 1틱, 게이트 6, 음량 170
    .byte $37,$01,$06,$AA                   ; 음 55, 길이 1틱, 게이트 6, 음량 170
    .byte $36,$01,$06,$AA                   ; 음 54, 길이 1틱, 게이트 6, 음량 170
    .byte $35,$01,$06,$AA                   ; 음 53, 길이 1틱, 게이트 6, 음량 170
    .byte $34,$01,$01,$AA                   ; 음 52, 길이 1틱, 게이트 1, 음량 170
    .byte $00,$1E,$01,$00                   ; 음 0, 길이 30틱, 게이트 1, 음량 0
    .byte $31,$06,$06,$CC                   ; 음 49, 길이 6틱, 게이트 6, 음량 204
    .byte $33,$06,$06,$CC                   ; 음 51, 길이 6틱, 게이트 6, 음량 204
    .byte $31,$06,$06,$CC                   ; 음 49, 길이 6틱, 게이트 6, 음량 204
    .byte $39,$06,$06,$CC                   ; 음 57, 길이 6틱, 게이트 6, 음량 204
    .byte $36,$06,$06,$CC                   ; 음 54, 길이 6틱, 게이트 6, 음량 204
    .byte $34,$06,$06,$CC                   ; 음 52, 길이 6틱, 게이트 6, 음량 204
    .byte $36,$06,$06,$CC                   ; 음 54, 길이 6틱, 게이트 6, 음량 204
    .byte $A8,$06                           ; 반복
    .byte $36,$0C,$19,$66                   ; 음 54, 길이 12틱, 게이트 25, 음량 102
    .byte $36,$0C,$19,$99                   ; 음 54, 길이 12틱, 게이트 25, 음량 153
    .byte $36,$0C,$19,$BB                   ; 음 54, 길이 12틱, 게이트 25, 음량 187
    .byte $36,$0C,$19,$EE                   ; 음 54, 길이 12틱, 게이트 25, 음량 238
    .byte $36,$0C,$19,$EE                   ; 음 54, 길이 12틱, 게이트 25, 음량 238
    .byte $36,$0C,$19,$EE                   ; 음 54, 길이 12틱, 게이트 25, 음량 238
    .byte $36,$0C,$19,$FF                   ; 음 54, 길이 12틱, 게이트 25, 음량 255
    .byte $36,$0C,$0C,$FF                   ; 음 54, 길이 12틱, 게이트 12, 음량 255
    .byte $31,$0C,$0D,$CC                   ; 음 49, 길이 12틱, 게이트 13, 음량 204
    .byte $30,$01,$07,$CC                   ; 음 48, 길이 1틱, 게이트 7, 음량 204
    .byte $2F,$01,$07,$CC                   ; 음 47, 길이 1틱, 게이트 7, 음량 204
    .byte $2E,$01,$07,$CC                   ; 음 46, 길이 1틱, 게이트 7, 음량 204
    .byte $2D,$01,$07,$CC                   ; 음 45, 길이 1틱, 게이트 7, 음량 204
    .byte $2C,$01,$07,$CC                   ; 음 44, 길이 1틱, 게이트 7, 음량 204
    .byte $2B,$01,$01,$CC                   ; 음 43, 길이 1틱, 게이트 1, 음량 204
    .byte $31,$01,$07,$AA                   ; 음 49, 길이 1틱, 게이트 7, 음량 170
    .byte $30,$01,$07,$AA                   ; 음 48, 길이 1틱, 게이트 7, 음량 170
    .byte $2F,$01,$07,$AA                   ; 음 47, 길이 1틱, 게이트 7, 음량 170
    .byte $2E,$01,$07,$AA                   ; 음 46, 길이 1틱, 게이트 7, 음량 170
    .byte $2D,$01,$07,$AA                   ; 음 45, 길이 1틱, 게이트 7, 음량 170
    .byte $2C,$01,$01,$AA                   ; 음 44, 길이 1틱, 게이트 1, 음량 170
    .byte $00,$48,$01,$00                   ; 음 0, 길이 72틱, 게이트 1, 음량 0
    .byte $A0,$02                           ; 반복
    .byte $3A,$0C,$0D,$CC                   ; 음 58, 길이 12틱, 게이트 13, 음량 204
    .byte $39,$01,$06,$CC                   ; 음 57, 길이 1틱, 게이트 6, 음량 204
    .byte $38,$01,$06,$CC                   ; 음 56, 길이 1틱, 게이트 6, 음량 204
    .byte $37,$01,$06,$CC                   ; 음 55, 길이 1틱, 게이트 6, 음량 204
    .byte $36,$01,$06,$CC                   ; 음 54, 길이 1틱, 게이트 6, 음량 204
    .byte $35,$01,$06,$CC                   ; 음 53, 길이 1틱, 게이트 6, 음량 204
    .byte $34,$01,$01,$CC                   ; 음 52, 길이 1틱, 게이트 1, 음량 204
    .byte $39,$01,$06,$AA                   ; 음 57, 길이 1틱, 게이트 6, 음량 170
    .byte $38,$01,$06,$AA                   ; 음 56, 길이 1틱, 게이트 6, 음량 170
    .byte $37,$01,$06,$AA                   ; 음 55, 길이 1틱, 게이트 6, 음량 170
    .byte $36,$01,$06,$AA                   ; 음 54, 길이 1틱, 게이트 6, 음량 170
    .byte $35,$01,$06,$AA                   ; 음 53, 길이 1틱, 게이트 6, 음량 170
    .byte $34,$01,$01,$AA                   ; 음 52, 길이 1틱, 게이트 1, 음량 170
    .byte $00,$1E,$01,$00                   ; 음 0, 길이 30틱, 게이트 1, 음량 0
    .byte $31,$06,$06,$CC                   ; 음 49, 길이 6틱, 게이트 6, 음량 204
    .byte $33,$06,$06,$CC                   ; 음 51, 길이 6틱, 게이트 6, 음량 204
    .byte $31,$06,$06,$CC                   ; 음 49, 길이 6틱, 게이트 6, 음량 204
    .byte $39,$06,$06,$CC                   ; 음 57, 길이 6틱, 게이트 6, 음량 204
    .byte $36,$06,$06,$CC                   ; 음 54, 길이 6틱, 게이트 6, 음량 204
    .byte $34,$06,$06,$CC                   ; 음 52, 길이 6틱, 게이트 6, 음량 204
    .byte $36,$06,$06,$CC                   ; 음 54, 길이 6틱, 게이트 6, 음량 204
    .byte $A8,$06                           ; 반복
    .byte $36,$0C,$19,$66                   ; 음 54, 길이 12틱, 게이트 25, 음량 102
    .byte $36,$0C,$19,$99                   ; 음 54, 길이 12틱, 게이트 25, 음량 153
    .byte $36,$0C,$19,$BB                   ; 음 54, 길이 12틱, 게이트 25, 음량 187
    .byte $36,$0C,$19,$EE                   ; 음 54, 길이 12틱, 게이트 25, 음량 238
    .byte $36,$0C,$19,$EE                   ; 음 54, 길이 12틱, 게이트 25, 음량 238
    .byte $36,$0C,$19,$EE                   ; 음 54, 길이 12틱, 게이트 25, 음량 238
    .byte $36,$0C,$19,$FF                   ; 음 54, 길이 12틱, 게이트 25, 음량 255
    .byte $36,$0C,$0C,$FF                   ; 음 54, 길이 12틱, 게이트 12, 음량 255
    .byte $C0,$11                           ; 악기
    .byte $0B,$04,$00,$00                   ; 음 11, 길이 4틱, 게이트 0, 음량 0
    .byte $35,$10,$10,$BB                   ; 음 53, 길이 16틱, 게이트 16, 음량 187
    .byte $31,$10,$10,$BB                   ; 음 49, 길이 16틱, 게이트 16, 음량 187
    .byte $2E,$10,$10,$BB                   ; 음 46, 길이 16틱, 게이트 16, 음량 187
    .byte $2F,$10,$10,$BB                   ; 음 47, 길이 16틱, 게이트 16, 음량 187
    .byte $2C,$10,$10,$BB                   ; 음 44, 길이 16틱, 게이트 16, 음량 187
    .byte $29,$10,$10,$BB                   ; 음 41, 길이 16틱, 게이트 16, 음량 187
    .byte $2A,$5C,$5C,$BB                   ; 음 42, 길이 92틱, 게이트 92, 음량 187
    .byte $B8,$02                           ; 효과 없음
    .byte $FF                               ; 끝
; 소리 번호 $0B의 스트림 1. PSG 채널 1, 한 바퀴 2016틱, 끝에서 정지. 악기 17,18.
song_11_ch1:
    .byte $C0,$01                           ; 스트림 머리: PSG 채널 
    .byte $B0,$FD                           ; 효과 없음
    .byte $C0,$12                           ; 악기
    .byte $2E,$0C,$0C,$CC                   ; 음 46, 길이 12틱, 게이트 12, 음량 204
    .byte $2E,$06,$06,$AA                   ; 음 46, 길이 6틱, 게이트 6, 음량 170
    .byte $2E,$06,$06,$99                   ; 음 46, 길이 6틱, 게이트 6, 음량 153
    .byte $2F,$06,$06,$CC                   ; 음 47, 길이 6틱, 게이트 6, 음량 204
    .byte $2F,$06,$06,$AA                   ; 음 47, 길이 6틱, 게이트 6, 음량 170
    .byte $2C,$0C,$0C,$CC                   ; 음 44, 길이 12틱, 게이트 12, 음량 204
    .byte $2C,$06,$06,$AA                   ; 음 44, 길이 6틱, 게이트 6, 음량 170
    .byte $2C,$06,$06,$99                   ; 음 44, 길이 6틱, 게이트 6, 음량 153
    .byte $2E,$06,$06,$CC                   ; 음 46, 길이 6틱, 게이트 6, 음량 204
    .byte $2E,$06,$06,$AA                   ; 음 46, 길이 6틱, 게이트 6, 음량 170
    .byte $2A,$0C,$0C,$CC                   ; 음 42, 길이 12틱, 게이트 12, 음량 204
    .byte $2A,$06,$06,$AA                   ; 음 42, 길이 6틱, 게이트 6, 음량 170
    .byte $2A,$06,$06,$99                   ; 음 42, 길이 6틱, 게이트 6, 음량 153
    .byte $2C,$06,$06,$CC                   ; 음 44, 길이 6틱, 게이트 6, 음량 204
    .byte $2C,$06,$06,$AA                   ; 음 44, 길이 6틱, 게이트 6, 음량 170
    .byte $25,$18,$18,$CC                   ; 음 37, 길이 24틱, 게이트 24, 음량 204
    .byte $25,$06,$06,$AA                   ; 음 37, 길이 6틱, 게이트 6, 음량 170
    .byte $25,$06,$06,$99                   ; 음 37, 길이 6틱, 게이트 6, 음량 153
    .byte $29,$06,$06,$CC                   ; 음 41, 길이 6틱, 게이트 6, 음량 204
    .byte $29,$06,$06,$AA                   ; 음 41, 길이 6틱, 게이트 6, 음량 170
    .byte $2A,$06,$06,$CC                   ; 음 42, 길이 6틱, 게이트 6, 음량 204
    .byte $2A,$06,$06,$AA                   ; 음 42, 길이 6틱, 게이트 6, 음량 170
    .byte $2C,$06,$06,$CC                   ; 음 44, 길이 6틱, 게이트 6, 음량 204
    .byte $2C,$06,$06,$AA                   ; 음 44, 길이 6틱, 게이트 6, 음량 170
    .byte $29,$06,$06,$CC                   ; 음 41, 길이 6틱, 게이트 6, 음량 204
    .byte $29,$06,$06,$AA                   ; 음 41, 길이 6틱, 게이트 6, 음량 170
    .byte $27,$24,$25,$CC                   ; 음 39, 길이 36틱, 게이트 37, 음량 204
    .byte $27,$18,$18,$AA                   ; 음 39, 길이 24틱, 게이트 24, 음량 170
    .byte $27,$0C,$0C,$99                   ; 음 39, 길이 12틱, 게이트 12, 음량 153
    .byte $27,$0C,$0C,$66                   ; 음 39, 길이 12틱, 게이트 12, 음량 102
    .byte $27,$0C,$0C,$55                   ; 음 39, 길이 12틱, 게이트 12, 음량 85
    .byte $23,$06,$06,$CC                   ; 음 35, 길이 6틱, 게이트 6, 음량 204
    .byte $23,$06,$06,$AA                   ; 음 35, 길이 6틱, 게이트 6, 음량 170
    .byte $22,$06,$06,$CC                   ; 음 34, 길이 6틱, 게이트 6, 음량 204
    .byte $22,$06,$06,$AA                   ; 음 34, 길이 6틱, 게이트 6, 음량 170
    .byte $23,$06,$06,$CC                   ; 음 35, 길이 6틱, 게이트 6, 음량 204
    .byte $23,$06,$06,$AA                   ; 음 35, 길이 6틱, 게이트 6, 음량 170
    .byte $25,$0C,$0C,$CC                   ; 음 37, 길이 12틱, 게이트 12, 음량 204
    .byte $25,$06,$06,$AA                   ; 음 37, 길이 6틱, 게이트 6, 음량 170
    .byte $25,$06,$06,$99                   ; 음 37, 길이 6틱, 게이트 6, 음량 153
    .byte $C0,$11                           ; 악기
    .byte $29,$02,$03,$CC                   ; 음 41, 길이 2틱, 게이트 3, 음량 204
    .byte $28,$01,$03,$CC                   ; 음 40, 길이 1틱, 게이트 3, 음량 204
    .byte $27,$09,$09,$CC                   ; 음 39, 길이 9틱, 게이트 9, 음량 204
    .byte $25,$0C,$0C,$CC                   ; 음 37, 길이 12틱, 게이트 12, 음량 204
    .byte $22,$02,$03,$CC                   ; 음 34, 길이 2틱, 게이트 3, 음량 204
    .byte $21,$01,$03,$CC                   ; 음 33, 길이 1틱, 게이트 3, 음량 204
    .byte $20,$09,$09,$CC                   ; 음 32, 길이 9틱, 게이트 9, 음량 204
    .byte $C0,$11                           ; 악기
    .byte $2A,$18,$18,$EE                   ; 음 42, 길이 24틱, 게이트 24, 음량 238
    .byte $27,$0C,$0C,$EE                   ; 음 39, 길이 12틱, 게이트 12, 음량 238
    .byte $2C,$02,$0C,$EE                   ; 음 44, 길이 2틱, 게이트 12, 음량 238
    .byte $2D,$01,$0C,$EE                   ; 음 45, 길이 1틱, 게이트 12, 음량 238
    .byte $2E,$2D,$2D,$EE                   ; 음 46, 길이 45틱, 게이트 45, 음량 238
    .byte $25,$06,$06,$EE                   ; 음 37, 길이 6틱, 게이트 6, 음량 238
    .byte $27,$06,$06,$EE                   ; 음 39, 길이 6틱, 게이트 6, 음량 238
    .byte $2A,$18,$18,$EE                   ; 음 42, 길이 24틱, 게이트 24, 음량 238
    .byte $27,$0C,$0C,$EE                   ; 음 39, 길이 12틱, 게이트 12, 음량 238
    .byte $2C,$02,$2F,$EE                   ; 음 44, 길이 2틱, 게이트 47, 음량 238
    .byte $2D,$01,$2F,$EE                   ; 음 45, 길이 1틱, 게이트 47, 음량 238
    .byte $2E,$15,$15,$EE                   ; 음 46, 길이 21틱, 게이트 21, 음량 238
    .byte $2F,$0C,$0C,$EE                   ; 음 47, 길이 12틱, 게이트 12, 음량 238
    .byte $2E,$0C,$0C,$EE                   ; 음 46, 길이 12틱, 게이트 12, 음량 238
    .byte $2C,$0C,$0D,$EE                   ; 음 44, 길이 12틱, 게이트 13, 음량 238
    .byte $2C,$54,$54,$EE                   ; 음 44, 길이 84틱, 게이트 84, 음량 238
    .byte $2C,$02,$2F,$EE                   ; 음 44, 길이 2틱, 게이트 47, 음량 238
    .byte $2D,$01,$2F,$EE                   ; 음 45, 길이 1틱, 게이트 47, 음량 238
    .byte $2E,$09,$09,$EE                   ; 음 46, 길이 9틱, 게이트 9, 음량 238
    .byte $31,$0C,$0C,$EE                   ; 음 49, 길이 12틱, 게이트 12, 음량 238
    .byte $2E,$06,$06,$EE                   ; 음 46, 길이 6틱, 게이트 6, 음량 238
    .byte $33,$0C,$0C,$EE                   ; 음 51, 길이 12틱, 게이트 12, 음량 238
    .byte $2E,$06,$06,$EE                   ; 음 46, 길이 6틱, 게이트 6, 음량 238
    .byte $31,$18,$18,$EE                   ; 음 49, 길이 24틱, 게이트 24, 음량 238
    .byte $22,$02,$03,$EE                   ; 음 34, 길이 2틱, 게이트 3, 음량 238
    .byte $21,$01,$03,$EE                   ; 음 33, 길이 1틱, 게이트 3, 음량 238
    .byte $20,$09,$09,$EE                   ; 음 32, 길이 9틱, 게이트 9, 음량 238
    .byte $1E,$0C,$0C,$EE                   ; 음 30, 길이 12틱, 게이트 12, 음량 238
    .byte $1B,$02,$03,$EE                   ; 음 27, 길이 2틱, 게이트 3, 음량 238
    .byte $1A,$01,$03,$EE                   ; 음 26, 길이 1틱, 게이트 3, 음량 238
    .byte $19,$09,$09,$EE                   ; 음 25, 길이 9틱, 게이트 9, 음량 238
    .byte $2E,$03,$06,$EE                   ; 음 46, 길이 3틱, 게이트 6, 음량 238
    .byte $2F,$03,$06,$EE                   ; 음 47, 길이 3틱, 게이트 6, 음량 238
    .byte $2F,$2A,$1E,$EE                   ; 음 47, 길이 42틱, 게이트 30, 음량 238
    .byte $2F,$0C,$0C,$EE                   ; 음 47, 길이 12틱, 게이트 12, 음량 238
    .byte $31,$0C,$0C,$EE                   ; 음 49, 길이 12틱, 게이트 12, 음량 238
    .byte $31,$02,$0C,$EE                   ; 음 49, 길이 2틱, 게이트 12, 음량 238
    .byte $32,$01,$0C,$EE                   ; 음 50, 길이 1틱, 게이트 12, 음량 238
    .byte $33,$09,$17,$EE                   ; 음 51, 길이 9틱, 게이트 23, 음량 238
    .byte $31,$0C,$13,$EE                   ; 음 49, 길이 12틱, 게이트 19, 음량 238
    .byte $31,$54,$54,$EE                   ; 음 49, 길이 84틱, 게이트 84, 음량 238
    .byte $31,$04,$04,$EE                   ; 음 49, 길이 4틱, 게이트 4, 음량 238
    .byte $33,$04,$04,$EE                   ; 음 51, 길이 4틱, 게이트 4, 음량 238
    .byte $36,$04,$04,$EE                   ; 음 54, 길이 4틱, 게이트 4, 음량 238
    .byte $38,$30,$30,$EE                   ; 음 56, 길이 48틱, 게이트 48, 음량 238
    .byte $3B,$0C,$0C,$EE                   ; 음 59, 길이 12틱, 게이트 12, 음량 238
    .byte $3D,$0C,$0C,$EE                   ; 음 61, 길이 12틱, 게이트 12, 음량 238
    .byte $3D,$02,$0C,$EE                   ; 음 61, 길이 2틱, 게이트 12, 음량 238
    .byte $3E,$01,$0C,$EE                   ; 음 62, 길이 1틱, 게이트 12, 음량 238
    .byte $3F,$09,$0C,$EE                   ; 음 63, 길이 9틱, 게이트 12, 음량 238
    .byte $3D,$0C,$0E,$EE                   ; 음 61, 길이 12틱, 게이트 14, 음량 238
    .byte $3D,$48,$48,$EE                   ; 음 61, 길이 72틱, 게이트 72, 음량 238
    .byte $3D,$06,$06,$CC                   ; 음 61, 길이 6틱, 게이트 6, 음량 204
    .byte $3D,$06,$06,$BB                   ; 음 61, 길이 6틱, 게이트 6, 음량 187
    .byte $3D,$06,$06,$99                   ; 음 61, 길이 6틱, 게이트 6, 음량 153
    .byte $3D,$06,$06,$66                   ; 음 61, 길이 6틱, 게이트 6, 음량 102
    .byte $17,$18,$18,$00                   ; 음 23, 길이 24틱, 게이트 24, 음량 0
    .byte $3A,$18,$18,$EE                   ; 음 58, 길이 24틱, 게이트 24, 음량 238
    .byte $38,$0C,$0C,$EE                   ; 음 56, 길이 12틱, 게이트 12, 음량 238
    .byte $3A,$18,$18,$EE                   ; 음 58, 길이 24틱, 게이트 24, 음량 238
    .byte $36,$0C,$18,$EE                   ; 음 54, 길이 12틱, 게이트 24, 음량 238
    .byte $36,$18,$18,$EE                   ; 음 54, 길이 24틱, 게이트 24, 음량 238
    .byte $3A,$18,$18,$EE                   ; 음 58, 길이 24틱, 게이트 24, 음량 238
    .byte $38,$0C,$0C,$EE                   ; 음 56, 길이 12틱, 게이트 12, 음량 238
    .byte $3A,$18,$18,$EE                   ; 음 58, 길이 24틱, 게이트 24, 음량 238
    .byte $3B,$0C,$18,$EE                   ; 음 59, 길이 12틱, 게이트 24, 음량 238
    .byte $3B,$60,$60,$EE                   ; 음 59, 길이 96틱, 게이트 96, 음량 238
    .byte $3B,$0C,$0C,$EE                   ; 음 59, 길이 12틱, 게이트 12, 음량 238
    .byte $3A,$0C,$0C,$EE                   ; 음 58, 길이 12틱, 게이트 12, 음량 238
    .byte $3B,$0C,$0C,$EE                   ; 음 59, 길이 12틱, 게이트 12, 음량 238
    .byte $3D,$18,$18,$EE                   ; 음 61, 길이 24틱, 게이트 24, 음량 238
    .byte $3B,$24,$25,$EE                   ; 음 59, 길이 36틱, 게이트 37, 음량 238
    .byte $3B,$18,$0C,$EE                   ; 음 59, 길이 24틱, 게이트 12, 음량 238
    .byte $3A,$18,$18,$EE                   ; 음 58, 길이 24틱, 게이트 24, 음량 238
    .byte $38,$0C,$0C,$EE                   ; 음 56, 길이 12틱, 게이트 12, 음량 238
    .byte $3A,$18,$18,$EE                   ; 음 58, 길이 24틱, 게이트 24, 음량 238
    .byte $36,$0C,$18,$EE                   ; 음 54, 길이 12틱, 게이트 24, 음량 238
    .byte $36,$18,$18,$EE                   ; 음 54, 길이 24틱, 게이트 24, 음량 238
    .byte $3A,$18,$18,$EE                   ; 음 58, 길이 24틱, 게이트 24, 음량 238
    .byte $38,$0C,$0C,$EE                   ; 음 56, 길이 12틱, 게이트 12, 음량 238
    .byte $3A,$18,$18,$EE                   ; 음 58, 길이 24틱, 게이트 24, 음량 238
    .byte $3B,$0C,$18,$EE                   ; 음 59, 길이 12틱, 게이트 24, 음량 238
    .byte $3B,$60,$60,$EE                   ; 음 59, 길이 96틱, 게이트 96, 음량 238
    .byte $3D,$10,$10,$EE                   ; 음 61, 길이 16틱, 게이트 16, 음량 238
    .byte $3A,$10,$10,$EE                   ; 음 58, 길이 16틱, 게이트 16, 음량 238
    .byte $36,$10,$10,$EE                   ; 음 54, 길이 16틱, 게이트 16, 음량 238
    .byte $38,$10,$10,$EE                   ; 음 56, 길이 16틱, 게이트 16, 음량 238
    .byte $35,$10,$10,$EE                   ; 음 53, 길이 16틱, 게이트 16, 음량 238
    .byte $31,$10,$10,$EE                   ; 음 49, 길이 16틱, 게이트 16, 음량 238
    .byte $33,$60,$60,$EE                   ; 음 51, 길이 96틱, 게이트 96, 음량 238
    .byte $B8,$18                           ; 효과 없음
    .byte $FF                               ; 끝
; 소리 번호 $0B의 스트림 2. PSG 채널 2, 한 바퀴 2016틱, 끝에서 정지. 악기 5,17,37,44,45.
song_11_ch2:
    .byte $C0,$02                           ; 스트림 머리: PSG 채널 
    .byte $B0,$FD                           ; 효과 없음
    .byte $C0,$25                           ; 악기
    .byte $36,$0C,$0C,$FF                   ; 음 54, 길이 12틱, 게이트 12, 음량 255
    .byte $36,$0C,$0C,$EE                   ; 음 54, 길이 12틱, 게이트 12, 음량 238
    .byte $38,$06,$06,$FF                   ; 음 56, 길이 6틱, 게이트 6, 음량 255
    .byte $38,$06,$06,$EE                   ; 음 56, 길이 6틱, 게이트 6, 음량 238
    .byte $35,$0C,$0C,$FF                   ; 음 53, 길이 12틱, 게이트 12, 음량 255
    .byte $35,$0C,$0C,$EE                   ; 음 53, 길이 12틱, 게이트 12, 음량 238
    .byte $36,$06,$06,$FF                   ; 음 54, 길이 6틱, 게이트 6, 음량 255
    .byte $36,$06,$06,$EE                   ; 음 54, 길이 6틱, 게이트 6, 음량 238
    .byte $33,$0C,$0C,$FF                   ; 음 51, 길이 12틱, 게이트 12, 음량 255
    .byte $33,$0C,$0C,$EE                   ; 음 51, 길이 12틱, 게이트 12, 음량 238
    .byte $35,$06,$06,$FF                   ; 음 53, 길이 6틱, 게이트 6, 음량 255
    .byte $35,$06,$06,$EE                   ; 음 53, 길이 6틱, 게이트 6, 음량 238
    .byte $31,$12,$12,$FF                   ; 음 49, 길이 18틱, 게이트 18, 음량 255
    .byte $31,$12,$12,$EE                   ; 음 49, 길이 18틱, 게이트 18, 음량 238
    .byte $31,$06,$06,$FF                   ; 음 49, 길이 6틱, 게이트 6, 음량 255
    .byte $31,$06,$06,$EE                   ; 음 49, 길이 6틱, 게이트 6, 음량 238
    .byte $33,$06,$06,$FF                   ; 음 51, 길이 6틱, 게이트 6, 음량 255
    .byte $33,$06,$06,$EE                   ; 음 51, 길이 6틱, 게이트 6, 음량 238
    .byte $35,$06,$06,$FF                   ; 음 53, 길이 6틱, 게이트 6, 음량 255
    .byte $35,$06,$06,$EE                   ; 음 53, 길이 6틱, 게이트 6, 음량 238
    .byte $31,$06,$06,$FF                   ; 음 49, 길이 6틱, 게이트 6, 음량 255
    .byte $31,$06,$06,$EE                   ; 음 49, 길이 6틱, 게이트 6, 음량 238
    .byte $2F,$24,$25,$FF                   ; 음 47, 길이 36틱, 게이트 37, 음량 255
    .byte $2F,$18,$18,$EE                   ; 음 47, 길이 24틱, 게이트 24, 음량 238
    .byte $2F,$0C,$0C,$CC                   ; 음 47, 길이 12틱, 게이트 12, 음량 204
    .byte $2F,$0C,$0C,$AA                   ; 음 47, 길이 12틱, 게이트 12, 음량 170
    .byte $2F,$0C,$0C,$99                   ; 음 47, 길이 12틱, 게이트 12, 음량 153
    .byte $2C,$06,$06,$FF                   ; 음 44, 길이 6틱, 게이트 6, 음량 255
    .byte $2C,$06,$06,$EE                   ; 음 44, 길이 6틱, 게이트 6, 음량 238
    .byte $2A,$06,$06,$FF                   ; 음 42, 길이 6틱, 게이트 6, 음량 255
    .byte $2A,$06,$06,$EE                   ; 음 42, 길이 6틱, 게이트 6, 음량 238
    .byte $2C,$06,$06,$FF                   ; 음 44, 길이 6틱, 게이트 6, 음량 255
    .byte $2C,$06,$06,$EE                   ; 음 44, 길이 6틱, 게이트 6, 음량 238
    .byte $2E,$0C,$0C,$FF                   ; 음 46, 길이 12틱, 게이트 12, 음량 255
    .byte $2E,$06,$06,$EE                   ; 음 46, 길이 6틱, 게이트 6, 음량 238
    .byte $2E,$06,$06,$CC                   ; 음 46, 길이 6틱, 게이트 6, 음량 204
    .byte $C0,$11                           ; 악기
    .byte $2C,$02,$03,$EE                   ; 음 44, 길이 2틱, 게이트 3, 음량 238
    .byte $2D,$01,$04,$EE                   ; 음 45, 길이 1틱, 게이트 4, 음량 238
    .byte $2E,$09,$09,$EE                   ; 음 46, 길이 9틱, 게이트 9, 음량 238
    .byte $31,$0C,$0C,$EE                   ; 음 49, 길이 12틱, 게이트 12, 음량 238
    .byte $2E,$02,$04,$EE                   ; 음 46, 길이 2틱, 게이트 4, 음량 238
    .byte $2D,$01,$04,$EE                   ; 음 45, 길이 1틱, 게이트 4, 음량 238
    .byte $2C,$09,$09,$EE                   ; 음 44, 길이 9틱, 게이트 9, 음량 238
    .byte $A0,$04                           ; 반복
    .byte $C0,$2C                           ; 악기
    .byte $28,$06,$0D,$DD                   ; 음 40, 길이 6틱, 게이트 13, 음량 221
    .byte $28,$03,$07,$BB                   ; 음 40, 길이 3틱, 게이트 7, 음량 187
    .byte $28,$03,$03,$99                   ; 음 40, 길이 3틱, 게이트 3, 음량 153
    .byte $28,$06,$0D,$DD                   ; 음 40, 길이 6틱, 게이트 13, 음량 221
    .byte $28,$03,$07,$BB                   ; 음 40, 길이 3틱, 게이트 7, 음량 187
    .byte $28,$03,$03,$99                   ; 음 40, 길이 3틱, 게이트 3, 음량 153
    .byte $C0,$2D                           ; 악기
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$EE                   ; 음 20, 길이 2틱, 게이트 2, 음량 238
    .byte $14,$02,$02,$EE                   ; 음 20, 길이 2틱, 게이트 2, 음량 238
    .byte $14,$03,$03,$BB                   ; 음 20, 길이 3틱, 게이트 3, 음량 187
    .byte $14,$03,$03,$99                   ; 음 20, 길이 3틱, 게이트 3, 음량 153
    .byte $14,$06,$06,$66                   ; 음 20, 길이 6틱, 게이트 6, 음량 102
    .byte $C0,$2C                           ; 악기
    .byte $28,$06,$0D,$DD                   ; 음 40, 길이 6틱, 게이트 13, 음량 221
    .byte $28,$03,$07,$BB                   ; 음 40, 길이 3틱, 게이트 7, 음량 187
    .byte $28,$03,$03,$99                   ; 음 40, 길이 3틱, 게이트 3, 음량 153
    .byte $28,$06,$0D,$DD                   ; 음 40, 길이 6틱, 게이트 13, 음량 221
    .byte $28,$03,$07,$BB                   ; 음 40, 길이 3틱, 게이트 7, 음량 187
    .byte $28,$03,$03,$99                   ; 음 40, 길이 3틱, 게이트 3, 음량 153
    .byte $C0,$2D                           ; 악기
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$EE                   ; 음 20, 길이 2틱, 게이트 2, 음량 238
    .byte $14,$02,$02,$EE                   ; 음 20, 길이 2틱, 게이트 2, 음량 238
    .byte $14,$03,$03,$BB                   ; 음 20, 길이 3틱, 게이트 3, 음량 187
    .byte $14,$03,$03,$99                   ; 음 20, 길이 3틱, 게이트 3, 음량 153
    .byte $14,$06,$06,$66                   ; 음 20, 길이 6틱, 게이트 6, 음량 102
    .byte $C0,$2C                           ; 악기
    .byte $28,$06,$0D,$DD                   ; 음 40, 길이 6틱, 게이트 13, 음량 221
    .byte $28,$03,$07,$BB                   ; 음 40, 길이 3틱, 게이트 7, 음량 187
    .byte $28,$03,$03,$99                   ; 음 40, 길이 3틱, 게이트 3, 음량 153
    .byte $28,$06,$0D,$DD                   ; 음 40, 길이 6틱, 게이트 13, 음량 221
    .byte $28,$03,$07,$BB                   ; 음 40, 길이 3틱, 게이트 7, 음량 187
    .byte $28,$03,$03,$99                   ; 음 40, 길이 3틱, 게이트 3, 음량 153
    .byte $C0,$2D                           ; 악기
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$EE                   ; 음 20, 길이 2틱, 게이트 2, 음량 238
    .byte $14,$02,$02,$EE                   ; 음 20, 길이 2틱, 게이트 2, 음량 238
    .byte $14,$03,$03,$BB                   ; 음 20, 길이 3틱, 게이트 3, 음량 187
    .byte $14,$03,$03,$99                   ; 음 20, 길이 3틱, 게이트 3, 음량 153
    .byte $14,$06,$06,$66                   ; 음 20, 길이 6틱, 게이트 6, 음량 102
    .byte $C0,$2C                           ; 악기
    .byte $28,$06,$0D,$DD                   ; 음 40, 길이 6틱, 게이트 13, 음량 221
    .byte $28,$03,$07,$BB                   ; 음 40, 길이 3틱, 게이트 7, 음량 187
    .byte $28,$03,$03,$99                   ; 음 40, 길이 3틱, 게이트 3, 음량 153
    .byte $28,$06,$0D,$DD                   ; 음 40, 길이 6틱, 게이트 13, 음량 221
    .byte $28,$03,$07,$BB                   ; 음 40, 길이 3틱, 게이트 7, 음량 187
    .byte $28,$03,$03,$99                   ; 음 40, 길이 3틱, 게이트 3, 음량 153
    .byte $C0,$2D                           ; 악기
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$EE                   ; 음 20, 길이 2틱, 게이트 2, 음량 238
    .byte $14,$02,$02,$EE                   ; 음 20, 길이 2틱, 게이트 2, 음량 238
    .byte $14,$03,$03,$BB                   ; 음 20, 길이 3틱, 게이트 3, 음량 187
    .byte $14,$03,$03,$99                   ; 음 20, 길이 3틱, 게이트 3, 음량 153
    .byte $14,$06,$06,$66                   ; 음 20, 길이 6틱, 게이트 6, 음량 102
    .byte $C0,$2C                           ; 악기
    .byte $28,$06,$0D,$DD                   ; 음 40, 길이 6틱, 게이트 13, 음량 221
    .byte $28,$03,$07,$BB                   ; 음 40, 길이 3틱, 게이트 7, 음량 187
    .byte $28,$03,$03,$99                   ; 음 40, 길이 3틱, 게이트 3, 음량 153
    .byte $28,$06,$0D,$DD                   ; 음 40, 길이 6틱, 게이트 13, 음량 221
    .byte $28,$03,$07,$BB                   ; 음 40, 길이 3틱, 게이트 7, 음량 187
    .byte $28,$03,$03,$99                   ; 음 40, 길이 3틱, 게이트 3, 음량 153
    .byte $C0,$2D                           ; 악기
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$EE                   ; 음 20, 길이 2틱, 게이트 2, 음량 238
    .byte $14,$02,$02,$EE                   ; 음 20, 길이 2틱, 게이트 2, 음량 238
    .byte $14,$03,$03,$BB                   ; 음 20, 길이 3틱, 게이트 3, 음량 187
    .byte $14,$03,$03,$99                   ; 음 20, 길이 3틱, 게이트 3, 음량 153
    .byte $14,$06,$06,$66                   ; 음 20, 길이 6틱, 게이트 6, 음량 102
    .byte $C0,$2C                           ; 악기
    .byte $28,$06,$0D,$DD                   ; 음 40, 길이 6틱, 게이트 13, 음량 221
    .byte $28,$03,$07,$BB                   ; 음 40, 길이 3틱, 게이트 7, 음량 187
    .byte $28,$03,$03,$99                   ; 음 40, 길이 3틱, 게이트 3, 음량 153
    .byte $28,$06,$0D,$DD                   ; 음 40, 길이 6틱, 게이트 13, 음량 221
    .byte $28,$03,$07,$BB                   ; 음 40, 길이 3틱, 게이트 7, 음량 187
    .byte $28,$03,$03,$99                   ; 음 40, 길이 3틱, 게이트 3, 음량 153
    .byte $C0,$2D                           ; 악기
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$EE                   ; 음 20, 길이 2틱, 게이트 2, 음량 238
    .byte $14,$02,$02,$EE                   ; 음 20, 길이 2틱, 게이트 2, 음량 238
    .byte $14,$03,$03,$BB                   ; 음 20, 길이 3틱, 게이트 3, 음량 187
    .byte $14,$03,$03,$99                   ; 음 20, 길이 3틱, 게이트 3, 음량 153
    .byte $14,$06,$06,$66                   ; 음 20, 길이 6틱, 게이트 6, 음량 102
    .byte $C0,$2C                           ; 악기
    .byte $28,$06,$0D,$DD                   ; 음 40, 길이 6틱, 게이트 13, 음량 221
    .byte $28,$03,$07,$BB                   ; 음 40, 길이 3틱, 게이트 7, 음량 187
    .byte $28,$03,$03,$99                   ; 음 40, 길이 3틱, 게이트 3, 음량 153
    .byte $28,$06,$0D,$DD                   ; 음 40, 길이 6틱, 게이트 13, 음량 221
    .byte $28,$03,$07,$BB                   ; 음 40, 길이 3틱, 게이트 7, 음량 187
    .byte $28,$03,$03,$99                   ; 음 40, 길이 3틱, 게이트 3, 음량 153
    .byte $C0,$2D                           ; 악기
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$EE                   ; 음 20, 길이 2틱, 게이트 2, 음량 238
    .byte $14,$02,$02,$EE                   ; 음 20, 길이 2틱, 게이트 2, 음량 238
    .byte $14,$03,$03,$BB                   ; 음 20, 길이 3틱, 게이트 3, 음량 187
    .byte $14,$03,$03,$99                   ; 음 20, 길이 3틱, 게이트 3, 음량 153
    .byte $14,$06,$06,$66                   ; 음 20, 길이 6틱, 게이트 6, 음량 102
    .byte $28,$0C,$0C,$00                   ; 음 40, 길이 12틱, 게이트 12, 음량 0
    .byte $C0,$2C                           ; 악기
    .byte $28,$03,$0D,$DD                   ; 음 40, 길이 3틱, 게이트 13, 음량 221
    .byte $28,$02,$07,$BB                   ; 음 40, 길이 2틱, 게이트 7, 음량 187
    .byte $28,$01,$01,$99                   ; 음 40, 길이 1틱, 게이트 1, 음량 153
    .byte $28,$03,$0D,$DD                   ; 음 40, 길이 3틱, 게이트 13, 음량 221
    .byte $28,$02,$07,$BB                   ; 음 40, 길이 2틱, 게이트 7, 음량 187
    .byte $28,$01,$01,$99                   ; 음 40, 길이 1틱, 게이트 1, 음량 153
    .byte $C0,$2D                           ; 악기
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$EE                   ; 음 20, 길이 2틱, 게이트 2, 음량 238
    .byte $14,$02,$02,$EE                   ; 음 20, 길이 2틱, 게이트 2, 음량 238
    .byte $14,$02,$02,$CC                   ; 음 20, 길이 2틱, 게이트 2, 음량 204
    .byte $14,$02,$02,$BB                   ; 음 20, 길이 2틱, 게이트 2, 음량 187
    .byte $14,$02,$02,$AA                   ; 음 20, 길이 2틱, 게이트 2, 음량 170
    .byte $14,$02,$02,$99                   ; 음 20, 길이 2틱, 게이트 2, 음량 153
    .byte $14,$02,$02,$77                   ; 음 20, 길이 2틱, 게이트 2, 음량 119
    .byte $14,$02,$02,$66                   ; 음 20, 길이 2틱, 게이트 2, 음량 102
    .byte $A8,$08                           ; 반복
    .byte $C0,$05                           ; 악기
    .byte $33,$60,$60,$FF                   ; 음 51, 길이 96틱, 게이트 96, 음량 255
    .byte $B8,$06                           ; 효과 없음
    .byte $FF                               ; 끝
; 소리 번호 $0B의 스트림 3. PSG 채널 3, 한 바퀴 2016틱, 끝에서 정지. 악기 20,41.
song_11_ch3:
    .byte $C0,$03                           ; 스트림 머리: PSG 채널 
    .byte $B0,$FD                           ; 효과 없음
    .byte $C0,$14                           ; 악기
    .byte $42,$24,$18,$AA                   ; 음 66, 길이 36틱, 게이트 24, 음량 170
    .byte $3D,$24,$18,$AA                   ; 음 61, 길이 36틱, 게이트 24, 음량 170
    .byte $3F,$18,$24,$AA                   ; 음 63, 길이 24틱, 게이트 36, 음량 170
    .byte $3F,$0C,$0C,$00                   ; 음 63, 길이 12틱, 게이트 12, 음량 0
    .byte $3D,$24,$25,$AA                   ; 음 61, 길이 36틱, 게이트 37, 음량 170
    .byte $3D,$24,$25,$AA                   ; 음 61, 길이 36틱, 게이트 37, 음량 170
    .byte $3D,$0C,$0C,$AA                   ; 음 61, 길이 12틱, 게이트 12, 음량 170
    .byte $3B,$24,$25,$AA                   ; 음 59, 길이 36틱, 게이트 37, 음량 170
    .byte $3B,$3C,$30,$AA                   ; 음 59, 길이 60틱, 게이트 48, 음량 170
    .byte $3D,$24,$18,$AA                   ; 음 61, 길이 36틱, 게이트 24, 음량 170
    .byte $44,$02,$0C,$AA                   ; 음 68, 길이 2틱, 게이트 12, 음량 170
    .byte $45,$01,$0C,$AA                   ; 음 69, 길이 1틱, 게이트 12, 음량 170
    .byte $46,$15,$15,$AA                   ; 음 70, 길이 21틱, 게이트 21, 음량 170
    .byte $44,$24,$24,$AA                   ; 음 68, 길이 36틱, 게이트 36, 음량 170
    .byte $C0,$29                           ; 악기
    .byte $1E,$18,$0C,$DD                   ; 음 30, 길이 24틱, 게이트 12, 음량 221
    .byte $16,$0C,$06,$DD                   ; 음 22, 길이 12틱, 게이트 6, 음량 221
    .byte $19,$0C,$06,$DD                   ; 음 25, 길이 12틱, 게이트 6, 음량 221
    .byte $19,$0C,$06,$DD                   ; 음 25, 길이 12틱, 게이트 6, 음량 221
    .byte $19,$0C,$06,$DD                   ; 음 25, 길이 12틱, 게이트 6, 음량 221
    .byte $1B,$18                           ; 음 27, 길이 24틱 (다음 뱅크로 이어짐)
; ==== ROM 파일 뱅크 $2E (0x5C000) ====
    .byte $19,$DD                           ; (앞 뱅크에서 이어짐) 게이트 25, 음량 221
    .byte $1B,$0C,$0C,$DD                   ; 음 27, 길이 12틱, 게이트 12, 음량 221
    .byte $19,$18,$0C,$DD                   ; 음 25, 길이 24틱, 게이트 12, 음량 221
    .byte $19,$0C,$06,$DD                   ; 음 25, 길이 12틱, 게이트 6, 음량 221
    .byte $19,$0C,$06,$DD                   ; 음 25, 길이 12틱, 게이트 6, 음량 221
    .byte $19,$0C,$06,$DD                   ; 음 25, 길이 12틱, 게이트 6, 음량 221
    .byte $19,$0C,$06,$DD                   ; 음 25, 길이 12틱, 게이트 6, 음량 221
    .byte $19,$0C,$06,$DD                   ; 음 25, 길이 12틱, 게이트 6, 음량 221
    .byte $17,$24,$25,$DD                   ; 음 23, 길이 36틱, 게이트 37, 음량 221
    .byte $17,$0C,$0C,$DD                   ; 음 23, 길이 12틱, 게이트 12, 음량 221
    .byte $17,$0C,$0C,$DD                   ; 음 23, 길이 12틱, 게이트 12, 음량 221
    .byte $17,$0C,$0C,$DD                   ; 음 23, 길이 12틱, 게이트 12, 음량 221
    .byte $17,$0C,$0C,$DD                   ; 음 23, 길이 12틱, 게이트 12, 음량 221
    .byte $17,$0C,$0C,$DD                   ; 음 23, 길이 12틱, 게이트 12, 음량 221
    .byte $19,$0C,$0C,$DD                   ; 음 25, 길이 12틱, 게이트 12, 음량 221
    .byte $19,$0C,$0C,$DD                   ; 음 25, 길이 12틱, 게이트 12, 음량 221
    .byte $19,$0C,$0C,$DD                   ; 음 25, 길이 12틱, 게이트 12, 음량 221
    .byte $20,$02,$0C,$DD                   ; 음 32, 길이 2틱, 게이트 12, 음량 221
    .byte $21,$01,$0C,$DD                   ; 음 33, 길이 1틱, 게이트 12, 음량 221
    .byte $22,$15,$15,$DD                   ; 음 34, 길이 21틱, 게이트 21, 음량 221
    .byte $20,$24,$24,$DD                   ; 음 32, 길이 36틱, 게이트 36, 음량 221
    .byte $17,$24,$18,$EE                   ; 음 23, 길이 36틱, 게이트 24, 음량 238
    .byte $17,$0C,$0C,$EE                   ; 음 23, 길이 12틱, 게이트 12, 음량 238
    .byte $17,$18,$0C,$EE                   ; 음 23, 길이 24틱, 게이트 12, 음량 238
    .byte $17,$18,$0C,$EE                   ; 음 23, 길이 24틱, 게이트 12, 음량 238
    .byte $16,$24,$18,$EE                   ; 음 22, 길이 36틱, 게이트 24, 음량 238
    .byte $16,$0C,$0C,$EE                   ; 음 22, 길이 12틱, 게이트 12, 음량 238
    .byte $16,$18,$0C,$EE                   ; 음 22, 길이 24틱, 게이트 12, 음량 238
    .byte $16,$18,$0C,$EE                   ; 음 22, 길이 24틱, 게이트 12, 음량 238
    .byte $17,$24,$18,$EE                   ; 음 23, 길이 36틱, 게이트 24, 음량 238
    .byte $17,$0C,$0C,$EE                   ; 음 23, 길이 12틱, 게이트 12, 음량 238
    .byte $17,$18,$0C,$EE                   ; 음 23, 길이 24틱, 게이트 12, 음량 238
    .byte $17,$18,$0C,$EE                   ; 음 23, 길이 24틱, 게이트 12, 음량 238
    .byte $19,$24,$18,$EE                   ; 음 25, 길이 36틱, 게이트 24, 음량 238
    .byte $19,$0C,$0C,$EE                   ; 음 25, 길이 12틱, 게이트 12, 음량 238
    .byte $22,$04,$07,$EE                   ; 음 34, 길이 4틱, 게이트 7, 음량 238
    .byte $21,$02,$07,$EE                   ; 음 33, 길이 2틱, 게이트 7, 음량 238
    .byte $20,$06,$06,$EE                   ; 음 32, 길이 6틱, 게이트 6, 음량 238
    .byte $1E,$06,$06,$EE                   ; 음 30, 길이 6틱, 게이트 6, 음량 238
    .byte $1B,$06,$06,$EE                   ; 음 27, 길이 6틱, 게이트 6, 음량 238
    .byte $19,$06,$06,$EE                   ; 음 25, 길이 6틱, 게이트 6, 음량 238
    .byte $1B,$06,$06,$EE                   ; 음 27, 길이 6틱, 게이트 6, 음량 238
    .byte $1E,$06,$06,$EE                   ; 음 30, 길이 6틱, 게이트 6, 음량 238
    .byte $1E,$06,$06,$EE                   ; 음 30, 길이 6틱, 게이트 6, 음량 238
    .byte $1B,$0C,$0C,$00                   ; 음 27, 길이 12틱, 게이트 12, 음량 0
    .byte $1E,$18,$18,$DD                   ; 음 30, 길이 24틱, 게이트 24, 음량 221
    .byte $1E,$0C,$0C,$EE                   ; 음 30, 길이 12틱, 게이트 12, 음량 238
    .byte $1E,$18,$18,$DD                   ; 음 30, 길이 24틱, 게이트 24, 음량 221
    .byte $1E,$0C,$0C,$EE                   ; 음 30, 길이 12틱, 게이트 12, 음량 238
    .byte $1E,$0C,$0C,$DD                   ; 음 30, 길이 12틱, 게이트 12, 음량 221
    .byte $1E,$18,$18,$DD                   ; 음 30, 길이 24틱, 게이트 24, 음량 221
    .byte $1E,$0C,$0C,$EE                   ; 음 30, 길이 12틱, 게이트 12, 음량 238
    .byte $1E,$0C,$0C,$DD                   ; 음 30, 길이 12틱, 게이트 12, 음량 221
    .byte $1E,$18,$18,$DD                   ; 음 30, 길이 24틱, 게이트 24, 음량 221
    .byte $1E,$0C,$0C,$EE                   ; 음 30, 길이 12틱, 게이트 12, 음량 238
    .byte $17,$0C,$18,$DD                   ; 음 23, 길이 12틱, 게이트 24, 음량 221
    .byte $17,$0C,$0C,$DD                   ; 음 23, 길이 12틱, 게이트 12, 음량 221
    .byte $17,$0C,$0C,$EE                   ; 음 23, 길이 12틱, 게이트 12, 음량 238
    .byte $17,$0C,$0C,$DD                   ; 음 23, 길이 12틱, 게이트 12, 음량 221
    .byte $1B,$0C,$0C,$EE                   ; 음 27, 길이 12틱, 게이트 12, 음량 238
    .byte $17,$0C,$0C,$DD                   ; 음 23, 길이 12틱, 게이트 12, 음량 221
    .byte $1E,$0C,$0C,$EE                   ; 음 30, 길이 12틱, 게이트 12, 음량 238
    .byte $17,$0C,$0C,$DD                   ; 음 23, 길이 12틱, 게이트 12, 음량 221
    .byte $20,$0C,$0C,$EE                   ; 음 32, 길이 12틱, 게이트 12, 음량 238
    .byte $0B,$0C,$0C,$00                   ; 음 11, 길이 12틱, 게이트 12, 음량 0
    .byte $19,$06,$06,$EE                   ; 음 25, 길이 6틱, 게이트 6, 음량 238
    .byte $1B,$06,$06,$EE                   ; 음 27, 길이 6틱, 게이트 6, 음량 238
    .byte $1E,$0C,$0C,$EE                   ; 음 30, 길이 12틱, 게이트 12, 음량 238
    .byte $1B,$06,$06,$EE                   ; 음 27, 길이 6틱, 게이트 6, 음량 238
    .byte $20,$02,$03,$EE                   ; 음 32, 길이 2틱, 게이트 3, 음량 238
    .byte $21,$01,$03,$EE                   ; 음 33, 길이 1틱, 게이트 3, 음량 238
    .byte $22,$09,$09,$EE                   ; 음 34, 길이 9틱, 게이트 9, 음량 238
    .byte $20,$02,$03,$EE                   ; 음 32, 길이 2틱, 게이트 3, 음량 238
    .byte $21,$01,$03,$EE                   ; 음 33, 길이 1틱, 게이트 3, 음량 238
    .byte $22,$09,$09,$EE                   ; 음 34, 길이 9틱, 게이트 9, 음량 238
    .byte $20,$0C,$0C,$EE                   ; 음 32, 길이 12틱, 게이트 12, 음량 238
    .byte $1E,$06,$06,$EE                   ; 음 30, 길이 6틱, 게이트 6, 음량 238
    .byte $1B,$0C,$0C,$EE                   ; 음 27, 길이 12틱, 게이트 12, 음량 238
    .byte $1B,$0C,$0C,$00                   ; 음 27, 길이 12틱, 게이트 12, 음량 0
    .byte $1E,$18,$18,$DD                   ; 음 30, 길이 24틱, 게이트 24, 음량 221
    .byte $1E,$0C,$0C,$EE                   ; 음 30, 길이 12틱, 게이트 12, 음량 238
    .byte $1E,$18,$18,$DD                   ; 음 30, 길이 24틱, 게이트 24, 음량 221
    .byte $1E,$0C,$0C,$EE                   ; 음 30, 길이 12틱, 게이트 12, 음량 238
    .byte $1E,$0C,$0C,$DD                   ; 음 30, 길이 12틱, 게이트 12, 음량 221
    .byte $1E,$18,$18,$DD                   ; 음 30, 길이 24틱, 게이트 24, 음량 221
    .byte $1E,$0C,$0C,$EE                   ; 음 30, 길이 12틱, 게이트 12, 음량 238
    .byte $1E,$0C,$0C,$DD                   ; 음 30, 길이 12틱, 게이트 12, 음량 221
    .byte $1E,$18,$18,$DD                   ; 음 30, 길이 24틱, 게이트 24, 음량 221
    .byte $1E,$0C,$0C,$EE                   ; 음 30, 길이 12틱, 게이트 12, 음량 238
    .byte $17,$0C,$18,$DD                   ; 음 23, 길이 12틱, 게이트 24, 음량 221
    .byte $17,$0C,$0C,$DD                   ; 음 23, 길이 12틱, 게이트 12, 음량 221
    .byte $17,$0C,$0C,$EE                   ; 음 23, 길이 12틱, 게이트 12, 음량 238
    .byte $17,$0C,$0C,$DD                   ; 음 23, 길이 12틱, 게이트 12, 음량 221
    .byte $1B,$0C,$0C,$EE                   ; 음 27, 길이 12틱, 게이트 12, 음량 238
    .byte $17,$0C,$0C,$DD                   ; 음 23, 길이 12틱, 게이트 12, 음량 221
    .byte $1E,$0C,$0C,$EE                   ; 음 30, 길이 12틱, 게이트 12, 음량 238
    .byte $17,$0C,$0C,$DD                   ; 음 23, 길이 12틱, 게이트 12, 음량 221
    .byte $20,$0C,$0C,$EE                   ; 음 32, 길이 12틱, 게이트 12, 음량 238
    .byte $25,$10,$10,$EE                   ; 음 37, 길이 16틱, 게이트 16, 음량 238
    .byte $27,$10,$10,$EE                   ; 음 39, 길이 16틱, 게이트 16, 음량 238
    .byte $22,$10,$10,$EE                   ; 음 34, 길이 16틱, 게이트 16, 음량 238
    .byte $1E,$10,$10,$EE                   ; 음 30, 길이 16틱, 게이트 16, 음량 238
    .byte $20,$10,$10,$EE                   ; 음 32, 길이 16틱, 게이트 16, 음량 238
    .byte $22,$10,$10,$EE                   ; 음 34, 길이 16틱, 게이트 16, 음량 238
    .byte $A0,$30                           ; 반복
    .byte $1B,$02,$05,$EE                   ; 음 27, 길이 2틱, 게이트 5, 음량 238
    .byte $A8,$02                           ; 반복
    .byte $B8,$03                           ; 효과 없음
    .byte $FF                               ; 끝
; 소리 번호 $0C의 스트림 0. PSG 채널 0, 한 바퀴 2304틱, 처음부터 반복. 악기 44,45.
song_12_ch0:
    .byte $C0,$00                           ; 스트림 머리: PSG 채널 
    .byte $B0,$FD                           ; 효과 없음
    .byte $FD,$FD                           ; 재시작 위치 지정
    .byte $A0,$28                           ; 반복
    .byte $C0,$2C                           ; 악기
    .byte $28,$06,$0D,$DD                   ; 음 40, 길이 6틱, 게이트 13, 음량 221
    .byte $28,$03,$07,$BB                   ; 음 40, 길이 3틱, 게이트 7, 음량 187
    .byte $28,$03,$03,$99                   ; 음 40, 길이 3틱, 게이트 3, 음량 153
    .byte $28,$06,$0D,$DD                   ; 음 40, 길이 6틱, 게이트 13, 음량 221
    .byte $28,$03,$07,$BB                   ; 음 40, 길이 3틱, 게이트 7, 음량 187
    .byte $28,$03,$03,$99                   ; 음 40, 길이 3틱, 게이트 3, 음량 153
    .byte $C0,$2D                           ; 악기
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$EE                   ; 음 20, 길이 2틱, 게이트 2, 음량 238
    .byte $14,$02,$02,$EE                   ; 음 20, 길이 2틱, 게이트 2, 음량 238
    .byte $14,$03,$03,$BB                   ; 음 20, 길이 3틱, 게이트 3, 음량 187
    .byte $14,$03,$03,$99                   ; 음 20, 길이 3틱, 게이트 3, 음량 153
    .byte $14,$06,$06,$66                   ; 음 20, 길이 6틱, 게이트 6, 음량 102
    .byte $A8,$01                           ; 반복
    .byte $C0,$2C                           ; 악기
    .byte $28,$03,$0D,$DD                   ; 음 40, 길이 3틱, 게이트 13, 음량 221
    .byte $28,$02,$07,$BB                   ; 음 40, 길이 2틱, 게이트 7, 음량 187
    .byte $28,$01,$01,$99                   ; 음 40, 길이 1틱, 게이트 1, 음량 153
    .byte $28,$03,$0D,$DD                   ; 음 40, 길이 3틱, 게이트 13, 음량 221
    .byte $28,$02,$07,$BB                   ; 음 40, 길이 2틱, 게이트 7, 음량 187
    .byte $28,$01,$01,$99                   ; 음 40, 길이 1틱, 게이트 1, 음량 153
    .byte $C0,$2D                           ; 악기
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$EE                   ; 음 20, 길이 2틱, 게이트 2, 음량 238
    .byte $14,$02,$02,$EE                   ; 음 20, 길이 2틱, 게이트 2, 음량 238
    .byte $C0,$2C                           ; 악기
    .byte $28,$06,$0D,$DD                   ; 음 40, 길이 6틱, 게이트 13, 음량 221
    .byte $28,$03,$07,$BB                   ; 음 40, 길이 3틱, 게이트 7, 음량 187
    .byte $28,$03,$03,$99                   ; 음 40, 길이 3틱, 게이트 3, 음량 153
    .byte $C0,$2D                           ; 악기
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$EE                   ; 음 20, 길이 2틱, 게이트 2, 음량 238
    .byte $14,$02,$02,$EE                   ; 음 20, 길이 2틱, 게이트 2, 음량 238
    .byte $C0,$2C                           ; 악기
    .byte $28,$06,$0D,$DD                   ; 음 40, 길이 6틱, 게이트 13, 음량 221
    .byte $28,$03,$07,$BB                   ; 음 40, 길이 3틱, 게이트 7, 음량 187
    .byte $28,$03,$03,$99                   ; 음 40, 길이 3틱, 게이트 3, 음량 153
    .byte $C0,$2D                           ; 악기
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$EE                   ; 음 20, 길이 2틱, 게이트 2, 음량 238
    .byte $14,$02,$02,$EE                   ; 음 20, 길이 2틱, 게이트 2, 음량 238
    .byte $C0,$2C                           ; 악기
    .byte $28,$03,$0D,$DD                   ; 음 40, 길이 3틱, 게이트 13, 음량 221
    .byte $28,$02,$07,$BB                   ; 음 40, 길이 2틱, 게이트 7, 음량 187
    .byte $28,$01,$01,$99                   ; 음 40, 길이 1틱, 게이트 1, 음량 153
    .byte $28,$03,$0D,$DD                   ; 음 40, 길이 3틱, 게이트 13, 음량 221
    .byte $28,$02,$07,$BB                   ; 음 40, 길이 2틱, 게이트 7, 음량 187
    .byte $28,$01,$01,$99                   ; 음 40, 길이 1틱, 게이트 1, 음량 153
    .byte $28,$03,$0D,$DD                   ; 음 40, 길이 3틱, 게이트 13, 음량 221
    .byte $28,$02,$07,$BB                   ; 음 40, 길이 2틱, 게이트 7, 음량 187
    .byte $28,$01,$01,$99                   ; 음 40, 길이 1틱, 게이트 1, 음량 153
    .byte $28,$03,$0D,$DD                   ; 음 40, 길이 3틱, 게이트 13, 음량 221
    .byte $28,$02,$07,$BB                   ; 음 40, 길이 2틱, 게이트 7, 음량 187
    .byte $28,$01,$01,$99                   ; 음 40, 길이 1틱, 게이트 1, 음량 153
    .byte $28,$03,$0D,$DD                   ; 음 40, 길이 3틱, 게이트 13, 음량 221
    .byte $28,$02,$07,$BB                   ; 음 40, 길이 2틱, 게이트 7, 음량 187
    .byte $28,$01,$01,$99                   ; 음 40, 길이 1틱, 게이트 1, 음량 153
    .byte $28,$03,$0D,$DD                   ; 음 40, 길이 3틱, 게이트 13, 음량 221
    .byte $28,$02,$07,$BB                   ; 음 40, 길이 2틱, 게이트 7, 음량 187
    .byte $28,$01,$01,$99                   ; 음 40, 길이 1틱, 게이트 1, 음량 153
    .byte $C0,$2D                           ; 악기
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$EE                   ; 음 20, 길이 2틱, 게이트 2, 음량 238
    .byte $14,$02,$02,$EE                   ; 음 20, 길이 2틱, 게이트 2, 음량 238
    .byte $C0,$2C                           ; 악기
    .byte $28,$06,$0D,$DD                   ; 음 40, 길이 6틱, 게이트 13, 음량 221
    .byte $28,$03,$07,$BB                   ; 음 40, 길이 3틱, 게이트 7, 음량 187
    .byte $28,$03,$03,$99                   ; 음 40, 길이 3틱, 게이트 3, 음량 153
    .byte $C0,$2D                           ; 악기
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$EE                   ; 음 20, 길이 2틱, 게이트 2, 음량 238
    .byte $14,$02,$02,$EE                   ; 음 20, 길이 2틱, 게이트 2, 음량 238
    .byte $C0,$2C                           ; 악기
    .byte $28,$06,$0D,$DD                   ; 음 40, 길이 6틱, 게이트 13, 음량 221
    .byte $28,$03,$07,$BB                   ; 음 40, 길이 3틱, 게이트 7, 음량 187
    .byte $28,$03,$03,$99                   ; 음 40, 길이 3틱, 게이트 3, 음량 153
    .byte $C0,$2D                           ; 악기
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$EE                   ; 음 20, 길이 2틱, 게이트 2, 음량 238
    .byte $14,$02,$02,$EE                   ; 음 20, 길이 2틱, 게이트 2, 음량 238
    .byte $C0,$2C                           ; 악기
    .byte $28,$04,$0D,$FF                   ; 음 40, 길이 4틱, 게이트 13, 음량 255
    .byte $28,$03,$07,$DD                   ; 음 40, 길이 3틱, 게이트 7, 음량 221
    .byte $28,$01,$01,$BB                   ; 음 40, 길이 1틱, 게이트 1, 음량 187
    .byte $28,$04,$0D,$FF                   ; 음 40, 길이 4틱, 게이트 13, 음량 255
    .byte $28,$03,$07,$DD                   ; 음 40, 길이 3틱, 게이트 7, 음량 221
    .byte $28,$01,$01,$BB                   ; 음 40, 길이 1틱, 게이트 1, 음량 187
    .byte $28,$04,$0D,$FF                   ; 음 40, 길이 4틱, 게이트 13, 음량 255
    .byte $28,$03,$07,$DD                   ; 음 40, 길이 3틱, 게이트 7, 음량 221
    .byte $28,$01,$01,$BB                   ; 음 40, 길이 1틱, 게이트 1, 음량 187
    .byte $28,$03,$0D,$DD                   ; 음 40, 길이 3틱, 게이트 13, 음량 221
    .byte $28,$02,$07,$BB                   ; 음 40, 길이 2틱, 게이트 7, 음량 187
    .byte $28,$01,$01,$99                   ; 음 40, 길이 1틱, 게이트 1, 음량 153
    .byte $28,$03,$0D,$DD                   ; 음 40, 길이 3틱, 게이트 13, 음량 221
    .byte $28,$02,$07,$BB                   ; 음 40, 길이 2틱, 게이트 7, 음량 187
    .byte $28,$01,$01,$99                   ; 음 40, 길이 1틱, 게이트 1, 음량 153
    .byte $C0,$2D                           ; 악기
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$EE                   ; 음 20, 길이 2틱, 게이트 2, 음량 238
    .byte $14,$02,$02,$EE                   ; 음 20, 길이 2틱, 게이트 2, 음량 238
    .byte $C0,$2C                           ; 악기
    .byte $28,$06,$0D,$DD                   ; 음 40, 길이 6틱, 게이트 13, 음량 221
    .byte $28,$03,$07,$BB                   ; 음 40, 길이 3틱, 게이트 7, 음량 187
    .byte $28,$03,$03,$99                   ; 음 40, 길이 3틱, 게이트 3, 음량 153
    .byte $C0,$2D                           ; 악기
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$EE                   ; 음 20, 길이 2틱, 게이트 2, 음량 238
    .byte $14,$02,$02,$EE                   ; 음 20, 길이 2틱, 게이트 2, 음량 238
    .byte $C0,$2C                           ; 악기
    .byte $28,$06,$0D,$DD                   ; 음 40, 길이 6틱, 게이트 13, 음량 221
    .byte $28,$03,$07,$BB                   ; 음 40, 길이 3틱, 게이트 7, 음량 187
    .byte $28,$03,$03,$99                   ; 음 40, 길이 3틱, 게이트 3, 음량 153
    .byte $C0,$2D                           ; 악기
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$EE                   ; 음 20, 길이 2틱, 게이트 2, 음량 238
    .byte $14,$02,$02,$EE                   ; 음 20, 길이 2틱, 게이트 2, 음량 238
    .byte $C0,$2C                           ; 악기
    .byte $28,$03,$0D,$DD                   ; 음 40, 길이 3틱, 게이트 13, 음량 221
    .byte $28,$02,$07,$BB                   ; 음 40, 길이 2틱, 게이트 7, 음량 187
    .byte $28,$01,$01,$99                   ; 음 40, 길이 1틱, 게이트 1, 음량 153
    .byte $28,$03,$0D,$DD                   ; 음 40, 길이 3틱, 게이트 13, 음량 221
    .byte $28,$02,$07,$BB                   ; 음 40, 길이 2틱, 게이트 7, 음량 187
    .byte $28,$01,$01,$99                   ; 음 40, 길이 1틱, 게이트 1, 음량 153
    .byte $28,$03,$0D,$DD                   ; 음 40, 길이 3틱, 게이트 13, 음량 221
    .byte $28,$02,$07,$BB                   ; 음 40, 길이 2틱, 게이트 7, 음량 187
    .byte $28,$01,$01,$99                   ; 음 40, 길이 1틱, 게이트 1, 음량 153
    .byte $28,$03,$0D,$DD                   ; 음 40, 길이 3틱, 게이트 13, 음량 221
    .byte $28,$02,$07,$BB                   ; 음 40, 길이 2틱, 게이트 7, 음량 187
    .byte $28,$01,$01,$99                   ; 음 40, 길이 1틱, 게이트 1, 음량 153
    .byte $28,$03,$0D,$DD                   ; 음 40, 길이 3틱, 게이트 13, 음량 221
    .byte $28,$02,$07,$BB                   ; 음 40, 길이 2틱, 게이트 7, 음량 187
    .byte $28,$01,$01,$99                   ; 음 40, 길이 1틱, 게이트 1, 음량 153
    .byte $28,$03,$0D,$DD                   ; 음 40, 길이 3틱, 게이트 13, 음량 221
    .byte $28,$02,$07,$BB                   ; 음 40, 길이 2틱, 게이트 7, 음량 187
    .byte $28,$01,$01,$99                   ; 음 40, 길이 1틱, 게이트 1, 음량 153
    .byte $C0,$2D                           ; 악기
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$EE                   ; 음 20, 길이 2틱, 게이트 2, 음량 238
    .byte $14,$02,$02,$EE                   ; 음 20, 길이 2틱, 게이트 2, 음량 238
    .byte $C0,$2C                           ; 악기
    .byte $28,$06,$0D,$DD                   ; 음 40, 길이 6틱, 게이트 13, 음량 221
    .byte $28,$03,$07,$BB                   ; 음 40, 길이 3틱, 게이트 7, 음량 187
    .byte $28,$03,$03,$99                   ; 음 40, 길이 3틱, 게이트 3, 음량 153
    .byte $C0,$2D                           ; 악기
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$EE                   ; 음 20, 길이 2틱, 게이트 2, 음량 238
    .byte $14,$02,$02,$EE                   ; 음 20, 길이 2틱, 게이트 2, 음량 238
    .byte $C0,$2C                           ; 악기
    .byte $28,$06,$0D,$DD                   ; 음 40, 길이 6틱, 게이트 13, 음량 221
    .byte $28,$03,$07,$BB                   ; 음 40, 길이 3틱, 게이트 7, 음량 187
    .byte $28,$03,$03,$99                   ; 음 40, 길이 3틱, 게이트 3, 음량 153
    .byte $C0,$2D                           ; 악기
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$EE                   ; 음 20, 길이 2틱, 게이트 2, 음량 238
    .byte $14,$02,$02,$EE                   ; 음 20, 길이 2틱, 게이트 2, 음량 238
    .byte $C0,$2C                           ; 악기
    .byte $28,$03,$0D,$FF                   ; 음 40, 길이 3틱, 게이트 13, 음량 255
    .byte $28,$02,$07,$DD                   ; 음 40, 길이 2틱, 게이트 7, 음량 221
    .byte $28,$01,$01,$BB                   ; 음 40, 길이 1틱, 게이트 1, 음량 187
    .byte $28,$03,$0D,$EE                   ; 음 40, 길이 3틱, 게이트 13, 음량 238
    .byte $28,$02,$07,$DD                   ; 음 40, 길이 2틱, 게이트 7, 음량 221
    .byte $28,$01,$01,$BB                   ; 음 40, 길이 1틱, 게이트 1, 음량 187
    .byte $28,$03,$0D,$EE                   ; 음 40, 길이 3틱, 게이트 13, 음량 238
    .byte $28,$02,$07,$CC                   ; 음 40, 길이 2틱, 게이트 7, 음량 204
    .byte $28,$01,$01,$AA                   ; 음 40, 길이 1틱, 게이트 1, 음량 170
    .byte $28,$03,$0D,$DD                   ; 음 40, 길이 3틱, 게이트 13, 음량 221
    .byte $28,$02,$03,$CC                   ; 음 40, 길이 2틱, 게이트 3, 음량 204
    .byte $28,$01,$03,$AA                   ; 음 40, 길이 1틱, 게이트 3, 음량 170
    .byte $FE                               ; 재시작 위치로 점프
    .byte $03,$B8,$06,$FF                   ; 도달하지 않는 나머지
; 소리 번호 $0C의 스트림 1. PSG 채널 1, 한 바퀴 2304틱, 처음부터 반복. 악기 12,41.
song_12_ch1:
    .byte $C0,$01                           ; 스트림 머리: PSG 채널 
    .byte $B0,$FD                           ; 효과 없음
    .byte $FD,$FD                           ; 재시작 위치 지정
    .byte $A0,$02                           ; 반복
    .byte $C0,$29                           ; 악기
    .byte $23,$06,$06,$DD                   ; 음 35, 길이 6틱, 게이트 6, 음량 221
    .byte $22,$06,$06,$DD                   ; 음 34, 길이 6틱, 게이트 6, 음량 221
    .byte $23,$06,$06,$DD                   ; 음 35, 길이 6틱, 게이트 6, 음량 221
    .byte $24,$06,$06,$DD                   ; 음 36, 길이 6틱, 게이트 6, 음량 221
    .byte $C0,$0C                           ; 악기
    .byte $14,$06,$01,$DD                   ; 음 20, 길이 6틱, 게이트 1, 음량 221
    .byte $15,$06,$01,$DD                   ; 음 21, 길이 6틱, 게이트 1, 음량 221
    .byte $14,$06,$01,$DD                   ; 음 20, 길이 6틱, 게이트 1, 음량 221
    .byte $15,$06,$01,$DD                   ; 음 21, 길이 6틱, 게이트 1, 음량 221
    .byte $14,$06,$01,$DD                   ; 음 20, 길이 6틱, 게이트 1, 음량 221
    .byte $15,$06,$01,$DD                   ; 음 21, 길이 6틱, 게이트 1, 음량 221
    .byte $14,$06,$01,$DD                   ; 음 20, 길이 6틱, 게이트 1, 음량 221
    .byte $15,$06,$01,$DD                   ; 음 21, 길이 6틱, 게이트 1, 음량 221
    .byte $14,$03,$01,$DD                   ; 음 20, 길이 3틱, 게이트 1, 음량 221
    .byte $15,$03,$01,$DD                   ; 음 21, 길이 3틱, 게이트 1, 음량 221
    .byte $14,$03,$01,$DD                   ; 음 20, 길이 3틱, 게이트 1, 음량 221
    .byte $15,$03,$01,$DD                   ; 음 21, 길이 3틱, 게이트 1, 음량 221
    .byte $14,$06,$01,$DD                   ; 음 20, 길이 6틱, 게이트 1, 음량 221
    .byte $15,$06,$01,$DD                   ; 음 21, 길이 6틱, 게이트 1, 음량 221
    .byte $C0,$29                           ; 악기
    .byte $23,$06,$06,$DD                   ; 음 35, 길이 6틱, 게이트 6, 음량 221
    .byte $22,$06,$06,$DD                   ; 음 34, 길이 6틱, 게이트 6, 음량 221
    .byte $23,$06,$06,$DD                   ; 음 35, 길이 6틱, 게이트 6, 음량 221
    .byte $24,$06,$06,$DD                   ; 음 36, 길이 6틱, 게이트 6, 음량 221
    .byte $C0,$0C                           ; 악기
    .byte $15,$06,$01,$DD                   ; 음 21, 길이 6틱, 게이트 1, 음량 221
    .byte $C0,$29                           ; 악기
    .byte $27,$06,$06,$DD                   ; 음 39, 길이 6틱, 게이트 6, 음량 221
    .byte $C0,$0C                           ; 악기
    .byte $14,$06,$01,$DD                   ; 음 20, 길이 6틱, 게이트 1, 음량 221
    .byte $15,$06,$01,$DD                   ; 음 21, 길이 6틱, 게이트 1, 음량 221
    .byte $C0,$29                           ; 악기
    .byte $28,$06,$06,$DD                   ; 음 40, 길이 6틱, 게이트 6, 음량 221
    .byte $C0,$0C                           ; 악기
    .byte $14,$06,$01,$DD                   ; 음 20, 길이 6틱, 게이트 1, 음량 221
    .byte $15,$06,$01,$DD                   ; 음 21, 길이 6틱, 게이트 1, 음량 221
    .byte $C0,$29                           ; 악기
    .byte $29,$06,$06,$DD                   ; 음 41, 길이 6틱, 게이트 6, 음량 221
    .byte $C0,$0C                           ; 악기
    .byte $14,$03,$01,$DD                   ; 음 20, 길이 3틱, 게이트 1, 음량 221
    .byte $15,$03,$01,$DD                   ; 음 21, 길이 3틱, 게이트 1, 음량 221
    .byte $14,$03,$01,$DD                   ; 음 20, 길이 3틱, 게이트 1, 음량 221
    .byte $15,$03,$01,$DD                   ; 음 21, 길이 3틱, 게이트 1, 음량 221
    .byte $C0,$29                           ; 악기
    .byte $2A,$06,$06,$DD                   ; 음 42, 길이 6틱, 게이트 6, 음량 221
    .byte $C0,$0C                           ; 악기
    .byte $14,$06,$01,$DD                   ; 음 20, 길이 6틱, 게이트 1, 음량 221
    .byte $C0,$29                           ; 악기
    .byte $23,$06,$06,$DD                   ; 음 35, 길이 6틱, 게이트 6, 음량 221
    .byte $22,$06,$06,$DD                   ; 음 34, 길이 6틱, 게이트 6, 음량 221
    .byte $23,$06,$06,$DD                   ; 음 35, 길이 6틱, 게이트 6, 음량 221
    .byte $24,$06,$06,$DD                   ; 음 36, 길이 6틱, 게이트 6, 음량 221
    .byte $C0,$0C                           ; 악기
    .byte $14,$06,$01,$DD                   ; 음 20, 길이 6틱, 게이트 1, 음량 221
    .byte $15,$06,$01,$DD                   ; 음 21, 길이 6틱, 게이트 1, 음량 221
    .byte $14,$06,$01,$DD                   ; 음 20, 길이 6틱, 게이트 1, 음량 221
    .byte $15,$06,$01,$DD                   ; 음 21, 길이 6틱, 게이트 1, 음량 221
    .byte $14,$06,$01,$DD                   ; 음 20, 길이 6틱, 게이트 1, 음량 221
    .byte $15,$06,$01,$DD                   ; 음 21, 길이 6틱, 게이트 1, 음량 221
    .byte $14,$06,$01,$DD                   ; 음 20, 길이 6틱, 게이트 1, 음량 221
    .byte $15,$06,$01,$DD                   ; 음 21, 길이 6틱, 게이트 1, 음량 221
    .byte $14,$03,$01,$DD                   ; 음 20, 길이 3틱, 게이트 1, 음량 221
    .byte $15,$03,$01,$DD                   ; 음 21, 길이 3틱, 게이트 1, 음량 221
    .byte $14,$03,$01,$DD                   ; 음 20, 길이 3틱, 게이트 1, 음량 221
    .byte $15,$03,$01,$DD                   ; 음 21, 길이 3틱, 게이트 1, 음량 221
    .byte $14,$06,$01,$DD                   ; 음 20, 길이 6틱, 게이트 1, 음량 221
    .byte $15,$06,$01,$DD                   ; 음 21, 길이 6틱, 게이트 1, 음량 221
    .byte $C0,$29                           ; 악기
    .byte $23,$06,$06,$DD                   ; 음 35, 길이 6틱, 게이트 6, 음량 221
    .byte $22,$06,$06,$DD                   ; 음 34, 길이 6틱, 게이트 6, 음량 221
    .byte $23,$06,$06,$DD                   ; 음 35, 길이 6틱, 게이트 6, 음량 221
    .byte $24,$06,$06,$DD                   ; 음 36, 길이 6틱, 게이트 6, 음량 221
    .byte $C0,$0C                           ; 악기
    .byte $15,$06,$01,$DD                   ; 음 21, 길이 6틱, 게이트 1, 음량 221
    .byte $C0,$29                           ; 악기
    .byte $27,$06,$06,$DD                   ; 음 39, 길이 6틱, 게이트 6, 음량 221
    .byte $C0,$0C                           ; 악기
    .byte $14,$06,$01,$DD                   ; 음 20, 길이 6틱, 게이트 1, 음량 221
    .byte $15,$06,$01,$DD                   ; 음 21, 길이 6틱, 게이트 1, 음량 221
    .byte $C0,$29                           ; 악기
    .byte $28,$06,$06,$DD                   ; 음 40, 길이 6틱, 게이트 6, 음량 221
    .byte $C0,$0C                           ; 악기
    .byte $14,$06,$01,$DD                   ; 음 20, 길이 6틱, 게이트 1, 음량 221
    .byte $15,$06,$01,$DD                   ; 음 21, 길이 6틱, 게이트 1, 음량 221
    .byte $C0,$29                           ; 악기
    .byte $29,$06,$06,$DD                   ; 음 41, 길이 6틱, 게이트 6, 음량 221
    .byte $C0,$0C                           ; 악기
    .byte $14,$03,$01,$DD                   ; 음 20, 길이 3틱, 게이트 1, 음량 221
    .byte $15,$03,$01,$DD                   ; 음 21, 길이 3틱, 게이트 1, 음량 221
    .byte $14,$03,$01,$DD                   ; 음 20, 길이 3틱, 게이트 1, 음량 221
    .byte $15,$03,$01,$DD                   ; 음 21, 길이 3틱, 게이트 1, 음량 221
    .byte $C0,$29                           ; 악기
    .byte $2A,$06,$06,$DD                   ; 음 42, 길이 6틱, 게이트 6, 음량 221
    .byte $C0,$0C                           ; 악기
    .byte $14,$06,$01,$DD                   ; 음 20, 길이 6틱, 게이트 1, 음량 221
    .byte $C0,$29                           ; 악기
    .byte $23,$06,$06,$DD                   ; 음 35, 길이 6틱, 게이트 6, 음량 221
    .byte $22,$06,$06,$DD                   ; 음 34, 길이 6틱, 게이트 6, 음량 221
    .byte $23,$06,$06,$DD                   ; 음 35, 길이 6틱, 게이트 6, 음량 221
    .byte $24,$06,$06,$DD                   ; 음 36, 길이 6틱, 게이트 6, 음량 221
    .byte $C0,$0C                           ; 악기
    .byte $14,$06,$01,$DD                   ; 음 20, 길이 6틱, 게이트 1, 음량 221
    .byte $15,$06,$01,$DD                   ; 음 21, 길이 6틱, 게이트 1, 음량 221
    .byte $14,$06,$01,$DD                   ; 음 20, 길이 6틱, 게이트 1, 음량 221
    .byte $15,$06,$01,$DD                   ; 음 21, 길이 6틱, 게이트 1, 음량 221
    .byte $14,$06,$01,$DD                   ; 음 20, 길이 6틱, 게이트 1, 음량 221
    .byte $15,$06,$01,$DD                   ; 음 21, 길이 6틱, 게이트 1, 음량 221
    .byte $14,$06,$01,$DD                   ; 음 20, 길이 6틱, 게이트 1, 음량 221
    .byte $15,$06,$01,$DD                   ; 음 21, 길이 6틱, 게이트 1, 음량 221
    .byte $14,$03,$01,$DD                   ; 음 20, 길이 3틱, 게이트 1, 음량 221
    .byte $15,$03,$01,$DD                   ; 음 21, 길이 3틱, 게이트 1, 음량 221
    .byte $14,$03,$01,$DD                   ; 음 20, 길이 3틱, 게이트 1, 음량 221
    .byte $15,$03,$01,$DD                   ; 음 21, 길이 3틱, 게이트 1, 음량 221
    .byte $14,$06,$01,$DD                   ; 음 20, 길이 6틱, 게이트 1, 음량 221
    .byte $15,$06,$01,$DD                   ; 음 21, 길이 6틱, 게이트 1, 음량 221
    .byte $C0,$29                           ; 악기
    .byte $23,$06,$06,$DD                   ; 음 35, 길이 6틱, 게이트 6, 음량 221
    .byte $22,$06,$06,$DD                   ; 음 34, 길이 6틱, 게이트 6, 음량 221
    .byte $23,$06,$06,$DD                   ; 음 35, 길이 6틱, 게이트 6, 음량 221
    .byte $24,$06,$06,$DD                   ; 음 36, 길이 6틱, 게이트 6, 음량 221
    .byte $C0,$0C                           ; 악기
    .byte $15,$06,$01,$DD                   ; 음 21, 길이 6틱, 게이트 1, 음량 221
    .byte $C0,$29                           ; 악기
    .byte $27,$06,$06,$DD                   ; 음 39, 길이 6틱, 게이트 6, 음량 221
    .byte $C0,$0C                           ; 악기
    .byte $14,$06,$01,$DD                   ; 음 20, 길이 6틱, 게이트 1, 음량 221
    .byte $15,$06,$01,$DD                   ; 음 21, 길이 6틱, 게이트 1, 음량 221
    .byte $C0,$29                           ; 악기
    .byte $28,$06,$06,$DD                   ; 음 40, 길이 6틱, 게이트 6, 음량 221
    .byte $C0,$0C                           ; 악기
    .byte $14,$06,$01,$DD                   ; 음 20, 길이 6틱, 게이트 1, 음량 221
    .byte $15,$06,$01,$DD                   ; 음 21, 길이 6틱, 게이트 1, 음량 221
    .byte $C0,$29                           ; 악기
    .byte $29,$06,$06,$DD                   ; 음 41, 길이 6틱, 게이트 6, 음량 221
    .byte $C0,$0C                           ; 악기
    .byte $14,$03,$01,$DD                   ; 음 20, 길이 3틱, 게이트 1, 음량 221
    .byte $15,$03,$01,$DD                   ; 음 21, 길이 3틱, 게이트 1, 음량 221
    .byte $14,$03,$01,$DD                   ; 음 20, 길이 3틱, 게이트 1, 음량 221
    .byte $15,$03,$01,$DD                   ; 음 21, 길이 3틱, 게이트 1, 음량 221
    .byte $C0,$29                           ; 악기
    .byte $2A,$06,$06,$DD                   ; 음 42, 길이 6틱, 게이트 6, 음량 221
    .byte $C0,$0C                           ; 악기
    .byte $14,$06,$01,$DD                   ; 음 20, 길이 6틱, 게이트 1, 음량 221
    .byte $C0,$29                           ; 악기
    .byte $23,$06,$06,$DD                   ; 음 35, 길이 6틱, 게이트 6, 음량 221
    .byte $22,$06,$06,$DD                   ; 음 34, 길이 6틱, 게이트 6, 음량 221
    .byte $23,$06,$06,$DD                   ; 음 35, 길이 6틱, 게이트 6, 음량 221
    .byte $24,$06,$06,$DD                   ; 음 36, 길이 6틱, 게이트 6, 음량 221
    .byte $C0,$0C                           ; 악기
    .byte $14,$06,$01,$DD                   ; 음 20, 길이 6틱, 게이트 1, 음량 221
    .byte $15,$06,$01,$DD                   ; 음 21, 길이 6틱, 게이트 1, 음량 221
    .byte $14,$06,$01,$DD                   ; 음 20, 길이 6틱, 게이트 1, 음량 221
    .byte $15,$06,$01,$DD                   ; 음 21, 길이 6틱, 게이트 1, 음량 221
    .byte $14,$06,$01,$DD                   ; 음 20, 길이 6틱, 게이트 1, 음량 221
    .byte $15,$06,$01,$DD                   ; 음 21, 길이 6틱, 게이트 1, 음량 221
    .byte $14,$06,$01,$DD                   ; 음 20, 길이 6틱, 게이트 1, 음량 221
    .byte $15,$06,$01,$DD                   ; 음 21, 길이 6틱, 게이트 1, 음량 221
    .byte $14,$03,$01,$DD                   ; 음 20, 길이 3틱, 게이트 1, 음량 221
    .byte $15,$03,$01,$DD                   ; 음 21, 길이 3틱, 게이트 1, 음량 221
    .byte $14,$03,$01,$DD                   ; 음 20, 길이 3틱, 게이트 1, 음량 221
    .byte $15,$03,$01,$DD                   ; 음 21, 길이 3틱, 게이트 1, 음량 221
    .byte $14,$06,$01,$DD                   ; 음 20, 길이 6틱, 게이트 1, 음량 221
    .byte $15,$06,$01,$DD                   ; 음 21, 길이 6틱, 게이트 1, 음량 221
    .byte $C0,$29                           ; 악기
    .byte $23,$06,$06,$DD                   ; 음 35, 길이 6틱, 게이트 6, 음량 221
    .byte $22,$06,$06,$DD                   ; 음 34, 길이 6틱, 게이트 6, 음량 221
    .byte $23,$06,$06,$DD                   ; 음 35, 길이 6틱, 게이트 6, 음량 221
    .byte $24,$06,$06,$DD                   ; 음 36, 길이 6틱, 게이트 6, 음량 221
    .byte $C0,$0C                           ; 악기
    .byte $14,$06,$01,$DD                   ; 음 20, 길이 6틱, 게이트 1, 음량 221
    .byte $C0,$29                           ; 악기
    .byte $20,$06,$06,$DD                   ; 음 32, 길이 6틱, 게이트 6, 음량 221
    .byte $C0,$0C                           ; 악기
    .byte $15,$06,$01,$DD                   ; 음 21, 길이 6틱, 게이트 1, 음량 221
    .byte $C0,$29                           ; 악기
    .byte $1F,$06,$06,$DD                   ; 음 31, 길이 6틱, 게이트 6, 음량 221
    .byte $C0,$0C                           ; 악기
    .byte $14,$06,$01,$DD                   ; 음 20, 길이 6틱, 게이트 1, 음량 221
    .byte $C0,$29                           ; 악기
    .byte $1E,$06,$06,$DD                   ; 음 30, 길이 6틱, 게이트 6, 음량 221
    .byte $C0,$0C                           ; 악기
    .byte $15,$06,$01,$DD                   ; 음 21, 길이 6틱, 게이트 1, 음량 221
    .byte $C0,$29                           ; 악기
    .byte $1D,$06,$06,$DD                   ; 음 29, 길이 6틱, 게이트 6, 음량 221
    .byte $1C,$0C,$0C,$DD                   ; 음 28, 길이 12틱, 게이트 12, 음량 221
    .byte $C0,$0C                           ; 악기
    .byte $14,$03,$01,$DD                   ; 음 20, 길이 3틱, 게이트 1, 음량 221
    .byte $15,$03,$01,$DD                   ; 음 21, 길이 3틱, 게이트 1, 음량 221
    .byte $14,$03,$01,$DD                   ; 음 20, 길이 3틱, 게이트 1, 음량 221
    .byte $15,$03,$01,$DD                   ; 음 21, 길이 3틱, 게이트 1, 음량 221
    .byte $A8,$08                           ; 반복
    .byte $A0,$02                           ; 반복
    .byte $C0,$29                           ; 악기
    .byte $23,$06,$06,$DD                   ; 음 35, 길이 6틱, 게이트 6, 음량 221
    .byte $22,$06,$06,$DD                   ; 음 34, 길이 6틱, 게이트 6, 음량 221
    .byte $23,$06,$06,$DD                   ; 음 35, 길이 6틱, 게이트 6, 음량 221
    .byte $24,$06,$06,$DD                   ; 음 36, 길이 6틱, 게이트 6, 음량 221
    .byte $C0,$0C                           ; 악기
    .byte $14,$06,$01,$DD                   ; 음 20, 길이 6틱, 게이트 1, 음량 221
    .byte $15,$06,$01,$DD                   ; 음 21, 길이 6틱, 게이트 1, 음량 221
    .byte $14,$06,$01,$DD                   ; 음 20, 길이 6틱, 게이트 1, 음량 221
    .byte $15,$06,$01,$DD                   ; 음 21, 길이 6틱, 게이트 1, 음량 221
    .byte $14,$06,$01,$DD                   ; 음 20, 길이 6틱, 게이트 1, 음량 221
    .byte $15,$06,$01,$DD                   ; 음 21, 길이 6틱, 게이트 1, 음량 221
    .byte $14,$06,$01,$DD                   ; 음 20, 길이 6틱, 게이트 1, 음량 221
    .byte $15,$06,$01,$DD                   ; 음 21, 길이 6틱, 게이트 1, 음량 221
    .byte $14,$03,$01,$DD                   ; 음 20, 길이 3틱, 게이트 1, 음량 221
    .byte $15,$03,$01,$DD                   ; 음 21, 길이 3틱, 게이트 1, 음량 221
    .byte $14,$03,$01,$DD                   ; 음 20, 길이 3틱, 게이트 1, 음량 221
    .byte $15,$03,$01,$DD                   ; 음 21, 길이 3틱, 게이트 1, 음량 221
    .byte $14,$06,$01,$DD                   ; 음 20, 길이 6틱, 게이트 1, 음량 221
    .byte $15,$06,$01,$DD                   ; 음 21, 길이 6틱, 게이트 1, 음량 221
    .byte $C0,$29                           ; 악기
    .byte $23,$06,$06,$DD                   ; 음 35, 길이 6틱, 게이트 6, 음량 221
    .byte $22,$06,$06,$DD                   ; 음 34, 길이 6틱, 게이트 6, 음량 221
    .byte $23,$06,$06,$DD                   ; 음 35, 길이 6틱, 게이트 6, 음량 221
    .byte $24,$06,$06,$DD                   ; 음 36, 길이 6틱, 게이트 6, 음량 221
    .byte $C0,$0C                           ; 악기
    .byte $15,$06,$01,$DD                   ; 음 21, 길이 6틱, 게이트 1, 음량 221
    .byte $C0,$29                           ; 악기
    .byte $27,$06,$06,$DD                   ; 음 39, 길이 6틱, 게이트 6, 음량 221
    .byte $C0,$0C                           ; 악기
    .byte $14,$06,$01,$DD                   ; 음 20, 길이 6틱, 게이트 1, 음량 221
    .byte $15,$06,$01,$DD                   ; 음 21, 길이 6틱, 게이트 1, 음량 221
    .byte $C0,$29                           ; 악기
    .byte $28,$06,$06,$DD                   ; 음 40, 길이 6틱, 게이트 6, 음량 221
    .byte $C0,$0C                           ; 악기
    .byte $14,$06,$01,$DD                   ; 음 20, 길이 6틱, 게이트 1, 음량 221
    .byte $15,$06,$01,$DD                   ; 음 21, 길이 6틱, 게이트 1, 음량 221
    .byte $C0,$29                           ; 악기
    .byte $29,$06,$06,$DD                   ; 음 41, 길이 6틱, 게이트 6, 음량 221
    .byte $C0,$0C                           ; 악기
    .byte $14,$03,$01,$DD                   ; 음 20, 길이 3틱, 게이트 1, 음량 221
    .byte $15,$03,$01,$DD                   ; 음 21, 길이 3틱, 게이트 1, 음량 221
    .byte $14,$03,$01,$DD                   ; 음 20, 길이 3틱, 게이트 1, 음량 221
    .byte $15,$03,$01,$DD                   ; 음 21, 길이 3틱, 게이트 1, 음량 221
    .byte $C0,$29                           ; 악기
    .byte $2A,$06,$06,$DD                   ; 음 42, 길이 6틱, 게이트 6, 음량 221
    .byte $C0,$0C                           ; 악기
    .byte $14,$06,$01,$DD                   ; 음 20, 길이 6틱, 게이트 1, 음량 221
    .byte $A8,$12                           ; 반복
    .byte $C0,$0C                           ; 악기
    .byte $14,$06,$01,$DD                   ; 음 20, 길이 6틱, 게이트 1, 음량 221
    .byte $C0,$29                           ; 악기
    .byte $1C,$06,$06,$DD                   ; 음 28, 길이 6틱, 게이트 6, 음량 221
    .byte $1A,$06,$06,$DD                   ; 음 26, 길이 6틱, 게이트 6, 음량 221
    .byte $17,$06,$06,$DD                   ; 음 23, 길이 6틱, 게이트 6, 음량 221
    .byte $1A,$0C,$06,$DD                   ; 음 26, 길이 12틱, 게이트 6, 음량 221
    .byte $17,$0C,$06,$DD                   ; 음 23, 길이 12틱, 게이트 6, 음량 221
    .byte $15,$0C,$06,$DD                   ; 음 21, 길이 12틱, 게이트 6, 음량 221
    .byte $17,$0C,$06,$DD                   ; 음 23, 길이 12틱, 게이트 6, 음량 221
    .byte $C0,$0C                           ; 악기
    .byte $A0,$02                           ; 반복
    .byte $14,$06,$01,$DD                   ; 음 20, 길이 6틱, 게이트 1, 음량 221
    .byte $15,$06,$01,$DD                   ; 음 21, 길이 6틱, 게이트 1, 음량 221
    .byte $A8,$06                           ; 반복
    .byte $14,$06,$01,$DD                   ; 음 20, 길이 6틱, 게이트 1, 음량 221
    .byte $C0,$29                           ; 악기
    .byte $1C,$06,$06,$DD                   ; 음 28, 길이 6틱, 게이트 6, 음량 221
    .byte $1A,$06,$06,$DD                   ; 음 26, 길이 6틱, 게이트 6, 음량 221
    .byte $17,$06,$06,$DD                   ; 음 23, 길이 6틱, 게이트 6, 음량 221
    .byte $1A,$0C,$06,$DD                   ; 음 26, 길이 12틱, 게이트 6, 음량 221
    .byte $17,$0C,$06,$DD                   ; 음 23, 길이 12틱, 게이트 6, 음량 221
    .byte $10,$10,$10,$DD                   ; 음 16, 길이 16틱, 게이트 16, 음량 221
    .byte $11,$10,$10,$DD                   ; 음 17, 길이 16틱, 게이트 16, 음량 221
    .byte $12,$10,$10,$DD                   ; 음 18, 길이 16틱, 게이트 16, 음량 221
    .byte $C0,$0C                           ; 악기
    .byte $14,$06,$01,$DD                   ; 음 20, 길이 6틱, 게이트 1, 음량 221
    .byte $C0,$29                           ; 악기
    .byte $1C,$06,$06,$DD                   ; 음 28, 길이 6틱, 게이트 6, 음량 221
    .byte $1A,$06,$06,$DD                   ; 음 26, 길이 6틱, 게이트 6, 음량 221
    .byte $17,$06,$06,$DD                   ; 음 23, 길이 6틱, 게이트 6, 음량 221
    .byte $1A,$0C,$06,$DD                   ; 음 26, 길이 12틱, 게이트 6, 음량 221
    .byte $17,$0C,$06,$DD                   ; 음 23, 길이 12틱, 게이트 6, 음량 221
    .byte $15,$0C,$06,$DD                   ; 음 21, 길이 12틱, 게이트 6, 음량 221
    .byte $17,$0C,$06,$DD                   ; 음 23, 길이 12틱, 게이트 6, 음량 221
    .byte $C0,$0C                           ; 악기
    .byte $A0,$02                           ; 반복
    .byte $14,$06,$01,$DD                   ; 음 20, 길이 6틱, 게이트 1, 음량 221
    .byte $15,$06,$01,$DD                   ; 음 21, 길이 6틱, 게이트 1, 음량 221
    .byte $A8,$06                           ; 반복
    .byte $14,$06,$01,$DD                   ; 음 20, 길이 6틱, 게이트 1, 음량 221
    .byte $C0,$29                           ; 악기
    .byte $1C,$06,$06,$DD                   ; 음 28, 길이 6틱, 게이트 6, 음량 221
    .byte $1A,$06,$06,$DD                   ; 음 26, 길이 6틱, 게이트 6, 음량 221
    .byte $17,$06,$06,$DD                   ; 음 23, 길이 6틱, 게이트 6, 음량 221
    .byte $1A,$0C,$06,$DD                   ; 음 26, 길이 12틱, 게이트 6, 음량 221
    .byte $17,$0C,$06,$DD                   ; 음 23, 길이 12틱, 게이트 6, 음량 221
    .byte $21,$0C,$0C,$DD                   ; 음 33, 길이 12틱, 게이트 12, 음량 221
    .byte $22,$06,$06,$DD                   ; 음 34, 길이 6틱, 게이트 6, 음량 221
    .byte $23,$0C,$0C,$DD                   ; 음 35, 길이 12틱, 게이트 12, 음량 221
    .byte $C0,$0C                           ; 악기
    .byte $14,$03,$01,$DD                   ; 음 20, 길이 3틱, 게이트 1, 음량 221
    .byte $15,$03,$01,$DD                   ; 음 21, 길이 3틱, 게이트 1, 음량 221
    .byte $14,$06,$01,$DD                   ; 음 20, 길이 6틱, 게이트 1, 음량 221
    .byte $15,$06,$01,$DD                   ; 음 21, 길이 6틱, 게이트 1, 음량 221
    .byte $FE                               ; 재시작 위치로 점프
    .byte $02,$B8,$02,$FF                   ; 도달하지 않는 나머지
; 소리 번호 $0C의 스트림 2. PSG 채널 2, 한 바퀴 2304틱, 처음부터 반복. 악기 8,16,17,35.
song_12_ch2:
    .byte $C0,$02                           ; 스트림 머리: PSG 채널 
    .byte $B0,$FD                           ; 효과 없음
    .byte $FD,$FD                           ; 재시작 위치 지정
    .byte $C0,$11                           ; 악기
    .byte $27,$60,$61,$BB                   ; 음 39, 길이 96틱, 게이트 97, 음량 187
    .byte $31,$60,$61,$CC                   ; 음 49, 길이 96틱, 게이트 97, 음량 204
    .byte $33,$60,$61,$CC                   ; 음 51, 길이 96틱, 게이트 97, 음량 204
    .byte $27,$60,$61,$DD                   ; 음 39, 길이 96틱, 게이트 97, 음량 221
    .byte $31,$60,$61,$DD                   ; 음 49, 길이 96틱, 게이트 97, 음량 221
    .byte $33,$60,$61,$DD                   ; 음 51, 길이 96틱, 게이트 97, 음량 221
    .byte $27,$60,$61,$DD                   ; 음 39, 길이 96틱, 게이트 97, 음량 221
    .byte $C0,$10                           ; 악기
    .byte $23,$60,$60,$EE                   ; 음 35, 길이 96틱, 게이트 96, 음량 238
    .byte $C0,$11                           ; 악기
    .byte $23,$60,$61,$BB                   ; 음 35, 길이 96틱, 게이트 97, 음량 187
    .byte $23,$60,$61,$CC                   ; 음 35, 길이 96틱, 게이트 97, 음량 204
    .byte $23,$60,$61,$CC                   ; 음 35, 길이 96틱, 게이트 97, 음량 204
    .byte $23,$60,$61,$DD                   ; 음 35, 길이 96틱, 게이트 97, 음량 221
    .byte $27,$60,$61,$DD                   ; 음 39, 길이 96틱, 게이트 97, 음량 221
    .byte $2A,$60,$61,$DD                   ; 음 42, 길이 96틱, 게이트 97, 음량 221
    .byte $2D,$60,$61,$DD                   ; 음 45, 길이 96틱, 게이트 97, 음량 221
    .byte $31,$60,$60,$EE                   ; 음 49, 길이 96틱, 게이트 96, 음량 238
    .byte $C0,$23                           ; 악기
    .byte $1D,$06,$0B,$DD                   ; 음 29, 길이 6틱, 게이트 11, 음량 221
    .byte $1E,$12,$12,$DD                   ; 음 30, 길이 18틱, 게이트 18, 음량 221
    .byte $1D,$06,$0B,$DD                   ; 음 29, 길이 6틱, 게이트 11, 음량 221
    .byte $1E,$1E,$1E,$DD                   ; 음 30, 길이 30틱, 게이트 30, 음량 221
    .byte $1E,$18,$18,$BB                   ; 음 30, 길이 24틱, 게이트 24, 음량 187
    .byte $1C,$06,$06,$DD                   ; 음 28, 길이 6틱, 게이트 6, 음량 221
    .byte $1E,$06,$06,$DD                   ; 음 30, 길이 6틱, 게이트 6, 음량 221
    .byte $21,$12,$12,$DD                   ; 음 33, 길이 18틱, 게이트 18, 음량 221
    .byte $1E,$06,$06,$DD                   ; 음 30, 길이 6틱, 게이트 6, 음량 221
    .byte $1E,$0C,$06,$BB                   ; 음 30, 길이 12틱, 게이트 6, 음량 187
    .byte $1C,$06,$06,$DD                   ; 음 28, 길이 6틱, 게이트 6, 음량 221
    .byte $2A,$06,$06,$DD                   ; 음 42, 길이 6틱, 게이트 6, 음량 221
    .byte $21,$12,$12,$DD                   ; 음 33, 길이 18틱, 게이트 18, 음량 221
    .byte $1E,$12,$06,$DD                   ; 음 30, 길이 18틱, 게이트 6, 음량 221
    .byte $1E,$0C,$06,$BB                   ; 음 30, 길이 12틱, 게이트 6, 음량 187
    .byte $1D,$06,$0B,$DD                   ; 음 29, 길이 6틱, 게이트 11, 음량 221
    .byte $1E,$12,$12,$DD                   ; 음 30, 길이 18틱, 게이트 18, 음량 221
    .byte $1D,$06,$0B,$DD                   ; 음 29, 길이 6틱, 게이트 11, 음량 221
    .byte $1E,$1E,$1E,$DD                   ; 음 30, 길이 30틱, 게이트 30, 음량 221
    .byte $1E,$18,$18,$BB                   ; 음 30, 길이 24틱, 게이트 24, 음량 187
    .byte $1C,$06,$06,$DD                   ; 음 28, 길이 6틱, 게이트 6, 음량 221
    .byte $1E,$06,$06,$DD                   ; 음 30, 길이 6틱, 게이트 6, 음량 221
    .byte $21,$12,$12,$DD                   ; 음 33, 길이 18틱, 게이트 18, 음량 221
    .byte $1E,$06,$06,$DD                   ; 음 30, 길이 6틱, 게이트 6, 음량 221
    .byte $1E,$0C,$06,$BB                   ; 음 30, 길이 12틱, 게이트 6, 음량 187
    .byte $1C,$06,$06,$DD                   ; 음 28, 길이 6틱, 게이트 6, 음량 221
    .byte $1E,$06,$06,$DD                   ; 음 30, 길이 6틱, 게이트 6, 음량 221
    .byte $21,$12,$12,$DD                   ; 음 33, 길이 18틱, 게이트 18, 음량 221
    .byte $19,$12,$06,$DD                   ; 음 25, 길이 18틱, 게이트 6, 음량 221
    .byte $19,$0C,$06,$BB                   ; 음 25, 길이 12틱, 게이트 6, 음량 187
    .byte $C0,$08                           ; 악기
    .byte $0B,$07,$07,$00                   ; 음 11, 길이 7틱, 게이트 7, 음량 0
    .byte $2F,$06,$06,$DD                   ; 음 47, 길이 6틱, 게이트 6, 음량 221
    .byte $2D,$06,$06,$DD                   ; 음 45, 길이 6틱, 게이트 6, 음량 221
    .byte $2A,$06,$06,$DD                   ; 음 42, 길이 6틱, 게이트 6, 음량 221
    .byte $2D,$06,$06,$DD                   ; 음 45, 길이 6틱, 게이트 6, 음량 221
    .byte $2D,$06,$06,$BB                   ; 음 45, 길이 6틱, 게이트 6, 음량 187
    .byte $2A,$06,$06,$DD                   ; 음 42, 길이 6틱, 게이트 6, 음량 221
    .byte $2A,$06,$06,$BB                   ; 음 42, 길이 6틱, 게이트 6, 음량 187
    .byte $28,$06,$06,$DD                   ; 음 40, 길이 6틱, 게이트 6, 음량 221
    .byte $28,$06,$06,$BB                   ; 음 40, 길이 6틱, 게이트 6, 음량 187
    .byte $2A,$06,$06,$DD                   ; 음 42, 길이 6틱, 게이트 6, 음량 221
    .byte $2A,$06,$06,$BB                   ; 음 42, 길이 6틱, 게이트 6, 음량 187
    .byte $28,$06,$06,$99                   ; 음 40, 길이 6틱, 게이트 6, 음량 153
    .byte $28,$06,$06,$77                   ; 음 40, 길이 6틱, 게이트 6, 음량 119
    .byte $2A,$06,$06,$99                   ; 음 42, 길이 6틱, 게이트 6, 음량 153
    .byte $2A,$06,$06,$77                   ; 음 42, 길이 6틱, 게이트 6, 음량 119
    .byte $0B,$06,$06,$00                   ; 음 11, 길이 6틱, 게이트 6, 음량 0
    .byte $2F,$06,$06,$DD                   ; 음 47, 길이 6틱, 게이트 6, 음량 221
    .byte $2D,$06,$06,$DD                   ; 음 45, 길이 6틱, 게이트 6, 음량 221
    .byte $2A,$06,$06,$DD                   ; 음 42, 길이 6틱, 게이트 6, 음량 221
    .byte $2D,$06,$06,$DD                   ; 음 45, 길이 6틱, 게이트 6, 음량 221
    .byte $2D,$06,$06,$BB                   ; 음 45, 길이 6틱, 게이트 6, 음량 187
    .byte $2A,$06,$06,$DD                   ; 음 42, 길이 6틱, 게이트 6, 음량 221
    .byte $2A,$06,$06,$BB                   ; 음 42, 길이 6틱, 게이트 6, 음량 187
    .byte $23,$10,$10,$BB                   ; 음 35, 길이 16틱, 게이트 16, 음량 187
    .byte $24,$10,$10,$BB                   ; 음 36, 길이 16틱, 게이트 16, 음량 187
    .byte $25,$10,$10,$BB                   ; 음 37, 길이 16틱, 게이트 16, 음량 187
    .byte $25,$06,$06,$BB                   ; 음 37, 길이 6틱, 게이트 6, 음량 187
    .byte $2F,$06,$06,$DD                   ; 음 47, 길이 6틱, 게이트 6, 음량 221
    .byte $2D,$06,$06,$DD                   ; 음 45, 길이 6틱, 게이트 6, 음량 221
    .byte $2A,$06,$06,$DD                   ; 음 42, 길이 6틱, 게이트 6, 음량 221
    .byte $2D,$06,$06,$DD                   ; 음 45, 길이 6틱, 게이트 6, 음량 221
    .byte $2D,$06,$06,$BB                   ; 음 45, 길이 6틱, 게이트 6, 음량 187
    .byte $2A,$06,$06,$DD                   ; 음 42, 길이 6틱, 게이트 6, 음량 221
    .byte $2A,$06,$06,$BB                   ; 음 42, 길이 6틱, 게이트 6, 음량 187
    .byte $28,$06,$06,$DD                   ; 음 40, 길이 6틱, 게이트 6, 음량 221
    .byte $28,$06,$06,$BB                   ; 음 40, 길이 6틱, 게이트 6, 음량 187
    .byte $2A,$06,$06,$DD                   ; 음 42, 길이 6틱, 게이트 6, 음량 221
    .byte $2A,$06,$06,$BB                   ; 음 42, 길이 6틱, 게이트 6, 음량 187
    .byte $28,$06,$06,$99                   ; 음 40, 길이 6틱, 게이트 6, 음량 153
    .byte $28,$06,$06,$77                   ; 음 40, 길이 6틱, 게이트 6, 음량 119
    .byte $2A,$06,$06,$99                   ; 음 42, 길이 6틱, 게이트 6, 음량 153
    .byte $2A,$06,$06,$77                   ; 음 42, 길이 6틱, 게이트 6, 음량 119
    .byte $0B,$06,$06,$00                   ; 음 11, 길이 6틱, 게이트 6, 음량 0
    .byte $2F,$06,$06,$DD                   ; 음 47, 길이 6틱, 게이트 6, 음량 221
    .byte $2D,$06,$06,$DD                   ; 음 45, 길이 6틱, 게이트 6, 음량 221
    .byte $2A,$06,$06,$DD                   ; 음 42, 길이 6틱, 게이트 6, 음량 221
    .byte $2D,$06,$06,$DD                   ; 음 45, 길이 6틱, 게이트 6, 음량 221
    .byte $2D,$06,$06,$BB                   ; 음 45, 길이 6틱, 게이트 6, 음량 187
    .byte $2A,$06,$06,$DD                   ; 음 42, 길이 6틱, 게이트 6, 음량 221
    .byte $2A,$06,$06,$BB                   ; 음 42, 길이 6틱, 게이트 6, 음량 187
    .byte $28,$0C,$0C,$DD                   ; 음 40, 길이 12틱, 게이트 12, 음량 221
    .byte $29,$06,$06,$DD                   ; 음 41, 길이 6틱, 게이트 6, 음량 221
    .byte $2A,$0F,$0F,$DD                   ; 음 42, 길이 15틱, 게이트 15, 음량 221
    .byte $2A,$0E,$0E,$BB                   ; 음 42, 길이 14틱, 게이트 14, 음량 187
    .byte $FE                               ; 재시작 위치로 점프
    .byte $60,$B8,$60,$FF                   ; 도달하지 않는 나머지
; 소리 번호 $0C의 스트림 3. PSG 채널 3, 한 바퀴 2304틱, 처음부터 반복. 악기 1,8,17,35.
song_12_ch3:
    .byte $C0,$03                           ; 스트림 머리: PSG 채널 
    .byte $B0,$FD                           ; 효과 없음
    .byte $FD,$FD                           ; 재시작 위치 지정
    .byte $C0,$11                           ; 악기
    .byte $2D,$60,$61,$BB                   ; 음 45, 길이 96틱, 게이트 97, 음량 187
    .byte $2D,$60,$61,$CC                   ; 음 45, 길이 96틱, 게이트 97, 음량 204
    .byte $2D,$60,$61,$CC                   ; 음 45, 길이 96틱, 게이트 97, 음량 204
    .byte $36,$60,$61,$DD                   ; 음 54, 길이 96틱, 게이트 97, 음량 221
    .byte $39,$60,$61,$DD                   ; 음 57, 길이 96틱, 게이트 97, 음량 221
    .byte $3B,$60,$61,$DD                   ; 음 59, 길이 96틱, 게이트 97, 음량 221
    .byte $3D,$60,$60,$DD                   ; 음 61, 길이 96틱, 게이트 96, 음량 221
    .byte $31,$02,$04,$EE                   ; 음 49, 길이 2틱, 게이트 4, 음량 238
    .byte $32,$02,$04,$EE                   ; 음 50, 길이 2틱, 게이트 4, 음량 238
    .byte $33,$02,$04,$EE                   ; 음 51, 길이 2틱, 게이트 4, 음량 238
    .byte $34,$02,$04,$EE                   ; 음 52, 길이 2틱, 게이트 4, 음량 238
    .byte $35,$02,$04,$EE                   ; 음 53, 길이 2틱, 게이트 4, 음량 238
    .byte $36,$02,$04,$EE                   ; 음 54, 길이 2틱, 게이트 4, 음량 238
    .byte $37,$02,$04,$EE                   ; 음 55, 길이 2틱, 게이트 4, 음량 238
    .byte $38,$02,$04,$EE                   ; 음 56, 길이 2틱, 게이트 4, 음량 238
    .byte $39,$02,$04,$EE                   ; 음 57, 길이 2틱, 게이트 4, 음량 238
    .byte $3A,$02,$04,$EE                   ; 음 58, 길이 2틱, 게이트 4, 음량 238
    .byte $3B,$18,$19,$EE                   ; 음 59, 길이 24틱, 게이트 25, 음량 238
    .byte $3A,$04,$04,$EE                   ; 음 58, 길이 4틱, 게이트 4, 음량 238
    .byte $39,$04,$04,$EE                   ; 음 57, 길이 4틱, 게이트 4, 음량 238
    .byte $38,$04,$04,$EE                   ; 음 56, 길이 4틱, 게이트 4, 음량 238
    .byte $37,$04,$04,$EE                   ; 음 55, 길이 4틱, 게이트 4, 음량 238
    .byte $36,$04,$04,$EE                   ; 음 54, 길이 4틱, 게이트 4, 음량 238
    .byte $35,$04,$04,$EE                   ; 음 53, 길이 4틱, 게이트 4, 음량 238
    .byte $34,$04,$04,$EE                   ; 음 52, 길이 4틱, 게이트 4, 음량 238
    .byte $33,$04,$04,$EE                   ; 음 51, 길이 4틱, 게이트 4, 음량 238
    .byte $32,$04,$04,$EE                   ; 음 50, 길이 4틱, 게이트 4, 음량 238
    .byte $31,$04,$04,$EE                   ; 음 49, 길이 4틱, 게이트 4, 음량 238
    .byte $30,$04,$04,$EE                   ; 음 48, 길이 4틱, 게이트 4, 음량 238
    .byte $2F,$04,$04,$EE                   ; 음 47, 길이 4틱, 게이트 4, 음량 238
    .byte $2E,$04,$04,$EE                   ; 음 46, 길이 4틱, 게이트 4, 음량 238
    .byte $C0,$01                           ; 악기
    .byte $3B,$06,$07,$EE                   ; 음 59, 길이 6틱, 게이트 7, 음량 238
    .byte $39,$30,$30,$EE                   ; 음 57, 길이 48틱, 게이트 48, 음량 238
    .byte $39,$18,$18,$CC                   ; 음 57, 길이 24틱, 게이트 24, 음량 204
    .byte $39,$06,$07,$EE                   ; 음 57, 길이 6틱, 게이트 7, 음량 238
    .byte $3A,$03,$07,$EE                   ; 음 58, 길이 3틱, 게이트 7, 음량 238
    .byte $3B,$03,$03,$EE                   ; 음 59, 길이 3틱, 게이트 3, 음량 238
    .byte $3E,$06,$06,$EE                   ; 음 62, 길이 6틱, 게이트 6, 음량 238
    .byte $40,$06,$60,$EE                   ; 음 64, 길이 6틱, 게이트 96, 음량 238
    .byte $41,$03,$60,$EE                   ; 음 65, 길이 3틱, 게이트 96, 음량 238
    .byte $42,$0F,$0F,$EE                   ; 음 66, 길이 15틱, 게이트 15, 음량 238
    .byte $40,$06,$60,$EE                   ; 음 64, 길이 6틱, 게이트 96, 음량 238
    .byte $41,$03,$60,$EE                   ; 음 65, 길이 3틱, 게이트 96, 음량 238
    .byte $42,$27,$27,$EE                   ; 음 66, 길이 39틱, 게이트 39, 음량 238
    .byte $42,$18,$18,$CC                   ; 음 66, 길이 24틱, 게이트 24, 음량 204
    .byte $42,$06,$07,$EE                   ; 음 66, 길이 6틱, 게이트 7, 음량 238
    .byte $43,$03,$07,$EE                   ; 음 67, 길이 3틱, 게이트 7, 음량 238
    .byte $44,$3F,$3F,$EE                   ; 음 68, 길이 63틱, 게이트 63, 음량 238
    .byte $44,$18,$18,$CC                   ; 음 68, 길이 24틱, 게이트 24, 음량 204
    .byte $44,$06,$07,$EE                   ; 음 68, 길이 6틱, 게이트 7, 음량 238
    .byte $43,$03,$07,$EE                   ; 음 67, 길이 3틱, 게이트 7, 음량 238
    .byte $42,$03,$03,$EE                   ; 음 66, 길이 3틱, 게이트 3, 음량 238
    .byte $40,$06,$06,$EE                   ; 음 64, 길이 6틱, 게이트 6, 음량 238
    .byte $3D,$06,$07,$EE                   ; 음 61, 길이 6틱, 게이트 7, 음량 238
    .byte $3E,$06,$07,$EE                   ; 음 62, 길이 6틱, 게이트 7, 음량 238
    .byte $3D,$06,$07,$EE                   ; 음 61, 길이 6틱, 게이트 7, 음량 238
    .byte $3B,$24,$24,$EE                   ; 음 59, 길이 36틱, 게이트 36, 음량 238
    .byte $3B,$18,$18,$CC                   ; 음 59, 길이 24틱, 게이트 24, 음량 204
    .byte $3B,$04,$04,$EE                   ; 음 59, 길이 4틱, 게이트 4, 음량 238
    .byte $39,$04,$04,$EE                   ; 음 57, 길이 4틱, 게이트 4, 음량 238
    .byte $36,$04,$04,$EE                   ; 음 54, 길이 4틱, 게이트 4, 음량 238
    .byte $3B,$04,$04,$EE                   ; 음 59, 길이 4틱, 게이트 4, 음량 238
    .byte $39,$04,$04,$EE                   ; 음 57, 길이 4틱, 게이트 4, 음량 238
    .byte $36,$04,$04,$EE                   ; 음 54, 길이 4틱, 게이트 4, 음량 238
    .byte $3B,$04,$04,$EE                   ; 음 59, 길이 4틱, 게이트 4, 음량 238
    .byte $39,$04,$04,$EE                   ; 음 57, 길이 4틱, 게이트 4, 음량 238
    .byte $36,$04,$04,$EE                   ; 음 54, 길이 4틱, 게이트 4, 음량 238
    .byte $3B,$04,$04,$EE                   ; 음 59, 길이 4틱, 게이트 4, 음량 238
    .byte $39,$04,$04,$EE                   ; 음 57, 길이 4틱, 게이트 4, 음량 238
    .byte $36,$04,$04,$EE                   ; 음 54, 길이 4틱, 게이트 4, 음량 238
    .byte $3B,$04,$04,$EE                   ; 음 59, 길이 4틱, 게이트 4, 음량 238
    .byte $39,$04,$04,$EE                   ; 음 57, 길이 4틱, 게이트 4, 음량 238
    .byte $36,$04,$04,$EE                   ; 음 54, 길이 4틱, 게이트 4, 음량 238
    .byte $3B,$04,$04,$EE                   ; 음 59, 길이 4틱, 게이트 4, 음량 238
    .byte $39,$04,$04,$EE                   ; 음 57, 길이 4틱, 게이트 4, 음량 238
    .byte $36,$04,$04,$EE                   ; 음 54, 길이 4틱, 게이트 4, 음량 238
    .byte $3B,$04,$04,$EE                   ; 음 59, 길이 4틱, 게이트 4, 음량 238
    .byte $39,$04,$04,$EE                   ; 음 57, 길이 4틱, 게이트 4, 음량 238
    .byte $36,$04,$04,$EE                   ; 음 54, 길이 4틱, 게이트 4, 음량 238
    .byte $3B,$04,$04,$EE                   ; 음 59, 길이 4틱, 게이트 4, 음량 238
    .byte $39,$04,$04,$EE                   ; 음 57, 길이 4틱, 게이트 4, 음량 238
    .byte $36,$04,$04,$EE                   ; 음 54, 길이 4틱, 게이트 4, 음량 238
    .byte $3B,$06,$07,$EE                   ; 음 59, 길이 6틱, 게이트 7, 음량 238
    .byte $3C,$03,$07,$EE                   ; 음 60, 길이 3틱, 게이트 7, 음량 238
    .byte $3D,$3F,$3F,$EE                   ; 음 61, 길이 63틱, 게이트 63, 음량 238
    .byte $3D,$18,$18,$CC                   ; 음 61, 길이 24틱, 게이트 24, 음량 204
    .byte $3D,$06,$07,$EE                   ; 음 61, 길이 6틱, 게이트 7, 음량 238
    .byte $3E,$03,$07,$EE                   ; 음 62, 길이 3틱, 게이트 7, 음량 238
    .byte $3F,$3F,$3F,$EE                   ; 음 63, 길이 63틱, 게이트 63, 음량 238
    .byte $3F,$18,$18,$CC                   ; 음 63, 길이 24틱, 게이트 24, 음량 204
    .byte $40,$06,$07,$EE                   ; 음 64, 길이 6틱, 게이트 7, 음량 238
    .byte $41,$03,$07,$EE                   ; 음 65, 길이 3틱, 게이트 7, 음량 238
    .byte $42,$3F,$3F,$EE                   ; 음 66, 길이 63틱, 게이트 63, 음량 238
    .byte $42,$18,$18,$CC                   ; 음 66, 길이 24틱, 게이트 24, 음량 204
    .byte $C0,$23                           ; 악기
    .byte $20,$06,$0B,$DD                   ; 음 32, 길이 6틱, 게이트 11, 음량 221
    .byte $21,$12,$12,$DD                   ; 음 33, 길이 18틱, 게이트 18, 음량 221
    .byte $20,$06,$0B,$DD                   ; 음 32, 길이 6틱, 게이트 11, 음량 221
    .byte $21,$1E,$1E,$DD                   ; 음 33, 길이 30틱, 게이트 30, 음량 221
    .byte $21,$18,$18,$BB                   ; 음 33, 길이 24틱, 게이트 24, 음량 187
    .byte $15,$06,$06,$DD                   ; 음 21, 길이 6틱, 게이트 6, 음량 221
    .byte $17,$06,$06,$DD                   ; 음 23, 길이 6틱, 게이트 6, 음량 221
    .byte $1A,$12,$12,$DD                   ; 음 26, 길이 18틱, 게이트 18, 음량 221
    .byte $17,$06,$06,$DD                   ; 음 23, 길이 6틱, 게이트 6, 음량 221
    .byte $17,$0C,$06,$BB                   ; 음 23, 길이 12틱, 게이트 6, 음량 187
    .byte $15,$06,$06,$DD                   ; 음 21, 길이 6틱, 게이트 6, 음량 221
    .byte $17,$06,$06,$DD                   ; 음 23, 길이 6틱, 게이트 6, 음량 221
    .byte $1A,$12,$12,$DD                   ; 음 26, 길이 18틱, 게이트 18, 음량 221
    .byte $17,$12,$06,$DD                   ; 음 23, 길이 18틱, 게이트 6, 음량 221
    .byte $17,$0C,$06,$BB                   ; 음 23, 길이 12틱, 게이트 6, 음량 187
    .byte $20,$06,$0B,$DD                   ; 음 32, 길이 6틱, 게이트 11, 음량 221
    .byte $21,$12,$12,$DD                   ; 음 33, 길이 18틱, 게이트 18, 음량 221
    .byte $20,$06,$0B,$DD                   ; 음 32, 길이 6틱, 게이트 11, 음량 221
    .byte $21,$1E,$1E,$DD                   ; 음 33, 길이 30틱, 게이트 30, 음량 221
    .byte $21,$18,$18,$BB                   ; 음 33, 길이 24틱, 게이트 24, 음량 187
    .byte $15,$06,$06,$DD                   ; 음 21, 길이 6틱, 게이트 6, 음량 221
    .byte $17,$06,$06,$DD                   ; 음 23, 길이 6틱, 게이트 6, 음량 221
    .byte $1A,$12,$12,$DD                   ; 음 26, 길이 18틱, 게이트 18, 음량 221
    .byte $17,$06,$06,$DD                   ; 음 23, 길이 6틱, 게이트 6, 음량 221
    .byte $17,$0C,$06,$BB                   ; 음 23, 길이 12틱, 게이트 6, 음량 187
    .byte $15,$06,$06,$DD                   ; 음 21, 길이 6틱, 게이트 6, 음량 221
    .byte $17,$06,$06,$DD                   ; 음 23, 길이 6틱, 게이트 6, 음량 221
    .byte $1A,$12,$12,$DD                   ; 음 26, 길이 18틱, 게이트 18, 음량 221
    .byte $12,$12,$06,$DD                   ; 음 18, 길이 18틱, 게이트 6, 음량 221
    .byte $12,$0C,$06,$BB                   ; 음 18, 길이 12틱, 게이트 6, 음량 187
    .byte $C0,$08                           ; 악기
    .byte $0B,$07,$07,$00                   ; 음 11, 길이 7틱, 게이트 7, 음량 0
    .byte $34,$06,$06,$DD                   ; 음 52, 길이 6틱, 게이트 6, 음량 221
    .byte $32,$06,$06,$DD                   ; 음 50, 길이 6틱, 게이트 6, 음량 221
    .byte $2F,$06,$06,$DD                   ; 음 47, 길이 6틱, 게이트 6, 음량 221
    .byte $32,$06,$06,$DD                   ; 음 50, 길이 6틱, 게이트 6, 음량 221
    .byte $32,$06,$06,$BB                   ; 음 50, 길이 6틱, 게이트 6, 음량 187
    .byte $2F,$06,$06,$DD                   ; 음 47, 길이 6틱, 게이트 6, 음량 221
    .byte $2F,$06,$06,$BB                   ; 음 47, 길이 6틱, 게이트 6, 음량 187
    .byte $2D,$06,$06,$DD                   ; 음 45, 길이 6틱, 게이트 6, 음량 221
    .byte $2D,$06,$06,$BB                   ; 음 45, 길이 6틱, 게이트 6, 음량 187
    .byte $2F,$06,$06,$DD                   ; 음 47, 길이 6틱, 게이트 6, 음량 221
    .byte $2F,$06,$06,$BB                   ; 음 47, 길이 6틱, 게이트 6, 음량 187
    .byte $2D,$06,$06,$99                   ; 음 45, 길이 6틱, 게이트 6, 음량 153
    .byte $2D,$06,$06,$77                   ; 음 45, 길이 6틱, 게이트 6, 음량 119
    .byte $2F,$06,$06,$99                   ; 음 47, 길이 6틱, 게이트 6, 음량 153
    .byte $2F,$06,$06,$77                   ; 음 47, 길이 6틱, 게이트 6, 음량 119
    .byte $0B,$06,$06,$00                   ; 음 11, 길이 6틱, 게이트 6, 음량 0
    .byte $34,$06,$06,$DD                   ; 음 52, 길이 6틱, 게이트 6, 음량 221
    .byte $32,$06,$06,$DD                   ; 음 50, 길이 6틱, 게이트 6, 음량 221
    .byte $2F,$06,$06,$DD                   ; 음 47, 길이 6틱, 게이트 6, 음량 221
    .byte $32,$06,$06,$DD                   ; 음 50, 길이 6틱, 게이트 6, 음량 221
    .byte $32,$06,$06,$BB                   ; 음 50, 길이 6틱, 게이트 6, 음량 187
    .byte $2F,$06,$06,$DD                   ; 음 47, 길이 6틱, 게이트 6, 음량 221
    .byte $2F,$06,$06,$BB                   ; 음 47, 길이 6틱, 게이트 6, 음량 187
    .byte $28,$10,$10,$BB                   ; 음 40, 길이 16틱, 게이트 16, 음량 187
    .byte $29,$10,$10,$BB                   ; 음 41, 길이 16틱, 게이트 16, 음량 187
    .byte $2A,$10,$10,$BB                   ; 음 42, 길이 16틱, 게이트 16, 음량 187
    .byte $2A,$06,$06,$BB                   ; 음 42, 길이 6틱, 게이트 6, 음량 187
    .byte $34,$06,$06,$DD                   ; 음 52, 길이 6틱, 게이트 6, 음량 221
    .byte $32,$06,$06,$DD                   ; 음 50, 길이 6틱, 게이트 6, 음량 221
    .byte $2F,$06,$06,$DD                   ; 음 47, 길이 6틱, 게이트 6, 음량 221
    .byte $32,$06,$06,$DD                   ; 음 50, 길이 6틱, 게이트 6, 음량 221
    .byte $32,$06,$06,$BB                   ; 음 50, 길이 6틱, 게이트 6, 음량 187
    .byte $2F,$06,$06,$DD                   ; 음 47, 길이 6틱, 게이트 6, 음량 221
    .byte $2F,$06,$06,$BB                   ; 음 47, 길이 6틱, 게이트 6, 음량 187
    .byte $2D,$06,$06,$DD                   ; 음 45, 길이 6틱, 게이트 6, 음량 221
    .byte $2D,$06,$06,$BB                   ; 음 45, 길이 6틱, 게이트 6, 음량 187
    .byte $2F,$06,$06,$DD                   ; 음 47, 길이 6틱, 게이트 6, 음량 221
    .byte $2F,$06,$06,$BB                   ; 음 47, 길이 6틱, 게이트 6, 음량 187
    .byte $2D,$06,$06,$99                   ; 음 45, 길이 6틱, 게이트 6, 음량 153
    .byte $2D,$06,$06,$77                   ; 음 45, 길이 6틱, 게이트 6, 음량 119
    .byte $2F,$06,$06,$99                   ; 음 47, 길이 6틱, 게이트 6, 음량 153
    .byte $2F,$06,$06,$00                   ; 음 47, 길이 6틱, 게이트 6, 음량 0
    .byte $0B,$06,$06,$00                   ; 음 11, 길이 6틱, 게이트 6, 음량 0
    .byte $34,$06,$06,$DD                   ; 음 52, 길이 6틱, 게이트 6, 음량 221
    .byte $32,$06,$06,$DD                   ; 음 50, 길이 6틱, 게이트 6, 음량 221
    .byte $2F,$06,$06,$DD                   ; 음 47, 길이 6틱, 게이트 6, 음량 221
    .byte $32,$06,$06,$DD                   ; 음 50, 길이 6틱, 게이트 6, 음량 221
    .byte $32,$06,$06,$BB                   ; 음 50, 길이 6틱, 게이트 6, 음량 187
    .byte $2F,$06,$06,$DD                   ; 음 47, 길이 6틱, 게이트 6, 음량 221
    .byte $2F,$06,$06,$BB                   ; 음 47, 길이 6틱, 게이트 6, 음량 187
    .byte $2D,$0C,$0C,$DD                   ; 음 45, 길이 12틱, 게이트 12, 음량 221
    .byte $2E,$06,$06,$DD                   ; 음 46, 길이 6틱, 게이트 6, 음량 221
    .byte $2F,$0F,$0F,$DD                   ; 음 47, 길이 15틱, 게이트 15, 음량 221
    .byte $2F,$0E,$0E,$BB                   ; 음 47, 길이 14틱, 게이트 14, 음량 187
    .byte $FE                               ; 재시작 위치로 점프
    .byte $04,$B8,$04,$FF                   ; 도달하지 않는 나머지
; 소리 번호 $0D의 스트림 0. PSG 채널 0, 한 바퀴 240틱, 처음 192틱 뒤부터 반복. 악기 44,45.
song_13_ch0:
    .byte $C0,$00                           ; 스트림 머리: PSG 채널 
    .byte $B0,$FD                           ; 효과 없음
    .byte $1E,$4E,$3C,$00                   ; 음 30, 길이 78틱, 게이트 60, 음량 0
    .byte $C0,$2C                           ; 악기
    .byte $28,$03,$0D,$EE                   ; 음 40, 길이 3틱, 게이트 13, 음량 238
    .byte $28,$02,$07,$CC                   ; 음 40, 길이 2틱, 게이트 7, 음량 204
    .byte $28,$01,$01,$AA                   ; 음 40, 길이 1틱, 게이트 1, 음량 170
    .byte $28,$06,$06,$00                   ; 음 40, 길이 6틱, 게이트 6, 음량 0
    .byte $28,$03,$0D,$EE                   ; 음 40, 길이 3틱, 게이트 13, 음량 238
    .byte $28,$02,$07,$CC                   ; 음 40, 길이 2틱, 게이트 7, 음량 204
    .byte $28,$01,$01,$DD                   ; 음 40, 길이 1틱, 게이트 1, 음량 221
    .byte $A0,$18                           ; 반복
    .byte $C0,$2D                           ; 악기
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$01,$01,$EE                   ; 음 20, 길이 1틱, 게이트 1, 음량 238
    .byte $14,$01,$00,$00                   ; 음 20, 길이 1틱, 게이트 0, 음량 0
    .byte $A8,$02                           ; 반복
    .byte $FD,$02                           ; 재시작 위치 지정
    .byte $C0,$2C                           ; 악기
    .byte $28,$06,$0D,$EE                   ; 음 40, 길이 6틱, 게이트 13, 음량 238
    .byte $28,$03,$07,$CC                   ; 음 40, 길이 3틱, 게이트 7, 음량 204
    .byte $28,$03,$03,$AA                   ; 음 40, 길이 3틱, 게이트 3, 음량 170
    .byte $28,$06,$0D,$EE                   ; 음 40, 길이 6틱, 게이트 13, 음량 238
    .byte $28,$03,$07,$CC                   ; 음 40, 길이 3틱, 게이트 7, 음량 204
    .byte $28,$03,$03,$AA                   ; 음 40, 길이 3틱, 게이트 3, 음량 170
    .byte $C0,$2D                           ; 악기
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$EE                   ; 음 20, 길이 2틱, 게이트 2, 음량 238
    .byte $14,$02,$02,$EE                   ; 음 20, 길이 2틱, 게이트 2, 음량 238
    .byte $14,$0C,$00,$00                   ; 음 20, 길이 12틱, 게이트 0, 음량 0
    .byte $FE                               ; 재시작 위치로 점프
    .byte $01,$B8,$01,$FF                   ; 도달하지 않는 나머지
; 소리 번호 $0D의 스트림 1. PSG 채널 1, 한 바퀴 2112틱, 처음 192틱 뒤부터 반복. 악기 12,25,41.
song_13_ch1:
    .byte $C0,$01                           ; 스트림 머리: PSG 채널 
    .byte $B0,$FD                           ; 효과 없음
    .byte $C0,$29                           ; 악기
    .byte $12,$4E,$08,$00                   ; 음 18, 길이 78틱, 게이트 8, 음량 0
    .byte $12,$0C,$0C,$EE                   ; 음 18, 길이 12틱, 게이트 12, 음량 238
    .byte $12,$06,$06,$EE                   ; 음 18, 길이 6틱, 게이트 6, 음량 238
    .byte $12,$30,$30,$EE                   ; 음 18, 길이 48틱, 게이트 48, 음량 238
    .byte $17,$18,$18,$EE                   ; 음 23, 길이 24틱, 게이트 24, 음량 238
    .byte $15,$18,$18,$EE                   ; 음 21, 길이 24틱, 게이트 24, 음량 238
    .byte $FD,$02                           ; 재시작 위치 지정
    .byte $A0,$0C                           ; 반복
    .byte $1E,$06,$06,$BB                   ; 음 30, 길이 6틱, 게이트 6, 음량 187
    .byte $1E,$06,$06,$BB                   ; 음 30, 길이 6틱, 게이트 6, 음량 187
    .byte $1E,$0C,$0C,$BB                   ; 음 30, 길이 12틱, 게이트 12, 음량 187
    .byte $1E,$0C,$0C,$BB                   ; 음 30, 길이 12틱, 게이트 12, 음량 187
    .byte $1E,$06,$06,$BB                   ; 음 30, 길이 6틱, 게이트 6, 음량 187
    .byte $1E,$06,$06,$BB                   ; 음 30, 길이 6틱, 게이트 6, 음량 187
    .byte $A8,$06                           ; 반복
    .byte $C0,$19                           ; 악기
    .byte $0B,$0C,$00,$00                   ; 음 11, 길이 12틱, 게이트 0, 음량 0
    .byte $1E,$0C,$0C,$DD                   ; 음 30, 길이 12틱, 게이트 12, 음량 221
    .byte $1D,$0C,$0C,$DD                   ; 음 29, 길이 12틱, 게이트 12, 음량 221
    .byte $1D,$0C,$0C,$BB                   ; 음 29, 길이 12틱, 게이트 12, 음량 187
    .byte $1E,$0C,$0C,$DD                   ; 음 30, 길이 12틱, 게이트 12, 음량 221
    .byte $1E,$0C,$0C,$BB                   ; 음 30, 길이 12틱, 게이트 12, 음량 187
    .byte $1D,$0C,$0C,$DD                   ; 음 29, 길이 12틱, 게이트 12, 음량 221
    .byte $1E,$0C,$0C,$DD                   ; 음 30, 길이 12틱, 게이트 12, 음량 221
    .byte $1E,$0C,$0C,$BB                   ; 음 30, 길이 12틱, 게이트 12, 음량 187
    .byte $1D,$0C,$0C,$DD                   ; 음 29, 길이 12틱, 게이트 12, 음량 221
    .byte $1E,$0C,$0C,$DD                   ; 음 30, 길이 12틱, 게이트 12, 음량 221
    .byte $1E,$0C,$0C,$BB                   ; 음 30, 길이 12틱, 게이트 12, 음량 187
    .byte $C0,$0C                           ; 악기
    .byte $14,$06,$01,$DD                   ; 음 20, 길이 6틱, 게이트 1, 음량 221
    .byte $15,$06,$01,$DD                   ; 음 21, 길이 6틱, 게이트 1, 음량 221
    .byte $14,$0C,$02,$DD                   ; 음 20, 길이 12틱, 게이트 2, 음량 221
    .byte $15,$0C,$02,$DD                   ; 음 21, 길이 12틱, 게이트 2, 음량 221
    .byte $14,$06,$01,$DD                   ; 음 20, 길이 6틱, 게이트 1, 음량 221
    .byte $15,$06,$01,$DD                   ; 음 21, 길이 6틱, 게이트 1, 음량 221
    .byte $C0,$19                           ; 악기
    .byte $0B,$0C,$00,$00                   ; 음 11, 길이 12틱, 게이트 0, 음량 0
    .byte $1E,$0C,$0C,$DD                   ; 음 30, 길이 12틱, 게이트 12, 음량 221
    .byte $1D,$0C,$0C,$DD                   ; 음 29, 길이 12틱, 게이트 12, 음량 221
    .byte $1D,$0C,$0C,$BB                   ; 음 29, 길이 12틱, 게이트 12, 음량 187
    .byte $1E,$0C,$0C,$DD                   ; 음 30, 길이 12틱, 게이트 12, 음량 221
    .byte $1E,$0C,$0C,$BB                   ; 음 30, 길이 12틱, 게이트 12, 음량 187
    .byte $1D,$0C,$0C,$DD                   ; 음 29, 길이 12틱, 게이트 12, 음량 221
    .byte $1E,$0C,$0C,$DD                   ; 음 30, 길이 12틱, 게이트 12, 음량 221
    .byte $1E,$0C,$0C,$DD                   ; 음 30, 길이 12틱, 게이트 12, 음량 221
    .byte $1D,$0C,$0C,$DD                   ; 음 29, 길이 12틱, 게이트 12, 음량 221
    .byte $1E,$0C,$0C,$DD                   ; 음 30, 길이 12틱, 게이트 12, 음량 221
    .byte $20,$0C,$0C,$DD                   ; 음 32, 길이 12틱, 게이트 12, 음량 221
    .byte $C0,$29                           ; 악기
    .byte $23,$02,$03,$CC                   ; 음 35, 길이 2틱, 게이트 3, 음량 204
    .byte $24,$01,$03,$CC                   ; 음 36, 길이 1틱, 게이트 3, 음량 204
    .byte $25,$09,$09,$CC                   ; 음 37, 길이 9틱, 게이트 9, 음량 204
    .byte $23,$06,$06,$CC                   ; 음 35, 길이 6틱, 게이트 6, 음량 204
    .byte $21,$06,$06,$CC                   ; 음 33, 길이 6틱, 게이트 6, 음량 204
    .byte $1E,$06,$06,$CC                   ; 음 30, 길이 6틱, 게이트 6, 음량 204
    .byte $1D,$06,$06,$CC                   ; 음 29, 길이 6틱, 게이트 6, 음량 204
    .byte $1C,$0C,$0C,$CC                   ; 음 28, 길이 12틱, 게이트 12, 음량 204
    .byte $A0,$0C                           ; 반복
    .byte $1E,$06,$06,$BB                   ; 음 30, 길이 6틱, 게이트 6, 음량 187
    .byte $1E,$06,$06,$BB                   ; 음 30, 길이 6틱, 게이트 6, 음량 187
    .byte $1E,$0C,$0C,$BB                   ; 음 30, 길이 12틱, 게이트 12, 음량 187
    .byte $1E,$0C,$0C,$BB                   ; 음 30, 길이 12틱, 게이트 12, 음량 187
    .byte $1E,$06,$06,$BB                   ; 음 30, 길이 6틱, 게이트 6, 음량 187
    .byte $1E,$06,$06,$BB                   ; 음 30, 길이 6틱, 게이트 6, 음량 187
    .byte $A8,$04                           ; 반복
    .byte $C0,$19                           ; 악기
    .byte $0B,$0C,$00,$00                   ; 음 11, 길이 12틱, 게이트 0, 음량 0
    .byte $1E,$0C,$0C,$DD                   ; 음 30, 길이 12틱, 게이트 12, 음량 221
    .byte $1D,$0C,$0C,$DD                   ; 음 29, 길이 12틱, 게이트 12, 음량 221
    .byte $1D,$0C,$0C,$BB                   ; 음 29, 길이 12틱, 게이트 12, 음량 187
    .byte $1E,$0C,$0C,$DD                   ; 음 30, 길이 12틱, 게이트 12, 음량 221
    .byte $1E,$0C,$0C,$BB                   ; 음 30, 길이 12틱, 게이트 12, 음량 187
    .byte $1D,$0C,$0C,$DD                   ; 음 29, 길이 12틱, 게이트 12, 음량 221
    .byte $1E,$0C,$0C,$DD                   ; 음 30, 길이 12틱, 게이트 12, 음량 221
    .byte $1E,$0C,$0C,$BB                   ; 음 30, 길이 12틱, 게이트 12, 음량 187
    .byte $1D,$0C,$0C,$DD                   ; 음 29, 길이 12틱, 게이트 12, 음량 221
    .byte $1E,$0C,$0C,$DD                   ; 음 30, 길이 12틱, 게이트 12, 음량 221
    .byte $1E,$0C,$0C,$BB                   ; 음 30, 길이 12틱, 게이트 12, 음량 187
    .byte $C0,$0C                           ; 악기
    .byte $14,$06,$01,$DD                   ; 음 20, 길이 6틱, 게이트 1, 음량 221
    .byte $15,$06,$01,$DD                   ; 음 21, 길이 6틱, 게이트 1, 음량 221
    .byte $14,$0C,$02,$DD                   ; 음 20, 길이 12틱, 게이트 2, 음량 221
    .byte $15,$0C,$02,$DD                   ; 음 21, 길이 12틱, 게이트 2, 음량 221
    .byte $14,$06,$01,$DD                   ; 음 20, 길이 6틱, 게이트 1, 음량 221
    .byte $15,$06,$01,$DD                   ; 음 21, 길이 6틱, 게이트 1, 음량 221
    .byte $C0,$19                           ; 악기
    .byte $0B,$0C,$00,$00                   ; 음 11, 길이 12틱, 게이트 0, 음량 0
    .byte $1E,$0C,$0C,$DD                   ; 음 30, 길이 12틱, 게이트 12, 음량 221
    .byte $1D,$0C,$0C,$DD                   ; 음 29, 길이 12틱, 게이트 12, 음량 221
    .byte $1D,$0C,$0C,$BB                   ; 음 29, 길이 12틱, 게이트 12, 음량 187
    .byte $1E,$0C,$0C,$DD                   ; 음 30, 길이 12틱, 게이트 12, 음량 221
    .byte $1E,$0C,$0C,$BB                   ; 음 30, 길이 12틱, 게이트 12, 음량 187
    .byte $1D,$0C,$0C,$DD                   ; 음 29, 길이 12틱, 게이트 12, 음량 221
    .byte $1E,$0C,$0C,$DD                   ; 음 30, 길이 12틱, 게이트 12, 음량 221
    .byte $1E,$0C,$0C,$DD                   ; 음 30, 길이 12틱, 게이트 12, 음량 221
    .byte $1D,$0C,$0C,$DD                   ; 음 29, 길이 12틱, 게이트 12, 음량 221
    .byte $1E,$0C,$0C,$DD                   ; 음 30, 길이 12틱, 게이트 12, 음량 221
    .byte $20,$0C,$0C,$DD                   ; 음 32, 길이 12틱, 게이트 12, 음량 221
    .byte $C0,$29                           ; 악기
    .byte $23,$02,$03,$CC                   ; 음 35, 길이 2틱, 게이트 3, 음량 204
    .byte $24,$01,$03,$CC                   ; 음 36, 길이 1틱, 게이트 3, 음량 204
    .byte $25,$09,$09,$CC                   ; 음 37, 길이 9틱, 게이트 9, 음량 204
    .byte $23,$06,$06,$CC                   ; 음 35, 길이 6틱, 게이트 6, 음량 204
    .byte $21,$06,$06,$CC                   ; 음 33, 길이 6틱, 게이트 6, 음량 204
    .byte $1E,$06,$06,$CC                   ; 음 30, 길이 6틱, 게이트 6, 음량 204
    .byte $1D,$06,$06,$CC                   ; 음 29, 길이 6틱, 게이트 6, 음량 204
    .byte $1C,$0C,$0C,$CC                   ; 음 28, 길이 12틱, 게이트 12, 음량 204
    .byte $FE                               ; 재시작 위치로 점프
    .byte $0C,$B8,$16,$FF                   ; 도달하지 않는 나머지
; 소리 번호 $0D의 스트림 2. PSG 채널 2, 한 바퀴 2112틱, 처음 192틱 뒤부터 반복. 악기 1,12.
song_13_ch2:
    .byte $C0,$02                           ; 스트림 머리: PSG 채널 
    .byte $B0,$FD                           ; 효과 없음
    .byte $C0,$01                           ; 악기
    .byte $00,$06,$06,$00                   ; 음 0, 길이 6틱, 게이트 6, 음량 0
    .byte $2D,$12,$12,$EE                   ; 음 45, 길이 18틱, 게이트 18, 음량 238
    .byte $2A,$06,$07,$EE                   ; 음 42, 길이 6틱, 게이트 7, 음량 238
    .byte $28,$06,$06,$EE                   ; 음 40, 길이 6틱, 게이트 6, 음량 238
    .byte $25,$0C,$0C,$EE                   ; 음 37, 길이 12틱, 게이트 12, 음량 238
    .byte $28,$0C,$0D,$EE                   ; 음 40, 길이 12틱, 게이트 13, 음량 238
    .byte $2A,$0C,$0C,$EE                   ; 음 42, 길이 12틱, 게이트 12, 음량 238
    .byte $2A,$06,$06,$CC                   ; 음 42, 길이 6틱, 게이트 6, 음량 204
    .byte $1E,$06,$06,$EE                   ; 음 30, 길이 6틱, 게이트 6, 음량 238
    .byte $1E,$06,$06,$CC                   ; 음 30, 길이 6틱, 게이트 6, 음량 204
    .byte $1E,$06,$06,$EE                   ; 음 30, 길이 6틱, 게이트 6, 음량 238
    .byte $1E,$06,$06,$CC                   ; 음 30, 길이 6틱, 게이트 6, 음량 204
    .byte $2D,$12,$12,$EE                   ; 음 45, 길이 18틱, 게이트 18, 음량 238
    .byte $2A,$06,$07,$EE                   ; 음 42, 길이 6틱, 게이트 7, 음량 238
    .byte $28,$06,$06,$EE                   ; 음 40, 길이 6틱, 게이트 6, 음량 238
    .byte $25,$0C,$0C,$EE                   ; 음 37, 길이 12틱, 게이트 12, 음량 238
    .byte $23,$18,$18,$EE                   ; 음 35, 길이 24틱, 게이트 24, 음량 238
    .byte $21,$18,$18,$EE                   ; 음 33, 길이 24틱, 게이트 24, 음량 238
    .byte $FD,$02                           ; 재시작 위치 지정
    .byte $A0,$03                           ; 반복
    .byte $C0,$0C                           ; 악기
    .byte $14,$06,$01,$DD                   ; 음 20, 길이 6틱, 게이트 1, 음량 221
    .byte $15,$06,$01,$DD                   ; 음 21, 길이 6틱, 게이트 1, 음량 221
    .byte $C0,$01                           ; 악기
    .byte $1C,$0C,$0C,$CC                   ; 음 28, 길이 12틱, 게이트 12, 음량 204
    .byte $1E,$0C,$0C,$CC                   ; 음 30, 길이 12틱, 게이트 12, 음량 204
    .byte $C0,$0C                           ; 악기
    .byte $14,$06,$01,$DD                   ; 음 20, 길이 6틱, 게이트 1, 음량 221
    .byte $15,$06,$01,$DD                   ; 음 21, 길이 6틱, 게이트 1, 음량 221
    .byte $C0,$01                           ; 악기
    .byte $21,$0C,$0C,$CC                   ; 음 33, 길이 12틱, 게이트 12, 음량 204
    .byte $1E,$0C,$0C,$CC                   ; 음 30, 길이 12틱, 게이트 12, 음량 204
    .byte $C0,$0C                           ; 악기
    .byte $14,$06,$01,$DD                   ; 음 20, 길이 6틱, 게이트 1, 음량 221
    .byte $15,$06,$01,$DD                   ; 음 21, 길이 6틱, 게이트 1, 음량 221
    .byte $C0,$01                           ; 악기
    .byte $1C,$0C,$0C,$CC                   ; 음 28, 길이 12틱, 게이트 12, 음량 204
    .byte $1E,$0C,$0C,$CC                   ; 음 30, 길이 12틱, 게이트 12, 음량 204
    .byte $C0,$0C                           ; 악기
    .byte $14,$06,$01,$DD                   ; 음 20, 길이 6틱, 게이트 1, 음량 221
    .byte $15,$06,$01,$DD                   ; 음 21, 길이 6틱, 게이트 1, 음량 221
    .byte $C0,$01                           ; 악기
    .byte $21,$0C,$0C,$CC                   ; 음 33, 길이 12틱, 게이트 12, 음량 204
    .byte $1E,$0C,$0C,$CC                   ; 음 30, 길이 12틱, 게이트 12, 음량 204
    .byte $C0,$0C                           ; 악기
    .byte $14,$06,$01,$DD                   ; 음 20, 길이 6틱, 게이트 1, 음량 221
    .byte $15,$06,$01,$DD                   ; 음 21, 길이 6틱, 게이트 1, 음량 221
    .byte $14,$0C,$02,$DD                   ; 음 20, 길이 12틱, 게이트 2, 음량 221
    .byte $15,$0C,$02,$DD                   ; 음 21, 길이 12틱, 게이트 2, 음량 221
    .byte $14,$06,$01,$DD                   ; 음 20, 길이 6틱, 게이트 1, 음량 221
    .byte $15,$06,$01,$DD                   ; 음 21, 길이 6틱, 게이트 1, 음량 221
    .byte $A8,$30                           ; 반복
    .byte $C0,$01                           ; 악기
    .byte $0B,$0C,$00,$00                   ; 음 11, 길이 12틱, 게이트 0, 음량 0
    .byte $23,$0C,$0C,$DD                   ; 음 35, 길이 12틱, 게이트 12, 음량 221
    .byte $22,$0C,$0C,$DD                   ; 음 34, 길이 12틱, 게이트 12, 음량 221
    .byte $22,$0C,$0C,$BB                   ; 음 34, 길이 12틱, 게이트 12, 음량 187
    .byte $23,$0C,$0C,$DD                   ; 음 35, 길이 12틱, 게이트 12, 음량 221
    .byte $23,$0C,$0C,$BB                   ; 음 35, 길이 12틱, 게이트 12, 음량 187
    .byte $22,$0C,$0C,$DD                   ; 음 34, 길이 12틱, 게이트 12, 음량 221
    .byte $23,$0C,$0C,$DD                   ; 음 35, 길이 12틱, 게이트 12, 음량 221
    .byte $23,$0C,$0C,$BB                   ; 음 35, 길이 12틱, 게이트 12, 음량 187
    .byte $22,$0C,$0C,$DD                   ; 음 34, 길이 12틱, 게이트 12, 음량 221
    .byte $23,$0C,$0C,$DD                   ; 음 35, 길이 12틱, 게이트 12, 음량 221
    .byte $23,$0C,$0C,$BB                   ; 음 35, 길이 12틱, 게이트 12, 음량 187
    .byte $23,$0C,$0C,$99                   ; 음 35, 길이 12틱, 게이트 12, 음량 153
    .byte $23,$24,$0C,$77                   ; 음 35, 길이 36틱, 게이트 12, 음량 119
    .byte $0B,$0C,$00,$00                   ; 음 11, 길이 12틱, 게이트 0, 음량 0
    .byte $23,$0C,$0C,$DD                   ; 음 35, 길이 12틱, 게이트 12, 음량 221
    .byte $22,$0C,$0C,$DD                   ; 음 34, 길이 12틱, 게이트 12, 음량 221
    .byte $22,$0C,$0C,$BB                   ; 음 34, 길이 12틱, 게이트 12, 음량 187
    .byte $23,$0C,$0C,$DD                   ; 음 35, 길이 12틱, 게이트 12, 음량 221
    .byte $23,$0C,$0C,$BB                   ; 음 35, 길이 12틱, 게이트 12, 음량 187
    .byte $22,$0C,$0C,$DD                   ; 음 34, 길이 12틱, 게이트 12, 음량 221
    .byte $23,$0C,$0C,$DD                   ; 음 35, 길이 12틱, 게이트 12, 음량 221
    .byte $23,$0C,$0C,$DD                   ; 음 35, 길이 12틱, 게이트 12, 음량 221
    .byte $22,$0C,$0C,$DD                   ; 음 34, 길이 12틱, 게이트 12, 음량 221
    .byte $23,$0C,$0C,$DD                   ; 음 35, 길이 12틱, 게이트 12, 음량 221
    .byte $25,$0C,$0C,$DD                   ; 음 37, 길이 12틱, 게이트 12, 음량 221
    .byte $25,$0C,$0C,$BB                   ; 음 37, 길이 12틱, 게이트 12, 음량 187
    .byte $25,$0C,$0C,$99                   ; 음 37, 길이 12틱, 게이트 12, 음량 153
    .byte $25,$18,$0C,$77                   ; 음 37, 길이 24틱, 게이트 12, 음량 119
    .byte $A0,$03                           ; 반복
    .byte $C0,$0C                           ; 악기
    .byte $14,$06,$01,$DD                   ; 음 20, 길이 6틱, 게이트 1, 음량 221
    .byte $15,$06,$01,$DD                   ; 음 21, 길이 6틱, 게이트 1, 음량 221
    .byte $C0,$01                           ; 악기
    .byte $1C,$0C,$0C,$CC                   ; 음 28, 길이 12틱, 게이트 12, 음량 204
    .byte $1E,$0C,$0C,$CC                   ; 음 30, 길이 12틱, 게이트 12, 음량 204
    .byte $C0,$0C                           ; 악기
    .byte $14,$06,$01,$DD                   ; 음 20, 길이 6틱, 게이트 1, 음량 221
    .byte $15,$06,$01,$DD                   ; 음 21, 길이 6틱, 게이트 1, 음량 221
    .byte $C0,$01                           ; 악기
    .byte $21,$0C,$0C,$CC                   ; 음 33, 길이 12틱, 게이트 12, 음량 204
    .byte $1E,$0C,$0C,$CC                   ; 음 30, 길이 12틱, 게이트 12, 음량 204
    .byte $C0,$0C                           ; 악기
    .byte $14,$06,$01,$DD                   ; 음 20, 길이 6틱, 게이트 1, 음량 221
    .byte $15,$06,$01,$DD                   ; 음 21, 길이 6틱, 게이트 1, 음량 221
    .byte $C0,$01                           ; 악기
    .byte $1C,$0C,$0C,$CC                   ; 음 28, 길이 12틱, 게이트 12, 음량 204
    .byte $1E,$0C,$0C,$CC                   ; 음 30, 길이 12틱, 게이트 12, 음량 204
    .byte $C0,$0C                           ; 악기
    .byte $14,$06,$01,$DD                   ; 음 20, 길이 6틱, 게이트 1, 음량 221
    .byte $15,$06,$01,$DD                   ; 음 21, 길이 6틱, 게이트 1, 음량 221
    .byte $C0,$01                           ; 악기
    .byte $21,$0C,$0C,$CC                   ; 음 33, 길이 12틱, 게이트 12, 음량 204
    .byte $1E,$0C,$0C,$CC                   ; 음 30, 길이 12틱, 게이트 12, 음량 204
    .byte $C0,$0C                           ; 악기
    .byte $14,$06,$01,$DD                   ; 음 20, 길이 6틱, 게이트 1, 음량 221
    .byte $15,$06,$01,$DD                   ; 음 21, 길이 6틱, 게이트 1, 음량 221
    .byte $14,$0C,$02,$DD                   ; 음 20, 길이 12틱, 게이트 2, 음량 221
    .byte $15,$0C,$02,$DD                   ; 음 21, 길이 12틱, 게이트 2, 음량 221
    .byte $14,$06,$01,$DD                   ; 음 20, 길이 6틱, 게이트 1, 음량 221
    .byte $15,$06,$01,$DD                   ; 음 21, 길이 6틱, 게이트 1, 음량 221
    .byte $A8,$02                           ; 반복
    .byte $C0,$01                           ; 악기
    .byte $0B,$0C,$00,$00                   ; 음 11, 길이 12틱, 게이트 0, 음량 0
    .byte $23,$0C,$0C,$DD                   ; 음 35, 길이 12틱, 게이트 12, 음량 221
    .byte $22,$0C,$0C,$DD                   ; 음 34, 길이 12틱, 게이트 12, 음량 221
    .byte $22,$0C,$0C,$BB                   ; 음 34, 길이 12틱, 게이트 12, 음량 187
    .byte $23,$0C,$0C,$DD                   ; 음 35, 길이 12틱, 게이트 12, 음량 221
    .byte $23,$0C,$0C,$BB                   ; 음 35, 길이 12틱, 게이트 12, 음량 187
    .byte $22,$0C,$0C,$DD                   ; 음 34, 길이 12틱, 게이트 12, 음량 221
    .byte $23,$0C,$0C,$DD                   ; 음 35, 길이 12틱, 게이트 12, 음량 221
    .byte $23,$0C,$0C,$BB                   ; 음 35, 길이 12틱, 게이트 12, 음량 187
    .byte $22,$0C,$0C,$DD                   ; 음 34, 길이 12틱, 게이트 12, 음량 221
    .byte $23,$0C,$0C,$DD                   ; 음 35, 길이 12틱, 게이트 12, 음량 221
    .byte $23,$0C,$0C,$BB                   ; 음 35, 길이 12틱, 게이트 12, 음량 187
    .byte $23,$0C,$0C,$99                   ; 음 35, 길이 12틱, 게이트 12, 음량 153
    .byte $23,$24,$0C,$77                   ; 음 35, 길이 36틱, 게이트 12, 음량 119
    .byte $0B,$0C,$00,$00                   ; 음 11, 길이 12틱, 게이트 0, 음량 0
    .byte $23,$0C,$0C,$DD                   ; 음 35, 길이 12틱, 게이트 12, 음량 221
    .byte $22,$0C,$0C,$DD                   ; 음 34, 길이 12틱, 게이트 12, 음량 221
    .byte $22,$0C,$0C,$BB                   ; 음 34, 길이 12틱, 게이트 12, 음량 187
    .byte $23,$0C,$0C,$DD                   ; 음 35, 길이 12틱, 게이트 12, 음량 221
    .byte $23,$0C,$0C,$BB                   ; 음 35, 길이 12틱, 게이트 12, 음량 187
    .byte $22,$0C,$0C,$DD                   ; 음 34, 길이 12틱, 게이트 12, 음량 221
    .byte $23,$0C,$0C,$DD                   ; 음 35, 길이 12틱, 게이트 12, 음량 221
    .byte $23,$0C,$0C,$DD                   ; 음 35, 길이 12틱, 게이트 12, 음량 221
    .byte $22,$0C,$0C,$DD                   ; 음 34, 길이 12틱, 게이트 12, 음량 221
    .byte $23,$0C,$0C,$DD                   ; 음 35, 길이 12틱, 게이트 12, 음량 221
    .byte $25,$0C,$0C,$DD                   ; 음 37, 길이 12틱, 게이트 12, 음량 221
    .byte $25,$0C,$0C,$BB                   ; 음 37, 길이 12틱, 게이트 12, 음량 187
    .byte $25,$0C,$0C,$99                   ; 음 37, 길이 12틱, 게이트 12, 음량 153
    .byte $25,$18,$0C,$77                   ; 음 37, 길이 24틱, 게이트 12, 음량 119
    .byte $FE                               ; 재시작 위치로 점프
    .byte $16,$B8,$16,$FF                   ; 도달하지 않는 나머지
; 소리 번호 $0D의 스트림 3. PSG 채널 3, 한 바퀴 2112틱, 처음 192틱 뒤부터 반복. 악기 17,34.
song_13_ch3:
    .byte $C0,$03                           ; 스트림 머리: PSG 채널 
    .byte $B0,$FD                           ; 효과 없음
    .byte $C0,$22                           ; 악기
    .byte $12,$90,$90,$FF                   ; 음 18, 길이 144틱, 게이트 144, 음량 255
    .byte $17,$18,$18,$FF                   ; 음 23, 길이 24틱, 게이트 24, 음량 255
    .byte $15,$18,$18,$FF                   ; 음 21, 길이 24틱, 게이트 24, 음량 255
    .byte $FD,$02                           ; 재시작 위치 지정
    .byte $0B,$C0,$00,$00                   ; 음 11, 길이 192틱, 게이트 0, 음량 0
    .byte $C0,$11                           ; 악기
    .byte $0B,$0C,$00,$00                   ; 음 11, 길이 12틱, 게이트 0, 음량 0
    .byte $36,$0C,$0C,$EE                   ; 음 54, 길이 12틱, 게이트 12, 음량 238
    .byte $39,$0C,$0C,$EE                   ; 음 57, 길이 12틱, 게이트 12, 음량 238
    .byte $39,$0C,$0C,$CC                   ; 음 57, 길이 12틱, 게이트 12, 음량 204
    .byte $3B,$02,$03,$EE                   ; 음 59, 길이 2틱, 게이트 3, 음량 238
    .byte $3C,$01,$03,$EE                   ; 음 60, 길이 1틱, 게이트 3, 음량 238
    .byte $3D,$09,$09,$EE                   ; 음 61, 길이 9틱, 게이트 9, 음량 238
    .byte $3B,$0C,$0C,$EE                   ; 음 59, 길이 12틱, 게이트 12, 음량 238
    .byte $3B,$0C,$0C,$CC                   ; 음 59, 길이 12틱, 게이트 12, 음량 204
    .byte $36,$0C,$0C,$EE                   ; 음 54, 길이 12틱, 게이트 12, 음량 238
    .byte $39,$0C,$0C,$EE                   ; 음 57, 길이 12틱, 게이트 12, 음량 238
    .byte $3B,$0C,$0C,$EE                   ; 음 59, 길이 12틱, 게이트 12, 음량 238
    .byte $3B,$02,$03,$EE                   ; 음 59, 길이 2틱, 게이트 3, 음량 238
    .byte $3C,$01,$03,$EE                   ; 음 60, 길이 1틱, 게이트 3, 음량 238
    .byte $3D,$09,$09,$EE                   ; 음 61, 길이 9틱, 게이트 9, 음량 238
    .byte $3B,$18,$18,$EE                   ; 음 59, 길이 24틱, 게이트 24, 음량 238
    .byte $3D,$12,$0C,$CC                   ; 음 61, 길이 18틱, 게이트 12, 음량 204
    .byte $1E,$12,$06,$00                   ; 음 30, 길이 18틱, 게이트 6, 음량 0
    .byte $0B,$0C,$00,$00                   ; 음 11, 길이 12틱, 게이트 0, 음량 0
    .byte $36,$0C,$0C,$EE                   ; 음 54, 길이 12틱, 게이트 12, 음량 238
    .byte $39,$0C,$0C,$EE                   ; 음 57, 길이 12틱, 게이트 12, 음량 238
    .byte $39,$0C,$0C,$CC                   ; 음 57, 길이 12틱, 게이트 12, 음량 204
    .byte $40,$02,$03,$EE                   ; 음 64, 길이 2틱, 게이트 3, 음량 238
    .byte $41,$01,$03,$EE                   ; 음 65, 길이 1틱, 게이트 3, 음량 238
    .byte $42,$09,$09,$EE                   ; 음 66, 길이 9틱, 게이트 9, 음량 238
    .byte $40,$0C,$0C,$EE                   ; 음 64, 길이 12틱, 게이트 12, 음량 238
    .byte $40,$0C,$0C,$CC                   ; 음 64, 길이 12틱, 게이트 12, 음량 204
    .byte $39,$0C,$0C,$EE                   ; 음 57, 길이 12틱, 게이트 12, 음량 238
    .byte $3B,$02,$03,$EE                   ; 음 59, 길이 2틱, 게이트 3, 음량 238
    .byte $3C,$01,$03,$EE                   ; 음 60, 길이 1틱, 게이트 3, 음량 238
    .byte $3D,$09,$0A,$EE                   ; 음 61, 길이 9틱, 게이트 10, 음량 238
    .byte $3B,$06,$07,$EE                   ; 음 59, 길이 6틱, 게이트 7, 음량 238
    .byte $39,$06,$06,$EE                   ; 음 57, 길이 6틱, 게이트 6, 음량 238
    .byte $3B,$0C,$0C,$EE                   ; 음 59, 길이 12틱, 게이트 12, 음량 238
    .byte $3B,$02,$03,$EE                   ; 음 59, 길이 2틱, 게이트 3, 음량 238
    .byte $3C,$01,$03,$EE                   ; 음 60, 길이 1틱, 게이트 3, 음량 238
    .byte $3D,$09,$0A,$EE                   ; 음 61, 길이 9틱, 게이트 10, 음량 238
    .byte $3D,$18,$18,$EE                   ; 음 61, 길이 24틱, 게이트 24, 음량 238
    .byte $3D,$0C,$0C,$CC                   ; 음 61, 길이 12틱, 게이트 12, 음량 204
    .byte $3D,$0C,$0C,$BB                   ; 음 61, 길이 12틱, 게이트 12, 음량 187
    .byte $0B,$0C,$00,$00                   ; 음 11, 길이 12틱, 게이트 0, 음량 0
    .byte $39,$0C,$0C,$EE                   ; 음 57, 길이 12틱, 게이트 12, 음량 238
    .byte $38,$0C,$0C,$EE                   ; 음 56, 길이 12틱, 게이트 12, 음량 238
    .byte $38,$0C,$0C,$CC                   ; 음 56, 길이 12틱, 게이트 12, 음량 204
    .byte $39,$0C,$0C,$EE                   ; 음 57, 길이 12틱, 게이트 12, 음량 238
    .byte $39,$0C,$0C,$CC                   ; 음 57, 길이 12틱, 게이트 12, 음량 204
    .byte $38,$0C,$0C,$EE                   ; 음 56, 길이 12틱, 게이트 12, 음량 238
    .byte $39,$0C,$0C,$EE                   ; 음 57, 길이 12틱, 게이트 12, 음량 238
    .byte $39,$0C,$0C,$CC                   ; 음 57, 길이 12틱, 게이트 12, 음량 204
    .byte $38,$0C,$0C,$EE                   ; 음 56, 길이 12틱, 게이트 12, 음량 238
    .byte $39,$0C,$0C,$EE                   ; 음 57, 길이 12틱, 게이트 12, 음량 238
    .byte $39,$0C,$0C,$CC                   ; 음 57, 길이 12틱, 게이트 12, 음량 204
    .byte $39,$0C,$0C,$BB                   ; 음 57, 길이 12틱, 게이트 12, 음량 187
    .byte $39,$24,$0C,$77                   ; 음 57, 길이 36틱, 게이트 12, 음량 119
    .byte $0B,$0C,$00,$00                   ; 음 11, 길이 12틱, 게이트 0, 음량 0
    .byte $39,$0C,$0C,$EE                   ; 음 57, 길이 12틱, 게이트 12, 음량 238
    .byte $38,$0C,$0C,$EE                   ; 음 56, 길이 12틱, 게이트 12, 음량 238
    .byte $39,$0C,$0C,$CC                   ; 음 57, 길이 12틱, 게이트 12, 음량 204
    .byte $39,$0C,$0C,$EE                   ; 음 57, 길이 12틱, 게이트 12, 음량 238
    .byte $39,$0C,$0C,$CC                   ; 음 57, 길이 12틱, 게이트 12, 음량 204
    .byte $38,$0C,$0C,$EE                   ; 음 56, 길이 12틱, 게이트 12, 음량 238
    .byte $39,$0C,$0C,$EE                   ; 음 57, 길이 12틱, 게이트 12, 음량 238
    .byte $39,$0C,$0C,$EE                   ; 음 57, 길이 12틱, 게이트 12, 음량 238
    .byte $38,$0C,$0C,$EE                   ; 음 56, 길이 12틱, 게이트 12, 음량 238
    .byte $39,$0C,$0C,$EE                   ; 음 57, 길이 12틱, 게이트 12, 음량 238
    .byte $3B,$0C,$0C,$EE                   ; 음 59, 길이 12틱, 게이트 12, 음량 238
    .byte $3B,$0C,$0C,$CC                   ; 음 59, 길이 12틱, 게이트 12, 음량 204
    .byte $3B,$0C,$0C,$BB                   ; 음 59, 길이 12틱, 게이트 12, 음량 187
    .byte $3B,$18,$0C,$77                   ; 음 59, 길이 24틱, 게이트 12, 음량 119
    .byte $0B,$0C,$00,$00                   ; 음 11, 길이 12틱, 게이트 0, 음량 0
    .byte $28,$0C,$0C,$DD                   ; 음 40, 길이 12틱, 게이트 12, 음량 221
    .byte $2A,$0C,$0C,$DD                   ; 음 42, 길이 12틱, 게이트 12, 음량 221
    .byte $2A,$0C,$0C,$BB                   ; 음 42, 길이 12틱, 게이트 12, 음량 187
    .byte $2D,$0C,$0C,$DD                   ; 음 45, 길이 12틱, 게이트 12, 음량 221
    .byte $2A,$0C,$0C,$DD                   ; 음 42, 길이 12틱, 게이트 12, 음량 221
    .byte $2A,$0C,$0C,$BB                   ; 음 42, 길이 12틱, 게이트 12, 음량 187
    .byte $28,$0C,$0C,$DD                   ; 음 40, 길이 12틱, 게이트 12, 음량 221
    .byte $2A,$0C,$0C,$DD                   ; 음 42, 길이 12틱, 게이트 12, 음량 221
    .byte $2A,$0C,$0C,$BB                   ; 음 42, 길이 12틱, 게이트 12, 음량 187
    .byte $2D,$0C,$0C,$DD                   ; 음 45, 길이 12틱, 게이트 12, 음량 221
    .byte $1E,$0C,$0D,$EE                   ; 음 30, 길이 12틱, 게이트 13, 음량 238
    .byte $1F,$02,$04,$EE                   ; 음 31, 길이 2틱, 게이트 4, 음량 238
    .byte $20,$02,$04,$EE                   ; 음 32, 길이 2틱, 게이트 4, 음량 238
    .byte $21,$2C,$2E,$EE                   ; 음 33, 길이 44틱, 게이트 46, 음량 238
    .byte $21,$02,$03,$EE                   ; 음 33, 길이 2틱, 게이트 3, 음량 238
    .byte $20,$02,$03,$EE                   ; 음 32, 길이 2틱, 게이트 3, 음량 238
    .byte $1F,$02,$03,$EE                   ; 음 31, 길이 2틱, 게이트 3, 음량 238
    .byte $1E,$5A,$58,$EE                   ; 음 30, 길이 90틱, 게이트 88, 음량 238
    .byte $1C,$06,$07,$EE                   ; 음 28, 길이 6틱, 게이트 7, 음량 238
    .byte $1E,$06,$06,$EE                   ; 음 30, 길이 6틱, 게이트 6, 음량 238
    .byte $21,$05,$06,$EE                   ; 음 33, 길이 5틱, 게이트 6, 음량 238
    .byte $23,$05,$06,$EE                   ; 음 35, 길이 5틱, 게이트 6, 음량 238
    .byte $21,$05,$06,$EE                   ; 음 33, 길이 5틱, 게이트 6, 음량 238
    .byte $1E,$05,$05,$EE                   ; 음 30, 길이 5틱, 게이트 5, 음량 238
    .byte $A0,$04                           ; 반복
    .byte $21,$04,$06,$EE                   ; 음 33, 길이 4틱, 게이트 6, 음량 238
    .byte $23,$04,$06,$EE                   ; 음 35, 길이 4틱, 게이트 6, 음량 238
    .byte $21,$04,$06,$EE                   ; 음 33, 길이 4틱, 게이트 6, 음량 238
    .byte $1E,$04,$04,$EE                   ; 음 30, 길이 4틱, 게이트 4, 음량 238
    .byte $A8,$04                           ; 반복
    .byte $A0,$06                           ; 반복
    .byte $21,$04,$06,$EE                   ; 음 33, 길이 4틱, 게이트 6, 음량 238
    .byte $23,$04,$06,$EE                   ; 음 35, 길이 4틱, 게이트 6, 음량 238
    .byte $21,$04,$06,$EE                   ; 음 33, 길이 4틱, 게이트 6, 음량 238
    .byte $1E,$04,$04,$EE                   ; 음 30, 길이 4틱, 게이트 4, 음량 238
    .byte $A8,$04                           ; 반복
    .byte $1C,$06,$07,$EE                   ; 음 28, 길이 6틱, 게이트 7, 음량 238
    .byte $1E,$06,$06,$EE                   ; 음 30, 길이 6틱, 게이트 6, 음량 238
    .byte $21,$06,$06,$EE                   ; 음 33, 길이 6틱, 게이트 6, 음량 238
    .byte $23,$06,$06,$EE                   ; 음 35, 길이 6틱, 게이트 6, 음량 238
    .byte $25,$06,$06,$EE                   ; 음 37, 길이 6틱, 게이트 6, 음량 238
    .byte $28,$06,$06,$EE                   ; 음 40, 길이 6틱, 게이트 6, 음량 238
    .byte $2A,$06,$06,$EE                   ; 음 42, 길이 6틱, 게이트 6, 음량 238
    .byte $2D,$06,$06,$EE                   ; 음 45, 길이 6틱, 게이트 6, 음량 238
    .byte $2F,$02,$03,$EE                   ; 음 47, 길이 2틱, 게이트 3, 음량 238
    .byte $30,$01,$03,$EE                   ; 음 48, 길이 1틱, 게이트 3, 음량 238
    .byte $31,$18,$18,$EE                   ; 음 49, 길이 24틱, 게이트 24, 음량 238
    .byte $31,$15,$15,$CC                   ; 음 49, 길이 21틱, 게이트 21, 음량 204
    .byte $31,$0C,$0C,$AA                   ; 음 49, 길이 12틱, 게이트 12, 음량 170
    .byte $39,$0C,$0C,$EE                   ; 음 57, 길이 12틱, 게이트 12, 음량 238
    .byte $38,$0C,$0C,$EE                   ; 음 56, 길이 12틱, 게이트 12, 음량 238
    .byte $38,$0C,$0C,$CC                   ; 음 56, 길이 12틱, 게이트 12, 음량 204
    .byte $39,$0C,$0C,$EE                   ; 음 57, 길이 12틱, 게이트 12, 음량 238
    .byte $39,$0C,$0C,$CC                   ; 음 57, 길이 12틱, 게이트 12, 음량 204
    .byte $38,$0C,$0C,$EE                   ; 음 56, 길이 12틱, 게이트 12, 음량 238
    .byte $39,$0C,$0C,$EE                   ; 음 57, 길이 12틱, 게이트 12, 음량 238
    .byte $39,$0C,$0C,$CC                   ; 음 57, 길이 12틱, 게이트 12, 음량 204
    .byte $38,$0C,$0C,$EE                   ; 음 56, 길이 12틱, 게이트 12, 음량 238
    .byte $39,$0C,$0C,$EE                   ; 음 57, 길이 12틱, 게이트 12, 음량 238
    .byte $39,$0C,$0C,$CC                   ; 음 57, 길이 12틱, 게이트 12, 음량 204
    .byte $39,$0C,$0C,$BB                   ; 음 57, 길이 12틱, 게이트 12, 음량 187
    .byte $39,$24,$0C,$77                   ; 음 57, 길이 36틱, 게이트 12, 음량 119
    .byte $0B,$0C,$00,$00                   ; 음 11, 길이 12틱, 게이트 0, 음량 0
    .byte $39,$0C,$0C,$EE                   ; 음 57, 길이 12틱, 게이트 12, 음량 238
    .byte $38,$0C,$0C,$EE                   ; 음 56, 길이 12틱, 게이트 12, 음량 238
    .byte $39,$0C,$0C,$CC                   ; 음 57, 길이 12틱, 게이트 12, 음량 204
    .byte $39,$0C,$0C,$EE                   ; 음 57, 길이 12틱, 게이트 12, 음량 238
    .byte $39,$0C,$0C,$CC                   ; 음 57, 길이 12틱, 게이트 12, 음량 204
    .byte $38,$0C,$0C,$EE                   ; 음 56, 길이 12틱, 게이트 12, 음량 238
    .byte $39,$0C,$0C,$EE                   ; 음 57, 길이 12틱, 게이트 12, 음량 238
    .byte $39,$0C,$0C,$EE                   ; 음 57, 길이 12틱, 게이트 12, 음량 238
    .byte $38,$0C,$0C,$EE                   ; 음 56, 길이 12틱, 게이트 12, 음량 238
    .byte $39,$0C,$0C,$EE                   ; 음 57, 길이 12틱, 게이트 12, 음량 238
    .byte $3B,$0C,$0C,$EE                   ; 음 59, 길이 12틱, 게이트 12, 음량 238
    .byte $3B,$0C,$0C,$CC                   ; 음 59, 길이 12틱, 게이트 12, 음량 204
    .byte $3B,$0C,$0C,$BB                   ; 음 59, 길이 12틱, 게이트 12, 음량 187
    .byte $3B,$18,$0C,$77                   ; 음 59, 길이 24틱, 게이트 12, 음량 119
    .byte $FE                               ; 재시작 위치로 점프
    .byte $16,$B8,$16,$FF                   ; 도달하지 않는 나머지
; 소리 번호 $0E의 스트림 0. PSG 채널 0, 한 바퀴 1920틱, 처음 96틱 뒤부터 반복. 악기 8,12,17.
song_14_ch0:
    .byte $C0,$00                           ; 스트림 머리: PSG 채널 
    .byte $B0,$FD                           ; 효과 없음
    .byte $C0,$11                           ; 악기
    .byte $4E,$06,$07,$77                   ; 음 78, 길이 6틱, 게이트 7, 음량 119
    .byte $4E,$06,$07,$88                   ; 음 78, 길이 6틱, 게이트 7, 음량 136
    .byte $4E,$06,$07,$99                   ; 음 78, 길이 6틱, 게이트 7, 음량 153
    .byte $4E,$06,$07,$AA                   ; 음 78, 길이 6틱, 게이트 7, 음량 170
    .byte $4E,$06,$07,$BB                   ; 음 78, 길이 6틱, 게이트 7, 음량 187
    .byte $4E,$06,$07,$CC                   ; 음 78, 길이 6틱, 게이트 7, 음량 204
    .byte $4E,$06,$07,$DD                   ; 음 78, 길이 6틱, 게이트 7, 음량 221
    .byte $4E,$06,$07,$DD                   ; 음 78, 길이 6틱, 게이트 7, 음량 221
    .byte $4E,$06,$07,$EE                   ; 음 78, 길이 6틱, 게이트 7, 음량 238
    .byte $4E,$06,$07,$EE                   ; 음 78, 길이 6틱, 게이트 7, 음량 238
    .byte $4E,$06,$07,$EE                   ; 음 78, 길이 6틱, 게이트 7, 음량 238
    .byte $4E,$06,$07,$EE                   ; 음 78, 길이 6틱, 게이트 7, 음량 238
    .byte $4E,$06,$07,$FF                   ; 음 78, 길이 6틱, 게이트 7, 음량 255
    .byte $4E,$06,$07,$FF                   ; 음 78, 길이 6틱, 게이트 7, 음량 255
    .byte $4E,$06,$07,$FF                   ; 음 78, 길이 6틱, 게이트 7, 음량 255
    .byte $4E,$06,$07,$FF                   ; 음 78, 길이 6틱, 게이트 7, 음량 255
    .byte $FD,$01                           ; 재시작 위치 지정
    .byte $C0,$08                           ; 악기
    .byte $4E,$18,$18,$EE                   ; 음 78, 길이 24틱, 게이트 24, 음량 238
    .byte $4E,$0C,$0C,$CC                   ; 음 78, 길이 12틱, 게이트 12, 음량 204
    .byte $C0,$0C                           ; 악기
    .byte $17,$06,$05,$CC                   ; 음 23, 길이 6틱, 게이트 5, 음량 204
    .byte $17,$06,$05,$CC                   ; 음 23, 길이 6틱, 게이트 5, 음량 204
    .byte $A0,$02                           ; 반복
    .byte $17,$0C,$05,$CC                   ; 음 23, 길이 12틱, 게이트 5, 음량 204
    .byte $17,$06,$05,$CC                   ; 음 23, 길이 6틱, 게이트 5, 음량 204
    .byte $17,$06,$05,$CC                   ; 음 23, 길이 6틱, 게이트 5, 음량 204
    .byte $A8,$06                           ; 반복
    .byte $A0,$04                           ; 반복
    .byte $19,$0C,$05,$CC                   ; 음 25, 길이 12틱, 게이트 5, 음량 204
    .byte $19,$06,$05,$CC                   ; 음 25, 길이 6틱, 게이트 5, 음량 204
    .byte $19,$06,$05,$CC                   ; 음 25, 길이 6틱, 게이트 5, 음량 204
    .byte $A8,$06                           ; 반복
    .byte $A0,$03                           ; 반복
    .byte $1B,$0C,$05,$CC                   ; 음 27, 길이 12틱, 게이트 5, 음량 204
    .byte $1B,$06,$05,$CC                   ; 음 27, 길이 6틱, 게이트 5, 음량 204
    .byte $19,$06,$05,$CC                   ; 음 25, 길이 6틱, 게이트 5, 음량 204
    .byte $A8,$06                           ; 반복
    .byte $1B,$06,$05,$CC                   ; 음 27, 길이 6틱, 게이트 5, 음량 204
    .byte $1E,$06,$05,$CC                   ; 음 30, 길이 6틱, 게이트 5, 음량 204
    .byte $1B,$06,$05,$CC                   ; 음 27, 길이 6틱, 게이트 5, 음량 204
    .byte $19,$06,$05,$CC                   ; 음 25, 길이 6틱, 게이트 5, 음량 204
    .byte $A0,$04                           ; 반복
    .byte $17,$0C,$05,$CC                   ; 음 23, 길이 12틱, 게이트 5, 음량 204
    .byte $17,$06,$05,$CC                   ; 음 23, 길이 6틱, 게이트 5, 음량 204
    .byte $17,$06,$05,$CC                   ; 음 23, 길이 6틱, 게이트 5, 음량 204
    .byte $A8,$06                           ; 반복
    .byte $A0,$04                           ; 반복
    .byte $19,$0C,$05,$CC                   ; 음 25, 길이 12틱, 게이트 5, 음량 204
    .byte $19,$06,$05,$CC                   ; 음 25, 길이 6틱, 게이트 5, 음량 204
    .byte $19,$06,$05,$CC                   ; 음 25, 길이 6틱, 게이트 5, 음량 204
    .byte $A8,$06                           ; 반복
    .byte $A0,$03                           ; 반복
    .byte $23,$10,$10,$CC                   ; 음 35, 길이 16틱, 게이트 16, 음량 204
    .byte $A8,$10                           ; 반복
    .byte $A0,$03                           ; 반복
    .byte $25,$10,$10,$CC                   ; 음 37, 길이 16틱, 게이트 16, 음량 204
    .byte $A8,$10                           ; 반복
    .byte $A0,$03                           ; 반복
    .byte $1B,$0C,$05,$CC                   ; 음 27, 길이 12틱, 게이트 5, 음량 204
    .byte $1B,$06,$05,$CC                   ; 음 27, 길이 6틱, 게이트 5, 음량 204
    .byte $19,$06,$05,$CC                   ; 음 25, 길이 6틱, 게이트 5, 음량 204
    .byte $A8,$06                           ; 반복
    .byte $1B,$06,$05,$CC                   ; 음 27, 길이 6틱, 게이트 5, 음량 204
    .byte $1E,$06,$05,$CC                   ; 음 30, 길이 6틱, 게이트 5, 음량 204
    .byte $1B,$06,$05,$CC                   ; 음 27, 길이 6틱, 게이트 5, 음량 204
    .byte $19,$06,$05,$CC                   ; 음 25, 길이 6틱, 게이트 5, 음량 204
    .byte $A0,$0E                           ; 반복
    .byte $23,$06,$05,$BB                   ; 음 35, 길이 6틱, 게이트 5, 음량 187
    .byte $A8,$06                           ; 반복
    .byte $22,$0C,$0C,$BB                   ; 음 34, 길이 12틱, 게이트 12, 음량 187
    .byte $A0,$0E                           ; 반복
    .byte $23,$06,$05,$BB                   ; 음 35, 길이 6틱, 게이트 5, 음량 187
    .byte $A8,$06                           ; 반복
    .byte $22,$0C,$0C,$BB                   ; 음 34, 길이 12틱, 게이트 12, 음량 187
    .byte $A0,$0E                           ; 반복
    .byte $23,$06,$05,$BB                   ; 음 35, 길이 6틱, 게이트 5, 음량 187
    .byte $A8,$06                           ; 반복
    .byte $22,$0C,$0C,$BB                   ; 음 34, 길이 12틱, 게이트 12, 음량 187
    .byte $27,$10,$10,$DD                   ; 음 39, 길이 16틱, 게이트 16, 음량 221
    .byte $26,$10,$10,$DD                   ; 음 38, 길이 16틱, 게이트 16, 음량 221
    .byte $25,$10,$10,$DD                   ; 음 37, 길이 16틱, 게이트 16, 음량 221
    .byte $24,$10,$10,$DD                   ; 음 36, 길이 16틱, 게이트 16, 음량 221
    .byte $23,$10,$10,$DD                   ; 음 35, 길이 16틱, 게이트 16, 음량 221
    .byte $22,$10,$10,$DD                   ; 음 34, 길이 16틱, 게이트 16, 음량 221
    .byte $A0,$0E                           ; 반복
    .byte $23,$06,$05,$BB                   ; 음 35, 길이 6틱, 게이트 5, 음량 187
    .byte $A8,$06                           ; 반복
    .byte $22,$0C,$0C,$BB                   ; 음 34, 길이 12틱, 게이트 12, 음량 187
    .byte $A0,$0E                           ; 반복
    .byte $23,$06,$05,$BB                   ; 음 35, 길이 6틱, 게이트 5, 음량 187
    .byte $A8,$06                           ; 반복
    .byte $22,$0C,$0C,$BB                   ; 음 34, 길이 12틱, 게이트 12, 음량 187
    .byte $C0,$08                           ; 악기
    .byte $0B,$06,$00,$00                   ; 음 11, 길이 6틱, 게이트 0, 음량 0
    .byte $55,$06,$06,$EE                   ; 음 85, 길이 6틱, 게이트 6, 음량 238
    .byte $52,$06,$06,$EE                   ; 음 82, 길이 6틱, 게이트 6, 음량 238
    .byte $50,$06,$06,$EE                   ; 음 80, 길이 6틱, 게이트 6, 음량 238
    .byte $52,$06,$06,$EE                   ; 음 82, 길이 6틱, 게이트 6, 음량 238
    .byte $50,$06,$06,$EE                   ; 음 80, 길이 6틱, 게이트 6, 음량 238
    .byte $4E,$06,$06,$EE                   ; 음 78, 길이 6틱, 게이트 6, 음량 238
    .byte $4B,$06,$06,$EE                   ; 음 75, 길이 6틱, 게이트 6, 음량 238
    .byte $4E,$06,$06,$EE                   ; 음 78, 길이 6틱, 게이트 6, 음량 238
    .byte $4B,$06,$06,$EE                   ; 음 75, 길이 6틱, 게이트 6, 음량 238
    .byte $49,$06,$06,$EE                   ; 음 73, 길이 6틱, 게이트 6, 음량 238
    .byte $46,$06,$06,$EE                   ; 음 70, 길이 6틱, 게이트 6, 음량 238
    .byte $49,$0C,$0C,$EE                   ; 음 73, 길이 12틱, 게이트 12, 음량 238
    .byte $4B,$0C,$0C,$EE                   ; 음 75, 길이 12틱, 게이트 12, 음량 238
    .byte $0B,$06,$00,$00                   ; 음 11, 길이 6틱, 게이트 0, 음량 0
    .byte $55,$06,$06,$EE                   ; 음 85, 길이 6틱, 게이트 6, 음량 238
    .byte $52,$06,$06,$EE                   ; 음 82, 길이 6틱, 게이트 6, 음량 238
    .byte $50,$06,$06,$EE                   ; 음 80, 길이 6틱, 게이트 6, 음량 238
    .byte $52,$06,$06,$EE                   ; 음 82, 길이 6틱, 게이트 6, 음량 238
    .byte $50,$06,$06,$EE                   ; 음 80, 길이 6틱, 게이트 6, 음량 238
    .byte $4E,$06,$06,$EE                   ; 음 78, 길이 6틱, 게이트 6, 음량 238
    .byte $4B,$06,$06,$EE                   ; 음 75, 길이 6틱, 게이트 6, 음량 238
    .byte $4B,$04,$04,$EE                   ; 음 75, 길이 4틱, 게이트 4, 음량 238
    .byte $4A,$04,$04,$EE                   ; 음 74, 길이 4틱, 게이트 4, 음량 238
    .byte $49,$04,$04,$EE                   ; 음 73, 길이 4틱, 게이트 4, 음량 238
    .byte $46,$04,$04,$EE                   ; 음 70, 길이 4틱, 게이트 4, 음량 238
    .byte $45,$04,$04,$EE                   ; 음 69, 길이 4틱, 게이트 4, 음량 238
    .byte $44,$04,$04,$EE                   ; 음 68, 길이 4틱, 게이트 4, 음량 238
    .byte $44,$04,$04,$EE                   ; 음 68, 길이 4틱, 게이트 4, 음량 238
    .byte $43,$04,$04,$EE                   ; 음 67, 길이 4틱, 게이트 4, 음량 238
    .byte $42,$04,$04,$EE                   ; 음 66, 길이 4틱, 게이트 4, 음량 238
    .byte $3F,$0C,$0C,$EE                   ; 음 63, 길이 12틱, 게이트 12, 음량 238
    .byte $C0,$0C                           ; 악기
    .byte $A0,$03                           ; 반복
    .byte $1B,$0C,$05,$DD                   ; 음 27, 길이 12틱, 게이트 5, 음량 221
    .byte $1B,$06,$05,$DD                   ; 음 27, 길이 6틱, 게이트 5, 음량 221
    .byte $19,$06,$05,$DD                   ; 음 25, 길이 6틱, 게이트 5, 음량 221
    .byte $A8,$06                           ; 반복
    .byte $1B,$06,$05,$DD                   ; 음 27, 길이 6틱, 게이트 5, 음량 221
    .byte $1E,$06,$05,$DD                   ; 음 30, 길이 6틱, 게이트 5, 음량 221
    .byte $1B,$06,$05,$DD                   ; 음 27, 길이 6틱, 게이트 5, 음량 221
    .byte $19,$06,$05,$DD                   ; 음 25, 길이 6틱, 게이트 5, 음량 221
    .byte $A0,$03                           ; 반복
    .byte $1B,$0C,$05,$DD                   ; 음 27, 길이 12틱, 게이트 5, 음량 221
    .byte $1B,$06,$05,$DD                   ; 음 27, 길이 6틱, 게이트 5, 음량 221
    .byte $19,$06,$05,$DD                   ; 음 25, 길이 6틱, 게이트 5, 음량 221
    .byte $A8,$06                           ; 반복
    .byte $1B,$06,$05,$DD                   ; 음 27, 길이 6틱, 게이트 5, 음량 221
    .byte $1E,$06,$05,$DD                   ; 음 30, 길이 6틱, 게이트 5, 음량 221
    .byte $1B,$06,$05,$DD                   ; 음 27, 길이 6틱, 게이트 5, 음량 221
    .byte $19,$06,$05,$DD                   ; 음 25, 길이 6틱, 게이트 5, 음량 221
    .byte $A0,$03                           ; 반복
    .byte $20,$0C,$05,$DD                   ; 음 32, 길이 12틱, 게이트 5, 음량 221
    .byte $20,$06,$05,$DD                   ; 음 32, 길이 6틱, 게이트 5, 음량 221
    .byte $1E,$06,$05,$DD                   ; 음 30, 길이 6틱, 게이트 5, 음량 221
    .byte $A8,$06                           ; 반복
    .byte $20,$06,$05,$DD                   ; 음 32, 길이 6틱, 게이트 5, 음량 221
    .byte $23,$06,$05,$DD                   ; 음 35, 길이 6틱, 게이트 5, 음량 221
    .byte $20,$06,$05,$DD                   ; 음 32, 길이 6틱, 게이트 5, 음량 221
    .byte $1E,$06,$05,$DD                   ; 음 30, 길이 6틱, 게이트 5, 음량 221
    .byte $A0,$03                           ; 반복
    .byte $22,$0C,$05,$DD                   ; 음 34, 길이 12틱, 게이트 5, 음량 221
    .byte $22,$06,$05,$DD                   ; 음 34, 길이 6틱, 게이트 5, 음량 221
    .byte $20,$06,$05,$DD                   ; 음 32, 길이 6틱, 게이트 5, 음량 221
    .byte $A8,$06                           ; 반복
    .byte $22,$06,$05,$DD                   ; 음 34, 길이 6틱, 게이트 5, 음량 221
    .byte $25,$06,$05,$DD                   ; 음 37, 길이 6틱, 게이트 5, 음량 221
    .byte $22,$06,$05,$DD                   ; 음 34, 길이 6틱, 게이트 5, 음량 221
    .byte $20,$06,$05,$DD                   ; 음 32, 길이 6틱, 게이트 5, 음량 221
    .byte $FE                               ; 재시작 위치로 점프
    .byte $10,$B8,$01,$FF                   ; 도달하지 않는 나머지
; 소리 번호 $0E의 스트림 1. PSG 채널 1, 한 바퀴 1920틱, 처음 96틱 뒤부터 반복. 악기 16,44,45.
song_14_ch1:
    .byte $C0,$01                           ; 스트림 머리: PSG 채널 
    .byte $B0,$FD                           ; 효과 없음
    .byte $C0,$10                           ; 악기
    .byte $1B,$06,$07,$77                   ; 음 27, 길이 6틱, 게이트 7, 음량 119
    .byte $1B,$06,$07,$88                   ; 음 27, 길이 6틱, 게이트 7, 음량 136
    .byte $1B,$06,$07,$99                   ; 음 27, 길이 6틱, 게이트 7, 음량 153
    .byte $1B,$06,$07,$AA                   ; 음 27, 길이 6틱, 게이트 7, 음량 170
    .byte $1B,$06,$07,$BB                   ; 음 27, 길이 6틱, 게이트 7, 음량 187
    .byte $1B,$06,$07,$CC                   ; 음 27, 길이 6틱, 게이트 7, 음량 204
    .byte $1B,$06,$07,$DD                   ; 음 27, 길이 6틱, 게이트 7, 음량 221
    .byte $1B,$06,$07,$DD                   ; 음 27, 길이 6틱, 게이트 7, 음량 221
    .byte $1B,$06,$07,$EE                   ; 음 27, 길이 6틱, 게이트 7, 음량 238
    .byte $1B,$06,$07,$EE                   ; 음 27, 길이 6틱, 게이트 7, 음량 238
    .byte $1B,$06,$07,$EE                   ; 음 27, 길이 6틱, 게이트 7, 음량 238
    .byte $1B,$06,$07,$EE                   ; 음 27, 길이 6틱, 게이트 7, 음량 238
    .byte $1B,$06,$07,$FF                   ; 음 27, 길이 6틱, 게이트 7, 음량 255
    .byte $1B,$06,$07,$FF                   ; 음 27, 길이 6틱, 게이트 7, 음량 255
    .byte $1B,$06,$07,$FF                   ; 음 27, 길이 6틱, 게이트 7, 음량 255
    .byte $1B,$06,$06,$FF                   ; 음 27, 길이 6틱, 게이트 6, 음량 255
    .byte $FD,$02                           ; 재시작 위치 지정
    .byte $A0,$0D                           ; 반복
    .byte $C0,$2C                           ; 악기
    .byte $28,$06,$0D,$DD                   ; 음 40, 길이 6틱, 게이트 13, 음량 221
    .byte $28,$03,$07,$CC                   ; 음 40, 길이 3틱, 게이트 7, 음량 204
    .byte $28,$03,$03,$BB                   ; 음 40, 길이 3틱, 게이트 3, 음량 187
    .byte $28,$06,$0D,$DD                   ; 음 40, 길이 6틱, 게이트 13, 음량 221
    .byte $28,$03,$07,$CC                   ; 음 40, 길이 3틱, 게이트 7, 음량 204
    .byte $28,$03,$03,$BB                   ; 음 40, 길이 3틱, 게이트 3, 음량 187
    .byte $C0,$2D                           ; 악기
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$EE                   ; 음 20, 길이 2틱, 게이트 2, 음량 238
    .byte $14,$02,$02,$EE                   ; 음 20, 길이 2틱, 게이트 2, 음량 238
    .byte $14,$02,$02,$DD                   ; 음 20, 길이 2틱, 게이트 2, 음량 221
    .byte $14,$02,$02,$CC                   ; 음 20, 길이 2틱, 게이트 2, 음량 204
    .byte $14,$0C,$00,$00                   ; 음 20, 길이 12틱, 게이트 0, 음량 0
    .byte $C0,$2C                           ; 악기
    .byte $28,$06,$0D,$DD                   ; 음 40, 길이 6틱, 게이트 13, 음량 221
    .byte $28,$03,$07,$CC                   ; 음 40, 길이 3틱, 게이트 7, 음량 204
    .byte $28,$03,$03,$BB                   ; 음 40, 길이 3틱, 게이트 3, 음량 187
    .byte $28,$06,$0D,$DD                   ; 음 40, 길이 6틱, 게이트 13, 음량 221
    .byte $28,$03,$07,$CC                   ; 음 40, 길이 3틱, 게이트 7, 음량 204
    .byte $28,$03,$03,$BB                   ; 음 40, 길이 3틱, 게이트 3, 음량 187
    .byte $C0,$2D                           ; 악기
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$EE                   ; 음 20, 길이 2틱, 게이트 2, 음량 238
    .byte $14,$02,$02,$EE                   ; 음 20, 길이 2틱, 게이트 2, 음량 238
    .byte $14,$02,$02,$DD                   ; 음 20, 길이 2틱, 게이트 2, 음량 221
    .byte $14,$02,$02,$CC                   ; 음 20, 길이 2틱, 게이트 2, 음량 204
    .byte $14,$0C,$00,$00                   ; 음 20, 길이 12틱, 게이트 0, 음량 0
    .byte $A8,$01                           ; 반복
    .byte $A0,$02                           ; 반복
    .byte $C0,$2D                           ; 악기
    .byte $28,$03,$04,$DD                   ; 음 40, 길이 3틱, 게이트 4, 음량 221
    .byte $28,$02,$04,$CC                   ; 음 40, 길이 2틱, 게이트 4, 음량 204
    .byte $28,$01,$01,$BB                   ; 음 40, 길이 1틱, 게이트 1, 음량 187
    .byte $C0,$2C                           ; 악기
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$EE                   ; 음 20, 길이 2틱, 게이트 2, 음량 238
    .byte $14,$02,$02,$DD                   ; 음 20, 길이 2틱, 게이트 2, 음량 221
    .byte $C0,$2D                           ; 악기
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$EE                   ; 음 20, 길이 2틱, 게이트 2, 음량 238
    .byte $14,$02,$02,$DD                   ; 음 20, 길이 2틱, 게이트 2, 음량 221
    .byte $C0,$2C                           ; 악기
    .byte $28,$03,$04,$DD                   ; 음 40, 길이 3틱, 게이트 4, 음량 221
    .byte $28,$02,$04,$CC                   ; 음 40, 길이 2틱, 게이트 4, 음량 204
    .byte $28,$01,$01,$BB                   ; 음 40, 길이 1틱, 게이트 1, 음량 187
    .byte $C0,$2D                           ; 악기
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$EE                   ; 음 20, 길이 2틱, 게이트 2, 음량 238
    .byte $14,$02,$02,$DD                   ; 음 20, 길이 2틱, 게이트 2, 음량 221
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$EE                   ; 음 20, 길이 2틱, 게이트 2, 음량 238
    .byte $14,$02,$02,$DD                   ; 음 20, 길이 2틱, 게이트 2, 음량 221
    .byte $C0,$2C                           ; 악기
    .byte $28,$03,$04,$DD                   ; 음 40, 길이 3틱, 게이트 4, 음량 221
    .byte $28,$02,$04,$CC                   ; 음 40, 길이 2틱, 게이트 4, 음량 204
    .byte $28,$01,$01,$BB                   ; 음 40, 길이 1틱, 게이트 1, 음량 187
    .byte $C0,$2C                           ; 악기
    .byte $28,$03,$04,$DD                   ; 음 40, 길이 3틱, 게이트 4, 음량 221
    .byte $28,$02,$04,$CC                   ; 음 40, 길이 2틱, 게이트 4, 음량 204
    .byte $28,$01,$01,$BB                   ; 음 40, 길이 1틱, 게이트 1, 음량 187
    .byte $C0,$2D                           ; 악기
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$EE                   ; 음 20, 길이 2틱, 게이트 2, 음량 238
    .byte $14,$02,$02,$DD                   ; 음 20, 길이 2틱, 게이트 2, 음량 221
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$EE                   ; 음 20, 길이 2틱, 게이트 2, 음량 238
    .byte $14,$02,$02,$DD                   ; 음 20, 길이 2틱, 게이트 2, 음량 221
    .byte $C0,$2C                           ; 악기
    .byte $28,$03,$04,$DD                   ; 음 40, 길이 3틱, 게이트 4, 음량 221
    .byte $28,$02,$04,$CC                   ; 음 40, 길이 2틱, 게이트 4, 음량 204
    .byte $28,$01,$01,$BB                   ; 음 40, 길이 1틱, 게이트 1, 음량 187
    .byte $28,$03,$04,$DD                   ; 음 40, 길이 3틱, 게이트 4, 음량 221
    .byte $28,$02,$04,$CC                   ; 음 40, 길이 2틱, 게이트 4, 음량 204
    .byte $28,$01,$01,$BB                   ; 음 40, 길이 1틱, 게이트 1, 음량 187
    .byte $28,$03,$04,$DD                   ; 음 40, 길이 3틱, 게이트 4, 음량 221
    .byte $28,$02,$04,$CC                   ; 음 40, 길이 2틱, 게이트 4, 음량 204
    .byte $28,$01,$01,$BB                   ; 음 40, 길이 1틱, 게이트 1, 음량 187
    .byte $28,$03,$04,$DD                   ; 음 40, 길이 3틱, 게이트 4, 음량 221
    .byte $28,$02,$04,$CC                   ; 음 40, 길이 2틱, 게이트 4, 음량 204
    .byte $28,$01,$01,$BB                   ; 음 40, 길이 1틱, 게이트 1, 음량 187
    .byte $28,$01,$04,$DD                   ; 음 40, 길이 1틱, 게이트 4, 음량 221
    .byte $28,$01,$04,$CC                   ; 음 40, 길이 1틱, 게이트 4, 음량 204
    .byte $28,$01,$01,$BB                   ; 음 40, 길이 1틱, 게이트 1, 음량 187
    .byte $28,$01,$04,$DD                   ; 음 40, 길이 1틱, 게이트 4, 음량 221
    .byte $28,$01,$04,$CC                   ; 음 40, 길이 1틱, 게이트 4, 음량 204
    .byte $28,$01,$01,$BB                   ; 음 40, 길이 1틱, 게이트 1, 음량 187
    .byte $28,$01,$04,$DD                   ; 음 40, 길이 1틱, 게이트 4, 음량 221
    .byte $28,$01,$04,$CC                   ; 음 40, 길이 1틱, 게이트 4, 음량 204
    .byte $28,$01,$01,$BB                   ; 음 40, 길이 1틱, 게이트 1, 음량 187
    .byte $28,$01,$04,$DD                   ; 음 40, 길이 1틱, 게이트 4, 음량 221
    .byte $28,$01,$04,$CC                   ; 음 40, 길이 1틱, 게이트 4, 음량 204
    .byte $28,$01,$01,$BB                   ; 음 40, 길이 1틱, 게이트 1, 음량 187
    .byte $A8,$0F                           ; 반복
    .byte $A0,$04                           ; 반복
    .byte $C0,$2C                           ; 악기
    .byte $28,$06,$0D,$DD                   ; 음 40, 길이 6틱, 게이트 13, 음량 221
    .byte $28,$03,$07,$CC                   ; 음 40, 길이 3틱, 게이트 7, 음량 204
    .byte $28,$03,$03,$BB                   ; 음 40, 길이 3틱, 게이트 3, 음량 187
    .byte $28,$06,$0D,$DD                   ; 음 40, 길이 6틱, 게이트 13, 음량 221
    .byte $28,$03,$07,$CC                   ; 음 40, 길이 3틱, 게이트 7, 음량 204
    .byte $28,$03,$03,$BB                   ; 음 40, 길이 3틱, 게이트 3, 음량 187
    .byte $C0,$2D                           ; 악기
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$EE                   ; 음 20, 길이 2틱, 게이트 2, 음량 238
    .byte $14,$02,$02,$EE                   ; 음 20, 길이 2틱, 게이트 2, 음량 238
    .byte $14,$02,$02,$DD                   ; 음 20, 길이 2틱, 게이트 2, 음량 221
    .byte $14,$02,$02,$CC                   ; 음 20, 길이 2틱, 게이트 2, 음량 204
    .byte $14,$0C,$00,$00                   ; 음 20, 길이 12틱, 게이트 0, 음량 0
    .byte $C0,$2C                           ; 악기
    .byte $28,$06,$0D,$DD                   ; 음 40, 길이 6틱, 게이트 13, 음량 221
    .byte $28,$03,$07,$CC                   ; 음 40, 길이 3틱, 게이트 7, 음량 204
    .byte $28,$03,$03,$BB                   ; 음 40, 길이 3틱, 게이트 3, 음량 187
    .byte $28,$06,$0D,$DD                   ; 음 40, 길이 6틱, 게이트 13, 음량 221
    .byte $28,$03,$07,$CC                   ; 음 40, 길이 3틱, 게이트 7, 음량 204
    .byte $28,$03,$03,$BB                   ; 음 40, 길이 3틱, 게이트 3, 음량 187
    .byte $C0,$2D                           ; 악기
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$FF                   ; 음 20, 길이 2틱, 게이트 2, 음량 255
    .byte $14,$02,$02,$EE                   ; 음 20, 길이 2틱, 게이트 2, 음량 238
    .byte $14,$02,$02,$EE                   ; 음 20, 길이 2틱, 게이트 2, 음량 238
    .byte $14,$02,$02,$DD                   ; 음 20, 길이 2틱, 게이트 2, 음량 221
    .byte $14,$02,$02,$CC                   ; 음 20, 길이 2틱, 게이트 2, 음량 204
    .byte $14,$0C,$00,$00                   ; 음 20, 길이 12틱, 게이트 0, 음량 0
    .byte $A8,$10                           ; 반복
    .byte $FE                               ; 재시작 위치로 점프
    .byte $01,$B8,$01,$FF                   ; 도달하지 않는 나머지
; 소리 번호 $0E의 스트림 2. PSG 채널 2, 한 바퀴 1920틱, 처음 96틱 뒤부터 반복. 악기 1,8,17,33.
song_14_ch2:
    .byte $C0,$02                           ; 스트림 머리: PSG 채널 
    .byte $B0,$FD                           ; 효과 없음
    .byte $C0,$11                           ; 악기
    .byte $2F,$06,$07,$77                   ; 음 47, 길이 6틱, 게이트 7, 음량 119
    .byte $2F,$06,$07,$88                   ; 음 47, 길이 6틱, 게이트 7, 음량 136
    .byte $2F,$06,$07,$99                   ; 음 47, 길이 6틱, 게이트 7, 음량 153
    .byte $2F,$06,$07,$AA                   ; 음 47, 길이 6틱, 게이트 7, 음량 170
    .byte $2F,$06,$07,$BB                   ; 음 47, 길이 6틱, 게이트 7, 음량 187
    .byte $2F,$06,$07,$CC                   ; 음 47, 길이 6틱, 게이트 7, 음량 204
    .byte $2F,$06,$07,$DD                   ; 음 47, 길이 6틱, 게이트 7, 음량 221
    .byte $2F,$06,$07,$DD                   ; 음 47, 길이 6틱, 게이트 7, 음량 221
    .byte $2F,$06,$07,$EE                   ; 음 47, 길이 6틱, 게이트 7, 음량 238
    .byte $2F,$06,$07,$EE                   ; 음 47, 길이 6틱, 게이트 7, 음량 238
    .byte $2F,$06,$07,$EE                   ; 음 47, 길이 6틱, 게이트 7, 음량 238
    .byte $2F,$06,$07,$EE                   ; 음 47, 길이 6틱, 게이트 7, 음량 238
    .byte $2F,$06,$07,$FF                   ; 음 47, 길이 6틱, 게이트 7, 음량 255
    .byte $2F,$06,$07,$FF                   ; 음 47, 길이 6틱, 게이트 7, 음량 255
    .byte $2F,$06,$07,$FF                   ; 음 47, 길이 6틱, 게이트 7, 음량 255
    .byte $2F,$06,$07,$FF                   ; 음 47, 길이 6틱, 게이트 7, 음량 255
    .byte $FD,$01                           ; 재시작 위치 지정
    .byte $C0,$08                           ; 악기
    .byte $2F,$18,$18,$EE                   ; 음 47, 길이 24틱, 게이트 24, 음량 238
    .byte $2F,$18,$18,$CC                   ; 음 47, 길이 24틱, 게이트 24, 음량 204
    .byte $0B,$30,$30,$00                   ; 음 11, 길이 48틱, 게이트 48, 음량 0
    .byte $C0,$01                           ; 악기
    .byte $2C,$18,$18,$EE                   ; 음 44, 길이 24틱, 게이트 24, 음량 238
    .byte $2C,$18,$18,$CC                   ; 음 44, 길이 24틱, 게이트 24, 음량 204
    .byte $2C,$18,$18,$BB                   ; 음 44, 길이 24틱, 게이트 24, 음량 187
    .byte $2C,$18,$18,$AA                   ; 음 44, 길이 24틱, 게이트 24, 음량 170
    .byte $2E,$18,$18,$EE                   ; 음 46, 길이 24틱, 게이트 24, 음량 238
    .byte $2E,$18,$18,$CC                   ; 음 46, 길이 24틱, 게이트 24, 음량 204
    .byte $2E,$18,$18,$BB                   ; 음 46, 길이 24틱, 게이트 24, 음량 187
    .byte $2E,$18,$18,$AA                   ; 음 46, 길이 24틱, 게이트 24, 음량 170
    .byte $2F,$18,$18,$EE                   ; 음 47, 길이 24틱, 게이트 24, 음량 238
    .byte $2F,$18,$18,$CC                   ; 음 47, 길이 24틱, 게이트 24, 음량 204
    .byte $2F,$18,$18,$BB                   ; 음 47, 길이 24틱, 게이트 24, 음량 187
    .byte $2F,$18,$18,$AA                   ; 음 47, 길이 24틱, 게이트 24, 음량 170
    .byte $2C,$18,$18,$EE                   ; 음 44, 길이 24틱, 게이트 24, 음량 238
    .byte $2C,$18,$18,$CC                   ; 음 44, 길이 24틱, 게이트 24, 음량 204
    .byte $2C,$18,$18,$BB                   ; 음 44, 길이 24틱, 게이트 24, 음량 187
    .byte $2C,$18,$18,$AA                   ; 음 44, 길이 24틱, 게이트 24, 음량 170
    .byte $36,$10,$10,$EE                   ; 음 54, 길이 16틱, 게이트 16, 음량 238
    .byte $35,$10,$10,$EE                   ; 음 53, 길이 16틱, 게이트 16, 음량 238
    .byte $33,$10,$10,$EE                   ; 음 51, 길이 16틱, 게이트 16, 음량 238
    .byte $31,$10,$10,$EE                   ; 음 49, 길이 16틱, 게이트 16, 음량 238
    .byte $2E,$10,$10,$EE                   ; 음 46, 길이 16틱, 게이트 16, 음량 238
    .byte $31,$10,$10,$EE                   ; 음 49, 길이 16틱, 게이트 16, 음량 238
    .byte $2E,$18,$18,$EE                   ; 음 46, 길이 24틱, 게이트 24, 음량 238
    .byte $2E,$18,$18,$CC                   ; 음 46, 길이 24틱, 게이트 24, 음량 204
    .byte $2E,$18,$18,$BB                   ; 음 46, 길이 24틱, 게이트 24, 음량 187
    .byte $2E,$0C,$0C,$AA                   ; 음 46, 길이 12틱, 게이트 12, 음량 170
    .byte $29,$0C,$0C,$EE                   ; 음 41, 길이 12틱, 게이트 12, 음량 238
    .byte $A0,$02                           ; 반복
    .byte $2A,$18,$18,$EE                   ; 음 42, 길이 24틱, 게이트 24, 음량 238
    .byte $2A,$18,$18,$CC                   ; 음 42, 길이 24틱, 게이트 24, 음량 204
    .byte $2A,$18,$18,$BB                   ; 음 42, 길이 24틱, 게이트 24, 음량 187
    .byte $2A,$0C,$0C,$AA                   ; 음 42, 길이 12틱, 게이트 12, 음량 170
    .byte $29,$0C,$0C,$EE                   ; 음 41, 길이 12틱, 게이트 12, 음량 238
    .byte $A8,$0C                           ; 반복
    .byte $2A,$18,$18,$EE                   ; 음 42, 길이 24틱, 게이트 24, 음량 238
    .byte $2A,$18,$18,$CC                   ; 음 42, 길이 24틱, 게이트 24, 음량 204
    .byte $2A,$18,$18,$BB                   ; 음 42, 길이 24틱, 게이트 24, 음량 187
    .byte $2A,$18,$18,$AA                   ; 음 42, 길이 24틱, 게이트 24, 음량 170
    .byte $2E,$10,$10,$EE                   ; 음 46, 길이 16틱, 게이트 16, 음량 238
    .byte $2D,$10,$10,$EE                   ; 음 45, 길이 16틱, 게이트 16, 음량 238
    .byte $2C,$10,$10,$EE                   ; 음 44, 길이 16틱, 게이트 16, 음량 238
    .byte $2B,$10,$10,$EE                   ; 음 43, 길이 16틱, 게이트 16, 음량 238
    .byte $2A,$10,$10,$EE                   ; 음 42, 길이 16틱, 게이트 16, 음량 238
    .byte $29,$10,$10,$EE                   ; 음 41, 길이 16틱, 게이트 16, 음량 238
    .byte $A0,$02                           ; 반복
    .byte $2A,$18,$18,$EE                   ; 음 42, 길이 24틱, 게이트 24, 음량 238
    .byte $2A,$18,$18,$CC                   ; 음 42, 길이 24틱, 게이트 24, 음량 204
    .byte $2A,$18,$18,$BB                   ; 음 42, 길이 24틱, 게이트 24, 음량 187
    .byte $2A,$0C,$0C,$AA                   ; 음 42, 길이 12틱, 게이트 12, 음량 170
    .byte $29,$0C,$0C,$EE                   ; 음 41, 길이 12틱, 게이트 12, 음량 238
    .byte $A8,$0C                           ; 반복
    .byte $C0,$08                           ; 악기
    .byte $0B,$06,$00,$00                   ; 음 11, 길이 6틱, 게이트 0, 음량 0
    .byte $25,$06,$06,$EE                   ; 음 37, 길이 6틱, 게이트 6, 음량 238
    .byte $22,$06,$06,$EE                   ; 음 34, 길이 6틱, 게이트 6, 음량 238
    .byte $20,$06,$06,$EE                   ; 음 32, 길이 6틱, 게이트 6, 음량 238
    .byte $22,$06,$06,$EE                   ; 음 34, 길이 6틱, 게이트 6, 음량 238
    .byte $20,$06,$06,$EE                   ; 음 32, 길이 6틱, 게이트 6, 음량 238
    .byte $1E,$06,$06,$EE                   ; 음 30, 길이 6틱, 게이트 6, 음량 238
    .byte $1B,$06,$06,$EE                   ; 음 27, 길이 6틱, 게이트 6, 음량 238
    .byte $1E,$06,$06,$EE                   ; 음 30, 길이 6틱, 게이트 6, 음량 238
    .byte $1B,$06,$06,$EE                   ; 음 27, 길이 6틱, 게이트 6, 음량 238
    .byte $19,$06,$06,$EE                   ; 음 25, 길이 6틱, 게이트 6, 음량 238
    .byte $16,$06,$06,$EE                   ; 음 22, 길이 6틱, 게이트 6, 음량 238
    .byte $19,$0C,$0C,$EE                   ; 음 25, 길이 12틱, 게이트 12, 음량 238
    .byte $1B,$0C,$0C,$EE                   ; 음 27, 길이 12틱, 게이트 12, 음량 238
    .byte $0B,$06,$00,$00                   ; 음 11, 길이 6틱, 게이트 0, 음량 0
    .byte $25,$06,$06,$EE                   ; 음 37, 길이 6틱, 게이트 6, 음량 238
    .byte $22,$06,$06,$EE                   ; 음 34, 길이 6틱, 게이트 6, 음량 238
    .byte $20,$06,$06,$EE                   ; 음 32, 길이 6틱, 게이트 6, 음량 238
    .byte $22,$06,$06,$EE                   ; 음 34, 길이 6틱, 게이트 6, 음량 238
    .byte $20,$06,$06,$EE                   ; 음 32, 길이 6틱, 게이트 6, 음량 238
    .byte $1E,$06,$06,$EE                   ; 음 30, 길이 6틱, 게이트 6, 음량 238
    .byte $1B,$06,$06,$EE                   ; 음 27, 길이 6틱, 게이트 6, 음량 238
    .byte $1B,$04,$04,$EE                   ; 음 27, 길이 4틱, 게이트 4, 음량 238
    .byte $1A,$04,$04,$EE                   ; 음 26, 길이 4틱, 게이트 4, 음량 238
    .byte $19,$04,$04,$EE                   ; 음 25, 길이 4틱, 게이트 4, 음량 238
    .byte $16,$04,$04,$EE                   ; 음 22, 길이 4틱, 게이트 4, 음량 238
    .byte $15,$04,$04,$EE                   ; 음 21, 길이 4틱, 게이트 4, 음량 238
    .byte $14,$04,$04,$EE                   ; 음 20, 길이 4틱, 게이트 4, 음량 238
    .byte $14,$04,$04,$EE                   ; 음 20, 길이 4틱, 게이트 4, 음량 238
    .byte $13,$04,$04,$EE                   ; 음 19, 길이 4틱, 게이트 4, 음량 238
    .byte $12,$04,$04,$EE                   ; 음 18, 길이 4틱, 게이트 4, 음량 238
    .byte $0F,$0C,$0C,$EE                   ; 음 15, 길이 12틱, 게이트 12, 음량 238
    .byte $C0,$21                           ; 악기
    .byte $3F,$30,$30,$EE                   ; 음 63, 길이 48틱, 게이트 48, 음량 238
    .byte $3F,$18,$18,$CC                   ; 음 63, 길이 24틱, 게이트 24, 음량 204
    .byte $3F,$18,$18,$BB                   ; 음 63, 길이 24틱, 게이트 24, 음량 187
    .byte $44,$30,$30,$EE                   ; 음 68, 길이 48틱, 게이트 48, 음량 238
    .byte $44,$18,$18,$CC                   ; 음 68, 길이 24틱, 게이트 24, 음량 204
    .byte $44,$18,$18,$BB                   ; 음 68, 길이 24틱, 게이트 24, 음량 187
    .byte $44,$30,$30,$EE                   ; 음 68, 길이 48틱, 게이트 48, 음량 238
    .byte $44,$18,$18,$CC                   ; 음 68, 길이 24틱, 게이트 24, 음량 204
    .byte $44,$18,$18,$BB                   ; 음 68, 길이 24틱, 게이트 24, 음량 187
    .byte $46,$30,$30,$EE                   ; 음 70, 길이 48틱, 게이트 48, 음량 238
    .byte $46,$18,$18,$CC                   ; 음 70, 길이 24틱, 게이트 24, 음량 204
    .byte $46,$18,$18,$BB                   ; 음 70, 길이 24틱, 게이트 24, 음량 187
    .byte $FE                               ; 재시작 위치로 점프
    .byte $10,$B8,$01,$FF                   ; 도달하지 않는 나머지
; 소리 번호 $0E의 스트림 3. PSG 채널 3, 한 바퀴 1920틱, 처음 96틱 뒤부터 반복. 악기 8,17,33.
song_14_ch3:
    .byte $C0,$03                           ; 스트림 머리: PSG 채널 
    .byte $B0,$FD                           ; 효과 없음
    .byte $C0,$11                           ; 악기
    .byte $3F,$06,$07,$77                   ; 음 63, 길이 6틱, 게이트 7, 음량 119
    .byte $3F,$06,$07,$88                   ; 음 63, 길이 6틱, 게이트 7, 음량 136
    .byte $3F,$06,$07,$99                   ; 음 63, 길이 6틱, 게이트 7, 음량 153
    .byte $3F,$06,$07,$AA                   ; 음 63, 길이 6틱, 게이트 7, 음량 170
    .byte $3F,$06,$07,$BB                   ; 음 63, 길이 6틱, 게이트 7, 음량 187
    .byte $3F,$06,$07,$CC                   ; 음 63, 길이 6틱, 게이트 7, 음량 204
    .byte $3F,$06,$07,$DD                   ; 음 63, 길이 6틱, 게이트 7, 음량 221
    .byte $3F,$06,$07,$DD                   ; 음 63, 길이 6틱, 게이트 7, 음량 221
    .byte $3F,$06,$07,$EE                   ; 음 63, 길이 6틱, 게이트 7, 음량 238
    .byte $3F,$06,$07,$EE                   ; 음 63, 길이 6틱, 게이트 7, 음량 238
    .byte $3F,$06,$07,$EE                   ; 음 63, 길이 6틱, 게이트 7, 음량 238
    .byte $3F,$06,$07,$EE                   ; 음 63, 길이 6틱, 게이트 7, 음량 238
    .byte $3F,$06,$07,$FF                   ; 음 63, 길이 6틱, 게이트 7, 음량 255
    .byte $3F,$06,$07,$FF                   ; 음 63, 길이 6틱, 게이트 7, 음량 255
    .byte $3F,$06,$07,$FF                   ; 음 63, 길이 6틱, 게이트 7, 음량 255
    .byte $3F,$06,$07,$FF                   ; 음 63, 길이 6틱, 게이트 7, 음량 255
    .byte $FD,$01                           ; 재시작 위치 지정
    .byte $C0,$08                           ; 악기
    .byte $3F,$18,$18,$EE                   ; 음 63, 길이 24틱, 게이트 24, 음량 238
    .byte $3F,$18,$18,$CC                   ; 음 63, 길이 24틱, 게이트 24, 음량 204
    .byte $0B,$30,$30,$00                   ; 음 11, 길이 48틱, 게이트 48, 음량 0
    .byte $C0,$08                           ; 악기
    .byte $3D,$18,$18,$EE                   ; 음 61, 길이 24틱, 게이트 24, 음량 238
    .byte $3D,$18,$18,$CC                   ; 음 61, 길이 24틱, 게이트 24, 음량 204
    .byte $3D,$18,$18,$BB                   ; 음 61, 길이 24틱, 게이트 24, 음량 187
    .byte $3D,$18,$18,$AA                   ; 음 61, 길이 24틱, 게이트 24, 음량 170
    .byte $3F,$18,$18,$EE                   ; 음 63, 길이 24틱, 게이트 24, 음량 238
    .byte $3F,$18,$18,$CC                   ; 음 63, 길이 24틱, 게이트 24, 음량 204
    .byte $3F,$18,$18,$BB                   ; 음 63, 길이 24틱, 게이트 24, 음량 187
    .byte $3F,$18,$18,$AA                   ; 음 63, 길이 24틱, 게이트 24, 음량 170
    .byte $3F,$18,$18,$EE                   ; 음 63, 길이 24틱, 게이트 24, 음량 238
    .byte $3F,$18,$18,$CC                   ; 음 63, 길이 24틱, 게이트 24, 음량 204
    .byte $3F,$18,$18,$BB                   ; 음 63, 길이 24틱, 게이트 24, 음량 187
    .byte $3F,$18,$18,$AA                   ; 음 63, 길이 24틱, 게이트 24, 음량 170
    .byte $3D,$18,$18,$EE                   ; 음 61, 길이 24틱, 게이트 24, 음량 238
    .byte $3D,$18,$18,$CC                   ; 음 61, 길이 24틱, 게이트 24, 음량 204
    .byte $3D,$18,$18,$BB                   ; 음 61, 길이 24틱, 게이트 24, 음량 187
    .byte $3D,$18,$18,$AA                   ; 음 61, 길이 24틱, 게이트 24, 음량 170
    .byte $46,$10,$10,$EE                   ; 음 70, 길이 16틱, 게이트 16, 음량 238
    .byte $46,$10,$10,$EE                   ; 음 70, 길이 16틱, 게이트 16, 음량 238
    .byte $3F,$10,$10,$EE                   ; 음 63, 길이 16틱, 게이트 16, 음량 238
    .byte $41,$10,$10,$EE                   ; 음 65, 길이 16틱, 게이트 16, 음량 238
    .byte $3F,$10,$10,$EE                   ; 음 63, 길이 16틱, 게이트 16, 음량 238
    .byte $41,$10,$10,$EE                   ; 음 65, 길이 16틱, 게이트 16, 음량 238
    .byte $3F,$18,$18,$EE                   ; 음 63, 길이 24틱, 게이트 24, 음량 238
    .byte $3F,$18,$18,$CC                   ; 음 63, 길이 24틱, 게이트 24, 음량 204
    .byte $3F,$18,$18,$BB                   ; 음 63, 길이 24틱, 게이트 24, 음량 187
    .byte $3F,$0C,$0C,$AA                   ; 음 63, 길이 12틱, 게이트 12, 음량 170
    .byte $3A,$0C,$0C,$EE                   ; 음 58, 길이 12틱, 게이트 12, 음량 238
    .byte $A0,$02                           ; 반복
    .byte $3B,$18,$18,$EE                   ; 음 59, 길이 24틱, 게이트 24, 음량 238
    .byte $3B,$18,$18,$CC                   ; 음 59, 길이 24틱, 게이트 24, 음량 204
    .byte $3B,$18,$18,$BB                   ; 음 59, 길이 24틱, 게이트 24, 음량 187
    .byte $3B,$0C,$0C,$AA                   ; 음 59, 길이 12틱, 게이트 12, 음량 170
    .byte $3A,$0C,$0C,$EE                   ; 음 58, 길이 12틱, 게이트 12, 음량 238
    .byte $A8,$0C                           ; 반복
    .byte $3B,$18,$18,$EE                   ; 음 59, 길이 24틱, 게이트 24, 음량 238
    .byte $3B,$18,$18,$CC                   ; 음 59, 길이 24틱, 게이트 24, 음량 204
    .byte $3B,$18,$18,$BB                   ; 음 59, 길이 24틱, 게이트 24, 음량 187
    .byte $3B,$18,$18,$AA                   ; 음 59, 길이 24틱, 게이트 24, 음량 170
    .byte $3F,$10,$10,$EE                   ; 음 63, 길이 16틱, 게이트 16, 음량 238
    .byte $3E,$10,$10,$EE                   ; 음 62, 길이 16틱, 게이트 16, 음량 238
    .byte $3D,$10,$10,$EE                   ; 음 61, 길이 16틱, 게이트 16, 음량 238
    .byte $3C,$10,$10,$EE                   ; 음 60, 길이 16틱, 게이트 16, 음량 238
    .byte $3B,$10,$10,$EE                   ; 음 59, 길이 16틱, 게이트 16, 음량 238
    .byte $3A,$10,$10,$EE                   ; 음 58, 길이 16틱, 게이트 16, 음량 238
    .byte $A0,$02                           ; 반복
    .byte $3B,$18,$18,$EE                   ; 음 59, 길이 24틱, 게이트 24, 음량 238
    .byte $3B,$18,$18,$CC                   ; 음 59, 길이 24틱, 게이트 24, 음량 204
    .byte $3B,$18,$18,$BB                   ; 음 59, 길이 24틱, 게이트 24, 음량 187
    .byte $3B,$0C,$0C,$AA                   ; 음 59, 길이 12틱, 게이트 12, 음량 170
    .byte $3A,$0C,$0C,$EE                   ; 음 58, 길이 12틱, 게이트 12, 음량 238
    .byte $A8,$0C                           ; 반복
    .byte $C0,$08                           ; 악기
    .byte $0B,$06,$00,$00                   ; 음 11, 길이 6틱, 게이트 0, 음량 0
    .byte $35,$06,$06,$EE                   ; 음 53, 길이 6틱, 게이트 6, 음량 238
    .byte $31,$06,$06,$EE                   ; 음 49, 길이 6틱, 게이트 6, 음량 238
    .byte $2F,$06,$06,$EE                   ; 음 47, 길이 6틱, 게이트 6, 음량 238
    .byte $31,$06,$06,$EE                   ; 음 49, 길이 6틱, 게이트 6, 음량 238
    .byte $2F,$06,$06,$EE                   ; 음 47, 길이 6틱, 게이트 6, 음량 238
    .byte $2E,$06,$06,$EE                   ; 음 46, 길이 6틱, 게이트 6, 음량 238
    .byte $2A,$06,$06,$EE                   ; 음 42, 길이 6틱, 게이트 6, 음량 238
    .byte $2E,$06,$06,$EE                   ; 음 46, 길이 6틱, 게이트 6, 음량 238
    .byte $2A,$06,$06,$EE                   ; 음 42, 길이 6틱, 게이트 6, 음량 238
    .byte $29,$06,$06,$EE                   ; 음 41, 길이 6틱, 게이트 6, 음량 238
    .byte $25,$06,$06,$EE                   ; 음 37, 길이 6틱, 게이트 6, 음량 238
    .byte $29,$0C,$0C,$EE                   ; 음 41, 길이 12틱, 게이트 12, 음량 238
    .byte $2A,$0C,$0C,$EE                   ; 음 42, 길이 12틱, 게이트 12, 음량 238
    .byte $0B,$06,$00,$00                   ; 음 11, 길이 6틱, 게이트 0, 음량 0
    .byte $35,$06,$06,$EE                   ; 음 53, 길이 6틱, 게이트 6, 음량 238
    .byte $31,$06,$06,$EE                   ; 음 49, 길이 6틱, 게이트 6, 음량 238
    .byte $2F,$06,$06,$EE                   ; 음 47, 길이 6틱, 게이트 6, 음량 238
    .byte $31,$06,$06,$EE                   ; 음 49, 길이 6틱, 게이트 6, 음량 238
    .byte $2F,$06,$06,$EE                   ; 음 47, 길이 6틱, 게이트 6, 음량 238
    .byte $2E,$06,$06,$EE                   ; 음 46, 길이 6틱, 게이트 6, 음량 238
    .byte $2A,$06,$06,$EE                   ; 음 42, 길이 6틱, 게이트 6, 음량 238
    .byte $2A,$04,$04,$EE                   ; 음 42, 길이 4틱, 게이트 4, 음량 238
    .byte $29,$04,$04,$EE                   ; 음 41, 길이 4틱, 게이트 4, 음량 238
    .byte $28,$04,$04,$EE                   ; 음 40, 길이 4틱, 게이트 4, 음량 238
    .byte $25,$04,$04,$EE                   ; 음 37, 길이 4틱, 게이트 4, 음량 238
    .byte $24,$04,$04,$EE                   ; 음 36, 길이 4틱, 게이트 4, 음량 238
    .byte $23,$04,$04,$EE                   ; 음 35, 길이 4틱, 게이트 4, 음량 238
    .byte $23,$04,$04,$EE                   ; 음 35, 길이 4틱, 게이트 4, 음량 238
    .byte $22,$04,$04,$EE                   ; 음 34, 길이 4틱, 게이트 4, 음량 238
    .byte $21,$04,$04,$EE                   ; 음 33, 길이 4틱, 게이트 4, 음량 238
    .byte $1E,$0C,$0C,$EE                   ; 음 30, 길이 12틱, 게이트 12, 음량 238
    .byte $C0,$21                           ; 악기
    .byte $41,$30,$30,$EE                   ; 음 65, 길이 48틱, 게이트 48, 음량 238
    .byte $41,$18,$18,$CC                   ; 음 65, 길이 24틱, 게이트 24, 음량 204
    .byte $41,$18,$18,$BB                   ; 음 65, 길이 24틱, 게이트 24, 음량 187
    .byte $3F,$30,$30,$EE                   ; 음 63, 길이 48틱, 게이트 48, 음량 238
    .byte $3F,$18,$18,$CC                   ; 음 63, 길이 24틱, 게이트 24, 음량 204
    .byte $3F,$18,$18,$BB                   ; 음 63, 길이 24틱, 게이트 24, 음량 187
    .byte $3C,$30,$30,$EE                   ; 음 60, 길이 48틱, 게이트 48, 음량 238
    .byte $3C,$18,$18,$CC                   ; 음 60, 길이 24틱, 게이트 24, 음량 204
    .byte $3C,$18,$18,$BB                   ; 음 60, 길이 24틱, 게이트 24, 음량 187
    .byte $3E,$30,$30,$EE                   ; 음 62, 길이 48틱, 게이트 48, 음량 238
    .byte $3E,$18,$18,$CC                   ; 음 62, 길이 24틱, 게이트 24, 음량 204
    .byte $3E,$18,$18,$BB                   ; 음 62, 길이 24틱, 게이트 24, 음량 187
    .byte $FE                               ; 재시작 위치로 점프
    .byte $10,$B8,$01,$FF                   ; 이곳을 가리키는 소리 헤더가 없다
; 소리 번호 $10–$1F(PSG 효과음)의 헤더 포인터 16개.
snd_song_table_sfx:
    .word song_16,song_17,song_18,song_19,song_20,song_21,song_22,song_23,song_24,song_25,song_26,song_27,song_28,song_29,song_30,song_31; 곡 16–31
; 소리 번호 $1B의 헤더(스트림 포인터 1개와 $0000). 오토바이 등장과 방향 전환[추정]. PSG 채널 4에서 42프레임.
song_27:
    .word song_27_ch0                       ; 채널 스트림 0
    .word $0000                             ; 곡 헤더 끝
; 소리 번호 $15의 헤더(스트림 포인터 1개와 $0000). 무기·오토바이·쇠구슬 등에 플레이어가 맞음. PSG 채널 4에서
; 8프레임.
song_21:
    .word song_21_ch0                       ; 채널 스트림 0
    .word $0000                             ; 곡 헤더 끝
; 소리 번호 $1E의 헤더(스트림 포인터 1개와 $0000). 쌍절곤 휘두름. PSG 채널 4에서 6프레임.
song_30:
    .word song_30_ch0                       ; 채널 스트림 0
    .word $0000                             ; 곡 헤더 끝
; 소리 번호 $1F의 헤더(스트림 포인터 1개와 $0000). 맨손 공격·점프·적의 휘두르기 공용. PSG 채널 4에서 4프레임, 잡음
; 사용.
song_31:
    .word song_31_ch0                       ; 채널 스트림 0
    .word $0000                             ; 곡 헤더 끝
; 소리 번호 $16의 헤더(스트림 포인터 1개와 $0000). 무장 적 상태 11(칼)[추정]의 공격에 맞음. PSG 채널 4에서
; 10프레임.
song_22:
    .word song_22_ch0                       ; 채널 스트림 0
    .word $0000                             ; 곡 헤더 끝
; 소리 번호 $18의 헤더(스트림 포인터 1개와 $0000). 착지·보스 동작 전환. PSG 채널 4에서 5프레임, 잡음 사용.
song_24:
    .word song_24_ch0                       ; 채널 스트림 0
    .word $0000                             ; 곡 헤더 끝
; 소리 번호 $17의 헤더(스트림 포인터 1개와 $0000). 물체를 던짐(객체 $82 생성). PSG 채널 4에서 43프레임, 잡음 사용.
song_23:
    .word song_23_ch0                       ; 채널 스트림 0
    .word $0000                             ; 곡 헤더 끝
; 소리 번호 $19의 헤더(스트림 포인터 1개와 $0000). 권총탄을 무기로 쳐냄[추정]. PSG 채널 4에서 11프레임.
song_25:
    .word song_25_ch0                       ; 채널 스트림 0
    .word $0000                             ; 곡 헤더 끝
; 소리 번호 $1D의 헤더(스트림 포인터 1개와 $0000). 3면 쇠구슬이 돌고 있음(카운터 $30B2 32회 중 처음 2회)[추정].
; PSG 채널 4에서 11프레임.
song_29:
    .word song_29_ch0                       ; 채널 스트림 0
    .word $0000                             ; 곡 헤더 끝
; 소리 번호 $1C의 헤더(스트림 포인터 1개와 $0000). 3면 쇠구슬이 날아가거나 돌아옴[추정]. PSG 채널 4에서 19프레임.
song_28:
    .word song_28_ch0                       ; 채널 스트림 0
    .word $0000                             ; 곡 헤더 끝
; 소리 번호 $1A의 헤더(스트림 포인터 1개와 $0000). 사슬 공격 시작, 2면 보스의 점프 시작[추정]. PSG 채널 4에서
; 6프레임, 잡음 사용.
song_26:
    .word song_26_ch0                       ; 채널 스트림 0
    .word $0000                             ; 곡 헤더 끝
; 소리 번호 $13의 헤더(스트림 포인터 1개와 $0000). 보스 상태 핸들러에서 애니가 일정 값에 이른 때(쓰러짐·격파
; 뒤)[추정]. PSG 채널 4에서 40프레임.
song_19:
    .word song_19_ch0                       ; 채널 스트림 0
    .word $0000                             ; 곡 헤더 끝
; 소리 번호 $11의 헤더(스트림 포인터 1개와 $0000). 타이틀에서 RUN을 누름. PSG 채널 4에서 39프레임.
song_17:
    .word song_17_ch0                       ; 채널 스트림 0
    .word $0000                             ; 곡 헤더 끝
; 소리 번호 $12의 헤더(스트림 포인터 1개와 $0000). 면 클리어 뒤 남은 체력을 점수로 바꾸는 소리. PSG 채널 4에서
; 4프레임.
song_18:
    .word song_18_ch0                       ; 채널 스트림 0
    .word $0000                             ; 곡 헤더 끝
; 소리 번호 $14의 헤더(스트림 포인터 1개와 $0000). 남은 시간이 10 미만일 때 1초마다의 경고. PSG 채널 4에서
; 22프레임.
song_20:
    .word song_20_ch0                       ; 채널 스트림 0
    .word $0000                             ; 곡 헤더 끝
; 소리 번호 $10의 헤더(스트림 포인터 1개와 $0000). 1UP(점수 보너스 목숨). PSG 채널 4에서 41프레임.
song_16:
    .word song_16_ch0                       ; 채널 스트림 0
    .word $0000                             ; 곡 헤더 끝
; 소리 번호 $1B의 스트림 0. PSG 채널 4, 한 바퀴 42틱, 끝에서 정지. 악기 3.
song_27_ch0:
    .byte $B0,$FD                           ; 효과 없음
    .byte $C0,$03                           ; 악기
    .byte $0B,$02,$02,$FF                   ; 음 11, 길이 2틱, 게이트 2, 음량 255
    .byte $0E,$01,$02,$FF                   ; 음 14, 길이 1틱, 게이트 2, 음량 255
    .byte $17,$02,$02,$FF                   ; 음 23, 길이 2틱, 게이트 2, 음량 255
    .byte $0B,$02,$02,$FF                   ; 음 11, 길이 2틱, 게이트 2, 음량 255
    .byte $06,$02,$01,$FF                   ; 음 6, 길이 2틱, 게이트 1, 음량 255
    .byte $2D,$03,$07,$FF                   ; 음 45, 길이 3틱, 게이트 7, 음량 255
    .byte $29,$03,$07,$FF                   ; 음 41, 길이 3틱, 게이트 7, 음량 255
    .byte $28,$03,$06,$EE                   ; 음 40, 길이 3틱, 게이트 6, 음량 238
    .byte $27,$03,$06,$DD                   ; 음 39, 길이 3틱, 게이트 6, 음량 221
    .byte $26,$03,$06,$CC                   ; 음 38, 길이 3틱, 게이트 6, 음량 204
    .byte $25,$03,$06,$BB                   ; 음 37, 길이 3틱, 게이트 6, 음량 187
    .byte $24,$03,$06,$AA                   ; 음 36, 길이 3틱, 게이트 6, 음량 170
    .byte $23,$03,$06,$99                   ; 음 35, 길이 3틱, 게이트 6, 음량 153
    .byte $22,$03,$06,$88                   ; 음 34, 길이 3틱, 게이트 6, 음량 136
    .byte $21,$03,$06,$77                   ; 음 33, 길이 3틱, 게이트 6, 음량 119
    .byte $20,$03,$02,$66                   ; 음 32, 길이 3틱, 게이트 2, 음량 102
    .byte $FF                               ; 끝
; 소리 번호 $15의 스트림 0. PSG 채널 4, 한 바퀴 8틱, 끝에서 정지. 악기 41,44.
song_21_ch0:
    .byte $B0,$FD                           ; 효과 없음
    .byte $C0,$29                           ; 악기
    .byte $2C,$01,$01,$FF                   ; 음 44, 길이 1틱, 게이트 1, 음량 255
    .byte $22,$01,$01,$FF                   ; 음 34, 길이 1틱, 게이트 1, 음량 255
    .byte $18,$03,$01,$FF                   ; 음 24, 길이 3틱, 게이트 1, 음량 255
    .byte $C0,$2C                           ; 악기
    .byte $22,$01,$01,$FF                   ; 음 34, 길이 1틱, 게이트 1, 음량 255
    .byte $2B,$01,$01,$FF                   ; 음 43, 길이 1틱, 게이트 1, 음량 255
    .byte $22,$01,$01,$FF                   ; 음 34, 길이 1틱, 게이트 1, 음량 255
    .byte $B0,$01                           ; 효과 없음
    .byte $FF                               ; 끝
; 소리 번호 $1E의 스트림 0. PSG 채널 4, 한 바퀴 6틱, 끝에서 정지. 악기 10.
song_30_ch0:
    .byte $B0,$FD                           ; 효과 없음
    .byte $C0,$0A                           ; 악기
    .byte $32,$01,$01,$AA                   ; 음 50, 길이 1틱, 게이트 1, 음량 170
    .byte $36,$01,$01,$BB                   ; 음 54, 길이 1틱, 게이트 1, 음량 187
    .byte $38,$01,$01,$BB                   ; 음 56, 길이 1틱, 게이트 1, 음량 187
    .byte $3E,$01,$01,$CC                   ; 음 62, 길이 1틱, 게이트 1, 음량 204
    .byte $3B,$01,$01,$AA                   ; 음 59, 길이 1틱, 게이트 1, 음량 170
    .byte $38,$01,$01,$88                   ; 음 56, 길이 1틱, 게이트 1, 음량 136
    .byte $FF                               ; 끝
; 소리 번호 $1F의 스트림 0. PSG 채널 4, 한 바퀴 4틱, 끝에서 정지. 악기 4. 잡음 모드 사용.
song_31_ch0:
    .byte $B0,$FD                           ; 효과 없음
    .byte $C0,$04                           ; 악기
    .byte $98,$00                           ; 잡음 모드
    .byte $1F,$01,$01,$99                   ; 음 31, 길이 1틱, 게이트 1, 음량 153
    .byte $1E,$01,$01,$BB                   ; 음 30, 길이 1틱, 게이트 1, 음량 187
    .byte $1D,$01,$01,$99                   ; 음 29, 길이 1틱, 게이트 1, 음량 153
    .byte $1C,$01,$01,$77                   ; 음 28, 길이 1틱, 게이트 1, 음량 119
    .byte $FF                               ; 끝
; 소리 번호 $16의 스트림 0. PSG 채널 4, 한 바퀴 10틱, 끝에서 정지. 악기 3,29,38.
song_22_ch0:
    .byte $B0,$FD                           ; 효과 없음
    .byte $C0,$1D                           ; 악기
    .byte $25,$01,$01,$FF                   ; 음 37, 길이 1틱, 게이트 1, 음량 255
    .byte $07,$01,$01,$FF                   ; 음 7, 길이 1틱, 게이트 1, 음량 255
    .byte $C0,$26                           ; 악기
    .byte $2A,$01,$01,$FF                   ; 음 42, 길이 1틱, 게이트 1, 음량 255
    .byte $11,$01,$01,$FF                   ; 음 17, 길이 1틱, 게이트 1, 음량 255
    .byte $C0,$03                           ; 악기
    .byte $34,$01,$02,$FF                   ; 음 52, 길이 1틱, 게이트 2, 음량 255
    .byte $2E,$01,$02,$FF                   ; 음 46, 길이 1틱, 게이트 2, 음량 255
    .byte $1C,$01,$02,$FF                   ; 음 28, 길이 1틱, 게이트 2, 음량 255
    .byte $19,$01,$02,$FF                   ; 음 25, 길이 1틱, 게이트 2, 음량 255
    .byte $0F,$01,$02,$FF                   ; 음 15, 길이 1틱, 게이트 2, 음량 255
    .byte $14,$01,$01,$FF                   ; 음 20, 길이 1틱, 게이트 1, 음량 255
    .byte $FF                               ; 끝
; 소리 번호 $18의 스트림 0. PSG 채널 4, 한 바퀴 5틱, 끝에서 정지. 악기 22. 잡음 모드 사용.
song_24_ch0:
    .byte $B0,$FD                           ; 효과 없음
    .byte $C0,$16                           ; 악기
    .byte $98,$00                           ; 잡음 모드
    .byte $1F,$01,$02,$AA                   ; 음 31, 길이 1틱, 게이트 2, 음량 170
    .byte $19,$01,$02,$CC                   ; 음 25, 길이 1틱, 게이트 2, 음량 204
    .byte $14,$01,$02,$00                   ; 음 20, 길이 1틱, 게이트 2, 음량 0
    .byte $0F,$02,$02,$FF                   ; 음 15, 길이 2틱, 게이트 2, 음량 255
    .byte $FF                               ; 끝
; 소리 번호 $17의 스트림 0. PSG 채널 4, 한 바퀴 43틱, 끝에서 정지. 악기 0,2,41,44. 잡음 모드 사용.
song_23_ch0:
    .byte $B0,$FD                           ; 효과 없음
    .byte $C0,$00                           ; 악기
    .byte $98,$00                           ; 잡음 모드
    .byte $09,$01,$01,$EE                   ; 음 9, 길이 1틱, 게이트 1, 음량 238
    .byte $C0,$29                           ; 악기
    .byte $1D,$01,$04,$EE                   ; 음 29, 길이 1틱, 게이트 4, 음량 238
    .byte $1B,$01,$04,$EE                   ; 음 27, 길이 1틱, 게이트 4, 음량 238
    .byte $1C,$01,$04,$EE                   ; 음 28, 길이 1틱, 게이트 4, 음량 238
    .byte $1A,$01,$04,$EE                   ; 음 26, 길이 1틱, 게이트 4, 음량 238
    .byte $1B,$01,$01,$EE                   ; 음 27, 길이 1틱, 게이트 1, 음량 238
    .byte $C0,$02                           ; 악기
    .byte $1D,$01,$03,$EE                   ; 음 29, 길이 1틱, 게이트 3, 음량 238
    .byte $17,$01,$03,$EE                   ; 음 23, 길이 1틱, 게이트 3, 음량 238
    .byte $15,$01,$01,$EE                   ; 음 21, 길이 1틱, 게이트 1, 음량 238
    .byte $C0,$2C                           ; 악기
    .byte $39,$01,$02,$EE                   ; 음 57, 길이 1틱, 게이트 2, 음량 238
    .byte $35,$02,$02,$EE                   ; 음 53, 길이 2틱, 게이트 2, 음량 238
    .byte $36,$01,$02,$EE                   ; 음 54, 길이 1틱, 게이트 2, 음량 238
    .byte $33,$02,$02,$EE                   ; 음 51, 길이 2틱, 게이트 2, 음량 238
    .byte $34,$01,$02,$EE                   ; 음 52, 길이 1틱, 게이트 2, 음량 238
    .byte $31,$02,$02,$EE                   ; 음 49, 길이 2틱, 게이트 2, 음량 238
    .byte $30,$01,$02,$EE                   ; 음 48, 길이 1틱, 게이트 2, 음량 238
    .byte $2D,$02,$02,$EE                   ; 음 45, 길이 2틱, 게이트 2, 음량 238
    .byte $2B,$01,$02,$EE                   ; 음 43, 길이 1틱, 게이트 2, 음량 238
    .byte $29,$02,$02,$EE                   ; 음 41, 길이 2틱, 게이트 2, 음량 238
    .byte $27,$01,$02,$EE                   ; 음 39, 길이 1틱, 게이트 2, 음량 238
    .byte $26,$02,$03,$EE                   ; 음 38, 길이 2틱, 게이트 3, 음량 238
    .byte $25,$02,$03,$EE                   ; 음 37, 길이 2틱, 게이트 3, 음량 238
    .byte $24,$02,$03,$EE                   ; 음 36, 길이 2틱, 게이트 3, 음량 238
    .byte $23,$03,$04,$EE                   ; 음 35, 길이 3틱, 게이트 4, 음량 238
    .byte $22,$03,$04,$EE                   ; 음 34, 길이 3틱, 게이트 4, 음량 238
    .byte $21,$03,$04,$EE                   ; 음 33, 길이 3틱, 게이트 4, 음량 238
    .byte $20,$03,$03,$EE                   ; 음 32, 길이 3틱, 게이트 3, 음량 238
    .byte $FF                               ; 끝
; 소리 번호 $19의 스트림 0. PSG 채널 4, 한 바퀴 11틱, 끝에서 정지. 악기 31.
song_25_ch0:
    .byte $B0,$FD                           ; 효과 없음
    .byte $C0,$1F                           ; 악기
    .byte $4E,$02,$03,$FF                   ; 음 78, 길이 2틱, 게이트 3, 음량 255
    .byte $44,$02,$02,$FF                   ; 음 68, 길이 2틱, 게이트 2, 음량 255
    .byte $4E,$07,$07,$FF                   ; 음 78, 길이 7틱, 게이트 7, 음량 255
    .byte $FF                               ; 끝
; 소리 번호 $1D의 스트림 0. PSG 채널 4, 한 바퀴 11틱, 끝에서 정지. 악기 30.
song_29_ch0:
    .byte $B0,$FD                           ; 효과 없음
    .byte $C0,$1E                           ; 악기
    .byte $2B,$01,$02,$DD                   ; 음 43, 길이 1틱, 게이트 2, 음량 221
    .byte $2C,$01,$02,$EE                   ; 음 44, 길이 1틱, 게이트 2, 음량 238
    .byte $2D,$01,$02,$FF                   ; 음 45, 길이 1틱, 게이트 2, 음량 255
    .byte $2E,$01,$02,$FF                   ; 음 46, 길이 1틱, 게이트 2, 음량 255
    .byte $2D,$02,$03,$FF                   ; 음 45, 길이 2틱, 게이트 3, 음량 255
    .byte $2C,$02,$03,$EE                   ; 음 44, 길이 2틱, 게이트 3, 음량 238
    .byte $2B,$03,$03,$DD                   ; 음 43, 길이 3틱, 게이트 3, 음량 221
    .byte $FF                               ; 끝
; 소리 번호 $1C의 스트림 0. PSG 채널 4, 한 바퀴 19틱, 끝에서 정지. 악기 30.
song_28_ch0:
    .byte $B0,$FD                           ; 효과 없음
    .byte $C0,$1E                           ; 악기
    .byte $2D,$01,$02,$FF                   ; 음 45, 길이 1틱, 게이트 2, 음량 255
    .byte $2C,$01,$02,$FF                   ; 음 44, 길이 1틱, 게이트 2, 음량 255
    .byte $2B,$01,$02,$FF                   ; 음 43, 길이 1틱, 게이트 2, 음량 255
    .byte $2A,$01,$02,$FF                   ; 음 42, 길이 1틱, 게이트 2, 음량 255
    .byte $29,$01,$02,$FF                   ; 음 41, 길이 1틱, 게이트 2, 음량 255
    .byte $28,$01,$02,$FF                   ; 음 40, 길이 1틱, 게이트 2, 음량 255
    .byte $27,$01,$02,$FF                   ; 음 39, 길이 1틱, 게이트 2, 음량 255
    .byte $26,$01,$02,$FF                   ; 음 38, 길이 1틱, 게이트 2, 음량 255
    .byte $25,$01,$02,$FF                   ; 음 37, 길이 1틱, 게이트 2, 음량 255
    .byte $24,$01,$02,$FF                   ; 음 36, 길이 1틱, 게이트 2, 음량 255
    .byte $23,$01,$02,$FF                   ; 음 35, 길이 1틱, 게이트 2, 음량 255
    .byte $22,$01,$02,$FF                   ; 음 34, 길이 1틱, 게이트 2, 음량 255
    .byte $21,$01,$02,$FF                   ; 음 33, 길이 1틱, 게이트 2, 음량 255
    .byte $20,$01,$02,$FF                   ; 음 32, 길이 1틱, 게이트 2, 음량 255
    .byte $1F,$01,$02,$FF                   ; 음 31, 길이 1틱, 게이트 2, 음량 255
    .byte $1E,$01,$02,$FF                   ; 음 30, 길이 1틱, 게이트 2, 음량 255
    .byte $1D,$01,$02,$FF                   ; 음 29, 길이 1틱, 게이트 2, 음량 255
    .byte $1C,$01,$02,$FF                   ; 음 28, 길이 1틱, 게이트 2, 음량 255
    .byte $1B,$01,$01,$FF                   ; 음 27, 길이 1틱, 게이트 1, 음량 255
    .byte $FF                               ; 끝
; 소리 번호 $1A의 스트림 0. PSG 채널 4, 한 바퀴 6틱, 끝에서 정지. 악기 24. 잡음 모드 사용.
song_26_ch0:
    .byte $B0,$FD                           ; 효과 없음
    .byte $C0,$18                           ; 악기
    .byte $98,$00                           ; 잡음 모드
    .byte $40,$01,$01,$DD                   ; 음 64, 길이 1틱, 게이트 1, 음량 221
    .byte $44,$01,$01,$EE                   ; 음 68, 길이 1틱, 게이트 1, 음량 238
    .byte $32,$01,$01,$FF                   ; 음 50, 길이 1틱, 게이트 1, 음량 255
    .byte $2E,$01,$01,$FF                   ; 음 46, 길이 1틱, 게이트 1, 음량 255
    .byte $2A,$01,$01,$DD                   ; 음 42, 길이 1틱, 게이트 1, 음량 221
    .byte $21,$01,$01,$CC                   ; 음 33, 길이 1틱, 게이트 1, 음량 204
    .byte $FF                               ; 끝
; 소리 번호 $13의 스트림 0. PSG 채널 4, 한 바퀴 40틱, 끝에서 정지. 악기 11,38.
song_19_ch0:
    .byte $B0,$FD                           ; 효과 없음
    .byte $C0,$0B                           ; 악기
    .byte $29,$02,$02,$FF                   ; 음 41, 길이 2틱, 게이트 2, 음량 255
    .byte $1F,$02,$02,$FF                   ; 음 31, 길이 2틱, 게이트 2, 음량 255
    .byte $0E,$04,$01,$FF                   ; 음 14, 길이 4틱, 게이트 1, 음량 255
    .byte $C0,$26                           ; 악기
    .byte $13,$02,$02,$FF                   ; 음 19, 길이 2틱, 게이트 2, 음량 255
    .byte $11,$02,$02,$FF                   ; 음 17, 길이 2틱, 게이트 2, 음량 255
    .byte $0E,$02,$02,$FF                   ; 음 14, 길이 2틱, 게이트 2, 음량 255
    .byte $0C,$02,$02,$FF                   ; 음 12, 길이 2틱, 게이트 2, 음량 255
    .byte $11,$02,$04,$DD                   ; 음 17, 길이 2틱, 게이트 4, 음량 221
    .byte $0F,$02,$04,$DD                   ; 음 15, 길이 2틱, 게이트 4, 음량 221
    .byte $0C,$02,$04,$DD                   ; 음 12, 길이 2틱, 게이트 4, 음량 221
    .byte $07,$02,$02,$DD                   ; 음 7, 길이 2틱, 게이트 2, 음량 221
    .byte $05,$02,$04,$CC                   ; 음 5, 길이 2틱, 게이트 4, 음량 204
    .byte $0F,$02,$04,$CC                   ; 음 15, 길이 2틱, 게이트 4, 음량 204
    .byte $0C,$02,$04,$CC                   ; 음 12, 길이 2틱, 게이트 4, 음량 204
    .byte $07,$02,$02,$CC                   ; 음 7, 길이 2틱, 게이트 2, 음량 204
    .byte $11,$02,$04,$BB                   ; 음 17, 길이 2틱, 게이트 4, 음량 187
    .byte $0F,$02,$04,$BB                   ; 음 15, 길이 2틱, 게이트 4, 음량 187
    .byte $0C,$02,$04,$BB                   ; 음 12, 길이 2틱, 게이트 4, 음량 187
    .byte $07,$02,$02,$BB                   ; 음 7, 길이 2틱, 게이트 2, 음량 187
    .byte $FF                               ; 끝
; 소리 번호 $11의 스트림 0. PSG 채널 4, 한 바퀴 39틱, 끝에서 정지. 악기 46.
song_17_ch0:
    .byte $B0,$FD                           ; 효과 없음
    .byte $C0,$2E                           ; 악기
    .byte $24,$03,$03,$FF                   ; 음 36, 길이 3틱, 게이트 3, 음량 255
    .byte $2E,$03,$03,$FF                   ; 음 46, 길이 3틱, 게이트 3, 음량 255
    .byte $38,$03,$03,$FF                   ; 음 56, 길이 3틱, 게이트 3, 음량 255
    .byte $38,$02,$05,$FF                   ; 음 56, 길이 2틱, 게이트 5, 음량 255
    .byte $2D,$02,$01,$FF                   ; 음 45, 길이 2틱, 게이트 1, 음량 255
    .byte $36,$02,$05,$EE                   ; 음 54, 길이 2틱, 게이트 5, 음량 238
    .byte $2B,$02,$01,$EE                   ; 음 43, 길이 2틱, 게이트 1, 음량 238
    .byte $34,$02,$05,$DD                   ; 음 52, 길이 2틱, 게이트 5, 음량 221
    .byte $29,$02,$01,$DD                   ; 음 41, 길이 2틱, 게이트 1, 음량 221
    .byte $32,$02,$05,$CC                   ; 음 50, 길이 2틱, 게이트 5, 음량 204
    .byte $21,$02,$01,$CC                   ; 음 33, 길이 2틱, 게이트 1, 음량 204
    .byte $30,$02,$05,$BB                   ; 음 48, 길이 2틱, 게이트 5, 음량 187
    .byte $25,$02,$01,$BB                   ; 음 37, 길이 2틱, 게이트 1, 음량 187
    .byte $2E,$02,$05,$AA                   ; 음 46, 길이 2틱, 게이트 5, 음량 170
    .byte $23,$02,$01,$AA                   ; 음 35, 길이 2틱, 게이트 1, 음량 170
    .byte $2C,$02,$05,$99                   ; 음 44, 길이 2틱, 게이트 5, 음량 153
    .byte $21,$02,$01,$99                   ; 음 33, 길이 2틱, 게이트 1, 음량 153
    .byte $2A,$02,$05,$88                   ; 음 42, 길이 2틱, 게이트 5, 음량 136
    .byte $FF                               ; 끝
; 소리 번호 $12의 스트림 0. PSG 채널 4, 한 바퀴 4틱, 끝에서 정지. 악기 19.
song_18_ch0:
    .byte $B0,$FD                           ; 효과 없음
    .byte $C0,$13                           ; 악기
    .byte $41,$02,$01,$FF                   ; 음 65, 길이 2틱, 게이트 1, 음량 255
    .byte $46,$02,$01,$FF                   ; 음 70, 길이 2틱, 게이트 1, 음량 255
    .byte $FF                               ; 끝
; 소리 번호 $14의 스트림 0. PSG 채널 4, 한 바퀴 22틱, 끝에서 정지. 악기 19.
song_20_ch0:
    .byte $B0,$FD                           ; 효과 없음
    .byte $C0,$13                           ; 악기
    .byte $A0,$05                           ; 반복
    .byte $3D,$02,$0C,$FF                   ; 음 61, 길이 2틱, 게이트 12, 음량 255
    .byte $38,$02,$02,$FF                   ; 음 56, 길이 2틱, 게이트 2, 음량 255
    .byte $A8,$08                           ; 반복
    .byte $3D,$02,$02,$FF                   ; 음 61, 길이 2틱, 게이트 2, 음량 255
    .byte $FF                               ; 끝
; 소리 번호 $10의 스트림 0. PSG 채널 4, 한 바퀴 41틱, 끝에서 정지. 악기 17.
song_16_ch0:
    .byte $B0,$FD                           ; 효과 없음
    .byte $C0,$11                           ; 악기
    .byte $42,$04,$04,$EE                   ; 음 66, 길이 4틱, 게이트 4, 음량 238
    .byte $3F,$04,$04,$EE                   ; 음 63, 길이 4틱, 게이트 4, 음량 238
    .byte $3D,$04,$04,$EE                   ; 음 61, 길이 4틱, 게이트 4, 음량 238
    .byte $3A,$04,$04,$EE                   ; 음 58, 길이 4틱, 게이트 4, 음량 238
    .byte $3F,$04,$04,$EE                   ; 음 63, 길이 4틱, 게이트 4, 음량 238
    .byte $42,$04,$04,$EE                   ; 음 66, 길이 4틱, 게이트 4, 음량 238
    .byte $46,$04,$04,$EE                   ; 음 70, 길이 4틱, 게이트 4, 음량 238
    .byte $3F,$04,$04,$AA                   ; 음 63, 길이 4틱, 게이트 4, 음량 170
    .byte $42,$04,$04,$AA                   ; 음 66, 길이 4틱, 게이트 4, 음량 170
    .byte $46,$05,$05,$AA                   ; 음 70, 길이 5틱, 게이트 5, 음량 170
    .byte $FF                               ; 끝

; 소리 번호 $20 이상
; 소리 번호 $20–$2B의 PCM 포인터 12개(뱅크 $09를 $4000에 둔 주소).
pcm_table:
    .word pcm_00,pcm_01,pcm_02,pcm_03,pcm_04,pcm_05,pcm_06,pcm_07,pcm_08,pcm_09,pcm_10,pcm_11; PCM 샘플 포인터(뱅크 $09–$0A, $4000 창)
    ; -- 실행 중 읽힌 적 없는 바이트: $9F6D, 147바이트
    .res 147, $FF
