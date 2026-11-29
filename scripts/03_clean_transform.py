import pandas as pd
from pathlib import Path

# ==========================================
# 1. PROJECT PATHS
# ==========================================

RAW_FILE = Path("data/raw/Online Retail.xlsx")
OUTPUT_DIR = Path("data/processed")

OUTPUT_DIR.mkdir(parents=True, exist_ok=True)

# ==========================================
# 2. LOAD RAW DATA
# ==========================================

df = pd.read_excel(RAW_FILE)

print("RAW DATA LOADED SUCCESSFULLY")
print("Original shape:", df.shape)

# ==========================================
# 3. CREATE A WORKING COPY
# ==========================================

clean_df = df.copy()

# ==========================================
# 4. STANDARDIZE COLUMN NAMES
# ==========================================

clean_df.columns = clean_df.columns.str.strip()

# ==========================================
# 5.INVESTIGATE DUPLICATES
# ==========================================

duplicates = clean_df.duplicated()

print("Exact duplicate occurrences:", duplicates.sum())

print("Records before duplicate treatment:", len(clean_df))

# Preserve duplicates until further investigation.
# ==========================================
# 6. SAVE INITIAL CLEANED DATA
# ==========================================

output_file = OUTPUT_DIR / "retail_staging.csv"

clean_df.to_csv(output_file, index=False)

print("Initial cleaned dataset saved to:", output_file)
print("Final shape:", clean_df.shape)

# ==========================================
# 7. DATA TYPE TRANSFORMATIONS
# ==========================================

# Convert InvoiceDate to datetime
clean_df["InvoiceDate"] = pd.to_datetime(
    clean_df["InvoiceDate"],
    errors="coerce"
)

# Convert CustomerID to nullable integer
clean_df["CustomerID"] = clean_df["CustomerID"].astype("Int64")

# Keep identifiers as strings
clean_df["InvoiceNo"] = clean_df["InvoiceNo"].astype("string")
clean_df["StockCode"] = clean_df["StockCode"].astype("string")

# ==========================================
# 8. VALIDATE DATA TYPES
# ==========================================

print("\nUPDATED DATA TYPES")
print(clean_df.dtypes)

print("\nMISSING CUSTOMER IDs")
print(clean_df["CustomerID"].isna().sum())

print("\nINVALID DATES")
print(clean_df["InvoiceDate"].isna().sum())

# ==========================================
# 9. SAVE TRANSFORMED DATA
# ==========================================

output_file = OUTPUT_DIR / "retail_staging.csv"

clean_df.to_csv(output_file, index=False)

print("\nTRANSFORMED DATA SAVED SUCCESSFULLY")


# ==========================================
# 10. FEATURE ENGINEERING: REVENUE
# ==========================================

# Calculate revenue for each transaction line
clean_df["Revenue"] = (
    clean_df["Quantity"] * clean_df["UnitPrice"]
)

# Inspect the new Revenue column
print("\nREVENUE FEATURE CREATED")

print(clean_df[[
    "InvoiceNo",
    "Quantity",
    "UnitPrice",
    "Revenue"
]].head(10))

print("\nREVENUE SUMMARY")
print(clean_df["Revenue"].describe())

print("\nTOTAL REVENUE ACROSS ALL RECORDS")
print(clean_df["Revenue"].sum())

# ==========================================
# 11. FEATURE ENGINEERING: DATE FEATURES
# ==========================================

clean_df["InvoiceYear"] = clean_df["InvoiceDate"].dt.year

clean_df["InvoiceMonth"] = clean_df["InvoiceDate"].dt.month

clean_df["InvoiceDay"] = clean_df["InvoiceDate"].dt.day

clean_df["InvoiceHour"] = clean_df["InvoiceDate"].dt.hour

clean_df["InvoiceDayName"] = clean_df["InvoiceDate"].dt.day_name()

print("\nDATE FEATURES CREATED")

print(clean_df[[
    "InvoiceDate",
    "InvoiceYear",
    "InvoiceMonth",
    "InvoiceDay",
    "InvoiceHour",
    "InvoiceDayName"
]].head(10))

# ==========================================
# 12. FEATURE ENGINEERING: CANCELLATIONS
# ==========================================

clean_df["IsCancellation"] = (
    clean_df["InvoiceNo"].str.startswith("C")
)

print("\nCANCELLATION ANALYSIS")

print(
    clean_df["IsCancellation"].value_counts()
)

print("\nCANCELLATION SAMPLES")

print(
    clean_df.loc[
        clean_df["IsCancellation"],
        ["InvoiceNo", "Quantity", "UnitPrice", "Revenue"]
    ].head(10)
)

# ==========================================
# 13. FEATURE ENGINEERING: NEGATIVE QUANTITIES
# ==========================================

clean_df["IsNegativeQuantity"] = (
    clean_df["Quantity"] < 0
)

print("\nNEGATIVE QUANTITY ANALYSIS")

print(
    clean_df["IsNegativeQuantity"].value_counts()
)

print("\nNEGATIVE QUANTITIES WITHOUT CANCELLATION PREFIX")

print(
    clean_df[
        clean_df["IsNegativeQuantity"]
        & ~clean_df["IsCancellation"]
    ].shape[0]
)

# Transaction classification
clean_df["TransactionType"] = "Standard Transaction"

clean_df.loc[
    clean_df["IsNegativeQuantity"] & ~clean_df["IsCancellation"],
    "TransactionType"
] = "Operational Adjustment"

clean_df.loc[
    clean_df["IsCancellation"],
    "TransactionType"
] = "Cancellation"

print("\nTRANSACTION CLASSIFICATION")
print(clean_df["TransactionType"].value_counts())

clean_df["IsCancellation"] = clean_df["IsCancellation"].astype(int)
clean_df["IsNegativeQuantity"] = clean_df["IsNegativeQuantity"].astype(int)

# Save final engineered dataset
output_file = OUTPUT_DIR / "retail_staging.csv"
clean_df.to_csv(output_file, index=False)

print("\nFINAL ENGINEERED DATASET SAVED")
print("Final shape:", clean_df.shape)
print("Columns:", clean_df.columns.tolist())