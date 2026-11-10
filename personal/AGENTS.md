# AGENTS.md — 이 폴더에서 작업할 때의 규칙

MATLAB, Simulink, Stateflow 를 AI 도구와 함께 공부하는 **다중 프로젝트 개인 실습 작업공간**이다.
MATLAB MCP Server 를 통해 실행 중인 MATLAB 세션에 연결해서 작업한다.

## 절대 규칙

1. **기본적으로 이 폴더(`C:\Users\leeyj\matlab-work\personal`) 바깥의 파일을 읽거나 쓰지 않는다.**
   2026-11-10 `C:\Users\leeyj\stateflow-ai-practice` 에서 이 자리로 옮겨 왔다.
   상위 `matlab-work` 의 나머지(회사 업무 모델·코드)도 이 폴더 바깥이다.

   다음 블로그 Git 저장소만 명시적인 예외로 허용한다.

   - `C:\Users\leeyj\Documents\genie4youu.github.io`
   - 이 경로 안에서는 블로그 글·이미지·설정 파일을 읽고 쓸 수 있으며 `git status`,
     `git add`, `git commit`, `git push` 등 블로그 배포 작업을 수행할 수 있다.
   - 작업 전에 `git rev-parse --show-toplevel`로 저장소 루트가 위 경로와 정확히 일치하는지 확인한다.
   - 블로그는 공개 저장소이므로 공개 자료나 사용자가 공개를 승인한 내용만 옮긴다.

   이 예외 외의 외부 경로는 계속 접근하지 않는다. 특히
   `C:\Users\leeyj\Documents\yj.lee` 는 회사 업무 기록이 들어 있는 별도 볼트이므로
   경로가 주어져도 읽거나 쓰지 않는다. `notes/`, `exchange/` 및 회사 자료를 블로그로
   자동 복사하지 않는다.

2. **`archive/initial_stateflow_demo/ai_stateflow_demo.slx` 를 새로 만들거나 덮어쓰지 않는다.**
   이미 만들어 검증을 마친 모델이다. 변경이 필요하면 `model_edit` 로 기존 파일을 편집한다.
   전체 재생성(`new_system` + 저장)은 하지 않는다.

3. **회사 업무 내용을 이 폴더에 옮겨 적지 않는다.**
   실습 예제는 공개 문서(MathWorks 등)나 직접 만든 것에서만 가져온다.
   출처를 댈 수 없는 설계 접근법은 쓰지 않는다.

## 환경

| 항목 | 값 |
| --- | --- |
| MATLAB | R2025b Update 5 |
| Simulink / Stateflow | 설치·라이선스 정상 |
| **Simulink Test** | **없음** — `model_test` 는 사용하지 않는다 |
| MATLAB 세션 | `--matlab-session-mode=existing` (실행 중인 세션에 연결) |

MATLAB 쪽 준비: MATLAB 명령창에서 `satk` 실행 (경로 등록은 `startup.m` 이 자동 처리).
MCP 연결이 안 되면 먼저 이것부터 확인한다.

## 알려진 함정

**1. `model_read` 전에 모델이 MATLAB 세션에 로드돼 있어야 한다.**

로드돼 있지 않으면 `MODEL_NOT_FOUND` 가 난다. 연결 장애가 아니다.
파일을 수정하지 않는 `load_system` 을 먼저 실행한다.

```matlab
load_system('archive/initial_stateflow_demo/ai_stateflow_demo.slx')
```

MATLAB을 새로 켤 때마다 다시 필요하다. 한 번 로드해두면 그 세션 동안은 유지된다.

**2. 한글 파일을 PowerShell 로 읽을 때 인코딩을 지정한다.**

이 폴더의 노트는 전부 UTF-8 한국어다. `Get-Content` 는 기본적으로 시스템 ANSI 코드페이지로
읽어서 한글이 `?????대뜑` 처럼 깨진다. 반드시 `-Encoding utf8` 을 붙인다.

```powershell
Get-Content -LiteralPath .\AGENTS.md -Raw -Encoding utf8
```

파일을 쓸 때도 마찬가지로 UTF-8 로 쓴다. 가능하면 PowerShell 대신 파일 읽기/쓰기 도구를 쓴다.

## 프로젝트 구조와 노트 작성

활성 프로젝트는 `projects/<project_name>/` 아래에 독립적으로 둔다. 각 프로젝트에는 코드와 모델뿐 아니라
목표, 이론, 설계 순서, 구현 방법, 검증, 결과, 회고와 공개 출처를 함께 둔다.

- `projects/<project_name>/docs/` — 정리된 이론·설계·검증·결과
- `projects/<project_name>/notes/prompts/` — 실제로 사용한 프롬프트 원본
- `projects/<project_name>/notes/experiments/` — 시행착오와 실패를 포함한 실행 기록
- `notes/` — 작업공간 전체에 공통인 구조·운영 기록만 보관
- `archive/` — 대체되었거나 중단된 이전 작업본. MATLAB 경로에 추가하지 않음

새 프로젝트는 `templates/matlab_study_project/` 구조를 기준으로 만들며, 가능하면
`new_matlab_study_project.m`을 사용한다.

## Stateflow 그래픽 공통 규칙

이 작업공간에서 새로 만들거나 수정하는 모든 Stateflow 차트는 해당 프로젝트의
`docs/STATEFLOW_GRAPHICAL_STANDARD.md`를 따른다. 새 프로젝트에는
`templates/matlab_study_project/docs/STATEFLOW_GRAPHICAL_STANDARD.md`가 자동으로
복사된다. 현재 검증된 참조 구현은
`projects/amr_robot_planning/docs/STATEFLOW_GRAPHICAL_STANDARD.md`와 그 문서에 연결된
레이아웃 스크립트·검사기·테스트다.

아래 위치·배율 프로필은 사용자가 매번 다시 말하지 않아도 **새 Stateflow 차트 생성의
기본 완료 조건**으로 적용한다. 새 프로젝트는 템플릿의
`study.stateflow.graphicalLayoutProfile`을 단일 기준으로 사용하고, 기존 프로젝트는 같은
필드를 가진 프로젝트 package 프로필을 둔다.

- Subchart 직접 자식 State의 로컬 시작점은 기본 `[100 120]`, 상단 복귀 lane이 필요한
  경우에만 `[100 200]`으로 한다. 허용 범위는 `minX=80..120`, `minY=100..200`이다.
- 부모 Chart에서 보이는 Subchart State의 `Position`과 저장된 `subviewS.pos`를 내부 자식
  정렬 영역으로 사용하지 않는다.
- State와 Transition 배치가 끝난 뒤 전체 로컬 graphics 기준 최소 60 px 여백과 페이지
  활용률 목표 `[0.90 0.82]`로 Subchart page를 정규화한다.
- `view(subchart); fitToView(subchart)` 후 최대 축 활용률은 0.70 이상, 가로는 0.93 이하,
  세로는 0.82 이하이어야 한다. 임의의 작은 ZoomFactor로 실패를 숨기지 않는다.
- 새 차트는 `scripts/layout_<model>.m` 마지막에 프로젝트용 display finalizer를 호출하고,
  저장·닫기·재열기 후 로컬 좌표, page rectangle, viewport 지속성과 논리·geometry 무변경을
  검사한다. 이 검사가 없으면 차트 생성을 완료로 보고하지 않는다.

- 논리 생성과 그래픽 레이아웃을 별도 단계로 수행한다.
- 기존 모델은 레이아웃 변경 전에 백업하고, State/Transition/Data/Event의 논리 서명을
  전후 비교한다.
- 검증 완료 원본은 직접 덮어쓰지 않고 별도 후보 `ModelPath`에서 작업한다. 전체 배치 반복은
  좌표 변경본에 누적하지 않고 원본에서 새 후보를 만든다.
- 정상 흐름은 상단, 예외·복구·실패 흐름은 하단에 두며 State 사이의 수평 80 px,
  수직 110 px 이상 여백을 기본값으로 사용한다.
- State의 `Position`과 `FontSize`, Transition의 `SourceOClock`,
  `DestinationOClock`, `MidPoint`, `LabelPosition`을 명시적으로 설계한다.
- Transition 라우팅은 충돌 없는 최단 경로를 우선하며 `직선 → 한 번 꺾는 직각형 경로 → 외곽 통로` 순으로 선택한다. 큰 원호와 S자 경로는 허용하지 않는다.
  각 행에는 `AdjacentHorizontal`, `AdjacentVertical`,
  `Bidirectional`, `LongOuter`, `SelfLoop`, `Default` 중 하나의 `RoutingType`이 있어야
  한다.
- 외곽 lane은 State envelope 및 다른 lane과 최소 40 px 떨어뜨리고 self-loop 포트는
  시계 눈금 기준 최소 2시간 분리한다. Junction은 의미 보존이 검증되는 마지막 수단으로만
  사용한다.
- 외곽 lane의 State envelope 최대 이격은 180 px, Subviewer의 State bounding-box 활용률은
  최소 0.50, 방향별 canvas 확장은 최대 180 px, 양방향 경로의 envelope 이탈은 최대
  120 px와 detour ratio 2.20을 기본 상한으로 사용한다.
- routing-only 작업은 State `Position`을 바꾸지 않는다. 전후 위치 변경 0건을 확인하며,
  State 이동이 필요하면 별도 State 배치 작업으로 분리한다.
- Transition의 Source, Destination, LabelString, outgoing 순서, `ExecutionOrder`와
  화면 전이 번호를 보존한다.
- `LabelString`은 공백과 줄바꿈까지 정확히 비교하며 레이아웃 작업에서 재서식하지 않는다.
- 새 차트에는 `scripts/layout_<model>.m`, 그래픽 검사기와 MATLAB 단위검사를 함께
  만든다. 이 산출물이 없거나 hard violation이 남아 있으면 차트 생성을 완료로 보고하지
  않는다.
- 미분류 경로, 전이·라벨 겹침, State 관통, 외곽 lane 40 px 위반, self-loop 2시간 위반,
  routing-only State 위치 변경과 의미 검증 없는 Junction 변경은 모두 0건이어야 한다.
- 렌더링 spline 부재로 두 선분 근사를 쓰는 path-path 경고만 SSID 쌍·이유·최종 화면을
  테스트와 결과 노트에 고정한 경우 예외 검토할 수 있다. State 관통과 모든 label 관련
  경고, hard/exact routing 위반은 예외 없이 0건이어야 한다.
- Update Diagram, 구조 검사, 관련 회귀 검증과 최종 육안 검토를 통과한 뒤에만 완료한다.
- 서브차트 좌표는 `Subviewer`별로 계산하며, 저장 후 모델을 닫고 다시 열어 State 위치,
  Transition geometry와 논리 서명이 그대로 유지되는지 재검증한다.
- `Auto Arrange`는 초안 보조, `fitToView`는 마지막 화면 맞춤 용도로만 사용한다.

## 교환 폴더

볼트와 파일을 주고받을 때는 `exchange/` 를 쓴다 (`exchange/_안내.md` 참고).

- `exchange/from-vault/` — 볼트에서 사람이 복사해온 학습 재료. 참고해도 된다.
- `exchange/to-vault/` — 볼트로 보낼 것을 모아두는 곳. 여기 파일을 만드는 것은 **제안**이며,
  실제로 옮기는 것은 사람이 한다. 볼트 경로에 직접 쓰려고 하지 않는다.

파일명은 `YYYY-MM-DD_주제.md` 형식. 노트 간 연결은 Obsidian `[[위키링크]]` 를 쓴다
(이 폴더가 Obsidian 볼트로 열려 있다).
