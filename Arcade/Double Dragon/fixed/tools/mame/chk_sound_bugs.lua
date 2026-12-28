-- counts the suspected bugs while sync.lua plays
dofile("../tools/mame/sync.lua")
local m=manager.machine; local c=m.devices[":soundcpu"]; local sp,st=c.spaces["program"],c.state; local pc=st["CURPC"]
local r=function(a) return sp:read_u8(a) end; local C={}; local function add(k) C[k]=(C[k] or 0)+1 end; local lost={}
local now=function() return m.time:as_double() end; local t0,mx,off,dead,start=0,0,nil,0,0; bt={}
local function at(a,f) bt[#bt+1]=sp:install_read_tap(a,a,"b"..a,function(o) if pc.value==a then f() end end) end
at(0x8012,function() add("loops") end)
at(0x8052,function() t0=now(); if off and r(r(0)*2+0x9000)>0 and r(r(r(0)*2+0x9000)*256+r(r(0)*2+0x9001))<0x80 then dead=dead+now()-off; off=nil end end)
at(0x8089,function() if t0>0 then if now()-t0>mx then mx=now()-t0 end; t0=0 end end)
at(0x834F,function() add("fx stop"); if r(8)~=0 then add("track 6 killed"); off=off or now() end end)
at(0x85AC,function() if r(0x4b)==7 then add("fx end"); if r(6)~=0 and r(0x76+14)>0 then add("ch4 key off lost") end; if r(7)~=0 and r(0x76+15)>0 then add("ch5 key off lost") end end end)
at(0x881B,function() add("latch while busy"); local v=st["A"].value; if r(0xa)==0 then lost[string.format("%02X by %02X",v,r(0))]=(lost[string.format("%02X by %02X",v,r(0))] or 0)+1 end end)
at(0x8818,function() if r(0xa)~=0 then add("pending overwritten") end end)
at(0x880D,function() add("latch irq") end)
at(0x83CB,function() add("key off only"); if r(st["Y"].value)&0x7f~=0 then add("EVENT LOST"); print("event lost ch",r(0x4b),"song",r(2+r(0x4b)),now()) end end)
at(0x8917,function() add("sample 0 cut") end); at(0x8921,function() add("sample 1 cut") end)
bs=emu.add_machine_stop_notifier(function() local d=dead+(off and now()-off or 0); for k,v in pairs(C) do print(k,v) end; for k,v in pairs(lost) do print("lost",k,v) end
 print("seconds",now(),"track 6 silent s",d,"longest song start ms",mx*1000) end)
