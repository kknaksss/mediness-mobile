---
id: ARCH-002
title: 앱 셸과 디자인 시스템 구조
status: draft
owner: documenter
created: 2026-08-03
updated: 2026-08-03
covers:
  - "[[docs/spec/spec-002-app-shell-navigation|SPEC-002]]"
supersedes: []
tags:
  - mediness-mobile
  - flutter
  - shell
  - navigation
  - design-system
  - theme
---

# ARCH-002 — 앱 셸과 디자인 시스템 구조

> SPEC-002의 5탭 셸, 드로어, 배지 규칙과 내비게이션 계층 계약을 만족시키는 모듈 경계, 테마·토큰
> 구조, 라우팅 방식과 상태 소유권을 정의한다.

## 요약

[[docs/architecture/arch-001-cross-platform-app-foundation|ARCH-001]]이 선언만 하고 비워 둔
`lib/app`, `lib/core`, `lib/theme`, `lib/widgets`, `lib/features` 안을 채운다.
[[docs/design/v0.0.1/README|디자인 v0.0.1]]이
제공한 `docs/design/v0.0.1/starter/tokens.dart`를 `lib/theme/tokens.dart`의 기준 원본으로
이식하고, Material 위젯이 읽는 값만 `ThemeData`에, Material에 대응이 없는 Medi 고유 값만
`ThemeExtension<MediTokens>`에 둔다. 상태를 말하는 색은 `MediStatusTone` enum을 유일한 공개
경로로 만들어 임의의 색으로 상태를 표현할 수 없게 한다. 내비게이션은 `go_router`
`StatefulShellRoute.indexedStack`으로 4개 탭 branch를 각자의 Navigator와 함께 유지해 R-003의
탭 상태 보존과 R-013의 스택 없는 탭 전환을 구조로 보장하고, 5번째 `전체` 탭은 branch를 갖지
않는 드로어 opener로 두어 `전체`가 활성 탭으로 남을 수 없게 한다. 모든 이동은 sealed
`AppDestination`을 받는 단일 `AppNavigator` 경계를 통과하며, 목적지가 없는 항목은 exhaustive
switch에서 `unavailable`로 처리되어 어떤 화면으로도 이동하지 않는다(R-012, R-014). 배지 건수는
sealed `PendingApprovalCount`를 `ValueListenable`로 주입받아 관찰만 하며 `unknown`과 `0`이 같은
"미표시"로 한 곳에서 매핑되어 R-004의 fail-closed를 타입 수준에서 표현한다. 셸은 Backend를
호출하지 않고 상태 관리 패키지도 도입하지 않는다. Pretendard·JetBrains Mono 폰트 파일과 lucide
계열 아이콘 자산은 저장소에 존재하지 않으며, 자산 미확보 상태에서 폰트 family만 선언해 조용히
시스템 폰트로 fallback하는 것을 막기 위해 자산이 들어올 때까지 family를 `null`로 두는 단일
전환 지점을 둔다. 자산 부재는 SPEC-002 구현의 blocker가 아니고 타이포 계약 검증만 후속 WORK로
미룬다.

## 연결 SPEC

| SPEC | 반영 요구사항 | 제외 또는 후속 범위 |
|---|---|---|
| [[docs/spec/spec-002-app-shell-navigation|SPEC-002]] | R-001~R-014 전부. 5탭 구성과 홈 기본 활성(R-001), 전체 탭의 드로어 전환(R-002), 탭 상태 보존(R-003), 배지 fail-closed(R-004), 드로어 스크롤·고정 푸터 구조(R-005), 계층 계약(R-006), 닫기 복귀(R-007), 플랫폼 동일 구조(R-008), placeholder 구조(R-009), 5탭 상한(R-010), Backend 비의존과 주입 경계(R-011), 목적지 미제공 처리(R-012), 드로어 항목→탭 전환(R-013), 설정·로그아웃 no-op(R-014) | 각 탭의 실제 기능·데이터, Backend 연동, 인증·세션, 딥링크·푸시 동작, 화면별 픽셀 배치와 접근성 세부 기준, `Medi*` 위젯 8종의 내부 구성 |
| [[docs/spec/spec-001-cross-platform-app-foundation|SPEC-001]] | 기반 전제만 사용. SDK 고정, flavor, 식별자, `AppEnvironment`는 ARCH-001이 소유하며 이 문서는 참조만 한다 | 기반 계약의 변경 일체 |

## 범위

### 포함

- `lib/theme`의 토큰·테마 구조와 `ThemeData` / `ThemeExtension` 역할 분담
- 디자인 v0.0.1 `starter/tokens.dart`의 재사용 판정과 이식 시 보완 항목
- "새 색을 만들지 않는다"와 "상태 색은 4개뿐"을 구조로 강제하는 방법
- `lib/widgets`의 `Medi*` 레이어 경계와 SPEC-002 범위에서 필요한 컴포넌트의 구분
- 라우팅 방식 선택과 탭 branch·상세 스택·시트·전체화면 모달의 참여 Navigator 결정
- 드로어 항목 목적지의 타입 표현과 목적지 미제공 fail-closed 경계
- 배지 건수 주입 경계와 후속 Backend 교체 지점
- 탭별 placeholder 콘텐츠의 feature 경계
- 폰트·아이콘 자산의 현재 상태 확인과 미확보 시 처리 구조
- Android/iOS 차이를 격리하는 지점
- AC-001~AC-019에 대한 구조적 검증 계획

### 제외

- ARCH-001이 소유하는 Flutter 3.44.8 고정, FVM, flavor, 앱 식별자, 표시 이름, signing, 최소 OS,
  `AppEnvironment` 계약
- 각 화면의 픽셀 배치, 어느 화면에 어느 토큰을 적용할지의 화면 계약 (DESIGN 소유)
- 결재 인박스, 태스크, 문서함, 알림의 기능 동작과 데이터
- Backend endpoint, 필드, 인증, secure storage, push·딥링크 계약
- md 렌더링, mermaid 렌더링, 표·코드블록 처리 구조
- 오프라인 캐시, WebSocket 실시간 갱신, pull-to-refresh
- 상태 관리 패키지의 최종 선택

## 현재 상태와 근거

| 관찰 내용 | 근거 파일/문서 | 확실성 | 영향 |
|---|---|---|---|
| `lib/`에는 `main.dart`, `app/mediness_app.dart`, `core/app_environment.dart` 세 파일만 있고 `theme`, `widgets`, `features` 디렉터리는 아직 존재하지 않는다. | 2026-08-03 저장소 파일 목록 | confirmed | ARCH-001이 선언한 경계를 이 문서가 처음으로 채운다. |
| `lib/app/mediness_app.dart`가 `ColorScheme.fromSeed(seedColor: Color(0xFF1967D2))`와 `home:` 단일 위젯을 쓰고 있다. | `lib/app/mediness_app.dart` | confirmed | seed 색은 디자인 토큰이 아니고 라우팅도 없다. 셸 구현 WORK가 두 지점을 모두 교체한다. |
| `pubspec.yaml`의 런타임 의존성은 `flutter`와 `cupertino_icons`뿐이고 `fonts:`·`assets:` 선언이 없다. | `pubspec.yaml` | confirmed | 라우팅·아이콘·폰트 관련 결정이 모두 신규 추가다. |
| 저장소 전체에 `.ttf`, `.otf`, `.woff*` 파일이 하나도 없고 `assets/` 디렉터리도 없다. | 2026-08-03 로컬 `find` 결과 | confirmed | Pretendard Variable과 JetBrains Mono 번들은 자산 확보 전까지 불가능하다. |
| `docs/design/v0.0.1/starter/tokens.dart`가 `MediColors`, `MediStatusTone`, `MediFonts`, `MediType`, `MediSpace`, `MediRadius`, `MediSize`, `MediShadow`, `mediCardBorder`를 이미 정의한다. | `docs/design/v0.0.1/starter/tokens.dart` | confirmed | 토큰 레이어를 새로 설계하지 않고 이식·보완만 한다. |
| starter의 letter-spacing과 그림자 alpha가 디자인 README의 em·rgba 값과 일치한다(`20 × -0.02 = -0.4`, `10.5 × 0.06 = 0.63`, `.42 → 0x6B`, `.07 → 0x12`, `.16 → 0x29`). | `docs/design/v0.0.1/starter/tokens.dart`, 디자인 v0.0.1 `Typography`·`Elevation` | observed | starter가 README의 충실한 변환이므로 값 재계산 없이 그대로 이식할 수 있다. |
| starter에 없는 디자인 값이 있다: 카드 좌측 바 `완료 #C4D4FF`, radius `5`·`9`·`14`, spacing 원시 스케일(`2~22`). | 디자인 v0.0.1 `카드 좌측 컬러 바`·`Radius`·`Spacing` 대 starter | observed | 이식 시 보완이 필요하며 보완 항목은 아래 토큰 절에 목록으로 둔다. |
| starter의 색 이름은 `gray*`이고 디자인 README의 토큰 이름은 `mgray-*`다. | 두 문서 비교 | observed | 이름 규칙을 starter 쪽(`gray*`)으로 고정하고 README 대응표를 주석으로 남긴다. |
| starter의 모든 `TextStyle`이 `fontFamily: MediFonts.sans` 또는 `mono`를 지정하는데 해당 family의 자산이 없다. | `docs/design/v0.0.1/starter/tokens.dart`, 저장소 폰트 부재 | observed | 선언만 하면 Flutter가 오류 없이 기본 폰트로 렌더해 타이포 계약 위반이 검증을 통과한다. 구조적 처리가 필요하다. |
| 디자인은 `shadcn_ui`/`forui` 같은 UI 패키지를 쓰지 않고 Material 3 + 직접 `Medi*` 레이어로 간다고 명시하며, 이유로 화면 대부분이 메디니스 고유 컴포넌트라는 점과 패키지 테마·자체 토큰의 이중 관리를 든다. | 디자인 v0.0.1 `라이브러리 방향` | confirmed | ARCH-001의 `UI 기반` 결정과 같으며 이 문서에서 뒤집지 않는다. |
| 디자인이 제안한 위젯 파일은 `medi_card`, `medi_badge`, `medi_segmented`, `medi_filter_chip`, `medi_action_bar`, `medi_timeline`, `medi_sheet`, `medi_empty`, `medi_skeleton` 9개다. | 디자인 v0.0.1 `라이브러리 방향` 구조 블록 | confirmed | 이 중 SPEC-002 범위에 필요한 것만 골라야 한다. |
| 디자인의 빈 상태(8a)는 "비어 있음"이 아니라 "다 처리했음"이라는 완료 의미를 갖는다. | 디자인 v0.0.1 `13a. 빈 인박스` | confirmed | R-009의 placeholder를 `MediEmpty`로 표현하면 의미가 충돌한다. 별도 표현이 필요하다. |
| `go_router` 최신 버전은 17.3.0이며 publisher는 `flutter.dev`, pubspec 제약은 `sdk: ^3.10.0`, `flutter: >=3.38.0`이다. | [pub.dev API `/api/packages/go_router`](https://pub.dev/api/packages/go_router) 2026-08-03 조회 | confirmed | 고정된 Flutter 3.44.8 / Dart 3.12.2와 제약이 겹치므로 후보로 사용할 수 있다. 실제 해석은 `pub get`으로 확인해야 한다. |
| 디자인이 지목한 `lucide_icons`의 최신 버전은 0.257.0(2023-06-29 발행)이고 SDK 제약이 `>=2.12.0 <3.0.0`이다. | [pub.dev API `/api/packages/lucide_icons`](https://pub.dev/api/packages/lucide_icons) 2026-08-03 조회 | confirmed | Dart 3.12.2에서 해석되지 않으므로 디자인이 적은 그대로는 사용할 수 없다. |
| `lucide_icons_flutter` 3.1.15(2026-07-10 발행, `sdk: ^3.0.0`)가 존재하지만 publisher가 `vqhapp.name.vn`으로 lucide 공식(`lucide.dev`)이 아니다. | [pub.dev API `/api/packages/lucide_icons_flutter`](https://pub.dev/api/packages/lucide_icons_flutter) 2026-08-03 조회 | confirmed | 대안은 있으나 공급자 신뢰성 판단이 필요해 이 문서에서 선택하지 않는다. |
| iOS `Info.plist`의 `UISupportedInterfaceOrientations`가 Portrait과 Landscape Left/Right를 모두 포함하고, Android `AndroidManifest.xml`에 `screenOrientation` 고정이 없으며 `orientation` configChanges를 처리한다. | `ios/Runner/Info.plist`, `android/app/src/main/AndroidManifest.xml` | confirmed | mermaid 전체화면 모달의 가로 방향은 플랫폼 설정 변경 없이 가능하다. 다만 다른 화면도 회전 가능한 상태다. |
| 기존 테스트는 `test/app_environment_test.dart`와 `test/mediness_app_test.dart` 두 개이며 후자는 현재 launch surface를 검증한다. | `test/` 목록 | confirmed | 셸 구현 시 `mediness_app_test.dart`가 영향을 받으며 셸 widget test가 새로 필요하다. |
| 이 shell에서 `fvm`, `flutter`, `dart` 실행 파일을 찾을 수 없다. | 2026-08-03 로컬 `command -v` 확인 | observed | 이 문서 작성 단계에서는 `pub get`, `analyze`, `test`를 실행할 수 없어 패키지 해석 검증을 WORK로 넘긴다. |
| 셸은 Backend를 호출하지 않고 배지 건수도 주입값으로 관찰한다. | [[docs/spec/spec-002-app-shell-navigation|SPEC-002]] R-011, AC-017 | confirmed | 네트워크 계층·DTO·저장소를 이 단계에서 만들지 않는다. |
| push·딥링크 백엔드 계약, 인증·secure storage 정책, 결재 대기 건수의 실제 출처가 blocker로 남아 있다. | [[context/current-state|Current State]], SPEC-002 미확정 사항 | confirmed | 주입 경계와 no-op 처리를 구조로 준비하되 실제 계약을 만들지 않는다. |

## 제약사항

- 기존 백엔드 계약: SPEC-002 범위의 셸은 Backend 요청을 보내지 않는다. endpoint, 필드, origin,
  DTO를 만들지 않으며 디자인 v0.0.1의 API 경로 예시를 계약으로 옮기지 않는다.
- 모바일 플랫폼: Android/iOS 공용 위젯 트리를 우선하고 플랫폼 분기는 테마의 전환 빌더와 방향
  제어 adapter 두 지점에만 둔다. 셸 위젯 코드에 `Platform`/`defaultTargetPlatform` 분기를
  넣지 않는다.
- 기반 계약: ARCH-001의 SDK 고정, flavor, 식별자, 표시 이름, `AppEnvironment` fail-closed 계약을
  변경하지 않는다. `MedinessApp`은 계속 `AppEnvironment`를 주입받는 하나의 composition이다.
- 디자인 계약: 색·타이포·간격 값은 [[docs/design/v0.0.1/README|디자인 v0.0.1]]이 정본이다.
  새 색을 만들지 않고, 상태를 말하는
  색은 amber(사람 대기) / brand(진행) / red(실패·중단) / green(완료) 4쌍만 사용한다.
- 화면 계약 경계: 어느 화면에 어떤 토큰을 적용할지는 DESIGN이 소유한다. 이 문서는 토큰을 담는
  구조와 접근 경로만 정한다.
- 인증: 설정과 로그아웃은 세션 종료, 자격 증명 삭제, 로그인 화면 이동을 포함한 어떤 인증 동작도
  시도하지 않는다(R-014). 셸은 인증 관련 타입·저장소·API에 의존하지 않는다.
- 의존성: 요구사항으로 정당화되지 않는 외부 패키지를 도입하지 않는다. 도입하는 패키지는 pub.dev
  존재와 SDK 제약을 확인한 것만 기록하고 실제 해석은 WORK에서 검증한다.
- 자산: 폰트·아이콘 자산 파일을 이 문서 작업으로 저장소에 추가하지 않는다. 라이선스와 배포
  가능성이 확인되지 않은 자산을 커밋하지 않는다.
- 성능: 5개 탭 중 4개 branch를 동시에 살려 두는 구조이므로 탭 콘텐츠가 실제 화면으로 교체될 때
  메모리 상한을 다시 평가해야 한다.

## 시스템 컨텍스트

```text
앱 사용자
  └─ 탭 선택 / 드로어 / 상세·시트·모달 열기와 닫기
        │
        ▼
Flutter Mobile App (하나의 Dart composition)
  ├─ lib/app
  │   ├─ MedinessApp (ARCH-001의 AppEnvironment 주입 유지)
  │   ├─ routing/app_router.dart      라우트 트리 = R-006 계층 계약의 단일 소유자
  │   ├─ routing/app_destination.dart sealed AppDestination (탭 / 라우트 / 미제공)
  │   └─ routing/app_navigator.dart   모든 이동의 단일 통로, R-012 fail-closed
  ├─ lib/core
  │   ├─ app_environment.dart         (ARCH-001 소유, 변경 없음)
  │   └─ pending_approval_count.dart  sealed 배지 건수 + 주입 contract
  ├─ lib/theme
  │   ├─ tokens.dart                  디자인 starter 이식 (원시 상수)
  │   ├─ medi_tokens.dart             ThemeExtension<MediTokens>
  │   ├─ app_theme.dart               ThemeData 조립 + 플랫폼 전환 adapter
  │   └─ medi_icons.dart              아이콘 심볼 단일 매핑
  ├─ lib/widgets                      Medi* 표현 레이어 + 셸 전용 표현 위젯
  └─ lib/features
      ├─ shell/                       MedinessShell, 하단 탭, 드로어
      ├─ home/  work/  documents/  notifications/
      └─ (각 탭은 placeholder 루트 위젯 하나만 노출)

Backend / API / local DB / secure storage: SPEC-002 범위에서 연결하지 않음
결재 대기 건수: 후속 SPEC이 소유하는 외부 값. 현재는 composition root에서 주입
```

## 컴포넌트 구조

| 컴포넌트 | 책임 | 입력/출력 | 의존성 |
|---|---|---|---|
| `lib/app/mediness_app.dart` | composition root. `AppEnvironment`, 테마, 라우터, 배지 건수 source를 조립한다. `MaterialApp.router`로 전환한다. | `AppEnvironment` + 주입된 배지 source → 앱 위젯 트리 | `core`, `theme`, `app/routing`, `features/shell` |
| `lib/app/routing/app_router.dart` | R-006 계층 계약의 단일 소유자. 탭 branch, 상세 push 라우트, 시트·전체화면 모달 진입점을 한 파일에서 선언한다. | 라우트 선언 → `GoRouter` | `go_router`, `features/*` 화면 위젯 |
| `lib/app/routing/app_destination.dart` | sealed `AppDestination`. 목적지를 `tab`, `route`, `unavailable` 세 종류로만 표현한다(SPEC-002 `내비게이션 계층 계약`의 3종과 1:1). | 드로어 항목·목록 항목의 목적지 선언 | 없음 (순수 Dart) |
| `lib/app/routing/app_navigator.dart` | 모든 화면 이동의 단일 통로. `AppDestination`을 exhaustive switch로 처리하고 `unavailable`이면 이동하지 않고 안내만 한다. 시트·전체화면 모달 진입점과 방향 제어 adapter를 소유한다. | `AppDestination` + `BuildContext` → 이동 또는 안내 | `go_router`, `widgets` |
| `lib/core/pending_approval_count.dart` | sealed `PendingApprovalCount { unknown, known(int) }`와 주입 contract `typedef PendingApprovalCountSource = ValueListenable<PendingApprovalCount>`. 0·음수·unknown을 하나의 "미표시"로 매핑한다. | 외부 주입 값 → 배지에 쓸 `int?` | Flutter foundation만 |
| `lib/theme/tokens.dart` | 디자인 v0.0.1 토큰의 원시 상수. 색, 타이포, spacing, radius, size, shadow. 값의 정본은 디자인이고 이 파일은 이식본이다. | 없음 (상수) | Flutter material |
| `lib/theme/medi_tokens.dart` | `ThemeExtension<MediTokens>`. Material에 대응 필드가 없고 여러 `Medi*` 위젯이 공유하는 값만 담는다. | `BuildContext` → Medi 토큰 | `tokens.dart` |
| `lib/theme/app_theme.dart` | `ThemeData` 조립. Flutter 자체 위젯이 읽는 값(`colorScheme`, `scaffoldBackgroundColor`, `navigationBarTheme`, `drawerTheme`, `bottomSheetTheme`, `pageTransitionsTheme`)만 채운다. | `tokens.dart` → `ThemeData` | `tokens.dart`, `medi_tokens.dart` |
| `lib/theme/medi_icons.dart` | 아이콘 심볼의 단일 매핑. 셸·드로어가 쓰는 심볼 이름을 실제 `IconData`로 연결한다. lucide 전환 시 이 파일만 바꾼다. | 심볼 이름 → `IconData` | Flutter material icons |
| `lib/widgets` | `Medi*` 표현 컴포넌트와 셸 전용 표현 위젯. 상태·라우팅·제품 규칙을 소유하지 않고 값과 callback만 받는다(ARCH-001 `lib/widgets` 책임과 동일). | 모델·callback → UI | `theme` |
| `lib/features/shell` | `MedinessShell`. `NavigationBar` 5칸과 드로어를 그리고, 탭 선택·드로어 열기·항목 선택을 `AppNavigator`에 위임한다. 배지 source를 관찰한다. | branch 위젯 + 배지 값 → 셸 UI | `theme`, `widgets`, `app/routing`, `core` |
| `lib/features/{home,work,documents,notifications}` | 각 탭의 소유 경계. SPEC-002 범위에서는 placeholder 루트 위젯 하나만 노출한다. | 없음 → 탭 화면 | `theme`, `widgets` |

의존 방향은 `features → widgets → theme`와 `features/shell → app/routing`, `app → 전부`로 단방향을
유지한다. `widgets`는 `features`를 참조하지 않고 `theme`는 어느 쪽도 참조하지 않는다.

## 모듈 경계와 파일 구조

```text
lib/
  main.dart                          (ARCH-001 소유, 배지 source 주입만 추가)
  app/
    mediness_app.dart
    routing/
      app_router.dart
      app_destination.dart
      app_navigator.dart
  core/
    app_environment.dart             (ARCH-001 소유, 변경 없음)
    pending_approval_count.dart
  theme/
    tokens.dart
    medi_tokens.dart
    app_theme.dart
    medi_icons.dart
  widgets/
    medi_sheet.dart                  바텀시트 셸 (기하만)
    tab_placeholder.dart             셸 전용 표현 위젯 (Medi* 아님)
  features/
    shell/
      mediness_shell.dart
      shell_bottom_navigation.dart
      shell_drawer.dart
      drawer_items.dart              드로어 섹션·항목과 각 항목의 AppDestination 선언
    home/home_page.dart
    work/work_page.dart
    documents/documents_page.dart
    notifications/notifications_page.dart
```

디자인 v0.0.1의 구조 스케치는 `features/{shell,inbox,tasks,documents,notifications}`였다. 이
문서는 feature 경계를 **탭 경계와 일치**시키기 위해 `inbox`/`tasks` 대신 `work`를 두고 `home`을
추가한다. 근거는 R-003의 탭 상태 보존과 R-013의 탭 전환이 모두 "탭"을 단위로 정의되어 있어,
feature 경계가 탭과 어긋나면 상태 소유자와 전환 목적지가 두 경계에 걸치기 때문이다. 디자인의
인박스·태스크는 업무 탭 내부 세그먼트이므로 `features/work/` 하위 경계로 두거나 별도 feature로
승격할지를 업무 탭 SPEC이 정한다. 이 재배치는 디자인의 값 계약이 아니라 디렉터리 제안에 대한
아키텍처 판단이다.

`tab_placeholder.dart`는 네 탭이 동일한 "후속 기능이 들어올 자리" 표현을 공유하도록 `lib/widgets`에
둔다. `Medi*` prefix를 붙이지 않아 DESIGN이 소유하는 디자인 시스템 컴포넌트와 구분하며, 네 탭이
모두 실제 화면으로 교체되면 삭제한다.

## 디자인 토큰과 테마 구조

### starter/tokens.dart 재사용 판정

`docs/design/v0.0.1/starter/tokens.dart`를 **거의 그대로 `lib/theme/tokens.dart`로 이식한다.**
근거는 위 `현재 상태와 근거`에 기록한 대로 letter-spacing의 em→논리픽셀 변환과 그림자 alpha가
디자인 README 값과 일치해 별도 재계산이 필요 없다는 점이다. 아래는 이식 시 보완이 필요한
차이이며, 전부 "디자인 README에는 있는데 starter에 없는 값"이다.

| 보완 항목 | 디자인 근거 | 처리 |
|---|---|---|
| 카드 좌측 컬러 바 `완료 #C4D4FF` | 디자인 v0.0.1 `카드 좌측 컬러 바` | `MediColors`에 추가하고 심각도/상태 바 색 매핑을 `MediTokens`에 둔다 |
| radius `5`, `9`, `14` | 디자인 v0.0.1 `Radius` 표 | `MediRadius`에 추가 |
| spacing 원시 스케일 `2~22` | 디자인 v0.0.1 `Spacing` | 원시 스케일은 도입하지 않고 의미 이름(`screenH`, `cardGap` 등)만 유지한다. 원시 숫자를 노출하면 "새 값을 만들지 마세요" 제약이 약해진다 |
| 하단 탭 배지 기하(min-width 16, height 16, radius 8, mono 10/700) | 디자인 v0.0.1 `App Shell` | 셸 배지 전용 상수로 `MediSize`/`MediType`에 추가 |
| 색 이름 `mgray-*` ↔ `gray*` | 디자인 README와 starter 불일치 | starter 이름(`gray*`)으로 고정하고 파일 주석에 README 대응을 남긴다 |
| `mediCardBorder`가 top-level `final` | starter | `MediTokens` 안으로 옮겨 접근 경로를 하나로 만든다 |

starter는 디자인 산출물이므로 `docs/design/v0.0.1/starter/tokens.dart` 원본을 수정하지 않고
`lib/theme/tokens.dart`로 복사·보완한다. 이후 값의 정본은 디자인 문서이고 `lib/theme/tokens.dart`는
이식본이라는 관계를 파일 주석에 남긴다.

### ThemeData와 ThemeExtension의 역할 분담

| 계층 | 담는 것 | 담지 않는 것 | 근거 |
|---|---|---|---|
| `tokens.dart` (const) | 색, 타이포, spacing, radius, size, shadow의 원시 값 | 조건 분기, `BuildContext` 의존 | 컴파일 타임 상수로 두어야 `const` 위젯과 `BuildContext` 없는 테스트에서 그대로 쓸 수 있다 |
| `ThemeData` | Flutter **자체 위젯**이 읽는 값: `colorScheme`, `scaffoldBackgroundColor`, `textTheme`, `navigationBarTheme`, `drawerTheme`, `bottomSheetTheme`, `dividerTheme`, `pageTransitionsTheme` | Medi 고유 개념 | Material 위젯을 쓰는 한 이 경로로만 스타일이 적용된다 |
| `ThemeExtension<MediTokens>` | Material에 대응 필드가 없고 **여러 `Medi*` 위젯이 공유**하는 값: `MediStatusTone` 매핑, 심각도/상태 바 색, 카드 테두리, 배지 기하 | spacing·radius·size 같은 기하 상수 전체 | 전부를 extension으로 감싸면 `const` 위젯 최적화를 잃고 모든 테스트에 `BuildContext`가 필요해진다 |

디자인 v0.0.1이 `app_theme.dart # ThemeData + MediTokens ThemeExtension` 구조를 제안했고 이
문서는 그것을 채택하되 extension의 범위를 위 기준으로 좁힌다. 범위를 좁히는 것은 아키텍처
판단이다. 디자인 v0.0.1에 다크 테마가 없으므로 현재 `ThemeData`는 라이트 하나만 만들고
`ThemeMode.light`로 고정한다. 다크 테마가 추가되면 `MediTokens`가 이미 분기 지점이 된다.

### 색 제약을 구조로 강제하는 방법

디자인의 "새 색을 만들지 마세요"와 "이 4색만 상태를 말합니다"를 관례가 아니라 구조로 만든다.

1. `MediColors`는 `abstract final class`로 두어 인스턴스화·상속이 불가능하고 `static const`
   멤버만 갖는다. starter가 이미 이 형태다.
2. **상태 색은 `MediStatusTone` enum을 통해서만 노출한다.** `Medi*` 위젯의 공개 API는 상태를
   나타낼 때 `Color`가 아니라 `MediStatusTone`을 받는다. 호출자가 상태에 임의의 색을 넘길
   방법 자체를 없앤다. starter의 `MediStatusTone(fg, bg, dot)` 정의를 그대로 쓴다.
3. `lib/theme/` 밖에서 `Color(0x...)` 리터럴과 `Colors.*` 직접 사용을 금지하는 저장소 검사를
   둔다. Dart analyzer에 이런 내장 lint가 없고 `custom_lint` 도입은 의존성이 늘어나므로,
   `test/`에서 `lib/` 소스를 읽어 위반을 검출하는 테스트로 대신한다. 이 방식의 실현 가능성과
   오탐 여부는 WORK가 확인한다.
4. `lib/app/mediness_app.dart`의 현재 `Color(0xFF1967D2)` seed는 3번 검사의 첫 위반 대상이며
   셸 구현 WORK에서 `app_theme.dart`로 대체한다.

## 공용 위젯 레이어

`lib/widgets`는 ARCH-001이 정한 대로 **제품 규칙을 소유하지 않는 표현 계층**이다. 값과 callback만
받고, 라우팅·상태·건수 판정·권한 판정을 하지 않는다. "어떤 상태가 어떤 tone인지"의 매핑은
호출하는 feature가 결정하고 위젯은 받은 tone을 그리기만 한다.

디자인이 제안한 9개 중 SPEC-002 범위는 다음과 같이 나눈다.

| 컴포넌트 | SPEC-002 범위 | 근거 |
|---|---|---|
| `MediSheet` (시트 셸 기하만) | 포함 | R-006의 바텀시트 계층과 AC-011을 검증하려면 시트 진입점과 표준 기하(radius 20 top, 그랩바, 딤 `.42`, shadow)가 있어야 한다 |
| `TabPlaceholder` (`Medi*` 아님) | 포함 | R-009/AC-003. 네 탭이 같은 표현을 공유해야 한 번에 검증된다 |
| `MediCard`, `MediBadge`, `MediSegmented`, `MediFilterChip`, `MediActionBar`, `MediTimeline`, `MediEmpty`, `MediSkeleton` | 제외 | 전부 탭 **콘텐츠**의 구성 요소이며 SPEC-002는 콘텐츠를 placeholder로 둔다. 사용처 없이 만들면 DESIGN 승인 전에 화면 계약을 선점한다 |

경계에서 주의할 점 두 가지를 명시한다.

- **하단 탭 배지는 `MediBadge`가 아니다.** `MediBadge`는 디자인의 상태·심각도 pill이고, 하단 탭
  배지는 탭 아이콘 우상단의 건수 표시로 기하와 의미가 다르다. 셸의 배지는 Material
  `NavigationDestination`이 제공하는 배지 슬롯에 셸 전용 표현으로 그리며 `MediBadge`와 코드를
  공유하지 않는다.
- **placeholder는 `MediEmpty`가 아니다.** 디자인의 빈 상태(8a)는 "다 처리했음"이라는 완료 의미를
  갖는다. R-009는 placeholder가 오류나 데이터 없음으로 보이면 안 된다고 요구하므로 두 표현을
  같은 컴포넌트로 만들면 의미가 충돌한다.

## 내비게이션 계층 구현

### 라우팅 구조

`go_router`의 `StatefulShellRoute.indexedStack`으로 셸을 구성한다.

```text
GoRouter
  rootNavigatorKey ────────────────────── 셸을 덮는 계층 (상세 push, 전체화면 모달)
  └─ StatefulShellRoute.indexedStack ──── MedinessShell (하단 탭 + 드로어)
       ├─ branch 0: 홈      (자체 Navigator)
       ├─ branch 1: 업무    (자체 Navigator)
       ├─ branch 2: 문서함  (자체 Navigator)
       └─ branch 3: 알림    (자체 Navigator)
```

각 요구사항이 구조의 어느 지점으로 보장되는지는 다음과 같다.

| 요구사항 | 보장 지점 |
|---|---|
| R-001 5탭 순서와 홈 기본 활성 | `NavigationBar` destination 5개를 고정 순서로 선언하고 라우터의 `initialLocation`을 branch 0으로 둔다 |
| R-002 / R-007 / AC-008 `전체`가 활성으로 남지 않음 | **표시용 탭 5개와 라우팅 branch 4개를 분리한다.** `전체`는 branch를 갖지 않고 `onDestinationSelected`에서 드로어만 연다. `NavigationBar.selectedIndex`에는 branch index(0~3)만 전달되므로 `전체`가 선택 상태로 표시될 수 있는 경로 자체가 없다 |
| R-003 / AC-002 탭 상태 보존 | `indexedStack`이 4개 branch Navigator를 동시에 살려 두어 위젯 상태가 유지된다. 스크롤 위치는 각 탭 스크롤 뷰에 `PageStorageKey`를 붙여 보존한다 |
| R-006 계층 계약 | 계층별 참여 Navigator를 라우트 선언에서 고정한다(아래 표). 계약이 한 파일(`app_router.dart`)에 모여 검증 가능하다 |
| R-007 닫기 복귀 | root push/pop, 시트 dismiss, 모달 pop 모두 아래 트리를 유지한 채 제거되므로 활성 탭과 branch 상태가 그대로 남는다 |
| R-013 / AC-018 드로어 항목 → 탭 전환 | `StatefulNavigationShell.goBranch(index)`를 `initialLocation` 없이 호출해 목적 branch의 기존 상태를 유지한 채 전환하고 드로어를 닫는다. 새 라우트를 push하지 않으므로 스택이 생기지 않는다 |

| 계층 | 참여 Navigator | 결과 |
|---|---|---|
| 탭 | branch Navigator (indexedStack) | 상태 보존, 하단 탭 유지 |
| 드로어 | `Scaffold.drawer` (셸 로컬) | 라우트가 아니므로 활성 탭이 바뀌지 않는다 |
| 스택 push (상세) | root Navigator | 하단 탭을 덮는 전체 화면. AC-010의 "전체 화면 형태" 충족 |
| 바텀시트 | root Navigator의 modal route | 아래 화면 유지 |
| 전체화면 모달 (mermaid) | root Navigator, `fullscreenDialog` | 아래 화면 유지, 가로 방향 |

상세 화면을 root Navigator에 두는 것은 디자인 화면 2b·5a·5b·5c가 하단 탭 없이 화면 고유
액션바를 쓰는 형태로 그려진 관찰(SPEC-002 `push 화면의 하단 탭 노출`, observed)에 따른 기본값이다.
같은 항목이 SPEC-002의 미확정 사항으로 남아 있으므로, DESIGN이 하단 탭 유지로 확정하면 해당
라우트의 `parentNavigatorKey`를 branch 쪽으로 바꾸는 것만으로 전환되도록 라우트 정의를 한 파일에
모아 둔다.

### 목적지와 fail-closed

SPEC-002의 `내비게이션 계층 계약`이 정한 드로어 목적지 3종을 sealed 타입으로 1:1 표현한다.

```text
sealed class AppDestination
  ├─ TabDestination(branchIndex)      이미 하단 탭으로 존재하는 목적지 (R-013)
  ├─ RouteDestination(routeName)      등록된 스택 push 목적지 (R-006)
  └─ UnavailableDestination(label)    목적지가 제공되지 않음 (R-012, R-014)
```

- 드로어 항목과 목록 항목은 `AppDestination`을 **반드시** 선언해야 생성된다. 목적지를 적지 않은
  항목을 만들 수 없다.
- `AppNavigator.go(destination)`는 sealed 타입에 대한 exhaustive switch로 처리한다. 종류가
  추가되면 컴파일이 실패하므로 "처리되지 않은 목적지가 조용히 아무 데로나 이동"하는 경로가
  생길 수 없다.
- `UnavailableDestination`은 이동하지 않고 안내만 표시한다. 현재 위치·활성 탭·드로어 상태를
  바꾸지 않는다(AC-009, AC-012, AC-019).
- 설정과 로그아웃은 `UnavailableDestination`으로 선언한다. 다른 처리 경로가 없으므로 R-014의
  "어떤 인증 관련 동작도 시도하지 않음"이 코드 부재로 보장된다. 셸은 인증 타입·저장소·API를
  import하지 않는다.
- `go_router`의 `errorBuilder`는 오류 화면으로 **전환**하는 동작이므로 R-012의 처리 경로로
  쓰지 않는다. 미제공 목적지는 라우터에 도달하기 전에 `AppNavigator`에서 걸러진다. `errorBuilder`는
  프로그래밍 오류에 대한 최후 방어로만 남긴다.

### 배지 건수 주입 경계

```text
sealed class PendingApprovalCount
  ├─ PendingApprovalCountUnknown      값이 없거나 유효하지 않음
  └─ PendingApprovalCountKnown(int)   확인된 건수

int? get badgeCount => switch (this) {
      PendingApprovalCountUnknown()            => null,   // AC-006
      PendingApprovalCountKnown(:final value)
          when value > 0                       => value,  // AC-004
      PendingApprovalCountKnown()              => null,   // AC-005 (0건은 미표시)
    };
```

- `unknown`과 `0`이 같은 `null`로 매핑되는 지점이 **한 곳뿐**이다. 배지 위젯은 `int?`만 받고
  `0`을 표시할 수 있는 입력 형태가 존재하지 않는다.
- `int?`로 모델링하지 않는 이유는 `null`이 "0건"인지 "확인 불가"인지 구분되지 않아 R-004의 두
  실패 조건이 코드에서 같은 값으로 뭉개지기 때문이다. sealed 타입은 두 상태를 구분해 두면서
  표시 규칙에서만 합친다.
- 주입 contract는 `typedef PendingApprovalCountSource = ValueListenable<PendingApprovalCount>`다.
  `MedinessApp`이 생성자로 받아 `InheritedNotifier`로 셸에 제공하고, 셸은 관찰만 한다.
- SPEC-002 범위의 WORK는 상수 값을 담은 `ValueNotifier`를 주입한다. 후속 Backend SPEC은 같은
  `ValueListenable`을 구현하는 repository 기반 notifier로 교체한다. 교체 시 바뀌는 파일은
  주입 지점(`main.dart` 또는 composition root) 하나이고 `features/shell`은 변경되지 않는다.
- 셸은 어떤 fetch도 하지 않는다. AC-017은 셸 위젯 트리가 네트워크 계층을 import하지 않는다는
  구조와, 주입된 notifier 외에 값의 출처가 없다는 사실로 보장된다.

## 데이터 흐름

### 흐름 1 — 앱 시작과 탭 전환 (F-001, R-001·R-003·R-009)

1. `main.dart`가 ARCH-001의 `AppEnvironment.resolve`로 환경을 확정한다(변경 없음).
2. `main.dart`가 SPEC-002 단계의 배지 source(`ValueNotifier<PendingApprovalCount>`)를 만들어
   `MedinessApp`에 주입한다.
3. `MedinessApp`이 `app_theme.dart`의 `ThemeData`와 `app_router.dart`의 `GoRouter`를 조립해
   `MaterialApp.router`를 만든다.
4. 라우터의 초기 위치가 branch 0(홈)이므로 홈 탭이 활성으로 표시된다.
5. 사용자가 탭을 선택하면 `MedinessShell`이 `goBranch(index)`를 호출한다. `indexedStack`이
   대상 branch를 앞으로 올리고 이전 branch 위젯은 dispose되지 않는다.
6. 각 탭은 `TabPlaceholder`를 표시한다. 오류·빈 상태와 다른 문구·형태를 쓰고 하단 탭은 유지된다.
7. 이전 탭으로 돌아오면 branch 위젯이 그대로 살아 있어 스크롤 위치와 선택 상태가 복원된다.

### 흐름 2 — 배지 건수 관찰 (F-002, R-004·R-011)

1. 주입된 `ValueListenable<PendingApprovalCount>`가 값을 알린다.
2. 셸의 배지 위젯이 `badgeCount` getter로 `int?`를 얻는다.
3. `null`이면 배지 위젯을 만들지 않는다(0건·확인 불가 모두 동일). 1 이상이면 건수를 그린다.
4. 어느 경로에서도 Backend 요청이 발생하지 않는다. 값의 변경은 notifier가 알릴 때만 일어난다.

### 흐름 3 — 드로어 열기와 항목 선택 (F-003, R-002·R-005·R-012·R-013·R-014)

1. 사용자가 5번째 `전체` 탭을 선택한다.
2. 셸이 branch를 바꾸지 않고 `Scaffold`의 드로어를 연다. `NavigationBar.selectedIndex`는 여전히
   직전 branch를 가리킨다.
3. 드로어는 스크롤 영역(프로필 블록 + 워크스페이스 / AX 비서 `BETA` / 개인 스페이스)과 고정
   푸터(설정, 로그아웃)를 분리한 레이아웃으로 그린다. 스크롤 영역과 푸터를 형제로 배치해
   스크롤과 무관하게 푸터가 보이도록 한다.
4. 항목을 선택하면 셸이 그 항목의 `AppDestination`을 `AppNavigator.go`에 넘긴다.
   - `TabDestination`이면 드로어를 닫고 `goBranch(index)`를 호출한다. 스택은 생기지 않고 목적
     branch의 기존 상태가 유지된다(인박스·태스크 → 업무 탭).
   - `RouteDestination`이면 등록된 라우트로 root push한다.
   - `UnavailableDestination`이면 이동하지 않고 안내만 표시한다. 설정·로그아웃이 여기에 속하며
     세션·자격 증명·로그인 화면과 관련된 코드 경로가 존재하지 않는다.
5. 항목을 고르지 않고 드로어를 닫으면 직전 활성 탭과 그 상태가 그대로 보인다.

### 흐름 4 — 계층 이동과 복귀 (F-004, R-006·R-007·R-012)

1. 상세 대상을 열면 `AppNavigator`가 root Navigator에 push한다. 하단 탭이 덮이고 전체 화면이 된다.
2. 시트 대상은 `MediSheet` 기하로 root modal bottom sheet를 연다. 아래 화면과 셸이 유지된다.
3. mermaid 전체보기는 `fullscreenDialog` 라우트로 열고, 진입 시 가로 방향을 요청하고 종료 시
   직전 방향 설정을 복원한다. 방향 제어는 `AppNavigator`의 얇은 adapter 한 곳에서만 호출한다.
4. 뒤로 가기는 가장 위 오버레이부터 제거한다. 마지막까지 pop하면 셸의 직전 활성 탭 상태로
   복귀하며 셸 밖으로 나가지 않는다.
5. 등록되지 않은 대상은 `UnavailableDestination`이므로 현재 화면과 활성 탭을 유지한 채 안내만
   표시한다.

## API 연동 설계

해당 없음 — SPEC-002의 앱 셸은 Backend와 통신하지 않는다(R-011, AC-017). 이 문서는 endpoint,
필드, origin, DTO, 인증 헤더를 정의하지 않으며 디자인 v0.0.1의 API 경로 예시를 계약으로 옮기지
않는다. 디자인 문서 자신이 그 예시는 UI 계약일 뿐 백엔드 계약의 정본이 아니라고 명시한다.

후속 Backend 연동이 들어올 자리는 배지 건수 주입 경계 하나이며, 위 `배지 건수 주입 경계` 절에
구조로 준비되어 있다. 실제 계약은 backend 조사를 거친 후속 SPEC이 확인된 사실로만 정의한다.

| 계약 | 호출 주체 | 인증/권한 | 캐시/재시도 | 오류 처리 |
|---|---|---|---|---|
| Backend API 없음 | 해당 없음 | 해당 없음 | 해당 없음 | 셸은 네트워크 계층을 import하지 않는다. 결재 대기 건수는 `ValueListenable<PendingApprovalCount>` 주입값으로만 관찰하며, 값이 없거나 유효하지 않으면 `unknown`으로 표현되어 배지가 표시되지 않는다 |

## 데이터 모델과 DB

### 데이터 소유권

| 데이터 | 정본 시스템 | 모바일 저장 여부 | 보존/삭제 정책 |
|---|---|---|---|
| 활성 탭 index | 앱 런타임 (`StatefulNavigationShell`) | 저장하지 않음 | 프로세스 종료와 함께 사라진다. 앱 시작 시 항상 홈(R-001) |
| 탭별 위젯 상태 (스크롤 위치, 선택 상태) | 앱 런타임 (branch Navigator + `PageStorage`) | 저장하지 않음 | 프로세스 생명주기 동안만 유지 |
| 드로어 열림 상태 | 앱 런타임 (`ScaffoldState`) | 저장하지 않음 | 화면 전환 시 닫힌다 |
| 결재 대기 건수 | 후속 Backend SPEC | 저장하지 않음 | 현재는 주입값. 지속·캐시 정책은 후속 SPEC이 정의 |
| 디자인 토큰 값 | `docs/design/v0.0.1` (디자인 정본) | `lib/theme/tokens.dart`에 이식본으로 추적 | 디자인 버전이 올라가면 이식본을 갱신하고 변경 기록을 남긴다 |
| 세션·프로필 정보 | 후속 인증 SPEC | 저장하지 않음 | 드로어 프로필 블록의 실제 값 출처는 blocker |

### 테이블 또는 로컬 저장소

| 상태 | 테이블/저장소 | 목적 | 소유 시스템 |
|---|---|---|---|
| not-required | backend DB | 셸이 API를 호출하지 않음 | 해당 없음 |
| not-required | mobile local DB | 지속할 제품 데이터가 없음 | 해당 없음 |
| not-required | secure storage | 인증·세션을 다루지 않으며 R-014가 인증 동작을 금지함 | 해당 없음 |
| not-required | shared preferences 류 설정 저장소 | 앱 시작 시 항상 홈 탭이므로 마지막 탭을 복원할 필요가 없다(R-001) | 해당 없음 |

#### 스키마

해당 없음 — SPEC-002 범위에서 지속되는 데이터가 없다. 셸의 모든 상태는 위젯 트리 생명주기 안에서만
존재한다.

### 관계

해당 없음 — 지속 데이터 모델을 정의하지 않는다.

### 마이그레이션

- 적용 순서: 해당 없음.
- 하위 호환: 해당 없음. 저장된 데이터가 없어 이전 버전과 호환할 대상이 없다.
- 데이터 백필: 해당 없음.
- 롤백: 아래 `롤백` 절이 코드 변경 단위의 되돌리기만 다룬다.

백엔드 DB 변경은 이 문서의 범위가 아니며 필요하다고 판단되지도 않는다.

## 상태 관리와 동시성

- 상태 소유자
  - 활성 branch: `StatefulNavigationShell`(go_router). 셸 위젯이 별도로 복제하지 않는다.
  - 탭별 위젯 상태: 각 branch Navigator 아래의 위젯 트리.
  - 드로어 열림: `Scaffold`의 `ScaffoldState`. 라우트가 아니므로 활성 탭에 영향을 주지 않는다.
  - 배지 건수: composition root에서 주입된 `ValueListenable<PendingApprovalCount>`. 셸은 관찰자다.
- 갱신 이벤트: 탭 선택, 드로어 열기·닫기, 항목 선택, push/pop, 시트·모달 열기·닫기, 주입된
  notifier의 값 변경. 그 외 자동 갱신 트리거는 없다.
- 중복 요청: 이미 활성인 탭을 다시 선택하면 `goBranch`를 같은 index로 호출한다. `initialLocation`을
  주지 않으므로 branch 상태가 초기화되지 않는다(SPEC-002 `중복 요청` 경계). 활성 탭 재선택 시
  스택을 루트로 되돌릴지는 SPEC-002의 미확정 사항이며 그 동작이 확정되기 전까지 아무 것도 하지
  않는 쪽이 안전한 기본값이다.
- 낙관적/비관적 동시성: 해당 없음. 쓰기 작업이 없다.
- 오래된 데이터 처리: 배지 건수의 최신성은 SPEC-002 범위 밖이다. 값이 확인되지 않으면 `unknown`으로
  표현되어 배지가 표시되지 않는다.

### 상태 관리 패키지 선택

**SPEC-002 범위에서는 외부 상태 관리 패키지를 도입하지 않는다.** SPEC-002가 요구하는 상태는 네
가지이고 각각의 소유자가 위와 같이 Flutter SDK 기본 메커니즘으로 이미 결정된다. 이 상태들을 위해
Riverpod·BLoC·provider를 도입하면 패키지가 해결하는 문제(원격 데이터 캐시, 비동기 생명주기,
화면 간 공유 상태)가 아직 존재하지 않는 상태에서 의존성만 늘어난다. ARCH-001이 기반 단계에서
선택을 보류한 것과 같은 근거이며, 이번에는 "요구가 생겼으나 SDK 기본으로 충분하다"는 점이 다르다.

동시에 후속 기능(결재 인박스·태스크·문서함·알림)이 들어오면 원격 데이터, 로딩·오류·오프라인 상태,
전송 중 잠금, 화면 간 공유 상태가 한꺼번에 생긴다. 그때 셸을 다시 쓰지 않도록 다음을 지킨다.

- 셸이 노출하고 관찰하는 상태는 `Listenable`/`ValueListenable` 같은 **Flutter SDK 타입**으로만
  표현한다. 특정 패키지의 타입(`Ref`, `Provider`, `Bloc` 등)이 `features/shell` 시그니처에
  들어가지 않는다.
- 배지 건수는 이미 주입 경계 뒤에 있으므로, 나중에 어떤 패키지가 값을 만들더라도 셸은 여전히
  `ValueListenable`만 본다.
- 선택 시점은 **원격 데이터를 다루는 첫 기능 SPEC(결재 인박스)의 ARCHITECTURE**로 명시한다.
  그 문서가 Riverpod / BLoC / provider / SDK 기본 유지를 대안으로 비교해 선택한다. 이 문서는
  후보를 미리 확정하지 않는다.

## 보안과 개인정보

- 인증과 세션: 셸은 인증을 수행하지 않고 세션 상태를 읽지도 않는다. 드로어 프로필 블록의 실제
  값 출처는 인증 SPEC이 소유하며 SPEC-002 범위에서는 자리만 둔다.
- 인가: 역할 기반 항목 노출 제어를 하지 않는다(SPEC-002 `권한과 역할`). 드로어 항목은 모두
  표시되고 목적지 유무만 다르다.
- 로그아웃 안전성: 설정·로그아웃은 `UnavailableDestination`이며 셸에 인증 관련 import가 없다.
  세션 종료·자격 증명 삭제·로그인 화면 이동을 수행하는 코드가 존재하지 않는 것이 R-014의
  보장 방식이다.
- 저장 시 보호: 저장하는 데이터가 없다. secure storage를 선택하지 않는다.
- 전송 시 보호: Backend 통신이 없어 해당 없음.
- 로그와 민감정보: 셸은 사용자 식별 정보를 만들거나 로그로 남기지 않는다. 안내 문구에 내부
  라우트 이름이나 진단 정보를 노출하지 않고 사용자가 이해할 수 있는 "준비되지 않았다"는 사실만
  전달한다.
- 자산: 라이선스가 확인되지 않은 폰트·아이콘 파일을 저장소에 커밋하지 않는다.
- 비밀값: 이 문서의 범위에 비밀값이 없다. ARCH-001의 signing·credential 정책을 그대로 따른다.

## 오류, 복구와 오프라인

| 실패 유형 | 감지 | 사용자 영향 | 복구/재시도 |
|---|---|---|---|
| 드로어 항목의 목적지가 제공되지 않음 | `AppDestination`이 `UnavailableDestination` | 이동하지 않고 안내만 표시 | 사용자가 드로어를 닫거나 다른 항목·탭을 선택한다. 현재 위치·활성 탭이 유지된다(AC-009) |
| 상세·시트·모달 대상이 제공되지 않음 | 같음 | 현재 화면과 활성 탭 유지 + 안내 | 후속 SPEC이 대상 화면을 추가하면 `RouteDestination`으로 승격된다(AC-012) |
| 설정·로그아웃 선택 | 같음 | 안내만 표시, 인증 동작 없음 | 인증 SPEC이 확정된 후 별도 WORK가 목적지를 교체한다(AC-019) |
| 배지 건수가 없거나 유효하지 않음 | `PendingApprovalCountUnknown` | 배지 미표시, 나머지 셸은 정상 | 값이 제공되면 자동 반영. 임의 값이나 `0`을 대신 표시하지 않는다(AC-006) |
| 배지 건수가 음수 등 비정상 값 | `known(value)`의 `value <= 0` 매핑 | 배지 미표시 | 표시 규칙이 한 곳이라 다른 경로로 새어 나가지 않는다 |
| 등록되지 않은 라우트로의 프로그래밍 오류 | `GoRouter.errorBuilder` | 개발 중에만 관찰되는 오류 화면 | 정상 사용자 경로에서는 `AppNavigator`가 먼저 걸러 도달하지 않는다. 도달했다면 결함으로 판정한다 |
| 전체화면 모달에서 방향 복원 실패 | 모달 종료 후 방향 상태 확인 | 다른 화면이 가로로 남음 | 방향 요청·복원을 `AppNavigator`의 단일 adapter에서 대칭으로 수행하고 pop 경로마다 복원을 검증한다 |
| 탭 branch 상태가 초기화됨 | 탭 왕복 후 스크롤·선택 상태 확인 | R-003 위반 | `indexedStack` 사용과 `goBranch`의 `initialLocation` 미사용을 회귀 테스트로 고정한다 |
| 폰트 자산 없이 family만 선언 | 렌더 결과가 시스템 폰트 | 타이포 계약 위반이 조용히 통과 | 자산이 없는 동안 family를 `null`로 두어 시스템 폰트를 **명시적으로** 사용하고, 자산 확보 WORK에서 한 지점만 바꿔 전환한다 |
| 플랫폼 간 셸 구조 불일치 | Android/iOS 검증 결과 비교 | 한쪽만 다른 셸 | 애니메이션 외 구조 차이는 결함으로 판정하고 플랫폼별로 분리 기록한다(AC-015) |

오프라인 동작은 SPEC-002 범위가 아니다. 셸이 Backend 요청을 하지 않으므로 네트워크 상태와
무관하게 탭 전환, 드로어와 계층 이동이 동작한다. 디자인 v0.0.1의 오프라인 배너(8d)는 탭 콘텐츠
SPEC이 소유한다.

## 관측성과 운영

- 로그: 셸 자체의 런타임 로그를 추가하지 않는다. `UnavailableDestination` 선택은 사용자 안내로만
  드러나며 원격 전송을 하지 않는다.
- 메트릭: 이 단계에서 화면 전환 telemetry나 분석 SDK를 도입하지 않는다. 도입은 별도 승인이 필요한
  개인정보 판단을 포함한다.
- 추적: API 요청이 없어 distributed tracing은 해당 없음.
- 알림: 운영 알림 대상이 없다.
- 진단 시 민감정보 제외: 검증 증거로 남기는 스크린샷과 로그에 사용자 식별 정보가 들어가지 않도록
  placeholder·mock 값만 사용한다.

## 성능과 용량

| 항목 | 목표/제약 | 측정 방법 |
|---|---|---|
| 탭 전환 | 애니메이션 없이 즉시 전환되고 프레임 드랍 없이 관찰됨 | 두 플랫폼 실기기/시뮬레이터에서 탭 왕복 수동 확인 |
| 탭 상태 보존 | 탭을 왕복해도 스크롤 위치·선택 상태가 초기화되지 않음 | widget test와 수동 확인 |
| 메모리 | 4개 branch를 동시에 유지해도 placeholder 단계에서 문제 없음 | placeholder 단계에서는 상한을 확정하지 않고, 탭 콘텐츠가 실제 화면으로 교체될 때 재평가한다 |
| 앱 시작 | 셸과 홈 탭이 오류 없이 표시됨 | 두 플랫폼 launch 확인 |
| 배지 반영 | 주입값 변경이 추가 프레임 예약 없이 배지에 반영됨 | `ValueListenable` 갱신 widget test |
| 자산 크기 | 폰트 번들 후 앱 크기 증가폭을 확인 | 자산 확보 WORK에서 번들 전후 산출물 크기 비교 |

구체적인 시작 시간·메모리 예산은 탭 콘텐츠와 자산이 없는 현재 단계에서 확정하지 않는다. ARCH-001과
같은 근거다.

## 플랫폼 차이 격리

R-008은 동일한 셸 구조와 플랫폼 기본 전환 애니메이션만을 요구한다. `.agents/flutter.md`의 "플랫폼
차이는 얇은 adapter로 격리한다"는 원칙에 따라 분기 지점을 다음 두 곳으로 제한한다.

| 지점 | 내용 |
|---|---|
| `app_theme.dart`의 `pageTransitionsTheme` | iOS는 Cupertino 슬라이드, Android는 Material 기본 fade-through 계열 전환 빌더를 지정한다. 정확한 빌더 클래스 이름은 고정된 Flutter 3.44.8이 제공하는 것을 WORK가 확인해 사용한다(ARCH-001이 플랫폼 생성 설정을 WORK에서 확인하도록 한 것과 같은 방식) |
| `app_navigator.dart`의 방향 제어 adapter | 전체화면 모달 진입 시 가로 요청, 종료 시 복원. 플랫폼 API 호출을 이 한 곳에 모은다 |

그 밖의 셸·드로어·배지·계층 코드에는 플랫폼 분기를 두지 않는다. 탭 전환은 두 플랫폼 모두
애니메이션 없이 즉시 전환한다(`indexedStack`은 전환 애니메이션을 넣지 않는다). 두 플랫폼 모두
현재 landscape를 허용하는 설정이므로 전체화면 모달의 가로 방향에 플랫폼 설정 변경이 필요하지
않다. 다만 다른 화면의 방향 정책은 SPEC-002가 정하지 않았으므로 미확정으로 올린다.

## 자산 (폰트와 아이콘)

### 현재 상태

저장소에 폰트 파일(`.ttf`/`.otf`/`.woff*`)이 하나도 없고 `assets/` 디렉터리도 없으며 `pubspec.yaml`에
`fonts:`·`assets:` 선언이 없다. 아이콘 자산도 없다. 디자인 v0.0.1의 아이콘은 회색 사각형
플레이스홀더이며 실제 아이콘은 웹 `Icons.tsx`에서 가져오거나 패키지를 쓰라고만 되어 있다.

### 폰트

Pretendard Variable과 JetBrains Mono는 **확보되지 않았다.** 이 상태에서 `MediFonts.sans`,
`MediFonts.mono`를 그대로 선언하면 Flutter는 오류 없이 기본 폰트로 렌더한다. 즉 타이포 계약이
지켜지지 않은 채 모든 검증이 통과한다. 이는 이 저장소의 fail-closed 원칙과 어긋난다.

구조적 처리:

- `MediFonts.sans`/`mono`를 `String?`으로 두고 자산이 없는 동안 `null`로 유지한다. `null`은
  Flutter에서 "시스템 폰트를 쓴다"는 **명시적** 선택이며, 존재하지 않는 family를 요청했다가
  조용히 fallback되는 것과 의미가 다르다.
- 자산이 확보되면 이 두 값과 `pubspec.yaml`의 `fonts:` 선언만 바꾸면 `MediType` 전체가 전환된다.
  전환 지점이 한 파일이라 부분 적용이 생기지 않는다.
- 자산이 없는 것은 **SPEC-002 구현의 blocker가 아니다.** AC-001~AC-019는 탭 구성, 배지 규칙,
  드로어 구조, 계층 계약을 검증하며 어느 것도 특정 폰트를 요구하지 않는다. 자산 부재는 타이포
  계약 검증만 후속 WORK로 미룬다.

미확정으로 남기는 결정: 폰트 라이선스와 재배포 가능 여부, variable font 단일 파일 번들 시
`FontWeight`가 wght 축에 적용되는지 아니면 `FontVariation`을 명시해야 하는지, 정적 weight 파일
분리 번들 여부, 번들로 인한 앱 크기 증가 허용 범위.

### 아이콘

- 디자인이 지목한 `lucide_icons`는 최신 0.257.0이 2023-06-29 발행이고 SDK 제약이
  `>=2.12.0 <3.0.0`이라 **Dart 3.12.2에서 해석되지 않는다.** 디자인에 적힌 대로는 사용할 수 없다.
- `lucide_icons_flutter` 3.1.15는 제약상 호환되지만 publisher가 lucide 공식(`lucide.dev`)이
  아니어서 이 문서가 단독으로 채택하지 않는다.
- 웹 `Icons.tsx`에서 SVG를 가져오는 경로는 아이콘 자산 추출과 렌더 방식(자체 icon font 또는 SVG
  렌더 패키지) 결정이 함께 필요하다.

SPEC-002 범위의 결정: **Flutter가 이미 번들하는 Material Icons를 사용한다.** `pubspec.yaml`에
`uses-material-design: true`가 이미 있어 추가 의존성이 없고, 셸이 필요한 심볼(홈·업무·문서함·알림·
햄버거와 드로어 항목)이 모두 존재한다. 모든 참조는 `lib/theme/medi_icons.dart`의 단일 매핑을
거치게 해 lucide 계열로 전환할 때 이 파일 하나만 바꾸도록 한다. 아이콘 크기·위치는 디자인이 준
플레이스홀더 사각형 규격(하단 탭 22×22, 드로어 항목 19×19 radius 5)을 따른다.

## 기술 결정

| 결정 | 선택 | 대안 | 근거 | 상태 |
|---|---|---|---|---|
| 라우팅 | `go_router`의 `StatefulShellRoute.indexedStack` | Flutter 기본 `Navigator` + `IndexedStack` + 탭별 `GlobalKey<NavigatorState>` 직접 구현; `auto_route`; `beamer` | 탭별 독립 Navigator와 상태 보존(R-003), 스택 없는 탭 전환(R-013), 셸 위/아래 계층 분리(R-006)를 직접 구현하면 뒤로 가기 가로채기까지 손으로 다뤄야 한다. `StatefulShellRoute.indexedStack`은 이 조합의 표준 해법이고 publisher가 `flutter.dev`라 도입 가능한 의존성 중 가장 보수적이다. 디자인이 이미 딥링크(푸시 → 카드 상세 직행)를 계약으로 두고 있어 나중에 선언적 라우팅으로 옮기면 모든 이동 호출부가 바뀐다 | proposed |
| 라우팅 패키지 버전 | `go_router` 17.x (2026-08-03 최신 17.3.0, `sdk: ^3.10.0`, `flutter: >=3.38.0`) | 이전 major 고정 | pub.dev API로 존재와 SDK 제약을 확인했고 고정된 Flutter 3.44.8 / Dart 3.12.2와 겹친다. 정확한 제약 표기와 실제 해석은 WORK의 `pub get`으로 확정한다 | proposed |
| 이동 호출 경계 | 모든 이동이 `AppNavigator` 한 곳을 통과 | 화면마다 `context.go`/`Navigator.push` 직접 호출 | R-012의 "임의 이동 금지"를 한 곳에서만 판정해야 새 항목이 추가될 때 우회 경로가 생기지 않는다. 라우팅 패키지를 나중에 바꿔도 호출부가 유지된다 | proposed |
| 목적지 모델 | sealed `AppDestination { tab, route, unavailable }` | 문자열 라우트 이름 + nullable 처리; `go_router` `errorBuilder`에 위임 | SPEC-002가 정한 드로어 목적지 3종과 1:1이고 exhaustive switch가 누락을 컴파일 오류로 만든다. `errorBuilder`는 화면을 전환하므로 R-012에 맞지 않는다 | proposed |
| `전체` 탭 표현 | 표시 탭 5개와 라우팅 branch 4개를 분리, `전체`는 branch 없음 | `전체`를 5번째 branch로 두고 진입 시 드로어를 열고 되돌리기 | branch가 없으면 `전체`가 활성으로 표시될 경로 자체가 없어 AC-008/AC-018이 구조로 보장된다. 되돌리기 방식은 한 프레임이라도 잘못된 활성 상태가 관찰될 수 있다 | proposed |
| 상세 화면의 참여 Navigator | root Navigator (하단 탭을 덮는 전체 화면) | branch Navigator에 push해 하단 탭 유지 | 디자인 화면 2b·5a·5b·5c가 하단 탭 없이 화면 고유 액션바를 쓰는 형태이고 AC-010이 "전체 화면"을 요구한다. SPEC-002의 미확정 항목이므로 DESIGN 확정 시 라우트 정의의 `parentNavigatorKey`만 바꾸도록 한 파일에 모은다 | proposed |
| 상태 관리 패키지 | 도입하지 않음. Flutter SDK 기본(`StatefulNavigationShell`, `ScaffoldState`, `ValueListenable`) 사용 | 즉시 Riverpod / BLoC / provider 도입 | SPEC-002가 요구하는 네 가지 상태는 소유자가 명확하고 SDK 기본으로 충분하다. 원격 데이터·비동기 생명주기·화면 간 공유 상태가 아직 없어 패키지가 해결할 문제가 존재하지 않는다 | proposed |
| 상태 관리 확장 대비 | 셸이 노출·관찰하는 상태를 `Listenable`/`ValueListenable`로만 표현하고, 선택 시점을 결재 인박스 ARCHITECTURE로 명시 | 지금 선택해 두고 셸부터 적용; 확장 고려 없이 방치 | 나중에 어떤 패키지를 골라도 셸 시그니처가 바뀌지 않는다. 선택 시점을 명시해 무기한 보류가 되지 않게 한다 | proposed |
| 배지 건수 타입 | sealed `PendingApprovalCount { unknown, known(int) }` | `int?`; `int` + sentinel `-1` | `int?`는 "0건"과 "확인 불가"를 구분하지 못해 R-004의 두 실패 조건이 뭉개진다. sealed 타입은 둘을 구분해 두고 표시 규칙에서만 합쳐 fail-closed를 타입으로 표현한다 | proposed |
| 배지 주입 경계 | `typedef PendingApprovalCountSource = ValueListenable<PendingApprovalCount>`를 composition root에서 주입 | 셸이 직접 값을 보유; 후속에 셸이 repository를 호출 | R-011/AC-017의 Backend 비의존을 구조로 만들고, 후속 SPEC이 notifier 구현만 교체하면 `features/shell`이 바뀌지 않는다 | proposed |
| UI 기반 | Material 3 + 직접 `Medi*` 레이어 | `shadcn_ui`, `forui` 등 UI 패키지 | 디자인 v0.0.1이 명시적으로 배제했다. 화면 대부분이 메디니스 고유 컴포넌트라 패키지를 깔아도 직접 만들어야 하고 패키지 테마와 자체 토큰을 이중 관리하게 된다. ARCH-001의 `UI 기반` 결정과 동일하다 | proposed |
| 토큰 원본 | `docs/design/v0.0.1/starter/tokens.dart`를 `lib/theme/tokens.dart`로 이식 | 디자인 README에서 값을 새로 옮겨 적기 | starter의 letter-spacing 변환과 그림자 alpha가 README와 일치함을 확인했다. 재입력은 오탈자 위험만 늘린다 | proposed |
| 테마 역할 분담 | `ThemeData`는 Material 위젯이 읽는 값만, `ThemeExtension<MediTokens>`는 Material 대응이 없고 여러 `Medi*`가 공유하는 값만, 기하 상수는 `tokens.dart` const 직접 참조 | 모든 토큰을 `ThemeExtension`으로; `ThemeExtension` 없이 상수만 | 전부 extension이면 `const` 위젯 최적화를 잃고 테스트마다 `BuildContext`가 필요하다. 반대로 extension이 없으면 다크 테마·테마 분기 지점이 생기지 않는다 | proposed |
| 색 제약 강제 | `MediColors`는 const 전용 `abstract final class`, 상태 색은 `MediStatusTone`으로만 노출, `lib/theme` 밖 색 리터럴 금지 검사를 테스트로 구현 | 문서 규칙만; `custom_lint` 패키지 도입 | 위젯 API가 상태에 `Color`를 받지 않으면 임의 색으로 상태를 표현할 방법이 없다. analyzer에 해당 내장 lint가 없고 `custom_lint`는 의존성이 늘어 테스트 기반 검사를 택한다. 실현 가능성은 WORK가 확인한다 | proposed |
| 위젯 레이어 범위 | SPEC-002에서는 `MediSheet`(기하)와 `TabPlaceholder`만. 나머지 8종은 후속 WORK | 9종 전부 선구현; 위젯 레이어 없이 셸부터 | 나머지는 전부 탭 콘텐츠 구성 요소이고 사용처 없이 만들면 DESIGN 승인 전에 화면 계약을 선점한다 | proposed |
| placeholder 표현 | `MediEmpty`와 분리된 `TabPlaceholder` | `MediEmpty` 재사용 | 디자인의 빈 상태는 "다 처리했음"이라는 완료 의미를 갖는다. R-009는 오류·데이터 없음으로 오인되지 않을 것을 요구하므로 같은 컴포넌트로 묶으면 의미가 충돌한다 | proposed |
| 하단 탭 배지 컴포넌트 | 셸 전용 표현. `MediBadge`와 코드 공유하지 않음 | `MediBadge` 재사용 | `MediBadge`는 상태·심각도 pill이고 탭 배지는 건수 표시로 기하·의미가 다르다 | proposed |
| feature 경계 | `features/{shell,home,work,documents,notifications}` | 디자인 스케치대로 `{shell,inbox,tasks,documents,notifications}` | R-003·R-013이 "탭" 단위로 정의되어 feature 경계를 탭과 일치시켜야 상태 소유자와 전환 목적지가 한 경계 안에 있다. 인박스·태스크는 업무 탭 내부 세그먼트이므로 하위 경계로 둔다 | proposed |
| 라우트 트리 소유 | `lib/app/routing/app_router.dart` 한 파일 | feature별 라우트 분산 등록 | R-006의 계층 계약을 한 파일에서 읽고 검증할 수 있다. 계층이 여러 파일에 흩어지면 계약 위반을 발견하기 어렵다 | proposed |
| 폰트 자산 | 확보 전까지 family를 `null`로 두어 시스템 폰트를 명시적으로 사용 | 존재하지 않는 family를 선언한 채 진행; 자산 확보까지 셸 WORK를 차단 | family만 선언하면 조용히 fallback되어 타이포 계약 위반이 검증을 통과한다. 한편 AC-001~AC-019는 폰트를 요구하지 않으므로 셸 구현을 막을 이유도 없다 | proposed |
| 아이콘 | SPEC-002 범위는 Material Icons, 모든 참조는 `lib/theme/medi_icons.dart` 단일 매핑 경유 | `lucide_icons` 도입; `lucide_icons_flutter` 도입; 웹 `Icons.tsx` SVG 이식 | `lucide_icons`는 SDK 제약(`<3.0.0`)상 Dart 3.12.2에서 해석되지 않는다. `lucide_icons_flutter`는 lucide 공식 publisher가 아니어서 단독 채택하지 않는다. Material Icons는 이미 번들되어 추가 의존성이 없고, 단일 매핑을 두면 전환 비용이 한 파일에 갇힌다 | proposed |
| 플랫폼 차이 | `pageTransitionsTheme`과 방향 제어 adapter 두 지점으로 제한 | 화면별 `Platform` 분기; 플랫폼별 셸 구현 | R-008이 애니메이션 외 동일 구조를 요구하고 `.agents/flutter.md`가 얇은 adapter 격리를 요구한다 | proposed |
| Android 전환 빌더 | Material 기본 fade-through 계열. 정확한 빌더 클래스는 고정된 3.44.8이 제공하는 것을 WORK가 확인 | 이 문서에서 클래스 이름을 단정 | ARCH-001이 플랫폼 생성 설정을 WORK 검증에 위임한 것과 같은 방식이다. SDK 버전에 따라 사용 가능한 빌더가 달라 문서에서 단정하지 않는다 | proposed |
| 테마 모드 | 라이트 단일, `ThemeMode.light` 고정 | 시스템 테마 추종; 다크 테마 동시 정의 | 디자인 v0.0.1에 다크 테마 정의가 없다. 근거 없이 다크 값을 만드는 것은 "새 색을 만들지 마세요" 제약 위반이다 | proposed |
| 탭 상태 지속 | 프로세스 생명주기 동안만. 마지막 탭을 저장하지 않음 | 마지막 활성 탭을 로컬에 저장해 복원 | R-001이 앱 시작 시 홈 활성을 요구한다. 복원은 요구사항과 충돌하고 불필요한 로컬 저장소를 도입한다 | proposed |

이 표의 모든 항목은 사용자 승인을 받지 않은 `proposed`다. ARCH-002는 `draft`이며 승인 게이트를
통과하기 전에는 어떤 결정도 구현 근거로 사용하지 않는다.

## 리스크와 미확정 사항

| 항목 | 영향 | 필요한 결정/조사 | 담당 | 상태 |
|---|---|---|---|---|
| Pretendard Variable · JetBrains Mono 자산 | 디자인 타이포 계약을 검증할 수 없다. 셸 구현은 막지 않는다 | 자산 확보 경로, 라이선스와 재배포 가능 여부, variable font의 `FontWeight`↔`wght` 축 적용 방식, 정적 weight 분리 번들 여부, 앱 크기 증가 허용 범위 | 사용자 / 디자인 | open |
| 아이콘 자산 | lucide 계열 아이콘을 쓸 수 없어 Material Icons로 대체된다. 디자인의 stroke 아이콘 인상과 차이가 생긴다 | 웹 `Icons.tsx` SVG 이식과 `lucide_icons_flutter`(비공식 publisher) 중 선택, 또는 Material Icons 유지 승인 | 사용자 / 디자인 | open |
| `go_router` 도입 승인 | 승인 없이는 라우팅 방식이 확정되지 않아 셸 WORK를 시작할 수 없다 | ARCH-002 기술 결정에 대한 사용자 승인과 WORK의 `pub get` 해석 확인 | 사용자 / 모바일 빌드 담당자 | open |
| 색 리터럴 금지 검사 구현 방식 | 구현 불가하면 색 제약이 관례로만 남는다 | 테스트에서 `lib/` 소스를 스캔하는 방식의 실현 가능성과 오탐 여부 확인 | 후속 WORK | open |
| push 화면의 하단 탭 노출 | 상세 화면의 참여 Navigator가 바뀐다 | DESIGN이 하단 탭 유지 여부를 확정 | 후속 DESIGN | open |
| 활성 탭 재선택 동작 | 재선택 시 스택을 루트로 되돌릴지가 정해지지 않았다 | SPEC-002 미확정 항목의 결정 | 사용자 / 후속 DESIGN | open |
| Android 시스템 뒤로 가기 종료 | 탭 루트에서 뒤로 가기 시 종료·확인 동작이 정해지지 않았다. `PopScope` 배치 지점만 준비한다 | SPEC-002 미확정 항목의 결정 | 사용자 / 후속 DESIGN | open |
| 전체화면 모달 외 화면의 방향 정책 | 두 플랫폼 모두 landscape를 허용하고 있어 다른 화면도 회전할 수 있다 | 셸 전체를 세로 고정할지, 모달만 가로를 허용할지 결정 | 사용자 / 후속 DESIGN | open |
| 탭 상태 보존 범위 | 입력 중 텍스트까지 보존할지에 따라 branch 하위 위젯 설계가 달라진다 | SPEC-002 미확정 항목의 결정 | 후속 DESIGN | open |
| 드로어 항목별 목적지 종류 | 대시보드·채팅·회의실·AX 대화·의사결정·제품의 목적지가 미정이라 현재는 전부 `unavailable`로 선언된다 | 각 항목이 탭 전환·스택 push·미제공 중 무엇인지 확정 | 사용자 / 후속 SPEC | open |
| 드로어 항목 우측 카운트 | 인박스 배지 외 카운트의 출처와 표시 조건이 없다. 현재는 표시하지 않는다 | 값 출처와 표시 조건 확정 | 후속 SPEC / backend 조사 | open |
| 결재 대기 건수의 실제 출처 | 주입 경계는 준비되지만 실제 값이 없다 | 계약과 갱신 시점 확인 | backend 조사 / 후속 SPEC | blocked |
| 프로필 블록 표시 정보 | 드로어 프로필의 이름·부서·이메일 출처가 없어 자리만 둔다 | 세션 계약 확정 | 인증 SPEC | blocked |
| 설정·로그아웃 최종 동작 | 현재는 `unavailable`이 확정 동작이며 최종 동작은 미정이다 | 세션과 secure storage 정책 확정 | 사용자 / 인증 SPEC | blocked |
| 딥링크·푸시 진입 | 라우팅 구조는 수용 가능하지만 계약이 없어 라우트를 만들 수 없다 | 백엔드 계약과 권한 확정 | 사용자 / backend 조사 | blocked |
| 상태 관리 패키지 | 후속 기능이 들어올 때 선택하지 않으면 feature마다 다른 방식이 생긴다 | 결재 인박스 ARCHITECTURE에서 대안 비교 후 선택 | 후속 ARCHITECTURE | open |
| Flutter toolchain 부재 | 이 문서 작성 shell에서 `pub get`·`analyze`·`test`를 실행할 수 없어 패키지 해석을 확인하지 못했다 | FVM/Flutter가 준비된 환경에서 WORK가 실행 | 모바일 빌드 담당자 | open |

## 검증 계획

| 검증 대상 | 방법 | 통과 기준 |
|---|---|---|
| 의존성 해석 | `fvm flutter pub get` 후 `pubspec.lock` 확인 | `go_router`가 고정된 Flutter 3.44.8 / Dart 3.12.2에서 충돌 없이 해석되고 lockfile에 기록됨 |
| 형식 | `fvm dart format --output=none --set-exit-if-changed .` | 변경 없음, 종료 코드 0 |
| 정적 분석 | `fvm flutter analyze` | 오류·경고 없이 종료 코드 0 |
| 탭 구성 (AC-001, AC-016) | 셸 widget test에서 하단 탭 destination 개수와 순서, 초기 활성 탭 확인 | 홈/업무/문서함/알림/전체 5개가 이 순서로 존재하고 6번째가 없으며 시작 시 홈이 활성 |
| 탭 상태 보존 (AC-002) | widget test에서 한 탭을 스크롤·선택한 뒤 다른 탭을 거쳐 돌아와 상태 확인 | 스크롤 위치와 선택 상태가 초기화되지 않음. `goBranch` 호출에 `initialLocation`이 사용되지 않음 |
| placeholder (AC-003) | 네 탭 각각에서 `TabPlaceholder` 표시와 하단 탭 유지 확인 | 네 탭 모두 placeholder가 보이고 셸이 유지되며 오류·빈 상태 표현과 구분됨 |
| 배지 규칙 (AC-004, AC-005, AC-006) | 주입 notifier에 `known(3)`, `known(0)`, `known(-1)`, `unknown`을 넣는 widget test | `known(3)`만 배지가 보이고 나머지는 배지 위젯이 트리에 존재하지 않음. `0` 문자열이 렌더되지 않음 |
| 배지 타입 fail-closed | `badgeCount` 매핑의 단위 테스트와 exhaustive switch 확인 | 모든 케이스가 커버되고 새 케이스 추가 시 컴파일 오류가 발생함 |
| 드로어 구조 (AC-007) | widget test에서 프로필 블록, 세 섹션, 고정 푸터를 확인하고 스크롤 영역을 끝까지 스크롤 | 스크롤 후에도 설정·로그아웃이 트리에 보이고, 도서관·부서문서함 항목이 드로어에 없음 |
| 드로어 닫기 (AC-008) | 항목 선택 없이 드로어를 닫고 활성 탭 확인 | 직전 활성 탭과 상태로 복귀하고 `전체`가 선택 상태로 표시되지 않음 |
| 미제공 목적지 (AC-009, AC-012) | `UnavailableDestination` 항목·대상을 선택하는 widget test | 라우터 위치와 활성 탭이 변하지 않고 안내만 표시됨 |
| 계층 계약 (AC-010) | 테스트용 상세 라우트를 root Navigator에 push하고 pop | 하단 탭을 덮는 전체 화면으로 열리고 pop 시 직전 branch 상태가 복원됨 |
| 시트·전체화면 모달 (AC-011) | 테스트용 대상으로 `MediSheet`와 `fullscreenDialog`를 열고 닫음 | 아래 화면과 활성 탭 상태가 유지된 채 복귀함. 모달 종료 시 방향 설정이 진입 전 값으로 복원됨 |
| 계층 검증 범위 | AC-010·AC-011의 실제 대상 화면(카드 상세·거절 사유 시트·mermaid 등)은 SPEC-002에 존재하지 않음 | 셸이 제공하는 계층 진입점과 테스트용 대상으로만 검증하고, 실제 화면의 계층 준수는 각 후속 WORK가 검증한다고 명시 |
| 5탭 상한 (AC-016) | 셸의 destination 선언 개수 단위 테스트 | destination이 정확히 5개이고 branch가 4개임 |
| Backend 비의존 (AC-017) | `lib/features/shell`, `lib/app/routing`, `lib/core/pending_approval_count.dart`의 import 검사와 셸 widget test | 네트워크 관련 import가 없고, 셸이 주입된 notifier 외의 값 출처를 갖지 않음 |
| 드로어 → 탭 전환 (AC-018) | 드로어의 인박스·태스크 선택 후 라우터 상태 확인 | 드로어가 닫히고 업무 branch가 활성이 되며 새 라우트가 스택에 추가되지 않음. `전체`가 활성으로 남지 않음 |
| 설정·로그아웃 (AC-019) | 고정 푸터 항목 선택 widget test와 셸 import 검사 | 안내만 표시되고 위치가 유지됨. 셸 코드에 인증·저장소 관련 import가 존재하지 않음 |
| 플랫폼 동일 구조 (AC-013, AC-015) | Android와 iOS 각각에서 셸 구성·드로어·배지·계층을 수동 확인하고 결과를 플랫폼별로 기록 | 두 플랫폼 모두 pass해야 완료. 애니메이션 외 구조 차이는 결함으로 판정하고 한쪽 성공을 전체 성공으로 기록하지 않음 |
| 플랫폼 전환 애니메이션 (AC-014) | 두 플랫폼에서 push/pop과 탭 전환을 수동 확인 | push/pop이 각 플랫폼 기본 전환을 따르고 탭 전환은 두 플랫폼 모두 애니메이션 없이 즉시임 |
| 토큰 이식 정확성 | `lib/theme/tokens.dart`와 디자인 v0.0.1 값 표를 비교하는 단위 테스트 또는 검토 | 색·타이포·radius·shadow 값이 디자인 표와 일치하고, 보완 항목 표의 누락 값이 모두 추가됨 |
| 색 제약 강제 | `lib/theme` 밖의 색 리터럴 검출 테스트 | `lib/` 안에서 `lib/theme/` 외 파일에 `Color(0x...)`·`Colors.*` 사용이 없음. 구현 불가 시 사유와 대체 수단을 기록 |
| 테마 적용 | `ThemeData`와 `MediTokens`가 위젯 트리에 주입되는지 확인하는 widget test | `Theme.of(context).extension<MediTokens>()`가 `null`이 아니고 하단 탭·드로어·시트 테마가 디자인 값과 일치 |
| 폰트 fallback 명시성 | `MediFonts.sans`/`mono` 값과 `pubspec.yaml` `fonts:` 선언의 일치 검사 | 자산이 없으면 family가 `null`이고, 자산이 있으면 선언된 family가 `pubspec.yaml`에 존재. 존재하지 않는 family를 선언한 상태로 통과하지 않음 |
| 기존 회귀 | `fvm flutter test` 전체 | `test/app_environment_test.dart`가 그대로 통과하고, 셸 도입으로 갱신되는 `test/mediness_app_test.dart`가 새 셸 기준으로 통과 |

이 문서 작성 시점의 shell에는 `fvm`/`flutter`/`dart`가 없어 위 명령을 하나도 실행하지 않았다.
모든 항목은 계획이며 실행 결과는 셸 구현 WORK가 기록한다. 미실행 항목을 성공으로 기록하지 않는다.

## 롤백

- 셸 구현 WORK가 실패하면 `lib/app/routing`, `lib/theme`, `lib/widgets`, `lib/features`의 신규
  파일과 `lib/app/mediness_app.dart`·`lib/main.dart`·`pubspec.yaml`의 변경을 하나의 검토 가능한
  단위로 되돌린다.
- `lib/core/app_environment.dart`와 `android/`·`ios/` 플랫폼 설정은 ARCH-001의 소유이며 되돌림
  범위에 포함하지 않는다.
- `go_router` 도입을 철회하면 `pubspec.yaml`, `pubspec.lock`과 `lib/app/routing`을 함께 되돌린다.
  `AppNavigator` 경계를 유지했다면 feature 코드는 영향을 받지 않는다.
- 토큰 이식을 되돌려도 `docs/design/v0.0.1/starter/tokens.dart` 원본은 건드리지 않는다.
- 자산 파일은 이 범위에서 추가하지 않으므로 되돌릴 대상이 없다.
- 사용자 기존 변경과 `references/mediness-app` submodule은 어떤 경우에도 건드리지 않는다.

## 승인

| 날짜 | 검토자 | 결과 | 비고 |
|---|---|---|---|
| 2026-08-03 | — | draft | 사용자 승인 전. 기술 결정은 전부 `proposed`이며 구현 근거로 사용하지 않는다 |

## 변경 기록

| 날짜 | 변경 | 작성자 |
|---|---|---|
| 2026-08-03 | SPEC-002를 만족하는 앱 셸·디자인 시스템 아키텍처 초안 작성 | documenter |
