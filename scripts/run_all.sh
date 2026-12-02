#!/usr/bin/env bash
set -euo pipefail

project_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$project_dir"

if [[ -x .venv/bin/dbt ]]; then
    dbt_bin=.venv/bin/dbt
elif command -v dbt >/dev/null 2>&1; then
    dbt_bin="$(command -v dbt)"
else
    echo "dbt is not installed. Run ./scripts/setup.sh first." >&2
    exit 1
fi

mkdir -p evidence
export DBT_USE_COLORS=false

"$dbt_bin" debug --profiles-dir .dbt | tee evidence/dbt_debug.txt
"$dbt_bin" seed --full-refresh --profiles-dir .dbt | tee evidence/dbt_seed.txt
"$dbt_bin" run --profiles-dir .dbt | tee evidence/dbt_run.txt
"$dbt_bin" snapshot --profiles-dir .dbt | tee evidence/dbt_snapshot.txt
"$dbt_bin" test --profiles-dir .dbt | tee evidence/dbt_test.txt
"$dbt_bin" docs generate --profiles-dir .dbt | tee evidence/dbt_docs_generate.txt

echo "All dbt steps completed successfully. Evidence logs are in $project_dir/evidence."

