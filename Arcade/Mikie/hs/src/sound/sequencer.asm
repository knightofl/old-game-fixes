; sequencer.asm - $0364 부터

; ---- channel_update: IX = 채널 기록. 한 틱 진행하고, 곡이 끝났으면 $FF를 돌려준다.
; 채널 기록 15바이트:
; +0 음의 남은 길이($FF = 곡 끝)   +1 틱 카운터   +2/+3 곡 데이터 포인터   +4/+5 음높이 표 포인터
; +6 음의 시작 음량   +7 현재 음량   +8 감쇠 방식(0 한 칸 걸러, 1 없음, 2 매번)   +9 1이면 주기를 1 낮춤(음을 살짝 어긋나게)
; +A 음색(0 톤, 1 잡음 주기 $18, 2 음높이 있는 잡음, 3 잡음 주기 1)   +B 한 칸의 틱 수(빠르기)
; +C 남은 되풀이 수   +D 되풀이 중 표시   +E 음높이 표 번호(조)
; 곡 데이터: 비트 7-5가 0이 아니면 음표. 길이 = 2^(비트 7-5 값 - 1)칸, 비트 4-0 = 음 번호(0 = 톤은 앞 음을 이어 가고 잡음은 쉰다).
; 비트 7-5가 0이면 명령: $01 조, $02 빠르기, $03 음색, $04-$06 감쇠 방식, $07/$08 주기 어긋남 켜기/끄기, $09 조건 이동,
; $0A-$10 음량, $11-$18 = 1-8회 되돌아가기, $19 곡 끝. 매개변수가 있는 명령은 바로 뒤 바이트를 쓴다.
channel_update:
        LD     A,(IX+$00)               ; 0364 dd7e00
        CP     $FF                      ; 0367 feff     이미 끝난 채널
        RET    Z                        ; 0369 c8       A = $FF로 돌아가 슬롯을 비우게 한다
        CALL   channel_tick             ; 036A cda203   한 틱 진행
        XOR    A                        ; 036D af       0 = 계속
        RET                             ; 036E c9

; 음색 2: 톤은 끄고 잡음 음량을 두 칸 걸러 한 단계씩 줄인다.
pitched_noise_decay:
        LD     C,$9F                    ; 036F 0e9f     톤 음량 끔
        CALL   set_volume               ; 0371 cd1803   톤 채널은 소리 없이 잡음의 주파수만 제공한다
        BIT    1,(IX+$00)               ; 0374 ddcb004e 남은 길이의 비트 1이 0일 때만 감쇠
        JR     NZ,noise_note_tick       ; 0378 2010
        LD     A,(IX+$07)               ; 037A dd7e07
        ADD    A,$01                    ; 037D c601     한 단계 작게
noise_decay_store:
        CP     $A0                      ; 037F fea0     $9F(무음)를 넘으면 그대로
        JR     NC,noise_note_tick       ; 0381 3007
        LD     (IX+$07),A               ; 0383 dd7707   새 음량 기억
        LD     C,A                      ; 0386 4f
        CALL   set_noise_volume         ; 0387 cd2e03   잡음 음량
noise_note_tick:
        DEC    (IX+$00)                 ; 038A dd3500   음 길이 줄이기
        RET    NZ                       ; 038D c0       아직 남음
        LD     C,$9F                    ; 038E 0e9f     음이 끝나면 잡음 끔
        CALL   set_noise_volume         ; 0390 cd2e03   잡음 음량 끔
        JP     next_event               ; 0393 c3e003   다음 음으로

; 음색 1, 3: 타악기처럼 매 칸 두 단계씩 빠르게 줄인다.
drum_decay:
        LD     C,$9F                    ; 0396 0e9f     톤 음량 끔
        CALL   set_volume               ; 0398 cd1803   톤 채널은 끈다
        LD     A,(IX+$07)               ; 039B dd7e07
        ADD    A,$02                    ; 039E c602     두 단계 작게
        JR     noise_decay_store        ; 03A0 18dd     저장하고 출력

; ---- channel_tick: 틱 카운터가 0이 될 때마다 한 칸 진행한다. 감쇠 처리 뒤 음이 끝나면 다음 데이터를 읽는다.
channel_tick:
        DEC    (IX+$01)                 ; 03A2 dd3501
        RET    NZ                       ; 03A5 c0       아직 같은 칸
        LD     A,(IX+$0B)               ; 03A6 dd7e0b   다음 칸의 틱 수
        LD     (IX+$01),A               ; 03A9 dd7701   틱 카운터를 다시 채움
        LD     A,(IX+$0A)               ; 03AC dd7e0a   음색별 감쇠
        CP     $03                      ; 03AF fe03
        JR     Z,drum_decay             ; 03B1 28e3     음색 3: 타악기
        CP     $02                      ; 03B3 fe02
        JR     Z,pitched_noise_decay    ; 03B5 28b8     음색 2: 음높이 있는 잡음
        CP     $01                      ; 03B7 fe01
        JR     Z,drum_decay             ; 03B9 28db     음색 1: 타악기
        LD     A,(IX+$08)               ; 03BB dd7e08   여기부터 톤 음색
        CP     $01                      ; 03BE fe01     감쇠 방식 1 = 줄이지 않음
        JR     Z,tone_note_tick         ; 03C0 281a
        CP     $02                      ; 03C2 fe02     감쇠 방식 2 = 매 칸
        JR     Z,tone_decay             ; 03C4 2806     감쇠 방식 2는 바로 감쇠
        BIT    0,(IX+$00)               ; 03C6 ddcb0046 감쇠 방식 0 = 한 칸 걸러
        JR     NZ,tone_note_tick        ; 03CA 2010     홀수 칸에서는 줄이지 않음
tone_decay:
        LD     A,(IX+$07)               ; 03CC dd7e07
        ADD    A,$01                    ; 03CF c601     한 단계 작게
        CP     $A0                      ; 03D1 fea0     무음이면 그만
        JR     NC,tone_note_tick        ; 03D3 3007
        LD     (IX+$07),A               ; 03D5 dd7707   새 음량 기억
        LD     C,A                      ; 03D8 4f
        CALL   set_volume               ; 03D9 cd1803   톤 음량
tone_note_tick:
        DEC    (IX+$00)                 ; 03DC dd3500   음 길이 줄이기
        RET    NZ                       ; 03DF c0       아직 남음

; 다음 곡 데이터를 읽는다. 명령이면 처리한 뒤 여기로 돌아오고, 음표면 소리를 내고 끝난다.
next_event:
        LD     E,(IX+$02)               ; 03E0 dd5e02   DE = 곡 데이터 포인터
        LD     D,(IX+$03)               ; 03E3 dd5603
        LD     A,(DE)                   ; 03E6 1a       곡 데이터 한 바이트
        LD     C,A                      ; 03E7 4f
        AND    $1F                      ; 03E8 e61f     음 번호 0
        JP     Z,rest                   ; 03EA ca2e05   이음 또는 쉼
        LD     A,C                      ; 03ED 79
        CP     $20                      ; 03EE fe20     $20 미만이면 명령
        JP     NC,play_note             ; 03F0 d24905   $21 이상 = 음표
        INC    DE                       ; 03F3 13       DE = 매개변수
        DEC    A                        ; 03F4 3d       명령 1부터
        ADD    A,A                      ; 03F5 87       표 색인 (2바이트씩)
        LD     C,A                      ; 03F6 4f
        LD     B,$00                    ; 03F7 0600
        LD     HL,song_command_tbl      ; 03F9 210c04   명령 처리 표
        ADD    HL,BC                    ; 03FC 09       명령 표의 항목
        LD     C,(HL)                   ; 03FD 4e       처리 루틴 주소
        INC    HL                       ; 03FE 23
        LD     B,(HL)                   ; 03FF 46
        LD     L,C                      ; 0400 69
        LD     H,B                      ; 0401 60
        CP     $30                      ; 0402 fe30     $19 (곡 끝)
        JR     Z,song_command_jump      ; 0404 2805
        CP     $20                      ; 0406 fe20     $11-$18
        JP     NC,loop_check            ; 0408 d2ce04   되풀이 명령은 진행 상태를 먼저 본다
song_command_jump:
        JP     (HL)                     ; 040B e9       명령 처리 루틴으로

; 곡 데이터 명령 $01-$19의 처리 루틴
song_command_tbl:
        DW     cmd_key                  ; 040C
        DW     cmd_tempo                ; 040E
        DW     cmd_timbre               ; 0410
        DW     cmd_decay1               ; 0412
        DW     cmd_decay0               ; 0414
        DW     cmd_decay2               ; 0416
        DW     cmd_detune_on            ; 0418
        DW     cmd_detune_off           ; 041A
        DW     cmd_jump_unless_stop     ; 041C
        DW     cmd_vol5                 ; 041E
        DW     cmd_vol4                 ; 0420
        DW     cmd_vol3                 ; 0422
        DW     cmd_vol2                 ; 0424
        DW     cmd_vol1                 ; 0426
        DW     cmd_vol0                 ; 0428
        DW     cmd_vol15                ; 042A
        DW     cmd_repeat1              ; 042C
        DW     cmd_repeat2              ; 042E
        DW     cmd_repeat3              ; 0430
        DW     cmd_repeat4              ; 0432
        DW     cmd_repeat5              ; 0434
        DW     cmd_repeat6              ; 0436
        DW     cmd_repeat7              ; 0438
        DW     cmd_repeat8              ; 043A
        DW     cmd_end                  ; 043C
        DB     $A3,$04                  ; 043E

; ---- 명령 $01 n: 조(음높이 표)를 고른다. $20 = 지금보다 4 올림, $21 = 4 내림.
cmd_key:LD     A,(DE)                   ; 0440 1a
        CP     $20                      ; 0441 fe20
        JR     Z,key_up4                ; 0443 2822     $20 = 조 올림
        CP     $21                      ; 0445 fe21
        JR     Z,key_down4              ; 0447 2825     $21 = 조 내림
set_key:LD     (IX+$0E),A               ; 0449 dd770e   현재 번호 기억
        LD     C,A                      ; 044C 4f
        SLA    C                        ; 044D cb21     2바이트씩
        LD     B,$00                    ; 044F 0600
        LD     A,(cur_slot)             ; 0451 3a0c40   칩마다 클럭이 두 배 차이라 표가 다르다
        CP     $04                      ; 0454 fe04     슬롯 4 이상이면 sn1
        JR     C,key_tbl_sn2            ; 0456 381d     슬롯 1-3 (sn2)
        LD     HL,key_table_sn1         ; 0458 21ca05   슬롯 4-6 (sn1)
set_key_ptr:
        ADD    HL,BC                    ; 045B 09
        LD     C,(HL)                   ; 045C 4e       표 포인터를 읽어
        INC    HL                       ; 045D 23
        LD     B,(HL)                   ; 045E 46
        LD     (IX+$04),C               ; 045F dd7104   채널 기록에 저장
        LD     (IX+$05),B               ; 0462 dd7005   표 포인터 상위 바이트
        JR     command_done             ; 0465 185d     다음 데이터로
key_up4:LD     A,(IX+$0E)               ; 0467 dd7e0e   현재 조 번호
        ADD    A,$04                    ; 046A c604     표 번호 +4
        JR     set_key                  ; 046C 18db
key_down4:
        LD     A,(IX+$0E)               ; 046E dd7e0e   현재 조 번호
        ADD    A,$FC                    ; 0471 c6fc     표 번호 -4
        JR     set_key                  ; 0473 18d4
key_tbl_sn2:
        LD     HL,key_table_sn2         ; 0475 21e405   sn2의 조 표
        JR     set_key_ptr              ; 0478 18e1     표에서 포인터를 꺼낸다

; ---- 명령 $02 n: 한 칸의 틱 수(빠르기)
cmd_tempo:
        LD     A,(DE)                   ; 047A 1a       매개변수 = 틱 수
        LD     (IX+$0B),A               ; 047B dd770b   다시 채울 값
        LD     (IX+$01),A               ; 047E dd7701   지금 카운터
        JR     command_done             ; 0481 1841

; ---- 명령 $04-$06: 감쇠 방식 1(없음), 0(한 칸 걸러), 2(매 칸)
cmd_decay1:
        LD     A,$01                    ; 0483 3e01     1 = 감쇠 없음
set_decay:
        LD     (IX+$08),A               ; 0485 dd7708   감쇠 방식 저장
        DEC    DE                       ; 0488 1b       매개변수가 없으므로 포인터를 되돌림
        JR     command_done             ; 0489 1839

; ---- 명령 $05: 감쇠 방식 0 (한 칸 걸러 한 단계)
cmd_decay0:
        LD     A,$00                    ; 048B 3e00     0 = 한 칸 걸러 감쇠
        JR     set_decay                ; 048D 18f6

; ---- 명령 $06: 감쇠 방식 2 (매 칸 한 단계)
cmd_decay2:
        LD     A,$02                    ; 048F 3e02     2 = 매 칸 감쇠
        JR     set_decay                ; 0491 18f2

; ---- 명령 $07/$08: 톤 주기를 1 낮춰 다른 채널과 음을 살짝 어긋나게 한다 / 끈다
cmd_detune_on:
        LD     A,$01                    ; 0493 3e01     1 = 주기를 1 낮춤
set_detune:
        LD     (IX+$09),A               ; 0495 dd7709   표시 저장
        DEC    DE                       ; 0498 1b       매개변수 없음
        JR     command_done             ; 0499 1829

; ---- 명령 $08: 주기 어긋남을 끈다
cmd_detune_off:
        LD     A,$00                    ; 049B 3e00     0 = 원래 주기
        JR     set_detune               ; 049D 18f6

; ---- 명령 $0A-$10: 음표의 시작 음량 (감쇠 5, 4, 3, 2, 1, 0, 무음)
cmd_vol15:
        LD     A,$9F                    ; 049F 3e9f     무음
        JR     set_volume_param         ; 04A1 181a
        DB     $3E,$99,$18,$16          ; 04A3

; ---- 명령 $0F: 시작 음량 = 감쇠 0
cmd_vol0:
        LD     A,$90                    ; 04A7 3e90     최대 음량
        JR     set_volume_param         ; 04A9 1812

; ---- 명령 $0E: 시작 음량 = 감쇠 1
cmd_vol1:
        LD     A,$91                    ; 04AB 3e91     감쇠 1
        JR     set_volume_param         ; 04AD 180e

; ---- 명령 $0D: 시작 음량 = 감쇠 2
cmd_vol2:
        LD     A,$92                    ; 04AF 3e92     감쇠 2
        JR     set_volume_param         ; 04B1 180a

; ---- 명령 $0C: 시작 음량 = 감쇠 3
cmd_vol3:
        LD     A,$93                    ; 04B3 3e93     감쇠 3
        JR     set_volume_param         ; 04B5 1806

; ---- 명령 $0B: 시작 음량 = 감쇠 4
cmd_vol4:
        LD     A,$94                    ; 04B7 3e94     감쇠 4
        JR     set_volume_param         ; 04B9 1802

; ---- 명령 $0A: 시작 음량 = 감쇠 5
cmd_vol5:
        LD     A,$95                    ; 04BB 3e95     감쇠 5
set_volume_param:
        LD     (IX+$06),A               ; 04BD dd7706   음표마다 이 음량으로 시작
        LD     (IX+$07),A               ; 04C0 dd7707   현재 음량에도 반영
        DEC    DE                       ; 04C3 1b       매개변수 없음

; 명령 처리 끝: 포인터를 저장하고 다음 데이터를 읽는다.
command_done:
        INC    DE                       ; 04C4 13       매개변수 다음 바이트
        LD     (IX+$02),E               ; 04C5 dd7302
        LD     (IX+$03),D               ; 04C8 dd7203   포인터 저장
        JP     next_event               ; 04CB c3e003   다음 데이터 읽기

; 되풀이 명령($11-$18)의 진행 확인. 곡마다 카운터가 하나뿐이라 겹쳐 쓸 수 없다.
loop_check:
        LD     A,(IX+$0C)               ; 04CE dd7e0c   남은 횟수
        OR     A                        ; 04D1 b7
        JR     NZ,repeat_jump           ; 04D2 200e     남아 있으면 줄이고 되돌아감
        LD     A,(IX+$0D)               ; 04D4 dd7e0d   횟수는 0이지만 되풀이 표시가 남아 있으면
        OR     A                        ; 04D7 b7
        JR     NZ,loop_finished         ; 04D8 204d     되풀이를 마쳤음
        JP     song_command_jump        ; 04DA c30b04   처음 만난 되풀이: 횟수 설정

; ---- 명령 $11-$18 주소: 그 주소로 n번 되돌아간다 (구간은 모두 n + 1번 연주된다)
cmd_repeat1:
        LD     A,$01                    ; 04DD 3e01     1번
set_repeat:
        LD     (IX+$0D),A               ; 04DF dd770d   되풀이 중 표시
repeat_jump:
        DEC    A                        ; 04E2 3d       남은 횟수
        LD     (IX+$0C),A               ; 04E3 dd770c   이번 이동만큼 뺀 값
song_jump:
        LD     A,(DE)                   ; 04E6 1a       뒤따르는 주소로 곡 포인터를 옮김
        LD     (IX+$02),A               ; 04E7 dd7702
        INC    DE                       ; 04EA 13
        LD     A,(DE)                   ; 04EB 1a       상위 바이트
        LD     (IX+$03),A               ; 04EC dd7703
        JP     next_event               ; 04EF c3e003   옮긴 곳에서 계속

; ---- 명령 $12: 뒤따르는 주소로 2번 되돌아간다
cmd_repeat2:
        LD     A,$02                    ; 04F2 3e02     2번
        JR     set_repeat               ; 04F4 18e9

; ---- 명령 $13: 뒤따르는 주소로 3번 되돌아간다
cmd_repeat3:
        LD     A,$03                    ; 04F6 3e03     3번
        JR     set_repeat               ; 04F8 18e5

; ---- 명령 $14: 뒤따르는 주소로 4번 되돌아간다
cmd_repeat4:
        LD     A,$04                    ; 04FA 3e04     4번
        JR     set_repeat               ; 04FC 18e1

; ---- 명령 $15: 뒤따르는 주소로 5번 되돌아간다
cmd_repeat5:
        LD     A,$05                    ; 04FE 3e05     5번
        JR     set_repeat               ; 0500 18dd

; ---- 명령 $16: 뒤따르는 주소로 6번 되돌아간다
cmd_repeat6:
        LD     A,$06                    ; 0502 3e06     6번
        JR     set_repeat               ; 0504 18d9

; ---- 명령 $17: 뒤따르는 주소로 7번 되돌아간다
cmd_repeat7:
        LD     A,$07                    ; 0506 3e07     7번
        JR     set_repeat               ; 0508 18d5

; ---- 명령 $18: 뒤따르는 주소로 8번 되돌아간다
cmd_repeat8:
        LD     A,$08                    ; 050A 3e08     8번
        JR     set_repeat               ; 050C 18d1

; ---- 명령 $09 주소: 끝내기 요청(stop_request)이 없으면 그 주소로 이동한다. 끝없이 되풀이되는 곡에 쓴다.
cmd_jump_unless_stop:
        LD     A,(stop_request)         ; 050E 3a0d40   명령 $3F를 받았는지
        OR     A                        ; 0511 b7
        JR     Z,song_jump              ; 0512 28d2     요청 없음: 이동
        INC    DE                       ; 0514 13       주소를 건너뜀
        JR     command_done             ; 0515 18ad     곡을 계속 진행해 끝으로 간다

; ---- 명령 $03 n: 음색
cmd_timbre:
        LD     A,(DE)                   ; 0517 1a       매개변수 = 음색 번호
        LD     (IX+$0A),A               ; 0518 dd770a
        JR     command_done             ; 051B 18a7     다음 데이터로

; ---- 명령 $19: 곡 끝. 소리를 끄고 채널을 끝난 상태로 둔다.
cmd_end:LD     C,$9F                    ; 051D 0e9f
        CALL   set_volume               ; 051F cd1803   톤 음량 끔
        LD     (IX+$00),$FF             ; 0522 dd3600ff 다음 틱에 슬롯이 비워진다
        RET                             ; 0526 c9
loop_finished:
        XOR    A                        ; 0527 af       되풀이 표시를 지운다
        LD     (IX+$0D),A               ; 0528 dd770d   되풀이 끝
        INC    DE                       ; 052B 13       주소를 건너뜀
        JR     command_done             ; 052C 1896     곡을 계속 진행

; 음 번호 0: 톤 음색은 앞 음을 그대로 이어 가고, 잡음 음색은 소리를 끈다.
rest:   CALL   note_length              ; 052E cdb005   길이 계산
        LD     A,(IX+$0A)               ; 0531 dd7e0a   음색
        OR     A                        ; 0534 b7
        JP     Z,event_done             ; 0535 cac205   톤: 음량을 바꾸지 않음
        LD     (IX+$07),$9F             ; 0538 dd36079f 무음
        LD     C,$9F                    ; 053C 0e9f     톤 끔
        CALL   set_volume               ; 053E cd1803   톤
        LD     C,$9F                    ; 0541 0e9f     잡음 끔
        CALL   set_noise_volume         ; 0543 cd2e03   잡음
        JP     event_done               ; 0546 c3c205   길이만큼 기다린다

; 음표: 길이와 톤 주기를 정하고 시작 음량으로 소리를 낸다.
play_note:
        CALL   note_length              ; 0549 cdb005   길이 계산
        LD     A,(IX+$0A)               ; 054C dd7e0a   음색
        CP     $02                      ; 054F fe02
        JR     Z,play_pitched_noise     ; 0551 2833     음색 2는 전용 표
        LD     A,C                      ; 0553 79       데이터 바이트 다시
        AND    $1F                      ; 0554 e61f     음 번호
        DEC    A                        ; 0556 3d       음 번호는 1부터
        RLCA                            ; 0557 07
        LD     C,A                      ; 0558 4f
        LD     B,$00                    ; 0559 0600
        LD     L,(IX+$04)               ; 055B dd6e04   현재 조의 표
        LD     H,(IX+$05)               ; 055E dd6605
        ADD    HL,BC                    ; 0561 09       음 번호의 항목
        LD     C,(HL)                   ; 0562 4e       HL = 톤 주기
        INC    HL                       ; 0563 23
        LD     B,(HL)                   ; 0564 46
        LD     L,C                      ; 0565 69
        LD     H,B                      ; 0566 60
        LD     A,(IX+$0A)               ; 0567 dd7e0a
        CP     $01                      ; 056A fe01     음색 1
        JR     Z,play_drum_low          ; 056C 2835     표의 주기 대신 고정값을 쓴다
        CP     $03                      ; 056E fe03     음색 3
        JR     Z,play_drum_high         ; 0570 2836     표의 주기 대신 고정값을 쓴다
        LD     A,(IX+$09)               ; 0572 dd7e09   주기 어긋남 표시
        OR     A                        ; 0575 b7
        JR     NZ,detune                ; 0576 2035     주기를 1 낮춤
play_tone:
        CALL   set_tone                 ; 0578 cde002   톤 주기 쓰기
        LD     C,(IX+$06)               ; 057B dd4e06   이 채널의 시작 음량
        LD     (IX+$07),C               ; 057E dd7107   현재 음량 = 시작 음량
        CALL   set_volume               ; 0581 cd1803   소리 시작
        JR     event_done               ; 0584 183c     포인터 저장

; 잡음 음표: 톤 2의 주기가 잡음 높이를 정한다.
play_pitched_noise:
        LD     A,C                      ; 0586 79
        AND    $1F                      ; 0587 e61f     음 번호
        DEC    A                        ; 0589 3d
        LD     C,A                      ; 058A 4f
        LD     B,$00                    ; 058B 0600
        LD     HL,noise_pitch_tbl       ; 058D 21f206   잡음 높이 표
        ADD    HL,BC                    ; 0590 09       음 번호의 항목
        LD     C,(HL)                   ; 0591 4e
        LD     L,C                      ; 0592 69
        LD     H,$00                    ; 0593 2600     주기는 1바이트
play_noise:
        CALL   set_tone                 ; 0595 cde002   톤 2의 주기 = 잡음 클럭
        LD     C,(IX+$06)               ; 0598 dd4e06   시작 음량
        LD     (IX+$07),C               ; 059B dd7107   현재 음량으로
        CALL   set_noise_volume         ; 059E cd2e03   잡음 음량
        JR     event_done               ; 05A1 181f     포인터 저장
play_drum_low:
        LD     HL,$0018                 ; 05A3 211800   음색 1: 낮은 잡음
        JR     play_noise               ; 05A6 18ed     잡음으로 연주
play_drum_high:
        LD     HL,$0001                 ; 05A8 210100   음색 3: 가장 높은 잡음
        JR     play_noise               ; 05AB 18e8     잡음으로 연주
detune: DEC    HL                       ; 05AD 2b       주기 - 1 = 조금 높은 음
        JR     play_tone                ; 05AE 18c8     톤으로 연주

; ---- note_length: C의 비트 7-5(1-7)로 음 길이 1, 2, 4, ... 64칸을 구해 기록한다.
note_length:
        LD     A,C                      ; 05B0 79
        AND    $E0                      ; 05B1 e6e0     길이 비트
        RLCA                            ; 05B3 07       비트 7-5를 아래로
        RLCA                            ; 05B4 07
        RLCA                            ; 05B5 07
        LD     B,A                      ; 05B6 47       B = 1-7
        LD     A,$01                    ; 05B7 3e01     1칸부터
        JR     note_length_loop         ; 05B9 1801
note_length_shift:
        RLCA                            ; 05BB 07       두 배
note_length_loop:
        DJNZ   note_length_shift        ; 05BC 10fd     B - 1번 두 배
        LD     (IX+$00),A               ; 05BE dd7700   음의 남은 길이
        RET                             ; 05C1 c9
event_done:
        INC    DE                       ; 05C2 13       다음 데이터
        LD     (IX+$02),E               ; 05C3 dd7302   포인터 저장
        LD     (IX+$03),D               ; 05C6 dd7203
        RET                             ; 05C9 c9
