// Labels, header and line comments of analysis/notes for the saved program. Arg: TSV of tools/ghidra_names.py (kind L/R/H/C, address, text)
import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.*;
import ghidra.program.model.listing.*;
import ghidra.program.model.symbol.*;
import java.nio.file.*;
import java.util.*;

public class NamesDD extends GhidraScript {
	@Override
	public void run() throws Exception {
		int n = 0, bad = 0;
		for (String l : Files.readAllLines(Path.of(getScriptArgs()[0]))) {
			String[] f = l.split("\t", 3); String s = f[1]; int c = s.indexOf(':');
			int off = Integer.parseInt(s.substring(c + 1), 16);
			Address a = c < 0 ? toAddr(off) : currentProgram.getAddressFactory().getAddressSpace("bank" + s.substring(1, c)).getAddress(off);
			try {
				if (f[0].equals("L") || f[0].equals("R")) createLabel(a, f[2], true, SourceType.USER_DEFINED);
				else currentProgram.getListing().setComment(a, f[0].equals("H") ? CommentType.PLATE : CommentType.EOL, f[2].replace("\\n", "\n"));
				n++;
			}
			catch (Exception e) { if (bad++ < 5) println("DD NAME " + l + " " + e.getMessage()); }
		}
		println("DD names and comments " + n + " failed " + bad);
	}
}
