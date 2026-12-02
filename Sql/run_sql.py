"""Run a .sql file statement by statement against MySQL and print row previews.
Credentials come from environment variables (never hard-coded):
  MYSQL_USER (default root), MYSQL_PASSWORD, MYSQL_HOST (default localhost), MYSQL_DB (default bharatcart)
Usage: python Sql/run_sql.py Sql/01_Data_Validation.sql [max_rows]"""
import os, re, sys
import pandas as pd
from sqlalchemy import create_engine, text

def get_engine():
    pw = os.environ.get("MYSQL_PASSWORD", "")
    url = "mysql+pymysql://{u}:{p}@{h}/{d}?charset=utf8".format(
        u=os.environ.get("MYSQL_USER", "root"), p=pw,
        h=os.environ.get("MYSQL_HOST", "localhost"), d=os.environ.get("MYSQL_DB", "bharatcart"))
    return create_engine(url)

def split_statements(sql):
    lines = [l for l in sql.splitlines() if not l.strip().startswith("--")]
    return [s.strip() for s in "\n".join(lines).split(";") if s.strip()]

if __name__ == "__main__":
    path, max_rows = sys.argv[1], int(sys.argv[2]) if len(sys.argv) > 2 else 15
    eng, ok, bad = get_engine(), 0, 0
    pd.set_option("display.width", 220); pd.set_option("display.max_columns", 30)
    with eng.connect() as conn:
        for i, stmt in enumerate(split_statements(open(path, encoding="utf-8").read()), 1):
            if stmt.upper().startswith("USE "): continue
            try:
                res = conn.execute(text(stmt))
                if res.returns_rows:
                    df = pd.DataFrame(res.fetchall(), columns=res.keys())
                    print(f"\n[{i}] OK ({len(df)} rows)\n{df.head(max_rows).to_string(index=False)}")
                else:
                    conn.commit(); print(f"\n[{i}] OK (no result set)")
                ok += 1
            except Exception as e:
                bad += 1; print(f"\n[{i}] FAILED: {str(e)[:300]}\n{stmt[:200]}")
    print(f"\n=== {os.path.basename(path)}: {ok} statements OK, {bad} failed ===")
