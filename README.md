# GLPI 11 / 12 Production-Ready Docker Stack

[![CI - Validate & Smoke Test](https://github.com/PSilva001/glpi11-production-stack/actions/workflows/ci.yml/badge.svg)](https://github.com/PSilva001/glpi11-production-stack/actions/workflows/ci.yml)

Opinionated, production-oriented Docker Compose stack for **GLPI 11 / 12** designed for ITSM/ESM deployments, plugin development, and clean staging labs.

## Architecture
- **Application:** Official `glpi/glpi:11.0` image with isolated PHP tuning (`config/php/glpi.ini`) and a bind-mounted `plugins/` directory for custom extensions.
- **Database:** `mariadb:11.4` configured with `utf8mb4`, `innodb_buffer_pool_size`, `skip-name-resolve`, and healthchecks.
- **Cache:** `redis:7-alpine` with `allkeys-lru` eviction policy for GLPI core caching.
- **Operations:** Included automation scripts for MariaDB timezone activation + Redis wiring (`scripts/init-production.sh`) and hot database backups with 7-day retention (`scripts/backup.sh`).

## Quick Start
1. Clone the repository and create your environment file:

    git clone https://github.com/PSilva001/glpi11-production-stack.git
    cd glpi11-production-stack
    cp .env.example .env

2. Edit `.env` with strong passwords and start the stack:

    docker compose up -d

3. Wait ~30 seconds for GLPI 11 / 12 auto-installation to finish, then run the post-install tuning script (timezones + Redis cache):

    ./scripts/init-production.sh

4. Access GLPI at `http://localhost:8080` (default admin credentials: `glpi` / `glpi` — change immediately).

## Backups
Run on demand or schedule via host `cron`:

    ./scripts/backup.sh

## Author
**Pedro Silva** — ITSM & Platform Engineer  
- GitHub: [PSilva001](https://github.com/PSilva001)  
- LinkedIn: [pedromosilva01](https://www.linkedin.com/in/pedromosilva01/)

## License
GPLv3+

## Restore
Restore a database backup (includes interactive confirmation; pass `--yes` for automation/CI):

    ./scripts/restore.sh ./backups/glpi_db_YYYYMMDD_HHMMSS.sql.gz

## Production HTTPS (Caddy Reverse Proxy)
Set `GLPI_DOMAIN` in `.env` (pointing your DNS A record to the server) and start with the `proxy` profile for automatic Let's Encrypt TLS:

    docker compose --profile proxy up -d

## Optional Monitoring (Prometheus + Grafana)
Keep observability decoupled from the base stack by launching with the monitoring overlay (bound to `127.0.0.1` by default):

    docker compose -f docker-compose.yml -f compose.monitoring.yml up -d

- **Prometheus:** `http://localhost:9090`
- **Grafana:** `http://localhost:3000`
