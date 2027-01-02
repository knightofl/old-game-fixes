// Dump instructions, functions and references to text files for external processing.
// args: output directory
// @category Mikie
import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.Address;
import ghidra.program.model.listing.*;
import ghidra.program.model.symbol.*;
import java.io.PrintWriter;

public class Dump extends GhidraScript {
    public void run() throws Exception {
        String dir = getScriptArgs()[0];
        Listing l = currentProgram.getListing();
        ReferenceManager rm = currentProgram.getReferenceManager();
        try (PrintWriter w = new PrintWriter(dir + "/insns.tsv")) {
            for (Instruction i : l.getInstructions(true)) {
                StringBuilder b = new StringBuilder();
                for (byte x : i.getBytes()) b.append(String.format("%02x", x & 255));
                StringBuilder f = new StringBuilder();
                for (Address a : i.getFlows()) f.append(a.toString()).append(',');
                Address ft = i.getFallThrough();
                w.println(String.format("%04x", i.getAddress().getOffset()) + "\t" + b + "\t" + i.toString() + "\t" + i.getFlowType()
                    + "\t" + f + "\t" + (ft == null ? "" : ft.toString()));
            }
        }
        try (PrintWriter w = new PrintWriter(dir + "/functions.tsv")) {
            for (Function fn : currentProgram.getFunctionManager().getFunctions(true))
                w.println(fn.getEntryPoint() + "\t" + fn.getName() + "\t" + fn.getBody().getNumAddresses());
        }
        try (PrintWriter w = new PrintWriter(dir + "/refs.tsv")) {
            for (Address from : rm.getReferenceSourceIterator(currentProgram.getMinAddress(), true))
                for (Reference r : rm.getReferencesFrom(from))
                    w.println(r.getFromAddress() + "\t" + r.getToAddress() + "\t" + r.getReferenceType()
                        + "\t" + r.getSource());
        }
        try (PrintWriter w = new PrintWriter(dir + "/bad.tsv")) {
            var it = currentProgram.getBookmarkManager().getBookmarksIterator("Error");
            while (it.hasNext()) {
                Bookmark m = it.next();
                w.println(String.format("%04x", m.getAddress().getOffset()) + "\t" + m.getCategory() + "\t" + m.getComment());
            }
        }
    }
}
