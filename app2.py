from pathlib import Path

import duckdb
import streamlit as st


st.set_page_config(page_title="Northwind", layout="wide")

st.title("Hello World This is my first Streamlit app :Blue[อรปรีญา เฉิดไธสง] ID 683020599-7")
st.header("คลังข้อมูล Northwind")

DB_PATH = Path(__file__).resolve().parent / "northwind_dw.duckdb"


def quote_identifier(identifier: str) -> str:
    return '"' + identifier.replace('"', '""') + '"'


if not DB_PATH.is_file():
    st.error(f"ไม่พบไฟล์ฐานข้อมูล: {DB_PATH}")
    st.stop()

con = duckdb.connect(str(DB_PATH), read_only=True)
try:
    tables = con.execute(
        """
        SELECT
            t.table_schema AS db_schema,
            t.table_name AS table_name,
            t.table_type AS table_type,
            COUNT(c.column_name) AS column_count
        FROM information_schema.tables AS t
        LEFT JOIN information_schema.columns AS c
            ON c.table_catalog = t.table_catalog
            AND c.table_schema = t.table_schema
            AND c.table_name = t.table_name
        WHERE t.table_schema NOT IN ('information_schema', 'pg_catalog')
        GROUP BY t.table_schema, t.table_name, t.table_type
        """
    ).df()

    if tables.empty:
        st.warning("ยังไม่พบตารางในฐานข้อมูล")
        st.stop()

    tables["rows"] = [
        con.execute(
            f"SELECT COUNT(*) FROM {quote_identifier(schema)}.{quote_identifier(table)}"
        ).fetchone()[0]
        for schema, table in zip(tables["db_schema"], tables["table_name"])
    ]
finally:
    con.close()

tables["schema"] = tables["db_schema"].str.removeprefix("main_")
schema_order = {"raw": 0, "staging": 1, "warehouse": 2}
tables["_schema_order"] = tables["schema"].map(schema_order).fillna(len(schema_order))
tables = tables.sort_values(["_schema_order", "table_name"])

st.subheader("ตารางในคลังข้อมูล")

summary = tables.groupby("schema").size()
schema_columns = st.columns(len(summary))
for column, (name, count) in zip(schema_columns, summary.items()):
    column.caption(f"schema {name}")
    column.markdown(f"### {count} ตาราง")

display_tables = tables[["schema", "table_name", "table_type", "rows", "column_count"]].rename(
    columns={
        "table_name": "table",
        "table_type": "type",
        "column_count": "columns",
    }
)
st.dataframe(
    display_tables,
    height=(len(display_tables) + 2) * 40 + 140,
    row_height=40,
    use_container_width=True,
    hide_index=True,
)
