# Document Pipeline

Mediness Mobile의 구현은 문서에서 시작한다. 제품 기능은 아래 순서를 기본으로 하며,
확인되지 않은 계약이나 설계를 코드에서 먼저 확정하지 않는다.

```text
SPEC → ARCHITECTURE → DESIGN → WORK → CODE → VALIDATION
```

## 문서별 책임

### SPEC — 무엇을 만들 것인가

사용자와 시스템이 관찰할 수 있는 요구사항과 계약을 정의한다.

- 사용자 문제, 목표, 비목표
- 사용자·업무 관점의 정상·대안·실패 기능 흐름
- 기능 동작, 정책, 권한과 상태 전이
- 외부 API 계약과 성공·실패 조건
- 검증 가능한 인수 조건
- 확인된 사실과 미확정 사항

기능 흐름에는 actor별 정상·대안·실패 시나리오와 번호 단계를 기록하고 인수 시나리오에
연결한다. 모든 SPEC은 actor, Mobile App, Backend 경계의 Mermaid `sequenceDiagram`을 작성하고,
모든 정상·대안·실패 시나리오의 Flow ID와 AC ID를 분기에 표시한다. UI가 없는 backend 또는
background 기능도 외부 actor나 system boundary에서 시작하는 end-to-end 흐름을 그리며, 실제
외부 연동이 있을 때만 external participant를 추가한다.

상태 lifecycle이 있으면 외부에 드러나는 상태의 Mermaid `stateDiagram-v2`를 반드시 작성한다.
상태 lifecycle이 정말 없으면 `해당 없음`과 근거를 명시한다.

화면 배치·내비게이션 상세는 DESIGN에, 내부 컴포넌트·데이터 흐름·DB 동작은 ARCHITECTURE에
둔다. 구현 파일, 작업 순서, 내부 클래스 구조는 SPEC에 넣지 않는다.

### ARCHITECTURE — 시스템을 어떻게 구성할 것인가

승인된 SPEC을 만족시키는 시스템 구조와 기술 결정을 정의한다.

- 앱 모듈과 책임 경계
- 데이터 흐름과 상태 관리
- 백엔드 연동, 인증, 보안, 오류 복구
- 데이터 모델, DB 테이블, 관계, 마이그레이션
- 기술 대안, 결정 근거, 운영 제약

기존 Mediness 백엔드나 DB 변경이 필요하지만 모바일 저장소에서 확정할 수 없다면
구현된 사실처럼 쓰지 않고 제안 또는 blocker로 남긴다. `references/mediness-app`은 항상
읽기 전용이다.

### DESIGN — 화면에서 어떻게 구현할 것인가

승인된 SPEC과 ARCHITECTURE를 사용자가 경험하는 화면과 상호작용으로 구체화한다.

- 화면 구조와 사용자 흐름
- 컴포넌트, 상태, 액션과 피드백
- 로딩, 빈 상태, 오류, 오프라인, 권한 제한
- 접근성, 디자인 토큰, 자산
- 버전별 디자인 핸드오프와 승인 기록

전달받은 디자인 원본은 버전 디렉터리에 보존한다. 디자인에 적힌 API 예시는 백엔드
계약의 정본이 아니다.

### WORK — 무엇을 어떤 단위와 순서로 구현할 것인가

승인된 상위 문서를 실제 코드 변경과 검증이 가능한 실행 단위로 변환한다.

- 하나 이상의 SPEC을 `covers`로 묶을 수 있다.
- 연결된 ARCHITECTURE와 DESIGN을 명시한다.
- 범위, 의존성, 구현 단계, 변경 예상 영역을 기록한다.
- 인수 조건, 검증 명령과 결과, 리스크와 롤백을 소유한다.
- 진행 상태와 blocker를 관리한다.

하나의 SPEC을 여러 WORK로 나눌 수도 있다. 문서 관계는 1:1로 제한하지 않는다.

## 정본과 인덱스

| 대상 | 위치 | 역할 |
|---|---|---|
| 전체 문서 진입점 | `docs/README.md` | 문서 체계와 읽기 순서 |
| SPEC 인덱스 | `docs/spec_map.md` | SPEC 목록과 상태 |
| ARCHITECTURE 인덱스 | `docs/architecture_map.md` | 아키텍처 목록과 상태 |
| DESIGN 인덱스 | `docs/design_map.md` | 디자인 목록과 버전 |
| WORK 인덱스 | `docs/work_map.md` | 실행 순서, 상태, blocker |
| 문서 작성 규칙 | `rules/document-pipeline.md` | 이 파이프라인의 정본 |

MAP은 본문을 복제하지 않는 얇은 인덱스다. 상세 계약과 결정은 개별 문서가 소유한다.
실행 상태의 정본은 `work_map.md`와 개별 WORK이며, `context/`에는 세션 진입에 필요한
요약과 링크만 둔다.

## 식별자와 파일명

| 종류 | 문서 ID | 파일명 |
|---|---|---|
| SPEC | `SPEC-NNN` | `docs/spec/spec-NNN-short-name.md` |
| ARCHITECTURE | `ARCH-NNN` | `docs/architecture/arch-NNN-short-name.md` |
| DESIGN | `DESIGN-NNN` | `docs/design/design-NNN-short-name.md` |
| WORK | `WORK-NNN` | `docs/work/work-NNN-short-name.md` |

- ID는 종류별로 독립 증가하며 재사용하지 않는다.
- 파일명은 소문자 영문과 하이픈을 사용한다.
- 제목이나 파일명이 바뀌어도 ID는 유지한다.
- 번호가 부여되지 않은 기존 문서는 ID 전환 전까지 MAP에서 `unassigned`로 표시한다.

## 문서 연결 방향

참조는 하위 단계에서 상위 단계로 한 번만 기록한다. 다른 문서를 참조하는 frontmatter
필드는 따옴표로 감싼 Obsidian 위키링크를 사용한다. 역방향 관계는 MAP이나 lint가 계산하며
양쪽 문서에 중복해서 관리하지 않는다.

```yaml
# ARCHITECTURE
covers:
  - "<WIKILINK:docs/spec/spec-NNN-short-name|SPEC-NNN>"

# DESIGN
covers:
  - "<WIKILINK:docs/spec/spec-NNN-short-name|SPEC-NNN>"
architecture:
  - "<WIKILINK:docs/architecture/arch-NNN-short-name|ARCH-NNN>"

# WORK
covers:
  - "<WIKILINK:docs/spec/spec-NNN-short-name|SPEC-NNN>"
architecture:
  - "<WIKILINK:docs/architecture/arch-NNN-short-name|ARCH-NNN>"
design:
  - "<WIKILINK:docs/design/design-NNN-short-name|DESIGN-NNN>"
depends_on:
  - "<WIKILINK:docs/work/work-NNN-short-name|WORK-NNN>"
```

`<WIKILINK:path|ID>`는 설명용 placeholder이며 문서에 그대로 저장하지 않는다. 대상 파일과 ID가
실제로 존재하는 것을 확인한 뒤 Obsidian의 양쪽 대괄호 링크로 바꾼다.

- 문서 자신의 `id`는 `SPEC-001`처럼 안정적인 일반 문자열로 유지한다.
- 링크의 표시 이름은 문서 ID로 두고 실제 경로는 파일 위치를 사용한다.
- `covers`, `architecture`, `design`, `depends_on`, `supersedes`는 같은 링크 형식을 쓴다.
- 관계가 없으면 가상 링크를 만들지 않고 빈 배열 `[]`을 사용한다.

제품 화면 작업은 네 단계의 연결을 기본으로 한다. 아키텍처나 화면 설계가 필요 없는
문서·도구 작업은 해당 목록을 비워 둘 수 있지만 WORK에 생략 사유를 적는다.

## 상태와 진행 게이트

SPEC, ARCHITECTURE, DESIGN의 상태는 다음을 사용한다.

```text
draft → review → approved → superseded
```

WORK의 상태는 다음을 사용한다.

```text
draft → ready → in_progress → review → done
```

외부 결정이나 권한이 필요한 문서는 어느 단계에서든 `blocked`로 표시할 수 있다.

코드 구현은 다음 조건을 모두 만족할 때 시작한다.

1. 연결된 SPEC이 `approved`다.
2. 필요한 ARCHITECTURE가 `approved`다.
3. 필요한 DESIGN이 `approved`다.
4. WORK의 범위, 인수 조건, 검증 계획이 작성되어 `ready`다.
5. 미확정 API, 식별자, 배포 설정이 구현을 막는다면 blocker가 해소되었다.

구현 중 상위 계약이 바뀌면 코드를 계속 진행하기 전에 관련 문서를 갱신하고 WORK 상태를
재검토한다.

## 검증과 완료

WORK를 `done`으로 바꾸려면 다음 증거가 있어야 한다.

- 연결된 SPEC의 인수 조건 충족 여부
- 실행한 테스트, lint, 빌드 또는 수동 검증 결과
- 실제 변경 파일 또는 코드 영역
- 남은 제약과 후속 WORK
- 실패 시 롤백 방법
- WORK가 required로 지정한 validation과 CI의 pass 결과

검증 실패나 미실행 항목을 성공으로 기록하지 않는다. 실행할 수 없었다면 이유와 필요한
환경을 남긴다. 선택 검증은 `not-run`으로 기록할 수 있지만 required validation이나 CI가
`not-run` 또는 fail이면 WORK를 `done`으로 바꿀 수 없다.

## 변경 순서

1. 요구사항을 SPEC에 추가하거나 변경한다.
2. 시스템 영향과 DB/API 구조를 ARCHITECTURE에 반영한다.
3. 화면과 상호작용을 DESIGN에 반영한다.
4. 하나 이상의 SPEC을 실행 가능한 WORK로 묶거나 나눈다.
5. WORK가 `ready`가 된 뒤 코드를 구현한다.
6. 검증 증거를 WORK에 기록하고 MAP 상태를 갱신한다.

긴급 수정도 사후 추적이 가능하도록 최소 SPEC 또는 기존 SPEC 연결, WORK, 검증 기록을
남긴다.

## Obsidian 링크

- 문서 본문은 저장소 루트를 vault로 여는 Obsidian 위키링크를 사용할 수 있다.
- frontmatter 관계 필드는 따옴표로 감싼 위키링크를 저장하고, 표시 이름에는 문서 ID를 둔다.
- 링크 대상을 추측해서 만들지 않고 실제 파일과 ID의 존재를 확인한다.
