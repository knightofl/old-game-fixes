* hearts.asm - $9D91 부터

* ---- pick_hearts: 주인공이 하트나 물건에 닿았는지 매 프레임 검사한다
* 방 0, 2, 5, 6: 바닥의 하트. 방 4: 객체 속의 하트. 방 5: 둘 다. 방 1, 3(복도): 물건 3개.
* 방 0, 2, 4, 5는 그 방의 방문 카운터($298D-$2990)가 1일 때만 검사한다.
* 한 프레임에 하트 하나만 처리한다.
pick_hearts
        LDA    <stage                   ; 9D91 9671     방마다 하트가 놓인 방식이 다르다
        BEQ    loc_9DB2                 ; 9D93 271d     방 0
        CMPA   #$01                     ; 9D95 8101
        LBEQ   pick_hall                ; 9D97 102701a8 방 1: 복도
        CMPA   #$03                     ; 9D9B 8103
        LBEQ   pick_hall                ; 9D9D 102701a2 방 3: 복도
        CMPA   #$04                     ; 9DA1 8104
        BEQ    loc_9DB9                 ; 9DA3 2714     방 4: 객체 속의 하트
        CMPA   #$05                     ; 9DA5 8105
        BEQ    loc_9DC2                 ; 9DA7 2719     방 5
        CMPA   #$02                     ; 9DA9 8102
        BEQ    loc_9DC6                 ; 9DAB 2719     방 2
        CMPA   #$06                     ; 9DAD 8106
        BEQ    pick_floor               ; 9DAF 2719     방 6은 방문 카운터를 보지 않는다
        RTS                             ; 9DB1 39       방 7에는 하트가 없다
loc_9DB2
        LDA    <visits_room0            ; 9DB2 968d     방 0의 방문 카운터
pick_if_first
        CMPA   #$01                     ; 9DB4 8101
        BEQ    pick_floor               ; 9DB6 2712     첫 방문일 때만 하트가 있다
        RTS                             ; 9DB8 39
loc_9DB9
        LDA    <visits_stage4           ; 9DB9 968e     방 4의 방문 카운터
        CMPA   #$01                     ; 9DBB 8101
        LBEQ   pick_objects             ; 9DBD 102700e0 바닥 하트 없이 바로 객체 검사로
        RTS                             ; 9DC1 39
loc_9DC2
        LDA    <visits_room5            ; 9DC2 968f     방 5의 방문 카운터
        BRA    pick_if_first            ; 9DC4 20ee
loc_9DC6
        LDA    <visits_stage2           ; 9DC6 9690     방 2의 방문 카운터
        BRA    pick_if_first            ; 9DC8 20ea
pick_floor
        LDB    #$08                     ; 9DCA c608     바닥 하트는 방마다 8자리
        STB    <tmp_54                  ; 9DCC d754     남은 자리 수
        LDY    #item_taken              ; 9DCE 108e28db 자리별 "주웠음" 표시 8바이트
        LDX    #obj0_ix                 ; 9DD2 8e2c10   주인공
        LDU    #heart_pos_tbl_a         ; 9DD5 cee09c   첫 회의 하트 좌표표
        LDB    <loops_done              ; 9DD8 d683
        BEQ    loc_9DDF                 ; 9DDA 2703     loops_done가 0이면 첫 회
        LDU    #heart_pos_tbl_b         ; 9DDC cee0a8   2회째부터는 하트가 더 많은 좌표표
loc_9DDF
        LDA    <stage                   ; 9DDF 9671
        BNE    loc_9DE4                 ; 9DE1 2601     표는 방 1부터 센다. 방 0은 방 1과 같은 첫 항목을 쓴다
        INCA                            ; 9DE3 4c       방 0을 방 1로 바꾼다
loc_9DE4
        DECA                            ; 9DE4 4a       방 번호 - 1이 색인
        LSLA                            ; 9DE5 48       포인터 하나가 2바이트
        LDU    A,U                      ; 9DE6 eec6     이 방의 좌표 목록
        LDB    <stage                   ; 9DE8 d671
        CMPB   #$05                     ; 9DEA c105
        BNE    pick_loop                ; 9DEC 260c     방 5만 바닥 하트 수가 다르다
        LDB    #$06                     ; 9DEE c606     2회째부터 6개
        STB    <tmp_54                  ; 9DF0 d754
        LDB    <loops_done              ; 9DF2 d683
        BNE    pick_loop                ; 9DF4 2604     2회째부터는 6자리 그대로
        LDB    #$07                     ; 9DF6 c607     첫 회는 7자리
        STB    <tmp_54                  ; 9DF8 d754
pick_loop
        LDA    ,U                       ; 9DFA a6c4     하트의 X좌표
        STA    heart_x                  ; 9DFC b728cf   점수와 연출에 쓸 좌표
        SUBA   <<-$0C,X                 ; 9DFF a014     주인공 X와의 차이
        ADDA   #$08                     ; 9E01 8b08     -8..+7이면 겹친 것
        CMPA   #$0F                     ; 9E03 810f     범위 폭 16픽셀
        BHI    pick_next                ; 9E05 221e     X가 멀다
        CLRA                            ; 9E07 4f       하트의 VRAM 위치를 미리 계산: 줄 = X / 8
        LDB    ,U                       ; 9E08 e6c4
        ANDB   #$F8                     ; 9E0A c4f8     (X / 8) * 32 = (X & $F8) * 4
        LSLB                            ; 9E0C 58
        ROLA                            ; 9E0D 49
        LSLB                            ; 9E0E 58       16비트로 두 번 민다
        ROLA                            ; 9E0F 49
        STD    <tmp_50                  ; 9E10 dd50     화면에서 지울 자리의 앞부분
        LDA    <<1,U                    ; 9E12 a641     하트의 Y좌표
        STA    heart_y                  ; 9E14 b728d0   점수와 연출에 쓸 좌표
        LDB    <stage                   ; 9E17 d671
        BNE    loc_9E1D                 ; 9E19 2602     방 0만 다르다
        ADDA   #$08                     ; 9E1B 8b08     방 0은 판정 위치가 8픽셀 위
loc_9E1D
        SUBA   <<-$0A,X                 ; 9E1D a016     주인공 Y와의 차이
        ADDA   #$08                     ; 9E1F 8b08     범위를 0부터로 옮겨 한 번에 비교
        CMPA   #$0F                     ; 9E21 810f
        BCS    pick_got                 ; 9E23 2515     Y도 -8..+6이면 주웠다
pick_next
        CLR    heart_x                  ; 9E25 7f28cf   닿지 않았으니 좌표를 비운다
        CLR    heart_y                  ; 9E28 7f28d0   Y도 비운다
        LEAU   <<2,U                    ; 9E2B 3342     다음 하트 좌표
        LEAY   <<1,Y                    ; 9E2D 3121     다음 표시
        DEC    <tmp_54                  ; 9E2F 0a54
        BNE    pick_loop                ; 9E31 26c7     남은 자리가 있으면 계속
        LDA    <stage                   ; 9E33 9671     맞은 하트가 없었다
        CMPA   #$05                     ; 9E35 8105
        BEQ    pick_objects             ; 9E37 2768     방 5는 이어서 물건 속 하트도 본다
        RTS                             ; 9E39 39       방 5 외에는 끝
pick_got
        LDA    ,Y                       ; 9E3A a6a4
        BNE    pick_done                ; 9E3C 265c     이미 주운 하트
        LDA    mark_x                   ; 9E3E b630dc   돌아다니는 보너스 표시의 위치
        LDB    mark_y                   ; 9E41 f630de   표시의 Y좌표
        SUBA   heart_x                  ; 9E44 b028cf   하트와 표시의 X 차이
        ADDA   #$08                     ; 9E47 8b08
        CMPA   #$0F                     ; 9E49 810f
        BHI    pick_plain               ; 9E4B 221b     표시와 겹치지 않았다
        SUBB   heart_y                  ; 9E4D f028d0   하트와 표시의 Y 차이
        ADDB   #$08                     ; 9E50 cb08
        CMPB   #$0F                     ; 9E52 c10f
        BHI    pick_plain               ; 9E54 2212
        INC    bonus_hearts             ; 9E56 7c28c1   보너스로 주운 하트 수
        INC    pickup_match             ; 9E59 7c28c0   이번 글자는 다른 색으로 나온다($8E05)
        PSHS   U,Y                      ; 9E5C 3460     목록과 표시 포인터를 보존
        LDU    heart_x                  ; 9E5E fe28cf   점수를 띄울 좌표
        LDA    #$04                     ; 9E61 8604     보너스 하트는 1000점
        JSR    award_points             ; 9E63 bd96ea   점수 스프라이트를 띄우고 점수를 더한다
        BRA    pick_mark                ; 9E66 2009     보너스가 아닌 경우를 건너뛴다
pick_plain
        PSHS   U,Y                      ; 9E68 3460     목록과 표시 포인터를 보존
        LDU    heart_x                  ; 9E6A fe28cf   점수를 띄울 좌표
        CLRA                            ; 9E6D 4f       보통 하트는 200점
        JSR    award_points             ; 9E6E bd96ea
pick_mark
        PULS   Y,U                      ; 9E71 3560
        CLR    letter_req               ; 9E73 7f28e6   글자는 하트가 도착한 뒤에 나온다
        LDA    #$01                     ; 9E76 8601     날아가는 연출을 요청
        STA    heart_fly                ; 9E78 b728d1
        STA    ,Y+                      ; 9E7B a7a0     이 하트는 주웠음
        LDA    <<1,U                    ; 9E7D a641     하트의 Y좌표
        LSRA                            ; 9E7F 44
        LSRA                            ; 9E80 44
        LSRA                            ; 9E81 44       Y / 8 = 줄 안의 칸
        STA    <tmp_52                  ; 9E82 9752
        LDD    <tmp_50                  ; 9E84 dc50     앞에서 구한 줄 위치
        ADDB   <tmp_52                  ; 9E86 db52     줄 위치 + 칸
        ADCA   #$00                     ; 9E88 8900     올림수 처리
        STD    heart_vram_ofs           ; 9E8A fd28c2   하트가 있던 VRAM 자리($3C00 기준). 화면에서 지울 때 쓴다
        LDU    #heart_flags_m1          ; 9E8D ce2f2f   자리별 상태 배열
        LDB    <tmp_54                  ; 9E90 d654     남은 개수로 자리를 고른다
        LEAU   B,U                      ; 9E92 33c5     자리에 해당하는 칸
        LDA    ,U                       ; 9E94 a6c4
        BNE    pick_done                ; 9E96 2602     이미 1 이상이면 그대로
        INC    ,U                       ; 9E98 6cc4     1 = 주웠음, 화면 처리는 $8CE2에서
pick_done
        LDA    <stage                   ; 9E9A 9671
        CMPA   #$05                     ; 9E9C 8105
        BEQ    pick_objects             ; 9E9E 2701     방 5는 물건 속 하트도 검사
        RTS                             ; 9EA0 39       방 5 외에는 끝
pick_objects
        LDA    <stage                   ; 9EA1 9671     객체가 가지고 있던 하트를 줍는다 (방 4와 5)
        CMPA   #$05                     ; 9EA3 8105
        BNE    pick_objects_4           ; 9EA5 2624     방 4
        LDA    <loops_done              ; 9EA7 9683
        BNE    pick_objects_5b          ; 9EA9 2610     방 5의 2회째부터는 두 개
        LDU    #heart_open_7            ; 9EAB ce2f37   첫 회는 물건이 하나
        LDX    #heart_done_7            ; 9EAE 8e28e2   주웠음 표시의 마지막 칸
        LDY    #heart_objs_5a           ; 9EB1 108ee090 하트를 숨긴 객체 목록
        LDA    #$01                     ; 9EB5 8601     한 개만 검사
        STA    <tmp_50                  ; 9EB7 9750
        BRA    pick_obj_loop            ; 9EB9 202a     검사 시작
pick_objects_5b
        LDU    #heart_open_6            ; 9EBB ce2f36   물건 두 개의 드러남 표시
        LDX    #item_taken_6            ; 9EBE 8e28e1   주웠음 표시의 마지막 두 칸
        LDY    #heart_objs_5b           ; 9EC1 108ee092
        LDA    #$02                     ; 9EC5 8602     두 개 검사
        STA    <tmp_50                  ; 9EC7 9750
        BRA    pick_obj_loop            ; 9EC9 201a     검사 시작
pick_objects_4
        LDU    #heart_state             ; 9ECB ce2f30   방 4의 드러남 표시. 여러 번 건드린 객체에 생긴다($9357)
        LDX    #item_taken              ; 9ECE 8e28db
        LDY    #heart_objs_4a           ; 9ED1 108ee074 첫 회는 객체 6개
        LDA    #$06                     ; 9ED5 8606     객체 수
        STA    <tmp_50                  ; 9ED7 9750
        LDA    <loops_done              ; 9ED9 9683     첫 회인지 확인
        BEQ    pick_obj_loop            ; 9EDB 2708
        LDY    #heart_objs_4b           ; 9EDD 108ee080 2회째부터는 객체 8개
        LDA    #$08                     ; 9EE1 8608
        STA    <tmp_50                  ; 9EE3 9750
pick_obj_loop
        LDA    ,U+                      ; 9EE5 a6c0
        BNE    pick_obj_got             ; 9EE7 2609     하트가 드러난 객체
pick_obj_next
        LEAX   <<1,X                    ; 9EE9 3001     다음 주웠음 표시
        LEAY   <<2,Y                    ; 9EEB 3122     다음 객체 주소
        DEC    <tmp_50                  ; 9EED 0a50
        BNE    pick_obj_loop            ; 9EEF 26f4     모든 객체를 본다
        RTS                             ; 9EF1 39       새로 주운 것 없음
pick_obj_got
        LDA    ,X                       ; 9EF2 a684
        BNE    pick_obj_next            ; 9EF4 26f3     이미 주웠다
        LDA    #$01                     ; 9EF6 8601     주인공과의 거리는 보지 않는다. 드러나는 순간 주운 것이 된다
        STA    heart_fly                ; 9EF8 b728d1   날아가는 연출을 요청
        LDU    ,Y                       ; 9EFB eea4     하트를 가진 객체
        LDA    <<4,U                    ; 9EFD a644     객체의 X좌표
        LDB    <<6,U                    ; 9EFF e646     객체의 Y좌표
        STD    heart_x                  ; 9F01 fd28cf   날아가기 시작할 자리
        SUBA   mark_x                   ; 9F04 b030dc   보너스 표시와 X 비교
        ADDA   #$08                     ; 9F07 8b08     -8..+7이면 겹침
        CMPA   #$0F                     ; 9F09 810f
        BHI    pick_obj_plain           ; 9F0B 2220     겹치지 않음
        SUBB   mark_y                   ; 9F0D f030de   보너스 표시와 Y 비교
        ADDB   #$08                     ; 9F10 cb08     Y도 -8..+7
        CMPB   #$0F                     ; 9F12 c10f
        BHI    pick_obj_plain           ; 9F14 2217
        INC    bonus_hearts             ; 9F16 7c28c1   보너스로 얻은 하트 수
        INC    pickup_match             ; 9F19 7c28c0   글자 색을 바꾸게 한다
        PSHS   U,X                      ; 9F1C 3450     객체와 표시 포인터를 보존
        LDB    heart_y                  ; 9F1E f628d0   점수는 16픽셀 위에 띄우려 한 듯하지만
        ADDB   #$10                     ; 9F21 cb10
        LDU    heart_x                  ; 9F23 fe28cf   ? 바로 U를 다시 읽으므로 계산한 B는 쓰이지 않는다
        LDA    #$04                     ; 9F26 8604     1000점
        JSR    award_points             ; 9F28 bd96ea
        BRA    pick_obj_end             ; 9F2B 200f     보통 점수를 건너뛴다
pick_obj_plain
        PSHS   U,X                      ; 9F2D 3450     객체와 표시 포인터를 보존
        LDB    heart_y                  ; 9F2F f628d0   위와 같이 쓰이지 않는 계산
        ADDB   #$10                     ; 9F32 cb10
        LDU    heart_x                  ; 9F34 fe28cf
        LDA    #$00                     ; 9F37 8600     200점
        JSR    award_points             ; 9F39 bd96ea
pick_obj_end
        PULS   X,U                      ; 9F3C 3550
        LDA    #$01                     ; 9F3E 8601     이 하트는 주웠음
        STA    ,X                       ; 9F40 a784
        RTS                             ; 9F42 39       한 프레임에 하나만
pick_hall
        LDA    #$03                     ; 9F43 8603     복도에는 물건 3개
        STA    <tmp_50                  ; 9F45 9750
        LDX    #items_hall1             ; 9F47 8e2993   방 1의 주웠음 표시
        LDY    #hall_items              ; 9F4A 108ee096 물건 스프라이트 3개의 주소
        LDA    <stage                   ; 9F4E 9671     방 1인지 방 3인지
        CMPA   #$01                     ; 9F50 8101
        BEQ    pick_hall_loop           ; 9F52 2703
        LDX    #items_hall3             ; 9F54 8e2996   방 3의 주웠음 표시
pick_hall_loop
        LDU    ,Y++                     ; 9F57 eea1     물건 스프라이트
        LDA    <<4,U                    ; 9F59 a644     물건과 주인공의 X 차이
        SUBA   obj0_x                   ; 9F5B b02c04
        ADDA   #$08                     ; 9F5E 8b08     -8..+7이면 겹침
        CMPA   #$0F                     ; 9F60 810f
        BHI    pick_hall_next           ; 9F62 2227
        LDA    <<6,U                    ; 9F64 a646     물건과 주인공의 Y 차이
        SUBA   obj0_y                   ; 9F66 b02c06
        ADDA   #$08                     ; 9F69 8b08     -8..+7이면 겹침
        CMPA   #$0F                     ; 9F6B 810f
        BHI    pick_hall_next           ; 9F6D 221c     Y가 멀다
        LDA    ,X                       ; 9F6F a684
        BNE    pick_hall_next           ; 9F71 2618     이미 주웠다
        JSR    snd_pickup               ; 9F73 bdbd93   물건을 줍는 소리
        LDD    #$0100                   ; 9F76 cc0100   A = 주웠음, B = 스프라이트 끔
        STA    ,X                       ; 9F79 a784     다시 와도 나오지 않는다
        STB    ,U                       ; 9F7B e7c4     화면에서 없앤다
        LDA    <<4,U                    ; 9F7D a644
        LDB    <<6,U                    ; 9F7F e646
        ADDB   #$10                     ; 9F81 cb10     점수는 물건보다 16픽셀 위에
        TFR    D,U                      ; 9F83 1f03
        LDA    #$04                     ; 9F85 8604     1000점
        JSR    award_points             ; 9F87 bd96ea
        RTS                             ; 9F8A 39       한 프레임에 하나만
pick_hall_next
        LEAX   <<1,X                    ; 9F8B 3001     다음 표시
        DEC    <tmp_50                  ; 9F8D 0a50
        BNE    pick_hall_loop           ; 9F8F 26c6     세 개를 모두 본다
        RTS                             ; 9F91 39

* ---- draw_hearts: 아직 줍지 않은 하트를 화면에 그리고 깜박인다
* 바닥 하트는 배경 타일 $B4, 객체 속 하트는 그 객체의 타일을 바꿔서, 복도의 물건은 스프라이트로 나타낸다.
* 방 번호에 따른 갈림은 pick_hearts와 같다. 방을 그릴 때($67ED)와 게임 중 매 프레임 불린다.
draw_hearts
        LDA    <stage                   ; 9F92 9671
        BEQ    loc_9FB3                 ; 9F94 271d     방 0
        CMPA   #$01                     ; 9F96 8101
        LBEQ   draw_hall                ; 9F98 102700f0 방 1: 복도
        CMPA   #$03                     ; 9F9C 8103
        LBEQ   draw_hall                ; 9F9E 102700ea 방 3: 복도
        CMPA   #$04                     ; 9FA2 8104
        BEQ    loc_9FBA                 ; 9FA4 2714     방 4
        CMPA   #$05                     ; 9FA6 8105
        BEQ    loc_9FC1                 ; 9FA8 2717     방 5
        CMPA   #$02                     ; 9FAA 8102
        BEQ    loc_9FC5                 ; 9FAC 2717     방 2
        CMPA   #$06                     ; 9FAE 8106
        BEQ    draw_floor               ; 9FB0 2717     방 6
        RTS                             ; 9FB2 39       방 7은 그릴 것이 없다
loc_9FB3
        LDA    <visits_room0            ; 9FB3 968d     방 0의 방문 카운터
draw_if_first
        CMPA   #$01                     ; 9FB5 8101
        BEQ    draw_floor               ; 9FB7 2710     첫 방문일 때만 그린다
        RTS                             ; 9FB9 39
loc_9FBA
        LDA    <visits_stage4           ; 9FBA 968e     방 4의 방문 카운터
        CMPA   #$01                     ; 9FBC 8101
        BEQ    draw_obj_hearts          ; 9FBE 277b     객체 속 하트만 있다
        RTS                             ; 9FC0 39
loc_9FC1
        LDA    <visits_room5            ; 9FC1 968f     방 5의 방문 카운터
        BRA    draw_if_first            ; 9FC3 20f0
loc_9FC5
        LDA    <visits_stage2           ; 9FC5 9690     방 2의 방문 카운터
        BRA    draw_if_first            ; 9FC7 20ec
draw_floor
        LDB    <stage                   ; 9FC9 d671     방 5인지 확인
        CMPB   #$05                     ; 9FCB c105
        BNE    loc_9FD4                 ; 9FCD 2605     방 5가 아니면 바로 바닥 하트로
        LDA    items_placed             ; 9FCF b628e3
        BEQ    draw_obj_hearts          ; 9FD2 2767     방 5는 물건 준비를 먼저 한 번 한다. 끝나면 여기로 돌아온다
loc_9FD4
        LDU    #heart_pos_tbl_a         ; 9FD4 cee09c   첫 회의 좌표표
        LDB    <loops_done              ; 9FD7 d683
        BEQ    loc_9FDE                 ; 9FD9 2703
        LDU    #heart_pos_tbl_b         ; 9FDB cee0a8   2회째부터의 좌표표
loc_9FDE
        LDA    <stage                   ; 9FDE 9671     방 번호로 좌표 목록을 고른다
        BNE    loc_9FE3                 ; 9FE0 2601     방 0은 방 1과 같은 항목
        INCA                            ; 9FE2 4c
loc_9FE3
        DECA                            ; 9FE3 4a
        LSLA                            ; 9FE4 48
        LDU    A,U                      ; 9FE5 eec6     이 방의 하트 좌표 목록
        LDB    #$08                     ; 9FE7 c608     8자리
        STB    <tmp_54                  ; 9FE9 d754
        LDB    <stage                   ; 9FEB d671     방 5만 자리 수가 다르다
        CMPB   #$05                     ; 9FED c105
        BNE    draw_loop                ; 9FEF 260a
        LDB    #$06                     ; 9FF1 c606     방 5: 2회째부터 6자리
        LDA    <loops_done              ; 9FF3 9683
        BNE    loc_9FF9                 ; 9FF5 2602
        LDB    #$07                     ; 9FF7 c607     방 5: 첫 회 7자리
loc_9FF9
        STB    <tmp_54                  ; 9FF9 d754     자리 수를 바꾼다
draw_loop
        CLRA                            ; 9FFB 4f
        LDB    ,U+                      ; 9FFC e6c0     X좌표
        ANDB   #$F8                     ; 9FFE c4f8
        LSLB                            ; A000 58       화면 줄 = X / 8, VRAM에서는 $20 간격
        ROLA                            ; A001 49
        LSLB                            ; A002 58
        ROLA                            ; A003 49
        STD    <tmp_50                  ; A004 dd50     줄 위치를 잠시 보관
        LDA    ,U+                      ; A006 a6c0     Y좌표
        LSRA                            ; A008 44       화면 칸 = Y / 8
        LSRA                            ; A009 44
        LSRA                            ; A00A 44
        STA    <tmp_52                  ; A00B 9752     줄 위치에 칸을 더한다
        LDD    <tmp_50                  ; A00D dc50
        ADDB   <tmp_52                  ; A00F db52
        ADCA   #$00                     ; A011 8900
        ADDD   #$3C00                   ; A013 c33c00   VRAM 시작 주소
        TFR    D,X                      ; A016 1f01     X = 이 하트의 VRAM 주소
        LDY    #heart_flags_m1          ; A018 108e2f2f 자리별 상태 배열
        LDB    <tmp_54                  ; A01C d654     남은 개수가 곧 배열 색인
        LEAY   B,Y                      ; A01E 31a5
        LDA    ,Y                       ; A020 a6a4
        BNE    loc_A036                 ; A022 2612     이미 주운 자리는 그리지 않는다
        LDB    #$C0                     ; A024 c6c0     색 $C0과 $C1을
        LDA    <frame_lo                ; A026 9622     8프레임마다 번갈아
        ANDA   #$08                     ; A028 8408
        BEQ    loc_A02E                 ; A02A 2702
        LDB    #$C1                     ; A02C c6c1     깜박임의 두 번째 색
loc_A02E
        LDA    #$B4                     ; A02E 86b4     하트 타일
        STA    ,X                       ; A030 a784
        STB    >-$400,X                 ; A032 e789fc00 색 RAM
loc_A036
        DEC    <tmp_54                  ; A036 0a54
        BNE    draw_loop                ; A038 26c1     다음 자리
        RTS                             ; A03A 39       바닥 하트 끝
draw_obj_hearts
        LDA    items_placed             ; A03B b628e3
        BNE    loc_A08B                 ; A03E 264b     이미 한 번 했다
        LDA    #$F4                     ; A040 86f4     방 4의 객체 타일 $F4
        STA    <tmp_51                  ; A042 9751
        LDA    <stage                   ; A044 9671     방 4인지 5인지
        CMPA   #$05                     ; A046 8105
        BNE    loc_A062                 ; A048 2618
        LDA    #$46                     ; A04A 8646     방 5의 물건 타일 $46
        STA    <tmp_51                  ; A04C 9751
        LDA    #$01                     ; A04E 8601     첫 회는 물건 1개
        STA    <tmp_50                  ; A050 9750
        LDU    #heart_objs_5a           ; A052 cee090
        LDA    <loops_done              ; A055 9683
        BEQ    draw_obj_loop            ; A057 271b
        LDA    #$02                     ; A059 8602     2회째부터 2개
        STA    <tmp_50                  ; A05B 9750
        LDU    #heart_objs_5b           ; A05D cee092
        BRA    draw_obj_loop            ; A060 2012     목록을 읽으러 간다
loc_A062
        LDA    #$06                     ; A062 8606     방 4 첫 회는 6개
        STA    <tmp_50                  ; A064 9750
        LDU    #heart_objs_4a           ; A066 cee074
        LDA    <loops_done              ; A069 9683
        BEQ    draw_obj_loop            ; A06B 2707
        LDA    #$08                     ; A06D 8608     방 4 2회째부터 8개
        STA    <tmp_50                  ; A06F 9750
        LDU    #heart_objs_4b           ; A071 cee080   2회째 객체 목록
draw_obj_loop
        LDX    ,U++                     ; A074 aec1     객체 주소
        LDA    <tmp_51                  ; A076 9651
        STA    <<8,X                    ; A078 a708     그 객체의 타일을 바꾼다
        DEC    <tmp_50                  ; A07A 0a50
        BNE    draw_obj_loop            ; A07C 26f6
        LDA    #$01                     ; A07E 8601     방마다 한 번만 한다
        STA    items_placed             ; A080 b728e3   객체 준비 완료
        LDA    <stage                   ; A083 9671
        CMPA   #$05                     ; A085 8105
        LBEQ   draw_floor               ; A087 1027ff3e 방 5는 바닥 하트도 그린다
loc_A08B
        RTS                             ; A08B 39       방 4는 바닥 하트가 없다
draw_hall
        LDA    hall_items_placed        ; A08C b628e8
        BNE    loc_A0CB                 ; A08F 263a     이미 놓았다
        LDA    #$03                     ; A091 8603     물건 3개
        STA    <tmp_50                  ; A093 9750     남은 물건 수
        LDX    #items_hall1             ; A095 8e2993   방 1의 주웠음 표시
        LDU    #hall_items              ; A098 cee096   스프라이트 주소 목록 (첫 항목만 쓴다)
        LDY    #hall1_item_pos          ; A09B 108ee154 방 1의 물건 좌표
        LDA    <stage                   ; A09F 9671     방 1인지 방 3인지
        CMPA   #$01                     ; A0A1 8101
        BEQ    loc_A0AC                 ; A0A3 2707
        LDX    #items_hall3             ; A0A5 8e2996   방 3의 주웠음 표시
        LDY    #hall3_item_pos          ; A0A8 108ee15a 방 3의 물건 좌표
loc_A0AC
        LDU    ,U                       ; A0AC eec4     첫 물건 스프라이트 $2FB8
draw_hall_loop
        LDD    #$F970                   ; A0AE ccf970   물건의 타일 $F9, 속성 $70
        STD    <<8,U                    ; A0B1 ed48
        LDD    ,Y++                     ; A0B3 eca1     X, Y좌표
        STA    <<4,U                    ; A0B5 a744
        STB    <<6,U                    ; A0B7 e746
        LDA    ,X+                      ; A0B9 a680     주웠는지 확인
        BNE    loc_A0C1                 ; A0BB 2604     주운 물건은 켜지 않는다
        LDA    #$01                     ; A0BD 8601     스프라이트를 켠다
        STA    ,U                       ; A0BF a7c4
loc_A0C1
        LEAU   <$20,U                   ; A0C1 33c820   작은 객체는 $20바이트 간격
        DEC    <tmp_50                  ; A0C4 0a50
        BNE    draw_hall_loop           ; A0C6 26e6     세 개를 모두 놓는다
        STA    hall_items_placed        ; A0C8 b728e8   A는 여기서 항상 0이 아니다. 다시 놓지 않게 한다
loc_A0CB
        RTS                             ; A0CB 39
