-- stage 6: run right, jump until the landing height is good (K_LO..K_HI feet), step over the edge at the end of the first ridge, then turn back at once
dofile("../tools/mame/lib.lua")
local F = {}; for _, f in pairs(m.ioport.ports[":P1"].fields) do F[f.mask] = f end
local function inp(b) for k = 0, 5 do if F[1 << k] then F[1 << k]:set_value((b & (1 << k)) ~= 0 and 1 or 0) end end end
local lo, hi, n13, last13, turned, logn, back = E("K_LO", 0x94), E("K_HI", 0x97), 0, 0, false, 0, E("K_BACK", 1)
taps[#taps+1] = sp:install_read_tap(0x9013, 0x9013, "w", function() if pc() == 0x9013 then n13 = n13 + 1 end end)
local prevst, jumpwait = -1, 0
hooks[#hooks+1] = function()
  local s, h, v, fc = rd(0x1201), rd(0x1204), rd(0x1206), rd(0x1018)
  if n13 > 0 and (n13 - last13 > 5) then logn = logn + 1; if logn < 12 or fr % 60 == 0 and logn < 200 then print(fr, "9013 runs this frame", n13 - last13, "h", string.format("%02X v %02X frame_count %02X dist %02X%02X mode %d step %d", h, v, fc, rd(0x10b0), rd(0x10b1), rd(0x1001), rd(0x1005))) end end
  last13 = n13; if fr >= E("K_F0", 99999) and fr < E("K_F0", 99999) + 34 then print(fr, "cnt", rd(0x1018), string.format("pc %04X X %04X S %04X st %02X h %02X v %02X.%02X +9 %02X +23 %02X dist %02X%02X n13 %d", pc(), st["X"].value, st["S"].value, rd(0x1201), rd(0x1204), rd(0x1206), rd(0x1207), rd(0x1219), rd(0x1233), rd(0x10b0), rd(0x10b1), n13)) end if turned and fr % 30 == 0 then print(fr, "mode", rd(0x1001), rd(0x1005), rd(0x10c6), rd(0x1018), n13, string.format("st %02X h %02X v %02X pc %04X", rd(0x1201), rd(0x1204), rd(0x1206), pc())) end
  if rd(0x1005) ~= 4 or rd(0x10c6) ~= 6 then if turned then logn = logn + 1; if logn % 60 == 1 then print(fr, "after: mode/step/stage", rd(0x1001), rd(0x1005), rd(0x10c6), "count", fc) end end return end
  local feet = v + 32; local b = 2
  if s == 0 and rw(0x10b0) < E('K_D', 0x350) and fr % 40 < 4 then b = 34 end
  if s == 1 and prevst == 0 and rd(0x1210) < 0x80 and not turned and feet >= 0x90 and feet <= 0x98 then turned = fr; print(fr, "walked over an edge, feet", string.format("%02X h %02X", feet, h)) end
  if turned and fr - turned < 60 then b = (fr - turned < back) and 1 or E('K_THEN', 4) end
  if rw(0x10b0) > 0x37E and not turned and fr < 1300 then print(fr, string.format("dist %04X s %02X h %02X feet %02X code %02X in %02X", rw(0x10b0), s, h, feet, rd(0x123f), rd(0x102f))) end
  if turned and fr - turned < 24 then print(fr, string.format("state %02X h %02X feet %02X.%02X +9 %02X speed %02X%02X count %02X n13 %d", s, h, feet, rd(0x1207), rd(0x1219), rd(0x1210), rd(0x1211), fc, n13)); m.video:snapshot() end
  
  if false then print(fr, string.format('s %02X h %02X feet %02X dist %02X%02X b %d in %02X', s, h, feet, rd(0x10b0), rd(0x10b1), b, rd(0x102f))) end
  local q = E("K_F", 0); if q > 0 then if fr >= q then b = (fr < q + back) and 1 or E("K_THEN", 4) end; if fr >= q and fr < q + 40 then print(fr, string.format("state %02X h %02X feet %02X.%02X +9 %02X speed %02X%02X code %02X count %02X n13 %d", s, h, feet, rd(0x1207), rd(0x1219), rd(0x1210), rd(0x1211), rd(0x123f), fc, n13)); m.video:snapshot() end end
  if rd(0x1d40) >= 0xc0 then wr(0x1d40, 0x80) end; prevst = s; inp(b) end
-- ring of the last instructions before a reset (K_RING=first frame)
if E("K_RING", 0) > 0 then local ring, k, done = {}, 0, false
  local g = function(o) if done or fr < E("K_RING", 0) then return end; local p = pc(); if o ~= p then return end
    if p == 0x8000 then done = true; print("RESET at frame", fr); for i = math.max(1, k - 70), k do print(ring[i % 128]) end; return end
    k = k + 1; ring[k % 128] = string.format("%s A%02X B%02X X%04X Y%04X U%04X S%04X", where(p), st["A"].value, st["B"].value, st["X"].value, st["Y"].value, st["U"].value, st["S"].value) end
  ringtap1 = sp:install_read_tap(0x8000, 0xffff, "ring", g); ringtap2 = sp:install_read_tap(0x6000, 0x7fff, "ring2", g); ringtap3 = sp:install_read_tap(0x0, 0x5fff, "ring3", g) end
if os.getenv("K_W") then local a = tonumber(os.getenv("K_W"), 16); wtap = sp:install_write_tap(a, a, "kw", function(o, d) if fr > E("K_WF", 0) then print(fr, string.format("write %04X=%02X by %s X=%04X U=%04X rec", o, d, where(pc()), st["X"].value, st["U"].value)) end end) end
-- K_ROM="18F56=6F,.." change bytes of the program ROM region at frame 450 (after the ROM checksum)
hooks[#hooks+1] = function() if fr == 450 then for a, v in (os.getenv("K_ROM") or ""):gmatch("(%x+)=(%x+)") do local r = m.memory.regions[":maincpu"]; local o = r:read_u8(tonumber(a, 16)); r:write_u8(tonumber(a, 16), tonumber(v, 16)); print("rom", a, o, "cpu sees", rd(0x8000 + tonumber(a, 16) - 0x18000)) end end end
