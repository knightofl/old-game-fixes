# 새 게임 시작 0.6초 뒤, player_update를 부르기 직전(5C84h)에 원본의 VRAM, RAM, 팔레트를 저장한다. 환경변수 VOUT
set renderer none
set throttle off
proc go {} { keymatrixdown 8 1; after time 0.3 {keymatrixup 8 1; after time 0.7 chk} }
proc chk {} { if {[debug read memory 0xC100]==5 && [debug read memory 0xC102]%2==0} { after time 0.6 {debug set_bp 0x5C84 {} dump} } else go }
proc dump {} {
    foreach {n d s} {vram "physical VRAM" 0x20000 pal "VDP palette" 32 regs "VDP regs" 64} { set f [open $::env(VOUT)/$n.bin wb]; fconfigure $f -translation binary; puts -nonewline $f [debug read_block $d 0 $s]; close $f }
    set f [open $::env(VOUT)/ram.bin wb]; fconfigure $f -translation binary; puts -nonewline $f [debug read_block memory 0xC000 0x3200]; close $f
    exit
}
after time 14 go
after realtime 60 exit
