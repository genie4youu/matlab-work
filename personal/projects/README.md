# Projects — 독립 MATLAB 프로젝트 목록

이 폴더는 하나의 MATLAB Project가 아니라 여러 독립 프로젝트를 담는 컨테이너다.
각 직접 하위 폴더가 하나의 프로젝트이며, 자체 README, MATLAB Project, 코드, 모델, 문서,
검사와 Git 이력을 가진다.

## 현재 프로젝트

| 상태 | 폴더 | 시작 파일 | 내용 |
| --- | --- | --- | --- |
| 활성 | `amr_robot_planning/` | [`00_여기서_시작.md`](amr_robot_planning/00_여기서_시작.md) | 실내 배송 AMR의 MATLAB·Simulink·Stateflow 학습 프로젝트 |

향후 프로젝트는 다음처럼 같은 깊이에 추가한다.

```text
projects/
├─ README.md
├─ amr_robot_planning/
├─ future_project_a/
└─ future_project_b/
```

## 경계 규칙

1. `projects/` 바로 아래에는 프로젝트 폴더와 이 목록만 둔다.
2. 프로젝트 이름은 영문 소문자 `snake_case`를 사용한다.
3. 각 프로젝트는 자체 `.prj`와 로컬 Git 저장소를 가지며 다른 프로젝트의 파일을 직접 참조하지 않는다.
4. `projects/` 전체를 MATLAB path에 재귀적으로 추가하지 않는다. 사용할 프로젝트의 `.prj`만 연다.
5. 공통 템플릿은 `../templates/`, 작업공간 공통 기록은 `../notes/`에 둔다.
6. 완료·중단·대체된 프로젝트는 `../archive/`로 옮긴다.

## 프로젝트 하나의 표준 내부 구조

```text
project_name/
├─ 00_여기서_시작.md     사람이 처음 여는 안내
├─ README.md              목표·현재 상태·대표 실행
├─ ProjectName.prj        이 프로젝트만 여는 MATLAB Project
├─ models/                프로젝트 모델
├─ scripts/               사용자가 실행하는 명령
├─ src/                   재사용 MATLAB 코드
├─ tests/                 자동검사
├─ docs/                  이론·설계·검증·결과
├─ data/                  입력·검증 기준 데이터
├─ requirements/          요구사항이 있을 때만 사용
├─ notes/                 이 프로젝트의 프롬프트·실험 기록
├─ results/               실행 결과, 보통 Git 제외
├─ work/                  백업·캐시·중간 산출물, Git 제외
└─ resources/, slprj/     MATLAB 생성·관리 폴더
```

`models`, `scripts`, `src`, `tests`, `docs`, `data`는 역할이 명확한 표준 개발 폴더라 프로젝트마다
유지한다. `requirements`는 필요한 프로젝트에만 만들며, `work`, `resources`, `slprj`는 사용자가
직접 탐색할 대상이 아니다.

## 새 프로젝트 만들기

작업공간 루트에서 실행한다.

```matlab
new_matlab_study_project("new_project_name")
```

생성 결과는 항상 `projects/new_project_name/`이며 기존 프로젝트 내부에는 만들지 않는다.
