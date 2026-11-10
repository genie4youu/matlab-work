# Models

Simulink·Stateflow 모델을 둔다. 모델 이름은 작업공간의 다른 프로젝트와 충돌하지 않게 고유하게 정한다.

모델이 둘 이상이면 `current`, `versions`처럼 상태를 전역 폴더로 나누지 않고 모델 종류별로
먼저 묶는다.

```text
models/
├─ model_family_a/
│  ├─ model_a.slx            현재 정식 파일
│  ├─ versions/              v01, v02, v03 변경 이력
│  └─ comparison/            비교 설명·명령·검토 화면
└─ model_family_b/
   └─ model_b.slx
```

- 의미 있는 변경본은 `v01`, `v02a`, `v02b`처럼 순서가 보이게 보존한다.
- 비교 함수는 가능하면 `versions`의 실제 모델을 직접 열고 별칭 복사본을 만들지 않는다.
- 검증을 마친 정식 파일은 요청 없이 덮어쓰거나 전체 재생성하지 않는다.
- 하위 폴더를 만들면 모델 참조가 필요한 각 폴더를 MATLAB Project path에 별도로 추가한다.
