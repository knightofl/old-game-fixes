-- Addresses of the original source in a ROM set built by tools/fix.py: X("b6:69B9") or X("A7A7") -> bank, address. "at" runs f when the main CPU fetches that instruction. An instruction that was replaced is not in the map: the next one is used.
local function load(cpu) local t = {}; local f = io.open("reloc/" .. (os.getenv("K_ROMS") or "roms") .. "/" .. cpu .. "/addr.map"); if not f then return nil end
  for l in f:lines() do local b, a, n = l:match("(%S+) (%x+) (%x+)"); t[b .. a] = tonumber(n, 16) end; f:close(); return t end
local M, S = load("main"), load("sound")
local function find(t, b, a) if not t then return a end; for i = 0, 8 do local r = t[b .. string.format("%04X", a + i)]; if r then return r end end; error(string.format("no address %s:%04X", b, a)) end
function X(s) local b, a = s:match("^b(%x):(%x+)$"); if b then return tonumber(b, 16), find(M, b, tonumber(a, 16)) end; return nil, find(M, "-", tonumber(s, 16)) end
function XS(a) return find(S, "-", a) end
function at(s, f) local b, a = X(s); taps[#taps + 1] = sp:install_read_tap(a, a, "at" .. #taps, function() if pc() == a and (b == nil or b == bank) then f() end end) end
function R(n) return st[n].value end
