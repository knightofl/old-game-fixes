; 아케이드 ROM의 자료(원본: src/main/data_seats.asm). 내용도 주소도 아케이드 그대로다. 워드는 상위 바이트가 먼저(.dbyt). -> 이름 = 가리키는 표나 루틴

        .segment "ARC_HIGH"

; data_seats.asm - $E18D 부터

; ---- side_wall_x: 비스듬한 옆벽의 왼쪽 X좌표. 던진 물건 검사 check_missile이 쓴다
; 앞의 일곱 칸은 Y $50-$BF를 16픽셀씩 나눈 값, 마지막 칸은 Y $C0과 $50 아래에서 쓴다.
side_wall_x:
        .byte $12,$16,$1B,$1F,$23,$28,$2D,$08 ; E18D

; ---- 방 0의 가구표(9바이트 항목, 0으로 끝). check_furniture가 쓴다
; 항목: 의자 번호($FF = 앉을 수 없음), X 왼쪽, X 오른쪽, Y 위, 의자 구역의 Y 위, X 왼쪽, X 오른쪽, 의자 구역의 Y 아래, Y 아래.
; 여섯 번째와 일곱 번째 값은 X 범위와 같고 상태 1의 걷기($8045)도 앉은 범위로 읽는다. 의자 번호는 1부터다.
; seat_front: 맨 앞(Y $90 위)의 가구 하나(교탁)
seat_front:
        .byte $FF,$6D,$91,$A7,$99,$6D,$91,$99,$99 ; E195
        .byte $00                        ; E19E

; ---- seat_row1: 윗줄 책상, 의자 1-3 (Y $69-$90)
seat_row1:
        .byte $01,$3E,$57,$87,$73,$3E,$57,$6B,$6A ; E19F
        .byte $02,$71,$8C,$87,$73,$71,$8C,$6B,$6A ; E1A8
        .byte $03,$A5,$C0,$87,$73,$A5,$C0,$6B,$6A ; E1B1
        .byte $00                        ; E1BA

; ---- seat_row2: 가운뎃줄 책상, 의자 4-6 (Y $41-$68)
seat_row2:
        .byte $04,$3A,$53,$5F,$4B,$3A,$53,$43,$42 ; E1BB
        .byte $05,$73,$8C,$5F,$4B,$73,$8C,$43,$42 ; E1C4
        .byte $06,$AC,$C3,$5F,$4B,$AC,$C3,$43,$42 ; E1CD
        .byte $00                        ; E1D6

; ---- seat_row3: 아랫줄 책상, 의자 7-9 (Y $40 이하)
seat_row3:
        .byte $07,$36,$4F,$37,$23,$36,$4F,$1B,$1A ; E1D7
        .byte $08,$73,$8C,$37,$23,$73,$8C,$1B,$1A ; E1E0
        .byte $09,$B0,$C8,$37,$23,$B0,$C8,$1B,$1A ; E1E9
        .byte $00                        ; E1F2

; ---- missile_obs_tbl: 방 0-5에서 던진 물건을 막는 장애물 표. check_missile이 쓴다
; 방 6 항목은 없다. 방 6에서 check_missile을 부르면 표 밖을 읽게 된다(실제로 부르는지는 미확인).
missile_obs_tbl:
        .dbyt $E1FF                      ; E1F3  -> missile_obs_none
        .dbyt $E1FF                      ; E1F5  -> missile_obs_none
        .dbyt $E1FF                      ; E1F7  -> missile_obs_none
        .dbyt $E1FF                      ; E1F9  -> missile_obs_none
        .dbyt $E200                      ; E1FB  -> missile_obs_room4
        .dbyt $E210                      ; E1FD  -> missile_obs_room5

; ---- missile_obs_none: 방 0-3은 막는 물건이 없다 (끝 표시만)
missile_obs_none:
        .byte $00                        ; E1FF

; ---- missile_obs_room4: 방 4의 장애물 4개 (Y 위, Y 아래, X 왼쪽, X 오른쪽)
missile_obs_room4:
        .byte $79,$6C,$49,$67            ; E200
        .byte $79,$6C,$99,$B7            ; E204
        .byte $49,$3C,$31,$5F            ; E208
        .byte $49,$3C,$A1,$CF            ; E20C

; ---- missile_obs_room5: 방 4 목록의 끝 표시이자 방 5의 빈 목록
missile_obs_room5:
        .byte $00                        ; E210

; ---- flinch_dist_x: chaser_flinch가 걸리는 가로 거리 (이 값 이하, 다음 값 초과). 첫 쌍은 같은 방향, 둘째 쌍은 반대 방향
; 결국 가로 20픽셀 또는 23픽셀일 때만 걸린다.
flinch_dist_x:
        .byte $14,$13                    ; E211
        .byte $17,$16                    ; E213

; ---- flinch_dist_y: 세로 거리. 21픽셀 또는 20픽셀일 때만 걸린다
flinch_dist_y:
        .byte $15,$14                    ; E215
        .byte $14,$13                    ; E217

; ---- clock_tbl: 방별 난이도 상승 루틴. room_clock이 쓴다. 여덟 번째 항목은 방 번호 7용
clock_tbl:
        .dbyt $9CAA                      ; E219  -> room0_clock  방 0
        .dbyt $9CF4                      ; E21B  -> hall_clock  방 1
        .dbyt $9D1E                      ; E21D  -> room2_clock  방 2
        .dbyt $9CF4                      ; E21F  -> hall_clock  방 3
        .dbyt $9D2D                      ; E221  -> room4_clock  방 4
        .dbyt $9D44                      ; E223  -> room5_clock  방 5
        .dbyt $9D1E                      ; E225  -> room2_clock  방 6
        .dbyt $9D1E                      ; E227  -> room2_clock  방 7

; ---- visit_slot_tbl: 방 번호 0-6 -> 방문 횟수 칸 번호. $9D6B가 읽는다
visit_slot_tbl:
        .byte $00,$00,$03,$00,$01,$02,$00 ; E229
