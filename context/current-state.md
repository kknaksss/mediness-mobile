---
title: Current State
aliases:
  - 현재 상태
tags:
  - mediness-mobile
  - current-state
last_updated: 2026-08-03
---

# 현재 상태

이 문서는 세션 진입용 상태 요약이다. 세부 작업 상태는 [[docs/work_map|WORK Map]]이
정본이며, 여기에는 큰 확정 사항과 blocker만 둔다.

## 프로젝트 상태

- Flutter 기반 Android/iOS 공용 사내 결재 앱을 준비 중이다.
- 문서 파이프라인의 구조와 템플릿이 준비되었다.
- [[docs/spec/spec-001-cross-platform-app-foundation|SPEC-001]]과
  [[docs/architecture/arch-001-cross-platform-app-foundation|ARCH-001]]은 `approved`다.
- [[docs/work/work-001-cross-platform-flutter-foundation|WORK-001]]은 Android/iOS 공용
  기반 구현과 코드 리뷰를 마친 `review` 상태다. Android development APK의 Emulator
  install/launch 검증은 사용자 요청으로 후속 진행한다.
- 번호가 부여된 DESIGN은 아직 없으며 foundation은 상세 UI 계약이
  필요하지 않아 WORK-001에 생략 근거를 기록했다.
- Flutter 공용 scaffold, 양 플랫폼 `development`/`production` 환경 구성과 최소 launch surface가
  생성되었다. API·인증·결재 등 제품 기능은 아직 구현하지 않았다.
- 기존 Mediness 백엔드를 재사용하며 별도 모바일 백엔드는 범위에 없다.
- 디자인 기준선은 [[docs/design/v0.0.1/README|모바일 디자인 v0.0.1]]이다.

## 로컬 개발 환경

| 항목 | 상태 |
|---|---|
| Flutter SDK / Dart | FVM 4.1.2, Flutter 3.44.8 / Dart 3.12.2 준비 완료 |
| Xcode | 26.2 설치 |
| iOS Simulator | iOS 26.2 development 앱 build·install·launch 확인 후 RAM 절약을 위해 종료 |
| CocoaPods | 1.16.2 설치 |
| Java/JDK | OpenJDK 17.0.20 설치 |
| Android SDK/ADB | API 36 SDK·build tools·ADB·Emulator 준비, APK build 통과; Emulator install/launch 검증 연기 |

## 확정 사항

- 앱 코드는 Flutter 단일 코드베이스로 구성한다.
- `references/mediness-app`은 읽기 전용 참고 submodule이다.
- Flutter 3.44.8 stable을 FVM `.fvmrc`로 고정한다.
- Android/iOS 개인 테스트용 ID는 각 플랫폼에서 production
  `com.kknaks.mediness`, development `com.kknaks.mediness.dev`를 사용한다.
- 양 플랫폼의 표시 이름은 production `Mediness`, development `Mediness Dev`다.
- Android/iOS 모두 `development`/`production` 환경을 분리하고 환경 불일치를
  fail-closed로 처리한다.

## Blocker

- staging/production API origin
- 모바일 token family 및 secure storage 정책
- Apple/Google 조직 계정과 signing 주체
- push, deeplink, 첨부파일 백엔드 계약

위 Blocker는 WORK-001의 양 플랫폼 development scaffold와 로컬 검증을 막지
않는다. signed AAB/IPA와 제품 기능은 각 계약과 signing 입력이 준비된 후
별도 WORK로 진행한다.

Android Emulator install/launch는 제품 계약 blocker가 아니라 사용자가 후속으로 연기한
WORK-001의 남은 런타임 검증이다. 이 검증 전에는 WORK-001을 `done`으로 전환하지 않는다.

## 다음 진입점

- 요구사항: [[docs/spec_map|SPEC Map]]
- 아키텍처: [[docs/architecture_map|Architecture Map]]
- 디자인: [[docs/design_map|Design Map]]
- 작업: [[docs/work_map|WORK Map]]
