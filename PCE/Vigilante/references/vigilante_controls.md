# 조작 참조 (Vigilante, PC Engine / TG16)

## 패드 바이트 (`$F802` 처리 후 active-high)

bit0 I, bit1 II, bit2 Select, bit3 Run, bit4 Up, bit5 Right, bit6 Down, bit7 Left.

- https://github.com/pce-devel/PCE_Controller_Info
- https://docs.joypad.ai/protocols/PCENGINE

## 게임 조작

- I = 킥, II = 펀치/쌍절곤, Up = 점프, Down = 앉기, Run = 시작/일시정지.
- https://gamefaqs.gamespot.com/arcade/575687-vigilante/faqs/43589 (deathwave21, TG16 공략)
  - 2026-12-23 Tavily 검색 결과의 발췌만 확인. 본문 추출(`tavily_extract`)은 실패.
- 코드와 일치: `$4B6A`(II)만 `$2757` 무기 여부에 따라 애니메이션을 바꾼다.
- 반대로 말하는 YouTube 자막(자동 생성)이 하나 있었으나 신뢰하지 않음.
