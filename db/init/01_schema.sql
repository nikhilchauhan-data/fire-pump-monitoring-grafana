-- =====================================================================
--  FIRE PUMP MONITORING - PostgreSQL schema
--
--  Docker:  runs automatically on first start (docker-entrypoint-initdb.d).
--  Manual:  create the database first, then run this file against it:
--             createdb -U postgres fire_pump_db
--             psql -U postgres -d fire_pump_db -f db/init/01_schema.sql
-- =====================================================================

-- India Standard Time, so the 08:00 shift logic and dates read correctly
ALTER DATABASE fire_pump_db SET timezone TO 'Asia/Kolkata';
SET timezone TO 'Asia/Kolkata';

-- Main data table (one row per reading) --------------------------------
CREATE TABLE IF NOT EXISTS fire_pump_data (
    id                       BIGSERIAL     PRIMARY KEY,
    ts                       TIMESTAMPTZ   NOT NULL DEFAULT now(),

    -- Sensors
    inlet_pressure           NUMERIC(5,2)  NOT NULL,   -- bar   (0 - 10)
    outlet_pressure          NUMERIC(5,2)  NOT NULL,   -- bar   (0 - 10)
    battery_voltage          NUMERIC(5,2)  NOT NULL,   -- volt  (0 - 13)
    water_tank_level         NUMERIC(7,2)  NOT NULL,   -- KL    (0 - 500)
    diesel_tank_level        NUMERIC(7,2)  NOT NULL,   -- litre (0 - 200)

    -- Pump status (0 = OFF, 1 = ON) + shift counters (08:00 -> next 08:00)
    main_pump1_status        SMALLINT      NOT NULL CHECK (main_pump1_status   IN (0,1)),
    main_pump1_on_count      INTEGER       NOT NULL DEFAULT 0,   -- times turned ON this shift
    main_pump1_on_time_min   NUMERIC(8,2)  NOT NULL DEFAULT 0,   -- minutes ON this shift

    main_pump2_status        SMALLINT      NOT NULL CHECK (main_pump2_status   IN (0,1)),
    main_pump2_on_count      INTEGER       NOT NULL DEFAULT 0,
    main_pump2_on_time_min   NUMERIC(8,2)  NOT NULL DEFAULT 0,

    jockey_pump3_status      SMALLINT      NOT NULL CHECK (jockey_pump3_status IN (0,1)),
    jockey_pump3_on_count    INTEGER       NOT NULL DEFAULT 0,
    jockey_pump3_on_time_min NUMERIC(8,2)  NOT NULL DEFAULT 0,

    jockey_pump4_status      SMALLINT      NOT NULL CHECK (jockey_pump4_status IN (0,1)),
    jockey_pump4_on_count    INTEGER       NOT NULL DEFAULT 0,
    jockey_pump4_on_time_min NUMERIC(8,2)  NOT NULL DEFAULT 0,

    -- Shift day: a reading at 07:59 on 12-Dec belongs to shift 11-Dec
    shift_date               DATE          NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_fire_pump_data_ts    ON fire_pump_data (ts DESC);
CREATE INDEX IF NOT EXISTS idx_fire_pump_data_shift ON fire_pump_data (shift_date);

COMMENT ON TABLE  fire_pump_data IS 'Fire pump room readings. Counters reset every day at 08:00 IST.';
COMMENT ON COLUMN fire_pump_data.shift_date IS 'Shift day, 08:00 IST to 08:00 IST next day';

-- Cross-check view: per-shift pump counts/time computed from the raw rows
-- (should match the counter columns written by Node-RED)
CREATE OR REPLACE VIEW pump_shift_summary AS
WITH x AS (
    SELECT shift_date, ts,
           main_pump1_status   AS s1, LAG(main_pump1_status)   OVER w AS p1,
           main_pump2_status   AS s2, LAG(main_pump2_status)   OVER w AS p2,
           jockey_pump3_status AS s3, LAG(jockey_pump3_status) OVER w AS p3,
           jockey_pump4_status AS s4, LAG(jockey_pump4_status) OVER w AS p4,
           -- gap to next reading, capped at 2 min so Node-RED downtime is not counted
           LEAST(COALESCE(LEAD(ts) OVER w - ts, interval '0'), interval '2 minutes') AS dt
    FROM fire_pump_data
    WINDOW w AS (PARTITION BY shift_date ORDER BY ts)
)
SELECT shift_date,
       SUM(CASE WHEN s1=1 AND COALESCE(p1,0)=0 THEN 1 ELSE 0 END) AS main_pump1_on_count,
       ROUND(SUM(CASE WHEN s1=1 THEN EXTRACT(EPOCH FROM dt) ELSE 0 END)/60.0, 1) AS main_pump1_on_time_min,
       SUM(CASE WHEN s2=1 AND COALESCE(p2,0)=0 THEN 1 ELSE 0 END) AS main_pump2_on_count,
       ROUND(SUM(CASE WHEN s2=1 THEN EXTRACT(EPOCH FROM dt) ELSE 0 END)/60.0, 1) AS main_pump2_on_time_min,
       SUM(CASE WHEN s3=1 AND COALESCE(p3,0)=0 THEN 1 ELSE 0 END) AS jockey_pump3_on_count,
       ROUND(SUM(CASE WHEN s3=1 THEN EXTRACT(EPOCH FROM dt) ELSE 0 END)/60.0, 1) AS jockey_pump3_on_time_min,
       SUM(CASE WHEN s4=1 AND COALESCE(p4,0)=0 THEN 1 ELSE 0 END) AS jockey_pump4_on_count,
       ROUND(SUM(CASE WHEN s4=1 THEN EXTRACT(EPOCH FROM dt) ELSE 0 END)/60.0, 1) AS jockey_pump4_on_time_min,
       COUNT(*) AS readings
FROM x
GROUP BY shift_date
ORDER BY shift_date DESC;

-- Optional housekeeping: keep 90 days of data
-- DELETE FROM fire_pump_data WHERE ts < now() - interval '90 days';

-- Quick checks
-- SELECT * FROM fire_pump_data ORDER BY ts DESC LIMIT 10;
-- SELECT * FROM pump_shift_summary;
