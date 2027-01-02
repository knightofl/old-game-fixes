; =============================================================================================
; 화면 코드가 읽는 분기표, 글, 팔레트, 자료 표
; screens/main.s가 읽는 조각. 줄 끝 주석 = 원본 뱅크:주소, 원본 Z80 명령, 설명. 읽는 법은 README.md.
; =============================================================================================

.segment "SCRDATA"

; 분기표: ending_st13_scroll_credits 안의 6:AED1에서 쓴다.
t_6_AED1:
    .addr z_ending_credits_sub0_wait                ; 6:AED4  [0] 시작 전 대기
    .addr z_ending_credits_sub1_print_list1         ; 6:AED6  [1] 첫 묶음 출력
    .addr z_ending_credits_sub2_wait_reset          ; 6:AED8  [2] 대기 뒤 줄 번호 초기화
    .addr z_ending_credits_sub3_print_list2         ; 6:AEDA  [3] 둘째 묶음 출력
    .addr z_ending_credits_sub4_wait_done           ; 6:AEDC  [4] 대기 뒤 단계 14로

; 분기표: objB_upd_09 안의 6:B276에서 쓴다.
t_6_B276:
    .addr z_objB09_st0_blink                        ; 6:B279  [0] 점멸
    .addr z_objB09_st1_show                         ; 6:B27B  [1] 계속 표시
    .addr z_objB09_st2_leave_up                     ; 6:B27D  [2] 위로 퇴장

; 분기표: spawn_obj_b_by_kind 안의 1:737B에서 쓴다.
t_1_737B:
    .addr z_state16_nop                             ; 1:737E  종류 1: 스프라이트를 가리는 영역
    .addr z_state16_nop                             ; 1:7380  종류 2: 영목(아이템 16h~1Bh)으로 여는 문
    .addr z_state16_nop                             ; 1:7382  종류 3: 보스가 준 영목(1Ch~20h)으로 여는 문
    .addr z_state16_nop                             ; 1:7384  종류 4: 보스 구역 입구 (영목 10h~15h)
    .addr z_state16_nop                             ; 1:7386  종류 5: 보스 구역 출구
    .addr z_state16_nop                             ; 1:7388  종류 6: 순간이동 블록 한 쌍
    .addr z_spawn_obj_b_kind_none                   ; 1:738A  종류 7: 없음
    .addr z_state16_nop                             ; 1:738C  종류 8: 뿔 달린 큰 가면
    .addr z_objB_init_09                            ; 1:738E  [8] 종류 9 = 엔딩의 불사조. 뱅크 6이 A000h에 있을 때 실행
    .addr z_state16_nop                             ; 1:7390  [9]
    .addr z_state16_nop                             ; 1:7392  [10]
    .addr z_state16_nop                             ; 1:7394  [11]
    .addr z_state16_nop                             ; 1:7396  [12]
    .addr z_state16_nop                             ; 1:7398  [13]
    .addr z_state16_nop                             ; 1:739A  [14]
    .addr z_state16_nop                             ; 1:739C  [15]
    .addr z_spawn_obj_b_kind_none                   ; 1:739E  [16]
    .addr z_spawn_obj_b_kind_none                   ; 1:73A0  [17]
    .addr z_spawn_obj_b_kind_none                   ; 1:73A2  [18]
    .addr z_spawn_obj_b_kind_none                   ; 1:73A4  [19]
    .addr z_spawn_obj_b_kind_none                   ; 1:73A6  [20]
    .addr z_spawn_obj_b_kind_none                   ; 1:73A8  [21]
    .addr z_spawn_obj_b_kind_none                   ; 1:73AA  [22]
    .addr z_spawn_obj_b_kind_none                   ; 1:73AC  [23]
    .addr z_spawn_obj_b_kind_none                   ; 1:73AE  [24]
    .addr z_spawn_obj_b_kind_none                   ; 1:73B0  [25]
    .addr z_spawn_obj_b_kind_none                   ; 1:73B2  [26]
    .addr z_spawn_obj_b_kind_none                   ; 1:73B4  [27]
    .addr z_spawn_obj_b_kind_none                   ; 1:73B6  [28]
    .addr z_spawn_obj_b_kind_none                   ; 1:73B8  [29]
    .addr z_spawn_obj_b_kind_none                   ; 1:73BA  [30]

; 분기표: enemyA_dispatch 안의 1:6873에서 쓴다.
t_1_6873:
    .addr z_state16_nop                             ; 1:6876  타입 01h
    .addr z_state16_nop                             ; 1:6878  타입 02h
    .addr z_state16_nop                             ; 1:687A  타입 03h
    .addr z_state16_nop                             ; 1:687C  타입 04h
    .addr z_state16_nop                             ; 1:687E  타입 05h
    .addr z_state16_nop                             ; 1:6880  타입 06h
    .addr z_state16_nop                             ; 1:6882  타입 07h
    .addr z_state16_nop                             ; 1:6884  타입 08h
    .addr z_state16_nop                             ; 1:6886  [8]
    .addr z_state16_nop                             ; 1:6888  [9]
    .addr z_state16_nop                             ; 1:688A  [10]
    .addr z_state16_nop                             ; 1:688C  [11]
    .addr z_state16_nop                             ; 1:688E  [12]
    .addr z_state16_nop                             ; 1:6890  [13]
    .addr z_state16_nop                             ; 1:6892  [14]
    .addr z_state16_nop                             ; 1:6894  [15]
    .addr z_state16_nop                             ; 1:6896  [16]
    .addr z_state16_nop                             ; 1:6898  [17]
    .addr z_state16_nop                             ; 1:689A  [18]
    .addr z_state16_nop                             ; 1:689C  [19]
    .addr z_state16_nop                             ; 1:689E  [20]
    .addr z_state16_nop                             ; 1:68A0  [21]
    .addr z_state16_nop                             ; 1:68A2  [22]
    .addr z_state16_nop                             ; 1:68A4  [23]
    .addr z_state16_nop                             ; 1:68A6  [24]
    .addr z_state16_nop                             ; 1:68A8  [25]
    .addr z_state16_nop                             ; 1:68AA  [26]
    .addr z_state16_nop                             ; 1:68AC  [27]
    .addr z_state16_nop                             ; 1:68AE  [28]
    .addr z_state16_nop                             ; 1:68B0  [29]
    .addr z_state16_nop                             ; 1:68B2  [30]
    .addr z_state16_nop                             ; 1:68B4  [31]
    .addr z_state16_nop                             ; 1:68B6  [32]
    .addr z_state16_nop                             ; 1:68B8  [33]
    .addr z_state16_nop                             ; 1:68BA  [34]
    .addr z_state16_nop                             ; 1:68BC  [35]
    .addr z_state16_nop                             ; 1:68BE  [36]
    .addr z_state16_nop                             ; 1:68C0  [37]
    .addr z_state16_nop                             ; 1:68C2  [38]
    .addr z_state16_nop                             ; 1:68C4  [39]
    .addr z_state16_nop                             ; 1:68C6  [40]
    .addr z_state16_nop                             ; 1:68C8  [41]
    .addr z_state16_nop                             ; 1:68CA  [42]
    .addr z_state16_nop                             ; 1:68CC  [43]
    .addr z_state16_nop                             ; 1:68CE  [44]
    .addr z_state16_nop                             ; 1:68D0  [45]
    .addr z_state16_nop                             ; 1:68D2  [46]
    .addr z_state16_nop                             ; 1:68D4  [47]
    .addr z_objA_upd_31                             ; 1:68D6  [48] 뱅크 6이 A000h에 있을 때 실행 (엔딩)
    .addr z_objA_upd_32                             ; 1:68D8  [49] 뱅크 6이 A000h에 있을 때 실행 (엔딩)
    .addr z_objA_upd_33                             ; 1:68DA  [50] 뱅크 6이 A000h에 있을 때 실행 (엔딩)
    .addr z_state16_nop                             ; 1:68DC  [51]
    .addr z_state16_nop                             ; 1:68DE  [52]
    .addr z_state16_nop                             ; 1:68E0  [53]
    .addr z_state16_nop                             ; 1:68E2  [54]
    .addr z_state16_nop                             ; 1:68E4  [55]
    .addr z_state16_nop                             ; 1:68E6  [56]
    .addr z_state16_nop                             ; 1:68E8  [57]

; 분기표: object_a_alloc_with_param 안의 1:6E7E에서 쓴다.
t_1_6E7E:
    .addr z_state16_nop                             ; 1:6E81  타입 01h
    .addr z_state16_nop                             ; 1:6E83  타입 02h
    .addr z_state16_nop                             ; 1:6E85  타입 03h
    .addr z_state16_nop                             ; 1:6E87  타입 04h
    .addr z_state16_nop                             ; 1:6E89  타입 05h
    .addr z_state16_nop                             ; 1:6E8B  타입 06h
    .addr z_state16_nop                             ; 1:6E8D  타입 07h
    .addr z_state16_nop                             ; 1:6E8F  타입 08h (바로 ret하는 루틴)
    .addr z_state16_nop                             ; 1:6E91  [8]
    .addr z_state16_nop                             ; 1:6E93  [9]
    .addr z_state16_nop                             ; 1:6E95  [10]
    .addr z_state16_nop                             ; 1:6E97  [11]
    .addr z_state16_nop                             ; 1:6E99  [12]
    .addr z_state16_nop                             ; 1:6E9B  [13]
    .addr z_state16_nop                             ; 1:6E9D  [14]
    .addr z_state16_nop                             ; 1:6E9F  [15]
    .addr z_state16_nop                             ; 1:6EA1  [16]
    .addr z_state16_nop                             ; 1:6EA3  [17]
    .addr z_state16_nop                             ; 1:6EA5  [18]
    .addr z_state16_nop                             ; 1:6EA7  [19]
    .addr z_state16_nop                             ; 1:6EA9  [20]
    .addr z_state16_nop                             ; 1:6EAB  [21]
    .addr z_state16_nop                             ; 1:6EAD  [22]
    .addr z_state16_nop                             ; 1:6EAF  [23]
    .addr z_state16_nop                             ; 1:6EB1  [24]
    .addr z_state16_nop                             ; 1:6EB3  [25]
    .addr z_state16_nop                             ; 1:6EB5  [26]
    .addr z_state16_nop                             ; 1:6EB7  [27]
    .addr z_state16_nop                             ; 1:6EB9  [28]
    .addr z_state16_nop                             ; 1:6EBB  [29]
    .addr z_state16_nop                             ; 1:6EBD  [30]
    .addr z_state16_nop                             ; 1:6EBF  [31]
    .addr z_state16_nop                             ; 1:6EC1  [32]
    .addr z_state16_nop                             ; 1:6EC3  [33]
    .addr z_state16_nop                             ; 1:6EC5  [34]
    .addr z_state16_nop                             ; 1:6EC7  [35]
    .addr z_state16_nop                             ; 1:6EC9  [36]
    .addr z_state16_nop                             ; 1:6ECB  [37]
    .addr z_state16_nop                             ; 1:6ECD  [38]
    .addr z_state16_nop                             ; 1:6ECF  [39]
    .addr z_state16_nop                             ; 1:6ED1  [40]
    .addr z_state16_nop                             ; 1:6ED3  [41]
    .addr z_state16_nop                             ; 1:6ED5  [42]
    .addr z_state16_nop                             ; 1:6ED7  [43]
    .addr z_state16_nop                             ; 1:6ED9  [44]
    .addr z_state16_nop                             ; 1:6EDB  [45]
    .addr z_state16_nop                             ; 1:6EDD  [46]
    .addr z_state16_nop                             ; 1:6EDF  [47]
    .addr z_objA_init_31                            ; 1:6EE1  [48] 뱅크 6이 A000h에 있을 때 실행 (엔딩)
    .addr z_objA_init_32                            ; 1:6EE3  [49] 뱅크 6이 A000h에 있을 때 실행 (엔딩)
    .addr z_objA_init_33                            ; 1:6EE5  [50] 뱅크 6이 A000h에 있을 때 실행 (엔딩)
    .addr z_state16_nop                             ; 1:6EE7  [51]
    .addr z_state16_nop                             ; 1:6EE9  [52]
    .addr z_state16_nop                             ; 1:6EEB  [53]
    .addr z_state16_nop                             ; 1:6EED  [54]
    .addr z_state16_nop                             ; 1:6EEF  [55]
    .addr z_state16_nop                             ; 1:6EF1  [56]

; 분기표: object_a_alloc_with_param 안의 1:6E7E에서 쓴다.
t_1_6E7E_x:
    .addr z_state16_nop_x                           ; 1:6E81  타입 01h
    .addr z_state16_nop_x                           ; 1:6E83  타입 02h
    .addr z_state16_nop_x                           ; 1:6E85  타입 03h
    .addr z_state16_nop_x                           ; 1:6E87  타입 04h
    .addr z_state16_nop_x                           ; 1:6E89  타입 05h
    .addr z_state16_nop_x                           ; 1:6E8B  타입 06h
    .addr z_state16_nop_x                           ; 1:6E8D  타입 07h
    .addr z_state16_nop_x                           ; 1:6E8F  타입 08h (바로 ret하는 루틴)
    .addr z_state16_nop_x                           ; 1:6E91  [8]
    .addr z_state16_nop_x                           ; 1:6E93  [9]
    .addr z_state16_nop_x                           ; 1:6E95  [10]
    .addr z_state16_nop_x                           ; 1:6E97  [11]
    .addr z_state16_nop_x                           ; 1:6E99  [12]
    .addr z_state16_nop_x                           ; 1:6E9B  [13]
    .addr z_state16_nop_x                           ; 1:6E9D  [14]
    .addr z_state16_nop_x                           ; 1:6E9F  [15]
    .addr z_state16_nop_x                           ; 1:6EA1  [16]
    .addr z_state16_nop_x                           ; 1:6EA3  [17]
    .addr z_state16_nop_x                           ; 1:6EA5  [18]
    .addr z_state16_nop_x                           ; 1:6EA7  [19]
    .addr z_state16_nop_x                           ; 1:6EA9  [20]
    .addr z_state16_nop_x                           ; 1:6EAB  [21]
    .addr z_state16_nop_x                           ; 1:6EAD  [22]
    .addr z_state16_nop_x                           ; 1:6EAF  [23]
    .addr z_state16_nop_x                           ; 1:6EB1  [24]
    .addr z_state16_nop_x                           ; 1:6EB3  [25]
    .addr z_state16_nop_x                           ; 1:6EB5  [26]
    .addr z_state16_nop_x                           ; 1:6EB7  [27]
    .addr z_state16_nop_x                           ; 1:6EB9  [28]
    .addr z_state16_nop_x                           ; 1:6EBB  [29]
    .addr z_state16_nop_x                           ; 1:6EBD  [30]
    .addr z_state16_nop_x                           ; 1:6EBF  [31]
    .addr z_state16_nop_x                           ; 1:6EC1  [32]
    .addr z_state16_nop_x                           ; 1:6EC3  [33]
    .addr z_state16_nop_x                           ; 1:6EC5  [34]
    .addr z_state16_nop_x                           ; 1:6EC7  [35]
    .addr z_state16_nop_x                           ; 1:6EC9  [36]
    .addr z_state16_nop_x                           ; 1:6ECB  [37]
    .addr z_state16_nop_x                           ; 1:6ECD  [38]
    .addr z_state16_nop_x                           ; 1:6ECF  [39]
    .addr z_state16_nop_x                           ; 1:6ED1  [40]
    .addr z_state16_nop_x                           ; 1:6ED3  [41]
    .addr z_state16_nop_x                           ; 1:6ED5  [42]
    .addr z_state16_nop_x                           ; 1:6ED7  [43]
    .addr z_state16_nop_x                           ; 1:6ED9  [44]
    .addr z_state16_nop_x                           ; 1:6EDB  [45]
    .addr z_state16_nop_x                           ; 1:6EDD  [46]
    .addr z_state16_nop_x                           ; 1:6EDF  [47]
    .addr z_objA_init_31_x                          ; 1:6EE1  [48] 뱅크 6이 A000h에 있을 때 실행 (엔딩)
    .addr z_objA_init_32_x                          ; 1:6EE3  [49] 뱅크 6이 A000h에 있을 때 실행 (엔딩)
    .addr z_objA_init_33_x                          ; 1:6EE5  [50] 뱅크 6이 A000h에 있을 때 실행 (엔딩)
    .addr z_state16_nop_x                           ; 1:6EE7  [51]
    .addr z_state16_nop_x                           ; 1:6EE9  [52]
    .addr z_state16_nop_x                           ; 1:6EEB  [53]
    .addr z_state16_nop_x                           ; 1:6EED  [54]
    .addr z_state16_nop_x                           ; 1:6EEF  [55]
    .addr z_state16_nop_x                           ; 1:6EF1  [56]

; 분기표: enemyB_update 안의 1:7565에서 쓴다.
t_1_7565:
    .addr z_state16_nop                             ; 1:7568  종류 1: 가림 영역
    .addr z_state16_nop                             ; 1:756A  종류 2: 영목으로 여는 문
    .addr z_state16_nop                             ; 1:756C  종류 3: 보스가 준 영목으로 여는 문
    .addr z_state16_nop                             ; 1:756E  종류 4: 보스 구역 입구
    .addr z_state16_nop                             ; 1:7570  종류 5: 보스 구역 출구
    .addr z_state16_nop                             ; 1:7572  종류 6: 순간이동 블록
    .addr z_obj_b_upd_none                          ; 1:7574  종류 7: 없음
    .addr z_state16_nop                             ; 1:7576  종류 8: 뿔 달린 큰 가면
    .addr z_objB_upd_09                             ; 1:7578  [8] 종류 9 = 엔딩의 불사조. 뱅크 6이 A000h에 있을 때 실행
    .addr z_state16_nop                             ; 1:757A  [9]
    .addr z_state16_nop                             ; 1:757C  [10]
    .addr z_state16_nop                             ; 1:757E  [11]
    .addr z_state16_nop                             ; 1:7580  [12]
    .addr z_state16_nop                             ; 1:7582  [13]
    .addr z_state16_nop                             ; 1:7584  [14]
    .addr z_state16_nop                             ; 1:7586  [15]
    .addr z_obj_b_upd_none                          ; 1:7588  [16]
    .addr z_obj_b_upd_none                          ; 1:758A  [17]
    .addr z_obj_b_upd_none                          ; 1:758C  [18]
    .addr z_obj_b_upd_none                          ; 1:758E  [19]
    .addr z_obj_b_upd_none                          ; 1:7590  [20]
    .addr z_obj_b_upd_none                          ; 1:7592  [21]
    .addr z_obj_b_upd_none                          ; 1:7594  [22]
    .addr z_obj_b_upd_none                          ; 1:7596  [23]
    .addr z_obj_b_upd_none                          ; 1:7598  [24]
    .addr z_obj_b_upd_none                          ; 1:759A  [25]
    .addr z_obj_b_upd_none                          ; 1:759C  [26]
    .addr z_obj_b_upd_none                          ; 1:759E  [27]
    .addr z_obj_b_upd_none                          ; 1:75A0  [28]
    .addr z_obj_b_upd_none                          ; 1:75A2  [29]
    .addr z_obj_b_upd_none                          ; 1:75A4  [30]

; 분기표: obj_b_part_draw_dispatch 안의 1:7646에서 쓴다.
t_1_7646_x:
    .addr z_obj_b_part_draw_none_x                  ; 1:7649  1: 하는 일 없음
    .addr z_obj_b_part_save_bg_x                    ; 1:764B  2: 배경을 저장
    .addr z_obj_b_part_copy_page1_x                 ; 1:764D  3: 페이지 1에서 그대로 복사
    .addr z_obj_b_part_copy_page1_transparent_x     ; 1:764F  4: 페이지 1에서 투명색을 빼고 복사
    .addr z_obj_b_part_draw_scan_only_x             ; 1:7651  5: 화면을 바꾸지 않음
    .addr z_obj_b_part_draw_scan_only_x             ; 1:7653  6: 5와 같음
    .addr z_obj_b_part_restore_bg_x                 ; 1:7655  7: 저장한 배경을 복원
    .addr z_obj_b_part_copy_page1_x                 ; 1:7657  8: 3과 같음
    .addr z_obj_b_part_draw_none_kind9_x            ; 1:7659  [8]
    .addr z_obj_b_part_draw_none_kind10_x           ; 1:765B  [9]
    .addr z_obj_b_part_fill_rect_x                  ; 1:765D  [10]
    .addr z_obj_b_part_fill_ring_x                  ; 1:765F  [11]

; 분기표: obj_b_part_draw_dispatch 안의 1:7646에서 쓴다.
t_1_7646:
    .addr z_obj_b_part_draw_none                    ; 1:7649  1: 하는 일 없음
    .addr z_obj_b_part_save_bg                      ; 1:764B  2: 배경을 저장
    .addr z_obj_b_part_copy_page1                   ; 1:764D  3: 페이지 1에서 그대로 복사
    .addr z_obj_b_part_copy_page1_transparent       ; 1:764F  4: 페이지 1에서 투명색을 빼고 복사
    .addr z_obj_b_part_draw_scan_only               ; 1:7651  5: 화면을 바꾸지 않음
    .addr z_obj_b_part_draw_scan_only               ; 1:7653  6: 5와 같음
    .addr z_obj_b_part_restore_bg                   ; 1:7655  7: 저장한 배경을 복원
    .addr z_obj_b_part_copy_page1                   ; 1:7657  8: 3과 같음
    .addr z_obj_b_part_draw_none_kind9              ; 1:7659  [8]
    .addr z_obj_b_part_draw_none_kind10             ; 1:765B  [9]
    .addr z_obj_b_part_fill_rect                    ; 1:765D  [10]
    .addr z_obj_b_part_fill_ring                    ; 1:765F  [11]

; 분기표: ending_update 안의 6:AD07에서 쓴다.
t_6_AD07:
    .addr z_ending_st0_setup_scene1                 ; 6:AD0A  [0] 비행 장면 화면 만들기
    .addr z_ending_st1_init_flight_objects          ; 6:AD0C  [1] 30틱 대기 뒤 객체 생성
    .addr z_ending_st2_fade_in                      ; 6:AD0E  [2] 화면이 밝아짐
    .addr z_ending_st3_flight                       ; 6:AD10  [3] 비행
    .addr z_ending_st4_setup_scene2                 ; 6:AD12  [4] 어두워진 뒤 둘째 화면 만들기
    .addr z_ending_st_wait_countdown                ; 6:AD14  [5] 15틱 대기
    .addr z_ending_st6_fade_in_text1                ; 6:AD16  [6] 밝아진 뒤 글 1쪽
    .addr z_ending_st7_page_text                    ; 6:AD18  [7] 글 2쪽과 3쪽으로 넘기기
    .addr z_ending_st8_wait_hidden_key              ; 6:AD1A  [8]
    .addr z_ending_st9_setup_scene3                 ; 6:AD1C  [9]
    .addr z_ending_st_wait_countdown                ; 6:AD1E  [10]
    .addr z_ending_st11_fade_in_draw_block          ; 6:AD20  [11]
    .addr z_ending_st12_wait_queue_song67           ; 6:AD22  [12]
    .addr z_ending_st13_scroll_credits              ; 6:AD24  [13]
    .addr z_ending_st14_wait_after_credits          ; 6:AD26  [14]
    .addr z_ending_st15_queue_song74                ; 6:AD28  [15]
    .addr z_ending_st_wait_countdown                ; 6:AD2A  [16]
    .addr z_return_to_boot_seq                      ; 6:AD2C  [17]

; 분기표: b06_L_AFDC 안의 6:AFDC에서 쓴다.
t_6_AFDC:
    .addr z_ending_flight_start_accel_obj1          ; 6:AFDF  [0] 주인공 쪽 가속 시작
    .addr z_ending_flight_start_accel_obj2          ; 6:AFE1  [1] 배경 쪽 가속 시작
    .addr z_ending_flight_spawn_objB09              ; 6:AFE3  [2] 불사조 생성
    .addr z_ending_flight_inc_objB09_state          ; 6:AFE5  [3] 불사조: 점멸에서 표시로
    .addr z_ending_flight_inc_objB09_state          ; 6:AFE7  [4] 불사조: 표시에서 퇴장으로
    .addr z_ending_next_step                        ; 6:AFE9  [5] 엔딩 단계 4로

; 분기표: b06_L_B881 안의 6:B899에서 쓴다.
t_6_B899:
    .addr z_P_KW0                                   ; 6:B89C
    .addr z_P_KW1                                   ; 6:B89E  다음 글자
    .addr z_P_KW2                                   ; 6:B8A0  [0] KINOOOIHITODANE: 영목 전부
    .addr z_P_KW3                                   ; 6:B8A2  [1] HANEYOKAGAYAKE: 구입용 자원이 모두 큰 것
    .addr z_P_KW4                                   ; 6:B8A4  [2] ULTRABOX: 장비 유지 9
    .addr z_P_KW5                                   ; 6:B8A6  [3] TURBO: 이동 속도 3단계
    .addr z_P_KW6                                   ; 6:B8A8  [4] METALSLAVE: 구입용 자원 200
    .addr z_P_KW7                                   ; 6:B8AA  [5] HOIHOIHOINOHOI: 스테이지 이동권 9
    .addr z_P_KW8                                   ; 6:B8AC  [6] FULLITEMDAYOON: 아이템 01h~0Fh 칸을 1로
    .addr z_P_KW9                                   ; 6:B8AE  [7] GAOOOOOOOOOOH: 잔기 +10
    .addr z_P_KW10                                  ; 6:B8B0  [8]
    .addr z_P_KW11                                  ; 6:B8B2  [9]
    .addr z_P_KW12                                  ; 6:B8B4  [10]
    .addr z_P_KW13                                  ; 6:B8B6  [11]
    .addr z_P_KW14                                  ; 6:B8B8  [12]
    .addr z_P_KW15                                  ; 6:B8BA  [13]
    .addr z_P_KW16                                  ; 6:B8BC  [14]

.segment "SCRDATA"

; ---- tilemap_ending_phoenix   원본 6:A7CB-A88Ah  (원본 파일 C7CBh, 192바이트)
; 엔딩 비행 장면의 불사조 그림. 타일 번호 24열 x 8행이며, 64x64 그림 3장이 가로로 붙어 있다.
; ending_st0_setup_scene1이 VRAM 페이지 1의 (0, 90h)에 조립해 두고, 객체 B 종류 9가 64픽셀씩 잘라 쓴다.
; 0은 타일 0번이다. 타일은 load_ending_tiles_picture1이 올린다.
d_tilemap_ending_phoenix:
    .byte $54,$55,$3A,$5A,$5B,$39,$5F,$60,$00,$00,$00,$68,$69,$00,$00,$00 ; 6:A7CB  1번째 줄
    .byte $00,$00,$00,$7C,$7D,$00,$00,$00
    .byte $17,$56,$58,$5C,$5D,$5E,$61,$1E,$00,$00,$00,$6A,$6B,$00,$00,$00 ; 6:A7E3  2번째 줄
    .byte $00,$00,$00,$7E,$4F,$00,$00,$00
    .byte $18,$46,$57,$59,$62,$63,$21,$1D,$35,$42,$6C,$6D,$6E,$6F,$43,$36 ; 6:A7FB  3번째 줄
    .byte $00,$00,$3C,$7F,$80,$38,$00,$00
    .byte $00,$19,$1A,$64,$65,$20,$1C,$00,$70,$71,$72,$73,$74,$75,$76,$77 ; 6:A813  4번째 줄
    .byte $00,$00,$81,$82,$83,$84,$00,$00
    .byte $00,$00,$1F,$66,$47,$1B,$00,$00,$2D,$78,$48,$49,$4A,$4B,$2E,$2F ; 6:A82B  5번째 줄
    .byte $00,$00,$85,$86,$87,$88,$00,$00
    .byte $00,$00,$3E,$67,$40,$34,$00,$00,$00,$33,$4C,$79,$29,$2B,$00,$00 ; 6:A843  6번째 줄
    .byte $00,$3D,$89,$50,$52,$8A,$37,$00
    .byte $00,$00,$8D,$27,$26,$25,$3F,$00,$00,$00,$7A,$4D,$2A,$00,$00,$00 ; 6:A85B  7번째 줄
    .byte $00,$44,$30,$53,$8B,$8C,$3B,$00
    .byte $00,$00,$00,$28,$24,$23,$22,$00,$00,$00,$7B,$45,$2C,$00,$00,$00 ; 6:A873  8번째 줄
    .byte $00,$00,$32,$31,$51,$00,$00,$00

; ---- tilemap_ending_A88B   원본 6:A88B-A96Ah  (원본 파일 C88Bh, 224바이트)
; 둘째 엔딩 장면의 그림. 타일 번호 16열 x 14행. 타일은 load_ending_tiles_picture2가 올린다.
; ending_put_tile_block_16x14가 화면 (40h, 10h) 자리의 링 버퍼에 놓는다.
d_tilemap_ending_A88B:
    .byte $00,$40,$41,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$66,$6A,$6B ; 6:A88B  1번째 줄
    .byte $42,$43,$44,$45,$00,$00,$00,$00,$00,$00,$00,$66,$67,$68,$6C,$6D ; 6:A89B  2번째 줄
    .byte $47,$22,$20,$46,$00,$00,$00,$60,$61,$62,$64,$65,$1F,$25,$28,$6E ; 6:A8AB  3번째 줄
    .byte $48,$23,$21,$0F,$4C,$4D,$0E,$29,$07,$63,$18,$1A,$1B,$26,$6F,$50 ; 6:A8BB  4번째 줄
    .byte $49,$4A,$24,$4B,$4E,$0D,$09,$08,$06,$15,$16,$19,$1C,$27,$51,$00 ; 6:A8CB  5번째 줄
    .byte $00,$30,$31,$4F,$32,$0C,$0A,$05,$11,$13,$17,$1D,$1E,$52,$00,$00 ; 6:A8DB  6번째 줄
    .byte $00,$00,$80,$8F,$33,$34,$01,$01,$12,$14,$53,$54,$55,$56,$00,$57 ; 6:A8EB  7번째 줄
    .byte $00,$00,$81,$35,$36,$37,$0B,$2A,$10,$04,$90,$91,$5B,$5A,$59,$58 ; 6:A8FB  8번째 줄
    .byte $00,$00,$9B,$A1,$A3,$A2,$38,$02,$03,$3B,$3C,$92,$7A,$00,$00,$00 ; 6:A90B  9번째 줄
    .byte $70,$71,$72,$9C,$8E,$82,$98,$39,$3A,$3D,$3E,$94,$00,$79,$00,$00 ; 6:A91B  10번째 줄
    .byte $00,$00,$00,$77,$2B,$9D,$9E,$9A,$5C,$3F,$95,$93,$00,$7E,$00,$00 ; 6:A92B  11번째 줄
    .byte $73,$74,$75,$76,$85,$86,$7B,$9F,$5D,$96,$A0,$A5,$69,$7D,$00,$00 ; 6:A93B  12번째 줄
    .byte $00,$00,$83,$84,$87,$00,$89,$8A,$8B,$8C,$97,$7C,$7F,$99,$5E,$5F ; 6:A94B  13번째 줄
    .byte $00,$00,$88,$00,$00,$00,$00,$00,$00,$8D,$78,$A4,$2C,$2D,$2E,$2F ; 6:A95B  14번째 줄

; ---- tilemap_ending_A96B   원본 6:A96B-A9CAh  (원본 파일 C96Bh, 96바이트)
; 비행 장면 아래쪽에 깔리는 띠 그림. 타일 번호 32열 x 3행(화면 전체 폭).
; ending_put_tile_strip_32x3이 화면 y=BCh 자리의 링 버퍼에 놓는다.
d_tilemap_ending_A96B:
    .byte $07,$05,$10,$06,$0D,$04,$0E,$0F,$0D,$04,$0E,$0F,$07,$05,$10,$06 ; 6:A96B  1번째 줄
    .byte $07,$05,$10,$06,$0D,$04,$0E,$0F,$0D,$04,$0E,$0F,$07,$05,$10,$06
    .byte $13,$14,$15,$16,$11,$12,$08,$0B,$11,$12,$08,$09,$13,$14,$15,$16 ; 6:A98B  2번째 줄
    .byte $11,$12,$15,$16,$11,$12,$08,$0B,$11,$12,$08,$09,$13,$14,$15,$16
    .byte $00,$00,$00,$02,$0C,$0A,$03,$01,$02,$0A,$03,$01,$01,$00,$01,$02 ; 6:A9AB  3번째 줄
    .byte $03,$01,$03,$02,$0C,$0A,$03,$01,$02,$0A,$03,$01,$01,$00,$00,$00

; ---- tbl_text_ptr_b06_A9CB   원본 6:A9CB-A9D0h  (원본 파일 C9CBh, 6바이트)
; 엔딩 글 3쪽의 주소 표. 색인은 g_ending_page(0~2).
; ending_st7_page_text가 1쪽과 2쪽을 읽는다. 첫 항목(0쪽)은 ending_st6_fade_in_text1이 직접 그린다.
d_tbl_text_ptr_b06_A9CB:
    .word d_text_b06_A9D1                           ; 6:A9CB  [0] 단계 6이 표를 거치지 않고 그린다
    .word d_text_b06_AA26                           ; 6:A9CD  [1]
    .word d_text_b06_AA7A                           ; 6:A9CF  [2]

; ---- text_b06_A9D1   원본 6:A9D1-AA25h  (원본 파일 C9D1h, 85바이트)
; 엔딩 글 1쪽. 형식: x, y, 글자들. FEh x y = 새 위치, FDh dx dy = 상대 이동, FFh = 끝.
; 글자 코드: 60h부터 가나, 30h~5Ah는 숫자와 영문, A9h는 빈칸. 탁점은 따로 한 칸을 쓴다.
; 원문: がおうよ、ついにあなたは/ただしいこころをもった にんげんに/うまれかわることが できました。
;   /あなたじしんとの たたかいに かったのです。
; 뜻: 가오우여, 마침내 당신은 올바른 마음을 지닌 인간으로 다시 태어날 수 있었습니다.
;   당신 자신과의 싸움에 이긴 것입니다.
; 한글판: 아왕이여, 마침내 당신은 올바른 마음을 지닌 인간으로 다시 태어날 수 있게 되었습니다. 당신 자신과의 싸움에서 이긴 것입니다.
d_text_b06_A9D1:
.ifdef KOREAN                       ; 한글판
    .byte $48,$90,$60,$61,$62,$63,$64,$5B,$65,$66,$67,$5B,$68,$69,$6A,$FE ; 6:A9D1  [이식] 한글판의 글
    .byte $40,$A0,$6B,$6C,$6D,$5B,$65,$6E,$6F,$5B,$70,$71,$5B,$72,$73,$74
    .byte $75,$FE,$38,$B0,$76,$77,$5B,$78,$79,$7A,$5B,$7B,$5B,$7C,$7D,$5B
    .byte $7E,$7F,$80,$81,$76,$82,$FE,$28,$C0,$68,$69,$5B,$83,$69,$84,$85
    .byte $5B,$86,$87,$88,$89,$5B,$62,$8A,$5B,$8B,$8C,$81,$76,$82,$FF
.else                               ; 일본어판
    .byte $48,$90                                   ; 6:A9D1  x=48h, y=90h
    .byte $65,$92,$64,$62,$85,$94,$71,$61,$75,$60,$74,$6F,$79 ; 6:A9D3  「がおうよ、ついにあなたは」
    .byte $FE,$30,$A0                               ; 6:A9E0  새 위치 (30h, A0h)
    .byte $6F,$6F,$92,$6B,$61,$69,$69,$8A,$8C,$82,$91,$6F,$A9,$75,$8D,$68 ; 6:A9E3  「ただしいこころをもった にんげんに」
    .byte $92,$8D,$75                               ; 6:A9F3
    .byte $FE,$38,$B0                               ; 6:A9F6  새 위치 (38h, B0h)
    .byte $62,$7E,$89,$65,$8B,$88,$69,$73,$65,$92,$72,$92,$66,$7E,$6B,$6F ; 6:A9F9  「うまれかわることが できました。」
    .byte $95                                       ; 6:AA09
    .byte $FE,$20,$C0                               ; 6:AA0A
    .byte $60,$74,$6F,$6B,$92,$6B,$8D,$73,$78,$A9,$6F,$6F,$65,$61,$75,$A9 ; 6:AA0D
    .byte $65,$91,$6F,$78,$72,$92,$6C,$95           ; 6:AA1D
    .byte $FF                                       ; 6:AA25
.endif

; ---- text_b06_AA26   원본 6:AA26-AA79h  (원본 파일 CA26h, 84바이트)
; 엔딩 글 2쪽. 형식은 1쪽과 같다.
; 원문: しかし、これで あんしんしては いけません。/あくりょうたちは いつも
;   /にんげんのこころのなかに はいりこもうと/すきを うかがっているのです。
; 뜻: 그러나 이것으로 안심해서는 안 됩니다. 악령들은 언제나 인간의 마음속에 파고들려고
;   틈을 엿보고 있는 것입니다.
; 한글판: 그러나 이것으로 안심해서는 안 됩니다. 악령들은 언제나 인간의 마음속에 들어가려고 틈을 엿보고 있습니다.
d_text_b06_AA26:
.ifdef KOREAN                       ; 한글판
    .byte $28,$90,$8D,$8E,$8F,$5B,$62,$8B,$74,$75,$5B,$90,$91,$92,$89,$93 ; 6:AA26  [이식] 한글판의 글
    .byte $5B,$90,$5B,$94,$81,$76,$82,$FE,$60,$A0,$95,$96,$97,$6A,$5B,$98
    .byte $99,$8F,$FE,$48,$B0,$72,$73,$85,$5B,$65,$6E,$9A,$88,$5B,$97,$79
    .byte $9B,$9C,$9D,$FE,$50,$C0,$9E,$6F,$5B,$9F,$A0,$9D,$5B,$7C,$80,$81
    .byte $76,$82,$FF
.else                               ; 일본어판
    .byte $28,$90                                   ; 6:AA26  x=28h, y=90h
    .byte $6B,$65,$6B,$94,$69,$89,$72,$92,$60,$8D,$6B,$8D,$6B,$72,$79,$A9 ; 6:AA28  「しかし、これで あんしんしては いけません。」
    .byte $61,$68,$7E,$6D,$8D,$95                   ; 6:AA38
    .byte $FE,$50,$A0                               ; 6:AA3E  새 위치 (50h, A0h)
    .byte $60,$67,$87,$90,$62,$6F,$70,$79,$A9,$61,$71,$82 ; 6:AA41  「あくりょうたちは いつも」
    .byte $FE,$30,$B0                               ; 6:AA4D  새 위치 (30h, B0h)
    .byte $75,$8D,$68,$92,$8D,$78,$69,$69,$8A,$78,$74,$65,$75,$A9,$79,$61 ; 6:AA50  「にんげんのこころのなかに はいりこもうと」
    .byte $87,$69,$82,$62,$73                       ; 6:AA60
    .byte $FE,$40,$C0                               ; 6:AA65
    .byte $6C,$66,$8C,$A9,$62,$65,$65,$92,$91,$72,$61,$88,$78,$72,$92,$6C ; 6:AA68
    .byte $95                                       ; 6:AA78
    .byte $FF                                       ; 6:AA79
.endif

; ---- text_b06_AA7A   원본 6:AA7A-AAB0h  (원본 파일 CA7Ah, 55바이트)
; 엔딩 글 3쪽(마지막). 형식은 1쪽과 같다.
; 원문: がおうよ、さあ おゆきなさい。/あたらしい あなたのみちを、/このよに あいの あるかぎり。
; 뜻: 가오우여, 자, 가십시오. 새로운 당신의 길을, 이 세상에 사랑이 있는 한.
; 한글판: 아왕이여, 자, 가세요. 새로운 당신의 길을, 이 세상에 사랑이 있는 한.
d_text_b06_AA7A:
.ifdef KOREAN                       ; 한글판
    .byte $48,$90,$60,$61,$62,$63,$64,$5B,$83,$64,$5B,$9B,$A1,$A2,$82,$FE ; 6:AA7A  [이식] 한글판의 글
    .byte $50,$A0,$A3,$75,$A4,$5B,$68,$69,$85,$5B,$A5,$6F,$64,$FE,$40,$B0
    .byte $62,$5B,$A1,$A6,$88,$5B,$A7,$A8,$62,$5B,$7C,$93,$5B,$A9,$82,$FF
.else                               ; 일본어판
    .byte $40,$90                                   ; 6:AA7A  x=40h, y=90h
    .byte $65,$92,$64,$62,$85,$94,$6A,$60,$A9,$64,$84,$66,$74,$6A,$61,$95 ; 6:AA7C  「がおうよ、さあ おゆきなさい。」
    .byte $FE,$48,$A0                               ; 6:AA8C  새 위치 (48h, A0h)
    .byte $60,$6F,$86,$6B,$61,$A9,$60,$74,$6F,$78,$7F,$70,$8C,$94 ; 6:AA8F  「あたらしい あなたのみちを、」
    .byte $FE,$40,$B0                               ; 6:AA9D  새 위치 (40h, B0h)
    .byte $69,$78,$85,$75,$A9,$60,$61,$78,$A9,$60,$88,$65,$66,$92,$87,$95 ; 6:AAA0  「このよに あいの あるかぎり。」
    .byte $FF                                       ; 6:AAB0  끝
.endif

; ---- text_b06_AAB1   원본 6:AAB1-AAF0h  (원본 파일 CAB1h, 64바이트)
; 숨은 메시지. 엔딩 단계 8에서 HOME 키를 누르면 나온다(ending_hidden_message). 형식은 엔딩 글과 같다.
; 원문: おめでとう。/おつかれさまでした。/あけみからの あいの ことばは、/FULLITEMDAYOON よ。
; 뜻: 축하합니다. 수고하셨습니다. 아케미가 전하는 사랑의 말은 FULLITEMDAYOON이에요.
; FULLITEMDAYOON은 암호 화면에서 쓰는 키워드 가운데 하나(keyword_06)와 같은 문자열이다.
; 한글판: 축하합니다. 수고하셨습니다. 아케미가 보내는 사랑의 말은, FULLITEMDAYOON 이에요
d_text_b06_AAB1:
.ifdef KOREAN                       ; 한글판
    .byte $68,$90,$60,$61,$62,$63,$64,$65,$FE,$60,$A0,$66,$67,$61,$68,$69 ; 6:AAB1  [이식] 한글판의 글
    .byte $63,$64,$65,$FE,$40,$B0,$6A,$6B,$6C,$6D,$5B,$6E,$6F,$70,$5B,$71
    .byte $72,$73,$5B,$74,$75,$76,$FE,$38,$C0,$46,$55,$4C,$4C,$49,$54,$45
    .byte $4D,$44,$41,$59,$4F,$4F,$4E,$5B,$77,$78,$79,$FF
.else                               ; 일본어판
    .byte $68,$90                                   ; 6:AAB1  x=68h, y=90h
    .byte $64,$81,$72,$92,$73,$62,$95               ; 6:AAB3  「おめでとう。」
    .byte $FE,$58,$A0                               ; 6:AABA  새 위치 (58h, A0h)
    .byte $64,$71,$65,$89,$6A,$7E,$72,$92,$6B,$6F,$95 ; 6:AABD  「おつかれさまでした。」
    .byte $FE,$48,$B0                               ; 6:AAC8  새 위치 (48h, B0h)
    .byte $60,$68,$7F,$65,$86,$78,$A9,$60,$61,$78,$A9,$69,$73,$79,$92,$79 ; 6:AACB  「あけみからの あいの ことばは、」
    .byte $94                                       ; 6:AADB
    .byte $FE,$48,$C0                               ; 6:AADC  새 위치 (48h, C0h)
    .byte $46,$55,$4C,$4C,$49,$54,$45,$4D,$44,$41,$59,$4F,$4F,$4E,$A9,$85 ; 6:AADF
.endif

; d_tbl_credit_list1_base = 원본 6:AAEF
d_tbl_credit_list1_base:
    .byte $95                                       ; 6:AAEF
    .byte $FF                                       ; 6:AAF0

; ---- tbl_credit_line_ptr   원본 6:AAF1-AB30h  (원본 파일 CAF1h, 64바이트)
; 제작진 자막의 줄 순서표. 워드 32개이며 두 묶음으로 나뉜다. 읽는 루틴: ending_print_next_credit_line.
; 첫 묶음: tbl_credit_list1_base(AAEFh) + 2n, n = 1~25. AB23h의 FFFFh에서 끝난다.
; 둘째 묶음: tbl_credit_list2_ptr(AB23h) + 2n, n = 1~5. AB2Fh의 FFFFh에서 끝난다.
; 번호가 1부터라 두 기준 주소의 워드 자체는 읽지 않는다. AB23h는 첫 묶음의 끝표이자 둘째 묶음의 기준이다.
d_tbl_credit_line_ptr:
    .word d_text_b06_AB33                           ; 6:AAF1  [1] STAFF
    .word d_text_b06_AB31                           ; 6:AAF3  [2] 빈 줄
    .word d_text_b06_AB3A                           ; 6:AAF5  [3] PROGRAMMER
    .word d_text_b06_AB57                           ; 6:AAF7  [4]
    .word d_text_b06_AB61                           ; 6:AAF9  [5]
    .word d_text_b06_AB71                           ; 6:AAFB  [6]
    .word d_text_b06_AB31                           ; 6:AAFD  [7] 빈 줄
    .word d_text_b06_AB83                           ; 6:AAFF  [8]
    .word d_text_b06_AB31                           ; 6:AB01  [9]
    .word d_text_b06_AB91                           ; 6:AB03  [10]
    .word d_text_b06_ABAA                           ; 6:AB05  [11]
    .word d_text_b06_ABB7                           ; 6:AB07  [12]
    .word d_text_b06_AB31                           ; 6:AB09  [13]
    .word d_text_b06_ABC7                           ; 6:AB0B  [14]
    .word d_text_b06_AB31                           ; 6:AB0D  [15]
    .word d_text_b06_ABD9                           ; 6:AB0F  [16]
    .word d_text_b06_ABF2                           ; 6:AB11  [17]
    .word d_text_b06_AB31                           ; 6:AB13  [18]
    .word d_text_b06_AB31                           ; 6:AB15  [19]
    .word d_text_b06_ABFF                           ; 6:AB17  [20]
    .word d_text_b06_AB31                           ; 6:AB19  [21]
    .word d_text_b06_AC12                           ; 6:AB1B  [22]
    .word d_text_b06_AC1F                           ; 6:AB1D  [23]
    .word d_text_b06_AB31                           ; 6:AB1F  [24]
    .word d_text_b06_AC2A                           ; 6:AB21  [25]

; d_tbl_credit_list2_ptr = 원본 6:AB23
d_tbl_credit_list2_ptr:
    .word $FFFF                                     ; 6:AB23  [26]
    .word d_text_b06_AC33                           ; 6:AB25  [27]
    .word d_text_b06_AC3E                           ; 6:AB27  [28]
    .word d_text_b06_AC42                           ; 6:AB29  [29]
    .word d_text_b06_AB31                           ; 6:AB2B  [30]
    .word d_text_b06_AC4A                           ; 6:AB2D  [31]
    .word $FFFF                                     ; 6:AB2F  [32]

; ---- text_b06_AB31   원본 6:AB31-AB32h  (원본 파일 CB31h, 2바이트)
; 제작진 자막의 빈 줄. 글자 없이 바로 끝난다.
; 자막 문자열의 형식: x 1바이트, 글자들, FFh. y는 코드가 D8h로 준다. A9h는 빈칸.
d_text_b06_AB31:
    .byte $00                                       ; 6:AB31  x=0
    .byte $FF                                       ; 6:AB32  끝

; ---- text_b06_AB33   원본 6:AB33-AB39h  (원본 파일 CB33h, 7바이트)
; 제작진 자막 「STAFF」. 형식: x, 글자들, FFh.
d_text_b06_AB33:
    .byte $68                                       ; 6:AB33  x=68h
    .byte $53,$54,$41,$46,$46                       ; 6:AB34
    .byte $FF                                       ; 6:AB39  끝

; ---- text_b06_AB3A   원본 6:AB3A-AB56h  (원본 파일 CB3Ah, 29바이트)
; 제작진 자막 「PROGRAMMER  ULTRAMAN ADACHI」. 형식: x, 글자들, FFh.
d_text_b06_AB3A:
    .byte $10                                       ; 6:AB3A  x=10h
    .byte $50,$52,$4F,$47,$52,$41,$4D,$4D,$45,$52,$A9,$A9,$55,$4C,$54,$52 ; 6:AB3B
    .byte $41,$4D,$41,$4E,$A9,$41,$44,$41,$43,$48,$49 ; 6:AB4B
    .byte $FF                                       ; 6:AB56  끝

; ---- text_b06_AB57   원본 6:AB57-AB60h  (원본 파일 CB57h, 10바이트)
; 제작진 자막 「ADDE EDA」. 형식: x, 글자들, FFh.
d_text_b06_AB57:
    .byte $70                                       ; 6:AB57  x=70h
    .byte $41,$44,$44,$45,$A9,$45,$44,$41           ; 6:AB58
    .byte $FF                                       ; 6:AB60  끝

; ---- text_b06_AB61   원본 6:AB61-AB70h  (원본 파일 CB61h, 16바이트)
; 제작진 자막 「YOSHIMOTO OHTA」. 형식: x, 글자들, FFh.
d_text_b06_AB61:
    .byte $70                                       ; 6:AB61  x=70h
    .byte $59,$4F,$53,$48,$49,$4D,$4F,$54,$4F,$A9,$4F,$48,$54,$41 ; 6:AB62
    .byte $FF                                       ; 6:AB70  끝

; ---- text_b06_AB71   원본 6:AB71-AB82h  (원본 파일 CB71h, 18바이트)
; 제작진 자막 「DARENANDA SUZUKI」. 형식: x, 글자들, FFh.
d_text_b06_AB71:
    .byte $70                                       ; 6:AB71  x=70h
    .byte $44,$41,$52,$45,$4E,$41,$4E,$44,$41,$A9,$53,$55,$5A,$55,$4B,$49 ; 6:AB72
    .byte $FF                                       ; 6:AB82  끝

; ---- text_b06_AB83   원본 6:AB83-AB90h  (원본 파일 CB83h, 14바이트)
; 제작진 자막 「27INCH NAGAE」. 형식: x, 글자들, FFh.
d_text_b06_AB83:
    .byte $70                                       ; 6:AB83  x=70h
    .byte $32,$37,$49,$4E,$43,$48,$A9,$4E,$41,$47,$41,$45 ; 6:AB84
    .byte $FF                                       ; 6:AB90  끝

; ---- text_b06_AB91   원본 6:AB91-ABA9h  (원본 파일 CB91h, 25바이트)
; 제작진 자막 「DESIGNER    SHU IWAMOTO」. 형식: x, 글자들, FFh.
d_text_b06_AB91:
    .byte $10                                       ; 6:AB91  x=10h
    .byte $44,$45,$53,$49,$47,$4E,$45,$52,$A9,$A9,$A9,$A9,$53,$48,$55,$A9 ; 6:AB92
    .byte $49,$57,$41,$4D,$4F,$54,$4F               ; 6:ABA2
    .byte $FF                                       ; 6:ABA9  끝

; ---- text_b06_ABAA   원본 6:ABAA-ABB6h  (원본 파일 CBAAh, 13바이트)
; 제작진 자막 「KI MIZUTANI」. 형식: x, 글자들, FFh.
d_text_b06_ABAA:
    .byte $70                                       ; 6:ABAA  x=70h
    .byte $4B,$49,$A9,$4D,$49,$5A,$55,$54,$41,$4E,$49 ; 6:ABAB
    .byte $FF                                       ; 6:ABB6  끝

; ---- text_b06_ABB7   원본 6:ABB7-ABC6h  (원본 파일 CBB7h, 16바이트)
; 제작진 자막 「HAAAA MAKITANI」. 형식: x, 글자들, FFh.
d_text_b06_ABB7:
    .byte $70                                       ; 6:ABB7  x=70h
    .byte $48,$41,$41,$41,$41,$A9,$4D,$41,$4B,$49,$54,$41,$4E,$49 ; 6:ABB8
    .byte $FF                                       ; 6:ABC6  끝

; ---- text_b06_ABC7   원본 6:ABC7-ABD8h  (원본 파일 CBC7h, 18바이트)
; 제작진 자막 「METALSLAVE NAOKI」. 형식: x, 글자들, FFh.
d_text_b06_ABC7:
    .byte $70                                       ; 6:ABC7  x=70h
    .byte $4D,$45,$54,$41,$4C,$53,$4C,$41,$56,$45,$A9,$4E,$41,$4F,$4B,$49 ; 6:ABC8
    .byte $FF                                       ; 6:ABD8  끝

; ---- text_b06_ABD9   원본 6:ABD9-ABF1h  (원본 파일 CBD9h, 25바이트)
; 제작진 자막 「SOUND       MOAI SASAKI」. 형식: x, 글자들, FFh.
d_text_b06_ABD9:
    .byte $10                                       ; 6:ABD9  x=10h
    .byte $53,$4F,$55,$4E,$44,$A9,$A9,$A9,$A9,$A9,$A9,$A9,$4D,$4F,$41,$49 ; 6:ABDA
    .byte $A9,$53,$41,$53,$41,$4B,$49               ; 6:ABEA
    .byte $FF                                       ; 6:ABF1  끝

; ---- text_b06_ABF2   원본 6:ABF2-ABFEh  (원본 파일 CBF2h, 13바이트)
; 제작진 자막 「SG FURUKAWA」. 형식: x, 글자들, FFh.
d_text_b06_ABF2:
    .byte $70                                       ; 6:ABF2  x=70h
    .byte $53,$47,$A9,$46,$55,$52,$55,$4B,$41,$57,$41 ; 6:ABF3
    .byte $FF                                       ; 6:ABFE  끝

; ---- text_b06_ABFF   원본 6:ABFF-AC11h  (원본 파일 CBFFh, 19바이트)
; 제작진 자막 「SPECIAL THANKS TO」. 형식: x, 글자들, FFh.
d_text_b06_ABFF:
    .byte $38                                       ; 6:ABFF  x=38h
    .byte $53,$50,$45,$43,$49,$41,$4C,$A9,$54,$48,$41,$4E,$4B,$53,$A9,$54 ; 6:AC00
    .byte $4F                                       ; 6:AC10
    .byte $FF                                       ; 6:AC11  끝

; ---- text_b06_AC12   원본 6:AC12-AC1Eh  (원본 파일 CC12h, 13바이트)
; 제작진 자막 「AKEMI KAMIO」. 형식: x, 글자들, FFh.
d_text_b06_AC12:
    .byte $50                                       ; 6:AC12  x=50h
    .byte $41,$4B,$45,$4D,$49,$A9,$4B,$41,$4D,$49,$4F ; 6:AC13
    .byte $FF                                       ; 6:AC1E  끝

; ---- text_b06_AC1F   원본 6:AC1F-AC29h  (원본 파일 CC1Fh, 11바이트)
; 제작진 자막 「ROOM 1013」. 형식: x, 글자들, FFh.
d_text_b06_AC1F:
    .byte $58                                       ; 6:AC1F  x=58h
    .byte $52,$4F,$4F,$4D,$A9,$31,$30,$31,$33       ; 6:AC20
    .byte $FF                                       ; 6:AC29  끝

; ---- text_b06_AC2A   원본 6:AC2A-AC32h  (원본 파일 CC2Ah, 9바이트)
; 제작진 자막 「AND YOU」. 형식: x, 글자들, FFh.
d_text_b06_AC2A:
    .byte $60                                       ; 6:AC2A  x=60h
    .byte $41,$4E,$44,$A9,$59,$4F,$55               ; 6:AC2B
    .byte $FF                                       ; 6:AC32  끝

; ---- text_b06_AC33   원본 6:AC33-AC3Dh  (원본 파일 CC33h, 11바이트)
; 제작진 자막 「PRESENTED」. 형식: x, 글자들, FFh.
d_text_b06_AC33:
    .byte $58                                       ; 6:AC33  x=58h
    .byte $50,$52,$45,$53,$45,$4E,$54,$45,$44       ; 6:AC34
    .byte $FF                                       ; 6:AC3D  끝

; ---- text_b06_AC3E   원본 6:AC3E-AC41h  (원본 파일 CC3Eh, 4바이트)
; 제작진 자막 「BY」. 형식: x, 글자들, FFh.
d_text_b06_AC3E:
    .byte $78                                       ; 6:AC3E  x=78h
    .byte $42,$59                                   ; 6:AC3F
    .byte $FF                                       ; 6:AC41  끝

; ---- text_b06_AC42   원본 6:AC42-AC49h  (원본 파일 CC42h, 8바이트)
; 제작진 자막 「KONAMI」. 형식: x, 글자들, FFh.
d_text_b06_AC42:
    .byte $68                                       ; 6:AC42  x=68h
    .byte $4B,$4F,$4E,$41,$4D,$49                   ; 6:AC43
    .byte $FF                                       ; 6:AC49  끝

; ---- text_b06_AC4A   원본 6:AC4A-AC57h  (원본 파일 CC4Ah, 14바이트)
; 제작진 자막 「©KONAMI 1987」. 형식: x, 글자들, FFh.
d_text_b06_AC4A:
    .byte $50                                       ; 6:AC4A  x=50h
    .byte $3A,$4B,$4F,$4E,$41,$4D,$49,$A9,$31,$39,$38,$37 ; 6:AC4B
    .byte $FF                                       ; 6:AC57  끝

; ---- 자료   원본 6:AC58-ACFFh  (원본 파일 CC58h, 168바이트)
; 쓰지 않는 자리. FFh로 채운 168바이트이며 읽는 코드를 찾지 못했다.
    .res 168

; ---- palette_ending_B0A0   원본 6:B0A0-B0BFh  (원본 파일 D0A0h, 32바이트)
; 비행 장면의 목표 팔레트. 16색 x 2바이트 = {빨강 x 16 + 파랑, 초록}, 각 0~7.
; ending_st2_fade_in이 ending_transition에 넘긴다.
d_palette_ending_B0A0:
    .byte $00,$00,$53,$04,$61,$02,$71,$00           ; 6:B0A0  색 0~3: 검정 / R5 G4 B3 / R6 G2 B1 / R7 G0 B1
    .byte $24,$03,$77,$07,$00,$00,$00,$00           ; 6:B0A8  색 4~7: R2 G3 B4 / 흰색 / 검정 / 검정
    .byte $24,$02,$00,$00,$00,$00,$00,$00           ; 6:B0B0  색 8~11: R2 G2 B4 / 검정 / 검정 / 검정
    .byte $12,$01,$51,$01,$74,$05,$00,$00           ; 6:B0B8  색 12~15: R1 G1 B2 / R5 G1 B1 / R7 G5 B4 / 검정

; ---- palette_ending_B0C0   원본 6:B0C0-B0DFh  (원본 파일 D0C0h, 32바이트)
; 글 장면과 마지막 로고 장면의 목표 팔레트. 형식은 위와 같다.
; ending_st6_fade_in_text1과 ending_st11_fade_in_draw_block이 쓴다. 색 12가 글자 색이다.
d_palette_ending_B0C0:
    .byte $00,$00,$00,$00,$00,$00,$00,$00           ; 6:B0C0  색 0~3: 모두 검정
    .byte $00,$00,$00,$00,$57,$05,$00,$00           ; 6:B0C8  색 4~7: 검정 / 검정 / R5 G5 B7 / 검정
    .byte $00,$00,$00,$00,$70,$00,$00,$00           ; 6:B0D0  색 8~11: 검정 / 검정 / R7 G0 B0 / 검정
    .byte $77,$07,$77,$07,$72,$03,$00,$00           ; 6:B0D8  색 12~15: 흰색 / 흰색 / R7 G3 B2 / 검정

; ---- tbl_ending_flight_script   원본 6:B0E0-B0F7h  (원본 파일 D0E0h, 24바이트)
; 비행 장면의 대본. 4바이트 항목 6개 = {명령, 인자(쓰지 않음), 다음 항목까지의 틱(워드)}.
; 처음 60틱을 기다린 뒤(ending_init_objects) 항목 0부터 실행한다.
; 읽는 루틴: script_timer_step_next_entry. 명령은 b06_jtab_AFDF의 색인이다.
d_tbl_ending_flight_script:
    .byte $00,$00,$08,$00                           ; 6:B0E0  주인공 쪽 가속 시작, 8틱 뒤 다음
    .byte $01,$00,$F0,$00                           ; 6:B0E4  배경 쪽 가속 시작, 240틱 뒤 다음
    .byte $02,$00,$5A,$00                           ; 6:B0E8  불사조 생성(점멸), 90틱 뒤 다음
    .byte $03,$00,$5A,$00                           ; 6:B0EC  불사조 표시, 90틱 뒤 다음
    .byte $04,$00,$78,$00                           ; 6:B0F0  불사조 퇴장, 120틱 뒤 다음
    .byte $05,$00,$00,$00                           ; 6:B0F4  엔딩 단계 4로

; ---- tbl_objA32_colors   원본 6:B197-B198h  (원본 파일 D197h, 2바이트)
; 별의 점멸 색 2바이트(스프라이트 2장). anim_colors가 읽는다.
d_tbl_objA32_colors:
    .byte $05,$0F                                   ; 6:B197  색 5와 색 15

; ---- objB09_part_rec_0   원본 6:B33F-B345h  (원본 파일 D33Fh, 7바이트)
; 불사조 부품 0: 그림의 위 절반. {종류, dy, dx, 높이, 폭, 원본 y, 원본 x}.
; 종류 03h = 페이지 1에서 복사. 원본 x는 objB09_animate_4frames가 바꾼다.
d_objB09_part_rec_0:
    .byte $03,$C0,$00,$20,$40,$90,$00               ; 6:B33F  dy=-40h, 높이 20h, 폭 40h, 원본 y=90h

; ---- objB09_part_rec_1   원본 6:B346-B34Ch  (원본 파일 D346h, 7바이트)
; 불사조 부품 1: 그림의 아래 절반. 형식은 부품 0과 같다.
; obj_b_load_next_part가 8바이트를 복사하므로 다음 기록의 첫 바이트까지 +2Fh에 들어간다.
d_objB09_part_rec_1:
    .byte $03,$E0,$00,$20,$40,$B0,$00               ; 6:B346  dy=-20h, 높이 20h, 폭 40h, 원본 y=B0h

; ---- objB09_part_rec_2   원본 6:B34D-B353h  (원본 파일 D34Dh, 7바이트)
; 불사조 부품 2: 그림 자리 전체를 색 FFh로 채워 지운다. {0Bh, dy, dx, 높이, 폭, 미사용, 색}.
d_objB09_part_rec_2:
    .byte $0B,$C0,$00,$40,$40,$00,$FF               ; 6:B34D  dy=-40h, 높이 40h, 폭 40h, 색 FFh

; ---- objB09_part_rec_3   원본 6:B354-B35Ah  (원본 파일 D354h, 7바이트)
; 불사조 부품 3: 그림의 아래 절반을 색 FFh로 채워 지운다. 형식은 부품 2와 같다.
; 8바이트를 복사하므로 마지막 바이트는 바로 뒤 코드 B35Bh의 첫 바이트(CDh)다.
d_objB09_part_rec_3:
    .byte $0B,$E0,$00,$20,$40,$00,$FF               ; 6:B354  dy=-20h, 높이 20h, 폭 40h, 색 FFh

; ---- tbl_objA33_colors   원본 6:B3A7-B3A7h  (원본 파일 D3A7h, 1바이트)
; 둘째 장면 별의 점멸 색(스프라이트 1장).
d_tbl_objA33_colors:
    .byte $0F                                       ; 6:B3A7  색 15

; 객체 A의 타입별 스프라이트 수. 색인 = 타입 번호(0번 항목은 쓰이지 않는다)
d_tbl_object_a_sprite_count:
    .byte $C9   ; 앞 루틴의 ret을 0번 항목으로 겸한다

; ---- 자료   원본 1:6F20-701Dh  (원본 파일 2F20h, 254바이트)
; 객체 A의 타입별 표 네 개. 타입이 1부터라서 각 표의 0번 자리가 앞 표의 마지막 바이트와 겹친다.
; 6F1Fh+t: 스프라이트 수, 6F58h+t: 체력(+12h의 초기값), 둘 다 t = 01h~39h.
; 6F91h+t: +16h의 초기값, t = 01h~1Ah. 6FAAh+2t: 색 목록 주소(워드), t = 01h~39h. 색 목록 표는 뱅크 3도 읽는다.
; 읽는 곳: object_a_alloc_with_param, obj_set_colors. 체력 80h는 맞아 죽지 않게 하는 큰 값으로 보인다(추정).
    .byte $02,$02,$02,$04,$02,$02,$02,$00           ; 1:6F20  스프라이트 수: 타입 01h~08h (08h는 0장)
    .byte $02,$02,$02,$02,$02,$02,$04,$02           ; 1:6F28  타입 09h~10h
    .byte $02,$02,$02,$02,$02,$02,$02,$04           ; 1:6F30  타입 11h~18h
    .byte $04,$04,$08,$08,$08,$00,$0C,$0C           ; 1:6F38  타입 19h~20h (1Eh는 0장, 1Fh와 20h는 12장)
    .byte $02,$02,$02,$04,$02,$01,$01,$01           ; 1:6F40  타입 21h~28h
    .byte $02,$01,$01,$02,$02,$02,$01,$01           ; 1:6F48  타입 29h~30h
    .byte $04,$02,$01,$00,$00,$00,$00,$00           ; 1:6F50  타입 31h~38h

; d_tbl_obj_a_health_base = 원본 1:6F58
d_tbl_obj_a_health_base:
    .byte $00                                       ; 1:6F58  타입 39h의 스프라이트 수이자 체력 표의 0번 자리
    .byte $01,$01,$01,$0A,$08,$01,$02,$80           ; 1:6F59  체력: 타입 01h부터 8개
    .byte $01,$01,$01,$01,$01,$01,$03,$03           ; 1:6F61  체력: 타입 09h부터
    .byte $03,$01,$01,$01,$03,$01,$01,$03           ; 1:6F69  체력: 타입 11h부터
    .byte $07,$07,$20,$1E,$1E,$14,$28,$3C           ; 1:6F71  체력: 타입 19h부터
    .byte $80,$08,$01,$06,$04,$10,$03,$03           ; 1:6F79  체력: 타입 21h부터
    .byte $06,$01,$02,$80,$80,$80,$80,$03           ; 1:6F81  체력: 타입 29h부터
    .byte $80,$80,$80,$80,$80,$80,$80,$80           ; 1:6F89  체력: 타입 31h부터

; d_tbl_obj_a_f16_base = 원본 1:6F91
d_tbl_obj_a_f16_base:
    .byte $80                                       ; 1:6F91  타입 39h의 체력이자 다음 표의 0번 자리
    .byte $00,$02,$00,$00,$00,$02,$01,$00           ; 1:6F92  +16h 초기값: 타입 01h부터
    .byte $01,$02,$02,$01,$02,$00,$01,$01           ; 1:6F9A  +16h 초기값: 타입 09h부터
    .byte $01,$00,$01,$01,$01,$01,$01,$01           ; 1:6FA2  +16h 초기값: 타입 11h부터

; d_tbl_obj_a_colors = 원본 1:6FAA
d_tbl_obj_a_colors:
    .byte $01,$01                                   ; 1:6FAA  +16h 초기값: 타입 19h, 1Ah. 색 목록 표의 0번 자리
    .word d_obj_colors_7028                         ; 1:6FAC  객체 A 01h(날개 달린 작은 괴물)의 색 목록
    .word d_obj_colors_7028                         ; 1:6FAE  객체 A 02h(괴물 얼굴)의 색 목록
    .word d_obj_colors_7028                         ; 1:6FB0  객체 A 03h(뿔 난 머리)의 색 목록
    .word d_obj_colors_701E                         ; 1:6FB2  객체 A 04h(붉은 뿔 악마)의 색 목록
    .word d_obj_colors_701E                         ; 1:6FB4  객체 A 05h(붉은 뿔 머리)의 색 목록
    .word d_obj_colors_7028                         ; 1:6FB6  객체 A 06h(웃는 둥근 머리)의 색 목록
    .word d_obj_colors_7028                         ; 1:6FB8  객체 A 07h(웅크린 괴물)의 색 목록
    .word d_obj_colors_7028                         ; 1:6FBA  객체 A 08h의 색 목록
    .word d_obj_colors_7028                         ; 1:6FBC  객체 A 09h(작은 도깨비)의 색 목록
    .word d_obj_colors_7022                         ; 1:6FBE  객체 A 0Ah(눈알 머리)의 색 목록
    .word d_obj_colors_7022                         ; 1:6FC0  객체 A 0Bh(눈알 몸통)의 색 목록
    .word d_obj_colors_7028                         ; 1:6FC2  객체 A 0Ch(이빨 난 네모 얼굴)의 색 목록
    .word d_obj_colors_7028                         ; 1:6FC4  객체 A 0Dh(납작한 것)의 색 목록
    .word d_obj_colors_7028                         ; 1:6FC6  객체 A 0Eh(방울 모양 괴물)의 색 목록
    .word d_obj_colors_7028                         ; 1:6FC8  객체 A 0Fh(큰 도약 괴물)의 색 목록
    .word d_obj_colors_7028                         ; 1:6FCA  객체 A 10h(땅속 머리)의 색 목록
    .word d_obj_colors_7028                         ; 1:6FCC  객체 A 11h(미로 배회형)의 색 목록
    .word d_obj_colors_7022                         ; 1:6FCE  객체 A 12h(날벌레)의 색 목록
    .word d_obj_colors_7028                         ; 1:6FD0  객체 A 13h(해골)의 색 목록
    .word d_obj_colors_7028                         ; 1:6FD2  객체 A 14h(세 갈래 회전체)의 색 목록
    .word d_obj_colors_7024                         ; 1:6FD4  객체 A 15h(회색 바위)의 색 목록
    .word d_obj_colors_7028                         ; 1:6FD6  객체 A 16h의 색 목록
    .word d_obj_colors_7026                         ; 1:6FD8  객체 A 17h(천을 쓴 형상)의 색 목록
    .word d_obj_colors_701E                         ; 1:6FDA  객체 A 18h(붉은 병사)의 색 목록
    .word d_obj_colors_7028                         ; 1:6FDC  객체 A 19h(해골 병사)의 색 목록
    .word d_obj_colors_7028                         ; 1:6FDE  객체 A 1Ah(마른 인간형)의 색 목록
    .word d_obj_colors_7028                         ; 1:6FE0  객체 A 1Bh(스테이지 1 보스)의 색 목록
    .word d_obj_colors_7034                         ; 1:6FE2  객체 A 1Ch(스테이지 3 보스)의 색 목록
    .word d_obj_colors_7028                         ; 1:6FE4  객체 A 1Dh(스테이지 2 보스)의 색 목록
    .word d_obj_colors_7046                         ; 1:6FE6  객체 A 1Eh(스테이지 4 보스)의 색 목록
    .word d_obj_colors_7028                         ; 1:6FE8  객체 A 1Fh(스테이지 5 보스)의 색 목록
    .word d_obj_colors_7028                         ; 1:6FEA  객체 A 20h(스테이지 6 보스)의 색 목록
    .word d_obj_colors_703D                         ; 1:6FEC  객체 A 21h(불꽃)의 색 목록
    .word d_obj_colors_7022                         ; 1:6FEE  객체 A 22h(단검)의 색 목록
    .word d_obj_colors_7028                         ; 1:6FF0  객체 A 23h(폭탄)의 색 목록
    .word d_obj_colors_703F                         ; 1:6FF2  객체 A 24h(불기둥)의 색 목록
    .word d_obj_colors_7022                         ; 1:6FF4  객체 A 25h(푸른 가시)의 색 목록
    .word d_obj_colors_7024                         ; 1:6FF6  객체 A 26h(회색 갈고리)의 색 목록
    .word d_obj_colors_7026                         ; 1:6FF8  객체 A 27h(푸른 수리검)의 색 목록
    .word d_obj_colors_7026                         ; 1:6FFA  객체 A 28h(푸른 수리검)의 색 목록
    .word d_obj_colors_703F                         ; 1:6FFC  객체 A 29h(붉은 소용돌이)의 색 목록
    .word d_obj_colors_7043                         ; 1:6FFE  객체 A 2Ah(지그재그 선)의 색 목록
    .word d_obj_colors_7043                         ; 1:7000  객체 A 2Bh(흰 점)의 색 목록
    .word d_obj_colors_703D                         ; 1:7002  객체 A 2Ch(폭발)의 색 목록
    .word d_obj_colors_703D                         ; 1:7004  객체 A 2Dh(깃털)의 색 목록
    .word d_obj_colors_703D                         ; 1:7006  객체 A 2Eh(깃털)의 색 목록
    .word d_obj_colors_7043                         ; 1:7008  객체 A 2Fh(점수 표시)의 색 목록
    .word d_obj_colors_7043                         ; 1:700A  객체 A 30h의 색 목록
    .word d_obj_colors_701E                         ; 1:700C  객체 A 31h의 색 목록
    .word d_obj_colors_7044                         ; 1:700E  객체 A 32h의 색 목록
    .word d_obj_colors_701E                         ; 1:7010  객체 A 33h의 색 목록
    .word d_obj_colors_7046                         ; 1:7012  객체 A 34h의 색 목록
    .word d_obj_colors_7046                         ; 1:7014  객체 A 35h의 색 목록
    .word d_obj_colors_7046                         ; 1:7016  객체 A 36h의 색 목록
    .word d_obj_colors_7046                         ; 1:7018  객체 A 37h의 색 목록
    .word d_obj_colors_7046                         ; 1:701A  객체 A 38h의 색 목록
    .word d_obj_colors_7046                         ; 1:701C  객체 A 39h의 색 목록

; ---- obj_colors_701E   원본 1:701E-7046h  (원본 파일 301Eh, 41바이트)
; 객체 A의 색 목록들. 스프라이트마다 한 바이트이고 tbl_obj_a_colors가 가리킨다.
; 하위 4비트 = 색 번호, bit6(40h) = CC(앞 스프라이트와 색을 OR). 두 장씩 겹쳐 세 가지 색을 낸다.
d_obj_colors_701E:
    .byte $0D,$4E,$0D,$4E                           ; 1:701E

; d_obj_colors_7022 = 원본 1:7022
d_obj_colors_7022:
    .byte $0B,$4C                                   ; 1:7022

; d_obj_colors_7024 = 원본 1:7024
d_obj_colors_7024:
    .byte $08,$4F                                   ; 1:7024

; d_obj_colors_7026 = 원본 1:7026
d_obj_colors_7026:
    .byte $07,$4C                                   ; 1:7026

; d_obj_colors_7028 = 원본 1:7028
d_obj_colors_7028:
    .byte $07,$4B,$07,$4B,$07,$4B,$07,$4B,$07,$4B,$07,$4B ; 1:7028

; d_obj_colors_7034 = 원본 1:7034
d_obj_colors_7034:
    .byte $07,$4B,$07,$4B,$07,$4B,$07,$4B,$0F       ; 1:7034

; d_obj_colors_703D = 원본 1:703D
d_obj_colors_703D:
    .byte $0A,$4C                                   ; 1:703D

; d_obj_colors_703F = 원본 1:703F
d_obj_colors_703F:
    .byte $0A,$4E,$0A,$4E                           ; 1:703F

; d_obj_colors_7043 = 원본 1:7043
d_obj_colors_7043:
    .byte $0C                                       ; 1:7043

; d_obj_colors_7044 = 원본 1:7044
d_obj_colors_7044:
    .byte $08,$05                                   ; 1:7044

; d_obj_colors_7046 = 원본 1:7046
d_obj_colors_7046:
    .byte $00                                       ; 1:7046

; ---- tbl_shot_power   원본 1:7FBB-7FC0h  (원본 파일 3FBBh, 6바이트)
; 사격 단계별 {동시 발사 수 g_shot_max, 탄 수명 g_shot_lifetime}. 단계 0~2의 세 항목뿐이다.
; 단계 3은 바로 뒤 7FC1h의 명령 바이트 06h, 00h를 읽는다. 발사 수 6, 수명 0이 되며, 수명은 첫 감소에서 FFh로 돌아
; 256틱이 된다. 단계 3은 아이템 04h(한도 3), 데모, 암호와 키워드로 될 수 있다.
; 자동 연사(g_cheat_autofire) 중에는 뱅크 2 8F5Ch가 단계를 4로 만들어 7FC3h의 B7h, C8h(발사 수 183, 수명 200)를
; 읽는다. 의도한 것인지는 알 수 없다.
d_tbl_shot_power:
    .byte $01,$12                                   ; 1:7FBB  단계 0: 1발, 수명 18틱
    .byte $03,$14                                   ; 1:7FBD  단계 1: 3발, 수명 20틱
    .byte $06,$16                                   ; 1:7FBF  단계 2: 6발, 수명 22틱
    .byte $06,$00,$B7,$C8   ; 원본이 표 밖에서 읽는 코드 바이트

; ---- txt_unref_5382   원본 0:5382-539Eh  (원본 파일 1382h, 29바이트)
; 텍스트 목록: 화면 위쪽의 "HI-", "SCORE-", "P-", "STAGE-" 표시 (문자 @ = 40h는 긴 가로줄 글자).
; 형식: x, y, 문자들. 0 = 빈칸, FEh = 새 x,y, FFh = 끝. 다른 목록과 형식이 같다(추정).
; 이 자료를 읽는 코드를 찾지 못함.
d_txt_unref_5382:
    .byte $70,$00                                   ; 0:5382  x = 70h, y = 0
    .byte $48,$49,$40,$FE                           ; 0:5384  최고 점수 표시로 보임
    .byte $08,$00                                   ; 0:5388  x = 08h, y = 0
    .byte $53,$43,$4F,$52,$45,$40,$FE               ; 0:538A  점수
    .byte $D4,$00                                   ; 0:5391  x = D4h, y = 0
    .byte $50,$40,$FE                               ; 0:5393  남은 수 표시로 보임 (추정)
    .byte $6C,$00                                   ; 0:5396  x = 6Ch, y = 0
    .byte $53,$54,$41,$47,$45,$40,$FF               ; 0:5398  스테이지, 목록 끝

; ---- txt_unref_539F   원본 0:539F-53A9h  (원본 파일 139Fh, 11바이트)
; 텍스트 목록: "STAGE"와 빈칸 3개. 형식은 위와 같다(추정). 읽는 코드를 찾지 못함.
d_txt_unref_539F:
    .byte $60,$38                                   ; 0:539F  x = 60h, y = 38h
    .byte $53,$54,$41,$47,$45,$00,$00,$00,$FF       ; 0:53A1  뒤의 빈칸 3개는 번호 자리로 보임 (추정)

; ---- txt_title_konami   원본 0:53AA-53CAh  (원본 파일 13AAh, 33바이트)
; 타이틀의 저작권 줄과 "PUSH SPACE KEY". title_screen_build가 draw_text_list로 그린다.
; 형식: x, y, 문자들. 0 = 빈칸, FEh = 새 x,y, FFh = 끝.
d_txt_title_konami:
    .byte $48,$B0                                   ; 0:53AA  x = 48h, y = B0h
    .byte $3A,$00,$4B,$4F,$4E,$41,$4D,$49,$00,$31,$39,$38,$37,$FE ; 0:53AC  문자 ':'(3Ah) 자리에는 저작권 기호 글자가 들어 있음
    .byte $08,$98,$00,$50,$55,$53,$48,$00,$52,$55,$4E,$00,$4B,$45,$59,$00 ; 0:53BA  [이식] 안내 글의 키 이름을 패드 버튼으로 바꿨다.
    .byte $FF

; ---- txt_play_start   원본 0:53CB-53DBh  (원본 파일 13CBh, 17바이트)
; 시작할 때 깜박이는 "PLAY START". state03_play_start가 번갈아 그리고 지운다.
; 형식: x, y, 문자들. 0 = 빈칸, FFh = 끝.
d_txt_play_start:
    .byte $08,$98                                   ; 0:53CB  x = 08h, y = 98h ("PUSH SPACE KEY"와 같은 자리)
    .byte $00,$00,$50,$4C,$41,$59,$00,$53,$54,$41,$52,$54,$00,$00,$FF ; 0:53CD  앞뒤 빈칸이 이전 글자를 지움

; ---- txt_game_over   원본 0:53DC-53E8h  (원본 파일 13DCh, 13바이트)
; 게임 오버 화면의 "GAME  OVER". 상태 7의 L_448C가 draw_text_list_scrolled로 그린다.
; 형식: x, y, 문자들. 0 = 빈칸, FFh = 끝.
d_txt_game_over:
    .byte $58,$58                                   ; 0:53DC  x = 58h, y = 58h
    .byte $47,$41,$4D,$45,$00,$00,$4F,$56,$45,$52,$FF ; 0:53DE

; ---- txt_pause_screen   원본 0:4525-4548h  (원본 파일 0525h, 36바이트)
; 일시정지 창의 글자. draw_text_list_scrolled가 읽는다.
; 형식: x, y, 글자들(0 = 빈칸). FEh = 새 x, y가 이어짐, FFh = 끝.
; 마지막 항목은 x=B0h, y=50h의 "00": 점수는 100점 단위로 저장하고 끝 두 자리는 글자로 붙인다.
d_txt_pause_screen:
    .byte $68,$28                                   ; 0:4525  x=68h, y=28h
    .byte $50,$41,$55,$53,$45,$FE                   ; 0:4527
    .byte $58,$38                                   ; 0:452D  x=58h, y=38h
    .byte $53,$54,$41,$47,$45,$FE                   ; 0:452F
    .byte $58,$44                                   ; 0:4535  x=58h, y=44h
    .byte $52,$45,$53,$54,$FE                       ; 0:4537
    .byte $48,$50                                   ; 0:453C  x=48h, y=50h
    .byte $53,$43,$4F,$52,$45,$FE                   ; 0:453E
    .byte $B0,$50                                   ; 0:4544  x, y 좌표
    .byte $30,$30,$FF                               ; 0:4546

; ---- tbl_pause_icon_by_stage   원본 0:4549-4551h  (원본 파일 0549h, 9바이트)
; 일시정지 창에 그릴 스테이지 이름 그림 번호. 색인 = g_stage-1, state10_pause가 읽어 뱅크 2 818Fh에 넘긴다.
; 스테이지 1~6 = 08h~0Dh: 斬 凶 邪 狂 武 怒 (16x16 그림). 뒤의 3바이트를 읽는 경우는 찾지 못했다.
d_tbl_pause_icon_by_stage:
    .byte $08,$09,$0A,$0B,$0C,$0D,$1B,$1B,$01       ; 0:4549  斬, 凶, 邪, 狂, 武, 怒, 이후 3바이트는 용도 미확인

; ---- txt_continue_prompt   원본 0:4721-4734h  (원본 파일 0721h, 20바이트)
; 컨티뉴 안내 글자. draw_text_list_scrolled가 읽는다.
; 형식: x, y, 글자들(0 = 빈칸). FEh = 새 x, y가 이어짐, FFh = 끝.
d_txt_continue_prompt:
    .byte $48,$68,$52,$55,$4E,$FE,$64,$68,$3E,$FE,$70,$68,$43,$4F,$4E,$54 ; 0:4721  [이식] 안내 글의 키 이름을 패드 버튼으로 바꿨다.
    .byte $49,$4E,$55,$45,$FF

; ---- tbl_new_game_rest   원본 0:4812-4814h  (원본 파일 0812h, 3바이트)
; 새 게임의 첫 값. init_new_game_vars가 C160h~C162h로 복사한다.
; 순서: 잔기 3(BCD), g_stage_copy 0, C162h = 1(용도 미확인).
d_tbl_new_game_rest:
    .byte $03,$00,$01                               ; 0:4812  잔기, 표시용 스테이지, C162h

; ---- palette_default_list   원본 0:4D32-4D3Eh  (원본 파일 0D32h, 13바이트)
; 기본 팔레트 목록. 항목: {색 번호, 0RRR0BBB, 00000GGG}, FFh = 끝. palette_load_default_list가 쓴다.
d_palette_default_list:
    .byte $0F,$00,$00                               ; 0:4D32  색 15: R0 G0 B0 (검정)
    .byte $0E,$74,$04                               ; 0:4D35  색 14: R7 G4 B4
    .byte $0D,$61,$01                               ; 0:4D38  색 13: R6 G1 B1
    .byte $0C,$77,$07                               ; 0:4D3B  색 12: R7 G7 B7 (흰색)
    .byte $FF                                       ; 0:4D3E  끝

; ---- palette_base   원본 5:9D58-9D76h  (원본 파일 BD58h, 31바이트)
; 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list.
; 모든 구역에서 가장 먼저 읽는 기본 팔레트.
d_palette_base:
    .byte $06,$63,$05                               ; 5:9D58  색 6: R6 G5 B3
    .byte $07,$74,$06                               ; 5:9D5B  색 7: R7 G6 B4
    .byte $0B,$62,$04                               ; 5:9D5E  색 11: R6 G4 B2
    .byte $08,$44,$04                               ; 5:9D61  색 8: R4 G4 B4
    .byte $09,$42,$03                               ; 5:9D64  색 9: R4 G3 B2
    .byte $0A,$71,$02                               ; 5:9D67  색 10: R7 G2 B1
    .byte $0D,$50,$01                               ; 5:9D6A  색 13: R5 G1 B0
    .byte $0E,$74,$05                               ; 5:9D6D  색 14: R7 G5 B4
    .byte $0C,$77,$07                               ; 5:9D70  색 12: R7 G7 B7
    .byte $0F,$00,$00                               ; 5:9D73  색 15: R0 G0 B0
    .byte $FF                                       ; 5:9D76  끝

; ---- tbl_palette_group_ptr   원본 5:9D77-9D86h  (원본 파일 BD77h, 16바이트)
; 지역 묶음(g_area_group)별 팔레트 목록 주소. 읽는 곳: load_area_palettes.
d_tbl_palette_group_ptr:
    .word d_palette_b05_9D87                        ; 5:9D77  [0] 지역 묶음 0
    .word d_palette_b05_9D97                        ; 5:9D79  [1] 지역 묶음 1
    .word d_palette_b05_9DAD                        ; 5:9D7B  [2] 지역 묶음 2
    .word d_palette_b05_9DBD                        ; 5:9D7D  [3] 지역 묶음 3
    .word d_palette_b05_9DCD                        ; 5:9D7F  [4] 지역 묶음 4
    .word d_palette_b05_9DEF                        ; 5:9D81  [5] 지역 묶음 5
    .word d_palette_b05_9E05                        ; 5:9D83  [6] 지역 묶음 6
    .word d_palette_b05_9E05                        ; 5:9D85  [7] 지역 묶음 7

; ---- palette_b05_9D87   원본 5:9D87-9D96h  (원본 파일 BD87h, 16바이트)
; 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list.
; 쓰는 지역 묶음: 0 (0–5 = 스테이지 1–6, 6 = 보스 구역, 7 = 마지막 보스 구역).
d_palette_b05_9D87:
    .byte $01,$31,$02                               ; 5:9D87  색 1: R3 G2 B1
    .byte $02,$53,$04                               ; 5:9D8A  색 2: R5 G4 B3
    .byte $03,$01,$02                               ; 5:9D8D  색 3: R0 G2 B1
    .byte $04,$01,$04                               ; 5:9D90  색 4: R0 G4 B1
    .byte $05,$43,$06                               ; 5:9D93  색 5: R4 G6 B3
    .byte $FF                                       ; 5:9D96  끝

; ---- palette_b05_9D97   원본 5:9D97-9DACh  (원본 파일 BD97h, 22바이트)
; 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list.
; 쓰는 지역 묶음: 1 (0–5 = 스테이지 1–6, 6 = 보스 구역, 7 = 마지막 보스 구역).
d_palette_b05_9D97:
    .byte $01,$14,$04                               ; 5:9D97  색 1: R1 G4 B4
    .byte $02,$13,$03                               ; 5:9D9A  색 2: R1 G3 B3
    .byte $03,$34,$06                               ; 5:9D9D  색 3: R3 G6 B4
    .byte $04,$11,$03                               ; 5:9DA0  색 4: R1 G3 B1
    .byte $05,$10,$01                               ; 5:9DA3  색 5: R1 G1 B0
    .byte $06,$53,$04                               ; 5:9DA6  색 6: R5 G4 B3
    .byte $09,$31,$02                               ; 5:9DA9  색 9: R3 G2 B1
    .byte $FF                                       ; 5:9DAC  끝

; ---- palette_b05_9DAD   원본 5:9DAD-9DBCh  (원본 파일 BDADh, 16바이트)
; 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list.
; 쓰는 지역 묶음: 2 (0–5 = 스테이지 1–6, 6 = 보스 구역, 7 = 마지막 보스 구역).
d_palette_b05_9DAD:
    .byte $01,$75,$05                               ; 5:9DAD  색 1: R7 G5 B5
    .byte $02,$43,$03                               ; 5:9DB0  색 2: R4 G3 B3
    .byte $03,$31,$02                               ; 5:9DB3  색 3: R3 G2 B1
    .byte $04,$10,$01                               ; 5:9DB6  색 4: R1 G1 B0
    .byte $05,$21,$01                               ; 5:9DB9  색 5: R2 G1 B1
    .byte $FF                                       ; 5:9DBC  끝

; ---- palette_b05_9DBD   원본 5:9DBD-9DCCh  (원본 파일 BDBDh, 16바이트)
; 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list.
; 쓰는 지역 묶음: 3 (0–5 = 스테이지 1–6, 6 = 보스 구역, 7 = 마지막 보스 구역).
d_palette_b05_9DBD:
    .byte $01,$20,$01                               ; 5:9DBD  색 1: R2 G1 B0
    .byte $02,$10,$00                               ; 5:9DC0  색 2: R1 G0 B0
    .byte $03,$21,$01                               ; 5:9DC3  색 3: R2 G1 B1
    .byte $04,$30,$02                               ; 5:9DC6  색 4: R3 G2 B0
    .byte $05,$42,$03                               ; 5:9DC9  색 5: R4 G3 B2
    .byte $FF                                       ; 5:9DCC  끝

; ---- palette_b05_9DCD   원본 5:9DCD-9DEEh  (원본 파일 BDCDh, 34바이트)
; 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list.
; 쓰는 지역 묶음: 4 (0–5 = 스테이지 1–6, 6 = 보스 구역, 7 = 마지막 보스 구역).
d_palette_b05_9DCD:
    .byte $01,$00,$03                               ; 5:9DCD  색 1: R0 G3 B0
    .byte $02,$30,$05                               ; 5:9DD0  색 2: R3 G5 B0
    .byte $03,$30,$02                               ; 5:9DD3  색 3: R3 G2 B0
    .byte $04,$35,$04                               ; 5:9DD6  색 4: R3 G4 B5
    .byte $05,$56,$05                               ; 5:9DD9  색 5: R5 G5 B6
    .byte $08,$55,$05                               ; 5:9DDC  색 8: R5 G5 B5
    .byte $0A,$70,$00                               ; 5:9DDF  색 10: R7 G0 B0
    .byte $0C,$77,$07                               ; 5:9DE2  색 12: R7 G7 B7
    .byte $0D,$61,$01                               ; 5:9DE5  색 13: R6 G1 B1
    .byte $0E,$74,$05                               ; 5:9DE8  색 14: R7 G5 B4
    .byte $0F,$00,$00                               ; 5:9DEB  색 15: R0 G0 B0
    .byte $FF                                       ; 5:9DEE  끝

; ---- palette_b05_9DEF   원본 5:9DEF-9E04h  (원본 파일 BDEFh, 22바이트)
; 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list.
; 쓰는 지역 묶음: 5 (0–5 = 스테이지 1–6, 6 = 보스 구역, 7 = 마지막 보스 구역).
d_palette_b05_9DEF:
    .byte $01,$64,$06                               ; 5:9DEF  색 1: R6 G6 B4
    .byte $02,$43,$04                               ; 5:9DF2  색 2: R4 G4 B3
    .byte $03,$20,$02                               ; 5:9DF5  색 3: R2 G2 B0
    .byte $04,$32,$03                               ; 5:9DF8  색 4: R3 G3 B2
    .byte $05,$70,$05                               ; 5:9DFB  색 5: R7 G5 B0
    .byte $06,$63,$04                               ; 5:9DFE  색 6: R6 G4 B3
    .byte $09,$42,$03                               ; 5:9E01  색 9: R4 G3 B2
    .byte $FF                                       ; 5:9E04  끝

; ---- palette_b05_9E05   원본 5:9E05-9E17h  (원본 파일 BE05h, 19바이트)
; 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list.
; 쓰는 지역 묶음: 6, 7 (0–5 = 스테이지 1–6, 6 = 보스 구역, 7 = 마지막 보스 구역).
d_palette_b05_9E05:
    .byte $00,$42,$03                               ; 5:9E05  색 0: R4 G3 B2
    .byte $01,$53,$04                               ; 5:9E08  색 1: R5 G4 B3
    .byte $02,$11,$01                               ; 5:9E0B  색 2: R1 G1 B1
    .byte $03,$21,$01                               ; 5:9E0E  색 3: R2 G1 B1
    .byte $04,$22,$02                               ; 5:9E11  색 4: R2 G2 B2
    .byte $05,$32,$02                               ; 5:9E14  색 5: R3 G2 B2
    .byte $FF                                       ; 5:9E17  끝

; ---- palette_b05_9E18   원본 5:9E18-9E21h  (원본 파일 BE18h, 10바이트)
; 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list.
d_palette_b05_9E18:
    .byte $07,$07,$04                               ; 5:9E18  색 7: R0 G4 B7
    .byte $0B,$55,$05                               ; 5:9E1B  색 11: R5 G5 B5
    .byte $0C,$77,$07                               ; 5:9E1E  색 12: R7 G7 B7
    .byte $FF                                       ; 5:9E21  끝

; ---- palette_stage_map   원본 5:9E22-9E2Bh  (원본 파일 BE22h, 10바이트)
; 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list.
d_palette_stage_map:
    .byte $07,$42,$03                               ; 5:9E22  색 7: R4 G3 B2
    .byte $0B,$31,$02                               ; 5:9E25  색 11: R3 G2 B1
    .byte $0E,$64,$05                               ; 5:9E28  색 14: R6 G5 B4
    .byte $FF                                       ; 5:9E2B  끝

; ---- tbl_palette_area_ptr   원본 5:9E2C-9E5Bh  (원본 파일 BE2Ch, 48바이트)
; 구역(g_area)별 팔레트 목록 주소. 공통, 지역 묶음 팔레트 뒤에 덧씌운다. 읽는 곳: load_area_palettes.
d_tbl_palette_area_ptr:
    .word d_palette_b05_9E5C                        ; 5:9E2C  [0] 구역 0(스테이지 1, 1열)
    .word d_palette_b05_9E5D                        ; 5:9E2E  [1] 구역 1(스테이지 1, 2열)
    .word d_palette_b05_9E5E                        ; 5:9E30  [2] 구역 2(스테이지 1, 3열)
    .word d_palette_b05_9E5F                        ; 5:9E32  [3] 구역 3(스테이지 2, 1열)
    .word d_palette_b05_9E60                        ; 5:9E34  [4] 구역 4(스테이지 2, 2열)
    .word d_palette_b05_9E61                        ; 5:9E36  [5] 구역 5(스테이지 2, 3열)
    .word d_palette_b05_9E62                        ; 5:9E38  [6] 구역 6(스테이지 3, 1열)
    .word d_palette_b05_9E63                        ; 5:9E3A  [7] 구역 7(스테이지 3, 2열)
    .word d_palette_b05_9E64                        ; 5:9E3C  [8] 구역 8(스테이지 3, 3열)
    .word d_palette_b05_9E65                        ; 5:9E3E  [9] 구역 9(스테이지 4, 1열)
    .word d_palette_b05_9E66                        ; 5:9E40  [10] 구역 10(스테이지 4, 2열)
    .word d_palette_b05_9E67                        ; 5:9E42  [11] 구역 11(스테이지 4, 3열)
    .word d_palette_b05_9E68                        ; 5:9E44  [12] 구역 12(스테이지 5, 1열)
    .word d_palette_b05_9E69                        ; 5:9E46  [13] 구역 13(스테이지 5, 2열)
    .word d_palette_b05_9E6A                        ; 5:9E48  [14] 구역 14(스테이지 5, 3열)
    .word d_palette_b05_9E6B                        ; 5:9E4A  [15] 구역 15(스테이지 6, 1열)
    .word d_palette_b05_9E6C                        ; 5:9E4C  [16] 구역 16(스테이지 6, 2열)
    .word d_palette_b05_9E6D                        ; 5:9E4E  [17] 구역 17(스테이지 6, 3열)
    .word d_palette_b05_9E6E                        ; 5:9E50  [18] 구역 18(스테이지 1 보스 구역)
    .word d_palette_b05_9E75                        ; 5:9E52  [19] 구역 19(스테이지 2 보스 구역)
    .word d_palette_b05_9E7C                        ; 5:9E54  [20] 구역 20(스테이지 3 보스 구역)
    .word d_palette_b05_9E83                        ; 5:9E56  [21] 구역 21(스테이지 4 보스 구역)
    .word d_palette_b05_9E8D                        ; 5:9E58  [22] 구역 22(스테이지 5 보스 구역)
    .word d_palette_b05_9E94                        ; 5:9E5A  [23] 구역 23(스테이지 6 보스 구역)

; ---- palette_b05_9E5C   원본 5:9E5C-9E5Ch  (원본 파일 BE5Ch, 1바이트)
; 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list.
; 쓰는 구역: 0.
d_palette_b05_9E5C:
    .byte $FF                                       ; 5:9E5C  끝

; ---- palette_b05_9E5D   원본 5:9E5D-9E5Dh  (원본 파일 BE5Dh, 1바이트)
; 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list.
; 쓰는 구역: 1.
d_palette_b05_9E5D:
    .byte $FF                                       ; 5:9E5D  끝

; ---- palette_b05_9E5E   원본 5:9E5E-9E5Eh  (원본 파일 BE5Eh, 1바이트)
; 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list.
; 쓰는 구역: 2.
d_palette_b05_9E5E:
    .byte $FF                                       ; 5:9E5E  끝

; ---- palette_b05_9E5F   원본 5:9E5F-9E5Fh  (원본 파일 BE5Fh, 1바이트)
; 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list.
; 쓰는 구역: 3.
d_palette_b05_9E5F:
    .byte $FF                                       ; 5:9E5F  끝

; ---- palette_b05_9E60   원본 5:9E60-9E60h  (원본 파일 BE60h, 1바이트)
; 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list.
; 쓰는 구역: 4.
d_palette_b05_9E60:
    .byte $FF                                       ; 5:9E60  끝

; ---- palette_b05_9E61   원본 5:9E61-9E61h  (원본 파일 BE61h, 1바이트)
; 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list.
; 쓰는 구역: 5.
d_palette_b05_9E61:
    .byte $FF                                       ; 5:9E61  끝

; ---- palette_b05_9E62   원본 5:9E62-9E62h  (원본 파일 BE62h, 1바이트)
; 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list.
; 쓰는 구역: 6.
d_palette_b05_9E62:
    .byte $FF                                       ; 5:9E62  끝

; ---- palette_b05_9E63   원본 5:9E63-9E63h  (원본 파일 BE63h, 1바이트)
; 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list.
; 쓰는 구역: 7.
d_palette_b05_9E63:
    .byte $FF                                       ; 5:9E63  끝

; ---- palette_b05_9E64   원본 5:9E64-9E64h  (원본 파일 BE64h, 1바이트)
; 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list.
; 쓰는 구역: 8.
d_palette_b05_9E64:
    .byte $FF                                       ; 5:9E64  끝

; ---- palette_b05_9E65   원본 5:9E65-9E65h  (원본 파일 BE65h, 1바이트)
; 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list.
; 쓰는 구역: 9.
d_palette_b05_9E65:
    .byte $FF                                       ; 5:9E65  끝

; ---- palette_b05_9E66   원본 5:9E66-9E66h  (원본 파일 BE66h, 1바이트)
; 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list.
; 쓰는 구역: 10.
d_palette_b05_9E66:
    .byte $FF                                       ; 5:9E66  끝

; ---- palette_b05_9E67   원본 5:9E67-9E67h  (원본 파일 BE67h, 1바이트)
; 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list.
; 쓰는 구역: 11.
d_palette_b05_9E67:
    .byte $FF                                       ; 5:9E67  끝

; ---- palette_b05_9E68   원본 5:9E68-9E68h  (원본 파일 BE68h, 1바이트)
; 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list.
; 쓰는 구역: 12.
d_palette_b05_9E68:
    .byte $FF                                       ; 5:9E68  끝

; ---- palette_b05_9E69   원본 5:9E69-9E69h  (원본 파일 BE69h, 1바이트)
; 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list.
; 쓰는 구역: 13.
d_palette_b05_9E69:
    .byte $FF                                       ; 5:9E69  끝

; ---- palette_b05_9E6A   원본 5:9E6A-9E6Ah  (원본 파일 BE6Ah, 1바이트)
; 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list.
; 쓰는 구역: 14.
d_palette_b05_9E6A:
    .byte $FF                                       ; 5:9E6A  끝

; ---- palette_b05_9E6B   원본 5:9E6B-9E6Bh  (원본 파일 BE6Bh, 1바이트)
; 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list.
; 쓰는 구역: 15.
d_palette_b05_9E6B:
    .byte $FF                                       ; 5:9E6B  끝

; ---- palette_b05_9E6C   원본 5:9E6C-9E6Ch  (원본 파일 BE6Ch, 1바이트)
; 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list.
; 쓰는 구역: 16.
d_palette_b05_9E6C:
    .byte $FF                                       ; 5:9E6C  끝

; ---- palette_b05_9E6D   원본 5:9E6D-9E6Dh  (원본 파일 BE6Dh, 1바이트)
; 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list.
; 쓰는 구역: 17.
d_palette_b05_9E6D:
    .byte $FF                                       ; 5:9E6D  끝

; ---- palette_b05_9E6E   원본 5:9E6E-9E74h  (원본 파일 BE6Eh, 7바이트)
; 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list.
; 쓰는 구역: 18.
d_palette_b05_9E6E:
    .byte $07,$25,$03                               ; 5:9E6E  색 7: R2 G3 B5
    .byte $0B,$47,$05                               ; 5:9E71  색 11: R4 G5 B7
    .byte $FF                                       ; 5:9E74  끝

; ---- palette_b05_9E75   원본 5:9E75-9E7Bh  (원본 파일 BE75h, 7바이트)
; 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list.
; 쓰는 구역: 19.
d_palette_b05_9E75:
    .byte $07,$50,$02                               ; 5:9E75  색 7: R5 G2 B0
    .byte $0B,$43,$04                               ; 5:9E78  색 11: R4 G4 B3
    .byte $FF                                       ; 5:9E7B  끝

; ---- palette_b05_9E7C   원본 5:9E7C-9E82h  (원본 파일 BE7Ch, 7바이트)
; 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list.
; 쓰는 구역: 20.
d_palette_b05_9E7C:
    .byte $07,$41,$02                               ; 5:9E7C  색 7: R4 G2 B1
    .byte $0B,$63,$04                               ; 5:9E7F  색 11: R6 G4 B3
    .byte $FF                                       ; 5:9E82  끝

; ---- palette_b05_9E83   원본 5:9E83-9E8Ch  (원본 파일 BE83h, 10바이트)
; 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list.
; 쓰는 구역: 21.
d_palette_b05_9E83:
    .byte $07,$31,$02                               ; 5:9E83  색 7: R3 G2 B1
    .byte $08,$42,$02                               ; 5:9E86  색 8: R4 G2 B2
    .byte $0B,$26,$04                               ; 5:9E89  색 11: R2 G4 B6
    .byte $FF                                       ; 5:9E8C  끝

; ---- palette_b05_9E8D   원본 5:9E8D-9E93h  (원본 파일 BE8Dh, 7바이트)
; 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list.
; 쓰는 구역: 22.
d_palette_b05_9E8D:
    .byte $07,$51,$03                               ; 5:9E8D  색 7: R5 G3 B1
    .byte $0B,$62,$05                               ; 5:9E90  색 11: R6 G5 B2
    .byte $FF                                       ; 5:9E93  끝

; ---- palette_b05_9E94   원본 5:9E94-9E9Ah  (원본 파일 BE94h, 7바이트)
; 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list.
; 쓰는 구역: 23.
d_palette_b05_9E94:
    .byte $07,$37,$05                               ; 5:9E94  색 7: R3 G5 B7
    .byte $0B,$15,$03                               ; 5:9E97  색 11: R1 G3 B5
    .byte $FF                                       ; 5:9E9A  끝

; ---- palette_title_target   원본 0:5BE9-5C08h  (원본 파일 1BE9h, 32바이트)
; 타이틀 화면 팔레트 16색. 색마다 {0RRR0BBB, 00000GGG}.
; palette_apply_title은 바로 설정하고, title_screen_build는 페이드 목표로 쓴다.
d_palette_title_target:
    .byte $70,$00                                   ; 0:5BE9  색 0: 빨강 7
    .byte $76,$06                                   ; 0:5BEB  색 1: 밝은 회색 (R7 G6 B6)
    .byte $75,$05                                   ; 0:5BED  색 2 (R7 G5 B5)
    .byte $74,$04                                   ; 0:5BEF  색 3 (R7 G4 B4)
    .byte $73,$03                                   ; 0:5BF1  색 4 (R7 G3 B3)
    .byte $60,$00                                   ; 0:5BF3  색 5: 빨강 6
    .byte $50,$00                                   ; 0:5BF5  색 6: 빨강 5
    .byte $40,$00                                   ; 0:5BF7  색 7: 빨강 4
    .byte $30,$00                                   ; 0:5BF9  색 8
    .byte $20,$00                                   ; 0:5BFB  색 9
    .byte $70,$00                                   ; 0:5BFD  색 10
    .byte $10,$00                                   ; 0:5BFF  색 11
    .byte $77,$07                                   ; 0:5C01  색 12
    .byte $00,$00                                   ; 0:5C03  색 13
    .byte $00,$00                                   ; 0:5C05  색 14
    .byte $00,$00                                   ; 0:5C07  색 15

; ---- data_unknown_5C09   원본 0:5C09-5C0Ch  (원본 파일 1C09h, 4바이트)
; 용도 미확인 4바이트. 참조하는 코드를 찾지 못함.
d_data_unknown_5C09:
    .byte $0C,$0F,$0C,$0F                           ; 0:5C09

; ---- palette_list_unref_5C0D   원본 0:5C0D-5C37h  (원본 파일 1C0Dh, 43바이트)
; 참조를 찾지 못한 팔레트 목록. {색 번호, 0RRR0BBB, 00000GGG}가 이어지고 FFh로 끝난다.
; 형식은 palette_load_list의 목록과 맞는다(추정). 색 값은 palette_title_target과 같고 색 13·14만 없다.
d_palette_list_unref_5C0D:
    .byte $00,$70,$00                               ; 0:5C0D  색 0
    .byte $01,$76,$06                               ; 0:5C10  색 1
    .byte $02,$75,$05                               ; 0:5C13  색 2
    .byte $03,$74,$04                               ; 0:5C16  색 3
    .byte $04,$73,$03                               ; 0:5C19  색 4
    .byte $05,$60,$00                               ; 0:5C1C  색 5
    .byte $06,$50,$00                               ; 0:5C1F  색 6
    .byte $07,$40,$00                               ; 0:5C22  색 7
    .byte $08,$30,$00                               ; 0:5C25  색 8
    .byte $09,$20,$00                               ; 0:5C28  색 9
    .byte $0A,$70,$00                               ; 0:5C2B  색 10
    .byte $0B,$10,$00                               ; 0:5C2E  색 11
    .byte $0C,$77,$07                               ; 0:5C31  색 12
    .byte $0F,$00,$00                               ; 0:5C34  색 15
    .byte $FF                                       ; 0:5C37  끝

; ---- 자료   원본 13:7600-763Fh  (원본 파일 1B600h, 64바이트)
; 00h로 채워진 빈 영역 64바이트.
    .res 64

; ---- tilemap_title_a   원본 13:7640-787Fh  (원본 파일 1B640h, 576바이트)
; 타이틀 그림 A의 타일맵, 32x18.
d_tilemap_title_a:
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 13:7640  1번째 줄
    .byte $00,$41,$42,$43,$44,$45,$46,$47,$00,$00,$00,$48,$49,$4A,$4B,$00
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 13:7660  2번째 줄
    .byte $00,$4C,$4D,$4E,$4F,$50,$51,$52,$53,$54,$55,$56,$57,$58,$59,$5A
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$01,$02,$03,$04,$05 ; 13:7680  3번째 줄
    .byte $5B,$5C,$5D,$00,$5E,$5F,$60,$61,$62,$63,$64,$65,$66,$67,$68,$69
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$06,$07,$08,$09,$0A ; 13:76A0  4번째 줄
    .byte $6A,$6B,$00,$00,$6C,$49,$6D,$6E,$6F,$70,$71,$72,$73,$74,$75,$76
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$0B,$0C,$0D,$0E,$0F ; 13:76C0  5번째 줄
    .byte $77,$00,$00,$00,$56,$57,$58,$59,$5A,$78,$79,$7A,$7B,$7C,$7D,$7E
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$10,$11,$12,$13,$14,$15,$16 ; 13:76E0  6번째 줄
    .byte $00,$00,$00,$7F,$65,$66,$67,$68,$69,$80,$81,$82,$83,$84,$85,$86
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$17,$18,$19,$1A,$1B,$1C,$00 ; 13:7700  7번째 줄
    .byte $00,$00,$00,$71,$72,$73,$74,$75,$41,$42,$43,$44,$45,$46,$47,$2F
    .byte $00,$00,$00,$00,$00,$1D,$1E,$1F,$00,$20,$21,$22,$23,$00,$00,$00 ; 13:7720  8번째 줄
    .byte $00,$00,$78,$79,$7A,$7B,$7C,$7D,$4C,$4D,$4E,$4F,$50,$51,$52,$53
    .byte $00,$00,$00,$00,$00,$00,$24,$25,$26,$00,$00,$27,$28,$00,$00,$00 ; 13:7740  9번째 줄
    .byte $00,$00,$87,$88,$89,$7B,$8A,$5B,$5C,$00,$00,$00,$8B,$60,$61,$00
    .byte $00,$00,$00,$00,$00,$29,$2A,$2B,$2C,$00,$00,$00,$00,$00,$00,$00 ; 13:7760  10번째 줄
    .byte $00,$8C,$8D,$8E,$8F,$90,$91,$92,$00,$00,$93,$00,$00,$94,$95,$96
    .byte $00,$00,$00,$00,$00,$2D,$2E,$00,$2F,$30,$31,$32,$00,$00,$00,$00 ; 13:7780  11번째 줄
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$97,$98,$99
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$17,$33,$34,$35,$B5,$00,$00 ; 13:77A0  12번째 줄
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$B6
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$36,$37,$38,$39,$3A,$3B,$00 ; 13:77C0  13번째 줄
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$3C,$3D,$3E,$3F,$40,$30 ; 13:77E0  14번째 줄
    .byte $00,$00,$00,$9A,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$9B,$9C
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$17 ; 13:7800  15번째 줄
    .byte $33,$9D,$00,$9E,$9F,$A0,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$36 ; 13:7820  16번째 줄
    .byte $37,$38,$A1,$A2,$A3,$A4,$A5,$A6,$A7,$A8,$A9,$00,$00,$00,$00,$AA
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 13:7840  17번째 줄
    .byte $3C,$3D,$00,$00,$00,$AB,$AC,$AD,$AE,$AF,$B0,$B1,$AC,$B2,$B3,$B4
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 13:7860  18번째 줄
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00

; ---- 자료   원본 13:7880-799Fh  (원본 파일 1B880h, 288바이트)
; 00h로 채워진 빈 영역 288바이트.
    .res 288

; ---- tilemap_title_b   원본 13:79A0-7BDFh  (원본 파일 1B9A0h, 576바이트)
; 타이틀 그림 B의 타일맵, 32x18.
d_tilemap_title_b:
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 13:79A0  1번째 줄
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 13:79C0  2번째 줄
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 13:79E0  3번째 줄
    .byte $00,$00,$00,$16,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 13:7A00  4번째 줄
    .byte $00,$00,$17,$18,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 13:7A20  5번째 줄
    .byte $00,$19,$1A,$1B,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 13:7A40  6번째 줄
    .byte $1C,$1D,$1E,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$01 ; 13:7A60  7번째 줄
    .byte $1F,$20,$21,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$02,$03,$04 ; 13:7A80  8번째 줄
    .byte $22,$23,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$05,$06,$00,$00,$07,$08,$09 ; 13:7AA0  9번째 줄
    .byte $24,$25,$00,$00,$00,$00,$00,$00,$00,$2F,$30,$31,$00,$00,$00,$00
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$0A,$0B,$0C,$0D,$0E,$0F,$10 ; 13:7AC0  10번째 줄
    .byte $26,$00,$00,$00,$00,$00,$00,$00,$32,$33,$00,$34,$35,$00,$00,$00
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$11,$12,$6F,$70 ; 13:7AE0  11번째 줄
    .byte $27,$28,$29,$2A,$2B,$2C,$2D,$2E,$36,$37,$38,$39,$3A,$00,$00,$00
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$13,$14 ; 13:7B00  12번째 줄
    .byte $3B,$3C,$3D,$3E,$3F,$40,$41,$42,$43,$44,$45,$71,$46,$47,$48,$00
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$15 ; 13:7B20  13번째 줄
    .byte $49,$4A,$4B,$4C,$4D,$4E,$4F,$50,$51,$2C,$2D,$2E,$52,$53,$54,$55
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 13:7B40  14번째 줄
    .byte $56,$57,$58,$00,$59,$5A,$5B,$5C,$5D,$40,$41,$42,$5E,$5F,$00,$00
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 13:7B60  15번째 줄
    .byte $00,$00,$60,$00,$00,$00,$61,$62,$63,$64,$65,$66,$67,$68,$69,$6A
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 13:7B80  16번째 줄
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$6B,$6C,$6D,$6E,$00
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 13:7BA0  17번째 줄
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 13:7BC0  18번째 줄
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00

; ---- 자료   원본 13:7BE0-7CFFh  (원본 파일 1BBE0h, 288바이트)
; 00h로 채워진 빈 영역 288바이트.
    .res 288

; ---- tilemap_logo_hinotori   원본 13:7D00-7D2Fh  (원본 파일 1BD00h, 48바이트)
; 타이틀 로고 「火の鳥」의 타일맵, 12x4.
d_tilemap_logo_hinotori:
    .byte $01,$02,$03,$04,$05,$06,$07,$08,$09,$0A,$0B,$0C ; 13:7D00  1번째 줄
    .byte $0D,$0E,$0F,$10,$11,$12,$13,$14,$15,$16,$17,$18 ; 13:7D0C  2번째 줄
    .byte $19,$1A,$1B,$1C,$1D,$1E,$1F,$20,$21,$22,$23,$24 ; 13:7D18  3번째 줄
    .byte $25,$26,$27,$28,$29,$2A,$2B,$2C,$2D,$2E,$2F,$30 ; 13:7D24  4번째 줄

; ---- tilemap_logo_houou_hen   원본 13:7D30-7D4Ah  (원본 파일 1BD30h, 27바이트)
; 타이틀 로고 「鳳凰編」의 타일맵, 9x3.
d_tilemap_logo_houou_hen:
    .byte $31,$32,$33,$34,$35,$36,$37,$38,$39       ; 13:7D30  1번째 줄
    .byte $3A,$3B,$3C,$3D,$3E,$3F,$40,$41,$42       ; 13:7D39  2번째 줄
    .byte $43,$44,$45,$46,$47,$48,$49,$4A,$4B       ; 13:7D42  3번째 줄

; ---- txt_title_credits   원본 0:5ADD-5B06h  (원본 파일 1ADDh, 42바이트)
; 타이틀 화면의 저작권 글자. title_screen_build가 draw_text_list로 그린다.
; 형식: X, Y, 글자들(0 = 빈칸), FEh = 새 X·Y, FFh = 끝.
d_txt_title_credits:
    .byte $38,$B8                                   ; 0:5ADD  X, Y
    .byte $3A,$00,$4B,$41,$44,$4F,$4B,$41,$57,$41,$00,$53,$48,$4F,$54,$45 ; 0:5ADF
    .byte $4E,$FE
    .byte $38,$C0                                   ; 0:5AF1  X, Y
    .byte $3A,$00,$54,$45,$5A,$55,$4B,$41,$00,$50,$52,$4F,$44,$55,$43,$54 ; 0:5AF3
    .byte $49,$4F,$4E,$FF

; ---- tbl_demo_start_records   원본 1:63AE-63BAh  (원본 파일 23AEh, 13바이트)
; 데모 시작 기록 3개, 5바이트 간격. demo_start가 올리기 전의 데모 번호로 읽는다.
; 필드: 지역, 스크롤 위치, 무기, 이동 속도 단계(C850h), 지역 지도 사용 횟수(C874h)
; 셋째 기록은 3바이트뿐이다. 나머지 두 값은 읽지 않고 C850h~C8EFh를 01h로 채운다.
d_tbl_demo_start_records:
    .byte $01,$1F,$00,$00,$00                       ; 1:63AE  첫째: 지역 1, 위치 1Fh, 기본 무기
    .byte $07,$1F,$03,$01,$01                       ; 1:63B3  둘째: 지역 7, 위치 1Fh, 무기 3, 속도 1, 지역 지도 1회
    .byte $10,$60,$02                               ; 1:63B8  셋째: 지역 16, 위치 60h, 무기 2

; ---- tbl_demo_caption_ptr   원본 14:8D4B-8D54h  (원본 파일 1CD4Bh, 10바이트)
; 데모 자막 문자열의 주소 표. 색인 = 자막 번호(0-4), 한 항목 2바이트.
; 읽는 곳: 뱅크 1 demo_caption_draw_wait(649Fh).
d_tbl_demo_caption_ptr:
    .word d_demo_caption_text_0                     ; 14:8D4B  자막 0: JUMP / SHOT2 키
    .word d_demo_caption_text_1                     ; 14:8D4D  자막 1: F2 무기 바꾸기
    .word d_demo_caption_text_2                     ; 14:8D4F  자막 2: F3 아이템 표시
    .word d_demo_caption_text_3                     ; 14:8D51  자막 3: F4 지역 지도
    .word d_demo_caption_text_4                     ; 14:8D53  자막 4: F5 스테이지 지도

; ---- demo_caption_text_0   원본 14:8D55-8D68h  (원본 파일 1CD55h, 20바이트)
; 데모 자막 0 "JUMP >SHOT2 KEY". 문자 코드는 ASCII 배치와 같다. 자막 다섯 개의 형식이 모두 같다.
; FDh dx dy = 글자를 찍지 않고 X에 dx, Y에 dy를 더한다. FD 08 00은 한 칸 띄기다. FFh = 끝.
; 읽는 루틴: 뱅크 0 draw_text_run_scrolled(4FC8h).
d_demo_caption_text_0:
    .byte $4A,$55,$4D,$50                           ; 14:8D55  "JUMP"
    .byte $FD,$08,$00                               ; 14:8D59  한 칸 띄기
    .byte $3E,$49                                   ; 14:8D5C  [이식] 데모 자막의 키 이름을 패드 버튼으로 바꿨다.
    .byte $FD,$08,$00                               ; 14:8D62  한 칸 띄기
    .byte $4B,$45,$59                               ; 14:8D65  "KEY"
    .byte $FF                                       ; 14:8D68  끝

; ---- demo_caption_text_1   원본 14:8D69-8D7Ch  (원본 파일 1CD69h, 20바이트)
; 데모 자막 1 "F2 >SHOT CHANGE". 무기를 바꾸는 키 설명.
d_demo_caption_text_1:
    .byte $49,$49,$49                               ; 14:8D69  [이식] 데모 자막의 키 이름을 패드 버튼으로 바꿨다.
    .byte $FD,$08,$00                               ; 14:8D6B  한 칸 띄기
    .byte $3E,$53,$48,$4F,$54                       ; 14:8D6E  ">SHOT"
    .byte $FD,$08,$00                               ; 14:8D73  한 칸 띄기
    .byte $43,$48,$41,$4E,$47,$45                   ; 14:8D76  "CHANGE"
    .byte $FF                                       ; 14:8D7C  끝

; ---- demo_caption_text_2   원본 14:8D7D-8D8Eh  (원본 파일 1CD7Dh, 18바이트)
; 데모 자막 2 "F3 >ITEM DISP". 아이템 표시 키 설명.
d_demo_caption_text_2:
    .byte $49,$56                                   ; 14:8D7D  [이식] 데모 자막의 키 이름을 패드 버튼으로 바꿨다.
    .byte $FD,$08,$00                               ; 14:8D7F  한 칸 띄기
    .byte $3E,$49,$54,$45,$4D                       ; 14:8D82  ">ITEM"
    .byte $FD,$08,$00                               ; 14:8D87  한 칸 띄기
    .byte $44,$49,$53,$50                           ; 14:8D8A  "DISP"
    .byte $FF                                       ; 14:8D8E  끝

; ---- demo_caption_text_3   원본 14:8D8F-8D9Fh  (원본 파일 1CD8Fh, 17바이트)
; 데모 자막 3 "F4 >AREA MAP". 지역 지도 키 설명.
d_demo_caption_text_3:
    .byte $56                                       ; 14:8D8F  [이식] 데모 자막의 키 이름을 패드 버튼으로 바꿨다.
    .byte $FD,$08,$00                               ; 14:8D91  한 칸 띄기
    .byte $3E,$41,$52,$45,$41                       ; 14:8D94  ">AREA"
    .byte $FD,$08,$00                               ; 14:8D99  한 칸 띄기
    .byte $4D,$41,$50                               ; 14:8D9C  "MAP"
    .byte $FF                                       ; 14:8D9F  끝

; ---- demo_caption_text_4   원본 14:8DA0-8DB1h  (원본 파일 1CDA0h, 18바이트)
; 데모 자막 4 "F5 >STAGE MAP". 스테이지 지도 키 설명.
d_demo_caption_text_4:
    .byte $56,$49                                   ; 14:8DA0  [이식] 데모 자막의 키 이름을 패드 버튼으로 바꿨다.
    .byte $FD,$08,$00                               ; 14:8DA2  한 칸 띄기
    .byte $3E,$53,$54,$41,$47,$45                   ; 14:8DA5  ">STAGE"
    .byte $FD,$08,$00                               ; 14:8DAB  한 칸 띄기
    .byte $4D,$41,$50                               ; 14:8DAE  "MAP"
    .byte $FF                                       ; 14:8DB1  끝

; ---- tbl_demo_caption_pos_ptr   원본 14:8DB2-8DB7h  (원본 파일 1CDB2h, 6바이트)
; 데모마다 어떤 자막을 어디에 띄울지 적은 목록의 주소 표. 색인 = g_demo_index, 한 항목 2바이트.
; 읽는 곳: 뱅크 1 L_6454(645Ch). demo_start가 g_demo_index를 먼저 늘리므로 재생 순서는 1, 2, 0이다.
d_tbl_demo_caption_pos_ptr:
    .word d_demo_caption_pos_0                      ; 14:8DB2  g_demo_index = 0: 자막 3개
    .word d_demo_caption_pos_1                      ; 14:8DB4  g_demo_index = 1: 자막 1개
    .word d_demo_caption_pos_2                      ; 14:8DB6  g_demo_index = 2: 자막 3개

; ---- demo_caption_pos_1   원본 14:8DB8-8DCCh  (원본 파일 1CDB8h, 21바이트)
; 데모 자막 목록. 한 항목 3바이트 {자막 번호, X, Y}. X, Y는 글자를 쓰기 시작할 화면 좌표다.
; 색인 = g_demo_caption_index. 입력 기록의 FEh를 만날 때마다 1씩 늘므로 항목 수는 기록 안의 FEh 수와 같다.
d_demo_caption_pos_1:
    .byte $00,$50,$60                               ; 14:8DB8  데모 1: 자막 0(점프), X 50h, Y 60h

; d_demo_caption_pos_2 = 원본 14:8DBB
d_demo_caption_pos_2:
    .byte $00,$50,$50                               ; 14:8DBB  데모 2: 자막 0(점프), X 50h, Y 50h
    .byte $01,$50,$70                               ; 14:8DBE  데모 2: 자막 1(F2), X 50h, Y 70h
    .byte $03,$50,$7C                               ; 14:8DC1  데모 2: 자막 3(F4), X 50h, Y 7Ch

; d_demo_caption_pos_0 = 원본 14:8DC4
d_demo_caption_pos_0:
    .byte $00,$50,$78                               ; 14:8DC4  데모 0: 자막 0(점프), X 50h, Y 78h
    .byte $02,$50,$70                               ; 14:8DC7  데모 0: 자막 2(F3), X 50h, Y 70h
    .byte $04,$50,$70                               ; 14:8DCA  데모 0: 자막 4(F5), X 50h, Y 70h

; ---- demo_input_stream_1   원본 14:8DCD-8F19h  (원본 파일 1CDCDh, 333바이트)
; g_demo_index = 1일 때의 데모 입력 기록. 가장 먼저 재생된다. 한 항목 2바이트 {입력, 프레임 수}.
; 입력 값: 80h 미만 = g_input_held에 넣을 방향과 버튼. FEh = 자막 표시. FFh = 데모 끝.
; 80h-FDh = 키 입력. bit2-4가 g_fkey123_pressed(F1-F3), bit0-1이 g_row7_pressed(F4, F5)로 간다.
; 읽는 루틴: 뱅크 1 demo_input_read(63F6h). 위치를 먼저 1 늘리고 읽으므로 처음에는 0번 항목(FFh 01h)을 건너뛴다.
d_demo_input_stream_1:
    .byte $FF,$01,$10,$47,$18,$0E,$10,$32,$11,$12,$10,$0B,$14,$09,$16,$04 ; 14:8DCD  첫 항목 {FFh, 01h}은 건너뜀. 다음 항목부터 {입력, 프레임 수}
    .byte $12,$0C,$14,$14,$10,$0E,$1A,$08,$18,$0B,$10,$11,$14,$11,$15,$08 ; 14:8DDD
    .byte $10,$18,$12,$0C,$10,$19,$11,$05,$18,$1B,$10,$30,$18,$0F,$10,$0E ; 14:8DED
    .byte $14,$10,$15,$05,$11,$05,$19,$01,$18,$17,$10,$0B,$12,$0E,$10,$0C ; 14:8DFD
    .byte $12,$06,$18,$04,$10,$03,$12,$02,$10,$01,$14,$26,$10,$0C,$00,$B5 ; 14:8E0D
    .byte $10,$01,$18,$0F,$19,$02,$11,$07,$14,$0C,$10,$21,$11,$12,$10,$03 ; 14:8E1D
    .byte $18,$04,$10,$0B,$18,$04,$10,$11,$18,$07,$10,$1E,$12,$14,$10,$1C ; 14:8E2D
    .byte $11,$15,$10,$15,$14,$30,$10,$5B,$11,$0D,$10,$0E,$14,$07,$10,$0C ; 14:8E3D
    .byte $12,$02,$10,$05,$12,$0C,$10,$0D,$18,$28,$10,$19,$18,$0C,$10,$23 ; 14:8E4D
    .byte $14,$12,$10,$10,$14,$07,$10,$11,$12,$0E,$10,$01,$12,$0E,$10,$1C ; 14:8E5D
    .byte $18,$08,$10,$12,$14,$0A,$10,$07,$18,$3C,$10,$17,$14,$1D,$10,$0C ; 14:8E6D
    .byte $11,$09,$FE,$01,$31,$08,$11,$0F,$10,$5B,$14,$06,$10,$2D,$18,$0F ; 14:8E7D
    .byte $10,$49,$14,$1E,$10,$28,$14,$02,$10,$12,$14,$03,$10,$12,$18,$03 ; 14:8E8D
    .byte $10,$10,$18,$1C,$10,$35,$14,$0D,$10,$08,$12,$0F,$10,$0D,$18,$07 ; 14:8E9D
    .byte $10,$10,$11,$12,$10,$07,$18,$10,$10,$01,$12,$0B,$10,$15,$12,$0A ; 14:8EAD
    .byte $10,$0C,$14,$11,$10,$65,$18,$04,$10,$4D,$18,$02,$10,$47,$11,$10 ; 14:8EBD
    .byte $10,$0A,$14,$01,$10,$07,$14,$2C,$10,$26,$11,$1D,$10,$07,$14,$08 ; 14:8ECD
    .byte $10,$03,$12,$0B,$10,$03,$18,$08,$10,$09,$11,$0C,$10,$09,$11,$0A ; 14:8EDD
    .byte $10,$19,$14,$11,$16,$02,$12,$12,$10,$02,$14,$0B,$10,$12,$14,$0B ; 14:8EED
    .byte $10,$1D,$12,$14,$18,$19,$10,$1E,$14,$05,$10,$2E,$14,$12,$10,$0D ; 14:8EFD
    .byte $14,$05,$15,$02,$11,$0C,$10,$10,$11,$0F,$10,$11 ; 14:8F0D
    .byte $FF                                       ; 14:8F19

; ---- demo_input_stream_2   원본 14:8F1A-90E6h  (원본 파일 1CF1Ah, 461바이트)
; g_demo_index = 2일 때의 데모 입력 기록. 두 번째로 재생된다. 형식은 demo_input_stream_1과 같다.
; 자막 세 번(FEh)을 띄우고, 뒤의 두 번은 바로 F2(88h)와 F4(81h)를 누른다.
d_demo_input_stream_2:
    .byte $FF,$01,$10,$4A,$11,$17,$FE,$01,$31,$09,$11,$04,$10,$23,$12,$08 ; 14:8F1A  첫 항목 {FFh, 01h}은 건너뜀. FEh = 자막 표시
    .byte $10,$08,$12,$09,$10,$1D,$18,$06,$1A,$06,$12,$0E,$10,$0A,$18,$04 ; 14:8F2A
    .byte $19,$04,$39,$02,$31,$02,$11,$04,$10,$26,$14,$04,$15,$02,$35,$05 ; 14:8F3A
    .byte $15,$04,$14,$06,$16,$01,$12,$16,$10,$0D,$12,$04,$10,$02,$14,$04 ; 14:8F4A
    .byte $16,$01,$12,$05,$10,$07,$14,$05,$10,$0A,$12,$0E,$10,$04,$11,$04 ; 14:8F5A
    .byte $31,$08,$11,$10,$10,$03,$12,$0C,$10,$03,$12,$02,$10,$03,$11,$01 ; 14:8F6A
    .byte $31,$05,$11,$06,$10,$03,$12,$17,$10,$06,$14,$01,$34,$05,$14,$09 ; 14:8F7A
    .byte $10,$19,$12,$03,$1A,$04,$12,$01,$10,$11,$12,$04,$32,$04,$12,$06 ; 14:8F8A
    .byte $10,$10,$11,$07,$31,$06,$11,$12,$15,$0F,$14,$05,$18,$10,$38,$04 ; 14:8F9A
    .byte $18,$0B,$10,$13,$11,$02,$31,$04,$11,$1D,$15,$01,$14,$03,$10,$06 ; 14:8FAA
    .byte $14,$05,$10,$02,$12,$20,$16,$06,$12,$10,$10,$02,$14,$08,$15,$03 ; 14:8FBA
    .byte $11,$07,$15,$02,$14,$09,$10,$09,$11,$01,$15,$01,$11,$04,$19,$01 ; 14:8FCA
    .byte $18,$05,$1A,$0C,$12,$02,$16,$0A,$12,$02,$1A,$04,$12,$04,$10,$03 ; 14:8FDA
    .byte $11,$02,$31,$03,$30,$02,$10,$1B,$14,$35,$15,$02,$35,$04,$15,$02 ; 14:8FEA
    .byte $14,$18,$16,$09,$14,$04,$16,$06,$14,$04,$16,$02,$10,$07,$00,$07 ; 14:8FFA
    .byte $FE,$01,$88,$01,$00,$25,$08,$04,$00,$0A,$08,$03,$00,$0F,$08,$03 ; 14:900A
    .byte $00,$26,$10,$15,$14,$23,$10,$0E,$12,$06,$10,$05,$12,$03,$10,$0E ; 14:901A
    .byte $14,$07,$15,$03,$11,$07,$19,$01,$18,$04,$1A,$01,$12,$0B,$1A,$05 ; 14:902A
    .byte $18,$05,$38,$06,$18,$1C,$39,$05,$19,$17,$18,$0D,$1A,$07,$18,$02 ; 14:903A
    .byte $1A,$04,$18,$09,$1A,$03,$10,$0D,$12,$08,$10,$05,$11,$09,$10,$01 ; 14:904A
    .byte $18,$02,$38,$05,$18,$2B,$1C,$01,$14,$04,$34,$04,$14,$23,$16,$0E ; 14:905A
    .byte $14,$12,$15,$04,$35,$04,$15,$03,$11,$03,$10,$02,$18,$1E,$1A,$04 ; 14:906A
    .byte $12,$08,$16,$02,$14,$02,$10,$01,$11,$02,$15,$01,$35,$06,$15,$0A ; 14:907A
    .byte $11,$08,$10,$02,$18,$02,$10,$04,$19,$07,$39,$03,$19,$04,$18,$06 ; 14:908A
    .byte $10,$13,$11,$02,$15,$06,$11,$05,$15,$02,$14,$08,$16,$02,$36,$03 ; 14:909A
    .byte $16,$01,$12,$15,$18,$03,$10,$07,$18,$04,$1A,$03,$12,$0E,$1A,$03 ; 14:90AA
    .byte $18,$03,$19,$02,$39,$01,$31,$02,$11,$12,$10,$18,$FE,$01,$81,$01 ; 14:90BA
    .byte $10,$02,$00,$8F,$10,$02,$14,$0A,$15,$02,$35,$06,$15,$0C,$11,$03 ; 14:90CA
    .byte $10,$04,$18,$18,$1B,$01,$1A,$33,$12,$03,$02,$01 ; 14:90DA
    .byte $FF                                       ; 14:90E6

; ---- demo_input_stream_0   원본 14:90E7-92EBh  (원본 파일 1D0E7h, 517바이트)
; g_demo_index = 0일 때의 데모 입력 기록. 세 번째로 재생된다. 형식은 demo_input_stream_1과 같다.
; 자막 세 번(FEh)을 띄우고, 뒤의 두 번은 바로 F3(90h)과 F5(82h)를 누른다.
; 항목이 258개인데 읽는 위치(C10Dh)는 8비트다. 255번 다음에 0번으로 돌아가 첫 항목의 FFh를 읽고 끝난다.
; 그래서 마지막 5바이트(92E7h-92EBh, 항목 256과 257, 끝 표시)는 읽히지 않는다.
d_demo_input_stream_0:
    .byte $FF,$01,$10,$0D,$14,$07,$10,$01,$11,$04,$10,$01,$00,$02,$10,$03 ; 14:90E7  첫 항목은 시작 때 건너뛰지만, 위치가 한 바퀴 돌면 이 FFh가 데모를 끝냄
    .byte $00,$02,$10,$02,$00,$01,$02,$01,$12,$03,$02,$02,$12,$03,$02,$01 ; 14:90F7
    .byte $12,$03,$02,$02,$12,$02,$00,$03,$10,$02,$00,$02,$10,$03,$00,$02 ; 14:9107
    .byte $10,$02,$00,$03,$10,$02,$02,$02,$12,$03,$02,$02,$12,$03,$02,$02 ; 14:9117
    .byte $12,$03,$02,$02,$12,$03,$02,$02,$12,$03,$00,$02,$10,$02,$11,$12 ; 14:9127
    .byte $10,$01,$00,$02,$12,$01,$10,$02,$00,$02,$10,$03,$01,$02,$11,$09 ; 14:9137
    .byte $19,$02,$18,$01,$10,$07,$11,$01,$01,$03,$11,$03,$10,$04,$12,$02 ; 14:9147
    .byte $02,$01,$12,$04,$02,$01,$12,$04,$02,$01,$12,$03,$02,$02,$12,$03 ; 14:9157
    .byte $02,$02,$12,$03,$02,$02,$12,$03,$02,$02,$12,$07,$02,$02,$12,$03 ; 14:9167
    .byte $02,$02,$12,$07,$02,$01,$12,$05,$10,$04,$00,$01,$10,$05,$14,$0F ; 14:9177
    .byte $10,$0B,$18,$06,$10,$05,$18,$17,$10,$02,$11,$05,$10,$01,$14,$03 ; 14:9187
    .byte $10,$02,$11,$04,$10,$04,$11,$01,$FE,$01,$31,$05,$11,$33,$15,$06 ; 14:9197
    .byte $14,$04,$10,$06,$12,$06,$10,$01,$18,$08,$1A,$06,$12,$06,$16,$04 ; 14:91A7
    .byte $14,$03,$10,$0A,$14,$0C,$10,$1F,$FE,$01,$90,$01,$10,$31,$00,$8C ; 14:91B7
    .byte $10,$02,$1A,$0D,$12,$02,$10,$12,$14,$02,$10,$25,$14,$0E,$10,$13 ; 14:91C7
    .byte $18,$06,$10,$0E,$1A,$01,$18,$06,$1A,$04,$12,$05,$10,$12,$11,$10 ; 14:91D7
    .byte $10,$1D,$18,$11,$10,$08,$30,$01,$20,$02,$00,$01,$10,$03,$00,$01 ; 14:91E7
    .byte $10,$02,$00,$02,$10,$01,$00,$02,$10,$01,$02,$02,$12,$02,$1A,$03 ; 14:91F7
    .byte $12,$06,$00,$03,$10,$01,$12,$01,$10,$06,$11,$02,$01,$05,$04,$03 ; 14:9207
    .byte $14,$05,$15,$04,$01,$08,$11,$03,$15,$02,$14,$06,$16,$03,$12,$07 ; 14:9217
    .byte $10,$01,$14,$19,$16,$0B,$14,$0B,$15,$01,$11,$12,$10,$17,$11,$07 ; 14:9227
    .byte $10,$02,$14,$13,$10,$01,$11,$03,$10,$09,$18,$02,$10,$0B,$12,$09 ; 14:9237
    .byte $10,$01,$18,$02,$1A,$02,$12,$07,$16,$03,$14,$05,$10,$09,$14,$03 ; 14:9247
    .byte $15,$01,$11,$08,$15,$02,$14,$03,$10,$03,$12,$01,$1A,$05,$12,$0A ; 14:9257
    .byte $1A,$02,$18,$01,$1A,$06,$12,$01,$10,$06,$14,$04,$15,$03,$11,$11 ; 14:9267
    .byte $14,$04,$10,$04,$14,$06,$10,$02,$12,$0F,$1A,$01,$18,$07,$10,$0A ; 14:9277
    .byte $14,$01,$10,$01,$11,$08,$10,$02,$18,$04,$10,$01,$12,$08,$10,$07 ; 14:9287
    .byte $12,$04,$10,$02,$14,$0A,$15,$01,$11,$05,$10,$03,$18,$05,$1A,$04 ; 14:9297
    .byte $18,$0C,$1A,$06,$12,$05,$10,$03,$14,$02,$10,$03,$14,$02,$10,$07 ; 14:92A7
    .byte $14,$0A,$11,$02,$10,$04,$18,$05,$10,$12,$12,$01,$16,$03,$14,$12 ; 14:92B7
    .byte $10,$01,$18,$0D,$10,$1C,$FE,$01,$82,$01,$10,$08,$00,$61,$10,$02 ; 14:92C7
    .byte $11,$0F,$19,$04,$18,$06,$19,$04,$18,$06,$10,$0E,$14,$11,$16,$07 ; 14:92D7
    .byte $12,$0C,$10,$05                           ; 14:92E7
    .byte $FF                                       ; 14:92EB

; ---- 자료   원본 14:92EC-93FFh  (원본 파일 1D2ECh, 276바이트)
; FFh로 채워진 빈 영역 276바이트. 읽는 코드나 표를 찾지 못했다.
    .res 276

; ---- demo_data_ptrs_bank14   원본 1:642C-6431h  (원본 파일 242Ch, 6바이트)
; 데모 입력 자료의 주소 3개(뱅크 14). 색인 = g_demo_index(올린 뒤의 값). demo_stream_get_record가 읽는다.
d_demo_data_ptrs_bank14:
d_demo_ptrs:
    .word d_demo_input_stream_0,d_demo_input_stream_1,d_demo_input_stream_2 ; 1:642C  [이식] 데모 입력 자료의 주소 표를 이 자리에 다시 적었다.

; ---- tbl_area_info   원본 1:6609-6653h  (원본 파일 2609h, 75바이트)
; 지역 25개의 정보. 항목 3바이트: 스테이지, 그룹, 열. 색인 = 지역 번호. area_info_lookup이 읽는다.
; 0~17: 스테이지 1~6 x 열 0~2, 그룹 = 스테이지 - 1. 18~23: 스테이지 1~6의 보스 구역(열 3), 그룹 6, 마지막만 7
; 24번 {0, 0, 0}: 관문 표의 14~17번이 가리키지만, 배치 자료는 관문 0~13만 쓴다. 쓰이는 경로를 찾지 못함
d_tbl_area_info:
    .byte $01,$00,$00                               ; 1:6609  지역 0: 스테이지 1 왼쪽 열
    .byte $01,$00,$01                               ; 1:660C  지역 1: 스테이지 1 가운데 열
    .byte $01,$00,$02                               ; 1:660F  지역 2: 스테이지 1 오른쪽 열
    .byte $02,$01,$00                               ; 1:6612  지역 3: 스테이지 2 왼쪽 열
    .byte $02,$01,$01                               ; 1:6615  지역 4: 스테이지 2 가운데 열
    .byte $02,$01,$02                               ; 1:6618  지역 5: 스테이지 2 오른쪽 열
    .byte $03,$02,$00                               ; 1:661B  지역 6: 스테이지 3 왼쪽 열
    .byte $03,$02,$01                               ; 1:661E  지역 7: 스테이지 3 가운데 열
    .byte $03,$02,$02                               ; 1:6621  [8]
    .byte $04,$03,$00                               ; 1:6624  [9]
    .byte $04,$03,$01                               ; 1:6627  [10]
    .byte $04,$03,$02                               ; 1:662A  [11]
    .byte $05,$04,$00                               ; 1:662D  [12]
    .byte $05,$04,$01                               ; 1:6630  [13]
    .byte $05,$04,$02                               ; 1:6633  [14]
    .byte $06,$05,$00                               ; 1:6636  [15]
    .byte $06,$05,$01                               ; 1:6639  [16]
    .byte $06,$05,$02                               ; 1:663C  [17]
    .byte $01,$06,$03                               ; 1:663F  [18]
    .byte $02,$06,$03                               ; 1:6642  [19]
    .byte $03,$06,$03                               ; 1:6645  [20]
    .byte $04,$06,$03                               ; 1:6648  [21]
    .byte $05,$06,$03                               ; 1:664B  [22]
    .byte $06,$07,$03                               ; 1:664E  [23]
    .byte $00,$00,$00                               ; 1:6651  [24]

; ---- palette_boot_logo   원본 1:66DE-66EDh  (원본 파일 26DEh, 16바이트)
; 부팅 로고의 팔레트. palette_load_list 형식: {색 번호, 0RRR0BBB, 00000GGG}, FFh = 끝
; 색 0과 15는 같은 흰색이다. boot_logo_setup이 읽는다.
d_palette_boot_logo:
    .byte $00,$77,$07                               ; 1:66DE  색 0: 흰색
    .byte $01,$70,$03                               ; 1:66E1  색 1: 주황 (R7 G3 B0)
    .byte $02,$60,$01                               ; 1:66E4  색 2: 빨강 (R6 G1 B0)
    .byte $03,$44,$04                               ; 1:66E7  색 3: 회색 (R4 G4 B4)
    .byte $0F,$77,$07                               ; 1:66EA  색 15: 흰색
    .byte $FF                                       ; 1:66ED  끝

; ---- tbl_score_by_type   원본 1:6A18-6A4Dh  (원본 파일 2A18h, 54바이트)
; 격파 점수표. 워드 27개, 색인 = 타입(00h~1Ah). enemyA_on_hit가 읽어 add_score에 넘긴다.
; 이진값이다. 가장 큰 값은 1Ah의 15, 08h와 15h는 0점이다. 타입 1Bh 이상은 표를 쓰지 않는다.
d_tbl_score_by_type:
    .word $0000                                     ; 1:6A18  타입 00h (없음)
    .word $0001                                     ; 1:6A1A  객체 A 01h(날개 달린 작은 괴물): 100점
    .word $0001                                     ; 1:6A1C  객체 A 02h(괴물 얼굴): 100점
    .word $0002                                     ; 1:6A1E  객체 A 03h(뿔 난 머리): 200점
    .word $000A                                     ; 1:6A20  객체 A 04h(붉은 뿔 악마): 1000점
    .word $0002                                     ; 1:6A22  객체 A 05h(붉은 뿔 머리): 200점
    .word $0002                                     ; 1:6A24  객체 A 06h(웃는 둥근 머리): 200점
    .word $0001                                     ; 1:6A26  객체 A 07h(웅크린 괴물): 100점
    .word $0000                                     ; 1:6A28  객체 A 08h: 0점
    .word $0001                                     ; 1:6A2A  객체 A 09h(작은 도깨비): 100점
    .word $0002                                     ; 1:6A2C  객체 A 0Ah(눈알 머리): 200점
    .word $0002                                     ; 1:6A2E  객체 A 0Bh(눈알 몸통): 200점
    .word $0001                                     ; 1:6A30  객체 A 0Ch(이빨 난 네모 얼굴): 100점
    .word $0001                                     ; 1:6A32  객체 A 0Dh(납작한 것): 100점
    .word $0001                                     ; 1:6A34  객체 A 0Eh(방울 모양 괴물): 100점
    .word $000A                                     ; 1:6A36  객체 A 0Fh(큰 도약 괴물): 1000점
    .word $0002                                     ; 1:6A38  객체 A 10h(땅속 머리): 200점
    .word $0002                                     ; 1:6A3A  객체 A 11h(미로 배회형): 200점
    .word $0001                                     ; 1:6A3C  객체 A 12h(날벌레): 100점
    .word $0001                                     ; 1:6A3E  객체 A 13h(해골): 100점
    .word $0003                                     ; 1:6A40  객체 A 14h(세 갈래 회전체): 300점
    .word $0000                                     ; 1:6A42  객체 A 15h(회색 바위): 0점
    .word $0002                                     ; 1:6A44  객체 A 16h: 200점
    .word $0002                                     ; 1:6A46  객체 A 17h(천을 쓴 형상): 200점
    .word $0005                                     ; 1:6A48  객체 A 18h(붉은 병사): 500점
    .word $000A                                     ; 1:6A4A  객체 A 19h(해골 병사): 1000점
    .word $000F                                     ; 1:6A4C  객체 A 1Ah(마른 인간형): 1500점

; ---- tbl_colors_blink   원본 1:6AB5-6AC0h  (원본 파일 2AB5h, 12바이트)
; 숨길 때 쓰는 색 목록. 0이 12개로 스프라이트 최대 수(12장)와 같다. obj_update_colors가 읽는다.
d_tbl_colors_blink:
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 1:6AB5

; ---- tbl_sprite_shape_1   원본 2:9409-94BEh  (원본 파일 5409h, 182바이트)
; 객체 A와 적 탄의 모양 데이터 포인터 표. 91항목이고 색인은 모양 번호 1~91이다.
; 읽는 코드는 9407h + 2*모양 번호로 계산한다. 9407h는 앞 명령의 피연산자 자리이며 모양 0은 쓰지 않는다.
; 읽는 루틴: sprite_shape_apply(뱅크 1 6B34h). 객체 +10h가 모양 번호이고 bit7은 '적용 끝' 표시이다.
d_tbl_sprite_shape_1:
    .word d_shape_94C3                              ; 2:9409  [1]
    .word d_shape_94C6                              ; 2:940B  [2]
    .word d_shape_94C9                              ; 2:940D  [3]
    .word d_shape_94CC                              ; 2:940F  [4]
    .word d_shape_94C3                              ; 2:9411  [5]
    .word d_shape_94C3                              ; 2:9413  [6]
    .word d_shape_94C6                              ; 2:9415  [7]
    .word d_shape_94CF                              ; 2:9417  [8]
    .word d_shape_94D4                              ; 2:9419  [9]
    .word d_shape_94C3                              ; 2:941B  [10]
    .word d_shape_94C3                              ; 2:941D  [11]
    .word d_shape_94C3                              ; 2:941F  [12]
    .word d_shape_94C6                              ; 2:9421  [13]
    .word d_shape_94C3                              ; 2:9423  [14]
    .word d_shape_94C6                              ; 2:9425  [15]
    .word d_shape_94CF                              ; 2:9427  [16]
    .word d_shape_94D4                              ; 2:9429  [17]
    .word d_shape_94C3                              ; 2:942B  [18]
    .word d_shape_94C6                              ; 2:942D  [19]
    .word d_shape_94C3                              ; 2:942F  [20]
    .word d_shape_94C6                              ; 2:9431  [21]
    .word d_shape_94C3                              ; 2:9433  [22]
    .word d_shape_94C3                              ; 2:9435  [23]
    .word d_shape_94C6                              ; 2:9437  [24]
    .word d_shape_94C9                              ; 2:9439  [25]
    .word d_shape_94C3                              ; 2:943B  [26]
    .word d_shape_94C6                              ; 2:943D  [27]
    .word d_shape_94CF                              ; 2:943F  [28]
    .word d_shape_94D4                              ; 2:9441  [29]
    .word d_shape_94C3                              ; 2:9443  [30]
    .word d_shape_94C6                              ; 2:9445  [31]
    .word d_shape_94C9                              ; 2:9447  [32]
    .word d_shape_94CC                              ; 2:9449  [33]
    .word d_shape_94C3                              ; 2:944B  [34]
    .word d_shape_94C6                              ; 2:944D  [35]
    .word d_shape_94C3                              ; 2:944F  [36]
    .word d_shape_94C6                              ; 2:9451  [37]
    .word d_shape_94C3                              ; 2:9453  [38]
    .word d_shape_94C6                              ; 2:9455  [39]
    .word d_shape_94C3                              ; 2:9457  [40]
    .word d_shape_94C6                              ; 2:9459  [41]
    .word d_shape_94C3                              ; 2:945B  [42]
    .word d_shape_94C6                              ; 2:945D  [43]
    .word d_shape_94C3                              ; 2:945F  [44]
    .word d_shape_94C6                              ; 2:9461  [45]
    .word d_shape_94D9                              ; 2:9463  [46]
    .word d_shape_94E2                              ; 2:9465  [47]
    .word d_shape_94EB                              ; 2:9467  [48]
    .word d_shape_9517                              ; 2:9469  [49]
    .word d_shape_9533                              ; 2:946B  [50]
    .word d_shape_94D9                              ; 2:946D  [51]
    .word d_shape_94E2                              ; 2:946F  [52]
    .word d_shape_94EB                              ; 2:9471  [53]
    .word d_shape_94F4                              ; 2:9473  [54]
    .word d_shape_954F                              ; 2:9475  [55]
    .word d_shape_94FD                              ; 2:9477  [56]
    .word d_shape_950A                              ; 2:9479  [57]
    .word d_shape_94FD                              ; 2:947B  [58]
    .word d_shape_950A                              ; 2:947D  [59]
    .word d_shape_954F                              ; 2:947F  [60]
    .word d_shape_9553                              ; 2:9481  [61]
    .word d_shape_94CF                              ; 2:9483  [62]
    .word d_shape_94C3                              ; 2:9485  [63]
    .word d_shape_94C3                              ; 2:9487  [64]
    .word d_shape_94C3                              ; 2:9489  [65]
    .word d_shape_94C3                              ; 2:948B  [66]
    .word d_shape_94BF                              ; 2:948D  [67]
    .word d_shape_94C1                              ; 2:948F  [68]
    .word d_shape_94BF                              ; 2:9491  [69]
    .word d_shape_94C1                              ; 2:9493  [70]
    .word d_shape_9555                              ; 2:9495  [71]
    .word d_shape_9558                              ; 2:9497  [72]
    .word d_shape_955B                              ; 2:9499  [73]
    .word d_shape_955E                              ; 2:949B  [74]
    .word d_shape_94C3                              ; 2:949D  [75]
    .word d_shape_94C6                              ; 2:949F  [76]
    .word d_shape_94BF                              ; 2:94A1  [77]
    .word d_shape_94C1                              ; 2:94A3  [78]
    .word d_shape_9561                              ; 2:94A5  [79]
    .word d_shape_9564                              ; 2:94A7  [80]
    .word d_shape_9567                              ; 2:94A9  [81]
    .word d_shape_9569                              ; 2:94AB  [82]
    .word d_shape_956E                              ; 2:94AD  [83]
    .word d_shape_9575                              ; 2:94AF  [84]
    .word d_shape_94C3                              ; 2:94B1  [85]
    .word d_shape_94CF                              ; 2:94B3  [86]
    .word d_shape_94D4                              ; 2:94B5  [87]
    .word d_shape_94CF                              ; 2:94B7  [88]
    .word d_shape_94D4                              ; 2:94B9  [89]
    .word d_shape_94CF                              ; 2:94BB  [90]
    .word d_shape_94D4                              ; 2:94BD  [91]

; ---- shape_94BF   원본 2:94BF-9576h  (원본 파일 54BFh, 184바이트)
; 모양 데이터. 첫 바이트가 형식이고 뒤에 스프라이트마다의 내용이 온다. 읽는 루틴: sprite_shape_apply.
; 형식 80h = 16x32, 81h = 16x16, 82h = 32x32, 83h = 32x48: 미리 정한 배치를 쓰고 패턴 번호만 한 바이트씩 둔다.
; 그 밖의 값(여기서는 84h): 스프라이트마다 {dy, dx, 패턴} 3바이트를 둔다.
; 스프라이트 수는 객체 쪽(+20h)에서 온다. 자료에 길이가 없어 이웃 모양과 겹쳐 읽힐 수 있다.
d_shape_94BF:
    .byte $81,$00                                   ; 2:94BF

; d_shape_94C1 = 원본 2:94C1
d_shape_94C1:
    .byte $81,$04                                   ; 2:94C1

; d_shape_94C3 = 원본 2:94C3
d_shape_94C3:
    .byte $81,$00,$04                               ; 2:94C3

; d_shape_94C6 = 원본 2:94C6
d_shape_94C6:
    .byte $81,$08,$0C                               ; 2:94C6

; d_shape_94C9 = 원본 2:94C9
d_shape_94C9:
    .byte $81,$10,$14                               ; 2:94C9

; d_shape_94CC = 원본 2:94CC
d_shape_94CC:
    .byte $81,$18,$1C                               ; 2:94CC

; d_shape_94CF = 원본 2:94CF
d_shape_94CF:
    .byte $80,$00,$04,$08,$0C                       ; 2:94CF

; d_shape_94D4 = 원본 2:94D4
d_shape_94D4:
    .byte $80,$10,$14,$18,$1C                       ; 2:94D4

; d_shape_94D9 = 원본 2:94D9
d_shape_94D9:
    .byte $82,$00,$04,$08,$0C,$10,$14,$18,$1C       ; 2:94D9

; d_shape_94E2 = 원본 2:94E2
d_shape_94E2:
    .byte $82,$20,$24,$28,$2C,$30,$34,$38,$3C       ; 2:94E2

; d_shape_94EB = 원본 2:94EB
d_shape_94EB:
    .byte $82,$40,$44,$48,$4C,$50,$54,$58,$5C       ; 2:94EB

; d_shape_94F4 = 원본 2:94F4
d_shape_94F4:
    .byte $82,$60,$64,$68,$6C,$70,$74,$78,$7C       ; 2:94F4

; d_shape_94FD = 원본 2:94FD
d_shape_94FD:
    .byte $83,$00,$04,$08,$0C,$10,$14,$18,$1C       ; 2:94FD
    .byte $20,$24,$28,$2C                           ; 2:9506

; d_shape_950A = 원본 2:950A
d_shape_950A:
    .byte $83,$30,$34,$38,$3C,$40,$44,$48,$4C       ; 2:950A
    .byte $50,$54,$58,$5C                           ; 2:9513

; d_shape_9517 = 원본 2:9517
d_shape_9517:
    .byte $84,$E1,$F0,$00,$E1,$F0,$04,$F1,$F0       ; 2:9517
    .byte $08,$F1,$F0,$0C,$E1,$00,$10,$E1,$00       ; 2:9520
    .byte $14,$F1,$00,$18,$F1,$00,$1C,$00,$F8       ; 2:9529
    .byte $40                                       ; 2:9532

; d_shape_9533 = 원본 2:9533
d_shape_9533:
    .byte $84,$E1,$F0,$20,$E1,$F0,$24,$F1,$F0       ; 2:9533
    .byte $28,$F1,$F0,$2C,$E1,$00,$30,$E1,$00       ; 2:953C
    .byte $34,$F1,$00,$38,$F1,$00,$3C,$00,$F8       ; 2:9545
    .byte $40                                       ; 2:954E

; d_shape_954F = 원본 2:954F
d_shape_954F:
    .byte $84,$F8,$F8,$48                           ; 2:954F

; d_shape_9553 = 원본 2:9553
d_shape_9553:
    .byte $81,$FC                                   ; 2:9553

; d_shape_9555 = 원본 2:9555
d_shape_9555:
    .byte $81,$28,$2C                               ; 2:9555

; d_shape_9558 = 원본 2:9558
d_shape_9558:
    .byte $81,$30,$34                               ; 2:9558

; d_shape_955B = 원본 2:955B
d_shape_955B:
    .byte $81,$38,$3C                               ; 2:955B

; d_shape_955E = 원본 2:955E
d_shape_955E:
    .byte $81,$40,$44                               ; 2:955E

; d_shape_9561 = 원본 2:9561
d_shape_9561:
    .byte $81,$18,$1C                               ; 2:9561

; d_shape_9564 = 원본 2:9564
d_shape_9564:
    .byte $81,$20,$24                               ; 2:9564

; d_shape_9567 = 원본 2:9567
d_shape_9567:
    .byte $81,$4C                                   ; 2:9567

; d_shape_9569 = 원본 2:9569
d_shape_9569:
    .byte $80,$00,$04,$08,$0C                       ; 2:9569

; d_shape_956E = 원본 2:956E
d_shape_956E:
    .byte $84,$F1,$F8,$10,$E0,$B8,$10               ; 2:956E

; d_shape_9575 = 원본 2:9575
d_shape_9575:
    .byte $81,$14                                   ; 2:9575

; ---- spr_preset_80_16x32   원본 1:6B9D-6BD0h  (원본 파일 2B9Dh, 52바이트)
; 정해진 배치 네 가지의 {dy, dx} 표. sprite_shape_apply가 형식 80h~83h에서 읽는다.
; 16x16 스프라이트를 같은 자리에 두 장씩 겹쳐 색을 늘리므로 같은 쌍이 두 번씩 나온다.
; 80h: 4장(16x32), 81h: 2장(16x16), 82h: 8장(32x32), 83h: 12장(32x48). 기준점은 아래쪽 가운데이다.
d_spr_preset_80_16x32:
    .byte $E1,$F8,$E1,$F8,$F1,$F8,$F1,$F8           ; 1:6B9D

; d_spr_preset_81_16x16 = 원본 1:6BA5
d_spr_preset_81_16x16:
    .byte $F1,$F8,$F1,$F8                           ; 1:6BA5

; d_spr_preset_82_32x32 = 원본 1:6BA9
d_spr_preset_82_32x32:
    .byte $E1,$F0,$E1,$F0,$F1,$F0,$F1,$F0           ; 1:6BA9
    .byte $E1,$00,$E1,$00,$F1,$00,$F1,$00           ; 1:6BB1

; d_spr_preset_83_32x48 = 원본 1:6BB9
d_spr_preset_83_32x48:
    .byte $D1,$F0,$D1,$F0,$E1,$F0,$E1,$F0           ; 1:6BB9
    .byte $F1,$F0,$F1,$F0,$D1,$00,$D1,$00           ; 1:6BC1
    .byte $E1,$00,$E1,$00,$F1,$00,$F1,$00           ; 1:6BC9

; ---- tbl_atan   원본 1:7A0F-7A8Eh  (원본 파일 3A0Fh, 128바이트)
; 각도 표와 사인 표.
; tbl_atan: 8×8. 색인 = (|dy|/32) × 8 + (|dx|/32), 값 = 1사분면 각도(0 수평 ~ 40h 수직, 20h = 45도).
;   calc_aim_angle_to_point가 읽는다.
; tbl_sine(7A4Fh): 4분의 1 바퀴를 64단계로 나눈 사인값(00h~FFh).
;   aim_velocity_from_angle과 뱅크 3 sine_quarter_lookup(A432h)이 읽는다.
d_tbl_atan:
    .byte $20,$08,$04,$03,$02,$02,$01,$01           ; 1:7A0F  |dy| 0~31, 왼쪽부터 |dx| 0~31, 32~63, ...
    .byte $38,$20,$15,$0F,$0C,$09,$08,$07           ; 1:7A17  |dy| 32~63
    .byte $3B,$2B,$20,$19,$14,$10,$0E,$0C           ; 1:7A1F  |dy| 64~95
    .byte $3D,$31,$27,$20,$1A,$16,$13,$11           ; 1:7A27  |dy| 96~127
    .byte $3D,$34,$2C,$25,$20,$1C,$18,$15           ; 1:7A2F  |dy| 128~159
    .byte $3E,$36,$2F,$29,$24,$20,$1C,$19           ; 1:7A37  |dy| 160~191
    .byte $3E,$38,$32,$2C,$28,$23,$20,$1D           ; 1:7A3F  |dy| 192~223
    .byte $3E,$39,$34,$2F,$2A,$26,$23,$20           ; 1:7A47  |dy| 224~255

; d_tbl_sine = 원본 1:7A4F
d_tbl_sine:
    .byte $00,$06,$0C,$12,$19,$1F,$26,$2C           ; 1:7A4F
    .byte $32,$38,$3E,$44,$4A,$50,$56,$5C           ; 1:7A57
    .byte $62,$68,$6D,$73,$79,$7E,$84,$89           ; 1:7A5F
    .byte $8E,$93,$99,$9E,$A2,$A7,$AC,$B1           ; 1:7A67
    .byte $B5,$B9,$BE,$C2,$C6,$CA,$CE,$D1           ; 1:7A6F
    .byte $D5,$D8,$DC,$DF,$E2,$E5,$E7,$EA           ; 1:7A77
    .byte $ED,$EF,$F1,$F3,$F5,$F7,$F8,$FA           ; 1:7A7F
    .byte $FB,$FC,$FD,$FE,$FE,$FF,$FF,$FF           ; 1:7A87

; ---- tbl_item_limit   원본 1:7F79-7FA0h  (원본 파일 3F79h, 40바이트)
; 아이템 번호별 보유 한도 40바이트. 색인 = 번호(0번은 안 씀). item_check_limit이 읽는다.
; 01h 신발 3, 02h 붉은 잎 FFh, 03h 항아리 FFh, 04h 사격 단계 3, 05h 호리병 FFh, 06h 큰 깃털 C8h, 07h 미사용 3,
; 08h 깃털 C8h, 09h 장비 유지 5, 0Ah 지역 지도 6, 0Bh 스테이지 지도 6, 0Ch 미사용 1, 0Dh 모래시계 FFh, 0Eh 나침반 1.
; 0Fh~27h(영목, 마음의 구슬)는 모두 1이다.
; 표는 번호 27h에서 끝난다. 28h(마음의 구슬 充)는 표 밖, 곧 바로 뒤 item_fx_04_shot_power의 첫 바이트 CDh를
; 한도로 읽는다. 숨은 아이템은 보유 수가 0일 때만 나오므로 드러나는 차이는 없는 것으로 보인다(추정).
; 실제로 쓰이는 것이 확인된 가장 큰 번호는 28h다.
d_tbl_item_limit:
    .byte $01,$03,$FF,$FF,$03,$FF,$C8,$03,$C8,$05,$06,$06,$01,$FF,$01,$01 ; 1:7F79  번호 00h~0Fh
    .byte $01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01 ; 1:7F89  번호 10h~1Fh
    .byte $01,$01,$01,$01,$01,$01,$01,$01           ; 1:7F99  번호 20h~27h
    .byte $CD   ; 원본이 표 밖에서 읽는 코드 바이트

; ---- tbl_area_map_layout_ptr   원본 2:8312-831Dh  (원본 파일 4312h, 12바이트)
; 지역 지도의 타일맵 주소 표 (워드 6개, 색인 = 스테이지-1). 뱅크 9의 7x12타일 자료를 가리킨다.
d_tbl_area_map_layout_ptr:
    .word d_tilemap_area_map_1                      ; 2:8312
    .word d_tilemap_area_map_2                      ; 2:8314
    .word d_tilemap_area_map_3                      ; 2:8316
    .word d_tilemap_area_map_4                      ; 2:8318
    .word d_tilemap_area_map_5                      ; 2:831A
    .word d_tilemap_area_map_6                      ; 2:831C

; ---- tbl_stage_map_node_ptr   원본 2:841E-8429h  (원본 파일 441Eh, 12바이트)
; 스테이지 지도의 칸 기록 주소 표 (워드 6개, 색인 = 스테이지-1).
; 읽는 루틴: stage_map_draw_nodes, stage_map_walk_nodes_nodraw, stage_map_toggle_cursor.
d_tbl_stage_map_node_ptr:
    .word d_stage_map_node_1                        ; 2:841E
    .word d_stage_map_node_2                        ; 2:8420
    .word d_stage_map_node_3                        ; 2:8422
    .word d_stage_map_node_4                        ; 2:8424
    .word d_stage_map_node_5                        ; 2:8426
    .word d_stage_map_node_6                        ; 2:8428

; ---- stage_map_node_1   원본 2:842A-842Eh  (원본 파일 442Ah, 5바이트)
; 칸 1의 기록: {Y, X, 타일맵 주소(뱅크 9), 그림 칸 번호}. 읽는 루틴: stage_map_read_node_record.
; 여섯 칸은 위 줄에 1, 2, 3, 아래 줄에 6, 5, 4 순서로 놓여 시계 방향으로 이어진다.
d_stage_map_node_1:
    .byte $00,$00                                   ; 2:842A  Y = 0, X = 0 (위 왼쪽)
    .word d_tilemap_stage_node_1                    ; 2:842C
    .byte $08                                       ; 2:842E  그림 칸 번호

; ---- stage_map_node_2   원본 2:842F-8433h  (원본 파일 442Fh, 5바이트)
; 칸 2의 기록. 형식은 칸 1과 같다.
d_stage_map_node_2:
    .byte $00,$30                                   ; 2:842F  Y = 0, X = 30h (위 가운데)
    .word d_tilemap_stage_node_2                    ; 2:8431
    .byte $09                                       ; 2:8433  그림 칸 번호

; ---- stage_map_node_3   원본 2:8434-8438h  (원본 파일 4434h, 5바이트)
; 칸 3의 기록. 형식은 칸 1과 같다.
d_stage_map_node_3:
    .byte $00,$60                                   ; 2:8434  Y = 0, X = 60h (위 오른쪽)
    .word d_tilemap_stage_node_3                    ; 2:8436
    .byte $0A                                       ; 2:8438  그림 칸 번호

; ---- stage_map_node_4   원본 2:8439-843Dh  (원본 파일 4439h, 5바이트)
; 칸 4의 기록. 형식은 칸 1과 같다.
d_stage_map_node_4:
    .byte $30,$60                                   ; 2:8439  Y = 30h, X = 60h (아래 오른쪽)
    .word d_tilemap_stage_node_4                    ; 2:843B
    .byte $0D                                       ; 2:843D  그림 칸 번호

; ---- stage_map_node_5   원본 2:843E-8442h  (원본 파일 443Eh, 5바이트)
; 칸 5의 기록. 형식은 칸 1과 같다.
d_stage_map_node_5:
    .byte $30,$30                                   ; 2:843E  Y = 30h, X = 30h (아래 가운데)
    .word d_tilemap_stage_node_5                    ; 2:8440
    .byte $0C                                       ; 2:8442  그림 칸 번호

; ---- stage_map_node_6   원본 2:8443-8447h  (원본 파일 4443h, 5바이트)
; 칸 6의 기록. 형식은 칸 1과 같다.
d_stage_map_node_6:
    .byte $30,$00                                   ; 2:8443  Y = 30h, X = 0 (아래 왼쪽)
    .word d_tilemap_stage_node_6                    ; 2:8445
    .byte $0B                                       ; 2:8447  그림 칸 번호

; ---- tbl_ending_star_init   원본 6:B115-B124h  (원본 파일 D115h, 16바이트)
; 비행 장면의 별 8개의 처음 위치. {y, x} 2바이트씩.
d_tbl_ending_star_init:
    .byte $20,$80,$40,$50                           ; 6:B115
    .byte $50,$B0,$60,$A0                           ; 6:B119
    .byte $70,$60,$90,$C0                           ; 6:B11D
    .byte $A0,$C0,$B0,$40                           ; 6:B121

; ---- tbl_objB09_pattern   원본 6:B30D-B314h  (원본 파일 D30Dh, 8바이트)
; 불사조 그림의 원본 x 표. 워드의 두 바이트가 위·아래 절반의 x이며 값이 같다.
; 그림 3장(0, 40h, 80h)을 가운데 그림을 거쳐 오가게 한다.
d_tbl_objB09_pattern:
    .word $0000                                     ; 6:B30D  첫째 그림
    .word $4040                                     ; 6:B30F  둘째 그림
    .word $8080                                     ; 6:B311  셋째 그림
    .word $4040                                     ; 6:B313  둘째 그림

; ---- tbl_ending_twinkle_init   원본 6:B376-B389h  (원본 파일 D376h, 20바이트)
; 둘째 장면의 별 10개의 위치. {y, x} 2바이트씩.
d_tbl_ending_twinkle_init:
    .byte $60,$20,$40,$28                           ; 6:B376
    .byte $20,$30,$70,$34                           ; 6:B37A
    .byte $10,$50,$20,$70                           ; 6:B37E
    .byte $10,$A0,$30,$C8                           ; 6:B382
    .byte $50,$D8,$78,$D0                           ; 6:B386

; ---- text_b06_B3EC   원본 6:B3EC-B3F6h  (원본 파일 D3ECh, 11바이트)
; 암호 창의 제목 「PASSWORD」. 형식: x, y, 글자들, FFh.
d_text_b06_B3EC:
    .byte $50,$28                                   ; 6:B3EC  x=50h, y=28h
    .byte $50,$41,$53,$53,$57,$4F,$52,$44           ; 6:B3EE
    .byte $FF                                       ; 6:B3F6  끝

; ---- text_b06_B3F7   원본 6:B3F7-B40Eh  (원본 파일 D3F7h, 24바이트)
; 암호 창의 안내 「ENTRY>PUSH HOME KEY」(HOME 키를 누르면 입력). 0은 8x8을 색 FFh로 채우는 빈칸.
; 좌표를 뺀 text_b06_B3F9부터는 21칸이며, 암호 21글자를 지울 때 길이를 맞추는 데도 쓴다.
d_text_b06_B3F7:
    .byte $38,$48                                   ; 6:B3F7  x=38h, y=48h

; d_text_b06_B3F9 = 원본 6:B3F9
d_text_b06_B3F9:
    .byte $45,$4E,$54,$52,$59,$3E,$50,$55,$53,$48,$00,$53,$45,$4C,$45,$43 ; 6:B3F9  [이식] 안내 글의 키 이름을 패드 버튼으로 바꿨다.
    .byte $54,$00,$4B,$45,$59,$FF

; ---- text_b06_B840   원본 6:B840-B849h  (원본 파일 D840h, 10바이트)
; 글: CORRECT. 앞 2바이트는 화면 좌표(x, y), 그 뒤는 문자 코드, FFh 끝.
; 글 안에서 FEh x y는 위치 이동, FDh dx dy는 상대 이동이다. 읽는 곳: password_show_correct.
d_text_b06_B840:
    .byte $50,$28                                   ; 6:B840  x = 50h, y = 28h
    .byte $43,$4F,$52,$52,$45,$43,$54               ; 6:B842  "CORRECT"
    .byte $FF                                       ; 6:B849  끝

; ---- text_b06_B84A   원본 6:B84A-B851h  (원본 파일 D84Ah, 8바이트)
; 글: WRONG. 형식은 위와 같다(x, y, 문자 코드, FFh 끝). 읽는 곳: password_check(B82Dh).
d_text_b06_B84A:
    .byte $50,$28                                   ; 6:B84A  x = 50h, y = 28h
    .byte $57,$52,$4F,$4E,$47                       ; 6:B84C  "WRONG"
    .byte $FF                                       ; 6:B851  끝

; 암호의 글자를 섞는 표. 원본은 뱅크 0의 코드 5000h~5033h를 그대로 표로 읽으므로 그 52바이트를 떼어 두었다
d_pw_key:
    .byte $CD,$F2,$51,$18,$10,$3A,$85,$C3,$83,$5F,$EB,$3E,$FF,$16,$00,$01
    .byte $08,$08,$CD,$7E,$52,$D1,$E1,$C1,$C9,$F5,$CD,$A3,$4F,$CD,$95,$50
    .byte $F1,$10,$F6,$C9,$C5,$E5,$D5,$CD,$7B,$50,$01,$08,$08,$3A,$38,$C1
    .byte $CD,$47,$4E,$D1

.ifdef KOREAN                       ; 한글판
; 한글판 낱말 0 (코드 C0h): "의 영목을 / 손에 넣어야 합니다."
d_KRW0:
    .byte $35,$2B,$42,$43,$37,$7F,$44,$45,$2B,$46,$47,$48,$2B,$49,$4A,$4B
    .byte $4C,$2B,$2B,$2B,$2B,$2B,$2B,$FF

; 한글판 낱말 1 (코드 C1h): "아왕이여,"
d_KRW1:
    .byte $30,$31,$32,$33,$34,$2B,$FF

; 한글판 낱말 2 (코드 C2h): "의 문을 지나려면"
d_KRW2:
    .byte $35,$2B,$36,$37,$2B,$38,$39,$3A,$3B,$7F,$FF

; 한글판 낱말 3 (코드 C3h): "[鬼]를 쓰러뜨리고"
d_KRW3:
    .byte $9B,$3C,$2B,$3D,$3E,$3F,$40,$41,$2B,$FF

; 한글판 낱말 4 (코드 C4h): "가세요."
d_KRW4:
    .byte $4D,$5A,$5B,$4C,$2B,$2B,$2B,$2B,$2B,$2B,$2B,$FF

; 한글판 낱말 5 (코드 C5h): "의 영목을 가졌다면 / 이"
d_KRW5:
    .byte $35,$2B,$42,$43,$37,$2B,$4D,$4E,$4B,$3B,$7F,$32,$2B,$FF

; 한글판 낱말 6 (코드 C6h): "에서 왼쪽으로 / 돌아 들어가세요."
d_KRW6:
    .byte $45,$53,$2B,$54,$55,$56,$57,$7F,$58,$30,$2B,$59,$47,$C4,$FF

; 한글판 낱말 7 (코드 C7h): ""
d_KRW7:
    .byte $2B,$2B,$2B,$FF

; 한글판 낱말 8 (코드 C8h): "니다. 자,"
d_KRW8:
    .byte $4A,$4B,$4C,$2B,$60,$34,$2B,$FF

; 한글판 낱말 9 (코드 C9h): "필요합니다. 자, 가세요."
d_KRW9:
    .byte $7F,$5F,$5B,$49,$C8,$C4,$FF

.endif
; ---- password_keyword_ptrs   원본 6:B8A0-B8C1h  (원본 파일 D8A0h, 34바이트)
; 키워드 문자열의 주소표. 워드 17개, 색인 = 키워드 번호 0~16. 읽는 곳: password_try_keyword.
; 각 문자열은 00h로 끝나고, 바로 뒤에 그 키워드의 효과 코드가 붙어 있다.
d_password_keyword_ptrs:
    .word d_keyword_00                              ; 6:B8A0  [0] KINOOOIHITODANE: 영목 전부
    .word d_keyword_01                              ; 6:B8A2  [1] HANEYOKAGAYAKE: 구입용 자원이 모두 큰 것
    .word d_keyword_02                              ; 6:B8A4  [2] ULTRABOX: 장비 유지 9
    .word d_keyword_03                              ; 6:B8A6  [3] TURBO: 이동 속도 3단계
    .word d_keyword_04                              ; 6:B8A8  [4] METALSLAVE: 구입용 자원 200
    .word d_keyword_05                              ; 6:B8AA  [5] HOIHOIHOINOHOI: 스테이지 이동권 9
    .word d_keyword_06                              ; 6:B8AC  [6] FULLITEMDAYOON: 아이템 01h~0Fh 칸을 1로
    .word d_keyword_07                              ; 6:B8AE  [7] GAOOOOOOOOOOH: 잔기 +10
    .word d_keyword_08                              ; 6:B8B0  [8]
    .word d_keyword_09                              ; 6:B8B2  [9]
    .word d_keyword_10                              ; 6:B8B4  [10]
    .word d_keyword_11                              ; 6:B8B6  [11]
    .word d_keyword_12                              ; 6:B8B8  [12]
    .word d_keyword_13                              ; 6:B8BA  [13]
    .word d_keyword_14                              ; 6:B8BC  [14]
    .word d_keyword_15                              ; 6:B8BE  [15]
    .word d_keyword_16                              ; 6:B8C0  [16]

; ---- keyword_16   원본 6:B8C2-B8CBh  (원본 파일 D8C2h, 10바이트)
; 키워드 16번 "SUPERBALL"(00h 끝). 뒤의 코드가 효과다.
; 효과: 마음의 구슬 5개(아이템 24h~28h)를 모두 가진 것으로 한다.
d_keyword_16:
    .byte $53,$55,$50,$45,$52,$42,$41,$4C,$4C,$00   ; 6:B8C2  "SUPERBALL"

; ---- text_b06_BA87   원본 6:BA87-BA99h  (원본 파일 DA87h, 19바이트)
; 글: ITEM INFORMATION(낱말 사이는 40h). 앞 2바이트는 화면 좌표(x, y), 그 뒤는 문자 코드, FFh 끝.
; 읽는 곳: item_info_screen_update(BA70h).
d_text_b06_BA87:
    .byte $40,$28                                   ; 6:BA87  x = 40h, y = 28h
    .byte $49,$54,$45,$4D,$40,$49,$4E,$46,$4F,$52,$4D,$41,$54,$49,$4F,$4E ; 6:BA89  "ITEM INFORMATION"
    .byte $FF                                       ; 6:BA99  끝

; ---- tbl_item_info_pos   원본 6:BB11-BB68h  (원본 파일 DB11h, 88바이트)
; 아이템 정보 화면의 그림 위치. {y, x} 2바이트씩 44개, 색인 = 아이템 번호 - 1. 앞의 41개만 읽는다.
; x = 00h는 표시하지 않음, x의 bit0 = 1은 개수 없이 그림만 그림을 뜻한다. 읽는 곳: item_info_draw_one_item.
; 개수도 쓰는 것: 01h, 04h, 09h, 0Ah, 0Bh. 그림만: 0Eh, 10h~20h(영목), 24h~28h(구슬).
d_tbl_item_info_pos:
    .byte $38,$1A,$38,$00,$23,$00,$38,$5A           ; 6:BB11  아이템 01h~04h (01h와 04h만 표시)
    .byte $23,$00,$38,$00,$38,$00,$38,$00           ; 6:BB19  아이템 05h~08h (모두 표시하지 않음)
    .byte $4D,$1A,$4D,$42,$4D,$6A,$4D,$00           ; 6:BB21  아이템 09h~0Ch (0Ch는 표시하지 않음)
    .byte $38,$00,$38,$43,$23,$00,$38,$83           ; 6:BB29  아이템 0Dh~10h (0Eh와 10h만 표시)
    .byte $38,$93,$38,$A3,$38,$B3,$38,$C3           ; 6:BB31  아이템 11h~14h
    .byte $38,$D3,$62,$83,$62,$93,$62,$A3           ; 6:BB39  아이템 15h~18h
    .byte $62,$B3,$62,$C3,$62,$D3,$4D,$93           ; 6:BB41  아이템 19h~1Ch
    .byte $4D,$A3,$4D,$B3,$4D,$C3,$4D,$D3           ; 6:BB49  아이템 1Dh~20h
    .byte $4D,$00,$4D,$00,$4D,$00,$62,$23           ; 6:BB51
    .byte $62,$33,$62,$43,$62,$53,$62,$63           ; 6:BB59
    .byte $62,$00,$62,$00,$62,$00,$62,$00           ; 6:BB61

; ---- tbl_item_icon   원본 1:7B97-7BB0h  (원본 파일 3B97h, 26바이트)
; 아이템 번호 10h~29h의 한자 그림 번호 26개. 색인 = 번호 - 10h. 위 7B8Eh가 읽는다.
; 바탕은 나무판(영목) 또는 흰 구슬(こころのたま, 마음의 구슬)이다.
;   10h~15h 斬凶邪狂武怒: 보스 구역 입구            16h~1Bh 刃亡如月行死: 객체 B 종류 2의 문
;   1Ch~21h 天空水明充鬼: 보스가 주는 영목            24h~28h 天空水明充: 마음의 구슬(怒鬼와 싸우려면 모두 필요)
; 22h, 23h, 29h의 값은 0이다.
d_tbl_item_icon:
    .byte $08,$09,$0A,$0B,$0C,$0D,$10,$11,$12,$13,$14,$15,$16,$17,$18,$19 ; 1:7B97  번호 10h~1Fh
    .byte $1A,$1B,$00,$00,$16,$17,$18,$19,$1A,$00   ; 1:7BA7  번호 20h~29h

; ---- tilemap_message_window   원본 6:BD3E-BD9Dh  (원본 파일 DD3Eh, 96바이트)
; 메시지 창 위쪽 그림의 타일 배치. 가로 16칸 x 세로 6칸, 0은 빈칸.
; 읽는 곳: message_screen_update(BB9Fh). copy_tile_rect_to_buffer_ea00으로 EA00h 버퍼에 옮긴다.
d_tilemap_message_window:
    .byte $00,$00,$00,$00,$00,$00,$00,$01,$02,$03,$04,$05,$06,$07,$08,$09 ; 6:BD3E  1행
    .byte $0A,$0B,$00,$00,$00,$00,$0C,$0D,$0E,$0F,$10,$11,$12,$00,$13,$14 ; 6:BD4E  2행
    .byte $15,$16,$17,$18,$00,$19,$1A,$1B,$1C,$1D,$1E,$1F,$20,$21,$22,$23 ; 6:BD5E  3행
    .byte $00,$45,$24,$25,$26,$27,$28,$29,$2A,$2B,$2C,$2D,$2E,$2F,$30,$00 ; 6:BD6E  4행
    .byte $00,$46,$31,$32,$33,$34,$35,$36,$37,$38,$39,$3A,$3B,$3C,$3D,$00 ; 6:BD7E  5행
    .byte $00,$00,$00,$00,$00,$00,$00,$3E,$3F,$40,$41,$42,$43,$44,$00,$00 ; 6:BD8E  6행

; ---- tbl_dictionary_ptr   원본 6:BD9E-BDC3h  (원본 파일 DD9Eh, 38바이트)
; 메시지에 쓰는 낱말의 주소표. 워드 19개, 색인 = 낱말 코드 - C0h. 읽는 곳: text_expand_dictionary_word.
; 글자 코드: 30h부터 あいうえお 순서의 히라가나, 62h 탁점, 64h 쉼표, 65h 마침표. 탁점은 한 칸을 따로 쓴다.
d_tbl_dictionary_ptr:
.ifdef KOREAN                       ; 한글판
    .word d_KRW0,d_KRW1,d_KRW2,d_KRW3,d_KRW4,d_KRW5,d_KRW6,d_KRW7,d_KRW8,d_KRW9 ; 6:BD9E  [이식] 한글판의 글
.else                               ; 일본어판
    .word d_dictionary_text_00                      ; 6:BD9E  [C0h] がおうよ、
    .word d_dictionary_text_01                      ; 6:BDA0  [C1h] もん
    .word d_dictionary_text_02                      ; 6:BDA2  [C2h] れいぼく
    .word d_dictionary_text_03                      ; 6:BDA4  [C3h] のもんをとおるためには、
    .word d_dictionary_text_04                      ; 6:BDA6  [C4h] をたおし、
    .word d_dictionary_text_05                      ; 6:BDA8  [C5h] のれいぼくをてに
    .word d_dictionary_text_06                      ; 6:BDAA  [C6h] いれなければなりません。
    .word d_dictionary_text_07                      ; 6:BDAC  [C7h] さあ、おゆきなさい。
    .word d_dictionary_text_08                      ; 6:BDAE  [8] 토큰 C8h
    .word d_dictionary_text_09                      ; 6:BDB0  [9] 토큰 C9h
    .word d_dictionary_text_10                      ; 6:BDB2  [10] 토큰 CAh
    .word d_dictionary_text_11                      ; 6:BDB4  [11] 토큰 CBh
    .word d_dictionary_text_12                      ; 6:BDB6  [12] 토큰 CCh
    .word d_dictionary_text_13                      ; 6:BDB8  [13] 토큰 CDh
    .word d_dictionary_text_14                      ; 6:BDBA  [14] 토큰 CEh
    .word d_dictionary_text_15                      ; 6:BDBC  [15] 토큰 CFh
    .word d_dictionary_text_16                      ; 6:BDBE  [16] 토큰 D0h
    .word d_dictionary_text_17                      ; 6:BDC0  [17] 토큰 D1h
    .word d_dictionary_text_18                      ; 6:BDC2  [18] 토큰 D2h

; ---- dictionary_text_00   원본 6:BDC4-BDCAh  (원본 파일 DDC4h, 7바이트)
; 낱말 C0h: がおうよ、 (아왕이여,)
d_dictionary_text_00:
    .byte $35,$62,$34,$32,$55,$64                   ; 6:BDC4  「がおうよ、」
    .byte $FF                                       ; 6:BDCA

; ---- dictionary_text_01   원본 6:BDCB-BDCDh  (원본 파일 DDCBh, 3바이트)
; 낱말 C1h: もん (문)
d_dictionary_text_01:
    .byte $52,$5D                                   ; 6:BDCB  「もん」
    .byte $FF                                       ; 6:BDCD

; ---- dictionary_text_02   원본 6:BDCE-BDD3h  (원본 파일 DDCEh, 6바이트)
; 낱말 C2h: れいぼく (영목)
d_dictionary_text_02:
    .byte $59,$31,$4D,$62,$37                       ; 6:BDCE  「れいぼく」
    .byte $FF                                       ; 6:BDD3

; ---- dictionary_text_03   원본 6:BDD4-BDDCh  (원본 파일 DDD4h, 9바이트)
; 낱말 C3h: のもんをとおるためには、 (~의 문을 지나려면). 안에 낱말 C1h, CCh를 쓴다.
d_dictionary_text_03:
    .byte $48,$C1,$5C,$43,$34,$58,$CC,$64           ; 6:BDD4  「の[C1]をとおる[CC]、」
    .byte $FF                                       ; 6:BDDC

; ---- dictionary_text_04   원본 6:BDDD-BDE2h  (원본 파일 DDDDh, 6바이트)
; 낱말 C4h: をたおし、 (~을 쓰러뜨리고)
d_dictionary_text_04:
    .byte $5C,$3F,$34,$3B,$64                       ; 6:BDDD  「をたおし、」
    .byte $FF                                       ; 6:BDE2

; ---- dictionary_text_05   원본 6:BDE3-BDE8h  (원본 파일 DDE3h, 6바이트)
; 낱말 C5h: のれいぼくをてに (~의 영목을 손에). 안에 낱말 C2h를 쓴다.
d_dictionary_text_05:
    .byte $48,$C2,$5C,$42,$45                       ; 6:BDE3  「の[C2]をてに」
    .byte $FF                                       ; 6:BDE8

; ---- dictionary_text_06   원본 6:BDE9-BDF6h  (원본 파일 DDE9h, 14바이트)
; 낱말 C6h: いれなければなりません。 (넣어야 합니다)
d_dictionary_text_06:
    .byte $31,$59,$44,$38,$59,$49,$62,$44,$57,$4E,$3D,$5D,$65 ; 6:BDE9  「いれなければなりません。」
    .byte $FF                                       ; 6:BDF6

; ---- dictionary_text_07   원본 6:BDF7-BE01h  (원본 파일 DDF7h, 11바이트)
; 낱말 C7h: さあ、おゆきなさい。 (자, 가거라)
d_dictionary_text_07:
    .byte $3A,$30,$64,$34,$54,$36,$44,$3A,$31,$65   ; 6:BDF7  「さあ、おゆきなさい。」
    .byte $FF                                       ; 6:BE01

; ---- dictionary_text_08   원본 6:BE02-BE0Ch  (원본 파일 DE02h, 11바이트)
; 낱말 C8h: にまわりこみなさい。 (~으로 돌아 들어가라)
d_dictionary_text_08:
    .byte $45,$4E,$5B,$57,$39,$4F,$44,$3A,$31,$65   ; 6:BE02  「にまわりこみなさい。」
    .byte $FF                                       ; 6:BE0C

; ---- dictionary_text_09   원본 6:BE0D-BE12h  (원본 파일 DE0Dh, 6바이트)
; 낱말 C9h: ところで (곳에서). 이 코드를 쓰는 메시지나 낱말은 없다. 메시지 1, 3은 글자를 그대로 적었다.
d_dictionary_text_09:
    .byte $43,$39,$5A,$42,$62                       ; 6:BE0D  「ところで」
    .byte $FF                                       ; 6:BE12

; ---- dictionary_text_10   원본 6:BE13-BE17h  (원본 파일 DE13h, 5바이트)
; 낱말 CAh: ひだり (왼쪽)
d_dictionary_text_10:
    .byte $4A,$3F,$62,$57                           ; 6:BE13  「ひだり」
    .byte $FF                                       ; 6:BE17

; ---- dictionary_text_11   원본 6:BE18-BE1Ah  (원본 파일 DE18h, 3바이트)
; 낱말 CBh: ぬま (늪)
d_dictionary_text_11:
    .byte $46,$4E                                   ; 6:BE18  「ぬま」
    .byte $FF                                       ; 6:BE1A

; ---- dictionary_text_12   원본 6:BE1B-BE1Fh  (원본 파일 DE1Bh, 5바이트)
; 낱말 CCh: ためには (~하려면). 낱말 C3h와 CFh 안에서 쓴다.
d_dictionary_text_12:
    .byte $3F,$51,$45,$49                           ; 6:BE1B  「ためには」
    .byte $FF                                       ; 6:BE1F

; ---- dictionary_text_13   원본 6:BE20-BE28h  (원본 파일 DE20h, 9바이트)
; 낱말 CDh: のれいぼくをもつている (~의 영목을 가지고 있다). 안에 낱말 C2h를 쓴다.
d_dictionary_text_13:
    .byte $48,$C2,$5C,$52,$41,$42,$31,$58           ; 6:BE20  「の[C2]をもつている」
    .byte $FF                                       ; 6:BE28

; ---- dictionary_text_14   원본 6:BE29-BE2Ch  (원본 파일 DE29h, 4바이트)
; 낱말 CEh: なら、 (~라면)
d_dictionary_text_14:
    .byte $44,$56,$64                               ; 6:BE29  「なら、」
    .byte $FF                                       ; 6:BE2C

; ---- dictionary_text_15   원본 6:BE2D-BE34h  (원본 파일 DE2Dh, 8바이트)
; 낱말 CFh: もんをとおるためには、 (문을 지나려면). 안에 낱말 C1h, CCh를 쓴다.
d_dictionary_text_15:
    .byte $C1,$5C,$43,$34,$58,$CC,$64               ; 6:BE2D  「[C1]をとおる[CC]、」
    .byte $FF                                       ; 6:BE34

; ---- dictionary_text_16   원본 6:BE35-BE39h  (원본 파일 DE35h, 5바이트)
; 낱말 D0h: このさき (이 앞)
d_dictionary_text_16:
    .byte $39,$48,$3A,$36                           ; 6:BE35  「このさき」
    .byte $FF                                       ; 6:BE39

; ---- dictionary_text_17   원본 6:BE3A-BE3Dh  (원본 파일 DE3Ah, 4바이트)
; 낱말 D1h: みぎ (오른쪽)
d_dictionary_text_17:
    .byte $4F,$36,$62                               ; 6:BE3A  「みぎ」
    .byte $FF                                       ; 6:BE3D

; ---- dictionary_text_18   원본 6:BE3E-BE42h  (원본 파일 DE3Eh, 5바이트)
; 낱말 D2h: ひつよう (필요)
d_dictionary_text_18:
    .byte $4A,$41,$55,$32                           ; 6:BE3E  「ひつよう」
    .byte $FF                                       ; 6:BE42
.endif

; ---- tbl_message_ptr   원본 6:BE43-BEA2h  (원본 파일 DE43h, 96바이트)
; 메시지 원문의 주소표. 워드 48개, 색인 = g_message_no = (스테이지 - 1) * 8 + 조각상 번호.
; 0000h는 쓰지 않는 번호다. 있는 것은 0~3, 8, 9, 16, 24, 32, 33, 40번. 읽는 곳: 메시지 창 단계 1(BBC7h).
d_tbl_message_ptr:
    .word d_message_text_00                         ; 6:BE43  [0] 스테이지 1: 天의 문
    .word d_message_text_01                         ; 6:BE45  [1] 늪을 넘은 곳에서 왼쪽
    .word d_message_text_02                         ; 6:BE47  [2] 문과 같은 이름의 영목
    .word d_message_text_03                         ; 6:BE49  [3] 이 앞의 늪에서 왼쪽
    .word $0000                                     ; 6:BE4B  [4] 없음
    .word $0000                                     ; 6:BE4D  [5] 없음
    .word $0000                                     ; 6:BE4F  [6] 없음
    .word $0000                                     ; 6:BE51  [7] 없음
    .word d_message_text_08                         ; 6:BE53  [8] 스테이지 2
    .word d_message_text_09                         ; 6:BE55  [9] 스테이지 2
    .word $0000                                     ; 6:BE57  [10] 스테이지 2
    .word $0000                                     ; 6:BE59  [11] 스테이지 2
    .word $0000                                     ; 6:BE5B  [12] 스테이지 2
    .word $0000                                     ; 6:BE5D  [13] 스테이지 2
    .word $0000                                     ; 6:BE5F  [14] 스테이지 2
    .word $0000                                     ; 6:BE61  [15] 스테이지 2
    .word d_message_text_16                         ; 6:BE63  [16] 스테이지 3
    .word $0000                                     ; 6:BE65  [17] 스테이지 3
    .word $0000                                     ; 6:BE67  [18] 스테이지 3
    .word $0000                                     ; 6:BE69  [19] 스테이지 3
    .word $0000                                     ; 6:BE6B  [20] 스테이지 3
    .word $0000                                     ; 6:BE6D  [21] 스테이지 3
    .word $0000                                     ; 6:BE6F  [22] 스테이지 3
    .word $0000                                     ; 6:BE71  [23] 스테이지 3
    .word d_message_text_24                         ; 6:BE73  [24] 스테이지 4
    .word $0000                                     ; 6:BE75  [25] 스테이지 4
    .word $0000                                     ; 6:BE77  [26] 스테이지 4
    .word $0000                                     ; 6:BE79  [27] 스테이지 4
    .word $0000                                     ; 6:BE7B  [28] 스테이지 4
    .word $0000                                     ; 6:BE7D  [29] 스테이지 4
    .word $0000                                     ; 6:BE7F  [30] 스테이지 4
    .word $0000                                     ; 6:BE81  [31] 스테이지 4
    .word d_message_text_32                         ; 6:BE83  [32] 스테이지 5
    .word d_message_text_33                         ; 6:BE85  [33] 스테이지 5
    .word $0000                                     ; 6:BE87  [34] 스테이지 5
    .word $0000                                     ; 6:BE89  [35] 스테이지 5
    .word $0000                                     ; 6:BE8B  [36] 스테이지 5
    .word $0000                                     ; 6:BE8D  [37] 스테이지 5
    .word $0000                                     ; 6:BE8F  [38] 스테이지 5
    .word $0000                                     ; 6:BE91  [39] 스테이지 5
    .word d_message_text_40                         ; 6:BE93  [40] 스테이지 6
    .word $0000                                     ; 6:BE95  [41] 스테이지 6
    .word $0000                                     ; 6:BE97  [42] 스테이지 6
    .word $0000                                     ; 6:BE99  [43] 스테이지 6
    .word $0000                                     ; 6:BE9B  [44] 스테이지 6
    .word $0000                                     ; 6:BE9D  [45] 스테이지 6
    .word $0000                                     ; 6:BE9F  [46] 스테이지 6
    .word $0000                                     ; 6:BEA1  [47] 스테이지 6

; ---- message_text_00   원본 6:BEA3-BEAEh  (원본 파일 DEA3h, 12바이트)
; 메시지 0(스테이지 1): "아왕이여, 天의 문을 지나려면 / 凶鬼를 쓰러뜨리고 天의 영목을 손에 / 넣어야 한다."
; 형식: 히라가나 코드, 80h 이상 한자 그림, C0h 이상 낱말, 7Fh 줄바꿈, FFh 끝. 다른 메시지도 같다.
; 한글판: 아왕이여, [天]의 문을 지나려면 / [凶][鬼]를 쓰러뜨리고 [天]의 영목을 / 손에 넣어야 합니다.
d_message_text_00:
.ifdef KOREAN                       ; 한글판
    .byte $C1,$96,$C2,$89,$C3,$96,$C0,$FF           ; 6:BEA3  [이식] 한글판의 글
.else                               ; 일본어판
    .byte $C0,$96,$C3,$7F,$89,$9B,$C4,$96,$C5,$7F,$C6 ; 6:BEA3  「[C0][그림 16][C3]/[그림 09][그림 1B][C4][그림 16][C5]/[C6]」
    .byte $FF                                       ; 6:BEAE
.endif

; ---- message_text_08   원본 6:BEAF-BEBAh  (원본 파일 DEAFh, 12바이트)
; 메시지 8(스테이지 2): "아왕이여, 空의 문을 지나려면 / 邪鬼를 쓰러뜨리고 空의 영목을 손에 / 넣어야 한다."
; 한글판: 아왕이여, [空]의 문을 지나려면 / [邪][鬼]를 쓰러뜨리고 [空]의 영목을 / 손에 넣어야 합니다.
d_message_text_08:
.ifdef KOREAN                       ; 한글판
    .byte $C1,$97,$C2,$8A,$C3,$97,$C0,$FF           ; 6:BEAF  [이식] 한글판의 글
.else                               ; 일본어판
    .byte $C0,$97,$C3,$7F,$8A,$9B,$C4,$97,$C5,$7F,$C6 ; 6:BEAF  「[C0][그림 17][C3]/[그림 0A][그림 1B][C4][그림 17][C5]/[C6]」
    .byte $FF                                       ; 6:BEBA
.endif

; ---- message_text_16   원본 6:BEBB-BEC6h  (원본 파일 DEBBh, 12바이트)
; 메시지 16(스테이지 3): "아왕이여, 水의 문을 지나려면 / 狂鬼를 쓰러뜨리고 水의 영목을 손에 / 넣어야 한다."
; 한글판: 아왕이여, [水]의 문을 지나려면 / [狂][鬼]를 쓰러뜨리고 [水]의 영목을 / 손에 넣어야 합니다.
d_message_text_16:
.ifdef KOREAN                       ; 한글판
    .byte $C1,$98,$C2,$8B,$C3,$98,$C0,$FF           ; 6:BEBB  [이식] 한글판의 글
.else                               ; 일본어판
    .byte $C0,$98,$C3,$7F,$8B,$9B,$C4,$98,$C5,$7F,$C6 ; 6:BEBB  「[C0][그림 18][C3]/[그림 0B][그림 1B][C4][그림 18][C5]/[C6]」
    .byte $FF                                       ; 6:BEC6
.endif

; ---- message_text_24   원본 6:BEC7-BED2h  (원본 파일 DEC7h, 12바이트)
; 메시지 24(스테이지 4): "아왕이여, 明의 문을 지나려면 / 武鬼를 쓰러뜨리고 明의 영목을 손에 / 넣어야 한다."
; 한글판: 아왕이여, [明]의 문을 지나려면 / [武][鬼]를 쓰러뜨리고 [明]의 영목을 / 손에 넣어야 합니다.
d_message_text_24:
.ifdef KOREAN                       ; 한글판
    .byte $C1,$99,$C2,$8C,$C3,$99,$C0,$FF           ; 6:BEC7  [이식] 한글판의 글
.else                               ; 일본어판
    .byte $C0,$99,$C3,$7F,$8C,$9B,$C4,$99,$C5,$7F,$C6 ; 6:BEC7  「[C0][그림 19][C3]/[그림 0C][그림 1B][C4][그림 19][C5]/[C6]」
    .byte $FF                                       ; 6:BED2
.endif

; ---- message_text_32   원본 6:BED3-BEDEh  (원본 파일 DED3h, 12바이트)
; 메시지 32(스테이지 5): "아왕이여, 充의 문을 지나려면 / 邪鬼를 쓰러뜨리고 充의 영목을 손에 / 넣어야 한다."
; 글과 달리 코드에서 充의 영목(아이템 20h)을 주는 것은 스테이지 1(斬)의 보스다.
; 한글판: 아왕이여, [充]의 문을 지나려면 / [邪][鬼]를 쓰러뜨리고 [充]의 영목을 / 손에 넣어야 합니다.
d_message_text_32:
.ifdef KOREAN                       ; 한글판
    .byte $C1,$9A,$C2,$8A,$C3,$9A,$C0,$FF           ; 6:BED3  [이식] 한글판의 글
.else                               ; 일본어판
    .byte $C0,$9A,$C3,$7F,$8A,$9B,$C4,$9A,$C5,$7F,$C6 ; 6:BED3  「[C0][그림 1A][C3]/[그림 0A][그림 1B][C4][그림 1A][C5]/[C6]」
    .byte $FF                                       ; 6:BEDE
.endif

; ---- message_text_40   원본 6:BEDF-BEFFh  (원본 파일 DEDFh, 33바이트)
; 메시지 40(스테이지 6): "아왕이여, 怒鬼와 싸우려면 / 마음의 구슬이 다섯 개 필요하다. / 자, 가거라."
; 구슬 다섯 개를 다 갖지 않고 마지막 보스 자리에 가면 뱅크 3 B077h가 띄운다.
; 한글판: 아왕이여, [怒][鬼]와 싸우려면 / 마음의 구슬 다섯 개가 / 필요합니다. 자, 가세요.
d_message_text_40:
.ifdef KOREAN                       ; 한글판
    .byte $C1,$8D,$9B,$72,$2B,$73,$74,$3A,$3B,$7F,$75,$76,$35,$2B,$77,$78 ; 6:BEDF  [이식] 한글판의 글
    .byte $2B,$4B,$79,$2B,$7A,$4D,$C9,$FF
.else                               ; 일본어판
    .byte $C0,$8D,$9B,$43,$3F,$3F,$35,$32,$3F,$51,$45,$49,$64,$7F,$39,$39 ; 6:BEDF  「[C0][그림 0D][그림 1B]とたたかうためには、/ここ」
    .byte $5A,$48,$3F,$4E,$35,$62,$31,$41,$41,$D2,$42,$62,$3C,$65,$7F,$C7 ; 6:BEEF  「ろのたまがいつつ[D2]です。/[C7]」
    .byte $FF                                       ; 6:BEFF
.endif

; ---- message_text_01   원본 6:BF00-BF14h  (원본 파일 DF00h, 21바이트)
; 메시지 1(스테이지 1): "아왕이여, 斬의 영목을 가지고 있다면 / 이 늪을 넘은 곳에서 왼쪽 / 으로 돌아 들어가라."
; 한글판: 아왕이여, [斬]의 영목을 가졌다면 / 이 늪을 넘은 곳에서 왼쪽으로 / 돌아 들어가세요.
d_message_text_01:
.ifdef KOREAN                       ; 한글판
    .byte $C1,$88,$C5,$4F,$37,$2B,$50,$51,$2B,$52,$C6,$FF ; 6:BF00  [이식] 한글판의 글
.else                               ; 일본어판
    .byte $C0,$88,$CD,$7F,$CE,$39,$48,$CB,$5C,$39,$33,$3F,$43,$39,$5A,$42 ; 6:BF00  「[C0][그림 08][CD]/[CE]この[CB]をこえたところて」
    .byte $62,$CA,$7F,$C8                           ; 6:BF10  「゙[CA]/[C8]」
    .byte $FF                                       ; 6:BF14
.endif

; ---- message_text_02   원본 6:BF15-BF2Eh  (원본 파일 DF15h, 26바이트)
; 메시지 2(스테이지 1): "아왕이여, 문을 지나려면 문의 / 이름과 같은 영목이 필요하다. / 자, 가거라."
; 한글판: 아왕이여, 문을 지나려면 / 문의 이름과 같은 영목이 / 필요합니다. 자, 가세요.
d_message_text_02:
.ifdef KOREAN                       ; 한글판
    .byte $C1,$36,$37,$2B,$38,$39,$3A,$3B,$7F,$36,$35,$2B,$32,$5C,$5D,$2B ; 6:BF15  [이식] 한글판의 글
    .byte $5E,$51,$2B,$42,$43,$32,$C7,$C7,$2B,$C9,$2B,$FF
.else                               ; 일본어판
    .byte $C0,$CF,$C1,$48,$7F,$44,$4E,$33,$43,$34,$44,$3B,$62,$C2,$35,$62 ; 6:BF15  「[C0][CF][C1]の/なまえとおなじ[C2]が」
    .byte $D2,$45,$7F,$44,$57,$4E,$3C,$65,$C7       ; 6:BF25  「[D2]に/なります。[C7]」
    .byte $FF                                       ; 6:BF2E
.endif

; ---- message_text_03   원본 6:BF2F-BF40h  (원본 파일 DF2Fh, 18바이트)
; 메시지 3(스테이지 1): "아왕이여, 斬의 영목을 가지고 있다면 / 이 앞의 늪에서 왼쪽 / 으로 돌아 들어가라."
; 한글판: 아왕이여, [斬]의 영목을 가졌다면 / 이 앞의 늪에서 왼쪽으로 / 돌아 들어가세요.
d_message_text_03:
.ifdef KOREAN                       ; 한글판
    .byte $C1,$88,$C5,$61,$35,$2B,$4F,$C6,$C7,$FF   ; 6:BF2F  [이식] 한글판의 글
.else                               ; 일본어판
    .byte $C0,$88,$CD,$7F,$CE,$D0,$48,$CB,$48,$43,$39,$5A,$42,$62,$CA,$7F ; 6:BF2F  「[C0][그림 08][CD]/[CE][D0]の[CB]のところで[CA]/」
    .byte $C8                                       ; 6:BF3F  「[C8]」
    .byte $FF                                       ; 6:BF40
.endif

; ---- message_text_09   원본 6:BF41-BF61h  (원본 파일 DF41h, 33바이트)
; 메시지 9(스테이지 2): "아왕이여, 凶의 영목을 가지고 있다면 / 이 앞에서 오른쪽으로 꺾어라. / 鬼의 문이 있을 것이다."
; 한글판: 아왕이여, [凶]의 영목을 가졌다면 / 이 앞에서 오른쪽으로 꺾으세요. / [鬼]의 문이 있을 것입니다.
d_message_text_09:
.ifdef KOREAN                       ; 한글판
    .byte $C1,$89,$C5,$61,$45,$53,$2B,$62,$63,$55,$56,$57,$2B,$64,$56,$5A ; 6:BF41  [이식] 한글판의 글
    .byte $5B,$4C,$7F,$9B,$35,$2B,$36,$32,$2B,$65,$37,$2B,$66,$67,$4A,$4B
    .byte $4C,$C7,$C7,$FF
.else                               ; 일본어판
    .byte $C0,$89,$CD,$7F,$CE,$D0,$5C,$D1,$45,$4E,$35,$62,$57,$44,$3A,$31 ; 6:BF41  「[C0][그림 09][CD]/[CE][D0]を[D1]にまがりなさい」
    .byte $65,$7F,$9B,$48,$C1,$35,$62,$30,$58,$49,$3C,$62,$42,$62,$3C,$65 ; 6:BF51  「。/[그림 1B]の[C1]があるはずです。」
    .byte $FF                                       ; 6:BF61
.endif

; ---- message_text_33   원본 6:BF62-BF8Ah  (원본 파일 DF62h, 41바이트)
; 메시지 33(스테이지 5): "아왕이여, 武의 세계부터는 転 / 과 生을 잘 쓰지 않으면 나아갈 / 수 없다. 자, 가거라."
; 転과 生은 순간이동 블록에 그려진 글자다.
; 한글판: 아왕이여, [武]의 세계부터는 / [転]과 [生]을 잘 써야만 / 나아갈 수 있습니다. 자, 가세요.
d_message_text_33:
.ifdef KOREAN                       ; 한글판
    .byte $C1,$8C,$35,$2B,$5A,$68,$69,$6A,$6B,$7F,$86,$5D,$2B,$87,$37,$2B ; 6:BF62  [이식] 한글판의 글
    .byte $6C,$2B,$6D,$48,$6E,$C7,$2B,$2B,$7F,$39,$30,$6F,$2B,$70,$2B,$65
    .byte $71,$C8,$4D,$5A,$5B,$4C,$C7,$FF
.else                               ; 일본어판
    .byte $C0,$8C,$48,$3D,$35,$31,$35,$56,$3A,$36,$49,$64,$86,$7F,$43,$87 ; 6:BF62  「[C0][그림 0C]のせかいからさきは、[그림 06]/と[그림 07]」
    .byte $5C,$32,$4E,$37,$41,$35,$31,$39,$44,$3A,$44,$38,$59,$49,$62,$3C ; 6:BF72  「をうまくつかいこなさなければす」
    .byte $3C,$7F,$51,$4E,$3D,$5D,$65,$C7           ; 6:BF82  「す/めません。[C7]」
    .byte $FF                                       ; 6:BF8A
.endif

; ---- 자료   원본 6:BF8B-BFFFh  (원본 파일 DF8Bh, 117바이트)
; 뱅크 6의 남는 자리. FFh 117바이트. 읽는 코드를 찾지 못함.
    .res 117

; ---- text_b09_BD9D   원본 9:BD9D-BDA7h  (원본 파일 13D9Dh, 11바이트)
; 창의 제목 "POWER UP". {x 28h, y 28h} 뒤에 글자들, FFh = 끝. 40h는 빈칸 자리의 글자다.
d_text_b09_BD9D:
    .byte $28,$28                                   ; 9:BD9D
    .byte $50,$4F,$57,$45,$52,$40,$55,$50           ; 9:BD9F
    .byte $FF                                       ; 9:BDA7

; ---- text_b09_BDA8   원본 9:BDA8-BDA9h  (원본 파일 13DA8h, 2바이트)
; 깃털 수 앞에 쓰는 글자 하나(3Ch, 모양 미확인)와 끝 표시. draw_text_run_scrolled가 읽는다.
d_text_b09_BDA8:
    .byte $3C                                       ; 9:BDA8
    .byte $FF                                       ; 9:BDA9

; ---- tbl_powerup_price   원본 9:BE90-BE97h  (원본 파일 13E90h, 8바이트)
; 구입 값(깃털 수) 8바이트. 색인 = g_powerup_cursor, 0번은 쓰지 않는다.
; 1 炎 = 8, 2 双 = 16, 3 散 = 24, 4 円 = 32, 5 六 = 32, 6 広 = 40, 7 1UP = 36
d_tbl_powerup_price:
    .byte $00,$08,$10,$18,$20,$20,$28,$24           ; 9:BE90

; ---- text_b09_BE6A   원본 9:BE6A-BE6Bh  (원본 파일 13E6Ah, 2바이트)
; 1UP 칸의 윗줄 "1"과 끝 표시.
d_text_b09_BE6A:
    .byte $31                                       ; 9:BE6A
    .byte $FF                                       ; 9:BE6B

; ---- text_b09_BE6C   원본 9:BE6C-BE6Eh  (원본 파일 13E6Ch, 3바이트)
; 1UP 칸의 아랫줄 "UP"과 끝 표시.
d_text_b09_BE6C:
    .byte $55,$50                                   ; 9:BE6C
    .byte $FF                                       ; 9:BE6E

; ---- tilemap_area_map_1   원본 9:B658-B6ABh  (원본 파일 13658h, 84바이트)
; 지역 지도(F4)의 스테이지 1 배치. 타일 번호 가로 7 x 세로 12, 위 줄부터(0이면 그리지 않음).
; 뱅크 2 area_map_draw_layout이 화면 (38h,18h)부터 draw_tile_rect_scrolled로 그린다.
d_tilemap_area_map_1:
    .byte $02,$80,$66,$67,$7A,$02,$A8               ; 9:B658  1번째 줄
    .byte $02,$80,$68,$69,$7A,$02,$A8               ; 9:B65F  2번째 줄
    .byte $02,$A4,$6A,$6B,$7A,$02,$A8               ; 9:B666  3번째 줄
    .byte $02,$6C,$A0,$6D,$7B,$81,$A8               ; 9:B66D  4번째 줄
    .byte $02,$6E,$6F,$70,$7C,$01,$A8               ; 9:B674  5번째 줄
    .byte $02,$89,$71,$98,$7A,$01,$A8               ; 9:B67B  6번째 줄
    .byte $72,$03,$73,$74,$7D,$88,$AB               ; 9:B682  7번째 줄
    .byte $75,$80,$76,$77,$7A,$01,$A8               ; 9:B689  8번째 줄
    .byte $02,$80,$68,$69,$7A,$01,$A8               ; 9:B690  9번째 줄
    .byte $02,$80,$68,$69,$7A,$02,$A8               ; 9:B697  10번째 줄
    .byte $02,$80,$95,$96,$7A,$02,$A8               ; 9:B69E  11번째 줄
    .byte $02,$80,$78,$79,$7A,$02,$A8               ; 9:B6A5  12번째 줄

; ---- tilemap_area_map_2   원본 9:B6AC-B6FFh  (원본 파일 136ACh, 84바이트)
; 지역 지도(F4)의 스테이지 2 배치. 타일 번호 가로 7 x 세로 12, 위 줄부터(0이면 그리지 않음).
; 뱅크 2 area_map_draw_layout이 화면 (38h,18h)부터 draw_tile_rect_scrolled로 그린다.
d_tilemap_area_map_2:
    .byte $02,$80,$5A,$5B,$7A,$02,$A8               ; 9:B6AC  1번째 줄
    .byte $02,$80,$68,$69,$A7,$81,$A8               ; 9:B6B3  2번째 줄
    .byte $02,$03,$5C,$69,$7A,$01,$A8               ; 9:B6BA  3번째 줄
    .byte $02,$80,$5D,$5E,$62,$01,$A8               ; 9:B6C1  4번째 줄
    .byte $9C,$80,$68,$69,$63,$01,$A8               ; 9:B6C8  5번째 줄
    .byte $5F,$80,$68,$69,$63,$01,$A9               ; 9:B6CF  6번째 줄
    .byte $02,$80,$68,$69,$9F,$01,$A8               ; 9:B6D6  7번째 줄
    .byte $60,$80,$68,$69,$7A,$01,$A8               ; 9:B6DD  8번째 줄
    .byte $61,$80,$68,$69,$7A,$01,$AA               ; 9:B6E4  9번째 줄
    .byte $72,$80,$68,$69,$64,$65,$AB               ; 9:B6EB  10번째 줄
    .byte $0B,$80,$95,$96,$7A,$02,$A9               ; 9:B6F2  11번째 줄
    .byte $02,$80,$78,$79,$7A,$02,$A8               ; 9:B6F9  12번째 줄

; ---- tilemap_area_map_3   원본 9:B700-B753h  (원본 파일 13700h, 84바이트)
; 지역 지도(F4)의 스테이지 3 배치. 타일 번호 가로 7 x 세로 12, 위 줄부터(0이면 그리지 않음).
; 뱅크 2 area_map_draw_layout이 화면 (38h,18h)부터 draw_tile_rect_scrolled로 그린다.
d_tilemap_area_map_3:
    .byte $02,$80,$5A,$5B,$7A,$01,$A8               ; 9:B700  1번째 줄
    .byte $02,$80,$68,$69,$7A,$01,$A8               ; 9:B707  2번째 줄
    .byte $02,$87,$4C,$A2,$56,$01,$A8               ; 9:B70E  3번째 줄
    .byte $02,$0A,$4D,$79,$7A,$01,$A8               ; 9:B715  4번째 줄
    .byte $02,$80,$4E,$65,$A1,$02,$A8               ; 9:B71C  5번째 줄
    .byte $84,$89,$4F,$69,$7A,$01,$AB               ; 9:B723  6번째 줄
    .byte $50,$9B,$68,$69,$64,$57,$AB               ; 9:B72A  7번째 줄
    .byte $51,$87,$52,$53,$7A,$01,$A8               ; 9:B731  8번째 줄
    .byte $02,$0A,$54,$55,$7A,$01,$A8               ; 9:B738  9번째 줄
    .byte $02,$80,$68,$69,$7A,$01,$A8               ; 9:B73F  10번째 줄
    .byte $02,$80,$95,$96,$58,$59,$A8               ; 9:B746  11번째 줄
    .byte $02,$80,$78,$79,$7A,$01,$A8               ; 9:B74D  12번째 줄

; ---- tilemap_area_map_4   원본 9:B754-B7A7h  (원본 파일 13754h, 84바이트)
; 지역 지도(F4)의 스테이지 4 배치. 타일 번호 가로 7 x 세로 12, 위 줄부터(0이면 그리지 않음).
; 뱅크 2 area_map_draw_layout이 화면 (38h,18h)부터 draw_tile_rect_scrolled로 그린다.
d_tilemap_area_map_4:
    .byte $02,$80,$2F,$30,$43,$9D,$A8               ; 9:B754  1번째 줄
    .byte $02,$80,$2F,$69,$7A,$01,$A8               ; 9:B75B  2번째 줄
    .byte $A3,$05,$31,$32,$56,$01,$A8               ; 9:B762  3번째 줄
    .byte $08,$89,$33,$34,$44,$45,$AB               ; 9:B769  4번째 줄
    .byte $02,$80,$68,$35,$46,$01,$A8               ; 9:B770  5번째 줄
    .byte $02,$80,$68,$36,$47,$01,$A8               ; 9:B777  6번째 줄
    .byte $37,$38,$39,$35,$46,$01,$A8               ; 9:B77E  7번째 줄
    .byte $3A,$3B,$3C,$3D,$48,$49,$AA               ; 9:B785  8번째 줄
    .byte $02,$86,$3C,$3E,$46,$4A,$A8               ; 9:B78C  9번째 줄
    .byte $3F,$87,$40,$41,$9A,$88,$A8               ; 9:B793  10번째 줄
    .byte $85,$42,$90,$91,$4B,$09,$A8               ; 9:B79A  11번째 줄
    .byte $02,$80,$2F,$79,$7A,$01,$A8               ; 9:B7A1  12번째 줄

; ---- tilemap_area_map_5   원본 9:B7A8-B7FBh  (원본 파일 137A8h, 84바이트)
; 지역 지도(F4)의 스테이지 5 배치. 타일 번호 가로 7 x 세로 12, 위 줄부터(0이면 그리지 않음).
; 뱅크 2 area_map_draw_layout이 화면 (38h,18h)부터 draw_tile_rect_scrolled로 그린다.
d_tilemap_area_map_5:
    .byte $02,$06,$1F,$79,$7A,$01,$A8               ; 9:B7A8  1번째 줄
    .byte $02,$87,$20,$99,$21,$22,$A8               ; 9:B7AF  2번째 줄
    .byte $02,$0A,$23,$24,$25,$26,$A8               ; 9:B7B6  3번째 줄
    .byte $6C,$65,$27,$28,$9E,$29,$A8               ; 9:B7BD  4번째 줄
    .byte $02,$80,$68,$69,$7A,$01,$A8               ; 9:B7C4  5번째 줄
    .byte $82,$2A,$68,$69,$7A,$01,$AB               ; 9:B7CB  6번째 줄
    .byte $2B,$2C,$68,$69,$7A,$01,$A8               ; 9:B7D2  7번째 줄
    .byte $75,$2A,$2D,$2E,$7A,$01,$A8               ; 9:B7D9  8번째 줄
    .byte $A5,$07,$68,$69,$7A,$01,$A8               ; 9:B7E0  9번째 줄
    .byte $02,$80,$68,$36,$21,$0B,$A8               ; 9:B7E7  10번째 줄
    .byte $02,$80,$95,$94,$46,$02,$A8               ; 9:B7EE  11번째 줄
    .byte $02,$80,$78,$79,$7A,$01,$A8               ; 9:B7F5  12번째 줄

; ---- tilemap_area_map_6   원본 9:B7FC-B84Fh  (원본 파일 137FCh, 84바이트)
; 지역 지도(F4)의 스테이지 6 배치. 타일 번호 가로 7 x 세로 12, 위 줄부터(0이면 그리지 않음).
; 뱅크 2 area_map_draw_layout이 화면 (38h,18h)부터 draw_tile_rect_scrolled로 그린다.
d_tilemap_area_map_6:
    .byte $0B,$0C,$0D,$5B,$7A,$01,$A9               ; 9:B7FC  1번째 줄
    .byte $0E,$0F,$10,$11,$7A,$01,$A8               ; 9:B803  2번째 줄
    .byte $02,$12,$5D,$A6,$7A,$01,$A8               ; 9:B80A  3번째 줄
    .byte $04,$72,$13,$14,$47,$01,$A8               ; 9:B811  4번째 줄
    .byte $15,$16,$17,$18,$46,$01,$A8               ; 9:B818  5번째 줄
    .byte $19,$97,$68,$69,$7A,$01,$A8               ; 9:B81F  6번째 줄
    .byte $02,$80,$68,$69,$7A,$01,$A8               ; 9:B826  7번째 줄
    .byte $02,$80,$68,$69,$7A,$01,$A8               ; 9:B82D  8번째 줄
    .byte $02,$80,$68,$69,$7A,$01,$A8               ; 9:B834  9번째 줄
    .byte $02,$80,$68,$1A,$1C,$1D,$A8               ; 9:B83B  10번째 줄
    .byte $02,$80,$92,$93,$63,$1E,$A8               ; 9:B842  11번째 줄
    .byte $83,$1B,$78,$79,$7A,$01,$A8               ; 9:B849  12번째 줄

; ---- 자료   원본 9:B850-B87Fh  (원본 파일 13850h, 48바이트)
; FFh로 채워진 빈 영역 48바이트. 읽는 코드를 찾지 못함.
    .res 48

; ---- tilemap_stage_node_1   원본 9:B018-B03Bh  (원본 파일 13018h, 36바이트)
; 스테이지 지도(F5)의 1번 칸(스테이지 1 斬, 왼쪽 위). 타일 번호 6x6, 위 줄부터.
; 뱅크 2 stage_map_draw_node_tiles가 EA00h 버퍼로 복사한다. 이 보스 구역의 출구는 凶(으)로 이어진다.
d_tilemap_stage_node_1:
    .byte $08,$01,$02,$03,$02,$04                   ; 9:B018  1번째 줄
    .byte $09,$16,$2B,$20,$20,$21                   ; 9:B01E  2번째 줄
    .byte $0A,$16,$37,$2D,$16,$27                   ; 9:B024  3번째 줄
    .byte $0B,$16,$40,$41,$29,$2A                   ; 9:B02A  4번째 줄
    .byte $09,$16,$50,$51,$18,$19                   ; 9:B030  5번째 줄
    .byte $0C,$1A,$1B,$1B,$1A,$1C                   ; 9:B036  6번째 줄

; ---- tilemap_stage_node_2   원본 9:B03C-B05Fh  (원본 파일 1303Ch, 36바이트)
; 스테이지 지도(F5)의 2번 칸(스테이지 2 凶, 가운데 위). 타일 번호 6x6, 위 줄부터.
; 뱅크 2 stage_map_draw_node_tiles가 EA00h 버퍼로 복사한다. 이 보스 구역의 출구는 邪(으)로 이어진다.
d_tilemap_stage_node_2:
    .byte $02,$01,$03,$01,$02,$04                   ; 9:B03C  1번째 줄
    .byte $20,$20,$20,$20,$20,$21                   ; 9:B042  2번째 줄
    .byte $28,$16,$16,$16,$16,$27                   ; 9:B048  3번째 줄
    .byte $29,$30,$42,$43,$29,$2A                   ; 9:B04E  4번째 줄
    .byte $18,$2F,$52,$53,$18,$19                   ; 9:B054  5번째 줄
    .byte $1A,$1B,$2E,$38,$1B,$1C                   ; 9:B05A  6번째 줄

; ---- tilemap_stage_node_3   원본 9:B060-B083h  (원본 파일 13060h, 36바이트)
; 스테이지 지도(F5)의 3번 칸(스테이지 3 邪, 오른쪽 위). 타일 번호 6x6, 위 줄부터.
; 뱅크 2 stage_map_draw_node_tiles가 EA00h 버퍼로 복사한다. 이 보스 구역의 출구는 狂 또는 斬(으)로 이어진다.
d_tilemap_stage_node_3:
    .byte $01,$01,$02,$03,$01,$0F                   ; 9:B060  1번째 줄
    .byte $20,$20,$20,$35,$16,$12                   ; 9:B066  2번째 줄
    .byte $16,$16,$31,$3B,$16,$10                   ; 9:B06C  3번째 줄
    .byte $29,$30,$44,$45,$16,$13                   ; 9:B072  4번째 줄
    .byte $18,$2F,$54,$55,$16,$12                   ; 9:B078  5번째 줄
    .byte $1A,$1B,$1D,$1E,$1A,$13                   ; 9:B07E  6번째 줄

; ---- tilemap_stage_node_6   원본 9:B084-B0A7h  (원본 파일 13084h, 36바이트)
; 스테이지 지도(F5)의 6번 칸(스테이지 6 怒, 왼쪽 아래). 타일 번호 6x6, 위 줄부터.
; 뱅크 2 stage_map_draw_node_tiles가 EA00h 버퍼로 복사한다. 이 보스 구역의 출구는 狂(으)로 이어진다.
; 마지막 보스를 쓰러뜨리면 엔딩이 시작된다.
d_tilemap_stage_node_6:
    .byte $0B,$17,$26,$17,$17,$1F                   ; 9:B084  1번째 줄
    .byte $09,$16,$4A,$4B,$3A,$2A                   ; 9:B08A  2번째 줄
    .byte $0A,$16,$5A,$5B,$39,$19                   ; 9:B090  3번째 줄
    .byte $0C,$16,$31,$3B,$16,$24                   ; 9:B096  4번째 줄
    .byte $0B,$16,$33,$23,$23,$25                   ; 9:B09C  5번째 줄
    .byte $0D,$05,$06,$07,$05,$15                   ; 9:B0A2  6번째 줄

; ---- tilemap_stage_node_5   원본 9:B0A8-B0CBh  (원본 파일 130A8h, 36바이트)
; 스테이지 지도(F5)의 5번 칸(스테이지 5 武, 가운데 아래). 타일 번호 6x6, 위 줄부터.
; 뱅크 2 stage_map_draw_node_tiles가 EA00h 버퍼로 복사한다. 이 보스 구역의 출구는 怒 또는 凶(으)로 이어진다.
d_tilemap_stage_node_5:
    .byte $26,$17,$36,$2C,$26,$1F                   ; 9:B0A8  1번째 줄
    .byte $29,$29,$48,$49,$3A,$2A                   ; 9:B0AE  2번째 줄
    .byte $18,$18,$58,$59,$39,$19                   ; 9:B0B4  3번째 줄
    .byte $28,$16,$16,$16,$16,$24                   ; 9:B0BA  4번째 줄
    .byte $23,$23,$23,$23,$23,$25                   ; 9:B0C0  5번째 줄
    .byte $0E,$05,$06,$05,$07,$15                   ; 9:B0C6  6번째 줄

; ---- tilemap_stage_node_4   원본 9:B0CC-B0EFh  (원본 파일 130CCh, 36바이트)
; 스테이지 지도(F5)의 4번 칸(스테이지 4 狂, 오른쪽 아래). 타일 번호 6x6, 위 줄부터.
; 뱅크 2 stage_map_draw_node_tiles가 EA00h 버퍼로 복사한다. 이 보스 구역의 출구는 武(으)로 이어진다.
d_tilemap_stage_node_4:
    .byte $17,$26,$34,$3E,$26,$12                   ; 9:B0CC  1번째 줄
    .byte $29,$29,$46,$47,$16,$12                   ; 9:B0D2  2번째 줄
    .byte $18,$18,$56,$57,$16,$10                   ; 9:B0D8  3번째 줄
    .byte $16,$16,$32,$3C,$16,$11                   ; 9:B0DE  4번째 줄
    .byte $23,$23,$23,$3D,$16,$12                   ; 9:B0E4  5번째 줄
    .byte $0E,$06,$07,$05,$06,$14                   ; 9:B0EA  6번째 줄

; ---- keyword_00   원본 6:B8D4-B8E3h  (원본 파일 D8D4h, 16바이트)
; 키워드 0번 "KINOOOIHITODANE"(00h 끝). 뒤의 코드가 효과다.
; 효과: 영목(아이템 10h~20h)을 모두 가진 것으로 한다. 이어진 아이템 21h 칸까지 채운다.
d_keyword_00:
    .byte $4B,$49,$4E,$4F,$4F,$4F,$49,$48,$49,$54,$4F,$44,$41,$4E,$45,$00 ; 6:B8D4  "KINOOOIHITODANE"

; ---- keyword_01   원본 6:B8F3-B901h  (원본 파일 D8F3h, 15바이트)
; 키워드 1번 "HANEYOKAGAYAKE"(00h 끝). 뒤의 코드가 효과다.
; 효과: 무기 구입용 자원(깃털)이 모두 큰 것(+10)으로 나온다. 뱅크 3 AC8Fh가 표시를 읽는다.
d_keyword_01:
    .byte $48,$41,$4E,$45,$59,$4F,$4B,$41,$47,$41,$59,$41,$4B,$45,$00 ; 6:B8F3  "HANEYOKAGAYAKE"

; ---- keyword_02   원본 6:B908-B910h  (원본 파일 D908h, 9바이트)
; 키워드 2번 "ULTRABOX"(00h 끝). 뒤의 코드가 효과다.
; 효과: 컨티뉴 때 장비를 지키는 횟수(아이템 09h)를 9로 한다.
d_keyword_02:
    .byte $55,$4C,$54,$52,$41,$42,$4F,$58,$00       ; 6:B908  "ULTRABOX"

; ---- keyword_03   원본 6:B917-B91Ch  (원본 파일 D917h, 6바이트)
; 키워드 3번 "TURBO"(00h 끝). 뒤의 코드가 효과다.
; 효과: 이동 속도(아이템 01h)를 3단계로 한다.
d_keyword_03:
    .byte $54,$55,$52,$42,$4F,$00                   ; 6:B917  "TURBO"

; ---- keyword_04   원본 6:B923-B92Dh  (원본 파일 D923h, 11바이트)
; 키워드 4번 "METALSLAVE"(00h 끝). 뒤의 코드가 효과다.
; 효과: 무기 구입용 자원을 200으로 한다.
d_keyword_04:
    .byte $4D,$45,$54,$41,$4C,$53,$4C,$41,$56,$45,$00 ; 6:B923  "METALSLAVE"

; ---- keyword_05   원본 6:B934-B942h  (원본 파일 D934h, 15바이트)
; 키워드 5번 "HOIHOIHOINOHOI"(00h 끝). 뒤의 코드가 효과다.
; 효과: 스테이지 이동권(아이템 0Eh)을 9장으로 한다.
d_keyword_05:
    .byte $48,$4F,$49,$48,$4F,$49,$48,$4F,$49,$4E,$4F,$48,$4F,$49,$00 ; 6:B934  "HOIHOIHOINOHOI"

; ---- keyword_06   원본 6:B949-B957h  (원본 파일 D949h, 15바이트)
; 키워드 6번 "FULLITEMDAYOON"(00h 끝). 뒤의 코드가 효과다.
; 효과: 아이템 01h~0Fh의 칸(C850h~C88Bh) 3Ch바이트를 모두 1로 한다.
; 칸의 네 바이트를 다 채우므로 무적 같은 시간제 타이머와 지도 비트, g_screen_clear_now도 1이 된다.
d_keyword_06:
    .byte $46,$55,$4C,$4C,$49,$54,$45,$4D,$44,$41,$59,$4F,$4F,$4E,$00 ; 6:B949  "FULLITEMDAYOON"

; ---- keyword_07   원본 6:B960-B96Dh  (원본 파일 D960h, 14바이트)
; 키워드 7번 "GAOOOOOOOOOOH"(00h 끝). 뒤의 코드가 효과다.
; 효과: 남은 수(잔기)를 10 늘린다. 90 이상이면 그대로 둔다.
d_keyword_07:
    .byte $47,$41,$4F,$4F,$4F,$4F,$4F,$4F,$4F,$4F,$4F,$4F,$48,$00 ; 6:B960  "GAOOOOOOOOOOH"

; ---- keyword_08   원본 6:B979-B989h  (원본 파일 D979h, 17바이트)
; 키워드 8번 "ENDDEMOGAMITAINA"(00h 끝). 뒤의 코드가 효과다.
; 효과: 암호 화면을 닫은 뒤 상태 12(엔딩)로 간다.
d_keyword_08:
    .byte $45,$4E,$44,$44,$45,$4D,$4F,$47,$41,$4D,$49,$54,$41,$49,$4E,$41 ; 6:B979  "ENDDEMOGAMITAINA"
    .byte $00                                       ; 6:B989  문자열의 끝

; ---- keyword_09   원본 6:B9A6-B9ABh  (원본 파일 D9A6h, 6바이트)
; 키워드 9번 "aaaaa"(소문자 61h, 00h 끝). 뒤의 코드가 효과다.
; 효과: 디버그·무적 치트를 켜고 아이템 칸 C850h~C8F7h를 모두 3으로 채운다.
; 입력은 char_to_upper를 거쳐 대문자만 저장되므로 키보드로는 맞출 수 없다.
d_keyword_09:
    .byte $61,$61,$61,$61,$61,$00                   ; 6:B9A6  "aaaaa" (소문자)

; ---- keyword_10   원본 6:B9BC-B9C6h  (원본 파일 D9BCh, 11바이트)
; 키워드 10번 "KOKOWADOKO"(00h 끝). 뒤의 코드가 효과다.
; 효과: 지역 지도(F4, 아이템 0Ah)를 6회로 하고, 여섯 스테이지의 지도를 모두 얻은 것으로 한다.
d_keyword_10:
    .byte $4B,$4F,$4B,$4F,$57,$41,$44,$4F,$4B,$4F,$00 ; 6:B9BC  "KOKOWADOKO"

; ---- keyword_11   원본 6:B9D2-B9E1h  (원본 파일 D9D2h, 16바이트)
; 키워드 11번 "NANDANANDANANDA"(00h 끝). 뒤의 코드가 효과다.
; 효과: 죽어도 남은 수(잔기)가 줄지 않는다. 뱅크 0 441Ah가 표시를 읽는다.
d_keyword_11:
    .byte $4E,$41,$4E,$44,$41,$4E,$41,$4E,$44,$41,$4E,$41,$4E,$44,$41,$00 ; 6:B9D2  "NANDANANDANANDA"

; ---- keyword_12   원본 6:B9E8-B9F0h  (원본 파일 D9E8h, 9바이트)
; 키워드 12번 "AUTOSHOT"(00h 끝). 뒤의 코드가 효과다.
; 효과: 사격을 3단계로 하고 자동 연사를 켠다. 뱅크 2 weapon_fire_input이 표시를 읽는다.
; 무기 6이 아니면 발사 처리가 사격 단계를 다시 4로 바꾼다(뱅크 2 8F5Ch).
d_keyword_12:
    .byte $41,$55,$54,$4F,$53,$48,$4F,$54,$00       ; 6:B9E8  "AUTOSHOT"

; ---- keyword_13   원본 6:B9FC-BA09h  (원본 파일 D9FCh, 14바이트)
; 키워드 13번 "ILOVEHINOTORI"(00h 끝). 뒤의 코드가 효과다.
; 효과: 피격 무효. player_update(뱅크 2 8600h)가 매 틱 g_player_hp를 7Fh로 되돌린다.
d_keyword_13:
    .byte $49,$4C,$4F,$56,$45,$48,$49,$4E,$4F,$54,$4F,$52,$49,$00 ; 6:B9FC  "ILOVEHINOTORI"

; ---- keyword_14   원본 6:BA10-BA1Bh  (원본 파일 DA10h, 12바이트)
; 키워드 14번 "DOKODEMOMAP"(00h 끝). 뒤의 코드가 효과다.
; 효과: 여섯 스테이지의 스테이지 지도(F5, 아이템 0Bh)를 모두 얻은 것으로 한다.
d_keyword_14:
    .byte $44,$4F,$4B,$4F,$44,$45,$4D,$4F,$4D,$41,$50,$00 ; 6:BA10  "DOKODEMOMAP"

; ---- keyword_15   원본 6:BA27-BA2Dh  (원본 파일 DA27h, 7바이트)
; 키워드 15번 "HAYAME"(00h 끝). 뒤의 코드가 효과다.
; 효과: 사격(아이템 04h)을 3단계로 한다. 자동 연사는 켜지 않는다.
d_keyword_15:
    .byte $48,$41,$59,$41,$4D,$45,$00               ; 6:BA27  "HAYAME"
