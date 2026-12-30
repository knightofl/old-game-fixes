// Decode one instruction at each 8-byte slot of the loaded image and print "opcode|length|text".
import ghidra.app.script.GhidraScript;
import ghidra.app.util.PseudoDisassembler;
import ghidra.app.util.PseudoInstruction;
import ghidra.program.model.address.Address;

public class OpcodeDump extends GhidraScript {
    @Override
    public void run() throws Exception {
        PseudoDisassembler dis = new PseudoDisassembler(currentProgram);
        for (int op = 0; op < 256; op++) {
            Address a = toAddr(0x4000 + op * 8);
            String line;
            try {
                PseudoInstruction i = dis.disassemble(a);
                line = i == null ? "-" : i.getLength() + "|" + i.toString();
            }
            catch (Exception e) {
                line = "-";
            }
            println(String.format("OPD|%02X|%s", op, line));
        }
    }
}
