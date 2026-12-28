-- Random player: coins, start, then walk right with random fights. Uses only inputs (infinite lives by DIP).
local E = function(n, d) return tonumber(os.getenv(n) or "") or d end
local two = E("K_TWO", 0) == 1
local bias = E("K_BIAS", 55)
local st = { {}, {} }
player = function(fr, m)
  local P = m.ioport.ports
  local function set(p, n, v) P[p].fields[n]:set_value(v) end
  local t = fr % 3000
  if fr > 500 then
    set(":P2", "Coin 1", (t >= 500 and t < 520 or t >= 560 and t < 580) and 1 or 0)
    local s = (t >= 700 and t < 712) and 1 or 0
    set(":P1", two and "2 Players Start" or "1 Player Start", s)
  end
  if fr < 800 then return end
  for i = 1, two and 2 or 1 do
    local s, port, pre = st[i], ":P" .. i, "P" .. i .. " "
    if not s.t or s.t <= 0 then
      s.t = math.random(6, 40)
      for _, d in ipairs { "Left", "Right", "Up", "Down" } do set(port, pre .. d, 0) end
      local r = math.random(100)
      if r <= bias then set(port, pre .. "Right", 1) elseif r <= bias + 15 then set(port, pre .. "Left", 1) end
      r = math.random(100)
      if r <= 20 then set(port, pre .. "Up", 1) elseif r <= 40 then set(port, pre .. "Down", 1) end
      s.a = math.random(6)
    end
    s.t = s.t - 1
    local on = fr % 10 < 4 and 1 or 0
    set(port, pre .. "Button 1", (s.a == 1 or s.a == 2 or s.a == 5) and on or 0)
    set(port, pre .. "Button 2", (s.a == 3 or s.a == 5 and fr % 40 < 10) and on or 0)
    set(":EXTRA", pre .. "Button 3", (s.a == 4 or s.a == 2 or s.a == 3) and on or 0)
  end
end
