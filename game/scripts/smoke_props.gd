extends SceneTree
## Smoke: props raise output; train/slack touch loyalty/skills.
## Run: Godot --path game --headless --script res://scripts/smoke_props.gd

const GameStateScript = preload("res://scripts/game_state.gd")


func _init() -> void:
	var projects: Array = _read_json("res://data/projects.json").get("projects", [])
	var events: Array = _read_json("res://data/events.json").get("events", [])
	var staff_data: Dictionary = _read_json("res://data/staff.json")
	var tech_data: Dictionary = _read_json("res://data/tech.json")
	var st: RefCounted = GameStateScript.new()
	st.setup(projects, events, staff_data, true, tech_data)

	var boss: Dictionary = st.staff[0]
	st._ensure_staff_growth_fields(boss)
	var base_out: float = st._effective_output(boss)
	st.cash = 200
	st.buy_prop("coffee")
	st.buy_prop("dual_monitor")
	st.buy_prop("fish_tank")
	var with_props: float = st._effective_output(boss)
	if with_props <= base_out:
		push_error("FAIL: props should raise output (%.2f -> %.2f)" % [base_out, with_props])
		quit(1)
		return
	print("OK props output %.2f -> %.2f" % [base_out, with_props])

	var hired: bool = false
	for t in st.staff_templates:
		if str(t["id"]) == "S02":
			hired = st._hire_template(t, false)
			break
	if not hired:
		push_error("FAIL: hire S02")
		quit(1)
		return
	var zhou: Dictionary = st._find_staff("S02")
	var loy0: int = st.staff_loyalty(zhou)
	var sk0: int = int(zhou["skills"].get("dev", 0))
	var out0: int = int(zhou["output"])
	st.use_boost("train", "S02")
	var loy1: int = st.staff_loyalty(zhou)
	var sk1: int = int(zhou["skills"].get("dev", 0))
	if loy1 <= loy0:
		push_error("FAIL: train should raise loyalty")
		quit(1)
		return
	if sk1 < sk0 and int(zhou["output"]) <= out0:
		push_error("FAIL: train should raise skill or ability")
		quit(1)
		return
	print("OK train loy %d->%d skill %d->%d out %d->%d" % [loy0, loy1, sk0, sk1, out0, int(zhou["output"])])

	zhou["assigned"] = ""
	var loy_s0: int = st.staff_loyalty(zhou)
	st.use_boost("slack")
	st._apply_slack_staff_growth()
	if st.staff_loyalty(zhou) <= loy_s0:
		push_error("FAIL: slack loyalty")
		quit(1)
		return
	print("OK slack loyalty")

	zhou["assigned"] = "dummy"
	var loy_o0: int = st.staff_loyalty(zhou)
	st._adjust_loyalty(zhou, -4)
	if st.staff_loyalty(zhou) >= loy_o0:
		push_error("FAIL: overtime loyalty down")
		quit(1)
		return
	print("OK overtime loyalty pressure")

	## MicroBar rules: OT ↔ Slack mutex; collect fail free, success −rep + consume.
	st.boosts_used.clear()
	st.boost_mult = 1.0
	if not st.use_boost("overtime"):
		push_error("FAIL: overtime should apply")
		quit(1)
		return
	if st.boost_available("slack") or st.use_boost("slack"):
		push_error("FAIL: slack blocked after overtime")
		quit(1)
		return
	print("OK overtime blocks slack")

	st.boosts_used.clear()
	st.boost_mult = 1.0
	var rep0: int = int(st.reputation)
	if st.use_boost("collect"):
		push_error("FAIL: collect with no awaiting should fail")
		quit(1)
		return
	if st.boosts_used.has("collect") or int(st.reputation) != rep0:
		push_error("FAIL: collect fail must not consume or −rep")
		quit(1)
		return
	## Seed one awaiting-payment project.
	st.active = [{
		"id": "P_smoke",
		"raw": {"name": "烟测单", "pay_amount": 10, "grey": false, "win_text": "ok"},
		"awaiting_payment": true,
		"payment_delay": 2,
		"quality_risk": 0,
		"progress": 1.0,
	}]
	if not st.use_boost("collect"):
		push_error("FAIL: collect success expected")
		quit(1)
		return
	if not st.boosts_used.has("collect") or int(st.reputation) != rep0 - 1:
		push_error("FAIL: collect success should −rep and mark used")
		quit(1)
		return
	if int(st.active[0]["payment_delay"]) != 1:
		push_error("FAIL: collect should shorten delay")
		quit(1)
		return
	print("OK collect fail/success rules")

	print("SMOKE PROPS PASS")
	quit(0)


func _read_json(path: String) -> Dictionary:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return {}
	var data = JSON.parse_string(f.get_as_text())
	if typeof(data) != TYPE_DICTIONARY:
		return {}
	return data
