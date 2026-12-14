"""
clean_and_merge.py
------------------
Beginner-friendly data-cleaning and merging script for the
"Student Performance and Attendance Dashboard" project.

What this script does:
1. Loads raw CSV files (students, marks, attendance).
2. Standardizes text formatting (trims spaces and converts IDs/codes to uppercase).
3. Validates marks (0 to 100), handles 'AB' (absent) and blank marks as NULL (NaN),
   never silently replacing absent marks with 0.
4. Validates attendance (0 <= attended_classes <= total_classes, total_classes > 0).
5. Removes duplicate records and logs every data-quality issue found.
6. Merges students, attendance, and marks into cleaned CSV outputs ready for
   Oracle SQL/PL/SQL and Power BI.
"""

from pathlib import Path
import pandas as pd


# ---------------------------------------------------------------------------
# Project Rules & Thresholds (Keep identical to Oracle PL/SQL and Power BI!)
# ---------------------------------------------------------------------------
PASS_MARK = 40.0
ATTENDANCE_THRESHOLD = 75.0
EXPECTED_SUBJECTS = 3


def assign_grade(avg_marks: float, min_mark: float, absent_or_missing: int) -> str:
    """Assign an academic grade using the project's grading rules."""
    if absent_or_missing > 0 or pd.isna(avg_marks):
        return "I"  # Incomplete: absent, missing, or invalid mark removed
    if min_mark < PASS_MARK:
        return "F"  # Failed at least one subject (< 40)
    if avg_marks >= 90:
        return "A+"
    if avg_marks >= 80:
        return "A"
    if avg_marks >= 70:
        return "B"
    if avg_marks >= 60:
        return "C"
    if avg_marks >= 50:
        return "D"
    if avg_marks >= 40:
        return "E"
    return "F"


def evaluate_result(
    absent_or_missing: int, min_mark: float, attendance_pct: float
) -> tuple[str, str]:
    """Determine final PASS/FAIL status and a plain-language reason."""
    reasons = []

    if absent_or_missing > 0:
        reasons.append("Absent or missing mark")
    if pd.notna(min_mark) and min_mark < PASS_MARK:
        reasons.append("Failed subject (< 40)")
    if pd.isna(attendance_pct) or attendance_pct < ATTENDANCE_THRESHOLD:
        reasons.append("Low attendance (< 75%)")

    if not reasons:
        return "PASS", "Passed all criteria"
    return "FAIL", "; ".join(reasons)


def main() -> None:
    # Locate project root whether script is run from root or from python/ folder
    project_root = Path(__file__).resolve().parent.parent
    raw_dir = project_root / "data" / "raw"
    cleaned_dir = project_root / "data" / "cleaned"
    cleaned_dir.mkdir(parents=True, exist_ok=True)

    issues_log = []

    # -----------------------------------------------------------------------
    # Step 1: Load raw CSV files (keep strings first so 'AB' and blanks stay clear)
    # -----------------------------------------------------------------------
    students_df = pd.read_csv(raw_dir / "raw_students.csv", dtype=str)
    marks_df = pd.read_csv(raw_dir / "raw_marks.csv", dtype=str, keep_default_na=False)
    attendance_df = pd.read_csv(
        raw_dir / "raw_attendance.csv", dtype=str, keep_default_na=False
    )

    # -----------------------------------------------------------------------
    # Step 2: Clean & standardize the Students table
    # -----------------------------------------------------------------------
    students_df["student_id"] = students_df["student_id"].str.strip().str.upper()
    students_df["student_name"] = students_df["student_name"].str.strip()
    students_df["class_section"] = students_df["class_section"].str.strip().str.upper()
    students_df["gender"] = students_df["gender"].str.strip().str.upper()

    valid_student_ids = set(students_df["student_id"])

    # -----------------------------------------------------------------------
    # Step 3: Clean & validate the Marks table
    # -----------------------------------------------------------------------
    marks_df["student_id"] = marks_df["student_id"].str.strip().str.upper()
    marks_df["subject_code"] = marks_df["subject_code"].str.strip().str.upper()
    marks_df["raw_marks"] = marks_df["marks"].str.strip().str.upper()

    # Check for duplicate (student_id, subject_code) rows
    duplicate_marks_mask = marks_df.duplicated(
        subset=["student_id", "subject_code"], keep="first"
    )
    for _, row in marks_df[duplicate_marks_mask].iterrows():
        issues_log.append(
            {
                "source_file": "raw_marks.csv",
                "student_id": row["student_id"],
                "subject_code": row["subject_code"],
                "raw_value": row["raw_marks"],
                "issue_type": "DUPLICATE_RECORD",
                "action_taken": "Dropped duplicate row (kept first occurrence)",
            }
        )
    marks_df = marks_df[~duplicate_marks_mask].copy()

    # Check for unknown student IDs
    unknown_mark_students = ~marks_df["student_id"].isin(valid_student_ids)
    for _, row in marks_df[unknown_mark_students].iterrows():
        issues_log.append(
            {
                "source_file": "raw_marks.csv",
                "student_id": row["student_id"],
                "subject_code": row["subject_code"],
                "raw_value": row["raw_marks"],
                "issue_type": "UNKNOWN_STUDENT_ID",
                "action_taken": "Removed record with unrecognized student_id",
            }
        )
    marks_df = marks_df[~unknown_mark_students].copy()

    # Parse numeric marks, keeping AB and blank as NULL (NaN), NOT 0
    cleaned_marks = []
    exam_statuses = []

    for _, row in marks_df.iterrows():
        val = row["raw_marks"]
        sid = row["student_id"]
        subj = row["subject_code"]

        if val == "AB":
            cleaned_marks.append(pd.NA)
            exam_statuses.append("ABSENT")
            issues_log.append(
                {
                    "source_file": "raw_marks.csv",
                    "student_id": sid,
                    "subject_code": subj,
                    "raw_value": val,
                    "issue_type": "ABSENT_MARK",
                    "action_taken": "Set marks to NULL (not 0) and exam_status = ABSENT",
                }
            )
        elif val == "" or val in {"NA", "NULL", "NONE"}:
            cleaned_marks.append(pd.NA)
            exam_statuses.append("MISSING")
            issues_log.append(
                {
                    "source_file": "raw_marks.csv",
                    "student_id": sid,
                    "subject_code": subj,
                    "raw_value": "<BLANK>",
                    "issue_type": "MISSING_VALUE",
                    "action_taken": "Set marks to NULL (not 0) and exam_status = MISSING",
                }
            )
        else:
            numeric_val = pd.to_numeric(val, errors="coerce")
            if pd.isna(numeric_val) or numeric_val < 0 or numeric_val > 100:
                cleaned_marks.append(pd.NA)
                exam_statuses.append("INVALID_REMOVED")
                issues_log.append(
                    {
                        "source_file": "raw_marks.csv",
                        "student_id": sid,
                        "subject_code": subj,
                        "raw_value": val,
                        "issue_type": "INVALID_MARK_OUT_OF_RANGE",
                        "action_taken": "Set out-of-range mark to NULL and exam_status = INVALID_REMOVED",
                    }
                )
            else:
                cleaned_marks.append(float(numeric_val))
                exam_statuses.append("PRESENT")

    marks_df["marks"] = pd.Series(cleaned_marks, index=marks_df.index, dtype="Float64")
    marks_df["exam_status"] = exam_statuses
    marks_df = marks_df[["student_id", "subject_code", "marks", "exam_status"]]

    # -----------------------------------------------------------------------
    # Step 4: Clean & validate the Attendance table
    # -----------------------------------------------------------------------
    attendance_df["student_id"] = attendance_df["student_id"].str.strip().str.upper()
    attendance_df["attended_classes"] = pd.to_numeric(
        attendance_df["attended_classes"], errors="coerce"
    )
    attendance_df["total_classes"] = pd.to_numeric(
        attendance_df["total_classes"], errors="coerce"
    )

    # Flag and remove rows with invalid attendance or unknown students BEFORE deduplicating
    valid_attendance_rows = []
    for _, row in attendance_df.iterrows():
        sid = row["student_id"]
        att = row["attended_classes"]
        tot = row["total_classes"]

        if sid not in valid_student_ids:
            issues_log.append(
                {
                    "source_file": "raw_attendance.csv",
                    "student_id": sid,
                    "subject_code": "-",
                    "raw_value": f"{att}/{tot}",
                    "issue_type": "UNKNOWN_STUDENT_AND_INVALID_ATTENDANCE",
                    "action_taken": "Removed row for unknown student_id with out-of-range attendance",
                }
            )
            continue

        if pd.isna(att) or pd.isna(tot) or tot <= 0 or att < 0 or att > tot:
            issues_log.append(
                {
                    "source_file": "raw_attendance.csv",
                    "student_id": sid,
                    "subject_code": "-",
                    "raw_value": f"{att}/{tot}",
                    "issue_type": "INVALID_ATTENDANCE_RANGE",
                    "action_taken": "Removed invalid attendance row outside 0..total_classes",
                }
            )
            continue

        valid_attendance_rows.append(row)

    attendance_clean = pd.DataFrame(valid_attendance_rows)

    # Remove duplicate valid attendance records for the same student
    dup_att_mask = attendance_clean.duplicated(subset=["student_id"], keep="first")
    for _, row in attendance_clean[dup_att_mask].iterrows():
        issues_log.append(
            {
                "source_file": "raw_attendance.csv",
                "student_id": row["student_id"],
                "subject_code": "-",
                "raw_value": f"{int(row['attended_classes'])}/{int(row['total_classes'])}",
                "issue_type": "DUPLICATE_RECORD",
                "action_taken": "Dropped duplicate attendance row (kept first occurrence)",
            }
        )
    attendance_clean = attendance_clean[~dup_att_mask].copy()
    attendance_clean["attended_classes"] = attendance_clean["attended_classes"].astype(int)
    attendance_clean["total_classes"] = attendance_clean["total_classes"].astype(int)
    attendance_clean["attendance_pct"] = (
        (attendance_clean["attended_classes"] / attendance_clean["total_classes"]) * 100
    ).round(2)
    attendance_clean["attendance_status"] = attendance_clean["attendance_pct"].apply(
        lambda pct: "LOW" if pct < ATTENDANCE_THRESHOLD else "OK"
    )

    # -----------------------------------------------------------------------
    # Step 5: Merge datasets into cleaned detail & student summary files
    # -----------------------------------------------------------------------
    # Detail table: 1 row per student-subject (60 rows)
    merged_detail = (
        marks_df.merge(students_df, on="student_id", how="left")
        .merge(attendance_clean, on="student_id", how="left")
        .sort_values(["student_id", "subject_code"])
        .reset_index(drop=True)
    )
    merged_detail = merged_detail[
        [
            "student_id",
            "student_name",
            "class_section",
            "gender",
            "subject_code",
            "marks",
            "exam_status",
            "attended_classes",
            "total_classes",
            "attendance_pct",
            "attendance_status",
        ]
    ]

    # Summary table: 1 row per student (20 rows)
    marks_agg = (
        marks_df.groupby("student_id", as_index=False)
        .agg(
            attempted_subjects=("marks", "count"),
            absent_or_missing_count=("marks", lambda s: int(s.isna().sum())),
            total_marks=("marks", "sum"),
            avg_marks=("marks", "mean"),
            min_mark=("marks", "min"),
        )
    )
    marks_agg["avg_marks"] = marks_agg["avg_marks"].round(2)

    student_summary = (
        students_df.merge(attendance_clean, on="student_id", how="left")
        .merge(marks_agg, on="student_id", how="left")
        .sort_values("student_id")
        .reset_index(drop=True)
    )

    # Compute grade and pass/fail result
    grades = []
    results = []
    remarks = []
    for _, row in student_summary.iterrows():
        incomplete_cnt = int(row["absent_or_missing_count"]) + max(
            0, EXPECTED_SUBJECTS - int(row["attempted_subjects"] + row["absent_or_missing_count"])
        )
        grade = assign_grade(row["avg_marks"], row["min_mark"], incomplete_cnt)
        result, remark = evaluate_result(
            incomplete_cnt, row["min_mark"], row["attendance_pct"]
        )
        grades.append(grade)
        results.append(result)
        remarks.append(remark)

    student_summary["grade"] = grades
    student_summary["final_result"] = results
    student_summary["result_remark"] = remarks

    # Merit rank among PASS students (standard skip rank: 1, 1, 3, ...)
    pass_mask = student_summary["final_result"] == "PASS"
    student_summary["merit_rank"] = pd.Series(pd.NA, index=student_summary.index, dtype="Int64")
    student_summary.loc[pass_mask, "merit_rank"] = (
        student_summary.loc[pass_mask, "avg_marks"]
        .rank(method="min", ascending=False)
        .astype("Int64")
    )

    # -----------------------------------------------------------------------
    # Step 6: Save outputs & print summary
    # -----------------------------------------------------------------------
    merged_detail.to_csv(cleaned_dir / "cleaned_student_marks.csv", index=False)
    student_summary.to_csv(cleaned_dir / "cleaned_student_summary.csv", index=False)
    issues_df = pd.DataFrame(issues_log)
    issues_df.to_csv(cleaned_dir / "data_quality_issues.csv", index=False)

    # Console summary for quick verification
    total_students = len(student_summary)
    passed_students = int((student_summary["final_result"] == "PASS").sum())
    pass_rate = round((passed_students / total_students) * 100, 2)
    class_avg_marks = round(student_summary["avg_marks"].mean(), 2)
    subject_avg_marks = round(merged_detail["marks"].mean(), 2)
    overall_attendance = round(
        (student_summary["attended_classes"].sum() / student_summary["total_classes"].sum()) * 100,
        2,
    )
    low_att_count = int((student_summary["attendance_pct"] < ATTENDANCE_THRESHOLD).sum())
    toppers = student_summary[student_summary["merit_rank"] == 1]["student_name"].tolist()

    print("=== Cleaning & Merging Complete ===")
    print(f"Total Students         : {total_students}")
    print(f"Total Subject Rows     : {len(merged_detail)}")
    print(f"Data Quality Issues    : {len(issues_df)}")
    print(f"Class Pass Rate        : {pass_rate}% ({passed_students}/{total_students})")
    print(f"Student Avg Marks      : {class_avg_marks}")
    print(f"Subject Mark Avg       : {subject_avg_marks}")
    print(f"Overall Attendance Rate: {overall_attendance}%")
    print(f"Low Attendance (<75%)  : {low_att_count} students")
    print(f"Topper(s) (Rank 1)     : {', '.join(toppers)}")


if __name__ == "__main__":
    main()
