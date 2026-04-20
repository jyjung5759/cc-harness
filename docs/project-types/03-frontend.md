# Frontend — Next.js 14 + TypeScript + Tailwind CSS

## 적용 난이도: ★★☆☆☆ (skeleton 재사용률 65%)

---

## CLAUDE.md 수정 내용

```markdown
## Project Overview
[서비스 설명] — Next.js App Router 기반 웹 프론트엔드

- **Stack**: TypeScript / Next.js 14 / Tailwind CSS / shadcn/ui
- **Package manager**: pnpm

## Essential Commands
- Install: `pnpm install`
- Dev: `pnpm dev`               # localhost:3000
- Build: `pnpm build`
- Test: `pnpm test`             # Vitest + Testing Library
- E2E: `pnpm test:e2e`          # Playwright
- Lint: `pnpm lint`             # ESLint + Prettier
- Storybook: `pnpm storybook`   # localhost:6006

## Project Structure
app/
  (auth)/          - Route group: 인증 필요 페이지
  (public)/        - Route group: 공개 페이지
  api/             - API Routes
  layout.tsx       - Root layout
components/
  ui/              - 원자 컴포넌트 (shadcn/ui 기반)
  features/        - 도메인별 복합 컴포넌트
lib/
  api/             - API 클라이언트 (fetch wrapper)
  utils.ts         - 공통 유틸
hooks/             - 커스텀 React hooks
stores/            - Zustand 전역 상태
types/             - 공유 TypeScript 타입

## Coding Conventions
- Indentation: 2 spaces
- Quotes: double (JSX 속성), single (JS)
- 컴포넌트 파일명: PascalCase.tsx
- 훅 파일명: use-kebab-case.ts
- Server Component 기본값 — 'use client'는 최소화
- Tailwind 클래스: tailwind-merge + clsx로 조합
- 절대 import: @/components, @/lib, @/hooks, @/stores

## Testing
- 단위 테스트: Vitest + React Testing Library
- E2E: Playwright (주요 사용자 플로우)
- 컴포넌트 Story: Storybook (복잡한 UI 컴포넌트)
- 접근성 테스트: @axe-core/playwright
```

---

## settings.json 추가 권한

```json
{
  "permissions": {
    "allow": [
      "Bash(pnpm *)",
      "Bash(npx playwright *)",
      "Bash(npx storybook *)",
      "Bash(npx shadcn *)"
    ],
    "ask": [
      "Bash(pnpm add *)",
      "Bash(pnpm install *)"
    ]
  }
}
```

---

## 추가할 rules 파일

### `.claude/rules/component-design.md`

```markdown
# Component Design Rules

## Server vs Client 컴포넌트 판단

Server Component를 사용하는 경우:
- DB/API 직접 조회
- 민감한 데이터 (API 키 등)
- 인터랙션 없는 정적 UI

'use client' 가 필요한 경우:
- useState, useEffect 사용
- 브라우저 API (window, localStorage)
- 이벤트 핸들러 (onClick, onChange)
- 외부 클라이언트 라이브러리

## 컴포넌트 설계
- props는 최소한으로 — 너무 많으면 분리 신호
- children prop 적극 활용 (컴포지션 패턴)
- 도메인 로직은 커스텀 hook으로 분리
- 순수 UI 컴포넌트는 components/ui/, 도메인 포함은 components/features/

## 상태 관리
- 로컬 상태: useState
- 서버 상태: React Query / SWR
- 전역 클라이언트 상태: Zustand (최소화)
- URL 상태: useSearchParams (필터, 페이지네이션)
```

### `.claude/rules/accessibility.md`

```markdown
# Accessibility (a11y) Rules

## 필수 항목
- 모든 이미지에 alt 속성 (장식용은 alt="")
- 버튼/링크에 의미있는 텍스트 (icon-only는 aria-label 추가)
- 폼 입력에 label 연결 (htmlFor ↔ id)
- 색상으로만 정보 전달 금지 (아이콘/텍스트 병행)
- 키보드 내비게이션 가능 여부 확인

## 시맨틱 HTML
- nav, main, aside, footer, section, article 활용
- 제목 계층 (h1 → h2 → h3) 순서 준수
- div/span 남용 금지

## 동적 콘텐츠
- 로딩 상태: aria-busy, aria-live
- 모달: focus trap, aria-modal, Escape 닫기
- 에러 메시지: role="alert"
```

### `.claude/rules/performance.md`

```markdown
# Frontend Performance Rules

## 번들 크기
- 라이브러리 추가 전 번들 영향 확인 (bundlephobia.com)
- 대형 라이브러리는 dynamic import: `next/dynamic`
- 아이콘: 전체 패키지 import 금지, 개별 import만

## 이미지
- next/image 사용 필수 (자동 최적화)
- LCP 대상 이미지에 priority 속성 추가
- width/height 명시 (레이아웃 시프트 방지)

## React 최적화
- React.memo: props 변경이 잦지 않고 렌더 비용이 클 때만
- useMemo/useCallback: 측정 후 필요 시 적용 (과도한 사용 금지)
- key prop: index 사용 금지 (리스트가 변경될 경우)

## Core Web Vitals 목표
- LCP < 2.5s
- CLS < 0.1
- FID < 100ms (INP < 200ms)
```

---

## 추가할 skills

### `/component` — 컴포넌트 boilerplate

```markdown
---
name: component
description: React 컴포넌트 파일 생성 (Story + test 포함)
argument-hint: <ComponentName> [ui|feature]
---

$ARGUMENTS 를 파싱 (컴포넌트명, 유형).
유형이 ui면 components/ui/, feature면 components/features/ 에 생성.

생성 파일:
1. ComponentName.tsx — 컴포넌트 본체 (TypeScript props interface 포함)
2. ComponentName.stories.tsx — Storybook Story (Default, 주요 변형)
3. ComponentName.test.tsx — Vitest 테스트 (render, 기본 인터랙션)
```

### `/page` — Next.js 페이지 boilerplate

```markdown
---
name: page
description: Next.js App Router page boilerplate 생성
argument-hint: <route-path>
---

app/$ARGUMENTS/ 디렉토리에 생성:
1. page.tsx — 페이지 컴포넌트 + generateMetadata
2. loading.tsx — Suspense fallback skeleton
3. error.tsx — Error boundary
타입에 따라 서버 컴포넌트(기본) 또는 클라이언트 컴포넌트 선택.
```

### `/a11y-check` — 접근성 리뷰

```markdown
---
name: a11y-check
description: 컴포넌트/페이지 접근성 이슈 리뷰
argument-hint: [file-path]
---

$ARGUMENTS 파일(미지정 시 최근 편집 파일)을 분석:
1. 시맨틱 HTML 사용 여부
2. aria 속성 누락 체크
3. 키보드 접근성
4. 색상 대비 관련 주의사항
각 이슈를 [WCAG 기준] 설명 형식으로 리포트
```

### `/bundle-check` — 번들 분석

```markdown
---
name: bundle-check
description: 번들 크기 분석 및 최적화 제안
allowed-tools: Bash(pnpm build) Bash(pnpm *analyze*)
---

1. `ANALYZE=true pnpm build` 실행 (next-bundle-analyzer 필요)
2. 큰 모듈 식별 (>50kb)
3. dynamic import 가능한 항목 제안
4. 중복 패키지 탐지
```

---

## 유용한 hooks

### post-edit-notify.sh 활성화할 부분

```bash
# TSX 편집 시 타입 체크
if [[ "$FILE_PATH" == *.tsx || "$FILE_PATH" == *.ts ]]; then
  ERRORS=$(npx tsc --noEmit 2>&1 | grep "error TS" | head -5)
  if [ -n "$ERRORS" ]; then
    jq -n --arg msg "TypeScript 오류:\n$ERRORS" \
      '{ hookSpecificOutput: { hookEventName: "PostToolUse", additionalContext: $msg } }'
  fi
fi
```

### console.log 커밋 방지 (guard-destructive.sh 추가)

```bash
if echo "$COMMAND" | grep -qP "git (add|commit)"; then
  CONSOLE_LOG=$(git diff --cached | grep "^\+" | grep "console\.log" | head -3)
  if [ -n "$CONSOLE_LOG" ]; then
    jq -n --arg msg "console.log가 staged 파일에 포함되어 있습니다:\n$CONSOLE_LOG" \
      '{
        hookSpecificOutput: {
          hookEventName: "PreToolUse",
          permissionDecision: "deny",
          permissionDecisionReason: $msg
        }
      }'
    exit 0
  fi
fi
```
