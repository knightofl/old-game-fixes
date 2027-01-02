# 외부 디스어셈블리 (2차 자료)

조사일: 2026-12-20. 검색·추출: Tavily.
- https://antxiko.github.io/Hinotori-disassembly/
- https://antxiko.github.io/Hinotori-disassembly/UNDER-THE-HOOD.html

**대상 덤프가 다르다.** 저쪽 SHA-256은 `d4d443c1…`, 우리 ROM은 `79bfdbbd…`.
40AEh, 4200h, 4048h, 54CCh, 5900h, 59E5h, 57B8h, 4B7Ah, 5DFFh 등 주요 주소는 일치했다.
내용은 우리 IDA 결과의 확인용으로만 쓰고, 단독 근거로 삼지 않는다.

## 우리 결과와 일치한 주장
16뱅크, SCC 없는 Konami 매퍼 / 3뱅크 단위 전환 / 적 58종 / 스테이지 6개가 좌우·상하 순환 /
게이트 18개(= A269h 18항목) / 패스워드 키워드 17개 / KING KONG 2가 있으면 KING KONG 2를 부팅 /
4010h에 'CD' 헤더 / 상태 9 = 메뉴, 0Ch = 엔딩, 0Dh = F2, 0Eh·0Fh = F4·F5, 11h = F3.

## 저쪽에만 있는 주장 (우리가 확인하지 않음)
openMSX 덤프와 타이틀·타일 시트·팔레트가 일치, 뱅크 7·8에 쓰이지 않는 그림 18줄.

# 컴패니언 카트리지
- http://bifi.msxnet.org/msxnet/konami/combinations
  - KING KONG 2(RC745) + Hinotori: 테이프 저장/불러오기. Hinotori가 낮은 슬롯이어야 한다.
  - Q-Bert(RC746) + Hinotori: Game Master와 같은 기능(시작 스테이지·잔기 선택 등).
- http://bifi.msxnet.org/msxnet/konami/konami.txt : RC745 King Kong 2, RC746 Q-Bert, RC747 Hinotori.
