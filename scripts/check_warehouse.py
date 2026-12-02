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
