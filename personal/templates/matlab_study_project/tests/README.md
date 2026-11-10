# Tests

MATLAB 함수 단위검사와 모델의 재현 가능한 검증 runner를 둔다.

Simulink Test가 없는 환경에서도 실행할 수 있도록 기본 MATLAB `assert`, MATLAB 테스트 프레임워크와
모델 구조검사를 중심으로 작성한다.

Stateflow 그래픽 테스트는 각 Subchart의 로컬 State minimum, graphical/page bounding box
비율, 저장된 viewport, 저장·닫기·재열기 후 geometry와 논리 서명, 레이아웃 두 번째 실행의
idempotence를 포함한다. 기준값은 `study.stateflow.graphicalLayoutProfile`에서 읽는다.
