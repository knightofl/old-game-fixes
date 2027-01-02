; 아케이드 ROM의 자료(원본: src/main/data_messages.asm). 내용도 주소도 아케이드 그대로다. 워드는 상위 바이트가 먼저(.dbyt). -> 이름 = 가리키는 표나 루틴

        .segment "ARC_LOW"

; data_messages.asm - $D1FE 부터

; ---- plain_msg_table: 작업 1(task_print_msg)이 쓰는 메시지 13개의 포인터
; 메시지 형식: 화면 위치 2바이트, 글자들. 글자 - $30이 타일 번호이고 $40은 빈칸, 0은 건너뛰기, $2F는 새 위치, $3F는 끝.
; 대문자는 ASCII와 같다. 색은 메시지에 없고 작업 2로 정한 text_color를 쓴다.
plain_msg_table:
        .dbyt $D218                      ; D1FE  -> msg_player_one
        .dbyt $D225                      ; D200  -> msg_player_two
        .dbyt $D232                      ; D202  -> msg_game_over
        .dbyt $D23F                      ; D204  -> msg_press_start
        .dbyt $D24D                      ; D206  -> msg_one_only
        .dbyt $D25F                      ; D208  -> msg_one_or_two
        .dbyt $D274                      ; D20A  -> msg_deposit_coin
        .dbyt $D28A                      ; D20C  -> msg_open_logo
        .dbyt $D29F                      ; D20E  -> msg_ram_check
        .dbyt $D2BF                      ; D210  -> msg_rom_check5
        .dbyt $D2FD                      ; D212  -> msg_copyright
        .dbyt $D30D                      ; D214  -> msg_start
        .dbyt $D315                      ; D216  -> msg_rom_check3
msg_player_one:
        .dbyt $3D70                      ; D218  화면 위치
        .byte $50,$4C,$41,$59,$45,$52,$40,$4F,$4E,$45,$3F ; D21A  글자: 'PLAYER ONE'
msg_player_two:
        .dbyt $3D70                      ; D225  화면 위치
        .byte $50,$4C,$41,$59,$45,$52,$40,$54,$57,$4F,$3F ; D227  글자: 'PLAYER TWO'
msg_game_over:
        .dbyt $3D72                      ; D232  화면 위치
        .byte $47,$41,$4D,$45,$40,$40,$4F,$56,$45,$52,$3F ; D234  글자: 'GAME  OVER'
msg_press_start:
        .dbyt $3D71                      ; D23F  화면 위치
        .byte $50,$52,$45,$53,$53,$40,$53,$54,$41,$52,$54,$3F ; D241  글자: 'PRESS START'
msg_one_only:
        .dbyt $3D2F                      ; D24D  화면 위치
        .byte $4F,$4E,$45,$40,$50,$4C,$41,$59,$45,$52,$40,$4F,$4E,$4C,$59,$3F ; D24F  글자: 'ONE PLAYER ONLY'
msg_one_or_two:
        .dbyt $3D0F                      ; D25F  화면 위치
        .byte $4F,$4E,$45,$40,$4F,$52,$40,$54,$57,$4F,$40,$50,$4C,$41,$59,$45,$52,$53,$3F ; D261  글자: 'ONE OR TWO PLAYERS'
msg_deposit_coin:
        .dbyt $3D0E                      ; D274  화면 위치
        .byte $50,$4C,$45,$41,$53,$45,$40,$44,$45,$50,$4F,$53,$49,$54,$40,$43,$4F,$49,$4E,$3F ; D276  글자: 'PLEASE DEPOSIT COIN'

; 오프닝에서 쓰는 두 줄짜리 그림 글자 (타일 $56, $57, $84와 $66-$6D). 글자 모양은 미확인
msg_open_logo:
        .dbyt $3D85                      ; D28A  화면 위치
        .byte $86,$87                    ; D28C  글자: '··    ·'
        .byte $40,$40,$40,$40            ; D28E
        .byte $B4                        ; D292
        .byte $2F                        ; D293
        .dbyt $3D84                      ; D294  화면 위치
        .byte $96,$97,$98,$99,$9A,$9B,$9C,$9D ; D296  글자: '········'
        .byte $3F                        ; D29E
msg_ram_check:
        .dbyt $3D76                      ; D29F  화면 위치
        .byte $52,$41,$4D,$40,$43,$48,$45,$43,$4B,$2F ; D2A1  글자: 'RAM CHECK'
        .dbyt $3D94                      ; D2AB  화면 위치
        .byte $52,$41,$4D,$31,$40,$4F,$4B,$2F ; D2AD  글자: 'RAM1 OK'
        .dbyt $3D92                      ; D2B5  화면 위치
        .byte $52,$41,$4D,$32,$40,$4F,$4B,$3F ; D2B7  글자: 'RAM2 OK'
msg_rom_check5:
        .dbyt $3D76                      ; D2BF  화면 위치
        .byte $52,$4F,$4D,$40,$43,$48,$45,$43,$4B,$2F ; D2C1  글자: 'ROM CHECK'
        .dbyt $3D94                      ; D2CB  화면 위치
        .byte $31,$31,$43,$40,$40,$4F,$4B,$2F ; D2CD  글자: '11C  OK'
        .dbyt $3D92                      ; D2D5  화면 위치
        .byte $31,$31,$44,$40,$40,$4F,$4B,$2F ; D2D7  글자: '11D  OK'
        .dbyt $3D90                      ; D2DF  화면 위치
        .byte $31,$32,$41,$40,$40,$4F,$4B,$2F ; D2E1  글자: '12A  OK'
        .dbyt $3D8E                      ; D2E9  화면 위치
        .byte $31,$32,$43,$40,$40,$4F,$4B,$2F ; D2EB  글자: '12C  OK'
        .dbyt $3D8C                      ; D2F3  화면 위치
        .byte $31,$32,$44,$40,$40,$4F,$4B,$3F ; D2F5  글자: '12D  OK'

; 저작권 표시. ':'의 타일 $0A는 (C) 기호로 보인다. "KONAMI" 부분은 $6086과 $92BE가 직접 읽어 복제 방지 검사에 쓴다.
msg_copyright:
        .dbyt $3D22                      ; D2FD  화면 위치
        .byte $3A,$40,$4B,$4F,$4E,$41,$4D,$49,$40,$31,$39,$38,$34,$3F ; D2FF  글자: ': KONAMI 1984'
msg_start:
        .dbyt $3DB2                      ; D30D  화면 위치
        .byte $53,$54,$41,$52,$54,$3F    ; D30F  글자: 'START'

; ROM 세 개(11C, 12A, 12D)만 표시하는 판. $D2BF에는 다섯 개가 있다
msg_rom_check3:
        .dbyt $3D76                      ; D315  화면 위치
        .byte $52,$4F,$4D,$40,$43,$48,$45,$43,$4B,$2F ; D317  글자: 'ROM CHECK'
        .dbyt $3D94                      ; D321  화면 위치
        .byte $31,$31,$43,$40,$40,$4F,$4B,$2F ; D323  글자: '11C  OK'
        .dbyt $3D92                      ; D32B  화면 위치
        .byte $31,$32,$41,$40,$40,$4F,$4B,$2F ; D32D  글자: '12A  OK'
        .dbyt $3D90                      ; D335  화면 위치
        .byte $31,$32,$44,$40,$40,$4F,$4B,$3F ; D337  글자: '12D  OK'

; ---- score_ptrs: 작업 4의 점수값 포인터 12개. 각각 4바이트 BCD 값의 끝 바로 뒤를 가리킨다
; 0번만 RAM($29F4-$29F7의 값)이고, 나머지는 바로 아래 표의 값이다.
score_ptrs:
        .dbyt $29F8                      ; D33F  -> msg_score_ram  0: RAM에 만들어 둔 점수
        .dbyt $D35B                      ; D341  -> score_200_end  1: 200점
        .dbyt $D35F                      ; D343  -> score_400_end  2: 400점
        .dbyt $D363                      ; D345  -> score_600_end  3: 600점
        .dbyt $D367                      ; D347  -> score_800_end  4: 800점
        .dbyt $D36B                      ; D349  -> score_1000_end  5: 1000점
        .dbyt $D36F                      ; D34B  -> score_1200_end  6: 1200점
        .dbyt $D373                      ; D34D  -> score_1500_end  7: 1500점
        .dbyt $D377                      ; D34F  -> score_5000_end  8: 5000점
        .dbyt $D37B                      ; D351  -> score_2000_end  9: 2000점
        .dbyt $D37F                      ; D353  -> score_3000_end  $0A: 3000점
        .dbyt $D383                      ; D355  -> clear_score_tbl  $0B: 100점

; ---- score_values: 더할 점수, BCD 4바이트씩 11개
score_values:
        .byte $00,$00,$02,$00            ; D357  200점
score_200_end:
        .byte $00,$00,$04,$00            ; D35B  400점
score_400_end:
        .byte $00,$00,$06,$00            ; D35F  600점
score_600_end:
        .byte $00,$00,$08,$00            ; D363  800점
score_800_end:
        .byte $00,$00,$10,$00            ; D367  1000점
score_1000_end:
        .byte $00,$00,$12,$00            ; D36B  1200점
score_1200_end:
        .byte $00,$00,$15,$00            ; D36F  1500점
score_1500_end:
        .byte $00,$00,$50,$00            ; D373  5000점
score_5000_end:
        .byte $00,$00,$20,$00            ; D377  2000점
score_2000_end:
        .byte $00,$00,$30,$00            ; D37B  3000점
score_3000_end:
        .byte $00,$00,$01,$00            ; D37F  100점

; ---- clear_score_tbl: 작업 5의 인자(0-3)별 루틴
clear_score_tbl:
        .dbyt $7211                      ; D383  -> clear_all_scores  0: 모두
        .dbyt $71F4                      ; D385  -> clear_score_1p  1: 1P
        .dbyt $7200                      ; D387  -> clear_score_2p  2: 2P
        .dbyt $720C                      ; D389  -> clear_hiscore  3: 최고 점수

; ---- pow2_bcd: 2의 거듭제곱(1-32768)을 BCD 3바이트로 적은 표. add_bit_value가 비트 번호로 찾는다
pow2_bcd:
        .byte $00,$00,$01                ; D38B  1
        .byte $00,$00,$02                ; D38E  2
        .byte $00,$00,$04                ; D391  4
        .byte $00,$00,$08                ; D394  8
        .byte $00,$00,$16                ; D397  16
        .byte $00,$00,$32                ; D39A  32
        .byte $00,$00,$64                ; D39D  64
        .byte $00,$01,$28                ; D3A0  128
        .byte $00,$02,$56                ; D3A3  256
        .byte $00,$05,$12                ; D3A6  512
        .byte $00,$10,$24                ; D3A9  1024
        .byte $00,$20,$48                ; D3AC  2048
        .byte $00,$40,$96                ; D3AF  4096
        .byte $00,$81,$92                ; D3B2  8192
        .byte $01,$63,$84                ; D3B5  16384
        .byte $03,$27,$68                ; D3B8  32768

; ---- color_msg_table: task_print_color_msg가 쓰는 색 있는 메시지 17개의 포인터
; 형식은 plain_msg_table과 같지만 화면 위치마다 색 속성 1바이트가 따라온다. $0A-$10은 방 번호 0-6의 이름이다.
; 3번은 순위 머리글(1번)의 셋째 줄 "3RD"부터를 가리킨다(쓰는 곳은 찾지 못함).
color_msg_table:
        .dbyt $D3DD                      ; D3BB  -> cmsg_credit
        .dbyt $D3E7                      ; D3BD  -> cmsg_rank_labels
        .dbyt $D425                      ; D3BF  -> cmsg_step
        .dbyt $D3F5                      ; D3C1  -> cmsg_rank_from3
        .dbyt $D42E                      ; D3C3  -> cmsg_free_play
        .dbyt $D43B                      ; D3C5  -> cmsg_ranking
        .dbyt $D583                      ; D3C7  -> cmsg_bonus_first
        .dbyt $D565                      ; D3C9  -> cmsg_bonus_every
        .dbyt $D44D                      ; D3CB  -> cmsg_perfect
        .dbyt $D46C                      ; D3CD  -> cmsg_bonus
        .dbyt $D475                      ; D3CF  -> cmsg_room0
        .dbyt $D487                      ; D3D1  -> cmsg_room1
        .dbyt $D499                      ; D3D3  -> cmsg_room2
        .dbyt $D4AC                      ; D3D5  -> cmsg_room3
        .dbyt $D4BE                      ; D3D7  -> cmsg_room4
        .dbyt $D4D1                      ; D3D9  -> cmsg_room5
        .dbyt $D4E4                      ; D3DB  -> cmsg_room6
cmsg_credit:
        .dbyt $3E60                      ; D3DD  화면 위치
        .byte $C1                        ; D3DF  색 속성
        .byte $43,$52,$45,$44,$49,$54,$3F ; D3E0  글자: 'CREDIT'

; 순위 화면의 등수 다섯 줄과 "RANK NAME STEP SCORE"
cmsg_rank_labels:
        .dbyt $3CED                      ; D3E7  화면 위치
        .byte $C7                        ; D3E9  색 속성
        .byte $31,$53,$54,$2F            ; D3EA  글자: '1ST'
        .dbyt $3CEB                      ; D3EE  화면 위치
        .byte $CD                        ; D3F0  색 속성
        .byte $32,$4E,$44,$2F            ; D3F1  글자: '2ND'
cmsg_rank_from3:
        .dbyt $3CE9                      ; D3F5  화면 위치
        .byte $CA                        ; D3F7  색 속성
        .byte $33,$52,$44,$2F            ; D3F8  글자: '3RD'
        .dbyt $3CE7                      ; D3FC  화면 위치
        .byte $C8                        ; D3FE  색 속성
        .byte $34,$54,$48,$2F            ; D3FF  글자: '4TH'
        .dbyt $3CE5                      ; D403  화면 위치
        .byte $C4                        ; D405  색 속성
        .byte $35,$54,$48,$2F            ; D406  글자: '5TH'
        .dbyt $3CCF                      ; D40A  화면 위치
        .byte $C6                        ; D40C  색 속성
        .byte $52,$41,$4E,$4B,$40,$4E,$41,$4D,$45,$40,$40,$53,$54,$45,$50,$40,$40,$53,$43,$4F,$52,$45,$40,$3F ; D40D  글자: 'RANK NAME  STEP  SCORE '
cmsg_step:
        .dbyt $3EDE                      ; D425  화면 위치
        .byte $CF                        ; D427  색 속성
        .byte $53,$54,$45,$50,$3F        ; D428  글자: 'STEP'
task7_invalid:
        .byte $3F                        ; D42D

; 작업 표($CFBD)의 7번이 이 메시지 바로 앞 바이트($D42D)를 가리킨다. 명령이 아니므로 작업 7은 쓸 수 없는 빈 번호로 보인다
cmsg_free_play:
        .dbyt $3E80                      ; D42E  화면 위치
        .byte $C1                        ; D430  색 속성
        .byte $46,$52,$45,$45,$40,$50,$4C,$41,$59,$3F ; D431  글자: 'FREE PLAY'
cmsg_ranking:
        .dbyt $3D51                      ; D43B  화면 위치
        .byte $CF                        ; D43D  색 속성
        .byte $53,$43,$4F,$52,$45,$40,$40,$52,$41,$4E,$4B,$49,$4E,$47,$3F ; D43E  글자: 'SCORE  RANKING'
cmsg_perfect:
        .dbyt $3D75                      ; D44D  화면 위치
        .byte $02                        ; D44F  색 속성
        .byte $50,$45,$52,$46,$45,$43,$54,$2F ; D450  글자: 'PERFECT'
        .dbyt $3D33                      ; D458  화면 위치
        .byte $C4                        ; D45A  색 속성
        .byte $42,$4F,$4E,$55,$53,$40,$40,$40,$40,$40,$40,$40,$40,$50,$54,$53,$3F ; D45B  글자: 'BONUS        PTS'
cmsg_bonus:
        .dbyt $3D73                      ; D46C  화면 위치
        .byte $C2                        ; D46E  색 속성
        .byte $42,$4F,$4E,$55,$53,$3F    ; D46F  글자: 'BONUS'

; 방 이름. 0번은 "CLASS"로 보이는 그림 글자와 "ROOM"이다
cmsg_room0:
        .dbyt $3EFD                      ; D475  화면 위치
        .byte $CF                        ; D477  색 속성
        .byte $B2,$B3,$C3,$E9,$04,$06    ; D478  글자: '······'
        .byte $2F                        ; D47E
        .dbyt $3F3C                      ; D47F  화면 위치
        .byte $CF                        ; D481  색 속성
        .byte $52,$4F,$4F,$4D,$3F        ; D482  글자: 'ROOM'
cmsg_room1:
        .dbyt $3EFD                      ; D487  화면 위치
        .byte $CF                        ; D489  색 속성
        .byte $48,$41,$4C,$4C,$5B,$2F    ; D48A  글자: 'HALL·'
        .dbyt $3F3C                      ; D490  화면 위치
        .byte $CF                        ; D492  색 속성
        .byte $57,$41,$59,$40,$31,$3F    ; D493  글자: 'WAY 1'
cmsg_room2:
        .dbyt $3EFD                      ; D499  화면 위치
        .byte $CF                        ; D49B  색 속성
        .byte $44,$41,$4E,$43,$45,$2F    ; D49C  글자: 'DANCE'
        .dbyt $3F1C                      ; D4A2  화면 위치
        .byte $CF                        ; D4A4  색 속성
        .byte $53,$54,$55,$44,$49,$4F,$3F ; D4A5  글자: 'STUDIO'
cmsg_room3:
        .dbyt $3EFD                      ; D4AC  화면 위치
        .byte $CF                        ; D4AE  색 속성
        .byte $48,$41,$4C,$4C,$5B,$2F    ; D4AF  글자: 'HALL·'
        .dbyt $3F3C                      ; D4B5  화면 위치
        .byte $CF                        ; D4B7  색 속성
        .byte $57,$41,$59,$40,$32,$3F    ; D4B8  글자: 'WAY 2'
cmsg_room4:
        .dbyt $3EFD                      ; D4BE  화면 위치
        .byte $CF                        ; D4C0  색 속성
        .byte $4C,$4F,$43,$4B,$45,$52,$5B,$2F ; D4C1  글자: 'LOCKER·'
        .dbyt $3F3C                      ; D4C9  화면 위치
        .byte $CF                        ; D4CB  색 속성
        .byte $52,$4F,$4F,$4D,$3F        ; D4CC  글자: 'ROOM'
cmsg_room5:
        .dbyt $3EFD                      ; D4D1  화면 위치
        .byte $CF                        ; D4D3  색 속성
        .byte $52,$45,$53,$54,$41,$55,$5B,$2F ; D4D4  글자: 'RESTAU·'
        .dbyt $3F3C                      ; D4DC  화면 위치
        .byte $CF                        ; D4DE  색 속성
        .byte $52,$41,$4E,$54,$3F        ; D4DF  글자: 'RANT'
cmsg_room6:
        .dbyt $3EFD                      ; D4E4  화면 위치
        .byte $CF                        ; D4E6  색 속성
        .byte $47,$41,$52,$44,$45,$4E,$3F ; D4E7  글자: 'GARDEN'

; ---- blk_frame_sides: draw_block_pair의 블록 설명. 아래 다섯 개가 같은 형식이다
; 세로 칸 수, 글자 열 수, 왼쪽 증분, 오른쪽 증분(부호 있음), 왼쪽 시작 VRAM(2), 오른쪽 시작 VRAM(2)
; 증분은 한 열을 쓴 뒤 다음 열 처음으로 가는 값이다: 왼쪽은 $20 - 세로 칸 수, 오른쪽은 -$20 - 세로 칸 수.
blk_frame_sides:
        .byte $1C,$04,$04,$C4,$3C,$40,$3F,$A0 ; D4EE  바깥 틀: 양쪽 끝 4열씩, 세로 28칸

; 바깥 틀의 위쪽: 그 안쪽 4열의 위 6칸
blk_frame_top:
        .byte $06,$04,$1A,$DA,$3C,$D6,$3F,$36 ; D4F6  세로 6칸 x 4열

; 방 안쪽의 옆부분: 틀 위쪽 바로 아래의 22칸
blk_inside_sides:
        .byte $16,$04,$0A,$CA,$3C,$C0,$3F,$20 ; D4FE  세로 22칸 x 4열

; 방 안쪽의 가운데: 양쪽 6열씩, 세로 28칸
blk_inside_mid:
        .byte $1C,$06,$04,$C4,$3D,$40,$3E,$A0 ; D506  세로 28칸 x 6열

; 복도: 왼쪽과 오른쪽이 같은 자리라서 화면 전체를 그대로 한 번 그리는 셈이다
blk_hallway:
        .byte $1C,$1C,$04,$04,$3C,$40,$3C,$40 ; D50E  세로 28칸 x 28열

; ---- class_board_tiles: 교실 앞쪽 판에 얹는 그림, 세로 2칸 x 6열 ($744B가 읽는다)
class_board_tiles:
        .byte $A6,$85                    ; D516
        .byte $A7,$94                    ; D518
        .byte $A8,$95                    ; D51A
        .byte $AA,$96                    ; D51C
        .byte $B6,$97                    ; D51E
        .byte $B7,$99                    ; D520

; ---- locker_item_first: 사물함실 물건의 타일 2x2. 처음 방문
locker_item_first:
        .byte $59,$39                    ; D522  왼쪽 열 (아래, 위)
        .byte $59,$3A                    ; D524  오른쪽 열

; 두 번째 방문부터 (좌우 대칭)
locker_item_later:
        .byte $59,$5A                    ; D526
        .byte $59,$5A                    ; D528

; 사물함실 물건의 색 2x2. 처음 방문
locker_color_first:
        .byte $C0,$C0                    ; D52A
        .byte $40,$C0                    ; D52C  아래 칸만 뒤집는다

; 두 번째 방문부터. 오른쪽 열은 왼쪽 열을 뒤집은 것
locker_color_later:
        .byte $C0,$C0                    ; D52E
        .byte $40,$40                    ; D530

; ---- diner_item_first: 식당 물건의 타일 2x2. 처음 방문
diner_item_first:
        .byte $3C,$4C                    ; D532
        .byte $3C,$4C                    ; D534

; 두 번째 방문부터
diner_item_later:
        .byte $3C,$3B                    ; D536
        .byte $3C,$3B                    ; D538

; 식당 물건의 색 2x2. 오른쪽 열은 왼쪽 열을 뒤집은 것
diner_item_colors:
        .byte $C0,$C0                    ; D53A
        .byte $40,$40                    ; D53C

; ---- room_data_ptrs: 방 번호별 안쪽 타일 데이터의 주소 ($7419, $753E)
room_data_ptrs:
        .dbyt $E448                      ; D53E  -> room0_tiles  0 교실
        .dbyt $E548                      ; D540  -> room1_tiles  1 복도 1
        .dbyt $E858                      ; D542  -> room2_tiles  2 댄스 교실
        .dbyt $E958                      ; D544  -> room3_tiles  3 복도 2
        .dbyt $EC68                      ; D546  -> room4_tiles  4 사물함실
        .dbyt $ED68                      ; D548  -> room5_tiles  5 식당
        .dbyt $EE68                      ; D54A  -> room6_tiles  6 정원

; ---- rank_rows: 순위표 다섯 줄. 순위 항목 주소(2), 이름을 쓸 화면 위치(2), 색(1)
rank_rows:
        .byte $2A,$00,$3D,$8D,$C7        ; D54C  1등: $2A00
        .byte $2A,$09,$3D,$8B,$CD        ; D551  2등: $2A09
        .byte $2A,$12,$3D,$89,$CA        ; D556  3등: $2A12
        .byte $2A,$1B,$3D,$87,$C8        ; D55B  4등: $2A1B
        .byte $2A,$24,$3D,$85,$C4        ; D560  5등: $2A24

; 추가 마이키 안내 (color_msg_table의 7번). $2F로 끝나서 아래 6번까지 이어서 표시된다
; 글자 0이 이어지는 여덟 칸은 숫자 자리다. $76DF는 맨 앞의 화면 위치도 읽어 쓴다.
cmsg_bonus_every:
        .dbyt $3C68                      ; D565  화면 위치
        .byte $C8                        ; D567  색 속성
        .byte $41,$4E,$44,$40,$42,$4F,$4E,$55,$53,$40,$45,$56,$45,$52,$59 ; D568  글자: 'AND BONUS EVERY        PTS'
        .byte $00,$00,$00,$00,$00,$00,$00,$00 ; D577
        .byte $50,$54,$53,$2F            ; D57F

; 첫 추가 마이키 안내 (color_msg_table의 6번). $76AB와 $76C8은 맨 앞의 화면 위치도 읽어 쓴다
cmsg_bonus_first:
        .dbyt $3C6B                      ; D583  화면 위치
        .byte $CF                        ; D585  색 속성
        .byte $31,$53,$54,$40,$42,$4F,$4E,$55,$53,$40,$41,$46,$54,$45,$52 ; D586  글자: '1ST BONUS AFTER        PTS'
        .byte $00,$00,$00,$00,$00,$00,$00,$00 ; D595
        .byte $50,$54,$53,$3F            ; D59D

; ---- room_init_tbl: 방 번호별 객체 배치 루틴 (init_room_objects가 읽는다)
room_init_tbl:
        .dbyt $77C0                      ; D5A1  -> room0_init  0 교실
        .dbyt $787B                      ; D5A3  -> room1_init  1 복도 1
        .dbyt $78D1                      ; D5A5  -> room2_init  2 댄스 교실
        .dbyt $78FB                      ; D5A7  -> room3_init  3 복도 2
        .dbyt $7921                      ; D5A9  -> room4_init  4 사물함실
        .dbyt $799E                      ; D5AB  -> room5_init  5 식당
        .dbyt $7A1D                      ; D5AD  -> room6_init  6 정원
