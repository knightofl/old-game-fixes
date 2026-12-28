// Read-only coverage report. Args: <output dir>
import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.*;
import ghidra.program.model.listing.*;
import ghidra.program.model.mem.*;
import ghidra.program.model.symbol.*;
import java.io.*;
import java.util.*;

public class ReportDD extends GhidraScript {
	@Override
	public void run() throws Exception {
		Listing l = currentProgram.getListing();
		File out = new File(getScriptArgs()[0], currentProgram.getName().replace(".bin", ""));
		out.mkdirs();
		println("DD language " + currentProgram.getLanguageID());
		for (MemoryBlock b : currentProgram.getMemory().getBlocks()) {
			if (!b.isInitialized()) continue;
			long code = 0, data = 0;
			AddressSet s = new AddressSet(b.getStart(), b.getEnd());
			for (Instruction i : l.getInstructions(s, true)) code += i.getLength();
			for (Data d : l.getDefinedData(s, true)) data += d.getLength();
			int fn = 0;
			for (Function f : l.getFunctions(s, true)) fn++;
			println(String.format("DD block %-10s size %5d code %5d data %5d undefined %5d functions %d",
				b.getName(), b.getSize(), code, data, b.getSize() - code - data, fn));
		}
		try (PrintWriter w = new PrintWriter(new File(out, "functions.tsv"))) {
			w.println("address\tname\tbytes\tcallers");
			for (Function f : l.getFunctions(true)) {
				w.println(f.getEntryPoint() + "\t" + f.getName() + "\t" + f.getBody().getNumAddresses() +
					"\t" + f.getCallingFunctions(monitor).size());
			}
		}
		int bad = 0;
		try (PrintWriter w = new PrintWriter(new File(out, "errors.tsv"))) {
			Iterator<Bookmark> it = currentProgram.getBookmarkManager().getBookmarksIterator(BookmarkType.ERROR);
			while (it.hasNext()) {
				Bookmark b = it.next();
				w.println(b.getAddress() + "\t" + b.getCategory() + "\t" + b.getComment());
				bad++;
			}
		}
		int banked = 0, indirect = 0;
		try (PrintWriter w = new PrintWriter(new File(out, "unresolved_flow.tsv"));
				PrintWriter ls = new PrintWriter(new File(out, "listing.txt"))) {
			for (Instruction i : l.getInstructions(true)) {
				Function f = l.getFunctionAt(i.getMinAddress());
				if (f != null) ls.println("\n; ---- " + f.getName());
				StringBuilder hex = new StringBuilder();
				for (byte x : i.getBytes()) hex.append(String.format("%02X", x));
				ls.println(String.format("%-14s %-10s %s", i.getMinAddress(), hex, i));
				FlowType t = i.getFlowType();
				// This SLEIGH spec flags direct extended JSR/JMP as computed; keep only targetless flow,
				// and skip PULS/PULU ..PC, which are returns.
				if (t.isComputed() && i.getFlows().length == 0 && !i.getMnemonicString().startsWith("PUL")) {
					indirect++;
					w.println(i.getMinAddress() + "\tindirect\t" + i);
				}
				for (Address a : i.getFlows()) {
					if (!a.getAddressSpace().isOverlaySpace() && a.getOffset() >= 0x4000 && a.getOffset() < 0x8000) {
						banked++;
						w.println(i.getMinAddress() + "\tbank_window\t" + i);
					}
				}
			}
		}
		println("DD errors " + bad + " bank_window_flows " + banked + " indirect_flows " + indirect);
	}
}
