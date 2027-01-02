# 원본을 켜 두고 저절로 나오는 데모 3편의 매 틱 RAM(C000h~F1FFh)과 R 레지스터 난수를 적는다. 환경변수: VOUT DSECS
set renderer none
set throttle off
set f [open $::env(VOUT)/ticks.bin wb]; fconfigure $f -translation binary
set r [open $::env(VOUT)/r.txt w]
set m [open $::env(VOUT)/mem.bin wb]; fconfigure $m -translation binary
set n 0
proc demo {} { expr {([debug read memory 0xC102] & 1) && [debug read memory 0xC100] == 2} }
debug set_bp 0x63D5 {[demo]} { if {$n == 0} { puts -nonewline $m [debug read_block memory 0 0x8000]; close $m }; puts -nonewline $f [debug read_block memory 0xC000 0x3200]; incr n }
foreach a {0x92D6 0x982F 0x9BB5 0xA568 0xA88F} { debug set_bp $a "\[demo\] && \[debug read memory [expr {$a-1}]\] == 0x5F" "puts \$r \"\$n [format %04X $a] \[reg a\]\"" }
after time $::env(DSECS) { close $f; close $r; puts stderr "틱 $n"; exit }
after realtime 900 { close $f; close $r; puts stderr "시간 초과 $n"; exit }
