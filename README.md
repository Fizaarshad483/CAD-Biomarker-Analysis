# CAD Biomarker Analysis
R-based analysis of NLR, PLR, and NMR as predictors of CAD diagnosis and severity using ROC curves.
* Reanalysis of published clinical data in R 
* original analysis conducted in SPSS
  
**[Relationship between the Extent of Coronary Artery Disease and Neutrophil-to-Lymphocyte, Neutrophil-to-Monocyte, and Platelet-to-Lymphocyte Ratios in Coronary Angiography Patients ]**
Published in *[African Journal of Biological Sciences]* — [2024]
doi: 10.48047/AFJBS.6.14.2024.12646-12670

## Results

### ROC 1 — CAD Presence vs Absence
| Marker | AUC   | 99.5% CI      |
|--------|-------|---------------|
| NLR    | 0.797 | 0.692 – 0.901 |
| PLR    | 0.772 | 0.666 – 0.877 |
| NMR    | 0.656 | 0.528 – 0.784 |

### ROC 2 — CAD Severity (CAD patients only)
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
NMR underperforms for detecting CAD presence but performs comparably to NLR for predicting severity. This supports NMR as a novel severity stratification marker in confirmed CAD patients.

## Methodology Note
Severity analysis excludes No CAD patients - testing whether markers distinguish mild from severe CAD within confirmed cases only. Minor AUC difference from published paper (NLR 0.850 vs 0.820) reflects this stricter comparison.

## Data Note
Dataset collected as part of original clinical research and is not publicly available. Notebook shared for methodological 
transparency and reproducibility.
