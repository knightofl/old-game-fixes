* enemy_types_3 - 시작 주소 $E49F
* 배치형 적 종류별 처리 3: 장갑차, 압착기, 함정.

* 유형 20 (스테이지 6, 둘). 관찰: 포탑이 달린 갈색 바퀴식 장갑차. "car"라는 이름은 잘못이다. 6부분, 내구력 57.
* 필드: -3 포 방향 $0A-$0C (왼쪽 아래에서 왼쪽까지), +$15 다음 회전 단계까지의 프레임, +$1D / +6 흔들림 스크립트, +$2D 멈춤(4프레임 단위), +$2E 명중 판정 전의 상태 바이트, +$35 기준 y. 부분 3(X+$30)이 포다.
car_main
        LDA    <<-$10,X                 ; E49F a610
        STA    <$2E,X                   ; E4A1 a7882e  enemy_damage 뒤에는 명중 비트가 사라진다
        JSR    enemy_damage_type20      ; E4A4 bdd073  죽었으면 돌아오지 않는다
        JSR    car_damage_color         ; E4A7 bde5d6  손상에 따른 색
        LDU    #car_states              ; E4AA cef786
        JMP    [B,U]                    ; E4AD 6ed5

* 종류 20, 상태 0.
car_init
        LDU    #car_init_data           ; E4AF cef78e  크기 $20, $1A, 내구력 57
        JSR    set_sizes_hp             ; E4B2 bde3f3
        LDD    ,U++                     ; E4B5 ecc1
        STD    <<-2,X                   ; E4B7 ed1e  왼쪽으로 x 속도 $C0/256
        CLRA                            ; E4B9 4f
        CLRB                            ; E4BA 5f
        STD    ,X                       ; E4BB ed84  y 속도 0
        LDB    ,U+                      ; E4BD e6c0
        JSR    eshoot_init              ; E4BF bdf0c4  탄 종류 5, 첫 발사 지연을 설정한다
        LDA    #$01                     ; E4C2 8601
        STA    <$15,X                   ; E4C4 a78815
        LDA    <<-$0A,X                 ; E4C7 a616
        STA    <$35,X                   ; E4C9 a78835  흔들림을 뺀 y
        LDA    #$01                     ; E4CC 8601  흔들림은 다음 프레임에 시작한다
        STA    <$1D,X                   ; E4CE a7881d
        LDU    #car_bobbing             ; E4D1 cef794
        STU    <<6,X                    ; E4D4 ef06
        CLR    <$2D,X                   ; E4D6 6f882d  멈춤 없음
        LDU    #car_20_anims            ; E4D9 ce6d74
        JSR    enemy_anim_start         ; E4DC bdd28b
        LDU    #car_colors              ; E4DF ce7ac9  공유 색 순환, 명중이 진행시킨다
        JMP    enemy_color_start        ; E4E2 7ed20b

* 유형 20, 상태 1: x가 0-$BF이 될 때까지 기다린다.
car_wait
        LDU    #car_window              ; E4E5 cef7a5
        JSR    in_window                ; E4E8 bdd58d
        BCC    loc_E4FC                 ; E4EB 240f
        LDA    <<-$10,X                 ; E4ED a610  맞을 수 있고 해를 준다
        ORA    #$40                     ; E4EF 8a40
        STA    <<-$10,X                 ; E4F1 a710
        LDA    #$0C                     ; E4F3 860c  포는 왼쪽을 향한다
        STA    <<-3,X                   ; E4F5 a71d
        JSR    target_nearest_player    ; E4F7 bdd3ba
loc_E4FA
        INC    <<-$0E,X                 ; E4FA 6c12
loc_E4FC
        JMP    car_move                 ; E4FC 7ee58a

* 유형 20, 상태 2: x = $10 에 이를 때까지 달리고 한동안 멈춘다.
car_drive
        LDU    #car_window              ; E4FF cef7a5
        JSR    in_window                ; E502 bdd58d
        BCS    loc_E50D                 ; E505 2506
        LDA    <<-$10,X                 ; E507 a610  실행되지 않음: 이 상태에서 x는 0-$10, 늘 범위 안이다
        ANDA   #$BF                     ; E509 84bf
        STA    <<-$10,X                 ; E50B a710
loc_E50D
        LDA    <<-$0C,X                 ; E50D a614
        CMPA   #$10                     ; E50F 8110  오른쪽에서 들어왔다: x가 0 아래에서 커진다
        BCS    loc_E4FC                 ; E511 25e9
        LDA    #$60                     ; E513 8660  4 * 96 프레임 멈춤
        STA    <$2D,X                   ; E515 a7882d
        LDA    #$40                     ; E518 8640  64 프레임 뒤 첫 발
        STA    <$17,X                   ; E51A a78817
        BRA    loc_E4FA                 ; E51D 20db

* 유형 20, 상태 3: 포를 가장 가까운 플레이어 쪽으로 돌리고 쏜다. 멈춤이 끝나면 다시 달린다.
car_fight
        LDU    #car_window              ; E51F cef7a5
        JSR    in_window                ; E522 bdd58d
        BCC    loc_E582                 ; E525 245b  범위 밖: 더 쏘지 않는다
        DEC    <$15,X                   ; E527 6a8815  회전은 16 프레임마다 한 단계만
        BNE    loc_E565                 ; E52A 2639
        JSR    target_nearest_player    ; E52C bdd3ba
        JSR    aim_at_target            ; E52F bdd417  플레이어로 향하는 방향, +$18
        JSR    turn_amount              ; E532 bdd39b  부호 있는 회전을 $10DA 에
        LDB    <turn_step               ; E535 d6da
        BEQ    loc_E54D                 ; E537 2714  이미 방향이 맞음
        LDA    #$01                     ; E539 8601  짧은 쪽으로 한 단계
        TSTB                            ; E53B 5d
        BPL    loc_E53F                 ; E53C 2a01
        NEGA                            ; E53E 40
loc_E53F
        ADDA   <<-3,X                   ; E53F ab1d
        ANDA   #$0F                     ; E541 840f
        CMPA   #$0C                     ; E543 810c  방향은 $0A, $0B, $0C 뿐
        BHI    loc_E54D                 ; E545 2206
        CMPA   #$0A                     ; E547 810a
        BCS    loc_E54D                 ; E549 2502
        STA    <<-3,X                   ; E54B a71d
loc_E54D
        LDA    #$10                     ; E54D 8610  다음 단계까지 16 프레임
        STA    <$15,X                   ; E54F a78815
        LDB    <<-3,X                   ; E552 e61d
        LEAX   <$30,X                   ; E554 308830  포 부분
        LDU    #car_gun_anims           ; E557 ce6da0  $0A 부터 방향마다 애니메이션 하나
        SUBB   #$0A                     ; E55A c00a
        LSLB                            ; E55C 58
        LDU    B,U                      ; E55D eec5
        JSR    enemy_anim_start_one     ; E55F bdd2c8  포의 그림
        LEAX   <-$30,X                  ; E562 3088d0
loc_E565
        JSR    eshoot_step              ; E565 bdef36  발사 지연이 끝나면 쏜다
        LDA    <script_event            ; E568 96a1
        BEQ    loc_E57F                 ; E56A 2713  탄 없음
        LDB    <<-3,X                   ; E56C e61d
        LEAX   <$30,X                   ; E56E 308830
        LDU    #car_gun_recoil_anims    ; E571 ce6dbe  그 방향의 반동 그림
        SUBB   #$0A                     ; E574 c00a
        LSLB                            ; E576 58
        LDU    B,U                      ; E577 eec5
        JSR    enemy_anim_start_one     ; E579 bdd2c8
        LEAX   <-$30,X                  ; E57C 3088d0  다시 첫 부분으로
loc_E57F
        JMP    car_move                 ; E57F 7ee58a
loc_E582
        LDA    <<-$10,X                 ; E582 a610  범위 밖에서는 맞지 않는다
        ANDA   #$BF                     ; E584 84bf
        STA    <<-$10,X                 ; E586 a710
        BRA    loc_E57F                 ; E588 20f5

* 유형 20: 모든 상태의 끝부분. 멈춘 동안에는 포만 애니메이션하고, 아니면 달리며 흔들린다.
car_move
        LDA    <$2D,X                   ; E58A a6882d
        BEQ    loc_E5A4                 ; E58D 2715  0 = 멈춤 없음
        LDA    <frame_count             ; E58F 9618
        ANDA   #$03                     ; E591 8403  멈춤은 4프레임에 한 번 센다
        BNE    loc_E598                 ; E593 2603
        DEC    <$2D,X                   ; E595 6a882d
loc_E598
        LEAX   <$30,X                   ; E598 308830
        JSR    enemy_anim_step_one      ; E59B bdd2db  포 애니메이션만 진행한다
        LEAX   <-$30,X                  ; E59E 3088d0
        JMP    enemy_free_if_outside    ; E5A1 7ecfc9
loc_E5A4
        DEC    <$1D,X                   ; E5A4 6a881d  이 흔들림 단계의 프레임
        BNE    loc_E5C2                 ; E5A7 2619
        LDU    <<6,X                    ; E5A9 ee06
        LDA    ,U                       ; E5AB a6c4  0 = 스크립트의 끝
        BNE    loc_E5B4                 ; E5AD 2605
        LDU    #car_bobbing             ; E5AF cef794  처음부터 다시
        LDA    ,U                       ; E5B2 a6c4
loc_E5B4
        STA    <$1D,X                   ; E5B4 a7881d
        LDA    <$35,X                   ; E5B7 a68835
        ADDA   <<1,U                    ; E5BA ab41  기준 y + 오프셋
        STA    <<-$0A,X                 ; E5BC a716
        LEAU   <<2,U                    ; E5BE 3342
        STU    <<6,X                    ; E5C0 ef06
loc_E5C2
        LDA    <frame_count             ; E5C2 9618  8프레임마다 엔진 소리
        ANDA   #$07                     ; E5C4 8407
        BNE    loc_E5CD                 ; E5C6 2605
        LDB    #$19                     ; E5C8 c619  소리 번호 $19
        JSR    sound_request            ; E5CA bd89a3
loc_E5CD
        JSR    enemy_anim_step          ; E5CD bdd2e8
        JSR    enemy_move               ; E5D0 bdd38f
        JMP    enemy_free_if_outside    ; E5D3 7ecfc9

* 유형 20: 여덟 번째 명중마다 색 순환을 한 단계 진행한다. B는 보존. 한 대가 죽을 때까지 7단계. 색 스크립트의 잘못된 마지막 항목(bB:7AE2)에는 한 대로는 이르지 않는다.
car_damage_color
        PSHS   B                        ; E5D6 3404
        LDA    <$2E,X                   ; E5D8 a6882e
        BITA   #$20                     ; E5DB 8520  enemy_damage 전의 상태 바이트: b5 = 맞음
        BEQ    loc_E5E9                 ; E5DD 270a
        LDA    <$1A,X                   ; E5DF a6881a
        BITA   #$07                     ; E5E2 8507  내구력이 8의 배수
        BNE    loc_E5E9                 ; E5E4 2603
        JSR    enemy_color_step         ; E5E6 bdd244
loc_E5E9
        PULS   B,PC                     ; E5E9 3584

* 유형 2D: 스테이지 5의 두 보스(목록 FF9D). 관찰: 투구처럼 생긴 머리 둘. 흔들리는 두 상으로 갈라진 동안은 피격 불가. 유형 2E 를 던진다.
* 필드: -3 국면 0-4, +$12 흔들림 진폭(부호가 매 프레임 바뀜), +$13 최대 진폭, +$15 타이머. 내구력 14 + 2 * 난이도. (한 발 더 필요, E0EC 참고).
boss_2d_main
        LDU    #boss_2d_states          ; E5EB cef7ad
        JMP    [B,U]                    ; E5EE 6ed5

* 종류 2D, 상태 0.
boss_2d_init
        LDU    #boss_2d_init_data       ; E5F0 cef7bd  크기 $00, $08, 내구력 14
        JSR    set_sizes_scaled_hp      ; E5F3 bde0be
        LDD    ,U++                     ; E5F6 ecc1
        STD    <<-2,X                   ; E5F8 ed1e  $0040, 쓰이지 않음: 이 유형은 enemy_move 를 호출하지 않는다
        CLRA                            ; E5FA 4f
        STA    small_targets_dead       ; E5FB b73b4f  작은 표적이 하나도 파괴되지 않음
        STA    pair_dead                ; E5FE b73b0b
        STA    <<-3,X                   ; E601 a71d
        LDA    dip_difficulty_x2        ; E603 b63fc8
        STA    boss_rate                ; E606 b73b50  시작 비율 = 2 * 난이도
        LDD    #$0300                   ; E609 cc0300  $0300 = 비율 한 단계마다 768 프레임
        STD    boss_rate_timer          ; E60C fd3b51
        LDU    #boss_2d_anims           ; E60F ce67cc
        JMP    enemy_anim_start         ; E612 7ed28b

* 유형 2D, 상태 1: 유형 25 넷이 모두 파괴될 때까지 숨어 있다.
boss_2d_wait
        LDA    small_targets_dead       ; E615 b63b4f
        CMPA   #$04                     ; E618 8104  작은 표적 4개가 파괴되었는가?
        BNE    loc_E636                 ; E61A 261a
        JSR    enemy_anim_step          ; E61C bdd2e8
        LDA    <script_event            ; E61F 96a1
        BEQ    loc_E636                 ; E621 2713  등장 그림의 끝
        LDA    <<-$10,X                 ; E623 a610
        ORA    #$40                     ; E625 8a40  이제부터 맞을 수 있다
        STA    <<-$10,X                 ; E627 a710
        INC    spawning_off             ; E629 7c3b62  $3B62 값이 0이 아니면 새 보병 없음. 두 보스가 각각 1을 더하고, 다음 스테이지 시작 때 지워진다
        INC    <<-$0E,X                 ; E62C 6c12
        LDU    #boss_fight_colors_list  ; E62E ce7a43  색 애니메이션 두 개(보스마다 시작시킨다)
        LDB    #$02                     ; E631 c602
        JMP    color_anim_start         ; E633 7ec9ac
loc_E636
        RTS                             ; E636 39

* 유형 2D, 상태 2: 자체 명중 처리, 그다음 -3의 국면.
boss_2d_fight
        LDA    <<-$10,X                 ; E637 a610
        BITA   #$20                     ; E639 8520  이 프레임에 맞음
        BEQ    loc_E6A0                 ; E63B 2763
        BITA   #$04                     ; E63D 8504  이미 폭발 중
        BNE    loc_E669                 ; E63F 2628
        LDB    <$1A,X                   ; E641 e6881a
        SUBB   #$01                     ; E644 c001  탄마다 내구력 1
        STB    <$1A,X                   ; E646 e7881a
        BCC    loc_E682                 ; E649 2437
        INC    pair_dead                ; E64B 7c3b0b  보스 하나가 파괴되었다
        LDA    boss_rate                ; E64E b63b50
        CMPA   #$0D                     ; E651 810d  나머지 하나가 빨라진다: boss_rate + 3, 최대 13
        BCC    loc_E660                 ; E653 240b
        ADDA   #$03                     ; E655 8b03
        CMPA   #$0E                     ; E657 810e
        BCS    loc_E65D                 ; E659 2502
        LDA    #$0D                     ; E65B 860d  지금까지 실행된 적 없음: 첫 죽음 때 비율이 11 또는 12 일 때만
loc_E65D
        STA    boss_rate                ; E65D b73b50
loc_E660
        PSHS   PC,B                     ; E660 3484  enemy_damage 와 같은 스택 프레임
        LDY    #death_boss              ; E662 108ef383  보스 죽음 기록
        JMP    enemy_die                ; E666 7ed0f0
loc_E669
        LDY    #death_normal            ; E669 108ef35f  스테이지를 끝내지 않는 죽음 기록
        LDA    pair_dead                ; E66D b63b0b
        CMPA   #$02                     ; E670 8102  둘 중 마지막인가?
        BNE    loc_E67D                 ; E672 2609
        LDB    #$80                     ; E674 c680  버그(무해): $80 = 음악 페이드아웃을 마지막 폭발의 모든 프레임에서 요청한다(72 프레임 측정함). 유형 15 는 한 번만 한다(E198)
        JSR    sound_request            ; E676 bd89a3
        LDY    #death_boss              ; E679 108ef383  boss_dead 를 설정하는 죽음 기록
loc_E67D
        PSHS   PC,B                     ; E67D 3484
        JMP    enemy_die_run            ; E67F 7ed141  폭발 진행 중
loc_E682
        ANDA   #$DF                     ; E682 84df  살아남음: 다음 명중을 받을 준비
        ORA    #$40                     ; E684 8a40
        STA    <<-$10,X                 ; E686 a710
        LDB    #$15                     ; E688 c615  명중 소리
        JSR    sound_request            ; E68A bd89a3
        LDB    <$1A,X                   ; E68D e6881a
        CMPB   #$06                     ; E690 c106  내구력 6 이하:
        BLS    loc_E69A                 ; E692 2306
        LDU    #boss_2d_hit_anims       ; E694 ce67f0
        JMP    enemy_anim_start         ; E697 7ed28b
loc_E69A
        LDU    #boss_2d_damaged_anims   ; E69A ce6812  손상된 그림
        JMP    enemy_anim_start         ; E69D 7ed28b
loc_E6A0
        LDB    <<-3,X                   ; E6A0 e61d
        LSLB                            ; E6A2 58  국면 * 2
        LDU    #boss_2d_phases          ; E6A3 cef7b3
        JSR    [B,U]                    ; E6A6 add5
        JSR    boss_2d_rate             ; E6A8 bde728
        JSR    target_nearest_player    ; E6AB bdd3ba  가장 가까운 플레이어를 +$1E 에
        JSR    boss_2d_throw            ; E6AE bde759
        JMP    enemy_anim_step          ; E6B1 7ed2e8

* 유형 2D, 국면 0: 상이 하나인 시간을 설정한다.
boss_2d_rest_start
        CLR    <$12,X                   ; E6B4 6f8812  진폭 0
        LDA    #$50                     ; E6B7 8650  최대 80 픽셀
        STA    <$13,X                   ; E6B9 a78813
        LDA    #$18                     ; E6BC 8618  효과 없음: A는 E6C4 에서 다시 읽는다
        LDU    #boss_2d_phase_times     ; E6BE cef7c2
        LDB    boss_rate                ; E6C1 f63b50
        LDA    B,U                      ; E6C4 a6c5  $20 에서 $11 프레임까지, 비율이 높을수록 짧다
        STA    <$15,X                   ; E6C6 a78815
        INC    <<-3,X                   ; E6C9 6c1d
        RTS                             ; E6CB 39

* 유형 2D, 국면 1: 상이 하나, 시간이 끝날 때까지 피격 가능.
boss_2d_rest
        DEC    <$15,X                   ; E6CC 6a8815
        BNE    loc_E6D9                 ; E6CF 2608
        LDA    <<-$10,X                 ; E6D1 a610  b6 끔: 갈라진 동안은 맞지 않는다
        ANDA   #$BF                     ; E6D3 84bf
        STA    <<-$10,X                 ; E6D5 a710
        INC    <<-3,X                   ; E6D7 6c1d
loc_E6D9
        RTS                             ; E6D9 39

* 유형 2D, 국면 2: 두 상이 벌어진다.
boss_2d_split
        STA    <saved_a                 ; E6DA 97e7
        LDA    #$0B                     ; E6DC 860b  bB:7167 의 뱅크
        STA    IO_BANKSWITCH            ; E6DE b77000
        LDA    <saved_a                 ; E6E1 96e7
        JSR    en_shake_grow            ; E6E3 bd7167  진폭 + 1, 반대쪽
        LDA    <script_event            ; E6E6 96a1
        BEQ    loc_E6FA                 ; E6E8 2710  최대 진폭에 도달
        LDU    #boss_2d_phase_times     ; E6EA cef7c2
        LDB    boss_rate                ; E6ED f63b50
        COMB                            ; E6F0 53  표를 거꾸로 읽는다: 비율이 높을수록 길다
        ANDB   #$0F                     ; E6F1 c40f
        LDA    B,U                      ; E6F3 a6c5
        STA    <$15,X                   ; E6F5 a78815
        INC    <<-3,X                   ; E6F8 6c1d
loc_E6FA
        RTS                             ; E6FA 39

* 유형 2D, 국면 3: 벌어진 채로 있는다.
boss_2d_apart
        STA    <saved_a                 ; E6FB 97e7
        LDA    #$0B                     ; E6FD 860b
        STA    IO_BANKSWITCH            ; E6FF b77000
        LDA    <saved_a                 ; E702 96e7
        JSR    en_shake_grow            ; E704 bd7167  진폭은 그대로, 매 프레임 쪽을 바꾼다
        DEC    <$15,X                   ; E707 6a8815
        BNE    loc_E70E                 ; E70A 2602
        INC    <<-3,X                   ; E70C 6c1d
loc_E70E
        RTS                             ; E70E 39

* 유형 2D, 국면 4: 두 상이 다시 합쳐진다.
boss_2d_join
        STA    <saved_a                 ; E70F 97e7
        LDA    #$0B                     ; E711 860b
        STA    IO_BANKSWITCH            ; E713 b77000
        LDA    <saved_a                 ; E716 96e7
        JSR    en_shake_shrink          ; E718 bd718f  진폭 - 1, 반대쪽
        LDA    <script_event            ; E71B 96a1
        BEQ    loc_E727                 ; E71D 2708  진폭이 0인가?
        LDA    <<-$10,X                 ; E71F a610  다시 맞을 수 있음
        ORA    #$40                     ; E721 8a40
        STA    <<-$10,X                 ; E723 a710
        CLR    <<-3,X                   ; E725 6f1d  국면 0
loc_E727
        RTS                             ; E727 39

* 유형 2D: 시간에 따라 boss_rate 를 올린다. 플레이어가 죽은 뒤에는 최대 8. 두 보스가 다 호출하므로 둘일 때 타이머가 두 배로 빠르다. (호출 768 번 = 384 프레임).
boss_2d_rate
        LDA    player_died              ; E728 b63b0c  이 프레임에 플레이어가 죽었는가?
        BEQ    loc_E739                 ; E72B 270c
        LDA    boss_rate                ; E72D b63b50  비율을 8로 제한한다
        CMPA   #$08                     ; E730 8108
        BCS    loc_E739                 ; E732 2505
        LDA    #$08                     ; E734 8608
        STA    boss_rate                ; E736 b73b50
loc_E739
        LDY    boss_rate_timer          ; E739 10be3b51
        LEAY   <<-1,Y                   ; E73D 313f  다음 단계까지 한 프레임 줄인다
        BNE    loc_E754                 ; E73F 2613
        LDA    boss_rate                ; E741 b63b50
        CMPA   #$0F                     ; E744 810f  15 = 최고 비율
        BCC    loc_E749                 ; E746 2401
        INCA                            ; E748 4c
loc_E749
        STA    boss_rate                ; E749 b73b50
        LDY    #$0300                   ; E74C 108e0300  호출 768 번 뒤에 다음 단계
        CMPA   #$0F                     ; E750 810f  효과 없음: 분기가 바로 다음 명령으로 간다(E1FF 는 여기서 가속하지만 이 유형은 움직이지 않는다)
        BCC    loc_E754                 ; E752 2400
loc_E754
        STY    boss_rate_timer          ; E754 10bf3b51
        RTS                             ; E758 39

* 유형 2D: 지연이 끝나면 유형 2E 를 던진다. E22C 와 같은 방식.
boss_2d_throw
        DEC    <$17,X                   ; E759 6a8817
        LDA    <$17,X                   ; E75C a68817
        CMPA   #$08                     ; E75F 8108  던지기 8프레임 전:
        BNE    loc_E76E                 ; E761 260b
        LDY    <$1E,X                   ; E763 10ae881e
        LDA    <<-$10,Y                 ; E767 a630  표적이 살아 있는가?
        BITA   #$40                     ; E769 8540
        BEQ    loc_E799                 ; E76B 272c  아니오: 지연을 다시 시작한다
        RTS                             ; E76D 39
loc_E76E
        LDA    <$17,X                   ; E76E a68817
        BEQ    loc_E774                 ; E771 2701  지연이 끝나지 않음
        RTS                             ; E773 39
loc_E774
        LDY    <$1E,X                   ; E774 10ae881e
        LDA    <<-$10,Y                 ; E778 a630  표적을 다시 검사한다
        BITA   #$40                     ; E77A 8540
        BEQ    loc_E799                 ; E77C 271b
        CLRA                            ; E77E 4f  이 프레임에 보이는 상의 위치에서 시작한다
        LDB    <<-$0C,X                 ; E77F e614
        STD    spawn_x                  ; E781 fd3b02
        LDB    <<-$0A,X                 ; E784 e616
        STD    spawn_y                  ; E786 fd3b04
        LDA    #$2E                     ; E789 862e  종류 $2E, 배치 0
        LDB    #$00                     ; E78B c600
        STD    spawn_type               ; E78D fd3b06
        STX    <tmpa8                   ; E790 9fa8
        JSR    enemy_spawn              ; E792 bdce22
        LEAY   ,X                       ; E795 3184  새 물체의 기록, 쓰지 않음
        LDX    <tmpa8                   ; E797 9ea8
loc_E799
        LDU    #boss_2d_throw_times     ; E799 cef7d2  비율에 따른 지연, $A0에서 8프레임까지 줄어든다
        JSR    random                   ; E79C bdd423
        LDB    diff_level               ; E79F f63fc0
        LSRB                            ; E7A2 54  난이도 랭크 / 2 + boss_rate ...
        ADDB   boss_rate                ; E7A3 fb3b50
        CMPB   #$0F                     ; E7A6 c10f  ... 최대 15 로 제한
        BCS    loc_E7AC                 ; E7A8 2502
        LDB    #$0F                     ; E7AA c60f
loc_E7AC
        ANDA   #$0F                     ; E7AC 840f  난수 0-15 를 더한다
        ADDA   B,U                      ; E7AE abc5
        STA    <$17,X                   ; E7B0 a78817
        RTS                             ; E7B3 39

* 유형 40 (스테이지 6): 유형 2F 가 내보내는 유도 물체(스크립트 F911). 관찰: 분홍색 가시 포자. 유형 2E 와 같지만 자체 그림을 쓰고 시작 속도는 프레임당 1.25 픽셀.
homing_40_main
        JSR    enemy_damage             ; E7B4 bdd08b
        LDU    #homing_40_states        ; E7B7 cef7e2
        JMP    [B,U]                    ; E7BA 6ed5

* 종류 40, 상태 0.
homing_40_init
        LDU    #homing_40_anims         ; E7BC ce6700
        BRA    loc_E7D7                 ; E7BF 2016

* 유형 40, 상태 1: 시작 속도.
homing_40_aim
        JSR    target_nearest_player    ; E7C1 bdd3ba
        JSR    aim_at_target            ; E7C4 bdd417  플레이어로 향하는 방향
        LDU    #speeds_2_5px            ; E7C7 ce7e55  2.5픽셀 속도, 아래에서 반으로 줄인다
        BRA    homing_start             ; E7CA 201d

* 유형 2E (스테이지 5): 유형 2D 가 던지는 유도 물체. 관찰: 플레이어를 따라다니는 공. 내구력 1. 플레이어 쪽으로 날다가 감속하고, 그다음 플레이어를 따라간다.
* 필드: -3 국면, +6 / +$12 가속도 x / y, +$15 첫 x 속도의 상위 바이트.
homing_2e_main
        JSR    enemy_damage             ; E7CC bdd08b
        LDU    #homing_2e_states        ; E7CF cef7e8
        JMP    [B,U]                    ; E7D2 6ed5

* 종류 2E, 상태 0.
homing_2e_init
        LDU    #homing_2e_anims         ; E7D4 ce66c8
loc_E7D7
        JSR    enemy_anim_start         ; E7D7 bdd28b
        LDU    #homing_sizes            ; E7DA cef7f2  크기 $09, $06, 내구력 1
        JMP    set_sizes_hp             ; E7DD 7ee3f3

* 유형 2E, 상태 1: 시작 속도. 공통 부분은 E7E9.
homing_2e_aim
        JSR    target_nearest_player    ; E7E0 bdd3ba
        JSR    aim_at_target            ; E7E3 bdd417  플레이어로 향하는 방향
        LDU    #speeds_2_25px           ; E7E6 ce7e15  2.25픽셀 속도, 아래에서 반으로 줄인다

* 입력: U = 속도 표. 플레이어 쪽으로 그 속도의 절반과, 반대 방향의 가속도로 시작한다.
homing_start
        STA    <saved_a                 ; E7E9 97e7
        LDA    #$0B                     ; E7EB 860b
        STA    IO_BANKSWITCH            ; E7ED b77000
        LDA    <saved_a                 ; E7F0 96e7
        LDB    <$18,X                   ; E7F2 e68818
        LSLB                            ; E7F5 58  방향당 4바이트
        LSLB                            ; E7F6 58
        LEAU   B,U                      ; E7F7 33c5
        LDD    ,U                       ; E7F9 ecc4
        ASRA                            ; E7FB 47  x 속도의 절반
        RORB                            ; E7FC 56
        STD    <<-2,X                   ; E7FD ed1e
        STA    <$15,X                   ; E7FF a78815  국면 0에서 이 부호를 비교한다
        LDD    <<2,U                    ; E802 ec42
        ASRA                            ; E804 47  y 속도의 절반
        RORB                            ; E805 56
        STD    ,X                       ; E806 ed84
        JSR    accel_to_target          ; E808 bdd4e6  플레이어 쪽 가속도 ...
        LDD    <<6,X                    ; E80B ec06
        COMA                            ; E80D 43  ... x에서 뒤집음: 감속
        COMB                            ; E80E 53
        ADDD   #$0001                   ; E80F c30001
        STD    <<6,X                    ; E812 ed06
        LDD    <$12,X                   ; E814 ec8812
        COMA                            ; E817 43  ... y에서도
        COMB                            ; E818 53
        ADDD   #$0001                   ; E819 c30001
        STD    <$12,X                   ; E81C ed8812
        CLR    <<-3,X                   ; E81F 6f1d
        LDA    <<-$10,X                 ; E821 a610  맞을 수 있고 해를 준다
        ORA    #$40                     ; E823 8a40
        STA    <<-$10,X                 ; E825 a710
        INC    <<-$0E,X                 ; E827 6c12
        BRA    loc_E833                 ; E829 2008

* 유형 2E 와 40, 상태 2: 국면을 실행하고, 가속하고, 움직인다.
homing_fly
        LDU    #homing_phases           ; E82B cef7ee
        LDB    <<-3,X                   ; E82E e61d  국면 * 2
        LSLB                            ; E830 58
        JSR    [B,U]                    ; E831 add5
loc_E833
        JSR    enemy_accel_xy_move      ; E833 bdd382  두 가속도를 더한 뒤 움직인다
        JSR    enemy_anim_step          ; E836 bdd2e8
        JMP    enemy_free_if_outside    ; E839 7ecfc9

* 국면 0: x 속도의 부호가 바뀌거나 y 속도가 $18/256 이하가 될 때까지 감속한다.
homing_brake
        LDA    <<-2,X                   ; E83C a61e
        EORA   <$15,X                   ; E83E a88815  부호가 처음과 다르다
        BMI    loc_E852                 ; E841 2b0f
        LDD    ,X                       ; E843 ec84
        BPL    loc_E84C                 ; E845 2a05
        COMA                            ; E847 43  y 속도의 절댓값
        COMB                            ; E848 53
        ADDD   #$0001                   ; E849 c30001
loc_E84C
        CMPD   #$0018                   ; E84C 10830018  프레임당 $18/256 픽셀
        BHI    loc_E866                 ; E850 2214
loc_E852
        JSR    accel_to_target          ; E852 bdd4e6  플레이어 쪽으로 새 가속도
        INC    <<-3,X                   ; E855 6c1d
        LDU    #homing_2e_fast_anims    ; E857 ce66e8  유형 2E 의 빠른 그림
        LDA    <<-$0F,X                 ; E85A a611
        CMPA   #$40                     ; E85C 8140  유형 $40 에는 자체 그림이 있다
        BNE    loc_E863                 ; E85E 2603
        LDU    #homing_40_fast_anims    ; E860 ce671e
loc_E863
        JMP    enemy_anim_start         ; E863 7ed28b
loc_E866
        RTS                             ; E866 39

* 국면 1: 매 프레임 가장 가까운 플레이어 쪽으로 가속한다.
homing_follow
        JSR    target_nearest_player    ; E867 bdd3ba
        LDA    homing_off               ; E86A b63b64  유형 42 가 전환함: 마지막 가속도를 유지한다
        BEQ    loc_E870                 ; E86D 2701
        RTS                             ; E86F 39
loc_E870
        LDY    <$1E,X                   ; E870 10ae881e
        LDA    <<-$10,Y                 ; E874 a630
        BITA   #$40                     ; E876 8540  표적이 살아 있는가?
        BNE    loc_E87B                 ; E878 2601
        RTS                             ; E87A 39
loc_E87B
        JSR    accel_to_target          ; E87B bdd4e6
        LDD    <<6,X                    ; E87E ec06  효과 없음: 같은 워드를 읽어 그대로 저장한다(E882 도 같음)
        STD    <<6,X                    ; E880 ed06
        LDD    <$12,X                   ; E882 ec8812
        STD    <$12,X                   ; E885 ed8812
        RTS                             ; E888 39

* 유형 2C (스테이지 3): 4부분짜리 폭발. 끝나면 스테이지 승리. 기지의 핵인 유형 18 의 끝(DA39)에서 만든다.
boss_blast_main
        LDU    #boss_blast_states       ; E889 cef7f5
        JMP    [B,U]                    ; E88C 6ed5

* 유형 2C, 21, 3B, 3C, 상태 0: 폭발 그림, 접촉 없음.
blast_4part_init
        LDU    #blast_4part_anims       ; E88E ce652e
        JSR    enemy_anim_start         ; E891 bdd28b
        CLR    <<$0D,X                  ; E894 6f0d  플레이어나 탄과 접촉 없음
        CLR    <<$0F,X                  ; E896 6f0f
        INC    <<-$0E,X                 ; E898 6c12
        LDB    #$2E                     ; E89A c62e  폭발 소리
        JMP    sound_request            ; E89C 7e89a3

* 종류 2C, 상태 1.
boss_blast_run
        JSR    enemy_anim_step          ; E89F bdd2e8
        LDA    <script_event            ; E8A2 96a1
        BMI    loc_E8AE                 ; E8A4 2b08  b7 = 폭발의 끝
        BEQ    loc_E8AB                 ; E8A6 2703
        JSR    map_replace_blocks       ; E8A8 bdc72d  표식: 그 아래의 배경 타일을 바꾼다
loc_E8AB
        JMP    enemy_free_if_outside    ; E8AB 7ecfc9
loc_E8AE
        INC    boss_dead                ; E8AE 7c3b2d  스테이지 승리
        JMP    enemy_free               ; E8B1 7ecfd5

* 유형 21 (스테이지 6): 다른 효과가 없는 4부분짜리 폭발. 유형 3A 의 스크립트 F8BB 가 심장 둘레에 만든다.
blast_21_main
        LDU    #blast_21_states         ; E8B4 cef7f9
        JMP    [B,U]                    ; E8B7 6ed5

* 종류 21, 상태 1.
blast_21_run
        JSR    enemy_anim_step          ; E8B9 bdd2e8
        LDA    <script_event            ; E8BC 96a1
        BMI    loc_E8C3                 ; E8BE 2b03  b7 = 폭발의 끝
        JMP    enemy_free_if_outside    ; E8C0 7ecfc9
loc_E8C3
        JMP    enemy_free               ; E8C3 7ecfd5

* 유형 3B 와 3C: 배경 타일도 바꾸는 폭발(표 FB36). 유형 34 가 죽을 때 만든다.
blast_3b_main
        LDU    #blast_3b_states         ; E8C6 cef7fd
        JMP    [B,U]                    ; E8C9 6ed5

* 유형 3B 와 3C, 상태 1.
blast_3b_run
        JSR    enemy_anim_step          ; E8CB bdd2e8
        LDA    <script_event            ; E8CE 96a1
        BMI    loc_E8DA                 ; E8D0 2b08  b7 = 폭발의 끝
        BEQ    loc_E8D7                 ; E8D2 2703
        JSR    map_replace_blocks       ; E8D4 bdc72d  표식: 그 아래의 배경 타일을 바꾼다
loc_E8D7
        JMP    enemy_free_if_outside    ; E8D7 7ecfc9
loc_E8DA
        JMP    enemy_free               ; E8DA 7ecfd5

* 유형 41: 스테이지 인덱스 6의 적 목록에 있는 보이지 않는 스위치. 보병 생성을 끄거나 켜고($3B62) 스스로 사라진다. 놓인 거리: 1536 (끔, 장갑차 구간), 1920 (켬), 5120 (끔, 소굴).
switch_41_main
        LDA    spawning_off             ; E8DD b63b62
        BEQ    loc_E8E7                 ; E8E0 2705
        CLR    spawning_off             ; E8E2 7f3b62  꺼져 있었음: 다시 켠다
        BRA    loc_E8EA                 ; E8E5 2003
loc_E8E7
        INC    spawning_off             ; E8E7 7c3b62  끔
loc_E8EA
        JMP    enemy_free               ; E8EA 7ecfd5

* 유형 42: 유형 41 처럼 보이지 않는 스위치, homing_off 용. 5856 (끔)과 6088 (켬)에 놓인다. 두 플래그 다 스테이지 시작 때 0이므로(b0:7212) 스위치가 어긋날 수 없다.
switch_42_main
        LDA    homing_off               ; E8ED b63b64
        BEQ    loc_E8F7                 ; E8F0 2705
        CLR    homing_off               ; E8F2 7f3b64  유도 켬
        BRA    loc_E8FA                 ; E8F5 2003
loc_E8F7
        INC    homing_off               ; E8F7 7c3b64  유도 끔
loc_E8FA
        JMP    enemy_free               ; E8FA 7ecfd5

* 유형 30-33 (스테이지 인덱스 6): 유형 7 탄 6개를 한 줄로 내보내는 발사구. 유형이 방향을 정한다: 30 아래, 31 위, 32 왼쪽, 33 오른쪽. 관찰: 불길을 뿜는 노즐.
emitter_main
        LDU    #emitter_states          ; E8FD cef801
        JMP    [B,U]                    ; E900 6ed5

* 유형 30-33, 상태 0.
emitter_init
        LDA    <<-$0F,X                 ; E902 a611
        SUBA   #$30                     ; E904 8030  변형 0-3 = 탄의 방향
        STA    <<-3,X                   ; E906 a71d
        LDU    #emitter_anims           ; E908 ce6732  변형마다 애니메이션 목록 하나(넷이 모두 같다)
        LSLA                            ; E90B 48
        LEAU   A,U                      ; E90C 33c6
        JSR    random                   ; E90E bdd423
        ANDA   #$1F                     ; E911 841f  첫 지연은 난수 0-31 (0은 256 으로 센다)
        STA    <$17,X                   ; E913 a78817
        INC    <<-$0E,X                 ; E916 6c12
        JMP    enemy_anim_start         ; E918 7ed28b

* 유형 30-33, 상태 1: 지연이 끝나고 x가 변형의 범위 안이면 쏜다.
emitter_run
        JSR    enemy_anim_step          ; E91B bdd2e8
        LDU    #emitter_30_window       ; E91E cef805  변형 0과 1: x $20-$D8
        LDA    <<-3,X                   ; E921 a61d
        CMPA   #$01                     ; E923 8101  변형 0 또는 1인가?
        BLS    loc_E931                 ; E925 230a
        LDU    #emitter_32_window       ; E927 cef809  변형 2: x $20-$80
        CMPA   #$02                     ; E92A 8102
        BEQ    loc_E931                 ; E92C 2703
        LDU    #emitter_33_window       ; E92E cef80d  변형 3: x $80-$D8
loc_E931
        JSR    in_window                ; E931 bdd58d
        BCC    loc_E969                 ; E934 2433  범위 밖: 지연을 세지 않는다
        DEC    <$17,X                   ; E936 6a8817
        BNE    loc_E969                 ; E939 262e  지연이 끝나지 않음
        CLRA                            ; E93B 4f  탄은 발사구에서 시작한다
        LDB    <<-$0C,X                 ; E93C e614
        STD    spawn_x                  ; E93E fd3b02
        LDB    <<-$0A,X                 ; E941 e616
        STD    spawn_y                  ; E943 fd3b04
        LDD    #$0706                   ; E946 cc0706  탄 유형 7, 기록 6개
        STA    <saved_a                 ; E949 97e7
        LDA    #$0B                     ; E94B 860b
        STA    IO_BANKSWITCH            ; E94D b77000
        LDA    <saved_a                 ; E950 96e7
        JSR    shot_group_spawn         ; E952 bd6f84  빈 탄 기록 6개를 한 줄로 채운다
        BCC    loc_E96C                 ; E955 2415  빈 기록이 모자란다
        LDB    #$0D                     ; E957 c60d  발사구의 소리
        JSR    sound_request            ; E959 bd89a3
        LDU    #emitter_delays          ; E95C cef811  지연 $80-$F0, 난수
        JSR    random                   ; E95F bdd423
        ANDA   #$07                     ; E962 8407
        LDB    A,U                      ; E964 e6c6
        STB    <$17,X                   ; E966 e78817
loc_E969
        JMP    enemy_free_if_outside    ; E969 7ecfc9
loc_E96C
        LDA    #$08                     ; E96C 8608  8프레임 뒤에 다시 시도한다
        STA    <$17,X                   ; E96E a78817
        BRA    loc_E969                 ; E971 20f6

* 적 탄 유형 7 (탄 표 A151 의 항목 A15F, 기록은 X=$1540 부터): 유형 30-33 이 만드는 한 줄의 6조각 가운데 하나. 관찰: 모여서 세로나 가로로 뻗은 불길이 된다.
* 필드: -3 방향(0 아래, 1 위, 2 왼쪽, 3 오른쪽), +6 조각 번호 5-0, +7 타이머. 상태 0 시작, 1 대기, 2 뻗어 나감, 3 멈춰 있다가 사라짐.
* 대기 시간이 서로 달라서 조각들이 한 줄로 퍼지고 거의 함께 사라진다.
eshot7_main
        LDU    #eshot7_states           ; E973 cef819
        LDB    <<-$0E,X                 ; E976 e612
        LSLB                            ; E978 58
        JMP    [B,U]                    ; E979 6ed5

* 탄 유형 7, 상태 0: 조각과 방향에 따른 그림.
eshot7_init
        STA    <saved_a                 ; E97B 97e7
        LDA    #$0B                     ; E97D 860b  그림 표의 뱅크
        STA    IO_BANKSWITCH            ; E97F b77000
        LDA    <saved_a                 ; E982 96e7
        LDU    #eshot7_by_piece         ; E984 ce6cc0
        LDB    <<6,X                    ; E987 e606  조각 번호
        LSLB                            ; E989 58
        LDU    B,U                      ; E98A eec5
        LDB    <<-3,X                   ; E98C e61d  방향
        LSLB                            ; E98E 58
        LEAU   B,U                      ; E98F 33c5
        JSR    enemy_anim_start         ; E991 bdd28b

* 이 조각의 현재 상태 타이머를 넣고 다음 상태로 간다.
eshot7_next_state
        LDU    #eshot7_time_ptrs        ; E994 cef831
        LDB    <<6,X                    ; E997 e606  조각 번호
        LSLB                            ; E999 58
        LDU    B,U                      ; E99A eec5
        LDB    <<-$0E,X                 ; E99C e612  항목 0-2 = 상태 1, 2, 3의 시간
        LDA    B,U                      ; E99E a6c5
        STA    <<7,X                    ; E9A0 a707
        INC    <<-$0E,X                 ; E9A2 6c12
        RTS                             ; E9A4 39

* 탄 유형 7, 상태 1: 기다린 뒤 속도를 설정한다.
eshot7_wait
        DEC    <<7,X                    ; E9A5 6a07
        BNE    loc_E9BC                 ; E9A7 2613
        LDU    #eshot7_speeds           ; E9A9 cef821
        LDB    <<-3,X                   ; E9AC e61d  방향
        LSLB                            ; E9AE 58
        LSLB                            ; E9AF 58
        LEAU   B,U                      ; E9B0 33c5
        LDD    ,U                       ; E9B2 ecc4  x 속도: 0 또는 4픽셀
        STD    <<-2,X                   ; E9B4 ed1e
        LDD    <<2,U                    ; E9B6 ec42  y 속도
        STD    ,X                       ; E9B8 ed84
        BRA    eshot7_next_state        ; E9BA 20d8
loc_E9BC
        RTS                             ; E9BC 39

* 탄 유형 7, 상태 2: 타이머가 끝날 때까지 움직인다.
eshot7_move
        JSR    enemy_move               ; E9BD bdd38f
        DEC    <<7,X                    ; E9C0 6a07
        BEQ    eshot7_next_state        ; E9C2 27d0  줄에서 제자리에 도달했다
        RTS                             ; E9C4 39

* 탄 유형 7, 상태 3: 멈춰서 깜박이다가 기록을 비운다.
eshot7_stand
        JSR    enemy_anim_step          ; E9C5 bdd2e8
        DEC    <<7,X                    ; E9C8 6a07
        BNE    loc_E9CE                 ; E9CA 2602
        CLR    <<-$10,X                 ; E9CC 6f10  비어 있음
loc_E9CE
        RTS                             ; E9CE 39

* 유형 3D, 3E, 3F (스테이지 6). 관찰: 막대에 달려 위아래로 미끄러지는 가시 공. 닿으면 해롭고 탄은 통과한다. 경로만 서로 다르다.
* 유형 3D: path_3d, 느리고 고르다.
press_3d_main
        LDU    #press_3d_states         ; E9CF cef84f
        JMP    [B,U]                    ; E9D2 6ed5

* 유형 3E: path_3e, 24 프레임 아래로, 96 대기, 24 프레임 위로, 96 대기.
press_3e_main
        LDU    #press_3e_states         ; E9D4 cef853
        JMP    [B,U]                    ; E9D7 6ed5

* 유형 3F: path_3f, 12 프레임 아래로, 128 대기, 12 프레임 위로, 128 대기.
press_3f_main
        LDU    #press_3f_states         ; E9D9 cef857
        JMP    [B,U]                    ; E9DC 6ed5

* 종류 3E, 상태 0.
press_3e_init
        LDU    #path_3e                 ; E9DE cef870
        BRA    loc_E9EB                 ; E9E1 2008

* 종류 3F, 상태 0.
press_3f_init
        LDU    #path_3f                 ; E9E3 cef888
        BRA    loc_E9EB                 ; E9E6 2003

* 유형 3D, 상태 0. 공통 부분은 U = 경로로 E9EB 에서 시작한다.
press_3d_init
        LDU    #path_3d                 ; E9E8 cef862
loc_E9EB
        JSR    motion_script_start      ; E9EB bdd462  프레임, x 속도, y 속도
        LDU    #press_3d_anims          ; E9EE ce674c
        JSR    enemy_anim_start         ; E9F1 bdd28b
        LDU    #press_sizes             ; E9F4 cef85b  크기 $07, $00: 탄은 통과한다
        JMP    set_sizes_hp             ; E9F7 7ee3f3

* 유형 3D-3F, 상태 1: x가 0-$E0 인 동안만 움직인다.
press_move
        LDU    #press_window            ; E9FA cef85e
        JSR    in_window                ; E9FD bdd58d
        BCC    loc_EA0E                 ; EA00 240c  범위 밖: 멈춰 있는다
        LDA    <<-$10,X                 ; EA02 a610
        ORA    #$40                     ; EA04 8a40  이제부터 해를 준다(b6 은 지워지지 않는다)
        STA    <<-$10,X                 ; EA06 a710
        JSR    motion_script_step       ; EA08 bdd474  경로의 다음 단계
        JSR    enemy_move               ; EA0B bdd38f
loc_EA0E
        JMP    enemy_free_if_outside    ; EA0E 7ecfc9
