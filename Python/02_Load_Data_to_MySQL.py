import pandas as pd
from sqlalchemy import create_engine
from getpass import getpass
from pathlib import Path

# ============================================================
# BHARATCART - LOAD CLEANED DATA INTO MYSQL
# ============================================================

print("=" * 70)
print("BHARATCART - LOADING DATA INTO MYSQL")
print("=" * 70)

# ------------------------------------------------------------
# 1. PROJECT PATH
# ------------------------------------------------------------

# This file is inside:
# BharatCart_Data_Analytics/Python/
#
# Therefore:
# parent.parent = BharatCart_Data_Analytics/

PROJECT_ROOT = Path(__file__).resolve().parent.parent

DATA_FOLDER = PROJECT_ROOT / "Data" / "processed"

print(f"\nProject folder:")
print(PROJECT_ROOT)

print(f"\nProcessed data folder:")
print(DATA_FOLDER)


# ------------------------------------------------------------
# 2. MYSQL CONNECTION DETAILS
# ------------------------------------------------------------

USERNAME = "root"

PASSWORD = getpass("Enter your MySQL password: ")

DATABASE = "bharatcart"

HOST = "localhost"


# ------------------------------------------------------------
# 3. CREATE MYSQL CONNECTION
# ------------------------------------------------------------

print("\nConnecting to MySQL...")

try:

    engine = create_engine(
    f"mysql+mysqlconnector://{USERNAME}:{PASSWORD}@{HOST}/{DATABASE}?charset=utf8"
)

    # Test connection
    with engine.connect() as connection:
        print("✓ MySQL connection successful!")

except Exception as e:

    print("\n❌ MySQL connection failed!")
    print("Error:", e)

    raise SystemExit


# ------------------------------------------------------------
# 4. FILES TO LOAD
# ------------------------------------------------------------

files = {

    "customers_clean.csv": "customers",

    "orders_clean.csv": "orders",

    "order_items_clean.csv": "order_items",

    "products_clean.csv": "products",

    "payments_clean.csv": "payments",

    "reviews_clean.csv": "reviews",

    "shipments_clean.csv": "shipments",

    "returns_clean.csv": "returns",

    "marketing_clean.csv": "marketing"

}


# ------------------------------------------------------------
# 5. CHECK PROCESSED FOLDER
# ------------------------------------------------------------

if not DATA_FOLDER.exists():

    print("\n❌ Processed data folder not found!")

    print(f"Expected location:")
    print(DATA_FOLDER)

    raise SystemExit


# ------------------------------------------------------------
# 6. LOAD DATA INTO MYSQL
# ------------------------------------------------------------

print("\n")
print("=" * 70)
print("STARTING DATA LOADING")
print("=" * 70)


successful_tables = 0


for file_name, table_name in files.items():

    print("\n" + "-" * 70)

    print(f"Loading file : {file_name}")
    print(f"MySQL table  : {table_name}")

    file_path = DATA_FOLDER / file_name


    # --------------------------------------------------------
    # Check if file exists
    # --------------------------------------------------------

    if not file_path.exists():

        print(f"❌ File not found:")
        print(file_path)

        continue


    try:

        # ----------------------------------------------------
        # Read CSV
        # ----------------------------------------------------

        df = pd.read_csv(file_path)

        print(f"Rows found   : {len(df):,}")
        print(f"Columns      : {len(df.columns)}")


        # ----------------------------------------------------
        # Load into MySQL
        # ----------------------------------------------------

        df.to_sql(

            name=table_name,

            con=engine,

            if_exists="replace",

            index=False,

            chunksize=1000

        )


        print(f"✓ {table_name} loaded successfully!")

        successful_tables += 1


    except Exception as e:

        print(f"❌ Error loading {file_name}")

        print("Error:", e)


# ------------------------------------------------------------
# 7. FINAL RESULT
# ------------------------------------------------------------

print("\n")
print("=" * 70)
print("DATA LOADING COMPLETED")
print("=" * 70)

print(
    f"\nSuccessfully loaded: "
    f"{successful_tables}/{len(files)} tables"
)


if successful_tables == len(files):

    print("\n🎉 ALL BHARATCART DATA LOADED SUCCESSFULLY INTO MYSQL!")

else:

    print("\n⚠️ Some tables were not loaded.")
    print("Check the errors shown above.")


# ------------------------------------------------------------
# 8. CLOSE CONNECTION
# ------------------------------------------------------------

engine.dispose()

print("\nMySQL connection closed.")
print("=" * 70)