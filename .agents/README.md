# Agent Roles

역할 문서는 공통 규칙인 `../AGENTS.md`를 보완한다. 충돌하면 `AGENTS.md`와 사용자 지시를 우선한다.

- [`admin.md`](admin.md): 요청 분류, 위임, 검증, 상태 갱신과 최종 보고
- [`documenter.md`](documenter.md): SPEC·ARCHITECTURE·DESIGN·WORK와 MAP 작성
- [`backend.md`](backend.md): 기존 백엔드 계약 조사
- [`flutter.md`](flutter.md): 모바일 앱 구현
- [`reviewer.md`](reviewer.md): 독립 검토와 회귀 확인

작업 유형은 `../rules/task-catalog.yaml`, 역할 간 실행 순서는
[`../rules/task-pipeline.md`](../rules/task-pipeline.md)를 따른다. Admin은 Worker와 Reviewer를
순서대로 호출하며 같은 파일을 동시에 수정하게 하지 않는다.
