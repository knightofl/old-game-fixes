; 하드웨어 자리를 대신하는 램 변수와, 손으로 쓴 화면/소리 처리의 이름들
HAL_DSW1  = $80          ; 서서 하는 기계, 보너스 목숨 10,000점, 목숨 3
HAL_DSW2  = $FF          ; 동전 하나에 크레딧 하나
HAL_DSW3  = $00          ; 난이도 가장 쉬움, 제목 화면에 연도 표시

; $3060~: 화면 처리
dirty_txt = $3060        ; 글자 층에서 고친 줄 표시 32칸
dirty_map = $3080        ; 건물 층에서 고친 줄 표시 32칸
SCR1_X    = $30A0
SCR1_Y    = $30A1
SCR2_X    = $30A2
SCR2_Y    = $30A3
SCR3_X    = $30A4
SCR3_Y    = $30A5
COLBANK1  = $30A6
COLBANK2  = $30A7
VIDMODE   = $30A8
CONTROL   = $30A9
WATCHDOG  = $30AA
IN_P1     = $30AB        ; 아케이드 모양의 조작 비트(누르면 0): 0 왼쪽 1 오른쪽 2 아래 3 위 4 총 5 점프
IN_P2     = $30AC
IN_SYS    = $30AD        ; 비트4, 5 동전, 비트6 1인용, 비트7 2인용 시작(누르면 0)
IN_MISC   = $30AE        ; 비트4 서비스 동전(누르면 1), 비트5 틸트(기울면 0)
.global hal_maprow_read, hal_map_row, hal_dirty_de, hal_dirty_hl, hal_dirty_credit, hal_dirty_all, hal_dirty_map12, hal_dirty_action
.global hal_smoke_font, hal_map_tile2, hal_spr_copy, hal_load_gfx, hal_set_palette, hal_secret, hal_bcd_add3, hal_score_line
.global hal_rope_put, hal_ay0_write, hal_snd_cmd, rt_exx, rt_ldir, rt_lddr
