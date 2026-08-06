#!/usr/bin/env python3
"""Richer balance smoke: wages + delays + fail chance (no UI).

Defaults match Godot slice: cash0=60, starting wages from staff.json.
Also reports a smarter ROI-accept path (closer to human play).
"""

from __future__ import annotations

import json
import random
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / "data"

DIFF = {"低": 0.14, "中": 0.30, "高": 0.50}


def _start_wage() -> tuple[int, int]:
    staff = json.loads((DATA / "staff.json").read_text(encoding="utf-8"))
    start = [t for t in staff["templates"] if t["id"] in staff["starting_staff_ids"]]
    wage = sum(t["wage"] for t in start)
    out = sum(t["output"] for t in start if t["role"] == "dev")
    return wage, out


def run(seed: int = 1, turns: int = 12, cash0: int = 60, smart: bool = False) -> dict:
    random.seed(seed)
    projects = json.loads((DATA / "projects.json").read_text(encoding="utf-8"))["projects"]
    wage, out = _start_wage()
    cash = cash0
    rep = 0
    if smart:
        pool = list(projects)
    else:
        pool = sorted(projects, key=lambda p: (p["duration"], -p["pay_amount"]))
    active = []
    log = []
    bankrupt = False
    for turn in range(1, turns + 1):
        if len(active) < 2 and pool:
            if smart:
                cands = [p for p in pool if p["reputation_need"] <= rep and p["pay_amount"] >= wage * 0.8]
                if not cands:
                    cands = [p for p in pool if p["reputation_need"] <= rep]
                if cands:
                    cands.sort(key=lambda p: -(p["pay_amount"] / max(1, p["duration"])))
                    p = cands[0]
                    pool.remove(p)
                    active.append({"p": p, "left": p["duration"], "prog": 0.0, "delay": p["payment_delay"]})
                    log.append(f"T{turn} accept {p['id']} pay={p['pay_amount']}")
            else:
                for i, p in enumerate(pool):
                    if p["reputation_need"] <= rep:
                        active.append({"p": p, "left": p["duration"], "prog": 0.0, "delay": p["payment_delay"]})
                        log.append(f"T{turn} accept {p['id']} pay={p['pay_amount']}")
                        pool.pop(i)
                        break
        for a in list(active):
            a["prog"] += out * 0.85
            a["left"] -= 1
            if a.get("done"):
                a["await"] -= 1
                if a["await"] <= 0:
                    cash += a["p"]["pay_amount"]
                    rep += 1
                    log.append(f"T{turn} delayed_pay+{a['p']['pay_amount']}")
                    active.remove(a)
                continue
            if a["prog"] >= a["p"]["req_dev"] or a["left"] <= 0:
                fail = DIFF.get(a["p"]["difficulty"], 0.3)
                if random.random() < fail:
                    cash += a["p"]["pay_amount"] // 3
                    rep = max(-3, rep - 1)
                    log.append(f"T{turn} FAIL {a['p']['id']}")
                else:
                    pay = a["p"]["pay_amount"]
                    delay = int(a["p"]["payment_delay"])
                    if delay <= 0:
                        cash += pay
                        rep += 1
                        log.append(f"T{turn} pay+{pay} {a['p']['id']}")
                    else:
                        a["await"] = delay
                        a["done"] = True
                        log.append(f"T{turn} deliver wait{delay} {a['p']['id']}")
                        continue
                active.remove(a)
                continue
        cash -= wage
        log.append(f"T{turn} cash={cash} rep={rep}")
        if cash < 0:
            bankrupt = True
            log.append("BANKRUPT")
            break
    return {"cash": cash, "rep": rep, "bankrupt": bankrupt, "log": log}


def _summary(label: str, turns: int, smart: bool) -> str:
    results = [run(seed=s, turns=turns, smart=smart) for s in range(1, 41)]
    bankrupt_n = sum(1 for r in results if r["bankrupt"])
    avg_cash = sum(r["cash"] for r in results) / len(results)
    return f"{label}: seeds=40 avg_end={avg_cash:.1f} bankrupt={bankrupt_n}/40 ({bankrupt_n/40:.0%})"


def main() -> None:
    wage, _ = _start_wage()
    lines = [
        f"wage/turn={wage} cash0=60",
        _summary("full12 naive", 12, False),
        _summary("full12 smart", 12, True),
        _summary("demo6 smart", 6, True),
        "sample seed1 smart:",
        *run(seed=1, smart=True)["log"][-8:],
    ]
    text = "\n".join(lines) + "\n"
    out = ROOT / "docs" / "balance_smoke.md"
    out.write_text("# 数值冒烟\n\n```\n" + text + "```\n", encoding="utf-8")
    print(text)


if __name__ == "__main__":
    main()
