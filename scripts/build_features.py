"""End-to-end feature pipeline: raw MIMIC-IV CSVs -> SQLite -> features CSV.

Works on the demo and on the full MIMIC-IV hosp module (same file layout).
Standard library only.

Steps
  1. load    patients, admissions, diagnoses_icd, procedures_icd, labevents (+ dictionaries)
             into SQLite. labevents is filtered to the lab panel in
             sql/03_reference_tables.sql, which keeps the full dataset manageable.
  2. sql     run sql/02_readmission_cohort.sql, 03_reference_tables.sql, 04_features.sql
  3. export  write the `features` table to CSV

Examples
  # demo (a few seconds)
  python scripts/build_features.py --data-dir data/raw --db data/mimic_demo.db \
      --out data/processed/features_demo.csv

  # full MIMIC-IV (credentialed PhysioNet access; expect tens of minutes and a
  # multi-GB database; put the database on a disk with free space)
  python scripts/build_features.py --data-dir /path/to/mimic-iv-3.1 \
      --db data/mimic_full.db --out data/processed/features_full.csv

  # re-run only the SQL + export after editing a .sql file
  python scripts/build_features.py --db data/mimic_full.db --skip-load \
      --out data/processed/features_full.csv
"""

from __future__ import annotations

import argparse
import csv
import sqlite3
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SQL_DIR = ROOT / "sql"
SQL_STEPS = ["02_readmission_cohort.sql", "03_reference_tables.sql", "04_features.sql"]

sys.path.insert(0, str(Path(__file__).resolve().parent))
from load_to_sqlite import FEATURE_TABLES, load_table  # noqa: E402


def lab_panel_itemids() -> set[int]:
    """Read the lab panel from the reference SQL so it is defined in one place."""
    mem = sqlite3.connect(":memory:")
    mem.executescript((SQL_DIR / "03_reference_tables.sql").read_text())
    return {row[0] for row in mem.execute("SELECT itemid FROM ref_lab_panel")}


def step(label: str):
    print(f"[{time.strftime('%H:%M:%S')}] {label}", flush=True)
    return time.perf_counter()


def done(t0: float):
    print(f"           done in {time.perf_counter() - t0:,.1f}s", flush=True)


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--data-dir", type=Path, help="folder containing hosp/*.csv(.gz); searched recursively")
    ap.add_argument("--db", type=Path, required=True, help="SQLite database to create / reuse")
    ap.add_argument("--out", type=Path, default=Path("data/processed/features.csv"))
    ap.add_argument("--skip-load", action="store_true", help="reuse tables already in --db")
    ap.add_argument("--all-labs", action="store_true", help="load every labevents row (slow, huge on full data)")
    args = ap.parse_args()

    if not args.skip_load and (args.data_dir is None or not args.data_dir.exists()):
        ap.error("--data-dir is required (and must exist) unless --skip-load is given")
    if args.skip_load and not args.db.exists():
        ap.error(f"--skip-load given but {args.db} does not exist")

    args.db.parent.mkdir(parents=True, exist_ok=True)
    conn = sqlite3.connect(args.db)
    # Faster bulk loading; safe because the database can always be rebuilt from the CSVs.
    conn.execute("PRAGMA journal_mode = OFF")
    conn.execute("PRAGMA synchronous = OFF")
    conn.execute("PRAGMA cache_size = -1000000")   # ~1 GB page cache
    conn.execute("PRAGMA temp_store = MEMORY")

    if not args.skip_load:
        lab_filter = None if args.all_labs else lab_panel_itemids()
        for table in FEATURE_TABLES:
            t0 = step(f"load {table}")
            load_table(conn, args.data_dir, table, lab_filter)
            done(t0)

    for name in SQL_STEPS:
        t0 = step(f"run sql/{name}")
        conn.executescript((SQL_DIR / name).read_text())
        done(t0)

    t0 = step(f"export features -> {args.out}")
    args.out.parent.mkdir(parents=True, exist_ok=True)
    cur = conn.execute("SELECT * FROM features ORDER BY subject_id, admittime")
    cols = [d[0] for d in cur.description]
    with open(args.out, "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(cols)
        n = 0
        for row in cur:
            w.writerow(row)
            n += 1
    done(t0)

    pos, pts = conn.execute(
        "SELECT SUM(readmit_30d), COUNT(DISTINCT subject_id) FROM features").fetchone()
    print(f"\n{n:,} index stays from {pts:,} patients, {pos:,} readmitted within 30 days "
          f"({pos / n:.1%}); {len(cols)} columns written to {args.out}")
    conn.close()
    return 0


if __name__ == "__main__":
    sys.exit(main())
