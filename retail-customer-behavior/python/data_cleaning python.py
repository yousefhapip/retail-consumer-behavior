from pathlib import Path

import pandas as pd
from sqlalchemy import create_engine


# ==========================================================
# 1. Project Paths
# ==========================================================

PROJECT_ROOT = Path(__file__).resolve().parent.parent

RAW_PATH = (
    PROJECT_ROOT
    / "data"
    / "raw"
    / "customer_shopping_behavior.csv"
)

CLEAN_PATH = (
    PROJECT_ROOT
    / "data"
    / "clean"
    / "clean_data.csv"
)


# ==========================================================
# 2. Load and Inspect Data
# ==========================================================

df = pd.read_csv(RAW_PATH)

print("Dataset shape:", df.shape)

print("Missing values:")
print(df.isna().sum()[lambda s: s > 0])

print("Duplicates:", df.duplicated().sum())

print(df[["Age", "Previous Purchases", "Review Rating"]].describe())


# ==========================================================
# 3. Data Cleaning
# ==========================================================

# 3.1 Standardize column names

df.columns = (
    df.columns.str.lower()
    .str.replace(r"\s*\(usd\)", "", regex=True)
    .str.replace(" ", "_")
)


# 3.2 Rename columns

df = df.rename(columns={
    "item_purchased": "item",
    "frequency_of_purchases": "purchase_frequency",
    "subscription_status": "subscription",
})


# 3.3 Fill missing review ratings

print(df[df["review_rating"].isna()]["category"].value_counts())

df["review_rating"] = (
    df.groupby("category")["review_rating"]
    .transform(lambda s: s.fillna(s.median()))
)


# 3.4 Standardize purchase frequency

freq_label = {
    "Weekly": "Weekly",
    "Bi-Weekly": "Bi-Weekly",
    "Fortnightly": "Bi-Weekly",
    "Monthly": "Monthly",
    "Quarterly": "Quarterly",
    "Every 3 Months": "Quarterly",
    "Annually": "Annually",
}

df["purchase_frequency"] = (
    df["purchase_frequency"].map(freq_label)
)

print(df["purchase_frequency"].value_counts())


# 3.5 Remove duplicate information

print(
    "Identical columns:",
    (df["discount_applied"] == df["promo_code_used"]).mean()
)

df = df.drop(columns=["promo_code_used"])


# ==========================================================
# 4. Feature Engineering
# ==========================================================

# 4.1 Purchases per year

freq_per_year = {
    "Weekly": 52,
    "Bi-Weekly": 26,
    "Monthly": 12,
    "Quarterly": 4,
    "Annually": 1,
}

df["purchases_per_year"] = (
    df["purchase_frequency"].map(freq_per_year)
)


# 4.2 Estimated annual customer value

df["est_annual_value"] = (
    df["purchase_amount"] * df["purchases_per_year"]
)


# 4.3 Age groups

df["age_group"] = pd.cut(
    df["age"],
    bins=[17, 25, 40, 60, 100],
    labels=[
        "Young (18-25)",
        "Adult (26-40)",
        "Middle-aged (41-60)",
        "Senior (61+)",
    ],
)


# 4.4 Customer segments

df["customer_segment"] = pd.cut(
    df["previous_purchases"],
    bins=[0, 10, 30, 100],
    labels=[
        "New (1-10)",
        "Regular (11-30)",
        "Loyal (31+)",
    ],
)


# 4.5 Rating bands

df["rating_band"] = pd.cut(
    df["review_rating"],
    bins=[0, 3.0, 4.0, 5.0],
    labels=[
        "Low (<=3.0)",
        "Medium (3.1-4.0)",
        "High (4.1-5.0)",
    ],
)


# 4.6 Subscription and discount flags

df["subscription_flag"] = (
    df["subscription"].map({"Yes": 1, "No": 0})
)

df["discount_flag"] = (
    df["discount_applied"].map({"Yes": 1, "No": 0})
)


# ==========================================================
# 5. Final Checks
# ==========================================================

print("Age groups:")
print(df["age_group"].value_counts().sort_index())

print("Customer segments:")
print(df["customer_segment"].value_counts().sort_index())

print("Rating bands:")
print(df["rating_band"].value_counts().sort_index())

print("Total missing values:", df.isna().sum().sum())

print("Final shape:", df.shape)

print("Columns:", df.columns.tolist())


# ==========================================================
# 6. Save Cleaned Data
# ==========================================================

CLEAN_PATH.parent.mkdir(
    parents=True,
    exist_ok=True
)

df.to_csv(
    CLEAN_PATH,
    index=False
)

print(f"Clean data saved to: {CLEAN_PATH}")


# ==========================================================
# 7. SQL Server Load
# ==========================================================
# Original SQL loading section retained.
# This section still requires your server configuration.

SERVER = r"server name"
DATABASE = "database name"
DRIVER = "ODBC Driver 17 for SQL Server"

engine = create_engine(
    f"mssql+pyodbc://@{SERVER}/{DATABASE}"
    f"?driver={DRIVER.replace(' ', '+')}"
    "&trusted_connection=yes"
)

df.to_sql(
    "customer_behavior",
    engine,
    if_exists="replace",
    index=False
)

print(
    pd.read_sql(
        "SELECT COUNT(*) AS n FROM customer_behavior",
        engine
    )
)