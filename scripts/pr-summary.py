#!/usr/bin/env python3
"""Write out/summary.md, a table of the pins changed from origin/master and what each built
bundle carries, from the out/<id>.json report the validator writes for each bundle it builds."""

import json
import re
import subprocess
from pathlib import Path

OUT = Path("out")
KINDS = ["background", "icons", "cursors", "fonts"]
COLUMNS = ["Theme", "Result", "Background", "Icons", "Cursors", "Fonts"]


def esc(text):
    """Plain text for a Markdown table cell: no markup, no table breaks, no mentions."""
    text = re.sub(r"[\\`*_{}\[\]<>|#!~]", lambda m: "\\" + m.group(0), str(text))
    return text.replace("@", "@​").replace("\n", " ").strip()[:120]


def cells(*values):
    values = list(values) + [""] * (len(COLUMNS) - len(values))
    return "| " + " | ".join(values) + " |"


def row(path):
    pin_id = esc(path.parent.name)
    if not path.exists():
        return cells(pin_id, "🗑 removed")
    report = OUT / f"{path.parent.name}.json"
    if not report.exists():
        return cells(pin_id, "❌ failed, see the log")
    report = json.loads(report.read_text())
    return cells(
        pin_id,
        "✅ built",
        *("✅" if kind in report["includes"] else "—" for kind in KINDS),
    )


def main():
    changed = subprocess.run(
        [
            "git",
            "diff",
            "--name-only",
            "--no-renames",
            "origin/master...HEAD",
            "--",
            "bundle",
        ],
        capture_output=True,
        text=True,
        check=True,
    ).stdout.split()
    pins, misplaced = [], []
    for name in sorted(set(changed)):
        path = Path(name)
        parts = path.parts
        if len(parts) == 3 and parts[2] == f"{parts[1]}.xml":
            pins.append(path)
        elif path.exists():
            misplaced.append(name)

    lines = ["## Changed themes", ""]
    if pins:
        lines += [cells(*COLUMNS), cells(*["---"] * len(COLUMNS))]
        lines += [row(p) for p in pins]
    else:
        lines.append("No pins changed.")
    if misplaced:
        lines += ["", "❌ Not at `bundle/<id>/<id>.xml`, so not built:"]
        lines += [f"- {esc(m)}" for m in misplaced]
    OUT.mkdir(exist_ok=True)
    (OUT / "summary.md").write_text("\n".join(lines) + "\n")
    print("\n".join(lines))


main()
