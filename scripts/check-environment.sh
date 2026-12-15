#!/usr/bin/env bash
set -euo pipefail

# This script runs as a devcontainer lifecycle command (postCreateCommand and
# postStartCommand). Codespaces attaches a terminal to those commands, so
# anything that waits for a keypress blocks codespace creation forever.
#
# Never let psql page its output: with a terminal attached, psql sends results
# to less, which stops at "(END)" and waits for input.
export PAGER=cat
export PSQL_PAGER=cat

# Never wait on a network call that can hang.
export PGCONNECT_TIMEOUT=5

# Fall back to the compose service settings if they are missing here.
export PGHOST="${PGHOST:-db}"
export PGPORT="${PGPORT:-5432}"
export PGDATABASE="${PGDATABASE:-starlight}"
export PGUSER="${PGUSER:-postgres}"
export PGPASSWORD="${PGPASSWORD:-postgres}"

# -w  : never prompt for a password (fail instead of waiting for input)
# -P pager=off : print results directly, never page them
psql_query() {
  psql -X -w -P pager=off -v ON_ERROR_STOP=1 "$@"
}

printf 'Waiting for PostgreSQL'
for attempt in {1..30}; do
  if pg_isready -q -t 5 && psql_query -Atqc 'SELECT 1' >/dev/null; then
    break
  fi
  if [ "$attempt" -eq 30 ]; then
    printf '\nDatabase unavailable. Rebuild the Codespace container and retry.\n' >&2
    exit 1
  fi
  printf '.'
  sleep 1
done
printf ' ready.\n'

psql_query -c 'SELECT current_database(), current_user, version();'

printf 'Waiting for pgAdmin'
for attempt in {1..30}; do
  if curl --fail --silent --connect-timeout 5 --max-time 10 \
       --output /dev/null http://pgadmin:5050/misc/ping; then
    printf ' ready.\n'
    printf '\nPostgreSQL and pgAdmin are ready. Open port 5050 in the Ports panel.\n'
    exit 0
  fi
  printf '.'
  sleep 1
done
printf '\nPostgreSQL is ready, but pgAdmin is still starting. Wait, then rerun this script.\n' >&2
exit 1
