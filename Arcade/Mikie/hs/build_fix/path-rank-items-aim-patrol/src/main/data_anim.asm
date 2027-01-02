* data_anim.asm - $DBDD 부터

* ---- anim_player: 주인공 애니메이션 (인물 종류 0)
* 0 오른쪽, 1 아래, 2 왼쪽, 3 위로 걷기. $D83D 표와 주인공 이동 루틴들이 쓴다.
* 5 = 자리에 앉은 모습($7FDE에서 anim_player_sit의 1번으로 부른다).
* 7, 8 = 잡혀서 쓰러지는 모습($8A06에서 anim_player_caught의 0, 1번으로 부른다). 둘은 좌우로 뒤집은 것.
* 4, 6은 두 동작 뒤 마지막 모습으로 오래 멈춘다. 이 번호로 부르는 곳은 찾지 못했다.
anim_player
        FDB    anim_player_right        ; DBDD
        FDB    anim_player_down         ; DBDF
        FDB    anim_player_left         ; DBE1
        FDB    anim_player_up           ; DBE3
anim_player_sit
        FDB    anim_player_pose_4       ; DBE5
        FDB    anim_player_seated       ; DBE7
        FDB    anim_player_pose_6       ; DBE9
anim_player_caught
        FDB    anim_player_fall_a       ; DBEB
        FDB    anim_player_fall_b       ; DBED
anim_player_up
        FCB    $3E,$30,$36,$04          ; DBEF          타일 3E/36, 속성 30, 4프레임
        FCB    $3F,$10,$37,$04          ; DBF3          타일 3F/37, 속성 10, 4프레임
        FCB    $3E,$30,$36,$04          ; DBF7          타일 3E/36, 속성 30, 4프레임
        FCB    $3F,$30,$37,$84          ; DBFB          타일 3F/37, 속성 30, 4프레임
        FDB    anim_player_up           ; DBFF            다음 프레임
anim_player_right
        FCB    $3B,$10,$33,$06          ; DC01          타일 3B/33, 속성 10, 6프레임
        FCB    $2B,$10,$23,$06          ; DC05          타일 2B/23, 속성 10, 6프레임
        FCB    $3B,$10,$33,$06          ; DC09          타일 3B/33, 속성 10, 6프레임
        FCB    $2C,$10,$24,$86          ; DC0D          타일 2C/24, 속성 10, 6프레임
        FDB    anim_player_right        ; DC11            다음 프레임
anim_player_down
        FCB    $2E,$30,$26,$04          ; DC13          타일 2E/26, 속성 30, 4프레임
        FCB    $2F,$30,$27,$04          ; DC17          타일 2F/27, 속성 30, 4프레임
        FCB    $2E,$30,$26,$04          ; DC1B          타일 2E/26, 속성 30, 4프레임
        FCB    $2F,$10,$27,$84          ; DC1F          타일 2F/27, 속성 10, 4프레임
        FDB    anim_player_down         ; DC23            다음 프레임
anim_player_left
        FCB    $3B,$30,$33,$06          ; DC25          타일 3B/33, 속성 30, 6프레임
        FCB    $2B,$30,$23,$06          ; DC29          타일 2B/23, 속성 30, 6프레임
        FCB    $3B,$30,$33,$06          ; DC2D          타일 3B/33, 속성 30, 6프레임
        FCB    $2C,$30,$24,$86          ; DC31          타일 2C/24, 속성 30, 6프레임
        FDB    anim_player_left         ; DC35            다음 프레임
anim_player_seated
        FCB    $5A,$30,$52,$0F          ; DC37          타일 5A/52, 속성 30, 15프레임
        FCB    $5A,$30,$53,$8F          ; DC3B          타일 5A/53, 속성 30, 15프레임
        FDB    anim_player_seated       ; DC3F            다음 프레임
anim_player_pose_6
        FCB    $28,$10,$20,$02          ; DC41          타일 28/20, 속성 10, 2프레임
        FCB    $29,$10,$21,$06          ; DC45          타일 29/21, 속성 10, 6프레임
        FCB    $28,$10,$20,$FF          ; DC49          타일 28/20, 속성 10, 127프레임
        FDB    anim_player_pose_6       ; DC4D            다음 프레임
anim_player_pose_4
        FCB    $28,$30,$20,$02          ; DC4F          타일 28/20, 속성 30, 2프레임
        FCB    $29,$30,$21,$06          ; DC53          타일 29/21, 속성 30, 6프레임
        FCB    $28,$30,$20,$FF          ; DC57          타일 28/20, 속성 30, 127프레임
        FDB    anim_player_pose_4       ; DC5B            다음 프레임
anim_player_fall_a
        FCB    $58,$30,$50,$06          ; DC5D          타일 58/50, 속성 30, 6프레임
        FCB    $48,$30,$40,$86          ; DC61          타일 48/40, 속성 30, 6프레임
        FDB    anim_player_fall_a       ; DC65            다음 프레임
anim_player_fall_b
        FCB    $58,$10,$50,$06          ; DC67          타일 58/50, 속성 10, 6프레임
        FCB    $48,$10,$40,$86          ; DC6B          타일 48/40, 속성 10, 6프레임
        FDB    anim_player_fall_b       ; DC6F            다음 프레임
        FCB    $28,$10,$20,$02,$29,$10,$21,$86,$DC,$71 ; DC71

* ---- anim_unused_DC7B: 참조하는 곳을 찾지 못한 표
* 0과 2는 주인공의 오른쪽/왼쪽 걷기와 같은 프레임, 1과 3은 위쪽 타일이 0인 별도 모습이다.
anim_unused_DC7B
        FDB    anim_player_right        ; DC7B
        FDB    anim_unused_DC83         ; DC7D
        FDB    anim_player_left         ; DC7F
        FDB    anim_unused_DC95         ; DC81
anim_unused_DC83
        FCB    $0B,$0C,$00,$05          ; DC83          타일 0B/00, 속성 0C, 5프레임
        FCB    $0C,$0C,$00,$05          ; DC87          타일 0C/00, 속성 0C, 5프레임
        FCB    $0D,$0C,$00,$05          ; DC8B          타일 0D/00, 속성 0C, 5프레임
        FCB    $0C,$0C,$00,$85          ; DC8F          타일 0C/00, 속성 0C, 5프레임
        FDB    anim_unused_DC83         ; DC93            다음 프레임
anim_unused_DC95
        FCB    $0B,$0C,$00,$05          ; DC95          타일 0B/00, 속성 0C, 5프레임
        FCB    $0C,$0C,$00,$05          ; DC99          타일 0C/00, 속성 0C, 5프레임
        FCB    $0D,$0C,$00,$05          ; DC9D          타일 0D/00, 속성 0C, 5프레임
        FCB    $0C,$0C,$00,$85          ; DCA1          타일 0C/00, 속성 0C, 5프레임
        FDB    anim_unused_DC95         ; DCA5            다음 프레임

* ---- anim_player_scene: 주인공 상태 2의 장면(scene_step)에서 쓰는 모습
* 0 오른쪽을 보는 걷기($9870, X를 줄이며 쓰므로 뒷걸음), 1 제자리에서 천천히 바뀌는 모습($9811), 2 왼쪽을 보는 걷기($9852, $9894).
* 0과 2는 보통 걷기와 아래 타일이 같고 위 타일만 다르다.
anim_player_scene
        FDB    anim_scene_right         ; DCA7
        FDB    anim_scene_still         ; DCA9
        FDB    anim_scene_left          ; DCAB
anim_scene_right
        FCB    $3B,$10,$4F,$06          ; DCAD          타일 3B/4F, 속성 10, 6프레임
        FCB    $2B,$10,$46,$06          ; DCB1          타일 2B/46, 속성 10, 6프레임
        FCB    $3B,$10,$4F,$06          ; DCB5          타일 3B/4F, 속성 10, 6프레임
        FCB    $2C,$10,$47,$86          ; DCB9          타일 2C/47, 속성 10, 6프레임
        FDB    anim_scene_right         ; DCBD            다음 프레임
anim_scene_still
        FCB    $2E,$30,$6E,$2F          ; DCBF          타일 2E/6E, 속성 30, 47프레임
        FCB    $2E,$30,$66,$4F          ; DCC3          타일 2E/66, 속성 30, 79프레임
        FCB    $2E,$30,$6E,$AF          ; DCC7          타일 2E/6E, 속성 30, 47프레임
        FDB    anim_scene_still         ; DCCB            다음 프레임
anim_scene_left
        FCB    $3B,$30,$4F,$06          ; DCCD          타일 3B/4F, 속성 30, 6프레임
        FCB    $2B,$30,$46,$06          ; DCD1          타일 2B/46, 속성 30, 6프레임
        FCB    $3B,$30,$4F,$06          ; DCD5          타일 3B/4F, 속성 30, 6프레임
        FCB    $2C,$30,$47,$86          ; DCD9          타일 2C/47, 속성 30, 6프레임
        FDB    anim_scene_left          ; DCDD            다음 프레임

* ---- anim_actor3: 인물 종류 3. 복도(방 1, 3)와 방 4의 obj13
* 0-3 방향별 걷기, 4와 5는 쓰러진 뒤의 모습($DADF 표를 거쳐 쓴다). 쓰러진 모습은 끝의 두 프레임을 되풀이한다.
anim_actor3
        FDB    anim_actor3_right        ; DCDF
        FDB    anim_actor3_down         ; DCE1
        FDB    anim_actor3_left         ; DCE3
        FDB    anim_actor3_up           ; DCE5
        FDB    anim_actor3_knock_a      ; DCE7
        FDB    anim_actor3_knock_b      ; DCE9
anim_actor3_right
        FCB    $A8,$10,$A0,$06          ; DCEB          타일 A8/A0, 속성 10, 6프레임
        FCB    $A9,$10,$A1,$06          ; DCEF          타일 A9/A1, 속성 10, 6프레임
        FCB    $AA,$10,$A2,$06          ; DCF3          타일 AA/A2, 속성 10, 6프레임
        FCB    $A9,$10,$A1,$86          ; DCF7          타일 A9/A1, 속성 10, 6프레임
        FDB    anim_actor3_right        ; DCFB            다음 프레임
anim_actor3_down
        FCB    $AD,$30,$A5,$07          ; DCFD          타일 AD/A5, 속성 30, 7프레임
        FCB    $AE,$30,$A6,$07          ; DD01          타일 AE/A6, 속성 30, 7프레임
        FCB    $AD,$30,$A5,$07          ; DD05          타일 AD/A5, 속성 30, 7프레임
        FCB    $AE,$10,$A6,$87          ; DD09          타일 AE/A6, 속성 10, 7프레임
        FDB    anim_actor3_down         ; DD0D            다음 프레임
anim_actor3_left
        FCB    $A8,$30,$A0,$06          ; DD0F          타일 A8/A0, 속성 30, 6프레임
        FCB    $A9,$30,$A1,$06          ; DD13          타일 A9/A1, 속성 30, 6프레임
        FCB    $AA,$30,$A2,$06          ; DD17          타일 AA/A2, 속성 30, 6프레임
        FCB    $A9,$30,$A1,$86          ; DD1B          타일 A9/A1, 속성 30, 6프레임
        FDB    anim_actor3_left         ; DD1F            다음 프레임
anim_actor3_up
        FCB    $AB,$30,$A3,$07          ; DD21          타일 AB/A3, 속성 30, 7프레임
        FCB    $AC,$30,$A4,$07          ; DD25          타일 AC/A4, 속성 30, 7프레임
        FCB    $AB,$30,$A3,$07          ; DD29          타일 AB/A3, 속성 30, 7프레임
        FCB    $AC,$10,$A4,$87          ; DD2D          타일 AC/A4, 속성 10, 7프레임
        FDB    anim_actor3_up           ; DD31            다음 프레임
anim_actor3_knock_a
        FCB    $B9,$30,$B1,$04          ; DD33          타일 B9/B1, 속성 30, 4프레임
        FCB    $B9,$10,$B1,$84          ; DD37          타일 B9/B1, 속성 10, 4프레임
        FDB    anim_actor3_knock_a      ; DD3B            다음 프레임
anim_actor3_knock_b
        FCB    $B3,$30,$A5,$20          ; DD3D          타일 B3/A5, 속성 30, 32프레임
anim_actor3_knock_b_loop
        FCB    $B2,$30,$A5,$03          ; DD41          타일 B2/A5, 속성 30, 3프레임
        FCB    $BA,$30,$A5,$83          ; DD45          타일 BA/A5, 속성 30, 3프레임
        FDB    anim_actor3_knock_b_loop ; DD49            다음 프레임

* ---- anim_teacher: 인물 종류 1. 방 0의 선생님
* 0-3 방향별 걷기, 4-6은 쓰러진 뒤의 모습. 처음 자세로 32-48프레임 있다가 끝의 두 프레임을 되풀이한다.
anim_teacher
        FDB    anim_teacher_right       ; DD4B
        FDB    anim_teacher_down        ; DD4D
        FDB    anim_teacher_left        ; DD4F
        FDB    anim_teacher_up          ; DD51
        FDB    anim_teacher_knock_a     ; DD53
        FDB    anim_teacher_knock_b     ; DD55
        FDB    anim_teacher_knock_c     ; DD57
anim_teacher_right
        FCB    $0D,$10,$05,$06          ; DD59          타일 0D/05, 속성 10, 6프레임
        FCB    $0E,$10,$06,$06          ; DD5D          타일 0E/06, 속성 10, 6프레임
        FCB    $0F,$10,$07,$06          ; DD61          타일 0F/07, 속성 10, 6프레임
        FCB    $0E,$10,$06,$86          ; DD65          타일 0E/06, 속성 10, 6프레임
        FDB    anim_teacher_right       ; DD69            다음 프레임
anim_teacher_down
        FCB    $09,$30,$01,$06          ; DD6B          타일 09/01, 속성 30, 6프레임
        FCB    $0A,$30,$02,$06          ; DD6F          타일 0A/02, 속성 30, 6프레임
        FCB    $0B,$30,$03,$06          ; DD73          타일 0B/03, 속성 30, 6프레임
        FCB    $0A,$30,$02,$86          ; DD77          타일 0A/02, 속성 30, 6프레임
        FDB    anim_teacher_down        ; DD7B            다음 프레임
anim_teacher_left
        FCB    $0D,$30,$05,$06          ; DD7D          타일 0D/05, 속성 30, 6프레임
        FCB    $0E,$30,$06,$06          ; DD81          타일 0E/06, 속성 30, 6프레임
        FCB    $0F,$30,$07,$06          ; DD85          타일 0F/07, 속성 30, 6프레임
        FCB    $0E,$30,$06,$86          ; DD89          타일 0E/06, 속성 30, 6프레임
        FDB    anim_teacher_left        ; DD8D            다음 프레임
anim_teacher_up
        FCB    $1D,$30,$15,$06          ; DD8F          타일 1D/15, 속성 30, 6프레임
        FCB    $1E,$30,$16,$06          ; DD93          타일 1E/16, 속성 30, 6프레임
        FCB    $1F,$30,$17,$06          ; DD97          타일 1F/17, 속성 30, 6프레임
        FCB    $1E,$30,$16,$86          ; DD9B          타일 1E/16, 속성 30, 6프레임
        FDB    anim_teacher_up          ; DD9F            다음 프레임
anim_teacher_knock_a
        FCB    $18,$30,$10,$06          ; DDA1          타일 18/10, 속성 30, 6프레임
        FCB    $18,$10,$10,$86          ; DDA5          타일 18/10, 속성 10, 6프레임
        FDB    anim_teacher_knock_a     ; DDA9            다음 프레임
anim_teacher_knock_b
        FCB    $79,$30,$71,$20          ; DDAB          타일 79/71, 속성 30, 32프레임
anim_teacher_knock_b_loop
        FCB    $7E,$30,$76,$04          ; DDAF          타일 7E/76, 속성 30, 4프레임
        FCB    $7F,$30,$77,$84          ; DDB3          타일 7F/77, 속성 30, 4프레임
        FDB    anim_teacher_knock_b_loop ; DDB7            다음 프레임
anim_teacher_knock_c
        FCB    $1D,$70,$15,$20          ; DDB9          타일 1D/15, 속성 70, 32프레임
anim_teacher_knock_c_loop
        FCB    $18,$70,$10,$04          ; DDBD          타일 18/10, 속성 70, 4프레임
        FCB    $19,$70,$11,$84          ; DDC1          타일 19/11, 속성 70, 4프레임
        FDB    anim_teacher_knock_c_loop ; DDC5            다음 프레임

* ---- anim_ddc7, anim_ddd1, anim_dddb, anim_dde5: 두 프레임을 되풀이하는 모습 4개
* $DAEF의 포인터 목록에 차례로 들어 있다. 앞의 둘과 뒤의 둘은 각각 좌우로 뒤집은 쌍이다.
anim_ddc7
        FCB    $1A,$30,$12,$06          ; DDC7          타일 1A/12, 속성 30, 6프레임
        FCB    $1B,$30,$13,$86          ; DDCB          타일 1B/13, 속성 30, 6프레임
        FDB    anim_ddc7                ; DDCF            다음 프레임
anim_ddd1
        FCB    $1A,$10,$12,$06          ; DDD1          타일 1A/12, 속성 10, 6프레임
        FCB    $1B,$10,$13,$86          ; DDD5          타일 1B/13, 속성 10, 6프레임
        FDB    anim_ddd1                ; DDD9            다음 프레임
anim_dddb
        FCB    $AF,$30,$A7,$06          ; DDDB          타일 AF/A7, 속성 30, 6프레임
        FCB    $B8,$30,$B0,$86          ; DDDF          타일 B8/B0, 속성 30, 6프레임
        FDB    anim_dddb                ; DDE3            다음 프레임
anim_dde5
        FCB    $AF,$10,$A7,$06          ; DDE5          타일 AF/A7, 속성 10, 6프레임
        FCB    $B8,$10,$B0,$86          ; DDE9          타일 B8/B0, 속성 10, 6프레임
        FDB    anim_dde5                ; DDED            다음 프레임

* ---- anim_teacher_write: 칠판에 글을 쓰는 팔 동작 ($A928, 선생님 초기값 $D4E1)
anim_teacher_write
        FCB    $38,$30,$30,$08          ; DDEF          타일 38/30, 속성 30, 8프레임
        FCB    $38,$10,$0C,$88          ; DDF3          타일 38/0C, 속성 10, 8프레임
        FDB    anim_teacher_write       ; DDF7            다음 프레임

* ---- anim_actor4: 인물 종류 4. 방 2의 obj13
* 0-3 방향별 걷기. 고함 대상이 아니어서 mikie에 있는 쓰러진 모습(4)이 없다.
anim_actor4
        FDB    anim_actor4_right        ; DDF9
        FDB    anim_actor4_down         ; DDFB
        FDB    anim_actor4_left         ; DDFD
        FDB    anim_actor4_up           ; DDFF
anim_actor4_right
        FCB    $6C,$10,$64,$09          ; DE01          타일 6C/64, 속성 10, 9프레임
        FCB    $6B,$10,$63,$09          ; DE05          타일 6B/63, 속성 10, 9프레임
        FCB    $6D,$10,$65,$09          ; DE09          타일 6D/65, 속성 10, 9프레임
        FCB    $6B,$10,$63,$89          ; DE0D          타일 6B/63, 속성 10, 9프레임
        FDB    anim_actor4_right        ; DE11            다음 프레임
anim_actor4_down
        FCB    $7C,$30,$74,$09          ; DE13          타일 7C/74, 속성 30, 9프레임
        FCB    $7B,$30,$73,$09          ; DE17          타일 7B/73, 속성 30, 9프레임
        FCB    $7C,$10,$74,$09          ; DE1B          타일 7C/74, 속성 10, 9프레임
        FCB    $7B,$30,$73,$89          ; DE1F          타일 7B/73, 속성 30, 9프레임
        FDB    anim_actor4_down         ; DE23            다음 프레임
anim_actor4_left
        FCB    $6C,$30,$64,$09          ; DE25          타일 6C/64, 속성 30, 9프레임
        FCB    $6B,$30,$63,$09          ; DE29          타일 6B/63, 속성 30, 9프레임
        FCB    $6D,$30,$65,$09          ; DE2D          타일 6D/65, 속성 30, 9프레임
        FCB    $6B,$30,$63,$89          ; DE31          타일 6B/63, 속성 30, 9프레임
        FDB    anim_actor4_left         ; DE35            다음 프레임
anim_actor4_up
        FCB    $6A,$30,$62,$09          ; DE37          타일 6A/62, 속성 30, 9프레임
        FCB    $69,$30,$61,$09          ; DE3B          타일 69/61, 속성 30, 9프레임
        FCB    $6A,$10,$62,$09          ; DE3F          타일 6A/62, 속성 10, 9프레임
        FCB    $69,$30,$61,$89          ; DE43          타일 69/61, 속성 30, 9프레임
        FDB    anim_actor4_up           ; DE47            다음 프레임

* ---- anim_unused_DE49: 네 프레임 반복. 참조하는 곳을 찾지 못했다
anim_unused_DE49
        FCB    $FC,$30,$F8,$09          ; DE49          타일 FC/F8, 속성 30, 9프레임
        FCB    $FD,$30,$F9,$09          ; DE4D          타일 FD/F9, 속성 30, 9프레임
        FCB    $FE,$30,$FA,$09          ; DE51          타일 FE/FA, 속성 30, 9프레임
        FCB    $FF,$30,$FB,$89          ; DE55          타일 FF/FB, 속성 30, 9프레임
        FDB    anim_unused_DE49         ; DE59            다음 프레임

* ---- anim_unused_DE5B: 네 프레임 반복. 참조하는 곳을 찾지 못했다
anim_unused_DE5B
        FCB    $C8,$30,$C0,$09          ; DE5B          타일 C8/C0, 속성 30, 9프레임
        FCB    $C9,$30,$C1,$09          ; DE5F          타일 C9/C1, 속성 30, 9프레임
        FCB    $CA,$30,$C2,$09          ; DE63          타일 CA/C2, 속성 30, 9프레임
        FCB    $CB,$30,$C3,$89          ; DE67          타일 CB/C3, 속성 30, 9프레임
        FDB    anim_unused_DE5B         ; DE6B            다음 프레임

* ---- anim_room2_sit: 방 2에 있는 인물 9명의 보통 모습 ($D70F의 초기값, $BA7D의 동작이 끝나면 $BACC에서 되돌린다)
anim_room2_sit
        FCB    $08,$77,$00,$09          ; DE6D          타일 08/00, 속성 77, 9프레임
        FCB    $09,$77,$01,$09          ; DE71          타일 09/01, 속성 77, 9프레임
        FCB    $0A,$77,$02,$09          ; DE75          타일 0A/02, 속성 77, 9프레임
        FCB    $0B,$77,$03,$89          ; DE79          타일 0B/03, 속성 77, 9프레임
        FDB    anim_room2_sit           ; DE7D            다음 프레임

* ---- anim_room2_grab: 방 2에서 가까이 온 주인공 쪽으로 움직이는 인물 ($BA7D)
* 번호 0 = 주인공이 오른쪽, 1 = 왼쪽. 아래의 anim_room2_grab_2와 함께 한 쌍의 객체로 그린다.
anim_room2_grab
        FDB    anim_room2_grab_right    ; DE7F
        FDB    anim_room2_grab_left     ; DE81
anim_room2_grab_right
        FCB    $09,$57,$01,$0C          ; DE83          타일 09/01, 속성 57, 12프레임
        FCB    $0D,$57,$05,$0C          ; DE87          타일 0D/05, 속성 57, 12프레임
        FCB    $0F,$57,$07,$0C          ; DE8B          타일 0F/07, 속성 57, 12프레임
        FCB    $0A,$57,$02,$8C          ; DE8F          타일 0A/02, 속성 57, 12프레임
        FDB    anim_room2_grab_right    ; DE93            다음 프레임
anim_room2_grab_left
        FCB    $09,$77,$01,$0C          ; DE95          타일 09/01, 속성 77, 12프레임
        FCB    $0D,$77,$05,$0C          ; DE99          타일 0D/05, 속성 77, 12프레임
        FCB    $0F,$77,$07,$0C          ; DE9D          타일 0F/07, 속성 77, 12프레임
        FCB    $0A,$77,$02,$8C          ; DEA1          타일 0A/02, 속성 77, 12프레임
        FDB    anim_room2_grab_left     ; DEA5            다음 프레임

* ---- anim_room2_grab_2: anim_room2_grab과 짝을 이루는 바깥쪽 절반 ($BA85)
anim_room2_grab_2
        FDB    anim_room2_grab_2_right  ; DEA7
        FDB    anim_room2_grab_2_left   ; DEA9
anim_room2_grab_2_right
        FCB    $43,$37,$43,$0C          ; DEAB          타일 43/43, 속성 37, 12프레임
        FCB    $0C,$57,$04,$0C          ; DEAF          타일 0C/04, 속성 57, 12프레임
        FCB    $0E,$57,$06,$0C          ; DEB3          타일 0E/06, 속성 57, 12프레임
        FCB    $43,$37,$43,$8C          ; DEB7          타일 43/43, 속성 37, 12프레임
        FDB    anim_room2_grab_2_right  ; DEBB            다음 프레임
anim_room2_grab_2_left
        FCB    $43,$17,$43,$0C          ; DEBD          타일 43/43, 속성 17, 12프레임
        FCB    $0C,$77,$04,$0C          ; DEC1          타일 0C/04, 속성 77, 12프레임
        FCB    $0E,$77,$06,$0C          ; DEC5          타일 0E/06, 속성 77, 12프레임
        FCB    $43,$17,$43,$8C          ; DEC9          타일 43/43, 속성 17, 12프레임
        FDB    anim_room2_grab_2_left   ; DECD            다음 프레임

* ---- anim_student_a, anim_student_b, anim_student_c: 방 0에 앉은 학생들의 모습
* 9명의 초기값($D613)에 들어 있고, room0_teacher가 부르는 $AD9E가 진행한다.
anim_student_a
        FCB    $8C,$70,$84,$60          ; DECF          타일 8C/84, 속성 70, 96프레임
        FCB    $8B,$70,$9B,$70          ; DED3          타일 8B/9B, 속성 70, 112프레임
        FCB    $8B,$70,$85,$C0          ; DED7          타일 8B/85, 속성 70, 64프레임
        FDB    anim_student_a           ; DEDB            다음 프레임
anim_student_b
        FCB    $89,$70,$81,$60          ; DEDD          타일 89/81, 속성 70, 96프레임
        FCB    $88,$70,$8F,$68          ; DEE1          타일 88/8F, 속성 70, 104프레임
        FCB    $88,$70,$82,$C0          ; DEE5          타일 88/82, 속성 70, 64프레임
        FDB    anim_student_b           ; DEE9            다음 프레임
anim_student_c
        FCB    $CE,$70,$C6,$60          ; DEEB          타일 CE/C6, 속성 70, 96프레임
        FCB    $CF,$70,$C7,$68          ; DEEF          타일 CF/C7, 속성 70, 104프레임
        FCB    $CF,$70,$DA,$C0          ; DEF3          타일 CF/DA, 속성 70, 64프레임
        FDB    anim_student_c           ; DEF7            다음 프레임

* ---- anim_actor2: 인물 종류 2. 방 4와 5의 obj9, 방 5의 obj10과 obj13
* 0-3 방향별 걷기, 4-6은 쓰러진 뒤의 모습.
anim_actor2
        FDB    anim_actor2_right        ; DEF9
        FDB    anim_actor2_down         ; DEFB
        FDB    anim_actor2_left         ; DEFD
        FDB    anim_actor2_up           ; DEFF
        FDB    anim_actor2_knock_a      ; DF01
        FDB    anim_actor2_knock_b      ; DF03
        FDB    anim_actor2_knock_c      ; DF05
anim_actor2_right
        FCB    $E8,$10,$E0,$06          ; DF07          타일 E8/E0, 속성 10, 6프레임
        FCB    $EA,$10,$E2,$06          ; DF0B          타일 EA/E2, 속성 10, 6프레임
        FCB    $E9,$10,$E1,$06          ; DF0F          타일 E9/E1, 속성 10, 6프레임
        FCB    $EA,$10,$E2,$86          ; DF13          타일 EA/E2, 속성 10, 6프레임
        FDB    anim_actor2_right        ; DF17            다음 프레임
anim_actor2_down
        FCB    $CD,$10,$C5,$06          ; DF19          타일 CD/C5, 속성 10, 6프레임
        FCB    $CE,$10,$C6,$06          ; DF1D          타일 CE/C6, 속성 10, 6프레임
        FCB    $CD,$10,$C5,$06          ; DF21          타일 CD/C5, 속성 10, 6프레임
        FCB    $CF,$10,$C7,$86          ; DF25          타일 CF/C7, 속성 10, 6프레임
        FDB    anim_actor2_down         ; DF29            다음 프레임
anim_actor2_left
        FCB    $E8,$30,$E0,$06          ; DF2B          타일 E8/E0, 속성 30, 6프레임
        FCB    $EA,$30,$E2,$06          ; DF2F          타일 EA/E2, 속성 30, 6프레임
        FCB    $E9,$30,$E1,$06          ; DF33          타일 E9/E1, 속성 30, 6프레임
        FCB    $EA,$30,$E2,$86          ; DF37          타일 EA/E2, 속성 30, 6프레임
        FDB    anim_actor2_left         ; DF3B            다음 프레임
anim_actor2_up
        FCB    $DA,$10,$D2,$06          ; DF3D          타일 DA/D2, 속성 10, 6프레임
        FCB    $D9,$10,$D1,$06          ; DF41          타일 D9/D1, 속성 10, 6프레임
        FCB    $DB,$10,$D3,$06          ; DF45          타일 DB/D3, 속성 10, 6프레임
        FCB    $D9,$10,$D1,$86          ; DF49          타일 D9/D1, 속성 10, 6프레임
        FDB    anim_actor2_up           ; DF4D            다음 프레임
anim_actor2_knock_a
        FCB    $DC,$30,$D4,$06          ; DF4F          타일 DC/D4, 속성 30, 6프레임
        FCB    $DC,$10,$D4,$86          ; DF53          타일 DC/D4, 속성 10, 6프레임
        FDB    anim_actor2_knock_a      ; DF57            다음 프레임
anim_actor2_knock_b
        FCB    $EB,$30,$C5,$20          ; DF59          타일 EB/C5, 속성 30, 32프레임
anim_actor2_knock_b_loop
        FCB    $E3,$30,$C5,$03          ; DF5D          타일 E3/C5, 속성 30, 3프레임
        FCB    $EC,$30,$C5,$83          ; DF61          타일 EC/C5, 속성 30, 3프레임
        FDB    anim_actor2_knock_b_loop ; DF65            다음 프레임
anim_actor2_knock_c
        FCB    $CC,$30,$D0,$23          ; DF67          타일 CC/D0, 속성 30, 35프레임
anim_actor2_knock_c_loop
        FCB    $CC,$30,$D6,$04          ; DF6B          타일 CC/D6, 속성 30, 4프레임
        FCB    $CC,$30,$DE,$84          ; DF6F          타일 CC/DE, 속성 30, 4프레임
        FDB    anim_actor2_knock_c_loop ; DF73            다음 프레임

* ---- anim_actor5: 인물 종류 5. 방 6의 적들
* 0-3 방향별 걷기, 4 쓰러진 뒤의 모습.
anim_actor5
        FDB    anim_actor5_right        ; DF75
        FDB    anim_actor5_down         ; DF77
        FDB    anim_actor5_left         ; DF79
        FDB    anim_actor5_up           ; DF7B
        FDB    anim_actor5_knock        ; DF7D
anim_actor5_right
        FCB    $DC,$50,$D4,$05          ; DF7F          타일 DC/D4, 속성 50, 5프레임
        FCB    $DD,$50,$D5,$05          ; DF83          타일 DD/D5, 속성 50, 5프레임
        FCB    $DE,$50,$D6,$05          ; DF87          타일 DE/D6, 속성 50, 5프레임
        FCB    $DD,$50,$D5,$85          ; DF8B          타일 DD/D5, 속성 50, 5프레임
        FDB    anim_actor5_right        ; DF8F            다음 프레임
anim_actor5_down
        FCB    $F8,$70,$F0,$05          ; DF91          타일 F8/F0, 속성 70, 5프레임
        FCB    $DF,$70,$D7,$05          ; DF95          타일 DF/D7, 속성 70, 5프레임
        FCB    $F8,$70,$F0,$05          ; DF99          타일 F8/F0, 속성 70, 5프레임
        FCB    $DF,$50,$D7,$85          ; DF9D          타일 DF/D7, 속성 50, 5프레임
        FDB    anim_actor5_down         ; DFA1            다음 프레임
anim_actor5_left
        FCB    $DC,$70,$D4,$05          ; DFA3          타일 DC/D4, 속성 70, 5프레임
        FCB    $DD,$70,$D5,$05          ; DFA7          타일 DD/D5, 속성 70, 5프레임
        FCB    $DE,$70,$D6,$05          ; DFAB          타일 DE/D6, 속성 70, 5프레임
        FCB    $DD,$70,$D5,$85          ; DFAF          타일 DD/D5, 속성 70, 5프레임
        FDB    anim_actor5_left         ; DFB3            다음 프레임
anim_actor5_up
        FCB    $BB,$70,$BA,$05          ; DFB5          타일 BB/BA, 속성 70, 5프레임
        FCB    $B9,$70,$B8,$05          ; DFB9          타일 B9/B8, 속성 70, 5프레임
        FCB    $BB,$70,$BA,$05          ; DFBD          타일 BB/BA, 속성 70, 5프레임
        FCB    $B9,$50,$B8,$85          ; DFC1          타일 B9/B8, 속성 50, 5프레임
        FDB    anim_actor5_up           ; DFC5            다음 프레임
anim_actor5_knock
        FCB    $58,$70,$50,$05          ; DFC7          타일 58/50, 속성 70, 5프레임
        FCB    $59,$70,$51,$85          ; DFCB          타일 59/51, 속성 70, 5프레임
        FDB    anim_actor5_knock        ; DFCF            다음 프레임
