# Name: Dorcas Izabayo | Student ID: 28870 | Group: B (Tuesday)
# Project: CutWise Project | Phase VII
"""Render the CutWise data pipeline image and editable diagrams.net source."""

from __future__ import annotations

from html import escape
from pathlib import Path
import textwrap
import xml.etree.ElementTree as ET

from PIL import Image, ImageDraw, ImageFont


HERE = Path(__file__).resolve().parent
WIDTH, HEIGHT = 2400, 1400
CARD_W, CARD_H = 500, 430
TOP_Y, BOTTOM_Y = 210, 800
COLS = [80, 660, 1240, 1820]
INK = "#172b3f"
MUTED = "#536779"
BG = "#f3f7fa"
ACCENTS = ["#147d92", "#3577a6", "#476cb2", "#2f8174", "#8d6b39", "#ac5e43", "#6554a0", "#137b89"]

STAGES = [
    ("Phase II · Phase 0 choice unavailable", "Source data", [
        "UCI garment employee productivity benchmark",
        "CC BY 4.0 · 92.7 KB · 1,197 rows × 15 fields",
        "Untouched source: data/raw/garments_worker_productivity.csv",
    ]),
    ("Phase II", "Quality & 3NF design", [
        "506 missing WIP values; kept as unknown",
        "0 duplicate candidate keys; 0 invalid dates",
        "37 productivity values > 1 retained for review",
        "UNF → 3NF · ERD · data dictionary",
    ]),
    ("Phase III", "Oracle PDB", [
        "Oracle AI Database Free 26ai",
        "PDB: B_28870_DORCAS_CUTWISE_DB",
        "Admin: DORCAS_ADMIN",
        "CUTWISE_DATA · CUTWISE_IDX · CUTWISE_TEMP",
    ]),
    ("Phase IV", "Clean & load", [
        "CSV staged as text, then parsed and normalized",
        "Trimmed names; mapped sweing → sewing",
        "Blank WIP remains NULL; no source rows discarded",
        "1,197 rows in 4 benchmark tables",
        "9 workshop tables await verified measurements",
    ]),
    ("Phase V", "PL/SQL workflows", [
        "Batch, cut, and assembly procedures",
        "pkg_cutwise_workflow.pr_record_cut",
        "Scrap, stock-value, and remaining-unit functions",
        "BULK COLLECT/FORALL cursor; analytic windows",
        "Caller owns commit/rollback",
    ]),
    ("Phase VI", "Rules, security & audit", [
        "13 business tables guard weekday/holiday DML",
        "MATERIAL_ROLL compound trigger counts rows",
        "Autonomous ALLOWED/DENIED audit events",
        "Read-only, employee, holiday-admin, auditor roles",
        "Static SQL and least-privilege grants",
    ]),
    ("Phase VII", "Live innovation", [
        "Streamlit security and productivity monitor",
        "python-oracledb Thin connection to this PDB",
        "CUTWISE_DASHBOARD has SELECT-only auditor role",
        "Bound date/result filters; no write interface",
    ]),
    ("Phase VII", "User-visible results", [
        "Audit outcomes by day and database user",
        "Live 2015 department productivity results",
        "PDB and connected account shown on screen",
        "No invented workshop yield or offcut claims",
        "Verified workshop data can extend future reports",
    ]),
]


def font(size: int, bold: bool = False) -> ImageFont.FreeTypeFont:
    filename = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf" if bold else "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"
    return ImageFont.truetype(filename, size)


def draw_pipeline() -> None:
    image = Image.new("RGB", (WIDTH, HEIGHT), BG)
    draw = ImageDraw.Draw(image)
    draw.text((80, 44), "CutWise · Data pipeline", font=font(58, True), fill=INK)
    draw.text((82, 124), "From the public garment benchmark to live Oracle security and productivity results",
              font=font(27), fill=MUTED)

    positions = [(COLS[i], TOP_Y) for i in range(4)] + [(COLS[i], BOTTOM_Y) for i in range(3, -1, -1)]

    def arrow(start: tuple[int, int], end: tuple[int, int], color: str) -> None:
        draw.line([start, end], fill=color, width=7)
        x1, y1 = start
        x2, y2 = end
        if y2 > y1:
            points = [(x2, y2), (x2 - 16, y2 - 25), (x2 + 16, y2 - 25)]
        elif x2 > x1:
            points = [(x2, y2), (x2 - 25, y2 - 16), (x2 - 25, y2 + 16)]
        else:
            points = [(x2, y2), (x2 + 25, y2 - 16), (x2 + 25, y2 + 16)]
        draw.polygon(points, fill=color)

    # Arrows are behind the stage cards.
    for index in range(3):
        x, y = positions[index]
        nx, ny = positions[index + 1]
        arrow((x + CARD_W + 8, y + CARD_H // 2), (nx - 8, ny + CARD_H // 2), "#8aa0af")
    x, y = positions[3]
    nx, ny = positions[4]
    arrow((x + CARD_W // 2, y + CARD_H + 8), (nx + CARD_W // 2, ny - 8), "#8aa0af")
    for index in range(4, 7):
        x, y = positions[index]
        nx, ny = positions[index + 1]
        arrow((x - 8, y + CARD_H // 2), (nx + CARD_W + 8, ny + CARD_H // 2), "#8aa0af")

    for index, ((phase, title, bullets), (x, y)) in enumerate(zip(STAGES, positions), start=1):
        accent = ACCENTS[index - 1]
        draw.rounded_rectangle((x, y, x + CARD_W, y + CARD_H), radius=24,
                               fill="#ffffff", outline="#d7e1e8", width=3)
        draw.rounded_rectangle((x, y, x + CARD_W, y + 82), radius=24, fill=accent)
        draw.rectangle((x, y + 54, x + CARD_W, y + 82), fill=accent)
        draw.ellipse((x + 22, y + 18, x + 70, y + 66), fill="#ffffff")
        number_box = draw.textbbox((0, 0), str(index), font=font(25, True))
        draw.text((x + 46 - (number_box[2] - number_box[0]) / 2,
                   y + 42 - (number_box[3] - number_box[1]) / 2 - 2),
                  str(index), font=font(25, True), fill=accent)
        draw.text((x + 86, y + 13), title, font=font(30, True), fill="#ffffff")
        draw.text((x + 86, y + 49), phase, font=font(18, True), fill="#dce9ef")
        cursor_y = y + 111
        for item in bullets:
            wrapped = textwrap.wrap(item, width=31, break_long_words=False)
            draw.ellipse((x + 24, cursor_y + 10, x + 36, cursor_y + 22), fill=accent)
            for line_index, line in enumerate(wrapped):
                draw.text((x + 50, cursor_y + line_index * 29), line, font=font(20), fill=INK)
            cursor_y += max(1, len(wrapped)) * 29 + 12

    draw.rounded_rectangle((80, 1278, 2320, 1360), radius=16, fill="#e2edf1")
    draw.text((108, 1298),
              "Data boundary: the UCI benchmark is not used to invent material, cutting, scrap, cost, or offcut facts.",
              font=font(22, True), fill=INK)
    image.save(HERE / "data_pipeline.png", optimize=True)


def write_drawio() -> None:
    mxfile = ET.Element("mxfile", {"host": "app.diagrams.net", "type": "device", "version": "25.0.3"})
    diagram = ET.SubElement(mxfile, "diagram", {"id": "cutwise-pipeline", "name": "CutWise Data Pipeline"})
    model = ET.SubElement(diagram, "mxGraphModel", {"dx": str(WIDTH), "dy": str(HEIGHT), "grid": "1", "gridSize": "10", "page": "1", "pageScale": "1", "pageWidth": str(WIDTH), "pageHeight": str(HEIGHT)})
    root = ET.SubElement(model, "root")
    ET.SubElement(root, "mxCell", {"id": "0"})
    ET.SubElement(root, "mxCell", {"id": "1", "parent": "0"})
    title = ET.SubElement(root, "mxCell", {"id": "title", "value": "CutWise · Data pipeline", "style": "text;html=1;strokeColor=none;fillColor=none;align=left;verticalAlign=middle;fontSize=34;fontStyle=1;fontColor=#172b3f;", "vertex": "1", "parent": "1"})
    ET.SubElement(title, "mxGeometry", {"x": "80", "y": "35", "width": "2200", "height": "65", "as": "geometry"})
    pos = [(COLS[i], TOP_Y) for i in range(4)] + [(COLS[i], BOTTOM_Y) for i in range(3, -1, -1)]
    for index, ((phase, name, items), (x, y)) in enumerate(zip(STAGES, pos), start=1):
        lines = "<br/>".join("• " + escape(item) for item in items)
        value = f"<b>{index}. {escape(name)}</b><br/><font color=\"#dce9ef\">{escape(phase)}</font><br/><br/>{lines}"
        cell = ET.SubElement(root, "mxCell", {"id": f"stage{index}", "value": value,
            "style": f"rounded=1;whiteSpace=wrap;html=1;align=left;verticalAlign=top;spacing=18;spacingTop=14;strokeColor=#d7e1e8;strokeWidth=2;fillColor=#ffffff;fontColor=#172b3f;fontSize=17;","vertex":"1","parent":"1"})
        ET.SubElement(cell, "mxGeometry", {"x": str(x), "y": str(y), "width": str(CARD_W), "height": str(CARD_H), "as": "geometry"})
    edges = [(1,2,"east"),(2,3,"east"),(3,4,"east"),(4,5,"south"),(5,6,"west"),(6,7,"west"),(7,8,"west")]
    for index,(source,target,direction) in enumerate(edges, start=1):
        style="edgeStyle=orthogonalEdgeStyle;rounded=1;html=1;strokeColor=#8aa0af;strokeWidth=3;endArrow=block;endFill=1;"
        edge=ET.SubElement(root,"mxCell",{"id":f"edge{index}","style":style,"edge":"1","parent":"1","source":f"stage{source}","target":f"stage{target}"})
        ET.SubElement(edge,"mxGeometry",{"relative":"1","as":"geometry"})
    ET.indent(mxfile, space="  ")
    ET.ElementTree(mxfile).write(HERE / "data_pipeline.drawio", encoding="utf-8", xml_declaration=True)


if __name__ == "__main__":
    draw_pipeline()
    write_drawio()
