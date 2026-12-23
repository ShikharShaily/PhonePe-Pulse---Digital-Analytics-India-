
import pandas as pd
from pathlib import Path

project = Path(__file__).resolve().parent.parent
source = project / "data" / "processed" / "state_transactions.csv"
output = project / "data" / "processed" / "state_transactions_clean.csv"

if not source.exists():
    raise FileNotFoundError(f"Input dataset not found: {source}. Run extract_phonepe.py first.")

df = pd.read_csv(source)

# Standardise state names
df["State"] = (
    df["State"]
    .str.strip()
    .str.title()
)

# Remove surrounding whitespace from transaction type
df["TransactionType"] = df["TransactionType"].str.strip()

# Check whether each state has only one record per quarter
duplicate_keys = df.duplicated(
    subset=["Year", "Quarter", "State", "TransactionType"]
).sum()

print("Duplicate state-quarter keys:", duplicate_keys)
print("Unique states:", df["State"].nunique())
print("Total transaction count:", f"{df['TransactionCount'].sum():,.0f}")
print("Total transaction amount:", f"{df['TransactionAmount'].sum():,.2f}")

# Save the cleaned copy; preserve the original CSV
df.to_csv(output, index=False)

print(f"\nCleaned file saved to: {output}")
