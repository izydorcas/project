# Phase III — Oracle PDB setup

**Student:** Dorcas Izabayo · **ID:** 28870 · **Group:** B (Tuesday)
**Project:** CutWise Project

Phase III creates the project pluggable database (PDB), its local admin user, the three required tablespaces, the tablespace quotas, and the verification evidence.

## Execution status

The scripts were run successfully on 13 December 2026 against the local Oracle AI Database Free 26ai container (`gvenzl/oracle-free:23.26.4-slim-faststart`). The PDB is `b_28870_dorcas_cutwise_db`; it is open read/write and its open state is saved. The admin user is `dorcas_admin` and has the DBA role in the PDB.

The measured database archive mode is **ARCHIVELOG** and its role is **PRIMARY**. ARCHIVELOG was enabled on this local CDB after configuring a 10 GB recovery area and restarting the database in MOUNT mode. The data, index, and temporary tablespaces and their quotas match the Phase III brief. Full results are in `../../screenshots/phase3_verification.txt`.

The brief specifies a first-name-only password for this lab. The local PDB admin account follows that convention. Do not reuse that password elsewhere or commit passwords to the repository.

## Configuration and evidence

| Brief task | Result | Evidence |
|---|---|---|
| 1. Create PDB | Created, open read/write, saved state `OPEN` | `01_pdb_created.png` |
| 2. PDB admin | `DORCAS_ADMIN` connected to the project PDB; DBA role granted | `02_admin_connected.png` |
| 3. Tablespaces | Data 100M, index 50M, temp 50M; 10M autoextend increments; requested maxima | `03_tablespaces_sizes.png` |
| 3. Admin defaults and quotas | `CUTWISE_DATA`, `CUTWISE_TEMP`, unlimited data/index quotas | `04_user_defaults_quotas.png` |
| 4. Archive logging | Actual CDB status: `ARCHIVELOG`, `PRIMARY` | `05_archive_log_mode.png` |
| 5. Management UI | HTTPS port 5570 recorded; EM Express is desupported in 26ai. Use SQL Developer's DBA panel. | `06_dba_panel.png` |
| 6. Verification | All required checks spooled from SQL*Plus | `phase3_verification.txt`, `07_verification_output.png` |

Oracle documents that EM Express is desupported in AI Database 26ai; the script records the requested port but does not claim an EM Express page is available. See [Oracle's 26ai desupported-features guide](https://docs.oracle.com/en/database/oracle/oracle-database/26/upgrd/oracle-database-changes-deprecations-desupports.html).

## Script files

1. `01_create_pdb.sql` — creates, opens, and saves the project PDB. It prompts for the lab admin password without displaying it.
2. `02_create_user.sql` — grants the PDB admin the local DBA role.
3. `03_tablespaces.sql` — creates the data, index, and temporary tablespaces and configures defaults and quotas.
4. `04_archive_log.sql` — reports CDB archive mode and explains why it is a CDB-level setting. Change steps are comments only.
5. `05_verify.sql` — checks the PDB, user, tablespace files and quotas, requested HTTPS port, and archive mode. It writes `../../screenshots/phase3_verification.txt` when run from this folder.

## Local container connection

The database container is named `cutwise-oracle`. To open SQL*Plus as SYSDBA:

```bash
docker exec -it -u oracle cutwise-oracle bash -lc 'sqlplus / as sysdba'
```

The PDB service is `b_28870_dorcas_cutwise_db`, on `localhost:1521`. The Docker database files are kept in the `cutwise-oracle-data` volume. The container is bound to localhost only.

## Re-running the scripts

The PDB and tablespaces already exist, so do not rerun scripts 01–03 on this configured instance. To rerun verification, copy the setup files into the container and run script 05 from its setup directory:

```bash
docker exec cutwise-oracle mkdir -p /tmp/cutwise/phase3/database/setup /tmp/cutwise/phase3/screenshots
docker cp phase3/database/setup/. cutwise-oracle:/tmp/cutwise/phase3/database/setup/
docker exec -it -u oracle --workdir /tmp/cutwise/phase3/database/setup cutwise-oracle sqlplus / as sysdba
```

Then run `@05_verify.sql`. Copy the generated spool file back with:

```bash
docker cp cutwise-oracle:/tmp/cutwise/phase3/screenshots/phase3_verification.txt phase3/screenshots/phase3_verification.txt
```

## Oracle references

- [CREATE PLUGGABLE DATABASE](https://docs.oracle.com/en/database/oracle/oracle-database/26/sqlrf/CREATE-PLUGGABLE-DATABASE.html)
- [Oracle AI Database 26ai desupported features](https://docs.oracle.com/en/database/oracle/oracle-database/26/upgrd/oracle-database-changes-deprecations-desupports.html)
- [DBMS_XDB_CONFIG](https://docs.oracle.com/en/database/oracle/oracle-database/26/arpls/DBMS_XDB_CONFIG.html)
