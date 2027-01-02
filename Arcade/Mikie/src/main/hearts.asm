* hearts.asm - $9D8C 부터

* ---- pick_hearts: 주인공이 하트나 물건에 닿았는지 매 프레임 검사한다
* 방 0, 2, 5, 6: 바닥의 하트. 방 4: 객체 속의 하트. 방 5: 둘 다. 방 1, 3(복도): 물건 3개.
* 방 0, 2, 4, 5는 그 방의 방문 카운터($298D-$2990)가 1일 때만 검사한다.
* 한 프레임에 하트 하나만 처리한다.
pick_hearts
        LDA    <stage                   ; 9D8C 9671     방마다 하트가 놓인 방식이 다르다
        BEQ    loc_9DAD                 ; 9D8E 271d     방 0
        CMPA   #$01                     ; 9D90 8101
        LBEQ   pick_hall                ; 9D92 102701a8 방 1: 복도
        CMPA   #$03                     ; 9D96 8103
        LBEQ   pick_hall                ; 9D98 102701a2 방 3: 복도
        CMPA   #$04                     ; 9D9C 8104
        BEQ    loc_9DB4                 ; 9D9E 2714     방 4: 객체 속의 하트
        CMPA   #$05                     ; 9DA0 8105
        BEQ    loc_9DBD                 ; 9DA2 2719     방 5
        CMPA   #$02                     ; 9DA4 8102
        BEQ    loc_9DC1                 ; 9DA6 2719     방 2
        CMPA   #$06                     ; 9DA8 8106
        BEQ    pick_floor               ; 9DAA 2719     방 6은 방문 카운터를 보지 않는다
        RTS                             ; 9DAC 39       방 7에는 하트가 없다
loc_9DAD
        LDA    <visits_room0            ; 9DAD 968d     방 0의 방문 카운터
pick_if_first
        CMPA   #$01                     ; 9DAF 8101
        BEQ    pick_floor               ; 9DB1 2712     첫 방문일 때만 하트가 있다
        RTS                             ; 9DB3 39
loc_9DB4
        LDA    <visits_stage4           ; 9DB4 968e     방 4의 방문 카운터
        CMPA   #$01                     ; 9DB6 8101
        LBEQ   pick_objects             ; 9DB8 102700e0 바닥 하트 없이 바로 객체 검사로
        RTS                             ; 9DBC 39
loc_9DBD
        LDA    <visits_room5            ; 9DBD 968f     방 5의 방문 카운터
        BRA    pick_if_first            ; 9DBF 20ee
loc_9DC1
        LDA    <visits_stage2           ; 9DC1 9690     방 2의 방문 카운터
        BRA    pick_if_first            ; 9DC3 20ea
pick_floor
        LDB    #$08                     ; 9DC5 c608     바닥 하트는 방마다 8자리
        STB    <tmp_54                  ; 9DC7 d754     남은 자리 수
        LDY    #item_taken              ; 9DC9 108e28db 자리별 "주웠음" 표시 8바이트
        LDX    #obj0_ix                 ; 9DCD 8e2c10   주인공
        LDU    #heart_pos_tbl_a         ; 9DD0 cee258   첫 회의 하트 좌표표
        LDB    <loops_done              ; 9DD3 d683
        BEQ    loc_9DDA                 ; 9DD5 2703     loops_done가 0이면 첫 회
        LDU    #heart_pos_tbl_b         ; 9DD7 cee264   2회째부터는 하트가 더 많은 좌표표
loc_9DDA
        LDA    <stage                   ; 9DDA 9671
        BNE    loc_9DDF                 ; 9DDC 2601     표는 방 1부터 센다. 방 0은 방 1과 같은 첫 항목을 쓴다
        INCA                            ; 9DDE 4c       방 0을 방 1로 바꾼다
loc_9DDF
        DECA                            ; 9DDF 4a       방 번호 - 1이 색인
        LSLA                            ; 9DE0 48       포인터 하나가 2바이트
        LDU    A,U                      ; 9DE1 eec6     이 방의 좌표 목록
        LDB    <stage                   ; 9DE3 d671
        CMPB   #$05                     ; 9DE5 c105
        BNE    pick_loop                ; 9DE7 260c     방 5만 바닥 하트 수가 다르다
        LDB    #$06                     ; 9DE9 c606     2회째부터 6개
        STB    <tmp_54                  ; 9DEB d754
        LDB    <loops_done              ; 9DED d683
        BNE    pick_loop                ; 9DEF 2604     2회째부터는 6자리 그대로
        LDB    #$07                     ; 9DF1 c607     첫 회는 7자리
        STB    <tmp_54                  ; 9DF3 d754
pick_loop
        LDA    ,U                       ; 9DF5 a6c4     하트의 X좌표
        STA    heart_x                  ; 9DF7 b728cf   점수와 연출에 쓸 좌표
        SUBA   <<-$0C,X                 ; 9DFA a014     주인공 X와의 차이
        ADDA   #$08                     ; 9DFC 8b08     -8..+7이면 겹친 것
        CMPA   #$0F                     ; 9DFE 810f     범위 폭 16픽셀
        BHI    pick_next                ; 9E00 221e     X가 멀다
        CLRA                            ; 9E02 4f       하트의 VRAM 위치를 미리 계산: 줄 = X / 8
        LDB    ,U                       ; 9E03 e6c4
        ANDB   #$F8                     ; 9E05 c4f8     (X / 8) * 32 = (X & $F8) * 4
        LSLB                            ; 9E07 58
        ROLA                            ; 9E08 49
        LSLB                            ; 9E09 58       16비트로 두 번 민다
        ROLA                            ; 9E0A 49
        STD    <tmp_50                  ; 9E0B dd50     화면에서 지울 자리의 앞부분
        LDA    <<1,U                    ; 9E0D a641     하트의 Y좌표
        STA    heart_y                  ; 9E0F b728d0   점수와 연출에 쓸 좌표
        LDB    <stage                   ; 9E12 d671
        BNE    loc_9E18                 ; 9E14 2602     방 0만 다르다
        ADDA   #$08                     ; 9E16 8b08     방 0은 판정 위치가 8픽셀 위
loc_9E18
        SUBA   <<-$0A,X                 ; 9E18 a016     주인공 Y와의 차이
        ADDA   #$08                     ; 9E1A 8b08     범위를 0부터로 옮겨 한 번에 비교
        CMPA   #$0F                     ; 9E1C 810f
        BCS    pick_got                 ; 9E1E 2515     Y도 -8..+6이면 주웠다
pick_next
        CLR    heart_x                  ; 9E20 7f28cf   닿지 않았으니 좌표를 비운다
        CLR    heart_y                  ; 9E23 7f28d0   Y도 비운다
        LEAU   <<2,U                    ; 9E26 3342     다음 하트 좌표
        LEAY   <<1,Y                    ; 9E28 3121     다음 표시
        DEC    <tmp_54                  ; 9E2A 0a54
        BNE    pick_loop                ; 9E2C 26c7     남은 자리가 있으면 계속
        LDA    <stage                   ; 9E2E 9671     맞은 하트가 없었다
        CMPA   #$05                     ; 9E30 8105
        BEQ    pick_objects             ; 9E32 2768     방 5는 이어서 물건 속 하트도 본다
        RTS                             ; 9E34 39       방 5 외에는 끝
pick_got
        LDA    ,Y                       ; 9E35 a6a4
        BNE    pick_done                ; 9E37 265c     이미 주운 하트
        LDA    mark_x                   ; 9E39 b630dc   돌아다니는 보너스 표시의 위치
        LDB    mark_y                   ; 9E3C f630de   표시의 Y좌표
        SUBA   heart_x                  ; 9E3F b028cf   하트와 표시의 X 차이
        ADDA   #$08                     ; 9E42 8b08
        CMPA   #$0F                     ; 9E44 810f
        BHI    pick_plain               ; 9E46 221b     표시와 겹치지 않았다
        SUBB   heart_y                  ; 9E48 f028d0   하트와 표시의 Y 차이
        ADDB   #$08                     ; 9E4B cb08
        CMPB   #$0F                     ; 9E4D c10f
        BHI    pick_plain               ; 9E4F 2212
        INC    bonus_hearts             ; 9E51 7c28c1   보너스로 주운 하트 수
        INC    pickup_match             ; 9E54 7c28c0   이번 글자는 다른 색으로 나온다($8E0E)
        PSHS   U,Y                      ; 9E57 3460     목록과 표시 포인터를 보존
        LDU    heart_x                  ; 9E59 fe28cf   점수를 띄울 좌표
        LDA    #$04                     ; 9E5C 8604     보너스 하트는 1000점
        JSR    award_points             ; 9E5E bd96d8   점수 스프라이트를 띄우고 점수를 더한다
        BRA    pick_mark                ; 9E61 2009     보너스가 아닌 경우를 건너뛴다
pick_plain
        PSHS   U,Y                      ; 9E63 3460     목록과 표시 포인터를 보존
        LDU    heart_x                  ; 9E65 fe28cf   점수를 띄울 좌표
        CLRA                            ; 9E68 4f       보통 하트는 200점
        JSR    award_points             ; 9E69 bd96d8
pick_mark
        PULS   Y,U                      ; 9E6C 3560
        CLR    letter_req               ; 9E6E 7f28e6   글자는 하트가 도착한 뒤에 나온다
        LDA    #$01                     ; 9E71 8601     날아가는 연출을 요청
        STA    heart_fly                ; 9E73 b728d1
        STA    ,Y+                      ; 9E76 a7a0     이 하트는 주웠음
        LDA    <<1,U                    ; 9E78 a641     하트의 Y좌표
        LSRA                            ; 9E7A 44
        LSRA                            ; 9E7B 44
        LSRA                            ; 9E7C 44       Y / 8 = 줄 안의 칸
        STA    <tmp_52                  ; 9E7D 9752
        LDD    <tmp_50                  ; 9E7F dc50     앞에서 구한 줄 위치
        ADDB   <tmp_52                  ; 9E81 db52     줄 위치 + 칸
        ADCA   #$00                     ; 9E83 8900     올림수 처리
        STD    heart_vram_ofs           ; 9E85 fd28c2   하트가 있던 VRAM 자리($3C00 기준). 화면에서 지울 때 쓴다
        LDU    #heart_flags_m1          ; 9E88 ce2f2f   자리별 상태 배열
        LDB    <tmp_54                  ; 9E8B d654     남은 개수로 자리를 고른다
        LEAU   B,U                      ; 9E8D 33c5     자리에 해당하는 칸
        LDA    ,U                       ; 9E8F a6c4
        BNE    pick_done                ; 9E91 2602     이미 1 이상이면 그대로
        INC    ,U                       ; 9E93 6cc4     1 = 주웠음, 화면 처리는 $8CEB에서
pick_done
        LDA    <stage                   ; 9E95 9671
        CMPA   #$05                     ; 9E97 8105
        BEQ    pick_objects             ; 9E99 2701     방 5는 물건 속 하트도 검사
        RTS                             ; 9E9B 39       방 5 외에는 끝
pick_objects
        LDA    <stage                   ; 9E9C 9671     객체가 가지고 있던 하트를 줍는다 (방 4와 5)
        CMPA   #$05                     ; 9E9E 8105
        BNE    pick_objects_4           ; 9EA0 2624     방 4
        LDA    <loops_done              ; 9EA2 9683
        BNE    pick_objects_5b          ; 9EA4 2610     방 5의 2회째부터는 두 개
        LDU    #heart_open_7            ; 9EA6 ce2f37   첫 회는 물건이 하나
        LDX    #heart_done_7            ; 9EA9 8e28e2   주웠음 표시의 마지막 칸
        LDY    #heart_objs_5a           ; 9EAC 108ee24c 하트를 숨긴 객체 목록
        LDA    #$01                     ; 9EB0 8601     한 개만 검사
        STA    <tmp_50                  ; 9EB2 9750
        BRA    pick_obj_loop            ; 9EB4 202a     검사 시작
pick_objects_5b
        LDU    #heart_open_6            ; 9EB6 ce2f36   물건 두 개의 드러남 표시
        LDX    #item_taken_6            ; 9EB9 8e28e1   주웠음 표시의 마지막 두 칸
        LDY    #heart_objs_5b           ; 9EBC 108ee24e
        LDA    #$02                     ; 9EC0 8602     두 개 검사
        STA    <tmp_50                  ; 9EC2 9750
        BRA    pick_obj_loop            ; 9EC4 201a     검사 시작
pick_objects_4
        LDU    #heart_state             ; 9EC6 ce2f30   방 4의 드러남 표시. 여러 번 건드린 객체에 생긴다($9343)
        LDX    #item_taken              ; 9EC9 8e28db
        LDY    #heart_objs_4a           ; 9ECC 108ee230 첫 회는 객체 6개
        LDA    #$06                     ; 9ED0 8606     객체 수
        STA    <tmp_50                  ; 9ED2 9750
        LDA    <loops_done              ; 9ED4 9683     첫 회인지 확인
        BEQ    pick_obj_loop            ; 9ED6 2708
        LDY    #heart_objs_4b           ; 9ED8 108ee23c 2회째부터는 객체 8개
        LDA    #$08                     ; 9EDC 8608
        STA    <tmp_50                  ; 9EDE 9750
pick_obj_loop
        LDA    ,U+                      ; 9EE0 a6c0
        BNE    pick_obj_got             ; 9EE2 2609     하트가 드러난 객체
pick_obj_next
        LEAX   <<1,X                    ; 9EE4 3001     다음 주웠음 표시
        LEAY   <<2,Y                    ; 9EE6 3122     다음 객체 주소
        DEC    <tmp_50                  ; 9EE8 0a50
        BNE    pick_obj_loop            ; 9EEA 26f4     모든 객체를 본다
        RTS                             ; 9EEC 39       새로 주운 것 없음
pick_obj_got
        LDA    ,X                       ; 9EED a684
        BNE    pick_obj_next            ; 9EEF 26f3     이미 주웠다
        LDA    #$01                     ; 9EF1 8601     주인공과의 거리는 보지 않는다. 드러나는 순간 주운 것이 된다
        STA    heart_fly                ; 9EF3 b728d1   날아가는 연출을 요청
        LDU    ,Y                       ; 9EF6 eea4     하트를 가진 객체
        LDA    <<4,U                    ; 9EF8 a644     객체의 X좌표
        LDB    <<6,U                    ; 9EFA e646     객체의 Y좌표
        STD    heart_x                  ; 9EFC fd28cf   날아가기 시작할 자리
        SUBA   mark_x                   ; 9EFF b030dc   보너스 표시와 X 비교
        ADDA   #$08                     ; 9F02 8b08     -8..+7이면 겹침
        CMPA   #$0F                     ; 9F04 810f
        BHI    pick_obj_plain           ; 9F06 2220     겹치지 않음
        SUBB   mark_y                   ; 9F08 f030de   보너스 표시와 Y 비교
        ADDB   #$08                     ; 9F0B cb08     Y도 -8..+7
        CMPB   #$0F                     ; 9F0D c10f
        BHI    pick_obj_plain           ; 9F0F 2217
        INC    bonus_hearts             ; 9F11 7c28c1   보너스로 얻은 하트 수
        INC    pickup_match             ; 9F14 7c28c0   글자 색을 바꾸게 한다
        PSHS   U,X                      ; 9F17 3450     객체와 표시 포인터를 보존
        LDB    heart_y                  ; 9F19 f628d0   점수는 16픽셀 위에 띄우려 한 듯하지만
        ADDB   #$10                     ; 9F1C cb10
        LDU    heart_x                  ; 9F1E fe28cf   ? 바로 U를 다시 읽으므로 계산한 B는 쓰이지 않는다
        LDA    #$04                     ; 9F21 8604     1000점
        JSR    award_points             ; 9F23 bd96d8
        BRA    pick_obj_end             ; 9F26 200f     보통 점수를 건너뛴다
pick_obj_plain
        PSHS   U,X                      ; 9F28 3450     객체와 표시 포인터를 보존
        LDB    heart_y                  ; 9F2A f628d0   위와 같이 쓰이지 않는 계산
        ADDB   #$10                     ; 9F2D cb10
        LDU    heart_x                  ; 9F2F fe28cf
        LDA    #$00                     ; 9F32 8600     200점
        JSR    award_points             ; 9F34 bd96d8
pick_obj_end
        PULS   X,U                      ; 9F37 3550
        LDA    #$01                     ; 9F39 8601     이 하트는 주웠음
        STA    ,X                       ; 9F3B a784
        RTS                             ; 9F3D 39       한 프레임에 하나만
pick_hall
        LDA    #$03                     ; 9F3E 8603     복도에는 물건 3개
        STA    <tmp_50                  ; 9F40 9750
        LDX    #items_hall1             ; 9F42 8e2993   방 1의 주웠음 표시
        LDY    #hall_items              ; 9F45 108ee252 물건 스프라이트 3개의 주소
        LDA    <stage                   ; 9F49 9671     방 1인지 방 3인지
        CMPA   #$01                     ; 9F4B 8101
        BEQ    pick_hall_loop           ; 9F4D 2703
        LDX    #items_hall3             ; 9F4F 8e2996   방 3의 주웠음 표시
pick_hall_loop
        LDU    ,Y++                     ; 9F52 eea1     물건 스프라이트
        LDA    <<4,U                    ; 9F54 a644     물건과 주인공의 X 차이
        SUBA   obj0_x                   ; 9F56 b02c04
        ADDA   #$08                     ; 9F59 8b08     -8..+7이면 겹침
        CMPA   #$0F                     ; 9F5B 810f
        BHI    pick_hall_next           ; 9F5D 2227
        LDA    <<6,U                    ; 9F5F a646     물건과 주인공의 Y 차이
        SUBA   obj0_y                   ; 9F61 b02c06
        ADDA   #$08                     ; 9F64 8b08     -8..+7이면 겹침
        CMPA   #$0F                     ; 9F66 810f
        BHI    pick_hall_next           ; 9F68 221c     Y가 멀다
        LDA    ,X                       ; 9F6A a684
        BNE    pick_hall_next           ; 9F6C 2618     이미 주웠다
        JSR    snd_pickup               ; 9F6E bdbdb9   물건을 줍는 소리
        LDD    #$0100                   ; 9F71 cc0100   A = 주웠음, B = 스프라이트 끔
        STA    ,X                       ; 9F74 a784     다시 와도 나오지 않는다
        STB    ,U                       ; 9F76 e7c4     화면에서 없앤다
        LDA    <<4,U                    ; 9F78 a644
        LDB    <<6,U                    ; 9F7A e646
        ADDB   #$10                     ; 9F7C cb10     점수는 물건보다 16픽셀 위에
        TFR    D,U                      ; 9F7E 1f03
        LDA    #$04                     ; 9F80 8604     1000점
        JSR    award_points             ; 9F82 bd96d8
        RTS                             ; 9F85 39       한 프레임에 하나만
pick_hall_next
        LEAX   <<1,X                    ; 9F86 3001     다음 표시
        DEC    <tmp_50                  ; 9F88 0a50
        BNE    pick_hall_loop           ; 9F8A 26c6     세 개를 모두 본다
        RTS                             ; 9F8C 39

* ---- draw_hearts: 아직 줍지 않은 하트를 화면에 그리고 깜박인다
* 바닥 하트는 배경 타일 $B4, 객체 속 하트는 그 객체의 타일을 바꿔서, 복도의 물건은 스프라이트로 나타낸다.
* 방 번호에 따른 갈림은 pick_hearts와 같다. 방을 그릴 때($6804)와 게임 중 매 프레임 불린다.
draw_hearts
        LDA    <stage                   ; 9F8D 9671
        BEQ    loc_9FAE                 ; 9F8F 271d     방 0
        CMPA   #$01                     ; 9F91 8101
        LBEQ   draw_hall                ; 9F93 102700f0 방 1: 복도
        CMPA   #$03                     ; 9F97 8103
        LBEQ   draw_hall                ; 9F99 102700ea 방 3: 복도
        CMPA   #$04                     ; 9F9D 8104
        BEQ    loc_9FB5                 ; 9F9F 2714     방 4
        CMPA   #$05                     ; 9FA1 8105
        BEQ    loc_9FBC                 ; 9FA3 2717     방 5
        CMPA   #$02                     ; 9FA5 8102
        BEQ    loc_9FC0                 ; 9FA7 2717     방 2
        CMPA   #$06                     ; 9FA9 8106
        BEQ    draw_floor               ; 9FAB 2717     방 6
        RTS                             ; 9FAD 39       방 7은 그릴 것이 없다
loc_9FAE
        LDA    <visits_room0            ; 9FAE 968d     방 0의 방문 카운터
draw_if_first
        CMPA   #$01                     ; 9FB0 8101
        BEQ    draw_floor               ; 9FB2 2710     첫 방문일 때만 그린다
        RTS                             ; 9FB4 39
loc_9FB5
        LDA    <visits_stage4           ; 9FB5 968e     방 4의 방문 카운터
        CMPA   #$01                     ; 9FB7 8101
        BEQ    draw_obj_hearts          ; 9FB9 277b     객체 속 하트만 있다
        RTS                             ; 9FBB 39
loc_9FBC
        LDA    <visits_room5            ; 9FBC 968f     방 5의 방문 카운터
        BRA    draw_if_first            ; 9FBE 20f0
loc_9FC0
        LDA    <visits_stage2           ; 9FC0 9690     방 2의 방문 카운터
        BRA    draw_if_first            ; 9FC2 20ec
draw_floor
        LDB    <stage                   ; 9FC4 d671     방 5인지 확인
        CMPB   #$05                     ; 9FC6 c105
        BNE    loc_9FCF                 ; 9FC8 2605     방 5가 아니면 바로 바닥 하트로
        LDA    items_placed             ; 9FCA b628e3
        BEQ    draw_obj_hearts          ; 9FCD 2767     방 5는 물건 준비를 먼저 한 번 한다. 끝나면 여기로 돌아온다
loc_9FCF
        LDU    #heart_pos_tbl_a         ; 9FCF cee258   첫 회의 좌표표
        LDB    <loops_done              ; 9FD2 d683
        BEQ    loc_9FD9                 ; 9FD4 2703
        LDU    #heart_pos_tbl_b         ; 9FD6 cee264   2회째부터의 좌표표
loc_9FD9
        LDA    <stage                   ; 9FD9 9671     방 번호로 좌표 목록을 고른다
        BNE    loc_9FDE                 ; 9FDB 2601     방 0은 방 1과 같은 항목
        INCA                            ; 9FDD 4c
loc_9FDE
        DECA                            ; 9FDE 4a
        LSLA                            ; 9FDF 48
        LDU    A,U                      ; 9FE0 eec6     이 방의 하트 좌표 목록
        LDB    #$08                     ; 9FE2 c608     8자리
        STB    <tmp_54                  ; 9FE4 d754
        LDB    <stage                   ; 9FE6 d671     방 5만 자리 수가 다르다
        CMPB   #$05                     ; 9FE8 c105
        BNE    draw_loop                ; 9FEA 260a
        LDB    #$06                     ; 9FEC c606     방 5: 2회째부터 6자리
        LDA    <loops_done              ; 9FEE 9683
        BNE    loc_9FF4                 ; 9FF0 2602
        LDB    #$07                     ; 9FF2 c607     방 5: 첫 회 7자리
loc_9FF4
        STB    <tmp_54                  ; 9FF4 d754     자리 수를 바꾼다
draw_loop
        CLRA                            ; 9FF6 4f
        LDB    ,U+                      ; 9FF7 e6c0     X좌표
        ANDB   #$F8                     ; 9FF9 c4f8
        LSLB                            ; 9FFB 58       화면 줄 = X / 8, VRAM에서는 $20 간격
        ROLA                            ; 9FFC 49
        LSLB                            ; 9FFD 58
        ROLA                            ; 9FFE 49
        STD    <tmp_50                  ; 9FFF dd50     줄 위치를 잠시 보관
        LDA    ,U+                      ; A001 a6c0     Y좌표
        LSRA                            ; A003 44       화면 칸 = Y / 8
        LSRA                            ; A004 44
        LSRA                            ; A005 44
        STA    <tmp_52                  ; A006 9752     줄 위치에 칸을 더한다
        LDD    <tmp_50                  ; A008 dc50
        ADDB   <tmp_52                  ; A00A db52
        ADCA   #$00                     ; A00C 8900
        ADDD   #$3C00                   ; A00E c33c00   VRAM 시작 주소
        TFR    D,X                      ; A011 1f01     X = 이 하트의 VRAM 주소
        LDY    #heart_flags_m1          ; A013 108e2f2f 자리별 상태 배열
        LDB    <tmp_54                  ; A017 d654     남은 개수가 곧 배열 색인
        LEAY   B,Y                      ; A019 31a5
        LDA    ,Y                       ; A01B a6a4
        BNE    loc_A031                 ; A01D 2612     이미 주운 자리는 그리지 않는다
        LDB    #$C0                     ; A01F c6c0     색 $C0과 $C1을
        LDA    <frame_lo                ; A021 9622     8프레임마다 번갈아
        ANDA   #$08                     ; A023 8408
        BEQ    loc_A029                 ; A025 2702
        LDB    #$C1                     ; A027 c6c1     깜박임의 두 번째 색
loc_A029
        LDA    #$B4                     ; A029 86b4     하트 타일
        STA    ,X                       ; A02B a784
        STB    >-$400,X                 ; A02D e789fc00 색 RAM
loc_A031
        DEC    <tmp_54                  ; A031 0a54
        BNE    draw_loop                ; A033 26c1     다음 자리
        RTS                             ; A035 39       바닥 하트 끝
draw_obj_hearts
        LDA    items_placed             ; A036 b628e3
        BNE    loc_A086                 ; A039 264b     이미 한 번 했다
        LDA    #$F4                     ; A03B 86f4     방 4의 객체 타일 $F4
        STA    <tmp_51                  ; A03D 9751
        LDA    <stage                   ; A03F 9671     방 4인지 5인지
        CMPA   #$05                     ; A041 8105
        BNE    loc_A05D                 ; A043 2618
        LDA    #$46                     ; A045 8646     방 5의 물건 타일 $46
        STA    <tmp_51                  ; A047 9751
        LDA    #$01                     ; A049 8601     첫 회는 물건 1개
        STA    <tmp_50                  ; A04B 9750
        LDU    #heart_objs_5a           ; A04D cee24c
        LDA    <loops_done              ; A050 9683
        BEQ    draw_obj_loop            ; A052 271b
        LDA    #$02                     ; A054 8602     2회째부터 2개
        STA    <tmp_50                  ; A056 9750
        LDU    #heart_objs_5b           ; A058 cee24e
        BRA    draw_obj_loop            ; A05B 2012     목록을 읽으러 간다
loc_A05D
        LDA    #$06                     ; A05D 8606     방 4 첫 회는 6개
        STA    <tmp_50                  ; A05F 9750
        LDU    #heart_objs_4a           ; A061 cee230
        LDA    <loops_done              ; A064 9683
        BEQ    draw_obj_loop            ; A066 2707
        LDA    #$08                     ; A068 8608     방 4 2회째부터 8개
        STA    <tmp_50                  ; A06A 9750
        LDU    #heart_objs_4b           ; A06C cee23c   2회째 객체 목록
draw_obj_loop
        LDX    ,U++                     ; A06F aec1     객체 주소
        LDA    <tmp_51                  ; A071 9651
        STA    <<8,X                    ; A073 a708     그 객체의 타일을 바꾼다
        DEC    <tmp_50                  ; A075 0a50
        BNE    draw_obj_loop            ; A077 26f6
        LDA    #$01                     ; A079 8601     방마다 한 번만 한다
        STA    items_placed             ; A07B b728e3   객체 준비 완료
        LDA    <stage                   ; A07E 9671
        CMPA   #$05                     ; A080 8105
        LBEQ   draw_floor               ; A082 1027ff3e 방 5는 바닥 하트도 그린다
loc_A086
        RTS                             ; A086 39       방 4는 바닥 하트가 없다
draw_hall
        LDA    hall_items_placed        ; A087 b628e8
        BNE    loc_A0C6                 ; A08A 263a     이미 놓았다
        LDA    #$03                     ; A08C 8603     물건 3개
        STA    <tmp_50                  ; A08E 9750     남은 물건 수
        LDX    #items_hall1             ; A090 8e2993   방 1의 주웠음 표시
        LDU    #hall_items              ; A093 cee252   스프라이트 주소 목록 (첫 항목만 쓴다)
        LDY    #hall1_item_pos          ; A096 108ee310 방 1의 물건 좌표
        LDA    <stage                   ; A09A 9671     방 1인지 방 3인지
        CMPA   #$01                     ; A09C 8101
        BEQ    loc_A0A7                 ; A09E 2707
        LDX    #items_hall3             ; A0A0 8e2996   방 3의 주웠음 표시
        LDY    #hall3_item_pos          ; A0A3 108ee316 방 3의 물건 좌표
loc_A0A7
        LDU    ,U                       ; A0A7 eec4     첫 물건 스프라이트 $2FB8
draw_hall_loop
        LDD    #$F970                   ; A0A9 ccf970   물건의 타일 $F9, 속성 $70
        STD    <<8,U                    ; A0AC ed48
        LDD    ,Y++                     ; A0AE eca1     X, Y좌표
        STA    <<4,U                    ; A0B0 a744
        STB    <<6,U                    ; A0B2 e746
        LDA    ,X+                      ; A0B4 a680     주웠는지 확인
        BNE    loc_A0BC                 ; A0B6 2604     주운 물건은 켜지 않는다
        LDA    #$01                     ; A0B8 8601     스프라이트를 켠다
        STA    ,U                       ; A0BA a7c4
loc_A0BC
        LEAU   <$20,U                   ; A0BC 33c820   작은 객체는 $20바이트 간격
        DEC    <tmp_50                  ; A0BF 0a50
        BNE    draw_hall_loop           ; A0C1 26e6     세 개를 모두 놓는다
        STA    hall_items_placed        ; A0C3 b728e8   A는 여기서 항상 0이 아니다. 다시 놓지 않게 한다
loc_A0C6
        RTS                             ; A0C6 39
