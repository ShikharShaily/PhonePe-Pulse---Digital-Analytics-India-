# PhonePe Pulse – Digital Payments Analytics (India)

An end-to-end analytics project using the PhonePe Pulse dataset to explore digital payment activity across India. The workflow combines **Python-based JSON extraction and data cleaning, MySQL data validation and analysis, and an interactive Power BI dashboard**.

## Project workflow

1. **Python – extraction and preparation:** extract quarterly state-level and transaction-category data from PhonePe Pulse JSON files, standardise state labels, and check data quality.
2. **MySQL – validation and analysis:** define a relational table with integrity constraints and answer business questions using aggregations, CTEs, and window functions.
3. **Power BI – reporting:** present transaction volume, transaction value, state comparisons, category composition, and quarterly/annual trends in an interactive dashboard.

## Repository contents

```text
PhonePe-Pulse-Analysis/
├── README.md
├── requirements.txt
├── .gitignore
├── powerbi/
│   └── phonepe_pulse_dashboard.pbix
├── scripts/
│   ├── extract_phonepe.py
│   ├── check_data.py
│   └── transaction_categories.py
├── sql/
│   └── phonepe_analysis.sql
└── data/
    └── processed/
        ├── state_transactions.csv
        ├── state_transactions_clean.csv
        └── transaction_categories.csv
```

The repository includes the processed CSV outputs and the scripts used to generate them. **The original PhonePe Pulse JSON source files are not included**; the extraction scripts expect those source files in the folder structure described below.

## Python extraction and data preparation

| Script | Work performed | Output |
|---|---|---|
| `scripts/extract_phonepe.py` | Reads state-level map transaction JSON files, extracts year, quarter, state, transaction type, transaction count, and amount, and handles unreadable or invalid JSON files. | `data/processed/state_transactions.csv` |
| `scripts/check_data.py` | Standardises state names, trims transaction-type labels, checks duplicate `(Year, Quarter, State, TransactionType)` keys, prints summary checks, and saves a cleaned copy while preserving the original. | `data/processed/state_transactions_clean.csv` |
| `scripts/transaction_categories.py` | Reads aggregated transaction JSON files, extracts category totals for payment instruments with type `TOTAL`, and exports year, quarter, category, count, and amount. | `data/processed/transaction_categories.csv` |

### Processed datasets

| Dataset | Records | Fields | Coverage and validation |
|---|---:|---|---|
| `state_transactions.csv` | 1,224 | `Year`, `Quarter`, `State`, `TransactionType`, `TransactionCount`, `TransactionAmount` | 2018–2026; 36 state/UT labels; all four quarters for 2018–2025 and Q1–Q2 for 2026. |
| `state_transactions_clean.csv` | 1,224 | Same as the original state extract | No null values and no duplicate composite keys in the supplied file; state labels and transaction-type text are standardised. |
| `transaction_categories.csv` | 102 | `Year`, `Quarter`, `Category`, `TransactionCount`, `TransactionAmount` | 2018–2026; categories include P2P, Retail, and Utility. |

**Data limitation:** `TransactionAmount` is zero for all rows in the supplied category CSV. Therefore, category comparisons should be interpreted using transaction counts, not transaction value, unless the extraction logic or source data is corrected and revalidated.

## SQL database and analysis

The SQL script `sql/phonepe_analysis.sql` creates the `phonepe_analytics` database and defines the `state_transactions` table. The table includes year, quarter, state, transaction type, transaction count, and transaction amount. It uses a composite primary key on `(Year, Quarter, State, TransactionType)` and check constraints to enforce valid quarter values and non-negative measures.

### Business questions explored

- How do transaction volume and value change year by year?
- How many quarters of data are available for each year?
- How does transaction volume grow or decline quarter over quarter?
- Which states have the highest transaction counts and transaction values?
- Which states have the fastest Q2 and annual transaction growth?
- What share of transaction activity and value comes from each state?
- Which three states rank highest for annual growth in each year?
- Which quarters record the highest activity, and what are the average, highest, and lowest quarterly transaction counts?
- How has transaction activity changed year by year within each state?
- Which states have the highest average transaction value?
- How do transaction types and categories contribute to overall activity?

### SQL techniques

- Database and table creation, primary keys, and `CHECK` constraints.
- Aggregations using `SUM`, `COUNT`, `AVG`, `MIN`, and `MAX`.
- Common table expressions (CTEs) for multi-step analysis.
- `LAG()` for quarter-over-quarter and year-over-year comparisons.
- `ROW_NUMBER()` with `PARTITION BY` to rank state growth.
- Window functions to calculate state contribution percentages.
- `NULLIF()` to protect calculations from division by zero.

**SQL setup note:** The supplied SQL creates and analyses `state_transactions`. Its final category-analysis queries also reference a `transaction_categories` table, but the file does not define or load that table. Create and populate it from `data/processed/transaction_categories.csv` before running those final category queries. Several annual state-growth queries intentionally filter to 2018–2025, while the CSV extracts also include partial 2026 data.

## Power BI dashboard

The Power BI file is `powerbi/phonepe_pulse_dashboard.pbix`. It contains one 1920 × 1080 report page titled **Digital Payments Analytics – INDIA**.

Dashboard components include:

- **KPI cards:** Total Transactions, Total Transaction Value, and Average Transaction Value.
- **India state map:** a custom shape map showing transaction value by state, using India state TopoJSON geometry embedded in the report.
- **Quarterly transaction trends:** a stacked area visual using Year and Quarter Label, with transaction value and transaction count.
- **Category analysis:** a donut chart comparing transaction counts across P2P, Retail, and Utility.
- **State comparison:** a bar chart ranking states by transaction count and a state-level transaction-value table.
- **Annual performance:** a combo chart comparing annual transaction value with YoY Growth.
- **Interactive slicers:** Year, Quarter, State, and Category.

### Data model and DAX

The report model includes `state_transactions`, `state_categories`, `DimState`, and `DimPeriod`. The DAX measures include `Total Transactions`, `Total Transaction Value`, `Average Transaction Value`, and `YoY Growth`.

The report uses a 16:9 canvas, PhonePe-inspired branding, a dark purple theme, and coordinated visual formatting.

## Tools and technologies

- **Python** and the standard library for JSON parsing, extraction, and CSV generation.
- **pandas** for data cleaning and validation.
- **MySQL** for relational table design, data checks, and analytical SQL.
- **Microsoft Power BI** for data modelling, DAX measures, interactive reporting, and dashboard design.
- **TopoJSON** for custom state-level map geometry.
- **AI-assisted development** for support with analytical approaches, troubleshooting, refinement, and documentation. AI is not a live feature embedded in the dashboard.

## Run the Python scripts

Use Python 3. Install the dependency from the repository root:

```bash
pip install -r requirements.txt
```

Place the original PhonePe Pulse JSON files under these paths, retaining the year/quarter folder structure:

```text
data/
├── map/transaction/hover/country/india/<year>/<quarter>.json
└── aggregated/transaction/country/india/<year>/<quarter>.json
```

Then run the scripts from the repository root:

```bash
python scripts/extract_phonepe.py
python scripts/check_data.py
python scripts/transaction_categories.py
```

The scripts write their CSV outputs to `data/processed/`. The processed CSVs are already included in this repository, so the JSON source files are only needed to reproduce the extraction.

## Explore the Power BI report

Open `powerbi/phonepe_pulse_dashboard.pbix` in Microsoft Power BI Desktop and use the Year, Quarter, State, and Category slicers to explore the report.

## Notes

- The category extraction script uses a project-relative path, so it does not depend on a particular Windows username or drive.
- The SQL file does not currently contain a `CREATE TABLE` or import statement for `transaction_categories`; that table must be created and populated separately before the final category queries can run.
- The supplied category CSV has zero values in `TransactionAmount`; interpret its category analysis by transaction count.

## Project objective

Build a practical analytics workflow—from raw JSON extraction to cleaned datasets, SQL-based business analysis, and an interactive Power BI report—to demonstrate how digital payment activity can be prepared, analysed, and communicated through data.
