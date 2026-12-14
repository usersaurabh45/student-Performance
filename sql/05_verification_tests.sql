-- =============================================================================
-- 05_verification_tests.sql
-- Purpose : Run the PL/SQL grading procedure and verify all 20 students,
--           edge cases, and KPIs against the hand-checked expected values.
-- =============================================================================

SET SERVEROUTPUT ON;

-- 1. Execute the PL/SQL grading procedure
EXEC sp_calculate_student_grades(40, 75);

-- 2. Inspect full 20-student results table (compare against hand-check table)
SELECT
    student_id,
    student_name,
    class_section,
    avg_marks,
    attendance_pct,
    grade,
    final_result,
    merit_rank,
    result_remark
FROM vw_student_performance
ORDER BY student_id;

-- 3. Verify Test Case 1: Absent / Missing / Invalid marks (Expected: S014, S016, S019 -> Grade 'I', FAIL)
SELECT
    student_id,
    student_name,
    attempted_subjects,
    absent_or_missing_count,
    avg_marks,
    grade,
    final_result,
    result_remark
FROM vw_student_performance
WHERE absent_or_missing_count > 0
ORDER BY student_id;

-- 4. Verify Test Case 2: Low Attendance (< 75%) and Boundary (75.0%)
--    Expected Low (<75%): S006 (70%), S015 (62.5%), S020 (65%) -> all FAIL
--    Expected Boundary (=75%): S009 (75%) -> PASS
SELECT * FROM vw_low_attendance_students;

SELECT student_id, student_name, attendance_pct, avg_marks, grade, final_result
FROM vw_student_performance
WHERE student_id = 'S009';

-- 5. Verify Test Case 3: Tied Ranks (Expected Rank 1: S001 & S011 at 92.00; Rank 6: S004 & S012 at 78.00)
SELECT * FROM vw_toppers;

SELECT student_id, student_name, class_section, avg_marks, merit_rank
FROM vw_student_performance
WHERE merit_rank IN (1, 6)
ORDER BY merit_rank, student_id;

-- 6. Verify Class KPIs & Subject KPIs
SELECT * FROM vw_class_kpis ORDER BY class_section;
SELECT * FROM vw_subject_kpis ORDER BY subject_code;
