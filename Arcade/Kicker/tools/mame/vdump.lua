local m=manager.machine; local mem=m.devices[":maincpu"].spaces["program"]; local n=0
vd=emu.add_machine_frame_notifier(function() n=n+1
 if n==240 or n==300 then local f=io.open("log/vd_"..os.getenv("K_OUT")..n,"w")
  for _,r in ipairs{{0x2800,0x3400},{0x3800,0x4000}} do for a=r[1],r[2]-1 do f:write(string.format("%04X %02X\n",a,mem:read_u8(a))) end end f:close() end end)
