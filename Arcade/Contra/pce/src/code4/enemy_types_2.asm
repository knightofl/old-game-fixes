; CODE4: 아케이드 코드 E021 - E0AA 를 옮긴 것(원본: src/main/enemy_types_2.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ===== 적 유형 15, 1A, 1B, 1F-23, 25-28 (끝부분), 2C-42, 적 탄 유형 7, 그리고 적이 탄을 쏘는 공통 루틴 =====
; 모든 처리기: X = 기록, B = 상태 * 2 (-$0E 에서), CD1A 의 루프가 매 프레임 호출한다.
; x = -$0D/-$0C, 모니터의 가로(0 = 오른쪽 가장자리, 왼쪽으로 갈수록 커짐). y = +3의 b0 과 -$0A, 모니터의 아래 방향.
; +$0D = 플레이어와의 접촉 판정 반폭, +$0F = 플레이어 탄에 대한 반폭(0 = 없음), +$1A = 내구력.
; $10A1 = 방금 진행한 스크립트의 이벤트: 0 없음, b7 켜짐 = 끝, 그 밖의 값 = 스크립트 안의 표식.
; 유형 27 과 28: 새 연발을 시작한다. 출력: +$19 = 탄 번호 0, +$17 = 첫 탄까지 2프레임.
burst_restart:
        ; E021 CLRA
        cla

; 입력: A = 탄 번호. 2프레임 뒤에 다음 탄.
burst_next_shot:
        ; E022 STA <$19,X ; 이 연발에서 쏜 탄 수
        ldy #25
        sta (rX),y
        ; E025 LDA #$02 ; 두 탄 사이 2프레임
        lda #$02
        ; E027 STA <$17,X
        ldy #23
        sta (rX),y
        ; E02A RTS
        rts

; 유형 28, 상태 1: y가 0-$C0 (스테이지 유형 0-2) 또는 x가 $20-$C0 이 될 때까지 기다린다.
burst_28_wait:
        ; E07B LDU #burst_28_window
        ldx #<(burst_28_window)
        stx z:rU
        ldx #>(burst_28_window)
        stx z:rU+1
        ; E07E JSR in_window ; 캐리 = 범위 안
        jsr far_s_in_window
        ; E081 BCC loc_E08F
        bcc loc_E08F
        ; E083 LDA <<-$10,X ; b6 = 맞을 수 있음
        tax
        clc
        lda z:rX
        adc #<(-16)
        sta z:rP
        lda z:rX+1
        adc #>(-16)
        sta z:rP+1
        txa
        lda (rP)
        ; E085 ORA #$40
        ora #$40
        ; E087 STA <<-$10,X
        tax
        clc
        lda z:rX
        adc #<(-16)
        sta z:rP
        lda z:rX+1
        adc #>(-16)
        sta z:rP+1
        txa
        sta (rP)
        ; E089 JSR burst_restart
        jsr burst_restart
        ; E08C JMP burst_wait_again ; 지연과 상태 2를 설정한다
        jmp far_s_burst_wait_again
loc_E08F:
        ; E08F RTS
        rts

; 유형 28, 상태 3: 아래로 부채꼴로 5발을 쏜다: 가로 오프셋 4부터 $34 까지, 방향 6-10.
burst_28_fire:
        ; E090 LDU #burst_shot_record ; 탄 유형 0, 상태 바이트 $C1
        ldx #<(burst_shot_record)
        stx z:rU
        ldx #>(burst_shot_record)
        stx z:rU+1
        ; E093 STU burst_shot_ptr
        ldx z:rU
        stx a:burst_shot_ptr+1
        ldx z:rU+1
        stx a:burst_shot_ptr
        ; E096 LDU #burst_28_offsets ; 각 탄의 x, y 오프셋
        ldx #<(burst_28_offsets)
        stx z:rU
        ldx #>(burst_28_offsets)
        stx z:rU+1
        ; E099 STU burst_offset_ptr
        ldx z:rU
        stx a:burst_offset_ptr+1
        ldx z:rU+1
        stx a:burst_offset_ptr
        ; E09C LDU #burst_28_dirs ; 각 탄의 방향
        ldx #<(burst_28_dirs)
        stx z:rU
        ldx #>(burst_28_dirs)
        stx z:rU+1
        ; E09F STU burst_dir_ptr
        ldx z:rU
        stx a:burst_dir_ptr+1
        ldx z:rU+1
        stx a:burst_dir_ptr
        ; E0A2 LDA #$05 ; 탄 5 개
        lda #$05
        ; E0A4 STA burst_count
        sta a:burst_count
        ; E0A7 JSR burst_step
        jsr burst_step
        ; E0AA JMP burst_end_check ; 마지막 탄 뒤에 다음 상태
        jmp far_s_burst_end_check
