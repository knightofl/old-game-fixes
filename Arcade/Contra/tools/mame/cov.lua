-- coverage: executed instruction starts of both CPUs, targets of indirect jumps, data reads -> runtime/log/<K_TAG>.cov (X cpu bank addr | D cpu bank addr bank reader)
dofile("../tools/mame/lib.lua"); local X, D = {}, {}
local function watch(name, dev, lo, banked) local d = m.devices[dev]; local s, c = d.spaces["program"], d.state["CURPC"]; local x, r = {}, {}; X[name], D[name] = x, r
  local function key(a) if banked and a < 0x8000 then return a + (bank + 1) * 0x10000 end return a end
  taps[#taps + 1] = s:install_read_tap(lo, 0xffff, "cov" .. name, function(o, v) local p = c.value
    if o == p then x[key(o)] = true elseif o < p or o > p + 5 then local k = key(o); if not r[k] then r[k] = key(p) end end end) end
watch("main", ":maincpu", 0x6000, true); watch("snd", ":audiocpu", 0x8000, false)
stopper = emu.add_machine_stop_notifier(function() local f = io.open("log/" .. (os.getenv("K_TAG") or "run") .. ".cov", "w")
  local function s(k) return (k >= 0x10000 and string.format("%X", (k >> 16) - 1) or "-") .. " " .. string.format("%04X", k & 0xffff) end
  for n, t in pairs(X) do for k in pairs(t) do f:write("X ", n, " ", s(k), "\n") end end
  for n, t in pairs(D) do for k, p in pairs(t) do f:write("D ", n, " ", s(k), " ", s(p), "\n") end end; f:close() end)
local last = ""; hooks[#hooks + 1] = function() local s = string.format("mode %d step %d stage %d/%d", rd(0x1001), rd(0x1005), rd(0x10c6), rd(0x10c7)); if s ~= last then last = s; print(fr, s, string.format("%04X %04X", rw(0x10b4), rw(0x10b0))) end end
