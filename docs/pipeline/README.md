# CutWise data pipeline

The diagram traces the actual UCI benchmark from its raw CSV to the Phase IV normalized tables, then shows how Phase V business logic, Phase VI auditing, and the Phase VII live monitor build on the PDB. It labels the source license and file size, Phase II quality counts, PDB/admin/tablespaces, cleaning decisions, PL/SQL responsibilities, access control, and final user-visible results.

The benchmark does not contain textile rolls, cutting yield, scrap, offcuts, or cost. The nine workshop tables remain empty until verified workshop measurements are collected. The diagram does not imply those facts came from the UCI data.

- Final image required by the brief: [`data_pipeline.png`](data_pipeline.png)
- Editable diagrams.net source: [`data_pipeline.drawio`](data_pipeline.drawio)
- Renderer source: [`render_pipeline.py`](render_pipeline.py)

Phase 0 selection documentation was not present in this workspace; the source selection is therefore labelled as undocumented rather than attributed to a missing Phase 0 artifact.
