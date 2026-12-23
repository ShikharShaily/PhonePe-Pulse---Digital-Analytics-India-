
import json
import csv
from pathlib import Path

# The folder containing this Python script
PROJECT = Path(__file__).resolve().parent.parent
DATA = PROJECT / "data"
OUTPUT = PROJECT / "data" / "processed"

OUTPUT.mkdir(exist_ok=True)

def extract_state_transactions():
    rows = []

    # State-level transaction counts and amounts
    root = DATA / "map" / "transaction" / "hover" / "country" / "india"

    if not root.exists():
        raise FileNotFoundError(
            f"PhonePe Pulse state JSON folder was not found: {root}. "
            "Place the source files in data/map/transaction/hover/country/india/<year>/<quarter>.json."
        )

    for file in root.glob("*/*.json"):
        year = int(file.parent.name)
        quarter = int(file.stem)

        try:
            with file.open("r", encoding="utf-8") as f:
                data = json.load(f)

            items = data.get("data", {}).get("hoverDataList", [])

            for item in items:
                metrics = item.get("metric", [])

                for metric in metrics:
                    rows.append({
                        "Year": year,
                        "Quarter": quarter,
                        "State": item.get("name"),
                        "TransactionType": metric.get("type"),
                        "TransactionCount": metric.get("count"),
                        "TransactionAmount": metric.get("amount")
                    })

        except (json.JSONDecodeError, OSError) as error:
            print(f"Could not read {file}: {error}")

    output_file = OUTPUT / "state_transactions.csv"

    with output_file.open("w", newline="", encoding="utf-8-sig") as f:
        columns = [
            "Year", "Quarter", "State", "TransactionType",
            "TransactionCount", "TransactionAmount"
        ]
        writer = csv.DictWriter(f, fieldnames=columns)
        writer.writeheader()
        writer.writerows(rows)

    print(f"Rows extracted: {len(rows):,}")
    print(f"Saved to: {output_file}")

if __name__ == "__main__":
    extract_state_transactions()
