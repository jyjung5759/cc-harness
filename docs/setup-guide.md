# CC Harness — Setup Guide

## 새 프로젝트에 적용하기

### 방법 1: `/scaffold` 커맨드 사용 (권장)

```
/scaffold /path/to/your-project
```

### 방법 2: 수동 복사

```bash
cp -r /Users/jyjung/prj/cc_harness/.claude /your-project/
cp /Users/jyjung/prj/cc_harness/CLAUDE.md /your-project/
cp /Users/jyjung/prj/cc_harness/.gitignore /your-project/  # 병합 필요

chmod +x /your-project/.claude/hooks/*.sh
```

### 방법 3: Git으로 관리

```bash
# cc_harness를 git subtree로 추가
git subtree add --prefix=.cc-skeleton \
  https://github.com/your/cc-harness main --squash
```

---

## 설정 후 체크리스트

- [ ] `CLAUDE.md`에서 `[REPLACE: ...]` 항목 전부 수정
- [ ] `.claude/settings.local.json.template` → `.claude/settings.local.json` 복사 후 개인화
- [ ] hook 스크립트 실행 권한: `chmod +x .claude/hooks/*.sh`
- [ ] 프로젝트 특성에 맞는 permissions allow/deny 조정
- [ ] 필요 없는 skills 삭제, 프로젝트 전용 skills 추가
- [ ] `.gitignore`에 `CLAUDE.local.md`, `.claude/settings.local.json` 포함 확인

---

## 파일별 역할

| 파일/디렉토리 | 역할 | git 포함 |
|---|---|---|
| `CLAUDE.md` | 프로젝트 전체 CC 지시사항 | ✅ |
| `CLAUDE.local.md` | 개인 override (팀원과 공유 안함) | ❌ |
| `.claude/settings.json` | 팀 공유 권한/훅 설정 | ✅ |
| `.claude/settings.local.json` | 개인 권한/설정 override | ❌ |
| `.claude/rules/*.md` | 분리된 규칙 파일 | ✅ |
| `.claude/skills/*/SKILL.md` | 커스텀 슬래시 커맨드 | ✅ |
| `.claude/hooks/*.sh` | 자동화 훅 스크립트 | ✅ |

---

## 커스텀 Skills 추가

```bash
mkdir -p .claude/skills/my-command
cat > .claude/skills/my-command/SKILL.md << 'EOF'
---
name: my-command
description: 이 커맨드가 하는 일
argument-hint: [optional-arg]
---

Claude에게 전달되는 지시사항...
EOF
```

호출: `/my-command [arg]`

---

## Hooks 커스터마이징

`settings.json`의 hooks 섹션에서 이벤트별 스크립트를 지정합니다.

**사용 가능한 이벤트**:
- `PreToolUse` — 도구 실행 전 (차단 가능)
- `PostToolUse` — 도구 실행 후 (linting 등)
- `UserPromptSubmit` — 프롬프트 제출 시
- `Stop` — Claude 응답 완료 시
- `SessionStart` / `SessionEnd`

Hook 스크립트는 stdin으로 JSON을 받아 처리합니다:
```bash
INPUT=$(cat)
TOOL=$(echo "$INPUT" | jq -r '.tool_name')
```
