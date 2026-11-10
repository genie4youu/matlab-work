# Stateflow 그래픽 설계 표준

## 목적과 적용 범위

이 문서는 이 프로젝트에서 새로 만들거나 수정하는 모든 Stateflow 차트의 기본 그래픽
품질 기준이다. 차트는 논리 객체 생성만으로 완료되지 않는다. 상태 계층, 정상 흐름,
예외 흐름, 전이 우선순위와 조건을 사람이 화면에서 검토할 수 있도록 별도의 그래픽 설계와
검증을 수행한다.

다음 작업에 모두 적용한다.

- 새 Stateflow 차트 생성
- 기존 차트의 State 또는 Transition 추가
- 기존 차트의 레이아웃 보정
- 하위 상태, 서브차트 또는 병렬 상태 추가

레이아웃 작업에서는 State 이름과 액션, Transition 조건과 액션, 이벤트, 데이터, 계층,
Source와 Destination 및 실행 의미를 변경하지 않는다. 긴 액션을 함수 또는 graphical
function으로 옮기는 일은 별도의 논리 리팩터링으로 분리한다.

## 완료 정의와 필수 산출물

Stateflow 작업은 다음 순서가 모두 끝나야 완료다.

1. 원본 모델 백업과 논리 기준선 기록
2. State, Transition, Data, Event의 논리 구현
3. State 크기·위치와 Transition 경로·라벨의 그래픽 설계
4. 자동 겹침·간격·논리 보존 검사
5. Update Diagram, 구조 검사와 회귀 검증
6. 차트를 연 상태의 최종 육안 확인

새 차트에는 모델과 함께 다음 산출물을 만든다.

| 산출물 | 역할 |
| --- | --- |
| `scripts/layout_<model>.m` | 모든 State와 Transition의 그래픽 속성과 Transition `RoutingType`을 선언적으로 설정 |
| 프로젝트용 `inspectGraphicalLayout` 함수 | 겹침, 간격, `BadIntersection`, 경로와 텍스트 적합성 검사 |
| `tests/unit/StateflowGraphicalLayoutTest.m` | 검사기와 대상 차트의 재실행 가능한 완료 조건 |
| 결과 문서 또는 실험 노트 | 변경 좌표, 논리 동등성, 자동검사와 육안검토 결과 |

State 또는 Transition을 추가할 때도 레이아웃 명세와 테스트를 같은 변경에서 갱신한다.
레이아웃 스크립트가 다루지 않는 그래픽 객체가 있거나 hard violation이 남아 있으면 완료로
보고하지 않는다.

## 작업 전 보호 절차

기존 모델의 레이아웃을 바꾸기 전에 다음을 수행한다.

1. 모델 파일과 현재 변경 상태를 확인한다.
2. 원본 모델을 `work/backups/`에 타임스탬프를 붙여 복사한다.
3. State, Transition, Data와 Event의 논리 서명을 수집한다.
4. 기존 Update Diagram과 관련 검증이 통과하는지 확인한다.

검증 완료 원본에는 레이아웃을 직접 적용하지 않는다. 별도 후보 파일을 만들고 레이아웃
스크립트에 후보 `ModelPath`를 명시한다. 전체 배치를 반복할 때는 좌표가 바뀐 후보에 누적
적용하지 않고 원본에서 새 후보를 만들어 Subviewer 좌표 평행이동의 누적을 막는다.

최소 논리 서명은 다음 값을 포함한다.

| 객체 | 비교할 값 |
| --- | --- |
| State | 계층 경로, 이름, LabelString/액션, 부모, Decomposition |
| Transition | Source, Destination, LabelString, ExecutionOrder, 화면 전이 번호 |
| Data | 이름, Scope, Type, Port, 초기값 |
| Event | 이름, Scope, Trigger |

각 State에서 나가는 Transition은 평가 순서가 있는 목록으로도 저장한다. 그래픽 포트 위치를
바꾸면 암시적 전이 순서가 달라질 수 있으므로 객체 수가 같은 것만으로 동등하다고 판단하지
않는다.

## 공통 시각 구조

- 주 동작 흐름은 왼쪽에서 오른쪽으로 읽히게 배치한다.
- 정상 동작 상태는 위쪽 행에 둔다.
- 재계획, 복구, 중단과 실패 상태는 아래쪽 행에 둔다.
- 정상 흐름과 예외 흐름 사이에는 명확한 빈 전이 통로를 둔다.
- 전이선이 관계없는 State 내부를 통과하지 않게 한다.
- 상태 경계 기준 최소 수평 여백은 80 px, 최소 수직 여백은 110 px다.
- 긴 액션이나 라벨이 있으면 글꼴을 줄이지 말고 State와 통로를 더 넓힌다.

기본적인 두 행 구조는 다음과 같다. 실제 State 이름, 개수와 전이 방향은 현재 논리를
유지하며 위치와 통로만 이 패턴에 맞춘다.

```text
정상 흐름
Idle  ─────→  Prepare  ─────→  Active

예외·복구 흐름
Retry ─────→  Recovery ─────→  Failed
```

## State 배치 규칙

- 모든 `Stateflow.State.Position`을 명시적으로 설정한다.
- State 글꼴 크기는 기본 10으로 통일한다.
- State 이름과 모든 액션이 경계 안에 완전히 보여야 한다.
- `entry`, `during`, `exit` 액션은 각각 별도 줄에 둔다.
- 새 액션은 한 줄에 하나의 명령이 보이도록 세미콜론 뒤에서 줄을 나눈다.
- 레이아웃만 바꾸는 경우 실행 표현식을 변경하지 않는다. 공백이나 줄바꿈을 정리했다면
  정규화한 액션 문자열을 전후 비교한다.
- 모든 State의 `BadIntersection`이 `false`인지 검사한다.

## Transition 배치와 실행 순서 보존

각 Transition은 다음 그래픽 속성을 의도적으로 설정한다.

| 속성 | 용도 |
| --- | --- |
| `SourceOClock` | Source 경계의 출발 위치 |
| `DestinationOClock` | Destination 경계의 도착 위치 |
| `MidPoint` | 다른 State를 피하는 전이 통로 |
| `LabelPosition` | 조건·액션 라벨의 독립 배치 |
| `FontSize` | 전이 라벨 글꼴 크기, 기본 9 |

기본 전이는 Source가 없으므로 `SourceOClock`을 강제로 지정하지 않는다. 모든 Transition
레이아웃 행에는 아래 분류 중 하나의 `RoutingType`을 반드시 기록한다.
라우팅 테이블의 최소 열은 객체 식별자, `RoutingType`, `SourceOClock`,
`DestinationOClock`, `MidPoint`, `LabelPosition`, `FontSize`다.

`SourceOClock`, `DestinationOClock`과 `MidPoint`는 서로 결합되어 있다. Stateflow가
한 속성을 바꿀 때 다른 접점이나 경유점을 다시 계산할 수 있으므로 기본 설정 순서는 다음과
같이 한다.

1. `DestinationOClock`
2. `SourceOClock`
3. `MidPoint`
4. 실제 `SourceEndpoint`, `MidPoint`, `DestinationEndpoint` 재확인

도착 포트가 더 중요한 전이는 레이아웃 명세에 예외임을 표시하고 Source 다음 Destination을
설정할 수 있다. 어느 순서를 사용해도 요청 좌표만 신뢰하지 않고 실제 endpoint와 경로를
검사한다.

다음 문장은 모든 차트의 필수 라우팅 원칙이다.

> **충돌 없는 최단 경로를 우선하고, 직선 → 한 번 꺾는 직각형 경로 → 외곽 통로 순으로 선택한다.**

Stateflow 일반 Transition은 한 개의 `MidPoint`를 기준으로 spline을 렌더링하므로 완전한
다중 구간 직교선을 직접 표현하지 못한다. 마주 보는 포트의 직선을 먼저 사용하고, State를
피해야 할 때만 짧은 단일-bend 경로를 사용한다. 큰 원호와 S자 경로는 허용하지 않으며,
시각적인 꺾임만 만들기 위한 Junction은 추가하지 않는다.

| RoutingType | 적용 대상 | OClock 원칙 | MidPoint와 경로 | 라벨 원칙 |
| --- | --- | --- | --- | --- |
| `AdjacentHorizontal` | 같은 행의 인접 State 간 단방향 전이 | 좌→우 3→9, 우→좌 9→3 기본 | 짧은 수평 직선 | 직선 위쪽 |
| `AdjacentVertical` | 같은 열의 인접 State 간 단방향 전이 | 상→하 6→12, 하→상 12→6 기본 | 짧은 수직 직선 | 좌우 중 빈 공간 |
| `Bidirectional` | 같은 State 쌍의 양방향 전이 | 두 방향 모두 가장 가까운 별도 포트 | 주 방향은 직선, 반대 방향은 최소 오프셋의 짧은 단일-bend 경로 | 두 경로의 서로 반대쪽 |
| `LongOuter` | 다른 State를 가로지르는 장거리 복귀·실패·중단 | 가장 가까운 차트 외곽을 향하는 포트 | sibling State envelope에서 최소 40 px 떨어진 외곽 lane | lane의 긴 빈 구간 |
| `SelfLoop` | Source와 Destination이 같은 전이 | 포트는 시계 눈금 기준 최소 2시간 간격, 위쪽은 11→1 기본 | State 바깥의 부드러운 loop | loop 바깥쪽 |
| `Default` | Source가 없는 기본 전이 | Source 미설정, Destination 12시 우선 | 대상 State 바로 위의 짧은 경로 | 대상 State 위쪽 |

같은 Source에서 출발하는 실제 endpoint는 최소 30 px 분리한다. 여러 `LongOuter` 경로가
있으면 첫 lane은 State envelope에서 최소 40 px, lane 중심선끼리도 최소 40 px 떨어뜨린다.
State envelope에서 180 px보다 멀리 보내지는 않는다. `Bidirectional` 경로는 State
envelope 바깥으로 최대 120 px, 두 선분 근사 detour ratio는 최대 2.20을 기본 상한으로
사용한다. 공간이 부족하면 외곽 lane을 압축하지 않고 별도 State 배치 작업에서 부모 영역을
넓힌다.
모든 `MidPoint`는 관계없는 State를 피하고 모든 `LabelPosition`은 State, 라벨과 전이선이
없는 빈 공간에 직접 지정한다.

`SourceOClock` 변경은 암시적 전이 평가 순서를 바꿀 수 있다. 따라서 레이아웃 전후에 다음을
반드시 비교한다.

- Source와 Destination
- 조건과 액션을 포함한 `LabelString`
- 각 State의 outgoing Transition 순서
- `ExecutionOrder`와 화면에 표시되는 전이 번호

순서가 달라졌다면 저장 전에 기존 값을 복원한다. 실행 순서를 확실히 보존할 수 없는 포트
이동은 적용하지 않는다.

`LabelString`은 공백과 줄바꿈까지 정확히 비교한다. 레이아웃 작업에서 기존 상태 액션이나
전이 라벨을 보기 좋게 만들기 위한 재서식을 함께 수행하지 않는다.

### Junction 사용 제한

`Stateflow.Junction`은 단순한 그래픽 waypoint가 아니다. `MidPoint`와 외곽 lane만으로
경로를 만들 수 없는 경우의 마지막 수단이며 routing-only 작업에서는 추가하거나 삭제하지
않는다. 꼭 필요하면 별도의 논리 변경으로 분리하고 조건 평가, action, outgoing 순서,
`ExecutionOrder`, 화면 전이 번호와 회귀 동작의 의미 보존을 증명한다. 증명할 수 없으면
Junction을 사용하지 않는다.

### routing-only 작업

routing-only 작업에서는 모든 State의 `Position`을 작업 전에 저장하고 작업 후 정확히
비교한다. `Auto Arrange`, State 이동·크기 변경과 State label 재서식을 금지하고
Transition의 OClock, `MidPoint`, `LabelPosition`, `FontSize`와 라우팅 테이블만 수정한다.
State를 움직이지 않고 기준을 만족할 수 없다면 별도의 State 배치 작업으로 분리한다.
routing-only 작업의 State `Position` 변경 허용 건수는 0건이다.

## Subviewer 좌표와 저장 후 재검증

Stateflow의 서브차트는 각 `Subviewer`마다 독립적인 그래픽 좌표계를 사용한다. 따라서
상위 차트 좌표와 서브차트 좌표를 한 좌표계처럼 계산하지 않는다.

검증된 위치·배율 수치는 `study.stateflow.graphicalLayoutProfile`을 단일 기준으로 사용한다.

1. 차트, 직접 자식 객체가 있는 Composite State와 모든 Subchart를 재귀 수집하고 가장 깊은
   scope부터 처리한다.
2. State와 Transition을 `Subviewer`별 scope로 묶는다. 부모 Chart에서 보이는 Subchart
   State의 `Position`과 현재 `subviewS.pos`를 내부 자식의 정렬 영역으로 사용하지 않는다.
3. Subchart의 직접 자식 State bounding box는 로컬 `minX=80..120`, `minY=100..200`에 둔다.
   일반 시작점은 `[100 120]`이고 상단 복귀 lane이 필요한 scope만 `[100 200]`을 사용한다.
4. State 배치가 끝난 scope마다 즉시 Transition endpoint, midpoint와 label을 다시 계산한다.
   기존 Transition 좌표의 평행이동만으로 레이아웃을 끝내지 않는다.
5. routing-only 작업에서는 State를 이동하지 않는다. 별도의 State 배치 작업에서 전체 scope를
   평행이동했다면 같은 offset을 적용한 뒤 실제 endpoint, midpoint와 label을 재검사한다.
6. 배치 직후의 메모리 상태만 믿지 않고 모델을 저장한 뒤 닫고 다시 열어 State 위치,
   Transition geometry와 논리 서명을 비교한다.
7. 모든 scope의 검증이 끝난 뒤 `study.stateflow.finalizeSubviewerDisplay(ModelPath)`를
   호출한다. 이 함수는 page metadata만 정규화하고, `view`/`fitToView`, 저장·닫기·재열기,
   viewport 지속성과 논리·geometry 무변경을 검사한다.
8. 저장 또는 재열기 검증이 실패하면 작업 전 백업본으로 복구한다.

각 Subviewer에서 State bounding box 면적이 전체 그래픽 bounding box에서 차지하는 비율은
최소 0.50, State envelope의 방향별 그래픽 확장은 최대 180 px로 제한한다. 요청 좌표가
아니라 저장 후 다시 읽은 endpoint, midpoint와 label 좌표로 계산한다.

`subviewS.pos`는 State 배치 영역이 아니라 Space/Fit이 맞추는 저장 페이지다. State와
Transition 배치가 확정된 다음 전체 graphical bounding box를 기준으로 최소 여백 60 px와
목표 페이지 활용률 `가로 0.90 / 세로 0.82`가 되도록 별도로 정규화한다. R2025b에서 page
rectangle은 공개 API로 쓸 수 없으므로, 모델을 닫은 상태에서 대상 Chart XML의 해당
Subchart `subviewS.pos`만 변경한다. 변경 전후 전체 논리 서명과 객체 geometry가 같아야 한다.

## 차트 폰트와 화면

- Chart의 State 기본 글꼴 크기는 10으로 설정한다.
- Chart의 Transition 기본 글꼴 크기는 9로 설정한다.
- 텍스트를 맞추려고 글씨를 과도하게 축소하지 않는다.
- `Auto Arrange`는 최초 배치 초안에만 사용할 수 있다.
- 모든 배치와 검증이 끝난 뒤에만 차트를 열고 `fitToView`를 실행한다.
- `fitToView`는 화면 맞춤일 뿐 객체 배치를 대신하지 않는다.
- `view(subchart); fitToView(subchart)` 뒤 최대 축 콘텐츠 활용률은 0.70 이상이어야 한다.
  가로 활용률은 0.93, 세로 활용률은 0.82를 넘지 않아야 하며 그래픽이 page 밖으로 나가면
  안 된다. 임의의 작은 ZoomFactor로 과대 page를 숨기지 않는다.
- 절대 표시 픽셀은 편집기 창 크기와 도킹 상태에 따라 달라지므로 hard 기준으로 쓰지 않는다.
  저장·재열기한 page와 graphical bounding box의 비율을 hard 기준으로 사용한다.
- `sfprint(..., wholeChart=true)`는 실제 객체보다 큰 편집 작업면을 출력할 수 있으므로, PNG의
  빈 배경만으로 쏠림을 판정하지 않고 좌표 기반 canvas 지표와 편집기 화면을 함께 본다.

## 반복 작업 순서

한 번의 좌표 지정으로 끝내지 않고 다음 순서를 반복한다.

1. State 크기와 위치 배치
2. Transition 시작점과 도착점 배치
3. `MidPoint`를 사용한 빈 통로 배치
4. Transition 라벨 배치
5. 자동 겹침·교차 검사
6. 차트를 열어 육안 확인
7. 좌표 미세 조정

## 완료 검증 기준

그래픽 검사 결과는 다음 기준을 만족해야 한다.

- 모든 State의 `BadIntersection == false`
- State–State 겹침 0건
- State–Transition 라벨 겹침 0건
- Transition 라벨끼리의 겹침 0건
- Transition 라벨과 관계없는 전이선의 겹침 0건
- 전이선이 관계없는 State 내부를 통과하는 경우 0건
- 미분류 Transition 또는 `RoutingType` 누락 0건
- `AdjacentHorizontal`·`AdjacentVertical` 정상 진행이 직선이 아닌 경우 0건
- 정상 진행 직선과 반대 방향 곡선의 겹침 0건
- `LongOuter` lane의 40 px 여백 위반 0건
- `LongOuter` lane의 180 px 최대 이격 위반 0건
- Subviewer State bounding-box 활용률 0.50 미만 0건
- State envelope 방향별 canvas 확장 180 px 초과 0건
- `Bidirectional` envelope 이탈 120 px 또는 detour ratio 2.20 초과 0건
- `SelfLoop` 포트의 2시간 간격 위반 0건
- routing-only 작업의 State `Position` 변경 0건
- 의미 보존 검증 없는 Junction 추가·삭제 0건
- State 경계 밖으로 잘리는 이름 또는 액션 0건
- 같은 Source의 전이 시작점 간격 기준 충족
- 모든 State와 Transition이 레이아웃 명세에 포함됨

자동 검사만으로 곡선과 텍스트의 실제 가독성을 완전히 판단할 수 없으므로 정상 상단·예외
하단 분리, 읽기 방향, 라벨 간격과 텍스트 잘림을 화면에서 다시 확인한다.

렌더링 spline을 API로 얻을 수 없어 path–path 검사를 endpoint–midpoint 두 선분으로
근사한 경우, 남은 경고를 자동 성공으로 숨기지 않는다. 0건으로 줄이지 못한 path–path
경고만 Transition 식별자 쌍, 이유와 최종 화면을 테스트와 결과 노트에 고정해 예외 검토할
수 있다. State 관통, label–State, label–label, label–path와 exact routing 경고는 반드시
0건이어야 한다.

논리와 실행 검증은 다음 기준을 만족해야 한다.

- 레이아웃 전후 논리 서명과 outgoing 순서 동일
- Update Diagram 오류 없음
- 구조 검사 오류 없음
- 관련 MATLAB 단위검사와 시나리오 회귀 통과
- 레이아웃 전후 관측 가능한 동작 동일

Simulink Test가 설치되지 않은 환경에서는 `model_test` 대신 MATLAB `assert`와
`matlab.unittest` 기반 검증을 사용한다.

## 결과 기록

결과 문서에는 최소한 다음 세 표를 남긴다.

### State 변경표

| 계층 경로 | 변경 전 Position | 변경 후 Position | FontSize | 비고 |
| --- | --- | --- | ---: | --- |
| 예시 | `[x y w h]` | `[x y w h]` | 10 | 정상 흐름 상단 |

### Transition 배치표

| Source → Destination | RoutingType | SourceOClock | DestinationOClock | MidPoint | LabelPosition | 순서 보존 |
| --- | --- | ---: | ---: | --- | --- | --- |
| 예시 | `AdjacentHorizontal` | 값 | 값 | `[x y]` | `[x y w h]` | PASS |

### 검증 결과표

| 검증 | 결과 | 증거 |
| --- | --- | --- |
| 논리 서명 비교 | PASS/FAIL | 비교 파일 또는 실행 결과 |
| 그래픽 검사 | PASS/FAIL | hard violation과 advisory 건수 |
| Update Diagram | PASS/FAIL | 실행 결과 |
| 회귀 검증 | PASS/FAIL | 테스트와 시나리오 결과 |
| 최종 육안 확인 | PASS/FAIL | 확인한 차트와 남은 한계 |

남은 교차나 가독성 한계가 있으면 성공으로 숨기지 않고 위치와 이유를 기록한다.
