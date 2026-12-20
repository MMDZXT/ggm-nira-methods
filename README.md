# GGM-NIRA / Ising-NIRA methodological validation: analysis archive

Analysis code, coding dictionary, software manifests, methodological details, and the statistical analysis plan for the manuscript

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
| `analysis_plan/` | Statistical analysis plan in academic English (`statistical_analysis_plan_academic_English.md`), rewritten from the original Chinese plan for wording only, and the original plan (`statistical_analysis_plan_original_zh.md`). |
| `derived_outputs/` | Aggregate outputs without participant-level records: result tables, supplemental summaries and diagnostics indexed by bootstrap draw or simulation replicate, and the plotted data of the publication figures. |

## Data availability

The original survey data and all derived record-level files are **not** included in this archive. They are available from the author on request, because they contain participant demographic information that could permit re-identification. Files excluded for this reason are the source SPSS file, the record-level representation matrices, the record-level coding and "none" option audit files, and the saved bootstrap checkpoints (which store the resampled record indices).

The aggregate simulation outputs (for example, `derived_outputs/supplement/simulation_replicates.csv` and `simulation_interval_calibration_replicates.csv`) contain no participant-level records and are included here.

## Reproducing the analyses

See `methods_details/execution_order_and_seeds.md` for the execution order, random seeds, software dependencies, and a note on file paths. Reproducing the empirical analyses requires the participant-level source data.

## Reuse

No reuse license has been specified for this archive.
