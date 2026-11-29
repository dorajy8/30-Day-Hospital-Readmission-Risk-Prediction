# ML and DL methods for 30-day readmission prediction from EHR data (incl. MIMIC)

Scope note: about 18 tool calls. PMC pages were blocked by a CAPTCHA, so full text came from Europe PMC XML and arXiv (ar5iv). Items marked **[UNVERIFIED]** come from search snippets or prior knowledge and were not confirmed against the primary text.

## Q1. Systematic reviews and meta-analyses: pooled AUROC by model family, and how often ML beat LR

### Takeaway
On EHR data, 30-day readmission models typically reach a C statistic of about 0.70–0.75. ML averages are about 0.03 higher than regression, but the difference is not statistically significant. Across clinical prediction in general (not readmission specifically), ML's advantage over LR disappears when only low-risk-of-bias comparisons are counted.

### Cited Findings
- **Mahmoudi et al., BMJ 2020;369:m958 (doi:10.1136/bmj.m958).** Systematic review of EMR-based 30-day readmission models.
  - 41 studies: 17 all-patient, 24 specific populations (13 cardiac). 39 of 41 were from the US. Sample sizes ranged from 349 to 1,195,640. Readmission rates were 6–23% (all-patient) and 5.9–54% (specific populations). — [Europe PMC full text](https://www.ebi.ac.uk/europepmc/webservices/rest/PMC7249246/fullTextXML)
  - C statistics ranged from 0.52 to 0.90; 17 of 41 studies reached ≥0.75. Average C was **0.71 (95% CI 0.68–0.73) for regression** and **0.74 (0.71–0.77) for ML**. The difference of 0.03 (−0.0 to 0.07) was not significant. Heterogeneity was too large for a formal meta-analysis. 26 studies used logistic or Cox regression. — [Europe PMC](https://www.ebi.ac.uk/europepmc/webservices/rest/PMC7249246/fullTextXML); [IHPI summary](https://ihpi.umich.edu/news-events/news/bmj-review-evaluates-ehr-based-risk-prediction-modeling-hospital-readmissions)
  - The average C statistic rose from 0.67 in earlier reviews to 0.74 in this one. All-patient models averaged 0.76 and specific-population models 0.72 (not significantly different). — [Europe PMC](https://www.ebi.ac.uk/europepmc/webservices/rest/PMC7249246/fullTextXML)
  - Only 8 studies (20%) reported sensitivity or specificity, 7 (17%) reported PPV or NPV, and 15 (37%) assessed calibration. — same source
- **Artetxe, Beristain & Graña, Comput Methods Programs Biomed 2018;164:49–64 (PMID 30195431).** Systematic review of readmission model methods.
  - LR and survival analysis were the main methods. 10 studies (13%) used survival analysis and 14 (18%) used ML classifiers, mostly decision trees and SVM.
  - The authors say recent comparative studies suggest ML can improve prediction ability. They also note that comparisons across studies are hard because no benchmark dataset exists. — [PubMed](https://pubmed.ncbi.nlm.nih.gov/30195431/)
- **Huang et al., BMC Med Res Methodol 2021;21:96 (doi:10.1186/s12874-021-01284-z).** Scoping review of US ML readmission studies published 2015–2019.
  - Model families used: tree-based methods in 53% of studies, neural networks in 33%, regularized LR in 28%, SVM in 23%. 37 studies (85%) were rated high quality.
  - The authors concluded that more head-to-head comparison is needed. — [PMC8101040](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC8101040/); [Springer](https://link.springer.com/article/10.1186/s12874-021-01284-z)
  - A later scoping review, cited secondhand by a 2025 MDPI paper, reported that ML readmission models average an AUROC of about 0.67 **[UNVERIFIED primary]**. — [MDPI Electronics 2025](https://www.mdpi.com/2079-9292/14/20/4033)
- **Christodoulou et al., J Clin Epidemiol 2019;110:12–22.** "No performance benefit of ML over LR." **Scope: all clinical prediction models with binary outcomes, not readmission specifically.** Medline was searched 1/2016–8/2017.
  - 71 of 927 studies were included, giving 282 LR vs ML comparisons.
  - Low risk of bias (145 comparisons): logit(AUC) difference **0.00 (95% CI −0.18 to 0.18)**.
  - High risk of bias (137 comparisons): logit(AUC) **0.34 higher for ML (0.20 to 0.47)**.
  - Median n was 1,250, median number of predictors was 19, and **median events per predictor was 8**. 79% of studies did not address calibration, and 68% showed potential bias in validation. — [ORA Oxford](https://ora.ox.ac.uk/objects/uuid:4167c905-5171-4fc7-b157-ff36d56a73db); validation-bias figure from [search snippet of the same abstract](https://www.ndorms.ox.ac.uk/publications/973554/modal)
- **Futoma, Morris & Lucas, J Biomed Inform 2015;56:229–238.** Random forests and deep neural networks gave the best AUC. Models fit to homogeneous subgroups beat global models. The authors judged existing published models not yet good enough for practical use. Exact AUCs were not retrieved **[UNVERIFIED numbers]**. — [AMiner record](https://aminer.org/pub/5736955a6e3b12023e482e7c/a-comparison-of-models-for-predicting-early-hospital-readmissions)
- **Min, Yu & Wang, Sci Rep 2019 (doi:10.1038/s41598-019-39071-y).** Geisinger claims data, COPD, 111,992 patients.
  - Compared LR variants, RF, SVM, GBDT, MLP, CNN, and RNN.
  - The complex deep learning models could not really improve performance; the best AUC was about 0.65. — [PMC6382784](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC6382784/)
- **Allam et al., Sci Rep 2019, "Neural networks versus logistic regression for 30 days all-cause readmission prediction."** This is a relevant head-to-head study, but its numbers were not retrieved **[UNVERIFIED]**. — [PMC6595068](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC6595068/)

### Inferences
- A realistic ceiling for 30-day hospital readmission from structured EHR data is AUROC 0.70–0.77. ML gains over well-specified LR are typically 0.00–0.03 when validation is rigorous.
- Christodoulou's "no benefit" result is a cross-domain finding. It applies to readmission by analogy, and is consistent with Mahmoudi's non-significant 0.03 difference.

### Gaps
- None of the readmission reviews gave a pooled AUROC by specific family (RF vs GBM vs NN).
- No count was found of "how often ML beat LR" within readmission-only head-to-head studies.

## Q2. Representative individual studies (MIMIC and large EHR cohorts)

### Takeaway
On large cohorts, deep sequence and text models reach an AUROC of about 0.71–0.79. Their gains over strong baselines are about 0.02–0.08, and over penalized LR on the same features they are often under 0.02. **MIMIC ICU-readmission studies are a different task from hospital 30-day readmission and should not be compared with it.**

### Cited Findings
- **Rajkomar et al., npj Digit Med 2018;1:18 ("Scalable and accurate deep learning with electronic health records").** Hospital task.
  - Cohort: UCSF (2012–2016) and UChicago (2009–2016); 216,221 hospitalizations from 114,003 patients.
  - Outcome: **unplanned 30-day readmission to the same institution** (modified CMS definition). Rate 12.9%; test sets 10.5% (A) and 15.1% (B).
  - Inputs: the full raw FHIR token sequence, with no hand-harmonization. Models were an ensemble of LSTM, time-aware attention, and boosted time-bucketed stumps.
  - AUROC at discharge: **0.77 (0.75–0.78) at A and 0.76 (0.75–0.77) at B**, versus a modified HOSPITAL score of **0.70 (0.68–0.72) and 0.68 (0.67–0.69)**. The abstract says 0.75–0.76, which conflicts with the Results section.
  - Split: **patient-level** random 80/10/10, not temporal, with 1000× bootstrap CIs.
  - Calibration: curves only, in the supplement. Hosmer-Lemeshow was deliberately avoided.
  - Limitations: all authors were from Google, code is not shareable, and cross-site transfer was not tested. — [Europe PMC full text PMC6550175](https://www.ebi.ac.uk/europepmc/webservices/rest/PMC6550175/fullTextXML); [arXiv 1801.07860](https://arxiv.org/abs/1801.07860v3)
  - Caveat: the baseline is a clinical score, not a refit LR on the same rich features, so the 0.07–0.08 gain overstates the DL-vs-ML advantage.
- **Huang, Altosaar & Ranganath, ClinicalBERT (arXiv:1904.05342, 2019/2020).** MIMIC-III, **hospital 30-day readmission** from notes.
  - Labels: 2,963 positive and 42,358 negative admissions. In-hospital deaths and newborns were excluded. Scheduled appointments were not counted as positive.
  - Discharge summaries (5-fold CV):

    | Model | AUROC | AUPRC | RP80 |
    |---|---|---|---|
    | ClinicalBERT | 0.714±0.018 | 0.701±0.021 | 0.242±0.111 |
    | BERT | 0.692 | 0.678 | 0.172 |
    | Bag-of-words | 0.684 | 0.674 | 0.217 |
    | BiLSTM | 0.694 | 0.686 | 0.223 |

  - Early notes (24–48 h): ClinicalBERT AUROC 0.674 vs bag-of-words 0.648.
  - The split is described by admission; patient-level separation is not stated. — [ar5iv 1904.05342](https://ar5iv.arxiv.org/html/1904.05342)
  - **Flag:** AUPRC around 0.70 at a roughly 6.5% positive rate (2,963/45,321) implies that evaluation used a **balanced (downsampled) test set**. That is our inference; the retrieved text did not state it. If true, AUPRC and RP80 are not comparable to natural-prevalence studies. ClinicalBERT's gain over bag-of-words is only about 0.03 AUROC, with SDs of about 0.02.
- **Lin et al., PLOS ONE 2019;14(7):e0218942.** MIMIC-III **ICU readmission**. Outcome is a composite: ICU readmission within 30 days **or death within 30 days** after ICU discharge or transfer.
  - Cohort: 35,334 patients and 48,393 ICU stays; about 11,290 positives (≈23%, our arithmetic).
  - Features: 17 chart-event types over the last 48 h, ICD-9 embeddings, and demographics.
  - Missing data: **LOCF plus binary missingness indicators**. No class-imbalance handling was described; the threshold was 0.5.
  - AUROC (sensitivity): LSTM+CNN **0.791 (0.782–0.800)** (0.742); LSTM 0.787 (0.733); SVM 0.779 (0.703); **LR-L1 0.777** (0.680); LR-L2 0.773; RF 0.712; Naive Bayes 0.706.
  - At specificity ≈0.85, sensitivity was 0.548 for LSTM+CNN vs 0.525 for LR-L1.
  - Precision, F1, and AUPRC were not reported, though a footnote mentions them. — [Europe PMC PMC6613707](https://www.ebi.ac.uk/europepmc/webservices/rest/PMC6613707/fullTextXML)
  - **Key point:** the gain of the deep model over L1-penalized LR is only **+0.014 AUROC**.
- **MIMIC-IV hospital 30-day readmission (recent, mostly not peer-reviewed).**
  - arXiv 2604.22535 (2026): 415,231 admissions, 18% readmitted. XGBoost AUROC 0.696 (0.691–0.701). LightGBM had the best Brier score (0.146). The LACE comparator (0.60–0.68) was cited from the literature, not refit. — [arXiv 2604.22535](https://arxiv.org/html/2604.22535v1)
  - Univ. Akron honors thesis (2026): XGBoost AUROC 0.731 vs a refit LACE at 0.647. Also compared RF, CART, and penalized LR. — [IdeaExchange](https://ideaexchange.uakron.edu/honors_research_projects/2194)
  - MDPI Electronics 2025: ED-based cohort. Classical models on LACE plus triage vitals reached about 0.65–0.67; ClinicalLongformer on discharge notes reached 0.72. — [MDPI](https://www.mdpi.com/2079-9292/14/20/4033)
  - JMIR Med Inform 2025: MIMIC-IV v2.2 heart-failure cohort of 21,031 patients; XGBoost was best. — [JMIR](https://medinform.jmir.org/2025/1/e73020/PDF)
- **BEHRT (Li et al., Sci Rep 2020) and Med-BERT (Rasmy et al., npj Digit Med 2021).** To my knowledge, neither reported a 30-day readmission benchmark. BEHRT did next-visit disease prediction; Med-BERT did heart-failure-in-diabetes and pancreatic-cancer onset. **[UNVERIFIED in this session; not fetched]**

### Inferences
- MIMIC-IV hospital 30-day readmission with structured data appears to top out at about 0.70–0.73 for GBMs. Clinical scores like LACE sit at about 0.60–0.68 on the same data.
- Across studies, the largest jumps over clinical scores come from **more features and data**, not from model class.

### Gaps
- AUPRC, PPV, F1, and Brier are rarely reported in the flagship DL papers.
- Futoma 2015 and Allam 2019 numbers were not retrieved.
- The Rajkomar supplement (calibration curves, missing-data handling) was not read.

## Q3. Handling of missing values and class imbalance, and whether those choices changed results

### Takeaway
Missing-data handling in readmission studies is usually ad hoc and poorly reported. For class imbalance, the best evidence says resampling (SMOTE, over- or undersampling) **does not improve AUROC and badly miscalibrates probabilities**. Shifting the decision threshold gets the same sensitivity–specificity balance without that cost.

### Cited Findings
- Mahmoudi 2020 found four missing-data strategies in use:
  - dropping records with missing values
  - a "missing" category
  - imputation
  - treating missing labs as normal

  No study assessed the missingness mechanism. Only a few models adjusted for class imbalance. — [Europe PMC PMC7249246](https://www.ebi.ac.uk/europepmc/webservices/rest/PMC7249246/fullTextXML)
- Lin 2019 used LOCF imputation plus missingness indicators, and no imbalance correction. — [Europe PMC PMC6613707](https://www.ebi.ac.uk/europepmc/webservices/rest/PMC6613707/fullTextXML)
- Rajkomar 2018 fed raw token sequences, so absent data are simply absent tokens. No imputation is described in the main text. — [Europe PMC PMC6550175](https://www.ebi.ac.uk/europepmc/webservices/rest/PMC6550175/fullTextXML)
- **van den Goorbergh, van Smeden, Timmerman & Van Calster, JAMIA 2022 (doi:10.1093/jamia/ocac093).**
  - Compared random undersampling, oversampling, and SMOTE with standard and ridge LR.
  - Corrections caused strong overestimation of minority-class risk and gave **no AUROC gain**. Threshold shifting achieved the same sensitivity–specificity trade-off.
  - Conclusion: imbalance "is not a problem in itself." — [PMC9382395](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC9382395/); [arXiv 2202.09101](https://arxiv.org/abs/2202.09101)
  - A follow-up extended this to ML models (arXiv 2404.19494): models without correction had equal or better calibration. — [arXiv 2404.19494](https://arxiv.org/html/2404.19494v1)

### Inferences
- For a small LR or GBM project, the defensible choices are:
  - **Imbalance:** no resampling. Use class weights only if needed, report calibration, and choose the threshold from a decision curve or a target sensitivity.
  - **Missing data:** median imputation plus missing indicators, fit inside the cross-validation folds. MICE is optional as a sensitivity analysis.

### Gaps
- No readmission-specific study was found that quantified how much imputation choice (MICE vs median vs native XGBoost handling) changed AUROC.

## Q4. Validation design, leakage, and subgroup or sensitivity analyses

### Takeaway
Most readmission models are only internally validated with random splits. Admission-level splits and post-discharge codes are recognized leakage routes. Rajkomar used patient-level splits and excluded billing codes for this reason.

### Cited Findings
- Mahmoudi 2020: **all validation was internal**. 37 of 41 studies were retrospective. Split-sample validation was used in 24–25 studies and cross-validation in 11; the review's own text is inconsistent on the split count. Only about 5% addressed implementation or clinical utility. — [Europe PMC](https://www.ebi.ac.uk/europepmc/webservices/rest/PMC7249246/fullTextXML)
- Rajkomar 2018: **patient-level** split, and excluded index-stay billing diagnoses because they are generated after discharge (a leakage control). The split was random, not temporal, and each site was evaluated separately. — [Europe PMC](https://www.ebi.ac.uk/europepmc/webservices/rest/PMC6550175/fullTextXML)
- ClinicalBERT describes splitting by admission, and patient-level separation is not stated. MIMIC patients have multiple admissions, so the same patient could appear in both train and test (possible leakage). — [ar5iv](https://ar5iv.arxiv.org/html/1904.05342)
- Futoma 2015: subgroup-specific models beat global models. — [AMiner](https://aminer.org/pub/5736955a6e3b12023e482e7c/a-comparison-of-models-for-predicting-early-hospital-readmissions)
- Christodoulou 2019: 68% of studies had potential validation bias, and that high-bias subset is exactly where ML appeared better. — [ORA](https://ora.ox.ac.uk/objects/uuid:4167c905-5171-4fc7-b157-ff36d56a73db)

### Inferences
- Use a patient-level split (GroupKFold by subject_id) and only pre-discharge features. If years are available, add a temporal holdout. MIMIC year-shifting allows only approximate temporal splits via anchor_year_group (our inference).

### Gaps
- No readmission-specific quantification was found of AUROC inflation from admission-level vs patient-level splits.

## Q5. Reporting quality and risk of bias (TRIPOD, PROBAST)

### Takeaway
Calibration and full classification metrics are chronically under-reported. Risk of bias, mainly from validation flaws, is what drives apparent ML superiority.

### Cited Findings
- Mahmoudi 2020: calibration in 37% of studies; sensitivity or specificity in 20%; PPV or NPV in 17%. The authors recommend reporting C, sensitivity, specificity, PPV, NPV, IDI, and NRI, proper calibration rather than only Hosmer-Lemeshow, imbalance handling, and interpretable ML. — [Europe PMC](https://www.ebi.ac.uk/europepmc/webservices/rest/PMC7249246/fullTextXML)
- Christodoulou 2019: 79% did not address calibration. ML's advantage is confined to high-risk-of-bias comparisons. — [ORA](https://ora.ox.ac.uk/objects/uuid:4167c905-5171-4fc7-b157-ff36d56a73db)
- Huang 2021 rated 85% of US ML readmission studies as high quality, using its own checklist rather than PROBAST. — [PMC8101040](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC8101040/)
- Common pitfalls, per the sources above:
  - SMOTE-induced miscalibration ([van den Goorbergh 2022](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC9382395/))
  - post-discharge codes leaking into features ([Rajkomar 2018](https://www.ebi.ac.uk/europepmc/webservices/rest/PMC6550175/fullTextXML))
  - no external validation ([Mahmoudi 2020](https://www.ebi.ac.uk/europepmc/webservices/rest/PMC7249246/fullTextXML))

### Gaps
- No PROBAST-specific readmission review was retrieved. Formal TRIPOD adherence percentages for readmission ML studies were not found in this session.

## Q6. Implications for a small dataset (~200 index stays, 43 events)

### Takeaway
With 43 events, the evidence strongly favors **penalized LR (ridge or elastic net), or Bayesian LR with weakly informative priors**, over RF, GBM, or NN. Flexible learners need about 10× more events per variable to stabilize, and even on huge cohorts they gain only about 0.00–0.03 AUROC.

### Cited Findings
- **van der Ploeg, Austin & Steyerberg, BMC Med Res Methodol 2014;14:137.** Simulation study.
  - LR's AUC stabilized at about **20–50 events per variable**.
  - **RF, SVM, and NN remained unstable and optimistic even above 200 EPV**, and may need more than 10× the EPV of LR.
  - Recommendation: use these techniques only when very large datasets are available. — [PMC4289553](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC4289553/)
- Lin 2019: L1-penalized LR came within 0.014 AUROC of LSTM+CNN, even with about 48k stays. RF did worse than LR (0.712 vs 0.777). — [Europe PMC](https://www.ebi.ac.uk/europepmc/webservices/rest/PMC6613707/fullTextXML)
- Mahmoudi 2020: ML vs regression differed by 0.03, not significant. — [Europe PMC](https://www.ebi.ac.uk/europepmc/webservices/rest/PMC7249246/fullTextXML)
- van den Goorbergh 2022: ridge LR without resampling is the well-calibrated reference. — [PMC9382395](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC9382395/)

### Inferences
- 5 fixed features with 43 events gives an EPV of about 8.6, which is already below van der Ploeg's 20–50 for stable LR. This argues for **shrinkage** (ridge, elastic net, or Firth/Bayesian LR) as the next step, not more flexible models.
- A next-step ranking for this project:
  1. Ridge or elastic-net LR (or Bayesian LR) with repeated stratified, patient-grouped CV.
  2. Optionally, a heavily regularized GBM (shallow trees with depth 1–2, few rounds, high min_child_weight) purely as a sensitivity comparison.
  3. RF as a secondary comparator.
  - Skip NN, RNN, and transformers: they need far larger data, and the MIMIC/EHR DL gains of 0.01–0.03 do not transfer to n≈200.
- Realistic expectation: the ML-over-LR gain will be between −0.05 and +0.03 AUROC. With 43 events, the AUROC 95% CI half-width will likely be about ±0.08–0.10 (our rough inference, not sourced), so any difference will be statistically indistinguishable. Prioritize:
  - repeated CV or bootstrap optimism correction
  - a calibration slope and intercept and the Brier score
  - AUPRC alongside AUROC (base rate ≈ 21%)
  - DeLong or bootstrap comparison of model AUROCs

### Gaps
- No readmission-specific small-sample (n<500) ML-vs-LR study was retrieved.
- Riley et al. sample-size criteria (pmsampsize) were not fetched in this session; they would make the EPV argument formal.
