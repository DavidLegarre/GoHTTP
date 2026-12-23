#!/usr/bin/env bash
# Starts a disposable SQL Server 2022 container, loads the schema, and seeds random mock data.
# Every launch recreates the container so the dataset is freshly randomized.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

CONTAINER="${CONTAINER:-mocksql}"
IMAGE="${IMAGE:-mcr.microsoft.com/mssql/server:2022-latest}"
SA_PASSWORD="${SA_PASSWORD:-MockSql!2026Pass}"
PORT="${PORT:-1433}"
SQLCMD="/opt/mssql-tools18/bin/sqlcmd"

if ! command -v podman >/dev/null 2>&1; then
    echo "error: podman not found in PATH" >&2
    exit 1
fi

podman rm -f "$CONTAINER" >/dev/null 2>&1 || true

podman run -d \
    --name "$CONTAINER" \
    -e ACCEPT_EULA=Y \
    -e MSSQL_SA_PASSWORD="$SA_PASSWORD" \
    -e MSSQL_PID=Developer \
    -p "$PORT:1433" \
    "$IMAGE" >/dev/null

sqlcmd_run() {
    podman exec "$CONTAINER" "$SQLCMD" \
        -S localhost -U sa -P "$SA_PASSWORD" -C -b "$@"
}

echo "waiting for SQL Server to accept connections..."
ready=0
for _ in $(seq 1 60); do
    if sqlcmd_run -Q "SELECT 1" >/dev/null 2>&1; then
        ready=1
        break
    fi
    sleep 2
done
if [ "$ready" -ne 1 ]; then
    echo "error: SQL Server did not become ready in time" >&2
    podman logs --tail 40 "$CONTAINER" >&2 || true
    exit 1
fi

podman cp "$ROOT/db/schema.sql" "$CONTAINER:/tmp/schema.sql"
podman cp "$ROOT/db/seed.sql" "$CONTAINER:/tmp/seed.sql"

echo "creating schema..."
sqlcmd_run -i /tmp/schema.sql

echo "seeding random data..."
sqlcmd_run -i /tmp/seed.sql

cat <<EOF

Mock SQL Server is up.

  host:     localhost
  port:     $PORT
  database: mockdb
  user:     sa
  password: $SA_PASSWORD

Stop / reset: podman rm -f $CONTAINER
EOF
