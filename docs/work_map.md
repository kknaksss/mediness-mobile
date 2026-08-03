---
title: WORK Map
aliases:
  - 작업 맵
tags:
  - mediness-mobile
  - work
  - map
---

# WORK Map

승인된 SPEC, ARCHITECTURE, DESIGN을 실행 가능한 구현 단위로 변환하고 순서와 상태를
관리하는 정본이다. 작성과 상태 규칙은 [[rules/document-pipeline|Document Pipeline]]을
따른다.

## 상태 보드

| 상태 | WORK |
|---|---|
| ready | |
| in_progress | |
| review | [[docs/work/work-001-cross-platform-flutter-foundation|WORK-001]] |
| blocked | |
| draft | |
| done | |

## 실행 대기열

| 순서 | WORK | 상태 | Depends on | Owner | 다음 조건 |
|---:|---|---|---|---|---|
| 1 | [[docs/work/work-001-cross-platform-flutter-foundation|WORK-001]] | review | 없음 | flutter | 사용자가 연기한 Android Emulator install/launch 검증 후 `done` 판정 |

## WORK 목록

| ID | 제목 | 상태 | Covers SPEC | ARCHITECTURE | DESIGN | 비고 |
|---|---|---|---|---|---|---|
| [[docs/work/work-001-cross-platform-flutter-foundation|WORK-001]] | Android/iOS Flutter 공용 기반 구현 | review | [[docs/spec/spec-001-cross-platform-app-foundation|SPEC-001]] | [[docs/architecture/arch-001-cross-platform-app-foundation|ARCH-001]] | 없음 — foundation 최소 launch surface | 코드·리뷰 승인; Android runtime 검증 deferred by user로 `done` 대기 |

## Blocker와 범위 밖 전제조건

| 대상 | Blocker/조건 | 해소 조건 | 담당 |
|---|---|---|---|
| WORK-001 required scope | Android Emulator install/launch를 사용자가 연기 | 후속 세션에서 development APK를 ADB install/launch해 ID/name/environment 확인 | Admin / flutter |
| signed release 후속 WORK 후보 | Android/iOS signing owner·credential·외부 주입 위치 미확정 | 조직 signing 정책과 입력 준비 | 사용자 / 릴리스 책임자 |
| Backend/CI 후속 | API origin, CI provider·secret store 미확정 | 별도 문서 승인과 WORK 생성 | 사용자 |

## SPEC 커버리지

| SPEC | ARCHITECTURE | DESIGN | WORK | 누락/비고 |
|---|---|---|---|---|
| [[docs/spec/spec-001-cross-platform-app-foundation|SPEC-001]] | [[docs/architecture/arch-001-cross-platform-app-foundation|ARCH-001]] | 없음 — 상세 UI 계약 불필요 | [[docs/work/work-001-cross-platform-flutter-foundation|WORK-001]] | 부분 커버리지: Android/iOS development build·install·launch와 release config/negative validation. Signed AAB/IPA 성공은 signing 준비 후 별도 WORK 후보 |

## 미분류 디자인 원본

| 문서 | 현재 목적 | 전환 계획 |
|---|---|---|
| [[docs/design/v0.0.1/README|디자인 v0.0.1]] | 후속 제품 화면의 보존된 디자인 원본 | foundation에서는 미사용·미수정; 기능 SPEC/ARCHITECTURE와 함께 별도 DESIGN/WORK로 연결 |
