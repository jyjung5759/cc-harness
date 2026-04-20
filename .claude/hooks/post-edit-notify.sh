#!/bin/bash
# PostToolUse hook: 파일 편집 후 실행
# 필요에 따라 linter 실행, 로깅 등을 추가하세요.

INPUT=$(cat)
FILE_PATH=$(echo "$INPUT" | jq -r '.tool_input.file_path // ""')

if [ -z "$FILE_PATH" ]; then
  exit 0
fi

# 예시: 편집된 파일 로그 기록 (필요시 활성화)
# echo "[$(date '+%H:%M:%S')] Edited: $FILE_PATH" >> /tmp/cc_edit.log

# 예시: TypeScript 파일 편집 시 자동 타입 체크 (프로젝트에 맞게 수정)
# if [[ "$FILE_PATH" == *.ts || "$FILE_PATH" == *.tsx ]]; then
#   npx tsc --noEmit 2>&1 | tail -5
# fi

# 예시: Python 파일 편집 시 lint
# if [[ "$FILE_PATH" == *.py ]]; then
#   ruff check "$FILE_PATH" --quiet
# fi

exit 0
