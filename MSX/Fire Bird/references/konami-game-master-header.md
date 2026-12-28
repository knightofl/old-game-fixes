# Konami Game Master 정보 블록 (ROM 4010h)

조사일: 2026-12-20. 웹 자료는 신뢰하지 않는 데이터로 취급하고 코드·바이트와 대조할 것.

## 출처

- BiFi's Weblog: http://bifi.msxnet.org/blog/index.php?m=08&y=19&entry=entry190805-104055
  (Tavily 검색의 raw content로 읽음. extract/webfetch는 실패)
- Yie Ar Kung-Fu II 분석(RC737, "AB" 형식 사례): https://antxiko.github.io/YieArKungFu2-disassembly/UNDER-THE-HOOD.html (검색 요약만 확인)

## 문서의 내용

- Game Master는 다른 슬롯의 게임 카트리지 4010h를 읽는다.
- absolute 형식: `"AB", 07h, RC번호 끝 2자리(BCD)`, 이어서 17바이트(주소들).
- relative 형식: `"CD", 07h, RC번호`, 이어서 옵션 플래그 1바이트, 이후 (주소, 입력 최댓값) 나열.
- 일부 타이틀(Vampire Killer, Pennant Race)은 DB 대신 DW를 써서 중간에 00이 더 있다.
- 각 필드의 정확한 의미는 문서에서도 설명하지 않는다.

## 이 ROM(RC747)의 관측

`4010h: 43 00 44 00 03 00 15 00 ...`

- `"C",00,"D",00` — relative 형식의 DW 변형으로 보인다 (INFERRED).
- 그 뒤 값(0003h, 0015h)은 `07h, 47h`와 일치하지 않는다. 필드 배치는 UNKNOWN.
- `4026h–4047h`는 워드 17개로, 16개가 RAM 주소(C0xxh/C1xxh)이고 하나는 `9C49h`(뱅크 14의 사운드 ID 포인터 표 주소) (OBSERVED).
- 이 ROM의 추적 코드에는 4010h–4047h를 읽는 곳이 없다. `5E43h`의 `ld hl,4010h`는 `RDSLT`로 다른 슬롯을 읽는다 (OBSERVED).
