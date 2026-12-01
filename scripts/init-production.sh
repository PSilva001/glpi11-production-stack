#!/usr/bin/env bash
set -euo pipefail

# Load environment variables
if [ ! -f .env ]; then
  echo "Error: .env file not found. Copy .env.example to .env first."
  exit 1
fi
# shellcheck source=/dev/null
source .env

echo "[1/3] Loading MariaDB timezone tables and granting access to '${GLPI_DB_USER}'..."
docker compose exec -T db sh -c "mariadb-tzinfo-to-sql /usr/share/zoneinfo | mariadb -u root -p'${DB_ROOT_PASSWORD}' mysql"
docker compose exec -T db mariadb -u root -p"${DB_ROOT_PASSWORD}" -e "GRANT SELECT ON mysql.time_zone_name TO '${GLPI_DB_USER}'@'%'; FLUSH PRIVILEGES;"

echo "[2/3] Enabling timezone support in GLPI..."
docker compose exec -T glpi php /var/www/glpi/bin/console database:enable_timezones --no-interaction

echo "[3/3] Configuring Redis as GLPI core cache..."
docker compose exec -T glpi php /var/www/glpi/bin/console cache:configure --context=core --dsn=redis://redis:6379/0 --no-interaction

echo "Done! GLPI is tuned with timezones and Redis cache."
