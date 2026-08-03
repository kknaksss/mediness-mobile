# Mediness Mobile

Mediness의 결재 문서를 모바일에서 빠르게 확인하고 처리하기 위한 Flutter 앱입니다.

## 목표

- Android와 iOS를 하나의 Flutter 코드베이스로 지원
- 결재 대기 문서 확인, 상세 열람, 승인·반려를 모바일에 최적화
- 기존 Mediness 백엔드 API를 재사용

## 현재 상태

참고 프로젝트 submodule과 문서 파이프라인을 구성했고, SPEC-001과 ARCH-001에 따라
Android/iOS Flutter 공용 기반을 구현했습니다. WORK-001은 Android Emulator 런타임 검증을
후속으로 남긴 `review` 상태입니다. 작업 시작 시
[AGENTS.md](AGENTS.md), [Context Index](context/index.md), [문서 인덱스](docs/README.md)를
순서대로 확인해 주세요.

## 참고 프로젝트

기존 Mediness 앱은 아래 submodule에서 읽기 전용 참고 자료로 사용합니다.

```text
references/mediness-app
```

참고 프로젝트는 읽기 전용으로 취급하며 직접 수정하지 않습니다.

## 디자인 핸드오프

Flutter 구현의 화면·토큰·상호작용 기준은
[`docs/design/v0.0.1/`](docs/design/v0.0.1/)에 있습니다.
정적 HTML은 디자인 레퍼런스이며 프로덕션 코드나 백엔드 계약의 정본이 아닙니다.

## 구현 문서

- [전체 문서 인덱스](docs/README.md)
- [SPEC Map](docs/spec_map.md)
- [Architecture Map](docs/architecture_map.md)
- [Design Map](docs/design_map.md)
- [WORK Map](docs/work_map.md)

submodule을 포함해 복제하려면:

```bash
git clone --recurse-submodules https://github.com/kknaksss/mediness-mobile.git
```

이미 복제했다면:

```bash
git submodule update --init --recursive
```
