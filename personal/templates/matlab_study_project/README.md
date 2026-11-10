# 프로젝트 제목

이 문서는 프로젝트의 첫 화면이다. 다음 내용을 짧게 요약한다.

- 공부하려는 문제와 동기
- 최종적으로 만들거나 검증할 대상
- 사용하는 MATLAB 제품
- 현재 진행 상태

## 빠른 시작

처음에는 [`00_여기서_시작.md`](00_여기서_시작.md)를 읽는다. MATLAB에서는 이 프로젝트의
`.prj` 파일만 연 뒤 대표 명령을 실행한다.

```matlab
% 대표 실행 명령
```

## 학습 문서

| 내용 | 문서 |
| --- | --- |
| 전체 학습·개발 순서 | [Learning Roadmap](docs/LEARNING_ROADMAP.md) |
| 이론과 핵심 개념 | [Theory Index](docs/THEORY_INDEX.md) |
| 시스템 설계 | [Architecture](docs/ARCHITECTURE.md) |
| 설계 선택의 이유 | [Decisions](docs/DECISIONS.md) |
| 검증 기준과 방법 | [Verification](docs/VERIFICATION.md) |
| 실행 결과 | [Results](docs/RESULTS.md) |
| 한계와 회고 | [Retrospective](docs/RETROSPECTIVE.md) |
| 공개 참고 자료 | [Sources](docs/references/sources.md) |

문서를 쓰는 공통 규칙은 [문서 안내](docs/README.md)를 참고한다.

## 폴더 구조

```text
project_name/
├─ 00_여기서_시작.md        사용자가 처음 여는 한 페이지 안내
├─ README.md
├─ AGENTS.md                 Codex 프로젝트 규칙
├─ ProjectName.prj           MATLAB Project 파일
├─ project.code-workspace    VS Code 프로젝트 설정
├─ docs/                     이론·설계·검증·결과
│  ├─ stages/                실제 학습 순서
│  ├─ references/            공개 출처
│  └─ templates/             단계·실험 기록 양식
├─ notes/
│  ├─ prompts/               실제 프롬프트
│  └─ experiments/           시행착오와 실행 기록
├─ models/                   Simulink·Stateflow 모델
├─ src/                      재사용 가능한 MATLAB 코드
├─ scripts/                  실행·생성·검증 진입점
├─ tests/                    자동검사
├─ data/                     입력과 검증 기준 데이터
├─ results/                  선별해 보존한 결과
└─ work/                     캐시·코드 생성물, Git 제외
```

새 프로젝트 생성 함수는 기본적으로 `main` 브랜치의 로컬 Git 저장소도 초기화한다.
원격 저장소와 공개·비공개 설정은 자동으로 만들지 않는다.

이 폴더는 항상 작업공간의 `projects/project_name/`에 위치한다. 다른 프로젝트는 부모
`projects/` 아래의 형제 폴더이며, 코드·모델·MATLAB path와 Git 이력을 공유하지 않는다.

## 상태

- 현재 단계:
- 완료한 항목:
- 다음 작업:
