-- 사운드 명령을 하나씩 울리며 틱마다 SN76489 두 개의 상태를 적는다: log/TAG.snd = 틱마다 톤 주기 6 x 2, 음량 8 (20바이트)
-- 아케이드(mikie)에서는 칩에 쓰는 값을, PC 엔진판(pce)에서는 흉내 내는 레지스터 snd_reg, snd_vol 을 읽는다. M_CMDS="01 0B .." M_TICKS=명령마다의 틱
local m = manager.machine; local PCE = m.system.name == "pce"; local cpu = m.devices[":maincpu"]; local sp = cpu.spaces["program"]
local cmds = {}; for c in (os.getenv("M_CMDS") or "01"):gmatch("%x+") do cmds[#cmds + 1] = tonumber(c, 16) end
local T = tonumber(os.getenv("M_TICKS") or "3000"); local out = io.open("log/" .. os.getenv("M_TAG") .. ".snd", "wb"); local k, t = 0, 0; local wait = tonumber(os.getenv("M_WAIT") or "3000")
local state, send
local function tick()
  if wait > 0 then wait = wait - 1; if wait == 200 then send(0) end; if wait > 0 then return end; k = 1; t = 0; send(cmds[1]); return end
  t = t + 1; if t > 3 then out:write(state()) end
  if t == T then send(0) elseif t == T + 40 then k = k + 1; t = 0; if k > #cmds then out:close(); m:exit() else send(cmds[k]) end end
end
if PCE then
  local lbl = {}; for l in io.lines((os.getenv("PCE_BUILD") or "../pce/gen/mikie") .. "/mikie.lbl") do local a, n = l:match("al (%x+) %.(%S+)"); if a then lbl[n] = tonumber(a, 16) end end
  local P = function(a) return a < 0x100 and 0x1f0000 + a or 0x1f0000 + (a & 0x1fff) end
  state = function() local s = {}; for i = 0, 5 do s[#s + 1] = string.char(sp:read_u8(P(lbl.snd_reg + i)), sp:read_u8(P(lbl.snd_reg + 6 + i))) end
    for i = 0, 7 do s[#s + 1] = string.char(sp:read_u8(P(lbl.snd_vol + i))) end; return table.concat(s) end
  send = function(c) local w = sp:read_u8(P(lbl.snd_w)); sp:write_u8(P(lbl.snd_buf + w), c); sp:write_u8(P(lbl.snd_w), (w + 1) & 7) end
  -- 게임이 보내는 명령은 버린다: 게임을 일시 정지 상태로 두지 않고 고리에 넣는 루틴이 쓰는 값을 무시한다
  local st = cpu.state; local bank = lbl.SNDCODE * 0x2000; local done = false
  t0 = sp:install_write_tap(P(lbl.snd_w), P(lbl.snd_w), "w", function(o, d) if st["PC"].value >= 0xc000 and not own then return sp:read_u8(P(lbl.snd_w)) end end)
  t1 = sp:install_read_tap(bank, bank, "tick", function() if st["CURPC"].value == lbl.snd_tick and not done then done = true; own = true; tick(); own = false; done = false end end)
else
  local z = m.devices[":audiocpu"]; local zp = z.spaces["program"]; local zs = z.state; local reg, vol, latch, val = {}, {}, { 0, 0 }, 0
  for i = 0, 5 do reg[i] = 0 end; for i = 0, 7 do vol[i] = 15 end
  local function wr(chip, v)            -- chip 0 = sn2(슬롯 1-3), 1 = sn1
    if v & 0x80 ~= 0 then latch[chip + 1] = (v >> 4) & 7 end; local r = latch[chip + 1]; local c = r >> 1
    if r & 1 == 1 then vol[c == 3 and 6 + chip or chip * 3 + c] = v & 15
    elseif c < 3 then local i = chip * 3 + c; if v & 0x80 ~= 0 then reg[i] = reg[i] & 0x3f0 | v & 15 else reg[i] = reg[i] & 15 | (v & 0x3f) << 4 end end end
  t1 = zp:install_write_tap(0x8000, 0x8004, "sn", function(o, d) if o == 0x8000 then val = d elseif o == 0x8002 then wr(1, val) elseif o == 0x8004 then wr(0, val) end end)
  state = function() local s = {}; for i = 0, 5 do s[#s + 1] = string.char(reg[i] & 255, reg[i] >> 8) end; for i = 0, 7 do s[#s + 1] = string.char(vol[i]) end; return table.concat(s) end
  local own = false; send = function(c) own = true; sp:write_u8(0x2400, c); sp:write_u8(0x2002, 0); sp:write_u8(0x2002, 1); own = false end
  t3 = sp:install_write_tap(0x2002, 0x2002, "irq", function(o, d) if not own then return 0 end end)
  t2 = zp:install_read_tap(0x0188, 0x0188, "tick", function() if zs["CURPC"].value == 0x188 then tick() end end)
end
