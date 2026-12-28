local m=manager.machine; local cpu=m.devices[":maincpu"]; local mem=cpu.spaces["program"]
for t,p in pairs(m.ioport.ports) do for n,f in pairs(p.fields) do print("FIELD",t,n) end end
local function press(tag,name,v) m.ioport.ports[tag].fields[name]:set_value(v) end
local fr=0
notifier=emu.add_machine_frame_notifier(function()
  fr=fr+1
  if fr==1300 then press(":SYSTEM","Coin 1",1) elseif fr==1310 then press(":SYSTEM","Coin 1",0)
  elseif fr==1400 then press(":SYSTEM","1 Player Start",1) elseif fr==1410 then press(":SYSTEM","1 Player Start",0) end
  if fr%200==0 then print(string.format("f%d main=%d attract=%d sub=%d credits=%d game=%d PC=%04X",fr,mem:read_u8(0x2a02),mem:read_u8(0x2a05),mem:read_u8(0x2a08),mem:read_u8(0x2a21),mem:read_u8(0x2a1e),cpu.state["PC"].value)) end
  if fr==700 or fr==1250 or fr==1900 or fr==2400 then m.video:snapshot() end
end)
