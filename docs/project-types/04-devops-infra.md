# DevOps / Infrastructure — Terraform + GitHub Actions

## 적용 난이도: ★★★☆☆ (skeleton 재사용률 60%)

이 유형은 **hooks와 deny 권한 강화**가 핵심입니다. 실수가 프로덕션에 직접 영향을 주기 때문입니다.

---

## CLAUDE.md 수정 내용

```markdown
## Project Overview
[서비스/팀 설명] 인프라 코드 — AWS 리소스 관리 및 CI/CD 파이프라인

- **Stack**: Terraform / GitHub Actions / AWS / Docker
- **Package manager**: 해당 없음

## Essential Commands
- Validate: `terraform validate`
- Format: `terraform fmt -recursive`
- Lint: `tflint --recursive && checkov -d .`
- Plan: `terraform plan -out=tfplan`
- Apply: `terraform apply tfplan`   # 반드시 plan 먼저
- Destroy: 수동으로만 실행 (Claude 실행 금지)
- CI 로컬 실행: `act -j <job-name>`

## Project Structure
terraform/
  environments/
    prod/          - 프로덕션 (별도 state backend)
    staging/       - 스테이징
    dev/           - 개발환경
  modules/
    networking/    - VPC, 서브넷, 보안그룹
    compute/       - EC2, ECS, Lambda
    database/      - RDS, ElastiCache
    iam/           - IAM 역할/정책
.github/
  workflows/
    plan.yml       - PR 시 terraform plan 자동 실행
    apply.yml      - main 머지 시 staging apply
    deploy.yml     - 수동 트리거로 prod apply
scripts/
  rotate-secrets.sh
  backup-state.sh

## 중요 규칙
- terraform apply는 반드시 plan 검토 후 실행
- prod 환경 변경은 staging 검증 필수 (최소 1시간)
- 시크릿은 AWS Secrets Manager / SSM Parameter Store — 코드에 절대 금지
- State 파일(*.tfstate, *.tfstate.backup) git 커밋 절대 금지
- 리소스 삭제(destroy) 및 count 감소는 무조건 사용자 확인
- IAM 정책 변경은 최소 권한 원칙 준수
```

---

## settings.json — 가장 엄격한 권한 설정

```json
{
  "permissions": {
    "allow": [
      "Bash(terraform validate)",
      "Bash(terraform fmt *)",
      "Bash(terraform plan *)",
      "Bash(terraform show *)",
      "Bash(terraform output *)",
      "Bash(terraform state list)",
      "Bash(terraform state show *)",
      "Bash(tflint *)",
      "Bash(checkov *)",
      "Bash(aws sts get-caller-identity)",
      "Bash(aws configure list)",
      "Bash(act --list)"
    ],
    "ask": [
      "Bash(terraform apply *)",
      "Bash(terraform import *)",
      "Bash(terraform state mv *)",
      "Bash(terraform state rm *)",
      "Bash(aws * create-*)",
      "Bash(aws * delete-*)",
      "Bash(aws * update-*)",
      "Bash(kubectl apply *)",
      "Bash(kubectl delete *)",
      "Bash(kubectl rollout *)"
    ],
    "deny": [
      "Bash(terraform destroy *)",
      "Bash(aws * --profile prod *)",
      "Bash(terraform state push *)"
    ]
  }
}
```

---

## .gitignore 추가 항목

```gitignore
# Terraform
*.tfstate
*.tfstate.backup
*.tfstate.lock.info
.terraform/
.terraform.lock.hcl
tfplan
*.tfplan
crash.log
override.tf
override.tf.json

# 시크릿
*.pem
*.key
secrets.auto.tfvars
*.tfvars.json
```

---

## 추가할 rules 파일

### `.claude/rules/terraform-conventions.md`

```markdown
# Terraform Conventions

## 파일 구조 (모듈별)
main.tf       - 주요 리소스
variables.tf  - 변수 선언
outputs.tf    - 출력값
versions.tf   - provider/terraform 버전 고정

## 네이밍
- 리소스: `{project}-{env}-{type}-{name}`
  예: myapp-prod-ec2-api, myapp-staging-rds-main
- 모듈 호출명: 리소스 유형_용도
  예: module "ecs_api", module "rds_primary"

## 버전 고정
- provider 버전: ~> 5.0 (minor 업데이트 허용)
- terraform 버전: >= 1.5.0, < 2.0.0
- 모듈 버전: 태그로 고정 (ref = "v1.2.0")

## 모듈화 기준
- 3개 이상 환경에서 동일한 패턴 → 모듈화
- 모듈은 단일 책임 (networking, compute, database 분리)
- 모듈 output은 필요한 것만 노출

## 변경 위험도 체크리스트
고위험 (사용자 확인 필수):
- count/for_each 감소 (리소스 삭제)
- RDS, ElastiCache 인스턴스 유형 변경
- VPC, 서브넷 CIDR 변경
- IAM 정책 권한 확대
- Security Group rules 변경
```

### `.claude/rules/secrets-handling.md`

```markdown
# Secrets Handling Rules

## 절대 금지
- 코드에 시크릿 하드코딩 (access key, password, token)
- *.tfvars 파일 git 커밋 (prod 값 포함 시)
- CloudFormation/Terraform output으로 시크릿 노출

## 올바른 방법
- AWS: Secrets Manager 또는 SSM Parameter Store
- GitHub Actions: Repository/Environment Secrets
- 로컬 개발: .env 파일 (gitignore) + 1Password CLI

## Terraform에서 시크릿 참조
\`\`\`hcl
data "aws_secretsmanager_secret_version" "db_password" {
  secret_id = "prod/myapp/db-password"
}
# output에서 sensitive = true 필수
output "db_password" {
  value     = data.aws_secretsmanager_secret_version.db_password.secret_string
  sensitive = true
}
\`\`\`

## 시크릿 노출 감지
커밋 전 gitleaks 또는 detect-secrets 실행:
\`pre-commit run detect-secrets --all-files\`
```

### `.claude/rules/change-management.md`

```markdown
# Change Management Rules

## prod 변경 프로세스
1. 변경 사항 PR 작성 (plan 결과 첨부)
2. staging 환경에 먼저 apply
3. staging에서 최소 1시간 검증
4. 팀원 리뷰 승인
5. 업무 시간 내 prod apply (긴급 제외)
6. apply 후 15분 모니터링

## 롤백 절차
- Terraform: 이전 커밋 체크아웃 후 apply
- ECS/K8s: 이전 태스크 정의로 rollback
- RDS: 스냅샷 복원 (RTO 확인 필수)

## 금지된 작업 시간
- 금요일 오후 ~ 월요일: prod 변경 금지
- 배포 중, 인시던트 중: 인프라 변경 금지
```

---

## 추가할 skills

### `/tf-plan` — plan 실행 + 위험도 분석

```markdown
---
name: tf-plan
description: terraform plan 실행 후 변경사항 요약 및 위험도 평가
allowed-tools: Bash(terraform plan *) Bash(terraform show *)
argument-hint: [environment]
---

1. `terraform plan -out=tfplan` 실행 (환경: $ARGUMENTS 또는 현재 디렉토리)
2. `terraform show -json tfplan`으로 변경사항 파싱
3. 다음 형식으로 요약:
   - 추가/변경/삭제 리소스 수
   - 삭제/대체(replaced) 리소스 목록 (⚠️ 강조)
   - 다운타임 가능성 평가
   - 고위험 변경사항 별도 표시
4. 진행 여부 확인 요청
```

### `/drift-check` — 인프라 drift 탐지

```markdown
---
name: drift-check
description: 실제 AWS 리소스와 Terraform 코드 간 drift 탐지
allowed-tools: Bash(terraform plan *) Bash(aws *)
---

1. `terraform plan -detailed-exitcode` 실행
2. exitcode 2 (drift 있음) 시 변경사항 분석
3. 코드 외부에서 변경된 리소스 목록 출력
4. drift 해결 방안 제시 (import vs 코드 수정)
```

### `/cost-est` — 비용 변화 추정

```markdown
---
name: cost-est
description: Infracost로 인프라 변경에 따른 비용 변화 추정
allowed-tools: Bash(infracost *)
---

1. `infracost diff --path=.` 실행
2. 월간 비용 변화 (+/- $X/월) 요약
3. 비용이 큰 리소스 강조
4. 비용 최적화 제안 (Reserved, Savings Plans 등)

(infracost 미설치 시: brew install infracost)
```

### `/incident` — 인시던트 대응 체크리스트

```markdown
---
name: incident
description: 인프라 인시던트 대응 체크리스트 및 진단 명령어 생성
argument-hint: <service-name>
disable-model-invocation: true
---

$ARGUMENTS 서비스 인시던트 대응:
1. 현재 상태 확인 명령어 목록 생성
   (ECS: task status, CloudWatch logs, ALB health)
2. 일반적인 원인 체크리스트
3. 롤백 명령어 (dry-run 형태로 출력, 직접 실행 안 함)
4. 에스컬레이션 기준
```

---

## 유용한 hooks

### PreToolUse — tfstate git add 차단

```bash
# guard-destructive.sh에 추가
if echo "$COMMAND" | grep -qP "git (add|commit)"; then
  TFSTATE=$(echo "$COMMAND" | grep -oP '\S+\.tfstate\S*')
  if [ -n "$TFSTATE" ]; then
    jq -n '{
      hookSpecificOutput: {
        hookEventName: "PreToolUse",
        permissionDecision: "deny",
        permissionDecisionReason: "tfstate 파일은 git에 커밋할 수 없습니다."
      }
    }'
    exit 0
  fi
fi
```

### PostToolUse — .tf 편집 시 validate + lint

```bash
if [[ "$FILE_PATH" == *.tf ]]; then
  VALIDATE=$(terraform validate 2>&1)
  LINT=$(tflint 2>&1 | head -10)
  MSG=""
  if echo "$VALIDATE" | grep -q "Error"; then
    MSG="terraform validate 실패:\n$VALIDATE\n"
  fi
  if [ -n "$LINT" ]; then
    MSG="${MSG}tflint:\n$LINT"
  fi
  if [ -n "$MSG" ]; then
    jq -n --arg msg "$MSG" \
      '{ hookSpecificOutput: { hookEventName: "PostToolUse", additionalContext: $msg } }'
  fi
fi
```
