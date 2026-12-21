# GGM-NIRA / Ising-NIRA methodological validation: analysis archive

Analysis code, de-identified participant-level analysis data and codebook, coding dictionary, software manifests, methodological details, and the statistical analysis plan for the manuscript

> Measurement Representation and Model Choice in Identifying Network Intervention Targets: A Framework for Psychological Research

The empirical component reanalyzes 1,866 records from a hemodialysis symptom survey (Dialysis Symptom Index, 30 nodes). The study is a methodological comparison of network intervention target rankings across measurement representations, model families, and response estimands.

## Contents

| Folder | Contents |
| --- | --- |
| `code/analysis/` | R and shell scripts of the formal analysis, numbered in execution order: data audit and recoding, network helpers, Studies 1–4, paired bootstrap and summaries, sensitivity analyses, diagnostics, candidate synthesis, tables, and status/verification scripts. Operational session-launch scripts are not included. |
| `code/figures/` | Scripts for the publication figures (Figures 1–5). |
| `code/figures/supplement/` | Scripts for Supplemental Figures S1–S3. |
| `dictionary/` | Coding dictionary (`data_dictionary.csv`), SPSS variable codebook, variable names and labels, and symptom short names. |
| `software/` | Package versions, pinned GitHub source commits, source-file manifest (file name, dimensions, MD5), and R session information. |
| `methods_details/` | Analysis decision log; computation status with seeds and resampling counts; execution order and seeds; deliverable index; resampling checkpoint report; model-selection framework; supplement guide; and the analysis Methods and Results documents. |
| `analysis_plan/` | Statistical analysis plan for the study (`statistical_analysis_plan.md`). |
| `derived_outputs/` | Aggregate outputs without participant-level records: result tables, supplemental summaries and diagnostics indexed by bootstrap draw or simulation replicate, and the plotted data of the publication figures. |
| `data/` | De-identified participant-level data used in the analyses and coding audits (`analysis_data_deidentified.csv`, 1,866 participants) with a codebook (`codebook.csv`, `codebook.md`) and a README. |

## Data availability

The participant-level data used in the analyses are included in `data/analysis_data_deidentified.csv`, with a codebook in `data/codebook.csv` and `data/codebook.md`. The file contains the 120 analysis inputs (occurrence `Q23_Choice1`–`Q23_Choice30`; frequency, severity and distress ratings in `Q24_Row1`–`Q53_Row3`) and the 31 variables used only in the reported coding audits (the 30 archived short scores and the occurrence "none" option `Q23_Choice31`). Demographic and other variables not used in the analyses are omitted. Rows were randomly reordered and assigned virtual identifiers (P0001–P1866); all response values are the recorded values.

The original SPSS file, the record-level representation matrices in original record order, the record-level coding and "none" option audit files (which index records by source row), and the saved bootstrap checkpoints (which store the resampled record indices) are not included.

The aggregate simulation outputs (for example, `derived_outputs/supplement/simulation_replicates.csv` and `simulation_interval_calibration_replicates.csv`) contain no participant-level records and are included here.

## Reproducing the analyses

See `methods_details/execution_order_and_seeds.md` for the execution order, random seeds, software dependencies, and a note on file paths. The empirical analyses can be reproduced from `data/analysis_data_deidentified.csv` by rebuilding the representation matrices from the columns listed in `dictionary/data_dictionary.csv` (see `data/README.md`). Because the rows are randomly reordered, bootstrap refits with the recorded seeds will not reproduce the saved draw-level results exactly.

## Reuse

No reuse license has been specified for this archive.
