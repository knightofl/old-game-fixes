-- Port study: instruction histogram of the main CPU (count per address) and a video state dump every K_EVERY frames.
-- env as cov.lua, output prof/<tag>.hist, prof/<tag>.vid (records: frame u32, scroll x,y u16, main RAM $0000-$007F, palette 1000-13FF, fg 1800-1FFF, sprites 2800-297F, bg 3000-37FF)
local E = function(n, d) return tonumber(os.getenv(n) or "") or d end
local m = manager.machine; local tag = os.getenv("K_TAG") or "run"; math.randomseed(E("K_SEED", 1))
local cpu = m.devices[":maincpu"]; local sp, st = cpu.spaces["program"], cpu.state["CURPC"]
taps = {}; local bank, sx, sy, hi = 0, 0, 0, 0
taps[1] = sp:install_write_tap(0x3808, 0x380a, "io", function(o, d) if o == 0x3808 then bank = d >> 5; hi = d & 3 elseif o == 0x3809 then sx = d else sy = d end end)
local mission = E("K_MISSION", 0)
if mission > 0 then taps[2] = sp:install_write_tap(0x36, 0x36, "mission", function(o, d) if st.value == 0x824E then return mission end end) end
local h, idle, busyhist, n = {}, 0, {}, 0
taps[3] = sp:install_read_tap(0x4000, 0xffff, "pc", function(o)
  if o == st.value then local k = (o < 0x8000) and o + (bank + 1) * 0x10000 or o; h[k] = (h[k] or 0) + 1 end
end)
for _, f in pairs(m.ioport.ports[":DSW1"].fields) do if _ == "Lives" then f.user_value = 0 end end
player = nil; if E("K_PLAY", 0) == 1 then dofile("../tools/mame/player.lua") end
local out = io.open("prof/" .. tag .. ".vid", "wb"); local fr, every = 0, E("K_EVERY", 4)
notifier = emu.add_machine_frame_notifier(function()
  fr = fr + 1; if player then player(fr, m, sp) end
  if fr % every == 0 and fr > 600 then
    out:write(string.pack("<I4I2I2", fr, sx + (hi & 1) * 256, sy + (hi >> 1) * 256), sp:read_range(0, 0x7f, 8), sp:read_range(0x1000, 0x13ff, 8), sp:read_range(0x1800, 0x1fff, 8), sp:read_range(0x2800, 0x297f, 8), sp:read_range(0x3000, 0x37ff, 8))
  end
end)
stopper = emu.add_machine_stop_notifier(function() out:close(); local f = io.open("prof/" .. tag .. ".hist", "w")
  for k, v in pairs(h) do f:write(string.format("%s%04X %d\n", k >= 0x10000 and "b" .. ((k >> 16) - 1) .. ":" or "", k & 0xffff, v)) end; f:write("frames ", fr, "\n"); f:close() end)
