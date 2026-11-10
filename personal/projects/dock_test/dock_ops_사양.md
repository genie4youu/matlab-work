# 사양표 — dock_ops (AMR 도킹 감독, 실습)

- 대상: `dock_ops`
- 형식: `emit_transtable` 이 내는 전이표와 같다(§1). 사양에만 있는 절은 §0 인터페이스 · §5 금지 조건 · §6 수용 시험.

## 0. 인터페이스

| 이름 | 방향 | 타입 | 범위/단위 | 설명 |
| --- | --- | --- | --- | --- |
| cmd | 입력 | uint8 | 0/1 | 도킹 명령 |
| dist | 입력 | double | m | 도크까지 거리 |
| aligned | 입력 | boolean | | 정렬 완료 |
| soc | 입력 | double | % | 배터리 |
| timeout | 입력 | boolean | | 단계 시간 초과 |
| reset | 입력 | boolean | | 고장 해제 |
| cmd_out | 출력 | uint8 | 0~3 | 0 정지 · 1 접근 · 2 정렬 · 3 충전 |

---

## 1. `dock_ops/Supervisor`

### 1.1 Chart

| 항목 | 값 | C 로 옮길 때 |
| --- | --- | --- |
| Decomposition | `EXCLUSIVE_OR` | 배타 — 활성 State 하나만 |

### 1.2 State 계층

| 경로 | 깊이 | 자식분해 | 실행순서 | 하위 |
| --- | --- | --- | --- | --- |
| `Align` | 0 | EXCLUSIVE_OR | 0 | 0 |
| `Approach` | 0 | EXCLUSIVE_OR | 0 | 0 |
| `Charging` | 0 | EXCLUSIVE_OR | 0 | 0 |
| `Fault` | 0 | EXCLUSIVE_OR | 0 | 0 |
| `Idle` | 0 | EXCLUSIVE_OR | 0 | 0 |

### 1.3 State Action (원문)

**`Align`**

```
Align
en: cmd_out = 2;
```

**`Approach`**

```
Approach
en: cmd_out = 1;
```

**`Charging`**

```
Charging
en: cmd_out = 3;
```

**`Fault`**

```
Fault
en: cmd_out = 0;
```

**`Idle`**

```
Idle
en: cmd_out = 0;
```

### 1.4 전이표

#### 1.4.1 초기 진입 (default transition 1개)

| # | 목적지 | 종류 | 도달하는 State | 조건/액션 |
| --- | --- | --- | --- | --- |
| 1 | `Idle` | State | `Idle` |  |

#### 1.4.2 전이 (7개) — 실행순서가 곧 if 의 순서다

| Source | → | Destination | 순서 | 조건/액션 |
| --- | --- | --- | --- | --- |
| `Align` | → | `Charging` | 1 | `[aligned]` |
| `Align` | → | `Fault` | 2 | `[timeout]` |
| `Approach` | → | `Align` | 1 | `[dist < 0.5]` |
| `Approach` | → | `Fault` | 2 | `[timeout \|\| dist > 5]` |
| `Charging` | → | `Idle` | 1 | `[soc >= 100 \|\| cmd == 0]` |
| `Fault` | → | `Idle` | 1 | `[reset]` |
| `Idle` | → | `Approach` | 1 | `[cmd == 1]` |

---

## 5. 금지 조건

| # | 문장 | 검사 방법 |
| --- | --- | --- |
| 1 | Charging 은 Align 을 거치지 않고 진입할 수 없다 | §1.4.2 에서 Destination=Charging 인 행의 Source 가 Align 뿐인가 |
| 2 | Fault 에서는 reset 없이 나갈 수 없다 | Source=Fault 인 행이 `[reset]` 하나뿐인가 |

## 6. 수용 시험

| # | 입력 시퀀스 | 기대 |
| --- | --- | --- |
| 1 | cmd=1 → dist 1.0→0.3 → aligned=1 → soc=100 | Idle → Approach → Align → Charging → Idle, cmd_out 0·1·2·3·0 |
| 2 | cmd=1 → timeout=1 → reset=1 | Idle → Approach → Fault → Idle |
