---
id: SPEC-001
title: Android/iOS 공용 앱 기반
status: approved
owner: documenter
created: 2026-08-03
updated: 2026-08-03
supersedes: []
tags:
  - mediness-mobile
  - flutter
  - android
  - ios
  - foundation
---

# SPEC-001 — Android/iOS 공용 앱 기반

> 하나의 Flutter 앱 기반이 Android와 iOS에서 빌드·설치·실행되고, 승인된 배포 설정이
> 제공되면 각 플랫폼의 릴리스 산출물을 만들 수 있어야 한다.

## 요약

모바일 빌드 담당자는 하나의 앱 기반을 Android와 iOS 양쪽에서 빌드하고 대상 기기에 설치한
뒤 실행 결과를 확인할 수 있어야 한다. 저장소는 사용자 승인된 application ID, Bundle ID,
signing 자격 증명과 정책, 필요한 빌드 환경이 외부에서 제공되면 플랫폼별 릴리스 산출물을
생성할 수 있는 상태를 지원해야 한다. 이 SPEC은 기반의 관찰 가능한 결과만 정의하며 실제
스토어 배포, 제품 기능, 백엔드 연동과 내부 Flutter 구조는 정의하지 않는다.

## 배경과 문제

- 현재 상황: 저장소에는 Flutter scaffold와 제품 코드가 아직 없고 Android/iOS 공용 앱을
  준비하는 단계다.
- 해결할 문제: 후속 제품 기능을 시작하기 전에 같은 앱이 두 플랫폼에서 빌드·설치·실행되는
  최소 기반과, 비밀값을 저장소에 넣지 않고 릴리스 빌드로 확장할 수 있는 경계를 확정해야 한다.
- 근거와 출처: 사용자 요청, `context/current-state.md`, `context/repo-map.md`, `AGENTS.md`.

## 대상과 이해관계자

| 대상 | 필요 | 영향 |
|---|---|---|
| 모바일 빌드 담당자 | Android/iOS 빌드·설치·실행과 실패 원인을 재현 가능하게 확인 | 플랫폼 기반의 준비 여부를 판단할 수 있음 |
| 릴리스 책임자 | 승인된 식별자와 signing 정책·자격 증명을 안전하게 제공해 산출물 생성 | 실제 배포 전에 조직 소유권과 배포 정책을 결정해야 함 |
| 제품 개발자 | 양 플랫폼에서 동작하는 공통 앱 기반 위에 후속 기능을 추가 | 제품 기능의 선행 조건을 명확히 확인할 수 있음 |

## 목표

- 하나의 Flutter 앱 기반을 Android에서 빌드하고 설치해 실행할 수 있다.
- 같은 Flutter 앱 기반을 iOS에서 빌드하고 설치해 실행할 수 있다.
- 사용자 승인된 앱 식별자, signing 설정과 빌드 환경이 제공되면 Android와 iOS 릴리스 산출물을
  생성할 수 있는 저장소 구조를 갖춘다.
- 필요한 전제조건이 없을 때 누락 항목과 조치 방향을 확인할 수 있는 실패 결과를 제공한다.
- signing 자격 증명과 기타 비밀값을 저장소에 커밋하지 않는다.

## 비목표

- App Store, TestFlight, Google Play 또는 기타 배포 채널에 실제 업로드·심사·출시하는 작업
- 제품 화면, 업무 기능, 인증, 알림, 딥링크, 첨부파일 또는 백엔드 연동
- 구체적인 Android application ID, iOS Bundle ID, 팀·계정, signing 자격 증명이나 배포 정책 확정
- Flutter 내부 아키텍처, 상태 관리, 모듈 구성, 디렉터리 세부 설계 또는 작업 순서 결정
- staging/production API origin과 API 요청·응답 계약 정의
- 스토어 메타데이터, 인증서 발급, provisioning profile 생성 또는 조직 계정 개설

## 확인된 사실과 제약

| 구분 | 내용 | 근거 | 확실성 |
|---|---|---|---|
| 플랫폼 | 앱은 Flutter 단일 코드베이스로 Android와 iOS를 지원한다. | 사용자 요청, `context/current-state.md` | confirmed |
| 현재 구현 | Flutter scaffold와 제품 기능은 아직 생성되지 않았다. | `context/current-state.md` | confirmed |
| 로컬 iOS 환경 | Xcode 26.2, iOS Simulator 26.2, CocoaPods 1.16.2가 사용 가능하다고 기록되어 있다. | `context/current-state.md` | observed |
| 로컬 Android 환경 | Java/JDK와 Android SDK/ADB는 현재 shell에서 확인되지 않았다. | `context/current-state.md` | observed |
| Flutter 도구 | 사용할 Flutter stable 버전과 고정 방식이 결정되지 않았고 Flutter SDK/Dart가 미설치로 기록되어 있다. | `context/current-state.md` | confirmed |
| 식별자 | Android application ID와 iOS Bundle ID는 사용자 승인이 필요한 미확정 사항이다. | `context/current-state.md`, `rules/task-pipeline.md` | confirmed |
| signing | Apple/Google 조직 계정, signing 주체와 배포 정책은 사용자 승인이 필요한 미확정 사항이다. | `context/current-state.md`, `rules/task-pipeline.md` | confirmed |
| 비밀값 | signing 파일, 자격 증명과 실제 운영 URL을 저장소에 넣지 않는다. | `AGENTS.md` | confirmed |
| 백엔드 | 이 기반은 백엔드 요청을 하지 않으며 API 계약을 필요로 하지 않는다. | 이 SPEC의 범위 | confirmed |

## 요구사항

| ID | 요구사항 | 우선순위 | 비고 |
|---|---|---|---|
| R-001 | 동일한 Flutter 앱 기반이 Android와 iOS 플랫폼 대상을 모두 제공해야 한다. | must | 내부 구성은 ARCHITECTURE 범위 |
| R-002 | 필요한 Android 전제조건이 제공되면 앱을 빌드하고 대상에 설치한 뒤 정상 실행을 관찰할 수 있어야 한다. | must | AC-001 |
| R-003 | 필요한 iOS 전제조건이 제공되면 같은 앱을 빌드하고 대상에 설치한 뒤 정상 실행을 관찰할 수 있어야 한다. | must | AC-002 |
| R-004 | 승인된 플랫폼 식별자, signing 설정·자격 증명과 빌드 환경이 제공되면 Android와 iOS 릴리스 산출물을 생성할 수 있어야 한다. | must | 실제 배포는 제외, AC-003 |
| R-005 | signing 자격 증명과 비밀값은 저장소에 포함하지 않고 외부에서 주입할 수 있어야 한다. | must | 주입 방식은 ARCHITECTURE 범위 |
| R-006 | 필수 도구, 식별자 또는 signing 전제조건이 없으면 누락 항목과 필요한 조치를 식별할 수 있는 실패 결과를 제공해야 한다. | must | AC-004, AC-005 |
| R-007 | 기반 앱의 빌드·설치·실행 과정은 백엔드 요청이나 API 계약에 의존하지 않아야 한다. | must | 제품 연동은 후속 SPEC 범위 |

## 사용자·업무 시나리오

### 흐름 개요

| Flow ID | Actor | Trigger | Preconditions | Success outcome | Related requirements |
|---|---|---|---|---|---|
| F-001 | 모바일 빌드 담당자 | Android 기반 검증 시작 | 승인·고정된 Flutter 버전, Android SDK/JDK, 대상 기기와 필요한 식별자 설정이 제공됨 | 앱이 Android 대상에 설치되어 실행됨 | R-001, R-002, R-006, R-007 |
| F-002 | 모바일 빌드 담당자 | iOS 기반 검증 시작 | 승인·고정된 Flutter 버전, Xcode/iOS 빌드 환경, 대상 기기와 필요한 식별자·signing 설정이 제공됨 | 같은 앱이 iOS 대상에 설치되어 실행됨 | R-001, R-003, R-006, R-007 |
| F-003 | 릴리스 책임자 | 플랫폼 릴리스 준비 검증 시작 | 승인된 식별자, signing 정책·자격 증명과 플랫폼 빌드 환경이 외부에서 제공됨 | Android/iOS 릴리스 산출물 생성 가능성과 비밀값 비포함이 확인됨 | R-004, R-005, R-006 |

### F-001 — 모바일 빌드 담당자 — Android 기반 검증

- Actor: 모바일 빌드 담당자
- Trigger: Android에서 공용 앱 기반의 동작을 확인한다.
- Preconditions: 승인·고정된 Flutter stable 버전, Android SDK/JDK, 실행 대상과 빌드에 필요한
  application ID 설정이 제공되어 있다.
- Postconditions: Android 대상에 앱이 설치되고 앱 시작 결과가 관찰된다.
- Related requirements: `R-001`, `R-002`, `R-006`, `R-007`
- Related acceptance cases: `AC-001`, `AC-004`

#### Main flow

1. 모바일 빌드 담당자가 Android 앱 기반 빌드를 시작한다.
2. Mobile App 빌드 결과가 성공으로 제공된다.
3. 모바일 빌드 담당자가 결과물을 Android 대상에 설치하고 실행한다.
4. Mobile App이 시작되어 실행 가능한 기반임을 관찰할 수 있다.

#### F-001-A1 — 모바일 빌드 담당자 — 다른 Android 대상에서 재검증

- Branch condition: 첫 검증 대상 대신 호환되는 다른 emulator 또는 연결 기기를 사용한다.
- Outcome: 대상이 달라도 같은 Android 앱 기반의 빌드·설치·실행 결과를 확인한다.
- Related acceptance cases: `AC-001`

1. 모바일 빌드 담당자가 사용 가능한 다른 Android 대상을 선택한다.
2. Mobile App이 선택된 대상에 설치되고 실행 가능한 결과를 제공한다.

#### F-001-E1 — 모바일 빌드 담당자 — Android 전제조건 누락

- Failure condition: Flutter 버전 고정, Android SDK/JDK, application ID 설정 또는 대상 환경 중
  하나 이상이 없거나 호환되지 않는다.
- Outcome: 성공으로 오인되는 산출물을 만들지 않고 누락 또는 비호환 항목과 조치 방향을 제공한다.
- Related acceptance cases: `AC-004`

1. Mobile App 빌드 절차가 사용할 수 없는 전제조건을 확인한다.
2. 모바일 빌드 담당자는 실패한 단계, 누락 항목과 필요한 환경 준비 조치를 확인한다.

### F-002 — 모바일 빌드 담당자 — iOS 기반 검증

- Actor: 모바일 빌드 담당자
- Trigger: iOS에서 Android와 동일한 공용 앱 기반의 동작을 확인한다.
- Preconditions: 승인·고정된 Flutter stable 버전, Xcode/iOS 빌드 환경, 실행 대상과 빌드에
  필요한 Bundle ID 및 대상에 요구되는 signing 설정이 제공되어 있다.
- Postconditions: iOS 대상에 같은 앱이 설치되고 앱 시작 결과가 관찰된다.
- Related requirements: `R-001`, `R-003`, `R-006`, `R-007`
- Related acceptance cases: `AC-002`, `AC-005`

#### Main flow

1. 모바일 빌드 담당자가 iOS 앱 기반 빌드를 시작한다.
2. Mobile App 빌드 결과가 성공으로 제공된다.
3. 모바일 빌드 담당자가 결과물을 iOS 대상에 설치하고 실행한다.
4. Mobile App이 시작되어 Android와 동일한 앱 기반임을 관찰할 수 있다.

#### F-002-A1 — 모바일 빌드 담당자 — 다른 iOS 대상에서 재검증

- Branch condition: 첫 검증 대상 대신 호환되는 다른 simulator 또는 승인된 연결 기기를 사용한다.
- Outcome: 대상별 요구사항이 충족되면 같은 iOS 앱 기반의 빌드·설치·실행 결과를 확인한다.
- Related acceptance cases: `AC-002`

1. 모바일 빌드 담당자가 사용 가능한 다른 iOS 대상을 선택한다.
2. Mobile App이 선택된 대상에 설치되고 실행 가능한 결과를 제공한다.

#### F-002-E1 — 모바일 빌드 담당자 — iOS 전제조건 누락

- Failure condition: Flutter 버전 고정, Xcode/iOS 빌드 환경, Bundle ID, 대상에 필요한 signing
  설정·계정 소유권 또는 실행 대상 중 하나 이상이 없거나 호환되지 않는다.
- Outcome: 성공으로 오인되는 산출물을 만들지 않고 누락 또는 비호환 항목과 조치 방향을 제공한다.
- Related acceptance cases: `AC-005`

1. Mobile App 빌드 절차가 사용할 수 없는 전제조건을 확인한다.
2. 모바일 빌드 담당자는 실패한 단계, 누락 항목과 필요한 승인·환경 준비 조치를 확인한다.

### F-003 — 릴리스 책임자 — 릴리스 산출물 준비 검증

- Actor: 릴리스 책임자
- Trigger: Android와 iOS의 릴리스 산출물 생성 준비 상태를 확인한다.
- Preconditions: 사용자 승인된 Android application ID와 iOS Bundle ID, 조직이 소유한 signing
  정책·자격 증명, 승인·고정된 Flutter 버전과 플랫폼 빌드 환경이 외부에서 제공되어 있다.
- Postconditions: 저장소에 비밀값을 포함하지 않고 각 플랫폼의 릴리스 산출물을 생성할 수 있다.
- Related requirements: `R-004`, `R-005`, `R-006`, `R-007`
- Related acceptance cases: `AC-003`, `AC-006`

#### Main flow

1. 릴리스 책임자가 승인된 식별자와 signing 설정·자격 증명을 외부 입력으로 제공한다.
2. 각 플랫폼의 릴리스 빌드를 수행한다.
3. Mobile App이 Android와 iOS의 릴리스 산출물 생성 결과를 제공한다.
4. 릴리스 책임자가 저장소 추적 파일에 signing 비밀값이 포함되지 않았음을 확인한다.

#### F-003-A1 — 릴리스 책임자 — 한 플랫폼만 준비 완료

- Branch condition: 한 플랫폼의 승인된 설정과 빌드 환경만 준비되어 있다.
- Outcome: 준비된 플랫폼의 검증 결과와 준비되지 않은 플랫폼의 누락 항목을 각각 구분해 확인한다.
- Related acceptance cases: `AC-006`

1. 릴리스 책임자가 준비된 플랫폼의 릴리스 검증을 수행한다.
2. Mobile App 빌드 절차는 플랫폼별 준비 상태를 독립적으로 보여 준다.

#### F-003-E1 — 릴리스 책임자 — 식별자 또는 signing 전제조건 누락

- Failure condition: 승인된 application ID, Bundle ID, signing 정책·자격 증명, 계정 소유권 또는
  필수 빌드 환경이 누락되어 있다.
- Outcome: 릴리스 성공을 보고하거나 비밀값을 저장소에 기록하지 않고, 플랫폼별 누락 항목과
  필요한 사용자 승인 또는 환경 준비 조치를 제공한다.
- Related acceptance cases: `AC-006`

1. 릴리스 빌드 절차가 플랫폼별 필수 입력과 환경을 확인한다.
2. 릴리스 책임자는 누락된 결정·권한·환경과 다음 조치를 확인한다.

## End-to-end Flow

```mermaid
sequenceDiagram
    actor Builder as 모바일 빌드 담당자
    actor Release as 릴리스 책임자
    participant Mobile as Mobile App
    participant Backend

    Note over Mobile,Backend: SPEC-001 범위에서는 Backend 요청을 보내지 않음 (R-007)
    Builder->>Mobile: F-001 Android 기반 검증 시작 (AC-001)
    alt F-001 정상: 전제조건 충족 (AC-001)
        Mobile-->>Builder: Android 빌드·설치·실행 성공
    else F-001-A1 대안: 다른 Android 대상 (AC-001)
        Mobile-->>Builder: 선택 대상에서 빌드·설치·실행 성공
    else F-001-E1 실패: Android 전제조건 누락 (AC-004)
        Mobile-->>Builder: 누락 항목과 조치 가능한 실패 결과
    end

    Builder->>Mobile: F-002 iOS 기반 검증 시작 (AC-002)
    alt F-002 정상: 전제조건 충족 (AC-002)
        Mobile-->>Builder: iOS 빌드·설치·실행 성공
    else F-002-A1 대안: 다른 iOS 대상 (AC-002)
        Mobile-->>Builder: 선택 대상에서 빌드·설치·실행 성공
    else F-002-E1 실패: iOS 전제조건 누락 (AC-005)
        Mobile-->>Builder: 누락 항목과 조치 가능한 실패 결과
    end

    Release->>Mobile: F-003 릴리스 준비 검증 시작 (AC-003)
    alt F-003 정상: 양 플랫폼 설정 준비 (AC-003)
        Mobile-->>Release: Android/iOS 릴리스 산출물과 비밀값 비포함 확인
    else F-003-A1 대안: 한 플랫폼만 준비 (AC-006)
        Mobile-->>Release: 플랫폼별 성공과 누락 상태를 분리해 제공
    else F-003-E1 실패: 식별자/signing/환경 누락 (AC-006)
        Mobile-->>Release: 누락 결정·권한·환경과 조치 방향
    end
    Note over Mobile,Backend: 모든 분기에서 Backend API 호출 없음
```

## 정책과 상태 전이

### 권한과 역할

| 역할/조건 | 허용 | 제한 | 서버 판정 여부 |
|---|---|---|---|
| 모바일 빌드 담당자 | 준비된 환경에서 개발용 빌드·설치·실행 검증 | 앱 식별자, signing 또는 배포 정책을 임의 확정할 수 없음 | 해당 없음 |
| 릴리스 책임자 | 사용자·조직이 승인한 식별자와 signing 입력으로 릴리스 산출물 생성 검증 | 실제 배포 승인이나 저장소 내 비밀값 저장은 허용되지 않음 | 해당 없음 |

### 상태 전이

해당 없음 — 이 SPEC은 지속되는 사용자·업무 상태를 생성하거나 변경하지 않고, 각 플랫폼의
빌드·설치·실행과 릴리스 준비 결과만 관찰한다.

## 외부 계약

### API

해당 없음 — SPEC-001의 앱 기반은 Backend와 통신하지 않으며 API 요청·응답 계약이 필요하지
않다. Backend 연동은 별도 후속 SPEC에서 확인된 계약을 근거로 정의한다.

## 예외와 경계 조건

- 로딩: 제품 데이터 로딩은 없다. 빌드·설치 진행 상태의 표현 방식은 후속 설계 범위다.
- 빈 결과: 해당 없음. 제품 데이터를 조회하지 않는다.
- 권한 없음: signing 계정·자격 증명 또는 대상 기기 권한이 없으면 해당 플랫폼과 필요한
  승인 주체를 식별하는 실패 결과를 제공한다.
- 네트워크 실패: Backend 요청은 없다. SDK나 의존성 확보에 네트워크가 필요할 경우의 캐시·복구
  방식은 후속 기술 설계와 WORK 검증 계획에서 정한다.
- 중복 요청: 해당 없음. 사용자 업무 요청을 전송하지 않는다.
- 오래된 데이터 또는 충돌: 해당 없음. 서버 데이터를 보관하거나 변경하지 않는다.
- 플랫폼 부분 성공: 한 플랫폼만 준비된 경우 그 결과를 다른 플랫폼의 성공으로 간주하지 않고
  플랫폼별 상태와 누락 항목을 분리한다.
- 비밀값 노출: signing 비밀값이 저장소 추적 대상에 포함되면 릴리스 준비 검증은 실패다.

## 인수 시나리오

| Case | Given | When | Then | 연결 요구사항 | 연결 흐름/시나리오 |
|---|---|---|---|---|---|
| AC-001 | 승인·고정된 Flutter 버전, Android SDK/JDK, application ID 설정과 호환 대상이 제공됨 | 모바일 빌드 담당자가 Android 앱을 빌드·설치·실행함 | 빌드와 설치가 성공하고 대상에서 앱 시작 결과를 관찰할 수 있음 | R-001, R-002, R-007 | F-001, F-001-A1 |
| AC-002 | 승인·고정된 Flutter 버전, Xcode/iOS 환경, Bundle ID와 대상에 필요한 signing 설정이 제공됨 | 모바일 빌드 담당자가 iOS 앱을 빌드·설치·실행함 | 빌드와 설치가 성공하고 대상에서 같은 앱의 시작 결과를 관찰할 수 있음 | R-001, R-003, R-007 | F-002, F-002-A1 |
| AC-003 | 양 플랫폼의 사용자 승인 식별자, 조직 소유 signing 정책·자격 증명과 빌드 환경이 외부에서 제공됨 | 릴리스 책임자가 Android와 iOS 릴리스 빌드를 수행함 | 각 플랫폼의 릴리스 산출물이 생성되고 signing 비밀값이 저장소 추적 파일에 포함되지 않음 | R-004, R-005, R-007 | F-003 |
| AC-004 | Flutter 버전 고정, Android SDK/JDK, application ID 설정 또는 대상 환경이 누락·비호환 상태임 | 모바일 빌드 담당자가 Android 검증을 시작함 | 실패한 단계와 누락·비호환 항목, 필요한 조치가 표시되고 성공으로 오인되는 결과를 남기지 않음 | R-006 | F-001-E1 |
| AC-005 | Flutter 버전 고정, Xcode/iOS 환경, Bundle ID, signing 계정 소유권·설정 또는 대상 환경이 누락·비호환 상태임 | 모바일 빌드 담당자가 iOS 검증을 시작함 | 실패한 단계와 누락·비호환 항목, 필요한 승인·조치가 표시되고 성공으로 오인되는 결과를 남기지 않음 | R-006 | F-002-E1 |
| AC-006 | 한 플랫폼만 준비되었거나 식별자, signing 정책·자격 증명, 계정 소유권 또는 빌드 환경이 누락됨 | 릴리스 책임자가 릴리스 준비를 검증함 | 플랫폼별 준비 결과와 누락된 결정·권한·환경이 구분되어 표시되고 비밀값이 저장소에 기록되지 않음 | R-004, R-005, R-006 | F-003-A1, F-003-E1 |

## 미확정 사항

| 항목 | 필요한 결정/조사 | 담당 | 상태 |
|---|---|---|---|
| Flutter stable 버전 | 사용할 stable 버전과 저장소에서의 버전 고정 방식을 승인해야 함 | 사용자 / 후속 ARCHITECTURE | blocked |
| Android application ID | 조직이 소유하고 배포에 사용할 식별자를 승인해야 함 | 사용자 / 릴리스 책임자 | blocked |
| iOS Bundle ID | Apple 조직이 소유하고 배포에 사용할 식별자를 승인해야 함 | 사용자 / 릴리스 책임자 | blocked |
| signing과 계정 소유권 | Apple/Google 조직 계정, signing 주체, 자격 증명 관리와 배포 정책을 승인해야 함 | 사용자 / 릴리스 책임자 | blocked |
| Android 빌드 환경 | Android SDK/ADB와 호환 JDK의 설치·사용 가능 여부 및 버전을 확인해야 함 | 모바일 빌드 담당자 | blocked |
| 실제 운영 배포 | 스토어 등록, 업로드, 심사와 출시 정책은 이 기반과 별도 작업으로 승인해야 함 | 사용자 / 릴리스 책임자 | open |

빌드 가능한 앱 기반은 실제 운영 배포 완료를 의미하지 않는다. 이 SPEC의 기반이 충족되어도
운영 배포에는 승인된 식별자와 조직 계정, signing 자격 증명·정책, 스토어 설정과 별도 배포
승인이 필요하다.

## 승인

| 날짜 | 검토자 | 결과 | 비고 |
|---|---|---|---|
| 2026-08-03 | 사용자 | approved | Android/iOS 공용 앱 기반 SPEC 승인 |

## 변경 기록

| 날짜 | 변경 | 작성자 |
|---|---|---|
| 2026-08-03 | Android/iOS 공용 앱 기반 초안 작성 | documenter |
| 2026-08-03 | 사용자 승인에 따라 상태를 approved로 전환 | Admin |
