; bank07: ROM 파일 0x0E000-0x0FFFF, CPU 주소 $C000부터 배치
.segment "BANK07"
.org $C000

; ==== ROM 파일 뱅크 $07 (0x0E000) ====
anim7_C000:
    .byte $33                               ; 프레임 마스크 $3, 속도 마스크 $3
    .word frame7_C331
    .word frame7_C372
    .word frame7_C3A7
    .word frame7_C3DC
anim7_C009:
    .byte $33                               ; 프레임 마스크 $3, 속도 마스크 $3
    .word frame7_C331
    .word frame7_C372
    .word frame7_C3A7
    .word frame7_C3DC
anim7_C012:
    .byte $00                               ; 프레임 마스크 $0, 속도 마스크 $0
    .word frame7_C484
anim7_C015:
    .byte $33                               ; 프레임 마스크 $3, 속도 마스크 $3
    .word frame7_C425
    .word frame7_C425
    .word frame7_C459
anim7_C01C:
    .byte $33                               ; 프레임 마스크 $3, 속도 마스크 $3
    .word frame7_C425
    .word frame7_C425
    .word frame7_C459
anim7_C023:
    .byte $12                               ; 프레임 마스크 $1, 속도 마스크 $2
    .word frame7_C5B3
    .word frame7_C5B3
anim7_C028:
    .byte $00                               ; 프레임 마스크 $0, 속도 마스크 $0
    .word frame7_C5EA
anim7_C02B:
    .byte $12                               ; 프레임 마스크 $1, 속도 마스크 $2
    .word frame7_C5B3
    .word frame7_C5B3
anim7_C030:
    .byte $32                               ; 프레임 마스크 $3, 속도 마스크 $2
    .word frame7_C4BF
    .word frame7_C4FC
    .word frame7_C539
    .word frame7_C576
anim7_C039:
    .byte $32                               ; 프레임 마스크 $3, 속도 마스크 $2
    .word frame7_C4BF
    .word frame7_C4FC
    .word frame7_C539
    .word frame7_C576
anim7_C042:
    .byte $33                               ; 프레임 마스크 $3, 속도 마스크 $3
    .word frame7_C62D
    .word frame7_C62D
    .word frame7_C62D
anim7_C049:
    .byte $00                               ; 프레임 마스크 $0, 속도 마스크 $0
    .word frame7_C66A
anim7_C04C:
    .byte $31                               ; 프레임 마스크 $3, 속도 마스크 $1
    .word frame7_C6A5
    .word frame7_C6DE
    .word frame7_C6DE
anim7_C053:
    .byte $33                               ; 프레임 마스크 $3, 속도 마스크 $3
    .word frame7_C71D
    .word frame7_C75C
    .word frame7_C78F
    .word frame7_C7C2
anim7_C05C:
    .byte $32                               ; 프레임 마스크 $3, 속도 마스크 $2
    .word frame7_C7F5
    .word frame7_C836
    .word frame7_C869
    .word frame7_C89C
anim7_C065:
    .byte $32                               ; 프레임 마스크 $3, 속도 마스크 $2
    .word frame7_C89C
    .word frame7_C869
    .word frame7_C836
    .word frame7_C7F5
anim7_C06E:
    .byte $00                               ; 프레임 마스크 $0, 속도 마스크 $0
    .word frame7_C7F5
anim7_C071:
    .byte $72                               ; 프레임 마스크 $7, 속도 마스크 $2
    .word frame7_C8CF
    .word frame7_C91C
    .word frame7_C957
    .word frame7_C91C
    .word frame7_C7F5
anim7_C07C:
    .byte $72                               ; 프레임 마스크 $7, 속도 마스크 $2
    .word frame7_C8CF
    .word frame7_C91C
    .word frame7_C957
    .word frame7_C91C
    .word frame7_C7F5
anim7_C087:
    .byte $32                               ; 프레임 마스크 $3, 속도 마스크 $2
    .word frame7_C9F8
    .word frame7_CC51
    .word frame7_CC51
anim7_C08E:
    .byte $32                               ; 프레임 마스크 $3, 속도 마스크 $2
    .word frame7_C9AD
    .word frame7_CC51
    .word frame7_CC51
anim7_C095:
    .byte $00                               ; 프레임 마스크 $0, 속도 마스크 $0
    .word frame7_CA3B
anim7_C098:
    .byte $00                               ; 프레임 마스크 $0, 속도 마스크 $0
    .word frame7_CA78
anim7_C09B:
    .byte $00                               ; 프레임 마스크 $0, 속도 마스크 $0
    .word frame7_CAB7
anim7_C09E:
    .byte $12                               ; 프레임 마스크 $1, 속도 마스크 $2
    .word frame7_CB3F
    .word frame7_CAF6
anim7_C0A3:
    .byte $32                               ; 프레임 마스크 $3, 속도 마스크 $2
    .word frame7_CAF6
    .word frame7_CB3F
    .word frame7_CB3F
    .word frame7_C7F5
anim7_C0AC:
    .byte $72                               ; 프레임 마스크 $7, 속도 마스크 $2
    .word frame7_CB7C
    .word frame7_CBBD
    .word frame7_CC04
    .word frame7_CBBD
    .word frame7_CB7C
anim7_C0B7:
    .byte $00                               ; 프레임 마스크 $0, 속도 마스크 $0
    .word frame7_C9F8
anim7_C0BA:
    .byte $78                               ; 프레임 마스크 $7, 속도 마스크 $8
    .word frame7_C9AD
    .word frame7_C9AD
    .word frame7_C9AD
    .word frame7_C7F5
    .word frame7_C7F5
    .word frame7_C7F5
    .word frame7_C7F5
    .word frame7_C7F5
anim7_C0CB:
    .byte $78                               ; 프레임 마스크 $7, 속도 마스크 $8
    .word frame7_C9AD
    .word frame7_C9AD
    .word frame7_C9AD
    .word frame7_C7F5
    .word frame7_C7F5
    .word frame7_C7F5
    .word frame7_C7F5
    .word frame7_C7F5
anim7_C0DC:
    .byte $34                               ; 프레임 마스크 $3, 속도 마스크 $4
    .word frame7_CC7C
    .word frame7_CCBB
    .word frame7_CCF4
    .word frame7_CD2D
anim7_C0E5:
    .byte $32                               ; 프레임 마스크 $3, 속도 마스크 $2
    .word frame7_CD66
    .word frame7_CDAB
    .word frame7_CDE4
    .word frame7_CE1D
anim7_C0EE:
    .byte $32                               ; 프레임 마스크 $3, 속도 마스크 $2
    .word frame7_CE1D
    .word frame7_CDE4
    .word frame7_CDAB
    .word frame7_CD66
anim7_C0F7:
    .byte $00                               ; 프레임 마스크 $0, 속도 마스크 $0
    .word frame7_CD66
anim7_C0FA:
    .byte $32                               ; 프레임 마스크 $3, 속도 마스크 $2
    .word frame7_CE56
    .word frame7_CEA3
    .word frame7_CEEA
; ┌ [버그 수정 4] 사슬·맨손 적의 공격 판정이 엉뚱한 상자를 읽는 문제
; │ 공격 동작에 쓰는 그림 중 frame7_CD66(사슬)과 frame7_D0CF(맨손)에는 공격 상자 포인터가 없다. 원본은 다음 그림의 머리 바이트를
; │ 포인터로 읽는다. 맨손은 주먹을 뻗기도 전에 앞뒤로 폭 206px인 상자로 맞고, 사슬은 땅속의 상자라 겉으로 드러나지 않는다.
; │ 수정: 공격 상자(빈 상자 boxes_bank7)를 붙인 복사본을 뱅크 7의 빈 공간에 두고, 공격 애니 4개만 그쪽을 가리키게 한다.
fix_4_anim7_C0FA_5:
.if BUGFIX
    .word fix_frame7_CD66
.else
    .word frame7_CD66
.endif
; └ 크기 확인: 뒤쪽 주소는 바뀌지 않는다.
    .assert * - fix_4_anim7_C0FA_5 = 2, error, "size of fix_4_anim7_C0FA_5"
anim7_C103:
    .byte $32                               ; 프레임 마스크 $3, 속도 마스크 $2
    .word frame7_CE56
    .word frame7_CEA3
    .word frame7_CEEA
; ┌ [버그 수정 4] 사슬·맨손 적의 공격 판정이 엉뚱한 상자를 읽는 문제
; │ 설명은 이 수정의 첫 번째 위치를 볼 것.
fix_4_anim7_C103_5:
.if BUGFIX
    .word fix_frame7_CD66
.else
    .word frame7_CD66
.endif
; └ 크기 확인: 뒤쪽 주소는 바뀌지 않는다.
    .assert * - fix_4_anim7_C103_5 = 2, error, "size of fix_4_anim7_C103_5"
anim7_C10C:
    .byte $32                               ; 프레임 마스크 $3, 속도 마스크 $2
    .word frame7_CF8F
    .word frame7_CFCC
    .word frame7_CFCC
anim7_C113:
    .byte $32                               ; 프레임 마스크 $3, 속도 마스크 $2
    .word frame7_CF40
    .word frame7_CFCC
    .word frame7_CFCC
anim7_C11A:
    .byte $78                               ; 프레임 마스크 $7, 속도 마스크 $8
    .word frame7_CF40
    .word frame7_CF40
    .word frame7_CF40
    .word frame7_CE56
    .word frame7_CE56
    .word frame7_CE56
    .word frame7_CE56
    .word frame7_CE56
anim7_C12B:
    .byte $78                               ; 프레임 마스크 $7, 속도 마스크 $8
    .word frame7_CF40
    .word frame7_CF40
    .word frame7_CF40
    .word frame7_CE56
    .word frame7_CE56
    .word frame7_CE56
    .word frame7_CE56
    .word frame7_CE56
anim7_C13C:
    .byte $34                               ; 프레임 마스크 $3, 속도 마스크 $4
    .word frame7_CFF7
    .word frame7_D036
    .word frame7_D069
    .word frame7_D09C
anim7_C145:
    .byte $32                               ; 프레임 마스크 $3, 속도 마스크 $2
    .word frame7_D0CF
    .word frame7_D102
    .word frame7_D135
    .word frame7_D162
anim7_C14E:
    .byte $32                               ; 프레임 마스크 $3, 속도 마스크 $2
    .word frame7_D162
    .word frame7_D135
    .word frame7_D102
    .word frame7_D0CF
anim7_C157:
    .byte $00                               ; 프레임 마스크 $0, 속도 마스크 $0
    .word frame7_D0CF
anim7_C15A:
    .byte $72                               ; 프레임 마스크 $7, 속도 마스크 $2
; ┌ [버그 수정 4] 사슬·맨손 적의 공격 판정이 엉뚱한 상자를 읽는 문제
; │ 설명은 이 수정의 첫 번째 위치를 볼 것.
fix_4_anim7_C15A_2:
.if BUGFIX
    .word fix_frame7_D0CF
.else
    .word frame7_D0CF
.endif
; └ 크기 확인: 뒤쪽 주소는 바뀌지 않는다.
    .assert * - fix_4_anim7_C15A_2 = 2, error, "size of fix_4_anim7_C15A_2"
    .word frame7_D19A
    .word frame7_D1D5
; ┌ [버그 수정 4] 사슬·맨손 적의 공격 판정이 엉뚱한 상자를 읽는 문제
; │ 설명은 이 수정의 첫 번째 위치를 볼 것.
fix_4_anim7_C15A_5:
.if BUGFIX
    .word fix_frame7_D0CF
.else
    .word frame7_D0CF
.endif
; └ 크기 확인: 뒤쪽 주소는 바뀌지 않는다.
    .assert * - fix_4_anim7_C15A_5 = 2, error, "size of fix_4_anim7_C15A_5"
    .word frame7_D210
anim7_C165:
    .byte $72                               ; 프레임 마스크 $7, 속도 마스크 $2
; ┌ [버그 수정 4] 사슬·맨손 적의 공격 판정이 엉뚱한 상자를 읽는 문제
; │ 설명은 이 수정의 첫 번째 위치를 볼 것.
fix_4_anim7_C165_2:
.if BUGFIX
    .word fix_frame7_D0CF
.else
    .word frame7_D0CF
.endif
; └ 크기 확인: 뒤쪽 주소는 바뀌지 않는다.
    .assert * - fix_4_anim7_C165_2 = 2, error, "size of fix_4_anim7_C165_2"
    .word frame7_D19A
    .word frame7_D1D5
; ┌ [버그 수정 4] 사슬·맨손 적의 공격 판정이 엉뚱한 상자를 읽는 문제
; │ 설명은 이 수정의 첫 번째 위치를 볼 것.
fix_4_anim7_C165_5:
.if BUGFIX
    .word fix_frame7_D0CF
.else
    .word frame7_D0CF
.endif
; └ 크기 확인: 뒤쪽 주소는 바뀌지 않는다.
    .assert * - fix_4_anim7_C165_5 = 2, error, "size of fix_4_anim7_C165_5"
    .word frame7_D210
anim7_C170:
    .byte $32                               ; 프레임 마스크 $3, 속도 마스크 $2
    .word frame7_D2AE
    .word frame7_D2EB
    .word frame7_D2EB
anim7_C177:
    .byte $32                               ; 프레임 마스크 $3, 속도 마스크 $2
    .word frame7_D265
    .word frame7_D2EB
    .word frame7_D2EB
anim7_C17E:
    .byte $78                               ; 프레임 마스크 $7, 속도 마스크 $8
    .word frame7_D265
    .word frame7_D265
    .word frame7_D265
    .word frame7_D0CF
    .word frame7_D0CF
    .word frame7_D0CF
    .word frame7_D0CF
    .word frame7_D0CF
anim7_C18F:
    .byte $78                               ; 프레임 마스크 $7, 속도 마스크 $8
    .word frame7_D265
    .word frame7_D265
    .word frame7_D265
    .word frame7_D0CF
    .word frame7_D0CF
    .word frame7_D0CF
    .word frame7_D0CF
    .word frame7_D0CF
anim7_C1A0:
    .byte $34                               ; 프레임 마스크 $3, 속도 마스크 $4
    .word frame7_D316
    .word frame7_D355
    .word frame7_D388
    .word frame7_D3BB
anim7_C1A9:
    .byte $32                               ; 프레임 마스크 $3, 속도 마스크 $2
    .word frame7_D3EE
    .word frame7_D435
    .word frame7_D46E
    .word frame7_D4A7
anim7_C1B2:
    .byte $32                               ; 프레임 마스크 $3, 속도 마스크 $2
    .word frame7_D4A7
    .word frame7_D46E
    .word frame7_D435
    .word frame7_D3EE
anim7_C1BB:
    .byte $00                               ; 프레임 마스크 $0, 속도 마스크 $0
    .word frame7_D3EE
anim7_C1BE:
    .byte $72                               ; 프레임 마스크 $7, 속도 마스크 $2
    .word frame7_D3EE
    .word frame7_D4E0
    .word frame7_D521
    .word frame7_D55C
    .word frame7_D521
    .word frame7_D4E0
    .word frame7_D3EE
anim7_C1CD:
    .byte $32                               ; 프레임 마스크 $3, 속도 마스크 $2
    .word frame7_D5EC
    .word frame7_D629
    .word frame7_D629
anim7_C1D4:
    .byte $32                               ; 프레임 마스크 $3, 속도 마스크 $2
    .word frame7_D5A3
    .word frame7_D629
    .word frame7_D629
anim7_C1DB:
    .byte $78                               ; 프레임 마스크 $7, 속도 마스크 $8
    .word frame7_D5A3
    .word frame7_D5A3
    .word frame7_D5A3
    .word frame7_D316
    .word frame7_D316
    .word frame7_D316
    .word frame7_D316
    .word frame7_D316
anim7_C1EC:
    .byte $78                               ; 프레임 마스크 $7, 속도 마스크 $8
    .word frame7_D5A3
    .word frame7_D5A3
    .word frame7_D5A3
    .word frame7_D316
    .word frame7_D316
    .word frame7_D316
    .word frame7_D316
    .word frame7_D316
anim7_C1FD:
    .byte $32                               ; 프레임 마스크 $3, 속도 마스크 $2
    .word frame7_D654
    .word frame7_D693
    .word frame7_D6C6
    .word frame7_D6F9
anim7_C206:
    .byte $34                               ; 프레임 마스크 $3, 속도 마스크 $4
    .word frame7_D654
    .word frame7_D693
    .word frame7_D6C6
    .word frame7_D6F9
anim7_C20F:
    .byte $32                               ; 프레임 마스크 $3, 속도 마스크 $2
    .word frame7_D6F9
    .word frame7_D6C6
    .word frame7_D693
    .word frame7_D654
anim7_C218:
    .byte $00                               ; 프레임 마스크 $0, 속도 마스크 $0
    .word frame7_D654
anim7_C21B:
    .byte $73                               ; 프레임 마스크 $7, 속도 마스크 $3
    .word frame7_D765
    .word frame7_D765
    .word frame7_D79E
    .word frame7_D79E
    .word frame7_D7DD
    .word frame7_D79E
    .word frame7_D72C
anim7_C22A:
    .byte $73                               ; 프레임 마스크 $7, 속도 마스크 $3
    .word frame7_D765
    .word frame7_D765
    .word frame7_D79E
    .word frame7_D79E
    .word frame7_D7DD
    .word frame7_D79E
    .word frame7_D72C
anim7_C239:
    .byte $32                               ; 프레임 마스크 $3, 속도 마스크 $2
    .word frame7_D959
    .word frame7_D99C
    .word frame7_D99C
anim7_C240:
    .byte $32                               ; 프레임 마스크 $3, 속도 마스크 $2
    .word frame7_D910
    .word frame7_D99C
    .word frame7_D99C
anim7_C247:
    .byte $32                               ; 프레임 마스크 $3, 속도 마스크 $2
    .word frame7_D81C
    .word frame7_D859
    .word frame7_D896
    .word frame7_D8D3
anim7_C250:
    .byte $78                               ; 프레임 마스크 $7, 속도 마스크 $8
    .word frame7_D910
    .word frame7_D910
    .word frame7_D910
    .word frame7_D654
    .word frame7_D654
    .word frame7_D654
    .word frame7_D654
    .word frame7_D654
anim7_C261:
    .byte $78                               ; 프레임 마스크 $7, 속도 마스크 $8
    .word frame7_D910
    .word frame7_D910
    .word frame7_D910
    .word frame7_D654
    .word frame7_D654
    .word frame7_D654
    .word frame7_D654
    .word frame7_D654
anim7_C272:
    .byte $00                               ; 프레임 마스크 $0, 속도 마스크 $0
    .word frame7_D9CE
anim7_C275:
    .byte $17                               ; 프레임 마스크 $1, 속도 마스크 $7
    .word frame7_D9C7
    .word frame7_D9C7
anim7_C27A:
    .byte $37                               ; 프레임 마스크 $3, 속도 마스크 $7
    .word frame7_D9C7
    .word frame7_D9C7
    .word frame7_D9C7
anim7_C281:
    .byte $12                               ; 프레임 마스크 $1, 속도 마스크 $2
    .word frame7_DAB3
    .word frame7_DB1E
anim7_C286:
    .byte $12                               ; 프레임 마스크 $1, 속도 마스크 $2
    .word frame7_DAB3
    .word frame7_DB1E
anim7_C28B:
    .byte $12                               ; 프레임 마스크 $1, 속도 마스크 $2
    .word frame7_DA5B
    .word frame7_DA8A
anim7_C290:
    .byte $00                               ; 프레임 마스크 $0, 속도 마스크 $0
    .word frame7_DB89
anim7_C293:
    .byte $31                               ; 프레임 마스크 $3, 속도 마스크 $1
    .word frame7_D9D9
    .word frame7_DA5B
    .word frame7_DA8A
    .word frame7_DA8A
anim7_C29C:
    .byte $12                               ; 프레임 마스크 $1, 속도 마스크 $2
    .word frame7_DBEC
    .word frame7_DBEC

; 판정 상자: 중심 dx, 폭, 중심 dy(발에서 위로), 높이 (px)
boxes_bank7:
    .byte $00,$00,$00,$00                   ; dx 0, w 0, dy 0, h 0
box7_C2A5:
    .byte $00,$10,$20,$40                   ; dx 0, w 16, dy 32, h 64
box7_C2A9:
    .byte $00,$0C,$17,$2E                   ; dx 0, w 12, dy 23, h 46
box7_C2AD:
    .byte $00,$10,$00,$10                   ; dx 0, w 16, dy 0, h 16
box7_C2B1:
    .byte $00,$10,$08,$10                   ; dx 0, w 16, dy 8, h 16
box7_C2B5:
    .byte $00,$10,$10,$20                   ; dx 0, w 16, dy 16, h 32
box7_C2B9:
    .byte $01,$12,$30,$20                   ; dx 1, w 18, dy 48, h 32
box7_C2BD:
    .byte $00,$3C,$10,$10                   ; dx 0, w 60, dy 16, h 16
box7_C2C1:
    .byte $FB,$10,$20,$40                   ; dx -5, w 16, dy 32, h 64
box7_C2C5:
    .byte $FF,$10,$1E,$3C                   ; dx -1, w 16, dy 30, h 60
box7_C2C9:
    .byte $20,$1E,$34,$08                   ; dx 32, w 30, dy 52, h 8
box7_C2CD:
    .byte $FB,$10,$1B,$36                   ; dx -5, w 16, dy 27, h 54
box7_C2D1:
    .byte $20,$1E,$14,$08                   ; dx 32, w 30, dy 20, h 8
box7_C2D5:
    .byte $FB,$10,$08,$10                   ; dx -5, w 16, dy 8, h 16
box7_C2D9:
    .byte $FB,$10,$18,$30                   ; dx -5, w 16, dy 24, h 48
box7_C2DD:
    .byte $FC,$08,$F8,$12                   ; dx -4, w 8, dy -8, h 18
box7_C2E1:
    .byte $28,$20,$34,$08                   ; dx 40, w 32, dy 52, h 8
box7_C2E5:
    .byte $26,$20,$14,$08                   ; dx 38, w 32, dy 20, h 8
box7_C2E9:
    .byte $F7,$10,$20,$40                   ; dx -9, w 16, dy 32, h 64
box7_C2ED:
    .byte $10,$10,$30,$08                   ; dx 16, w 16, dy 48, h 8
box7_C2F1:
    .byte $10,$10,$2D,$08                   ; dx 16, w 16, dy 45, h 8
box7_C2F5:
    .byte $F7,$10,$1B,$36                   ; dx -9, w 16, dy 27, h 54
box7_C2F9:
    .byte $10,$08,$20,$08                   ; dx 16, w 8, dy 32, h 8
box7_C2FD:
    .byte $10,$0C,$20,$0C                   ; dx 16, w 12, dy 32, h 12
box7_C301:
    .byte $FD,$10,$1E,$3C                   ; dx -3, w 16, dy 30, h 60
box7_C305:
    .byte $FB,$10,$1E,$3C                   ; dx -5, w 16, dy 30, h 60
box7_C309:
    .byte $20,$0C,$1E,$08                   ; dx 32, w 12, dy 30, h 8
box7_C30D:
    .byte $FF,$10,$20,$40                   ; dx -1, w 16, dy 32, h 64
box7_C311:
    .byte $FF,$14,$19,$32                   ; dx -1, w 20, dy 25, h 50
box7_C315:
    .byte $03,$10,$1C,$28                   ; dx 3, w 16, dy 28, h 40
box7_C319:
    .byte $FB,$30,$10,$10                   ; dx -5, w 48, dy 16, h 16
box7_C31D:
    .byte $00,$10,$00,$06                   ; dx 0, w 16, dy 0, h 6
box7_C321:
    .byte $00,$10,$10,$10                   ; dx 0, w 16, dy 16, h 16
box7_C325:
    .byte $00,$20,$10,$20                   ; dx 0, w 32, dy 16, h 32
box7_C329:
    .byte $00,$30,$18,$30                   ; dx 0, w 48, dy 24, h 48
box7_C32D:
    .byte $00,$40,$20,$40                   ; dx 0, w 64, dy 32, h 64
frame7_C331:
    .byte $0A                               ; 플래그 $00, 스프라이트 조각 10개
    .byte $C3,$F5,$00,$00,$8A,$00           ; 조각: y 195, x 245, 그림 번호 $0000, 속성 $008A
    .byte $C9,$F0,$01,$00,$88,$00           ; 조각: y 201, x 240, 그림 번호 $0001, 속성 $0088
    .byte $C9,$00,$02,$00,$88,$00           ; 조각: y 201, x 0, 그림 번호 $0002, 속성 $0088
    .byte $D9,$F0,$03,$00,$88,$00           ; 조각: y 217, x 240, 그림 번호 $0003, 속성 $0088
    .byte $D9,$00,$04,$00,$88,$00           ; 조각: y 217, x 0, 그림 번호 $0004, 속성 $0088
    .byte $E1,$F0,$05,$00,$89,$00           ; 조각: y 225, x 240, 그림 번호 $0005, 속성 $0089
    .byte $E1,$00,$06,$00,$89,$00           ; 조각: y 225, x 0, 그림 번호 $0006, 속성 $0089
    .byte $F1,$F0,$07,$00,$89,$00           ; 조각: y 241, x 240, 그림 번호 $0007, 속성 $0089
    .byte $F1,$00,$08,$00,$89,$00           ; 조각: y 241, x 0, 그림 번호 $0008, 속성 $0089
    .byte $D2,$F8,$09,$00,$89,$00           ; 조각: y 210, x 248, 그림 번호 $0009, 속성 $0089
    .word box7_C2A5                         ; 피격 상자
    .word box7_C2A5                         ; 공격 상자
frame7_C372:
    .byte $08                               ; 플래그 $00, 스프라이트 조각 8개
    .byte $C2,$F5,$00,$00,$8A,$00           ; 조각: y 194, x 245, 그림 번호 $0000, 속성 $008A
    .byte $C8,$F0,$0A,$00,$88,$00           ; 조각: y 200, x 240, 그림 번호 $000A, 속성 $0088
    .byte $C8,$00,$0B,$00,$88,$00           ; 조각: y 200, x 0, 그림 번호 $000B, 속성 $0088
    .byte $D8,$F0,$0C,$00,$88,$00           ; 조각: y 216, x 240, 그림 번호 $000C, 속성 $0088
    .byte $D8,$00,$0D,$00,$88,$00           ; 조각: y 216, x 0, 그림 번호 $000D, 속성 $0088
    .byte $D1,$F8,$09,$00,$89,$00           ; 조각: y 209, x 248, 그림 번호 $0009, 속성 $0089
    .byte $E1,$F8,$0E,$00,$89,$00           ; 조각: y 225, x 248, 그림 번호 $000E, 속성 $0089
    .byte $F1,$F8,$0F,$00,$89,$00           ; 조각: y 241, x 248, 그림 번호 $000F, 속성 $0089
    .word box7_C2A5                         ; 피격 상자
    .word box7_C2A5                         ; 공격 상자
frame7_C3A7:
    .byte $08                               ; 플래그 $00, 스프라이트 조각 8개
    .byte $C3,$F5,$00,$00,$8A,$00           ; 조각: y 195, x 245, 그림 번호 $0000, 속성 $008A
    .byte $C9,$F0,$10,$00,$88,$00           ; 조각: y 201, x 240, 그림 번호 $0010, 속성 $0088
    .byte $C9,$00,$11,$00,$88,$00           ; 조각: y 201, x 0, 그림 번호 $0011, 속성 $0088
    .byte $D9,$F0,$12,$00,$88,$00           ; 조각: y 217, x 240, 그림 번호 $0012, 속성 $0088
    .byte $D9,$00,$13,$00,$88,$00           ; 조각: y 217, x 0, 그림 번호 $0013, 속성 $0088
    .byte $F1,$F7,$14,$00,$89,$00           ; 조각: y 241, x 247, 그림 번호 $0014, 속성 $0089
    .byte $E1,$F8,$15,$00,$89,$00           ; 조각: y 225, x 248, 그림 번호 $0015, 속성 $0089
    .byte $D2,$F8,$09,$00,$89,$00           ; 조각: y 210, x 248, 그림 번호 $0009, 속성 $0089
    .word box7_C2A5                         ; 피격 상자
    .word box7_C2A5                         ; 공격 상자
frame7_C3DC:
    .byte $08                               ; 플래그 $00, 스프라이트 조각 8개
    .byte $C2,$F5,$00,$00,$8A,$00           ; 조각: y 194, x 245, 그림 번호 $0000, 속성 $008A
    .byte $C8,$F0,$0A,$00,$88,$00           ; 조각: y 200, x 240, 그림 번호 $000A, 속성 $0088
    .byte $C8,$00,$0B,$00,$88,$00           ; 조각: y 200, x 0, 그림 번호 $000B, 속성 $0088
    .byte $D8,$F0,$0C,$00,$88,$00           ; 조각: y 216, x 240, 그림 번호 $000C, 속성 $0088
    .byte $D8,$00,$0D,$00,$88,$00           ; 조각: y 216, x 0, 그림 번호 $000D, 속성 $0088
    .byte $F1,$F8,$16,$00,$89,$00           ; 조각: y 241, x 248, 그림 번호 $0016, 속성 $0089
    .byte $E1,$F8,$17,$00,$89,$00           ; 조각: y 225, x 248, 그림 번호 $0017, 속성 $0089
    .byte $D1,$F8,$09,$00,$89,$00           ; 조각: y 209, x 248, 그림 번호 $0009, 속성 $0089
    .word box7_C2A5                         ; 피격 상자
    .word box7_C2A5                         ; 공격 상자
frame7_C411:
    .byte $00                               ; 플래그 $00, 스프라이트 조각 0개
    .word box7_C2A5                         ; 피격 상자
    .word box7_C2A5                         ; 공격 상자
frame7_C416:
    .byte $00                               ; 플래그 $00, 스프라이트 조각 0개
    .word box7_C2A5                         ; 피격 상자
    .word box7_C2A9                         ; 공격 상자
frame7_C41B:
    .byte $00                               ; 플래그 $00, 스프라이트 조각 0개
    .word box7_C2A5                         ; 피격 상자
    .word box7_C2A5                         ; 공격 상자
frame7_C420:
    .byte $00                               ; 플래그 $00, 스프라이트 조각 0개
    .word box7_C2A5                         ; 피격 상자
    .word box7_C2A9                         ; 공격 상자
frame7_C425:
    .byte $08                               ; 플래그 $00, 스프라이트 조각 8개
    .byte $C1,$F0,$18,$00,$8A,$00           ; 조각: y 193, x 240, 그림 번호 $0018, 속성 $008A
    .byte $C5,$E0,$19,$00,$8A,$00           ; 조각: y 197, x 224, 그림 번호 $0019, 속성 $008A
    .byte $C1,$00,$1A,$00,$88,$00           ; 조각: y 193, x 0, 그림 번호 $001A, 속성 $0088
    .byte $D1,$00,$1B,$00,$88,$00           ; 조각: y 209, x 0, 그림 번호 $001B, 속성 $0088
    .byte $D1,$F0,$1C,$00,$88,$00           ; 조각: y 209, x 240, 그림 번호 $001C, 속성 $0088
    .byte $F1,$F3,$1D,$00,$89,$00           ; 조각: y 241, x 243, 그림 번호 $001D, 속성 $0089
    .byte $E1,$F5,$1E,$00,$89,$00           ; 조각: y 225, x 245, 그림 번호 $001E, 속성 $0089
    .byte $D1,$F5,$1F,$00,$89,$00           ; 조각: y 209, x 245, 그림 번호 $001F, 속성 $0089
    .word box7_C2A5                         ; 피격 상자
frame7_C458:
    .byte $00                               ; 플래그 $00, 스프라이트 조각 0개
frame7_C459:
    .byte $07                               ; 플래그 $00, 스프라이트 조각 7개
    .byte $CB,$E7,$18,$00,$8A,$00           ; 조각: y 203, x 231, 그림 번호 $0018, 속성 $008A
    .byte $E9,$E9,$20,$00,$88,$00           ; 조각: y 233, x 233, 그림 번호 $0020, 속성 $0088
    .byte $CD,$F7,$21,$00,$88,$00           ; 조각: y 205, x 247, 그림 번호 $0021, 속성 $0088
    .byte $D9,$E9,$22,$00,$88,$00           ; 조각: y 217, x 233, 그림 번호 $0022, 속성 $0088
    .byte $E1,$F0,$23,$00,$89,$00           ; 조각: y 225, x 240, 그림 번호 $0023, 속성 $0089
    .byte $E1,$00,$24,$00,$89,$00           ; 조각: y 225, x 0, 그림 번호 $0024, 속성 $0089
    .byte $F1,$F7,$25,$00,$89,$00           ; 조각: y 241, x 247, 그림 번호 $0025, 속성 $0089
frame7_C484:
    .byte $09                               ; 플래그 $00, 스프라이트 조각 9개
    .byte $C3,$F4,$26,$00,$8A,$00           ; 조각: y 195, x 244, 그림 번호 $0026, 속성 $008A
    .byte $C9,$03,$27,$00,$88,$00           ; 조각: y 201, x 3, 그림 번호 $0027, 속성 $0088
    .byte $C9,$F3,$28,$00,$88,$00           ; 조각: y 201, x 243, 그림 번호 $0028, 속성 $0088
    .byte $D9,$F5,$29,$00,$88,$00           ; 조각: y 217, x 245, 그림 번호 $0029, 속성 $0088
    .byte $F1,$F0,$2A,$00,$89,$00           ; 조각: y 241, x 240, 그림 번호 $002A, 속성 $0089
    .byte $F1,$00,$2B,$00,$89,$00           ; 조각: y 241, x 0, 그림 번호 $002B, 속성 $0089
    .byte $E1,$F0,$2C,$00,$89,$00           ; 조각: y 225, x 240, 그림 번호 $002C, 속성 $0089
    .byte $E1,$00,$2D,$00,$89,$00           ; 조각: y 225, x 0, 그림 번호 $002D, 속성 $0089
    .byte $D1,$F4,$2E,$00,$89,$00           ; 조각: y 209, x 244, 그림 번호 $002E, 속성 $0089
    .word box7_C2A5                         ; 피격 상자
    .word box7_C2A5                         ; 공격 상자
frame7_C4BF:
    .byte $0A                               ; 플래그 $00, 스프라이트 조각 10개
    .byte $C1,$F6,$2F,$00,$8A,$00           ; 조각: y 193, x 246, 그림 번호 $002F, 속성 $008A
    .byte $C9,$F0,$30,$00,$88,$00           ; 조각: y 201, x 240, 그림 번호 $0030, 속성 $0088
    .byte $C9,$00,$31,$00,$88,$00           ; 조각: y 201, x 0, 그림 번호 $0031, 속성 $0088
    .byte $D9,$F0,$32,$00,$88,$00           ; 조각: y 217, x 240, 그림 번호 $0032, 속성 $0088
    .byte $D9,$00,$33,$00,$88,$00           ; 조각: y 217, x 0, 그림 번호 $0033, 속성 $0088
    .byte $F1,$F0,$34,$00,$89,$00           ; 조각: y 241, x 240, 그림 번호 $0034, 속성 $0089
    .byte $F1,$00,$35,$00,$89,$00           ; 조각: y 241, x 0, 그림 번호 $0035, 속성 $0089
    .byte $E1,$F0,$36,$00,$89,$00           ; 조각: y 225, x 240, 그림 번호 $0036, 속성 $0089
    .byte $E1,$00,$37,$00,$89,$00           ; 조각: y 225, x 0, 그림 번호 $0037, 속성 $0089
    .byte $D1,$F8,$38,$00,$89,$00           ; 조각: y 209, x 248, 그림 번호 $0038, 속성 $0089
frame7_C4FC:
    .byte $0A                               ; 플래그 $00, 스프라이트 조각 10개
    .byte $C1,$F6,$2F,$00,$8A,$00           ; 조각: y 193, x 246, 그림 번호 $002F, 속성 $008A
    .byte $C9,$F0,$30,$00,$88,$00           ; 조각: y 201, x 240, 그림 번호 $0030, 속성 $0088
    .byte $C9,$00,$31,$00,$88,$00           ; 조각: y 201, x 0, 그림 번호 $0031, 속성 $0088
    .byte $D9,$F0,$32,$00,$88,$00           ; 조각: y 217, x 240, 그림 번호 $0032, 속성 $0088
    .byte $D9,$00,$33,$00,$88,$00           ; 조각: y 217, x 0, 그림 번호 $0033, 속성 $0088
    .byte $D1,$F8,$38,$00,$89,$00           ; 조각: y 209, x 248, 그림 번호 $0038, 속성 $0089
    .byte $E1,$F0,$39,$00,$89,$00           ; 조각: y 225, x 240, 그림 번호 $0039, 속성 $0089
    .byte $E1,$00,$3A,$00,$89,$00           ; 조각: y 225, x 0, 그림 번호 $003A, 속성 $0089
    .byte $F1,$F0,$3B,$00,$89,$00           ; 조각: y 241, x 240, 그림 번호 $003B, 속성 $0089
    .byte $F1,$00,$3C,$00,$89,$00           ; 조각: y 241, x 0, 그림 번호 $003C, 속성 $0089
frame7_C539:
    .byte $0A                               ; 플래그 $00, 스프라이트 조각 10개
    .byte $C1,$F6,$2F,$00,$8A,$00           ; 조각: y 193, x 246, 그림 번호 $002F, 속성 $008A
    .byte $C9,$F0,$30,$00,$88,$00           ; 조각: y 201, x 240, 그림 번호 $0030, 속성 $0088
    .byte $C9,$00,$31,$00,$88,$00           ; 조각: y 201, x 0, 그림 번호 $0031, 속성 $0088
    .byte $D9,$F0,$32,$00,$88,$00           ; 조각: y 217, x 240, 그림 번호 $0032, 속성 $0088
    .byte $D9,$00,$33,$00,$88,$00           ; 조각: y 217, x 0, 그림 번호 $0033, 속성 $0088
    .byte $D1,$F8,$38,$00,$89,$00           ; 조각: y 209, x 248, 그림 번호 $0038, 속성 $0089
    .byte $E1,$F0,$3D,$00,$89,$00           ; 조각: y 225, x 240, 그림 번호 $003D, 속성 $0089
    .byte $E1,$00,$3E,$00,$89,$00           ; 조각: y 225, x 0, 그림 번호 $003E, 속성 $0089
    .byte $F1,$F0,$3F,$00,$89,$00           ; 조각: y 241, x 240, 그림 번호 $003F, 속성 $0089
    .byte $F1,$00,$40,$00,$89,$00           ; 조각: y 241, x 0, 그림 번호 $0040, 속성 $0089
frame7_C576:
    .byte $0A                               ; 플래그 $00, 스프라이트 조각 10개
    .byte $C1,$F6,$2F,$00,$8A,$00           ; 조각: y 193, x 246, 그림 번호 $002F, 속성 $008A
    .byte $C9,$F0,$30,$00,$88,$00           ; 조각: y 201, x 240, 그림 번호 $0030, 속성 $0088
    .byte $C9,$00,$31,$00,$88,$00           ; 조각: y 201, x 0, 그림 번호 $0031, 속성 $0088
    .byte $D9,$F0,$32,$00,$88,$00           ; 조각: y 217, x 240, 그림 번호 $0032, 속성 $0088
    .byte $D9,$00,$33,$00,$88,$00           ; 조각: y 217, x 0, 그림 번호 $0033, 속성 $0088
    .byte $D1,$F8,$38,$00,$89,$00           ; 조각: y 209, x 248, 그림 번호 $0038, 속성 $0089
    .byte $E1,$F0,$41,$00,$89,$00           ; 조각: y 225, x 240, 그림 번호 $0041, 속성 $0089
    .byte $E1,$00,$42,$00,$89,$00           ; 조각: y 225, x 0, 그림 번호 $0042, 속성 $0089
    .byte $F1,$F0,$43,$00,$89,$00           ; 조각: y 241, x 240, 그림 번호 $0043, 속성 $0089
    .byte $F1,$00,$44,$00,$89,$00           ; 조각: y 241, x 0, 그림 번호 $0044, 속성 $0089
frame7_C5B3:
    .byte $09                               ; 플래그 $00, 스프라이트 조각 9개
    .byte $CD,$F6,$2F,$00,$8A,$00           ; 조각: y 205, x 246, 그림 번호 $002F, 속성 $008A
    .byte $E5,$00,$33,$00,$88,$00           ; 조각: y 229, x 0, 그림 번호 $0033, 속성 $0088
    .byte $D5,$00,$31,$00,$88,$00           ; 조각: y 213, x 0, 그림 번호 $0031, 속성 $0088
    .byte $D5,$F0,$30,$00,$88,$00           ; 조각: y 213, x 240, 그림 번호 $0030, 속성 $0088
    .byte $E5,$F0,$32,$00,$88,$00           ; 조각: y 229, x 240, 그림 번호 $0032, 속성 $0088
    .byte $E1,$F0,$45,$00,$89,$00           ; 조각: y 225, x 240, 그림 번호 $0045, 속성 $0089
    .byte $E1,$00,$46,$00,$89,$00           ; 조각: y 225, x 0, 그림 번호 $0046, 속성 $0089
    .byte $F1,$F0,$47,$00,$89,$00           ; 조각: y 241, x 240, 그림 번호 $0047, 속성 $0089
    .byte $F1,$00,$48,$00,$89,$00           ; 조각: y 241, x 0, 그림 번호 $0048, 속성 $0089
frame7_C5EA:
    .byte $0B                               ; 플래그 $00, 스프라이트 조각 11개
    .byte $C1,$F6,$49,$00,$8A,$00           ; 조각: y 193, x 246, 그림 번호 $0049, 속성 $008A
    .byte $BF,$03,$4A,$00,$88,$00           ; 조각: y 191, x 3, 그림 번호 $004A, 속성 $0088
    .byte $CF,$03,$4B,$00,$88,$00           ; 조각: y 207, x 3, 그림 번호 $004B, 속성 $0088
    .byte $CF,$F3,$4C,$00,$88,$00           ; 조각: y 207, x 243, 그림 번호 $004C, 속성 $0088
    .byte $BF,$F3,$4D,$00,$88,$00           ; 조각: y 191, x 243, 그림 번호 $004D, 속성 $0088
    .byte $C7,$E3,$4E,$00,$88,$00           ; 조각: y 199, x 227, 그림 번호 $004E, 속성 $0088
    .byte $D1,$F0,$4F,$00,$89,$00           ; 조각: y 209, x 240, 그림 번호 $004F, 속성 $0089
    .byte $D1,$00,$50,$00,$89,$00           ; 조각: y 209, x 0, 그림 번호 $0050, 속성 $0089
    .byte $E1,$F0,$51,$00,$89,$00           ; 조각: y 225, x 240, 그림 번호 $0051, 속성 $0089
    .byte $E1,$00,$52,$00,$89,$00           ; 조각: y 225, x 0, 그림 번호 $0052, 속성 $0089
    .byte $F1,$FE,$53,$00,$89,$00           ; 조각: y 241, x 254, 그림 번호 $0053, 속성 $0089
frame7_C62D:
    .byte $0A                               ; 플래그 $00, 스프라이트 조각 10개
    .byte $F1,$F6,$54,$00,$8A,$00           ; 조각: y 241, x 246, 그림 번호 $0054, 속성 $008A
    .byte $EE,$03,$55,$00,$88,$00           ; 조각: y 238, x 3, 그림 번호 $0055, 속성 $0088
    .byte $FE,$03,$56,$00,$88,$00           ; 조각: y 254, x 3, 그림 번호 $0056, 속성 $0088
    .byte $F6,$E3,$57,$00,$88,$00           ; 조각: y 246, x 227, 그림 번호 $0057, 속성 $0088
    .byte $FB,$F3,$58,$00,$88,$00           ; 조각: y 251, x 243, 그림 번호 $0058, 속성 $0088
    .byte $01,$F0,$59,$00,$89,$00           ; 조각: y 1, x 240, 그림 번호 $0059, 속성 $0089
    .byte $01,$00,$5A,$00,$89,$00           ; 조각: y 1, x 0, 그림 번호 $005A, 속성 $0089
    .byte $11,$F0,$5B,$00,$89,$00           ; 조각: y 17, x 240, 그림 번호 $005B, 속성 $0089
    .byte $11,$00,$5C,$00,$89,$00           ; 조각: y 17, x 0, 그림 번호 $005C, 속성 $0089
    .byte $21,$FE,$5D,$00,$89,$00           ; 조각: y 33, x 254, 그림 번호 $005D, 속성 $0089
frame7_C66A:
    .byte $09                               ; 플래그 $00, 스프라이트 조각 9개
    .byte $F4,$F6,$54,$00,$8A,$00           ; 조각: y 244, x 246, 그림 번호 $0054, 속성 $008A
    .byte $F1,$00,$5E,$00,$88,$00           ; 조각: y 241, x 0, 그림 번호 $005E, 속성 $0088
    .byte $01,$F0,$5F,$00,$88,$00           ; 조각: y 1, x 240, 그림 번호 $005F, 속성 $0088
    .byte $01,$00,$60,$00,$88,$00           ; 조각: y 1, x 0, 그림 번호 $0060, 속성 $0088
    .byte $F1,$F0,$61,$00,$88,$00           ; 조각: y 241, x 240, 그림 번호 $0061, 속성 $0088
    .byte $0F,$F0,$62,$00,$89,$00           ; 조각: y 15, x 240, 그림 번호 $0062, 속성 $0089
    .byte $1F,$F0,$63,$00,$89,$00           ; 조각: y 31, x 240, 그림 번호 $0063, 속성 $0089
    .byte $0F,$00,$64,$00,$89,$00           ; 조각: y 15, x 0, 그림 번호 $0064, 속성 $0089
    .byte $1F,$00,$65,$00,$89,$00           ; 조각: y 31, x 0, 그림 번호 $0065, 속성 $0089
    .word box7_C2AD                         ; 피격 상자
    .word box7_C2AD                         ; 공격 상자
frame7_C6A5:
    .byte $09                               ; 플래그 $00, 스프라이트 조각 9개
    .byte $E9,$F0,$66,$00,$88,$00           ; 조각: y 233, x 240, 그림 번호 $0066, 속성 $0088
    .byte $E9,$00,$67,$00,$88,$00           ; 조각: y 233, x 0, 그림 번호 $0067, 속성 $0088
    .byte $F9,$00,$68,$00,$88,$00           ; 조각: y 249, x 0, 그림 번호 $0068, 속성 $0088
    .byte $F9,$F0,$69,$00,$88,$00           ; 조각: y 249, x 240, 그림 번호 $0069, 속성 $0088
    .byte $E6,$F6,$54,$00,$8A,$00           ; 조각: y 230, x 246, 그림 번호 $0054, 속성 $008A
    .byte $F6,$00,$6A,$00,$89,$00           ; 조각: y 246, x 0, 그림 번호 $006A, 속성 $0089
    .byte $06,$00,$6B,$00,$89,$00           ; 조각: y 6, x 0, 그림 번호 $006B, 속성 $0089
    .byte $F4,$F6,$6C,$00,$89,$00           ; 조각: y 244, x 246, 그림 번호 $006C, 속성 $0089
    .byte $04,$F0,$6D,$00,$89,$00           ; 조각: y 4, x 240, 그림 번호 $006D, 속성 $0089
    .word box7_C2B1                         ; 피격 상자
frame7_C6DE:
    .byte $0A                               ; 플래그 $00, 스프라이트 조각 10개
    .byte $C3,$F4,$26,$00,$8A,$00           ; 조각: y 195, x 244, 그림 번호 $0026, 속성 $008A
    .byte $CC,$F0,$6E,$00,$88,$00           ; 조각: y 204, x 240, 그림 번호 $006E, 속성 $0088
    .byte $DC,$F0,$6F,$00,$88,$00           ; 조각: y 220, x 240, 그림 번호 $006F, 속성 $0088
    .byte $CC,$00,$70,$00,$88,$00           ; 조각: y 204, x 0, 그림 번호 $0070, 속성 $0088
    .byte $DC,$00,$71,$00,$88,$00           ; 조각: y 220, x 0, 그림 번호 $0071, 속성 $0088
    .byte $F1,$F0,$2A,$00,$89,$00           ; 조각: y 241, x 240, 그림 번호 $002A, 속성 $0089
    .byte $F1,$00,$2B,$00,$89,$00           ; 조각: y 241, x 0, 그림 번호 $002B, 속성 $0089
    .byte $E1,$F0,$2C,$00,$89,$00           ; 조각: y 225, x 240, 그림 번호 $002C, 속성 $0089
    .byte $E1,$00,$2D,$00,$89,$00           ; 조각: y 225, x 0, 그림 번호 $002D, 속성 $0089
    .byte $D1,$F4,$2E,$00,$89,$00           ; 조각: y 209, x 244, 그림 번호 $002E, 속성 $0089
    .word box7_C2B5                         ; 피격 상자
frame7_C71D:
    .byte $0A                               ; 플래그 $00, 스프라이트 조각 10개
    .byte $C9,$F0,$72,$00,$88,$00           ; 조각: y 201, x 240, 그림 번호 $0072, 속성 $0088
    .byte $C9,$00,$73,$00,$88,$00           ; 조각: y 201, x 0, 그림 번호 $0073, 속성 $0088
    .byte $D9,$F0,$74,$00,$88,$00           ; 조각: y 217, x 240, 그림 번호 $0074, 속성 $0088
    .byte $D9,$00,$75,$00,$88,$00           ; 조각: y 217, x 0, 그림 번호 $0075, 속성 $0088
    .byte $C3,$F5,$00,$00,$87,$00           ; 조각: y 195, x 245, 그림 번호 $0000, 속성 $0087
    .byte $E1,$F0,$05,$00,$8B,$00           ; 조각: y 225, x 240, 그림 번호 $0005, 속성 $008B
    .byte $F1,$F0,$07,$00,$8B,$00           ; 조각: y 241, x 240, 그림 번호 $0007, 속성 $008B
    .byte $F1,$00,$08,$00,$8B,$00           ; 조각: y 241, x 0, 그림 번호 $0008, 속성 $008B
    .byte $E1,$00,$06,$00,$8B,$00           ; 조각: y 225, x 0, 그림 번호 $0006, 속성 $008B
    .byte $D2,$F8,$09,$00,$8B,$00           ; 조각: y 210, x 248, 그림 번호 $0009, 속성 $008B
    .word box7_C2C1                         ; 피격 상자
frame7_C75C:
    .byte $08                               ; 플래그 $00, 스프라이트 조각 8개
    .byte $C8,$F0,$76,$00,$88,$00           ; 조각: y 200, x 240, 그림 번호 $0076, 속성 $0088
    .byte $C8,$00,$77,$00,$88,$00           ; 조각: y 200, x 0, 그림 번호 $0077, 속성 $0088
    .byte $D8,$F0,$78,$00,$88,$00           ; 조각: y 216, x 240, 그림 번호 $0078, 속성 $0088
    .byte $D8,$00,$79,$00,$88,$00           ; 조각: y 216, x 0, 그림 번호 $0079, 속성 $0088
    .byte $C2,$F5,$00,$00,$87,$00           ; 조각: y 194, x 245, 그림 번호 $0000, 속성 $0087
    .byte $F1,$F8,$0F,$00,$8B,$00           ; 조각: y 241, x 248, 그림 번호 $000F, 속성 $008B
    .byte $E1,$F8,$0E,$00,$8B,$00           ; 조각: y 225, x 248, 그림 번호 $000E, 속성 $008B
    .byte $D1,$F8,$09,$00,$8B,$00           ; 조각: y 209, x 248, 그림 번호 $0009, 속성 $008B
    .word box7_C2C1                         ; 피격 상자
frame7_C78F:
    .byte $08                               ; 플래그 $00, 스프라이트 조각 8개
    .byte $C9,$F0,$7A,$00,$88,$00           ; 조각: y 201, x 240, 그림 번호 $007A, 속성 $0088
    .byte $C9,$00,$7B,$00,$88,$00           ; 조각: y 201, x 0, 그림 번호 $007B, 속성 $0088
    .byte $D9,$F0,$7C,$00,$88,$00           ; 조각: y 217, x 240, 그림 번호 $007C, 속성 $0088
    .byte $D9,$00,$7D,$00,$88,$00           ; 조각: y 217, x 0, 그림 번호 $007D, 속성 $0088
    .byte $C3,$F5,$00,$00,$87,$00           ; 조각: y 195, x 245, 그림 번호 $0000, 속성 $0087
    .byte $D2,$F8,$09,$00,$8B,$00           ; 조각: y 210, x 248, 그림 번호 $0009, 속성 $008B
    .byte $E1,$F8,$15,$00,$8B,$00           ; 조각: y 225, x 248, 그림 번호 $0015, 속성 $008B
    .byte $F1,$F7,$14,$00,$8B,$00           ; 조각: y 241, x 247, 그림 번호 $0014, 속성 $008B
    .word box7_C2C1                         ; 피격 상자
frame7_C7C2:
    .byte $08                               ; 플래그 $00, 스프라이트 조각 8개
    .byte $C8,$F0,$76,$00,$88,$00           ; 조각: y 200, x 240, 그림 번호 $0076, 속성 $0088
    .byte $C8,$00,$77,$00,$88,$00           ; 조각: y 200, x 0, 그림 번호 $0077, 속성 $0088
    .byte $D8,$F0,$78,$00,$88,$00           ; 조각: y 216, x 240, 그림 번호 $0078, 속성 $0088
    .byte $D8,$00,$79,$00,$88,$00           ; 조각: y 216, x 0, 그림 번호 $0079, 속성 $0088
    .byte $C2,$F5,$00,$00,$87,$00           ; 조각: y 194, x 245, 그림 번호 $0000, 속성 $0087
    .byte $F1,$F8,$16,$00,$8B,$00           ; 조각: y 241, x 248, 그림 번호 $0016, 속성 $008B
    .byte $E1,$F8,$17,$00,$8B,$00           ; 조각: y 225, x 248, 그림 번호 $0017, 속성 $008B
    .byte $D1,$F8,$09,$00,$8B,$00           ; 조각: y 209, x 248, 그림 번호 $0009, 속성 $008B
    .word box7_C2C1                         ; 피격 상자
frame7_C7F5:
    .byte $0A                               ; 플래그 $00, 스프라이트 조각 10개
    .byte $C9,$F0,$7E,$00,$88,$00           ; 조각: y 201, x 240, 그림 번호 $007E, 속성 $0088
    .byte $C9,$00,$7F,$00,$88,$00           ; 조각: y 201, x 0, 그림 번호 $007F, 속성 $0088
    .byte $D9,$F0,$80,$00,$88,$00           ; 조각: y 217, x 240, 그림 번호 $0080, 속성 $0088
    .byte $D9,$00,$81,$00,$88,$00           ; 조각: y 217, x 0, 그림 번호 $0081, 속성 $0088
    .byte $C3,$F6,$00,$00,$87,$00           ; 조각: y 195, x 246, 그림 번호 $0000, 속성 $0087
    .byte $F1,$F0,$82,$00,$8B,$00           ; 조각: y 241, x 240, 그림 번호 $0082, 속성 $008B
    .byte $F1,$00,$83,$00,$8B,$00           ; 조각: y 241, x 0, 그림 번호 $0083, 속성 $008B
    .byte $E1,$F0,$84,$00,$8B,$00           ; 조각: y 225, x 240, 그림 번호 $0084, 속성 $008B
    .byte $E1,$00,$85,$00,$8B,$00           ; 조각: y 225, x 0, 그림 번호 $0085, 속성 $008B
    .byte $D2,$F8,$86,$00,$8B,$00           ; 조각: y 210, x 248, 그림 번호 $0086, 속성 $008B
    .word box7_C2C1                         ; 피격 상자
    .word boxes_bank7                       ; 공격 상자
frame7_C836:
    .byte $08                               ; 플래그 $00, 스프라이트 조각 8개
    .byte $C8,$00,$87,$00,$88,$00           ; 조각: y 200, x 0, 그림 번호 $0087, 속성 $0088
    .byte $C8,$F0,$88,$00,$88,$00           ; 조각: y 200, x 240, 그림 번호 $0088, 속성 $0088
    .byte $D8,$F2,$89,$00,$88,$00           ; 조각: y 216, x 242, 그림 번호 $0089, 속성 $0088
    .byte $D8,$02,$8A,$00,$88,$00           ; 조각: y 216, x 2, 그림 번호 $008A, 속성 $0088
    .byte $C2,$F6,$00,$00,$87,$00           ; 조각: y 194, x 246, 그림 번호 $0000, 속성 $0087
    .byte $F1,$F8,$0F,$00,$8B,$00           ; 조각: y 241, x 248, 그림 번호 $000F, 속성 $008B
    .byte $E1,$F8,$0E,$00,$8B,$00           ; 조각: y 225, x 248, 그림 번호 $000E, 속성 $008B
    .byte $D1,$F8,$09,$00,$8B,$00           ; 조각: y 209, x 248, 그림 번호 $0009, 속성 $008B
    .word box7_C2C1                         ; 피격 상자
frame7_C869:
    .byte $08                               ; 플래그 $00, 스프라이트 조각 8개
    .byte $C3,$F2,$8B,$00,$88,$00           ; 조각: y 195, x 242, 그림 번호 $008B, 속성 $0088
    .byte $C3,$02,$8C,$00,$88,$00           ; 조각: y 195, x 2, 그림 번호 $008C, 속성 $0088
    .byte $D3,$F2,$8D,$00,$88,$00           ; 조각: y 211, x 242, 그림 번호 $008D, 속성 $0088
    .byte $D3,$02,$8E,$00,$88,$00           ; 조각: y 211, x 2, 그림 번호 $008E, 속성 $0088
    .byte $C3,$F7,$8F,$00,$87,$00           ; 조각: y 195, x 247, 그림 번호 $008F, 속성 $0087
    .byte $F1,$F7,$14,$00,$8B,$00           ; 조각: y 241, x 247, 그림 번호 $0014, 속성 $008B
    .byte $E1,$F8,$15,$00,$8B,$00           ; 조각: y 225, x 248, 그림 번호 $0015, 속성 $008B
    .byte $D2,$F8,$09,$00,$8B,$00           ; 조각: y 210, x 248, 그림 번호 $0009, 속성 $008B
    .word box7_C2C1                         ; 피격 상자
frame7_C89C:
    .byte $08                               ; 플래그 $00, 스프라이트 조각 8개
    .byte $C8,$00,$87,$00,$88,$00           ; 조각: y 200, x 0, 그림 번호 $0087, 속성 $0088
    .byte $C8,$F0,$88,$00,$88,$00           ; 조각: y 200, x 240, 그림 번호 $0088, 속성 $0088
    .byte $D8,$F2,$89,$00,$88,$00           ; 조각: y 216, x 242, 그림 번호 $0089, 속성 $0088
    .byte $D8,$02,$8A,$00,$88,$00           ; 조각: y 216, x 2, 그림 번호 $008A, 속성 $0088
    .byte $C2,$F6,$00,$00,$87,$00           ; 조각: y 194, x 246, 그림 번호 $0000, 속성 $0087
    .byte $F1,$F8,$16,$00,$8B,$00           ; 조각: y 241, x 248, 그림 번호 $0016, 속성 $008B
    .byte $E1,$F8,$17,$00,$8B,$00           ; 조각: y 225, x 248, 그림 번호 $0017, 속성 $008B
    .byte $D1,$F8,$09,$00,$8B,$00           ; 조각: y 209, x 248, 그림 번호 $0009, 속성 $008B
    .word box7_C2C1                         ; 피격 상자
frame7_C8CF:
    .byte $0C                               ; 플래그 $00, 스프라이트 조각 12개
    .byte $C7,$0B,$90,$00,$88,$00           ; 조각: y 199, x 11, 그림 번호 $0090, 속성 $0088
    .byte $C7,$FB,$91,$00,$88,$00           ; 조각: y 199, x 251, 그림 번호 $0091, 속성 $0088
    .byte $CF,$F6,$92,$00,$88,$00           ; 조각: y 207, x 246, 그림 번호 $0092, 속성 $0088
    .byte $C8,$EB,$93,$00,$88,$00           ; 조각: y 200, x 235, 그림 번호 $0093, 속성 $0088
    .byte $B8,$E8,$94,$00,$88,$00           ; 조각: y 184, x 232, 그림 번호 $0094, 속성 $0088
    .byte $B8,$D8,$95,$00,$88,$00           ; 조각: y 184, x 216, 그림 번호 $0095, 속성 $0088
    .byte $C4,$F5,$00,$00,$87,$00           ; 조각: y 196, x 245, 그림 번호 $0000, 속성 $0087
    .byte $F1,$F0,$82,$00,$8B,$00           ; 조각: y 241, x 240, 그림 번호 $0082, 속성 $008B
    .byte $F1,$00,$83,$00,$8B,$00           ; 조각: y 241, x 0, 그림 번호 $0083, 속성 $008B
    .byte $E1,$F0,$84,$00,$8B,$00           ; 조각: y 225, x 240, 그림 번호 $0084, 속성 $008B
    .byte $E1,$00,$85,$00,$8B,$00           ; 조각: y 225, x 0, 그림 번호 $0085, 속성 $008B
    .byte $D2,$F8,$86,$00,$8B,$00           ; 조각: y 210, x 248, 그림 번호 $0086, 속성 $008B
    .word box7_C2C1                         ; 피격 상자
    .word boxes_bank7                       ; 공격 상자
frame7_C91C:
    .byte $09                               ; 플래그 $00, 스프라이트 조각 9개
    .byte $CA,$FA,$96,$00,$88,$00           ; 조각: y 202, x 250, 그림 번호 $0096, 속성 $0088
    .byte $DA,$FA,$97,$00,$88,$00           ; 조각: y 218, x 250, 그림 번호 $0097, 속성 $0088
    .byte $CE,$0A,$98,$00,$88,$00           ; 조각: y 206, x 10, 그림 번호 $0098, 속성 $0088
    .byte $C4,$FA,$99,$00,$87,$00           ; 조각: y 196, x 250, 그림 번호 $0099, 속성 $0087
    .byte $F1,$04,$9A,$00,$8B,$00           ; 조각: y 241, x 4, 그림 번호 $009A, 속성 $008B
    .byte $F1,$F4,$9B,$00,$8B,$00           ; 조각: y 241, x 244, 그림 번호 $009B, 속성 $008B
    .byte $E1,$F4,$9C,$00,$8B,$00           ; 조각: y 225, x 244, 그림 번호 $009C, 속성 $008B
    .byte $E1,$04,$9D,$00,$8B,$00           ; 조각: y 225, x 4, 그림 번호 $009D, 속성 $008B
    .byte $D1,$FA,$9E,$00,$8B,$00           ; 조각: y 209, x 250, 그림 번호 $009E, 속성 $008B
    .word box7_C2C5                         ; 피격 상자
    .word boxes_bank7                       ; 공격 상자
frame7_C957:
    .byte $0B                               ; 플래그 $00, 스프라이트 조각 11개
    .byte $C9,$20,$9F,$00,$88,$00           ; 조각: y 201, x 32, 그림 번호 $009F, 속성 $0088
    .byte $C9,$10,$A0,$00,$88,$00           ; 조각: y 201, x 16, 그림 번호 $00A0, 속성 $0088
    .byte $D2,$FD,$A1,$00,$88,$00           ; 조각: y 210, x 253, 그림 번호 $00A1, 속성 $0088
    .byte $C2,$FD,$A2,$00,$88,$00           ; 조각: y 194, x 253, 그림 번호 $00A2, 속성 $0088
    .byte $D2,$08,$A3,$00,$88,$00           ; 조각: y 210, x 8, 그림 번호 $00A3, 속성 $0088
    .byte $C3,$FD,$99,$00,$87,$00           ; 조각: y 195, x 253, 그림 번호 $0099, 속성 $0087
    .byte $F1,$04,$A4,$00,$8B,$00           ; 조각: y 241, x 4, 그림 번호 $00A4, 속성 $008B
    .byte $F1,$F4,$A5,$00,$8B,$00           ; 조각: y 241, x 244, 그림 번호 $00A5, 속성 $008B
    .byte $E1,$F4,$A6,$00,$8B,$00           ; 조각: y 225, x 244, 그림 번호 $00A6, 속성 $008B
    .byte $E1,$04,$A7,$00,$8B,$00           ; 조각: y 225, x 4, 그림 번호 $00A7, 속성 $008B
    .byte $D1,$FC,$A8,$00,$8B,$00           ; 조각: y 209, x 252, 그림 번호 $00A8, 속성 $008B
    .word box7_C2C5                         ; 피격 상자
    .word box7_C2C9                         ; 공격 상자
frame7_C99E:
    .byte $00                               ; 플래그 $00, 스프라이트 조각 0개
    .word box7_C2CD                         ; 피격 상자
    .word boxes_bank7                       ; 공격 상자
frame7_C9A3:
    .byte $00                               ; 플래그 $00, 스프라이트 조각 0개
    .word box7_C2CD                         ; 피격 상자
    .word boxes_bank7                       ; 공격 상자
frame7_C9A8:
    .byte $00                               ; 플래그 $00, 스프라이트 조각 0개
    .word box7_C2CD                         ; 피격 상자
    .word box7_C2D1                         ; 공격 상자
frame7_C9AD:
    .byte $0C                               ; 플래그 $00, 스프라이트 조각 12개
    .byte $C1,$DE,$A9,$00,$87,$00           ; 조각: y 193, x 222, 그림 번호 $00A9, 속성 $0087
    .byte $C1,$EE,$AA,$00,$87,$00           ; 조각: y 193, x 238, 그림 번호 $00AA, 속성 $0087
    .byte $CB,$F4,$AB,$00,$88,$00           ; 조각: y 203, x 244, 그림 번호 $00AB, 속성 $0088
    .byte $CD,$E4,$AC,$00,$88,$00           ; 조각: y 205, x 228, 그림 번호 $00AC, 속성 $0088
    .byte $DD,$E4,$AD,$00,$88,$00           ; 조각: y 221, x 228, 그림 번호 $00AD, 속성 $0088
    .byte $ED,$E0,$AE,$00,$88,$00           ; 조각: y 237, x 224, 그림 번호 $00AE, 속성 $0088
    .byte $DB,$F4,$AF,$00,$88,$00           ; 조각: y 219, x 244, 그림 번호 $00AF, 속성 $0088
    .byte $F1,$EC,$B0,$00,$8B,$00           ; 조각: y 241, x 236, 그림 번호 $00B0, 속성 $008B
    .byte $E1,$EC,$B1,$00,$8B,$00           ; 조각: y 225, x 236, 그림 번호 $00B1, 속성 $008B
    .byte $F1,$FC,$B2,$00,$8B,$00           ; 조각: y 241, x 252, 그림 번호 $00B2, 속성 $008B
    .byte $E1,$FC,$B3,$00,$8B,$00           ; 조각: y 225, x 252, 그림 번호 $00B3, 속성 $008B
    .byte $D1,$F0,$B4,$00,$8B,$00           ; 조각: y 209, x 240, 그림 번호 $00B4, 속성 $008B
frame7_C9F6:
    .byte $00                               ; 플래그 $00, 스프라이트 조각 0개
frame7_C9F7:
    .byte $00                               ; 플래그 $00, 스프라이트 조각 0개
frame7_C9F8:
    .byte $0B                               ; 플래그 $00, 스프라이트 조각 11개
    .byte $CB,$F6,$B5,$00,$87,$00           ; 조각: y 203, x 246, 그림 번호 $00B5, 속성 $0087
    .byte $CA,$08,$B6,$00,$87,$00           ; 조각: y 202, x 8, 그림 번호 $00B6, 속성 $0087
    .byte $D2,$FB,$B7,$00,$88,$00           ; 조각: y 210, x 251, 그림 번호 $00B7, 속성 $0088
    .byte $D2,$EB,$B8,$00,$88,$00           ; 조각: y 210, x 235, 그림 번호 $00B8, 속성 $0088
    .byte $E2,$EB,$B9,$00,$88,$00           ; 조각: y 226, x 235, 그림 번호 $00B9, 속성 $0088
    .byte $D7,$E0,$BA,$00,$88,$00           ; 조각: y 215, x 224, 그림 번호 $00BA, 속성 $0088
    .byte $F1,$EC,$B0,$00,$8B,$00           ; 조각: y 241, x 236, 그림 번호 $00B0, 속성 $008B
    .byte $E1,$EC,$B1,$00,$8B,$00           ; 조각: y 225, x 236, 그림 번호 $00B1, 속성 $008B
    .byte $F1,$FC,$B2,$00,$8B,$00           ; 조각: y 241, x 252, 그림 번호 $00B2, 속성 $008B
    .byte $E1,$FC,$B3,$00,$8B,$00           ; 조각: y 225, x 252, 그림 번호 $00B3, 속성 $008B
    .byte $D1,$F0,$B4,$00,$8B,$00           ; 조각: y 209, x 240, 그림 번호 $00B4, 속성 $008B
frame7_CA3B:
    .byte $8A                               ; 플래그 $80, 스프라이트 조각 10개
    .byte $C8,$FA,$BB,$00,$87,$00           ; 조각: y 200, x 250, 그림 번호 $00BB, 속성 $0087
    .byte $DB,$E8,$BC,$00,$88,$00           ; 조각: y 219, x 232, 그림 번호 $00BC, 속성 $0088
    .byte $D2,$F0,$BD,$00,$88,$00           ; 조각: y 210, x 240, 그림 번호 $00BD, 속성 $0088
    .byte $D2,$00,$BE,$00,$88,$00           ; 조각: y 210, x 0, 그림 번호 $00BE, 속성 $0088
    .byte $E1,$07,$BF,$00,$88,$00           ; 조각: y 225, x 7, 그림 번호 $00BF, 속성 $0088
    .byte $D9,$10,$C0,$00,$88,$00           ; 조각: y 217, x 16, 그림 번호 $00C0, 속성 $0088
    .byte $E1,$F0,$C1,$00,$8B,$00           ; 조각: y 225, x 240, 그림 번호 $00C1, 속성 $008B
    .byte $E1,$00,$C2,$00,$8B,$00           ; 조각: y 225, x 0, 그림 번호 $00C2, 속성 $008B
    .byte $F1,$F0,$C3,$00,$8B,$00           ; 조각: y 241, x 240, 그림 번호 $00C3, 속성 $008B
    .byte $F1,$00,$C4,$00,$8B,$00           ; 조각: y 241, x 0, 그림 번호 $00C4, 속성 $008B
frame7_CA78:
    .byte $8A                               ; 플래그 $80, 스프라이트 조각 10개
    .byte $C8,$FA,$C5,$00,$87,$00           ; 조각: y 200, x 250, 그림 번호 $00C5, 속성 $0087
    .byte $DB,$E8,$BC,$00,$88,$00           ; 조각: y 219, x 232, 그림 번호 $00BC, 속성 $0088
    .byte $D2,$F0,$BD,$00,$88,$00           ; 조각: y 210, x 240, 그림 번호 $00BD, 속성 $0088
    .byte $D2,$00,$BE,$00,$88,$00           ; 조각: y 210, x 0, 그림 번호 $00BE, 속성 $0088
    .byte $E1,$07,$BF,$00,$88,$00           ; 조각: y 225, x 7, 그림 번호 $00BF, 속성 $0088
    .byte $D9,$10,$C0,$00,$88,$00           ; 조각: y 217, x 16, 그림 번호 $00C0, 속성 $0088
    .byte $E1,$F0,$C1,$00,$8B,$00           ; 조각: y 225, x 240, 그림 번호 $00C1, 속성 $008B
    .byte $E1,$00,$C2,$00,$8B,$00           ; 조각: y 225, x 0, 그림 번호 $00C2, 속성 $008B
    .byte $F1,$F0,$C3,$00,$8B,$00           ; 조각: y 241, x 240, 그림 번호 $00C3, 속성 $008B
    .byte $F1,$00,$C4,$00,$8B,$00           ; 조각: y 241, x 0, 그림 번호 $00C4, 속성 $008B
    .word box7_C2D5                         ; 피격 상자
frame7_CAB7:
    .byte $8A                               ; 플래그 $80, 스프라이트 조각 10개
    .byte $C8,$F6,$49,$00,$87,$00           ; 조각: y 200, x 246, 그림 번호 $0049, 속성 $0087
    .byte $DB,$E8,$BC,$00,$88,$00           ; 조각: y 219, x 232, 그림 번호 $00BC, 속성 $0088
    .byte $D2,$F0,$BD,$00,$88,$00           ; 조각: y 210, x 240, 그림 번호 $00BD, 속성 $0088
    .byte $D2,$00,$BE,$00,$88,$00           ; 조각: y 210, x 0, 그림 번호 $00BE, 속성 $0088
    .byte $E1,$07,$BF,$00,$88,$00           ; 조각: y 225, x 7, 그림 번호 $00BF, 속성 $0088
    .byte $D9,$10,$C0,$00,$88,$00           ; 조각: y 217, x 16, 그림 번호 $00C0, 속성 $0088
    .byte $E1,$F0,$C1,$00,$8B,$00           ; 조각: y 225, x 240, 그림 번호 $00C1, 속성 $008B
    .byte $E1,$00,$C2,$00,$8B,$00           ; 조각: y 225, x 0, 그림 번호 $00C2, 속성 $008B
    .byte $F1,$F0,$C3,$00,$8B,$00           ; 조각: y 241, x 240, 그림 번호 $00C3, 속성 $008B
    .byte $F1,$00,$C4,$00,$8B,$00           ; 조각: y 241, x 0, 그림 번호 $00C4, 속성 $008B
    .word box7_C2D5                         ; 피격 상자
frame7_CAF6:
    .byte $8C                               ; 플래그 $80, 스프라이트 조각 12개
    .byte $C2,$F5,$49,$00,$87,$00           ; 조각: y 194, x 245, 그림 번호 $0049, 속성 $0087
    .byte $C5,$E4,$C6,$00,$88,$00           ; 조각: y 197, x 228, 그림 번호 $00C6, 속성 $0088
    .byte $C1,$F4,$C7,$00,$88,$00           ; 조각: y 193, x 244, 그림 번호 $00C7, 속성 $0088
    .byte $D1,$F4,$C8,$00,$88,$00           ; 조각: y 209, x 244, 그림 번호 $00C8, 속성 $0088
    .byte $D1,$04,$C9,$00,$88,$00           ; 조각: y 209, x 4, 그림 번호 $00C9, 속성 $0088
    .byte $C1,$04,$CA,$00,$88,$00           ; 조각: y 193, x 4, 그림 번호 $00CA, 속성 $0088
    .byte $B1,$04,$CB,$00,$88,$00           ; 조각: y 177, x 4, 그림 번호 $00CB, 속성 $0088
    .byte $D1,$F0,$4F,$00,$8B,$00           ; 조각: y 209, x 240, 그림 번호 $004F, 속성 $008B
    .byte $D1,$00,$50,$00,$8B,$00           ; 조각: y 209, x 0, 그림 번호 $0050, 속성 $008B
    .byte $E1,$F0,$51,$00,$8B,$00           ; 조각: y 225, x 240, 그림 번호 $0051, 속성 $008B
    .byte $E1,$00,$52,$00,$8B,$00           ; 조각: y 225, x 0, 그림 번호 $0052, 속성 $008B
    .byte $F1,$FE,$53,$00,$8B,$00           ; 조각: y 241, x 254, 그림 번호 $0053, 속성 $008B
frame7_CB3F:
    .byte $8A                               ; 플래그 $80, 스프라이트 조각 10개
    .byte $C8,$F5,$2F,$00,$87,$00           ; 조각: y 200, x 245, 그림 번호 $002F, 속성 $0087
    .byte $DB,$E8,$BC,$00,$88,$00           ; 조각: y 219, x 232, 그림 번호 $00BC, 속성 $0088
    .byte $D2,$F0,$BD,$00,$88,$00           ; 조각: y 210, x 240, 그림 번호 $00BD, 속성 $0088
    .byte $D2,$00,$BE,$00,$88,$00           ; 조각: y 210, x 0, 그림 번호 $00BE, 속성 $0088
    .byte $E1,$07,$BF,$00,$88,$00           ; 조각: y 225, x 7, 그림 번호 $00BF, 속성 $0088
    .byte $D9,$10,$C0,$00,$88,$00           ; 조각: y 217, x 16, 그림 번호 $00C0, 속성 $0088
    .byte $E1,$F0,$C1,$00,$8B,$00           ; 조각: y 225, x 240, 그림 번호 $00C1, 속성 $008B
    .byte $E1,$00,$C2,$00,$8B,$00           ; 조각: y 225, x 0, 그림 번호 $00C2, 속성 $008B
    .byte $F1,$F0,$C3,$00,$8B,$00           ; 조각: y 241, x 240, 그림 번호 $00C3, 속성 $008B
    .byte $F1,$00,$C4,$00,$8B,$00           ; 조각: y 241, x 0, 그림 번호 $00C4, 속성 $008B
frame7_CB7C:
    .byte $0A                               ; 플래그 $00, 스프라이트 조각 10개
    .byte $CC,$F7,$49,$00,$87,$00           ; 조각: y 204, x 247, 그림 번호 $0049, 속성 $0087
    .byte $BB,$F3,$CC,$00,$88,$00           ; 조각: y 187, x 243, 그림 번호 $00CC, 속성 $0088
    .byte $CB,$F0,$CD,$00,$88,$00           ; 조각: y 203, x 240, 그림 번호 $00CD, 속성 $0088
    .byte $DB,$F5,$CE,$00,$88,$00           ; 조각: y 219, x 245, 그림 번호 $00CE, 속성 $0088
    .byte $DB,$05,$CF,$00,$88,$00           ; 조각: y 219, x 5, 그림 번호 $00CF, 속성 $0088
    .byte $CB,$00,$D0,$00,$88,$00           ; 조각: y 203, x 0, 그림 번호 $00D0, 속성 $0088
    .byte $E1,$F0,$45,$00,$8B,$00           ; 조각: y 225, x 240, 그림 번호 $0045, 속성 $008B
    .byte $E1,$00,$46,$00,$8B,$00           ; 조각: y 225, x 0, 그림 번호 $0046, 속성 $008B
    .byte $F1,$F0,$47,$00,$8B,$00           ; 조각: y 241, x 240, 그림 번호 $0047, 속성 $008B
    .byte $F1,$00,$48,$00,$8B,$00           ; 조각: y 241, x 0, 그림 번호 $0048, 속성 $008B
    .word box7_C2D9                         ; 피격 상자
    .word boxes_bank7                       ; 공격 상자
frame7_CBBD:
    .byte $0B                               ; 플래그 $00, 스프라이트 조각 11개
    .byte $CD,$F6,$49,$00,$87,$00           ; 조각: y 205, x 246, 그림 번호 $0049, 속성 $0087
    .byte $D0,$0C,$90,$00,$88,$00           ; 조각: y 208, x 12, 그림 번호 $0090, 속성 $0088
    .byte $CC,$FC,$D1,$00,$88,$00           ; 조각: y 204, x 252, 그림 번호 $00D1, 속성 $0088
    .byte $DC,$FC,$D2,$00,$88,$00           ; 조각: y 220, x 252, 그림 번호 $00D2, 속성 $0088
    .byte $DC,$EC,$D3,$00,$88,$00           ; 조각: y 220, x 236, 그림 번호 $00D3, 속성 $0088
    .byte $CC,$EC,$D4,$00,$88,$00           ; 조각: y 204, x 236, 그림 번호 $00D4, 속성 $0088
    .byte $BC,$EC,$D5,$00,$88,$00           ; 조각: y 188, x 236, 그림 번호 $00D5, 속성 $0088
    .byte $E1,$F0,$45,$00,$8B,$00           ; 조각: y 225, x 240, 그림 번호 $0045, 속성 $008B
    .byte $E1,$00,$46,$00,$8B,$00           ; 조각: y 225, x 0, 그림 번호 $0046, 속성 $008B
    .byte $F1,$F0,$47,$00,$8B,$00           ; 조각: y 241, x 240, 그림 번호 $0047, 속성 $008B
    .byte $F1,$00,$48,$00,$8B,$00           ; 조각: y 241, x 0, 그림 번호 $0048, 속성 $008B
    .word box7_C2D9                         ; 피격 상자
    .word boxes_bank7                       ; 공격 상자
frame7_CC04:
    .byte $0C                               ; 플래그 $00, 스프라이트 조각 12개
    .byte $CE,$F5,$49,$00,$87,$00           ; 조각: y 206, x 245, 그림 번호 $0049, 속성 $0087
    .byte $F1,$F2,$D6,$00,$88,$00           ; 조각: y 241, x 242, 그림 번호 $00D6, 속성 $0088
    .byte $01,$F2,$D7,$00,$88,$00           ; 조각: y 1, x 242, 그림 번호 $00D7, 속성 $0088
    .byte $E1,$F2,$D8,$00,$88,$00           ; 조각: y 225, x 242, 그림 번호 $00D8, 속성 $0088
    .byte $D1,$F2,$D9,$00,$88,$00           ; 조각: y 209, x 242, 그림 번호 $00D9, 속성 $0088
    .byte $D1,$02,$DA,$00,$88,$00           ; 조각: y 209, x 2, 그림 번호 $00DA, 속성 $0088
    .byte $D1,$10,$DB,$00,$88,$00           ; 조각: y 209, x 16, 그림 번호 $00DB, 속성 $0088
    .byte $E1,$02,$DC,$00,$88,$00           ; 조각: y 225, x 2, 그림 번호 $00DC, 속성 $0088
    .byte $E1,$F0,$45,$00,$8B,$00           ; 조각: y 225, x 240, 그림 번호 $0045, 속성 $008B
    .byte $E1,$00,$46,$00,$8B,$00           ; 조각: y 225, x 0, 그림 번호 $0046, 속성 $008B
    .byte $F1,$F0,$47,$00,$8B,$00           ; 조각: y 241, x 240, 그림 번호 $0047, 속성 $008B
    .byte $F1,$00,$48,$00,$8B,$00           ; 조각: y 241, x 0, 그림 번호 $0048, 속성 $008B
    .word box7_C2D9                         ; 피격 상자
    .word box7_C2DD                         ; 공격 상자
frame7_CC51:
    .byte $07                               ; 플래그 $00, 스프라이트 조각 7개
    .byte $CC,$E4,$DD,$00,$87,$00           ; 조각: y 204, x 228, 그림 번호 $00DD, 속성 $0087
    .byte $E1,$E9,$DE,$00,$88,$00           ; 조각: y 225, x 233, 그림 번호 $00DE, 속성 $0088
    .byte $D1,$E9,$DF,$00,$88,$00           ; 조각: y 209, x 233, 그림 번호 $00DF, 속성 $0088
    .byte $CD,$F7,$E0,$00,$88,$00           ; 조각: y 205, x 247, 그림 번호 $00E0, 속성 $0088
    .byte $E1,$F0,$23,$00,$8B,$00           ; 조각: y 225, x 240, 그림 번호 $0023, 속성 $008B
    .byte $E1,$00,$24,$00,$8B,$00           ; 조각: y 225, x 0, 그림 번호 $0024, 속성 $008B
    .byte $F1,$F7,$25,$00,$8B,$00           ; 조각: y 241, x 247, 그림 번호 $0025, 속성 $008B
frame7_CC7C:
    .byte $0A                               ; 플래그 $00, 스프라이트 조각 10개
    .byte $C2,$F5,$E1,$00,$8E,$00           ; 조각: y 194, x 245, 그림 번호 $00E1, 속성 $008E
    .byte $C9,$F0,$E2,$00,$8E,$00           ; 조각: y 201, x 240, 그림 번호 $00E2, 속성 $008E
    .byte $C9,$00,$E3,$00,$8E,$00           ; 조각: y 201, x 0, 그림 번호 $00E3, 속성 $008E
    .byte $D9,$F0,$E4,$00,$8E,$00           ; 조각: y 217, x 240, 그림 번호 $00E4, 속성 $008E
    .byte $D9,$00,$E5,$00,$8E,$00           ; 조각: y 217, x 0, 그림 번호 $00E5, 속성 $008E
    .byte $F1,$F0,$07,$00,$8D,$00           ; 조각: y 241, x 240, 그림 번호 $0007, 속성 $008D
    .byte $F1,$00,$08,$00,$8D,$00           ; 조각: y 241, x 0, 그림 번호 $0008, 속성 $008D
    .byte $E1,$00,$06,$00,$8D,$00           ; 조각: y 225, x 0, 그림 번호 $0006, 속성 $008D
    .byte $E1,$F0,$05,$00,$8D,$00           ; 조각: y 225, x 240, 그림 번호 $0005, 속성 $008D
    .byte $D2,$F8,$09,$00,$8D,$00           ; 조각: y 210, x 248, 그림 번호 $0009, 속성 $008D
    .word box7_C2C1                         ; 피격 상자
frame7_CCBB:
    .byte $09                               ; 플래그 $00, 스프라이트 조각 9개
    .byte $C1,$F5,$E1,$00,$8E,$00           ; 조각: y 193, x 245, 그림 번호 $00E1, 속성 $008E
    .byte $C8,$F0,$E6,$00,$8E,$00           ; 조각: y 200, x 240, 그림 번호 $00E6, 속성 $008E
    .byte $C8,$00,$E7,$00,$8E,$00           ; 조각: y 200, x 0, 그림 번호 $00E7, 속성 $008E
    .byte $D8,$F0,$E8,$00,$8E,$00           ; 조각: y 216, x 240, 그림 번호 $00E8, 속성 $008E
    .byte $D8,$00,$E9,$00,$8E,$00           ; 조각: y 216, x 0, 그림 번호 $00E9, 속성 $008E
    .byte $E8,$00,$F0,$00,$8E,$00           ; 조각: y 232, x 0, 그림 번호 $00F0, 속성 $008E
    .byte $D1,$F8,$09,$00,$8D,$00           ; 조각: y 209, x 248, 그림 번호 $0009, 속성 $008D
    .byte $E1,$F8,$0E,$00,$8D,$00           ; 조각: y 225, x 248, 그림 번호 $000E, 속성 $008D
    .byte $F1,$F8,$0F,$00,$8D,$00           ; 조각: y 241, x 248, 그림 번호 $000F, 속성 $008D
    .word box7_C2C1                         ; 피격 상자
frame7_CCF4:
    .byte $09                               ; 플래그 $00, 스프라이트 조각 9개
    .byte $C2,$F5,$E1,$00,$8E,$00           ; 조각: y 194, x 245, 그림 번호 $00E1, 속성 $008E
    .byte $C9,$F0,$EB,$00,$8E,$00           ; 조각: y 201, x 240, 그림 번호 $00EB, 속성 $008E
    .byte $C9,$00,$EC,$00,$8E,$00           ; 조각: y 201, x 0, 그림 번호 $00EC, 속성 $008E
    .byte $D9,$F0,$ED,$00,$8E,$00           ; 조각: y 217, x 240, 그림 번호 $00ED, 속성 $008E
    .byte $D9,$00,$EE,$00,$8E,$00           ; 조각: y 217, x 0, 그림 번호 $00EE, 속성 $008E
    .byte $E9,$00,$EF,$00,$8E,$00           ; 조각: y 233, x 0, 그림 번호 $00EF, 속성 $008E
    .byte $F1,$F7,$14,$00,$8D,$00           ; 조각: y 241, x 247, 그림 번호 $0014, 속성 $008D
    .byte $E1,$F8,$15,$00,$8D,$00           ; 조각: y 225, x 248, 그림 번호 $0015, 속성 $008D
    .byte $D2,$F8,$09,$00,$8D,$00           ; 조각: y 210, x 248, 그림 번호 $0009, 속성 $008D
    .word box7_C2C1                         ; 피격 상자
frame7_CD2D:
    .byte $09                               ; 플래그 $00, 스프라이트 조각 9개
    .byte $C1,$F5,$E1,$00,$8E,$00           ; 조각: y 193, x 245, 그림 번호 $00E1, 속성 $008E
    .byte $C8,$F0,$E6,$00,$8E,$00           ; 조각: y 200, x 240, 그림 번호 $00E6, 속성 $008E
    .byte $C8,$00,$E7,$00,$8E,$00           ; 조각: y 200, x 0, 그림 번호 $00E7, 속성 $008E
    .byte $D8,$F0,$E8,$00,$8E,$00           ; 조각: y 216, x 240, 그림 번호 $00E8, 속성 $008E
    .byte $D8,$00,$E9,$00,$8E,$00           ; 조각: y 216, x 0, 그림 번호 $00E9, 속성 $008E
    .byte $E8,$00,$F0,$00,$8E,$00           ; 조각: y 232, x 0, 그림 번호 $00F0, 속성 $008E
    .byte $D1,$F8,$09,$00,$8D,$00           ; 조각: y 209, x 248, 그림 번호 $0009, 속성 $008D
    .byte $E1,$F8,$17,$00,$8D,$00           ; 조각: y 225, x 248, 그림 번호 $0017, 속성 $008D
    .byte $F1,$F8,$16,$00,$8D,$00           ; 조각: y 241, x 248, 그림 번호 $0016, 속성 $008D
    .word box7_C2C1                         ; 피격 상자
frame7_CD66:
    .byte $0B                               ; 플래그 $00, 스프라이트 조각 11개
    .byte $C2,$F7,$E1,$00,$8E,$00           ; 조각: y 194, x 247, 그림 번호 $00E1, 속성 $008E
    .byte $C9,$F0,$EA,$00,$8E,$00           ; 조각: y 201, x 240, 그림 번호 $00EA, 속성 $008E
    .byte $C9,$00,$F1,$00,$8E,$00           ; 조각: y 201, x 0, 그림 번호 $00F1, 속성 $008E
    .byte $D9,$F0,$F2,$00,$8E,$00           ; 조각: y 217, x 240, 그림 번호 $00F2, 속성 $008E
    .byte $D9,$00,$F3,$00,$8E,$00           ; 조각: y 217, x 0, 그림 번호 $00F3, 속성 $008E
    .byte $D8,$10,$F4,$00,$8E,$00           ; 조각: y 216, x 16, 그림 번호 $00F4, 속성 $008E
    .byte $F1,$F0,$82,$00,$8D,$00           ; 조각: y 241, x 240, 그림 번호 $0082, 속성 $008D
    .byte $F1,$00,$83,$00,$8D,$00           ; 조각: y 241, x 0, 그림 번호 $0083, 속성 $008D
    .byte $E1,$F0,$84,$00,$8D,$00           ; 조각: y 225, x 240, 그림 번호 $0084, 속성 $008D
    .byte $E1,$00,$85,$00,$8D,$00           ; 조각: y 225, x 0, 그림 번호 $0085, 속성 $008D
    .byte $D2,$F8,$86,$00,$8D,$00           ; 조각: y 210, x 248, 그림 번호 $0086, 속성 $008D
    .word box7_C2C1                         ; 피격 상자
frame7_CDAB:
    .byte $09                               ; 플래그 $00, 스프라이트 조각 9개
    .byte $C1,$F7,$E1,$00,$8E,$00           ; 조각: y 193, x 247, 그림 번호 $00E1, 속성 $008E
    .byte $C8,$F0,$EA,$00,$8E,$00           ; 조각: y 200, x 240, 그림 번호 $00EA, 속성 $008E
    .byte $C8,$00,$F1,$00,$8E,$00           ; 조각: y 200, x 0, 그림 번호 $00F1, 속성 $008E
    .byte $D8,$F0,$F2,$00,$8E,$00           ; 조각: y 216, x 240, 그림 번호 $00F2, 속성 $008E
    .byte $D8,$00,$F3,$00,$8E,$00           ; 조각: y 216, x 0, 그림 번호 $00F3, 속성 $008E
    .byte $D7,$10,$F4,$00,$8E,$00           ; 조각: y 215, x 16, 그림 번호 $00F4, 속성 $008E
    .byte $D1,$F8,$09,$00,$8D,$00           ; 조각: y 209, x 248, 그림 번호 $0009, 속성 $008D
    .byte $E1,$F8,$0E,$00,$8D,$00           ; 조각: y 225, x 248, 그림 번호 $000E, 속성 $008D
    .byte $F1,$F8,$0F,$00,$8D,$00           ; 조각: y 241, x 248, 그림 번호 $000F, 속성 $008D
    .word box7_C2C1                         ; 피격 상자
frame7_CDE4:
    .byte $09                               ; 플래그 $00, 스프라이트 조각 9개
    .byte $C2,$F7,$E1,$00,$8E,$00           ; 조각: y 194, x 247, 그림 번호 $00E1, 속성 $008E
    .byte $C9,$F0,$EA,$00,$8E,$00           ; 조각: y 201, x 240, 그림 번호 $00EA, 속성 $008E
    .byte $C9,$00,$F1,$00,$8E,$00           ; 조각: y 201, x 0, 그림 번호 $00F1, 속성 $008E
    .byte $D9,$F0,$F2,$00,$8E,$00           ; 조각: y 217, x 240, 그림 번호 $00F2, 속성 $008E
    .byte $D9,$00,$F3,$00,$8E,$00           ; 조각: y 217, x 0, 그림 번호 $00F3, 속성 $008E
    .byte $D8,$10,$F4,$00,$8E,$00           ; 조각: y 216, x 16, 그림 번호 $00F4, 속성 $008E
    .byte $F1,$F7,$14,$00,$8D,$00           ; 조각: y 241, x 247, 그림 번호 $0014, 속성 $008D
    .byte $E1,$F8,$15,$00,$8D,$00           ; 조각: y 225, x 248, 그림 번호 $0015, 속성 $008D
    .byte $D2,$F8,$09,$00,$8D,$00           ; 조각: y 210, x 248, 그림 번호 $0009, 속성 $008D
    .word box7_C2C1                         ; 피격 상자
frame7_CE1D:
    .byte $09                               ; 플래그 $00, 스프라이트 조각 9개
    .byte $C1,$F7,$E1,$00,$8E,$00           ; 조각: y 193, x 247, 그림 번호 $00E1, 속성 $008E
    .byte $C8,$F0,$EA,$00,$8E,$00           ; 조각: y 200, x 240, 그림 번호 $00EA, 속성 $008E
    .byte $C8,$00,$F1,$00,$8E,$00           ; 조각: y 200, x 0, 그림 번호 $00F1, 속성 $008E
    .byte $D8,$F0,$F2,$00,$8E,$00           ; 조각: y 216, x 240, 그림 번호 $00F2, 속성 $008E
    .byte $D8,$00,$F3,$00,$8E,$00           ; 조각: y 216, x 0, 그림 번호 $00F3, 속성 $008E
    .byte $D7,$10,$F4,$00,$8E,$00           ; 조각: y 215, x 16, 그림 번호 $00F4, 속성 $008E
    .byte $F1,$F8,$16,$00,$8D,$00           ; 조각: y 241, x 248, 그림 번호 $0016, 속성 $008D
    .byte $E1,$F8,$17,$00,$8D,$00           ; 조각: y 225, x 248, 그림 번호 $0017, 속성 $008D
    .byte $D1,$F8,$09,$00,$8D,$00           ; 조각: y 209, x 248, 그림 번호 $0009, 속성 $008D
    .word box7_C2C1                         ; 피격 상자
frame7_CE56:
    .byte $0C                               ; 플래그 $00, 스프라이트 조각 12개
    .byte $C3,$F7,$E1,$00,$8E,$00           ; 조각: y 195, x 247, 그림 번호 $00E1, 속성 $008E
    .byte $C7,$0C,$90,$00,$8E,$00           ; 조각: y 199, x 12, 그림 번호 $0090, 속성 $008E
    .byte $D1,$FC,$F5,$00,$8E,$00           ; 조각: y 209, x 252, 그림 번호 $00F5, 속성 $008E
    .byte $C1,$FC,$F6,$00,$8E,$00           ; 조각: y 193, x 252, 그림 번호 $00F6, 속성 $008E
    .byte $D1,$EC,$F7,$00,$8E,$00           ; 조각: y 209, x 236, 그림 번호 $00F7, 속성 $008E
    .byte $C1,$EC,$F8,$00,$8E,$00           ; 조각: y 193, x 236, 그림 번호 $00F8, 속성 $008E
    .byte $C1,$DC,$F9,$00,$8E,$00           ; 조각: y 193, x 220, 그림 번호 $00F9, 속성 $008E
    .byte $F1,$F0,$82,$00,$8D,$00           ; 조각: y 241, x 240, 그림 번호 $0082, 속성 $008D
    .byte $F1,$00,$83,$00,$8D,$00           ; 조각: y 241, x 0, 그림 번호 $0083, 속성 $008D
    .byte $E1,$F0,$84,$00,$8D,$00           ; 조각: y 225, x 240, 그림 번호 $0084, 속성 $008D
    .byte $E1,$00,$85,$00,$8D,$00           ; 조각: y 225, x 0, 그림 번호 $0085, 속성 $008D
    .byte $D2,$F8,$86,$00,$8D,$00           ; 조각: y 210, x 248, 그림 번호 $0086, 속성 $008D
    .word box7_C2C1                         ; 피격 상자
    .word boxes_bank7                       ; 공격 상자
frame7_CEA3:
    .byte $0B                               ; 플래그 $00, 스프라이트 조각 11개
    .byte $D0,$0C,$FA,$00,$8E,$00           ; 조각: y 208, x 12, 그림 번호 $00FA, 속성 $008E
    .byte $C9,$FC,$FB,$00,$8E,$00           ; 조각: y 201, x 252, 그림 번호 $00FB, 속성 $008E
    .byte $D9,$FC,$FC,$00,$8E,$00           ; 조각: y 217, x 252, 그림 번호 $00FC, 속성 $008E
    .byte $D1,$EC,$FD,$00,$8E,$00           ; 조각: y 209, x 236, 그림 번호 $00FD, 속성 $008E
    .byte $D1,$DC,$FE,$00,$8E,$00           ; 조각: y 209, x 220, 그림 번호 $00FE, 속성 $008E
    .byte $C4,$FB,$FF,$00,$8E,$00           ; 조각: y 196, x 251, 그림 번호 $00FF, 속성 $008E
    .byte $F1,$04,$9A,$00,$8D,$00           ; 조각: y 241, x 4, 그림 번호 $009A, 속성 $008D
    .byte $F1,$F4,$9B,$00,$8D,$00           ; 조각: y 241, x 244, 그림 번호 $009B, 속성 $008D
    .byte $E1,$F4,$9C,$00,$8D,$00           ; 조각: y 225, x 244, 그림 번호 $009C, 속성 $008D
    .byte $E1,$04,$9D,$00,$8D,$00           ; 조각: y 225, x 4, 그림 번호 $009D, 속성 $008D
    .byte $D1,$FA,$9E,$00,$8D,$00           ; 조각: y 209, x 250, 그림 번호 $009E, 속성 $008D
    .word box7_C2C5                         ; 피격 상자
    .word boxes_bank7                       ; 공격 상자
frame7_CEEA:
    .byte $0B                               ; 플래그 $00, 스프라이트 조각 11개
    .byte $C7,$2A,$00,$01,$8E,$00           ; 조각: y 199, x 42, 그림 번호 $0100, 속성 $008E
    .byte $CB,$1A,$01,$01,$8E,$00           ; 조각: y 203, x 26, 그림 번호 $0101, 속성 $008E
    .byte $CB,$0A,$02,$01,$8E,$00           ; 조각: y 203, x 10, 그림 번호 $0102, 속성 $008E
    .byte $CD,$FE,$03,$01,$8E,$00           ; 조각: y 205, x 254, 그림 번호 $0103, 속성 $008E
    .byte $D9,$00,$04,$01,$8E,$00           ; 조각: y 217, x 0, 그림 번호 $0104, 속성 $008E
    .byte $C3,$FE,$FF,$00,$8E,$00           ; 조각: y 195, x 254, 그림 번호 $00FF, 속성 $008E
    .byte $F1,$04,$A4,$00,$8D,$00           ; 조각: y 241, x 4, 그림 번호 $00A4, 속성 $008D
    .byte $F1,$F4,$A5,$00,$8D,$00           ; 조각: y 241, x 244, 그림 번호 $00A5, 속성 $008D
    .byte $E1,$F4,$A6,$00,$8D,$00           ; 조각: y 225, x 244, 그림 번호 $00A6, 속성 $008D
    .byte $E1,$04,$A7,$00,$8D,$00           ; 조각: y 225, x 4, 그림 번호 $00A7, 속성 $008D
    .byte $D1,$FC,$A8,$00,$8D,$00           ; 조각: y 209, x 252, 그림 번호 $00A8, 속성 $008D
    .word box7_C2C5                         ; 피격 상자
    .word box7_C2E1                         ; 공격 상자
frame7_CF31:
    .byte $00                               ; 플래그 $00, 스프라이트 조각 0개
    .word box7_C2CD                         ; 피격 상자
    .word boxes_bank7                       ; 공격 상자
frame7_CF36:
    .byte $00                               ; 플래그 $00, 스프라이트 조각 0개
    .word box7_C2CD                         ; 피격 상자
    .word boxes_bank7                       ; 공격 상자
frame7_CF3B:
    .byte $00                               ; 플래그 $00, 스프라이트 조각 0개
    .word box7_C2CD                         ; 피격 상자
    .word box7_C2E5                         ; 공격 상자
frame7_CF40:
    .byte $0C                               ; 플래그 $00, 스프라이트 조각 12개
    .byte $C1,$EE,$05,$01,$8E,$00           ; 조각: y 193, x 238, 그림 번호 $0105, 속성 $008E
    .byte $C1,$DA,$06,$01,$8E,$00           ; 조각: y 193, x 218, 그림 번호 $0106, 속성 $008E
    .byte $CB,$F4,$07,$01,$8E,$00           ; 조각: y 203, x 244, 그림 번호 $0107, 속성 $008E
    .byte $CD,$E4,$08,$01,$8E,$00           ; 조각: y 205, x 228, 그림 번호 $0108, 속성 $008E
    .byte $DD,$E4,$09,$01,$8E,$00           ; 조각: y 221, x 228, 그림 번호 $0109, 속성 $008E
    .byte $ED,$E0,$0A,$01,$8E,$00           ; 조각: y 237, x 224, 그림 번호 $010A, 속성 $008E
    .byte $DB,$F4,$0B,$01,$8E,$00           ; 조각: y 219, x 244, 그림 번호 $010B, 속성 $008E
    .byte $F1,$EC,$B0,$00,$8D,$00           ; 조각: y 241, x 236, 그림 번호 $00B0, 속성 $008D
    .byte $E1,$EC,$B1,$00,$8D,$00           ; 조각: y 225, x 236, 그림 번호 $00B1, 속성 $008D
    .byte $F1,$FC,$B2,$00,$8D,$00           ; 조각: y 241, x 252, 그림 번호 $00B2, 속성 $008D
    .byte $E1,$FC,$B3,$00,$8D,$00           ; 조각: y 225, x 252, 그림 번호 $00B3, 속성 $008D
    .byte $D1,$F0,$B4,$00,$8D,$00           ; 조각: y 209, x 240, 그림 번호 $00B4, 속성 $008D
frame7_CF89:
    .byte $00                               ; 플래그 $00, 스프라이트 조각 0개
    .word box7_C2C1                         ; 피격 상자
frame7_CF8C:
    .byte $00                               ; 플래그 $00, 스프라이트 조각 0개
    .word boxes_bank7                       ; 피격 상자
frame7_CF8F:
    .byte $0A                               ; 플래그 $00, 스프라이트 조각 10개
    .byte $E2,$EA,$0C,$01,$8E,$00           ; 조각: y 226, x 234, 그림 번호 $010C, 속성 $008E
    .byte $E5,$E0,$0D,$01,$8E,$00           ; 조각: y 229, x 224, 그림 번호 $010D, 속성 $008E
    .byte $D3,$F0,$0E,$01,$8E,$00           ; 조각: y 211, x 240, 그림 번호 $010E, 속성 $008E
    .byte $D3,$00,$0F,$01,$8E,$00           ; 조각: y 211, x 0, 그림 번호 $010F, 속성 $008E
    .byte $C3,$F8,$10,$01,$8E,$00           ; 조각: y 195, x 248, 그림 번호 $0110, 속성 $008E
    .byte $F1,$EC,$B0,$00,$8D,$00           ; 조각: y 241, x 236, 그림 번호 $00B0, 속성 $008D
    .byte $E1,$EC,$B1,$00,$8D,$00           ; 조각: y 225, x 236, 그림 번호 $00B1, 속성 $008D
    .byte $F1,$FC,$B2,$00,$8D,$00           ; 조각: y 241, x 252, 그림 번호 $00B2, 속성 $008D
    .byte $E1,$FC,$B3,$00,$8D,$00           ; 조각: y 225, x 252, 그림 번호 $00B3, 속성 $008D
    .byte $D1,$F0,$B4,$00,$8D,$00           ; 조각: y 209, x 240, 그림 번호 $00B4, 속성 $008D
frame7_CFCC:
    .byte $07                               ; 플래그 $00, 스프라이트 조각 7개
    .byte $E1,$E9,$11,$01,$8E,$00           ; 조각: y 225, x 233, 그림 번호 $0111, 속성 $008E
    .byte $D1,$E9,$12,$01,$8E,$00           ; 조각: y 209, x 233, 그림 번호 $0112, 속성 $008E
    .byte $CD,$F7,$13,$01,$8E,$00           ; 조각: y 205, x 247, 그림 번호 $0113, 속성 $008E
    .byte $CB,$E7,$14,$01,$8E,$00           ; 조각: y 203, x 231, 그림 번호 $0114, 속성 $008E
    .byte $E1,$F0,$23,$00,$8D,$00           ; 조각: y 225, x 240, 그림 번호 $0023, 속성 $008D
    .byte $E1,$00,$24,$00,$8D,$00           ; 조각: y 225, x 0, 그림 번호 $0024, 속성 $008D
    .byte $F1,$F7,$25,$00,$8D,$00           ; 조각: y 241, x 247, 그림 번호 $0025, 속성 $008D
frame7_CFF7:
    .byte $0A                               ; 플래그 $00, 스프라이트 조각 10개
    .byte $C2,$F5,$15,$01,$8A,$00           ; 조각: y 194, x 245, 그림 번호 $0115, 속성 $008A
    .byte $C9,$F0,$16,$01,$86,$00           ; 조각: y 201, x 240, 그림 번호 $0116, 속성 $0086
    .byte $C9,$00,$17,$01,$86,$00           ; 조각: y 201, x 0, 그림 번호 $0117, 속성 $0086
    .byte $D9,$F0,$18,$01,$86,$00           ; 조각: y 217, x 240, 그림 번호 $0118, 속성 $0086
    .byte $D9,$00,$19,$01,$86,$00           ; 조각: y 217, x 0, 그림 번호 $0119, 속성 $0086
    .byte $E1,$F0,$05,$00,$8C,$00           ; 조각: y 225, x 240, 그림 번호 $0005, 속성 $008C
    .byte $E1,$00,$06,$00,$8C,$00           ; 조각: y 225, x 0, 그림 번호 $0006, 속성 $008C
    .byte $F1,$F0,$07,$00,$8C,$00           ; 조각: y 241, x 240, 그림 번호 $0007, 속성 $008C
    .byte $F1,$00,$08,$00,$8C,$00           ; 조각: y 241, x 0, 그림 번호 $0008, 속성 $008C
    .byte $D2,$F8,$09,$00,$8C,$00           ; 조각: y 210, x 248, 그림 번호 $0009, 속성 $008C
    .word box7_C2C1                         ; 피격 상자
frame7_D036:
    .byte $08                               ; 플래그 $00, 스프라이트 조각 8개
    .byte $C1,$F5,$15,$01,$8A,$00           ; 조각: y 193, x 245, 그림 번호 $0115, 속성 $008A
    .byte $C8,$F0,$1A,$01,$86,$00           ; 조각: y 200, x 240, 그림 번호 $011A, 속성 $0086
    .byte $C8,$00,$1B,$01,$86,$00           ; 조각: y 200, x 0, 그림 번호 $011B, 속성 $0086
    .byte $D8,$F0,$1C,$01,$86,$00           ; 조각: y 216, x 240, 그림 번호 $011C, 속성 $0086
    .byte $D8,$00,$1D,$01,$86,$00           ; 조각: y 216, x 0, 그림 번호 $011D, 속성 $0086
    .byte $F1,$F8,$0F,$00,$8C,$00           ; 조각: y 241, x 248, 그림 번호 $000F, 속성 $008C
    .byte $E1,$F8,$0E,$00,$8C,$00           ; 조각: y 225, x 248, 그림 번호 $000E, 속성 $008C
    .byte $D1,$F8,$09,$00,$8C,$00           ; 조각: y 209, x 248, 그림 번호 $0009, 속성 $008C
    .word box7_C2C1                         ; 피격 상자
frame7_D069:
    .byte $08                               ; 플래그 $00, 스프라이트 조각 8개
    .byte $C2,$F5,$15,$01,$8A,$00           ; 조각: y 194, x 245, 그림 번호 $0115, 속성 $008A
    .byte $C9,$F0,$1E,$01,$86,$00           ; 조각: y 201, x 240, 그림 번호 $011E, 속성 $0086
    .byte $C9,$00,$1F,$01,$86,$00           ; 조각: y 201, x 0, 그림 번호 $011F, 속성 $0086
    .byte $D9,$F0,$20,$01,$86,$00           ; 조각: y 217, x 240, 그림 번호 $0120, 속성 $0086
    .byte $D9,$00,$21,$01,$86,$00           ; 조각: y 217, x 0, 그림 번호 $0121, 속성 $0086
    .byte $F1,$F7,$14,$00,$8C,$00           ; 조각: y 241, x 247, 그림 번호 $0014, 속성 $008C
    .byte $E1,$F8,$15,$00,$8C,$00           ; 조각: y 225, x 248, 그림 번호 $0015, 속성 $008C
    .byte $D2,$F8,$09,$00,$8C,$00           ; 조각: y 210, x 248, 그림 번호 $0009, 속성 $008C
    .word box7_C2C1                         ; 피격 상자
frame7_D09C:
    .byte $08                               ; 플래그 $00, 스프라이트 조각 8개
    .byte $C1,$F5,$15,$01,$8A,$00           ; 조각: y 193, x 245, 그림 번호 $0115, 속성 $008A
    .byte $C8,$F0,$1A,$01,$86,$00           ; 조각: y 200, x 240, 그림 번호 $011A, 속성 $0086
    .byte $C8,$00,$1B,$01,$86,$00           ; 조각: y 200, x 0, 그림 번호 $011B, 속성 $0086
    .byte $D8,$F0,$1C,$01,$86,$00           ; 조각: y 216, x 240, 그림 번호 $011C, 속성 $0086
    .byte $D8,$00,$1D,$01,$86,$00           ; 조각: y 216, x 0, 그림 번호 $011D, 속성 $0086
    .byte $F1,$F8,$16,$00,$8C,$00           ; 조각: y 241, x 248, 그림 번호 $0016, 속성 $008C
    .byte $E1,$F8,$17,$00,$8C,$00           ; 조각: y 225, x 248, 그림 번호 $0017, 속성 $008C
    .byte $D1,$F8,$09,$00,$8C,$00           ; 조각: y 209, x 248, 그림 번호 $0009, 속성 $008C
    .word box7_C2C1                         ; 피격 상자
frame7_D0CF:
    .byte $08                               ; 플래그 $00, 스프라이트 조각 8개
    .byte $C1,$F4,$22,$01,$8A,$00           ; 조각: y 193, x 244, 그림 번호 $0122, 속성 $008A
    .byte $C9,$F3,$23,$01,$86,$00           ; 조각: y 201, x 243, 그림 번호 $0123, 속성 $0086
    .byte $D9,$F3,$24,$01,$86,$00           ; 조각: y 217, x 243, 그림 번호 $0124, 속성 $0086
    .byte $CE,$03,$25,$01,$86,$00           ; 조각: y 206, x 3, 그림 번호 $0125, 속성 $0086
    .byte $E1,$F0,$26,$01,$8C,$00           ; 조각: y 225, x 240, 그림 번호 $0126, 속성 $008C
    .byte $E1,$00,$27,$01,$8C,$00           ; 조각: y 225, x 0, 그림 번호 $0127, 속성 $008C
    .byte $F1,$ED,$28,$01,$8C,$00           ; 조각: y 241, x 237, 그림 번호 $0128, 속성 $008C
    .byte $F1,$00,$29,$01,$8C,$00           ; 조각: y 241, x 0, 그림 번호 $0129, 속성 $008C
    .word box7_C2E9                         ; 피격 상자
frame7_D102:
    .byte $08                               ; 플래그 $00, 스프라이트 조각 8개
    .byte $C1,$F4,$22,$01,$8A,$00           ; 조각: y 193, x 244, 그림 번호 $0122, 속성 $008A
    .byte $C9,$F3,$2A,$01,$86,$00           ; 조각: y 201, x 243, 그림 번호 $012A, 속성 $0086
    .byte $D9,$F3,$2B,$01,$86,$00           ; 조각: y 217, x 243, 그림 번호 $012B, 속성 $0086
    .byte $CE,$03,$2C,$01,$86,$00           ; 조각: y 206, x 3, 그림 번호 $012C, 속성 $0086
    .byte $E1,$F0,$2D,$01,$8C,$00           ; 조각: y 225, x 240, 그림 번호 $012D, 속성 $008C
    .byte $E1,$00,$2E,$01,$8C,$00           ; 조각: y 225, x 0, 그림 번호 $012E, 속성 $008C
    .byte $F1,$FE,$2F,$01,$8C,$00           ; 조각: y 241, x 254, 그림 번호 $012F, 속성 $008C
    .byte $F1,$EB,$30,$01,$8C,$00           ; 조각: y 241, x 235, 그림 번호 $0130, 속성 $008C
    .word box7_C2C1                         ; 피격 상자
frame7_D135:
    .byte $07                               ; 플래그 $00, 스프라이트 조각 7개
    .byte $C1,$F4,$22,$01,$8A,$00           ; 조각: y 193, x 244, 그림 번호 $0122, 속성 $008A
    .byte $C9,$F3,$23,$01,$86,$00           ; 조각: y 201, x 243, 그림 번호 $0123, 속성 $0086
    .byte $D9,$F3,$24,$01,$86,$00           ; 조각: y 217, x 243, 그림 번호 $0124, 속성 $0086
    .byte $CE,$03,$25,$01,$86,$00           ; 조각: y 206, x 3, 그림 번호 $0125, 속성 $0086
    .byte $E1,$F5,$31,$01,$8C,$00           ; 조각: y 225, x 245, 그림 번호 $0131, 속성 $008C
    .byte $F1,$F0,$32,$01,$8C,$00           ; 조각: y 241, x 240, 그림 번호 $0132, 속성 $008C
    .byte $F1,$00,$33,$01,$8C,$00           ; 조각: y 241, x 0, 그림 번호 $0133, 속성 $008C
    .word box7_C2E9                         ; 피격 상자
frame7_D162:
    .byte $08                               ; 플래그 $00, 스프라이트 조각 8개
    .byte $C1,$F4,$22,$01,$8A,$00           ; 조각: y 193, x 244, 그림 번호 $0122, 속성 $008A
    .byte $C9,$F3,$2A,$01,$86,$00           ; 조각: y 201, x 243, 그림 번호 $012A, 속성 $0086
    .byte $D9,$F3,$2B,$01,$86,$00           ; 조각: y 217, x 243, 그림 번호 $012B, 속성 $0086
    .byte $CE,$03,$2C,$01,$86,$00           ; 조각: y 206, x 3, 그림 번호 $012C, 속성 $0086
    .byte $E1,$F0,$34,$01,$8C,$00           ; 조각: y 225, x 240, 그림 번호 $0134, 속성 $008C
    .byte $E1,$00,$35,$01,$8C,$00           ; 조각: y 225, x 0, 그림 번호 $0135, 속성 $008C
    .byte $F1,$EF,$36,$01,$8C,$00           ; 조각: y 241, x 239, 그림 번호 $0136, 속성 $008C
    .byte $F1,$FF,$37,$01,$8C,$00           ; 조각: y 241, x 255, 그림 번호 $0137, 속성 $008C
    .word box7_C2E9                         ; 피격 상자
frame7_D195:
    .byte $00                               ; 플래그 $00, 스프라이트 조각 0개
    .word box7_C2E9                         ; 피격 상자
    .word boxes_bank7                       ; 공격 상자
frame7_D19A:
    .byte $09                               ; 플래그 $00, 스프라이트 조각 9개
    .byte $D1,$F8,$38,$01,$86,$00           ; 조각: y 209, x 248, 그림 번호 $0138, 속성 $0086
    .byte $D1,$E8,$39,$01,$86,$00           ; 조각: y 209, x 232, 그림 번호 $0139, 속성 $0086
    .byte $C9,$07,$3A,$01,$86,$00           ; 조각: y 201, x 7, 그림 번호 $013A, 속성 $0086
    .byte $C1,$F7,$3B,$01,$86,$00           ; 조각: y 193, x 247, 그림 번호 $013B, 속성 $0086
    .byte $C1,$F7,$22,$01,$8A,$00           ; 조각: y 193, x 247, 그림 번호 $0122, 속성 $008A
    .byte $E1,$F0,$26,$01,$8C,$00           ; 조각: y 225, x 240, 그림 번호 $0126, 속성 $008C
    .byte $E1,$00,$27,$01,$8C,$00           ; 조각: y 225, x 0, 그림 번호 $0127, 속성 $008C
    .byte $F1,$ED,$28,$01,$8C,$00           ; 조각: y 241, x 237, 그림 번호 $0128, 속성 $008C
    .byte $F1,$00,$29,$01,$8C,$00           ; 조각: y 241, x 0, 그림 번호 $0129, 속성 $008C
    .word box7_C2E9                         ; 피격 상자
    .word box7_C2ED                         ; 공격 상자
frame7_D1D5:
    .byte $09                               ; 플래그 $00, 스프라이트 조각 9개
    .byte $C9,$F0,$3C,$01,$86,$00           ; 조각: y 201, x 240, 그림 번호 $013C, 속성 $0086
    .byte $C9,$00,$3D,$01,$86,$00           ; 조각: y 201, x 0, 그림 번호 $013D, 속성 $0086
    .byte $D9,$00,$3E,$01,$86,$00           ; 조각: y 217, x 0, 그림 번호 $013E, 속성 $0086
    .byte $D9,$F0,$3F,$01,$86,$00           ; 조각: y 217, x 240, 그림 번호 $013F, 속성 $0086
    .byte $C1,$F4,$22,$01,$8A,$00           ; 조각: y 193, x 244, 그림 번호 $0122, 속성 $008A
    .byte $E1,$F0,$26,$01,$8C,$00           ; 조각: y 225, x 240, 그림 번호 $0126, 속성 $008C
    .byte $E1,$00,$27,$01,$8C,$00           ; 조각: y 225, x 0, 그림 번호 $0127, 속성 $008C
    .byte $F1,$ED,$28,$01,$8C,$00           ; 조각: y 241, x 237, 그림 번호 $0128, 속성 $008C
    .byte $F1,$00,$29,$01,$8C,$00           ; 조각: y 241, x 0, 그림 번호 $0129, 속성 $008C
    .word box7_C2E9                         ; 피격 상자
    .word boxes_bank7                       ; 공격 상자
frame7_D210:
    .byte $0A                               ; 플래그 $00, 스프라이트 조각 10개
    .byte $C9,$EC,$40,$01,$86,$00           ; 조각: y 201, x 236, 그림 번호 $0140, 속성 $0086
    .byte $D9,$EC,$41,$01,$86,$00           ; 조각: y 217, x 236, 그림 번호 $0141, 속성 $0086
    .byte $D9,$FC,$42,$01,$86,$00           ; 조각: y 217, x 252, 그림 번호 $0142, 속성 $0086
    .byte $C9,$FC,$43,$01,$86,$00           ; 조각: y 201, x 252, 그림 번호 $0143, 속성 $0086
    .byte $C9,$0C,$44,$01,$86,$00           ; 조각: y 201, x 12, 그림 번호 $0144, 속성 $0086
    .byte $C1,$F5,$22,$01,$8A,$00           ; 조각: y 193, x 245, 그림 번호 $0122, 속성 $008A
    .byte $E1,$F0,$26,$01,$8C,$00           ; 조각: y 225, x 240, 그림 번호 $0126, 속성 $008C
    .byte $E1,$00,$27,$01,$8C,$00           ; 조각: y 225, x 0, 그림 번호 $0127, 속성 $008C
    .byte $F1,$ED,$28,$01,$8C,$00           ; 조각: y 241, x 237, 그림 번호 $0128, 속성 $008C
    .byte $F1,$00,$29,$01,$8C,$00           ; 조각: y 241, x 0, 그림 번호 $0129, 속성 $008C
    .word box7_C2E9                         ; 피격 상자
    .word box7_C2F1                         ; 공격 상자
frame7_D251:
    .byte $00                               ; 플래그 $00, 스프라이트 조각 0개
    .word box7_C2F5                         ; 피격 상자
    .word boxes_bank7                       ; 공격 상자
frame7_D256:
    .byte $00                               ; 플래그 $00, 스프라이트 조각 0개
    .word box7_C2F5                         ; 피격 상자
    .word box7_C2F9                         ; 공격 상자
frame7_D25B:
    .byte $00                               ; 플래그 $00, 스프라이트 조각 0개
    .word box7_C2F5                         ; 피격 상자
    .word boxes_bank7                       ; 공격 상자
frame7_D260:
    .byte $00                               ; 플래그 $00, 스프라이트 조각 0개
    .word box7_C2F5                         ; 피격 상자
    .word box7_C2FD                         ; 공격 상자
frame7_D265:
    .byte $0B                               ; 플래그 $00, 스프라이트 조각 11개
    .byte $BE,$EF,$45,$01,$8A,$00           ; 조각: y 190, x 239, 그림 번호 $0145, 속성 $008A
    .byte $C1,$DE,$46,$01,$8A,$00           ; 조각: y 193, x 222, 그림 번호 $0146, 속성 $008A
    .byte $C9,$E7,$47,$01,$86,$00           ; 조각: y 201, x 231, 그림 번호 $0147, 속성 $0086
    .byte $C9,$F7,$48,$01,$86,$00           ; 조각: y 201, x 247, 그림 번호 $0148, 속성 $0086
    .byte $D9,$E7,$49,$01,$86,$00           ; 조각: y 217, x 231, 그림 번호 $0149, 속성 $0086
    .byte $D9,$F7,$4A,$01,$86,$00           ; 조각: y 217, x 247, 그림 번호 $014A, 속성 $0086
    .byte $F1,$EC,$B0,$00,$8C,$00           ; 조각: y 241, x 236, 그림 번호 $00B0, 속성 $008C
    .byte $E1,$EC,$B1,$00,$8C,$00           ; 조각: y 225, x 236, 그림 번호 $00B1, 속성 $008C
    .byte $F1,$FC,$B2,$00,$8C,$00           ; 조각: y 241, x 252, 그림 번호 $00B2, 속성 $008C
    .byte $E1,$FC,$B3,$00,$8C,$00           ; 조각: y 225, x 252, 그림 번호 $00B3, 속성 $008C
    .byte $D1,$F0,$B4,$00,$8C,$00           ; 조각: y 209, x 240, 그림 번호 $00B4, 속성 $008C
frame7_D2A8:
    .byte $00                               ; 플래그 $00, 스프라이트 조각 0개
    .word box7_C2C1                         ; 피격 상자
frame7_D2AB:
    .byte $00                               ; 플래그 $00, 스프라이트 조각 0개
    .word boxes_bank7                       ; 피격 상자
frame7_D2AE:
    .byte $0A                               ; 플래그 $00, 스프라이트 조각 10개
    .byte $CA,$08,$B6,$00,$8A,$00           ; 조각: y 202, x 8, 그림 번호 $00B6, 속성 $008A
    .byte $CA,$F6,$4B,$01,$8A,$00           ; 조각: y 202, x 246, 그림 번호 $014B, 속성 $008A
    .byte $D1,$EF,$4C,$01,$86,$00           ; 조각: y 209, x 239, 그림 번호 $014C, 속성 $0086
    .byte $E1,$EF,$4D,$01,$86,$00           ; 조각: y 225, x 239, 그림 번호 $014D, 속성 $0086
    .byte $D8,$FF,$4E,$01,$86,$00           ; 조각: y 216, x 255, 그림 번호 $014E, 속성 $0086
    .byte $F1,$EC,$B0,$00,$8C,$00           ; 조각: y 241, x 236, 그림 번호 $00B0, 속성 $008C
    .byte $E1,$EC,$B1,$00,$8C,$00           ; 조각: y 225, x 236, 그림 번호 $00B1, 속성 $008C
    .byte $F1,$FC,$B2,$00,$8C,$00           ; 조각: y 241, x 252, 그림 번호 $00B2, 속성 $008C
    .byte $E1,$FC,$B3,$00,$8C,$00           ; 조각: y 225, x 252, 그림 번호 $00B3, 속성 $008C
    .byte $D1,$F0,$B4,$00,$8C,$00           ; 조각: y 209, x 240, 그림 번호 $00B4, 속성 $008C
frame7_D2EB:
    .byte $07                               ; 플래그 $00, 스프라이트 조각 7개
    .byte $C9,$E2,$4F,$01,$8A,$00           ; 조각: y 201, x 226, 그림 번호 $014F, 속성 $008A
    .byte $CD,$F7,$50,$01,$86,$00           ; 조각: y 205, x 247, 그림 번호 $0150, 속성 $0086
    .byte $D1,$E9,$51,$01,$86,$00           ; 조각: y 209, x 233, 그림 번호 $0151, 속성 $0086
    .byte $E1,$E9,$52,$01,$86,$00           ; 조각: y 225, x 233, 그림 번호 $0152, 속성 $0086
    .byte $E1,$F0,$23,$00,$8C,$00           ; 조각: y 225, x 240, 그림 번호 $0023, 속성 $008C
    .byte $E1,$00,$24,$00,$8C,$00           ; 조각: y 225, x 0, 그림 번호 $0024, 속성 $008C
    .byte $F1,$F7,$25,$00,$8C,$00           ; 조각: y 241, x 247, 그림 번호 $0025, 속성 $008C
frame7_D316:
    .byte $0A                               ; 플래그 $00, 스프라이트 조각 10개
    .byte $C3,$F6,$53,$01,$85,$00           ; 조각: y 195, x 246, 그림 번호 $0153, 속성 $0085
    .byte $C9,$F0,$54,$01,$86,$00           ; 조각: y 201, x 240, 그림 번호 $0154, 속성 $0086
    .byte $C9,$00,$55,$01,$86,$00           ; 조각: y 201, x 0, 그림 번호 $0155, 속성 $0086
    .byte $D9,$F0,$56,$01,$86,$00           ; 조각: y 217, x 240, 그림 번호 $0156, 속성 $0086
    .byte $D9,$00,$57,$01,$86,$00           ; 조각: y 217, x 0, 그림 번호 $0157, 속성 $0086
    .byte $F1,$F0,$07,$00,$8C,$00           ; 조각: y 241, x 240, 그림 번호 $0007, 속성 $008C
    .byte $F1,$00,$08,$00,$8C,$00           ; 조각: y 241, x 0, 그림 번호 $0008, 속성 $008C
    .byte $E1,$F0,$05,$00,$8C,$00           ; 조각: y 225, x 240, 그림 번호 $0005, 속성 $008C
    .byte $E1,$00,$06,$00,$8C,$00           ; 조각: y 225, x 0, 그림 번호 $0006, 속성 $008C
    .byte $D2,$F8,$09,$00,$8C,$00           ; 조각: y 210, x 248, 그림 번호 $0009, 속성 $008C
    .word box7_C2C1                         ; 피격 상자
frame7_D355:
    .byte $08                               ; 플래그 $00, 스프라이트 조각 8개
    .byte $C2,$F6,$53,$01,$85,$00           ; 조각: y 194, x 246, 그림 번호 $0153, 속성 $0085
    .byte $C8,$F0,$58,$01,$86,$00           ; 조각: y 200, x 240, 그림 번호 $0158, 속성 $0086
    .byte $C8,$00,$59,$01,$86,$00           ; 조각: y 200, x 0, 그림 번호 $0159, 속성 $0086
    .byte $D8,$F0,$5A,$01,$86,$00           ; 조각: y 216, x 240, 그림 번호 $015A, 속성 $0086
    .byte $D8,$00,$5B,$01,$86,$00           ; 조각: y 216, x 0, 그림 번호 $015B, 속성 $0086
    .byte $F1,$F8,$0F,$00,$8C,$00           ; 조각: y 241, x 248, 그림 번호 $000F, 속성 $008C
    .byte $E1,$F8,$0E,$00,$8C,$00           ; 조각: y 225, x 248, 그림 번호 $000E, 속성 $008C
    .byte $D1,$F8,$09,$00,$8C,$00           ; 조각: y 209, x 248, 그림 번호 $0009, 속성 $008C
    .word box7_C2C1                         ; 피격 상자
frame7_D388:
    .byte $08                               ; 플래그 $00, 스프라이트 조각 8개
    .byte $C3,$F6,$53,$01,$85,$00           ; 조각: y 195, x 246, 그림 번호 $0153, 속성 $0085
    .byte $C9,$F0,$5C,$01,$86,$00           ; 조각: y 201, x 240, 그림 번호 $015C, 속성 $0086
    .byte $C9,$00,$5D,$01,$86,$00           ; 조각: y 201, x 0, 그림 번호 $015D, 속성 $0086
    .byte $D9,$F0,$5E,$01,$86,$00           ; 조각: y 217, x 240, 그림 번호 $015E, 속성 $0086
    .byte $D9,$00,$5F,$01,$86,$00           ; 조각: y 217, x 0, 그림 번호 $015F, 속성 $0086
    .byte $E1,$F8,$15,$00,$8C,$00           ; 조각: y 225, x 248, 그림 번호 $0015, 속성 $008C
    .byte $F1,$F7,$14,$00,$8C,$00           ; 조각: y 241, x 247, 그림 번호 $0014, 속성 $008C
    .byte $D2,$F8,$09,$00,$8C,$00           ; 조각: y 210, x 248, 그림 번호 $0009, 속성 $008C
    .word box7_C2C1                         ; 피격 상자
frame7_D3BB:
    .byte $08                               ; 플래그 $00, 스프라이트 조각 8개
    .byte $C2,$F6,$53,$01,$85,$00           ; 조각: y 194, x 246, 그림 번호 $0153, 속성 $0085
    .byte $C8,$F0,$58,$01,$86,$00           ; 조각: y 200, x 240, 그림 번호 $0158, 속성 $0086
    .byte $C8,$00,$59,$01,$86,$00           ; 조각: y 200, x 0, 그림 번호 $0159, 속성 $0086
    .byte $D8,$F0,$5A,$01,$86,$00           ; 조각: y 216, x 240, 그림 번호 $015A, 속성 $0086
    .byte $D8,$00,$5B,$01,$86,$00           ; 조각: y 216, x 0, 그림 번호 $015B, 속성 $0086
    .byte $F1,$F8,$16,$00,$8C,$00           ; 조각: y 241, x 248, 그림 번호 $0016, 속성 $008C
    .byte $E1,$F8,$17,$00,$8C,$00           ; 조각: y 225, x 248, 그림 번호 $0017, 속성 $008C
    .byte $D1,$F8,$09,$00,$8C,$00           ; 조각: y 209, x 248, 그림 번호 $0009, 속성 $008C
    .word box7_C2C1                         ; 피격 상자
frame7_D3EE:
    .byte $0B                               ; 플래그 $00, 스프라이트 조각 11개
    .byte $C3,$F7,$53,$01,$85,$00           ; 조각: y 195, x 247, 그림 번호 $0153, 속성 $0085
    .byte $C9,$F0,$60,$01,$86,$00           ; 조각: y 201, x 240, 그림 번호 $0160, 속성 $0086
    .byte $C9,$00,$61,$01,$86,$00           ; 조각: y 201, x 0, 그림 번호 $0161, 속성 $0086
    .byte $D9,$00,$62,$01,$86,$00           ; 조각: y 217, x 0, 그림 번호 $0162, 속성 $0086
    .byte $D9,$F0,$63,$01,$86,$00           ; 조각: y 217, x 240, 그림 번호 $0163, 속성 $0086
    .byte $D9,$10,$64,$01,$86,$00           ; 조각: y 217, x 16, 그림 번호 $0164, 속성 $0086
    .byte $F1,$F0,$82,$00,$8C,$00           ; 조각: y 241, x 240, 그림 번호 $0082, 속성 $008C
    .byte $F1,$00,$83,$00,$8C,$00           ; 조각: y 241, x 0, 그림 번호 $0083, 속성 $008C
    .byte $E1,$F0,$84,$00,$8C,$00           ; 조각: y 225, x 240, 그림 번호 $0084, 속성 $008C
    .byte $E1,$00,$85,$00,$8C,$00           ; 조각: y 225, x 0, 그림 번호 $0085, 속성 $008C
    .byte $D2,$F8,$86,$00,$8C,$00           ; 조각: y 210, x 248, 그림 번호 $0086, 속성 $008C
    .word box7_C2C1                         ; 피격 상자
    .word boxes_bank7                       ; 공격 상자
frame7_D435:
    .byte $09                               ; 플래그 $00, 스프라이트 조각 9개
    .byte $C2,$F7,$53,$01,$85,$00           ; 조각: y 194, x 247, 그림 번호 $0153, 속성 $0085
    .byte $C8,$F0,$60,$01,$86,$00           ; 조각: y 200, x 240, 그림 번호 $0160, 속성 $0086
    .byte $C8,$00,$61,$01,$86,$00           ; 조각: y 200, x 0, 그림 번호 $0161, 속성 $0086
    .byte $D8,$F0,$63,$01,$86,$00           ; 조각: y 216, x 240, 그림 번호 $0163, 속성 $0086
    .byte $D8,$00,$62,$01,$86,$00           ; 조각: y 216, x 0, 그림 번호 $0162, 속성 $0086
    .byte $D8,$10,$64,$01,$86,$00           ; 조각: y 216, x 16, 그림 번호 $0164, 속성 $0086
    .byte $F1,$F8,$0F,$00,$8C,$00           ; 조각: y 241, x 248, 그림 번호 $000F, 속성 $008C
    .byte $E1,$F8,$0E,$00,$8C,$00           ; 조각: y 225, x 248, 그림 번호 $000E, 속성 $008C
    .byte $D1,$F8,$09,$00,$8C,$00           ; 조각: y 209, x 248, 그림 번호 $0009, 속성 $008C
    .word box7_C2C1                         ; 피격 상자
frame7_D46E:
    .byte $09                               ; 플래그 $00, 스프라이트 조각 9개
    .byte $C3,$F7,$53,$01,$85,$00           ; 조각: y 195, x 247, 그림 번호 $0153, 속성 $0085
    .byte $C9,$F0,$60,$01,$86,$00           ; 조각: y 201, x 240, 그림 번호 $0160, 속성 $0086
    .byte $C9,$00,$61,$01,$86,$00           ; 조각: y 201, x 0, 그림 번호 $0161, 속성 $0086
    .byte $D9,$F0,$63,$01,$86,$00           ; 조각: y 217, x 240, 그림 번호 $0163, 속성 $0086
    .byte $D9,$00,$62,$01,$86,$00           ; 조각: y 217, x 0, 그림 번호 $0162, 속성 $0086
    .byte $D9,$10,$64,$01,$86,$00           ; 조각: y 217, x 16, 그림 번호 $0164, 속성 $0086
    .byte $E1,$F8,$15,$00,$8C,$00           ; 조각: y 225, x 248, 그림 번호 $0015, 속성 $008C
    .byte $F1,$F7,$14,$00,$8C,$00           ; 조각: y 241, x 247, 그림 번호 $0014, 속성 $008C
    .byte $D2,$F8,$09,$00,$8C,$00           ; 조각: y 210, x 248, 그림 번호 $0009, 속성 $008C
    .word box7_C2C1                         ; 피격 상자
frame7_D4A7:
    .byte $09                               ; 플래그 $00, 스프라이트 조각 9개
    .byte $C2,$F7,$53,$01,$85,$00           ; 조각: y 194, x 247, 그림 번호 $0153, 속성 $0085
    .byte $C8,$F0,$60,$01,$86,$00           ; 조각: y 200, x 240, 그림 번호 $0160, 속성 $0086
    .byte $C8,$00,$61,$01,$86,$00           ; 조각: y 200, x 0, 그림 번호 $0161, 속성 $0086
    .byte $D8,$F0,$63,$01,$86,$00           ; 조각: y 216, x 240, 그림 번호 $0163, 속성 $0086
    .byte $D8,$00,$62,$01,$86,$00           ; 조각: y 216, x 0, 그림 번호 $0162, 속성 $0086
    .byte $D8,$10,$64,$01,$86,$00           ; 조각: y 216, x 16, 그림 번호 $0164, 속성 $0086
    .byte $F1,$F8,$16,$00,$8C,$00           ; 조각: y 241, x 248, 그림 번호 $0016, 속성 $008C
    .byte $E1,$F8,$17,$00,$8C,$00           ; 조각: y 225, x 248, 그림 번호 $0017, 속성 $008C
    .byte $D1,$F8,$09,$00,$8C,$00           ; 조각: y 209, x 248, 그림 번호 $0009, 속성 $008C
    .word box7_C2C1                         ; 피격 상자
frame7_D4E0:
    .byte $0A                               ; 플래그 $00, 스프라이트 조각 10개
    .byte $C3,$F8,$65,$01,$85,$00           ; 조각: y 195, x 248, 그림 번호 $0165, 속성 $0085
    .byte $C9,$F0,$66,$01,$86,$00           ; 조각: y 201, x 240, 그림 번호 $0166, 속성 $0086
    .byte $C9,$00,$67,$01,$86,$00           ; 조각: y 201, x 0, 그림 번호 $0167, 속성 $0086
    .byte $D9,$F0,$68,$01,$86,$00           ; 조각: y 217, x 240, 그림 번호 $0168, 속성 $0086
    .byte $D9,$00,$69,$01,$86,$00           ; 조각: y 217, x 0, 그림 번호 $0169, 속성 $0086
    .byte $D9,$10,$6A,$01,$86,$00           ; 조각: y 217, x 16, 그림 번호 $016A, 속성 $0086
    .byte $E1,$F4,$26,$01,$8C,$00           ; 조각: y 225, x 244, 그림 번호 $0126, 속성 $008C
    .byte $E1,$04,$27,$01,$8C,$00           ; 조각: y 225, x 4, 그림 번호 $0127, 속성 $008C
    .byte $F1,$F1,$28,$01,$8C,$00           ; 조각: y 241, x 241, 그림 번호 $0128, 속성 $008C
    .byte $F1,$04,$29,$01,$8C,$00           ; 조각: y 241, x 4, 그림 번호 $0129, 속성 $008C
    .word box7_C2E9                         ; 피격 상자
    .word boxes_bank7                       ; 공격 상자
frame7_D521:
    .byte $09                               ; 플래그 $00, 스프라이트 조각 9개
    .byte $D6,$0E,$6B,$01,$86,$00           ; 조각: y 214, x 14, 그림 번호 $016B, 속성 $0086
    .byte $D6,$FE,$6C,$01,$86,$00           ; 조각: y 214, x 254, 그림 번호 $016C, 속성 $0086
    .byte $D1,$F6,$6D,$01,$86,$00           ; 조각: y 209, x 246, 그림 번호 $016D, 속성 $0086
    .byte $C1,$F6,$6E,$01,$86,$00           ; 조각: y 193, x 246, 그림 번호 $016E, 속성 $0086
    .byte $C4,$F9,$65,$01,$85,$00           ; 조각: y 196, x 249, 그림 번호 $0165, 속성 $0085
    .byte $E1,$F4,$26,$01,$8C,$00           ; 조각: y 225, x 244, 그림 번호 $0126, 속성 $008C
    .byte $E1,$04,$27,$01,$8C,$00           ; 조각: y 225, x 4, 그림 번호 $0127, 속성 $008C
    .byte $F1,$F1,$28,$01,$8C,$00           ; 조각: y 241, x 241, 그림 번호 $0128, 속성 $008C
    .byte $F1,$04,$29,$01,$8C,$00           ; 조각: y 241, x 4, 그림 번호 $0129, 속성 $008C
    .word box7_C301                         ; 피격 상자
    .word boxes_bank7                       ; 공격 상자
frame7_D55C:
    .byte $0B                               ; 플래그 $00, 스프라이트 조각 11개
    .byte $D2,$1D,$6F,$01,$86,$00           ; 조각: y 210, x 29, 그림 번호 $016F, 속성 $0086
    .byte $D1,$0D,$70,$01,$86,$00           ; 조각: y 209, x 13, 그림 번호 $0170, 속성 $0086
    .byte $C1,$F7,$71,$01,$86,$00           ; 조각: y 193, x 247, 그림 번호 $0171, 속성 $0086
    .byte $C1,$07,$72,$01,$86,$00           ; 조각: y 193, x 7, 그림 번호 $0172, 속성 $0086
    .byte $D1,$FD,$73,$01,$86,$00           ; 조각: y 209, x 253, 그림 번호 $0173, 속성 $0086
    .byte $D1,$ED,$74,$01,$86,$00           ; 조각: y 209, x 237, 그림 번호 $0174, 속성 $0086
    .byte $C4,$FF,$65,$01,$85,$00           ; 조각: y 196, x 255, 그림 번호 $0165, 속성 $0085
    .byte $E1,$F8,$2D,$01,$8C,$00           ; 조각: y 225, x 248, 그림 번호 $012D, 속성 $008C
    .byte $E1,$08,$2E,$01,$8C,$00           ; 조각: y 225, x 8, 그림 번호 $012E, 속성 $008C
    .byte $F1,$06,$2F,$01,$8C,$00           ; 조각: y 241, x 6, 그림 번호 $012F, 속성 $008C
    .byte $F1,$F3,$30,$01,$8C,$00           ; 조각: y 241, x 243, 그림 번호 $0130, 속성 $008C
    .word box7_C305                         ; 피격 상자
    .word box7_C309                         ; 공격 상자
frame7_D5A3:
    .byte $0B                               ; 플래그 $00, 스프라이트 조각 11개
    .byte $BF,$EF,$75,$01,$85,$00           ; 조각: y 191, x 239, 그림 번호 $0175, 속성 $0085
    .byte $C1,$DE,$46,$01,$85,$00           ; 조각: y 193, x 222, 그림 번호 $0146, 속성 $0085
    .byte $C9,$E7,$76,$01,$86,$00           ; 조각: y 201, x 231, 그림 번호 $0176, 속성 $0086
    .byte $C9,$F7,$77,$01,$86,$00           ; 조각: y 201, x 247, 그림 번호 $0177, 속성 $0086
    .byte $D9,$E7,$78,$01,$86,$00           ; 조각: y 217, x 231, 그림 번호 $0178, 속성 $0086
    .byte $D9,$F7,$79,$01,$86,$00           ; 조각: y 217, x 247, 그림 번호 $0179, 속성 $0086
    .byte $F1,$EC,$B0,$00,$8C,$00           ; 조각: y 241, x 236, 그림 번호 $00B0, 속성 $008C
    .byte $E1,$EC,$B1,$00,$8C,$00           ; 조각: y 225, x 236, 그림 번호 $00B1, 속성 $008C
    .byte $F1,$FC,$B2,$00,$8C,$00           ; 조각: y 241, x 252, 그림 번호 $00B2, 속성 $008C
    .byte $E1,$FC,$B3,$00,$8C,$00           ; 조각: y 225, x 252, 그림 번호 $00B3, 속성 $008C
    .byte $D1,$F0,$B4,$00,$8C,$00           ; 조각: y 209, x 240, 그림 번호 $00B4, 속성 $008C
frame7_D5E6:
    .byte $00                               ; 플래그 $00, 스프라이트 조각 0개
    .word box7_C2C1                         ; 피격 상자
frame7_D5E9:
    .byte $00                               ; 플래그 $00, 스프라이트 조각 0개
    .word boxes_bank7                       ; 피격 상자
frame7_D5EC:
    .byte $0A                               ; 플래그 $00, 스프라이트 조각 10개
    .byte $CA,$08,$B6,$00,$85,$00           ; 조각: y 202, x 8, 그림 번호 $00B6, 속성 $0085
    .byte $CA,$F7,$7A,$01,$85,$00           ; 조각: y 202, x 247, 그림 번호 $017A, 속성 $0085
    .byte $D1,$EF,$7B,$01,$86,$00           ; 조각: y 209, x 239, 그림 번호 $017B, 속성 $0086
    .byte $E1,$EF,$7C,$01,$86,$00           ; 조각: y 225, x 239, 그림 번호 $017C, 속성 $0086
    .byte $D8,$FF,$7D,$01,$86,$00           ; 조각: y 216, x 255, 그림 번호 $017D, 속성 $0086
    .byte $F1,$EC,$B0,$00,$8C,$00           ; 조각: y 241, x 236, 그림 번호 $00B0, 속성 $008C
    .byte $E1,$EC,$B1,$00,$8C,$00           ; 조각: y 225, x 236, 그림 번호 $00B1, 속성 $008C
    .byte $F1,$FC,$B2,$00,$8C,$00           ; 조각: y 241, x 252, 그림 번호 $00B2, 속성 $008C
    .byte $E1,$FC,$B3,$00,$8C,$00           ; 조각: y 225, x 252, 그림 번호 $00B3, 속성 $008C
    .byte $D1,$F0,$B4,$00,$8C,$00           ; 조각: y 209, x 240, 그림 번호 $00B4, 속성 $008C
frame7_D629:
    .byte $07                               ; 플래그 $00, 스프라이트 조각 7개
    .byte $CA,$E5,$7E,$01,$85,$00           ; 조각: y 202, x 229, 그림 번호 $017E, 속성 $0085
    .byte $CD,$F7,$7F,$01,$86,$00           ; 조각: y 205, x 247, 그림 번호 $017F, 속성 $0086
    .byte $D1,$E9,$80,$01,$86,$00           ; 조각: y 209, x 233, 그림 번호 $0180, 속성 $0086
    .byte $E1,$E9,$81,$01,$86,$00           ; 조각: y 225, x 233, 그림 번호 $0181, 속성 $0086
    .byte $E1,$F0,$23,$00,$8C,$00           ; 조각: y 225, x 240, 그림 번호 $0023, 속성 $008C
    .byte $E1,$00,$24,$00,$8C,$00           ; 조각: y 225, x 0, 그림 번호 $0024, 속성 $008C
    .byte $F1,$F7,$25,$00,$8C,$00           ; 조각: y 241, x 247, 그림 번호 $0025, 속성 $008C
frame7_D654:
    .byte $0A                               ; 플래그 $00, 스프라이트 조각 10개
    .byte $C2,$F7,$82,$01,$8A,$00           ; 조각: y 194, x 247, 그림 번호 $0182, 속성 $008A
    .byte $C9,$F0,$83,$01,$84,$00           ; 조각: y 201, x 240, 그림 번호 $0183, 속성 $0084
    .byte $C9,$00,$84,$01,$84,$00           ; 조각: y 201, x 0, 그림 번호 $0184, 속성 $0084
    .byte $D9,$F0,$85,$01,$84,$00           ; 조각: y 217, x 240, 그림 번호 $0185, 속성 $0084
    .byte $D9,$00,$86,$01,$84,$00           ; 조각: y 217, x 0, 그림 번호 $0186, 속성 $0084
    .byte $F1,$F0,$07,$00,$8F,$00           ; 조각: y 241, x 240, 그림 번호 $0007, 속성 $008F
    .byte $F1,$00,$08,$00,$8F,$00           ; 조각: y 241, x 0, 그림 번호 $0008, 속성 $008F
    .byte $E1,$F0,$05,$00,$8F,$00           ; 조각: y 225, x 240, 그림 번호 $0005, 속성 $008F
    .byte $E1,$00,$06,$00,$8F,$00           ; 조각: y 225, x 0, 그림 번호 $0006, 속성 $008F
    .byte $D2,$F8,$09,$00,$8F,$00           ; 조각: y 210, x 248, 그림 번호 $0009, 속성 $008F
    .word box7_C30D                         ; 피격 상자
frame7_D693:
    .byte $08                               ; 플래그 $00, 스프라이트 조각 8개
    .byte $C1,$F7,$82,$01,$8A,$00           ; 조각: y 193, x 247, 그림 번호 $0182, 속성 $008A
    .byte $C8,$F0,$83,$01,$84,$00           ; 조각: y 200, x 240, 그림 번호 $0183, 속성 $0084
    .byte $C8,$00,$87,$01,$84,$00           ; 조각: y 200, x 0, 그림 번호 $0187, 속성 $0084
    .byte $D8,$F0,$85,$01,$84,$00           ; 조각: y 216, x 240, 그림 번호 $0185, 속성 $0084
    .byte $D8,$00,$88,$01,$84,$00           ; 조각: y 216, x 0, 그림 번호 $0188, 속성 $0084
    .byte $F1,$F8,$0F,$00,$8F,$00           ; 조각: y 241, x 248, 그림 번호 $000F, 속성 $008F
    .byte $E1,$F8,$0E,$00,$8F,$00           ; 조각: y 225, x 248, 그림 번호 $000E, 속성 $008F
    .byte $D1,$F8,$09,$00,$8F,$00           ; 조각: y 209, x 248, 그림 번호 $0009, 속성 $008F
    .word box7_C2C1                         ; 피격 상자
frame7_D6C6:
    .byte $08                               ; 플래그 $00, 스프라이트 조각 8개
    .byte $C2,$F7,$82,$01,$8A,$00           ; 조각: y 194, x 247, 그림 번호 $0182, 속성 $008A
    .byte $C9,$F0,$83,$01,$84,$00           ; 조각: y 201, x 240, 그림 번호 $0183, 속성 $0084
    .byte $C9,$00,$89,$01,$84,$00           ; 조각: y 201, x 0, 그림 번호 $0189, 속성 $0084
    .byte $D9,$F0,$8A,$01,$84,$00           ; 조각: y 217, x 240, 그림 번호 $018A, 속성 $0084
    .byte $D9,$00,$8B,$01,$84,$00           ; 조각: y 217, x 0, 그림 번호 $018B, 속성 $0084
    .byte $F1,$F7,$14,$00,$8F,$00           ; 조각: y 241, x 247, 그림 번호 $0014, 속성 $008F
    .byte $E1,$F8,$15,$00,$8F,$00           ; 조각: y 225, x 248, 그림 번호 $0015, 속성 $008F
    .byte $D2,$F8,$09,$00,$8F,$00           ; 조각: y 210, x 248, 그림 번호 $0009, 속성 $008F
    .word box7_C2C1                         ; 피격 상자
frame7_D6F9:
    .byte $08                               ; 플래그 $00, 스프라이트 조각 8개
    .byte $C1,$F7,$82,$01,$8A,$00           ; 조각: y 193, x 247, 그림 번호 $0182, 속성 $008A
    .byte $C8,$F0,$83,$01,$84,$00           ; 조각: y 200, x 240, 그림 번호 $0183, 속성 $0084
    .byte $C8,$00,$87,$01,$84,$00           ; 조각: y 200, x 0, 그림 번호 $0187, 속성 $0084
    .byte $D8,$F0,$85,$01,$84,$00           ; 조각: y 216, x 240, 그림 번호 $0185, 속성 $0084
    .byte $D8,$00,$88,$01,$84,$00           ; 조각: y 216, x 0, 그림 번호 $0188, 속성 $0084
    .byte $F1,$F8,$16,$00,$8F,$00           ; 조각: y 241, x 248, 그림 번호 $0016, 속성 $008F
    .byte $E1,$F8,$17,$00,$8F,$00           ; 조각: y 225, x 248, 그림 번호 $0017, 속성 $008F
    .byte $D1,$F8,$09,$00,$8F,$00           ; 조각: y 209, x 248, 그림 번호 $0009, 속성 $008F
    .word box7_C2C1                         ; 피격 상자
frame7_D72C:
    .byte $09                               ; 플래그 $00, 스프라이트 조각 9개
    .byte $C4,$FC,$8C,$01,$8A,$00           ; 조각: y 196, x 252, 그림 번호 $018C, 속성 $008A
    .byte $C1,$0C,$8D,$01,$84,$00           ; 조각: y 193, x 12, 그림 번호 $018D, 속성 $0084
    .byte $D1,$08,$8E,$01,$84,$00           ; 조각: y 209, x 8, 그림 번호 $018E, 속성 $0084
    .byte $D2,$F8,$8F,$01,$84,$00           ; 조각: y 210, x 248, 그림 번호 $018F, 속성 $0084
    .byte $C2,$F8,$90,$01,$84,$00           ; 조각: y 194, x 248, 그림 번호 $0190, 속성 $0084
    .byte $E1,$F0,$91,$01,$8F,$00           ; 조각: y 225, x 240, 그림 번호 $0191, 속성 $008F
    .byte $E1,$00,$92,$01,$8F,$00           ; 조각: y 225, x 0, 그림 번호 $0192, 속성 $008F
    .byte $F1,$F0,$93,$01,$8F,$00           ; 조각: y 241, x 240, 그림 번호 $0193, 속성 $008F
    .byte $F1,$00,$94,$01,$8F,$00           ; 조각: y 241, x 0, 그림 번호 $0194, 속성 $008F
    .word box7_C2C5                         ; 피격 상자
frame7_D765:
    .byte $09                               ; 플래그 $00, 스프라이트 조각 9개
    .byte $C1,$0D,$8D,$01,$84,$00           ; 조각: y 193, x 13, 그림 번호 $018D, 속성 $0084
    .byte $D1,$08,$95,$01,$84,$00           ; 조각: y 209, x 8, 그림 번호 $0195, 속성 $0084
    .byte $D2,$F8,$96,$01,$84,$00           ; 조각: y 210, x 248, 그림 번호 $0196, 속성 $0084
    .byte $C9,$F3,$97,$01,$84,$00           ; 조각: y 201, x 243, 그림 번호 $0197, 속성 $0084
    .byte $C4,$FB,$98,$01,$8A,$00           ; 조각: y 196, x 251, 그림 번호 $0198, 속성 $008A
    .byte $E1,$F0,$91,$01,$8F,$00           ; 조각: y 225, x 240, 그림 번호 $0191, 속성 $008F
    .byte $E1,$00,$92,$01,$8F,$00           ; 조각: y 225, x 0, 그림 번호 $0192, 속성 $008F
    .byte $F1,$F0,$93,$01,$8F,$00           ; 조각: y 241, x 240, 그림 번호 $0193, 속성 $008F
    .byte $F1,$00,$94,$01,$8F,$00           ; 조각: y 241, x 0, 그림 번호 $0194, 속성 $008F
    .word box7_C2C5                         ; 피격 상자
frame7_D79E:
    .byte $0A                               ; 플래그 $00, 스프라이트 조각 10개
    .byte $D1,$00,$99,$01,$84,$00           ; 조각: y 209, x 0, 그림 번호 $0199, 속성 $0084
    .byte $D1,$10,$9A,$01,$84,$00           ; 조각: y 209, x 16, 그림 번호 $019A, 속성 $0084
    .byte $C9,$15,$9B,$01,$84,$00           ; 조각: y 201, x 21, 그림 번호 $019B, 속성 $0084
    .byte $D3,$F5,$9C,$01,$84,$00           ; 조각: y 211, x 245, 그림 번호 $019C, 속성 $0084
    .byte $C6,$F0,$9D,$01,$84,$00           ; 조각: y 198, x 240, 그림 번호 $019D, 속성 $0084
    .byte $C5,$FB,$98,$01,$8A,$00           ; 조각: y 197, x 251, 그림 번호 $0198, 속성 $008A
    .byte $E1,$F0,$9E,$01,$8F,$00           ; 조각: y 225, x 240, 그림 번호 $019E, 속성 $008F
    .byte $E1,$00,$9F,$01,$8F,$00           ; 조각: y 225, x 0, 그림 번호 $019F, 속성 $008F
    .byte $F1,$F0,$A0,$01,$8F,$00           ; 조각: y 241, x 240, 그림 번호 $01A0, 속성 $008F
    .byte $F1,$00,$A1,$01,$8F,$00           ; 조각: y 241, x 0, 그림 번호 $01A1, 속성 $008F
    .word box7_C2C5                         ; 피격 상자
frame7_D7DD:
    .byte $0A                               ; 플래그 $00, 스프라이트 조각 10개
    .byte $D1,$00,$99,$01,$84,$00           ; 조각: y 209, x 0, 그림 번호 $0199, 속성 $0084
    .byte $D1,$10,$A2,$01,$84,$00           ; 조각: y 209, x 16, 그림 번호 $01A2, 속성 $0084
    .byte $D3,$F5,$9C,$01,$84,$00           ; 조각: y 211, x 245, 그림 번호 $019C, 속성 $0084
    .byte $C6,$F0,$9D,$01,$84,$00           ; 조각: y 198, x 240, 그림 번호 $019D, 속성 $0084
    .byte $CA,$18,$A3,$01,$84,$00           ; 조각: y 202, x 24, 그림 번호 $01A3, 속성 $0084
    .byte $C5,$FB,$98,$01,$8A,$00           ; 조각: y 197, x 251, 그림 번호 $0198, 속성 $008A
    .byte $E1,$F0,$9E,$01,$8F,$00           ; 조각: y 225, x 240, 그림 번호 $019E, 속성 $008F
    .byte $E1,$00,$9F,$01,$8F,$00           ; 조각: y 225, x 0, 그림 번호 $019F, 속성 $008F
    .byte $F1,$F0,$A0,$01,$8F,$00           ; 조각: y 241, x 240, 그림 번호 $01A0, 속성 $008F
    .byte $F1,$00,$A1,$01,$8F,$00           ; 조각: y 241, x 0, 그림 번호 $01A1, 속성 $008F
    .word box7_C2C5                         ; 피격 상자
frame7_D81C:
    .byte $0A                               ; 플래그 $00, 스프라이트 조각 10개
    .byte $C1,$F6,$A4,$01,$8A,$00           ; 조각: y 193, x 246, 그림 번호 $01A4, 속성 $008A
    .byte $C1,$F0,$A5,$01,$84,$00           ; 조각: y 193, x 240, 그림 번호 $01A5, 속성 $0084
    .byte $D1,$F0,$A6,$01,$84,$00           ; 조각: y 209, x 240, 그림 번호 $01A6, 속성 $0084
    .byte $C9,$00,$A7,$01,$84,$00           ; 조각: y 201, x 0, 그림 번호 $01A7, 속성 $0084
    .byte $D9,$00,$A8,$01,$84,$00           ; 조각: y 217, x 0, 그림 번호 $01A8, 속성 $0084
    .byte $F1,$F0,$34,$00,$8F,$00           ; 조각: y 241, x 240, 그림 번호 $0034, 속성 $008F
    .byte $F1,$00,$35,$00,$8F,$00           ; 조각: y 241, x 0, 그림 번호 $0035, 속성 $008F
    .byte $E1,$F0,$36,$00,$8F,$00           ; 조각: y 225, x 240, 그림 번호 $0036, 속성 $008F
    .byte $E1,$00,$37,$00,$8F,$00           ; 조각: y 225, x 0, 그림 번호 $0037, 속성 $008F
    .byte $D1,$F8,$38,$00,$8F,$00           ; 조각: y 209, x 248, 그림 번호 $0038, 속성 $008F
frame7_D859:
    .byte $0A                               ; 플래그 $00, 스프라이트 조각 10개
    .byte $C1,$F6,$A4,$01,$8A,$00           ; 조각: y 193, x 246, 그림 번호 $01A4, 속성 $008A
    .byte $C1,$F0,$A5,$01,$84,$00           ; 조각: y 193, x 240, 그림 번호 $01A5, 속성 $0084
    .byte $D1,$F0,$A6,$01,$84,$00           ; 조각: y 209, x 240, 그림 번호 $01A6, 속성 $0084
    .byte $C9,$00,$A7,$01,$84,$00           ; 조각: y 201, x 0, 그림 번호 $01A7, 속성 $0084
    .byte $D9,$00,$A8,$01,$84,$00           ; 조각: y 217, x 0, 그림 번호 $01A8, 속성 $0084
    .byte $F1,$F0,$3B,$00,$8F,$00           ; 조각: y 241, x 240, 그림 번호 $003B, 속성 $008F
    .byte $F1,$00,$3C,$00,$8F,$00           ; 조각: y 241, x 0, 그림 번호 $003C, 속성 $008F
    .byte $E1,$F0,$39,$00,$8F,$00           ; 조각: y 225, x 240, 그림 번호 $0039, 속성 $008F
    .byte $E1,$00,$3A,$00,$8F,$00           ; 조각: y 225, x 0, 그림 번호 $003A, 속성 $008F
    .byte $D1,$F8,$38,$00,$8F,$00           ; 조각: y 209, x 248, 그림 번호 $0038, 속성 $008F
frame7_D896:
    .byte $0A                               ; 플래그 $00, 스프라이트 조각 10개
    .byte $C1,$F6,$A4,$01,$8A,$00           ; 조각: y 193, x 246, 그림 번호 $01A4, 속성 $008A
    .byte $C1,$F0,$A5,$01,$84,$00           ; 조각: y 193, x 240, 그림 번호 $01A5, 속성 $0084
    .byte $D1,$F0,$A6,$01,$84,$00           ; 조각: y 209, x 240, 그림 번호 $01A6, 속성 $0084
    .byte $C9,$00,$A7,$01,$84,$00           ; 조각: y 201, x 0, 그림 번호 $01A7, 속성 $0084
    .byte $D9,$00,$A8,$01,$84,$00           ; 조각: y 217, x 0, 그림 번호 $01A8, 속성 $0084
    .byte $F1,$F0,$3F,$00,$8F,$00           ; 조각: y 241, x 240, 그림 번호 $003F, 속성 $008F
    .byte $F1,$00,$40,$00,$8F,$00           ; 조각: y 241, x 0, 그림 번호 $0040, 속성 $008F
    .byte $E1,$F0,$3D,$00,$8F,$00           ; 조각: y 225, x 240, 그림 번호 $003D, 속성 $008F
    .byte $E1,$00,$3E,$00,$8F,$00           ; 조각: y 225, x 0, 그림 번호 $003E, 속성 $008F
    .byte $D1,$F8,$38,$00,$8F,$00           ; 조각: y 209, x 248, 그림 번호 $0038, 속성 $008F
frame7_D8D3:
    .byte $0A                               ; 플래그 $00, 스프라이트 조각 10개
    .byte $C1,$F6,$A4,$01,$8A,$00           ; 조각: y 193, x 246, 그림 번호 $01A4, 속성 $008A
    .byte $C1,$F0,$A5,$01,$84,$00           ; 조각: y 193, x 240, 그림 번호 $01A5, 속성 $0084
    .byte $D1,$F0,$A6,$01,$84,$00           ; 조각: y 209, x 240, 그림 번호 $01A6, 속성 $0084
    .byte $C9,$00,$A7,$01,$84,$00           ; 조각: y 201, x 0, 그림 번호 $01A7, 속성 $0084
    .byte $D9,$00,$A8,$01,$84,$00           ; 조각: y 217, x 0, 그림 번호 $01A8, 속성 $0084
    .byte $F1,$F0,$43,$00,$8F,$00           ; 조각: y 241, x 240, 그림 번호 $0043, 속성 $008F
    .byte $F1,$00,$44,$00,$8F,$00           ; 조각: y 241, x 0, 그림 번호 $0044, 속성 $008F
    .byte $E1,$F0,$41,$00,$8F,$00           ; 조각: y 225, x 240, 그림 번호 $0041, 속성 $008F
    .byte $E1,$00,$42,$00,$8F,$00           ; 조각: y 225, x 0, 그림 번호 $0042, 속성 $008F
    .byte $D1,$F8,$38,$00,$8F,$00           ; 조각: y 209, x 248, 그림 번호 $0038, 속성 $008F
frame7_D910:
    .byte $0B                               ; 플래그 $00, 스프라이트 조각 11개
    .byte $C1,$DE,$46,$01,$8A,$00           ; 조각: y 193, x 222, 그림 번호 $0146, 속성 $008A
    .byte $C1,$EF,$A9,$01,$8A,$00           ; 조각: y 193, x 239, 그림 번호 $01A9, 속성 $008A
    .byte $C9,$E7,$AA,$01,$84,$00           ; 조각: y 201, x 231, 그림 번호 $01AA, 속성 $0084
    .byte $D9,$E7,$AB,$01,$84,$00           ; 조각: y 217, x 231, 그림 번호 $01AB, 속성 $0084
    .byte $C9,$F7,$AC,$01,$84,$00           ; 조각: y 201, x 247, 그림 번호 $01AC, 속성 $0084
    .byte $D9,$F7,$AD,$01,$84,$00           ; 조각: y 217, x 247, 그림 번호 $01AD, 속성 $0084
    .byte $F1,$EC,$B0,$00,$8F,$00           ; 조각: y 241, x 236, 그림 번호 $00B0, 속성 $008F
    .byte $E1,$EC,$B1,$00,$8F,$00           ; 조각: y 225, x 236, 그림 번호 $00B1, 속성 $008F
    .byte $F1,$FC,$B2,$00,$8F,$00           ; 조각: y 241, x 252, 그림 번호 $00B2, 속성 $008F
    .byte $E1,$FC,$B3,$00,$8F,$00           ; 조각: y 225, x 252, 그림 번호 $00B3, 속성 $008F
    .byte $D1,$F0,$B4,$00,$8F,$00           ; 조각: y 209, x 240, 그림 번호 $00B4, 속성 $008F
frame7_D953:
    .byte $00                               ; 플래그 $00, 스프라이트 조각 0개
    .word box7_C2C1                         ; 피격 상자
frame7_D956:
    .byte $00                               ; 플래그 $00, 스프라이트 조각 0개
    .word boxes_bank7                       ; 피격 상자
frame7_D959:
    .byte $0B                               ; 플래그 $00, 스프라이트 조각 11개
    .byte $C9,$F7,$AE,$01,$8A,$00           ; 조각: y 201, x 247, 그림 번호 $01AE, 속성 $008A
    .byte $CA,$08,$B6,$00,$8A,$00           ; 조각: y 202, x 8, 그림 번호 $00B6, 속성 $008A
    .byte $D1,$EF,$AF,$01,$84,$00           ; 조각: y 209, x 239, 그림 번호 $01AF, 속성 $0084
    .byte $E1,$EF,$B0,$01,$84,$00           ; 조각: y 225, x 239, 그림 번호 $01B0, 속성 $0084
    .byte $E1,$FF,$B1,$01,$84,$00           ; 조각: y 225, x 255, 그림 번호 $01B1, 속성 $0084
    .byte $D1,$FF,$B2,$01,$84,$00           ; 조각: y 209, x 255, 그림 번호 $01B2, 속성 $0084
    .byte $F1,$EC,$B0,$00,$8F,$00           ; 조각: y 241, x 236, 그림 번호 $00B0, 속성 $008F
    .byte $E1,$EC,$B1,$00,$8F,$00           ; 조각: y 225, x 236, 그림 번호 $00B1, 속성 $008F
    .byte $F1,$FC,$B2,$00,$8F,$00           ; 조각: y 241, x 252, 그림 번호 $00B2, 속성 $008F
    .byte $E1,$FC,$B3,$00,$8F,$00           ; 조각: y 225, x 252, 그림 번호 $00B3, 속성 $008F
    .byte $D1,$F0,$B4,$00,$8F,$00           ; 조각: y 209, x 240, 그림 번호 $00B4, 속성 $008F
frame7_D99C:
    .byte $07                               ; 플래그 $00, 스프라이트 조각 7개
    .byte $CB,$E5,$B3,$01,$8A,$00           ; 조각: y 203, x 229, 그림 번호 $01B3, 속성 $008A
    .byte $CD,$F7,$B4,$01,$84,$00           ; 조각: y 205, x 247, 그림 번호 $01B4, 속성 $0084
    .byte $D1,$E9,$B5,$01,$84,$00           ; 조각: y 209, x 233, 그림 번호 $01B5, 속성 $0084
    .byte $E1,$E9,$B6,$01,$84,$00           ; 조각: y 225, x 233, 그림 번호 $01B6, 속성 $0084
    .byte $E1,$F0,$23,$00,$8F,$00           ; 조각: y 225, x 240, 그림 번호 $0023, 속성 $008F
    .byte $E1,$00,$24,$00,$8F,$00           ; 조각: y 225, x 0, 그림 번호 $0024, 속성 $008F
    .byte $F1,$F7,$25,$00,$8F,$00           ; 조각: y 241, x 247, 그림 번호 $0025, 속성 $008F
frame7_D9C7:
    .byte $01                               ; 플래그 $00, 스프라이트 조각 1개
    .byte $F9,$00,$00,$00,$82,$00           ; 조각: y 249, x 0, 그림 번호 $0000, 속성 $0082
frame7_D9CE:
    .byte $01                               ; 플래그 $00, 스프라이트 조각 1개
    .byte $F9,$00,$01,$00,$82,$00           ; 조각: y 249, x 0, 그림 번호 $0001, 속성 $0082
    .word box7_C31D                         ; 피격 상자
    .word box7_C31D                         ; 공격 상자
frame7_D9D9:
    .byte $0A                               ; 플래그 $00, 스프라이트 조각 10개
    .byte $F1,$E0,$B7,$01,$8F,$00           ; 조각: y 241, x 224, 그림 번호 $01B7, 속성 $008F
    .byte $F1,$F0,$B8,$01,$8F,$00           ; 조각: y 241, x 240, 그림 번호 $01B8, 속성 $008F
    .byte $F1,$00,$B9,$01,$8F,$00           ; 조각: y 241, x 0, 그림 번호 $01B9, 속성 $008F
    .byte $F1,$10,$BA,$01,$8F,$00           ; 조각: y 241, x 16, 그림 번호 $01BA, 속성 $008F
    .byte $E1,$E0,$BB,$01,$8E,$00           ; 조각: y 225, x 224, 그림 번호 $01BB, 속성 $008E
    .byte $E1,$F0,$BC,$01,$8E,$00           ; 조각: y 225, x 240, 그림 번호 $01BC, 속성 $008E
    .byte $E1,$00,$BD,$01,$8E,$00           ; 조각: y 225, x 0, 그림 번호 $01BD, 속성 $008E
    .byte $E1,$10,$BE,$01,$8E,$00           ; 조각: y 225, x 16, 그림 번호 $01BE, 속성 $008E
    .byte $D1,$F8,$BF,$01,$8D,$00           ; 조각: y 209, x 248, 그림 번호 $01BF, 속성 $008D
    .byte $D1,$08,$C0,$01,$8F,$00           ; 조각: y 209, x 8, 그림 번호 $01C0, 속성 $008F
    .word boxes_bank7                       ; 피격 상자
    .word box7_C2BD                         ; 공격 상자
frame7_DA1A:
    .byte $0A                               ; 플래그 $00, 스프라이트 조각 10개
    .byte $F1,$E0,$B7,$01,$8F,$00           ; 조각: y 241, x 224, 그림 번호 $01B7, 속성 $008F
    .byte $F1,$F0,$B8,$01,$8F,$00           ; 조각: y 241, x 240, 그림 번호 $01B8, 속성 $008F
    .byte $F1,$00,$B9,$01,$8F,$00           ; 조각: y 241, x 0, 그림 번호 $01B9, 속성 $008F
    .byte $F1,$10,$BA,$01,$8F,$00           ; 조각: y 241, x 16, 그림 번호 $01BA, 속성 $008F
    .byte $E1,$E0,$C1,$01,$8E,$00           ; 조각: y 225, x 224, 그림 번호 $01C1, 속성 $008E
    .byte $E1,$F0,$BC,$01,$8E,$00           ; 조각: y 225, x 240, 그림 번호 $01BC, 속성 $008E
    .byte $E1,$00,$BD,$01,$8E,$00           ; 조각: y 225, x 0, 그림 번호 $01BD, 속성 $008E
    .byte $E1,$10,$C2,$01,$8E,$00           ; 조각: y 225, x 16, 그림 번호 $01C2, 속성 $008E
    .byte $D1,$F8,$BF,$01,$8D,$00           ; 조각: y 209, x 248, 그림 번호 $01BF, 속성 $008D
    .byte $D1,$08,$C0,$01,$8F,$00           ; 조각: y 209, x 8, 그림 번호 $01C0, 속성 $008F
    .word boxes_bank7                       ; 피격 상자
    .word box7_C2BD                         ; 공격 상자
frame7_DA5B:
    .byte $07                               ; 플래그 $00, 스프라이트 조각 7개
    .byte $C9,$F0,$C3,$01,$8F,$00           ; 조각: y 201, x 240, 그림 번호 $01C3, 속성 $008F
    .byte $EE,$00,$C4,$01,$8F,$00           ; 조각: y 238, x 0, 그림 번호 $01C4, 속성 $008F
    .byte $DE,$00,$C5,$01,$8F,$00           ; 조각: y 222, x 0, 그림 번호 $01C5, 속성 $008F
    .byte $CE,$00,$C6,$01,$8F,$00           ; 조각: y 206, x 0, 그림 번호 $01C6, 속성 $008F
    .byte $D9,$F0,$C7,$01,$8D,$00           ; 조각: y 217, x 240, 그림 번호 $01C7, 속성 $008D
    .byte $E9,$F0,$C8,$01,$8E,$00           ; 조각: y 233, x 240, 그림 번호 $01C8, 속성 $008E
    .byte $F9,$F4,$C9,$01,$8F,$00           ; 조각: y 249, x 244, 그림 번호 $01C9, 속성 $008F
    .word boxes_bank7                       ; 피격 상자
    .word boxes_bank7                       ; 공격 상자
frame7_DA8A:
    .byte $06                               ; 플래그 $00, 스프라이트 조각 6개
    .byte $F9,$00,$CA,$01,$8F,$00           ; 조각: y 249, x 0, 그림 번호 $01CA, 속성 $008F
    .byte $E9,$FA,$CB,$01,$8F,$00           ; 조각: y 233, x 250, 그림 번호 $01CB, 속성 $008F
    .byte $D9,$FA,$CC,$01,$8F,$00           ; 조각: y 217, x 250, 그림 번호 $01CC, 속성 $008F
    .byte $F9,$F0,$CD,$01,$8E,$00           ; 조각: y 249, x 240, 그림 번호 $01CD, 속성 $008E
    .byte $E9,$EA,$CE,$01,$8D,$00           ; 조각: y 233, x 234, 그림 번호 $01CE, 속성 $008D
    .byte $D9,$EA,$CF,$01,$8E,$00           ; 조각: y 217, x 234, 그림 번호 $01CF, 속성 $008E
    .word boxes_bank7                       ; 피격 상자
    .word boxes_bank7                       ; 공격 상자
frame7_DAB3:
    .byte $11                               ; 플래그 $00, 스프라이트 조각 17개
    .byte $BE,$FD,$D0,$01,$89,$00           ; 조각: y 190, x 253, 그림 번호 $01D0, 속성 $0089
    .byte $D1,$ED,$D1,$01,$8B,$00           ; 조각: y 209, x 237, 그림 번호 $01D1, 속성 $008B
    .byte $E1,$F1,$D2,$01,$8B,$00           ; 조각: y 225, x 241, 그림 번호 $01D2, 속성 $008B
    .byte $F1,$F1,$D3,$01,$8B,$00           ; 조각: y 241, x 241, 그림 번호 $01D3, 속성 $008B
    .byte $C1,$F0,$D4,$01,$88,$00           ; 조각: y 193, x 240, 그림 번호 $01D4, 속성 $0088
    .byte $D1,$F0,$D5,$01,$88,$00           ; 조각: y 209, x 240, 그림 번호 $01D5, 속성 $0088
    .byte $C9,$00,$D6,$01,$8A,$00           ; 조각: y 201, x 0, 그림 번호 $01D6, 속성 $008A
    .byte $D1,$F8,$BF,$01,$8D,$00           ; 조각: y 209, x 248, 그림 번호 $01BF, 속성 $008D
    .byte $D1,$08,$C0,$01,$8F,$00           ; 조각: y 209, x 8, 그림 번호 $01C0, 속성 $008F
    .byte $E1,$E0,$BB,$01,$8E,$00           ; 조각: y 225, x 224, 그림 번호 $01BB, 속성 $008E
    .byte $E1,$F0,$BC,$01,$8E,$00           ; 조각: y 225, x 240, 그림 번호 $01BC, 속성 $008E
    .byte $E1,$00,$BD,$01,$8E,$00           ; 조각: y 225, x 0, 그림 번호 $01BD, 속성 $008E
    .byte $E1,$10,$BE,$01,$8E,$00           ; 조각: y 225, x 16, 그림 번호 $01BE, 속성 $008E
    .byte $F1,$E0,$B7,$01,$8F,$00           ; 조각: y 241, x 224, 그림 번호 $01B7, 속성 $008F
    .byte $F1,$F0,$B8,$01,$8F,$00           ; 조각: y 241, x 240, 그림 번호 $01B8, 속성 $008F
    .byte $F1,$00,$B9,$01,$8F,$00           ; 조각: y 241, x 0, 그림 번호 $01B9, 속성 $008F
    .byte $F1,$10,$BA,$01,$8F,$00           ; 조각: y 241, x 16, 그림 번호 $01BA, 속성 $008F
    .word box7_C2B9                         ; 피격 상자
    .word box7_C2BD                         ; 공격 상자
frame7_DB1E:
    .byte $11                               ; 플래그 $00, 스프라이트 조각 17개
    .byte $F1,$F1,$D3,$01,$8B,$00           ; 조각: y 241, x 241, 그림 번호 $01D3, 속성 $008B
    .byte $E1,$F1,$D2,$01,$8B,$00           ; 조각: y 225, x 241, 그림 번호 $01D2, 속성 $008B
    .byte $D1,$ED,$D1,$01,$8B,$00           ; 조각: y 209, x 237, 그림 번호 $01D1, 속성 $008B
    .byte $BE,$FD,$D0,$01,$89,$00           ; 조각: y 190, x 253, 그림 번호 $01D0, 속성 $0089
    .byte $C1,$F0,$D4,$01,$88,$00           ; 조각: y 193, x 240, 그림 번호 $01D4, 속성 $0088
    .byte $D1,$F0,$D5,$01,$88,$00           ; 조각: y 209, x 240, 그림 번호 $01D5, 속성 $0088
    .byte $C9,$00,$D6,$01,$8A,$00           ; 조각: y 201, x 0, 그림 번호 $01D6, 속성 $008A
    .byte $D1,$F8,$BF,$01,$8D,$00           ; 조각: y 209, x 248, 그림 번호 $01BF, 속성 $008D
    .byte $D1,$08,$C0,$01,$8F,$00           ; 조각: y 209, x 8, 그림 번호 $01C0, 속성 $008F
    .byte $E1,$E0,$C1,$01,$8E,$00           ; 조각: y 225, x 224, 그림 번호 $01C1, 속성 $008E
    .byte $E1,$F0,$BC,$01,$8E,$00           ; 조각: y 225, x 240, 그림 번호 $01BC, 속성 $008E
    .byte $E1,$00,$BD,$01,$8E,$00           ; 조각: y 225, x 0, 그림 번호 $01BD, 속성 $008E
    .byte $E1,$10,$C2,$01,$8E,$00           ; 조각: y 225, x 16, 그림 번호 $01C2, 속성 $008E
    .byte $F1,$E0,$B7,$01,$8F,$00           ; 조각: y 241, x 224, 그림 번호 $01B7, 속성 $008F
    .byte $F1,$F0,$B8,$01,$8F,$00           ; 조각: y 241, x 240, 그림 번호 $01B8, 속성 $008F
    .byte $F1,$00,$B9,$01,$8F,$00           ; 조각: y 241, x 0, 그림 번호 $01B9, 속성 $008F
    .byte $F1,$10,$BA,$01,$8F,$00           ; 조각: y 241, x 16, 그림 번호 $01BA, 속성 $008F
    .word box7_C2B9                         ; 피격 상자
    .word box7_C2BD                         ; 공격 상자
frame7_DB89:
    .byte $10                               ; 플래그 $00, 스프라이트 조각 16개
    .byte $C5,$F4,$D7,$01,$89,$00           ; 조각: y 197, x 244, 그림 번호 $01D7, 속성 $0089
    .byte $E1,$00,$D8,$01,$8B,$00           ; 조각: y 225, x 0, 그림 번호 $01D8, 속성 $008B
    .byte $F1,$00,$D9,$01,$8B,$00           ; 조각: y 241, x 0, 그림 번호 $01D9, 속성 $008B
    .byte $E4,$F0,$DA,$01,$8B,$00           ; 조각: y 228, x 240, 그림 번호 $01DA, 속성 $008B
    .byte $F4,$E8,$DB,$01,$8B,$00           ; 조각: y 244, x 232, 그림 번호 $01DB, 속성 $008B
    .byte $D9,$EC,$DC,$01,$88,$00           ; 조각: y 217, x 236, 그림 번호 $01DC, 속성 $0088
    .byte $D9,$FC,$DD,$01,$88,$00           ; 조각: y 217, x 252, 그림 번호 $01DD, 속성 $0088
    .byte $C9,$ED,$DE,$01,$8A,$00           ; 조각: y 201, x 237, 그림 번호 $01DE, 속성 $008A
    .byte $C9,$FD,$DF,$01,$8A,$00           ; 조각: y 201, x 253, 그림 번호 $01DF, 속성 $008A
    .byte $C9,$F0,$C3,$01,$8F,$00           ; 조각: y 201, x 240, 그림 번호 $01C3, 속성 $008F
    .byte $CE,$00,$C6,$01,$8F,$00           ; 조각: y 206, x 0, 그림 번호 $01C6, 속성 $008F
    .byte $DE,$00,$C5,$01,$8F,$00           ; 조각: y 222, x 0, 그림 번호 $01C5, 속성 $008F
    .byte $EE,$00,$C4,$01,$8F,$00           ; 조각: y 238, x 0, 그림 번호 $01C4, 속성 $008F
    .byte $D9,$F0,$C7,$01,$8D,$00           ; 조각: y 217, x 240, 그림 번호 $01C7, 속성 $008D
    .byte $E9,$F0,$C8,$01,$8E,$00           ; 조각: y 233, x 240, 그림 번호 $01C8, 속성 $008E
    .byte $F9,$F4,$C9,$01,$8F,$00           ; 조각: y 249, x 244, 그림 번호 $01C9, 속성 $008F
frame7_DBEA:
    .byte $00                               ; 플래그 $00, 스프라이트 조각 0개
frame7_DBEB:
    .byte $00                               ; 플래그 $00, 스프라이트 조각 0개
frame7_DBEC:
    .byte $09                               ; 플래그 $00, 스프라이트 조각 9개
    .byte $C1,$E0,$E0,$01,$88,$00           ; 조각: y 193, x 224, 그림 번호 $01E0, 속성 $0088
    .byte $D1,$E0,$E1,$01,$88,$00           ; 조각: y 209, x 224, 그림 번호 $01E1, 속성 $0088
    .byte $DF,$DE,$E2,$01,$8A,$00           ; 조각: y 223, x 222, 그림 번호 $01E2, 속성 $008A
    .byte $C1,$F0,$E3,$01,$8A,$00           ; 조각: y 193, x 240, 그림 번호 $01E3, 속성 $008A
    .byte $D1,$D8,$E4,$01,$89,$00           ; 조각: y 209, x 216, 그림 번호 $01E4, 속성 $0089
    .byte $E1,$ED,$E5,$01,$8B,$00           ; 조각: y 225, x 237, 그림 번호 $01E5, 속성 $008B
    .byte $D1,$ED,$E6,$01,$8B,$00           ; 조각: y 209, x 237, 그림 번호 $01E6, 속성 $008B
    .byte $CD,$F7,$E7,$01,$8B,$00           ; 조각: y 205, x 247, 그림 번호 $01E7, 속성 $008B
    .byte $E1,$F8,$E8,$01,$8B,$00           ; 조각: y 225, x 248, 그림 번호 $01E8, 속성 $008B
    ; -- 실행 중 읽힌 적 없는 바이트: $DC23, 989바이트
.if BUGFIX
; [수정 4] 공격 상자 포인터를 덧붙인 그림 복사본. 원래 그림은 공격이 아닌 동작에서도 쓰므로 그대로 둔다.
fix_frames_start:
fix_frame7_CD66:
    .byte $0B                               ; 플래그 $00, 스프라이트 조각 11개
    .byte $C2,$F7,$E1,$00,$8E,$00           ; 조각: y 194, x 247, 그림 번호 $00E1, 속성 $008E
    .byte $C9,$F0,$EA,$00,$8E,$00           ; 조각: y 201, x 240, 그림 번호 $00EA, 속성 $008E
    .byte $C9,$00,$F1,$00,$8E,$00           ; 조각: y 201, x 0, 그림 번호 $00F1, 속성 $008E
    .byte $D9,$F0,$F2,$00,$8E,$00           ; 조각: y 217, x 240, 그림 번호 $00F2, 속성 $008E
    .byte $D9,$00,$F3,$00,$8E,$00           ; 조각: y 217, x 0, 그림 번호 $00F3, 속성 $008E
    .byte $D8,$10,$F4,$00,$8E,$00           ; 조각: y 216, x 16, 그림 번호 $00F4, 속성 $008E
    .byte $F1,$F0,$82,$00,$8D,$00           ; 조각: y 241, x 240, 그림 번호 $0082, 속성 $008D
    .byte $F1,$00,$83,$00,$8D,$00           ; 조각: y 241, x 0, 그림 번호 $0083, 속성 $008D
    .byte $E1,$F0,$84,$00,$8D,$00           ; 조각: y 225, x 240, 그림 번호 $0084, 속성 $008D
    .byte $E1,$00,$85,$00,$8D,$00           ; 조각: y 225, x 0, 그림 번호 $0085, 속성 $008D
    .byte $D2,$F8,$86,$00,$8D,$00           ; 조각: y 210, x 248, 그림 번호 $0086, 속성 $008D
    .word box7_C2C1                         ; 피격 상자
    .word boxes_bank7                       ; 추가한 공격 상자(크기 0 = 공격 없음)
fix_frame7_D0CF:
    .byte $08                               ; 플래그 $00, 스프라이트 조각 8개
    .byte $C1,$F4,$22,$01,$8A,$00           ; 조각: y 193, x 244, 그림 번호 $0122, 속성 $008A
    .byte $C9,$F3,$23,$01,$86,$00           ; 조각: y 201, x 243, 그림 번호 $0123, 속성 $0086
    .byte $D9,$F3,$24,$01,$86,$00           ; 조각: y 217, x 243, 그림 번호 $0124, 속성 $0086
    .byte $CE,$03,$25,$01,$86,$00           ; 조각: y 206, x 3, 그림 번호 $0125, 속성 $0086
    .byte $E1,$F0,$26,$01,$8C,$00           ; 조각: y 225, x 240, 그림 번호 $0126, 속성 $008C
    .byte $E1,$00,$27,$01,$8C,$00           ; 조각: y 225, x 0, 그림 번호 $0127, 속성 $008C
    .byte $F1,$ED,$28,$01,$8C,$00           ; 조각: y 241, x 237, 그림 번호 $0128, 속성 $008C
    .byte $F1,$00,$29,$01,$8C,$00           ; 조각: y 241, x 0, 그림 번호 $0129, 속성 $008C
    .word box7_C2E9                         ; 피격 상자
    .word boxes_bank7                       ; 추가한 공격 상자(크기 0 = 공격 없음)
fix_frames_end:
    .res 989 - (fix_frames_end - fix_frames_start), $FF
.else
    .res 989, $FF
.endif
