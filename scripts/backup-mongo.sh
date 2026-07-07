#!/usr/bin/env bash
# ------------------------------------------------------------------
# Back up the MongoDB database from the running compose stack.
#
# Usage:            ./scripts/backup-mongo.sh
# Restore with:     ./scripts/restore-mongo.sh backups/<timestamp>
#
# Learning notes:
# - `docker compose exec` runs a command INSIDE the mongo container.
# - mongodump writes a binary dump; we run it in the container and
#   copy the result out with `docker cp`.
# - Retention: keeps the newest $KEEP backups, deletes older ones —
#   the core of any backup rotation scheme.
# - Schedule it with cron (exercise in docs/01-linux-basics.md):
#     0 3 * * * /opt/eduinfo/scripts/backup-mongo.sh >> /var/log/eduinfo-backup.log 2>&1
# ------------------------------------------------------------------
set -euo pipefail

BACKUP_ROOT="${BACKUP_ROOT:-./backups}"
KEEP="${KEEP:-7}"
DB_NAME="${DB_NAME:-edudb}"
STAMP="$(date +%Y-%m-%d_%H-%M-%S)"
DEST="${BACKUP_ROOT}/${STAMP}"
CONTAINER="eduinfo-mongo"

echo "==> Dumping ${DB_NAME} from container ${CONTAINER}"
docker compose exec -T mongo mongodump --db "${DB_NAME}" --out /tmp/backup --quiet

mkdir -p "${DEST}"
docker cp "${CONTAINER}:/tmp/backup/${DB_NAME}" "${DEST}/"
docker compose exec -T mongo rm -rf /tmp/backup

echo "==> Backup written to ${DEST}"
du -sh "${DEST}"

echo "==> Applying retention (keep newest ${KEEP})"
ls -1dt "${BACKUP_ROOT}"/*/ 2>/dev/null | tail -n "+$((KEEP + 1))" | while read -r old; do
  echo "    deleting ${old}"
  rm -rf "${old}"
done

echo "DONE"
