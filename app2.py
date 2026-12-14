from pathlib import Path

import duckdb
import pandas as pd
import streamlit as st

DB_PATH = Path(__file__).resolve().with_name("northwind.duckdb")
SCHEMA_TO_LAYER = {
    "raw": "raw",
    "main_staging": "staging",
    "main_warehouse": "warehouse",
}
EXPECTED_COUNTS = {"raw": 9, "staging": 9, "warehouse": 6}


def quote_identifier(identifier: str) -> str:
    return '"' + identifier.replace('"', '""') + '"'


st.set_page_config(page_title="Northwind Data Warehouse", layout="wide")
st.markdown(
    '<h1>Hello World: This is my first Streamlit app: '
    '<span style="color: #e84393">Miss Nattathida Pansawat</span> '
    '<span style="color: #e84393">Id: 683020243-6</span></h1>',
    unsafe_allow_html=True,
)

if not DB_PATH.is_file():
    st.error(f"ไม่พบฐานข้อมูล {DB_PATH.name} ในโฟลเดอร์เดียวกับแอป")
    st.stop()

pages = ["1 ตารางในคลัง", "2 ดูข้อมูลในตาราง", "3 สรุปยอดขาย"]
page = st.radio("เมนูหลัก", pages, horizontal=True, label_visibility="collapsed")

schemas = tuple(SCHEMA_TO_LAYER)
placeholders = ", ".join("?" for _ in schemas)
with duckdb.connect(str(DB_PATH), read_only=True) as connection:
    table_rows = connection.execute(
        f"""
        SELECT t.table_schema, t.table_name, t.table_type,
               COUNT(c.column_name) AS column_count
        FROM information_schema.tables AS t
        LEFT JOIN information_schema.columns AS c
          ON c.table_schema = t.table_schema
         AND c.table_name = t.table_name
        WHERE t.table_schema IN ({placeholders})
          AND t.table_type IN ('BASE TABLE', 'VIEW')
        GROUP BY t.table_schema, t.table_name, t.table_type
        ORDER BY
          CASE t.table_schema
            WHEN 'raw' THEN 1
            WHEN 'main_staging' THEN 2
            WHEN 'main_warehouse' THEN 3
          END,
          t.table_name
        """,
        schemas,
    ).fetchall()

    tables = []
    for schema, table_name, table_type, column_count in table_rows:
        tables.append(
            {
                "Schema": schema,
                "Layer": SCHEMA_TO_LAYER[schema],
                "Table": table_name,
                "Type": "View" if table_type == "VIEW" else "Table",
                "Columns": column_count,
            }
        )

    counts = {
        layer: sum(table["Layer"] == layer for table in tables)
        for layer in EXPECTED_COUNTS
    }

    if page == pages[0]:
        st.subheader(f"ตารางทั้งหมด {len(tables)} ตาราง")
        st.markdown(
            f"raw {counts['raw']} • staging {counts['staging']} "
            f"• warehouse {counts['warehouse']}"
        )

        metric_columns = st.columns(3)
        for column, (layer, count) in zip(metric_columns, counts.items()):
            column.metric(layer, count)

        if counts != EXPECTED_COUNTS:
            st.warning(
                "จำนวนตารางไม่ตรงกับที่คาดไว้ "
                "(raw 9, staging 9, warehouse 6)"
            )

        table_details = []
        for table in tables:
            table_reference = (
                f"{quote_identifier(table['Schema'])}."
                f"{quote_identifier(table['Table'])}"
            )
            row_count = connection.execute(
                f"SELECT COUNT(*) FROM {table_reference}"
            ).fetchone()[0]
            table_details.append(
                {
                    "Layer": table["Layer"],
                    "Table": table["Table"],
                    "Type": table["Type"],
                    "Rows": row_count,
                    "Columns": table["Columns"],
                }
            )
        st.dataframe(
            pd.DataFrame(table_details),
            hide_index=True,
            width="stretch",
            height=(len(table_details) + 1) * 35,
            row_height=35,
        )

    elif page == pages[1]:
        st.subheader("ดูข้อมูลในตาราง")
        table_options = {
            f"{table['Layer']} · {table['Table']}": table
            for table in tables
        }
        selected_label = st.selectbox("เลือกตาราง", list(table_options))
        selected_table = table_options[selected_label]
        table_reference = (
            f"{quote_identifier(selected_table['Schema'])}."
            f"{quote_identifier(selected_table['Table'])}"
        )
        limit = st.selectbox(
            "จำนวนแถวที่แสดง", [50, 100, 500, 1000], index=1
        )
        row_count = connection.execute(
            f"SELECT COUNT(*) FROM {table_reference}"
        ).fetchone()[0]
        data = connection.execute(
            f"SELECT * FROM {table_reference} LIMIT ?",
            [limit],
        ).df()
        st.caption(f"แสดง {len(data):,} จาก {row_count:,} แถว")
        st.dataframe(data, hide_index=True, width="stretch")

    else:
        st.subheader("สรุปยอดขาย")
        order_count, line_count, net_sales, average_line_sales = (
            connection.execute(
                """
                SELECT COUNT(DISTINCT order_id),
                       COUNT(*),
                       COALESCE(SUM(net_amount), 0),
                       COALESCE(AVG(net_amount), 0)
                FROM main_warehouse.fact_sales
                """
            ).fetchone()
        )

        sales_metrics = st.columns(4)
        sales_metrics[0].metric("ยอดขายสุทธิ", f"{net_sales:,.2f}")
        sales_metrics[1].metric("คำสั่งซื้อ", f"{order_count:,}")
        sales_metrics[2].metric("รายการขาย", f"{line_count:,}")
        sales_metrics[3].metric(
            "เฉลี่ยต่อรายการ", f"{average_line_sales:,.2f}"
        )

        sales_by_source = connection.execute(
            """
            SELECT source_system,
                   COUNT(DISTINCT order_id) AS orders,
                   COUNT(*) AS line_items,
                   SUM(net_amount) AS net_sales
            FROM main_warehouse.fact_sales
            GROUP BY source_system
            ORDER BY net_sales DESC
            """
        ).df()
        st.markdown("#### ยอดขายแยกตามแหล่งข้อมูล")
        st.bar_chart(sales_by_source, x="source_system", y="net_sales")
        st.dataframe(sales_by_source, hide_index=True, width="stretch")
