# Mediness Mobile Handoff

## 프로젝트 배경

C레벨 사용자가 결재 문서를 데스크톱에서 잘 확인하지 않는 문제를 해결하기 위해, 휴대폰에서 문서를 확인하고 승인·반려할 수 있는 내부 앱을 만든다.

기존 백엔드는 이미 운영 중이며 이 저장소는 Flutter 기반 Android/iOS 프론트엔드만 담당한다.

## 현재까지 결정된 사항

- 모바일 앱은 Flutter 단일 코드베이스로 개발한다.
- 모바일 앱은 기존 백엔드와 별도의 저장소로 운영한다.
- 기존 풀스택 앱 `MediSolveAIDev/mediness-app`은 `references/mediness-app` submodule로 연결한다.
- submodule의 기본 추적 브랜치는 `dev`이며, 모바일 저장소에는 검증한 커밋 포인터만 반영한다.
- 참고 프로젝트 코드는 직접 수정하지 않는다.
- 초기 배포는 TestFlight 및 내부 테스트로 시작하고, 운영 배포는 Apple Business Manager와 Managed Google Play를 우선 검토한다.

## 저장소 상태

- 원격 저장소: `https://github.com/kknaksss/mediness-mobile.git`
- 로컬 기준 경로: `/Users/kknaks/git/harness_works/mediness-mobile`
- Flutter SDK가 현재 머신에 설치되어 있지 않아 Flutter scaffold는 아직 생성하지 않았다.

## 다음 세션 첫 작업

1. Flutter SDK 설치 여부와 사용할 Flutter 버전을 확정한다.
2. 저장소 루트에서 아래 형태로 Flutter 프로젝트를 생성한다.

   ```bash
   flutter create --platforms=android,ios --project-name mediness_mobile --org <확정된_조직_ID> .
   ```

3. 생성 결과의 Android `applicationId`와 iOS Bundle ID를 회사 계정 정책에 맞게 확정한다.
4. 기존 앱에서 인증 방식, API base URL, 결재 관련 endpoint와 문서 모델을 조사한다.
5. 조사 결과를 `docs/api-contract.md`에 기록하고 MVP 화면 구조를 확정한다.

## MVP 범위 초안

- 로그인 및 인증 상태 유지
- 결재 대기·완료 문서 목록
- 결재 문서 상세 및 첨부파일 열람
- 승인·반려 및 의견 입력
- 푸시 알림과 문서 딥링크
- 생체인증 또는 재인증 정책

## 확인이 필요한 결정

- Android application ID / iOS Bundle ID
- 회사 Apple Developer 및 Google Play 조직 계정
- Apple Business Manager와 Android EMM/MDM 사용 여부
- 백엔드 인증 방식과 모바일 토큰 저장 정책
- 사내망 전용 API의 외부 모바일 접근 방식
- 푸시 발송을 담당할 백엔드 endpoint 및 APNs/FCM 구성
- 첨부 문서 형식과 모바일 뷰어 정책

## Submodule 운용

참고 앱을 최초로 내려받을 때:

```bash
git submodule update --init --recursive
```

참고 기준을 최신 `dev`로 갱신할 때:

```bash
git submodule update --remote references/mediness-app
```

갱신 후에는 변경된 submodule 커밋을 검토한 다음 모바일 저장소에 포인터 변경을 커밋한다.
