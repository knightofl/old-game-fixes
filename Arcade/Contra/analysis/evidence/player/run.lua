-- runs right, jumps often, fires; counts codes at 8F1A per state; snapshot at the first cases of K_CODE; K_JX=1: b6 of +5 set, reports the top of each jump
dofile("../tools/mame/lib.lua")
local F = {}; for _, f in pairs(m.ioport.ports[":P1"].fields) do F[f.mask] = f end
local function inp(b) for k = 0, 5 do if F[1 << k] then F[1 << k]:set_value((b & (1 << k)) ~= 0 and 1 or 0) end end end
local C, first, want, shots = {}, {}, E("K_CODE", 7), 0
taps[#taps+1] = sp:install_read_tap(0x8f1a, 0x8f1a, "fc", function() if pc() == 0x8f1a then local x, a = st["X"].value, st["A"].value
  local k = string.format("st%02X code%02X rising%d", rd(x-0xf), a, rd(x) >= 0x80 and 1 or 0); C[k] = (C[k] or 0) + 1
  if a == want and shots < E("K_SN", 6) and rd(0x10c6) == E("K_STAGE", 0) then shots = shots + 1; first[#first+1] = 1; print(fr, k, string.format("h %02X v %02X.%02X old %02X %02X speed %02X%02X dist %04X", rd(x-0xc), rd(x-0xa), rd(x-9), rd(x+6), rd(x+7), rd(x), rd(x+1), rw(0x10b0))) end end end)
local lastd, stuck, prev, top, v0 = 0, 0, 0, 255, 0
hooks[#hooks+1] = function() if rd(0x1005) ~= 4 then return end
  if #first > 0 then first = {}; m.video:snapshot() end
  local s, v, d = rd(0x1201), rd(0x1206), rw(0x10b0)
  if s == 1 and prev == 0 then v0 = v; top = v end; if s == 1 and rd(0x1213) & 1 == 0 then top = math.min(top, v) end
  if s == 0 and prev == 1 and E("K_JX", 0) > 0 then print(fr, string.format("jump from %02X top %02X weapon %02X", v0, top, rd(0x1215))) end; prev = s
  if rd(0x1d40) >= 0xc0 then wr(0x1d40, 0x80) end
  stuck = d == lastd and stuck + 1 or 0; lastd = d
  local b = 2; if stuck > 200 and fr % 300 < 90 then b = 1 end
  if fr % 50 < 4 then b = b | 32 end; if fr % 6 < 3 then b = b | 16 end; if fr % 90 > 60 then b = b | 4 end
  local j = E("K_J1", 0); if j > 0 and d > j - 0x50 and d < j + 0x30 then b = b & ~36; if d >= j and d < j + 4 then b = b | 32 end; if s == 1 then print(fr, string.format("dist %04X h %02X feet %02X.%02X speed %02X%02X code %02X", d, rd(0x1204), v + 32, rd(0x1207), rd(0x1210), rd(0x1211), rd(0x123f))) end end
  if fr % 1200 == 0 then print(fr, string.format("stage %d dist %04X st %02X h %02X v %02X lock %02X", rd(0x10c6), d, s, rd(0x1204), v, rd(0x10e3))) end
  inp(b) end
stopper = emu.add_machine_stop_notifier(function() local t = {}; for k, n in pairs(C) do t[#t+1] = k .. " " .. n end; table.sort(t); print(table.concat(t, "\n")) end)
