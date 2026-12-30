-- Autoplay for code/data coverage. Writes <name>.cdl (one flag byte per PRG ROM byte), <name>.log, screenshots.
-- env: BOT_NAME, BOT_MODE=god|ghost|mortal|attract, BOT_SEED, BOT_FRAMES, BOT_STAGE (optional forced start stage)
-- ghost = god + no hit/grab/body-block reactions ($27D6 bits 0-4 cleared). god mode pokes: health $27C9, timer $270F, time-up bit $27CA&$10, boss HP $27DC=1 once it is older than a while.
dofile((os.getenv("MESEN_SCRIPT_DIR") or (os.getenv("MESEN_OUT") .. "/../../scripts/mesen")) .. "/lib.lua")
local name = os.getenv("BOT_NAME") or "bot"
local mode = os.getenv("BOT_MODE") or "god"
local frames = tonumber(os.getenv("BOT_FRAMES") or "20000")
local stage0 = tonumber(os.getenv("BOT_STAGE") or "")
math.randomseed(tonumber(os.getenv("BOT_SEED") or "1"))
local out = L.open(name .. ".log")
local mprs = {}
local shift = tonumber(os.getenv("BOT_SHIFT") or "0")   -- bank 0 code moved by this many bytes (reloc_test.py)
local shot_every = tonumber(os.getenv("BOT_SHOT") or "1500")

local P
local function find_player()
  P = nil
  for i = 0, 62 do local v = L.r(0x2911 + i); if v >= 0x20 and v < 0x50 then P = i; return v end end
end

if stage0 then
  local done = false
  L.on(0xF396 + shift, function() if not done then done = true; L.w(0x2753, stage0) end end)
end

-- NOTE: a PC in RAM (MPR $F8) is written as offset $5xxxx; gen.py knows this.
-- BOT_XREF=1: for every ROM byte, record who read it first: <name>.xref = romoff pc_off vram_addr vdc_reg
local xref, seen = nil, {}
if os.getenv("BOT_XREF") then
  xref = L.open(name .. ".xref")
  local function phys(b) if b < 0x40 then return b & 0x1F end return 0x20 + (b & 0x0F) end
  emu.addMemoryCallback(function(addr)
    local a = emu.convertAddress(addr, emu.memType.pceMemory)
    if not a or a.memType ~= emu.memType.pcePrgRom or seen[a.address] then return end
    seen[a.address] = true
    local s = emu.getState()
    local pc = s["cpu.pc"]
    xref:write(string.format("%05X %05X %04X %d %d\n", a.address,
      phys(s["memoryManager.mpr[" .. (pc >> 13) .. "]"]) * 0x2000 + (pc & 0x1FFF),
      s["vdc.memAddrWrite"], s["vdc.currentReg"], L.r(0x2753)))
  end, emu.callbackType.read, 0, emu.getMemorySize(emu.memType.pcePrgRom) - 1, emu.cpuType.pce, emu.memType.pcePrgRom)
end

local boss_age = 0
L.on(0xE7B7 + shift, function()
  if (mode ~= "god" and mode ~= "ghost") or not P or BOT_NOGOD then return end
  if L.r(0x2911 + P) >= 0x40 then return end   -- clear sequence: the bonus tally drains timer and health
  if mode == "ghost" then L.w(0x27D6, L.r(0x27D6) & 0xE0) end
  L.w(0x27C9, 0x70); L.w(0x27CA, L.r(0x27CA) & 0xEF)
  L.w(0x270F, 0x99)
  if not os.getenv("BOT_KEEPBOSS") and L.r(0x27DC) > 1 then
    boss_age = boss_age + 1
    if boss_age > 900 then L.w(0x27DC, 1); boss_age = 0 end
  end
end)

if os.getenv("BOT_PROBE") then BOT_OUT_NAME = name; dofile(os.getenv("BOT_PROBE")) end

local act, left, dir, fwd, lastx, stuck = "", 0, "right", "right", -1, 0
local function choose()
  if BOT_CHOOSE then local a, n = BOT_CHOOSE(P, dir); if a then return a, n end end   -- a probe may steer
  local r = math.random(100)
  local d = dir
  if r <= 34 then return d, math.random(20, 90)
  elseif r <= 56 then return (math.random(2) == 1 and "ii" or d .. " ii"), 3
  elseif r <= 66 then return (d == "right" and "left" or "right"), math.random(2, 24)
  elseif r <= 76 then return (math.random(2) == 1 and "i" or d .. " i"), 3
  elseif r <= 84 then return (math.random(2) == 1 and "down ii" or "down i"), 3
  elseif r <= 90 then return "up " .. d, 3
  elseif r <= 95 then return (math.random(2) == 1 and "i" or "ii"), 2
  elseif r <= 98 then return "down", math.random(5, 40)
  else return "", math.random(5, 90) end
end

-- BOT_HASH=n: every n frames write hashes of video RAM, sprite table and palette (contain no code addresses)
local hash_every, hashes = tonumber(os.getenv("BOT_HASH") or ""), nil
if hash_every then hashes = L.open(name .. ".hash") end
local function hash(mt)
  local h = 0
  for a = 0, emu.getMemorySize(mt) - 4, 4 do h = (h * 1000003 + emu.read32(a, mt)) & 0xFFFFFFFFFFFF end
  return h
end

local lstage, lstate = -1, -1
emu.addEventCallback(function()
  L.frame = L.frame + 1
  local f = L.frame
  local s = emu.getState()
  for i = 0, 7 do mprs[i * 256 + s["memoryManager.mpr[" .. i .. "]"]] = true end
  local st = find_player()
  local stage = L.r(0x2753)
  local pad = ""
  if mode ~= "attract" then
    if (f >= 400 and f < 406) or (f >= 640 and f < 646) then pad = "run"
    elseif f > 700 then
      if P then
        local x = L.r16(0x2B87 + P, 0x2BC6 + P) // 16
        if stage ~= lstage then
          fwd = (x < (L.r(0x270B) + L.r(0x270C)) * 8) and "right" or "left"
          dir, stuck = fwd, 0
        end
        if f % 240 == 0 then
          if math.abs(x - lastx) < 8 then stuck = stuck + 1 else stuck = 0; dir = fwd end
          if stuck >= 3 then dir = dir == "right" and "left" or "right"; stuck = 0 end
          lastx = x
        end
      end
      if left <= 0 then
        -- release one frame between actions so presses register as new
        if act ~= "" and act:find("i") then act, left = "", 1 else act, left = choose() end
      end
      left = left - 1
      pad = act
      if st == 0x3E and os.getenv("REST_GOAL") ~= "hang" then pad = (f % 64 < 8) and "up" or ((f % 64 >= 32 and f % 64 < 40) and "left" or "") end
      -- pause and unpause now and then; Run also answers continue/start prompts
      if f % 2500 < 4 or (f % 2500 >= 60 and f % 2500 < 64) then pad = "run" end
      if not P and f % 180 < 4 then pad = "run" end
    end
  end
  L.setpad(pad)
  if hashes and f % hash_every == 0 then
    hashes:write(string.format("%d %x %x %x\n", f, hash(emu.memType.pceVideoRam), hash(emu.memType.pceSpriteRam),
      hash(emu.memType.pcePaletteRam))); hashes:flush()
  end
  if stage ~= lstage then out:write(string.format("frame %d stage %d state %02X\n", f, stage, st or 0)); out:flush(); lstage = stage end
  if f % shot_every == 0 then
    L.shot(string.format("%s_%06d.png", name, f))
    out:write(string.format("frame %d stage %d state %02X x=%d boss=%d lives=%d\n", f, stage, st or 0,
      P and L.r16(0x2B87 + P, 0x2BC6 + P) // 16 or -1, L.r(0x27DC), L.r(0x2755))); out:flush()
  end
  if f % 3000 == 0 or f >= frames then
    local cdl = emu.getCdlData(emu.memType.pcePrgRom)
    local n = emu.getMemorySize(emu.memType.pcePrgRom)
    local parts = {}
    for i = 0, n - 1, 4096 do
      local t = {}
      for j = i, math.min(i + 4095, n - 1) do t[#t + 1] = cdl[j] end
      parts[#parts + 1] = string.char(table.unpack(t))
    end
    local fh = assert(io.open(L.dir .. "/" .. name .. ".cdl", "wb")); fh:write(table.concat(parts)); fh:close()
  end
  if f >= frames then
    local m = {}
    for k in pairs(mprs) do m[#m + 1] = string.format("%d:%02X", k // 256, k % 256) end
    table.sort(m); out:write("mpr " .. table.concat(m, " ") .. "\n"); out:close(); emu.stop(0)
  end
end, emu.eventType.endFrame)
