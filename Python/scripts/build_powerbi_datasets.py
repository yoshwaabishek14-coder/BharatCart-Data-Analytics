"""Export validated analytical datasets from MySQL views to Data/processed/ for Power BI.
Credentials are read from environment variables - nothing is hard-coded:
    MYSQL_USER (default root) | MYSQL_PASSWORD | MYSQL_HOST (default localhost) | MYSQL_DB (default bharatcart)
Run SQL/12_Create_Views.sql first. Usage:  python Python/scripts/build_powerbi_datasets.py"""
import os
from pathlib import Path
import pandas as pd
from sqlalchemy import create_engine

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "Data" / "processed"
url = "mysql+pymysql://{u}:{p}@{h}/{d}?charset=utf8".format(
    u=os.environ.get("MYSQL_USER", "root"), p=os.environ.get("MYSQL_PASSWORD", ""),
    h=os.environ.get("MYSQL_HOST", "localhost"), d=os.environ.get("MYSQL_DB", "bharatcart"))
eng = create_engine(url)

datasets = {
    "sales_items_analysis.csv": "SELECT * FROM vw_sales_items",
    "order_analysis.csv": "SELECT * FROM vw_order_analysis",
    "customer_analysis.csv": "SELECT * FROM vw_customer_analysis",
    "product_analysis.csv": """
        SELECT p.product_id, p.product_name, p.category, p.subcategory, TRIM(TRAILING ',' FROM p.brand) AS brand, p.price, p.cost_price, p.rating_average AS catalogue_rating,
               IFNULL(s.units_sold,0) AS delivered_units, IFNULL(s.delivered_revenue,0) AS delivered_revenue, IFNULL(s.profit,0) AS delivered_profit,
               rv.review_count, rv.avg_review_rating, IFNULL(rt.items_returned,0) AS items_returned, IFNULL(f.items_fulfilled,0) AS items_fulfilled
        FROM products p
        LEFT JOIN (SELECT oi.product_id, SUM(oi.quantity) units_sold, SUM(oi.item_revenue) delivered_revenue, SUM(oi.profit) profit FROM order_items oi JOIN orders o ON o.order_id=oi.order_id WHERE o.order_status='Delivered' GROUP BY oi.product_id) s ON s.product_id=p.product_id
        LEFT JOIN (SELECT product_id, COUNT(*) review_count, AVG(rating) avg_review_rating FROM reviews GROUP BY product_id) rv ON rv.product_id=p.product_id
        LEFT JOIN (SELECT x.product_id, COUNT(*) items_fulfilled FROM (SELECT oi.order_id, oi.product_id FROM order_items oi JOIN orders o ON o.order_id=oi.order_id WHERE o.order_status IN ('Delivered','Returned') GROUP BY oi.order_id, oi.product_id) x GROUP BY x.product_id) f ON f.product_id=p.product_id
        LEFT JOIN (SELECT x.product_id, COUNT(*) items_returned FROM (SELECT oi.order_id, oi.product_id FROM order_items oi JOIN orders o ON o.order_id=oi.order_id WHERE o.order_status IN ('Delivered','Returned') GROUP BY oi.order_id, oi.product_id) x JOIN (SELECT order_id, product_id FROM returns GROUP BY order_id, product_id) r ON r.order_id=x.order_id AND r.product_id=x.product_id GROUP BY x.product_id) rt ON rt.product_id=p.product_id""",
    "regional_analysis.csv": """
        SELECT r.state, r.delivered_orders, r.delivered_revenue, IFNULL(c.customers_in_state, 0) AS customers_in_state
        FROM (SELECT o.delivery_state AS state, COUNT(DISTINCT o.order_id) AS delivered_orders, ROUND(SUM(oi.item_revenue), 2) AS delivered_revenue
              FROM orders o JOIN order_items oi ON oi.order_id = o.order_id WHERE o.order_status = 'Delivered' GROUP BY o.delivery_state) r
        LEFT JOIN (SELECT state, COUNT(*) AS customers_in_state FROM customers GROUP BY state) c ON c.state = r.state""",
}
for name, q in datasets.items():
    df = pd.read_sql(q, eng)
    df.to_csv(OUT / name, index=False)
    print(f"{name:28s} rows={len(df):>8,} cols={df.shape[1]}")
chk = pd.read_csv(OUT / "order_analysis.csv")["delivered_revenue"].sum()
chk2 = pd.read_csv(OUT / "sales_items_analysis.csv")["delivered_revenue"].sum()
chk3 = pd.read_csv(OUT / "product_analysis.csv")["delivered_revenue"].sum()
print(f"Revenue check  order_analysis={chk:,.2f}  sales_items={chk2:,.2f}  product_analysis={chk3:,.2f}")
assert abs(chk - chk2) < 1 and abs(chk - chk3) < 1, "Revenue mismatch after export!"
print("OK: revenue identical across exported datasets")
