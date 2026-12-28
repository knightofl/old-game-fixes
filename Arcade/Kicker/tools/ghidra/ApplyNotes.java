// Write names and comments from analysis/notes/*.notes into the program database.
// args: notes directory
// @category Kicker
import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.Address;
import ghidra.program.model.listing.CommentType;
import ghidra.program.model.listing.Function;
import ghidra.program.model.symbol.*;
import java.io.File;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.util.*;

public class ApplyNotes extends GhidraScript {
    public void run() throws Exception {
        File[] files = new File(getScriptArgs()[0]).listFiles((d, n) -> n.endsWith(".notes"));
        Arrays.sort(files);
        Map<Address, String> plates = new TreeMap<>();
        int names = 0, comments = 0, failed = 0;
        for (File f : files) {
            for (String line : Files.readAllLines(f.toPath(), StandardCharsets.UTF_8)) {
                if (line.isBlank() || line.startsWith("#")) continue;
                String[] p = line.split("\\s+", 3);
                if (p.length < 2) continue;
                String text = p.length > 2 ? p[2] : "";
                try {
                    Address at = toAddr(Integer.parseInt(p[1], 16));
                    switch (p[0]) {
                        case "L", "R" -> {
                            String name = text.split("\\s+")[0];
                            Function fn = getFunctionAt(at);
                            if (fn != null) fn.setName(name, SourceType.USER_DEFINED);
                            else currentProgram.getSymbolTable()
                                    .createLabel(at, name, SourceType.USER_DEFINED).setPrimary();
                            names++;
                        }
                        case "H" -> plates.merge(at, text, (a, b) -> a + "\n" + b);
                        case "C" -> {
                            currentProgram.getListing().setComment(at, CommentType.EOL, text);
                            comments++;
                        }
                        default -> { }
                    }
                } catch (Exception e) {
                    println("FAILED " + f.getName() + ": " + line + " : " + e.getMessage());
                    failed++;
                }
            }
        }
        for (Map.Entry<Address, String> e : plates.entrySet())
            currentProgram.getListing().setComment(e.getKey(), CommentType.PLATE, e.getValue());
        println("NOTES names=" + names + " comments=" + comments + " plates=" + plates.size()
            + " failed=" + failed);
    }
}
