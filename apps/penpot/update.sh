#!/usr/bin/env bash
set -euo pipefail

APP_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

docker compose --env-file "${APP_DIR}/.env" -f "${APP_DIR}/docker-compose.yml" pull
"${APP_DIR}/up.sh"
