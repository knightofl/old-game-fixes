-- Fingerprint of every frame for comparing two builds of the arcade ROMs (relocation, bug fixes) -> log/<K_TAG>.frames
-- video, palette (without sprite palette row 5: palette set 0 has a null pointer there and copies RAM $0000-$001F, stack leftovers included), sprite RAM, all hardware writes; K_MODE=idle: attract mode only, K_MODE=play: the inputs of sync.lua (all its variables)
local m = manager.machine; local mem = m.devices[":maincpu"].spaces["program"]; local snd = m.devices[":soundcpu"].spaces["program"]
local f = io.open("log/" .. os.getenv("K_TAG") .. ".frames", "w"); local h, n = 0, 0; fk = {}
local function mix(v) h = ((h ~ v) * 16777619 + 1) & 0xffffffff end
fk[1] = mem:install_write_tap(0x3808, 0x380f, "hw", function(o, d) mix(o); mix(d) end)
fk[2] = snd:install_write_tap(0x2800, 0x2801, "ym", function(o, d) mix(o); mix(d) end)
fk[3] = snd:install_write_tap(0x3800, 0x3807, "ad", function(o, d) mix(o); mix(d) end)
-- K_ITEMFIX=address of items_place: mission index 3, and 4 after the last boss, get the item list of index 2. The original takes RAM for a list there (b0:78B3), pointers included, so moved code cannot give the same game
local ip = tonumber(os.getenv("K_ITEMFIX") or "", 16); if ip then local c = m.devices[":maincpu"]
  fk[4] = mem:install_read_tap(0x0b04, 0x0b04, "it", function(o, d) local pc = c.state["PC"].value; if (d == 3 or d == 4) and pc >= ip and pc < ip + 0x20 and (mem:read_u8(0x3a) >> 5) == 0 then return 2 end end) end
if os.getenv("K_MODE") ~= "idle" then dofile("../tools/mame/sync.lua") end
fpn = emu.add_machine_frame_notifier(function() n = n + 1; local v = 0
  for _, r in ipairs { { 0x1000, 0x10cf }, { 0x10e0, 0x12cf }, { 0x12e0, 0x13ff }, { 0x1800, 0x1fff }, { 0x2800, 0x2fff }, { 0x3000, 0x37ff } } do
    for w in mem:read_range(r[1], r[2], 8):gmatch("........") do v = ((v ~ string.unpack("<i8", w)) * 1099511628211 + 1) end end
  f:write(string.format("%d %016x %08x pass=%s mission=%d\n", n, v, h, tostring(sync_n or 0), mem:read_u8(0x36))) end)
fps = emu.add_machine_stop_notifier(function() f:close() end)
