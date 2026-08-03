---
id: ARCH-001
title: Android/iOS 공용 Flutter 앱 기반
status: approved
owner: documenter
created: 2026-08-03
updated: 2026-08-03
covers:
  - "[[docs/spec/spec-001-cross-platform-app-foundation|SPEC-001]]"
supersedes: []
tags:
  - mediness-mobile
  - flutter
  - android
  - ios
  - foundation
---

# ARCH-001 — Android/iOS 공용 Flutter 앱 기반

> Android와 iOS에서 재현 가능한 하나의 Flutter 앱 기반과, 외부 signing 입력이 준비되었을 때
> 릴리스 산출물을 생성할 수 있는 경계를 정의한다.

## 요약

하나의 독립형 Flutter 앱이 공용 Dart UI·도메인 코드를 사용하고 Android Kotlin 셸과 iOS Swift
셸을 제공한다. Flutter `3.44.8` stable을 FVM의 `.fvmrc`로 정확히 고정하고 앱 의존성의
`pubspec.lock`을 추적한다. 공식 supported-platforms 표는 현재 Flutter 3.44.7 기준이므로,
같은 3.44 계열의 기준선으로 Android API 24와 iOS 13을 채택하되
고정한 3.44.8이 생성하는 플랫폼 설정과의 일치 여부를 WORK에서 반드시 검증한다.
target/compile SDK의 정확한 값도 승인된 식별자로 scaffold를 생성한 뒤 고정 Flutter 템플릿의
생성값으로 확인한다. 양 플랫폼은 `development`와 `production` 환경을 같은 이름으로 분리하되
하나의 Dart entrypoint와 application composition을 공유한다. Android와 iOS 개인 테스트용
식별자는 각각 production `com.kknaks.mediness`, development `com.kknaks.mediness.dev`로 사용자
승인되었으며, 두 문자열은 플랫폼별로 별도 등록·구성한다. 표시 이름은 양 플랫폼에서 development
`Mediness Dev`, production `Mediness`다. 환경·식별자·signing 불일치는 fail-closed로 처리한다.
승인된 production/development 식별자와 표시 이름은 비밀값이
아니며 versioned Gradle/Xcode platform config에 커밋한다. signing 자격 증명·password·private
key·certificate·provisioning profile만 저장소 밖에서 제공한다. 승인된 양 플랫폼 개인 테스트 ID
이외의 회사 공식 식별자, signing 정책과 배포는 이 문서가 임의로 확정하지 않으며 Android AAB와 iOS
archive/IPA를 생성하는 지점까지만 다룬다.

## 연결 SPEC

| SPEC | 반영 요구사항 | 제외 또는 후속 범위 |
|---|---|---|
| [[docs/spec/spec-001-cross-platform-app-foundation|SPEC-001]] | R-001, R-002, R-003, R-004, R-005, R-006, R-007: 공용 앱, 양 플랫폼 빌드·실행, 릴리스 산출물, 비밀값 외부 주입, 실패 진단, 백엔드 비의존. `development`/`production` 분리는 R-004~R-006을 안전하게 충족하기 위한 내부 아키텍처 수단이다. | 실제 스토어 업로드·출시, 제품 기능, API 연동, 식별자·signing 정책의 조직 결정 |

## 범위

### 포함

- Android와 iOS만 대상으로 하는 하나의 standalone Flutter 앱
- Kotlin Android 셸, Swift iOS 셸, 공용 Dart UI·도메인 경계
- Flutter SDK와 Dart 패키지 의존성의 재현 가능한 버전 고정 방식
- Android API 24와 iOS 13 최소 지원선
- 로컬 debug 빌드·설치·실행과 외부 signing 입력을 사용하는 release 산출물 생성 경계
- Android product flavor와 iOS scheme/build configuration의 `development`/`production` 분리
- 하나의 공용 Dart application composition과 typed immutable 환경 구성 경계
- 환경별 식별자·표시 이름·산출물 분리 및 production fail-closed 검증
- 비밀값이 저장소에 들어가지 않는 구성 원칙과 전제조건 실패 진단
- 향후 디자인 구현을 수용할 최소 모듈 경계와 후속 검증 계획

### 제외

- App Store, TestFlight, Google Play 업로드·심사·출시와 CI/CD 자동 배포
- 회사 공식 앱 식별자, Apple/Google 조직 계정과 signing 정책 결정
- 실제 development/production API origin 값, 인증, 네트워크 계층과 백엔드 계약
- 제품 데이터 모델, 로컬 DB, secure storage, push, deeplink와 첨부파일
- [[docs/design/v0.0.1/README|디자인 v0.0.1]]의 상세 화면 구현과 디자인 승인

## 현재 상태와 근거

| 관찰 내용 | 근거 파일/문서 | 확실성 | 영향 |
|---|---|---|---|
| Flutter SDK와 Dart 실행 파일이 현재 shell에 없다. | 2026-08-03 로컬 `command -v flutter`, `command -v dart` 확인 | observed | SDK 설치 전에는 scaffold, analyze, test와 Flutter 빌드를 실행할 수 없다. |
| `java` 명령은 있으나 Java runtime을 찾지 못한다. | 2026-08-03 로컬 `java -version` 결과 | observed | 호환 JDK 준비 전 Android 빌드를 실행할 수 없다. |
| Android SDK 도구와 ADB가 현재 shell에 없다. | 2026-08-03 로컬 `command -v sdkmanager`, `command -v adb` 확인 | observed | Android 빌드·설치·실행 검증이 불가능하다. |
| Xcode 26.2와 iOS 26.2 Simulator runtime이 있다. | 2026-08-03 로컬 `xcodebuild -version`, `xcrun simctl list runtimes` 결과 | observed | Flutter 설치 후 iOS simulator 검증 기반으로 사용할 수 있다. |
| CocoaPods 1.16.2가 있다. | 2026-08-03 로컬 `pod --version` 결과 | observed | iOS plugin 의존성 설치 기반이 준비되어 있다. |
| 공식 macOS release manifest의 현재 stable은 Flutter 3.44.8, Dart 3.12.2이다. | [Flutter macOS release manifest](https://storage.googleapis.com/flutter_infra_release/releases/releases_macos.json), [Flutter SDK archive](https://docs.flutter.dev/install/archive) (2026-08-03 확인 기준) | confirmed | Flutter 3.44.8을 프로젝트 SDK의 정확한 고정값으로 사용한다. |
| 공식 supported-platforms 표는 현재 `As of Flutter 3.44.7`로 버전이 명시되어 있으며 Android API 24~37, iOS 13~26을 보고한다. | [Supported deployment platforms](https://docs.flutter.dev/reference/supported-platforms) (2026-08-03 확인 기준) | confirmed | 같은 3.44 계열의 채택 기준선으로 Android 24, iOS 13을 사용하되 pinned 3.44.8 생성 설정을 WORK에서 반드시 검증한다. |
| Flutter는 Android product flavor와 iOS scheme/configuration 기반 flavor 구성을 공식 문서화한다. | [Set up Flutter flavors for Android](https://docs.flutter.dev/deployment/flavors), [Set up Flutter flavors for iOS and macOS](https://docs.flutter.dev/deployment/flavors-ios) (2026-08-03 확인 기준) | confirmed | 양 플랫폼에 동일한 `development`/`production` flavor 이름과 platform flavor 선택 경계를 적용한다. |
| Android와 iOS 개인 테스트용 production ID는 `com.kknaks.mediness`, development ID는 `com.kknaks.mediness.dev`로 각각 사용자 승인되었다. | 2026-08-03 사용자 결정 | confirmed | 같은 문자열을 Android Gradle과 iOS Xcode의 별도 플랫폼 등록·구성에 각각 커밋한다. 회사 공식 앱에는 별도 승인된 ID와 앱 구성이 필요하다. |
| 양 플랫폼 표시 이름은 development `Mediness Dev`, production `Mediness`로 사용자 승인되었다. | 2026-08-03 사용자 결정 | confirmed | 구현 시 Gradle/Xcode 환경별 non-secret 설정에 커밋한다. icon/badge 상세는 DESIGN 범위다. |
| signing 정책과 credential은 별도 사용자·조직 결정 사항이다. | [[docs/spec/spec-001-cross-platform-app-foundation|SPEC-001]], [[rules/task-pipeline|Task Pipeline]] | confirmed | ID와 표시 이름 승인만으로 production release signing이 준비된 것은 아니다. |
| 백엔드와 API는 이 기반의 범위가 아니다. | [[docs/spec/spec-001-cross-platform-app-foundation|SPEC-001]] R-007 | confirmed | 네트워크·인증·DB 의존성을 추가하지 않는다. |

## 제약사항

- 기존 백엔드 계약: 이 기반은 백엔드를 호출하지 않는다. endpoint, 필드, 환경 URL을 만들지 않는다.
- 모바일 플랫폼: Android/iOS만 생성하며 Kotlin과 Swift를 네이티브 언어로 사용한다. 공식 지원선
  밖의 OS는 보장하지 않는다.
- 보안과 개인정보: keystore, key password가 든 `key.properties`, `.p12`, `.p8`, provisioning
  profile, API key와 실제 URL을 추적하지 않는다.
- versioned non-secret config: 승인된 production application ID와 Bundle ID, 그 base에
  `.dev`를 붙인 development ID, 승인된 표시 이름은 Gradle/Xcode 설정에 명시적으로 커밋한다.
  식별자를 signing secret처럼 외부 주입하지 않는다.
- 운영과 배포: 릴리스 파일 생성 가능성까지만 검증한다. 스토어 등록·업로드·출시는 별도 승인과
  WORK가 필요하다.
- 환경: Android와 iOS에서 `development`, `production` 이름을 동일하게 사용한다. production
  release가 development 식별자·구성·signing으로 fallback하는 경로를 허용하지 않는다.
- 성능과 가용성: 기반 앱은 네트워크나 지속 데이터를 사용하지 않는다. 시작 화면의 정상 렌더링과
  앱 시작 실패 부재를 최소 기준으로 삼는다.
- scaffold: Android와 iOS 개인 테스트 platform config에는 각각 승인된 production
  `com.kknaks.mediness`, development `com.kknaks.mediness.dev`와 표시 이름 `Mediness`/
  `Mediness Dev`만 사용한다. 동일 문자열이라도 Android application ID와 iOS Bundle ID는 별도
  플랫폼 등록·구성이다. 어느 플랫폼에도 회사 공식 식별자처럼 보이는 placeholder를 버전 관리에
  넣지 않는다.

## 시스템 컨텍스트

```text
모바일 빌드 담당자
  └─ 고정된 FVM/Flutter 명령 ──> standalone Flutter app
                                  ├─ one shared Dart entrypoint/composition
                                  │   └─ immutable AppEnvironment/configuration
                                  │       ├─ appFlavor: development | production
                                  │       └─ build-time non-secret defines
                                  ├─ Android Kotlin shell
                                  │   ├─ development productFlavor ──> device/emulator
                                  │   └─ production productFlavor ──> release build
                                  └─ iOS Swift shell
                                      ├─ development scheme/config ──> device/simulator
                                      └─ production scheme/config ──> release build

versioned platform config
  ├─ Android: committed productFlavors
  │   ├─ production: com.kknaks.mediness / Mediness
  │   └─ development: com.kknaks.mediness.dev / Mediness Dev
  └─ iOS: committed schemes/configurations
      ├─ production: com.kknaks.mediness / Mediness
      └─ development: com.kknaks.mediness.dev / Mediness Dev

릴리스 책임자
  └─ 저장소 밖 production signing 입력 ──> committed production platform config로 release build
                                        ├─ Android AAB
                                        └─ iOS xcarchive/IPA

Backend / API / local DB: 이 아키텍처에서는 연결하지 않음
Store upload/release: 산출물 경계 밖의 별도 승인 작업
```

## 컴포넌트 구조

| 컴포넌트 | 책임 | 입력/출력 | 의존성 |
|---|---|---|---|
| `lib/app` | 앱 bootstrap, root widget, navigation과 최상위 구성의 조립 | platform launch → root UI | `core`, `theme`, `features` |
| 환경 구성 경계 | platform `appFlavor`와 build-time define을 읽어 typed immutable `AppEnvironment`/configuration으로 검증·변환. 정확한 class/file 이름은 WORK에서 정함 | flavor + non-secret define → validated environment 또는 시작 실패 | Dart/Flutter SDK; application composition은 하나만 유지 |
| `lib/core` | 여러 기능이 공유할 비 UI 기반 타입·유틸리티와 환경 구성 contract의 경계 | 공용 입력 → 공용 결과 | Dart/Flutter SDK; 기반 단계에서는 최소화 |
| `lib/theme` | Material 3 `ThemeData`와 Medi token/component theme 경계 | 디자인 토큰 → themed UI | Flutter Material 3; 디자인 상세는 후속 DESIGN |
| `lib/widgets` | `Medi*` 공용 표현 컴포넌트 경계 | 모델·callback → 재사용 UI | `theme`; 제품 규칙은 소유하지 않음 |
| `lib/features` | 기능별 UI·상태·도메인 코드의 소유 경계 | feature event → feature UI/state | `core`, `theme`, `widgets` |
| Android Kotlin 셸 | committed `development`/`production` productFlavors, application ID·표시 이름, lifecycle, Gradle과 외부 signing 경계 | 공용 Dart app + versioned flavor config + 외부 signing → 환경별 APK/AAB | pinned Flutter, Android SDK/JDK, Gradle |
| iOS Swift 셸 | committed matching scheme/build configuration, Bundle ID·표시 이름, lifecycle, Xcode/CocoaPods와 외부 signing 경계 | 공용 Dart app + versioned flavor config + 외부 signing → 환경별 app/xcarchive/IPA | pinned Flutter, Xcode, CocoaPods, Apple signing |

[[docs/design/v0.0.1/README|디자인 v0.0.1]]의 Material 3 + 직접 `Medi*` 컴포넌트 방향은
관찰된 입력으로만 사용한다. 이 기반은 빈 shell 또는 최소 launch surface를 허용하지만 상세
화면, 토큰 이식과 내비게이션은 DESIGN/WORK에서 확정한다.

## 데이터 흐름

### 흐름 1 — 개발용 빌드·설치·실행

1. 담당자가 저장소의 `.fvmrc`가 가리키는 Flutter SDK를 준비하고 환경 진단을 수행한다.
2. FVM을 통해 의존성을 복원하고 `development` flavor의 debug 빌드를 실행한다.
3. Flutter tool이 공용 Dart entrypoint를 실행하면서 platform `appFlavor`와 build-time
   `APP_ENV=development`를 환경 구성 경계에 전달한다.
4. 구성 경계는 두 환경 값의 일치와 non-secret 입력을 검증하고 immutable development
   configuration을 공용 application composition에 제공한다. 환경이 다르거나 알 수 없으면 앱
   시작을 중단한다.
5. Android와 iOS는 각 platform config에 별도로 committed한 `com.kknaks.mediness.dev`와
   `Mediness Dev`를 사용한다. 같은 ID 문자열이지만 Android application ID와 iOS Bundle ID는
   플랫폼별로 독립된 등록·구성이다.
6. 빌드 결과를 emulator/simulator 또는 로컬 기기에 설치하고 최소 launch surface를 실행한다.
   가능한 대상에서는 platform debug signing을 사용하며 production signing 입력을 요구하지 않는다.
7. 전제조건이 없으면 실패한 명령, 누락 도구와 플랫폼을 분리해 보고하며 다른 플랫폼 성공으로
   대체하지 않는다.

### 흐름 2 — Android 릴리스 산출물

1. 릴리스 책임자가 versioned Gradle config에 개인 테스트용 production application ID
   `com.kknaks.mediness`와 표시 이름 `Mediness`가 커밋되어 있음을 확인하고 조직 소유의 저장소 밖
   Android signing 입력을 준비한다.
2. `production` product flavor와 `APP_ENV=production`의 일치, committed production base ID,
   외부 signing configuration 존재를 사전 검증한다. development ID/config/signing fallback은 실패다.
3. 추후 WORK에서 정한 비밀값 비추적 주입 절차로 Gradle signing이 입력을 참조한다.
4. `fvm flutter build appbundle --flavor production --release --dart-define=APP_ENV=production`이
   production AAB를 별도 식별
   가능한 경로·파일명으로 생성한다. flavor 구성은
   [Set up Flutter flavors for Android](https://docs.flutter.dev/deployment/flavors), 공식 release
   절차와 출력은
   [Build and release an Android app](https://docs.flutter.dev/deployment/android)를 따른다.
5. 산출물의 application ID, environment label과 signing 상태, 추적 파일 내 비밀값 부재를
   검증한다. development 산출물과 섞지 않고 업로드하지 않는다.

### 흐름 3 — iOS 릴리스 산출물

1. 릴리스 책임자가 versioned Xcode config에 개인 테스트용 production Bundle ID
   `com.kknaks.mediness`와 표시 이름 `Mediness`가 커밋되어 있음을 확인하고 Apple Developer
   Program 접근과 조직 소유의 저장소 밖 signing 입력을 준비한다.
2. `production` scheme/configuration과 `APP_ENV=production`의 일치, committed production base
   Bundle ID, 승인된 Team/signing mode 설정과 외부 credential 존재를 사전 검증한다. development
   ID/config/signing fallback은 실패다.
3. macOS/Xcode 환경에서 team, certificate와 provisioning을 조직 정책에 따라 외부 구성한다.
4. `fvm flutter build ipa --flavor production --release --dart-define=APP_ENV=production`이
   production xcarchive와 IPA를 별도 식별
   가능한 경로·파일명으로 생성한다. flavor 구성은
   [Set up Flutter flavors for iOS and macOS](https://docs.flutter.dev/deployment/flavors-ios), 공식
   전제조건과 출력은
   [Build and release an iOS app](https://docs.flutter.dev/deployment/ios)를 따른다.
5. 산출물의 Bundle ID, environment label과 signing 상태, 추적 파일 내 비밀값 부재를 검증한다.
   development 산출물과 섞지 않고 TestFlight/App Store에 업로드하지 않는다.

## 빌드와 구성 흐름

| 목적 | 입력 | 명령/결과 경계 | 저장소 정책 |
|---|---|---|---|
| SDK 선택 | committed `.fvmrc`: Flutter `3.44.8` | 모든 Flutter 명령은 FVM 경유 | SDK binary는 추적하지 않음 |
| 패키지 복원 | `pubspec.yaml`, committed `pubspec.lock` | `fvm flutter pub get` | 앱의 직접·전이 의존 버전을 lockfile로 재현. [Flutter dependency management](https://docs.flutter.dev/packages-and-plugins/dependency-management) 준수 |
| 공용 환경 선택 | platform `appFlavor` + `APP_ENV` build define | 값이 같은 `development`/`production`일 때만 immutable configuration 생성 | 하나의 Dart entrypoint/composition; 환경별 코드 복제 금지 |
| Android development | committed `com.kknaks.mediness.dev` + `Mediness Dev`, SDK/JDK/대상 | `fvm flutter build apk --flavor development --debug --dart-define=APP_ENV=development`; dev APK 설치·실행 | Gradle에 추적; platform debug signing 허용, production signing 불필요 |
| iOS development | committed `com.kknaks.mediness.dev` + `Mediness Dev`, Xcode/Simulator/CocoaPods | `fvm flutter build ios --flavor development --simulator --debug --dart-define=APP_ENV=development`; dev app 설치·실행 | Xcode config에 별도 추적; simulator는 production signing 불필요 |
| Android production | committed `com.kknaks.mediness` + `Mediness` + 조직 소유 외부 keystore 설정 | `fvm flutter build appbundle --flavor production --release --dart-define=APP_ENV=production`; production AAB | Gradle에 추적; keystore/password는 추적 금지, dev fallback 금지 |
| iOS production | committed `com.kknaks.mediness` + `Mediness` + 승인된 Apple Team/signing mode 설정 + 외부 credential | `fvm flutter build ipa --flavor production --release --dart-define=APP_ENV=production`; production xcarchive/IPA | Xcode config에 별도 추적; private key/certificate/profile은 추적 금지, dev fallback 금지 |
| 향후 API 구성 | 환경별 외부 `API_ORIGIN` build define | Backend 계약이 추가된 이후에만 해당 환경 구성으로 검증·주입 | 실제 origin을 저장소에 넣지 않으며 누락·환경 불일치 시 build/start validation 실패 |

CI provider와 workflow는 선택하지 않았다. 같은 고정 SDK와 명령을 사용할 CI 검증은 후속 제안이며,
provider, runner, secret store와 release gate를 별도 아키텍처 또는 WORK에서 승인해야 한다.

## API 연동 설계

해당 없음 — SPEC-001은 Backend 요청에 의존하지 않는다. `development`/`production` flavor는
릴리스 구성 격리를 위한 아키텍처 수단이며 endpoint 계약을 발명하지 않는다. Backend 계약이
생기는 후속 작업에서는 환경별 `API_ORIGIN`을 저장소 밖 build-time 입력으로 필수 제공하고,
선택된 `appFlavor`/`APP_ENV`와 origin 환경이 누락되거나 불일치하면 build 또는 start validation을
fail-closed로 처리한다. 현재는 실제 origin이나 endpoint를 기록하지 않는다.

| 계약 | 호출 주체 | 인증/권한 | 캐시/재시도 | 오류 처리 |
|---|---|---|---|---|
| Backend API 없음 | 해당 없음 | 해당 없음 | 해당 없음 | 현재 네트워크 계층을 만들지 않으며 후속 SPEC에서 환경별 origin과 함께 정의 |

## 데이터 모델과 DB

### 데이터 소유권

| 데이터 | 정본 시스템 | 모바일 저장 여부 | 보존/삭제 정책 |
|---|---|---|---|
| 앱 SDK·패키지 버전 선언 | 모바일 저장소 | `.fvmrc`, `pubspec.yaml`, `pubspec.lock`만 추적 | 변경은 문서 승인과 WORK 검증을 거침 |
| Android 개인 테스트 ID·표시 이름 | 모바일 저장소 | `com.kknaks.mediness`/`Mediness`, `com.kknaks.mediness.dev`/`Mediness Dev`를 Gradle productFlavors에 추적 | 사용자 승인 confirmed; 회사 공식 앱에는 재사용하지 않고 별도 ID/app 승인 필요 |
| iOS 개인 테스트 ID·표시 이름 | 모바일 저장소 | 같은 ID/name 쌍을 별도 Xcode scheme/build configuration에 추적 | 사용자 승인 confirmed; Android 등록과 독립적이며 회사 공식 앱에는 별도 ID/app 승인 필요 |
| signing 자격 증명 | Apple/Google 조직의 승인된 외부 비밀 저장소 | 저장하지 않음 | 조직 정책 소유; 저장소에 복사하지 않음 |
| Apple Team ID와 signing mode | Apple 조직의 승인된 non-secret 설정 | 승인 후 저장 위치를 WORK에서 확정 | signing credential과 구분하며 값을 임의로 만들지 않음 |
| development/production API origin | 후속 Backend 계약과 승인된 외부 환경 구성 | 저장하거나 커밋하지 않음 | Backend 연동 전에는 값이 필요 없고, 연동 후 환경별 build-time 주입 |
| 제품·사용자 데이터 | 해당 없음 | 저장하지 않음 | 후속 SPEC/ARCHITECTURE에서 결정 |

### 테이블 또는 로컬 저장소

| 상태 | 테이블/저장소 | 목적 | 소유 시스템 |
|---|---|---|---|
| not-required | backend DB | 이 기반은 API를 호출하지 않음 | 해당 없음 |
| not-required | mobile local DB / secure storage | 지속할 제품·인증 데이터가 없음 | 해당 없음 |

#### 스키마

해당 없음 — 기반 앱은 런타임 데이터를 지속하지 않는다.

### 관계

해당 없음 — 데이터 모델을 정의하지 않는다.

### 마이그레이션

- 적용 순서: 해당 없음.
- 하위 호환: SDK 또는 최소 OS 변경은 별도 아키텍처 변경과 플랫폼 빌드 검증이 필요하다.
- 데이터 백필: 해당 없음.
- 롤백: scaffold WORK에서 생성된 변경만 되돌리고 외부 자격 증명은 저장소와 독립적으로 유지한다.

## 상태 관리와 동시성

- 상태 소유자: typed immutable 환경 구성은 앱 bootstrap에서 한 번 생성되어 공용 application
  composition에 전달된다. 기반 단계에는 지속 제품 상태가 없고 최소 launch surface의 일시 UI
  상태만 Flutter widget tree가 소유한다.
- 갱신 이벤트: 환경 구성은 runtime 중 변경하지 않으며 변경에는 다른 flavor/build가 필요하다.
  그 밖에는 앱 시작과 플랫폼 lifecycle 이벤트만 있다.
- 중복 요청: API나 사용자 업무 요청이 없어 해당 없음.
- 낙관적/비관적 동시성: 해당 없음.
- 오래된 데이터 처리: 데이터 복원·캐시가 없어 해당 없음.

상태 관리 패키지는 기반만으로 선택하지 않는다. 실제 기능의 상태·동시성 요구가 승인된 후 별도
아키텍처에서 선택해 불필요한 의존성을 피한다.

## 보안과 개인정보

- 인증과 세션: 이 기반에는 인증·세션이 없다.
- 인가: 제품 권한 판정이 없다. Apple/Google 계정과 signing 접근 권한은 조직이 저장소 밖에서
  통제한다.
- 저장 시 보호: 제품 데이터와 자격 증명을 로컬에 저장하지 않는다. secure storage 선택도
  후속 인증 계약까지 보류한다.
- 전송 시 보호: Backend 통신이 없어 해당 없음. SDK·패키지 다운로드는 공식 toolchain 절차를
  사용한다.
- 로그와 민감정보: 빌드 로그, 오류 메시지와 CI 산출물에 password, private key, token, profile
  내용 또는 실제 운영 URL을 출력하지 않는다.
- 추적 금지: keystore, credential이 든 `key.properties`, `.p12`, `.p8`, provisioning profile,
  API key와 실제 URL을 git 추적 대상에 두지 않는다. 추후 non-secret 예시와 ignore 규칙만
  승인된 WORK로 추가할 수 있다.
- 식별자와 표시 이름: application ID, Bundle ID와 display name은 signing secret이 아니다.
  승인된 development/production 값을 versioned Gradle/Xcode config에 커밋하고 build
  manifest/plist와 비교한다.
- 환경 격리: production build는 production flavor/scheme, base ID, `APP_ENV=production`과 조직
  signing이 모두 일치해야 한다. 어느 하나라도 development 값이면 즉시 실패하고 fallback하지
  않는다.
- non-secret config: 승인된 식별자와 표시 이름은 versioned platform config에 커밋한다. 환경
  label은 build-time define으로 공급할 수 있다. 실제 API origin은 Backend 계약 후 외부 주입하며
  저장소에 커밋하지 않는다.

## 오류, 복구와 오프라인

| 실패 유형 | 감지 | 사용자 영향 | 복구/재시도 |
|---|---|---|---|
| Flutter/FVM 미설치 또는 SDK 버전 불일치 | version/doctor 명령 실패 또는 `.fvmrc` 불일치 | 모든 Flutter 작업 중단 | 3.44.8 설치 후 같은 명령 재실행; 다른 SDK 결과를 성공으로 간주하지 않음 |
| Android SDK/JDK/ADB 누락·비호환 | doctor, tool version, device list와 build 결과 | Android만 build/install/launch 불가 | 호환 도구 설치 후 Android 검증 재실행; iOS 결과와 분리 보고 |
| Xcode/CocoaPods/Simulator 누락·비호환 | doctor, Xcode/Pod/runtime 확인과 build 결과 | iOS만 build/install/launch 불가 | 공식 iOS 전제조건 복구 후 iOS 검증 재실행 |
| flavor 또는 환경 값 누락·불일치 | `appFlavor`, `APP_ENV`, platform scheme/configuration 사전·시작 검증 | 잘못된 환경 실행 또는 production 오염 위험 | build/start를 즉시 실패시키고 올바른 flavor와 define으로 다시 생성; fallback 금지 |
| production에 development ID/표시/config 사용 | 산출물 manifest/plist, application ID/Bundle ID, display name과 environment label 검사 | 잘못된 앱 배포 위험 | 산출물을 폐기하고 production base ID/config으로 재빌드; release로 인정하지 않음 |
| signing 입력 또는 조직 권한 누락 | release build 사전 점검과 platform build 오류 | 해당 플랫폼 release 산출물 생성 불가 | 승인된 소유자에게 외부 입력 요청; debug 결과와 분리 보고 |
| API origin 누락·환경 불일치(후속 Backend 연동 시) | build/start configuration validation | 잘못된 Backend 연결 위험 | build/start 실패; 해당 환경의 외부 `API_ORIGIN`을 승인된 위치에서 다시 주입 |
| 패키지 확보 네트워크 실패 | pub get 종료 코드 | 새 환경에서 빌드 불가 | 연결 복구 후 lockfile 기준 재시도; lockfile 임의 갱신 금지 |
| 3.44 계열 최소 OS baseline과 3.44.8 생성 설정 불일치 | scaffold 후 Gradle/Xcode 설정을 Flutter 3.44.7 기준 supported-platforms 표와 비교 | 승인된 Android 24/iOS 13 지원을 그대로 적용할 수 없음 | 구현을 중단하고 pinned 3.44.8 생성 설정과 공식 근거를 기준으로 ARCHITECTURE 재검토 |
| 추적 파일에서 비밀값 탐지 | tracked-secret scan | 릴리스 준비 검증 실패 | 배포 중단, 노출 자격 증명 폐기·교체를 조직 소유자에게 요청하고 안전한 주입으로 복구 |
| 한 플랫폼만 성공 | 플랫폼별 검증 결과 | 전체 성공으로 오인할 위험 | 성공/실패/미실행을 플랫폼별로 기록하고 누락 플랫폼을 후속 검증 |

제품 데이터가 없으므로 앱의 오프라인 제품 동작은 정의하지 않는다. 패키지 다운로드 실패는 build
toolchain 오류이며 앱 런타임 오프라인 정책과 구분한다.

## 관측성과 운영

- 로그: build/doctor/test 명령, exit code와 플랫폼별 산출물 위치를 WORK evidence에 기록한다.
- 메트릭: 기반 단계에서 런타임 telemetry를 추가하지 않는다.
- 추적: API 요청이 없어 distributed tracing은 해당 없음.
- 알림: 자동 운영 알림이나 CI provider는 선택하지 않았다.
- 진단 시 민감정보 제외: 명령 출력과 첨부 evidence를 공유하기 전에 식별 가능한 계정 정보,
  signing 경로·값과 token 포함 여부를 확인한다.

## 성능과 용량

| 항목 | 목표/제약 | 측정 방법 |
|---|---|---|
| 앱 시작 | 지원 대상에서 최소 launch surface가 오류 없이 나타남 | emulator/simulator 설치 후 수동 launch와 오류 로그 확인 |
| 플랫폼 독립성 | 공용 Dart 소스에서 Android/iOS 앱이 각각 생성됨 | 두 플랫폼 debug build/install/launch 결과 비교 |
| 산출물 | 외부 signing이 준비된 플랫폼에서 공식 release 파일 생성 | AAB와 xcarchive/IPA 파일 존재·signing 검증 |
| 환경 격리 | development와 production이 platform ID, 표시 이름, 구성과 산출물로 구분됨 | 양 환경을 build하고 manifest/plist/configuration 및 설치 공존 확인 |
| 재현성 | `.fvmrc`와 `pubspec.lock` 기준으로 동일 toolchain·의존성 해석 | 깨끗한 환경 또는 CI에서 version/pub get/analyze/test/build 재실행(후속) |

구체적인 시작 시간, binary 크기와 메모리 예산은 제품 화면·자산·의존성이 없는 현재 단계에서
확정하지 않는다.

## 기술 결정

| 결정 | 선택 | 대안 | 근거 | 상태 |
|---|---|---|---|---|
| 앱 형태 | Android/iOS만 갖는 standalone Flutter 앱 하나 | 플랫폼별 앱, 웹/desktop 동시 생성 | SPEC-001의 단일 코드베이스와 최소 플랫폼 범위를 직접 충족 | approved |
| 네이티브 셸 언어 | Android Kotlin, iOS Swift | Java, Objective-C | Flutter 신규 프로젝트의 현대적 기본 방향과 후속 native 확장성 | approved |
| Flutter SDK | `3.44.8` stable | floating stable, 임의 로컬 버전 | 2026-08-03 공식 macOS release manifest의 current stable을 정확히 고정해 재현성 확보 | approved |
| 버전 고정 | committed `.fvmrc`와 FVM 경유 명령 | 시스템 전역 Flutter만 사용 | 개발자·향후 CI가 동일 SDK를 명시적으로 선택; [FVM documentation](https://fvm.app/) 참고 | approved |
| Dart 패키지 고정 | 앱의 `pubspec.lock` 추적 | lockfile 미추적 | 앱 빌드의 직접·전이 의존 버전 재현 | approved |
| 최소 OS | Android API 24, iOS 13 | 더 낮은 비공식 대상, 근거 없는 상향 | Flutter 3.44.7 기준 공식 표를 같은 3.44 계열의 baseline으로 채택하고 pinned 3.44.8 생성 설정을 WORK에서 필수 검증 | approved |
| target/compile SDK | pinned Flutter template 생성값을 WORK에서 확인 | 현재 문서에서 숫자 추측 | SDK template과 platform tooling의 실제 생성 결과를 근거로 고정 | approved |
| 코드 경계 | `app/core/theme/widgets/features` | 초기 단일 파일, 과도한 패키지 분리 | 디자인 handoff와 후속 기능 확장을 수용하면서 package 수준 분리는 보류 | approved |
| UI 기반 | Material 3 + 직접 `Medi*` 컴포넌트 경계 | shadcn/forui 계열 UI 패키지 | v0.0.1 handoff의 관찰된 방향을 수용; 상세 구현은 DESIGN 이후 | approved |
| 상태 관리 | 기반 단계에서 외부 패키지 선택 안 함 | 즉시 Riverpod/BLoC 등 도입 | 지속 상태와 기능 요구가 없어 선택 근거가 아직 없음 | approved |
| 환경 이름 | 양 플랫폼 `development`, `production` | staging, 축약형 dev/prod, 플랫폼별 다른 이름 | 공식 platform flavor 구조를 사용하면서 명령과 산출물의 환경 의미를 일치 | approved |
| Android 환경 | 개인 테스트용 committed productFlavors: production `com.kknaks.mediness`, development `com.kknaks.mediness.dev` | build마다 ID 선택, 단일 ID, 별도 앱 프로젝트 | 사용자가 Android 개인 테스트 범위로 두 non-secret ID와 `.dev` 파생을 승인 | approved |
| iOS 환경 | 개인 테스트용 committed schemes/build configurations: production `com.kknaks.mediness`, development `com.kknaks.mediness.dev` | build마다 ID 선택, 단일 Bundle ID, 별도 Xcode project | 사용자가 iOS 개인 테스트 범위로 두 non-secret ID와 `.dev` 파생을 승인; Android 등록과 독립 | approved |
| 표시 이름 | development `Mediness Dev`, production `Mediness`를 양 플랫폼 config에 커밋 | build-time 외부 주입, 같은 표시 이름 | 사용자가 양 플랫폼 환경별 표시 이름을 승인 | approved |
| Dart application composition | 하나의 entrypoint가 `appFlavor` + build-time define을 typed immutable 환경 구성으로 검증 | 환경별 entrypoint/앱 코드 복제 | 환경별 drift를 막고 공용 코드베이스 유지; 정확한 class/file 이름은 WORK에서 정함 | approved |
| API 구성 | 실제 origin 없음; 후속 Backend 연동 시 환경별 외부 `API_ORIGIN` 필수 주입 | 실제 URL commit, 공용 origin fallback | 미확정 계약을 만들지 않고 환경 오접속을 fail-closed로 차단 | approved |
| production 안전성 | production flavor/ID/config/signing 일치와 환경별 산출물 label을 필수 검증 | development 값 fallback | R-004~R-006의 release·비밀값·실패 진단 충족 | approved |
| release 경계 | AAB와 xcarchive/IPA 생성까지 | store 자동 업로드 | SPEC-001은 실제 배포를 명시적으로 제외 | approved |
| CI | provider/workflow 선택 보류 | 임의 GitHub Actions 등 생성 | 저장소 CI 정책과 secret owner가 미확정 | approved |

ARCH-001의 기술 결정은 2026-08-03 사용자 승인을 받았다. 이 승인은 문서 계약의 승인이고 SDK
설치, `.fvmrc`, scaffold 또는 플랫폼 파일 생성은 후속 WORK 전까지 시작하지 않는다.

## 리스크와 미확정 사항

| 항목 | 영향 | 필요한 결정/조사 | 담당 | 상태 |
|---|---|---|---|---|
| Android signing | production AAB signing 검증 불가 | signing owner와 저장소 밖 injection location/policy 승인 | 사용자 / 릴리스 책임자 | blocked |
| Apple Team/signing | production archive/IPA signing 검증 불가 | Apple Team, automatic/manual signing mode, signing owner와 저장소 밖 injection location/policy 승인 | 사용자 / 릴리스 책임자 | blocked |
| development/production API origin | 현재 scaffold에는 영향 없지만 Backend 연동을 시작할 수 없음 | Backend 계약 후 환경별 origin을 승인하고 외부 주입 위치 결정; 현재 값은 만들거나 문서화하지 않음 | 사용자 / backend 후속 작업 | open |
| Android toolchain | Android 검증 불가 | Flutter 3.44.8과 호환되는 Android SDK/JDK/ADB 설치 및 doctor 확인 | 모바일 빌드 담당자 | blocked |
| Flutter/FVM | scaffold와 모든 Flutter 검증 불가 | FVM과 pinned Flutter 3.44.8 설치 승인·실행 | 모바일 빌드 담당자 | blocked |
| CI | 자동 재현·회귀 검증 없음 | provider, runner OS, CI secret store와 환경별 필수 gate 결정 | 사용자 / 후속 ARCHITECTURE | open |
| supported-platforms 표와 pinned SDK 차이 | 공식 표는 3.44.7 기준이고 pinned SDK는 3.44.8이므로 최소 OS 또는 생성 설정 차이가 있을 수 있음 | scaffold WORK에서 pinned 3.44.8 Gradle/Xcode 생성 설정을 필수 확인하고 불일치 시 아키텍처 재검토; 이후 SDK 업그레이드마다 반복 | 모바일 빌드 담당자 | open |
| 회사 공식 Android/iOS 앱 | 개인 테스트 ID가 조직의 공식 배포 ID나 앱 소유권을 대신할 수 없음 | 회사 배포를 시작하기 전에 플랫폼별 조직 소유 ID와 별도 앱/마이그레이션 정책 승인 | 사용자 / 릴리스 책임자 | open |

정확한 signing secret은 ARCH-001 승인이나 simulator/emulator 및 debug scaffold 검증에 필요하지
않고, 저장소나 문서에 값을 제공해서도 안 된다. Android/iOS 개인 테스트 ID, suffix 규칙과 표시
이름은 확정되었으므로 구현 시 versioned Gradle/Xcode config에 각각 커밋하며 debug scaffold에는
production signing이 필요하지 않다. development/production API origin은 앱이
API를 호출하지 않는 현재 scaffold에는
필요하지 않다. production release artifact 검증은 signing owner·주입 정책 승인과 실제 signing
입력이 준비된 플랫폼에서만 가능하다.

## 검증 계획

| 검증 대상 | 방법 | 통과 기준 |
|---|---|---|
| 고정 toolchain | `fvm flutter --version`, `fvm flutter doctor -v` | Flutter 3.44.8과 Dart 3.12.2가 선택되고 대상 플랫폼 필수 항목이 준비 또는 누락으로 명확히 보고됨 |
| 형식 | `fvm dart format --output=none --set-exit-if-changed .` | 대상 Dart 파일 변경 없음, 종료 코드 0 |
| 정적 분석 | `fvm flutter analyze` | analyzer 오류·경고 없이 종료 코드 0 |
| 단위/widget 테스트 | `fvm flutter test` | 공용 composition과 typed immutable 환경 mapping, unknown/mismatch fail-closed test 전부 통과 |
| Android development build | committed Gradle flavor config로 `fvm flutter build apk --flavor development --debug --dart-define=APP_ENV=development` | manifest application ID가 `com.kknaks.mediness.dev`이고 표시 이름이 `Mediness Dev`인 dev APK 생성; production signing 없이 debug signing 사용 |
| Android development 설치·실행 | ADB 대상에 설치하고 launch 확인 | production 앱과 동시 설치 가능하고 development 환경 label로 최소 launch surface 표시 |
| iOS development build | committed Xcode scheme/config로 `fvm flutter build ios --flavor development --simulator --debug --dart-define=APP_ENV=development` | Bundle ID가 `com.kknaks.mediness.dev`이고 표시 이름이 `Mediness Dev`인 simulator app 생성; production signing 불필요 |
| iOS development 설치·실행 | `simctl` 또는 Flutter tool로 설치·launch | production 앱과 구분되고 iOS 26.2 simulator에서 development 환경으로 실행 |
| Android production release | committed Gradle production ID/name과 외부 signing으로 `fvm flutter build appbundle --flavor production --release --dart-define=APP_ENV=production` | manifest application ID가 `com.kknaks.mediness`이고 표시 이름이 `Mediness`인 signed AAB가 dev 산출물과 분리 생성되며 credential 없음 |
| iOS production release | committed Xcode production ID/name과 외부 signing으로 `fvm flutter build ipa --flavor production --release --dart-define=APP_ENV=production` | Bundle ID가 `com.kknaks.mediness`이고 표시 이름이 `Mediness`인 xcarchive/IPA가 dev 산출물과 분리 생성되고 credential 없음 |
| production fail-closed | committed production config의 flavor/ID를 development 값으로 변조하거나 제거하고, `APP_ENV` 또는 외부 signing config를 각각 누락·불일치시키는 negative validation | 각 경우 build/start가 실패하고 development 값으로 fallback하지 않음 |
| 식별자 versioning | git tracked Gradle/Xcode config와 산출물 manifest/plist 비교 | Android/iOS 각각 `com.kknaks.mediness`와 `com.kknaks.mediness.dev`, `Mediness`와 `Mediness Dev`가 별도 platform config에 추적되고 산출물 값과 일치 |
| 양 플랫폼 필수 검증 | Android와 iOS development build/install/launch 및 production artifact 결과를 플랫폼별 기록 | Android와 iOS가 모두 pass해야 양 플랫폼 기반 검증 완료; 한쪽 성공을 전체 성공으로 처리하지 않음 |
| 환경 구성 단일성 | Dart entrypoint/application bootstrap과 환경별 코드 경로 검사 | development/production이 같은 application composition을 사용하고 환경별 복제 entrypoint가 없음 |
| 향후 API origin | Backend 연동 WORK에서 각 flavor의 missing/mismatched `API_ORIGIN` negative validation | 해당 환경의 외부 origin이 없거나 환경이 다르면 build/start 실패; 현재 foundation에서는 not-applicable |
| 비밀값 정책 | git tracked 파일 대상 secret/credential 패턴과 금지 확장자 검사 | keystore, private key, credential, profile, API key와 실제 URL이 추적되지 않음 |
| 플랫폼 설정 | 생성된 Gradle/Xcode 설정과 Flutter 3.44.7 기준 official support 표 및 pinned 3.44.8 template 비교 | 3.44 계열 baseline인 minSdk 24/iOS 13 적용 가능성이 pinned 3.44.8 생성 설정에서 확인되고, target/compile SDK가 pinned template 생성값과 일치 |

현재 환경에서는 Flutter/FVM 부재로 toolchain·format·analyze·test 및 모든 Flutter build를 실행할
수 없다. Android SDK/JDK/ADB 부재로 Android install/launch도 불가능하다. Xcode, iOS runtime과
CocoaPods는 관찰되었고 iOS 개인 테스트 Bundle ID도 승인되었지만 Flutter가 없어 iOS
build/install/launch를 아직 검증하지 않는다. 외부 signing/account 입력이 없으므로 AAB/IPA
release 검증도 아직 불가능하다.
각 미실행 항목은 후속 WORK에서 `not-run` 사유와 필요한 환경을 기록하며 성공으로 처리하지 않는다.

## 롤백

- scaffold 또는 toolchain 구성 WORK가 실패하면 그 WORK가 생성한 앱 파일과 non-secret 설정만
  검토 가능한 변경 단위로 되돌린다.
- 사용자 기존 파일, `references/mediness-app` submodule 내용·포인터와 저장소 밖 자격 증명은
  건드리지 않는다.
- SDK 선택 변경은 `.fvmrc`와 lockfile 호환성을 함께 검토하고 양 플랫폼 검증 후 적용한다.
- flavor 구성이 실패하면 Android productFlavors와 iOS schemes/configurations, typed environment
  contract를 같은 변경 단위로 되돌린다. 한 플랫폼만 환경 분리된 상태로 남기지 않는다.
- 잘못 생성된 production 산출물은 배포하지 않고 폐기한다. committed 식별자 config 변경은 사용자
  승인과 문서·WORK 검토를 거치고, 외부 signing 입력 변경은 승인된 소유자와 확인한 후 새 산출물로
  다시 검증한다.
- signing 노출이 의심되면 빌드·배포를 즉시 중단하고 조직 소유자에게 자격 증명 폐기·교체를
  요청한다. git history 정리나 credential 회전은 별도 승인 작업으로 수행한다.

## 승인

| 날짜 | 검토자 | 결과 | 비고 |
|---|---|---|---|
| 2026-08-03 | 사용자 | approved | Android와 iOS 양 플랫폼 공용 기반, 개인 테스트 ID·표시 이름과 환경 분리 승인 |

## 변경 기록

| 날짜 | 변경 | 작성자 |
|---|---|---|
| 2026-08-03 | SPEC-001을 만족하는 Android/iOS Flutter 기반 아키텍처 초안 작성 | documenter |
| 2026-08-03 | Android/iOS development·production 환경 분리와 fail-closed release 경계 추가 | documenter |
| 2026-08-03 | 앱 식별자·표시 이름의 versioned non-secret 정책과 외부 signing secret 경계 명확화 | documenter |
| 2026-08-03 | Android 개인 테스트용 `com.kknaks.mediness`와 `com.kknaks.mediness.dev` 사용자 승인 반영 | documenter |
| 2026-08-03 | iOS 개인 테스트 ID·표시 이름과 ARCH-001 전체 사용자 승인 반영 | documenter |
