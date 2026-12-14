-- =============================================================================
-- 02_insert_sample_data.sql
-- Purpose : Load the cleaned 20-student dataset into Oracle tables
-- Note    : Matches data/cleaned/cleaned_student_marks.csv exactly
-- =============================================================================

-- Clear child tables first in case script is re-run
DELETE FROM student_results;
DELETE FROM student_marks;
DELETE FROM student_attendance;
DELETE FROM students;
DELETE FROM subjects;
DELETE FROM classes;

-- 1. Load Classes
INSERT INTO classes (class_section, program_name, semester) VALUES ('CS-A', 'B.Sc. Computer Science', 4);
INSERT INTO classes (class_section, program_name, semester) VALUES ('CS-B', 'B.Sc. Computer Science', 4);

-- 2. Load Subjects
INSERT INTO subjects (subject_code, subject_name, max_marks, pass_mark) VALUES ('MATH', 'Discrete Mathematics', 100, 40);
INSERT INTO subjects (subject_code, subject_name, max_marks, pass_mark) VALUES ('DBMS', 'Database Systems',     100, 40);
INSERT INTO subjects (subject_code, subject_name, max_marks, pass_mark) VALUES ('PROG', 'Python Programming',   100, 40);

-- 3. Load 20 Students
INSERT INTO students (student_id, student_name, class_section, gender) VALUES ('S001', 'Aarav Sharma',    'CS-A', 'M');
INSERT INTO students (student_id, student_name, class_section, gender) VALUES ('S002', 'Priya Patel',     'CS-A', 'F');
INSERT INTO students (student_id, student_name, class_section, gender) VALUES ('S003', 'Rohan Verma',     'CS-A', 'M');
INSERT INTO students (student_id, student_name, class_section, gender) VALUES ('S004', 'Sneha Iyer',      'CS-A', 'F');
INSERT INTO students (student_id, student_name, class_section, gender) VALUES ('S005', 'Kabir Nair',      'CS-A', 'M');
INSERT INTO students (student_id, student_name, class_section, gender) VALUES ('S006', 'Ananya Gupta',    'CS-A', 'F');
INSERT INTO students (student_id, student_name, class_section, gender) VALUES ('S007', 'Vikram Joshi',    'CS-A', 'M');
INSERT INTO students (student_id, student_name, class_section, gender) VALUES ('S008', 'Meera Reddy',     'CS-A', 'F');
INSERT INTO students (student_id, student_name, class_section, gender) VALUES ('S009', 'Arjun Mehta',     'CS-A', 'M');
INSERT INTO students (student_id, student_name, class_section, gender) VALUES ('S010', 'Diya Kapoor',     'CS-A', 'F');
INSERT INTO students (student_id, student_name, class_section, gender) VALUES ('S011', 'Aditya Rao',      'CS-B', 'M');
INSERT INTO students (student_id, student_name, class_section, gender) VALUES ('S012', 'Neha Kulkarni',   'CS-B', 'F');
INSERT INTO students (student_id, student_name, class_section, gender) VALUES ('S013', 'Siddharth Das',   'CS-B', 'M');
INSERT INTO students (student_id, student_name, class_section, gender) VALUES ('S014', 'Pooja Menon',     'CS-B', 'F');
INSERT INTO students (student_id, student_name, class_section, gender) VALUES ('S015', 'Karan Malhotra',  'CS-B', 'M');
INSERT INTO students (student_id, student_name, class_section, gender) VALUES ('S016', 'Ishita Banerjee', 'CS-B', 'F');
INSERT INTO students (student_id, student_name, class_section, gender) VALUES ('S017', 'Rahul Saxena',    'CS-B', 'M');
INSERT INTO students (student_id, student_name, class_section, gender) VALUES ('S018', 'Tanvi Deshmukh',  'CS-B', 'F');
INSERT INTO students (student_id, student_name, class_section, gender) VALUES ('S019', 'Manish Tiwari',   'CS-B', 'M');
INSERT INTO students (student_id, student_name, class_section, gender) VALUES ('S020', 'Riya Chatterjee', 'CS-B', 'F');

-- 4. Load Attendance (20 students, cleaned)
INSERT INTO student_attendance (student_id, attended_classes, total_classes, attendance_pct) VALUES ('S001', 38, 40, 95.00);
INSERT INTO student_attendance (student_id, attended_classes, total_classes, attendance_pct) VALUES ('S002', 36, 40, 90.00);
INSERT INTO student_attendance (student_id, attended_classes, total_classes, attendance_pct) VALUES ('S003', 34, 40, 85.00);
INSERT INTO student_attendance (student_id, attended_classes, total_classes, attendance_pct) VALUES ('S004', 35, 40, 87.50);
INSERT INTO student_attendance (student_id, attended_classes, total_classes, attendance_pct) VALUES ('S005', 32, 40, 80.00);
INSERT INTO student_attendance (student_id, attended_classes, total_classes, attendance_pct) VALUES ('S006', 28, 40, 70.00);
INSERT INTO student_attendance (student_id, attended_classes, total_classes, attendance_pct) VALUES ('S007', 31, 40, 77.50);
INSERT INTO student_attendance (student_id, attended_classes, total_classes, attendance_pct) VALUES ('S008', 37, 40, 92.50);
INSERT INTO student_attendance (student_id, attended_classes, total_classes, attendance_pct) VALUES ('S009', 30, 40, 75.00);
INSERT INTO student_attendance (student_id, attended_classes, total_classes, attendance_pct) VALUES ('S010', 34, 40, 85.00);
INSERT INTO student_attendance (student_id, attended_classes, total_classes, attendance_pct) VALUES ('S011', 39, 40, 97.50);
INSERT INTO student_attendance (student_id, attended_classes, total_classes, attendance_pct) VALUES ('S012', 34, 40, 85.00);
INSERT INTO student_attendance (student_id, attended_classes, total_classes, attendance_pct) VALUES ('S013', 36, 40, 90.00);
INSERT INTO student_attendance (student_id, attended_classes, total_classes, attendance_pct) VALUES ('S014', 32, 40, 80.00);
INSERT INTO student_attendance (student_id, attended_classes, total_classes, attendance_pct) VALUES ('S015', 25, 40, 62.50);
INSERT INTO student_attendance (student_id, attended_classes, total_classes, attendance_pct) VALUES ('S016', 33, 40, 82.50);
INSERT INTO student_attendance (student_id, attended_classes, total_classes, attendance_pct) VALUES ('S017', 32, 40, 80.00);
INSERT INTO student_attendance (student_id, attended_classes, total_classes, attendance_pct) VALUES ('S018', 35, 40, 87.50);
INSERT INTO student_attendance (student_id, attended_classes, total_classes, attendance_pct) VALUES ('S019', 31, 40, 77.50);
INSERT INTO student_attendance (student_id, attended_classes, total_classes, attendance_pct) VALUES ('S020', 26, 40, 65.00);

-- 5. Load Subject Marks (60 rows: 20 students x 3 subjects)
-- S001
INSERT INTO student_marks (student_id, subject_code, marks, exam_status) VALUES ('S001', 'MATH', 92, 'PRESENT');
INSERT INTO student_marks (student_id, subject_code, marks, exam_status) VALUES ('S001', 'DBMS', 90, 'PRESENT');
INSERT INTO student_marks (student_id, subject_code, marks, exam_status) VALUES ('S001', 'PROG', 94, 'PRESENT');
-- S002
INSERT INTO student_marks (student_id, subject_code, marks, exam_status) VALUES ('S002', 'MATH', 85, 'PRESENT');
INSERT INTO student_marks (student_id, subject_code, marks, exam_status) VALUES ('S002', 'DBMS', 88, 'PRESENT');
INSERT INTO student_marks (student_id, subject_code, marks, exam_status) VALUES ('S002', 'PROG', 82, 'PRESENT');
-- S003
INSERT INTO student_marks (student_id, subject_code, marks, exam_status) VALUES ('S003', 'MATH', 76, 'PRESENT');
INSERT INTO student_marks (student_id, subject_code, marks, exam_status) VALUES ('S003', 'DBMS', 72, 'PRESENT');
INSERT INTO student_marks (student_id, subject_code, marks, exam_status) VALUES ('S003', 'PROG', 74, 'PRESENT');
-- S004
INSERT INTO student_marks (student_id, subject_code, marks, exam_status) VALUES ('S004', 'MATH', 78, 'PRESENT');
INSERT INTO student_marks (student_id, subject_code, marks, exam_status) VALUES ('S004', 'DBMS', 76, 'PRESENT');
INSERT INTO student_marks (student_id, subject_code, marks, exam_status) VALUES ('S004', 'PROG', 80, 'PRESENT');
-- S005
INSERT INTO student_marks (student_id, subject_code, marks, exam_status) VALUES ('S005', 'MATH', 64, 'PRESENT');
INSERT INTO student_marks (student_id, subject_code, marks, exam_status) VALUES ('S005', 'DBMS', 68, 'PRESENT');
INSERT INTO student_marks (student_id, subject_code, marks, exam_status) VALUES ('S005', 'PROG', 63, 'PRESENT');
-- S006 (Low attendance test case: 70%)
INSERT INTO student_marks (student_id, subject_code, marks, exam_status) VALUES ('S006', 'MATH', 84, 'PRESENT');
INSERT INTO student_marks (student_id, subject_code, marks, exam_status) VALUES ('S006', 'DBMS', 86, 'PRESENT');
INSERT INTO student_marks (student_id, subject_code, marks, exam_status) VALUES ('S006', 'PROG', 85, 'PRESENT');
-- S007
INSERT INTO student_marks (student_id, subject_code, marks, exam_status) VALUES ('S007', 'MATH', 54, 'PRESENT');
INSERT INTO student_marks (student_id, subject_code, marks, exam_status) VALUES ('S007', 'DBMS', 58, 'PRESENT');
INSERT INTO student_marks (student_id, subject_code, marks, exam_status) VALUES ('S007', 'PROG', 53, 'PRESENT');
-- S008
INSERT INTO student_marks (student_id, subject_code, marks, exam_status) VALUES ('S008', 'MATH', 89, 'PRESENT');
INSERT INTO student_marks (student_id, subject_code, marks, exam_status) VALUES ('S008', 'DBMS', 91, 'PRESENT');
INSERT INTO student_marks (student_id, subject_code, marks, exam_status) VALUES ('S008', 'PROG', 87, 'PRESENT');
-- S009 (Boundary attendance test case: exactly 75%)
INSERT INTO student_marks (student_id, subject_code, marks, exam_status) VALUES ('S009', 'MATH', 72, 'PRESENT');
INSERT INTO student_marks (student_id, subject_code, marks, exam_status) VALUES ('S009', 'DBMS', 74, 'PRESENT');
INSERT INTO student_marks (student_id, subject_code, marks, exam_status) VALUES ('S009', 'PROG', 70, 'PRESENT');
-- S010 (Single subject fail test case: DBMS = 34 < 40)
INSERT INTO student_marks (student_id, subject_code, marks, exam_status) VALUES ('S010', 'MATH', 75, 'PRESENT');
INSERT INTO student_marks (student_id, subject_code, marks, exam_status) VALUES ('S010', 'DBMS', 34, 'PRESENT');
INSERT INTO student_marks (student_id, subject_code, marks, exam_status) VALUES ('S010', 'PROG', 71, 'PRESENT');
-- S011 (Tied topper #1)
INSERT INTO student_marks (student_id, subject_code, marks, exam_status) VALUES ('S011', 'MATH', 91, 'PRESENT');
INSERT INTO student_marks (student_id, subject_code, marks, exam_status) VALUES ('S011', 'DBMS', 95, 'PRESENT');
INSERT INTO student_marks (student_id, subject_code, marks, exam_status) VALUES ('S011', 'PROG', 90, 'PRESENT');
-- S012 (Tied rank #6 with S004)
INSERT INTO student_marks (student_id, subject_code, marks, exam_status) VALUES ('S012', 'MATH', 78, 'PRESENT');
INSERT INTO student_marks (student_id, subject_code, marks, exam_status) VALUES ('S012', 'DBMS', 80, 'PRESENT');
INSERT INTO student_marks (student_id, subject_code, marks, exam_status) VALUES ('S012', 'PROG', 76, 'PRESENT');
-- S013
INSERT INTO student_marks (student_id, subject_code, marks, exam_status) VALUES ('S013', 'MATH', 88, 'PRESENT');
INSERT INTO student_marks (student_id, subject_code, marks, exam_status) VALUES ('S013', 'DBMS', 84, 'PRESENT');
INSERT INTO student_marks (student_id, subject_code, marks, exam_status) VALUES ('S013', 'PROG', 86, 'PRESENT');
-- S014 (Absent mark test case: PROG = NULL)
INSERT INTO student_marks (student_id, subject_code, marks, exam_status) VALUES ('S014', 'MATH', 82, 'PRESENT');
INSERT INTO student_marks (student_id, subject_code, marks, exam_status) VALUES ('S014', 'DBMS', 78, 'PRESENT');
INSERT INTO student_marks (student_id, subject_code, marks, exam_status) VALUES ('S014', 'PROG', NULL, 'ABSENT');
-- S015 (Low attendance test case: 62.5%)
INSERT INTO student_marks (student_id, subject_code, marks, exam_status) VALUES ('S015', 'MATH', 62, 'PRESENT');
INSERT INTO student_marks (student_id, subject_code, marks, exam_status) VALUES ('S015', 'DBMS', 68, 'PRESENT');
INSERT INTO student_marks (student_id, subject_code, marks, exam_status) VALUES ('S015', 'PROG', 65, 'PRESENT');
-- S016 (Invalid raw mark 108 removed -> NULL)
INSERT INTO student_marks (student_id, subject_code, marks, exam_status) VALUES ('S016', 'MATH', 74, 'PRESENT');
INSERT INTO student_marks (student_id, subject_code, marks, exam_status) VALUES ('S016', 'DBMS', 70, 'PRESENT');
INSERT INTO student_marks (student_id, subject_code, marks, exam_status) VALUES ('S016', 'PROG', NULL, 'INVALID_REMOVED');
-- S017 (Boundary pass mark test case: MATH = 40)
INSERT INTO student_marks (student_id, subject_code, marks, exam_status) VALUES ('S017', 'MATH', 40, 'PRESENT');
INSERT INTO student_marks (student_id, subject_code, marks, exam_status) VALUES ('S017', 'DBMS', 48, 'PRESENT');
INSERT INTO student_marks (student_id, subject_code, marks, exam_status) VALUES ('S017', 'PROG', 44, 'PRESENT');
-- S018
INSERT INTO student_marks (student_id, subject_code, marks, exam_status) VALUES ('S018', 'MATH', 68, 'PRESENT');
INSERT INTO student_marks (student_id, subject_code, marks, exam_status) VALUES ('S018', 'DBMS', 64, 'PRESENT');
INSERT INTO student_marks (student_id, subject_code, marks, exam_status) VALUES ('S018', 'PROG', 66, 'PRESENT');
-- S019 (Missing mark test case: DBMS = NULL)
INSERT INTO student_marks (student_id, subject_code, marks, exam_status) VALUES ('S019', 'MATH', 65, 'PRESENT');
INSERT INTO student_marks (student_id, subject_code, marks, exam_status) VALUES ('S019', 'DBMS', NULL, 'MISSING');
INSERT INTO student_marks (student_id, subject_code, marks, exam_status) VALUES ('S019', 'PROG', 71, 'PRESENT');
-- S020 (Failed marks & low attendance)
INSERT INTO student_marks (student_id, subject_code, marks, exam_status) VALUES ('S020', 'MATH', 35, 'PRESENT');
INSERT INTO student_marks (student_id, subject_code, marks, exam_status) VALUES ('S020', 'DBMS', 42, 'PRESENT');
INSERT INTO student_marks (student_id, subject_code, marks, exam_status) VALUES ('S020', 'PROG', 37, 'PRESENT');

COMMIT;
