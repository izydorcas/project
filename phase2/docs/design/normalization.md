# Phase II - data sourcing and normalization

## Source, grain and quality findings

The raw source is the untouched UCI *Productivity Prediction of Garment Employees* CSV in `data/raw/`. It has **1,197 records and 15 fields**, exceeding the 500-record minimum. One record represents one department team's production observation for one day. The source quality counts, license, size, collection date, and field inventory are in the [dataset card](../../data/dataset_card.md).

The source has **no repeating groups or nested values**, so UNF and 1NF have the same row values. The candidate observation key is `(production_date, department_name, team_no)`. The complete scan found no duplicate combinations after department whitespace and the `sweing` spelling are normalized for key checking. The untouched CSV retains the original values. The benchmark contains no fabric or leather roll, cutting-yield, reusable-offcut, scrap, or batch-cost measurements. The separate CutWise operational model is a proposed design for the workshop problem and requires real workshop data.

## Normalization result at a glance

| Form | Result | Dependency or change |
|---|---|---|
| UNF | Original wide CSV row | No repeating group exists in the source. |
| 1NF | Same 15 atomic fields, one row per date/team observation | No split is needed; values are atomic. |
| 2NF | `PRODUCTION_DAY`, `PRODUCTION_TEAM`, and `PRODUCTIVITY_OBSERVATION` | Move quarter and weekday because `production_date -> quarter, weekday` is a partial dependency of the composite observation key. |
| 3NF | The above relations plus a canonical `DEPARTMENT` lookup for implementation | No transitive dependency was found in the supplied attributes. The lookup controls department naming; it is not falsely presented as a transitive-dependency removal. |

The benchmark decomposes into four source-supported related tables. The separate CutWise logical design has nine proposed operational entities to cover the requested workshop workflow. The benchmark cannot populate those entities.

<div class="page-break"></div>

## UNF - raw source, 3 real rows

The original data is already a flat CSV. To keep the sample readable in print, the same three real source rows are shown in three compact panels. `O1`-`O3` are display labels linking the panels; they are not source fields or a data transformation. `finishing␠` marks the trailing space in the raw department value, and *(blank)* is the source WIP value.

**Source identity and calendar fields**

| Record | date | quarter | department | day | team |
|---|---|---|---|---|---:|
| O1 | 1/1/2015 | Quarter1 | sweing | Thursday | 8 |
| O2 | 1/1/2015 | Quarter1 | finishing␠ | Thursday | 1 |
| O3 | 1/1/2015 | Quarter1 | sweing | Thursday | 11 |

**Source production fields**

| Record | targeted_productivity | smv | wip | over_time | incentive | actual_productivity |
|---|---:|---:|---:|---:|---:|---:|
| O1 | 0.8 | 26.16 | 1108 | 7080 | 98 | 0.940725424 |
| O2 | 0.75 | 3.94 | *(blank)* | 960 | 0 | 0.8865 |
| O3 | 0.8 | 11.41 | 968 | 3660 | 50 | 0.800570492 |

**Source staffing and interruption fields**

| Record | idle_time | idle_men | no_of_style_change | no_of_workers |
|---|---:|---:|---:|---:|
| O1 | 0 | 0 | 0 | 59 |
| O2 | 0 | 0 | 0 | 8 |
| O3 | 0 | 0 | 0 | 30.5 |

**UNF → 1NF:** No repeating-group split is needed because the downloaded file contains one row per observation and atomic fields. Keep the raw file unchanged; do not invent a repeating group just to show a split.

<div class="page-break"></div>

## 1NF - one atomic observation per row, 3 real rows

The panels show the same three real observations with atomic fields. `O1`-`O3` are display labels only; they map to the full date + department + team key shown in the identity panel. The panels are split for page width and are not separate database tables. Empty WIP remains NULL.

**Identity and date fields**

| Record | Date | Department (source spelling) | Team | Quarter | Weekday |
|---|---|---|---:|---|---|
| O1 | 2015-01-01 | sweing | 8 | Quarter1 | Thursday |
| O2 | 2015-01-01 | finishing␠ | 1 | Quarter1 | Thursday |
| O3 | 2015-01-01 | sweing | 11 | Quarter1 | Thursday |

**Production measures**

| Record | Target | SMV | WIP | Overtime (min) | Incentive (BDT) | Actual productivity |
|---|---:|---:|---:|---:|---:|---:|
| O1 | 0.8 | 26.16 | 1108 | 7080 | 98 | 0.940725424 |
| O2 | 0.75 | 3.94 | NULL | 960 | 0 | 0.8865 |
| O3 | 0.8 | 11.41 | 968 | 3660 | 50 | 0.800570492 |

**Staffing and interruption measures**

| Record | Idle time | Idle men | Style changes | Workers |
|---|---:|---:|---:|---:|
| O1 | 0 | 0 | 0 | 59 |
| O2 | 0 | 0 | 0 | 8 |
| O3 | 0 | 0 | 0 | 30.5 |

## 2NF - remove partial dependencies, 3–5 actual rows per relation

The 1NF composite key is `(production_date, department_name, team_no)`. The source shows `production_date → quarter, weekday`, so day attributes depend on only part of the composite observation key. Move them to `PRODUCTION_DAY`. Department/team identifies the production team within its department, so keep that pair as the team key. Measurements remain dependent on the full date + department + team observation key.

**Split made:** `PRODUCTION_DAY(production_date, quarter_name, weekday_name)` removes the partial dependency of quarter/day labels on only the date component of the observation key. The observation still carries date and team keys, plus measurements.

`PRODUCTION_DAY` sample:

| production_date | quarter_name | weekday_name |
|---|---|---|
| 2015-01-01 | Quarter1 | Thursday |
| 2015-01-03 | Quarter1 | Saturday |
| 2015-01-04 | Quarter1 | Sunday |

`PRODUCTION_TEAM` sample:

| department_name (key part) | team_no (key part) |
|---|---:|
| sweing | 8 |
| finishing  | 1 |
| sweing | 11 |

`PRODUCTIVITY_OBSERVATION` sample (two display panels for the same relation):

| Date | Department | Team | Target | SMV | WIP | Overtime (min) |
|---|---|---:|---:|---:|---:|---:|
| 2015-01-01 | sweing | 8 | 0.8 | 26.16 | 1108 | 7080 |
| 2015-01-01 | finishing␠ | 1 | 0.75 | 3.94 | NULL | 960 |
| 2015-01-01 | sweing | 11 | 0.8 | 11.41 | 968 | 3660 |

| Date | Department | Team | Incentive (BDT) | Idle time | Idle men | Style changes | Workers | Actual productivity |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| 2015-01-01 | sweing | 8 | 98 | 0 | 0 | 0 | 59 | 0.940725424 |
| 2015-01-01 | finishing␠ | 1 | 0 | 0 | 0 | 0 | 8 | 0.8865 |
| 2015-01-01 | sweing | 11 | 50 | 0 | 0 | 0 | 30.5 | 0.800570492 |

## 3NF - remove transitive dependencies, 3–5 actual rows per relation where available

After the 2NF split, the supplied attributes reveal **no nontrivial transitive dependency**: the source provides no department attributes beyond its name. Therefore, no dependency-based split is required to reach 3NF; the measured relations are already in 3NF under the observed dependencies. To provide a canonical place for the cleaned department names, the logical design adds a `DEPARTMENT` lookup referenced by `PRODUCTION_TEAM`. This is a reference-data design choice, not a claimed transitive-dependency removal.

**2NF → 3NF:** No measured fact is moved, because no transitive dependency was found. The `DEPARTMENT` lookup centralizes the two cleaned labels (`sewing`, `finishing`) and supports consistent references. The source has only two distinct department values, so the lookup correctly shows two real rows rather than inventing a third.

`DEPARTMENT` sample (two distinct clean values in source):

| department_name |
|---|
| sewing |
| finishing |

`PRODUCTION_TEAM` sample after label cleaning:

| department_name | team_no |
|---|---:|
| sewing | 8 |
| finishing | 1 |
| sewing | 11 |

`PRODUCTION_DAY` sample:

| production_date | quarter_name | weekday_name |
|---|---|---|
| 2015-01-01 | Quarter1 | Thursday |
| 2015-01-03 | Quarter1 | Saturday |
| 2015-01-04 | Quarter1 | Sunday |

`PRODUCTIVITY_OBSERVATION` sample. The three panels below show the same three normalized observations; they are split only to fit the page. `O1`-`O3` are display labels, and each maps to its date + department + team key. All measured fields remain in this one relation.

**Observation key and core measures**

| Record | Production date | Department | Team | Target | SMV | WIP |
|---|---|---|---:|---:|---:|---:|
| O1 | 2015-01-01 | sewing | 8 | 0.8 | 26.16 | 1108 |
| O2 | 2015-01-01 | finishing | 1 | 0.75 | 3.94 | NULL |
| O3 | 2015-01-01 | sewing | 11 | 0.8 | 11.41 | 968 |

**Production measures**

| Record | Overtime (min) | Incentive (BDT) | Actual productivity |
|---|---:|---:|---:|
| O1 | 7080 | 98 | 0.940725424 |
| O2 | 960 | 0 | 0.8865 |
| O3 | 3660 | 50 | 0.800570492 |

**Staffing and interruption measures**

| Record | Idle time | Idle men | Style changes | Workers |
|---|---:|---:|---:|---:|
| O1 | 0 | 0 | 0 | 59 |
| O2 | 0 | 0 | 0 | 8 |
| O3 | 0 | 0 | 0 | 30.5 |

The benchmark model has four source-supported related entities. The project's logical model also includes the CutWise operational entities (`MATERIAL_TYPE`, `MATERIAL_ROLL`, `PRODUCT`, `PATTERN`, `PRODUCTION_BATCH`, `CUTTING_RUN`, `OFFCUT`, `ASSEMBLY_EVENT`, `WASTAGE_ALERT`) to meet the workshop application's scope. These are not populated from the benchmark; validate them against actual workshop process/data collection.

## Raw-field mapping and conversion checklist

| Raw field | 3NF target | Conversion / cleaning required in Phase IV |
|---|---|---|
| date | PRODUCTION_DAY.production_date | Text `M/D/YYYY` → DATE |
| quarter | PRODUCTION_DAY.quarter_name | Trim text; preserve source quarter category |
| day | PRODUCTION_DAY.weekday_name | Trim; date/weekday mismatch count is 0 |
| department | DEPARTMENT.department_name; PRODUCTION_TEAM key | Trim; map `sweing` → `sewing` (691 rows), trim 257 `finishing ` values to `finishing`; 249 are already clean |
| team | PRODUCTION_TEAM.team_no | Text → NUMBER; team number is not unique without department |
| targeted_productivity | PRODUCTIVITY_OBSERVATION.target_productivity | Text → NUMBER; 0 values are outside 0–1 |
| smv | PRODUCTIVITY_OBSERVATION.smv | Text → NUMBER |
| wip | PRODUCTIVITY_OBSERVATION.wip | Blank → NULL (506); otherwise text → NUMBER |
| over_time | PRODUCTIVITY_OBSERVATION.overtime_minutes | Text → NUMBER; source documents minutes |
| incentive | PRODUCTIVITY_OBSERVATION.incentive_bdt | Text → NUMBER; currency is BDT |
| idle_time | PRODUCTIVITY_OBSERVATION.idle_time | Text → NUMBER; retain source measure and confirm unit interpretation |
| idle_men | PRODUCTIVITY_OBSERVATION.idle_men | Text → NUMBER |
| no_of_style_change | PRODUCTIVITY_OBSERVATION.style_change_count | Text → whole NUMBER |
| no_of_workers | PRODUCTIVITY_OBSERVATION.worker_count | Text → NUMBER; preserve fractional values |
| actual_productivity | PRODUCTIVITY_OBSERVATION.actual_productivity | Text → NUMBER; 37 values exceed 1 (max 1.1204375), so do not add an upper-bound check or cap values |

The CutWise operational tables need a separate anonymized and authorized workshop dataset card, quality report, raw-field mapping and normalization evidence once the workshop records are collected.


## One-record trace for the in-class explanation

This example follows the first untouched source row through the cleaned 3NF design. The raw CSV remains unchanged. Text cleanup and date/number conversion are planned for the later loading step.

| Raw field and value | 3NF destination | Stored value / treatment |
|---|---|---|
| `date = 1/1/2015` | `PRODUCTION_DAY.production_date`; observation FK | `2015-01-01` after text-to-date conversion |
| `quarter = Quarter1` | `PRODUCTION_DAY.quarter_name` | `Quarter1` |
| `day = Thursday` | `PRODUCTION_DAY.weekday_name` | `Thursday` (matches the date) |
| `department = sweing` | `DEPARTMENT.department_name`; team FK | `sewing` after spelling cleanup |
| `team = 8` | `PRODUCTION_TEAM.team_no`; observation FK | Team `8` within department `sewing` |
| `targeted_productivity = 0.8` | `PRODUCTIVITY_OBSERVATION.targeted_productivity` | `0.8` |
| `smv = 26.16` | `PRODUCTIVITY_OBSERVATION.smv` | `26.16` |
| `wip = 1108` | `PRODUCTIVITY_OBSERVATION.wip` | `1108` |
| `over_time = 7080` | `PRODUCTIVITY_OBSERVATION.overtime_minutes` | `7080` minutes |
| `incentive = 98` | `PRODUCTIVITY_OBSERVATION.incentive_bdt` | `98` BDT |
| `idle_time = 0` | `PRODUCTIVITY_OBSERVATION.idle_time` | `0` (source measure; unit not specified in metadata) |
| `idle_men = 0` | `PRODUCTIVITY_OBSERVATION.idle_men` | `0` |
| `no_of_style_change = 0` | `PRODUCTIVITY_OBSERVATION.style_change_count` | `0` |
| `no_of_workers = 59` | `PRODUCTIVITY_OBSERVATION.worker_count` | `59` |
| `actual_productivity = 0.940725424` | `PRODUCTIVITY_OBSERVATION.actual_productivity` | `0.940725424` |

The observation row points to one production day and one department/team. The quarter and weekday are stored once for the date; team measurements remain with the date-team observation. This trace covers every raw field in the selected record.
