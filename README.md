# CAD Biomarker Analysis
This repository documents a secondary R-based analysis of an existing 100-patient coronary angiography cohort. The project evaluates the discrimination and association of three peripheral blood-cell ratios; neutrophil-to-lymphocyte ratio (NLR), platelet-to-lymphocyte ratio (PLR), and neutrophil-to-monocyte ratio (NMR), across two outcomes: CAD presence and angiographic severity.
* Reanalysis of published clinical data in R 
* original analysis conducted in SPSS
  
**[Relationship between the Extent of Coronary Artery Disease and Neutrophil-to-Lymphocyte, Neutrophil-to-Monocyte, and Platelet-to-Lymphocyte Ratios in Coronary Angiography Patients ]**
Published in *[African Journal of Biological Sciences]* — [2024]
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
The R workflow uses haven, tidyverse, pROC, and patchwork. It includes data preparation, ROC analysis, AUC estimation with 99.5% confidence intervals, selected pairwise DeLong tests, descriptive summaries, boxplots, scatterplots, and Spearman correlations.
## Results

### ROC 1 — CAD Presence vs Absence (79 vs 21)
| Marker | AUC   | 99.5% CI      |
|--------|-------|---------------|
| NLR    | 0.797 | 0.692 – 0.901 |
| PLR    | 0.772 | 0.666 – 0.877 |
| NMR    | 0.656 | 0.528 – 0.784 |

### ROC 2 — CAD Severity (CAD patients only)
High vs low/intermediate CAD (12 vs 67)
| Marker | AUC   | 99.5% CI      |
|--------|-------|---------------|
| NLR    | 0.820 | 0.683 – 0.958 |
| PLR    | 0.783 | 0.643 – 0.923 |
| NMR    | 0.752 | 0.617 – 0.887 |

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
The non-significant comparisons do not establish equivalent performance. A PLR-versus-NMR DeLong comparison is not reported in the notebook.

# Correlation with SYNTAX score
- NLR: Spearman r = 0.586, p < 0.001.
- PLR: Spearman r = 0.508, p < 0.001.
- NMR: Spearman r = 0.341, p < 0.001.

**Key finding:**
All three ratios demonstrated positive associations with SYNTAX scores, with NLR showing the strongest correlation.

 ## Interpretation
The findings illustrate why biomarker performance should be considered in relation to the specific clinical outcome being investigated.
NLR demonstrated the highest observed AUC for both CAD detection and severity classification. However, NMR showed different discriminatory performance across the two outcomes, with a higher observed AUC for severity classification than for CAD detection.
Although NMR did not demonstrate a statistically significant difference from NLR in the severity comparison, this finding should not be interpreted as evidence of equivalent performance. The small number of patients with high SYNTAX scores limits the strength of this comparison.
These results support further investigation of routine inflammatory blood-cell ratios as accessible markers of CAD presence and angiographic disease burden.

## Limitations
- The analysis used an existing cohort of 100 patients, limiting the statistical power of some comparisons.
- The high-severity subgroup included only 12 patients, resulting in considerable uncertainty around severity-related estimates.
- The analysis was conducted using the original clinical dataset and does not constitute external validation.
- Peripheral blood-cell ratios provide indirect measures of systemic inflammation and cannot independently establish the underlying cellular or molecular mechanisms of coronary atherosclerosis.
- The findings require evaluation in larger, independent cohorts before clinical application can be considered.

## Conclusion
This independent R-based reanalysis provided an opportunity to revisit previously published clinical data and examine biomarker performance across two distinct CAD outcomes.
NLR demonstrated the highest observed discriminatory performance in both analyses, while NMR showed outcome-dependent performance that warrants further investigation. The project also reinforced the importance of distinguishing between statistical association, discriminatory performance, and evidence of clinical utility.
Beyond revisiting the original findings, this project provided practical experience in data preparation, statistical analysis, ROC methodology, biomarker evaluation, and reproducible research using R.

## Methodology Note
Severity analysis excludes No CAD patients - testing whether markers distinguish mild from severe CAD within confirmed cases only. Minor AUC difference from published paper (NLR 0.850 vs 0.820) reflects this stricter comparison.

## Data Note
Dataset collected as part of original clinical research and is not publicly available. Notebook shared for methodological 
transparency and reproducibility.
