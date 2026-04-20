# CC Harness — Claude Code Skeleton

> 다른 프로젝트에 복사해서 사용하는 Claude Code 설정 skeleton입니다.
> 프로젝트 특성에 맞게 `[REPLACE: ...]` 항목을 수정하세요.

---

## Project Overview

[REPLACE: 프로젝트 한줄 설명]

- **Stack**: [REPLACE: e.g. TypeScript / Node.js / PostgreSQL]
- **Package manager**: [REPLACE: npm / yarn / pnpm / uv / poetry]

---

## Essential Commands

```bash
# Install
[REPLACE: npm install]

# Dev
[REPLACE: npm run dev]

# Test
[REPLACE: npm test]

# Build
[REPLACE: npm run build]

# Lint / Format
[REPLACE: npm run lint]
```

---

## Project Structure

```
[REPLACE: 주요 디렉토리 설명]
src/          - Source code
tests/        - Tests
docs/         - Documentation
scripts/      - Utility scripts
```

---

## Coding Conventions

- **Indentation**: [REPLACE: 2 spaces / 4 spaces / tabs]
- **Quotes**: [REPLACE: single / double]
- **Naming**: [REPLACE: camelCase / snake_case for functions, PascalCase for classes]
- **Imports**: [REPLACE: external first, then internal, alphabetical]
- **Commits**: [REPLACE: Conventional Commits — feat/fix/refactor/docs/chore]

---

## Testing

- [REPLACE: Unit test framework — e.g. Jest / Vitest / pytest]
- 새 기능에는 반드시 테스트 추가
- PR 전 `npm test` 통과 필수

---

## Important Rules

- `.env` 파일 절대 커밋 금지
- `main`/`master` 직접 push 금지
- `rm -rf` 실행 전 반드시 확인
- [REPLACE: 프로젝트별 추가 규칙]

---

## Context Files

<!-- 큰 프로젝트에서는 아래처럼 분리된 파일을 import -->
<!-- @.claude/rules/api-design.md -->
<!-- @.claude/rules/database.md -->
<!-- @.claude/rules/security.md -->
