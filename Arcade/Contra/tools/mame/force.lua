-- Scenario for pvtrace.lua (PV_WITH=../tools/mame/force.lua): makes rare routines run. All of it is forced, not natural play.
-- F_FOE=hex: foes spawned as type 0 become this type. F_ENEMY="10:11,.." enemy type changed when the enemy is made. F_SWING=1: swinging enemies swing along x. F_JUMP=1: the jumping boss is variant 1 with 8 hits left, jumping straight up
-- F_JUMP=2: its jumps go on as the fall after a throw (step 4). F_FLY=1: flyers come although the player has the barrier. F_OBJ=1: every flying shot hits a thrown object, for the fifth time (the object is made if there is none). F_HIT4=1: the strike of a frogman is at player 1. F_SVC=n: service screen n at frame 900
dofile("../tools/mame/lib.lua")
local function at(a, b, f) taps[#taps + 1] = sp:install_read_tap(a, a, "force" .. a, function() if pc() == a and (not b or b == bank) then f() end end) end
local foe = tonumber(os.getenv("F_FOE") or "", 16); if foe then at(0xbbb8, nil, function() local u = st["U"].value; if rd(u - 0xf) == 0 then wr(u - 0xf, foe) end end) end
local en = {}; for a, b in (os.getenv("F_ENEMY") or ""):gmatch("(%x+):(%x+)") do en[tonumber(a, 16)] = tonumber(b, 16) end
if next(en) then at(0xce7a, nil, function() local n = en[rd(0x3b06)]; if n then for x = st["X"].value, 0x1d3f, 0x18 do if rd(x - 0xf) == rd(0x3b06) then wr(x - 0xf, n) else break end end end end); local s; hooks[#hooks + 1] = function() local n = {}; for x = 0x19c0, 0x1d3f, 0x18 do if rd(x - 0x10) ~= 0 then n[#n + 1] = string.format("%02X", rd(x - 0xf)) end end; n = table.concat(n, " "); if n ~= s and fr % 60 == 0 then s = n; print("types", fr, n) end end end
if E("F_SWING", 0) == 1 then local old; at(0xd618, nil, function() old = rd(0x10d4); wr(0x10d4, 1) end); at(0xcfc9, nil, function() if old then wr(0x10d4, old); old = nil end end) end
if E("F_JUMP", 0) == 1 then at(0x6b5c, 6, function() local x = st["X"].value; wr(x + 0x39, 1); wr(x + 0x2f, 8); wr(x - 0xe, 1) end) end
if E("F_FLY", 0) == 1 then at(0xd5a1, nil, function() wr(0x3b61, 0) end) end
if E("F_OBJ", 0) == 1 then at(0x7a3b, 0, function() if rd(0x15f0) == 0 then wr(0x15f0, 0x81); wr(0x15f2, 0) end end); at(0x7a4a, 0, function() local u, x = st["U"].value, st["X"].value; wr(u - 0xd, 4); wr(x + 5, rd(u - 0xc) + 8 & 255); wr(x + 6, rd(u - 0xa) + 8 & 255) end) end
if E("F_SVC", -1) >= 0 then hooks[#hooks + 1] = function() if fr % 300 == 0 and fr >= 900 then wr(0x1800, E("F_SVC", 0)); wr(0x1801, 0) end end end
if E("F_JUMP", 0) == 2 then at(0x6b05, 6, function() local x = st["X"].value; if rd(x - 0xd) == 2 and rd(x) < 0x80 then wr(x - 0xd, 4) end end) end
if E("F_HIT4", 0) == 1 then at(0xa851, nil, function() local x = st["X"].value; wr(x - 0xc, rd(0x123a) - 0xa & 255); wr(x - 0xa, rd(0x123b) + 0xc & 255); if rd(0x1200) & 0x80 ~= 0 then wr(0x1200, rd(0x1200) | 0x40) end end) end
