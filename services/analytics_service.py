"""
services/analytics_service.py
-----------------------------
Business Logic Layer for Student Performance & Attendance analytics.
Depends ONLY on the abstract `StudentRepository` interface, not on CSV or SQL.
"""

from typing import Dict, List

from services.models import DashboardKPIs, StudentRecord, SubjectMarkRecord
from services.repository import StudentRepository


ATTENDANCE_THRESHOLD = 75.0


class PerformanceAnalyticsService:
    """Provides filtered student views, KPIs, and pipeline refresh operations."""

    def __init__(self, repository: StudentRepository) -> None:
        self._repo = repository

    @property
    def data_source(self) -> str:
        return self._repo.source_name

    def get_dashboard_payload(
        self,
        section: str = "ALL",
        result: str = "ALL",
        grade: str = "ALL",
        search: str = "",
    ) -> Dict:
        all_students = self._repo.get_all_students()
        all_marks = self._repo.get_all_marks()
        issues = self._repo.get_data_quality_issues()

        sec_filter = section.strip().upper()
        res_filter = result.strip().upper()
        grade_filter = grade.strip().upper()
        search_term = search.strip().lower()

        filtered_students: List[StudentRecord] = []
        for s in all_students:
            if sec_filter != "ALL" and s.class_section != sec_filter:
                continue
            if res_filter != "ALL" and s.final_result != res_filter:
                continue
            if grade_filter != "ALL" and s.grade != grade_filter:
                continue
            if search_term and (
                search_term not in s.student_id.lower()
                and search_term not in s.student_name.lower()
            ):
                continue
            filtered_students.append(s)

        filtered_ids = {s.student_id for s in filtered_students}
        filtered_marks = [m for m in all_marks if m.student_id in filtered_ids]

        kpis = self.compute_kpis(filtered_students, filtered_marks)

        return {
            "source_name": self.data_source,
            "kpis": kpis.to_dict(),
            "students": [s.to_dict() for s in filtered_students],
            "marks": [m.to_dict() for m in filtered_marks],
            "issues": [i.to_dict() for i in issues],
        }

    def compute_kpis(
        self, students: List[StudentRecord], marks: List[SubjectMarkRecord]
    ) -> DashboardKPIs:
        total_students = len(students)
        if total_students == 0:
            return DashboardKPIs(
                total_students=0,
                passed_students=0,
                pass_rate_pct=0.0,
                student_avg_marks=0.0,
                subject_avg_marks=0.0,
                attendance_rate_pct=0.0,
                low_attendance_count=0,
                topper_score=None,
                topper_names="-",
            )

        passed = [s for s in students if s.final_result == "PASS"]
        passed_count = len(passed)
        pass_rate = round((passed_count / total_students) * 100, 2)

        student_avg = round(
            sum(s.avg_marks for s in students) / total_students, 2
        )

        valid_marks = [m.marks for m in marks if m.marks is not None]
        subject_avg = (
            round(sum(valid_marks) / len(valid_marks), 2) if valid_marks else 0.0
        )

        total_attended = sum(s.attended_classes for s in students)
        total_classes = sum(s.total_classes for s in students)
        attendance_rate = (
            round((total_attended / total_classes) * 100, 2) if total_classes > 0 else 0.0
        )

        low_attendance = sum(
            1 for s in students if s.attendance_pct < ATTENDANCE_THRESHOLD
        )

        if passed:
            top_score = max(s.avg_marks for s in passed)
            toppers = [s.student_name for s in passed if s.avg_marks == top_score]
            topper_names = ", ".join(toppers)
        else:
            top_score = None
            topper_names = "No passing students"

        return DashboardKPIs(
            total_students=total_students,
            passed_students=passed_count,
            pass_rate_pct=pass_rate,
            student_avg_marks=student_avg,
            subject_avg_marks=subject_avg,
            attendance_rate_pct=attendance_rate,
            low_attendance_count=low_attendance,
            topper_score=top_score,
            topper_names=topper_names,
        )

    def refresh_pipeline(self) -> Dict:
        self._repo.refresh_cleaned_data()
        payload = self.get_dashboard_payload()
        payload["status"] = "ok"
        payload["message"] = (
            f"Refreshed via {self.data_source}: {len(payload['students'])} students, "
            f"{len(payload['issues'])} data-quality issues logged."
        )
        return payload
