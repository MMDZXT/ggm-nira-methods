# Supplement

- Source mapping and coding definitions are in [the analysis dictionary](../02_data/data_dictionary.csv). The original codebook is under `00_source/`.
- Descriptive diagnostics include category frequencies, missingness, coding disagreements, sparse pairs and empirical associations.
- Model diagnostics include positive definiteness, precision conditioning, Ising baseline calibration and latent-threshold cell fit.
- Bootstrap diagnostics record model failures, warnings and positive-definite projections by draw. Bootstrap resampling indices and full edge matrices are in the model checkpoints.
- Bridge response matrices have target nodes in rows and perturbation sources in columns. Construct-joint projections use simultaneous unit-norm shifts and have a separate interpretation.
- Same-binary calibration files provide the point-based probability mapping and matched source perturbations.
- Simulation output records the replication and scenario identifier. The simulation truth object includes its network parameters and stationary covariance.
- The covariance-conditioning sensitivity compares a fixed minimum-eigenvalue shrinkage path with the primary repair approach on identical rows.
- The Ising tilt files report fixed-fit response precision using pooled baseline moments from the official sampler. The bridge leader-gap file reports Monte Carlo standard errors conditional on the fitted network.

## Reading the supplemental results

- [Native priority identity audit](native_priority_identity_audit.csv) uses saved point fits to verify expected-count additivity for Ising and equality of joint and source-marginal KL for GGM. The off-source component for GGM is the conditional KL contribution, which is zero under a one-source intercept shift. The signed off-source mean change records the distinct shift of other margins.
- Rank repeatability tables use Spearman agreement with the corresponding full-sample rank. Edge stability gives bootstrap percentile ranges and edge selection frequencies from saved refits. Penalized weights can be exactly zero. The tables are descriptive summaries of refit variability.
- The interval-calibration summary gives exact binomial Monte Carlo intervals for coverage, Type I error and power. Its replicate-level companion records the number of usable inner refits and interval endpoints.
- The [Figure S1 legend](../04_figures/FIGURE_LEGENDS.md) defines the bridge selection display. The [resampling checkpoint](../07_manuscript/RESAMPLING_CHECKPOINT.md) gives the usable counts and intervals behind cross-pipeline comparisons.

- [Direct and moment Ising response agreement](ising_response_agreement_summary.csv) summarizes whole-network and bridge ranks over the shared participant draws. The [draw-level table](ising_response_agreement_by_draw.csv) is indexed by saved draw ID. This diagnostic reuses fitted results and checks that the fitted Ising graph and dose match before computing agreement.

- [Primary rank agreement frequencies](primary_rank_agreement_frequencies.csv) records how many saved same-occurrence comparisons had a negative Spearman correlation or zero tie-aware Jaccard overlap. The latter means no common candidate can enter both top sets under the tie rule. Top-5 is used for whole-network ranks and Top-3 within each bridge source domain. Two Top-3 sets drawn from five psychological sources must overlap, so a zero count for disjoint draws there follows from the domain size. Frequencies describe the saved bootstrap, with denominators reported separately for each statistic. The exact 95% binomial bounds quantify Monte Carlo precision conditional on the empirical data and analysis pipeline. The psychological Top-3 zero-overlap bounds are left blank because that event is structurally impossible.

- [Thresholded point conditioning sensitivity](threshold_point_conditioning_sensitivity.csv) compares the primary GGM ranking with the ranking obtained after shrinking the tetrachoric input toward identity to attain a minimum eigenvalue of .05 when needed. The final four columns compare each Gaussian ranking with the same saved Ising point ranking. These six fits use the full sample.

- [Paired cutpoint agreement summary](paired_cutpoint_agreement_summary.csv) describes the change in cross-model whole-network agreement for each attribute as the cutpoint rises from ≥2 to ≥3. Differences are computed within the same [completed draw](paired_cutpoint_agreement_by_draw.csv) using the same model pair at both cutpoints. The percentile ranges describe the distribution of paired changes under the analysis pipeline. Interim output uses only fully saved paired draws.

- [Thresholded point probability calibration](threshold_point_probability_calibration_summary.csv) compares native rank agreement with agreement after matching source probability changes and ranking expected activation-count reductions among the other nodes. It uses [the same calibratable nodes](threshold_point_probability_calibration_nodes.csv) for both summaries in each thresholded representation. These comparisons reuse the saved Ising point responses and depend on the Gaussian threshold mapping. The node-level file retains ranks computed before rounding the response values for CSV export.

- [Joint candidate selection](primary_joint_candidate_selection.csv) applies the exploratory whole-network membership rule to the same participant resample across the two occurrence pipelines and three ordinal GGMs. The [summary](primary_joint_candidate_selection_summary.csv) counts draws with any positive joint membership weight. The weights integrate arbitrary ordering within ties independently across pipelines. A draw counted as eligible can have a fractional membership weight.

- [Figure S3](figs03_paired_cutpoint_agreement.pdf) displays the median and empirical 95% percentile range of each paired cutpoint change. Its header identifies the interim or formal decomposition snapshot.
