// 모델 JSON(make_model.py)과 원본 ROM으로 Ghidra 프로그램을 만들어 프로젝트에 저장한다.
// 인자: 원본ROM 모델JSON 내보낼GZF
//@category Hinotori
import java.io.*;
import java.nio.charset.StandardCharsets;
import java.nio.file.*;
import java.security.MessageDigest;
import java.util.*;
import com.google.gson.*;
import ghidra.app.script.GhidraScript;
import ghidra.app.util.exporter.GzfExporter;
import ghidra.program.database.ProgramDB;
import ghidra.program.database.mem.FileBytes;
import ghidra.program.disassemble.Disassembler;
import ghidra.program.model.address.*;
import ghidra.program.model.data.*;
import ghidra.program.model.lang.*;
import ghidra.program.model.listing.*;
import ghidra.program.model.mem.*;
import ghidra.program.model.symbol.*;
import ghidra.program.util.DefaultLanguageService;

public class ImportHinotori extends GhidraScript {
    Program p;

    Address at(JsonArray a, int i) {
        String sp = a.get(i).getAsString();
        AddressSpace s = sp.isEmpty() ? p.getAddressFactory().getDefaultAddressSpace()
                                      : p.getAddressFactory().getAddressSpace(sp);
        return s.getAddress(a.get(i + 1).getAsLong());
    }

    static String hex(String alg, byte[] b) throws Exception {
        return HexFormat.of().formatHex(MessageDigest.getInstance(alg).digest(b));
    }

    public void run() throws Exception {
        String[] args = getScriptArgs();
        byte[] rom = Files.readAllBytes(Path.of(args[0]));
        JsonObject m = JsonParser.parseString(Files.readString(Path.of(args[1]), StandardCharsets.UTF_8)).getAsJsonObject();
        Language lang = DefaultLanguageService.getLanguageService().getLanguage(new LanguageID("z80:LE:16:default"));
        p = new ProgramDB("hinotori", lang, lang.getDefaultCompilerSpec(), this);
        int tx = p.startTransaction("import");
        boolean ok = false;
        try {
            build(rom, m, args[0]);
            ok = true;
        }
        finally {
            p.endTransaction(tx, ok);
        }
        state.getProject().getProjectData().getRootFolder().createFile("hinotori", p, monitor);
        File gzf = new File(args[2]);
        gzf.delete();
        if (!new GzfExporter().export(gzf, p, null, monitor)) throw new IOException("gzf");
        println("SAVED " + p.getDomainFile().getPathname() + " changed=" + p.isChanged() + " gzf=" + gzf.length());
        p.release(this);
    }

    void build(byte[] rom, JsonObject m, String path) throws Exception {
        Memory mem = p.getMemory();
        Listing ls = p.getListing();
        SymbolTable st = p.getSymbolTable();
        ReferenceManager rm = p.getReferenceManager();
        AddressSpace ram = p.getAddressFactory().getDefaultAddressSpace();
        p.setExecutableFormat("Raw Binary");
        p.setExecutablePath(new File(path).getName());
        p.setExecutableMD5(hex("MD5", rom));
        p.setExecutableSHA256(hex("SHA-256", rom));

        // 메모리: 뱅크 0-3은 기본 공간(게임의 기본 배치), 4-15는 오버레이
        FileBytes fb = mem.createFileBytes("Hinotori - Houou Hen (Japan).rom", 0, rom.length, new ByteArrayInputStream(rom), monitor);
        block(mem.createUninitializedBlock("BIOS", ram.getAddress(0), 0x4000, false), false, true, "MSX BIOS (내용 없음, 이름만)");
        for (int n = 0; n < 16; n++) {
            long win = n == 0 ? 0x4000 : new long[] { 0xA000, 0x6000, 0x8000 }[n % 3];
            MemoryBlock b = mem.createInitializedBlock(String.format("BANK%02d", n), ram.getAddress(win), fb, n * 0x2000L, 0x2000, n > 3);
            block(b, false, true, String.format("ROM 뱅크 %d, 파일 %05Xh-%05Xh", n, n * 0x2000, n * 0x2000 + 0x1FFF));
        }
        block(mem.createUninitializedBlock("RAM", ram.getAddress(0xC000), 0x4000, false), true, true, "MSX RAM (내용 없음, 이름만)");
        block(mem.createUninitializedBlock("KK2CART", ram.getAddress(0x4000), 0x4000, true), false, true, "동반 카트리지 King Kong 2 (내용 없음)");

        // 명령: IDA DB의 명령 위치에서만 해독한다
        Disassembler dis = Disassembler.getDisassembler(p, monitor, null);
        for (JsonElement e : m.getAsJsonArray("code")) {
            JsonArray a = e.getAsJsonArray();
            Address s = at(a, 0);
            dis.disassemble(s, new AddressSet(s, s.add(a.get(2).getAsInt() - 1)), false);
        }
        for (JsonElement e : m.getAsJsonArray("inline"))      // 바로 뒤에 분기표가 오는 호출: 돌아오지 않는다
            ls.getInstructionAt(at(e.getAsJsonArray(), 0)).setFlowOverride(FlowOverride.CALL_RETURN);

        // 이름
        for (JsonElement e : m.getAsJsonArray("names")) {
            JsonArray a = e.getAsJsonArray();
            st.createLabel(at(a, 0), a.get(2).getAsString(), SourceType.USER_DEFINED).setPrimary();
        }
        for (JsonElement e : m.getAsJsonArray("ram")) {
            JsonArray a = e.getAsJsonArray();
            Address t = at(a, 0);
            st.createLabel(t, a.get(2).getAsString(), SourceType.USER_DEFINED);
            String c = a.get(3).getAsString();
            if (!c.isEmpty() && ls.getCodeUnitContaining(t) != null && !mem.getBlock(t).isInitialized()) {
                String old = ls.getComment(CommentType.EOL, t);
                ls.setComment(t, CommentType.EOL, old == null ? c : old + "\n" + c);
            }
        }

        // 자료
        for (JsonElement e : m.getAsJsonArray("data")) {
            JsonArray a = e.getAsJsonArray();
            String k = a.get(2).getAsString();
            int n = a.get(3).getAsInt();
            DataType d = k.equals("ptr") ? PointerDataType.dataType : k.equals("word") ? WordDataType.dataType : ByteDataType.dataType;
            if (n > 1) d = new ArrayDataType(d, n, d.getLength() > 0 ? d.getLength() : 2);
            Data x = ls.createData(at(a, 0), d);
            if (k.equals("ptr")) rm.removeAllReferencesFrom(x.getAddress());
        }

        // 참조: 대상 뱅크를 정확히 지정한다
        for (JsonElement e : m.getAsJsonArray("refs")) {
            JsonArray a = e.getAsJsonArray();
            Address from = at(a, 0), to = at(a, 4);
            int op = a.get(2).getAsInt();
            long off = a.get(6).getAsLong();
            String kind = a.get(3).getAsString(), name = a.get(7).getAsString();
            if (kind.equals("CALL") || kind.equals("JUMP")) {
                rm.removeAllReferencesFrom(from);
                boolean far = !to.getAddressSpace().equals(from.getAddressSpace());
                if (kind.equals("JUMP") && far)               // 다른 뱅크로 가는 jp = 호출 뒤 복귀
                    ls.getInstructionAt(from).setFlowOverride(FlowOverride.CALL_RETURN);
                RefType t = kind.equals("CALL") || far ? RefType.CALL_OVERRIDE_UNCONDITIONAL : RefType.JUMP_OVERRIDE_UNCONDITIONAL;
                for (Reference old : rm.getReferencesFrom(from)) rm.delete(old);
                Reference r = rm.addMemoryReference(from, to, t, SourceType.USER_DEFINED, op);
                rm.setPrimary(r, true);
                continue;
            }
            RefType t = kind.equals("READ") ? RefType.READ : kind.equals("WRITE") ? RefType.WRITE : RefType.DATA;
            Reference r;
            if (off == 0) {
                r = rm.addMemoryReference(from, to, t, SourceType.USER_DEFINED, op);
                Symbol s = st.getSymbol(name, to, p.getGlobalNamespace());
                if (s != null) rm.setAssociation(s, r);
            }
            else r = rm.addOffsetMemReference(from, to, true, off, t, SourceType.USER_DEFINED, op);
            rm.setPrimary(r, true);
        }
        // 이름 없이 숫자로 적힌 메모리 피연산자
        int numeric = 0;
        for (Instruction i : ls.getInstructions(true))
            for (int k = 0; k < i.getNumOperands(); k++) {
                RefType t = i.getOperandRefType(k);
                Address to = i.getAddress(k);
                if (to != null && to.isMemoryAddress() && t.isData() && i.getOperandReferences(k).length == 0) {
                    rm.addMemoryReference(i.getAddress(), to, t, SourceType.ANALYSIS, k);
                    numeric++;
                }
            }
        println("숫자 피연산자 참조 " + numeric);

        // 함수
        for (JsonElement e : m.getAsJsonArray("functions")) {
            JsonArray a = e.getAsJsonArray();
            Address s = at(a, 0);
            AddressSet body = new AddressSet();
            for (JsonElement c : a.get(2).getAsJsonArray()) {
                Address x = at(c.getAsJsonArray(), 0);
                body.add(x, x.add(c.getAsJsonArray().get(2).getAsInt() - 1));
            }
            p.getFunctionManager().createFunction(st.getPrimarySymbol(s).getName(), s, body, SourceType.USER_DEFINED);
        }

        // 내용이 없는 영역(BIOS, 동반 카트리지, RAM)의 호출 대상도 함수로 둔다
        FunctionManager fm = p.getFunctionManager();
        Set<Address> ext = new TreeSet<>();
        for (Instruction i : ls.getInstructions(true)) for (Reference r : i.getReferencesFrom()) {
            MemoryBlock b = mem.getBlock(r.getToAddress());
            if (r.getReferenceType().isFlow() && !r.getReferenceType().isIndirect() && b != null && !b.isInitialized()) ext.add(r.getToAddress());
        }
        for (Address t : ext) {
            Symbol s = st.getPrimarySymbol(t);
            fm.createFunction(s == null || s.getSource() == SourceType.DEFAULT ? null : s.getName(), t, new AddressSet(t, t), SourceType.USER_DEFINED);
            println("외부 함수 " + t + " " + fm.getFunctionAt(t).getName());
        }
        // 꼬리 호출: call로도 불리는 다른 함수의 시작으로 가는 jp·jr은 "호출 뒤 복귀"로 본다
        int tail = 0;
        for (Instruction i : ls.getInstructions(true)) {
            if (!i.getFlowType().isJump() || i.getFlowType().isComputed() || i.getFlowOverride() != FlowOverride.NONE) continue;
            for (Address t : i.getFlows()) {
                Function f = fm.getFunctionAt(t), own = fm.getFunctionContaining(i.getAddress());
                if (f == null || f.equals(own)) continue;
                boolean called = ext.contains(t);
                for (Reference r : rm.getReferencesTo(t)) called |= r.getReferenceType().isCall();
                if (called) { i.setFlowOverride(FlowOverride.CALL_RETURN); tail++; }
                break;
            }
        }
        println("꼬리 호출 " + tail);

        // 주석: 줄 주석은 EOL, 머리말은 이름 있는 블록이면 PLATE, 블록 안 분기점이면 PRE
        for (JsonElement e : m.getAsJsonArray("comments")) {
            JsonArray a = e.getAsJsonArray();
            ls.setComment(at(a, 0), CommentType.EOL, a.get(2).getAsString());
        }
        for (JsonElement e : m.getAsJsonArray("plates")) {
            JsonArray a = e.getAsJsonArray();
            Symbol s = st.getPrimarySymbol(at(a, 0));
            boolean local = s == null || s.getName().startsWith("L_");
            ls.setComment(at(a, 0), local ? CommentType.PRE : CommentType.PLATE, a.get(2).getAsString());
        }
        // 자동 분석은 뱅크 전환을 몰라 틀린 참조를 만들 수 있으므로, 열 때 묻지 않게 한다
        p.getOptions(Program.PROGRAM_INFO).setBoolean(Program.ANALYZED_OPTION_NAME, true);
        p.getOptions(Program.PROGRAM_INFO).setBoolean(Program.ASK_TO_ANALYZE_OPTION_NAME, false);
    }

    void block(MemoryBlock b, boolean w, boolean x, String c) {
        b.setRead(true);
        b.setWrite(w);
        b.setExecute(x);
        b.setComment(c);
    }
}
