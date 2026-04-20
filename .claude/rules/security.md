# Security Rules

<!-- CLAUDE.md에서 @.claude/rules/security.md 로 import -->

## 필수 보안 규칙

- 사용자 입력은 항상 검증 후 사용 (SQL, shell, HTML 모두)
- 비밀번호, API 키, 토큰은 코드/로그에 절대 포함 금지
- `eval()`, `exec()` 사용 시 반드시 사용자에게 확인
- SQL은 파라미터화 쿼리 사용 (문자열 연결 금지)
- 외부 라이브러리 추가 시 출처와 버전 명시

## 인증/인가

- 인증 로직 변경 시 반드시 테스트 케이스 동반
- JWT/세션 토큰은 httpOnly 쿠키 또는 메모리에만 저장
- CORS 설정은 와일드카드(`*`) 금지

## 파일/경로

- 사용자 제공 파일 경로는 path traversal 검증 필수
- 임시 파일은 `/tmp` 사용, 작업 후 삭제
