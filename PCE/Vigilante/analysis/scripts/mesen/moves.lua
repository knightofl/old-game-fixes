-- Run input scenarios from the stage-1 savestate and log the player object once per frame.
-- Pokes (declared): $27D6 bits 0-4 cleared before each object loop (no hit/grab reactions);
-- scenarios with weapon=true write $2757=1.
dofile(os.getenv("MESEN_OUT") .. "/../../scripts/mesen/lib.lua")
local P = 8 -- player slot (observed)
local state = assert(io.open(L.dir .. "/stage1.state", "rb")):read("a")

-- steps: {frames, "buttons"}
local S = {
  { "punch",        { {2,"ii"}, {40,""} } },
  { "kick",         { {2,"i"},  {40,""} } },
  { "crouch_punch", { {10,"down"}, {2,"down ii"}, {36,"down"} } },
  { "crouch_kick",  { {10,"down"}, {2,"down i"},  {36,"down"} } },
  { "walk_punch",   { {20,"right"}, {2,"right ii"}, {36,"right"} } },
  { "walk_kick",    { {20,"right"}, {2,"right i"},  {36,"right"} } },
  { "weapon_punch", { {2,"ii"}, {30,""} }, weapon = true },
  { "weapon_cpunch",{ {10,"down"}, {2,"down ii"}, {30,"down"} }, weapon = true },
  { "punch_chain",  { {2,"ii"}, {6,""}, {2,"ii"}, {40,""} } },
  { "punch_chain2", { {2,"ii"}, {14,""}, {2,"ii"}, {50,""} } },
  { "jump",         { {2,"up"}, {45,""} } },
  { "jump_right",   { {2,"up right"}, {10,"right"}, {35,"left"} } },
  { "jump_punch_e", { {2,"up"}, {4,""}, {2,"ii"}, {40,""} } },
  { "jump_punch_l", { {2,"up"}, {22,""}, {2,"ii"}, {22,""} } },
  { "jump_kick_e",  { {2,"up"}, {4,""}, {2,"i"},  {40,""} } },
  { "weapon_jpunch",{ {2,"up"}, {4,""}, {2,"ii"}, {40,""} }, weapon = true },
}

local out = L.open("moves.tsv")
out:write("scen\tt\tstate\tcnt\tspd\tflags\tx\ty\tvx\tvy\tanim\tbw\tbdx\tbdy\tbh\tcalls\tdraws\n")
local si, t, total, calls, draws, loading, weapon = 0, 0, 0, 0, 0, true, false
local sx, sy, anim = 0, 0, 0
local seq = {}
local function next_scen()
  si = si + 1
  if si > #S then out:close(); emu.stop(0); return false end
  seq = {}
  for _ = 1, 4 do seq[#seq + 1] = "" end
  for _, st in ipairs(S[si][2]) do for _ = 1, st[1] do seq[#seq + 1] = st[2] end end
  weapon = S[si].weapon or false
  t, loading = 0, true
  return true
end
next_scen()

L.on(0xE7B7, function()
  if loading then loading = false; emu.loadSavestate(state); return end
  L.w(0x27D6, L.r(0x27D6) & 0xE0)
  if weapon then L.w(0x2757, 1) end
end)
L.on(0xE7D4, function() if emu.getState()["cpu.x"] == P then calls = calls + 1 end end)
L.on(0x4D91, function()
  if emu.getState()["cpu.x"] == P then
    draws = draws + 1
    sx = L.r16(0x27E1, 0x27E2); sy = L.r16(0x27E3, 0x27E4); anim = L.r16(0x27BD, 0x27BE)
  end
end)
local function s8(v) if v > 127 then return v - 256 end return v end
local function s16(v) if v > 32767 then return v - 65536 end return v end
emu.addEventCallback(function()
  if loading or si > #S then return end
  t = t + 1
  if t > 1 then
    local w, h = L.r(0x27FC), L.r(0x27FF)
    local bdx, bdy = 0, 0
    if w > 0 then
      bdx = s16((L.r16(0x27FA, 0x27FB) - w // 2 - sx) % 65536)
      bdy = s16((L.r16(0x27FD, 0x27FE) - h // 2 - sy) % 65536)
    end
    out:write(string.format("%s\t%d\t%02X\t%02X\t%02X\t%02X\t%d\t%d\t%d\t%d\t%04X\t%d\t%d\t%d\t%d\t%d\t%d\n",
      S[si][1], t - 5, L.r(0x2911 + P), L.r(0x2CC2 + P), L.r(0x2C83 + P), L.r(0x2D01 + P),
      L.r16(0x2B87 + P, 0x2BC6 + P), L.r16(0x2C05 + P, 0x2C44 + P), s8(L.r(0x2B09 + P)), s8(L.r(0x2B48 + P)),
      anim, w, bdx, bdy, h, calls, draws))
  end
  calls, draws = 0, 0
  L.setpad(seq[t] or "")
  if t > #seq and not next_scen() then return end
end, emu.eventType.endFrame)
