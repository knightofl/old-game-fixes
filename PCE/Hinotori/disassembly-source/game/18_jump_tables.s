; =============================================================================================
; 분기표. 커널 뱅크($E000~)에 있어 어느 뱅크에서도 읽힌다
; game/main.s가 읽는 조각. 줄 끝 주석 = 원본 뱅크:주소, 원본 Z80 명령, 설명. 읽는 법은 README.md.
; =============================================================================================

.segment "ZTAB"

; 분기표: object_a_alloc_with_param 안의 1:6E7E에서 쓴다.
t_1_6E7E:
    .addr z_objA_init_01                            ; 1:6E81  타입 01h
    .addr z_objA_init_02                            ; 1:6E83  타입 02h
    .addr z_objA_init_03                            ; 1:6E85  타입 03h
    .addr z_objA_init_04                            ; 1:6E87  타입 04h
    .addr z_objA_init_05                            ; 1:6E89  타입 05h
    .addr z_objA_init_06                            ; 1:6E8B  타입 06h
    .addr z_objA_init_07                            ; 1:6E8D  타입 07h
    .addr z_objA_init_08                            ; 1:6E8F  타입 08h (바로 ret하는 루틴)
    .addr z_objA_init_09                            ; 1:6E91  [8]
    .addr z_objA_init_0A                            ; 1:6E93  [9]
    .addr z_objA_init_0B                            ; 1:6E95  [10]
    .addr z_objA_init_0C                            ; 1:6E97  [11]
    .addr z_objA_init_0D                            ; 1:6E99  [12]
    .addr z_objA_init_0E                            ; 1:6E9B  [13]
    .addr z_objA_init_0F                            ; 1:6E9D  [14]
    .addr z_objA_init_10                            ; 1:6E9F  [15]
    .addr z_objA_init_11                            ; 1:6EA1  [16]
    .addr z_objA_init_12                            ; 1:6EA3  [17]
    .addr z_objA_init_13                            ; 1:6EA5  [18]
    .addr z_objA_init_14                            ; 1:6EA7  [19]
    .addr z_objA_init_15                            ; 1:6EA9  [20]
    .addr z_objA_init_16                            ; 1:6EAB  [21]
    .addr z_objA_init_17                            ; 1:6EAD  [22]
    .addr z_objA_init_18                            ; 1:6EAF  [23]
    .addr z_objA_init_19                            ; 1:6EB1  [24]
    .addr z_objA_init_1A                            ; 1:6EB3  [25]
    .addr z_objA_init_1B                            ; 1:6EB5  [26]
    .addr z_objA_init_1C                            ; 1:6EB7  [27]
    .addr z_objA_init_1D                            ; 1:6EB9  [28]
    .addr z_objA_init_1E                            ; 1:6EBB  [29]
    .addr z_objA_init_1F                            ; 1:6EBD  [30]
    .addr z_objA_init_20                            ; 1:6EBF  [31]
    .addr z_objA_init_21                            ; 1:6EC1  [32]
    .addr z_objA_init_22                            ; 1:6EC3  [33]
    .addr z_objA_init_23                            ; 1:6EC5  [34]
    .addr z_objA_init_24                            ; 1:6EC7  [35]
    .addr z_objA_init_25                            ; 1:6EC9  [36]
    .addr z_objA_init_26                            ; 1:6ECB  [37]
    .addr z_objA_init_27                            ; 1:6ECD  [38]
    .addr z_objA_init_28                            ; 1:6ECF  [39]
    .addr z_objA_init_29                            ; 1:6ED1  [40]
    .addr z_objA_init_2A                            ; 1:6ED3  [41]
    .addr z_objA_init_2B                            ; 1:6ED5  [42]
    .addr z_objA_init_2C                            ; 1:6ED7  [43]
    .addr z_objA_init_2D                            ; 1:6ED9  [44]
    .addr z_objA_init_2D                            ; 1:6EDB  [45]
    .addr z_objA_init_2F                            ; 1:6EDD  [46]
    .addr z_objA_init_30                            ; 1:6EDF  [47]
    .addr z_objA_init_08                            ; 1:6EE1  [48] 뱅크 6이 A000h에 있을 때 실행 (엔딩)
    .addr z_objA_init_08                            ; 1:6EE3  [49] 뱅크 6이 A000h에 있을 때 실행 (엔딩)
    .addr z_objA_init_08                            ; 1:6EE5  [50] 뱅크 6이 A000h에 있을 때 실행 (엔딩)
    .addr z_objA_init_34                            ; 1:6EE7  [51]
    .addr z_objA_init_35                            ; 1:6EE9  [52]
    .addr z_objA_init_36                            ; 1:6EEB  [53]
    .addr z_objA_init_37                            ; 1:6EED  [54]
    .addr z_objA_init_38                            ; 1:6EEF  [55]
    .addr z_objA_init_39                            ; 1:6EF1  [56]

; 분기표: objB_upd_03 안의 2:802C에서 쓴다.
t_2_802C:
    .addr z_objB_door_key_c8bc                      ; 2:802F  [0] 영목을 기다림
    .addr z_objB_door_open_anim                     ; 2:8031  [1] 문이 열리는 그림
    .addr z_objB_door_clear_terrain                 ; 2:8033  [2] 지형을 통로로 바꿈
    .addr z_objB_door_st3_mask_sprites              ; 2:8035  [3] 열린 뒤 스프라이트 가림

; 분기표: objB_upd_02 안의 2:803E에서 쓴다.
t_2_803E:
    .addr z_objB_door_key_c8a4                      ; 2:8041  [0] 영목을 기다림
    .addr z_objB_door_open_anim                     ; 2:8043  [1] 문이 열리는 그림
    .addr z_objB_door_clear_terrain                 ; 2:8045  [2] 지형을 통로로 바꿈
    .addr z_objB_door_st3_mask_sprites              ; 2:8047  [3] 열린 뒤 스프라이트 가림

; 분기표: objB_upd_04 안의 2:80AE에서 쓴다.
t_2_80AE:
    .addr z_objB_door_key_boss_room                 ; 2:80B1  [0] 영목을 기다림
    .addr z_objB_door_open_anim                     ; 2:80B3  [1] 문이 열리는 그림
    .addr z_objB_door_clear_terrain                 ; 2:80B5  [2] 지형을 통로로 바꿈
    .addr z_objB_boss_door_st3_enter                ; 2:80B7  [3] 들어온 플레이어를 보스 구역으로

; 분기표: player_st1_jump 안의 2:8762에서 쓴다.
t_2_8762:
    .addr z_player_jump_st0_takeoff                 ; 2:8765  [0] 도약
    .addr z_player_jump_st1_airborne                ; 2:8767  [1] 공중
    .addr z_player_jump_st2_touchdown               ; 2:8769  [2] 착지
    .addr z_player_jump_st3_land_result             ; 2:876B  [3] 착지 결과 판정

; 분기표: objB_upd_15 안의 2:957E에서 쓴다.
t_2_957E:
    .addr z_objB_statue_st0_wait_touch              ; 2:9581  상태 0: 플레이어가 닿기를 기다림
    .addr z_objB_statue_st1_show_message            ; 2:9583  상태 1: 메시지 표시 요청
    .addr z_objB_statue_st2_remove_kill_enemies     ; 2:9585  상태 2: 조각상 제거와 적 정리

; 분기표: objB_upd_12 안의 2:960B에서 쓴다.
t_2_960B:
    .addr z_objB_face_st0_wait_onscreen             ; 2:960E  상태 0: 화면에 들어오기를 기다림
    .addr z_objB_face_st1_attack_cycle              ; 2:9610  상태 1: 공격 반복
    .addr z_objB_face_st2_wait_redraw               ; 2:9612  상태 2: 배경 복원 준비
    .addr z_objB_face_st3_explode_reward            ; 2:9614  상태 3: 폭발과 보상

; 분기표: objB_upd_08 안의 2:97B8에서 쓴다.
t_2_97B8:
    .addr z_objB_mask_st0_track_and_fire            ; 2:97BB  상태 0: 눈으로 쫓으며 발사
    .addr z_objB_mask_st1_break                     ; 2:97BD  상태 1: 부서짐
    .addr z_obj_b_free                              ; 2:97BF  상태 2: 객체 해제

; 분기표: objA_upd_18 안의 3:AB09에서 쓴다.
t_3_AB09:
    .addr z_walker_st0_accel_down                   ; 3:AB0C  [0] 아래로 가속
    .addr z_walker_st1_decel_then_stop              ; 3:AB0E  [1] 감속한 뒤 정지
    .addr z_walker_st2_stand_attack                 ; 3:AB10  [2] 서서 공격

; 분기표: object_a_alloc_with_param 안의 1:6E7E에서 쓴다.
t_1_6E7E_x:
    .addr z_objA_init_01_x                          ; 1:6E81  타입 01h
    .addr z_objA_init_02_x                          ; 1:6E83  타입 02h
    .addr z_objA_init_03_x                          ; 1:6E85  타입 03h
    .addr z_objA_init_04_x                          ; 1:6E87  타입 04h
    .addr z_objA_init_05_x                          ; 1:6E89  타입 05h
    .addr z_objA_init_06_x                          ; 1:6E8B  타입 06h
    .addr z_objA_init_07_x                          ; 1:6E8D  타입 07h
    .addr z_objA_init_08_x                          ; 1:6E8F  타입 08h (바로 ret하는 루틴)
    .addr z_objA_init_09_x                          ; 1:6E91  [8]
    .addr z_objA_init_0A_x                          ; 1:6E93  [9]
    .addr z_objA_init_0B_x                          ; 1:6E95  [10]
    .addr z_objA_init_0C_x                          ; 1:6E97  [11]
    .addr z_objA_init_0D_x                          ; 1:6E99  [12]
    .addr z_objA_init_0E_x                          ; 1:6E9B  [13]
    .addr z_objA_init_0F_x                          ; 1:6E9D  [14]
    .addr z_objA_init_10_x                          ; 1:6E9F  [15]
    .addr z_objA_init_11_x                          ; 1:6EA1  [16]
    .addr z_objA_init_12_x                          ; 1:6EA3  [17]
    .addr z_objA_init_13_x                          ; 1:6EA5  [18]
    .addr z_objA_init_14_x                          ; 1:6EA7  [19]
    .addr z_objA_init_15_x                          ; 1:6EA9  [20]
    .addr z_objA_init_16_x                          ; 1:6EAB  [21]
    .addr z_objA_init_17_x                          ; 1:6EAD  [22]
    .addr z_objA_init_18_x                          ; 1:6EAF  [23]
    .addr z_objA_init_19_x                          ; 1:6EB1  [24]
    .addr z_objA_init_1A_x                          ; 1:6EB3  [25]
    .addr z_objA_init_1B_x                          ; 1:6EB5  [26]
    .addr z_objA_init_1C_x                          ; 1:6EB7  [27]
    .addr z_objA_init_1D_x                          ; 1:6EB9  [28]
    .addr z_objA_init_1E_x                          ; 1:6EBB  [29]
    .addr z_objA_init_1F_x                          ; 1:6EBD  [30]
    .addr z_objA_init_20_x                          ; 1:6EBF  [31]
    .addr z_objA_init_21_x                          ; 1:6EC1  [32]
    .addr z_objA_init_22_x                          ; 1:6EC3  [33]
    .addr z_objA_init_23_x                          ; 1:6EC5  [34]
    .addr z_objA_init_24_x                          ; 1:6EC7  [35]
    .addr z_objA_init_25_x                          ; 1:6EC9  [36]
    .addr z_objA_init_26_x                          ; 1:6ECB  [37]
    .addr z_objA_init_27_x                          ; 1:6ECD  [38]
    .addr z_objA_init_28_x                          ; 1:6ECF  [39]
    .addr z_objA_init_29_x                          ; 1:6ED1  [40]
    .addr z_objA_init_2A_x                          ; 1:6ED3  [41]
    .addr z_objA_init_2B_x                          ; 1:6ED5  [42]
    .addr z_objA_init_2C_x                          ; 1:6ED7  [43]
    .addr z_objA_init_2D_x                          ; 1:6ED9  [44]
    .addr z_objA_init_2D_x                          ; 1:6EDB  [45]
    .addr z_objA_init_2F_x                          ; 1:6EDD  [46]
    .addr z_objA_init_30_x                          ; 1:6EDF  [47]
    .addr z_objA_init_08_x                          ; 1:6EE1  [48] 뱅크 6이 A000h에 있을 때 실행 (엔딩)
    .addr z_objA_init_08_x                          ; 1:6EE3  [49] 뱅크 6이 A000h에 있을 때 실행 (엔딩)
    .addr z_objA_init_08_x                          ; 1:6EE5  [50] 뱅크 6이 A000h에 있을 때 실행 (엔딩)
    .addr z_objA_init_34_x                          ; 1:6EE7  [51]
    .addr z_objA_init_35_x                          ; 1:6EE9  [52]
    .addr z_objA_init_36_x                          ; 1:6EEB  [53]
    .addr z_objA_init_37_x                          ; 1:6EED  [54]
    .addr z_objA_init_38_x                          ; 1:6EEF  [55]
    .addr z_objA_init_39_x                          ; 1:6EF1  [56]

; 분기표: enemyA_dispatch 안의 1:6873에서 쓴다.
t_1_6873:
    .addr z_objA_upd_01                             ; 1:6876  타입 01h
    .addr z_objA_upd_02                             ; 1:6878  타입 02h
    .addr z_objA_upd_03                             ; 1:687A  타입 03h
    .addr z_objA_upd_04                             ; 1:687C  타입 04h
    .addr z_objA_upd_05                             ; 1:687E  타입 05h
    .addr z_objA_upd_06                             ; 1:6880  타입 06h
    .addr z_objA_upd_07                             ; 1:6882  타입 07h
    .addr z_objA_upd_08                             ; 1:6884  타입 08h
    .addr z_objA_upd_09                             ; 1:6886  [8]
    .addr z_objA_upd_0A                             ; 1:6888  [9]
    .addr z_objA_upd_0B                             ; 1:688A  [10]
    .addr z_objA_upd_0C                             ; 1:688C  [11]
    .addr z_objA_upd_0D                             ; 1:688E  [12]
    .addr z_objA_upd_0E                             ; 1:6890  [13]
    .addr z_objA_upd_0F                             ; 1:6892  [14]
    .addr z_objA_upd_10                             ; 1:6894  [15]
    .addr z_objA_upd_11                             ; 1:6896  [16]
    .addr z_objA_upd_12                             ; 1:6898  [17]
    .addr z_objA_upd_13                             ; 1:689A  [18]
    .addr z_objA_upd_14                             ; 1:689C  [19]
    .addr z_objA_upd_15                             ; 1:689E  [20]
    .addr z_objA_upd_16                             ; 1:68A0  [21]
    .addr z_objA_upd_17                             ; 1:68A2  [22]
    .addr z_objA_upd_18                             ; 1:68A4  [23]
    .addr z_objA_upd_18                             ; 1:68A6  [24]
    .addr z_objA_upd_1A                             ; 1:68A8  [25]
    .addr z_objA_upd_1B                             ; 1:68AA  [26]
    .addr z_objA_upd_1C                             ; 1:68AC  [27]
    .addr z_objA_upd_1D                             ; 1:68AE  [28]
    .addr z_objA_upd_1E                             ; 1:68B0  [29]
    .addr z_objA_upd_1F                             ; 1:68B2  [30]
    .addr z_objA_upd_20                             ; 1:68B4  [31]
    .addr z_objA_upd_21                             ; 1:68B6  [32]
    .addr z_objA_upd_22                             ; 1:68B8  [33]
    .addr z_objA_upd_23                             ; 1:68BA  [34]
    .addr z_objA_upd_24                             ; 1:68BC  [35]
    .addr z_objA_upd_25                             ; 1:68BE  [36]
    .addr z_objA_upd_26                             ; 1:68C0  [37]
    .addr z_objA_upd_27                             ; 1:68C2  [38]
    .addr z_objA_upd_28                             ; 1:68C4  [39]
    .addr z_objA_upd_29                             ; 1:68C6  [40]
    .addr z_objA_upd_2A                             ; 1:68C8  [41]
    .addr z_objA_upd_2B                             ; 1:68CA  [42]
    .addr z_objA_upd_2C                             ; 1:68CC  [43]
    .addr z_objA_upd_2D                             ; 1:68CE  [44]
    .addr z_objA_upd_2D                             ; 1:68D0  [45]
    .addr z_objA_upd_2F                             ; 1:68D2  [46]
    .addr z_objA_upd_30                             ; 1:68D4  [47]
    .addr z_objA_init_08                            ; 1:68D6  [48] 뱅크 6이 A000h에 있을 때 실행 (엔딩)
    .addr z_objA_init_08                            ; 1:68D8  [49] 뱅크 6이 A000h에 있을 때 실행 (엔딩)
    .addr z_objA_init_08                            ; 1:68DA  [50] 뱅크 6이 A000h에 있을 때 실행 (엔딩)
    .addr z_objA_upd_34                             ; 1:68DC  [51]
    .addr z_objA_upd_34                             ; 1:68DE  [52]
    .addr z_objA_upd_34                             ; 1:68E0  [53]
    .addr z_objA_upd_34                             ; 1:68E2  [54]
    .addr z_objA_upd_34                             ; 1:68E4  [55]
    .addr z_objA_upd_34                             ; 1:68E6  [56]
    .addr z_objA_upd_3A                             ; 1:68E8  [57]

; 분기표: formation_init_dispatch 안의 1:6D23에서 쓴다.
t_1_6D23:
    .addr z_formation01_init_8_slots                ; 1:6D26  종류 1
    .addr z_formation02_init                        ; 1:6D28  종류 2
    .addr z_formation03_init_at_player_x            ; 1:6D2A  종류 3: X = 플레이어의 X
    .addr z_formation04_init                        ; 1:6D2C  종류 4
    .addr z_formation05_init                        ; 1:6D2E  종류 5
    .addr z_formation06_init                        ; 1:6D30  종류 6
    .addr z_formation07_init_objA0C                 ; 1:6D32  종류 7: 타입 0Ch
    .addr z_formation08_init_objA0D                 ; 1:6D34  종류 8: 타입 0Dh
    .addr z_formation09_init_objA0F                 ; 1:6D36  [8]
    .addr z_formation10_init_objA10_x4              ; 1:6D38  [9]
    .addr z_formation11_init_objA11                 ; 1:6D3A  [10]
    .addr z_formation12_init_objA15                 ; 1:6D3C  [11]
    .addr z_formation13_init_objA17                 ; 1:6D3E  [12]
    .addr z_formation14_init_objA18                 ; 1:6D40  [13]
    .addr z_formation15_init_objA19                 ; 1:6D42  [14]
    .addr z_formation16_init_objA1A                 ; 1:6D44  [15]

; 분기표: spawn_obj_b_by_kind 안의 1:737B에서 쓴다.
t_1_737B:
    .addr z_objB_init_01                            ; 1:737E  종류 1: 스프라이트를 가리는 영역
    .addr z_objB_init_02                            ; 1:7380  종류 2: 영목(아이템 16h~1Bh)으로 여는 문
    .addr z_objB_init_02                            ; 1:7382  종류 3: 보스가 준 영목(1Ch~20h)으로 여는 문
    .addr z_objB_init_04                            ; 1:7384  종류 4: 보스 구역 입구 (영목 10h~15h)
    .addr z_objB_init_05                            ; 1:7386  종류 5: 보스 구역 출구
    .addr z_objB_init_06                            ; 1:7388  종류 6: 순간이동 블록 한 쌍
    .addr z_spawn_obj_b_kind_none                   ; 1:738A  종류 7: 없음
    .addr z_objB_init_08                            ; 1:738C  종류 8: 뿔 달린 큰 가면
    .addr z_objA_init_08                            ; 1:738E  [8] 종류 9 = 엔딩의 불사조. 뱅크 6이 A000h에 있을 때 실행
    .addr z_objB_init_10                            ; 1:7390  [9]
    .addr z_objB_init_11                            ; 1:7392  [10]
    .addr z_objB_init_12                            ; 1:7394  [11]
    .addr z_objB_init_12                            ; 1:7396  [12]
    .addr z_objB_init_12                            ; 1:7398  [13]
    .addr z_objB_init_15                            ; 1:739A  [14]
    .addr z_objB_init_16                            ; 1:739C  [15]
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

; 분기표: enemyB_update 안의 1:7565에서 쓴다.
t_1_7565:
    .addr z_objB_upd_01                             ; 1:7568  종류 1: 가림 영역
    .addr z_objB_upd_02                             ; 1:756A  종류 2: 영목으로 여는 문
    .addr z_objB_upd_03                             ; 1:756C  종류 3: 보스가 준 영목으로 여는 문
    .addr z_objB_upd_04                             ; 1:756E  종류 4: 보스 구역 입구
    .addr z_objB_upd_05                             ; 1:7570  종류 5: 보스 구역 출구
    .addr z_objB_upd_06                             ; 1:7572  종류 6: 순간이동 블록
    .addr z_obj_b_upd_none                          ; 1:7574  종류 7: 없음
    .addr z_objB_upd_08                             ; 1:7576  종류 8: 뿔 달린 큰 가면
    .addr z_objA_init_08                            ; 1:7578  [8] 종류 9 = 엔딩의 불사조. 뱅크 6이 A000h에 있을 때 실행
    .addr z_objB_upd_10                             ; 1:757A  [9]
    .addr z_objB_upd_11                             ; 1:757C  [10]
    .addr z_objB_upd_12                             ; 1:757E  [11]
    .addr z_objB_upd_12                             ; 1:7580  [12]
    .addr z_objB_upd_12                             ; 1:7582  [13]
    .addr z_objB_upd_15                             ; 1:7584  [14]
    .addr z_objB_upd_10                             ; 1:7586  [15]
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

; 분기표: enemy_shot_spawn 안의 1:78CA에서 쓴다.
t_1_78CA:
    .addr z_shot1_setup_given_velocity              ; 1:78CD  종류 1: 호출자가 준 속도 그대로
    .addr z_shot2_setup_aimed                       ; 1:78CF  종류 2: 플레이어 조준
    .addr z_shot3_setup_wall_pass_area13            ; 1:78D1  종류 3: 지역 13h에서 지형 통과
    .addr z_objA_30_init_motion                     ; 1:78D3  종류 4: 떨어지며 옆으로 가속

; 분기표: item_pickup 안의 1:7ED2에서 쓴다.
t_1_7ED2:
    .addr z_item_fx_counter_01_0C                   ; 1:7ED5  01h 이동 속도
    .addr z_item_fx_02_screen_clear                 ; 1:7ED7  02h 화면의 적 일괄 파괴
    .addr z_item_fx_03_invincible                   ; 1:7ED9  03h 무적
    .addr z_item_fx_04_shot_power                   ; 1:7EDB  04h 사격 단계
    .addr z_item_fx_05_ram_invincible               ; 1:7EDD  05h 몸통 공격
    .addr z_item_fx_count_only                      ; 1:7EDF  06h 큰 깃털
    .addr z_item_fx_set_timer_13                    ; 1:7EE1  07h (효과를 읽는 코드를 찾지 못함)
    .addr z_item_fx_count_only                      ; 1:7EE3  08h 깃털
    .addr z_item_fx_count_only                      ; 1:7EE5  [8]
    .addr z_item_fx_0A_0B_map                       ; 1:7EE7  [9]
    .addr z_item_fx_0A_0B_map                       ; 1:7EE9  [10]
    .addr z_item_fx_counter_01_0C                   ; 1:7EEB  [11]
    .addr z_item_fx_0D_scroll_stop                  ; 1:7EED  [12]
    .addr z_item_fx_0E_warp_ticket                  ; 1:7EEF  [13]

; 분기표: item_pickup 안의 1:7ED2에서 쓴다.
t_1_7ED2_x:
    .addr z_item_fx_counter_01_0C_x                 ; 1:7ED5  01h 이동 속도
    .addr z_item_fx_02_screen_clear_x               ; 1:7ED7  02h 화면의 적 일괄 파괴
    .addr z_item_fx_03_invincible_x                 ; 1:7ED9  03h 무적
    .addr z_item_fx_04_shot_power_x                 ; 1:7EDB  04h 사격 단계
    .addr z_item_fx_05_ram_invincible_x             ; 1:7EDD  05h 몸통 공격
    .addr z_item_fx_count_only_x                    ; 1:7EDF  06h 큰 깃털
    .addr z_item_fx_set_timer_13_x                  ; 1:7EE1  07h (효과를 읽는 코드를 찾지 못함)
    .addr z_item_fx_count_only_x                    ; 1:7EE3  08h 깃털
    .addr z_item_fx_count_only_x                    ; 1:7EE5  [8]
    .addr z_item_fx_0A_0B_map_x                     ; 1:7EE7  [9]
    .addr z_item_fx_0A_0B_map_x                     ; 1:7EE9  [10]
    .addr z_item_fx_counter_01_0C_x                 ; 1:7EEB  [11]
    .addr z_item_fx_0D_scroll_stop_x                ; 1:7EED  [12]
    .addr z_item_fx_0E_warp_ticket_x                ; 1:7EEF  [13]

; 분기표: player_state_dispatch 안의 2:868B에서 쓴다.
t_2_868B:
    .addr z_player_st0_walk                         ; 2:868E  [0] 걷기
    .addr z_player_st1_jump                         ; 2:8690  [1] 점프
    .addr z_player_st2_death                        ; 2:8692  [2] 사망
    .addr z_player_st3_drawn_in                     ; 2:8694  [3] 지형에 끌려감
    .addr z_player_st4_swim                         ; 2:8696  [4] 헤엄
    .addr z_player_st5_reset                        ; 2:8698  [5] 걷기로 되돌림

; 분기표: player_shot_update_one 안의 2:91A1에서 쓴다.
t_2_91A1_x:
    .addr z_player_shot_move_vertical_x             ; 2:91A4  [0] 타입 1: 기본탄
    .addr z_player_shot_move_vert_break_tiles_x     ; 2:91A6  [1] 타입 2: 지형을 부수는 직진탄
    .addr z_player_shot_move_vert_break_tiles_x     ; 2:91A8  [2] 타입 3: 双의 왼쪽
    .addr z_player_shot_move_vert_break_tiles_x     ; 2:91AA  [3] 타입 4: 双의 오른쪽
    .addr z_player_shot_orbit_player_x              ; 2:91AC  [4] 타입 5: 플레이어 주위 회전
    .addr z_player_shot_move_stop_vx_at_wall_x      ; 2:91AE  [5] 타입 6: 散의 왼쪽
    .addr z_player_shot_move_stop_vx_at_wall_x      ; 2:91B0  [6] 타입 7: 散의 오른쪽
    .addr z_player_shot_move_vert_break_tiles_x     ; 2:91B2  [7] 타입 8: 쓰는 무기 없음
    .addr z_player_shot_move_xy_x                   ; 2:91B4  [8]
    .addr z_player_shot_move_xy_x                   ; 2:91B6  [9]
    .addr z_player_shot_move_xy_x                   ; 2:91B8  [10]
    .addr z_player_shot_move_xy_x                   ; 2:91BA  [11]
    .addr z_player_shot_move_xy_x                   ; 2:91BC  [12]
    .addr z_player_shot_move_xy_x                   ; 2:91BE  [13]
    .addr z_player_shot15_init_then_move_x          ; 2:91C0  [14]

; 분기표: player_shot_update_one 안의 2:91A1에서 쓴다.
t_2_91A1:
    .addr z_player_shot_move_vertical               ; 2:91A4  [0] 타입 1: 기본탄
    .addr z_player_shot_move_vert_break_tiles       ; 2:91A6  [1] 타입 2: 지형을 부수는 직진탄
    .addr z_player_shot_move_vert_break_tiles       ; 2:91A8  [2] 타입 3: 双의 왼쪽
    .addr z_player_shot_move_vert_break_tiles       ; 2:91AA  [3] 타입 4: 双의 오른쪽
    .addr z_player_shot_orbit_player                ; 2:91AC  [4] 타입 5: 플레이어 주위 회전
    .addr z_player_shot_move_stop_vx_at_wall        ; 2:91AE  [5] 타입 6: 散의 왼쪽
    .addr z_player_shot_move_stop_vx_at_wall        ; 2:91B0  [6] 타입 7: 散의 오른쪽
    .addr z_player_shot_move_vert_break_tiles       ; 2:91B2  [7] 타입 8: 쓰는 무기 없음
    .addr z_player_shot_move_xy                     ; 2:91B4  [8]
    .addr z_player_shot_move_xy                     ; 2:91B6  [9]
    .addr z_player_shot_move_xy                     ; 2:91B8  [10]
    .addr z_player_shot_move_xy                     ; 2:91BA  [11]
    .addr z_player_shot_move_xy                     ; 2:91BC  [12]
    .addr z_player_shot_move_xy                     ; 2:91BE  [13]
    .addr z_player_shot15_init_then_move            ; 2:91C0  [14]

; 분기표: boss_update 안의 3:ADED에서 쓴다.
t_3_ADED:
    .addr z_boss1_control                           ; 3:ADF0  [0] 스테이지 1 보스
    .addr z_boss2_control                           ; 3:ADF2  [1] 스테이지 2 보스
    .addr z_boss3_control                           ; 3:ADF4  [2] 스테이지 3 보스
    .addr z_boss4_control                           ; 3:ADF6  [3] 스테이지 4 보스
    .addr z_boss5_control                           ; 3:ADF8  [4] 스테이지 5 보스
    .addr z_boss6_control                           ; 3:ADFA  [5] 스테이지 6 보스

; 분기표: objA_upd_01 안의 2:9A02에서 쓴다.
t_2_9A02:
    .addr z_objA01_st0_straight_end                 ; 2:9A05  단계 0: 첫 직진
    .addr z_objA01_turn_end_go_straight             ; 2:9A07  단계 1: 선회, 끝나면 짧은 직진
    .addr z_objA01_straight_end_turn_neg_xy         ; 2:9A09  단계 2: 직진, 끝나면 반대로 선회
    .addr z_objA01_turn_end_go_straight_long        ; 2:9A0B  단계 3: 선회, 끝나면 긴 직진
    .addr z_objA01_straight_end_turn_neg_xy         ; 2:9A0D  단계 4: 직진, 끝나면 반대로 선회
    .addr z_objA01_turn_end_go_straight             ; 2:9A0F  단계 5: 선회, 끝나면 짧은 직진
    .addr z_objA01_st6_turn_neg_x                   ; 2:9A11  단계 6: 직진, 끝나면 X 가속만 뒤집어 선회
    .addr z_objA01_turn_end_go_straight_long        ; 2:9A13  단계 7: 선회, 끝나면 긴 직진
    .addr z_objA01_straight_end_turn_neg_xy         ; 2:9A15  [8]
    .addr z_objA01_turn_end_go_straight             ; 2:9A17  [9]
    .addr z_objA01_straight_end_turn_neg_xy         ; 2:9A19  [10]
    .addr z_objA01_turn_end_go_straight_long        ; 2:9A1B  [11]
    .addr z_objA01_st12_fly_off                     ; 2:9A1D  [12]

; 분기표: objA_upd_0C 안의 3:A140에서 쓴다.
t_3_A140:
    .addr z_jumper_st0_wait                         ; 3:A143  상태 0: 대기
    .addr z_jumper_choose_dir                       ; 3:A145  상태 1: 방향 고르기
    .addr z_jumper_jump_up                          ; 3:A147  상태 2: 위로 도약
    .addr z_jumper_jump_down                        ; 3:A149  상태 3: 아래로 도약
    .addr z_jumper_jump_left                        ; 3:A14B  상태 4: 왼쪽 도약
    .addr z_jumper_jump_right                       ; 3:A14D  상태 5: 오른쪽 도약
    .addr z_jumper_st6_rechoose_jump                ; 3:A14F  상태 6: 착지 뒤 다시 도약

; 분기표: objA_upd_0F 안의 3:A499에서 쓴다.
t_3_A499:
    .addr z_jumper_st0_wait                         ; 3:A49C  상태 0: 대기
    .addr z_hopper_choose_dir                       ; 3:A49E  상태 1: 방향 고르기
    .addr z_hopper_long_jump_up                     ; 3:A4A0  상태 2: 위로 길게
    .addr z_hopper_long_jump_down                   ; 3:A4A2  상태 3: 아래로 길게
    .addr z_hopper_long_jump_left                   ; 3:A4A4  상태 4: 왼쪽 길게
    .addr z_hopper_long_jump_right                  ; 3:A4A6  상태 5: 오른쪽 길게
    .addr z_hopper_short_jump_up                    ; 3:A4A8  상태 6: 위로 짧게
    .addr z_hopper_short_jump_down                  ; 3:A4AA  상태 7: 아래로 짧게
    .addr z_hopper_short_jump_left                  ; 3:A4AC  [8]
    .addr z_hopper_short_jump_right                 ; 3:A4AE  [9]

; 분기표: objA_upd_11 안의 3:A6F9에서 쓴다.
t_3_A6F9:
    .addr z_wander_st0_initial_wait                 ; 3:A6FC  상태 0: 등장
    .addr z_wander_st1_choose_dir                   ; 3:A6FE  상태 1: 방향 고르기
    .addr z_wander_st2_move                         ; 3:A700  상태 2: 이동

; 분기표: objA_upd_17 안의 3:AA04에서 쓴다.
t_3_AA04:
    .addr z_jumper_st0_wait                         ; 3:AA07  [0] 잠시 대기
    .addr z_objA17_st1_blink_before_jump            ; 3:AA09  [1] 방향을 고르고, 첫 도약 전에는 점멸
    .addr z_jumper_jump_up                          ; 3:AA0B  [2] 위로 도약
    .addr z_jumper_jump_down                        ; 3:AA0D  [3] 아래로 도약
    .addr z_jumper_jump_left                        ; 3:AA0F  [4] 왼쪽으로 도약
    .addr z_jumper_jump_right                       ; 3:AA11  [5] 오른쪽으로 도약
    .addr z_jumper_st6_rechoose_jump                ; 3:AA13  [6] 다음 도약 방향을 다시 고름

; 분기표: objA_upd_1A 안의 3:AB5E에서 쓴다.
t_3_AB5E:
    .addr z_objA1A_st0_fly_until_over_player        ; 3:AB61  [0] 플레이어의 바로 위까지 비행
    .addr z_objA1A_st1_hover_attack                 ; 3:AB63  [1] 멈춰서 사격
    .addr z_objA1A_st2_rise_to_ceiling              ; 3:AB65  [2] 벽을 만날 때까지 상승
    .addr z_objA1A_st3_leave_anim                   ; 3:AB67  [3] 정해진 속도로 떠나감

; 분기표: wander_turn_toward_player_y 안의 3:A787에서 쓴다.
t_3_A787:
    .addr z_wander_set_velocity_right               ; 3:A78A  오른쪽
    .addr z_wander_set_velocity_right               ; 3:A78C  오른쪽
    .addr z_wander_set_velocity_left                ; 3:A78E  왼쪽
    .addr z_wander_set_velocity_left                ; 3:A790  왼쪽
    .addr z_wander_set_velocity_down                ; 3:A792  아래
    .addr z_wander_set_velocity_up                  ; 3:A794  위
    .addr z_wander_turn_toward_player_y             ; 3:A796  플레이어 쪽 위아래
    .addr z_wander_turn_toward_player_x             ; 3:A798  플레이어 쪽 좌우

; 분기표: objA_upd_1B 안의 3:B105에서 쓴다.
t_3_B105:
    .addr z_boss1_st0_appear                        ; 3:B108  [0] 등장 점멸
    .addr z_boss1_st1_move                          ; 3:B10A  [1] 상하좌우로 이동
    .addr z_boss1_st2_stop_and_fire                 ; 3:B10C  [2] 멈춰서 발사
    .addr z_boss1_st3_shake_choose_move             ; 3:B10E  [3] 좌우로 떨고 다음 이동 선택
    .addr z_boss1_st4_fire_in_line                  ; 3:B110  [4] 플레이어와 X가 맞을 때의 발사

; 분기표: objA_upd_1E 안의 3:B725에서 쓴다.
t_3_B725:
    .addr z_boss4_st0_blink_in                      ; 3:B728  [0] 점멸하며 등장
    .addr z_boss4_st1_wait_then_fire                ; 3:B72A  [1] 기다렸다가 7방향으로 발사
    .addr z_boss4_st2_wait_then_vanish              ; 3:B72C  [2] 기다렸다가 사라짐
    .addr z_boss4_st3_relocate                      ; 3:B72E  [3] 다음 자리로 옮김
    .addr z_boss4_st4_reappear                      ; 3:B730  [4] 다시 나타남

; 분기표: objA_upd_1F 안의 3:B91B에서 쓴다.
t_3_B91B:
    .addr z_boss5_st0_appear                        ; 3:B91E  [0] 점멸하며 등장
    .addr z_boss5_st1_pos1_choose_move              ; 3:B920  [1] 자리 1 (위 가운데)
    .addr z_boss5_st2_pos2_choose_move              ; 3:B922  [2] 자리 2 (왼쪽)
    .addr z_boss5_st3_pos3_choose_move              ; 3:B924  [3] 자리 3 (가운데)
    .addr z_boss5_st4_pos4_choose_move              ; 3:B926  [4] 자리 4 (오른쪽)
    .addr z_boss5_st5_pos5_choose_move              ; 3:B928  [5] 자리 5 (아래 가운데)
    .addr z_boss5_st6_moving                        ; 3:B92A  [6] 이동 중

t_1_6E7E_b:
    .byte 6,6,6,6,6,6,6,0,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,0,0,6,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,0,0,0,0,5,0,0,0,0,0,0,0,0,0

t_1_6E7E_x_b:
    .byte 6,6,6,6,6,6,6,0,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,0,0,6,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,0,0,0,0,5,0,0,0,0,0,0,0,0,0

t_1_6873_b:
    .byte 6,6,6,6,6,6,6,0,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,0,0,6,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,0,0,0,0,5,0,0,0,0,0,0,0,0,0,0

t_3_ADED_b:
    .byte 5,5,5,5,5,5
