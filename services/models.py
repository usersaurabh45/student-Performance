"""
services/models.py
------------------
Clean domain data models (dataclasses) used across the application.
These decouple the business logic and Flask routes from raw CSV or SQL rows.
"""

from dataclasses import asdict, dataclass
from typing import Optional


@dataclass(frozen=True)
class StudentRecord:
    student_id: str
    student_name: str
    class_section: str
    gender: str
    attended_classes: int
    total_classes: int
    attendance_pct: float
    attendance_status: str
    attempted_subjects: int
    absent_or_missing_count: int
    total_marks: float
    avg_marks: float
    min_mark: Optional[float]
    grade: str
    final_result: str
    result_remark: str
    merit_rank: Optional[int]

    def to_dict(self) -> dict:
        return asdict(self)


@dataclass(frozen=True)
class SubjectMarkRecord:
    student_id: str
    student_name: str
    class_section: str
    subject_code: str
    marks: Optional[float]
    exam_status: str

    def to_dict(self) -> dict:
        return asdict(self)


@dataclass(frozen=True)
class DataQualityIssue:
    source_file: str
    student_id: str
    subject_code: str
    raw_value: str
    issue_type: str
    action_taken: str

    def to_dict(self) -> dict:
        return asdict(self)


@dataclass(frozen=True)
class DashboardKPIs:
    total_students: int
    passed_students: int
    pass_rate_pct: float
    student_avg_marks: float
    subject_avg_marks: float
    attendance_rate_pct: float
    low_attendance_count: int
    topper_score: Optional[float]
    topper_names: str

    def to_dict(self) -> dict:
        return asdict(self)
