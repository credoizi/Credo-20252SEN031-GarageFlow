# GarageFlow - Vehicle Repair Management System
# Student: Bizimana Credo | Student ID: 20252SEN031 | Group: I
# Phase VI - Advanced Programming and Auditing
from pathlib import Path
from xml.sax.saxutils import escape
from reportlab.lib import colors
from reportlab.lib.pagesizes import A4
from reportlab.lib.styles import getSampleStyleSheet, ParagraphStyle
from reportlab.platypus import SimpleDocTemplate, Paragraph, Spacer, PageBreak, Image, Table, TableStyle, KeepTogether
from reportlab.lib.enums import TA_CENTER, TA_JUSTIFY
from reportlab.lib.utils import ImageReader

root=Path(__file__).resolve().parents[1]
docs=root/"docs"
out=docs/"phase6_report.pdf"
styles=getSampleStyleSheet()
styles.add(ParagraphStyle(name="GFTitle",fontName="Times-Bold",fontSize=17,leading=21,alignment=TA_CENTER,spaceAfter=14))
styles.add(ParagraphStyle(name="GFH",fontName="Times-Bold",fontSize=14,leading=17,spaceBefore=10,spaceAfter=5,keepWithNext=True))
styles.add(ParagraphStyle(name="GFBody",fontName="Times-Roman",fontSize=12,leading=14,alignment=TA_JUSTIFY,spaceAfter=7))
styles.add(ParagraphStyle(name="GFMeta",fontName="Times-Roman",fontSize=12,leading=14,spaceAfter=2))
styles.add(ParagraphStyle(name="GFNote",fontName="Times-Italic",fontSize=11,leading=14,textColor=colors.HexColor("#6b3c17"),spaceAfter=9))
styles.add(ParagraphStyle(name="GFTable",fontName="Times-Roman",fontSize=9.5,leading=11.5))
styles.add(ParagraphStyle(name="GFCell",fontName="Times-Bold",fontSize=9.5,leading=11.5))
story=[]

def para(x,style="GFBody"):
    story.append(Paragraph(escape(x),styles[style]))

def add_markdown(text, skip_title=False):
    lines=text.splitlines()
    i=0
    while i<len(lines):
        line=lines[i].strip(); i+=1
        if not line: continue
        if line.startswith("# "):
            if not skip_title: para(line[2:],"GFTitle")
        elif line.startswith("## "):
            para(line[3:],"GFH")
        elif line.startswith("|"):
            rows=[line]
            while i<len(lines) and lines[i].strip().startswith("|"):
                rows.append(lines[i].strip()); i+=1
            cells=[]
            for row in rows:
                parts=[x.strip() for x in row.strip("|").split("|")]
                if all(set(x)<=set("-: ") for x in parts): continue
                cells.append([Paragraph(escape(x),styles["GFCell" if not cells else "GFTable"]) for x in parts])
            if cells:
                count=len(cells[0])
                widths=[(465-60)/(count-1)]*(count-1) if count>1 else [465]
                if count>1: widths=[60]+widths
                if count==3: widths=[175,145,145]
                table=Table(cells,colWidths=widths,repeatRows=1)
                table.setStyle(TableStyle([("VALIGN",(0,0),(-1,-1),"TOP"),("BACKGROUND",(0,0),(-1,0),colors.HexColor("#e7edf1")),("GRID",(0,0),(-1,-1),0.4,colors.HexColor("#b9c4cc")),("TOPPADDING",(0,0),(-1,-1),5),("BOTTOMPADDING",(0,0),(-1,-1),5)]))
                story.append(table);story.append(Spacer(1,8))
        elif line.startswith(("Name:","ID:","Group:","PDB:")): para(line,"GFMeta")
        else: para(line)

screens={
"01":"Compilation and enabled triggers",
"02":"Upcoming public holidays",
"03":"Weekday, weekend, holiday and rollback rule tests",
"04":"Audit log and user identity",
"05":"SQL injection test",
"06":"Employee and viewer access control",
"07":"TKPROF transactions A and B",
}
folder=root/"screenshots"/"phase6"
images=sorted([p for p in folder.iterdir() if p.suffix.lower() in (".png",".jpg",".jpeg")])
found={n:[p for p in images if p.name.startswith(n)] for n in screens}
missing=[n for n in screens if not found[n]]
comparison=(root/"trace"/"comparison.md").read_text()
feedback=(docs/"feedback.txt").read_text()
traces_present=all((root/"trace"/f"transaction_{x}.txt").is_file() for x in ("A","B"))
draft=bool(missing or "not yet captured" in comparison.lower() or "pending" in comparison.lower() or not traces_present)

para("PHASE VI - ADVANCED PROGRAMMING AND AUDITING", "GFTitle")
para("GarageFlow - Vehicle Repair Management System", "GFH")
if draft:
    para("Implementation report: the recorded weekday denial is included. Remaining Oracle screenshots and measured TKPROF figures have not been supplied.","GFNote")
# The title is supplied above, so skip Markdown title.
add_markdown((docs/"phase6_report.md").read_text(),skip_title=True)
story.append(PageBreak())
para("Performance evidence and comparison","GFH")
add_markdown(comparison,skip_title=True)
para("Personal feedback","GFH")
add_markdown(feedback,skip_title=True)
story.append(PageBreak())
para("Test evidence","GFH")
para("Recorded weekday rule result","GFH")
para("The student's SQL Developer output showed ORA-20101: GarageFlow: UPDATE denied on VEHICLE. WEEKDAY (Monday-Friday). Changes allowed only on non-holiday weekends. The stack identified PKG_GF_GUARD and TRG_GF_VEHICLE_GUARD. This confirms the supplied weekday update denial; it does not establish every other test passed. See tests/phase6/actual_results.txt.")

if missing:
    para("The following evidence files are still missing:","GFNote")
    for n in missing: para(n+" - "+screens[n],"GFMeta")
    para("Capture these in the actual Oracle environment. No simulated screenshot or fabricated TKPROF output is included.","GFNote")
if not images: para("No screenshots supplied yet.","GFMeta")
for n, title in screens.items():
    for p in found[n]:
        story.append(PageBreak())
        para(n+" - "+title,"GFH")
        w,h=ImageReader(str(p)).getSize()
        scale=min(465/w,680/h)
        story.append(Image(str(p),width=w*scale,height=h*scale))
        para(p.name,"GFMeta")

def footer(canvas,doc):
    canvas.saveState()
    canvas.setFont("Times-Roman",10)
    canvas.drawCentredString(A4[0]/2,30,f"GarageFlow - Phase VI | {doc.page}")
    canvas.restoreState()
doc=SimpleDocTemplate(str(out),pagesize=A4,leftMargin=65,rightMargin=65,topMargin=55,bottomMargin=50,
    title="GarageFlow - Phase VI Advanced Programming and Auditing",author="Bizimana Credo")
doc.build(story,onFirstPage=footer,onLaterPages=footer)
print(out)
