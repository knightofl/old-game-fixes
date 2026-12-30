; bank00: ROM 파일 0x00000-0x01FFF, CPU 주소 $E000부터 배치
.segment "BANK00"
.org $E000

; ==== ROM 파일 뱅크 $00 (0x00000) ====

; 대기 중인 팔레트 버퍼를 VCE로 한 묶음만 전송한다. palette_bg_pending이면 배경 256색(CTA $000), 아니면
; palette_spr_pending이면 스프라이트 256색(CTA $100)을 TIA $200바이트로 보내고 플래그를 0으로 한다.
vce_upload_pending:
    lda palette_bg_pending                      ; E000 AD D8 22         | palette_bg_pending: 0이 아니면 배경 팔레트 전송 대기
    beq L_00_E016                               ; E003 F0 11            | palette_bg_pending = 0이면 → L_00_E016
    stz VCE_CTA_LO                              ; E005 9C 02 04         | VCE_CTA_LO: 색 번호 하위
    stz VCE_CTA_HI                              ; E008 9C 03 04         | VCE_CTA_HI: 색 번호 상위
L_00_E00B:
    tia palette_bg_buf, VCE_CTW_LO, $0200       ; E00B E3 DA 22 04 04 00 02 | palette_bg_buf: 배경 팔레트 버퍼(256색, 512바이트)
    stz palette_bg_pending                      ; E012 9C D8 22
    rts                                         ; E015 60

L_00_E016:
    lda palette_spr_pending                     ; E016 AD D9 22         | palette_spr_pending: 0이 아니면 스프라이트 팔레트 전송 대기
    bne L_00_E01C                               ; E019 D0 01            | palette_spr_pending ≠ 0이면 → L_00_E01C
    rts                                         ; E01B 60

L_00_E01C:
    stz VCE_CTA_LO                              ; E01C 9C 02 04
    lda #$01                                    ; E01F A9 01
    sta VCE_CTA_HI                              ; E021 8D 03 04
    tia palette_spr_buf, VCE_CTW_LO, $0200      ; E024 E3 DA 24 04 04 00 02 | palette_spr_buf: 스프라이트 팔레트 버퍼(256색, 512바이트)
    stz palette_spr_pending                     ; E02B 9C D9 22
    rts                                         ; E02E 60


; 이번 프레임에 요청된 동적 스프라이트 패턴($2217 목록, 개수 $2F)을 VRAM에 복사한다.
; $2215 bit0이 0이면 VRAM $4000, 1이면 $4C00에 쓰는 이중 버퍼이고 각 최대 $30(48)개다.
; 패턴 번호 N의 원본은 N*96바이트, 뱅크 $0D+(N*96>>13)이며 16x16 한 개당 48워드(3플레인)만 보내고 64워드씩
; 전진한다. RAM $2200에 복사한 TIA 코드를 쓴다.
dyn_sprites_upload:
    lda sprite_buffer_frame                     ; E02F AD 15 22         | sprite_buffer_frame: 프레임 카운터
    and #$01                                    ; E032 29 01
    bne L_00_E04E                               ; E034 D0 18            | 비트가 켜져 있으면 → L_00_E04E
    lda dyn_sprite_count                        ; E036 A5 2F            | dyn_sprite_count: 동적 패턴 요청 수
    bne L_00_E03B                               ; E038 D0 01            | dyn_sprite_count ≠ 0이면 → L_00_E03B
    rts                                         ; E03A 60

L_00_E03B:
    cmp #$31                                    ; E03B C9 31
    bcc L_00_E043                               ; E03D 90 04            | A < $31이면 → L_00_E043
    lda #$30                                    ; E03F A9 30 [ghidra]
    sta dyn_sprite_count                        ; E041 85 2F [ghidra]
L_00_E043:
    lda #$00                                    ; E043 A9 00
    sta $24                                     ; E045 85 24
    lda #$40                                    ; E047 A9 40
    sta $25                                     ; E049 85 25
    cly                                         ; E04B C2
    bra L_00_E068                               ; E04C 80 1A

L_00_E04E:
    lda dyn_sprite_count                        ; E04E A5 2F
    sec                                         ; E050 38
    sbc #$30                                    ; E051 E9 30
    bne L_00_E056                               ; E053 D0 01
    rts                                         ; E055 60

L_00_E056:
    cmp #$31                                    ; E056 C9 31
    bcc L_00_E05C                               ; E058 90 02            | A < $31이면 → L_00_E05C
    lda #$30                                    ; E05A A9 30 [ghidra]
L_00_E05C:
    sta dyn_sprite_count                        ; E05C 85 2F
    lda #$00                                    ; E05E A9 00
    sta $24                                     ; E060 85 24
    lda #$4C                                    ; E062 A9 4C
    sta $25                                     ; E064 85 25
    ldy #$60                                    ; E066 A0 60
L_00_E068:
    tii vram_copy_template, $2200, $0008        ; E068 73 0A E1 00 22 08 00
L_00_E06F:
    lda #$00                                    ; E06F A9 00
    sta irq_vdc_ar                              ; E071 85 02            | irq_vdc_ar: VBlank 논리가 고른 VDC 레지스터 번호 사본
    sta a:VDC_AR                                ; E073 8D 00 00         | VDC_AR: 쓰기=레지스터 선택, 읽기=상태
    lda $24                                     ; E076 A5 24
    sta a:VDC_DL                                ; E078 8D 02 00         | VDC_DL: VDC 데이터 하위
    lda $25                                     ; E07B A5 25
    sta a:VDC_DH                                ; E07D 8D 03 00         | VDC_DH: VDC 데이터 상위
    lda #$02                                    ; E080 A9 02
    sta irq_vdc_ar                              ; E082 85 02
    sta a:VDC_AR                                ; E084 8D 00 00
    phy                                         ; E087 5A
    lda dyn_sprite_list,y                       ; E088 B9 17 22         | dyn_sprite_list: 동적 패턴 번호 목록(항목 2바이트, 두 버퍼 각 48개)
    sta $17                                     ; E08B 85 17
    lda $2218,y                                 ; E08D B9 18 22
    sta $18                                     ; E090 85 18
    stz $16                                     ; E092 64 16
    lsr $18                                     ; E094 46 18
    ror $17                                     ; E096 66 17
    ror $16                                     ; E098 66 16
    lsr $18                                     ; E09A 46 18
    ror $17                                     ; E09C 66 17
    ror $16                                     ; E09E 66 16
    lda $16                                     ; E0A0 A5 16
    sta $19                                     ; E0A2 85 19
    lda $17                                     ; E0A4 A5 17
    sta $1A                                     ; E0A6 85 1A
    lda $18                                     ; E0A8 A5 18
    sta $1B                                     ; E0AA 85 1B
    lsr $18                                     ; E0AC 46 18
    ror $17                                     ; E0AE 66 17
    ror $16                                     ; E0B0 66 16
    clc                                         ; E0B2 18
    lda $19                                     ; E0B3 A5 19
    adc $16                                     ; E0B5 65 16
    sta $16                                     ; E0B7 85 16
    lda $1A                                     ; E0B9 A5 1A
    adc $17                                     ; E0BB 65 17
    sta $17                                     ; E0BD 85 17
    lda $1B                                     ; E0BF A5 1B
    adc $18                                     ; E0C1 65 18
    sta $18                                     ; E0C3 85 18
    lda $17                                     ; E0C5 A5 17
    sta $1C                                     ; E0C7 85 1C
    lda $18                                     ; E0C9 A5 18
    rol $1C                                     ; E0CB 26 1C
    rol a                                       ; E0CD 2A
    rol $1C                                     ; E0CE 26 1C
    rol a                                       ; E0D0 2A
    rol $1C                                     ; E0D1 26 1C
    rol a                                       ; E0D3 2A
    and #$1F                                    ; E0D4 29 1F
    clc                                         ; E0D6 18
    adc #$0D                                    ; E0D7 69 0D
    tam #$20                                    ; E0D9 53 20
    inc a                                       ; E0DB 1A
    tam #$40                                    ; E0DC 53 40
    lda $17                                     ; E0DE A5 17
    and #$1F                                    ; E0E0 29 1F
    ora #$A0                                    ; E0E2 09 A0
    sta $17                                     ; E0E4 85 17
    lda $16                                     ; E0E6 A5 16
    sta $2201                                   ; E0E8 8D 01 22
    lda $17                                     ; E0EB A5 17
    sta $2202                                   ; E0ED 8D 02 22
    jsr $2200                                   ; E0F0 20 00 22
    lda $24                                     ; E0F3 A5 24
    clc                                         ; E0F5 18
    adc #$40                                    ; E0F6 69 40
    sta $24                                     ; E0F8 85 24
    cla                                         ; E0FA 62
    adc $25                                     ; E0FB 65 25
    sta $25                                     ; E0FD 85 25
    ply                                         ; E0FF 7A
    iny                                         ; E100 C8
    iny                                         ; E101 C8
    dec dyn_sprite_count                        ; E102 C6 2F
    beq L_00_E109                               ; E104 F0 03            | dyn_sprite_count 감소 결과가 0이면 → L_00_E109
    jmp L_00_E06F                               ; E106 4C 6F E0

L_00_E109:
    rts                                         ; E109 60


; dyn_sprites_upload가 $2200(8바이트)으로 복사해 원본 주소만 바꿔 실행하는 TIA 코드 원형(길이 $60, 목적지 VDC
; 데이터) + RTS.
vram_copy_template:
    tia VDC_AR, VDC_DL, $0060                   ; E10A E3 00 00 02 00 60 00 [orphan] | VDC_AR: 쓰기=레지스터 선택, 읽기=상태
    rts                                         ; E111 60 [orphan]


; 깜빡이는 문구 객체 $62를 만든다. A=토글 간격(프레임), $22/$23=텍스트 스크립트 주소. 자식의 obj_hit_latch=간격,
; obj_state=다음 동작 시각(루트 프레임 카운터 하위 바이트).
spawn_blink_text:
    pha                                         ; E112 48
    lda #$62                                    ; E113 A9 62
    bra L_00_E11A                               ; E115 80 03


; 한 글자씩 찍는 문구 객체 $63을 만든다. A=글자 간격(프레임), $22/$23=텍스트 스크립트 주소. 필드 초기화는
; spawn_blink_text와 같다.
spawn_typewriter_text:
    pha                                         ; E117 48
    lda #$63                                    ; E118 A9 63
L_00_E11A:
    jsr obj_spawn                               ; E11A 20 DB E4         | A=객체 번호, $22/$23=인자(obj_param0/1)
    ldy obj_result_slot                         ; E11D AC 0B 22         | obj_result_slot: obj_spawn이 만든 자식 또는 obj_get_ancestor가 찾은 조상의 슬롯 번호
    pla                                         ; E120 68
    sta obj_hit_latch,y                         ; E121 99 40 2D         | obj_hit_latch: 다른 객체(Y)의 값. bit0 내 공격 적중, bit1 맞음, bit2 보스 HP 0, bit3 벽, bit4 y…
    sta $26                                     ; E124 85 26
    lda obj_anim_speed                          ; E126 AD 83 2C         | obj_anim_speed: 애니 속도 마스크
    clc                                         ; E129 18
    adc $26                                     ; E12A 65 26
    sta obj_state,y                             ; E12C 99 01 2D         | obj_state: 다른 객체(Y)의 값. 상태 번호
    rts                                         ; E12F 60


; 프레임 카운터 3개를 1씩 올린다: $2702, 슬롯 0의 obj_anim_speed($2C83), $2215.
; $2703과 $2CC2에는 각각 0→1로 바뀐 비트((old^new)&new)를 저장한다. $2703·$2CC2를 읽는 코드는 찾지 못했다.
frame_counters_tick:
    lda frame_counter                           ; E130 AD 02 27         | frame_counter: 프레임 카운터
    inc frame_counter                           ; E133 EE 02 27
    eor frame_counter                           ; E136 4D 02 27
    and frame_counter                           ; E139 2D 02 27
    sta frame_counter_rise                      ; E13C 8D 03 27         | frame_counter_rise: $2702에서 0→1로 바뀐 비트
    lda obj_anim_speed                          ; E13F AD 83 2C         | obj_anim_speed: 애니 속도 마스크
    inc obj_anim_speed                          ; E142 EE 83 2C
    eor obj_anim_speed                          ; E145 4D 83 2C
    sta obj_anim_count                          ; E148 8D C2 2C         | obj_anim_count: 애니 카운터
    inc sprite_buffer_frame                     ; E14B EE 15 22         | sprite_buffer_frame: 프레임 카운터
    rts                                         ; E14E 60


; 로고가 끝났고($22D7≠0) 게임 중이 아닐 때($2708=0) RUN이 새로 눌리면 $2708=8로 하고 루트 객체를 $09(타이틀
; 대기)로 바꾼다. 타이틀 인트로와 데모를 건너뛰는 처리다.
attract_check_run:
    lda attract_enabled                         ; E14F AD D7 22         | attract_enabled: 회사 로고가 끝나면 $FF
    bne L_00_E155                               ; E152 D0 01            | attract_enabled ≠ 0이면 → L_00_E155
    rts                                         ; E154 60

L_00_E155:
    lda game_active                             ; E155 AD 08 27         | game_active: 0이면 데모
    beq L_00_E15B                               ; E158 F0 01            | game_active = 0이면 → L_00_E15B
    rts                                         ; E15A 60

L_00_E15B:
    lda pad_pressed                             ; E15B A5 67            | pad_pressed: 새로 눌린 버튼
    and #$08                                    ; E15D 29 08            | pad_pressed 검사: bit3(Run)
    bne L_00_E162                               ; E15F D0 01            | 비트가 켜져 있으면 → L_00_E162
    rts                                         ; E161 60

L_00_E162:
    sta game_active                             ; E162 8D 08 27
    clx                                         ; E165 82
    lda #$09                                    ; E166 A9 09            | 객체 번호 변경: $09 = flow_09_run_pressed
    sta obj_type,x                              ; E168 9D 11 29         | obj_type: 객체 번호
    jmp obj_change_after_jobs                   ; E16B 4C 59 E8         | → A=바꿀 번호


; $26F2&3으로 start_lives_table(2,3,4,5)에서 시작 잔기 $2704를 고르고, 데모 입력 포인터 $49/$4A를 표 바로 뒤의 종료
; 바이트 $04로 둔다. $26F2는 리셋 때 0으로만 쓰이므로 항상 2다.
settings_init:
    lda config_lives                            ; E16E AD F2 26         | config_lives: 하위 2비트로 시작 잔기를 고르는 설정값
    and #$03                                    ; E171 29 03
    tax                                         ; E173 AA
    lda start_lives_table,x                     ; E174 BD 83 E1
    sta start_lives                             ; E177 8D 04 27         | start_lives: 시작·컨티뉴 때의 잔기(항상 2)
    lda #<(start_lives_table+4)                 ; E17A A9 87            | start_lives_table의 주소: 시작 잔기 후보 4개(2,3,4,5)
    sta demo_input_ptr_lo                       ; E17C 85 49            | demo_input_ptr_lo: 데모 입력열 읽기 위치 하위
    lda #>(start_lives_table+4)                 ; E17E A9 E1
    sta demo_input_ptr_hi                       ; E180 85 4A            | demo_input_ptr_hi: 데모 입력열 읽기 위치 상위
    rts                                         ; E182 60

; 시작 잔기 후보 4개(2,3,4,5). 뒤의 $E187은 데모 입력 종료값 $04.
; $26F2로 고르는 설정(딥 스위치 자리) [추정].
start_lives_table:
    .byte $02,$03,$04,$05                   ; 설정 비트 0–1별 목숨
    .byte $04

; 작업 큐가 빌 때까지 기다렸다가(바쁜 대기) 4바이트 레코드를 꺼낸다: $24/$25=핸들러, $22/$23=인자. 읽기 인덱스
; $46을 4 올린다.
job_dequeue:
    lda job_read_idx                            ; E188 A5 46            | job_read_idx: 작업 큐 읽기 인덱스
    cmp job_write_idx                           ; E18A C5 45            | job_write_idx: 작업 큐 쓰기 인덱스
    beq job_dequeue                             ; E18C F0 FA            | A = job_write_idx이면 → job_dequeue
    tay                                         ; E18E A8
    lda job_queue,y                             ; E18F B9 11 28         | job_queue: VBlank 작업 큐
    sta $24                                     ; E192 85 24
    iny                                         ; E194 C8
    lda job_queue,y                             ; E195 B9 11 28         | job_queue: VBlank 작업 큐
    sta $25                                     ; E198 85 25
    iny                                         ; E19A C8
    lda job_queue,y                             ; E19B B9 11 28         | job_queue: VBlank 작업 큐
    sta $22                                     ; E19E 85 22
    iny                                         ; E1A0 C8
    lda job_queue,y                             ; E1A1 B9 11 28         | job_queue: VBlank 작업 큐
    sta $23                                     ; E1A4 85 23
    iny                                         ; E1A6 C8
    sty job_read_idx                            ; E1A7 84 46
    rts                                         ; E1A9 60


; $24/$25(핸들러)와 $22/$23(인자)을 256바이트 링 $2811에 넣고 쓰기 인덱스 $45를 4 올린다. 최대 64건이며 넘침
; 검사는 없다. Y가 바뀐다.
job_enqueue:
    ldy job_write_idx                           ; E1AA A4 45            | job_write_idx: 작업 큐 쓰기 인덱스
    lda $24                                     ; E1AC A5 24
    sta job_queue,y                             ; E1AE 99 11 28         | job_queue: VBlank 작업 큐
    iny                                         ; E1B1 C8
    lda $25                                     ; E1B2 A5 25
    sta job_queue,y                             ; E1B4 99 11 28         | job_queue: VBlank 작업 큐
    iny                                         ; E1B7 C8
    lda $22                                     ; E1B8 A5 22
    sta job_queue,y                             ; E1BA 99 11 28         | job_queue: VBlank 작업 큐
    iny                                         ; E1BD C8
    lda $23                                     ; E1BE A5 23
    sta job_queue,y                             ; E1C0 99 11 28         | job_queue: VBlank 작업 큐
    iny                                         ; E1C3 C8
    sty job_write_idx                           ; E1C4 84 45
    rts                                         ; E1C6 60


; 이번 프레임의 입력을 정한다. 게임 중이거나 로고 중이면 $67에서 SELECT를 지운다. 데모 중($22D7≠0, $2708=0)이면
; $49/$4A의 입력열에서 1바이트를 $5D(누름)로, 상승 엣지를 $67로 만든다.
; 입력열은 4프레임마다 1바이트 전진하고 bit2($04)가 든 바이트에서 멈춘다. 끝으로 $67을 $07에 누적(OR)한다.
input_update:
    lda attract_enabled                         ; E1C7 AD D7 22         | attract_enabled: 회사 로고가 끝나면 $FF
    beq L_00_E1D1                               ; E1CA F0 05            | attract_enabled = 0이면 → L_00_E1D1
    lda game_active                             ; E1CC AD 08 27         | game_active: 0이면 데모
    beq L_00_E1DF                               ; E1CF F0 0E            | game_active = 0이면 → L_00_E1DF
L_00_E1D1:
    lda #$04                                    ; E1D1 A9 04
    eor #$FF                                    ; E1D3 49 FF
    sta $22                                     ; E1D5 85 22
    lda pad_pressed                             ; E1D7 A5 67            | pad_pressed: 새로 눌린 버튼
    and $22                                     ; E1D9 25 22
    sta pad_pressed                             ; E1DB 85 67
    bra L_00_E20A                               ; E1DD 80 2B

L_00_E1DF:
    lda demo_pad_held                           ; E1DF A5 08            | demo_pad_held: 데모 입력열의 현재 바이트
    sta demo_pad_prev                           ; E1E1 85 09            | demo_pad_prev: 데모 입력열의 직전 바이트
    lda (demo_input_ptr_lo)                     ; E1E3 B2 49            | demo_input_ptr_lo: 데모 입력열 읽기 위치 하위
    sta demo_pad_held                           ; E1E5 85 08
    sta pad_held                                ; E1E7 85 5D            | pad_held: 누르고 있는 버튼
    lda frame_counter                           ; E1E9 AD 02 27         | frame_counter: 프레임 카운터
    and #$03                                    ; E1EC 29 03
    bne L_00_E202                               ; E1EE D0 12            | $03 비트 중 하나라도 1이면 → L_00_E202
    lda pad_held                                ; E1F0 A5 5D
    and #$04                                    ; E1F2 29 04            | pad_held 검사: bit2(Select)
    bne L_00_E202                               ; E1F4 D0 0C            | 비트가 켜져 있으면 → L_00_E202
    lda demo_input_ptr_lo                       ; E1F6 A5 49
    clc                                         ; E1F8 18
    adc #$01                                    ; E1F9 69 01
    sta demo_input_ptr_lo                       ; E1FB 85 49
    cla                                         ; E1FD 62
    adc demo_input_ptr_hi                       ; E1FE 65 4A            | demo_input_ptr_hi: 데모 입력열 읽기 위치 상위
    sta demo_input_ptr_hi                       ; E200 85 4A
L_00_E202:
    lda demo_pad_held                           ; E202 A5 08
    eor demo_pad_prev                           ; E204 45 09
    and demo_pad_held                           ; E206 25 08
    sta pad_pressed                             ; E208 85 67
L_00_E20A:
    ora pad_new_accum                           ; E20A 05 07            | pad_new_accum: player_read_input이 읽을 때까지 새로 눌린 버튼을 모아 두는 값
    sta pad_new_accum                           ; E20C 85 07
    rts                                         ; E20E 60


; $27D4 목록에서 상자 포인터 하나를 $24/$25로 꺼내고 목록을 2 전진시킨 뒤 box_to_screen으로 이어진다.
box_list_next_to_screen:
    lda anim_box_list_ptr_lo                    ; E20F AD D4 27         | anim_box_list_ptr_lo: 방금 그린 프레임의 상자 포인터 목록
    sta $26                                     ; E212 85 26
    lda anim_box_list_ptr_hi                    ; E214 AD D5 27         | anim_box_list_ptr_hi: 방금 그린 프레임의 상자 포인터 목록 (상위 바이트)
    sta $27                                     ; E217 85 27
    lda ($26)                                   ; E219 B2 26
    sta $24                                     ; E21B 85 24
    ldy #$01                                    ; E21D A0 01
    lda ($26),y                                 ; E21F B1 26
    sta $25                                     ; E221 85 25
    lda anim_box_list_ptr_lo                    ; E223 AD D4 27
    clc                                         ; E226 18
    adc #$02                                    ; E227 69 02
    sta anim_box_list_ptr_lo                    ; E229 8D D4 27
    cla                                         ; E22C 62
    adc anim_box_list_ptr_hi                    ; E22D 6D D5 27
    sta anim_box_list_ptr_hi                    ; E230 8D D5 27

; $24의 상자(dx,dy,w,h; dx·dy는 부호 있는 값)를 객체 화면 좌표 $27E1–E4에 더해 $27E6/7=x, $27E8/9=y, $27EA=w,
; $27EB=h로 낸다. 좌우 반전($27E5≠0)이면 dx의 부호를 바꾼다.
box_to_screen:
    lda ($24)                                   ; E233 B2 24
    ldy sprite_flip_x                           ; E235 AC E5 27         | sprite_flip_x: 8이면 좌우 뒤집기
    beq L_00_E23D                               ; E238 F0 03            | sprite_flip_x = 0이면 → L_00_E23D
    eor #$FF                                    ; E23A 49 FF
    inc a                                       ; E23C 1A
L_00_E23D:
    ldy #$01                                    ; E23D A0 01
    sta $22                                     ; E23F 85 22
    rol a                                       ; E241 2A
    rol a                                       ; E242 2A
    eor #$FF                                    ; E243 49 FF
    and #$01                                    ; E245 29 01
    dec a                                       ; E247 3A
    sta $23                                     ; E248 85 23
    lda obj_screen_x_lo                         ; E24A AD E1 27         | obj_screen_x_lo: 화면 안 = 96-415
    sta box_x_lo                                ; E24D 8D E6 27         | box_x_lo: 화면 좌표로 바꾼 상자 중심
    lda obj_screen_x_hi                         ; E250 AD E2 27         | obj_screen_x_hi: 화면 안 = 96-415 (상위 바이트)
    sta box_x_hi                                ; E253 8D E7 27         | box_x_hi: 화면 좌표로 바꾼 상자 중심 (상위 바이트)
    lda box_x_lo                                ; E256 AD E6 27
    clc                                         ; E259 18
    adc $22                                     ; E25A 65 22
    sta box_x_lo                                ; E25C 8D E6 27
    lda box_x_hi                                ; E25F AD E7 27
    adc $23                                     ; E262 65 23
    sta box_x_hi                                ; E264 8D E7 27
    lda ($24),y                                 ; E267 B1 24
    iny                                         ; E269 C8
    sta box_w                                   ; E26A 8D EA 27         | box_w: 비교 중인 상자의 폭
    lda ($24),y                                 ; E26D B1 24
    iny                                         ; E26F C8
    sta $22                                     ; E270 85 22
    rol a                                       ; E272 2A
    rol a                                       ; E273 2A
    eor #$FF                                    ; E274 49 FF
    and #$01                                    ; E276 29 01
    dec a                                       ; E278 3A
    sta $23                                     ; E279 85 23
    lda obj_screen_y_lo                         ; E27B AD E3 27         | obj_screen_y_lo: 위쪽이 +, 지면 176
    sta box_y_lo                                ; E27E 8D E8 27         | box_y_lo: 화면 좌표로 바꾼 상자 중심 y
    lda obj_screen_y_hi                         ; E281 AD E4 27         | obj_screen_y_hi: 위쪽이 +, 지면 176 (상위 바이트)
    sta box_y_hi                                ; E284 8D E9 27         | box_y_hi: 화면 좌표로 바꾼 상자 중심 y (상위 바이트)
    lda box_y_lo                                ; E287 AD E8 27
    clc                                         ; E28A 18
    adc $22                                     ; E28B 65 22
    sta box_y_lo                                ; E28D 8D E8 27
    lda box_y_hi                                ; E290 AD E9 27
    adc $23                                     ; E293 65 23
    sta box_y_hi                                ; E295 8D E9 27
    lda ($24),y                                 ; E298 B1 24
    iny                                         ; E29A C8
    sta box_h                                   ; E29B 8D EB 27         | box_h: 비교 중인 상자의 높이
    rts                                         ; E29E 60


; 뱅크 $43을 MPR6에 놓고 box_list_enemy_attack_body를 실행한 뒤 MPR6을 뱅크 5로 되돌린다. 겹치면 C=0.
box_list_enemy_attack:
    lda anim_bank                               ; E29F A5 43            | anim_bank: 애니·판정 상자를 읽을 때 MPR6에 놓는 뱅크 번호(6–9)
    tam #$40                                    ; E2A1 53 40
    bsr box_list_enemy_attack_body              ; E2A3 44 05            | $27D4 목록에서 상자 포인터를 꺼내 플레이어 피격 상자와…
    lda #$05                                    ; E2A5 A9 05
    tam #$40                                    ; E2A7 53 40
    rts                                         ; E2A9 60


; $27D4 목록에서 상자 포인터를 꺼내 플레이어 피격 상자와 비교한다(box_overlap_enemy_attack의 $E2E3로 합류). 겹치면
; C=0.
box_list_enemy_attack_body:
    lda anim_box_list_ptr_lo                    ; E2AA AD D4 27         | anim_box_list_ptr_lo: 방금 그린 프레임의 상자 포인터 목록
    sta $26                                     ; E2AD 85 26
    lda anim_box_list_ptr_hi                    ; E2AF AD D5 27         | anim_box_list_ptr_hi: 방금 그린 프레임의 상자 포인터 목록 (상위 바이트)
    sta $27                                     ; E2B2 85 27
    lda ($26)                                   ; E2B4 B2 26
    sta $24                                     ; E2B6 85 24
    ldy #$01                                    ; E2B8 A0 01
    lda ($26),y                                 ; E2BA B1 26
    sta $25                                     ; E2BC 85 25
    lda anim_box_list_ptr_lo                    ; E2BE AD D4 27
    clc                                         ; E2C1 18
    adc #$02                                    ; E2C2 69 02
    sta anim_box_list_ptr_lo                    ; E2C4 8D D4 27
    cla                                         ; E2C7 62
    adc anim_box_list_ptr_hi                    ; E2C8 6D D5 27
    sta anim_box_list_ptr_hi                    ; E2CB 8D D5 27
    bra L_00_E2E3                               ; E2CE 80 13


; 뱅크 $43을 MPR6에 놓고 box_overlap_enemy_attack을 부른 뒤 뱅크 5로 되돌린다. 결과 C는 그대로다.
box_overlap_enemy_attack_banked:
    lda anim_bank                               ; E2D0 A5 43            | anim_bank: 애니·판정 상자를 읽을 때 MPR6에 놓는 뱅크 번호(6–9)
    tam #$40                                    ; E2D2 53 40
    bsr box_overlap_enemy_attack                ; E2D4 44 05            | $26의 적 공격 상자와 player_hurtbox($27EE: w,x16,h,y16,바이트 2개)를 두 축으로…
    lda #$05                                    ; E2D6 A9 05
    tam #$40                                    ; E2D8 53 40
    rts                                         ; E2DA 60


; $26의 적 공격 상자와 player_hurtbox($27EE: w,x16,h,y16,바이트 2개)를 두 축으로 비교한다. 겹치면 C=0이고 피격
; 상자의 남은 2바이트를 $27EC/ED에 둔다. 어느 쪽 폭이 0이면 C=1.
box_overlap_enemy_attack:
    lda $26                                     ; E2DB A5 26
    sta $24                                     ; E2DD 85 24
    lda $27                                     ; E2DF A5 27
    sta $25                                     ; E2E1 85 25
L_00_E2E3:
    jsr box_to_screen                           ; E2E3 20 33 E2         | $24의 상자(dx,dy,w,h; dx·dy는 부호 있는 값)를 객체 화면 좌표 $27E1–E4에 더해…
    sec                                         ; E2E6 38
    lda #$EE                                    ; E2E7 A9 EE
    sta $24                                     ; E2E9 85 24
    lda #$27                                    ; E2EB A9 27
    sta $25                                     ; E2ED 85 25
    cly                                         ; E2EF C2
    lda ($24)                                   ; E2F0 B2 24
    bne L_00_E2F5                               ; E2F2 D0 01            | $24 ≠ 0이면 → L_00_E2F5
    rts                                         ; E2F4 60

L_00_E2F5:
    lda box_x_lo                                ; E2F5 AD E6 27         | box_x_lo: 화면 좌표로 바꾼 상자 중심
    sta $26                                     ; E2F8 85 26
    lda box_x_hi                                ; E2FA AD E7 27         | box_x_hi: 화면 좌표로 바꾼 상자 중심 (상위 바이트)
    sta $27                                     ; E2FD 85 27
    lda box_w                                   ; E2FF AD EA 27         | box_w: 비교 중인 상자의 폭
    bne L_00_E305                               ; E302 D0 01            | box_w ≠ 0이면 → L_00_E305
    rts                                         ; E304 60

L_00_E305:
    jsr box_axis_overlap                        ; E305 20 2A E3         | 한 축 겹침 검사
    bcc L_00_E30B                               ; E308 90 01            | box_axis_overlap 결과가 C=0이면 → L_00_E30B
    rts                                         ; E30A 60

L_00_E30B:
    lda box_y_lo                                ; E30B AD E8 27         | box_y_lo: 화면 좌표로 바꾼 상자 중심 y
    sta $26                                     ; E30E 85 26
    lda box_y_hi                                ; E310 AD E9 27         | box_y_hi: 화면 좌표로 바꾼 상자 중심 y (상위 바이트)
    sta $27                                     ; E313 85 27
    lda box_h                                   ; E315 AD EB 27         | box_h: 비교 중인 상자의 높이
    jsr box_axis_overlap                        ; E318 20 2A E3         | 한 축 겹침 검사
    bcc L_00_E31E                               ; E31B 90 01            | box_axis_overlap 결과가 C=0이면 → L_00_E31E
    rts                                         ; E31D 60

L_00_E31E:
    lda ($24),y                                 ; E31E B1 24
    sta hurtbox_extra                           ; E320 8D EC 27         | hurtbox_extra: $27EC/$27ED
    iny                                         ; E323 C8
    lda ($24),y                                 ; E324 B1 24
    sta $27ED                                   ; E326 8D ED 27
    rts                                         ; E329 60


; 한 축 겹침 검사. A=상자1 크기, $26/27=상자1 중심, ($24),y=상자2 크기·시작(16비트). 겹치면 C=0. Y가 3 전진한다.
box_axis_overlap:
    lsr a                                       ; E32A 4A
    sta $16                                     ; E32B 85 16
    lda $26                                     ; E32D A5 26
    sec                                         ; E32F 38
    sbc $16                                     ; E330 E5 16
    sta $26                                     ; E332 85 26
    lda $27                                     ; E334 A5 27
    sbc #$00                                    ; E336 E9 00
    sta $27                                     ; E338 85 27
    lda ($24),y                                 ; E33A B1 24
    sta $17                                     ; E33C 85 17
    iny                                         ; E33E C8
    lda ($24),y                                 ; E33F B1 24
    sta $22                                     ; E341 85 22
    iny                                         ; E343 C8
    lda ($24),y                                 ; E344 B1 24
    sta $23                                     ; E346 85 23
    iny                                         ; E348 C8
    lda $26                                     ; E349 A5 26
    sec                                         ; E34B 38
    sbc $22                                     ; E34C E5 22
    sta $26                                     ; E34E 85 26
    lda $27                                     ; E350 A5 27
    sbc $23                                     ; E352 E5 23
    sta $27                                     ; E354 85 27
    bcc L_00_E359                               ; E356 90 01            | 빌림이 있으면(음수) → L_00_E359
    rts                                         ; E358 60

L_00_E359:
    lda $16                                     ; E359 A5 16
    asl a                                       ; E35B 0A
    clc                                         ; E35C 18
    adc $17                                     ; E35D 65 17
    sta $22                                     ; E35F 85 22
    lda $26                                     ; E361 A5 26
    clc                                         ; E363 18
    adc $22                                     ; E364 65 22
    sta $26                                     ; E366 85 26
    cla                                         ; E368 62
    adc $27                                     ; E369 65 27
    sta $27                                     ; E36B 85 27
    rol a                                       ; E36D 2A
    eor #$01                                    ; E36E 49 01
    ror a                                       ; E370 6A
    rts                                         ; E371 60


; 뱅크 $43을 MPR6에 놓고 box_list_player_attack_body를 실행한 뒤 뱅크 5로 되돌린다. 겹치면 C=0.
box_list_player_attack:
    lda anim_bank                               ; E372 A5 43            | anim_bank: 애니·판정 상자를 읽을 때 MPR6에 놓는 뱅크 번호(6–9)
    tam #$40                                    ; E374 53 40
    bsr box_list_player_attack_body             ; E376 44 05            | $27D4 목록에서 적 피격 상자 포인터를 $26/27로 꺼내 box_overlap_player_attack으로…
    lda #$05                                    ; E378 A9 05
    tam #$40                                    ; E37A 53 40
    rts                                         ; E37C 60


; $27D4 목록에서 적 피격 상자 포인터를 $26/27로 꺼내 box_overlap_player_attack으로 넘어간다.
box_list_player_attack_body:
    lda anim_box_list_ptr_lo                    ; E37D AD D4 27         | anim_box_list_ptr_lo: 방금 그린 프레임의 상자 포인터 목록
    sta $24                                     ; E380 85 24
    lda anim_box_list_ptr_hi                    ; E382 AD D5 27         | anim_box_list_ptr_hi: 방금 그린 프레임의 상자 포인터 목록 (상위 바이트)
    sta $25                                     ; E385 85 25
    lda ($24)                                   ; E387 B2 24
    sta $26                                     ; E389 85 26
    ldy #$01                                    ; E38B A0 01
    lda ($24),y                                 ; E38D B1 24
    sta $27                                     ; E38F 85 27
    lda anim_box_list_ptr_lo                    ; E391 AD D4 27
    clc                                         ; E394 18
    adc #$02                                    ; E395 69 02
    sta anim_box_list_ptr_lo                    ; E397 8D D4 27
    cla                                         ; E39A 62
    adc anim_box_list_ptr_hi                    ; E39B 6D D5 27
    sta anim_box_list_ptr_hi                    ; E39E 8D D5 27
    bra box_overlap_player_attack               ; E3A1 80 0B            | → $26의 적 피격 상자를 화면 좌표로 옮겨 플레이어 공격 상자(중심 $27FA/$27FD, 크기…


; 뱅크 $43을 MPR6에 놓고 box_overlap_player_attack을 부른 뒤 뱅크 5로 되돌린다.
box_overlap_player_attack_banked:
    lda anim_bank                               ; E3A3 A5 43            | anim_bank: 애니·판정 상자를 읽을 때 MPR6에 놓는 뱅크 번호(6–9)
    tam #$40                                    ; E3A5 53 40
    bsr box_overlap_player_attack               ; E3A7 44 05            | $26의 적 피격 상자를 화면 좌표로 옮겨 플레이어 공격 상자(중심 $27FA/$27FD, 크기…
    lda #$05                                    ; E3A9 A9 05
    tam #$40                                    ; E3AB 53 40
    rts                                         ; E3AD 60


; $26의 적 피격 상자를 화면 좌표로 옮겨 플레이어 공격 상자(중심 $27FA/$27FD, 크기 $27FC/$27FF)와 비교한다. 겹치면
; C=0, hit_events bit7을 세운다. 플레이어 공격 상자의 폭이 0이면 C=1.
box_overlap_player_attack:
    lda ($26)                                   ; E3AE B2 26
    ldy sprite_flip_x                           ; E3B0 AC E5 27         | sprite_flip_x: 8이면 좌우 뒤집기
    beq L_00_E3B8                               ; E3B3 F0 03            | sprite_flip_x = 0이면 → L_00_E3B8
    eor #$FF                                    ; E3B5 49 FF
    inc a                                       ; E3B7 1A
L_00_E3B8:
    ldy #$01                                    ; E3B8 A0 01
    pha                                         ; E3BA 48
    lda ($26),y                                 ; E3BB B1 26
    sta $22                                     ; E3BD 85 22
    lsr $22                                     ; E3BF 46 22
    pla                                         ; E3C1 68
    sec                                         ; E3C2 38
    sbc $22                                     ; E3C3 E5 22
    sta $22                                     ; E3C5 85 22
    rol a                                       ; E3C7 2A
    rol a                                       ; E3C8 2A
    eor #$FF                                    ; E3C9 49 FF
    and #$01                                    ; E3CB 29 01
    dec a                                       ; E3CD 3A
    sta $23                                     ; E3CE 85 23
    lda obj_screen_x_lo                         ; E3D0 AD E1 27         | obj_screen_x_lo: 화면 안 = 96-415
    sta $24                                     ; E3D3 85 24
    lda obj_screen_x_hi                         ; E3D5 AD E2 27         | obj_screen_x_hi: 화면 안 = 96-415 (상위 바이트)
    sta $25                                     ; E3D8 85 25
    lda $24                                     ; E3DA A5 24
    clc                                         ; E3DC 18
    adc $22                                     ; E3DD 65 22
    sta $24                                     ; E3DF 85 24
    lda $25                                     ; E3E1 A5 25
    adc $23                                     ; E3E3 65 23
    sta $25                                     ; E3E5 85 25
    lda $24                                     ; E3E7 A5 24
    sec                                         ; E3E9 38
    sbc player_attackbox_cx_lo                  ; E3EA ED FA 27         | player_attackbox_cx_lo: 플레이어 공격 상자의 중심 x 하위
    sta $24                                     ; E3ED 85 24
    lda $25                                     ; E3EF A5 25
    sbc $27FB                                   ; E3F1 ED FB 27
    sta $25                                     ; E3F4 85 25
    bcc L_00_E3F9                               ; E3F6 90 01            | 빌림이 있으면(음수) → L_00_E3F9
    rts                                         ; E3F8 60

L_00_E3F9:
    rol a                                       ; E3F9 2A
    eor #$01                                    ; E3FA 49 01
    ror a                                       ; E3FC 6A
    lda player_attackbox_w                      ; E3FD AD FC 27         | player_attackbox_w: 플레이어 공격 상자의 폭
    bne L_00_E403                               ; E400 D0 01            | player_attackbox_w ≠ 0이면 → L_00_E403
    rts                                         ; E402 60

L_00_E403:
    sta $22                                     ; E403 85 22
    lda ($26),y                                 ; E405 B1 26
    clc                                         ; E407 18
    adc $22                                     ; E408 65 22
    sta $22                                     ; E40A 85 22
    lda $24                                     ; E40C A5 24
    clc                                         ; E40E 18
    adc $22                                     ; E40F 65 22
    sta $24                                     ; E411 85 24
    cla                                         ; E413 62
    adc $25                                     ; E414 65 25
    sta $25                                     ; E416 85 25
    rol a                                       ; E418 2A
    eor #$01                                    ; E419 49 01
    ror a                                       ; E41B 6A
    bcc L_00_E41F                               ; E41C 90 01
    rts                                         ; E41E 60

L_00_E41F:
    iny                                         ; E41F C8
    lda ($26),y                                 ; E420 B1 26
    pha                                         ; E422 48
    iny                                         ; E423 C8
    lda ($26),y                                 ; E424 B1 26
    sta $22                                     ; E426 85 22
    lsr $22                                     ; E428 46 22
    pla                                         ; E42A 68
    sec                                         ; E42B 38
    sbc $22                                     ; E42C E5 22
    sta $22                                     ; E42E 85 22
    rol a                                       ; E430 2A
    rol a                                       ; E431 2A
    eor #$FF                                    ; E432 49 FF
    and #$01                                    ; E434 29 01
    dec a                                       ; E436 3A
    sta $23                                     ; E437 85 23
    lda obj_screen_y_lo                         ; E439 AD E3 27         | obj_screen_y_lo: 위쪽이 +, 지면 176
    sta $24                                     ; E43C 85 24
    lda obj_screen_y_hi                         ; E43E AD E4 27         | obj_screen_y_hi: 위쪽이 +, 지면 176 (상위 바이트)
    sta $25                                     ; E441 85 25
    lda $24                                     ; E443 A5 24
    clc                                         ; E445 18
    adc $22                                     ; E446 65 22
    sta $24                                     ; E448 85 24
    lda $25                                     ; E44A A5 25
    adc $23                                     ; E44C 65 23
    sta $25                                     ; E44E 85 25
    lda $24                                     ; E450 A5 24
    sec                                         ; E452 38
    sbc player_attackbox_cy_lo                  ; E453 ED FD 27         | player_attackbox_cy_lo: 플레이어 공격 상자의 중심 y 하위
    sta $24                                     ; E456 85 24
    lda $25                                     ; E458 A5 25
    sbc $27FE                                   ; E45A ED FE 27
    sta $25                                     ; E45D 85 25
    bcc L_00_E462                               ; E45F 90 01            | 빌림이 있으면(음수) → L_00_E462
    rts                                         ; E461 60

L_00_E462:
    lda player_attackbox_h                      ; E462 AD FF 27         | player_attackbox_h: 플레이어 공격 상자의 높이
    sta $22                                     ; E465 85 22
    lda ($26),y                                 ; E467 B1 26
    clc                                         ; E469 18
    adc $22                                     ; E46A 65 22
    sta $22                                     ; E46C 85 22
    lda $24                                     ; E46E A5 24
    clc                                         ; E470 18
    adc $22                                     ; E471 65 22
    sta $24                                     ; E473 85 24
    cla                                         ; E475 62
    adc $25                                     ; E476 65 25
    sta $25                                     ; E478 85 25
    rol a                                       ; E47A 2A
    eor #$01                                    ; E47B 49 01
    ror a                                       ; E47D 6A
    bcc L_00_E481                               ; E47E 90 01
    rts                                         ; E480 60

L_00_E481:
    lda hit_events                              ; E481 AD D6 27         | hit_events: bit0 정수 피해, bit1 소수 피해, bit2 앞이 막힘, bit3 보스1 붙잡기, bit4…
    ora #$80                                    ; E484 09 80            | hit_events 비트 켜기: bit7(공격 적중)
    sta hit_events                              ; E486 8D D6 27
    rts                                         ; E489 60


; 빈 슬롯 큐에 번호 0–$3E(63개)를 넣고 두 개(0, 1)를 꺼낸다. 슬롯 0을 게임 흐름 루트로 정해 obj_type=1, 깊이 0,
; 다음 슬롯 0으로 둔다.
; 꺼낸 슬롯 1을 쓰는 코드는 찾지 못했다.
objects_init:
    stz slot_queue_write                        ; E48A 64 47            | slot_queue_write: 빈 슬롯 큐 $30F1의 넣기 인덱스(0–63)
    stz slot_queue_read                         ; E48C 64 48            | slot_queue_read: 빈 슬롯 큐 $30F1의 꺼내기 인덱스(0–63)
    cla                                         ; E48E 62
    ldx #$3F                                    ; E48F A2 3F
L_00_E491:
    jsr obj_slot_free                           ; E491 20 AA E4         | A=슬롯 번호를 빈 슬롯 큐 $30F1의 끝($47)에 넣는다
    inc a                                       ; E494 1A
    dex                                         ; E495 CA
    bne L_00_E491                               ; E496 D0 F9            | X 감소 결과가 아직 0이 아니면 → L_00_E491
    jsr obj_slot_alloc                          ; E498 20 C8 E4         | 빈 슬롯 큐의 앞($48)에서 번호를 꺼내 $220B에 둔다
    jsr obj_slot_alloc                          ; E49B 20 C8 E4         | 빈 슬롯 큐의 앞($48)에서 번호를 꺼내 $220B에 둔다
    lda #$01                                    ; E49E A9 01
    sta obj_type                                ; E4A0 8D 11 29         | obj_type: 객체 번호
    stz obj_tree_depth                          ; E4A3 9C 50 29         | obj_tree_depth: bit0-4 트리 깊이, bit6 정지(job_e87a 대기)
    stz obj_next_slot                           ; E4A6 9C 8F 29         | obj_next_slot: 갱신 순서의 다음 슬롯
    rts                                         ; E4A9 60


; A=슬롯 번호를 빈 슬롯 큐 $30F1의 끝($47)에 넣는다. 인덱스는 64로 순환한다.
obj_slot_free:
    ldy slot_queue_write                        ; E4AA A4 47            | slot_queue_write: 빈 슬롯 큐 $30F1의 넣기 인덱스(0–63)
    sta slot_queue,y                            ; E4AC 99 F1 30         | slot_queue: $30F1–$3130. 빈 객체 슬롯 번호의 64칸 링
    inc slot_queue_write                        ; E4AF E6 47
    rmb6 slot_queue_write                       ; E4B1 67 47
    rts                                         ; E4B3 60


; 현재 객체 X의 $22단계 위 조상 슬롯을 $3131(깊이별 슬롯)에서 찾아 Y와 $220B에 낸다. 깊이가 모자라면 바꾸지 않고
; 돌아간다.
obj_get_ancestor:
    lda obj_tree_depth,x                        ; E4B4 BD 50 29         | obj_tree_depth: bit0-4 트리 깊이, bit6 정지(job_e87a 대기)
    and #$1F                                    ; E4B7 29 1F
    sec                                         ; E4B9 38
    sbc $22                                     ; E4BA E5 22
    bcs L_00_E4BF                               ; E4BC B0 01            | 빌림이 없으면(0 이상) → L_00_E4BF
    rts                                         ; E4BE 60 [ghidra]

L_00_E4BF:
    tay                                         ; E4BF A8
    lda depth_slot,y                            ; E4C0 B9 31 31         | depth_slot: 깊이별 현재 슬롯
    sta obj_result_slot                         ; E4C3 8D 0B 22         | obj_result_slot: obj_spawn이 만든 자식 또는 obj_get_ancestor가 찾은 조상의 슬롯 번호
    tay                                         ; E4C6 A8
    rts                                         ; E4C7 60


; 빈 슬롯 큐의 앞($48)에서 번호를 꺼내 $220B에 둔다. 큐가 비어 있으면 Z=1로 돌아가고 $220B는 이전 값이 남는다.
obj_slot_alloc:
    lda slot_queue_read                         ; E4C8 A5 48            | slot_queue_read: 빈 슬롯 큐 $30F1의 꺼내기 인덱스(0–63)
    cmp slot_queue_write                        ; E4CA C5 47            | slot_queue_write: 빈 슬롯 큐 $30F1의 넣기 인덱스(0–63)
    bne L_00_E4CF                               ; E4CC D0 01            | A ≠ slot_queue_write이면 → L_00_E4CF
    rts                                         ; E4CE 60 [ghidra]

L_00_E4CF:
    tay                                         ; E4CF A8
    lda slot_queue,y                            ; E4D0 B9 F1 30         | slot_queue: $30F1–$3130. 빈 객체 슬롯 번호의 64칸 링
    inc slot_queue_read                         ; E4D3 E6 48
    rmb6 slot_queue_read                        ; E4D5 67 48
    sta obj_result_slot                         ; E4D7 8D 0B 22         | obj_result_slot: obj_spawn이 만든 자식 또는 obj_get_ancestor가 찾은 조상의 슬롯 번호
    rts                                         ; E4DA 60


; A=객체 번호, $22/$23=인자(obj_param0/1). 현재 객체 X의 바로 뒤에 깊이+1인 자식으로 연결하고 방향·애니 속도·애니
; 카운터·상태를 0으로 한다. 자식 슬롯은 $220B.
; 속도·좌표·타이머 등 다른 필드는 이전 값이 남는다. 슬롯이 없으면 아무것도 하지 않는다.
obj_spawn:
    sta obj_spawn_type                          ; E4DB 8D 0D 22         | obj_spawn_type: obj_spawn이 만들 객체 번호를 잠시 두는 곳
    jsr obj_slot_alloc                          ; E4DE 20 C8 E4         | 빈 슬롯 큐의 앞($48)에서 번호를 꺼내 $220B에 둔다
    bne L_00_E4E4                               ; E4E1 D0 01
    rts                                         ; E4E3 60 [ghidra]

L_00_E4E4:
    ldy obj_next_slot,x                         ; E4E4 BC 8F 29         | obj_next_slot: 갱신 순서의 다음 슬롯
    lda obj_result_slot                         ; E4E7 AD 0B 22         | obj_result_slot: obj_spawn이 만든 자식 또는 obj_get_ancestor가 찾은 조상의 슬롯 번호
    sta obj_next_slot,x                         ; E4EA 9D 8F 29
    lda obj_tree_depth,x                        ; E4ED BD 50 29         | obj_tree_depth: bit0-4 트리 깊이, bit6 정지(job_e87a 대기)
    and #$3F                                    ; E4F0 29 3F
    sta obj_tree_depth,x                        ; E4F2 9D 50 29
    phx                                         ; E4F5 DA
    ldx obj_result_slot                         ; E4F6 AE 0B 22
    inc a                                       ; E4F9 1A
    and #$1F                                    ; E4FA 29 1F
    sta obj_tree_depth,x                        ; E4FC 9D 50 29
    tya                                         ; E4FF 98
    sta obj_next_slot,x                         ; E500 9D 8F 29
    lda $22                                     ; E503 A5 22
    sta obj_param0,x                            ; E505 9D 0D 2A         | obj_param0: obj_spawn의 $22
    lda $23                                     ; E508 A5 23
    sta obj_param1,x                            ; E50A 9D 4C 2A         | obj_param1: obj_spawn의 $23
    stz obj_dir_flags,x                         ; E50D 9E 8B 2A         | obj_dir_flags: bit7=왼쪽을 봄
    stz obj_anim_speed,x                        ; E510 9E 83 2C         | obj_anim_speed: 애니 속도 마스크
    stz obj_anim_count,x                        ; E513 9E C2 2C         | obj_anim_count: 애니 카운터
    stz obj_state,x                             ; E516 9E 01 2D         | obj_state: 상태 번호
    lda obj_spawn_type                          ; E519 AD 0D 22
    sta obj_type,x                              ; E51C 9D 11 29         | obj_type: 객체 번호
    plx                                         ; E51F FA
    rts                                         ; E520 60


; 리셋 진입점(SELECT+RUN 소프트 리셋도 여기로 온다). 고속 모드, MPR0=$FF·MPR1=$F8·MPR2–6=뱅크 1–5, 스택 $3F, RAM
; 8KiB 0으로 채움, VDC·VCE·큐·객체·사운드·난수·하이스코어 초기화 후 VDC CR=$CC로 켜고 main_loop로 이어진다.
isr_reset:
    sei                                         ; E521 78
    csh                                         ; E522 D4
    cld                                         ; E523 D8
    lda #$FF                                    ; E524 A9 FF
    tam #$01                                    ; E526 53 01
    lda #$F8                                    ; E528 A9 F8
    tam #$02                                    ; E52A 53 02
    lda #$04                                    ; E52C A9 04
    sta VCE_CR                                  ; E52E 8D 00 04         | VCE_CR: 색상 칩 제어
    stz TIMER_CTRL                              ; E531 9C 01 0C         | TIMER_CTRL: 타이머 켜기
    stz IRQ_DISABLE                             ; E534 9C 02 14         | IRQ_DISABLE: 인터럽트 금지 비트
    ldx #$3F                                    ; E537 A2 3F
    txs                                         ; E539 9A
    lda #$00                                    ; E53A A9 00
    sta $00                                     ; E53C 85 00
    tii $2000, $2000+main_vdc_ar, $1FFF         ; E53E 73 00 20 01 20 FF 1F
    tma #$80                                    ; E545 43 80
    cla                                         ; E547 62
    sta $00                                     ; E548 85 00
    lda $00                                     ; E54A A5 00
    inc a                                       ; E54C 1A
    tam #$04                                    ; E54D 53 04
    inc a                                       ; E54F 1A
    tam #$08                                    ; E550 53 08
    inc a                                       ; E552 1A
    tam #$10                                    ; E553 53 10
    inc a                                       ; E555 1A
    tam #$20                                    ; E556 53 20
    inc a                                       ; E558 1A
    tam #$40                                    ; E559 53 40
    jsr vdc_init                                ; E55B 20 6A F8         | vdc_init_table의 레지스터 12개를 쓰고 VRAM $8000워드를 0으로 채운다
    jsr vce_clear                               ; E55E 20 CC F8         | VCE 색 512개를 모두 0(검정)으로 한다
    stz job_write_idx                           ; E561 64 45            | job_write_idx: 작업 큐 쓰기 인덱스
    stz job_read_idx                            ; E563 64 46            | job_read_idx: 작업 큐 읽기 인덱스
    stz config_lives                            ; E565 9C F2 26         | config_lives: 하위 2비트로 시작 잔기를 고르는 설정값
    stz config_flags                            ; E568 9C F3 26         | config_flags: bit6이면 시간 초과를 무시하는 설정값
    jsr settings_init                           ; E56B 20 6E E1         | $26F2&3으로 dat_00_E183(2,3,4,5)에서 시작 잔기 $2704를 고르고, 데모 입력 포인터…
    jsr objects_init                            ; E56E 20 8A E4         | 빈 슬롯 큐에 번호 0–$3E(63개)를 넣고 두 개(0, 1)를 꺼낸다
    jsr snd_init_call                           ; E571 20 55 E6         | MPR2에 사운드 뱅크 $4C를 놓고 다음 라벨로 이어져 사운드를 초기화한다
    jsr hiscore_reset                           ; E574 20 7F 6B         | 최고 점수 $2712/3를 hiscore_default($0500)로 초기화한다
    jsr rng_seed                                ; E577 20 BB 64         | 난수 상태를 $278A/B=$92B9, $278C/D=$92BA로 초기화한다
    lda #$05                                    ; E57A A9 05
    sta main_vdc_ar                             ; E57C 85 01            | main_vdc_ar: 메인 루프(작업)가 고른 VDC 레지스터 번호 사본
    sta a:VDC_AR                                ; E57E 8D 00 00         | VDC_AR: 쓰기=레지스터 선택, 읽기=상태
    lda #$CC                                    ; E581 A9 CC
    sta a:VDC_DL                                ; E583 8D 02 00         | VDC_DL: VDC 데이터 하위
    lda #$01                                    ; E586 A9 01
    sta soft_reset_port_mask                    ; E588 85 6C            | soft_reset_port_mask: SELECT+RUN 리셋을 받는 포트 비트맵
    cli                                         ; E58A 58

; 자기 주소를 복귀 주소로 쌓고 작업 하나를 꺼내 job_vector로 점프하기를 반복한다. 게임 논리는 VBlank 인터럽트에서,
; 무거운 VRAM 전송은 여기서 실행된다.
main_loop:
    lda #>(main_loop-1)                         ; E58B A9 E5
    pha                                         ; E58D 48
    lda #<(main_loop-1)                         ; E58E A9 8A            | main_loop의 주소: 자기 주소를 복귀 주소로 쌓고 작업 하나를 꺼내 job_vector로…
    pha                                         ; E590 48
    jsr job_dequeue                             ; E591 20 88 E1         | 작업 큐가 빌 때까지 기다렸다가(바쁜 대기) 4바이트 레코드를 꺼낸다: $24/$25=핸들러…
    jmp (job_vector)                            ; E594 6C 24 20


; 한 프레임의 처리: 팔레트 전송 → 사운드 → (일시정지 $2707≠0이면 끝) → 프레임 카운터 → RUN 검사 → 입력 → 객체 전체
; 갱신 → 남은 SATB 칸 0으로 채움 → 첫 래스터 분할 대기($2216) → 동적 패턴 전송.
; SATB는 VRAM $7F00부터 앞($26DE)과 $8000부터 뒤($26E0) 양쪽에서 채우고, 남은 스프라이트 수는 $2706=64로 시작한다.
game_vblank_logic:
    jsr vce_upload_pending                      ; E597 20 00 E0         | 대기 중인 팔레트 버퍼를 VCE로 한 묶음만 전송한다
    cli                                         ; E59A 58
    jsr snd_vblank_call                         ; E59B 20 61 E6         | MPR2–4를 저장하고 뱅크 $4C–$4E를 놓은 뒤 다음 라벨로 이어진다
    lda game_paused                             ; E59E AD 07 27         | game_paused: 0이 아니면 일시정지
    beq L_00_E5A4                               ; E5A1 F0 01            | game_paused = 0이면 → L_00_E5A4
    rts                                         ; E5A3 60

L_00_E5A4:
    jsr frame_counters_tick                     ; E5A4 20 30 E1         | 프레임 카운터 3개를 1씩 올린다: $2702, 슬롯 0의 obj_anim_speed($2C83), $2215
    jsr attract_check_run                       ; E5A7 20 4F E1         | 로고가 끝났고($22D7≠0) 게임 중이 아닐 때($2708=0) RUN이 새로 눌리면 $2708=8로 하고…
    jsr input_update                            ; E5AA 20 C7 E1         | 이번 프레임의 입력을 정한다
    stz dyn_sprite_count                        ; E5AD 64 2F            | dyn_sprite_count: 동적 패턴 요청 수
    lda sprite_buffer_frame                     ; E5AF AD 15 22         | sprite_buffer_frame: 프레임 카운터
    and #$01                                    ; E5B2 29 01
    beq L_00_E5BA                               ; E5B4 F0 04            | 비트가 꺼져 있으면 → L_00_E5BA
    lda #$30                                    ; E5B6 A9 30
    sta dyn_sprite_count                        ; E5B8 85 2F
L_00_E5BA:
    lda #$00                                    ; E5BA A9 00
    sta satb_front_lo                           ; E5BC 8D DE 26         | satb_front_lo: SATB 앞쪽 채우기 위치 하위
    lda #$7F                                    ; E5BF A9 7F
    sta satb_front_hi                           ; E5C1 8D DF 26         | satb_front_hi: SATB 앞쪽 채우기 위치 상위
    lda #$00                                    ; E5C4 A9 00
    sta satb_back_lo                            ; E5C6 8D E0 26         | satb_back_lo: SATB 뒤쪽 채우기 위치 하위
    lda #$80                                    ; E5C9 A9 80
    sta satb_back_hi                            ; E5CB 8D E1 26         | satb_back_hi: SATB 뒤쪽 채우기 위치 상위
    lda #$40                                    ; E5CE A9 40
    sta sprites_left                            ; E5D0 8D 06 27         | sprites_left: 이번 프레임에 더 그릴 수 있는 스프라이트 수
    jsr objects_update                          ; E5D3 20 B7 E7         | 슬롯 0부터 $298F 연결을 따라 모든 객체의 핸들러를 실행한다
    lda satb_back_lo                            ; E5D6 AD E0 26
    sec                                         ; E5D9 38
    sbc satb_front_lo                           ; E5DA ED DE 26
    sta satb_back_lo                            ; E5DD 8D E0 26
    lda satb_back_hi                            ; E5E0 AD E1 26
    sbc satb_front_hi                           ; E5E3 ED DF 26
    sta satb_back_hi                            ; E5E6 8D E1 26
    bcc L_00_E612                               ; E5E9 90 27            | 빌림이 있으면(음수) → L_00_E612
    lda #$00                                    ; E5EB A9 00
    sta irq_vdc_ar                              ; E5ED 85 02            | irq_vdc_ar: VBlank 논리가 고른 VDC 레지스터 번호 사본
    sta a:VDC_AR                                ; E5EF 8D 00 00         | VDC_AR: 쓰기=레지스터 선택, 읽기=상태
    lda satb_front_lo                           ; E5F2 AD DE 26
    sta a:VDC_DL                                ; E5F5 8D 02 00         | VDC_DL: VDC 데이터 하위
    lda satb_front_hi                           ; E5F8 AD DF 26
    sta a:VDC_DH                                ; E5FB 8D 03 00         | VDC_DH: VDC 데이터 상위
    lda #$02                                    ; E5FE A9 02
    sta irq_vdc_ar                              ; E600 85 02
    sta a:VDC_AR                                ; E602 8D 00 00
    lda satb_back_lo                            ; E605 AD E0 26
L_00_E608:
    stz a:VDC_DL                                ; E608 9C 02 00
    stz a:VDC_DH                                ; E60B 9C 03 00
    dec a                                       ; E60E 3A
    bne L_00_E608                               ; E60F D0 F7            | A 감소 결과가 아직 0이 아니면 → L_00_E608
    cli                                         ; E611 58
L_00_E612:
    lda raster_wait                             ; E612 AD 16 22         | raster_wait: VBlank에서 $FF, 첫 래스터 분할에서 0. 0이 된 뒤 동적 패턴을 전송한다
    bne L_00_E612                               ; E615 D0 FB            | raster_wait ≠ 0이면 → L_00_E612
    jsr dyn_sprites_upload                      ; E617 20 2F E0         | 이번 프레임에 요청된 동적 스프라이트 패턴($2217 목록, 개수 $2F)을 VRAM에 복사한다
    rts                                         ; E61A 60


; MPR2–6을 $33–$37에 저장하고 기본값(뱅크 1–5)으로 바꾼다. VBlank 처리 시작용.
mpr_save_set_default:
    tma #$04                                    ; E61B 43 04
    sta mpr2_save                               ; E61D 85 33            | mpr2_save: $33–$37. VBlank 논리 동안 보관하는 MPR2–MPR6
    tma #$08                                    ; E61F 43 08
    sta $34                                     ; E621 85 34
    tma #$10                                    ; E623 43 10
    sta $35                                     ; E625 85 35
    tma #$20                                    ; E627 43 20
    sta $36                                     ; E629 85 36
    tma #$40                                    ; E62B 43 40
    sta $37                                     ; E62D 85 37
    lda #$01                                    ; E62F A9 01
    tam #$04                                    ; E631 53 04
    inc a                                       ; E633 1A
    tam #$08                                    ; E634 53 08
    inc a                                       ; E636 1A
    tam #$10                                    ; E637 53 10
    inc a                                       ; E639 1A
    tam #$20                                    ; E63A 53 20
    inc a                                       ; E63C 1A
    tam #$40                                    ; E63D 53 40
    rts                                         ; E63F 60


; $33–$37에서 MPR2–6을 되돌린다. VBlank 처리 끝용.
mpr_restore:
    lda mpr2_save                               ; E640 A5 33            | mpr2_save: $33–$37. VBlank 논리 동안 보관하는 MPR2–MPR6
    tam #$04                                    ; E642 53 04
    lda $34                                     ; E644 A5 34
    tam #$08                                    ; E646 53 08
    lda $35                                     ; E648 A5 35
    tam #$10                                    ; E64A 53 10
    lda $36                                     ; E64C A5 36
    tam #$20                                    ; E64E 53 20
    lda $37                                     ; E650 A5 37
    tam #$40                                    ; E652 53 40
    rts                                         ; E654 60


; MPR2에 사운드 뱅크 $4C를 놓고 다음 라벨로 이어져 사운드를 초기화한다. 리셋 때만 호출된다.
snd_init_call:
    lda #$4C                                    ; E655 A9 4C
    tam #$04                                    ; E657 53 04

; snd_init(사운드 초기화)를 부르고 MPR2를 뱅크 1로 되돌린다.
call_snd_bank4c_a:
    jsr snd_init                                ; E659 20 49 40         | 리셋 때 한 번 호출($E659)
    lda #$01                                    ; E65C A9 01
    tam #$04                                    ; E65E 53 04
    rts                                         ; E660 60


; MPR2–4를 저장하고 뱅크 $4C–$4E를 놓은 뒤 다음 라벨로 이어진다. 매 VBlank 호출.
snd_vblank_call:
    tma #$04                                    ; E661 43 04
    pha                                         ; E663 48
    tma #$08                                    ; E664 43 08
    pha                                         ; E666 48
    tma #$10                                    ; E667 43 10
    pha                                         ; E669 48
    lda #$4C                                    ; E66A A9 4C
    tam #$04                                    ; E66C 53 04
    inc a                                       ; E66E 1A
    tam #$08                                    ; E66F 53 08
    inc a                                       ; E671 1A
    tam #$10                                    ; E672 53 10

; snd_vblank를 부르고 MPR2–4를 스택에서 되돌린다.
call_snd_bank4c_b:
    jsr snd_vblank                              ; E674 20 78 42         | 매 프레임($E674, game_vblank_logic 안) 호출되는 드라이버 본체
    pla                                         ; E677 68
    tam #$10                                    ; E678 53 10
    pla                                         ; E67A 68
    tam #$08                                    ; E67B 53 08
    pla                                         ; E67D 68
    tam #$04                                    ; E67E 53 04
    rts                                         ; E680 60


; 타이머 인터럽트. 요청을 지우고 인터럽트를 허용한 뒤 MPR2/3에 뱅크 $09/$0A를 놓고 snd_timer로 이어진다.
isr_timer:
    sta IRQ_STATUS                              ; E681 8D 03 14         | IRQ_STATUS: 인터럽트 상태, 쓰면 타이머 인터럽트 해제
    cli                                         ; E684 58
    pha                                         ; E685 48
    tma #$04                                    ; E686 43 04
    pha                                         ; E688 48
    tma #$08                                    ; E689 43 08
    pha                                         ; E68B 48
    lda #$09                                    ; E68C A9 09
    tam #$04                                    ; E68E 53 04
    inc a                                       ; E690 1A
    tam #$08                                    ; E691 53 08
    phy                                         ; E693 5A

; snd_timer를 부르고 Y, MPR3, MPR2, A를 되돌린 뒤 RTI.
call_snd_bank09:
    jsr snd_timer                               ; E694 20 00 51         | 타이머 IRQ($E694)마다 $6E/$6F의 바이트 하나를 PSG 채널 5의 DDA로 보내고 포인터를 1…
    ply                                         ; E697 7A
    pla                                         ; E698 68
    tam #$08                                    ; E699 53 08
    pla                                         ; E69B 68
    tam #$04                                    ; E69C 53 04
    pla                                         ; E69E 68
    rti                                         ; E69F 40


; RTI만 한다. IRQ2/BRK와 NMI 벡터가 가리킨다.
isr_irq2_brk_nmi:
    rti                                         ; E6A0 40 [ghidra]


; VDC 인터럽트. 상태 bit5(VBlank)면 $E72B로, bit2(래스터)면 화면 분할을 처리한다.
; 분할이 하나면 줄 48에서 BXR=$4F/50, CR=$CC(스프라이트 켬). $0C≠0(시차 스크롤, 3면·5면)이면 줄 48에서 BXR=$55/56,
; 다음 분할($0E/0F)에서 BXR=$4F/50으로 두 번 나눈다. $0D bit0이 순서를 센다.
isr_irq1:
    pha                                         ; E6A1 48
    lda a:VDC_AR                                ; E6A2 AD 00 00         | VDC_AR: 쓰기=레지스터 선택, 읽기=상태
    bit #$20                                    ; E6A5 89 20
    beq L_00_E6AC                               ; E6A7 F0 03            | 비트가 꺼져 있으면 → L_00_E6AC
    jmp irq1_vblank_entry                       ; E6A9 4C 2B E7         | → $04≠0(이전 프레임 처리가 아직 실행 중)이면 CR=$8C와 HUD용 BXR만 다시 쓰고 끝내 그…

L_00_E6AC:
    bit #$04                                    ; E6AC 89 04
    bne L_00_E6B2                               ; E6AE D0 02            | 비트가 켜져 있으면 → L_00_E6B2
    pla                                         ; E6B0 68 [ghidra]
    rti                                         ; E6B1 40 [ghidra]

L_00_E6B2:
    lda parallax_split_on                       ; E6B2 A5 0C            | parallax_split_on: 0이 아니면 화면을 두 번 나눠 위 배경을 느리게 스크롤한다
    beq L_00_E700                               ; E6B4 F0 4A            | parallax_split_on = 0이면 → L_00_E700
    lda parallax_split_phase                    ; E6B6 A5 0D            | parallax_split_phase: 두 분할 중 몇 번째인지 세는 값(bit0)
    and #$01                                    ; E6B8 29 01
    bne L_00_E6DE                               ; E6BA D0 22            | 비트가 켜져 있으면 → L_00_E6DE
    lda #$07                                    ; E6BC A9 07
    sta a:VDC_AR                                ; E6BE 8D 00 00
    lda scroll_parallax_x_lo                    ; E6C1 A5 55            | scroll_parallax_x_lo: 시차 배경 구역의 BXR 하위
    sta a:VDC_DL                                ; E6C3 8D 02 00         | VDC_DL: VDC 데이터 하위
    lda scroll_parallax_x_hi                    ; E6C6 A5 56            | scroll_parallax_x_hi: 시차 배경 구역의 BXR 상위
    sta a:VDC_DH                                ; E6C8 8D 03 00         | VDC_DH: VDC 데이터 상위
    lda #$06                                    ; E6CB A9 06
    sta a:VDC_AR                                ; E6CD 8D 00 00
    lda parallax_split_line_lo                  ; E6D0 A5 0E            | parallax_split_line_lo: 두 번째 분할의 RCR 값 하위
    sta a:VDC_DL                                ; E6D2 8D 02 00
    lda parallax_split_line_hi                  ; E6D5 A5 0F            | parallax_split_line_hi: 두 번째 분할의 RCR 값 상위
    sta a:VDC_DH                                ; E6D7 8D 03 00
    inc parallax_split_phase                    ; E6DA E6 0D
    bra L_00_E70F                               ; E6DC 80 31

L_00_E6DE:
    lda #$07                                    ; E6DE A9 07
    sta a:VDC_AR                                ; E6E0 8D 00 00
    lda scroll_main_x_lo                        ; E6E3 A5 4F            | scroll_main_x_lo: 주 화면 구역의 BXR 하위(카메라 x/16)
    sta a:VDC_DL                                ; E6E5 8D 02 00
    lda scroll_main_x_hi                        ; E6E8 A5 50            | scroll_main_x_hi: 주 화면 구역의 BXR 상위
    sta a:VDC_DH                                ; E6EA 8D 03 00
    lda #$06                                    ; E6ED A9 06
    sta a:VDC_AR                                ; E6EF 8D 00 00
    lda #$70                                    ; E6F2 A9 70
    sta a:VDC_DL                                ; E6F4 8D 02 00
    lda #$00                                    ; E6F7 A9 00
    sta a:VDC_DH                                ; E6F9 8D 03 00
    inc parallax_split_phase                    ; E6FC E6 0D
    bra L_00_E719                               ; E6FE 80 19

L_00_E700:
    lda #$07                                    ; E700 A9 07
    sta a:VDC_AR                                ; E702 8D 00 00
    lda scroll_main_x_lo                        ; E705 A5 4F
    sta a:VDC_DL                                ; E707 8D 02 00
    lda scroll_main_x_hi                        ; E70A A5 50
    sta a:VDC_DH                                ; E70C 8D 03 00
L_00_E70F:
    lda #$05                                    ; E70F A9 05
    sta a:VDC_AR                                ; E711 8D 00 00
    lda #$CC                                    ; E714 A9 CC
    sta a:VDC_DL                                ; E716 8D 02 00
L_00_E719:
    stz raster_wait                             ; E719 9C 16 22         | raster_wait: VBlank에서 $FF, 첫 래스터 분할에서 0. 0이 된 뒤 동적 패턴을 전송한다
    lda vblank_busy                             ; E71C A5 04            | vblank_busy: VBlank 논리 실행 중 표시
    bne L_00_E724                               ; E71E D0 04            | vblank_busy ≠ 0이면 → L_00_E724
    lda main_vdc_ar                             ; E720 A5 01            | main_vdc_ar: 메인 루프(작업)가 고른 VDC 레지스터 번호 사본
    bra L_00_E726                               ; E722 80 02

L_00_E724:
    lda irq_vdc_ar                              ; E724 A5 02            | irq_vdc_ar: VBlank 논리가 고른 VDC 레지스터 번호 사본
L_00_E726:
    sta a:VDC_AR                                ; E726 8D 00 00
    pla                                         ; E729 68
    rti                                         ; E72A 40

; $04≠0(이전 프레임 처리가 아직 실행 중)이면 CR=$8C와 HUD용 BXR만 다시 쓰고 끝내 그 프레임의 논리를 건너뛴다.
; 0이면 vblank_handler로 간다.
irq1_vblank_entry:
    lda vblank_busy                             ; E72B A5 04            | vblank_busy: VBlank 논리 실행 중 표시
    beq vblank_handler                          ; E72D F0 20            | vblank_busy = 0이면 → vblank_handler
    lda #$05                                    ; E72F A9 05 [ghidra]
    sta a:VDC_AR                                ; E731 8D 00 00 [ghidra] | VDC_AR: 쓰기=레지스터 선택, 읽기=상태
    lda #$8C                                    ; E734 A9 8C [ghidra]
    sta a:VDC_DL                                ; E736 8D 02 00 [ghidra] | VDC_DL: VDC 데이터 하위
    lda #$07                                    ; E739 A9 07 [ghidra]
    sta a:VDC_AR                                ; E73B 8D 00 00 [ghidra]
    lda scroll_hud_x_lo                         ; E73E A5 51 [ghidra]   | scroll_hud_x_lo: 화면 위 48줄(HUD) 구역의 BXR 하위
    sta a:VDC_DL                                ; E740 8D 02 00 [ghidra]
    lda scroll_hud_x_hi                         ; E743 A5 52 [ghidra]   | scroll_hud_x_hi: HUD 구역의 BXR 상위
    sta a:VDC_DH                                ; E745 8D 03 00 [ghidra] | VDC_DH: VDC 데이터 상위
    lda irq_vdc_ar                              ; E748 A5 02 [ghidra]   | irq_vdc_ar: VBlank 논리가 고른 VDC 레지스터 번호 사본
    sta a:VDC_AR                                ; E74A 8D 00 00 [ghidra]
    pla                                         ; E74D 68 [ghidra]
    rti                                         ; E74E 40 [ghidra]


; $04를 올리고 CR=$8C(스프라이트 끔), BXR=$51/52(HUD 구역)를 쓴 뒤 패드를 읽는다. 게임 중 RUN만 새로 눌리면
; 일시정지 $2707을 뒤집는다($0A≠0, $0B=0일 때).
; MPR과 $22–$27을 저장하고 game_vblank_logic을 부른 뒤 되돌린다.
vblank_handler:
    phx                                         ; E74F DA
    phy                                         ; E750 5A
    inc vblank_busy                             ; E751 E6 04            | vblank_busy: VBlank 논리 실행 중 표시
    lda #$05                                    ; E753 A9 05
    sta irq_vdc_ar                              ; E755 85 02            | irq_vdc_ar: VBlank 논리가 고른 VDC 레지스터 번호 사본
    sta a:VDC_AR                                ; E757 8D 00 00         | VDC_AR: 쓰기=레지스터 선택, 읽기=상태
    lda #$8C                                    ; E75A A9 8C
    sta a:VDC_DL                                ; E75C 8D 02 00         | VDC_DL: VDC 데이터 하위
    lda #$07                                    ; E75F A9 07
    sta irq_vdc_ar                              ; E761 85 02
    sta a:VDC_AR                                ; E763 8D 00 00
    lda scroll_hud_x_lo                         ; E766 A5 51            | scroll_hud_x_lo: 화면 위 48줄(HUD) 구역의 BXR 하위
    sta a:VDC_DL                                ; E768 8D 02 00
    lda scroll_hud_x_hi                         ; E76B A5 52            | scroll_hud_x_hi: HUD 구역의 BXR 상위
    sta a:VDC_DH                                ; E76D 8D 03 00         | VDC_DH: VDC 데이터 상위
    lda #$FF                                    ; E770 A9 FF
    sta raster_wait                             ; E772 8D 16 22         | raster_wait: VBlank에서 $FF, 첫 래스터 분할에서 0. 0이 된 뒤 동적 패턴을 전송한다
    jsr joypad_read                             ; E775 20 02 F8         | 멀티탭 5포트를 읽어 $5D+n=누르고 있는 버튼, $62+n=이전 값, $67+n=새로 눌린 버튼을…
    lda game_active                             ; E778 AD 08 27         | game_active: 0이면 데모
    beq L_00_E793                               ; E77B F0 16            | game_active = 0이면 → L_00_E793
    lda pause_block                             ; E77D A5 0B            | pause_block: 0이 아니면 일시정지 금지
    bne L_00_E793                               ; E77F D0 12            | pause_block ≠ 0이면 → L_00_E793
    lda pause_allowed                           ; E781 A5 0A            | pause_allowed: 0이 아니면 RUN 일시정지 허용
    beq L_00_E793                               ; E783 F0 0E            | pause_allowed = 0이면 → L_00_E793
    lda pad_pressed                             ; E785 A5 67            | pad_pressed: 새로 눌린 버튼
    cmp #$08                                    ; E787 C9 08
    bne L_00_E793                               ; E789 D0 08            | A ≠ $08이면 → L_00_E793
    lda game_paused                             ; E78B AD 07 27         | game_paused: 0이 아니면 일시정지
    eor #$FF                                    ; E78E 49 FF
    sta game_paused                             ; E790 8D 07 27
L_00_E793:
    jsr mpr_save_set_default                    ; E793 20 1B E6         | MPR2–6을 $33–$37에 저장하고 기본값(뱅크 1–5)으로 바꾼다
    tii $2022, $2000+irq_save_22_27, $0006      ; E796 73 22 20 28 20 06 00
    jsr game_vblank_logic                       ; E79D 20 97 E5         | 한 프레임의 처리: 팔레트 전송 → 사운드 → (일시정지 $2707≠0이면 끝) → 프레임 카운터…
    tii $2000+irq_save_22_27, $2022, $0006      ; E7A0 73 28 20 22 20 06 00
    sei                                         ; E7A7 78
    dec vblank_busy                             ; E7A8 C6 04
    jsr mpr_restore                             ; E7AA 20 40 E6         | $33–$37에서 MPR2–6을 되돌린다
    lda main_vdc_ar                             ; E7AD A5 01            | main_vdc_ar: 메인 루프(작업)가 고른 VDC 레지스터 번호 사본
    sta a:VDC_AR                                ; E7AF 8D 00 00
    cli                                         ; E7B2 58
    ply                                         ; E7B3 7A
    plx                                         ; E7B4 FA
    pla                                         ; E7B5 68
    rti                                         ; E7B6 40


; 슬롯 0부터 $298F 연결을 따라 모든 객체의 핸들러를 실행한다. 각 깊이의 현재 슬롯을 $3131에, 직전 슬롯을 $220E에
; 두며 깊이 0(루트)으로 돌아오면 끝난다.
objects_update:
    ldx #$00                                    ; E7B7 A2 00
L_00_E7B9:
    jsr object_dispatch                         ; E7B9 20 D4 E7         | obj_type[X]*2로 object_handler_table을 찾아 그 핸들러로 점프한다
    lda obj_tree_depth,x                        ; E7BC BD 50 29         | obj_tree_depth: bit0-4 트리 깊이, bit6 정지(job_e87a 대기)
    and #$1F                                    ; E7BF 29 1F
    tay                                         ; E7C1 A8
    lda obj_next_slot,x                         ; E7C2 BD 8F 29         | obj_next_slot: 갱신 순서의 다음 슬롯
    sax                                         ; E7C5 22
    sta depth_slot,y                            ; E7C6 99 31 31         | depth_slot: 깊이별 현재 슬롯
    sta obj_prev_slot                           ; E7C9 8D 0E 22         | obj_prev_slot: 갱신 순회에서 직전 슬롯
    lda obj_tree_depth,x                        ; E7CC BD 50 29
    and #$1F                                    ; E7CF 29 1F
    bne L_00_E7B9                               ; E7D1 D0 E6            | $1F 비트 중 하나라도 1이면 → L_00_E7B9
    rts                                         ; E7D3 60


; obj_type[X]*2로 object_handler_table을 찾아 그 핸들러로 점프한다. $26/27, $220F/10을 쓴다.
object_dispatch:
    lda obj_type,x                              ; E7D4 BD 11 29         | obj_type: 객체 번호
    stz $27                                     ; E7D7 64 27
    asl a                                       ; E7D9 0A
    rol $27                                     ; E7DA 26 27
    sta $26                                     ; E7DC 85 26
    lda $26                                     ; E7DE A5 26
    clc                                         ; E7E0 18
    adc #<object_handler_table                  ; E7E1 69 80
    sta $26                                     ; E7E3 85 26
    lda $27                                     ; E7E5 A5 27
    adc #>object_handler_table                  ; E7E7 69 6C
    sta $27                                     ; E7E9 85 27
    cly                                         ; E7EB C2
    lda ($26),y                                 ; E7EC B1 26
    sta obj_handler_lo                          ; E7EE 8D 0F 22         | obj_handler_lo: object_dispatch의 간접 점프 주소 하위
    iny                                         ; E7F1 C8
    lda ($26),y                                 ; E7F2 B1 26
    sta $2210                                   ; E7F4 8D 10 22
    jmp (obj_handler_lo)                        ; E7F7 6C 0F 22


; 자식이 없으면 C=1. 있으면 바로 뒤 자식의 번호를 0으로 해서 한 프레임에 하나씩 없애고 C=0.
; 자식의 $2950 bit5(삭제 보호)나 bit6(작업 대기로 정지)이 서 있으면 없애지 않고 C=0으로 기다린다.
obj_remove_children:
    jsr obj_has_no_child                        ; E7FA 20 45 E8         | 바로 뒤 슬롯의 깊이가 자신보다 깊지 않으면(자식 없음) C=1, 자식이 있으면 C=0.…
    bcc L_00_E800                               ; E7FD 90 01            | 자식 객체가 있으면 → L_00_E800
    rts                                         ; E7FF 60

L_00_E800:
    lda #$20                                    ; E800 A9 20
    bit $23                                     ; E802 24 23
    beq L_00_E807                               ; E804 F0 01
    rts                                         ; E806 60

L_00_E807:
    lda #$40                                    ; E807 A9 40
    bit $23                                     ; E809 24 23
    beq L_00_E80E                               ; E80B F0 01
    rts                                         ; E80D 60 [ghidra]

L_00_E80E:
    cla                                         ; E80E 62
    sta obj_type,y                              ; E80F 99 11 29         | obj_type: 다른 객체(Y)의 값. 객체 번호
    lda $22                                     ; E812 A5 22
    sta obj_tree_depth,y                        ; E814 99 50 29         | obj_tree_depth: 다른 객체(Y)의 값. bit0-4 트리 깊이, bit6 정지(job_e87a 대기)
    rts                                         ; E817 60


; 삭제 처리. 자기 자식부터 모두 없앤 뒤 연결 목록에서 자신을 빼고 슬롯을 큐에 돌려준다. X는 직전 슬롯($220E)이
; 된다.
obj_00_unlink:
    jsr obj_remove_children                     ; E818 20 FA E7         | 자식이 없으면 C=1. 있으면 바로 뒤 자식의 번호를 0으로 해서 한 프레임에 하나씩…
    bcs L_00_E81E                               ; E81B B0 01            | obj_remove_children 결과가 C=1이면 → L_00_E81E
    rts                                         ; E81D 60

L_00_E81E:
    phx                                         ; E81E DA
    ldx obj_prev_slot                           ; E81F AE 0E 22         | obj_prev_slot: 갱신 순회에서 직전 슬롯
    tya                                         ; E822 98
    sta obj_next_slot,x                         ; E823 9D 8F 29         | obj_next_slot: 갱신 순서의 다음 슬롯
    pla                                         ; E826 68
    jmp obj_slot_free                           ; E827 4C AA E4         | → A=슬롯 번호를 빈 슬롯 큐 $30F1의 끝($47)에 넣는다

; 현재 객체의 번호를 0으로 한다. 다음 갱신 때 obj_type_00이 슬롯을 회수한다.
obj_remove:
    lda #$00                                    ; E82A A9 00            | 객체 번호 변경: $00 = obj_00_unlink
    sta obj_type,x                              ; E82C 9D 11 29         | obj_type: 객체 번호
    rts                                         ; E82F 60

; 현재 객체의 번호를 $1E로 한다. 자식이 모두 사라진 뒤 자신도 제거된다.
obj_remove_tree:
    lda #$1E                                    ; E830 A9 1E            | 객체 번호 변경: $1E = obj_1e_remove_when_childless
    sta obj_type,x                              ; E832 9D 11 29         | obj_type: 객체 번호
    rts                                         ; E835 60

    lda #$1F                                    ; E836 A9 1F [orphan]   | 객체 번호 변경: $1F = obj_1f_frozen
    sta obj_type,x                              ; E838 9D 11 29 [orphan]

; 정지 상태. 아무것도 하지 않는다. obj_change_after_jobs가 번호를 바꿔 줄 때까지 쓰인다.
obj_1f_frozen:
    rts                                         ; E83B 60


; 자식이 없어질 때까지 기다렸다가 자신을 제거한다(번호 0).
obj_1e_remove_when_childless:
    jsr obj_has_no_child                        ; E83C 20 45 E8         | 바로 뒤 슬롯의 깊이가 자신보다 깊지 않으면(자식 없음) C=1, 자식이 있으면 C=0.…
    bcs obj_default_e842                        ; E83F B0 01            | 자식 객체가 없으면 → obj_default_e842
    rts                                         ; E841 60 [ghidra]


; 핸들러가 없는 번호의 기본 처리. 자신을 즉시 제거한다.
obj_default_e842:
    jmp obj_remove                              ; E842 4C 2A E8         | → 현재 객체의 번호를 0으로 한다


; 바로 뒤 슬롯의 깊이가 자신보다 깊지 않으면(자식 없음) C=1, 자식이 있으면 C=0. Y=다음 슬롯, $22=그 깊이, $23=그
; $2950 전체.
obj_has_no_child:
    ldy obj_next_slot,x                         ; E845 BC 8F 29         | obj_next_slot: 갱신 순서의 다음 슬롯
    lda obj_tree_depth,y                        ; E848 B9 50 29         | obj_tree_depth: 다른 객체(Y)의 값. bit0-4 트리 깊이, bit6 정지(job_e87a 대기)
    sta $23                                     ; E84B 85 23
    and #$1F                                    ; E84D 29 1F
    sta $22                                     ; E84F 85 22
    lda obj_tree_depth,x                        ; E851 BD 50 29         | obj_tree_depth: bit0-4 트리 깊이, bit6 정지(job_e87a 대기)
    and #$1F                                    ; E854 29 1F
    cmp $22                                     ; E856 C5 22
    rts                                         ; E858 60

; A=바꿀 번호. 자신을 $1F로 바꾸고 $2950 bit6을 세운 뒤 큐에 레코드 2개(job_apply_obj_change, 슬롯·번호)를 넣는다.
; 앞서 넣은 작업이 모두 끝나야 번호가 바뀐다.
obj_change_after_jobs:
    pha                                         ; E859 48
    lda #$1F                                    ; E85A A9 1F            | 객체 번호 변경: $1F = obj_1f_frozen
    sta obj_type,x                              ; E85C 9D 11 29         | obj_type: 객체 번호
    lda obj_tree_depth,x                        ; E85F BD 50 29         | obj_tree_depth: bit0-4 트리 깊이, bit6 정지(job_e87a 대기)
    ora #$40                                    ; E862 09 40
    sta obj_tree_depth,x                        ; E864 9D 50 29
    lda #<job_apply_obj_change                  ; E867 A9 7A            | job_apply_obj_change의 주소: 큐에서 레코드를 하나 더 꺼내 $24=슬롯의 obj_type을 $22로…
    sta $24                                     ; E869 85 24
    lda #>job_apply_obj_change                  ; E86B A9 E8
    sta $25                                     ; E86D 85 25
    jsr job_enqueue                             ; E86F 20 AA E1         | $24/$25(핸들러)와 $22/$23(인자)을 256바이트 링 $2811에 넣고 쓰기 인덱스 $45를 4…
    stx $24                                     ; E872 86 24
    pla                                         ; E874 68
    sta $22                                     ; E875 85 22
    jmp job_enqueue                             ; E877 4C AA E1         | → $24/$25(핸들러)와 $22/$23(인자)을 256바이트 링 $2811에 넣고 쓰기 인덱스 $45를 4…


; 큐에서 레코드를 하나 더 꺼내 $24=슬롯의 obj_type을 $22로 바꾸고 $2950 bit6(정지)을 푼다.
job_apply_obj_change:
    jsr job_dequeue                             ; E87A 20 88 E1         | 작업 큐가 빌 때까지 기다렸다가(바쁜 대기) 4바이트 레코드를 꺼낸다: $24/$25=핸들러…
    lda $22                                     ; E87D A5 22
    ldy $24                                     ; E87F A4 24
    sta obj_type,y                              ; E881 99 11 29         | obj_type: 다른 객체(Y)의 값. 객체 번호
    lda obj_tree_depth,y                        ; E884 B9 50 29         | obj_tree_depth: 다른 객체(Y)의 값. bit0-4 트리 깊이, bit6 정지(job_e87a 대기)
    and #$BF                                    ; E887 29 BF
    sta obj_tree_depth,y                        ; E889 99 50 29         | obj_tree_depth: 다른 객체(Y)의 값. bit0-4 트리 깊이, bit6 정지(job_e87a 대기)
    rts                                         ; E88C 60


; vram_clear로 BAT를 지운다. 이어서 인자 $22 bit7을 검사하지만 양쪽 다 RTS라 인자는 효과가 없다.
job_vram_clear:
    jsr vram_clear                              ; E88D 20 E2 F8         | BAT 2048칸을 빈 타일 $0080으로 채운다
    lda #$80                                    ; E890 A9 80
    bit $22                                     ; E892 24 22
    beq L_00_E897                               ; E894 F0 01
    rts                                         ; E896 60 [ghidra]

L_00_E897:
    rts                                         ; E897 60


; 전원 직후 화면: 글꼴 타일, 배경 팔레트 세트 8, 타일 $21개(원본 $3A6A→VRAM $0D00), script_057CD(16x8칸 그림)를
; 올린다. 타일을 풀어 보면 "irem / IREM CORPORATION" 로고다.
job_load_company_logo:
    jsr load_font_tiles                         ; E898 20 AA EE         | 글꼴·HUD 타일 $50개(ROM $40000)를 VRAM $0800에 푼다
    lda #$08                                    ; E89B A9 08
    jsr load_bg_palette_set                     ; E89D 20 BB EC         | A=세트 번호
    lda #$6A                                    ; E8A0 A9 6A
    sta $26                                     ; E8A2 85 26
    lda #$3A                                    ; E8A4 A9 3A
    sta $27                                     ; E8A6 85 27
    lda #$21                                    ; E8A8 A9 21
    sta $22                                     ; E8AA 85 22
    lda #$00                                    ; E8AC A9 00
    sta $23                                     ; E8AE 85 23
    lda #$00                                    ; E8B0 A9 00
    sta $24                                     ; E8B2 85 24
    lda #$0D                                    ; E8B4 A9 0D
    sta $25                                     ; E8B6 85 25
    stz $10                                     ; E8B8 64 10
    jsr tiles_unpack_to_vram                    ; E8BA 20 F1 EE         | 압축 배경 타일을 VRAM에 푼다
    lda #<script_057CD                          ; E8BD A9 CD
    sta $22                                     ; E8BF 85 22
    lda #>script_057CD                          ; E8C1 A9 77
    sta $23                                     ; E8C3 85 23
    jsr job_script_draw                         ; E8C5 20 CB EF         | $22/23=스크립트
    rts                                         ; E8C8 60


; 타이틀 화면: 글꼴 타일, 배경 팔레트 세트 5, 타일 $13F개(원본 $082C→VRAM $0D00), script_05484(32x13칸 VIGILANTE
; 로고와 도시)를 올린다.
job_load_title:
    jsr load_font_tiles                         ; E8C9 20 AA EE         | 글꼴·HUD 타일 $50개(ROM $40000)를 VRAM $0800에 푼다
    lda #$05                                    ; E8CC A9 05
    jsr load_bg_palette_set                     ; E8CE 20 BB EC         | A=세트 번호
    lda #$2C                                    ; E8D1 A9 2C
    sta $26                                     ; E8D3 85 26
    lda #$08                                    ; E8D5 A9 08
    sta $27                                     ; E8D7 85 27
    lda #$3F                                    ; E8D9 A9 3F
    sta $22                                     ; E8DB 85 22
    lda #$01                                    ; E8DD A9 01
    sta $23                                     ; E8DF 85 23
    lda #$00                                    ; E8E1 A9 00
    sta $24                                     ; E8E3 85 24
    lda #$0D                                    ; E8E5 A9 0D
    sta $25                                     ; E8E7 85 25
    stz $10                                     ; E8E9 64 10
    jsr tiles_unpack_to_vram                    ; E8EB 20 F1 EE         | 압축 배경 타일을 VRAM에 푼다
    lda #<script_05484                          ; E8EE A9 84
    sta $22                                     ; E8F0 85 22
    lda #>script_05484                          ; E8F2 A9 74
    sta $23                                     ; E8F4 85 23
    jsr job_script_draw                         ; E8F6 20 CB EF         | $22/23=스크립트
    rts                                         ; E8F9 60


; $22=배경 팔레트 세트, $23=스프라이트 팔레트 세트를 함께 올린다.
job_load_palettes:
    lda $23                                     ; E8FA A5 23
    pha                                         ; E8FC 48
    lda $22                                     ; E8FD A5 22
    jsr load_bg_palette_set                     ; E8FF 20 BB EC         | A=세트 번호
    pla                                         ; E902 68
    jmp load_spr_palette_set                    ; E903 4C DB EC         | → A=세트 번호


; $22=배경 팔레트 세트 번호를 올린다.
job_load_bg_palette:
    lda $22                                     ; E906 A5 22
    jmp load_bg_palette_set                     ; E908 4C BB EC         | → A=세트 번호


; $22=스프라이트 팔레트 세트 번호를 올린다. 보스·오토바이 등장 때 쓴다.
job_load_spr_palette:
    lda $22                                     ; E90B A5 22
    jmp load_spr_palette_set                    ; E90D 4C DB EC         | → A=세트 번호


; 면 사이 그림(16x16타일)을 BAT (열 8, 행 8)에 그린다. 타일은 이미 올라가 있어야 한다. $22≠0이면 screen_0, 0이면
; $20 뒤의 screen_1.
job_intro_picture_draw:
    lda $22                                     ; E910 A5 22
    pha                                         ; E912 48
    bra intro_picture_draw_body                 ; E913 80 2E            | → 스택의 선택값으로 screen_0/screen_1을 고르고 4x4 메타타일(한 개 4x4타일)을 뱅크…


; 배경·스프라이트 팔레트 세트 6과 타일 $75개(원본 $2DC2→VRAM $0D00)를 올린 뒤 job_intro_picture_draw와 같은
; 그리기를 한다. $22의 뜻도 같다.
job_intro_picture_load:
    lda $22                                     ; E915 A5 22
    pha                                         ; E917 48
    lda #$06                                    ; E918 A9 06
    sta $22                                     ; E91A 85 22
    jsr job_load_bg_palette                     ; E91C 20 06 E9         | $22=배경 팔레트 세트 번호를 올린다
    lda #$06                                    ; E91F A9 06
    sta $22                                     ; E921 85 22
    jsr job_load_spr_palette                    ; E923 20 0B E9         | $22=스프라이트 팔레트 세트 번호를 올린다
    lda #$C2                                    ; E926 A9 C2
    sta $26                                     ; E928 85 26
    lda #$2D                                    ; E92A A9 2D
    sta $27                                     ; E92C 85 27
    lda #$75                                    ; E92E A9 75
    sta $22                                     ; E930 85 22
    lda #$00                                    ; E932 A9 00
    sta $23                                     ; E934 85 23
    lda #$00                                    ; E936 A9 00
    sta $24                                     ; E938 85 24
    lda #$0D                                    ; E93A A9 0D
    sta $25                                     ; E93C 85 25
    stz $10                                     ; E93E 64 10
    jsr tiles_unpack_to_vram                    ; E940 20 F1 EE         | 압축 배경 타일을 VRAM에 푼다
; 스택의 선택값으로 screen_0/screen_1을 고르고 4x4 메타타일(한 개 4x4타일)을 뱅크 $4F에서 읽어 BAT $0208부터
; 그린다. $41=남은 행, $42=남은 열.
intro_picture_draw_body:
    lda #$04                                    ; E943 A9 04
    sta intro_picture_rows                      ; E945 85 41            | intro_picture_rows: 면 사이 그림의 남은 메타타일 행 수
    lda #<screen_0                              ; E947 A9 00
    sta intro_picture_ptr_lo                    ; E949 85 3F            | intro_picture_ptr_lo: 면 사이 그림의 메타타일 표 주소 하위
    lda #>screen_0                              ; E94B A9 C0
    sta intro_picture_ptr_hi                    ; E94D 85 40            | intro_picture_ptr_hi: 면 사이 그림의 메타타일 표 주소 상위
    pla                                         ; E94F 68
    bne L_00_E95E                               ; E950 D0 0C
    lda intro_picture_ptr_lo                    ; E952 A5 3F
    clc                                         ; E954 18
    adc #$20                                    ; E955 69 20
    sta intro_picture_ptr_lo                    ; E957 85 3F
    cla                                         ; E959 62
    adc intro_picture_ptr_hi                    ; E95A 65 40
    sta intro_picture_ptr_hi                    ; E95C 85 40
L_00_E95E:
    lda #$08                                    ; E95E A9 08
    sta $24                                     ; E960 85 24
    lda #$02                                    ; E962 A9 02
    sta $25                                     ; E964 85 25
    cly                                         ; E966 C2
L_00_E967:
    lda $24                                     ; E967 A5 24
    pha                                         ; E969 48
    lda $25                                     ; E96A A5 25
    pha                                         ; E96C 48
    lda #$04                                    ; E96D A9 04
    sta intro_picture_cols                      ; E96F 85 42            | intro_picture_cols: 면 사이 그림의 남은 메타타일 열 수
L_00_E971:
    lda #$4F                                    ; E971 A9 4F
    tam #$40                                    ; E973 53 40
    lda (intro_picture_ptr_lo),y                ; E975 B1 3F
    sta $26                                     ; E977 85 26
    iny                                         ; E979 C8
    lda (intro_picture_ptr_lo),y                ; E97A B1 3F
    sta $27                                     ; E97C 85 27
    iny                                         ; E97E C8
    lda #$05                                    ; E97F A9 05
L_00_E981:
    asl $26                                     ; E981 06 26
    rol $27                                     ; E983 26 27
    dec a                                       ; E985 3A
    bne L_00_E981                               ; E986 D0 F9            | A 감소 결과가 아직 0이 아니면 → L_00_E981
    lda $26                                     ; E988 A5 26
    clc                                         ; E98A 18
    adc #$00                                    ; E98B 69 00
    sta $26                                     ; E98D 85 26
    lda $27                                     ; E98F A5 27
    adc #$00                                    ; E991 69 00
    sta $27                                     ; E993 85 27
    phy                                         ; E995 5A
    jsr metatile_draw                           ; E996 20 51 EC         | $26/27의 4x4 메타타일(워드 16개)에 $0050을 더해 BAT $24/25에 그린다
    ply                                         ; E999 7A
    dec intro_picture_cols                      ; E99A C6 42
    bne L_00_E971                               ; E99C D0 D3            | intro_picture_cols 감소 결과가 아직 0이 아니면 → L_00_E971
    pla                                         ; E99E 68
    sta $25                                     ; E99F 85 25
    pla                                         ; E9A1 68
    sta $24                                     ; E9A2 85 24
    lda $24                                     ; E9A4 A5 24
    clc                                         ; E9A6 18
    adc #$04                                    ; E9A7 69 04
    sta $24                                     ; E9A9 85 24
    cla                                         ; E9AB 62
    adc $25                                     ; E9AC 65 25
    sta $25                                     ; E9AE 85 25
    dec intro_picture_rows                      ; E9B0 C6 41
    bne L_00_E967                               ; E9B2 D0 B3            | intro_picture_rows 감소 결과가 아직 0이 아니면 → L_00_E967
    rts                                         ; E9B4 60


; 스테이지 화면 전체를 올린다: 글꼴, 스테이지 타일, 스프라이트 목록, 팔레트, 지도 시작 $53/54, 지도 16열, 카메라
; 시작 위치, HUD 문구, 하이스코어, 점수, 보스 게이지.
job_load_stage:
    jsr load_font_tiles                         ; E9B5 20 AA EE         | 글꼴·HUD 타일 $50개(ROM $40000)를 VRAM $0800에 푼다
    jsr load_stage_tiles                        ; E9B8 20 C6 EE         | stage_tiles_table의 5바이트 레코드로 현재 스테이지 배경 타일을 VRAM $0D00(타일…
    jsr load_stage_sprites                      ; E9BB 20 77 ED         | 현재 스테이지의 스프라이트 패턴 목록을 VRAM에 올린다
    jsr load_stage_palettes                     ; E9BE 20 9D EC         | stage_palette_sets에서 현재 스테이지의 배경·스프라이트 팔레트 세트 번호를 읽어 둘…
    lda stage_index                             ; E9C1 AD 53 27         | stage_index: 현재 면(0–4)
    asl a                                       ; E9C4 0A
    tay                                         ; E9C5 A8
    lda stage_map_table,y                       ; E9C6 B9 26 EB
    sta $2000+stage_map_ptr_lo                  ; E9C9 8D 53 20
    lda stage_map_table+1,y                     ; E9CC B9 27 EB
    sta $2000+stage_map_ptr_hi                  ; E9CF 8D 54 20
    cla                                         ; E9D2 62
L_00_E9D3:
    pha                                         ; E9D3 48
    sta $22                                     ; E9D4 85 22
    stz $23                                     ; E9D6 64 23
    jsr job_draw_map_column                     ; E9D8 20 30 EB         | $22=지도 열, $23=스테이지(로드 때는 0)
    pla                                         ; E9DB 68
    inc a                                       ; E9DC 1A
    cmp #$10                                    ; E9DD C9 10
    bne L_00_E9D3                               ; E9DF D0 F2            | A ≠ $10이면 → L_00_E9D3
    lda stage_x_min                             ; E9E1 AD 0B 27         | stage_x_min: 레벨 헤더: 플레이어·카메라 한계 이동의 x 상위 최솟값
    sta $26                                     ; E9E4 85 26
    lda stage_x_max                             ; E9E6 AD 0C 27         | stage_x_max: 레벨 헤더: 같은 한계의 최댓값(미포함)
    sta $27                                     ; E9E9 85 27
    lda stage_walk_speed                        ; E9EB AD 09 27         | stage_walk_speed: 스테이지 진행 방향의 이동 속도(부호 있음)
    bmi L_00_E9F4                               ; E9EE 30 04            | stage_walk_speed의 bit7이 1이면 → L_00_E9F4
    lda $26                                     ; E9F0 A5 26
    sta $27                                     ; E9F2 85 27
L_00_E9F4:
    stz $26                                     ; E9F4 64 26
    jsr camera_follow_x                         ; E9F6 20 E8 48         | $26/$27(x)를 $0800–$67FF로 묶고 $1000을 빼 카메라로 쓴다
    lda #<script_051F6                          ; E9F9 A9 F6
    sta $22                                     ; E9FB 85 22
    lda #>script_051F6                          ; E9FD A9 71
    sta $23                                     ; E9FF 85 23
    jsr job_script_draw                         ; EA01 20 CB EF         | $22/23=스크립트
    lda #<script_05221                          ; EA04 A9 21
    sta $22                                     ; EA06 85 22
    lda #>script_05221                          ; EA08 A9 72
    sta $23                                     ; EA0A 85 23
    jsr job_script_draw                         ; EA0C 20 CB EF         | $22/23=스크립트
    lda #<script_05226                          ; EA0F A9 26
    sta $22                                     ; EA11 85 22
    lda #>script_05226                          ; EA13 A9 72
    sta $23                                     ; EA15 85 23
    jsr job_script_draw                         ; EA17 20 CB EF         | $22/23=스크립트
    lda boss_hp                                 ; EA1A AD DC 27         | boss_hp: 보스 체력
    sta $23                                     ; EA1D 85 23
    jsr job_draw_boss_gauge                     ; EA1F 20 BA EA         | $23=보스 체력(0–112)
    rts                                         ; EA22 60


; script_0522B로 남은 시간 2자리를 (열 $17, 행 5)에 쓴다.
job_draw_timer:
    lda #<script_0522B                          ; EA23 A9 2B
    sta $22                                     ; EA25 85 22
    lda #>script_0522B                          ; EA27 A9 72
    sta $23                                     ; EA29 85 23
    jmp job_script_draw                         ; EA2B 4C CB EF         | → $22/23=스크립트


; $23=잔기 수. 열 $1B, 행 4부터 두 칸 높이 아이콘(문자 $5B/$5C)을 잔기 수만큼 그리고 3개까지의 남는 자리는
; 공백으로 지운다. 팔레트 $A.
job_draw_lives:
    lda #$03                                    ; EA2E A9 03
    sec                                         ; EA30 38
    sbc $23                                     ; EA31 E5 23
    sta $10                                     ; EA33 85 10
    lda #$1B                                    ; EA35 A9 1B
    sta $11                                     ; EA37 85 11
    lda #$04                                    ; EA39 A9 04
    sta $12                                     ; EA3B 85 12
    lda #$A0                                    ; EA3D A9 A0
    sta $22                                     ; EA3F 85 22
L_00_EA41:
    dec $23                                     ; EA41 C6 23
    bmi L_00_EA74                               ; EA43 30 2F
    lda $11                                     ; EA45 A5 11
    sta $24                                     ; EA47 85 24
    lda $12                                     ; EA49 A5 12
    sta $25                                     ; EA4B 85 25
    jsr bat_addr_from_col_row                   ; EA4D 20 75 F0         | $24=열, $25=행 → $24/25 = 행*64+열
    lda #$5B                                    ; EA50 A9 5B
    jsr script_put_char                         ; EA52 20 0E F0         | 문자 A를 BAT 워드 ($22<<8)|(A+$70)로 $24/25에 쓰고 주소를 1 올린다
    lda $24                                     ; EA55 A5 24
    clc                                         ; EA57 18
    adc #$3F                                    ; EA58 69 3F
    sta $24                                     ; EA5A 85 24
    cla                                         ; EA5C 62
    adc $25                                     ; EA5D 65 25
    sta $25                                     ; EA5F 85 25
    lda #$5C                                    ; EA61 A9 5C
    jsr script_put_char                         ; EA63 20 0E F0         | 문자 A를 BAT 워드 ($22<<8)|(A+$70)로 $24/25에 쓰고 주소를 1 올린다
    lda $11                                     ; EA66 A5 11
    clc                                         ; EA68 18
    adc #$01                                    ; EA69 69 01
    sta $11                                     ; EA6B 85 11
    cla                                         ; EA6D 62
    adc $12                                     ; EA6E 65 12
    sta $12                                     ; EA70 85 12
    bra L_00_EA41                               ; EA72 80 CD

L_00_EA74:
    dec $10                                     ; EA74 C6 10
    bpl L_00_EA79                               ; EA76 10 01
    rts                                         ; EA78 60

L_00_EA79:
    lda $11                                     ; EA79 A5 11
    sta $24                                     ; EA7B 85 24
    lda $12                                     ; EA7D A5 12
    sta $25                                     ; EA7F 85 25
    jsr bat_addr_from_col_row                   ; EA81 20 75 F0         | $24=열, $25=행 → $24/25 = 행*64+열
    lda #$20                                    ; EA84 A9 20
    jsr script_put_char                         ; EA86 20 0E F0         | 문자 A를 BAT 워드 ($22<<8)|(A+$70)로 $24/25에 쓰고 주소를 1 올린다
    lda $24                                     ; EA89 A5 24
    clc                                         ; EA8B 18
    adc #$3F                                    ; EA8C 69 3F
    sta $24                                     ; EA8E 85 24
    cla                                         ; EA90 62
    adc $25                                     ; EA91 65 25
    sta $25                                     ; EA93 85 25
    lda #$20                                    ; EA95 A9 20
    jsr script_put_char                         ; EA97 20 0E F0         | 문자 A를 BAT 워드 ($22<<8)|(A+$70)로 $24/25에 쓰고 주소를 1 올린다
    lda $11                                     ; EA9A A5 11
    clc                                         ; EA9C 18
    adc #$01                                    ; EA9D 69 01
    sta $11                                     ; EA9F 85 11
    cla                                         ; EAA1 62
    adc $12                                     ; EAA2 65 12
    sta $12                                     ; EAA4 85 12
    bra L_00_EA74                               ; EAA6 80 CC


; $23=플레이어 체력(0–112). (열 6, 행 4)에 게이지를 그린다. 칸 표는 gauge_tiles_player.
job_draw_player_gauge:
    lda #$06                                    ; EAA8 A9 06
    sta $24                                     ; EAAA 85 24
    lda #$04                                    ; EAAC A9 04
    sta $25                                     ; EAAE 85 25
    lda #<gauge_tiles_player                    ; EAB0 A9 14            | gauge_tiles_player의 주소: 플레이어 게이지 문자 9개
    sta $26                                     ; EAB2 85 26
    lda #>gauge_tiles_player                    ; EAB4 A9 EB
    sta $27                                     ; EAB6 85 27
    bra L_00_EACA                               ; EAB8 80 10


; $23=보스 체력(0–112). (열 6, 행 5)에 게이지를 그린다. 양 끝 문자 $18/$40 사이 14칸, 한 칸이 8이며 가득 찬
; 칸·부분 칸(값&7)·빈 칸 순서다.
job_draw_boss_gauge:
    lda #$06                                    ; EABA A9 06
    sta $24                                     ; EABC 85 24
    lda #$05                                    ; EABE A9 05
    sta $25                                     ; EAC0 85 25
    lda #<gauge_tiles_boss                      ; EAC2 A9 1D            | gauge_tiles_boss의 주소: 보스 게이지 문자 9개
    sta $26                                     ; EAC4 85 26
    lda #>gauge_tiles_boss                      ; EAC6 A9 EB
    sta $27                                     ; EAC8 85 27
L_00_EACA:
    jsr bat_addr_from_col_row                   ; EACA 20 75 F0         | $24=열, $25=행 → $24/25 = 행*64+열
    lda #$A0                                    ; EACD A9 A0
    sta $22                                     ; EACF 85 22
    lda #$18                                    ; EAD1 A9 18
    jsr script_put_char                         ; EAD3 20 0E F0         | 문자 A를 BAT 워드 ($22<<8)|(A+$70)로 $24/25에 쓰고 주소를 1 올린다
    lda $23                                     ; EAD6 A5 23
    lsr a                                       ; EAD8 4A
    lsr a                                       ; EAD9 4A
    lsr a                                       ; EADA 4A
    sta $10                                     ; EADB 85 10
    lda #$0E                                    ; EADD A9 0E
    sec                                         ; EADF 38
    sbc $10                                     ; EAE0 E5 10
    sta $11                                     ; EAE2 85 11
    lda $10                                     ; EAE4 A5 10
    beq L_00_EAF7                               ; EAE6 F0 0F            | $10 = 0이면 → L_00_EAF7
    ldy #$08                                    ; EAE8 A0 08
L_00_EAEA:
    lda ($26),y                                 ; EAEA B1 26
    jsr script_put_char                         ; EAEC 20 0E F0         | 문자 A를 BAT 워드 ($22<<8)|(A+$70)로 $24/25에 쓰고 주소를 1 올린다
    dec $10                                     ; EAEF C6 10
    bne L_00_EAEA                               ; EAF1 D0 F7            | $10 감소 결과가 아직 0이 아니면 → L_00_EAEA
    lda $11                                     ; EAF3 A5 11
    beq L_00_EB0F                               ; EAF5 F0 18            | $11 = 0이면 → L_00_EB0F
L_00_EAF7:
    lda $23                                     ; EAF7 A5 23
    and #$07                                    ; EAF9 29 07
    tay                                         ; EAFB A8
    lda ($26),y                                 ; EAFC B1 26
    jsr script_put_char                         ; EAFE 20 0E F0         | 문자 A를 BAT 워드 ($22<<8)|(A+$70)로 $24/25에 쓰고 주소를 1 올린다
    dec $11                                     ; EB01 C6 11
    beq L_00_EB0F                               ; EB03 F0 0A            | $11 감소 결과가 0이면 → L_00_EB0F
    cly                                         ; EB05 C2
L_00_EB06:
    lda ($26),y                                 ; EB06 B1 26
    jsr script_put_char                         ; EB08 20 0E F0         | 문자 A를 BAT 워드 ($22<<8)|(A+$70)로 $24/25에 쓰고 주소를 1 올린다
    dec $11                                     ; EB0B C6 11
    bne L_00_EB06                               ; EB0D D0 F7            | $11 감소 결과가 아직 0이 아니면 → L_00_EB06
L_00_EB0F:
    lda #$40                                    ; EB0F A9 40
    jmp script_put_char                         ; EB11 4C 0E F0         | → 문자 A를 BAT 워드 ($22<<8)|(A+$70)로 $24/25에 쓰고 주소를 1 올린다

; 플레이어 게이지 문자 9개. 색인 0=빈 칸($25), 1–7=부분, 8=가득($19).
gauge_tiles_player:
    .byte $25,$3E,$1F,$1E,$1D,$1C,$1B,$1A,$19; 빈 칸, 1/8–8/8 칸
; 보스 게이지 문자 9개. 색인 0=빈 칸($25), 1–7=부분, 8=가득($26).
gauge_tiles_boss:
    .byte $25,$2F,$2D,$2B,$2A,$29,$28,$27,$26; 빈 칸, 1/8–8/8 칸
; 스테이지별 지도 시작 주소(뱅크 $4F, $C000 창). 지도는 32픽셀 열마다 메타타일 6개(12바이트).
stage_map_table:
    .word map_stage0,map_stage1,map_stage2,map_stage3,map_stage4; 스테이지별 지도 시작 주소

; $22=지도 열, $23=스테이지(로드 때는 0). 메타타일 6개를 세로로 BAT 행 6부터 그린다. BAT 열은 ((열-4)*4)&$3F.
; $23=2(3면)이면 행 17부터, $23=4(5면)이면 행 23부터만 그려 위쪽 시차 배경을 덮지 않는다.
job_draw_map_column:
    lda $23                                     ; EB30 A5 23
    sta $10                                     ; EB32 85 10
    lda $22                                     ; EB34 A5 22
    rol a                                       ; EB36 2A
    rol a                                       ; EB37 2A
    sec                                         ; EB38 38
    sbc #$10                                    ; EB39 E9 10
    and #$3C                                    ; EB3B 29 3C
    sta $24                                     ; EB3D 85 24
    stz $25                                     ; EB3F 64 25
    lda $24                                     ; EB41 A5 24
    clc                                         ; EB43 18
    adc #$80                                    ; EB44 69 80
    sta $24                                     ; EB46 85 24
    lda $25                                     ; EB48 A5 25
    adc #$01                                    ; EB4A 69 01
    sta $25                                     ; EB4C 85 25
    stz $23                                     ; EB4E 64 23
    lda #$02                                    ; EB50 A9 02
L_00_EB52:
    asl $22                                     ; EB52 06 22
    rol $23                                     ; EB54 26 23
    dec a                                       ; EB56 3A
    bne L_00_EB52                               ; EB57 D0 F9            | A 감소 결과가 아직 0이 아니면 → L_00_EB52
    lda $22                                     ; EB59 A5 22
    sta $26                                     ; EB5B 85 26
    lda $23                                     ; EB5D A5 23
    sta $27                                     ; EB5F 85 27
    lda #$01                                    ; EB61 A9 01
L_00_EB63:
    asl $26                                     ; EB63 06 26
    rol $27                                     ; EB65 26 27
    dec a                                       ; EB67 3A
    bne L_00_EB63                               ; EB68 D0 F9            | A 감소 결과가 아직 0이 아니면 → L_00_EB63
    lda $22                                     ; EB6A A5 22
    clc                                         ; EB6C 18
    adc $26                                     ; EB6D 65 26
    sta $22                                     ; EB6F 85 22
    lda $23                                     ; EB71 A5 23
    adc $27                                     ; EB73 65 27
    sta $23                                     ; EB75 85 23
    lda $22                                     ; EB77 A5 22
    clc                                         ; EB79 18
    adc $2000+stage_map_ptr_lo                  ; EB7A 6D 53 20
    sta $22                                     ; EB7D 85 22
    lda $23                                     ; EB7F A5 23
    adc $2000+stage_map_ptr_hi                  ; EB81 6D 54 20
    sta $23                                     ; EB84 85 23
    lda $10                                     ; EB86 A5 10
    cmp #$02                                    ; EB88 C9 02
    beq L_00_EBA0                               ; EB8A F0 14            | A = $02이면 → L_00_EBA0
    cmp #$04                                    ; EB8C C9 04
    beq L_00_EBC7                               ; EB8E F0 37            | A = $04이면 → L_00_EBC7
    lda #$06                                    ; EB90 A9 06
    sta map_metatiles_left                      ; EB92 8D 12 22         | map_metatiles_left: 지도 한 열에서 그릴 남은 메타타일 수
L_00_EB95:
    bsr map_next_metatile                       ; EB95 44 57            | ($22)에서 메타타일 번호를 읽어 $22를 2 전진시키고, 번호*32 + 메타타일 기준 주소…
    jsr metatile_draw                           ; EB97 20 51 EC         | $26/27의 4x4 메타타일(워드 16개)에 $0050을 더해 BAT $24/25에 그린다
    dec map_metatiles_left                      ; EB9A CE 12 22
    bne L_00_EB95                               ; EB9D D0 F6            | map_metatiles_left 감소 결과가 아직 0이 아니면 → L_00_EB95
    rts                                         ; EB9F 60

L_00_EBA0:
    lda $22                                     ; EBA0 A5 22
    clc                                         ; EBA2 18
    adc #$04                                    ; EBA3 69 04
    sta $22                                     ; EBA5 85 22
    cla                                         ; EBA7 62
    adc $23                                     ; EBA8 65 23
    sta $23                                     ; EBAA 85 23
    lda $24                                     ; EBAC A5 24
    clc                                         ; EBAE 18
    adc #$C0                                    ; EBAF 69 C0
    sta $24                                     ; EBB1 85 24
    lda $25                                     ; EBB3 A5 25
    adc #$02                                    ; EBB5 69 02
    sta $25                                     ; EBB7 85 25
    bsr map_next_metatile                       ; EBB9 44 33            | ($22)에서 메타타일 번호를 읽어 $22를 2 전진시키고, 번호*32 + 메타타일 기준 주소…
    lda #$01                                    ; EBBB A9 01
    jsr metatile_draw_bottom_rows               ; EBBD 20 37 EC         | A=그릴 행 수(1–3)
    lda #$03                                    ; EBC0 A9 03
    sta map_metatiles_left                      ; EBC2 8D 12 22
    bra L_00_EB95                               ; EBC5 80 CE

L_00_EBC7:
    lda $22                                     ; EBC7 A5 22
    clc                                         ; EBC9 18
    adc #$08                                    ; EBCA 69 08
    sta $22                                     ; EBCC 85 22
    cla                                         ; EBCE 62
    adc $23                                     ; EBCF 65 23
    sta $23                                     ; EBD1 85 23
    lda $24                                     ; EBD3 A5 24
    clc                                         ; EBD5 18
    adc #$40                                    ; EBD6 69 40
    sta $24                                     ; EBD8 85 24
    lda $25                                     ; EBDA A5 25
    adc #$04                                    ; EBDC 69 04
    sta $25                                     ; EBDE 85 25
    bsr map_next_metatile                       ; EBE0 44 0C            | ($22)에서 메타타일 번호를 읽어 $22를 2 전진시키고, 번호*32 + 메타타일 기준 주소…
    lda #$03                                    ; EBE2 A9 03
    jsr metatile_draw_bottom_rows               ; EBE4 20 37 EC         | A=그릴 행 수(1–3)
    lda #$01                                    ; EBE7 A9 01
    sta map_metatiles_left                      ; EBE9 8D 12 22
    bra L_00_EB95                               ; EBEC 80 A7


; ($22)에서 메타타일 번호를 읽어 $22를 2 전진시키고, 번호*32 + 메타타일 기준 주소 $2710/11을 $26/27에 낸다.
map_next_metatile:
    lda #$4F                                    ; EBEE A9 4F
    tam #$40                                    ; EBF0 53 40
    cly                                         ; EBF2 C2
    lda ($22),y                                 ; EBF3 B1 22
    sta $26                                     ; EBF5 85 26
    iny                                         ; EBF7 C8
    lda ($22),y                                 ; EBF8 B1 22
    sta $27                                     ; EBFA 85 27
    lda #$05                                    ; EBFC A9 05
L_00_EBFE:
    asl $26                                     ; EBFE 06 26
    rol $27                                     ; EC00 26 27
    dec a                                       ; EC02 3A
    bne L_00_EBFE                               ; EC03 D0 F9            | A 감소 결과가 아직 0이 아니면 → L_00_EBFE
    lda $22                                     ; EC05 A5 22
    clc                                         ; EC07 18
    adc #$02                                    ; EC08 69 02
    sta $22                                     ; EC0A 85 22
    cla                                         ; EC0C 62
    adc $23                                     ; EC0D 65 23
    sta $23                                     ; EC0F 85 23
    lda $26                                     ; EC11 A5 26
    clc                                         ; EC13 18
    adc metatile_base_lo                        ; EC14 6D 10 27         | metatile_base_lo: 현재 스테이지의 메타타일 기준 주소 하위(뱅크 $0B 기준 오프셋)
    sta $26                                     ; EC17 85 26
    lda $27                                     ; EC19 A5 27
    adc metatile_base_hi                        ; EC1B 6D 11 27         | metatile_base_hi: 현재 스테이지의 메타타일 기준 주소 상위
    sta $27                                     ; EC1E 85 27
    rts                                         ; EC20 60


; $26/27의 상위 2비트로 뱅크 $0B–$0E를 골라 MPR6에 놓고 주소를 $C000 창으로 바꾼다.
metatile_map_bank:
    lda $27                                     ; EC21 A5 27
    rol a                                       ; EC23 2A
    rol a                                       ; EC24 2A
    rol a                                       ; EC25 2A
    rol a                                       ; EC26 2A
    and #$03                                    ; EC27 29 03
    clc                                         ; EC29 18
    adc #$0B                                    ; EC2A 69 0B
    tam #$40                                    ; EC2C 53 40
    lda $27                                     ; EC2E A5 27
    and #$1F                                    ; EC30 29 1F
    ora #$C0                                    ; EC32 09 C0
    sta $27                                     ; EC34 85 27
    rts                                         ; EC36 60


; A=그릴 행 수(1–3). 메타타일의 아래쪽 A행만 BAT $24/25에 그린다. 시차 배경 경계에서 쓴다.
metatile_draw_bottom_rows:
    sta metatile_rows_left                      ; EC37 8D 11 22         | metatile_rows_left: 메타타일에서 그릴 남은 타일 행 수
    bsr metatile_map_bank                       ; EC3A 44 E5            | $26/27의 상위 2비트로 뱅크 $0B–$0E를 골라 MPR6에 놓고 주소를 $C000 창으로 바꾼다
    lda #$04                                    ; EC3C A9 04
    sec                                         ; EC3E 38
    sbc metatile_rows_left                      ; EC3F ED 11 22
    asl a                                       ; EC42 0A
    asl a                                       ; EC43 0A
    asl a                                       ; EC44 0A
    clc                                         ; EC45 18
    adc $26                                     ; EC46 65 26
    sta $26                                     ; EC48 85 26
    cla                                         ; EC4A 62
    adc $27                                     ; EC4B 65 27
    sta $27                                     ; EC4D 85 27
    bra L_00_EC58                               ; EC4F 80 07


; $26/27의 4x4 메타타일(워드 16개)에 $0050을 더해 BAT $24/25에 그린다. $24/25는 한 줄 $40씩 전진하고 $07FF 안에서
; 순환한다.
metatile_draw:
    bsr metatile_map_bank                       ; EC51 44 CE            | $26/27의 상위 2비트로 뱅크 $0B–$0E를 골라 MPR6에 놓고 주소를 $C000 창으로 바꾼다
    lda #$04                                    ; EC53 A9 04
    sta metatile_rows_left                      ; EC55 8D 11 22         | metatile_rows_left: 메타타일에서 그릴 남은 타일 행 수
L_00_EC58:
    cly                                         ; EC58 C2
L_00_EC59:
    sei                                         ; EC59 78
    lda #$00                                    ; EC5A A9 00
    sta main_vdc_ar                             ; EC5C 85 01            | main_vdc_ar: 메인 루프(작업)가 고른 VDC 레지스터 번호 사본
    sta a:VDC_AR                                ; EC5E 8D 00 00         | VDC_AR: 쓰기=레지스터 선택, 읽기=상태
    lda $24                                     ; EC61 A5 24
    sta a:VDC_DL                                ; EC63 8D 02 00         | VDC_DL: VDC 데이터 하위
    lda $25                                     ; EC66 A5 25
    sta a:VDC_DH                                ; EC68 8D 03 00         | VDC_DH: VDC 데이터 상위
    lda #$02                                    ; EC6B A9 02
    sta main_vdc_ar                             ; EC6D 85 01
    sta a:VDC_AR                                ; EC6F 8D 00 00
    ldx #$04                                    ; EC72 A2 04
L_00_EC74:
    lda #$50                                    ; EC74 A9 50
    clc                                         ; EC76 18
    adc ($26),y                                 ; EC77 71 26
    sta a:VDC_DL                                ; EC79 8D 02 00
    iny                                         ; EC7C C8
    lda #$00                                    ; EC7D A9 00
    adc ($26),y                                 ; EC7F 71 26
    sta a:VDC_DH                                ; EC81 8D 03 00
    iny                                         ; EC84 C8
    dex                                         ; EC85 CA
    bne L_00_EC74                               ; EC86 D0 EC            | X 감소 결과가 아직 0이 아니면 → L_00_EC74
    cli                                         ; EC88 58
    lda #$40                                    ; EC89 A9 40
    clc                                         ; EC8B 18
    adc $24                                     ; EC8C 65 24
    sta $24                                     ; EC8E 85 24
    cla                                         ; EC90 62
    adc $25                                     ; EC91 65 25
    and #$07                                    ; EC93 29 07
    sta $25                                     ; EC95 85 25
    dec metatile_rows_left                      ; EC97 CE 11 22
    bne L_00_EC59                               ; EC9A D0 BD            | metatile_rows_left 감소 결과가 아직 0이 아니면 → L_00_EC59
    rts                                         ; EC9C 60


; stage_palette_sets에서 현재 스테이지의 배경·스프라이트 팔레트 세트 번호를 읽어 둘 다 올린다.
load_stage_palettes:
    lda stage_index                             ; EC9D AD 53 27         | stage_index: 현재 면(0–4)
    asl a                                       ; ECA0 0A
    tay                                         ; ECA1 A8
    lda stage_palette_sets,y                    ; ECA2 B9 AF EC
    pha                                         ; ECA5 48
    lda stage_palette_sets+1,y                  ; ECA6 B9 B0 EC
    jsr load_spr_palette_set                    ; ECA9 20 DB EC         | A=세트 번호
    pla                                         ; ECAC 68
    bra load_bg_palette_set                     ; ECAD 80 0C            | → A=세트 번호


; 스테이지별 배경 팔레트 세트, 스프라이트 팔레트 세트
; 스테이지별 2바이트: 배경 세트 0–4, 스프라이트 세트 0. 뒤의 $05,$00은 쓰이지 않는다.
stage_palette_sets:
    .byte $00,$00                           ; 스테이지 번호 0
    .byte $01,$00                           ; 스테이지 번호 1
    .byte $02,$00                           ; 스테이지 번호 2
    .byte $03,$00                           ; 스테이지 번호 3
    .byte $04,$00                           ; 스테이지 번호 4
    .byte $05,$00                           ; 5번 항목: 쓰는 스테이지 없음

; A=세트 번호. 이전 전송이 끝날 때까지 기다린 뒤 palette_bg_buf에 16팔레트를 펼치고 palette_bg_pending=$FF.
load_bg_palette_set:
    sta $26                                     ; ECBB 85 26
    lda #<bg_palette_sets                       ; ECBD A9 60
    sta $24                                     ; ECBF 85 24
    lda #>bg_palette_sets                       ; ECC1 A9 CD
    sta $25                                     ; ECC3 85 25
    lda #$DA                                    ; ECC5 A9 DA
    sta $10                                     ; ECC7 85 10
    lda #$22                                    ; ECC9 A9 22
    sta $11                                     ; ECCB 85 11
L_00_ECCD:
    lda palette_bg_pending                      ; ECCD AD D8 22         | palette_bg_pending: 0이 아니면 배경 팔레트 전송 대기
    bne L_00_ECCD                               ; ECD0 D0 FB            | palette_bg_pending ≠ 0이면 → L_00_ECCD
    jsr palette_set_expand                      ; ECD2 20 FB EC         | $26=세트 번호, $24/25=세트 표, $10/11=버퍼
    lda #$FF                                    ; ECD5 A9 FF
    sta palette_bg_pending                      ; ECD7 8D D8 22
    rts                                         ; ECDA 60


; A=세트 번호. 이전 전송이 끝날 때까지 기다린 뒤 palette_spr_buf에 16팔레트를 펼치고 palette_spr_pending=$FF.
load_spr_palette_set:
    sta $26                                     ; ECDB 85 26
    lda #<spr_palette_sets                      ; ECDD A9 F0
    sta $24                                     ; ECDF 85 24
    lda #>spr_palette_sets                      ; ECE1 A9 CD
    sta $25                                     ; ECE3 85 25
    lda #$DA                                    ; ECE5 A9 DA
    sta $10                                     ; ECE7 85 10
    lda #$24                                    ; ECE9 A9 24
    sta $11                                     ; ECEB 85 11
L_00_ECED:
    lda palette_spr_pending                     ; ECED AD D9 22         | palette_spr_pending: 0이 아니면 스프라이트 팔레트 전송 대기
    bne L_00_ECED                               ; ECF0 D0 FB            | palette_spr_pending ≠ 0이면 → L_00_ECED
    jsr palette_set_expand                      ; ECF2 20 FB EC         | $26=세트 번호, $24/25=세트 표, $10/11=버퍼
    lda #$FF                                    ; ECF5 A9 FF
    sta palette_spr_pending                     ; ECF7 8D D9 22
    rts                                         ; ECFA 60


; $26=세트 번호, $24/25=세트 표, $10/11=버퍼. 뱅크 $4F의 세트(팔레트 번호 16개)를 읽어 번호*32 위치의 16색씩 총
; 512바이트를 버퍼에 복사한다.
palette_set_expand:
    stz $27                                     ; ECFB 64 27
    lda #$04                                    ; ECFD A9 04
L_00_ECFF:
    asl $26                                     ; ECFF 06 26
    rol $27                                     ; ED01 26 27
    dec a                                       ; ED03 3A
    bne L_00_ECFF                               ; ED04 D0 F9            | A 감소 결과가 아직 0이 아니면 → L_00_ECFF
    lda $26                                     ; ED06 A5 26
    clc                                         ; ED08 18
    adc $24                                     ; ED09 65 24
    sta $26                                     ; ED0B 85 26
    lda $27                                     ; ED0D A5 27
    adc $25                                     ; ED0F 65 25
    sta $27                                     ; ED11 85 27
    lda #$4F                                    ; ED13 A9 4F
    tam #$40                                    ; ED15 53 40
    lda #$10                                    ; ED17 A9 10
    sta $23                                     ; ED19 85 23
L_00_ED1B:
    lda #$10                                    ; ED1B A9 10
    sta $22                                     ; ED1D 85 22
    lda ($26)                                   ; ED1F B2 26
    sta $24                                     ; ED21 85 24
    stz $25                                     ; ED23 64 25
    lda #$05                                    ; ED25 A9 05
L_00_ED27:
    asl $24                                     ; ED27 06 24
    rol $25                                     ; ED29 26 25
    dec a                                       ; ED2B 3A
    bne L_00_ED27                               ; ED2C D0 F9            | A 감소 결과가 아직 0이 아니면 → L_00_ED27
    lda $24                                     ; ED2E A5 24
    clc                                         ; ED30 18
    adc #<palettes                              ; ED31 69 70
    sta $24                                     ; ED33 85 24
    lda $25                                     ; ED35 A5 25
    adc #>palettes                              ; ED37 69 CE
    sta $25                                     ; ED39 85 25
    cly                                         ; ED3B C2
L_00_ED3C:
    lda ($24),y                                 ; ED3C B1 24
    sta ($10)                                   ; ED3E 92 10
    lda $10                                     ; ED40 A5 10
    clc                                         ; ED42 18
    adc #$01                                    ; ED43 69 01
    sta $10                                     ; ED45 85 10
    cla                                         ; ED47 62
    adc $11                                     ; ED48 65 11
    sta $11                                     ; ED4A 85 11
    iny                                         ; ED4C C8
    lda ($24),y                                 ; ED4D B1 24
    sta ($10)                                   ; ED4F 92 10
    lda $10                                     ; ED51 A5 10
    clc                                         ; ED53 18
    adc #$01                                    ; ED54 69 01
    sta $10                                     ; ED56 85 10
    cla                                         ; ED58 62
    adc $11                                     ; ED59 65 11
    sta $11                                     ; ED5B 85 11
    iny                                         ; ED5D C8
    dec $22                                     ; ED5E C6 22
    bne L_00_ED3C                               ; ED60 D0 DA            | $22 감소 결과가 아직 0이 아니면 → L_00_ED3C
    lda $26                                     ; ED62 A5 26
    clc                                         ; ED64 18
    adc #$01                                    ; ED65 69 01
    sta $26                                     ; ED67 85 26
    cla                                         ; ED69 62
    adc $27                                     ; ED6A 65 27
    sta $27                                     ; ED6C 85 27
    dec $23                                     ; ED6E C6 23
    bne L_00_ED1B                               ; ED70 D0 A9            | $23 감소 결과가 아직 0이 아니면 → L_00_ED1B
    rts                                         ; ED72 60


; sprite_list_5를 올린다: ROM $3E240의 16x16 패턴 47개를 VRAM $5800에 쓴다.
; 호출은 두 곳뿐이다: 5면 시작 연출 객체 $FC와 5면 보스 객체 $9A. 면 로드 때 $5800에 올린 공용 패턴 앞부분을
; 덮어쓴다.
job_load_sprite_set5:
    lda #$05                                    ; ED73 A9 05
    bra L_00_ED7A                               ; ED75 80 03


; 현재 스테이지의 스프라이트 패턴 목록을 VRAM에 올린다. 레코드 7바이트(개수, 원본, VRAM 주소, 뱅크 더하기), 개수
; 0이면 끝.
; 한 패턴은 48워드를 쓰고 VRAM 주소만 16 더 건너뛴다(4번째 플레인은 쓰지 않음). 원본 뱅크=$0D+(주소>>13)+더하기.
load_stage_sprites:
    lda stage_index                             ; ED77 AD 53 27         | stage_index: 현재 면(0–4)
L_00_ED7A:
    asl a                                       ; ED7A 0A
    tay                                         ; ED7B A8
    lda sprite_list_table,y                     ; ED7C B9 37 EE
    sta $10                                     ; ED7F 85 10
    lda sprite_list_table+1,y                   ; ED81 B9 38 EE
    sta $11                                     ; ED84 85 11
L_00_ED86:
    cly                                         ; ED86 C2
    lda ($10),y                                 ; ED87 B1 10
    sta $22                                     ; ED89 85 22
    iny                                         ; ED8B C8
    lda ($10),y                                 ; ED8C B1 10
    sta $23                                     ; ED8E 85 23
    ora $22                                     ; ED90 05 22
    bne L_00_ED95                               ; ED92 D0 01
    rts                                         ; ED94 60

L_00_ED95:
    iny                                         ; ED95 C8
    lda ($10),y                                 ; ED96 B1 10
    sta $26                                     ; ED98 85 26
    iny                                         ; ED9A C8
    lda ($10),y                                 ; ED9B B1 10
    sta $27                                     ; ED9D 85 27
    iny                                         ; ED9F C8
    lda ($10),y                                 ; EDA0 B1 10
    sta $24                                     ; EDA2 85 24
    iny                                         ; EDA4 C8
    lda ($10),y                                 ; EDA5 B1 10
    sta $25                                     ; EDA7 85 25
    lda $27                                     ; EDA9 A5 27
    rol a                                       ; EDAB 2A
    rol a                                       ; EDAC 2A
    rol a                                       ; EDAD 2A
    rol a                                       ; EDAE 2A
    and #$07                                    ; EDAF 29 07
    clc                                         ; EDB1 18
    adc #$0D                                    ; EDB2 69 0D
    iny                                         ; EDB4 C8
    adc ($10),y                                 ; EDB5 71 10
    jsr map_4_banks_mpr2                        ; EDB7 20 93 EF         | A부터 연속한 4뱅크를 MPR2–5($4000–$BFFF)에 놓는다
    lda $27                                     ; EDBA A5 27
    and #$1F                                    ; EDBC 29 1F
    ora #$40                                    ; EDBE 09 40
    sta $27                                     ; EDC0 85 27
L_00_EDC2:
    ldx #$30                                    ; EDC2 A2 30
    cly                                         ; EDC4 C2
L_00_EDC5:
    sei                                         ; EDC5 78
    lda #$00                                    ; EDC6 A9 00
    sta main_vdc_ar                             ; EDC8 85 01            | main_vdc_ar: 메인 루프(작업)가 고른 VDC 레지스터 번호 사본
    sta a:VDC_AR                                ; EDCA 8D 00 00         | VDC_AR: 쓰기=레지스터 선택, 읽기=상태
    lda $24                                     ; EDCD A5 24
    sta a:VDC_DL                                ; EDCF 8D 02 00         | VDC_DL: VDC 데이터 하위
    lda $25                                     ; EDD2 A5 25
    sta a:VDC_DH                                ; EDD4 8D 03 00         | VDC_DH: VDC 데이터 상위
    lda #$02                                    ; EDD7 A9 02
    sta main_vdc_ar                             ; EDD9 85 01
    sta a:VDC_AR                                ; EDDB 8D 00 00
    lda ($26),y                                 ; EDDE B1 26
    sta a:VDC_DL                                ; EDE0 8D 02 00
    iny                                         ; EDE3 C8
    lda ($26),y                                 ; EDE4 B1 26
    sta a:VDC_DH                                ; EDE6 8D 03 00
    cli                                         ; EDE9 58
    lda $24                                     ; EDEA A5 24
    clc                                         ; EDEC 18
    adc #$01                                    ; EDED 69 01
    sta $24                                     ; EDEF 85 24
    cla                                         ; EDF1 62
    adc $25                                     ; EDF2 65 25
    sta $25                                     ; EDF4 85 25
    iny                                         ; EDF6 C8
    dex                                         ; EDF7 CA
    bne L_00_EDC5                               ; EDF8 D0 CB            | X 감소 결과가 아직 0이 아니면 → L_00_EDC5
    lda $24                                     ; EDFA A5 24
    clc                                         ; EDFC 18
    adc #$10                                    ; EDFD 69 10
    sta $24                                     ; EDFF 85 24
    cla                                         ; EE01 62
    adc $25                                     ; EE02 65 25
    sta $25                                     ; EE04 85 25
    lda $26                                     ; EE06 A5 26
    clc                                         ; EE08 18
    adc #$60                                    ; EE09 69 60
    sta $26                                     ; EE0B 85 26
    cla                                         ; EE0D 62
    adc $27                                     ; EE0E 65 27
    sta $27                                     ; EE10 85 27
    lda $22                                     ; EE12 A5 22
    sec                                         ; EE14 38
    sbc #$01                                    ; EE15 E9 01
    sta $22                                     ; EE17 85 22
    lda $23                                     ; EE19 A5 23
    sbc #$00                                    ; EE1B E9 00
    sta $23                                     ; EE1D 85 23
    ora $22                                     ; EE1F 05 22
    bne L_00_EDC2                               ; EE21 D0 9F
    lda #$01                                    ; EE23 A9 01
    jsr map_4_banks_mpr2                        ; EE25 20 93 EF         | A부터 연속한 4뱅크를 MPR2–5($4000–$BFFF)에 놓는다
    lda $10                                     ; EE28 A5 10
    clc                                         ; EE2A 18
    adc #$07                                    ; EE2B 69 07
    sta $10                                     ; EE2D 85 10
    cla                                         ; EE2F 62
    adc $11                                     ; EE30 65 11
    sta $11                                     ; EE32 85 11
    jmp L_00_ED86                               ; EE34 4C 86 ED

; 스프라이트 패턴 목록 6개의 주소. 0–4는 스테이지, 5는 job_load_sprite_set5용.
sprite_list_table:
    .word sprite_list_0,sprite_list_1,sprite_list_2,sprite_list_3,sprite_list_4,sprite_list_5; 스테이지별 스프라이트 로드 목록. 마지막 것은 5면 보스용

; 레코드: 줄 수, 원본, VRAM 주소, 뱅크 더하기
; 1면 목록: ROM $20A20에서 114개→VRAM $5800, ROM $3B7E0에서 10개→$7480.
sprite_list_0:
    .word $0072                             ; 복사할 줄 수(한 줄 48워드)
    .word $6A20                             ; 원본 -> ROM 0x20A20
    .word $5800                             ; VRAM 목적지
    .byte $00                               ; 뱅크 더하기
    .word $000A                             ; 복사할 줄 수(한 줄 48워드)
    .word $17E0                             ; 원본 -> ROM 0x3B7E0
    .word $7480                             ; VRAM 목적지
    .byte $10                               ; 뱅크 더하기
    .word $0000                             ; 목록 끝

; 레코드: 줄 수, 원본, VRAM 주소, 뱅크 더하기
; 2면 목록. 내용은 1면과 같다.
sprite_list_1:
    .word $0072                             ; 복사할 줄 수(한 줄 48워드)
    .word $6A20                             ; 원본 -> ROM 0x20A20
    .word $5800                             ; VRAM 목적지
    .byte $00                               ; 뱅크 더하기
    .word $000A                             ; 복사할 줄 수(한 줄 48워드)
    .word $17E0                             ; 원본 -> ROM 0x3B7E0
    .word $7480                             ; VRAM 목적지
    .byte $10                               ; 뱅크 더하기
    .word $0000                             ; 목록 끝

; 레코드: 줄 수, 원본, VRAM 주소, 뱅크 더하기
; 3면 목록. 공통 2건에 ROM $3C080에서 59개→VRAM $7700이 더해진다.
sprite_list_2:
    .word $0072                             ; 복사할 줄 수(한 줄 48워드)
    .word $6A20                             ; 원본 -> ROM 0x20A20
    .word $5800                             ; VRAM 목적지
    .byte $00                               ; 뱅크 더하기
    .word $000A                             ; 복사할 줄 수(한 줄 48워드)
    .word $17E0                             ; 원본 -> ROM 0x3B7E0
    .word $7480                             ; VRAM 목적지
    .byte $10                               ; 뱅크 더하기
    .word $003B                             ; 복사할 줄 수(한 줄 48워드)
    .word $2080                             ; 원본 -> ROM 0x3C080
    .word $7700                             ; VRAM 목적지
    .byte $10                               ; 뱅크 더하기
    .word $0000                             ; 목록 끝

; 레코드: 줄 수, 원본, VRAM 주소, 뱅크 더하기
; 4면 목록. 내용은 3면과 같다.
sprite_list_3:
    .word $0072                             ; 복사할 줄 수(한 줄 48워드)
    .word $6A20                             ; 원본 -> ROM 0x20A20
    .word $5800                             ; VRAM 목적지
    .byte $00                               ; 뱅크 더하기
    .word $000A                             ; 복사할 줄 수(한 줄 48워드)
    .word $17E0                             ; 원본 -> ROM 0x3B7E0
    .word $7480                             ; VRAM 목적지
    .byte $10                               ; 뱅크 더하기
    .word $003B                             ; 복사할 줄 수(한 줄 48워드)
    .word $2080                             ; 원본 -> ROM 0x3C080
    .word $7700                             ; VRAM 목적지
    .byte $10                               ; 뱅크 더하기
    .word $0000                             ; 목록 끝

; 레코드: 줄 수, 원본, VRAM 주소, 뱅크 더하기
; 5면 목록. 내용은 1면과 같다(보스 때 목록 5가 $5800을 덮어씀).
sprite_list_4:
    .word $0072                             ; 복사할 줄 수(한 줄 48워드)
    .word $6A20                             ; 원본 -> ROM 0x20A20
    .word $5800                             ; VRAM 목적지
    .byte $00                               ; 뱅크 더하기
    .word $000A                             ; 복사할 줄 수(한 줄 48워드)
    .word $17E0                             ; 원본 -> ROM 0x3B7E0
    .word $7480                             ; VRAM 목적지
    .byte $10                               ; 뱅크 더하기
    .word $0000                             ; 목록 끝

; 레코드: 줄 수, 원본, VRAM 주소, 뱅크 더하기
; 5면 시작 연출과 5면 보스용 목록: ROM $3E240에서 패턴 47개→VRAM $5800. job_load_sprite_set5만 쓴다.
sprite_list_5:
    .word $002F                             ; 복사할 줄 수(한 줄 48워드)
    .word $4240                             ; 원본 -> ROM 0x3E240
    .word $5800                             ; VRAM 목적지
    .byte $10                               ; 뱅크 더하기
    .word $0000                             ; 목록 끝

; 글꼴·HUD 타일 $50개(ROM $40000)를 VRAM $0800에 푼다. 타일 $80–$CF가 문자 코드 $10–$5F에 해당한다.
load_font_tiles:
    lda #$00                                    ; EEAA A9 00
    sta $26                                     ; EEAC 85 26
    lda #$00                                    ; EEAE A9 00
    sta $27                                     ; EEB0 85 27
    lda #$50                                    ; EEB2 A9 50
    sta $22                                     ; EEB4 85 22
    lda #$00                                    ; EEB6 A9 00
    sta $23                                     ; EEB8 85 23
    lda #$00                                    ; EEBA A9 00
    sta $24                                     ; EEBC 85 24
    lda #$08                                    ; EEBE A9 08
    sta $25                                     ; EEC0 85 25
    stz $10                                     ; EEC2 64 10
    bra tiles_unpack_to_vram                    ; EEC4 80 2B            | → 압축 배경 타일을 VRAM에 푼다


; stage_tiles_table의 5바이트 레코드로 현재 스테이지 배경 타일을 VRAM $0D00(타일 $D0)에 푼다.
load_stage_tiles:
    lda stage_index                             ; EEC6 AD 53 27         | stage_index: 현재 면(0–4)
    asl a                                       ; EEC9 0A
    asl a                                       ; EECA 0A
    clc                                         ; EECB 18
    adc stage_index                             ; EECC 6D 53 27
    tay                                         ; EECF A8
    lda stage_tiles_table,y                     ; EED0 B9 9F EF
    sta $26                                     ; EED3 85 26
    lda stage_tiles_table+1,y                   ; EED5 B9 A0 EF
    sta $27                                     ; EED8 85 27
    lda stage_tiles_count,y                     ; EEDA B9 A1 EF
    sta $22                                     ; EEDD 85 22
    lda stage_tiles_count+1,y                   ; EEDF B9 A2 EF
    sta $23                                     ; EEE2 85 23
    lda stage_tiles_bank_add,y                  ; EEE4 B9 A3 EF
    sta $10                                     ; EEE7 85 10
    lda #$00                                    ; EEE9 A9 00
    sta $24                                     ; EEEB 85 24
    lda #$0D                                    ; EEED A9 0D
    sta $25                                     ; EEEF 85 25

; 압축 배경 타일을 VRAM에 푼다. $26/27=원본, $22/23=타일 수, $24/25=VRAM 주소, $10=뱅크
; 더하기(뱅크=$40+(주소>>13)+$10).
; 타일 하나는 4묶음이고, 묶음마다 제어 바이트 1개와 출력 8바이트다. 제어 비트가 1이면 새 바이트를 읽고 0이면 직전
; 바이트를 반복한다(묶음 시작의 직전 값은 0). 끝나면 MPR2–5를 뱅크 1–4로 되돌린다.
tiles_unpack_to_vram:
    lda $27                                     ; EEF1 A5 27
    rol a                                       ; EEF3 2A
    rol a                                       ; EEF4 2A
    rol a                                       ; EEF5 2A
    rol a                                       ; EEF6 2A
    and #$07                                    ; EEF7 29 07
    clc                                         ; EEF9 18
    adc #$40                                    ; EEFA 69 40
    adc $10                                     ; EEFC 65 10
    jsr map_4_banks_mpr2                        ; EEFE 20 93 EF         | A부터 연속한 4뱅크를 MPR2–5($4000–$BFFF)에 놓는다
    lda $27                                     ; EF01 A5 27
    and #$1F                                    ; EF03 29 1F
    ora #$40                                    ; EF05 09 40
    sta $27                                     ; EF07 85 27
L_00_EF09:
    ldx #$04                                    ; EF09 A2 04
L_00_EF0B:
    stz $1F                                     ; EF0B 64 1F
    lda ($26)                                   ; EF0D B2 26
    sta $1E                                     ; EF0F 85 1E
    lda $26                                     ; EF11 A5 26
    clc                                         ; EF13 18
    adc #$01                                    ; EF14 69 01
    sta $26                                     ; EF16 85 26
    cla                                         ; EF18 62
    adc $27                                     ; EF19 65 27
    sta $27                                     ; EF1B 85 27
    ldy #$04                                    ; EF1D A0 04
L_00_EF1F:
    sei                                         ; EF1F 78
    lda #$00                                    ; EF20 A9 00
    sta main_vdc_ar                             ; EF22 85 01            | main_vdc_ar: 메인 루프(작업)가 고른 VDC 레지스터 번호 사본
    sta a:VDC_AR                                ; EF24 8D 00 00         | VDC_AR: 쓰기=레지스터 선택, 읽기=상태
    lda $24                                     ; EF27 A5 24
    sta a:VDC_DL                                ; EF29 8D 02 00         | VDC_DL: VDC 데이터 하위
    lda $25                                     ; EF2C A5 25
    sta a:VDC_DH                                ; EF2E 8D 03 00         | VDC_DH: VDC 데이터 상위
    lda #$02                                    ; EF31 A9 02
    sta main_vdc_ar                             ; EF33 85 01
    sta a:VDC_AR                                ; EF35 8D 00 00
    rol $1E                                     ; EF38 26 1E
    bcc L_00_EF4C                               ; EF3A 90 10
    lda ($26)                                   ; EF3C B2 26
    sta $1F                                     ; EF3E 85 1F
    lda $26                                     ; EF40 A5 26
    clc                                         ; EF42 18
    adc #$01                                    ; EF43 69 01
    sta $26                                     ; EF45 85 26
    cla                                         ; EF47 62
    adc $27                                     ; EF48 65 27
    sta $27                                     ; EF4A 85 27
L_00_EF4C:
    lda $1F                                     ; EF4C A5 1F
    sta a:VDC_DL                                ; EF4E 8D 02 00
    rol $1E                                     ; EF51 26 1E
    bcc L_00_EF65                               ; EF53 90 10
    lda ($26)                                   ; EF55 B2 26
    sta $1F                                     ; EF57 85 1F
    lda $26                                     ; EF59 A5 26
    clc                                         ; EF5B 18
    adc #$01                                    ; EF5C 69 01
    sta $26                                     ; EF5E 85 26
    cla                                         ; EF60 62
    adc $27                                     ; EF61 65 27
    sta $27                                     ; EF63 85 27
L_00_EF65:
    lda $1F                                     ; EF65 A5 1F
    sta a:VDC_DH                                ; EF67 8D 03 00
    cli                                         ; EF6A 58
    lda $24                                     ; EF6B A5 24
    clc                                         ; EF6D 18
    adc #$01                                    ; EF6E 69 01
    sta $24                                     ; EF70 85 24
    cla                                         ; EF72 62
    adc $25                                     ; EF73 65 25
    sta $25                                     ; EF75 85 25
    dey                                         ; EF77 88
    bne L_00_EF1F                               ; EF78 D0 A5            | Y 감소 결과가 아직 0이 아니면 → L_00_EF1F
    dex                                         ; EF7A CA
    bne L_00_EF0B                               ; EF7B D0 8E            | X 감소 결과가 아직 0이 아니면 → L_00_EF0B
    lda $22                                     ; EF7D A5 22
    sec                                         ; EF7F 38
    sbc #$01                                    ; EF80 E9 01
    sta $22                                     ; EF82 85 22
    lda $23                                     ; EF84 A5 23
    sbc #$00                                    ; EF86 E9 00
    sta $23                                     ; EF88 85 23
    ora $22                                     ; EF8A 05 22
    beq L_00_EF91                               ; EF8C F0 03
    jmp L_00_EF09                               ; EF8E 4C 09 EF

L_00_EF91:
    lda #$01                                    ; EF91 A9 01

; A부터 연속한 4뱅크를 MPR2–5($4000–$BFFF)에 놓는다. A=1이면 기본 배치로 되돌린다.
map_4_banks_mpr2:
    tam #$04                                    ; EF93 53 04
    inc a                                       ; EF95 1A
    tam #$08                                    ; EF96 53 08
    inc a                                       ; EF98 1A
    tam #$10                                    ; EF99 53 10
    inc a                                       ; EF9B 1A
    tam #$20                                    ; EF9C 53 20
    rts                                         ; EF9E 60


; 스테이지마다 5바이트: 원본, 타일 수, 뱅크 더하기
; 스테이지별 5바이트: 압축 타일 원본 주소(2), 타일 수(2), 뱅크 더하기(1).
stage_tiles_table:
    .word $3BC1                             ; 스테이지 0: 원본 -> ROM 0x43BC1
; stage_tiles_table 레코드의 타일 수 필드(2바이트). 1,3,4,5면은 다음 면의 데이터까지 넘겨 읽는 값이다.
stage_tiles_count:
; ┌ [버그 수정 9] 배경 타일을 저장된 것보다 많이 푸는 문제
; │ 원본의 1·3·4·5면 타일 수는 실제로 저장된 수보다 많아서, 뒤에 있는 다음 면의 타일이나 사운드 코드까지 그림으로 푼다.
; │ 맵이 쓰는 타일은 모두 저장된 범위 안이라 화면에는 드러나지 않고, 면 로드 시간만 길어진다.
; │ 수정: 실제로 저장된 타일 수로 고친다.
fix_9_stage_tiles_count_1:
.if BUGFIX
    .word 778                               ; 1면 타일 수
.else
    .word $030F                             ; 타일 수
.endif
; └ 크기 확인: 뒤쪽 주소는 바뀌지 않는다.
    .assert * - fix_9_stage_tiles_count_1 = 2, error, "size of fix_9_stage_tiles_count_1"
; stage_tiles_table 레코드의 뱅크 더하기 필드. 1–3면 0, 4–5면 8.
stage_tiles_bank_add:
    .byte $00                               ; 뱅크 더하기
    .word $8E0E                             ; 스테이지 1: 원본 -> ROM 0x48E0E
    .word $024B                             ; 타일 수
    .byte $00                               ; 뱅크 더하기
    .word $D1C0                             ; 스테이지 2: 원본 -> ROM 0x4D1C0
; ┌ [버그 수정 9] 배경 타일을 저장된 것보다 많이 푸는 문제
; │ 설명은 이 수정의 첫 번째 위치를 볼 것.
fix_9_stage_tiles_bank_add_6:
.if BUGFIX
    .word 481                               ; 3면 타일 수
.else
    .word $022A                             ; 타일 수
.endif
; └ 크기 확인: 뒤쪽 주소는 바뀌지 않는다.
    .assert * - fix_9_stage_tiles_bank_add_6 = 2, error, "size of fix_9_stage_tiles_bank_add_6"
    .byte $00                               ; 뱅크 더하기
    .word $08DF                             ; 스테이지 3: 원본 -> ROM 0x508DF
; ┌ [버그 수정 9] 배경 타일을 저장된 것보다 많이 푸는 문제
; │ 설명은 이 수정의 첫 번째 위치를 볼 것.
fix_9_stage_tiles_bank_add_9:
.if BUGFIX
    .word 569                               ; 4면 타일 수
.else
    .word $0313                             ; 타일 수
.endif
; └ 크기 확인: 뒤쪽 주소는 바뀌지 않는다.
    .assert * - fix_9_stage_tiles_bank_add_9 = 2, error, "size of fix_9_stage_tiles_bank_add_9"
    .byte $08                               ; 뱅크 더하기
    .word $471F                             ; 스테이지 4: 원본 -> ROM 0x5471F
; ┌ [버그 수정 9] 배경 타일을 저장된 것보다 많이 푸는 문제
; │ 설명은 이 수정의 첫 번째 위치를 볼 것.
fix_9_stage_tiles_bank_add_12:
.if BUGFIX
    .word 478                               ; 5면 타일 수
.else
    .word $031F                             ; 타일 수
.endif
; └ 크기 확인: 뒤쪽 주소는 바뀌지 않는다.
    .assert * - fix_9_stage_tiles_bank_add_12 = 2, error, "size of fix_9_stage_tiles_bank_add_12"
    .byte $08                               ; 뱅크 더하기

; $22/23=스크립트. 속성 $A8(bit3=지우기)로 실행해 글자 자리마다 빈 타일 $0080을 쓴다. 스크립트의 속성 명령은
; 무시된다.
job_script_erase:
    lda $22                                     ; EFB8 A5 22
    sta $26                                     ; EFBA 85 26
    lda $23                                     ; EFBC A5 23
    sta $27                                     ; EFBE 85 27
    lda #$A8                                    ; EFC0 A9 A8
    sta $22                                     ; EFC2 85 22
    cly                                         ; EFC4 C2
    lda #$05                                    ; EFC5 A9 05
    tam #$40                                    ; EFC7 53 40
    bra L_00_EFDC                               ; EFC9 80 11


; $22/23=스크립트. 속성 $A0(팔레트 $A)으로 시작해 0이 나올 때까지 스크립트를 실행한다.
job_script_draw:
    lda $22                                     ; EFCB A5 22
    sta $26                                     ; EFCD 85 26
    lda $23                                     ; EFCF A5 23
    sta $27                                     ; EFD1 85 27
    lda #$A0                                    ; EFD3 A9 A0
    sta $22                                     ; EFD5 85 22
    cly                                         ; EFD7 C2
    lda #$05                                    ; EFD8 A9 05
    tam #$40                                    ; EFDA 53 40
L_00_EFDC:
    lda ($26),y                                 ; EFDC B1 26
    bne L_00_EFE1                               ; EFDE D0 01            | $26 ≠ 0이면 → L_00_EFE1
    rts                                         ; EFE0 60

L_00_EFE1:
    iny                                         ; EFE1 C8
    jsr script_interpret                        ; EFE2 20 E7 EF         | A=스크립트 바이트
    bra L_00_EFDC                               ; EFE5 80 F5


; A=스크립트 바이트. bit7이 0이면 그 문자를 그리고, 1이면 A&7로 script_op_table에서 명령을 고른다. $26/27+Y=읽기
; 위치, $24/25=BAT 주소, $22=속성.
script_interpret:
    bit bit_mask_7                              ; EFE7 2C 7B 4C
    beq script_put_char                         ; EFEA F0 22
    and #$07                                    ; EFEC 29 07
    asl a                                       ; EFEE 0A
    tax                                         ; EFEF AA
    jmp (script_op_table,x)                     ; EFF0 7C F3 EF


; 스크립트 명령 8칸. $80·$87은 문자 그리기 처리로 가지만 확인한 스크립트에는 나오지 않는다.
script_op_table:
    .word script_put_char                       ; [  0] $F00E
    .word script_op_81_attr                     ; [  1] $F05C
    .word script_op_82_position                 ; [  2] $F06B
    .word script_op_83_tile_block               ; [  3] $F08C
    .word script_op_84_hiscore                  ; [  4] $F11A
    .word script_op_85_score                    ; [  5] $F190
    .word script_op_86_timer                    ; [  6] $F1A0
    .word script_put_char                       ; [  7] $F00E

; A 하위 4비트를 16진 숫자 한 글자로 그린다(0–9는 $30+, A–F는 $41+).
script_put_hex_digit:
    and #$0F                                    ; F003 29 0F
    cmp #$0A                                    ; F005 C9 0A
    bcc L_00_F00C                               ; F007 90 03            | A < $0A이면 → L_00_F00C
    clc                                         ; F009 18 [ghidra]
    adc #$07                                    ; F00A 69 07 [ghidra]
L_00_F00C:
    adc #$30                                    ; F00C 69 30

; 문자 A를 BAT 워드 ($22<<8)|(A+$70)로 $24/25에 쓰고 주소를 1 올린다. $22 bit3이면 대신 빈 타일 $0080을 쓴다.
; 스크립트 명령 표의 0번이기도 하다.
script_put_char:
    clc                                         ; F00E 18
    adc #$70                                    ; F00F 69 70
    tax                                         ; F011 AA
    sei                                         ; F012 78
    lda #$00                                    ; F013 A9 00
    sta main_vdc_ar                             ; F015 85 01            | main_vdc_ar: 메인 루프(작업)가 고른 VDC 레지스터 번호 사본
    sta a:VDC_AR                                ; F017 8D 00 00         | VDC_AR: 쓰기=레지스터 선택, 읽기=상태
    lda $24                                     ; F01A A5 24
    sta a:VDC_DL                                ; F01C 8D 02 00         | VDC_DL: VDC 데이터 하위
    lda $25                                     ; F01F A5 25
    sta a:VDC_DH                                ; F021 8D 03 00         | VDC_DH: VDC 데이터 상위
    lda #$02                                    ; F024 A9 02
    sta main_vdc_ar                             ; F026 85 01
    sta a:VDC_AR                                ; F028 8D 00 00
    lda $22                                     ; F02B A5 22
    bit bit_mask_3                              ; F02D 2C 7F 4C
    bne L_00_F046                               ; F030 D0 14
    stx a:VDC_DL                                ; F032 8E 02 00
    sta a:VDC_DH                                ; F035 8D 03 00
    cli                                         ; F038 58
    lda $24                                     ; F039 A5 24
    clc                                         ; F03B 18
    adc #$01                                    ; F03C 69 01
    sta $24                                     ; F03E 85 24
    cla                                         ; F040 62
    adc $25                                     ; F041 65 25
    sta $25                                     ; F043 85 25
    rts                                         ; F045 60

L_00_F046:
    lda #$80                                    ; F046 A9 80
    sta a:VDC_DL                                ; F048 8D 02 00
    stz a:VDC_DH                                ; F04B 9C 03 00
    cli                                         ; F04E 58
    lda $24                                     ; F04F A5 24
    clc                                         ; F051 18
    adc #$01                                    ; F052 69 01
    sta $24                                     ; F054 85 24
    cla                                         ; F056 62
    adc $25                                     ; F057 65 25
    sta $25                                     ; F059 85 25
    rts                                         ; F05B 60


; 명령 $81: 다음 바이트를 속성(상위 4비트=팔레트) $22에 넣는다. 지우기 모드($22 bit3)이면 읽기만 하고 바꾸지
; 않는다.
script_op_81_attr:
    lda ($26),y                                 ; F05C B1 26
    iny                                         ; F05E C8
    tax                                         ; F05F AA
    lda $22                                     ; F060 A5 22
    bit bit_mask_3                              ; F062 2C 7F 4C
    beq L_00_F068                               ; F065 F0 01
    rts                                         ; F067 60

L_00_F068:
    stx $22                                     ; F068 86 22
    rts                                         ; F06A 60


; 명령 $82: 다음 두 바이트(열, 행)를 읽어 BAT 주소로 바꾼다.
script_op_82_position:
    lda ($26),y                                 ; F06B B1 26
    iny                                         ; F06D C8
    sta $24                                     ; F06E 85 24
    lda ($26),y                                 ; F070 B1 26
    iny                                         ; F072 C8
    sta $25                                     ; F073 85 25

; $24=열, $25=행 → $24/25 = 행*64+열. BAT 폭은 64칸이다.
bat_addr_from_col_row:
    lda $24                                     ; F075 A5 24
    pha                                         ; F077 48
    lsr $25                                     ; F078 46 25
    ror $24                                     ; F07A 66 24
    lsr $25                                     ; F07C 46 25
    ror $24                                     ; F07E 66 24
    lda $24                                     ; F080 A5 24
    and #$C0                                    ; F082 29 C0
    sta $24                                     ; F084 85 24
    pla                                         ; F086 68
    ora $24                                     ; F087 05 24
    sta $24                                     ; F089 85 24
    rts                                         ; F08B 60


; 명령 $83: 폭, 높이, 타일 워드 폭*높이개를 읽어 네모 그림을 그린다. 각 워드에 $00D0을 더하고 상위 바이트에 속성
; $22를 OR한다. 한 줄 뒤 64-폭만큼 건너뛴다.
script_op_83_tile_block:
    lda ($26),y                                 ; F08C B1 26
    sta $10                                     ; F08E 85 10
    sta $12                                     ; F090 85 12
    lda #$40                                    ; F092 A9 40
    sec                                         ; F094 38
    sbc $12                                     ; F095 E5 12
    sta $12                                     ; F097 85 12
    iny                                         ; F099 C8
    lda ($26),y                                 ; F09A B1 26
    iny                                         ; F09C C8
    sta $11                                     ; F09D 85 11
L_00_F09F:
    lda $10                                     ; F09F A5 10
    sta $23                                     ; F0A1 85 23
L_00_F0A3:
    lda ($26),y                                 ; F0A3 B1 26
    sta $13                                     ; F0A5 85 13
    lda $26                                     ; F0A7 A5 26
    clc                                         ; F0A9 18
    adc #$01                                    ; F0AA 69 01
    sta $26                                     ; F0AC 85 26
    cla                                         ; F0AE 62
    adc $27                                     ; F0AF 65 27
    sta $27                                     ; F0B1 85 27
    lda ($26),y                                 ; F0B3 B1 26
    sta $14                                     ; F0B5 85 14
    lda $26                                     ; F0B7 A5 26
    clc                                         ; F0B9 18
    adc #$01                                    ; F0BA 69 01
    sta $26                                     ; F0BC 85 26
    cla                                         ; F0BE 62
    adc $27                                     ; F0BF 65 27
    sta $27                                     ; F0C1 85 27
    lda $13                                     ; F0C3 A5 13
    clc                                         ; F0C5 18
    adc #$D0                                    ; F0C6 69 D0
    sta $13                                     ; F0C8 85 13
    cla                                         ; F0CA 62
    adc $14                                     ; F0CB 65 14
    sta $14                                     ; F0CD 85 14
    lda $22                                     ; F0CF A5 22
    ora $14                                     ; F0D1 05 14
    sta $14                                     ; F0D3 85 14
    sei                                         ; F0D5 78
    lda #$00                                    ; F0D6 A9 00
    sta main_vdc_ar                             ; F0D8 85 01            | main_vdc_ar: 메인 루프(작업)가 고른 VDC 레지스터 번호 사본
    sta a:VDC_AR                                ; F0DA 8D 00 00         | VDC_AR: 쓰기=레지스터 선택, 읽기=상태
    lda $24                                     ; F0DD A5 24
    sta a:VDC_DL                                ; F0DF 8D 02 00         | VDC_DL: VDC 데이터 하위
    lda $25                                     ; F0E2 A5 25
    sta a:VDC_DH                                ; F0E4 8D 03 00         | VDC_DH: VDC 데이터 상위
    lda #$02                                    ; F0E7 A9 02
    sta main_vdc_ar                             ; F0E9 85 01
    sta a:VDC_AR                                ; F0EB 8D 00 00
    lda $13                                     ; F0EE A5 13
    sta a:VDC_DL                                ; F0F0 8D 02 00
    lda $14                                     ; F0F3 A5 14
    sta a:VDC_DH                                ; F0F5 8D 03 00
    cli                                         ; F0F8 58
    lda $24                                     ; F0F9 A5 24
    clc                                         ; F0FB 18
    adc #$01                                    ; F0FC 69 01
    sta $24                                     ; F0FE 85 24
    cla                                         ; F100 62
    adc $25                                     ; F101 65 25
    sta $25                                     ; F103 85 25
    dec $23                                     ; F105 C6 23
    bne L_00_F0A3                               ; F107 D0 9A            | $23 감소 결과가 아직 0이 아니면 → L_00_F0A3
    lda $24                                     ; F109 A5 24
    clc                                         ; F10B 18
    adc $12                                     ; F10C 65 12
    sta $24                                     ; F10E 85 24
    cla                                         ; F110 62
    adc $25                                     ; F111 65 25
    sta $25                                     ; F113 85 25
    dec $11                                     ; F115 C6 11
    bne L_00_F09F                               ; F117 D0 86            | $11 감소 결과가 아직 0이 아니면 → L_00_F09F
    rts                                         ; F119 60


; 명령 $84: 하이스코어 $2712/13의 BCD 4자리를 쓰고 문자 0을 하나 덧붙인다. 표시값은 BCD 값의 10배.
script_op_84_hiscore:
    lda #$13                                    ; F11A A9 13
    sta $10                                     ; F11C 85 10
    lda #$27                                    ; F11E A9 27
    sta $11                                     ; F120 85 11
    jsr print_bcd4_blank_zero                   ; F122 20 2A F1         | $10/11=BCD 2바이트 중 상위 바이트 주소
    lda #$30                                    ; F125 A9 30
    jmp script_put_char                         ; F127 4C 0E F0         | → 문자 A를 BAT 워드 ($22<<8)|(A+$70)로 $24/25에 쓰고 주소를 1 올린다


; $10/11=BCD 2바이트 중 상위 바이트 주소. 앞자리 0을 공백으로 바꿔 4자리를 쓴다.
print_bcd4_blank_zero:
    lda ($10)                                   ; F12A B2 10
    ror a                                       ; F12C 6A
    ror a                                       ; F12D 6A
    ror a                                       ; F12E 6A
    ror a                                       ; F12F 6A
    and #$0F                                    ; F130 29 0F
    bne L_00_F16B                               ; F132 D0 37            | $0F 비트 중 하나라도 1이면 → L_00_F16B
    lda #$20                                    ; F134 A9 20
    jsr script_put_char                         ; F136 20 0E F0         | 문자 A를 BAT 워드 ($22<<8)|(A+$70)로 $24/25에 쓰고 주소를 1 올린다
    lda ($10)                                   ; F139 B2 10
    and #$0F                                    ; F13B 29 0F
    bne L_00_F172                               ; F13D D0 33            | $0F 비트 중 하나라도 1이면 → L_00_F172
    lda #$20                                    ; F13F A9 20
    jsr script_put_char                         ; F141 20 0E F0         | 문자 A를 BAT 워드 ($22<<8)|(A+$70)로 $24/25에 쓰고 주소를 1 올린다
    lda $10                                     ; F144 A5 10
    sec                                         ; F146 38
    sbc #$01                                    ; F147 E9 01
    sta $10                                     ; F149 85 10
    lda $11                                     ; F14B A5 11
    sbc #$00                                    ; F14D E9 00
    sta $11                                     ; F14F 85 11
    lda ($10)                                   ; F151 B2 10
    ror a                                       ; F153 6A
    ror a                                       ; F154 6A
    ror a                                       ; F155 6A
    ror a                                       ; F156 6A
    and #$0F                                    ; F157 29 0F
    bne L_00_F188                               ; F159 D0 2D            | $0F 비트 중 하나라도 1이면 → L_00_F188
    lda #$20                                    ; F15B A9 20
    jsr script_put_char                         ; F15D 20 0E F0         | 문자 A를 BAT 워드 ($22<<8)|(A+$70)로 $24/25에 쓰고 주소를 1 올린다
    lda ($10)                                   ; F160 B2 10
    and #$0F                                    ; F162 29 0F
    bne L_00_F18D                               ; F164 D0 27            | $0F 비트 중 하나라도 1이면 → L_00_F18D
    lda #$20                                    ; F166 A9 20
    jmp script_put_char                         ; F168 4C 0E F0         | → 문자 A를 BAT 워드 ($22<<8)|(A+$70)로 $24/25에 쓰고 주소를 1 올린다

L_00_F16B:
    jsr script_put_hex_digit                    ; F16B 20 03 F0         | A 하위 4비트를 16진 숫자 한 글자로 그린다(0–9는 $30+, A–F는 $41+)
    lda ($10)                                   ; F16E B2 10
    and #$0F                                    ; F170 29 0F
L_00_F172:
    jsr script_put_hex_digit                    ; F172 20 03 F0         | A 하위 4비트를 16진 숫자 한 글자로 그린다(0–9는 $30+, A–F는 $41+)
    lda $10                                     ; F175 A5 10
    sec                                         ; F177 38
    sbc #$01                                    ; F178 E9 01
    sta $10                                     ; F17A 85 10
    lda $11                                     ; F17C A5 11
    sbc #$00                                    ; F17E E9 00
    sta $11                                     ; F180 85 11
    lda ($10)                                   ; F182 B2 10
    ror a                                       ; F184 6A
    ror a                                       ; F185 6A
    ror a                                       ; F186 6A
    ror a                                       ; F187 6A
L_00_F188:
    jsr script_put_hex_digit                    ; F188 20 03 F0         | A 하위 4비트를 16진 숫자 한 글자로 그린다(0–9는 $30+, A–F는 $41+)
    lda ($10)                                   ; F18B B2 10
L_00_F18D:
    jmp script_put_hex_digit                    ; F18D 4C 03 F0         | → A 하위 4비트를 16진 숫자 한 글자로 그린다(0–9는 $30+, A–F는 $41+)


; 명령 $85: 점수 $2780/81의 BCD 4자리와 고정 문자 0을 쓴다. 표시값은 BCD 값의 10배.
script_op_85_score:
    lda #$81                                    ; F190 A9 81
    sta $10                                     ; F192 85 10
    lda #$27                                    ; F194 A9 27
    sta $11                                     ; F196 85 11
    jsr print_bcd4_blank_zero                   ; F198 20 2A F1         | $10/11=BCD 2바이트 중 상위 바이트 주소
    lda #$30                                    ; F19B A9 30
    jmp script_put_char                         ; F19D 4C 0E F0         | → 문자 A를 BAT 워드 ($22<<8)|(A+$70)로 $24/25에 쓰고 주소를 1 올린다


; 명령 $86: game_timer의 BCD 2자리를 앞자리 0도 포함해 쓴다.
script_op_86_timer:
    lda game_timer                              ; F1A0 AD 0F 27         | game_timer: 남은 시간 BCD
    ror a                                       ; F1A3 6A
    ror a                                       ; F1A4 6A
    ror a                                       ; F1A5 6A
    ror a                                       ; F1A6 6A
    jsr script_put_hex_digit                    ; F1A7 20 03 F0         | A 하위 4비트를 16진 숫자 한 글자로 그린다(0–9는 $30+, A–F는 $41+)
    lda game_timer                              ; F1AA AD 0F 27
    jmp script_put_hex_digit                    ; F1AD 4C 03 F0         | → A 하위 4비트를 16진 숫자 한 글자로 그린다(0–9는 $30+, A–F는 $41+)


; script_05226으로 점수를 (열 3, 행 3)에 다시 쓴다.
job_draw_score:
    lda #<script_05226                          ; F1B0 A9 26
    sta $22                                     ; F1B2 85 22
    lda #>script_05226                          ; F1B4 A9 72
    sta $23                                     ; F1B6 85 23
    jmp job_script_draw                         ; F1B8 4C CB EF         | → $22/23=스크립트


; script_05221로 하이스코어를 (열 $0E, 행 3)에 다시 쓴다.
job_draw_hiscore:
    lda #<script_05221                          ; F1BB A9 21
    sta $22                                     ; F1BD 85 22
    lda #>script_05221                          ; F1BF A9 72
    sta $23                                     ; F1C1 85 23
    jmp job_script_draw                         ; F1C3 4C CB EF         | → $22/23=스크립트


; [흐름] 전원 직후. 스크롤을 0으로 하고 회사 로고 로드를 큐에 넣는다. 대기 카운터 $3F, 작업이 끝나면 $02.
flow_01_power_on:
    lda #$00                                    ; F1C6 A9 00
    sta $2000+scroll_main_x_lo                  ; F1C8 8D 4F 20
    lda #$00                                    ; F1CB A9 00
    sta $2000+scroll_main_x_hi                  ; F1CD 8D 50 20
    lda #$00                                    ; F1D0 A9 00
    sta $2000+scroll_hud_x_lo                   ; F1D2 8D 51 20
    lda #$00                                    ; F1D5 A9 00
    sta $2000+scroll_hud_x_hi                   ; F1D7 8D 52 20
    lda #<job_load_company_logo                 ; F1DA A9 98            | job_load_company_logo의 주소: 전원 직후 화면: 글꼴 타일, 배경 팔레트 세트 8, 타일…
    sta $24                                     ; F1DC 85 24
    lda #>job_load_company_logo                 ; F1DE A9 E8
    sta $25                                     ; F1E0 85 25
    jsr job_enqueue                             ; F1E2 20 AA E1         | $24/$25(핸들러)와 $22/$23(인자)을 256바이트 링 $2811에 넣고 쓰기 인덱스 $45를 4…
    lda #$3F                                    ; F1E5 A9 3F
    sta obj_var_29CE,x                          ; F1E7 9D CE 29         | obj_var_29CE: 객체마다 용도가 다르다
    lda #$02                                    ; F1EA A9 02
    jmp obj_change_after_jobs                   ; F1EC 4C 59 E8         | → A=바꿀 번호


; [흐름] 로고 표시. 63프레임이 지나거나 RUN이 눌리면 배경 페이드아웃 $D0을 만들고 $03으로 간다.
flow_02_logo_wait:
    lda pad_pressed                             ; F1EF A5 67            | pad_pressed: 새로 눌린 버튼
    and #$08                                    ; F1F1 29 08            | pad_pressed 검사: bit3(Run)
    beq L_00_F200                               ; F1F3 F0 0B            | 비트가 꺼져 있으면 → L_00_F200
L_00_F1F5:
    lda #$D0                                    ; F1F5 A9 D0            | 객체 $D0 생성: fade_d0_init
    jsr obj_spawn                               ; F1F7 20 DB E4         | A=객체 번호, $22/$23=인자(obj_param0/1)
    lda #$03                                    ; F1FA A9 03            | 객체 번호 변경: $03 = flow_03_logo_fade_wait
    sta obj_type,x                              ; F1FC 9D 11 29         | obj_type: 객체 번호
    rts                                         ; F1FF 60

L_00_F200:
    dec obj_var_29CE,x                          ; F200 DE CE 29         | obj_var_29CE: 대기 카운터
    beq L_00_F206                               ; F203 F0 01            | obj_var_29CE 감소 결과가 0이면 → L_00_F206
    rts                                         ; F205 60

L_00_F206:
    bra L_00_F1F5                               ; F206 80 ED


; [흐름] 페이드가 끝나기를 기다린 뒤 $22D7=$FF(타이틀·데모 구간 허용)로 하고 $06으로 간다. 번호 $04·$05도 같은
; 핸들러다.
flow_03_logo_fade_wait:
    jsr obj_has_no_child                        ; F208 20 45 E8         | 바로 뒤 슬롯의 깊이가 자신보다 깊지 않으면(자식 없음) C=1, 자식이 있으면 C=0.…
    bcs L_00_F20E                               ; F20B B0 01            | 자식 객체가 없으면 → L_00_F20E
    rts                                         ; F20D 60

L_00_F20E:
    lda #$06                                    ; F20E A9 06            | 객체 번호 변경: $06 = flow_06_title_clear
    sta obj_type,x                              ; F210 9D 11 29         | obj_type: 객체 번호
    lda #$FF                                    ; F213 A9 FF
    sta attract_enabled                         ; F215 8D D7 22         | attract_enabled: 회사 로고가 끝나면 $FF
    rts                                         ; F218 60


; [흐름] 타이틀 순환의 시작. 자식이 없어지면 BAT를 지우고 $07로 간다.
flow_06_title_clear:
    jsr obj_has_no_child                        ; F219 20 45 E8         | 바로 뒤 슬롯의 깊이가 자신보다 깊지 않으면(자식 없음) C=1, 자식이 있으면 C=0.…
    bcs L_00_F21F                               ; F21C B0 01            | 자식 객체가 없으면 → L_00_F21F
    rts                                         ; F21E 60 [ghidra]

L_00_F21F:
    lda #<job_vram_clear                        ; F21F A9 8D            | job_vram_clear의 주소: vram_clear로 BAT를 지운다
    sta $24                                     ; F221 85 24
    lda #>job_vram_clear                        ; F223 A9 E8
    sta $25                                     ; F225 85 25
    lda #$05                                    ; F227 A9 05
    sta $22                                     ; F229 85 22
    lda #$40                                    ; F22B A9 40
    sta $23                                     ; F22D 85 23
    jsr job_enqueue                             ; F22F 20 AA E1         | $24/$25(핸들러)와 $22/$23(인자)을 256바이트 링 $2811에 넣고 쓰기 인덱스 $45를 4…
    lda #$07                                    ; F232 A9 07
    jmp obj_change_after_jobs                   ; F234 4C 59 E8         | → A=바꿀 번호


; [흐름] 시차 분할·컨티뉴·$275C·$2708(게임 중)을 0으로, x 한계를 0–$6F로 하고 타이틀 인트로 $F0을 만든 뒤 $08로
; 간다.
flow_07_title_intro_start:
    stz parallax_split_on                       ; F237 64 0C            | parallax_split_on: 0이 아니면 화면을 두 번 나눠 위 배경을 느리게 스크롤한다
    stz parallax_split_phase                    ; F239 64 0D            | parallax_split_phase: 두 분할 중 몇 번째인지 세는 값(bit0)
    stz continues                               ; F23B 9C FC 26         | continues: 남은 컨티뉴 수
    stz game_started                            ; F23E 9C 5C 27         | game_started: 타이틀에서 0, RUN으로 시작하면 1. 읽는 코드가 없다
    stz game_active                             ; F241 9C 08 27         | game_active: 0이면 데모
    lda #$00                                    ; F244 A9 00
    sta enemy_x_min                             ; F246 8D 0D 27         | enemy_x_min: 레벨 헤더: 적 이동 검사 obj_move_check의 x 상위 최솟값
    lda #$6F                                    ; F249 A9 6F
    sta enemy_x_max                             ; F24B 8D 0E 27         | enemy_x_max: 레벨 헤더: 같은 한계의 최댓값(미포함)
    lda #$08                                    ; F24E A9 08            | 객체 번호 변경: $08 = flow_08_demo_prepare
    sta obj_type,x                              ; F250 9D 11 29         | obj_type: 객체 번호
    lda #$F0                                    ; F253 A9 F0            | 객체 $F0 생성: title_f0_intro_init
    jmp obj_spawn                               ; F255 4C DB E4         | → A=객체 번호, $22/$23=인자(obj_param0/1)


; [흐름] 타이틀 인트로가 끝나면 데모 준비: 점수 0, 잔기 0, 무기 없음, 체력 112, 난수·프레임 카운터 초기화,
; 스테이지=(++$275A)&3. $11로 간다.
; 초깃값이 0이므로 첫 데모는 2면이고 3면, 4면, 1면 순으로 돈다.
flow_08_demo_prepare:
    jsr obj_has_no_child                        ; F258 20 45 E8         | 바로 뒤 슬롯의 깊이가 자신보다 깊지 않으면(자식 없음) C=1, 자식이 있으면 C=0.…
    bcs L_00_F25E                               ; F25B B0 01            | 자식 객체가 없으면 → L_00_F25E
    rts                                         ; F25D 60

L_00_F25E:
    jsr score_reset                             ; F25E 20 6A 6B         | 점수 $2780/1=0, 추가 목숨 표 포인터 $2783/4=extend_score_table로 초기화한다
    lda #$11                                    ; F261 A9 11            | 객체 번호 변경: $11 = flow_11_intro_wait
    sta obj_type,x                              ; F263 9D 11 29         | obj_type: 객체 번호
    stz lives                                   ; F266 9C 55 27         | lives: 남은 목숨
    inc demo_stage_counter                      ; F269 EE 5A 27         | demo_stage_counter: 데모마다 1 늘고 하위 2비트가 데모 스테이지
    lda demo_stage_counter                      ; F26C AD 5A 27
    and #$03                                    ; F26F 29 03
    sta stage_index                             ; F271 8D 53 27         | stage_index: 현재 면(0–4)
    stz armed_interval_row                      ; F274 9C 51 27         | armed_interval_row: armed_spawn_interval의 행
    stz weapon                                  ; F277 9C 57 27         | weapon: 들고 있는 무기
    stz game_events                             ; F27A 9C CA 27         | game_events: bit0 플레이어 처리 끝, bit1 5면 마돈나 도착, bit2 목표 진행 신호, bit3 목표…
    lda #$00                                    ; F27D A9 00
    sta player_hp_lo                            ; F27F 8D C8 27         | player_hp_lo: 플레이어 체력의 소수부
    lda #$70                                    ; F282 A9 70
    sta player_hp_hi                            ; F284 8D C9 27         | player_hp_hi: 플레이어 체력의 정수부(가득 = $70)
    jsr rng_seed                                ; F287 20 BB 64         | 난수 상태를 $278A/B=$92B9, $278C/D=$92BA로 초기화한다
    lda #$00                                    ; F28A A9 00
    sta frame_counter                           ; F28C 8D 02 27         | frame_counter: 프레임 카운터
    lda #$00                                    ; F28F A9 00
    sta frame_counter_rise                      ; F291 8D 03 27         | frame_counter_rise: $2702에서 0→1로 바뀐 비트
    rts                                         ; F294 60


; [흐름] 타이틀·데모 중 RUN. 자식을 모두 없애고 시차 분할을 끈 뒤 BAT를 지우고 $0A로 간다.
flow_09_run_pressed:
    jsr obj_remove_children                     ; F295 20 FA E7         | 자식이 없으면 C=1. 있으면 바로 뒤 자식의 번호를 0으로 해서 한 프레임에 하나씩…
    bcs L_00_F29B                               ; F298 B0 01            | obj_remove_children 결과가 C=1이면 → L_00_F29B
    rts                                         ; F29A 60

L_00_F29B:
    stz parallax_split_on                       ; F29B 64 0C            | parallax_split_on: 0이 아니면 화면을 두 번 나눠 위 배경을 느리게 스크롤한다
    lda #<job_vram_clear                        ; F29D A9 8D            | job_vram_clear의 주소: vram_clear로 BAT를 지운다
    sta $24                                     ; F29F 85 24
    lda #>job_vram_clear                        ; F2A1 A9 E8
    sta $25                                     ; F2A3 85 25
    lda #$05                                    ; F2A5 A9 05
    sta $22                                     ; F2A7 85 22
    lda #$40                                    ; F2A9 A9 40
    sta $23                                     ; F2AB 85 23
    jsr job_enqueue                             ; F2AD 20 AA E1         | $24/$25(핸들러)와 $22/$23(인자)을 256바이트 링 $2811에 넣고 쓰기 인덱스 $45를 4…
    lda #$0A                                    ; F2B0 A9 0A
    jmp obj_change_after_jobs                   ; F2B2 4C 59 E8         | → A=바꿀 번호


; [흐름] 시작 대기 화면. 스크롤 0, 타이틀 그림과 저작권 문구, 16프레임 간격으로 깜빡이는 PUSH RUN BUTTON을 띄우고
; 점수를 지운다. 소리를 멈추고($FF) $0B로 간다.
flow_0a_start_screen:
    lda #$00                                    ; F2B5 A9 00
    sta title_secret_flag                       ; F2B7 8D 09 22         | title_secret_flag: 타이틀의 숨은 입력이 맞으면 $FF
    lda #$00                                    ; F2BA A9 00
    sta title_secret_count                      ; F2BC 8D 0A 22         | title_secret_count: 타이틀에서 왼쪽을 누른 채 II를 누른 횟수
    lda #$00                                    ; F2BF A9 00
    sta $2000+scroll_main_x_lo                  ; F2C1 8D 4F 20
    lda #$00                                    ; F2C4 A9 00
    sta $2000+scroll_main_x_hi                  ; F2C6 8D 50 20
    lda #$00                                    ; F2C9 A9 00
    sta $2000+scroll_hud_x_lo                   ; F2CB 8D 51 20
    lda #$00                                    ; F2CE A9 00
    sta $2000+scroll_hud_x_hi                   ; F2D0 8D 52 20
    lda #<job_load_title                        ; F2D3 A9 C9            | job_load_title의 주소: 타이틀 화면: 글꼴 타일, 배경 팔레트 세트 5, 타일…
    sta $24                                     ; F2D5 85 24
    lda #>job_load_title                        ; F2D7 A9 E8
    sta $25                                     ; F2D9 85 25
    jsr job_enqueue                             ; F2DB 20 AA E1         | $24/$25(핸들러)와 $22/$23(인자)을 256바이트 링 $2811에 넣고 쓰기 인덱스 $45를 4…
    lda #<job_script_draw                       ; F2DE A9 CB            | job_script_draw의 주소: $22/23=스크립트
    sta $24                                     ; F2E0 85 24
    lda #>job_script_draw                       ; F2E2 A9 EF
    sta $25                                     ; F2E4 85 25
    lda #<script_05230                          ; F2E6 A9 30
    sta $22                                     ; F2E8 85 22
    lda #>script_05230                          ; F2EA A9 72
    sta $23                                     ; F2EC 85 23
    jsr job_enqueue                             ; F2EE 20 AA E1         | $24/$25(핸들러)와 $22/$23(인자)을 256바이트 링 $2811에 넣고 쓰기 인덱스 $45를 4…
    lda #<script_05245                          ; F2F1 A9 45
    sta $22                                     ; F2F3 85 22
    lda #>script_05245                          ; F2F5 A9 72
    sta $23                                     ; F2F7 85 23
    lda #$10                                    ; F2F9 A9 10
    jsr spawn_blink_text                        ; F2FB 20 12 E1         | 깜빡이는 문구 객체 $62를 만든다
    jsr score_reset                             ; F2FE 20 6A 6B         | 점수 $2780/1=0, 추가 목숨 표 포인터 $2783/4=extend_score_table로 초기화한다
    inc obj_type,x                              ; F301 FE 11 29         | obj_type: 객체 번호
    lda #$FF                                    ; F304 A9 FF            | 소리 $FF: 모든 음악·효과음 정지(PCM 제외)
    jsr sound_request                           ; F306 20 08 F9         | A=소리 번호를 16칸 링 $3157(인덱스 $3177, 감소)에 넣는다
    stz pause_allowed                           ; F309 64 0A            | pause_allowed: 0이 아니면 RUN 일시정지 허용
    rts                                         ; F30B 60


; [흐름] RUN 대기. 눌리면 효과음 $11, $2708=1, 잔기=$2704(2), 스테이지 0, 무기 없음, 컨티뉴 3으로 $0C.
; 왼쪽을 누른 채 II를 누르면 $220A가 늘고, RUN 때 정확히 3이면 $2209를 $FF로 만든다. $2209를 읽는 코드는 없다.
flow_0b_wait_run:
    lda pad_pressed                             ; F30C A5 67            | pad_pressed: 새로 눌린 버튼
    and #$08                                    ; F30E 29 08            | pad_pressed 검사: bit3(Run)
    bne L_00_F324                               ; F310 D0 12            | 비트가 켜져 있으면 → L_00_F324
    lda pad_held                                ; F312 A5 5D            | pad_held: 누르고 있는 버튼
    and #$80                                    ; F314 29 80            | pad_held 검사: bit7(왼쪽)
    bne L_00_F319                               ; F316 D0 01            | 비트가 켜져 있으면 → L_00_F319
    rts                                         ; F318 60

L_00_F319:
    lda pad_pressed                             ; F319 A5 67
    and #$02                                    ; F31B 29 02            | pad_pressed 검사: bit1(II)
    bne L_00_F320                               ; F31D D0 01            | 비트가 켜져 있으면 → L_00_F320
    rts                                         ; F31F 60

L_00_F320:
    inc title_secret_count                      ; F320 EE 0A 22         | title_secret_count: 타이틀에서 왼쪽을 누른 채 II를 누른 횟수
    rts                                         ; F323 60

L_00_F324:
    lda title_secret_count                      ; F324 AD 0A 22
    cmp #$03                                    ; F327 C9 03
    bne L_00_F32E                               ; F329 D0 03            | A ≠ $03이면 → L_00_F32E
    dec title_secret_flag                       ; F32B CE 09 22 [ghidra] | title_secret_flag: 타이틀의 숨은 입력이 맞으면 $FF
L_00_F32E:
    lda #$11                                    ; F32E A9 11            | 소리 $11: 타이틀에서 RUN을 누름
    jsr sound_request                           ; F330 20 08 F9         | A=소리 번호를 16칸 링 $3157(인덱스 $3177, 감소)에 넣는다
    lda #$01                                    ; F333 A9 01
    sta game_started                            ; F335 8D 5C 27         | game_started: 타이틀에서 0, RUN으로 시작하면 1. 읽는 코드가 없다
    sta game_active                             ; F338 8D 08 27         | game_active: 0이면 데모
    lda start_lives                             ; F33B AD 04 27         | start_lives: 시작·컨티뉴 때의 잔기(항상 2)
    sta lives                                   ; F33E 8D 55 27         | lives: 남은 목숨
    stz stage_index                             ; F341 9C 53 27         | stage_index: 현재 면(0–4)
    stz weapon                                  ; F344 9C 57 27         | weapon: 들고 있는 무기
    lda #$03                                    ; F347 A9 03
    sta continues                               ; F349 8D FC 26         | continues: 남은 컨티뉴 수
    lda #$0C                                    ; F34C A9 0C
    jmp obj_change_after_jobs                   ; F34E 4C 59 E8         | → A=바꿀 번호


; [흐름] 자식을 모두 없애고 BAT를 지운 뒤 카운터 $40으로 $0D.
flow_0c_start_clear:
    jsr obj_remove_children                     ; F351 20 FA E7         | 자식이 없으면 C=1. 있으면 바로 뒤 자식의 번호를 0으로 해서 한 프레임에 하나씩…
    bcs L_00_F357                               ; F354 B0 01            | obj_remove_children 결과가 C=1이면 → L_00_F357
    rts                                         ; F356 60

L_00_F357:
    lda #<job_vram_clear                        ; F357 A9 8D            | job_vram_clear의 주소: vram_clear로 BAT를 지운다
    sta $24                                     ; F359 85 24
    lda #>job_vram_clear                        ; F35B A9 E8
    sta $25                                     ; F35D 85 25
    lda #$05                                    ; F35F A9 05
    sta $22                                     ; F361 85 22
    lda #$40                                    ; F363 A9 40
    sta $23                                     ; F365 85 23
    jsr job_enqueue                             ; F367 20 AA E1         | $24/$25(핸들러)와 $22/$23(인자)을 256바이트 링 $2811에 넣고 쓰기 인덱스 $45를 4…
    lda #$40                                    ; F36A A9 40
    sta obj_param2,x                            ; F36C 9D CA 2A         | obj_param2: 64프레임 대기 카운터
    inc obj_type,x                              ; F36F FE 11 29         | obj_type: 객체 번호
    rts                                         ; F372 60


; [흐름] 64프레임 기다린 뒤 $10.
flow_0d_start_delay:
    dec obj_param2,x                            ; F373 DE CA 2A         | obj_param2: 64프레임 대기 카운터
    beq L_00_F379                               ; F376 F0 01            | obj_param2 감소 결과가 0이면 → L_00_F379
    rts                                         ; F378 60

L_00_F379:
    lda #$10                                    ; F379 A9 10            | 객체 번호 변경: $10 = flow_10_stage_intro
    sta obj_type,x                              ; F37B 9D 11 29         | obj_type: 객체 번호
    rts                                         ; F37E 60


; [흐름] 면 시작 연출. 자식 정리 후 체력을 112로 채우고 연출 객체를 만든다: 1면 $F4, 2–4면 $F8, 5면 $FC. $11로
; 간다.
flow_10_stage_intro:
    jsr obj_remove_children                     ; F37F 20 FA E7         | 자식이 없으면 C=1. 있으면 바로 뒤 자식의 번호를 0으로 해서 한 프레임에 하나씩…
    bcs L_00_F385                               ; F382 B0 01            | obj_remove_children 결과가 C=1이면 → L_00_F385
    rts                                         ; F384 60 [ghidra]

L_00_F385:
    stz parallax_split_on                       ; F385 64 0C            | parallax_split_on: 0이 아니면 화면을 두 번 나눠 위 배경을 느리게 스크롤한다
    stz parallax_split_phase                    ; F387 64 0D            | parallax_split_phase: 두 분할 중 몇 번째인지 세는 값(bit0)
    lda #$00                                    ; F389 A9 00
    sta player_hp_lo                            ; F38B 8D C8 27         | player_hp_lo: 플레이어 체력의 소수부
    lda #$70                                    ; F38E A9 70
    sta player_hp_hi                            ; F390 8D C9 27         | player_hp_hi: 플레이어 체력의 정수부(가득 = $70)
    inc obj_type,x                              ; F393 FE 11 29         | obj_type: 객체 번호
    lda stage_index                             ; F396 AD 53 27         | stage_index: 현재 면(0–4)
    bne L_00_F3A0                               ; F399 D0 05            | stage_index ≠ 0이면 → L_00_F3A0
    lda #$F4                                    ; F39B A9 F4
L_00_F39D:
    jmp obj_spawn                               ; F39D 4C DB E4         | → A=객체 번호, $22/$23=인자(obj_param0/1)

L_00_F3A0:
    cmp #$04                                    ; F3A0 C9 04
    bne L_00_F3A8                               ; F3A2 D0 04            | A ≠ $04이면 → L_00_F3A8
    lda #$FC                                    ; F3A4 A9 FC
    bra L_00_F39D                               ; F3A6 80 F5

L_00_F3A8:
    lda #$F8                                    ; F3A8 A9 F8
    bra L_00_F39D                               ; F3AA 80 F1


; [흐름] 연출 객체가 사라지면 큐를 비운 뒤 $12.
flow_11_intro_wait:
    jsr obj_has_no_child                        ; F3AC 20 45 E8         | 바로 뒤 슬롯의 깊이가 자신보다 깊지 않으면(자식 없음) C=1, 자식이 있으면 C=0.…
    bcs L_00_F3B2                               ; F3AF B0 01            | 자식 객체가 없으면 → L_00_F3B2
    rts                                         ; F3B1 60

L_00_F3B2:
    lda #$12                                    ; F3B2 A9 12
    jmp obj_change_after_jobs                   ; F3B4 4C 59 E8         | → A=바꿀 번호


; ($26),Y를 A로 읽고 Y를 1 올린다. obj_type_12의 스테이지 헤더 읽기용.
level_header_next_byte:
    lda ($26),y                                 ; F3B7 B1 26
    iny                                         ; F3B9 C8
    rts                                         ; F3BA 60


; [흐름] level_table에서 스테이지 헤더 16바이트를 RAM에 펼치고 그 뒤 배치 데이터 주소를 $4B/4C에 둔다. 보스 체력
; 112, BAT 지우기와 job_load_stage를 큐에 넣고 끝나면 $13.
flow_12_load_stage:
    lda #<level_table                           ; F3BB A9 6C            | level_table의 주소: 면별 level_header 포인터 5개
    sta $24                                     ; F3BD 85 24
    lda #>level_table                           ; F3BF A9 6F
    sta $25                                     ; F3C1 85 25
    lda stage_index                             ; F3C3 AD 53 27         | stage_index: 현재 면(0–4)
    asl a                                       ; F3C6 0A
    tay                                         ; F3C7 A8
    lda ($24),y                                 ; F3C8 B1 24
    sta $26                                     ; F3CA 85 26
    iny                                         ; F3CC C8
    lda ($24),y                                 ; F3CD B1 24
    sta $27                                     ; F3CF 85 27
    cly                                         ; F3D1 C2
    bsr level_header_next_byte                  ; F3D2 44 E3            | ($26),Y를 A로 읽고 Y를 1 올린다
    sta stage_x_min                             ; F3D4 8D 0B 27         | stage_x_min: 레벨 헤더: 플레이어·카메라 한계 이동의 x 상위 최솟값
    bsr level_header_next_byte                  ; F3D7 44 DE            | ($26),Y를 A로 읽고 Y를 1 올린다
    sta stage_x_max                             ; F3D9 8D 0C 27         | stage_x_max: 레벨 헤더: 같은 한계의 최댓값(미포함)
    bsr level_header_next_byte                  ; F3DC 44 D9            | ($26),Y를 A로 읽고 Y를 1 올린다
    sta enemy_x_min                             ; F3DE 8D 0D 27         | enemy_x_min: 레벨 헤더: 적 이동 검사 obj_move_check의 x 상위 최솟값
    bsr level_header_next_byte                  ; F3E1 44 D4            | ($26),Y를 A로 읽고 Y를 1 올린다
    sta enemy_x_max                             ; F3E3 8D 0E 27         | enemy_x_max: 레벨 헤더: 같은 한계의 최댓값(미포함)
    bsr level_header_next_byte                  ; F3E6 44 CF            | ($26),Y를 A로 읽고 Y를 1 올린다
    sta player_start_x_hi                       ; F3E8 8D 0A 27         | player_start_x_hi: 플레이어 시작 x 상위 바이트
    bsr level_header_next_byte                  ; F3EB 44 CA            | ($26),Y를 A로 읽고 Y를 1 올린다
    sta stage_walk_speed                        ; F3ED 8D 09 27         | stage_walk_speed: 스테이지 진행 방향의 이동 속도(부호 있음)
    bsr level_header_next_byte                  ; F3F0 44 C5            | ($26),Y를 A로 읽고 Y를 1 올린다
    sta stage_music                             ; F3F2 8D 59 27         | stage_music: 현재 스테이지의 음악 번호
    bsr level_header_next_byte                  ; F3F5 44 C0            | ($26),Y를 A로 읽고 Y를 1 올린다
    sta level_clear_arg                         ; F3F7 8D E7 26         | level_clear_arg: 스테이지 헤더 8번째 바이트
    bsr level_header_next_byte                  ; F3FA 44 BB            | ($26),Y를 A로 읽고 Y를 1 올린다
    sta metatile_base_lo                        ; F3FC 8D 10 27         | metatile_base_lo: 현재 스테이지의 메타타일 기준 주소 하위(뱅크 $0B 기준 오프셋)
    bsr level_header_next_byte                  ; F3FF 44 B6            | ($26),Y를 A로 읽고 Y를 1 올린다
    sta metatile_base_hi                        ; F401 8D 11 27         | metatile_base_hi: 현재 스테이지의 메타타일 기준 주소 상위
    bsr level_header_next_byte                  ; F404 44 B1            | ($26),Y를 A로 읽고 Y를 1 올린다
    sta level_header_unused                     ; F406 8D E8 26         | level_header_unused: $26E8–$26ED
    bsr level_header_next_byte                  ; F409 44 AC            | ($26),Y를 A로 읽고 Y를 1 올린다
    sta $26E9                                   ; F40B 8D E9 26
    bsr level_header_next_byte                  ; F40E 44 A7            | ($26),Y를 A로 읽고 Y를 1 올린다
    sta $26EA                                   ; F410 8D EA 26
    bsr level_header_next_byte                  ; F413 44 A2            | ($26),Y를 A로 읽고 Y를 1 올린다
    sta $26EB                                   ; F415 8D EB 26
    bsr level_header_next_byte                  ; F418 44 9D            | ($26),Y를 A로 읽고 Y를 1 올린다
    sta $26EC                                   ; F41A 8D EC 26
    bsr level_header_next_byte                  ; F41D 44 98            | ($26),Y를 A로 읽고 Y를 1 올린다
    sta $26ED                                   ; F41F 8D ED 26
    sty $22                                     ; F422 84 22
    lda $26                                     ; F424 A5 26
    clc                                         ; F426 18
    adc $22                                     ; F427 65 22
    sta $26                                     ; F429 85 26
    cla                                         ; F42B 62
    adc $27                                     ; F42C 65 27
    sta $27                                     ; F42E 85 27
    lda $26                                     ; F430 A5 26
    sta level_objects_ptr_lo                    ; F432 85 4B            | level_objects_ptr_lo: 현재 스테이지의 열별 출현·배치 데이터 주소 하위
    lda $27                                     ; F434 A5 27
    sta level_objects_ptr_hi                    ; F436 85 4C            | level_objects_ptr_hi: 현재 스테이지의 열별 출현·배치 데이터 주소 상위
    lda #$70                                    ; F438 A9 70
    sta boss_hp                                 ; F43A 8D DC 27         | boss_hp: 보스 체력
    lda #<job_vram_clear                        ; F43D A9 8D            | job_vram_clear의 주소: vram_clear로 BAT를 지운다
    sta $24                                     ; F43F 85 24
    lda #>job_vram_clear                        ; F441 A9 E8
    sta $25                                     ; F443 85 25
    lda stage_index                             ; F445 AD 53 27
    sta $22                                     ; F448 85 22
    lda level_clear_arg                         ; F44A AD E7 26
    sta $23                                     ; F44D 85 23
    jsr job_enqueue                             ; F44F 20 AA E1         | $24/$25(핸들러)와 $22/$23(인자)을 256바이트 링 $2811에 넣고 쓰기 인덱스 $45를 4…
    lda #<job_load_stage                        ; F452 A9 B5            | job_load_stage의 주소: 스테이지 화면 전체를 올린다: 글꼴, 스테이지 타일…
    sta $24                                     ; F454 85 24
    lda #>job_load_stage                        ; F456 A9 E9
    sta $25                                     ; F458 85 25
    jsr job_enqueue                             ; F45A 20 AA E1         | $24/$25(핸들러)와 $22/$23(인자)을 256바이트 링 $2811에 넣고 쓰기 인덱스 $45를 4…
    lda #$13                                    ; F45D A9 13
    jmp obj_change_after_jobs                   ; F45F 4C 59 E8         | → A=바꿀 번호


; [흐름] 열별 배치 비트맵 $2800–$280F, hit_events, $27DD, $27DB를 0으로, 출현 예산 $27DA=4로 하고 플레이어 $30을
; 만든다. $14로 간다.
; 3면은 시차 분할 줄 $C8, 5면은 $F8을 켠다.
flow_13_spawn_player:
    lda #$00                                    ; F462 A9 00
    sta spawned_columns                         ; F464 8D 00 28         | spawned_columns: $2800–$280F
    tii spawned_columns, $2801, $000F           ; F467 73 00 28 01 28 0F 00
    stz hit_events                              ; F46E 9C D6 27         | hit_events: bit0 정수 피해, bit1 소수 피해, bit2 앞이 막힘, bit3 보스1 붙잡기, bit4…
    stz boss_result_flags                       ; F471 9C DD 27         | boss_result_flags: bit7 보스 격파 완료, bit6 적 공격으로 체력 0(읽는 코드 없음)
    stz spawn_flags                             ; F474 9C DB 27         | spawn_flags: bit0 졸개 출현 중지, bit1 구역 출현 중지, bit2 플레이어 사망~무적(적 행동…
    lda #$04                                    ; F477 A9 04
    sta spawn_budget                            ; F479 8D DA 27         | spawn_budget: 동시 출현 예산, 4에서 시작
    lda #$14                                    ; F47C A9 14            | 객체 번호 변경: $14 = flow_14_playing
    sta obj_type,x                              ; F47E 9D 11 29         | obj_type: 객체 번호
    lda #$30                                    ; F481 A9 30            | 객체 $30 생성: player_30_enter
    jsr obj_spawn                               ; F483 20 DB E4         | A=객체 번호, $22/$23=인자(obj_param0/1)
    stz $2000+pause_block                       ; F486 9C 0B 20
    stz pause_allowed                           ; F489 64 0A            | pause_allowed: 0이 아니면 RUN 일시정지 허용
    stz parallax_split_on                       ; F48B 64 0C            | parallax_split_on: 0이 아니면 화면을 두 번 나눠 위 배경을 느리게 스크롤한다
    lda stage_index                             ; F48D AD 53 27         | stage_index: 현재 면(0–4)
    cmp #$02                                    ; F490 C9 02
    bne L_00_F4AB                               ; F492 D0 17            | A ≠ $02이면 → L_00_F4AB
    stz parallax_split_phase                    ; F494 64 0D            | parallax_split_phase: 두 분할 중 몇 번째인지 세는 값(bit0)
    inc parallax_split_on                       ; F496 E6 0C
    lda #$C8                                    ; F498 A9 C8
    sta parallax_split_line_lo                  ; F49A 85 0E            | parallax_split_line_lo: 두 번째 분할의 RCR 값 하위
    lda #$00                                    ; F49C A9 00
    sta parallax_split_line_hi                  ; F49E 85 0F            | parallax_split_line_hi: 두 번째 분할의 RCR 값 상위
    lda #$00                                    ; F4A0 A9 00
    sta $2000+scroll_parallax_x_lo              ; F4A2 8D 55 20
    lda #$08                                    ; F4A5 A9 08
    sta $2000+scroll_parallax_x_hi              ; F4A7 8D 56 20
    rts                                         ; F4AA 60

L_00_F4AB:
    cmp #$04                                    ; F4AB C9 04
    beq L_00_F4B0                               ; F4AD F0 01            | A = $04이면 → L_00_F4B0
    rts                                         ; F4AF 60

L_00_F4B0:
    stz parallax_split_phase                    ; F4B0 64 0D
    inc parallax_split_on                       ; F4B2 E6 0C
    lda #$F8                                    ; F4B4 A9 F8
    sta parallax_split_line_lo                  ; F4B6 85 0E
    lda #$00                                    ; F4B8 A9 00
    sta parallax_split_line_hi                  ; F4BA 85 0F
    lda #$00                                    ; F4BC A9 00
    sta $2000+scroll_parallax_x_lo              ; F4BE 8D 55 20
    lda #$08                                    ; F4C1 A9 08
    sta $2000+scroll_parallax_x_hi              ; F4C3 8D 56 20
    rts                                         ; F4C6 60


; [흐름] 플레이 중. 게임이면 $0A=$FF(일시정지 허용). game_events bit0(플레이어 처리 끝)이 서면 일시정지를 막고,
; bit3(면 클리어)이면 $15, 아니면 $18로 간다.
flow_14_playing:
    lda game_active                             ; F4C7 AD 08 27         | game_active: 0이면 데모
    beq L_00_F4D0                               ; F4CA F0 04            | game_active = 0이면 → L_00_F4D0
    lda #$FF                                    ; F4CC A9 FF
    sta pause_allowed                           ; F4CE 85 0A            | pause_allowed: 0이 아니면 RUN 일시정지 허용
L_00_F4D0:
    lda game_events                             ; F4D0 AD CA 27         | game_events: bit0 플레이어 처리 끝, bit1 5면 마돈나 도착, bit2 목표 진행 신호, bit3 목표…
    bit #$01                                    ; F4D3 89 01            | game_events 검사: bit0(플레이어 처리 끝)
    bne L_00_F4D8                               ; F4D5 D0 01            | 비트가 켜져 있으면 → L_00_F4D8
    rts                                         ; F4D7 60

L_00_F4D8:
    stz $2000+pause_block                       ; F4D8 9C 0B 20
    stz pause_allowed                           ; F4DB 64 0A
    bit #$08                                    ; F4DD 89 08
    bne L_00_F4E7                               ; F4DF D0 06            | 비트가 켜져 있으면 → L_00_F4E7
    lda #$18                                    ; F4E1 A9 18            | 객체 번호 변경: $18 = flow_18_play_ended
    sta obj_type,x                              ; F4E3 9D 11 29         | obj_type: 객체 번호
    rts                                         ; F4E6 60

L_00_F4E7:
    lda #$15                                    ; F4E7 A9 15            | 객체 번호 변경: $15 = flow_15_stage_cleared
    sta obj_type,x                              ; F4E9 9D 11 29
    rts                                         ; F4EC 60


; [흐름] 면 클리어. 스테이지+1이 5 미만이면 저장하고 $275B=0으로 $1B, 5면이었으면 스테이지를 0으로 하고 엔딩 $16.
flow_15_stage_cleared:
    lda stage_index                             ; F4ED AD 53 27         | stage_index: 현재 면(0–4)
    inc a                                       ; F4F0 1A
    cmp #$05                                    ; F4F1 C9 05
    bcc L_00_F4FE                               ; F4F3 90 09            | A < $05이면 → L_00_F4FE
    cla                                         ; F4F5 62
    sta stage_index                             ; F4F6 8D 53 27
    lda #$16                                    ; F4F9 A9 16
    jmp obj_change_after_jobs                   ; F4FB 4C 59 E8         | → A=바꿀 번호

L_00_F4FE:
    sta stage_index                             ; F4FE 8D 53 27
    stz stage_result                            ; F501 9C 5B 27         | stage_result: 0=면 클리어로 다음 면, 1=플레이 끝으로 타이틀
    lda #$1B                                    ; F504 A9 1B
    jmp obj_change_after_jobs                   ; F506 4C 59 E8         | → A=바꿀 번호


; [흐름] 자식이 없어지면 엔딩 연출 $DC를 만들고 $17로 간다.
flow_16_ending_start:
    jsr obj_has_no_child                        ; F509 20 45 E8         | 바로 뒤 슬롯의 깊이가 자신보다 깊지 않으면(자식 없음) C=1, 자식이 있으면 C=0.…
    bcs L_00_F50F                               ; F50C B0 01            | 자식 객체가 없으면 → L_00_F50F
    rts                                         ; F50E 60 [ghidra]

L_00_F50F:
    inc obj_type,x                              ; F50F FE 11 29         | obj_type: 객체 번호
    lda #$DC                                    ; F512 A9 DC            | 객체 $DC 생성: ending_dc_setup
    jmp obj_spawn                               ; F514 4C DB E4         | → A=객체 번호, $22/$23=인자(obj_param0/1)


; [흐름] 엔딩 연출이 사라지면 소리를 멈추고 $19.
flow_17_ending_wait:
    jsr obj_has_no_child                        ; F517 20 45 E8         | 바로 뒤 슬롯의 깊이가 자신보다 깊지 않으면(자식 없음) C=1, 자식이 있으면 C=0.…
    bcs L_00_F51D                               ; F51A B0 01            | 자식 객체가 없으면 → L_00_F51D
    rts                                         ; F51C 60

L_00_F51D:
    lda #$FF                                    ; F51D A9 FF            | 소리 $FF: 모든 음악·효과음 정지(PCM 제외)
    jsr sound_request                           ; F51F 20 08 F9         | A=소리 번호를 16칸 링 $3157(인덱스 $3177, 감소)에 넣는다
    lda #$19                                    ; F522 A9 19
    jmp obj_change_after_jobs                   ; F524 4C 59 E8         | → A=바꿀 번호


; [흐름] 클리어 없이 끝남(게임오버 또는 데모 사망). 자식이 없어지면 $275B=1로 하고 $1B.
flow_18_play_ended:
    jsr obj_has_no_child                        ; F527 20 45 E8         | 바로 뒤 슬롯의 깊이가 자신보다 깊지 않으면(자식 없음) C=1, 자식이 있으면 C=0.…
    bcs L_00_F52D                               ; F52A B0 01            | 자식 객체가 없으면 → L_00_F52D
    rts                                         ; F52C 60 [ghidra]

L_00_F52D:
    stz stage_result                            ; F52D 9C 5B 27         | stage_result: 0=면 클리어로 다음 면, 1=플레이 끝으로 타이틀
    inc stage_result                            ; F530 EE 5B 27
    lda #$1B                                    ; F533 A9 1B            | 객체 번호 변경: $1B = flow_1b_next
    sta obj_type,x                              ; F535 9D 11 29         | obj_type: 객체 번호
    rts                                         ; F538 60


; [흐름] 엔딩 뒤 남은 자식을 모두 없애고 $06(타이틀)으로 돌아간다.
flow_19_back_to_title:
    jsr obj_remove_children                     ; F539 20 FA E7         | 자식이 없으면 C=1. 있으면 바로 뒤 자식의 번호를 0으로 해서 한 프레임에 하나씩…
    bcs L_00_F53F                               ; F53C B0 01            | obj_remove_children 결과가 C=1이면 → L_00_F53F
    rts                                         ; F53E 60 [ghidra]

L_00_F53F:
    lda #$06                                    ; F53F A9 06
    jmp obj_change_after_jobs                   ; F541 4C 59 E8         | → A=바꿀 번호


; RTS만 있는 빈 핸들러. 이 번호로 바꾸는 코드는 찾지 못했다.
flow_1a_unused:
    rts                                         ; F544 60 [ghidra]


; [흐름] 다음 갈 곳 결정. 데모($2708=0)이거나 $275B≠0이면 $06(타이틀), 게임 중이고 $275B=0이면 $10(다음 면).
flow_1b_next:
    lda game_active                             ; F545 AD 08 27         | game_active: 0이면 데모
    bne L_00_F550                               ; F548 D0 06            | game_active ≠ 0이면 → L_00_F550
    lda #$06                                    ; F54A A9 06            | 객체 번호 변경: $06 = flow_06_title_clear
    sta obj_type,x                              ; F54C 9D 11 29         | obj_type: 객체 번호
    rts                                         ; F54F 60

L_00_F550:
    lda stage_result                            ; F550 AD 5B 27         | stage_result: 0=면 클리어로 다음 면, 1=플레이 끝으로 타이틀
    bne L_00_F55B                               ; F553 D0 06            | stage_result ≠ 0이면 → L_00_F55B
    lda #$10                                    ; F555 A9 10            | 객체 번호 변경: $10 = flow_10_stage_intro
    sta obj_type,x                              ; F557 9D 11 29
    rts                                         ; F55A 60

L_00_F55B:
    lda #$06                                    ; F55B A9 06            | 객체 번호 변경: $06 = flow_06_title_clear
    sta obj_type,x                              ; F55D 9D 11 29
    rts                                         ; F560 60


; RTS만 있는 빈 핸들러. 이 번호로 바꾸는 코드는 찾지 못했다.
flow_1c_unused:
    rts                                         ; F561 60 [ghidra]


; 타이틀 인트로 시작. 화면 스크롤을 $4F/50=$0100, $51/52=$00FF로 두고 $F1로 간다.
title_f0_intro_init:
    lda #$00                                    ; F562 A9 00
    sta $2000+scroll_main_x_lo                  ; F564 8D 4F 20
    lda #$01                                    ; F567 A9 01
    sta $2000+scroll_main_x_hi                  ; F569 8D 50 20
    lda #$FF                                    ; F56C A9 FF
    sta $2000+scroll_hud_x_lo                   ; F56E 8D 51 20
    lda #$00                                    ; F571 A9 00
    sta $2000+scroll_hud_x_hi                   ; F573 8D 52 20
    lda #$F1                                    ; F576 A9 F1
    jmp obj_change_after_jobs                   ; F578 4C 59 E8         | → A=바꿀 번호


; 타이틀 그림 로드를 큐에 넣고 끝나면 $F2.
title_f1_load:
    lda #<job_load_title                        ; F57B A9 C9            | job_load_title의 주소: 타이틀 화면: 글꼴 타일, 배경 팔레트 세트 5, 타일…
    sta $24                                     ; F57D 85 24
    lda #>job_load_title                        ; F57F A9 E8
    sta $25                                     ; F581 85 25
    jsr job_enqueue                             ; F583 20 AA E1         | $24/$25(핸들러)와 $22/$23(인자)을 256바이트 링 $2811에 넣고 쓰기 인덱스 $45를 4…
    lda #$F2                                    ; F586 A9 F2
    jmp obj_change_after_jobs                   ; F588 4C 59 E8         | → A=바꿀 번호


; 두 스크롤 값을 프레임마다 1씩 줄여 256프레임 동안 타이틀을 밀어 넣는다. 끝나면 음악 1, 저작권 문구, 깜빡이는
; PUSH RUN BUTTON을 띄우고 $F3.
title_f2_slide_in:
    lda $2000+scroll_main_x_lo                  ; F58B AD 4F 20
    ora $2000+scroll_main_x_hi                  ; F58E 0D 50 20
    beq L_00_F5B6                               ; F591 F0 23
    lda $2000+scroll_main_x_lo                  ; F593 AD 4F 20
    sec                                         ; F596 38
    sbc #$01                                    ; F597 E9 01
    sta $2000+scroll_main_x_lo                  ; F599 8D 4F 20
    lda $2000+scroll_main_x_hi                  ; F59C AD 50 20
    sbc #$00                                    ; F59F E9 00
    sta $2000+scroll_main_x_hi                  ; F5A1 8D 50 20
    lda $2000+scroll_hud_x_lo                   ; F5A4 AD 51 20
    sec                                         ; F5A7 38
    sbc #$01                                    ; F5A8 E9 01
    sta $2000+scroll_hud_x_lo                   ; F5AA 8D 51 20
    lda $2000+scroll_hud_x_hi                   ; F5AD AD 52 20
    sbc #$00                                    ; F5B0 E9 00
    sta $2000+scroll_hud_x_hi                   ; F5B2 8D 52 20
    rts                                         ; F5B5 60

L_00_F5B6:
    lda #$01                                    ; F5B6 A9 01            | 소리 $01: 타이틀 화면 음악
    jsr sound_request                           ; F5B8 20 08 F9         | A=소리 번호를 16칸 링 $3157(인덱스 $3177, 감소)에 넣는다
    lda #$00                                    ; F5BB A9 00
    sta $2000+scroll_hud_x_lo                   ; F5BD 8D 51 20
    lda #$00                                    ; F5C0 A9 00
    sta $2000+scroll_hud_x_hi                   ; F5C2 8D 52 20
    lda #<job_script_draw                       ; F5C5 A9 CB            | job_script_draw의 주소: $22/23=스크립트
    sta $24                                     ; F5C7 85 24
    lda #>job_script_draw                       ; F5C9 A9 EF
    sta $25                                     ; F5CB 85 25
    lda #<script_05230                          ; F5CD A9 30
    sta $22                                     ; F5CF 85 22
    lda #>script_05230                          ; F5D1 A9 72
    sta $23                                     ; F5D3 85 23
    jsr job_enqueue                             ; F5D5 20 AA E1         | $24/$25(핸들러)와 $22/$23(인자)을 256바이트 링 $2811에 넣고 쓰기 인덱스 $45를 4…
    lda #<script_05245                          ; F5D8 A9 45
    sta $22                                     ; F5DA 85 22
    lda #>script_05245                          ; F5DC A9 72
    sta $23                                     ; F5DE 85 23
    lda #$10                                    ; F5E0 A9 10
    jsr spawn_blink_text                        ; F5E2 20 12 E1         | 깜빡이는 문구 객체 $62를 만든다
    lda #$02                                    ; F5E5 A9 02
    sta obj_var_29CE,x                          ; F5E7 9D CE 29         | obj_var_29CE: 대기 카운터
    lda #$60                                    ; F5EA A9 60
    sta obj_param0,x                            ; F5EC 9D 0D 2A         | obj_param0: obj_spawn의 $22
    inc obj_type,x                              ; F5EF FE 11 29         | obj_type: 객체 번호
    rts                                         ; F5F2 60


; 352프레임(96+256) 기다린 뒤 소리 $3F를 요청하고 사라진다. 이어서 흐름 객체 $08이 데모를 시작한다.
title_f3_wait_fade:
    dec obj_param0,x                            ; F5F3 DE 0D 2A         | obj_param0: 대기 카운터
    beq L_00_F5F9                               ; F5F6 F0 01            | obj_param0 감소 결과가 0이면 → L_00_F5F9
    rts                                         ; F5F8 60

L_00_F5F9:
    dec obj_var_29CE,x                          ; F5F9 DE CE 29         | obj_var_29CE: 대기 카운터
    beq L_00_F5FF                               ; F5FC F0 01            | obj_var_29CE 감소 결과가 0이면 → L_00_F5FF
    rts                                         ; F5FE 60

L_00_F5FF:
    lda #$3F                                    ; F5FF A9 3F            | 소리 $3F: 음악 페이드아웃(타이틀 음악 뒤)
    jsr sound_request                           ; F601 20 08 F9         | A=소리 번호를 16칸 링 $3157(인덱스 $3177, 감소)에 넣는다
    jmp obj_remove                              ; F604 4C 2A E8         | → 현재 객체의 번호를 0으로 한다


; 깜빡이는 문구. 간격마다 job_script_draw와 job_script_erase를 번갈아 큐에 넣는다.
; 문구가 지워져 있는 동안은 $2950 bit5(삭제 보호)를 세워 다음에 다시 그려진 뒤에만 삭제된다. obj_gravity=토글
; 횟수.
text_62_blink:
    lda obj_anim_speed                          ; F607 AD 83 2C         | obj_anim_speed: 애니 속도 마스크
    cmp obj_state,x                             ; F60A DD 01 2D         | obj_state: 다음에 동작할 프레임 번호
    beq L_00_F610                               ; F60D F0 01            | A = obj_state이면 → L_00_F610
    rts                                         ; F60F 60

L_00_F610:
    clc                                         ; F610 18
    adc obj_hit_latch,x                         ; F611 7D 40 2D         | obj_hit_latch: 동작 간격(프레임)
    sta obj_state,x                             ; F614 9D 01 2D
    inc obj_gravity,x                           ; F617 FE 7F 2D         | obj_gravity: 토글 횟수
    tay                                         ; F61A A8
    lda #$20                                    ; F61B A9 20            | obj_tree_depth 비트 끄기: bit5
    eor #$FF                                    ; F61D 49 FF
    and obj_tree_depth,x                        ; F61F 3D 50 29         | obj_tree_depth: bit0-4 트리 깊이, bit6 정지(job_e87a 대기)
    sta obj_tree_depth,x                        ; F622 9D 50 29
    tya                                         ; F625 98
    lda obj_param0,x                            ; F626 BD 0D 2A         | obj_param0: 스크립트 읽기 위치 하위($2A4C 상위)
    sta $22                                     ; F629 85 22
    lda obj_param1,x                            ; F62B BD 4C 2A         | obj_param1: 스크립트 읽기 위치 상위
    sta $23                                     ; F62E 85 23
    lda #<job_script_draw                       ; F630 A9 CB            | job_script_draw의 주소: $22/23=스크립트
    sta $24                                     ; F632 85 24
    lda #>job_script_draw                       ; F634 A9 EF
    sta $25                                     ; F636 85 25
    tay                                         ; F638 A8
    lda obj_gravity,x                           ; F639 BD 7F 2D
    bit #$01                                    ; F63C 89 01
    php                                         ; F63E 08
    tya                                         ; F63F 98
    plp                                         ; F640 28
    bne L_00_F655                               ; F641 D0 12            | 비트가 켜져 있으면 → L_00_F655
    tay                                         ; F643 A8
    lda #$20                                    ; F644 A9 20            | obj_tree_depth 비트 켜기: bit5
    ora obj_tree_depth,x                        ; F646 1D 50 29
    sta obj_tree_depth,x                        ; F649 9D 50 29
    tya                                         ; F64C 98
    lda #<job_script_erase                      ; F64D A9 B8            | job_script_erase의 주소: $22/23=스크립트
    sta $24                                     ; F64F 85 24
    lda #>job_script_erase                      ; F651 A9 EF
    sta $25                                     ; F653 85 25
L_00_F655:
    jmp job_enqueue                             ; F655 4C AA E1         | → $24/$25(핸들러)와 $22/$23(인자)을 256바이트 링 $2811에 넣고 쓰기 인덱스 $45를 4…


; 타자기 문구. 간격마다 스크립트에서 한 글자를 VDC에 직접 쓴다. $81=속성, $82=열·행(그 회차는 글자 없음), $8C=BAT
; 지우기(확인한 스크립트에는 없음), 0이면 사라진다.
; 진행 상태: obj_param0/1=읽기 위치, obj_gravity/obj_timer=BAT 주소, $2DFD=속성.
text_63_typewriter:
    lda obj_anim_speed                          ; F658 AD 83 2C         | obj_anim_speed: 애니 속도 마스크
    cmp obj_state,x                             ; F65B DD 01 2D         | obj_state: 다음에 동작할 프레임 번호
    beq L_00_F661                               ; F65E F0 01            | A = obj_state이면 → L_00_F661
    rts                                         ; F660 60

L_00_F661:
    clc                                         ; F661 18
    adc obj_hit_latch,x                         ; F662 7D 40 2D         | obj_hit_latch: 동작 간격(프레임)
    sta obj_state,x                             ; F665 9D 01 2D
    lda obj_param0,x                            ; F668 BD 0D 2A         | obj_param0: 스크립트 읽기 위치 하위($2A4C 상위)
    sta $24                                     ; F66B 85 24
    lda obj_param1,x                            ; F66D BD 4C 2A         | obj_param1: 스크립트 읽기 위치 상위
    sta $25                                     ; F670 85 25
    lda obj_gravity,x                           ; F672 BD 7F 2D         | obj_gravity: BAT 주소 하위
    sta $26                                     ; F675 85 26
    lda obj_timer,x                             ; F677 BD BE 2D         | obj_timer: BAT 주소 상위
    sta $27                                     ; F67A 85 27
    lda obj_anim_ptr_lo,x                       ; F67C BD FD 2D         | obj_anim_ptr_lo: 글자 속성
    sta $22                                     ; F67F 85 22
L_00_F681:
    lda ($24)                                   ; F681 B2 24
    bne L_00_F688                               ; F683 D0 03            | $24 ≠ 0이면 → L_00_F688
    jmp obj_remove                              ; F685 4C 2A E8         | → 현재 객체의 번호를 0으로 한다

L_00_F688:
    pha                                         ; F688 48
    lda $24                                     ; F689 A5 24
    clc                                         ; F68B 18
    adc #$01                                    ; F68C 69 01
    sta $24                                     ; F68E 85 24
    cla                                         ; F690 62
    adc $25                                     ; F691 65 25
    sta $25                                     ; F693 85 25
    pla                                         ; F695 68
    cmp #$81                                    ; F696 C9 81
    beq L_00_F6EA                               ; F698 F0 50            | A = $81이면 → L_00_F6EA
    cmp #$82                                    ; F69A C9 82
    beq L_00_F6FF                               ; F69C F0 61            | A = $82이면 → L_00_F6FF
    cmp #$8C                                    ; F69E C9 8C
    bne L_00_F6A5                               ; F6A0 D0 03            | A ≠ $8C이면 → L_00_F6A5
    jmp L_00_F748                               ; F6A2 4C 48 F7 [ghidra]

L_00_F6A5:
    clc                                         ; F6A5 18
    adc #$70                                    ; F6A6 69 70
    tay                                         ; F6A8 A8
    lda #$00                                    ; F6A9 A9 00
    sta irq_vdc_ar                              ; F6AB 85 02            | irq_vdc_ar: VBlank 논리가 고른 VDC 레지스터 번호 사본
    sta a:VDC_AR                                ; F6AD 8D 00 00         | VDC_AR: 쓰기=레지스터 선택, 읽기=상태
    lda $26                                     ; F6B0 A5 26
    sta a:VDC_DL                                ; F6B2 8D 02 00         | VDC_DL: VDC 데이터 하위
    lda $27                                     ; F6B5 A5 27
    sta a:VDC_DH                                ; F6B7 8D 03 00         | VDC_DH: VDC 데이터 상위
    lda #$02                                    ; F6BA A9 02
    sta irq_vdc_ar                              ; F6BC 85 02
    sta a:VDC_AR                                ; F6BE 8D 00 00
    lda $22                                     ; F6C1 A5 22
    sty a:VDC_DL                                ; F6C3 8C 02 00
    sta a:VDC_DH                                ; F6C6 8D 03 00
    lda $26                                     ; F6C9 A5 26
    clc                                         ; F6CB 18
    adc #$01                                    ; F6CC 69 01
    sta $26                                     ; F6CE 85 26
    cla                                         ; F6D0 62
    adc $27                                     ; F6D1 65 27
    sta $27                                     ; F6D3 85 27
    lda $24                                     ; F6D5 A5 24
    sta obj_param0,x                            ; F6D7 9D 0D 2A
    lda $25                                     ; F6DA A5 25
    sta obj_param1,x                            ; F6DC 9D 4C 2A
    lda $26                                     ; F6DF A5 26
    sta obj_gravity,x                           ; F6E1 9D 7F 2D
    lda $27                                     ; F6E4 A5 27
    sta obj_timer,x                             ; F6E6 9D BE 2D
    rts                                         ; F6E9 60

L_00_F6EA:
    lda ($24)                                   ; F6EA B2 24
    sta $22                                     ; F6EC 85 22
    sta obj_anim_ptr_lo,x                       ; F6EE 9D FD 2D
    lda $24                                     ; F6F1 A5 24
    clc                                         ; F6F3 18
    adc #$01                                    ; F6F4 69 01
    sta $24                                     ; F6F6 85 24
    cla                                         ; F6F8 62
    adc $25                                     ; F6F9 65 25
    sta $25                                     ; F6FB 85 25
    bra L_00_F681                               ; F6FD 80 82

L_00_F6FF:
    lda ($24)                                   ; F6FF B2 24
    sta $26                                     ; F701 85 26
    lda $24                                     ; F703 A5 24
    clc                                         ; F705 18
    adc #$01                                    ; F706 69 01
    sta $24                                     ; F708 85 24
    cla                                         ; F70A 62
    adc $25                                     ; F70B 65 25
    sta $25                                     ; F70D 85 25
    lda ($24)                                   ; F70F B2 24
    sta $27                                     ; F711 85 27
    lda $24                                     ; F713 A5 24
    clc                                         ; F715 18
    adc #$01                                    ; F716 69 01
    sta $24                                     ; F718 85 24
    cla                                         ; F71A 62
    adc $25                                     ; F71B 65 25
    sta $25                                     ; F71D 85 25
    lda $24                                     ; F71F A5 24
    sta obj_param0,x                            ; F721 9D 0D 2A
    lda $25                                     ; F724 A5 25
    sta obj_param1,x                            ; F726 9D 4C 2A
    lda $26                                     ; F729 A5 26
    pha                                         ; F72B 48
    lsr $27                                     ; F72C 46 27
    ror $26                                     ; F72E 66 26
    lsr $27                                     ; F730 46 27
    ror $26                                     ; F732 66 26
    lda $26                                     ; F734 A5 26
    and #$C0                                    ; F736 29 C0
    sta $26                                     ; F738 85 26
    pla                                         ; F73A 68
    ora $26                                     ; F73B 05 26
    sta $26                                     ; F73D 85 26
    sta obj_gravity,x                           ; F73F 9D 7F 2D
    lda $27                                     ; F742 A5 27
    sta obj_timer,x                             ; F744 9D BE 2D
    rts                                         ; F747 60

L_00_F748:
    lda $24                                     ; F748 A5 24 [ghidra]
    sta obj_param0,x                            ; F74A 9D 0D 2A [ghidra]
    lda $25                                     ; F74D A5 25 [ghidra]
    sta obj_param1,x                            ; F74F 9D 4C 2A [ghidra]
    lda #<job_vram_clear                        ; F752 A9 8D [ghidra]   | job_vram_clear의 주소: vram_clear로 BAT를 지운다
    sta $24                                     ; F754 85 24 [ghidra]
    lda #>job_vram_clear                        ; F756 A9 E8 [ghidra]
    sta $25                                     ; F758 85 25 [ghidra]
    lda #$C0                                    ; F75A A9 C0 [ghidra]
    sta $22                                     ; F75C 85 22 [ghidra]
    jmp job_enqueue                             ; F75E 4C AA E1 [ghidra] | → $24/$25(핸들러)와 $22/$23(인자)을 256바이트 링 $2811에 넣고 쓰기 인덱스 $45를 4…


; 배경 팔레트 페이드아웃 시작. 간격 5프레임, 단계 9회를 정하고 $D1로 간다.
fade_d0_init:
    lda #$D1                                    ; F761 A9 D1            | 객체 번호 변경: $D1 = fade_d1_step
    sta obj_type,x                              ; F763 9D 11 29         | obj_type: 객체 번호
    lda #$05                                    ; F766 A9 05
    sta obj_var_29CE,x                          ; F768 9D CE 29         | obj_var_29CE: 대기 카운터
    lda #$09                                    ; F76B A9 09
    sta obj_param0,x                            ; F76D 9D 0D 2A         | obj_param0: obj_spawn의 $22
    rts                                         ; F770 60


; 5프레임마다 palette_bg_buf 256색의 R·G·B를 1씩 줄여 다시 전송한다. 9회(45프레임) 뒤 사라진다.
fade_d1_step:
    dec obj_var_29CE,x                          ; F771 DE CE 29         | obj_var_29CE: 대기 카운터
    beq L_00_F777                               ; F774 F0 01            | obj_var_29CE 감소 결과가 0이면 → L_00_F777
    rts                                         ; F776 60

L_00_F777:
    lda #$05                                    ; F777 A9 05
    sta obj_var_29CE,x                          ; F779 9D CE 29
    lda #$DA                                    ; F77C A9 DA
    sta $26                                     ; F77E 85 26
    lda #$22                                    ; F780 A9 22
    sta $27                                     ; F782 85 27
    stz $24                                     ; F784 64 24
L_00_F786:
    jsr color_fade_step                         ; F786 20 A7 F7         | ($26)의 9비트 색(GGGRRRBBB) 하나에서 0이 아닌 성분을 각각 1 줄인다
    lda $26                                     ; F789 A5 26
    clc                                         ; F78B 18
    adc #$02                                    ; F78C 69 02
    sta $26                                     ; F78E 85 26
    cla                                         ; F790 62
    adc $27                                     ; F791 65 27
    sta $27                                     ; F793 85 27
    dec $24                                     ; F795 C6 24
    bne L_00_F786                               ; F797 D0 ED            | $24 감소 결과가 아직 0이 아니면 → L_00_F786
    lda #$FF                                    ; F799 A9 FF
    sta palette_bg_pending                      ; F79B 8D D8 22         | palette_bg_pending: 0이 아니면 배경 팔레트 전송 대기
    dec obj_param0,x                            ; F79E DE 0D 2A         | obj_param0: 남은 페이드 단계
    beq L_00_F7A4                               ; F7A1 F0 01            | obj_param0 감소 결과가 0이면 → L_00_F7A4
    rts                                         ; F7A3 60

L_00_F7A4:
    jmp obj_remove                              ; F7A4 4C 2A E8         | → 현재 객체의 번호를 0으로 한다


; ($26)의 9비트 색(GGGRRRBBB) 하나에서 0이 아닌 성분을 각각 1 줄인다.
color_fade_step:
    lda ($26)                                   ; F7A7 B2 26
    and #$F8                                    ; F7A9 29 F8
    sta $22                                     ; F7AB 85 22
    lda ($26)                                   ; F7AD B2 26
    and #$07                                    ; F7AF 29 07
    beq L_00_F7B4                               ; F7B1 F0 01            | $07 비트가 모두 0이면 → L_00_F7B4
    dec a                                       ; F7B3 3A
L_00_F7B4:
    ora $22                                     ; F7B4 05 22
    sta ($26)                                   ; F7B6 92 26
    lda ($26)                                   ; F7B8 B2 26
    and #$C7                                    ; F7BA 29 C7
    sta $22                                     ; F7BC 85 22
    lda ($26)                                   ; F7BE B2 26
    ror a                                       ; F7C0 6A
    ror a                                       ; F7C1 6A
    ror a                                       ; F7C2 6A
    and #$07                                    ; F7C3 29 07
    beq L_00_F7C8                               ; F7C5 F0 01            | $07 비트가 모두 0이면 → L_00_F7C8
    dec a                                       ; F7C7 3A
L_00_F7C8:
    rol a                                       ; F7C8 2A
    rol a                                       ; F7C9 2A
    rol a                                       ; F7CA 2A
    and #$38                                    ; F7CB 29 38
    ora $22                                     ; F7CD 05 22
    sta ($26)                                   ; F7CF 92 26
    ldy #$01                                    ; F7D1 A0 01
    lda ($26)                                   ; F7D3 B2 26
    and #$3F                                    ; F7D5 29 3F
    sta $22                                     ; F7D7 85 22
    lda ($26)                                   ; F7D9 B2 26
    rol a                                       ; F7DB 2A
    rol a                                       ; F7DC 2A
    rol a                                       ; F7DD 2A
    and #$03                                    ; F7DE 29 03
    sta $23                                     ; F7E0 85 23
    lda ($26),y                                 ; F7E2 B1 26
    and #$01                                    ; F7E4 29 01
    asl a                                       ; F7E6 0A
    asl a                                       ; F7E7 0A
    ora $23                                     ; F7E8 05 23
    sta $23                                     ; F7EA 85 23
    beq L_00_F7F0                               ; F7EC F0 02
    dec $23                                     ; F7EE C6 23
L_00_F7F0:
    lda $23                                     ; F7F0 A5 23
    lsr a                                       ; F7F2 4A
    lsr a                                       ; F7F3 4A
    sta ($26),y                                 ; F7F4 91 26
    lda $23                                     ; F7F6 A5 23
    ror a                                       ; F7F8 6A
    ror a                                       ; F7F9 6A
    ror a                                       ; F7FA 6A
    and #$C0                                    ; F7FB 29 C0
    ora $22                                     ; F7FD 05 22
    sta ($26)                                   ; F7FF 92 26
    rts                                         ; F801 60


; 멀티탭 5포트를 읽어 $5D+n=누르고 있는 버튼, $62+n=이전 값, $67+n=새로 눌린 버튼을 만든다.
; $6C로 허용한 포트(리셋 때 1P만)에서 SELECT만 새로 눌리고 누른 값이 정확히 SELECT+RUN($0C)이면 isr_reset으로
; 간다.
joypad_read:
    cly                                         ; F802 C2
    lda #$01                                    ; F803 A9 01
    sta JOYPAD_PORT                             ; F805 8D 00 10         | JOYPAD_PORT: 패드 입출력 포트
    lda #$03                                    ; F808 A9 03
    sta JOYPAD_PORT                             ; F80A 8D 00 10
L_00_F80D:
    lda #$01                                    ; F80D A9 01
    sta JOYPAD_PORT                             ; F80F 8D 00 10
    pha                                         ; F812 48
    pla                                         ; F813 68
    nop                                         ; F814 EA
    lda $2000+pad_held,y                        ; F815 B9 5D 20
    sta $2000+pad_prev,y                        ; F818 99 62 20
    lda JOYPAD_PORT                             ; F81B AD 00 10
    asl a                                       ; F81E 0A
    asl a                                       ; F81F 0A
    asl a                                       ; F820 0A
    asl a                                       ; F821 0A
    sta $2000+pad_held,y                        ; F822 99 5D 20
    stz JOYPAD_PORT                             ; F825 9C 00 10
    pha                                         ; F828 48
    pla                                         ; F829 68
    nop                                         ; F82A EA
    lda JOYPAD_PORT                             ; F82B AD 00 10
    and #$0F                                    ; F82E 29 0F
    ora $2000+pad_held,y                        ; F830 19 5D 20
    eor #$FF                                    ; F833 49 FF
    sta $2000+pad_held,y                        ; F835 99 5D 20
    eor $2000+pad_prev,y                        ; F838 59 62 20
    and $2000+pad_held,y                        ; F83B 39 5D 20
    sta $2000+pad_pressed,y                     ; F83E 99 67 20
    iny                                         ; F841 C8
    cpy #$05                                    ; F842 C0 05
    bcc L_00_F80D                               ; F844 90 C7            | Y < $05이면 → L_00_F80D
    cly                                         ; F846 C2
L_00_F847:
    lda soft_reset_port_mask                    ; F847 A5 6C            | soft_reset_port_mask: SELECT+RUN 리셋을 받는 포트 비트맵
    and pad_port_mask,y                         ; F849 39 65 F8
    beq L_00_F85F                               ; F84C F0 11
    lda $2000+pad_pressed,y                     ; F84E B9 67 20
    cmp #$04                                    ; F851 C9 04
    bne L_00_F85F                               ; F853 D0 0A            | A ≠ $04이면 → L_00_F85F
    lda $2000+pad_held,y                        ; F855 B9 5D 20 [ghidra]
    cmp #$0C                                    ; F858 C9 0C [ghidra]
    bne L_00_F85F                               ; F85A D0 03 [ghidra]   | A ≠ $0C이면 → L_00_F85F
    jmp isr_reset                               ; F85C 4C 21 E5 [ghidra] | → 리셋 진입점(SELECT+RUN 소프트 리셋도 여기로 온다)

L_00_F85F:
    iny                                         ; F85F C8
    cpy #$05                                    ; F860 C0 05
    bcc L_00_F847                               ; F862 90 E3            | Y < $05이면 → L_00_F847
    rts                                         ; F864 60

; 포트 0–4의 비트 마스크 1,2,4,8,$10. $6C와 비교한다.
pad_port_mask:
    .byte $01,$02,$04,$08,$10               ; 비트 마스크 1 << n

; vdc_init_table의 레지스터 12개를 쓰고 VRAM $8000워드를 0으로 채운다.
vdc_init:
    cly                                         ; F86A C2
L_00_F86B:
    lda vdc_init_table,y                        ; F86B B9 A8 F8
    iny                                         ; F86E C8
    sta a:VDC_AR                                ; F86F 8D 00 00         | VDC_AR: 쓰기=레지스터 선택, 읽기=상태
    lda vdc_init_table,y                        ; F872 B9 A8 F8
    iny                                         ; F875 C8
    sta a:VDC_DL                                ; F876 8D 02 00         | VDC_DL: VDC 데이터 하위
    lda vdc_init_table,y                        ; F879 B9 A8 F8
    iny                                         ; F87C C8
    sta a:VDC_DH                                ; F87D 8D 03 00         | VDC_DH: VDC 데이터 상위
    cpy #$24                                    ; F880 C0 24
    bne L_00_F86B                               ; F882 D0 E7            | Y ≠ $24이면 → L_00_F86B
    lda #$00                                    ; F884 A9 00
    sta main_vdc_ar                             ; F886 85 01            | main_vdc_ar: 메인 루프(작업)가 고른 VDC 레지스터 번호 사본
    sta a:VDC_AR                                ; F888 8D 00 00
    stz a:VDC_DL                                ; F88B 9C 02 00
    stz a:VDC_DH                                ; F88E 9C 03 00
    lda #$02                                    ; F891 A9 02
    sta main_vdc_ar                             ; F893 85 01
    sta a:VDC_AR                                ; F895 8D 00 00
    ldx #$80                                    ; F898 A2 80
L_00_F89A:
    cly                                         ; F89A C2
L_00_F89B:
    stz a:VDC_DL                                ; F89B 9C 02 00
    stz a:VDC_DH                                ; F89E 9C 03 00
    dey                                         ; F8A1 88
    bne L_00_F89B                               ; F8A2 D0 F7            | Y 감소 결과가 아직 0이 아니면 → L_00_F89B
    dex                                         ; F8A4 CA
    bne L_00_F89A                               ; F8A5 D0 F3            | X 감소 결과가 아직 0이 아니면 → L_00_F89A
    rts                                         ; F8A7 60

; VDC (레지스터, 하위, 상위) 12개: CR=0, RCR=$70, BXR=0, BYR=0, MWR=$10(BAT 64x32), HSR=$0202, HDR=$031F,
; VPR=$0F02, VDW=$00EF, VCR=$0003, DCR=$10(SATB 자동 전송), DVSSR=$7F00.
vdc_init_table:
    .byte $05,$00,$00                       ; VDC R05 CR
    .byte $06,$70,$00                       ; VDC R06 RCR
    .byte $07,$00,$00                       ; VDC R07 BXR
    .byte $08,$00,$00                       ; VDC R08 BYR
    .byte $09,$10,$00                       ; VDC R09 MWR
    .byte $0A,$02,$02                       ; VDC R10 HSR
    .byte $0B,$1F,$03                       ; VDC R11 HDR
    .byte $0C,$02,$0F                       ; VDC R12 VPR
    .byte $0D,$EF,$00                       ; VDC R13 VDW
    .byte $0E,$03,$00                       ; VDC R14 VCR
    .byte $0F,$10,$00                       ; VDC R15 DCR
    .byte $13,$00,$7F                       ; VDC R19 DVSSR

; VCE 색 512개를 모두 0(검정)으로 한다.
vce_clear:
    stz VCE_CTA_LO                              ; F8CC 9C 02 04         | VCE_CTA_LO: 색 번호 하위
    stz VCE_CTA_HI                              ; F8CF 9C 03 04         | VCE_CTA_HI: 색 번호 상위
    lda #$02                                    ; F8D2 A9 02
    clx                                         ; F8D4 82
L_00_F8D5:
    stz VCE_CTW_LO                              ; F8D5 9C 04 04         | VCE_CTW_LO: 색 값 하위
    stz VCE_CTW_HI                              ; F8D8 9C 05 04         | VCE_CTW_HI: 색 값 상위
    dex                                         ; F8DB CA
    bne L_00_F8D5                               ; F8DC D0 F7            | X 감소 결과가 아직 0이 아니면 → L_00_F8D5
    dec a                                       ; F8DE 3A
    bne L_00_F8D5                               ; F8DF D0 F4            | A 감소 결과가 아직 0이 아니면 → L_00_F8D5
    rts                                         ; F8E1 60


; BAT 2048칸을 빈 타일 $0080으로 채운다. 이름과 달리 타일·스프라이트 패턴은 건드리지 않는다.
vram_clear:
    lda #$00                                    ; F8E2 A9 00
    sta main_vdc_ar                             ; F8E4 85 01            | main_vdc_ar: 메인 루프(작업)가 고른 VDC 레지스터 번호 사본
    sta a:VDC_AR                                ; F8E6 8D 00 00         | VDC_AR: 쓰기=레지스터 선택, 읽기=상태
    stz a:VDC_DL                                ; F8E9 9C 02 00         | VDC_DL: VDC 데이터 하위
    stz a:VDC_DH                                ; F8EC 9C 03 00         | VDC_DH: VDC 데이터 상위
    lda #$02                                    ; F8EF A9 02
    sta main_vdc_ar                             ; F8F1 85 01
    sta a:VDC_AR                                ; F8F3 8D 00 00
    clx                                         ; F8F6 82
    ldy #$08                                    ; F8F7 A0 08
    lda #$80                                    ; F8F9 A9 80
L_00_F8FB:
    sta a:VDC_DL                                ; F8FB 8D 02 00
    stz a:VDC_DH                                ; F8FE 9C 03 00
    dex                                         ; F901 CA
    bne L_00_F8FB                               ; F902 D0 F7            | X 감소 결과가 아직 0이 아니면 → L_00_F8FB
    dey                                         ; F904 88
    bne L_00_F8FB                               ; F905 D0 F4            | Y 감소 결과가 아직 0이 아니면 → L_00_F8FB
    rts                                         ; F907 60


; A=소리 번호를 16칸 링 $3157(인덱스 $3177, 감소)에 넣는다. $FF(정지)는 그대로, 그 외 bit7이 서 있으면 데모 중에는
; 무시하고 게임 중에는 bit7을 지워 넣는다.
sound_request:
    cmp #$FF                                    ; F908 C9 FF
    beq L_00_F91A                               ; F90A F0 0E            | A = $FF이면 → L_00_F91A
    bit #$80                                    ; F90C 89 80
    beq L_00_F91A                               ; F90E F0 0A            | 비트가 꺼져 있으면 → L_00_F91A
    tay                                         ; F910 A8
    lda game_active                             ; F911 AD 08 27         | game_active: 0이면 데모
    bne L_00_F917                               ; F914 D0 01            | game_active ≠ 0이면 → L_00_F917
    rts                                         ; F916 60

L_00_F917:
    tya                                         ; F917 98
    and #$7F                                    ; F918 29 7F
L_00_F91A:
    ldy snd_request_write_idx                   ; F91A AC 77 31         | snd_request_write_idx: 요청 링 쓰기 인덱스(sound_request가 갱신)
    sta snd_request_ring,y                      ; F91D 99 57 31         | snd_request_ring: 소리 요청 링 16바이트($3157–$3166)
    dec snd_request_write_idx                   ; F920 CE 77 31
    bpl L_00_F92A                               ; F923 10 05
    lda #$0F                                    ; F925 A9 0F
    sta snd_request_write_idx                   ; F927 8D 77 31
L_00_F92A:
    rts                                         ; F92A 60


; 졸개 출현 금지 구역 초기화. set_patrol_range로 왼쪽 끝(배치 x)과 오른쪽 끝(배치 x + obj_param*$200)을 만들고
; 상태 0, $8D로 바뀐다. 화면에 그리는 것이 없다.
no_spawn_zone_8c_init:
    jsr set_patrol_range                        ; F92B 20 A4 6A         | 왼쪽 경계 obj_hp/$2F38=현재 x, 오른쪽 경계 $2F77/$2FB6=x+$2ACA×$200(배치 인자×32px)
    inc obj_type,x                              ; F92E FE 11 29         | obj_type: 객체 번호
    pha                                         ; F931 48
    lda #$00                                    ; F932 A9 00            | 상태 전환: 0 = spawnfree_s00_wait_enter
    sta obj_state,x                             ; F934 9D 01 2D         | obj_state: 상태 번호
    pla                                         ; F937 68
    rts                                         ; F938 60


; 졸개 출현 금지 구역. 플레이어가 구역 안에 있는 동안 $27DB bit1을 세워 출현기 $69가 졸개·무장 적을 만들지 않게
; 한다. 두 상태는 no_spawn_zone_state_table.
no_spawn_zone_8d:
    lda #<no_spawn_zone_state_table             ; F939 A9 44            | no_spawn_zone_state_table의 주소: $8D의 상태표(2개): 0=밖에서 대기, 1=구역 안
    sta $26                                     ; F93B 85 26
    lda #>no_spawn_zone_state_table             ; F93D A9 F9
    sta $27                                     ; F93F 85 27
    jmp object_state_dispatch                   ; F941 4C 86 63         | → 상태 디스패처


; $8D의 상태표(2개): 0=밖에서 대기, 1=구역 안.
no_spawn_zone_state_table:
    .word spawnfree_s00_wait_enter              ; [  0] $F948
    .word spawnfree_s01_inside                  ; [  1] $F96D

; player_x가 왼쪽 끝 이상이 되면 상태 1로 가고 $27DB bit1을 세운다(game_events bit7이면 세우지 않음).
spawnfree_s00_wait_enter:
    lda player_x_lo                             ; F948 AD B9 27         | player_x_lo: 플레이어 월드 x, 1/16px 단위
    sta $26                                     ; F94B 85 26
    lda player_x_hi                             ; F94D AD BA 27         | player_x_hi: 플레이어 월드 x, 1/16px 단위 (상위 바이트)
    sta $27                                     ; F950 85 27
    lda obj_hp,x                                ; F952 BD F9 2E         | obj_hp: 적의 체력
    sta $24                                     ; F955 85 24
    lda obj_var_2F38,x                          ; F957 BD 38 2F         | obj_var_2F38: 객체마다 용도가 다르다
    sta $25                                     ; F95A 85 25
    jsr cmp_26_with_24                          ; F95C 20 39 63         | $26/$27과 $24/$25의 16비트 비교
    bcs L_00_F962                               ; F95F B0 01            | $26/27 >= $24/25이면 → L_00_F962
    rts                                         ; F961 60

L_00_F962:
    pha                                         ; F962 48
    lda #$01                                    ; F963 A9 01            | 상태 전환: 1번
    sta obj_state,x                             ; F965 9D 01 2D         | obj_state: 상태 번호
    pla                                         ; F968 68
    jsr zone_spawn_block_set                    ; F969 20 0A 6B         | 면 클리어 진행 중(game_events bit7)이 아니면 $27DB bit1을 세운다
    rts                                         ; F96C 60


; 오른쪽 끝 이상이면 bit1을 지우고 사라진다. 왼쪽 끝보다 앞으로 돌아가면 bit1을 지우고 상태 0. 그 사이면 매 프레임
; bit1을 다시 세운다.
spawnfree_s01_inside:
    lda player_x_lo                             ; F96D AD B9 27         | player_x_lo: 플레이어 월드 x, 1/16px 단위
    sta $26                                     ; F970 85 26
    lda player_x_hi                             ; F972 AD BA 27         | player_x_hi: 플레이어 월드 x, 1/16px 단위 (상위 바이트)
    sta $27                                     ; F975 85 27
    lda obj_var_2F77,x                          ; F977 BD 77 2F         | obj_var_2F77: 객체마다 용도가 다르다
    sta $24                                     ; F97A 85 24
    lda obj_var_2FB6,x                          ; F97C BD B6 2F         | obj_var_2FB6: 객체마다 용도가 다르다
    sta $25                                     ; F97F 85 25
    jsr cmp_26_with_24                          ; F981 20 39 63         | $26/$27과 $24/$25의 16비트 비교
    bcs L_00_F9A4                               ; F984 B0 1E            | $26/27 >= $24/25이면 → L_00_F9A4
    lda obj_hp,x                                ; F986 BD F9 2E         | obj_hp: 적의 체력
    sta $24                                     ; F989 85 24
    lda obj_var_2F38,x                          ; F98B BD 38 2F         | obj_var_2F38: 객체마다 용도가 다르다
    sta $25                                     ; F98E 85 25
    jsr cmp_26_with_24                          ; F990 20 39 63         | $26/$27과 $24/$25의 16비트 비교
    bcc L_00_F999                               ; F993 90 04            | $26/27 < $24/25이면 → L_00_F999
    jsr zone_spawn_block_set                    ; F995 20 0A 6B         | 면 클리어 진행 중(game_events bit7)이 아니면 $27DB bit1을 세운다
    rts                                         ; F998 60

L_00_F999:
    pha                                         ; F999 48
    lda #$00                                    ; F99A A9 00            | 상태 전환: 0번
    sta obj_state,x                             ; F99C 9D 01 2D         | obj_state: 상태 번호
    pla                                         ; F99F 68
    jsr zone_spawn_block_clear                  ; F9A0 20 1B 6B         | game_events bit7이 아니면 $27DB bit1을 지운다
    rts                                         ; F9A3 60

L_00_F9A4:
    stz obj_type,x                              ; F9A4 9E 11 29         | obj_type: 객체 번호
    jsr zone_spawn_block_clear                  ; F9A7 20 1B 6B         | game_events bit7이 아니면 $27DB bit1을 지운다
    rts                                         ; F9AA 60


; 제한 시간 시작. game_timer=$99, 간격 120프레임, $A7로 간다. 플레이어 등장($32)과 부활($34) 때 생긴다.
timer_a6_init:
    lda #$99                                    ; F9AB A9 99
    sta game_timer                              ; F9AD 8D 0F 27         | game_timer: 남은 시간 BCD
    inc obj_type,x                              ; F9B0 FE 11 29         | obj_type: 객체 번호
L_00_F9B3:
    lda #$78                                    ; F9B3 A9 78            | 상태 전환: 120번
    sta obj_state,x                             ; F9B5 9D 01 2D         | obj_state: 상태 번호
    rts                                         ; F9B8 60


; 제한 시간. 120프레임마다 BCD로 1 줄이고 다시 표시한다. 줄인 값이 10보다 작으면 매번 효과음 $14, 0이 되면
; game_events bit4(시간 초과).
; game_events bit0,1,2,3,5 중 하나라도 서면 사라진다. $26F3 bit6이 서 있으면 시간 초과를 무시하지만 $26F3은 리셋
; 때 0으로만 쓰인다.
timer_a7_count:
    lda game_events                             ; F9B9 AD CA 27         | game_events: bit0 플레이어 처리 끝, bit1 5면 마돈나 도착, bit2 목표 진행 신호, bit3 목표…
    and #$2F                                    ; F9BC 29 2F            | game_events 검사: bit0(플레이어 처리 끝), bit1(마돈나 도착), bit2(목표 진행 신호), bit3(목표 도달), bit5(체력 0)
    bne L_00_F9FD                               ; F9BE D0 3D            | $2F 비트 중 하나라도 1이면 → L_00_F9FD
    dec obj_state,x                             ; F9C0 DE 01 2D         | obj_state: 남은 120프레임 카운터
    beq L_00_F9C6                               ; F9C3 F0 01            | obj_state 감소 결과가 0이면 → L_00_F9C6
    rts                                         ; F9C5 60

L_00_F9C6:
    sed                                         ; F9C6 F8
    lda game_timer                              ; F9C7 AD 0F 27         | game_timer: 남은 시간 BCD
    sec                                         ; F9CA 38
    sbc #$01                                    ; F9CB E9 01
    sta game_timer                              ; F9CD 8D 0F 27
    cld                                         ; F9D0 D8
    cmp #$10                                    ; F9D1 C9 10
    bcs L_00_F9DC                               ; F9D3 B0 07            | A >= $10이면 → L_00_F9DC
    pha                                         ; F9D5 48 [ghidra]
    lda #$14                                    ; F9D6 A9 14 [ghidra]   | 소리 $14: 남은 시간이 10 미만일 때 1초마다의 경고
    jsr sound_request                           ; F9D8 20 08 F9 [ghidra] | A=소리 번호를 16칸 링 $3157(인덱스 $3177, 감소)에 넣는다
    pla                                         ; F9DB 68 [ghidra]
L_00_F9DC:
    sta $23                                     ; F9DC 85 23
    lda #<job_draw_timer                        ; F9DE A9 23            | job_draw_timer의 주소: script_0522B로 남은 시간 2자리를 (열 $17, 행 5)에 쓴다
    sta $24                                     ; F9E0 85 24
    lda #>job_draw_timer                        ; F9E2 A9 EA
    sta $25                                     ; F9E4 85 25
    jsr job_enqueue                             ; F9E6 20 AA E1         | $24/$25(핸들러)와 $22/$23(인자)을 256바이트 링 $2811에 넣고 쓰기 인덱스 $45를 4…
    lda game_timer                              ; F9E9 AD 0F 27
    bne L_00_F9B3                               ; F9EC D0 C5            | game_timer ≠ 0이면 → L_00_F9B3
    lda config_flags                            ; F9EE AD F3 26 [ghidra] | config_flags: bit6이면 시간 초과를 무시하는 설정값
    and #$40                                    ; F9F1 29 40 [ghidra]
    bne L_00_F9FD                               ; F9F3 D0 08 [ghidra]   | 비트가 켜져 있으면 → L_00_F9FD
    lda game_events                             ; F9F5 AD CA 27 [ghidra]
    ora #$10                                    ; F9F8 09 10 [ghidra]   | game_events 비트 켜기: bit4(시간 0)
    sta game_events                             ; F9FA 8D CA 27 [ghidra]
L_00_F9FD:
    stz obj_type,x                              ; F9FD 9E 11 29         | obj_type: 객체 번호
    rts                                         ; FA00 60


; 보스 체력 재생의 간격 재장전. obj_hp=obj_param0(간격)으로 하고 다음 프레임부터 $AF.
boss_regen_ae_reload:
    lda obj_param0,x                            ; FA01 BD 0D 2A         | obj_param0: 재생 간격
    sta obj_hp,x                                ; FA04 9D F9 2E         | obj_hp: 적의 체력
    inc obj_type,x                              ; FA07 FE 11 29         | obj_type: 객체 번호
    rts                                         ; FA0A 60


; 간격이 끝나면 보스 체력에 obj_param1을 더해(최대 $70) 게이지를 다시 그리고 $AE로 돌아간다. 실제 주기는
; 간격+1프레임. 보스 체력이 0이면 사라진다.
boss_regen_af_wait:
    dec obj_hp,x                                ; FA0B DE F9 2E         | obj_hp: 재생까지 남은 프레임
    beq L_00_FA11                               ; FA0E F0 01            | obj_hp 감소 결과가 0이면 → L_00_FA11
    rts                                         ; FA10 60

L_00_FA11:
    dec obj_type,x                              ; FA11 DE 11 29         | obj_type: 객체 번호
    lda boss_hp                                 ; FA14 AD DC 27         | boss_hp: 보스 체력
    beq L_00_FA33                               ; FA17 F0 1A            | boss_hp = 0이면 → L_00_FA33
    clc                                         ; FA19 18
    adc obj_param1,x                            ; FA1A 7D 4C 2A         | obj_param1: 한 번에 회복하는 양
    cmp #$71                                    ; FA1D C9 71
    bcc L_00_FA23                               ; FA1F 90 02            | A < $71이면 → L_00_FA23
    lda #$70                                    ; FA21 A9 70
L_00_FA23:
    sta boss_hp                                 ; FA23 8D DC 27
    sta $23                                     ; FA26 85 23
    lda #<job_draw_boss_gauge                   ; FA28 A9 BA            | job_draw_boss_gauge의 주소: $23=보스 체력(0–112)
    sta $24                                     ; FA2A 85 24
    lda #>job_draw_boss_gauge                   ; FA2C A9 EA
    sta $25                                     ; FA2E 85 25
    jmp job_enqueue                             ; FA30 4C AA E1         | → $24/$25(핸들러)와 $22/$23(인자)을 256바이트 링 $2811에 넣고 쓰기 인덱스 $45를 4…

L_00_FA33:
    stz obj_type,x                              ; FA33 9E 11 29
    rts                                         ; FA36 60


; 면 클리어 정산 시작. $2950 bit5(삭제 보호)를 세우고 $A5로 바뀌며 bonus_next_hp_chunk로 이어진다.
bonus_a4_init:
    tay                                         ; FA37 A8
    lda #$20                                    ; FA38 A9 20            | obj_tree_depth 비트 켜기: bit5
    ora obj_tree_depth,x                        ; FA3A 1D 50 29         | obj_tree_depth: bit0-4 트리 깊이, bit6 정지(job_e87a 대기)
    sta obj_tree_depth,x                        ; FA3D 9D 50 29
    tya                                         ; FA40 98
    inc obj_type,x                              ; FA41 FE 11 29         | obj_type: 객체 번호
    jmp bonus_next_hp_chunk                     ; FA44 4C 72 FA         | → 체력이 남아 있으면 min(체력,8)을 묶음 길이로 하고 점수 BCD 8(표시 80점)과 효과음…


; 면 클리어 정산. 남은 체력과 시간을 0까지 줄이며 점수를 더한다. 상태표 bonus_state_table.
bonus_a5_count:
    lda #<bonus_state_table                     ; FA47 A9 52            | bonus_state_table의 주소: $A5의 상태표(3개): 0=체력, 1=시간, 2=끝 대기
    sta $26                                     ; FA49 85 26
    lda #>bonus_state_table                     ; FA4B A9 FA
    sta $27                                     ; FA4D 85 27
    jmp object_state_dispatch                   ; FA4F 4C 86 63         | → 상태 디스패처


; $A5의 상태표(3개): 0=체력, 1=시간, 2=끝 대기.
bonus_state_table:
    .word bonus_s00_hp                          ; [  0] $FA58
    .word bonus_s01_time                        ; [  1] $FA9A
    .word bonus_s02_wait                        ; [  2] $FAEB

; 매 프레임 체력을 1 줄이고 게이지를 다시 그린다. 묶음(최대 8)이 끝나면 다음 묶음으로 간다.
bonus_s00_hp:
    lda player_hp_hi                            ; FA58 AD C9 27         | player_hp_hi: 플레이어 체력의 정수부(가득 = $70)
    dec a                                       ; FA5B 3A
    sta player_hp_hi                            ; FA5C 8D C9 27
    sta $23                                     ; FA5F 85 23
    lda #<job_draw_player_gauge                 ; FA61 A9 A8            | job_draw_player_gauge의 주소: $23=플레이어 체력(0–112)
    sta $24                                     ; FA63 85 24
    lda #>job_draw_player_gauge                 ; FA65 A9 EA
    sta $25                                     ; FA67 85 25
    jsr job_enqueue                             ; FA69 20 AA E1         | $24/$25(핸들러)와 $22/$23(인자)을 256바이트 링 $2811에 넣고 쓰기 인덱스 $45를 4…
    dec obj_hp,x                                ; FA6C DE F9 2E         | obj_hp: 묶음의 남은 프레임
    beq bonus_next_hp_chunk                     ; FA6F F0 01            | obj_hp 감소 결과가 0이면 → bonus_next_hp_chunk
    rts                                         ; FA71 60

; 체력이 남아 있으면 min(체력,8)을 묶음 길이로 하고 점수 BCD 8(표시 80점)과 효과음 $12를 낸다. 0이면 시간 정산으로
; 간다. 가득 찬 체력 112는 14묶음, 1120점이다.
bonus_next_hp_chunk:
    lda player_hp_hi                            ; FA72 AD C9 27         | player_hp_hi: 플레이어 체력의 정수부(가득 = $70)
    beq L_00_FAB6                               ; FA75 F0 3F            | player_hp_hi = 0이면 → L_00_FAB6
    sta $23                                     ; FA77 85 23
    cmp #$08                                    ; FA79 C9 08
    bcc L_00_FA81                               ; FA7B 90 04            | A < $08이면 → L_00_FA81
    lda #$08                                    ; FA7D A9 08
    sta $23                                     ; FA7F 85 23
L_00_FA81:
    lda $23                                     ; FA81 A5 23
    sta obj_hp,x                                ; FA83 9D F9 2E         | obj_hp: 묶음의 남은 프레임
    lda #$08                                    ; FA86 A9 08
    sta $23                                     ; FA88 85 23
    jsr score_add_bcd                           ; FA8A 20 98 6B         | $23(BCD)을 점수 $2780/1에 더한다
    lda #$12                                    ; FA8D A9 12            | 소리 $12: 면 클리어 뒤 남은 체력을 점수로 바꾸는 소리
    jsr sound_request                           ; FA8F 20 08 F9         | A=소리 번호를 16칸 링 $3157(인덱스 $3177, 감소)에 넣는다
    pha                                         ; FA92 48
    lda #$00                                    ; FA93 A9 00            | 상태 전환: 0 = bonus_s00_hp
    sta obj_state,x                             ; FA95 9D 01 2D         | obj_state: 상태 번호
    pla                                         ; FA98 68
    rts                                         ; FA99 60


; 매 프레임 시간을 BCD로 1 줄이고 다시 표시한다. 묶음(최대 8)마다 80점과 효과음 $12. 시간이 0이면 상태 2로 가고
; 48프레임을 센다.
bonus_s01_time:
    sec                                         ; FA9A 38
    lda game_timer                              ; FA9B AD 0F 27         | game_timer: 남은 시간 BCD
    sed                                         ; FA9E F8
    sbc #$01                                    ; FA9F E9 01
    sta game_timer                              ; FAA1 8D 0F 27
    cld                                         ; FAA4 D8
    lda #<job_draw_timer                        ; FAA5 A9 23            | job_draw_timer의 주소: script_0522B로 남은 시간 2자리를 (열 $17, 행 5)에 쓴다
    sta $24                                     ; FAA7 85 24
    lda #>job_draw_timer                        ; FAA9 A9 EA
    sta $25                                     ; FAAB 85 25
    jsr job_enqueue                             ; FAAD 20 AA E1         | $24/$25(핸들러)와 $22/$23(인자)을 256바이트 링 $2811에 넣고 쓰기 인덱스 $45를 4…
    dec obj_hp,x                                ; FAB0 DE F9 2E         | obj_hp: 묶음의 남은 프레임
    beq L_00_FAB6                               ; FAB3 F0 01            | obj_hp 감소 결과가 0이면 → L_00_FAB6
    rts                                         ; FAB5 60

L_00_FAB6:
    lda game_timer                              ; FAB6 AD 0F 27
    bne L_00_FAC8                               ; FAB9 D0 0D            | game_timer ≠ 0이면 → L_00_FAC8
    pha                                         ; FABB 48
    lda #$02                                    ; FABC A9 02            | 상태 전환: 2 = bonus_s02_wait
    sta obj_state,x                             ; FABE 9D 01 2D         | obj_state: 상태 번호
    pla                                         ; FAC1 68
    lda #$30                                    ; FAC2 A9 30
    sta obj_hp,x                                ; FAC4 9D F9 2E
    rts                                         ; FAC7 60

L_00_FAC8:
    sta $23                                     ; FAC8 85 23
    cmp #$08                                    ; FACA C9 08
    bcc L_00_FAD2                               ; FACC 90 04            | A < $08이면 → L_00_FAD2
    lda #$08                                    ; FACE A9 08
    sta $23                                     ; FAD0 85 23
L_00_FAD2:
    lda $23                                     ; FAD2 A5 23
    sta obj_hp,x                                ; FAD4 9D F9 2E
    lda #$08                                    ; FAD7 A9 08
    sta $23                                     ; FAD9 85 23
    jsr score_add_bcd                           ; FADB 20 98 6B         | $23(BCD)을 점수 $2780/1에 더한다
    lda #$12                                    ; FADE A9 12            | 소리 $12: 면 클리어 뒤 남은 체력을 점수로 바꾸는 소리
    jsr sound_request                           ; FAE0 20 08 F9         | A=소리 번호를 16칸 링 $3157(인덱스 $3177, 감소)에 넣는다
    pha                                         ; FAE3 48
    lda #$01                                    ; FAE4 A9 01            | 상태 전환: 1 = bonus_s01_time
    sta obj_state,x                             ; FAE6 9D 01 2D
    pla                                         ; FAE9 68
    rts                                         ; FAEA 60


; 48프레임 뒤 사라지며 $2208=0으로 한다(3면 끝 연출 객체 $5E가 이 값을 기다린다).
bonus_s02_wait:
    dec obj_hp,x                                ; FAEB DE F9 2E         | obj_hp: 묶음의 남은 프레임
    beq L_00_FAF1                               ; FAEE F0 01            | obj_hp 감소 결과가 0이면 → L_00_FAF1
    rts                                         ; FAF0 60

L_00_FAF1:
    stz obj_type,x                              ; FAF1 9E 11 29         | obj_type: 객체 번호
    stz clear_bonus_busy                        ; FAF4 9C 08 22         | clear_bonus_busy: 3면 끝 연출이 $FF로 하고 정산이 끝나면 0이 된다
    rts                                         ; FAF7 60

    jsr mon_src_next                            ; FAF8 20 16 FE [orphan] | [개발용 모니터] 원본 주소를 1 올리고 페이지를 넘으면 MPR6을 바꾼다
    jsr mon_dec_count                           ; FAFB 20 5E FD [orphan] | [개발용 모니터] $24/25를 1 줄인다
    bne $FAF5                                   ; FAFE D0 F5 [orphan]
    jmp $F981                                   ; FB00 4C 81 F9 [orphan]

    jsr mon_recv_addr1                          ; FB03 20 3D FD [orphan] | [개발용 모니터] 2바이트를 받아 $20/21에 둔다
    jsr mon_recv_count                          ; FB06 20 53 FD [orphan] | [개발용 모니터] 2바이트를 받아 $24/25(개수)에 둔다
    jsr mon_count_to_words                      ; FB09 20 97 FD [orphan] | [개발용 모니터] 바이트 수 $24/25를 올림해 워드 수로 바꾼다
    lda $20                                     ; FB0C A5 20 [orphan]
    ldx $21                                     ; FB0E A6 21 [orphan]
    jsr mon_vram_set_write                      ; FB10 20 7F FD [orphan] | [개발용 모니터] VRAM 쓰기 주소(MAWR)=A/X, 이후 데이터 레지스터 선택
    jsr mon_recv_byte                           ; FB13 20 A5 FE [orphan] | [개발용 모니터] $1C02 bit3 핸드셰이크로 $1C00에서 1바이트를 받아 A에 낸다
    tax                                         ; FB16 AA [orphan]
    jsr mon_recv_byte                           ; FB17 20 A5 FE [orphan] | [개발용 모니터] $1C02 bit3 핸드셰이크로 $1C00에서 1바이트를 받아 A에 낸다
    tay                                         ; FB1A A8 [orphan]
L_00_FB1B:
    stx a:VDC_DL                                ; FB1B 8E 02 00 [orphan] | VDC_DL: VDC 데이터 하위
    sty a:VDC_DH                                ; FB1E 8C 03 00 [orphan] | VDC_DH: VDC 데이터 상위
    jsr mon_dec_count                           ; FB21 20 5E FD [orphan] | [개발용 모니터] $24/25를 1 줄인다
    bne L_00_FB1B                               ; FB24 D0 F5 [orphan]
    jmp $F981                                   ; FB26 4C 81 F9 [orphan]

    jsr mon_recv_addr1                          ; FB29 20 3D FD [orphan] | [개발용 모니터] 2바이트를 받아 $20/21에 둔다
    jsr mon_recv_count                          ; FB2C 20 53 FD [orphan] | [개발용 모니터] 2바이트를 받아 $24/25(개수)에 둔다
    jsr mon_recv_addr2                          ; FB2F 20 48 FD [orphan] | [개발용 모니터] 2바이트를 받아 $22/23에 둔다
    jsr mon_copy_direction                      ; FB32 20 DA FC [orphan] | [개발용 모니터] 원본 $20/21과 목적지 $22/23을 비교해 겹침에 안전한 방향을 고른다
    txa                                         ; FB35 8A [orphan]
    bne L_00_FB5E                               ; FB36 D0 26 [orphan]
    jsr mon_map_src                             ; FB38 20 DA FD [orphan] | [개발용 모니터] 논리 주소 $20/21을 $2A의 MPR 값으로 찾아 MPR6($C000)에 놓는다
    sty $26                                     ; FB3B 84 26 [orphan]
    jsr mon_map_dst                             ; FB3D 20 F8 FD [orphan] | [개발용 모니터] 논리 주소 $22/23을 $2A의 MPR 값으로 찾아 MPR5($A000)에 놓는다
    sty $27                                     ; FB40 84 27 [orphan]
L_00_FB42:
    ldy $26                                     ; FB42 A4 26 [orphan]
    lda ($20),y                                 ; FB44 B1 20 [orphan]
    pha                                         ; FB46 48 [orphan]
    jsr mon_src_prev                            ; FB47 20 4A FE [orphan] | [개발용 모니터] 원본 주소를 1 내리고 페이지를 넘으면 MPR6을 바꾼다
    sty $26                                     ; FB4A 84 26 [orphan]
    pla                                         ; FB4C 68 [orphan]
    ldy $27                                     ; FB4D A4 27 [orphan]
    sta ($22),y                                 ; FB4F 91 22 [orphan]
    jsr mon_dst_prev                            ; FB51 20 65 FE [orphan] | [개발용 모니터] 목적지 주소를 1 내리고 페이지를 넘으면 MPR5를 바꾼다
    sty $27                                     ; FB54 84 27 [orphan]
    jsr mon_dec_count                           ; FB56 20 5E FD [orphan] | [개발용 모니터] $24/25를 1 줄인다
    bne L_00_FB42                               ; FB59 D0 E7 [orphan]
    jmp $F981                                   ; FB5B 4C 81 F9 [orphan]

L_00_FB5E:
    jsr mon_map_src                             ; FB5E 20 DA FD [orphan] | [개발용 모니터] 논리 주소 $20/21을 $2A의 MPR 값으로 찾아 MPR6($C000)에 놓는다
    sty $26                                     ; FB61 84 26 [orphan]
    jsr mon_map_dst                             ; FB63 20 F8 FD [orphan] | [개발용 모니터] 논리 주소 $22/23을 $2A의 MPR 값으로 찾아 MPR5($A000)에 놓는다
    sty $27                                     ; FB66 84 27 [orphan]
L_00_FB68:
    ldy $26                                     ; FB68 A4 26 [orphan]
    lda ($20),y                                 ; FB6A B1 20 [orphan]
    pha                                         ; FB6C 48 [orphan]
    jsr mon_src_next                            ; FB6D 20 16 FE [orphan] | [개발용 모니터] 원본 주소를 1 올리고 페이지를 넘으면 MPR6을 바꾼다
    sty $26                                     ; FB70 84 26 [orphan]
    pla                                         ; FB72 68 [orphan]
    ldy $27                                     ; FB73 A4 27 [orphan]
    sta ($22),y                                 ; FB75 91 22 [orphan]
    jsr mon_dst_next                            ; FB77 20 30 FE [orphan] | [개발용 모니터] 목적지 주소를 1 올리고 페이지를 넘으면 MPR5를 바꾼다
    sty $27                                     ; FB7A 84 27 [orphan]
    jsr mon_dec_count                           ; FB7C 20 5E FD [orphan] | [개발용 모니터] $24/25를 1 줄인다
    bne L_00_FB68                               ; FB7F D0 E7 [orphan]
    jmp $F981                                   ; FB81 4C 81 F9 [orphan]

    jsr mon_recv_addr1                          ; FB84 20 3D FD [orphan] | [개발용 모니터] 2바이트를 받아 $20/21에 둔다
    jsr mon_recv_count                          ; FB87 20 53 FD [orphan] | [개발용 모니터] 2바이트를 받아 $24/25(개수)에 둔다
    jsr mon_recv_addr2                          ; FB8A 20 48 FD [orphan] | [개발용 모니터] 2바이트를 받아 $22/23에 둔다
    jsr mon_count_to_words                      ; FB8D 20 97 FD [orphan] | [개발용 모니터] 바이트 수 $24/25를 올림해 워드 수로 바꾼다
    lda $22                                     ; FB90 A5 22 [orphan]
    ldx $23                                     ; FB92 A6 23 [orphan]
    jsr mon_vram_set_write                      ; FB94 20 7F FD [orphan] | [개발용 모니터] VRAM 쓰기 주소(MAWR)=A/X, 이후 데이터 레지스터 선택
    jsr mon_map_src                             ; FB97 20 DA FD [orphan] | [개발용 모니터] 논리 주소 $20/21을 $2A의 MPR 값으로 찾아 MPR6($C000)에 놓는다
L_00_FB9A:
    lda ($20),y                                 ; FB9A B1 20 [orphan]
    sta a:VDC_DL                                ; FB9C 8D 02 00 [orphan]
    jsr mon_src_next                            ; FB9F 20 16 FE [orphan] | [개발용 모니터] 원본 주소를 1 올리고 페이지를 넘으면 MPR6을 바꾼다
    lda ($20),y                                 ; FBA2 B1 20 [orphan]
    sta a:VDC_DH                                ; FBA4 8D 03 00 [orphan]
    jsr mon_src_next                            ; FBA7 20 16 FE [orphan] | [개발용 모니터] 원본 주소를 1 올리고 페이지를 넘으면 MPR6을 바꾼다
    jsr mon_dec_count                           ; FBAA 20 5E FD [orphan] | [개발용 모니터] $24/25를 1 줄인다
    bne L_00_FB9A                               ; FBAD D0 EB [orphan]
    jmp $F981                                   ; FBAF 4C 81 F9 [orphan]

    jsr mon_recv_addr1                          ; FBB2 20 3D FD [orphan] | [개발용 모니터] 2바이트를 받아 $20/21에 둔다
    jsr mon_recv_count                          ; FBB5 20 53 FD [orphan] | [개발용 모니터] 2바이트를 받아 $24/25(개수)에 둔다
    jsr mon_recv_addr2                          ; FBB8 20 48 FD [orphan] | [개발용 모니터] 2바이트를 받아 $22/23에 둔다
    jsr mon_count_to_words                      ; FBBB 20 97 FD [orphan] | [개발용 모니터] 바이트 수 $24/25를 올림해 워드 수로 바꾼다
    lda $20                                     ; FBBE A5 20 [orphan]
    ldx $21                                     ; FBC0 A6 21 [orphan]
    jsr mon_vram_set_read                       ; FBC2 20 84 FD [orphan] | [개발용 모니터] VRAM 읽기 주소(MARR)=A/X, 이후 데이터 레지스터 선택
    jsr mon_swap_addr                           ; FBC5 20 6E FD [orphan] | [개발용 모니터] $20/21과 $22/23을 맞바꾼다
    jsr mon_map_src                             ; FBC8 20 DA FD [orphan] | [개발용 모니터] 논리 주소 $20/21을 $2A의 MPR 값으로 찾아 MPR6($C000)에 놓는다
L_00_FBCB:
    lda a:VDC_DL                                ; FBCB AD 02 00 [orphan]
    sta ($20),y                                 ; FBCE 91 20 [orphan]
    jsr mon_src_next                            ; FBD0 20 16 FE [orphan] | [개발용 모니터] 원본 주소를 1 올리고 페이지를 넘으면 MPR6을 바꾼다
    lda a:VDC_DH                                ; FBD3 AD 03 00 [orphan]
    sta ($20),y                                 ; FBD6 91 20 [orphan]
    jsr mon_src_next                            ; FBD8 20 16 FE [orphan] | [개발용 모니터] 원본 주소를 1 올리고 페이지를 넘으면 MPR6을 바꾼다
    jsr mon_dec_count                           ; FBDB 20 5E FD [orphan] | [개발용 모니터] $24/25를 1 줄인다
    bne L_00_FBCB                               ; FBDE D0 EB [orphan]
    jmp $F981                                   ; FBE0 4C 81 F9 [orphan]

    jsr mon_recv_addr1                          ; FBE3 20 3D FD [orphan] | [개발용 모니터] 2바이트를 받아 $20/21에 둔다
    jsr mon_recv_count                          ; FBE6 20 53 FD [orphan] | [개발용 모니터] 2바이트를 받아 $24/25(개수)에 둔다
    jsr mon_recv_addr2                          ; FBE9 20 48 FD [orphan] | [개발용 모니터] 2바이트를 받아 $22/23에 둔다
    jsr mon_count_to_words                      ; FBEC 20 97 FD [orphan] | [개발용 모니터] 바이트 수 $24/25를 올림해 워드 수로 바꾼다
    jsr mon_copy_direction                      ; FBEF 20 DA FC [orphan] | [개발용 모니터] 원본 $20/21과 목적지 $22/23을 비교해 겹침에 안전한 방향을 고른다
L_00_FBF2:
    phx                                         ; FBF2 DA [orphan]
    lda $20                                     ; FBF3 A5 20 [orphan]
    ldx $21                                     ; FBF5 A6 21 [orphan]
    jsr mon_vram_set_read                       ; FBF7 20 84 FD [orphan] | [개발용 모니터] VRAM 읽기 주소(MARR)=A/X, 이후 데이터 레지스터 선택
    lda a:VDC_DL                                ; FBFA AD 02 00 [orphan]
    pha                                         ; FBFD 48 [orphan]
    ldy a:VDC_DH                                ; FBFE AC 03 00 [orphan]
    jsr mon_swap_addr                           ; FC01 20 6E FD [orphan] | [개발용 모니터] $20/21과 $22/23을 맞바꾼다
    lda $20                                     ; FC04 A5 20 [orphan]
    ldx $21                                     ; FC06 A6 21 [orphan]
    jsr mon_vram_set_write                      ; FC08 20 7F FD [orphan] | [개발용 모니터] VRAM 쓰기 주소(MAWR)=A/X, 이후 데이터 레지스터 선택
    pla                                         ; FC0B 68 [orphan]
    sta a:VDC_DL                                ; FC0C 8D 02 00 [orphan]
    sty a:VDC_DH                                ; FC0F 8C 03 00 [orphan]
    plx                                         ; FC12 FA [orphan]
    jsr mon_vram_copy_step                      ; FC13 20 1B FC [orphan] | [개발용 모니터] VRAM 복사의 원본·목적지를 X가 고른 ±1만큼 움직이고 남은 개수를…
    bne L_00_FBF2                               ; FC16 D0 DA [orphan]
    jmp $F981                                   ; FC18 4C 81 F9 [orphan]


; [개발용 모니터] VRAM 복사의 원본·목적지를 X가 고른 ±1만큼 움직이고 남은 개수를 줄인다.
mon_vram_copy_step:
    lda L_00_FD0E,x                             ; FC1B BD 0E FD [orphan]
    clc                                         ; FC1E 18 [orphan]
    adc $20                                     ; FC1F 65 20 [orphan]
    sta $20                                     ; FC21 85 20 [orphan]
    lda L_00_FD0E+1,x                           ; FC23 BD 0F FD [orphan]
    adc $21                                     ; FC26 65 21 [orphan]
    sta $21                                     ; FC28 85 21 [orphan]
    phx                                         ; FC2A DA [orphan]
    jsr mon_swap_addr                           ; FC2B 20 6E FD [orphan] | [개발용 모니터] $20/21과 $22/23을 맞바꾼다
    plx                                         ; FC2E FA [orphan]
    lda L_00_FD0E,x                             ; FC2F BD 0E FD [orphan]
    clc                                         ; FC32 18 [orphan]
    adc $20                                     ; FC33 65 20 [orphan]
    sta $20                                     ; FC35 85 20 [orphan]
    lda L_00_FD0E+1,x                           ; FC37 BD 0F FD [orphan]
    adc $21                                     ; FC3A 65 21 [orphan]
    sta $21                                     ; FC3C 85 21 [orphan]
    jmp mon_dec_count                           ; FC3E 4C 5E FD [orphan] | → [개발용 모니터] $24/25를 1 줄인다

    jsr mon_recv_addr1                          ; FC41 20 3D FD [orphan] | [개발용 모니터] 2바이트를 받아 $20/21에 둔다
    jsr mon_addr_to_physical                    ; FC44 20 12 FD [orphan] | [개발용 모니터] $20/21의 논리 주소를 $2A–$31의 MPR 값으로 물리 주소($28:$21:$20)로…
    lda $20                                     ; FC47 A5 20 [orphan]
    jsr mon_send_byte                           ; FC49 20 BF FE [orphan] | [개발용 모니터] A를 $1C01에 쓰고 $1C02 bit2 핸드셰이크를 기다린다
    lda $21                                     ; FC4C A5 21 [orphan]
    sta mon_send_byte                           ; FC4E 8D BF FE [orphan]
    jsr $2028                                   ; FC51 20 28 20 [orphan]
    jsr mon_send_byte                           ; FC54 20 BF FE [orphan] | [개발용 모니터] A를 $1C01에 쓰고 $1C02 bit2 핸드셰이크를 기다린다
    jmp $F981                                   ; FC57 4C 81 F9 [orphan]

    jsr mon_recv_byte                           ; FC5A 20 A5 FE [orphan] | [개발용 모니터] $1C02 bit3 핸드셰이크로 $1C00에서 1바이트를 받아 A에 낸다
    jmp $F981                                   ; FC5D 4C 81 F9 [orphan]

    ldy #$08                                    ; FC60 A0 08 [orphan]
    ldx #$00                                    ; FC62 A2 00 [orphan]
L_00_FC64:
    jsr mon_recv_byte                           ; FC64 20 A5 FE [orphan] | [개발용 모니터] $1C02 bit3 핸드셰이크로 $1C00에서 1바이트를 받아 A에 낸다
    sta $2A,x                                   ; FC67 95 2A [orphan]
    inx                                         ; FC69 E8 [orphan]
    dey                                         ; FC6A 88 [orphan]
    bne L_00_FC64                               ; FC6B D0 F7 [orphan]   | Y 감소 결과가 아직 0이 아니면 → L_00_FC64
    jmp $F981                                   ; FC6D 4C 81 F9 [orphan]

    ldy #$08                                    ; FC70 A0 08 [orphan]
    ldx #$00                                    ; FC72 A2 00 [orphan]
L_00_FC74:
    lda $2A,x                                   ; FC74 B5 2A [orphan]
    jsr mon_send_byte                           ; FC76 20 BF FE [orphan] | [개발용 모니터] A를 $1C01에 쓰고 $1C02 bit2 핸드셰이크를 기다린다
    inx                                         ; FC79 E8 [orphan]
    dey                                         ; FC7A 88 [orphan]
    bne L_00_FC74                               ; FC7B D0 F7 [orphan]   | Y 감소 결과가 아직 0이 아니면 → L_00_FC74
    jmp $F981                                   ; FC7D 4C 81 F9 [orphan]

    jsr mon_recv_addr1                          ; FC80 20 3D FD [orphan] | [개발용 모니터] 2바이트를 받아 $20/21에 둔다
    jsr mon_recv_byte                           ; FC83 20 A5 FE [orphan] | [개발용 모니터] $1C02 bit3 핸드셰이크로 $1C00에서 1바이트를 받아 A에 낸다
    sta irq_save_22_27                          ; FC86 85 28 [orphan]   | irq_save_22_27: $28–$2D
    jsr mon_recv_count                          ; FC88 20 53 FD [orphan] | [개발용 모니터] 2바이트를 받아 $24/25(개수)에 둔다
    jsr mon_map_physical                        ; FC8B 20 A8 FD [orphan] | [개발용 모니터] $28과 $20/21의 물리 주소를 뱅크와 $C000 창 주소로 나눠 MPR6에 놓는다
L_00_FC8E:
    lda ($20),y                                 ; FC8E B1 20 [orphan]
    jsr mon_send_byte                           ; FC90 20 BF FE [orphan] | [개발용 모니터] A를 $1C01에 쓰고 $1C02 bit2 핸드셰이크를 기다린다
    jsr mon_physical_next                       ; FC93 20 C4 FD [orphan] | [개발용 모니터] 물리 주소를 1 올린다
    jsr mon_dec_count                           ; FC96 20 5E FD [orphan] | [개발용 모니터] $24/25를 1 줄인다
    bne L_00_FC8E                               ; FC99 D0 F3 [orphan]
    jmp $F981                                   ; FC9B 4C 81 F9 [orphan]

    jsr mon_recv_addr1                          ; FC9E 20 3D FD [orphan] | [개발용 모니터] 2바이트를 받아 $20/21에 둔다
    jsr mon_recv_byte                           ; FCA1 20 A5 FE [orphan] | [개발용 모니터] $1C02 bit3 핸드셰이크로 $1C00에서 1바이트를 받아 A에 낸다
    sta irq_save_22_27                          ; FCA4 85 28 [orphan]
    jsr mon_recv_count                          ; FCA6 20 53 FD [orphan] | [개발용 모니터] 2바이트를 받아 $24/25(개수)에 둔다
    jsr mon_map_physical                        ; FCA9 20 A8 FD [orphan] | [개발용 모니터] $28과 $20/21의 물리 주소를 뱅크와 $C000 창 주소로 나눠 MPR6에 놓는다
L_00_FCAC:
    jsr mon_recv_byte                           ; FCAC 20 A5 FE [orphan] | [개발용 모니터] $1C02 bit3 핸드셰이크로 $1C00에서 1바이트를 받아 A에 낸다
    sta ($20),y                                 ; FCAF 91 20 [orphan]
    jsr mon_physical_next                       ; FCB1 20 C4 FD [orphan] | [개발용 모니터] 물리 주소를 1 올린다
    jsr mon_dec_count                           ; FCB4 20 5E FD [orphan] | [개발용 모니터] $24/25를 1 줄인다
    bne L_00_FCAC                               ; FCB7 D0 F3 [orphan]
    jmp $F981                                   ; FCB9 4C 81 F9 [orphan]

    jsr mon_recv_byte                           ; FCBC 20 A5 FE [orphan] | [개발용 모니터] $1C02 bit3 핸드셰이크로 $1C00에서 1바이트를 받아 A에 낸다
    sta $1C40                                   ; FCBF 8D 40 1C [orphan]
    jmp $F981                                   ; FCC2 4C 81 F9 [orphan]

    jsr mon_recv_byte                           ; FCC5 20 A5 FE [orphan] | [개발용 모니터] $1C02 bit3 핸드셰이크로 $1C00에서 1바이트를 받아 A에 낸다
    sta $1C20                                   ; FCC8 8D 20 1C [orphan]
    jsr mon_recv_byte                           ; FCCB 20 A5 FE [orphan] | [개발용 모니터] $1C02 bit3 핸드셰이크로 $1C00에서 1바이트를 받아 A에 낸다
    sta $1C21                                   ; FCCE 8D 21 1C [orphan]
    jsr mon_recv_byte                           ; FCD1 20 A5 FE [orphan] | [개발용 모니터] $1C02 bit3 핸드셰이크로 $1C00에서 1바이트를 받아 A에 낸다
    sta $1C22                                   ; FCD4 8D 22 1C [orphan]
    jmp $F981                                   ; FCD7 4C 81 F9 [orphan]


; [개발용 모니터] 원본 $20/21과 목적지 $22/23을 비교해 겹침에 안전한 방향을 고른다. X=2면 앞에서부터, X=0이면 양
; 끝 주소로 옮겨 뒤에서부터.
mon_copy_direction:
    lda $20                                     ; FCDA A5 20 [orphan]
    sec                                         ; FCDC 38 [orphan]
    sbc $22                                     ; FCDD E5 22 [orphan]
    lda $21                                     ; FCDF A5 21 [orphan]
    sbc $23                                     ; FCE1 E5 23 [orphan]
    bcs L_00_FD0B                               ; FCE3 B0 26 [orphan]   | 빌림이 없으면(0 이상) → L_00_FD0B
    jsr mon_dec_count                           ; FCE5 20 5E FD [orphan] | [개발용 모니터] $24/25를 1 줄인다
    lda $20                                     ; FCE8 A5 20 [orphan]
    clc                                         ; FCEA 18 [orphan]
    adc $24                                     ; FCEB 65 24 [orphan]
    sta $20                                     ; FCED 85 20 [orphan]
    lda $21                                     ; FCEF A5 21 [orphan]
    adc $25                                     ; FCF1 65 25 [orphan]
    sta $21                                     ; FCF3 85 21 [orphan]
    lda $22                                     ; FCF5 A5 22 [orphan]
    clc                                         ; FCF7 18 [orphan]
    adc $24                                     ; FCF8 65 24 [orphan]
    sta $22                                     ; FCFA 85 22 [orphan]
    lda $23                                     ; FCFC A5 23 [orphan]
    adc $25                                     ; FCFE 65 25 [orphan]
    sta $23                                     ; FD00 85 23 [orphan]
    inc $24                                     ; FD02 E6 24 [orphan]
    bne L_00_FD08                               ; FD04 D0 02 [orphan]
    inc $25                                     ; FD06 E6 25 [orphan]
L_00_FD08:
    ldx #$00                                    ; FD08 A2 00 [orphan]
    rts                                         ; FD0A 60 [orphan]

L_00_FD0B:
    ldx #$02                                    ; FD0B A2 02 [orphan]
    rts                                         ; FD0D 60 [orphan]

L_00_FD0E:
    bbs7 $FF, mon_addr_to_physical              ; FD0E FF FF 01 [orphan] | $FF의 bit7이 1이면 → mon_addr_to_physical
    brk                                         ; FD11 00 [orphan]


; [개발용 모니터] $20/21의 논리 주소를 $2A–$31의 MPR 값으로 물리 주소($28:$21:$20)로 바꾼다.
mon_addr_to_physical:
    cla                                         ; FD12 62 [orphan]
    asl $21                                     ; FD13 06 21 [orphan]
    rol a                                       ; FD15 2A [orphan]
    asl $21                                     ; FD16 06 21 [orphan]
    rol a                                       ; FD18 2A [orphan]
    asl $21                                     ; FD19 06 21 [orphan]
    rol a                                       ; FD1B 2A [orphan]
    tax                                         ; FD1C AA [orphan]
    lda $2A,x                                   ; FD1D B5 2A [orphan]
    lsr a                                       ; FD1F 4A [orphan]
    ror $21                                     ; FD20 66 21 [orphan]
    lsr a                                       ; FD22 4A [orphan]
    ror $21                                     ; FD23 66 21 [orphan]
    lsr a                                       ; FD25 4A [orphan]
    ror $21                                     ; FD26 66 21 [orphan]
    sta irq_save_22_27                          ; FD28 85 28 [orphan]   | irq_save_22_27: $28–$2D
    rts                                         ; FD2A 60 [orphan]

L_00_FD2B:
    jsr mon_recv_byte                           ; FD2B 20 A5 FE [orphan] | [개발용 모니터] $1C02 bit3 핸드셰이크로 $1C00에서 1바이트를 받아 A에 낸다
    cmp #$48                                    ; FD2E C9 48 [orphan]
    bne L_00_FD2B                               ; FD30 D0 F9 [orphan]   | A ≠ $48이면 → L_00_FD2B
    jsr mon_recv_byte                           ; FD32 20 A5 FE [orphan] | [개발용 모니터] $1C02 bit3 핸드셰이크로 $1C00에서 1바이트를 받아 A에 낸다
    cmp #$75                                    ; FD35 C9 75 [orphan]
    bne L_00_FD2B                               ; FD37 D0 F2 [orphan]   | A ≠ $75이면 → L_00_FD2B
    jsr mon_recv_byte                           ; FD39 20 A5 FE [orphan] | [개발용 모니터] $1C02 bit3 핸드셰이크로 $1C00에서 1바이트를 받아 A에 낸다
    rts                                         ; FD3C 60 [orphan]


; [개발용 모니터] 2바이트를 받아 $20/21에 둔다.
mon_recv_addr1:
    jsr mon_recv_byte                           ; FD3D 20 A5 FE [orphan] | [개발용 모니터] $1C02 bit3 핸드셰이크로 $1C00에서 1바이트를 받아 A에 낸다
    sta $20                                     ; FD40 85 20 [orphan]
    jsr mon_recv_byte                           ; FD42 20 A5 FE [orphan] | [개발용 모니터] $1C02 bit3 핸드셰이크로 $1C00에서 1바이트를 받아 A에 낸다
    sta $21                                     ; FD45 85 21 [orphan]
    rts                                         ; FD47 60 [orphan]


; [개발용 모니터] 2바이트를 받아 $22/23에 둔다.
mon_recv_addr2:
    jsr mon_recv_byte                           ; FD48 20 A5 FE [orphan] | [개발용 모니터] $1C02 bit3 핸드셰이크로 $1C00에서 1바이트를 받아 A에 낸다
    sta $22                                     ; FD4B 85 22 [orphan]
    jsr mon_recv_byte                           ; FD4D 20 A5 FE [orphan] | [개발용 모니터] $1C02 bit3 핸드셰이크로 $1C00에서 1바이트를 받아 A에 낸다
    sta $23                                     ; FD50 85 23 [orphan]
    rts                                         ; FD52 60 [orphan]


; [개발용 모니터] 2바이트를 받아 $24/25(개수)에 둔다.
mon_recv_count:
    jsr mon_recv_byte                           ; FD53 20 A5 FE [orphan] | [개발용 모니터] $1C02 bit3 핸드셰이크로 $1C00에서 1바이트를 받아 A에 낸다
    sta $24                                     ; FD56 85 24 [orphan]
    jsr mon_recv_byte                           ; FD58 20 A5 FE [orphan] | [개발용 모니터] $1C02 bit3 핸드셰이크로 $1C00에서 1바이트를 받아 A에 낸다
    sta $25                                     ; FD5B 85 25 [orphan]
    rts                                         ; FD5D 60 [orphan]


; [개발용 모니터] $24/25를 1 줄인다. 0이면 Z=1.
mon_dec_count:
    lda $24                                     ; FD5E A5 24 [orphan]
    sec                                         ; FD60 38 [orphan]
    sbc #$01                                    ; FD61 E9 01 [orphan]
    sta $24                                     ; FD63 85 24 [orphan]
    lda $25                                     ; FD65 A5 25 [orphan]
    sbc #$00                                    ; FD67 E9 00 [orphan]
    sta $25                                     ; FD69 85 25 [orphan]
    ora $24                                     ; FD6B 05 24 [orphan]
    rts                                         ; FD6D 60 [orphan]


; [개발용 모니터] $20/21과 $22/23을 맞바꾼다.
mon_swap_addr:
    lda $20                                     ; FD6E A5 20 [orphan]
    ldx $22                                     ; FD70 A6 22 [orphan]
    stx $20                                     ; FD72 86 20 [orphan]
    sta $22                                     ; FD74 85 22 [orphan]
    lda $21                                     ; FD76 A5 21 [orphan]
    ldx $23                                     ; FD78 A6 23 [orphan]
    stx $21                                     ; FD7A 86 21 [orphan]
    sta $23                                     ; FD7C 85 23 [orphan]
    rts                                         ; FD7E 60 [orphan]


; [개발용 모니터] VRAM 쓰기 주소(MAWR)=A/X, 이후 데이터 레지스터 선택.
mon_vram_set_write:
    pha                                         ; FD7F 48 [orphan]
    lda #$00                                    ; FD80 A9 00 [orphan]
    beq L_00_FD87                               ; FD82 F0 03 [orphan]   | #$00 = 0이면 → L_00_FD87

; [개발용 모니터] VRAM 읽기 주소(MARR)=A/X, 이후 데이터 레지스터 선택.
mon_vram_set_read:
    pha                                         ; FD84 48 [orphan]
    lda #$01                                    ; FD85 A9 01 [orphan]
L_00_FD87:
    sta a:VDC_AR                                ; FD87 8D 00 00 [orphan] | VDC_AR: 쓰기=레지스터 선택, 읽기=상태
    pla                                         ; FD8A 68 [orphan]
    sta a:VDC_DL                                ; FD8B 8D 02 00 [orphan] | VDC_DL: VDC 데이터 하위
    stx a:VDC_DH                                ; FD8E 8E 03 00 [orphan] | VDC_DH: VDC 데이터 상위
    lda #$02                                    ; FD91 A9 02 [orphan]
    sta a:VDC_AR                                ; FD93 8D 00 00 [orphan]
    rts                                         ; FD96 60 [orphan]


; [개발용 모니터] 바이트 수 $24/25를 올림해 워드 수로 바꾼다.
mon_count_to_words:
    inc $24                                     ; FD97 E6 24 [orphan]
    bne L_00_FD9D                               ; FD99 D0 02 [orphan]
    inc $25                                     ; FD9B E6 25 [orphan]
L_00_FD9D:
    lda $24                                     ; FD9D A5 24 [orphan]
    and #$FE                                    ; FD9F 29 FE [orphan]
    sta $24                                     ; FDA1 85 24 [orphan]
    lsr $25                                     ; FDA3 46 25 [orphan]
    ror $24                                     ; FDA5 66 24 [orphan]
    rts                                         ; FDA7 60 [orphan]


; [개발용 모니터] $28과 $20/21의 물리 주소를 뱅크와 $C000 창 주소로 나눠 MPR6에 놓는다. Y=하위 바이트.
mon_map_physical:
    lda $21                                     ; FDA8 A5 21 [orphan]
    rol a                                       ; FDAA 2A [orphan]
    rol irq_save_22_27                          ; FDAB 26 28 [orphan]   | irq_save_22_27: $28–$2D
    rol a                                       ; FDAD 2A [orphan]
    rol irq_save_22_27                          ; FDAE 26 28 [orphan]
    rol a                                       ; FDB0 2A [orphan]
    rol irq_save_22_27                          ; FDB1 26 28 [orphan]
    lda $21                                     ; FDB3 A5 21 [orphan]
    and #$1F                                    ; FDB5 29 1F [orphan]
    ora #$C0                                    ; FDB7 09 C0 [orphan]
    sta $21                                     ; FDB9 85 21 [orphan]
    ldy $20                                     ; FDBB A4 20 [orphan]
    stz $20                                     ; FDBD 64 20 [orphan]
    lda irq_save_22_27                          ; FDBF A5 28 [orphan]
    tam #$40                                    ; FDC1 53 40 [orphan]
    rts                                         ; FDC3 60 [orphan]


; [개발용 모니터] 물리 주소를 1 올린다. $E000에 닿으면 다음 뱅크로 넘어간다.
mon_physical_next:
    iny                                         ; FDC4 C8 [orphan]
    bne L_00_FDD9                               ; FDC5 D0 12 [orphan]
    inc $21                                     ; FDC7 E6 21 [orphan]
    lda $21                                     ; FDC9 A5 21 [orphan]
    cmp #$E0                                    ; FDCB C9 E0 [orphan]
    bcc L_00_FDD9                               ; FDCD 90 0A [orphan]   | A < $E0이면 → L_00_FDD9
    lda #$C0                                    ; FDCF A9 C0 [orphan]
    sta $21                                     ; FDD1 85 21 [orphan]
    inc irq_save_22_27                          ; FDD3 E6 28 [orphan]   | irq_save_22_27: $28–$2D
    lda irq_save_22_27                          ; FDD5 A5 28 [orphan]
    tam #$40                                    ; FDD7 53 40 [orphan]
L_00_FDD9:
    rts                                         ; FDD9 60 [orphan]


; [개발용 모니터] 논리 주소 $20/21을 $2A의 MPR 값으로 찾아 MPR6($C000)에 놓는다. Y=하위 바이트, $28=페이지.
mon_map_src:
    lda $21                                     ; FDDA A5 21 [orphan]
    rol a                                       ; FDDC 2A [orphan]
    rol a                                       ; FDDD 2A [orphan]
    rol a                                       ; FDDE 2A [orphan]
    rol a                                       ; FDDF 2A [orphan]
    and #$07                                    ; FDE0 29 07 [orphan]
    sta irq_save_22_27                          ; FDE2 85 28 [orphan]   | irq_save_22_27: $28–$2D
    tax                                         ; FDE4 AA [orphan]
    lda $2A,x                                   ; FDE5 B5 2A [orphan]
    tam #$40                                    ; FDE7 53 40 [orphan]
    lda $21                                     ; FDE9 A5 21 [orphan]
    and #$1F                                    ; FDEB 29 1F [orphan]
    ora #$C0                                    ; FDED 09 C0 [orphan]
    sta $21                                     ; FDEF 85 21 [orphan]
    ldy $20                                     ; FDF1 A4 20 [orphan]
    lda #$00                                    ; FDF3 A9 00 [orphan]
    sta $20                                     ; FDF5 85 20 [orphan]
    rts                                         ; FDF7 60 [orphan]


; [개발용 모니터] 논리 주소 $22/23을 $2A의 MPR 값으로 찾아 MPR5($A000)에 놓는다. Y=하위 바이트, $29=페이지.
mon_map_dst:
    lda $23                                     ; FDF8 A5 23 [orphan]
    rol a                                       ; FDFA 2A [orphan]
    rol a                                       ; FDFB 2A [orphan]
    rol a                                       ; FDFC 2A [orphan]
    rol a                                       ; FDFD 2A [orphan]
    and #$07                                    ; FDFE 29 07 [orphan]
    sta $29                                     ; FE00 85 29 [orphan]
    tax                                         ; FE02 AA [orphan]
    lda $2A,x                                   ; FE03 B5 2A [orphan]
    tam #$20                                    ; FE05 53 20 [orphan]
    lda $23                                     ; FE07 A5 23 [orphan]
    and #$1F                                    ; FE09 29 1F [orphan]
    ora #$A0                                    ; FE0B 09 A0 [orphan]
    sta $23                                     ; FE0D 85 23 [orphan]
    ldy $22                                     ; FE0F A4 22 [orphan]
    lda #$00                                    ; FE11 A9 00 [orphan]
    sta $22                                     ; FE13 85 22 [orphan]
    rts                                         ; FE15 60 [orphan]


; [개발용 모니터] 원본 주소를 1 올리고 페이지를 넘으면 MPR6을 바꾼다.
mon_src_next:
    iny                                         ; FE16 C8 [orphan]
    bne L_00_FE2F                               ; FE17 D0 16 [orphan]
    inc $21                                     ; FE19 E6 21 [orphan]
    lda $21                                     ; FE1B A5 21 [orphan]
    cmp #$E0                                    ; FE1D C9 E0 [orphan]
    bcc L_00_FE2F                               ; FE1F 90 0E [orphan]   | A < $E0이면 → L_00_FE2F
    lda #$C0                                    ; FE21 A9 C0 [orphan]
    sta $21                                     ; FE23 85 21 [orphan]
    phx                                         ; FE25 DA [orphan]
    inc irq_save_22_27                          ; FE26 E6 28 [orphan]   | irq_save_22_27: $28–$2D
    ldx irq_save_22_27                          ; FE28 A6 28 [orphan]
    lda $2A,x                                   ; FE2A B5 2A [orphan]
    tam #$40                                    ; FE2C 53 40 [orphan]
    plx                                         ; FE2E FA [orphan]
L_00_FE2F:
    rts                                         ; FE2F 60 [orphan]


; [개발용 모니터] 목적지 주소를 1 올리고 페이지를 넘으면 MPR5를 바꾼다.
mon_dst_next:
    iny                                         ; FE30 C8 [orphan]
    bne L_00_FE49                               ; FE31 D0 16 [orphan]
    inc $23                                     ; FE33 E6 23 [orphan]
    lda $23                                     ; FE35 A5 23 [orphan]
    cmp #$C0                                    ; FE37 C9 C0 [orphan]
    bcc L_00_FE49                               ; FE39 90 0E [orphan]   | A < $C0이면 → L_00_FE49
    lda #$A0                                    ; FE3B A9 A0 [orphan]
    sta $23                                     ; FE3D 85 23 [orphan]
    phx                                         ; FE3F DA [orphan]
    inc $29                                     ; FE40 E6 29 [orphan]
    ldx $29                                     ; FE42 A6 29 [orphan]
    lda $2A,x                                   ; FE44 B5 2A [orphan]
    tam #$20                                    ; FE46 53 20 [orphan]
    plx                                         ; FE48 FA [orphan]
L_00_FE49:
    rts                                         ; FE49 60 [orphan]


; [개발용 모니터] 원본 주소를 1 내리고 페이지를 넘으면 MPR6을 바꾼다.
mon_src_prev:
    tya                                         ; FE4A 98 [orphan]
    bne L_00_FE63                               ; FE4B D0 16 [orphan]
    dec $21                                     ; FE4D C6 21 [orphan]
    lda $21                                     ; FE4F A5 21 [orphan]
    cmp #$C0                                    ; FE51 C9 C0 [orphan]
    bcs L_00_FE63                               ; FE53 B0 0E [orphan]   | A >= $C0이면 → L_00_FE63
    lda #$DF                                    ; FE55 A9 DF [orphan]
    sta $21                                     ; FE57 85 21 [orphan]
    phx                                         ; FE59 DA [orphan]
    dec irq_save_22_27                          ; FE5A C6 28 [orphan]   | irq_save_22_27: $28–$2D
    ldx irq_save_22_27                          ; FE5C A6 28 [orphan]
    lda $2A,x                                   ; FE5E B5 2A [orphan]
    tam #$40                                    ; FE60 53 40 [orphan]
    plx                                         ; FE62 FA [orphan]
L_00_FE63:
    dey                                         ; FE63 88 [orphan]
    rts                                         ; FE64 60 [orphan]


; [개발용 모니터] 목적지 주소를 1 내리고 페이지를 넘으면 MPR5를 바꾼다.
mon_dst_prev:
    tya                                         ; FE65 98 [orphan]
    bne L_00_FE7E                               ; FE66 D0 16 [orphan]
    dec $23                                     ; FE68 C6 23 [orphan]
    lda $23                                     ; FE6A A5 23 [orphan]
    cmp #$A0                                    ; FE6C C9 A0 [orphan]
    bcs L_00_FE7E                               ; FE6E B0 0E [orphan]   | A >= $A0이면 → L_00_FE7E
    lda #$BF                                    ; FE70 A9 BF [orphan]
    sta $23                                     ; FE72 85 23 [orphan]
    phx                                         ; FE74 DA [orphan]
    dec $29                                     ; FE75 C6 29 [orphan]
    ldx $29                                     ; FE77 A6 29 [orphan]
    lda $2A,x                                   ; FE79 B5 2A [orphan]
    tam #$20                                    ; FE7B 53 20 [orphan]
    plx                                         ; FE7D FA [orphan]
L_00_FE7E:
    dey                                         ; FE7E 88 [orphan]
    rts                                         ; FE7F 60 [orphan]

    lda L_00_E00B+5                             ; FE80 AD 10 E0 [orphan]
    tam #$40                                    ; FE83 53 40 [orphan]
    tii vector_table, $DFF6, $0002              ; FE85 73 F6 FF F6 DF 02 00 [orphan]
    tii $FFFC, $DFFC, $0002                     ; FE8C 73 FC FF FC DF 02 00 [orphan]
    tii $FFE0, $DFE0, $0010                     ; FE93 73 E0 FF E0 DF 10 00 [orphan]
    rts                                         ; FE9A 60 [orphan]

L_00_FE9B:
    lda $1C02                                   ; FE9B AD 02 1C [orphan]
    and #$0C                                    ; FE9E 29 0C [orphan]
    eor #$0C                                    ; FEA0 49 0C [orphan]
    bne L_00_FE9B                               ; FEA2 D0 F7 [orphan]
    rts                                         ; FEA4 60 [orphan]


; [개발용 모니터] $1C02 bit3 핸드셰이크로 $1C00에서 1바이트를 받아 A에 낸다. 저속 모드로 동작한다.
mon_recv_byte:
    csl                                         ; FEA5 54 [orphan]
L_00_FEA6:
    lda $1C02                                   ; FEA6 AD 02 1C [orphan]
    and #$08                                    ; FEA9 29 08 [orphan]
    bne L_00_FEA6                               ; FEAB D0 F9 [orphan]   | 비트가 켜져 있으면 → L_00_FEA6
    lda $1C00                                   ; FEAD AD 00 1C [orphan]
    pha                                         ; FEB0 48 [orphan]
    bsr mon_ctrl_recv_ack                       ; FEB1 44 2A [orphan]   | [개발용 모니터] $1C03=8. 수신 확인 신호 [추정]
L_00_FEB3:
    lda $1C02                                   ; FEB3 AD 02 1C [orphan]
    and #$08                                    ; FEB6 29 08 [orphan]
    beq L_00_FEB3                               ; FEB8 F0 F9 [orphan]   | 비트가 꺼져 있으면 → L_00_FEB3
    bsr mon_ctrl_recv_idle                      ; FEBA 44 1B [orphan]   | [개발용 모니터] $1C03=9. 수신 확인 신호를 되돌린다 [추정]
    csh                                         ; FEBC D4 [orphan]
    pla                                         ; FEBD 68 [orphan]
    rts                                         ; FEBE 60 [orphan]


; [개발용 모니터] A를 $1C01에 쓰고 $1C02 bit2 핸드셰이크를 기다린다.
mon_send_byte:
    csl                                         ; FEBF 54 [orphan]
    sta $1C01                                   ; FEC0 8D 01 1C [orphan]
    bsr mon_ctrl_send_strobe                    ; FEC3 44 24 [orphan]   | [개발용 모니터] $1C03=$0A
L_00_FEC5:
    lda $1C02                                   ; FEC5 AD 02 1C [orphan]
    and #$04                                    ; FEC8 29 04 [orphan]
    bne L_00_FEC5                               ; FECA D0 F9 [orphan]   | 비트가 켜져 있으면 → L_00_FEC5
    bsr mon_ctrl_send_idle                      ; FECC 44 15 [orphan]   | [개발용 모니터] $1C03=$0B
L_00_FECE:
    lda $1C02                                   ; FECE AD 02 1C [orphan]
    and #$04                                    ; FED1 29 04 [orphan]
    beq L_00_FECE                               ; FED3 F0 F9 [orphan]   | 비트가 꺼져 있으면 → L_00_FECE
    csh                                         ; FED5 D4 [orphan]
    rts                                         ; FED6 60 [orphan]


; [개발용 모니터] $1C03=9. 수신 확인 신호를 되돌린다 [추정].
mon_ctrl_recv_idle:
    lda #$09                                    ; FED7 A9 09 [orphan]
    sta $1C03                                   ; FED9 8D 03 1C [orphan]
    rts                                         ; FEDC 60 [orphan]


; [개발용 모니터] $1C03=8. 수신 확인 신호 [추정].
mon_ctrl_recv_ack:
    lda #$08                                    ; FEDD A9 08 [orphan]
    sta $1C03                                   ; FEDF 8D 03 1C [orphan]
    rts                                         ; FEE2 60 [orphan]


; [개발용 모니터] $1C03=$0B. 송신 신호를 되돌린다 [추정].
mon_ctrl_send_idle:
    lda #$0B                                    ; FEE3 A9 0B [orphan]
    sta $1C03                                   ; FEE5 8D 03 1C [orphan]
    rts                                         ; FEE8 60 [orphan]


; [개발용 모니터] $1C03=$0A. 송신 신호 [추정].
mon_ctrl_send_strobe:
    lda #$0A                                    ; FEE9 A9 0A [orphan]
    sta $1C03                                   ; FEEB 8D 03 1C [orphan]
    rts                                         ; FEEE 60 [orphan]

L_00_FEEF:
    bbs7 $FF, L_00_FEEF+2                       ; FEEF FF FF FF [orphan] | $FF의 bit7이 1이면 → L_00_FEEF+2
    ; -- 실행 중 읽힌 적 없는 바이트: $FEF2, 238바이트
.if BUGFIX
; 버그 수정판에서만 쓰는 보조 루틴. 고정 뱅크는 언제나 매핑돼 있으므로 어느 뱅크의 코드에서든 부를 수 있다.
fix_area_start:
; [수정 3] 플레이어를 막는 원래 호출을 한 뒤, 방금 그린 그림의 상자 목록 위치를 $278E/F에 저장한다.
fix_boss5_punch_box:
    jsr enemy_block_player
    jmp box_list_skip_player_attack

; [수정 5] 3면 보스가 뒷걸음질할 때의 거리/4를 A로 돌려준다. 벽에 막혔으면(obj_hit_latch bit3) $14(80px)를 준다.
fix_boss3_retreat_distance:
    lda obj_hit_latch,x
    and #$08
    bne @wall
    jmp obj_player_distance_div4
@wall:
    lda #$14
    rts

; [수정 7] A의 추가 피해를 준 뒤 hit_events bit0(정수 피해)을 지워 다음 프레임에 반복되지 않게 한다.
fix_hang_damage:
    jsr player_apply_damage
    lda #$01
    trb hit_events
    rts
fix_area_end:
    .res 238 - (fix_area_end - fix_area_start), $FF
.else
    .res 238, $FF
.endif
    pha                                         ; FFE0 48 [orphan]
    tma #$80                                    ; FFE1 43 80 [orphan]
    pha                                         ; FFE3 48 [orphan]
    lda #$FC                                    ; FFE4 A9 FC [orphan]
    tam #$80                                    ; FFE6 53 80 [orphan]
    jmp $F90D                                   ; FFE8 4C 0D F9 [orphan]

    pla                                         ; FFEB 68 [orphan]
    tam #$80                                    ; FFEC 53 80 [orphan]
    pla                                         ; FFEE 68 [orphan]
    rti                                         ; FFEF 40 [orphan]

    ; -- 실행 중 읽힌 적 없는 바이트: $FFF0, 6바이트
    .byte $FF,$FF,$FF,$FF,$FF,$FF

; CPU 벡터 5개: IRQ2/BRK, IRQ1, 타이머, NMI, 리셋.
vector_table:
    .word isr_irq2_brk_nmi                      ; [  0] $E6A0
    .word isr_irq1                              ; [  1] $E6A1
    .word isr_timer                             ; [  2] $E681
    .word isr_irq2_brk_nmi                      ; [  3] $E6A0
    .word isr_reset                             ; [  4] $E521
