# Statistical Analysis Plan

**Manuscript title:** Measurement Representation and Model Choice in Identifying Network Intervention Targets: A Framework for Psychological Research

**Document:** Statistical analysis plan accompanying the manuscript

**Archive:** https://github.com/MMDZXT/ggm-nira-methods

## Document Status

This document describes the statistical analysis plan for the methodological study reported in the manuscript. It sets out the research questions, the empirical data and their measurement representations, the estimands, the analytic procedures of the four study modules, the rules for resampling, sensitivity analysis, and simulation, and the boundaries of interpretation.

The plan is documentation of the planned analytic specifications. It is not a preregistration, and no claim is made that it was registered or time-stamped before the analyses were conducted. Where the plan specified a range of options and the completed analysis used one specific option, both are reported: the planned rule is stated as planned, and the completed specification is identified as such. Studies 1–3 reanalyze preexisting survey data. The cutoffs used for the exploratory candidate classification were chosen after some point estimates were available and were not specified in advance of those estimates.

## 1. Objectives and Research Questions

### 1.1 Methodological Objective

The study examines whether measurement representation and network model choice shape the identification of intervention targets in interconnected psychological systems. Its objective is a general methodological framework for selecting and interpreting network intervention analyses in psychological research. The empirical component uses a hemodialysis symptom survey as a validation platform in which the same items are available under several measurement representations. The frequency, severity, and distress ratings of the Dialysis Symptom Index (DSI) serve as alternative representations of the same symptoms for testing methodological regularities; they are not treated as separate clinical research topics, and the framework is intended to extend beyond this instrument.

### 1.2 Research Questions

1. How does the measurement representation of psychological variables affect the identification of network intervention targets?
2. Do network models for binary variables and network models for continuous or ordinal variables yield different intervention priorities?
3. Does dichotomizing measurement information lead to a loss of information that matters for target identification?
4. Do different models agree in identifying whole-network targets and cross-construct bridge targets?
5. Which nodes show stability across models and across measurement representations?
6. Under which data conditions are the different models applicable, and under which conditions may they fail?
7. How can a model-selection and interpretation framework be formed that generalizes to different psychological instruments?

### 1.3 Study Modules

The design comprises four study modules (Table 1). No module is omitted, and no analysis is added without a defined scientific question.

**Table 1**

*Study Modules and Their Questions*

| Module | Designation | Question |
| --- | --- | --- |
| Study 1 | Single-network comparison | Do commonly used binary and ordinal pipelines assign similar native whole-network priorities? |
| Study 2 | Measurement representation and model decomposition | How much disagreement persists when either the observations or the model family is held fixed, and how does cutpoint choice contribute? |
| Study 3 | Bidirectional bridge intervention analysis | Do source-node priorities for perturbations targeting the opposite domain show the same pipeline dependence? |
| Study 4 | Monte Carlo methodological simulation | Do the pipelines recover known priority orderings, and does recovery of a model projection differ from recovery of a directional dynamic intervention? |

The intended products of the design are model-robust intervention candidates, model-sensitive intervention candidates, measurement-sensitive intervention candidates, and a generalizable model-selection framework.

### 1.4 General Analytic Principles

Each statistical method corresponds to a defined research question, and each model is accompanied by a statement of the data conditions and assumptions under which it applies. Associations are not interpreted as causal relations. Raw values of statistics that differ in scale or estimand are not compared directly. The value of a result is not judged by *p* values alone; important results are reported with effect sizes, 95% intervals, and stability measures where these are defined. Model convergence, parameter stability, and estimation precision are examined. Model parameters are not adjusted repeatedly in search of significant results. Exploratory and confirmatory analyses are distinguished, and results that do not support the anticipated pattern are reported as obtained.

Each important question follows an evidence sequence from data-quality checks, through checks of model assumptions, parameter estimation, model diagnostics, and the main results, to uncertainty evaluation, sensitivity analysis, robustness checks, and interpretation. A network figure and a ranking table are not sufficient if the reliability of the underlying model has not been examined.

Established algorithms are applied as described in their original methodological publications and documented software, and algorithm versions are verified and recorded. Software parameters are not assumed without documentation, and results from different algorithm versions are not combined without disclosure. Known limitations of the original methods are stated. Any newly introduced analysis measure is given a mathematical definition, a description of its computation, and a statistical interpretation. Procedures that have not been sufficiently validated are labeled exploratory or supplementary.

## 2. Data and Measurement Representations

### 2.1 Empirical Data

The empirical validation sample comprises 1,866 records from a hemodialysis symptom survey. The network contains the 30 items of the DSI (Weisbord et al., 2004). The investigator-defined psychological domain consists of worry (S22), tension (S23), irritability (S26), sadness (S27), and anxiety (S28); the physical domain consists of the remaining 25 nodes. The physical-domain label denotes the complement of the prespecified psychological set and includes difficulty concentrating.

### 2.2 Measurement Representations

Each symptom is available in four representations: occurrence (present or absent), frequency, severity, and distress. Frequency, severity, and distress are distinct measurement attributes and are not summed, multiplied, or otherwise combined. Each representation is modeled independently. Occurrence is recovered from Q23_Choice1–Q23_Choice30. Within each item Q24–Q53, Rows 1, 2, and 3 provide frequency, severity, and distress, respectively. Archived short scores serve only as coding-audit comparators. Source-record order links all representations within participant.

Threshold variants dichotomize each ordinal attribute at the same two cutoffs, ≥2 and ≥3, which yields six binary cutpoint representations. These cutoffs separate the lowest positive category and the two lowest positive categories, respectively, and were not selected on the basis of model results. Table 2 lists the representations.

**Table 2**

*Measurement Representations and Model Pipelines*

| Representation | Scale | Ising pipeline | Latent Gaussian pipeline |
| --- | --- | --- | --- |
| Occurrence | Binary | Ising-NIRA | Tetrachoric GGM-NIRA |
| Frequency, severity, distress (original) | Ordinal | Not applied | Polychoric GGM-NIRA |
| Frequency, severity, distress dichotomized at ≥2 | Binary | Ising-NIRA | Tetrachoric GGM-NIRA |
| Frequency, severity, distress dichotomized at ≥3 | Binary | Ising-NIRA | Tetrachoric GGM-NIRA |

### 2.3 Data Quality and Coding Checks

Before formal modeling, the data are examined for the proportion and pattern of missing values, out-of-range values, observed value ranges, frequencies and category distributions, skewness and kurtosis, floor and ceiling effects, the proportion of zeros, low-prevalence variables, sparse contingency tables, the bivariate association structure, and consistency of coding. Structural zeros are distinguished from true missing values: structural zeros are not treated as missing, and true missing values are not filled with zeros. For the DSI, the logical relations among occurrence, frequency, severity, and distress are verified.

In this survey, zeros paired with recorded absence are structural. Zeros recorded for a symptom that was reported as present are flagged as occurrence-positive zeros and treated as ambiguous, because the codebook supplies no documented interpretation for them. Occurrence-positive zeros are retained at their recorded values in the primary analysis; the sensitivity specification excludes the affected participants within the relevant attribute. Primary model fitting uses all records when every analysis field has a valid observed code.

## 3. Estimands and Target Definitions

### 3.1 Network Models

Binary networks are estimated by ℓ₁-penalized logistic regressions selected by the extended Bayesian information criterion (EBIC), with AND symmetrization, in IsingFit (van Borkulo et al., 2014). The AND rule retains an edge only if both nodewise regressions select it. Latent Gaussian networks use tetrachoric correlations for two-category inputs and polychoric correlations for ordinal inputs (Olsson, 1979). The precision matrix is estimated with the graphical lasso (Friedman et al., 2008) with EBIC selection (Foygel & Drton, 2010) in qgraph (Epskamp et al., 2012). The primary EBIC tuning parameter is 0.5 in each family. A latent association input whose smallest eigenvalue is at most 10⁻⁶ is projected to a near-positive-definite correlation matrix.

The two pipelines differ in distributional family, likelihood, regularization path, and intervention summary, so comparisons between pipelines evaluate the pipelines as wholes. A tetrachoric GGM fitted to binary data is a latent Gaussian model of the continuous variables postulated to underlie the observed events; it is not an equivalent substitute for the Ising model, which concerns the observed binary variables.

### 3.2 Perturbations

Network intervention analysis changes one parameter of a fitted model and computes how the fitted distribution responds (Lunansky et al., 2022). The node whose parameter is changed is the source. No participant receives a manipulation; all responses are contrasts between fitted distributions.

An alleviating Ising perturbation reduces the source threshold by one standard deviation of the fitted thresholds. Responses are estimated from 5,000 simulated draws per condition with nodeIdentifyR (Lunansky et al., 2022). The GGM perturbation reduces a node's conditional intercept by one latent unit while the precision matrix is held fixed, as implemented in GGMNIRA (Wu et al., 2026).

### 3.3 Response Estimands

The whole-network Ising priority of a source is the reduction in the expected total number of active nodes. The Ising bridge priority of a source within a direction is the reduction in mean activation probability in the opposite domain. GGM-NIRA summarizes the response by the Kullback–Leibler (KL) divergence between the baseline and perturbed distributions, computed for the joint distribution of all nodes (joint-network KL) or for the marginal distribution of the opposite domain (opposite-domain marginal KL). Model-specific source and target changes are reported alongside these summaries. Construct-joint KL under simultaneous unit-norm shifts is retained as a separate estimand.

The primary outcomes are the native whole-network priority rankings and, for Study 3, the native target-domain priority rankings within each direction. Agreement between rankings is summarized primarily by the Spearman correlation and Top-5 overlap (Top-3 overlap for bridge rankings). Node-level comparisons are secondary.

### 3.4 Relation of Native Priorities to Source and Off-Source Responses

For a Gaussian projection with precision matrix Θ and covariance matrix Σ, shifting the conditional intercept of source *i* by *c* induces the mean-shift vector Δ = *c* Θᵢᵢ Σ[:,*i*]. Within this intervention family, the population conditional distribution of the other nodes given the source is unchanged, and the native joint KL equals the source marginal KL, ½ Δᵢ² / Σᵢᵢ, even though the means of other nodes may shift. Opposite-domain marginal KL depends both on the source shift and on how strongly the target domain represents the source. This identity is checked against the GGM-NIRA point results.

The Ising perturbation likewise leaves the conditional distribution of all other nodes given the source unchanged, because the parameter change only reweights the two source states. The expected-count response factors into the change in source activation probability multiplied by one plus the sum, over the other nodes, of the differences in activation probability conditional on source states 1 and 0. A large native Ising response can therefore arise from a large source probability change, from substantial off-source associations, or from both. These relations motivate reporting source changes and response profiles alongside joint priorities and limit the extent to which pipeline differences can be attributed to graph topology alone.

### 3.5 Calibration of Intervention Strength

Numerically equal perturbation parameters in Ising-NIRA and GGM-NIRA are not treated as equal intervention strengths. The following are reported separately: the native perturbation parameter of each algorithm, the corresponding marginal change in the source node, the response in the target domain, and results on a common scale only when the mathematical transformation and distributional assumptions justify it. When no defensible common scale can be established, raw effect magnitudes are not compared across pipelines, and comparisons rely on rankings within each model and on their stability. A KL divergence is not subtracted from a change in the expected number of active symptoms.

An exploratory same-binary calibration maps Gaussian latent shifts to changes in exceedance probability, with the baseline threshold anchored to the observed event prevalence. It solves for a source-specific Gaussian dose that matches the Ising source probability change and then compares off-source expected activation counts. The mapping requires a threshold for each target as well as for the source. It is applied to the occurrence representation and to the six thresholded full-sample representations. Within each representation, native and calibrated agreement are computed over the same calibratable nodes. The Gaussian results remain conditional on the adequacy of the fitted latent threshold model.

### 3.6 Centrality and Network Intervention Priorities

Strength, expected influence, bridge strength, bridge expected influence, Ising-NIRA intervention priority, and GGM-NIRA KL-based priority have different statistical meanings. Strength and expected influence are unsigned and signed sums of adjacency weights, respectively; bridge strength and bridge expected influence restrict those sums to edges connecting the two domains. A node with the highest centrality is not assumed to be the optimal intervention target. Traditional centrality measures serve as reference methods and do not replace the simulated intervention analyses.

## 4. Analytic Procedures

### 4.1 Study 1: Single-Network Comparison

Study 1 compares native whole-network priorities from occurrence Ising-NIRA with those from GGM-NIRA fitted to the three original ordinal attributes (frequency, severity, and distress). These contrasts compare a binary pipeline with ordinal pipelines as they are commonly applied, and both the representation and the model family differ (both-vary contrasts). The comparison is evaluated with paired resampling (Section 6). Reference centralities are computed for the same networks and interpreted descriptively.

### 4.2 Study 2: Measurement Representation and Model Decomposition

Differences between rankings can arise from the network model, from the measurement representation, or from their joint action. Study 2 separates these sources by organizing contrasts into three classes (Table 3) and by including at least the following analyses: binary Ising-NIRA; binary data with tetrachoric GGM-NIRA; original ordinal data with polychoric GGM-NIRA; thresholded ordinal data with GGM-NIRA; and Ising-NIRA at different binary thresholds. The assumptions and interpretive boundaries of each comparison are stated.

**Table 3**

*Contrast Classes in Study 2*

| Contrast class | What is held fixed | What varies | What disagreement reflects |
| --- | --- | --- | --- |
| Same data, cross-model | Observed binary values | Model pipeline | The pipeline as a whole, including the fitted distribution, regularization, and response criterion |
| Same model, representation | Model family | Representation, including cutpoint | The measurement representation |
| Both vary | Participants | Representation and model family | The typical applied comparison of a binary and an ordinal pipeline |

For each rating attribute, an exploratory paired comparison computes the within-draw change in cross-model whole-network agreement from the lower to the higher cutpoint (≥3 minus ≥2), using the same participant resample for both cutpoints and both model families. The resulting empirical distribution describes changes in Spearman correlation and Top-5 Jaccard similarity under this workflow.

### 4.3 Study 3: Bidirectional Bridge Intervention Analysis

Study 3 ranks source nodes by the response they produce in the opposite domain. Bridge priorities are computed separately for physical sources targeting the five psychological nodes and for psychological sources targeting the 25 physical nodes. Agreement between pipelines is assessed within each direction. Bridge comparisons use Top-3 overlap. In the five-node psychological source domain, any two Top-3 sets must share at least one node, so a zero-overlap event is structurally impossible in that direction and is not assigned an estimated interval.

### 4.4 Study 4: Monte Carlo Methodological Simulation

Study 4 evaluates recovery of known priority orderings under controlled data-generating mechanisms (Section 8).

### 4.5 Exploratory Candidate Classification

An exploratory screen classifies nodes by the consistency of their whole-network priority across pipelines and representations. A candidate passes the point robustness screen if it ranks in the top five in both occurrence pipelines and in at least two of the three original ordinal GGMs. A point model-sensitivity flag requires that the node cross the Top-5 boundary between the occurrence pipelines with a rank displacement of at least five. The measurement-sensitivity flag applies the same boundary and displacement criteria across representations within a model family. Flags can overlap. An additional flag requires a point robustness flag and marginal Top-5 selection of at least .80 in each occurrence pipeline. The model-sensitivity flag is also recomputed with the fixed-fit Ising moment diagnostic.

The whole-network membership rule is also applied within each completed same-participant bootstrap draw. For each node, the two occurrence Top-5 membership weights are multiplied by the probability of inclusion in at least two ordinal GGM Top-5 sets, computed under independent ordering within tie groups. The resulting frequencies describe joint selection under the resampled analysis workflow. All classification cutoffs are exploratory and were set after some point estimates were available.

## 5. Estimation and Model Diagnostics

### 5.1 Ising Models

For Ising models, the prevalence of each binary variable and the presence of low-prevalence nodes are examined, parameter estimates and their stability are checked, regularization and the EBIC parameter are set to justified values, sensitivity to alternative parameter settings is assessed, and Monte Carlo simulation is used with verification of convergence.

### 5.2 Latent Gaussian Models

For GGM-NIRA, the correlation estimator is chosen according to the data type. For ordinal variables, the latent Gaussian threshold assumptions underlying polychoric correlations are examined. Correlation matrices are checked for positive definiteness, precision matrices for stability, and the data for sparse categories and structural zeros. Where indicated, sensitivity analyses use alternative association estimators, such as Gaussian copula estimators. In the completed analysis, the alternative ordinal association estimator was the Spearman correlation.

A model is not regarded as satisfying its statistical assumptions merely because it runs to completion.

### 5.3 Diagnostics

Diagnostics include, as applicable, bootstrap stability of edge weights, stability of centrality, node selection probabilities, comparison of regularization parameters, comparison of estimators, sensitivity of network structure, model fit and convergence, network sparsity, and changes in results across perturbation strengths. If a model is severely unstable, the model problem is addressed before its rankings are interpreted.

### 5.4 Computational Precision of the Ising Response

Repeating simulations from one fitted Ising network and resampling participants answer different questions. The former asks whether the computation distinguishes nearby scores; the latter asks how much a comparison varies across samples drawn from the observed records.

A supplementary simulation-precision diagnostic estimates the same Ising response by reweighting baseline moments. Under a threshold change *c* at source *i*, the exact model expectation of another binary node Xⱼ is [E(Xⱼ) + (exp(*c*) − 1) E(XᵢXⱼ)] / [1 + (exp(*c*) − 1) E(Xᵢ)]. The required moments are estimated from 20 independent batches of 5,000 draws from the official IsingSampler at the primary fit. Convergence is assessed over prefixes of the pooled draws, and variation across batches is used to estimate Monte Carlo error. Because the diagnostic holds the estimated network fixed, it measures computational precision only. The primary outcomes retain the direct nodeIdentifyR simulations.

A separate paired sensitivity refits occurrence Ising networks on the participant indices of the GGM-only grid and estimates each refitted Ising response from two 5,000-draw baseline moment batches. In the completed analysis, this sensitivity used 200 paired draws. For draws shared with the primary grid, equality of participant indices, fitted Ising edges, and native threshold shifts is verified before the rankings from the two response calculations are compared. This comparison isolates differences associated with the response calculation and with finite Monte Carlo sampling at the same fitted network and dose.

## 6. Resampling and Uncertainty

### 6.1 Paired Bootstrap

For models fitted to the same participants, resampling is paired at the participant level. Each resample uses the same participant indices for every configuration, and each network is refitted before its intervention priorities are recomputed. Results from independently drawn resamples are not compared as if they were paired. When several study centers are present, center-stratified or cluster resampling is considered. In the completed analysis, the source fields supported neither cluster assignment nor an assessment of between-center heterogeneity, and an ordinary participant bootstrap was used.

Three participant-bootstrap grids are used. The primary Ising/GGM grid pairs occurrence Ising with the GGM fitted to occurrence and to the three original ordinal attributes. The GGM-only grid pairs the GGM representations with one another. The full decomposition grid adds the six thresholded representations in both model families. For thresholded comparisons, resampling includes the positive-definite repair step whenever the latent association input requires it.

### 6.2 Number of Resamples

The plan recommends 200–300 resamples for workflow testing, a formal analysis that usually begins with 1,000 resamples, and 2,000 or more resamples for key agreement and bridge results. The final number is determined by computational resources, interval precision, and Monte Carlo standard error; 1,000 resamples are not treated mechanically as sufficient for every analysis.

Table 4 records the resampling specifications of the completed analysis.

**Table 4**

*Resampling Specifications in the Completed Analysis*

| Grid or analysis | Planned rule | Completed specification |
| --- | --- | --- |
| GGM-only grid | 200–300 pilot; formal analysis usually from 1,000 | Pilot target 250; 1,000 draws |
| Primary Ising/GGM grid | 200–300 pilot; formal analysis usually from 1,000; up to 2,000 or more for key results | Pilot target 200, extended to the formal target of 1,000 |
| Full decomposition grid | Formal analysis usually from 1,000 | Eight initial draws to check feasibility; formal target 250 |
| Paired Ising moment sensitivity | Not specified in the plan | 200 paired draws |
| Latent conditioning sensitivity | Not specified in the plan | 50 shared participant draws |
| Supplementary Ising bridge draw-count check | Not specified in the plan | 10,000 draws per condition at the point fit |

The completed primary analysis therefore comprises 1,000 paired draws and the formal decomposition 250 paired draws. The decomposition target of 250 is below the formal starting point recommended in the plan; its percentile ranges characterize the fitted pipeline, including the association repair step.

### 6.3 Agreement Measures and Intervals

The following are reported: 95% intervals; bootstrap selection probabilities; Top-1, Top-3, and Top-5 stability; rank distributions; intervals for Spearman and Kendall correlations; distributions of Jaccard similarity and rank-biased overlap; and rank differences between models.

Percentile ranges are computed from usable refits, and each paired contrast requires a finite agreement statistic, so denominators may vary by endpoint and contrast. The direct-simulation Ising bootstrap captures both variability from resampling participants and Monte Carlo variability from simulating responses within each refit. Percentile intervals are used for native effects, ranks, and rank differences. Rank agreement is characterized by Spearman correlation, Kendall correlation (Kendall, 1938), Jaccard similarity of the Top-1, Top-3, and Top-5 sets, and extrapolated rank-biased overlap with persistence 0.9 (Webber et al., 2010). Top-*k* selection probabilities use fractional membership at ties. For tied rankings, overlap is the expected intersection under independent uniform ordering within tie groups, and the Jaccard index divides this expected intersection by the corresponding expected union. Rank correlations are undefined for constant priorities. For the primary same-occurrence comparison, draws with a negative Spearman correlation and draws with zero tie-aware Jaccard overlap are also tallied directly from the saved ranks.

Empirical rank ranges and selection frequencies describe stability under the fitted workflow. Edge summaries report percentile ranges and the proportion of refits with a nonzero weight. Rank repeatability correlates each refitted ordering with the full-sample ordering. Exact binomial intervals for selection frequencies quantify the Monte Carlo precision of the proportions conditional on the empirical data and analysis pipeline. Secondary comparisons across multiple nodes are controlled for multiplicity; when formal node-wise *p* values are computed, Benjamini–Hochberg adjustment (Benjamini & Hochberg, 1995) is applied within each contrast and endpoint.

## 7. Sensitivity Analyses

Sensitivity analyses test whether key conclusions depend on particular assumptions. A sensitivity analysis is considered whenever the validity of an analysis may depend on data characteristics, model assumptions, or parameter choices.

### 7.1 Sensitivity Analyses Considered First

**Table 5**

*Planned Sensitivity Analyses and Their Implementation*

| Potential problem | Planned analysis | Implementation in the completed analysis |
| --- | --- | --- |
| Binary thresholds may affect results | Alternative defensible thresholds | Dichotomization at ≥2 and ≥3 within each ordinal attribute |
| Markedly skewed variable distributions | Alternative correlation estimators or transformations | Spearman associations as an alternative ordinal input |
| High proportion of zeros | Zero-inflated scenarios and alternative models | Simulation hurdle conditions (Section 8); exclusion of participants with occurrence-positive zeros |
| Sparse ordinal categories | Defensible category merging and model sensitivity | Pooling of rating categories 4 and 5 |
| EBIC parameter may affect the network | Alternative γ values | γ = 0 and γ = .25 |
| Unstable edge weights | Bootstrap | Paired participant bootstrap |
| Insufficient Ising simulation draws | Monte Carlo convergence analysis | Doubled simulation with two fresh 5,000-draw runs per condition; 10,000 draws per condition for bridge responses; fixed-fit moment diagnostic |
| Inconsistent perturbation strength | Dose–response analysis and common-scale calibration | Doses of .5 and 2 native units; exploratory same-binary calibration |
| Substantial missing data | Multiple imputation and complete-case comparison | Not applicable: all analysis fields had valid observed codes |
| Heterogeneity in multicenter data | Leave-one-center-out analysis | Not implemented: center membership could not be recovered from the source fields |
| Main conclusion depends on a single node | Analysis omitting that node | Refitting after omission of the original leading node |
| Two models disagree | Decomposition of model and measurement representation | Study 2 |

Additional completed checks address the conditioning of latent association inputs. After frequent positive-definite repair of resampled latent inputs was observed, a deterministic shrinkage sensitivity raised the minimum association eigenvalue to .05 by shrinking toward identity (Higham, 2002). The original and alternative procedures were applied to the same 50 participant draws. The same rule was applied to the six thresholded full-sample GGMs, and their agreement with the saved same-input Ising point rankings was recomputed.

Under the fitted Gaussian projection, changing the dose multiplies every KL value by the square of the dose ratio, so GGM rankings are invariant to a common dose change.

### 7.2 Criteria for Evaluating Sensitivity Analyses

Each sensitivity analysis answers the following questions: whether the main result changes; whether the Top-1 node changes; whether the Top-3 or Top-5 sets change; whether rank correlations change appreciably; whether intervals widen appreciably; whether convergence problems arise; and whether the conclusion depends on a specific parameter. A sensitivity analysis that changes a main conclusion is discussed in the main text rather than only in supplementary material.

### 7.3 Reporting Rules

Sensitivity analyses that support the main conclusion are not presented selectively, and unfavorable results are not withheld. Thresholds are not adjusted repeatedly in search of the most favorable result. Exploratory analyses are not presented as prespecified confirmatory analyses.

## 8. Monte Carlo Simulation Design

The simulation study uses known ground truths. It considers at least four data-generating mechanisms: a binary Ising generator, a latent Gaussian generator, a zero-inflated ordinal generator, and a dynamic symptom system.

Two kinds of ground truth are distinguished. The model-projection truth evaluates whether an estimation method recovers the true network projection responses and priorities of its corresponding data-generating mechanism. The dynamic intervention truth is computed in a dynamic system with a known directional structure, and the cross-sectional network methods are tested for their ability to recover these dynamic intervention priorities. The two truths are not conflated.

### 8.1 Generating Mechanisms and Benchmarks

The screening simulation uses eight nodes assigned to physical and psychological domains of five and three nodes. The binary Ising generator uses known thresholds and symmetric couplings; exact finite-state probabilities define the ground-truth difference in expected counts under a one-threshold-standard-deviation alleviating shift. The latent Gaussian generator uses a known positive-definite precision matrix and fixed rating thresholds; its standardized Gaussian model projection defines the true native joint-KL ordering. An independent hurdle imposes additional zeros on the ordinal data with probabilities .30 and .65. Recovery in the hurdle conditions refers to the latent generator's benchmark, and both fitted pipelines are subject to misspecification. The dynamic generator is a stable directed linear transition system with independent innovations. Its known steady-state off-source response to a persistent additive input defines the dynamic intervention benchmark. The methods are fitted to cross-sectional draws from the stationary distribution, and off-source projected response rankings are compared with the dynamic ordering.

The screening fit binarizes ordinal observations at values greater than zero for the Ising model and retains the ordered categories for the GGM. Each fitted score is compared with the benchmark defined for its generator. For the dynamic generator, the fitted comparison score is the signed reduction summed over off-source nodes in the pipeline's native units, and the benchmark is the sum of steady-state responses to a unit input, excluding the source. Comparisons across units or estimands use ranks only.

### 8.2 Simulation Factors

Candidate factors include sample size, number of nodes, construct proportions, network density, cross-domain connection density, edge strength, symptom prevalence, proportion of zeros, number of ordinal categories, binary threshold, proportion of missing values, and heterogeneity of node importance. Unnecessary full-factorial combinations are avoided; staged designs, factor screening, and targeted simulation designs are preferred.

In the completed screening design, the generating mechanisms were crossed with sample sizes of 400 and 1,200, and the high-zero hurdle condition was added at 1,200, with 50 replications per scenario.

### 8.3 Evaluation Metrics

Evaluation considers Top-1 recovery, Top-3 and Top-5 precision, recall, Spearman correlation, bias, root-mean-square error (RMSE), interval coverage, Type I error, power, and ranking stability. The number of replications is determined by the Monte Carlo standard error. Performance under correct and incorrect model specification is reported separately.

In the completed screening analysis, recovery was summarized by Top-1 recovery, Top-3 and Top-5 precision and recall, rank correlation, and rank RMSE. When the true and estimated sets have fixed and equal size, precision equals recall. Native bias and RMSE are computed only when the fitted family and the projection benchmark share an estimand. Monte Carlo standard errors summarize finite replication uncertainty.

### 8.4 Interval Calibration

A separate nested Gaussian calibration study assesses interval coverage for a specific Gaussian KL contrast. It uses 100 outer replications per condition, 600 observations per sample, six nodes, and the difference between two model-projection joint KL values. In the zero-contrast generator, the two source nodes are exchangeable; the nonzero contrast is created by changing an edge incident to one source. Within each outer replication, a 60-draw participant bootstrap produces a percentile interval for the known contrast when at least 54 refits return finite estimates. Coverage, rejection of a zero contrast, and exact binomial Monte Carlo intervals are recorded. This study assesses the selected Gaussian procedure in these conditions only.

## 9. Reporting and Interpretation Boundaries

### 9.1 Reporting of Results

Each main analysis is reported with its research question, the rationale for the method, model assumptions, parameter estimates, model diagnostics, main results, effect sizes, 95% intervals, stability analyses, sensitivity analyses, interpretation, and methodological limitations. A statement that two models differ is followed by an account of the size of the difference, the nodes at which it occurs, its stability, whether it is produced by dichotomization of the measurement, whether it is produced by the network model, whether it varies with sample size, whether it recurs in simulation, and what it implies for method selection in psychological research. For nonsignificant results, estimates and uncertainty are reported, and such results are not interpreted as evidence that two methods are equivalent.

Primary cross-pipeline comparisons use ranks, because Ising expected-count reductions and Gaussian KL values differ in scale and in estimand. Ranks place all pipelines on a common ordinal scale but discard information about the magnitude and spacing of responses; rank agreement is therefore interpreted jointly with native effects, selection frequencies, and the decomposition of native priorities into source and off-source components. Reference centralities and secondary response measures are interpreted descriptively.

Graphical and tabular displays are generated from the actual analysis and simulation results. Schematic illustrations of the design are identified as schematic.

### 9.2 Interpretation Boundaries

The empirical estimands are projections conditional on fitted cross-sectional models. Cross-sectional network projections describe how a fitted distribution responds to a parameter change; they are not causal mechanisms and not treatment effects. A directional intervention effect requires an intervention design or an identified directional model. Recovery of a projected ordering in a model-matched simulation does not establish recovery of a directional intervention ranking, and neither establishes an actual treatment effect.

Model selection is guided by the observed scale, the perturbation target, and the conditions under which each model applies. For observed binary activation, an Ising analysis requires enough observed events, adequate baseline calibration, and resolved Monte Carlo error. For a latent ordinal response, a GGM requires defensible threshold and dependence assumptions, checks of precision conditioning, and sensitivity to sparse categories and cutpoints. Same-data comparisons can establish dependence on the pipeline, and same-model comparisons can establish dependence on the representation. The empirical implementation illustrates the framework in one survey with sparse item endorsements; generalization to other instruments and dependence structures remains an empirical question.

### 9.3 Reproducibility

Important results are reproducible from the analysis code, parameter settings, and data-processing procedures. Changes to the main research questions, main outcomes, or analysis strategy are documented. The analysis code, package and commit manifests, resampling seeds, and checkpoint identifiers are archived with this plan.

## References

Benjamini, Y., & Hochberg, Y. (1995). Controlling the false discovery rate: A practical and powerful approach to multiple testing. *Journal of the Royal Statistical Society: Series B (Methodological), 57*(1), 289–300. https://doi.org/10.1111/j.2517-6161.1995.tb02031.x

Epskamp, S., Cramer, A. O. J., Waldorp, L. J., Schmittmann, V. D., & Borsboom, D. (2012). qgraph: Network visualizations of relationships in psychometric data. *Journal of Statistical Software, 48*(4), 1–18. https://doi.org/10.18637/jss.v048.i04

Foygel, R., & Drton, M. (2010). Extended Bayesian information criteria for Gaussian graphical models. *Advances in Neural Information Processing Systems, 23*. https://proceedings.neurips.cc/paper/2010/hash/072b030ba126b2f4b2374f342be9ed44-Abstract.html

Friedman, J., Hastie, T., & Tibshirani, R. (2008). Sparse inverse covariance estimation with the graphical lasso. *Biostatistics, 9*(3), 432–441. https://doi.org/10.1093/biostatistics/kxm045

Higham, N. J. (2002). Computing the nearest correlation matrix—A problem from finance. *IMA Journal of Numerical Analysis, 22*(3), 329–343. https://doi.org/10.1093/imanum/22.3.329

Kendall, M. G. (1938). A new measure of rank correlation. *Biometrika, 30*(1–2), 81–93. https://doi.org/10.1093/biomet/30.1-2.81

Lunansky, G., Naberman, J., van Borkulo, C. D., Chen, C., Wang, L., & Borsboom, D. (2022). Intervening on psychopathology networks: Evaluating intervention targets through simulations. *Methods, 204*, 29–37. https://doi.org/10.1016/j.ymeth.2021.11.006

Olsson, U. (1979). Maximum likelihood estimation of the polychoric correlation coefficient. *Psychometrika, 44*(4), 443–460. https://doi.org/10.1007/BF02296207

van Borkulo, C. D., Borsboom, D., Epskamp, S., Blanken, T. F., Boschloo, L., Schoevers, R. A., & Waldorp, L. J. (2014). A new method for constructing networks from binary data. *Scientific Reports, 4*, Article 5918. https://doi.org/10.1038/srep05918

Webber, W., Moffat, A., & Zobel, J. (2010). A similarity measure for indefinite rankings. *ACM Transactions on Information Systems, 28*(4), Article 20. https://doi.org/10.1145/1852102.1852106

Weisbord, S. D., Fried, L. F., Arnold, R. M., Rotondi, A. J., Fine, M. J., Levenson, D. J., & Switzer, G. E. (2004). Development of a symptom assessment instrument for chronic hemodialysis patients: The Dialysis Symptom Index. *Journal of Pain and Symptom Management, 27*(3), 226–240. https://doi.org/10.1016/j.jpainsymman.2003.07.004

Wu, Y., Wang, F., & Liu, H. (2026). Simulating node manipulations in Gaussian graphical models: The GGMNIRA framework for continuous and ordinal psychological network data [Preprint]. arXiv. https://arxiv.org/abs/2607.00915
