# AGENTS.md — MATLAB 학습 프로젝트

## 프로젝트 목표

`README.md`와 `docs/LEARNING_ROADMAP.md`에 정의한 문제를 MATLAB 중심으로 공부하고,
이론·설계·구현·검증·결과를 재현 가능한 형태로 함께 보존한다.

## 시작점

- 프로젝트 목표: `README.md`
- 학습 순서: `docs/LEARNING_ROADMAP.md`
- 문서 규칙: `docs/README.md`
- MATLAB Project: 프로젝트 루트의 `.prj`

## 작업 규칙

1. 기본적으로 이 프로젝트 루트 밖의 파일을 읽거나 쓰지 않는다. `projects/` 아래의 다른
   형제 프로젝트도 별도 프로젝트이므로 사용자가 명시하지 않으면 접근하거나 참조하지 않는다.
2. 회사 자료와 출처를 확인할 수 없는 설계를 프로젝트에 가져오지 않는다.
3. MATLAB 작업 전에 이 프로젝트의 `.prj`가 열린 상태인지 확인한다.
4. 전역 `startup.m`, MATLAB 시작 폴더와 전역 path를 수정하지 않는다.
5. `src/`, `scripts/`와 참조 모델 폴더만 필요한 범위에서 Project path에 둔다.
6. `slprj/`, `work/`, 임시 결과를 소스 파일로 취급하지 않는다.
7. 모델 편집 전 현재 구조를 읽고, 작은 범위로 수정한 뒤 구조검사와 재현 검증을 실행한다.
8. 기존 모델을 전체 재생성하거나 요청 없이 State, Transition, 블록과 신호를 삭제하지 않는다.
9. Simulink Test가 없으면 `model_test` 대신 MATLAB `assert` 기반 검증을 사용한다.
10. 기존 Git 변경과 원본 실험 데이터를 보존한다.

## Stateflow 그래픽 필수 규칙

Stateflow 차트를 만들거나 수정할 때는 `docs/STATEFLOW_GRAPHICAL_STANDARD.md`를
반드시 따른다.

다음 위치·배율 프로필은 사용자가 다시 지정하지 않아도 모든 새 차트에 적용한다. 수치는
`study.stateflow.graphicalLayoutProfile`에서만 관리한다.

- Subchart 로컬 State 시작점은 기본 `[100 120]`, 상단 복귀 lane이 있으면 `[100 200]`이며
  허용 범위는 `minX=80..120`, `minY=100..200`이다.
- 부모 Chart의 Subchart State `Position`과 저장된 `subviewS.pos`를 내부 정렬 영역으로
  사용하지 않는다.
- 로컬 배치 뒤 최소 60 px 여백, 페이지 활용률 목표 `[0.90 0.82]`로 저장 page를 맞춘다.
- 실제 `view`/`fitToView` 뒤 콘텐츠의 최대 축 활용률은 0.70 이상, 가로 0.93 이하,
  세로 0.82 이하이어야 한다.
- 새 차트의 레이아웃 진입점 마지막에는
  `study.stateflow.finalizeSubviewerDisplay(ModelPath)`를 호출한다. 저장·닫기·재열기와
  논리·geometry 보존 검증까지 통과하지 않으면 완료로 보고하지 않는다.

- 논리 구현과 그래픽 배치를 별도 단계로 수행하고, 기존 모델은 먼저
  `work/backups/`에 백업한다.
- 정상 흐름은 상단, 예외·복구·실패 흐름은 하단에 두며 State 사이의 수평 80 px,
  수직 110 px 이상 여백을 확보한다.
- State의 `Position`과 `FontSize`, Transition의 `SourceOClock`,
  `DestinationOClock`, `MidPoint`, `LabelPosition`을 명시적으로 설정한다.
- Transition 라우팅은 “정상 진행은 직선, 반대 방향은 완만한 평행 곡선, 장거리 복귀는 차트 외곽 통로”를 강제한다.
  모든 라우팅 행에 `AdjacentHorizontal`,
  `AdjacentVertical`, `Bidirectional`, `LongOuter`, `SelfLoop`, `Default` 중 하나의
  `RoutingType`을 기록한다.
- `LongOuter` lane은 State envelope 및 다른 lane과 40 px 이상 떨어뜨리고,
  `SelfLoop` 포트는 시계 눈금 기준 최소 2시간 분리한다. Junction은 의미 보존이 검증되는
  마지막 수단이다.
- routing-only 작업의 State `Position` 변경은 0건이어야 하며, State 이동은 별도 배치
  작업으로 분리한다.
- 레이아웃 전후의 Transition Source, Destination, LabelString, outgoing 순서,
  `ExecutionOrder`와 화면 전이 번호를 비교해 실행 우선순위를 보존한다.
- 새 차트에는 `scripts/layout_<model>.m`, 프로젝트용 그래픽 검사기와
  `tests/unit/StateflowGraphicalLayoutTest.m`을 함께 만든다.
- 그래픽 hard violation 0건, Update Diagram, 구조 검사, 관련 회귀 검증과 최종
  육안 확인까지 통과해야 완료로 본다.
- 미분류 경로, 라우팅·라벨 겹침, State 관통, 외곽 lane 및 self-loop 기준 위반,
  routing-only State 위치 변경과 의미 검증 없는 Junction 변경은 모두 0건이어야 한다.
- 서브차트 좌표는 `Subviewer`별로 계산하고, 저장 후 모델을 닫고 다시 열어 State 위치,
  Transition geometry와 논리 서명을 재검증한다.
- `Auto Arrange`는 배치 초안에만, `fitToView`는 최종 화면 확인에만 사용한다.

## 문서 규칙

- 정리된 지식은 `docs/`, 프롬프트 원문은 `notes/prompts/`, 시행착오는 `notes/experiments/`에 둔다.
- 단계 문서는 개요 → 이론 → 설계·구현 → 결과 순서를 따른다.
- 설계 선택의 이유와 대안을 `docs/DECISIONS.md`에 기록한다.
- 공개 출처 또는 `직접 작성` 여부를 `docs/references/sources.md`에 남긴다.
- 실패 결과와 아직 이해하지 못한 부분도 기록한다.

## 완료 조건

- 코드와 모델이 오류 없이 실행되거나, 실패 원인이 재현 가능하게 기록되어 있다.
- 관련 검증 기준과 실제 결과가 문서에 연결되어 있다.
- 변경 파일, 실행 명령, 검증 결과와 남은 한계를 보고한다.
