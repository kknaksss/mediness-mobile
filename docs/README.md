# Documentation

Mediness Mobile은 코드 구현 전에 문서 계약을 먼저 확정한다.

```text
SPEC → ARCHITECTURE → DESIGN → WORK → CODE → VALIDATION
```

전체 작성·승인·추적 규칙은 [[rules/document-pipeline|Document Pipeline]]이 정본이다.

## 문서 지도

| 단계 | 질문 | 인덱스 | 상세 문서 |
|---|---|---|---|
| SPEC | 무엇을 만들 것인가 | [[docs/spec_map|SPEC Map]] | `docs/spec/` |
| ARCHITECTURE | 시스템을 어떻게 구성할 것인가 | [[docs/architecture_map|Architecture Map]] | `docs/architecture/` |
| DESIGN | 화면에서 어떻게 구현할 것인가 | [[docs/design_map|Design Map]] | `docs/design/` |
| WORK | 무엇을 어떤 순서로 구현할 것인가 | [[docs/work_map|WORK Map]] | `docs/work/` |

여러 SPEC을 하나의 WORK로 묶을 수 있고, 하나의 SPEC을 여러 WORK로 나눌 수도 있다.
WORK는 연결된 SPEC, ARCHITECTURE, DESIGN과 검증 증거를 명시해 요구사항에서 코드까지의
추적성을 유지한다.

## 디렉터리

```text
docs/
├── README.md
├── spec_map.md
├── architecture_map.md
├── design_map.md
├── work_map.md
├── spec/
├── architecture/
├── design/
└── work/
```

아직 번호가 부여된 SPEC, ARCHITECTURE, DESIGN, WORK는 없다. 전달받은 디자인 원본만
`docs/design/v0.0.1/`에 보존되어 있다.
