# Deliverable index

| Scope | Analysis code | Main evidence |
| --- | --- | --- |
| Source audit | `01_code/01_data_audit_and_recoding.R` | `02_data/`, `05_tables/tab01_item_descriptives.csv` and `06_supplement/` |
| Study 1 | `01_code/11_study1_point.R`, `12_paired_bootstrap.R`, `14_network_diagnostics.R` | `03_results/study1/`, `05_tables/tab02_study1_point_ranks.csv`, Table 8, Figures 2–3, and [primary rank agreement frequencies](../06_supplement/primary_rank_agreement_frequencies.csv) |
| Study 2 | `01_code/21_study2_decomposition.R` and diagnostic and sensitivity scripts 22–28 | `03_results/study2/`, Tables 3–4, Figure 4, the point projection identity audit, [paired cutpoint contrasts](../06_supplement/paired_cutpoint_agreement_summary.csv), and [thresholded point conditioning sensitivity](../06_supplement/threshold_point_conditioning_sensitivity.csv) |
| Study 3 | `01_code/31_study3_bidirectional_bridge.R` and paired bootstrap scripts, including `17_ising_response_agreement.R` | `05_tables/tab05_study3_bridge_priorities.csv`, target-domain matrices, Table 9, Figures 5–6, Figure S1, and the matched Ising response diagnostic |
| Study 4 | `01_code/41_study4_simulation.R` and `42_study4_projection_inference.R` | `05_tables/tab06_study4_simulation.csv`, replication and coverage files, Figure 7 |
| Synthesis | `01_code/80_candidate_synthesis.R`, `90_figures.R`, `91_tables.R` | `05_tables/tab07_candidate_classification.csv`, Figure 8 and the model-selection framework |

The English Methods and Results, Chinese summary, reference verification and model-selection framework are in `07_manuscript/`. Vector figures, 450-dpi PNGs, panel PDFs and legends are in `04_figures/`. The formatted tables are in `05_tables/study_tables.html`. Attempted and summarized bootstrap counts, active runs and resume commands are in `STATUS.md`. The decision log and software manifests are in `03_results/`. Audit logs are in `08_logs/`.


The [figure legends](../04_figures/FIGURE_LEGENDS.md), [table notes](../05_tables/TABLE_LEGENDS.md), and [supplement guide](../06_supplement/README.md) define measures and identify analysis inputs. The [refresh script](../01_code/92_refresh_deliverables.sh) rebuilds summaries and updates marked passages in Results using the summarized artifact counts.

The December 7 delivery archive contains the Word exports and the post-computation snapshot. The Markdown files in this directory contain the subsequent reporting edits. [December 7 delivery archive](../09_delivery/NIRA_methods_results_2026-12-07.zip)

The December 8 delivery archive includes Word exports regenerated from the current Methods, Results, and Chinese summary, along with the current figures, tables, and supplements. [December 8 delivery archive](../09_delivery/NIRA_methods_results_2026-12-08.zip)
