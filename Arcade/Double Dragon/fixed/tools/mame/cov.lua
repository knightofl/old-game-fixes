-- Coverage: executed instruction starts, non-sequential edges and ROM data reads for all three CPUs.
-- env: K_TAG log name, K_SEED, K_PLAY=1 random player, K_TWO=1 two players, K_SNAP frames between snapshots
-- Log lines: X cpu bank addr | E cpu bank from bank to | D cpu bank addr bank reader_pc   (bank - = fixed)
local E = function(n, d) return tonumber(os.getenv(n) or "") or d end
local m = manager.machine
local tag = os.getenv("K_TAG") or "run"
math.randomseed(E("K_SEED", 1))
taps = {}
local bank = 0
local mainsp = m.devices[":maincpu"].spaces["program"]
taps[1] = mainsp:install_write_tap(0x3808, 0x3808, "bank", function(o, d) bank = d >> 5 end)
local X, Ed, D = {}, {}, {}
local skip = { main = { [0xB856] = true, [0xB893] = true }, sub = { [0xC060] = true }, snd = {} }  -- ROM checksum loops
local function watch(name, dev, lo, hi, banked)
  local d = m.devices[dev]; local sp, st = d.spaces["program"], d.state["CURPC"]
  local x, e, r = {}, {}, {}; X[name], Ed[name], D[name] = x, e, r
  local prev, sk = 0, skip[name]
  local function key(a) if banked and a >= 0x4000 and a < 0x8000 then return a + (bank + 1) * 0x10000 end return a end
  taps[#taps + 1] = sp:install_read_tap(lo, hi, "cov" .. name, function(o, v, mask)
    local p = st.value
    if o == p then
      local k = key(o); x[k] = true
      local df = k - prev
      if df <= 0 or df > 5 then e[prev * 0x100000 + k] = true end
      prev = k
    elseif (o < p or o > p + 5) and not sk[p] then
      local k = key(o); if not r[k] then r[k] = key(p) end
    end
  end)
end
watch("main", ":maincpu", 0x4000, 0xffff, true)
watch("sub", ":sub", 0xc000, 0xffff, false)
watch("snd", ":soundcpu", 0x8000, 0xffff, false)
local function fld(port, n) return m.ioport.ports[port].fields[n] end
local dsw = m.ioport.ports[":DSW1"]
for n, f in pairs(dsw.fields) do if n == "Lives" and E("K_INF", 1) == 1 then f.user_value = 0 end end
-- K_MISSION=1..3: replace the mission number the game writes at a new game ($824E); K_KEEP=1: refill player energy
local mission = E("K_MISSION", 0)
if mission > 0 then
  local cp = m.devices[":maincpu"].state["CURPC"]
  taps[#taps + 1] = mainsp:install_write_tap(0x36, 0x36, "mission", function(o, d) if cp.value == 0x824E then return mission end end)
end
local fr, hold = 0, "P1 Right"
player = nil
if E("K_PLAY", 0) == 1 then dofile("../tools/mame/player.lua") end
notifier = emu.add_machine_frame_notifier(function()
  fr = fr + 1
  if E("K_SNAP", 0) > 0 and fr % E("K_SNAP", 0) == 0 then m.video:snapshot() end
  if player then player(fr, m, mainsp) end
end)
stopper = emu.add_machine_stop_notifier(function()
  local f = io.open("log/" .. tag .. ".cov", "w")
  local function s(k) return (k >= 0x10000 and tostring((k >> 16) - 1) or "-") .. " " .. string.format("%04X", k & 0xffff) end
  for n, t in pairs(X) do for k in pairs(t) do f:write("X ", n, " ", s(k), "\n") end end
  for n, t in pairs(Ed) do for k in pairs(t) do f:write("E ", n, " ", s(k // 0x100000), " ", s(k % 0x100000), "\n") end end
  for n, t in pairs(D) do for k, p in pairs(t) do f:write("D ", n, " ", s(k), " ", s(p), "\n") end end
  f:close()
end)
