# Name: Dorcas Izabayo | Student ID: 28870 | Group: B (Tuesday)
# Project: CutWise Project | Phase VII
"""Build the editable 10-slide CutWise Phase VII presentation."""

from pathlib import Path

from pptx import Presentation
from pptx.dml.color import RGBColor
from pptx.enum.shapes import MSO_SHAPE
from pptx.enum.text import MSO_ANCHOR, PP_ALIGN
from pptx.util import Inches, Pt


ROOT = Path(__file__).resolve().parents[2]
OUT = Path(__file__).resolve().parent / "B_28870_Dorcas_CutWise_presentation.pptx"
NAVY = "14283F"
INK = "1F3447"
MUTED = "607386"
PAPER = "F5F8FA"
TEAL = "147D89"
GOLD = "D49A46"
RED = "B24E3C"
WHITE = "FFFFFF"
LIGHT = "E4EDF2"


def rgb(value: str) -> RGBColor:
    return RGBColor.from_string(value)


prs = Presentation()
prs.slide_width = Inches(13.333)
prs.slide_height = Inches(7.5)
blank = prs.slide_layouts[6]


def textbox(slide, x, y, w, h, text, size=18, color=INK, bold=False,
            font="Aptos", align=PP_ALIGN.LEFT, valign=MSO_ANCHOR.TOP,
            margin=0.04):
    shape = slide.shapes.add_textbox(Inches(x), Inches(y), Inches(w), Inches(h))
    frame = shape.text_frame
    frame.clear()
    frame.word_wrap = True
    frame.margin_left = Inches(margin)
    frame.margin_right = Inches(margin)
    frame.margin_top = Inches(margin)
    frame.margin_bottom = Inches(margin)
    frame.vertical_anchor = valign
    for index, line in enumerate(text.split("\n")):
        p = frame.paragraphs[0] if index == 0 else frame.add_paragraph()
        p.alignment = align
        p.space_after = Pt(size * 0.38)
        run = p.add_run()
        run.text = line
        run.font.name = font
        run.font.size = Pt(size)
        run.font.bold = bold
        run.font.color.rgb = rgb(color)
    return shape


def rect(slide, x, y, w, h, fill, line=None, radius=True):
    kind = MSO_SHAPE.ROUNDED_RECTANGLE if radius else MSO_SHAPE.RECTANGLE
    shape = slide.shapes.add_shape(kind, Inches(x), Inches(y), Inches(w), Inches(h))
    shape.fill.solid()
    shape.fill.fore_color.rgb = rgb(fill)
    shape.line.fill.background() if line is None else None
    if line:
        shape.line.color.rgb = rgb(line)
        shape.line.width = Pt(1)
    return shape


def bg(slide, color=PAPER):
    fill = slide.background.fill
    fill.solid()
    fill.fore_color.rgb = rgb(color)


def header(slide, section, title, subtitle=None):
    textbox(slide, 0.58, 0.25, 5.5, 0.3, section.upper(), 10, TEAL, True)
    textbox(slide, 0.58, 0.58, 12.15, 0.55, title, 27, NAVY, True)
    if subtitle:
        textbox(slide, 0.60, 1.16, 12.0, 0.45, subtitle, 13, MUTED)


def footer(slide, number):
    textbox(slide, 0.58, 7.16, 10.6, 0.2,
            "CutWise · Dorcas Izabayo · 28870 · Group B (Tuesday)", 8, MUTED)
    textbox(slide, 12.05, 7.12, 0.65, 0.25, f"{number:02d} / 10", 8, MUTED,
            align=PP_ALIGN.RIGHT)


def bullet_list(slide, x, y, w, items, size=16, color=INK, gap=0.5):
    cursor = y
    for item in items:
        textbox(slide, x, cursor, 0.24, 0.34, "•", size + 2, TEAL, True)
        text_shape = textbox(slide, x + 0.28, cursor, w - 0.3, gap, item, size, color)
        cursor += gap
    return cursor


# 1 — Title
s = prs.slides.add_slide(blank); bg(s, NAVY)
rect(s, 0.72, 0.68, 0.16, 5.95, TEAL, radius=False)
textbox(s, 1.15, 0.82, 10.8, 0.34, "INSY 8311 · DATABASE DEVELOPMENT WITH PL/SQL", 13, "9ED8D9", True)
textbox(s, 1.12, 1.62, 10.8, 1.58, "CutWise", 50, WHITE, True)
textbox(s, 1.15, 3.0, 10.6, 0.94, "Textile Cutting Yield\n& Offcut Recovery", 27, "DDE8EE", True)
textbox(s, 1.15, 4.62, 8.7, 0.95,
        "Dorcas Izabayo · Student 28870\nGroup B (Tuesday) · Instructor Eric Maniraguha", 17, WHITE)
rect(s, 9.73, 5.95, 2.75, 0.72, "203C54")
textbox(s, 9.86, 6.03, 2.5, 0.48, "GitHub URL: add before submission", 10, "FFE1A6", True,
        align=PP_ALIGN.CENTER, valign=MSO_ANCHOR.MIDDLE)
textbox(s, 1.15, 6.78, 7.7, 0.3, "PDB: B_28870_DORCAS_CUTWISE_DB", 12, "9ED8D9", True)

# 2 — Problem
s = prs.slides.add_slide(blank); bg(s); header(s, "02 · Problem", "Material loss is hard to explain after a cut",
    "Small apparel and bag workshops often rely on paper notes for stock and cutting-room records.")
cards = [
    ("01", "Weak traceability", "A roll, batch, pattern, cut, and assembly stage may be recorded separately."),
    ("02", "Waste is unclear", "Without issued, usable, recovered, and scrap quantities, yield is difficult to reconcile."),
    ("03", "Decisions arrive late", "Managers lack a consistent view of remaining stock, work in progress, and exceptions."),
]
for i, (num, title, body) in enumerate(cards):
    x = 0.65 + i * 4.15
    rect(s, x, 2.15, 3.82, 3.2, WHITE, LIGHT)
    textbox(s, x + 0.24, 2.4, 0.65, 0.45, num, 24, TEAL, True)
    textbox(s, x + 0.24, 3.02, 3.25, 0.55, title, 19, NAVY, True)
    textbox(s, x + 0.24, 3.72, 3.28, 1.15, body, 15, MUTED)
rect(s, 0.65, 5.82, 12.1, 0.7, "E4EDF2")
textbox(s, 0.92, 5.98, 11.5, 0.4,
        "Data boundary: the UCI benchmark has productivity data, not verified fabric, cutting, scrap, or offcut measurements.",
        13, NAVY, True)
footer(s, 2)

# 3 — Solution and objectives
s = prs.slides.add_slide(blank); bg(s); header(s, "03 · Solution", "A traceable database workflow with rules at the source",
    "CutWise separates observed benchmark facts from the workshop records the schema is ready to capture.")
rect(s, 0.68, 2.0, 5.85, 4.55, NAVY)
textbox(s, 1.02, 2.35, 5.2, 0.45, "MAIN OBJECTIVE", 12, "9ED8D9", True)
textbox(s, 1.02, 2.95, 4.95, 1.27,
        "Track material from receipt through batch cutting, recovery, and assembly.", 23, WHITE, True)
textbox(s, 1.02, 4.62, 5.1, 1.22,
        "The database enforces constraints and date rules; PL/SQL coordinates multi-step changes and records audit evidence.", 15, "DDE8EE")
textbox(s, 7.0, 2.08, 5.4, 0.42, "SPECIFIC OBJECTIVES", 12, TEAL, True)
bullet_list(s, 7.0, 2.7, 5.3, [
    "Normalize the real productivity benchmark and preserve source quality issues.",
    "Keep workshop material and cutting data separate until verified measurements exist.",
    "Calculate scrap, remaining stock, and batch progress consistently.",
    "Protect weekday/holiday changes and retain allowed/denied audit records.",
], 15, gap=0.82)
footer(s, 3)

# 4 — Data and design
s = prs.slides.add_slide(blank); bg(s); header(s, "04 · Data & design", "A 3NF benchmark model and a separate workshop model",
    "UCI Productivity Prediction of Garment Employees · CC BY 4.0 · 1,197 records · 15 fields.")
erd = ROOT / "docs/design/erd.png"
s.shapes.add_picture(str(erd), Inches(0.62), Inches(1.95), width=Inches(7.2), height=Inches(3.7))
rect(s, 8.15, 2.02, 4.53, 1.75, WHITE, LIGHT)
textbox(s, 8.45, 2.25, 3.95, 0.35, "BENCHMARK MODEL", 11, TEAL, True)
textbox(s, 8.45, 2.75, 3.95, 0.8, "DEPARTMENT · PRODUCTION_TEAM\nPRODUCTION_DAY · PRODUCTIVITY_OBSERVATION", 14, NAVY, True)
rect(s, 8.15, 4.05, 4.53, 1.75, WHITE, LIGHT)
textbox(s, 8.45, 4.28, 3.95, 0.35, "WORKSHOP MODEL", 11, "B66B3C", True)
textbox(s, 8.45, 4.78, 3.95, 0.85, "Nine tables for rolls, products, patterns, batches, cuts, offcuts, assembly, and alerts. No workshop rows are invented.", 13, NAVY)
textbox(s, 0.75, 6.0, 11.8, 0.55,
        "Quality checks: 506 WIP blanks retained as NULL; 37 actual_productivity values above 1 preserved for investigation.", 12, MUTED, True)
textbox(s, 0.75, 6.55, 11.8, 0.28,
        "Source: Productivity Prediction of Garment Employees [Dataset]. (2020). UCI Machine Learning Repository. https://doi.org/10.24432/C51S6D", 8, MUTED)
footer(s, 4)

# 5 — Business process (Phase I artifact deliberately not fabricated)
s = prs.slides.add_slide(blank); bg(s); header(s, "05 · Business process", "Phase I swimlane model must be inserted by the student",
    "The Phase I assignment requires the student's own published BPMN or activity diagram and explanation.")
rect(s, 0.82, 2.0, 11.7, 3.72, "FFF5E5", "E7C486")
textbox(s, 1.2, 2.45, 10.9, 0.45, "PHASE I SOURCE WAS NOT IN THIS WORKSPACE", 17, "8E5C17", True,
        align=PP_ALIGN.CENTER)
textbox(s, 1.55, 3.2, 10.25, 1.23,
        "Insert the published student-created swimlane diagram here and add the public view link to the root README. Do not substitute a generated or copied process model.",
        20, NAVY, True, align=PP_ALIGN.CENTER, valign=MSO_ANCHOR.MIDDLE)
textbox(s, 1.45, 4.85, 10.45, 0.45,
        "The Phase I exam brief prohibits generative-AI creation or modification of Phase I work.",
        13, "8E5C17", align=PP_ALIGN.CENTER)
footer(s, 5)

# 6 — PL/SQL
s = prs.slides.add_slide(blank); bg(s); header(s, "06 · PL/SQL", "Business rules and multi-step work live in Oracle",
    "Callers keep transaction ownership; procedures do not commit the caller's work.")
rect(s, 0.7, 2.02, 5.9, 4.48, WHITE, LIGHT)
textbox(s, 1.0, 2.28, 5.1, 0.4, "WORKFLOW API", 12, TEAL, True)
bullet_list(s, 1.0, 2.82, 5.1, [
    "pr_create_batch validates and creates a batch.",
    "pkg_cutwise_workflow.pr_record_cut locks the batch and roll, consumes material, records yield, recovers offcuts, and creates alerts when required.",
    "pr_log_assembly_event records stage output; pr_sync_roll_statuses repairs non-HOLD roll labels in bulk.",
], 14, gap=1.0)
rect(s, 6.92, 2.02, 5.72, 4.48, WHITE, LIGHT)
textbox(s, 7.23, 2.28, 4.9, 0.4, "CALCULATIONS & ANALYTICS", 12, TEAL, True)
bullet_list(s, 7.23, 2.82, 4.95, [
    "Functions calculate scrap percent, inventory value, and remaining batch units.",
    "Analytic SQL ranks teams, compares daily change, accumulates overtime, and calculates moving averages.",
    "Savepoints roll back a failed workflow's partial changes; the caller chooses commit or rollback.",
], 14, gap=1.0)
footer(s, 6)

# 7 — Security
s = prs.slides.add_slide(blank); bg(s); header(s, "07 · Triggers, security & audit", "Policy enforcement is visible and durable",
    "Executed in Oracle AI Database 26ai Free · PDB B_28870_DORCAS_CUTWISE_DB.")
security = [
    ("Rule enforcement", "Weekday and configured-holiday DML is denied with -20622; a non-holiday weekend is allowed."),
    ("Auditing", "Autonomous audit writes retain DENIED attempts after the business transaction rolls back."),
    ("Access control", "A read-only account received ORA-41900 on UPDATE. The dashboard account is SELECT-only."),
    ("Injection defense", "Static SQL and bound filter values keep SQL-looking text as literal input."),
]
for i, (title, body) in enumerate(security):
    x = 0.78 + (i % 2) * 6.18
    y = 2.05 + (i // 2) * 1.95
    rect(s, x, y, 5.65, 1.58, WHITE, LIGHT)
    textbox(s, x + 0.25, y + 0.21, 5.1, 0.32, title.upper(), 10, TEAL, True)
    textbox(s, x + 0.25, y + 0.65, 5.1, 0.72, body, 13, NAVY)
rect(s, 0.82, 6.18, 11.7, 0.55, "E4EDF2")
textbox(s, 1.02, 6.28, 11.25, 0.3,
        "All 19 Phase VI function, package, and trigger entries compiled VALID; actual evidence is in phase6/tests/results/.",
        11, NAVY, True)
footer(s, 7)

# 8 — Innovation live demo
s = prs.slides.add_slide(blank); bg(s); header(s, "08 · Innovation · live demo", "CutWise Live Monitor is connected to the project PDB",
    "Streamlit 1.68.0 · python-oracledb 26.2.0 Thin mode · read-only CUTWISE_DASHBOARD role.")
bullet_list(s, 0.72, 2.0, 3.6, [
    "Filter the live Phase VI audit log by date and result.",
    "Compare denied events by user/day with allowed activity.",
    "Switch to the actual UCI productivity view.",
    "PDB and database user appear in the live connection banner.",
], 13, gap=0.94)
shot = ROOT / "innovation/screenshots/01_live_security_monitor.png"
s.shapes.add_picture(str(shot), Inches(4.42), Inches(1.86), width=Inches(8.35), height=Inches(5.22))
textbox(s, 0.72, 6.28, 3.35, 0.48, "Live URL: http://localhost:8501", 11, TEAL, True)
footer(s, 8)

# 9 — Data pipeline
s = prs.slides.add_slide(blank); bg(s, WHITE)
pipeline = ROOT / "docs/pipeline/data_pipeline.png"
s.shapes.add_picture(str(pipeline), Inches(0.30), Inches(0.28), width=Inches(12.73), height=Inches(7.42))

# 10 — Conclusion and future work
s = prs.slides.add_slide(blank); bg(s); header(s, "10 · Conclusion", "Build on verified data; extend when workshops can share measurements",
    "The database and live monitor work now; workshop-specific results depend on authorized workshop records.")
rect(s, 0.72, 2.0, 5.86, 3.84, WHITE, LIGHT)
textbox(s, 1.0, 2.28, 5.2, 0.4, "CHALLENGES & RESPONSES", 11, TEAL, True)
bullet_list(s, 1.0, 2.86, 5.15, [
    "Source spelling and blank WIP: normalize labels and preserve unknowns.",
    "Actual productivity values above 1 conflict with the stated range: retain and flag, do not cap.",
    "The benchmark has no roll or scrap measurements: keep workshop tables separate and empty.",
    "Weekday policy tests need a session date override, not a host clock change.",
], 12, gap=0.68)
rect(s, 6.77, 2.0, 5.83, 3.84, NAVY)
textbox(s, 7.08, 2.28, 5.15, 0.4, "FUTURE WORK", 11, "9ED8D9", True)
bullet_list(s, 7.08, 2.86, 5.12, [
    "Collect verified roll, cut, and offcut data with workshop permission.",
    "Import only official, verified public holidays.",
    "Test multiple users and realistic transaction volumes before tuning.",
    "Add approved operator actions only through existing PL/SQL APIs and roles.",
], 12, WHITE, gap=0.68)
textbox(s, 0.78, 6.18, 11.8, 0.4,
        "References: UCI dataset DOI 10.24432/C51S6D · docs.streamlit.io · python-oracledb.readthedocs.io", 9, MUTED)
textbox(s, 0.78, 6.58, 11.8, 0.3,
        "Before submission: add the GitHub repository URL and the student's published Phase I diagram link.", 10, "8E5C17", True)
footer(s, 10)

prs.save(OUT)
print(OUT)
