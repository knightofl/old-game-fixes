// Read-only: trial-decode undefined ROM and print plausible unreached code. Args: <data-read file> <table map> <out>
import ghidra.app.script.GhidraScript;
import ghidra.app.util.PseudoDisassembler;
import ghidra.program.model.address.*;
import ghidra.program.model.listing.*;
import ghidra.program.model.mem.*;
import java.io.*;
import java.nio.file.*;
import java.util.*;

public class ProbeCT extends GhidraScript {
	Set<String> data = new HashSet<>();
	String fmt(Address a) {
		String n = a.getAddressSpace().getName();
		return (n.startsWith("bank") ? "b" + n.substring(4) + ":" : "") + String.format("%04X", a.getOffset());
	}
	Address target(Instruction i, Address at) {
		String t = i.toString(); int s = t.lastIndexOf(' ');
		String m = i.getMnemonicString();
		if (!(m.equals("JSR") || m.equals("JMP") || m.equals("BSR") || m.equals("LBSR") || m.startsWith("B") && !m.startsWith("BIT") || m.startsWith("LB"))) return null;
		String op = t.substring(s + 1);
		if (!op.matches("0x[0-9a-f]{1,4}")) return null;
		int off = Integer.parseInt(op.substring(2), 16);
		if (off >= 0x6000 && off < 0x8000 && at.getAddressSpace().isOverlaySpace()) return at.getAddressSpace().getAddress(off);
		return toAddr(off);
	}
	@Override
	public void run() throws Exception {
		String[] g = getScriptArgs();
		data.addAll(Files.readAllLines(Path.of(g[0])));
		for (String l : Files.readAllLines(Path.of(g[1]))) {
			String[] p = l.replaceAll("#.*", "").trim().split("\\s+");
			if (!p[0].equals("table")) continue;
			int c = p[1].indexOf(':'), a = Integer.parseInt(p[1].substring(c + 1), 16);
			for (int i = 0; i < 2 * Integer.parseInt(p[2]); i++) data.add(p[1].substring(0, c + 1) + String.format("%04X", a + i));
		}
		PseudoDisassembler pd = new PseudoDisassembler(currentProgram);
		Listing l = currentProgram.getListing();
		try (PrintWriter w = new PrintWriter(g[2])) {
			for (MemoryBlock b : currentProgram.getMemory().getBlocks()) {
				if (!b.isInitialized()) continue;
				Set<Address> used = new HashSet<>();
				for (Address p = b.getStart(); p != null && p.compareTo(b.getEnd()) < 0; p = p.next()) {
					if (used.contains(p) || l.getInstructionContaining(p) != null || data.contains(fmt(p))) continue;
					TreeMap<Address, Instruction> got = new TreeMap<>();
					Set<Address> bytes = new HashSet<>();
					Deque<Address> todo = new ArrayDeque<>(List.of(p));
					boolean ok = true; int links = 0;
					while (ok && !todo.isEmpty() && got.size() < 2000) {
						Address a = todo.pop();
						if (got.containsKey(a)) continue;
						if (l.getInstructionAt(a) != null) { links++; continue; }
						if (l.getInstructionContaining(a) != null || bytes.contains(a) || !b.contains(a)) { ok = false; break; }
						Instruction i = null;
						try { i = pd.disassemble(a); } catch (Exception e) { }
						if (i == null) { ok = false; break; }
						for (int k = 0; k < i.getLength(); k++) {
							Address x = a.add(k);
							if (data.contains(fmt(x)) || l.getInstructionContaining(x) != null || !bytes.add(x)) ok = false;
						}
						got.put(a, i);
						Address t = target(i, a);
						String m = i.getMnemonicString();
						if (t != null) {
							if (l.getInstructionAt(t) != null) links++;
							else if (b.contains(t)) todo.push(t);
							else if (t.getOffset() < 0x6000) ok = false;
						}
						boolean end = m.equals("RTS") || m.equals("RTI") || m.equals("JMP") || m.equals("BRA") || m.equals("LBRA") || m.startsWith("PUL") && i.toString().contains("PC");
						if (m.equals("SWI") || m.equals("SWI2") || m.equals("SWI3") || m.equals("BRN") || m.equals("SYNC") || m.equals("CWAI") || m.equals("NOP")) ok = false;
						if (!end) { if (a.add(i.getLength() - 1).equals(b.getEnd())) ok = false; else todo.push(a.add(i.getLength())); }
					}
					if (!ok || got.size() < 3 || links == 0 && got.size() < 8) continue;
					StringBuilder s = new StringBuilder(); int n = 0;
					for (Instruction i : got.values()) if (n++ < 12) s.append(i).append(" | ");
					w.println(fmt(p) + "\tn=" + got.size() + "\tbytes=" + bytes.size() + "\tlinks=" + links + "\t" + s);
					used.addAll(bytes);
				}
			}
		}
		println("CT probe done");
	}
}
