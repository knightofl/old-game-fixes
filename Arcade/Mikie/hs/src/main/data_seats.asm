* data_seats.asm - $DFD1 부터

* ---- side_wall_x: 비스듬한 옆벽의 왼쪽 X좌표. 던진 물건 검사 check_missile이 쓴다
* 앞의 일곱 칸은 Y $50-$BF를 16픽셀씩 나눈 값, 마지막 칸은 Y $C0과 $50 아래에서 쓴다.
side_wall_x
        FCB    $12,$16,$1B,$1F,$23,$28,$2D,$08 ; DFD1

* ---- 방 0의 가구표(9바이트 항목, 0으로 끝). check_furniture가 쓴다
* 항목: 의자 번호($FF = 앉을 수 없음), X 왼쪽, X 오른쪽, Y 위, 의자 구역의 Y 위, X 왼쪽, X 오른쪽, 의자 구역의 Y 아래, Y 아래.
* 여섯 번째와 일곱 번째 값은 X 범위와 같고 상태 1의 걷기($8030)도 앉은 범위로 읽는다. 의자 번호는 1부터다.
* seat_front: 맨 앞(Y $90 위)의 가구 하나(교탁)
seat_front
        FCB    $FF,$6D,$91,$A7,$99,$6D,$91,$99,$99 ; DFD9
        FCB    $00                      ; DFE2

* ---- seat_row1: 윗줄 책상, 의자 1-3 (Y $69-$90)
seat_row1
        FCB    $01,$3E,$57,$87,$73,$3E,$57,$6B,$6A ; DFE3
        FCB    $02,$71,$8C,$87,$73,$71,$8C,$6B,$6A ; DFEC
        FCB    $03,$A5,$C0,$87,$73,$A5,$C0,$6B,$6A ; DFF5
        FCB    $00                      ; DFFE

* ---- seat_row2: 가운뎃줄 책상, 의자 4-6 (Y $41-$68)
seat_row2
        FCB    $04,$3A,$53,$5F,$4B,$3A,$53,$43,$42 ; DFFF
        FCB    $05,$73,$8C,$5F,$4B,$73,$8C,$43,$42 ; E008
        FCB    $06,$AC,$C3,$5F,$4B,$AC,$C3,$43,$42 ; E011
        FCB    $00                      ; E01A

* ---- seat_row3: 아랫줄 책상, 의자 7-9 (Y $40 이하)
seat_row3
        FCB    $07,$36,$4F,$37,$23,$36,$4F,$1B,$1A ; E01B
        FCB    $08,$73,$8C,$37,$23,$73,$8C,$1B,$1A ; E024
        FCB    $09,$B0,$C8,$37,$23,$B0,$C8,$1B,$1A ; E02D
        FCB    $00                      ; E036

* ---- missile_obs_tbl: 방 0-5에서 던진 물건을 막는 장애물 표. check_missile이 쓴다
* 방 6 항목은 없다. 방 6에서 check_missile을 부르면 표 밖을 읽게 된다(실제로 부르는지는 미확인).
missile_obs_tbl
        FDB    missile_obs_none         ; E037
        FDB    missile_obs_none         ; E039
        FDB    missile_obs_none         ; E03B
        FDB    missile_obs_none         ; E03D
        FDB    missile_obs_room4        ; E03F
        FDB    missile_obs_room5        ; E041

* ---- missile_obs_none: 방 0-3은 막는 물건이 없다 (끝 표시만)
missile_obs_none
        FCB    $00                      ; E043

* ---- missile_obs_room4: 방 4의 장애물 4개 (Y 위, Y 아래, X 왼쪽, X 오른쪽)
missile_obs_room4
        FCB    $79,$6C,$49,$67          ; E044
        FCB    $79,$6C,$99,$B7          ; E048
        FCB    $49,$3C,$31,$5F          ; E04C
        FCB    $49,$3C,$A1,$CF          ; E050

* ---- missile_obs_room5: 방 4 목록의 끝 표시이자 방 5의 빈 목록
missile_obs_room5
        FCB    $00                      ; E054

* ---- flinch_dist_x: chaser_flinch가 걸리는 가로 거리 (이 값 이하, 다음 값 초과). 첫 쌍은 같은 방향, 둘째 쌍은 반대 방향
* 결국 가로 20픽셀 또는 23픽셀일 때만 걸린다.
flinch_dist_x
        FCB    $14,$13                  ; E055
        FCB    $17,$16                  ; E057

* ---- flinch_dist_y: 세로 거리. 21픽셀 또는 20픽셀일 때만 걸린다
flinch_dist_y
        FCB    $15,$14                  ; E059
        FCB    $14,$13                  ; E05B

* ---- clock_tbl: 방별 난이도 상승 루틴. room_clock이 쓴다. 여덟 번째 항목은 방 번호 7용
clock_tbl
        FDB    room0_clock              ; E05D          방 0
        FDB    hall_clock               ; E05F          방 1
        FDB    room2_clock              ; E061          방 2
        FDB    hall_clock               ; E063          방 3
        FDB    room4_clock              ; E065          방 4
        FDB    room5_clock              ; E067          방 5
        FDB    room2_clock              ; E069          방 6
        FDB    room2_clock              ; E06B          방 7

* ---- visit_slot_tbl: 방 번호 0-6 -> 방문 횟수 칸 번호. $9D70가 읽는다
visit_slot_tbl
        FCB    $00,$00,$03,$00,$01,$02,$00 ; E06D
