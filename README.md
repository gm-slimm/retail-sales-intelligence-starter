# Retail Sales Intelligence System

**Project 01 | Start date: 19 November 2026 | Target: 10–14 days**

## Business brief
Analyze the UCI Online Retail transaction dataset and deliver reproducible SQL analysis, Python analysis, visualizations, a Power BI dashboard, and a concise business report.

## Dataset
- Source: [UCI Machine Learning Repository — Online Retail](https://archive.ics.uci.edu/dataset/352/online+retail)
- File: `Online Retail.xlsx`
- UCI reports 541,909 instances covering transactions from 1 December 2010 to 9 December 2011.
- Citation: Chen, D. (2015). *Online Retail* [Dataset]. UCI Machine Learning Repository. https://doi.org/10.24432/C5BW33.
- License: CC BY 4.0. Attribute the source in all public-facing work.

## First setup
1. Download `Online Retail.xlsx` from the official UCI page linked above.
2. Keep the downloaded original unchanged.
3. Put it at `data/raw/Online Retail.xlsx`.
4. Create a Python environment and install requirements:
   ```bash
   python -m venv .venv
   # Windows PowerShell:
   .venv\Scripts\Activate.ps1
   pip install -r requirements.txt
   ```
5. Run the first-look profile:
   ```bash
   python scripts/01_profile_raw_data.py
   ```
6. Review `reports/raw_profile.txt` and record observations in `docs/data_quality_log.md`.

## Project phases
1. Scope and acquire data.
2. Design the MySQL database.
3. Load and profile the raw data.
4. Clean and validate with documented rules.
5. Answer business questions with SQL.
6. Reproduce and extend analysis in Python.
7. Build a Power BI dashboard.
8. Publish a professional GitHub repository and final report.

## Important analytical rules
- The dataset is transaction-line level: one invoice may contain multiple rows.
- Calculate line revenue as `Quantity * UnitPrice`.
- The dataset does not contain product cost. Do not call revenue “profit”.
- Invoice numbers beginning with `C` indicate cancellations. Investigate returns/cancellations; do not silently delete them.
- Customer IDs can be missing in the source. Preserve the raw records and document how missing IDs affect customer-level analysis.
- Confirm the actual downloaded file's sheet names, columns, data types and missingness before finalizing the database schema.

## Repository layout
- `data/raw/`: original source files (excluded from Git)
- `data/processed/`: derived extracts (review before committing)
- `scripts/`: repeatable Python scripts
- `sql/`: database and analysis SQL
- `docs/`: data dictionary and decision log
- `reports/`: profiling output and final report

## Definition of done
A reviewer can understand the business question, trace data provenance, reproduce the key metrics, inspect the cleaning decisions, verify the visuals against SQL, and understand evidence-based recommendations.
