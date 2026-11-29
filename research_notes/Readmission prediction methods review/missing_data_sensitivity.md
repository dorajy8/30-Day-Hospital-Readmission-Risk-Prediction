# Missing Data Handling and Sensitivity Analyses in Readmission / Clinical Prediction Studies

Notes compiled 2026-11-27. "UNVERIFIED" marks items taken from search snippets, secondary sources, or background knowledge that I did not confirm against the primary full text.

## 1. Missing-data methods for clinical prediction with EHR data, and their effect on discrimination and calibration

### Takeaway
In EHR prediction, missingness is often informative: whether a lab was ordered can carry more signal than its value. Methods built for causal or descriptive inference (MI that includes the outcome, the MAR assumption) do not carry over directly to prediction. Most importantly, how missing values are handled at development has to match how they will be handled at deployment. Without missingness at deployment, MI with the outcome and deterministic regression imputation (RI) without the outcome perform about the same. With missingness at deployment, omit the outcome from the imputation model. Missing indicators help a little in some scenarios, but can hurt or overfit, especially when missingness depends on the outcome.

### Cited Findings
**Informative missingness (Agniel, Kohane & Weber 2018)**
- Agniel D, Kohane IS, Weber GM. "Biases in electronic health record data due to processes within the healthcare system: retrospective observational study." BMJ 2018;361:k1479. The study covered 669,452 patients at two Boston hospitals over one year (2005–2006) and 272 common lab tests. — [BMJ](https://www.bmj.com/content/361/bmj.k1479.abstract); [PMC5925441](https://pmc.ncbi.nlm.nih.gov/articles/PMC5925441)
- Having a lab test ordered was significantly associated with odds of survival (P<0.001) in 233/272 tests (86%), regardless of the result. — [PMC5925441](https://pmc.ncbi.nlm.nih.gov/articles/PMC5925441)
- Order timing predicted survival more accurately than the result value in 118/174 tests (68%). — [PMC5925441](https://pmc.ncbi.nlm.nih.gov/articles/PMC5925441)
- The authors argue that healthcare-process effects should be modelled as signal, not treated as data-quality noise. — [PMC5925441](https://pmc.ncbi.nlm.nih.gov/articles/PMC5925441)

**Prediction differs from description and causal inference (Sperrin et al. 2020)**
- Citation: Sperrin M, Martin GP, Sisk R, Peek N. "Missing data should be handled differently for prediction than for description or causal explanation." J Clin Epidemiol 2020;125:183–187. doi:10.1016/j.jclinepi.2020.03.028. PMID 32540389. — [Liverpool repository](https://livrepository.liverpool.ac.uk/id/eprint/3149482)
- Later work by the same group summarises the argument: inference-oriented missing-data recommendations "do not necessarily apply" to prediction, and the strategy should depend on whether missingness is allowed at deployment. — [Sisk et al. 2023, PMC10515473](https://pmc.ncbi.nlm.nih.gov/articles/PMC10515473)
- UNVERIFIED (from background knowledge, full text not retrieved): the paper also argues that (i) the outcome cannot be used for imputation at deployment, (ii) missingness that is informative and stable over time can legitimately be used as a predictor, and (iii) MAR is less central than stability of the missingness mechanism between development and deployment.

**Missing indicators (van Smeden, Groenwold & Moons 2020)**
- Citation: van Smeden M, Groenwold RHH, Moons KGM. "A cautionary note on the use of the missing indicator method for handling missing data in prediction research." J Clin Epidemiol 2020;125:188–190 (editorial). Keywords include transportability. — [Utrecht repository](https://researchinformation.umcutrecht.nl/en/publications/a-cautionary-note-on-the-use-of-the-missing-indicator-method-for-/)
- UNVERIFIED (full text not retrieved): the main caution is that missing indicators encode local testing practice. When ordering patterns change across hospitals or over time, the indicator's association with the outcome changes too, which harms transportability and calibration.
- Background: Groenwold et al. 2012 (CMAJ) argue that the study design, not the missingness mechanism, determines whether the missing-indicator method is valid. — [PMC3414599](https://pmc.ncbi.nlm.nih.gov/articles/PMC3414599)

**Imputation and missing indicators, simulation evidence (Sisk et al. 2023)**
- Citation: Sisk R, Sperrin M, Peek N, van Smeden M, Martin GP. "Imputation and missing indicators for handling missing data in the development and deployment of clinical prediction models: a simulation study." Stat Methods Med Res 2023;32(8):1461–1477. doi:10.1177/09622802231165001. — [PMC10515473](https://pmc.ncbi.nlm.nih.gov/articles/PMC10515473)
- Design: logistic model with two covariates (X1 partially missing), outcome prevalence 0.1, MCAR/MAR/MNAR-X/MNAR-Y mechanisms, and 10/25/50/75% missingness. n=10,000 split 50/50, with a subset run at 500–10,000. There were 200 reps per scenario and 864 configurations. MI used mice `norm` with 20 imputations, and RI was deterministic. — [PMC10515473](https://pmc.ncbi.nlm.nih.gov/articles/PMC10515473)
- Without missingness at deployment, MI should include Y and RI should omit Y. With missingness at deployment, omitting Y at development was preferred. Including Y under RI gave over-large coefficients and miscalibration: calibration slope <1, i.e. predictions too extreme. — [PMC10515473](https://pmc.ncbi.nlm.nih.gov/articles/PMC10515473)
- Under the preferred imputation model, MI and RI performed comparably. RI was at least as good as MI when Y was omitted but less stable across scenarios. — [PMC10515473](https://pmc.ncbi.nlm.nih.gov/articles/PMC10515473)
- Missing indicators had generally minimal effect. They gave small gains under MAR, MNAR-X, and MNAR-Y when missingness was allowed at deployment. They were harmful under MNAR-Y when missingness was not allowed at deployment, and they risked overfitting, especially with X1×indicator interactions. — [PMC10515473](https://pmc.ncbi.nlm.nih.gov/articles/PMC10515473)
- Performance estimates were "far less stable" below ~5,000 records, with some overfitting at small n, particularly with missing indicators and their interactions. — [PMC10515473](https://pmc.ncbi.nlm.nih.gov/articles/PMC10515473)
- A MIMIC-III applied example (33,306 patients) gave results consistent with the simulation: RI without Y was preferred for calibration, and RI and MI were practically indistinguishable. — [PMC10515473](https://pmc.ncbi.nlm.nih.gov/articles/PMC10515473)
- Recommendation: validation should mimic the planned deployment strategy. — [PMC10515473](https://pmc.ncbi.nlm.nih.gov/articles/PMC10515473)
- Exact C-statistic, Brier, and slope values appear only in figures and supplements, not in the main text, so none are quoted here. — [PMC10515473](https://pmc.ncbi.nlm.nih.gov/articles/PMC10515473)

**Missing predictors at validation and deployment (Hoogland et al. 2020)**
- Citation: Hoogland J, van Barreveld M, Debray TPA, et al. "Handling missing predictor values when validating and applying a prediction model to new patients." Stat Med 2020;39(25):3591–3607. doi:10.1002/sim.8682. — [PMC7586995](https://pmc.ncbi.nlm.nih.gov/articles/PMC7586995)
- The study compared six real-time methods: 2^k pattern submodels, one-step-sweep, marginalisation (with or without the outcome), stacked MI, and fixed chained equations. Independent MICE in the test set was the reference. Mean/zero/conditional-mean imputation was not evaluated because of known problems. — [PMC7586995](https://pmc.ncbi.nlm.nih.gov/articles/PMC7586995)
- Simulation: the complete-data C was ~0.78–0.79. Pattern submodels and fixed chained equations performed best, stacked MI was close behind, and one-step-sweep was clearly worse. — [PMC7586995](https://pmc.ncbi.nlm.nih.gov/articles/PMC7586995)
- In an applied ICD example with 4.6% missingness, C ranged 0.736 (one-step-sweep) to 0.748 (fixed chained equations). Methods that used test-set outcomes were optimistic (0.756–0.764). The authors advise omitting outcome data in the test set. — [PMC7586995](https://pmc.ncbi.nlm.nih.gov/articles/PMC7586995)
- Calibration was not assessed directly; rMSPE followed the same pattern as C. All methods assume MAR. — [PMC7586995](https://pmc.ncbi.nlm.nih.gov/articles/PMC7586995)
- A 2025 follow-up preprint stresses that validation-stage handling should reflect deployment, ideally with imputation models that can be transferred alongside the model. — [arXiv 2504.06799](https://arxiv.org/pdf/2504.06799)

**Reporting standards (TRIPOD+AI)**
- Citation: Collins GS et al. "TRIPOD+AI statement: updated guidance for reporting clinical prediction models that use regression or machine learning methods." BMJ 2024;385:e078378. It replaces TRIPOD 2015. — [Oxford ORA](https://ora.ox.ac.uk/objects/uuid:414e5fb8-5575-4b67-b94d-a0833a7cc58a/files/smp48sf448); [LMU PDF](https://epub.ub.uni-muenchen.de/116670/1/bmj-2023-078378.full.pdf)
- The relevant items are listed below. Item numbers come from checklist reproductions and are UNVERIFIED against the BMJ text. — [BMJ checklist supplement](https://www.bmj.com/content/bmj/suppl/2024/04/18/bmj-2023-078378.DC6/colg078378.wt1.pdf)
  - Item ~11: how missing data were handled, with reasons for omitting data.
  - Item ~13: amount of missing data per predictor and outcome, ideally in a table.
  - Limitations: discuss missing data and its possible bias.
  - Item ~27a: how poor-quality or unavailable inputs should be handled in practice, i.e. at deployment.

### Inferences
- Taken together, Agniel 2018 and Sperrin 2020 suggest that "was the lab ordered" can be a legitimate predictor. van Smeden 2020 warns that it hurts transportability, so it is a site- and time-specific feature that needs re-checking under temporal or external validation.
- For readmission models scored at discharge, missing labs will occur at deployment. Under Sisk 2023 this means omitting the readmission outcome from any imputation model, preferring deterministic RI or fixed chained equations that can be applied to a single new patient, and validating with the same procedure.

### Gaps
- The full texts of Sperrin 2020 and van Smeden 2020 editorials were not retrieved, so their specific arguments are UNVERIFIED.
- No exact numeric calibration effects (slope/intercept) were extractable from Sisk 2023's main text.

## 2. How readmission prediction papers handled missing labs

### Takeaway
Classic readmission scores avoid imputation. HOSPITAL scores missing labs as normal (0 points). LACE uses only administrative data, so missing labs never arise. Large EHR deep-learning models sidestep imputation by modelling only observed events.

### Cited Findings
- HOSPITAL derivation: Donzé J et al., JAMA Intern Med 2013, doi:10.1001/jamainternmed.2013.3023. Seven predictors, 2/3 derivation and 1/3 validation, C=0.71, good calibration. The search did not confirm how the derivation paper handled missing labs. — [BORIS Bern](https://boris.unibe.ch/44357)
- HOSPITAL international validation (Donzé et al., JAMA Intern Med 2016;176(4):496–502): haemoglobin was missing in 5.9% and sodium in 3.4% of patients. "The values were imputed as normal when missing" (0 points). — [PMC5070968](https://pmc.ncbi.nlm.nih.gov/articles/PMC5070968)
  - Overall C=0.72 (95% CI 0.72–0.72); by country, US 0.72, Canada 0.78, Israel 0.68, Switzerland 0.68.
  - Brier 0.08; Pearson GOF P=0.89.
  - Observed rates by risk group: 5.8% (low), 11.9% (intermediate), 22.8% (high).
- HOSPITAL prospective Swiss validation (Aubert et al. 2016): missing values were given 0 points (= normal). Sodium was missing in 2 patients (0.6%) and haemoglobin in 3 (0.9%). — [search snippet; source list, Donzé/Aubert](https://boris.unibe.ch/44357) (UNVERIFIED primary page)
- Rajkomar et al., "Scalable and accurate deep learning with electronic health records," npj Digit Med 2018;1:18: 216,221 hospitalisations at two US academic centres, FHIR-sequence representation of the whole raw EHR. 30-day unplanned readmission AUROC 0.75–0.76. — [PMC6550175](https://pmc.ncbi.nlm.nih.gov/articles/PMC6550175)
  - UNVERIFIED: because it models only observed events, there is no explicit imputation step.
- LACE (van Walraven 2010, CMAJ) uses length of stay, acuity, Charlson comorbidity, and ED visits, so it needs no labs. — UNVERIFIED (background knowledge; not fetched)
- Context: Kansagara et al. systematic review, JAMA 2011;306(15):1688–1698. Models designed for comparison had C 0.55–0.65. Models usable early in admission had C 0.56–0.72, and models usable at discharge 0.68–0.83. — [JAMA reprint PDF](https://mmcri.org/deptPages/core/downloads/jama_101911_1.pdf)

### Inferences
- "Assume normal" is a form of single imputation that implicitly treats untested patients as healthy. That is defensible when clinicians skip a test because they expect a normal result (consistent with Agniel 2018), and it is trivially deployable.

### Gaps
- No systematic review quantifying how readmission ML papers handle missing labs was found.

## 3. Sensitivity analyses commonly reported in readmission prediction

### Takeaway
Common sensitivity analyses:
- planned and avoidable readmission definitions
- deaths after discharge (exclude them, use a composite outcome, or model them as a competing risk)
- window length
- same-hospital vs any-hospital capture
- complete-case vs imputed data
- subgroups
- temporal and external validation with recalibration

Same-hospital data systematically miss about 14–32% of readmissions, depending on population.

### Cited Findings
**Planned and avoidable readmissions**
- In the HOSPITAL 2016 study, excluding unavoidable readmissions (instead of counting them as non-events) left C essentially unchanged at 0.73 (95% CI 0.73–0.74). — [PMC5070968](https://pmc.ncbi.nlm.nih.gov/articles/PMC5070968)
- CMS Planned Readmission Algorithm v2.1 chart validation (Horwitz et al., J Hosp Med 2015): weighted sensitivity 45.1% (50.9% large teaching, 40.2% community), specificity 95.9%, PPV 51.6%. A revised version reached sensitivity 49.8% and specificity 96.5%. — [JHM PDF](https://cdn.mdedge.com/files/s3fs-public/pdfs/journals/jhm2416.pdf)
- v4.0 removed some high-frequency procedures, such as cardiac devices and diagnostic catheterisation. No v4.0 chart validation figures were found. — [PMC5459369](https://pmc.ncbi.nlm.nih.gov/articles/PMC5459369)

**Death after discharge**
- Logistic 30-day readmission outcomes are "strongly affected by competing risks (e.g., death)". Proposed alternatives are cause-specific or discrete-time competing-risk models. — [BL record of 2022 paper](https://eld.bl.uk/catalog/100167970060_0x000001) (UNVERIFIED detail)
- Fine–Gray models, with death as the competing event, and composite "readmission or death" outcomes are both used in practice. — [PMC4474456](https://pmc.ncbi.nlm.nih.gov/articles/PMC4474456); [PMC4871755](https://pmc.ncbi.nlm.nih.gov/articles/PMC4871755) (UNVERIFIED which paper supports which)
- The TRANSITION trial SAP re-analyses after excluding readmissions up to the day after discharge and uses cumulative incidence with death as a competing risk. — [SAP](https://cdn.clinicaltrials.gov/large-docs/96/NCT03496896/SAP_000.pdf)

**Same-hospital vs any-hospital readmission**
- Medicare HF: 80.9% of readmissions went to the same hospital and 19.1% to a different one. All-hospital vs same-hospital risk-adjusted rates differed by 4.7±1.0 percentage points, and the authors call same-hospital rates "unreliable and biased". — [PMC5336323](https://pmc.ncbi.nlm.nih.gov/articles/PMC5336323) (UNVERIFIED mapping; search snippet)
- Major surgery: all-hospital rate 13.2% vs same-hospital 8.4%. — [same search set](https://normand.scholars.harvard.edu/publications/same-hospital-readmission-rate-good-surrogate-all-hospital-readmission-rate) (UNVERIFIED)
- California: 68% of 30-day all-cause readmissions went to the same hospital. — [Stanford](https://healthpolicy.fsi.stanford.edu/node/27606)
- NY paediatrics (JAMA Pediatr 2015): 13.9% of 31,325 readmissions went to different hospitals, and using same-hospital readmissions alone produced 20 unwarranted penalties. — [AJMC](https://ajmc.com/view/study-highlights-importance-of-different-hospital-readmission-in-measuring-pediatric-care-quality)
- NRD 2018–2019: fragmented (different-hospital) readmissions were 24.0–25.5% of all 30-day readmissions. — [BMC HSR 2024](https://link.springer.com/article/10.1186/s12913-024-11073-1)
- NRD 2014: 22.2% fragmented, with 20% higher odds of in-hospital death. — [AJMC 2021](https://www.ajmc.com/view/association-between-interhospital-care-fragmentation-readmission-diagnosis-and-outcomes)
- Burke et al. 2018 (NRD 2013) studied different-hospital readmission. The exact proportion was not confirmed; a review table lists HR 0.87 (0.86–0.88) with unclear meaning. — [PMC7210367 table](https://pmc.ncbi.nlm.nih.gov/articles/PMC7210367/table/Tab2) (UNVERIFIED)

**Window, subgroup, and temporal/external validation**
- Window: one California study analysed 7-, 15- and 30-day measures and found same-hospital metrics limited at all windows. — [Stanford](https://healthpolicy.fsi.stanford.edu/node/27606)
- Subgroup and external heterogeneity: HOSPITAL C ranged from 0.68 to 0.78 across countries. — [PMC5070968](https://pmc.ncbi.nlm.nih.gov/articles/PMC5070968)
- Recalibration: Van Calster 2019 recommends updating models when calibration fails in new settings (see Section 4). — [PMC6912996](https://pmc.ncbi.nlm.nih.gov/articles/PMC6912996)

### Inferences
- MIMIC-IV comes from a single centre (BIDMC). Readmissions to other hospitals are invisible, so the outcome is under-ascertained by an estimated ~14–32% based on the studies above. A naive outcome definition would label those patients as non-events, biasing toward the null and producing miscalibration (predicted risk too low). This should be stated as a limitation, since no any-hospital sensitivity analysis is possible.
- In MIMIC, deaths after discharge are available (date of death). This allows sensitivity analyses that exclude 30-day post-discharge deaths or use a "readmission or death" composite.

### Gaps
- No systematic review was found quantifying how often readmission prediction papers report each sensitivity analysis.
- No source was found for v4.0 planned-readmission algorithm accuracy.

## 4. Evaluation beyond AUROC

### Takeaway
Discrimination alone is insufficient. Guidance (STRATOS, TRIPOD+AI) calls for calibration (intercept, slope, curve), plus clinical utility via decision curves and net benefit at clinically chosen thresholds. Decision curves are still uncommon in readmission papers.

### Cited Findings
- Van Calster B, McLernon DJ, van Smeden M, Wynants L, Steyerberg EW (STRATOS TG6). "Calibration: the Achilles heel of predictive analytics." BMC Med 2019;17:230. doi:10.1186/s12916-019-1466-7. — [PMC6912996](https://pmc.ncbi.nlm.nih.gov/articles/PMC6912996)
  - Poorly calibrated models can mislead decisions and can be less useful than a better-calibrated competitor with a lower AUC.
  - Calibration is assessed far less often than discrimination.
  - Causes include case-mix differences and overfitting.
  - Tools are calibration-in-the-large, intercept, and slope (target 1), plus flexible calibration curves, which need large samples.
- Vickers AJ, Elkin EB. "Decision curve analysis: a novel method for evaluating prediction models." Med Decis Making 2006;26(6):565–574. — [PMC2577036](https://pmc.ncbi.nlm.nih.gov/articles/PMC2577036)
  - Net benefit = TP/n − FP/n × pt/(1−pt), compared against treat-all and treat-none strategies.
  - Equivalent form: sens×prev − (1−spec)×(1−prev)×pt/(1−pt). — [Diagn Progn Res 2019](https://diagnprognres.biomedcentral.com/track/pdf/10.1186/s41512-019-0064-7)
- Net benefit has rarely been used to compare readmission models. — [PMC5716927](https://pmc.ncbi.nlm.nih.gov/articles/PMC5716927) (UNVERIFIED exact wording)
- Recent readmission papers reporting decision curves:
  - Elderly T2DM with heart failure (Frontiers in Endocrinology 2025, validation n=1,899) reports DCA and clinical impact curves. — [Frontiers](https://frontiersin.org/journals/endocrinology/articles/10.3389/fendo.2025.1534516/pdf)
  - A preprint (AUC 0.644) reports net benefit 0.028 vs treat-all 0.013 at pt=0.10. — [Research Square](https://www.researchsquare.com/article/rs-9607733) (preprint)
- Rajkomar 2018 framed readmission performance largely by AUROC 0.75–0.76. — [PMC6550175](https://pmc.ncbi.nlm.nih.gov/articles/PMC6550175)
- AUPRC under imbalance: Saito & Rehmsmeier, PLOS ONE 2015, argued that precision–recall plots are more informative than ROC for imbalanced data. The AUPRC baseline equals prevalence. — UNVERIFIED (background knowledge; not fetched)

### Inferences
- Readmission prevalence is ~10–20%. Report AUPRC alongside its prevalence baseline, and report sensitivity, specificity, and PPV at thresholds tied to intervention capacity (e.g. top 10–20% risk) or a chosen pt range (~0.1–0.3). Present a decision curve over that range.

### Gaps
- No authoritative consensus on threshold choice for readmission interventions was found.

## 5. Implications for a small MIMIC-IV demo study (212 stays, 3 missing labs) and scaling to full MIMIC-IV

### Takeaway
With 3 missing values in 212 stays (~1.4% of rows if each missing value is in a different stay), the choice of method will barely move performance. The main threats are small-sample instability and overfitting, plus single-centre outcome under-ascertainment. At full-MIMIC scale, missingness becomes larger and informative, and the deployment-consistent principles from Sections 1–4 apply directly.

### Cited Findings
- Sisk 2023 found estimates unstable below ~5,000 records, with overfitting risk from missing indicators and interactions at small n. — [PMC10515473](https://pmc.ncbi.nlm.nih.gov/articles/PMC10515473)
- Precedent for low missingness: HOSPITAL scored 3.4–5.9% missing labs as normal. — [PMC5070968](https://pmc.ncbi.nlm.nih.gov/articles/PMC5070968)
- Sisk 2023 MIMIC-III example: RI without the outcome ≈ MI, and RI without the outcome was preferred for calibration. — [PMC10515473](https://pmc.ncbi.nlm.nih.gov/articles/PMC10515473)
- Calibration curves need large samples. — [PMC6912996](https://pmc.ncbi.nlm.nih.gov/articles/PMC6912996)
- Same-hospital capture misses ~14–32% of readmissions (Section 3 sources).

### Inferences
**For the demo**
- Use a simple, deployable rule: median, normal-value, or RI without the outcome, fitted inside cross-validation folds. Report the number missing per variable (TRIPOD+AI). Show complete-case vs imputed results as a one-line sensitivity check.
- Do not add missing indicators: there are too few missing values, and they add overfitting risk.
- Report bootstrap or CV confidence intervals.
- Expect wide calibration uncertainty. Report the calibration intercept and slope rather than over-interpreting curves.
- Treat the decision curve as illustrative only.

**At full MIMIC-IV**
- Report the missingness rate per lab and by outcome.
- Consider "lab ordered" indicators as features (Agniel), but test them under temporal validation using MIMIC-IV's anchor-year groups (van Smeden transportability concern).
- Use outcome-free imputation fitted on training data only.
- Add sensitivity analyses: exclude planned/elective readmissions (MIMIC admission_type), exclude or composite post-discharge deaths, and use 7- and 90-day windows.
- State the single-centre ascertainment limitation explicitly.

### Gaps
- It was not checked whether the 3 missing values fall in the same stay or variable. That determines the exact row-level missingness.
- The exact MIMIC-IV fields for identifying planned readmissions and their validity were not researched here.
