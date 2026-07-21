# NRC ↔ CNSC Regulatory Knowledge Graph Pipeline

Reproducible pipeline for aligning U.S. NRC and Canadian CNSC nuclear regulatory
terminology and design criteria, and building a Neo4j knowledge graph from the result.

This repo is a curated, "latest version only" extract of a larger research project.
Earlier iterations, dated experiment notebooks, `.ipynb_checkpoints`, and unrelated
material (the DIAMOND ontology subproject, NTR/MasterDocTracker reference trackers)
were intentionally left out — see **What was excluded** below.

**No data is included in this repository.** Source PDFs and all generated
intermediate/output files (glossaries, comparison JSON, Cypher exports) are
excluded so nothing of uncertain confidentiality gets pushed. See
[`DOCUMENT_SOURCES.md`](./DOCUMENT_SOURCES.md) for where to download the public
source documents, and [`data_samples/`](./data_samples) for small synthetic
examples of each file's expected schema. Running the notebooks end to end
regenerates everything locally under a `data/` folder (gitignored).

## Pipeline overview

```
Stage 1: PDF extraction
  raw regulatory PDFs  -->  structured JSON (sections, SVO triples, keywords)

Stage 2: Glossary matching
  NRC glossary + CNSC glossary  -->  exact + semantic (SentenceBERT) term matches

Stage 3: GDC vs. CNSC design-criteria knowledge graph (main track)
  NRC General Design Criteria (10 CFR 50 App. A) vs. CNSC REGDOC-2.5.2
    -->  Claude-assisted node/relationship extraction (STRICTER_THAN, BROADER_THAN, ...)
    -->  Neo4j graph load (+ glossary term nodes merged in)

Stage 4: RG 1.232 / ARDC knowledge graph (advanced reactor track)
  NRC Advanced Reactor Design Criteria (RG 1.232) structure/table
    -->  relationship extraction  -->  update pass  -->  Neo4j graph load

Stage 5: Visualization
  Neo4j graph  -->  stats + interactive HTML views (vis-network.js)
```

Stages 3 and 4 are parallel, independent tracks that both load into the same
Neo4j database: Stage 3 compares current-fleet design criteria, Stage 4 compares
advanced-reactor design criteria. Run whichever track(s) you need.

## Folder structure

```
DOCUMENT_SOURCES.md      Where to download the public source PDFs (not included)
data_samples/            Small synthetic examples of each file's schema (not real data)

notebooks/
  01_pdf_extraction/                    PDF -> structured JSON
  02_glossary_matching/                 Packaged term-matching module (own README/LICENSE)
  03_criteria_knowledge_graph/          GDC vs. CNSC comparison -> Neo4j (main track)
  04_rg1232_ardc_knowledge_graph/       RG 1.232 / ARDC comparison -> Neo4j (advanced reactor track)
  05_visualization/                     Graph stats and visualization

viz_assets/               Standalone HTML graph viewers + their JS/CSS dependencies (vis-network, tom-select)

requirements.txt
.env.example
.gitignore                Excludes data/, .env, caches, and checkpoints from version control
```

Running the notebooks creates a local `data/` folder (raw_documents/, glossaries/,
criteria_comparison/, rg1232_ardc/, graph_exports/) as a side effect — it's
gitignored so it never gets committed. See each notebook's top cell for its
exact expected input/output filenames.

## Setup

1. `python3 -m venv venv && source venv/bin/activate`
2. `pip install -r requirements.txt`
3. `python -m nltk.downloader punkt stopwords` (Stage 2 needs NLTK corpora)
4. `python -m spacy download en_core_web_sm` (Stage 5 uses spaCy)
5. Copy `.env.example` to `.env` and fill in:
   - `ANTHROPIC_API_KEY` — used by the Stage 3/4 Claude-assisted extraction notebooks
   - `NEO4J_URI`, `NEO4J_USER`, `NEO4J_PASSWORD` — a running Neo4j instance (local or Aura) for Stages 3-5
6. Download the source PDFs listed in `DOCUMENT_SOURCES.md` into `data/raw_documents/`.
7. Run notebooks in numeric order within each stage folder. Each notebook's input
   filename is set near the top of the file (e.g. `JSON_FILE_PATH = "..."`) — update
   paths if you relocate the `data/` folder.

## Run order

```
notebooks/01_pdf_extraction/0531_PDF to JSON hierarchical extraction.ipynb
notebooks/02_glossary_matching/matcher.ipynb
notebooks/03_criteria_knowledge_graph/01_node_rels_definition.ipynb
notebooks/03_criteria_knowledge_graph/02_neo4j_generation.ipynb
notebooks/03_criteria_knowledge_graph/03_cnsc_glossary_node_generation.ipynb
notebooks/03_criteria_knowledge_graph/04_usnrc_glossary_node_generation.ipynb
notebooks/04_rg1232_ardc_knowledge_graph/01_ardc_rels_extraction.ipynb
notebooks/04_rg1232_ardc_knowledge_graph/02_ardc_update.ipynb
notebooks/04_rg1232_ardc_knowledge_graph/03_neo4j_generation.ipynb
notebooks/05_visualization/visualization.ipynb
```

## Data provenance note

Source PDFs are official NRC/CNSC publications (NUREG-0711, 10 CFR 50 Appendix A,
REGDOC-2.5.2, RG 1.232, NUREG-0544). Links in `DOCUMENT_SOURCES.md` point to each
publisher's own site. Confirm you have the right to redistribute any *derived*
data you regenerate (extracted text, comparison tables) under your organization's
policy before publishing it elsewhere — this repo intentionally ships code and
document pointers only, not content extracted from the documents.

## Citation

This pipeline supports the following paper, submitted to the ASCE Construction
Research Congress (CRC) 2026. The official conference proceedings have not been
published yet; this section will be updated with the final DOI/page numbers once
they are available.

> Jeon, K., Park, S., Ison, L. E., Jr., & Tang, P. (2026). *AI-driven Semantic
> Knowledge Graph Modeling for Cross-Jurisdiction Nuclear Regulatory Review*.
> In **Construction Research Congress 2026** (Track 8: Sustainable and Resilient
> Infrastructure Systems and Materials Engineering and Design). American Society
> of Civil Engineers (ASCE). CI & CRC Joint Conference 2026, San Antonio, TX,
> March 18–21, 2026. Manuscript No. CRC2026-D-25-00509R1. *In press.*

BibTeX (update once the proceedings DOI is assigned):

```bibtex
@inproceedings{jeon2026aidriven,
  title     = {AI-driven Semantic Knowledge Graph Modeling for Cross-Jurisdiction Nuclear Regulatory Review},
  author    = {Jeon, Kahyun and Park, Seongeun and Ison, Larkin E., Jr. and Tang, Pingbo},
  booktitle = {Construction Research Congress 2026},
  organization = {American Society of Civil Engineers (ASCE)},
  address   = {San Antonio, TX},
  year      = {2026},
  month     = mar,
  note      = {Manuscript No. CRC2026-D-25-00509R1. In press.}
}
```

Corresponding author: Kahyun Jeon, Illinois Institute of Technology.
