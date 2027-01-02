// Memory map of the Mikie main (6809) or sound (Z80) program. args: main|sound
// Source of the hardware map: references/mame-mikie-hardware.md
// @category Mikie
import ghidra.app.script.GhidraScript;
import ghidra.program.model.mem.MemoryBlock;

public class Setup extends GhidraScript {
    private void block(String name, int start, int len) throws Exception {
        MemoryBlock b = currentProgram.getMemory()
            .createUninitializedBlock(name, toAddr(start), len, false);
        b.setRead(true); b.setWrite(true); b.setExecute(false);
        b.setVolatile(name.startsWith("IO"));
    }
    public void run() throws Exception {
        if (getScriptArgs()[0].equals("main")) {
            block("RAM0", 0x0000, 0x100);
            block("IO", 0x2000, 0x600);
            block("RAM", 0x2800, 0x1800);
            block("EXTROM", 0x4000, 0x2000);
        } else {
            block("RAM", 0x4000, 0x400);
            block("IO", 0x8000, 0x100);
        }
    }
}
