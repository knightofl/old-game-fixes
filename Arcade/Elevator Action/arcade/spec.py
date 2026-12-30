JP=[(0x70,8),(0xbbf,6),(0x11cf,11)]
WT=[(0x677f,8),(0x6a48,8)]
def entries(m,extra):
    e=list(extra)
    for a,n in JP: e+= [a+3*i for i in range(n)]
    for a,n in WT: e+= [m[a+2*i]|m[a+2*i+1]<<8 for i in range(n)]
    return e
