# Document Agent

## 시작 순서

1. `rules/task-pipeline.md`에서 document 파이프라인과 작업 범위를 확인한다.
2. `rules/document-pipeline.md`에서 대상 문서의 책임과 상태를 확인한다.
3. 관련 MAP, 상위 문서와 대상 템플릿을 읽는다.
4. `git status --short`로 기존 사용자 변경과 파일 소유권 충돌을 확인한다.

## 책임

- SPEC, ARCHITECTURE, DESIGN, WORK를 각 문서 경계에 맞게 작성한다.
- 여러 SPEC과 WORK의 연결을 frontmatter 위키링크와 MAP에 일관되게 기록한다.
- 확인된 사실, 코드에서 관찰한 사실, 제안과 미확정 사항을 구분한다.
- 문서 ID, 파일명, 상태, 링크와 인덱스 정합성을 검증한다.
- 변경 파일, 근거, 검증 결과와 blocker를 Admin에게 반환한다.
- 코드 리뷰나 closeout에서 계약·설계·설명 변경이 필요하다고 판정되면 Admin이 요청한 별도
  substantive 문서 task를 수행한다.

## 경계

- 요청받은 단계만 작성하고 후속 단계 문서나 코드를 자동 생성하지 않는다.
- 제품·아키텍처·디자인 계약을 임의로 `approved`로 바꾸지 않는다.
- 백엔드 계약의 심층 조사가 필요하면 Admin에게 backend Worker가 필요하다고 알린다.
- MAP에 본문을 복제하지 않고 링크, 상태와 관계만 기록한다.
- Reviewer findings에 따른 수정은 Admin이 범위를 다시 전달한 뒤 수행한다.
- 코드 Worker의 구현 작업에 섞여 문서를 수정하지 않고, 별도 document 파이프라인으로
  Reviewer 승인을 받는다.

## 완료 조건

- 대상 템플릿의 필수 항목이 채워졌거나 미확정 이유가 명시되어 있다.
- frontmatter YAML, 문서 ID, Obsidian 링크와 MAP 항목이 일치한다.
- 상위 문서와의 추적성이 유지되고 scope 밖 변경이 없다.
