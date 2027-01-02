; sequencer.asm - $0357 부터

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
        LD     A,(IX+$00)               ; 0357 dd7e00
        CP     $FF                      ; 035A feff     이미 끝난 채널
        RET    Z                        ; 035C c8       A = $FF로 돌아가 슬롯을 비우게 한다
        CALL   channel_tick             ; 035D cd9503   한 틱 진행
        XOR    A                        ; 0360 af       0 = 계속
        RET                             ; 0361 c9

; 음색 2: 톤은 끄고 잡음 음량을 두 칸 걸러 한 단계씩 줄인다.
pitched_noise_decay:
        LD     C,$9F                    ; 0362 0e9f     톤 음량 끔
        CALL   set_volume               ; 0364 cd0b03   톤 채널은 소리 없이 잡음의 주파수만 제공한다
        BIT    1,(IX+$00)               ; 0367 ddcb004e 남은 길이의 비트 1이 0일 때만 감쇠
        JR     NZ,noise_note_tick       ; 036B 2010
        LD     A,(IX+$07)               ; 036D dd7e07
        ADD    A,$01                    ; 0370 c601     한 단계 작게
noise_decay_store:
        CP     $A0                      ; 0372 fea0     $9F(무음)를 넘으면 그대로
        JR     NC,noise_note_tick       ; 0374 3007
        LD     (IX+$07),A               ; 0376 dd7707   새 음량 기억
        LD     C,A                      ; 0379 4f
        CALL   set_noise_volume         ; 037A cd2103   잡음 음량
noise_note_tick:
        DEC    (IX+$00)                 ; 037D dd3500   음 길이 줄이기
        RET    NZ                       ; 0380 c0       아직 남음
        LD     C,$9F                    ; 0381 0e9f     음이 끝나면 잡음 끔
        CALL   set_noise_volume         ; 0383 cd2103   잡음 음량 끔
        JP     next_event               ; 0386 c3d303   다음 음으로

; 음색 1, 3: 타악기처럼 매 칸 두 단계씩 빠르게 줄인다.
drum_decay:
        LD     C,$9F                    ; 0389 0e9f     톤 음량 끔
        CALL   set_volume               ; 038B cd0b03   톤 채널은 끈다
        LD     A,(IX+$07)               ; 038E dd7e07
        ADD    A,$02                    ; 0391 c602     두 단계 작게
        JR     noise_decay_store        ; 0393 18dd     저장하고 출력

; ---- channel_tick: 틱 카운터가 0이 될 때마다 한 칸 진행한다. 감쇠 처리 뒤 음이 끝나면 다음 데이터를 읽는다.
channel_tick:
        DEC    (IX+$01)                 ; 0395 dd3501
        RET    NZ                       ; 0398 c0       아직 같은 칸
        LD     A,(IX+$0B)               ; 0399 dd7e0b   다음 칸의 틱 수
        LD     (IX+$01),A               ; 039C dd7701   틱 카운터를 다시 채움
        LD     A,(IX+$0A)               ; 039F dd7e0a   음색별 감쇠
        CP     $03                      ; 03A2 fe03
        JR     Z,drum_decay             ; 03A4 28e3     음색 3: 타악기
        CP     $02                      ; 03A6 fe02
        JR     Z,pitched_noise_decay    ; 03A8 28b8     음색 2: 음높이 있는 잡음
        CP     $01                      ; 03AA fe01
        JR     Z,drum_decay             ; 03AC 28db     음색 1: 타악기
        LD     A,(IX+$08)               ; 03AE dd7e08   여기부터 톤 음색
        CP     $01                      ; 03B1 fe01     감쇠 방식 1 = 줄이지 않음
        JR     Z,tone_note_tick         ; 03B3 281a
        CP     $02                      ; 03B5 fe02     감쇠 방식 2 = 매 칸
        JR     Z,tone_decay             ; 03B7 2806     감쇠 방식 2는 바로 감쇠
        BIT    0,(IX+$00)               ; 03B9 ddcb0046 감쇠 방식 0 = 한 칸 걸러
        JR     NZ,tone_note_tick        ; 03BD 2010     홀수 칸에서는 줄이지 않음
tone_decay:
        LD     A,(IX+$07)               ; 03BF dd7e07
        ADD    A,$01                    ; 03C2 c601     한 단계 작게
        CP     $A0                      ; 03C4 fea0     무음이면 그만
        JR     NC,tone_note_tick        ; 03C6 3007
        LD     (IX+$07),A               ; 03C8 dd7707   새 음량 기억
        LD     C,A                      ; 03CB 4f
        CALL   set_volume               ; 03CC cd0b03   톤 음량
tone_note_tick:
        DEC    (IX+$00)                 ; 03CF dd3500   음 길이 줄이기
        RET    NZ                       ; 03D2 c0       아직 남음

; 다음 곡 데이터를 읽는다. 명령이면 처리한 뒤 여기로 돌아오고, 음표면 소리를 내고 끝난다.
next_event:
        LD     E,(IX+$02)               ; 03D3 dd5e02   DE = 곡 데이터 포인터
        LD     D,(IX+$03)               ; 03D6 dd5603
        LD     A,(DE)                   ; 03D9 1a       곡 데이터 한 바이트
        LD     C,A                      ; 03DA 4f
        AND    $1F                      ; 03DB e61f     음 번호 0
        JP     Z,rest                   ; 03DD ca1b05   이음 또는 쉼
        LD     A,C                      ; 03E0 79
        CP     $20                      ; 03E1 fe20     $20 미만이면 명령
        JP     NC,play_note             ; 03E3 d23605   $21 이상 = 음표
        INC    DE                       ; 03E6 13       DE = 매개변수
        DEC    A                        ; 03E7 3d       명령 1부터
        ADD    A,A                      ; 03E8 87       표 색인 (2바이트씩)
        LD     C,A                      ; 03E9 4f
        LD     B,$00                    ; 03EA 0600
        LD     HL,song_command_tbl      ; 03EC 21ff03   명령 처리 표
        ADD    HL,BC                    ; 03EF 09       명령 표의 항목
        LD     C,(HL)                   ; 03F0 4e       처리 루틴 주소
        INC    HL                       ; 03F1 23
        LD     B,(HL)                   ; 03F2 46
        LD     L,C                      ; 03F3 69
        LD     H,B                      ; 03F4 60
        CP     $30                      ; 03F5 fe30     $19 (곡 끝)
        JR     Z,song_command_jump      ; 03F7 2805
        CP     $20                      ; 03F9 fe20     $11-$18
        JP     NC,loop_check            ; 03FB d2bb04   되풀이 명령은 진행 상태를 먼저 본다
song_command_jump:
        JP     (HL)                     ; 03FE e9       명령 처리 루틴으로

; 곡 데이터 명령 $01-$19의 처리 루틴
song_command_tbl:
        DW     cmd_key                  ; 03FF
        DW     cmd_tempo                ; 0401
        DW     cmd_timbre               ; 0403
        DW     cmd_decay1               ; 0405
        DW     cmd_decay0               ; 0407
        DW     cmd_decay2               ; 0409
        DW     cmd_detune_on            ; 040B
        DW     cmd_detune_off           ; 040D
        DW     cmd_jump_unless_stop     ; 040F
        DW     cmd_vol5                 ; 0411
        DW     cmd_vol4                 ; 0413
        DW     cmd_vol3                 ; 0415
        DW     cmd_vol2                 ; 0417
        DW     cmd_vol1                 ; 0419
        DW     cmd_vol0                 ; 041B
        DW     cmd_vol15                ; 041D
        DW     cmd_repeat1              ; 041F
        DW     cmd_repeat2              ; 0421
        DW     cmd_repeat3              ; 0423
        DW     cmd_repeat4              ; 0425
        DW     cmd_repeat5              ; 0427
        DW     cmd_repeat6              ; 0429
        DW     cmd_repeat7              ; 042B
        DW     cmd_repeat8              ; 042D
        DW     cmd_end                  ; 042F

; ---- 명령 $01 n: 조(음높이 표)를 고른다. $20 = 지금보다 4 올림, $21 = 4 내림.
cmd_key:LD     A,(DE)                   ; 0431 1a
        CP     $20                      ; 0432 fe20
        JR     Z,key_up4                ; 0434 2822     $20 = 조 올림
        CP     $21                      ; 0436 fe21
        JR     Z,key_down4              ; 0438 2825     $21 = 조 내림
set_key:LD     (IX+$0E),A               ; 043A dd770e   현재 번호 기억
        LD     C,A                      ; 043D 4f
        SLA    C                        ; 043E cb21     2바이트씩
        LD     B,$00                    ; 0440 0600
        LD     A,(cur_slot)             ; 0442 3a0c40   칩마다 클럭이 두 배 차이라 표가 다르다
        CP     $04                      ; 0445 fe04     슬롯 4 이상이면 sn1
        JR     C,key_tbl_sn2            ; 0447 381d     슬롯 1-3 (sn2)
        LD     HL,key_table_sn1         ; 0449 21b705   슬롯 4-6 (sn1)
set_key_ptr:
        ADD    HL,BC                    ; 044C 09
        LD     C,(HL)                   ; 044D 4e       표 포인터를 읽어
        INC    HL                       ; 044E 23
        LD     B,(HL)                   ; 044F 46
        LD     (IX+$04),C               ; 0450 dd7104   채널 기록에 저장
        LD     (IX+$05),B               ; 0453 dd7005   표 포인터 상위 바이트
        JR     command_done             ; 0456 1859     다음 데이터로
key_up4:LD     A,(IX+$0E)               ; 0458 dd7e0e   현재 조 번호
        ADD    A,$04                    ; 045B c604     표 번호 +4
        JR     set_key                  ; 045D 18db
key_down4:
        LD     A,(IX+$0E)               ; 045F dd7e0e   현재 조 번호
        ADD    A,$FC                    ; 0462 c6fc     표 번호 -4
        JR     set_key                  ; 0464 18d4
key_tbl_sn2:
        LD     HL,key_table_sn2         ; 0466 21d105   sn2의 조 표
        JR     set_key_ptr              ; 0469 18e1     표에서 포인터를 꺼낸다

; ---- 명령 $02 n: 한 칸의 틱 수(빠르기)
cmd_tempo:
        LD     A,(DE)                   ; 046B 1a       매개변수 = 틱 수
        LD     (IX+$0B),A               ; 046C dd770b   다시 채울 값
        LD     (IX+$01),A               ; 046F dd7701   지금 카운터
        JR     command_done             ; 0472 183d

; ---- 명령 $04-$06: 감쇠 방식 1(없음), 0(한 칸 걸러), 2(매 칸)
cmd_decay1:
        LD     A,$01                    ; 0474 3e01     1 = 감쇠 없음
set_decay:
        LD     (IX+$08),A               ; 0476 dd7708   감쇠 방식 저장
        DEC    DE                       ; 0479 1b       매개변수가 없으므로 포인터를 되돌림
        JR     command_done             ; 047A 1835

; ---- 명령 $05: 감쇠 방식 0 (한 칸 걸러 한 단계)
cmd_decay0:
        LD     A,$00                    ; 047C 3e00     0 = 한 칸 걸러 감쇠
        JR     set_decay                ; 047E 18f6

; ---- 명령 $06: 감쇠 방식 2 (매 칸 한 단계)
cmd_decay2:
        LD     A,$02                    ; 0480 3e02     2 = 매 칸 감쇠
        JR     set_decay                ; 0482 18f2

; ---- 명령 $07/$08: 톤 주기를 1 낮춰 다른 채널과 음을 살짝 어긋나게 한다 / 끈다
cmd_detune_on:
        LD     A,$01                    ; 0484 3e01     1 = 주기를 1 낮춤
set_detune:
        LD     (IX+$09),A               ; 0486 dd7709   표시 저장
        DEC    DE                       ; 0489 1b       매개변수 없음
        JR     command_done             ; 048A 1825

; ---- 명령 $08: 주기 어긋남을 끈다
cmd_detune_off:
        LD     A,$00                    ; 048C 3e00     0 = 원래 주기
        JR     set_detune               ; 048E 18f6

; ---- 명령 $0A-$10: 음표의 시작 음량 (감쇠 5, 4, 3, 2, 1, 0, 무음)
cmd_vol15:
        LD     A,$9F                    ; 0490 3e9f     무음
        JR     set_volume_param         ; 0492 1816

; ---- 명령 $0F: 시작 음량 = 감쇠 0
cmd_vol0:
        LD     A,$90                    ; 0494 3e90     최대 음량
        JR     set_volume_param         ; 0496 1812

; ---- 명령 $0E: 시작 음량 = 감쇠 1
cmd_vol1:
        LD     A,$91                    ; 0498 3e91     감쇠 1
        JR     set_volume_param         ; 049A 180e

; ---- 명령 $0D: 시작 음량 = 감쇠 2
cmd_vol2:
        LD     A,$92                    ; 049C 3e92     감쇠 2
        JR     set_volume_param         ; 049E 180a

; ---- 명령 $0C: 시작 음량 = 감쇠 3
cmd_vol3:
        LD     A,$93                    ; 04A0 3e93     감쇠 3
        JR     set_volume_param         ; 04A2 1806

; ---- 명령 $0B: 시작 음량 = 감쇠 4
cmd_vol4:
        LD     A,$94                    ; 04A4 3e94     감쇠 4
        JR     set_volume_param         ; 04A6 1802

; ---- 명령 $0A: 시작 음량 = 감쇠 5
cmd_vol5:
        LD     A,$95                    ; 04A8 3e95     감쇠 5
set_volume_param:
        LD     (IX+$06),A               ; 04AA dd7706   음표마다 이 음량으로 시작
        LD     (IX+$07),A               ; 04AD dd7707   현재 음량에도 반영
        DEC    DE                       ; 04B0 1b       매개변수 없음

; 명령 처리 끝: 포인터를 저장하고 다음 데이터를 읽는다.
command_done:
        INC    DE                       ; 04B1 13       매개변수 다음 바이트
        LD     (IX+$02),E               ; 04B2 dd7302
        LD     (IX+$03),D               ; 04B5 dd7203   포인터 저장
        JP     next_event               ; 04B8 c3d303   다음 데이터 읽기

; 되풀이 명령($11-$18)의 진행 확인. 곡마다 카운터가 하나뿐이라 겹쳐 쓸 수 없다.
loop_check:
        LD     A,(IX+$0C)               ; 04BB dd7e0c   남은 횟수
        OR     A                        ; 04BE b7
        JR     NZ,repeat_jump           ; 04BF 200e     남아 있으면 줄이고 되돌아감
        LD     A,(IX+$0D)               ; 04C1 dd7e0d   횟수는 0이지만 되풀이 표시가 남아 있으면
        OR     A                        ; 04C4 b7
        JR     NZ,loop_finished         ; 04C5 204d     되풀이를 마쳤음
        JP     song_command_jump        ; 04C7 c3fe03   처음 만난 되풀이: 횟수 설정

; ---- 명령 $11-$18 주소: 그 주소로 n번 되돌아간다 (구간은 모두 n + 1번 연주된다)
cmd_repeat1:
        LD     A,$01                    ; 04CA 3e01     1번
set_repeat:
        LD     (IX+$0D),A               ; 04CC dd770d   되풀이 중 표시
repeat_jump:
        DEC    A                        ; 04CF 3d       남은 횟수
        LD     (IX+$0C),A               ; 04D0 dd770c   이번 이동만큼 뺀 값
song_jump:
        LD     A,(DE)                   ; 04D3 1a       뒤따르는 주소로 곡 포인터를 옮김
        LD     (IX+$02),A               ; 04D4 dd7702
        INC    DE                       ; 04D7 13
        LD     A,(DE)                   ; 04D8 1a       상위 바이트
        LD     (IX+$03),A               ; 04D9 dd7703
        JP     next_event               ; 04DC c3d303   옮긴 곳에서 계속

; ---- 명령 $12: 뒤따르는 주소로 2번 되돌아간다
cmd_repeat2:
        LD     A,$02                    ; 04DF 3e02     2번
        JR     set_repeat               ; 04E1 18e9

; ---- 명령 $13: 뒤따르는 주소로 3번 되돌아간다
cmd_repeat3:
        LD     A,$03                    ; 04E3 3e03     3번
        JR     set_repeat               ; 04E5 18e5

; ---- 명령 $14: 뒤따르는 주소로 4번 되돌아간다
cmd_repeat4:
        LD     A,$04                    ; 04E7 3e04     4번
        JR     set_repeat               ; 04E9 18e1

; ---- 명령 $15: 뒤따르는 주소로 5번 되돌아간다
cmd_repeat5:
        LD     A,$05                    ; 04EB 3e05     5번
        JR     set_repeat               ; 04ED 18dd

; ---- 명령 $16: 뒤따르는 주소로 6번 되돌아간다
cmd_repeat6:
        LD     A,$06                    ; 04EF 3e06     6번
        JR     set_repeat               ; 04F1 18d9

; ---- 명령 $17: 뒤따르는 주소로 7번 되돌아간다
cmd_repeat7:
        LD     A,$07                    ; 04F3 3e07     7번
        JR     set_repeat               ; 04F5 18d5

; ---- 명령 $18: 뒤따르는 주소로 8번 되돌아간다
cmd_repeat8:
        LD     A,$08                    ; 04F7 3e08     8번
        JR     set_repeat               ; 04F9 18d1

; ---- 명령 $09 주소: 끝내기 요청(stop_request)이 없으면 그 주소로 이동한다. 끝없이 되풀이되는 곡에 쓴다.
cmd_jump_unless_stop:
        LD     A,(stop_request)         ; 04FB 3a0d40   명령 $3F를 받았는지
        OR     A                        ; 04FE b7
        JR     Z,song_jump              ; 04FF 28d2     요청 없음: 이동
        INC    DE                       ; 0501 13       주소를 건너뜀
        JR     command_done             ; 0502 18ad     곡을 계속 진행해 끝으로 간다

; ---- 명령 $03 n: 음색
cmd_timbre:
        LD     A,(DE)                   ; 0504 1a       매개변수 = 음색 번호
        LD     (IX+$0A),A               ; 0505 dd770a
        JR     command_done             ; 0508 18a7     다음 데이터로

; ---- 명령 $19: 곡 끝. 소리를 끄고 채널을 끝난 상태로 둔다.
cmd_end:LD     C,$9F                    ; 050A 0e9f
        CALL   set_volume               ; 050C cd0b03   톤 음량 끔
        LD     (IX+$00),$FF             ; 050F dd3600ff 다음 틱에 슬롯이 비워진다
        RET                             ; 0513 c9
loop_finished:
        XOR    A                        ; 0514 af       되풀이 표시를 지운다
        LD     (IX+$0D),A               ; 0515 dd770d   되풀이 끝
        INC    DE                       ; 0518 13       주소를 건너뜀
        JR     command_done             ; 0519 1896     곡을 계속 진행

; 음 번호 0: 톤 음색은 앞 음을 그대로 이어 가고, 잡음 음색은 소리를 끈다.
rest:   CALL   note_length              ; 051B cd9d05   길이 계산
        LD     A,(IX+$0A)               ; 051E dd7e0a   음색
        OR     A                        ; 0521 b7
        JP     Z,event_done             ; 0522 caaf05   톤: 음량을 바꾸지 않음
        LD     (IX+$07),$9F             ; 0525 dd36079f 무음
        LD     C,$9F                    ; 0529 0e9f     톤 끔
        CALL   set_volume               ; 052B cd0b03   톤
        LD     C,$9F                    ; 052E 0e9f     잡음 끔
        CALL   set_noise_volume         ; 0530 cd2103   잡음
        JP     event_done               ; 0533 c3af05   길이만큼 기다린다

; 음표: 길이와 톤 주기를 정하고 시작 음량으로 소리를 낸다.
play_note:
        CALL   note_length              ; 0536 cd9d05   길이 계산
        LD     A,(IX+$0A)               ; 0539 dd7e0a   음색
        CP     $02                      ; 053C fe02
        JR     Z,play_pitched_noise     ; 053E 2833     음색 2는 전용 표
        LD     A,C                      ; 0540 79       데이터 바이트 다시
        AND    $1F                      ; 0541 e61f     음 번호
        DEC    A                        ; 0543 3d       음 번호는 1부터
        RLCA                            ; 0544 07
        LD     C,A                      ; 0545 4f
        LD     B,$00                    ; 0546 0600
        LD     L,(IX+$04)               ; 0548 dd6e04   현재 조의 표
        LD     H,(IX+$05)               ; 054B dd6605
        ADD    HL,BC                    ; 054E 09       음 번호의 항목
        LD     C,(HL)                   ; 054F 4e       HL = 톤 주기
        INC    HL                       ; 0550 23
        LD     B,(HL)                   ; 0551 46
        LD     L,C                      ; 0552 69
        LD     H,B                      ; 0553 60
        LD     A,(IX+$0A)               ; 0554 dd7e0a
        CP     $01                      ; 0557 fe01     음색 1
        JR     Z,play_drum_low          ; 0559 2835     표의 주기 대신 고정값을 쓴다
        CP     $03                      ; 055B fe03     음색 3
        JR     Z,play_drum_high         ; 055D 2836     표의 주기 대신 고정값을 쓴다
        LD     A,(IX+$09)               ; 055F dd7e09   주기 어긋남 표시
        OR     A                        ; 0562 b7
        JR     NZ,detune                ; 0563 2035     주기를 1 낮춤
play_tone:
        CALL   set_tone                 ; 0565 cdd302   톤 주기 쓰기
        LD     C,(IX+$06)               ; 0568 dd4e06   이 채널의 시작 음량
        LD     (IX+$07),C               ; 056B dd7107   현재 음량 = 시작 음량
        CALL   set_volume               ; 056E cd0b03   소리 시작
        JR     event_done               ; 0571 183c     포인터 저장

; 잡음 음표: 톤 2의 주기가 잡음 높이를 정한다.
play_pitched_noise:
        LD     A,C                      ; 0573 79
        AND    $1F                      ; 0574 e61f     음 번호
        DEC    A                        ; 0576 3d
        LD     C,A                      ; 0577 4f
        LD     B,$00                    ; 0578 0600
        LD     HL,noise_pitch_tbl       ; 057A 21df06   잡음 높이 표
        ADD    HL,BC                    ; 057D 09       음 번호의 항목
        LD     C,(HL)                   ; 057E 4e
        LD     L,C                      ; 057F 69
        LD     H,$00                    ; 0580 2600     주기는 1바이트
play_noise:
        CALL   set_tone                 ; 0582 cdd302   톤 2의 주기 = 잡음 클럭
        LD     C,(IX+$06)               ; 0585 dd4e06   시작 음량
        LD     (IX+$07),C               ; 0588 dd7107   현재 음량으로
        CALL   set_noise_volume         ; 058B cd2103   잡음 음량
        JR     event_done               ; 058E 181f     포인터 저장
play_drum_low:
        LD     HL,$0018                 ; 0590 211800   음색 1: 낮은 잡음
        JR     play_noise               ; 0593 18ed     잡음으로 연주
play_drum_high:
        LD     HL,$0001                 ; 0595 210100   음색 3: 가장 높은 잡음
        JR     play_noise               ; 0598 18e8     잡음으로 연주
detune: DEC    HL                       ; 059A 2b       주기 - 1 = 조금 높은 음
        JR     play_tone                ; 059B 18c8     톤으로 연주

; ---- note_length: C의 비트 7-5(1-7)로 음 길이 1, 2, 4, ... 64칸을 구해 기록한다.
note_length:
        LD     A,C                      ; 059D 79
        AND    $E0                      ; 059E e6e0     길이 비트
        RLCA                            ; 05A0 07       비트 7-5를 아래로
        RLCA                            ; 05A1 07
        RLCA                            ; 05A2 07
        LD     B,A                      ; 05A3 47       B = 1-7
        LD     A,$01                    ; 05A4 3e01     1칸부터
        JR     note_length_loop         ; 05A6 1801
note_length_shift:
        RLCA                            ; 05A8 07       두 배
note_length_loop:
        DJNZ   note_length_shift        ; 05A9 10fd     B - 1번 두 배
        LD     (IX+$00),A               ; 05AB dd7700   음의 남은 길이
        RET                             ; 05AE c9
event_done:
        INC    DE                       ; 05AF 13       다음 데이터
        LD     (IX+$02),E               ; 05B0 dd7302   포인터 저장
        LD     (IX+$03),D               ; 05B3 dd7203
        RET                             ; 05B6 c9
