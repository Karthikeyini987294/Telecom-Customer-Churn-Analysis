"""Project configuration: relative paths and reproducibility constants."""

import os
from pathlib import Path

# Root directory of the repository (resolved relative to this file)
PROJECT_ROOT: Path = Path(__file__).resolve().parent.parent

# Data directories and files
DATA_DIR: Path = PROJECT_ROOT / "data"
RAW_DATA_DIR: Path = DATA_DIR / "raw"
PROCESSED_DATA_DIR: Path = DATA_DIR / "processed"
SQL_OUTPUTS_DIR: Path = PROCESSED_DATA_DIR / "sql_outputs"

RAW_DATA_PATH: Path = RAW_DATA_DIR / "Telco-Customer-Churn.csv"
CLEAN_DATA_PATH: Path = PROCESSED_DATA_DIR / "telco_clean.csv"
PREDICTIONS_PATH: Path = PROCESSED_DATA_DIR / "predictions.csv"
POWERBI_EXPORT_PATH: Path = PROCESSED_DATA_DIR / "powerbi_export.csv"

# PostgreSQL connection (Docker container from docker-compose.yml)
PG_HOST: str = os.getenv("PG_HOST", "localhost")
PG_PORT: str = os.getenv("PG_PORT", "5432")
PG_DB: str = os.getenv("PG_DB", "churn_db")
PG_USER: str = os.getenv("PG_USER", "churn_user")
PG_PASSWORD: str = os.getenv("PG_PASSWORD", "churn_password")
DATABASE_URL: str = os.getenv(
    "DATABASE_URL",
    f"postgresql+psycopg2://{PG_USER}:{PG_PASSWORD}@{PG_HOST}:{PG_PORT}/{PG_DB}",
)

# SQL, reports, and dashboard paths
SQL_DIR: Path = PROJECT_ROOT / "sql"
REPORTS_DIR: Path = PROJECT_ROOT / "reports"
FIGURES_DIR: Path = REPORTS_DIR / "figures"
DASHBOARD_DIR: Path = PROJECT_ROOT / "dashboard"
SCREENSHOTS_DIR: Path = DASHBOARD_DIR / "screenshots"

# Reproducibility
RANDOM_STATE: int = 42
