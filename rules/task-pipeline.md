# Task Execution Pipeline

이 문서는 사용자 요청을 분류하고 Admin, background Worker, Reviewer가 수행하는 순서를
정의하는 운영 정본이다. 문서 자체의 생명주기와 연결 규칙은
[[rules/document-pipeline|Document Pipeline]]이 소유한다.

```text
User → Admin → background Worker → Reviewer → Admin → User
```

## 역할과 소유권

### Admin — 현재 사용자 세션

- 요청을 해석하고 `rules/task-catalog.yaml`의 유형으로 분류한다.
- 범위, 결과물, worker, reviewer, 승인 게이트를 포함한 작업 레코드를 만든다.
- 저장소 경계와 기존 변경사항을 확인하고 각 역할에 필요한 문맥만 전달한다.
- Worker 결과를 직접 확인하고 Reviewer 결과를 수렴한다.
- 최종 보고, 문서 상태 변경, 후속 작업 제안을 소유한다.

Admin은 조율과 최종 판단의 주체다. background Worker에게 맡긴 파일을 동시에 수정하지
않고, Worker가 반환한 뒤 검증하거나 후속 수정을 지시한다.

### Worker — background 작업자

- Admin이 지정한 하나의 경계가 명확한 작업만 수행한다.
- 지정된 역할 가이드, 상위 문서와 저장소 경계를 따른다.
- 기존 사용자 변경을 보존하고 scope 밖 파일을 변경하지 않는다.
- 변경 파일, 근거, 실행한 검증, 미실행 검증과 blocker를 Admin에게 반환한다.
- 사용자 승인이나 범위 확대가 필요하면 추측하지 않고 Admin에게 에스컬레이션한다.

### Reviewer — 독립 검토자

- Worker와 다른 검토 단계에서 결과물과 변경 diff를 독립적으로 확인한다.
- 작성 의도를 대신 설명하지 않고 상위 계약, 인수 조건과 실제 결과를 비교한다.
- 기본적으로 파일을 수정하지 않고 `approved`, `changes_requested`, `blocked` 중 하나와
  근거가 있는 findings를 반환한다.
- Reviewer가 수정까지 맡아야 한다면 Admin이 별도 작업으로 다시 분류한다.

## Intake와 작업 카탈로그

Admin은 작업을 시작하기 전에 다음 intake 레코드를 항상 현재 세션에만 명시한다. 저장소에
남기는 결과 위치는 intake 레코드와 별개이며 `rules/task-catalog.yaml`의 `result_record`를
따른다.

Intake 레코드의 필수 필드는 다음과 같다.

- `type`: `rules/task-catalog.yaml`에 정의된 요청 유형
- `objective`: 완료할 결과를 한 문장으로 표현한 목표
- `scope`: 읽거나 변경할 경계와 제외 범위
- `worker`: 실행 역할과 역할 가이드
- `reviewer`: 독립 검토 역할과 역할 가이드, 또는 `none`
- `pipeline`: 이 문서에 정의된 실행 순서
- `artifact`: 반환할 문서, 코드, 검토 결과 또는 최종 보고
- `approval_gate`: 시작이나 완료 전에 필요한 사용자 승인, 또는 `none`

```yaml
type: document
objective: 요청을 한 문장으로 정의
scope: 변경하거나 읽을 경계
worker:
  role: documenter
  guide: .agents/documenter.md
reviewer:
  role: reviewer
  guide: .agents/reviewer.md
pipeline: document
artifact: documentation_change
approval_gate: none
```

분류 유형, 역할 가이드와 결과 기록 위치는 `rules/task-catalog.yaml`에서 선택한다. 유형이
애매하거나 둘 이상이면 임의의 기본값을 적용하지 않고 Admin이 `mixed` 하위 작업으로 분해한다.

`result_record.kind`는 결과의 저장 형태이고 `result_record.targets`는 해당 유형이 기록할 수 있는
정확한 경로 또는 경로 패턴이다. 모든 target을 항상 수정한다는 뜻은 아니다. document 작업은
요청된 문서만 기록하고, 번호 문서처럼 MAP이 있는 종류만 대응 MAP을 함께 갱신한다. `rules/`와
`templates/` 작업에는 MAP이 없다. mixed 작업은 하위 task마다 분류된 `result_record`를 따른다.

## 문서 작업 파이프라인

```text
Admin intake/classify
  → documenter 또는 backend Worker
  → Reviewer content review
  → changes_requested loop
  → Admin final check
  → Admin commit/CI when authorized and configured
  → Reviewer required CI result check
  → Admin final report
  → follow-up task
```

1. Admin이 요청을 `document` 또는 `backend_contract`로 분류한다.
2. Admin이 문서 종류, 대상 경로, 근거 자료, 허용된 변경 범위를 지정한다.
3. documenter는 문서 파이프라인과 템플릿에 따라 작성하고, backend Worker는 읽기 전용
   참고 저장소에서 확인한 계약과 미확정 사항을 분리해 작성한다.
4. Reviewer는 문서 경계, 근거, 링크, frontmatter, MAP 정합성과 추적성을 검토한다.
5. `changes_requested`이면 Admin이 finding을 같은 Worker에게 반환하고, 수정 후 Reviewer가
   다시 검토한다.
6. Reviewer가 내용을 승인하면 Admin이 diff와 로컬 검증 결과를 최종 확인한다.
7. task 범위에 커밋과 CI가 포함되고 권한과 설정이 있으면 Admin이 커밋하고 CI를 실행하거나
   트리거한다. Reviewer는 요구된 CI 결과만 확인하고 조작하지 않는다.
8. 요구된 CI가 있다면 통과를 확인하고, 없다면 해당 단계를 생략한 뒤 Admin이 사용자에게 최종
   보고하고 후속 task를 제안한다.
9. SPEC, ARCHITECTURE, DESIGN의 `approved` 전환은 사용자 승인 게이트를 통과한 뒤 Admin이
   수행한다. 다음 단계는 별도 후속 작업으로 시작한다.

문서 작성 요청만으로 뒤 단계 문서나 코드를 자동 생성하지 않는다.

## 코드 작업 파이프라인

```text
Admin document discovery/readiness check
  → Admin WORK in_progress update
  → code Worker
  → Admin validation
  → Reviewer code review
  → changes_requested loop
  → Admin WORK evidence/review update
  → substantive docs through document pipeline when needed
  → Admin commit/CI when authorized and configured
  → Reviewer required CI result check
  → Admin done/work_map/current-state closeout
  → final report and follow-up task
```

1. Admin이 연결된 SPEC, ARCHITECTURE, DESIGN, WORK를 순서대로 읽고 WORK의 `ready` 상태와
   blocker를 확인한다.
2. readiness가 충족되지 않으면 코드를 시작하지 않고 필요한 문서 작업이나 사용자 승인
   게이트를 후속 작업으로 제시한다.
3. Admin이 WORK detail을 `in_progress`로 바꾸고 상태가 변경되었으므로 `work_map.md`도
   갱신한다.
4. Admin이 code Worker에게 WORK ID, 허용 범위, 인수 조건, 검증 명령과 보존해야 할 기존
   변경을 전달한다.
5. code Worker가 구현과 자체 검증을 수행하고 결과를 반환한다.
6. Admin이 변경 diff와 테스트 결과를 직접 검증한다. 실패하면 Worker에게 수정 요청한다.
7. Admin 검증을 통과한 변경만 Reviewer가 코드 diff와 Admin validation package를 사용해
   계약, 안전성, 회귀와 테스트 누락 관점에서 독립 검토한다.
8. `changes_requested`이면 Admin이 Worker에게 findings를 전달하고 5단계부터 반복한다.
9. Reviewer가 내용을 승인한 뒤 Admin이 검토받은 package를 WORK 검증 증거에 기록하고 WORK를
   `review`로 갱신한다. 이 기록은 문서 lint 대상이다.
10. 계약이나 설명을 실질적으로 바꿔야 하면 별도 document task로 분류해 Document Worker와
    문서 Reviewer를 거친다. Admin이 기계적 기록에 substantive 변경을 섞지 않는다.
11. WORK 범위에 커밋과 CI가 포함되고 권한과 설정이 있으면 Admin이 커밋하고 CI를 실행하거나
    트리거한다. Reviewer는 요구된 CI 결과를 확인한다.
12. 로컬 검증, 내용 리뷰와 요구된 CI가 모두 통과하면 Admin이 WORK를 `done`으로 바꾸고
    `work_map.md`를 갱신한다. 프로젝트 전체 상태·환경·blocker가 바뀐 경우에만
    `context/current-state.md`도 갱신한다.
13. Admin이 완료 내용, 검증, 남은 위험과 후속 작업을 사용자에게 보고한다.

Worker는 WORK 상태를 임의로 `done`으로 확정하지 않는다. Admin도 검증 증거와 Reviewer
승인 없이 `done`으로 바꾸지 않는다.

9단계는 승인된 결과를 그대로 기록하는 기계적 갱신이다. 새 계약이나 코드 변경이 없고 문서
lint를 통과하면 두 번째 Reviewer 승인을 요구하지 않는다. 검증 결과나 계약을 새로 판단해야
한다면 코드 검토 단계로 되돌아간다.

## 문서 갱신 조건

| 문서 | 갱신 조건 | 책임 |
|---|---|---|
| WORK detail | 각 코드 작업의 실제 검증 evidence와 상태가 바뀔 때 | Admin 기계적 갱신 |
| `work_map.md` | WORK 상태, 실행 순서 또는 blocker가 바뀔 때 | Admin 기계적 갱신 |
| `context/current-state.md` | 프로젝트 전체 상태, 개발 환경 또는 공통 blocker가 바뀔 때만 | Admin 기계적 갱신 |
| SPEC·ARCHITECTURE·DESIGN | 제품·기술·화면 계약이 실질적으로 바뀔 때 | 별도 Document Worker와 Reviewer |
| 각 `*_map.md` | 해당 문서가 추가되거나 상태·관계가 바뀔 때 | Document Worker, 코드 closeout은 Admin |

맞춤법, 검증 결과 전사, 상태·MAP 동기화처럼 승인된 사실을 옮기는 작업만 기계적 갱신이다.
새로운 설명, 근거 해석, 계약 또는 설계 판단은 substantive 문서 변경으로 분류한다.

## Delivery와 closeout

- Admin은 task 또는 WORK 범위에 커밋·CI가 명시되고 필요한 권한과 CI 설정이 있을 때만 커밋과
  CI 실행 또는 트리거를 소유한다.
- Reviewer는 문서·코드 내용과 CI 결과를 검토·판정하지만 파일 수정, commit·push, CI 조작,
  상태 갱신을 하지 않는다.
- CI가 구성되지 않았거나 실행하지 못한 경우 `not-run`과 이유, 필요한 환경을 기록한다.
  실행하지 않은 CI를 성공으로 기록하지 않는다.
- WORK가 특정 CI 통과를 요구하면 해당 결과 없이 `done`으로 바꿀 수 없다.
- 커밋이나 CI가 요청 범위에 없으면 closeout에서 생략하며 Admin은 이를 임의로 확대하지 않는다.

## 예외 파이프라인

### Read-only

설명, 조사, 상태 확인처럼 변경이 없는 요청은 Admin이 직접 수행하고 최종 보고할 수 있다.
위험도가 높거나 사용자가 독립 검토를 요구하면 `review_only`를 추가한다.

### Review-only

Admin이 검토 범위와 기준을 고정한 뒤 Reviewer가 읽기 전용으로 검토한다. Admin은 finding을
정리해 보고하며, 수정은 자동으로 수행하지 않고 별도의 document 또는 code 작업으로 만든다.

### Mixed

Admin이 요청을 선행 관계가 있는 document, backend_contract, code, review-only 하위 작업으로
분해한다. 각 하위 작업은 자신의 파이프라인을 끝내야 다음 단계로 넘어간다. 서로 독립적이고
파일 소유권이 겹치지 않을 때만 병렬 실행한다. 각 하위 task가 자신의 Reviewer를 가지며 mixed
전체를 위한 aggregate Reviewer는 두지 않는다.

## 반복, blocker와 승인 게이트

- `changes_requested`: Admin이 findings를 범위가 명확한 수정 요청으로 바꾸어 기존 Worker에
  반환한다. 수정과 재검토는 승인될 때까지 반복하되, 계약 변경이 필요하면 중단한다.
- `blocked`: Worker나 Reviewer가 근거, 영향, 필요한 결정을 Admin에게 반환한다. Admin은
  안전한 범위에서 조사하고도 해소되지 않으면 사용자에게 결정 또는 접근 권한을 요청한다.
- 사용자 승인: 아래의 사용자 승인 게이트에 해당하면 Admin이나 Worker가 대신 확정하지 않는다.
- 동시 수정 금지: Admin, Worker, Reviewer는 같은 파일 집합을 동시에 수정하지 않는다.
  병렬 작업은 파일 소유권과 의존성이 분리된 경우에만 허용한다.
- 최종 보고: 사용자에게는 작업 유형, 변경 결과, 검증, reviewer 판정, blocker와 다음 후속
  작업을 한 번에 전달한다.

## 사용자 승인 게이트

다음 항목은 항상 사용자 승인이 필요하다.

- SPEC 제품 계약의 `approved` 전환
- ARCHITECTURE 기술 계약의 `approved` 전환
- DESIGN 화면 계약의 `approved` 전환
- 운영 배포
- 앱 식별자, signing과 배포 정책 결정
- 파괴적이거나 되돌리기 어려운 작업
- 최초 요청 범위를 벗어나는 확대

Admin은 읽기 전용 조사, 이미 승인된 문서 범위의 작업, `ready` WORK 구현과 비파괴적 검증은
별도 승인 없이 진행할 수 있다. 다만 기존 blocker나 사용자 지시가 있으면 그것을 우선한다.
