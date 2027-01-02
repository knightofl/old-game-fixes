; 아케이드 ROM의 자료(원본: src/main/data_collision.asm). 내용도 주소도 아케이드 그대로다. 워드는 상위 바이트가 먼저(.dbyt). -> 이름 = 가리키는 표나 루틴

        .segment "ARC_LOW"

; data_collision.asm - $DC0C 부터

; ---- butt_dir_tbl: 박치기 방향별 판정 루틴 (0 오른쪽, 1 아래, 2 왼쪽, 3 위). headbutt_enemies가 쓴다
butt_dir_tbl:
        .dbyt $9209                      ; DC0C  -> butt_right  오른쪽
        .dbyt $9229                      ; DC0E  -> butt_down  아래
        .dbyt $9249                      ; DC10  -> butt_left  왼쪽
        .dbyt $9269                      ; DC12  -> butt_up  위

; ---- butt_targets: 방 0-5에서 박치기 대상이 되는 상대(객체 + $10). 방 0-3은 앞의 두 개만 쓴다
; 차례로 obj13, obj1, obj9, obj10이다.
butt_targets:
        .dbyt $2EE8                      ; DC14  -> obj13_ix
        .dbyt $2C48                      ; DC16  -> obj1_ix
        .dbyt $2E08                      ; DC18  -> obj9_ix
        .dbyt $2E40                      ; DC1A  -> obj10_ix

; ---- butt_targets6: 방 6에서 박치기 대상이 되는 상대. 차례로 obj1, obj2, obj3
butt_targets6:
        .dbyt $2C48                      ; DC1C  -> obj1_ix
        .dbyt $2C80                      ; DC1E  -> obj2_ix
        .dbyt $2CB8                      ; DC20  -> obj3_ix

; ---- secret_tbl: 방 0-6의 숨은 보너스 검사 루틴. headbutt_secret이 쓴다
secret_tbl:
        .dbyt $9444                      ; DC22  -> secret_room0  방 0
        .dbyt $94A5                      ; DC24  -> secret_room1  방 1 (없음)
        .dbyt $94A6                      ; DC26  -> secret_room2  방 2
        .dbyt $94F6                      ; DC28  -> secret_room3  방 3 (없음)
        .dbyt $94F7                      ; DC2A  -> secret_room4  방 4
        .dbyt $954C                      ; DC2C  -> secret_room5  방 5
        .dbyt $957B                      ; DC2E  -> secret_room6  방 6 (없음)

; ---- secret_room4_x: 방 4의 숨은 보너스 자리 X좌표. loops_done의 아래 2비트로 고른다
secret_room4_x:
        .byte $58,$78,$88,$98            ; DC30

; ---- popup_tiles: 점수 종류별 글자 타일. award_points가 쓴다
; 차례로 200, 400, 600, 800, 1000, 1200, 1500, 5000, 2000, 3000, 100점이다(작업 4의 점수표와 맞춰 본 순서).
popup_tiles:
        .byte $A4,$A5,$A6,$A7,$AC,$AE,$AF,$AD,$41,$42,$43 ; DC34

; ---- mark_pos_tbl: 보너스 표시가 돌아다닐 자리표. 앞 7개는 첫 회의 방 0-6, 뒤 7개는 그 뒤 회차의 방 0-6
; 각 자리표는 (X, Y) 8쌍이고 X가 0인 칸은 건너뛴다.
mark_pos_tbl:
        .dbyt $E270                      ; DC3F  -> heart_pos_0a  첫 회
        .dbyt $E290                      ; DC41  -> heart_pos_4a
        .dbyt $E280                      ; DC43  -> heart_pos_2a
        .dbyt $E290                      ; DC45  -> heart_pos_4a
        .dbyt $E290                      ; DC47  -> heart_pos_4a
        .dbyt $E2A0                      ; DC49  -> heart_pos_5a
        .dbyt $E2B0                      ; DC4B  -> heart_pos_6a
        .dbyt $E2C0                      ; DC4D  -> heart_pos_0b  두 번째 회부터
        .dbyt $E2E0                      ; DC4F  -> heart_pos_4b
        .dbyt $E2D0                      ; DC51  -> heart_pos_2b
        .dbyt $E2E0                      ; DC53  -> heart_pos_4b
        .dbyt $E2E0                      ; DC55  -> heart_pos_4b
        .dbyt $E2F0                      ; DC57  -> heart_pos_5b
        .dbyt $E300                      ; DC59  -> heart_pos_6b

; ---- blink_items: 색을 깜박일 물건의 속성(+9) 주소. 방 4는 다섯 개 모두, 방 5는 첫 번째만 쓴다
; 차례로 obj7, obj5, obj6, obj8, obj14이고 $28 뒤의 두 번째 스프라이트도 함께 바꾼다.
blink_items:
        .dbyt $2D91                      ; DC5B  -> obj7_attr
        .dbyt $2D21                      ; DC5D  -> obj5_attr
        .dbyt $2D59                      ; DC5F  -> obj6_attr
        .dbyt $2DC9                      ; DC61  -> obj8_attr
        .dbyt $2F19                      ; DC63  -> obj14_attr

; ---- scene_tbl: scene_dispatch의 단계별 루틴
scene_tbl:
        .dbyt $97C9                      ; DC65  -> scene_hide  0 숨기기
        .dbyt $97F5                      ; DC67  -> scene_appear  1 나타나기
        .dbyt $9830                      ; DC69  -> scene_wait  2 제자리
        .dbyt $9854                      ; DC6B  -> scene_walk_left  3 왼쪽으로
        .dbyt $9878                      ; DC6D  -> scene_walk_right  4 오른쪽으로
        .dbyt $9854                      ; DC6F  -> scene_walk_left  5 왼쪽으로
        .dbyt $989D                      ; DC71  -> scene_end  6 끝

; ---- char_anim_tbl: 캐릭터 종류(+$27의 상위 3비트)별 애니메이션 표. stun($CAAE)이 쓴다
; 뒤의 네 개(butt_wall_anims)는 표가 아니라 프레임 열이다. $C7B2가 이 표 전체를 번호 8-11로 쓴다.
char_anim_tbl:
        .dbyt $DD71                      ; DC73  -> anim_player
        .dbyt $DEE7                      ; DC75  -> anim_teacher
        .dbyt $E0A9                      ; DC77  -> anim_actor2
        .dbyt $DE73                      ; DC79  -> anim_actor3
        .dbyt $DF99                      ; DC7B  -> anim_actor4
        .dbyt $E12D                      ; DC7D  -> anim_actor5
        .dbyt $DF99                      ; DC7F  -> anim_actor4
        .dbyt $DF99                      ; DC81  -> anim_actor4

; ---- butt_wall_anims: char_anim_tbl을 애니메이션 표로 볼 때의 번호 8-11
; 8, 9는 obj1, 10, 11은 obj13이 밀려나 벽에 닿았을 때의 동작이다. 짝수가 오른쪽, 홀수가 왼쪽 끝.
butt_wall_anims:
        .dbyt $DF67                      ; DC83  -> anim_df67
        .dbyt $DF71                      ; DC85  -> anim_df71
        .dbyt $DF7B                      ; DC87  -> anim_df7b
        .dbyt $DF85                      ; DC89  -> anim_df85

; ---- npc_anims: 여러 인물과 물건의 애니메이션 16개
; 확인된 사용: 번호 4를 $BE1B가 obj13에 쓴다. 번호 5의 프레임은 scene_appear가 obj11에 직접 쓴다.
; 번호 9, 10, 11은 주인공의 걷는 프레임($DD95, $DDB9, $DDA7)이다. 나머지는 읽는 곳을 찾지 못했다.
npc_anims:
        .dbyt $DCB1                      ; DC8B  -> npc_frames0
        .dbyt $DCE7                      ; DC8D  -> npc_frames1
        .dbyt $DCC3                      ; DC8F  -> npc_frames2
        .dbyt $DCD5                      ; DC91  -> npc_frames3
        .dbyt $DCF9                      ; DC93  -> npc_frames4
        .dbyt $DD0B                      ; DC95  -> obj11_scene_frames
        .dbyt $DD49                      ; DC97  -> npc_frames6
        .dbyt $DD3F                      ; DC99  -> npc_frames7
        .dbyt $DD35                      ; DC9B  -> npc_frames8
        .dbyt $DD95                      ; DC9D  -> anim_player_right
        .dbyt $DDB9                      ; DC9F  -> anim_player_left
        .dbyt $DDA7                      ; DCA1  -> anim_player_down
        .dbyt $DD15                      ; DCA3  -> npc_frames12
        .dbyt $DD67                      ; DCA5  -> npc_frames13
        .dbyt $DD5D                      ; DCA7  -> npc_frames14
        .dbyt $DD53                      ; DCA9  -> npc_frames15

; ---- knocked_anims: 주인공이 넘어진 상태(상태 6)의 동작 3개. 0 = 왼쪽으로, 1 = 오른쪽으로 넘어짐, 2 = 20프레임 뒤의 좌우로 번갈아 뒤집히는 그림
knocked_anims:
        .dbyt $DD1F                      ; DCAB  -> knocked_frames0
        .dbyt $DD25                      ; DCAD  -> knocked_frames1
        .dbyt $DD2B                      ; DCAF  -> knocked_frames2

; ---- npc_anims와 knocked_anims의 프레임. 이름 끝의 숫자는 표 번호이고 그림이 무엇인지는 확인하지 않았다
npc_frames0:
        .byte $89,$10,$81,$06            ; DCB1  타일 89/81, 속성 10, 6프레임
        .byte $8A,$10,$82,$06            ; DCB5  타일 8A/82, 속성 10, 6프레임
        .byte $89,$10,$81,$06            ; DCB9  타일 89/81, 속성 10, 6프레임
        .byte $88,$10,$80,$86            ; DCBD  타일 88/80, 속성 10, 6프레임
        .dbyt $DCB1                      ; DCC1  -> npc_frames0  다음 프레임
npc_frames2:
        .byte $89,$30,$81,$06            ; DCC3  타일 89/81, 속성 30, 6프레임
        .byte $8A,$30,$82,$06            ; DCC7  타일 8A/82, 속성 30, 6프레임
        .byte $89,$30,$81,$06            ; DCCB  타일 89/81, 속성 30, 6프레임
        .byte $88,$30,$80,$86            ; DCCF  타일 88/80, 속성 30, 6프레임
        .dbyt $DCC3                      ; DCD3  -> npc_frames2  다음 프레임
npc_frames3:
        .byte $98,$30,$90,$06            ; DCD5  타일 98/90, 속성 30, 6프레임
        .byte $99,$30,$91,$06            ; DCD9  타일 99/91, 속성 30, 6프레임
        .byte $98,$30,$90,$06            ; DCDD  타일 98/90, 속성 30, 6프레임
        .byte $9A,$30,$92,$86            ; DCE1  타일 9A/92, 속성 30, 6프레임
        .dbyt $DCD5                      ; DCE5  -> npc_frames3  다음 프레임
npc_frames1:
        .byte $8B,$30,$83,$06            ; DCE7  타일 8B/83, 속성 30, 6프레임
        .byte $8C,$30,$84,$06            ; DCEB  타일 8C/84, 속성 30, 6프레임
        .byte $8B,$30,$83,$06            ; DCEF  타일 8B/83, 속성 30, 6프레임
        .byte $8D,$30,$85,$86            ; DCF3  타일 8D/85, 속성 30, 6프레임
        .dbyt $DCE7                      ; DCF7  -> npc_frames1  다음 프레임
npc_frames4:
        .byte $C8,$30,$C0,$0A            ; DCF9  타일 C8/C0, 속성 30, 10프레임
        .byte $C9,$30,$C1,$0A            ; DCFD  타일 C9/C1, 속성 30, 10프레임
        .byte $CA,$30,$C2,$0A            ; DD01  타일 CA/C2, 속성 30, 10프레임
        .byte $CB,$30,$C3,$8A            ; DD05  타일 CB/C3, 속성 30, 10프레임
        .dbyt $DCF9                      ; DD09  -> npc_frames4  다음 프레임

; ---- obj11_scene_frames: 장면에서 obj11이 쓰는 프레임 (npc_anims 5번)
obj11_scene_frames:
        .byte $9B,$30,$93,$06            ; DD0B  타일 9B/93, 속성 30, 6프레임
        .byte $9C,$30,$94,$86            ; DD0F  타일 9C/94, 속성 30, 6프레임
        .dbyt $DD0B                      ; DD13  -> obj11_scene_frames  다음 프레임
npc_frames12:
        .byte $4C,$30,$44,$05            ; DD15  타일 4C/44, 속성 30, 5프레임
        .byte $4D,$30,$45,$85            ; DD19  타일 4D/45, 속성 30, 5프레임
        .dbyt $DD15                      ; DD1D  -> npc_frames12  다음 프레임
knocked_frames0:
        .byte $2A,$10,$22,$8C            ; DD1F  타일 2A/22, 속성 10, 12프레임
        .dbyt $DD1F                      ; DD23  -> knocked_frames0  다음 프레임
knocked_frames1:
        .byte $2A,$30,$22,$8C            ; DD25  타일 2A/22, 속성 30, 12프레임
        .dbyt $DD25                      ; DD29  -> knocked_frames1  다음 프레임
knocked_frames2:
        .byte $3C,$10,$34,$03            ; DD2B  타일 3C/34, 속성 10, 3프레임
        .byte $3C,$30,$34,$83            ; DD2F  타일 3C/34, 속성 30, 3프레임
        .dbyt $DD2B                      ; DD33  -> knocked_frames2  다음 프레임
npc_frames8:
        .byte $97,$30,$43,$06            ; DD35  타일 97/43, 속성 30, 6프레임
        .byte $97,$10,$43,$86            ; DD39  타일 97/43, 속성 10, 6프레임
        .dbyt $DD35                      ; DD3D  -> npc_frames8  다음 프레임
npc_frames7:
        .byte $BD,$30,$B5,$06            ; DD3F  타일 BD/B5, 속성 30, 6프레임
        .byte $BD,$10,$B5,$86            ; DD43  타일 BD/B5, 속성 10, 6프레임
        .dbyt $DD3F                      ; DD47  -> npc_frames7  다음 프레임
npc_frames6:
        .byte $BC,$30,$B4,$06            ; DD49  타일 BC/B4, 속성 30, 6프레임
        .byte $BC,$10,$B4,$86            ; DD4D  타일 BC/B4, 속성 10, 6프레임
        .dbyt $DD49                      ; DD51  -> npc_frames6  다음 프레임
npc_frames15:
        .byte $4B,$30,$43,$06            ; DD53  타일 4B/43, 속성 30, 6프레임
        .byte $4B,$10,$43,$86            ; DD57  타일 4B/43, 속성 10, 6프레임
        .dbyt $DD53                      ; DD5B  -> npc_frames15  다음 프레임
npc_frames14:
        .byte $4A,$30,$42,$06            ; DD5D  타일 4A/42, 속성 30, 6프레임
        .byte $4A,$10,$42,$86            ; DD61  타일 4A/42, 속성 10, 6프레임
        .dbyt $DD5D                      ; DD65  -> npc_frames14  다음 프레임
npc_frames13:
        .byte $49,$30,$41,$06            ; DD67  타일 49/41, 속성 30, 6프레임
        .byte $49,$10,$41,$86            ; DD6B  타일 49/41, 속성 10, 6프레임
        .dbyt $DD67                      ; DD6F  -> npc_frames13  다음 프레임
