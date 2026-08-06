#!/usr/bin/env python3
"""Studio Cashflow — 12-turn paper prototype (terminal).

Validates the core loop: lead → accept → staff → event → deliver → cash/reputation.
Run: python3 tools/paper_prototype.py
"""

from __future__ import annotations

import json
import random
import sys
from dataclasses import dataclass, field
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / "data"

PAY_TIER = {"低": 1, "中": 2, "高": 3, "暴利": 4}
DIFF = {"低": 0.1, "中": 0.25, "高": 0.45}
CHANGE_W = {"低": 0.15, "中": 0.35, "高": 0.55}
MAX_ACTIVE_PROJECTS = 5


@dataclass
class Staff:
    id: str
    name: str
    role: str
    output: int
    wage: int
    energy: int
    max_energy: int
    trait: str
    assigned_project: str | None = None


@dataclass
class ActiveProject:
    raw: dict
    progress_design: float = 0.0
    progress_dev: float = 0.0
    progress_qa: float = 0.0
    quality_risk: int = 0
    turns_left: int = 0
    payment_delay: int = 0
    delivered: bool = False
    awaiting_payment: bool = False


@dataclass
class GameState:
    cash: int = 60
    reputation: int = 0
    phase: int = 1
    turn: int = 1
    staff: list[Staff] = field(default_factory=list)
    active: list[ActiveProject] = field(default_factory=list)
    pool: list[dict] = field(default_factory=list)
    offers: list[dict] = field(default_factory=list)
    events: list[dict] = field(default_factory=list)
    log: list[str] = field(default_factory=list)
    regrets: list[str] = field(default_factory=list)
    boring: list[str] = field(default_factory=list)
    hired_ids: set[str] = field(default_factory=set)


def load_json(name: str) -> dict:
    with open(DATA / name, encoding="utf-8") as f:
        return json.load(f)


def clamp(n: int, lo: int, hi: int) -> int:
    return max(lo, min(hi, n))


def role_points(staff: list[Staff], role: str) -> int:
    return sum(s.output for s in staff if s.role == role and s.energy > 0)


def project_done(p: ActiveProject) -> bool:
    r = p.raw
    need_d = max(1, r["req_design"]) if r["req_design"] else 0
    need_v = max(1, r["req_dev"])
    need_q = max(1, r["req_qa"]) if r["req_qa"] else 0
    d_ok = p.progress_design >= need_d if need_d else True
    v_ok = p.progress_dev >= need_v
    q_ok = p.progress_qa >= need_q if need_q else True
    return d_ok and v_ok and q_ok


def print_status(g: GameState) -> None:
    print("\n" + "=" * 60)
    print(f"回合 {g.turn}/12 | 现金 {g.cash}k | 口碑 {g.reputation} | 阶段 {g.phase}")
    print("-" * 60)
    print("员工:")
    for s in g.staff:
        asg = s.assigned_project or "空闲"
        print(f"  [{s.role}] {s.name} 产出{s.output} 工资{s.wage} 精力{s.energy}/{s.max_energy} → {asg}")
    if g.active:
        print("进行中项目:")
        for ap in g.active:
            r = ap.raw
            if ap.awaiting_payment:
                print(f"  · {r['name']} 等待回款（{ap.payment_delay} 回合）风险{ap.quality_risk}")
            else:
                print(
                    f"  · {r['name']} D{ap.progress_design:.1f}/{r['req_design']} "
                    f"V{ap.progress_dev:.1f}/{r['req_dev']} Q{ap.progress_qa:.1f}/{r['req_qa']} "
                    f"剩余约{ap.turns_left} 风险{ap.quality_risk}"
                )
    print("=" * 60)


def prompt(msg: str, options: list[str]) -> int:
    print(msg)
    for i, o in enumerate(options, 1):
        print(f"  {i}) {o}")
    while True:
        raw = input("> ").strip()
        if raw.isdigit() and 1 <= int(raw) <= len(options):
            return int(raw) - 1
        print(f"请输入 1-{len(options)}")


def refresh_offers(g: GameState) -> None:
    eligible = [
        p
        for p in g.pool
        if p["reputation_need"] <= g.reputation
        and p["id"] not in {a.raw["id"] for a in g.active}
        and p["id"] not in {o["id"] for o in g.offers}
    ]
    # AI projects only mid/late
    if g.phase < 2:
        eligible = [p for p in eligible if "AI" not in p.get("tags", [])]
    random.shuffle(eligible)
    n = 1 + (1 if any(s.role == "sales" for s in g.staff) else 0)
    g.offers = eligible[:n]


def apply_effects(g: GameState, ap: ActiveProject | None, effects: dict) -> None:
    g.cash += effects.get("cash", 0)
    g.reputation = clamp(g.reputation + effects.get("reputation", 0), -5, 10)
    if ap:
        ap.turns_left += effects.get("duration_delta", 0)
        ap.quality_risk += effects.get("quality_risk", 0)
        ap.payment_delay += effects.get("payment_delay_delta", 0)
        bonus = effects.get("output_bonus", 0)
        if bonus:
            ap.progress_dev += ap.raw["req_dev"] * bonus * 0.25
        penalty = effects.get("output_penalty", 0)
        if penalty:
            for s in g.staff:
                if s.assigned_project == ap.raw["id"]:
                    s.energy = max(0, s.energy - 1)
    mood = effects.get("staff_mood", 0)
    if mood < 0:
        for s in g.staff:
            s.energy = max(0, s.energy - 1)
    elif mood > 0:
        for s in g.staff:
            s.energy = min(s.max_energy, s.energy + 1)
    energy = effects.get("energy", 0)
    if energy:
        for s in g.staff:
            if ap and s.assigned_project == ap.raw["id"]:
                s.energy = clamp(s.energy + energy, 0, s.max_energy)


def maybe_event(g: GameState, ap: ActiveProject) -> None:
    tags = set(ap.raw.get("tags", []))
    candidates = []
    for e in g.events:
        if e.get("unlock_phase", 1) > g.phase:
            continue
        req = set(e.get("require_tags") or [])
        if req and not (req & tags):
            # allow generic events with empty require
            if req:
                continue
        # payment events only when awaiting
        if e["id"] == "E08" and not ap.awaiting_payment:
            continue
        if e["when"] == "交付前一回合" and ap.turns_left > 1 and not project_done(ap):
            continue
        if e["when"] == "进度>30%":
            total_need = max(1, ap.raw["req_dev"])
            if ap.progress_dev / total_need < 0.3:
                continue
        if e["when"] == "进度>70%":
            total_need = max(1, ap.raw["req_dev"])
            if ap.progress_dev / total_need < 0.7:
                continue
        if e["when"] == "交付后待回款" and not ap.awaiting_payment:
            continue
        candidates.append(e)
    if not candidates:
        return
    # change_weight influences chance
    chance = CHANGE_W.get(ap.raw.get("change_weight", "中"), 0.35)
    if random.random() > chance and ap.raw.get("change_weight") != "高":
        g.boring.append(f"T{g.turn} {ap.raw['name']} 本回合无事件")
        return
    weights = [c["weight"] for c in candidates]
    e = random.choices(candidates, weights=weights, k=1)[0]
    print(f"\n⚡ 事件：{e['title']}")
    print(e["body"])
    choices = [e["choice_a"], e["choice_b"]]
    if e.get("choice_c"):
        choices.append(e["choice_c"])
    idx = prompt("你怎么做？", [c["label"] for c in choices])
    apply_effects(g, ap, choices[idx]["effects"])
    g.regrets.append(f"T{g.turn} {e['title']} → {choices[idx]['label']}")
    print(f"（金句）{e.get('comedy_note', '')}")


def assign_staff(g: GameState) -> None:
    if not g.active:
        return
    working = [a for a in g.active if not a.awaiting_payment]
    if not working:
        return
    print("\n分配人手（每人选一个进行中项目，或空闲）:")
    names = [a.raw["name"] + (" [回款中]" if a.awaiting_payment else "") for a in working] + ["空闲"]
    for s in g.staff:
        if s.energy <= 0:
            s.assigned_project = None
            print(f"  {s.name} 精力耗尽，强制空闲")
            continue
        idx = prompt(f"{s.name}（{s.role}）去哪？", names)
        if idx >= len(working):
            s.assigned_project = None
        else:
            s.assigned_project = working[idx].raw["id"]


def advance_projects(g: GameState) -> None:
    for ap in list(g.active):
        if ap.awaiting_payment:
            ap.payment_delay -= 1
            if ap.payment_delay <= 0:
                # bad debt?
                risk = ap.raw.get("bad_debt_risk", "无")
                if risk == "中" and random.random() < 0.15:
                    print(f"💥 {ap.raw['name']} 回款扯皮，只到账一半！")
                    g.cash += ap.raw["pay_amount"] // 2
                    g.reputation -= 1
                else:
                    g.cash += ap.raw["pay_amount"]
                    print(f"💰 {ap.raw['name']} 回款 +{ap.raw['pay_amount']}k — {ap.raw['win_text']}")
                    g.reputation += 1
                g.active.remove(ap)
            continue

        # apply staff output
        for s in g.staff:
            if s.assigned_project != ap.raw["id"] or s.energy <= 0:
                continue
            if s.role in ("dev",):
                ap.progress_dev += s.output
            elif s.role in ("qa",):
                ap.progress_qa += s.output
            elif s.role in ("pm", "design"):
                ap.progress_design += s.output
            s.energy -= 1

        ap.turns_left -= 1
        maybe_event(g, ap)

        if project_done(ap):
            fail_chance = DIFF.get(ap.raw["difficulty"], 0.25) + ap.quality_risk * 0.08
            if random.random() < fail_chance:
                print(f"😱 翻车：{ap.raw['name']} — {ap.raw['fail_text']}")
                g.cash += ap.raw["pay_amount"] // 3
                g.reputation -= 1
                g.active.remove(ap)
            else:
                print(f"✅ 交付：{ap.raw['name']}")
                ap.awaiting_payment = True
                ap.payment_delay = max(0, ap.raw["payment_delay"])
                if ap.payment_delay == 0:
                    g.cash += ap.raw["pay_amount"]
                    print(f"💰 即时回款 +{ap.raw['pay_amount']}k — {ap.raw['win_text']}")
                    g.reputation += 1
                    g.active.remove(ap)
        elif ap.turns_left <= -2:
            print(f"⏰ 严重延期放弃：{ap.raw['name']}")
            g.reputation -= 2
            g.active.remove(ap)


def hire_menu(g: GameState, templates: list[dict]) -> None:
    available = [t for t in templates if t["id"] not in g.hired_ids]
    if not available or g.cash < 15:
        return
    opts = [f"{t['name']}[{t['role']}] 产出{t['output']} 工资{t['wage']}k ({t['trait']})" for t in available[:4]]
    opts.append("不招人")
    idx = prompt("\n要招人吗？", opts)
    if idx >= len(available[:4]):
        return
    t = available[idx]
    cost = t["wage"]  # signing bonus = one wage
    if g.cash < cost + 5:
        print("现金不够稳健招人。")
        return
    g.cash -= cost
    g.hired_ids.add(t["id"])
    g.staff.append(
        Staff(
            id=t["id"],
            name=t["name"],
            role=t["role"],
            output=t["output"],
            wage=t["wage"],
            energy=t["energy"],
            max_energy=t["energy"],
            trait=t["trait"],
        )
    )
    print(f"欢迎加入：{t['name']}")


def accept_offers(g: GameState) -> None:
    refresh_offers(g)
    if not g.offers:
        print("本回合无线索。")
        return
    print("\n本周线索：")
    for i, o in enumerate(g.offers, 1):
        print(
            f"  {i}) [{o['client_type']}] {o['name']} | {o['pay']} {o['pay_amount']}k | "
            f"{o['duration']}回合 | 需 D{o['req_design']}/V{o['req_dev']}/Q{o['req_qa']} | {o['pitch']}"
        )
    # accept up to 2
    for o in list(g.offers):
        idx = prompt(f"接「{o['name']}」吗？", ["接", "拒"])
        if idx == 0:
            if len([a for a in g.active if not a.awaiting_payment]) >= MAX_ACTIVE_PROJECTS:
                print(f"人手项目已满（最多 {MAX_ACTIVE_PROJECTS} 个并行）。")
                continue
            g.active.append(
                ActiveProject(
                    raw=o,
                    turns_left=o["duration"],
                    payment_delay=o["payment_delay"],
                    quality_risk=0,
                )
            )
            g.pool = [p for p in g.pool if p["id"] != o["id"]]
            print(f"已接单：{o['name']}")
            g.regrets.append(f"T{g.turn} 接单 {o['name']}")
        else:
            if o.get("reject_cost") == "商务心情差":
                for s in g.staff:
                    if s.role == "sales":
                        s.energy = max(0, s.energy - 1)
            if o.get("reject_cost") == "口碑机会损失":
                pass
            print(f"拒单：{o['name']}")
    g.offers = []


def pay_wages(g: GameState) -> None:
    wages = sum(s.wage for s in g.staff)
    g.cash -= wages
    print(f"支付工资 -{wages}k")
    # rest idle staff a bit
    for s in g.staff:
        if s.assigned_project is None:
            s.energy = min(s.max_energy, s.energy + 1)


def main() -> int:
    random.seed()
    projects = load_json("projects.json")["projects"]
    events = load_json("events.json")["events"]
    staff_data = load_json("staff.json")
    templates = staff_data["templates"]
    start_ids = set(staff_data["starting_staff_ids"])

    g = GameState(pool=list(projects), events=events)
    for t in templates:
        if t["id"] in start_ids:
            g.hired_ids.add(t["id"])
            g.staff.append(
                Staff(
                    id=t["id"],
                    name=t["name"],
                    role=t["role"],
                    output=t["output"],
                    wage=t["wage"],
                    energy=t["energy"],
                    max_energy=t["energy"],
                    trait=t["trait"],
                )
            )

    print("Studio Cashflow — 纸面原型")
    print("目标：撑过 12 回合且现金 > 0。记下纠结与无聊的回合。")
    print("初始：3 人小团队，现金 60k。\n")

    while g.turn <= 12:
        if g.turn >= 7:
            g.phase = 2
        print_status(g)
        if g.cash < 0:
            print("\n💀 资金链断裂。游戏结束。")
            break
        accept_offers(g)
        assign_staff(g)
        advance_projects(g)
        pay_wages(g)
        hire_menu(g, templates)
        note = input("\n本回合主观感受（纠结/无聊/回车跳过）: ").strip()
        if note:
            if "无聊" in note:
                g.boring.append(f"T{g.turn} {note}")
            else:
                g.regrets.append(f"T{g.turn} {note}")
        g.turn += 1

    print("\n" + "#" * 60)
    print("原型结算")
    print(f"结束回合 {min(g.turn, 12)} | 现金 {g.cash}k | 口碑 {g.reputation}")
    print("\n纠结/关键决策:")
    for line in g.regrets[-12:]:
        print(" -", line)
    print("\n偏无聊记录（应加强事件或删系统）:")
    for line in g.boring[-8:] or ["（无）"]:
        print(" -", line)
    print("#" * 60)
    # write session report
    report = ROOT / "docs" / "paper_prototype_session.md"
    report.parent.mkdir(parents=True, exist_ok=True)
    with open(report, "w", encoding="utf-8") as f:
        f.write("# 纸面原型会话记录\n\n")
        f.write(f"- 结束现金: {g.cash}k\n- 口碑: {g.reputation}\n\n")
        f.write("## 纠结决策\n")
        for line in g.regrets:
            f.write(f"- {line}\n")
        f.write("\n## 无聊记录\n")
        for line in g.boring or ["无"]:
            f.write(f"- {line}\n")
    print(f"\n已写入 {report}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
