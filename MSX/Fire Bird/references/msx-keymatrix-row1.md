# MSX 키 매트릭스 행 1 (보충, 2026-12-21)

기존 `msx-bios.md`에는 행 4·6·7·8만 있어서 덧붙인다.

출처: https://www.msx.org/wiki/Keyboard_Matrices (Tavily extract로 확인), 배경: https://map.grauw.nl/articles/keymatrix.php

| 행 | b7 | b6 | b5 | b4 | b3 | b2 | b1 | b0 |
|---|---|---|---|---|---|---|---|---|
| 1 (일본 JIS) | `;` | `[` | `@` | `¥` | `^` | `-` | `9` | `8` |

- 위 표는 JIS 배열 항목의 글자 순서를 읽은 것이다. 50음 배열이나 다른 지역 배열에서는 같은 위치의 글자가 다를 수 있다.
- grauw 문서: 행 0–5는 기종에 따라 다를 수 있고 행 6–10은 거의 같다.
- 이 ROM: `isr_pause_frame_step 0:412Fh`가 행 1 bit7을 읽는다.
