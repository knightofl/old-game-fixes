* scene_ending.asm - $BDC3 부터

* ---- secret_copyright: 데모에서 특정 조작을 네 번 하면 숨은 문구를 잠깐 보여준다
* "THIS SOFTWARE IS / AN ORIGINAL PRODUCT / OF KONAMI". START1을 누르는 순간 1P 위 + 2P 아래만 눌려 있으면 한 번으로 센다($6F04).
* 네 번이면 $2FBB = 8이 되고($6F26), 여기서 매번 줄여 가며 그리다가 0이 되면 지운다.
secret_copyright
        LDA    secret_timer             ; BDC3 b62fbb   남은 횟수
        BEQ    loc_BE09                 ; BDC6 2741     요청이 없으면 끝
        DEC    secret_timer             ; BDC8 7a2fbb   하나 줄이고
        BEQ    secret_erase             ; BDCB 2724     0이 되었으면 지운다
        LDU    #secret_text1            ; BDCD cef370   첫째 줄
        BSR    secret_line              ; BDD0 8d08
        LDU    #secret_text2            ; BDD2 cef383   둘째 줄
        BSR    secret_line              ; BDD5 8d03
        LDU    #secret_text3            ; BDD7 cef399   셋째 줄은 아래로 이어서

* ---- secret_line: 문구 한 줄을 그린다. U = 화면 위치(2바이트), 글자..., $3F
secret_line
        LDX    ,U++                     ; BDDA aec1     화면 위치
        LDB    #$C4                     ; BDDC c6c4     색 속성
secret_char
        LDA    ,U+                      ; BDDE a6c0     다음 글자
        CMPA   #$3F                     ; BDE0 813f     $3F = 끝
        BEQ    loc_BE09                 ; BDE2 2725
        SUBA   #$30                     ; BDE4 8030     ASCII에서 $30을 빼면 타일 번호 (@ = 빈칸 $10)
        STA    ,X                       ; BDE6 a784     비디오 RAM에 글자
        STB    >-$400,X                 ; BDE8 e789fc00 색 RAM
        LEAX   <$20,X                   ; BDEC 308820   다음 글자 자리
        BRA    secret_char              ; BDEF 20ed

* ---- secret_erase: 숨은 문구 세 줄을 빈칸으로 덮는다
secret_erase
        LDX    #vram_secret1            ; BDF1 8e3c9a   첫째 줄
        BSR    secret_erase_line        ; BDF4 8d08
        LDX    #vram_secret2            ; BDF6 8e3c97   둘째 줄
        BSR    secret_erase_line        ; BDF9 8d03
        LDX    #vram_secret3            ; BDFB 8e3c94   셋째 줄은 아래로 이어서

* ---- secret_erase_line: X부터 24글자를 빈칸으로 채운다. 색 RAM은 그대로 둔다
secret_erase_line
        LDD    #$1018                   ; BDFE cc1018   A = 빈칸 타일 $10, B = 24글자
secret_blank
        STA    ,X                       ; BE01 a784     빈칸 한 글자
        LEAX   <$20,X                   ; BE03 308820   다음 글자 자리
        DECB                            ; BE06 5a
        BNE    secret_blank             ; BE07 26f8
loc_BE09
        RTS                             ; BE09 39

* ---- garden_scenery: 방 6에서 기다리는 인물과 위쪽을 흐르는 두 물체를 처리한다
* 흐르는 물체(타일 $A8/$A9와 $AA)는 구름이다. 화면 끝에 닿으면 준비 표시를 지워 처음 위치에서 다시 시작한다.
garden_scenery
        LDA    cloud1_ready             ; BE0A b62eb3   물체 1이 준비되었는가
        BNE    cloud2_check             ; BE0D 2649     이미 놓았으면 건너뛴다
        LDX    #obj13_ix                ; BE0F 8e2ee8   기다리는 인물
        LDA    #$01                     ; BE12 8601     두 스프라이트를 켠다
        STA    <<-$10,X                 ; BE14 a710
        STA    <$18,X                   ; BE16 a78818
        LDB    #$04                     ; BE19 c604     제자리 애니메이션 4번
        LDU    #npc_anims               ; BE1B cedc8b   기다리는 인물의 애니메이션 표
        JSR    anim_set                 ; BE1E bd6679
        LDX    #obj13_ix                ; BE21 8e2ee8   자리: X = $90, Y = $A0
        LDD    #$A0B0                   ; BE24 cca0b0   아래쪽 Y = $A0, 위쪽 Y = $B0
        STA    <<-$0A,X                 ; BE27 a716     아래쪽 스프라이트
        STB    <$1E,X                   ; BE29 e7881e   위쪽 스프라이트
        LDA    #$90                     ; BE2C 8690     가로 위치
        STA    <<-$0C,X                 ; BE2E a714
        STA    <$1C,X                   ; BE30 a7881c
        LDX    #obj12_ix                ; BE33 8e2eb0   흐르는 물체 1은 옆으로 두 칸
        LDA    #$02                     ; BE36 8602
        STA    <tmp_50                  ; BE38 9750     스프라이트 두 개
        LDU    #cloud1_sprites          ; BE3A cef3a5   X, Y, 타일, 속성 목록
cloud1_setup
        LDA    #$01                     ; BE3D 8601     두 칸 모두 켠다
        STA    <<-$10,X                 ; BE3F a710     첫 스프라이트
        STA    <$18,X                   ; BE41 a78818
        STA    cloud1_ready             ; BE44 b72eb3   준비 완료
        LDD    ,U++                     ; BE47 ecc1     X, Y
        STA    <<-$0C,X                 ; BE49 a714
        STB    <<-$0A,X                 ; BE4B e716
        LDD    ,U++                     ; BE4D ecc1     타일과 속성
        STD    <<-8,X                   ; BE4F ed18
        LEAX   <$28,X                   ; BE51 308828   두 번째 스프라이트는 +$28
        DEC    <tmp_50                  ; BE54 0a50
        BNE    cloud1_setup             ; BE56 26e5
cloud2_check
        LDA    cloud2_ready             ; BE58 b62fcc   흐르는 물체 2
        BNE    garden_drift             ; BE5B 2616     준비되었으면 바로 이동으로
        LDX    #sub0_ix                 ; BE5D 8e2fc8   한 칸짜리(sub0)
        LDA    #$01                     ; BE60 8601     켜고 준비 표시도 1로
        STA    <<-$10,X                 ; BE62 a710
        STA    cloud2_ready             ; BE64 b72fcc   준비 완료
        LDD    #$AA70                   ; BE67 ccaa70   타일 $AA, 속성 $70
        STD    <<-8,X                   ; BE6A ed18
        LDD    #$08C8                   ; BE6C cc08c8   왼쪽 X = 8, Y = $C8에서 시작
        STA    <<-$0C,X                 ; BE6F a714
        STB    <<-$0A,X                 ; BE71 e716

* ---- garden_drift: 기다리는 인물의 애니메이션과 흐르는 물체 이동 (방 6, 7 공용)
* 처음 위치를 넣을 때 X의 하위 바이트는 그대로 두므로, 물체 1은 시작 X = 끝 X($F8)인데도 몇 프레임 뒤 $F9로 넘어가 다시 흐른다.
garden_drift
        LDA    scene_on                 ; BE73 b62c29   방 7의 연출 중에는
        BNE    loc_BE7E                 ; BE76 2606
        LDX    #obj13_ix                ; BE78 8e2ee8   연출 쪽이 인물을 움직인다
        JSR    anim_step                ; BE7B bd6680
loc_BE7E
        LDX    #obj12_ix                ; BE7E 8e2eb0   흐르는 물체 1
        LDD    <<-$0C,X                 ; BE81 ec14     프레임당 3/16픽셀 오른쪽으로
        ADDD   #$0030                   ; BE83 c30030
        STD    <<-$0C,X                 ; BE86 ed14
        ADDA   #$10                     ; BE88 8b10     오른쪽 절반은 16픽셀 옆
        STA    <$1C,X                   ; BE8A a7881c
        LDA    <<-$0C,X                 ; BE8D a614     X $F8에 오면
        CMPA   #$F8                     ; BE8F 81f8     화면 오른쪽 끝
        BNE    loc_BE99                 ; BE91 2606
        CLR    obj12_on                 ; BE93 7f2ea0   끄고
        CLR    cloud1_ready             ; BE96 7f2eb3   다시 준비하게 한다
loc_BE99
        LDX    #sub0_ix                 ; BE99 8e2fc8   흐르는 물체 2
        LDD    <<-$0C,X                 ; BE9C ec14     프레임당 1/4픽셀 오른쪽으로
        ADDD   #$0040                   ; BE9E c30040
        STD    <<-$0C,X                 ; BEA1 ed14
        LDA    <<-$0C,X                 ; BEA3 a614     X $E8에 오면
        CMPA   #$E8                     ; BEA5 81e8     화면 오른쪽 끝
        BNE    ending_ride              ; BEA7 2606
        CLR    sub0_on                  ; BEA9 7f2fb8   끄고
        CLR    cloud2_ready             ; BEAC 7f2fcc   다시 준비하게 한다

* ---- ending_ride: 방 7의 빨간 자동차(obj1)을 처리한다
* 왼쪽에서 들어와 X = $78에 서고, 두 사람이 타면(scene_boarded) $90프레임 떨다가 오른쪽으로 떠난다. 다 떠나면 ending_done을 켠다.
ending_ride
        LDA    car_state                ; BEAF b628ea   0이면 아직 나올 때가 아니다
        BEQ    loc_BEF7                 ; BEB2 2743     나올 때가 아니면 끝
        LDX    #obj1_ix                 ; BEB4 8e2c48
        LDA    car_ready                ; BEB7 b62c4b   준비되었으면 이동으로
        BNE    ride_move                ; BEBA 263c     이미 놓았으면 이동
        LDA    #$02                     ; BEBC 8602     스프라이트 두 개
        STA    <tmp_50                  ; BEBE 9750
        LDU    #ride_sprites_in         ; BEC0 cef3ad   들어올 때의 그림 (빈 탈것)
        LDA    scene_boarded            ; BEC3 b631ff   두 사람이 탔으면
        BEQ    ride_setup               ; BEC6 2703     아직 안 탔으면 빈 그림
        LDU    #ride_sprites_out        ; BEC8 cef3b5   탄 그림을 서 있던 자리에
ride_setup
        LDA    #$01                     ; BECB 8601     두 칸 모두 켠다
        STA    <<-$10,X                 ; BECD a710     첫 스프라이트
        STA    <$18,X                   ; BECF a78818
        STA    car_ready                ; BED2 b72c4b   준비 완료
        LDD    ,U++                     ; BED5 ecc1     X, Y
        STA    <<-$0C,X                 ; BED7 a714
        STB    <<-$0A,X                 ; BED9 e716
        LDD    ,U++                     ; BEDB ecc1     타일과 속성
        STD    <<-8,X                   ; BEDD ed18
        LEAX   <$28,X                   ; BEDF 308828   두 번째 스프라이트
        DEC    <tmp_50                  ; BEE2 0a50
        BNE    ride_setup               ; BEE4 26e5
        LDD    #$D0D0                   ; BEE6 ccd0d0   우선순위 비트를 켠 색 네 칸:
        LDU    #$5050                   ; BEE9 ce5050   이 칸들은 스프라이트보다 앞에 보인다
        LDX    #cram_scene_front1       ; BEEC 8e3975   첫 두 칸의 주소
        LDY    #cram_scene_front2       ; BEEF 108e3a95 둘째 두 칸의 주소
        STD    ,X                       ; BEF3 ed84     첫 두 칸
        STU    ,Y                       ; BEF5 efa4     둘째 두 칸
loc_BEF7
        RTS                             ; BEF7 39
ride_move
        LDA    car_state                ; BEF8 b628ea   이미 섰는가
        CMPA   #$02                     ; BEFB 8102     섰으면
        BEQ    ride_wait                ; BEFD 271a
        LDX    #obj1_ix                 ; BEFF 8e2c48   들어오는 중
        LDD    <<-$0C,X                 ; BF02 ec14
        ADDD   #$00FF                   ; BF04 c300ff   프레임당 약 1픽셀 오른쪽으로 (X는 $F8에서 0으로 돌아 들어온다)
        STD    <<-$0C,X                 ; BF07 ed14
        ADDA   #$10                     ; BF09 8b10     오른쪽 절반은 16픽셀 옆
        STA    <$1C,X                   ; BF0B a7881c
        LDA    <<-$0C,X                 ; BF0E a614
        CMPA   #$78                     ; BF10 8178     가운데 X $78에 오면
        BNE    loc_BEF7                 ; BF12 26e3     아직 가는 중
        LDA    #$02                     ; BF14 8602     선다
        STA    car_state                ; BF16 b728ea
ride_wait
        LDA    scene_boarded            ; BF19 b631ff   두 사람이 탔는가
        BEQ    loc_BEF7                 ; BF1C 27d9     아직이면 기다린다
        LDA    car_shake_time           ; BF1E b62c4c   처음 온 것이면
        BNE    ride_shake               ; BF21 2609
        CLR    car_ready                ; BF23 7f2c4b   탄 그림으로 다시 준비
        JSR    ending_ride              ; BF26 bdbeaf   자기 자신을 불러 스프라이트를 새로 놓는다
        JSR    snd_ending_ride          ; BF29 bdbd4b   떠나는 음악
ride_shake
        LDA    car_shake_time           ; BF2C b62c4c   $90프레임 동안
        CMPA   #$90                     ; BF2F 8190     떠는 시간이 끝났는가
        BEQ    ride_leave               ; BF31 2724     떨고 나면 출발
        INC    car_shake_time           ; BF33 7c2c4c   떤 시간
        INC    car_shake_step           ; BF36 7c2c4d   8프레임 주기
        LDX    #obj1_ix                 ; BF39 8e2c48
        LDA    car_shake_step           ; BF3C b62c4d
        CMPA   #$04                     ; BF3F 8104     4프레임째
        BEQ    loc_BF48                 ; BF41 2705
        CMPA   #$08                     ; BF43 8108     8프레임째
        BEQ    loc_BF4E                 ; BF45 2707
        RTS                             ; BF47 39
loc_BF48
        INC    <<-$0C,X                 ; BF48 6c14     1픽셀 오른쪽
        INC    <$1C,X                   ; BF4A 6c881c   두 번째 스프라이트도
        RTS                             ; BF4D 39
loc_BF4E
        DEC    <<-$0C,X                 ; BF4E 6a14     1픽셀 왼쪽
        DEC    <$1C,X                   ; BF50 6a881c   두 번째 스프라이트도
        CLR    car_shake_step           ; BF53 7f2c4d   주기를 처음부터
        RTS                             ; BF56 39
ride_leave
        LDX    #obj1_ix                 ; BF57 8e2c48
        LDD    <<-$0C,X                 ; BF5A ec14
        ADDD   #$00FF                   ; BF5C c300ff   프레임당 약 1픽셀 오른쪽으로
        STD    <<-$0C,X                 ; BF5F ed14
        ADDA   #$10                     ; BF61 8b10     오른쪽 절반
        STA    <$1C,X                   ; BF63 a7881c
        LDA    <<-$0C,X                 ; BF66 a614
        CMPA   #$F8                     ; BF68 81f8     화면 끝 X $F8에 닿으면
        BNE    loc_BF81                 ; BF6A 2615
        LDD    #$0000                   ; BF6C cc0000   연출에 쓴 값을 모두 지운다
        STA    scene_on                 ; BF6F b72c29   연출 중 표시
        STA    obj1_on                  ; BF72 b72c38   탈것을 끈다
        STA    car_state                ; BF75 b728ea   등장 표시
        STA    scene_boarded            ; BF78 b731ff   탑승 표시
        STD    car_ready                ; BF7B fd2c4b   car_ready와 car_shake_time
        INC    ending_done              ; BF7E 7c2eea   연출 끝
loc_BF81
        RTS                             ; BF81 39

* ---- ending_scene: 방 7의 엔딩 연출을 한 프레임 진행한다 ($690E에서 부른다)
* 배경을 움직인 뒤 end_step에 따라 여덟 단계를 거친다. 주인공(obj0)이 문 앞에서 기다리는 인물(obj13)에게 다가간다.
ending_scene
        JSR    garden_drift             ; BF82 bdbe73   배경과 흐르는 물체
        LDU    #end_step_tbl            ; BF85 cef3bd   단계별 처리 표
        LDA    end_step                 ; BF88 b62c20   지금 단계
        LSLA                            ; BF8B 48
        JMP    [A,U]                    ; BF8C 6ed6

* ---- end_step0: 연출 준비. 추적자를 지우고 두 사람을 제자리에 놓는다
end_step0
        LDD    #$0000                   ; BF8E cc0000   D = 0, 지우는 데 쓴다
        STA    obj1_on                  ; BF91 b72c38   추적자들을 없앤다
        STA    obj2_on                  ; BF94 b72c70
        STA    obj3_on                  ; BF97 b72ca8
        STD    <items_hall1             ; BF9A dd93     복도 물건을 얻은 표시($2993-$299A)를 모두 지운다
        STD    <items_hall1_c           ; BF9C dd95
        STD    <items_hall3_b           ; BF9E dd97
        STD    <door_item_done3         ; BFA0 dd99
        LDA    #$01                     ; BFA2 8601     탈것이 들어오기 시작한다
        STA    car_state                ; BFA4 b728ea   1 = 들어오는 중
        LDX    #obj0_ix                 ; BFA7 8e2c10   X = 주인공
        LDY    #obj13_ix                ; BFAA 108e2ee8 Y = 기다리는 인물
        LDD    #$DD0B                   ; BFAE ccdd0b   기다리는 인물의 새 애니메이션
        STD    <<-6,Y                   ; BFB1 ed3a     obj13의 프레임 포인터
        LDA    #$30                     ; BFB3 8630     색과 방향
        STA    <<-7,X                   ; BFB5 a719     두 스프라이트에 같은 속성
        STA    <$21,X                   ; BFB7 a78821
        LDD    #$8190                   ; BFBA cc8190   주인공 위치: X = $81, Y = $90
        STA    <<-$0C,X                 ; BFBD a714
        STA    <$1C,X                   ; BFBF a7881c
        STB    <<-$0A,X                 ; BFC2 e716
        ADDB   #$10                     ; BFC4 cb10     위쪽 스프라이트
        STB    <$1E,X                   ; BFC6 e7881e
        CLR    <<-4,X                   ; BFC9 6f1c     애니메이션 시간을 0으로
        LDD    #$DD83                   ; BFCB ccdd83   위로 걷는 애니메이션
        STD    <<-6,X                   ; BFCE ed1a     주인공의 프레임 포인터
        JSR    anim_step                ; BFD0 bd6680   첫 그림을 바로 적용
        INC    end_step                 ; BFD3 7c2c20   다음 단계
        INC    scene_on                 ; BFD6 7c2c29   연출 중 표시
        RTS                             ; BFD9 39

* ---- end_step1: 주인공이 인물이 있는 높이까지 천천히 올라간다
end_step1
        LDX    #obj13_ix                ; BFDA 8e2ee8   기다리는 인물
        JSR    anim_step                ; BFDD bd6680   제자리 애니메이션
        LDX    #obj0_ix                 ; BFE0 8e2c10   주인공
        JSR    anim_step                ; BFE3 bd6680   걷는 그림
        LDD    <<-$0A,X                 ; BFE6 ec16     프레임당 21/256픽셀 위로
        ADDD   #$0015                   ; BFE8 c30015
        STD    <<-$0A,X                 ; BFEB ed16
        ADDA   #$10                     ; BFED 8b10     위쪽 스프라이트
        STA    <$1E,X                   ; BFEF a7881e
        CMPA   #$B0                     ; BFF2 81b0     Y가 $A0에 닿을 때까지
        BCS    loc_BFFE                 ; BFF4 2508
        LDA    #$20                     ; BFF6 8620     $20프레임 쉬고
        STA    end_timer                ; BFF8 b72c21
        INC    end_step                 ; BFFB 7c2c20   다음 단계
loc_BFFE
        RTS                             ; BFFE 39

* ---- end_step2: $20프레임 동안 기다리는 인물만 움직인다
end_step2
        LDX    #obj13_ix                ; BFFF 8e2ee8   기다리는 인물
        JSR    anim_step                ; C002 bd6680   제자리 애니메이션
end_wait
        DEC    end_timer                ; C005 7a2c21   시간이 다 되면
        BNE    loc_C00D                 ; C008 2603
        INC    end_step                 ; C00A 7c2c20   다음 단계
loc_C00D
        RTS                             ; C00D 39

* ---- end_step3: 두 사람이 마주 보는 그림으로 바꾼다 (? 자세의 뜻은 타일만으로는 미확인)
end_step3
        LDX    #obj0_ix                 ; C00E 8e2c10   주인공
        LDD    #$4941                   ; C011 cc4941   아래 타일 $49, 위 타일 $41
        STA    <<-8,X                   ; C014 a718     아래쪽 스프라이트
        STB    <$20,X                   ; C016 e78820   위쪽 스프라이트
        LDA    #$30                     ; C019 8630     속성 $30
        STA    <<-7,X                   ; C01B a719
        STA    <$21,X                   ; C01D a78821
        LDX    #obj13_ix                ; C020 8e2ee8   기다리는 인물
        LDD    #$9C94                   ; C023 cc9c94   아래 타일 $9C, 위 타일 $94
        STA    <<-8,X                   ; C026 a718     아래쪽 스프라이트
        STB    <$20,X                   ; C028 e78820   위쪽 스프라이트
end_next_40
        LDA    #$40                     ; C02B 8640     이 자세로 $40프레임
        STA    end_timer                ; C02D b72c21
        INC    end_step                 ; C030 7c2c20   다음 단계
        RTS                             ; C033 39

* ---- end_step4: 자세를 유지하며 기다린다
end_step4
        BRA    end_wait                 ; C034 20cf     시간만 센다

* ---- end_step5: 기다리던 인물이 주인공에게 입을 맞춘다 (MAME 화면으로 확인)
end_step5
        LDX    #obj0_ix                 ; C036 8e2c10   주인공
        LDD    #$4A42                   ; C039 cc4a42   타일 $4A/$42
        STA    <<-8,X                   ; C03C a718
        STB    <$20,X                   ; C03E e78820
        LDX    #obj13_ix                ; C041 8e2ee8   기다리는 인물
        LDD    #$8880                   ; C044 cc8880   타일 $88/$80
        STA    <<-8,X                   ; C047 a718
        STB    <$20,X                   ; C049 e78820
        BRA    end_next_40              ; C04C 20dd     $40프레임 뒤 다음 단계

* ---- end_step6: 기다린 뒤 주인공이 웃는 그림으로 바꾼다
end_step6
        DEC    end_timer                ; C04E 7a2c21   자세 유지
        BNE    loc_C070                 ; C051 261d
        LDX    #obj0_ix                 ; C053 8e2c10   주인공만
        LDD    #$4C44                   ; C056 cc4c44   타일 $4C/$44
        STA    <<-8,X                   ; C059 a718
        STB    <$20,X                   ; C05B e78820
        BRA    end_next_40              ; C05E 20cb     $40프레임 뒤 마지막 단계

* ---- end_step7: 기다린 뒤 두 사람을 지우고 탈것에 탄 것으로 한다
* 단계 번호는 더 늘지 않는다. 256프레임 뒤에 다시 와도 같은 값을 쓸 뿐이다.
end_step7
        DEC    end_timer                ; C060 7a2c21   자세 유지
        BNE    loc_C070                 ; C063 260b
        LDA    #$01                     ; C065 8601     탔다는 표시: 탈것이 떠난다
        STA    scene_boarded            ; C067 b731ff
        CLR    obj0_on                  ; C06A 7f2c00   주인공을 지운다
        CLR    obj13_on                 ; C06D 7f2ed8   기다리던 인물도 지운다
loc_C070
        RTS                             ; C070 39

* ---- anim_step_five_unused: 객체 0-3과 11의 애니메이션을 한 단계씩 진행한다. 부르는 곳을 찾지 못했다
anim_step_five_unused
        LDX    #obj0_ix                 ; C071 8e2c10   객체 0부터
        LDA    #$04                     ; C074 8604     네 개
        STA    <tmp_50                  ; C076 9750
loc_C078
        JSR    anim_step                ; C078 bd6680   그림 한 단계 진행
        LEAX   <$38,X                   ; C07B 308838   다음 객체
        DEC    <tmp_50                  ; C07E 0a50
        BNE    loc_C078                 ; C080 26f6
        LDX    #obj11_ix                ; C082 8e2e78   객체 11
        JSR    anim_step                ; C085 bd6680   객체 11도
        RTS                             ; C088 39

* ---- demo_game_over_blink: 게임 중이 아니면(데모) GAME OVER를 16프레임마다 켰다 껐다 한다
* 방 0의 추적자 처리($A727)와 방 시작 연출($913D)에서 부른다.
demo_game_over_blink
        TST    <game_active             ; C089 0d20     실제 게임이면 하지 않는다
        BNE    loc_C0D1                 ; C08B 2644
        LDB    <frame_lo                ; C08D d622     프레임 번호가
        BITB   #$0F                     ; C08F c50f
        BEQ    loc_C0D1                 ; C091 273e     16의 배수일 때만 건너뛴다
        LDX    #vram_demo_over          ; C093 8e3d6c   쓸 자리
        LDA    #$D0                     ; C096 86d0     색 속성 (스프라이트보다 앞)
        BITB   #$10                     ; C098 c510     16프레임마다 번갈아
        BEQ    over_show                ; C09A 2714     글자를 보일 차례
        LDB    #$09                     ; C09C c609     빈칸 아홉 개
        STB    <tmp_50                  ; C09E d750
        LDB    #$10                     ; C0A0 c610     빈칸 타일
over_erase
        STB    ,X                       ; C0A2 e784
        STA    >-$400,X                 ; C0A4 a789fc00 색 RAM에 색
        LEAX   <$20,X                   ; C0A8 308820   다음 글자 자리
        DEC    <tmp_50                  ; C0AB 0a50
        BNE    over_erase               ; C0AD 26f3
        RTS                             ; C0AF 39
over_show
        LDU    #demo_over_tiles         ; C0B0 cef3cd   글자 타일 목록
        LDB    #$02                     ; C0B3 c602     두 낱말
        STB    <tmp_50                  ; C0B5 d750
over_word
        LDB    #$04                     ; C0B7 c604     네 글자씩
        STB    <tmp_51                  ; C0B9 d751
over_char
        LDB    ,U+                      ; C0BB e6c0     다음 글자
        STB    ,X                       ; C0BD e784     비디오 RAM에 글자
        STA    >-$400,X                 ; C0BF a789fc00 색 RAM에 색
        LEAX   <$20,X                   ; C0C3 308820   다음 자리
        DEC    <tmp_51                  ; C0C6 0a51
        BNE    over_char                ; C0C8 26f1
        LEAX   <$20,X                   ; C0CA 308820   낱말 사이 한 칸
        DEC    <tmp_50                  ; C0CD 0a50
        BNE    over_word                ; C0CF 26e6
loc_C0D1
        RTS                             ; C0D1 39
