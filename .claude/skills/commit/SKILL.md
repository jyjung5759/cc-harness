---
name: commit
description: Conventional Commits 형식으로 git commit 생성
allowed-tools: Bash(git status) Bash(git diff *) Bash(git add *) Bash(git commit *)
argument-hint: [optional: commit message hint]
---

Conventional Commits 형식으로 staged 변경사항을 커밋합니다.

## 절차

1. `git status`와 `git diff --staged`로 변경사항 파악
2. 변경 유형 판단:
   - `feat`: 새 기능
   - `fix`: 버그 수정
   - `refactor`: 리팩토링 (기능 변화 없음)
   - `docs`: 문서만 변경
   - `chore`: 빌드/도구/설정 변경
   - `test`: 테스트 추가/수정
   - `style`: 코드 포맷팅
3. 커밋 메시지 형식: `<type>(<scope>): <subject>`
   - subject는 영어 소문자, 50자 이내, 명령형
   - 예: `feat(auth): add OAuth2 login support`
4. Breaking change가 있으면 body에 `BREAKING CHANGE:` 추가
5. `$ARGUMENTS`가 있으면 힌트로 활용

커밋을 생성하기 전에 메시지를 사용자에게 확인받으세요.
