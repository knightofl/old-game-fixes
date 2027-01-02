import re,glob
R='/Users/knightofl/rea-work/contra/'; n=0; o=open(R+'runtime/pv/list.txt','w'); g=open(R+'runtime/pv/funcs.txt','w')
for f in sorted(glob.glob(R+'analysis/pseudocode/0[1-7]*.c')):
    for m in re.finditer(r"^(?:static )?(\w[\w \*]*?[ \*])(\w+)\(([^\n;()]*)\)[^\n;]*?/\* @((?:b[0-9AB]:)?)([0-9A-F]{4})",open(f).read(),re.M):
        ret,name,args,b,a=m[1].strip(),m[2],m[3],m[4][1:-1] or '-',m[5]; o.write(f"{b} {a}\n"); g.write("|".join([f.split('/')[-1][:-2],name,ret,args,b,a])+"\n"); n+=1
print(n)
