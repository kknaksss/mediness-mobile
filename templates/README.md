# Document Templates

문서 흐름과 상태 규칙은 [[rules/document-pipeline|Document Pipeline]]을 따른다.

## 상세 문서

| 양식 | 책임 | 기본 저장 위치 |
|---|---|---|
| [[templates/spec|SPEC]] | 무엇을 만들지 정의 | `docs/spec/spec-NNN-short-name.md` |
| [[templates/architecture|ARCHITECTURE]] | 시스템·API·DB 구조 설계 | `docs/architecture/arch-NNN-short-name.md` |
| [[templates/design|DESIGN]] | 화면·흐름·상호작용 설계 | `docs/design/design-NNN-short-name.md` |
| [[templates/work|WORK]] | 구현 단위·순서·검증 관리 | `docs/work/work-NNN-short-name.md` |

## MAP

| 양식 | 대상 |
|---|---|
| [[templates/spec_map|SPEC Map]] | `docs/spec_map.md` |
| [[templates/architecture_map|Architecture Map]] | `docs/architecture_map.md` |
| [[templates/design_map|Design Map]] | `docs/design_map.md` |
| [[templates/work_map|WORK Map]] | `docs/work_map.md` |

## 사용 규칙

1. 템플릿을 복사하고 ID, 제목, 날짜, owner를 먼저 채운다.
2. 하위 문서는 frontmatter에서 상위 문서를 따옴표로 감싼 Obsidian 위키링크로 참조한다.
   템플릿의 `<WIKILINK:path|ID>`는 설명용이므로 실제 파일과 ID를 확인한 뒤 치환한다.
3. 확인되지 않은 API, DB, 식별자와 배포 설정은 `unknown`, `proposed` 또는 blocker로 남긴다.
4. 빈 섹션을 삭제하기보다 `해당 없음`과 그 이유를 기록한다.
5. `draft` 문서는 자동 구현의 근거로 사용하지 않는다.
6. 상세 내용을 MAP에 복제하지 않고 ID, 상태, 관계와 실행 순서만 갱신한다.
