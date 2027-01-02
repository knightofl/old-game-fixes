-- types.lua + a walker through the maze of the base stages: when the room has no core, request the walk to an open, least visited neighbour (forced)
dofile("../analysis/evidence/enemies_a/types.lua")
local rom = m.memory.regions[":maincpu"]; local vis, last, path = {}, 0, {}
local step = { [0] = -64, 64, 4, -4 }
if os.getenv("K_FLY") then taps[#taps+1] = sp:install_read_tap(0xD5A1, 0xD5A1, "fly", function() if pc() == 0xD5A1 then wr(0x3b61, 0) end end) end
-- type 1E: value of +$15 when it is made, and frames until it gets its real hit points
taps[#taps+1] = sp:install_read_tap(0xDDD2, 0xDDD2, "i1e", function() if pc() == 0xDDD2 then local x = st["X"].value; print(string.format("f%d 1E made X=%04X +15=%02X", fr, x, rd(x + 0x15))) end end)
taps[#taps+1] = sp:install_read_tap(0xDDE3, 0xDDE3, "r1e", function() if pc() == 0xDDE3 then print(string.format("f%d 1E ready X=%04X hp was %02X", fr, st["X"].value, rd(st["X"].value + 0x1a))) end end)
taps[#taps+1] = sp:install_read_tap(0xCDF2, 0xCDF2, "room", function() if pc() == 0xCDF2 then local t = {}
  for x = 0x1ae0, 0x1d38, 0x18 do if rd(x - 0x10) ~= 0 then t[#t+1] = string.format("%04X:t%02X/%d", x, rd(x - 0xf), rd(x+5)) end end
  print(string.format("f%d ROOM s%d row %02X col %02X slots in use %d: %s", fr, rd(0x10c6), rd(0x10b0), rd(0x10b4), #t, table.concat(t, " "))) end end)
hooks[#hooks+1] = function() local ty = rd(0x10d4)
  if ty ~= 5 or rd(0x1005) ~= 4 or rd(0x10e3) ~= 0 then last = fr; return end
  if fr - last < 90 then return end; last = fr
  local p, bk = rw(0x10de), rd(0x10cd); local best, bv
  for d = 0, 3 do local q = p + d; local c = rom:read_u8(bk * 0x2000 + q - 0x6000); if c >= 3 then local n = vis[p + step[d]] or 0; if not bv or n < bv then best, bv = d, n end end end
  if best then vis[p] = (vis[p] or 0) + 1; wr(0x10e1, best); wr(0x10e0, 1); print(string.format("f%d WALK cell %04X row %02X col %02X dir %d", fr, p, rd(0x10b0), rd(0x10b4), best)) end end
-- shots that hit an enemy whose 9 bit v is above the picture (8 bit centre wraps to the lower part)
local gh = 0
taps[#taps+1] = sp:install_read_tap(0xCEDE, 0xCEDE, "ghost", function() if pc() == 0xCEDE then local x = st["X"].value
  if rd(x + 3) & 1 == 1 then gh = gh + 1; if gh <= 12 then print(string.format("f%d GHOST HIT type %02X step %02X h=%02X v=1%02X centre v=%02X shot h=%02X v=%02X hp=%02X", fr, rd(x-0xf), rd(x-0xe), rd(x-0xc), rd(x-0xa), rd(x+0xa), rd(st["Y"].value+5), rd(st["Y"].value+6), rd(x+0x1a)))
    if gh <= 3 then m.screens[":screen"]:snapshot("w_enemies_a/ghost_" .. gh .. ".png") end end end end end)
local gk = 0
taps[#taps+1] = sp:install_read_tap(0xCF72, 0xCF72, "ghostp", function() if pc() == 0xCF72 then local x = st["X"].value
  if rd(x + 3) & 1 == 1 then gk = gk + 1; if gk <= 12 then print(string.format("f%d GHOST KILLS PLAYER type %02X v=1%02X", fr, rd(x-0xf), rd(x-0xa))) end end end end)
stopper3 = emu.add_machine_stop_notifier(function() print("TOTAL ghost hits", gh, "ghost kills", gk) end)
-- K_HIT="18,11": every 10 frames these types get a hit as by a shot of player 1 (forced)
local hit = {}; for t in (os.getenv("K_HIT") or ""):gmatch("%x+") do hit[tonumber(t, 16)] = true end
hooks[#hooks+1] = function() if fr % E("K_HITN", 10) == 0 and next(hit) then for x = 0x19c0, 0x1d38, 0x18 do local s = rd(x - 0x10)
  if s & 0xc4 == 0xc0 and hit[rd(x - 0xf)] and rd(x + 4) < 7 and rd(x + 5) > 1 then wr(x - 0x10, (s | 0x30) & 0xbf) end end end end
if os.getenv("K_DUMP") then hooks[#hooks+1] = function() if rd(0x1005) == 4 and fr % 15 == 0 then local t = { string.format("P h%02X v%02X", rd(0x1204), rd(0x1206)) }
  for x = 0x1390, 0x1528, 0x18 do if rd(x-0x10) >= 0xc0 then t[#t+1] = string.format("s%02X/%02X", rd(x+5), rd(x+6)) end end
  for x = 0x1ae0, 0x1d38, 0x18 do local ty = rd(x-0xf); if rd(x-0x10) ~= 0 and ty >= 1 and ty <= 6 and rd(x+5) == 2 then t[#t+1] = string.format("BOX st%02X step%02X h%02X v%X%02X c%02X/%02X r%02X", rd(x-0x10), rd(x-0xe), rd(x-0xc), rd(x+3)&1, rd(x-0xa), rd(x+9), rd(x+0xa), rd(x+0xf)) end end
  print("D", fr, table.concat(t, " ")) end end end
-- K_PH=hex: keep player 1 at this h during play (forced)
if os.getenv("K_PH") then local v = tonumber(os.getenv("K_PH"), 16); hooks[#hooks+1] = function() if rd(0x1005) == 4 then wr(0x1204, v) end end end
-- K_SCR=hex: scroll by itself up to this distance, then stop (forced)
if os.getenv("K_SCR") then local d = tonumber(os.getenv("K_SCR"), 16); local on = true; hooks[#hooks+1] = function() if rd(0x1005) == 4 and on and fr > 560 then
  if rw(0x10b4) < d then wr(0x10e5, 0xff) else wr(0x10e5, 0); on = false end end end end
if os.getenv("K_VAR") then taps[#taps+1] = sp:install_read_tap(0xD62F, 0xD62F, "var", function() if pc() == 0xD62F then wr(st["X"].value + 0x16, tonumber(os.getenv("K_VAR"))) end end) end
if os.getenv("K_RANK") then hooks[#hooks+1] = function() if rd(0x1005) == 4 then wr(0x3FC0, tonumber(os.getenv("K_RANK"), 16)) end end end
if os.getenv("K_NOTAKE") then hooks[#hooks+1] = function() for x = 0x19c0, 0x1ad0, 0x30 do if rd(x-0xf) == 0x24 and rd(x-0x10) ~= 0 then wr(x+0xd, 0) end end end end
