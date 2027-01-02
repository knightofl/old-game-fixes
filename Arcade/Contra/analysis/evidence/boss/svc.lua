-- service mode, both start buttons together every 200 frames; snapshot 100 frames later; coverage
dofile("../tools/mame/cov.lua"); local S={}; for _,f in pairs(m.ioport.ports[":SYSTEM"].fields) do S[f.mask]=f end
hooks[#hooks+1]=function() if fr<420 then return end; local q=fr%200; for _,b in ipairs({8,16}) do S[b]:set_value(q<6 and 1 or 0) end
 local s=rd(0x1800).."/"..rd(0x1801); if s~=ls then ls=s; print(fr,"screen/step",s) end
 if q==100 then m.video:snapshot() end end
