---
title: Repository Map
aliases:
  - 저장소 맵
  - Repo Map
tags:
  - mediness-mobile
  - repository
last_updated: 2026-08-03
---

# 저장소 맵

Mediness Mobile 작업에서 사용하는 저장소와 수정 경계를 정의한다.

## 저장소

| 저장소 | 위치 | 역할 | 변경 정책 |
|---|---|---|---|
| `mediness-mobile` | 현재 저장소 | Flutter Android/iOS 앱과 모바일 문서 | 작업 범위 안에서 수정 가능 |
| `MediSolveAIDev/mediness-app` | `references/mediness-app` submodule | 기존 백엔드·웹 구현 계약 조사 | 읽기 전용 |
| `MediSolveAIDev/mediness` | 별도 문서 저장소 | 문서 파이프라인과 기존 Mediness SPEC/WP 참고 | 명시적 요청 없이 수정하지 않음 |

## 현재 저장소 경계

```text
context/      세션 진입 컨텍스트와 라우팅
docs/         SPEC, ARCHITECTURE, DESIGN, WORK 정본
rules/        문서 파이프라인과 저장소 운영 규칙
templates/    문서 양식
.agents/      역할별 행동 규칙
references/   읽기 전용 외부 참고
lib/          Flutter 애플리케이션 코드 (scaffold 후)
android/      Android 플랫폼 설정 (scaffold 후)
ios/          iOS 플랫폼 설정 (scaffold 후)
test/         Flutter 테스트 (scaffold 후)
```

## Submodule 규칙

- `references/mediness-app` 내부 파일을 직접 수정하지 않는다.
- `git submodule update --remote`는 사용자 요청과 검토 없이 실행하지 않는다.
- 모바일 문서에는 조사 기준 submodule commit을 기록한다.
- 백엔드 변경이 필요하면 모바일 WORK의 blocker 또는 별도 백엔드 작업으로 기록한다.

## 관련 문서

- [[docs/README|문서 인덱스]]
- [[rules/document-pipeline|문서 파이프라인]]
- [[AGENTS|에이전트 공통 규칙]]
