"""Static extraction of the object (enemy/boss) state machines and their combat constants.

Walks the code of every object type from the handler table, following state tables and dispatch tables, and
propagates constants (A, $22-$27, the stack) along the control flow. Records at the call sites of the combat
routines what they receive. A value that cannot be determined is reported as None, never guessed.

usage: python3 -I objects.py   -> analysis/phase5/{types.tsv,states.tsv,attacks.tsv,hp.tsv,spawns.tsv}
"""
import collections
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import gen  # noqa: E402

ROM = gen.ROM
OUT = gen.PH4.parent / "phase5"
MAIN = lambda a: gen.off_of("main", a)
w16 = lambda o: ROM[o] | ROM[o + 1] << 8

cdl, _ = gen.load_cdl()
TABS = gen.tables()
CODE = gen.discover(cdl, TABS)
SYM = gen.names()
TABLE_AT = {o: (n, g, name) for o, n, g, name in TABS}
HANDLERS = [w16(MAIN(0x6C80) + 2 * i) for i in range(256)]

ATTACK = {0x691D: "enemy_attack_player", 0x6906: "enemy_attack_player(-2)"}
CHECK = {0x6860, 0x6866}                  # enemy_check_player_attack (0x689D is the enemy's own attack test)
BOSS = 0x68D0
DIRECT = 0x439F                           # player_apply_damage
SPAWN = 0xE4DB
RANK, RND4, RANGE = 0x6A50, 0x6A27, 0x69B3
DISPATCH = 0x6386
ANIM_CALLS = gen.ANIM_CONSUMERS
# routines that leave the zero page parameters $22-$27 of the caller untouched
KEEP = {0x67FF, 0x67F9, 0x6814, 0x68B1, 0x68B4, 0x66A2, 0x6615, 0x65F4, 0xF908, 0x671A, 0x675B, 0x6766, 0x6891,
        0x689D, 0x6860, 0x6A8B, 0x649F, 0x68BB, 0x6B1B, 0x6B01, 0x6AF8, 0x6B63, 0x6B38, 0x6B2C}
ZP = (0x22, 0x23, 0x24, 0x25, 0x26, 0x27)
LIMIT = 6


def name_of(off):
    return SYM.get(off) or f"L_{off // 0x2000:02X}_{gen.cpu_of(off):04X}"


def join(a, b):
    if a is None or b is None:
        return None
    u = a | b
    return None if len(u) > LIMIT else u


class State:
    def __init__(self, a=None, z=None, stack=()):
        self.a = a
        self.z = z if z is not None else {k: None for k in ZP}
        self.stack = stack

    def copy(self):
        return State(self.a, dict(self.z), self.stack)

    def merge(self, other):
        """join other into self; True if self changed"""
        a = join(self.a, other.a)
        z = {k: join(self.z[k], other.z[k]) for k in ZP}
        stack = self.stack
        if len(stack) == len(other.stack):
            stack = tuple(join(x, y) for x, y in zip(stack, other.stack))
        else:
            stack = ()
        changed = (a, z, stack) != (self.a, self.z, self.stack)
        self.a, self.z, self.stack = a, z, stack
        return changed


def one(v):
    return frozenset([v])


def step(off, i, s):
    """state after instruction i (calls handled by the caller)"""
    s = s.copy()
    m = i.mn
    if m == "lda":
        if i.mode == "imm":
            s.a = one(i.raw[1])
        elif i.mode == "zpg" and i.addr in s.z:
            s.a = s.z[i.addr]
        else:
            s.a = None
    elif m == "cla":
        s.a = one(0)
    elif m == "sta" and i.mode == "zpg" and i.addr in s.z:
        s.z[i.addr] = s.a
    elif m == "stz" and i.mode == "zpg" and i.addr in s.z:
        s.z[i.addr] = one(0)
    elif m in ("stx", "sty", "inc", "dec", "asl", "lsr", "rol", "ror") and i.mode == "zpg" and i.addr in s.z:
        s.z[i.addr] = None
    elif m == "pha":
        s.stack = (s.stack + (s.a,))[-8:]
    elif m == "pla":
        s.a, s.stack = (s.stack[-1], s.stack[:-1]) if s.stack else (None, ())
    elif m in ("adc", "sbc", "and", "ora", "eor", "asl", "lsr", "rol", "ror", "inc", "dec", "tma", "txa", "tya",
               "sax", "say") and (i.mode in ("acc", "imp") or m in ("adc", "sbc", "and", "ora", "eor")):
        s.a = None
    elif m == "plp" or m == "php":
        pass
    return s


def table_entries(toff):
    n, g, _ = TABLE_AT[toff]
    return [gen.off_of(g, w16(toff + 2 * k)) for k in range(n)]


def walk(entry, stop_at_types=True):
    """Constant propagation from `entry`. Returns (in-states per offset, events)."""
    ins = {entry: State()}
    work = [entry]
    events = collections.defaultdict(set)     # (kind, offset) -> {values}
    count = 0
    while work and count < 40000:
        off = work.pop()
        count += 1
        i = CODE.ins.get(off)
        if i is None:
            continue
        s = ins[off]
        g = gen.group_of(off)
        nxt = []
        out = step(off, i, s)
        target = None
        if i.target is not None and i.mode != "ind":
            target = gen.off_of(g, i.target)
        # ---- events
        if i.mn == "sta" and i.mode == "abx" and i.addr == 0x2D01:
            events["state", off].add(s.a)
        if i.mn == "stz" and i.mode == "abx" and i.addr == 0x2D01:
            events["state", off].add(one(0))
        if i.mn in ("sta", "stz") and i.mode in ("abx", "aby") and i.addr == 0x2EF9:
            events["hp_set", off].add(s.a if i.mn == "sta" else one(0))
        if i.mn == "dec" and i.addr == 0x2EF9:
            events["hp_dec", off].add(one(1))
        if i.mn in ("inc", "dec") and i.addr == 0x2911:
            events["type_" + i.mn, off].add(one(1))
        if i.mn == "sta" and i.mode in ("abx", "aby") and i.addr == 0x2911:
            events["type_set", off].add(s.a)
        if i.mn == "sta" and i.mode == "abs" and i.addr == 0x27DC:
            events["boss_hp_set", off].add(s.a)
        if i.mn in ("jsr", "jmp", "bsr") and i.mode != "ind":
            t = i.target
            z = s.z
            if t in ATTACK:
                events["attack", off].add((z[0x22], z[0x23], z[0x25]))
            elif t in CHECK:
                events["check", off].add(one(1))
            elif t == BOSS:
                events["boss_damage", off].add((z[0x26], z[0x27]))
            elif t == DIRECT:
                events["direct", off].add(s.a)
            elif t == SPAWN:
                events["spawn", off].add(s.a)
            elif t in ANIM_CALLS:
                events["anim", off].add((z[0x26], z[0x27], ANIM_CALLS[t]))
        # ---- successors
        if i.mn in ("jsr", "bsr"):
            after = out.copy()
            after.a = None
            if i.target in (RANK, RND4):
                lo, hi = s.z[0x26], s.z[0x27]
                if lo and hi and len(lo) == len(hi) == 1:
                    a = next(iter(lo)) | next(iter(hi)) << 8
                    after.a = one(("variant" if i.target == RANK else "random", a))
            if i.target not in KEEP:
                after.z = {k: None for k in ZP}
            if target is not None and target in CODE.ins:
                nxt.append((target, out))
            nxt.append((off + i.len, after))
        elif i.mn == "jmp" and i.target == DISPATCH and i.mode != "ind":
            lo, hi = s.z[0x26], s.z[0x27]
            if lo and hi and len(lo) == len(hi) == 1:
                t = MAIN(next(iter(lo)) | next(iter(hi)) << 8)
                if t in TABLE_AT:
                    events["dispatch", off].add(one(t))
                    nxt += [(e, State()) for e in table_entries(t) if e is not None]
        elif i.mn == "jmp" and i.mode in ("ind", "iax"):
            # jmp (dispatch_vector) after `lda table,y`: every entry of that table is a continuation
            for back in range(off - 1, off - 24, -1):
                j = CODE.ins.get(back)
                if j is not None and j.mn == "lda" and j.mode == "aby":
                    t = gen.off_of(g, j.addr)
                    if t in TABLE_AT:
                        nxt += [(e, State()) for e in table_entries(t) if e is not None]
                        break
        elif i.mn == "jmp":
            if target is not None:
                nxt.append((target, out))
        else:
            for t, _ in CODE.successors(off):
                nxt.append((t, out))
        for t, st in nxt:
            if t not in CODE.ins:
                continue
            if t not in ins:
                ins[t] = st.copy()
                work.append(t)
            elif ins[t].merge(st):
                work.append(t)
    return ins, events


def fmt(v):
    """render a constant set"""
    if v is None:
        return "?"
    out = []
    for x in sorted(v, key=str):
        if isinstance(x, tuple):
            kind, a = x
            o = MAIN(a)
            n = 4
            out.append(f"{kind}@${a:04X}[" + " ".join(f"{ROM[o + k]:02X}" for k in range(n)) + "]")
        else:
            out.append(f"${x:02X}")
    return "|".join(out)


def addr_of(lo, hi):
    if lo and hi:
        return "|".join(f"${a | b << 8:04X}" for a in sorted(lo) for b in sorted(hi))
    return "?"


def types_reached(h):
    """type numbers that code of handler h can turn its object into"""
    _, ev = walk(h)
    res = set()
    for (kind, off), vals in ev.items():
        if kind == "type_set":
            for v in vals:
                res |= {x for x in (v or ()) if isinstance(x, int) and x}
    return ev, res


def main():
    OUT.mkdir(exist_ok=True)
    types, states, attacks, hps, spawns = [], [], [], [], []
    seen_handler = {}
    for t in range(0x40, 0x100):
        a = HANDLERS[t]
        h = gen.off_of("main", a) if a < 0xC000 or a < 0xE000 else gen.off_of("bank00", a)
        if a == 0xE842 or h not in CODE.ins:
            continue
        _, ev = walk(h)
        links = set()
        dispatch = sorted({next(iter(v)) for (k, _), vs in ev.items() if k == "dispatch" for v in vs})
        for (kind, off), vals in sorted(ev.items(), key=lambda kv: (kv[0][1], kv[0][0])):
            site = f"${gen.cpu_of(off):04X}"
            for v in vals:
                if kind == "type_inc":
                    links.add(t + 1)
                elif kind == "type_dec":
                    links.add(t - 1)
                elif kind == "type_set":
                    links |= {x for x in (v or ()) if isinstance(x, int)}
        seen_handler[t] = h
        types.append((f"${t:02X}", name_of(h), f"${a:04X}", " ".join(f"${x:02X}" for x in sorted(links)),
                      " ".join(TABLE_AT[d][2] for d in dispatch)))

        def rows(ev, state):
            for (kind, off), vals in sorted(ev.items(), key=lambda kv: (kv[0][1], kv[0][0])):
                site = f"${gen.cpu_of(off):04X}"
                if kind == "attack":
                    for s22, s23, s25 in vals:
                        attacks.append((f"${t:02X}", state, site, "hit", fmt(s23), fmt(s25), fmt(s22)))
                elif kind == "direct":
                    for v in vals:
                        attacks.append((f"${t:02X}", state, site, "direct", fmt(v), "", ""))
                elif kind == "boss_damage":
                    for lo, hi in vals:
                        tab = addr_of(lo, hi)
                        data = ""
                        if tab != "?" and "|" not in tab:
                            o = MAIN(int(tab[1:], 16))
                            data = " ".join(str(ROM[o + k]) for k in range(4))
                        hps.append((f"${t:02X}", state, site, "boss_damage", f"{tab} [kick punch jumpkick weapon] = {data}"))
                elif kind in ("hp_set", "boss_hp_set"):
                    for v in vals:
                        hps.append((f"${t:02X}", state, site, kind, fmt(v)))
                elif kind == "hp_dec":
                    hps.append((f"${t:02X}", state, site, kind, "-1"))
                elif kind == "spawn":
                    for v in vals:
                        spawns.append((f"${t:02X}", state, site, fmt(v)))

        if dispatch:
            # the init part of the handler, then each state on its own
            for d in dispatch:
                entries = table_entries(d)
                for n, e in enumerate(entries):
                    if e is None or e not in CODE.ins:
                        continue
                    _, sev = walk(e)
                    nexts, anims, flags = set(), [], set()
                    for (kind, off), vals in sorted(sev.items(), key=lambda kv: (kv[0][1], kv[0][0])):
                        for v in vals:
                            if kind == "state":
                                nexts |= {("?" if v is None else x) for x in (v or [None])}
                            elif kind == "anim":
                                lo, hi, bank = v
                                if lo and hi:
                                    anims.append(f"{bank}:{addr_of(lo, hi)}")
                            elif kind in ("attack", "direct"):
                                flags.add("attack")
                            elif kind == "check":
                                flags.add("vulnerable")
                            elif kind == "hp_dec":
                                flags.add("hp-1")
                            elif kind == "boss_damage":
                                flags.add("boss-damage")
                            elif kind == "spawn":
                                flags.add("spawn")
                    states.append((f"${t:02X}", TABLE_AT[d][2], str(n), name_of(e), f"${gen.cpu_of(e):04X}",
                                   " ".join(str(x) for x in sorted(nexts, key=str)), " ".join(sorted(flags)),
                                   " ".join(dict.fromkeys(anims))))
                    rows(sev, str(n))
            pre = {k: v for k, v in ev.items() if k[0] in ("hp_set", "boss_hp_set")}
            known = {(r[0], r[2]) for r in hps}
            rows({k: v for k, v in pre.items() if (f"${t:02X}", f"${gen.cpu_of(k[1]):04X}") not in known}, "-")
        else:
            rows(ev, "-")

    def write(name, header, rows):
        (OUT / name).write_text("\n".join(["\t".join(header)] + ["\t".join(r) for r in dict.fromkeys(rows)]) + "\n")
        print(name, len(dict.fromkeys(rows)))

    write("types.tsv", ("type", "handler", "address", "becomes", "state_table"), types)
    write("states.tsv", ("type", "table", "state", "handler", "address", "next_states", "does", "anim_bank:record"), states)
    write("attacks.tsv", ("type", "state", "site", "kind", "damage", "reaction", "sound"), attacks)
    write("hp.tsv", ("type", "state", "site", "kind", "value"), hps)
    write("spawns.tsv", ("type", "state", "site", "child_type"), spawns)


if __name__ == "__main__":
    main()
