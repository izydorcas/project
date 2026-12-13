# CutWise research and source log

## Public benchmark

The project uses UCI's *Productivity Prediction of Garment Employees* dataset (DOI 10.24432/C51S6D), licensed CC BY 4.0. The untouched source file is `data/raw/garments_worker_productivity.csv`. The dataset card records source size, row/column counts, missing values, spelling variants, date checks, and the productivity values above 1 before any cleaning.

The benchmark provides garment-line productivity and staffing context. It does not measure CutWise roll inventory, cutting output, scrap, reusable offcuts, or workshop costs. Phase IV therefore keeps the benchmark model separate from workshop-operation tables.

## Project sources

- Phase II dataset card and normalization analysis: [`../../phase2/README.md`](../../phase2/README.md), [`../../phase2/data/dataset_card.md`](../../phase2/data/dataset_card.md).
- Database setup evidence: [`../../phase3/database/setup/README.md`](../../phase3/database/setup/README.md).
- Physical schema, loading, and validation: [`../../phase4/README.md`](../../phase4/README.md).
- Workflow code: [`../../phase5/README.md`](../../phase5/README.md).
- Security and audit implementation: [`../../phase6/README.md`](../../phase6/README.md).

Phase I user research and the student-authored process diagram are not present in this repository. They must be added by the student; the Phase I exam brief prohibits generative-AI creation or modification of that phase.
