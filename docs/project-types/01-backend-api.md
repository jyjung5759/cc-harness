# Backend REST API — Node.js + TypeScript + PostgreSQL

## 적용 난이도: ★★☆☆☆ (skeleton 재사용률 70%)

---

## CLAUDE.md 수정 내용

```markdown
## Project Overview
RESTful API 서버 — [서비스 설명]

- **Stack**: TypeScript / Node.js / Express / PostgreSQL
- **Package manager**: npm

## Essential Commands
- Install: `npm install`
- Dev: `npm run dev`           # ts-node-dev
- Test: `npm test`             # Jest + Supertest
- Build: `npm run build`
- Lint: `npm run lint`         # ESLint + Prettier
- Migrate: `npm run db:migrate`
- Seed: `npm run db:seed`

## Project Structure
src/
  routes/      - Express 라우터 (입력 검증)
  controllers/ - 요청/응답 처리
  services/    - 비즈니스 로직
  models/      - DB 모델 (Prisma schema)
  middleware/  - Auth, validation, error handler
  utils/       - 공통 유틸, 헬퍼
tests/
  unit/        - Service 단위 테스트
  integration/ - API 엔드포인트 통합 테스트

## Coding Conventions
- Indentation: 2 spaces
- Quotes: single
- Naming: camelCase (함수/변수), PascalCase (클래스/타입)
- Controller는 요청/응답만 담당, 로직은 Service로 분리
- DB 접근은 반드시 Prisma Client를 통해서
- 모든 에러는 AppError 클래스로 통일
- API 응답 형식: { success: boolean, data?: T, error?: string }

## Testing
- Framework: Jest + Supertest
- 새 엔드포인트마다 integration test 필수
- Service 단위 테스트는 DB mocking 없이 (실제 테스트 DB 사용)
```

---

## settings.json 추가 권한

```json
{
  "permissions": {
    "allow": [
      "Bash(npm run *)",
      "Bash(npx prisma *)",
      "Bash(npx ts-node *)",
      "Bash(psql * -c *)",
      "Bash(docker-compose up *)",
      "Bash(docker-compose down)"
    ],
    "ask": [
      "Bash(npm run db:migrate)",
      "Bash(npm run db:seed)"
    ]
  }
}
```

---

## 추가할 rules 파일

### `.claude/rules/api-design.md`

```markdown
# API Design Rules

## REST 원칙
- 리소스는 복수형 명사: /users, /posts
- 상태코드 기준:
  - 200 OK, 201 Created, 204 No Content
  - 400 Bad Request (클라이언트 입력 오류)
  - 401 Unauthorized (인증 없음), 403 Forbidden (권한 없음)
  - 404 Not Found, 409 Conflict, 422 Validation Error
  - 500 Internal Server Error
- Pagination: ?page=1&limit=20 (cursor 방식 선호 시 명시)

## 응답 형식
\`\`\`json
// 성공
{ "success": true, "data": { ... } }
// 에러
{ "success": false, "error": "에러 메시지", "code": "ERROR_CODE" }
\`\`\`
```

### `.claude/rules/database.md`

```markdown
# Database Rules

## 필수 원칙
- N+1 쿼리 금지 — Prisma include/select 활용
- 트랜잭션: 여러 테이블 변경 시 prisma.$transaction() 사용
- 인덱스: WHERE, ORDER BY에 자주 쓰이는 컬럼에 추가
- soft delete: deletedAt 컬럼으로 관리 (물리 삭제 지양)

## 마이그레이션
- 마이그레이션 파일 직접 편집 금지
- 컬럼 삭제는 2단계: 앱 코드 제거 → 다음 배포에서 컬럼 삭제
- 대용량 테이블 변경 시 lock 주의
```

---

## 추가할 skills

### `/migrate` — DB 마이그레이션 헬퍼

```markdown
---
name: migrate
description: Prisma 마이그레이션 생성 및 적용
allowed-tools: Bash(npx prisma *) Bash(npm run db:*)
argument-hint: <migration-name>
---

마이그레이션 이름: $ARGUMENTS

1. `npx prisma validate`로 schema 검증
2. `npx prisma migrate dev --name $ARGUMENTS` 실행
3. 생성된 SQL 파일을 사용자에게 보여주고 검토 요청
4. 이상 없으면 적용 완료 안내
```

### `/api-test` — 빠른 엔드포인트 테스트

```markdown
---
name: api-test
description: curl로 API 엔드포인트 빠른 테스트
allowed-tools: Bash(curl *)
argument-hint: <METHOD> <path> [body-json]
---

$ARGUMENTS 를 파싱해서 curl 명령어 생성 후 실행.
- BASE_URL은 http://localhost:3000 (없으면 .env에서 PORT 확인)
- 인증 토큰이 필요하면 .env의 TEST_TOKEN 사용
- 응답을 jq로 포맷해서 출력
```

### `/er-diagram` — 스키마 설명

```markdown
---
name: er-diagram
description: Prisma 스키마를 읽어 테이블 관계 설명
---

prisma/schema.prisma를 읽고:
1. 테이블 목록과 주요 필드 요약
2. 테이블 간 관계 (1:N, M:N) 설명
3. 인덱스 및 제약조건 정리
Mermaid ERD 다이어그램 코드도 생성
```

---

## 유용한 hooks

### post-edit-notify.sh 활성화할 부분

```bash
# TypeScript 타입 체크
if [[ "$FILE_PATH" == *.ts ]]; then
  ERRORS=$(npx tsc --noEmit 2>&1 | grep "error TS" | head -5)
  if [ -n "$ERRORS" ]; then
    jq -n --arg msg "TypeScript 오류:\n$ERRORS" \
      '{ hookSpecificOutput: { hookEventName: "PostToolUse", additionalContext: $msg } }'
  fi
fi

# Prisma schema 변경 시 validate
if [[ "$FILE_PATH" == *.prisma ]]; then
  RESULT=$(npx prisma validate 2>&1)
  if echo "$RESULT" | grep -q "error"; then
    jq -n --arg msg "Prisma 검증 실패:\n$RESULT" \
      '{ hookSpecificOutput: { hookEventName: "PostToolUse", additionalContext: $msg } }'
  fi
fi
```
