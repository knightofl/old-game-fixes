// Phase 1 triage of HuCard bank 0 loaded at $E000: seed code from the vectors, analyze,
// and write a listing plus summary tables. Args: <output directory>
import java.io.PrintWriter;
import java.util.*;

import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.Address;
import ghidra.program.model.address.AddressSet;
import ghidra.program.model.listing.*;
import ghidra.program.model.symbol.*;

public class Bank0Triage extends GhidraScript {
    private static final String[][] VECTORS = { { "FFF6", "vec_irq2_brk" }, { "FFF8", "vec_irq1" },
        { "FFFA", "vec_timer" }, { "FFFC", "vec_nmi" }, { "FFFE", "vec_reset" } };

    private String fileOffset(Address a) {
        return String.format("0x%05X", a.getOffset() - 0xE000);
    }

    @Override
    public void run() throws Exception {
        String out = getScriptArgs()[0];
        Map<Long, List<String>> handlers = new LinkedHashMap<>();
        try (PrintWriter w = new PrintWriter(out + "/vectors.tsv")) {
            w.println("vector\tname\ttarget\ttarget_file_offset");
            for (String[] v : VECTORS) {
                Address va = toAddr(Long.parseLong(v[0], 16));
                long t = (getByte(va) & 0xff) | ((getByte(va.add(1)) & 0xff) << 8);
                Address ta = toAddr(t);
                w.println("$" + v[0] + "\t" + v[1] + "\t" + String.format("$%04X", t) + "\t" + fileOffset(ta));
                handlers.computeIfAbsent(t, k -> new ArrayList<>()).add(v[1].substring(4));
            }
        }
        for (Map.Entry<Long, List<String>> h : handlers.entrySet()) {
            Address a = toAddr(h.getKey());
            disassemble(a);
            String name = "isr_" + String.join("_", h.getValue());
            Function f = getFunctionAt(a);
            if (f == null) createFunction(a, name);
            else f.setName(name, SourceType.USER_DEFINED);
        }
        analyzeAll(currentProgram);

        Listing listing = currentProgram.getListing();
        TreeMap<String, Integer> external = new TreeMap<>();
        long codeBytes = 0;
        try (PrintWriter w = new PrintWriter(out + "/bank00_listing.txt");
             PrintWriter t = new PrintWriter(out + "/mpr_sites.tsv")) {
            t.println("address\tfile_offset\tfunction\tinstruction\tpreceding_instructions");
            Deque<String> prev = new ArrayDeque<>();
            for (Instruction i : listing.getInstructions(true)) {
                Address a = i.getAddress();
                Function f = getFunctionContaining(a);
                if (getFunctionAt(a) != null) {
                    w.println("\n; ---- " + getFunctionAt(a).getName() + " ----");
                }
                Symbol s = getSymbolAt(a);
                if (s != null) w.println(s.getName() + ":");
                StringBuilder bytes = new StringBuilder();
                for (byte b : i.getBytes()) bytes.append(String.format("%02X ", b & 0xff));
                w.printf("%s  %s  %-21s %s%n", a, fileOffset(a), bytes, i);
                codeBytes += i.getLength();
                String m = i.getMnemonicString();
                if (m.equals("TAM") || m.equals("TMA")) {
                    t.println(a + "\t" + fileOffset(a) + "\t" + (f == null ? "-" : f.getName()) + "\t" + i
                        + "\t" + String.join(" ; ", prev));
                }
                for (Reference r : i.getReferencesFrom()) {
                    Address to = r.getToAddress();
                    if (r.getReferenceType().isFlow() && to.isMemoryAddress() && to.getOffset() < 0xE000) {
                        external.merge(String.format("$%04X\t%s", to.getOffset(),
                            r.getReferenceType().isCall() ? "call" : "jump"), 1, Integer::sum);
                    }
                }
                prev.addLast(i.toString());
                if (prev.size() > 3) prev.removeFirst();
            }
        }
        try (PrintWriter w = new PrintWriter(out + "/functions.tsv")) {
            w.println("entry\tfile_offset\tname\tbody_bytes\tcallers");
            for (Function f : currentProgram.getFunctionManager().getFunctions(true)) {
                w.println(f.getEntryPoint() + "\t" + fileOffset(f.getEntryPoint()) + "\t" + f.getName() + "\t"
                    + f.getBody().getNumAddresses() + "\t"
                    + f.getCallingFunctions(monitor).size());
            }
        }
        try (PrintWriter w = new PrintWriter(out + "/flows_outside_bank00.tsv")) {
            w.println("target\tkind\tsites");
            external.forEach((k, v) -> w.println(k + "\t" + v));
        }
        println("TRIAGE|functions=" + currentProgram.getFunctionManager().getFunctionCount()
            + "|code_bytes=" + codeBytes + "|outside_targets=" + external.size());
    }
}
