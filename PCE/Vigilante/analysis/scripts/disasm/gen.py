"""Generate a re-assemblable ca65 source tree for the whole ROM and verify it byte for byte.

Evidence used (in order of trust):
  1. CDL flags recorded by MesenCE while the game ran (analysis/phase4/dynamic/*.cdl)
  2. instruction starts from the Ghidra listing (analysis/phase2/listing.txt)
  3. recursive descent from 1 and 2
Everything else is emitted as data.

usage: python3 -I gen.py [--no-cdl]
"""
import bisect
import collections
import csv
import hashlib
import os
import pathlib
import re
import subprocess
import sys
import unicodedata

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
from huc6280 import ABS_MODES, OPCODES, ROOT, Ins, plain_addr  # noqa: E402
import data  # noqa: E402
import fixes  # noqa: E402
import korean  # noqa: E402

ROM = (ROOT / "Vigilante (Japan) (En).pce").read_bytes()
SIZE = len(ROM)
PH2 = ROOT / "analysis/phase2"
PH4 = ROOT / "analysis/phase4"
PH6 = ROOT / "analysis/phase6"
OUT = pathlib.Path(os.environ.get("DISASM_OUT", ROOT / "disasm"))
CA65, LD65 = [ROOT / "analysis/tools/root/usr/bin" / n for n in ("ca65", "ld65")]
CDL_CODE, CDL_DATA, CDL_JUMP, CDL_SUB = 1, 2, 4, 8

# ---------------------------------------------------------------- address mapping
GROUPS = {  # name: (file banks, CPU base)
    "bank00": ([0x00], 0xE000),
    "main": ([1, 2, 3, 4, 5], 0x4000),
    "bank06": ([6], 0xC000),
    "bank07": ([7], 0xC000),
    "snd": ([9, 10], 0x4000),
    "cfg4c": ([0x2C, 0x2D, 0x2E], 0x4000),
}


def phys_bank(mpr_value):
    """HuCard 384 KiB mapping (references/pce_huc6280.md)."""
    return (mpr_value & 0x1F) if mpr_value < 0x40 else 0x20 + (mpr_value & 0x0F)


def observed_slots():
    seen = collections.defaultdict(collections.Counter)
    for log in (PH4 / "dynamic").glob("*.log"):
        for line in log.read_text().splitlines():
            if line.startswith("mpr "):
                for item in line.split()[1:]:
                    slot, bank = item.split(":")
                    if int(bank, 16) < 0x80 and 2 <= int(slot) <= 6:
                        seen[phys_bank(int(bank, 16))][int(slot)] += 1
    return seen


def build_groups():
    slots = observed_slots()
    used = {b for banks, _ in GROUPS.values() for b in banks}
    groups = dict(GROUPS)
    for b in range(SIZE // 0x2000):
        if b not in used:
            slot = slots[b].most_common(1)[0][0] if slots[b] else 2
            groups[f"bank{b:02X}"] = ([b], slot * 0x2000)
    return dict(sorted(groups.items(), key=lambda kv: kv[1][0][0]))


GR = build_groups()
BANK_GROUP = {b: g for g, (banks, _) in GR.items() for b in banks}


def cpu_of(off):
    g = BANK_GROUP[off // 0x2000]
    banks, base = GR[g]
    return base + (off // 0x2000 - banks[0]) * 0x2000 + off % 0x2000


def off_of(group, addr):
    """File offset of CPU address as seen by code of `group`; bank 0 is always visible at $E000."""
    if addr >= 0xE000:
        return addr - 0xE000
    for g in (group, "main" if group == "bank00" else None):
        if g is None:
            continue
        banks, base = GR[g]
        if base <= addr < base + len(banks) * 0x2000:
            return banks[0] * 0x2000 + addr - base
    return None


def group_of(off):
    return BANK_GROUP[off // 0x2000]


# ---------------------------------------------------------------- evidence
# instruction offset -> (group, address): calls in the fixed bank made right after mapping another bank
OVERLAY_CALLS = {0x0659: ("cfg4c", 0x4049), 0x0674: ("cfg4c", 0x4278), 0x0694: ("snd", 0x5100)}


def target_off(off, i):
    if off in OVERLAY_CALLS:
        g, a = OVERLAY_CALLS[off]
        return off_of(g, a)
    return off_of(group_of(off), i.target)


def is_monitor(off):
    """The stale development monitor at the end of bank 0: its outward references no longer mean anything."""
    return 0x1AF8 <= off < 0x2000


def is_ram_pc(pc_off):
    """bot.lua folds MPR values >= $40 into bank $20+; RAM ($F8) therefore appears as offset $50000 (no ROM code there)."""
    return 0x50000 <= pc_off < 0x52000


def load_cdl():
    cdl = bytearray(SIZE)
    files = [] if "--no-cdl" in sys.argv else sorted((PH4 / "dynamic").glob("*.cdl")) + sorted((PH6 / "dynamic").rglob("*.cdl")) + sorted((PH6.parent / "phase7/dynamic").glob("*.cdl"))
    for f in files:
        d = f.read_bytes()
        for i in range(SIZE):
            cdl[i] |= d[i]
    return cdl, files


def ghidra_starts():
    pat = re.compile(r"^\S+\s+0x([0-9A-F]{5})\s+[0-9A-F]{2} ")
    return sorted({int(m[1], 16) for m in map(pat.match, (PH2 / "listing.txt").read_text().splitlines()) if m})


def tables():
    """(file offset, entry count, group that the entries point into, label)"""
    res = []

    def add(group, addr, count, name):
        res.append((off_of(group, addr), count, group, name))

    add("main", 0x6C80, 256, "object_handler_table")
    for r in csv.DictReader((PH2 / "state_tables.tsv").open(), delimiter="\t"):
        a = int(r["table"].lstrip("$"), 16)
        add("main", a, int(r["inferred_entries"]), f"state_table_{a:04X}")
    for r in csv.DictReader((PH2 / "dispatch_tables.tsv").open(), delimiter="\t"):
        t = r["table"]
        g, a = ("cfg4c", int(t.split("::")[1], 16)) if "::" in t else ("main", int(t, 16))
        add(g, a, int(r["entries"]), f"dispatch_table_{a:04X}")
    add("bank00", 0xEFF3, 8, "script_op_table")
    add("bank00", 0xFFF6, 5, "vector_table")          # IRQ2/BRK, IRQ1, timer, NMI, reset
    add("cfg4c", 0x4368, 16, "sound_op_table")
    add("cfg4c", 0x45BF, 8, "sound_ext_table")        # commands $F0-$F7 (snd_sub_4419_07)
    return res


# ---------------------------------------------------------------- pointer constants handed to engine routines
ANIM_STORES = {(0x27BD, 0x27BE): (6,), (0x2DFD, 0x2E3C): (7, 8, 9)}
# routine -> animation bank it maps into $C000 while reading the record at ($26)
ANIM_CONSUMERS = {0x582F: 6, 0x5847: 6, 0x5865: 6, 0x6299: 6, 0x63A9: 7, 0x7D6F: 7, 0x88A1: 7,
                  0x63D1: 8, 0x63F5: 8, 0x6433: 9, 0x639F: 7, 0x6399: 7, 0x63C7: 8, 0x6413: 9, 0x6467: 8}
ANIM_SETTERS = {0x67A7, 0x67AF, 0x67C3, 0x67CB, 0x67DD, 0x67E5}  # store it in the object ($2DFD/$2E3C)
TABLE_CONSUMERS = {0x6A50, 0x6A27, 0x6551, 0x69B3, 0x6A57, 0x6A3E, 0x6C48, 0x6B8C, 0x68D0}   # ($26) is a table in banks 1-5
TABLE_CALLS = {0x6386: 0x26, 0x43C5: 0x26, 0xF075: 0x26, 0xC6F9: 0x24, 0xECFB: 0x24, 0x7F66: 0x24}


def walk_to_calls(code, o, z):
    """CPU addresses of the known consumers reached from offset o while z/z+1 still hold the value. Other calls are
    stepped over: an engine routine that needs $26/$27 for itself saves them."""
    known = set(ANIM_CONSUMERS) | ANIM_SETTERS | TABLE_CONSUMERS | set(TABLE_CALLS)
    res, seen, work = set(), set(), [(o, 0)]
    arithmetic = set()                                      # stores that only advance or restore (PLA) the pointer
    for a_off in code.ins:
        if code.ins[a_off].mn in ("adc", "sbc", "pla"):
            arithmetic.add(a_off + code.ins[a_off].len)
    while work:
        o, depth = work.pop()
        if o in seen or depth > 60 or o not in code.ins:
            continue
        seen.add(o)
        i = code.ins[o]
        if i.mn in ("sta", "stz", "stx", "sty") and i.mode == "zpg" and i.addr in (z, z + 1) and o not in arithmetic:
            continue
        if i.mn in ("jsr", "jmp") and i.target in known and i.mode != "ind":
            res.add(i.target)
            continue
        if i.mode in ("idy", "zpi") and i.addr == z:      # read through (z): the value is certainly an address
            res.add("deref")
            continue
        if i.mode == "ind" or i.mn in ("rts", "rti"):
            continue
        if i.mn == "jsr":
            work.append((o + i.len, depth + 1))
        else:
            work.extend((t, depth + 1) for t, _ in code.successors(o))
    return res


def constant_pointers(code):
    """[(offset of LDA #lo, offset of LDA #hi, zero page address, value)] for LDA/STA z/LDA/STA z+1."""
    res = []
    for off, a in sorted(code.ins.items()):
        if a.mn != "lda" or a.mode != "imm":
            continue
        seq, o = [off], off
        while len(seq) < 4 and o + code.ins[o].len in code.ins:
            o += code.ins[o].len
            seq.append(o)
        if len(seq) < 4:
            continue
        b, c, e = (code.ins[x] for x in seq[1:])
        if b.mn == "sta" and c.mn == "lda" and c.mode == "imm" and e.mn == "sta" and e.addr == b.addr + 1:
            res.append((off, seq[2], b.addr, c.raw[1] << 8 | a.raw[1], seq[3] + e.len))
    return res


def state_families(code, tabs):
    """For every state table: (offsets of the code its states reach without calling, animation banks used there)."""
    res = []
    for toff, n, g, name in tabs:
        if not name.startswith("state_table"):
            continue
        work = [off_of(g, ROM[toff + 2 * k] | ROM[toff + 2 * k + 1] << 8) for k in range(n)]
        seen, banks = set(), set()
        while work:
            o = work.pop()
            if o in seen or o not in code.ins:
                continue
            seen.add(o)
            i = code.ins[o]
            if i.mn in ("jsr", "jmp") and i.target in ANIM_CONSUMERS:
                banks.add(ANIM_CONSUMERS[i.target])
            work.extend(t for t, _ in code.successors(o) if i.mn not in ("jsr", "bsr") or t == o + i.len)
        res.append((seen, banks))
    return res


def anim_hints(code, tabs, sites):
    """(forced record starts per bank, {table CPU address: bank}) for data.annotate."""
    families = state_families(code, tabs)

    def bank(off):
        used = set().union(*[b for seen, b in families if off in seen] or [set()])
        return next(iter(used)) if len(used) == 1 else None

    bank_of = {}
    for a, offs in sites.items():
        found = {bank(o) for o in offs} - {None}
        if len(found) == 1:
            bank_of[a] = found.pop()
    forced = collections.defaultdict(set)
    for lo, _, z, v, after in constant_pointers(code):
        if group_of(lo) != "main" or not 0xC000 <= v < 0xE000 or z not in (0x26, 0x5B):
            continue
        calls = walk_to_calls(code, after, z)
        banks = {ANIM_CONSUMERS[c] for c in calls if c in ANIM_CONSUMERS}
        if not banks and calls & ANIM_SETTERS:
            banks = {bank(lo)} - {None}
        for n in banks:
            forced[n].add(v)

    def collect(a, n, depth):
        for k in range(48):                        # record starts listed in a table of known bank
            o = 0x2000 + a - 0x4000 + 2 * k
            v = ROM[o] | ROM[o + 1] << 8
            if 0xC000 <= v < 0xE000:
                forced[n].add(v)
            elif depth and 0x4000 <= v < 0xC000:
                collect(v, n, depth - 1)
            else:
                break

    for a, n in bank_of.items():
        if 0x4000 <= a < 0xC000:
            collect(a, n, 2)
    return forced, bank_of


def engine_pointers(code, anim, tabs):
    """Classify constants by what reads them.
    -> {LDA offset pair: ("anim", label offset, label) | ("table", target offset)}, [unresolved]"""
    res, unresolved, anim_sites = {}, [], []
    for lo, hi, z, v, after in constant_pointers(code):
        if v < 0x4000 or group_of(lo) not in ("main", "bank00") or (group_of(lo) == "bank00" and v < 0xE000):
            continue
        stores = ANIM_STORES.get((z, z + 1))
        calls = walk_to_calls(code, after, z) if z <= 0xFF else set()
        banks = {ANIM_CONSUMERS[c] for c in calls if c in ANIM_CONSUMERS}
        if stores or (z in (0x26, 0x5B) and v >= 0xC000 and (banks or calls & ANIM_SETTERS)):
            anim_sites.append((lo, hi, v, banks or set(stores or (7, 8, 9)), bool(banks)))
        elif "deref" in calls or any(TABLE_CALLS.get(c) == z for c in calls) or (z in (0x26, 0x5B) and calls & TABLE_CONSUMERS):
            t = v - 0xE000 if v >= 0xE000 else (0x2000 + v - 0x4000 if v < 0xE000 else None)
            res[(lo, hi)] = ("table", t)
    known = [(lo, next(iter(b))) for lo, _, _, b, sure in anim_sites if sure and len(b) == 1]
    families = state_families(code, tabs)
    for lo, hi, v, banks, sure in anim_sites:
        found = sorted(n for n in banks if v in anim[n])
        if len(found) > 1 and not sure:         # only stored: which bank do the other states of this enemy use?
            used = set().union(*[b for seen, b in families if lo in seen] or [set()])
            found = [n for n in found if n in used] or found
            if len(found) > 1:
                print(f"setter at 0x{lo:05X} ${v:04X}: banks {found}, family banks {sorted(used)}")
        if len(found) > 1:                      # ambiguous: take the bank of the closest call site that is certain
            near = [n for _, n in sorted((abs(o - lo), n) for o, n in known) if n in found]
            found = near[:1] or found[:1]
        if found:
            res[(lo, hi)] = ("anim", found[0] * 0x2000 + v - 0xC000, anim[found[0]][v])
        else:
            unresolved.append((lo, v, sorted(banks)))
    return res, unresolved


def script_seeds(code, xref, names_):
    """ROM offsets of script_interpret streams: immediate pointers next to a print job, plus traced reads."""
    jobs = {o for o, n in names_.items() if n in ("job_efcb", "job_efb8")}
    order = sorted(code.ins)
    res = set()
    for k, off in enumerate(order):
        i = code.ins[off]
        if not (i.mode == "imm" and i.mn == "lda"):
            continue
        win = [code.ins[o] for o in order[k : k + 10]]
        if len(win) < 4 or win[1].mn != "sta" or win[1].addr != 0x22 or win[2].mode != "imm" or win[3].addr != 0x23:
            continue
        v = win[2].raw[1] << 8 | i.raw[1]
        uses = any(w.target is not None and off_of(group_of(off), w.target) in jobs for w in win[4:]) or any(
            a.mode == "imm" and c.mode == "imm" and off_of("bank00", c.raw[1] << 8 | a.raw[1]) in jobs
            for a in win[4:] for c in win[4:])
        t = off_of("main", v)
        if uses and t is not None:
            res.add(t)
    return res


def all_script_seeds(code, xref, sym):
    """(script stream seeds, observed demo input offsets)"""
    reader = reader_names(code, sym)
    seeds = script_seeds(code, xref, sym)
    demo = []
    for o, (pc_off, *_) in xref.items():
        if o == pc_off:
            continue
        who = reader(pc_off)
        if who in ("job_efcb", "job_efb8", "obj_type_63"):
            seeds.add(o)                        # sorted order: the first byte of a stream is tried first
        elif who == "sub_00_E1C7" and 0x2000 <= o < 0xC000:
            demo.append(o)
    return seeds, demo


# routines that take a table address in $26/$27
CONSUMERS = {0x6A50: "rank", 0x6A27: "rnd4", 0x6551: "rnd10", 0x69B3: "range",
             0x6A57: "ptr", 0x6A3E: "ptr", 0x6C48: "ptr", 0x6C6D: "ptr"}


def table_roots(code, sites=None):
    """{table CPU address: kind} from call sites that pass a constant address to one of CONSUMERS.
    If `sites` is given it collects {table CPU address: {call offsets}}."""
    order = sorted(code.ins)
    consumer = lambda i: CONSUMERS.get(i.target) if i.mn in ("jsr", "jmp") and i.target is not None else None
    res = {}

    def kind_at(k, name):
        """kind of the table consumed by call number k; follows the chain for pointer tables."""
        if name != "ptr":
            return name
        for o in order[k + 1 : k + 5]:
            n = consumer(code.ins[o])
            if n:
                return ("ptr", kind_at(order.index(o), n))
        return ("ptr", None)

    for k, off in enumerate(order):
        call = code.ins[off]
        name = consumer(call)
        if not name or group_of(off) != "main":
            continue
        a, mem, stack = None, {}, []
        for o in order[max(k - 16, 0) : k]:
            i = code.ins[o]
            if i.mn == "lda":
                a = i.raw[1] if i.mode == "imm" else None
            elif i.mn == "sta" and i.mode == "zpg":
                mem[i.addr] = a
            elif i.mn == "pha":
                stack.append(a)
            elif i.mn == "pla":
                a = stack.pop() if stack else None
            elif i.mn in ("jsr", "rts", "jmp", "bra"):
                a, mem, stack = None, {}, []
            elif i.mn not in ("clc", "sec", "nop", "phx", "phy"):
                a = None
        addr = lambda z: None if mem.get(z) is None or mem.get(z + 1) is None else mem[z] | mem[z + 1] << 8
        if call.target == 0x6C48:                      # two levels: [rank] -> [$5A] -> animation records
            for z in (0x26, 0x5B):
                if addr(z):
                    res[addr(z)] = ("ptr", ("ptr", None))
                    if sites is not None:
                        sites.setdefault(addr(z), set()).add(off)
        elif addr(0x26):
            res[addr(0x26)] = kind_at(k, name)
            if sites is not None:
                sites.setdefault(addr(0x26), set()).add(off)
    return res


def reader_names(code, sym):
    """function: pc offset of a data read -> name of the routine that contains it."""
    subs = {o for o in sym if o in code.ins}
    for o, i in code.ins.items():
        if i.mn in ("jsr", "bsr"):
            t = off_of(group_of(o), i.target)
            if t in code.ins:
                subs.add(t)
    subs = sorted(subs)

    def name(pc_off):
        if is_ram_pc(pc_off):
            return f"ram_routine_${0x2000 + (pc_off & 0x1FFF):04X}"
        k = bisect.bisect_right(subs, pc_off - 1) - 1
        o = subs[max(k, 0)]
        return sym.get(o, f"sub_{o // 0x2000:02X}_{cpu_of(o):04X}")

    return name


def names():
    """offset -> symbolic name, from analysis/phase4/names.tsv (group, addr, name)."""
    res, used = {}, set()
    f = PH4 / "names.tsv"
    if f.exists():
        for line in f.read_text().splitlines():
            if line and not line.startswith("#"):
                g, a, n = line.split("\t")[:3]
                off = off_of(g, int(a, 16))
                if n in used:
                    n = f"{n}_{int(a, 16):04X}"
                used.add(n)
                res[off] = n
    return res


def ram_names():
    """(absolute operand names, zero page operand names)"""
    res, zp = {}, {}
    f = PH4 / "ram.tsv"
    if f.exists():
        for line in f.read_text().splitlines():
            if line and not line.startswith("#"):
                a, n, *c = line.split("\t")
                d = zp if a.startswith("z:") else res
                d[int(a.removeprefix("z:"), 16)] = (n, c[0] if c else "")
    return res, zp


def load_xref():
    """ROM offset -> (reader pc offset, VRAM write address, VDC register, stage), from bot.lua BOT_XREF runs."""
    res = {}
    for f in sorted((PH4 / "dynamic").glob("*.xref")):
        for line in f.read_text().splitlines():
            p = line.split()
            if len(p) == 5:
                res.setdefault(int(p[0], 16), (int(p[1], 16), int(p[2], 16), int(p[3]), int(p[4])))
    return res


def data_refs(code, xref):
    """instruction offset -> ROM offset of its absolute memory operand, when the bank is known."""
    by_reader = collections.defaultdict(list)
    for off, (pc_off, *_) in xref.items():
        by_reader[pc_off].append(off)
    refs = {}
    for off, i in code.ins.items():
        if i.addr is None or i.mode not in ABS_MODES + ("iax", "ind") or i.addr < 0x4000:
            continue
        if 0x4C7B <= i.addr <= 0x4C82:                      # bit mask table in bank 1
            refs[off] = 0x2000 + i.addr - 0x4000
            continue
        if i.addr >= 0xE000:
            refs[off] = i.addr - 0xE000
            continue
        g = group_of(off)
        if g == "main" and i.addr < 0xC000:                 # banks 1-4 stay mapped while game code runs
            refs[off] = 0x2000 + i.addr - 0x4000
            continue
        if i.addr >> 13 == i.pc >> 13:                      # own 8 KiB page is necessarily mapped
            refs[off] = off - (off % 0x2000) + i.addr % 0x2000
            continue
        cand = collections.Counter()                       # otherwise ask the run time trace
        for d in by_reader.get(off + i.len, ()):
            delta = (d % 0x2000) - (i.addr % 0x2000)
            if 0 <= delta < 0x100:
                cand[d // 0x2000] += 1
        if len(cand) == 1:
            b = next(iter(cand))
            refs[off] = b * 0x2000 + i.addr % 0x2000
    return refs


def pointer_loads(code, addr_label):
    """LDA #lo / STA z / LDA #hi / STA z+1 that builds the address of a known label.
    Returns {instruction offset of each LDA: operand text}."""
    res = {}
    order = sorted(code.ins)
    for k, off in enumerate(order):
        win = []
        o = off
        while len(win) < 6 and o in code.ins:
            win.append(o)
            o += code.ins[o].len
        imm, stores, cur = {}, {}, None
        for o in win:
            i = code.ins[o]
            if i.mode == "imm" and i.mn in ("lda", "ldx", "ldy"):
                cur = (i.mn[2], i.raw[1], o)
                imm[i.mn[2]] = cur
            elif i.mn in ("sta", "stx", "sty") and i.mode == "zpg" and i.mn[2] in imm:
                stores[i.addr] = imm[i.mn[2]]
            elif i.mn in ("jsr", "jmp", "bra", "rts", "bsr"):
                break
            else:
                imm = {}
        for z, (_, lo, o_lo) in stores.items():
            if z + 1 in stores and z in (0x22, 0x24, 0x26, 0x28, 0x2A, 0x5B):
                _, hi, o_hi = stores[z + 1]
                name = addr_label(group_of(off), hi << 8 | lo)
                if name:
                    name = f"({name})" if "+" in name else name
                    res[o_lo] = f"#<{name}"
                    res[o_hi] = f"#>{name}"
    return res


# ---------------------------------------------------------------- code discovery
def decode(off):
    if ROM[off] not in OPCODES:
        return None
    n = OPCODES[ROM[off]][2]
    if off + n > SIZE or group_of(off + n - 1) != group_of(off):
        return None
    return Ins(ROM[off : off + n], cpu_of(off))


class Code:
    def __init__(self, cdl):
        self.cdl = cdl
        self.ins = {}                 # start offset -> Ins
        self.owner = [None] * SIZE    # byte -> start offset
        self.source = {}              # start offset -> cdl | ghidra | static
        self.conflicts = []

    def add(self, off, source):
        if off in self.ins:
            return False
        i = decode(off)
        if i is None:
            self.conflicts.append((off, source, "undecodable"))
            return False
        span = range(off, off + i.len)
        clash = [o for o in span if self.owner[o] is not None]
        if clash:
            self.conflicts.append((off, source, f"overlaps instruction at 0x{self.owner[clash[0]]:05X}"))
            return False
        # the data flag alone is not proof (interrupt entry reads the next opcode), so only guesses are vetoed
        if source == "table" and any(self.cdl[o] & CDL_DATA and not self.cdl[o] & CDL_CODE for o in span):
            self.conflicts.append((off, source, "bytes were read as data and never executed"))
            return False
        self.ins[off] = i
        self.source[off] = source
        for o in span:
            self.owner[o] = off
        return True

    def successors(self, off):
        i = self.ins[off]
        g = group_of(off)
        out = []
        if not i.ends_flow:
            out.append((off + i.len, True))
        if i.target is not None and i.mode != "ind":
            t = off_of(g, i.target)
            # from the fixed bank the window contents are unknown: only follow already known code
            if t is not None and not (g == "bank00" and i.target < 0xE000 and t not in self.ins):
                out.append((t, False))
        return out

    def descend(self, work):
        while work:
            off = work.pop()
            if off not in self.ins:
                continue
            for t, fall in self.successors(off):
                if t < SIZE and t not in self.ins and not (fall and group_of(t) != group_of(off)):
                    if self.add(t, "static"):
                        work.append(t)


def discover(cdl, tabs):
    code = Code(cdl)
    # 1. executed code: every run of CDL code bytes starts at an opcode; decode linearly, restart at flagged targets
    off = 0
    while off < SIZE:
        if not cdl[off] & CDL_CODE:
            off += 1
            continue
        i = decode(off)
        if i is None:
            code.conflicts.append((off, "cdl", "undecodable"))
            off += 1
            continue
        code.add(off, "cdl")
        off += i.len
    for off in range(SIZE):
        if cdl[off] & (CDL_JUMP | CDL_SUB) and cdl[off] & CDL_CODE and off not in code.ins:
            code.conflicts.append((off, "cdl-target", "flagged target is not on an instruction boundary"))
    # 2. Ghidra instructions
    for off in ghidra_starts():
        if off < SIZE:
            code.add(off, "ghidra")
    # 3. static descent, including table targets
    seeds = list(code.ins)
    for toff, n, g, _ in tabs:
        for k in range(n):
            v = ROM[toff + 2 * k] | ROM[toff + 2 * k + 1] << 8
            t = off_of(g, v)
            if t is not None and group_of(t) == ("bank00" if v >= 0xE000 else g):
                if t in code.ins or code.add(t, "table"):
                    seeds.append(t)
    code.descend(seeds)
    # 4. unreached code listed by hand
    for line in (PH4 / "orphans.tsv").read_text().splitlines():
        if line and not line.startswith("#"):
            g, a, b, _ = line.split("\t")
            off, end = off_of(g, int(a, 16)), off_of(g, int(a, 16)) + int(b, 16) - int(a, 16)
            while off < end:
                if off in code.ins or code.add(off, "orphan"):
                    off += code.ins[off].len
                else:
                    off += 1
    return code


# ---------------------------------------------------------------- final names and descriptions
def routines():
    """offset -> (final name, description), from analysis/phase6/routines.tsv (group, addr, name, description).
    The rest of the generator and the other scripts keep using the working names; final names only replace them in the output."""
    res = {}
    f = PH6 / "routines.tsv"
    if f.exists():
        for line in f.read_text().splitlines():
            if line and not line.startswith("#"):
                g, a, n, c = (line.split("\t") + ["", ""])[:4]
                res[off_of(g, int(a, 16))] = (n, c)
    return res


def wrap(text, width=112):
    """Comment lines no wider than `width` terminal columns (Hangul counts as two)."""
    out = []
    for part in text.split(" | "):
        cur, n = "", 0
        for word in part.split():
            k = sum(2 if unicodedata.east_asian_width(c) in "WF" else 1 for c in word)
            if cur and n + 1 + k > width:
                out.append(cur)
                cur, n = "", 0
            cur, n = (f"{cur} {word}", n + 1 + k) if cur else (word, k)
        if cur:
            out.append(cur)
    return out


# ---------------------------------------------------------------- emission
def main():
    cdl, cdl_files = load_cdl()
    tabs = tables()
    code = discover(cdl, tabs)
    sym = names()
    ram, zp = ram_names()
    xref = load_xref()
    refs = data_refs(code, xref)

    # table bytes must not be code
    table_at, table_bytes = {}, set()
    for toff, n, g, name in tabs:
        span = range(toff, toff + 2 * n)
        if any(code.owner[o] is not None for o in span):
            code.conflicts.append((toff, "table", f"{name} overlaps code; emitted as code"))
            continue
        table_at[toff] = (n, g, name)
        table_bytes.update(span)

    reader = reader_names(code, sym)
    blocked = {o for o in range(SIZE) if code.owner[o] is not None} | table_bytes
    seeds, demo = all_script_seeds(code, xref, sym)
    sites = {}
    roots = table_roots(code, sites)
    ann = data.annotate(ROM, blocked, seeds, cpu_of, demo, roots, *anim_hints(code, tabs, sites))
    atom_owner = {o: start for start, (n, _) in ann.atoms.items() for o in range(start, start + n)}

    def read_by(off):
        r = xref.get(off)
        return reader(r[0]) if r and r[0] != off else None

    # labels
    want = collections.defaultdict(set)  # offset -> {kind}
    for off, i in code.ins.items():
        if i.target is not None:
            t = target_off(off, i)
            if is_monitor(off) and not (t is not None and is_monitor(t)):
                continue
            if t is not None:
                want[t].add("sub" if i.mn in ("jsr", "bsr") else "loc")
    for toff, (n, g, _) in table_at.items():
        want[toff].add("tbl")
        for k in range(n):
            v = ROM[toff + 2 * k] | ROM[toff + 2 * k + 1] << 8
            t = off_of(g, v)
            if t is not None and t in code.ins:
                want[t].add("sub")
    for off in range(SIZE):
        if cdl[off] & CDL_SUB and off in code.ins:
            want[off].add("sub")
    for off in sym:
        want[off].add("named")
    for off, t in refs.items():
        if t < SIZE:
            want[t].add("data")
    for off in ann.names:
        want[off].add("fmt")
    pointers, unresolved = engine_pointers(code, ann.anim, tabs)
    for kind, t, *_ in pointers.values():
        if kind == "table":
            want[t].add("data")

    label = {}
    for off, kinds in want.items():
        if off in table_at:
            label[off] = table_at[off][2]
        elif off in sym:
            label[off] = sym[off]
        elif off in ann.names:
            label[off] = ann.names[off]
        else:
            prefix = "sub" if "sub" in kinds else ("L" if off in code.ins else "dat")
            label[off] = f"{prefix}_{off // 0x2000:02X}_{cpu_of(off):04X}"
    # labels that fall inside an instruction or a table are expressed relative to its start
    inside = {}
    for off in list(label):
        o = code.owner[off]
        if o is not None and o != off:
            label.setdefault(o, f"L_{o // 0x2000:02X}_{cpu_of(o):04X}")
            inside[off] = f"{label[o]}+{off - o}"
    for off in list(label):
        o = atom_owner.get(off)
        if o is not None and o != off:
            label.setdefault(o, f"dat_{o // 0x2000:02X}_{cpu_of(o):04X}")
            inside[off] = f"{label[o]}+{off - o}"
    for toff, (n, g, name) in table_at.items():
        for off in range(toff + 1, toff + 2 * n):
            if off in label:
                inside[off] = f"{name}+{off - toff}"

    def ref(off):
        return inside.get(off, label.get(off))

    final = routines()
    missing = [o for o in final if o not in label or o in inside]
    if missing:
        print("routines.tsv entries without a label:", " ".join(f"{group_of(o)}:{cpu_of(o):04X}" for o in missing))
    rename = {label[o]: n for o, (n, _) in final.items() if o in label and n}
    every = [rename.get(n, n) for o, n in label.items() if o not in inside]
    twice = [n for n, k in collections.Counter(every + [v[0] for v in list(ram.values()) + list(zp.values())]).items() if k > 1]
    assert not twice, f"duplicate names: {twice}"
    word = re.compile(r"[A-Za-z_]\w*")
    finalize = lambda text: word.sub(lambda m: rename.get(m[0], m[0]), text)

    def align(t):
        """Names have changed length: put the address comment of an instruction back in its column."""
        m = re.match(r"(    \S.*?) *(; (?:[0-9A-F]{4} (?:[0-9A-F]{2} ?)+(?:\[\w+\])?|\[ *\w+\] \S+))$", t)
        return f"{m[1]:<48}{m[2]}" if m else t

    # immediate pointer loads that name a known code or table label
    def addr_label(g, v):
        t = off_of(g, v)
        # the fixed bank cannot know what the window holds, except that formatted data tells where it lives
        if t is None or (g == "bank00" and v < 0xE000 and ann.kind.get(t) not in ("script", "level", "param")):
            return None
        if t in table_at or (t in code.ins and t in label and t not in inside) or (ann.kind.get(t) in ("param", "script", "level") and t in label and t not in inside):
            return label[t]
        return None

    imm_text = pointer_loads(code, addr_label)
    for (lo, hi), (kind, t, *name) in pointers.items():
        n = name[0] if kind == "anim" else ref(t)
        if kind == "anim":                                     # the engine reads banks 6-9 through $C000
            delta = 0xC000 + t % 0x2000 - cpu_of(t)
            n = f"({n}+${delta:04X})" if delta else n
        if "+" in n and not n.startswith("("):           # ca65: #>label+1 means (>label)+1
            n = f"({n})"
        imm_text[lo], imm_text[hi] = f"#<{n}", f"#>{n}"
    for lo, v, banks in unresolved:
        print(f"unresolved animation pointer ${v:04X} at 0x{lo:05X}, banks {banks}")
    for line in (PH4 / "exprs.tsv").read_text().splitlines():
        if line and not line.startswith("#"):
            g, a, text = line.split("\t")
            imm_text[off_of(g, int(a, 16))] = text

    def emit_ins(off, i):
        g = group_of(off)

        def s_addr(v, is_abs):
            d = ram if is_abs else zp
            if v in d:
                n = d[v][0]
                return f"a:{n}" if is_abs and v < 0x100 else n
            if is_abs and 0x2000 <= v < 0x2100 and v - 0x2000 in zp:       # zero page variable through its RAM address
                return f"$2000+{zp[v - 0x2000][0]}"
            if is_abs and v >= 0x4000:
                t = refs.get(off) if v == i.addr else (v - 0xE000 if i.mode == "blk" and v >= 0xE000 else None)
                if t is not None and t < SIZE and ref(t):
                    return ref(t)
            return plain_addr(v, is_abs)

        if off in imm_text:
            return f"{i.mn} {imm_text[off]}"

        def s_target(v):
            t = target_off(off, i)
            if is_monitor(off) and not (t is not None and is_monitor(t)):
                return f"${v:04X}"
            if t is not None and not (g == "bank00" and v < 0xE000 and t not in code.ins and off not in OVERLAY_CALLS):
                r = ref(t)
                if r:
                    return r
            return f"${v:04X}"

        return i.text(s_addr, s_target)

    stats = {}
    files = []
    notes, untranslated = 0, {}
    sounds = korean.load_sounds()
    desc = {rename.get(label[o], label[o]): d[1] for o, d in final.items() if o in label and d[1]}
    ram_text = {n: c for d in (ram, zp) for n, c in d.values()}
    objects = {}
    for o, (n, g, name) in table_at.items():
        if name == "object_handler_table" or label.get(o) == "object_handler_table":
            objects = {k: label.get(off_of(g, ROM[o + 2 * k] | ROM[o + 2 * k + 1] << 8)) for k in range(n)}
            objects = {k: rename.get(v, v) for k, v in objects.items() if v}
    (OUT / "src").mkdir(parents=True, exist_ok=True)
    for gname, (banks, base) in GR.items():
        start, end = banks[0] * 0x2000, (banks[-1] + 1) * 0x2000
        seg = gname.upper()
        lines = [f"; {gname}: file 0x{start:05X}-0x{end - 1:05X}, assembled at ${base:04X}",
                 f'.segment "{seg}"', f".org ${base:04X}", ""]
        off = start
        st = collections.Counter()
        while off < end:
            if off % 0x2000 == 0:
                lines.append(f"; ==== file bank ${off // 0x2000:02X} (0x{off:05X}) ====")
            if off in ann.notes:
                lines.append("")
                lines += [f"; {n}" for n in ann.notes[off]]
            if off in label and off not in inside:
                if label[off].startswith(("sub_", "tbl")) or off in sym or off in table_at:
                    lines.append("")
                if off in final:
                    lines += [f"; {t}" for t in wrap(final[off][1])]
                lines.append(f"{label[off]}:")
            if off in ann.atoms:
                n, render = ann.atoms[off]
                lines += render(ref)
                st["fmt_" + ann.kind[off]] += n
                off += n
            elif off in code.ins:
                i = code.ins[off]
                text = emit_ins(off, i)
                src = code.source[off]
                note = f"{cpu_of(off):04X} {i.raw.hex(' ').upper()}" + ("" if src == "cdl" else f" [{src}]")
                lines.append(f"    {text:<36}; {note}")
                st["code_exec" if cdl[off] & CDL_CODE else "code_static"] += i.len
                if i.ends_flow:
                    lines.append("")
                off += i.len
            elif off in table_at:
                n, g, name = table_at[off]
                for k in range(n):
                    o = off + 2 * k
                    v = ROM[o] | ROM[o + 1] << 8
                    t = off_of(g, v)
                    r = ref(t) if t is not None else None
                    lines.append(f"    .word {r or f'${v:04X}':<30}; [{k:3}] ${v:04X}")
                st["table"] += 2 * n
                off += 2 * n
            else:
                # data run up to the next code, table, atom, label or change of reader
                kind = "read" if cdl[off] & CDL_DATA else "unseen"
                who = read_by(off)
                stop = off + 1
                while (stop < end and stop % 0x2000 and stop not in code.ins and stop not in table_at
                       and stop not in label and stop not in ann.atoms
                       and ((("read" if cdl[stop] & CDL_DATA else "unseen") == kind)
                            and (read_by(stop) in (who, None)))):
                    stop += 1
                chunk = ROM[off:stop]
                fill = sum(len(m[0]) for m in re.finditer(rb"(?s)(.)\1{31,}", chunk))
                st["fill"] += fill
                st["data_" + kind] += len(chunk) - fill
                tag = (f"read by {who}" if who else "read as data") if kind == "read" else "not reached"
                lines.append(f"    ; -- {tag}: ${cpu_of(off):04X}, {len(chunk)} bytes")
                j = 0
                while j < len(chunk):
                    run = 1
                    while j + run < len(chunk) and chunk[j + run] == chunk[j]:
                        run += 1
                    if run >= 32:
                        lines.append(f"    .res {run}, ${chunk[j]:02X}")
                        j += run
                        continue
                    row = chunk[j : j + 16]
                    for k in range(1, len(row)):          # do not swallow a long fill into a row
                        if chunk[j + k : j + k + 32] == bytes([row[k]]) * 32:
                            row = row[:k]
                            break
                    lines.append("    .byte " + ",".join(f"${b:02X}" for b in row))
                    j += len(row)
                off = stop
        lines = [t if t.startswith("    .byte \"") else align(finalize(t)) for t in lines]
        lines = fixes.apply(gname, lines)
        lines, left = korean.translate(lines)
        untranslated.update(left)
        if gname in ("bank00", "main", "snd", "cfg4c"):
            lines, n = korean.annotate_code(lines, desc, ram_text, objects, sounds)
            notes += n
        (OUT / "src" / f"{gname}.s").write_text("\n".join(lines) + "\n")
        files.append(gname)
        stats[gname] = st

    # symbol files and build
    inc = ["; RAM과 하드웨어 이름. $00xx는 제로 페이지(CPU 주소 $20xx)이다. 원본 표: analysis/phase4/ram.tsv"]
    for a, (n, c) in sorted(ram.items()) + sorted(zp.items()):
        inc.append(f"{n:<24}= ${a:04X}" + (f"   ; {c}" if c else ""))
    inc += ["", "; 객체별 필드 용도. 필드는 객체 63개 분량의 배열이고, 같은 칸을 객체마다 다른 뜻으로 쓴다."]
    for r in csv.reader((PH4.parent / "phase6/object_fields.tsv").open(), delimiter="\t", quoting=csv.QUOTE_NONE):
        if r[0] != "addr":
            inc += [f"; {t}" for t in wrap(f"{r[1]} (${r[0]}): {r[3]}")]
    (OUT / "src/ram.inc").write_text("\n".join(inc) + "\n")
    main_s = ["; Vigilante (Japan) (En).pce 소스. analysis/scripts/disasm/gen.py가 만든 파일이므로 직접 고치지 말 것.",
              "; BUGFIX = 0이면 원본과 바이트까지 같은 ROM, 1이면 버그 수정판이 된다(build.sh / build.sh fixed).",
              ".ifndef BUGFIX", "BUGFIX = 0", ".endif", '.setcpu "huc6280"',
              '.include "ram.inc"'] + [f'.include "{f}.s"' for f in files]
    (OUT / "src/rom.s").write_text("\n".join(main_s) + "\n")
    cfg = ["# 소스 파일마다 메모리 영역 하나. ROM에 들어가는 순서대로 출력한다.", "MEMORY {"]
    for gname, (banks, base) in GR.items():
        cfg.append(f"    {gname.upper()}: start=${base:04X}, size=${len(banks) * 0x2000:04X};")
    cfg += ["}", "SEGMENTS {"] + [f"    {g.upper()}: load={g.upper()};" for g in GR] + ["}"]
    (OUT / "rom.cfg").write_text("\n".join(cfg) + "\n")
    fixed_sum = PH4.parent / "phase8/fixed.sha256"
    (OUT / "build.sh").write_text("""#!/bin/sh
# ROM을 조립한다. 조립기 위치는 CA65/LD65로 바꿀 수 있다.
#   ./build.sh        원본과 같은 ROM  -> build/vigilante.pce        (SHA-256을 원본과 비교)
#   ./build.sh fixed  버그 수정판 ROM  -> build/vigilante_fixed.pce  (SHA-256을 시험한 판과 비교)
set -eu
cd "$(dirname -- "$0")"
TOOLS=${TOOLS:-../analysis/tools/root/usr/bin}
mkdir -p build
case "${1:-original}" in
    original) FIX=0; NAME=vigilante; LABELS=labels; SUM=%s ;;
    fixed)    FIX=1; NAME=vigilante_fixed; LABELS=labels_fixed; SUM=%s ;;
    *) echo "사용법: $0 [fixed]" >&2; exit 2 ;;
esac
"${CA65:-$TOOLS/ca65}" -g -D BUGFIX=$FIX -I src -o build/$NAME.o src/rom.s
"${LD65:-$TOOLS/ld65}" -C rom.cfg -o build/$NAME.pce -Ln build/$LABELS.txt build/$NAME.o
rm -f build/$NAME.o
[ -z "$SUM" ] || echo "$SUM  build/$NAME.pce" | sha256sum -c
""" % (hashlib.sha256(ROM).hexdigest(), fixed_sum.read_text().split()[0] if fixed_sum.exists() else '""'))
    (OUT / "build.sh").chmod(0o755)
    b = subprocess.run([OUT / "build.sh"], capture_output=True, text=True, env=dict(os.environ, TOOLS=str(CA65.parent)))
    print("BUILD exit", b.returncode, b.stdout.strip(), b.stderr[:3000])
    built = OUT / "build/vigilante.pce"
    if b.returncode and built.exists():
        o = built.read_bytes()
        d = next((k for k in range(min(len(o), SIZE)) if o[k] != ROM[k]), None)
        print("size", len(o), "first difference at", None if d is None else hex(d))

    # reports
    total = collections.Counter()
    with (PH4 / "coverage.tsv").open("w") as f:
        keys = ["code_exec", "code_static", "table"] + sorted({k for st in stats.values() for k in st if k.startswith("fmt_")}) \
            + ["fill", "data_read", "data_unseen"]
        f.write("group\t" + "\t".join(keys) + "\n")
        for g, st in stats.items():
            f.write(g + "\t" + "\t".join(str(st[k]) for k in keys) + "\n")
            total.update(st)
        f.write("TOTAL\t" + "\t".join(str(total[k]) for k in keys) + "\n")
    with (PH4 / "conflicts.tsv").open("w") as f:
        f.write("file_offset\tsource\treason\n")
        for o, s, r in sorted(set(code.conflicts)):
            f.write(f"0x{o:05X}\t{s}\t{r}\n")
    print("cdl files:", len(cdl_files), "| instructions:", len(code.ins), "| labels:", len(label),
          "| conflicts:", len(set(code.conflicts)))
    print("bytes:", dict(total))
    print("instruction notes:", notes, "| untranslated comment forms:", len(untranslated))
    for t in list(untranslated.values())[:60]:
        print("   ", t)


if __name__ == "__main__":
    main()
