"""Check warehouse row counts and sales totals against the project criteria."""

import sys
from decimal import Decimal
from pathlib import Path

import duckdb

sys.stdout.reconfigure(encoding="utf-8")

ROOT = Path(__file__).resolve().parent.parent
DB_PATH = ROOT / "northwind.duckdb"
EXPECTED_ROWS = {
    "dim_customer": 29,
    "dim_employee": 9,
    "dim_product": 45,
    "dim_shipper": 4,
    "dim_date": 1461,
    "fact_sales": 2213,
}
EXPECTED_TOTALS = {
    "current": Decimal("68137.00"),
    "legacy": Decimal("874560.65"),
}
EXPECTED_COMBINED_TOTAL = Decimal("942697.65")
WAREHOUSE_SCHEMA = "main_warehouse"


def rounded_money(value: object) -> Decimal:
    return Decimal(str(value)).quantize(Decimal("0.01"))


def main() -> None:
    con = duckdb.connect(str(DB_PATH), read_only=True)
    failures: list[str] = []
    try:
        for model, expected in EXPECTED_ROWS.items():
            actual = con.execute(
                f"select count(*) from {WAREHOUSE_SCHEMA}.{model}"
            ).fetchone()[0]
            result = "PASS" if actual == expected else "FAIL"
            print(f"{result} {model}: {actual:,} rows (expected {expected:,})")
            if actual != expected:
                failures.append(f"{model} row count is {actual}, expected {expected}")

        source_queries = {
            "current": """
                select sum(
                    cast(quantity as decimal(18, 4))
                    * cast(unit_price as decimal(18, 4))
                    * (1 - cast(discount as decimal(5, 2)))
                )
                from raw.order_details
            """,
            "legacy": """
                select sum(
                    cast(quantity as decimal(18, 4))
                    * cast(unit_price as decimal(18, 4))
                    * (1 - cast(discount as decimal(5, 2)))
                )
                from raw.legacy_order_details
            """,
        }
        for source_system, source_query in source_queries.items():
            source_total = rounded_money(con.execute(source_query).fetchone()[0])
            fact_total = rounded_money(
                con.execute(
                    f"""
                    select sum(net_amount)
                    from {WAREHOUSE_SCHEMA}.fact_sales
                    where source_system = ?
                    """,
                    [source_system],
                ).fetchone()[0]
            )
            expected_total = EXPECTED_TOTALS[source_system]
            result = (
                "PASS"
                if source_total == fact_total == expected_total
                else "FAIL"
            )
            print(
                f"{result} {source_system} net sales: "
                f"source {source_total:.2f}, fact {fact_total:.2f}, "
                f"expected {expected_total:.2f}"
            )
            if source_total != fact_total or fact_total != expected_total:
                failures.append(
                    f"{source_system} net sales do not match "
                    f"(source {source_total}, fact {fact_total}, "
                    f"expected {expected_total})"
                )

        combined_total = rounded_money(
            con.execute(
                f"select sum(net_amount) from {WAREHOUSE_SCHEMA}.fact_sales"
            ).fetchone()[0]
        )
        result = "PASS" if combined_total == EXPECTED_COMBINED_TOTAL else "FAIL"
        print(
            f"{result} combined net sales: {combined_total:.2f} "
            f"(expected {EXPECTED_COMBINED_TOTAL:.2f})"
        )
        if combined_total != EXPECTED_COMBINED_TOTAL:
            failures.append(
                f"combined net sales are {combined_total}, "
                f"expected {EXPECTED_COMBINED_TOTAL}"
            )
    finally:
        con.close()

    if failures:
        raise SystemExit("\n".join(failures))
    print("Warehouse checks passed.")


if __name__ == "__main__":
    main()
"""ตรวจคลังข้อมูลหลังรัน dbt: จำนวนแถว คีย์ที่ต้องไม่ซ้ำ และยอดขายในคลังเทียบกับต้นทาง

Usage:
    python scripts/check_warehouse.py
"""

import sys
from pathlib import Path
from typing import Any

import duckdb

ROOT = Path(__file__).resolve().parent.parent
DB_PATH = ROOT / "northwind.duckdb"

# คีย์ที่ต้องไม่ซ้ำและไม่ว่าง (ดูเกณฑ์ทั้งหมดใน CRITERIA.md)
UNIQUE_KEYS: list[tuple[str, str]] = [
    ("main_staging.stg_customers", "customer_id"),
    ("main_staging.stg_employees", "employee_id"),
    ("main_staging.stg_suppliers", "supplier_id"),
    ("main_staging.stg_products", "product_id"),
    ("main_staging.stg_shippers", "shipper_id"),
    ("main_staging.stg_orders", "order_id"),
    ("main_staging.stg_order_details", "order_detail_id"),
    ("main_staging.stg_legacy_orders", "order_id"),
    ("main_staging.stg_legacy_order_details", "order_detail_id"),
    ("main_warehouse.dim_customer", "customer_key"),
    ("main_warehouse.dim_customer", "customer_id"),
    ("main_warehouse.dim_employee", "employee_key"),
    ("main_warehouse.dim_employee", "employee_id"),
    ("main_warehouse.dim_product", "product_key"),
    ("main_warehouse.dim_product", "product_id"),
    ("main_warehouse.dim_shipper", "shipper_key"),
    ("main_warehouse.dim_date", "date_key"),
]

# จำนวนแถวที่ควรได้เมื่อทำครบทุกขั้น
EXPECTED_COUNTS: dict[str, int] = {
    "main_staging.stg_customers": 29,
    "main_warehouse.dim_customer": 29,
    "main_warehouse.dim_employee": 9,
    "main_warehouse.dim_product": 45,
    "main_warehouse.dim_shipper": 4,
    "main_warehouse.dim_date": 1461,
    "main_warehouse.fact_sales": 2213,
}

FACT_FOREIGN_KEYS: list[str] = [
    "order_date_key",
    "customer_key",
    "employee_key",
    "product_key",
    "shipper_key",
]


def scalar(con: duckdb.DuckDBPyConnection, sql: str) -> Any:
    """รัน SQL และคืนค่าผลลัพธ์จากแถวแรก คอลัมน์แรก"""
    row = con.execute(sql).fetchone()
    return row[0] if row is not None else None


def check_row_counts(con: duckdb.DuckDBPyConnection) -> set[str]:
    """1) ตรวจสอบจำนวนแถวของแต่ละตารางใน schema raw, main_staging และ main_warehouse"""
    print("1) จำนวนแถวของแต่ละตาราง")
    tables = con.execute(
        """
        SELECT table_schema, table_name, table_type
        FROM information_schema.tables
        WHERE table_schema IN ('raw', 'main_staging', 'main_warehouse')
        ORDER BY
            CASE table_schema
                WHEN 'raw' THEN 1
                WHEN 'main_staging' THEN 2
                ELSE 3
            END,
            table_name
        """
    ).fetchall()

    found: set[str] = set()
    for schema, name, table_type in tables:
        full_name = f"{schema}.{name}"
        found.add(full_name)

        count = scalar(con, f"SELECT COUNT(*) FROM {full_name}")
        mark = ""
        if full_name in EXPECTED_COUNTS:
            expected = EXPECTED_COUNTS[full_name]
            mark = "ตรง" if count == expected else f"ไม่ตรง (ควรได้ {expected:,})"

        kind = "view" if table_type == "VIEW" else "table"
        print(f"  {full_name:<34} {kind:<6} {count:>6,}  {mark}")

    return found


def check_unique_keys(con: duckdb.DuckDBPyConnection, found_tables: set[str]) -> None:
    """2) ตรวจสอบคีย์ที่ต้องไม่ซ้ำและไม่เป็นค่าว่าง"""
    print("\n2) คีย์ที่ต้องไม่ซ้ำและไม่ว่าง")
    for table, col in UNIQUE_KEYS:
        if table not in found_tables:
            continue

        target = f"{table}.{col}"
        cols = [row[0] for row in con.execute(f"DESCRIBE {table}").fetchall()]
        if col not in cols:
            print(f"  {target:<50} ยังไม่มีคอลัมน์นี้")
            continue

        dup = scalar(
            con,
            f"SELECT COUNT(*) - COUNT(DISTINCT {col}) FROM {table} WHERE {col} IS NOT NULL",
        )
        nul = scalar(con, f"SELECT COUNT(*) FROM {table} WHERE {col} IS NULL")

        if dup == 0 and nul == 0:
            result = "ผ่าน"
        else:
            result = f"ไม่ผ่าน (ซ้ำ {dup} แถว · ว่าง {nul} แถว)"

        print(f"  {target:<50} {result}")


def check_sales_reconciliation(con: duckdb.DuckDBPyConnection) -> None:
    """3) เทียบยอดขายสุทธิระหว่างตารางต้นทาง (raw) กับตารางคลังข้อมูล (fact_sales)"""
    print("\n3) ยอดขายสุทธิ: ต้นทาง เทียบกับ คลัง")
    formula = "SUM(quantity * unit_price * (1 - discount))"

    src_current = scalar(con, f"SELECT {formula} FROM raw.order_details")
    src_legacy = scalar(con, f"SELECT {formula} FROM raw.legacy_order_details")
    src_total = Decimal(str(src_current)) + Decimal(str(src_legacy))
    dw_total = scalar(con, "SELECT SUM(net_amount) FROM main_warehouse.fact_sales")
    dw_total = Decimal(str(dw_total))

    print(f"  {'raw.order_details':<27}{src_current:>14,.2f}")
    print(f"  {'raw.legacy_order_details':<27}{src_legacy:>14,.2f}")
    print(f"  {'รวม 2 ระบบ':<27}{src_total:>14,.2f}")
    print(f"  {'main_warehouse.fact_sales':<27}{dw_total:>14,.2f}")

    if abs(src_total - dw_total) < Decimal("0.01"):
        print("  ตรงกัน")
    else:
        print("  ไม่ตรงกัน — ตรวจคีย์ซ้ำใน dimension แล้วตรวจ JOIN และสูตรใน fact_sales")


def check_fact_null_keys(con: duckdb.DuckDBPyConnection) -> None:
    """4) ตรวจสอบค่าว่างของ Foreign Keys ใน fact_sales"""
    print("\n4) คีย์ใน fact_sales ที่ว่าง (ควรเป็น 0 ทุกคอลัมน์)")
    for key in FACT_FOREIGN_KEYS:
        null_count = scalar(
            con, f"SELECT COUNT(*) FROM main_warehouse.fact_sales WHERE {key} IS NULL"
        )
        print(f"  {key:<20} {null_count}")


def main() -> None:
    # ให้พิมพ์ภาษาไทยได้บน Windows ทุกรุ่น
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")

    if not DB_PATH.exists():
        print(f"ไม่พบไฟล์ฐานข้อมูล: {DB_PATH}")
        sys.exit(1)

    with duckdb.connect(str(DB_PATH), read_only=True) as con:
        found_tables = check_row_counts(con)
        check_unique_keys(con, found_tables)

        missing = [t for t in EXPECTED_COUNTS if t not in found_tables]
        if missing:
            print("\nยังไม่มีตาราง: " + ", ".join(sorted(missing)))
            return

        check_sales_reconciliation(con)
        check_fact_null_keys(con)


if __name__ == "__main__":
    main()