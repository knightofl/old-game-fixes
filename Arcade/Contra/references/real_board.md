# 실제 기판에서 확인된 사실 (검색 2026-12-31)

이 프로젝트에서는 기판으로 시험하지 않았다. 아래는 다른 사람들이 기판으로 확인했다고 적은 내용이다.
- 007121은 화면마다 8x8 스프라이트 블록 264개까지만 처리한다. 스프라이트 개수 제한은 없고, 목록 RAM은 버퍼링되지 않는다. Contra 기판으로 시험. 화면 밖의 32x32 스프라이트 17개(17 x 16 = 272 블록)를 목록 뒤에 붙여 한계를 채우는 게임이 많다: https://github.com/mamedev/mame/pull/13795 (커밋 dcfcde42, 2025-06-10), 설명은 https://github.com/mamedev/mame/blob/master/src/mame/konami/k007121.cpp
  - 소스와 일치: b0:6014가 목록 끝에 17개를 써서 앞 프레임의 스프라이트를 숨긴다(관찰).
- YM2151 타이머 B의 아래 4비트는 계속 돈다(free running). 예전 MAME은 이를 빠뜨려 Contra의 음악이 조금 느렸고 0.239에서 고쳤다: https://mametesters.org/view.php?id=8146 , https://github.com/mamedev/mame/pull/8988
- 워치독은 2025-06-13에 MAME에 추가되었다(그 전 버전에는 없었다): 커밋 1bf8d742, 주기는 5a0c55d6
- 007452는 나눗셈만 쓰인다(furrtek, https://nicole.express/2023/the-best-take-on-iran-contra.html 에서 인용). 소스의 math_divide와 일치.
- 지역별 차이(데모, 번갈아 하는 2인용): https://tcrf.net/Contra_(Arcade)
- Modular System 복제판의 하드웨어: https://github.com/mamedev/mame/blob/master/src/mame/konami/gryzor_ms.cpp

찾지 못한 것: gryzor1의 두 바이트(B2C5, B2CC), 8A6E의 ROM 검사, 효과음 $3A의 음량(D280)을 다룬 자료, 아케이드판의 다른 역어셈블.
