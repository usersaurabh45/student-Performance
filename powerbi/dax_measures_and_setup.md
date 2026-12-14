# Power BI Dashboard Plan & DAX Measures

> **Note:** No `.pbix` file is pre-generated. Follow these step-by-step instructions in **Power BI Desktop** to build the dashboard from the cleaned CSVs or Oracle views.

## 1. Connecting Power BI to the Data

### Option A: Connect via Cleaned CSVs (Fastest for Beginners)
1. Open **Power BI Desktop** -> **Get Data** -> **Text/CSV**.
2. Load `data/cleaned/cleaned_student_summary.csv` and rename the query to `StudentSummary`.
3. Load `data/cleaned/cleaned_student_marks.csv` and rename the query to `StudentMarks`.
4. In **Transform Data (Power Query)**:
   - Confirm `marks` is `Decimal Number` (blank/absent cells become `null`—do **not** replace `null` with `0`).
   - Confirm `avg_marks`, `attendance_pct` are `Decimal Number`.
   - Confirm `attended_classes`, `total_classes`, `merit_rank` are `Whole Number`.
5. In **Model View**:
   - Create a **1-to-Many (`1:*`)** single-direction relationship from `StudentSummary[student_id]` (`1`) to `StudentMarks[student_id]` (`*`).

### Option B: Connect via Oracle Database
1. **Get Data** -> **Database** -> **Oracle database**.
2. Enter your server/service name (e.g., `localhost:1521/XEPDB1`) and credentials.
3. Import `VW_STUDENT_PERFORMANCE` (rename to `StudentSummary`), `STUDENT_MARKS` (rename to `StudentMarks`), and `SUBJECTS`.
4. Link `StudentSummary[STUDENT_ID]` -> `StudentMarks[STUDENT_ID]` (`1:*`) and `SUBJECTS[SUBJECT_CODE]` -> `StudentMarks[SUBJECT_CODE]` (`1:*`).

---

## 2. DAX Measures (Create in a `_Measures` Table)

```dax
Total Students = COUNTROWS(StudentSummary)

Passed Students =
CALCULATE(
    COUNTROWS(StudentSummary),
    StudentSummary[final_result] = "PASS"
)

Class Pass Rate (%) =
DIVIDE([Passed Students], [Total Students], 0)

Student Average Marks =
AVERAGE(StudentSummary[avg_marks])

Subject Average Marks =
AVERAGE(StudentMarks[marks])

Attendance Rate (%) =
DIVIDE(
    SUM(StudentSummary[attended_classes]),
    SUM(StudentSummary[total_classes]),
    0
)

Low Attendance Students =
CALCULATE(
    COUNTROWS(StudentSummary),
    StudentSummary[attendance_pct] < 75
)

Topper Score =
CALCULATE(
    MAX(StudentSummary[avg_marks]),
    StudentSummary[final_result] = "PASS"
)

Topper Names =
VAR TopScore = [Topper Score]
RETURN
CONCATENATEX(
    FILTER(
        StudentSummary,
        StudentSummary[final_result] = "PASS"
            && StudentSummary[avg_marks] = TopScore
    ),
    StudentSummary[student_name],
    ", "
)

Student Merit Rank =
IF(
    SELECTEDVALUE(StudentSummary[final_result]) = "PASS",
    RANKX(
        FILTER(ALLSELECTED(StudentSummary), StudentSummary[final_result] = "PASS"),
        CALCULATE(MAX(StudentSummary[avg_marks])),
        ,
        DESC,
        Skip
    ),
    BLANK()
)
```

> Format `Class Pass Rate (%)` and `Attendance Rate (%)` as **Percentage** (`0.00%`). Format `Student Average Marks` and `Subject Average Marks` as **Decimal** with 2 decimal places.

---

## 3. Suggested Dashboard Pages & Visuals

### Page 1: Class Overview (Executive Summary)
- **KPI Cards (Top Row):** `Total Students` (20), `Class Pass Rate (%)` (65.00%), `Student Average Marks` (72.20), `Attendance Rate (%)` (82.25%), `Low Attendance Students` (3), `Topper Names` (Aarav Sharma, Aditya Rao — 92.00).
- **Slicers:** `class_section` (`CS-A`, `CS-B`), `final_result` (`PASS`, `FAIL`), `grade`.
- **Visual 1 (Clustered Column Chart):** `Class Pass Rate (%)` and `Student Average Marks` by `class_section`.
- **Visual 2 (Donut / Bar Chart):** Student count by `grade` (`A+`, `A`, `B`, `C`, `D`, `E`, `F`, `I`).
- **Visual 3 (Clustered Bar Chart):** `Subject Average Marks` by `subject_code` (`MATH`, `DBMS`, `PROG`).
- **Visual 4 (Scatter Plot):** X-axis = `attendance_pct`, Y-axis = `avg_marks`, Details = `student_name`, Legend = `final_result` (shows the 75% attendance cutoff line clearly).

### Page 2: Attendance & At-Risk Students
- **KPI Cards:** `Attendance Rate (%)`, `Low Attendance Students` (3), `Incomplete / Absent Marks` (3).
- **Table Visual (Low-Attendance Watchlist):** Filtered to `attendance_pct < 75`, showing `student_id`, `student_name`, `class_section`, `attended_classes`, `total_classes`, `attendance_pct`, `avg_marks`, `final_result`.
- **Table Visual (Academic Risk / Incomplete):** Filtered to `final_result = "FAIL"`, showing `student_id`, `student_name`, `grade`, `result_remark`.

### Page 3: Student Drill-Down & Subject Detail
- **Drill-Through Setup:** Set `student_id` as a drill-through field on Page 3 so right-clicking any student on Page 1 or Page 2 opens their individual profile.
- **Visuals:** Student KPI cards (`avg_marks`, `attendance_pct`, `grade`, `final_result`, `merit_rank`) + Bar Chart of `MATH`, `DBMS`, `PROG` marks (`StudentMarks[subject_code]` vs `StudentMarks[marks]`).
