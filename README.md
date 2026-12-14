# Fire Pump Monitoring System (Grafana)

Real-time monitoring dashboard and automated reporting for an industrial
fire protection system, built with Grafana and SQL.

## Problem
Fire pump stations need constant monitoring. Low water pressure, low tank
levels or a weak battery can cause failure during a fire emergency.
Manual checks are slow and easy to miss.

## Solution
A live dashboard with limit-based alerts and colour-coded status, plus a
report page that gives daily and weekly summaries as a downloadable report.

## Tech Stack
Grafana | SQL | HTML/CSS (custom panels)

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

## Sample Report
[Download sample report (PDF)](SAMPLE_REPORT (2).pdf)

## Note
Client details are removed and all data shown is demo data.

## Author
Nikhil Chauhan
Email: nikhilch2810@gmail.com
