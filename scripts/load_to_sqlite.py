"""Load MIMIC-IV demo CSVs into a local SQLite database.

Uses only the Python standard library (csv, gzip, sqlite3), so it works even
when pandas/numpy are broken in the environment.

Usage:
    python scripts/load_to_sqlite.py --data-dir data/raw --db data/mimic_demo.db
    python scripts/load_to_sqlite.py --data-dir data/raw --db data/mimic_demo.db \
        --tables patients admissions transfers diagnoses_icd

The script searches --data-dir recursively for <table>.csv or <table>.csv.gz,
so it works with either the Kaggle layout or the PhysioNet layout
(mimic-iv-clinical-database-demo-2.2/hosp/<table>.csv.gz).
"""

from __future__ import annotations

import argparse
import csv
import gzip
import sqlite3
import sys
from pathlib import Path

# Explicit schemas for the tables we start with. Timestamps are kept as ISO-8601
# TEXT ('YYYY-MM-DD HH:MM:SS'), which sorts correctly and works with SQLite's
# datetime()/julianday() functions. Unknown tables fall back to all-TEXT columns.
SCHEMAS: dict[str, dict[str, str]] = {
    "patients": {
        "subject_id": "INTEGER PRIMARY KEY",
        "gender": "TEXT",
        "anchor_age": "INTEGER",
        "anchor_year": "INTEGER",
        "anchor_year_group": "TEXT",
        "dod": "TEXT",
    },
    "admissions": {
        "subject_id": "INTEGER NOT NULL",
        "hadm_id": "INTEGER PRIMARY KEY",
        "admittime": "TEXT",
        "dischtime": "TEXT",
        "deathtime": "TEXT",
        "admission_type": "TEXT",
        "admit_provider_id": "TEXT",
        "admission_location": "TEXT",
        "discharge_location": "TEXT",
        "insurance": "TEXT",
        "language": "TEXT",
        "marital_status": "TEXT",
        "race": "TEXT",
        "edregtime": "TEXT",
        "edouttime": "TEXT",
        "hospital_expire_flag": "INTEGER",
    },
}

INDEXES: dict[str, list[str]] = {
    "admissions": ["subject_id", "admittime"],
}

DEFAULT_TABLES = ["patients", "admissions"]


def find_file(data_dir: Path, table: str) -> Path:
    for name in (f"{table}.csv.gz", f"{table}.csv"):
        matches = sorted(data_dir.rglob(name))
        # Prefer the hosp/ module if the same name exists in several places.
        matches.sort(key=lambda p: "hosp" not in p.parts)
        if matches:
            return matches[0]
    raise FileNotFoundError(f"No {table}.csv(.gz) found under {data_dir}")


def open_csv(path: Path):
    if path.suffix == ".gz":
        return gzip.open(path, "rt", newline="", encoding="utf-8")
    return open(path, newline="", encoding="utf-8")


def convert(value: str, sql_type: str):
    if value == "":
        return None  # MIMIC uses empty strings for missing values
    if sql_type.startswith("INTEGER"):
        try:
            return int(value)
        except ValueError:
            return int(float(value))
    return value


def load_table(conn: sqlite3.Connection, data_dir: Path, table: str) -> int:
    path = find_file(data_dir, table)
    with open_csv(path) as f:
        reader = csv.reader(f)
        header = next(reader)
        known = SCHEMAS.get(table, {})
        types = {col: known.get(col, "TEXT") for col in header}
        extra = [c for c in header if c not in known] if known else []
        if extra:
            print(f"  note: {table} has columns not in schema (stored as TEXT): {extra}")

        cols_sql = ", ".join(f'"{c}" {types[c]}' for c in header)
        conn.execute(f'DROP TABLE IF EXISTS "{table}"')
        conn.execute(f'CREATE TABLE "{table}" ({cols_sql})')

        placeholders = ", ".join("?" for _ in header)
        insert = f'INSERT INTO "{table}" VALUES ({placeholders})'
        col_types = [types[c] for c in header]

        n = 0
        batch = []
        for row in reader:
            batch.append([convert(v, t) for v, t in zip(row, col_types)])
            if len(batch) >= 50_000:
                conn.executemany(insert, batch)
                n += len(batch)
                batch.clear()
        if batch:
            conn.executemany(insert, batch)
            n += len(batch)

    for col in INDEXES.get(table, []):
        conn.execute(f'CREATE INDEX IF NOT EXISTS idx_{table}_{col} ON "{table}"("{col}")')
    conn.commit()
    print(f"  loaded {table:<12} {n:>8,} rows  <- {path}")
    return n


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--data-dir", type=Path, default=Path("data/raw"))
    ap.add_argument("--db", type=Path, default=Path("data/mimic_demo.db"))
    ap.add_argument("--tables", nargs="+", default=DEFAULT_TABLES)
    args = ap.parse_args()

    if not args.data_dir.exists():
        print(f"Data directory not found: {args.data_dir}", file=sys.stderr)
        return 1
    args.db.parent.mkdir(parents=True, exist_ok=True)

    print(f"Writing {args.db}")
    with sqlite3.connect(args.db) as conn:
        for table in args.tables:
            load_table(conn, args.data_dir, table)
    return 0


if __name__ == "__main__":
    sys.exit(main())
