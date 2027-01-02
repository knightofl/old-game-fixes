* scene_ending.asm - $BD98 부터

* ---- secret_copyright: 데모에서 특정 조작을 네 번 하면 숨은 문구를 잠깐 보여준다
* "THIS SOFTWARE IS / AN ORIGINAL PRODUCT / OF KONAMI". START1을 누르는 순간 1P 위 + 2P 아래만 눌려 있으면 한 번으로 센다($6EEF).
* 네 번이면 $2FBB = 8이 되고($6F11), 여기서 매번 줄여 가며 그리다가 0이 되면 지운다.
secret_copyright
        LDA    secret_timer             ; BD98 b62fbb   남은 횟수
        BEQ    loc_BDDE                 ; BD9B 2741     요청이 없으면 끝
        DEC    secret_timer             ; BD9D 7a2fbb   하나 줄이고
        BEQ    secret_erase             ; BDA0 2724     0이 되었으면 지운다
        LDU    #secret_text1            ; BDA2 cef1b2   첫째 줄
        BSR    secret_line              ; BDA5 8d08
        LDU    #secret_text2            ; BDA7 cef1c5   둘째 줄
        BSR    secret_line              ; BDAA 8d03
        LDU    #secret_text3            ; BDAC cef1db   셋째 줄은 아래로 이어서

* ---- secret_line: 문구 한 줄을 그린다. U = 화면 위치(2바이트), 글자..., $3F
secret_line
        LDX    ,U++                     ; BDAF aec1     화면 위치
        LDB    #$C4                     ; BDB1 c6c4     색 속성
secret_char
        LDA    ,U+                      ; BDB3 a6c0     다음 글자
        CMPA   #$3F                     ; BDB5 813f     $3F = 끝
        BEQ    loc_BDDE                 ; BDB7 2725
        SUBA   #$30                     ; BDB9 8030     ASCII에서 $30을 빼면 타일 번호 (@ = 빈칸 $10)
        STA    ,X                       ; BDBB a784     비디오 RAM에 글자
        STB    >-$400,X                 ; BDBD e789fc00 색 RAM
        LEAX   <$20,X                   ; BDC1 308820   다음 글자 자리
        BRA    secret_char              ; BDC4 20ed

* ---- secret_erase: 숨은 문구 세 줄을 빈칸으로 덮는다
secret_erase
        LDX    #vram_secret1            ; BDC6 8e3c9a   첫째 줄
        BSR    secret_erase_line        ; BDC9 8d08
        LDX    #vram_secret2            ; BDCB 8e3c97   둘째 줄
        BSR    secret_erase_line        ; BDCE 8d03
        LDX    #vram_secret3            ; BDD0 8e3c94   셋째 줄은 아래로 이어서

* ---- secret_erase_line: X부터 24글자를 빈칸으로 채운다. 색 RAM은 그대로 둔다
secret_erase_line
        LDD    #$1018                   ; BDD3 cc1018   A = 빈칸 타일 $10, B = 24글자
secret_blank
        STA    ,X                       ; BDD6 a784     빈칸 한 글자
        LEAX   <$20,X                   ; BDD8 308820   다음 글자 자리
        DECB                            ; BDDB 5a
        BNE    secret_blank             ; BDDC 26f8
loc_BDDE
        RTS                             ; BDDE 39

* ---- garden_scenery: 방 6에서 기다리는 인물과 위쪽을 흐르는 두 물체를 처리한다
* 흐르는 물체(타일 $A8/$A9와 $AA)는 구름이다. 화면 끝에 닿으면 준비 표시를 지워 처음 위치에서 다시 시작한다.
garden_scenery
        LDA    cloud1_ready             ; BDDF b62eb3   물체 1이 준비되었는가
        BNE    cloud2_check             ; BDE2 2649     이미 놓았으면 건너뛴다
        LDX    #obj13_ix                ; BDE4 8e2ee8   기다리는 인물
        LDA    #$01                     ; BDE7 8601     두 스프라이트를 켠다
        STA    <<-$10,X                 ; BDE9 a710
        STA    <$18,X                   ; BDEB a78818
        LDB    #$04                     ; BDEE c604     제자리 애니메이션 4번
        LDU    #npc_anims               ; BDF0 cedaf7   기다리는 인물의 애니메이션 표
        JSR    anim_set                 ; BDF3 bd6660
        LDX    #obj13_ix                ; BDF6 8e2ee8   자리: X = $90, Y = $A0
        LDD    #$A0B0                   ; BDF9 cca0b0   아래쪽 Y = $A0, 위쪽 Y = $B0
        STA    <<-$0A,X                 ; BDFC a716     아래쪽 스프라이트
        STB    <$1E,X                   ; BDFE e7881e   위쪽 스프라이트
        LDA    #$90                     ; BE01 8690     가로 위치
        STA    <<-$0C,X                 ; BE03 a714
        STA    <$1C,X                   ; BE05 a7881c
        LDX    #obj12_ix                ; BE08 8e2eb0   흐르는 물체 1은 옆으로 두 칸
        LDA    #$02                     ; BE0B 8602
        STA    <tmp_50                  ; BE0D 9750     스프라이트 두 개
        LDU    #cloud1_sprites          ; BE0F cef1e7   X, Y, 타일, 속성 목록
cloud1_setup
        LDA    #$01                     ; BE12 8601     두 칸 모두 켠다
        STA    <<-$10,X                 ; BE14 a710     첫 스프라이트
        STA    <$18,X                   ; BE16 a78818
        STA    cloud1_ready             ; BE19 b72eb3   준비 완료
        LDD    ,U++                     ; BE1C ecc1     X, Y
        STA    <<-$0C,X                 ; BE1E a714
        STB    <<-$0A,X                 ; BE20 e716
        LDD    ,U++                     ; BE22 ecc1     타일과 속성
        STD    <<-8,X                   ; BE24 ed18
        LEAX   <$28,X                   ; BE26 308828   두 번째 스프라이트는 +$28
        DEC    <tmp_50                  ; BE29 0a50
        BNE    cloud1_setup             ; BE2B 26e5
cloud2_check
        LDA    cloud2_ready             ; BE2D b62fcc   흐르는 물체 2
        BNE    garden_drift             ; BE30 2616     준비되었으면 바로 이동으로
        LDX    #sub0_ix                 ; BE32 8e2fc8   한 칸짜리(sub0)
        LDA    #$01                     ; BE35 8601     켜고 준비 표시도 1로
        STA    <<-$10,X                 ; BE37 a710
        STA    cloud2_ready             ; BE39 b72fcc   준비 완료
        LDD    #$AA70                   ; BE3C ccaa70   타일 $AA, 속성 $70
        STD    <<-8,X                   ; BE3F ed18
        LDD    #$08C8                   ; BE41 cc08c8   왼쪽 X = 8, Y = $C8에서 시작
        STA    <<-$0C,X                 ; BE44 a714
        STB    <<-$0A,X                 ; BE46 e716

* ---- garden_drift: 기다리는 인물의 애니메이션과 흐르는 물체 이동 (방 6, 7 공용)
* 처음 위치를 넣을 때 X의 하위 바이트는 그대로 두므로, 물체 1은 시작 X = 끝 X($F8)인데도 몇 프레임 뒤 $F9로 넘어가 다시 흐른다.
garden_drift
        LDA    scene_on                 ; BE48 b62c29   방 7의 연출 중에는
        BNE    loc_BE53                 ; BE4B 2606
        LDX    #obj13_ix                ; BE4D 8e2ee8   연출 쪽이 인물을 움직인다
        JSR    anim_step                ; BE50 bd6667
loc_BE53
        LDX    #obj12_ix                ; BE53 8e2eb0   흐르는 물체 1
        LDD    <<-$0C,X                 ; BE56 ec14     프레임당 3/16픽셀 오른쪽으로
        ADDD   #$0030                   ; BE58 c30030
        STD    <<-$0C,X                 ; BE5B ed14
        ADDA   #$10                     ; BE5D 8b10     오른쪽 절반은 16픽셀 옆
        STA    <$1C,X                   ; BE5F a7881c
        LDA    <<-$0C,X                 ; BE62 a614     X $F8에 오면
        CMPA   #$F8                     ; BE64 81f8     화면 오른쪽 끝
        BNE    loc_BE6E                 ; BE66 2606
        CLR    obj12_on                 ; BE68 7f2ea0   끄고
        CLR    cloud1_ready             ; BE6B 7f2eb3   다시 준비하게 한다
loc_BE6E
        LDX    #sub0_ix                 ; BE6E 8e2fc8   흐르는 물체 2
        LDD    <<-$0C,X                 ; BE71 ec14     프레임당 1/4픽셀 오른쪽으로
        ADDD   #$0040                   ; BE73 c30040
        STD    <<-$0C,X                 ; BE76 ed14
        LDA    <<-$0C,X                 ; BE78 a614     X $E8에 오면
        CMPA   #$E8                     ; BE7A 81e8     화면 오른쪽 끝
        BNE    loc_BE84                 ; BE7C 2606
        CLR    sub0_on                  ; BE7E 7f2fb8   끄고
        CLR    cloud2_ready             ; BE81 7f2fcc   다시 준비하게 한다
loc_BE84
        RTS                             ; BE84 39

* ---- ending_scene: 방 7의 엔딩 연출을 한 프레임 진행한다 ($68F9에서 부른다)
* 배경을 움직인 뒤 end_step에 따라 여덟 단계를 거친다. 주인공(obj0)이 문 앞에서 기다리는 인물(obj13)에게 다가간다. mikie와 달리 자동차가 나오지 않는다.
ending_scene
        JSR    garden_drift             ; BE85 bdbe48   배경과 흐르는 물체
        LDU    #end_step_tbl            ; BE88 cef1ef   단계별 처리 표
        LDA    end_step                 ; BE8B b62c20   지금 단계
        LSLA                            ; BE8E 48
        JMP    [A,U]                    ; BE8F 6ed6

* ---- end_step0: 연출 준비. 추적자를 지우고 두 사람을 제자리에 놓는다
end_step0
        LDD    #$0000                   ; BE91 cc0000   D = 0, 지우는 데 쓴다
        STA    obj1_on                  ; BE94 b72c38   추적자들을 없앤다
        STA    obj2_on                  ; BE97 b72c70
        STA    obj3_on                  ; BE9A b72ca8
        STD    <items_hall1             ; BE9D dd93     복도 물건을 얻은 표시($2993-$299A)를 모두 지운다
        STD    <items_hall1_c           ; BE9F dd95
        STD    <items_hall3_b           ; BEA1 dd97
        STD    <door_item_done3         ; BEA3 dd99
        LDX    #obj0_ix                 ; BEA5 8e2c10   X = 주인공
        LDY    #obj13_ix                ; BEA8 108e2ee8 Y = 기다리는 인물
        LDD    #$DB77                   ; BEAC ccdb77   기다리는 인물의 새 애니메이션
        STD    <<-6,Y                   ; BEAF ed3a     obj13의 프레임 포인터
        LDA    #$30                     ; BEB1 8630     색과 방향
        STA    <<-7,X                   ; BEB3 a719     두 스프라이트에 같은 속성
        STA    <$21,X                   ; BEB5 a78821
        LDD    #$8190                   ; BEB8 cc8190   주인공 위치: X = $81, Y = $90
        STA    <<-$0C,X                 ; BEBB a714
        STA    <$1C,X                   ; BEBD a7881c
        STB    <<-$0A,X                 ; BEC0 e716
        ADDB   #$10                     ; BEC2 cb10     위쪽 스프라이트
        STB    <$1E,X                   ; BEC4 e7881e
        CLR    <<-4,X                   ; BEC7 6f1c     애니메이션 시간을 0으로
        LDD    #$DBEF                   ; BEC9 ccdbef   위로 걷는 애니메이션
        STD    <<-6,X                   ; BECC ed1a     주인공의 프레임 포인터
        JSR    anim_step                ; BECE bd6667   첫 그림을 바로 적용
        INC    end_step                 ; BED1 7c2c20   다음 단계
        INC    scene_on                 ; BED4 7c2c29   연출 중 표시
        RTS                             ; BED7 39

* ---- end_step1: 주인공이 인물이 있는 높이까지 천천히 올라간다
end_step1
        LDX    #obj13_ix                ; BED8 8e2ee8   기다리는 인물
        JSR    anim_step                ; BEDB bd6667   제자리 애니메이션
        LDX    #obj0_ix                 ; BEDE 8e2c10   주인공
        JSR    anim_step                ; BEE1 bd6667   걷는 그림
        LDD    <<-$0A,X                 ; BEE4 ec16     프레임당 1/8픽셀 위로
        ADDD   #$0020                   ; BEE6 c30020
        STD    <<-$0A,X                 ; BEE9 ed16
        ADDA   #$10                     ; BEEB 8b10     위쪽 스프라이트
        STA    <$1E,X                   ; BEED a7881e
        CMPA   #$B0                     ; BEF0 81b0     Y가 $A0에 닿을 때까지
        BCS    loc_BEFC                 ; BEF2 2508
        LDA    #$20                     ; BEF4 8620     $20프레임 쉬고
        STA    end_timer                ; BEF6 b72c21
        INC    end_step                 ; BEF9 7c2c20   다음 단계
loc_BEFC
        RTS                             ; BEFC 39

* ---- end_step2: $20프레임 동안 기다리는 인물만 움직인다
end_step2
        LDX    #obj13_ix                ; BEFD 8e2ee8   기다리는 인물
        JSR    anim_step                ; BF00 bd6667   제자리 애니메이션
end_wait
        DEC    end_timer                ; BF03 7a2c21   시간이 다 되면
        BNE    loc_BF0B                 ; BF06 2603
        INC    end_step                 ; BF08 7c2c20   다음 단계
loc_BF0B
        RTS                             ; BF0B 39

* ---- end_step3: 주인공이 하트가 그려진 편지를 내민다 (MAME 화면으로 확인)
end_step3
        LDX    #obj0_ix                 ; BF0C 8e2c10   주인공
        LDD    #$4941                   ; BF0F cc4941   아래 타일 $49, 위 타일 $41
        STA    <<-8,X                   ; BF12 a718     아래쪽 스프라이트
        STB    <$20,X                   ; BF14 e78820   위쪽 스프라이트
        LDA    #$30                     ; BF17 8630     속성 $30
        STA    <<-7,X                   ; BF19 a719
        STA    <$21,X                   ; BF1B a78821
        LDX    #obj13_ix                ; BF1E 8e2ee8   기다리는 인물
        LDD    #$9C94                   ; BF21 cc9c94   아래 타일 $9C, 위 타일 $94
        STA    <<-8,X                   ; BF24 a718     아래쪽 스프라이트
        STB    <$20,X                   ; BF26 e78820   위쪽 스프라이트
end_next_40
        LDA    #$40                     ; BF29 8640     이 자세로 $40프레임
        STA    end_timer                ; BF2B b72c21
        INC    end_step                 ; BF2E 7c2c20   다음 단계
        RTS                             ; BF31 39

* ---- end_step4: 자세를 유지하며 기다린다
end_step4
        BRA    end_wait                 ; BF32 20cf     시간만 센다

* ---- end_step5: 기다리던 인물이 주인공에게 입을 맞춘다
end_step5
        LDX    #obj0_ix                 ; BF34 8e2c10   주인공
        LDD    #$4A42                   ; BF37 cc4a42   타일 $4A/$42
        STA    <<-8,X                   ; BF3A a718
        STB    <$20,X                   ; BF3C e78820
        LDX    #obj13_ix                ; BF3F 8e2ee8   기다리는 인물
        LDD    #$8880                   ; BF42 cc8880   타일 $88/$80
        STA    <<-8,X                   ; BF45 a718
        STB    <$20,X                   ; BF47 e78820
        BRA    end_next_40              ; BF4A 20dd     $40프레임 뒤 다음 단계

* ---- end_step6: 기다린 뒤 주인공이 웃는 그림으로 바꾼다
end_step6
        DEC    end_timer                ; BF4C 7a2c21   자세 유지
        BNE    loc_BF69                 ; BF4F 2618
        LDX    #obj0_ix                 ; BF51 8e2c10   주인공만
        LDD    #$4840                   ; BF54 cc4840   타일 $48/$40
        STA    <<-8,X                   ; BF57 a718
        STB    <$20,X                   ; BF59 e78820
        BRA    end_next_40              ; BF5C 20cb     $40프레임 뒤 마지막 단계

* ---- end_step7: 기다린 뒤 연출을 끝낸다
* ending_done이 서면 ending_play가 다음 바퀴로 넘긴다. 두 사람은 자동차를 타지 않고 그대로 있다.
end_step7
        DEC    end_timer                ; BF5E 7a2c21   자세 유지
        BNE    loc_BF69                 ; BF61 2606
        INC    ending_done              ; BF63 7c2eea   연출 끝
        CLR    scene_on                 ; BF66 7f2c29   연출 중 표시를 내린다
loc_BF69
        RTS                             ; BF69 39

* ---- anim_step_five_unused: 객체 0-3과 11의 애니메이션을 한 단계씩 진행한다. 부르는 곳을 찾지 못했다
anim_step_five_unused
        LDX    #obj0_ix                 ; BF6A 8e2c10   객체 0부터
        LDA    #$04                     ; BF6D 8604     네 개
        STA    <tmp_50                  ; BF6F 9750
loc_BF71
        JSR    anim_step                ; BF71 bd6667   그림 한 단계 진행
        LEAX   <$38,X                   ; BF74 308838   다음 객체
        DEC    <tmp_50                  ; BF77 0a50
        BNE    loc_BF71                 ; BF79 26f6
        LDX    #obj11_ix                ; BF7B 8e2e78   객체 11
        JSR    anim_step                ; BF7E bd6667   객체 11도
        RTS                             ; BF81 39

* ---- demo_game_over_blink: 게임 중이 아니면(데모) GAME OVER를 16프레임마다 켰다 껐다 한다
* 방 0의 추적자 처리($A72C)와 방 시작 연출($90EA)에서 부른다.
demo_game_over_blink
        TST    <game_active             ; BF82 0d20     실제 게임이면 하지 않는다
        BNE    loc_BFCA                 ; BF84 2644
        LDB    <frame_lo                ; BF86 d622     프레임 번호가
        BITB   #$0F                     ; BF88 c50f
        BEQ    loc_BFCA                 ; BF8A 273e     16의 배수일 때만 건너뛴다
        LDX    #vram_demo_over          ; BF8C 8e3d6c   쓸 자리
        LDA    #$D0                     ; BF8F 86d0     색 속성 (스프라이트보다 앞)
        BITB   #$10                     ; BF91 c510     16프레임마다 번갈아
        BEQ    over_show                ; BF93 2714     글자를 보일 차례
        LDB    #$09                     ; BF95 c609     빈칸 아홉 개
        STB    <tmp_50                  ; BF97 d750
        LDB    #$10                     ; BF99 c610     빈칸 타일
over_erase
        STB    ,X                       ; BF9B e784
        STA    >-$400,X                 ; BF9D a789fc00 색 RAM에 색
        LEAX   <$20,X                   ; BFA1 308820   다음 글자 자리
        DEC    <tmp_50                  ; BFA4 0a50
        BNE    over_erase               ; BFA6 26f3
        RTS                             ; BFA8 39
over_show
        LDU    #demo_over_tiles         ; BFA9 cef1ff   글자 타일 목록
        LDB    #$02                     ; BFAC c602     두 낱말
        STB    <tmp_50                  ; BFAE d750
over_word
        LDB    #$04                     ; BFB0 c604     네 글자씩
        STB    <tmp_51                  ; BFB2 d751
over_char
        LDB    ,U+                      ; BFB4 e6c0     다음 글자
        STB    ,X                       ; BFB6 e784     비디오 RAM에 글자
        STA    >-$400,X                 ; BFB8 a789fc00 색 RAM에 색
        LEAX   <$20,X                   ; BFBC 308820   다음 자리
        DEC    <tmp_51                  ; BFBF 0a51
        BNE    over_char                ; BFC1 26f1
        LEAX   <$20,X                   ; BFC3 308820   낱말 사이 한 칸
        DEC    <tmp_50                  ; BFC6 0a50
        BNE    over_word                ; BFC8 26e6
loc_BFCA
        RTS                             ; BFCA 39
