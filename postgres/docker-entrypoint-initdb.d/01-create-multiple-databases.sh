#!/usr/bin/env bash
# Runs once on first cluster init (empty data volume only).
# Creates extra DBs as the configured superuser (POSTGRES_USER, default postgres).

set -euo pipefail

if [ -z "${POSTGRES_MULTIPLE_DATABASES:-}" ]; then
  exit 0
fi

echo "POSTGRES_MULTIPLE_DATABASES=${POSTGRES_MULTIPLE_DATABASES}"

IFS=',' read -ra DBS <<< "${POSTGRES_MULTIPLE_DATABASES}"
for raw in "${DBS[@]}"; do
  db="$(echo "${raw}" | tr -d '[:space:]')"
  [ -z "${db}" ] && continue
  if ! echo "${db}" | grep -qE '^[a-zA-Z0-9_]+$'; then
    echo "Skipping invalid database name (use letters, digits, underscore only): ${db}" >&2
    continue
  fi
  exists="$(psql -v ON_ERROR_STOP=1 --username "${POSTGRES_USER}" --dbname "${POSTGRES_DB}" -tAc "SELECT 1 FROM pg_database WHERE datname='${db}'")"
  if [ "${exists}" = "1" ]; then
    echo "Database already exists: ${db}"
  else
    echo "Creating database: ${db}"
    psql -v ON_ERROR_STOP=1 --username "${POSTGRES_USER}" --dbname "${POSTGRES_DB}" -c "CREATE DATABASE \"${db}\";"
  fi
done
