# CutWise - Textile Cutting Yield and Offcut Recovery

## Project

**CutWise - Textile Cutting Yield and Offcut Recovery**

## Problem and objectives

Small apparel and handcrafted-bag workshops often record material use and cutting-room yield on paper. Unrecorded fabric and leather wastage makes it difficult to reconcile material issued per batch, usable output, reusable offcuts, scrap, work in progress, and material cost.

CutWise is designed to record material rolls, pattern cutting yields, assembly stages, and usable offcut recovery per batch. Its intended business rules flag scrap over an approved threshold and recalculate batch unit cost from recorded material use.

## Phase II report

The Phase II report is [Phase_II_CutWise_Report.pdf](Phase_II_CutWise_Report.pdf). It includes the source review, quality findings, normalization examples, logical data dictionary, and ERDs.

## Start here

| If you need to... | Open |
|---|---|
| Inspect the untouched source | [`data/raw/garments_worker_productivity.csv`](data/raw/garments_worker_productivity.csv) |
| Check source, license, record meaning, and pre-cleaning counts | [`data/dataset_card.md`](data/dataset_card.md) |
| Follow UNF → 1NF → 2NF → 3NF, see real sample rows, map all 15 fields, and trace one record | [`docs/design/normalization.md`](docs/design/normalization.md) |
| Review logical attributes, required fields, keys, and relationships | [`docs/design/data_dictionary.md`](docs/design/data_dictionary.md) |
| View the normalized UCI benchmark model | [`docs/design/benchmark_erd.png`](docs/design/benchmark_erd.png) · [`editable source`](docs/design/benchmark_erd.drawio) |
| View the proposed CutWise workshop model | [`docs/design/erd.png`](docs/design/erd.png) · [`editable source`](docs/design/erd.drawio) |

The benchmark ERD describes the four tables supported by the public CSV. The CutWise ERD describes nine proposed workshop entities; their records must come from authorized workshop measurements. The Phase II logical design describes batch-level wastage alerts; Phase IV refined this to alerts tied to individual cutting runs. Phase IV adds Oracle physical details such as column types, sizes, constraints, and surrogate keys in its [physical data dictionary](../phase4/docs/design/data_dictionary.md).

## Data source

The raw source is UCI's *Productivity Prediction of Garment Employees* dataset: [UCI dataset page](https://archive.ics.uci.edu/dataset/597/productivity). It is licensed under CC BY 4.0 and contains 1,197 records in 15 fields. See the [dataset card](data/dataset_card.md) and [untouched raw CSV](data/raw/garments_worker_productivity.csv).

This garment-production benchmark does not contain material-roll, cutting-yield, offcut, scrap, or batch-cost measurements. Real authorized workshop records are needed to populate CutWise operational data.

## Phase II design files

- [Normalization from UNF through 3NF](docs/design/normalization.md)
- [Logical data dictionary](docs/design/data_dictionary.md)
- [CutWise operational ERD](docs/design/erd.png) - [editable draw.io source](docs/design/erd.drawio)
- [UCI benchmark ERD](docs/design/benchmark_erd.png) - [editable draw.io source](docs/design/benchmark_erd.drawio)

## Phase II checklist

- Raw CSV is unchanged and contains 1,197 records (the brief requires at least 500).
- The dataset card reports source metadata and counted quality findings before cleaning.
- The normalization document shows UNF, 1NF, 2NF and 3NF, explains the observed dependencies, maps all 15 raw fields, and traces one complete record into the 3NF design.
- The logical data dictionary lists attributes, meanings, required status, keys, and uniqueness; ERDs show relationships, cardinality, and optionality in crow's-foot notation.

The source-supported benchmark model has four related tables. The separate CutWise operational model proposes nine entities for the workshop workflow; it needs real workshop records and validation and is not populated from the benchmark.


## Later phases

- [Phase III - Oracle PDB setup and execution evidence](../phase3/database/setup/README.md)
- [Phase IV - Tables, data loading and validation](../phase4/README.md)
- [Phase V - PL/SQL development](../phase5/README.md)
- [Phase VI - Advanced programming and auditing](../phase6/README.md)
