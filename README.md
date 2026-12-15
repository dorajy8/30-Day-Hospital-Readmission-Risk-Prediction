# 30-Day-Hospital-Readmission-Risk-Prediction
SQL and Python pipeline for EHR cohort construction, longitudinal feature engineering, and patient-level validation of 30-day readmission risk using MIMIC IV dataset.

> **Status: initial results on the MIMIC-IV demo (100 patients).** The pipeline is built to run unchanged on the full MIMIC-IV; that run comes next. With only 43 readmissions, every number below is a first estimate with wide uncertainty.

## Data

The open [MIMIC-IV Clinical Database Demo v2.2](https://physionet.org/content/mimic-iv-demo/2.2/) from PhysioNet: 100 patients and 275 hospital admissions at one Boston hospital, with per-patient shifted dates. The `hosp` tables used are `patients`, `admissions`, `diagnoses_icd`, `procedures_icd`, `labevents` and their dictionaries. Raw data and databases stay local (`data/`, git-ignored).

## Methodology

### Cohort and outcome

| Step | Admissions left | Patients |
|---|---|---|
| All admissions | 275 | 100 |
| − died in hospital (no readmission possible) | 260 | 95 |
| − discharged to hospice | 255 | 93 |
| − continuation: next stay starts < 1 h later (a transfer, not a readmission) | 252 | 93 |
| − short observation stay (EU / direct / ambulatory observation) | **212 index stays** | **93** |

- **Outcome:** the **first unplanned inpatient readmission within 30 days** of discharge. Elective, same-day surgical and short observation admissions do not count. 43 of 212 stays (20.3%) are positive.
- **Deaths:** stays ending in death are removed. A patient's *earlier* stays are kept, because at those discharges the later death was unknown. Death within 30 days of discharge without readmission (3 stays) is coded **0**, which is the CMS convention. The choice is tested in the sensitivity analyses below.
- **No leakage:** every feature uses only information available at discharge. Nothing from the readmission stay is used.

### Feature engineering

`sql/04_features.sql` builds **62 candidate predictors** per index stay, in six groups:
- **Index stay:** age, sex, insurance, admission type, length of stay, ED arrival, discharge destination.
- **Utilisation history:** prior admissions (all, last 365 days), ED admissions in the last 180 days, previous 30-day returns.
- **Diagnoses:** Charlson comorbidity index (Quan 2005 ICD-9/10 mapping) for the index stay and for all history, plus 17 condition flags.
- **Procedures:** counts during the index stay and in history.
- **Labs:** a 12-test panel (haemoglobin, RDW, sodium, potassium, creatinine, BUN, bicarbonate, glucose, WBC, platelets, albumin, bilirubin). For each test: the last value before discharge and the change during the stay, plus the number of tests still abnormal and the number of panel tests drawn.
- **Published scores**, used as baselines: LACE and HOSPITAL.

### Feature selection: why these five

With 43 events, the usual guide of about 10 events per predictor allows **about 5 predictors**. The selection rule was fixed before any model was fitted:
1. Rank candidates by univariate AUROC, with a patient-level bootstrap CI.
2. Skip any feature with Spearman |ρ| ≥ 0.7 to one already chosen. This removed near-duplicates such as Charlson for the index stay vs for history (ρ 0.88).
3. Stop at 5.

| Feature | What it measures | Univariate AUROC (95% CI) | Why it is plausible |
|---|---|---|---|
| `lab_n_abnormal_last` | Number of panel labs still abnormal at their last measurement | 0.68 (0.59–0.78) | Patient discharged before fully stabilised |
| `lab_rdw_last` | Red cell distribution width, last value | 0.66 (0.57–0.76) | Known marker of chronic illness, inflammation and frailty |
| `lab_hemoglobin_last` | Haemoglobin, last value (lower → more readmission) | 0.34 (0.26–0.45)* | Anaemia; also an item in the HOSPITAL score |
| `lab_n_panel_measured` | How many of the 12 panel labs were drawn at all | 0.63 (0.55–0.70) | Testing intensity: how sick clinicians judged the patient. Partly reflects care practice, not only physiology |
| `cci_history` | Charlson comorbidity index over all admissions so far | 0.63 (0.49–0.73) | Comorbidity burden, a core item of LACE |

\* An AUROC below 0.5 means *lower* values go with readmission (equivalent to 0.66).

### Models

| Model | Description |
|---|---|
| **LACE** (van Walraven 2010) | Points for **L**ength of stay, **A**cuity (emergency admission), **C**harlson comorbidity and **E**D visits in the past 6 months (0–19) |
| **HOSPITAL** (Donzé 2013) | Points for low **H**aemoglobin, **O**ncology discharge, low **S**odium, **P**rocedure during stay, **I**ndex admission urgent, **A**dmissions in past year, **L**ength of stay ≥ 5 days (0–13). The oncology item cannot be derived here, so this is a *partial* score |
| **Logistic regression** | The 5 features, median imputation and standardisation. Ridge (L2) penalty strength tuned by nested patient-grouped CV on log-loss |
| **Naive Bayes** | Gaussian Naive Bayes on the 5 features, with in-fold Platt recalibration of its probabilities |
| **Gradient boosting** | Boosted trees (`HistGradientBoostingClassifier`) on the same 5 features. Depth, number of trees and leaf size tuned by nested patient-grouped CV on log-loss. A side check also fits it on all 62 candidates |

LACE and HOSPITAL are point totals, not probabilities. Each is converted to a risk by a one-variable logistic regression fitted on the training fold only, so all models are compared on the same probability scale.

### Evaluation

- **Repeated patient-grouped cross-validation:** 20 repeats × 5-fold `StratifiedGroupKFold` grouped by patient, so no patient appears in both training and test data. All models are scored on the same splits, and comparisons use paired per-repeat differences.
- **Fitted inside training folds only:** imputation, scaling, penalty tuning, recalibration and score-to-risk mappings.
- **Metrics:**
  - AUROC (ranking)
  - AUPRC (ranking focused on readmissions; no-skill = 0.20)
  - Brier score (probability accuracy; predicting 20% for everyone gives 0.162)
  - calibration intercept and slope
  - readmissions caught when flagging a fixed share of discharges
- **No resampling (SMOTE etc.)**, which distorts calibration. A 20% outcome rate is only moderately imbalanced.

## Initial results

Mean over 20 repeats (2.5th–97.5th percentile across repeats in brackets):

| Model | AUROC | AUPRC | Brier ↓ | Calibration slope (1 = ideal) |
|---|---|---|---|---|
| **Logistic regression (tuned ridge)** | **0.68** (0.65–0.71) | 0.33 | **0.153** | 1.08 |
| **Naive Bayes (recalibrated)** | **0.69** (0.67–0.71) | 0.34 | **0.152** | 1.09 |
| Gradient boosting (5 features) | 0.68 (0.63–0.72) | 0.30 | 0.156 | 0.75 |
| Gradient boosting (all 62 candidates) | 0.63 (0.58–0.67) | 0.27 | 0.159 | 0.68 |
| HOSPITAL (partial, recalibrated) | 0.64 (0.63–0.66) | 0.31 | 0.155 | 0.90 |
| LACE (recalibrated) | 0.59 (0.56–0.60) | 0.24 | 0.161 | 0.63 |
| No-skill (predict 20% for all) | — | 0.20 | 0.162 | — |

### Where the model stands against LACE and HOSPITAL

- **Better ranking than both scores.**
  - Against HOSPITAL: the tuned logistic regression is ahead by **+0.038 AUROC** (+0.001 to +0.062), higher in 95% of repeats.
  - Against LACE: ahead by **+0.095** (+0.057 to +0.122), higher in every repeat.
  - Its probabilities are as well calibrated as HOSPITAL's.
- **Logistic regression and Naive Bayes are statistically tied.** The difference is 0.012 AUROC, with an interval crossing 0. The logistic regression is preferred as the main model: it is simpler, its coefficients are interpretable, and it does not rely on Naive Bayes' independence assumption, which these correlated features violate.
- **Boosted trees add nothing at this sample size.**
  - On the same 5 features, gradient boosting ties the logistic regression in ranking (−0.001 AUROC, −0.055 to +0.049). Its probabilities are too extreme (slope 0.75), and it catches the same number of readmissions or slightly fewer (table below).
  - Given all 62 candidates, it does worse: AUROC 0.63, lower than the logistic regression in every repeat (−0.048). It leans mostly on RDW. With 0.7 events per candidate, the trees fit noise. This supports the 5-feature shortlist.
  - Trees need more events to find interactions and non-linear effects, so they are worth re-testing on the full MIMIC-IV.
- **Two fixes mattered more than the choice of algorithm.**
  - With the default penalty, the logistic regression's predictions were too extreme (slope 0.56, AUROC 0.65). Tuning the penalty fixed both, giving slope 1.08 and AUROC 0.68.
  - Raw Naive Bayes had AUROC 0.70 but probabilities worse than no-skill (Brier 0.196). Recalibration repaired it.
- **The same range as the published literature.**
  - Readmission models typically reach AUROC 0.60–0.72.
  - LACE scored 0.68 and HOSPITAL 0.72 in their own validations, but 0.62–0.68 in independent external validations.
  - Machine-learning models on large EHR data average about 0.74, versus 0.71 for regression.

  Our lower LACE and HOSPITAL values are expected: MIMIC sees only one hospital, so it undercounts the prior-visit items both scores rely on. Details and references are in [`reports/Readmission prediction methods review.md`](reports/Readmission%20prediction%20methods%20review.md).

### Recall for readmissions: how many readmitted patients are caught?

The clinical question is "are we capturing the people we need to capture?" That is **recall (sensitivity) for the readmitted class**: of the 43 patients who *were* readmitted, how many did the model flag? Recall depends on where the cut-off is set, so it is shown at several cut-offs.

A hospital usually has capacity to follow up only some discharges, for example with a call, a pharmacist review or an early clinic visit. The table shows how many of the **43 readmissions** each model catches when the highest-risk stays are flagged (averaged over 20 repeats; recall and PPV in brackets).

| Discharges flagged | Logistic regression | Naive Bayes | Gradient boosting (5 features) | HOSPITAL | LACE | Random flagging |
|---|---|---|---|---|---|---|
| Top 10% (21 stays) | 6 (14%, PPV 29%) | 7 (17%, 34%) | 6 (14%, 29%) | 8 (20%, 40%) | 3 (7%, 14%) | 4 (10%, 20%) |
| Top 20% (42 stays) | 14 (32%, PPV 32%) | 15 (34%, 35%) | 12 (29%, 30%) | 15 (34%, 35%) | 9 (20%, 21%) | 9 (20%, 20%) |
| Top 30% (64 stays) | **22 (51%, PPV 34%)** | 21 (50%, 33%) | 19 (44%, 29%) | 19 (45%, 30%) | 16 (38%, 25%) | 13 (30%, 20%) |
| Top 50% (106 stays) | **32 (75%, PPV 30%)** | 32 (75%, 31%) | 32 (75%, 30%) | 28 (66%, 27%) | 29 (68%, 27%) | 22 (50%, 20%) |
| Predicted risk ≥ 20% | 29 of 43 from 92 flagged (67%, PPV 31%) | 31 from 98 (72%, 32%) | 27 (63%, 30%) | 25 from 88 (58%, 29%) | 27 from 98 (63%, 28%) | — |

How to read it:
- **Recall is capped by how many patients can be flagged.** Flagging anyone at or above the 20% base-rate risk catches about two-thirds of readmissions (67–72% for the logistic regression and Naive Bayes), at the cost of flagging about 45% of discharges.
- **Gradient boosting catches slightly fewer** readmissions than the logistic regression at the top 20% and 30% (12 vs 14, 19 vs 22), and the same number at 10% and 50%.
- At **small capacity (top 10–20%)**, HOSPITAL is as good as or slightly better than our models. Its points for recent admissions and long stays pick out the very highest-risk patients.
- At **larger capacity (top 30–50%)**, the logistic regression catches more: 22 vs 19 readmissions at 30%, and 32 vs 28 at 50%.
- **PPV stays around 30–35%.** About 1 in 3 flagged patients is readmitted, compared with 1 in 5 for random flagging.

## Sensitivity analyses

| Question | What was varied | Result |
|---|---|---|
| Does handling of **missing labs** matter? | Median imputation vs median + missing indicator vs "assume normal" (as HOSPITAL does) vs complete case | No difference: AUROC 0.640 for all four on the 209 complete stays. Only 3 stays lack RDW/haemoglobin, all not readmitted (2 long stays with no panel labs at all, likely a data-capture gap) |
| Does handling of **post-discharge death** matter? | Death coded 0 (primary) vs deaths excluded vs "readmission or death" outcome | No conclusion changes. Logistic regression beats HOSPITAL by +0.035 to +0.038 AUROC in all three, and the coefficients are almost identical. Only 3 deaths (days 27–30) |
| Do we need a **competing-risks** model? | Cumulative incidence of readmission vs death; naive 1 − Kaplan–Meier | Readmission 20.3% by both methods, death without readmission 1.4%. With complete 30-day follow-up, coding death as 0 equals the cumulative incidence. A formal competing-risk model is deferred to the full data |

The composite "readmission or death" outcome raises every model's AUROC by 0.01–0.04, because death is easier to predict. This is one reason LACE's published value, which counts death as an outcome, is not directly comparable with readmission-only models.

## Real-world implications

- **A lab-based model can match a utilisation-based score.** Five values available at discharge (labs plus comorbidity) rank patients at least as well as HOSPITAL here. They don't depend on prior-visit counts, which a single hospital often undercounts when patients use other hospitals. If this holds on the full data, a discharge-time lab model is a practical alternative or complement.
- **The gain is in targeting, not in prediction certainty.** Flagging the top 30% of discharges catches about half the readmissions, with about 1 in 3 flagged patients readmitted, compared with 1 in 5 for random selection. That makes follow-up resources roughly 1.5–1.7 times more efficient. It does not identify readmissions with certainty: about half are still missed.
- **Calibrated probabilities matter for decisions.** A calibrated 30% risk means about 30 of 100 such patients return, which supports threshold-based decisions and capacity planning. Raw Naive Bayes ranked well but gave misleading risks. This is why the project reports calibration and not only AUROC.
- **Prediction is not prevention.** Whether flagged patients actually benefit depends on the intervention. Some readmissions are not preventable, and readmissions to other hospitals are invisible here.

## Limitations

- **Small sample.** 212 stays, 93 patients and 43 events. Differences of a few hundredths in AUROC are within noise, and cross-validation intervals understate the uncertainty for new patients.
- **Single hospital.** Readmissions elsewhere are missed (typically 14–32% of readmissions in published data), so some "not readmitted" labels are wrong.
- **Selection on the same data.** The five features were chosen on the same 212 stays used for evaluation, so results may be optimistic. A temporal or external validation is needed.
- **Partial HOSPITAL score** (no oncology item). `lab_n_panel_measured` partly encodes clinician behaviour and may not transfer between hospitals.

## Next steps

1. Run the full MIMIC-IV with the same pipeline and validation, plus temporal validation by `anchor_year_group`.
2. On the full data:
   - re-check feature selection (consider calcium and missingness indicators)
   - re-run gradient boosting, which has too few events here to beat the logistic regression; report recall for readmissions at the same cut-offs
   - exclude planned readmissions
   - try 7- and 90-day windows
3. Fit competing-risk models (cause-specific or Fine–Gray) where post-discharge death is common: older patients, heart failure.

## Repository

| Path | Contents |
|---|---|
| `scripts/build_features.py` | End-to-end pipeline: loads CSVs into SQLite, runs the SQL, exports the feature table (standard library only) |
| `sql/01`–`04` | Inspection, cohort and 30-day label, reference tables (lab panel, Charlson ICD map), features |
| `notebooks/01`–`02` | EDA: label, subgroups, timestamps and time to return |
| `notebooks/03` | Feature engineering, lab screen, ranking, redundancy, shortlist |
| `notebooks/04` | Baseline models vs LACE/HOSPITAL; missing-data check |
| `notebooks/05` | Tuned ridge, recalibrated Naive Bayes, readmissions caught, decision curve |
| `notebooks/06` | Death-handling sensitivity analyses, cumulative incidence |
| `notebooks/07` | Gradient boosting on the 5 features and on all 62 candidates; readmissions caught; permutation importance |
| `reports/` | Literature review with references |

To reproduce, put the demo CSVs under `data/raw/` and run the commands below. `requirements-lock.txt` pins the exact versions used.
```bash
conda create -n readmission python=3.12 -y && conda activate readmission && pip install -r requirements-lock.txt
```
```bash
python3 scripts/build_features.py --data-dir data/raw --db data/mimic_demo.db --out data/processed/features_demo.csv --all-labs
```
For the full MIMIC-IV, point `--data-dir` at it and drop `--all-labs`. The pipeline then loads only the 12-lab panel.
