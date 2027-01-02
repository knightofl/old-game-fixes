# Ghidra 데이터베이스 (2026-12-26)

`../hinotori.i64`(IDA)의 분석을 Ghidra 12.2로 옮긴 것이다. 언어는 `z80:LE:16:default`.

| 파일 | 용도 |
|---|---|
| `hinotori.gpr` + `hinotori.rep/` | Ghidra 프로젝트. File → Open Project로 연다 |
| `hinotori.gzf` | 같은 프로그램 하나를 묶은 파일. 다른 PC나 다른 사용자 계정에서는 새 프로젝트를 만들고 File → Import File로 가져온다 |
| `scripts/` | 추출·생성·검증 스크립트 |

## 주소
| Ghidra 주소 | 내용 |
|---|---|
| `ram:4000`–`ram:BFFF` | 뱅크 0·1·2·3 (게임의 기본 배치) |
| `BANK04::A000` … `BANK15::A000` | 뱅크 4–15. 같은 창을 쓰는 뱅크끼리 겹치므로 오버레이로 나눴다. 주소는 실제 CPU 주소다 |
| `ram:0000`–`3FFF`, `ram:C000`–`FFFF` | BIOS와 RAM. 내용은 없고 이름과 설명만 있다 |
| `KK2CART::4000`– | 동반 카트리지 King Kong 2의 자리. 내용 없음 |

IDA DB의 주소는 `100000h + 뱅크 × 10000h + CPU 주소`다. 예: IDA `1E9497` = Ghidra `BANK14::9497`.
파일 위치는 Memory Map의 Byte Source 열에서 볼 수 있다. G 키로 `BANK06::bbc4`나 라벨 이름을 넣어 이동한다.

## 옮긴 내용
- 이름 3,191개, 줄 주석 21,467개(EOL), 머리말 2,530개(이름 있는 블록은 Plate, 블록 안 분기점은 Pre), 함수 1,312개와 범위,
  명령 16,832개.
- IDA DB에 표시용 글자로만 있던 것은 소스에서 가져왔다: RAM·BIOS 이름 379개와 그 밖의 이름 4개, 자료 구획, 포인터 표, 심볼 참조 3,544개.
- Ghidra에서 추가한 것: 다른 뱅크로 가는 호출의 대상 지정, 바로 뒤에 분기표가 오는 호출 38곳은 "돌아오지 않음", 꼬리 호출 403곳은
  "호출 뒤 복귀"로 표시, BIOS 등 내용 없는 호출 대상 18곳을 함수로 등록.

## 주의
- **Auto Analyze를 돌리지 않는 것이 좋다.** Ghidra는 뱅크 전환을 모르므로 틀린 뱅크로 참조를 만들 수 있다. 열 때 묻지 않게 해 두었다.
- 디컴파일 결과는 Ghidra가 만든 참고용이다. 자료형, 함수의 인자와 반환값은 지정하지 않았고, `jump_inline_table`의 분기표는
  switch로 풀리지 않는다(표의 포인터를 따라가면 된다).
- 뱅크 0–3에 있는 `ram:` 주소는 기본 배치일 때의 것이다. 매퍼를 바꾼 동안의 접근은 참조가 가리키는 뱅크를 본다.
- `2:9E69h`와 `3:BE03h`는 명령 가운데로 점프한다. 원본 코드가 그렇게 되어 있다.
- 소스나 IDA DB를 고쳐도 자동으로 반영되지 않는다. 다시 만들면 Ghidra에서 직접 고친 내용은 사라진다.

## 다시 만들기
```
# 1. IDA에서 scripts/export_ida.py 실행 → ida.json
python3 -I scripts/make_model.py ida.json ../../disassembly-source/banks model.json
analyzeHeadless 프로젝트폴더 hinotori -scriptPath $PWD/scripts -preScript ImportHinotori.java ROM model.json hinotori.gzf
analyzeHeadless 프로젝트폴더 hinotori -process hinotori -noanalysis -readOnly -scriptPath $PWD/scripts -postScript VerifyHinotori.java ROM model.json -
```
프로젝트폴더에 같은 이름의 프로젝트가 없어야 하고, 경로는 절대 경로로 적는다. 마지막 `-` 대신 파일 이름을 주면 전체 디컴파일 결과를 쓴다.
