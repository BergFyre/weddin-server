#!/bin/sh
set -eu

: "${SEED_MODE:=init}"              # init|demo
: "${DATABASE_FILENAME:=.tmp/data.db}"

SEED_DIR="/opt/app/seed/${SEED_MODE}"
DB_SEED="${SEED_DIR}/data.db"
UPLOADS_SEED_DIR="${SEED_DIR}/uploads"
UPLOADS_DIR="/opt/app/public/uploads"

if [ ! -d "${SEED_DIR}" ]; then
  echo "[entrypoint] ERROR: Unknown SEED_MODE='${SEED_MODE}'. Use 'init' or 'demo'."
  exit 1
fi

# DB nur initialisieren, wenn im Volume noch keine existiert
if [ ! -f "/opt/app/${DATABASE_FILENAME}" ]; then
  echo "[entrypoint] Seeding DB (${SEED_MODE}) -> /opt/app/${DATABASE_FILENAME}"
  mkdir -p "$(dirname "/opt/app/${DATABASE_FILENAME}")"
  cp -f "${DB_SEED}" "/opt/app/${DATABASE_FILENAME}"
fi

# Uploads nur seeden, wenn Seed-Ordner existiert (init kann ohne uploads sein)

uploads_effectively_empty() {
  # true, wenn es keine Dateien außer .gitkeep gibt
  [ ! -d "$UPLOADS_DIR" ] && return 0
  # finde Dateien außer .gitkeep
  [ -z "$(find "$UPLOADS_DIR" -mindepth 1 -maxdepth 1 ! -name '.gitkeep' -print -quit 2>/dev/null)" ]
}

if [ -d "${UPLOADS_SEED_DIR}" ] && uploads_effectively_empty; then
  echo "[entrypoint] Seeding uploads (${SEED_MODE}) -> ${UPLOADS_DIR}"
  mkdir -p "$UPLOADS_DIR"
  cp -a "${UPLOADS_SEED_DIR}/." "$UPLOADS_DIR/"
else
  echo "[entrypoint] No uploads seed for SEED_MODE=${SEED_MODE} (ok)."
fi

exec "$@"
