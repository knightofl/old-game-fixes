// Apply the annotation map (analysis/map/*.map) to the program database.
// args: map directory
// Lines (hex addresses, '#' starts a comment):
//   code ADDR                   disassemble
//   func ADDR NAME              disassemble, create/rename function
//   label ADDR NAME             user label
//   table ADDR COUNT STRIDE     COUNT code pointers, STRIDE bytes apart; follow them
//   ptrs ADDR COUNT STRIDE      COUNT data pointers (targets are data)
//   dp START END VALUE          6809 direct page register for START..END (before any code line)
//   clear ADDR LEN(hex)         undo code/data at ADDR
// @category Mikie
import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.Address;
import ghidra.program.model.data.PointerDataType;
import ghidra.program.model.lang.Register;
import ghidra.program.model.listing.Function;
import ghidra.program.model.symbol.*;
import java.io.File;
import java.math.BigInteger;
import java.nio.file.Files;
import java.util.*;

public class Apply extends GhidraScript {
    private Address a(String s) { return toAddr(Integer.parseInt(s, 16)); }

    private void label(Address at, String name) throws Exception {
        Symbol s = currentProgram.getSymbolTable().getPrimarySymbol(at);
        if (s != null && s.getName().equals(name)) return;
        Symbol n = currentProgram.getSymbolTable().createLabel(at, name, SourceType.USER_DEFINED);
        n.setPrimary();
    }

    private void code(Address at) throws Exception {
        if (getInstructionAt(at) != null) return;
        if (getInstructionContaining(at) != null) {
            println("OVERLAP " + at);
            return;
        }
        if (getDataContaining(at) != null) clearListing(at);
        if (!disassemble(at)) println("FAILED " + at);
    }

    private void pointer(Address at) throws Exception {
        if (getDataAt(at) != null && getDataAt(at).getDataType() instanceof PointerDataType) return;
        clearListing(at, at.add(1));
        createData(at, new PointerDataType());
    }

    public void run() throws Exception {
        boolean be = currentProgram.getLanguage().isBigEndian();
        File[] files = new File(getScriptArgs()[0]).listFiles((d, n) -> n.endsWith(".map"));
        Arrays.sort(files);
        for (File f : files) {
            for (String line : Files.readAllLines(f.toPath())) {
                String[] p = line.replaceAll("#.*", "").trim().split("\\s+");
                if (p[0].isEmpty()) continue;
                Address at = a(p[1]);
                switch (p[0]) {
                    case "code" -> code(at);
                    case "dp" -> currentProgram.getProgramContext().setValue(
                        currentProgram.getLanguage().getRegister("DP"), at, a(p[2]),
                        BigInteger.valueOf(Integer.parseInt(p[3], 16)));
                    case "clear" -> {
                        Address end = at.add(Integer.parseInt(p[2], 16) - 1);
                        for (Address x = at; x.compareTo(end) <= 0; x = x.add(1)) {
                            if (getFunctionAt(x) != null) removeFunctionAt(x);
                            if (x.equals(end)) break;
                        }
                        clearListing(at, end);
                        currentProgram.getBookmarkManager().removeBookmarks(
                            new ghidra.program.model.address.AddressSet(at, end), monitor);
                    }
                    case "func" -> {
                        code(at);
                        Function fn = getFunctionAt(at);
                        if (fn == null) fn = createFunction(at, p[2]);
                        if (fn != null) fn.setName(p[2], SourceType.USER_DEFINED);
                        else label(at, p[2]);
                    }
                    case "label" -> label(at, p[2]);
                    case "table", "ptrs" -> {
                        int count = Integer.parseInt(p[2]);
                        int stride = Integer.parseInt(p[3]);
                        for (int i = 0; i < count; i++) {
                            Address e = at.add((long) i * stride);
                            pointer(e);
                            Address t = toAddr(be
                                ? (getByte(e) & 255) << 8 | (getByte(e.add(1)) & 255)
                                : (getByte(e.add(1)) & 255) << 8 | (getByte(e) & 255));
                            if (!currentProgram.getMemory().getLoadedAndInitializedAddressSet().contains(t)) {
                                println("BADPTR " + e + " -> " + t);
                                continue;
                            }
                            if (p[0].equals("table")) {
                                code(t);
                                if (getFunctionAt(t) == null && getInstructionAt(t) != null)
                                    createFunction(t, null);
                            }
                        }
                    }
                    default -> println("UNKNOWN DIRECTIVE " + line);
                }
            }
        }
        follow();
    }

    /** disassemble every flow target until nothing new appears; report targets inside other instructions */
    private void follow() throws Exception {
        boolean be = currentProgram.getLanguage().isBigEndian();
        var image = currentProgram.getMemory().getLoadedAndInitializedAddressSet();
        Set<Address> bad = new TreeSet<>();
        boolean again = true;
        while (again) {
            again = false;
            List<Address> todo = new ArrayList<>();
            for (var i : currentProgram.getListing().getInstructions(true)) {
                for (Address t : i.getFlows())
                    if (image.contains(t) && getInstructionAt(t) == null) todo.add(t);
                int op = i.getBytes()[0] & 255;   // 6809 JSR/JMP extended: Ghidra calls them "computed"
                if (be && (op == 0xbd || op == 0x7e)) {
                    Address t = toAddr((i.getBytes()[1] & 255) << 8 | (i.getBytes()[2] & 255));
                    if (image.contains(t) && getInstructionAt(t) == null) todo.add(t);
                }
                Address ft = i.getFallThrough();
                if (ft != null && image.contains(ft) && getInstructionAt(ft) == null) todo.add(ft);
            }
            for (Address t : todo) {
                if (bad.contains(t) || getInstructionAt(t) != null) continue;
                if (getInstructionContaining(t) != null) { bad.add(t); println("OVERLAP flow " + t); continue; }
                if (getDataContaining(t) != null) { bad.add(t); println("OVERLAP data " + t); continue; }
                if (disassemble(t) && getInstructionAt(t) != null) again = true;
                else { bad.add(t); println("FAILED flow " + t); }
            }
        }
    }
}
