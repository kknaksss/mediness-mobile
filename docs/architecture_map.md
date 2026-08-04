---
title: Architecture Map
aliases:
  - 아키텍처 맵
tags:
  - mediness-mobile
  - architecture
  - map
---

# Architecture Map

SPEC을 만족시키는 시스템 구조, 데이터 흐름, API 연동, DB 테이블과 기술 결정의
인덱스다. 작성과 상태 규칙은 [[rules/document-pipeline|Document Pipeline]]을 따른다.

## 현황

| 상태 | 수 |
|---|---:|
| draft | 1 |
| review | 0 |
| approved | 1 |
| blocked | 0 |
| superseded | 0 |
| 전체 | 2 |

## 목록

| ID | 제목 | 상태 | Covers |
|---|---|---|---|
| [[docs/architecture/arch-001-cross-platform-app-foundation|ARCH-001]] | Android/iOS 공용 Flutter 앱 기반 | approved | [[docs/spec/spec-001-cross-platform-app-foundation|SPEC-001]] |
| [[docs/architecture/arch-002-app-shell-design-system|ARCH-002]] | 앱 셸과 디자인 시스템 구조 | draft | [[docs/spec/spec-002-app-shell-navigation|SPEC-002]] |
