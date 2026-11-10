# Source

재사용 가능한 MATLAB 함수와 package를 둔다.

- 한 파일에는 이름이 같은 주 함수를 둔다.
- 입력 단위와 좌표계를 함수 도움말에 기록한다.
- 프로젝트 전역 상태와 Base Workspace 의존을 피한다.
- 대응하는 검증 파일을 `tests/`에 둔다.

`+study/+stateflow/`에는 새 Stateflow 차트가 공통으로 사용하는 위치·배율 프로필과
Subchart page finalizer가 들어 있다. 프로젝트 전용 레이아웃 코드에서 수치를 복제하지 말고
`study.stateflow.graphicalLayoutProfile`을 참조한다.
