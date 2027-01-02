; 아케이드 ROM의 자료(원본: src/main/data_anim.asm). 내용도 주소도 아케이드 그대로다. 워드는 상위 바이트가 먼저(.dbyt). -> 이름 = 가리키는 표나 루틴

        .segment "ARC_LOW"

; data_anim.asm - $DD71 부터

; ---- anim_player: 주인공 애니메이션 (인물 종류 0)
; 0 오른쪽, 1 아래, 2 왼쪽, 3 위로 걷기. $D9BB 표와 주인공 이동 루틴들이 쓴다.
; 5 = 자리에 앉은 모습($7FF3에서 anim_player_sit의 1번으로 부른다).
; 7, 8 = 잡혀서 쓰러지는 모습($8A0F에서 anim_player_caught의 0, 1번으로 부른다). 둘은 좌우로 뒤집은 것.
; 4, 6은 두 동작 뒤 마지막 모습으로 오래 멈춘다. 이 번호로 부르는 곳은 찾지 못했다.
anim_player:
        .dbyt $DD95                      ; DD71  -> anim_player_right
        .dbyt $DDA7                      ; DD73  -> anim_player_down
        .dbyt $DDB9                      ; DD75  -> anim_player_left
        .dbyt $DD83                      ; DD77  -> anim_player_up
anim_player_sit:
        .dbyt $DDE3                      ; DD79  -> anim_player_pose_4
        .dbyt $DDCB                      ; DD7B  -> anim_player_seated
        .dbyt $DDD5                      ; DD7D  -> anim_player_pose_6
anim_player_caught:
        .dbyt $DDF1                      ; DD7F  -> anim_player_fall_a
        .dbyt $DDFB                      ; DD81  -> anim_player_fall_b
anim_player_up:
        .byte $3E,$30,$36,$04            ; DD83  타일 3E/36, 속성 30, 4프레임
        .byte $3F,$10,$37,$04            ; DD87  타일 3F/37, 속성 10, 4프레임
        .byte $3E,$30,$36,$04            ; DD8B  타일 3E/36, 속성 30, 4프레임
        .byte $3F,$30,$37,$84            ; DD8F  타일 3F/37, 속성 30, 4프레임
        .dbyt $DD83                      ; DD93  -> anim_player_up  다음 프레임
anim_player_right:
        .byte $3B,$10,$33,$06            ; DD95  타일 3B/33, 속성 10, 6프레임
        .byte $2B,$10,$23,$06            ; DD99  타일 2B/23, 속성 10, 6프레임
        .byte $3B,$10,$33,$06            ; DD9D  타일 3B/33, 속성 10, 6프레임
        .byte $2C,$10,$24,$86            ; DDA1  타일 2C/24, 속성 10, 6프레임
        .dbyt $DD95                      ; DDA5  -> anim_player_right  다음 프레임
anim_player_down:
        .byte $2E,$30,$26,$04            ; DDA7  타일 2E/26, 속성 30, 4프레임
        .byte $2F,$30,$27,$04            ; DDAB  타일 2F/27, 속성 30, 4프레임
        .byte $2E,$30,$26,$04            ; DDAF  타일 2E/26, 속성 30, 4프레임
        .byte $2F,$10,$27,$84            ; DDB3  타일 2F/27, 속성 10, 4프레임
        .dbyt $DDA7                      ; DDB7  -> anim_player_down  다음 프레임
anim_player_left:
        .byte $3B,$30,$33,$06            ; DDB9  타일 3B/33, 속성 30, 6프레임
        .byte $2B,$30,$23,$06            ; DDBD  타일 2B/23, 속성 30, 6프레임
        .byte $3B,$30,$33,$06            ; DDC1  타일 3B/33, 속성 30, 6프레임
        .byte $2C,$30,$24,$86            ; DDC5  타일 2C/24, 속성 30, 6프레임
        .dbyt $DDB9                      ; DDC9  -> anim_player_left  다음 프레임
anim_player_seated:
        .byte $5A,$30,$52,$0F            ; DDCB  타일 5A/52, 속성 30, 15프레임
        .byte $5A,$30,$53,$8F            ; DDCF  타일 5A/53, 속성 30, 15프레임
        .dbyt $DDCB                      ; DDD3  -> anim_player_seated  다음 프레임
anim_player_pose_6:
        .byte $28,$10,$20,$02            ; DDD5  타일 28/20, 속성 10, 2프레임
        .byte $29,$10,$21,$06            ; DDD9  타일 29/21, 속성 10, 6프레임
        .byte $28,$10,$20,$FF            ; DDDD  타일 28/20, 속성 10, 127프레임
        .dbyt $DDD5                      ; DDE1  -> anim_player_pose_6  다음 프레임
anim_player_pose_4:
        .byte $28,$30,$20,$02            ; DDE3  타일 28/20, 속성 30, 2프레임
        .byte $29,$30,$21,$06            ; DDE7  타일 29/21, 속성 30, 6프레임
        .byte $28,$30,$20,$FF            ; DDEB  타일 28/20, 속성 30, 127프레임
        .dbyt $DDE3                      ; DDEF  -> anim_player_pose_4  다음 프레임
anim_player_fall_a:
        .byte $51,$30,$50,$06            ; DDF1  타일 51/50, 속성 30, 6프레임
        .byte $59,$30,$58,$86            ; DDF5  타일 59/58, 속성 30, 6프레임
        .dbyt $DDF1                      ; DDF9  -> anim_player_fall_a  다음 프레임
anim_player_fall_b:
        .byte $51,$10,$50,$06            ; DDFB  타일 51/50, 속성 10, 6프레임
        .byte $59,$10,$58,$86            ; DDFF  타일 59/58, 속성 10, 6프레임
        .dbyt $DDFB                      ; DE03  -> anim_player_fall_b  다음 프레임
        .byte $28,$10,$20,$02,$29,$10,$21,$86,$DE,$05 ; DE05

; ---- anim_unused_DE0F: 참조하는 곳을 찾지 못한 표
; 0과 2는 주인공의 오른쪽/왼쪽 걷기와 같은 프레임, 1과 3은 위쪽 타일이 0인 별도 모습이다.
anim_unused_DE0F:
        .dbyt $DD95                      ; DE0F  -> anim_player_right
        .dbyt $DE17                      ; DE11  -> anim_unused_DE17
        .dbyt $DDB9                      ; DE13  -> anim_player_left
        .dbyt $DE29                      ; DE15  -> anim_unused_DE29
anim_unused_DE17:
        .byte $0B,$0C,$00,$05            ; DE17  타일 0B/00, 속성 0C, 5프레임
        .byte $0C,$0C,$00,$05            ; DE1B  타일 0C/00, 속성 0C, 5프레임
        .byte $0D,$0C,$00,$05            ; DE1F  타일 0D/00, 속성 0C, 5프레임
        .byte $0C,$0C,$00,$85            ; DE23  타일 0C/00, 속성 0C, 5프레임
        .dbyt $DE17                      ; DE27  -> anim_unused_DE17  다음 프레임
anim_unused_DE29:
        .byte $0B,$0C,$00,$05            ; DE29  타일 0B/00, 속성 0C, 5프레임
        .byte $0C,$0C,$00,$05            ; DE2D  타일 0C/00, 속성 0C, 5프레임
        .byte $0D,$0C,$00,$05            ; DE31  타일 0D/00, 속성 0C, 5프레임
        .byte $0C,$0C,$00,$85            ; DE35  타일 0C/00, 속성 0C, 5프레임
        .dbyt $DE29                      ; DE39  -> anim_unused_DE29  다음 프레임

; ---- anim_player_scene: 주인공 상태 2의 장면(scene_step)에서 쓰는 모습
; 0 오른쪽을 보는 걷기($985E, X를 줄이며 쓰므로 뒷걸음), 1 제자리에서 천천히 바뀌는 모습($97FF), 2 왼쪽을 보는 걷기($9840, $9882).
; 0과 2는 보통 걷기와 아래 타일이 같고 위 타일만 다르다.
anim_player_scene:
        .dbyt $DE41                      ; DE3B  -> anim_scene_right
        .dbyt $DE53                      ; DE3D  -> anim_scene_still
        .dbyt $DE61                      ; DE3F  -> anim_scene_left
anim_scene_right:
        .byte $3B,$10,$4F,$06            ; DE41  타일 3B/4F, 속성 10, 6프레임
        .byte $2B,$10,$46,$06            ; DE45  타일 2B/46, 속성 10, 6프레임
        .byte $3B,$10,$4F,$06            ; DE49  타일 3B/4F, 속성 10, 6프레임
        .byte $2C,$10,$47,$86            ; DE4D  타일 2C/47, 속성 10, 6프레임
        .dbyt $DE41                      ; DE51  -> anim_scene_right  다음 프레임
anim_scene_still:
        .byte $2E,$30,$6E,$2F            ; DE53  타일 2E/6E, 속성 30, 47프레임
        .byte $2E,$30,$66,$4F            ; DE57  타일 2E/66, 속성 30, 79프레임
        .byte $2E,$30,$6E,$AF            ; DE5B  타일 2E/6E, 속성 30, 47프레임
        .dbyt $DE53                      ; DE5F  -> anim_scene_still  다음 프레임
anim_scene_left:
        .byte $3B,$30,$4F,$06            ; DE61  타일 3B/4F, 속성 30, 6프레임
        .byte $2B,$30,$46,$06            ; DE65  타일 2B/46, 속성 30, 6프레임
        .byte $3B,$30,$4F,$06            ; DE69  타일 3B/4F, 속성 30, 6프레임
        .byte $2C,$30,$47,$86            ; DE6D  타일 2C/47, 속성 30, 6프레임
        .dbyt $DE61                      ; DE71  -> anim_scene_left  다음 프레임

; ---- anim_actor3: 인물 종류 3. 복도(방 1, 3)와 방 4의 obj13
; 0-3 방향별 걷기, 4와 5는 쓰러진 뒤의 모습($DC73 표를 거쳐 쓴다). 쓰러진 모습은 끝의 두 프레임을 되풀이한다.
anim_actor3:
        .dbyt $DE7F                      ; DE73  -> anim_actor3_right
        .dbyt $DE91                      ; DE75  -> anim_actor3_down
        .dbyt $DEA3                      ; DE77  -> anim_actor3_left
        .dbyt $DEB5                      ; DE79  -> anim_actor3_up
        .dbyt $DEC7                      ; DE7B  -> anim_actor3_knock_a
        .dbyt $DED9                      ; DE7D  -> anim_actor3_knock_b
anim_actor3_right:
        .byte $A8,$10,$A0,$06            ; DE7F  타일 A8/A0, 속성 10, 6프레임
        .byte $A9,$10,$A1,$06            ; DE83  타일 A9/A1, 속성 10, 6프레임
        .byte $AA,$10,$A2,$06            ; DE87  타일 AA/A2, 속성 10, 6프레임
        .byte $A9,$10,$A1,$86            ; DE8B  타일 A9/A1, 속성 10, 6프레임
        .dbyt $DE7F                      ; DE8F  -> anim_actor3_right  다음 프레임
anim_actor3_down:
        .byte $AD,$30,$A5,$07            ; DE91  타일 AD/A5, 속성 30, 7프레임
        .byte $AE,$30,$A6,$07            ; DE95  타일 AE/A6, 속성 30, 7프레임
        .byte $AD,$30,$A5,$07            ; DE99  타일 AD/A5, 속성 30, 7프레임
        .byte $AE,$10,$A6,$87            ; DE9D  타일 AE/A6, 속성 10, 7프레임
        .dbyt $DE91                      ; DEA1  -> anim_actor3_down  다음 프레임
anim_actor3_left:
        .byte $A8,$30,$A0,$06            ; DEA3  타일 A8/A0, 속성 30, 6프레임
        .byte $A9,$30,$A1,$06            ; DEA7  타일 A9/A1, 속성 30, 6프레임
        .byte $AA,$30,$A2,$06            ; DEAB  타일 AA/A2, 속성 30, 6프레임
        .byte $A9,$30,$A1,$86            ; DEAF  타일 A9/A1, 속성 30, 6프레임
        .dbyt $DEA3                      ; DEB3  -> anim_actor3_left  다음 프레임
anim_actor3_up:
        .byte $AB,$30,$A3,$07            ; DEB5  타일 AB/A3, 속성 30, 7프레임
        .byte $AC,$30,$A4,$07            ; DEB9  타일 AC/A4, 속성 30, 7프레임
        .byte $AB,$30,$A3,$07            ; DEBD  타일 AB/A3, 속성 30, 7프레임
        .byte $AC,$10,$A4,$87            ; DEC1  타일 AC/A4, 속성 10, 7프레임
        .dbyt $DEB5                      ; DEC5  -> anim_actor3_up  다음 프레임
anim_actor3_knock_a:
        .byte $8C,$30,$84,$30            ; DEC7  타일 8C/84, 속성 30, 48프레임
        .byte $8A,$30,$82,$30            ; DECB  타일 8A/82, 속성 30, 48프레임
anim_actor3_knock_a_loop:
        .byte $89,$30,$81,$04            ; DECF  타일 89/81, 속성 30, 4프레임
        .byte $B4,$30,$B5,$84            ; DED3  타일 B4/B5, 속성 30, 4프레임
        .dbyt $DECF                      ; DED7  -> anim_actor3_knock_a_loop  다음 프레임
anim_actor3_knock_b:
        .byte $B3,$30,$A5,$20            ; DED9  타일 B3/A5, 속성 30, 32프레임
anim_actor3_knock_b_loop:
        .byte $B2,$30,$A5,$03            ; DEDD  타일 B2/A5, 속성 30, 3프레임
        .byte $BA,$30,$A5,$83            ; DEE1  타일 BA/A5, 속성 30, 3프레임
        .dbyt $DEDD                      ; DEE5  -> anim_actor3_knock_b_loop  다음 프레임

; ---- anim_teacher: 인물 종류 1. 방 0의 선생님
; 0-3 방향별 걷기, 4-6은 쓰러진 뒤의 모습. 처음 자세로 32-48프레임 있다가 끝의 두 프레임을 되풀이한다.
anim_teacher:
        .dbyt $DEF5                      ; DEE7  -> anim_teacher_right
        .dbyt $DF07                      ; DEE9  -> anim_teacher_down
        .dbyt $DF19                      ; DEEB  -> anim_teacher_left
        .dbyt $DF2B                      ; DEED  -> anim_teacher_up
        .dbyt $DF3D                      ; DEEF  -> anim_teacher_knock_a
        .dbyt $DF4B                      ; DEF1  -> anim_teacher_knock_b
        .dbyt $DF59                      ; DEF3  -> anim_teacher_knock_c
anim_teacher_right:
        .byte $0D,$10,$05,$06            ; DEF5  타일 0D/05, 속성 10, 6프레임
        .byte $0E,$10,$06,$06            ; DEF9  타일 0E/06, 속성 10, 6프레임
        .byte $0F,$10,$07,$06            ; DEFD  타일 0F/07, 속성 10, 6프레임
        .byte $0E,$10,$06,$86            ; DF01  타일 0E/06, 속성 10, 6프레임
        .dbyt $DEF5                      ; DF05  -> anim_teacher_right  다음 프레임
anim_teacher_down:
        .byte $09,$30,$01,$06            ; DF07  타일 09/01, 속성 30, 6프레임
        .byte $0A,$30,$02,$06            ; DF0B  타일 0A/02, 속성 30, 6프레임
        .byte $0B,$30,$03,$06            ; DF0F  타일 0B/03, 속성 30, 6프레임
        .byte $0A,$30,$02,$86            ; DF13  타일 0A/02, 속성 30, 6프레임
        .dbyt $DF07                      ; DF17  -> anim_teacher_down  다음 프레임
anim_teacher_left:
        .byte $0D,$30,$05,$06            ; DF19  타일 0D/05, 속성 30, 6프레임
        .byte $0E,$30,$06,$06            ; DF1D  타일 0E/06, 속성 30, 6프레임
        .byte $0F,$30,$07,$06            ; DF21  타일 0F/07, 속성 30, 6프레임
        .byte $0E,$30,$06,$86            ; DF25  타일 0E/06, 속성 30, 6프레임
        .dbyt $DF19                      ; DF29  -> anim_teacher_left  다음 프레임
anim_teacher_up:
        .byte $1D,$30,$15,$06            ; DF2B  타일 1D/15, 속성 30, 6프레임
        .byte $1E,$30,$16,$06            ; DF2F  타일 1E/16, 속성 30, 6프레임
        .byte $1F,$30,$17,$06            ; DF33  타일 1F/17, 속성 30, 6프레임
        .byte $1E,$30,$16,$86            ; DF37  타일 1E/16, 속성 30, 6프레임
        .dbyt $DF2B                      ; DF3B  -> anim_teacher_up  다음 프레임
anim_teacher_knock_a:
        .byte $19,$30,$11,$30            ; DF3D  타일 19/11, 속성 30, 48프레임
anim_teacher_knock_a_loop:
        .byte $10,$30,$18,$06            ; DF41  타일 10/18, 속성 30, 6프레임
        .byte $71,$30,$72,$86            ; DF45  타일 71/72, 속성 30, 6프레임
        .dbyt $DF41                      ; DF49  -> anim_teacher_knock_a_loop  다음 프레임
anim_teacher_knock_b:
        .byte $5C,$30,$54,$20            ; DF4B  타일 5C/54, 속성 30, 32프레임
anim_teacher_knock_b_loop:
        .byte $5D,$30,$55,$04            ; DF4F  타일 5D/55, 속성 30, 4프레임
        .byte $5E,$30,$56,$84            ; DF53  타일 5E/56, 속성 30, 4프레임
        .dbyt $DF4F                      ; DF57  -> anim_teacher_knock_b_loop  다음 프레임
anim_teacher_knock_c:
        .byte $1D,$70,$15,$20            ; DF59  타일 1D/15, 속성 70, 32프레임
anim_teacher_knock_c_loop:
        .byte $18,$70,$10,$04            ; DF5D  타일 18/10, 속성 70, 4프레임
        .byte $19,$70,$11,$84            ; DF61  타일 19/11, 속성 70, 4프레임
        .dbyt $DF5D                      ; DF65  -> anim_teacher_knock_c_loop  다음 프레임

; ---- anim_df67, anim_df71, anim_df7b, anim_df85: 두 프레임을 되풀이하는 모습 4개
; $DC83의 포인터 목록에 차례로 들어 있다. 앞의 둘과 뒤의 둘은 각각 좌우로 뒤집은 쌍이다.
anim_df67:
        .byte $1A,$30,$12,$06            ; DF67  타일 1A/12, 속성 30, 6프레임
        .byte $1B,$30,$13,$86            ; DF6B  타일 1B/13, 속성 30, 6프레임
        .dbyt $DF67                      ; DF6F  -> anim_df67  다음 프레임
anim_df71:
        .byte $1A,$10,$12,$06            ; DF71  타일 1A/12, 속성 10, 6프레임
        .byte $1B,$10,$13,$86            ; DF75  타일 1B/13, 속성 10, 6프레임
        .dbyt $DF71                      ; DF79  -> anim_df71  다음 프레임
anim_df7b:
        .byte $AF,$30,$A7,$06            ; DF7B  타일 AF/A7, 속성 30, 6프레임
        .byte $B8,$30,$B0,$86            ; DF7F  타일 B8/B0, 속성 30, 6프레임
        .dbyt $DF7B                      ; DF83  -> anim_df7b  다음 프레임
anim_df85:
        .byte $AF,$10,$A7,$06            ; DF85  타일 AF/A7, 속성 10, 6프레임
        .byte $B8,$10,$B0,$86            ; DF89  타일 B8/B0, 속성 10, 6프레임
        .dbyt $DF85                      ; DF8D  -> anim_df85  다음 프레임

; ---- anim_teacher_write: 칠판에 글을 쓰는 팔 동작 ($A92E, 선생님 초기값 $D65F)
anim_teacher_write:
        .byte $38,$30,$30,$08            ; DF8F  타일 38/30, 속성 30, 8프레임
        .byte $38,$10,$0C,$88            ; DF93  타일 38/0C, 속성 10, 8프레임
        .dbyt $DF8F                      ; DF97  -> anim_teacher_write  다음 프레임

; ---- anim_actor4: 인물 종류 4. 방 2의 obj13
; 0-3 방향별 걷기, 4 쓰러진 뒤의 모습.
anim_actor4:
        .dbyt $DFA3                      ; DF99  -> anim_actor4_right
        .dbyt $DFB5                      ; DF9B  -> anim_actor4_down
        .dbyt $DFC7                      ; DF9D  -> anim_actor4_left
        .dbyt $DFD9                      ; DF9F  -> anim_actor4_up
        .dbyt $DFEB                      ; DFA1  -> anim_actor4_knock
anim_actor4_right:
        .byte $6C,$10,$64,$09            ; DFA3  타일 6C/64, 속성 10, 9프레임
        .byte $6B,$10,$63,$09            ; DFA7  타일 6B/63, 속성 10, 9프레임
        .byte $6D,$10,$65,$09            ; DFAB  타일 6D/65, 속성 10, 9프레임
        .byte $6B,$10,$63,$89            ; DFAF  타일 6B/63, 속성 10, 9프레임
        .dbyt $DFA3                      ; DFB3  -> anim_actor4_right  다음 프레임
anim_actor4_down:
        .byte $7C,$30,$74,$09            ; DFB5  타일 7C/74, 속성 30, 9프레임
        .byte $7B,$30,$73,$09            ; DFB9  타일 7B/73, 속성 30, 9프레임
        .byte $7C,$10,$74,$09            ; DFBD  타일 7C/74, 속성 10, 9프레임
        .byte $7B,$30,$73,$89            ; DFC1  타일 7B/73, 속성 30, 9프레임
        .dbyt $DFB5                      ; DFC5  -> anim_actor4_down  다음 프레임
anim_actor4_left:
        .byte $6C,$30,$64,$09            ; DFC7  타일 6C/64, 속성 30, 9프레임
        .byte $6B,$30,$63,$09            ; DFCB  타일 6B/63, 속성 30, 9프레임
        .byte $6D,$30,$65,$09            ; DFCF  타일 6D/65, 속성 30, 9프레임
        .byte $6B,$30,$63,$89            ; DFD3  타일 6B/63, 속성 30, 9프레임
        .dbyt $DFC7                      ; DFD7  -> anim_actor4_left  다음 프레임
anim_actor4_up:
        .byte $6A,$30,$62,$09            ; DFD9  타일 6A/62, 속성 30, 9프레임
        .byte $69,$30,$61,$09            ; DFDD  타일 69/61, 속성 30, 9프레임
        .byte $6A,$10,$62,$09            ; DFE1  타일 6A/62, 속성 10, 9프레임
        .byte $69,$30,$61,$89            ; DFE5  타일 69/61, 속성 30, 9프레임
        .dbyt $DFD9                      ; DFE9  -> anim_actor4_up  다음 프레임
anim_actor4_knock:
        .byte $7D,$30,$75,$30            ; DFEB  타일 7D/75, 속성 30, 48프레임
anim_actor4_knock_loop:
        .byte $7E,$30,$7F,$05            ; DFEF  타일 7E/7F, 속성 30, 5프레임
        .byte $79,$30,$7A,$85            ; DFF3  타일 79/7A, 속성 30, 5프레임
        .dbyt $DFEF                      ; DFF7  -> anim_actor4_knock_loop  다음 프레임

; ---- anim_unused_DFF9: 네 프레임 반복. 참조하는 곳을 찾지 못했다
anim_unused_DFF9:
        .byte $FC,$30,$F8,$09            ; DFF9  타일 FC/F8, 속성 30, 9프레임
        .byte $FD,$30,$F9                ; DFFD  타일 FD/F9, 속성 30, 9프레임

        .segment "ARC_HIGH"        ; 여기부터 ROM 뱅크 0
        .byte $09                        ; E000
        .byte $FE,$30,$FA,$09            ; E001  타일 FE/FA, 속성 30, 9프레임
        .byte $FF,$30,$FB,$89            ; E005  타일 FF/FB, 속성 30, 9프레임
        .dbyt $DFF9                      ; E009  -> anim_unused_DFF9  다음 프레임

; ---- anim_unused_E00B: 네 프레임 반복. 참조하는 곳을 찾지 못했다
anim_unused_E00B:
        .byte $C8,$30,$C0,$09            ; E00B  타일 C8/C0, 속성 30, 9프레임
        .byte $C9,$30,$C1,$09            ; E00F  타일 C9/C1, 속성 30, 9프레임
        .byte $CA,$30,$C2,$09            ; E013  타일 CA/C2, 속성 30, 9프레임
        .byte $CB,$30,$C3,$89            ; E017  타일 CB/C3, 속성 30, 9프레임
        .dbyt $E00B                      ; E01B  -> anim_unused_E00B  다음 프레임

; ---- anim_room2_sit: 방 2에 있는 인물 9명의 보통 모습 ($D88D의 초기값, $BAA3의 동작이 끝나면 $BAF2에서 되돌린다)
anim_room2_sit:
        .byte $08,$77,$00,$09            ; E01D  타일 08/00, 속성 77, 9프레임
        .byte $09,$77,$01,$09            ; E021  타일 09/01, 속성 77, 9프레임
        .byte $0A,$77,$02,$09            ; E025  타일 0A/02, 속성 77, 9프레임
        .byte $0B,$77,$03,$89            ; E029  타일 0B/03, 속성 77, 9프레임
        .dbyt $E01D                      ; E02D  -> anim_room2_sit  다음 프레임

; ---- anim_room2_grab: 방 2에서 가까이 온 주인공 쪽으로 움직이는 인물 ($BAA3)
; 번호 0 = 주인공이 오른쪽, 1 = 왼쪽. 아래의 anim_room2_grab_2와 함께 한 쌍의 객체로 그린다.
anim_room2_grab:
        .dbyt $E033                      ; E02F  -> anim_room2_grab_right
        .dbyt $E045                      ; E031  -> anim_room2_grab_left
anim_room2_grab_right:
        .byte $09,$57,$01,$0C            ; E033  타일 09/01, 속성 57, 12프레임
        .byte $0D,$57,$05,$0C            ; E037  타일 0D/05, 속성 57, 12프레임
        .byte $0F,$57,$07,$0C            ; E03B  타일 0F/07, 속성 57, 12프레임
        .byte $0A,$57,$02,$8C            ; E03F  타일 0A/02, 속성 57, 12프레임
        .dbyt $E033                      ; E043  -> anim_room2_grab_right  다음 프레임
anim_room2_grab_left:
        .byte $09,$77,$01,$0C            ; E045  타일 09/01, 속성 77, 12프레임
        .byte $0D,$77,$05,$0C            ; E049  타일 0D/05, 속성 77, 12프레임
        .byte $0F,$77,$07,$0C            ; E04D  타일 0F/07, 속성 77, 12프레임
        .byte $0A,$77,$02,$8C            ; E051  타일 0A/02, 속성 77, 12프레임
        .dbyt $E045                      ; E055  -> anim_room2_grab_left  다음 프레임

; ---- anim_room2_grab_2: anim_room2_grab과 짝을 이루는 바깥쪽 절반 ($BAAB)
anim_room2_grab_2:
        .dbyt $E05B                      ; E057  -> anim_room2_grab_2_right
        .dbyt $E06D                      ; E059  -> anim_room2_grab_2_left
anim_room2_grab_2_right:
        .byte $43,$37,$43,$0C            ; E05B  타일 43/43, 속성 37, 12프레임
        .byte $0C,$57,$04,$0C            ; E05F  타일 0C/04, 속성 57, 12프레임
        .byte $0E,$57,$06,$0C            ; E063  타일 0E/06, 속성 57, 12프레임
        .byte $43,$37,$43,$8C            ; E067  타일 43/43, 속성 37, 12프레임
        .dbyt $E05B                      ; E06B  -> anim_room2_grab_2_right  다음 프레임
anim_room2_grab_2_left:
        .byte $43,$17,$43,$0C            ; E06D  타일 43/43, 속성 17, 12프레임
        .byte $0C,$77,$04,$0C            ; E071  타일 0C/04, 속성 77, 12프레임
        .byte $0E,$77,$06,$0C            ; E075  타일 0E/06, 속성 77, 12프레임
        .byte $43,$17,$43,$8C            ; E079  타일 43/43, 속성 17, 12프레임
        .dbyt $E06D                      ; E07D  -> anim_room2_grab_2_left  다음 프레임

; ---- anim_student_a, anim_student_b, anim_student_c: 방 0에 앉은 학생들의 모습
; 9명의 초기값($D791)에 들어 있고, room0_teacher가 부르는 $ADA4가 진행한다.
anim_student_a:
        .byte $8C,$70,$84,$60            ; E07F  타일 8C/84, 속성 70, 96프레임
        .byte $8B,$70,$9B,$70            ; E083  타일 8B/9B, 속성 70, 112프레임
        .byte $8B,$70,$85,$C0            ; E087  타일 8B/85, 속성 70, 64프레임
        .dbyt $E07F                      ; E08B  -> anim_student_a  다음 프레임
anim_student_b:
        .byte $89,$70,$81,$60            ; E08D  타일 89/81, 속성 70, 96프레임
        .byte $88,$70,$8F,$68            ; E091  타일 88/8F, 속성 70, 104프레임
        .byte $88,$70,$82,$C0            ; E095  타일 88/82, 속성 70, 64프레임
        .dbyt $E08D                      ; E099  -> anim_student_b  다음 프레임
anim_student_c:
        .byte $CE,$70,$C6,$60            ; E09B  타일 CE/C6, 속성 70, 96프레임
        .byte $CF,$70,$C7,$68            ; E09F  타일 CF/C7, 속성 70, 104프레임
        .byte $CF,$70,$DA,$C0            ; E0A3  타일 CF/DA, 속성 70, 64프레임
        .dbyt $E09B                      ; E0A7  -> anim_student_c  다음 프레임

; ---- anim_actor2: 인물 종류 2. 방 4와 5의 obj9, 방 5의 obj10과 obj13
; 0-3 방향별 걷기, 4-6은 쓰러진 뒤의 모습.
anim_actor2:
        .dbyt $E0B7                      ; E0A9  -> anim_actor2_right
        .dbyt $E0C9                      ; E0AB  -> anim_actor2_down
        .dbyt $E0DB                      ; E0AD  -> anim_actor2_left
        .dbyt $E0ED                      ; E0AF  -> anim_actor2_up
        .dbyt $E0FF                      ; E0B1  -> anim_actor2_knock_a
        .dbyt $E111                      ; E0B3  -> anim_actor2_knock_b
        .dbyt $E11F                      ; E0B5  -> anim_actor2_knock_c
anim_actor2_right:
        .byte $E8,$10,$E0,$06            ; E0B7  타일 E8/E0, 속성 10, 6프레임
        .byte $EA,$10,$E2,$06            ; E0BB  타일 EA/E2, 속성 10, 6프레임
        .byte $E9,$10,$E1,$06            ; E0BF  타일 E9/E1, 속성 10, 6프레임
        .byte $EA,$10,$E2,$86            ; E0C3  타일 EA/E2, 속성 10, 6프레임
        .dbyt $E0B7                      ; E0C7  -> anim_actor2_right  다음 프레임
anim_actor2_down:
        .byte $CD,$10,$C5,$06            ; E0C9  타일 CD/C5, 속성 10, 6프레임
        .byte $CE,$10,$C6,$06            ; E0CD  타일 CE/C6, 속성 10, 6프레임
        .byte $CD,$10,$C5,$06            ; E0D1  타일 CD/C5, 속성 10, 6프레임
        .byte $CF,$10,$C7,$86            ; E0D5  타일 CF/C7, 속성 10, 6프레임
        .dbyt $E0C9                      ; E0D9  -> anim_actor2_down  다음 프레임
anim_actor2_left:
        .byte $E8,$30,$E0,$06            ; E0DB  타일 E8/E0, 속성 30, 6프레임
        .byte $EA,$30,$E2,$06            ; E0DF  타일 EA/E2, 속성 30, 6프레임
        .byte $E9,$30,$E1,$06            ; E0E3  타일 E9/E1, 속성 30, 6프레임
        .byte $EA,$30,$E2,$86            ; E0E7  타일 EA/E2, 속성 30, 6프레임
        .dbyt $E0DB                      ; E0EB  -> anim_actor2_left  다음 프레임
anim_actor2_up:
        .byte $DA,$10,$D2,$06            ; E0ED  타일 DA/D2, 속성 10, 6프레임
        .byte $D9,$10,$D1,$06            ; E0F1  타일 D9/D1, 속성 10, 6프레임
        .byte $DB,$10,$D3,$06            ; E0F5  타일 DB/D3, 속성 10, 6프레임
        .byte $D9,$10,$D1,$86            ; E0F9  타일 D9/D1, 속성 10, 6프레임
        .dbyt $E0ED                      ; E0FD  -> anim_actor2_up  다음 프레임
anim_actor2_knock_a:
        .byte $98,$30,$90,$30            ; E0FF  타일 98/90, 속성 30, 48프레임
        .byte $99,$30,$91,$30            ; E103  타일 99/91, 속성 30, 48프레임
anim_actor2_knock_a_loop:
        .byte $92,$30,$9A,$06            ; E107  타일 92/9A, 속성 30, 6프레임
        .byte $BC,$30,$BD,$86            ; E10B  타일 BC/BD, 속성 30, 6프레임
        .dbyt $E107                      ; E10F  -> anim_actor2_knock_a_loop  다음 프레임
anim_actor2_knock_b:
        .byte $EB,$30,$C5,$20            ; E111  타일 EB/C5, 속성 30, 32프레임
anim_actor2_knock_b_loop:
        .byte $E3,$30,$C5,$03            ; E115  타일 E3/C5, 속성 30, 3프레임
        .byte $EC,$30,$C5,$83            ; E119  타일 EC/C5, 속성 30, 3프레임
        .dbyt $E115                      ; E11D  -> anim_actor2_knock_b_loop  다음 프레임
anim_actor2_knock_c:
        .byte $CC,$30,$D0,$23            ; E11F  타일 CC/D0, 속성 30, 35프레임
anim_actor2_knock_c_loop:
        .byte $CC,$30,$D6,$04            ; E123  타일 CC/D6, 속성 30, 4프레임
        .byte $CC,$30,$DE,$84            ; E127  타일 CC/DE, 속성 30, 4프레임
        .dbyt $E123                      ; E12B  -> anim_actor2_knock_c_loop  다음 프레임

; ---- anim_actor5: 인물 종류 5. 방 6의 적들
; 0-3 방향별 걷기, 4 쓰러진 뒤의 모습.
anim_actor5:
        .dbyt $E137                      ; E12D  -> anim_actor5_right
        .dbyt $E149                      ; E12F  -> anim_actor5_down
        .dbyt $E15B                      ; E131  -> anim_actor5_left
        .dbyt $E16D                      ; E133  -> anim_actor5_up
        .dbyt $E17F                      ; E135  -> anim_actor5_knock
anim_actor5_right:
        .byte $DC,$50,$D4,$05            ; E137  타일 DC/D4, 속성 50, 5프레임
        .byte $DD,$50,$D5,$05            ; E13B  타일 DD/D5, 속성 50, 5프레임
        .byte $DE,$50,$D6,$05            ; E13F  타일 DE/D6, 속성 50, 5프레임
        .byte $DD,$50,$D5,$85            ; E143  타일 DD/D5, 속성 50, 5프레임
        .dbyt $E137                      ; E147  -> anim_actor5_right  다음 프레임
anim_actor5_down:
        .byte $F8,$70,$F0,$05            ; E149  타일 F8/F0, 속성 70, 5프레임
        .byte $DF,$70,$D7,$05            ; E14D  타일 DF/D7, 속성 70, 5프레임
        .byte $F8,$70,$F0,$05            ; E151  타일 F8/F0, 속성 70, 5프레임
        .byte $DF,$50,$D7,$85            ; E155  타일 DF/D7, 속성 50, 5프레임
        .dbyt $E149                      ; E159  -> anim_actor5_down  다음 프레임
anim_actor5_left:
        .byte $DC,$70,$D4,$05            ; E15B  타일 DC/D4, 속성 70, 5프레임
        .byte $DD,$70,$D5,$05            ; E15F  타일 DD/D5, 속성 70, 5프레임
        .byte $DE,$70,$D6,$05            ; E163  타일 DE/D6, 속성 70, 5프레임
        .byte $DD,$70,$D5,$85            ; E167  타일 DD/D5, 속성 70, 5프레임
        .dbyt $E15B                      ; E16B  -> anim_actor5_left  다음 프레임
anim_actor5_up:
        .byte $BB,$70,$BA,$05            ; E16D  타일 BB/BA, 속성 70, 5프레임
        .byte $B9,$70,$B8,$05            ; E171  타일 B9/B8, 속성 70, 5프레임
        .byte $BB,$70,$BA,$05            ; E175  타일 BB/BA, 속성 70, 5프레임
        .byte $B9,$50,$B8,$85            ; E179  타일 B9/B8, 속성 50, 5프레임
        .dbyt $E16D                      ; E17D  -> anim_actor5_up  다음 프레임
anim_actor5_knock:
        .byte $5A,$70,$52,$30            ; E17F  타일 5A/52, 속성 70, 48프레임
anim_actor5_knock_loop:
        .byte $58,$70,$50,$05            ; E183  타일 58/50, 속성 70, 5프레임
        .byte $59,$70,$51,$85            ; E187  타일 59/51, 속성 70, 5프레임
        .dbyt $E183                      ; E18B  -> anim_actor5_knock_loop  다음 프레임
