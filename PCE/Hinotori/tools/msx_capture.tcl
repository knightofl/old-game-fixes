# openMSX에서 원본 루틴의 실행 전후 RAM과 소요 시간을 기록한다.
# 환경변수: CAP_OUT(출력 폴더) CAP_AREA(시작 구역) CAP_SECS CAP_EVERY(몇 틱마다 스냅숏) CAP_WEAPON
set out $::env(CAP_OUT); set secs $::env(CAP_SECS); set every $::env(CAP_EVERY)
set area $::env(CAP_AREA); set weapon $::env(CAP_WEAPON)
file mkdir $out
set PY 0; set PX 0; set DY 0; set DX 0; set RAMT 0
if {[info exists env(CAP_ADDR)]} { lassign $env(CAP_ADDR) PY PX DY DX RAMT VS }
set renderer none
set throttle off
set tick 0; set phase 0; set started 0; set t0 0; set grab 0; set n 0
expr {srand(1000 + $area + 100*([info exists env(CAP_SEED)] ? $env(CAP_SEED) : 0))}
set tlog [open $out/times.csv w]
puts $tlog "tick,seg,us,isr,area,state"
proc rb {a} { debug read memory $a }
proc ram {} { debug read_block memory 0xC000 0x3200 }
proc save {name} {
    set f [open $::out/$name wb]; fconfigure $f -translation binary
    puts -nonewline $f [ram]; close $f
}
# 구간 경계: 이름, 시작 PC, 끝 PC (모두 play_update 안의 call 자리)
set segs {
    {scroll 0x5C6F 0x5C72} {spawn 0x5C75 0x5C7E} {enemyA 0x5C7E 0x5C81} {eshot 0x5C81 0x5C84}
    {player 0x5C84 0x5C87} {weapon 0x5C87 0x5C8A} {sprites 0x5C8A 0x5C96}
    {enemyB 0x5C96 0x5C9C} {collide 0x5C9C 0x5C9F} {items 0x5C9F 0x5CA5} {upload 0x5CA5 0x5CA8} {all 0x5C38 0x5CA8}
}
array set st {}
proc wb {a v} { debug write memory $a [expr {$v & 255}] }
proc rnd {n} { expr {int(rand()*$n)} }
# CAP_FUZZ: 드문 경로를 태우려고 구간 직전의 RAM을 고친다. 고친 뒤를 "앞" 스냅숏으로 저장하므로 비교는 유효하다.
proc fuzz {s} {
    # 랭크 0이면 적이 쏘지 않으므로 폴더(구역)마다 다른 랭크를 넣는다
    if {$s in {enemyA eshot}} { wb 0xC4AA [expr {1 + ($::area + $::tick/200) % 7}] }
    if {$s eq "enemyA" && [rnd 6] == 0} {      ;# 사격 타이머를 곧 끝나게
        for {set k 0} {$k < 10} {incr k} { set o [expr {0xD700 + 128*$k}]; if {[rb $o]} { wb [expr {$o+0x61}] 1 } }
    }
    if {$s eq "eshot" && [rnd 25] == 0} {      ;# 적 탄을 직접 만든다
        set k [rnd 8]; set o [expr {0xDC00 + 128*$k}]
        if {[rb $o] == 0 && [rb [expr {0xE65C + 4*$k}]] == 0xE0} {
            for {set j 0} {$j < 0x30} {incr j} { wb [expr {$o+$j}] 0 }
            foreach {j v} [list 0 [expr {1+[rnd 4]}] 3 [expr {16+[rnd 176]}] 5 [expr {16+[rnd 220]}] 6 1 7 [rnd 256] 8 [expr {[rnd 5]-2}] \
                9 [rnd 256] 10 [expr {[rnd 5]-2}] 11 [rnd 2] 12 [rnd 32] 14 [rnd 32] 16 0x3C 17 [rnd 2] 32 1 33 [expr {0x34 + 4*$k}] 37 10] { wb [expr {$o+$j}] $v }
            wb [expr {0xE65C + 4*$k}] 0xE1
        }
    }
    if {$s eq "collide" && [rnd 3] == 0} {
        set y [rb $::PY]; set x [rb $::PX]
        set shot [expr {0xCA00 + 32*[rnd 6]}]
        if {[rnd 2] && [rb $shot]} { set y [rb [expr {$shot+3}]]; set x [rb [expr {$shot+5}]] }
        for {set k 0} {$k < 10} {incr k} {
            set o [expr {0xD700 + 128*$k}]
            if {[rb $o] && [rnd 2]} { wb [expr {$o+3}] [expr {$y+[rnd 9]-4}]; wb [expr {$o+5}] [expr {$x+[rnd 9]-4}] }
        }
        for {set k 0} {$k < 8} {incr k} {
            set o [expr {0xDC00 + 128*$k}]
            if {[rb $o] && [rnd 4] == 0} { wb [expr {$o+3}] [expr {[rb $::PY]+[rnd 9]-8}]; wb [expr {$o+5}] [expr {[rb $::PX]+[rnd 9]-4}] }
        }
        if {[rnd 4] == 0} { wb $::RAMT [rnd 3] }
        if {[rnd 3] == 0} { wb 0xC858 0 }
        if {[rnd 3] == 0} {
            set o [expr {0xCC00 + 16*[rnd 16]}]
            wb $o 3; wb [expr {$o+1}] [expr {1+[rnd 14]}]
            wb [expr {$o+2}] [expr {[rb $::DY]-12+[rnd 8]-4}]; wb [expr {$o+3}] [expr {[rb $::DX]-12+[rnd 8]-4}]
        }
    }
    if {[info exists ::env(CAP_POS)]} {       ;# 문 열쇠를 주고, 가끔 사망 상태로
        if {$s eq "enemyB" && [rnd 100] < 3} { for {set k 0xC88C} {$k < 0xC8D0} {incr k} { wb $k 1 } }
        if {$s eq "player" && [rnd 900] == 0} { wb 0xC800 2 }
    }
    if {[info exists ::env(CAP_BOSS)] && $s eq "enemyA"} {      ;# 영혼을 다 준다. 한참 싸운 뒤 가끔 보스의 HP를 2로
        for {set k 0xC8DC} {$k < 0xC8F0} {incr k 4} { wb $k 1 }
        if {[rnd 500] == 0} { for {set k 0} {$k < 10} {incr k} {
            set o [expr {0xD700 + 128*$k}]; if {[rb $o] >= 0x1B && [rb $o] <= 0x20} { wb [expr {$o+0x12}] 2 } } }
    }
    if {[info exists ::env(CAP_TYPES)]} {
        if {$s eq "player" && [rnd 150] == 0 && [rb 0xC800] == 0} { wb 0xC800 3; wb 0xC801 0 }      ;# 끌려 들어가는 연출
        if {$s eq "enemyB" && [rnd 60] == 0} {       ;# 석상이 사라지며 적을 치움
            set o [expr {0xD000 + 128*[rnd 8]}]; if {[rb $o]} { wb $o 15; wb [expr {$o+1}] 2 }
        }
    }
    if {$s eq "player" && [rnd 4] == 0} { wb 0xC4E2 0; if {[rnd 60] == 0} { wb 0xC834 0xFF } }
    if {$s eq "weapon"} {      ;# 날아가는 탄 밑의 타일을 부서지는 지형으로 (구간이 끝나면 되돌린다)
        set k [expr {0xCA00 + 32*[rnd 6]}]
        if {[rb $k] && [rnd 3] == 0} {
            set r [expr {0xE000 + ((([rb $::VS] + [rb [expr {$k+3}]]) & 255) / 8) * 32 + [rb [expr {$k+5}]] / 8}]
            set t [expr {0xC900 + [rb $r]}]; set ::undo [list $t [rb $t]]
            wb $t [lindex {0x51 0x61 0x04} [rnd 3]]
        }
    }
}
# CAP_TYPES: 구간이 시작되기 전에 원본의 object_a_alloc(6D62h)을 불러 목록의 종류를 만든다
set made 0
proc make {} {
    set sp [expr {[reg sp] - 2}]; wb $sp 0x7E; wb [expr {$sp+1}] 0x5C
    reg sp $sp; reg c [lindex $::env(CAP_TYPES) [rnd [llength $::env(CAP_TYPES)]]]
    reg de [expr {(32 + [rnd 190])*256 + 24 + [rnd 120]}]; reg pc 0x6D62; set ::made 1
}
proc seg_in {s} {
    if {$s eq "enemyA" && [info exists ::env(CAP_TYPES)]} {
        if {$::made} { set ::made 0 } elseif {[rnd 25] == 0} { make; return }
    }
    if {[info exists ::env(CAP_FUZZ)]} { fuzz $s }
    set ::st($s) [list [machine_info time] [rb 0xC130]]
    if {$s in {spawn enemyA eshot player weapon sprites enemyB collide items}} {
        set ::before [ram]; set ::hot {}; set ::rstream {}; set ::sreq {}
        # rnd(987Fh)가 읽을 메모리: 카운터 다음 주소부터 32바이트
        set c [expr {([rb 0x$::env(CAP_RND)] | [rb [expr 0x$::env(CAP_RND)+1]] << 8) + 1}]
        set ::rnds {}
        for {set k 0} {$k < 32} {incr k} { lappend ::rnds [rb [expr {($c + $k) & 0xFFFF}]] }
    }
}
# CAP_RARE: "이름 주소" 목록 파일. 여기 적힌 루틴이 돈 구간은 루틴마다 CAP_MAX번까지 저장한다.
set rstream {}; foreach a {0x92D6 0x982F 0x9BB5 0xA568 0xA88F} { debug set_bp $a {} { lappend ::rstream [reg a] } }
set sreq {}; foreach a {0x41AC 0x41C1} { debug set_bp $a {} { lappend ::sreq [reg a] } }      ;# 사운드 요청 번호
set undo {}; set before {}; set hot {}
array set got {}
if {[info exists env(CAP_RARE)]} {
    set f [open $env(CAP_RARE)]
    foreach {nm ad} [read $f] { set got($nm) 0; debug set_bp 0x$ad {} "lappend ::hot $nm" }
    close $f
}
proc seg_out {s} {
    if {![info exists ::st($s)]} return
    lassign $::st($s) t c
    set dt [expr {([machine_info time] - $t) * 1e6}]
    puts $::tlog [format "%d,%s,%.1f,%d,%d,%d" $::tick $s $dt [expr {[rb 0xC130] != $c}] [rb 0xC480] [rb 0xC800]]
    if {$s in {spawn enemyA eshot player weapon sprites enemyB collide items}} {
        set want $::grab
        foreach h [lsort -unique $::hot] { if {$::got($h) < $::env(CAP_MAX)} { incr ::got($h); set want 1 } }
        if {$want} {
            set f [open $::out/[format %05d_%s_in.bin $::tick $s] wb]; fconfigure $f -translation binary
            puts -nonewline $f $::before
            puts -nonewline $f [binary format c* $::rnds]
            puts -nonewline $f [binary format c16 [concat [lrange $::rstream 0 15] {0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0}]]
            puts -nonewline $f [binary format cc15 [llength $::sreq] [concat [lrange $::sreq 0 14] {0 0 0 0 0 0 0 0 0 0 0 0 0 0 0}]]; close $f
            save [format %05d_%s_out.bin $::tick $s]
        }
        set ::hot {}
        if {[llength $::undo]} { wb {*}$::undo; set ::undo {} }
    }
    unset ::st($s)
}
set pend 0
debug set_bp 0x5C38 {} { if {$::pend} { set ::pend 0; jump }; incr ::tick; set ::grab [expr {$::tick % $::every == 0}]; steer }
foreach e $segs { lassign $e s a b
    debug set_bp $b {} "seg_out $s"
    debug set_bp $a {} "seg_in $s"
}
# 무작위 조작. 행 8: 우 하 상 좌 . . . SPACE / 행 4: M
proc steer {} {
    if {![info exists ::env(CAP_FUZZ)] || [rnd 4]} { debug write memory 0xC4E2 1 } ;# 피격 무효
    if {$::weapon >= 0} { debug write memory 0xC840 $::weapon }
    if {$::tick % 12 == 1} {
        keymatrixup 8 0xFF; keymatrixup 4 0xFF
        set d [expr {int(rand()*9)}]
        if {$d < 8} { keymatrixdown 8 [lindex {0x80 0xA0 0x20 0x30 0x10 0x50 0x40 0xC0} $d] }
        if {rand() < 0.2} { keymatrixdown 4 0x04 }
    }
    if {$::tick % 6 == 2} { keymatrixdown 8 1 } elseif {$::tick % 6 == 5} { keymatrixup 8 1 }
}
proc start {} { keymatrixdown 8 1; after time 0.3 {keymatrixup 8 1; after time 0.7 maybe} }
proc maybe {} {
    if {[rb 0xC100] == 5 && [rb 0xC102] % 2 == 0} { set ::pend 1 } else { start }
}
# 재시작 기록을 바꿔 원하는 구역으로 옮긴다 (게임의 구역 변경 경로를 그대로 쓴다)
proc jump {} {
    set ::started [machine_info time]
    debug write memory 0xC486 $::area
    debug write memory 0xC487 [expr {[info exists ::env(CAP_POS)] ? $::env(CAP_POS) : 0x1F}]; debug write memory 0xC488 0
    debug write memory 0xC489 0x80; debug write memory 0xC48A 0x80; debug write memory 0xC48B 0
    debug write memory 0xC485 0x80
    after time $::secs { close $::tlog; puts stderr "done ticks=$::tick area=[rb 0xC480] state=[rb 0xC100]"; exit }
}
after time 14 start
after realtime 280 { puts stderr "timeout state=[rb 0xC100] tick=$::tick"; exit }
