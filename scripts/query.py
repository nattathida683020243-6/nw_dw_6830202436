"""
รันคำสั่ง SQL กับคลังข้อมูล แล้วพิมพ์ผลเป็นตาราง

    python scripts/query.py "SELECT * FROM raw.products LIMIT 5"
    python scripts/query.py queries/q1_revenue_by_category_month.sql
"""

import sys
from pathlib import Path

import duckdb

sys.stdout.reconfigure(encoding="utf-8")

ROOT = Path(__file__).resolve().parent.parent
RAW_DB_PATH = ROOT / "northwind.duckdb"
DW_DB_PATH = ROOT / "northwind_dw.duckdb"


def main() -> None:
    if len(sys.argv) != 2:
        sys.exit(__doc__)

    arg = sys.argv[1]
    sql = Path(arg).read_text(encoding="utf-8") if arg.endswith(".sql") else arg
    db_path = RAW_DB_PATH if "raw." in sql.lower() else DW_DB_PATH

    con = duckdb.connect(str(db_path), read_only=True)
    result = con.execute(sql)
    columns = [d[0] for d in result.description]
    rows = result.fetchall()
    con.close()

    cells = [["" if value is None else str(value) for value in row] for row in rows]
    widths = [
        max([len(column)] + [len(row[index]) for row in cells])
        for index, column in enumerate(columns)
    ]
    print("  ".join(column.ljust(width) for column, width in zip(columns, widths)))
    print("  ".join("-" * width for width in widths))
    for row in cells:
        print("  ".join(value.ljust(width) for value, width in zip(row, widths)))
    print(f"({len(rows)} แถว)")


if __name__ == "__main__":
    main()