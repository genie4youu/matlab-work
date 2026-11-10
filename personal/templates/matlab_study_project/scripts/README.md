# Scripts

사용자가 직접 실행하는 진입점을 둔다.

- `setup_*` — 파라미터와 입력 준비
- `run_*` — 대표 시뮬레이션·분석
- `verify_*` — 재현 가능한 검사
- `build_*` — 필요한 경우 모델 골격 생성

실행 스크립트는 현재 MATLAB 세션에 우연히 남아 있는 변수에 의존하지 않게 작성한다.

## 새 Stateflow 차트

새 차트에는 `layout_<model>.m`을 만들고 다음 순서를 고정한다.

1. 논리 객체 생성과 논리 기준선 저장
2. `study.stateflow.graphicalLayoutProfile` 기준으로 Subviewer별 State 배치
3. 같은 Subviewer의 Transition endpoint, midpoint와 label 재계산
4. 그래픽 검사와 저장·재열기
5. 마지막에 `study.stateflow.finalizeSubviewerDisplay(ModelPath)` 호출

5단계가 로컬 시작점, page 비율, 실제 `fitToView` 배율과 논리·geometry 보존을 검사하므로
생략하거나 임의 ZoomFactor 설정으로 대체하지 않는다.
