
import json
import csv
from pathlib import Path

# project paths
project_dir = Path(__file__).resolve().parent.parent

source_dir = (
    project_dir
    / "data"
    / "aggregated"
    / "transaction"
    / "country"
    / "india"
)

output_dir = project_dir / "data" / "processed"
output_dir.mkdir(parents=True, exist_ok=True)

output_file = output_dir / "transaction_categories.csv"

if not source_dir.exists():
    raise FileNotFoundError(
        f"PhonePe Pulse category JSON folder was not found: {source_dir}. "
        "Place the source files in data/aggregated/transaction/country/india/<year>/<quarter>.json."
    )

rows = []

# read every year and quarter
for year_dir in sorted(source_dir.iterdir()):

    if not year_dir.is_dir() or not year_dir.name.isdigit():
        continue

    year = int(year_dir.name)

    for json_file in sorted(year_dir.glob("*.json")):

        if not json_file.stem.isdigit():
            continue

        quarter = int(json_file.stem)

        with json_file.open("r", encoding="utf-8") as file:
            content = json.load(file)

        transaction_data = (
            content.get("data", {})
            .get("transactionData", [])
        )

        for category in transaction_data:

            category_name = category.get("name", "Unknown")

            for instrument in category.get("paymentInstruments", []):

                if instrument.get("type") != "TOTAL":
                    continue

                rows.append({
                    "Year": year,
                    "Quarter": quarter,
                    "Category": category_name,
                    "TransactionCount": instrument.get("count", 0),
                    "TransactionAmount": instrument.get("amount", 0)
                })

# export CSV
fieldnames = [
    "Year",
    "Quarter",
    "Category",
    "TransactionCount",
    "TransactionAmount"
]

with output_file.open("w", newline="", encoding="utf-8-sig") as file:

    writer = csv.DictWriter(file, fieldnames=fieldnames)
    writer.writeheader()
    writer.writerows(rows)

print("Extraction completed.")
print(f"Records extracted: {len(rows)}")
print(f"Output file: {output_file}")
print("Categories found:", sorted(set(row["Category"] for row in rows)))
