dofile("../tools/mame/lib.lua")
hooks[1]=function() if fr>520 and fr%400==0 then local t={}
 for x=0x19c0,0x1d3f,0x18 do if rd(x-0x10)~=0 and rd(x+4)<8 then t[#t+1]=string.format("%04X:t%02X st%02X s%02X h%02X v%02X hp%02X",x,rd(x-0xf),rd(x-0x10),rd(x-0xe),rd(x-0xc),rd(x-0xa),rd(x+0x1a)) end end
 for x=0x1660,0x18ff,0x48 do if rd(x-0x10)~=0 then t[#t+1]=string.format("F%04X:t%02X st%02X s%02X h%02X v%02X hp%02X",x,rd(x-0xf),rd(x-0x10),rd(x-0xe),rd(x-0xc),rd(x-0xa),rd(x+0x2e)) end end print(fr,string.format("P st%02X %02X h%02X v%02X lock%02X time %02X%02X",rd(0x1200),rd(0x1201),rd(0x1204),rd(0x1206),rd(0x10e3),rd(0x3b1e),rd(0x3b1f)),table.concat(t," | ")) end end
