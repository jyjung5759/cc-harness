# 모노레포 — Turborepo (Next.js + Node.js API)

## 적용 난이도: ★★☆☆☆ (skeleton 재사용률 80% — CLAUDE.md 계층화가 핵심)

단일 skeleton을 루트에 두고 각 패키지에 CLAUDE.md를 추가하는 **계층 구조**로 운용합니다.

---

## 전체 디렉토리 구조

```
monorepo/
├── CLAUDE.md                    ← 전체 공통 규칙
├── CLAUDE.local.md              ← 개인 override (gitignore)
├── .gitignore
├── .claude/
│   ├── settings.json            ← 팀 공유 권한 (모노레포 전체)
│   ├── rules/
│   │   ├── shared-conventions.md
│   │   └── release-process.md
│   └── skills/
│       ├── commit/              ← 루트 커밋용 (Changesets 연동)
│       ├── affected/            ← 변경된 패키지 탐지
│       ├── workspace/           ← 패키지 의존성 분석
│       └── release/             ← Changesets 릴리즈
├── apps/
│   ├── web/
│   │   └── CLAUDE.md            ← Next.js 앱 전용 규칙 (루트 import)
│   └── api/
│       └── CLAUDE.md            ← API 전용 규칙 (루트 import)
└── packages/
    ├── ui/
    │   └── CLAUDE.md            ← UI 패키지 전용
    ├── config/                  ← ESLint, TypeScript 공유 설정
    └── types/                   ← 공유 타입
```

---

## CLAUDE.md 계층 구조 설계

### 루트 `CLAUDE.md` — 전체 공통 규칙

```markdown
## Project Overview
[서비스 설명] — Turborepo 기반 모노레포
- apps/web: Next.js 14 프론트엔드
- apps/api: Node.js REST API
- packages/ui: 공유 UI 컴포넌트
- packages/types: 공유 TypeScript 타입

- **Stack**: TypeScript / Node.js 20
- **Package manager**: pnpm (workspaces)

## Essential Commands
- Install: `pnpm install`
- Dev (전체): `pnpm dev`
- Build (전체): `pnpm build`
- Test (전체): `pnpm test`
- Lint (전체): `pnpm lint`
- 특정 패키지만: `pnpm --filter @myapp/web dev`

## Turborepo
- Task 의존성: turbo.json에서 관리
- 캐시: `.turbo/` (gitignore)
- Remote cache: Vercel Remote Cache 연동

## 공통 Coding Conventions
- 모든 패키지: TypeScript strict mode
- 공유 타입은 packages/types에서만 정의
- 패키지 간 직접 상대경로 import 금지 (@myapp/types 같은 패키지명 사용)
- 버전 관리: Changesets (수동 npm version 금지)
```

### `apps/web/CLAUDE.md` — Next.js 앱 전용

```markdown
@../../CLAUDE.md

## Web App 추가 규칙
- Server Component 기본, 'use client' 최소화
- 패키지 추가 시 번들 크기 검토 (bundlephobia)
- API 호출: @myapp/api-client 패키지 사용 (직접 fetch 금지)

## 명령어
- Dev: `pnpm --filter @myapp/web dev`
- Build: `pnpm --filter @myapp/web build`
```

### `apps/api/CLAUDE.md` — API 전용

```markdown
@../../CLAUDE.md

## API 추가 규칙
- Controller → Service → Repository 레이어 분리
- 타입은 packages/types에서 import
- 응답 형식: { success, data, error } 통일

## 명령어
- Dev: `pnpm --filter @myapp/api dev`
- Test: `pnpm --filter @myapp/api test`
- Migrate: `pnpm --filter @myapp/api db:migrate`
```

---

## settings.json 추가 권한

```json
{
  "permissions": {
    "allow": [
      "Bash(pnpm *)",
      "Bash(turbo *)",
      "Bash(npx changeset *)"
    ],
    "ask": [
      "Bash(pnpm add *)",
      "Bash(npx changeset version)"
    ]
  }
}
```

---

## 추가할 rules 파일

### `.claude/rules/shared-conventions.md`

```markdown
# 모노레포 공유 규칙

## 패키지 의존성 원칙
- apps/는 packages/를 참조할 수 있음
- packages/는 다른 packages/ 참조 최소화 (순환 금지)
- apps/ 간 직접 참조 금지 (공유 로직은 packages/로)

## 패키지 추가 기준
- 2개 이상의 앱에서 동일한 코드 사용 → packages/ 이동
- UI 컴포넌트 공유: packages/ui
- 타입 공유: packages/types
- 유틸리티 공유: packages/utils

## 버전 관리
- 모든 버전 변경은 Changesets로 관리
- packages/ 변경 시 changeset 파일 생성 필수
- apps/는 versioning 없음 (배포 단위로 관리)

## TypeScript 경로 설정
- 각 패키지의 tsconfig.json은 packages/config/tsconfig.base.json extends
- paths alias는 루트 tsconfig.json에서 통합 관리
```

### `.claude/rules/release-process.md`

```markdown
# 릴리즈 프로세스

## Changesets 사용법
\`\`\`bash
# 변경사항 기록 (PR 작성 시)
npx changeset add
# → patch/minor/major 선택
# → 변경 내용 설명 작성

# 버전 범프 (릴리즈 PR)
npx changeset version
# → 각 패키지 version 업데이트 + CHANGELOG 생성

# 배포 후 git 태그
npx changeset tag
\`\`\`

## 릴리즈 유형 기준
- patch: 버그 수정, 내부 리팩토링
- minor: 새 기능 (하위 호환)
- major: Breaking change

## CI 자동화
- PR: changeset 파일 존재 여부 체크
- main 머지: changeset version 자동 실행 → 릴리즈 PR 생성
- 릴리즈 PR 머지: 자동 publish + 태그
```

---

## 추가할 skills

### `/affected` — 변경 영향 분석

```markdown
---
name: affected
description: 현재 변경사항이 영향을 주는 패키지 탐지
allowed-tools: Bash(turbo *) Bash(pnpm *)
---

1. `turbo run build --dry=json --filter=[HEAD^1]` 실행
2. 변경된 패키지와 의존 패키지 목록 출력
3. 영향 범위 시각화 (텍스트 트리 형태)
4. 테스트해야 할 패키지 목록 제시
```

### `/workspace` — 패키지 의존성 분석

```markdown
---
name: workspace
description: 패키지 간 의존성 그래프 분석
allowed-tools: Bash(pnpm *) Bash(turbo *)
---

1. `pnpm list --json -r` 로 전체 의존성 파악
2. 패키지 간 의존 관계를 텍스트 트리로 표현
3. 순환 의존성 탐지
4. 가장 많이 참조되는 패키지 표시
```

### `/release` — Changesets 릴리즈

```markdown
---
name: release
description: Changesets로 릴리즈 준비 (버전 범프 + 체인지로그)
allowed-tools: Bash(npx changeset *) Bash(git *)
argument-hint: [patch|minor|major]
---

1. `git diff --name-only HEAD~1` 로 변경된 패키지 확인
2. 각 패키지별 변경 유형 분류
3. `npx changeset add` 안내 (수동 실행 유도)
   - 변경 유형: $ARGUMENTS (미지정 시 자동 판단)
   - 변경 내용 설명 초안 제공
4. changeset 파일 생성 확인 후 커밋 안내
```

### `/sync-types` — 공유 타입 업데이트

```markdown
---
name: sync-types
description: packages/types 변경 후 영향받는 패키지에 타입 적용
---

1. packages/types의 최근 변경사항 파악
2. 영향받는 apps/와 packages/ 탐지
3. 각 파일에서 타입 불일치 찾아 수정 제안
4. TypeScript 컴파일 오류 확인
```

---

## 유용한 hooks

### PostToolUse — packages/types 편집 시 전체 타입 체크

```bash
if [[ "$FILE_PATH" == *"packages/types"* ]]; then
  ERRORS=$(pnpm tsc --noEmit 2>&1 | grep "error TS" | head -10)
  if [ -n "$ERRORS" ]; then
    jq -n --arg msg "packages/types 변경으로 인한 타입 오류:\n$ERRORS" \
      '{ hookSpecificOutput: { hookEventName: "PostToolUse", additionalContext: $msg } }'
  fi
fi
```

### PreToolUse — 패키지 간 상대경로 import 차단

```bash
# apps/ → apps/ 상대경로 import 감지
if [[ "$FILE_PATH" == *"apps/"* ]]; then
  CONTENT=$(echo "$INPUT" | jq -r '.tool_input.new_string // ""')
  if echo "$CONTENT" | grep -qP "from ['\"]\.\.\/\.\.\/(apps|packages)\/\w+\/(?!@)"; then
    jq -n '{
      hookSpecificOutput: {
        hookEventName: "PreToolUse",
        permissionDecision: "deny",
        permissionDecisionReason: "패키지 간 상대경로 import 금지. 패키지명(@myapp/xxx)을 사용하세요."
      }
    }'
    exit 0
  fi
fi
```
