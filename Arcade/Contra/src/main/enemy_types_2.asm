* enemy_types_2 - 시작 주소 $E021
* 배치형 적 종류별 처리 2: 벽 보스와 승강기 등.

* ===== 적 유형 15, 1A, 1B, 1F-23, 25-28 (끝부분), 2C-42, 적 탄 유형 7, 그리고 적이 탄을 쏘는 공통 루틴 =====
* 모든 처리기: X = 기록, B = 상태 * 2 (-$0E 에서), CD1A 의 루프가 매 프레임 호출한다.
* x = -$0D/-$0C, 모니터의 가로(0 = 오른쪽 가장자리, 왼쪽으로 갈수록 커짐). y = +3의 b0 과 -$0A, 모니터의 아래 방향.
* +$0D = 플레이어와의 접촉 판정 반폭, +$0F = 플레이어 탄에 대한 반폭(0 = 없음), +$1A = 내구력.
* $10A1 = 방금 진행한 스크립트의 이벤트: 0 없음, b7 켜짐 = 끝, 그 밖의 값 = 스크립트 안의 표식.
* 유형 27 과 28: 새 연발을 시작한다. 출력: +$19 = 탄 번호 0, +$17 = 첫 탄까지 2프레임.
burst_restart
        CLRA                            ; E021 4f

* 입력: A = 탄 번호. 2프레임 뒤에 다음 탄.
burst_next_shot
        STA    <$19,X                   ; E022 a78819  이 연발에서 쏜 탄 수
        LDA    #$02                     ; E025 8602  두 탄 사이 2프레임
        STA    <$17,X                   ; E027 a78817
        RTS                             ; E02A 39

* 유형 27 과 28, 상태 4: 연발 뒤의 그림을 끝까지 돌린다.
burst_after_fire
        JSR    enemy_anim_step          ; E02B bdd2e8
        LDA    <script_event            ; E02E 96a1  애니메이션의 이벤트
        BEQ    loc_E034                 ; E030 2702
        INC    <<-$0E,X                 ; E032 6c12  끝에 도달: 한동안 열려 있는다
loc_E034
        RTS                             ; E034 39

* 유형 27 과 28, 상태 5: +$15 프레임 동안 열려 있다가 닫히고 피격 불가가 된다.
burst_close
        LDA    <$15,X                   ; E035 a68815
        BEQ    loc_E040                 ; E038 2706  0 = 열린 시간이 끝났다
        DEC    <$15,X                   ; E03A 6a8815
        BEQ    loc_E040                 ; E03D 2701
        RTS                             ; E03F 39
loc_E040
        JSR    enemy_anim_step          ; E040 bdd2e8
        LDA    <script_event            ; E043 96a1  이 이벤트에서 닫힘
        BEQ    loc_E066                 ; E045 271f
        LDA    <$1A,X                   ; E047 a6881a  닫힌 동안 실제 내구력을 보관한다
        STA    <$1D,X                   ; E04A a7881d
        LDA    #$FF                     ; E04D 86ff  $FF = 파괴할 수 없음
        STA    <$1A,X                   ; E04F a7881a

* 다시 열릴 때까지의 지연: burst_delay_table (랭크) + 난수 0-127. 상태 2에서 계속한다.
burst_wait_again
        JSR    random                   ; E052 bdd423
        ANDA   #$7F                     ; E055 847f  난수 0-127 프레임
        LDB    diff_level               ; E057 f63fc0
        LDU    #burst_delay_table       ; E05A cef6a3
        ADDA   B,U                      ; E05D abc5  난이도 랭크의 값을 더한다
        STA    <$15,X                   ; E05F a78815
        LDA    #$02                     ; E062 8602  상태 2 = 지연 뒤에 연다
        STA    <<-$0E,X                 ; E064 a712
loc_E066
        RTS                             ; E066 39

* 유형 28 (스테이지 3): 유형 27 과 비슷한 두 부분짜리 해치, 연발당 5발. 내구력 14 + 2 * 난이도. 관찰: 마지막 기지 벽의 넓은 덧문, 검은 공 5개를 부채꼴로 떨어뜨린다.
burst_28_main
        JSR    enemy_damage             ; E067 bdd08b  죽었으면 돌아오지 않는다
        LDU    #burst_28_states         ; E06A cef6bc
        JMP    [B,U]                    ; E06D 6ed5

* 종류 28, 상태 0.
burst_28_init
        LDU    #burst_28_anims          ; E06F ce6b06
        JSR    enemy_anim_start         ; E072 bdd28b
        LDU    #burst_28_sizes          ; E075 cef6c8  크기 $00, $1E, 내구력 14
        JMP    burst_init_sizes         ; E078 7edf26

* 유형 28, 상태 1: y가 0-$C0 (스테이지 유형 0-2) 또는 x가 $20-$C0 이 될 때까지 기다린다.
burst_28_wait
        LDU    #burst_28_window         ; E07B cef6cb
        JSR    in_window                ; E07E bdd58d  캐리 = 범위 안
        BCC    loc_E08F                 ; E081 240c
        LDA    <<-$10,X                 ; E083 a610  b6 = 맞을 수 있음
        ORA    #$40                     ; E085 8a40
        STA    <<-$10,X                 ; E087 a710
        JSR    burst_restart            ; E089 bde021
        JMP    burst_wait_again         ; E08C 7ee052  지연과 상태 2를 설정한다
loc_E08F
        RTS                             ; E08F 39

* 유형 28, 상태 3: 아래로 부채꼴로 5발을 쏜다: 가로 오프셋 4부터 $34 까지, 방향 6-10.
burst_28_fire
        LDU    #burst_shot_record       ; E090 cef690  탄 유형 0, 상태 바이트 $C1
        STU    burst_shot_ptr           ; E093 ff3b53
        LDU    #burst_28_offsets        ; E096 cef6d3  각 탄의 x, y 오프셋
        STU    burst_offset_ptr         ; E099 ff3b55
        LDU    #burst_28_dirs           ; E09C cef6dd  각 탄의 방향
        STU    burst_dir_ptr            ; E09F ff3b57
        LDA    #$05                     ; E0A2 8605  탄 5 개
        STA    burst_count              ; E0A4 b73b28
        JSR    burst_step               ; E0A7 bddfa5
        JMP    burst_end_check          ; E0AA 7edf7b  마지막 탄 뒤에 다음 상태

* 유형 25: 스테이지 2와 5의 보스 방에 4개씩. 관찰: 조작대에 박힌 둥근 색 램프. 내구력 6 + 2 * 난이도, 한 발 더 맞혀야 한다(E0F1 의 BCC). 4개를 파괴하면 유형 15 / 2D 가 열린다.
target_25_main
        LDU    #target_25_states        ; E0AD cef6e2
        JMP    [B,U]                    ; E0B0 6ed5

* 종류 25, 상태 0.
target_25_init
        LDU    #target_25_anims         ; E0B2 ce6b66
        JSR    enemy_anim_start         ; E0B5 bdd28b
        JSR    stage5_skip_wait         ; E0B8 bddf3c  스테이지 인덱스 5: 128 프레임 뒤가 아니라 바로 나타난다
        LDU    #target_25_sizes         ; E0BB cef6e8

* 입력: U -> 접촉 판정 반폭, 피격 판정 반폭, 내구력. 2 * 난이도를 더한다. 다음 상태로. 출력: U는 3바이트 뒤.
set_sizes_scaled_hp
        LDD    ,U++                     ; E0BE ecc1
        STA    <<$0D,X                  ; E0C0 a70d  플레이어와의 접촉
        STB    <<$0F,X                  ; E0C2 e70f  플레이어 탄
        LDA    ,U+                      ; E0C4 a6c0
        ADDA   dip_difficulty_x2        ; E0C6 bb3fc8  $3FC8 = DIP 스위치 난이도 * 2
        STA    <$1A,X                   ; E0C9 a7881a
        INC    <<-$0E,X                 ; E0CC 6c12
        RTS                             ; E0CE 39

* 유형 25, 상태 1: 여는 그림을 돌린 뒤 피격 가능해진다.
target_25_appear
        JSR    enemy_anim_step          ; E0CF bdd2e8
        LDA    <script_event            ; E0D2 96a1
        BEQ    loc_E0DE                 ; E0D4 2708
        LDA    <<-$10,X                 ; E0D6 a610  b6 = 맞을 수 있음
        ORA    #$40                     ; E0D8 8a40
        STA    <<-$10,X                 ; E0DA a710
        INC    <<-$0E,X                 ; E0DC 6c12
loc_E0DE
        RTS                             ; E0DE 39

* 유형 25, 상태 2: 손상을 보여야 하므로 자체 명중 처리.
target_25_fight
        LDA    <<-$10,X                 ; E0DF a610
        BITA   #$20                     ; E0E1 8520  b5 = 이 프레임에 맞음
        BEQ    loc_E13B                 ; E0E3 2756
        BITA   #$04                     ; E0E5 8504  b2 = 이미 폭발 중
        BNE    loc_E0FC                 ; E0E7 2613
        LDB    <$1A,X                   ; E0E9 e6881a
        SUBB   #$01                     ; E0EC c001  탄마다 내구력 1. 수가 0 아래로 가면 죽는다: 내구력 + 1번 명중(유형 15, 26, 2D 도 같음)
        STB    <$1A,X                   ; E0EE e7881a
        BCC    loc_E11D                 ; E0F1 242a  아직 살아 있음
        PSHS   PC,B                     ; E0F3 3484  enemy_damage 가 D0F0 에서 갖는 스택 프레임을 만든다(PC는 거기서 버려진다)
        LDY    #death_normal            ; E0F5 108ef35f  보통 죽음 기록
        JMP    enemy_die                ; E0F9 7ed0f0  소리, 점수, 폭발. 처리기를 호출한 쪽으로 돌아간다
loc_E0FC
        JSR    enemy_anim_step          ; E0FC bdd2e8  폭발 중
        LDA    <script_event            ; E0FF 96a1
        BNE    loc_E104                 ; E101 2601
        RTS                             ; E103 39
loc_E104
        BMI    loc_E109                 ; E104 2b03  b7 = 폭발 끝남
        JMP    map_replace_blocks       ; E106 7ec72d  표식: 그 아래의 배경 타일을 바꾼다
loc_E109
        LDU    #target_25_cycles_list   ; E109 ce79df  색 애니메이션 4개의 목록, 파괴된 표적마다 하나
        LDB    small_targets_dead       ; E10C f63b4f
        LSLB                            ; E10F 58
        LEAU   B,U                      ; E110 33c5
        INC    small_targets_dead       ; E112 7c3b4f  파괴된 표적이 하나 늘었다
        LDB    #$01                     ; E115 c601
        JSR    color_anim_start         ; E117 bdc9ac  색 애니메이션 하나를 시작한다
        JMP    enemy_free               ; E11A 7ecfd5
loc_E11D
        ANDA   #$DF                     ; E11D 84df  다시 판정되지 않으면 다음 프레임에는 맞지 않는다
        ORA    #$40                     ; E11F 8a40  다시 맞을 수 있음
        STA    <<-$10,X                 ; E121 a710
        LDB    #$15                     ; E123 c615  명중 소리
        JSR    sound_request            ; E125 bd89a3
        LDB    <$1A,X                   ; E128 e6881a
        CMPB   #$04                     ; E12B c104  남은 내구력 4 이하:
        BLS    loc_E135                 ; E12D 2306
        LDU    #target_25_hit_anims     ; E12F ce6b81  맞은 뒤의 그림
        JMP    enemy_anim_start         ; E132 7ed28b
loc_E135
        LDU    #target_25_damaged_anims ; E135 ce6b8b  손상된 그림
        JMP    enemy_anim_start         ; E138 7ed28b
loc_E13B
        JMP    enemy_anim_step          ; E13B 7ed2e8

* 유형 15: 스테이지 2의 보스(목록 FF81 의 첫 항목). 관찰: 위쪽 창 뒤에서 미끄러지는 둥근 기계 눈. 유형 25 넷이 끝나기를 기다렸다가 좌우로 오가며 유형 26 을 던진다.
* 내구력 32 + 2 * 난이도. 측정함: 그보다 한 발 더 필요하다($22 -> 35 번째 명중에서 죽음), E0EC 참고.
boss_15_main
        LDU    #boss_15_states          ; E13E cef6eb
        JMP    [B,U]                    ; E141 6ed5

* 종류 15, 상태 0.
boss_15_init
        LDU    #boss_15_init_data       ; E143 cef6f1  크기 $00, $0A, 내구력 32
        JSR    set_sizes_scaled_hp      ; E146 bde0be
        LDD    ,U++                     ; E149 ecc1
        STD    <<-2,X                   ; E14B ed1e  x 속도: 왼쪽으로 1픽셀
        CLRA                            ; E14D 4f
        STA    small_targets_dead       ; E14E b73b4f
        STA    boss_rate                ; E151 b73b50
        LDD    #$00C0                   ; E154 cc00c0  $00C0 = 첫 가속까지 192 프레임
        STD    boss_rate_timer          ; E157 fd3b51
        LDA    #$04                     ; E15A 8604  4프레임 뒤 첫 투척
        STA    <$17,X                   ; E15C a78817
        LDU    #boss_15_anims           ; E15F ce6b95
        JMP    enemy_anim_start         ; E162 7ed28b

* 유형 15, 상태 1: 표적 넷이 모두 파괴될 때까지 숨어 있다.
boss_15_wait
        LDA    small_targets_dead       ; E165 b63b4f
        CMPA   #$04                     ; E168 8104  작은 표적 4개가 파괴되었는가?
        BNE    loc_E183                 ; E16A 2617
        JSR    enemy_anim_step          ; E16C bdd2e8
        LDA    <script_event            ; E16F 96a1  등장 그림의 끝
        BEQ    loc_E183                 ; E171 2710
        LDA    <<-$10,X                 ; E173 a610  이제부터 맞을 수 있다
        ORA    #$40                     ; E175 8a40
        STA    <<-$10,X                 ; E177 a710
        INC    <<-$0E,X                 ; E179 6c12
        LDU    #boss_fight_colors_list  ; E17B ce7a43  색 애니메이션 두 개
        LDB    #$02                     ; E17E c602
        JMP    color_anim_start         ; E180 7ec9ac
loc_E183
        RTS                             ; E183 39

* 유형 15, 상태 2: 자체 명중 처리, 이동과 투척.
boss_15_fight
        LDA    <<-$10,X                 ; E184 a610
        BITA   #$20                     ; E186 8520  이 프레임에 맞음
        BEQ    loc_E1CD                 ; E188 2743
        BITA   #$04                     ; E18A 8504  이미 폭발 중
        BNE    loc_E1A6                 ; E18C 2618
        LDB    <$1A,X                   ; E18E e6881a
        SUBB   #$01                     ; E191 c001  탄마다 내구력 1
        STB    <$1A,X                   ; E193 e7881a
        BCC    loc_E1AF                 ; E196 2417
        LDB    #$80                     ; E198 c680  소리 명령 $80: 음악을 페이드아웃한다(사운드 CPU 810B). 여기서 한 번 요청
        JSR    sound_request            ; E19A bd89a3
        PSHS   PC,B                     ; E19D 3484  enemy_damage 와 같은 스택 프레임
        LDY    #death_boss              ; E19F 108ef383  스테이지 보스의 죽음 기록: boss_dead 를 설정한다
        JMP    enemy_die                ; E1A3 7ed0f0  폭발의 시작
loc_E1A6
        PSHS   PC,B                     ; E1A6 3484  폭발 진행 중, D1B9 가 전투를 끝낸다
        LDY    #death_boss              ; E1A8 108ef383
        JMP    enemy_die_run            ; E1AC 7ed141
loc_E1AF
        ANDA   #$DF                     ; E1AF 84df  다음 명중을 받을 준비
        ORA    #$40                     ; E1B1 8a40
        STA    <<-$10,X                 ; E1B3 a710
        LDB    #$15                     ; E1B5 c615  명중 소리
        JSR    sound_request            ; E1B7 bd89a3
        LDB    <$1A,X                   ; E1BA e6881a
        CMPB   #$06                     ; E1BD c106  내구력 6 이하:
        BLS    loc_E1C7                 ; E1BF 2306
        LDU    #boss_15_hit_anims       ; E1C1 ce6bb8
        JMP    enemy_anim_start         ; E1C4 7ed28b
loc_E1C7
        LDU    #boss_15_damaged_anims   ; E1C7 ce6bda  손상된 그림
        JMP    enemy_anim_start         ; E1CA 7ed28b
loc_E1CD
        BSR    boss_15_move             ; E1CD 8d08
        JSR    target_nearest_player    ; E1CF bdd3ba  가장 가까운 플레이어를 +$1E 에
        BSR    boss_15_throw            ; E1D2 8d58
        JMP    enemy_anim_step          ; E1D4 7ed2e8

* 유형 15: 시간에 따라 boss_rate 와 속도를 올리고, x = $50 과 $90 사이를 움직인다.
boss_15_move
        LDA    player_died              ; E1D7 b63b0c  이 프레임에 플레이어가 죽었는가?
        BEQ    loc_E1E6                 ; E1DA 270a
        LDA    #$0C                     ; E1DC 860c  ... 그러면 boss_rate 는 최대 12
        CMPA   boss_rate                ; E1DE b13b50
        BCC    loc_E1E6                 ; E1E1 2403
        STA    boss_rate                ; E1E3 b73b50
loc_E1E6
        LDY    boss_rate_timer          ; E1E6 10be3b51
        LEAY   <<-1,Y                   ; E1EA 313f  다음 단계까지 한 프레임 줄인다
        BNE    loc_E211                 ; E1EC 2623
        LDA    boss_rate                ; E1EE b63b50
        CMPA   #$0F                     ; E1F1 810f  15 = 최고 비율
        BCC    loc_E1F6                 ; E1F3 2401
        INCA                            ; E1F5 4c
loc_E1F6
        STA    boss_rate                ; E1F6 b73b50
        LDY    #$0140                   ; E1F9 108e0140  $0140 = 다음 단계까지 320 프레임
        CMPA   #$0F                     ; E1FD 810f  최고 비율에서는 속도가 그대로다
        BCC    loc_E211                 ; E1FF 2410
        LDD    #$0020                   ; E201 cc0020  프레임당 $20/256 픽셀 빨라진다
        TST    <<-2,X                   ; E204 6d1e
        BPL    loc_E20D                 ; E206 2a05  움직이는 방향으로
        COMA                            ; E208 43  오른쪽으로 이동 중: 증분의 부호를 바꾼다
        COMB                            ; E209 53
        ADDD   #$0001                   ; E20A c30001
loc_E20D
        ADDD   <<-2,X                   ; E20D e31e
        STD    <<-2,X                   ; E20F ed1e
loc_E211
        STY    boss_rate_timer          ; E211 10bf3b51
        JSR    enemy_move               ; E215 bdd38f
        LDA    <<-$0C,X                 ; E218 a614
        CMPA   #$50                     ; E21A 8150  x < $50 에서 돌아서고 ...
        BCS    loc_E222                 ; E21C 2504
        CMPA   #$90                     ; E21E 8190  ... x >= $90 에서도
        BCS    loc_E22B                 ; E220 2509
loc_E222
        LDD    <<-2,X                   ; E222 ec1e  x 속도를 뒤집는다
        COMA                            ; E224 43
        COMB                            ; E225 53
        ADDD   #$0001                   ; E226 c30001
        STD    <<-2,X                   ; E229 ed1e
loc_E22B
        RTS                             ; E22B 39

* 유형 15: 지연이 끝나면 표적 플레이어에게 유형 26 을 던진다.
boss_15_throw
        DEC    <$17,X                   ; E22C 6a8817
        LDA    <$17,X                   ; E22F a68817
        CMPA   #$08                     ; E232 8108  던지기 8프레임 전:
        BNE    loc_E241                 ; E234 260b
        LDY    <$1E,X                   ; E236 10ae881e
        LDA    <<-$10,Y                 ; E23A a630  표적이 살아 있는가(b6)?
        BITA   #$40                     ; E23C 8540
        BEQ    loc_E26C                 ; E23E 272c  아니오: 지연을 다시 시작한다
        RTS                             ; E240 39
loc_E241
        LDA    <$17,X                   ; E241 a68817
        BEQ    loc_E247                 ; E244 2701  지연이 끝나지 않음
        RTS                             ; E246 39
loc_E247
        LDY    <$1E,X                   ; E247 10ae881e
        LDA    <<-$10,Y                 ; E24B a630
        BITA   #$40                     ; E24D 8540  표적을 다시 검사한다
        BEQ    loc_E26C                 ; E24F 271b
        CLRA                            ; E251 4f  새 물체는 보스 위치에서 시작한다
        LDB    <<-$0C,X                 ; E252 e614
        STD    spawn_x                  ; E254 fd3b02
        LDB    <<-$0A,X                 ; E257 e616
        STD    spawn_y                  ; E259 fd3b04
        LDA    #$26                     ; E25C 8626  종류 $26, 배치 0
        LDB    #$00                     ; E25E c600
        STD    spawn_type               ; E260 fd3b06
        STX    <tmpa8                   ; E263 9fa8
        JSR    enemy_spawn              ; E265 bdce22  검사 없음: 빈 기록이 없으면 아무것도 던지지 않는다
        LEAY   ,X                       ; E268 3184  새 물체의 기록, 쓰지 않음
        LDX    <tmpa8                   ; E26A 9ea8  다시 보스로
loc_E26C
        LDU    #boss_15_throw_times     ; E26C cef6f6  비율에 따른 지연, $C0에서 $0D프레임까지 줄어든다
        JSR    random                   ; E26F bdd423
        LDB    diff_level               ; E272 f63fc0
        LSRB                            ; E275 54  난이도 랭크 / 2 + boss_rate ...
        ADDB   boss_rate                ; E276 fb3b50
        CMPB   #$0F                     ; E279 c10f  ... 최대 15 로 제한
        BCS    loc_E27F                 ; E27B 2502
        LDB    #$0F                     ; E27D c60f
loc_E27F
        ANDA   #$0F                     ; E27F 840f  난수 0-15 를 더한다
        ADDA   B,U                      ; E281 abc5
        STA    <$17,X                   ; E283 a78817
        RTS                             ; E286 39

* 유형 26: 유형 15 가 플레이어에게 던진다. 관찰: 돌면서 고리가 되는 주황색 초승달. 쏘아 맞힐 수 있다(내구력 2 + 2 * 난이도, 한 발 더 필요). kill_all_enemies 를 무시하지만, 보스가 죽은 뒤에는 플레이어가 맞지 않는다(상태 바이트 $81).
thrown_26_main
        LDU    #thrown_26_states        ; E287 cef706
        JMP    [B,U]                    ; E28A 6ed5

* 종류 26, 상태 0.
thrown_26_init
        LDU    #thrown_26_anims         ; E28C ce6bee
        JSR    enemy_anim_start         ; E28F bdd28b
        LDU    #thrown_26_sizes         ; E292 cef70c  크기 $0E, $0C, 내구력 2
        JMP    set_sizes_scaled_hp      ; E295 7ee0be

* 유형 26, 상태 1: 가장 가까운 플레이어 쪽으로 속도 설정, 프레임당 2.25 픽셀.
thrown_26_aim
        JSR    target_nearest_player    ; E298 bdd3ba
        JSR    aim_at_target            ; E29B bdd417  방향 0-15 를 +$18 에
        STA    <saved_a                 ; E29E 97e7
        LDA    #$0B                     ; E2A0 860b  속도 표의 뱅크
        STA    IO_BANKSWITCH            ; E2A2 b77000
        LDA    <saved_a                 ; E2A5 96e7
        LDU    #speeds_2_25px           ; E2A7 ce7e15
        LDB    <$18,X                   ; E2AA e68818
        LSLB                            ; E2AD 58  방향당 4바이트
        LSLB                            ; E2AE 58
        LEAU   B,U                      ; E2AF 33c5
        LDD    ,U                       ; E2B1 ecc4  x 속도
        STD    <<-2,X                   ; E2B3 ed1e
        LDD    <<2,U                    ; E2B5 ec42  y 속도
        STD    ,X                       ; E2B7 ed84
        LDA    <<-$10,X                 ; E2B9 a610
        ORA    #$40                     ; E2BB 8a40  맞을 수 있고 해를 준다
        STA    <<-$10,X                 ; E2BD a710
        INC    <<-$0E,X                 ; E2BF 6c12
        BRA    loc_E2F4                 ; E2C1 2031

* 유형 26, 상태 2: 비행. 그림이 바뀌지 않는 자체 명중 처리.
thrown_26_fly
        LDA    <<-$10,X                 ; E2C3 a610
        BITA   #$20                     ; E2C5 8520  이 프레임에 맞음
        BEQ    loc_E2F4                 ; E2C7 272b
        BITA   #$04                     ; E2C9 8504  이미 폭발 중
        BNE    loc_E2E0                 ; E2CB 2613
        LDB    <$1A,X                   ; E2CD e6881a
        SUBB   #$01                     ; E2D0 c001  탄마다 내구력 1
        STB    <$1A,X                   ; E2D2 e7881a
        BCC    loc_E2E9                 ; E2D5 2412
        PSHS   PC,B                     ; E2D7 3484  enemy_damage 와 같은 스택 프레임
        LDY    #death_normal            ; E2D9 108ef35f  보통 죽음 기록
        JMP    enemy_die                ; E2DD 7ed0f0
loc_E2E0
        PSHS   PC,B                     ; E2E0 3484
        LDY    #death_normal            ; E2E2 108ef35f
        JMP    enemy_die_run            ; E2E6 7ed141  폭발 진행 중
loc_E2E9
        ANDA   #$DF                     ; E2E9 84df  살아남음: 다음 명중을 받을 준비
        ORA    #$40                     ; E2EB 8a40
        STA    <<-$10,X                 ; E2ED a710
        LDB    #$15                     ; E2EF c615  명중 소리
        JSR    sound_request            ; E2F1 bd89a3
loc_E2F4
        JSR    enemy_move               ; E2F4 bdd38f  계속 난다, 화면 밖이면 기록을 비운다
        JSR    enemy_anim_step          ; E2F7 bdd2e8
        JMP    enemy_free_if_outside    ; E2FA 7ecfc9

* 유형 22 와 23: 스테이지 인덱스 2의 끝에서 플레이어를 실어 가는 두 승강기. 유형 22 = 오른쪽(x = $18), 유형 23 = 왼쪽(x = $C8). 관찰: 좌우 기둥에 달린 작은 발판.
* y 속도는 위에 탄 플레이어를 위해 lift_right_speed / lift_left_speed 에 복사된다.
lift_right_main
        LDU    #lift_right_states       ; E2FD cef70f
        JSR    [B,U]                    ; E300 add5
        LDD    ,X                       ; E302 ec84
        STD    lift_right_speed         ; E304 fd3b49  플레이어 코드가 이 속도로 움직인다
        RTS                             ; E307 39

* 유형 23: 왼쪽 승강기.
lift_left_main
        LDU    #lift_left_states        ; E308 cef717
        JSR    [B,U]                    ; E30B add5
        LDD    ,X                       ; E30D ec84
        STD    lift_left_speed          ; E30F fd3b4c  위와 같음, 왼쪽 승강기용
        RTS                             ; E312 39

* 유형 23, 상태 0: 같은 그림, 좌우 반전.
lift_left_init
        LDU    #lift_anims              ; E313 ce6c06
        JSR    enemy_anim_start         ; E316 bdd28b
        LDA    <<3,X                    ; E319 a603
        EORA   #$20                     ; E31B 8820  b5 = 칩의 y 뒤집기 = 모니터에서는 좌우
        STA    <<3,X                    ; E31D a703
        BRA    loc_E330                 ; E31F 200f

* 유형 22, 상태 0. 두 승강기의 변수도 초기화한다.
lift_right_init
        CLR    lift_right_go            ; E321 7f3b48  아무도 올라타지 않음
        CLR    lift_left_go             ; E324 7f3b4b
        CLR    lifts_done               ; E327 7f3b4e
        LDU    #lift_anims              ; E32A ce6c06
        JSR    enemy_anim_start         ; E32D bdd28b
loc_E330
        LDU    #lift_sizes              ; E330 cef71f  크기 $10, $04, 4 (CF90 용 발판 종류)
        LDD    ,U++                     ; E333 ecc1
        STA    <<$0D,X                  ; E335 a70d
        STB    <<$0F,X                  ; E337 e70f
        LDA    ,U+                      ; E339 a6c0
        STA    <$1A,X                   ; E33B a7881a  b3 이 켜져 있으면 내구력 값이 아니다
        CLRA                            ; E33E 4f
        CLRB                            ; E33F 5f
        STD    <<-2,X                   ; E340 ed1e  움직이지 않음
        STD    ,X                       ; E342 ed84
        LDA    <<-$10,X                 ; E344 a610
        ORA    #$08                     ; E346 8a08  b3 = 올라설 수 있음
        STA    <<-$10,X                 ; E348 a710
        INC    <<-$0E,X                 ; E34A 6c12
        RTS                             ; E34C 39

* 유형 23, 상태 1: 플레이어를 기다린다.
lift_left_wait
        LDA    lift_left_go             ; E34D b63b4b
        BRA    loc_E355                 ; E350 2003

* 유형 22, 상태 1: 플레이어를 기다린다.
lift_right_wait
        LDA    lift_right_go            ; E352 b63b48
loc_E355
        BEQ    loc_E36B                 ; E355 2714  0 = 아무도 올라타지 않음(9D03 에서 설정)
        LDD    #$FF00                   ; E357 ccff00  y 속도 -1: 프레임당 1픽셀 위로
        STD    ,X                       ; E35A ed84
        LDA    lift_sound_on            ; E35C b63b59
        BNE    loc_E369                 ; E35F 2608  첫 승강기만 소리를 요청한다
        INC    lift_sound_on            ; E361 7c3b59
        LDB    #$4B                     ; E364 c64b  승강기 소리
        JSR    sound_request            ; E366 bd89a3
loc_E369
        INC    <<-$0E,X                 ; E369 6c12
loc_E36B
        RTS                             ; E36B 39

* 유형 22 와 23, 상태 2: y가 -$28 부터 -$20 사이가 될 때까지 올라간다.
lift_rise
        LDA    <<3,X                    ; E36C a603  비트 8을 포함한 y
        ANDA   #$01                     ; E36E 8401
        LDB    <<-$0A,X                 ; E370 e616
        CMPD   #$01D8                   ; E372 108301d8  $1D8-$1E0 = 모니터 위쪽 가장자리의 위
        BCS    loc_E388                 ; E376 2510
        CMPD   #$01E0                   ; E378 108301e0
        BHI    loc_E388                 ; E37C 220a
        CLR    ,X                       ; E37E 6f84  멈춘다
        CLR    <<1,X                    ; E380 6f01
        INC    lifts_done               ; E382 7c3b4e  도착한 승강기가 하나 늘었다
        INC    <<-$0E,X                 ; E385 6c12
        RTS                             ; E387 39
loc_E388
        JMP    enemy_move               ; E388 7ed38f

* 유형 22 와 23, 상태 3: 스테이지의 끝, 플레이어가 둘이면 두 승강기가 다 도착한 뒤에만.
lift_end_stage
        LDA    <players_active          ; E38B 9615
        ANDA   #$03                     ; E38D 8403
        CMPA   #$03                     ; E38F 8103  두 플레이어가 다 게임 중인가?
        BNE    loc_E39B                 ; E391 2608  아니오: 승강기 하나면 된다
        LDA    lifts_done               ; E393 b63b4e
        CMPA   #$02                     ; E396 8102  두 승강기가 다 올라갔는가?
        BEQ    loc_E39B                 ; E398 2701
        RTS                             ; E39A 39
loc_E39B
        INC    <stage_clear             ; E39B 0cd9  $10D9 값이 0이 아니면 스테이지가 끝났다
        RTS                             ; E39D 39

* 유형 1B, 실행되지 않음: 쓰이지 않는 유형. 어느 적 목록과 생성 스크립트에도 없고 만드는 코드도 없다. 실행된다면 좌우로 흔들리며 내려온다(path_1b), 닿으면 해롭고 내구력 1.
sway_1b_main
        JSR    enemy_damage             ; E39E bdd08b
        LDU    #sway_1b_states          ; E3A1 cef722
        JMP    [B,U]                    ; E3A4 6ed5

* 종류 1B, 상태 0.
sway_1b_init
        LDU    #path_1b                 ; E3A6 cef729
        JSR    motion_script_start      ; E3A9 bdd462  경로: 프레임, x 속도, y 속도
        LDU    #sway_1b_sizes           ; E3AC cef726  크기 $10, $10, 내구력 1
        LDD    ,U++                     ; E3AF ecc1
        STA    <<$0D,X                  ; E3B1 a70d
        STB    <<$0F,X                  ; E3B3 e70f
        LDA    ,U+                      ; E3B5 a6c0
        STA    <$1A,X                   ; E3B7 a7881a
        INC    <<-$0E,X                 ; E3BA 6c12
        LDU    #sway_1b_anims           ; E3BC ce6696
        JMP    enemy_anim_start         ; E3BF 7ed28b

* 유형 1B, 상태 1: y가 $C8 이하인 동안만 맞을 수 있다.
sway_1b_move
        LDA    <<-$10,X                 ; E3C2 a610
        ANDA   #$BF                     ; E3C4 84bf  맞지 않는다, 다만 ...
        STA    <<-$10,X                 ; E3C6 a710
        LDU    #sway_1b_window          ; E3C8 cef74b
        JSR    in_window                ; E3CB bdd58d  ... 범위 안이면 예외
        BCC    loc_E3D6                 ; E3CE 2406
        LDA    <<-$10,X                 ; E3D0 a610
        ORA    #$40                     ; E3D2 8a40
        STA    <<-$10,X                 ; E3D4 a710
loc_E3D6
        JSR    enemy_anim_step          ; E3D6 bdd2e8
        JSR    motion_script_step       ; E3D9 bdd474  경로의 다음 단계
        JSR    enemy_move               ; E3DC bdd38f
        JMP    enemy_free_if_outside    ; E3DF 7ecfc9

* 유형 1A (스테이지 3): 이따금 유형 1F 를 떨어뜨리는 고정 위치. 관찰: 절벽의 구멍.
dropper_1a_main
        LDU    #dropper_1a_states       ; E3E2 cef753
        JMP    [B,U]                    ; E3E5 6ed5

* 종류 1A, 상태 0.
dropper_1a_init
        LDU    #dropper_1a_anims        ; E3E7 ce66a6
        JSR    enemy_anim_start         ; E3EA bdd28b
        JSR    dropper_1a_restart       ; E3ED bde415  첫 지연
        LDU    #dropper_1a_sizes        ; E3F0 cef757  크기 0과 0: 닿지도 맞지도 않는다

* 입력: U -> 접촉 판정 반폭, 피격 판정 반폭, 내구력. 다음 상태로. 출력: U는 3바이트 뒤. 여러 유형이 쓴다.
set_sizes_hp
        LDD    ,U++                     ; E3F3 ecc1
        STA    <<$0D,X                  ; E3F5 a70d  플레이어와의 접촉
        STB    <<$0F,X                  ; E3F7 e70f  플레이어 탄
        LDA    ,U+                      ; E3F9 a6c0
        STA    <$1A,X                   ; E3FB a7881a  내구력(난이도 가산 없음, E0BE 참고)
        INC    <<-$0E,X                 ; E3FE 6c12
        RTS                             ; E400 39

* 유형 1A, 상태 1: y가 0-$D0 인 동안만 동작한다.
dropper_1a_run
        LDU    #dropper_1a_window       ; E401 cef75a
        JSR    in_window                ; E404 bdd58d
        BCC    loc_E40B                 ; E407 2402
        BSR    dropper_1a_step          ; E409 8d03
loc_E40B
        JMP    enemy_free_if_outside    ; E40B 7ecfc9

* 생성 스크립트를 진행한다. 생성한 뒤에는 새 지연으로 다시 시작한다.
dropper_1a_step
        JSR    spawn_script_step        ; E40E bdd48c
        LDA    <script_event            ; E411 96a1  0 = 아무것도 만들지 않았다
        BEQ    loc_E42B                 ; E413 2716

* 스크립트(같은 자리에 유형 1F 하나)를 dropper_delay_table (랭크) + 난수 0-31 의 지연으로 시작한다.
dropper_1a_restart
        LDU    #dropper_1a_script       ; E415 cef762  스크립트: 1프레임, 유형 $1F, 오프셋 없음
        JSR    spawn_script_start       ; E418 bdd480
        LDU    #dropper_delay_table     ; E41B cef767  $E0 에서 $70 프레임까지 줄어든다
        LDB    diff_level               ; E41E f63fc0
        JSR    random                   ; E421 bdd423
        ANDA   #$1F                     ; E424 841f  난수 0-31
        ADDA   B,U                      ; E426 abc5
        STA    <$1D,X                   ; E428 a7881d  스크립트의 지연을 대신한다
loc_E42B
        RTS                             ; E42B 39

* 유형 1F (스테이지 3), 유형 1A 가 떨어뜨린다. 관찰: 바위. 128 프레임 동안 구멍에 걸려 있다가 떨어지며 턱에서 턱으로 튄다. 내구력 8.
bouncer_1f_main
        JSR    enemy_damage             ; E42C bdd08b
        LDU    #bouncer_1f_states       ; E42F cef777
        JMP    [B,U]                    ; E432 6ed5

* 종류 1F, 상태 0.
bouncer_1f_init
        LDU    #bouncer_1f_hang_anims   ; E434 ce66ac
        JSR    enemy_anim_start         ; E437 bdd28b
        LDA    #$80                     ; E43A 8680  떨어질 때까지 128 프레임
        STA    <$15,X                   ; E43C a78815
        LDU    #bouncer_1f_init_data    ; E43F cef77f  크기 $0E, $0E, 내구력 8
        JSR    set_sizes_hp             ; E442 bde3f3
        LDD    ,U++                     ; E445 ecc1
        STD    <<-2,X                   ; E447 ed1e  x 속도 $20/256: 천천히 왼쪽으로
        CLR    ,X                       ; E449 6f84  y 속도 0
        CLR    <<1,X                    ; E44B 6f01
        LDD    ,U++                     ; E44D ecc1
        STD    <$12,X                   ; E44F ed8812  y 가속도 $10/256
        RTS                             ; E452 39

* 유형 1F, 상태 1: 기다린 뒤 해로워지고 떨어진다.
bouncer_1f_hang
        JSR    enemy_anim_step          ; E453 bdd2e8
        DEC    <$15,X                   ; E456 6a8815
        BNE    loc_E469                 ; E459 260e  아직 걸려 있음
        INC    <<-$0E,X                 ; E45B 6c12
        LDA    <<-$10,X                 ; E45D a610
        ORA    #$40                     ; E45F 8a40  맞을 수 있고 해를 준다
        STA    <<-$10,X                 ; E461 a710
        LDU    #bouncer_1f_roll_anims   ; E463 ce66b8  구르는 그림
        JSR    enemy_anim_start         ; E466 bdd28b
loc_E469
        JMP    enemy_free_if_outside    ; E469 7ecfc9

* 유형 1F, 상태 2: 낙하. 공기가 아닌 것(물 포함)에 닿으면 y 속도를 뒤집어 4분의 1로 한다.
bouncer_1f_fall
        LDA    <<-$0C,X                 ; E46C a614
        LDB    <<-$0A,X                 ; E46E e616
        ADDA   #$10                     ; E470 8b10  물체 가운데의 아래쪽 점
        ADDB   #$20                     ; E472 cb20
        JSR    map_type_at              ; E474 bdc5a5  그곳의 배경 코드, 0 = 공기
        BEQ    loc_E48D                 ; E477 2714
        INC    <<-$0E,X                 ; E479 6c12
        LDA    #$20                     ; E47B 8620  32 프레임 동안 지면 검사 없음, 그래서 이 턱을 뚫고 떨어진다
        STA    <$15,X                   ; E47D a78815
        LDD    ,X                       ; E480 ec84
        ASRA                            ; E482 47  속도 / 4 ...
        RORB                            ; E483 56
        ASRA                            ; E484 47
        RORB                            ; E485 56
        COMA                            ; E486 43  ... 위쪽으로
        COMB                            ; E487 53
        ADDD   #$0001                   ; E488 c30001
        STD    ,X                       ; E48B ed84
loc_E48D
        JSR    enemy_accel_y_move       ; E48D bdd388  중력과 이동
        JSR    enemy_anim_step          ; E490 bdd2e8
        JMP    enemy_free_if_outside    ; E493 7ecfc9

* 유형 1F, 상태 3: 상태 2와 같고 지면 검사가 없다.
bouncer_1f_rise
        DEC    <$15,X                   ; E496 6a8815
        BNE    loc_E48D                 ; E499 26f2
        DEC    <<-$0E,X                 ; E49B 6a12  상태 2 로 복귀
        BRA    loc_E48D                 ; E49D 20ee
