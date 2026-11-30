# =============================================================
# CAD SEVERITY PREDICTION USING INFLAMMATORY RATIOS
# Reanalysis of published data in R (originally analysed in SPSS)
# Author: Fiza Arshad
# Paper: NLR, NMR, PLR as Predictors of CAD Severity
# =============================================================


# -------------------------------------------------------------
# STEP 1: INSTALL AND LOAD PACKAGES
# -------------------------------------------------------------
# WHY: R doesn't come with everything built in. We load packages
# that give us the tools we need.
# haven    = reads your SPSS .sav file into R
# tidyverse = cleans and manipulates data (dplyr, ggplot2 inside)
# pROC     = calculates ROC curves and AUC values
# ggplot2  = creates publication-quality plots (inside tidyverse)
# patchwork = arranges multiple plots side by side

install.packages(c("haven", "tidyverse", "pROC", "patchwork"), 
                 repos = "https://cran.r-project.org")

library(haven)
library(tidyverse)
library(pROC)
library(patchwork)


# -------------------------------------------------------------
# STEP 2: LOAD YOUR DATA
# -------------------------------------------------------------
# WHY: We bring your SPSS file into R. haven::read_sav() reads
# .sav files directly — no need to export to CSV first.
# Change the file path below to wherever your .sav file is saved.

df <- read_sav("JMF_2023__Data___NEW_FINAL__10_02_24.sav")

# Always check your data loaded correctly
glimpse(df)        # shows column names, types, first values
dim(df)            # rows x columns
summary(df$NLR)    # quick check on your main variable


# -------------------------------------------------------------
# STEP 3: CLEAN AND PREPARE THE DATA
# -------------------------------------------------------------
# WHY: Raw data often needs tidying before analysis.
# SPSS labels get carried over as attributes — we simplify them.
# We also create a binary outcome variable for ROC analysis.

# Remove SPSS label attributes (they cause issues in R)
df <- df %>% zap_labels() %>% zap_label()

# Your SYNTAX_C variable has 3 categories: Low, Intermediate, High
# For ROC analysis we need BINARY (0 or 1)
# We create: 0 = Low severity, 1 = Intermediate or High severity
# WHY BINARY: ROC curves measure how well a marker separates
# two groups. With 3 groups, we collapse to clinically meaningful:
# "mild" vs "significant" CAD

df <- df %>%
  mutate(
    # Binary outcome: Low=0, Intermediate+High=1
    CAD_binary = if_else(SYNTAX_C == 1, 0, 1),
    
    # Clean up gender labels for plots
    Gender_label = if_else(GENDER == 1, "Male", "Female"),
    
    # Syntax category as readable label
    Syntax_group = case_when(
      SYNTAX_C == 1 ~ "Low",
      SYNTAX_C == 2 ~ "Intermediate",
      SYNTAX_C == 3 ~ "High",
      TRUE ~ NA_character_
    ),
    Syntax_group = factor(Syntax_group, levels = c("Low", "Intermediate", "High"))
  )

# Check how many patients in each group
table(df$Syntax_group)
table(df$CAD_binary)


# -------------------------------------------------------------
# STEP 4: DESCRIPTIVE STATISTICS
# -------------------------------------------------------------
# WHY: Before any analysis, we describe our data. This shows
# the mean/median NLR, PLR, NMR in each CAD severity group.
# This is Table 1 in your paper — we recreate it in R.

descriptives <- df %>%
  group_by(Syntax_group) %>%
  summarise(
    n          = n(),
    NLR_mean   = round(mean(NLR, na.rm = TRUE), 2),
    NLR_sd     = round(sd(NLR, na.rm = TRUE), 2),
    PLR_mean   = round(mean(PLR, na.rm = TRUE), 2),
    PLR_sd     = round(sd(PLR, na.rm = TRUE), 2),
    NMR_mean   = round(mean(NMR, na.rm = TRUE), 2),
    NMR_sd     = round(sd(NMR, na.rm = TRUE), 2)
  )

print(descriptives)


# -------------------------------------------------------------
# STEP 5: ROC CURVES AND AUC
# -------------------------------------------------------------
# WHY: ROC (Receiver Operating Characteristic) curves show how
# well a test separates sick from not-sick patients.
# AUC (Area Under Curve) = 0.5 means useless, 1.0 means perfect.
# Your paper found NLR AUC = 0.850 — we should reproduce that.

# Calculate ROC for each marker
roc_NLR <- roc(df$CAD_binary, df$NLR, 
               quiet = TRUE, 
               ci = TRUE)   # ci = confidence interval

roc_PLR <- roc(df$CAD_binary, df$PLR, 
               quiet = TRUE, 
               ci = TRUE)

roc_NMR <- roc(df$CAD_binary, df$NMR, 
               quiet = TRUE, 
               ci = TRUE)

# Print AUC values with 95% confidence intervals
cat("\n=== AUC RESULTS ===\n")
cat("NLR AUC:", round(auc(roc_NLR), 3), 
    "| 95% CI:", round(ci(roc_NLR)[1], 3), "-", round(ci(roc_NLR)[3], 3), "\n")
cat("PLR AUC:", round(auc(roc_PLR), 3), 
    "| 95% CI:", round(ci(roc_PLR)[1], 3), "-", round(ci(roc_PLR)[3], 3), "\n")
cat("NMR AUC:", round(auc(roc_NMR), 3), 
    "| 95% CI:", round(ci(roc_NMR)[1], 3), "-", round(ci(roc_NMR)[3], 3), "\n")

# Statistical test: are the AUC values significantly different?
# WHY: We want to know if NLR is statistically better than PLR/NMR
roc_test_NLR_PLR <- roc.test(roc_NLR, roc_PLR)
roc_test_NLR_NMR <- roc.test(roc_NLR, roc_NMR)

cat("\n=== AUC COMPARISON ===\n")
cat("NLR vs PLR p-value:", round(roc_test_NLR_PLR$p.value, 4), "\n")
cat("NLR vs NMR p-value:", round(roc_test_NLR_NMR$p.value, 4), "\n")

# Find optimal cutoff for NLR (best sensitivity + specificity)
# WHY: This is clinically useful — what NLR value should flag a patient?
nlr_coords <- coords(roc_NLR, "best", 
                     ret = c("threshold", "sensitivity", "specificity"))
cat("\n=== OPTIMAL NLR CUTOFF ===\n")
print(nlr_coords)


# -------------------------------------------------------------
# STEP 6: PLOT 1 — ROC CURVES (all three on one chart)
# -------------------------------------------------------------
# WHY: A visual comparison of all three markers side by side.
# This is the key figure for your GitHub and matches your paper.

# Build data frames from ROC objects for ggplot
roc_df <- bind_rows(
  data.frame(
    FPR = 1 - roc_NLR$specificities,
    TPR = roc_NLR$sensitivities,
    Marker = paste0("NLR (AUC = ", round(auc(roc_NLR), 3), ")")
  ),
  data.frame(
    FPR = 1 - roc_PLR$specificities,
    TPR = roc_PLR$sensitivities,
    Marker = paste0("PLR (AUC = ", round(auc(roc_PLR), 3), ")")
  ),
  data.frame(
    FPR = 1 - roc_NMR$specificities,
    TPR = roc_NMR$sensitivities,
    Marker = paste0("NMR (AUC = ", round(auc(roc_NMR), 3), ")")
  )
)

plot_roc <- ggplot(roc_df, aes(x = FPR, y = TPR, colour = Marker)) +
  geom_line(linewidth = 1.2) +
  geom_abline(slope = 1, intercept = 0, 
              linetype = "dashed", colour = "grey50") +
  scale_colour_manual(values = c("#1D6FA5", "#E05A2B", "#2AAF74")) +
  labs(
    title    = "ROC Curves: NLR, PLR and NMR as Predictors of CAD Severity",
    subtitle = "Outcome: Low vs Intermediate/High SYNTAX Score",
    x        = "1 - Specificity (False Positive Rate)",
    y        = "Sensitivity (True Positive Rate)",
    colour   = "Biomarker"
  ) +
  theme_classic(base_size = 13) +
  theme(
    legend.position    = c(0.75, 0.25),
    legend.background  = element_rect(colour = "grey80"),
    plot.title         = element_text(face = "bold", size = 13),
    plot.subtitle      = element_text(colour = "grey40", size = 11)
  )

print(plot_roc)
ggsave("plot1_ROC_curves.png", plot_roc, 
       width = 8, height = 6, dpi = 300)


# -------------------------------------------------------------
# STEP 7: PLOT 2 — BOX PLOTS by CAD Severity Group
# -------------------------------------------------------------
# WHY: Box plots show whether NLR/PLR/NMR actually differ
# between Low, Intermediate and High severity groups.
# This directly visualises what your paper found.

# Reshape data to long format for easy faceting
# WHY long format: ggplot works best when each row = one observation
df_long <- df %>%
  select(Syntax_group, NLR, PLR, NMR) %>%
  pivot_longer(cols = c(NLR, PLR, NMR),
               names_to  = "Marker",
               values_to = "Value") %>%
  filter(!is.na(Syntax_group), !is.na(Value))

plot_box <- ggplot(df_long, 
                   aes(x = Syntax_group, y = Value, fill = Syntax_group)) +
  geom_boxplot(alpha = 0.7, outlier.shape = 21, outlier.size = 2) +
  geom_jitter(width = 0.15, alpha = 0.4, size = 1.5, colour = "grey30") +
  facet_wrap(~Marker, scales = "free_y") +
  scale_fill_manual(values = c("#2AAF74", "#F0A500", "#E05A2B")) +
  labs(
    title    = "Inflammatory Ratios Across CAD Severity Groups",
    subtitle = "Each dot = one patient | Line = median",
    x        = "CAD Severity (SYNTAX Score Category)",
    y        = "Ratio Value",
    fill     = "Severity"
  ) +
  theme_classic(base_size = 12) +
  theme(
    strip.text      = element_text(face = "bold", size = 12),
    plot.title      = element_text(face = "bold"),
    plot.subtitle   = element_text(colour = "grey40"),
    legend.position = "none"
  )

print(plot_box)
ggsave("plot2_boxplots.png", plot_box, 
       width = 10, height = 5, dpi = 300)


# -------------------------------------------------------------
# STEP 8: PLOT 3 — NLR vs SYNTAX SCORE (Scatter)
# -------------------------------------------------------------
# WHY: Your best finding was NLR. This plot shows the relationship
# between raw NLR values and actual SYNTAX scores — goes beyond
# what SPSS would typically show. Adds depth for the GitHub README.

plot_scatter <- ggplot(df %>% filter(!is.na(SYNTAX_S), !is.na(NLR)),
                       aes(x = NLR, y = SYNTAX_S, colour = Syntax_group)) +
  geom_point(alpha = 0.7, size = 2.5) +
  geom_smooth(method = "lm", colour = "grey30", 
              se = TRUE, linetype = "dashed") +
  scale_colour_manual(values = c("#2AAF74", "#F0A500", "#E05A2B")) +
  labs(
    title    = "NLR vs SYNTAX Score",
    subtitle = "Dashed line = linear trend | Shaded area = 95% CI",
    x        = "Neutrophil-to-Lymphocyte Ratio (NLR)",
    y        = "SYNTAX Score",
    colour   = "Severity Group"
  ) +
  theme_classic(base_size = 12) +
  theme(
    plot.title    = element_text(face = "bold"),
    plot.subtitle = element_text(colour = "grey40")
  )

print(plot_scatter)
ggsave("plot3_NLR_scatter.png", plot_scatter, 
       width = 8, height = 6, dpi = 300)


# -------------------------------------------------------------
# STEP 9: SAVE SUMMARY TABLE AS CSV
# -------------------------------------------------------------
# WHY: A clean table of your results can go in the GitHub README
# and shows the work is complete and reproducible.

results_table <- data.frame(
  Marker    = c("NLR", "PLR", "NMR"),
  AUC       = round(c(auc(roc_NLR), auc(roc_PLR), auc(roc_NMR)), 3),
  CI_Lower  = round(c(ci(roc_NLR)[1], ci(roc_PLR)[1], ci(roc_NMR)[1]), 3),
  CI_Upper  = round(c(ci(roc_NLR)[3], ci(roc_PLR)[3], ci(roc_NMR)[3]), 3)
)

write.csv(results_table, "AUC_results.csv", row.names = FALSE)
print(results_table)

cat("\n=== ALL DONE ===\n")
cat("Files saved:\n")
cat("  plot1_ROC_curves.png\n")
cat("  plot2_boxplots.png\n")
cat("  plot3_NLR_scatter.png\n")
cat("  AUC_results.csv\n")
