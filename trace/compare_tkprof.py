# GarageFlow - Vehicle Repair Management System
# Student: Bizimana Credo | Student ID: 20252SEN031 | Group: I
# Phase VI - Advanced Programming and Auditing
from pathlib import Path
import re

root = Path(__file__).resolve().parent
sections = {
    "Non-recursive": "OVERALL TOTALS FOR ALL NON-RECURSIVE STATEMENTS",
    "Recursive": "OVERALL TOTALS FOR ALL RECURSIVE STATEMENTS",
}
stages = ("Parse", "Execute", "Fetch")
pattern = re.compile(r"^\s*(Parse|Execute|Fetch)\s+(\d+)\s+([\d.]+)\s+([\d.]+)\s+\d+\s+\d+\s+\d+\s+\d+\s*$", re.M)

def extract(path):
    text = path.read_text(encoding="utf-8", errors="replace")
    results = {}
    for label, heading in sections.items():
        start = text.upper().find(heading)
        if start < 0:
            raise ValueError(f"{path.name}: Missing {heading}. Enter totals manually.")
        chunk = text[start:start+3000]
        rows = pattern.findall(chunk)
        first = {}
        for stage, count, cpu, elapsed in rows:
            first.setdefault(stage, (int(count), float(cpu), float(elapsed)))
            if len(first) == 3:
                break
        if len(first) != 3:
            raise ValueError(f"{path.name}: Could not parse {label} totals.")
        results[label] = first
    return results

try:
    a = extract(root / "transaction_A.txt")
    b = extract(root / "transaction_B.txt")
except (OSError, ValueError) as exc:
    raise SystemExit(f"Comparison not generated: {exc}")

lines = [
    "# TKPROF comparison",
    "Measured values from transaction_A.txt and transaction_B.txt.",
    "Times in seconds. A = 1-row correction; B = up to 50 rows in one statement.",
]
for section in sections:
    lines.extend(["", f"## {section} statement totals",
                  "| Call | A count | A CPU (s) | A elapsed (s) | B count | B CPU (s) | B elapsed (s) |",
                  "|---|---:|---:|---:|---:|---:|---:|"])
    for stage in stages:
        ac, ap, at = a[section][stage]
        bc, bp, bt = b[section][stage]
        lines.append(f"| {stage} | {ac} | {ap:.2f} | {at:.2f} | {bc} | {bp:.2f} | {bt:.2f} |")
    ae = sum(x[2] for x in a[section].values())
    be = sum(x[2] for x in b[section].values())
    lines.append(f"Total measured {section.lower()} elapsed time: A = {ae:.2f} s; B = {be:.2f} s.")
lines.extend(["", "Interpretation and improvement: PENDING student review. Explain the measured differences in counts and times, consider row volume and audit overhead, and state what change you would make. Do not assume timing differences prove causation."])
(root / "comparison.md").write_text("\n".join(lines) + "\n", encoding="utf-8")
print("Wrote trace/comparison.md from actual TKPROF files. Review and complete interpretation.")
