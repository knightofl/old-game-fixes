# 구역에 들어간 직후의 VRAM·팔레트·RAM과, 같은 스테이지 안에서 옮길 때의 RAM 앞뒤를 저장한다.
# 환경변수: AOUT(폴더) A1(첫 구역) A2(옮겨 갈 구역) APOS(옮길 때의 스크롤 위치) ARNG
set renderer none
set throttle off
set o $::env(AOUT); set pend 0; set stage 0
proc rb {a} { debug read memory $a }
proc wb {a v} { debug write memory $a [expr {$v & 255}] }
proc sv {n d s} { set f [open $::o/$n wb]; fconfigure $f -translation binary; puts -nonewline $f [debug read_block $d 0 $s]; close $f }
proc ram {n} { set f [open $::o/$n wb]; fconfigure $f -translation binary; puts -nonewline $f [debug read_block memory 0xC000 0x3200]; close $f }
proc go {} { keymatrixdown 8 1; after time 0.3 {keymatrixup 8 1; after time 0.7 chk} }
proc chk {} { if {[rb 0xC100]==5 && [rb 0xC102]%2==0} { set ::pend 1 } else go }
proc jump {a pos x y} {
    wb 0xC486 $a; wb 0xC487 $pos; wb 0xC488 [expr {$pos >> 8}]; wb 0xC489 $y; wb 0xC48A $x; wb 0xC48B 0; wb 0xC485 0x80
}
debug set_bp 0x5C38 {} {
    if {$::pend == 1} { jump $::env(A1) 0x1F 0x80 0x80; set ::pend 0; set ::stage 1 } elseif {$::stage == 1 && [rb 0xC480] == $::env(A1) && [rb 0xC485] < 128} {
        ram a[format %02d $::env(A1)]_ram.bin; sv a[format %02d $::env(A1)]_vram.bin "physical VRAM" 0x20000; sv a[format %02d $::env(A1)]_pal.bin "VDP palette" 32
        set ::stage 2; after time 3 {set ::stage 3}
    } elseif {$::stage == 3} { jump $::env(A2) $::env(APOS) 0x0E 0xA0; set ::stage 4 }
    wb 0xC4E2 1
}
debug set_bp 0x64CB {} { if {$::stage == 4} { ram 00000_area_in.bin; set ::stage 5 } }
debug set_bp 0x43BD {} { if {$::stage == 5} {
    ram 00000_area_out.bin
    sv a[format %02d $::env(A2)]_vram.bin "physical VRAM" 0x20000; sv a[format %02d $::env(A2)]_pal.bin "VDP palette" 32; ram a[format %02d $::env(A2)]_ram.bin
    puts stderr ok; exit } }
after time 14 go
after realtime 100 { puts stderr "timeout stage=$::stage area=[rb 0xC480]"; exit }
