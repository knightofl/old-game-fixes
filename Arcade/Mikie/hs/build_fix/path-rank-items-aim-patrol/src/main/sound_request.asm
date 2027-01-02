* sound_request.asm - $BC4A 부터

* ---- snd_request_always: 데모 중이라도 무조건 소리를 요청한다 (A = 소리 번호). 코인 소리만 쓴다
snd_request_always
        LDB    #$80                     ; BC4A c680     큐에는 $80 표시를 먼저
        BSR    snd_put                  ; BC4C 8d12     데모 여부를 묻지 않고 넣는다
        TFR    A,B                      ; BC4E 1f89     다음에 소리 번호를 넣는다
        BRA    snd_put                  ; BC50 200e

* ---- snd_request: 소리 A를 요청한다. 사운드 큐에 $80, 번호를 차례로 넣는다
* 데모(game_active = 0)에서는 DIP 스위치의 데모 소리가 켜져 있어야 들어간다. Y와 B가 바뀐다.
snd_request
        LDB    #$80                     ; BC52 c680     $80 = 다음 바이트가 소리 번호라는 표시
        BSR    snd_put_if_allowed       ; BC54 8d02     허락될 때만 넣는다
        TFR    A,B                      ; BC56 1f89     소리 번호

* ---- snd_put_if_allowed: 소리를 내도 될 때만 B를 큐에 넣는다
snd_put_if_allowed
        TST    <demo_sound              ; BC58 0d41     데모에도 소리를 내는 설정이면 통과
        BNE    snd_put                  ; BC5A 2604
        TST    <game_active             ; BC5C 0d20     게임 중인가
        BEQ    loc_BC72                 ; BC5E 2712     소리 없는 데모면 버린다

* ---- snd_put: B를 사운드 큐에 넣고 쓰기 위치를 한 칸 옮긴다
* 넘침 검사는 없다. 큐가 가득 차면 읽지 않은 요청을 덮어쓴다.
snd_put LDY    <sndq_wr                 ; BC60 109e16   쓰기 위치
        STB    ,Y+                      ; BC63 e7a0     한 바이트 쓰고 다음 칸
        CMPY   #$2ABF                   ; BC65 108c2abf 큐의 끝($2ABF)을 넘으면
        BLS    loc_BC6F                 ; BC69 2304
        LDY    #snd_queue               ; BC6B 108e2a80 처음으로 돌아간다
loc_BC6F
        STY    <sndq_wr                 ; BC6F 109f16   새 쓰기 위치
loc_BC72
        RTS                             ; BC72 39

* ---- snd_dispatch: IRQ마다 사운드 CPU에 명령을 최대 한 바이트 보낸다
* 큐에서 $80, 번호를 꺼내면 snd_seq_tbl에서 (snd_cmds 안의 시작 위치, 명령 수)를 찾아 이번 프레임부터 한 바이트씩 보낸다.
* $80이 아닌 값은 명령 바이트로 보고 그대로 보낸다.
snd_dispatch
        TST    <snd_seq_left            ; BC73 0de0     보내던 명령이 남아 있으면 이어서
        BNE    snd_send_next            ; BC75 2619
        BSR    snd_get                  ; BC77 8d2b     큐에서 한 바이트
        BCS    loc_BCA3                 ; BC79 2528     비어 있으면 끝
        CMPB   #$80                     ; BC7B c180     $80 표시인가
        BNE    snd_send                 ; BC7D 2619     아니면 그 값을 바로 명령으로
        BSR    snd_get                  ; BC7F 8d23     다음 바이트 = 소리 번호
        LSLB                            ; BC81 58       항목은 2바이트
        LDX    #snd_seq_tbl             ; BC82 8ef11f   A = 시작 위치, B = 명령 수
        LDD    B,X                      ; BC85 ec85     A = 시작 위치, B = 명령 수
        STB    <snd_seq_left            ; BC87 d7e0     남은 명령 수
        LDX    #snd_cmds                ; BC89 8ef177   명령 바이트 목록
        LEAX   A,X                      ; BC8C 3086     이 소리의 첫 명령
        STX    <snd_seq_ptr             ; BC8E 9fe1     보낼 위치
snd_send_next
        LDX    <snd_seq_ptr             ; BC90 9ee1     보낼 위치에서
        DEC    <snd_seq_left            ; BC92 0ae0     남은 수를 줄이고
        LDB    ,X+                      ; BC94 e680     한 바이트를 꺼낸다
        STX    <snd_seq_ptr             ; BC96 9fe1     다음 위치
snd_send
        STB    IO_SOUNDLATCH            ; BC98 f72400   명령 래치에 쓰고
        CLR    IO_SOUNDON               ; BC9B 7f2002   SOUNDON을 0에서 1로 바꿔
        LDB    #$01                     ; BC9E c601     래치를 1로 되돌린다
        STB    IO_SOUNDON               ; BCA0 f72002   사운드 CPU에 인터럽트를 건다
loc_BCA3
        RTS                             ; BCA3 39

* ---- snd_get: 사운드 큐에서 한 바이트를 B로 꺼낸다. 비어 있으면 C = 1
snd_get LDX    <sndq_rd                 ; BCA4 9e18     읽기 위치
        CMPX   <sndq_wr                 ; BCA6 9c16     쓰기 위치와 같으면 빈 큐
        BEQ    loc_BCB9                 ; BCA8 270f     읽을 것이 없다
        LDB    ,X+                      ; BCAA e680     한 바이트
        CMPX   #$2ABF                   ; BCAC 8c2abf   끝을 넘으면
        BLS    loc_BCB4                 ; BCAF 2303
        LDX    #snd_queue               ; BCB1 8e2a80   처음으로
loc_BCB4
        STX    <sndq_rd                 ; BCB4 9f18     새 읽기 위치
        ANDCC  #$FE                     ; BCB6 1cfe     C = 0: 꺼냈다
        RTS                             ; BCB8 39
loc_BCB9
        ORCC   #$01                     ; BCB9 1a01     C = 1: 비어 있다
        RTS                             ; BCBB 39

* ---- snd_stop: 소리 $00 = 명령 00 (모든 소리 정지)
* 이 아래의 루틴은 모두 번호를 A에 넣고 snd_request로 간다. 머리 주석의 명령 바이트는 snd_seq_tbl과 snd_cmds에서 찾은 것이다.
* 앞에 00이 붙은 소리는 먼저 모든 채널을 멈춘다. 방이 바뀔 때, 이름 입력이 끝날 때, 방 6을 나갈 때 등에 부른다.
snd_stop
        LDA    #$00                     ; BCBC 8600     명령 00
        JMP    snd_request              ; BCBE 7ebc52

* ---- snd_bgm_room0: 소리 $02 = 명령 00, 26. 방 0의 시작 곡 (방별 곡 표 $CFFF)
snd_bgm_room0
        LDA    #$02                     ; BCC1 8602     명령 00, 26
        JMP    snd_request              ; BCC3 7ebc52

* ---- snd_game_start: 소리 $03 = 명령 00, 2D. 게임을 시작해 첫 화면을 지운 뒤($6715)
snd_game_start
        LDA    #$03                     ; BCC6 8603     명령 00, 2D
        JMP    snd_request              ; BCC8 7ebc52

* ---- snd_coin: 소리 $01 = 명령 00, 2B. 게임 중이 아닐 때 코인을 넣으면($62EB). 데모 소리 설정과 상관없이 난다
snd_coin
        LDA    #$01                     ; BCCB 8601     명령 00, 2B
        JMP    snd_request_always       ; BCCD 7ebc4a   유일하게 snd_request_always를 쓴다

* ---- snd_push_student: 소리 $04 = 명령 0D. 방 0에서 옆 학생을 엉덩이로 밀 때마다($95BD), 데모에서 같은 동작을 할 때($6DFD)
snd_push_student
        LDA    #$04                     ; BCD0 8604     명령 0D
        JMP    snd_request              ; BCD2 7ebc52

* ---- snd_knock_away: 소리 $05 = 명령 0F. 학생이 의자에서 떨어질 때($96A5)
snd_knock_away
        LDA    #$05                     ; BCD5 8605     명령 0F
        JMP    snd_request              ; BCD7 7ebc52

* ---- snd_throw: 소리 $06 = 명령 07. 주인공이 물건을 던질 때($8900)와 적의 투척물이 나타날 때($B286)
snd_throw
        LDA    #$06                     ; BCDA 8606     명령 07
        JMP    snd_request              ; BCDC 7ebc52

* ---- snd_room_leave: 소리 $07 = 명령 2C. 방을 옮길 때 소리를 멈춘 뒤 내는 음악($68C7)
snd_room_leave
        LDA    #$07                     ; BCDF 8607     명령 2C
        JMP    snd_request              ; BCE1 7ebc52

* ---- snd_caught: 소리 $08 = 명령 1E. 붙잡혀 game_state 6으로 넘어갈 때($6870)
snd_caught
        LDA    #$08                     ; BCE4 8608     명령 1E
        JMP    snd_request              ; BCE6 7ebc52

* ---- snd_bgm_hall: 소리 $09 = 명령 00, 25. 방 1, 3(복도)의 시작 곡
snd_bgm_hall
        LDA    #$09                     ; BCE9 8609     명령 00, 25
        JMP    snd_request              ; BCEB 7ebc52

* ---- snd_bgm_room4: 소리 $0A = 명령 00, 24. 방 4의 시작 곡
snd_bgm_room4
        LDA    #$0A                     ; BCEE 860a     명령 00, 24
        JMP    snd_request              ; BCF0 7ebc52

* ---- snd_bgm_room5: 소리 $0B = 명령 00, 21. 방 5의 시작 곡
snd_bgm_room5
        LDA    #$0B                     ; BCF3 860b     명령 00, 21
        JMP    snd_request              ; BCF5 7ebc52

* ---- snd_thrown_hit2: 소리 $0C = 명령 09. 투척물이 벽 등에 맞을 때, 표 $F091의 둘째 (방향 값 2)
snd_thrown_hit2
        LDA    #$0C                     ; BCF8 860c     명령 09
        JMP    snd_request              ; BCFA 7ebc52

* ---- snd_door_open: 소리 $0D = 명령 05. 보통 문을 열 때($C229)
snd_door_open
        LDA    #$0D                     ; BCFD 860d     명령 05
        JMP    snd_request              ; BCFF 7ebc52

* ---- snd_door_hit: 소리 $0E = 명령 17. 문에 적이 맞았을 때($C204)
snd_door_hit
        LDA    #$0E                     ; BD02 860e     명령 17
        JMP    snd_request              ; BD04 7ebc52

* ---- snd_bgm_room2: 소리 $0F = 명령 00, 22. 방 2의 시작 곡
snd_bgm_room2
        LDA    #$0F                     ; BD07 860f     명령 00, 22
        JMP    snd_request              ; BD09 7ebc52

* ---- snd_thrown_hit4: 소리 $10 = 명령 08. 투척물이 맞을 때, 표 $F091의 셋째 (방향 값 4)
snd_thrown_hit4
        LDA    #$10                     ; BD0C 8610     명령 08
        JMP    snd_request              ; BD0E 7ebc52

* 소리 $11 = 명령 19. 부르는 곳을 찾지 못했다. mikie는 방에 오래 있을 때의 재촉 소리로 쓴다
snd_11_unused
        LDA    #$11                     ; BD11 8611     명령 19
        JMP    snd_request              ; BD13 7ebc52

* ---- snd_extra_life: 소리 $12 = 명령 1D. 점수로 잔기가 늘 때($9BBA)
snd_extra_life
        LDA    #$12                     ; BD16 8612     명령 1D
        JMP    snd_request              ; BD18 7ebc52

* ---- snd_player_down: 소리 $13 = 명령 18. 주인공이 튕겨 넘어질 때(문 뒤에서 튀어나온 것에 맞음 $A546, 방 2에서 춤추는 인물에 부딪힘 $C5C0)
snd_player_down
        LDA    #$13                     ; BD1B 8613     명령 18
        JMP    snd_request              ; BD1D 7ebc52

* ---- snd_miss: 소리 $14 = 명령 00, 27. 붙잡힌 뒤 잔기를 잃는 장면($69C8)
snd_miss
        LDA    #$14                     ; BD20 8614     명령 00, 27
        JMP    snd_request              ; BD22 7ebc52

* 소리 $15 = 명령 00, 23. 부르는 곳을 찾지 못했다. mikie는 엔딩의 자동차가 떠날 때 쓴다
snd_15_unused
        LDA    #$15                     ; BD25 8615     명령 00, 23
        JMP    snd_request              ; BD27 7ebc52

* ---- snd_name_entry: 소리 $16 = 명령 00, 2A. 순위표에 들어 이름을 입력할 때의 음악($6AFB)
snd_name_entry
        LDA    #$16                     ; BD2A 8616     명령 00, 2A
        JMP    snd_request              ; BD2C 7ebc52

* ---- snd_game_over: 소리 $17 = 명령 00, 2E. 잔기가 0이 되었을 때($6A21)
snd_game_over
        LDA    #$17                     ; BD2F 8617     명령 00, 2E
        JMP    snd_request              ; BD31 7ebc52

* ---- snd_door_close: 소리 $18 = 명령 03. 보통 문을 닫을 때($C226)
snd_door_close
        LDA    #$18                     ; BD34 8618     명령 03
        JMP    snd_request              ; BD36 7ebc52

* ---- snd_garden_done: 소리 $19 = 명령 00, 2F. 방 6을 끝내고 방 7로 갈 때($C048)
snd_garden_done
        LDA    #$19                     ; BD39 8619     명령 00, 2F
        JMP    snd_request              ; BD3B 7ebc52

* ---- snd_heart_out: 소리 $1A = 명령 06. 방 4의 물건이 부서져 하트가 나올 때($9352), 주운 하트가 글자 칸으로 날아갈 때($A6D8)
snd_heart_out
        LDA    #$1A                     ; BD3E 861a     명령 06
        JMP    snd_request              ; BD40 7ebc52

* ---- snd_exit_open: 소리 $1B = 명령 1A. 물건을 다 모아 출구가 열릴 때 한 번($8EAA)
snd_exit_open
        LDA    #$1B                     ; BD43 861b     명령 1A
        JMP    snd_request              ; BD45 7ebc52

* ---- snd_enemy_touch: 소리 $1C = 명령 1F. 적이 주인공을 붙잡은 순간($C438 등)
snd_enemy_touch
        LDA    #$1C                     ; BD48 861c     명령 1F
        JMP    snd_request              ; BD4A 7ebc52

* ---- snd_shout: 소리 $1D = 명령 0B. 고함 동작($9196)과 데모의 같은 장면($6F67)
snd_shout
        LDA    #$1D                     ; BD4D 861d     명령 0B
        JMP    snd_request              ; BD4F 7ebc52

* ---- snd_letter: 소리 $1E = 명령 11. 편지 글자가 채워질 때($8E0E)와 남은 보너스를 더할 때($8EF0, $90B6)
snd_letter
        LDA    #$1E                     ; BD52 861e     명령 11
        JMP    snd_request              ; BD54 7ebc52

* ---- snd_wide_door_close: 소리 $1F = 명령 02. 10번, 18번 문을 닫을 때($C21C)
snd_wide_door_close
        LDA    #$1F                     ; BD57 861f     명령 02
        JMP    snd_request              ; BD59 7ebc52

* ---- snd_wide_door_open: 소리 $20 = 명령 04. 10번, 18번 문을 열 때($C21F)
snd_wide_door_open
        LDA    #$20                     ; BD5C 8620     명령 04
        JMP    snd_request              ; BD5E 7ebc52

* ---- snd_door_bonus: 소리 $21 = 명령 14. 복도의 문에서 나온 인물이 5000점을 줄 때($A45A)
snd_door_bonus
        LDA    #$21                     ; BD61 8621     명령 14
        JMP    snd_request              ; BD63 7ebc52

* ---- snd_door_trap: 소리 $22 = 명령 15. 복도의 문 뒤에서 무언가 튀어나올 때($A4F7)
snd_door_trap
        LDA    #$22                     ; BD66 8622     명령 15
        JMP    snd_request              ; BD68 7ebc52

* ---- snd_hall_throw: 소리 $23 = 명령 16. 복도의 인물이 물건을 던질 때($B96C)
snd_hall_throw
        LDA    #$23                     ; BD6B 8623     명령 16
        JMP    snd_request              ; BD6D 7ebc52

* 소리 $24 = 명령 00, 29. 부르는 곳을 찾지 못했다.
snd_24_unused
        LDA    #$24                     ; BD70 8624     명령 00, 29
        JMP    snd_request              ; BD72 7ebc52

* ---- snd_name_done: 소리 $25 = 명령 3F. 이름 입력을 마쳤을 때 되풀이하던 음악(2A)을 끝내게 한다($6BF0)
snd_name_done
        LDA    #$25                     ; BD75 8625     명령 3F
        JMP    snd_request              ; BD77 7ebc52

* ---- snd_secret_near: 소리 $26 = 명령 01. 방 4의 숨은 보너스 자리 앞에 섰을 때($943F)
snd_secret_near
        LDA    #$26                     ; BD7A 8626     명령 01
        JMP    snd_request              ; BD7C 7ebc52

* 소리 $27 = 명령 1B (snd_exit_open과 같은 명령). 부르는 곳을 찾지 못했다.
snd_27_unused
        LDA    #$27                     ; BD7F 8627     명령 1B
        JMP    snd_request              ; BD81 7ebc52

* ---- snd_bgm_room6: 소리 $28 = 명령 00, 28. 방 6의 시작 곡
snd_bgm_room6
        LDA    #$28                     ; BD84 8628     명령 00, 28
        JMP    snd_request              ; BD86 7ebc52

* ---- snd_thrown_hit0: 소리 $29 = 명령 0A. 투척물이 맞을 때, 표 $F091의 첫째 (방향 값 0)
snd_thrown_hit0
        LDA    #$29                     ; BD89 8629     명령 0A
        JMP    snd_request              ; BD8B 7ebc52

* 소리 $2A = 명령 00, 1C. 부르는 곳을 찾지 못했다. mikie는 방을 시작할 때 쓴다
snd_2a_unused
        LDA    #$2A                     ; BD8E 862a     명령 00, 1C
        JMP    snd_request              ; BD90 7ebc52

* ---- snd_pickup: 소리 $2B = 명령 13. 복도의 물건을 주웠을 때($9F73)와 넓은 문 뒤의 물건을 얻었을 때($A5FE)
snd_pickup
        LDA    #$2B                     ; BD93 862b     명령 13
        JMP    snd_request              ; BD95 7ebc52
