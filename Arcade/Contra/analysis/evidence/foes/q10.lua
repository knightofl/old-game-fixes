local n=0
hooks[#hooks+1]=function() for x=0x1660,0x18ff,0x48 do local t=rd(x-0xf); if rd(x-0x10)>0x7f and (t==0x16 or t==0x17) and rd(x-0xc)>0x20 and rd(x-0xc)<0xd0 and rd(0x1005)==4 then inc("foe "..t); if n<8 and fr%12==0 then n=n+1; say("foe %02X at %02X,%02X",t,rd(x-0xc),rd(x-0xa)); m.video:snapshot() end end end end
