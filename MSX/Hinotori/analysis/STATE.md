# 현재 상태 (2026-12-26)

불새 봉황편 ROM의 분석과 소스 정리는 끝났다. 진행 중인 작업은 없다.

| 자료 | 위치 |
|---|---|
| 정본 소스 (한글 주석, 원본과 바이트 동일) | `../disassembly-source/` (README부터 읽는다) |
| 게임 설명서 | `game-guide.md` |
| 코드 구조, 자료 형식, 버그 목록, 검증 결과, 미확인 항목 | `technical-notes.md` |
| IDA DB (소스의 이름·주석 반영) | `hinotori.i64` |
| Ghidra 프로젝트와 gzf (IDA DB에서 옮김) | `ghidra/` (README부터 읽는다) |
| 지도와 그림 | `images/` |
| 도구 | `tools/` |
| 한글판 | `../korean-patch/` |
| 외부 자료 요약 | `../references/` |
| 작업 기록 | `WORKLOG.md` |

## 규칙
- 소스는 `disassembly-source/banks/*.asm`을 직접 고친다. 생성기는 더 이상 없다.
- 고친 뒤 `sh build.sh`(내용이 그대로일 때) 또는 `python3 -I link.py`(길이가 바뀔 때), `python3 -I verify.py ROM`으로 확인한다.
- `korean-patch/build.py`는 뱅크 6 소스의 명령 4곳과 끝의 `; ---- 뱅크 6 끝` 줄을 찾아 고친다. 그 부분을 바꾸면 함께 맞춘다.
- 라벨을 바꿔도 IDA DB와 Ghidra DB는 자동으로 바뀌지 않는다.
- IDA DB의 세그먼트 주소 = `100000h + 뱅크 × 10000h + CPU 주소`.

## 도구
```
python3 -I tools/password.py ROM decode 암호
python3 -I tools/password.py ROM encode 이름=값 ...
python3 -I tools/decode_gfx.py ROM 출력폴더                 # 타일과 스프라이트를 PNG로
python3 -I tools/extract_spawns.py ROM 출력폴더             # 배치표를 CSV로
python3 -I tools/render_maps.py ROM 출력폴더 spawn_object_b.csv
```

## 남은 일
계획한 작업은 없다. 확인하지 못한 항목은 `technical-notes.md` 13절에 있다.

다음 세션 프롬프트: "analysis/STATE.md를 읽고, 내가 말하는 작업을 진행해줘."
