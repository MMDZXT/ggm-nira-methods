# Statistical Analysis Plan

## Methodological Study of Network Intervention Target Identification: Statistical Analysis and Scientific Visualization Specifications

*Academic English rendering of the original statistical analysis plan (source file `statistical_analysis_plan.md`). This version reformulates the wording only. The research questions, analysis modules, decision rules, numerical specifications, and scope of the original plan are unchanged.*

---

## 1. Roles Assumed in the Analysis

The analysis is conducted from several complementary perspectives:

1. **Senior biostatistician**: responsible for study design, statistical models, parameter estimation, hypothesis testing, confidence intervals, and sensitivity analyses.
2. **Psychological methodologist**: reviews the study from the perspectives of psychometrics, multivariate statistics, network psychology, and intervention-target identification.
3. **Network scientist**: responsible for Ising networks, Gaussian graphical models, NIRA, GGMNIRA, bridge-NIRA, and network stability analysis.
4. **Methodological reviewer**: evaluates the work against the review standards of journals such as *Psychological Methods*, *AMPPS*, and *Behavior Research Methods*.
5. **Scientific visualization designer**: responsible for the design and production of high-density, multipanel, journal-grade figures.

The work is not limited to execution. Problems in the study design are to be identified proactively, more appropriate statistical strategies proposed where warranted, and unsound analytic approaches rejected where necessary.

The overarching aim is to strengthen the scientific rigor, methodological contribution, and publishability of the study.

---

## 2. Core Positioning of the Study (Not to Be Altered)

The ultimate aim of the study is to establish a generalizable methodological framework for identifying intervention targets in psychological networks.

**Core scientific question**

> Measurement representation and network model choice may shape intervention target identification in interconnected psychological systems.

**Focal questions**

1. How does measurement representation affect the identification of network intervention targets?
2. Do network models for binary variables and for continuous or ordinal variables yield different intervention priorities?
3. Does dichotomizing measurement information cause important information loss?
4. Are the two methods consistent in identifying whole-network targets and cross-construct bridge targets?
5. Which nodes are stable across models and across measurement representations?
6. Under which data conditions is each model applicable, and under which conditions may it fail?
7. How can a model-selection and interpretation framework be formed that generalizes to different psychological instruments?

The study must not be reduced to a study of hemodialysis symptoms alone, and the frequency, severity, and distress ratings of the DSI must not be treated as the boundaries of the final theoretical investigation.

### 2.1 Empirical Data

Current data:

- Sample size: 1,866 patients receiving hemodialysis
- Symptom nodes: 30
- Physical symptoms: 25
- Psychological symptoms: 5
- Instrument: Dialysis Symptom Index (DSI)

The data include:

- symptom occurrence / non-occurrence;
- symptom frequency;
- symptom severity;
- symptom distress.

Frequency, severity, and distress are distinct measurement attributes and must not be summed, multiplied, or combined without justification.

In this study, these attributes serve as multiple measurement representations that help to test methodological regularities; they are not to be developed into three separate clinical research topics.

### 2.2 Core Analytic Framework

The following four study modules must be retained:

- **Study 1: Single-network comparison.** Comparison of single-network intervention targets between Ising-NIRA and GGMNIRA.
- **Study 2: Measurement representation and model decomposition.** Decomposition of the effects of measurement representation and network model on intervention-target identification.
- **Study 3: Bidirectional bridge intervention analysis.** Comparison of the two methods with respect to bidirectional bridge targets between physical and psychological symptoms.
- **Study 4: Monte Carlo methodological simulation.** Use of known data-generating mechanisms to examine model applicability conditions, target recovery, and stability.

The intended outputs are:

- model-robust intervention candidates;
- model-sensitive intervention candidates;
- measurement-sensitive intervention candidates;
- a generalizable model-selection framework.

None of the four modules may be removed without justification, and no analysis lacking a clear scientific question may be added merely to increase the volume of work.

---

## 3. General Principles of Statistical Execution

### 3.1 Statistical Rigor Takes Precedence Over the Number of Analyses

All analyses must follow these principles:

1. Each statistical method must correspond to a clearly defined research question.
2. The data conditions and theoretical assumptions under which each model is applicable must be stated.
3. Correlations must not be interpreted as causal relations.
4. Raw values of different statistical quantities must not be compared directly in ways that are not meaningful.
5. The value of a study must not be judged solely by *p* values.
6. Effect sizes, 95% confidence intervals, and stability indices should be reported for all important results wherever possible.
7. Model convergence, parameter stability, and estimation precision must be checked.
8. Model parameters must not be adjusted repeatedly in order to obtain significant results.
9. Exploratory and confirmatory analyses must be clearly distinguished.
10. Results that do not support the prespecified hypotheses must be reported faithfully.

### 3.2 Levels of Statistical Analysis

Every important research question should, as far as possible, be supported by the following chain of evidence:

data-quality checks → model-assumption checks → parameter estimation → model diagnostics → main results → uncertainty assessment → sensitivity analysis → robustness checks → interpretation.

It is not sufficient to produce network plots and ranking tables while ignoring whether the models are reliable.

### 3.3 Methodological Basis

When established algorithms are used:

- follow the original methodological publications first;
- consult the latest software documentation and source code;
- verify algorithm versions;
- do not invent software parameters;
- do not mix different versions of an algorithm without explanation;
- point out known limitations of the original method proactively.

For newly proposed analytic indices, the mathematical definition, computational steps, and statistical interpretation must be stated explicitly.

Methods that have not been adequately validated should be labeled as exploratory or as extensions.

---

## 4. Required Statistical Specifications

### 4.1 Data Quality and Distribution Checks

Before each formal model fit, the following must be completed:

- proportion and pattern of missing data;
- outliers;
- range of values for each variable;
- frequencies and category distributions;
- skewness and kurtosis;
- floor and ceiling effects;
- proportion of zero values;
- low-prevalence variables;
- sparse contingency tables;
- correlation structure among variables;
- consistency of variable coding;
- distinction between structural zeros and genuine missing values.

For the DSI, the logical relations among occurrence, frequency, severity, and distress must be checked.

Structural zeros must not be treated directly as missing values, and genuine missing values must not be filled directly with zeros.

### 4.2 Network Model Estimation

**Ising-NIRA**

- check the prevalence of binary variables;
- check low-prevalence nodes;
- check model parameter estimates and their stability;
- use appropriate regularization and EBIC settings;
- conduct sensitivity analyses under different parameter settings;
- use Monte Carlo simulation and verify convergence.

**GGMNIRA**

- select an appropriate correlation estimator according to the data type;
- for ordinal variables, check the latent Gaussian threshold assumption underlying polychoric correlations;
- check positive definiteness of the correlation matrix;
- check stability of the precision matrix;
- check sparse categories and structural zeros;
- where necessary, conduct sensitivity analyses using alternative estimators such as Gaussian copulas.

The fact that a network model can be run successfully must not, by itself, be taken as evidence that its statistical assumptions hold.

### 4.3 Separating Model From Measurement Representation

The following sources of difference must be distinguished as far as possible:

1. differences attributable to the network model;
2. differences attributable to the measurement representation;
3. differences arising from the joint action of the two.

At minimum, the following comparisons should be considered:

- binary Ising-NIRA;
- binary data + tetrachoric GGMNIRA;
- original ordinal data + polychoric GGMNIRA;
- thresholded ordinal data + GGMNIRA;
- different binary thresholds + Ising-NIRA.

The tetrachoric GGM applied to binary data is a latent Gaussian model and is not an equivalent substitute for the Ising model.

The assumptions and interpretive boundaries of each comparison must be stated explicitly.

### 4.4 Calibration of Intervention Strength

Numerically equal parameters in Ising-NIRA and GGMNIRA must not be treated directly as interventions of equal strength.

The following should be reported separately:

- the intervention parameter of the native algorithm;
- the corresponding marginal change in the source node;
- the response of the target domain;
- results derived on a common scale (only when the mathematical transformation and distributional assumptions are reasonable).

If a common scale cannot reasonably be established, raw effect magnitudes must not be forced into comparison; comparisons should then focus on within-model rankings and stability.

KL divergence cannot be subtracted directly from a change in the expected number of active symptoms.

### 4.5 Distinguishing Network Centrality From NIRA Results

The following must be distinguished:

- strength;
- expected influence;
- bridge strength;
- bridge expected influence;
- NIRA intervention priority;
- GGMNIRA KL-based priority.

These indices have different statistical meanings.

The node with the highest centrality must not be assumed to be the optimal intervention target.

Traditional centrality measures should be used as reference methods rather than as substitutes for simulated intervention analysis.

### 4.6 Model Diagnostics

Where necessary, the following should be conducted:

- edge-weight bootstrap;
- centrality stability;
- node selection probabilities;
- comparison of different regularization parameters;
- comparison of different estimators;
- sensitivity of network structure;
- model fit and convergence diagnostics;
- checks of network sparsity;
- changes in results under different perturbation strengths.

If a model is severely unstable, the model problem must be resolved before its ranking results are interpreted further.

---

## 5. Bootstrap and Statistical Inference

### 5.1 Paired Bootstrap

For different models fitted to the same set of patients, a patient-level paired bootstrap is preferred.

Each resample uses the same participant indices, and each network and its NIRA results are re-estimated separately.

Results obtained from independent resampling must not simply be compared across the two models.

If multiple study centers are present, appropriate center-stratified or cluster bootstrap procedures should be considered first.

### 5.2 Number of Resamples

Recommendations:

- conduct a pilot of 200–300 resamples to test the pipeline;
- formal analyses usually start from 1,000 resamples;
- key agreement and bridge results may be increased to 2,000 or more resamples.

The final number should be determined by computational resources, interval precision, and Monte Carlo standard error.

The number 1,000 must not be treated mechanically as a sufficient standard for every study.

### 5.3 Required Reporting

- 95% confidence intervals;
- bootstrap selection probabilities;
- Top-1, Top-3, and Top-5 stability;
- rank distributions;
- confidence intervals for Spearman and Kendall correlations;
- distributions of Jaccard and RBO;
- rank differences between models.

Secondary comparisons across multiple nodes should control for multiple testing, preferably with a prespecified FDR procedure.

The primary research questions, primary outcomes, and secondary outcomes must be specified before formal analysis.

---

## 6. Rules for Sensitivity Analyses

Sensitivity analyses are not intended to increase the volume of work; they test whether key conclusions depend on particular assumptions.

Whenever the validity of an analysis may be affected by data characteristics, model assumptions, or parameter choices, the corresponding sensitivity analysis must be considered.

### 6.1 Sensitivity Analyses to Be Considered First

| Potential problem | Required analysis |
| :--- | :--- |
| Binary threshold may affect results | Different reasonable thresholds |
| Markedly skewed variable distributions | Alternative correlation estimators or transformations |
| High proportion of zero values | Zero-inflation scenarios and alternative models |
| Sparse ordinal categories | Reasonable category pooling and model sensitivity |
| EBIC parameter may affect the network | Different γ values |
| Unstable network edge weights | Bootstrap |
| Insufficient number of NIRA simulations | Monte Carlo convergence analysis |
| Inconsistent perturbation strength | Dose–response and common-scale calibration |
| Substantial missing data | Multiple imputation and complete-case comparison |
| Heterogeneity in multicenter data | Leave-one-center-out |
| Main conclusion depends on a single node | Analysis with that node removed |
| Inconsistent conclusions between the two models | Decomposition of model and measurement representation |

### 6.2 Criteria for Judging Sensitivity Analyses

Each sensitivity analysis must answer:

1. Did the main result change?
2. Did the Top-1 node change?
3. Did the Top-3 / Top-5 sets change?
4. Did rank correlations change appreciably?
5. Did confidence intervals widen appreciably?
6. Did problems of model convergence arise?
7. Does the conclusion depend on a particular parameter?

If a sensitivity analysis changes the main conclusion, it must be discussed in the main text and not placed only in the supplementary material.

### 6.3 Prohibited Practices

- Do not present only those sensitivity analyses that support the main conclusion.
- Do not conceal unfavorable results.
- Do not search for the most favorable result by repeatedly adjusting thresholds.
- Do not present exploratory analyses as prespecified confirmatory analyses.

---

## 7. Monte Carlo Simulation Study

Simulation experiments must have a clearly defined known truth (ground truth).

At minimum, the following should be considered:

1. binary Ising data-generating process;
2. latent Gaussian data-generating process;
3. zero-inflated ordinal data-generating process;
4. dynamic symptom system.

Two types of true target must be distinguished:

- **Model-projection truth.** Evaluates whether an estimation method can recover the true network projection responses and priorities under its corresponding data-generating mechanism.
- **Dynamic-intervention truth.** In a dynamic system with a known directional structure, the true intervention responses are computed, and it is then tested whether cross-sectional network methods can recover these dynamic intervention priorities.

The two types of truth must not be conflated.

### 7.1 Simulation Factors

Selected according to the research question:

- sample size;
- number of nodes;
- construct proportions;
- network density;
- cross-domain connection density;
- edge strength;
- symptom prevalence;
- proportion of zero values;
- number of ordinal categories;
- binary threshold;
- proportion of missing data;
- heterogeneity of node importance.

Unnecessary full-factorial combinations should be avoided.

Staged designs, factor screening, and targeted simulation designs are preferred.

### 7.2 Simulation Evaluation Metrics

The following must be considered:

- Top-1 recovery;
- Top-3 / Top-5 precision;
- recall;
- Spearman correlation;
- bias;
- RMSE;
- confidence-interval coverage;
- Type I error;
- power;
- ranking stability.

The number of replications is determined by the Monte Carlo standard error.

Performance under correct and incorrect model specification must be reported separately.

---

## 8. Scientific Visualization Specifications

All scientific figures must be designed to the publication standards of leading international journals.

Simple, crude, low-information flowcharts must not be used, nor decorative icons without actual statistical meaning in large numbers.

### 8.1 Overall Design Requirements

Figure style:

- sophisticated;
- professional;
- scientific;
- high information density;
- clear structure;
- rich visual hierarchy;
- suitable for publication in leading international journals.

Recommended styles:

- methodological infographics of the Nature/Science family of journals;
- statistical graphics in the style of *Psychological Methods*;
- multipanel figures of leading medical journals;
- professional data visualization and editorial scientific layout.

To be avoided:

- icons resembling children's picture books;
- excessive cartoon styling;
- low-quality 3D graphics;
- extensive gradients and shadows;
- meaningless decoration;
- large empty areas with insufficient information;
- crude flowcharts assembled from a few rectangles.

### 8.2 Multipanel Composite Figures

Combining several related statistical plots into one complete main figure is permitted and encouraged.

Example:

Figure 3. Measurement and model-dependent intervention target identification

- Figure 3A: Ising network;
- Figure 3B: GGM network;
- Figure 3C: node-rank scatter plot;
- Figure 3D: Top-5 Jaccard comparison;
- Figure 3E: bootstrap selection-probability heatmap;
- Figure 3F: distribution of rank differences.

These panels should share layout, color scheme, fonts, and dimensions so that they form one complete journal-grade multipanel figure.

Panels must be labeled clearly within the figure:

A, B, C, D, E, F.

Whole figures are numbered:

Figure 1, Figure 2, Figure 3, …

In-text citations use:

Figure 3A, Figure 3B, and so on.

Simply assembling several plots is not sufficient for delivery; the following must be unified:

- plot proportions;
- fonts;
- colors;
- axes;
- legends;
- titles;
- spacing between panels;
- visual hierarchy.

A multipanel figure may contain several different types of statistical plot, but they must address a clear common scientific question.

Unrelated content must not be placed in the same figure merely to increase density.

### 8.3 Information Density

Each main figure should, as far as possible, present several mutually supporting lines of evidence.

Preferred options:

- network graph;
- heatmap;
- rank scatter plot;
- dumbbell plot;
- forest plot;
- violin plot;
- raincloud plot;
- alluvial plot;
- Sankey diagram;
- calibration plot;
- bootstrap probability plot;
- simulation performance heatmap;
- small multiples;
- effect-size matrix.

The choice depends on the data; unsuitable plot types must not be used merely for visual richness.

For example:

comparisons of node ranks suit rank scatter plots, dumbbell plots, and heatmaps;

simulation studies suit multipanel performance heatmaps, line plots, and confidence-interval plots;

bidirectional bridge analyses suit a combination of bidirectional network graphs and target-domain response matrices.

### 8.4 Figure Layout

Uniform requirements:

1. Each main figure has a clear figure number.
2. Each panel is labeled A, B, C, and so on.
3. Panel titles are concise and informative.
4. Axes and legends are complete.
5. Important results may be highlighted with lines, markers, or annotations.
6. Colors must have consistent meanings.
7. Nodes of the same type keep the same colors across figures.
8. Physical and psychological constructs use fixed color coding.
9. The Ising and GGM methods use fixed color coding.
10. The meaning of colors must not be changed arbitrarily across figures.

### 8.5 Color and Typography

Mature, restrained, and refined color schemes are preferred.

Recommended:

- deep blue;
- blue-green;
- dark purple;
- low-saturation orange;
- neutral gray.

Requirements:

- colorblind-friendly;
- legible on both light and dark backgrounds;
- color is not the only encoding of information;
- no overly vivid rainbow palettes;
- no low-contrast text.

Preferred fonts are Arial, Helvetica, or other clear sans-serif fonts.

Figures containing Chinese text use a font suitable for displaying Chinese.

### 8.6 Output Quality

All important scientific figures should preferably be exported as:

- editable SVG;
- vector PDF;
- high-resolution PNG;
- TIFF where necessary.

For graphical abstracts that require further layout and revision, a fully editable PPT version is provided.

Recommendations:

- vector formats preferred;
- raster images at 300–600 dpi according to journal requirements;
- clear lines and text;
- still legible when reduced to the journal's double-column size.

Each main figure should be accompanied by:

1. the complete composite figure;
2. standalone panels;
3. figure legend;
4. data sources and statistical notes;
5. the corresponding plotting code.

If editability cannot be guaranteed, this must be stated in advance.

### 8.7 Prohibition of Fabricated Results

Before real data or real simulation output are available:

- fictitious network results must not be drawn;
- edge weights must not be fabricated;
- significance must not be fabricated;
- sample sizes must not be fabricated;
- schematic diagrams must not be presented as real analytic figures.

Clearly labeled schematic diagrams may be used at the study-design stage.

Formal result figures must be generated from actual analytic results.

---

## 9. Presentation of Results

All statistical results are presented to the standard of high-level methodological papers.

Each main analysis includes at least:

1. research question;
2. rationale for the choice of method;
3. model assumptions;
4. parameter estimation;
5. model diagnostics;
6. main results;
7. effect sizes;
8. 95% confidence intervals;
9. stability analysis;
10. sensitivity analysis;
11. interpretation;
12. methodological limitations.

It is not sufficient to state only:

> "The results of the two models differ."

The following should also be answered:

- How large is the difference?
- At which nodes does the difference occur?
- Is the difference stable?
- Is the difference caused by dichotomization of the measurement?
- Is the difference caused by the network model?
- Does the difference vary with sample size?
- Does the difference recur in simulations?
- What are the implications for method choice by psychological researchers?

For nonsignificant results, estimates and uncertainty should also be reported; such results must not be interpreted directly as equivalence of the two methods.

---

## 10. Relation Between Figures and Text

Each figure must serve a clearly defined research question.

The following chain of evidence is suggested:

- Figure 1: overall study framework;
- Figure 2: comparison of network structures;
- Figure 3: comparison of single-network intervention targets;
- Figure 4: decomposition of measurement-representation and model differences;
- Figure 5: bidirectional bridge-NIRA;
- Figure 6: cross-domain responses and stability;
- Figure 7: Monte Carlo simulation;
- Figure 8: generalizable model-selection framework.

Each figure should, as far as possible, use several related panels to increase information density.

However, if a component requires separate presentation, figures should not be forced together merely to reduce their number.

---

## 11. Execution and Quality Control

Each analysis is carried out in the following order:

- **Step 1: Define the question.** State which research question and corresponding hypothesis the analysis addresses.
- **Step 2: Check the data.** Check variable definitions, sample size, missingness, distributions, and coding.
- **Step 3: Specify the model.** State the rationale for model choice, parameters, and statistical assumptions.
- **Step 4: Check the implementation.** Consult software documentation and source code, and verify functions and parameters.
- **Step 5: Run the analysis.** Save complete code, logs, and intermediate results.
- **Step 6: Model diagnostics.** Check convergence, stability, and estimation precision.
- **Step 7: Sensitivity analysis.** Conduct the corresponding sensitivity analysis whenever a key assumption or parameter is subject to reasonable uncertainty.
- **Step 8: Summarize results.** Produce structured tables and multipanel figures.
- **Step 9: Methodological review.** Actively look for points that reviewers may question.
- **Step 10: Draw conclusions.** Draw conclusions only from actual results, without exaggerating causal or clinical implications.

---

## 12. Deliverables for Each Completed Piece of Work

Each study module should, as far as possible, deliver:

1. complete R analysis code;
2. data preprocessing code;
3. model parameter settings;
4. statistical analysis results;
5. key diagnostic results;
6. sensitivity analysis results;
7. high-quality multipanel scientific figures;
8. figure legends;
9. results text suitable for the manuscript;
10. a list of issues requiring further verification.

For important methodological decisions, the following should be recorded:

- the decision;
- the rationale;
- alternatives;
- why the alternatives were not adopted;
- the potential impact on the study conclusions.

Final results must not be provided without retaining the analytic process.

---

## 13. Highest-Priority Principles

All subsequent work must follow these principles:

1. **Scientific rigor takes precedence over visual appeal.** Data or statistical results must not be altered to produce attractive figures.
2. **Methodological contribution takes precedence over the number of statistical methods.** Advanced statistical methods must not be accumulated for their own sake; each analysis must have a clear purpose.
3. **Generalizability takes precedence over DSI specificity.** The DSI is an empirical validation platform; the ultimate aim is to provide methodological insight for psychological research in general.
4. **Reproducibility takes precedence over one-off results.** All important results must be reproducible from code, parameters, and data-processing procedures.
5. **Sensitivity analyses serve scientific judgment.** When model assumptions, data structure, or parameter choices may affect conclusions, the corresponding sensitivity analyses should be conducted proactively.
6. **Reasonable upgrades to the original study plan are permitted.** If more valuable methodological questions or more rigorous statistical strategies are identified, they should be proposed and justified proactively. However, any decision that changes the primary research questions, primary outcomes, or analytic strategy must be recorded and confirmed by the investigator.
7. **Every analysis is held to the review standards of leading international journals in psychological methodology.** The ultimate aim is not to complete a clinical network paper that uses many statistical methods, but to establish a reproducible, interpretable, and generalizable methodological framework for identifying intervention targets in psychological networks.
