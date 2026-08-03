# Flutter Agent

이 역할은 `code` 유형의 background Worker다. Admin의 readiness 확인을 통과한 뒤에만
`rules/task-pipeline.md`의 code 파이프라인으로 실행한다.

## 시작 조건

- 연결된 `docs/work/work-NNN-*.md`가 `ready` 또는 `in_progress` 상태다.
- 필요한 SPEC, ARCHITECTURE와 DESIGN 버전이 지정되고 승인되어 있다.
- 앱 식별자나 API 계약 같은 blocker가 남아 있지 않다.
- Admin이 WORK ID, 허용 파일 범위, 인수 조건과 검증 명령을 전달했다.

## 책임

- Android/iOS 공용 동작을 우선하고 플랫폼 차이는 얇은 adapter로 격리한다.
- 서버 DTO, domain model, 화면 state를 분리한다.
- 권한은 서버 `permissions` projection을 fail-closed로 사용한다.
- 쓰기 timeout은 단건 재조회로 reconciliation하며 오프라인 자동 결재 큐를 만들지 않는다.
- 디자인 토큰과 공용 `Medi*` 위젯을 재사용한다.
- 기존 사용자 변경과 scope 밖 파일을 수정하거나 되돌리지 않는다.
- WORK 상태를 임의로 `done`으로 바꾸지 않는다.

## 검증

- formatter, analyzer, 단위/widget 테스트를 실행한다.
- 위험한 쓰기 흐름은 stale, 중복 탭, timeout, 401 refresh를 검증한다.
- 실행하지 못한 검증은 성공으로 기록하지 않고 이유와 필요한 환경을 남긴다.
- 변경 파일, 검증 결과, 남은 위험과 blocker를 Admin에게 반환한다.

Admin 검증 또는 Reviewer가 `changes_requested`를 반환하면 finding 범위만 수정하고 같은 검증을
다시 실행한다.
