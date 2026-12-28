-- PC Engine port, real joypad input: K_CASE = pause | two | over | soft. Prints state changes, pictures to runtime/shots/flow_<case>_*
local m = manager.machine; local mem = m.devices[":maincpu"].spaces["program"]; local R = 0x1F0000 - 0x2000
dofile(os.getenv("K_ROOT") .. "/tools/mame/shot.lua"); dofile(os.getenv("K_ROOT") .. "/tools/mame/pce_guard.lua")
local case = os.getenv("K_CASE"); local fr, last, t0 = 0, "", nil
local F = {}; for t, p in pairs(m.ioport.ports) do for n, f in pairs(p.fields) do if n:find("P1") then F[n:gsub("^P1 ", "")] = f end end end
if case == "list" then for n in pairs(F) do print("FIELD " .. n) end end
local function set(n, v) for k, f in pairs(F) do if k:lower():find(n) then f:set_value(v and 1 or 0) end end end
local function rd(a) return mem:read_u8(a + R) end
fl = emu.add_machine_frame_notifier(function() fr = fr + 1
  local start = case == "two" and "select" or "run"
  local s = string.format("main=%d attract=%d sub=%d player=%d two=%d lives=%d rank=%d", rd(0x2A02), rd(0x2A05), rd(0x2A08), rd(0x2A1C), rd(0x2A1D), rd(0x2A78), rd(0x2A08) == 7 and rd(0x3207) or 0)
  if s ~= last then print("f" .. fr .. " " .. s); last = s; n = (n or 0) + 1; shot(string.format("flow_%s_%05d", case, fr)) end
  if fr == 90 then shot("flow_" .. case .. "_00090") end
  if fr < 200 then return end
  if fr < 206 then set(start, true) elseif fr == 206 then set(start, false) end
  local play = rd(0x2A02) == 2 and rd(0x2A08) == 4
  if play and not t0 then t0 = fr end
  if (case == "over" or case == "two") and play and rd(0x2A78) > 1 and case == "over" then mem:write_u8(0x2A78 + R, 1) end
  if case == "two" and play and rd(0x2A78) > 2 then mem:write_u8(0x2A78 + R, 2) end
  if (case == "over" or case == "two") and play and fr % 60 == 0 then mem:write_u8(0x2A85 + R, 0); mem:write_u8(0x2A86 + R, 2) end    -- let the time run out
  if case == "over" and play then mem:write_u8(0x2A82 + R, 9) end                       -- enough points for the ranking
  if rd(0x2A02) == 2 and rd(0x2A08) == 7 then set("button ii", fr % 60 < 5) ; if fr % 100 == 0 then shot(string.format("flow_%s_%05d", case, fr)) end end
  if t0 and (case == "pause" or case == "soft") then local t = fr - t0
    if case == "pause" then
      set("run", t >= 200 and t < 206 or t >= 400 and t < 406)
      if t == 190 or t == 260 or t == 390 or t == 460 then print("t", t, "frame_count", rd(0x2A1F) * 256 + rd(0x2A20)); shot(string.format("flow_pause_t%03d", t)) end
    else set("run", t > 100 and t < 110); set("select", t > 100 and t < 110) end end end)
