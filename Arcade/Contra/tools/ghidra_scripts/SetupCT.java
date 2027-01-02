// Pre-analysis setup: memory map, bank overlays, vectors. Args: <main|sound> <regions dir>
// Hardware map source: references/mame_contra.cpp (main_map, sound_map)
import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.*;
import ghidra.program.model.data.PointerDataType;
import ghidra.program.model.mem.*;
import ghidra.program.model.symbol.SourceType;
import java.io.*;

public class SetupCT extends GhidraScript {
	Memory mem;

	void ram(String name, int start, int len, boolean io) throws Exception {
		MemoryBlock b = mem.createUninitializedBlock(name, toAddr(start), len, false);
		b.setPermissions(true, true, false);
		b.setVolatile(io);
	}

	void name(int a, String n) throws Exception {
		createLabel(toAddr(a), n, true, SourceType.USER_DEFINED);
	}

	void vectors(String[] names) throws Exception {
		for (int i = 0; i < 8; i++) {
			Address slot = toAddr(0xfff0 + 2 * i);
			int target = mem.getShort(slot) & 0xffff;
			clearListing(slot, slot.add(1));
			createData(slot, new PointerDataType());
			name(0xfff0 + 2 * i, "vec_" + names[i]);
			if (target < 0x8000 || target >= 0xfff0) {
				println("CT vector " + names[i] + " -> " + Integer.toHexString(target) + " skipped");
				continue;
			}
			Address t = toAddr(target);
			addEntryPoint(t);
			disassemble(t);
			if (getFunctionAt(t) == null) {
				createFunction(t, "isr_" + names[i]);
			}
			println("CT vector " + names[i] + " -> " + t);
		}
	}

	@Override
	public void run() throws Exception {
		String cpu = getScriptArgs()[0];
		File dir = new File(getScriptArgs()[1]);
		mem = currentProgram.getMemory();
		MemoryBlock rom = mem.getBlock(toAddr(0x8000));
		rom.setName("rom_fixed");
		rom.setPermissions(true, false, true);
		if (cpu.equals("main")) {
			ram("io_k1", 0x0000, 8, true); ram("io_math", 0x0008, 8, true); ram("io", 0x0010, 0x10, true);
			ram("k1_scroll", 0x0020, 0x40, false); ram("io_k2", 0x0060, 8, true); ram("k2_scroll", 0x0080, 0x40, false);
			ram("palette", 0x0c00, 0x100, false); ram("work_ram", 0x1000, 0x1000, false);
			ram("k1_vram", 0x2000, 0x1000, false); ram("k1_sprites", 0x3000, 0x1000, false);
			ram("k2_vram", 0x4000, 0x800, false); ram("k2_work", 0x4800, 0x800, false); ram("k2_sprites", 0x5000, 0x1000, false);
			for (int b = 0; b < 12; b++) {
				String h = Integer.toHexString(b).toUpperCase();
				try (InputStream in = new FileInputStream(new File(dir, "main_bank" + h + "_6000.bin"))) {
					MemoryBlock blk = mem.createInitializedBlock("bank" + h, toAddr(0x6000), in, 0x2000,
						monitor, true);
					blk.setPermissions(true, false, true);
				}
			}
		}
		else {
			ram("io_latch", 0x0000, 1, true); ram("io_ym2151", 0x2000, 2, true); ram("io_irqack", 0x4000, 1, true); ram("work_ram", 0x6000, 0x800, false);
		}
		vectors(new String[] { "RESERVED", "SWI3", "SWI2", "FIRQ", "IRQ", "SWI", "NMI", "RESET" });
	}
}
