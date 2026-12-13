# Phase II - logical data dictionary (3NF)

This is the logical design. It intentionally omits Oracle data types and sizes; those belong to Phase IV in [physical data dictionary](../../../phase4/docs/design/data_dictionary.md). “Required” means the value must exist on every row. Keys are named as logical business keys here; the Oracle implementation may use surrogate primary keys and retain these as unique constraints.

## UCI benchmark model

| Entity | Attribute | Meaning | Required? | Key / uniqueness |
|---|---|---|---|---|
| DEPARTMENT | department_name | Clean department label (`sewing`, `finishing`). | Yes | PK; unique |
| PRODUCTION_TEAM | department_name | Department that owns this team number. | Yes | PK part; FK → DEPARTMENT |
|  | team_no | Team number, only unique within its department. | Yes | PK part; UQ with department_name |
| PRODUCTION_DAY | production_date | Calendar date of the source observation. | Yes | PK; unique |
|  | quarter_name | Source quarter label for this date. | Yes | - |
|  | weekday_name | Source weekday string, retained to validate against date. | Yes | - |
| PRODUCTIVITY_OBSERVATION | production_date | Date of the team's observation. | Yes | PK part; FK → PRODUCTION_DAY |
|  | department_name | Team's department. | Yes | PK part; FK part of PRODUCTION_TEAM |
|  | team_no | Observed team number. | Yes | PK part; FK part of PRODUCTION_TEAM |
|  | targeted_productivity | Authority's target productivity ratio. | Yes | - |
|  | smv | Standard Minute Value for work. | Yes | - |
|  | wip | Work in progress count; blank source stays unknown. | No | - |
|  | over_time | Team overtime measure in minutes per source definition. | Yes | - |
|  | incentive | Incentive amount in BDT. | Yes | - |
|  | idle_time | Reported idle time measure. | Yes | - |
|  | idle_men | Reported count of idle workers. | Yes | - |
|  | no_of_style_change | Style changes for that team/date. | Yes | - |
|  | no_of_workers | Worker count; retain fractional source values. | Yes | - |
|  | actual_productivity | Measured productivity; 37 source values exceed 1, so retain and investigate rather than truncate. | Yes | Nonnegative in source.

**Grain and key:** one observation for a date + department + team. The source scan found 0 duplicate combinations among 1,197 rows.

## CutWise operational model

These entities model the requested workshop workflow; they will only contain real workshop facts when collected. The public benchmark does not populate them.

| Entity | Attribute | Meaning | Required? | Key / uniqueness |
|---|---|---|---|---|
| MATERIAL_TYPE | material_type_code | Internal code for a fabric/leather material class and its measurement unit. | Yes | PK; unique |
|  | material_name | Human-readable material class. | Yes | UQ |
|  | material_kind | FABRIC, LEATHER or OTHER. | Yes | - |
|  | base_unit | Unit used for all quantities of this material type. | Yes | - |
| MATERIAL_ROLL | roll_code | Workshop/barcode roll identifier. | Yes | PK; unique |
|  | material_type_code | Material and quantity unit for the roll. | Yes | FK → MATERIAL_TYPE |
|  | received_on | Receipt date. | Yes | - |
|  | received_qty | Original quantity received. | Yes | > 0 |
|  | available_qty | Remaining quantity not yet issued. | Yes | 0 through received_qty |
|  | unit_cost | Purchase cost per base unit. | Yes | >= 0 |
|  | roll_status | OPEN, EMPTY or HOLD. | Yes | - |
| PRODUCT | product_code | Internal apparel/bag style code. | Yes | PK; unique |
|  | product_name | Human-readable style name. | Yes | - |
|  | product_kind | APPAREL, BAG or OTHER. | Yes | - |
|  | scrap_limit_pct | Approved maximum batch scrap percentage before alert. | Yes | 0–100 |
| PATTERN | pattern_code | Pattern design identifier. | Yes | PK part |
|  | version_no | Revision of a pattern. | Yes | PK part; unique with pattern_code |
|  | product_code | Product made using the pattern. | Yes | FK → PRODUCT |
|  | effective_from | Start date for this version. | Yes | - |
|  | effective_to | Optional end date for this version. | No | Must not precede effective_from |
| PRODUCTION_BATCH | batch_code | Workshop batch/order code. | Yes | PK; unique |
|  | product_code | Product produced by this batch. | Yes | FK → PRODUCT |
|  | default_pattern_code + version_no | Optional suggested pattern version. | No | Composite FK → PATTERN |
|  | planned_units | Pieces planned for the batch. | Yes | > 0 |
|  | completed_units | Accepted/completed pieces to date. | Yes | 0 through planned_units |
|  | started_on | Batch start date. | Yes | - |
|  | batch_status | PLANNED, CUTTING, ASSEMBLY, COMPLETE or CANCELLED. | Yes | - |
| CUTTING_RUN | cutting_run_ref | Unique cutting event reference. | Yes | PK; unique |
|  | batch_code | Batch receiving the cut output. | Yes | FK → PRODUCTION_BATCH |
|  | roll_code | Material roll consumed by the cut. | Yes | FK → MATERIAL_ROLL |
|  | pattern_code + version_no | Actual pattern version used. | Yes | Composite FK → PATTERN |
|  | cut_at | Time of cutting measurement. | Yes | - |
|  | material_issued_qty | Input quantity in the material's base unit. | Yes | > 0 |
|  | product_yield_qty | Quantity incorporated into usable products. | Yes | >= 0 |
|  | recovered_offcut_qty | Reusable remainder, separate from scrap. | Yes | >= 0 |
|  | scrap_qty | Unusable remainder. | Yes | >= 0 |
|  | cut_units | Pieces cut in this event. | Yes | > 0 |
| OFFCUT | offcut_code | Label/barcode for a recoverable remainder. | Yes | PK; unique |
|  | cutting_run_ref | Cut event where the remainder was found. | Yes | FK → CUTTING_RUN |
|  | recovered_qty | Quantity available for possible reuse. | Yes | > 0 |
|  | reserved_qty | Quantity held for a future job. | Yes | 0 through recovered_qty |
|  | recovered_at | Time offcut was measured/labelled. | Yes | - |
|  | offcut_status | AVAILABLE, RESERVED, USED or DISCARDED. | Yes | - |
| ASSEMBLY_EVENT | event_ref | Unique WIP stage event. | Yes | PK; unique |
|  | batch_code | Batch moving through this stage. | Yes | FK → PRODUCTION_BATCH |
|  | stage_code | PREP, SEWING, FINISHING, QC or PACKED. | Yes | - |
|  | event_at | Stage event time. | Yes | - |
|  | units_in | Units entering the stage. | Yes | >= 0 |
|  | units_out | Units leaving, when known. | No | 0 through units_in |
|  | notes | Short operational context, without personal data. | No | - |
| WASTAGE_ALERT | alert_ref | Unique alert record. | Yes | PK; unique |
|  | cutting_run_ref | Cut event associated with the threshold crossing. | Yes | FK → CUTTING_RUN; unique per cut |
|  | batch_code | Batch whose measured scrap crossed its limit. | Yes | FK → PRODUCTION_BATCH |
|  | scrap_pct | Batch scrap percentage when the alert was raised. | Yes | - |
|  | threshold_pct | Product threshold that was crossed. | Yes | - |
|  | created_at | Alert creation time. | Yes | - |
|  | alert_status | OPEN, REVIEWED or CLOSED. | Yes | - |

## Logical relationships and delete decisions

| Parent | Child | Cardinality and optionality | Delete rule |
|---|---|---|---|
| DEPARTMENT | PRODUCTION_TEAM | One department has zero or many teams; each team has exactly one department. | Restrict while teams exist |
| PRODUCTION_DAY | PRODUCTIVITY_OBSERVATION | One day has zero or many observations; each observation has exactly one day. | Restrict while observations exist |
| PRODUCTION_TEAM | PRODUCTIVITY_OBSERVATION | One team has zero or many observations; each observation has exactly one team. | Restrict while observations exist |
| MATERIAL_TYPE | MATERIAL_ROLL | One material type has zero or many rolls; each roll has exactly one type. | Restrict while rolls exist |
| PRODUCT | PATTERN | One product has zero or many pattern versions; each pattern belongs to one product. | Restrict while patterns exist |
| PRODUCT | PRODUCTION_BATCH | One product has zero or many batches; each batch is for one product. | Restrict to preserve production history |
| PATTERN | PRODUCTION_BATCH (default pattern) | One pattern may be default for zero or many batches; a batch has zero or one default pattern. | Set batch reference to NULL if retired |
| PRODUCTION_BATCH | CUTTING_RUN | One batch has zero or many cuts; each cut belongs to one batch. | Cascade only for erroneous/test batch deletion |
| MATERIAL_ROLL | CUTTING_RUN | One roll has zero or many cuts; each cut consumes one roll. | Restrict to preserve traceability |
| PATTERN | CUTTING_RUN | One pattern version has zero or many cuts; each cut uses one version. | Restrict to preserve traceability |
| CUTTING_RUN | OFFCUT | One cut has zero or many recovered offcuts; each offcut comes from one cut. | Cascade with source cut |
| PRODUCTION_BATCH | ASSEMBLY_EVENT | One batch has zero or many stage events; each event belongs to one batch. | Cascade with batch |
| CUTTING_RUN | WASTAGE_ALERT | One cut has zero or one alert record; each alert references one cut. | Cascade with source cut |
| PRODUCTION_BATCH | WASTAGE_ALERT | One batch has zero or many alerts; each alert references one batch. | Cascade with batch |

The source file contains no reliable operational offcut data, so the operational relationships are proposed from the project scope and must be confirmed during workshop process observation. See [normalization.md](normalization.md) for the source decomposition and evidence.
