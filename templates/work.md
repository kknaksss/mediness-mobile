---
id: WORK-NNN
title: 제목
status: draft
owner: ""
created: YYYY-MM-DD
updated: YYYY-MM-DD
# 형식: "<WIKILINK:docs/spec/spec-NNN-short-name|SPEC-NNN>" (실제 파일 확인 후 치환)
covers: []
# 형식: "<WIKILINK:docs/architecture/arch-NNN-short-name|ARCH-NNN>" (실제 파일 확인 후 치환)
architecture: []
# 형식: "<WIKILINK:docs/design/design-NNN-short-name|DESIGN-NNN>" (실제 파일 확인 후 치환)
design: []
# 형식: "<WIKILINK:docs/work/work-NNN-short-name|WORK-NNN>" (실제 파일 확인 후 치환)
depends_on: []
code_paths: []
---

# WORK-NNN — 제목

> 승인된 상위 문서를 코드와 검증으로 전환하는 실행 단위다. 여러 SPEC을 하나의 WORK로
> 묶거나 하나의 SPEC을 여러 WORK로 나눌 수 있다.

## 완료 결과

이 WORK가 끝났을 때 사용자 또는 시스템에 생기는 변화를 한 문장으로 적는다.

## 연결 문서

| 종류 | ID | 이 WORK에서 다루는 범위 |
|---|---|---|
| SPEC | SPEC-NNN | |
| ARCHITECTURE | ARCH-NNN | |
| DESIGN | DESIGN-NNN | |

아키텍처나 디자인이 필요 없는 작업은 frontmatter 목록을 비우고 그 이유를 여기에 적는다.

## 범위

### 포함

-

### 제외

-

## 선행 조건과 의존성

- [ ] 연결된 SPEC이 `approved`다.
- [ ] 필요한 ARCHITECTURE가 `approved`다.
- [ ] 필요한 DESIGN이 `approved`다.
- [ ] API, 식별자, 권한, 배포 설정 등 구현 blocker가 해소되었다.
- [ ] `depends_on` WORK가 완료되었거나 병행 가능한 상태다.

## 구현 표면

| 영역/경로 | 변경 목적 | 신규/수정 | 주의사항 |
|---|---|---|---|
| | | | |

`code_paths`는 예상 경로로 시작하고 구현 후 실제 변경 범위에 맞게 갱신한다.

## 구현 계획

### Phase 1 — 제목

- [ ]

### Phase 2 — 제목

- [ ]

## 인수 및 검증 매트릭스

| SPEC/Case | 검증 대상 | 검증 방법 | 기대 결과 | 상태 |
|---|---|---|---|---|
| SPEC-NNN / AC-001 | | automated / manual | | pending |

## 검증 기록

실제로 실행한 결과만 기록한다. 실행하지 못한 항목은 이유와 필요한 환경을 남긴다.

| 날짜 | 명령 또는 절차 | 결과 | 증거/비고 |
|---|---|---|---|
| | | pass / fail / not-run | |

## 안전성 점검

- [ ] 인증과 권한 판정을 우회하지 않는다.
- [ ] 결재·반려 같은 쓰기 요청의 중복, 충돌, 오래된 버전을 처리한다.
- [ ] 비밀값, 운영 URL, signing 자료를 저장소에 추가하지 않는다.
- [ ] `references/mediness-app`을 수정하지 않는다.

## 리스크와 대응

| 리스크 | 영향 | 완화 방법 | 상태 |
|---|---|---|---|
| | | | |

## 배포와 롤백

- 배포 전 확인:
- 점진 적용 또는 feature flag:
- 롤백 절차:
- 데이터 복구 고려사항:

## Blocker와 후속 작업

| 항목 | 유형 | 해소 조건 | 후속 WORK |
|---|---|---|---|
| | blocker / follow-up | | |

## 핸드오프

- 현재 상태:
- 완료한 내용:
- 남은 작업:
- 다음 시작점:
- 주의사항:

## 변경 기록

| 날짜 | 변경 | 작성자 |
|---|---|---|
| | | |
