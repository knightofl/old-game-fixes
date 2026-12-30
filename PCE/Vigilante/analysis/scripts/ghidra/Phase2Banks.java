// Phase 2: map the observed bank configurations, follow code from known targets, and write
// job-queue ($E1AA/$E188) and object-handler ($6C80) tables. Args: <rom path> <output dir>
import java.io.*;
import java.util.*;

import ghidra.app.script.GhidraScript;
import ghidra.program.database.mem.FileBytes;
import ghidra.program.model.address.Address;
import ghidra.program.model.listing.*;
import ghidra.program.model.mem.*;
import ghidra.program.model.symbol.*;

public class Phase2Banks extends GhidraScript {
    private static final long ENQUEUE = 0xE1AA, DEQUEUE = 0xE188, OBJ_TABLE = 0x6C80,
        STATE_DISPATCH = 0x6386;

    private static final class Site {
        Address at;
        Integer lo, hi;     // $24 / $25 when immediate
        String loSrc, hiSrc, arg22, arg23;
        int record;         // 0 = first enqueue of the straight-line run
    }

    private Listing listing;

    private Address ov(String space, long off) {
        return currentProgram.getAddressFactory().getAddressSpace(space).getAddress(off);
    }

    private Address addr(long off) {
        return currentProgram.getAddressFactory().getDefaultAddressSpace().getAddress(off);
    }

    private String hex(Integer v) {
        return v == null ? "?" : String.format("$%02X", v);
    }

    private String fileOffset(Address a) {
        MemoryBlockSourceInfo info = null;
        MemoryBlock b = currentProgram.getMemory().getBlock(a);
        if (b != null) {
            for (MemoryBlockSourceInfo s : b.getSourceInfos()) if (s.contains(a)) info = s;
        }
        return info == null ? "-" : String.format("0x%05X", info.getFileBytesOffset(a));
    }

    private void addBlocks(String rom) throws Exception {
        Memory mem = currentProgram.getMemory();
        if (mem.getBlock("ROM_BANK01_05") != null) return;
        File f = new File(rom);
        FileBytes fb;
        try (InputStream in = new FileInputStream(f)) {
            fb = mem.createFileBytes("hucard", 0, f.length(), in, monitor);
        }
        // default configuration set by reset: MPR2..MPR6 = banks 1..5
        mem.createInitializedBlock("ROM_BANK01_05", addr(0x4000), fb, 0x02000, 0xA000, false);
        // timer IRQ: MPR2,MPR3 = banks 9,10
        mem.createInitializedBlock("CFG_SND", addr(0x4000), fb, 0x12000, 0x4000, true);
        // $E661: MPR2..MPR4 = banks $4C..$4E ($E655 maps $4C only)
        mem.createInitializedBlock("CFG_4C", addr(0x4000), fb, 0x58000, 0x6000, true);
    }

    private void redirect(long site, Address target) throws Exception {
        Instruction i = listing.getInstructionAt(addr(site));
        ReferenceManager rm = currentProgram.getReferenceManager();
        rm.removeAllReferencesFrom(i.getAddress());
        Reference r = rm.addMemoryReference(i.getAddress(), target, RefType.UNCONDITIONAL_CALL,
            SourceType.USER_DEFINED, 0);
        rm.setPrimary(r, true);
    }

    private void seed(Address a, String name) throws Exception {
        if (listing.getInstructionAt(a) == null) disassemble(a);
        if (listing.getInstructionAt(a) == null) return;
        Function f = getFunctionAt(a);
        if (f == null) f = createFunction(a, name);
        else if (name != null && f.getName().startsWith("FUN_")) f.setName(name, SourceType.USER_DEFINED);
    }

    private static boolean flowsTo(Instruction i, long target) {
        String m = i.getMnemonicString();
        if (!m.equals("JSR") && !m.equals("JMP") && !m.equals("BSR")) return false;
        for (Address a : i.getFlows()) if (a.getOffset() == target) return true;
        return false;
    }

    /** Forward-simulate the fall-through run that ends at an enqueue call. */
    private Site simulate(Instruction call) {
        Map<String, String> v = new HashMap<>(); // register / zp name -> "#nn" or description
        Site s = new Site();
        s.at = call.getAddress();
        s.record = walk(call, v);
        s.loSrc = v.getOrDefault("0x24", "unset");
        s.hiSrc = v.getOrDefault("0x25", "unset");
        s.arg22 = v.getOrDefault("0x22", "unset");
        s.arg23 = v.getOrDefault("0x23", "unset");
        s.lo = imm(s.loSrc);
        s.hi = imm(s.hiSrc);
        return s;
    }

    private int walk(Instruction call, Map<String, String> v) {
        int records = 0;
        LinkedList<Instruction> run = new LinkedList<>();
        Instruction p = call;
        while (run.size() < 60) {
            Instruction q = listing.getInstructionBefore(p.getAddress());
            if (q == null || q.getFallThrough() == null || !q.getFallThrough().equals(p.getAddress())) break;
            run.addFirst(q);
            p = q;
        }
        for (Instruction i : run) {
            String m = i.getMnemonicString();
            String text = i.toString();
            String op = text.length() > m.length() ? text.substring(m.length()).trim() : "";
            if (flowsTo(i, ENQUEUE)) {
                records++;
                v.remove("A");
                v.remove("Y");
            }
            else if (m.equals("JSR") || m.equals("BSR")) v.clear();
            else if (m.equals("LDA") || m.equals("LDX") || m.equals("LDY")) v.put(m.substring(2), op);
            else if (m.equals("STA") || m.equals("STX") || m.equals("STY")) {
                String r = m.substring(2);
                v.put(op, v.getOrDefault(r, "reg" + r));
            }
            else if (m.equals("STZ")) v.put(op, "#0x0");
            else if (m.equals("CLA")) v.put("A", "#0x0");
            else if (m.equals("CLX")) v.put("X", "#0x0");
            else if (m.equals("CLY")) v.put("Y", "#0x0");
            else if (m.startsWith("TA") && m.length() == 3 && !m.equals("TAM") && !m.equals("TAI"))
                v.put(m.substring(2), v.getOrDefault("A", "regA"));
            else if (m.equals("TXA") || m.equals("TYA")) v.put("A", v.getOrDefault(m.substring(1, 2), "reg"));
            else if (m.equals("SAX")) { String a = v.get("A"), x = v.get("X"); v.put("A", x); v.put("X", a); }
            else if (m.equals("PLA") || m.equals("TMA") || m.equals("ADC") || m.equals("SBC")
                || m.equals("AND") || m.equals("ORA") || m.equals("EOR") || text.endsWith(" A")) v.remove("A");
            else if (m.equals("INX") || m.equals("DEX") || m.equals("PLX")) v.remove("X");
            else if (m.equals("INY") || m.equals("DEY") || m.equals("PLY")) v.remove("Y");
        }
        return records;
    }

    private int word(Address a) throws Exception {
        return (getByte(a) & 0xff) | ((getByte(a.add(1)) & 0xff) << 8);
    }

    /** Seed a pointer table of known size. */
    private List<Integer> fixedTable(Address t, int n, String prefix) throws Exception {
        List<Integer> targets = new ArrayList<>();
        for (int k = 0; k < n; k++) {
            Address e = t.add(2 * k);
            targets.add(word(e));
            if (listing.getDataAt(e) == null && listing.getInstructionContaining(e) == null) createWord(e);
        }
        for (int k = 0; k < n; k++) {
            Address a = t.getNewAddress(targets.get(k));
            seed(a, String.format("%s_%02d", prefix, k));
        }
        return targets;
    }

    /** Read a pointer table of unstored length: stop at its lowest higher target, code or non-pointer. */
    private List<Integer> inferTargets(int table, int max) throws Exception {
        List<Integer> targets = new ArrayList<>();
        int limit = 0x10000;
        for (int k = 0; k < max && table + 2 * k < limit; k++) {
            Address e = addr(table + 2 * k);
            if (listing.getInstructionContaining(e) != null) break;
            int t = word(e);
            if (t < 0x4000 || t >= 0xFFF6 || (t >= table && t < table + 2 * k + 2)) break;
            targets.add(t);
            if (t > table) limit = Math.min(limit, t);
        }
        return targets;
    }

    /**
     * Object state tables: $26/$27 = table, entry = $2D01,X. The length is not stored, so the end is
     * inferred: stop at the lowest target above the table, at decoded code, or at a non-code pointer.
     */
    private Map<Integer, List<Integer>> stateTables(Map<Integer, List<String>> users) throws Exception {
        for (Instruction i : listing.getInstructions(true)) {
            if (!flowsTo(i, STATE_DISPATCH)) continue;
            Map<String, String> v = new HashMap<>();
            walk(i, v);
            Integer lo = imm(v.get("0x26")), hi = imm(v.get("0x27"));
            Function f = getFunctionContaining(i.getAddress());
            int table = lo == null || hi == null ? -1 : lo | (hi << 8);
            users.computeIfAbsent(table, k -> new ArrayList<>())
                .add(f == null ? i.getAddress().toString() : f.getName());
        }
        Map<Integer, List<Integer>> tables = new TreeMap<>();
        for (int table : users.keySet()) {
            if (table < 0) continue;
            List<Integer> targets = inferTargets(table, 64);
            tables.put(table, targets);
        }
        for (Map.Entry<Integer, List<Integer>> e : tables.entrySet()) {
            for (int k = 0; k < e.getValue().size(); k++) {
                Address a = addr(e.getKey() + 2 * k);
                if (listing.getDataAt(a) == null) createWord(a);
            }
        }
        for (Map.Entry<Integer, List<Integer>> e : tables.entrySet()) {
            for (int k = 0; k < e.getValue().size(); k++) {
                seed(addr(e.getValue().get(k)), String.format("state_%04x_%02d", e.getKey(), k));
            }
        }
        return tables;
    }

    private static Integer imm(String src) {
        if (src == null || !src.startsWith("#")) return null;
        return Integer.decode(src.substring(1));
    }

    private List<Site> enqueueSites() {
        List<Site> out = new ArrayList<>();
        for (Instruction i : listing.getInstructions(true)) {
            if (flowsTo(i, ENQUEUE)) out.add(simulate(i));
        }
        return out;
    }

    /** Count dequeue calls reachable inside the handler's own function body. */
    private int dequeueCalls(Address a) {
        Function f = getFunctionContaining(a);
        if (f == null) return -1;
        int n = 0;
        for (Instruction i : listing.getInstructions(f.getBody(), true)) if (flowsTo(i, DEQUEUE)) n++;
        return n;
    }

    @Override
    public void run() throws Exception {
        String rom = getScriptArgs()[0], out = getScriptArgs()[1];
        listing = currentProgram.getListing();
        addBlocks(rom);
        redirect(0xE659, ov("CFG_4C", 0x4049));
        redirect(0xE674, ov("CFG_4C", 0x4278));
        redirect(0xE694, ov("CFG_SND", 0x5100));
        seed(ov("CFG_4C", 0x4049), null);
        seed(ov("CFG_4C", 0x4278), null);
        seed(ov("CFG_SND", 0x5100), null);
        seed(addr(0x64BB), null);
        seed(addr(0x6B7F), null);

        // object handler table: 256 little-endian pointers indexed by $2911,X
        int[] table = new int[256];
        Map<Integer, List<Integer>> types = new TreeMap<>();
        createLabel(addr(OBJ_TABLE), "object_handler_table", true);
        for (int t = 0; t < 256; t++) {
            Address e = addr(OBJ_TABLE + 2 * t);
            table[t] = (getByte(e) & 0xff) | ((getByte(e.add(1)) & 0xff) << 8);
            if (listing.getDataAt(e) == null && listing.getInstructionContaining(e) == null) createWord(e);
            types.computeIfAbsent(table[t], k -> new ArrayList<>()).add(t);
        }
        for (Map.Entry<Integer, List<Integer>> h : types.entrySet()) {
            List<Integer> l = h.getValue();
            seed(addr(h.getKey()), l.size() > 8 ? "obj_default_" + Integer.toHexString(h.getKey())
                : String.format("obj_type_%02X", l.get(0)));
        }
        analyzeChanges(currentProgram);

        // fixed-size dispatch tables: text/tile script ($EFF3, A & 7) and sound ($4368, type & $0F)
        fixedTable(addr(0xEFF3), 8, "script_op");
        List<Integer> soundOps = fixedTable(ov("CFG_4C", 0x4368), 16, "snd_op");
        // sub-dispatches inside the sound driver (A & 7, (A >> 3) & $0E)
        Map<String, List<Integer>> dispatch = new LinkedHashMap<>();
        dispatch.put("CFG_4C::414f", fixedTable(ov("CFG_4C", 0x414F), 8, "snd_sub_414f"));
        dispatch.put("CFG_4C::4419", fixedTable(ov("CFG_4C", 0x4419), 8, "snd_sub_4419"));
        analyzeChanges(currentProgram);

        // fixpoint over queued jobs and object state tables
        Set<Integer> jobs = new TreeSet<>();
        Set<String> argumentSites = new HashSet<>();
        Map<Integer, List<String>> stateUsers = new TreeMap<>();
        Map<Integer, List<Integer>> states = new TreeMap<>();
        List<Site> sites;
        int rounds = 0;
        int before;
        do {
            before = currentProgram.getFunctionManager().getFunctionCount();
            sites = enqueueSites();
            argumentSites.clear();
            Site previous = null;
            for (Site s : sites) {
                boolean argument = s.record > 0 && previous != null && !argumentSites.contains(previous.at.toString())
                    && previous.lo != null && previous.hi != null
                    && dequeueCalls(addr(previous.lo | (previous.hi << 8))) > 0;
                if (argument) argumentSites.add(s.at.toString());
                else if (s.lo != null && s.hi != null) {
                    int target = s.lo | (s.hi << 8);
                    if (target >= 0x4000 && jobs.add(target)) seed(addr(target), String.format("job_%04x", target));
                }
                previous = s;
            }
            stateUsers.clear();
            states = stateTables(stateUsers);
            analyzeChanges(currentProgram);
            // JMP ($2026) sites whose table becomes visible only once their handlers are decoded
            for (int[] d : new int[][] { { 0x82AE, 0x82B1 }, { 0xD03B, 0xD03E } }) {
                String key = Integer.toHexString(d[1]);
                if (dispatch.containsKey(key) || listing.getInstructionAt(addr(d[0])) == null) continue;
                List<Integer> targets = inferTargets(d[1], 16);
                dispatch.put(key, targets);
                for (int k = 0; k < targets.size(); k++) createWord(addr(d[1] + 2 * k));
                for (int k = 0; k < targets.size(); k++) {
                    seed(addr(targets.get(k)), String.format("disp_%s_%02d", key, k));
                }
            }
            analyzeChanges(currentProgram);
        }
        while (before != currentProgram.getFunctionManager().getFunctionCount() && ++rounds < 10);

        try (PrintWriter w = new PrintWriter(out + "/state_tables.tsv")) {
            w.println("table\tfile_offset\tinferred_entries\ttargets\tused_by");
            for (Map.Entry<Integer, List<String>> e : stateUsers.entrySet()) {
                if (e.getKey() < 0) {
                    w.println("?\t-\t-\t-\t" + String.join(",", e.getValue()));
                    continue;
                }
                StringBuilder sb = new StringBuilder();
                for (int t : states.get(e.getKey())) sb.append(String.format("$%04X ", t));
                w.println(String.format("$%04X", e.getKey()) + "\t" + fileOffset(addr(e.getKey())) + "\t"
                    + states.get(e.getKey()).size() + "\t" + sb.toString().trim() + "\t"
                    + String.join(",", e.getValue()));
            }
        }
        try (PrintWriter w = new PrintWriter(out + "/dispatch_tables.tsv")) {
            w.println("table\tentries\ttargets");
            for (Map.Entry<String, List<Integer>> e : dispatch.entrySet()) {
                StringBuilder sb = new StringBuilder();
                for (int t : e.getValue()) sb.append(String.format("$%04X ", t));
                w.println(e.getKey() + "\t" + e.getValue().size() + "\t" + sb.toString().trim());
            }
        }
        try (PrintWriter w = new PrintWriter(out + "/sound_ops.tsv")) {
            w.println("index\thandler\tfile_offset");
            for (int k = 0; k < soundOps.size(); k++) {
                w.println(k + "\t" + String.format("$%04X", soundOps.get(k)) + "\t"
                    + fileOffset(ov("CFG_4C", soundOps.get(k))));
            }
        }
        try (PrintWriter w = new PrintWriter(out + "/enqueue_sites.tsv")) {
            w.println("site\tfile_offset\tfunction\trecord_in_run\trole\t$24\t$25\t$22\t$23");
            for (Site s : sites) {
                Function f = getFunctionContaining(s.at);
                w.println(s.at + "\t" + fileOffset(s.at) + "\t" + (f == null ? "-" : f.getName()) + "\t" + s.record
                    + "\t" + (argumentSites.contains(s.at.toString()) ? "argument"
                    : s.lo == null || s.hi == null ? "unresolved" : "job") + "\t" + s.loSrc + "\t" + s.hiSrc + "\t" + s.arg22 + "\t" + s.arg23);
            }
        }
        try (PrintWriter w = new PrintWriter(out + "/job_handlers.tsv")) {
            w.println("handler\tfile_offset\tdequeue_calls_in_body\tsite_count\tsites");
            for (int target : jobs) {
                List<String> where = new ArrayList<>();
                for (Site site : sites) {
                    if (argumentSites.contains(site.at.toString()) || site.lo == null || site.hi == null) continue;
                    if ((site.lo | (site.hi << 8)) == target) where.add(site.at.toString());
                }
                Address a = addr(target);
                w.println(String.format("$%04X", target) + "\t" + fileOffset(a) + "\t" + dequeueCalls(a) + "\t"
                    + where.size() + "\t" + String.join(",", where));
            }
        }
        try (PrintWriter w = new PrintWriter(out + "/object_handlers.tsv")) {
            w.println("handler\tfile_offset\tdecoded\ttype_count\ttypes");
            for (Map.Entry<Integer, List<Integer>> h : types.entrySet()) {
                Address a = addr(h.getKey());
                StringBuilder sb = new StringBuilder();
                for (int t : h.getValue()) sb.append(String.format("%02X ", t));
                w.println(String.format("$%04X", h.getKey()) + "\t" + fileOffset(a) + "\t"
                    + (listing.getInstructionAt(a) != null) + "\t" + h.getValue().size() + "\t" + sb.toString().trim());
            }
        }

        try (PrintWriter w = new PrintWriter(out + "/listing.txt");
             PrintWriter m = new PrintWriter(out + "/mpr_sites.tsv");
             PrintWriter j = new PrintWriter(out + "/indirect_jumps.tsv");
             PrintWriter x = new PrintWriter(out + "/overlay_external_flows.tsv");
             PrintWriter k = new PrintWriter(out + "/brk_sites.tsv")) {
            m.println("address\tfile_offset\tfunction\tinstruction\tprevious");
            j.println("address\tfile_offset\tfunction\tinstruction");
            x.println("address\tinstruction\ttarget");
            k.println("address\tfile_offset\tfunction");
            Instruction prev = null;
            for (Instruction i : listing.getInstructions(true)) {
                Address a = i.getAddress();
                Function f = getFunctionContaining(a);
                String fn = f == null ? "-" : f.getName();
                if (getFunctionAt(a) != null) w.println("\n; ---- " + getFunctionAt(a).getName() + " ----");
                Symbol s = getSymbolAt(a);
                if (s != null) w.println(s.getName() + ":");
                StringBuilder bytes = new StringBuilder();
                for (byte b : i.getBytes()) bytes.append(String.format("%02X ", b & 0xff));
                w.printf("%s  %s  %-21s %s%n", a, fileOffset(a), bytes, i);
                String mn = i.getMnemonicString();
                if (mn.equals("TAM") || mn.equals("TMA")) {
                    m.println(a + "\t" + fileOffset(a) + "\t" + fn + "\t" + i + "\t" + (prev == null ? "-" : prev));
                }
                if (i.getByte(0) == 0x6C || i.getByte(0) == 0x7C) {
                    j.println(a + "\t" + fileOffset(a) + "\t" + fn + "\t" + i);
                }
                if (mn.equals("BRK")) k.println(a + "\t" + fileOffset(a) + "\t" + fn);
                if (a.getAddressSpace().isOverlaySpace()) {
                    for (Address t : i.getFlows()) {
                        if (!t.getAddressSpace().equals(a.getAddressSpace())) x.println(a + "\t" + i + "\t" + t);
                    }
                }
                prev = i;
            }
        }
        try (PrintWriter w = new PrintWriter(out + "/functions.tsv")) {
            w.println("entry\tfile_offset\tname\tbody_bytes\tcallers");
            for (Function f : currentProgram.getFunctionManager().getFunctions(true)) {
                w.println(f.getEntryPoint() + "\t" + fileOffset(f.getEntryPoint()) + "\t" + f.getName() + "\t"
                    + f.getBody().getNumAddresses() + "\t" + f.getCallingFunctions(monitor).size());
            }
        }
        Map<String, Long> bytesPerBlock = new TreeMap<>();
        for (Instruction i : listing.getInstructions(true)) {
            bytesPerBlock.merge(currentProgram.getMemory().getBlock(i.getAddress()).getName(),
                (long) i.getLength(), Long::sum);
        }
        int errors = 0;
        Iterator<Bookmark> it = currentProgram.getBookmarkManager().getBookmarksIterator(BookmarkType.ERROR);
        try (PrintWriter w = new PrintWriter(out + "/disasm_errors.tsv")) {
            w.println("address\tcategory\tcomment");
            while (it.hasNext()) {
                Bookmark b = it.next();
                w.println(b.getAddress() + "\t" + b.getCategory() + "\t" + b.getComment());
                errors++;
            }
        }
        println("P2|functions=" + currentProgram.getFunctionManager().getFunctionCount() + "|code=" + bytesPerBlock
            + "|enqueue_sites=" + sites.size() + "|jobs=" + jobs.size() + "|obj_handlers=" + types.size()
            + "|errors=" + errors + "|rounds=" + rounds);
    }
}
