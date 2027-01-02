import ghidra.app.script.GhidraScript; import ghidra.program.model.address.*; import ghidra.program.model.listing.*; import ghidra.program.model.symbol.*; import ghidra.app.decompiler.*; import java.io.*;
public class DisVid extends GhidraScript { public void run() throws Exception {
 long[] v={0xF300L,0xF3A6L}; for(long a:v){disassemble(toAddr(a)); createFunction(toAddr(a),a==0xF300L?"video_reset":"video_irq");}
 for(int k=0;k<6;k++) for(Instruction i: currentProgram.getListing().getInstructions(true)) if(i.getMnemonicString().equals("JSR")){ String q=i.getDefaultOperandRepresentation(0); if(!q.startsWith("0x")) continue; Address t=toAddr(Long.decode(q)); if(t.getOffset()>=0xF000 && getFunctionAt(t)==null){disassemble(t);createFunction(t,null);} }
 for(int k=0;k<4;k++) for(Instruction i: currentProgram.getListing().getInstructions(true)) if(i.getFlowType().isCall()) for(Address t:i.getFlows()) if(t.getOffset()>=0xF000 && getFunctionAt(t)==null){disassemble(t);createFunction(t,null);}
 PrintWriter o=new PrintWriter(getScriptArgs()[0]); int n=0;
 for(Instruction i: currentProgram.getListing().getInstructions(true)){ n++; if(getFunctionAt(i.getAddress())!=null) o.println("\n"+getFunctionAt(i.getAddress()).getName()); o.println(i.getAddress()+"  "+i); } o.close(); println("CT instructions "+n);
 DecompInterface d=new DecompInterface(); d.openProgram(currentProgram); PrintWriter c=new PrintWriter(getScriptArgs()[1]);
 for(Function f: currentProgram.getFunctionManager().getFunctions(true)){DecompileResults r=d.decompileFunction(f,60,monitor); c.println("// "+f.getEntryPoint()+"\n"+(r.getDecompiledFunction()==null?"failed":r.getDecompiledFunction().getC()));} c.close(); } }
