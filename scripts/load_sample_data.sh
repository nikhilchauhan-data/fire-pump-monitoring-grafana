#!/bin/bash
# Loads the sample CSV (IST timestamps, no shift_date column) into fire_pump_data.
# Handy to try the dashboards and report viewer without waiting for the simulator.
# Select 11 Dec 2026 in the Grafana time picker to see the data.
#
# Docker:  docker compose exec -e PGUSER=postgres -e PGDATABASE=fire_pump_db postgres \
#              bash /scripts/load_sample_data.sh /samples/SAMPLE_DAILY_EMAIL_READINGS.csv
# Local:   PGHOST=localhost PGPORT=5433 PGUSER=postgres PGDATABASE=fire_pump_db \
#              bash scripts/load_sample_data.sh docs/samples/SAMPLE_DAILY_EMAIL_READINGS.csv
set -euo pipefail

CSV="${1:-docs/samples/SAMPLE_DAILY_EMAIL_READINGS.csv}"
[ -f "$CSV" ] || { echo "CSV not found: $CSV" >&2; exit 1; }

psql -v ON_ERROR_STOP=1 <<SQL
BEGIN;
CREATE TEMP TABLE stage (
    time_ist timestamp,
    inlet_pressure numeric, outlet_pressure numeric, battery_voltage numeric,
    water_tank_level numeric, diesel_tank_level numeric,
    main_pump1_status smallint, main_pump1_on_count int, main_pump1_on_time_min numeric,
    main_pump2_status smallint, main_pump2_on_count int, main_pump2_on_time_min numeric,
    jockey_pump3_status smallint, jockey_pump3_on_count int, jockey_pump3_on_time_min numeric,
    jockey_pump4_status smallint, jockey_pump4_on_count int, jockey_pump4_on_time_min numeric
) ON COMMIT DROP;

\copy stage FROM '$CSV' WITH (FORMAT csv, HEADER true)

INSERT INTO fire_pump_data (
    ts, inlet_pressure, outlet_pressure, battery_voltage, water_tank_level, diesel_tank_level,
    main_pump1_status, main_pump1_on_count, main_pump1_on_time_min,
    main_pump2_status, main_pump2_on_count, main_pump2_on_time_min,
    jockey_pump3_status, jockey_pump3_on_count, jockey_pump3_on_time_min,
    jockey_pump4_status, jockey_pump4_on_count, jockey_pump4_on_time_min,
    shift_date)
SELECT time_ist AT TIME ZONE 'Asia/Kolkata',
       inlet_pressure, outlet_pressure, battery_voltage, water_tank_level, diesel_tank_level,
       main_pump1_status, main_pump1_on_count, main_pump1_on_time_min,
       main_pump2_status, main_pump2_on_count, main_pump2_on_time_min,
       jockey_pump3_status, jockey_pump3_on_count, jockey_pump3_on_time_min,
       jockey_pump4_status, jockey_pump4_on_count, jockey_pump4_on_time_min,
       (time_ist - interval '8 hours')::date          -- shift day starts at 08:00
FROM stage
ORDER BY time_ist;
COMMIT;
SQL
echo "Sample data loaded."
