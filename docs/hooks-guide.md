# Hooks 작성 가이드

Claude Code hooks는 특정 이벤트 발생 시 자동으로 실행되는 셸 스크립트입니다.

## 이벤트 종류

| 이벤트 | 시점 | 주요 용도 |
|---|---|---|
| `PreToolUse` | 도구 실행 직전 | 명령어 차단, 입력 검증 |
| `PostToolUse` | 도구 실행 직후 | Linting, 로깅, 알림 |
| `UserPromptSubmit` | 프롬프트 제출 시 | 컨텍스트 주입, 입력 필터링 |
| `Stop` | Claude 응답 완료 시 | 요약, 후처리 |
| `SessionStart` | 세션 시작 시 | 환경 초기화, 컨텍스트 로딩 |
| `SessionEnd` | 세션 종료 시 | 정리, 리포트 생성 |

## settings.json 설정 방법

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Bash",
        "hooks": [
          {
            "type": "command",
            "command": ".claude/hooks/my-hook.sh",
            "timeout": 30
          }
        ]
      }
    ],
    "PostToolUse": [
      {
        "matcher": "Edit|Write",
        "hooks": [{ "type": "command", "command": ".claude/hooks/post-edit.sh" }]
      }
    ]
  }
}
```

### matcher 패턴

- `"Bash"` — Bash 도구에만 적용
- `"Edit|Write"` — Edit 또는 Write 도구
- `"*"` 또는 생략 — 모든 도구
- 정규식 사용 가능: `"^mcp__"`, `"Notebook.*"`

## Hook 스크립트 구조

Hook 스크립트는 **stdin으로 JSON payload**를 받습니다.

```bash
#!/bin/bash
INPUT=$(cat)

# 도구 이름
TOOL=$(echo "$INPUT" | jq -r '.tool_name')

# 도구 입력값 (Bash의 경우 command, Edit의 경우 file_path)
COMMAND=$(echo "$INPUT" | jq -r '.tool_input.command // ""')
FILE=$(echo "$INPUT" | jq -r '.tool_input.file_path // ""')
```

### PreToolUse — 차단 방법

```bash
# 차단: deny 응답 출력
jq -n \
  --arg reason "차단 이유" \
  '{
    hookSpecificOutput: {
      hookEventName: "PreToolUse",
      permissionDecision: "deny",
      permissionDecisionReason: $reason
    }
  }'
exit 0

# 허용: 아무것도 출력하지 않고 exit 0
exit 0
```

### PostToolUse — 피드백 제공

```bash
# Claude에게 메시지 전달 (응답에 반영됨)
jq -n \
  --arg msg "lint 경고 3개 발견됨: ..." \
  '{
    hookSpecificOutput: {
      hookEventName: "PostToolUse",
      additionalContext: $msg
    }
  }'
```

## 실전 예시

### TypeScript 파일 편집 시 타입 체크

```bash
#!/bin/bash
INPUT=$(cat)
FILE=$(echo "$INPUT" | jq -r '.tool_input.file_path // ""')

if [[ "$FILE" == *.ts || "$FILE" == *.tsx ]]; then
  ERRORS=$(npx tsc --noEmit 2>&1 | grep "error TS" | head -5)
  if [ -n "$ERRORS" ]; then
    jq -n --arg msg "TypeScript 오류:\n$ERRORS" \
      '{ hookSpecificOutput: { hookEventName: "PostToolUse", additionalContext: $msg } }'
  fi
fi
exit 0
```

### Python 파일 편집 시 ruff lint

```bash
#!/bin/bash
INPUT=$(cat)
FILE=$(echo "$INPUT" | jq -r '.tool_input.file_path // ""')

if [[ "$FILE" == *.py ]]; then
  RESULT=$(ruff check "$FILE" 2>&1)
  if [ -n "$RESULT" ]; then
    jq -n --arg msg "$RESULT" \
      '{ hookSpecificOutput: { hookEventName: "PostToolUse", additionalContext: $msg } }'
  fi
fi
exit 0
```

### 특정 파일 편집 차단

```bash
#!/bin/bash
INPUT=$(cat)
FILE=$(echo "$INPUT" | jq -r '.tool_input.file_path // ""')

if [[ "$FILE" == *".env"* ]]; then
  jq -n '{ hookSpecificOutput: {
    hookEventName: "PreToolUse",
    permissionDecision: "deny",
    permissionDecisionReason: ".env 파일 직접 편집 금지"
  }}'
  exit 0
fi
exit 0
```

## 주의사항

- 스크립트에 실행 권한 필요: `chmod +x .claude/hooks/*.sh`
- `jq` 설치 필요: `brew install jq` (macOS)
- timeout 기본값: 60초 (settings.json에서 조정 가능)
- 훅 스크립트 오류(non-zero exit)는 도구 실행을 차단하지 않음 — 명시적으로 deny를 출력해야 함
