import os
from pathlib import Path

import pandas as pd
from dotenv import load_dotenv
from sqlalchemy import create_engine, text

load_dotenv()
URL = (f"postgresql+psycopg://{os.environ['PG_USER']}:{os.environ['PG_PASSWORD']}"
       f"@{os.environ['PG_HOST']}:{os.environ['PG_PORT']}/{os.environ['PG_DB']}")
RAW_DIR = Path("data/raw")


def table_name(csv: Path) -> str:
    # olist_orders_dataset.csv -> orders
    return csv.stem.removeprefix("olist_").removesuffix("_dataset")


def main() -> None:
    engine = create_engine(URL)
    with engine.begin() as conn:
        conn.execute(text("CREATE SCHEMA IF NOT EXISTS raw"))
    for csv in sorted(RAW_DIR.glob("*.csv")):
        df = pd.read_csv(csv, dtype=str, keep_default_na=False)
        df.to_sql(table_name(csv), engine, schema="raw", if_exists="replace",
                  index=False, chunksize=max(1, 60_000 // len(df.columns)), method="multi")
        # PostgreSQL allows at most 65,535 parameters per statement (rows x columns)
        print(f"raw.{table_name(csv)}: {len(df):,} rows")


if __name__ == "__main__":
    main()