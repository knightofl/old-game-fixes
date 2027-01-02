-- every K_EVERY frames of play: snapshot + dump of the type map and scroll state -> w_player/dump/TAG_nnnn.bin ; histogram of codes; (state,code) pairs at 8F1A
dofile("../tools/mame/lib.lua")
local ev, tag, n, H, PC, first = E("K_EVERY", 300), os.getenv("K_TAG"), 0, {}, {}, {}
taps[#taps+1] = sp:install_read_tap(0x8f1a, 0x8f1a, "fc", function() if pc() == 0x8f1a then
  local x = st["X"].value; local k = string.format("stage%d state%02X rising%d fall%d code%02X", rd(0x10c6), rd(x-0xf), rd(x+9), rd(x+0x23), st["A"].value)
  PC[k] = (PC[k] or 0) + 1; if not first[k] then first[k] = string.format("f%d h%02X v%02X", fr, rd(x-0xc), rd(x-0xa)) end end end)
hooks[#hooks+1] = function() if rd(0x1005) ~= 4 or rd(0x1001) ~= 2 then return end
  local s = rd(0x10c6)
  if fr % 16 == 0 then for a = 0x4800, 0x4bff do local v = rd(a); local k = string.format("%d:%02X", s, v); H[k] = (H[k] or 0) + 1 end end
  if fr % ev == 0 then m.video:snapshot(); local f = io.open(string.format("w_player/dump/%s_%04d.bin", tag, n), "wb"); n = n + 1
    for a = 0x4800, 0x4bff do f:write(string.char(rd(a))) end
    for _, a in ipairs({0x10c6,0x10d4,0x10d0,0x10d1,0x10d2,0x10d3,0x1204,0x1206,0x10bf,0x10be,0x10c0,0x10c1,0x120f}) do f:write(string.char(rd(a))) end; f:close() end end
stopper = emu.add_machine_stop_notifier(function() local t = {}; for k, v in pairs(H) do t[#t+1] = "map " .. k .. " " .. v end
  for k, v in pairs(PC) do t[#t+1] = k .. " n" .. v .. " first " .. first[k] end; table.sort(t); print(table.concat(t, "\n")) end)
