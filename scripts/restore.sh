#!/usr/bin/env bash
set -euo pipefail

if [ $# -lt 1 ]; then
  echo "Usage: $0 <path-to-backup.sql.gz> [--yes]"
  exit 1
fi

BACKUP_FILE="$1"
AUTO_CONFIRM="${2:-}"

if [ ! -f "${BACKUP_FILE}" ]; then
  echo "Error: Backup file '${BACKUP_FILE}' not found."
  exit 1
fi

if [ ! -f .env ]; then
  echo "Error: .env file not found."
  exit 1
fi

# shellcheck source=/dev/null
source .env

if [ "${AUTO_CONFIRM}" != "--yes" ]; then
  echo "WARNING: This will overwrite database '${GLPI_DB_NAME}' with '${BACKUP_FILE}'."
  read -r -p "Type 'yes' to continue: " confirm
  if [ "${confirm}" != "yes" ]; then
    echo "Restore aborted."
    exit 0
  fi
fi

echo "[1/2] Restoring MariaDB database '${GLPI_DB_NAME}' from '${BACKUP_FILE}'..."
gunzip -c "${BACKUP_FILE}" | docker compose exec -T db mariadb \
  -u root -p"${DB_ROOT_PASSWORD}" "${GLPI_DB_NAME}"

echo "[2/2] Verifying restored tables..."
TABLE_COUNT=$(docker compose exec -T db mariadb \
  -u root -p"${DB_ROOT_PASSWORD}" -N -B \
  -e "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='${GLPI_DB_NAME}';")

echo "Restore completed successfully. Tables in '${GLPI_DB_NAME}': ${TABLE_COUNT}"
