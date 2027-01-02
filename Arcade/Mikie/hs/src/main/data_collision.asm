* data_collision.asm - $DA7A 부터

* ---- shout_hit_dir_tbl: 고함 방향별 판정 루틴 (0 오른쪽, 1 아래, 2 왼쪽, 3 위). shout_enemies가 쓴다
shout_hit_dir_tbl
        FDB    shout_hit_right          ; DA7A          오른쪽
        FDB    shout_hit_down           ; DA7C          아래
        FDB    shout_hit_left           ; DA7E          왼쪽
        FDB    shout_hit_up             ; DA80          위

* ---- shout_hit_targets: 방 0-5에서 고함 대상이 되는 상대(객체 + $10). 방 0, 1, 3은 첫 칸만 쓴다. 차례로 obj13, obj9, obj10. mikie와 달리 obj1이 없다
shout_hit_targets
        FDB    obj13_ix                 ; DA82
        FDB    obj9_ix                  ; DA84
        FDB    obj10_ix                 ; DA86

* ---- shout_hit_targets6: 방 6에서 고함 대상이 되는 상대. 차례로 obj1, obj2, obj3
shout_hit_targets6
        FDB    obj1_ix                  ; DA88
        FDB    obj2_ix                  ; DA8A
        FDB    obj3_ix                  ; DA8C

* ---- secret_tbl: 방 0-6의 숨은 보너스 검사 루틴. shout_secret이 쓴다
secret_tbl
        FDB    secret_room0             ; DA8E          방 0
        FDB    secret_room2             ; DA90          방 1 (위에서 걸러져 쓰이지 않음)
        FDB    secret_room2             ; DA92          방 2
        FDB    secret_room4             ; DA94          방 3 (위에서 걸러져 쓰이지 않음)
        FDB    secret_room4             ; DA96          방 4
        FDB    secret_room5             ; DA98          방 5
        FDB    secret_room6             ; DA9A          방 6 (없음)

* ---- secret_room4_x: 방 4의 숨은 보너스 자리 X좌표. loops_done의 아래 2비트로 고른다
secret_room4_x
        FCB    $58,$78,$88,$98          ; DA9C

* ---- popup_tiles: 점수 종류별 글자 타일. award_points가 쓴다
* 차례로 200, 400, 600, 800, 1000, 1200, 1500, 5000, 2000, 3000, 100점이다(작업 4의 점수표와 맞춰 본 순서).
popup_tiles
        FCB    $A4,$A5,$A6,$A7,$AC,$AE,$AF,$AD,$41,$42,$43 ; DAA0

* ---- mark_pos_tbl: 보너스 표시가 돌아다닐 자리표. 앞 7개는 첫 회의 방 0-6, 뒤 7개는 그 뒤 회차의 방 0-6
* 각 자리표는 (X, Y) 8쌍이고 X가 0인 칸은 건너뛴다.
mark_pos_tbl
        FDB    heart_pos_0a             ; DAAB          첫 회
        FDB    heart_pos_4a             ; DAAD
        FDB    heart_pos_2a             ; DAAF
        FDB    heart_pos_4a             ; DAB1
        FDB    heart_pos_4a             ; DAB3
        FDB    heart_pos_5a             ; DAB5
        FDB    heart_pos_6a             ; DAB7
        FDB    heart_pos_0b             ; DAB9          두 번째 회부터
        FDB    heart_pos_4b             ; DABB
        FDB    heart_pos_2b             ; DABD
        FDB    heart_pos_4b             ; DABF
        FDB    heart_pos_4b             ; DAC1
        FDB    heart_pos_5b             ; DAC3
        FDB    heart_pos_6b             ; DAC5

* ---- blink_items: 색을 깜박일 물건의 속성(+9) 주소. 방 4는 다섯 개 모두, 방 5는 첫 번째만 쓴다
* 차례로 obj7, obj5, obj6, obj8, obj14이고 $28 뒤의 두 번째 스프라이트도 함께 바꾼다.
blink_items
        FDB    obj7_attr                ; DAC7
        FDB    obj5_attr                ; DAC9
        FDB    obj6_attr                ; DACB
        FDB    obj8_attr                ; DACD
        FDB    obj14_attr               ; DACF

* ---- scene_tbl: scene_dispatch의 단계별 루틴
scene_tbl
        FDB    scene_hide               ; DAD1          0 숨기기
        FDB    scene_appear             ; DAD3          1 나타나기
        FDB    scene_wait               ; DAD5          2 제자리
        FDB    scene_walk_left          ; DAD7          3 왼쪽으로
        FDB    scene_walk_right         ; DAD9          4 오른쪽으로
        FDB    scene_walk_left          ; DADB          5 왼쪽으로
        FDB    scene_end                ; DADD          6 끝

* ---- char_anim_tbl: 캐릭터 종류(+$27의 상위 3비트)별 애니메이션 표. stun($C95C)이 쓴다
* 뒤의 네 개(shout_wall_anims)는 표가 아니라 프레임 열이다. $C68A가 이 표 전체를 번호 8-11로 쓴다.
char_anim_tbl
        FDB    anim_player              ; DADF
        FDB    anim_teacher             ; DAE1
        FDB    anim_actor2              ; DAE3
        FDB    anim_actor3              ; DAE5
        FDB    anim_actor4              ; DAE7
        FDB    anim_actor5              ; DAE9
        FDB    anim_actor4              ; DAEB
        FDB    anim_actor4              ; DAED

* ---- shout_wall_anims: char_anim_tbl을 애니메이션 표로 볼 때의 번호 8-11
* 8, 9는 obj1, 10, 11은 obj13이 밀려나 벽에 닿았을 때의 동작이다. 짝수가 오른쪽, 홀수가 왼쪽 끝.
shout_wall_anims
        FDB    anim_ddc7                ; DAEF
        FDB    anim_ddd1                ; DAF1
        FDB    anim_dddb                ; DAF3
        FDB    anim_dde5                ; DAF5

* ---- npc_anims: 여러 인물과 물건의 애니메이션 16개
* 확인된 사용: 번호 4를 $BDF0가 obj13에 쓴다. 번호 5의 프레임은 scene_appear가 obj11에 직접 쓴다.
* 번호 9, 10, 11은 주인공의 걷는 프레임($DC01, $DC25, $DC13)이다. 나머지는 읽는 곳을 찾지 못했다.
npc_anims
        FDB    npc_frames0              ; DAF7
        FDB    npc_frames1              ; DAF9
        FDB    npc_frames2              ; DAFB
        FDB    npc_frames3              ; DAFD
        FDB    npc_frames4              ; DAFF
        FDB    obj11_scene_frames       ; DB01
        FDB    npc_frames6              ; DB03
        FDB    npc_frames7              ; DB05
        FDB    npc_frames8              ; DB07
        FDB    anim_player_right        ; DB09
        FDB    anim_player_left         ; DB0B
        FDB    anim_player_down         ; DB0D
        FDB    npc_frames12             ; DB0F
        FDB    npc_frames13             ; DB11
        FDB    npc_frames14             ; DB13
        FDB    npc_frames15             ; DB15

* ---- knocked_anims: 주인공이 넘어진 상태(상태 6)의 동작 3개. 0 = 왼쪽으로, 1 = 오른쪽으로 넘어짐, 2 = 20프레임 뒤의 좌우로 번갈아 뒤집히는 그림
knocked_anims
        FDB    knocked_frames0          ; DB17
        FDB    knocked_frames1          ; DB19
        FDB    knocked_frames2          ; DB1B

* ---- npc_anims와 knocked_anims의 프레임. 이름 끝의 숫자는 표 번호이고 그림이 무엇인지는 확인하지 않았다
npc_frames0
        FCB    $89,$10,$81,$06          ; DB1D          타일 89/81, 속성 10, 6프레임
        FCB    $8A,$10,$82,$06          ; DB21          타일 8A/82, 속성 10, 6프레임
        FCB    $89,$10,$81,$06          ; DB25          타일 89/81, 속성 10, 6프레임
        FCB    $88,$10,$80,$86          ; DB29          타일 88/80, 속성 10, 6프레임
        FDB    npc_frames0              ; DB2D            다음 프레임
npc_frames2
        FCB    $89,$30,$81,$06          ; DB2F          타일 89/81, 속성 30, 6프레임
        FCB    $8A,$30,$82,$06          ; DB33          타일 8A/82, 속성 30, 6프레임
        FCB    $89,$30,$81,$06          ; DB37          타일 89/81, 속성 30, 6프레임
        FCB    $88,$30,$80,$86          ; DB3B          타일 88/80, 속성 30, 6프레임
        FDB    npc_frames2              ; DB3F            다음 프레임
npc_frames3
        FCB    $98,$30,$90,$06          ; DB41          타일 98/90, 속성 30, 6프레임
        FCB    $99,$30,$91,$06          ; DB45          타일 99/91, 속성 30, 6프레임
        FCB    $98,$30,$90,$06          ; DB49          타일 98/90, 속성 30, 6프레임
        FCB    $9A,$30,$92,$86          ; DB4D          타일 9A/92, 속성 30, 6프레임
        FDB    npc_frames3              ; DB51            다음 프레임
npc_frames1
        FCB    $8B,$30,$83,$06          ; DB53          타일 8B/83, 속성 30, 6프레임
        FCB    $8C,$30,$84,$06          ; DB57          타일 8C/84, 속성 30, 6프레임
        FCB    $8B,$30,$83,$06          ; DB5B          타일 8B/83, 속성 30, 6프레임
        FCB    $8D,$30,$85,$86          ; DB5F          타일 8D/85, 속성 30, 6프레임
        FDB    npc_frames1              ; DB63            다음 프레임
npc_frames4
        FCB    $C8,$30,$C0,$0A          ; DB65          타일 C8/C0, 속성 30, 10프레임
        FCB    $C9,$30,$C1,$0A          ; DB69          타일 C9/C1, 속성 30, 10프레임
        FCB    $CA,$30,$C2,$0A          ; DB6D          타일 CA/C2, 속성 30, 10프레임
        FCB    $CB,$30,$C3,$8A          ; DB71          타일 CB/C3, 속성 30, 10프레임
        FDB    npc_frames4              ; DB75            다음 프레임

* ---- obj11_scene_frames: 장면에서 obj11이 쓰는 프레임 (npc_anims 5번)
obj11_scene_frames
        FCB    $9B,$30,$93,$06          ; DB77          타일 9B/93, 속성 30, 6프레임
        FCB    $9C,$30,$94,$86          ; DB7B          타일 9C/94, 속성 30, 6프레임
        FDB    obj11_scene_frames       ; DB7F            다음 프레임
npc_frames12
        FCB    $4C,$30,$44,$05          ; DB81          타일 4C/44, 속성 30, 5프레임
        FCB    $4D,$30,$45,$85          ; DB85          타일 4D/45, 속성 30, 5프레임
        FDB    npc_frames12             ; DB89            다음 프레임
knocked_frames0
        FCB    $2A,$10,$22,$8C          ; DB8B          타일 2A/22, 속성 10, 12프레임
        FDB    knocked_frames0          ; DB8F            다음 프레임
knocked_frames1
        FCB    $2A,$30,$22,$8C          ; DB91          타일 2A/22, 속성 30, 12프레임
        FDB    knocked_frames1          ; DB95            다음 프레임
knocked_frames2
        FCB    $3C,$10,$34,$03          ; DB97          타일 3C/34, 속성 10, 3프레임
        FCB    $3C,$30,$34,$83          ; DB9B          타일 3C/34, 속성 30, 3프레임
        FDB    knocked_frames2          ; DB9F            다음 프레임
npc_frames8
        FCB    $97,$30,$43,$06          ; DBA1          타일 97/43, 속성 30, 6프레임
        FCB    $97,$10,$43,$86          ; DBA5          타일 97/43, 속성 10, 6프레임
        FDB    npc_frames8              ; DBA9            다음 프레임
npc_frames7
        FCB    $BD,$30,$B5,$06          ; DBAB          타일 BD/B5, 속성 30, 6프레임
        FCB    $BD,$10,$B5,$86          ; DBAF          타일 BD/B5, 속성 10, 6프레임
        FDB    npc_frames7              ; DBB3            다음 프레임
npc_frames6
        FCB    $BC,$30,$B4,$06          ; DBB5          타일 BC/B4, 속성 30, 6프레임
        FCB    $BC,$10,$B4,$86          ; DBB9          타일 BC/B4, 속성 10, 6프레임
        FDB    npc_frames6              ; DBBD            다음 프레임
npc_frames15
        FCB    $4B,$30,$43,$06          ; DBBF          타일 4B/43, 속성 30, 6프레임
        FCB    $4B,$10,$43,$86          ; DBC3          타일 4B/43, 속성 10, 6프레임
        FDB    npc_frames15             ; DBC7            다음 프레임
npc_frames14
        FCB    $4A,$30,$42,$06          ; DBC9          타일 4A/42, 속성 30, 6프레임
        FCB    $4A,$10,$42,$86          ; DBCD          타일 4A/42, 속성 10, 6프레임
        FDB    npc_frames14             ; DBD1            다음 프레임
npc_frames13
        FCB    $49,$30,$41,$06          ; DBD3          타일 49/41, 속성 30, 6프레임
        FCB    $49,$10,$41,$86          ; DBD7          타일 49/41, 속성 10, 6프레임
        FDB    npc_frames13             ; DBDB            다음 프레임
