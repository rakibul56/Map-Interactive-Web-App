#!/usr/bin/env bash
# ------------------------------------------------------------------
# Restore a MongoDB backup created by backup-mongo.sh.
#
# Usage:  ./scripts/restore-mongo.sh backups/2026-07-07_03-00-00
#
# A backup you have never restored is not a backup — practice this!
# (--drop replaces existing collections with the backup's contents.)
# ------------------------------------------------------------------
set -euo pipefail

if [[ $# -ne 1 || ! -d "$1" ]]; then
  echo "Usage: $0 <backup-dir>   e.g. $0 backups/2026-07-07_03-00-00" >&2
  exit 1
fi

SRC="$1"
DB_NAME="${DB_NAME:-edudb}"
CONTAINER="eduinfo-mongo"

echo "==> Copying dump into container"
docker cp "${SRC}/${DB_NAME}" "${CONTAINER}:/tmp/restore"

echo "==> Restoring database ${DB_NAME} (existing collections are dropped)"
docker compose exec -T mongo mongorestore --db "${DB_NAME}" --drop /tmp/restore
docker compose exec -T mongo rm -rf /tmp/restore

echo "DONE"
