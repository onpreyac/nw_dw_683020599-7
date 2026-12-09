"""
ตรวจคลังข้อมูลหลังรัน dbt: จำนวนแถว คีย์ที่ต้องไม่ซ้ำ และยอดขายในคลังเทียบกับต้นทาง

    python scripts/check_warehouse.py
"""
import sys
from pathlib import Path

import duckdb

# ให้พิมพ์ภาษาไทยได้บน Windows ทุกรุ่น
sys.stdout.reconfigure(encoding="utf-8")

ROOT = Path(__file__).resolve().parent.parent
DB_PATH = ROOT / "northwind_dw.duckdb"

# คีย์ที่ต้องไม่ซ้ำและไม่ว่าง (ดูเกณฑ์ทั้งหมดใน CRITERIA.md)
UNIQUE_KEYS = [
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
EXPECTED = {
    "staging.stg_customers": 29,
    "warehouse.dim_customer": 29,
    "warehouse.dim_employee": 9,
    "warehouse.dim_product": 45,
    "warehouse.dim_shipper": 4,
    "warehouse.dim_date": 1461,
    "warehouse.fact_sales": 2213,
}


def scalar(con, sql):
    return con.execute(sql).fetchall()[0][0]


def main() -> None:
    con = duckdb.connect(str(DB_PATH), read_only=True)

    schemas = {
        row[0]
        for row in con.execute("SELECT schema_name FROM information_schema.schemata").fetchall()
    }
    schema_map = {}
    for logical_schema in ("raw", "staging", "warehouse"):
        if logical_schema in schemas:
            schema_map[logical_schema] = logical_schema
            continue
        matches = [schema for schema in schemas if schema.endswith(f"_{logical_schema}")]
        if len(matches) > 1:
            raise RuntimeError(f"พบ schema ของ {logical_schema} มากกว่าหนึ่งชื่อ: {matches}")
        if matches:
            schema_map[logical_schema] = matches[0]

    def physical_table(table: str) -> str:
        logical_schema, name = table.split(".", 1)
        schema = schema_map[logical_schema]
        return f'"{schema}"."{name}"'

    print("1) จำนวนแถวของแต่ละตาราง")
    all_tables = con.execute(
        """
        SELECT table_schema, table_name, table_type
        FROM information_schema.tables
        ORDER BY table_schema, table_name
        """
    ).fetchall()
    schema_aliases = {physical: logical for logical, physical in schema_map.items()}
    tables = [row for row in all_tables if row[0] in schema_aliases]
    found = set()
    for schema, name, kind in tables:
        logical_schema = schema_aliases[schema]
        full = f"{logical_schema}.{name}"
        found.add(full)
        n = scalar(con, f"SELECT COUNT(*) FROM {physical_table(full)}")
        mark = ""
        if full in EXPECTED:
            mark = "ตรง" if n == EXPECTED[full] else f"ไม่ตรง (ควรได้ {EXPECTED[full]:,})"
        kind = "view" if kind == "VIEW" else "table"
        print(f"  {full:<34} {kind:<6} {n:>6,}  {mark}")

    print("\n2) คีย์ที่ต้องไม่ซ้ำและไม่ว่าง")
    for table, col in UNIQUE_KEYS:
        schema, table_name = table.split(".", 1)
        logical_schema = schema_aliases.get(schema, schema)
        logical_table = f"{logical_schema}.{table_name}"
        if logical_table not in found:
            continue
        display_name = f"{schema_map[logical_schema]}.{table_name}.{col}"
        physical = physical_table(logical_table)
        cols = [r[0] for r in con.execute(f"DESCRIBE {physical}").fetchall()]
        if col not in cols:
            print(f"  {display_name:<50} ยังไม่มีคอลัมน์นี้")
            continue
        dup = scalar(con, f"SELECT COUNT(*) - COUNT(DISTINCT {col}) FROM {physical} WHERE {col} IS NOT NULL")
        nul = scalar(con, f"SELECT COUNT(*) FROM {physical} WHERE {col} IS NULL")
        result = "ผ่าน" if dup == 0 and nul == 0 else f"ไม่ผ่าน (ซ้ำ {dup} แถว · ว่าง {nul} แถว)"
        print(f"  {display_name:<50} {result}")

    missing = [t for t in EXPECTED if t not in found]
    if missing:
        print("\nยังไม่มีตาราง: " + ", ".join(sorted(missing)))
        con.close()
        return

    print("\n3) ยอดขายสุทธิ: ต้นทาง เทียบกับ คลัง")
    formula = "SUM(quantity * unit_price * (1 - discount))"
    src_current = scalar(con, f"SELECT {formula} FROM {physical_table('raw.order_details')}")
    src_legacy = scalar(con, f"SELECT {formula} FROM {physical_table('raw.legacy_order_details')}")
    src = src_current + src_legacy
    dw = scalar(con, f"SELECT SUM(net_amount) FROM {physical_table('warehouse.fact_sales')}")
    print(f"  raw.order_details          {src_current:>14,.2f}")
    print(f"  raw.legacy_order_details   {src_legacy:>14,.2f}")
    print(f"  รวม 2 ระบบ                  {src:>14,.2f}")
    print(f"  warehouse.fact_sales       {dw:>14,.2f}")
    print("  " + ("ตรงกัน" if abs(src - dw) < 0.01 else "ไม่ตรงกัน — ตรวจคีย์ซ้ำใน dimension แล้วตรวจ JOIN และสูตรใน fact_sales"))

    print("\n4) คีย์ใน fact_sales ที่ว่าง (ควรเป็น 0 ทุกคอลัมน์)")
    keys = ["order_date_key", "customer_key", "employee_key", "product_key", "shipper_key"]
    for k in keys:
        n = scalar(con, f"SELECT COUNT(*) FROM {physical_table('warehouse.fact_sales')} WHERE {k} IS NULL")
        print(f"  {k:<20} {n}")

    con.close()


if __name__ == "__main__":
    main()
