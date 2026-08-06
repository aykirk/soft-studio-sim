#!/usr/bin/env python3
"""Non-interactive 12-turn simulation to validate economy defaults."""

from __future__ import annotations

import json
import random
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

# Minimal auto sim without importing the interactive module's prompts
DATA = ROOT / "data"


def main() -> int:
    random.seed(42)
    projects = json.loads((DATA / "projects.json").read_text(encoding="utf-8"))["projects"]
    staff = json.loads((DATA / "staff.json").read_text(encoding="utf-8"))
    cash = 60
    rep = 0
    start = [t for t in staff["templates"] if t["id"] in staff["starting_staff_ids"]]
    wage = sum(t["wage"] for t in start)
    # naive: take cheapest short projects first
    pool = sorted(projects, key=lambda p: (p["duration"], p["pay_amount"]))
    active = []
    log = []
    for turn in range(1, 13):
        # accept one if capacity
        if len(active) < 2 and pool:
            p = pool.pop(0)
            if p["reputation_need"] <= rep:
                active.append({"p": p, "left": p["duration"], "prog": 0})
                log.append(f"T{turn} accept {p['id']}")
        # progress
        out = sum(t["output"] for t in start if t["role"] == "dev")
        for a in list(active):
            a["prog"] += out
            a["left"] -= 1
            if a["prog"] >= a["p"]["req_dev"] or a["left"] <= 0:
                cash += a["p"]["pay_amount"]
                rep += 1
                log.append(f"T{turn} deliver {a['p']['id']} +{a['p']['pay_amount']}")
                active.remove(a)
        cash -= wage
        log.append(f"T{turn} cash={cash} rep={rep}")
        if cash < -20:
            log.append("BANKRUPT")
            break
    report = ROOT / "docs" / "paper_prototype_auto.md"
    report.write_text(
        "# 自动经济冒烟\n\n```\n" + "\n".join(log) + "\n```\n\n"
        f"最终现金 **{cash}k**，口碑 **{rep}**。\n"
        "若长期破产：提高初始现金或降低工资；若过于富裕：降低 pay_amount。\n",
        encoding="utf-8",
    )
    print(report.read_text(encoding="utf-8"))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
