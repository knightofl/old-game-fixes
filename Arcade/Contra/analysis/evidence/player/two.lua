dofile("../tools/mame/cov.lua")
local l=""; hooks[#hooks+1]=function() local s=string.format("step %d stage %d active %d lives %02X %02X st %02X %02X w1 %02X store %02X %02X",rd(0x1005),rd(0x10c6),rd(0x1015),rd(0x1081),rd(0x108d),rd(0x1201),rd(0x12c1),rd(0x1215),rd(E("K_ST",0x3b00)),rd(E("K_ST",0x3b00)+1)); if s~=l and fr>500 then l=s; print(fr,s,string.format("barrier %04X",rw(0x121a))) end end
