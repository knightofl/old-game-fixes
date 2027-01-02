-- Questions about the sound CPU. lib.lua plays (its variables work); this sends commands and logs to stdout. t = tick of the sound CPU (806E), c = cur_channel
-- S_CMD="600:70,620:40,.." frame:command (hex) written to the sound latch like 89C5 does ("600:15@805F": as soon as the sound CPU reaches this PC in that frame)   S_SET="8078/602D=05,.." write sound memory when the sound CPU reaches a PC; S_POKE="600:602F=01,.." at a frame
-- S_YM=1 log YM2151 writes (S_REG="08,28-2F" only these registers; S_CH=n only this channel)   S_PC="8096,.." log sound PCs, S_SHOW="602C:4,60D5" memory shown with each line   S_N=n lines per PC (default 20)
-- S_T="a-b" log only these ticks   S_REQ=1 log requests of the main CPU: site of the JSR/JMP, number, stage; totals at the end   S_COV=1 write the executed addresses of the sound CPU to runtime/log/<K_TAG>.cov (format of cov.lua; without the busy loops, much faster)
dofile("../tools/mame/lib.lua")
local d = m.devices[":audiocpu"]; local s, q = d.spaces["program"], d.state; local cpc = q["CURPC"]; local tick, N, cnt = 0, E("S_N", 20), {}
local t0, t1 = (os.getenv("S_T") or ""):match("(%d+)-(%d+)"); t0 = tonumber(t0) or 0; t1 = tonumber(t1) or 1e9
local function on() return tick >= t0 and tick <= t1 end
local function show() local t = {}; for e in (os.getenv("S_SHOW") or ""):gmatch("[^,]+") do local a, n = e:match("^(%x+):?(%d*)$"); a = tonumber(a, 16); local h = ""
  for i = 0, (tonumber(n) or 1) - 1 do h = h .. string.format("%02X", s:read_u8(a + i)) end; t[#t + 1] = string.format("%04X=%s", a, h) end return table.concat(t, " ") end
dofile("../tools/mame/map.lua"); local function at(a, f) a = XS(a); taps[#taps + 1] = s:install_read_tap(a, a, "s" .. #taps, function(o) if cpc.value == a then f() end end) end
at(0x806e, function() tick = tick + 1 end)
local cmds, pokes = {}, {}
local function send(c) print(string.format("t%d f%d COMMAND %02X", tick, fr, c)); sp:write_u8(0x1c, c); sp:write_u8(0x1a, 0) end
for f, c, a in (os.getenv("S_CMD") or ""):gmatch("(%d+):(%x+)@?(%x*)") do local e = { tonumber(f), tonumber(c, 16), tonumber(a, 16) }; cmds[#cmds + 1] = e
  if e[3] then at(e[3], function() if e.armed then e.armed = nil; send(e[2]) end end) end end
for f, a, v in (os.getenv("S_POKE") or ""):gmatch("(%d+):(%x+)=(%x+)") do pokes[#pokes + 1] = { tonumber(f), tonumber(a, 16), tonumber(v, 16) } end
hooks[#hooks + 1] = function()
  for _, p in ipairs(pokes) do if p[1] == fr then s:write_u8(p[2], p[3]) end end
  for _, c in ipairs(cmds) do if c[1] == fr then if c[3] then c.armed = true else send(c[2]) end end end end
for a, e, v in (os.getenv("S_SET") or ""):gmatch("(%x+)/(%x+)=(%x+)") do e = tonumber(e, 16); v = tonumber(v, 16); at(tonumber(a, 16), function() s:write_u8(e, v) end) end
for a in (os.getenv("S_PC") or ""):gmatch("[^,]+") do cnt[a] = 0; at(tonumber(a, 16), function() if on() then cnt[a] = cnt[a] + 1
  if cnt[a] <= N then print(string.format("t%d f%d %s A=%02X B=%02X X=%04X U=%04X c%d %s", tick, fr, a, q["A"].value, q["B"].value, q["X"].value, q["U"].value, s:read_u8(0x601b), show())) end end end) end
if os.getenv("S_YM") then local reg, want, ch = 0, nil, tonumber(os.getenv("S_CH") or "")
  if os.getenv("S_REG") then want = {}; for a, b in os.getenv("S_REG"):gmatch("(%x+)-?(%x*)") do a = tonumber(a, 16); for r = a, tonumber(b, 16) or a do want[r] = true end end end
  taps[#taps + 1] = s:install_write_tap(0x2000, 0x2001, "ym", function(o, v) if o == 0x2000 then reg = v; return end
    if reg == 0x12 or reg == 0x14 or not on() or (want and not want[reg]) then return end
    if ch and (reg == 8 and v or reg) & 7 ~= ch then return end
    print(string.format("t%d YM %02X=%02X c%d from %04X %s", tick, reg, v, s:read_u8(0x601b), s:read_u16(q["S"].value), show())) end) end
if os.getenv("S_REQ") then local site, tot = 0, {}
  local f = io.open(os.getenv("S_REQ")); for l in f:lines() do local b, a = parse(l:match("%S+"))
    taps[#taps + 1] = sp:install_read_tap(a, a, "q" .. l, function() if pc() == a and (not b or b == bank) then
      local k = string.format("%s=%02X mode%d step%d stage%d", l:match("%S+"), st["B"].value, rd(0x1001), rd(0x1005), rd(0x10c6)); if not tot[k] then tot[k] = { 0, fr } end; tot[k][1] = tot[k][1] + 1 end end) end; f:close()
  taps[#taps + 1] = sp:install_write_tap(0x1c, 0x1c, "latch", function(o, v) local k = string.format("SENT %02X mode%d stage%d", v, rd(0x1001), rd(0x10c6)); if not tot[k] then tot[k] = { 0, fr } end; tot[k][1] = tot[k][1] + 1 end)
  stop2 = emu.add_machine_stop_notifier(function() for k, v in pairs(tot) do print("REQ", k, "n", v[1], "first", v[2]) end end) end
stop3 = emu.add_machine_stop_notifier(function() print("ticks", tick, "frames", fr); for k, n in pairs(cnt) do print("total", k, n) end end)
if os.getenv("S_COV") then local x = {}
  for _, r in ipairs({ { 0x801b, 0x805c }, { 0x806e, 0x8c46 }, { 0xc594, 0xf402 } }) do taps[#taps + 1] = s:install_read_tap(r[1], r[2], "cov" .. r[1], function(o) if not x[o] and cpc.value == o then x[o] = true end end) end
  stop4 = emu.add_machine_stop_notifier(function() local f = io.open("log/" .. os.getenv("K_TAG") .. ".cov", "w"); for a in pairs(x) do f:write(string.format("X snd - %04X\n", a)) end; f:close() end) end
if os.getenv("S_COUNT") then local a, b = 0, 0; taps[#taps + 1] = sp:install_write_tap(0x1a, 0x1a, "cnt", function() a = a + 1 end); at(0x80f8, function() b = b + 1 end); stop5 = emu.add_machine_stop_notifier(function() print("sent", a, "run by the sound CPU", b) end) end
