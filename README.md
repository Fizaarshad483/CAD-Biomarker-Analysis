# CAD Biomarker Analysis
This repository documents a secondary R-based analysis of an existing 100-patient coronary angiography cohort. The project evaluates the discrimination and association of three peripheral blood-cell ratios; neutrophil-to-lymphocyte ratio (NLR), platelet-to-lymphocyte ratio (PLR), and neutrophil-to-monocyte ratio (NMR), across two outcomes: CAD presence and angiographic severity.
* Reanalysis of published clinical data in R 
* original analysis conducted in SPSS
  
**Arshad, F., et al. (2024).[Relationship between the Extent of Coronary Artery Disease and Neutrophil-to-Lymphocyte, Neutrophil-to-Monocyte, and Platelet-to-Lymphocyte Ratios in Coronary Angiography Patients ]**
Published in *[African Journal of Biological Sciences]* [2024]
doi: 10.48047/AFJBS.6.14.2024.12646-12670
# Research questions
1. How well do NLR, PLR, and NMR discriminate CAD from no CAD?
2. Among participants with CAD, how well do the ratios distinguish high SYNTAX category from low/intermediate categories?
3. How are the ratios associated with the SYNTAX score?

# Dataset and cohort
- Total cohort: 100 patients undergoing coronary angiography.
- Source dataset: primary clinical data collected prospectively by the original research team and initially entered/screened in SPSS.
- Reanalysis: dataset imported into R for secondary analysis.
- CAD presence analysis: 79 CAD and 21 no-CAD participants.
- Severity analysis among CAD cases: 67 low/intermediate and 12 high-severity participants.
- Patient-level data are not included in this public repository.

# Methods
The analysis was independently conducted in R using the following packages:
- haven for importing SPSS data.
- tidyverse for data preparation, manipulation, and visualization.
- pROC for ROC analysis, confidence intervals, and statistical comparisons.
- patchwork for arranging plots.

The analytical workflow included:

1. Importing and preparing the SPSS dataset, including removal of variable labels and creation of binary outcome variables.
2. Descriptive statistics of NLR, PLR, and NMR across SYNTAX categories, including means and standard deviations.
3. ROC curve analysis for CAD presence and angiographic severity.
4. Area under the curve (AUC) estimation.
5. Exploratory optimal cutoff estimation using Youden's index, with corresponding sensitivity and specificity.
6. Pairwise comparisons of selected ROC curves using DeLong's test.
7. Spearman rank correlation with SYNTAX scores.
8. Generation of ROC curves, boxplots, and scatterplots with linear trend lines.
   
## Results

### ROC 1 — CAD Presence vs Absence (79 vs 21)
| Marker | AUC   |       CI      |
|--------|-------|---------------|
| NLR    | 0.797 | 0.692 – 0.901 |
| PLR    | 0.772 | 0.666 – 0.877 |
| NMR    | 0.656 | 0.528 – 0.784 |

NLR demonstrated the highest observed discriminatory performance, followed by PLR. NMR showed comparatively lower discrimination.

### ROC 2 — CAD Severity (CAD patients only)
High vs low/intermediate CAD (12 vs 67)
| Marker | AUC   |       CI      |
|--------|-------|---------------|
| NLR    | 0.820 | 0.683 – 0.958 |
| PLR    | 0.783 | 0.643 – 0.923 |
| NMR    | 0.752 | 0.617 – 0.887 |

NLR again demonstrated the highest observed AUC. NMR showed a higher AUC in this severity analysis than in the CAD detection analysis.

However, the small high-severity subgroup limits the precision of these estimates.

## Statistical Comparison (DeLong's Test)

### ROC 1 — CAD Presence
| Comparison | p-value | Result                   |
|------------|---------|--------------------------|
| NLR vs PLR | 0.591   | No significant difference|
| NLR vs NMR | 0.015   | NLR significantly better |

### ROC 2 — CAD Severity
| Comparison | p-value | Result                   |
|------------|---------|--------------------------|
| NLR vs PLR | 0.548   | No significant difference|
| NLR vs NMR | 0.361   | No significant difference|

**Key finding:**
The non-significant comparisons do not establish equivalent diagnostic performance. They indicate that a statistically significant difference was not demonstrated in this cohort. A PLR-versus-NMR DeLong comparison is not reported in the notebook.

# Correlation with SYNTAX score
Spearman rank correlation was used to examine the association between each biomarker and SYNTAX scores across the full cohort of 100 patients.

- NLR: Spearman r = 0.586, p < 0.001 
- PLR: Spearman r = 0.508, p < 0.001 
- NMR: Spearman r = 0.341, p < 0.001 

**Key finding:**
All three ratios demonstrated positive associations with SYNTAX scores, with NLR showing the strongest correlation. The reported p-values are approximate because tied observations prevented exact p-value calculation.

 ## Interpretation
This independent R-based reanalysis provided an opportunity to revisit previously published clinical data and examine biomarker performance across two distinct CAD outcomes.

NLR demonstrated the highest observed AUC for both CAD detection and severity classification. However, NMR showed different discriminatory performance across the two outcomes, with a higher observed AUC for severity classification than for CAD detection.

Although NMR did not demonstrate a statistically significant difference from NLR in the severity comparison, this finding should not be interpreted as evidence of equivalent performance. The small number of patients with high SYNTAX scores limits the strength of this comparison.

The positive correlations also indicate that higher values of these ratios were associated with higher SYNTAX scores in this cohort. However, these associations do not establish causation or identify the underlying cellular mechanisms.

Overall, the findings support further investigation of routine inflammatory blood-cell ratios as accessible markers of CAD presence and angiographic disease burden.

## Limitations
- The analysis used an existing cohort of 100 patients, limiting the statistical power of some comparisons.
- The high-severity subgroup included only 12 patients, resulting in considerable uncertainty around severity-related estimates.
- The analysis was conducted using the original clinical dataset and does not constitute external validation.
- Spearman correlations were unadjusted and do not account for potential confounding variables.
-  Peripheral blood-cell ratios provide indirect measures of systemic inflammation and cannot independently establish the underlying cellular or molecular mechanisms of coronary atherosclerosis.
-  Exploratory Youden-index cutoffs from this cohort should not be interpreted as clinically validated thresholds.
- The findings require evaluation in larger, independent cohorts before clinical application can be considered.

## Conclusion
This independent R-based reanalysis provided an opportunity to revisit previously published clinical data and examine biomarker performance across two distinct CAD outcomes.
NLR demonstrated the highest observed discriminatory performance in both analyses, while NMR showed outcome-dependent performance that warrants further investigation. The project also reinforced the importance of distinguishing between statistical association, discriminatory performance, and evidence of clinical utility.
Beyond revisiting the original findings, this project provided practical experience in data preparation, statistical analysis, ROC methodology, biomarker evaluation, and reproducible research using R.

## Methodology Note
Severity analysis excludes No CAD patients - testing whether markers distinguish mild from severe CAD within confirmed cases only. Minor AUC difference from published paper (NLR 0.850 vs 0.820) reflects this stricter comparison.

## Data Note
The R analysis code and generated visualizations are shared in this repository to support methodological transparency.

Patient-level clinical data are not publicly available because of confidentiality and ethical considerations. Consequently, the complete analysis cannot be independently rerun without access to the original dataset.

**Author**: Fiza Arshad
**Analysis**: Independent secondary analysis in R
**Date**: May 2026
