-- Name: Dorcas Izabayo | Student ID: 28870 | Group: B (Tuesday)
-- Project: CutWise Project | Phase VII
-- Run once while connected to the project PDB as its security administrator.
-- The password is entered hidden at the prompt and is never stored in this script.
SET ECHO OFF
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE
ACCEPT dashboard_password CHAR PROMPT 'Enter a new password for CUTWISE_DASHBOARD: ' HIDE
CREATE USER cutwise_dashboard IDENTIFIED BY "&dashboard_password";
GRANT CREATE SESSION TO cutwise_dashboard;
GRANT cutwise_auditor_role TO cutwise_dashboard;
UNDEFINE dashboard_password
PROMPT CUTWISE_DASHBOARD is created with only CREATE SESSION and CUTWISE_AUDITOR_ROLE.
