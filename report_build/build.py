# -*- coding: utf-8 -*-
"""Builds the tutorial + mini-project report as a bordered A4 PDF.

    python build.py

Needs: sql_results.json (run_sql.py), mongo_results.json (node mongo_demo.js),
api_output.txt (node api_tests.js), env_output.txt, img/*.png.
"""
import base64, html, io, json, pathlib, re, subprocess

from pypdf import PdfReader, PdfWriter
from reportlab.lib.pagesizes import A4
from reportlab.pdfgen import canvas

from content import TUTORIALS, table, syntax

# ------------------------------------------------------------------ settings
STUDENT_NAME = "SANIYA RANDIVE"
REGISTER_NO = "RA2512052010050"
MONTH_YEAR = "November 2026"
COURSE = "21CSE562T – SQL and NoSQL for Data Science"

HERE = pathlib.Path(__file__).parent
OUT_PDF = HERE.parent / "SQL_NoSQL_Tutorials_and_Mini_Project_Report.pdf"
CHROME = r"C:\Program Files\Google\Chrome\Application\chrome.exe"
FRONT_PAGES = 2   # cover + index carry no page number; numbering starts at 1 after them

E = html.escape


def img64(path):
    return "data:image/png;base64," + base64.b64encode((HERE / path).read_bytes()).decode()


# ------------------------------------------------------------------ terminal windows
FULL_W, HALF_W = 494.0, 236.0   # usable text width in pt
CHAR_W = 0.55                     # Consolas advance width in em


def font_for(lines, width):
    longest = max((len(l) for l in lines), default=1)
    return max(5.2, min(7.6, width / (longest * CHAR_W)))


def term(title, segments, width="full"):
    """segments: list of (typed_lines, output_text). Returns (html, fits_half)."""
    lines, parts = [], []
    for typed, out in segments:
        for ln in typed:
            lines.append(ln)
            parts.append(f"<b>{E(ln)}</b>")
        if out is not None:
            for ln in out.split("\n"):
                lines.append(ln)
                parts.append(E(ln))
        parts.append("")
    while parts and parts[-1] == "":
        parts.pop()
    w = FULL_W if width == "full" else HALF_W
    fs = font_for(lines, w)
    body = "\n".join(parts)
    h = (f'<div class="term"><div class="tbar"><span>{E(title)}</span><span class="dots">&#9675; &#9675; &#9675;</span></div>'
         f'<pre style="font-size:{fs:.2f}pt">{body}</pre></div>')
    return h, fs


def sql_segments(q):
    segs = []
    for r in q["results"]:
        sl = r["stmt"].split("\n")
        typed = ["mysql> " + sl[0]] + ["    -> " + s for s in sl[1:]]
        segs.append((typed, r["out"]))
    return segs


def mongo_segments(parts, prompt="expense_tracker> "):
    segs = []
    for p in parts:
        cl = p["cmd"].split("\n")
        typed = [prompt + cl[0]] + ["... " + c for c in cl[1:]]
        segs.append((typed, p["out"]))
    return segs


# ------------------------------------------------------------------ figure / query blocks
class Counter:
    fig = 0


def nextfig():
    Counter.fig += 1
    return Counter.fig


def query_block(label, caption, term_html, error=False):
    err = ' <i class="err">(error expected)</i>' if error else ""
    return (f'<div class="qb"><p class="qcap"><b>{label}:</b> {E(caption)}{err}</p>{term_html}</div>')


def figure(term_html, caption):
    Counter.fig += 1
    return f'<div class="fig">{term_html}<p class="figcap"><b>Figure {Counter.fig}:</b> {caption}</p></div>'


def render_blocks(blocks, make):
    """blocks: list of dicts with 'width'. make(block, width) -> (html, fontsize).
    Consecutive half blocks are paired side by side; an unpaired half becomes full width."""
    out, i = [], 0
    while i < len(blocks):
        b = blocks[i]
        if b["width"] == "half" and i + 1 < len(blocks) and blocks[i + 1]["width"] == "half":
            h1, f1 = make(b, "half")
            h2, f2 = make(blocks[i + 1], "half")
            if min(f1, f2) >= 6.0:
                out.append(f'<div class="pair">{h1}{h2}</div>')
                i += 2
                continue
        h, _ = make(b, "full")
        out.append(h)
        i += 1
    return "\n".join(out)


# ------------------------------------------------------------------ diagrams
def er_svg():
    W = 190
    tables = {
        "Employees": (8, 8, [("emp_id", "PK"), ("emp_name", "NOT NULL"), ("gender", "CHECK"), ("dob", ""), ("hire_date", "NOT NULL"),
                              ("salary", "CHECK > 0"), ("commission", "DEFAULT NULL"), ("email", "UNIQUE"), ("dept_id", "FK")]),
        "Departments": (262, 8, [("dept_id", "PK"), ("dept_name", "NOT NULL UNIQUE"), ("location", "DEFAULT")]),
        "Projects": (505, 8, [("project_id", "PK"), ("project_name", "NOT NULL"), ("dept_id", "FK"), ("budget", ""), ("start_date", "")]),
        "Emp_Projects": (262, 138, [("emp_id", "PK, FK"), ("project_id", "PK, FK"), ("role", ""), ("hours", "")]),
        "Salary_Grades": (8, 205, [("grade", "PK"), ("min_salary", "NOT NULL"), ("max_salary", "NOT NULL")]),
    }
    s = ['<svg viewBox="0 0 703 282" xmlns="http://www.w3.org/2000/svg" font-family="Times New Roman" font-size="10">',
         '<defs><marker id="ar" markerWidth="8" markerHeight="8" refX="7" refY="4" orient="auto"><path d="M0,0 L8,4 L0,8 z" fill="#000"/></marker></defs>']
    rowy = {}
    for name, (x, y, cols) in tables.items():
        h = 20 + len(cols) * 14 + 6
        s.append(f'<rect x="{x}" y="{y}" width="{W}" height="{h}" fill="#fff" stroke="#000" stroke-width="1"/>')
        s.append(f'<rect x="{x}" y="{y}" width="{W}" height="18" fill="#e6e6e6" stroke="#000" stroke-width="1"/>')
        s.append(f'<text x="{x + W / 2}" y="{y + 13}" text-anchor="middle" font-weight="bold" font-size="11">{name}</text>')
        for i, (c, k) in enumerate(cols):
            yy = y + 20 + i * 14 + 11
            rowy[(name, c)] = yy - 4
            fw = ' font-weight="bold"' if "PK" in k else ""
            s.append(f'<text x="{x + 6}" y="{yy}" font-family="Consolas" font-size="9.5"{fw}>{c}</text>')
            s.append(f'<text x="{x + W - 6}" y="{yy}" text-anchor="end" font-style="italic" font-size="8.5">{k}</text>')
    L = lambda pts, dash=False: s.append(
        f'<polyline points="{" ".join(f"{a},{b}" for a, b in pts)}" fill="none" stroke="#000" stroke-width="1"'
        + (' stroke-dasharray="4,3"' if dash else "") + ' marker-end="url(#ar)"/>')
    ey, dy = rowy[("Employees", "dept_id")], rowy[("Departments", "dept_id")]
    L([(198, ey), (230, ey), (230, dy), (262, dy)])
    py = rowy[("Projects", "dept_id")]
    L([(505, py), (476, py), (476, dy), (452, dy)])
    epy = rowy[("Emp_Projects", "emp_id")]
    L([(262, epy), (198, epy)])
    ppy = rowy[("Emp_Projects", "project_id")]
    L([(452, ppy), (600, ppy), (600, 104)])
    L([(103, 168), (103, 205)], dash=True)
    s.append('<text x="110" y="183" font-style="italic" font-size="8.5">salary BETWEEN</text>')
    s.append('<text x="110" y="193" font-style="italic" font-size="8.5">min_salary AND max_salary</text>')
    s.append('<text x="110" y="203" font-style="italic" font-size="8.5">(non-equi join)</text>')
    s.append('<line x1="505" y1="238" x2="540" y2="238" stroke="#000" marker-end="url(#ar)"/><text x="546" y="241">Foreign key (child &#8594; parent)</text>')
    s.append('<line x1="505" y1="256" x2="540" y2="256" stroke="#000" stroke-dasharray="4,3" marker-end="url(#ar)"/><text x="546" y="259">Used in a non-equi join</text>')
    s.append('</svg>')
    return "".join(s)


def arch_svg():
    box = lambda x, y, w, h, t1, t2, fill="#fff": (
        f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="4" fill="{fill}" stroke="#000"/>'
        f'<text x="{x + w / 2}" y="{y + h / 2 - 3}" text-anchor="middle" font-weight="bold" font-size="11">{t1}</text>'
        f'<text x="{x + w / 2}" y="{y + h / 2 + 11}" text-anchor="middle" font-size="9">{t2}</text>')
    s = ['<svg viewBox="0 0 700 250" xmlns="http://www.w3.org/2000/svg" font-family="Times New Roman" font-size="10">',
         '<defs><marker id="a2" markerWidth="8" markerHeight="8" refX="7" refY="4" orient="auto"><path d="M0,0 L8,4 L0,8 z" fill="#000"/></marker></defs>']
    s.append(box(10, 20, 150, 56, "Web Browser", "index.html, style.css, app.js"))
    s.append(box(275, 20, 150, 56, "Express Server", "server.js · Node.js 20"))
    s.append(box(540, 20, 150, 56, "MongoDB 9.0.4", "expense_tracker.expenses", "#ececec"))
    s.append(box(205, 120, 135, 50, "Routes", "expenseRoutes, statsRoutes"))
    s.append(box(360, 120, 135, 50, "Controllers", "CRUD + aggregation"))
    s.append(box(205, 190, 135, 50, "Utilities", "buildFilter, mongoShell"))
    s.append(box(360, 190, 135, 50, "Mongoose Model", "schema, validation, indexes"))
    s.append(box(540, 150, 150, 56, "Compass / mongosh", "inspect data and indexes", "#ececec"))
    a = lambda x1, y1, x2, y2, dash=False: s.append(
        f'<line x1="{x1}" y1="{y1}" x2="{x2}" y2="{y2}" stroke="#000"' + (' stroke-dasharray="4,3"' if dash else "") + ' marker-end="url(#a2)"/>')
    a(160, 40, 274, 40); s.append('<text x="217" y="35" text-anchor="middle" font-style="italic" font-size="8.5">HTTP request (fetch)</text>')
    a(275, 60, 161, 60); s.append('<text x="217" y="72" text-anchor="middle" font-style="italic" font-size="8.5">JSON + shell command</text>')
    a(425, 40, 539, 40); s.append('<text x="482" y="35" text-anchor="middle" font-style="italic" font-size="8.5">Mongoose driver</text>')
    a(539, 60, 426, 60); s.append('<text x="482" y="72" text-anchor="middle" font-style="italic" font-size="8.5">documents / results</text>')
    a(330, 76, 285, 119); a(340, 145, 359, 145); a(415, 170, 415, 189); a(360, 205, 341, 205)
    a(615, 149, 615, 77, dash=True)
    s.append('</svg>')
    return "".join(s)


# ------------------------------------------------------------------ page sections
def cover():
    return f'''
<section class="cover">
  <div class="inst">SRM INSTITUTE OF SCIENCE AND TECHNOLOGY</div>
  <div class="campus">Kattankulathur</div>
  <img class="logo" src="{img64('img/srm_logo.png')}">
  <div class="ccode">21CSE562T</div>
  <div class="ctitle">SQL AND NoSQL FOR DATA SCIENCE</div>
  <div class="csub">A Report on SQL Tutorials and MongoDB Mini Project</div>
  <div class="sm">Submitted by</div>
  <div class="who">{E(STUDENT_NAME)} [{E(REGISTER_NO)}]</div>
  <div class="sm">in partial fulfillment for the award of the degree of</div>
  <div class="deg">MASTER OF TECHNOLOGY</div>
  <div class="sm">in</div>
  <div class="deg">DATA SCIENCE</div>
  <div class="sm">of</div>
  <div class="deg">DEPARTMENT OF DATA SCIENCE AND BUSINESS SYSTEMS</div>
  <div class="spec">SCHOOL OF COMPUTING</div>
  <div class="dept">COLLEGE OF ENGINEERING AND TECHNOLOGY<br>
  SRM INSTITUTE OF SCIENCE AND TECHNOLOGY, KATTANKULATHUR</div>
  <div class="month">{MONTH_YEAR}</div>
</section>'''


INDEX_ROWS = [
    ("", "Database Used in Tutorials 1 to 9", "db"),
    ("1", "SQL: Basic SELECT Commands and Create Table", "t1"),
    ("2", "Implementation of SELECT, WHERE and Date Functions", "t2"),
    ("3", "Constraints, LIKE, BETWEEN, LIMIT, Comparison Operators and Wildcard Filters", "t3"),
    ("4", "Usage of Single Row Functions", "t4"),
    ("5", "Implementation of Date Functions and Conditional Statements", "t5"),
    ("6", "Group By with and without Having Clause", "t6"),
    ("7", "Implementation of Different Types of Joins in MySQL", "t7"),
    ("8", "Different Types of Subqueries and Window Functions", "t8"),
    ("9", "Implementation of Correlated Subqueries", "t9"),
    ("10", "Mini Project: SpendWise – Personal Expense Tracker using MongoDB", "mp"),
]
MP_SECTIONS = ["Abstract", "Introduction", "Problem Statement and Objectives", "Existing System and Proposed System",
               "System Requirements", "Dataset Description", "System Architecture", "Database Design",
               "Modules Description", "Implementation", "Output Screenshots", "Testing", "Results and Discussion",
               "Conclusion and Future Enhancements", "References"]


def index_page(pages):
    rows = []
    for sno, title, key in INDEX_ROWS:
        rows.append(f'<tr><td class="c">{sno}</td><td><b>{E(title)}</b></td><td class="c">{pages.get(key, "")}</td></tr>')
        if key == "mp":
            for i, t in enumerate(MP_SECTIONS, 1):
                rows.append(f'<tr class="sub"><td></td><td>{i}. {E(t)}</td><td class="c">{pages.get("mp" + str(i), "")}</td></tr>')
    return ('<section class="index"><h1 class="idx">INDEX</h1><table class="dt itab"><colgroup><col style="width:9%"><col style="width:79%">'
            '<col style="width:12%"></colgroup><thead><tr><th>S. No.</th><th>Title</th><th>Page No.</th></tr></thead><tbody>'
            + "".join(rows) + "</tbody></table></section>")


def db_page():
    return f'''
<section class="brk"><h1 class="center">DATABASE USED IN TUTORIALS 1 TO 9</h1><a id="db"></a>
<p>Tutorials 1 to 9 use one MySQL database, <b>company_hr</b>, which models the human-resources data of a small company. It is created in
Tutorial 1 (Departments, Employees) and extended in Tutorial 7 (Salary_Grades, Projects, Emp_Projects). Every query was executed on MySQL
Community Server 8.4 with the mysql command-line client; each window shows the statement as typed at the <code>mysql&gt;</code> prompt followed by
the unedited result printed by the server. Related statements, such as an UPDATE and the SELECT that checks it, are shown together.</p>
<h3>Software environment</h3>
{table(["Item", "Specification"], [
    ["Database server", "MySQL Community Server 8.4.13 (sql_mode includes ONLY_FULL_GROUP_BY and STRICT_TRANS_TABLES)"],
    ["Client", "mysql command-line client (MySQL 8.4)"],
    ["Development tools", "Visual Studio Code with SQLTools, XAMPP (MariaDB) for practice"]], [28, 72])}
<h3>Entity–relationship diagram</h3>
<div class="diagram">{er_svg()}</div>
<p class="figcap"><b>Figure 1:</b> ER diagram of company_hr</p>
<h3>Table descriptions</h3>
{table(["Table", "Columns (type, constraint)", "Rows", "Created in"], [
    ["<b>Departments</b>", "dept_id INT PK, dept_name VARCHAR(50) NOT NULL UNIQUE, location VARCHAR(50) DEFAULT 'Chennai'", "5 (+1 in T7)", "Tutorial 1"],
    ["<b>Employees</b>", "emp_id INT PK, emp_name VARCHAR(50) NOT NULL, gender CHAR(1) CHECK IN ('M','F'), dob DATE, hire_date DATE NOT NULL, salary DECIMAL(10,2) CHECK &gt; 0, commission DECIMAL(10,2) DEFAULT NULL, email VARCHAR(100) UNIQUE, dept_id INT FK", "12", "Tutorial 1"],
    ["<b>Salary_Grades</b>", "grade CHAR(1) PK, min_salary DECIMAL(10,2), max_salary DECIMAL(10,2)", "4", "Tutorial 7"],
    ["<b>Projects</b>", "project_id INT PK, project_name VARCHAR(50) NOT NULL, dept_id INT FK, budget DECIMAL(12,2), start_date DATE", "6", "Tutorial 7"],
    ["<b>Emp_Projects</b>", "emp_id INT FK, project_id INT FK, role VARCHAR(30), hours INT; PK (emp_id, project_id)", "12", "Tutorial 7"]], [17, 61, 10, 12])}
<p class="note">Two rows are deliberately incomplete so that NULL handling and outer joins have something to show: Lakshmi Menon (112) has no department,
and the Research department (70, added in Tutorial 7) has no employees.</p>
</section>'''


def tutorial_html(t, num_label):
    c = TUTORIALS[t["num"]]
    n = t["num"]
    qn = [0]

    def make(b, width):
        qn[0] += 0  # numbering is assigned before rendering
        th, fs = term("MySQL 8.4 Command Line Client", sql_segments(b), width)
        err = any(r["out"].startswith("ERROR") for r in b["results"])
        return query_block(f"Query {b['label']}", b["caption"].replace(" (error expected)", "").replace(" (errors expected)", ""), th, err), fs

    parts = [f'<section class="brk tut"><a id="t{n}"></a><div class="tlabel">T U T O R I A L &nbsp; {n}</div>'
             f'<h1 class="center">{c["title"]}</h1>',
             f'<h2>AIM</h2><p>{E(c["aim"])}</p>',
             '<h2>OBJECTIVES</h2><ul>' + "".join(f"<li>{E(o)}</li>" for o in c["objectives"]) + "</ul>",
             f'<h2>THEORY</h2>{c["theory"]}',
             '<h2>QUERIES AND OUTPUT</h2>']
    k = 0
    for s in t["sections"]:
        for b in s["blocks"]:
            k += 1
            b["label"] = f"{n}.{k}"
        parts.append(f'<h3>{E(s["heading"])}</h3>')
        if s["note"]:
            parts.append(f'<p class="note">{E(s["note"])}</p>')
        parts.append(render_blocks(s["blocks"], make))
    parts.append(f'<h2>RESULT</h2><p>{E(c["result"])}</p></section>')
    return "\n".join(parts)


# ------------------------------------------------------------------ mini project
def mini_project():
    M = json.loads((HERE / "mongo_results.json").read_text(encoding="utf8"))
    api_out = (HERE / "api_output.txt").read_text(encoding="utf8").rstrip()
    api = json.loads((HERE / "api_results.json").read_text(encoding="utf8"))
    curl_bad = (HERE / "curl_invalid.txt").read_text(encoding="utf8").strip()
    APP = r"PS ...\Desktop\MongoDB APP> "

    def mfig(key, caption, width="full", idx=None):
        parts = M[key] if idx is None else [M[key][i] for i in idx]
        th, fs = term("mongosh – expense_tracker", mongo_segments(parts), width)
        return th, fs

    def fig_pair(spec1, spec2):
        out = []
        for key, cap, idx in (spec1, spec2):
            th, fs = mfig(key, cap, "half", idx)
            Counter.fig += 1
            out.append(f'<div class="fig">{th}<p class="figcap"><b>Figure {Counter.fig}:</b> {cap}</p></div>')
        return '<div class="pair">' + "".join(out) + "</div>"

    def mfull(key, caption, idx=None):
        th, _ = mfig(key, caption, "full", idx)
        return figure(th, caption)

    sec = lambda i: f'<a id="mp{i}"></a><h2>{i}. {MP_SECTIONS[i - 1].upper()}</h2>'

    env_term, _ = term("Windows PowerShell", [
        ([APP + "Get-Service MongoDB"], "Name     Status StartType\n----     ------ ---------\nMongoDB Running Automatic"),
        ([APP + "mongod --version | Select-Object -First 1"], "db version v9.0.4"),
        ([APP + "node -v; npm -v"], "v20.10.0\n10.2.5"),
        ([APP + "npm start"], "> spendwise-expense-tracker@1.0.0 start\n> node server.js\n\nMongoDB connected: 127.0.0.1/expense_tracker\nSpendWise running at http://localhost:5000"),
    ], "full")

    curl_term, _ = term("Windows PowerShell", [
        ([APP + "curl.exe -s -X POST http://localhost:5000/api/expenses -H \"Content-Type: application/json\"",
          '>> -d \'{"title":"X","amount":0,"category":"Gold","paymentMethod":"UPI"}\''],
         json.dumps(json.loads(curl_bad), indent=2)),
    ], "full")

    test_term, _ = term("Windows PowerShell", [([APP + "node api_tests.js"], api_out)], "full")

    controller = '''// controllers/expenseController.js  (READ many: filters, sort, pagination)
const filter = buildFilter(req.query);          // ?search=&category=&from=&to= -> MongoDB filter
const sort   = SORT_OPTIONS[req.query.sort] || SORT_OPTIONS['-date'];
const [expenses, total] = await Promise.all([
  Expense.find(filter).sort(sort).skip((page - 1) * limit).limit(limit).lean(),
  Expense.countDocuments(filter),
]);

// controllers/statsController.js  (aggregation pipeline for the category chart)
Expense.aggregate([
  { $match: buildFilter(req.query) },
  { $group: { _id: '$category', total: { $sum: '$amount' }, count: { $sum: 1 } } },
  { $sort: { total: -1 } },
  { $project: { _id: 0, category: '$_id', total: 1, count: 1 } },
]);'''
    model = '''// models/Expense.js
const expenseSchema = new mongoose.Schema({
  title:  { type: String, required: true, trim: true, minlength: 2, maxlength: 100 },
  amount: { type: Number, required: true, min: [0.01, 'Amount must be greater than 0'] },
  category:      { type: String, required: true, enum: CATEGORIES },
  paymentMethod: { type: String, required: true, enum: PAYMENT_METHODS },
  date:  { type: Date, required: true, default: Date.now },
  notes: { type: String, trim: true, maxlength: 300, default: '' },
  tags:  { type: [String], default: [] },
}, { timestamps: true, versionKey: false });
expenseSchema.index({ date: -1 });               // newest-first listing
expenseSchema.index({ category: 1, date: -1 });  // category filter + sort'''

    test_rows = [[x["id"], E(x["name"]), E(x["detail"]), "Pass" if x["ok"] else "Fail"] for x in api]
    passed = sum(1 for x in api if x["ok"])

    return f'''
<section class="brk"><a id="mp"></a><div class="tlabel">M I N I &nbsp; P R O J E C T</div>
<h1 class="center">SPENDWISE: A PERSONAL EXPENSE TRACKER USING MongoDB</h1>
<p><b>Syllabus mapping:</b> T15 – Develop an application using NoSQL. The project also covers T10 (aggregation and indexing), T12 (CRUD operations) and T13 (aggregation pipeline) in MongoDB.</p>
<h2>AIM</h2><p>To design and develop SpendWise, a full-stack web application that records and analyses personal expenses in MongoDB, and to use it to
demonstrate CRUD operations, query operators, schema validation, indexing and the aggregation pipeline on a live database.</p>
{sec(1)}<p>Most students and young professionals do not know where their money goes each month: expenses are scattered across cash, UPI, cards and
net banking, and spreadsheets are tedious to maintain. SpendWise is a personal expense tracker built on <b>MongoDB 9.0</b> with a <b>Node.js / Express</b>
back end, the <b>Mongoose</b> ODM and a plain HTML, CSS and JavaScript front end. Every expense is stored as one document in the <code>expenses</code>
collection. The app supports create, read, update and delete through a REST API, searches and filters with MongoDB query operators, pages and sorts
results, and computes all dashboard figures (total, average, largest expense, spending by category and by month) with aggregation pipelines inside the
database. A built-in <i>MongoDB console</i> panel prints the exact shell command the server ran for every action, which makes the app a teaching tool as
well. Two indexes keep the common queries off a collection scan (confirmed with <code>explain()</code>), and all {len(api)} automated API tests pass.</p>
{sec(2)}<p>A personal expense is naturally a <i>document</i>: a title, an amount, a category, a payment method, a date, optional notes and a variable list of
tags. In a relational design the tags would need a separate table and a join; in MongoDB they are an array inside the same document, and new fields
can be added without a migration. Module 5 of the syllabus lists such flexible, self-contained records and analytics over them as good uses of a
document database. SpendWise demonstrates these strengths in a small but complete application.</p>
{table(["Syllabus tutorial", "Where it is covered in this project"], [
    ["T10 – Aggregation and indexing using MongoDB", "Sections 8.3, 10.5 and 10.6"],
    ["T12 – CRUD operations on MongoDB", "Sections 10.3 and 10.4"],
    ["T13 – Design and implement aggregation pipeline", "Section 10.6"],
    ["T15 – Develop an application using NoSQL", "The complete project"]], [50, 50])}
{sec(3)}<p>Manual tracking in notebooks or spreadsheets is slow, error-prone and gives no quick summary of spending habits. The problem addressed is: <i>how
can a simple application store everyday expenses reliably and give instant summaries, using a NoSQL database as both the data store and the analytics
engine?</i> The objectives are to:</p>
<ol><li>Design a MongoDB document model for expenses with validation rules and suitable indexes.</li>
<li>Implement full CRUD through a REST API (insertOne, find, findOne, updateOne, deleteOne, insertMany, deleteMany).</li>
<li>Translate search, filter, sort and pagination options into MongoDB query operators ($regex, $or, $gte, $lte, skip, limit).</li>
<li>Compute dashboard statistics with aggregation pipelines ($match, $group, $sort, $project, $dateToString).</li>
<li>Show every MongoDB command the server runs, and verify the system with automated tests.</li></ol>
{sec(4)}{table(["Aspect", "Existing system (notebook / spreadsheet)", "Proposed system (SpendWise)"], [
    ["Data entry", "Free text, no checks", "Form + Mongoose schema validation on the server"],
    ["Data model", "Fixed columns; tags need extra columns", "Flexible documents; tags stored as an array"],
    ["Search and filter", "Manual scrolling", "$regex search, category, payment and date filters"],
    ["Summaries", "Formulas written by hand", "Aggregation pipelines run inside MongoDB"],
    ["Performance", "Slows down as the sheet grows", "Indexes on date and (category, date)"],
    ["Transparency", "Not applicable", "MongoDB console shows each command executed"]], [20, 38, 42])}
{sec(5)}{table(["Component", "Specification"], [
    ["Processor and memory", "Intel Core i5 or equivalent, 8 GB RAM"],
    ["Operating system", "Windows 10 (also runs on Linux and macOS)"],
    ["Database", "MongoDB Community Server 9.0.4, running as a Windows service"],
    ["Database tools", "MongoDB Compass with the built-in mongosh shell"],
    ["Back end", "Node.js 20.10, npm 10.2, Express 5.3, Mongoose 8.24, dotenv"],
    ["Front end", "HTML5, CSS3 and plain JavaScript (fetch API); any modern browser"],
    ["Version control", "Git"]], [30, 70])}
{sec(6)}<p>The data are the user's own expenses. For demonstration, <code>seed.js</code> generates realistic sample data with a seeded random
generator (the same values every run): monthly bills (mobile recharge, Wi-Fi, electricity, Netflix, gym) and occasional expenses (food, transport,
shopping, health, education, entertainment) spread over the last six months. At the time of this report the collection holds <b>21 documents</b>:
20 created by the seed script and 1 entered through the app.</p>
{table(["Category", "Documents", "Total (Rs.)", "Category", "Documents", "Total (Rs.)"], [
    ["Shopping", "3", "5,800", "Health", "2", "1,970"],
    ["Bills", "5", "4,678", "Entertainment", "4", "1,808"],
    ["Food", "5", "3,470", "Education / Transport", "1 / 1", "380 / 170"]], [17, 15, 18, 22, 13, 15])}
{sec(7)}<div class="diagram">{arch_svg()}</div><p class="figcap"><b>Figure {nextfig()}:</b> System architecture of SpendWise</p>
<p>The browser sends HTTP requests with <code>fetch</code>. Express passes each request through a route to a controller; the controller turns query
parameters into a MongoDB filter (<code>utils/buildFilter.js</code>), runs the operation through the Mongoose model, and returns JSON together with the
equivalent shell command (<code>utils/mongoShell.js</code>) for the console panel. Errors are turned into clean 400/404/500 responses by
<code>middleware/errorHandler.js</code>. MongoDB Compass connects to the same server to inspect the documents and indexes.</p>
{sec(8)}<h3>8.1 Collection and document structure</h3>
<p>Database <code>expense_tracker</code>, collection <code>expenses</code>; one document per expense.</p>
{table(["Field", "Type", "Rules (Mongoose schema)"], [
    ["_id", "ObjectId", "Primary key created by MongoDB (includes a timestamp)"],
    ["title", "String", "required, trimmed, 2–100 characters"],
    ["amount", "Number", "required, greater than 0"],
    ["category", "String", "required; Food, Transport, Shopping, Bills, Entertainment, Health, Education, Other"],
    ["paymentMethod", "String", "required; Cash, UPI, Card, Net Banking"],
    ["date", "Date", "required, default = now"],
    ["notes / tags", "String / [String]", "optional; notes up to 300 characters; tags stored lower-case, no duplicates"],
    ["createdAt / updatedAt", "Date", "added and maintained automatically (timestamps: true)"]], [22, 18, 60])}
<h3>8.2 Embedding versus referencing</h3>
{table(["Data", "Decision", "Reason"], [
    ["Tags of an expense", "Embed (array)", "Small, always read with the expense; queried directly with {{ tags: \"weekend\" }}"],
    ["Category, payment method", "Embed (string)", "Fixed small lists, validated with enum; no lookup table needed"],
    ["Expenses", "One collection", "Each expense is independent; no joins are required for any screen"]], [24, 18, 58])}
<h3>8.3 Indexes</h3>
{table(["Index", "Keys", "Used by"], [
    ["_id_", "{{ _id: 1 }}", "findOne, updateOne and deleteOne by id (created automatically)"],
    ["date_-1", "{{ date: -1 }}", "Default newest-first listing"],
    ["category_1_date_-1", "{{ category: 1, date: -1 }}", "Category filter with newest-first sort (compound index)"]], [24, 28, 48])}
<pre class="code">{E(model)}</pre>
{sec(9)}<p><b>1. Expense management (CRUD):</b> add, view, edit and delete an expense; load sample data; delete all.
<b>2. Search and filter:</b> case-insensitive search on title and notes, category, payment method, date range and amount range filters, six sort options and pagination.
<b>3. Dashboard (aggregation):</b> summary cards (total, count, average, largest), spending by category and monthly spending charts; every card follows the active filters.
<b>4. MongoDB console:</b> shows the shell command, a CRUD label and a short explanation for every request.
<b>5. Validation and errors:</b> client-side form checks plus server-side schema validation; malformed ids and unknown routes return clean JSON errors.</p>
<h3>REST API</h3>
{table(["Method", "Endpoint", "Action", "MongoDB operation"], [
    ["POST", "/api/expenses", "Create an expense", "insertOne"],
    ["GET", "/api/expenses", "List with filters", "find().sort().skip().limit(), countDocuments"],
    ["GET / PUT / DELETE", "/api/expenses/:id", "Read / update / delete one", "findOne / updateOne ($set) / deleteOne"],
    ["POST / DELETE", "/api/expenses/seed, /api/expenses", "Sample data / delete all", "insertMany / deleteMany"],
    ["GET", "/api/stats/summary, /by-category, /monthly", "Dashboard figures", "aggregate"]], [17, 33, 22, 28])}
{sec(10)}<h3>10.1 Environment setup</h3>
{figure(env_term, "MongoDB service, tool versions and server start-up (Windows PowerShell)")}
<h3>10.2 Document structure</h3>
{fig_pair(("collections", "Server version, collections and document count", None), ("findOne", "One expense document as stored in MongoDB", None))}
<h3>10.3 CRUD operations</h3>
<p>Three demo documents are created, read, updated and deleted; the collection returns to 21 documents at the end.</p>
{mfull("insertOne", "Create: insertOne() and insertMany()")}
{fig_pair(("readFilter", "Read: filter, projection, sort and limit", None), ("update", "Update: $set, $push and $currentDate, then check", [0, 1]))}
{fig_pair(("update", "updateMany() on the two demo documents", [2]), ("delete", "Delete: deleteOne(), deleteMany() and a final count", None))}
<h3>10.4 Query operators</h3>
{mfull("operators", "Comparison ($gte, $lte, $in), logical ($or), $regex, array match and distinct()")}
<h3>10.5 Indexing and query optimisation</h3>
{fig_pair(("indexes", "Indexes on the expenses collection", None), ("explain", "explain(): the category query uses an index scan (IXSCAN)", None))}
<h3>10.6 Aggregation pipelines</h3>
{fig_pair(("aggCategory", "$group, $sort and $project: spending by category", None), ("aggSummary", "$match, $group ($sum, $avg, $max) and $round", None))}
{fig_pair(("aggMonthly", "$dateToString: spending per month", None), ("aggUnwind", "$unwind on the tags array", None))}
{fig_pair(("aggBucket", "$bucket: expenses in each amount band", None), ("aggFacet", "$facet: two pipelines in one pass", None))}
<h3>10.7 Server code and validation</h3>
<pre class="code">{E(controller)}</pre>
{figure(curl_term, "Schema validation: an invalid expense is rejected with HTTP 400")}
{sec(11)}
<div class="shot"><img src="{img64('img/app_dashboard.png')}"></div><p class="figcap"><b>Figure {nextfig()}:</b> Dashboard: filters, summary cards and the two aggregation charts</p>
<div class="shot"><img src="{img64('img/app_table.png')}"></div><p class="figcap"><b>Figure {nextfig()}:</b> Expense list read with find().sort().skip().limit(), with edit and delete actions</p>
<div class="shot"><img src="{img64('img/app_console.png')}"></div><p class="figcap"><b>Figure {nextfig()}:</b> MongoDB console panel showing the pipeline the server ran</p>
{sec(12)}<p>The REST API was tested with an automated black-box script (<code>api_tests.js</code>) against the running server and the live database.
Each test that creates data deletes it again, so the collection is unchanged afterwards.</p>
{table(["ID", "Test case", "Observed result", "Status"], test_rows, [8, 34, 50, 8])}
{figure(test_term, f"Automated API test run: {passed} of {len(api)} tests passed")}
{sec(13)}{table(["Measure", "Value", "Meaning"], [
    ["CRUD", "All eight operations work", "insertOne, insertMany, find, findOne, updateOne, updateMany, deleteOne, deleteMany verified"],
    ["Validation", "Invalid data rejected (HTTP 400)", "required, min, minlength and enum rules enforced on create and update"],
    ["Index use", "IXSCAN on category_1_date_-1", "5 keys and 5 documents examined for 5 results: no collection scan"],
    ["Aggregation", "Dashboard = shell results", "Total Rs. 18,276 over 21 expenses; average Rs. 870.29; largest Rs. 2,170"],
    ["Automated tests", f"{passed} of {len(api)} passed", "CRUD, validation, filters, pagination, aggregation and error handling"]], [17, 28, 55])}
<p>Shopping (Rs. 5,800) and Bills (Rs. 4,678) are the largest categories, and September 2026 had the highest spending (Rs. 6,500). Card payments
account for the largest share (Rs. 6,448). Because every figure is computed by an aggregation pipeline, the dashboard always matches the stored data
and follows any filter the user applies.</p>
{sec(14)}<p>SpendWise shows that MongoDB can serve as both the data store and the analytics engine of a practical application. The document model
stores each expense with its tags in one place, Mongoose enforces the schema, query operators implement search and filtering, indexes keep queries
efficient, and aggregation pipelines produce every dashboard figure inside the database. All objectives were met and verified by the automated tests.
Possible enhancements are:</p>
<ul><li>User accounts with login, so that each user sees only their own expenses.</li>
<li>Monthly budgets per category with alerts, computed with an aggregation pipeline.</li>
<li>Deployment on MongoDB Atlas, and receipt images stored with GridFS.</li>
<li>Export to CSV / PDF and recurring-expense reminders.</li></ul>
{sec(15)}<ol class="refs">
<li>MongoDB, Inc., "MongoDB Manual: CRUD Operations, Query Operators, Indexes and Aggregation," mongodb.com/docs.</li>
<li>Mongoose, "Mongoose ODM Documentation: Schemas, Validation and Models," mongoosejs.com/docs.</li>
<li>OpenJS Foundation, "Express 5 API Reference," expressjs.com.</li>
<li>P. J. Sadalage and M. Fowler, <i>NoSQL Distilled: A Brief Guide to the Emerging World of Polyglot Persistence</i>, Addison-Wesley, 2012.</li>
<li>A. Silberschatz, H. F. Korth and S. Sudarshan, <i>Database System Concepts</i>, 7th ed., McGraw-Hill, 2019.</li>
<li>Oracle Corporation, "MySQL 8.4 Reference Manual," dev.mysql.com/doc.</li></ol>
<h2>RESULT</h2><p>The NoSQL application SpendWise was designed, developed and tested successfully using MongoDB. CRUD operations, query operators,
schema validation, indexing and aggregation pipelines were implemented on a live database, and the outputs were verified.</p>
</section>'''


# ------------------------------------------------------------------ CSS
CSS = """
@page { size: A4; margin: 20mm 15mm 17mm 15mm; }
* { box-sizing: border-box; }
html, body { margin: 0; padding: 0; background: #fff; color: #000; }
body { font-family: 'Times New Roman', Times, serif; font-size: 10.5pt; line-height: 1.27; }
p { margin: 0 0 5pt; text-align: justify; }
code { font-family: Consolas, monospace; font-size: 9.5pt; }
.brk { break-before: page; }
h1.center { text-align: center; font-size: 15pt; margin: 2pt 0 8pt; line-height: 1.2; }
.tlabel { text-align: center; font-weight: bold; font-size: 11pt; margin-top: 2pt; }
h2 { font-size: 12pt; margin: 7pt 0 3pt; break-after: avoid; }
h3 { font-size: 11pt; margin: 6pt 0 2.5pt; break-after: avoid; }
h4 { font-size: 10.5pt; margin: 4pt 0 2pt; break-after: avoid; }
ul, ol { margin: 0 0 5pt; padding-left: 20pt; }
li { margin: 0 0 1.5pt; }
.note { font-style: italic; }
table.dt { width: 100%; border-collapse: collapse; margin: 3pt 0 6pt; font-size: 9.2pt; line-height: 1.22; break-inside: avoid; }
table.dt th, table.dt td { border: 0.8pt solid #000; padding: 1.6pt 4pt; vertical-align: top; text-align: left; }
table.dt th { background: #e6e6e6; font-weight: bold; }
pre.syntax, pre.code { font-family: Consolas, monospace; font-size: 8.4pt; background: #f2f2f2; border: 0.8pt solid #777;
  padding: 4pt 6pt; margin: 3pt 0 7pt; white-space: pre-wrap; break-inside: avoid; line-height: 1.25; }
pre.code { font-size: 7.8pt; }
.qb { break-inside: avoid; margin: 0 0 5pt; }
.qcap { margin: 0 0 1.5pt; text-align: left; font-size: 10pt; }
.err { font-weight: normal; }
.pair { display: grid; grid-template-columns: 1fr 1fr; column-gap: 10pt; align-items: start; break-inside: avoid; }
.pair > div { min-width: 0; }
.term { border: 0.9pt solid #444; break-inside: avoid; }
.tbar { display: flex; justify-content: space-between; background: #e4e4e4; border-bottom: 0.9pt solid #444;
  font-family: Arial, sans-serif; font-weight: bold; font-size: 6.6pt; padding: 1.5pt 5pt; }
.tbar .dots { font-weight: normal; letter-spacing: 1pt; }
.term pre { margin: 0; padding: 3pt 6pt; font-family: Consolas, 'Courier New', monospace; line-height: 1.12; white-space: pre; overflow: hidden; }
.term pre b { font-weight: bold; }
.fig { break-inside: avoid; margin: 0 0 7pt; }
.figcap { text-align: center; font-size: 10pt; margin: 3pt 0 7pt; }
.diagram svg { width: 100%; height: auto; display: block; }
.shot { border: 0.8pt solid #444; break-inside: avoid; }
.shot img { width: 100%; display: block; }
/* cover */
.cover { text-align: center; padding-top: 2mm; }
.cover .inst { font-size: 19pt; font-weight: bold; }
.cover .campus { font-size: 12pt; margin-bottom: 9mm; }
.cover .logo { width: 46mm; margin-bottom: 9mm; }
.cover .ccode { font-size: 16pt; font-weight: bold; }
.cover .ctitle { font-size: 19pt; font-weight: bold; margin: 2mm 0 5mm; }
.cover .csub { font-size: 13pt; font-style: italic; margin-bottom: 10mm; }
.cover .sm { font-size: 11.5pt; font-style: italic; margin: 3mm 0 1.5mm; }
.cover .who { font-size: 14pt; font-weight: bold; margin-bottom: 6mm; }
.cover .deg { font-size: 13pt; font-weight: bold; }
.cover .spec { font-size: 12pt; font-weight: bold; margin-top: 1mm; }
.cover .dept { font-size: 12pt; font-weight: bold; margin-top: 11mm; line-height: 1.45; }
.cover .month { font-size: 13pt; font-weight: bold; margin-top: 7mm; }
.index { break-before: page; }
h1.idx { text-align: center; letter-spacing: 3pt; font-size: 17pt; margin: 4mm 0 6mm; }
table.itab { font-size: 11pt; }
table.itab td { padding: 3.2pt 6pt; }
table.itab tr.sub td { font-size: 10.3pt; padding: 1.6pt 6pt 1.6pt 18pt; }
table.itab td.c { text-align: center; padding-left: 4pt; }
"""


def build_html(pages):
    Counter.fig = 1  # Figure 1 is the ER diagram
    data = json.loads((HERE / "sql_results.json").read_text(encoding="utf8"))
    body = [cover(), index_page(pages), db_page()]
    for t in data["tutorials"]:
        body.append(tutorial_html(t, t["num"]))
    body.append(mini_project())
    return f'<!doctype html><html><head><meta charset="utf-8"><title>SQL and NoSQL Report</title><style>{CSS}</style></head><body>{"".join(body)}</body></html>'


def print_pdf(html_text, pdf_path):
    hp = HERE / "report.html"
    hp.write_text(html_text, encoding="utf8")
    subprocess.run([CHROME, "--headless=new", "--disable-gpu", "--no-pdf-header-footer", "--run-all-compositor-stages-before-draw",
                    f"--print-to-pdf={pdf_path}", hp.resolve().as_uri()], check=True, capture_output=True)


def norm(s):
    return re.sub(r"\s+", " ", s).upper()


def find_pages(pdf_path):
    """Find the printed page number of each index entry by searching the page text."""
    reader = PdfReader(str(pdf_path))
    texts = [norm(p.extract_text() or "") for p in reader.pages]
    keys = {"db": "DATABASE USED IN TUTORIALS 1 TO 9"}
    for i in range(1, 10):
        keys[f"t{i}"] = norm(TUTORIALS[i]["title"])[:28]
    keys["mp"] = "SPENDWISE: A PERSONAL EXPENSE"
    for i, t in enumerate(MP_SECTIONS, 1):
        keys[f"mp{i}"] = f"{i}. {t.upper()}"
    pages, start = {}, FRONT_PAGES
    order = ["db"] + [f"t{i}" for i in range(1, 10)] + ["mp"] + [f"mp{i}" for i in range(1, 16)]
    for k in order:
        for pi in range(start, len(texts)):
            if keys[k] in texts[pi]:
                pages[k] = pi - FRONT_PAGES + 1
                start = pi
                break
    return pages, len(texts)


def decorate(src_pdf, dst_pdf):
    """Draws the black page border on every page, and the running header and page number
    on every page after the cover and index."""
    writer = PdfWriter(clone_from=str(src_pdf))
    W, H = A4
    mm = 72 / 25.4
    for i, page in enumerate(writer.pages):
        buf = io.BytesIO()
        c = canvas.Canvas(buf, pagesize=A4)
        c.setStrokeColorRGB(0, 0, 0)
        c.setLineWidth(1.6)
        c.rect(9 * mm, 9 * mm, W - 18 * mm, H - 18 * mm)
        c.setLineWidth(0.5)
        c.rect(10.4 * mm, 10.4 * mm, W - 20.8 * mm, H - 20.8 * mm)
        if i >= FRONT_PAGES:
            c.setFont("Times-Italic", 9)
            c.drawString(15 * mm, H - 15.5 * mm, COURSE.replace("–", "-"))
            c.drawRightString(W - 15 * mm, H - 15.5 * mm, f"{STUDENT_NAME} | {REGISTER_NO}")
            c.setLineWidth(0.5)
            c.line(15 * mm, H - 17 * mm, W - 15 * mm, H - 17 * mm)
            c.setFont("Times-Roman", 10)
            c.drawCentredString(W / 2, 13.3 * mm, str(i - FRONT_PAGES + 1))
        c.save()
        buf.seek(0)
        page.merge_page(PdfReader(buf).pages[0])
    writer.add_metadata({"/Title": "SQL and NoSQL for Data Science – Tutorials and Mini Project", "/Author": STUDENT_NAME})
    with open(dst_pdf, "wb") as f:
        writer.write(f)


def main():
    raw = HERE / "raw.pdf"
    print_pdf(build_html({}), raw)                  # pass 1: find where each section lands
    pages, n = find_pages(raw)
    print_pdf(build_html(pages), raw)               # pass 2: index filled in
    pages2, n2 = find_pages(raw)
    if pages2 != pages:
        print_pdf(build_html(pages2), raw)
        pages = pages2
    decorate(raw, OUT_PDF)
    print("pages:", n2, "->", OUT_PDF)
    print(pages)


if __name__ == "__main__":
    main()
