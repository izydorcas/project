# CutWise Live Monitor

## What the innovation does

CutWise Live Monitor is a live security-monitoring and productivity dashboard connected directly to the project Oracle PDB. Its Security Monitor tab shows Phase VI ALLOWED/DENIED audit events by day and database user, and lets a reviewer filter the actual audit records. Its Productivity Benchmark tab reads department and daily trends from the Phase IV views. It shows live database identity and reports an empty or inaccessible database honestly; it never substitutes sample rows for live results.

This is the **security-monitoring** innovation option. The Phase 0 option is not in this workspace, so the change from that original option cannot be confirmed. The implemented option was selected because Phase VI already provides a real audit log to monitor.

The dashboard is read-only. It issues SELECT statements with bound date and result values against `PHASE6_AUDIT_LOG`, `VW_PRODUCTIVITY_BY_DEPARTMENT`, and `VW_PRODUCTIVITY_DETAIL`. It does not insert business data, invoke dynamic SQL, or replace PL/SQL rules. The dedicated user receives only `CREATE SESSION` and `CUTWISE_AUDITOR_ROLE`; date guards, workflow procedures, and triggers continue to run in Oracle for other clients.

## Tools and versions

- Python 3.11 or newer
- Streamlit 1.68.0
- python-oracledb 26.2.0 in Thin mode; no Oracle Client installation is needed
- pandas 3.1.2
- Oracle AI Database Free 26ai PDB `B_28870_DORCAS_CUTWISE_DB`

The driver uses an Easy Connect host/port/service string. Credentials are read from environment variables or the local untracked `innovation/.streamlit/secrets.toml` file. Do not commit that file.

## Set up the database account

1. Complete Phase VI, including `CUTWISE_AUDITOR_ROLE`.
2. Connect as `DORCAS_ADMIN` to the project PDB and run [`sql/01_create_dashboard_user.sql`](sql/01_create_dashboard_user.sql) once. Enter a strong password at its hidden prompt and save it locally for the app configuration.
3. The role grants SELECT on the Phase VI audit log and the Phase IV productivity views. Do not grant workshop DML to this dashboard account.

For the local lab, the Oracle listener is on `127.0.0.1:1521` and the service is `b_28870_dorcas_cutwise_db`. On another host, use the host and service reachable from that machine.

## Install and run

From the repository root:

```bash
python3 -m venv .venv
. .venv/bin/activate
pip install -r innovation/requirements.txt
cp innovation/.streamlit/secrets.toml.example innovation/.streamlit/secrets.toml
```

Edit the ignored `innovation/.streamlit/secrets.toml` with your database password, then launch:

```bash
streamlit run innovation/app.py
```

Open the local URL printed by Streamlit (usually `http://localhost:8501`). Use the filters to select an audit date range, result, and row limit. Refresh the page to read new committed events. Stop the server with Ctrl+C.

Environment-variable alternative: set `CUTWISE_DB_USER`, `CUTWISE_DB_PASSWORD`, `CUTWISE_DB_HOST`, `CUTWISE_DB_PORT`, and `CUTWISE_DB_SERVICE` before starting Streamlit. The local credentials file and environment variables are never included as defaults in the application source.

## Current data limits

The PDB contains the real 1,197-row UCI garment-productivity benchmark and Phase VI test/trace audit events. The nine workshop-operation tables have no verified workshop facts yet. The dashboard therefore reports benchmark productivity and security activity; it does not claim workshop cutting yield, material usage, offcut recovery, or cost results.

## Screenshots

The [`screenshots/`](screenshots/) folder contains PNG captures from the live Streamlit app connected to the project PDB. Capture fresh screenshots after changing the database or filters.

## Remove the local dashboard account

If the dashboard is no longer needed, connect as the PDB security administrator and run:

```sql
DROP USER cutwise_dashboard CASCADE;
```

This drops only the dedicated dashboard account; it does not drop project tables, roles, or audit evidence.
