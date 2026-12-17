# Factors Affecting Gaming Performance — Multiple Linear Regression Analysis in R

This repository contains a comprehensive multiple linear regression study conducted in **R**, analyzing how playtime, equipment quality, level difficulty, and game genre influence player scores. The workflow covers exploratory data analysis, transformations, outlier/influence diagnostics, assumption testing, variable selection, and Ridge regression.

Prepared for **IST366 – Regression Analysis** at **Hacettepe University, Department of Statistics**.

---

## Dataset & Variables

- **Dependent Variable (`y`):** Player Score (continuous)
- **Independent Variables:**
  - `x1`: Playtime (hours)
  - `x2`: Equipment Quality Score (scale from -5 to +5)
  - `x3`: Map / Level Difficulty
  - `x4`: Game Genre (categorical — `1`: FPS [Reference], `2`: RPG, `3`: Strategy)
- **Sample Size:** The raw dataset contained $N = 190$ observations. After removing 11 boxplot outliers ($N = 179$) and filtering influential/outlying observations via residual diagnostics (Standardized Residuals, Studentized Residuals, Cook's Distance, and Leverage), the final analysis was conducted on **$N = 156$** observations (`42` FPS, `61` RPG, `53` Strategy).

---

## Methodology & Key Results

### 1. Normality & Data Cleaning
- Log and Box-Cox transformations were evaluated on the raw data, followed by systematic outlier and influence filtering.
- Normality was satisfied on the final dataset ($N = 156$):
  - **Anderson-Darling Test:** $A = 0.3274$, $p = 0.5161 > 0.05$
  - **Lilliefors (KS) Test:** $D = 0.0512$, $p = 0.4049 > 0.05$

### 2. Final Multiple Linear Regression Model
$$\hat{y} = 2.9367 + 10.8029\,x_1 + 3.4677\,x_2 - 2.7853\,x_3 - 9.9286\,x_{4\_2} - 9.9748\,x_{4\_3}$$

| Predictor | Estimate ($\hat{\beta}$) | Std. Error | $t$-value | $p$-value | 99% Confidence Interval |
| :--- | :---: | :---: | :---: | :---: | :---: |
| **Intercept** | $2.9367$ | $0.2215$ | $13.26$ | $< 2\times 10^{-16}$ | $[2.3588,\; 3.5146]$ |
| **x1 (Playtime)** | $10.8029$ | $0.0415$ | $260.12$ | $< 2\times 10^{-16}$ | $[10.6945,\; 10.9112]$ |
| **x2 (Equipment Quality)** | $3.4677$ | $0.0532$ | $65.24$ | $< 2\times 10^{-16}$ | $[3.3291,\; 3.6064]$ |
| **x3 (Difficulty)** | $-2.7853$ | $0.0383$ | $-72.73$ | $< 2\times 10^{-16}$ | $[-2.8852,\; -2.6854]$ |
| **x4_2 (RPG vs. FPS)** | $-9.9286$ | $0.0326$ | $-304.48$ | $< 2\times 10^{-16}$ | $[-10.0137,\; -9.8436]$ |
| **x4_3 (Strategy vs. FPS)** | $-9.9748$ | $0.0338$ | $-295.33$ | $< 2\times 10^{-16}$ | $[-10.0629,\; -9.8867]$ |

- **Model Fit:** $R^2 = 0.9998$, Adjusted $R^2 = 0.9998$, Residual Standard Error $= 0.1607$ ($df = 150$)
- **Overall Significance:** $F(5, 150) = 1.602 \times 10^5$, $p < 2.2 \times 10^{-16}$

### 3. Diagnostic Checks
- **Heteroscedasticity:** Breusch-Pagan test indicated heteroscedasticity ($BP = 15.147$, $p = 0.0098$), whereas the auxiliary regression of $|\text{residuals}|$ on fitted values was not significant ($p = 0.3112$).
- **Autocorrelation (Durbin-Watson):** $DW = 2.1032$, $p = 0.685 > 0.05$ (no significant first-order autocorrelation).
- **Multicollinearity:** Elevated VIF values for `x2` ($15.12$), `x1` ($8.81$), and `x3` ($7.28$), along with a maximum Condition Index of $63.69$, confirmed multicollinearity among numeric predictors.

### 4. Prediction, Variable Selection & Ridge Regression
- **In-Sample Fit (95% CI — Obs. #5, Actual $y = 70.2620$):** Predicted $= 70.2741$, CI $= [70.2099,\; 70.3383]$
- **Out-of-Sample Prediction (95% PI — New Observation):** Predicted $= 71.4213$, PI $= [71.0982,\; 71.7444]$
- **Variable Selection (Forward, Backward, Stepwise AIC):** All three methods converged on the full model ($y \sim x_1 + x_2 + x_3 + x_4$) with the lowest $AIC = -564.57$.
- **Ridge Regression:** Generalized Cross-Validation (GCV) reached its minimum at $\lambda = 0$ (modified HKB $= 0.00048$, modified L-W $= 0.00058$), indicating OLS performs at least as well as Ridge on this dataset.

---

## Repository Structure
- `regression_analysis.R` — Complete R script covering cleaning, modeling, diagnostics, variable selection, and Ridge regression
- `cleaned_data.txt` — Final cleaned dataset ($N = 156$) after outlier and influence removal
- `report.pdf` — Full 43-page Turkish academic report with all plots and R outputs

> **Note:** The R script documents the full preprocessing pipeline starting from the raw dataset (`veriler.txt`, $N = 190$). The `cleaned_data.txt` file included in this repository corresponds to the cleaned `last_data` stage.

## R Packages Used
`ggplot2`, `nortest`, `MASS`, `GGally`, `lmtest`, `car`, `perturb`, `olsrr`, `stats`

---

## Author
**Muzaffer Kaan Karcı**  
Department of Statistics, Hacettepe University
