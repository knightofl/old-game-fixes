; CODE3: 점프 표

; 점프 표: T_ + 표로 뛰는 아케이드 명령의 주소. 색인은 2의 배수
T_77BE:
        .word room0_init
        .word room1_init
        .word room2_init
        .word room3_init
        .word room4_init
        .word room5_init
        .word room6_init
T_91F8:
        .word butt_right
        .word butt_down
        .word butt_left
        .word butt_up
T_9441:
        .word secret_room0
        .word secret_room1
        .word secret_room2
        .word secret_room3
        .word secret_room4
        .word secret_room5
        .word secret_room6
T_B72C:
        .word patrol_left
        .word patrol_right
        .word patrol_vertical
        .word no_state
        .word patrol_vertical
