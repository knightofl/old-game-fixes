-- One measurement per fixed bug (analysis/fixes/fixes.txt), the same for the original and the fixed ROM set. FC=ID; prints "R ..." lines. Run by tools/fix_test.py.
dofile("../tools/mame/lib.lua"); dofile("../tools/mame/map.lua")
local C, n, N = os.getenv("FC"), {}, E("FC_N", 6); local lines = 0
local function say(f, ...) lines = lines + 1; if lines <= N then print("R " .. string.format(f, ...)) end end
local function inc(k) n[k] = (n[k] or 0) + 1 end
local function hook(f) hooks[#hooks + 1] = f end
local pf = { {}, {} }; for i = 1, 2 do for _, f in pairs(m.ioport.ports[":P" .. i].fields) do pf[i][f.mask] = f end end
local function inp(b) for k = 0, 5 do if pf[1][1 << k] then pf[1][1 << k]:set_value(b & (1 << k) ~= 0 and 1 or 0) end end end
at("8000", function() if fr > 100 then inc("RESET"); say("RESET frame %d step %d stage %d", fr, rd(0x1005), rd(0x10c6)) end end)
local boss = function(v) return rd(0x1005) == 4 and rd(0x1d40) >= 0x80 and rd(0x1d89) == v end
local case = {
["8675"] = function() local t = 0; hook(function() local s = rd(0x1005); if fr == 700 then wr(0x1080, 1) end
    if s == 4 and fr > 700 and t == 0 then wr(0x1081, 1) end; if s == 6 then t = 1 end
    if t == 1 and s == 4 then t = 2; say("after the continue: flag 'extra life given' = %d", rd(0x1080)) end end) end,
["79A2"] = function() at("b0:7939", function() inc("body_touch entered") end) end,
["7C04"] = function() at("b0:7AFA", function() for i = 0, 3 do wr(0x107c + i, rd(0x115c + i)); wr(0x1088 + i, rd(0x1124 + 24 + i)) end end)
    at("b0:7C0F", function() if not n.x then n.x = 1; say("players who enter a name %d, colour of player 1 %d, rank of player 1 %d", rd(0x3313), rd(0x3300), rd(0x3316)) end end)
    hook(function() if fr == 700 then wr(0x1005, 7); wr(0x1006, 0) end end)
    taps[#taps + 1] = sp:install_write_tap(0x1160, 0x1167, "w", function() if fr > 720 and rd(0x1005) == 7 then inc("writes behind the table") end end) end,
["8F56"] = function() local prev, turned = -1; at("9013", function() if turned then inc("9013 after the turn") end end)
    hook(function() if rd(0x1005) ~= 4 or rd(0x10c6) ~= 6 then return end; local s, v = rd(0x1201), rd(0x1206); local feet, b = v + 32, 2
      if s == 0 and rw(0x10b0) < E("K_D", 0x350) and fr % 40 < 4 then b = 34 end
      if s == 1 and prev == 0 and rd(0x1210) < 0x80 and not turned and feet >= 0x90 and feet <= 0x98 then turned = fr; say("walked over the edge, dist %04X", rw(0x10b0)) end
      if turned and fr - turned < 60 then b = fr - turned < 1 and 1 or 4 end
      if turned and (fr - turned == 3 or fr - turned == 30) then say("%d frames later: state %d feet %02X", fr - turned, s, feet) end
      if rd(0x1d40) >= 0xc0 then wr(0x1d40, 0x80) end; prev = s; if turned and fr - turned > 60 then b = 0 end; inp(b) end) end,
["EF9E"] = function() local save; at("EF88", function() local x, y = R"X", R"Y"; local ex, ey = rd(x + 9), rd(x + 10); save = { y, rd(y + 0x2a), rd(y + 0x2b) }
      local px = ex < 128 and 0xe0 or 0x10; local need = 0x105 - math.abs(ex - px); local py = ey + need <= 0xe8 and ey + need or ey - need; if py >= 0 and need >= 0 then wr(y + 0x2a, px); wr(y + 0x2b, py); inc("tests with a distance sum of 261") end end)
    local function back() if save then wr(save[1] + 0x2a, save[2]); wr(save[1] + 0x2b, save[3]); save = nil end end
    at("EFAA", function() if save then inc("shot fired") end; back() end); at("EFA4", function() if save then inc("shot refused") end; back() end) end,
["E674"] = function() hook(function() if rd(0x1005) ~= 4 or rd(0x10c6) ~= 5 or fr < (n.wait or 1200) then return end -- forced: one head after the other gets its last hit
      for x = 0x19c0, 0x1d3f, 0x18 do if rd(x - 16) & 0x43 == 0x43 and rd(x - 15) == 0x2d and rd(x - 14) < 0x80 then wr(x + 0x1a, 0); wr(x - 16, rd(x - 16) | 0x30); say("head %04X killed", x); n.wait = fr + 20; return end end end); at("E676", function() inc("requests of $80 by type 2D") end); at("E679", function() inc("frames of the last explosion") end) end,
["6414"] = function() local t, dived, dead = 0, 0; hook(function() if rd(0x1005) ~= 4 then return end; local s, b = rd(0x1201), 0; if rd(0x1246) > 0 then wr(0x1246, 1) end; t = t + 1
      if s == 3 then b = t % 20 < 10 and 8 or 0 elseif s == 4 then dived = dived + 1; b = dived > 30 and 2 or 0 elseif s == 0 then b = t % 40 < 4 and 0x28 or 8 end; inp(b)
      if s == 4 and dived > 40 then inc(string.format("frames under water with a soldier on him, status %02X", rd(0x1200))); local u = 0x1660; wr(u - 15, 6); wr(u - 12, rd(0x1204)); wr(u - 10, rd(0x1206)); wr(u - 16, 0xc0) end
      if s == 0xff and dived > 40 and not dead then dead = true; say("dies %d frames after the dive began (a dive lasts 95)", dived) end end) end,
["D51C"] = function() hook(function() if rd(0x1005) ~= 4 then return end; for x = 0x19c0, 0x1d3f, 0x18 do local t = rd(x - 15); if t >= 1 and t <= 6 and rd(x - 14) <= 1 and rd(x - 16) & 0x40 ~= 0 then local v = rw(x - 0xc + 1); inc((rd(x + 3) & 1 == 0 and rd(x - 13) == 0) and "box frames, can be hit, inside" or "box frames, can be hit, outside") end end end)
    at("D53C", function() inc("opening steps") end); at("D549", function() inc("boxes opened") end) end,
["B190"] = function() local ft; at("B18D", function() if n.f then return end; n.f = 1; for y = 0x1540, 0x15ff, 0x18 do if rd(y - 16) == 0 then wr(y - 16, 1); wr(y - 15, 0xff); ft = { fr, R"X" } end end end)
    hook(function() if ft and fr > ft[1] then for y = 0x1540, 0x15ff, 0x18 do if rd(y - 16) == 1 and rd(y - 15) == 0xff then wr(y - 16, 0) end end; if not ft[3] then ft[3] = 1; say("timer after the refused shot: %d", rd(ft[2] + 5)) end end end) end,
["BC6F"] = function() at("BBAC", function() inc("soldiers from the " .. (rd(0x1059) == 1 and "left border (h=F4)" or "right border (h=0A)")) end) end,
["A5D6"] = function() at("A5E1", function() local x = R"X"; inc("stops"); say("type 1 stops at h %02X, his target %04X at h %02X", rd(x - 12), rw(x + 9), rd(rw(x + 9) - 12)) end) end,
["AC7E"] = function() local d = {}; at("AD34", function() local x = R"X"; if rd(x - 14) >= 0x80 then inc("hits on a dying gunner") end; d[x] = d[x] or fr end)
    hook(function() for x, f in pairs(d) do if rd(x - 16) == 0 or rd(x - 15) ~= 12 then say("gunner gone %d frames after the first hit", fr - f); d[x] = nil end end end) end,
["A859"] = function() at("A859", function() inc("strikes tested") end); at("A884", function() inc("kills, barrier " .. (rd(R"U" + 5) >> 7)) end) end,
["A7A7"] = function() at("A059", function() n.t = R"X" end); local w; at("A7A4", function() w = R"X" end); hook(function() if w then if rd(w - 15) == 3 and rd(w - 14) == 1 then inc(string.format("refused, timer now %d", rd(w + 5))) end; w = nil end; n.t = nil end) end,
["69B9"] = function() local v; hook(function() if boss(0) or boss(2) then wr(0x1d7f, 10) end end); at("b6:69B7", function() if R"X" == 0x1d50 then v = R"A" end end)
    at("b6:69C0", function() if v then say("random time / 2 = %d, time used %d", v, rd(0x1d6a)); v = nil end end) end,
["6A7D"] = function() hook(function() if boss(2) then wr(0x1d7f, 28) end end); at("b6:6A7A", function() if boss(2) then inc("choices") end end); at("b6:6A82", function() if boss(2) then inc("three balls"); say("three balls at choice %d", n.choices or 0) end end) end,
["6B8B"] = function() local sv = {}; at("b6:6B8B", function() for i = 0, 7 do local a = 0x1530 + i * 0x18; sv[i] = rd(a); if sv[i] == 0 then wr(a, 1) end end; wr(0x15f1, 0x55); wr(0x15f2, 0x55); n.full = (n.full or 0) + 1; n.h = fr end)
    hook(function() if boss(0) or boss(2) then wr(0x1d7f, 12) end; if n.h and fr > n.h then for i = 0, 7 do if sv[i] == 0 then wr(0x1530 + i * 0x18, 0) end end; say("9th record after a throw without a free record: type %02X", rd(0x15f1)); n.h = nil end end) end,
["6C8B"] = function() hook(function() if rd(0x1005) == 4 and rd(0x1d40) >= 0x80 and rd(0x1d42) == 0xfe and rd(0x1d55) == 16 then say("explosion: middle blast relative to the first: %d, %d", (rd(0x1d5c) - rd(0x1d44) + 128) % 256 - 128, (rd(0x1d5e) - rd(0x1d46) + 128) % 256 - 128) end end) end,
["C979"] = function() at("C976", function() inc("frames") end); at("C97C", function() inc("pictures drawn") end) end,
["6C37"] = function() local sf = {}; for _, f in pairs(m.ioport.ports[":SYSTEM"].fields) do sf[f.mask] = f end
    hook(function() if fr > 500 then for _, k in ipairs({ 8, 16 }) do if sf[k] then sf[k]:set_value(fr % 600 < 6 and 1 or 0) end end end end); at("b2:61E9", function() if not n.l then n.l = 1; say("service screen shows %d lives", R"A") end end) end,
["A2E8"] = function() at("A2EA", function() local u = R"U"; if rd(R"X" - 15) == 4 then inc((u == 0x1210 or u == 0x12d0) and "piece has a player as target" or string.format("piece has target %04X", u)) end end) end,
["DDD2"] = function() local s = {}; at("DDDE", function() local x = R"X"; if s[x] ~= rd(0x10b0) then s[x] = rd(0x10b0); say("first delay of the plate %d", (rd(x + 0x15) - 1) % 256 + 1) end end) end,
["8FB1"] = function() at("8FB3", function() inc((R"B" == 0 and rd(0x10b9) ~= 0) and "landed while scrolling, exact" or rd(0x10b9) ~= 0 and "landed while scrolling, one pixel high" or "landed, no scrolling") end) end,
["BB9A"] = function() local ty, name = 0, { [0] = "foe type 0", "shooter at the height of his target", "shooter, target at another height" }
  at("BB7D", function() ty = R"B" end)
  at("BBAC", function() if rd(0x1059) == 0 and ty > 0 then local u = R"U"; local d = (rd(u - 10) - rd(rw(u + 9) - 10) + 16) & 0xff; inc((d < 0x21 and "same height: " or "other height: ") .. (rd(u - 15) > 0 and "stays a shooter" or "becomes type 0")) end end) end,
["AB11"] = function() at("AB3E", function() local x, u = R"X", R"U"; if rd(x - 15) == 0x12 then say("type 12 at h %02X aims at h %02X, player at h %02X", rd(x - 12), rd(u - 12), rd(rw(x + 9) - 12)) end end)
    hook(function() if rd(0x1005) == 4 and fr % 240 < 120 and rd(0x1201) < 3 and rd(0x1204) > 0x30 and rd(0x10c6) == 6 and E("FC_BACK", 0) == 1 then inp(1) end end) end,
}
case[C]()
stopper3 = emu.add_machine_stop_notifier(function() local k = {}; for a, v in pairs(n) do if #a > 2 then k[#k + 1] = a .. ": " .. v end end; table.sort(k); print("R total | " .. table.concat(k, " | ")) end)
