; CODE0: 아케이드 코드 F0F9 - F100 를 옮긴 것(원본: src/main/data_stage.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ===== 고정 ROM F0F9-FFFF 의 표들. 아래에서 쓰는 용어: =====
; x = 기록의 워드 -$0D (모니터 가로, 0 = 오른쪽 끝, 왼쪽으로 커짐); y = +3 b0과 -$0A (모니터 세로, 아래로 커짐).
; 속도는 프레임당 8.8 픽셀 형식. 방향 0-15: 0 위, 4 오른쪽, 8 아래, 12 왼쪽. 스테이지 번호는 인덱스 0-7, 적 유형은 16진수.
; 적 탄의 소리, 종류 0, 1, 4, 5(표 eshoot_sound_ptrs)
eshoot_sound_09:
        ; F0F9 LDB #$09 ; 소리 번호 $09
        ldx #$09
        stx z:rB
        ; F0FB JMP sound_request
        jmp far_s_sound_request

; 종류 2, 3도 같은 식; 유형 27, 28 의 연발도 호출(E01E)
eshoot_sound_0c:
        ; F0FE LDB #$0C ; 소리 번호 $0C
        ldx #$0C
        stx z:rB
        ; F100 JMP sound_request
        jmp far_s_sound_request
JT_D0FD:
        jmp (T_D0FD,x)
JT_D101:
        jmp (T_D101,x)
JT_E6A6:
        jmp (T_E6A6,x)
JT_E831:
        jmp (T_E831,x)
JT_F07B:
        jmp (T_F07B,x)
