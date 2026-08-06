---
name: godot-game-studio
description: >-
  Godot 4 / GDScript practices and Studio Cashflow (soft-studio-sim) project
  conventions for scenes, signals, UI chrome, art pipeline, and smoke tests.
  Use when editing game/, .gd/.tscn files, Godot UI, pixel art export wiring,
  or when the user mentions Godot, GDScript, MicroBar, SidePanel, or office sim systems.
---

# Godot Game Studio (soft-studio-sim)

Adapted from [Claude-Code-Game-Studios](https://github.com/Starmadebydata/Claude-Code-Game-Stuidos) Godot agents for **this repo**. Prefer project facts over generic engine advice.

## When to apply

- GDScript / `.tscn` / Godot project settings
- HUD, SidePanel, MicroBar, modals, button StyleBox / UI PNGs
- Office scene, staff sprites, desk props
- Balance or systems that touch `game_state.gd` / `main.gd`

## Project map

| Area | Path |
|------|------|
| Godot project | `game/` |
| Main scene / UI | `game/scenes/main.tscn`, `game/scripts/main.gd` |
| Sim logic | `game/scripts/game_state.gd` |
| UI assets | `game/assets/ui/` |
| Art brief / palette | `art/ART_BRIEF.md`, `art/palette/studio_cashflow.gpl` |
| AI art pipeline | `art/AI_PIPELINE.md`, `art/refs/` |
| UI regen | `tools/paint_ui.py`, `tools/import_casual_ui_kit.py` |
| Smoke | `game/scripts/smoke_*.gd` |

Run Godot (typical): `/tmp/Godot.app/Contents/MacOS/Godot --path game`

## Workflow

1. Read existing patterns in `main.gd` / `game_state.gd` before inventing new architecture.
2. Prefer **signals** + `%UniqueName` / `@onready` over deep `get_node("a/b/c")`.
3. Keep UI chrome dark enough for white text (`ui_frame` / `card_bg` stay dark).
4. After UI/logic changes: headless smoke when possible (`--headless` + relevant `smoke_*.gd`).
5. Reply in **简体中文** unless the user writes in English.
6. Do not commit unless asked.

## Hard rules for this game

- **Leisure office comedy** + Kairosoft-like readability — no trademark copying.
- Pixel UI: integer sizes, 1px outlines, limited palette; AI art → `art/refs/` then hand-fix to `art/export/`.
- Compact action buttons: shared styling helpers in `main.gd` (`_style_compact_action_button`, primary/ghost chrome).
- Boosts (加班/催款/培训/放羊): respect weekly limits, OT↔slack mutex, collect reputation only on success.

## Godot / GDScript checklist

- Static types on vars, params, returns; typed arrays where useful
- `snake_case` funcs/vars, `PascalCase` classes, `signal` past-tense names
- Connect signals in `_ready()` (not `_process`)
- `await` not Godot 3 `yield`
- Cache nodes with `@onready`; never `get_node` in hot `_process`
- Prefer composition; Resources (`.tres`) for data-driven content when adding new defs

Detailed engine standards: [godot-reference.md](godot-reference.md)

## Useful review modes

When user asks for review without a separate design skill:

- **Code**: architecture, typing, signal leaks, process thrash, orphan nodes
- **UI**: size vs text, StyleBox stretch, contrast on panels
- **Art wire-up**: PNG path exists, `.import`, night/day variants, DESK_SAFE

## Attribution

Practices condensed from Claude Code Game Studios Godot / GDScript specialist agents (MIT). Project-specific paths and Cashflow rules are local.
