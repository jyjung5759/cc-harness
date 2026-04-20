# 프로젝트 유형별 skeleton 적용 가이드

cc-harness skeleton을 다양한 프로젝트에 적용할 때 무엇을 바꾸고 무엇을 그대로 쓸 수 있는지 정리합니다.

## 프로젝트 유형 목록

| # | 유형 | 문서 |
|---|---|---|
| 1 | Backend REST API (Node.js + TypeScript + PostgreSQL) | [01-backend-api.md](01-backend-api.md) |
| 2 | ML / Data Science (Python + FastAPI + MLflow) | [02-ml-datascience.md](02-ml-datascience.md) |
| 3 | Frontend (Next.js 14 + TypeScript + Tailwind) | [03-frontend.md](03-frontend.md) |
| 4 | DevOps / Infrastructure (Terraform + GitHub Actions) | [04-devops-infra.md](04-devops-infra.md) |
| 5 | 모노레포 (Turborepo) | [05-monorepo.md](05-monorepo.md) |

---

## 비교표

| 항목 | Backend API | ML/DS | Frontend | DevOps | Monorepo |
|---|:---:|:---:|:---:|:---:|:---:|
| CLAUDE.md 변경량 | 중 | **대** | 중 | 중 | 소+계층화 |
| permissions 강도 | 중 | 약 | 약 | **강** | 중 |
| hooks 중요도 | 중 | 중 | 중 | **핵심** | 중 |
| rules 추가 수 | 3개 | 3개 | 3개 | 3개 | 2개+앱별 |
| skills 신규 | 4개 | 4개 | 4개 | 4개 | 4개 |
| **skeleton 재사용률** | 70% | 40% | 65% | 60% | 80% |

---

## skeleton의 공통 불변 요소

모든 프로젝트에서 수정 없이 그대로 사용 가능한 부분입니다.

```
✅ .gitignore 기본 항목 (OS, 에디터, 빌드 산출물)
✅ guard-destructive.sh — rm -rf 등 위험 명령어 차단
✅ settings.json — git 관련 allow/ask 구조
✅ /commit skill — Conventional Commits
✅ /review skill — 버그/보안/성능/가독성 리뷰
✅ /explain skill — 코드 설명
✅ rules/security.md — 입력 검증, 시크릿 관리 기본 원칙
✅ rules/git-workflow.md — 브랜치 전략, 커밋 규칙
✅ CLAUDE.md Important Rules 섹션 (.env 커밋 금지 등)
```

---

## 프로젝트마다 반드시 수정해야 하는 부분

```
🔧 CLAUDE.md
   - Essential Commands (패키지 매니저, 빌드/테스트 명령어)
   - Project Structure (디렉토리 설명)
   - Coding Conventions (언어별 스타일)
   - Stack 정보 ([REPLACE: ...] 항목 전부)

🔧 settings.json
   - allow: 언어/도구별 명령어 추가 (npm, python, terraform 등)
   - deny: 도메인 특성에 맞는 위험 명령어 추가

🔧 .claude/hooks/post-edit-notify.sh
   - 언어에 맞는 linter/type-checker 연동 (주석 활성화)
```

---

## 적용 절차 요약

```bash
# 1. scaffold 커맨드로 복사
/scaffold /path/to/new-project

# 2. CLAUDE.md 수정
#    [REPLACE: ...] 항목을 모두 채운다

# 3. 프로젝트 유형 문서에서 추가 항목 복사
#    settings.json 권한 추가
#    rules/ 파일 추가
#    skills/ 추가

# 4. post-edit-notify.sh 에서 linter 주석 활성화

# 5. 실행 권한 확인
chmod +x .claude/hooks/*.sh
```
