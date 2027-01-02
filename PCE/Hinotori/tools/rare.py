"""드문 루틴 목록(이름 주소)을 만든다: 플레이어, 무기, 충돌, 아이템 쪽 루틴 전부. 사용법: python3 -I rare.py 설정.py > 목록"""
import importlib.util, sys
sys.dont_write_bytecode = True
sp = importlib.util.spec_from_file_location('t', __file__.replace('rare.py', 'z80to6280.py'))
m = importlib.util.module_from_spec(sp); sp.loader.exec_module(m)
cfg = {}; exec(open(sys.argv[1], encoding='utf-8').read(), cfg)
t = m.Translator(cfg); t.explore()
for k, p in sorted(t.funcs | {(x[0], 0) for s, x2 in t.succ.items() if t.is_dispatch(t.items[s[0]]) for x in x2}):
    i = t.items[k]
    if i.bank < 4 and i.labels and p == 0 or i.bank < 4 and i.labels and (k, 0) not in t.funcs:
        print(i.labels[0], f'{i.addr:04X}')
