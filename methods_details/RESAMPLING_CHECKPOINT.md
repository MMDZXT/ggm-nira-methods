# Resampling checkpoint

Rows give the number of usable paired draws and empirical 95% percentile ranges. The first eight decomposition draws checked execution. Counts in the table identify how many usable pairs contribute to each contrast. The fixed five-node psychological source domain makes Top-5 Jaccard uninformative. Thresholded rows compare Ising and GGM on the same binary values, compare cutpoints within each model and attribute, compare each ordinal GGM with its cutpoint variants, or compare each thresholded Ising fit with the occurrence Ising fit. Bridge rows use Top-3 overlap. Full grids, node-level rank differences, and selection frequencies are in the CSV tables.

| Endpoint | Source domain | Pipeline A | Pipeline B | Metric | Pairs | Median | 95% range |
| --- | --- | --- | --- | --- | ---: | ---: | ---: |
| joint | all | ising_occurrence | ggm_frequency | spearman | 1000 | -0.436 | [-0.641, -0.174] |
| joint | all | ising_occurrence | ggm_frequency | kendall | 1000 | -0.287 | [-0.453, -0.108] |
| joint | all | ising_occurrence | ggm_frequency | jaccard1 | 1000 | 0.000 | [0.000, 0.000] |
| joint | all | ising_occurrence | ggm_frequency | jaccard3 | 1000 | 0.000 | [0.000, 0.000] |
| joint | all | ising_occurrence | ggm_frequency | jaccard5 | 1000 | 0.000 | [0.000, 0.000] |
| joint | all | ising_occurrence | ggm_frequency | rbo | 1000 | 0.179 | [0.151, 0.227] |
| joint | all | ising_occurrence | ggm_severity | spearman | 1000 | -0.437 | [-0.644, -0.179] |
| joint | all | ising_occurrence | ggm_severity | kendall | 1000 | -0.292 | [-0.453, -0.113] |
| joint | all | ising_occurrence | ggm_severity | jaccard1 | 1000 | 0.000 | [0.000, 0.000] |
| joint | all | ising_occurrence | ggm_severity | jaccard3 | 1000 | 0.000 | [0.000, 0.000] |
| joint | all | ising_occurrence | ggm_severity | jaccard5 | 1000 | 0.000 | [0.000, 0.000] |
| joint | all | ising_occurrence | ggm_severity | rbo | 1000 | 0.178 | [0.149, 0.228] |
| joint | all | ising_occurrence | ggm_distress | spearman | 1000 | -0.451 | [-0.673, -0.188] |
| joint | all | ising_occurrence | ggm_distress | kendall | 1000 | -0.301 | [-0.476, -0.122] |
| joint | all | ising_occurrence | ggm_distress | jaccard1 | 1000 | 0.000 | [0.000, 0.000] |
| joint | all | ising_occurrence | ggm_distress | jaccard3 | 1000 | 0.000 | [0.000, 0.000] |
| joint | all | ising_occurrence | ggm_distress | jaccard5 | 1000 | 0.000 | [0.000, 0.000] |
| joint | all | ising_occurrence | ggm_distress | rbo | 1000 | 0.177 | [0.148, 0.222] |
| joint | all | ising_occurrence | ggm_occurrence | spearman | 1000 | -0.410 | [-0.628, -0.139] |
| joint | all | ising_occurrence | ggm_occurrence | kendall | 1000 | -0.274 | [-0.439, -0.085] |
| joint | all | ising_occurrence | ggm_occurrence | jaccard1 | 1000 | 0.000 | [0.000, 0.000] |
| joint | all | ising_occurrence | ggm_occurrence | jaccard3 | 1000 | 0.000 | [0.000, 0.000] |
| joint | all | ising_occurrence | ggm_occurrence | jaccard5 | 1000 | 0.000 | [0.000, 0.000] |
| joint | all | ising_occurrence | ggm_occurrence | rbo | 1000 | 0.181 | [0.152, 0.230] |
| bridge | physical | ising_occurrence | ggm_frequency | spearman | 1000 | 0.057 | [-0.329, 0.432] |
| bridge | physical | ising_occurrence | ggm_frequency | kendall | 1000 | 0.043 | [-0.220, 0.304] |
| bridge | physical | ising_occurrence | ggm_frequency | jaccard1 | 1000 | 0.000 | [0.000, 1.000] |
| bridge | physical | ising_occurrence | ggm_frequency | jaccard3 | 1000 | 0.000 | [0.000, 0.500] |
| bridge | physical | ising_occurrence | ggm_frequency | jaccard5 | 1000 | 0.111 | [0.000, 0.429] |
| bridge | physical | ising_occurrence | ggm_frequency | rbo | 1000 | 0.368 | [0.264, 0.573] |
| bridge | physical | ising_occurrence | ggm_severity | spearman | 1000 | 0.051 | [-0.347, 0.419] |
| bridge | physical | ising_occurrence | ggm_severity | kendall | 1000 | 0.037 | [-0.240, 0.297] |
| bridge | physical | ising_occurrence | ggm_severity | jaccard1 | 1000 | 0.000 | [0.000, 1.000] |
| bridge | physical | ising_occurrence | ggm_severity | jaccard3 | 1000 | 0.000 | [0.000, 0.500] |
| bridge | physical | ising_occurrence | ggm_severity | jaccard5 | 1000 | 0.111 | [0.000, 0.429] |
| bridge | physical | ising_occurrence | ggm_severity | rbo | 1000 | 0.367 | [0.256, 0.562] |
| bridge | physical | ising_occurrence | ggm_distress | spearman | 1000 | 0.058 | [-0.335, 0.426] |
| bridge | physical | ising_occurrence | ggm_distress | kendall | 1000 | 0.040 | [-0.227, 0.311] |
| bridge | physical | ising_occurrence | ggm_distress | jaccard1 | 1000 | 0.000 | [0.000, 1.000] |
| bridge | physical | ising_occurrence | ggm_distress | jaccard3 | 1000 | 0.000 | [0.000, 0.500] |
| bridge | physical | ising_occurrence | ggm_distress | jaccard5 | 1000 | 0.111 | [0.000, 0.429] |
| bridge | physical | ising_occurrence | ggm_distress | rbo | 1000 | 0.369 | [0.260, 0.568] |
| bridge | physical | ising_occurrence | ggm_occurrence | spearman | 1000 | 0.075 | [-0.344, 0.443] |
| bridge | physical | ising_occurrence | ggm_occurrence | kendall | 1000 | 0.053 | [-0.233, 0.307] |
| bridge | physical | ising_occurrence | ggm_occurrence | jaccard1 | 1000 | 0.000 | [0.000, 1.000] |
| bridge | physical | ising_occurrence | ggm_occurrence | jaccard3 | 1000 | 0.000 | [0.000, 0.500] |
| bridge | physical | ising_occurrence | ggm_occurrence | jaccard5 | 1000 | 0.111 | [0.000, 0.429] |
| bridge | physical | ising_occurrence | ggm_occurrence | rbo | 1000 | 0.373 | [0.262, 0.580] |
| bridge | psychological | ising_occurrence | ggm_frequency | spearman | 1000 | 0.000 | [-0.900, 0.900] |
| bridge | psychological | ising_occurrence | ggm_frequency | kendall | 1000 | 0.000 | [-0.800, 0.800] |
| bridge | psychological | ising_occurrence | ggm_frequency | jaccard1 | 1000 | 0.000 | [0.000, 1.000] |
| bridge | psychological | ising_occurrence | ggm_frequency | jaccard3 | 1000 | 0.500 | [0.200, 1.000] |
| bridge | psychological | ising_occurrence | ggm_frequency | jaccard5 | 1000 | 1.000 | [1.000, 1.000] |
| bridge | psychological | ising_occurrence | ggm_frequency | rbo | 1000 | 0.810 | [0.738, 0.955] |
| bridge | psychological | ising_occurrence | ggm_severity | spearman | 1000 | -0.100 | [-0.900, 0.900] |
| bridge | psychological | ising_occurrence | ggm_severity | kendall | 1000 | 0.000 | [-0.800, 0.800] |
| bridge | psychological | ising_occurrence | ggm_severity | jaccard1 | 1000 | 0.000 | [0.000, 1.000] |
| bridge | psychological | ising_occurrence | ggm_severity | jaccard3 | 1000 | 0.500 | [0.200, 1.000] |
| bridge | psychological | ising_occurrence | ggm_severity | jaccard5 | 1000 | 1.000 | [1.000, 1.000] |
| bridge | psychological | ising_occurrence | ggm_severity | rbo | 1000 | 0.810 | [0.738, 0.955] |
| bridge | psychological | ising_occurrence | ggm_distress | spearman | 1000 | -0.100 | [-0.900, 0.900] |
| bridge | psychological | ising_occurrence | ggm_distress | kendall | 1000 | 0.000 | [-0.800, 0.800] |
| bridge | psychological | ising_occurrence | ggm_distress | jaccard1 | 1000 | 0.000 | [0.000, 1.000] |
| bridge | psychological | ising_occurrence | ggm_distress | jaccard3 | 1000 | 0.500 | [0.200, 1.000] |
| bridge | psychological | ising_occurrence | ggm_distress | jaccard5 | 1000 | 1.000 | [1.000, 1.000] |
| bridge | psychological | ising_occurrence | ggm_distress | rbo | 1000 | 0.810 | [0.738, 0.955] |
| bridge | psychological | ising_occurrence | ggm_occurrence | spearman | 1000 | 0.000 | [-0.900, 0.900] |
| bridge | psychological | ising_occurrence | ggm_occurrence | kendall | 1000 | 0.000 | [-0.800, 0.800] |
| bridge | psychological | ising_occurrence | ggm_occurrence | jaccard1 | 1000 | 0.000 | [0.000, 1.000] |
| bridge | psychological | ising_occurrence | ggm_occurrence | jaccard3 | 1000 | 0.500 | [0.200, 1.000] |
| bridge | psychological | ising_occurrence | ggm_occurrence | jaccard5 | 1000 | 1.000 | [1.000, 1.000] |
| bridge | psychological | ising_occurrence | ggm_occurrence | rbo | 1000 | 0.810 | [0.738, 0.955] |
| joint | all | ggm_occurrence | ggm_frequency | spearman | 1000 | 0.951 | [0.899, 0.979] |
| joint | all | ggm_occurrence | ggm_frequency | kendall | 1000 | 0.834 | [0.752, 0.899] |
| joint | all | ggm_occurrence | ggm_frequency | jaccard1 | 1000 | 1.000 | [0.000, 1.000] |
| joint | all | ggm_occurrence | ggm_frequency | jaccard3 | 1000 | 0.500 | [0.500, 1.000] |
| joint | all | ggm_occurrence | ggm_frequency | jaccard5 | 1000 | 0.667 | [0.429, 1.000] |
| joint | all | ggm_occurrence | ggm_frequency | rbo | 1000 | 0.885 | [0.732, 0.954] |
| joint | all | ggm_occurrence | ggm_severity | spearman | 1000 | 0.949 | [0.897, 0.979] |
| joint | all | ggm_occurrence | ggm_severity | kendall | 1000 | 0.830 | [0.747, 0.899] |
| joint | all | ggm_occurrence | ggm_severity | jaccard1 | 1000 | 1.000 | [0.000, 1.000] |
| joint | all | ggm_occurrence | ggm_severity | jaccard3 | 1000 | 0.500 | [0.200, 1.000] |
| joint | all | ggm_occurrence | ggm_severity | jaccard5 | 1000 | 0.667 | [0.429, 1.000] |
| joint | all | ggm_occurrence | ggm_severity | rbo | 1000 | 0.873 | [0.727, 0.955] |
| joint | all | ggm_occurrence | ggm_distress | spearman | 1000 | 0.948 | [0.893, 0.976] |
| joint | all | ggm_occurrence | ggm_distress | kendall | 1000 | 0.830 | [0.747, 0.890] |
| joint | all | ggm_occurrence | ggm_distress | jaccard1 | 1000 | 1.000 | [0.000, 1.000] |
| joint | all | ggm_occurrence | ggm_distress | jaccard3 | 1000 | 1.000 | [0.500, 1.000] |
| joint | all | ggm_occurrence | ggm_distress | jaccard5 | 1000 | 0.667 | [0.429, 1.000] |
| joint | all | ggm_occurrence | ggm_distress | rbo | 1000 | 0.887 | [0.755, 0.950] |
| joint | all | ising_occurrence | ising_frequency_ge2 | spearman | 250 | 0.636 | [0.435, 0.811] |
| joint | all | ising_occurrence | ising_frequency_ge2 | jaccard5 | 250 | 0.667 | [0.250, 1.000] |
| joint | all | ising_occurrence | ising_frequency_ge3 | spearman | 250 | 0.575 | [0.363, 0.773] |
| joint | all | ising_occurrence | ising_frequency_ge3 | jaccard5 | 250 | 0.429 | [0.250, 1.000] |
| joint | all | ising_occurrence | ising_severity_ge2 | spearman | 250 | 0.635 | [0.425, 0.796] |
| joint | all | ising_occurrence | ising_severity_ge2 | jaccard5 | 250 | 0.429 | [0.250, 1.000] |
| joint | all | ising_occurrence | ising_severity_ge3 | spearman | 250 | 0.530 | [0.270, 0.721] |
| joint | all | ising_occurrence | ising_severity_ge3 | jaccard5 | 250 | 0.429 | [0.142, 1.000] |
| joint | all | ising_occurrence | ising_distress_ge2 | spearman | 250 | 0.643 | [0.458, 0.805] |
| joint | all | ising_occurrence | ising_distress_ge2 | jaccard5 | 250 | 0.667 | [0.250, 1.000] |
| joint | all | ising_occurrence | ising_distress_ge3 | spearman | 250 | 0.578 | [0.363, 0.765] |
| joint | all | ising_occurrence | ising_distress_ge3 | jaccard5 | 250 | 0.429 | [0.250, 1.000] |
| joint | all | ggm_frequency | ggm_frequency_ge2 | spearman | 250 | 0.895 | [0.807, 0.944] |
| joint | all | ggm_frequency | ggm_frequency_ge2 | jaccard5 | 250 | 0.667 | [0.250, 1.000] |
| joint | all | ggm_frequency | ggm_frequency_ge3 | spearman | 250 | 0.835 | [0.686, 0.907] |
| joint | all | ggm_frequency | ggm_frequency_ge3 | jaccard5 | 250 | 0.429 | [0.250, 1.000] |
| joint | all | ggm_severity | ggm_severity_ge2 | spearman | 250 | 0.876 | [0.771, 0.944] |
| joint | all | ggm_severity | ggm_severity_ge2 | jaccard5 | 250 | 0.429 | [0.250, 1.000] |
| joint | all | ggm_severity | ggm_severity_ge3 | spearman | 250 | 0.790 | [0.608, 0.898] |
| joint | all | ggm_severity | ggm_severity_ge3 | jaccard5 | 250 | 0.429 | [0.250, 0.667] |
| joint | all | ggm_distress | ggm_distress_ge2 | spearman | 250 | 0.889 | [0.788, 0.946] |
| joint | all | ggm_distress | ggm_distress_ge2 | jaccard5 | 250 | 0.667 | [0.250, 1.000] |
| joint | all | ggm_distress | ggm_distress_ge3 | spearman | 250 | 0.796 | [0.638, 0.901] |
| joint | all | ggm_distress | ggm_distress_ge3 | jaccard5 | 250 | 0.429 | [0.250, 1.000] |
| joint | all | ising_frequency_ge2 | ggm_frequency_ge2 | spearman | 250 | -0.380 | [-0.604, -0.115] |
| joint | all | ising_frequency_ge2 | ggm_frequency_ge2 | jaccard5 | 250 | 0.000 | [0.000, 0.111] |
| joint | all | ising_frequency_ge2 | ising_frequency_ge3 | spearman | 250 | 0.545 | [0.322, 0.730] |
| joint | all | ising_frequency_ge2 | ising_frequency_ge3 | jaccard5 | 250 | 0.429 | [0.250, 1.000] |
| joint | all | ggm_frequency_ge2 | ggm_frequency_ge3 | spearman | 250 | 0.786 | [0.619, 0.883] |
| joint | all | ggm_frequency_ge2 | ggm_frequency_ge3 | jaccard5 | 250 | 0.429 | [0.250, 0.667] |
| joint | all | ising_frequency_ge3 | ggm_frequency_ge3 | spearman | 250 | -0.298 | [-0.544, -0.019] |
| joint | all | ising_frequency_ge3 | ggm_frequency_ge3 | jaccard5 | 250 | 0.000 | [0.000, 0.111] |
| joint | all | ising_severity_ge2 | ggm_severity_ge2 | spearman | 250 | -0.324 | [-0.561, -0.035] |
| joint | all | ising_severity_ge2 | ggm_severity_ge2 | jaccard5 | 250 | 0.000 | [0.000, 0.111] |
| joint | all | ising_severity_ge2 | ising_severity_ge3 | spearman | 250 | 0.514 | [0.240, 0.728] |
| joint | all | ising_severity_ge2 | ising_severity_ge3 | jaccard5 | 250 | 0.429 | [0.250, 1.000] |
| joint | all | ggm_severity_ge2 | ggm_severity_ge3 | spearman | 250 | 0.729 | [0.528, 0.860] |
| joint | all | ggm_severity_ge2 | ggm_severity_ge3 | jaccard5 | 250 | 0.429 | [0.111, 0.667] |
| joint | all | ising_severity_ge3 | ggm_severity_ge3 | spearman | 250 | -0.277 | [-0.589, 0.023] |
| joint | all | ising_severity_ge3 | ggm_severity_ge3 | jaccard5 | 250 | 0.000 | [0.000, 0.111] |
| joint | all | ising_distress_ge2 | ggm_distress_ge2 | spearman | 250 | -0.392 | [-0.640, -0.159] |
| joint | all | ising_distress_ge2 | ggm_distress_ge2 | jaccard5 | 250 | 0.000 | [0.000, 0.111] |
| joint | all | ising_distress_ge2 | ising_distress_ge3 | spearman | 250 | 0.562 | [0.325, 0.754] |
| joint | all | ising_distress_ge2 | ising_distress_ge3 | jaccard5 | 250 | 0.429 | [0.250, 1.000] |
| joint | all | ggm_distress_ge2 | ggm_distress_ge3 | spearman | 250 | 0.758 | [0.553, 0.873] |
| joint | all | ggm_distress_ge2 | ggm_distress_ge3 | jaccard5 | 250 | 0.429 | [0.250, 0.667] |
| joint | all | ising_distress_ge3 | ggm_distress_ge3 | spearman | 250 | -0.308 | [-0.573, -0.025] |
| joint | all | ising_distress_ge3 | ggm_distress_ge3 | jaccard5 | 250 | 0.000 | [0.000, 0.111] |
| bridge | physical | ising_occurrence | ising_frequency_ge2 | spearman | 250 | 0.022 | [-0.355, 0.395] |
| bridge | physical | ising_occurrence | ising_frequency_ge2 | jaccard3 | 250 | 0.000 | [0.000, 0.500] |
| bridge | physical | ising_occurrence | ising_frequency_ge3 | spearman | 250 | 0.005 | [-0.331, 0.431] |
| bridge | physical | ising_occurrence | ising_frequency_ge3 | jaccard3 | 250 | 0.000 | [0.000, 0.500] |
| bridge | physical | ising_occurrence | ising_severity_ge2 | spearman | 250 | 0.031 | [-0.331, 0.410] |
| bridge | physical | ising_occurrence | ising_severity_ge2 | jaccard3 | 250 | 0.000 | [0.000, 0.432] |
| bridge | physical | ising_occurrence | ising_severity_ge3 | spearman | 250 | 0.000 | [-0.439, 0.353] |
| bridge | physical | ising_occurrence | ising_severity_ge3 | jaccard3 | 250 | 0.000 | [0.000, 0.500] |
| bridge | physical | ising_occurrence | ising_distress_ge2 | spearman | 250 | 0.046 | [-0.346, 0.428] |
| bridge | physical | ising_occurrence | ising_distress_ge2 | jaccard3 | 250 | 0.000 | [0.000, 0.463] |
| bridge | physical | ising_occurrence | ising_distress_ge3 | spearman | 250 | -0.009 | [-0.338, 0.379] |
| bridge | physical | ising_occurrence | ising_distress_ge3 | jaccard3 | 250 | 0.000 | [0.000, 0.500] |
| bridge | physical | ggm_frequency | ggm_frequency_ge2 | spearman | 250 | 0.885 | [0.770, 0.947] |
| bridge | physical | ggm_frequency | ggm_frequency_ge2 | jaccard3 | 250 | 0.500 | [0.200, 1.000] |
| bridge | physical | ggm_frequency | ggm_frequency_ge3 | spearman | 250 | 0.778 | [0.596, 0.892] |
| bridge | physical | ggm_frequency | ggm_frequency_ge3 | jaccard3 | 250 | 0.500 | [0.200, 1.000] |
| bridge | physical | ggm_severity | ggm_severity_ge2 | spearman | 250 | 0.862 | [0.739, 0.937] |
| bridge | physical | ggm_severity | ggm_severity_ge2 | jaccard3 | 250 | 0.500 | [0.200, 1.000] |
| bridge | physical | ggm_severity | ggm_severity_ge3 | spearman | 250 | 0.747 | [0.514, 0.888] |
| bridge | physical | ggm_severity | ggm_severity_ge3 | jaccard3 | 250 | 0.500 | [0.200, 1.000] |
| bridge | physical | ggm_distress | ggm_distress_ge2 | spearman | 250 | 0.862 | [0.734, 0.954] |
| bridge | physical | ggm_distress | ggm_distress_ge2 | jaccard3 | 250 | 0.500 | [0.200, 1.000] |
| bridge | physical | ggm_distress | ggm_distress_ge3 | spearman | 250 | 0.757 | [0.553, 0.890] |
| bridge | physical | ggm_distress | ggm_distress_ge3 | jaccard3 | 250 | 0.500 | [0.200, 1.000] |
| bridge | physical | ising_frequency_ge2 | ggm_frequency_ge2 | spearman | 250 | 0.058 | [-0.310, 0.485] |
| bridge | physical | ising_frequency_ge2 | ggm_frequency_ge2 | jaccard3 | 250 | 0.000 | [0.000, 0.432] |
| bridge | physical | ising_frequency_ge2 | ising_frequency_ge3 | spearman | 250 | 0.021 | [-0.416, 0.373] |
| bridge | physical | ising_frequency_ge2 | ising_frequency_ge3 | jaccard3 | 250 | 0.000 | [0.000, 0.500] |
| bridge | physical | ggm_frequency_ge2 | ggm_frequency_ge3 | spearman | 250 | 0.762 | [0.538, 0.892] |
| bridge | physical | ggm_frequency_ge2 | ggm_frequency_ge3 | jaccard3 | 250 | 0.500 | [0.200, 1.000] |
| bridge | physical | ising_frequency_ge3 | ggm_frequency_ge3 | spearman | 250 | 0.019 | [-0.406, 0.421] |
| bridge | physical | ising_frequency_ge3 | ggm_frequency_ge3 | jaccard3 | 250 | 0.000 | [0.000, 0.500] |
| bridge | physical | ising_severity_ge2 | ggm_severity_ge2 | spearman | 250 | 0.066 | [-0.400, 0.462] |
| bridge | physical | ising_severity_ge2 | ggm_severity_ge2 | jaccard3 | 250 | 0.000 | [0.000, 0.500] |
| bridge | physical | ising_severity_ge2 | ising_severity_ge3 | spearman | 250 | -0.000 | [-0.411, 0.430] |
| bridge | physical | ising_severity_ge2 | ising_severity_ge3 | jaccard3 | 250 | 0.000 | [0.000, 0.432] |
| bridge | physical | ggm_severity_ge2 | ggm_severity_ge3 | spearman | 250 | 0.712 | [0.492, 0.870] |
| bridge | physical | ggm_severity_ge2 | ggm_severity_ge3 | jaccard3 | 250 | 0.500 | [0.000, 1.000] |
| bridge | physical | ising_severity_ge3 | ggm_severity_ge3 | spearman | 250 | 0.015 | [-0.420, 0.392] |
| bridge | physical | ising_severity_ge3 | ggm_severity_ge3 | jaccard3 | 250 | 0.000 | [0.000, 0.200] |
| bridge | physical | ising_distress_ge2 | ggm_distress_ge2 | spearman | 250 | 0.016 | [-0.342, 0.412] |
| bridge | physical | ising_distress_ge2 | ggm_distress_ge2 | jaccard3 | 250 | 0.000 | [0.000, 0.463] |
| bridge | physical | ising_distress_ge2 | ising_distress_ge3 | spearman | 250 | 0.022 | [-0.332, 0.431] |
| bridge | physical | ising_distress_ge2 | ising_distress_ge3 | jaccard3 | 250 | 0.000 | [0.000, 0.200] |
| bridge | physical | ggm_distress_ge2 | ggm_distress_ge3 | spearman | 250 | 0.711 | [0.455, 0.862] |
| bridge | physical | ggm_distress_ge2 | ggm_distress_ge3 | jaccard3 | 250 | 0.500 | [0.200, 1.000] |
| bridge | physical | ising_distress_ge3 | ggm_distress_ge3 | spearman | 250 | 0.028 | [-0.329, 0.402] |
| bridge | physical | ising_distress_ge3 | ggm_distress_ge3 | jaccard3 | 250 | 0.000 | [0.000, 0.500] |
| bridge | psychological | ising_occurrence | ising_frequency_ge2 | spearman | 250 | 0.000 | [-0.900, 0.900] |
| bridge | psychological | ising_occurrence | ising_frequency_ge2 | jaccard3 | 250 | 0.500 | [0.200, 1.000] |
| bridge | psychological | ising_occurrence | ising_frequency_ge3 | spearman | 250 | 0.000 | [-0.900, 0.900] |
| bridge | psychological | ising_occurrence | ising_frequency_ge3 | jaccard3 | 250 | 0.500 | [0.200, 1.000] |
| bridge | psychological | ising_occurrence | ising_severity_ge2 | spearman | 250 | -0.100 | [-0.900, 0.877] |
| bridge | psychological | ising_occurrence | ising_severity_ge2 | jaccard3 | 250 | 0.500 | [0.200, 1.000] |
| bridge | psychological | ising_occurrence | ising_severity_ge3 | spearman | 250 | 0.000 | [-0.900, 0.877] |
| bridge | psychological | ising_occurrence | ising_severity_ge3 | jaccard3 | 250 | 0.500 | [0.200, 1.000] |
| bridge | psychological | ising_occurrence | ising_distress_ge2 | spearman | 250 | 0.100 | [-0.900, 0.900] |
| bridge | psychological | ising_occurrence | ising_distress_ge2 | jaccard3 | 250 | 0.500 | [0.200, 1.000] |
| bridge | psychological | ising_occurrence | ising_distress_ge3 | spearman | 250 | -0.100 | [-0.877, 0.900] |
| bridge | psychological | ising_occurrence | ising_distress_ge3 | jaccard3 | 250 | 0.500 | [0.200, 1.000] |
| bridge | psychological | ggm_frequency | ggm_frequency_ge2 | spearman | 250 | 0.900 | [0.400, 1.000] |
| bridge | psychological | ggm_frequency | ggm_frequency_ge2 | jaccard3 | 250 | 1.000 | [0.500, 1.000] |
| bridge | psychological | ggm_frequency | ggm_frequency_ge3 | spearman | 250 | 0.600 | [-0.177, 1.000] |
| bridge | psychological | ggm_frequency | ggm_frequency_ge3 | jaccard3 | 250 | 0.500 | [0.200, 1.000] |
| bridge | psychological | ggm_severity | ggm_severity_ge2 | spearman | 250 | 0.800 | [0.000, 1.000] |
| bridge | psychological | ggm_severity | ggm_severity_ge2 | jaccard3 | 250 | 0.500 | [0.268, 1.000] |
| bridge | psychological | ggm_severity | ggm_severity_ge3 | spearman | 250 | 0.700 | [-0.100, 1.000] |
| bridge | psychological | ggm_severity | ggm_severity_ge3 | jaccard3 | 250 | 0.500 | [0.200, 1.000] |
| bridge | psychological | ggm_distress | ggm_distress_ge2 | spearman | 250 | 0.900 | [0.623, 1.000] |
| bridge | psychological | ggm_distress | ggm_distress_ge2 | jaccard3 | 250 | 1.000 | [0.500, 1.000] |
| bridge | psychological | ggm_distress | ggm_distress_ge3 | spearman | 250 | 0.900 | [0.200, 1.000] |
| bridge | psychological | ggm_distress | ggm_distress_ge3 | jaccard3 | 250 | 1.000 | [0.500, 1.000] |
| bridge | psychological | ising_frequency_ge2 | ggm_frequency_ge2 | spearman | 250 | 0.000 | [-0.900, 0.900] |
| bridge | psychological | ising_frequency_ge2 | ggm_frequency_ge2 | jaccard3 | 250 | 0.500 | [0.200, 1.000] |
| bridge | psychological | ising_frequency_ge2 | ising_frequency_ge3 | spearman | 250 | 0.000 | [-0.877, 0.900] |
| bridge | psychological | ising_frequency_ge2 | ising_frequency_ge3 | jaccard3 | 250 | 0.500 | [0.200, 1.000] |
| bridge | psychological | ggm_frequency_ge2 | ggm_frequency_ge3 | spearman | 250 | 0.400 | [-0.578, 0.900] |
| bridge | psychological | ggm_frequency_ge2 | ggm_frequency_ge3 | jaccard3 | 250 | 0.500 | [0.200, 1.000] |
| bridge | psychological | ising_frequency_ge3 | ggm_frequency_ge3 | spearman | 250 | -0.100 | [-0.877, 0.877] |
| bridge | psychological | ising_frequency_ge3 | ggm_frequency_ge3 | jaccard3 | 250 | 0.500 | [0.200, 1.000] |
| bridge | psychological | ising_severity_ge2 | ggm_severity_ge2 | spearman | 250 | 0.100 | [-0.877, 0.800] |
| bridge | psychological | ising_severity_ge2 | ggm_severity_ge2 | jaccard3 | 250 | 0.500 | [0.200, 1.000] |
| bridge | psychological | ising_severity_ge2 | ising_severity_ge3 | spearman | 250 | 0.100 | [-0.900, 0.900] |
| bridge | psychological | ising_severity_ge2 | ising_severity_ge3 | jaccard3 | 250 | 0.500 | [0.200, 1.000] |
| bridge | psychological | ggm_severity_ge2 | ggm_severity_ge3 | spearman | 250 | 0.600 | [-0.300, 1.000] |
| bridge | psychological | ggm_severity_ge2 | ggm_severity_ge3 | jaccard3 | 250 | 0.500 | [0.200, 1.000] |
| bridge | psychological | ising_severity_ge3 | ggm_severity_ge3 | spearman | 250 | 0.000 | [-0.900, 0.900] |
| bridge | psychological | ising_severity_ge3 | ggm_severity_ge3 | jaccard3 | 250 | 0.500 | [0.200, 1.000] |
| bridge | psychological | ising_distress_ge2 | ggm_distress_ge2 | spearman | 250 | 0.000 | [-0.900, 0.900] |
| bridge | psychological | ising_distress_ge2 | ggm_distress_ge2 | jaccard3 | 250 | 0.500 | [0.200, 1.000] |
| bridge | psychological | ising_distress_ge2 | ising_distress_ge3 | spearman | 250 | 0.100 | [-0.900, 0.900] |
| bridge | psychological | ising_distress_ge2 | ising_distress_ge3 | jaccard3 | 250 | 0.500 | [0.200, 1.000] |
| bridge | psychological | ggm_distress_ge2 | ggm_distress_ge3 | spearman | 250 | 0.800 | [0.100, 1.000] |
| bridge | psychological | ggm_distress_ge2 | ggm_distress_ge3 | jaccard3 | 250 | 1.000 | [0.500, 1.000] |
| bridge | psychological | ising_distress_ge3 | ggm_distress_ge3 | spearman | 250 | -0.050 | [-0.900, 0.900] |
| bridge | psychological | ising_distress_ge3 | ggm_distress_ge3 | jaccard3 | 250 | 0.500 | [0.200, 1.000] |
| joint | all | ggm_occurrence | ising_tilt_occurrence | spearman | 200 | -0.482 | [-0.654, -0.302] |
| joint | all | ggm_occurrence | ising_tilt_occurrence | jaccard5 | 200 | 0.000 | [0.000, 0.000] |
| joint | all | ggm_frequency | ising_tilt_occurrence | spearman | 200 | -0.527 | [-0.684, -0.322] |
| joint | all | ggm_frequency | ising_tilt_occurrence | jaccard5 | 200 | 0.000 | [0.000, 0.000] |
| joint | all | ggm_severity | ising_tilt_occurrence | spearman | 200 | -0.528 | [-0.666, -0.356] |
| joint | all | ggm_severity | ising_tilt_occurrence | jaccard5 | 200 | 0.000 | [0.000, 0.000] |
| joint | all | ggm_distress | ising_tilt_occurrence | spearman | 200 | -0.545 | [-0.710, -0.339] |
| joint | all | ggm_distress | ising_tilt_occurrence | jaccard5 | 200 | 0.000 | [0.000, 0.000] |
| bridge | physical | ggm_occurrence | ising_tilt_occurrence | spearman | 200 | 0.285 | [-0.033, 0.601] |
| bridge | physical | ggm_occurrence | ising_tilt_occurrence | jaccard3 | 200 | 0.000 | [0.000, 0.200] |
| bridge | physical | ggm_frequency | ising_tilt_occurrence | spearman | 200 | 0.240 | [-0.068, 0.566] |
| bridge | physical | ggm_frequency | ising_tilt_occurrence | jaccard3 | 200 | 0.000 | [0.000, 0.500] |
| bridge | physical | ggm_severity | ising_tilt_occurrence | spearman | 200 | 0.232 | [-0.104, 0.573] |
| bridge | physical | ggm_severity | ising_tilt_occurrence | jaccard3 | 200 | 0.000 | [0.000, 0.500] |
| bridge | physical | ggm_distress | ising_tilt_occurrence | spearman | 200 | 0.235 | [-0.119, 0.570] |
| bridge | physical | ggm_distress | ising_tilt_occurrence | jaccard3 | 200 | 0.000 | [0.000, 0.200] |
| bridge | psychological | ggm_occurrence | ising_tilt_occurrence | spearman | 200 | -0.100 | [-0.900, 0.900] |
| bridge | psychological | ggm_occurrence | ising_tilt_occurrence | jaccard3 | 200 | 0.500 | [0.200, 1.000] |
| bridge | psychological | ggm_frequency | ising_tilt_occurrence | spearman | 200 | -0.200 | [-0.900, 0.900] |
| bridge | psychological | ggm_frequency | ising_tilt_occurrence | jaccard3 | 200 | 0.500 | [0.200, 1.000] |
| bridge | psychological | ggm_severity | ising_tilt_occurrence | spearman | 200 | -0.200 | [-0.900, 0.900] |
| bridge | psychological | ggm_severity | ising_tilt_occurrence | jaccard3 | 200 | 0.500 | [0.200, 1.000] |
| bridge | psychological | ggm_distress | ising_tilt_occurrence | spearman | 200 | -0.200 | [-0.900, 0.900] |
| bridge | psychological | ggm_distress | ising_tilt_occurrence | jaccard3 | 200 | 0.500 | [0.200, 1.000] |

## Within-draw change in cross-model agreement

Differences are the higher cutpoint minus the lower cutpoint. Rows use draws with finite agreement at both thresholds.
All contrasts reached the 250-draw target.

| Attribute | Metric | Usable / attempted | Median change | 95% percentile range |
| --- | --- | ---: | ---: | ---: |
| distress | jaccard5 | 250 / 250 | 0.000 | [-0.111, 0.111] |
| frequency | jaccard5 | 250 / 250 | 0.000 | [-0.111, 0.111] |
| severity | jaccard5 | 250 / 250 | 0.000 | [-0.111, 0.111] |
| distress | spearman | 250 / 250 | 0.077 | [-0.247, 0.377] |
| frequency | spearman | 250 / 250 | 0.089 | [-0.222, 0.412] |
| severity | spearman | 250 / 250 | 0.057 | [-0.379, 0.425] |

## Decomposition fitting diagnostics

Counts describe execution on the saved decomposition draws. Repair counts refer to the latent association input. Warnings can accompany returned results.

| Pipeline | Attempted | Returned | Warning recorded | Positive-definite repair |
| --- | ---: | ---: | ---: | ---: |
| ggm_distress | 250 | 250 | 250 | 182 |
| ggm_distress_ge2 | 250 | 250 | 250 | 250 |
| ggm_distress_ge3 | 250 | 250 | 250 | 250 |
| ggm_frequency | 250 | 250 | 250 | 167 |
| ggm_frequency_ge2 | 250 | 250 | 250 | 250 |
| ggm_frequency_ge3 | 250 | 250 | 250 | 250 |
| ggm_occurrence | 250 | 250 | 250 | 248 |
| ggm_severity | 250 | 250 | 250 | 167 |
| ggm_severity_ge2 | 250 | 250 | 250 | 250 |
| ggm_severity_ge3 | 250 | 250 | 250 | 250 |
| ising_distress_ge2 | 250 | 250 | 0 | — |
| ising_distress_ge3 | 250 | 250 | 1 | — |
| ising_frequency_ge2 | 250 | 250 | 0 | — |
| ising_frequency_ge3 | 250 | 250 | 0 | — |
| ising_occurrence | 250 | 250 | 0 | — |
| ising_severity_ge2 | 250 | 250 | 0 | — |
| ising_severity_ge3 | 250 | 250 | 0 | — |

## GGM fitting diagnostics

- ggm_distress, 100.0% successful fits and 75.1% requiring a PD projection.
- ggm_frequency, 100.0% successful fits and 66.9% requiring a PD projection.
- ggm_occurrence, 100.0% successful fits and 99.3% requiring a PD projection.
- ggm_severity, 100.0% successful fits and 69.9% requiring a PD projection.
