#!/bin/bash
set -euo pipefail

cd /Users/sakomind/football-odds-pipeline
source .venv/bin/activate

echo "===== Pipeline run: $(date) ====="
python ingestion/fetch_odds.py

cd dbt/odds
dbt run-operation load_raw
dbt build
echo "===== Done: $(date) ====="