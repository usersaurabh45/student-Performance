(function () {
    "use strict";

    let state = window.INITIAL_DATA;
    let sortState = { key: "student_id", asc: true };

    const el = (id) => document.getElementById(id);

    function escapeHtml(text) {
        if (text === null || text === undefined) return "";
        return String(text)
            .replace(/&/g, "&amp;")
            .replace(/</g, "&lt;")
            .replace(/>/g, "&gt;")
            .replace(/"/g, "&quot;");
    }

    function showToast(message) {
        const toast = el("statusToast");
        toast.textContent = message;
        toast.classList.remove("hidden");
        setTimeout(() => toast.classList.add("hidden"), 4500);
    }

    function renderKpis(kpis) {
        el("kpiTotalStudents").textContent = kpis.total_students;
        el("kpiPassedSub").textContent = `${kpis.passed_students} passed all criteria`;
        el("kpiPassRate").textContent = `${Number(kpis.pass_rate_pct).toFixed(2)}%`;
        el("kpiStudentAvg").textContent = Number(kpis.student_avg_marks).toFixed(2);
        el("kpiSubjectAvgSub").textContent = `Subject mark avg: ${Number(kpis.subject_avg_marks).toFixed(2)}`;
        el("kpiAttendanceRate").textContent = `${Number(kpis.attendance_rate_pct).toFixed(2)}%`;
        el("kpiLowAttendance").textContent = kpis.low_attendance_count;
        el("kpiTopperNames").textContent = kpis.topper_names || "-";
        el("kpiTopperScore").textContent =
            kpis.topper_score !== null && kpis.topper_score !== undefined
                ? `Score: ${Number(kpis.topper_score).toFixed(2)}`
                : "Score: -";
    }

    function renderSectionComparison(students) {
        const container = el("sectionComparisonChart");
        const sections = ["CS-A", "CS-B"];

        const html = sections
            .map((sec) => {
                const list = students.filter((s) => s.class_section === sec);
                if (list.length === 0) {
                    return `
                        <div class="section-box">
                            <h3>${sec}</h3>
                            <p class="hint">No students match filter</p>
                        </div>
                    `;
                }
                const passed = list.filter((s) => s.final_result === "PASS").length;
                const passRate = ((passed / list.length) * 100).toFixed(2);
                const avgMarks = (
                    list.reduce((acc, s) => acc + (s.avg_marks || 0), 0) / list.length
                ).toFixed(2);
                const attSum = list.reduce((acc, s) => acc + (s.attended_classes || 0), 0);
                const totSum = list.reduce((acc, s) => acc + (s.total_classes || 0), 0);
                const attRate = totSum > 0 ? ((attSum / totSum) * 100).toFixed(2) : "0.00";

                return `
                    <div class="section-box">
                        <h3>${sec} (${list.length} students)</h3>
                        <div class="metric-line"><span>Pass Rate</span><strong>${passRate}% (${passed}/${list.length})</strong></div>
                        <div class="metric-line"><span>Avg Marks</span><strong>${avgMarks}</strong></div>
                        <div class="metric-line"><span>Attendance Rate</span><strong>${attRate}%</strong></div>
                    </div>
                `;
            })
            .join("");

        container.innerHTML = `<div class="section-compare">${html}</div>`;
    }

    function renderSubjectAverages(marks) {
        const container = el("subjectAvgChart");
        const subjects = [
            { code: "MATH", label: "MATH" },
            { code: "DBMS", label: "DBMS" },
            { code: "PROG", label: "PROG" }
        ];

        container.innerHTML = subjects
            .map((subj) => {
                const valid = marks
                    .filter((m) => m.subject_code === subj.code && m.marks !== null)
                    .map((m) => m.marks);
                const avg =
                    valid.length > 0
                        ? valid.reduce((a, b) => a + b, 0) / valid.length
                        : 0;
                const width = Math.min(100, Math.max(0, avg));
                return `
                    <div class="bar-row">
                        <strong>${subj.label}</strong>
                        <div class="bar-track">
                            <div class="bar-fill" style="width: ${width.toFixed(1)}%"></div>
                        </div>
                        <span>${valid.length > 0 ? avg.toFixed(2) : "-"}</span>
                    </div>
                `;
            })
            .join("");
    }

    function renderGradeDistribution(students) {
        const container = el("gradeDistChart");
        const grades = ["A+", "A", "B", "C", "D", "E", "F", "I"];
        const total = Math.max(1, students.length);

        container.innerHTML = grades
            .map((g) => {
                const count = students.filter((s) => s.grade === g).length;
                const pct = (count / total) * 100;
                const colorClass = g === "F" ? "red" : g === "I" ? "amber" : "green";
                return `
                    <div class="bar-row">
                        <strong>Grade ${g}</strong>
                        <div class="bar-track">
                            <div class="bar-fill ${colorClass}" style="width: ${pct.toFixed(1)}%"></div>
                        </div>
                        <span>${count}</span>
                    </div>
                `;
            })
            .join("");
    }

    function renderScatterChart(students) {
        const container = el("scatterChart");
        if (students.length === 0) {
            container.innerHTML = `<p class="hint">No students match the selected filters.</p>`;
            return;
        }

        const w = 480;
        const h = 235;
        const padL = 44;
        const padR = 18;
        const padT = 18;
        const padB = 36;

        const minX = 55;
        const maxX = 100;
        const minY = 30;
        const maxY = 100;

        const mapX = (att) =>
            padL + ((att - minX) / (maxX - minX)) * (w - padL - padR);
        const mapY = (avg) =>
            h - padB - ((avg - minY) / (maxY - minY)) * (h - padT - padB);

        const xTicks = [60, 70, 80, 90, 100]
            .map((v) => {
                const x = mapX(v).toFixed(1);
                return `
                    <line x1="${x}" y1="${padT}" x2="${x}" y2="${h - padB}" stroke="#f1f5f9" stroke-width="1" />
                    <text x="${x}" y="${h - padB + 13}" text-anchor="middle" font-size="9.5" fill="#64748b">${v}%</text>
                `;
            })
            .join("");

        const yTicks = [40, 60, 80, 100]
            .map((v) => {
                const y = mapY(v).toFixed(1);
                return `
                    <line x1="${padL}" y1="${y}" x2="${w - padR}" y2="${y}" stroke="#f1f5f9" stroke-width="1" />
                    <text x="${padL - 6}" y="${Number(y) + 3}" text-anchor="end" font-size="9.5" fill="#64748b">${v}</text>
                `;
            })
            .join("");

        const x75 = mapX(75).toFixed(1);
        const y40 = mapY(40).toFixed(1);

        const dots = students
            .map((s) => {
                const cx = mapX(s.attendance_pct || 0).toFixed(1);
                const cy = mapY(s.avg_marks || 0).toFixed(1);
                const fill = s.final_result === "PASS" ? "#16a34a" : "#dc2626";
                return `
                    <circle
                        cx="${cx}"
                        cy="${cy}"
                        r="6"
                        fill="${fill}"
                        stroke="#ffffff"
                        stroke-width="1.5"
                        style="cursor:pointer"
                        data-student-id="${escapeHtml(s.student_id)}"
                    >
                        <title>${escapeHtml(s.student_id)} ${escapeHtml(s.student_name)} | Att: ${s.attendance_pct}% | Avg: ${s.avg_marks} (${s.final_result})</title>
                    </circle>
                `;
            })
            .join("");

        container.innerHTML = `
            <svg viewBox="0 0 ${w} ${h}" width="100%" height="235" role="img" aria-label="Attendance vs Marks scatter plot">
                ${xTicks}
                ${yTicks}
                <line x1="${padL}" y1="${h - padB}" x2="${w - padR}" y2="${h - padB}" stroke="#94a3b8" stroke-width="1" />
                <line x1="${padL}" y1="${padT}" x2="${padL}" y2="${h - padB}" stroke="#94a3b8" stroke-width="1" />

                <line x1="${x75}" y1="${padT}" x2="${x75}" y2="${h - padB}" stroke="#d97706" stroke-width="1.5" stroke-dasharray="4 4" />
                <text x="${Number(x75) + 4}" y="${padT + 11}" font-size="9.5" font-weight="600" fill="#b45309">75% Min Att</text>

                <line x1="${padL}" y1="${y40}" x2="${w - padR}" y2="${y40}" stroke="#dc2626" stroke-width="1.2" stroke-dasharray="4 4" />
                <text x="${padL + 6}" y="${Number(y40) - 4}" font-size="9.5" font-weight="600" fill="#b91c1c">Pass Avg 40</text>

                <text x="${w / 2}" y="${h - 4}" text-anchor="middle" font-size="10.5" fill="#475569">Attendance (%)</text>
                <text x="12" y="${h / 2}" text-anchor="middle" font-size="10.5" fill="#475569" transform="rotate(-90 12 ${h / 2})">Avg Marks</text>

                ${dots}
            </svg>
        `;

        container.querySelectorAll("circle[data-student-id]").forEach((circle) => {
            circle.addEventListener("click", () => {
                openStudentModal(circle.getAttribute("data-student-id"));
            });
        });
    }

    function getSortedStudents(students) {
        const copy = [...students];
        const { key, asc } = sortState;
        copy.sort((a, b) => {
            const va = a[key];
            const vb = b[key];
            if (va === null || va === undefined) return 1;
            if (vb === null || vb === undefined) return -1;
            if (typeof va === "number" && typeof vb === "number") {
                return asc ? va - vb : vb - va;
            }
            return asc
                ? String(va).localeCompare(String(vb))
                : String(vb).localeCompare(String(va));
        });
        return copy;
    }

    function renderStudentsTable(students) {
        const tbody = el("studentsTableBody");
        if (students.length === 0) {
            tbody.innerHTML = `<tr><td colspan="9" class="hint">No students match your filter.</td></tr>`;
            return;
        }

        const sorted = getSortedStudents(students);
        tbody.innerHTML = sorted
            .map((s) => {
                const resPill = s.final_result === "PASS" ? "pill-pass" : "pill-fail";
                const attPill =
                    s.attendance_pct < 75
                        ? `<span class="pill pill-warn">${s.attendance_pct.toFixed(2)}%</span>`
                        : `${s.attendance_pct.toFixed(2)}%`;

                return `
                    <tr class="clickable-row" data-student-id="${escapeHtml(s.student_id)}">
                        <td><strong>${escapeHtml(s.student_id)}</strong></td>
                        <td>${escapeHtml(s.student_name)}</td>
                        <td>${escapeHtml(s.class_section)}</td>
                        <td>${s.avg_marks !== null ? s.avg_marks.toFixed(2) : "-"}</td>
                        <td>${attPill}</td>
                        <td><span class="pill pill-grade">${escapeHtml(s.grade)}</span></td>
                        <td><span class="pill ${resPill}">${escapeHtml(s.final_result)}</span></td>
                        <td>${s.merit_rank !== null ? "#" + s.merit_rank : "-"}</td>
                        <td>${escapeHtml(s.result_remark)}</td>
                    </tr>
                `;
            })
            .join("");

        tbody.querySelectorAll("tr[data-student-id]").forEach((row) => {
            row.addEventListener("click", () => {
                openStudentModal(row.getAttribute("data-student-id"));
            });
        });
    }

    function renderWatchlists(students) {
        const lowAtt = students.filter((s) => (s.attendance_pct || 0) < 75);
        const lowBody = el("lowAttendanceBody");
        lowBody.innerHTML =
            lowAtt.length === 0
                ? `<tr><td colspan="6" class="hint">No low-attendance students in current view.</td></tr>`
                : lowAtt
                      .map(
                          (s) => `
                    <tr class="clickable-row" data-student-id="${escapeHtml(s.student_id)}">
                        <td><strong>${escapeHtml(s.student_id)}</strong></td>
                        <td>${escapeHtml(s.student_name)}</td>
                        <td>${escapeHtml(s.class_section)}</td>
                        <td>${s.attended_classes}/${s.total_classes}</td>
                        <td><span class="pill pill-fail">${s.attendance_pct.toFixed(2)}%</span></td>
                        <td>${s.avg_marks.toFixed(2)}</td>
                    </tr>
                `
                      )
                      .join("");

        const failed = students.filter((s) => s.final_result === "FAIL");
        const failBody = el("failingStudentsBody");
        failBody.innerHTML =
            failed.length === 0
                ? `<tr><td colspan="5" class="hint">No failing students in current view.</td></tr>`
                : failed
                      .map(
                          (s) => `
                    <tr class="clickable-row" data-student-id="${escapeHtml(s.student_id)}">
                        <td><strong>${escapeHtml(s.student_id)}</strong></td>
                        <td>${escapeHtml(s.student_name)}</td>
                        <td>${escapeHtml(s.class_section)}</td>
                        <td><span class="pill pill-grade">${escapeHtml(s.grade)}</span></td>
                        <td>${escapeHtml(s.result_remark)}</td>
                    </tr>
                `
                      )
                      .join("");

        [lowBody, failBody].forEach((tbl) => {
            tbl.querySelectorAll("tr[data-student-id]").forEach((row) => {
                row.addEventListener("click", () => {
                    openStudentModal(row.getAttribute("data-student-id"));
                });
            });
        });
    }

    function renderIssues(issues) {
        const tbody = el("issuesTableBody");
        if (!issues || issues.length === 0) {
            tbody.innerHTML = `<tr><td colspan="6" class="hint">No data-quality issues logged.</td></tr>`;
            return;
        }
        tbody.innerHTML = issues
            .map(
                (i) => `
                <tr>
                    <td>${escapeHtml(i.source_file)}</td>
                    <td><strong>${escapeHtml(i.student_id)}</strong></td>
                    <td>${escapeHtml(i.subject_code)}</td>
                    <td><code>${escapeHtml(i.raw_value)}</code></td>
                    <td><span class="pill pill-warn">${escapeHtml(i.issue_type)}</span></td>
                    <td>${escapeHtml(i.action_taken)}</td>
                </tr>
            `
            )
            .join("");
    }

    function openStudentModal(studentId) {
        const student = state.students.find((s) => s.student_id === studentId);
        if (!student) return;

        const studentMarks = state.marks.filter((m) => m.student_id === studentId);

        el("modalTitle").textContent = `${student.student_id} — ${student.student_name}`;
        el("modalSubtitle").textContent = `Section: ${student.class_section} | Result: ${student.final_result} (${student.result_remark})`;

        const marksRows = studentMarks
            .map((m) => {
                const scoreBar =
                    m.marks !== null
                        ? `<div class="bar-track" style="width:120px;display:inline-block;vertical-align:middle;margin-right:8px;"><div class="bar-fill ${m.marks < 40 ? "red" : "green"}" style="width:${m.marks}%"></div></div><strong>${m.marks}</strong>`
                        : `<span class="pill pill-warn">NULL (${escapeHtml(m.exam_status)})</span>`;
                return `
                    <tr>
                        <td><strong>${escapeHtml(m.subject_code)}</strong></td>
                        <td>${scoreBar}</td>
                        <td>${escapeHtml(m.exam_status)}</td>
                    </tr>
                `;
            })
            .join("");

        el("modalBody").innerHTML = `
            <div class="modal-stats">
                <div class="modal-stat"><span>Avg Marks</span><strong>${student.avg_marks.toFixed(2)}</strong></div>
                <div class="modal-stat"><span>Attendance</span><strong>${student.attended_classes}/${student.total_classes} (${student.attendance_pct.toFixed(1)}%)</strong></div>
                <div class="modal-stat"><span>Grade</span><strong>${escapeHtml(student.grade)}</strong></div>
                <div class="modal-stat"><span>Merit Rank</span><strong>${student.merit_rank !== null ? "#" + student.merit_rank : "-"}</strong></div>
            </div>
            <table>
                <thead>
                    <tr>
                        <th>Subject</th>
                        <th>Marks (Out of 100)</th>
                        <th>Exam Status</th>
                    </tr>
                </thead>
                <tbody>${marksRows}</tbody>
            </table>
        `;

        el("studentModal").classList.remove("hidden");
    }

    function closeModal() {
        el("studentModal").classList.add("hidden");
    }

    function renderAll(data) {
        state = data;
        if (data.source_name) {
            el("dataSourceLabel").textContent = data.source_name;
        }
        renderKpis(data.kpis);
        renderSectionComparison(data.students);
        renderSubjectAverages(data.marks);
        renderGradeDistribution(data.students);
        renderScatterChart(data.students);
        renderStudentsTable(data.students);
        renderWatchlists(data.students);
        renderIssues(data.issues);
    }

    function currentFilterQuery() {
        return new URLSearchParams({
            section: el("filterSection").value,
            result: el("filterResult").value,
            grade: el("filterGrade").value,
            search: el("filterSearch").value.trim()
        }).toString();
    }

    async function applyFilters() {
        const response = await fetch(`/api/dashboard?${currentFilterQuery()}`);
        const data = await response.json();
        renderAll(data);
    }

    function setupEvents() {
        document.querySelectorAll(".tab-btn").forEach((btn) => {
            btn.addEventListener("click", () => {
                document.querySelectorAll(".tab-btn").forEach((b) => b.classList.remove("active"));
                document.querySelectorAll(".tab-panel").forEach((p) => p.classList.remove("active"));
                btn.classList.add("active");
                el(`tab-${btn.getAttribute("data-tab")}`).classList.add("active");
            });
        });

        document.querySelectorAll("th.sortable").forEach((th) => {
            th.addEventListener("click", () => {
                const key = th.getAttribute("data-sort");
                if (sortState.key === key) {
                    sortState.asc = !sortState.asc;
                } else {
                    sortState = { key, asc: true };
                }
                renderStudentsTable(state.students);
            });
        });

        ["filterSection", "filterResult", "filterGrade"].forEach((id) => {
            el(id).addEventListener("change", applyFilters);
        });
        el("filterSearch").addEventListener("input", applyFilters);

        el("resetFiltersBtn").addEventListener("click", () => {
            el("filterSection").value = "ALL";
            el("filterResult").value = "ALL";
            el("filterGrade").value = "ALL";
            el("filterSearch").value = "";
            applyFilters();
        });

        el("exportCsvBtn").addEventListener("click", () => {
            window.location.href = `/api/export-csv?${currentFilterQuery()}`;
        });

        el("runCleaningBtn").addEventListener("click", async () => {
            const btn = el("runCleaningBtn");
            btn.disabled = true;
            btn.textContent = "Running Pipeline...";
            try {
                const res = await fetch("/api/run-cleaning", { method: "POST" });
                const data = await res.json();
                el("filterSection").value = "ALL";
                el("filterResult").value = "ALL";
                el("filterGrade").value = "ALL";
                el("filterSearch").value = "";
                renderAll(data);
                showToast(data.message);
            } catch (err) {
                showToast("Error running cleaning pipeline.");
            } finally {
                btn.disabled = false;
                btn.textContent = "Re-run Cleaning Pipeline";
            }
        });

        el("closeModalBtn").addEventListener("click", closeModal);
        el("modalBackdrop").addEventListener("click", closeModal);
        document.addEventListener("keydown", (e) => {
            if (e.key === "Escape") closeModal();
        });
    }

    setupEvents();
    renderAll(window.INITIAL_DATA);
})();
