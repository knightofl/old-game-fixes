-- One sound command per slot, on both machines, for -wavwrite recordings: K_CMDS="01:30,02:2" (hex code : seconds). Main CPU of the arcade is parked.
-- On the port the driver state (own pch vol ins nte) is printed at the frames K_AT.
local m = manager.machine; local pce = m.system.name == "pce"; local main = m.devices[":maincpu"]; local ms = main.spaces["program"]
local cmds = {}; for c, t in os.getenv("K_CMDS"):gmatch("(%x+):([%d.]+)") do cmds[#cmds + 1] = { tonumber(c, 16), tonumber(t) } end
local lab = {}; if pce then for l in io.lines(os.getenv("K_LBL") or "../pce/build/ddragon.lbl") do local a, k = l:match("^al (%x+) %.(%S+)$"); if a then lab[k] = tonumber(a, 16) end end end
local at = {}; for n in (os.getenv("K_AT") or ""):gmatch("%d+") do at[tonumber(n)] = true end
local function now() return m.time:as_double() end
local P = function(k) return lab[k] - 0x2000 + 0x1f0000 end
local function send(c)
  if not pce then ms:write_u8(0x380e, c); return end
  local w = ms:read_u8(P "snd_w"); mine = true; ms:write_u8(P "snd_buf" + w, c); mine = false; ms:write_u8(P "snd_w", (w + 1) % 8) end
local fr, i, nxt = 0, 1, 3
n = emu.add_machine_frame_notifier(function() fr = fr + 1
  if not pce and fr >= 120 then ms:write_u8(0xf00, 0x20); ms:write_u8(0xf01, 0xfe); main.state["CC"].value = 0x50; main.state["PC"].value = 0xf00 end
  if at[fr] and pce then for _, k in ipairs { "own", "pch", "vol", "ins", "nte", "kon" } do local s = k .. " "; for j = 0, 7 do s = s .. string.format("%02X ", ms:read_u8(P(k) + j)) end; print(fr, s) end end
  if now() >= nxt then if i > #cmds then m:exit(); return end
    send(cmds[i][1]); nxt = nxt + cmds[i][2]; i = i + 1 end
end)
-- commands of the running game are replaced by one without effect
if pce then tap = ms:install_write_tap(P "snd_buf", P "snd_buf" + 7, "s", function(o, d) if not mine and fr > 60 then return 0x7f end end) end
