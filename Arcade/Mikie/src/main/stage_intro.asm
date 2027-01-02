* stage_intro.asm - $9057 부터

* ---- stage_intro_step: stage_ready가 서기 전의 방 시작 연출 (한 프레임)
* 안내판을 띄우고, 방 0에서는 앉아 있던 주인공을 일으킨다. 앞 방에 던질 물건을 남기고 왔으면 100점씩 20번(2000점)을 더하고, 주인공을 점멸시키다가 조작을 시작하게 한다.
stage_intro_step
        LDA    <intro_panel             ; 9057 969b     안내판은 한 번만 그린다
        BNE    loc_9079                 ; 9059 261e
        JSR    snd_room_ready           ; 905B bdbdb4   방 시작 소리 (명령 $2A)
        INC    <intro_panel             ; 905E 0c9b     그렸다고 표시
        LDU    #intro_panel_tiles       ; 9060 cedbf8   안내판 그림 (타일, 색)
        LDX    #vram_intro_panel        ; 9063 8e3d72   안내판 위치
        LDB    #$0A                     ; 9066 c60a     가로 10칸
        STB    <tmp_50                  ; 9068 d750
loc_906A
        LDD    ,U++                     ; 906A ecc1     타일과 색 한 쌍
        STA    ,X                       ; 906C a784
        STB    >-$400,X                 ; 906E e789fc00
        LEAX   <$20,X                   ; 9072 308820   오른쪽 칸
        DEC    <tmp_50                  ; 9075 0a50
        BNE    loc_906A                 ; 9077 26f1
loc_9079
        JSR    too_many_visits          ; 9079 bd9d5d   방문 횟수가 많을 때의 추가 처리
        LDX    #obj0_ix                 ; 907C 8e2c10   주인공
        LDA    <stage                   ; 907F 9671     앉아서 시작하는 것은 방 0뿐
        BNE    loc_90BF                 ; 9081 263c
        LDA    <<-8,X                   ; 9083 a618     주인공 타일
        CMPA   #$5A                     ; 9085 815a     $5A = 앉아 있는 그림
        BNE    loc_90BF                 ; 9087 2636
        LDU    #anim_player             ; 9089 cedd71   걷기 애니메이션 표
        LDA    rank_row                 ; 908C b631f5   앉아 있은 시간
        CMPA   #$20                     ; 908F 8120     32프레임 동안 그대로 앉아 있는다
        BCS    loc_90B6                 ; 9091 2523
        BHI    loc_90AD                 ; 9093 2218
        INC    obj14_on                 ; 9095 7c2f10   일어나는 순간: 빈 의자 obj14를 보인다
        LDA    <<2,X                    ; 9098 a602     충돌 무시를 푼다
        ANDA   #$FE                     ; 909A 84fe
        STA    <<2,X                    ; 909C a702
        LDA    #$03                     ; 909E 8603     3픽셀 위로 올려
        ADDA   <<-$0A,X                 ; 90A0 ab16
        STA    <<-$0A,X                 ; 90A2 a716     의자에서 일으킨다
        ADDA   #$10                     ; 90A4 8b10     두 번째 스프라이트는 16픽셀 위
        STA    <$1E,X                   ; 90A6 a7881e
        LDB    #$03                     ; 90A9 c603     위를 보는 모습
        BRA    loc_90B3                 ; 90AB 2006
loc_90AD
        CMPA   #$34                     ; 90AD 8134     일어난 뒤 52프레임까지는
        BCS    loc_90B6                 ; 90AF 2505     잠깐 서 있는다
        BCC    loc_90BF                 ; 90B1 240c
loc_90B3
        JSR    anim_set                 ; 90B3 bd6679   선 모습으로 바꾼다
loc_90B6
        INC    rank_row                 ; 90B6 7c31f5   시간 +1
        JSR    calc_draw_flip           ; 90B9 bd98d8   화면 뒤집기 상태
        JMP    build_sprites            ; 90BC 7e98e8   스프라이트 버퍼를 만들고 끝
loc_90BF
        LDA    intro_bonus_cnt          ; 90BF b628d8   남긴 물건 보너스 (방을 나갈 때 $C382가 0으로 만든다)
        CMPA   #$1E                     ; 90C2 811e     $1E면 줄 보너스가 없다
        BEQ    loc_90E4                 ; 90C4 271e
        LDA    <frame_lo                ; 90C6 9622     4프레임마다 한 번
        ANDA   #$03                     ; 90C8 8403
        BNE    loc_90E4                 ; 90CA 2618
        INC    intro_bonus_cnt          ; 90CC 7c28d8   더한 횟수
        LDA    intro_bonus_cnt          ; 90CF b628d8
        CMPA   #$14                     ; 90D2 8114     20번 = 2000점
        BNE    loc_90DB                 ; 90D4 2605
        LDA    #$1E                     ; 90D6 861e     $1E = 끝
        STA    intro_bonus_cnt          ; 90D8 b728d8
loc_90DB
        LDD    #$040B                   ; 90DB cc040b   작업 4, 인자 $0B = 100점 더하기
        JSR    post_task                ; 90DE bd665c
        JSR    snd_letter               ; 90E1 bdbd78   점수 올라가는 소리
loc_90E4
        LDA    heart_goal               ; 90E4 b631f6   점멸 시간
        CMPA   #$60                     ; 90E7 8160     96프레임까지 점멸
        BHI    loc_90FC                 ; 90E9 2211
        ANDA   #$03                     ; 90EB 8403     4프레임마다 한 번
        CMPA   #$03                     ; 90ED 8103
        BNE    loc_913A                 ; 90EF 2649
        LDA    <<-7,X                   ; 90F1 a619     색 번호를 바꿔 주인공을 점멸시킨다
        EORA   #$06                     ; 90F3 8806
        STA    <<-7,X                   ; 90F5 a719
        STA    <$21,X                   ; 90F7 a78821   두 번째 스프라이트도 같이
        BRA    loc_913A                 ; 90FA 203e
loc_90FC
        INC    <stage_ready             ; 90FC 0c85     이제 조작을 시작한다
        LDA    <<-7,X                   ; 90FE a619     주인공 색을 원래(0)로
        ANDA   #$F0                     ; 9100 84f0
        STA    <<-7,X                   ; 9102 a719
        STA    <$21,X                   ; 9104 a78821   두 번째 스프라이트도 같이
        LDD    #$0000                   ; 9107 cc0000   연출에 쓴 카운터들을 비운다
        STD    rank_row                 ; 910A fd31f5
        STA    name_col                 ; 910D b731f7   박치기 뒤에 돌아갈 동작도 0으로
        LDA    <intro_panel             ; 9110 969b     안내판이 그려져 있나
        CMPA   #$01                     ; 9112 8101
        BNE    loc_913D                 ; 9114 2627
        INC    <intro_panel             ; 9116 0c9b     지웠다고 표시
        LDU    #vram_intro_panel        ; 9118 ce3d72   안내판 위치
        LDB    #$0A                     ; 911B c60a     가로 10칸
        STB    <tmp_50                  ; 911D d750
        LDB    #$E0                     ; 911F c6e0     앞쪽 칸들의 바닥 색
loc_9121
        LDA    #$6A                     ; 9121 866a     빈 바닥 타일
        STA    ,U                       ; 9123 a7c4
        STB    >-$400,U                 ; 9125 e7c9fc00 바닥 색
        LEAU   <$20,U                   ; 9129 33c820
        DEC    <tmp_50                  ; 912C 0a50     다 지웠나
        BEQ    loc_913D                 ; 912E 270d
        LDA    <tmp_50                  ; 9130 9650     절반을 지난 뒤로는
        CMPA   #$05                     ; 9132 8105
        BNE    loc_9121                 ; 9134 26eb
        LDB    #$60                     ; 9136 c660     좌우가 반대인 바닥 색으로
        BRA    loc_9121                 ; 9138 20e7
loc_913A
        INC    heart_goal               ; 913A 7c31f6   점멸 시간 +1
loc_913D
        JSR    demo_game_over_blink     ; 913D bdc089   데모일 때의 안내 글자
        JSR    calc_draw_flip           ; 9140 bd98d8   화면 뒤집기 상태
        JMP    build_sprites            ; 9143 7e98e8   스프라이트 버퍼를 만들고 끝

* ---- state_headbutt: 주인공 동작 4 = 박치기
* 첫 프레임에 자세를 잡고 부딪힌 것을 모두 검사한다. 16프레임 뒤 $31F7에 적어 둔 동작으로 돌아간다.
state_headbutt
        LDA    name_tick                ; 9146 b631f8   첫 프레임인가 ($31F8 = 지난 시간)
        BNE    loc_919C                 ; 9149 2651
        LDD    #$2820                   ; 914B cc2820   좌우 박치기 그림 (아래, 위 타일)
        STA    <<-8,X                   ; 914E a718     첫 번째 스프라이트
        STB    <$20,X                   ; 9150 e78820   두 번째 스프라이트
        LDA    <<-$0C,X                 ; 9153 a614     두 번째 스프라이트의 기준 X
        LDB    <<-3,X                   ; 9155 e61d     방향
        BEQ    loc_9178                 ; 9157 271f     0 = 오른쪽
        CMPB   #$02                     ; 9159 c102     2 = 왼쪽
        BEQ    loc_9172                 ; 915B 2715
        LDU    #$1A12                   ; 915D ce1a12   위를 볼 때의 그림
        CMPB   #$03                     ; 9160 c103     3 = 위
        BEQ    loc_9167                 ; 9162 2703
        LDU    #$1B13                   ; 9164 ce1b13   아래를 볼 때의 그림
loc_9167
        TFR    U,D                      ; 9167 1f30     앞뒤 그림의 타일 둘
        STA    <<-8,X                   ; 9169 a718
        STB    <$20,X                   ; 916B e78820
        LDB    #$70                     ; 916E c670     앞뒤를 볼 때의 속성
        BRA    loc_9186                 ; 9170 2014
loc_9172
        LDB    #$30                     ; 9172 c630     왼쪽을 볼 때의 속성
        SUBA   #$06                     ; 9174 8006     머리를 왼쪽으로 6픽셀 내민다
        BRA    loc_917C                 ; 9176 2004
loc_9178
        LDB    #$10                     ; 9178 c610     오른쪽을 볼 때의 속성
        ADDA   #$06                     ; 917A 8b06     머리를 오른쪽으로 6픽셀 내민다
loc_917C
        STA    <$1C,X                   ; 917C a7881c   머리 위치
        LDA    <<-$0A,X                 ; 917F a616     머리는 평소보다 4픽셀 낮은
        ADDA   #$0C                     ; 9181 8b0c     12픽셀 위
        STA    <$1E,X                   ; 9183 a7881e
loc_9186
        STB    <<-7,X                   ; 9186 e719     두 스프라이트에 같은 속성
        STB    <$21,X                   ; 9188 e78821
        JSR    headbutt_enemies         ; 918B bd91bd   쫓아오는 상대를 맞혔나
        JSR    headbutt_room4           ; 918E bd92e1   방 4의 물건을 맞혔나
        JSR    headbutt_room5           ; 9191 bd936a   방 5의 물건을 맞혔나
        JSR    headbutt_secret          ; 9194 bd9433   방별 숨은 보너스를 맞혔나
        JSR    snd_headbutt             ; 9197 bdbd73   박치기 소리 (명령 $1D)
        BRA    loc_91B9                 ; 919A 201d
loc_919C
        CMPA   #$10                     ; 919C 8110     16프레임 동안 자세를 유지
        BCS    loc_91B9                 ; 919E 2519
        LDA    name_col                 ; 91A0 b631f7   박치기 전의 동작으로 돌아간다
        STA    <<-$0F,X                 ; 91A3 a711
        LDA    <<-$0C,X                 ; 91A5 a614     머리 위치를 원래대로
        STA    <$1C,X                   ; 91A7 a7881c
        LDA    <<-$0A,X                 ; 91AA a616
        ADDA   #$10                     ; 91AC 8b10     16픽셀 위
        STA    <$1E,X                   ; 91AE a7881e
        LDB    <<-3,X                   ; 91B1 e61d     지금 방향의
        LDU    #anim_player             ; 91B3 cedd71   걷기 애니메이션으로 되돌린다
        JSR    anim_set                 ; 91B6 bd6679
loc_91B9
        INC    name_tick                ; 91B9 7c31f8   시간 +1
        RTS                             ; 91BC 39
