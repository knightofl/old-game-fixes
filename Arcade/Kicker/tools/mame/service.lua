local m=manager.machine; local mem=m.devices[":maincpu"].spaces["program"]
m.ioport.ports[":DSW3"].fields["Service Mode"].user_value=0
local fr,last=0,""
n=emu.add_machine_frame_notifier(function() fr=fr+1
  m.ioport.ports[":SYSTEM"].fields["1 Player Start"]:set_value((fr>800 and fr%200<8) and 1 or 0)
  local s=string.format("main=%d page=%d step=%d",mem:read_u8(0x2a02),mem:read_u8(0x2a0d),mem:read_u8(0x2a0e))
  if fr>780 and s~=last then print(fr,s); last=s end end)
