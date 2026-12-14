-- =============================================================================
-- 04_views_and_kpi_queries.sql
-- Purpose : Reusable Oracle views and KPI queries for reporting & Power BI
-- =============================================================================

-- 1. Combined Student Performance View (1 row per student)
CREATE OR REPLACE VIEW vw_student_performance AS
SELECT
    s.student_id,
    s.student_name,
    s.class_section,
    s.gender,
    a.attended_classes,
    a.total_classes,
    r.attendance_pct,
    CASE WHEN r.attendance_pct < 75 THEN 'LOW' ELSE 'OK' END AS attendance_status,
    r.attempted_subjects,
    r.absent_or_missing_count,
    r.total_marks,
    r.avg_marks,
    r.min_mark,
    r.grade,
    r.final_result,
    r.result_remark,
    r.merit_rank
FROM students s
JOIN student_attendance a ON s.student_id = a.student_id
JOIN student_results r    ON s.student_id = r.student_id;

-- 2. Low-Attendance Student List (< 75%)
CREATE OR REPLACE VIEW vw_low_attendance_students AS
SELECT
    student_id,
    student_name,
    class_section,
    attended_classes,
    total_classes,
    attendance_pct,
    avg_marks,
    grade,
    final_result
FROM vw_student_performance
WHERE attendance_pct < 75
ORDER BY attendance_pct ASC, student_id ASC;

-- 3. Class-Level & Overall KPIs View
CREATE OR REPLACE VIEW vw_class_kpis AS
SELECT
    s.class_section,
    COUNT(*)                                                                  AS total_students,
    SUM(CASE WHEN r.final_result = 'PASS' THEN 1 ELSE 0 END)                  AS passed_students,
    ROUND(AVG(CASE WHEN r.final_result = 'PASS' THEN 100 ELSE 0 END), 2)      AS class_pass_rate_pct,
    ROUND(AVG(r.avg_marks), 2)                                                AS student_avg_marks,
    ROUND((SUM(a.attended_classes) / SUM(a.total_classes)) * 100, 2)          AS attendance_rate_pct,
    SUM(CASE WHEN r.attendance_pct < 75 THEN 1 ELSE 0 END)                    AS low_attendance_count
FROM students s
JOIN student_attendance a ON s.student_id = a.student_id
JOIN student_results r    ON s.student_id = r.student_id
GROUP BY s.class_section;

-- 4. Subject-Level Averages View (ignores NULL absent/missing marks)
CREATE OR REPLACE VIEW vw_subject_kpis AS
SELECT
    sub.subject_code,
    sub.subject_name,
    COUNT(m.marks)                                                            AS valid_attempts,
    SUM(CASE WHEN m.marks IS NULL THEN 1 ELSE 0 END)                          AS incomplete_count,
    ROUND(AVG(m.marks), 2)                                                    AS subject_avg_marks,
    SUM(CASE WHEN m.marks >= sub.pass_mark THEN 1 ELSE 0 END)                 AS subject_pass_count
FROM subjects sub
JOIN student_marks m ON sub.subject_code = m.subject_code
GROUP BY sub.subject_code, sub.subject_name
ORDER BY sub.subject_code;

-- 5. Topper(s) View (Handles tied Rank 1 students)
CREATE OR REPLACE VIEW vw_toppers AS
SELECT
    student_id,
    student_name,
    class_section,
    avg_marks,
    attendance_pct,
    grade,
    merit_rank
FROM vw_student_performance
WHERE merit_rank = 1
ORDER BY student_id;

-- -----------------------------------------------------------------------------
-- Standalone Overall KPI Summary Query
-- -----------------------------------------------------------------------------
SELECT
    COUNT(*)                                                                  AS total_students,
    SUM(CASE WHEN final_result = 'PASS' THEN 1 ELSE 0 END)                    AS passed_students,
    ROUND((SUM(CASE WHEN final_result = 'PASS' THEN 1 ELSE 0 END) / COUNT(*)) * 100, 2) AS class_pass_rate_pct,
    ROUND(AVG(avg_marks), 2)                                                  AS student_avg_marks,
    ROUND((SUM(attended_classes) / SUM(total_classes)) * 100, 2)              AS overall_attendance_rate_pct,
    SUM(CASE WHEN attendance_pct < 75 THEN 1 ELSE 0 END)                      AS low_attendance_students
FROM vw_student_performance;
