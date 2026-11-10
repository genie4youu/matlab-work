# MATLAB 학습 프로젝트 작업공간

> 📦 **2026-11-10 이동:** `C:\Users\leeyj\stateflow-ai-practice` → `C:\Users\leeyj\matlab-work\personal\`.
> 회사 업무(`matlab-work` 의 나머지)와 한 폴더에 두되 칸을 나눴다. 규칙은 [AGENTS.md](AGENTS.md) 그대로다.
> 업무 MATLAB 의 `startup.m` 은 `personal\` 을 자동 경로 등록에서 뺀다 — 실습 프로젝트는 각자의 `.prj` 로 연다.
> 옮기기 전 안쪽 git 이력(AMR · dock_test)은 `C:\Users\leeyj\_백업\2026-11-10_stateflow-ai-practice_git\*.bundle` 에 있다.

이 폴더는 하나의 거대한 MATLAB 프로젝트가 아니라, 여러 학습 프로젝트를 같은 규칙으로 관리하는 작업공간이다.
실행 코드만 모으는 것이 아니라 프로젝트마다 이론, 설계 순서, 구현 방법, 검증 결과와 회고까지 함께 보존한다.

## 현재 프로젝트

| 상태 | 프로젝트 | 내용 |
| --- | --- | --- |
| 활성 | [Indoor Delivery AMR](projects/amr_robot_planning/00_여기서_시작.md) | MATLAB, Simulink, Stateflow로 구현한 실내 배송 AMR 학습 프로젝트 |
| 보관 | [초기 Stateflow 데모](archive/initial_stateflow_demo/README.md) | MATLAB MCP 연결과 기본 모델 읽기 확인에 사용한 최초 모델 |
| 보관 | [이전 AMR 작업본](archive/indoor_delivery_amr/ARCHIVED.md) | 공개용 정리 이전의 작업 폴더 스냅샷 |

[`projects/`](projects/README.md)는 독립 프로젝트를 담는 컨테이너다. AMR은 그 아래의 첫 번째
프로젝트일 뿐이며, 새 프로젝트는 `projects/<new_project>/`로 같은 깊이에 추가한다.
완료·중단·대체된 작업본은 `archive/`로 옮겨 MATLAB 경로와 검색 범위가 섞이지 않게 한다.

## 프로젝트 하나가 포함해야 하는 것

각 `projects/<project_name>/`은 다음 질문에 독립적으로 답할 수 있어야 한다.

1. 무엇을 왜 공부하는가?
2. 필요한 이론과 핵심 개념은 무엇인가?
3. 어떤 순서와 구조로 설계했는가?
4. MATLAB/Simulink/Stateflow로 어떻게 구현했는가?
5. 무엇으로 동작을 검증했는가?
6. 결과와 한계, 다음 개선점은 무엇인가?
7. 어떤 공개 자료를 참고했는가?

표준 시작 구조는 [MATLAB 학습 프로젝트 템플릿](templates/matlab_study_project/README.md)에 있다.
현재 도구 설치와 적용 판단은 [개발환경 점검](notes/2026-07-24_개발환경_점검.md)에 기록했다.

## 새 프로젝트 시작

MATLAB Current Folder를 이 작업공간 루트로 설정하고 다음을 실행한다.

```matlab
project = new_matlab_study_project("project_name");
```

프로젝트 이름은 영문 소문자 `snake_case`를 사용한다. 이 함수는 템플릿을
`projects/project_name/`으로 복사하고 정식 MATLAB Project를 만든 뒤, 소스·모델·스크립트
폴더와 프로젝트 전용 `work/` 캐시를 설정하고 로컬 Git 저장소를 초기화한다.
기존 폴더나 파일은 덮어쓰지 않는다.

Git 초기화를 원하지 않을 때만 다음처럼 지정한다.

```matlab
project = new_matlab_study_project("project_name", InitializeGit=false);
```

## 작업공간 구조

```text
matlab-work/personal/        (옛 stateflow-ai-practice/)
├─ README.md
├─ AGENTS.md
├─ new_matlab_study_project.m
├─ projects/                  활성 학습 프로젝트
│  ├─ README.md               프로젝트 목록과 경계 규칙
│  ├─ amr_robot_planning/
│  └─ future_project/
├─ templates/                 새 프로젝트 표준 골격
│  └─ matlab_study_project/
├─ archive/                   읽기 전용에 가까운 이전 작업본
├─ notes/                     작업공간 자체의 운영 기록
└─ exchange/                  사람이 확인하는 수동 교환 영역
```

프로젝트 고유 프롬프트와 실험 기록은 루트 `notes/`가 아니라 해당 프로젝트의
`notes/prompts/`, `notes/experiments/`에 둔다. 루트 `notes/`에는 작업공간 구조와 운영 규칙처럼
여러 프로젝트에 공통인 기록만 둔다.

각 프로젝트의 `AGENTS.md`는 Codex 작업 규칙, `.code-workspace`는 VS Code 탐색·검색 제외 항목과
권장 확장을 정의한다. Obsidian 코어 Templates는 `templates/obsidian/`을 사용한다.
