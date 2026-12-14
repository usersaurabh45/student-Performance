# Demo Video Outline (3-4 Minutes)

1. **0:00 - 0:30 | Project Introduction & Problem Statement**
   - Introduce yourself and the project title: *Student Performance and Attendance Dashboard*.
   - Explain the problem: marks and attendance are stored in separate messy files, making it hard to spot low-attendance or failing students quickly.
   - Mention the tools used: Python (cleaning), Oracle SQL/PL/SQL (storage & grading logic), and Power BI (interactive dashboard).

2. **0:30 - 1:15 | Raw Data & Python Cleaning Walkthrough**
   - Briefly show `raw_marks.csv` and `raw_attendance.csv` (point out `AB`, blank cells, duplicate rows, and invalid numbers like `108` or `-4`).
   - Run `python python/clean_and_merge.py` and show the console summary and `data_quality_issues.csv`.
   - Explain the key rule: absent marks (`AB`) are stored as `NULL`, never `0`.

3. **1:15 - 2:00 | Oracle SQL & PL/SQL Grading Demo**
   - Show the ER/table structure (`students`, `student_marks`, `student_attendance`, `student_results`).
   - Run `EXEC sp_calculate_student_grades(40, 75);` and query `vw_student_performance` and `vw_class_kpis`.
   - Highlight the tied toppers (`S001` & `S011` at 92.00) and how `S006` fails due to low attendance (70%) despite an 85.00 average.

4. **2:00 - 3:15 | Power BI Dashboard Tour**
   - Walk through Page 1 (KPI cards: 65% Pass Rate, 72.20 Avg Marks, 82.25% Attendance, Toppers).
   - Toggle the `CS-A` / `CS-B` slicer to show pass rate changing from 80% (`CS-A`) to 50% (`CS-B`).
   - Switch to Page 2 to show the Low-Attendance Student List (`S006`, `S015`, `S020`) and drill through to one student on Page 3.

5. **3:15 - 3:45 | Verification & Key Takeaways**
   - Briefly mention that all 20 students were hand-checked against Python, Oracle, and Power BI.
   - Share 2 key insights (e.g., `CS-B` has a 50% pass rate mainly due to attendance and incomplete exams; early attendance alerts could help).
