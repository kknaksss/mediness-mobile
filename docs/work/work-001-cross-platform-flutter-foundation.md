---
id: WORK-001
title: Android/iOS Flutter 공용 기반 구현
status: review
owner: flutter
created: 2026-08-03
updated: 2026-08-03
covers:
  - "[[docs/spec/spec-001-cross-platform-app-foundation|SPEC-001]]"
architecture:
  - "[[docs/architecture/arch-001-cross-platform-app-foundation|ARCH-001]]"
design: []
depends_on: []
code_paths:
  - ".fvmrc"
  - ".metadata"
  - ".gitignore"
  - "pubspec.yaml"
  - "pubspec.lock"
  - "analysis_options.yaml"
  - "lib/**"
  - "android/**"
  - "ios/**"
  - "test/**"
---

# WORK-001 — Android/iOS Flutter 공용 기반 구현

> 승인된 SPEC-001과 ARCH-001을 Android/iOS에서 빌드·설치·실행할 수 있는 재현 가능한 Flutter
> 기반으로 구현한다.

## 완료 결과

Flutter 3.44.8로 고정된 하나의 `mediness_mobile` 앱이 `development`/`production` 환경 구성을
공유하면서 Android emulator와 iOS simulator에서 development 앱으로 빌드·설치·실행되고,
production release signing을 추가할 후속 작업을 위한 fail-closed 플랫폼 구성을 갖는다.

## 연결 문서

| 종류 | ID | 이 WORK에서 다루는 범위 |
|---|---|---|
| SPEC | [[docs/spec/spec-001-cross-platform-app-foundation|SPEC-001]] | R-001~R-007 중 공용 scaffold, Android/iOS development build·install·launch, 환경 오류 진단과 비밀값 비추적을 구현한다. Signed production AAB/IPA 성공은 후속 WORK로 남긴다. |
| ARCHITECTURE | [[docs/architecture/arch-001-cross-platform-app-foundation|ARCH-001]] | Flutter 3.44.8, 양 플랫폼 flavor, 승인 ID/name, 단일 Dart composition, typed immutable 환경 구성과 release 경계를 구현한다. |
| DESIGN | 해당 없음 | 기반의 최소 launch surface는 상세 UI 계약이 필요하지 않으므로 `design: []`이다. [[docs/design/v0.0.1/README|디자인 v0.0.1]]은 후속 기능·디자인 작업의 원본으로 그대로 보존하고 이 WORK에서 구현하거나 수정하지 않는다. |

## 범위

### 포함

- FVM과 Flutter 3.44.8을 로컬에 준비하고 `.fvmrc`, `.metadata`, `pubspec.lock`을 포함한 재현 가능한
  Flutter 앱 기반을 만든다.
- Flutter 3.44.8과 호환되는 Android SDK/JDK/ADB/emulator를 Phase 1에서 설치·진단하고, 기존
  Xcode 26.2, iOS 26.2 Simulator와 CocoaPods 1.16.2를 함께 검증한다.
- Dart package/project name은 `mediness_mobile`로 사용하고 플랫폼 식별자와 분리한다.
- Android와 iOS 각각 production ID `com.kknaks.mediness`, development ID
  `com.kknaks.mediness.dev`를 versioned platform config에 커밋한다.
- 양 플랫폼에서 production 표시 이름 `Mediness`, development 표시 이름 `Mediness Dev`를
  커밋한다.
- Android Kotlin `development`/`production` productFlavors와 iOS Swift matching
  schemes/build configurations를 대칭으로 구성한다.
- 하나의 Dart entrypoint/application composition이 platform `appFlavor`와 build-time `APP_ENV`를
  typed immutable 환경 구성으로 변환한다. unknown, 누락과 mismatch는 fallback 없이 실패한다.
- 현재 environment를 확인할 수 있는 최소 Material 3 launch surface와 환경 mapping/rejection
  unit·widget test를 구현한다.
- Android development APK와 iOS development simulator app을 각각 build·install·launch하고 ID,
  표시 이름과 환경을 확인한다.
- production flavor의 누락·불일치 `APP_ENV`와 누락·환경 불일치 외부 signing config를 성공으로
  오인하지 않는 negative validation, tracked-secret scan과 platform 설정 검증을 수행한다.

### 제외

- signed production Android AAB와 iOS xcarchive/IPA의 성공 생성
- App Store, TestFlight, Google Play 업로드·심사·출시
- signing credential, password, private key, certificate, provisioning profile의 발급·저장·커밋
- 회사 공식 앱 ID와 배포 앱으로의 전환
- API origin, network, auth, Backend endpoint·필드, local DB와 secure storage
- 제품 기능, v0.0.1 상세 디자인 화면, icon/badge와 navigation 구현
- CI provider/workflow 구성과 CI 통과 요구
- `README.md`, `HANDOFF.md`, `references/mediness-app` 또는 관련 없는 기존 파일 변경

## 선행 조건과 의존성

- [x] [[docs/spec/spec-001-cross-platform-app-foundation|SPEC-001]]이 `approved`다.
- [x] [[docs/architecture/arch-001-cross-platform-app-foundation|ARCH-001]]이 `approved`다.
- [x] 상세 DESIGN은 이 foundation/minimal launch surface에 필요하지 않으며 생략 사유가 연결 문서에
  기록되었다. 디자인 v0.0.1은 후속 작업 입력으로만 보존한다.
- [x] Android/iOS 개인 테스트 ID, `.dev` suffix와 `Mediness`/`Mediness Dev` 표시 이름이 승인되었다.
- [x] API와 production signing은 required scope가 아니며 누락 시 fail-closed와 후속 작업 경계가
  정의되었다.
- [x] `depends_on`은 비어 있어 선행 WORK가 없다.
- [x] Flutter/Android 도구 부재는 외부 제품 결정 blocker가 아니라 Phase 1의 설치·검증 작업이다.

WORK-001을 `ready`로 두는 데 production signing credential, API origin 또는 CI 선택은 필요하지
않다. 단, required local validation을 끝내지 못하면 WORK-001을 `done`으로 전환할 수 없다.

## 구현 표면

| 영역/경로 | 변경 목적 | 신규/수정 | 주의사항 |
|---|---|---|---|
| `.fvmrc` | Flutter 3.44.8 정확한 고정 | 신규 | SDK binary나 credential을 추적하지 않음 |
| `.metadata` | Flutter project metadata | 신규 | pinned Flutter가 생성한 Android/iOS project metadata만 반영 |
| `.gitignore` | Flutter generated output와 signing secret 제외 | 기존 파일 merge | 기존 규칙을 보존하고 scaffold 결과로 통째 교체하지 않음 |
| `pubspec.yaml`, `pubspec.lock` | `mediness_mobile` 앱과 application dependency lock | 신규 | package name과 platform ID를 혼동하지 않고 app lockfile 추적 |
| `analysis_options.yaml` | Flutter 정적 분석 기준 | 신규 | generated/approved baseline에서 필요한 최소 변경만 수행 |
| `lib/**` | 단일 composition, 환경 contract와 최소 Material 3 launch surface | 신규 | 제품 UI/API/auth를 추가하지 않음 |
| `android/**` | Kotlin shell, productFlavors, ID/name과 debug/release 경계 | 신규 | production/development ID를 versioned config에 별도 기록; signing secret 금지 |
| `ios/**` | Swift shell, schemes/configurations, ID/name과 simulator/release 경계 | 신규 | Android와 같은 문자열을 iOS Bundle ID로 별도 구성; signing secret 금지 |
| `test/**` | 환경 mapping, unknown/missing/mismatch와 launch widget 검증 | 신규 | production fallback을 허용하지 않음 |

WORK detail, `work_map.md`와 필요 시 `context/current-state.md`의 상태·evidence 갱신은 Admin pipeline이
소유하며 위 `code_paths`의 Flutter Worker 구현 범위와 구분한다.

## 구현 계획

### Phase 1 — 저장소 보호와 toolchain 준비

- [x] `git status --short`, submodule 상태와 기존 `.gitignore`, `README.md`, `HANDOFF.md`를 확인해
  보존 대상을 기록한다.
- [x] FVM을 준비하고 Flutter 3.44.8을 설치·선택한 뒤 version과 `flutter doctor -v` 결과를 기록한다.
- [x] Flutter 3.44.8과 호환되는 Android SDK/JDK/ADB/emulator를 설치·준비한다. Android
  toolchain과 AVD 구성은 준비됐으며 Emulator boot/ADB install/launch 확인만 사용자 요청으로
  연기했다.
- [x] Xcode, iOS 26.2 Simulator와 CocoaPods 상태를 다시 확인한다.

### Phase 2 — 격리된 scaffold 생성과 안전한 merge

- [x] 저장소 밖의 검증된 임시 디렉터리에 Android/iOS only Flutter scaffold를 Dart project name
  `mediness_mobile`, Kotlin/Swift native language로 생성한다.
- [x] 임시 경로가 비어 있고 저장소·home·submodule이 아님을 확인한 뒤 생성하며, 생성 결과의 Flutter
  version, platforms와 파일 목록을 검토한다.
- [x] 허용된 `code_paths`만 저장소로 copy/merge하고 `README.md`, `HANDOFF.md`와 관련 없는 파일은
  덮어쓰지 않는다.
- [x] `.gitignore`는 기존 규칙과 generated Flutter 규칙을 병합하고 기존 내용을 통째로 교체하지
  않는다.
- [x] `.fvmrc`가 3.44.8을 선택하고 application `pubspec.lock`이 추적 대상인지 확인한다.

### Phase 3 — 공용 Dart 환경과 최소 launch surface

- [x] 하나의 Dart entrypoint/application composition을 유지한다.
- [x] `development`/`production`만 허용하는 typed immutable environment contract를 구현하고
  `appFlavor`와 `APP_ENV`가 같을 때만 bootstrap을 진행한다.
- [x] unknown, null, 누락과 mismatch가 명확한 오류로 fail-closed하는 test를 작성한다.
- [x] API/network/auth 없이 현재 environment를 표시하는 최소 Material 3 launch surface와 widget
  test를 작성한다.

### Phase 4 — Android와 iOS flavor 구성

- [x] Android에 Kotlin shell과 `development`/`production` productFlavors를 구성하고 승인 ID/name을
  versioned Gradle/manifest config에 반영한다.
- [x] iOS에 Swift shell과 matching schemes/build configurations를 구성하고 같은 승인 ID/name을
  별도 Xcode config에 반영한다.
- [x] development와 production 산출물 경로·label을 분리하고 production이 development ID/config/
  signing으로 fallback하지 않게 한다.

### Phase 5 — required local validation과 evidence

- [x] format, analyze, unit/widget test를 실행한다.
- [ ] Android development APK를 build하고 emulator에 install/launch한다.
- [x] iOS development simulator app을 build하고 install/launch한다.
- [x] 두 platform config와 산출물의 ID, 표시 이름, min OS/SDK와 environment를 검사한다.
- [x] production `APP_ENV` missing/mismatch 및 외부 signing config missing/environment-mismatch
  negative validation을 실행한다.
- [x] tracked-secret scan을 실행하고 결과를 WORK evidence에 기록한다.
- [x] CI는 미구성·비필수이므로 `not-run`으로 기록한다.

## 인수 및 검증 매트릭스

| SPEC/Case | 검증 대상 | 검증 방법 | 기대 결과 | 상태 |
|---|---|---|---|---|
| SPEC-001 / AC-001 | Android development build·install·launch | FVM build + ADB emulator manual verification | `com.kknaks.mediness.dev`/`Mediness Dev` 앱이 development 환경으로 시작 | partial — build pass, install/launch deferred by user |
| SPEC-001 / AC-002 | iOS development build·install·launch | FVM simulator build + `simctl` manual verification | `com.kknaks.mediness.dev`/`Mediness Dev` 앱이 development 환경으로 시작 | pass |
| SPEC-001 / AC-003 | production flavor와 비밀값 경계 | platform config inspection, negative signing validation, tracked-secret scan | ID/name과 release 경계가 준비되고 signing secret이 추적되지 않음. Signed AAB/IPA 성공은 후속 WORK | partial / pending |
| SPEC-001 / AC-004 | Android 도구·환경 오류 | doctor 결과와 missing/mismatched `APP_ENV` negative test | 누락·불일치 단계가 식별되고 성공으로 기록되지 않음 | pass |
| SPEC-001 / AC-005 | iOS 도구·환경 오류 | Xcode/Pod/runtime 확인과 missing/mismatched `APP_ENV` negative test | 누락·불일치 단계가 식별되고 성공으로 기록되지 않음 | pass |
| SPEC-001 / AC-006 | 플랫폼 부분 성공과 signing 누락 | 플랫폼별 evidence와 production signing-missing test | 플랫폼 결과가 분리되고 signing 부재가 release 성공으로 fallback하지 않음 | pending |
| SPEC-001 / R-007 | Backend 비의존 | dependency/source/config inspection | API origin, endpoint, network/auth dependency가 없음 | pass |

### Required local validation

| 검증 | 명령 또는 절차 | 통과 기준 |
|---|---|---|
| FVM/Flutter | `fvm flutter --version` | Flutter 3.44.8, Dart 3.12.2 |
| 환경 진단 | `fvm flutter doctor -v` | Android/iOS required toolchain이 동작하거나 실패 항목이 Phase 1에서 해소됨 |
| format | `fvm dart format --output=none --set-exit-if-changed .` | exit 0 |
| analyze | `fvm flutter analyze` | exit 0, analyzer issue 없음 |
| test | `fvm flutter test` | environment와 widget test 전부 pass |
| Android build | `fvm flutter build apk --flavor development --debug --dart-define=APP_ENV=development` | development APK 생성 |
| Android install/launch | ADB emulator install + launch + manifest inspection | ID `com.kknaks.mediness.dev`, name `Mediness Dev`, environment development |
| iOS build | `fvm flutter build ios --flavor development --simulator --debug --dart-define=APP_ENV=development` | simulator app 생성 |
| iOS install/launch | `simctl` install + launch + built plist inspection | Bundle ID `com.kknaks.mediness.dev`, name `Mediness Dev`, environment development |
| production environment negative | production flavor를 missing/mismatched `APP_ENV`로 test/build | build/start validation fail, development fallback 없음 |
| production signing negative | production config에서 외부 signing config를 누락하거나 development/다른 환경 참조로 불일치시켜 사전 검증/build 경계를 확인 | AAB/IPA 성공으로 기록하지 않고 누락·불일치 signing owner/config를 식별; 실제 secret 값은 만들거나 기록하지 않음 |
| ID/name versioning | tracked Gradle/Xcode config와 generated manifest/plist 비교 | platform별 production/development ID와 name이 승인값과 일치 |
| secret scan | `git ls-files`의 금지 signing 확장자·credential 파일 검사와 tracked text secret-pattern scan | keystore, password, private key, certificate, profile, API key/실제 URL 없음 |
| platform baseline | pinned 3.44.8의 generated Gradle/Xcode config를 ARCH-001 기준과 비교 | Android min 24/iOS 13 적용 가능성과 generated target/compile 설정 확인; 불일치 시 중단·ARCH 재검토 |

Android와 iOS required build·install·launch가 모두 pass해야 WORK-001을 완료할 수 있다. 한 플랫폼의
성공을 전체 성공으로 처리하지 않는다.

## 검증 기록

실제로 실행한 결과만 기록한다. Android Emulator install/launch는 사용자 요청에 따라 미실행이며,
나머지 아래 항목은 기록된 결과대로 수행했다.

| 날짜 | 명령 또는 절차 | 결과 | 증거/비고 |
|---|---|---|---|
| 2026-08-03 | Required local validation 전체 | not-run | WORK-001 `ready`; code/tool 설치와 구현 시작 전 |
| 2026-08-03 | CI | not-run | CI provider/workflow 미구성, WORK-001 completion에 required가 아님 |
| 2026-08-03 | `fvm flutter --version`, `fvm flutter doctor -v` | pass | Flutter 3.44.8/Dart 3.12.2; Android API 36/JDK 17, Xcode 26.2/CocoaPods 정상. 비범위 Chrome만 미설치 |
| 2026-08-03 | format, `fvm flutter analyze`, `fvm flutter test` | pass | format 0 changes, analyzer 0 issues, test 8/8 pass |
| 2026-08-03 | Android development APK build + `aapt2` inspection | pass | `com.kknaks.mediness.dev`, `Mediness Dev`, minSdk 24, target/compile 36 |
| 2026-08-03 | Android emulator install/launch | not-run | 사용자가 런타임 검증을 후속으로 연기. AVD boot/install 성공으로 기록하지 않음 |
| 2026-08-03 | iOS development build + Simulator install/launch | pass | iOS 26.2 iPhone 17 Pro에서 launch; 사용자 화면 확인. Bundle ID/name `com.kknaks.mediness.dev`/`Mediness Dev`, min iOS 13 |
| 2026-08-03 | production signing/environment negative validation | pass | Android signing 누락 exit 1 fail-closed; dummy 외부 key signingReport에서 developmentRelease `Config: null`, productionRelease `Config: production`; APP_ENV 누락·불일치 test pass |
| 2026-08-03 | tracked-secret/scope/submodule/diff check | pass | 금지 signing 파일·패턴 없음, `.p8`/`.provisionprofile` ignore, submodule pointer 불변, `git diff --check` pass |
| 2026-08-03 | Admin validation + Reviewer content review | pass | Admin 양 플랫폼 build·test 재검증; Reviewer `approved`. Android runtime deferred로 WORK `done`은 불가 |

## 안전성 점검

- [x] 인증·인가·Backend 요청을 구현하지 않아 권한 판정을 우회하지 않는다.
- [x] 결재·반려 같은 쓰기 요청과 지속 데이터는 이 WORK 범위가 아니다.
- [x] 비밀값, 실제 운영/API URL과 signing 자료가 저장소에 추가되지 않았음을 구현 후 scan한다.
- [x] `references/mediness-app` 내용과 submodule pointer가 변경되지 않았음을 구현 후 확인한다.
- [x] 기존 `README.md`, `HANDOFF.md`, `.gitignore` 규칙과 관련 없는 사용자 변경을 보존했음을
  구현 후 확인한다.

## 리스크와 대응

| 리스크 | 영향 | 완화 방법 | 상태 |
|---|---|---|---|
| scaffold가 기존 root 파일을 덮어씀 | 사용자 변경 유실 | 검증된 임시 디렉터리에서 생성 후 allowlist copy; `.gitignore` merge; README/HANDOFF 제외 | open |
| Flutter/Android tool 설치 실패·비호환 | required Android/iOS validation 지연 | Phase 1에서 pinned 3.44.8 기준으로 설치·doctor 확인하고 해소 전 구현 완료 처리 금지 | open |
| 양 플랫폼 flavor 비대칭 | 한쪽 환경만 동작하거나 잘못된 앱 설치 | Android/iOS 동일 환경 이름, ID/name matrix와 플랫폼별 test/evidence | open |
| environment fallback | production이 development 설정으로 실행 | `appFlavor`/`APP_ENV` strict match와 negative test | open |
| signing secret 추적 | 자격 증명 노출 | 외부 주입 경계, ignore/scan, 탐지 시 중단·credential owner 통보 | open |
| Flutter 3.44.8 생성 설정과 ARCH baseline 불일치 | 지원 OS 또는 build 설정 계약 위반 | generated config 검증 후 불일치 시 코드 진행 중단·ARCH 재검토 | open |

## 배포와 롤백

- 배포 전 확인: WORK-001은 운영 배포를 하지 않는다. development 앱의 플랫폼별 ID/name과 로컬
  실행 결과만 확인한다.
- 점진 적용 또는 feature flag: 해당 없음. 제품 기능과 Backend 연동이 없다.
- 롤백 절차: WORK-001이 생성한 allowlist Flutter artifact와 환경 config만 변경 단위별로 되돌린다.
  기존 `.gitignore` 규칙은 보존하고 사용자 `README.md`, `HANDOFF.md`와 관련 없는 변경은 되돌리지
  않는다.
- 데이터 복구 고려사항: 지속 데이터와 DB가 없어 해당 없음. signing 노출 시 build를 중단하고
  credential owner에게 폐기·교체를 요청하며 history 정리는 별도 승인 작업으로 수행한다.
- 저장소 경계: `references/mediness-app` 내용과 submodule pointer는 항상 읽기 전용으로 보존한다.

## Blocker와 후속 작업

| 항목 | 유형 | 해소 조건 | 후속 WORK |
|---|---|---|---|
| Flutter/FVM, Android SDK/JDK/ADB/emulator 부재 | Phase 1 작업 | pinned 3.44.8과 호환 toolchain 설치·doctor/device 확인 | WORK-001 내부에서 해소; 외부 제품 결정 blocker 아님 |
| Android emulator install/launch | blocker | 사용자가 후속 런타임 검증을 허용하고 ADB install/launch를 pass | WORK-001 후속 검증 |
| signed Android AAB | follow-up | Android signing owner, 외부 secret 저장·주입 위치와 credential 준비 | signed release artifact WORK 후보(미생성) |
| signed iOS xcarchive/IPA | follow-up | Apple Team, signing mode/owner와 외부 certificate/profile 준비 | signed release artifact WORK 후보(미생성) |
| API origin과 Backend 연동 | out-of-scope | 후속 SPEC/ARCHITECTURE에서 환경별 계약 승인 | 별도 feature WORK 후보(미생성) |
| CI | out-of-scope | provider, runner, secret store와 required gate 승인 | 별도 CI WORK 후보(미생성) |
| 회사 공식 앱 전환 | out-of-scope | 플랫폼별 조직 소유 ID와 앱/마이그레이션 정책 승인 | 별도 migration/release WORK 후보(미생성) |

## 핸드오프

- 현재 상태: `review`
- 완료한 내용: Android/iOS 공용 scaffold, development/production 환경, fail-closed 구성,
  테스트와 양 플랫폼 build, iOS Simulator 실행, Reviewer 코드 승인
- 남은 작업: 사용자가 연기한 Android Emulator install/launch 필수 검증
- 다음 시작점: Android Emulator를 boot하고 development APK를 ADB로 install/launch해
  ID/name/environment를 확인
- 주의사항: signed release 성공은 WORK-001 완료 조건이 아니며 별도 후속 WORK다. 코드 생성은 임시
  디렉터리에서 수행하고 허용 경로만 merge한다.

## 변경 기록

| 날짜 | 변경 | 작성자 |
|---|---|---|
| 2026-08-03 | Android/iOS Flutter 공용 기반 WORK를 `ready`로 작성 | documenter |
| 2026-08-03 | Admin이 readiness를 확인하고 구현 시작을 위해 `in_progress`로 전환 | Admin |
| 2026-08-03 | 구현·Admin 검증·Reviewer 승인 증거를 기록하고 Android runtime 연기 상태로 `review` 전환 | Admin |
