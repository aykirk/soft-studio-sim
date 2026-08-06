---
name: game-design-studio
description: >-
  Game design review and ideation for Studio Cashflow (leisure pixel office
  sim): pillars, economy/reputation loops, weekly boosts, leads/projects, and
  scope checks. Use when the user asks for design review, balance, brainstorm,
  GDD-style docs, feature scoping, or playtest structure for this game.
---

# Game Design Studio (Studio Cashflow)

Lightweight design skill for **soft-studio-sim**, inspired by Claude Code Game Studios design workflows (`/brainstorm`, `/design-review`, `/scope-check`, `/balance-check`).

## Pillars (do not violate)

1. **Leisure comedy** — short sessions, readable UI, soft failure, joke-friendly copy  
2. **Cashflow tension** — money / reputation / staff loyalty / quality risk trade-offs  
3. **Pixel office fantasy** — staff presence, week rhythm, boosts, leads board  
4. **Original layout & writing** — Kairosoft *vibe* only; no trademark/UI clone  

Read `art/ART_BRIEF.md` and existing boost/lead rules in `game_state.gd` before proposing systems.

## When asked to brainstorm

1. Restate player fantasy in one sentence  
2. Offer **2–3 options** with pros/cons and which pillar each serves  
3. Recommend one; let user pick  
4. Only then sketch data fields / UI surface / week timing  

## Design review checklist

- [ ] Player goal this week is clear in UI  
- [ ] Failure is recoverable (bailout / soft land) unless intentionally hard  
- [ ] Costs (cash / rep / loyalty / time) are visible **before** click  
- [ ] Weekly caps / mutexes (e.g. OT ↔ 放羊) stated in tooltip  
- [ ] Feedback: toast / button state / staff FX duration matches rule  
- [ ] Does not require new engine systems if a `game_state` flag + UI tip suffices  
- [ ] Scope: one job per panel section; no dashboard clutter in first viewport of any modal  

## Balance / economy pass

Flag:

- Unpriced actions (esp. reputation)  
- Dominating strategies (always OT / always collect)  
- Dead buttons after first use with no status affordance  
- Numbers that never surface in HUD or log  

Output format:

```markdown
## Verdict
一句话

## Risks
- …

## Proposed tweaks
- …
```

## Scope check

Compare request vs current vertical slice (`ART_BRIEF` P0–P2). Label each ask:

- **In slice** — implement now  
- **Stretch** — after demo  
- **Out** — park or cut  

## Attribution

Workflow ideas adapted from Claude Code Game Studios design skills; pillars and Cashflow specifics are project-local.
