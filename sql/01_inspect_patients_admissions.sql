-- 01_inspect_patients_admissions.sql
-- First look at MIMIC-IV patients + admissions: IDs, keys, and timestamps.
--
-- Run with:
--   sqlite3 -header -column data/mimic_demo.db < sql/01_inspect_patients_admissions.sql
--
-- Key MIMIC-IV concepts:
--   subject_id  = one patient (PK of patients)
--   hadm_id     = one hospital admission (PK of admissions); a patient can have many
--   admittime / dischtime = start/end of the admission (date-shifted per patient!)
--   anchor_year / anchor_age = the patient's age in a shifted "anchor" year;
--       real calendar time is only known roughly via anchor_year_group.
--   dod = date of death (from hospital + state records, up to 1 yr after last discharge)

.print '=== 1. Table sizes ==='
SELECT 'patients'   AS tbl, COUNT(*) AS n_rows FROM patients
UNION ALL
SELECT 'admissions',        COUNT(*)           FROM admissions;

.print ''
.print '=== 2. Are the IDs really unique keys? (dupes should be 0) ==='
SELECT
    (SELECT COUNT(*) - COUNT(DISTINCT subject_id) FROM patients)   AS dup_subject_in_patients,
    (SELECT COUNT(*) - COUNT(DISTINCT hadm_id)    FROM admissions) AS dup_hadm_in_admissions,
    (SELECT COUNT(DISTINCT subject_id) FROM admissions)            AS patients_with_admission;

.print ''
.print '=== 3. Referential integrity ==='
SELECT
    (SELECT COUNT(*) FROM admissions a
      WHERE NOT EXISTS (SELECT 1 FROM patients p WHERE p.subject_id = a.subject_id)) AS admissions_without_patient,
    (SELECT COUNT(*) FROM patients p
      WHERE NOT EXISTS (SELECT 1 FROM admissions a WHERE a.subject_id = p.subject_id)) AS patients_without_admission;

.print ''
.print '=== 4. Sample rows ==='
SELECT * FROM patients ORDER BY subject_id LIMIT 5;
.print ''
SELECT subject_id, hadm_id, admittime, dischtime, deathtime, admission_type,
       discharge_location, hospital_expire_flag
FROM admissions ORDER BY subject_id, admittime LIMIT 10;

.print ''
.print '=== 5. Admissions per patient (distribution) ==='
SELECT n_admissions, COUNT(*) AS n_patients
FROM (SELECT subject_id, COUNT(*) AS n_admissions FROM admissions GROUP BY subject_id)
GROUP BY n_admissions ORDER BY n_admissions;

.print ''
.print '=== 6. Timestamp coverage & missingness ==='
SELECT
    MIN(admittime) AS first_admit,  MAX(admittime) AS last_admit,
    MIN(dischtime) AS first_disch,  MAX(dischtime) AS last_disch,
    SUM(admittime IS NULL) AS null_admit,
    SUM(dischtime IS NULL) AS null_disch,
    SUM(deathtime IS NOT NULL) AS has_deathtime,
    SUM(edregtime IS NOT NULL) AS came_via_ed
FROM admissions;
.print '(years look like 2110-2200 because MIMIC shifts dates per patient for de-identification)'

.print ''
.print '=== 7. Timestamp sanity checks (all should be 0 or small) ==='
SELECT
    SUM(dischtime < admittime)                         AS disch_before_admit,
    SUM(deathtime IS NOT NULL AND deathtime > dischtime) AS death_after_disch,
    SUM(edregtime IS NOT NULL AND edregtime > admittime) AS ed_reg_after_admit,
    SUM(hospital_expire_flag = 1 AND deathtime IS NULL)  AS expired_no_deathtime
FROM admissions;

.print ''
.print '=== 8. Length of stay (days) ==='
SELECT
    ROUND(MIN(los), 2) AS min_los,
    ROUND(AVG(los), 2) AS mean_los,
    ROUND(MAX(los), 2) AS max_los,
    SUM(los < 1)       AS stays_under_1_day
FROM (SELECT julianday(dischtime) - julianday(admittime) AS los FROM admissions);

.print ''
.print '=== 9. Overlapping admissions for the same patient (should be ~0) ==='
SELECT COUNT(*) AS overlapping_pairs
FROM admissions a
JOIN admissions b
  ON a.subject_id = b.subject_id
 AND a.hadm_id    < b.hadm_id
 AND a.admittime  < b.dischtime
 AND b.admittime  < a.dischtime;

.print ''
.print '=== 10. Preview of the readmission logic: next admission per stay ==='
-- Window functions need SQLite >= 3.25.
WITH ordered AS (
    SELECT subject_id, hadm_id, admittime, dischtime, discharge_location,
           LEAD(hadm_id)   OVER w AS next_hadm_id,
           LEAD(admittime) OVER w AS next_admittime
    FROM admissions
    WINDOW w AS (PARTITION BY subject_id ORDER BY admittime)
)
SELECT subject_id, hadm_id, dischtime, next_hadm_id, next_admittime,
       ROUND(julianday(next_admittime) - julianday(dischtime), 1) AS days_to_next
FROM ordered
WHERE next_hadm_id IS NOT NULL
ORDER BY subject_id, admittime
LIMIT 15;

.print ''
.print '=== 11. Raw 30-day readmission rate (no exclusions yet) ==='
WITH ordered AS (
    SELECT hadm_id, dischtime, discharge_location,
           LEAD(admittime) OVER (PARTITION BY subject_id ORDER BY admittime) AS next_admittime
    FROM admissions
)
SELECT
    COUNT(*) AS index_stays,
    SUM(julianday(next_admittime) - julianday(dischtime) <= 30) AS readmit_30d,
    ROUND(100.0 * SUM(julianday(next_admittime) - julianday(dischtime) <= 30) / COUNT(*), 1) AS pct
FROM ordered
WHERE discharge_location IS NOT 'DIED';
.print '(later: exclude in-hospital deaths, elective/planned readmits, transfers, etc.)'
