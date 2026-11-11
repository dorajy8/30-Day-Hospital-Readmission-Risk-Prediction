# 30-Day-Hospital-Readmission-Risk-Prediction
SQL and Python pipeline for EHR cohort construction, longitudinal feature engineering, and patient-level validation of 30-day readmission risk using MIMIC IV dataset.

## Quick start

1. Put the MIMIC-IV demo CSVs (e.g. `hosp/patients.csv.gz`, `hosp/admissions.csv.gz`) under `data/raw/` (git-ignored).
2. Load into SQLite (standard library only):

   ```bash
   python3 scripts/load_to_sqlite.py --data-dir data/raw --db data/mimic_demo.db
   ```

3. Inspect patient IDs, admission IDs and timestamps:

   ```bash
   sqlite3 -header -column data/mimic_demo.db < sql/01_inspect_patients_admissions.sql
   ```
