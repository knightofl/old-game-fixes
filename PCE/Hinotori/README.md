# 불새 봉황편 (火の鳥 鳳凰編) PC 엔진 이식판

코나미의 MSX2 게임 「火の鳥 鳳凰編」(1987, RC747)을 PC 엔진 HuCard용으로 옮긴 비공식 팬 작업입니다. 일본어판과 한글판이 있습니다.

**이 저장소에는 게임 ROM이 없습니다.** 직접 가진 원본 ROM에 패치를 적용해 만드세요.

## 만드는 법
1. 원본 MSX2 ROM을 준비합니다. 아래 값과 같아야 합니다.

   | 항목 | 값 |
   |---|---|
   | 크기 | 131,072바이트 |
   | CRC32 | `3AB5AE57` |
   | MD5 | `8d89caf4804637e302fe1d57d2e2af73` |
   | SHA-1 | `d723f2eb1c887db5448fd56be5e7c57e60d88e63` |

2. BPS를 지원하는 패치 도구(Flips, RomPatcher.js 등)로 적용합니다.
   - 일본어판: `release/hinotori_v1.00.bps`
   - 한글판: `release/hinotori_kr_v1.00.bps` (한글 패치 ROM이 아니라 **일본어 원본 ROM**에 적용합니다)
3. 나온 파일의 확장자를 `.pce`로 합니다. 크기는 1,048,576바이트입니다.

조작과 암호는 [매뉴얼](release/manual.md), 바뀐 점은 [변경 기록](CHANGELOG.md)을 보세요.
에뮬레이터(Mesen)에서만 확인했고 실제 기기에서는 확인하지 않았습니다.

## 소스
`src/`는 PC 엔진용 코드, `tools/`는 변환기와 시험 도구입니다. `build.sh`로 처음부터 만들려면 원본 ROM과 함께 이 저장소에 없는 원본 디스어셈블리(`../hinotori/`)가 필요합니다.

## 권리
- 원작 게임의 권리는 코나미, 가도카와, 데즈카 프로덕션 등 각 권리자에게 있습니다. 이 작업은 이들과 관계가 없습니다.
- 한글판 글꼴은 Galmuri7(Copyright © 2019–2025 Lee Minseo, SIL Open Font License 1.1, `release/Galmuri-OFL.txt`)입니다.
