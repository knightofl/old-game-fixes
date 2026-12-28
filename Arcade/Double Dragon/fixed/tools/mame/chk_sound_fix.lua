local m=manager.machine; local c=m.devices[":soundcpu"]; local sp=c.spaces["program"]; local mc=m.devices[":maincpu"]; local ms=mc.spaces["program"]; local rg=m.memory.regions[":soundcpu"]
local base=rg.size==0x8000 and 0x8000 or 0
if os.getenv("K_FIX") then for a,b in ("834F:8E000A 85B6:3A3A3A6F8412 87F0:8A78 881B:D60A 83C0:170435A6A4847F2605A7A4391212"):gmatch("(%x+):(%x+)") do local n=tonumber(a,16)-base for x in b:gmatch("..") do rg:write_u8(n,tonumber(x,16)); n=n+1 end end end
local fr,reg,kon,c45=0,0,{},{}; local s=function(v) ms:write_u8(0x380e,v) end; local on={}; local noatt=0
w=sp:install_write_tap(0x2800,0x2801,"y",function(o,d) if o==0x2800 then reg=d elseif reg==8 then local h=d&7; if d>7 then kon[h]=(kon[h] or 0)+1; if (h==4 or h==5) and on[h] then noatt=noatt+1 end; on[h]=true; last=d else on[h]=nil end end end)
f=emu.add_machine_frame_notifier(function() fr=fr+1
 if fr>=120 then ms:write_u8(0xf00,0x20); ms:write_u8(0xf01,0xfe); mc.state["CC"].value=0x50; mc.state["PC"].value=0xf00 end
 if fr==180 then s(7) elseif fr>=300 and fr<1500 and fr%60==0 then s(4)
 elseif fr==1500 then print("owners",sp:read_u8(8),sp:read_u8(9),"key ons ch6",kon[6],"key on without key off ch4/5",noatt,string.format("last %02X",last)) s(0x10) elseif fr==1560 then s(0xfe) elseif fr==1600 then print("after FE: owner 6 =",sp:read_u8(8)); s(1); q=m.time:as_double()
 elseif fr==1601 then print("busy",sp:read_u8(0)) elseif fr==1700 then m:exit() end end)
