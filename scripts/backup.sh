#!/usr/bin/env bash
set -euo pipefail

if [ ! -f .env ]; then
  echo "Error: .env file not found."
  exit 1
fi
# shellcheck source=/dev/null
source .env

BACKUP_DIR="./backups"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
RETENTION_DAYS=7

mkdir -p "${BACKUP_DIR}"

echo "[1/2] Dumping MariaDB database '${GLPI_DB_NAME}'..."
docker compose exec -T db mariadb-dump \
  -u root -p"${DB_ROOT_PASSWORD}" \
  --single-transaction --routines --triggers \
  "${GLPI_DB_NAME}" | gzip > "${BACKUP_DIR}/glpi_db_${TIMESTAMP}.sql.gz"

echo "[2/2] Pruning backups older than ${RETENTION_DAYS} days..."
find "${BACKUP_DIR}" -name "glpi_db_*.sql.gz" -type f -mtime +${RETENTION_DAYS} -delete

echo "Backup saved: ${BACKUP_DIR}/glpi_db_${TIMESTAMP}.sql.gz"
