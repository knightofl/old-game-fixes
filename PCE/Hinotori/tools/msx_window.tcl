# 원본의 창 화면을 뜬다. 환경변수: VOUT(출력 폴더) ST(상태 번호) WAITS(창을 연 뒤 기다릴 초) POKES("주소=값 ...")
set renderer none
set throttle off
proc go {} { keymatrixdown 8 1; after time 0.3 {keymatrixup 8 1; after time 0.7 chk} }
proc chk {} { if {[debug read memory 0xC100]==5 && [debug read memory 0xC102]%2==0} { after time 0.6 {debug set_bp 0x5C38 {} openwin} } else go }
proc openwin {} {
    if {[info exists ::opened]} return; set ::opened 1
    foreach p $::env(POKES) { lassign [split $p =] a v; debug write memory 0x$a 0x$v }
    debug write memory 0xC100 $::env(ST); debug write memory 0xC101 0
    after time $::env(WAITS) dump
}
proc save {n d s o} { set f [open $::env(VOUT)/$n.bin wb]; fconfigure $f -translation binary; puts -nonewline $f [debug read_block $d $o $s]; close $f }
proc dump {} {
    save vram "physical VRAM" 0x20000 0; save pal "VDP palette" 32 0; save regs "VDP regs" 64 0; save ram memory 0x3200 0xC000
    exit
}
after time 14 go
after realtime 110 exit
