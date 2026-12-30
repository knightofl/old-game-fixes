// Read-only: print Ghidra decompiler output for the function at each hexaddr argument.
import ghidra.app.decompiler.DecompInterface;
import ghidra.app.decompiler.DecompileResults;
import ghidra.app.script.GhidraScript;
import ghidra.program.model.listing.Function;

public class DecompAt extends GhidraScript {
    @Override
    public void run() throws Exception {
        // optional "tuned" first argument: ROM blocks read-only, D=0 and T=0 (in memory only; run with -readOnly)
        String[] args = getScriptArgs();
        boolean tuned = args.length > 0 && args[0].equals("tuned");
        if (tuned) {
            for (ghidra.program.model.mem.MemoryBlock b : currentProgram.getMemory().getBlocks()) {
                println("BLOCK|" + b.getName() + "|write=" + b.isWrite());
                if (b.getName().startsWith("ROM") || b.getName().startsWith("CFG")) b.setWrite(false);
            }
            for (String name : new String[] { "D", "T" }) {
                currentProgram.getProgramContext().setValue(currentProgram.getRegister(name),
                    toAddr(0x4000), toAddr(0xFFFF), java.math.BigInteger.ZERO);
            }
        }
        DecompInterface ifc = new DecompInterface();
        ghidra.app.decompiler.DecompileOptions opts = new ghidra.app.decompiler.DecompileOptions();
        opts.setRespectReadOnly(true);
        ifc.setOptions(opts);
        ifc.openProgram(currentProgram);
        for (String arg : java.util.Arrays.copyOfRange(args, tuned ? 1 : 0, args.length)) {
            Function f = getFunctionContaining(toAddr(Long.parseLong(arg, 16)));
            if (f == null) {
                println("DEC|" + arg + "|no function");
                continue;
            }
            DecompileResults r = ifc.decompileFunction(f, 60, monitor);
            println("DECBEGIN|" + arg + "|" + f.getName() + "|ok=" + r.decompileCompleted() + "|" + r.getErrorMessage());
            if (r.getDecompiledFunction() != null) {
                for (String line : r.getDecompiledFunction().getC().split("\n")) {
                    println("DEC|" + line);
                }
            }
        }
        ifc.dispose();
    }
}
