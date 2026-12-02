# Project QA Checklist

Verified in a MariaDB 10.11 test instance loaded from `Data/processed/` with the same pandas loader logic as `02_Load_Data_to_MySQL.py`. `[x]` = verified with evidence, `[ ]` = still to do by you.

- [x] All 9 tables exist (loaded and counted)
- [x] Row counts validated (all 9 match expected exactly)
- [x] No accidental duplicate joins (revenue identical in 3 views, 4 exported datasets and base tables: 1,984,905,302.15)
- [x] Revenue validated and defined (`Revenue_Definition.md`, 5 measures reconciled)
- [x] Dates validated (all within 2023-01-01 to 2025-12-31, all `YYYY-MM-DD`)
- [x] Missing values documented (`Data_Validation_Report.md`, `Data_Cleaning_Report.md`)
- [x] SQL queries execute (106 statements passed; `Documentation/SQL_Run_Log.txt`)
- [ ] **SQL re-run on YOUR MySQL** (tested on MariaDB 10.11; run `SELECT VERSION();` - `11_Advanced_Analysis.sql` needs MySQL 8.0+)
- [x] Python notebooks `03_EDA` and `04_Feature_Engineering` execute end to end
- [x] 15 charts generated in `Documentation/Charts/`
- [x] Power BI datasets prepared (`Data/processed/*_analysis.csv`)
- [x] DAX documented (`PowerBI/DAX_Measures.md`)
- [ ] **DAX validated in Power BI Desktop** (not possible in this environment)
- [ ] **Power BI `.pbix` built** and screenshots added to the README
- [ ] **`01_Data_Inspection.ipynb` / `02_Data_Cleaning.ipynb` restored** (both were 0 bytes in the uploaded copy)
- [x] README completed
- [x] Resume bullets completed (see caution about the dashboard wording)
- [x] Interview questions completed (35)
- [x] No fabricated statistics (every number traced to a query or notebook output)
- [x] No fake internship claims (labelled Independent Data Analytics Project)
- [x] No fake company claims (fictional business, synthetic data stated in README and docs)
- [x] No credentials in any file (environment variables; scanned before zipping)
