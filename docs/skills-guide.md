# Skills (커스텀 슬래시 커맨드) 작성 가이드

Skills는 `.claude/skills/<name>/SKILL.md`에 정의하는 커스텀 슬래시 커맨드입니다.

## 기본 구조

```
.claude/skills/my-command/
├── SKILL.md          # 필수: 지시사항 및 메타데이터
├── reference.md      # 선택: API 문서, 참고 자료 (Claude가 필요 시 로딩)
├── examples.md       # 선택: 사용 예시
└── scripts/          # 선택: 헬퍼 스크립트
    └── helper.sh
```

## SKILL.md 구조

```markdown
---
name: my-command
description: 이 커맨드가 언제 사용되어야 하는지 설명 (자동 호출 트리거)
argument-hint: [required-arg] [optional-arg]
allowed-tools: Bash(git *) Bash(npm run *) Edit(src/**)
disable-model-invocation: false
effort: medium
---

여기에 Claude에게 전달할 지시사항을 작성합니다.
$ARGUMENTS로 사용자 입력을 받을 수 있습니다.
```

## Frontmatter 필드 참조

| 필드 | 타입 | 설명 |
|---|---|---|
| `name` | string | 커맨드명 (소문자, 하이픈만) — `/name`으로 호출 |
| `description` | string | Claude 자동 호출 조건. 명확할수록 정확하게 트리거됨 |
| `argument-hint` | string | 자동완성 힌트: `[issue-number]`, `<path> [format]` |
| `allowed-tools` | string | 이 skill에서 사전 허용할 도구 목록 (공백 구분) |
| `disable-model-invocation` | bool | `true` — 사용자만 호출 가능 (CI/CD, 배포 등 민감 작업) |
| `user-invocable` | bool | `false` — Claude만 내부적으로 사용 (배경 지식용) |
| `effort` | string | `low / medium / high / xhigh / max` |
| `context` | string | `fork` — 격리된 subagent 컨텍스트에서 실행 |
| `paths` | list | 특정 파일 패턴에서만 활성화: `["src/**/*.ts"]` |

## 변수 치환

| 변수 | 값 |
|---|---|
| `$ARGUMENTS` | 커맨드에 전달된 전체 인자 |
| `$0`, `$1`, `$2` | 공백 기준 분리된 개별 인자 |
| `${CLAUDE_SESSION_ID}` | 현재 세션 ID |
| `${CLAUDE_SKILL_DIR}` | 이 skill의 디렉토리 경로 |

## 동적 컨텍스트 주입

명령어 실행 결과를 skill 지시사항에 포함:

```markdown
---
name: pr-review
allowed-tools: Bash(gh *)
---

## 현재 PR 정보
- Diff: !`gh pr diff`
- 댓글: !`gh pr view --comments`

위 PR을 리뷰하고...
```

`` !`command` `` 구문은 skill 로딩 시 실행되어 결과로 치환됩니다.

## 실전 예시

### 1. 간단한 문서 생성 커맨드

```markdown
---
name: docgen
description: 함수나 클래스에 대한 문서 주석 생성
argument-hint: <file-path>
---

$ARGUMENTS 파일을 읽고 모든 public 함수/클래스에 JSDoc 주석을 추가하세요.
- 파라미터 타입과 설명 포함
- 반환값 설명 포함
- 예시 1개 포함
```

### 2. 배포 커맨드 (사용자만 호출)

```markdown
---
name: deploy
description: 프로덕션 배포
argument-hint: [staging|production]
disable-model-invocation: true
allowed-tools: Bash(npm run build) Bash(npm run deploy) Bash(git status)
---

$ARGUMENTS 환경에 배포합니다:
1. `git status`로 미커밋 변경사항 확인
2. `npm run build` 실행 및 성공 확인
3. 테스트 통과 확인
4. `npm run deploy:$ARGUMENTS` 실행
5. 배포 성공 여부 확인 후 결과 보고
```

### 3. 이슈 기반 브랜치 생성

```markdown
---
name: branch
description: GitHub 이슈 번호로 브랜치 생성
argument-hint: <issue-number>
allowed-tools: Bash(gh issue view *) Bash(git checkout *) Bash(git branch *)
---

## 이슈 정보
!`gh issue view $ARGUMENTS --json title,labels`

위 이슈(#$ARGUMENTS)에 맞는 브랜치를 생성하세요:
- labels에 bug가 있으면 `fix/$ARGUMENTS-<slug>` 형식
- 나머지는 `feat/$ARGUMENTS-<slug>` 형식
- slug는 이슈 제목을 소문자 하이픈으로 변환 (30자 이내)
```

## 주의사항

- Skill 파일은 Claude Code 실행 중 **즉시 반영** (재시작 불필요)
- `allowed-tools`는 해당 skill 실행 중에만 적용 — 다른 커맨드에는 영향 없음
- `disable-model-invocation: true`는 자동 트리거를 막음 — 민감한 작업에 필수
- `reference.md`, `examples.md`는 `SKILL.md`에서 명시적으로 언급해야 Claude가 로딩
