# Mediness Mobile Agent Guide

이 파일은 저장소 자동화와 코딩 에이전트가 가장 먼저 읽는 정본이다.

## 시작 순서

1. `context/manifest.yaml`에서 프로젝트 진입점, 정본 위치와 저장소 경계를 확인한다.
2. `context/index.md`와 `context/current-state.md`를 읽는다.
3. `context/repo-map.md`에서 저장소 경계와 submodule 정책을 확인한다.
4. `git status --short`로 기존 사용자 변경사항을 확인한다.
5. `rules/task-catalog.yaml`에서 요청을 작업 유형으로 분류한다.
6. `rules/task-pipeline.md`에서 Admin → Worker → Reviewer 실행 순서를 확인한다.
7. 문서나 코드 작업이면 `docs/README.md`와 `rules/document-pipeline.md`를 읽는다.
8. 코드 작업이면 `docs/work_map.md`와 연결된 SPEC, ARCHITECTURE, DESIGN, WORK를 순서대로 읽는다.
9. 역할별 지침은 `.agents/`의 해당 문서를 읽는다.

## 저장소 원칙

- 앱은 Flutter 기반 Android/iOS 공용 클라이언트다.
- `references/mediness-app`은 백엔드 계약과 기존 UI를 조사하기 위한 읽기 전용 submodule이다.
- submodule 안의 파일과 커밋 포인터는 명시적 요청 없이 수정하지 않는다.
- 기존 백엔드 API를 재사용하며, 확인되지 않은 endpoint·필드·배포 설정을 발명하지 않는다.
- 기존 사용자 변경사항을 보존하고 관련 없는 파일을 정리하거나 되돌리지 않는다.
- 비밀값, signing 파일, 실제 운영 URL을 저장소에 넣지 않는다.

## 문서 정본

```text
context/       프로젝트 컨텍스트와 문서 라우팅
docs/spec/          요구사항·기능 동작·외부 계약
docs/architecture/  앱 구조·데이터 흐름·DB·기술 결정
docs/design/        버전별 디자인 핸드오프와 UI 기준
docs/work/          구현 단위·인수 조건·검증·핸드오프
rules/              문서 파이프라인과 저장소 운영 규칙
templates/          새 spec/architecture/design/work 문서 양식
.agents/       역할별 에이전트 지침
```

Obsidian 탐색용 Markdown 문서는 위키링크를 사용할 수 있다. 에이전트는 링크 대상의 실제 경로를
확인하고, 존재하지 않는 문서를 추측해 생성하지 않는다.

- 문서 인덱스는 `docs/*_map.md`가 정본이다.
- 작업 유형은 `rules/task-catalog.yaml`, 역할 간 실행 순서는 `rules/task-pipeline.md`가 정본이다.
- 문서 흐름은 `SPEC → ARCHITECTURE → DESIGN → WORK → CODE → VALIDATION`을 따른다.
- 파일명과 ID 규칙은 `rules/document-pipeline.md`를 따른다.
- 디자인 산출물은 `docs/design/vX.Y.Z/`처럼 버전 디렉터리에 보존한다.
- 큰 구현을 시작하기 전에 연결된 작업 문서가 `ready` 상태이고 인수 조건이 있어야 한다.

## 문서와 작업 상태

SPEC, ARCHITECTURE, DESIGN:

`draft → review → approved → superseded`

WORK:

`draft → ready → in_progress → review → done`

- 어느 단계든 외부 결정이나 권한이 필요하면 `blocked`로 표시할 수 있다.
- 에이전트는 제품 계약, 식별자, 운영 URL, signing 정책을 임의로 승인하지 않는다.
- 구현은 상위 문서가 승인되고 WORK가 `ready`인 경우에만 시작한다.
- WORK의 `done`은 Admin 검증, Reviewer 승인, 검증 증거와 WORK가 required로 지정한 validation·CI
  통과가 모두 확인된 뒤에만 갱신한다.

## 실행 모델

- Admin은 현재 사용자 세션이며 intake, 작업 분류, 위임, 직접 검증, 상태 갱신과 최종 보고를 맡는다.
- 변경 작업은 background Worker가 수행하고 Reviewer가 독립 검토한다.
- 문서 작업과 코드 작업의 구체적인 순서는 `rules/task-pipeline.md`를 따른다.
- Worker가 맡은 파일을 Admin이나 Reviewer가 동시에 수정하지 않는다.
- `changes_requested`는 Worker 수정과 Reviewer 재검토를 반복한다.
- 사용자 승인 게이트와 blocker 처리는 `rules/task-pipeline.md`를 따르며 Admin이 최종 보고한다.

## 역할 라우팅

- 요청 분류·위임·최종 검증: `.agents/admin.md`
- 문서 작성과 작업 분해: `.agents/documenter.md`
- 백엔드 계약 조사: `.agents/backend.md`
- Flutter 구현: `.agents/flutter.md`
- 변경 검토: `.agents/reviewer.md`

한 작업에서 여러 역할이 필요하면 Admin이 선행 관계가 있는 하위 작업으로 분류한다. 각 Worker가
작업을 반환한 뒤의 Admin 확인과 Reviewer 검토 순서는 `rules/task-pipeline.md`의 task 유형별
파이프라인을 따른다.
