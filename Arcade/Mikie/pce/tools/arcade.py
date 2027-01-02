"""tools/gen.py의 아케이드 소스 정보(명령, 이름, 주석, 표)를 번역기(ir.py, translate.py)가 쓰는 모양으로 내준다.
주소 키는 (None, 주소)다. Mikie에는 ROM 뱅크가 없다."""
import importlib.util
import os
import re

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
_s = importlib.util.spec_from_file_location("mikie_gen", ROOT + "/tools/gen.py")
_m = importlib.util.module_from_spec(_s)
_s.loader.exec_module(_m)

NOVALUE = {"TFR", "EXG", "PSHS", "PULS", "PSHU", "PULU"}
DATA0 = 0xCF59                          # 코드는 이 앞에만, 자료는 이 뒤에만 있다(예외: $8695의 작은 표)
fmt = lambda k: f"{k[1]:04X}"
key = lambda s: (None, int(s, 16))
sk = lambda k: k[1]


class _Notes:
    pass


class Gen:
    def __init__(self, cpu="main"):
        self.m = m = _m.Main()
        k = lambda d: {(None, a): v for a, v in d.items()}
        self.ins, self.name = k(m.ins), k(m.name)
        self.notes = n = _Notes()
        n.ram, n.header, n.comment, n.files = m.notes.ram, k(m.notes.header), k(m.notes.comment), k(m.notes.files)
        n.files.setdefault((None, m.BASE), "program")
        self.ptr = {(None, a): (c, None) for a, c in m.ptr.items()}
        self.lines = {None: m.lines}
        self.fix = m.fix_names

    def ram_names(self):
        """이름 -> 주소: 소스에 나오는 RAM 변수와 하드웨어 레지스터 전부"""
        m = self.m
        return {n: a for a in sorted(set(m.ramrefs) | set(m.notes.ram) | set(m.HW)) for n in (m.ram_sym(a), m.ram_sym(a, True)) if not n.startswith("$")}

    def word(self, k): return self.m.word(k[1])
    def bytes(self, k, n): return self.m.rom[k[1] - 0x6000:k[1] - 0x6000 + n]
    def space(self, v, bank): return (None, v)
    def sym(self, k): return self.m.sym(k[1])
    def ram_sym(self, a, write=False): return self.m.ram_sym(a, write)

    def operand(self, k):
        v = self.m.operand_value(k[1])
        return (v[0], (None, v[1])) if v else None

    def asm(self, k):
        mn, op = self.m.asm(k[1])
        return mn, op


def tables():
    """analysis/main/map의 점프 표: {점프하는 명령: (표, [대상 또는 None])}"""
    out, code = {}, {}
    rom = open(ROOT + "/analysis/main/maincpu_6000.bin", "rb").read()
    for f in sorted(os.listdir(ROOT + "/analysis/main/map")):
        for l in open(f"{ROOT}/analysis/main/map/{f}"):
            m = re.match(r"table (\w+) (\d+) 2\s*#\s*([0-9a-f]{4})\b", l)
            if m:
                t, n = int(m[1], 16), int(m[2])
                out[int(m[3], 16)] = (t, [rom[t + 2 * i - 0x6000] << 8 | rom[t + 2 * i - 0x5FFF] for i in range(n)])
    return out
