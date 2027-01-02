; CODE0: 아케이드 코드 97BC - 97C6 를 옮긴 것(원본: src/main/headbutt.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- scene_dispatch: 주인공 상태 2. obj11과 함께 움직이는 짧은 장면의 7단계
; ? 주인공 상태를 2로 만드는 코드를 찾지 못했다. 쓰이지 않는 장면일 수 있다.
; 다른 루틴($C520, $C722)은 상태 2일 때 붙잡힘 판정과 상대 처리를 건너뛴다.
scene_dispatch:
        ; 97BC LDX #obj0_ix ; X = 주인공
        ldx #<(obj0_ix)
        stx z:rX
        ldx #>(obj0_ix)
        stx z:rX+1
        ; 97BF LDA duo_step ; 장면 단계
        lda a:duo_step
        ; 97C2 LDU #scene_tbl ; 단계별 루틴
        ldx #<(scene_tbl)
        stx z:rU
        ldx #>(scene_tbl)
        stx z:rU+1
        ; 97C5 LSLA  ; 2바이트 항목
        asl a
        ; 97C6 JMP [A,U]
        tax
        jmp (T_97C6,x)
