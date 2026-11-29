from pathlib import Path
import pandas as pd

PROJECT_ROOT = Path(__file__).resolve().parents[1]
SOURCE_FILE = PROJECT_ROOT / "data" / "raw" / "Online Retail.xlsx"
REPORT_FILE = PROJECT_ROOT / "reports" / "raw_profile.txt"

def main():
    if not SOURCE_FILE.exists():
        raise FileNotFoundError(
            f"Dataset not found: {SOURCE_FILE}\n"
            "Download Online Retail.xlsx from the official UCI page and place it in data/raw/."
        )

    print(f"Reading: {SOURCE_FILE}")
    xls = pd.ExcelFile(SOURCE_FILE)
    print("Sheets:", xls.sheet_names)

    # Use the first sheet initially; verify the sheet name shown above.
    df = pd.read_excel(SOURCE_FILE, sheet_name=xls.sheet_names[0])

    lines = []
    lines.append("UCI ONLINE RETAIL — RAW DATA PROFILE")
    lines.append("=" * 48)
    lines.append(f"File: {SOURCE_FILE.name}")
    lines.append(f"Sheet: {xls.sheet_names[0]}")
    lines.append(f"Shape: {df.shape[0]:,} rows × {df.shape[1]} columns")
    lines.append(f"Memory usage: {df.memory_usage(deep=True).sum() / (1024**2):,.2f} MB")
    lines.append("\nCOLUMN NAMES")
    lines.append("-" * 48)
    lines.extend(str(c) for c in df.columns)

    lines.append("\nDATA TYPES")
    lines.append("-" * 48)
    lines.append(df.dtypes.to_string())

    lines.append("\nMISSING VALUES")
    lines.append("-" * 48)
    missing = pd.DataFrame({
        "missing_count": df.isna().sum(),
        "missing_percent": (df.isna().mean() * 100).round(2)
    })
    lines.append(missing.to_string())

    lines.append("\nUNIQUE VALUES")
    lines.append("-" * 48)
    lines.append(df.nunique(dropna=True).to_string())

    lines.append("\nNUMERIC SUMMARY")
    lines.append("-" * 48)
    lines.append(df.describe(include="number").to_string())

    lines.append("\nFIRST 10 ROWS")
    lines.append("-" * 48)
    lines.append(df.head(10).to_string(index=False))

    lines.append("\nRANDOM SAMPLE OF 10 ROWS (random_state=42)")
    lines.append("-" * 48)
    lines.append(df.sample(min(10, len(df)), random_state=42).to_string(index=False))

    # Date parsing is attempted only for inspection; source data is not modified.
    if "InvoiceDate" in df.columns:
        parsed = pd.to_datetime(df["InvoiceDate"], errors="coerce")
        lines.append("\nINVOICE DATE CHECK")
        lines.append("-" * 48)
        lines.append(f"Unparseable dates: {parsed.isna().sum():,}")
        lines.append(f"Minimum date: {parsed.min()}")
        lines.append(f"Maximum date: {parsed.max()}")

    REPORT_FILE.parent.mkdir(parents=True, exist_ok=True)
    REPORT_FILE.write_text("\n".join(lines), encoding="utf-8")
    print("\nProfile saved to:", REPORT_FILE)
    print("\nFirst five rows:")
    print(df.head())

if __name__ == "__main__":
    main()
