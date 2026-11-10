# 00 — 프로젝트 구조 구현과 검증

## 설계 순서

1. 프로젝트 목표와 완료 조건을 정한다.
2. 이론·설계·구현·검증 문서의 위치를 만든다.
3. `src/`, `models/`, `scripts/`, `tests/`, `data/`의 역할을 구분한다.
4. MATLAB Project에 파일을 등록한다.
5. 코드와 모델을 해석하는 데 필요한 폴더만 프로젝트 경로에 추가한다.
6. `work/`를 캐시·코드 생성 폴더로 지정한다.
7. 프로젝트 검사와 대표 실행 명령을 확인한다.

## 구현 기록

- 프로젝트 이름:
- 경로 항목:
- 캐시 위치:
- 대표 실행 파일:
- 대표 검증 파일:

## 검증 명령

```matlab
project = currentProject;
results = runChecks(project);
updateDependencies(project);
dependencies = project.Dependencies;
```

