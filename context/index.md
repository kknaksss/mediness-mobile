---
title: Context Index
aliases:
  - 모바일 컨텍스트
  - Context Home
tags:
  - mediness-mobile
  - context
---

# Context Index

Mediness Mobile 저장소에서 사람과 에이전트가 가장 먼저 보는 컨텍스트 라우터다.
상세 설계나 작업 본문을 이 디렉터리에 복제하지 않고 정본 문서로 연결한다.

## 시작 순서

1. 프로젝트 진입점, 정본 위치와 저장소 경계는 `context/manifest.yaml`에서 확인한다.
2. [[context/current-state|현재 상태]]에서 확정 사항과 blocker를 확인한다.
3. [[context/repo-map|저장소 맵]]에서 수정 가능 범위와 읽기 전용 경계를 확인한다.
4. `rules/task-catalog.yaml`에서 요청 유형을 분류한다.
5. [[rules/task-pipeline|Task Pipeline]]에서 Admin, Worker, Reviewer 실행 순서를 확인한다.
6. [[docs/README|문서 인덱스]]에서 SPEC, ARCHITECTURE, DESIGN, WORK로 진입한다.
7. 실제 작업 전 `git status --short`로 사용자 변경사항을 확인한다.

## 상황별 라우팅

| 상황 | 진입 문서 |
|---|---|
| 프로젝트 목적과 현재 준비 상태 | [[context/current-state|현재 상태]] |
| 모바일 저장소와 백엔드 참고 저장소의 경계 | [[context/repo-map|저장소 맵]] |
| 요청 유형과 worker/reviewer 선택 | `rules/task-catalog.yaml` |
| Admin → Worker → Reviewer 실행 순서 | [[rules/task-pipeline|Task Pipeline]] |
| 제품 요구사항 | [[docs/spec_map|SPEC Map]] |
| 문서 작성과 승인 순서 | [[rules/document-pipeline|Document Pipeline]] |
| 시스템·DB 구조 | [[docs/architecture_map|Architecture Map]] |
| 화면·토큰·상호작용 | [[docs/design_map|Design Map]] |
| 작업 목록과 blocker | [[docs/work_map|WORK Map]] |
| 새 문서 작성 | [[templates/README|문서 양식]] |
| 역할별 행동 규칙 | `.agents/README.md` (에이전트 전용 숨김 디렉터리) |

## Source of Truth

- 프로젝트의 안정적인 목적·경계·라우팅은 `context/`가 소유한다.
- 사용자에게 보이는 동작과 기술 계약은 `docs/spec/`가 소유한다.
- 시스템 구조, 데이터 흐름과 DB 결정은 `docs/architecture/`가 소유한다.
- 화면과 상호작용 기준은 `docs/design/`이 소유한다.
- 구현 상태, blocker, 검증 증거는 `docs/work/`가 소유한다.
- 기존 백엔드 구현은 `references/mediness-app`에서 읽되 모바일 저장소가 수정하지 않는다.

## Context 증설 기준

새 context 문서는 여러 SPEC과 WORK가 반복해서 참조하는 안정적인 라우팅 정보일 때만 만든다.
기능 계약은 spec, 실행 계획은 work, 디자인 산출물은 design에 둔다.
