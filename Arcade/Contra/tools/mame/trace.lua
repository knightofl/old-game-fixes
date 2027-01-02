-- one line for each change of mode, step, stage; K_SNAP=n: snapshot every n frames (-snapname "tag/%i")
dofile("../tools/mame/lib.lua"); local last = ""
hooks[1] = function() local s = string.format("mode %d step %d stage %d stage_step %d lives %02X %02X active %d", rd(0x1001), rd(0x1005), rd(0x10c6), rd(0x10c7), rd(0x1081), rd(0x108d), rd(0x1015))
  if s ~= last then last = s; print(fr, s, string.format("x %04X y %04X time %02X", rw(0x10b4), rw(0x10b0), rd(0x1019))) end
  if E("K_SNAP", 0) > 0 and fr % E("K_SNAP", 0) == 0 then m.video:snapshot() end end
