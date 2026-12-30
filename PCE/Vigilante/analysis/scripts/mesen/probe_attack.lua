-- BOT_PROBE: screenshot each (type, variant, attack state) a few frames after the state is entered, with the
-- grabbing thugs removed. Positions are 1/32 pixel; $204D/E is the camera x.
local atk = {[0xB1] = {[9]=1,[10]=1,[11]=1,[12]=1,[13]=1}, [0xB9] = {[6]=1}, [0xBD] = {[4]=1}, [0xBF] = {[2]=1,[10]=1},
  [0x8F] = {[0]=1}, [0x91] = {[9]=1,[19]=1,[20]=1,[25]=1}, [0x96] = {[7]=1,[19]=1}, [0x85] = {[0]=1,[3]=1,[4]=1},
  [0x99] = {[10]=1,[15]=1,[20]=1,[24]=1}, [0x9B] = {[3]=1,[4]=1,[10]=1}, [0xC7] = {[0]=1,[1]=1,[3]=1}, [0x87] = {[1]=1}}
local age, done = {}, {}
emu.addEventCallback(function()
  local stage, cam = L.r(0x2753), L.r16(0x204D, 0x204E)
  for i = 0, 62 do
    local t = L.r(0x2911 + i)
    if not os.getenv("BOT_FORCE") and t >= 0xA0 and t <= 0xA3 then L.w(0x2911 + i, 0) end
    local st = L.r(0x2D01 + i)
    if atk[t] and atk[t][st] then
      age[i] = (age[i] or 0) + 1
      local k = string.format("%02X_v%d_t%d_s%d", t, (t < 0xB0) and 0 or L.r(0x2D7F + i), st, stage)
      local sx = ((L.r16(0x2B87 + i, 0x2BC6 + i) - cam) & 0xFFFF) // 32
      local n = done[k] or 0
      if n < (os.getenv("BOT_FORCE") and 12 or 2) and (age[i] == 10 or (os.getenv("BOT_FORCE") and age[i] % 8 == 0)) and sx > 20 and sx < 236 then
        done[k] = n + 1
        L.shot(string.format("%s_%s_%d_x%d.png", BOT_OUT_NAME, k, n, sx))
      end
    else
      age[i] = 0
    end
  end
end, emu.eventType.endFrame)
