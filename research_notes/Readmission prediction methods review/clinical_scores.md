# Established clinical risk scores used as baselines for 30-day readmission prediction

Method note: I took the numbers below from full texts (PMC via NCBI efetch, Europe PMC) or from PubMed abstracts, as marked. The full text of the original LACE paper (CMAJ 2010) and of the original HOSPITAL paper (JAMA Intern Med 2013) was **not** retrievable (closed access), so details for those two come from their abstracts and from how later full-text papers describe them. Those details are flagged.

## Q1. Each score: reference, derivation cohort, outcome definition (including death handling), predictors

### Takeaway
LACE and LACE+ predict a **composite of death OR urgent readmission** (Ontario). HOSPITAL predicts **potentially avoidable** readmission (SQLape algorithm) in medical patients discharged alive (Boston). The CMS/Yale models predict **all-cause (HWR: unplanned) readmission** in Medicare FFS patients aged 65 and over, and count post-discharge death without readmission as a non-event. PARR-30 predicts emergency readmission in English NHS (HES) data. So the published scores do not share one outcome definition, and that has to be matched when benchmarking.

### Cited Findings

**LACE (van Walraven et al., CMAJ 2010;182(6):551–557, doi:10.1503/cmaj.091117, PMC2845681)**
- Prospective cohort: 4,812 medical and surgical patients discharged to the community from 11 Ontario hospitals, with 48 candidate patient- and admission-level variables. Split-sample derivation/validation. External validation used administrative data on a random 1,000,000 Ontarians discharged 2004–2008 — [van Walraven 2010 abstract, PMC2845681](https://pmc.ncbi.nlm.nih.gov/articles/PMC2845681/)
- Outcome: **death or nonelective (unplanned/urgent) readmission within 30 days** of discharge. 385/4,812 (8.0%) had the outcome — [same](https://pmc.ncbi.nlm.nih.gov/articles/PMC2845681/)
- Predictors: Length of stay; Acuity (emergent admission); Comorbidity (Charlson index); ED visits in the 6 months before admission. Score range 0–19, with expected risk from 2.0% (score 0) to 43.7% (score 19) — [same](https://pmc.ncbi.nlm.nih.gov/articles/PMC2845681/)
- The LACE+ paper describes the LACE derivation sample as "approximately 2500" patients (the split-sample derivation half) — [van Walraven 2012 LACE+, PMC3659212](https://pmc.ncbi.nlm.nih.gov/articles/PMC3659212/)

**LACE+ (van Walraven, Wong, Forster. Open Med 2012;6(3):e80–e90, PMC3659212)**
- Ontario Discharge Abstract Database: all adult discharges to the community from medical and surgical services, 1 Apr 2003 – 31 Mar 2009. Excluded: same-day surgery, psychiatric and obstetric admissions, discharges to rehab/LTC, and patients without Ontario coverage during follow-up. Random 250,000 for derivation and 250,000 for validation — [PMC3659212](https://pmc.ncbi.nlm.nih.gov/articles/PMC3659212/)
- Outcome: death or urgent readmission within 30 days. Death was ascertained by linkage to the Registered Persons Database. 6.8% had the outcome, and "only 0.7% of patients died within 30 days without a prior urgent readmission" — [PMC3659212](https://pmc.ncbi.nlm.nih.gov/articles/PMC3659212/)
- Predictors: the 4 LACE items plus age, sex, Case Mix Group (CMG) score (−6 to +7), alternative-level-of-care status, teaching hospital status, and the number of urgent and elective admissions in the prior year. ICU days was tested and dropped — [PMC3659212](https://pmc.ncbi.nlm.nih.gov/articles/PMC3659212/)

**HOSPITAL score (Donzé, Aujesky, Williams, Schnipper. JAMA Intern Med 2013;173(8):632–638, doi:10.1001/jamainternmed.2013.3023, PMID 23529115)**
- Retrospective cohort: all discharges from medical services of an academic medical centre in Boston (Brigham and Women's), 1 Jul 2009 – 30 Jun 2010, n=10,731. Random 2/3 derivation and 1/3 validation — [PubMed 23529115](https://pubmed.ncbi.nlm.nih.gov/23529115/)
- Outcome: **potentially avoidable** 30-day readmission to any of 3 Partners hospitals, identified by the SQLape algorithm. 2,398 (22.3%) of discharges were followed by any readmission, and 879 (8.5%) were potentially avoidable — [PubMed 23529115](https://pubmed.ncbi.nlm.nih.gov/23529115/)
- 7 predictors: Hemoglobin <12 g/dL at discharge (1 pt); discharge from Oncology (2); Sodium <135 at discharge (1); any ICD-coded Procedure (1); Index admission Type urgent/emergent (1); number of Admissions in the prior 12 months (0–1: 0, 2–5: 2, >5: 5); Length of stay ≥5 days (2). Risk groups: 0–4 low, 5–6 intermediate, ≥7 high (about 5%, 10%, 20% risk) — [Donzé 2016, PMC5070968](https://pmc.ncbi.nlm.nih.gov/articles/PMC5070968/); [Robinson 2017 Table 1, PMC5374974](https://pmc.ncbi.nlm.nih.gov/articles/PMC5374974/)

**HOSPITAL international validation (Donzé et al., JAMA Intern Med 2016;176(4):496–502, doi:10.1001/jamainternmed.2015.8462, PMC5070968)**
- ICARE cohort: all adults **discharged alive** from medical departments of 9 hospitals in 4 countries (US, Canada, Israel, Switzerland), calendar year 2011. 121,136 eligible and 117,065 (96.6%) analysed. Excluded: transfers to another acute or psychiatric hospital, and patients who left against medical advice — [PMC5070968](https://pmc.ncbi.nlm.nih.gov/articles/PMC5070968/)
- Outcome: 30-day potentially avoidable readmission (SQLape) **to the index hospital only**. Unit of analysis is the discharge, so a readmission can also be an index stay — [PMC5070968](https://pmc.ncbi.nlm.nih.gov/articles/PMC5070968/)

**CMS/Yale Hospital-Wide Readmission (HWR) (Horwitz LI et al., Ann Intern Med 2014;161(10 Suppl):S66–S75, doi:10.7326/M13-3000, PMC4235629)**
- Medicare FFS claims; 2007–2008 admissions split randomly for development and validation. Also validated on 2009 Medicare and 2006 California all-payer data. Development set: 8,018,949 discharges from 4,821 hospitals (about 93% of Medicare FFS acute admissions of patients 65 and over); mean age 78 — [PMC4235629](https://pmc.ncbi.nlm.nih.gov/articles/PMC4235629/)
- Outcome: **all-cause unplanned readmission to any hospital** within 30 days. Planned readmissions are removed by an algorithm (chemo/radiation, transplant, rehab, delivery, or a typically planned procedure without an acute principal diagnosis). Unplanned rate 15.9%; planned readmissions were 9.2% of all readmissions — [PMC4235629](https://pmc.ncbi.nlm.nih.gov/articles/PMC4235629/)
- Exclusions: no 30-day post-discharge FFS enrolment, not enrolled for the prior 12 months, against medical advice, PPS-exempt cancer hospitals, medical cancer treatment, and others. In-hospital deaths and transfers are excluded (the paper says all comparable measures do this) — [PMC4235629](https://pmc.ncbi.nlm.nih.gov/articles/PMC4235629/)
- Structure: 5 specialty cohorts (medicine, surgery/gynecology, cardiorespiratory, cardiovascular, neurology), each with its own hierarchical logistic model (hospital random intercept). Conditions are grouped with AHRQ CCS. The hospital RSRR is predicted/expected, combined as a volume-weighted log mean — [PMC4235629](https://pmc.ncbi.nlm.nih.gov/articles/PMC4235629/)

**CMS condition-specific models (Yale CORE)**
- AMI: Krumholz HM et al., Circ Cardiovasc Qual Outcomes 2011;4:243–252, doi:10.1161/CIRCOUTCOMES.110.957498, PMC3350811. 2006 Medicare claims; 200,750 index AMI stays at 4,171 hospitals. Excluded: age <65, **in-hospital death (9.2%)**, transfers out (8.4%), same-day discharge. Readmissions with PCI/CABG were treated as planned unless the diagnosis was HF, AMI, unstable angina, arrhythmia or arrest. 31 variables — [PMC3350811](https://pmc.ncbi.nlm.nih.gov/articles/PMC3350811/)
- Heart failure: Keenan PS, …, Krumholz HM. Circ Cardiovasc Qual Outcomes 2008;1(1):29–37, doi:10.1161/CIRCOUTCOMES.108.802686. Hierarchical logistic model on 2004 Medicare claims; 37 variables; unadjusted readmission 23.6%; 4,669 hospitals — [PubMed 20031785](https://pubmed.ncbi.nlm.nih.gov/20031785/)
- Pneumonia: Lindenauer PK et al., J Hosp Med 2011;6(3):142–150, doi:10.1002/jhm.890. 2005–2006 Medicare claims; 226,545 stays at 4,675 hospitals; 30-day readmission 17.4% — [PubMed 21387551](https://pubmed.ncbi.nlm.nih.gov/21387551/)
- In the CMS HF, AMI and pneumonia models, comorbidities were coded with Hierarchical Condition Categories (HCCs) — [Kansagara 2011, PMC3603349](https://pmc.ncbi.nlm.nih.gov/articles/PMC3603349/)

**PARR-30 (Billings J, Blunt I, Steventon A, et al. BMJ Open 2012;2:e001667, doi:10.1136/bmjopen-2012-001667, PMC3425907)**
- Data: English Hospital Episode Statistics, a 10% sample of all NHS admissions from April 2008 to March 2009 (n=576,868 after exclusions). Model: logistic regression. Excluded: births, in-hospital deaths, self-discharges and transfers — [PMC3425907](https://pmc.ncbi.nlm.nih.gov/articles/PMC3425907/)
- Outcome: emergency readmission within 30 days, following NHS 2011–12 operating-framework rules (non-emergency, non-tariff, multiple trauma and under-4s excluded). Cancer-related readmissions were kept — [PMC3425907](https://pmc.ncbi.nlm.nih.gov/articles/PMC3425907/)
- Designed to use "only a few variables" available from hospital systems or at the bedside — [PMC3425907](https://pmc.ncbi.nlm.nih.gov/articles/PMC3425907/)

**Kansagara systematic review (Kansagara D et al., JAMA 2011;306(15):1688–1698, doi:10.1001/jama.2011.1515, PMC3603349)**
- Searched MEDLINE, CINAHL and Cochrane up to Mar 2011 and EMBASE up to Aug 2011. Of 7,843 citations, 30 studies of 26 unique models met criteria. Inclusion required both a derivation and a validation cohort, in medical populations; psychiatric, surgical, paediatric and developing-nation studies were excluded. 23 studies used US data and 14 included only patients aged 65 and over — [PMC3603349](https://pmc.ncbi.nlm.nih.gov/articles/PMC3603349/)
- Most models used comorbidity and prior utilisation. Few used function, illness severity or social determinants. Two of six head-to-head studies found that functional and social variables improved discrimination — [PMC3603349](https://pmc.ncbi.nlm.nih.gov/articles/PMC3603349/)

### Inferences
- LACE/LACE+ "events" include post-discharge deaths, so their C-statistics are not directly comparable with readmission-only models. Death is easier to predict: LACE+ reached C=0.883 for death alone (see Q2).
- HOSPITAL's outcome is a subset (potentially avoidable, about 38% of all readmissions in the 2013 cohort: 879/2,398), and in 2016 it was limited to readmission to the index hospital. A project predicting all-cause readmission should expect lower HOSPITAL performance than 0.72.

### Gaps
- The full predictor list and coefficients of PARR-30 were not extracted (the full text was fetched, but my keyword extraction did not capture the variable table). Check Table 1/2 of PMC3425907 directly.
- The original LACE full text (CMAJ) was not accessible, so the exact split sizes, point table and handling of in-hospital deaths could not be verified from the primary text. By design ("discharged to the community") in-hospital deaths are excluded.

## Q2. Reported performance (C-statistic, sens/spec/PPV, Brier, calibration)

### Takeaway
Across the original papers, C-statistics are 0.60–0.77. The highest values (LACE+ 0.771) come from models whose outcome includes death and that are tested on huge administrative datasets. The CMS models are 0.60–0.63 (HWR cohort models about 0.60–0.68). HOSPITAL is 0.71–0.72. PARR-30 is 0.70. Calibration is usually reported as Hosmer–Lemeshow or Pearson goodness-of-fit, or as observed vs expected by risk group or decile. Calibration slopes, AUPRC and Brier are rarely reported. Brier appears only in HOSPITAL-family papers.

### Cited Findings

**LACE**
- C-statistic **0.684** and Hosmer–Lemeshow 14.1, p=0.59 ("very accurate") — [abstract, PMC2845681](https://pmc.ncbi.nlm.nih.gov/articles/PMC2845681/). I could not verify the 95% CI or which validation set (prospective split vs 1M administrative) gave 0.684 from the full text. The LACE+ paper calls 0.684 the result "from external validation of the LACE index in the original study" — [PMC3659212](https://pmc.ncbi.nlm.nih.gov/articles/PMC3659212/)
- In the LACE+ validation set (250,000 Ontario discharges), LACE scored C=0.738 (95% CI 0.734–0.741) with H-L 13.38, p=0.10 — [PMC3659212](https://pmc.ncbi.nlm.nih.gov/articles/PMC3659212/)

**LACE+**
- C=0.771 (95% CI 0.767–0.775) for death or urgent readmission. H-L 31.93, p<0.0001, which the authors attribute to the huge n; the calibration plot by 10-point strata was "quite good" except the top strata (LACE+ 90–109, about 1.6% of patients). OR per point 1.045 — [PMC3659212](https://pmc.ncbi.nlm.nih.gov/articles/PMC3659212/)
- Component outcomes: death alone C=0.883 (0.879–0.888), H-L 114.24; urgent readmission alone C=0.753 (0.749–0.757), H-L 58.93 (both p<0.0001) — [PMC3659212](https://pmc.ncbi.nlm.nih.gov/articles/PMC3659212/)
- Compared with LACE: IDI and category-free NRI were both significantly >0 (exact values not extracted) — [PMC3659212](https://pmc.ncbi.nlm.nih.gov/articles/PMC3659212/)

**HOSPITAL (2013 derivation/internal validation)**
- Validation-set C-statistic 0.71 with "good calibration". 26.7% classified high risk, with estimated potentially avoidable readmission risk 18.0% vs observed 18.2% — [PubMed 23529115](https://pubmed.ncbi.nlm.nih.gov/23529115/). I could not verify the 95% CI or the 2013 Brier score from the primary text.

**HOSPITAL (2016 international, n=117,065)**
- C=0.72 (95% CI 0.72–0.72). By country: US 0.72 (0.71–0.72), Canada 0.78 (0.76–0.80), Israel 0.68 (0.67–0.69), Switzerland 0.68 (0.66–0.71) — [PMC5070968](https://pmc.ncbi.nlm.nih.gov/articles/PMC5070968/)
- Brier score 0.08 — [PMC5070968](https://pmc.ncbi.nlm.nih.gov/articles/PMC5070968/)
- Calibration: Pearson goodness-of-fit p=0.89. Estimated risk matched observed in each group: low 5.8%, intermediate 11.9% (observed reported as 12.0% in Results text), high 22.8%. Calibration per point score was excellent except at 0 and ≥11 points. Distribution: 62.4% low, 23.6% intermediate, 14.0% high risk — [PMC5070968](https://pmc.ncbi.nlm.nih.gov/articles/PMC5070968/)
- Logistic model with a hospital fixed effect — [PMC5070968](https://pmc.ncbi.nlm.nih.gov/articles/PMC5070968/)

**CMS condition-specific models**
- HF: C=0.60. Observed readmission ranged from 15% in the lowest to 37% in the highest predicted decile. State-level claims vs medical-record RSRR correlation 0.97 — [PubMed 20031785](https://pubmed.ncbi.nlm.nih.gov/20031785/)
- AMI: AUC 0.63 (null 0.50, age+sex 0.54, all candidate variables 0.63). Observed 8% in the lowest vs 32% in the highest decile. Generalized R² was reported (value not extracted). Overfitting indices (calibration intercept and slope) were computed in validation sets. Subgroup AUCs: men 0.64, women 0.61, white 0.64, non-white 0.63, rural hospitals 0.57, non-rural 0.63, age ≥85 0.56, age <85 0.65. Hospital-level claims vs chart model correlation 0.98 — [PMC3350811](https://pmc.ncbi.nlm.nih.gov/articles/PMC3350811/)
- Pneumonia: administrative model AUC 0.63, medical-record model 0.59. State RSRR correlation 0.96 — [PubMed 21387551](https://pubmed.ncbi.nlm.nih.gov/21387551/)
- Kansagara summarises the three CMS models as c = 0.61 (HF), 0.63 (AMI), 0.63 (pneumonia) — [PMC3603349](https://pmc.ncbi.nlm.nih.gov/articles/PMC3603349/). **Conflict:** the HF primary abstract says 0.60, while Kansagara reports 0.61 (possibly a different validation sample).

**CMS HWR**
- The 2014 paper reports calibration plots of observed vs predicted by decile of predicted probability (development, 2009 Medicare, and 2006 California all-payer data). The models were accurate for average-risk patients but "slightly overestimated readmission risk at the extremes". C-statistics were deferred to the technical report — [PMC4235629](https://pmc.ncbi.nlm.nih.gov/articles/PMC4235629/)
- The **draft** CMS/Yale methodology report (a 7-cohort version, before the final 5-cohort structure) gives C-statistics of medicine 0.640, surgical 0.676, cancer 0.604, cardiovascular 0.654, cardiorespiratory 0.629, psych 0.605, neurology 0.614 — [CMS draft HWR methodology report](https://cms.gov/Medicare/Quality-Initiatives-Patient-Assessment-Instruments/MMS/Downloads/MMSHospital-WideAll-ConditionReadmissionRate.pdf). I did not obtain the C-statistics of the final 5-cohort model.
- Hospital-level reliability: 76% of hospitals' validation rank was within 2 deciles of the development rank; 90% of top/bottom-decile hospitals stayed within 2 deciles — [PMC4235629](https://pmc.ncbi.nlm.nih.gov/articles/PMC4235629/)
- In an independent EHR cohort of 16,937 patients, the CMS-HWR model had c=0.61 (95% CI 0.59–0.62) vs 0.68 for an EHR model (E-Risk) — [BMC Med Inform Decis Mak 2015, Table 4 (search snippet; not fully verified)](https://bmcmedinformdecismak.biomedcentral.com/articles/10.1186/s12911-015-0162-6/tables/4)

**PARR-30**
- AUROC 0.70 (95% CI 0.69–0.70), with CIs by Bayesian bootstrap and optimism estimated by bootstrap ("very small"). At a risk-score threshold of 0.50 (bands 11+): PPV 59.2% (58.0–60.5%), sensitivity 5.4% (5.2–5.6%), specificity 99.5% (99.5–99.5%). At the band-5 cutoff about 30% of readmitted patients are captured, with a readmission rate of 31.8%. Results are given for 20 risk bands with a cost/"business case" analysis — [PMC3425907](https://pmc.ncbi.nlm.nih.gov/articles/PMC3425907/)

**Kansagara review (aggregate)**
- Among 21 studies reporting a c-statistic: range 0.55–0.83, and only 6 were >0.70. Split-sample validations: 0.59–0.75 (n=21). External validations: 0.53–0.83 (n=9) — [PMC3603349](https://pmc.ncbi.nlm.nih.gov/articles/PMC3603349/)
- 14 retrospective administrative-data models: the 9 large US ones had c = 0.55–0.65. Real-time models for early in-stay identification: 0.56–0.72. Models usable at discharge: 0.68–0.83 — [PMC3603349](https://pmc.ncbi.nlm.nih.gov/articles/PMC3603349/)
- Calibration was summarised only as the range of observed readmission rates from the lowest to the highest predicted risk group — [PMC3603349](https://pmc.ncbi.nlm.nih.gov/articles/PMC3603349/)
- The best model (c=0.83) added Medicare Beneficiary Survey functional status to administrative data (0.77 without it), and its outcome was a composite including nursing-home transfer — [PMC3603349](https://pmc.ncbi.nlm.nih.gov/articles/PMC3603349/)

**Head-to-head comparisons and external validations**
- Cooksley et al., QJM 2016;109(4):245–248 (Denmark, 2 hospitals, 19,277 medical patients, 30-day readmission): LACE 0.648 and HOSPITAL 0.661, **both poorly calibrated**. HOSPITAL was significantly better (p<0.001), and discrimination fell with age — [PubMed 26163662](https://pubmed.ncbi.nlm.nih.gov/26163662/)
- Garrison et al., J Eval Clin Pract 2017;23(3):524–529 (Mayo primary-care patients, 26,278 admissions, outcome **death or readmission** in 30 days): LACE 0.680, HOSPITAL 0.675, LACE+ 0.662, Readmission Risk Score 0.666. None were significantly different (bootstrap) — [PubMed 27696638](https://pubmed.ncbi.nlm.nih.gov/27696638/)
- Robinson & Hudali, PeerJ 2017;5:e3137 (single US community teaching hospital, hospitalist service, n=432, 35 readmitted, all-cause): HOSPITAL C=0.75 (0.67–0.83), Brier 0.069, H-L χ²=3.71 p=0.59. LACE C=0.58 (0.48–0.68), Brier 0.082, H-L χ²=4.97 p=0.66 — [PMC5374974](https://pmc.ncbi.nlm.nih.gov/articles/PMC5374974/). **Internal inconsistency:** its discussion cites a HOSPITAL Brier of 0.10 and H-L χ²=1.63 p=0.20, which conflicts with the results section. The small sample gives wide CIs.
- Staples et al., J Eval Clin Pract 2021;27(6):1390–1397 (British Columbia, 368,154 patients, urgent readmission or death within 30 days; 8.7% readmitted, 1.5% died): modified LACE+ (without CMG) had c=0.681 (0.678–0.684), with calibration-in-the-large and calibration slope no different from ideal. Positive LR of the dichotomised high-risk score 1.95 (1.93–1.97). LACE+ and LACE performed similarly — [PubMed 33963605](https://pubmed.ncbi.nlm.nih.gov/33963605/)
- Sharma et al., Aust Health Rev 2024;48(6):656–663 (community-acquired pneumonia, 2 South Australian hospitals, 7,245 discharges, 18.3% readmitted): HOSPITAL 0.62 (0.61–0.64), LACE 0.63 (0.61–0.65), not significantly different. 28.4% of readmissions fell in HOSPITAL >4 and 25.8% in LACE >10 — [PubMed 39218620](https://pubmed.ncbi.nlm.nih.gov/39218620/)
- Donzé 2016 cites a LACE external validation in Singapore with C=0.70 (Tan et al.) — [PMC5070968](https://pmc.ncbi.nlm.nih.gov/articles/PMC5070968/)
- Simplified HOSPITAL (Aubert et al., BMJ Qual Saf 2017;26:799–805; same 9-hospital ICARE cohort): oncology item broadened to cancer diagnosis, procedure item dropped, 2 risk groups; potentially avoidable readmission rate 9.7% — [PubMed 28416652](https://pubmed.ncbi.nlm.nih.gov/28416652/). Its C-statistic was not captured (abstract truncated).

### Inferences
- A realistic all-cause 30-day readmission benchmark for LACE/HOSPITAL on a new (especially US EHR) cohort is about **0.62–0.68**. External head-to-heads cluster there (0.648/0.661 in Denmark, 0.680/0.675 at Mayo, 0.62/0.63 in pneumonia). Original-paper values (0.71–0.77) are optimistic for a different outcome definition or population.
- Calibration frequently fails on transport (Denmark: poor for both scores), so a baseline needs recalibration (intercept, or intercept plus slope) before fair comparison of calibration or Brier.
- PARR-30 shows why threshold metrics should be reported: an AUC of 0.70 gives PPV 59% only by flagging about 1% of patients (sensitivity 5.4%).

### Gaps
- AUPRC is not reported in any of the primary score papers reviewed. Calibration slope is reported only in Staples 2021 (described qualitatively in the abstract) and in the CMS AMI overfitting indices (values not extracted).
- The C-statistics of the final 5-cohort HWR model (2012 technical report) were not obtained.
- The 95% CIs for original LACE and HOSPITAL 2013 could not be verified.

## Q3. Missing-data handling

### Takeaway
Most scores avoid missingness by design (administrative fields that are mandatory). HOSPITAL is the one with lab-based items, and **missing Hb/Na are imputed as normal (0 points)**. No primary paper used multiple imputation.

### Cited Findings
- LACE+: "there were no missing values for any of the potential predictors" because all come from required DAD abstract fields — [PMC3659212](https://pmc.ncbi.nlm.nih.gov/articles/PMC3659212/)
- HOSPITAL 2016: 5.9% of hemoglobin and 3.4% of sodium values were missing, "imputed as normal when missing (i.e. no points attributed)" — [PMC5070968](https://pmc.ncbi.nlm.nih.gov/articles/PMC5070968/)
- Robinson 2017 used the same rule: missing discharge Hb/Na coded as normal — [PMC5374974](https://pmc.ncbi.nlm.nih.gov/articles/PMC5374974/)
- CMS models: claims-based. Patients without 12 months of prior FFS enrolment (needed for risk factors) or 30 days of post-discharge enrolment (needed for the outcome) are **excluded**, so this is complete-case by cohort definition — [PMC4235629](https://pmc.ncbi.nlm.nih.gov/articles/PMC4235629/)

### Inferences
- When replicating HOSPITAL in MIMIC or another EHR, the "missing = normal" rule should be applied to stay faithful to the published score. Multiple imputation would be a sensitivity analysis.

### Gaps
- Missing-data handling in the original LACE prospective study (chart-collected variables) and in PARR-30 was not verified.

## Q4. Sensitivity analyses, external/temporal validation

### Takeaway
Validation was mostly split-sample plus one external or temporal dataset. Reported sensitivity analyses are few: HOSPITAL (exclusion of unavoidable readmissions), LACE+ (removing the CMG item; separate outcome components), CMS AMI (subgroups; claims vs medical-record model), CMS HWR (later year, all-payer data).

### Cited Findings
- HOSPITAL 2016: main analysis grouped unavoidable readmissions with no-readmission. A sensitivity analysis **excluding** unavoidable readmissions gave C=0.73 (0.73–0.74) — [PMC5070968](https://pmc.ncbi.nlm.nih.gov/articles/PMC5070968/)
- LACE+: setting CMG to 0 for all patients only slightly reduced discrimination. Removing CMG hurt death prediction more than readmission prediction. Death and readmission were also analysed separately — [PMC3659212](https://pmc.ncbi.nlm.nih.gov/articles/PMC3659212/)
- CMS AMI: split-sample (2006) plus temporal validation (2005 claims), with recalibration in each set. Medical-record validation against Cooperative Cardiovascular Project charts. Subgroup AUCs by sex, race, rurality and age — [PMC3350811](https://pmc.ncbi.nlm.nih.gov/articles/PMC3350811/)
- CMS HWR: split-sample 2007–08, temporal (2009 Medicare), and all-payer (2006 California) validation. Coefficient stability across datasets — [PMC4235629](https://pmc.ncbi.nlm.nih.gov/articles/PMC4235629/)
- PARR-30: bootstrap optimism correction instead of a holdout; no external validation in the paper — [PMC3425907](https://pmc.ncbi.nlm.nih.gov/articles/PMC3425907/)
- Kansagara: validation type did not change the c-statistic range much (split-sample 0.59–0.75 vs external 0.53–0.83) — [PMC3603349](https://pmc.ncbi.nlm.nih.gov/articles/PMC3603349/)

### Inferences
- A new model's evaluation that includes temporal validation, an "excluding planned readmissions" variant, and a "death-as-competing-event" variant would exceed what most baseline papers did.

### Gaps
- I did not find a published sensitivity analysis varying the time window (e.g., 7/14/90 days) for LACE or HOSPITAL in the primary papers.

## Q5. Treatment of death after discharge (competing risk?)

### Takeaway
**None of the primary scores used a formal competing-risk model** (Fine–Gray or cause-specific). Every one used logistic regression at a fixed 30-day horizon, handling death in one of two ways: LACE/LACE+ **fold death into the outcome** (composite), while CMS models and PARR-30 **count death without readmission as a non-event**. In-hospital deaths are excluded everywhere.

### Cited Findings
- LACE/LACE+: outcome is "death or urgent readmission". Only 0.7% died without prior readmission in LACE+ — [PMC3659212](https://pmc.ncbi.nlm.nih.gov/articles/PMC3659212/)
- CMS AMI: "If a patient died within 30 days postdischarge without a readmission, we coded the outcome as no readmission", explicitly a non-event. 5.2% died without readmission (2006) — [PMC3350811](https://pmc.ncbi.nlm.nih.gov/articles/PMC3350811/)
- CMS HWR: 3.9% of admissions died after discharge without readmission. The authors call competing mortality "always a concern" and minimised it by excluding the conditions with the highest competing mortality, not by modelling it — [PMC4235629](https://pmc.ncbi.nlm.nih.gov/articles/PMC4235629/)
- PARR-30: patients who died after discharge were **retained** in development data "reproducing what would happen if the models were applied in practice" (i.e., non-events) — [PMC3425907](https://pmc.ncbi.nlm.nih.gov/articles/PMC3425907/)
- HOSPITAL 2016: cohort restricted to patients discharged alive. I found no explicit statement on post-discharge deaths (presumably non-events) — [PMC5070968](https://pmc.ncbi.nlm.nih.gov/articles/PMC5070968/)
- Garrison 2017 evaluated all scores against **death or readmission** — [PubMed 27696638](https://pubmed.ncbi.nlm.nih.gov/27696638/)

### Inferences
- When deaths are non-events, high-risk (frail) patients who die are labelled "negative", which can lower apparent discrimination, especially in elderly cohorts. (AMI AUC dropped to 0.56 at age ≥85, though causes are multifactorial.)
- For benchmarking, the death-handling choice must match: comparing a readmission-only model against LACE's published 0.684 (composite) is not like-for-like.

### Gaps
- I did not verify how post-discharge deaths were handled in the original HOSPITAL 2013 paper.

## Q6. MIMIC-based validations and implications for benchmarking

### Takeaway
I found **no peer-reviewed validation of LACE, HOSPITAL or the CMS models on MIMIC**. Only preprints exist. The established literature implies that a typical discrimination for 30-day readmission is about 0.60–0.70, and >0.75 is unusual unless death is part of the outcome or rich functional or social data are used.

### Cited Findings
- A medRxiv preprint (2024) builds an LSTM on MIMIC-III (Medicare-age patients) and includes LACE for comparison. I did not verify its numbers — [medRxiv 10.1101/2024.09.08.24313212](https://medrxiv.org/content/10.1101/2024.09.08.24313212.full.pdf)
- A 2026 Research Square preprint is titled "An Open, Reproducible Implementation of the CMS Hospital-Wide Readmission Measure on MIMIC-IV" (doi:10.21203/rs.3.rs-10319770, v1/v2). I saw only the title via Europe PMC search; content and results are unverified — [Europe PMC search result](https://europepmc.org/search?query=10.21203%2Frs.3.rs-10319770)
- Kansagara's conclusion: "Most current readmission risk prediction models ... perform poorly" (c 0.7–0.8 being "modest"). Social determinants and function were rarely included — [PMC3603349](https://pmc.ncbi.nlm.nih.gov/articles/PMC3603349/)
- Cooksley: heterogeneity of populations and systems "may prohibit the creation of a simple prediction tool" for international use — [PubMed 26163662](https://pubmed.ncbi.nlm.nih.gov/26163662/)
- Garrison: logistic classifiers "yield only moderate performance". Causes are diverse and the 30-day window is arbitrary — [PubMed 27696638](https://pubmed.ncbi.nlm.nih.gov/27696638/)
- Donzé 2016 sets 0.72 in context: CHADS2, CHA2DS2-VASc and HAS-BLED all have C ≤0.68 in external validation — [PMC5070968](https://pmc.ncbi.nlm.nih.gov/articles/PMC5070968/)

### Inferences
- Benchmarking implications for this project:
  1. Re-implement LACE and HOSPITAL on the **same cohort, outcome and death handling** as the new model, rather than quoting published C-statistics. Expect about 0.60–0.68 for all-cause readmission in an ICU/MIMIC-type population.
  2. LACE's "E" (ED visits in the prior 6 months) and HOSPITAL's "admissions in the prior 12 months" depend on look-back data. MIMIC's single-centre capture underestimates prior utilisation, which likely deflates both scores. This should be flagged as a limitation.
  3. Report the AUROC difference with a CI (DeLong or bootstrap), plus calibration after recalibration, Brier, AUPRC, and threshold metrics (sensitivity, PPV at a fixed flagged fraction, as PARR-30 does). The primary score papers mostly lack these, so they cannot be quoted as published comparators.
  4. A gain of a few hundredths of AUROC is typical of the literature (e.g., LACE+ vs LACE +0.033 in the same Ontario data), so gains should be interpreted alongside calibration and net benefit.
- Discrimination ceilings are likely limited because readmission depends on post-discharge factors (social support, follow-up access, system factors) that are not in in-hospital data. This is consistent with Kansagara's and Cooksley's explanations.

### Gaps
- No verified MIMIC-III/IV validation of any established score. If needed, a targeted search of PhysioNet-derived publications and the two preprints above should be done.
- Several other widely cited tools (e.g., Hasan, Epic Readmission Risk, Amarasingham's HF model beyond Kansagara's summary, Tan's Singapore LACE validation) were not covered in primary-source detail because of tool-call limits.
