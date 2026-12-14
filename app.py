"""
app.py
------
Thin Flask presentation layer for the Student Performance & Attendance Dashboard.
All data access is abstracted behind `StudentRepository` and orchestrated by
`PerformanceAnalyticsService`.

How to run:
    pip install -r requirements.txt
    python app.py
Then open http://127.0.0.1:5000 in your browser.
"""

import csv
import io
import os
from pathlib import Path
from flask import Flask, Response, jsonify, render_template, request

from services.analytics_service import PerformanceAnalyticsService
from services.repository import create_repository


BASE_DIR = Path(__file__).resolve().parent
CLEANED_DIR = BASE_DIR / "data" / "cleaned"

# Dependency injection: swap CSV for Oracle without changing routes or business logic
repository = create_repository(cleaned_dir=CLEANED_DIR)
analytics_service = PerformanceAnalyticsService(repository=repository)

app = Flask(__name__)


@app.route("/")
def index():
    """Render the main dashboard page."""
    payload = analytics_service.get_dashboard_payload()
    return render_template("index.html", initial_data=payload)


@app.route("/api/dashboard")
def api_dashboard():
    """Return filtered KPIs, students, marks, and issues as JSON."""
    payload = analytics_service.get_dashboard_payload(
        section=request.args.get("section", "ALL"),
        result=request.args.get("result", "ALL"),
        grade=request.args.get("grade", "ALL"),
        search=request.args.get("search", ""),
    )
    return jsonify(payload)


@app.route("/api/run-cleaning", methods=["POST"])
def api_run_cleaning():
    """Re-run the Python data cleaning pipeline (or Oracle PL/SQL procedure)."""
    payload = analytics_service.refresh_pipeline()
    return jsonify(payload)


@app.route("/api/export-csv")
def api_export_csv():
    """Download the currently filtered student report as a CSV file."""
    payload = analytics_service.get_dashboard_payload(
        section=request.args.get("section", "ALL"),
        result=request.args.get("result", "ALL"),
        grade=request.args.get("grade", "ALL"),
        search=request.args.get("search", ""),
    )

    output = io.StringIO()
    fieldnames = [
        "student_id",
        "student_name",
        "class_section",
        "avg_marks",
        "attendance_pct",
        "grade",
        "final_result",
        "merit_rank",
        "result_remark",
    ]
    writer = csv.DictWriter(output, fieldnames=fieldnames)
    writer.writeheader()
    for student in payload["students"]:
        writer.writerow({key: student[key] for key in fieldnames})

    return Response(
        output.getvalue(),
        mimetype="text/csv",
        headers={"Content-Disposition": "attachment; filename=filtered_student_report.csv"},
    )


if __name__ == "__main__":
    debug_mode = os.getenv("FLASK_DEBUG", "false").strip().lower() == "true"
    port = int(os.getenv("PORT", "5000"))
    app.run(host="127.0.0.1", port=port, debug=debug_mode, use_reloader=False)
