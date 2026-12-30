// Read-only: print N pseudo-disassembled instructions from each "hexaddr:count" argument,
// plus the number of saved functions. Does not modify the program.
import ghidra.app.script.GhidraScript;
import ghidra.app.util.PseudoDisassembler;
import ghidra.app.util.PseudoInstruction;
import ghidra.program.model.address.Address;

public class DisAt extends GhidraScript {
    @Override
    public void run() throws Exception {
        println("DIS|language=" + currentProgram.getLanguageID() + "|functions="
            + currentProgram.getFunctionManager().getFunctionCount());
        PseudoDisassembler dis = new PseudoDisassembler(currentProgram);
        for (String arg : getScriptArgs()) {
            String[] p = arg.split(":");
            Address a = toAddr(Long.parseLong(p[0], 16));
            for (int n = Integer.parseInt(p[1]); n > 0; n--) {
                PseudoInstruction i = dis.disassemble(a);
                println("DIS|" + a + "|" + i);
                a = a.add(i.getLength());
            }
        }
    }
}
