# 콘트라 PC 엔진판: 버전 기록

버그를 고칠 때마다 0.01씩 올린다. 낼 때 할 일:
1. `build.py`, 시험(`pce/test`, 명령은 PLAN.md)
2. `pce/tools/src_readme.md`의 제목에 새 버전을 적고 `make_source.py`
3. `pce/build/contra.pce`를 `pce/release/contra-<버전>.pce`로 복사하고 아래에 바뀐 것과 체크섬을 적는다

## 1.00 (2027-01-01)
- 첫 정식판. 사용자가 첫 번째 스테이지의 플레이를 확인했다. 나머지 스테이지는 MAME의 자동 비교로만 확인했다
- SHA-256: c9ab0d74a553f0c6c4366d166a8081203a6835c6cfc6449d5ff60df8cb9c7edb
