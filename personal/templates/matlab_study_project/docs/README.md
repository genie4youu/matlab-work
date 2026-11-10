# 학습 문서 작성 규칙

이 프로젝트의 문서는 코드 설명서이면서 학습 과정의 기록이다.

## 기본 흐름

```text
목표 설정
→ 이론과 핵심 개념
→ 요구사항과 완료 조건
→ 설계 순서와 선택 근거
→ MATLAB/Simulink/Stateflow 구현
→ 자동검증과 시나리오 실행
→ 결과 분석
→ 한계·회고·다음 단계
```

## 문서 역할

| 문서 | 답해야 하는 질문 |
| --- | --- |
| `LEARNING_ROADMAP.md` | 무엇을 어떤 순서로 공부하고 구현하는가? |
| `THEORY_INDEX.md` | 알아야 할 이론과 개념은 무엇이며 어디에 쓰이는가? |
| `ARCHITECTURE.md` | 시스템을 어떤 구성요소와 인터페이스로 나눴는가? |
| `DECISIONS.md` | 여러 방법 중 무엇을 선택했고 이유는 무엇인가? |
| `VERIFICATION.md` | 완료를 어떤 입력·지표·기준으로 판단하는가? |
| `RESULTS.md` | 실제 실행 결과는 어떠했고 기대와 어떻게 달랐는가? |
| `RETROSPECTIVE.md` | 한계, 실패, 배운 점과 다음 개선은 무엇인가? |
| `references/sources.md` | 이론과 방법의 공개 출처는 무엇인가? |
| `STATEFLOW_GRAPHICAL_STANDARD.md` | Stateflow의 상태·전이·라벨을 어떤 기준으로 배치하고 검증하는가? |

## 단계 폴더

`stages/NN_topic/`마다 다음 네 문서를 기본으로 둔다.

1. `00_overview.md` — 목표, 선행 지식, 산출물과 완료 조건
2. `01_theory.md` — 수식, 개념, 가정과 출처
3. `02_design_and_implementation.md` — 설계 순서, 대안, 구현과 검증 방법
4. `03_results.md` — 실행 결과, 실패, 해석과 다음 단계

새 단계는 `templates/STAGE_TEMPLATE.md`를 복사해 시작한다.

## 기록 분리

- 설명이 정리된 지식은 `docs/`에 둔다.
- 실제 프롬프트 원문은 `notes/prompts/`에 둔다.
- 시행착오와 오류 원문은 `notes/experiments/`에 둔다.
- 실행 중 생긴 임시 출력은 `work/`에 둔다.
- 반복 검증에 필요한 기준 결과만 검토 후 `data/` 또는 `results/`에 보존한다.

Stateflow를 사용하는 프로젝트에서는 논리 구현과 그래픽 배치를 별도 단계로 기록하고,
레이아웃 전후 논리 동등성 및 그래픽 검사 결과를 `RESULTS.md` 또는 단계 결과 문서에 남긴다.
