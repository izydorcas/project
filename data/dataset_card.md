# Dataset card - UCI garment employee productivity

| Field | Details |
|---|---|
| Source | UCI Machine Learning Repository, https://archive.ics.uci.edu/dataset/597/productivity |
| Citation | UCI Machine Learning Repository. (2020). *Productivity Prediction of Garment Employees*. https://doi.org/10.24432/C51S6D |
| License | Creative Commons Attribution 4.0 International (CC BY 4.0) |
| Raw file | `data/raw/garments_worker_productivity.csv`, extracted byte-for-byte from the downloaded UCI ZIP; no content edits |
| Format / size | CSV, 94,933 bytes (about 92.7 KB) |
| Collected by this project | 2026-12-12 (downloaded from the source) |
| Record meaning | One daily production observation for one garment department/team |
| Source count | 1,197 data records, 15 columns (above the 500-record minimum) |
| Identifying data | No personal names, phone numbers or ID numbers occur in the source fields |

## Initial quality check (before cleaning)

Counts below were calculated against the untouched CSV. No source values were cleaned or changed during this quality review. These findings become the later loading and cleaning checklist.

- Exact duplicate rows: 0 of 1,197.
- Candidate key `(date, normalized department, team)` duplicates: 0.
- Missing values: 506, all in `wip`; the other 14 fields each have 0 missing values.
- Raw department spellings/whitespace variants: `sweing` (691), `finishing ` (257), `finishing` (249): 3 raw values. The planned clean mapping is `sweing` → `sewing` and trim `finishing ` → `finishing`; do not edit these values in the raw file.
- Date strings: 0 invalid among 1,197; format `M/D/YYYY`; range 2015-01-01 through 2015-03-11.
- Weekday text vs weekday calculated from date: 0 mismatches.
- Numeric parsing failures among nonblank numeric fields: 0.
- Negative numeric values: 0.
- `targeted_productivity` outside 0–1: 0.
- `actual_productivity` above 1: 37 (maximum 1.1204375); below 0: 0. This conflicts with the source description's stated 0–1 range. Preserve the measured values and investigate; do not cap them or reject their rows.
- `wip` blank means missing/unknown in this source; do not silently convert it to zero.

## Scope limitation

This is a real garment production benchmark, not workshop material tracking. It contains no roll IDs, fabric/leather quantity, pattern cutting yield, reusable offcut quantity, scrap mass or batch material cost. It provides context for WIP/productivity and a real dataset for Phase II normalization, but it cannot populate CutWise's operational roll/cut/offcut tables. Capture those facts from a workshop with permission.
