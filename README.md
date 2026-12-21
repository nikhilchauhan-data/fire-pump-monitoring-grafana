# Fire Pump Monitoring System (Grafana + Node-RED + PostgreSQL)

![validate](https://github.com/nikhilchauhan-data/fire-pump-monitoring-grafana/actions/workflows/validate.yml/badge.svg)

Real-time monitoring dashboard, automatic e-mail alerts and automated reporting
for an industrial fire protection system, built with Grafana, SQL and Node-RED.

![Dashboard](docs/images/DASHBOARD.png)

## Problem
Fire pump stations need constant monitoring. Low water pressure, low tank
levels or a weak battery can cause failure during a fire emergency.
Manual checks are slow and easy to miss.

## Solution
A live dashboard with limit-based alerts and colour-coded status, a report
page that gives daily and weekly summaries as a downloadable report, and
Node-RED automation that sends an e-mail alert as soon as a limit is crossed,
a "restored" e-mail when everything is normal again, and a daily report
(PDF + CSV) by e-mail every morning.

## Architecture

```mermaid
flowchart LR
    S["Sensors / PLC<br/>(demo: Node-RED simulator)"] -->|"INSERT every 30 s"| DB[("PostgreSQL<br/>fire_pump_data")]
    DB --> G["Grafana<br/>live dashboard + report viewer"]
    DB --> N["Node-RED<br/>alert + daily report flows"]
    N -->|SMTP| M["E-mail<br/>critical / restored / daily PDF + CSV"]
```

## Tech Stack
Grafana | SQL (PostgreSQL) | Node-RED | HTML/CSS/JS (custom Grafana panels) | SMTP e-mail | Docker Compose

## Repository layout

```
db/init/            01_schema.sql (table, indexes, view)   02_roles.sh (read-only and write users)
node-red/flows/     simulator.json, alerts-and-reports.json   (import these into Node-RED)
node-red/           flows.json (merged copy used by Docker), Dockerfile, settings.js, package.json
grafana/dashboards/ fire-pump-monitoring.json (live)   fire-pump-report.json (report viewer)
grafana/provisioning/  datasource + dashboard auto-setup
scripts/            load_sample_data.sh, merge_flows.py, check_repo.py
docs/               screenshots and sample reports
docker-compose.yml  one-command setup        .env.example  all settings
```

## Quick start (Docker)

```bash
git clone https://github.com/nikhilchauhan-data/fire-pump-monitoring-grafana.git
cd fire-pump-monitoring-grafana
cp .env.example .env          # open .env and change every "change_me" value
docker compose up -d --build
```

| Service | Address | Login |
|---|---|---|
| Grafana (dashboards in the folder **Fire Pump**) | http://localhost:3000 | `admin` / `GRAFANA_ADMIN_PASSWORD` from `.env` |
| Node-RED editor | http://localhost:1880 | none (only reachable from your own computer) |
| Mail preview page | http://localhost:1880/firepump/preview | none |

1. The **Demo data simulator** tab in Node-RED starts writing a reading every 30 seconds.
   After a minute or two the Grafana dashboard fills with data.
2. By default `SEND_MAIL=false`: alert and report e-mails are only shown on the preview page, nothing is sent.
3. To send real e-mails: set `SMTP_HOST` and `MAIL_TO` (and `SEND_MAIL=true`) in `.env`, run `docker compose up -d`,
   then open the **Alerts and daily report** tab in Node-RED, double-click the **Send mail** node and enter the SMTP user id and password
   (port 587 = secure OFF / STARTTLS, port 465 = secure ON). Deploy.
4. Press the **TEST 1 ... TEST 7** buttons in the same tab to check the mails and the report.

Want data right now? Load the demo CSV (11 Dec 2026, then choose that date in the Grafana time picker):

```bash
docker compose exec -e PGUSER=postgres -e PGDATABASE=fire_pump_db postgres \
    bash /scripts/load_sample_data.sh /samples/SAMPLE_DAILY_EMAIL_READINGS.csv
```

Stop with `docker compose down` (add `-v` to also delete all stored data).

## Manual installation (without Docker)

1. **Database** - create it and run the scripts:
   ```bash
   createdb -U postgres fire_pump_db
   psql -U postgres -d fire_pump_db -f db/init/01_schema.sql
   NODERED_WRITER_PASSWORD=... GRAFANA_READER_PASSWORD=... bash db/init/02_roles.sh
   ```
2. **Node-RED** - install `node-red-contrib-postgresql`, `node-red-node-email` and `pdfkit`
   (see `node-red/package.json`), set `functionExternalModules: true` in `settings.js`,
   and start Node-RED with the environment variables from `.env.example`
   (`PG_HOST`, `PG_PORT`, `PG_DATABASE`, `PG_USER`, `PG_PASSWORD`, `MAIL_TO`, `SMTP_HOST`, ...).
   Import `node-red/flows/simulator.json` and then `node-red/flows/alerts-and-reports.json`
   (Menu > Import). If Node-RED asks about the existing database config node, choose **replace**.
   Set the server time zone to your site's zone - the daily report runs at 08:05 server time.
3. **Grafana** (12.x) - install the plugin `gapit-htmlgraphics-panel`, add a PostgreSQL data source
   with the **UID `fire-pump-postgres`** (user `grafana_reader`), then import both files from `grafana/dashboards/`.

## Configuration

| Variable | Used by | Meaning |
|---|---|---|
| `POSTGRES_PASSWORD`, `NODERED_WRITER_PASSWORD`, `GRAFANA_READER_PASSWORD` | database | passwords of the admin, write and read-only users |
| `GRAFANA_ADMIN_PASSWORD` | Grafana | login of the `admin` user |
| `NODE_RED_CREDENTIAL_SECRET` | Node-RED | key that encrypts the saved SMTP user and password |
| `SITE_NAME`, `CLIENT_NAME`, `COMPANY_NAME` | e-mails, reports | names printed in the subject, body and signature (text only - the project contains no logos) |
| `MAIL_TO` | Node-RED | recipients, comma separated |
| `SEND_MAIL` | Node-RED | `false` = preview only, `true` = send |
| `SMTP_HOST` | Node-RED | SMTP server (user id and password are entered in the node) |
| `REMIND_MIN` | Node-RED | repeat a still-active alert every N minutes (0 = never) |
| `CONFIRM_SAMPLES` | Node-RED | readings a value must stay abnormal before a mail is sent (2 = about 60 s) |
| `STALE_SEC` | Node-RED | "no data" alert e-mail after this many seconds without a reading (the dashboard has its own `staleAfterSec` in the panel's *Code data*) |

Alert limits are edited in the **Limits (edit here)** node of the alert flow and in the *Code data* JSON of the
Grafana panels. Keep them equal.

## Using your own sensor data
The simulator is only for demos. To use real data, disable the **Demo data simulator** tab and let your own
source (PLC, Modbus, MQTT, ...) INSERT one row every 30 seconds into `fire_pump_data`
(columns: see `db/init/01_schema.sql`). `shift_date` is the date of the 08:00 to 08:00 shift the reading belongs to,
and the pump `*_on_count` / `*_on_time_min` columns hold the running totals of that shift.
The view `pump_shift_summary` recomputes these totals from the raw rows, so you can cross-check them.

## Page 1: Live Dashboard
![Dashboard](docs/images/DASHBOARD.png)

- Gauges for water inlet and outlet pressure, with colour bands
  (Critical, Low, Normal, Acceptable, High)
- Battery voltage indicator
- Water tank (KL) and diesel tank (L) level, capacity and 1-hour change
- System alert panel (ALL NORMAL or warnings)
- Status cards for 4 pumps (2 Main, 2 Jockey) with ON count and ON time
- Trend charts for pressure, water tank, diesel tank and battery voltage
- Pump run history timeline (ON/OFF)
- Auto refresh every 30 seconds

## Page 2: Report Viewer
![Report](docs/images/report-viewer.png)

- Select any date range (a day runs from 08:00 to 08:00)
- Daily overview with data availability, alarm events, pump starts and run time
- Parameter summary with min, average, max, latest value and time in alarm
- Pump performance, alarm and event log, and data log
- Download as PDF, Summary CSV, Data CSV or HTML
- This report is created on demand, from the dashboard, for the dates the user selects

### Sample Report
[Download sample report (PDF)](docs/samples/SAMPLE_REPORT.pdf)

## Page 3: E-mail Alerts (Node-RED)
Node-RED checks the latest readings against the limits and sends an HTML
e-mail, so nobody has to watch the dashboard all day.

### Critical alert e-mail
![Critical alert e-mail](docs/images/ALERT_CRITICAL_EMAIL.png)

- Sent when a reading crosses a limit (inlet pressure below 3 bar,
  water tank above 480 KL, battery below 10 V ...)
- Subject shows the severity and the parameters, for example
  `[CRITICAL] Fire Pump Station: Water Inlet Pressure CRITICAL +2 more`
- Table with parameter, current value, threshold limit and status
- Recommended action for each alert
- List of all alerts that are active and since when
- Test messages are marked `[TEST]`
- A "no data" alert is sent when no new reading arrives for `STALE_SEC` seconds, and a database error is mailed at most once per hour
- Failed mails are retried every minute for 30 minutes

### Restored e-mail
![Restored e-mail](docs/images/ALERT_RESTORED_EMAIL.png)

- Sent automatically when the readings are back inside the normal band
- Green "Parameters restored to normal" message with the current values
- Confirms that no alerts are active any more

### Default alert limits

| Parameter | Critical | Low | Normal | Acceptable | High / Overflow |
|---|---|---|---|---|---|
| Inlet / outlet pressure (bar) | below 3 | 3 - 5 | 5 - 7 | 7 - 8 | above 8 |
| Water tank (480 KL) | - | below 384 KL (80 %) | 384 - 480 KL | - | above 480 KL |
| Diesel tank (180 L) | - | below 135 L (75 %) | 135 - 180 L | - | above 180 L |

| Parameter | Critical | Low | Normal | Full |
|---|---|---|---|---|
| Battery voltage (V) | below 10 | 10 - 11.5 | 11.5 - 12.8 | above 12.8 |

Alerts are raised for Critical, Low, High and Overflow. *Acceptable* (pressure) and *Full* (battery) are shown
in a different colour but do not send an e-mail.

## Page 4: Daily Report E-mail (Node-RED)
![Daily report e-mail](docs/images/DAILY_REPORT_EMAIL.png)

A second report, separate from the Report Viewer. Every morning at 08:05 Node-RED creates
the report of the previous 08:00 to 08:00 day and e-mails it to the client. No need to open Grafana.

- PDF report attached (read, print or file)
- CSV file attached with all readings of the day
- Overall status, alert periods, critical alerts, pump starts and data coverage
- Observations written in plain language
- Pump operation: starts and run time of Main Pump 1, Main Pump 2, Jockey J3, J4
- Sensor readings against limits: min, average, max, closing value, time in alert
- Alert log with start, end, parameter, status and worst value
- Trend graphs with the limit lines
- Signature lines for "Prepared by" and "Verified by (Client)"

### Sample Daily E-mail Report
[Download daily report e-mailed by Node-RED (PDF)](docs/samples/SAMPLE_DAILY_EMAIL_REPORT.pdf)

[Download readings attached to the e-mail (CSV)](docs/samples/SAMPLE_DAILY_EMAIL_READINGS.csv)

The sample covers only about two hours of data, so it shows a low "data coverage" and the status *Review advised*.

## Security notes
- No passwords are stored in this repository. Database settings come from environment variables; the SMTP user id and
  password are saved encrypted by Node-RED in `flows_cred.json`, which is git-ignored.
- Node-RED writes with a user that can only `SELECT` and `INSERT`; Grafana uses a read-only user.
- Ports are published on `127.0.0.1` only. Before exposing Node-RED or Grafana on a network, enable
  [Node-RED `adminAuth`](https://nodered.org/docs/user-guide/runtime/securing-node-red) and put both behind HTTPS.
- Never commit `.env` or `flows_cred.json`. CI runs `scripts/check_repo.py`, which fails if a flow contains a password or an e-mail address.

## Troubleshooting
- **Dashboard empty** - check the time range (top right) and that the simulator tab in Node-RED is deployed (`docker compose logs nodered`).
- **"Panel plugin not found"** - the plugin `gapit-htmlgraphics-panel` is not installed (Docker installs it on first start; it needs internet once).
- **Report viewer empty** - choose the dates in the time picker; the report shows the 08:00 to 08:00 days of those dates.
- **No e-mail** - is `SEND_MAIL=true`? Are the user id and password entered in the **Send mail** node? See the debug sidebar in Node-RED, and the preview page for the mail text.
- **Daily report at the wrong hour** - it runs at 08:05 of the Node-RED server's time zone (`TZ` in `docker-compose.yml`).
- **PDF not created** - `functionExternalModules` must be `true` in `settings.js` and the `pdfkit` module installed.

## Note
Client details are removed and all data shown is demo data.
E-mail addresses in the screenshots are hidden.

## License
MIT - see [LICENSE](LICENSE).

## Author
Nikhil Chauhan
Email: nikhilch2810@gmail.com
