-- Works on the arcade game and on the PC Engine port: one RAM record per game frame (frame_count in play) to
-- runtime/sync_<K_TAG>.bin: 2 bytes frame_count + $2800-$3FFF; pictures at the frame counts in K_SHOTS (comma list)
local m = manager.machine; local cpu = m.devices[":maincpu"]; local mem = cpu.spaces["program"]
dofile(os.getenv("K_ROOT") .. "/tools/mame/shot.lua")
local pce = m.system.name == "pce"; local off = pce and 0x1F0000 - 0x2000 or 0
local tag = os.getenv("K_TAG") or (pce and "pce" or "arc"); local out = io.open("sync_" .. tag .. ".bin", "wb")
local want = {}; for n in (os.getenv("K_SHOTS") or ""):gmatch("%d+") do want[tonumber(n)] = true end
local last, n, on, late = -1, 0, false, nil
local max = tonumber(os.getenv("K_MAX") or "1500")
local function rd(a) return mem:read_u8(a + off) end
local function sample()
  if late then shot(string.format("%s_%05d", tag, late)); late = nil end
  local play = rd(0x2A02) == 1 and rd(0x2A05) == 2 and rd(0x2A08) == 4 or rd(0x2A02) == 2 and rd(0x2A08) == 4
  if not play then if on then out:close(); m:exit() end return end
  local fc = rd(0x2A1F) * 256 + rd(0x2A20); if fc == last then return end
  on = true; last = fc; n = n + 1
  local t = {}; for a = 0x2800, 0x3FFF do t[#t + 1] = string.char(rd(a)) end
  out:write(string.char(fc >> 8, fc & 255), table.concat(t))
  if want[fc] then late = fc end
  if n >= max then out:close(); m:exit() end end
if pce then dofile(os.getenv("K_ROOT") .. "/tools/mame/pce_guard.lua") end
if pce then                                    -- sample when the frame's work is done: vbl_busy is cleared
  local a; for l in io.lines((os.getenv("K_BUILD") or os.getenv("K_ROOT") .. "/pce/build") .. "/shaolin.lbl") do a = a or l:match("^al (%x+) %.vbl_busy$") end
  sy = mem:install_write_tap(0x1F0000 + tonumber(a, 16), 0x1F0000 + tonumber(a, 16), "s", function(o, d) if d == 0 then sample() end end)
else sy = emu.add_machine_frame_notifier(sample) end
