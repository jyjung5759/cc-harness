#!/bin/bash
# PreToolUse hook: 위험한 명령어 실행 전 stdin JSON에서 명령어를 읽어 차단
# Claude Code가 실행할 때 JSON payload를 stdin으로 전달함

INPUT=$(cat)
COMMAND=$(echo "$INPUT" | jq -r '.tool_input.command // ""')

# 위험 패턴 목록
DANGEROUS_PATTERNS=(
  "rm -rf /"
  "rm -rf ~"
  "> /dev/sda"
  "dd if=/dev/zero"
  "mkfs\."
  ":(){:|:&};:"
)

for pattern in "${DANGEROUS_PATTERNS[@]}"; do
  if echo "$COMMAND" | grep -qE "$pattern"; then
    jq -n \
      --arg reason "위험한 명령어가 감지되어 차단되었습니다: $pattern" \
      '{
        hookSpecificOutput: {
          hookEventName: "PreToolUse",
          permissionDecision: "deny",
          permissionDecisionReason: $reason
        }
      }'
    exit 0
  fi
done

# 허용: 아무것도 출력하지 않으면 통과
exit 0
