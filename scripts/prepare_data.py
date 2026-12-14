"""Convert the UCI Online Retail II workbook into the two CSVs the SQL pipeline loads.

Usage (from the project root):
    python scripts/prepare_data.py

Expects data/online_retail_II.xlsx (download from
https://archive.ics.uci.edu/dataset/502/online+retail+ii and unzip into data/).
Writes data/retail_2009_2010.csv and data/retail_2010_2011.csv.
"""

from pathlib import Path

import pandas as pd

DATA_DIR = Path(__file__).resolve().parent.parent / "data"
WORKBOOK = DATA_DIR / "online_retail_II.xlsx"

# Workbook sheet name -> output CSV name
SHEETS = {
    "Year 2009-2010": "retail_2009_2010.csv",
    "Year 2010-2011": "retail_2010_2011.csv",
}


def main() -> None:
    if not WORKBOOK.exists():
        raise SystemExit(
            f"Missing {WORKBOOK}. Download the dataset from UCI and put "
            "online_retail_II.xlsx in the data/ folder."
        )

    for sheet, csv_name in SHEETS.items():
        print(f"Reading sheet '{sheet}' (this takes a minute)...")
        df = pd.read_excel(WORKBOOK, sheet_name=sheet, dtype={"Invoice": str, "StockCode": str})

        # Excel stores Customer ID as a float (13085.0); PostgreSQL expects an integer
        df["Customer ID"] = df["Customer ID"].astype("Int64")

        out = DATA_DIR / csv_name
        # ISO timestamps load into PostgreSQL regardless of the server's date settings
        df.to_csv(out, index=False, date_format="%Y-%m-%d %H:%M:%S")
        print(f"  wrote {out.name}: {len(df):,} rows")


if __name__ == "__main__":
    main()