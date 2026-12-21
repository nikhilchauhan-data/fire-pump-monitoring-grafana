#!/bin/bash
# Creates the two database users from environment variables (no passwords in git).
#   nodered_writer : used by Node-RED, may only SELECT and INSERT
#   grafana_reader : used by Grafana, read-only
#
# Docker:  runs automatically after 01_schema.sql (POSTGRES_* variables are set by the image).
# Manual:  NODERED_WRITER_PASSWORD=... GRAFANA_READER_PASSWORD=... \
#          POSTGRES_USER=postgres POSTGRES_DB=fire_pump_db bash db/init/02_roles.sh
set -euo pipefail

: "${NODERED_WRITER_PASSWORD:?set NODERED_WRITER_PASSWORD}"
: "${GRAFANA_READER_PASSWORD:?set GRAFANA_READER_PASSWORD}"
: "${POSTGRES_USER:=postgres}"
: "${POSTGRES_DB:=fire_pump_db}"

psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" \
     -v nodered_pw="$NODERED_WRITER_PASSWORD" -v grafana_pw="$GRAFANA_READER_PASSWORD" <<'SQL'

SELECT format('CREATE ROLE nodered_writer LOGIN PASSWORD %L', :'nodered_pw')
WHERE NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'nodered_writer') \gexec

SELECT format('CREATE ROLE grafana_reader LOGIN PASSWORD %L', :'grafana_pw')
WHERE NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'grafana_reader') \gexec

GRANT CONNECT ON DATABASE fire_pump_db TO nodered_writer, grafana_reader;
GRANT USAGE ON SCHEMA public TO nodered_writer, grafana_reader;
GRANT SELECT, INSERT ON fire_pump_data TO nodered_writer;
GRANT USAGE, SELECT ON SEQUENCE fire_pump_data_id_seq TO nodered_writer;
GRANT SELECT ON fire_pump_data, pump_shift_summary TO grafana_reader;
SQL
