# ML / Data Science — Python + FastAPI + MLflow

## 적용 난이도: ★★★★☆ (skeleton 재사용률 40% — 가장 큰 변경)

파일 구조 자체가 다른 프로젝트와 달라서 CLAUDE.md를 거의 새로 작성해야 합니다.

---

## CLAUDE.md 수정 내용

```markdown
## Project Overview
[모델/서비스 설명] — ML 학습 파이프라인 + FastAPI 서빙

- **Stack**: Python 3.11 / FastAPI / MLflow / PostgreSQL
- **Package manager**: uv (또는 poetry)

## Essential Commands
- Install: `uv sync`
- Dev server: `uvicorn src.api.main:app --reload`
- Test: `pytest -x --tb=short`
- Lint: `ruff check . && mypy src/`
- Format: `ruff format .`
- Train: `python -m src.train --config configs/base.yaml`
- Notebook: `jupyter lab`
- MLflow UI: `mlflow ui`

## Project Structure
src/
  data/          - 데이터 로딩, 전처리, feature engineering
  models/        - 모델 정의, 아키텍처
  train.py       - 학습 루프 (MLflow tracking)
  evaluate.py    - 평가 스크립트
  api/           - FastAPI 서빙 레이어
    main.py
    schemas.py
notebooks/       - 탐색적 분석 전용 (프로덕션 코드 아님)
configs/         - Hydra / YAML 실험 설정
artifacts/       - 모델 가중치, scaler (gitignore)
mlruns/          - MLflow 실험 기록 (gitignore)
data/            - 원시/처리된 데이터 (gitignore)

## Coding Conventions
- Indentation: 4 spaces
- Type hints 필수 (mypy strict)
- 함수/변수: snake_case, 클래스: PascalCase
- 랜덤 시드 고정: SEED = 42 (configs/base.yaml에서 관리)
- notebooks/는 탐색용 — 로직 완성 후 src/로 이동
- 모든 실험은 MLflow로 파라미터/메트릭 track

## Testing
- Framework: pytest
- 데이터 전처리 함수: 단위 테스트 필수
- 모델 추론 API: integration test 필수
- 학습 루프: smoke test (작은 데이터로 1 epoch)
```

---

## settings.json 추가 권한

```json
{
  "permissions": {
    "allow": [
      "Bash(python *)",
      "Bash(pytest *)",
      "Bash(ruff *)",
      "Bash(mypy *)",
      "Bash(jupyter *)",
      "Bash(mlflow *)",
      "Bash(uvicorn *)",
      "Bash(uv *)"
    ],
    "ask": [
      "Bash(pip install *)",
      "Bash(uv add *)"
    ],
    "deny": [
      "Bash(rm -rf artifacts/)",
      "Bash(rm -rf mlruns/)",
      "Bash(rm -rf data/)"
    ]
  }
}
```

---

## .gitignore 추가 항목

```gitignore
# ML 산출물
artifacts/
mlruns/
*.pkl
*.joblib
*.h5
*.pt
*.pth
*.onnx

# 데이터
data/raw/
data/processed/
*.csv
*.parquet
*.feather

# Python
__pycache__/
*.pyc
.venv/
.mypy_cache/
.ruff_cache/

# Jupyter
.ipynb_checkpoints/
```

---

## 추가할 rules 파일

### `.claude/rules/ml-conventions.md`

```markdown
# ML Conventions

## 재현성
- 모든 랜덤 연산에 시드 고정 (numpy, torch, random 모두)
- 실험 설정은 configs/ YAML로 관리, 하드코딩 금지
- 학습에 사용한 데이터 버전/해시를 MLflow에 기록

## 실험 관리
- 실험 시작 시 mlflow.start_run() 사용
- 파라미터: mlflow.log_params(config)
- 메트릭: mlflow.log_metric(key, value, step=epoch)
- 모델: mlflow.sklearn.log_model() 또는 mlflow.pytorch.log_model()
- 직접 artifacts/ 저장 금지 — MLflow artifact store 사용

## 데이터 처리
- 원시 데이터는 절대 수정 금지 (read-only)
- 전처리 파이프라인은 sklearn Pipeline 또는 별도 클래스
- 학습/검증/테스트 split은 데이터 로딩 시점에 고정
```

### `.claude/rules/notebook-rules.md`

```markdown
# Notebook Rules

## notebooks/ 폴더 역할
- 탐색적 데이터 분석 (EDA)
- 가설 검증, 시각화
- 빠른 프로토타이핑

## 금지 사항
- notebooks/에서 완성된 로직을 그대로 사용 금지
  → src/로 리팩토링 후 테스트 작성
- 노트북에 데이터 경로 하드코딩 금지 (프로젝트 루트 기준 상대경로)
- 커밋 전 출력 셀 클리어: `jupyter nbconvert --clear-output`

## 네이밍
- 날짜_이름_설명.ipynb: 20240101_jyjung_eda-user-features.ipynb
```

---

## 추가할 skills

### `/experiment` — 새 실험 boilerplate

```markdown
---
name: experiment
description: 새 MLflow 실험 boilerplate 생성
argument-hint: <experiment-name>
---

$ARGUMENTS 이름의 새 실험 스크립트를 src/experiments/ 에 생성:
- mlflow.set_experiment("$ARGUMENTS")
- configs/ YAML 로딩
- 데이터 로딩 → 전처리 → 모델 학습 → 평가 → 로깅 구조
- 파라미터/메트릭 MLflow 자동 로깅 포함
```

### `/nb-to-script` — 노트북 → 스크립트

```markdown
---
name: nb-to-script
description: Jupyter 노트북의 로직을 src/로 리팩토링
argument-hint: <notebook-path>
---

$ARGUMENTS 노트북을 읽고:
1. 핵심 로직 파악 (데이터 처리, 모델, 평가)
2. src/ 적절한 위치에 함수/클래스로 분리
3. 타입 힌트 + docstring 추가
4. pytest 테스트 파일 생성
5. 노트북에서 src/ 함수를 import해서 사용하도록 수정
```

### `/dataset` — 데이터 통계 요약

```markdown
---
name: dataset
description: 데이터프레임 통계 요약 및 품질 체크
argument-hint: <file-path>
allowed-tools: Bash(python *)
---

$ARGUMENTS 파일을 읽고 다음을 출력:
- shape, dtypes, null 비율
- 수치형: mean/std/min/max/분포
- 범주형: unique 값 수, 최빈값
- 이상치 후보 (IQR 기준)
- 타겟 변수 분포 (불균형 여부)
```

### `/profile` — 성능 프로파일링

```markdown
---
name: profile
description: Python 코드 성능 병목 분석
argument-hint: <script-or-function>
allowed-tools: Bash(python *)
---

$ARGUMENTS 를 cProfile로 실행하고:
1. 상위 20개 느린 함수 표시
2. 병목 원인 분석
3. 최적화 방안 제안 (numpy 벡터화, 캐싱, 병렬처리 등)
```

---

## 유용한 hooks

### post-edit-notify.sh 활성화할 부분

```bash
# Python 파일 편집 시 ruff + mypy
if [[ "$FILE_PATH" == *.py ]]; then
  RUFF=$(ruff check "$FILE_PATH" 2>&1 | head -10)
  if [ -n "$RUFF" ]; then
    jq -n --arg msg "Ruff:\n$RUFF" \
      '{ hookSpecificOutput: { hookEventName: "PostToolUse", additionalContext: $msg } }'
  fi
fi
```

### PreToolUse — 데이터 파일 git add 차단

```bash
# guard-destructive.sh에 추가
DATA_EXTENSIONS=("\.csv$" "\.parquet$" "\.feather$" "\.pkl$")
STAGED_FILES=$(echo "$COMMAND" | grep -oP '(?<=git add ).*')

for ext in "${DATA_EXTENSIONS[@]}"; do
  if echo "$STAGED_FILES" | grep -qE "$ext"; then
    jq -n '{
      hookSpecificOutput: {
        hookEventName: "PreToolUse",
        permissionDecision: "deny",
        permissionDecisionReason: "데이터 파일은 git에 커밋할 수 없습니다."
      }
    }'
    exit 0
  fi
done
```
