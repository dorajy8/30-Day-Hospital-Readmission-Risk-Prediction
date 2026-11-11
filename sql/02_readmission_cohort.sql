-- 02_readmission_cohort.sql
-- Builds table `readmission_cohort`: one row per admission, with the 30-day
-- readmission label and every exclusion kept as a 0/1 flag (not silently dropped),
-- so the EDA notebook can show how each rule changes the cohort.
--
-- Run with:
--   sqlite3 data/mimic_demo.db < sql/02_readmission_cohort.sql
--
-- Label definition (v1):
--   Index stay   = an admission whose patient leaves the hospital alive
--                  (not died in hospital, not discharged to hospice, not a
--                  "continuation" where the next admission starts < 1 hour later,
--                  and not a short observation stay: EU / DIRECT / AMBULATORY
--                  OBSERVATION. Those are ~1-day holds with no discharge_location
--                  and almost no readmissions; OBSERVATION ADMIT is kept because
--                  it looks like a regular inpatient stay).
--   readmit_30d  = 1 if ANY later admission starting within 30 days of discharge
--                  is an unplanned INPATIENT stay, i.e. its type is neither
--                  planned (ELECTIVE / SURGICAL SAME DAY ADMISSION) nor a short
--                  observation stay (EU / DIRECT / AMBULATORY OBSERVATION).
--                  Every admission in the window is checked, not only the next
--                  one, so a planned or observation return followed by an
--                  unplanned inpatient stay inside 30 days still counts.
--   readmit_30d_any = 1 if the next admission of any type starts within 30 days
--                  (kept for comparison only).
--
-- Known v1 simplifications (revisit later):
--   * Readmissions to other hospitals are invisible (MIMIC = one hospital).
--   * Deaths after discharge without readmission stay in the cohort with label 0
--     (flagged as died_30d_no_readmit = competing risk).

DROP TABLE IF EXISTS readmission_cohort;

CREATE TABLE readmission_cohort AS
WITH ordered AS (
    SELECT
        a.*,
        ROW_NUMBER() OVER w - 1           AS n_prior_admissions,
        LEAD(a.hadm_id)        OVER w     AS next_hadm_id,
        LEAD(a.admittime)      OVER w     AS next_admittime,
        LEAD(a.admission_type) OVER w     AS next_admission_type
    FROM admissions a
    WINDOW w AS (PARTITION BY a.subject_id ORDER BY a.admittime, a.hadm_id)
),
enriched AS (
    SELECT
        o.subject_id,
        o.hadm_id,
        o.admittime,
        o.dischtime,
        o.admission_type,
        o.admission_location,
        o.discharge_location,
        o.insurance,
        o.race,
        o.edregtime IS NOT NULL                                   AS came_via_ed,
        p.gender,
        -- anchor_age is the age in anchor_year; shift it to the admission year
        p.anchor_age + (CAST(strftime('%Y', o.admittime) AS INTEGER) - p.anchor_year)
                                                                  AS age_at_admission,
        p.dod,
        ROUND(julianday(o.dischtime) - julianday(o.admittime), 3) AS los_days,
        o.n_prior_admissions,
        o.next_hadm_id,
        o.next_admittime,
        o.next_admission_type,
        ROUND(julianday(o.next_admittime) - julianday(o.dischtime), 3) AS days_to_next,
        -- flags
        (o.hospital_expire_flag = 1 OR o.deathtime IS NOT NULL)   AS died_in_hospital,
        -- discharge_location is NULL for many short/observation stays; NULL != hospice
        COALESCE(o.discharge_location = 'HOSPICE', 0)             AS discharged_to_hospice,
        COALESCE((julianday(o.next_admittime) - julianday(o.dischtime)) * 24 < 1, 0)
                                                                  AS next_is_continuation,
        COALESCE(o.next_admission_type IN ('ELECTIVE', 'SURGICAL SAME DAY ADMISSION'), 0)
                                                                  AS next_is_planned,
        COALESCE(o.next_admission_type IN ('EU OBSERVATION', 'DIRECT OBSERVATION', 'AMBULATORY OBSERVATION'), 0)
                                                                  AS next_is_short_observation,
        (o.admission_type IN ('EU OBSERVATION', 'DIRECT OBSERVATION', 'AMBULATORY OBSERVATION'))
                                                                  AS short_observation_stay
    FROM ordered o
    JOIN patients p USING (subject_id)
),
labelled AS (
    SELECT
        e.*,
        -- days to the first unplanned inpatient admission after this discharge
        (SELECT ROUND(MIN(julianday(r.admittime)) - julianday(e.dischtime), 3)
           FROM admissions r
          WHERE r.subject_id = e.subject_id
            AND r.hadm_id   <> e.hadm_id
            AND r.admittime >= e.dischtime
            AND r.admission_type NOT IN ('ELECTIVE', 'SURGICAL SAME DAY ADMISSION',
                                         'EU OBSERVATION', 'DIRECT OBSERVATION',
                                         'AMBULATORY OBSERVATION'))  AS days_to_inpatient_readmit
    FROM enriched e
)
SELECT
    e.*,
    COALESCE(e.days_to_next <= 30, 0)                             AS readmit_30d_any,
    COALESCE(e.days_to_inpatient_readmit <= 30, 0)                AS readmit_30d,
    (e.dod IS NOT NULL
        AND date(e.dod) <= date(e.dischtime, '+30 days')
        AND NOT e.died_in_hospital
        AND COALESCE(e.days_to_next > 30, 1))                     AS died_30d_no_readmit,
    (NOT e.died_in_hospital
        AND NOT e.discharged_to_hospice
        AND NOT e.next_is_continuation
        AND NOT e.short_observation_stay)                         AS in_cohort
FROM labelled e;

CREATE INDEX idx_cohort_subject ON readmission_cohort(subject_id);
