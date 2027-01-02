# 사운드 드라이버의 호출마다 앞뒤의 C000h~C0FFh와 PSG 레지스터를 저장한다.
# 환경변수: SOUT(파일) SSEED SSECS SLIST(요청할 번호 목록) SGAP(번호 사이의 틱)
# 기록 = 종류(0 틱, 1 요청), 번호, 앞 RAM 256, 앞 R0~R15, 뒤 RAM 256, 뒤 R0~R15 (546바이트)
set renderer none
set throttle off
expr {srand(77 + $::env(SSEED))}
proc rnd {n} { expr {int(rand()*$n)} }
proc wb {a v} { debug write memory $a $v }
proc snap {} { return "[debug read_block memory 0xC000 256][debug read_block {PSG regs} 0 16]" }
set f [open $::env(SOUT) wb]; fconfigure $f -translation binary
set on 0; set n 0; set forced 0; set idx 0; set cur 0
proc call {a} {          ;# 드라이버를 부르기 직전에 snd_request(A)를 먼저 부르고 돌아오게 한다
    set sp [expr {[reg sp] - 2}]; wb $sp 0x73; wb [expr {$sp + 1}] 0x40
    reg sp $sp; reg a $a; reg pc 0x9400; set ::forced 1
    set ::rq [snap]; set ::rn $a
}
debug set_bp 0x4073 {} {
    if {!$::on} { return }
    if {$::forced} {
        puts -nonewline $::f "[binary format cc 1 $::rn]$::rq[snap]"; set ::forced 0
    } else {
        if {$::n % $::env(SGAP) == 0 && $::idx < [llength $::env(SLIST)]} { set ::cur [lindex $::env(SLIST) $::idx]; incr ::idx; call $::cur; incr ::n; return }
        set r [rnd 400]
        if {$r < 12} { call [expr {1 + [rnd 0x36]}]; incr ::n; return }
        if {$r == 20} { wb 0xC0F7 1 }
        if {$r > 380} { wb 0xC0F7 0 }
        if {$r == 21} { wb 0xC0F1 1 }
        if {$r == 22 && [rnd 4] == 0} { wb 0xC0F4 $::cur }
        if {$r == 23 && [rnd 3] == 0} { call 0x4C; incr ::n; return }
        if {$r == 24 && [rnd 3] == 0} { call 0x70; incr ::n; return }
    }
    incr ::n; set ::tk [snap]
}
debug set_bp 0x4076 {} { if {$::on && [info exists ::tk]} { puts -nonewline $::f "[binary format cc 0 0]$::tk[snap]"; unset ::tk } }
after time 8 { set ::on 1 }
after time [expr {8 + $::env(SSECS)}] { close $::f; puts stderr "ticks $::n"; exit }
