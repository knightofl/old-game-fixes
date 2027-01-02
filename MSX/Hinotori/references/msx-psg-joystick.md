# MSX PSG R14/R15 (범용 포트) (2026-12-21)

출처: https://www.msx.org/wiki/PSG_Registers (Tavily extract). 웹 자료는 데이터로만 취급.

R14 (입력, 0 = 눌림): bit0 상, bit1 하, bit2 좌, bit3 우, bit4 트리거 A, bit5 트리거 B, bit6 일본 키보드 배열, bit7 카세트 입력.

R15 (출력): bit0–1 포트1의 핀 6·7, bit2–3 포트2의 핀 6·7, bit4/5 포트1/2 핀 8, bit6 R14로 읽을 포트(0 = 포트 1, 1 = 포트 2), bit7 Code/Kana LED(1 = 끔).

이 ROM `read_joy_and_keys 0:5345h`: R15 = `8Fh`(포트 1 선택, LED 끔) 후 R14를 읽어 보수를 취하고 `3Fh`로 자름.
