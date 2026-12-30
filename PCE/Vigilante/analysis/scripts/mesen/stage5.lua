-- Reach stage index 4 and exercise states $3C-$3F.
-- Pokes (declared): $2753=4 when obj_type_10 ($F396) runs; $27D6 bits 0-4 cleared and $27C9=$70 before each object loop.
dofile(os.getenv("MESEN_OUT") .. "/../../scripts/mesen/lib.lua")
local P = 8 -- re-detected every frame: the slot whose type is in $20..$4F
local function find_player()
  for i = 0, 62 do local v = L.r(0x2911 + i); if v >= 0x20 and v < 0x50 then P = i; return end end
end
local out = L.open("stage5.tsv")
out:write("frame\tstate\tx_px\ty_px\tvx\tvy\tcnt\ttimer\tanim\tpad\n")
L.on(0xF396, function() L.w(0x2753, 4) end)
L.on(0xE7B7, function() L.w(0x27D6, L.r(0x27D6) & 0xE0); if L.frame > 1500 then L.w(0x27C9, 0x70) end end)
local last, shots, phase, pt = -1, {}, "walk", 0
local function px() return L.r16(0x2B87 + P, 0x2BC6 + P) / 16 end
local function shot_once(n) if not shots[n] then shots[n] = true; L.shot(n) end end
emu.addEventCallback(function()
  L.frame = L.frame + 1
  find_player()
  local f, st = L.frame, L.r(0x2911 + P)
  local pad = ""
  if (f >= 400 and f < 406) or (f >= 640 and f < 646) then pad = "run" end
  if f == 1700 then
    L.shot("s5_start.png")
    out:write(string.format("# start slot=%d stage=%d x=%.1f min=%d max=%d startx_hi=%d\n",
      P, L.r(0x2753), px(), L.r(0x270B) * 16, L.r(0x270C) * 16, L.r(0x270A)))
  end
  if f > 1700 then
    pt = pt + 1
    if phase == "walk" then
      pad = px() < 1372 and "right" or "left"
      if st == 0x3C then phase, pt = "fall", 0 end
    elseif phase == "fall2" then
      pad = ""
      if st == 0x3E then phase, pt = "hang2", 0 end
    elseif phase == "hang2" then
      if     pt < 30 then pad = ""
      elseif pt < 60 then pad = "down"
      elseif pt < 90 then pad = "down right"
      else pad = os.getenv("HANG_DIR") or "right" end
      if st == 0x3F then shot_once("s5_getup_left.png") end
      if st == 0x20 or st == 0x21 then phase, pt = "after2", 0 end
    elseif phase == "after2" then
      pad = ""
      if pt == 5 then phase = "end" end
    elseif phase == "fall" then
      pad = ""
      if st == 0x3E then phase, pt = "hang", 0 end
    elseif phase == "hang" then
      -- try inputs one at a time: nothing, down, left, right
      if     pt < 90  then pad = ""
      elseif pt < 120 then pad = "down"
      elseif pt < 150 then pad = "down up"
      elseif pt < 180 then pad = os.getenv("HANG_DIR1") or "left"
      elseif pt < 210 then pad = os.getenv("HANG_DIR2") or "right"
      else pad = "up" end
      if st == 0x3F then shot_once("s5_getup.png") end
      if st == 0x20 or st == 0x21 then phase, pt = "done", 0 end
    else
      -- second pass: walk back left so the fall happens while facing left
      pad = "left"
      if pt < 2 then shot_once("s5_after.png") end
      if phase == "done" and st == 0x3C then phase, pt = "fall2", 0 end
    end
  end
  if st == 0x3C then shot_once("s5_3c.png") end
  if st == 0x3D and phase == "fall" then shot_once("s5_3d.png") end
  if st == 0x3E then shot_once("s5_3e.png") end
  if f > 1700 and (st ~= last or f % 15 == 0 or (phase:find("hang") or phase:find("fall"))) then
    out:write(string.format("%d\t%02X\t%.1f\t%.1f\t%d\t%d\t%02X\t%d\t%04X\t%s\n", f, st, px(),
      L.r16(0x2C05 + P, 0x2C44 + P) / 16, L.r(0x2B09 + P), L.r(0x2B48 + P), L.r(0x2CC2 + P), L.r(0x2DBE + P),
      L.r16(0x27BD, 0x27BE), pad))
    last = st
  end
  L.setpad(pad)
  if phase == "end" or f > 4000 then out:close(); emu.stop(0) end
end, emu.eventType.endFrame)
