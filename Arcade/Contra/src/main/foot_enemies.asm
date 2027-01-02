* foot_enemies - 시작 주소 $A3A8
* 보병(적 병사) 공통 처리: 상태, 이동, 발밑 검사.

* 보병 10 개를 실행한다(X = $1660, 각 $48 바이트 = $18 짜리 스프라이트 부분 3개: 상태 바이트 -$10/+8/+$20, 코드 -8/+$10/+$28, 속성 +3/+$1B/+$33,
* x -$0C/+$0C/+$24, y -$0A/+$0E/+$26). 그 밖의 필드: -3 방향($80 오른쪽, 4 왼쪽, 하위 3비트 = 겨눈 섹터), +9 표적(플레이어 기록), +$2E 내구력.
* 핸들러는 B = 상태 -$0E 를 받는다. 상태 -1 = 방금 죽음, -2 = 죽는 중. 이 둘의 항목은 각 상태 표 앞에 있다.
foe_run_all
        JSR    penalty_shots            ; A3A8 bdb73f  종류 -1 탄을 한 번 더(이 프레임의 두 번째 호출)
        LDA    #$06                     ; A3AB 8606
        STA    IO_BANKSWITCH            ; A3AD b77000
        JSR    boss_update              ; A3B0 bd6684  $1D50 의 물체(뱅크 6)
        LDX    #soldiers                ; A3B3 8e1660
        LDA    #$0A                     ; A3B6 860a  기록 10개
        STA    <tmp58                   ; A3B8 9758
loc_A3BA
        LDA    <<-$10,X                 ; A3BA a610
        BEQ    loc_A3D7                 ; A3BC 2719  비어 있음
        LDA    <<-$0A,X                 ; A3BE a616  지난 프레임의 부분 1 y를 보관
        STA    <<$0B,X                  ; A3C0 a70b
        LDA    <<$0E,X                  ; A3C2 a60e  부분 2도 같음
        STA    <$1E,X                   ; A3C4 a7881e
        LDA    <$26,X                   ; A3C7 a68826  그리고 부분 3
        STA    <$36,X                   ; A3CA a78836
        LDU    #foe_type_table          ; A3CD cea494
        LDD    <<-$0F,X                 ; A3D0 ec11  A = 종류, B = 상태
        LSLA                            ; A3D2 48
        JSR    [A,U]                    ; A3D3 add6  종류별 핸들러
        BSR    foe_after_move           ; A3D5 8d08  스크롤, 부분 배치, 경계에서 제거
loc_A3D7
        LEAX   <$48,X                   ; A3D7 308848
        DEC    <tmp58                   ; A3DA 0a58
        BNE    loc_A3BA                 ; A3DC 26dc
        RTS                             ; A3DE 39

* 스크롤을 따라가고, 부분 2와 3을 부분 1 옆에 놓은 뒤 스테이지 종류별로 경계 검사
foe_after_move
        JSR    obj_follow_scroll        ; A3DF bda140
        LDA    <<-$0F,X                 ; A3E2 a611
        CMPA   #$0D                     ; A3E4 810d  종류 $0D 는 배치할 부분이 없다
        BEQ    loc_A3F0                 ; A3E6 2708
        LDA    #$0A                     ; A3E8 860a
        STA    IO_BANKSWITCH            ; A3EA b77000
        JSR    comp_place               ; A3ED bd7496  스크립트 유형(+4)별 부분 위치
loc_A3F0
        LDA    <stage_type              ; A3F0 96d4
        LSLA                            ; A3F2 48
        LDU    #foe_border_table        ; A3F3 cea488
        JMP    [A,U]                    ; A3F6 6ed6  스테이지 유형별

* 스테이지 종류 0, 3, 4, 5: y = $E0 아래나 옆에서 제거
foe_border_x_y
        LDA    <<-$0A,X                 ; A3F8 a616
        CMPA   #$E0                     ; A3FA 81e0
        BHI    foe_free                 ; A3FC 2214  y가 화면 밖

* 옆 경계: 상태 바이트의 b7 이 0 = 아직 바깥, x가 $F3 에 이르면 1이 된다. 그 뒤에는 x = $EE-$F2 에서 제거.
* b7 이 1인 종류는 x = $EA-$F6 에서 제거
foe_border_x
        LDA    <<-$0C,X                 ; A3FE a614
        LDB    <<-$10,X                 ; A400 e610
        BEQ    loc_A425                 ; A402 2721  이미 비어 있음
        BPL    foe_entering             ; A404 2a15  b7 이 0: 아직 들어오지 않음
        LDB    <<-$0F,X                 ; A406 e611
        BMI    foe_border_wide          ; A408 2b1c  종류 $80 이상
        CMPA   #$EE                     ; A40A 81ee  화면 바깥의 틈, $EE-$F2
        BCS    loc_A425                 ; A40C 2517
        CMPA   #$F2                     ; A40E 81f2
        BHI    loc_A425                 ; A410 2213

* 기록을 비운다: 세 부분 모두 상태 바이트 0
foe_free
        CLRA                            ; A412 4f

* 상태 바이트 A를 스프라이트 부분 셋에 모두 쓴다
foe_set_status
        STA    <<-$10,X                 ; A413 a710  부분 1
        STA    <<8,X                    ; A415 a708  부분 2
        STA    <$20,X                   ; A417 a78820  부분 3
        RTS                             ; A41A 39
foe_entering
        CMPA   #$F3                     ; A41B 81f3
        BCS    loc_A425                 ; A41D 2506  아직 가장자리에 닿지 않음
        LDA    <<-$10,X                 ; A41F a610
        ORA    #$80                     ; A421 8a80  b7: 이제부터 활성
        STA    <<-$10,X                 ; A423 a710
loc_A425
        RTS                             ; A425 39
foe_border_wide
        LDB    <<-$0C,X                 ; A426 e614  실행되지 않음: b7 이 1인 종류가 없다
        SUBB   #$F0                     ; A428 c0f0
        ADDB   #$06                     ; A42A cb06  x - $F0 + 6 이 $0D 미만: x = $EA-$F6
        CMPB   #$0D                     ; A42C c10d
        BCS    foe_free                 ; A42E 25e2  제거
        RTS                             ; A430 39

* 스테이지 종류 1과 2(y 스크롤): y는 9비트, 비트 8 = 속성의 b0. 남기는 범위: 0-$DF 와 $1E0-$1FF (화면 위 32 픽셀).
foe_border_scroll_y
        BSR    foe_border_x             ; A431 8dcb  옆 경계 먼저
        PSHS   X                        ; A433 3410
        BSR    foe_update_y_bit8        ; A435 8d17  모든 부분에서 y의 비트 8을 갱신
        PULS   X                        ; A437 3510
        LDB    <<-$0A,X                 ; A439 e616
        LDA    <<3,X                    ; A43B a603
        LSRA                            ; A43D 44
        BCS    loc_A447                 ; A43E 2507  비트 8이 1: 화면보다 위
        CMPB   #$E0                     ; A440 c1e0
        BCS    loc_A44D                 ; A442 2509  0-$DF: 보임
        JMP    foe_free                 ; A444 7ea412  아래로 벗어남
loc_A447
        CMPB   #$E0                     ; A447 c1e0
        LBCS   foe_free                 ; A449 1025ffc5  위로 32 픽셀 넘게 벗어남
loc_A44D
        RTS                             ; A44D 39

* 세 부분의 y 비트 8; tmp54 = "위에서 왔다"고 보는 이전 y의 최솟값
foe_update_y_bit8
        LDA    <<$0B,X                  ; A44E a60b  부분 1의 이전 y
        LDB    #$D0                     ; A450 c6d0
        STB    <tmp54                   ; A452 d754
        BSR    foe_part_y_bit8          ; A454 8d14
        LEAX   <$18,X                   ; A456 308818
        LDA    <<6,X                    ; A459 a606  +$18+6 = +$1E: 부분 2의 이전 y
        LDB    #$E0                     ; A45B c6e0
        STB    <tmp54                   ; A45D d754
        BSR    foe_part_y_bit8          ; A45F 8d09
        LEAX   <$18,X                   ; A461 308818
        LDA    <<6,X                    ; A464 a606  +$36: 부분 3의 이전 y
        LDB    #$E0                     ; A466 c6e0
        STB    <tmp54                   ; A468 d754

* 한 부분. 입력: A = 이전 y, tmp54 = 한계, X = 부분
foe_part_y_bit8
        BITA   #$F8                     ; A46A 85f8
        BNE    loc_A479                 ; A46C 260b  이전 y가 0-7이 아니었음
        LDB    <<-$0A,X                 ; A46E e616
        BPL    loc_A479                 ; A470 2a07  새 y도 여전히 작다
        LDA    <<3,X                    ; A472 a603
        ORA    #$01                     ; A474 8a01  꼭대기를 넘어감: 비트 8 = 1
        STA    <<3,X                    ; A476 a703
        RTS                             ; A478 39
loc_A479
        CMPA   <tmp54                   ; A479 9154
        BCS    loc_A487                 ; A47B 250a  이전 y가 중간에 있었음
        LDB    <<-$0A,X                 ; A47D e616
        BMI    loc_A487                 ; A47F 2b06  꼭대기를 지나지 않음
        LDA    <<3,X                    ; A481 a603
        ANDA   #$FE                     ; A483 84fe  꼭대기로 들어옴: 비트 8 = 0
        STA    <<3,X                    ; A485 a703
loc_A487
        RTS                             ; A487 39

* 인덱스 = stage_type
foe_border_table
        FDB    foe_border_x_y           ; A488
        FDB    foe_border_scroll_y      ; A48A
        FDB    foe_border_scroll_y      ; A48C
        FDB    foe_border_x_y           ; A48E
        FDB    foe_border_x_y           ; A490
        FDB    foe_border_x_y           ; A492

* 인덱스 = 보병 종류 -$0F (0-$21). $AD99 = 빈 핸들러. 만들어지지 않음: 5, 6, 9, $0D, $0F, $10, $18-$1F
foe_type_table
        FDB    foe0_runner              ; A494
        FDB    foe1_low_shooter         ; A496
        FDB    foe2_shooter             ; A498
        FDB    foe3_aimer               ; A49A
        FDB    foe4_leaper              ; A49C
        FDB    foe5_none                ; A49E
        FDB    foe6_none                ; A4A0
        FDB    foe7_lobber              ; A4A2
        FDB    foe8_dropper             ; A4A4
        FDB    foe9_none                ; A4A6
        FDB    foeA_popup               ; A4A8
        FDB    foeB_thrower             ; A4AA
        FDB    foeC_shielded            ; A4AC
        FDB    foe_none                 ; A4AE
        FDB    foeA_popup               ; A4B0
        FDB    foe_none                 ; A4B2
        FDB    foe10_edge_stopper       ; A4B4
        FDB    foe11_lobber_once        ; A4B6
        FDB    foe12_passenger          ; A4B8
        FDB    foe13_passenger          ; A4BA
        FDB    foe14_carrier            ; A4BC
        FDB    foe15_carrier            ; A4BE
        FDB    foe16_far                ; A4C0
        FDB    foe17_far                ; A4C2
        FDB    foe_none                 ; A4C4
        FDB    foe_none                 ; A4C6
        FDB    foe_none                 ; A4C8
        FDB    foe_none                 ; A4CA
        FDB    foe_none                 ; A4CC
        FDB    foe_none                 ; A4CE
        FDB    foe_none                 ; A4D0
        FDB    foe_none                 ; A4D2
        FDB    foe20_diver              ; A4D4
        FDB    foe21_three_shots        ; A4D6

* 종류 $16: 핸들러는 뱅크 6. 관찰: 스테이지 6 시작에서 비행 기계에서 뛰어내리는 병사(b6:6E72)
foe16_far
        LDA    #$06                     ; A4D8 8606
        STA    IO_BANKSWITCH            ; A4DA b77000
        JMP    lander_update            ; A4DD 7e6f8a  뱅크 6에서 실행

* 종류 $17: 핸들러는 뱅크 6. 관찰: 같은 기계에서 땅 위 높이 날아 나오는 병사(b6:6F4B)
foe17_far
        LDA    #$06                     ; A4E0 8606
        STA    IO_BANKSWITCH            ; A4E2 b77000
        JMP    diver_update             ; A4E5 7e7016  뱅크 6에서 실행

* 종류 0: 달리고, 바닥이 끝나면 점프하며, 쏘지 않는다. 관찰: 배낭을 멘 달리는 병사, 스테이지 0, 3, 6
foe0_runner
        LDU    #foe0_states             ; A4E8 cea4f2
        LSLB                            ; A4EB 58
        JMP    [B,U]                    ; A4EC 6ed5  B = 상태, -1과 -2는 앞의 두 워드를 쓴다
        FDB    foe_dying                ; A4EE  상태 -2
        FDB    foe_die_start            ; A4F0  상태 -1

* 0 시작, 1 달리기
foe0_states
        FDB    foe_start_run            ; A4F2
        FDB    foe_run                  ; A4F4

* 방향 -3 으로 달리기 시작: 속도, 상태 바이트, 스크립트; 다음 상태, 하위 상태 0
foe_start_run
        LDD    #$00E0                   ; A4F6 cc00e0  오른쪽으로 프레임당 +0.875 픽셀
        TST    <<-3,X                   ; A4F9 6d1d
        BMI    loc_A500                 ; A4FB 2b03  오른쪽을 봄
        LDD    #$FEC0                   ; A4FD ccfec0  왼쪽으로 -1.25
loc_A500
        STD    <<-2,X                   ; A500 ed1e
        LDD    #$0000                   ; A502 cc0000
        STD    ,X                       ; A505 ed84  y 속도 없음
        LDA    #$C1                     ; A507 86c1  $C1: 표시됨, 맞을 수 있음
        JSR    foe_set_status           ; A509 bda413
        LDU    #foe_run_script          ; A50C ce6f5c  달리기 스크립트
        JSR    script_set               ; A50F bdbe31
        BSR    foe_init_y_bit8          ; A512 8d05  y의 비트 8
        INC    <<-$0E,X                 ; A514 6c12  다음 상태
        CLR    <<-$0D,X                 ; A516 6f13
        RTS                             ; A518 39

* 모든 부분의 y 비트 8을 정한다: y >= $E0 이면 1(화면 위에서 시작). X는 유지.
foe_init_y_bit8
        PSHS   X                        ; A519 3410
        BSR    foe_init_y_bit8_parts    ; A51B 8d03
        PULS   X                        ; A51D 3510
        RTS                             ; A51F 39

* 부분 1, 2, 3 차례로. X는 변경됨
foe_init_y_bit8_parts
        BSR    foe_init_y_bit8_b        ; A520 8d17
        LEAX   <$18,X                   ; A522 308818
        BSR    foe_init_y_bit8_a        ; A525 8d03
        LEAX   <$18,X                   ; A527 308818

foe_init_y_bit8_a
        LDB    <<3,X                    ; A52A e603
        ANDB   #$FE                     ; A52C c4fe
        LDA    <<-$0A,X                 ; A52E a616
        CMPA   #$E0                     ; A530 81e0  아래쪽 끝 = 화면보다 위
        BCS    loc_A536                 ; A532 2502
        ORB    #$01                     ; A534 ca01  y의 비트 8
loc_A536
        STB    <<3,X                    ; A536 e703
        RTS                             ; A538 39

* foe_init_y_bit8_a 와 같은 코드
foe_init_y_bit8_b
        LDB    <<3,X                    ; A539 e603
        ANDB   #$FE                     ; A53B c4fe
        LDA    <<-$0A,X                 ; A53D a616
        CMPA   #$E0                     ; A53F 81e0  아래쪽 끝 = 화면보다 위
        BCS    loc_A545                 ; A541 2502
        ORB    #$01                     ; A543 ca01  y의 비트 8
loc_A545
        STB    <<3,X                    ; A545 e703
        RTS                             ; A547 39

* 달리기, 하위 상태 -$0D 별. 종류 1, 2, $0B, $0C 의 마지막 상태이기도 하다
foe_run LDA    <<-$0D,X                 ; A548 a613
        LSLA                            ; A54A 48
        LDU    #foe_run_substates       ; A54B cea550
        JMP    [A,U]                    ; A54E 6ed6

* 0 바닥 위, 1 공중, 2 물에 빠짐(맵 코드 2, 스테이지 0에서 관찰)
foe_run_substates
        FDB    foe_run_ground           ; A550
        FDB    foe_run_air              ; A552
        FDB    foe_sinking              ; A554

foe_run_ground
        JSR    obj_animate              ; A556 bdbe39
        JSR    obj_move                 ; A559 bda75b  이동
        JSR    foe_on_ground            ; A55C bda94b
        BCS    loc_A5A3                 ; A55F 2542  발밑에 바닥 있음: 계속
        LDU    #$FD00                   ; A561 cefd00  바닥 끝: 높은 점프, 프레임당 -3픽셀
        LDA    <rank                    ; A564 9690
        CMPA   #$03                     ; A566 8103  랭크 0-3:
        BHI    loc_A56D                 ; A568 2203
        LDU    #$FEC0                   ; A56A cefec0  낮은 점프, -1.25
loc_A56D
        STU    ,X                       ; A56D ef84
        LDU    #foe_jump_script         ; A56F ce6ea6  점프 스크립트
        JSR    script_set               ; A572 bdbe31
        INC    <<-$0D,X                 ; A575 6c13  하위 상태 1
        RTS                             ; A577 39

foe_run_air
        JSR    obj_animate              ; A578 bdbe39
        JSR    foe_fall                 ; A57B bda74f  중력과 이동
        BCC    loc_A5A3                 ; A57E 2423  올라가는 중
        JSR    foe_on_ground            ; A580 bda94b
        BCS    loc_A596                 ; A583 2511  착지함
        CMPA   #$02                     ; A585 8102  맵 코드 2: 여기서 끝난다
        BNE    loc_A5A3                 ; A587 261a

* 사라지는 스크립트(34 프레임) 시작, 다음 하위 상태
foe_sink
        LDU    #foe_sink_script         ; A589 ce6eca
        JSR    script_set               ; A58C bdbe31
        LDA    #$22                     ; A58F 8622
        STA    <<5,X                    ; A591 a705  34프레임
        INC    <<-$0D,X                 ; A593 6c13  하위 상태 2
        RTS                             ; A595 39
loc_A596
        LDU    #foe_run_script          ; A596 ce6f5c  달리기 스크립트로 복귀
        JSR    script_set               ; A599 bdbe31
        LDD    #$0000                   ; A59C cc0000
        STD    ,X                       ; A59F ed84  낙하 정지
        STA    <<-$0D,X                 ; A5A1 a713  하위 상태 0
loc_A5A3
        RTS                             ; A5A3 39

foe_sinking
        JSR    obj_animate              ; A5A4 bdbe39
        DEC    <<5,X                    ; A5A7 6a05
        BNE    loc_A5A3                 ; A5A9 26f8  스크립트 끝을 기다린다
        JMP    foe_free                 ; A5AB 7ea412  기록을 비운다

* 종류 1: 달린다. 플레이어 1의 64 픽셀 이내에서 엎드려 낮은 탄 3발을 쏘고 계속 달린다. 관찰: 스테이지 6
foe1_low_shooter
        LDU    #foe1_states             ; A5AE cea5b8
        LSLB                            ; A5B1 58
        JMP    [B,U]                    ; A5B2 6ed5
        FDB    foe_dying                ; A5B4  상태 -2
        FDB    foe_die_start            ; A5B6  상태 -1

* 0 시작, 1 달리기, 2 사격, 3 계속 달리기
foe1_states
        FDB    foe1_start               ; A5B8
        FDB    foe1_run                 ; A5BA
        FDB    foe1_shoot               ; A5BC
        FDB    foe_run                  ; A5BE

foe1_start
        LDA    #$40                     ; A5C0 8640
        STA    <<5,X                    ; A5C2 a705
        JMP    foe_start_run            ; A5C4 7ea4f6

* 상태 1, 하위 상태별
foe1_run
        LDU    #foe1_run_substates      ; A5C7 cea5cf
        LDA    <<-$0D,X                 ; A5CA a613
        LSLA                            ; A5CC 48
        JMP    [A,U]                    ; A5CD 6ed6

* 0 바닥 위, 1 공중
foe1_run_substates
        FDB    foe1_run_ground          ; A5CF
        FDB    foe1_run_air             ; A5D1

foe1_run_ground
        JSR    obj_animate              ; A5D3 bdbe39
        LDA    p1_pos_h                 ; A5D6 b61204  버그: 항상 플레이어 1의 x. 다른 종류는 표적 +9를 쓴다. 플레이어 2 혼자면 x가 0이라 보병이 화면 경계에서 멈춘다(플레이에서 7번 중 7번)
        SUBA   <<-$0C,X                 ; A5D9 a014
        ADDA   #$40                     ; A5DB 8b40  좌우 64 픽셀 이내?
        CMPA   #$81                     ; A5DD 8181
        BHI    loc_A5F1                 ; A5DF 2210  아니오
        LDU    #foe1_wait_pic           ; A5E1 ce6f02  낮은 사격 자세
        JSR    script_set               ; A5E4 bdbe31
        LDD    #$0F00                   ; A5E7 cc0f00  첫 발은 15 프레임 뒤, 지금까지 0발(+6)
        STD    <<5,X                    ; A5EA ed05
        INC    <<-$0E,X                 ; A5EC 6c12  상태 2
        CLR    <<-$0D,X                 ; A5EE 6f13
        RTS                             ; A5F0 39
loc_A5F1
        JSR    obj_move                 ; A5F1 bda75b  계속 달린다
        JSR    foe_on_ground            ; A5F4 bda94b
        BCS    loc_A606                 ; A5F7 250d  아직 바닥 위
        LDD    #$FD00                   ; A5F9 ccfd00  점프, 프레임당 -3픽셀
        STD    ,X                       ; A5FC ed84
        LDU    #foe_jump_script         ; A5FE ce6ea6  점프 스크립트
        JSR    script_set               ; A601 bdbe31
        INC    <<-$0D,X                 ; A604 6c13  하위 상태 1
loc_A606
        RTS                             ; A606 39

foe1_run_air
        JSR    obj_animate              ; A607 bdbe39
        JSR    foe_fall                 ; A60A bda74f
        BCC    loc_A606                 ; A60D 24f7  올라가는 중
        JSR    foe_on_ground            ; A60F bda94b
        BCC    loc_A621                 ; A612 240d  착지 안 함
        LDU    #foe_run_gunner_script   ; A614 ce6e8a  착지함: 달리기 스크립트
        JSR    script_set               ; A617 bdbe31
        LDD    #$0000                   ; A61A cc0000
        STD    ,X                       ; A61D ed84  낙하 정지
        DEC    <<-$0D,X                 ; A61F 6a13  하위 상태 0
loc_A621
        RTS                             ; A621 39

* 상태 2, 하위 상태별
foe1_shoot
        LDU    #foe1_shoot_substates    ; A622 cea62a
        LDA    <<-$0D,X                 ; A625 a613
        LSLA                            ; A627 48
        JMP    [A,U]                    ; A628 6ed6

* 0 대기 후 발사, 1 반동
foe1_shoot_substates
        FDB    foe1_fire                ; A62A
        FDB    foe1_recoil              ; A62C

foe1_fire
        DEC    <<5,X                    ; A62E 6a05
        BNE    loc_A655                 ; A630 2623  발사까지 남은 시간
        LDA    #$05                     ; A632 8605  반동 5 프레임
        STA    <<5,X                    ; A634 a705
        INC    <<-$0D,X                 ; A636 6c13
        JSR    eshot_fire               ; A638 bda059
        BCC    loc_A655                 ; A63B 2418  쏠 수 없음
        LDA    #$0F                     ; A63D 860f  총구 보정, 오른쪽을 봄
        LDB    <<-3,X                   ; A63F e61d
        BMI    loc_A645                 ; A641 2b02
        LDA    #$C8                     ; A643 86c8  왼쪽을 봄: -56
loc_A645
        ADDA   <<-$0C,Y                 ; A645 ab34
        STA    <<-$0C,Y                 ; A647 a734
        LDA    <<-$0A,Y                 ; A649 a636
        ADDA   #$17                     ; A64B 8b17  보통 탄보다 23 픽셀 아래
        STA    <<-$0A,Y                 ; A64D a736
        LDU    #foe1_fire_pic           ; A64F ce6f08  발사 그림
        JMP    script_set               ; A652 7ebe31
loc_A655
        RTS                             ; A655 39

foe1_recoil
        DEC    <<5,X                    ; A656 6a05
        BNE    loc_A655                 ; A658 26fb
        LDA    #$40                     ; A65A 8640  64 프레임 뒤 다음 발
        STA    <<5,X                    ; A65C a705
        LDU    #foe1_wait_pic           ; A65E ce6f02  대기 그림으로 복귀
        JSR    script_set               ; A661 bdbe31
        INC    <<6,X                    ; A664 6c06  발수를 센다
        LDA    <<6,X                    ; A666 a606
        CMPA   #$03                     ; A668 8103  3발 쏜 뒤 계속 달린다
        BCS    loc_A676                 ; A66A 250a
        INC    <<-$0E,X                 ; A66C 6c12  상태 3 = foe_run
        CLR    <<-$0D,X                 ; A66E 6f13
        LDU    #foe_run_gunner_script   ; A670 ce6e8a  달리기 스크립트
        JMP    script_set               ; A673 7ebe31
loc_A676
        DEC    <<-$0D,X                 ; A676 6a13  하위 상태 0: 다음 발
        RTS                             ; A678 39

* 종류 2: 달린다. 표적 근처에서 멈춰 직선탄 4발을 쏘고 계속 달린다. 관찰: 소총수, 스테이지 6
foe2_shooter
        LDU    #foe2_states             ; A679 cea683
        LSLB                            ; A67C 58
        JMP    [B,U]                    ; A67D 6ed5
        FDB    foe_dying                ; A67F  상태 -2
        FDB    foe_die_start            ; A681  상태 -1

* 0 시작, 1 달리기, 2 사격, 3 계속 달리기
foe2_states
        FDB    foe2_start               ; A683
        FDB    foe2_run                 ; A685
        FDB    foe2_shoot               ; A687
        FDB    foe_run                  ; A689

foe2_start
        LDA    #$40                     ; A68B 8640
        STA    <<5,X                    ; A68D a705
        JMP    foe_start_run            ; A68F 7ea4f6

* 상태 1, 하위 상태별
foe2_run
        LDU    #foe2_run_substates      ; A692 cea69a
        LDA    <<-$0D,X                 ; A695 a613
        LSLA                            ; A697 48
        JMP    [A,U]                    ; A698 6ed6

* 0 바닥 위, 1 공중
foe2_run_substates
        FDB    foe2_run_ground          ; A69A
        FDB    foe2_run_air             ; A69C

foe2_run_ground
        JSR    obj_animate              ; A69E bdbe39
        LDB    #$60                     ; A6A1 c660  오른쪽을 봄: 96 픽셀 이내에서 멈춤,
        LDA    <<-3,X                   ; A6A3 a61d
        BMI    loc_A6A9                 ; A6A5 2b02
        LDB    #$40                     ; A6A7 c640  왼쪽을 봄: 64 픽셀 이내
loc_A6A9
        STB    <tmp54                   ; A6A9 d754
        LSLB                            ; A6AB 58  범위의 폭
        STB    <tmp55                   ; A6AC d755
        LDU    <<9,X                    ; A6AE ee09  표적 기록
        LDA    <<-$0C,U                 ; A6B0 a654
        SUBA   <<-$0C,X                 ; A6B2 a014  x 거리
        ADDA   <tmp54                   ; A6B4 9b54
        CMPA   <tmp55                   ; A6B6 9155
        BHI    loc_A6CA                 ; A6B8 2210  너무 멂: 계속 달린다
        LDU    #foe_stand_pic           ; A6BA ce6f0e  서 있는 그림
        JSR    script_set               ; A6BD bdbe31
        LDD    #$0500                   ; A6C0 cc0500  첫 발은 5프레임 뒤, +6 = 0발
        STD    <<5,X                    ; A6C3 ed05
        INC    <<-$0E,X                 ; A6C5 6c12  상태 2
        CLR    <<-$0D,X                 ; A6C7 6f13
        RTS                             ; A6C9 39
loc_A6CA
        JSR    obj_move                 ; A6CA bda75b
        JSR    foe_on_ground            ; A6CD bda94b
        BCS    loc_A6DF                 ; A6D0 250d  아직 바닥 위
        LDD    #$FD00                   ; A6D2 ccfd00  점프, 프레임당 -3픽셀
        STD    ,X                       ; A6D5 ed84
        LDU    #foe_jump_script         ; A6D7 ce6ea6  점프 스크립트
        JSR    script_set               ; A6DA bdbe31
        INC    <<-$0D,X                 ; A6DD 6c13  하위 상태 1
loc_A6DF
        RTS                             ; A6DF 39

foe2_run_air
        JSR    obj_animate              ; A6E0 bdbe39
        JSR    foe_fall                 ; A6E3 bda74f
        BCC    loc_A6DF                 ; A6E6 24f7  올라가는 중
        JSR    foe_on_ground            ; A6E8 bda94b  A = 발밑의 맵 코드
        CMPA   #$02                     ; A6EB 8102
        BEQ    loc_A705                 ; A6ED 2716  코드 2 = 물: 사라진다
        CMPA   #$01                     ; A6EF 8101
        BEQ    loc_A6F7                 ; A6F1 2704
        CMPA   #$06                     ; A6F3 8106
        BNE    loc_A704                 ; A6F5 260d  1과 6 = 바닥
loc_A6F7
        LDU    #foe_run_gunner_script   ; A6F7 ce6e8a  착지함: 계속 달린다
        JSR    script_set               ; A6FA bdbe31
        LDD    #$0000                   ; A6FD cc0000
        STD    ,X                       ; A700 ed84  낙하 정지
        DEC    <<-$0D,X                 ; A702 6a13  하위 상태 0
loc_A704
        RTS                             ; A704 39
loc_A705
        CLR    <<-$0F,X                 ; A705 6f11  종류 0이 되고, 그 하위 상태 2가 제거한다
        JMP    foe_sink                 ; A707 7ea589

* 상태 2, 하위 상태별
foe2_shoot
        LDU    #foe2_shoot_substates    ; A70A cea712
        LDA    <<-$0D,X                 ; A70D a613
        LSLA                            ; A70F 48
        JMP    [A,U]                    ; A710 6ed6

* 0 대기 후 발사, 1 반동
foe2_shoot_substates
        FDB    foe2_fire                ; A712
        FDB    foe2_recoil              ; A714

foe2_fire
        DEC    <<5,X                    ; A716 6a05
        BNE    loc_A704                 ; A718 26ea
        LDA    #$1C                     ; A71A 861c  반동 28 프레임
        STA    <<5,X                    ; A71C a705
        INC    <<-$0D,X                 ; A71E 6c13
        JSR    eshot_fire               ; A720 bda059  직선탄, 캐리는 무시
        LDU    #foe3_fire_script_0      ; A723 ce6f24  발사 스크립트
        JMP    script_set               ; A726 7ebe31

foe2_recoil
        JSR    obj_animate              ; A729 bdbe39
        DEC    <<5,X                    ; A72C 6a05
        BNE    loc_A704                 ; A72E 26d4
        LDA    #$20                     ; A730 8620  32 프레임 뒤 다음 발
        STA    <<5,X                    ; A732 a705
        LDU    #foe_stand_pic           ; A734 ce6f0e  서 있는 그림
        JSR    script_set               ; A737 bdbe31
        INC    <<6,X                    ; A73A 6c06  발수를 센다
        LDA    <<6,X                    ; A73C a606
        CMPA   #$04                     ; A73E 8104  탄 4 개
        BCS    loc_A74C                 ; A740 250a
        INC    <<-$0E,X                 ; A742 6c12  상태 3 = foe_run
        CLR    <<-$0D,X                 ; A744 6f13
        LDU    #foe_run_gunner_script   ; A746 ce6e8a  달리기 스크립트
        JMP    script_set               ; A749 7ebe31
loc_A74C
        DEC    <<-$0D,X                 ; A74C 6a13  하위 상태 0: 다음 발
        RTS                             ; A74E 39

* 프레임당 중력 $28/256 픽셀을 더하고 이동. 출력: 캐리 1 = 하강, 0 = 상승
foe_fall
        LDA    #$28                     ; A74F 8628

* 프레임당 중력 A/256 픽셀을 더하고 물체 X를 이동. 출력: 캐리 1 = 하강
obj_fall
        CLR    <tmp5f                   ; A751 0f5f  증가량을 워드로
        STA    <grav_step_lo            ; A753 9760
        LDD    ,X                       ; A755 ec84
        ADDD   <tmp5f                   ; A757 d35f  y 속도 + 증가량
        STD    ,X                       ; A759 ed84

* 물체 X의 위치에 속도를 더한다. 출력: y 속도가 음수가 아니면(하강 또는 수평) 캐리 1
obj_move
        LDD    <<-$0C,X                 ; A75B ec14
        ADDD   <<-2,X                   ; A75D e31e  x
        STD    <<-$0C,X                 ; A75F ed14
        LDD    <<-$0A,X                 ; A761 ec16
        ADDD   ,X                       ; A763 e384  y
        STD    <<-$0A,X                 ; A765 ed16
        LDA    ,X                       ; A767 a684
        BMI    loc_A76D                 ; A769 2b02  올라가는 중
        COMA                            ; A76B 43  캐리 = 1
        RTS                             ; A76C 39
loc_A76D
        CLRA                            ; A76D 4f  캐리 = 0
        RTS                             ; A76E 39

* 종류 3 ($13 도 사용): 가만히 서서 표적 쪽으로 돌아 조준탄 6발을 쏘고 쉰다. 관찰: 서 있는 소총수, 스테이지 0, 3, 6
foe3_aimer
        LDU    #foe3_states             ; A76F cea779
        LSLB                            ; A772 58
        JMP    [B,U]                    ; A773 6ed5
        FDB    foe_dying                ; A775  상태 -2
        FDB    foe_die_start            ; A777  상태 -1

* 0 시작, 1 돌아서 발사, 2 반동
foe3_states
        FDB    foe3_start               ; A779
        FDB    foe3_fire                ; A77B
        FDB    foe3_recoil              ; A77D

foe3_start
        LDD    #$2000                   ; A77F cc2000  첫 발은 32 프레임 뒤, 0발
        STD    <<5,X                    ; A782 ed05
        LDA    #$C1                     ; A784 86c1  표시됨, 맞을 수 있음
        JSR    foe_set_status           ; A786 bda413
        INC    <<-$0E,X                 ; A789 6c12  상태 1
        LDU    #foe_stand_pic           ; A78B ce6f0e
        JSR    script_set               ; A78E bdbe31
        JMP    foe_init_y_bit8          ; A791 7ea519

foe3_fire
        BSR    foe_face_target          ; A794 8d4c  표적을 향한다
        DEC    <<5,X                    ; A796 6a05
        BNE    loc_A7DE                 ; A798 2644  발사까지 남은 시간
        LDA    <<-$0A,X                 ; A79A a616
        SUBA   #$F0                     ; A79C 80f0
        ADDA   #$14                     ; A79E 8b14  y가 $DC 와 $104 사이: 화면 경계,
        CMPA   #$29                     ; A7A0 8129
        BCS    loc_A7DF                 ; A7A2 253b  거기서는 쏘지 않는다
        JSR    eshot_fire               ; A7A4 bda059
        BCC    loc_A7DE                 ; A7A7 2435  거절됨: +5가 0으로 남아 다음 시도는 256 프레임 뒤(스테이지 3에서 관찰)
        BSR    foe_aim_at_target        ; A7A9 8d49  표적의 섹터를 -3 에
        JSR    eshot_set_muzzle         ; A7AB bda0fe  그 섹터의 총구 위치
        CLRA                            ; A7AE 4f
        STA    IO_BANKSWITCH            ; A7AF b77000
        LDU    <<9,X                    ; A7B2 ee09  이번에는 총구에서 다시 겨눈다
        LDA    <<-$0C,U                 ; A7B4 a654
        LDB    <<-$0A,U                 ; A7B6 e656
        TFR    D,U                      ; A7B8 1f03  U = 표적 x, y
        LDA    <<-$0C,Y                 ; A7BA a634
        LDB    <<-$0A,Y                 ; A7BC e636
        JSR    aim_velocity             ; A7BE bd74f7  표적까지의 각도와 속도
        LDA    #$0A                     ; A7C1 860a
        STA    IO_BANKSWITCH            ; A7C3 b77000
        LDU    #foe3_fire_by_dir        ; A7C6 ce6f14  섹터별 발사 스크립트
        LDA    <<-3,X                   ; A7C9 a61d
        LSLA                            ; A7CB 48  b7 (보는 방향)은 시프트로 밀려난다
        LDU    A,U                      ; A7CC eec6
        PSHS   Y                        ; A7CE 3420
        JSR    script_set               ; A7D0 bdbe31
        PULS   Y                        ; A7D3 3520
        LDA    #$38                     ; A7D5 8638  반동 56 프레임
        STA    <<5,X                    ; A7D7 a705
        JSR    eshot_take_aim_speed     ; A7D9 bdb1a3  조준 루틴이 낸 속도에 랭크 배율 적용
        INC    <<-$0E,X                 ; A7DC 6c12  상태 2
loc_A7DE
        RTS                             ; A7DE 39
loc_A7DF
        INC    <<5,X                    ; A7DF 6c05  다음 프레임에 다시 시도
        RTS                             ; A7E1 39

* 표적 +9가 물체의 오른쪽이면 방향의 b7 (오른쪽)을 켜고 아니면 끈다
foe_face_target
        JSR    foe_target_side_x        ; A7E2 bdabb5  B = 0 표적이 오른쪽, 1 같은 x, 2 왼쪽
        LDA    <<-3,X                   ; A7E5 a61d
        CMPB   #$01                     ; A7E7 c101
        BCS    loc_A7EF                 ; A7E9 2504  오른쪽
        ANDA   #$7F                     ; A7EB 847f
        BRA    loc_A7F1                 ; A7ED 2002
loc_A7EF
        ORA    #$80                     ; A7EF 8a80
loc_A7F1
        STA    <<-3,X                   ; A7F1 a71d
        RTS                             ; A7F3 39

* 물체 X에서 표적 +9로의 방향: -3 의 b7 은 유지, 하위 비트 = 섹터 0-7. 탄 속도는 $3334 / $3336 에 남는다.
foe_aim_at_target
        LDU    <<9,X                    ; A7F4 ee09
        LDA    <<-$0C,U                 ; A7F6 a654
        ADDA   #$10                     ; A7F8 8b10  표적의 가운데
        LDB    <<-$0A,U                 ; A7FA e656
        ADDB   #$10                     ; A7FC cb10

* 같음, 표적 점 D = x, y
foe_aim_at_point
        TFR    D,U                      ; A7FE 1f03  U = 표적
        CLRA                            ; A800 4f
        STA    IO_BANKSWITCH            ; A801 b77000
        LDA    <<-$0C,X                 ; A804 a614
        ADDA   #$10                     ; A806 8b10  물체의 가운데
        LDB    <<-$0A,X                 ; A808 e616
        ADDB   #$10                     ; A80A cb10
        JSR    aim_velocity             ; A80C bd74f7  뱅크 0: 각도는 $3333, 속도는 $3334 / $3336
        LDA    <<-3,X                   ; A80F a61d
        ANDA   #$80                     ; A811 8480  보는 방향 유지
        STA    <tmp54                   ; A813 9754
        LDB    aim_angle                ; A815 f63333  각도, 256 = 한 바퀴, 0 오른쪽, $40 위
        ADDB   #$10                     ; A818 cb10  8개 섹터 중 가장 가까운 것으로 반올림
        LSRB                            ; A81A 54
        LSRB                            ; A81B 54
        LSRB                            ; A81C 54
        LSRB                            ; A81D 54
        LSRB                            ; A81E 54
        ORB    <tmp54                   ; A81F da54  b7 에 보는 방향을 넣어
        STB    <<-3,X                   ; A821 e71d
        RTS                             ; A823 39

foe3_recoil
        JSR    obj_animate              ; A824 bdbe39
        DEC    <<5,X                    ; A827 6a05
        BNE    loc_A844                 ; A829 2619
        LDU    #foe_stand_pic           ; A82B ce6f0e  서 있는 그림
        JSR    script_set               ; A82E bdbe31
        LDA    #$10                     ; A831 8610  16 프레임 뒤 다음 발
        STA    <<5,X                    ; A833 a705
        INC    <<6,X                    ; A835 6c06  발수를 센다
        LDA    <<6,X                    ; A837 a606
        CMPA   #$06                     ; A839 8106  6발 뒤
        BCS    loc_A842                 ; A83B 2505
        LDD    #$4000                   ; A83D cc4000  64 프레임 쉼, 발수 = 0
        STD    <<5,X                    ; A840 ed05
loc_A842
        DEC    <<-$0E,X                 ; A842 6a12  상태 1 로 복귀
loc_A844
        RTS                             ; A844 39

* 종류 4: 헤엄쳐 와서 물 밖으로 뛰어올라 착지한 뒤 옆의 플레이어를 거듭 공격한다. 관찰: 잠수병, 스테이지 0, 난이도 4와 6에서만
foe4_leaper
        LDU    #foe4_states             ; A845 cea88b
        LSLB                            ; A848 58
        JSR    [B,U]                    ; A849 add5  상태 핸들러
        LDA    <<-8,X                   ; A84B a618  스프라이트 코드 $AC = 타격 그림
        CMPA   #$AC                     ; A84D 81ac
        BNE    loc_A844                 ; A84F 26f3  다른 그림은 모두 무해
        LDU    #p1_rec                  ; A851 ce1210
        BSR    foe4_hit_player          ; A854 8d03  플레이어 1, 다음 플레이어 2
        LDU    #p2_rec                  ; A856 ce12d0

* 플레이어의 피격점(+$2A, +$2B)이 타격점의 12 픽셀 이내면 플레이어 U를 죽인다
* 버그: 다른 모든 명중 검사와 달리 플레이어의 배리어(+5 b7)를 검사하지 않는다. 타격이 보호 중인 플레이어도 죽인다(강제로 확인)
foe4_hit_player
        LDA    <<-$10,U                 ; A859 a650
        CMPA   #$C0                     ; A85B 81c0
        BCS    loc_A844                 ; A85D 25e5  플레이어가 맞을 수 없는 상태
        LDA    <<-$0C,X                 ; A85F a614
        ADDA   #$0A                     ; A861 8b0a  타격점: x + 10, y - 12
        LDB    <<-$0A,X                 ; A863 e616
        SUBB   #$0C                     ; A865 c00c
        SUBA   <$2A,U                   ; A867 a0c82a  x 거리
        ADDA   #$0C                     ; A86A 8b0c
        CMPA   #$19                     ; A86C 8119  좌우 12 픽셀
        BHI    loc_A844                 ; A86E 22d4
        SUBB   <$2B,U                   ; A870 e0c82b  y 거리
        ADDB   #$0C                     ; A873 cb0c
        CMPB   #$19                     ; A875 c119  상하 12 픽셀
        BHI    loc_A844                 ; A877 22cb
        LDA    <<-$10,U                 ; A879 a650
        ANDA   #$BF                     ; A87B 84bf  플레이어는 더 맞을 수 없다
        STA    <<-$10,U                 ; A87D a750
        LDD    #$FF00                   ; A87F ccff00  플레이어 상태 -1, 단계 0: 죽음
        STA    <<-$0F,U                 ; A882 a751
        STB    <<-$0E,U                 ; A884 e752
        RTS                             ; A886 39
        FDB    foe_dying                ; A887  상태 -2
        FDB    foe_die_start            ; A889  상태 -1

* 0 시작, 1 들어옴, 2 점프 전 스크립트, 3 점프, 4 대기, 5 타격
foe4_states
        FDB    foe4_start               ; A88B
        FDB    foe4_move_in             ; A88D
        FDB    foe4_before_jump         ; A88F
        FDB    foe4_jump                ; A891
        FDB    foe4_wait                ; A893
        FDB    foe4_strike              ; A895

foe4_start
        LDA    #$30                     ; A897 8630  48 프레임 동안 이동
        STA    <<5,X                    ; A899 a705
        LDD    #$0100                   ; A89B cc0100  오른쪽으로 프레임당 1픽셀
        STD    <<-2,X                   ; A89E ed1e
        LDD    #$0000                   ; A8A0 cc0000
        STD    ,X                       ; A8A3 ed84  y 속도 0
        LDU    #foe7_closed_script      ; A8A5 ce6fa6
        JSR    script_set               ; A8A8 bdbe31
        INC    <<-$0E,X                 ; A8AB 6c12  상태 1
loc_A8AD
        RTS                             ; A8AD 39

foe4_move_in
        JSR    obj_animate              ; A8AE bdbe39
        JSR    obj_move                 ; A8B1 bda75b
        DEC    <<5,X                    ; A8B4 6a05  이동 끝
        BNE    loc_A8AD                 ; A8B6 26f5
        LDA    #$C1                     ; A8B8 86c1  이제부터 맞을 수 있다
        JSR    foe_set_status           ; A8BA bda413
        INC    <<-$0E,X                 ; A8BD 6c12  상태 2
        LDU    #foe4_before_jump_script ; A8BF ce6fe8  점프 전 스크립트, 코드 $9C 로 끝난다
        JSR    script_set               ; A8C2 bdbe31
        LDB    #$06                     ; A8C5 c606  소리
        JMP    sound_request            ; A8C7 7e89a3

foe4_before_jump
        JSR    obj_animate              ; A8CA bdbe39
        LDA    <<-8,X                   ; A8CD a618
        CMPA   #$9C                     ; A8CF 819c  스크립트의 마지막 그림에 이르렀나?
        BNE    loc_A8E1                 ; A8D1 260e
        LDD    #$FAC0                   ; A8D3 ccfac0  점프, 프레임당 -5.25 픽셀
        STD    ,X                       ; A8D6 ed84
        LDD    #$0000                   ; A8D8 cc0000
        STD    <<-2,X                   ; A8DB ed1e  수직으로
        STA    <<-$0D,X                 ; A8DD a713
        INC    <<-$0E,X                 ; A8DF 6c12  상태 3
loc_A8E1
        RTS                             ; A8E1 39

foe4_jump
        JSR    foe_fall                 ; A8E2 bda74f
        BCC    loc_A8E1                 ; A8E5 24fa  올라가는 중
        LDA    <<-$0C,X                 ; A8E7 a614
        LDB    <<-$0A,X                 ; A8E9 e616
        JSR    map_type_at              ; A8EB bdc5a5  그 위치의 맵 코드
        CMPA   #$01                     ; A8EE 8101  1과 6 = 바닥
        BEQ    loc_A8F6                 ; A8F0 2704
        CMPA   #$06                     ; A8F2 8106
        BNE    loc_A8E1                 ; A8F4 26eb
loc_A8F6
        INC    <<-$0E,X                 ; A8F6 6c12  상태 4
        LDA    #$10                     ; A8F8 8610  16 프레임 동안
        STA    <<5,X                    ; A8FA a705
        LDU    #foe4_landing_pic        ; A8FC ce700c  착지 그림
        JMP    script_set               ; A8FF 7ebe31

foe4_wait
        DEC    <<5,X                    ; A902 6a05
        BNE    loc_A8E1                 ; A904 26db
        LDA    #$10                     ; A906 8610  타격 16 프레임
        STA    <<5,X                    ; A908 a705
        INC    <<-$0E,X                 ; A90A 6c12  상태 5
        CLR    <<-$0D,X                 ; A90C 6f13
        LDU    #foe4_strike_script      ; A90E ce7012  타격 스크립트(코드 $AC 포함)
        JMP    script_set               ; A911 7ebe31

foe4_strike
        LDA    <<-$0D,X                 ; A914 a613
        BNE    loc_A926                 ; A916 260e  하위 상태 1: 쉼
        JSR    obj_animate              ; A918 bdbe39
        DEC    <<5,X                    ; A91B 6a05
        BNE    loc_A8E1                 ; A91D 26c2  타격이 이어짐
        LDA    #$30                     ; A91F 8630  그 뒤 48 프레임 쉼
        STA    <<5,X                    ; A921 a705
        INC    <<-$0D,X                 ; A923 6c13
loc_A925
        RTS                             ; A925 39
loc_A926
        DEC    <<5,X                    ; A926 6a05
        BNE    loc_A925                 ; A928 26fb  쉼이 이어짐
        LDA    #$10                     ; A92A 8610  다음 타격, 16 프레임
        STA    <<5,X                    ; A92C a705
        CLR    <<-$0D,X                 ; A92E 6f13
        LDU    #foe4_strike_script      ; A930 ce7012  스크립트를 다시 시작
        JMP    script_set               ; A933 7ebe31

* 종류 5: 빈 핸들러, 실행되지 않는다. 만드는 코드가 없다(통로 밖에서는)
foe5_none
        RTS                             ; A936 39

* 종류 8의 상태 0: 표시되지만 맞지 않는다. 첫 발은 64 프레임 뒤
foe8_init
        LDD    #$8040                   ; A937 cc8040
        STA    <<-$10,X                 ; A93A a710
        STB    <<5,X                    ; A93C e705  타이머
        LDD    #$1FD0                   ; A93E cc1fd0  스프라이트 코드
        STD    <<-8,X                   ; A941 ed18
        LDD    #$860D                   ; A943 cc860d  속성과 스크립트 유형 $0D (스프라이트 하나)
        STD    <<3,X                    ; A946 ed03
        INC    <<-$0E,X                 ; A948 6c12  상태 1
        RTS                             ; A94A 39
