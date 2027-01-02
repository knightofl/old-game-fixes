-- census of foe and enemy shot types per stage + snapshots of the first ones; W_SN = snapshots per type
dofile("../tools/mame/lib.lua")
local seen, old, snapn, cnt, SN = {}, {}, {}, {}, E("W_SN", 2)
local pend = {}
hooks[#hooks+1] = function()
  local stg, step = rd(0x10c6), rd(0x1005); if rd(0x1001) ~= 2 or step ~= 4 then return end
  local want = false
  local function scan(kind, base, n, len)
    for i = 0, n - 1 do local x = base + i * len; local s, t, h, v = rd(x-0x10), rd(x-0xf), rd(x-0xc), rd(x-0xa); local k = kind .. i
      if s == 0 then old[k] = nil else
        if old[k] ~= t then old[k] = t; local q = string.format("%s%02X stage %d", kind, t, stg); cnt[q] = (cnt[q] or 0) + 1
          if cnt[q] == 1 then print(string.format("f%d first %s step %d at %02X,%02X", fr, q, rd(0x10c7), h, v)) end; pend[k] = 25 end
        if pend[k] then pend[k] = pend[k] - 1; if pend[k] <= 0 and h > 0x14 and h < 0xd8 and v > 8 and v < 0xc8 and s >= 0x80 then pend[k] = nil
          local q = kind .. t .. "/" .. stg; snapn[q] = (snapn[q] or 0) + 1; if snapn[q] <= SN then want = true; print(string.format("SNAP f%d %s%02X stage %d monitor x=%d y=%d state %02X.%02X", fr, kind, t, stg, 255-h-16, v, rd(x-0xe), rd(x-0xd))) end end end end end end
  scan("foe", 0x1660, 10, 0x48); scan("shot", 0x1540, 12, 0x18)
  if want then m.video:snapshot() end end
st2 = emu.add_machine_stop_notifier(function() local t = {}; for k, n in pairs(cnt) do t[#t+1] = k .. " x" .. n end; table.sort(t); for _, s in ipairs(t) do print("COUNT", s) end end)
