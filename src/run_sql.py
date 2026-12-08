"""Build PostgreSQL 16 database from cleaned data and export SQL analysis outputs."""

import re
from pathlib import Path
import pandas as pd
from sqlalchemy import create_engine, text
from sqlalchemy.engine import Engine

from src.config import CLEAN_DATA_PATH, DATABASE_URL, SQL_DIR, SQL_OUTPUTS_DIR

QUERY_FILES: list[str] = [
    "00b_data_quality_checks.sql",
    "01_churn_overview.sql",
    "02_segment_analysis.sql",
    "03_revenue_at_risk.sql",
    "04_advanced_window_cte.sql",
    "05_joins_and_benchmarks.sql",
]


def get_engine(database_url: str = DATABASE_URL) -> Engine:
    """Create a SQLAlchemy engine for PostgreSQL."""
    return create_engine(database_url)


def build_database(
    engine: Engine,
    clean_csv_path: Path = CLEAN_DATA_PATH,
    schema_sql_path: Path = SQL_DIR / "00_schema_and_load.sql",
) -> int:
    """Create PostgreSQL schema from SQL and load cleaned Telco CSV."""
    schema_sql = schema_sql_path.read_text(encoding="utf-8")
    statements = [s.strip() for s in schema_sql.split(";") if s.strip()]
    df = pd.read_csv(clean_csv_path)

    with engine.begin() as conn:
        for stmt in statements:
            conn.execute(text(stmt))
        df.to_sql("customers", conn, if_exists="append", index=False)
        row_count = conn.execute(text("SELECT COUNT(*) FROM customers")).scalar_one()
    return int(row_count)


def parse_named_queries(sql_text: str) -> list[tuple[str, str]]:
    """Split a SQL file into (output_name, sql_statement) pairs using `-- @name:` tags."""
    pattern = re.compile(r"^--\s*@name:\s*(\S+)\s*$", re.MULTILINE)
    matches = list(pattern.finditer(sql_text))
    if not matches:
        return []

    queries: list[tuple[str, str]] = []
    for i, match in enumerate(matches):
        name = match.group(1)
        start = match.end()
        end = matches[i + 1].start() if i + 1 < len(matches) else len(sql_text)
        stmt = sql_text[start:end].strip().rstrip(";")
        if stmt:
            queries.append((name, stmt))
    return queries


def export_sql_outputs(
    engine: Engine,
    sql_dir: Path = SQL_DIR,
    output_dir: Path = SQL_OUTPUTS_DIR,
) -> list[tuple[str, int, Path]]:
    """Execute analysis SQL files and export each named query to CSV."""
    output_dir.mkdir(parents=True, exist_ok=True)
    exported: list[tuple[str, int, Path]] = []

    with engine.connect() as conn:
        for filename in QUERY_FILES:
            sql_text = (sql_dir / filename).read_text(encoding="utf-8")
            for name, stmt in parse_named_queries(sql_text):
                result_df = pd.read_sql_query(text(stmt), conn)
                out_path = output_dir / f"{name}.csv"
                result_df.to_csv(out_path, index=False)
                exported.append((name, len(result_df), out_path))
    return exported


def main() -> None:
    """Rebuild PostgreSQL `customers` table and export all Phase 3 SQL outputs."""
    engine = get_engine()
    rows_loaded = build_database(engine)
    print(f"Loaded {rows_loaded:,} rows into PostgreSQL table `customers`")
    exported = export_sql_outputs(engine)
    for name, count, path in exported:
        print(f"  Exported {name}: {count} rows -> {path}")


if __name__ == "__main__":
    main()
