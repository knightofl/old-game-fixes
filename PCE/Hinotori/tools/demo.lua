-- 데모 3편의 매 틱 RAM을 적는다. 난수는 원본에서 뜬 값(mem.bin, r.txt)을 넣는다. 환경변수: DIR LBL TICKS
local A = {}
for l in io.lines(os.getenv("LBL")) do local a, n = l:match("^al (%x+) %.([%w_]+)"); if a then A[n] = tonumber(a, 16) end end
local D = os.getenv("DIR"); local h = io.open(D .. "/mem.bin", "rb"); local mem = h:read("a"); h:close()
local R = {}; for l in io.lines(D .. "/r.txt") do local t, a, v = l:match("(%d+) (%x+) (%d+)"); R[#R + 1] = {tonumber(t), tonumber(v)} end
local out, rl = io.open(D .. "/pce.bin", "wb"), io.open(D .. "/r_pce.txt", "w")
local cpu, wr, pm = emu.cpuType.pce, emu.memType.pceWorkRam, emu.memType.pceMemory
local function ex(a, fn) emu.addMemoryCallback(fn, emu.callbackType.exec, a, a, cpu, pm) end
local function r(a) return emu.read(a, wr) end
local n, ri, on, lim = 0, 0, false, tonumber(os.getenv("TICKS"))
ex(A.k_play_update, function()
  on = r(0x302) & 1 == 1 and r(0x300) == 2
  if not on then return end
  local t = {}; for a = 0, 8191 do t[a + 1] = string.char(emu.read(a, wr)) end
  out:write(table.concat(t)); n = n + 1
  while R[ri + 1] and R[ri + 1][1] < n do ri = ri + 1 end      -- 이 틱의 첫 R 값으로 맞춘다
  if n >= lim then out:close(); rl:close(); emu.stop(0) end
end)
ex(A.rnd_xor + 16, function()       -- eor (zPtr): 원본이 읽은 바이트를 빈 칸에 놓고 거기를 가리킨다
  if not on then return end
  local a = r(A.zL0) | r(A.zH0) << 8
  emu.write(0x1EF0, mem:byte(a + 1) or 0, wr); emu.write(A.zPtr, 0xF0, wr); emu.write(A.zPtr + 1, 0x3E, wr)
end)
ex(A.r_reg + 14, function()         -- lsr a 바로 앞
  if not on then return end
  ri = ri + 1; local v = R[ri]
  if v and v[1] == n then emu.setState({["cpu.a"] = v[2] * 2 & 255}) else rl:write(n, " 남는 호출\n") end
end)
