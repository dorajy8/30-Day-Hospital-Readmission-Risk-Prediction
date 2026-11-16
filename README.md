# 30-Day-Hospital-Readmission-Risk-Prediction
SQL and Python pipeline for EHR cohort construction, longitudinal feature engineering, and patient-level validation of 30-day readmission risk using MIMIC IV dataset.

## Data

Developed on the open [MIMIC-IV Clinical Database Demo v2.2](https://physionet.org/content/mimic-iv-demo/2.2/) (100 patients). The full MIMIC-IV needs credentialed PhysioNet access and uses the same `hosp/*.csv.gz` layout. Put the files under `data/raw/` (git-ignored). The pipeline uses these `hosp` tables: `patients`, `admissions`, `diagnoses_icd`, `d_icd_diagnoses`, `procedures_icd`, `d_icd_procedures`, `labevents`, `d_labitems`.

## Pipeline

| Step | File | Output |
|---|---|---|
| Load CSVs into SQLite | `scripts/load_to_sqlite.py` | raw tables |
| First look at IDs and timestamps | `sql/01_inspect_patients_admissions.sql` | printed report |
| Cohort + 30-day label | `sql/02_readmission_cohort.sql` | `readmission_cohort` |
| Lab panel + Charlson ICD map | `sql/03_reference_tables.sql` | `ref_lab_panel`, `ref_charlson_icd` |
| Features per index stay | `sql/04_features.sql` | `features` |
| All of the above, end to end | `scripts/build_features.py` | `features` CSV |

**Label:** an index stay (patient discharged alive, not to hospice, not a transfer, not a short observation stay) is positive if an unplanned inpatient admission starts within 30 days of discharge.

**Features** use only information available at discharge. See `notebooks/03_feature_engineering.ipynb` for the rationale behind each group.

## Quick start

Build everything on the demo. The loader and pipeline need only the Python standard library.

```bash
python3 scripts/build_features.py --data-dir data/raw --db data/mimic_demo.db --out data/processed/features_demo.csv --all-labs
```

`--all-labs` keeps every lab result so notebook 03 can screen all labs. Leave it out on the full dataset: the pipeline then loads only the lab panel, which shrinks `labevents` from ~118M rows to a few million.

Full MIMIC-IV:

```bash
python3 scripts/build_features.py --data-dir /path/to/mimic-iv --db data/mimic_full.db --out data/processed/features_full.csv
```

After editing a `.sql` file, re-run only the SQL and the export:

```bash
python3 scripts/build_features.py --db data/mimic_demo.db --skip-load --out data/processed/features_demo.csv
```

## Notebooks

Use the project's own conda environment. `requirements-lock.txt` pins the exact versions the notebooks were run with:

```bash
conda create -n readmission python=3.12 -y
conda activate readmission
pip install -r requirements-lock.txt
jupyter lab
```

`requirements.txt` lists the same packages with minimum versions, if you'd rather get the latest releases.

1. `01_eda_readmission_label.ipynb`: the label, its base rate, concentration in frequent returners, and rates by subgroup
2. `02_eda_timeline_and_returns.ipynb`: timestamp integrity, gaps between stays, and time to return
3. `03_feature_engineering.ipynb`: feature rationale, lab screen, univariate ranking, redundancy, and a first shortlist
