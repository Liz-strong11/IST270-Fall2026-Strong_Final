#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

printf 'Validating the supplied CSV files...\n'
python3 scripts/validate-data.py

printf 'Checking the database services...\n'
# Hard cap: setup must never hold codespace creation open indefinitely.
if ! timeout 240 bash scripts/check-environment.sh; then
  printf '\nSetup did not finish. The codespace still works: wait a minute, then run\n' >&2
  printf 'bash scripts/check-environment.sh\n' >&2
  exit 1
fi

printf '\nReady. Open README.md for your next steps.\n'
printf 'No assignment tables or rows have been created for you.\n'
