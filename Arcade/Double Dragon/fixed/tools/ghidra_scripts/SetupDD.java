// Pre-analysis setup: memory map, bank overlays, vectors. Args: <main|sound> <regions dir>
// Hardware map source: references/mame_ddragon.cpp (base_map, ddragon_main_map, ddragon_sound_map)
import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.*;
import ghidra.program.model.data.PointerDataType;
import ghidra.program.model.mem.*;
import ghidra.program.model.symbol.SourceType;
import java.io.*;

public class SetupDD extends GhidraScript {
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
				println("DD vector " + names[i] + " -> " + Integer.toHexString(target) + " skipped");
				continue;
			}
			Address t = toAddr(target);
			addEntryPoint(t);
			disassemble(t);
			if (getFunctionAt(t) == null) {
				createFunction(t, "isr_" + names[i]);
			}
			println("DD vector " + names[i] + " -> " + t);
		}
	}

	@Override
	public void run() throws Exception {
		String cpu = getScriptArgs()[0];
		File dir = new File(getScriptArgs()[1]);
		mem = currentProgram.getMemory();
		MemoryBlock rom = mem.getBlock(toAddr(cpu.equals("sub") ? 0xc000 : 0x8000));
		rom.setName("rom_fixed");
		rom.setPermissions(true, false, true);
		if (cpu.equals("main")) {
			ram("work_ram", 0x0000, 0x1000, false);
			ram("palette", 0x1000, 0x400, false);
			ram("fg_vram", 0x1800, 0x800, false);
			ram("com_ram", 0x2000, 0x200, true);
			ram("sprite_ram", 0x2800, 0x800, false);
			ram("bg_vram", 0x3000, 0x800, false);
			ram("io", 0x3800, 0x10, true);
			String[] io = { "IO_P1", "IO_P2", "IO_EXTRA", "IO_DSW0", "IO_DSW1", null, null, null,
				"IO_BANKSWITCH", "IO_SCROLLX_LO", "IO_SCROLLY_LO", "IO_IRQACK_0", "IO_IRQACK_1",
				"IO_IRQACK_2", "IO_IRQACK_3", "IO_IRQACK_4" };
			for (int i = 0; i < io.length; i++) {
				if (io[i] != null) name(0x3800 + i, io[i]);
			}
			// Banks 6 and 7 are unpopulated (0xff fill in the MAME region)
			for (int b = 0; b < 6; b++) {
				try (InputStream in = new FileInputStream(new File(dir, "main_bank" + b + "_4000.bin"))) {
					MemoryBlock blk = mem.createInitializedBlock("bank" + b, toAddr(0x4000), in, 0x4000,
						monitor, true);
					blk.setPermissions(true, false, true);
				}
			}
		}
		else if (cpu.equals("sub")) {
			ram("io", 0x0000, 0x28, true);
			ram("internal_ram", 0x0040, 0x100, false);
			ram("com_ram", 0x8000, 0x200, true);
			return;
		}
		else {
			ram("work_ram", 0x0000, 0x1000, false);
			ram("io_latch", 0x1000, 1, true);
			ram("io_adpcm_st", 0x1800, 1, true);
			ram("io_ym2151", 0x2800, 2, true);
			ram("io_adpcm", 0x3800, 8, true);
			name(0x1000, "IO_SOUNDLATCH");
			name(0x1800, "IO_ADPCM_STATUS");
			name(0x2800, "IO_YM2151_ADDR");
			name(0x2801, "IO_YM2151_DATA");
			String[] r = { "START", "END", "POS", "STOP" };
			for (int i = 0; i < 8; i++) name(0x3800 + i, "IO_ADPCM" + (i & 1) + "_" + r[i >> 1]);
		}
		vectors(new String[] { "RESERVED", "SWI3", "SWI2", "FIRQ", "IRQ", "SWI", "NMI", "RESET" });
	}
}
