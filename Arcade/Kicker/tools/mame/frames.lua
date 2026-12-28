-- Per-frame fingerprint (video, colour, sprite RAM, hardware writes) for comparing two builds.
-- K_MODE = play (trace.lua's scripted player) | idle | service ; K_OUT = output name
local m = manager.machine; local mem = m.devices[":maincpu"].spaces["program"]
local f = io.open("log/" .. os.getenv("K_OUT") .. ".frames", "w")
local h, n = 0, 0; keep = {}   -- global: a collected tap stops firing
local function mix(v) h = ((h ~ v) * 16777619 + 1) & 0xffffffff end
for _, a in ipairs { 0x0000, 0x0800, 0x1000, 0x1800, 0x2000 } do
  keep[#keep + 1] = mem:install_write_tap(a, a, "hw", function(o, d, k) mix(o); mix(d) end)
end
local mode = os.getenv("K_MODE") or "play"
if mode == "service" then m.ioport.ports[":DSW3"].fields["Service Mode"].user_value = 0 end
fpn = emu.add_machine_frame_notifier(function()
  n = n + 1
  local v = 0
  for a = 0x3800, 0x3ffe, 2 do v = ((v ~ mem:read_u16(a)) * 16777619 + 1) & 0xffffffff end
  for _, b in ipairs { 0x2800, 0x3000 } do
    for a = b, b + 0x2e, 2 do v = ((v ~ mem:read_u16(a)) * 16777619 + 1) & 0xffffffff end end
  f:write(string.format("%d %08x %08x main=%d sub=%d stage=%d loop=%d boss=%d\n", n, v, h, mem:read_u8(0x2a02),
    mem:read_u8(0x2a08), mem:read_u8(0x2a79), mem:read_u8(0x2a7a), mem:read_u8(0x2a98)))
  if mode == "service" then
    m.ioport.ports[":SYSTEM"].fields["1 Player Start"]:set_value((n > 800 and n % 200 < 8) and 1 or 0) end
end)
if mode == "play" then dofile(os.getenv("K_ROOT") .. "/tools/mame/trace.lua") end
fpstop = emu.add_machine_stop_notifier(function() f:close() end)
