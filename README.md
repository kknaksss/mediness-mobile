# Mediness Mobile

Mediness의 결재 문서를 모바일에서 빠르게 확인하고 처리하기 위한 Flutter 앱입니다.

## 목표

- Android와 iOS를 하나의 Flutter 코드베이스로 지원
- 결재 대기 문서 확인, 상세 열람, 승인·반려를 모바일에 최적화
- 기존 Mediness 백엔드 API를 재사용
- 사내 배포(TestFlight, Apple Business Manager, Managed Google Play)를 전제로 구성

## 현재 상태

저장소와 참고 프로젝트 submodule만 초기화된 상태입니다. 다음 세션에서는 [HANDOFF.md](HANDOFF.md)를 먼저 확인해 주세요.

## 참고 프로젝트

기존 Mediness 앱은 아래 submodule에서 읽기 전용 참고 자료로 사용합니다.

```text
references/mediness-app
```

submodule을 포함해 복제하려면:

```bash
git clone --recurse-submodules https://github.com/kknaksss/mediness-mobile.git
```

이미 복제했다면:

```bash
git submodule update --init --recursive
```
