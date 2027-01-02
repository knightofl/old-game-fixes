* stage_intro.asm - $904E 부터

* ---- stage_intro_step: stage_ready가 서기 전의 방 시작 연출 (한 프레임)
* 방 0에서는 앉아 있던 주인공을 일으킨다. 앞 방에 던질 물건을 남기고 왔으면 100점씩 20번(2000점)을 더하고, 주인공을 점멸시키다가 조작을 시작하게 한다.
* mikie에 있는 시작 안내판과 시작 소리는 없다.
stage_intro_step
        JSR    too_many_visits          ; 904E bd9d62   방문 횟수가 많을 때의 추가 처리
        LDX    #obj0_ix                 ; 9051 8e2c10   주인공
        LDA    <stage                   ; 9054 9671     앉아서 시작하는 것은 방 0뿐
        BNE    loc_9094                 ; 9056 263c
        LDA    <<-8,X                   ; 9058 a618     주인공 타일
        CMPA   #$5A                     ; 905A 815a     $5A = 앉아 있는 그림
        BNE    loc_9094                 ; 905C 2636
        LDU    #anim_player             ; 905E cedbdd   걷기 애니메이션 표
        LDA    rank_row                 ; 9061 b631f5   앉아 있은 시간
        CMPA   #$20                     ; 9064 8120     32프레임 동안 그대로 앉아 있는다
        BCS    loc_908B                 ; 9066 2523
        BHI    loc_9082                 ; 9068 2218
        INC    obj14_on                 ; 906A 7c2f10   일어나는 순간: 빈 의자 obj14를 보인다
        LDA    <<2,X                    ; 906D a602     충돌 무시를 푼다
        ANDA   #$FE                     ; 906F 84fe
        STA    <<2,X                    ; 9071 a702
        LDA    #$03                     ; 9073 8603     3픽셀 위로 올려
        ADDA   <<-$0A,X                 ; 9075 ab16
        STA    <<-$0A,X                 ; 9077 a716     의자에서 일으킨다
        ADDA   #$10                     ; 9079 8b10     두 번째 스프라이트는 16픽셀 위
        STA    <$1E,X                   ; 907B a7881e
        LDB    #$03                     ; 907E c603     위를 보는 모습
        BRA    loc_9088                 ; 9080 2006
loc_9082
        CMPA   #$34                     ; 9082 8134     일어난 뒤 52프레임까지는
        BCS    loc_908B                 ; 9084 2505     잠깐 서 있는다
        BCC    loc_9094                 ; 9086 240c
loc_9088
        JSR    anim_set                 ; 9088 bd6660   선 모습으로 바꾼다
loc_908B
        INC    rank_row                 ; 908B 7c31f5   시간 +1
        JSR    calc_draw_flip           ; 908E bd98ea   화면 뒤집기 상태
        JMP    build_sprites            ; 9091 7e98fa   스프라이트 버퍼를 만들고 끝
loc_9094
        LDA    intro_bonus_cnt          ; 9094 b628d8   남긴 물건 보너스 (방을 나갈 때 $C27B가 0으로 만든다)
        CMPA   #$1E                     ; 9097 811e     $1E면 줄 보너스가 없다
        BEQ    loc_90B9                 ; 9099 271e
        LDA    <frame_lo                ; 909B 9622     4프레임마다 한 번
        ANDA   #$03                     ; 909D 8403
        BNE    loc_90B9                 ; 909F 2618
        INC    intro_bonus_cnt          ; 90A1 7c28d8   더한 횟수
        LDA    intro_bonus_cnt          ; 90A4 b628d8
        CMPA   #$14                     ; 90A7 8114     20번 = 2000점
        BNE    loc_90B0                 ; 90A9 2605
        LDA    #$1E                     ; 90AB 861e     $1E = 끝
        STA    intro_bonus_cnt          ; 90AD b728d8
loc_90B0
        LDD    #$040B                   ; 90B0 cc040b   작업 4, 인자 $0B = 100점 더하기
        JSR    post_task                ; 90B3 bd6643
        JSR    snd_letter               ; 90B6 bdbd52   점수 올라가는 소리
loc_90B9
        LDA    heart_goal               ; 90B9 b631f6   점멸 시간
        CMPA   #$60                     ; 90BC 8160     96프레임까지 점멸
        BHI    loc_90D1                 ; 90BE 2211
        ANDA   #$03                     ; 90C0 8403     4프레임마다 한 번
        CMPA   #$03                     ; 90C2 8103
        BNE    loc_90E7                 ; 90C4 2621
        LDA    <<-7,X                   ; 90C6 a619     색 번호를 바꿔 주인공을 점멸시킨다
        EORA   #$06                     ; 90C8 8806
        STA    <<-7,X                   ; 90CA a719
        STA    <$21,X                   ; 90CC a78821   두 번째 스프라이트도 같이
        BRA    loc_90E7                 ; 90CF 2016
loc_90D1
        INC    <stage_ready             ; 90D1 0c85     이제 조작을 시작한다
        LDA    <<-7,X                   ; 90D3 a619     주인공 색을 원래(0)로
        ANDA   #$F0                     ; 90D5 84f0
        STA    <<-7,X                   ; 90D7 a719
        STA    <$21,X                   ; 90D9 a78821   두 번째 스프라이트도 같이
        LDD    #$0000                   ; 90DC cc0000   연출에 쓴 카운터들을 비운다
        STD    rank_row                 ; 90DF fd31f5
        STA    name_col                 ; 90E2 b731f7   고함 뒤에 돌아갈 동작도 0으로
        BRA    loc_90EA                 ; 90E5 2003
loc_90E7
        INC    heart_goal               ; 90E7 7c31f6   점멸 시간 +1
loc_90EA
        JSR    demo_game_over_blink     ; 90EA bdbf82   데모일 때의 안내 글자
        JSR    calc_draw_flip           ; 90ED bd98ea   화면 뒤집기 상태
        JMP    build_sprites            ; 90F0 7e98fa   스프라이트 버퍼를 만들고 끝

* ---- state_shout: 주인공 동작 4 = 고함
* 첫 프레임에 자세를 잡고 고함이 닿은 것을 모두 검사한다. 16프레임 뒤 $31F7에 적어 둔 동작으로 돌아간다.
* 입 앞에 소리 물결 스프라이트(두 칸)를 따로 놓는다(방 2는 obj12, 다른 방은 obj11). mikie에서는 이 동작이 박치기로 바뀌고 물결 대신 머리 스프라이트를 옮긴다 (MAME 화면으로 확인).
state_shout
        LDA    name_tick                ; 90F3 b631f8   첫 프레임인가 ($31F8 = 지난 시간)
        LBNE   shout_hold               ; 90F6 102600a1 첫 프레임이 아니면 자세 유지로
        LDD    #$2820                   ; 90FA cc2820   좌우 고함 그림 (아래, 위 타일)
        STA    <<-8,X                   ; 90FD a718     첫 번째 스프라이트
        STB    <$20,X                   ; 90FF e78820   두 번째 스프라이트
        CLR    <want_dir_v              ; 9102 0f57     소리 물결의 Y 보정 (위아래 공통). 여기서는 임시 변수로 쓴다
        CLR    <cost_a                  ; 9104 0f58     소리 물결의 위쪽 칸만 더하는 Y 보정
        LDY    #$F830                   ; 9106 108ef830 위를 볼 때 위쪽 칸의 타일 $F8, 속성 $30
        CLRA                            ; 910A 4f       위아래를 볼 때 X 보정은 0
        LDB    <<-3,X                   ; 910B e61d     방향
        BEQ    shout_face_right         ; 910D 273a     오른쪽을 볼 때로
        CMPB   #$02                     ; 910F c102     2 = 왼쪽
        BEQ    shout_face_left          ; 9111 272c     왼쪽을 볼 때로
        LDA    <cost_a                  ; 9113 9658     위쪽 칸을
        ADDA   #$04                     ; 9115 8b04     4픽셀 더 위로
        STA    <cost_a                  ; 9117 9758     저장
        INC    <want_dir_v              ; 9119 0c57     전체를 1픽셀 위로
        LDU    #$1A12                   ; 911B ce1a12   위를 볼 때의 그림
        CMPB   #$03                     ; 911E c103     3 = 위
        BEQ    loc_9133                 ; 9120 2711
        LDY    #$F230                   ; 9122 108ef230 아래를 볼 때 위쪽 칸의 타일 $F2, 속성 $30
        LDU    #$1B13                   ; 9126 ce1b13   아래를 볼 때의 주인공 그림
        LDA    <cost_a                  ; 9129 9658     4를 더해 둔 값에서
        SUBA   #$08                     ; 912B 8008     8을 빼면 -4
        STA    <cost_a                  ; 912D 9758     위쪽 칸을 4픽셀 아래로
        DEC    <want_dir_v              ; 912F 0a57     1을 더해 둔 값에서
        DEC    <want_dir_v              ; 9131 0a57     2를 빼면 -1: 전체를 1픽셀 아래로
loc_9133
        TFR    U,D                      ; 9133 1f30     앞뒤 그림의 타일 둘
        STA    <<-8,X                   ; 9135 a718
        STB    <$20,X                   ; 9137 e78820
        LDB    #$70                     ; 913A c670     앞뒤를 볼 때의 속성
        CLRA                            ; 913C 4f       X 보정 0
        BRA    shout_place              ; 913D 2012     소리 물결 놓기로
shout_face_left
        LDY    #$F030                   ; 913F 108ef030 왼쪽: 위쪽 칸의 타일 $F0, 속성 $30
        LDB    #$30                     ; 9143 c630     주인공의 속성
        LDA    #$F3                     ; 9145 86f3     13픽셀 왼쪽
        BRA    shout_place              ; 9147 2008
shout_face_right
        LDY    #$F010                   ; 9149 108ef010 오른쪽: 위쪽 칸의 타일 $F0, 속성 $10
        LDB    #$10                     ; 914D c610     주인공의 속성
        LDA    #$0D                     ; 914F 860d     13픽셀 오른쪽
shout_place
        PSHS   B,A                      ; 9151 3406     A = X 보정, B = 주인공의 속성을 보관
        LDU    #obj12_ix                ; 9153 ce2eb0   방 2에서는 obj11이 춤추는 인물이므로 obj12를 쓴다
        LDA    <stage                   ; 9156 9671     방 번호
        CMPA   #$02                     ; 9158 8102
        BEQ    shout_place_go           ; 915A 2703     방 2이면 그대로
        LDU    #obj11_ix                ; 915C ce2e78   그 밖의 방은 obj11
shout_place_go
        PULS   A,B                      ; 915F 3506     보관한 값을 꺼낸다
        ADDA   <<-$0C,X                 ; 9161 ab14     주인공 X에 보정을 더해
        STA    <<-$0C,U                 ; 9163 a754     아래 칸
        STA    <$1C,U                   ; 9165 a7c81c   위 칸
        LDA    <<-$0A,X                 ; 9168 a616     주인공 Y
        ADDA   <want_dir_v              ; 916A 9b57     전체 보정
        STA    <<-$0A,U                 ; 916C a756     아래 칸
        ADDA   #$10                     ; 916E 8b10     위 칸은 16픽셀 위
        ADDA   <cost_a                  ; 9170 9b58     위 칸만의 보정
        STA    <$1E,U                   ; 9172 a7c81e   저장
        STY    <$20,U                   ; 9175 10afc820 위 칸의 타일과 속성
        LDY    #$4330                   ; 9179 108e4330 아래 칸은 타일 $43, 속성 $30
        STY    <<-8,U                   ; 917D 10af58   저장
        INC    <<-$10,U                 ; 9180 6c50     두 칸을 켠다 (0에서 1로)
        INC    <$18,U                   ; 9182 6cc818   두 번째 스프라이트
        STB    <<-7,X                   ; 9185 e719     두 스프라이트에 같은 속성
        STB    <$21,X                   ; 9187 e78821
        JSR    shout_enemies            ; 918A bd91d0   쫓아오는 상대를 맞혔나
        JSR    shout_room4              ; 918D bd92f5   방 4의 물건을 맞혔나
        JSR    shout_room5              ; 9190 bd937e   방 5의 물건을 맞혔나
        JSR    shout_secret             ; 9193 bd9447   방별 숨은 보너스를 맞혔나
        JSR    snd_shout                ; 9196 bdbd4d   고함 소리 (명령 $1D)
        BRA    shout_tick               ; 9199 2031
shout_hold
        CMPA   #$10                     ; 919B 8110     16프레임 동안 자세를 유지
        BCS    shout_tick               ; 919D 252d
        LDA    name_col                 ; 919F b631f7   고함 전의 동작으로 돌아간다
        STA    <<-$0F,X                 ; 91A2 a711
        LDA    <<-$0C,X                 ; 91A4 a614     머리 위치를 원래대로
        STA    <$1C,X                   ; 91A6 a7881c
        LDA    <<-$0A,X                 ; 91A9 a616
        ADDA   #$10                     ; 91AB 8b10     16픽셀 위
        STA    <$1E,X                   ; 91AD a7881e
        LDB    <<-3,X                   ; 91B0 e61d     지금 방향의
        LDU    #anim_player             ; 91B2 cedbdd   걷기 애니메이션으로 되돌린다
        JSR    anim_set                 ; 91B5 bd6660
        LDA    <stage                   ; 91B8 9671     소리 물결을 치운다
        CMPA   #$02                     ; 91BA 8102     방 2는
        BEQ    shout_clear12            ; 91BC 2708     obj12
        CLR    obj11_on                 ; 91BE 7f2e68   그 밖의 방은 obj11
        CLR    obj11_on2                ; 91C1 7f2e90   두 번째 스프라이트도
        BRA    shout_tick               ; 91C4 2006
shout_clear12
        CLR    obj12_on                 ; 91C6 7f2ea0   obj12를 끈다
        CLR    obj12_on2                ; 91C9 7f2ec8   두 번째 스프라이트도
shout_tick
        INC    name_tick                ; 91CC 7c31f8   시간 +1
        RTS                             ; 91CF 39
