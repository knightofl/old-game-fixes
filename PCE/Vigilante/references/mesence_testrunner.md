# MesenCE 2.2.1 테스트 러너 / Lua (소스 확인, 2026-12-23)

출처: https://github.com/nesdev-org/MesenCE (tag 2.2.1)
- `UI/Program.cs`, `UI/Utilities/TestRunner.cs`, `UI/Utilities/CommandLineHelper.cs`, `UI/Config/ConfigManager.cs`
- `UI/Debugger/Documentation/LuaDocumentation.json`, `Core/Debugger/LuaApi.cpp`, `Core/Debugger/ScriptingContext.cpp`
- `Core/PCE/Input/PceController.h`

## 실행

```
XDG_CONFIG_HOME=<dir> Mesen --testrunner script.lua rom.pce --timeout=<sec> \
    --debug.scriptWindow.allowIoOsAccess=true --debug.scriptWindow.scriptTimeout=<sec>
```
- 설정 폴더: 실행 파일 옆 `settings.json`이 있으면 portable, 아니면 `$XDG_CONFIG_HOME/MesenCE`.
  `settings.json`이 없으면 GUI 설정 마법사가 뜨므로 미리 만든다.
- `emu.stop(code)`가 프로세스 종료 코드. 스크립트 콜백 기본 제한 시간 1초.

## 실행으로 확인한 것 (2026-12-23)

- 화면 없이 동작하며 `takeScreenshot`, `createSavestate/loadSavestate` 사용 가능.
- `--pcEngine.port1.type=PceController`가 없으면 패드가 연결되지 않아 `getInput`이 빈 테이블이다.
- 버튼 키: `up down left right i ii run select`. MPR 키: `memoryManager.mpr[n]`, CPU: `cpu.pc/a/x/sp`.
- 콜백은 `emu.memType.pceMemory`, 읽기·쓰기는 `pceDebug`를 사용.

## Lua

- `emu.addMemoryCallback(fn, emu.callbackType.{read,write,exec}, start, end, emu.cpuType.pce, emu.memType.X)`
- `emu.addEventCallback(fn, emu.eventType.{inputPolled,startFrame,endFrame})`
- `emu.read(addr, emu.memType.pceMemory|pceDebug|pceWorkRam|pcePrgRom)`, `emu.write`
- `emu.getState()` 평탄한 키 테이블, `emu.setInput(tbl, port)` (다음 inputPolled까지 유지)
- `emu.takeScreenshot()` PNG 문자열, `emu.createSavestate()`는 exec 콜백 안에서만.

## 결정적 실행 (2026-12-23 확인)

- PC Engine의 작업 RAM 초기값 기본이 `Random`이라 같은 ROM·같은 입력도 실행마다 갈라진다.
  `--pcEngine.ramPowerOnState=AllZeros`를 주면 두 실행의 VRAM·SAT·팔레트 해시가 일치했다(`run.sh`에 적용).
- 출처: https://raw.githubusercontent.com/nesdev-org/MesenCE/2.2.1/UI/Config/PcEngineConfig.cs
  (`RamPowerOnState` 기본 `RamState.Random`), `Core/Shared/SettingTypes.h`(`Random=0, AllZeros=1, AllOnes=2`).
- 관찰: Lua 읽기 메모리 콜백에서 정수를 반환하면 CPU가 읽는 값이 바뀐다(`scripts/mesen/shim.lua`로 확인).
