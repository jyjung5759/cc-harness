# cc-harness

Claude Code 프로젝트 설정 skeleton — 새 프로젝트에 빠르게 Claude Code best practice를 적용하기 위한 템플릿입니다.

## 구조

```
.
├── CLAUDE.md                          # 프로젝트 지시사항 템플릿
├── .gitignore
├── .claude/
│   ├── settings.json                  # 팀 공유 권한 & 훅 설정
│   ├── settings.local.json.template   # 개인 설정 템플릿 (gitignored)
│   ├── hooks/
│   │   ├── guard-destructive.sh       # PreToolUse: 위험 명령어 차단
│   │   └── post-edit-notify.sh        # PostToolUse: 파일 편집 후 처리
│   ├── rules/
│   │   ├── security.md                # 보안 규칙 (CLAUDE.md에서 import)
│   │   └── git-workflow.md            # Git 워크플로우 규칙
│   └── skills/
│       ├── commit/                    # /commit — Conventional Commits 생성
│       ├── review/                    # /review — 코드 리뷰
│       ├── explain/                   # /explain — 코드 설명
│       └── scaffold/                  # /scaffold — 다른 프로젝트에 적용
└── docs/
    ├── setup-guide.md                 # 적용 방법 상세 가이드
    ├── hooks-guide.md                 # 훅 작성 가이드
    └── skills-guide.md                # Skills(커스텀 커맨드) 작성 가이드
```

## 새 프로젝트에 적용

### 방법 1: scaffold 커맨드 (Claude Code 내에서)
```
/scaffold /path/to/your-project
```

### 방법 2: 수동 복사
```bash
cp -r .claude /your-project/
cp CLAUDE.md /your-project/
chmod +x /your-project/.claude/hooks/*.sh
```

## 설정 후 체크리스트

- [ ] `CLAUDE.md`에서 `[REPLACE: ...]` 항목 전부 수정
- [ ] `settings.local.json.template` → `settings.local.json` 복사 후 개인화
- [ ] 프로젝트 특성에 맞게 `settings.json` permissions 조정
- [ ] `post-edit-notify.sh`에서 linter 연동 설정 (주석 참고)

## 커스텀 슬래시 커맨드

| 커맨드 | 설명 |
|---|---|
| `/commit` | Conventional Commits 형식 커밋 생성 |
| `/review [path]` | 코드 리뷰 (버그/보안/성능/가독성) |
| `/explain [target]` | 코드/개념 설명 |
| `/scaffold [path]` | 다른 프로젝트에 skeleton 적용 |

## 상세 문서

**설정 가이드**
- [설정 가이드](docs/setup-guide.md)
- [Hooks 작성 가이드](docs/hooks-guide.md)
- [Skills 작성 가이드](docs/skills-guide.md)

**프로젝트 유형별 적용 가이드**
- [개요 및 비교표](docs/project-types/overview.md)
- [Backend REST API](docs/project-types/01-backend-api.md) — Node.js + TypeScript + PostgreSQL
- [ML / Data Science](docs/project-types/02-ml-datascience.md) — Python + FastAPI + MLflow
- [Frontend](docs/project-types/03-frontend.md) — Next.js 14 + TypeScript + Tailwind
- [DevOps / Infrastructure](docs/project-types/04-devops-infra.md) — Terraform + GitHub Actions
- [모노레포](docs/project-types/05-monorepo.md) — Turborepo
