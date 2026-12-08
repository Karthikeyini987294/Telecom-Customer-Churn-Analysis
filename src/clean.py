"""Reusable data cleaning and feature engineering functions for Telco Churn."""

from pathlib import Path
import pandas as pd

from src.config import CLEAN_DATA_PATH, RAW_DATA_PATH

INTERNET_ADDON_COLS: list[str] = [
    "OnlineSecurity",
    "OnlineBackup",
    "DeviceProtection",
    "TechSupport",
    "StreamingTV",
    "StreamingMovies",
]

SERVICE_NO_LABEL_COLS: list[str] = INTERNET_ADDON_COLS + ["MultipleLines"]


def load_raw_data(path: Path = RAW_DATA_PATH) -> pd.DataFrame:
    """Load the raw Telco Customer Churn CSV without modifying it."""
    return pd.read_csv(path)


def clean_telco_data(df: pd.DataFrame) -> tuple[pd.DataFrame, dict]:
    """Clean raw Telco data and return (cleaned_df, quality_summary).

    Steps:
    1. Strip whitespace and drop exact duplicate rows (if any).
    2. Coerce TotalCharges to numeric; set tenure == 0 blanks to 0.0.
    3. Map SeniorCitizen 0/1 to No/Yes.
    4. Standardize 'No internet service' and 'No phone service' to 'No'.
    5. Create binary Churn_flag (1/0).
    6. Engineer tenure_group, charge_segment, num_services, has_support_bundle.
    """
    cleaned = df.copy()
    initial_rows = len(cleaned)

    # Track nulls before cleaning (including blank strings in TotalCharges)
    total_charges_num = pd.to_numeric(cleaned["TotalCharges"], errors="coerce")
    nulls_before = int(cleaned.isna().sum().sum() + total_charges_num.isna().sum())

    # Remove exact duplicates if present
    cleaned = cleaned.drop_duplicates().reset_index(drop=True)
    duplicates_removed = initial_rows - len(cleaned)

    # Convert TotalCharges from text to float; blank strings occur where tenure == 0
    cleaned["TotalCharges"] = pd.to_numeric(cleaned["TotalCharges"], errors="coerce")
    cleaned.loc[cleaned["TotalCharges"].isna() & (cleaned["tenure"] == 0), "TotalCharges"] = 0.0
    # Guard for any unexpected remaining TotalCharges nulls
    cleaned["TotalCharges"] = cleaned["TotalCharges"].fillna(0.0)

    # Standardize SeniorCitizen (0/1 -> No/Yes) for consistency with other binary columns
    cleaned["SeniorCitizen"] = cleaned["SeniorCitizen"].map({0: "No", 1: "Yes"})

    # Collapse redundant 'No internet service' / 'No phone service' labels to 'No'
    for col in SERVICE_NO_LABEL_COLS:
        cleaned[col] = cleaned[col].replace(
            {"No internet service": "No", "No phone service": "No"}
        )

    # Numeric churn target (1 = Churned, 0 = Retained)
    cleaned["Churn_flag"] = cleaned["Churn"].map({"Yes": 1, "No": 0}).astype(int)

    # Feature engineering
    cleaned["tenure_group"] = pd.cut(
        cleaned["tenure"],
        bins=[-1, 12, 24, 48, 72],
        labels=["0-12", "13-24", "25-48", "49-72"],
    ).astype(str)

    # Charge segment using MonthlyCharges quartiles: <Q1 = Low, Q1-Q3 = Medium, >Q3 = High
    q1 = cleaned["MonthlyCharges"].quantile(0.25)
    q3 = cleaned["MonthlyCharges"].quantile(0.75)
    cleaned["charge_segment"] = pd.cut(
        cleaned["MonthlyCharges"],
        bins=[-float("inf"), q1, q3, float("inf")],
        labels=["Low", "Medium", "High"],
    ).astype(str)

    # Count subscribed internet add-on services (0 to 6)
    cleaned["num_services"] = (
        cleaned[INTERNET_ADDON_COLS].apply(lambda col: col == "Yes").sum(axis=1).astype(int)
    )

    # Flag customers who have both OnlineSecurity and TechSupport
    cleaned["has_support_bundle"] = (
        (cleaned["OnlineSecurity"] == "Yes") & (cleaned["TechSupport"] == "Yes")
    ).map({True: "Yes", False: "No"})

    nulls_after = int(cleaned.isna().sum().sum())

    summary = {
        "rows_before": initial_rows,
        "rows_after": len(cleaned),
        "duplicates_removed": duplicates_removed,
        "nulls_before": nulls_before,
        "nulls_after": nulls_after,
        "charge_q1": round(float(q1), 2),
        "charge_q3": round(float(q3), 2),
    }
    return cleaned, summary


def save_clean_data(df: pd.DataFrame, path: Path = CLEAN_DATA_PATH) -> Path:
    """Save cleaned DataFrame to CSV, creating parent directories if needed."""
    path.parent.mkdir(parents=True, exist_ok=True)
    df.to_csv(path, index=False)
    return path


def run_cleaning_pipeline() -> tuple[pd.DataFrame, dict]:
    """Execute the full cleaning pipeline from raw CSV to processed CSV."""
    raw_df = load_raw_data()
    cleaned_df, summary = clean_telco_data(raw_df)
    save_clean_data(cleaned_df)
    return cleaned_df, summary
