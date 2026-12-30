# 에뮬레이터 선택 참조 (2026-12-23 확인)

- 선택 권장: MesenCE 2.2.1 (PC Engine 지원, Lua, `--testrunner`). 설치·실행 검증은 아직 안 함.
- https://github.com/SourMesen/Mesen2 — 보관 처리, 후속은 https://github.com/nesdev-org/MesenCE
- https://github.com/nesdev-org/MesenCE/releases/tag/2.2.1
  - `Mesen_2.2.1_Linux_x64.zip`, SHA-256 `c88ff4d251b407515c43d3332d641927655cd69fb538996b6a21da4509dbb58f` (GitHub API digest)
  - Linux는 SDL2 필요(이 시스템에 설치돼 있음). native 빌드는 .NET 불필요.
- https://www.mesen.ca/ApiReference.php — `--testrunner <rom> <script.lua>`, `emu.stop(code)`.
  구버전(NES용) 문서이므로 MesenCE의 API 이름은 설치 후 다시 확인할 것.
- https://mednafen.github.io/documentation/debugger.html — PCE 디버거는 있음. 스크립트/자동화 설명 없음.
- ROM 실행은 동적 분석이므로 사용자의 명시적 허용 후에만.
