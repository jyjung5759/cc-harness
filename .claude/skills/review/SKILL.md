---
name: review
description: 코드 리뷰 수행 — 버그, 보안, 성능, 가독성 관점
argument-hint: [file or directory path]
---

`$ARGUMENTS`로 지정된 파일/디렉토리를 코드 리뷰합니다. 미지정 시 최근 변경 파일 대상.

## 리뷰 관점 (우선순위 순)

### 1. 버그 & 정확성
- 로직 오류, 엣지 케이스 누락
- 에러 처리 미흡, unhandled promise/exception
- 타입 불일치, null/undefined 처리

### 2. 보안
- 입력 검증 누락 (SQL injection, XSS, command injection)
- 하드코딩된 시크릿, 민감 정보 노출
- 인증/인가 누락

### 3. 성능
- 불필요한 루프/중복 연산
- N+1 쿼리 패턴
- 메모리 누수 가능성

### 4. 가독성 & 유지보수
- 복잡도가 높은 함수 (단일 책임 원칙)
- 불명확한 변수/함수명
- 중복 코드

## 출력 형식

각 이슈를 다음 형식으로 리포트:
```
[SEVERITY] file:line — 설명
  현재: <code>
  제안: <code>  (있는 경우)
```
SEVERITY: 🔴 Critical / 🟡 Warning / 🔵 Suggestion
