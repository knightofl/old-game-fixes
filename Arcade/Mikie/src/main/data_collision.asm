* data_collision.asm - $DC0C 부터

* ---- butt_dir_tbl: 박치기 방향별 판정 루틴 (0 오른쪽, 1 아래, 2 왼쪽, 3 위). headbutt_enemies가 쓴다
butt_dir_tbl
        FDB    butt_right               ; DC0C          오른쪽
        FDB    butt_down                ; DC0E          아래
        FDB    butt_left                ; DC10          왼쪽
        FDB    butt_up                  ; DC12          위

* ---- butt_targets: 방 0-5에서 박치기 대상이 되는 상대(객체 + $10). 방 0-3은 앞의 두 개만 쓴다
* 차례로 obj13, obj1, obj9, obj10이다.
butt_targets
        FDB    obj13_ix                 ; DC14
        FDB    obj1_ix                  ; DC16
        FDB    obj9_ix                  ; DC18
        FDB    obj10_ix                 ; DC1A

* ---- butt_targets6: 방 6에서 박치기 대상이 되는 상대. 차례로 obj1, obj2, obj3
butt_targets6
        FDB    obj1_ix                  ; DC1C
        FDB    obj2_ix                  ; DC1E
        FDB    obj3_ix                  ; DC20

* ---- secret_tbl: 방 0-6의 숨은 보너스 검사 루틴. headbutt_secret이 쓴다
secret_tbl
        FDB    secret_room0             ; DC22          방 0
        FDB    secret_room1             ; DC24          방 1 (없음)
        FDB    secret_room2             ; DC26          방 2
        FDB    secret_room3             ; DC28          방 3 (없음)
        FDB    secret_room4             ; DC2A          방 4
        FDB    secret_room5             ; DC2C          방 5
        FDB    secret_room6             ; DC2E          방 6 (없음)

* ---- secret_room4_x: 방 4의 숨은 보너스 자리 X좌표. loops_done의 아래 2비트로 고른다
secret_room4_x
        FCB    $58,$78,$88,$98          ; DC30

* ---- popup_tiles: 점수 종류별 글자 타일. award_points가 쓴다
* 차례로 200, 400, 600, 800, 1000, 1200, 1500, 5000, 2000, 3000, 100점이다(작업 4의 점수표와 맞춰 본 순서).
popup_tiles
        FCB    $A4,$A5,$A6,$A7,$AC,$AE,$AF,$AD,$41,$42,$43 ; DC34

* ---- mark_pos_tbl: 보너스 표시가 돌아다닐 자리표. 앞 7개는 첫 회의 방 0-6, 뒤 7개는 그 뒤 회차의 방 0-6
* 각 자리표는 (X, Y) 8쌍이고 X가 0인 칸은 건너뛴다.
mark_pos_tbl
        FDB    heart_pos_0a             ; DC3F          첫 회
        FDB    heart_pos_4a             ; DC41
        FDB    heart_pos_2a             ; DC43
        FDB    heart_pos_4a             ; DC45
        FDB    heart_pos_4a             ; DC47
        FDB    heart_pos_5a             ; DC49
        FDB    heart_pos_6a             ; DC4B
        FDB    heart_pos_0b             ; DC4D          두 번째 회부터
        FDB    heart_pos_4b             ; DC4F
        FDB    heart_pos_2b             ; DC51
        FDB    heart_pos_4b             ; DC53
        FDB    heart_pos_4b             ; DC55
        FDB    heart_pos_5b             ; DC57
        FDB    heart_pos_6b             ; DC59

* ---- blink_items: 색을 깜박일 물건의 속성(+9) 주소. 방 4는 다섯 개 모두, 방 5는 첫 번째만 쓴다
* 차례로 obj7, obj5, obj6, obj8, obj14이고 $28 뒤의 두 번째 스프라이트도 함께 바꾼다.
blink_items
        FDB    obj7_attr                ; DC5B
        FDB    obj5_attr                ; DC5D
        FDB    obj6_attr                ; DC5F
        FDB    obj8_attr                ; DC61
        FDB    obj14_attr               ; DC63

* ---- scene_tbl: scene_dispatch의 단계별 루틴
scene_tbl
        FDB    scene_hide               ; DC65          0 숨기기
        FDB    scene_appear             ; DC67          1 나타나기
        FDB    scene_wait               ; DC69          2 제자리
        FDB    scene_walk_left          ; DC6B          3 왼쪽으로
        FDB    scene_walk_right         ; DC6D          4 오른쪽으로
        FDB    scene_walk_left          ; DC6F          5 왼쪽으로
        FDB    scene_end                ; DC71          6 끝

* ---- char_anim_tbl: 캐릭터 종류(+$27의 상위 3비트)별 애니메이션 표. stun($CAAE)이 쓴다
* 뒤의 네 개(butt_wall_anims)는 표가 아니라 프레임 열이다. $C7B2가 이 표 전체를 번호 8-11로 쓴다.
char_anim_tbl
        FDB    anim_player              ; DC73
        FDB    anim_teacher             ; DC75
        FDB    anim_actor2              ; DC77
        FDB    anim_actor3              ; DC79
        FDB    anim_actor4              ; DC7B
        FDB    anim_actor5              ; DC7D
        FDB    anim_actor4              ; DC7F
        FDB    anim_actor4              ; DC81

* ---- butt_wall_anims: char_anim_tbl을 애니메이션 표로 볼 때의 번호 8-11
* 8, 9는 obj1, 10, 11은 obj13이 밀려나 벽에 닿았을 때의 동작이다. 짝수가 오른쪽, 홀수가 왼쪽 끝.
butt_wall_anims
        FDB    anim_df67                ; DC83
        FDB    anim_df71                ; DC85
        FDB    anim_df7b                ; DC87
        FDB    anim_df85                ; DC89

* ---- npc_anims: 여러 인물과 물건의 애니메이션 16개
* 확인된 사용: 번호 4를 $BE1B가 obj13에 쓴다. 번호 5의 프레임은 scene_appear가 obj11에 직접 쓴다.
* 번호 9, 10, 11은 주인공의 걷는 프레임($DD95, $DDB9, $DDA7)이다. 나머지는 읽는 곳을 찾지 못했다.
npc_anims
        FDB    npc_frames0              ; DC8B
        FDB    npc_frames1              ; DC8D
        FDB    npc_frames2              ; DC8F
        FDB    npc_frames3              ; DC91
        FDB    npc_frames4              ; DC93
        FDB    obj11_scene_frames       ; DC95
        FDB    npc_frames6              ; DC97
        FDB    npc_frames7              ; DC99
        FDB    npc_frames8              ; DC9B
        FDB    anim_player_right        ; DC9D
        FDB    anim_player_left         ; DC9F
        FDB    anim_player_down         ; DCA1
        FDB    npc_frames12             ; DCA3
        FDB    npc_frames13             ; DCA5
        FDB    npc_frames14             ; DCA7
        FDB    npc_frames15             ; DCA9

* ---- knocked_anims: 주인공이 넘어진 상태(상태 6)의 동작 3개. 0 = 왼쪽으로, 1 = 오른쪽으로 넘어짐, 2 = 20프레임 뒤의 좌우로 번갈아 뒤집히는 그림
knocked_anims
        FDB    knocked_frames0          ; DCAB
        FDB    knocked_frames1          ; DCAD
        FDB    knocked_frames2          ; DCAF

* ---- npc_anims와 knocked_anims의 프레임. 이름 끝의 숫자는 표 번호이고 그림이 무엇인지는 확인하지 않았다
npc_frames0
        FCB    $89,$10,$81,$06          ; DCB1          타일 89/81, 속성 10, 6프레임
        FCB    $8A,$10,$82,$06          ; DCB5          타일 8A/82, 속성 10, 6프레임
        FCB    $89,$10,$81,$06          ; DCB9          타일 89/81, 속성 10, 6프레임
        FCB    $88,$10,$80,$86          ; DCBD          타일 88/80, 속성 10, 6프레임
        FDB    npc_frames0              ; DCC1            다음 프레임
npc_frames2
        FCB    $89,$30,$81,$06          ; DCC3          타일 89/81, 속성 30, 6프레임
        FCB    $8A,$30,$82,$06          ; DCC7          타일 8A/82, 속성 30, 6프레임
        FCB    $89,$30,$81,$06          ; DCCB          타일 89/81, 속성 30, 6프레임
        FCB    $88,$30,$80,$86          ; DCCF          타일 88/80, 속성 30, 6프레임
        FDB    npc_frames2              ; DCD3            다음 프레임
npc_frames3
        FCB    $98,$30,$90,$06          ; DCD5          타일 98/90, 속성 30, 6프레임
        FCB    $99,$30,$91,$06          ; DCD9          타일 99/91, 속성 30, 6프레임
        FCB    $98,$30,$90,$06          ; DCDD          타일 98/90, 속성 30, 6프레임
        FCB    $9A,$30,$92,$86          ; DCE1          타일 9A/92, 속성 30, 6프레임
        FDB    npc_frames3              ; DCE5            다음 프레임
npc_frames1
        FCB    $8B,$30,$83,$06          ; DCE7          타일 8B/83, 속성 30, 6프레임
        FCB    $8C,$30,$84,$06          ; DCEB          타일 8C/84, 속성 30, 6프레임
        FCB    $8B,$30,$83,$06          ; DCEF          타일 8B/83, 속성 30, 6프레임
        FCB    $8D,$30,$85,$86          ; DCF3          타일 8D/85, 속성 30, 6프레임
        FDB    npc_frames1              ; DCF7            다음 프레임
npc_frames4
        FCB    $C8,$30,$C0,$0A          ; DCF9          타일 C8/C0, 속성 30, 10프레임
        FCB    $C9,$30,$C1,$0A          ; DCFD          타일 C9/C1, 속성 30, 10프레임
        FCB    $CA,$30,$C2,$0A          ; DD01          타일 CA/C2, 속성 30, 10프레임
        FCB    $CB,$30,$C3,$8A          ; DD05          타일 CB/C3, 속성 30, 10프레임
        FDB    npc_frames4              ; DD09            다음 프레임

* ---- obj11_scene_frames: 장면에서 obj11이 쓰는 프레임 (npc_anims 5번)
obj11_scene_frames
        FCB    $9B,$30,$93,$06          ; DD0B          타일 9B/93, 속성 30, 6프레임
        FCB    $9C,$30,$94,$86          ; DD0F          타일 9C/94, 속성 30, 6프레임
        FDB    obj11_scene_frames       ; DD13            다음 프레임
npc_frames12
        FCB    $4C,$30,$44,$05          ; DD15          타일 4C/44, 속성 30, 5프레임
        FCB    $4D,$30,$45,$85          ; DD19          타일 4D/45, 속성 30, 5프레임
        FDB    npc_frames12             ; DD1D            다음 프레임
knocked_frames0
        FCB    $2A,$10,$22,$8C          ; DD1F          타일 2A/22, 속성 10, 12프레임
        FDB    knocked_frames0          ; DD23            다음 프레임
knocked_frames1
        FCB    $2A,$30,$22,$8C          ; DD25          타일 2A/22, 속성 30, 12프레임
        FDB    knocked_frames1          ; DD29            다음 프레임
knocked_frames2
        FCB    $3C,$10,$34,$03          ; DD2B          타일 3C/34, 속성 10, 3프레임
        FCB    $3C,$30,$34,$83          ; DD2F          타일 3C/34, 속성 30, 3프레임
        FDB    knocked_frames2          ; DD33            다음 프레임
npc_frames8
        FCB    $97,$30,$43,$06          ; DD35          타일 97/43, 속성 30, 6프레임
        FCB    $97,$10,$43,$86          ; DD39          타일 97/43, 속성 10, 6프레임
        FDB    npc_frames8              ; DD3D            다음 프레임
npc_frames7
        FCB    $BD,$30,$B5,$06          ; DD3F          타일 BD/B5, 속성 30, 6프레임
        FCB    $BD,$10,$B5,$86          ; DD43          타일 BD/B5, 속성 10, 6프레임
        FDB    npc_frames7              ; DD47            다음 프레임
npc_frames6
        FCB    $BC,$30,$B4,$06          ; DD49          타일 BC/B4, 속성 30, 6프레임
        FCB    $BC,$10,$B4,$86          ; DD4D          타일 BC/B4, 속성 10, 6프레임
        FDB    npc_frames6              ; DD51            다음 프레임
npc_frames15
        FCB    $4B,$30,$43,$06          ; DD53          타일 4B/43, 속성 30, 6프레임
        FCB    $4B,$10,$43,$86          ; DD57          타일 4B/43, 속성 10, 6프레임
        FDB    npc_frames15             ; DD5B            다음 프레임
npc_frames14
        FCB    $4A,$30,$42,$06          ; DD5D          타일 4A/42, 속성 30, 6프레임
        FCB    $4A,$10,$42,$86          ; DD61          타일 4A/42, 속성 10, 6프레임
        FDB    npc_frames14             ; DD65            다음 프레임
npc_frames13
        FCB    $49,$30,$41,$06          ; DD67          타일 49/41, 속성 30, 6프레임
        FCB    $49,$10,$41,$86          ; DD6B          타일 49/41, 속성 10, 6프레임
        FDB    npc_frames13             ; DD6F            다음 프레임
