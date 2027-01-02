// Deterministic disassembly from explicit seeds. Args: <seed file> <map file> <dump dir>
// Addresses are ADDR or bN:ADDR. seed file: one address per line (executed in MAME).
// map file: code A | table A COUNT STRIDE [bN] | clear A LEN | flow SRC bN (bank used by SRC's jump into 6000-7FFF)
import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.*;
import ghidra.program.model.lang.Register;
import ghidra.program.model.listing.*;
import ghidra.program.model.symbol.*;
import java.io.*;
import java.math.BigInteger;
import java.nio.file.*;
import java.util.*;

public class DisasmCT extends GhidraScript {
	Address at(String s) {
		int c = s.indexOf(':');
		int off = Integer.parseInt(s.substring(c + 1), 16);
		return c < 0 ? toAddr(off) : inBank(s.substring(1, c), off);
	}

	Address inBank(String b, int off) {
		if (off < 0x6000 || off >= 0x8000) return toAddr(off);
		return currentProgram.getAddressFactory().getAddressSpace("bank" + b).getAddress(off);
	}

	Set<Address> no = new HashSet<>();   // table entries that point at data
	void code(Address a, String why) throws Exception {
		if (no.contains(a)) return;
		if (getInstructionAt(a) != null) return;
		if (getInstructionContaining(a) != null) { println("CT OVERLAP " + a + " " + why); return; }
		if (getDataContaining(a) != null) clearListing(a);
		if (!disassemble(a)) println("CT FAILED " + a + " " + why);
	}

	/** Constant target of an extended JSR/JMP, which this SLEIGH spec reports as computed; null otherwise. */
	Address direct(Instruction i) {
		String m = i.getMnemonicString(), t = i.toString();
		if (!m.equals("JSR") && !m.equals("JMP")) return null;
		String op = t.substring(4).trim();
		if (!op.matches("0x[0-9a-f]{1,4}")) return null;
		int off = Integer.parseInt(op.substring(2), 16);
		String sp = i.getAddress().getAddressSpace().getName();
		if (off >= 0x6000 && off < 0x8000 && sp.startsWith("bank")) return inBank(sp.substring(4), off);
		return toAddr(off);
	}

	void follow() throws Exception {
		for (boolean again = true; again;) {
			again = false;
			List<Instruction> all = new ArrayList<>();
			for (Instruction i : currentProgram.getListing().getInstructions(true)) all.add(i);
			for (Instruction i : all) {
				Address t = direct(i);
				if (t == null || !currentProgram.getMemory().contains(t) || !currentProgram.getMemory().getBlock(t).isInitialized()) continue;
				if (getInstructionAt(t) == null && done.add(t)) { code(t, "from " + i.getAddress()); again = true; }
				if (i.getFlows().length == 0) i.addOperandReference(0, t, i.getFlowType(), SourceType.USER_DEFINED);
			}
		}
	}
	Set<Address> done = new HashSet<>();

	String fmt(Address a) {
		String n = a.getAddressSpace().getName();
		return (n.startsWith("bank") ? "b" + n.substring(4) + ":" : "") + String.format("%04X", a.getOffset());
	}

	@Override
	public void run() throws Exception {
		String[] g = getScriptArgs();
		Register dp = currentProgram.getLanguage().getRegister("DP");
		if (dp != null) {
			for (var b : currentProgram.getMemory().getBlocks())
				if (b.isInitialized()) currentProgram.getProgramContext().setValue(dp, b.getStart(), b.getEnd(), BigInteger.valueOf(currentProgram.getLanguageID().toString().startsWith("H6309") ? 0x10 : 0x60));
			if (currentProgram.getLanguageID().toString().startsWith("H6309")) {
				currentProgram.getProgramContext().setValue(dp, toAddr(0x8000), toAddr(0x800b), BigInteger.ZERO);
				currentProgram.getProgramContext().setValue(dp, inBank("0", 0x6111), inBank("0", 0x616f), BigInteger.ZERO);
			}
		}
		Listing l = currentProgram.getListing();
		List<String> map = Files.exists(Path.of(g[1])) ? Files.readAllLines(Path.of(g[1])) : List.of();
		List<String[]> later = new ArrayList<>();
		for (String line : map) {
			String[] p = line.replaceAll("#.*", "").trim().split("\\s+");
			if (p[0].isEmpty()) continue;
			if (p[0].equals("nocode")) { no.add(at(p[1])); continue; }
			if (p[0].equals("clear")) clearListing(at(p[1]), at(p[1]).add(Integer.parseInt(p[2], 16) - 1));
			else later.add(p);
		}
		for (String s : Files.readAllLines(Path.of(g[0]))) if (!s.isBlank()) code(at(s.trim()), "seed");
		follow();
		for (int pass = 0; pass < 6; pass++) { for (String[] p : later) {
			Address a = at(p[1]);
			String bank = p[1].startsWith("b") ? p[1].substring(1, 2) : null;
			switch (p[0]) {
				case "code" -> code(a, "map");
				case "table" -> {
					if (p.length > 4) bank = p[4].substring(1);
					for (int i = 0; i < Integer.parseInt(p[2]); i++) {
						Address e = a.add((long) i * Integer.parseInt(p[3]));
						int t = getShort(e) & 0xffff;
						if (t >= 0x6000 && t < 0x8000 && bank == null) { println("CT NOBANK " + e); continue; }
						code(bank == null ? toAddr(t) : inBank(bank, t), "table " + e);
					}
				}
				case "flow" -> {
					Instruction i = getInstructionAt(a);
					if (i == null) { if (pass == 5) println("CT NOFLOW " + a); continue; }
					Address d = direct(i);
					if (d == null && i.getFlows().length > 0) d = i.getFlows()[0];
					if (d == null) { println("CT NOFLOW target " + a); continue; }
					Address t = inBank(p[2].substring(1), (int) d.getOffset());
					code(t, "flow " + a);
					if (done.add(a)) i.addOperandReference(0, t, i.getFlowType(), SourceType.USER_DEFINED);
				}
				default -> println("CT UNKNOWN " + String.join(" ", p));
			}
		}
		follow(); }
		int n = 0;
		try (PrintWriter w = new PrintWriter(g[2] + "/insns.tsv")) {
			for (Instruction i : l.getInstructions(true)) {
				StringBuilder b = new StringBuilder(), f = new StringBuilder();
				for (byte x : i.getBytes()) b.append(String.format("%02x", x & 255));
				TreeSet<String> fl = new TreeSet<>();
				for (Address x : i.getFlows()) fl.add(fmt(x));
				Address dt = direct(i);
				if (dt != null && fl.isEmpty()) fl.add(fmt(dt));
				for (String x : fl) f.append(x).append(',');
				w.println(fmt(i.getAddress()) + "\t" + b + "\t" + i + "\t" + i.getFlowType() + "\t" + f + "\t" +
					(i.getFallThrough() == null ? "" : fmt(i.getFallThrough())));
				n++;
			}
		}
		int bad = 0;
		try (PrintWriter w = new PrintWriter(g[2] + "/bad.tsv")) {
			var it = currentProgram.getBookmarkManager().getBookmarksIterator("Error");
			while (it.hasNext()) { Bookmark m = it.next(); w.println(fmt(m.getAddress()) + "\t" + m.getCategory() + "\t" + m.getComment()); bad++; }
		}
		println("CT instructions " + n + " errors " + bad);
	}
}
