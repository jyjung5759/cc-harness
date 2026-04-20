# Git Workflow Rules

<!-- CLAUDE.md에서 @.claude/rules/git-workflow.md 로 import -->

## 브랜치 전략

- `main` / `master`: 프로덕션 코드만
- `feat/<issue>-<short-desc>`: 기능 개발
- `fix/<issue>-<short-desc>`: 버그 수정
- `chore/<desc>`: 설정/도구 변경

## 커밋 규칙

- Conventional Commits 형식 준수
- 커밋 단위: 하나의 논리적 변경
- WIP 커밋은 squash 후 push

## PR/MR

- main 직접 push 금지
- 셀프 리뷰 후 PR 생성
- PR 제목도 Conventional Commits 형식

## 금지 사항

- `git push --force` (force-with-lease는 허용)
- `--no-verify` 플래그 (hook 우회 금지)
- merge commit to main without PR
