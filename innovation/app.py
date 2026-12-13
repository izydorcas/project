# Name: Dorcas Izabayo | Student ID: 28870 | Group: B (Tuesday)
# Project: CutWise Project | Phase VII

"""CutWise live security and productivity dashboard.

Read-only Streamlit application. Business rules remain in Oracle PL/SQL;
this application only selects from Phase IV views and the Phase VI audit log.
"""

from __future__ import annotations

import os
from datetime import date, datetime, time, timedelta
from typing import Any

import oracledb
import pandas as pd
import streamlit as st


st.set_page_config(
    page_title="CutWise Live Monitor",
    page_icon="🧵",
    layout="wide",
    initial_sidebar_state="expanded",
)


def _setting(name: str, default: str = "") -> str:
    """Read a setting from the environment, then Streamlit's local secrets."""
    value = os.getenv(f"CUTWISE_DB_{name.upper()}")
    if value:
        return value
    try:
        return str(st.secrets["database"].get(name, default))
    except (FileNotFoundError, KeyError, AttributeError):
        return default


def _connect() -> oracledb.Connection:
    user = _setting("user")
    password = _setting("password")
    host = _setting("host", "127.0.0.1")
    port = _setting("port", "1521")
    service = _setting("service", "b_28870_dorcas_cutwise_db")
    if not user or not password:
        raise RuntimeError("database credentials are not configured")
    return oracledb.connect(
        user=user,
        password=password,
        dsn=f"{host}:{port}/{service}",
        tcp_connect_timeout=5,
    )


def _dataframe(
    cursor: oracledb.Cursor, sql: str, binds: dict[str, Any] | None = None
) -> pd.DataFrame:
    cursor.execute(sql, binds or {})
    names = [column[0].lower() for column in cursor.description or []]
    return pd.DataFrame(cursor.fetchall(), columns=names)


st.title("CutWise Live Monitor")
st.caption("Live Oracle PDB security events and garment productivity results")

try:
    connection = _connect()
except RuntimeError:
    st.info(
        "Database credentials are not configured. Follow the connection steps in "
        "innovation/README.md; the dashboard does not display sample data."
    )
    st.stop()
except oracledb.Error as exc:
    st.error(
        "Could not connect to the configured Oracle PDB. Check that the PDB is open, "
        "the connection settings are correct, and the dashboard user has its read-only role. "
        f"Oracle driver error type: {type(exc).__name__}."
    )
    st.stop()

try:
    with connection.cursor() as cursor:
        identity = _dataframe(
            cursor,
            """SELECT SYS_CONTEXT('USERENV','DB_NAME') AS database_name,
                      SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name,
                      SYS_CONTEXT('USERENV','SESSION_USER') AS database_user
                 FROM dual""",
        )
        server_today = _dataframe(
            cursor, "SELECT TRUNC(SYSDATE) AS server_date FROM dual"
        ).iloc[0, 0]
finally:
    connection.close()

if identity.empty:
    st.error("Oracle returned no session identity.")
    st.stop()

server_date = server_today.date() if isinstance(server_today, datetime) else server_today
default_start = server_date - timedelta(days=90)

with st.sidebar:
    st.header("Filters")
    st.caption("Dates use the Oracle server clock.")
    from_date = st.date_input("From", value=default_start, max_value=server_date)
    to_date = st.date_input("Through", value=server_date, max_value=server_date)
    outcome = st.selectbox("Audit result", ["All", "DENIED", "ALLOWED"])
    row_limit = st.slider("Audit rows", min_value=25, max_value=500, value=100, step=25)
    st.divider()
    st.markdown("**Connection**")
    st.code(
        f"PDB: {identity.iloc[0]['pdb_name']}\n"
        f"User: {identity.iloc[0]['database_user']}",
        language="text",
    )
    st.caption("Read-only dashboard. Oracle roles and triggers remain authoritative.")

if from_date > to_date:
    st.error("The start date must be on or before the end date.")
    st.stop()

start_ts = datetime.combine(from_date, time.min)
end_ts = datetime.combine(to_date + timedelta(days=1), time.min)
binds: dict[str, Any] = {"start_ts": start_ts, "end_ts": end_ts}
result_filter = ""
if outcome != "All":
    result_filter = " AND result = :result"
    binds["result"] = outcome
binds["row_limit"] = row_limit

try:
    connection = _connect()
    try:
        with connection.cursor() as cursor:
            audit = _dataframe(
                cursor,
                f"""SELECT audit_id, database_user, event_time, policy_date,
                           table_name, operation, result, rows_affected
                      FROM (
                            SELECT audit_id, database_user, event_time, policy_date,
                                   table_name, operation, result, rows_affected
                              FROM dorcas_admin.phase6_audit_log
                             WHERE event_time >= :start_ts
                               AND event_time < :end_ts {result_filter}
                             ORDER BY event_time DESC, audit_id DESC
                           )
                     WHERE ROWNUM <= :row_limit""",
                binds,
            )
            daily_denied = _dataframe(
                cursor,
                """SELECT TRUNC(event_time) AS event_day,
                          database_user, COUNT(*) AS denied_count
                     FROM dorcas_admin.phase6_audit_log
                    WHERE result = 'DENIED'
                      AND event_time >= :start_ts AND event_time < :end_ts
                    GROUP BY TRUNC(event_time), database_user
                    ORDER BY event_day, database_user""",
                {"start_ts": start_ts, "end_ts": end_ts},
            )
            department_productivity = _dataframe(
                cursor,
                """SELECT department_name, observation_count,
                          avg_actual_productivity, avg_targeted_productivity,
                          total_overtime
                     FROM dorcas_admin.vw_productivity_by_department
                    ORDER BY department_name""",
            )
            daily_productivity = _dataframe(
                cursor,
                """SELECT production_date,
                          ROUND(AVG(actual_productivity), 4) AS avg_actual_productivity,
                          ROUND(AVG(targeted_productivity), 4) AS avg_targeted_productivity,
                          COUNT(*) AS observation_count
                     FROM dorcas_admin.vw_productivity_detail
                    GROUP BY production_date
                    ORDER BY production_date""",
            )
            observation_count = _dataframe(
                cursor,
                "SELECT COUNT(*) AS observation_count "
                "FROM dorcas_admin.vw_productivity_detail",
            ).iloc[0, 0]
            audit_counts = _dataframe(
                cursor,
                """SELECT COUNT(*) AS total_events,
                          SUM(CASE WHEN result='DENIED' THEN 1 ELSE 0 END) AS denied_events,
                          COUNT(DISTINCT database_user) AS database_users
                     FROM dorcas_admin.phase6_audit_log
                    WHERE event_time >= :start_ts AND event_time < :end_ts""",
                {"start_ts": start_ts, "end_ts": end_ts},
            ).fillna(0).iloc[0]
    finally:
        connection.close()
except oracledb.Error as exc:
    st.error(
        "The dashboard account could not read the Phase IV views or Phase VI audit log. "
        "Grant CUTWISE_AUDITOR_ROLE and confirm the selected date range. "
        f"Oracle driver error type: {type(exc).__name__}."
    )
    st.stop()

st.success(
    f"Connected to {identity.iloc[0]['pdb_name']} as {identity.iloc[0]['database_user']} · "
    f"Oracle date {server_date:%Y-%m-%d}"
)

views = ["Security monitor", "Productivity benchmark"]
requested_view = st.query_params.get("view", views[0])
if requested_view not in views:
    requested_view = views[0]
view = st.radio(
    "Dashboard view",
    views,
    index=views.index(requested_view),
    horizontal=True,
    label_visibility="collapsed",
)
if st.query_params.get("view") != view:
    st.query_params["view"] = view

if view == "Security monitor":
    metric1, metric2, metric3 = st.columns(3)
    metric1.metric("Audit events in date range", f"{int(audit_counts['total_events']):,}")
    metric2.metric("Denied actions", f"{int(audit_counts['denied_events']):,}")
    metric3.metric("Database users", f"{int(audit_counts['database_users']):,}")

    left, right = st.columns([1, 1])
    with left:
        st.subheader("Denied actions by user and day")
        if daily_denied.empty:
            st.info("No denied actions were recorded in this date range.")
        else:
            denied_chart = daily_denied.pivot(
                index="event_day", columns="database_user", values="denied_count"
            ).fillna(0)
            st.bar_chart(denied_chart)
    with right:
        st.subheader("Event results")
        if audit.empty:
            st.info("No audit events match the selected filters.")
        else:
            counts = audit["result"].value_counts().rename_axis("result").to_frame("events")
            st.bar_chart(counts)

    st.subheader("Latest audit records")
    if audit.empty:
        st.info("No audit records match the selected filters.")
    else:
        st.dataframe(audit, use_container_width=True, hide_index=True)

else:
    st.subheader("Real UCI garment productivity records in this PDB")
    st.caption(
        "These are the 2015 benchmark observations loaded in Phase IV. "
        "They do not measure CutWise material consumption, offcuts, or scrap."
    )
    st.metric("Loaded observations", f"{int(observation_count):,}")
    if department_productivity.empty:
        st.info("No benchmark productivity observations are loaded in this PDB.")
    else:
        st.bar_chart(
            department_productivity.set_index("department_name")[[
                "avg_actual_productivity", "avg_targeted_productivity"
            ]]
        )
        st.dataframe(department_productivity, use_container_width=True, hide_index=True)
    if not daily_productivity.empty:
        st.subheader("Daily productivity trend")
        st.line_chart(
            daily_productivity.set_index("production_date")[[
                "avg_actual_productivity", "avg_targeted_productivity"
            ]]
        )
