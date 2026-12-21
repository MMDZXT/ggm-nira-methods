# Participant-level analysis data (de-identified)

This folder contains the participant-level data used in the empirical analyses and coding audits of the manuscript

> Measurement Representation and Model Choice in Identifying Network Intervention Targets: A Framework for Psychological Research

## Files

| File | Description |
| --- | --- |
| `analysis_data_deidentified.csv` | 1,866 rows (one per participant) and 152 columns: a virtual identifier plus 151 survey variables. UTF-8, comma-separated, header row, no row names. |
| `codebook.csv` | Machine-readable codebook with one row per column: role, representation, node, domain, English and Chinese symptom labels, source variable name, original Chinese question text, value type, allowed values, value labels and use in the paper. |
| `codebook.md` | The same codebook with structure and coding notes. |

## Contents

- `participant_id`: virtual identifier P0001–P1866.
- 120 analysis inputs: occurrence `Q23_Choice1`–`Q23_Choice30`; frequency `Q24_Row1`–`Q53_Row1`; severity `Q24_Row2`–`Q53_Row2`; distress `Q24_Row3`–`Q53_Row3`.
- 31 coding-audit variables: the 30 archived short scores (`Con` … `Pho`) and the occurrence "none" option `Q23_Choice31`, which were used only for the coding checks reported in the paper.

Demographic, socioeconomic, clinical and comorbidity variables, EQ-5D items and derived scores were not used in the reported analyses and are not included.

## De-identification

The source file contains no separate participant ID column. Rows were randomly reordered, and virtual identifiers were assigned in the new order, so neither the identifiers nor the row order correspond to the original records. The mapping between source records and virtual identifiers is not distributed. All values are unchanged recorded responses.

## Use with the analysis code

The analysis scripts read the SPSS source file and build the representation matrices in `02_data` (not included in the archive). To rebuild those matrices from this file, select the columns listed for each representation in `../dictionary/data_dictionary.csv` and rename them to the node short names. Because the rows are reordered, bootstrap refits that use the recorded seeds will not reproduce the saved draw-level results exactly; the saved bootstrap summaries in `derived_outputs/` remain the reference results.
