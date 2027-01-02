* sound_request.asm - $BC70 부터

* ---- snd_request_always: 데모 중이라도 무조건 소리를 요청한다 (A = 소리 번호). 코인 소리만 쓴다
snd_request_always
        LDB    #$80                     ; BC70 c680     큐에는 $80 표시를 먼저
        BSR    snd_put                  ; BC72 8d12     데모 여부를 묻지 않고 넣는다
        TFR    A,B                      ; BC74 1f89     다음에 소리 번호를 넣는다
        BRA    snd_put                  ; BC76 200e

* ---- snd_request: 소리 A를 요청한다. 사운드 큐에 $80, 번호를 차례로 넣는다
* 데모(game_active = 0)에서는 DIP 스위치의 데모 소리가 켜져 있어야 들어간다. Y와 B가 바뀐다.
snd_request
        LDB    #$80                     ; BC78 c680     $80 = 다음 바이트가 소리 번호라는 표시
        BSR    snd_put_if_allowed       ; BC7A 8d02     허락될 때만 넣는다
        TFR    A,B                      ; BC7C 1f89     소리 번호

* ---- snd_put_if_allowed: 소리를 내도 될 때만 B를 큐에 넣는다
snd_put_if_allowed
        TST    <demo_sound              ; BC7E 0d41     데모에도 소리를 내는 설정이면 통과
        BNE    snd_put                  ; BC80 2604
        TST    <game_active             ; BC82 0d20     게임 중인가
        BEQ    loc_BC98                 ; BC84 2712     소리 없는 데모면 버린다

* ---- snd_put: B를 사운드 큐에 넣고 쓰기 위치를 한 칸 옮긴다
* 넘침 검사는 없다. 큐가 가득 차면 읽지 않은 요청을 덮어쓴다.
snd_put LDY    <sndq_wr                 ; BC86 109e16   쓰기 위치
        STB    ,Y+                      ; BC89 e7a0     한 바이트 쓰고 다음 칸
        CMPY   #$2ABF                   ; BC8B 108c2abf 큐의 끝($2ABF)을 넘으면
        BLS    loc_BC95                 ; BC8F 2304
        LDY    #snd_queue               ; BC91 108e2a80 처음으로 돌아간다
loc_BC95
        STY    <sndq_wr                 ; BC95 109f16   새 쓰기 위치
loc_BC98
        RTS                             ; BC98 39

* ---- snd_dispatch: IRQ마다 사운드 CPU에 명령을 최대 한 바이트 보낸다
* 큐에서 $80, 번호를 꺼내면 snd_seq_tbl에서 (snd_cmds 안의 시작 위치, 명령 수)를 찾아 이번 프레임부터 한 바이트씩 보낸다.
* $80이 아닌 값은 명령 바이트로 보고 그대로 보낸다.
snd_dispatch
        TST    <snd_seq_left            ; BC99 0de0     보내던 명령이 남아 있으면 이어서
        BNE    snd_send_next            ; BC9B 2619
        BSR    snd_get                  ; BC9D 8d2b     큐에서 한 바이트
        BCS    loc_BCC9                 ; BC9F 2528     비어 있으면 끝
        CMPB   #$80                     ; BCA1 c180     $80 표시인가
        BNE    snd_send                 ; BCA3 2619     아니면 그 값을 바로 명령으로
        BSR    snd_get                  ; BCA5 8d23     다음 바이트 = 소리 번호
        LSLB                            ; BCA7 58       항목은 2바이트
        LDX    #snd_seq_tbl             ; BCA8 8ef2db   A = 시작 위치, B = 명령 수
        LDD    B,X                      ; BCAB ec85     A = 시작 위치, B = 명령 수
        STB    <snd_seq_left            ; BCAD d7e0     남은 명령 수
        LDX    #snd_cmds                ; BCAF 8ef335   명령 바이트 목록
        LEAX   A,X                      ; BCB2 3086     이 소리의 첫 명령
        STX    <snd_seq_ptr             ; BCB4 9fe1     보낼 위치
snd_send_next
        LDX    <snd_seq_ptr             ; BCB6 9ee1     보낼 위치에서
        DEC    <snd_seq_left            ; BCB8 0ae0     남은 수를 줄이고
        LDB    ,X+                      ; BCBA e680     한 바이트를 꺼낸다
        STX    <snd_seq_ptr             ; BCBC 9fe1     다음 위치
snd_send
        STB    IO_SOUNDLATCH            ; BCBE f72400   명령 래치에 쓰고
        CLR    IO_SOUNDON               ; BCC1 7f2002   SOUNDON을 0에서 1로 바꿔
        LDB    #$01                     ; BCC4 c601     래치를 1로 되돌린다
        STB    IO_SOUNDON               ; BCC6 f72002   사운드 CPU에 인터럽트를 건다
loc_BCC9
        RTS                             ; BCC9 39

* ---- snd_get: 사운드 큐에서 한 바이트를 B로 꺼낸다. 비어 있으면 C = 1
snd_get LDX    <sndq_rd                 ; BCCA 9e18     읽기 위치
        CMPX   <sndq_wr                 ; BCCC 9c16     쓰기 위치와 같으면 빈 큐
        BEQ    loc_BCDF                 ; BCCE 270f     읽을 것이 없다
        LDB    ,X+                      ; BCD0 e680     한 바이트
        CMPX   #$2ABF                   ; BCD2 8c2abf   끝을 넘으면
        BLS    loc_BCDA                 ; BCD5 2303
        LDX    #snd_queue               ; BCD7 8e2a80   처음으로
loc_BCDA
        STX    <sndq_rd                 ; BCDA 9f18     새 읽기 위치
        ANDCC  #$FE                     ; BCDC 1cfe     C = 0: 꺼냈다
        RTS                             ; BCDE 39
loc_BCDF
        ORCC   #$01                     ; BCDF 1a01     C = 1: 비어 있다
        RTS                             ; BCE1 39

* ---- snd_stop: 소리 $00 = 명령 00 (모든 소리 정지)
* 이 아래의 루틴은 모두 번호를 A에 넣고 snd_request로 간다. 머리 주석의 명령 바이트는 snd_seq_tbl과 snd_cmds에서 찾은 것이다.
* 앞에 00이 붙은 소리는 먼저 모든 채널을 멈춘다. 방이 바뀔 때, 이름 입력이 끝날 때, 방 6을 나갈 때 등에 부른다.
snd_stop
        LDA    #$00                     ; BCE2 8600     명령 00
        JMP    snd_request              ; BCE4 7ebc78

* ---- snd_bgm_room0: 소리 $02 = 명령 00, 26. 방 0의 시작 곡 (방별 곡 표 $D1B1)
snd_bgm_room0
        LDA    #$02                     ; BCE7 8602     명령 00, 26
        JMP    snd_request              ; BCE9 7ebc78

* ---- snd_game_start: 소리 $03 = 명령 00, 2D. 게임을 시작해 첫 화면을 지운 뒤($672C)
snd_game_start
        LDA    #$03                     ; BCEC 8603     명령 00, 2D
        JMP    snd_request              ; BCEE 7ebc78

* ---- snd_coin: 소리 $01 = 명령 00, 2B. 게임 중이 아닐 때 코인을 넣으면($62EB). 데모 소리 설정과 상관없이 난다
snd_coin
        LDA    #$01                     ; BCF1 8601     명령 00, 2B
        JMP    snd_request_always       ; BCF3 7ebc70   유일하게 snd_request_always를 쓴다

* ---- snd_push_student: 소리 $04 = 명령 0F. 방 0에서 옆 학생을 엉덩이로 밀 때마다($95AB), 데모에서 같은 동작을 할 때($6E12)
snd_push_student
        LDA    #$04                     ; BCF6 8604     명령 0F
        JMP    snd_request              ; BCF8 7ebc78

* ---- snd_knock_away: 소리 $05 = 명령 11. 학생이 의자에서 떨어질 때($9693)
snd_knock_away
        LDA    #$05                     ; BCFB 8605     명령 11
        JMP    snd_request              ; BCFD 7ebc78

* ---- snd_throw: 소리 $06 = 명령 07. 주인공이 물건을 던질 때($8915)와 적의 투척물이 나타날 때($B2AC)
snd_throw
        LDA    #$06                     ; BD00 8606     명령 07
        JMP    snd_request              ; BD02 7ebc78

* ---- snd_room_leave: 소리 $07 = 명령 2C. 방을 옮길 때 소리를 멈춘 뒤 내는 음악($68DC)
snd_room_leave
        LDA    #$07                     ; BD05 8607     명령 2C
        JMP    snd_request              ; BD07 7ebc78

* ---- snd_caught: 소리 $08 = 명령 1F. 붙잡혀 game_state 6으로 넘어갈 때($6887)
snd_caught
        LDA    #$08                     ; BD0A 8608     명령 1F
        JMP    snd_request              ; BD0C 7ebc78

* ---- snd_bgm_hall: 소리 $09 = 명령 00, 25. 방 1, 3(복도)의 시작 곡
snd_bgm_hall
        LDA    #$09                     ; BD0F 8609     명령 00, 25
        JMP    snd_request              ; BD11 7ebc78

* ---- snd_bgm_room4: 소리 $0A = 명령 00, 24. 방 4의 시작 곡
snd_bgm_room4
        LDA    #$0A                     ; BD14 860a     명령 00, 24
        JMP    snd_request              ; BD16 7ebc78

* ---- snd_bgm_room5: 소리 $0B = 명령 00, 21. 방 5의 시작 곡
snd_bgm_room5
        LDA    #$0B                     ; BD19 860b     명령 00, 21
        JMP    snd_request              ; BD1B 7ebc78

* ---- snd_thrown_hit2: 소리 $0C = 명령 09. 투척물이 벽 등에 맞을 때, 표 $F24D의 둘째 (방향 값 2)
snd_thrown_hit2
        LDA    #$0C                     ; BD1E 860c     명령 09
        JMP    snd_request              ; BD20 7ebc78

* ---- snd_door_open: 소리 $0D = 명령 05. 보통 문을 열 때($C330)
snd_door_open
        LDA    #$0D                     ; BD23 860d     명령 05
        JMP    snd_request              ; BD25 7ebc78

* ---- snd_door_hit: 소리 $0E = 명령 19. 문에 적이 맞았을 때($C30B)
snd_door_hit
        LDA    #$0E                     ; BD28 860e     명령 19
        JMP    snd_request              ; BD2A 7ebc78

* ---- snd_bgm_room2: 소리 $0F = 명령 00, 22. 방 2의 시작 곡
snd_bgm_room2
        LDA    #$0F                     ; BD2D 860f     명령 00, 22
        JMP    snd_request              ; BD2F 7ebc78

* ---- snd_thrown_hit4: 소리 $10 = 명령 08. 투척물이 맞을 때, 표 $F24D의 셋째 (방향 값 4)
snd_thrown_hit4
        LDA    #$10                     ; BD32 8610     명령 08
        JMP    snd_request              ; BD34 7ebc78

* ---- snd_time_warning: 소리 $11 = 명령 1C. 한 방에서 $1E00프레임(약 2분 7초)이 지났을 때($9C93)
snd_time_warning
        LDA    #$11                     ; BD37 8611     명령 1C
        JMP    snd_request              ; BD39 7ebc78

* ---- snd_extra_life: 소리 $12 = 명령 1E. 점수로 잔기가 늘 때($9BA8)
snd_extra_life
        LDA    #$12                     ; BD3C 8612     명령 1E
        JMP    snd_request              ; BD3E 7ebc78

* ---- snd_player_down: 소리 $13 = 명령 1A. 주인공이 튕겨 넘어질 때(문 뒤에서 튀어나온 것에 맞음 $A541, 방 2에서 춤추는 인물에 부딪힘 $C6C7)
snd_player_down
        LDA    #$13                     ; BD41 8613     명령 1A
        JMP    snd_request              ; BD43 7ebc78

* ---- snd_miss: 소리 $14 = 명령 00, 27. 붙잡힌 뒤 잔기를 잃는 장면($69DD)
snd_miss
        LDA    #$14                     ; BD46 8614     명령 00, 27
        JMP    snd_request              ; BD48 7ebc78

* ---- snd_ending_ride: 소리 $15 = 명령 00, 23. 방 7에서 두 사람이 탄 직후($BF29)
snd_ending_ride
        LDA    #$15                     ; BD4B 8615     명령 00, 23
        JMP    snd_request              ; BD4D 7ebc78

* ---- snd_name_entry: 소리 $16 = 명령 00, 2A. 순위표에 들어 이름을 입력할 때의 음악($6B10)
snd_name_entry
        LDA    #$16                     ; BD50 8616     명령 00, 2A
        JMP    snd_request              ; BD52 7ebc78

* ---- snd_game_over: 소리 $17 = 명령 00, 2E. 잔기가 0이 되었을 때($6A36)
snd_game_over
        LDA    #$17                     ; BD55 8617     명령 00, 2E
        JMP    snd_request              ; BD57 7ebc78

* ---- snd_door_close: 소리 $18 = 명령 03. 보통 문을 닫을 때($C32D)
snd_door_close
        LDA    #$18                     ; BD5A 8618     명령 03
        JMP    snd_request              ; BD5C 7ebc78

* ---- snd_garden_done: 소리 $19 = 명령 00, 2F. 방 6을 끝내고 방 7로 갈 때($C14F)
snd_garden_done
        LDA    #$19                     ; BD5F 8619     명령 00, 2F
        JMP    snd_request              ; BD61 7ebc78

* ---- snd_heart_out: 소리 $1A = 명령 06. 방 4의 물건이 부서져 하트가 나올 때($933E), 주운 하트가 글자 칸으로 날아갈 때($A6D3)
snd_heart_out
        LDA    #$1A                     ; BD64 861a     명령 06
        JMP    snd_request              ; BD66 7ebc78

* ---- snd_exit_open: 소리 $1B = 명령 1B. 물건을 다 모아 출구가 열릴 때 한 번($8EB3)
snd_exit_open
        LDA    #$1B                     ; BD69 861b     명령 1B
        JMP    snd_request              ; BD6B 7ebc78

* ---- snd_enemy_touch: 소리 $1C = 명령 20. 적이 주인공을 붙잡은 순간($C53F 등)
snd_enemy_touch
        LDA    #$1C                     ; BD6E 861c     명령 20
        JMP    snd_request              ; BD70 7ebc78

* ---- snd_headbutt: 소리 $1D = 명령 0D. 박치기 동작($9197)과 데모의 같은 장면($6F7C)
snd_headbutt
        LDA    #$1D                     ; BD73 861d     명령 0D
        JMP    snd_request              ; BD75 7ebc78

* ---- snd_letter: 소리 $1E = 명령 13. 편지 글자가 채워질 때($8E17)와 남은 보너스를 더할 때($8EF9, $90E1)
snd_letter
        LDA    #$1E                     ; BD78 861e     명령 13
        JMP    snd_request              ; BD7A 7ebc78

* ---- snd_wide_door_close: 소리 $1F = 명령 02. 10번, 18번 문을 닫을 때($C323)
snd_wide_door_close
        LDA    #$1F                     ; BD7D 861f     명령 02
        JMP    snd_request              ; BD7F 7ebc78

* ---- snd_wide_door_open: 소리 $20 = 명령 04. 10번, 18번 문을 열 때($C326)
snd_wide_door_open
        LDA    #$20                     ; BD82 8620     명령 04
        JMP    snd_request              ; BD84 7ebc78

* ---- snd_door_bonus: 소리 $21 = 명령 16. 복도의 문에서 나온 인물이 5000점을 줄 때($A455)
snd_door_bonus
        LDA    #$21                     ; BD87 8621     명령 16
        JMP    snd_request              ; BD89 7ebc78

* ---- snd_door_trap: 소리 $22 = 명령 17. 복도의 문 뒤에서 무언가 튀어나올 때($A4F2)
snd_door_trap
        LDA    #$22                     ; BD8C 8622     명령 17
        JMP    snd_request              ; BD8E 7ebc78

* ---- snd_hall_throw: 소리 $23 = 명령 18. 복도의 인물이 물건을 던질 때($B992)
snd_hall_throw
        LDA    #$23                     ; BD91 8623     명령 18
        JMP    snd_request              ; BD93 7ebc78

* 소리 $24 = 명령 00, 29. 부르는 곳을 찾지 못했다.
snd_24_unused
        LDA    #$24                     ; BD96 8624     명령 00, 29
        JMP    snd_request              ; BD98 7ebc78

* ---- snd_name_done: 소리 $25 = 명령 3F. 이름 입력을 마쳤을 때 되풀이하던 음악(2A)을 끝내게 한다($6C05)
snd_name_done
        LDA    #$25                     ; BD9B 8625     명령 3F
        JMP    snd_request              ; BD9D 7ebc78

* ---- snd_secret_near: 소리 $26 = 명령 01. 방 4의 숨은 보너스 자리 앞에 섰을 때($942B)
snd_secret_near
        LDA    #$26                     ; BDA0 8626     명령 01
        JMP    snd_request              ; BDA2 7ebc78

* 소리 $27 = 명령 1B (snd_exit_open과 같은 명령). 부르는 곳을 찾지 못했다.
snd_27_unused
        LDA    #$27                     ; BDA5 8627     명령 1B
        JMP    snd_request              ; BDA7 7ebc78

* ---- snd_bgm_room6: 소리 $28 = 명령 00, 28. 방 6의 시작 곡
snd_bgm_room6
        LDA    #$28                     ; BDAA 8628     명령 00, 28
        JMP    snd_request              ; BDAC 7ebc78

* ---- snd_thrown_hit0: 소리 $29 = 명령 0A. 투척물이 맞을 때, 표 $F24D의 첫째 (방향 값 0)
snd_thrown_hit0
        LDA    #$29                     ; BDAF 8629     명령 0A
        JMP    snd_request              ; BDB1 7ebc78

* ---- snd_room_ready: 소리 $2A = 명령 1D. 방이 다 그려지고 시작을 알리는 글자를 낼 때($905B)
snd_room_ready
        LDA    #$2A                     ; BDB4 862a     명령 1D
        JMP    snd_request              ; BDB6 7ebc78

* ---- snd_pickup: 소리 $2B = 명령 15. 복도의 물건을 주웠을 때($9F6E)와 넓은 문 뒤의 물건을 얻었을 때($A5F9)
snd_pickup
        LDA    #$2B                     ; BDB9 862b     명령 15
        JMP    snd_request              ; BDBB 7ebc78

* ---- snd_garden_ambient: 소리 $2C = 명령 0B. 방 6에서 256프레임마다 되풀이($B217)
snd_garden_ambient
        LDA    #$2C                     ; BDBE 862c     명령 0B
        JMP    snd_request              ; BDC0 7ebc78
