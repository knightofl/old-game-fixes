# 원본에 암호를 키보드로 직접 넣고 결과 RAM을 읽는다. 환경변수: PW
set renderer none
set throttle off
proc rb {a} { debug read memory $a }
proc key {r b} { keymatrixdown $r $b; after time 0.15 "keymatrixup $r $b" }
proc go {} { key 8 1; after time 1 chk }
proc chk {} { if {[rb 0xC100]==5 && [rb 0xC102]%2==0} { after time 0.6 p1 } else go }
proc p1 {} { key 6 0x20; after time 1.5 p2 }
proc p2 {} { puts stderr "일시정지 상태 [rb 0xC100].[rb 0xC101]"; key 8 2; after time 2 p3 }
proc p3 {} { puts stderr "암호 단계 [rb 0xC137]"; key 8 2; after time 2 p4 }
proc p4 {} { puts stderr "입력 단계 [rb 0xC137]"; set ::i 0; ty }
set mat {0 {0 1} 1 {0 2} 2 {0 4} 3 {0 8} 4 {0 16} 5 {0 32} 6 {0 64} 7 {0 128} 8 {1 1} 9 {1 2} A {2 64} B {2 128} C {3 1} D {3 2} E {3 4} F {3 8} G {3 16} H {3 32} I {3 64} J {3 128} K {4 1} L {4 2} M {4 4} N {4 8} O {4 16} P {4 32} Q {4 64} R {4 128} S {5 1} T {5 2} U {5 4} V {5 8} W {5 16} X {5 32} Y {5 64} Z {5 128}}
proc ty {} {
  if {$::i >= [string length $::env(PW)]} { key 7 128; after time 12 res; return }
  lassign [dict get $::mat [string index $::env(PW) $::i]] r b; key $r $b; incr ::i; after time 0.4 ty }
proc res {} {
  set s ""; for {set a 0xE982} {$a < 0xE998} {incr a} { append s [format %c [rb $a]] }
  puts stderr "RAM 상태 [rb 0xC100].[rb 0xC101] 암호단계 [rb 0xC137] 지역 [rb 0xC480] 잔기 [format %02X [rb 0xC160]] 무기 [rb 0xC840] 깃털 [rb 0xC845] 속도 [rb 0xC850] 입력 $s"
  set o ""; foreach {n a} {g_rest_bcd 0xC160 g_restart_area 0xC486 g_restart_pos 0xC487 g_restart_y 0xC489 g_restart_x 0xC48A g_rank 0xC4AA g_weapon 0xC840 g_powerup_currency 0xC845 g_item_speed_lv 0xC850 g_item_speed_lv_1 0xC851 g_shot_power 0xC85C g_keep_equip_stock 0xC870 g_area_map_uses 0xC874 g_stage_map_bits 0xC879 } { append o [format "%s=%02X " $n [rb $a]] }; puts stderr "상태값 $o"
  exit }
after time 14 go
after realtime 90 exit
