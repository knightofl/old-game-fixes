-- Both machines, nobody touches the controls: pictures at the passes K_SHOTS of the first attract demo (pass = write of frame_count), with position of the players
local m = manager.machine; local pce = m.system.name == "pce"; local mem = m.devices[":maincpu"].spaces["program"]; local off = pce and 0x1F0000 or 0
local want, last = {}, 0; for n in (os.getenv("K_SHOTS") or "100,300,600"):gmatch("%d+") do want[tonumber(n)] = true; last = math.max(last, tonumber(n)) end
local n, c, wait = 0, -1, 0
f = emu.add_machine_frame_notifier(function() local a = mem:read_u8(off + 0x3A2); if a < 0x80 then return end
  local v = mem:read_u8(off + 0x51); if v ~= c then n = n + 1; c = v
    if want[n] then m.video:snapshot(); print("shot", n, "frame", m.time:as_double(), string.format("in_game %02X fc %02X cam %04X %04X p1 y %04X z %04X pose %02X p2 y %04X z %04X", mem:read_u8(off + 0x26), v, mem:read_u16(off + 0x3c), mem:read_u16(off + 0x3e), mem:read_u16(off + 0x3a8), mem:read_u16(off + 0x3aa), mem:read_u8(off + 0x3a4), mem:read_u16(off + 0x406), mem:read_u16(off + 0x408))) end end
  if n > last then m:exit() end end)
