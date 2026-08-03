---
id: SPEC-NNN
title: 제목
status: draft
owner: ""
created: YYYY-MM-DD
updated: YYYY-MM-DD
# 형식: "<WIKILINK:docs/spec/spec-NNN-short-name|SPEC-NNN>" (실제 파일 확인 후 치환)
supersedes: []
tags: []
---

# SPEC-NNN — 제목

> 무엇을 만들 것인지 정의한다. 내부 구현 구조와 작업 순서는 ARCHITECTURE와 WORK에 둔다.

## 요약

사용자 또는 시스템 관점에서 필요한 결과를 한 문단으로 적는다.

## 배경과 문제

- 현재 상황:
- 해결할 문제:
- 근거와 출처:

## 대상과 이해관계자

| 대상 | 필요 | 영향 |
|---|---|---|
| | | |

## 목표

-

## 비목표

-

## 확인된 사실과 제약

코드, 기존 백엔드 계약, 운영 정책, 사용자 결정처럼 근거가 확인된 내용만 적는다.

| 구분 | 내용 | 근거 | 확실성 |
|---|---|---|---|
| | | | confirmed / observed / unknown |

## 요구사항

요구사항 ID는 이 SPEC 안에서 고유하게 유지한다.

| ID | 요구사항 | 우선순위 | 비고 |
|---|---|---|---|
| R-001 | | must / should / could | |

## 사용자·업무 시나리오

사용자 또는 업무 관점에서 기능이 시작되어 관찰 가능한 결과에 도달하는 흐름을 정의한다.
화면 배치와 내비게이션 상세는 DESIGN에, 내부 컴포넌트와 데이터 흐름은 ARCHITECTURE에 둔다.
정책이나 상태 전이 규칙을 반복하지 말고 해당 요구사항과 인수 시나리오 ID로 연결한다.

### 흐름 개요

| Flow ID | Actor | Trigger | Preconditions | Success outcome | Related requirements |
|---|---|---|---|---|---|
| F-001 | | | | | R-001 |

### F-001 — Actor — 시나리오 제목

- Actor:
- Trigger:
- Preconditions:
- Postconditions:
- Related requirements: `R-001`
- Related acceptance cases: `AC-001`

#### Main flow

1. 행위자가 기능을 시작한다.
2. 시스템이 사용자 또는 외부에서 관찰 가능한 결과를 제공한다.

#### F-001-A1 — Actor — 대안 시나리오 제목

- Branch condition:
- Outcome:
- Related acceptance cases: `AC-002`

1. 분기 조건에서 행위자 또는 시스템이 수행하는 동작을 적는다.
2. 외부에서 관찰 가능한 대안 결과를 적는다.

#### F-001-E1 — Actor — 예외 시나리오 제목

- Failure condition:
- Outcome:
- Related acceptance cases: `AC-003`

1. 실패가 발생하는 조건과 관찰 가능한 시스템 동작을 적는다.
2. 행위자에게 제공되는 실패 결과 또는 복구 경로를 적는다.

정상·대안·실패 시나리오는 actor별로 분리하고 연결된 인수 시나리오로 검증 가능해야 한다.

## End-to-end Flow

모든 SPEC은 전체 시나리오를 하나로 연결한 Mermaid `sequenceDiagram`을 반드시 작성한다.
actor, Mobile App, Backend를 기본 경계로 사용하고 실제 연동이 있을 때만 external participant를
추가한다. UI가 없는 backend 또는 background 기능도 외부 actor나 system boundary에서 시작해
관찰 가능한 결과가 반환되는 흐름으로 표현한다. 내부 컴포넌트, 클래스, 저장소와 DB 동작은
표현하지 않는다.

위에서 정의한 모든 `F-*` 정상·대안·실패 시나리오를 포함하고 각 분기에 Flow ID와 연결된
AC ID를 표시한다.

```mermaid
sequenceDiagram
    actor Executive as 사용자
    participant Mobile as Mobile App
    participant Backend

    Executive->>Mobile: F-001 기능 실행 (AC-001)
    Mobile->>Backend: 외부 계약에 정의된 요청
    alt F-001 정상 (AC-001)
        Backend-->>Mobile: 정상 결과
        Mobile-->>Executive: 관찰 가능한 성공 결과
    else F-001-A1 대안 (AC-002)
        Backend-->>Mobile: 대안 결과
        Mobile-->>Executive: 관찰 가능한 대안 결과
    else F-001-E1 실패 (AC-003)
        Backend-->>Mobile: 실패 결과
        Mobile-->>Executive: 오류 안내 또는 복구 경로
    end
```

## 정책과 상태 전이

### 권한과 역할

| 역할/조건 | 허용 | 제한 | 서버 판정 여부 |
|---|---|---|---|
| | | | |

### 상태 전이

| 현재 상태 | 이벤트 | 다음 상태 | 실패 조건 |
|---|---|---|---|
| | | | |

상태 lifecycle이 있는 기능은 외부에서 관찰 가능한 상태와 전이를 Mermaid
`stateDiagram-v2`로 반드시 작성한다. 전이 규칙의 상세 조건은 위 표가 소유하며, 다이어그램에는
내부 저장 과정이나 DB 상태를 넣지 않는다.

```mermaid
stateDiagram-v2
    [*] --> PENDING
    PENDING --> APPROVED: 승인 성공
    PENDING --> REJECTED: 반려 성공
    PENDING --> FAILED: 처리 실패
    APPROVED --> [*]
    REJECTED --> [*]
    FAILED --> PENDING: 재시도 가능
```

상태 lifecycle이 없는 기능은 예시를 제거하고 `해당 없음 — {상태를 관리하지 않는 근거}`를
명시한다.

## 외부 계약

기존 API처럼 시스템 밖에서 관찰되는 계약만 기록한다. 내부 모듈과 DB 구조는
ARCHITECTURE에서 다룬다.

### API

| 상태 | Method | Path | 목적 | 근거 |
|---|---|---|---|---|
| confirmed / observed / unknown | | | | |

#### 요청

```json
{}
```

#### 응답

```json
{}
```

#### 오류

| 조건 | HTTP/코드 | 사용자에게 필요한 결과 | 확실성 |
|---|---|---|---|
| | | | |

## 예외와 경계 조건

- 로딩:
- 빈 결과:
- 권한 없음:
- 네트워크 실패:
- 중복 요청:
- 오래된 데이터 또는 충돌:

## 인수 시나리오

| Case | Given | When | Then | 연결 요구사항 | 연결 흐름/시나리오 |
|---|---|---|---|---|---|
| AC-001 | | | | R-001 | F-001 |
| AC-002 | | | | R-001 | F-001-A1 |
| AC-003 | | | | R-001 | F-001-E1 |

## 미확정 사항

| 항목 | 필요한 결정/조사 | 담당 | 상태 |
|---|---|---|---|
| | | | open / blocked |

## 승인

| 날짜 | 검토자 | 결과 | 비고 |
|---|---|---|---|
| | | draft / review / approved | |

## 변경 기록

| 날짜 | 변경 | 작성자 |
|---|---|---|
| | | |
