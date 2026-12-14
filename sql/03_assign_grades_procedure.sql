-- =============================================================================
-- 03_assign_grades_procedure.sql
-- Purpose : PL/SQL procedure to calculate student averages, grades, PASS/FAIL
--           results, and merit ranks using the project's exact business rules.
-- =============================================================================

CREATE OR REPLACE PROCEDURE sp_calculate_student_grades (
    p_pass_mark            IN NUMBER DEFAULT 40,
    p_attendance_threshold IN NUMBER DEFAULT 75
)
AS
    -- Cursor to gather each student's attendance and aggregated marks
    CURSOR c_students IS
        SELECT
            s.student_id,
            a.attendance_pct,
            COUNT(m.marks)                                   AS attempted_subjects,
            SUM(CASE WHEN m.marks IS NULL THEN 1 ELSE 0 END) AS absent_or_missing_count,
            NVL(SUM(m.marks), 0)                             AS total_marks,
            ROUND(NVL(AVG(m.marks), 0), 2)                   AS avg_marks,
            MIN(m.marks)                                     AS min_mark
        FROM students s
        JOIN student_attendance a ON s.student_id = a.student_id
        JOIN student_marks m      ON s.student_id = m.student_id
        GROUP BY s.student_id, a.attendance_pct
        ORDER BY s.student_id;

    v_grade        VARCHAR2(3);
    v_result       VARCHAR2(10);
    v_remark       VARCHAR2(150);
    v_pass_count   NUMBER := 0;
    v_total_count  NUMBER := 0;
BEGIN
    -- Clear previous results so the procedure can be re-run cleanly
    DELETE FROM student_results;

    FOR rec IN c_students LOOP
        v_total_count := v_total_count + 1;

        -- 1. Assign Academic Grade (Absent/Missing is NEVER treated as 0)
        IF rec.absent_or_missing_count > 0 OR rec.attempted_subjects = 0 THEN
            v_grade := 'I';
        ELSIF rec.min_mark < p_pass_mark THEN
            v_grade := 'F';
        ELSIF rec.avg_marks >= 90 THEN
            v_grade := 'A+';
        ELSIF rec.avg_marks >= 80 THEN
            v_grade := 'A';
        ELSIF rec.avg_marks >= 70 THEN
            v_grade := 'B';
        ELSIF rec.avg_marks >= 60 THEN
            v_grade := 'C';
        ELSIF rec.avg_marks >= 50 THEN
            v_grade := 'D';
        ELSIF rec.avg_marks >= 40 THEN
            v_grade := 'E';
        ELSE
            v_grade := 'F';
        END IF;

        -- 2. Determine Final PASS / FAIL Status and Plain-Language Remark
        v_remark := '';

        IF rec.absent_or_missing_count > 0 THEN
            v_remark := v_remark || 'Absent or missing mark; ';
        END IF;

        IF rec.min_mark IS NOT NULL AND rec.min_mark < p_pass_mark THEN
            v_remark := v_remark || 'Failed subject (< ' || p_pass_mark || '); ';
        END IF;

        IF rec.attendance_pct < p_attendance_threshold THEN
            v_remark := v_remark || 'Low attendance (< ' || p_attendance_threshold || '%); ';
        END IF;

        IF v_remark IS NULL OR LENGTH(TRIM(v_remark)) = 0 THEN
            v_result := 'PASS';
            v_remark := 'Passed all criteria';
            v_pass_count := v_pass_count + 1;
        ELSE
            v_result := 'FAIL';
            -- Remove trailing '; '
            v_remark := RTRIM(v_remark, '; ');
        END IF;

        -- 3. Save student result row (merit_rank updated next)
        INSERT INTO student_results (
            student_id,
            attempted_subjects,
            absent_or_missing_count,
            total_marks,
            avg_marks,
            min_mark,
            attendance_pct,
            grade,
            final_result,
            result_remark,
            merit_rank,
            graded_at
        ) VALUES (
            rec.student_id,
            rec.attempted_subjects,
            rec.absent_or_missing_count,
            rec.total_marks,
            rec.avg_marks,
            rec.min_mark,
            rec.attendance_pct,
            v_grade,
            v_result,
            v_remark,
            NULL,
            SYSDATE
        );
    END LOOP;

    -- 4. Assign Merit Ranks among PASS students (standard RANK handles ties: 1, 1, 3...)
    MERGE INTO student_results r
    USING (
        SELECT
            student_id,
            RANK() OVER (ORDER BY avg_marks DESC) AS calc_rank
        FROM student_results
        WHERE final_result = 'PASS'
    ) ranked
    ON (r.student_id = ranked.student_id)
    WHEN MATCHED THEN
        UPDATE SET r.merit_rank = ranked.calc_rank;

    COMMIT;

    DBMS_OUTPUT.PUT_LINE('Grading completed successfully.');
    DBMS_OUTPUT.PUT_LINE('Total students graded : ' || v_total_count);
    DBMS_OUTPUT.PUT_LINE('Passed students       : ' || v_pass_count);
    DBMS_OUTPUT.PUT_LINE('Class pass rate (%)   : ' || ROUND((v_pass_count / v_total_count) * 100, 2));
END sp_calculate_student_grades;
/
