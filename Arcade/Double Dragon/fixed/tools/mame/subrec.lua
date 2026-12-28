-- shared RAM before and after each pass of the sprite CPU -> log/w_snd.sub (1024 bytes per NMI); sync.lua plays. Also: used sets/poses, objects, sprites, time
dofile("../tools/mame/sync.lua")
local m=manager.machine; local c=m.devices[":sub"]; local sp,pc=c.spaces["program"],c.state["CURPC"]
local f=io.open("log/w_snd.sub","wb"); local use={}; local mo,ms,mt,t0,n=0,0,0,0,0; local ml={}
local function rd() return sp:read_range(0x8000,0x81ff,8) end
local pre
s1=sp:install_read_tap(0xc036,0xc036,"a",function(o) if pc.value==o then pre=rd(); t0=m.time:as_double()
 local k=pre:byte(1); if (k>>3)>mo then mo=k>>3 end
 for i=0,(k>>3)-1 do local s,p=pre:byte(2+8*i),pre:byte(3+8*i); local q=string.format("%02X %02X",s&127,p&127); use[q]=(use[q] or 0)+1 end end end)
s2=sp:install_read_tap(0xc039,0xc039,"b",function(o) if pc.value==o and pre then local q=rd(); n=n+1; if n%(tonumber(os.getenv("K_EVERY") or 1))==0 then f:write(pre,q) end
 local v=q:byte(0x1fe); if v>ms then ms=v end; local t=m.time:as_double()-t0; if t>mt then mt=t end; pre=nil end end)
sx=emu.add_machine_stop_notifier(function() f:close(); local g=io.open("log/w_snd.use","a"); for q,v in pairs(use) do g:write(q," ",v,"\n") end; g:close()
 print("NMIs",n,"most objects",mo,"most sprites",ms,"longest ms",mt*1000) end)
