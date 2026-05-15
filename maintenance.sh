#!/bin/bash
set -euo pipefail

DB_HOST_VALUE="${DB_HOST:-${POSTGRES_HOST_GOLD:-}}"
DB_PORT_VALUE="${DB_PORT:-${POSTGRES_PORT_GOLD:-5432}}"
DB_NAME_VALUE="${DB_NAME:-${POSTGRES_DB_GOLD:-bia-gold}}"
DB_USER_VALUE="${DB_USER:-${POSTGRES_USER_GOLD:-}}"
DB_PASSWORD_VALUE="${DB_PGPASSWORD:-${POSTGRES_PASSWORD_GOLD:-}}"

if [ -z "${DB_HOST_VALUE}" ] || [ -z "${DB_USER_VALUE}" ] || [ -z "${DB_PASSWORD_VALUE}" ]; then
  echo "Faltan variables de conexion a la base de datos."
  echo "Define DB_HOST/DB_USER/DB_PGPASSWORD o POSTGRES_HOST_GOLD/POSTGRES_USER_GOLD/POSTGRES_PASSWORD_GOLD."
  exit 1
fi

echo "Iniciando mantenimiento de vistas materializadas de acquisition..."

# Helper: corre un REFRESH (con o sin CONCURRENTLY) y loguea pasos.
# Uso: refresh_view "<nombre.cualificado>" [CONCURRENTLY]
refresh_view() {
  local view_name="$1"
  local concurrently="${2:-}"
  local sql

  if [ "${concurrently}" = "CONCURRENTLY" ]; then
    sql="REFRESH MATERIALIZED VIEW CONCURRENTLY ${view_name};"
  else
    sql="REFRESH MATERIALIZED VIEW ${view_name};"
  fi

  echo "Actualizando ${view_name}..."
  PGPASSWORD="${DB_PASSWORD_VALUE}" psql \
    -U "${DB_USER_VALUE}" \
    -h "${DB_HOST_VALUE}" \
    -p "${DB_PORT_VALUE}" \
    -d "${DB_NAME_VALUE}" \
    -v ON_ERROR_STOP=1 \
    -c "${sql}"
}

# --- Acquisition (HubSpot funnel) --------------------------------------------
# Consolida en una fila por entidad todas las etapas del embudo de adquisición
# (desde primer contacto en HubSpot hasta deal ganado) para análisis de
# pipeline comercial sin JOINs ad-hoc.
refresh_view "acquisition.acquisition_funnel"               "CONCURRENTLY"
# Consolida una frontera por cada deal que se puede conectar con acquisition_funnel.
refresh_view "acquisition.deal_fronteras"                   "CONCURRENTLY"

echo "Mantenimiento de acquisition finalizado con éxito."
