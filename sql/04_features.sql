-- 04_features.sql
-- Builds table `features`: one row per INDEX stay (readmission_cohort.in_cohort = 1)
-- with the label `readmit_30d` and candidate predictors.
--
-- Requires: 02_readmission_cohort.sql and 03_reference_tables.sql have been run,
-- and the tables diagnoses_icd, procedures_icd, labevents are loaded.
--
-- Run with:
--   sqlite3 data/mimic_demo.db < sql/04_features.sql
--
-- LEAKAGE RULE: every feature must be known by the time the patient is discharged
-- from the index stay. So:
--   * labs: only results charted between ED arrival (or admission) and discharge;
--   * history: only admissions that STARTED before the index admission;
--   * nothing from the readmission itself, and nothing after discharge (dod etc.).
-- Caveat: ICD diagnosis/procedure codes are assigned for billing around discharge.
-- They are standard in readmission models, but in a live system they may arrive
-- a few days late.
--
-- Feature groups (prefix -> meaning):
--   (none)  index-stay administrative data: age, sex, LOS, admission/discharge info
--   hx_     utilisation history before the index admission
--   dx_     diagnoses of the index stay (counts + Charlson conditions)
--   cci_    Charlson comorbidity index (index stay / all history)
--   px_     procedures (index stay / history)
--   lab_    last value before discharge and change over the stay, per lab
--   score_  published readmission scores computed from the above (LACE, HOSPITAL)
--   audit_  kept for fairness checks only, NOT a model input (race)

DROP TABLE IF EXISTS features;
DROP TABLE IF EXISTS feat_charlson;
DROP TABLE IF EXISTS feat_labs;

-- ---------------------------------------------------------------------------
-- 1. Charlson conditions per index stay: from the index stay itself, and from
--    the index stay plus every earlier admission ("history").
-- ---------------------------------------------------------------------------
CREATE TABLE feat_charlson AS
WITH idx AS (
    SELECT hadm_id, subject_id, admittime FROM readmission_cohort WHERE in_cohort
),
code_condition AS (   -- match each distinct code once (cheap even on the full dataset)
    SELECT DISTINCT c.icd_code, c.icd_version, m.condition
    FROM (SELECT DISTINCT icd_code, icd_version FROM diagnoses_icd) c
    JOIN ref_charlson_icd m
      ON m.icd_version = c.icd_version AND c.icd_code LIKE m.prefix || '%'
),
hits AS (
    SELECT DISTINCT i.hadm_id, (a.hadm_id = i.hadm_id) AS from_index, cc.condition
    FROM idx i
    JOIN admissions a     ON a.subject_id = i.subject_id AND a.admittime <= i.admittime
    JOIN diagnoses_icd d  ON d.hadm_id = a.hadm_id
    JOIN code_condition cc ON cc.icd_code = d.icd_code AND cc.icd_version = d.icd_version
),
flags AS (
    SELECT i.hadm_id, scope.name AS scope,
        COALESCE(MAX(h.condition = 'mi'), 0)           AS mi,
        COALESCE(MAX(h.condition = 'chf'), 0)          AS chf,
        COALESCE(MAX(h.condition = 'pvd'), 0)          AS pvd,
        COALESCE(MAX(h.condition = 'cvd'), 0)          AS cvd,
        COALESCE(MAX(h.condition = 'dementia'), 0)     AS dementia,
        COALESCE(MAX(h.condition = 'copd'), 0)         AS copd,
        COALESCE(MAX(h.condition = 'rheum'), 0)        AS rheum,
        COALESCE(MAX(h.condition = 'pud'), 0)          AS pud,
        COALESCE(MAX(h.condition = 'mild_liver'), 0)   AS mild_liver,
        COALESCE(MAX(h.condition = 'dm_uncomp'), 0)    AS dm_uncomp,
        COALESCE(MAX(h.condition = 'dm_comp'), 0)      AS dm_comp,
        COALESCE(MAX(h.condition = 'hemiplegia'), 0)   AS hemiplegia,
        COALESCE(MAX(h.condition = 'renal'), 0)        AS renal,
        COALESCE(MAX(h.condition = 'malignancy'), 0)   AS malignancy,
        COALESCE(MAX(h.condition = 'severe_liver'), 0) AS severe_liver,
        COALESCE(MAX(h.condition = 'metastatic'), 0)   AS metastatic,
        COALESCE(MAX(h.condition = 'aids'), 0)         AS aids
    FROM idx i
    CROSS JOIN (SELECT 'index' AS name UNION ALL SELECT 'history') scope
    LEFT JOIN hits h
      ON h.hadm_id = i.hadm_id AND (scope.name = 'history' OR h.from_index)
    GROUP BY i.hadm_id, scope.name
)
SELECT f.*,
    -- Charlson weights with the usual hierarchy (severe > mild liver,
    -- complicated > uncomplicated diabetes, metastatic > local malignancy)
    COALESCE(mi, 0) + COALESCE(chf, 0) + COALESCE(pvd, 0) + COALESCE(cvd, 0)
  + COALESCE(dementia, 0) + COALESCE(copd, 0) + COALESCE(rheum, 0) + COALESCE(pud, 0)
  + COALESCE(mild_liver AND NOT COALESCE(severe_liver, 0), 0)
  + COALESCE(dm_uncomp AND NOT COALESCE(dm_comp, 0), 0)
  + 2 * COALESCE(dm_comp, 0) + 2 * COALESCE(hemiplegia, 0) + 2 * COALESCE(renal, 0)
  + 2 * COALESCE(malignancy AND NOT COALESCE(metastatic, 0), 0)
  + 3 * COALESCE(severe_liver, 0) + 6 * COALESCE(metastatic, 0) + 6 * COALESCE(aids, 0)
        AS cci
FROM flags f;

-- ---------------------------------------------------------------------------
-- 2. Labs per index stay: first and last value of each panel lab charted between
--    ED arrival (or admission, if earlier/no ED) and discharge.
--    Matched on subject_id + time, not hadm_id, because ED labs drawn before the
--    admission is created often have no hadm_id.
-- ---------------------------------------------------------------------------
CREATE TABLE feat_labs AS
WITH idx AS (
    SELECT c.hadm_id, c.subject_id, c.dischtime,
           MIN(COALESCE(a.edregtime, a.admittime), a.admittime) AS start_time
    FROM readmission_cohort c JOIN admissions a USING (hadm_id)
    WHERE c.in_cohort
),
stay_labs AS (
    SELECT i.hadm_id, p.lab, l.valuenum, COALESCE(l.flag = 'abnormal', 0) AS abnormal,
           ROW_NUMBER() OVER (PARTITION BY i.hadm_id, p.lab ORDER BY l.charttime DESC, l.labevent_id DESC) AS rn_last,
           ROW_NUMBER() OVER (PARTITION BY i.hadm_id, p.lab ORDER BY l.charttime,      l.labevent_id)      AS rn_first
    FROM idx i
    JOIN labevents l
      ON l.subject_id = i.subject_id
     AND l.charttime >= i.start_time
     AND l.charttime <= i.dischtime
    JOIN ref_lab_panel p ON p.itemid = l.itemid
    WHERE l.valuenum IS NOT NULL
)
SELECT hadm_id, lab,
       MAX(CASE WHEN rn_last  = 1 THEN valuenum END) AS last_value,
       MAX(CASE WHEN rn_first = 1 THEN valuenum END) AS first_value,
       MAX(CASE WHEN rn_last  = 1 THEN abnormal END) AS last_abnormal,
       COUNT(*)                                      AS n_tests
FROM stay_labs
GROUP BY hadm_id, lab;

CREATE INDEX idx_feat_labs ON feat_labs(hadm_id, lab);

-- ---------------------------------------------------------------------------
-- 3. Assemble one row per index stay.
-- ---------------------------------------------------------------------------
CREATE TABLE features AS
WITH idx AS (
    SELECT c.*, a.edregtime, a.edouttime
    FROM readmission_cohort c JOIN admissions a USING (hadm_id)
    WHERE c.in_cohort
),
adm_gaps AS (   -- each admission with the gap from the same patient's previous discharge
    SELECT a.*,
           julianday(a.admittime)
         - julianday(LAG(a.dischtime) OVER (PARTITION BY a.subject_id ORDER BY a.admittime, a.hadm_id))
               AS days_from_prev_discharge
    FROM admissions a
),
hx AS (
    SELECT i.hadm_id,
        COUNT(p.hadm_id)                                                          AS hx_n_admissions,
        COALESCE(SUM(julianday(i.admittime) - julianday(p.dischtime) <= 365), 0)  AS hx_n_admissions_365d,
        COALESCE(SUM(p.edregtime IS NOT NULL
                     AND julianday(i.admittime) - julianday(p.edregtime) <= 182.5), 0)
                                                                                  AS hx_n_ed_admissions_180d,
        COALESCE(SUM(p.days_from_prev_discharge <= 30), 0)                        AS hx_n_30d_returns,
        MIN(julianday(i.admittime) - julianday(p.dischtime))                      AS hx_days_since_last_discharge
    FROM idx i
    LEFT JOIN adm_gaps p
      ON p.subject_id = i.subject_id AND p.admittime < i.admittime AND p.hadm_id <> i.hadm_id
    GROUP BY i.hadm_id
),
dx AS (
    SELECT i.hadm_id, COUNT(DISTINCT d.icd_code) AS dx_n_codes
    FROM idx i LEFT JOIN diagnoses_icd d ON d.hadm_id = i.hadm_id
    GROUP BY i.hadm_id
),
px AS (
    SELECT i.hadm_id,
        COUNT(DISTINCT CASE WHEN pr.hadm_id = i.hadm_id THEN pr.icd_code END)         AS px_n_index,
        COUNT(DISTINCT CASE WHEN pr.hadm_id <> i.hadm_id THEN pr.hadm_id || ':' || pr.icd_code END)
                                                                                     AS px_n_history,
        COUNT(DISTINCT CASE WHEN pr.hadm_id <> i.hadm_id
                             AND julianday(i.admittime) - julianday(pr.chartdate) <= 365
                            THEN pr.hadm_id || ':' || pr.icd_code END)               AS px_n_history_365d
    FROM idx i
    LEFT JOIN admissions a     ON a.subject_id = i.subject_id AND a.admittime <= i.admittime
    LEFT JOIN procedures_icd pr ON pr.hadm_id = a.hadm_id
    GROUP BY i.hadm_id
),
labs AS (
    SELECT hadm_id,
        MAX(CASE WHEN lab = 'hemoglobin'  THEN last_value END) AS lab_hemoglobin_last,
        MAX(CASE WHEN lab = 'sodium'      THEN last_value END) AS lab_sodium_last,
        MAX(CASE WHEN lab = 'potassium'   THEN last_value END) AS lab_potassium_last,
        MAX(CASE WHEN lab = 'creatinine'  THEN last_value END) AS lab_creatinine_last,
        MAX(CASE WHEN lab = 'bun'         THEN last_value END) AS lab_bun_last,
        MAX(CASE WHEN lab = 'bicarbonate' THEN last_value END) AS lab_bicarbonate_last,
        MAX(CASE WHEN lab = 'glucose'     THEN last_value END) AS lab_glucose_last,
        MAX(CASE WHEN lab = 'wbc'         THEN last_value END) AS lab_wbc_last,
        MAX(CASE WHEN lab = 'platelets'   THEN last_value END) AS lab_platelets_last,
        MAX(CASE WHEN lab = 'rdw'         THEN last_value END) AS lab_rdw_last,
        MAX(CASE WHEN lab = 'albumin'     THEN last_value END) AS lab_albumin_last,
        MAX(CASE WHEN lab = 'bilirubin'   THEN last_value END) AS lab_bilirubin_last,
        MAX(CASE WHEN lab = 'hemoglobin'  THEN last_value - first_value END) AS lab_hemoglobin_delta,
        MAX(CASE WHEN lab = 'sodium'      THEN last_value - first_value END) AS lab_sodium_delta,
        MAX(CASE WHEN lab = 'creatinine'  THEN last_value - first_value END) AS lab_creatinine_delta,
        MAX(CASE WHEN lab = 'bun'         THEN last_value - first_value END) AS lab_bun_delta,
        MAX(CASE WHEN lab = 'wbc'         THEN last_value - first_value END) AS lab_wbc_delta,
        MAX(CASE WHEN lab = 'platelets'   THEN last_value - first_value END) AS lab_platelets_delta,
        SUM(last_abnormal)                                     AS lab_n_abnormal_last,
        COUNT(*)                                               AS lab_n_panel_measured,
        SUM(n_tests)                                           AS lab_n_tests
    FROM feat_labs
    GROUP BY hadm_id
),
base AS (
    SELECT
        i.hadm_id,
        i.subject_id,
        i.readmit_30d,
        i.admittime,
        i.dischtime,
        -- index stay: administrative
        i.age_at_admission                                         AS age,
        (i.gender = 'F')                                           AS female,
        i.insurance,
        i.admission_type,
        CASE
            WHEN i.discharge_location = 'HOME'             THEN 'home'
            WHEN i.discharge_location = 'HOME HEALTH CARE' THEN 'home_health'
            WHEN i.discharge_location = 'AGAINST ADVICE'   THEN 'against_advice'
            WHEN i.discharge_location IN ('SKILLED NURSING FACILITY', 'REHAB',
                 'CHRONIC/LONG TERM ACUTE CARE', 'ACUTE HOSPITAL', 'PSYCH FACILITY',
                 'ASSISTED LIVING', 'HEALTHCARE FACILITY', 'OTHER FACILITY')
                                                           THEN 'facility'
            ELSE 'other'
        END                                                        AS discharge_group,
        i.los_days,
        i.came_via_ed                                              AS via_ed,
        (i.admission_type IN ('EW EMER.', 'DIRECT EMER.', 'URGENT')) AS emergent_admission,
        ROUND((julianday(i.edouttime) - julianday(i.edregtime)) * 24, 2) AS ed_hours,
        (strftime('%w', i.dischtime) IN ('0', '6'))                AS weekend_discharge,
        hx.hx_n_admissions,
        hx.hx_n_admissions_365d,
        hx.hx_n_ed_admissions_180d,
        hx.hx_n_30d_returns,
        ROUND(hx.hx_days_since_last_discharge, 2)                  AS hx_days_since_last_discharge,
        dx.dx_n_codes,
        ci.mi AS dx_mi, ci.chf AS dx_chf, ci.pvd AS dx_pvd, ci.cvd AS dx_cvd,
        ci.dementia AS dx_dementia, ci.copd AS dx_copd, ci.rheum AS dx_rheum, ci.pud AS dx_pud,
        ci.mild_liver AS dx_mild_liver, ci.dm_uncomp AS dx_dm_uncomp, ci.dm_comp AS dx_dm_comp,
        ci.hemiplegia AS dx_hemiplegia, ci.renal AS dx_renal, ci.malignancy AS dx_malignancy,
        ci.severe_liver AS dx_severe_liver, ci.metastatic AS dx_metastatic, ci.aids AS dx_aids,
        ci.cci                                                     AS cci_index,
        ch.cci                                                     AS cci_history,
        px.px_n_index,
        (px.px_n_index > 0)                                        AS px_any_index,
        px.px_n_history,
        px.px_n_history_365d,
        labs.lab_hemoglobin_last, labs.lab_sodium_last, labs.lab_potassium_last,
        labs.lab_creatinine_last, labs.lab_bun_last, labs.lab_bicarbonate_last,
        labs.lab_glucose_last, labs.lab_wbc_last, labs.lab_platelets_last,
        labs.lab_rdw_last, labs.lab_albumin_last, labs.lab_bilirubin_last,
        labs.lab_hemoglobin_delta, labs.lab_sodium_delta, labs.lab_creatinine_delta,
        labs.lab_bun_delta, labs.lab_wbc_delta, labs.lab_platelets_delta,
        COALESCE(labs.lab_n_abnormal_last, 0)                      AS lab_n_abnormal_last,
        COALESCE(labs.lab_n_panel_measured, 0)                     AS lab_n_panel_measured,
        ROUND(COALESCE(labs.lab_n_tests, 0) / MAX(i.los_days, 1), 2) AS lab_tests_per_day,
        i.race                                                     AS audit_race
    FROM idx i
    JOIN hx  USING (hadm_id)
    JOIN dx  USING (hadm_id)
    JOIN px  USING (hadm_id)
    JOIN feat_charlson ci ON ci.hadm_id = i.hadm_id AND ci.scope = 'index'
    JOIN feat_charlson ch ON ch.hadm_id = i.hadm_id AND ch.scope = 'history'
    LEFT JOIN labs USING (hadm_id)
)
SELECT
    b.*,
    -- LACE index (van Walraven 2010): Length of stay, Acuity, Comorbidity, ED visits.
    -- E uses prior ED-arrival admissions (ED-only visits are not in the hosp module).
    CASE WHEN b.los_days < 1 THEN 0 WHEN b.los_days < 2 THEN 1 WHEN b.los_days < 3 THEN 2
         WHEN b.los_days < 4 THEN 3 WHEN b.los_days < 7 THEN 4 WHEN b.los_days < 14 THEN 5 ELSE 7 END
  + 3 * b.via_ed
  + CASE WHEN b.cci_history >= 4 THEN 5 ELSE b.cci_history END
  + MIN(b.hx_n_ed_admissions_180d, 4)                              AS score_lace,
    -- HOSPITAL score (Donze 2013) without the "discharged from oncology" item,
    -- which MIMIC does not record directly.
    COALESCE(b.lab_hemoglobin_last < 12, 0)
  + COALESCE(b.lab_sodium_last < 135, 0)
  + b.px_any_index
  + b.emergent_admission
  + CASE WHEN b.hx_n_admissions_365d > 5 THEN 5 WHEN b.hx_n_admissions_365d >= 2 THEN 2 ELSE 0 END
  + 2 * (b.los_days >= 5)                                          AS score_hospital_partial
FROM base b;

CREATE UNIQUE INDEX idx_features_hadm ON features(hadm_id);
