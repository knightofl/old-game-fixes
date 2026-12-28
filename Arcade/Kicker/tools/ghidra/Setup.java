// Initial setup of the Kicker program database: hardware map, labels, vector entries.
// @category Kicker
import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.Address;
import ghidra.program.model.data.PointerDataType;
import ghidra.program.model.data.WordDataType;
import ghidra.program.model.mem.MemoryBlock;
import ghidra.program.model.symbol.SourceType;

public class Setup extends GhidraScript {
    private void block(String name, int start, int len, boolean exec) throws Exception {
        MemoryBlock b = currentProgram.getMemory()
            .createUninitializedBlock(name, toAddr(start), len, false);
        b.setRead(true); b.setWrite(true); b.setExecute(exec);
        b.setVolatile(name.startsWith("IO"));
    }
    private void label(int a, String n) throws Exception {
        currentProgram.getSymbolTable().createLabel(toAddr(a), n, SourceType.USER_DEFINED);
    }
    public void run() throws Exception {
        // MAME konami/shaolins.cpp memory map (references/mame-shaolins-hardware.md)
        block("IO", 0x0000, 0x2001, false);
        block("RAM", 0x2800, 0x1800, false);
        block("EXTROM", 0x4000, 0x2000, false);
        Object[][] io = {
            {0x0000,"IO_CTRL"},{0x0100,"IO_WATCHDOG"},{0x0200,"IO_SCANLINE"},
            {0x0300,"IO_SN1_STROBE"},{0x0400,"IO_SN2_STROBE"},{0x0500,"IO_DSW2"},
            {0x0600,"IO_DSW3"},{0x0700,"IO_SYSTEM"},{0x0701,"IO_P1"},{0x0702,"IO_P2"},
            {0x0703,"IO_DSW1"},{0x0800,"IO_SN1_DATA"},{0x1000,"IO_SN2_DATA"},
            {0x1800,"IO_PALBANK"},{0x2000,"IO_SCROLL"},
            {0x2800,"SPRITERAM0"},{0x3000,"SPRITERAM1"},{0x3800,"COLORRAM"},{0x3c00,"VIDEORAM"}};
        for (Object[] e : io) label((Integer) e[0], (String) e[1]);

        String[] vec = {"SWI3","SWI2","FIRQ","IRQ","SWI","NMI","RESET"};
        for (int i = 0; i < vec.length; i++) {
            Address va = toAddr(0xfff2 + 2 * i);
            clearListing(va, va.add(1));
            createData(va, new PointerDataType());
            label(0xfff2 + 2 * i, "VEC_" + vec[i]);
        }
        createData(toAddr(0xfff0), new WordDataType());
        String[][] entries = {{"b853","RESET"},{"620d","IRQ_HANDLER"},{"a75c","NMI_HANDLER"}};
        for (String[] e : entries) {
            Address a = toAddr(Integer.parseInt(e[0], 16));
            currentProgram.getSymbolTable().addExternalEntryPoint(a);
            label((int) a.getOffset(), e[1]);
            disassemble(a);
            createFunction(a, e[1]);
        }
    }
}
