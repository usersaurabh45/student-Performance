# Student Performance and Attendance Dashboard

A beginner-friendly end-to-end data analytics project built with **Python**, **Oracle SQL / PL/SQL**, and **Power BI**. It combines student exam marks and class attendance records for 20 students, cleans data-quality errors, calculates grades and pass/fail outcomes using transparent academic rules, and presents class results in an interactive dashboard.

## Project Architecture
1. **Python (`pandas`)**: Cleans raw CSV files, flags duplicates/invalid values, preserves absent marks as `NULL` (not `0`), and exports cleaned CSVs.
2. **Data Abstraction Layer (`services/`)**:
   - `services/models.py`: Typed domain dataclasses (`StudentRecord`, `SubjectMarkRecord`, `DataQualityIssue`, `DashboardKPIs`).
   - `services/repository.py`: Abstract `StudentRepository` (`abc.ABC`) with concrete `CsvStudentRepository` and optional `OracleStudentRepository` implementations.
   - `services/analytics_service.py`: `PerformanceAnalyticsService` encapsulating filtering and KPI calculations independent of storage.
   - `app.py`: Thin Flask presentation layer with JSON API, CSV export, and interactive dashboard.
3. **Oracle SQL & PL/SQL**: Stores normalized student, subject, attendance, and mark tables; runs a PL/SQL stored procedure (`sp_calculate_student_grades`) to assign grades, final results, and merit ranks; exposes KPI views.
4. **Power BI Desktop**: Connects to the cleaned CSVs or Oracle views, defines DAX KPIs, and visualizes class pass rates, toppers, subject averages, and low-attendance alerts.

## Folder Structure
```text
student-performance-attendance-dashboard/
├── README.md
├── requirements.txt
├── app.py
├── services/
│   ├── __init__.py
│   ├── models.py
│   ├── repository.py
│   └── analytics_service.py
├── templates/
│   └── index.html
├── static/
│   ├── style.css
│   └── dashboard.js
├── data/
│   ├── raw/
│   │   ├── raw_students.csv
│   │   ├── raw_marks.csv
│   │   └── raw_attendance.csv
│   └── cleaned/
│       ├── cleaned_student_marks.csv
│       ├── cleaned_student_summary.csv
│       └── data_quality_issues.csv
├── python/
│   ├── __init__.py
│   └── clean_and_merge.py
├── sql/
│   ├── 01_create_tables.sql
│   ├── 02_insert_sample_data.sql
│   ├── 03_assign_grades_procedure.sql
│   ├── 04_views_and_kpi_queries.sql
│   └── 05_verification_tests.sql
├── powerbi/
│   └── dax_measures_and_setup.md
└── docs/
    ├── hand_check_verification.csv
    └── demo_video_outline.md
```

## Key Assumptions & Academic Rules
- **Dataset Size:** 20 students (`S001`–`S020`) across 2 sections (`CS-A`, `CS-B`) and 3 subjects (`MATH`, `DBMS`, `PROG`), each out of 100 marks, with 40 total classes held.
- **Pass Mark:** `40` out of `100` in **every** subject.
- **Attendance Threshold:** `75.0%` minimum (`attended_classes / total_classes * 100 >= 75`).
- **Absent / Missing / Invalid Marks:** Recorded as `NULL` (never replaced with `0`). Average marks are computed over attempted valid subjects only, while the overall grade is set to `I` (Incomplete) and `final_result` is `FAIL`.
- **Grading Scale:**
  - `I`: Absent, missing, or invalid mark removed
  - `F`: Any valid subject mark `< 40`
  - `A+`: `90.00 – 100.00`
  - `A`: `80.00 – 89.99`
  - `B`: `70.00 – 79.99`
  - `C`: `60.00 – 69.99`
  - `D`: `50.00 – 59.99`
  - `E`: `40.00 – 49.99`
- **Pass Criteria:** All 3 subjects attempted + every subject `>= 40` + attendance `>= 75.0%`.

## How to Run the Project

### Step 1: Python Data Cleaning
**Prerequisites:** Python 3.9+ and `pandas` (`pip install -r requirements.txt`).
```bash
python python/clean_and_merge.py
```
Outputs are written to `data/cleaned/`.

### Step 1B: Run the Flask Web Dashboard (Website)
```bash
pip install -r requirements.txt
python app.py
```
Then open `http://127.0.0.1:5000` in your browser to view the interactive dashboard, filter by section/grade/result, inspect student drill-downs, and re-run the Python cleaning pipeline from the UI.

### Step 2: Oracle SQL & PL/SQL
**Prerequisites:** Oracle Database (e.g., Oracle 19c / 21c XE / 23ai Free) with SQL*Plus or Oracle SQL Developer.
Run the scripts in order:
1. `@sql/01_create_tables.sql`
2. `@sql/02_insert_sample_data.sql`
3. `@sql/03_assign_grades_procedure.sql`
4. `@sql/04_views_and_kpi_queries.sql`
5. `@sql/05_verification_tests.sql`

### Step 3: Power BI Dashboard
Follow `powerbi/dax_measures_and_setup.md` in **Power BI Desktop** to import `data/cleaned/` (or Oracle views), add the DAX measures, and build the 3 dashboard pages.

## Expected Verification Totals
- **Total Students:** 20 (`CS-A`: 10, `CS-B`: 10)
- **Class Pass Rate:** `65.00%` (13 PASS, 7 FAIL)
- **Student Average Marks:** `72.20` (`Subject Mark Average`: `72.14`)
- **Overall Attendance Rate:** `82.25%`
- **Low-Attendance Students (`< 75%`):** 3 (`S006`, `S015`, `S020`)
- **Toppers (Rank 1 Tied):** `S001` (Aarav Sharma) and `S011` (Aditya Rao) with `92.00` average marks
