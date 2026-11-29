
import pandas as pd

file_path = "data/raw/Online Retail.xlsx"

df = pd.read_excel(file_path)

cancelled = df["InvoiceNo"].astype(str).str.startswith("C")

checks = {
    "Total records": len(df),
    "Exact duplicate rows": df.duplicated().sum(),
    "Cancellation invoice rows": cancelled.sum(),
    "Negative quantity rows": (df["Quantity"] < 0).sum(),
    "Negative unit price rows": (df["UnitPrice"] < 0).sum(),
    "Zero quantity rows": (df["Quantity"] == 0).sum(),
    "Zero unit price rows": (df["UnitPrice"] == 0).sum(),
    "Missing descriptions": df["Description"].isna().sum(),
    "Missing customer IDs": df["CustomerID"].isna().sum(),
}

print("\nDATA QUALITY INVESTIGATION")
print("=" * 45)

for name, count in checks.items():
    print(f"{name}: {count:,}")

print("\nSAMPLE CANCELLATION INVOICES")
print(df.loc[cancelled, ["InvoiceNo", "Quantity", "UnitPrice"]].head(10))

print("\nSAMPLE NEGATIVE QUANTITIES")
print(df.loc[df["Quantity"] < 0].head(10))


print("\nCANCELLATION AND QUANTITY ANALYSIS")
print("=" * 45)

negative_qty = df["Quantity"] < 0

print("Cancellation AND negative quantity:",
      (cancelled & negative_qty).sum())

print("Cancellation WITHOUT negative quantity:",
      (cancelled & ~negative_qty).sum())

print("Negative quantity WITHOUT cancellation prefix:",
      (~cancelled & negative_qty).sum())


print("\nNEGATIVE UNIT PRICE RECORDS")
print("=" * 45)

print(df[df["UnitPrice"] < 0].to_string(index=False))


print("\nZERO UNIT PRICE SAMPLE")
print("=" * 45)

print(
    df.loc[df["UnitPrice"] == 0]
    .head(10)
    .to_string(index=False)
)


print("\nDUPLICATE RECORD SAMPLE")
print("=" * 45)

duplicates = df[df.duplicated(keep=False)]

print(duplicates.head(10).to_string(index=False))



print("\nNEGATIVE QUANTITIES WITHOUT CANCELLATION PREFIX")
print("=" * 55)

unusual_returns = df.loc[
    (~cancelled) & (df["Quantity"] < 0)
]

print("Total records:", len(unusual_returns))

print("\nFirst 20 records:")

print(
    unusual_returns.head(20).to_string(index=False)
)

print("\nDescriptions associated with these records:")

print(
    unusual_returns["Description"]
    .value_counts(dropna=False)
    .head(15)
)



print("\nOPERATIONAL ADJUSTMENT ANALYSIS")
print("=" * 50)

print("Negative quantity records without C prefix:")
print(len(unusual_returns))

print("\nUnit price distribution:")

print(
    unusual_returns["UnitPrice"]
    .value_counts()
    .head(10)
)

print("\nMissing customer IDs:")
print(unusual_returns["CustomerID"].isna().sum())

print("\nDescription classification:")

print(
    unusual_returns["Description"]
    .fillna("MISSING")
    .value_counts()
    .head(25)
)

print("\nTotal financial value:")
print(
    (unusual_returns["Quantity"] *
     unusual_returns["UnitPrice"]).sum()
)



print("\nZERO-PRICE RECORD ANALYSIS")
print("=" * 50)

zero_price = df[df["UnitPrice"] == 0]

print("Total zero-price records:", len(zero_price))

print("\nNegative quantity records:")
print((zero_price["Quantity"] < 0).sum())

print("\nPositive quantity records:")
print((zero_price["Quantity"] > 0).sum())

print("\nMissing customer IDs:")
print(zero_price["CustomerID"].isna().sum())

print("\nDescriptions:")
print(
    zero_price["Description"]
    .fillna("MISSING")
    .value_counts()
    .head(20)
)

print("\nSample records:")
print(zero_price.head(20).to_string(index=False))
