-- Per-frame fingerprint for comparing two builds: video, colour and sprite RAM of both chips, hardware writes of the main CPU, YM2151 writes, some game variables. -> runtime/log/<K_OUT>.frames
dofile("../tools/mame/lib.lua")
local f = io.open("log/" .. os.getenv("K_OUT") .. ".frames", "w"); local sm = m.devices[":audiocpu"].spaces["program"]
local h, y, ny = 0, 0, 0; keep = {}
keep[1] = sp:install_write_tap(0x0000, 0x0067, "hw", function(o, d) if o ~= 0x1e then h = ((h ~ (o << 8 | d)) * 16777619 + 1) & 0xffffffff end end)
keep[2] = sm:install_write_tap(0x2000, 0x2001, "ym", function(o, d) y = ((y ~ (o << 8 | d)) * 16777619 + 1) & 0xffffffff; ny = ny + 1 end)
local function mix(a, b) local v = 0; for i = a, b - 1, 2 do v = ((v ~ sp:read_u16(i)) * 16777619 + 1) & 0xffffffff end return v end
hooks[#hooks + 1] = function()
  f:write(string.format("%d col=%08x tiles=%08x spr=%08x/%08x hw=%08x ym=%08x n=%d mode=%d/%d stage=%d p=%d lives=%02x,%02x score=%06x\n", fr, mix(0xc00, 0xd00), mix(0x2000, 0x3000) ~ mix(0x4000, 0x4800),
    mix(0x3000, 0x3300) ~ mix(0x3800, 0x3b00), mix(0x5000, 0x5300) ~ mix(0x5800, 0x5b00), h, y, ny, rd(0x1001), rd(0x1005), rd(0x10c6), rd(0x1015), rd(0x1081), rd(0x108d), rd(0x107c) << 16 | rw(0x107d))) end
stopper = emu.add_machine_stop_notifier(function() f:close() end)
