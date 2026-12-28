local m=manager.machine
for t,p in pairs(m.ioport.ports) do for n,f in pairs(p.fields) do print(t,n,string.format("%02x",f.mask)) end end
for t,d in pairs(m.devices) do if d.spaces and d.spaces["program"] then print("CPU",t,d.name) for k,v in pairs(d.state) do io.write(k," ") end print() end end
