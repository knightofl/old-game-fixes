# MSX BIOS 레지스터 사용, 카세트 진입점, 키 버퍼 관련 시스템 변수 (보충)

조사일: 2026-12-21. 웹 자료는 신뢰하지 않는 데이터로 취급. `msx-bios.md`·`msx-sysvars.md`의 보충.

## BIOS 진입점의 파괴 레지스터
출처: https://map.grauw.nl/resources/msxbios.php (Tavily extract)

| 이름 | 주소 | 입력 → 출력 | 파괴(문서 표기) |
|---|---|---|---|
| RDSLT | 000C | A=슬롯, HL → A. 인터럽트를 끄고 다시 켜지 않음 | AF, C, DE |
| ENASLT | 0024 | A=슬롯, H bit6-7=페이지 | (표기 없음) |
| WRTVDP | 0047 | B=값, C=레지스터 | AF, BC |
| WRTPSG | 0093 | A=레지스터, E=값 | (표기 없음. A 보존 여부 미확인) |
| CHGET | 009F | → A (대기) | AF |
| SNSMAT | 0141 | A=행 → A (눌림=0) | AF |
| TAPION | 00E1 | 모터 on, 헤더 읽기. 실패 CF | 전부 |
| TAPIN | 00E4 | → A, 실패 CF | 전부 |
| TAPIOF | 00E7 | 읽기 중지 | |
| TAPOON | 00EA | A=0 짧은/≠0 긴 헤더. 실패 CF | 전부 |
| TAPOUT | 00ED | A=값. 실패 CF | 전부 |
| TAPOOF | 00F0 | 쓰기 중지 | |

## 시스템 변수
출처: https://www.msxcomputermagazine.nl/mccm/millennium/milc/bios/topic_5.htm (검색 raw content)

| 주소 | 이름 | 내용 |
|---|---|---|
| F3F8 | PUTPNT | 키 버퍼 쓰기 포인터 |
| F3FA | GETPNT | 키 버퍼 읽기 포인터 |
| F87F | FNKSTR | 기능키 문자열 영역 (F91F 앞까지 = A0h 바이트) |
| FBF0 | KEYBUF | 키 코드 버퍼 (FC18 앞까지 = 28h 바이트) |
| FCAB | CAPST | caps 상태 |
| FCAC | KANAST | 원문 "russian key status" (일본 기종의 かな 상태라는 해석은 INFERRED) |

## Konami RC 번호와 조합
- https://tcrf.net/User:Revenant/Konami_catalog_numbers : RC735 The Game Master, RC745 King Kong 2, RC746 Q-Bert, RC747 Hi no Tori (검색 결과).
- http://bifi.msxnet.org/msxnet/konami/combinations : KING KONG 2 + Hinotori = F4 저장/F5 불러오기, Hinotori가 더 낮은 슬롯이어야 함. Hinotori가 KING KONG 2를 찾아 실행한다고 설명 (2차 자료).
