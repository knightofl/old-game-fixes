// 저장된 프로그램을 모델·원본 ROM과 대조한다. 인자: 원본ROM 모델JSON 디컴파일출력(없으면 -)
//@category Hinotori
import java.io.*;
import java.nio.charset.StandardCharsets;
import java.nio.file.*;
import java.util.*;
import com.google.gson.*;
import ghidra.app.decompiler.*;
import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.*;
import ghidra.program.model.listing.*;
import ghidra.program.model.mem.*;
import ghidra.program.model.symbol.*;

public class VerifyHinotori extends GhidraScript {
    List<String> bad = new ArrayList<>();

    Address at(JsonArray a, int i) {
        String sp = a.get(i).getAsString();
        AddressFactory f = currentProgram.getAddressFactory();
        return (sp.isEmpty() ? f.getDefaultAddressSpace() : f.getAddressSpace(sp)).getAddress(a.get(i + 1).getAsLong());
    }

    void check(String what, int n, int before) {
        println(String.format("%-22s %6d개, 불일치 %d", what, n, bad.size() - before));
    }

    public void run() throws Exception {
        String[] args = getScriptArgs();
        byte[] rom = Files.readAllBytes(Path.of(args[0]));
        JsonObject m = JsonParser.parseString(Files.readString(Path.of(args[1]), StandardCharsets.UTF_8)).getAsJsonObject();
        Listing ls = currentProgram.getListing();
        SymbolTable st = currentProgram.getSymbolTable();
        ReferenceManager rm = currentProgram.getReferenceManager();
        int b0 = 0;
        for (int n = 0; n < 16; n++) {
            MemoryBlock b = currentProgram.getMemory().getBlock(String.format("BANK%02d", n));
            byte[] x = new byte[0x2000];
            b.getBytes(b.getStart(), x);
            if (!Arrays.equals(x, Arrays.copyOfRange(rom, n * 0x2000, n * 0x2000 + 0x2000))) bad.add("bytes " + n);
        }
        check("뱅크 바이트", 16, b0); b0 = bad.size();
        Set<Address> code = new HashSet<>();
        for (JsonElement e : m.getAsJsonArray("code")) {
            JsonArray a = e.getAsJsonArray();
            Instruction i = ls.getInstructionAt(at(a, 0));
            code.add(at(a, 0));
            if (i == null || i.getLength() != a.get(2).getAsInt()) bad.add("code " + at(a, 0) + " " + i);
        }
        for (Instruction i : ls.getInstructions(true)) if (!code.contains(i.getAddress())) bad.add("extra " + i.getAddress());
        check("명령", code.size(), b0); b0 = bad.size();
        for (JsonElement e : m.getAsJsonArray("names")) {
            JsonArray a = e.getAsJsonArray();
            Symbol s = st.getPrimarySymbol(at(a, 0));
            if (s == null || !s.getName().equals(a.get(2).getAsString())) bad.add("name " + at(a, 0) + " " + s + " " + a.get(2));
        }
        check("이름", m.getAsJsonArray("names").size(), b0); b0 = bad.size();
        for (JsonElement e : m.getAsJsonArray("ram")) {
            JsonArray a = e.getAsJsonArray();
            if (st.getSymbol(a.get(2).getAsString(), at(a, 0), currentProgram.getGlobalNamespace()) == null) bad.add("ram " + a.get(2));
        }
        check("RAM·BIOS 이름", m.getAsJsonArray("ram").size(), b0); b0 = bad.size();
        for (JsonElement e : m.getAsJsonArray("comments")) {
            JsonArray a = e.getAsJsonArray();
            if (!a.get(2).getAsString().equals(ls.getComment(CommentType.EOL, at(a, 0)))) bad.add("eol " + at(a, 0));
        }
        check("줄 주석", m.getAsJsonArray("comments").size(), b0); b0 = bad.size();
        for (JsonElement e : m.getAsJsonArray("plates")) {
            JsonArray a = e.getAsJsonArray();
            String t = a.get(2).getAsString();
            if (!t.equals(ls.getComment(CommentType.PLATE, at(a, 0))) && !t.equals(ls.getComment(CommentType.PRE, at(a, 0)))) bad.add("plate " + at(a, 0));
        }
        check("머리말", m.getAsJsonArray("plates").size(), b0); b0 = bad.size();
        for (JsonElement e : m.getAsJsonArray("functions")) {
            JsonArray a = e.getAsJsonArray();
            AddressSet body = new AddressSet();
            for (JsonElement c : a.get(2).getAsJsonArray()) {
                Address x = at(c.getAsJsonArray(), 0);
                body.add(x, x.add(c.getAsJsonArray().get(2).getAsInt() - 1));
            }
            Function f = getFunctionAt(at(a, 0));
            if (f == null || !f.getBody().hasSameAddresses(body)) bad.add("func " + at(a, 0) + " " + f);
        }
        int own = 0;
        for (Function f : currentProgram.getFunctionManager().getFunctions(true))
            if (currentProgram.getMemory().getBlock(f.getEntryPoint()).isInitialized()) own++;
        if (own != m.getAsJsonArray("functions").size()) bad.add("func count " + own);
        check("함수와 범위", m.getAsJsonArray("functions").size(), b0); b0 = bad.size();
        for (JsonElement e : m.getAsJsonArray("refs")) {
            JsonArray a = e.getAsJsonArray();
            Address to = at(a, 4).add(a.get(6).getAsLong());
            boolean hit = false;
            for (Reference r : rm.getReferencesFrom(at(a, 0), a.get(2).getAsInt())) hit |= r.getToAddress().equals(to) && r.isPrimary();
            if (!hit) bad.add("ref " + at(a, 0) + " -> " + to);
        }
        check("지정한 참조", m.getAsJsonArray("refs").size(), b0); b0 = bad.size();
        // 모든 분기 대상이 명령의 시작인지 (BIOS·RAM·동반 카트리지는 내용이 없어 제외)
        int flows = 0;
        for (Instruction i : ls.getInstructions(true)) for (Reference r : i.getReferencesFrom()) {
            if (!r.getReferenceType().isFlow() || r.getReferenceType().isIndirect()) continue;
            flows++;
            MemoryBlock b = currentProgram.getMemory().getBlock(r.getToAddress());
            if (b != null && !b.isInitialized()) continue;
            if (ls.getInstructionAt(r.getToAddress()) == null) bad.add("flow " + i.getAddress() + " " + i + " -> " + r.getToAddress());
        }
        check("분기 대상", flows, b0); b0 = bad.size();
        if (!args[2].equals("-")) {
            DecompInterface d = new DecompInterface();
            d.openProgram(currentProgram);
            int n = 0, warn = 0;
            try (PrintWriter w = new PrintWriter(args[2], StandardCharsets.UTF_8)) {
                for (Function f : currentProgram.getFunctionManager().getFunctions(true)) {
                    if (!currentProgram.getMemory().getBlock(f.getEntryPoint()).isInitialized()) continue;
                    DecompileResults r = d.decompileFunction(f, 60, monitor);
                    n++;
                    if (!r.decompileCompleted()) { bad.add("decomp " + f.getEntryPoint() + " " + r.getErrorMessage()); continue; }
                    String c = r.getDecompiledFunction().getC();
                    if (c.contains("Bad instruction") || c.contains("halt_baddata")) { warn++; w.println("@@BAD"); }
                    w.println("// " + f.getEntryPoint() + "\n" + c);
                }
            }
            check("디컴파일", n, b0);
            println("잘못된 명령 경고가 있는 함수 " + warn);
        }
        println("전체 불일치 " + bad.size());
        for (String s : bad.subList(0, Math.min(40, bad.size()))) println("  " + s);
    }
}
