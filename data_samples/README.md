# Data samples

These are small, **synthetic** illustrations of the JSON/Cypher shapes each
pipeline stage produces and consumes. They do not contain real extracted text
from any NRC or CNSC document — they exist only so you can see the expected
schema before generating real data by running the notebooks against your own
downloaded source PDFs (see `../DOCUMENT_SOURCES.md`).

| File | Illustrates the input/output of |
|---|---|
| `glossary_entry_sample.json` | Stage 2 glossary format consumed by `notebooks/02_glossary_matching/matcher.ipynb` |
| `term_match_sample.json` | Stage 2 output — a single matched term pair |
| `criteria_comparison_entry_sample.json` | Stage 3 input — one row of the GDC-vs-CNSC comparison table |
| `criteria_analysis_sample.json` | Stage 3 output — one category of Claude-generated nodes/relationships, before Neo4j load |
| `neo4j_export_sample.cypher` | Stage 3 output — the kind of Cypher statements the pipeline generates for graph load |

Once you run the real pipeline, your generated files will follow this same
shape but be much larger (the full run produces ~1,500+ glossary terms per
agency and ~26 design-criteria categories).
