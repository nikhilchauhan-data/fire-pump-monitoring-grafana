# Fire Pump Monitoring System (Grafana + Node-RED)

Real-time monitoring dashboard, automatic e-mail alerts and automated reporting
for an industrial fire protection system, built with Grafana, SQL and Node-RED.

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

## Tech Stack
Grafana | SQL (PostgreSQL) | Node-RED | HTML/CSS (custom panels) | SMTP e-mail

## Page 1: Live Dashboard
![Dashboard](DASHBOARD.png)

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
![Report](report-viewer..png)

- Select any date range (a day runs from 08:00 to 08:00)
- Daily overview with data availability, alarm events, pump starts and run time
- Parameter summary with min, average, max, latest value and time in alarm
- Pump performance, alarm and event log, and data log
- Download as PDF, Summary CSV, Data CSV or HTML
- This report is created on demand, from the dashboard, for the dates the user selects

## Sample Report
[Download sample report (PDF)](SAMPLE_REPORT.pdf)

## Page 3: E-mail Alerts (Node-RED)
Node-RED checks the latest readings against the limits and sends an HTML
e-mail, so nobody has to watch the dashboard all day.

### Critical alert e-mail
![Critical alert e-mail](ALERT_CRITICAL_EMAIL.png)

- Sent when a reading crosses a limit (inlet pressure below 3 bar,
  water tank above 480 KL, battery below 10 V ...)
- Subject shows the severity and the parameters, for example
  `[CRITICAL] Fire Pump Station: Water Inlet Pressure CRITICAL +2 more`
- Table with parameter, current value, threshold limit and status
- Recommended action for each alert
- List of all alerts that are active and since when
- Test messages are marked `[TEST]`

### Restored e-mail
![Restored e-mail](ALERT_RESTORED_EMAIL.png)

- Sent automatically when the readings are back inside the normal band
- Green "Parameters restored to normal" message with the current values
- Confirms that no alerts are active any more

### Default alert limits
| Parameter | Critical | Low | Normal | High / Overflow |
|---|---|---|---|---|
| Inlet / outlet pressure (bar) | below 3 | 3 - 5 | 5 - 8 | above 8 |
| Water tank (480 KL) | - | below 384 KL | 384 - 480 KL | above 480 KL |
| Diesel tank (180 L) | - | below 135 L | 135 - 180 L | above 180 L |
| Battery voltage (V) | below 10 | 10 - 11.5 | 11.5 and above | - |

## Page 4: Daily Report E-mail (Node-RED)
![Daily report e-mail](DAILY_REPORT_EMAIL.png)

A second report, separate from the Report Viewer. Every morning Node-RED creates
the report of the previous day and e-mails it to the client. No need to open Grafana.

- PDF report attached (read, print or file)
- CSV file attached with all readings of the day
- Overall status, alert periods, critical alerts, pump starts and data coverage
- Observations written in plain language
- Pump operation: starts and run time of Main Pump 1, Main Pump 2, Jockey J3, J4
- Sensor readings against limits: min, average, max, closing value, time in alert
- Alert log with start, end, parameter, status and worst value
- Trend graphs with the limit lines
- Signature lines for "Prepared by" and "Verified by (Client)"

## Sample Daily E-mail Report
[Download daily report e-mailed by Node-RED (PDF)](SAMPLE_DAILY_EMAIL_REPORT.pdf)

[Download readings attached to the e-mail (CSV)](SAMPLE_DAILY_EMAIL_READINGS.csv)

## Note
Client details are removed and all data shown is demo data.
E-mail addresses in the screenshots are hidden.

## Author
Nikhil Chauhan
Email: nikhilch2810@gmail.com
