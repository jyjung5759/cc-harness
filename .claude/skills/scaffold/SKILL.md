---
name: scaffold
description: 새 프로젝트에 이 cc_harness skeleton을 적용
argument-hint: <target-project-path>
allowed-tools: Bash(cp *) Bash(mkdir *) Bash(ls *) Bash(cat *)
---

`$ARGUMENTS`로 지정된 프로젝트 경로에 Claude Code skeleton을 셋업합니다.

## 절차

1. 대상 경로 확인 (`$ARGUMENTS`가 없으면 현재 디렉토리)
2. 아래 파일들을 복사:
   - `CLAUDE.md` → 대상 프로젝트 루트
   - `.claude/settings.json` → 대상 `.claude/settings.json`
   - `.claude/settings.local.json.template` → 대상 `.claude/settings.local.json.template`
   - `.claude/hooks/` → 대상 `.claude/hooks/`
   - `.claude/skills/` → 대상 `.claude/skills/`
   - `.gitignore` 항목 병합 (덮어쓰지 않고 append)
3. 복사 후 사용자에게 안내:
   - `CLAUDE.md`에서 `[REPLACE: ...]` 항목 수정 필요
   - `settings.local.json.template`을 `settings.local.json`으로 복사 후 개인화
   - hook 스크립트 실행 권한 확인: `chmod +x .claude/hooks/*.sh`

소스 경로: `/Users/jyjung/prj/cc_harness`
